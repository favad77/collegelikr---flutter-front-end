import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

/// Primary call-to-action button used across the app.
///
/// Matches the login screen's button style: an [InkWell] wrapped in an
/// [AnimatedContainer] that fades + drops its shadow when disabled, and
/// shows a small spinner in place of the label while [isLoading].
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.backgroundColor = AppColors.navyBlue,
    this.foregroundColor = AppColors.white,
    this.gradient,
    this.icon,
    this.height = 16,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color backgroundColor;
  final Color foregroundColor;

  /// When set, paints the button with this gradient instead of
  /// [backgroundColor].
  final Gradient? gradient;
  final Widget? icon;

  /// Vertical padding applied above and below the label.
  final double height;

  bool get _isEnabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _isEnabled ? onPressed : null,
      borderRadius: BorderRadius.circular(4),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: height),
        decoration: BoxDecoration(
          color: gradient == null
              ? (_isEnabled ? backgroundColor : backgroundColor.withValues(alpha: 0.5))
              : null,
          gradient: gradient,
          borderRadius: BorderRadius.circular(4),
          boxShadow: _isEnabled
              ? [
                  BoxShadow(
                    color: backgroundColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: isLoading
              ? SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[icon!, const SizedBox(width: 10)],
                    Text(
                      label,
                      style: GoogleFonts.publicSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: foregroundColor,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Outlined secondary button — same shape/sizing as [AppPrimaryButton] but
/// transparent with a border, for "cancel"/secondary actions.
class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.borderColor = AppColors.navyBlue,
    this.textColor = AppColors.navyBlue,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color borderColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.publicSans(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
