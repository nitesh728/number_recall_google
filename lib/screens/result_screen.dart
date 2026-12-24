import 'package:material_ui/material_ui.dart';
import 'package:number_recall/core/theme/app_theme.dart';
import 'package:number_recall/core/utils/difficulty_calculator.dart';
import 'package:number_recall/core/utils/number_generator.dart';
import 'package:number_recall/screens/memorization_screen.dart';
import 'package:number_recall/services/ad_service.dart';
import 'package:number_recall/services/audio_haptic_service.dart';
import 'package:number_recall/services/game_controller.dart';
import 'package:number_recall/widgets/coin_badge.dart';
import 'package:number_recall/widgets/out_of_coins_dialog.dart';

class ResultScreen extends StatefulWidget {
  final RoundOutcome outcome;
  final GameController controller;
  final AdService adService;
  final AudioHapticService audioHaptic;

  const ResultScreen({
    super.key,
    required this.outcome,
    required this.controller,
    required this.adService,
    required this.audioHaptic,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _isContinuing = false;

  Future<void> _handleContinue() async {
    if (_isContinuing) return;
    widget.audioHaptic.playTap();

    if (!widget.controller.canAffordRound) {
      final earned = await OutOfCoinsDialog.show(
        context,
        controller: widget.controller,
        adService: widget.adService,
      );
      if (!earned || !mounted) return;
    }

    _isContinuing = true;
    try {
      final session = await widget.controller.startRound();
      if (session == null || !mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => MemorizationScreen(
            session: session,
            controller: widget.controller,
            adService: widget.adService,
            audioHaptic: widget.audioHaptic,
          ),
        ),
      );
    } finally {
      _isContinuing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outcome = widget.outcome;
    final nextDuration =
        DifficultyCalculator.formattedDurationForRound(outcome.nextRound);

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final stats = widget.controller.stats;

        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Round #${outcome.roundPlayed}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          CoinBadge(coins: stats.coinBalance),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Center(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.4, end: 1.0),
                          duration: const Duration(milliseconds: 420),
                          curve: Curves.elasticOut,
                          builder: (context, scale, child) =>
                              Transform.scale(scale: scale, child: child),
                          child: Container(
                            width: 92,
                            height: 92,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: (outcome.isSuccess
                                      ? AppColors.success
                                      : AppColors.danger)
                                  .withValues(alpha: 0.16),
                              border: Border.all(
                                color: outcome.isSuccess
                                    ? AppColors.success
                                    : AppColors.danger,
                                width: 2.5,
                              ),
                            ),
                            child: Icon(
                              outcome.isSuccess
                                  ? Icons.check_rounded
                                  : Icons.close_rounded,
                              size: 50,
                              color: outcome.isSuccess
                                  ? AppColors.success
                                  : AppColors.danger,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        outcome.isSuccess ? 'Recall Perfect!' : 'Not Quite!',
                        style: Theme.of(context).textTheme.headlineLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        outcome.isSuccess
                            ? 'You memorized all 10 digits accurately.'
                            : 'Keep practicing — every round trains your memory.',
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      if (outcome.isSuccess)
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.gold.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.gold.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.monetization_on_rounded,
                                  color: AppColors.gold,
                                  size: 22,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '+${outcome.coinsEarned} Coins Earned',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.gold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      _buildAnswerComparisonCard(context, isDark),
                      const SizedBox(height: 14),
                      _buildNextRoundCard(
                        context,
                        isDark: isDark,
                        nextRound: outcome.nextRound,
                        nextDuration: nextDuration,
                        streak: stats.currentStreak,
                        accuracy: stats.successPercentage,
                      ),
                      if (outcome.newlyUnlockedAchievements.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        _buildUnlockedBanner(context, outcome),
                      ],
                      const SizedBox(height: 26),
                      SizedBox(
                        height: 56,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.purple.withValues(alpha: 0.35),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: _handleContinue,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: Text(
                              outcome.isSuccess
                                  ? 'CONTINUE TO ROUND #${outcome.nextRound}'
                                  : 'TRY ROUND #${outcome.nextRound} AGAIN',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 50,
                        child: OutlinedButton(
                          onPressed: () {
                            widget.audioHaptic.playTap();
                            Navigator.of(context).pop();
                          },
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            side: BorderSide(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder,
                            ),
                          ),
                          child: const Text(
                            'Back to Home',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnswerComparisonCard(BuildContext context, bool isDark) {
    final target = widget.outcome.targetNumber;
    final submitted = widget.outcome.submittedNumber;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Text(
              'Correct Number',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 6),
            Text(
              NumberGenerator.formatForDisplay(target),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
                fontFeatures: [FontFeature.tabularFigures()],
                color: AppColors.success,
              ),
            ),
            if (!widget.outcome.isSuccess) ...[
              const SizedBox(height: 14),
              Divider(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
              const SizedBox(height: 12),
              Text(
                'Your Answer',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                children: [
                  for (int i = 0; i < 10; i++) ...[
                    if (i == 3 || i == 6) const SizedBox(width: 8),
                    Text(
                      i < submitted.length ? submitted[i] : '-',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: (i < submitted.length &&
                                i < target.length &&
                                submitted[i] == target[i])
                            ? AppColors.success
                            : AppColors.danger,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNextRoundCard(
    BuildContext context, {
    required bool isDark,
    required int nextRound,
    required String nextDuration,
    required int streak,
    required double accuracy,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _MiniInfo(
              label: 'Next Round',
              value: '#$nextRound ($nextDuration)',
              color: AppColors.cyanBright,
            ),
            _MiniInfo(
              label: 'Streak',
              value: '$streak',
              color: AppColors.gold,
            ),
            _MiniInfo(
              label: 'Accuracy',
              value: '${accuracy.toStringAsFixed(0)}%',
              color: AppColors.purpleLight,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnlockedBanner(BuildContext context, RoundOutcome outcome) {
    return Card(
      color: AppColors.purple.withValues(alpha: 0.16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.workspace_premium_rounded, color: AppColors.gold),
                SizedBox(width: 8),
                Text(
                  'Achievement Unlocked!',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (final a in outcome.newlyUnlockedAchievements)
              Text(
                '${a.title} — ${a.description}',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniInfo({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}
