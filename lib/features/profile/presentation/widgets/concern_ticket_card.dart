import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/concern_ticket_entity.dart';

/// Expandable concern ticket card with a status badge.
class ConcernTicketCard extends StatefulWidget {
  const ConcernTicketCard({super.key, required this.ticket});

  final ConcernTicketEntity ticket;

  @override
  State<ConcernTicketCard> createState() => _ConcernTicketCardState();
}

class _ConcernTicketCardState extends State<ConcernTicketCard> {
  bool _expanded = false;

  String get _statusLabel {
    switch (widget.ticket.status) {
      case ConcernTicketStatus.open:
        return 'Open';
      case ConcernTicketStatus.inProgress:
        return 'In Progress';
      case ConcernTicketStatus.resolved:
        return 'Resolved';
      case ConcernTicketStatus.closed:
        return 'Closed';
    }
  }

  Color get _statusColor {
    switch (widget.ticket.status) {
      case ConcernTicketStatus.open:
        return AppColors.lightOrange;
      case ConcernTicketStatus.inProgress:
        return AppColors.navyBlue;
      case ConcernTicketStatus.resolved:
        return const Color(0xFF2E7D32);
      case ConcernTicketStatus.closed:
        return AppColors.darkGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticket = widget.ticket;
    return SectionCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: () => setState(() => _expanded = !_expanded),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(ticket.concernType, style: AppTextStyles.bodyBold.copyWith(fontSize: 15))),
              StatusBadge(label: _statusLabel, color: _statusColor),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text('#${ticket.ticketNumber}', style: AppTextStyles.captionBold),
              const Spacer(),
              Text(AppFormatters.date(ticket.createdAt), style: AppTextStyles.caption),
              const SizedBox(width: 4),
              AnimatedRotation(
                turns: _expanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 200),
                child: SvgPicture.asset(
                  'assets/icons/figma/chevron_down.svg',
                  width: 16,
                  height: 16,
                  colorFilter: const ColorFilter.mode(AppColors.darkGrey, BlendMode.srcIn),
                ),
              ),
            ],
          ),
          if (_expanded) ...[
            const Divider(height: 18, color: AppColors.grey),
            Text('Your concern', style: AppTextStyles.label),
            const SizedBox(height: 4),
            Text(ticket.comment, style: AppTextStyles.body),
            if (ticket.adminResponse != null) ...[
              const SizedBox(height: 12),
              Text('Response', style: AppTextStyles.label),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.navyBlue.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(ticket.adminResponse!, style: AppTextStyles.body),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
