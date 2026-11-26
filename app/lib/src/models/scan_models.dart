enum JunkCategory {
  systemCache,
  appCache,
  tempFiles,
  logFiles,
  crashDumps,
  emptyFolders,
  duplicateMedia,
  brokenSymlinks,
}

enum FileRiskLevel {
  safeToPurge,
  reviewRecommended,
  protectedCritical,
}

class ScannedItem {
  final String path;
  final int sizeBytes;
  final JunkCategory category;
  final FileRiskLevel riskLevel;
  final String? lastModified;
  final String reason;
  bool isSelected;

  ScannedItem({
    required this.path,
    required this.sizeBytes,
    required this.category,
    required this.riskLevel,
    this.lastModified,
    required this.reason,
    this.isSelected = true,
  });

  factory ScannedItem.fromJson(Map<String, dynamic> json) {
    return ScannedItem(
      path: json['path'] as String,
      sizeBytes: json['size_bytes'] as int,
      category: _categoryFromString(json['category'] as String),
      riskLevel: _riskFromString(json['risk_level'] as String),
      lastModified: json['last_modified'] as String?,
      reason: json['reason'] as String? ?? '',
      isSelected: json['is_selected'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'path': path,
        'size_bytes': sizeBytes,
        'category': category.name,
        'risk_level': riskLevel.name,
        'is_selected': isSelected,
      };

  static JunkCategory _categoryFromString(String val) {
    switch (val.toLowerCase()) {
      case 'systemcache': return JunkCategory.systemCache;
      case 'appcache': return JunkCategory.appCache;
      case 'tempfiles': return JunkCategory.tempFiles;
      case 'logfiles': return JunkCategory.logFiles;
      case 'crashdumps': return JunkCategory.crashDumps;
      case 'emptyfolders': return JunkCategory.emptyFolders;
      case 'duplicatemedia': return JunkCategory.duplicateMedia;
      default: return JunkCategory.tempFiles;
    }
  }

  static FileRiskLevel _riskFromString(String val) {
    switch (val.toLowerCase()) {
      case 'safetopurge': return FileRiskLevel.safeToPurge;
      case 'reviewrecommended': return FileRiskLevel.reviewRecommended;
      default: return FileRiskLevel.protectedCritical;
    }
  }
}

class ScanSummary {
  final int totalFilesChecked;
  final List<ScannedItem> candidateItems;
  final int totalReclaimableBytes;
  final int scanDurationMs;

  ScanSummary({
    required this.totalFilesChecked,
    required this.candidateItems,
    required this.totalReclaimableBytes,
    required this.scanDurationMs,
  });

  factory ScanSummary.fromJson(Map<String, dynamic> json) {
    final list = (json['candidate_items'] as List<dynamic>? ?? [])
        .map((e) => ScannedItem.fromJson(e as Map<String, dynamic>))
        .toList();

    return ScanSummary(
      totalFilesChecked: json['total_files_checked'] as int? ?? 0,
      candidateItems: list,
      totalReclaimableBytes: json['total_reclaimable_bytes'] as int? ?? 0,
      scanDurationMs: json['scan_duration_ms'] as int? ?? 0,
    );
  }
}
