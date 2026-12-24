import 'package:number_recall/core/constants/app_constants.dart';

/// Persistent player statistics and progression state.
class GameStats {
  final int coinBalance;
  final int currentRound;
  final int highestRound;
  final int totalRoundsPlayed;
  final int successfulRounds;
  final int failedRounds;
  final int currentStreak;
  final int bestStreak;
  final int totalCoinsEarned;
  final int totalCoinsSpent;
  final int totalRewardedAdsCompleted;
  final List<String> unlockedAchievementIds;
  final List<bool> recentResults; // Most recent 12 round outcomes (true=win, false=loss)

  const GameStats({
    required this.coinBalance,
    required this.currentRound,
    required this.highestRound,
    required this.totalRoundsPlayed,
    required this.successfulRounds,
    required this.failedRounds,
    required this.currentStreak,
    required this.bestStreak,
    required this.totalCoinsEarned,
    required this.totalCoinsSpent,
    required this.totalRewardedAdsCompleted,
    required this.unlockedAchievementIds,
    required this.recentResults,
  });

  factory GameStats.initial() {
    return const GameStats(
      coinBalance: AppConstants.startingCoins,
      currentRound: 1,
      highestRound: 1,
      totalRoundsPlayed: 0,
      successfulRounds: 0,
      failedRounds: 0,
      currentStreak: 0,
      bestStreak: 0,
      totalCoinsEarned: AppConstants.startingCoins,
      totalCoinsSpent: 0,
      totalRewardedAdsCompleted: 0,
      unlockedAchievementIds: [],
      recentResults: [],
    );
  }

  double get successPercentage {
    if (totalRoundsPlayed == 0) return 0.0;
    return (successfulRounds / totalRoundsPlayed) * 100.0;
  }

  GameStats copyWith({
    int? coinBalance,
    int? currentRound,
    int? highestRound,
    int? totalRoundsPlayed,
    int? successfulRounds,
    int? failedRounds,
    int? currentStreak,
    int? bestStreak,
    int? totalCoinsEarned,
    int? totalCoinsSpent,
    int? totalRewardedAdsCompleted,
    List<String>? unlockedAchievementIds,
    List<bool>? recentResults,
  }) {
    return GameStats(
      coinBalance: (coinBalance ?? this.coinBalance).clamp(0, 1 << 30),
      currentRound: currentRound ?? this.currentRound,
      highestRound: highestRound ?? this.highestRound,
      totalRoundsPlayed: totalRoundsPlayed ?? this.totalRoundsPlayed,
      successfulRounds: successfulRounds ?? this.successfulRounds,
      failedRounds: failedRounds ?? this.failedRounds,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      totalCoinsEarned: totalCoinsEarned ?? this.totalCoinsEarned,
      totalCoinsSpent: totalCoinsSpent ?? this.totalCoinsSpent,
      totalRewardedAdsCompleted:
          totalRewardedAdsCompleted ?? this.totalRewardedAdsCompleted,
      unlockedAchievementIds:
          unlockedAchievementIds ?? this.unlockedAchievementIds,
      recentResults: recentResults ?? this.recentResults,
    );
  }
}
