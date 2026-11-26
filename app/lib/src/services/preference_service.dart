import 'package:shared_preferences/shared_preferences.dart';

class PreferenceService {
  static final PreferenceService instance = PreferenceService._internal();
  PreferenceService._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // --- LEGAL CONSENT ---
  bool get hasAcceptedLegalConsent => _prefs?.getBool('has_accepted_legal') ?? false;
  Future<void> setLegalConsent(bool accepted) async {
    await _prefs?.setBool('has_accepted_legal', accepted);
  }

  // --- PRO / AD-FREE SUBSCRIPTION ---
  bool get isProUser => _prefs?.getBool('is_pro_user') ?? false;
  Future<void> setProUser(bool isPro) async {
    await _prefs?.setBool('is_pro_user', isPro);
  }

  // --- SAFETY & CLEAN CONFIG ---
  int get minAgeDays => _prefs?.getInt('min_age_days') ?? 7;
  Future<void> setMinAgeDays(int days) async {
    await _prefs?.setInt('min_age_days', days);
  }

  bool get isDryRunDefault => _prefs?.getBool('dry_run_default') ?? true;
  Future<void> setDryRunDefault(bool val) async {
    await _prefs?.setBool('dry_run_default', val);
  }

  // --- LIFETIME STATS & TELEMETRY ---
  int get totalBytesReclaimedLifetime => _prefs?.getInt('lifetime_freed_bytes') ?? 0;
  int get totalCleanSessions => _prefs?.getInt('total_clean_sessions') ?? 0;

  Future<void> recordCleanSession(int bytesFreed) async {
    final current = totalBytesReclaimedLifetime;
    final sessions = totalCleanSessions;
    await _prefs?.setInt('lifetime_freed_bytes', current + bytesFreed);
    await _prefs?.setInt('total_clean_sessions', sessions + 1);
    await _prefs?.setString('last_clean_date', DateTime.now().toIso8601String());
  }

  String? get lastCleanDateString => _prefs?.getString('last_clean_date');
}
