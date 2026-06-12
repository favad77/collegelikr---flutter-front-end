import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';

/// Wallet balance + "Add Fund" action shown at the top of the Leads page.
/// Negative balances render in red (per the cross-cutting frontend rules).
class WalletBalanceChip extends StatelessWidget {
  const WalletBalanceChip({
    super.key,
    required this.balance,
    required this.onAddFund,
  });

  final double balance;
  final VoidCallback onAddFund;

  @override
  Widget build(BuildContext context) {
    final isNegative = balance < 0;
    return Row(
      children: [
        SvgPicture.asset(
          'assets/icons/figma/wallet.svg',
          width: 20,
          height: 20,
          colorFilter: const ColorFilter.mode(AppColors.navyBlue, BlendMode.srcIn),
        ),
        const SizedBox(width: 6),
        Text('Wallet: ', style: AppTextStyles.body),
        Text(
          AppFormatters.currency(balance),
          style: AppTextStyles.bodyBold.copyWith(
            fontSize: 16,
            color: isNegative ? AppColors.errorRed : AppColors.black,
          ),
        ),
        const Spacer(),
        InkWell(
          onTap: onAddFund,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.navyBlue,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  'assets/icons/figma/circle_plus.svg',
                  width: 16,
                  height: 16,
                  colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
                ),
                const SizedBox(width: 4),
                Text('Add Fund', style: AppTextStyles.buttonText.copyWith(fontSize: 13)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
