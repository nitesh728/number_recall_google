# Number Recall

A production-quality Android number memory and brain-training game built with Flutter.

## Features
- **Offline Core Gameplay:** Random 10-digit number generation, decimal countdown timer, custom numeric keypad, validation, statistics, achievements, and virtual coins all work 100% offline.
- **Exact Progressive Difficulty:**
  - Rounds 1–5: `8.0s`
  - Rounds 6–35: decreases by `0.5s` every 5 rounds down to `5.0s`
  - Rounds 36+: decreases by `0.1s` every 5 rounds with no artificial floor (`4.9s`, `4.8s`, ..., `4.0s`, `3.9s`, `3.8s`, ...)
- **Virtual Coin Economy:** Start with `250` coins, `-50` per round, `+100` on win, `+250` per completed rewarded ad. Non-negative balance enforced centrally.
- **Google AdMob Integration:** Adaptive Banner ads (Home, Statistics, Settings) and Rewarded ads (Out-of-Coins popup) using official test ad unit IDs. No interstitial or app-open ads.
- **Premium Dark-First UI:** Deep navy/near-black surfaces with purple and electric cyan accents, plus full Light and System theme support.

## Project Structure
```
lib/
  core/
    constants/app_constants.dart
    theme/app_theme.dart
    utils/difficulty_calculator.dart
    utils/number_generator.dart
  models/
    achievement.dart
    app_settings.dart
    game_stats.dart
  screens/
    home_screen.dart
    legal_screen.dart
    memorization_screen.dart
    recall_screen.dart
    result_screen.dart
    settings_screen.dart
    statistics_screen.dart
  services/
    ad_service.dart
    audio_haptic_service.dart
    coin_service.dart
    game_controller.dart
    storage_service.dart
  widgets/
    banner_ad_widget.dart
    coin_badge.dart
    custom_numeric_keypad.dart
    out_of_coins_dialog.dart
  main.dart
```

## Before Google Play Release
1. **AdMob IDs:** Replace the Google test App ID in `android/app/src/main/AndroidManifest.xml` (`com.google.android.gms.ads.APPLICATION_ID`) and test unit IDs in `lib/core/constants/app_constants.dart` (`bannerAdUnitId`, `rewardedAdUnitId`) with your production AdMob IDs.
2. **Legal URLs:** Update `privacyPolicyUrl`, `termsConditionsUrl`, and `supportEmail` in `lib/core/constants/app_constants.dart`.
3. **Release Signing:** Configure a release keystore in `android/app/build.gradle.kts`.

## Build Commands
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
