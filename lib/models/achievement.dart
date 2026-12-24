import 'package:material_ui/material_ui.dart';
import 'package:number_recall/models/game_stats.dart';

/// Lightweight achievement definition and evaluator.
class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final bool Function(GameStats stats) condition;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.condition,
  });

  static final List<Achievement> all = [
    Achievement(
      id: 'first_win',
      title: 'First Recall',
      description: 'Complete your first round successfully',
      icon: Icons.bolt_rounded,
      condition: (s) => s.successfulRounds >= 1,
    ),
    Achievement(
      id: 'streak_3',
      title: 'Hot Streak',
      description: 'Reach a 3-round winning streak',
      icon: Icons.local_fire_department_rounded,
      condition: (s) => s.bestStreak >= 3,
    ),
    Achievement(
      id: 'streak_10',
      title: 'Unstoppable',
      description: 'Reach a 10-round winning streak',
      icon: Icons.whatshot_rounded,
      condition: (s) => s.bestStreak >= 10,
    ),
    Achievement(
      id: 'round_10',
      title: 'Double Digits',
      description: 'Reach Round 10',
      icon: Icons.looks_one_rounded,
      condition: (s) => s.highestRound >= 10,
    ),
    Achievement(
      id: 'round_31',
      title: 'Speed Recall',
      description: 'Reach Round 31 (5.0s timer)',
      icon: Icons.speed_rounded,
      condition: (s) => s.highestRound >= 31,
    ),
    Achievement(
      id: 'round_50',
      title: 'Memory Master',
      description: 'Reach Round 50',
      icon: Icons.psychology_rounded,
      condition: (s) => s.highestRound >= 50,
    ),
    Achievement(
      id: 'coins_1000',
      title: 'Vault Builder',
      description: 'Earn 1,000 total coins',
      icon: Icons.savings_rounded,
      condition: (s) => s.totalCoinsEarned >= 1000,
    ),
    Achievement(
      id: 'rounds_25',
      title: 'Dedicated Mind',
      description: 'Play 25 total rounds',
      icon: Icons.workspace_premium_rounded,
      condition: (s) => s.totalRoundsPlayed >= 25,
    ),
  ];
}
