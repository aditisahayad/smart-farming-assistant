import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';

enum ButtonVariant { primary, secondary, danger, outline }

/// An accessible button tailored for rural, low-literacy users.
/// Enforces:
/// 1. Minimum 48 dp touch target.
/// 2. Mandatory Icon AND Text label (Color is NEVER the sole signal).
/// 3. Clear feedback and high-contrast styling.
class AccessibleButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final bool isLoading;
  final double minHeight;

  const AccessibleButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.isLoading = false,
    this.minHeight = AppTheme.minTouchTargetSize,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    BorderSide? border;

    switch (variant) {
      case ButtonVariant.primary:
        bg = AppColors.primaryGreen;
        fg = Colors.white;
        break;
      case ButtonVariant.secondary:
        bg = AppColors.accentAmber;
        fg = AppColors.textLight; // Dark text on amber mandate
        break;
      case ButtonVariant.danger:
        bg = AppColors.errorRed;
        fg = Colors.white;
        break;
      case ButtonVariant.outline:
        bg = Colors.transparent;
        fg = AppColors.primaryGreen;
        border = const BorderSide(color: AppColors.primaryGreen, width: 2);
        break;
    }

    final isInteractive = onPressed != null && !isLoading;

    return Semantics(
      button: true,
      enabled: isInteractive,
      label: label,
      child: Material(
        color: isInteractive ? bg : bg.withOpacity(0.5),
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        elevation: variant == ButtonVariant.outline ? 0 : 2,
        child: InkWell(
          onTap: isInteractive ? onPressed : null,
          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
          child: Container(
            constraints: BoxConstraints(
              minHeight: minHeight,
              minWidth: AppTheme.minTouchTargetSize,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
              border: border != null ? Border.fromBorderSide(border) : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading) ...[
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(fg),
                    ),
                  ),
                  const SizedBox(width: 12),
                ] else ...[
                  Icon(icon, size: 24, color: fg),
                  const SizedBox(width: 12),
                ],
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: fg,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
