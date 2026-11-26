import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static final AdService instance = AdService._internal();
  AdService._internal();

  bool _isInitialized = false;
  bool _isProUser = false; // When true, all ads are disabled
  int _cleanCyclesSinceLastAd = 0;
  DateTime? _lastInterstitialTime;

  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;
  bool _isInterstitialLoading = false;
  bool _isRewardedLoading = false;

  bool get isProUser => _isProUser;
  bool get isMobilePlatform => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  // --- OFFICIAL GOOGLE ADMOB TEST AD UNIT IDS ---
  String get bannerAdUnitId {
    if (kReleaseMode) {
      // Production IDs should be configured here or loaded via environment/remote config
      return Platform.isAndroid
          ? 'ca-app-pub-XXXXXXXXXX/YYYYYYYYYY'
          : 'ca-app-pub-XXXXXXXXXX/ZZZZZZZZZZ';
    }
    return Platform.isAndroid
        ? 'ca-app-pub-3940256099942544/6300978111' // Android Test Banner
        : 'ca-app-pub-3940256099942544/2934735716'; // iOS Test Banner
  }

  String get interstitialAdUnitId {
    if (kReleaseMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-XXXXXXXXXX/AAAAAAAAAA'
          : 'ca-app-pub-XXXXXXXXXX/BBBBBBBBBB';
    }
    return Platform.isAndroid
        ? 'ca-app-pub-3940256099942544/1033173712' // Android Test Interstitial
        : 'ca-app-pub-3940256099942544/4411468910'; // iOS Test Interstitial
  }

  String get rewardedAdUnitId {
    if (kReleaseMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-XXXXXXXXXX/CCCCCCCCCC'
          : 'ca-app-pub-XXXXXXXXXX/DDDDDDDDDD';
    }
    return Platform.isAndroid
        ? 'ca-app-pub-3940256099942544/5224354917' // Android Test Rewarded
        : 'ca-app-pub-3940256099942544/1712485313'; // iOS Test Rewarded
  }

  /// Initializes Google Mobile Ads SDK on supported platforms
  Future<void> initialize({bool isPro = false}) async {
    _isProUser = isPro;
    if (_isProUser || !isMobilePlatform) return;

    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      loadInterstitialAd();
      loadRewardedAd();
    } catch (e) {
      debugPrint("AdService: MobileAds initialization error: $e");
    }
  }

  void setProUser(bool value) {
    _isProUser = value;
    if (_isProUser) {
      _interstitialAd?.dispose();
      _interstitialAd = null;
      _rewardedAd?.dispose();
      _rewardedAd = null;
    }
  }

  // --- INTERSTITIAL ADS (WITH FREQUENCY CAPPING) ---
  void loadInterstitialAd() {
    if (_isProUser || !isMobilePlatform || _isInterstitialLoading || _interstitialAd != null) return;

    _isInterstitialLoading = true;
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialLoading = false;
        },
        onAdFailedToLoad: (error) {
          debugPrint('AdService: Interstitial failed to load: $error');
          _interstitialAd = null;
          _isInterstitialLoading = false;
        },
      ),
    );
  }

  /// Shows an interstitial ad following good UX policies:
  /// - Only shows after at least 2 clean cycles
  /// - Respects a minimum 3-minute cooldown between full-screen ads
  void showInterstitialIfEligible({VoidCallback? onDismissed}) {
    if (_isProUser || !isMobilePlatform) {
      onDismissed?.call();
      return;
    }

    _cleanCyclesSinceLastAd++;
    final now = DateTime.now();
    final cooldownPassed = _lastInterstitialTime == null ||
        now.difference(_lastInterstitialTime!) > const Duration(minutes: 3);

    if (_cleanCyclesSinceLastAd >= 2 && cooldownPassed && _interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _interstitialAd = null;
          _cleanCyclesSinceLastAd = 0;
          _lastInterstitialTime = DateTime.now();
          loadInterstitialAd(); // Preload next
          onDismissed?.call();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _interstitialAd = null;
          loadInterstitialAd();
          onDismissed?.call();
        },
      );

      _interstitialAd!.show();
    } else {
      onDismissed?.call();
    }
  }

  // --- REWARDED ADS (FOR DEEP SCAN / TURBO CLEAN) ---
  void loadRewardedAd() {
    if (_isProUser || !isMobilePlatform || _isRewardedLoading || _rewardedAd != null) return;

    _isRewardedLoading = true;
    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isRewardedLoading = false;
        },
        onAdFailedToLoad: (error) {
          debugPrint('AdService: Rewarded ad failed to load: $error');
          _rewardedAd = null;
          _isRewardedLoading = false;
        },
      ),
    );
  }

  void showRewardedAd({required Function(RewardItem reward) onEarnedReward, VoidCallback? onClosed}) {
    if (_isProUser || !isMobilePlatform) {
      // Pro users or desktop users get the feature immediately without watching ads
      onEarnedReward(RewardItem(1, "pro_bypass"));
      onClosed?.call();
      return;
    }

    if (_rewardedAd != null) {
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _rewardedAd = null;
          loadRewardedAd();
          onClosed?.call();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _rewardedAd = null;
          loadRewardedAd();
          onClosed?.call();
        },
      );

      _rewardedAd!.show(onUserEarnedReward: (ad, reward) {
        onEarnedReward(reward);
      });
    } else {
      loadRewardedAd();
      onClosed?.call();
    }
  }
}
