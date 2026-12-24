import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

/// Central configuration constants for Number Recall.
class AppConstants {
  AppConstants._();

  static const String appName = 'Number Recall';
  static const String packageName = 'com.nitesh728.number_recall';

  // Virtual Coin Economy
  static const int startingCoins = 250;
  static const int roundCostCoins = 50;
  static const int roundWinRewardCoins = 100;
  static const int rewardedAdCoins = 250;

  // Gameplay
  static const int numberLength = 10;

  // Configurable Legal & Support URLs
  // PRODUCTION_RELEASE_NOTE: Replace these URLs with your published website URLs before Play Store release.
  static const String privacyPolicyUrl = 'https://nitesh728.github.io/number-recall/privacy-policy';
  static const String termsConditionsUrl = 'https://nitesh728.github.io/number-recall/terms';
  static const String supportEmail = 'support@nitesh728.com';

  // Google AdMob Test Ad Unit IDs (Official Google Test IDs)
  // PRODUCTION_RELEASE_NOTE: Replace these test ad unit IDs with your real AdMob unit IDs before release.
  static String get bannerAdUnitId {
    if (kIsWeb) return '';
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/6300978111';
    }
    return '';
  }

  static String get rewardedAdUnitId {
    if (kIsWeb) return '';
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/5224354917';
    }
    return '';
  }
}
