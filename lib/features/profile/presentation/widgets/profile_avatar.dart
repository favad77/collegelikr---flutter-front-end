import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Circular avatar showing the member's initials (or image, when available).
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.name, this.imageUrl, this.radius = 28});

  final String name;
  final String? imageUrl;
  final double radius;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.navyBlue.withValues(alpha: 0.12),
      backgroundImage: imageUrl != null ? NetworkImage(imageUrl!) : null,
      child: imageUrl == null
          ? Text(
              _initials,
              style: AppTextStyles.bodyBold.copyWith(color: AppColors.navyBlue, fontSize: radius * 0.7),
            )
          : null,
    );
  }
}
