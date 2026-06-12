import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/wallet_transaction_entity.dart';
import 'billing_share_actions.dart';

/// Renders one of the four wallet-transaction variants based on its runtime
/// subtype.
class WalletTransactionCard extends StatelessWidget {
  const WalletTransactionCard({super.key, required this.transaction});

  final WalletTransactionEntity transaction;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: switch (transaction) {
        final WalletRechargeTransaction t => _recharge(context, t),
        final LeadPickedWalletTransaction t => _leadWallet(t),
        final LeadPickedOnlineTransaction t => _leadOnline(context, t),
        final CommissionRefundWalletTransaction t => _commissionRefund(context, t),
      },
    );
  }

  Widget _header(String status, Color color, DateTime date) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        StatusBadge(label: status, color: color),
        Text(AppFormatters.dateTime(date), style: AppTextStyles.caption),
      ],
    );
  }

  Widget _recharge(BuildContext context, WalletRechargeTransaction t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(t.status, const Color(0xFF2E7D32), t.date),
        const SizedBox(height: 8),
        _amountLine('Recharged', AppFormatters.currency(t.baseAmount), AppColors.black),
        if (t.extraCredit > 0)
          _amountLine('Extra Credit', '+${AppFormatters.currency(t.extraCredit)}', const Color(0xFF2E7D32)),
        const SizedBox(height: 4),
        Text('Invoice: ${t.invoiceNumber}', style: AppTextStyles.caption),
        const Divider(height: 18, color: AppColors.grey),
        Align(
          alignment: Alignment.centerLeft,
          child: BillingActionButton(
            iconAsset: 'assets/icons/figma/share.svg',
            label: 'Share Payment Invoice',
            onTap: () => shareInvoice(t.invoiceNumber),
          ),
        ),
      ],
    );
  }

  Widget _leadWallet(LeadPickedWalletTransaction t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(t.status, AppColors.navyBlue, t.date),
        const SizedBox(height: 8),
        Text(t.leadName, style: AppTextStyles.bodyBold),
        const SizedBox(height: 4),
        _amountLine('Amount Paid', AppFormatters.currency(t.amountPaid), AppColors.darkOrange),
        Text('Method: ${t.paymentMethod}', style: AppTextStyles.caption),
        Text('Picked: ${AppFormatters.date(t.pickedDate)}', style: AppTextStyles.caption),
      ],
    );
  }

  Widget _leadOnline(BuildContext context, LeadPickedOnlineTransaction t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(t.status, AppColors.navyBlue, t.date),
        const SizedBox(height: 8),
        Text(t.leadName, style: AppTextStyles.bodyBold),
        const SizedBox(height: 4),
        _amountLine('Amount Paid', AppFormatters.currency(t.amountPaid), AppColors.darkOrange),
        Text('Method: Online', style: AppTextStyles.caption),
        Text('Invoice: ${t.invoiceNumber}', style: AppTextStyles.caption),
        const Divider(height: 18, color: AppColors.grey),
        Align(
          alignment: Alignment.centerLeft,
          child: BillingActionButton(
            iconAsset: 'assets/icons/figma/share.svg',
            label: 'Share Invoice',
            onTap: () => shareInvoice(t.invoiceNumber),
          ),
        ),
      ],
    );
  }

  Widget _commissionRefund(BuildContext context, CommissionRefundWalletTransaction t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(t.status, AppColors.errorRed, t.date),
        const SizedBox(height: 8),
        _amountLine('Deducted', '-${AppFormatters.currency(t.amountDeducted)}', AppColors.errorRed),
        Text('Application: ${t.applicationNumber}', style: AppTextStyles.caption),
        Text('Credit Note: ${t.creditNoteNumber}', style: AppTextStyles.caption),
        const Divider(height: 18, color: AppColors.grey),
        Align(
          alignment: Alignment.centerLeft,
          child: BillingActionButton(
            iconAsset: 'assets/icons/figma/arrow_down.svg',
            label: 'Download Credit Note',
            onTap: () => downloadCreditNote(context, t.creditNoteNumber),
          ),
        ),
      ],
    );
  }

  Widget _amountLine(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.caption),
          Text(value, style: AppTextStyles.bodyBold.copyWith(color: color)),
        ],
      ),
    );
  }
}
