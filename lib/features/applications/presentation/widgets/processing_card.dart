import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/application_entity.dart';
import 'application_status_style.dart';

/// Card for the Processing tab — shows the submitted receipt + processing
/// status, with an Expert Help CTA.
class ProcessingCard extends StatelessWidget {
  const ProcessingCard({
    super.key,
    required this.application,
    required this.onExpertHelp,
  });

  final ApplicationEntity application;
  final VoidCallback onExpertHelp;

  @override
  Widget build(BuildContext context) {
    final processingStatus = application.processingStatus ?? ProcessingStatus.inReview;
    return SectionCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(application.leadName, style: AppTextStyles.bodyBold.copyWith(fontSize: 16))),
              StatusBadge(
                label: ApplicationStatusStyle.processingLabel(processingStatus),
                color: ApplicationStatusStyle.processingColor(processingStatus),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('App# ${application.applicationNumber}', style: AppTextStyles.captionBold),
          const SizedBox(height: 8),
          if (application.receiptSubmittedDate != null)
            Text('Receipt: ${AppFormatters.date(application.receiptSubmittedDate!)}', style: AppTextStyles.caption),
          if (application.receiptFileName != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                SvgPicture.asset(
                  'assets/icons/figma/file.svg',
                  width: 16,
                  height: 16,
                  colorFilter: const ColorFilter.mode(AppColors.navyBlue, BlendMode.srcIn),
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(application.receiptFileName!, style: AppTextStyles.caption, overflow: TextOverflow.ellipsis)),
                if (application.receiptFileSize != null)
                  Text('(${ApplicationStatusStyle.fileSize(application.receiptFileSize!)})', style: AppTextStyles.caption),
              ],
            ),
          ],
          const Divider(height: 20, color: AppColors.grey),
          InkWell(
            onTap: onExpertHelp,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  'assets/icons/figma/circle_information.svg',
                  width: 16,
                  height: 16,
                  colorFilter: const ColorFilter.mode(AppColors.linkColor, BlendMode.srcIn),
                ),
                const SizedBox(width: 4),
                Text('Need Expert Help?', style: AppTextStyles.linkText),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
