import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/section_card.dart';

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});

  static const List<({String q, String a})> _faqs = [
    (
      q: 'How do I pick a lead?',
      a: 'Go to the Leads tab, open the Locked tab, and tap "Pick Lead". '
          'The cost is deducted from your wallet, or you can pay online if your balance is low.'
    ),
    (
      q: 'When do I receive my commission?',
      a: 'Commission is credited once the student completes payment and Admin marks the application as '
          '"Eligible for Commission". It then appears in Billings → Commissions.'
    ),
    (
      q: 'What is the wallet recharge bonus?',
      a: 'From your second recharge onward, you earn extra credit based on the recharge amount — '
          'ranging from 10% to 50% for higher tiers.'
    ),
    (
      q: 'Why was my KYC document rejected?',
      a: 'Common reasons are blurry images or mismatched numbers. The rejection reason is shown on the '
          'document card, and you can re-upload any number of times.'
    ),
    (
      q: 'What is a revert?',
      a: 'A revert happens when an admission is cancelled. You have 7 days to return the commission, '
          'either by adjusting your wallet or via an account transfer.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.coolOffWhite,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.black,
        elevation: 0.5,
        title: Text('FAQ', style: AppTextStyles.header.copyWith(fontSize: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final faq in _faqs)
            SectionCard(
              margin: const EdgeInsets.only(bottom: 12),
              padding: EdgeInsets.zero,
              child: ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                title: Text(faq.q, style: AppTextStyles.bodyBold),
                iconColor: AppColors.navyBlue,
                collapsedIconColor: AppColors.darkGrey,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(faq.a, style: AppTextStyles.body),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
