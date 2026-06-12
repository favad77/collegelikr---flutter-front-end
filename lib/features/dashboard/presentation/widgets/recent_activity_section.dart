import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/entities/notification_entity.dart';

/// Latest 3 notifications + a "View all" link to `/notifications`.
class RecentActivitySection extends StatelessWidget {
  const RecentActivitySection({
    super.key,
    required this.notifications,
    required this.onViewAllTap,
  });

  final List<NotificationEntity> notifications;
  final VoidCallback onViewAllTap;

  @override
  Widget build(BuildContext context) {
    final latest = notifications.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Activity',
          style: AppTextStyles.bodyBold.copyWith(fontSize: 16),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.white, width: 1),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: latest.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: EmptyState(message: 'No recent activity'),
                )
              : Column(
                  children: [
                    for (var i = 0; i < latest.length; i++) ...[
                      _NotificationTile(notification: latest[i]),
                      if (i != latest.length - 1)
                        const Divider(height: 1, color: AppColors.grey),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: onViewAllTap,
            child: Text('View all', style: AppTextStyles.linkText),
          ),
        ),
      ],
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification});

  final NotificationEntity notification;

  Color get _dotColor {
    switch (notification.type) {
      case NotificationType.lead:
        return AppColors.linkColor;
      case NotificationType.application:
        return AppColors.navyBlue;
      case NotificationType.commission:
        return AppColors.secondary;
      case NotificationType.wallet:
        return AppColors.darkOrange;
      case NotificationType.kyc:
        return AppColors.lightOrange;
      case NotificationType.general:
        return AppColors.outlineGrey;
    }
  }

  String get _timeAgo {
    final diff = DateTime.now().difference(notification.timestamp);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: _dotColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  style: notification.isRead
                      ? AppTextStyles.body
                      : AppTextStyles.bodyBold,
                ),
                if (notification.message.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    notification.message,
                    style: AppTextStyles.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 2),
                Text(_timeAgo, style: AppTextStyles.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
