import 'package:material_ui/material_ui.dart';
import 'package:number_recall/core/theme/app_theme.dart';
import 'package:number_recall/core/utils/difficulty_calculator.dart';
import 'package:number_recall/models/achievement.dart';
import 'package:number_recall/services/game_controller.dart';
import 'package:number_recall/widgets/banner_ad_widget.dart';

class StatisticsScreen extends StatelessWidget {
  final GameController controller;

  const StatisticsScreen({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final stats = controller.stats;
        final winRate = stats.successPercentage;
        final unlockedIds = stats.unlockedAchievementIds.toSet();

        return Scaffold(
          appBar: AppBar(title: const Text('Statistics')),
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildAccuracyHeroCard(
                              context,
                              isDark: isDark,
                              winRate: winRate,
                              totalPlayed: stats.totalRoundsPlayed,
                              wins: stats.successfulRounds,
                              losses: stats.failedRounds,
                            ),
                            const SizedBox(height: 16),
                            _buildRecentPerformanceCard(
                              context,
                              isDark: isDark,
                              recentResults: stats.recentResults,
                            ),
                            const SizedBox(height: 16),
                            _buildMetricsGrid(context, stats),
                            const SizedBox(height: 16),
                            _buildAchievementsCard(
                              context,
                              isDark: isDark,
                              unlockedIds: unlockedIds,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const BannerAdWidget(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAccuracyHeroCard(
    BuildContext context, {
    required bool isDark,
    required double winRate,
    required int totalPlayed,
    required int wins,
    required int losses,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            SizedBox(
              width: 92,
              height: 92,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 92,
                    height: 92,
                    child: CircularProgressIndicator(
                      value: totalPlayed == 0 ? 0 : (winRate / 100.0),
                      strokeWidth: 9,
                      strokeCap: StrokeCap.round,
                      backgroundColor:
                          isDark ? AppColors.darkSurface : AppColors.lightBg,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.cyanBright,
                      ),
                    ),
                  ),
                  Text(
                    '${winRate.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Success Rate',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    totalPlayed == 0
                        ? 'Play your first round to start tracking accuracy.'
                        : '$wins won out of $totalPlayed rounds ($losses failed)',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentPerformanceCard(
    BuildContext context, {
    required bool isDark,
    required List<bool> recentResults,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Rounds',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  recentResults.isEmpty
                      ? 'No data yet'
                      : 'Last ${recentResults.length}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (recentResults.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 18),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Complete rounds to see your win/loss streak chart.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            else
              SizedBox(
                height: 54,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (int i = 0; i < recentResults.length; i++) ...[
                      if (i > 0) const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: recentResults[i] ? 1.0 : 0.45,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: recentResults[i]
                                          ? AppColors.success
                                          : AppColors.danger,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              recentResults[i] ? 'W' : 'L',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: recentResults[i]
                                    ? AppColors.success
                                    : AppColors.danger,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(BuildContext context, dynamic stats) {
    final items = [
      _MetricData(
        label: 'Total Rounds',
        value: '${stats.totalRoundsPlayed}',
        icon: Icons.tag_rounded,
        color: AppColors.cyanBright,
      ),
      _MetricData(
        label: 'Successful',
        value: '${stats.successfulRounds}',
        icon: Icons.check_circle_outline_rounded,
        color: AppColors.success,
      ),
      _MetricData(
        label: 'Failed',
        value: '${stats.failedRounds}',
        icon: Icons.highlight_off_rounded,
        color: AppColors.danger,
      ),
      _MetricData(
        label: 'Highest Round',
        value:
            '#${stats.highestRound} (${DifficultyCalculator.formattedDurationForRound(stats.highestRound)})',
        icon: Icons.emoji_events_rounded,
        color: AppColors.purpleLight,
      ),
      _MetricData(
        label: 'Current Streak',
        value: '${stats.currentStreak}',
        icon: Icons.local_fire_department_rounded,
        color: AppColors.gold,
      ),
      _MetricData(
        label: 'Best Streak',
        value: '${stats.bestStreak}',
        icon: Icons.whatshot_rounded,
        color: AppColors.gold,
      ),
      _MetricData(
        label: 'Coins Earned',
        value: '${stats.totalCoinsEarned}',
        icon: Icons.savings_rounded,
        color: AppColors.success,
      ),
      _MetricData(
        label: 'Coins Spent',
        value: '${stats.totalCoinsSpent}',
        icon: Icons.shopping_bag_outlined,
        color: AppColors.purpleLight,
      ),
      _MetricData(
        label: 'Rewarded Ads',
        value: '${stats.totalRewardedAdsCompleted}',
        icon: Icons.ondemand_video_rounded,
        color: AppColors.cyanBright,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.75,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(item.icon, size: 17, color: item.color),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    item.value,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAchievementsCard(
    BuildContext context, {
    required bool isDark,
    required Set<String> unlockedIds,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'All Achievements',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            for (final achievement in Achievement.all)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: unlockedIds.contains(achievement.id)
                            ? AppColors.gold.withValues(alpha: 0.16)
                            : (isDark
                                ? AppColors.darkSurface
                                : AppColors.lightBg),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        achievement.icon,
                        size: 20,
                        color: unlockedIds.contains(achievement.id)
                            ? AppColors.gold
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            achievement.title,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          Text(
                            achievement.description,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      unlockedIds.contains(achievement.id)
                          ? Icons.check_circle_rounded
                          : Icons.lock_outline_rounded,
                      size: 20,
                      color: unlockedIds.contains(achievement.id)
                          ? AppColors.success
                          : (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MetricData {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
}
