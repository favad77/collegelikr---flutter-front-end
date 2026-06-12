import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/section_card.dart';
import '../../domain/entities/refund_entity.dart';
import 'billing_share_actions.dart';

class RefundCard extends StatelessWidget {
  const RefundCard({super.key, required this.refund});

  final RefundEntity refund;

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
              Expanded(child: Text(refund.studentName, style: AppTextStyles.bodyBold.copyWith(fontSize: 16))),
              Text(AppFormatters.currency(refund.amount),
                  style: AppTextStyles.bodyBold.copyWith(color: AppColors.navyBlue, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 4),
          Text('App# ${refund.applicationNumber}', style: AppTextStyles.captionBold),
          Text('Processed: ${AppFormatters.date(refund.processedDate)}', style: AppTextStyles.caption),
          Text('Transaction: ${refund.transactionId}', style: AppTextStyles.caption),
          const Divider(height: 18, color: AppColors.grey),
          Align(
            alignment: Alignment.centerLeft,
            child: BillingActionButton(
              iconAsset: 'assets/icons/figma/arrow_down.svg',
              label: 'Download Credit Note',
              onTap: () => downloadCreditNote(context, refund.creditNoteNumber),
            ),
          ),
        ],
      ),
    );
  }
}
