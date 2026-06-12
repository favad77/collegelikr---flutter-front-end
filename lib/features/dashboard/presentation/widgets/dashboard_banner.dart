import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/dashboard_state.dart';

/// Renders the single highest-priority banner (KYC pending or profile
/// incomplete). Revert alerts are rendered separately via
/// [RevertAlertBanner] since there can be multiple of those.
class DashboardBanner extends StatelessWidget {
  const DashboardBanner({super.key, required this.type, this.onActionTap});

  final DashboardBannerType type;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    if (type == DashboardBannerType.none) return const SizedBox.shrink();

    final isKyc = type == DashboardBannerType.kycPending;
    final color = isKyc ? AppColors.lightOrange : AppColors.navyBlue;
    final iconAsset = isKyc
        ? 'assets/icons/figma/shield_exclamation.svg'
        : 'assets/icons/figma/profile_filled.svg';
    final message = isKyc
        ? 'Welcome to Collegelinkr! Please upload your documents for verification. '
            'Our team will review them shortly. Your first 3 leads have been unlocked!'
        : 'Complete your profile to unlock all features.';
    final actionLabel = isKyc ? 'View KYC' : 'Complete Now';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            iconAsset,
            width: 22,
            height: 22,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: AppTextStyles.body),
          ),
          if (onActionTap != null)
            TextButton(
              onPressed: onActionTap,
              child: Text(actionLabel, style: AppTextStyles.linkText.copyWith(color: color)),
            ),
        ],
      ),
    );
  }
}
