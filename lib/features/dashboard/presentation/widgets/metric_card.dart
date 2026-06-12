import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/dashboard_metrics_entity.dart';

/// Border/icon accent color shared by all dashboard metric cards.
const Color _borderOrange = Color(0xFFFFAA21);

/// 2x2 grid of dashboard metric cards: Available Balance, Total Revenue,
/// Total Leads Picked and Active Applications.
class DashboardMetricGrid extends StatelessWidget {
  const DashboardMetricGrid({
    super.key,
    required this.metrics,
    required this.onAddFundTap,
  });

  final DashboardMetricsEntity metrics;
  final VoidCallback onAddFundTap;

  @override
  Widget build(BuildContext context) {
    final balanceCard = _MetricCard(
      iconAsset: 'assets/icons/figma/wallet.svg',
      label: 'Available Balance',
      value: AppFormatters.currency(metrics.walletBalance),
      dark: true,
      isNegative: metrics.walletBalance < 0,
      footer: GestureDetector(
        onTap: onAddFundTap,
        child: Text(
          'Add Fund',
          style: AppTextStyles.bodyBold.copyWith(color: _borderOrange),
        ),
      ),
    );
    final revenueCard = _MetricCard(
      iconAsset: 'assets/icons/figma/chart.svg',
      label: 'Total Revenue',
      value: AppFormatters.currency(metrics.totalRevenue),
    );
    final leadsCard = _MetricCard(
      iconAsset: 'assets/icons/figma/users.svg',
      label: 'Total Leads Picked',
      value: '${metrics.totalLeadsPicked}',
    );
    final applicationsCard = _MetricCard(
      iconAsset: 'assets/icons/figma/application.svg',
      label: 'Active Applications',
      value: '${metrics.activeApplications}',
      subtitle: '${metrics.applicationsPaymentPending} with payment pending',
    );

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: balanceCard),
              const SizedBox(width: 12),
              Expanded(child: revenueCard),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: leadsCard),
              const SizedBox(width: 12),
              Expanded(child: applicationsCard),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.iconAsset,
    required this.label,
    required this.value,
    this.dark = false,
    this.isNegative = false,
    this.subtitle,
    this.footer,
  });

  final String iconAsset;
  final String label;
  final String value;
  final bool dark;
  final bool isNegative;
  final String? subtitle;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    const iconColor = _borderOrange;
    final labelColor = dark ? AppColors.white : AppColors.darkGrey;
    final valueColor = isNegative
        ? AppColors.errorRed
        : (dark ? AppColors.white : AppColors.black);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          iconAsset,
          width: 22,
          height: 22,
          colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
        ),
        const SizedBox(height: 20),
        Text(
          value,
          style: AppTextStyles.header.copyWith(fontSize: 18, color: valueColor),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: labelColor),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: AppTextStyles.caption.copyWith(color: labelColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        if (footer != null) ...[const SizedBox(height: 2), footer!],
      ],
    );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: dark ? AppColors.navyBlue : AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF888888), width: 1),
      ),
      child: content,
    );
  }
}
