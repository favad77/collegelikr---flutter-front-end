import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Top-of-page shortcut to Profile > Payment Info.
class PaymentInfoCta extends StatelessWidget {
  const PaymentInfoCta({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.navyBlue.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.navyBlue.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            SvgPicture.asset(
              'assets/icons/figma/bank.svg',
              width: 20,
              height: 20,
              colorFilter: const ColorFilter.mode(AppColors.navyBlue, BlendMode.srcIn),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text('Payment Info', style: AppTextStyles.bodyBold.copyWith(color: AppColors.navyBlue))),
            const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.navyBlue),
          ],
        ),
      ),
    );
  }
}
