/// Calculates exact memorization durations and difficulty tiers for each round.
///
/// Schedule:
/// - Rounds 1–5:   8.0s
/// - Rounds 6–10:  7.5s
/// - Rounds 11–15: 7.0s
/// - Rounds 16–20: 6.5s
/// - Rounds 21–25: 6.0s
/// - Rounds 26–30: 5.5s
/// - Rounds 31–35: 5.0s
/// - Rounds 36+:   decreases by 0.1s every 5 rounds without an artificial floor
///   (e.g., 36–40: 4.9s, 41–45: 4.8s, ..., 81–85: 4.0s, 86–90: 3.9s, ...).
class DifficultyCalculator {
  DifficultyCalculator._();

  /// Returns exact memorization time in tenths of a second to avoid floating-point drift.
  static int memorizationTenthsForRound(int round) {
    final safeRound = round < 1 ? 1 : round;
    final tier = (safeRound - 1) ~/ 5; // 0 for 1-5, 1 for 6-10, etc.

    if (tier <= 6) {
      // 8.0s down to 5.0s in 0.5s (5 tenths) increments
      return 80 - (tier * 5);
    }

    // Tier 7 (rounds 36-40) -> 49 tenths (4.9s), decreasing by 1 tenth every 5 rounds
    final tenths = 50 - (tier - 6);
    // Keep at least 1 tenth (100ms) only if a player ever reaches round 280+ so timers remain valid.
    return tenths < 1 ? 1 : tenths;
  }

  /// Returns exact memorization duration for [round].
  static Duration durationForRound(int round) {
    final tenths = memorizationTenthsForRound(round);
    return Duration(milliseconds: tenths * 100);
  }

  /// Returns exact memorization seconds as a double (e.g. 8.0, 4.9, 3.6).
  static double secondsForRound(int round) {
    return memorizationTenthsForRound(round) / 10.0;
  }

  /// Formats the duration with 1 decimal place (e.g. "8.0s", "4.9s").
  static String formattedDurationForRound(int round) {
    return '${secondsForRound(round).toStringAsFixed(1)}s';
  }

  /// Returns a human-readable difficulty tier label for UI display.
  static String difficultyLabelForRound(int round) {
    final tenths = memorizationTenthsForRound(round);
    if (tenths >= 75) return 'Novice';
    if (tenths >= 60) return 'Focused';
    if (tenths >= 50) return 'Sharp';
    if (tenths >= 42) return 'Expert';
    if (tenths >= 35) return 'Master';
    return 'Grandmaster';
  }
}
