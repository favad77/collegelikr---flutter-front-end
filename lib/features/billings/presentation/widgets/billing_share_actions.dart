import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Shares an invoice via the native share sheet (per the cross-cutting rule
/// that invoice/credit-note sharing uses `share_plus`, not an in-app viewer).
Future<void> shareInvoice(String invoiceNumber) {
  return SharePlus.instance.share(
    ShareParams(
      text: 'CollegeLinkr Invoice $invoiceNumber\nhttps://collegelinkr.com/invoice/$invoiceNumber',
      subject: 'CollegeLinkr Invoice - $invoiceNumber',
    ),
  );
}

/// "Download Credit Note" mock — shows a confirmation snackbar.
void downloadCreditNote(BuildContext context, String creditNoteNumber) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Downloading credit note $creditNoteNumber...')),
  );
}

/// Small text-button-style CTA used on billing cards (Share / Download).
class BillingActionButton extends StatelessWidget {
  const BillingActionButton({
    super.key,
    required this.iconAsset,
    required this.label,
    required this.onTap,
  });

  final String iconAsset;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              iconAsset,
              width: 16,
              height: 16,
              colorFilter: const ColorFilter.mode(AppColors.linkColor, BlendMode.srcIn),
            ),
            const SizedBox(width: 4),
            Text(label, style: AppTextStyles.linkText),
          ],
        ),
      ),
    );
  }
}
