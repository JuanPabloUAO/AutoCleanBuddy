import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../models/scan_models.dart';

typedef RustScanFunc = Pointer<Utf8> Function(Pointer<Utf8>, Uint32, Bool);
typedef DartScanFunc = Pointer<Utf8> Function(Pointer<Utf8>, int, bool);

typedef RustFreeFunc = Void Function(Pointer<Utf8>);
typedef DartFreeFunc = void Function(Pointer<Utf8>);

class NativeBridge {
  static final NativeBridge instance = NativeBridge._internal();
  NativeBridge._internal();

  DynamicLibrary? _dylib;
  bool _useNativeDylib = false;

  void initialize() {
    try {
      if (Platform.isWindows) {
        _dylib = DynamicLibrary.open('autoclean_core.dll');
        _useNativeDylib = true;
      } else if (Platform.isAndroid || Platform.isLinux) {
        _dylib = DynamicLibrary.open('libautoclean_core.so');
        _useNativeDylib = true;
      } else if (Platform.isMacOS || Platform.isIOS) {
        _dylib = DynamicLibrary.process();
        _useNativeDylib = true;
      }
    } catch (e) {
      debugPrint("NativeBridge: Native dynamic library not found. Falling back to Pure Dart Filesystem Engine. ($e)");
      _useNativeDylib = false;
    }
  }

  /// Performs filesystem scanning across target directories
  Future<ScanSummary> scanTargets({int minAgeDays = 7, bool deepScan = false}) async {
    final targets = await _resolveDefaultScanPaths();

    if (_useNativeDylib && _dylib != null) {
      try {
        final scanNative = _dylib!.lookupFunction<RustScanFunc, DartScanFunc>('autoclean_scan_json');
        final freeNative = _dylib!.lookupFunction<RustFreeFunc, DartFreeFunc>('autoclean_free_string');

        final targetsJson = jsonEncode(targets.map((e) => e.path).toList());
        final targetsPtr = targetsJson.toNativeUtf8();

        final resultPtr = scanNative(targetsPtr, minAgeDays, deepScan);
        calloc.free(targetsPtr);

        final resultString = resultPtr.toDartString();
        freeNative(resultPtr);

        final Map<String, dynamic> decoded = jsonDecode(resultString);
        return ScanSummary.fromJson(decoded);
      } catch (e) {
        debugPrint("NativeBridge: FFI call error: $e. Falling back to Dart Scanner.");
      }
    }

    // Pure Dart In-Process Safety Scanner (Real Filesystem execution)
    return await _runDartEngineScan(targets, minAgeDays);
  }

  Future<List<Directory>> _resolveDefaultScanPaths() async {
    final List<Directory> dirs = [];
    try {
      dirs.add(Directory.systemTemp);
      final tempDir = await getTemporaryDirectory();
      dirs.add(tempDir);
    } catch (e) {
      debugPrint("Error resolving system temp dirs: $e");
    }
    return dirs;
  }

  Future<ScanSummary> _runDartEngineScan(List<Directory> targets, int minAgeDays) async {
    final stopwatch = Stopwatch()..start();
    final List<ScannedItem> candidates = [];
    int totalFilesChecked = 0;
    int totalBytes = 0;
    final now = DateTime.now();

    for (final dir in targets) {
      if (!dir.existsSync()) continue;

      try {
        await for (final entity in dir.list(recursive: true, followLinks: false)) {
          totalFilesChecked++;
          if (entity is! File) continue;

          final path = entity.path;
          final fileName = path.split(Platform.pathSeparator).last.toLowerCase();
          final ext = fileName.contains('.') ? fileName.split('.').last : '';

          // Heuristic classification
          JunkCategory? category;
          if (ext == 'tmp' || fileName.startsWith('~') || path.toLowerCase().contains('temp')) {
            category = JunkCategory.tempFiles;
          } else if (fileName == 'thumbs.db' || fileName == '.ds_store' || path.toLowerCase().contains('cache')) {
            category = JunkCategory.systemCache;
          } else if (ext == 'log' || ext == 'old' || ext == 'bak') {
            category = JunkCategory.logFiles;
          } else if (ext == 'dmp' || ext == 'crash') {
            category = JunkCategory.crashDumps;
          }

          if (category == null) continue;

          // Safety Rules
          final pathLower = path.toLowerCase();
          if (pathLower.contains('windows') || pathLower.contains('.git') || ext == 'exe' || ext == 'key') {
            continue; // Dropped by Never-Touch Safety Rule
          }

          try {
            final stat = await entity.stat();
            final ageDays = now.difference(stat.modified).inDays;
            final isSafe = ageDays >= minAgeDays;

            final risk = isSafe ? FileRiskLevel.safeToPurge : FileRiskLevel.reviewRecommended;
            final reason = isSafe
                ? "Archivo residual con más de $ageDays días de inactividad."
                : "Archivo modificado recientemente ($ageDays días). Revisión aconsejada.";

            candidates.add(ScannedItem(
              path: path,
              sizeBytes: stat.size,
              category: category,
              riskLevel: risk,
              lastModified: stat.modified.toIso8601String(),
              reason: reason,
              isSelected: isSafe,
            ));
            totalBytes += stat.size;

            if (candidates.length >= 250) break; // Performance safeguard limit
          } catch (_) {
            continue;
          }
        }
      } catch (e) {
        debugPrint("Error walking directory ${dir.path}: $e");
      }
    }

    stopwatch.stop();
    return ScanSummary(
      totalFilesChecked: totalFilesChecked,
      candidateItems: candidates,
      totalReclaimableBytes: totalBytes,
      scanDurationMs: stopwatch.elapsedMilliseconds,
    );
  }

  /// Executes cleaning on selected items
  Future<int> executeClean(List<ScannedItem> items, {required bool isDryRun}) async {
    if (isDryRun) {
      return items.where((i) => i.isSelected).fold<int>(0, (sum, i) => sum + i.sizeBytes);
    }

    int freedBytes = 0;
    for (final item in items.where((i) => i.isSelected && i.riskLevel != FileRiskLevel.protectedCritical)) {
      try {
        final file = File(item.path);
        if (await file.exists()) {
          final size = await file.length();
          await file.delete();
          freedBytes += size;
        }
      } catch (e) {
        debugPrint("Skipping locked or busy file: ${item.path} ($e)");
      }
    }
    return freedBytes;
  }
}
