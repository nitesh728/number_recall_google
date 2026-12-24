import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:number_recall/core/constants/app_constants.dart';

/// Manages Google AdMob initialization, adaptive banners, and rewarded ads.
///
/// Strictly uses ONLY Banner and Rewarded ad formats.
/// No interstitial or app-open ads are ever loaded or shown.
class AdService extends ChangeNotifier {
  bool _isInitialized = false;
  bool _isLoadingRewarded = false;
  bool _isShowingRewarded = false;
  RewardedAd? _rewardedAd;
  String? _lastError;

  bool get isRewardedAdReady => _rewardedAd != null && !_isShowingRewarded;
  bool get isLoadingRewarded => _isLoadingRewarded;
  bool get isShowingRewarded => _isShowingRewarded;
  String? get lastError => _lastError;

  Future<void> initialize() async {
    if (_isInitialized || kIsWeb) return;
    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      preloadRewardedAd();
    } catch (e) {
      // Offline or SDK unavailable: fail silently so offline gameplay is never blocked.
      _lastError = 'Ads unavailable offline';
    }
  }

  void preloadRewardedAd() {
    if (kIsWeb || _isLoadingRewarded || _rewardedAd != null) return;
    final unitId = AppConstants.rewardedAdUnitId;
    if (unitId.isEmpty) return;

    _isLoadingRewarded = true;
    _lastError = null;
    notifyListeners();

    RewardedAd.load(
      adUnitId: unitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          _rewardedAd = ad;
          _isLoadingRewarded = false;
          _lastError = null;
          notifyListeners();
        },
        onAdFailedToLoad: (LoadAdError error) {
          _rewardedAd = null;
          _isLoadingRewarded = false;
          _lastError = 'Ad could not be loaded right now.';
          notifyListeners();
        },
      ),
    );
  }

  /// Shows a rewarded ad and returns true ONLY if the official reward callback fires.
  /// Prevents multiple simultaneous rewarded ads and duplicate reward grants.
  Future<bool> showRewardedAd({
    required void Function() onRewardEarned,
  }) async {
    if (_isShowingRewarded) return false;

    if (_rewardedAd == null) {
      preloadRewardedAd();
      return false;
    }

    final ad = _rewardedAd!;
    _rewardedAd = null;
    _isShowingRewarded = true;
    notifyListeners();

    final completer = Completer<bool>();
    bool rewardGranted = false;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (RewardedAd ad) {
        ad.dispose();
        _isShowingRewarded = false;
        preloadRewardedAd();
        notifyListeners();
        if (!completer.isCompleted) {
          completer.complete(rewardGranted);
        }
      },
      onAdFailedToShowFullScreenContent: (RewardedAd ad, AdError error) {
        ad.dispose();
        _isShowingRewarded = false;
        _lastError = 'Unable to display the ad right now.';
        preloadRewardedAd();
        notifyListeners();
        if (!completer.isCompleted) {
          completer.complete(false);
        }
      },
    );

    ad.show(
      onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
        if (!rewardGranted) {
          rewardGranted = true;
          onRewardEarned();
        }
      },
    );

    return completer.future;
  }

  @override
  void dispose() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
    super.dispose();
  }
}
