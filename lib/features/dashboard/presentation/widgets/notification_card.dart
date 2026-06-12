import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/section_card.dart';
import '../../domain/entities/notification_entity.dart';

/// Full notification card used on the [NotificationsPage] list — shows the
/// complete message and an absolute timestamp, plus an unread dot.
class NotificationCard extends StatelessWidget {
  const NotificationCard({super.key, required this.notification});

  final NotificationEntity notification;

  String get _iconAsset {
    switch (notification.type) {
      case NotificationType.lead:
        return 'assets/icons/figma/user_check.svg';
      case NotificationType.application:
        return 'assets/icons/figma/application.svg';
      case NotificationType.commission:
        return 'assets/icons/figma/coins.svg';
      case NotificationType.wallet:
        return 'assets/icons/figma/wallet.svg';
      case NotificationType.kyc:
        return 'assets/icons/figma/verified_profile.svg';
      case NotificationType.general:
        return 'assets/icons/figma/notify.svg';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.navyBlue.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(
              _iconAsset,
              width: 18,
              height: 18,
              colorFilter: const ColorFilter.mode(AppColors.navyBlue, BlendMode.srcIn),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  style: notification.isRead ? AppTextStyles.body : AppTextStyles.bodyBold,
                ),
                const SizedBox(height: 4),
                Text(notification.message, style: AppTextStyles.caption),
                const SizedBox(height: 6),
                Text(AppFormatters.dateTime(notification.timestamp), style: AppTextStyles.caption),
              ],
            ),
          ),
          if (!notification.isRead) ...[
            const SizedBox(width: 8),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: AppColors.darkOrange, shape: BoxShape.circle),
            ),
          ],
        ],
      ),
    );
  }
}
