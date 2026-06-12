import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Bottom action sheet shown when tapping an unlocked lead's phone number.
/// Offers WhatsApp and Call Now, both via `url_launcher`.
Future<void> showContactActionSheet(BuildContext context, {required String phone}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => _ContactActionSheet(phone: phone),
  );
}

class _ContactActionSheet extends StatelessWidget {
  const _ContactActionSheet({required this.phone});

  final String phone;

  String get _digits => phone.replaceAll(RegExp(r'\D'), '');

  Future<void> _launch(BuildContext context, Uri uri) async {
    Navigator.of(context).pop();
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the app.')),
      );
    }
  }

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
          Text('Contact $phone', style: AppTextStyles.subheader),
          const SizedBox(height: 16),
          _ActionTile(
            iconAsset: 'assets/icons/figma/whatsapp.svg',
            iconColor: const Color(0xFF25D366),
            label: 'WhatsApp',
            onTap: () => _launch(context, Uri.parse('https://wa.me/91$_digits')),
          ),
          const SizedBox(height: 8),
          _ActionTile(
            iconAsset: 'assets/icons/figma/phone.svg',
            iconColor: AppColors.navyBlue,
            label: 'Call Now',
            onTap: () => _launch(context, Uri.parse('tel:+91$_digits')),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.iconAsset,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final String iconAsset;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.grey),
        ),
        child: Row(
          children: [
            SvgPicture.asset(
              iconAsset,
              width: 22,
              height: 22,
              colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
            ),
            const SizedBox(width: 12),
            Text(label, style: AppTextStyles.bodyBold),
          ],
        ),
      ),
    );
  }
}
