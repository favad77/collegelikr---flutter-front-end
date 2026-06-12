import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/section_card.dart';
import '../../domain/entities/lead_entity.dart';
import 'contact_action_sheet.dart';

/// Lead card shown in the Unlocked tab — full (unmasked) contact details with
/// copy buttons, a contact action sheet on phone tap, and an invoice icon.
class UnlockedLeadCard extends StatelessWidget {
  const UnlockedLeadCard({
    super.key,
    required this.lead,
    required this.onInvoiceTap,
  });

  final LeadEntity lead;
  final VoidCallback onInvoiceTap;

  void _copy(BuildContext context, String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied'), duration: const Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(lead.name, style: AppTextStyles.bodyBold.copyWith(fontSize: 16)),
          const SizedBox(height: 8),
          if (lead.phone != null)
            _contactRow(
              context,
              iconAsset: 'assets/icons/figma/phone.svg',
              value: lead.phone!,
              onValueTap: () => showContactActionSheet(context, phone: lead.phone!),
              onCopy: () => _copy(context, lead.phone!, 'Phone'),
            ),
          if (lead.email != null)
            _contactRow(
              context,
              iconAsset: 'assets/icons/figma/mail.svg',
              value: lead.email!,
              onCopy: () => _copy(context, lead.email!, 'Email'),
            ),
          const Divider(height: 20, color: AppColors.grey),
          Row(
            children: [
              SvgPicture.asset(
                'assets/icons/figma/location_pin.svg',
                width: 16,
                height: 16,
                colorFilter: const ColorFilter.mode(AppColors.darkGrey, BlendMode.srcIn),
              ),
              const SizedBox(width: 4),
              Text('${lead.currentLocationCity} → ${lead.preferredLocationCity}', style: AppTextStyles.caption),
            ],
          ),
          const SizedBox(height: 4),
          Text('${lead.stream} · ${lead.subStream}', style: AppTextStyles.captionBold),
          const SizedBox(height: 4),
          Text('Budget: ${AppFormatters.currency(lead.budget)}', style: AppTextStyles.caption),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (lead.pickedDate != null)
                Text('Picked: ${AppFormatters.date(lead.pickedDate!)}', style: AppTextStyles.caption),
              InkWell(
                onTap: onInvoiceTap,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        'assets/icons/figma/file.svg',
                        width: 18,
                        height: 18,
                        colorFilter: const ColorFilter.mode(AppColors.linkColor, BlendMode.srcIn),
                      ),
                      const SizedBox(width: 4),
                      Text('Invoice', style: AppTextStyles.linkText),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _contactRow(
    BuildContext context, {
    required String iconAsset,
    required String value,
    VoidCallback? onValueTap,
    required VoidCallback onCopy,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SvgPicture.asset(
            iconAsset,
            width: 16,
            height: 16,
            colorFilter: const ColorFilter.mode(AppColors.navyBlue, BlendMode.srcIn),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onTap: onValueTap,
              child: Text(
                value,
                style: AppTextStyles.bodyBold.copyWith(
                  color: onValueTap != null ? AppColors.linkColor : AppColors.black,
                ),
              ),
            ),
          ),
          InkWell(
            onTap: onCopy,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: SvgPicture.asset(
                'assets/icons/figma/clone.svg',
                width: 16,
                height: 16,
                colorFilter: const ColorFilter.mode(AppColors.darkGrey, BlendMode.srcIn),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
