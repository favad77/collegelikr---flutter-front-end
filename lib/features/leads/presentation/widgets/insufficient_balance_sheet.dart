import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../domain/entities/lead_entity.dart';

/// Shown when a pick fails for insufficient wallet balance. Offers two paths:
/// top up the wallet (Add Fund) or pay for this lead online (mock Razorpay).
Future<void> showInsufficientBalanceSheet(
  BuildContext context, {
  required LeadEntity lead,
  required double shortfall,
  required VoidCallback onAddFund,
  required VoidCallback onPayOnline,
}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => _InsufficientBalanceSheet(
      lead: lead,
      shortfall: shortfall,
      onAddFund: onAddFund,
      onPayOnline: onPayOnline,
    ),
  );
}

class _InsufficientBalanceSheet extends StatelessWidget {
  const _InsufficientBalanceSheet({
    required this.lead,
    required this.shortfall,
    required this.onAddFund,
    required this.onPayOnline,
  });

  final LeadEntity lead;
  final double shortfall;
  final VoidCallback onAddFund;
  final VoidCallback onPayOnline;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.coolOffWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: SvgPicture.asset(
              'assets/icons/figma/wallet.svg',
              width: 48,
              height: 48,
              colorFilter: const ColorFilter.mode(AppColors.darkOrange, BlendMode.srcIn),
            ),
          ),
          const SizedBox(height: 12),
          Text('Insufficient Balance', style: AppTextStyles.header.copyWith(fontSize: 18), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            'You need ${AppFormatters.currency(shortfall)} more to pick this lead '
            '(cost ${AppFormatters.currency(lead.costToPick)}).',
            style: AppTextStyles.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          AppPrimaryButton(
            label: 'Add Fund',
            onPressed: () {
              Navigator.of(context).pop();
              onAddFund();
            },
          ),
          const SizedBox(height: 12),
          AppSecondaryButton(
            label: 'Pay ${AppFormatters.currency(lead.costToPick)} Online',
            onPressed: () {
              Navigator.of(context).pop();
              onPayOnline();
            },
          ),
        ],
      ),
    );
  }
}
