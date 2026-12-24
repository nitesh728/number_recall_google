import 'package:material_ui/material_ui.dart';
import 'package:number_recall/core/theme/app_theme.dart';
import 'package:number_recall/services/ad_service.dart';
import 'package:number_recall/services/game_controller.dart';

/// Out-of-Coins popup offering +250 free coins for watching a rewarded advertisement.
class OutOfCoinsDialog extends StatefulWidget {
  final GameController controller;
  final AdService adService;

  const OutOfCoinsDialog({
    super.key,
    required this.controller,
    required this.adService,
  });

  static Future<bool> show(
    BuildContext context, {
    required GameController controller,
    required AdService adService,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => OutOfCoinsDialog(
        controller: controller,
        adService: adService,
      ),
    );
    return result ?? false;
  }

  @override
  State<OutOfCoinsDialog> createState() => _OutOfCoinsDialogState();
}

class _OutOfCoinsDialogState extends State<OutOfCoinsDialog> {
  bool _isProcessing = false;
  String? _statusMessage;

  Future<void> _handleWatchAd() async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _statusMessage = null;
    });

    if (!widget.adService.isRewardedAdReady) {
      widget.adService.preloadRewardedAd();
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _statusMessage =
              'Advertisement is not ready yet. Please check your connection and try again in a moment.';
        });
      }
      return;
    }

    bool earned = false;
    final completed = await widget.adService.showRewardedAd(
      onRewardEarned: () {
        earned = true;
      },
    );

    if (completed && earned) {
      await widget.controller.grantRewardedAdCoins();
      if (mounted) {
        Navigator.of(context).pop(true);
      }
      return;
    }

    if (mounted) {
      setState(() {
        _isProcessing = false;
        _statusMessage =
            'Ad was not completed. Finish watching the ad to receive +250 coins.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: isDark ? AppColors.darkCard : AppColors.lightSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.goldGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: 0.3),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.monetization_on_rounded,
                size: 38,
                color: Color(0xFF451A03),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Out of Coins!',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.45),
                ),
              ),
              child: const Text(
                '+250 Coins',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.gold,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Watch a short advertisement and receive 250 free coins.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.4,
                  ),
              textAlign: TextAlign.center,
            ),
            if (_statusMessage != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.danger.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  _statusMessage!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.danger,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.purple.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: _isProcessing ? null : _handleWatchAd,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: _isProcessing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.play_circle_fill_rounded),
                  label: Text(
                    _isProcessing ? 'Loading Ad...' : 'Watch Ad – Get 250 Coins',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: _isProcessing
                  ? null
                  : () => Navigator.of(context).pop(false),
              child: Text(
                'Maybe Later',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
