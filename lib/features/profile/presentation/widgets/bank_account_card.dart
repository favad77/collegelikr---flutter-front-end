import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/bank_account_entity.dart';

class BankAccountCard extends StatelessWidget {
  const BankAccountCard({
    super.key,
    required this.account,
    required this.onSetPrimary,
    required this.onDelete,
  });

  final BankAccountEntity account;
  final VoidCallback onSetPrimary;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                'assets/icons/figma/bank.svg',
                width: 20,
                height: 20,
                colorFilter: const ColorFilter.mode(AppColors.navyBlue, BlendMode.srcIn),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(account.bankName, style: AppTextStyles.bodyBold.copyWith(fontSize: 16))),
              if (account.isPrimary) const StatusBadge(label: 'Primary', color: Color(0xFF2E7D32)),
            ],
          ),
          const SizedBox(height: 8),
          Text(account.accountHolderName, style: AppTextStyles.body),
          const SizedBox(height: 2),
          Text('A/C: ${AppFormatters.maskBankAccount(account.accountNumber)}', style: AppTextStyles.caption),
          Text('IFSC: ${account.ifsc}', style: AppTextStyles.caption),
          const Divider(height: 18, color: AppColors.grey),
          Row(
            children: [
              if (!account.isPrimary)
                TextButton.icon(
                  onPressed: onSetPrimary,
                  icon: SvgPicture.asset(
                    'assets/icons/figma/star.svg',
                    width: 16,
                    height: 16,
                    colorFilter: const ColorFilter.mode(AppColors.navyBlue, BlendMode.srcIn),
                  ),
                  label: const Text('Set Primary'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.navyBlue),
                ),
              const Spacer(),
              TextButton.icon(
                onPressed: onDelete,
                icon: SvgPicture.asset(
                  'assets/icons/figma/delete.svg',
                  width: 16,
                  height: 16,
                  colorFilter: const ColorFilter.mode(AppColors.errorRed, BlendMode.srcIn),
                ),
                label: const Text('Delete'),
                style: TextButton.styleFrom(foregroundColor: AppColors.errorRed),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
