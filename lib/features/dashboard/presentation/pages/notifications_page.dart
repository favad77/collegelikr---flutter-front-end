import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import '../widgets/notification_card.dart';

/// Full notifications list, reached via the Dashboard's bell icon or
/// "View All" link. Reuses the same [DashboardBloc] data.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DashboardBloc()..add(DashboardDataRequested()),
      child: Scaffold(
        backgroundColor: AppColors.coolOffWhite,
        appBar: AppBar(
          title: const Text('Notifications'),
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.black,
          elevation: 0,
        ),
        body: BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, state) {
            if (state is! DashboardLoaded) {
              return const Center(child: CircularProgressIndicator(color: AppColors.navyBlue));
            }

            if (state.recentNotifications.isEmpty) {
              return const EmptyState(message: 'No notifications yet');
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.recentNotifications.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) => NotificationCard(notification: state.recentNotifications[index]),
            );
          },
        ),
      ),
    );
  }
}
