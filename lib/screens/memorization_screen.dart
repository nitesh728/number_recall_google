import 'package:material_ui/material_ui.dart';
import 'package:number_recall/core/theme/app_theme.dart';
import 'package:number_recall/core/utils/number_generator.dart';
import 'package:number_recall/screens/recall_screen.dart';
import 'package:number_recall/services/ad_service.dart';
import 'package:number_recall/services/audio_haptic_service.dart';
import 'package:number_recall/services/game_controller.dart';

/// Displays the 10-digit number with a high-precision decimal countdown.
/// Zero advertisements are shown during active gameplay.
class MemorizationScreen extends StatefulWidget {
  final RoundSession session;
  final GameController controller;
  final AdService adService;
  final AudioHapticService audioHaptic;

  const MemorizationScreen({
    super.key,
    required this.session,
    required this.controller,
    required this.adService,
    required this.audioHaptic,
  });

  @override
  State<MemorizationScreen> createState() => _MemorizationScreenState();
}

class _MemorizationScreenState extends State<MemorizationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _countdownController;
  bool _navigatedToRecall = false;
  int _lastWholeSecondBeeped = -1;

  @override
  void initState() {
    super.initState();
    _countdownController = AnimationController(
      vsync: this,
      duration: widget.session.memorizationDuration,
    );

    _countdownController.addListener(_onTick);
    _countdownController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _goToRecall();
      }
    });

    _countdownController.forward();
  }

  void _onTick() {
    final totalMs = widget.session.memorizationDuration.inMilliseconds;
    final elapsedMs =
        (_countdownController.value * totalMs).round().clamp(0, totalMs);
    final remainingMs = (totalMs - elapsedMs).clamp(0, totalMs);
    final remainingWholeSec = (remainingMs / 1000).ceil();

    // Subtle tick pulse on the final 3 seconds
    if (remainingWholeSec <= 3 &&
        remainingWholeSec > 0 &&
        remainingWholeSec != _lastWholeSecondBeeped) {
      _lastWholeSecondBeeped = remainingWholeSec;
      widget.audioHaptic.playTick();
    }
  }

  void _goToRecall() {
    if (_navigatedToRecall || !mounted) return;
    _navigatedToRecall = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => RecallScreen(
          session: widget.session,
          controller: widget.controller,
          adService: widget.adService,
          audioHaptic: widget.audioHaptic,
        ),
        transitionDuration: const Duration(milliseconds: 220),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  Future<bool> _confirmExit() async {
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave Round?'),
        content: const Text(
          'Leaving now will end this round without refunding the 50-coin entry fee.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (shouldLeave == true) {
      await widget.controller.abortActiveRound();
      return true;
    }
    return false;
  }

  @override
  void dispose() {
    _countdownController.removeListener(_onTick);
    _countdownController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalMs = widget.session.memorizationDuration.inMilliseconds;
    final formattedNumber =
        NumberGenerator.formatForDisplay(widget.session.targetNumber);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await _confirmExit();
        if (leave && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.purple.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.purpleLight.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            'Round #${widget.session.roundNumber}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.purpleLight,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.cyan.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            widget.session.difficultyLabel,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.cyanBright,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    AnimatedBuilder(
                      animation: _countdownController,
                      builder: (context, _) {
                        final progress =
                            (1.0 - _countdownController.value).clamp(0.0, 1.0);
                        final remainingMs =
                            (totalMs * progress).round().clamp(0, totalMs);
                        final remainingSec = remainingMs / 1000.0;
                        final isUrgent = remainingSec <= 2.5;
                        final ringColor =
                            isUrgent ? AppColors.danger : AppColors.cyanBright;

                        return Column(
                          children: [
                            SizedBox(
                              width: 118,
                              height: 118,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 118,
                                    height: 118,
                                    child: CircularProgressIndicator(
                                      value: progress,
                                      strokeWidth: 8,
                                      strokeCap: StrokeCap.round,
                                      backgroundColor: isDark
                                          ? AppColors.darkCard
                                          : AppColors.lightBorder,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          ringColor),
                                    ),
                                  ),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${remainingSec.toStringAsFixed(1)}s',
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w800,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures()
                                          ],
                                          color: ringColor,
                                        ),
                                      ),
                                      Text(
                                        'MEMORIZE',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.2,
                                          color: isDark
                                              ? AppColors.darkTextSecondary
                                              : AppColors.lightTextSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 36),
                            if (remainingMs > 0)
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0.92, end: 1.0),
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOutCubic,
                                builder: (context, scale, child) {
                                  return Transform.scale(
                                    scale: scale,
                                    child: child,
                                  );
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 18, vertical: 30),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.darkCard
                                        : AppColors.lightSurface,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: ringColor.withValues(alpha: 0.45),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: ringColor.withValues(alpha: 0.14),
                                        blurRadius: 24,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      formattedNumber,
                                      style: TextStyle(
                                        fontSize: 38,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.8,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures()
                                        ],
                                        color: isDark
                                            ? AppColors.darkTextPrimary
                                            : AppColors.lightTextPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const Spacer(),
                    Text(
                      'Keep your eyes on the sequence.\nIt will disappear when the timer ends.',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
