import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/section_card.dart';
import '../../domain/entities/commission_entity.dart';
import 'billing_share_actions.dart';

class CommissionCard extends StatelessWidget {
  const CommissionCard({super.key, required this.commission});

  final CommissionEntity commission;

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
              Expanded(child: Text(commission.studentName, style: AppTextStyles.bodyBold.copyWith(fontSize: 16))),
              Text('+${AppFormatters.currency(commission.commissionAmount)}',
                  style: AppTextStyles.bodyBold.copyWith(color: const Color(0xFF2E7D32), fontSize: 16)),
            ],
          ),
          const SizedBox(height: 4),
          Text('${commission.collegeName} · ${commission.courseName}', style: AppTextStyles.caption),
          const SizedBox(height: 4),
          Text('App# ${commission.applicationNumber}', style: AppTextStyles.captionBold),
          Text('Credited: ${AppFormatters.date(commission.creditedDate)}', style: AppTextStyles.caption),
          const Divider(height: 18, color: AppColors.grey),
          Align(
            alignment: Alignment.centerLeft,
            child: BillingActionButton(
              iconAsset: 'assets/icons/figma/share.svg',
              label: 'Share Commission Invoice',
              onTap: () => shareInvoice(commission.invoiceNumber),
            ),
          ),
        ],
      ),
    );
  }
}
