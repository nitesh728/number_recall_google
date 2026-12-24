import 'package:material_ui/material_ui.dart';
import 'package:number_recall/core/constants/app_constants.dart';
import 'package:number_recall/core/theme/app_theme.dart';
import 'package:number_recall/screens/result_screen.dart';
import 'package:number_recall/services/ad_service.dart';
import 'package:number_recall/services/audio_haptic_service.dart';
import 'package:number_recall/services/game_controller.dart';
import 'package:number_recall/widgets/custom_numeric_keypad.dart';

/// Recall Screen where the player enters the 10-digit number via the custom keypad.
/// The original number is completely hidden and never revealed before submission.
class RecallScreen extends StatefulWidget {
  final RoundSession session;
  final GameController controller;
  final AdService adService;
  final AudioHapticService audioHaptic;

  const RecallScreen({
    super.key,
    required this.session,
    required this.controller,
    required this.adService,
    required this.audioHaptic,
  });

  @override
  State<RecallScreen> createState() => _RecallScreenState();
}

class _RecallScreenState extends State<RecallScreen> {
  String _enteredDigits = '';
  bool _isSubmitting = false;

  void _onDigitPressed(String digit) {
    if (_isSubmitting) return;
    if (_enteredDigits.length >= AppConstants.numberLength) return;
    widget.audioHaptic.playTap();
    setState(() {
      _enteredDigits += digit;
    });
  }

  void _onBackspace() {
    if (_isSubmitting || _enteredDigits.isEmpty) return;
    widget.audioHaptic.playTap();
    setState(() {
      _enteredDigits = _enteredDigits.substring(0, _enteredDigits.length - 1);
    });
  }

  void _onClear() {
    if (_isSubmitting || _enteredDigits.isEmpty) return;
    widget.audioHaptic.playTap();
    setState(() {
      _enteredDigits = '';
    });
  }

  Future<void> _onSubmit() async {
    if (_isSubmitting || _enteredDigits.length != AppConstants.numberLength) {
      return;
    }
    setState(() {
      _isSubmitting = true;
    });

    final outcome = await widget.controller.submitAnswer(_enteredDigits);
    if (!mounted || outcome == null) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => ResultScreen(
          outcome: outcome,
          controller: widget.controller,
          adService: widget.adService,
          audioHaptic: widget.audioHaptic,
        ),
        transitionDuration: const Duration(milliseconds: 260),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  Future<bool> _confirmExit() async {
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Abandon Round?'),
        content: const Text(
          'Leaving now will forfeit this round without refunding the 50-coin entry fee.',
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
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isComplete = _enteredDigits.length == AppConstants.numberLength;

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
              constraints: const BoxConstraints(maxWidth: 540),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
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
                          ),
                          child: Text(
                            'Round #${widget.session.roundNumber}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.purpleLight,
                            ),
                          ),
                        ),
                        Text(
                          '${_enteredDigits.length} / ${AppConstants.numberLength} digits',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: isComplete
                                ? AppColors.success
                                : (isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Enter the 10-Digit Number',
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap the digits in exact order',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    _buildDigitSlots(isDark),
                    const Spacer(),
                    CustomNumericKeypad(
                      onDigitPressed: _onDigitPressed,
                      onBackspace: _onBackspace,
                      onClear: _onClear,
                      enabled: !_isSubmitting,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: isComplete && !_isSubmitting
                              ? AppColors.primaryGradient
                              : null,
                          color: isComplete && !_isSubmitting
                              ? null
                              : (isDark
                                  ? AppColors.darkCard
                                  : AppColors.lightBorder),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: isComplete && !_isSubmitting
                              ? [
                                  BoxShadow(
                                    color:
                                        AppColors.purple.withValues(alpha: 0.35),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ]
                              : null,
                        ),
                        child: ElevatedButton(
                          onPressed:
                              isComplete && !_isSubmitting ? _onSubmit : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            disabledBackgroundColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: Text(
                            _isSubmitting ? 'CHECKING...' : 'SUBMIT ANSWER',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: isComplete
                                  ? Colors.white
                                  : (isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDigitSlots(bool isDark) {
    // Display 10 slots in 3-3-4 grouping for visual clarity
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildSlotGroup(0, 3, isDark),
          const SizedBox(width: 10),
          _buildSlotGroup(3, 6, isDark),
          const SizedBox(width: 10),
          _buildSlotGroup(6, 10, isDark),
        ],
      ),
    );
  }

  Widget _buildSlotGroup(int start, int end, bool isDark) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = start; i < end; i++) ...[
          if (i > start) const SizedBox(width: 5),
          _buildSingleSlot(i, isDark),
        ],
      ],
    );
  }

  Widget _buildSingleSlot(int index, bool isDark) {
    final hasDigit = index < _enteredDigits.length;
    final isActive = index == _enteredDigits.length;
    final digit = hasDigit ? _enteredDigits[index] : '';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      width: 32,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: isActive
              ? AppColors.cyanBright
              : (hasDigit
                  ? AppColors.purpleLight
                  : (isDark ? AppColors.darkBorder : AppColors.lightBorder)),
          width: isActive ? 2 : 1.2,
        ),
      ),
      child: Text(
        digit,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          fontFeatures: const [FontFeature.tabularFigures()],
          color:
              isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
        ),
      ),
    );
  }
}
