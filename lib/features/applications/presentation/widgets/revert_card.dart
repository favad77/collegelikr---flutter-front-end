import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/revert_entity.dart';
import 'application_status_style.dart';

/// Card for the Revert tab — shows the amount, reason, a live 7-day countdown,
/// and a "Return Commission" CTA (hidden once settled / in review).
class RevertCard extends StatelessWidget {
  const RevertCard({
    super.key,
    required this.revert,
    required this.onReturnCommission,
  });

  final RevertEntity revert;
  final VoidCallback onReturnCommission;

  @override
  Widget build(BuildContext context) {
    final canAct = revert.status == RevertStatus.revert || revert.status == RevertStatus.error;
    final days = revert.daysRemaining;
    return SectionCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(revert.studentName, style: AppTextStyles.bodyBold.copyWith(fontSize: 16))),
              StatusBadge(
                label: ApplicationStatusStyle.revertLabel(revert.status),
                color: ApplicationStatusStyle.revertColor(revert.status),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('${revert.collegeName} · ${revert.stream} · ${revert.subStream}', style: AppTextStyles.caption),
          const SizedBox(height: 8),
          Text('Amount: ${AppFormatters.currency(revert.amountToRevert)}',
              style: AppTextStyles.bodyBold.copyWith(color: AppColors.darkOrange)),
          const SizedBox(height: 4),
          Text('Reason: ${revert.reason}', style: AppTextStyles.caption),
          if (canAct) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                SvgPicture.asset(
                  'assets/icons/figma/clock.svg',
                  width: 16,
                  height: 16,
                  colorFilter: ColorFilter.mode(days <= 2 ? AppColors.errorRed : AppColors.darkGrey, BlendMode.srcIn),
                ),
                const SizedBox(width: 4),
                Text(
                  days == 0 ? 'Deadline reached' : '$days day${days == 1 ? '' : 's'} remaining',
                  style: AppTextStyles.captionBold.copyWith(color: days <= 2 ? AppColors.errorRed : AppColors.darkGrey),
                ),
              ],
            ),
          ],
          if (revert.status == RevertStatus.error && revert.errorReason != null) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.errorRed.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(revert.errorReason!, style: AppTextStyles.caption.copyWith(color: AppColors.errorRed)),
            ),
          ],
          if (canAct) ...[
            const SizedBox(height: 12),
            AppPrimaryButton(
              label: revert.status == RevertStatus.error ? 'Re-submit' : 'Return Commission',
              onPressed: onReturnCommission,
              height: 12,
            ),
          ],
        ],
      ),
    );
  }
}
