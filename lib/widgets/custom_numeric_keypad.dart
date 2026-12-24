import 'package:material_ui/material_ui.dart';
import 'package:number_recall/core/theme/app_theme.dart';

/// Custom in-app numeric keypad (0-9, Clear, Backspace) to avoid opening the Android keyboard.
class CustomNumericKeypad extends StatelessWidget {
  final ValueChanged<String> onDigitPressed;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final bool enabled;

  const CustomNumericKeypad({
    super.key,
    required this.onDigitPressed,
    required this.onBackspace,
    required this.onClear,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildRow(context, ['1', '2', '3']),
          const SizedBox(height: 10),
          _buildRow(context, ['4', '5', '6']),
          const SizedBox(height: 10),
          _buildRow(context, ['7', '8', '9']),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _KeypadActionButton(
                  label: 'CLR',
                  icon: Icons.delete_sweep_rounded,
                  onTap: enabled ? onClear : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KeypadDigitButton(
                  digit: '0',
                  onTap: enabled ? () => onDigitPressed('0') : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KeypadActionButton(
                  label: 'DEL',
                  icon: Icons.backspace_rounded,
                  onTap: enabled ? onBackspace : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, List<String> digits) {
    return Row(
      children: [
        for (int i = 0; i < digits.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _KeypadDigitButton(
              digit: digits[i],
              onTap: enabled ? () => onDigitPressed(digits[i]) : null,
            ),
          ),
        ],
      ],
    );
  }
}

class _KeypadDigitButton extends StatelessWidget {
  final String digit;
  final VoidCallback? onTap;

  const _KeypadDigitButton({
    required this.digit,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.darkCard : AppColors.lightSurface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: AppColors.cyan.withValues(alpha: 0.22),
        highlightColor: AppColors.purple.withValues(alpha: 0.14),
        child: Container(
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: Text(
            digit,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _KeypadActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  const _KeypadActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark
          ? AppColors.darkSurface
          : AppColors.lightBorder.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: AppColors.purple.withValues(alpha: 0.22),
        child: Container(
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: Icon(
            icon,
            size: 24,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
        ),
      ),
    );
  }
}
