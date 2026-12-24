import 'package:material_ui/material_ui.dart';
import 'package:number_recall/core/constants/app_constants.dart';
import 'package:number_recall/core/theme/app_theme.dart';
import 'package:number_recall/core/utils/difficulty_calculator.dart';
import 'package:number_recall/models/achievement.dart';
import 'package:number_recall/screens/memorization_screen.dart';
import 'package:number_recall/screens/settings_screen.dart';
import 'package:number_recall/screens/statistics_screen.dart';
import 'package:number_recall/services/ad_service.dart';
import 'package:number_recall/services/audio_haptic_service.dart';
import 'package:number_recall/services/game_controller.dart';
import 'package:number_recall/widgets/banner_ad_widget.dart';
import 'package:number_recall/widgets/coin_badge.dart';
import 'package:number_recall/widgets/out_of_coins_dialog.dart';

class HomeScreen extends StatefulWidget {
  final GameController controller;
  final AdService adService;
  final AudioHapticService audioHaptic;

  const HomeScreen({
    super.key,
    required this.controller,
    required this.adService,
    required this.audioHaptic,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLaunchingRound = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.controller.recoveredFromIncompleteRound) {
        widget.controller.dismissRecoveryNotice();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Previous incomplete round was safely closed.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  Future<void> _handlePlayPressed() async {
    if (_isLaunchingRound) return;
    widget.audioHaptic.playTap();

    if (!widget.controller.canAffordRound) {
      final earnedCoins = await OutOfCoinsDialog.show(
        context,
        controller: widget.controller,
        adService: widget.adService,
      );
      if (!earnedCoins || !mounted) return;
    }

    _isLaunchingRound = true;
    try {
      final session = await widget.controller.startRound();
      if (session == null || !mounted) return;

      await Navigator.of(context).push(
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
      _isLaunchingRound = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final stats = widget.controller.stats;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final roundDuration =
            DifficultyCalculator.formattedDurationForRound(stats.currentRound);
        final difficultyLabel =
            DifficultyCalculator.difficultyLabelForRound(stats.currentRound);
        final unlockedSet = stats.unlockedAchievementIds.toSet();
        final unlockedCount = unlockedSet.length;
        final totalAchievements = Achievement.all.length;

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [const Color(0xFF0B1120), AppColors.darkBg]
                    : [const Color(0xFFEFF4FF), AppColors.lightBg],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildTopBar(context, stats.coinBalance),
                              const SizedBox(height: 22),
                              _buildHeroHeader(context, isDark),
                              const SizedBox(height: 22),
                              _buildRoundOverviewCard(
                                context,
                                isDark: isDark,
                                currentRound: stats.currentRound,
                                highestRound: stats.highestRound,
                                streak: stats.currentStreak,
                                durationText: roundDuration,
                                difficultyLabel: difficultyLabel,
                              ),
                              const SizedBox(height: 22),
                              _buildPlayButton(context, stats.coinBalance),
                              const SizedBox(height: 18),
                              _buildQuickActions(context, isDark),
                              const SizedBox(height: 20),
                              _buildAchievementsSection(
                                context,
                                isDark: isDark,
                                unlockedSet: unlockedSet,
                                unlockedCount: unlockedCount,
                                totalCount: totalAchievements,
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
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context, int coins) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.purple.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/app_logo.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              AppConstants.appName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    letterSpacing: -0.3,
                  ),
            ),
          ],
        ),
        CoinBadge(
          coins: coins,
          onTap: () {
            widget.audioHaptic.playTap();
            if (!widget.controller.canAffordRound) {
              OutOfCoinsDialog.show(
                context,
                controller: widget.controller,
                adService: widget.adService,
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Virtual coins: 50 to play a round, +100 on win!',
                  ),
                  behavior: SnackBarBehavior.floating,
                  duration: Duration(seconds: 2),
                ),
              );
            }
          },
        ),
      ],
    );
  }

  Widget _buildHeroHeader(BuildContext context, bool isDark) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.cyan.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.cyan.withValues(alpha: 0.35),
            ),
          ),
          child: const Text(
            '10-DIGIT MEMORY CHALLENGE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: AppColors.cyanBright,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Sharpen Your Recall',
          style: Theme.of(context).textTheme.headlineLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          'Memorize the 10-digit sequence before the timer hits zero.',
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildRoundOverviewCard(
    BuildContext context, {
    required bool isDark,
    required int currentRound,
    required int highestRound,
    required int streak,
    required String durationText,
    required String difficultyLabel,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    label: 'Current Round',
                    value: '#$currentRound',
                    accent: AppColors.cyanBright,
                    icon: Icons.flag_rounded,
                  ),
                ),
                Container(
                  width: 1,
                  height: 44,
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
                Expanded(
                  child: _StatTile(
                    label: 'Best Record',
                    value: '#$highestRound',
                    accent: AppColors.purpleLight,
                    icon: Icons.emoji_events_rounded,
                  ),
                ),
                Container(
                  width: 1,
                  height: 44,
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
                Expanded(
                  child: _StatTile(
                    label: 'Streak',
                    value: '$streak',
                    accent: AppColors.gold,
                    icon: Icons.local_fire_department_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurface
                    : AppColors.lightBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.timer_outlined,
                        size: 18,
                        color: AppColors.cyanBright,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Memorize Time: $durationText',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                      ),
                    ],
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.purple.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      difficultyLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.purpleLight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayButton(BuildContext context, int coins) {
    final canAfford = coins >= AppConstants.roundCostCoins;
    return Container(
      height: 68,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withValues(alpha: 0.4),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _handlePlayPressed,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'PLAY ROUND',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                        Text(
                          canAfford
                              ? 'Win +${AppConstants.roundWinRewardCoins} Coins'
                              : 'Tap to get free coins',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.monetization_on_rounded,
                        color: AppColors.gold,
                        size: 16,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        canAfford ? '-${AppConstants.roundCostCoins}' : '0',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: _ShortcutCard(
            icon: Icons.bar_chart_rounded,
            label: 'Statistics',
            accent: AppColors.cyanBright,
            onTap: () {
              widget.audioHaptic.playTap();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => StatisticsScreen(controller: widget.controller),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ShortcutCard(
            icon: Icons.settings_rounded,
            label: 'Settings',
            accent: AppColors.purpleLight,
            onTap: () {
              widget.audioHaptic.playTap();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(
                    controller: widget.controller,
                    audioHaptic: widget.audioHaptic,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementsSection(
    BuildContext context, {
    required bool isDark,
    required Set<String> unlockedSet,
    required int unlockedCount,
    required int totalCount,
  }) {
    final progress = totalCount == 0 ? 0.0 : unlockedCount / totalCount;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Achievements',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '$unlockedCount / $totalCount',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.cyanBright,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor:
                    isDark ? AppColors.darkSurface : AppColors.lightBg,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.cyanBright),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: Achievement.all.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final achievement = Achievement.all[index];
                  final unlocked = unlockedSet.contains(achievement.id);
                  return Tooltip(
                    message: '${achievement.title}: ${achievement.description}',
                    child: Container(
                      width: 120,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: unlocked
                            ? AppColors.purple.withValues(alpha: 0.16)
                            : (isDark
                                ? AppColors.darkSurface
                                : AppColors.lightBg),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: unlocked
                              ? AppColors.purpleLight.withValues(alpha: 0.5)
                              : (isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            achievement.icon,
                            size: 22,
                            color: unlocked
                                ? AppColors.gold
                                : (isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            achievement.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: unlocked
                                  ? (isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary)
                                  : (isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  final IconData icon;

  const _StatTile({
    required this.label,
    required this.value,
    required this.accent,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 18, color: accent),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ShortcutCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  const _ShortcutCard({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: accent, size: 22),
              const SizedBox(width: 10),
              Text(
                label,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
