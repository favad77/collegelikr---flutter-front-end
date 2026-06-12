import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/application_entity.dart';

/// Shows the assigned account manager's contact details, or a prompt to raise a
/// concern if no expert is assigned.
Future<void> showExpertHelpBottomSheet(BuildContext context, {ExpertEntity? expert}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => _ExpertHelpSheet(expert: expert),
  );
}

class _ExpertHelpSheet extends StatelessWidget {
  const _ExpertHelpSheet({this.expert});

  final ExpertEntity? expert;

  Future<void> _launch(BuildContext context, Uri uri) async {
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the app.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final expert = this.expert;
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
          Text('Need Expert Help?', style: AppTextStyles.header.copyWith(fontSize: 18)),
          const SizedBox(height: 16),
          if (expert == null)
            Text(
              'No expert assigned yet. Please raise a concern for assistance.',
              style: AppTextStyles.body,
            )
          else ...[
            Text('Account Manager', style: AppTextStyles.label),
            const SizedBox(height: 4),
            Text(expert.name, style: AppTextStyles.bodyBold.copyWith(fontSize: 16)),
            const SizedBox(height: 16),
            _contactRow(
              context,
              iconAsset: 'assets/icons/figma/phone.svg',
              label: expert.phone,
              onTap: () => _launch(context, Uri.parse('tel:${expert.phone.replaceAll(' ', '')}')),
            ),
            const SizedBox(height: 8),
            _contactRow(
              context,
              iconAsset: 'assets/icons/figma/mail.svg',
              label: expert.email,
              onTap: () => _launch(context, Uri.parse('mailto:${expert.email}')),
            ),
          ],
        ],
      ),
    );
  }

  Widget _contactRow(BuildContext context, {required String iconAsset, required String label, required VoidCallback onTap}) {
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
              width: 24,
              height: 24,
              colorFilter: const ColorFilter.mode(AppColors.navyBlue, BlendMode.srcIn),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: AppTextStyles.bodyBold)),
            SvgPicture.asset(
              'assets/icons/figma/left_arrow.svg',
              width: 16,
              height: 16,
              colorFilter: const ColorFilter.mode(AppColors.darkGrey, BlendMode.srcIn),
            ),
          ],
        ),
      ),
    );
  }
}
