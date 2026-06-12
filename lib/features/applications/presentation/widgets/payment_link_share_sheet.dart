import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Shows the generated payment link with Copy and native-share actions.
Future<void> showPaymentLinkShareSheet(
  BuildContext context, {
  required String applicationNumber,
  required String paymentLink,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) => _PaymentLinkShareSheet(
      applicationNumber: applicationNumber,
      paymentLink: paymentLink,
    ),
  );
}

class _PaymentLinkShareSheet extends StatelessWidget {
  const _PaymentLinkShareSheet({required this.applicationNumber, required this.paymentLink});

  final String applicationNumber;
  final String paymentLink;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Payment Link', style: AppTextStyles.header),
            const SizedBox(height: 4),
            Text('App# $applicationNumber', style: AppTextStyles.caption),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.coolOffWhite,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.outlineGrey),
              ),
              child: Text(paymentLink, style: AppTextStyles.body),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: paymentLink));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Link copied to clipboard.')),
                        );
                      }
                    },
                    icon: SvgPicture.asset(
                      'assets/icons/figma/clone.svg',
                      width: 16,
                      height: 16,
                      colorFilter: const ColorFilter.mode(AppColors.navyBlue, BlendMode.srcIn),
                    ),
                    label: const Text('Copy'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.navyBlue,
                      side: const BorderSide(color: AppColors.navyBlue),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => SharePlus.instance.share(
                      ShareParams(
                        text: 'Complete your application payment: $paymentLink',
                        subject: 'CollegeLinkr Payment Link - $applicationNumber',
                      ),
                    ),
                    icon: SvgPicture.asset(
                      'assets/icons/figma/share.svg',
                      width: 16,
                      height: 16,
                      colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
                    ),
                    label: const Text('Share'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.navyBlue,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
