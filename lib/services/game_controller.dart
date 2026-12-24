import 'package:flutter/foundation.dart';
import 'package:number_recall/core/utils/difficulty_calculator.dart';
import 'package:number_recall/core/utils/number_generator.dart';
import 'package:number_recall/models/achievement.dart';
import 'package:number_recall/models/app_settings.dart';
import 'package:number_recall/models/game_stats.dart';
import 'package:number_recall/services/audio_haptic_service.dart';
import 'package:number_recall/services/coin_service.dart';
import 'package:number_recall/services/storage_service.dart';

/// Represents a single active or completed round session.
class RoundSession {
  final int roundNumber;
  final String targetNumber;
  final Duration memorizationDuration;
  final String difficultyLabel;

  const RoundSession({
    required this.roundNumber,
    required this.targetNumber,
    required this.memorizationDuration,
    required this.difficultyLabel,
  });
}

/// Result returned after submitting a recall answer.
class RoundOutcome {
  final bool isSuccess;
  final int roundPlayed;
  final String targetNumber;
  final String submittedNumber;
  final int coinsEarned;
  final int updatedBalance;
  final int nextRound;
  final List<Achievement> newlyUnlockedAchievements;

  const RoundOutcome({
    required this.isSuccess,
    required this.roundPlayed,
    required this.targetNumber,
    required this.submittedNumber,
    required this.coinsEarned,
    required this.updatedBalance,
    required this.nextRound,
    required this.newlyUnlockedAchievements,
  });
}

/// Central state controller for Number Recall.
class GameController extends ChangeNotifier {
  final StorageService _storage;
  final CoinService _coinService;
  final AudioHapticService _audioHaptic;

  GameStats _stats;
  AppSettings _settings;

  bool _isStartingRound = false;
  bool _hasActiveRound = false;
  bool _hasSubmittedCurrentRound = false;
  RoundSession? _activeSession;
  bool _recoveredFromIncompleteRound = false;

  GameController({
    required StorageService storage,
    required this._audioHaptic,
    this._coinService = const CoinService(),
  })  : _storage = storage,
        _stats = storage.loadStats(),
        _settings = storage.loadSettings() {
    _audioHaptic.updatePreferences(
      sound: _settings.soundEnabled,
      haptics: _settings.hapticsEnabled,
    );

    // Handle unexpected closure during an active round safely:
    // Clear the flag without granting any coins or rewards.
    if (_storage.hasIncompleteRound()) {
      _recoveredFromIncompleteRound = true;
      _storage.setActiveRoundInProgress(false);
    }
  }

  GameStats get stats => _stats;
  AppSettings get settings => _settings;
  bool get canAffordRound => _coinService.canAffordRound(_stats);
  bool get hasActiveRound => _hasActiveRound;
  RoundSession? get activeSession => _activeSession;
  bool get recoveredFromIncompleteRound => _recoveredFromIncompleteRound;

  void dismissRecoveryNotice() {
    if (_recoveredFromIncompleteRound) {
      _recoveredFromIncompleteRound = false;
      notifyListeners();
    }
  }

  /// Starts a new round if the player has >= 50 coins and no round is already starting.
  /// Returns the [RoundSession], or null if insufficient coins or locked.
  Future<RoundSession?> startRound() async {
    if (_isStartingRound || _hasActiveRound) return null;
    if (!canAffordRound) return null;

    _isStartingRound = true;
    try {
      final round = _stats.currentRound;
      _stats = _coinService.deductRoundEntry(_stats);
      await _storage.saveStats(_stats);
      await _storage.setActiveRoundInProgress(true);

      final session = RoundSession(
        roundNumber: round,
        targetNumber: NumberGenerator.generateTenDigitNumber(),
        memorizationDuration: DifficultyCalculator.durationForRound(round),
        difficultyLabel: DifficultyCalculator.difficultyLabelForRound(round),
      );

      _activeSession = session;
      _hasActiveRound = true;
      _hasSubmittedCurrentRound = false;
      notifyListeners();
      return session;
    } finally {
      _isStartingRound = false;
    }
  }

  /// Validates the player's submitted 10-digit answer.
  /// Prevents duplicate submissions for the same round.
  Future<RoundOutcome?> submitAnswer(String submittedDigits) async {
    final session = _activeSession;
    if (!_hasActiveRound || session == null || _hasSubmittedCurrentRound) {
      return null;
    }

    _hasSubmittedCurrentRound = true;
    _hasActiveRound = false;
    _activeSession = null;

    final cleanInput = submittedDigits.trim();
    final isSuccess = cleanInput.length == 10 && cleanInput == session.targetNumber;

    int coinsEarned = 0;
    GameStats updated = _stats;

    if (isSuccess) {
      updated = _coinService.creditRoundWin(updated);
      coinsEarned = updated.coinBalance - _stats.coinBalance;
      final nextStreak = updated.currentStreak + 1;
      final nextBestStreak =
          nextStreak > updated.bestStreak ? nextStreak : updated.bestStreak;
      final nextRound = session.roundNumber + 1;
      final nextHighest =
          nextRound > updated.highestRound ? nextRound : updated.highestRound;

      updated = updated.copyWith(
        currentRound: nextRound,
        highestRound: nextHighest,
        totalRoundsPlayed: updated.totalRoundsPlayed + 1,
        successfulRounds: updated.successfulRounds + 1,
        currentStreak: nextStreak,
        bestStreak: nextBestStreak,
        recentResults: _appendRecent(updated.recentResults, true),
      );
      _audioHaptic.playSuccess();
    } else {
      updated = updated.copyWith(
        totalRoundsPlayed: updated.totalRoundsPlayed + 1,
        failedRounds: updated.failedRounds + 1,
        currentStreak: 0,
        recentResults: _appendRecent(updated.recentResults, false),
      );
      _audioHaptic.playFail();
    }

    final newlyUnlocked = _evaluateAchievements(updated);
    if (newlyUnlocked.isNotEmpty) {
      updated = updated.copyWith(
        unlockedAchievementIds: [
          ...updated.unlockedAchievementIds,
          ...newlyUnlocked.map((a) => a.id),
        ],
      );
    }

    _stats = updated;
    await _storage.saveStats(_stats);
    await _storage.setActiveRoundInProgress(false);
    notifyListeners();

    return RoundOutcome(
      isSuccess: isSuccess,
      roundPlayed: session.roundNumber,
      targetNumber: session.targetNumber,
      submittedNumber: cleanInput,
      coinsEarned: coinsEarned,
      updatedBalance: _stats.coinBalance,
      nextRound: _stats.currentRound,
      newlyUnlockedAchievements: newlyUnlocked,
    );
  }

  /// Aborts an active round safely without granting any coins or rewards.
  Future<void> abortActiveRound() async {
    if (!_hasActiveRound) return;
    _hasActiveRound = false;
    _hasSubmittedCurrentRound = false;
    _activeSession = null;
    await _storage.setActiveRoundInProgress(false);
    notifyListeners();
  }

  /// Grants +250 coins after a verified rewarded advertisement completion.
  Future<void> grantRewardedAdCoins() async {
    var updated = _coinService.creditRewardedAd(_stats);
    final newlyUnlocked = _evaluateAchievements(updated);
    if (newlyUnlocked.isNotEmpty) {
      updated = updated.copyWith(
        unlockedAchievementIds: [
          ...updated.unlockedAchievementIds,
          ...newlyUnlocked.map((a) => a.id),
        ],
      );
    }
    _stats = updated;
    await _storage.saveStats(_stats);
    _audioHaptic.playCoin();
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    _settings = newSettings;
    _audioHaptic.updatePreferences(
      sound: _settings.soundEnabled,
      haptics: _settings.hapticsEnabled,
    );
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> resetProgress() async {
    _hasActiveRound = false;
    _hasSubmittedCurrentRound = false;
    _activeSession = null;
    await _storage.resetProgress();
    _stats = GameStats.initial();
    notifyListeners();
  }

  List<bool> _appendRecent(List<bool> current, bool outcome) {
    final next = [...current, outcome];
    if (next.length > 12) {
      return next.sublist(next.length - 12);
    }
    return next;
  }

  List<Achievement> _evaluateAchievements(GameStats candidate) {
    final existing = candidate.unlockedAchievementIds.toSet();
    return Achievement.all
        .where((a) => !existing.contains(a.id) && a.condition(candidate))
        .toList();
  }
}
