import 'package:equatable/equatable.dart';

class DashboardMetricsEntity extends Equatable {
  final double walletBalance;
  final double totalRevenue;
  final int totalLeadsPicked;
  final int activeApplications;
  final int applicationsPaymentPending;

  const DashboardMetricsEntity({
    required this.walletBalance,
    required this.totalRevenue,
    required this.totalLeadsPicked,
    required this.activeApplications,
    required this.applicationsPaymentPending,
  });

  DashboardMetricsEntity copyWith({double? walletBalance}) {
    return DashboardMetricsEntity(
      walletBalance: walletBalance ?? this.walletBalance,
      totalRevenue: totalRevenue,
      totalLeadsPicked: totalLeadsPicked,
      activeApplications: activeApplications,
      applicationsPaymentPending: applicationsPaymentPending,
    );
  }

  @override
  List<Object?> get props => [
        walletBalance,
        totalRevenue,
        totalLeadsPicked,
        activeApplications,
        applicationsPaymentPending,
      ];
}
