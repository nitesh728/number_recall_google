import 'package:material_ui/material_ui.dart';
import 'package:number_recall/core/constants/app_constants.dart';
import 'package:number_recall/models/app_settings.dart';
import 'package:number_recall/models/game_stats.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight local persistence service backed by SharedPreferences.
class StorageService {
  static const _kCoinBalance = 'nr_coin_balance';
  static const _kCurrentRound = 'nr_current_round';
  static const _kHighestRound = 'nr_highest_round';
  static const _kTotalRounds = 'nr_total_rounds';
  static const _kSuccessRounds = 'nr_success_rounds';
  static const _kFailedRounds = 'nr_failed_rounds';
  static const _kCurrentStreak = 'nr_current_streak';
  static const _kBestStreak = 'nr_best_streak';
  static const _kTotalCoinsEarned = 'nr_total_coins_earned';
  static const _kTotalCoinsSpent = 'nr_total_coins_spent';
  static const _kTotalRewardedAds = 'nr_total_rewarded_ads';
  static const _kAchievements = 'nr_achievements';
  static const _kRecentResults = 'nr_recent_results';

  static const _kSoundEnabled = 'nr_sound_enabled';
  static const _kHapticsEnabled = 'nr_haptics_enabled';
  static const _kThemeMode = 'nr_theme_mode';

  static const _kActiveRoundFlag = 'nr_active_round_in_progress';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  GameStats loadStats() {
    final recentRaw = _prefs.getStringList(_kRecentResults) ?? const [];
    final recent = recentRaw.map((e) => e == '1').toList();

    return GameStats(
      coinBalance:
          (_prefs.getInt(_kCoinBalance) ?? AppConstants.startingCoins)
              .clamp(0, 1 << 30),
      currentRound: (_prefs.getInt(_kCurrentRound) ?? 1).clamp(1, 1 << 20),
      highestRound: (_prefs.getInt(_kHighestRound) ?? 1).clamp(1, 1 << 20),
      totalRoundsPlayed:
          (_prefs.getInt(_kTotalRounds) ?? 0).clamp(0, 1 << 30),
      successfulRounds:
          (_prefs.getInt(_kSuccessRounds) ?? 0).clamp(0, 1 << 30),
      failedRounds: (_prefs.getInt(_kFailedRounds) ?? 0).clamp(0, 1 << 30),
      currentStreak: (_prefs.getInt(_kCurrentStreak) ?? 0).clamp(0, 1 << 20),
      bestStreak: (_prefs.getInt(_kBestStreak) ?? 0).clamp(0, 1 << 20),
      totalCoinsEarned:
          (_prefs.getInt(_kTotalCoinsEarned) ?? AppConstants.startingCoins)
              .clamp(0, 1 << 30),
      totalCoinsSpent:
          (_prefs.getInt(_kTotalCoinsSpent) ?? 0).clamp(0, 1 << 30),
      totalRewardedAdsCompleted:
          (_prefs.getInt(_kTotalRewardedAds) ?? 0).clamp(0, 1 << 30),
      unlockedAchievementIds: _prefs.getStringList(_kAchievements) ?? const [],
      recentResults: recent,
    );
  }

  Future<void> saveStats(GameStats stats) async {
    await Future.wait([
      _prefs.setInt(_kCoinBalance, stats.coinBalance.clamp(0, 1 << 30)),
      _prefs.setInt(_kCurrentRound, stats.currentRound),
      _prefs.setInt(_kHighestRound, stats.highestRound),
      _prefs.setInt(_kTotalRounds, stats.totalRoundsPlayed),
      _prefs.setInt(_kSuccessRounds, stats.successfulRounds),
      _prefs.setInt(_kFailedRounds, stats.failedRounds),
      _prefs.setInt(_kCurrentStreak, stats.currentStreak),
      _prefs.setInt(_kBestStreak, stats.bestStreak),
      _prefs.setInt(_kTotalCoinsEarned, stats.totalCoinsEarned),
      _prefs.setInt(_kTotalCoinsSpent, stats.totalCoinsSpent),
      _prefs.setInt(_kTotalRewardedAds, stats.totalRewardedAdsCompleted),
      _prefs.setStringList(_kAchievements, stats.unlockedAchievementIds),
      _prefs.setStringList(
        _kRecentResults,
        stats.recentResults.map((w) => w ? '1' : '0').toList(),
      ),
    ]);
  }

  AppSettings loadSettings() {
    final themeIndex = _prefs.getInt(_kThemeMode);
    ThemeMode mode = ThemeMode.dark;
    if (themeIndex != null &&
        themeIndex >= 0 &&
        themeIndex < ThemeMode.values.length) {
      mode = ThemeMode.values[themeIndex];
    }

    return AppSettings(
      soundEnabled: _prefs.getBool(_kSoundEnabled) ?? true,
      hapticsEnabled: _prefs.getBool(_kHapticsEnabled) ?? true,
      themeMode: mode,
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    await Future.wait([
      _prefs.setBool(_kSoundEnabled, settings.soundEnabled),
      _prefs.setBool(_kHapticsEnabled, settings.hapticsEnabled),
      _prefs.setInt(_kThemeMode, settings.themeMode.index),
    ]);
  }

  bool hasIncompleteRound() => _prefs.getBool(_kActiveRoundFlag) ?? false;

  Future<void> setActiveRoundInProgress(bool active) async {
    await _prefs.setBool(_kActiveRoundFlag, active);
  }

  Future<void> resetProgress() async {
    final initial = GameStats.initial();
    await saveStats(initial);
    await setActiveRoundInProgress(false);
  }
}
