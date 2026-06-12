import 'package:equatable/equatable.dart';

import '../../../kyc/domain/entities/kyc_document_entity.dart';
import '../../../profile/domain/entities/member_profile_entity.dart';
import '../../domain/entities/dashboard_metrics_entity.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/entities/revert_alert_entity.dart';

enum DashboardBannerType { none, profileIncomplete, kycPending }

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final DashboardMetricsEntity metrics;
  final List<NotificationEntity> recentNotifications;
  final List<RevertAlertEntity> activeReverts;
  final DashboardBannerType bannerType;
  final int? firstRechargeAmount;
  final MemberProfileEntity memberProfile;
  final KycDocumentEntity kycAadhaar;
  final KycDocumentEntity kycPan;

  const DashboardLoaded({
    required this.metrics,
    required this.recentNotifications,
    required this.activeReverts,
    required this.bannerType,
    required this.memberProfile,
    required this.kycAadhaar,
    required this.kycPan,
    this.firstRechargeAmount,
  });

  /// True once both mandatory KYC documents are verified.
  bool get isKycVerified => kycAadhaar.status == KycStatus.verified && kycPan.status == KycStatus.verified;

  DashboardLoaded copyWith({
    DashboardMetricsEntity? metrics,
    List<NotificationEntity>? recentNotifications,
    List<RevertAlertEntity>? activeReverts,
    DashboardBannerType? bannerType,
    int? firstRechargeAmount,
    MemberProfileEntity? memberProfile,
    KycDocumentEntity? kycAadhaar,
    KycDocumentEntity? kycPan,
  }) {
    return DashboardLoaded(
      metrics: metrics ?? this.metrics,
      recentNotifications: recentNotifications ?? this.recentNotifications,
      activeReverts: activeReverts ?? this.activeReverts,
      bannerType: bannerType ?? this.bannerType,
      firstRechargeAmount: firstRechargeAmount ?? this.firstRechargeAmount,
      memberProfile: memberProfile ?? this.memberProfile,
      kycAadhaar: kycAadhaar ?? this.kycAadhaar,
      kycPan: kycPan ?? this.kycPan,
    );
  }

  @override
  List<Object?> get props => [
        metrics,
        recentNotifications,
        activeReverts,
        bannerType,
        firstRechargeAmount,
        memberProfile,
        kycAadhaar,
        kycPan,
      ];
}

class ProfileCompleted extends DashboardState {}

class ConcernRaised extends DashboardState {
  final String ticketNumber;

  const ConcernRaised(this.ticketNumber);

  @override
  List<Object?> get props => [ticketNumber];
}

class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}
