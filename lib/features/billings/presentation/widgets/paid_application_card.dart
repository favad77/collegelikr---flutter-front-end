import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/section_card.dart';
import '../../domain/entities/paid_application_entity.dart';
import 'billing_share_actions.dart';

class PaidApplicationCard extends StatelessWidget {
  const PaidApplicationCard({super.key, required this.application});

  final PaidApplicationEntity application;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(application.studentName, style: AppTextStyles.bodyBold.copyWith(fontSize: 16))),
              Text(AppFormatters.currency(application.amountPaid),
                  style: AppTextStyles.bodyBold.copyWith(color: AppColors.darkOrange, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 4),
          Text('${application.collegeName} · ${application.courseName}', style: AppTextStyles.caption),
          const SizedBox(height: 4),
          Text('App# ${application.applicationNumber}', style: AppTextStyles.captionBold),
          Text('Paid: ${AppFormatters.date(application.paidDate)}', style: AppTextStyles.caption),
          const Divider(height: 18, color: AppColors.grey),
          Align(
            alignment: Alignment.centerLeft,
            child: BillingActionButton(
              iconAsset: 'assets/icons/figma/share.svg',
              label: 'Share Invoice',
              onTap: () => shareInvoice(application.invoiceNumber),
            ),
          ),
        ],
      ),
    );
  }
}
