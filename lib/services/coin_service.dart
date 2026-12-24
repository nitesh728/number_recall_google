import 'package:number_recall/core/constants/app_constants.dart';
import 'package:number_recall/models/game_stats.dart';

/// Centralized virtual coin ledger.
///
/// Coins are virtual entertainment points only and can never go negative.
/// All coin mutations pass through this service to prevent UI-level tampering
/// or duplicate transactions.
class CoinService {
  const CoinService();

  bool canAffordRound(GameStats stats) {
    return stats.coinBalance >= AppConstants.roundCostCoins;
  }

  /// Deducts the round entry fee (50 coins). Throws if balance is insufficient.
  GameStats deductRoundEntry(GameStats stats) {
    if (!canAffordRound(stats)) {
      throw StateError('Insufficient coins to start round.');
    }
    final nextBalance = stats.coinBalance - AppConstants.roundCostCoins;
    assert(nextBalance >= 0);
    return stats.copyWith(
      coinBalance: nextBalance < 0 ? 0 : nextBalance,
      totalCoinsSpent: stats.totalCoinsSpent + AppConstants.roundCostCoins,
    );
  }

  /// Credits the round win reward (+100 coins).
  GameStats creditRoundWin(GameStats stats) {
    return stats.copyWith(
      coinBalance: stats.coinBalance + AppConstants.roundWinRewardCoins,
      totalCoinsEarned:
          stats.totalCoinsEarned + AppConstants.roundWinRewardCoins,
    );
  }

  /// Credits the rewarded advertisement reward (+250 coins).
  GameStats creditRewardedAd(GameStats stats) {
    return stats.copyWith(
      coinBalance: stats.coinBalance + AppConstants.rewardedAdCoins,
      totalCoinsEarned: stats.totalCoinsEarned + AppConstants.rewardedAdCoins,
      totalRewardedAdsCompleted: stats.totalRewardedAdsCompleted + 1,
    );
  }
}
