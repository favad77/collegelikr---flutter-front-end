import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/application_entity.dart';

/// Read-only card for the Conflict tab — shows the rejection date + reason.
class ConflictCard extends StatelessWidget {
  const ConflictCard({super.key, required this.application});

  final ApplicationEntity application;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(application.leadName, style: AppTextStyles.bodyBold.copyWith(fontSize: 16))),
              const StatusBadge(label: 'Conflict', color: AppColors.errorRed),
            ],
          ),
          const SizedBox(height: 4),
          Text('App# ${application.applicationNumber}', style: AppTextStyles.captionBold),
          const SizedBox(height: 8),
          if (application.receiptRejectedDate != null)
            Text('Rejected: ${AppFormatters.date(application.receiptRejectedDate!)}',
                style: AppTextStyles.caption.copyWith(color: AppColors.errorRed)),
          if (application.conflictReason != null) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.errorRed.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('Reason: ${application.conflictReason!}', style: AppTextStyles.caption),
            ),
          ],
        ],
      ),
    );
  }
}
