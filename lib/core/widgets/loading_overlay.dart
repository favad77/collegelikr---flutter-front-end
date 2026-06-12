import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Semi-transparent full-screen overlay with a centered spinner, matching
/// the loading state used on the login screen. Wrap a [Stack] around your
/// page content and conditionally include this as the last child.
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key, this.color = AppColors.navyBlue});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.3),
      child: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ),
    );
  }
}
