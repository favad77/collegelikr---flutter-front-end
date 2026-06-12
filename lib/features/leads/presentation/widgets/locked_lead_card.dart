import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/section_card.dart';
import '../../domain/entities/lead_entity.dart';

/// Lead card shown in the Locked tab. Phone/email are intentionally absent
/// (they are null until the lead is picked). Shows a "Pick Lead" CTA.
class LockedLeadCard extends StatelessWidget {
  const LockedLeadCard({
    super.key,
    required this.lead,
    required this.onPick,
  });

  final LeadEntity lead;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(lead.name, style: AppTextStyles.bodyBold.copyWith(fontSize: 16)),
          const SizedBox(height: 6),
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
          const SizedBox(height: 8),
          _infoRow('Stream', lead.stream),
          _infoRow('Sub-stream', lead.subStream),
          _infoRow('Budget', AppFormatters.currency(lead.budget)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(text: 'Cost: ', style: AppTextStyles.caption),
                    TextSpan(
                      text: AppFormatters.currency(lead.costToPick),
                      style: AppTextStyles.bodyBold.copyWith(color: AppColors.darkOrange, fontSize: 15),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: onPick,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.navyBlue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Pick Lead', style: AppTextStyles.buttonText.copyWith(fontSize: 13)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 92, child: Text('$label:', style: AppTextStyles.caption)),
          Expanded(child: Text(value, style: AppTextStyles.captionBold)),
        ],
      ),
    );
  }
}
