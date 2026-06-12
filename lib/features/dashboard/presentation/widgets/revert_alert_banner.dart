import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/revert_alert_entity.dart';

/// Dismissible card shown for each active revert. The countdown is computed
/// client-side from [RevertAlertEntity.revertMarkedAt] (7-day window).
class RevertAlertBanner extends StatelessWidget {
  const RevertAlertBanner({
    super.key,
    required this.revert,
    this.onDismiss,
    this.onActionTap,
  });

  final RevertAlertEntity revert;
  final VoidCallback? onDismiss;
  final VoidCallback? onActionTap;

  String get _countdownLabel {
    final remaining = revert.timeRemaining;
    if (remaining == Duration.zero) return 'Action window closed';
    final days = remaining.inDays;
    final hours = remaining.inHours % 24;
    if (days > 0) return '$days day${days == 1 ? '' : 's'} $hours hr left to act';
    return '$hours hr left to act';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.darkOrange.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.darkOrange.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                'assets/icons/figma/circle_information.svg',
                width: 22,
                height: 22,
                colorFilter: const ColorFilter.mode(AppColors.darkOrange, BlendMode.srcIn),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Application Reverted — ${revert.applicationId}',
                  style: AppTextStyles.bodyBold.copyWith(color: AppColors.darkOrange),
                ),
              ),
              if (onDismiss != null)
                InkWell(
                  onTap: onDismiss,
                  child: SvgPicture.asset(
                    'assets/icons/figma/xmark.svg',
                    width: 18,
                    height: 18,
                    colorFilter: const ColorFilter.mode(AppColors.darkGrey, BlendMode.srcIn),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${revert.studentName} • ${revert.collegeName}',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 4),
          Text(revert.reason, style: AppTextStyles.caption),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/figma/clock.svg',
                    width: 14,
                    height: 14,
                    colorFilter: const ColorFilter.mode(AppColors.darkOrange, BlendMode.srcIn),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _countdownLabel,
                    style: AppTextStyles.captionBold.copyWith(color: AppColors.darkOrange),
                  ),
                ],
              ),
              if (onActionTap != null)
                TextButton(
                  onPressed: onActionTap,
                  child: Text('Resolve', style: AppTextStyles.linkText.copyWith(color: AppColors.darkOrange)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
