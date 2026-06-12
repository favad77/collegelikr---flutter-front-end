import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/application_entity.dart';
import 'application_status_style.dart';

/// Card for the Applications tab. Shows lead/college info, contact, app number
/// (copyable), and status-dependent actions. When [status] is `completed`, an
/// "Upload Fee Receipt" CTA replaces the in-progress actions.
class ApplicationCard extends StatelessWidget {
  const ApplicationCard({
    super.key,
    required this.application,
    required this.onViewApp,
    required this.onPaymentLink,
    required this.onShare,
    required this.onExpertHelp,
    required this.onUploadReceipt,
  });

  final ApplicationEntity application;
  final VoidCallback onViewApp;
  final VoidCallback onPaymentLink;
  final VoidCallback onShare;
  final VoidCallback onExpertHelp;
  final VoidCallback onUploadReceipt;

  @override
  Widget build(BuildContext context) {
    final isCompleted = application.status == ApplicationStatus.completed;
    return SectionCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(application.leadName, style: AppTextStyles.bodyBold.copyWith(fontSize: 16))),
              StatusBadge(
                label: ApplicationStatusStyle.applicationLabel(application.status),
                color: ApplicationStatusStyle.applicationColor(application.status),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('${application.collegeName} · ${application.stream} · ${application.subStream}', style: AppTextStyles.caption),
          const SizedBox(height: 8),
          Row(
            children: [
              SvgPicture.asset(
                'assets/icons/figma/phone.svg',
                width: 14,
                height: 14,
                colorFilter: const ColorFilter.mode(AppColors.darkGrey, BlendMode.srcIn),
              ),
              const SizedBox(width: 4),
              Text(application.phone, style: AppTextStyles.caption),
              const SizedBox(width: 12),
              SvgPicture.asset(
                'assets/icons/figma/mail.svg',
                width: 14,
                height: 14,
                colorFilter: const ColorFilter.mode(AppColors.darkGrey, BlendMode.srcIn),
              ),
              const SizedBox(width: 4),
              Expanded(child: Text(application.email, style: AppTextStyles.caption, overflow: TextOverflow.ellipsis)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text('App# ${application.applicationNumber}', style: AppTextStyles.captionBold),
              const SizedBox(width: 6),
              InkWell(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: application.applicationNumber));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Application number copied'), duration: Duration(seconds: 1)),
                  );
                },
                child: SvgPicture.asset(
                  'assets/icons/figma/clone.svg',
                  width: 14,
                  height: 14,
                  colorFilter: const ColorFilter.mode(AppColors.darkGrey, BlendMode.srcIn),
                ),
              ),
            ],
          ),
          const Divider(height: 20, color: AppColors.grey),
          if (isCompleted)
            _UploadReceiptButton(onTap: onUploadReceipt)
          else ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _actionChip('assets/icons/figma/preview.svg', 'View App', onViewApp),
                _actionChip('assets/icons/figma/link.svg', 'Payment Link', onPaymentLink),
                _actionChip('assets/icons/figma/share.svg', 'Share', onShare),
              ],
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: onExpertHelp,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    'assets/icons/figma/circle_information.svg',
                    width: 16,
                    height: 16,
                    colorFilter: const ColorFilter.mode(AppColors.linkColor, BlendMode.srcIn),
                  ),
                  const SizedBox(width: 4),
                  Text('Need Expert Help?', style: AppTextStyles.linkText),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _actionChip(String iconAsset, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.coolOffWhite,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.outlineGrey),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              iconAsset,
              width: 16,
              height: 16,
              colorFilter: const ColorFilter.mode(AppColors.navyBlue, BlendMode.srcIn),
            ),
            const SizedBox(width: 6),
            Text(label, style: AppTextStyles.captionBold.copyWith(color: AppColors.navyBlue)),
          ],
        ),
      ),
    );
  }
}

class _UploadReceiptButton extends StatelessWidget {
  const _UploadReceiptButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.navyBlue,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/figma/upload.svg',
              width: 18,
              height: 18,
              colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
            ),
            const SizedBox(width: 8),
            Text('Upload Fee Receipt', style: AppTextStyles.buttonText.copyWith(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
