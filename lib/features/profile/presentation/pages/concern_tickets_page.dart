import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/entities/concern_ticket_entity.dart';
import '../widgets/concern_ticket_card.dart';

class ConcernTicketsPage extends StatelessWidget {
  const ConcernTicketsPage({super.key});

  List<ConcernTicketEntity> get _mockTickets {
    final now = DateTime.now();
    return [
      ConcernTicketEntity(
        id: 't1',
        ticketNumber: 'TKT-20451',
        concernType: 'Commission',
        comment: 'My commission for application CL-00118 has not been credited yet despite the student paying.',
        status: ConcernTicketStatus.inProgress,
        createdAt: now.subtract(const Duration(days: 2)),
        adminResponse: 'We are verifying the payment with the college. Expect an update within 48 hours.',
      ),
      ConcernTicketEntity(
        id: 't2',
        ticketNumber: 'TKT-20390',
        concernType: 'Documentation and Account Verification',
        comment: 'My GST document was rejected but the reason is unclear.',
        status: ConcernTicketStatus.resolved,
        createdAt: now.subtract(const Duration(days: 9)),
        adminResponse: 'The uploaded image was blurry. A clear re-upload has now been verified.',
      ),
      ConcernTicketEntity(
        id: 't3',
        ticketNumber: 'TKT-20301',
        concernType: 'Payment Link',
        comment: 'The payment link generated for a lead is showing an expired page.',
        status: ConcernTicketStatus.open,
        createdAt: now.subtract(const Duration(days: 12)),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tickets = _mockTickets;
    return Scaffold(
      backgroundColor: AppColors.coolOffWhite,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.black,
        elevation: 0.5,
        title: Text('Concern Tickets', style: AppTextStyles.header.copyWith(fontSize: 18)),
      ),
      body: tickets.isEmpty
          ? const EmptyState(message: 'No concern tickets', icon: Icons.confirmation_number_outlined)
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tickets.length,
              itemBuilder: (context, index) => ConcernTicketCard(ticket: tickets[index]),
            ),
    );
  }
}
