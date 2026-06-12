import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/section_card.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  Future<void> _openUrl(BuildContext context, String url) async {
    if (!await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open the link.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.coolOffWhite,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.black,
        elevation: 0.5,
        title: Text('About Us', style: AppTextStyles.header.copyWith(fontSize: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.navyBlue.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: SvgPicture.asset(
                    'assets/icons/figma/about_us_variant3.svg',
                    width: 48,
                    height: 48,
                    colorFilter: const ColorFilter.mode(AppColors.navyBlue, BlendMode.srcIn),
                  ),
                ),
                const SizedBox(height: 12),
                Text('CollegeLinkr', style: AppTextStyles.brandTitle),
                const SizedBox(height: 4),
                Text('Version 1.0.0', style: AppTextStyles.caption),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionCard(
            child: Text(
              'CollegeLinkr connects education consultants, teachers, and students with the right colleges. '
              'We help our members discover leads, generate application links, track admissions, and earn '
              'commissions — all from a single app.',
              style: AppTextStyles.body,
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _linkTile(context, 'assets/icons/figma/link.svg', 'Website', 'https://collegelinkr.com'),
                const Divider(height: 1, color: AppColors.grey, indent: 52),
                _linkTile(context, 'assets/icons/figma/mail.svg', 'support@collegelinkr.com', 'mailto:support@collegelinkr.com'),
                const Divider(height: 1, color: AppColors.grey, indent: 52),
                _linkTile(context, 'assets/icons/figma/phone.svg', '+91 1800 000 000', 'tel:+911800000000'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _linkTile(BuildContext context, String iconAsset, String label, String url) {
    return InkWell(
      onTap: () => _openUrl(context, url),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            SvgPicture.asset(
              iconAsset,
              width: 20,
              height: 20,
              colorFilter: const ColorFilter.mode(AppColors.navyBlue, BlendMode.srcIn),
            ),
            const SizedBox(width: 16),
            Expanded(child: Text(label, style: AppTextStyles.body)),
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
