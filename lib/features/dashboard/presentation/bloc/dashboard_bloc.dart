import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../kyc/domain/entities/kyc_document_entity.dart';
import '../../../profile/domain/entities/member_profile_entity.dart';
import '../../domain/entities/dashboard_metrics_entity.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/entities/revert_alert_entity.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc() : super(DashboardInitial()) {
    on<DashboardDataRequested>(_onDataRequested);
    on<CompleteProfileSubmitted>(_onCompleteProfileSubmitted);
    on<RaiseConcernSubmitted>(_onRaiseConcernSubmitted);
    on<WalletRechargeConfirmed>(_onWalletRechargeConfirmed);
    on<DashboardKycDocSubmitted>(_onKycDocSubmitted);
  }

  void _onDataRequested(DashboardDataRequested event, Emitter<DashboardState> emit) async {
    emit(DashboardLoading());
    await Future.delayed(const Duration(milliseconds: 600));

    emit(
      DashboardLoaded(
        metrics: const DashboardMetricsEntity(
          walletBalance: -2500,
          totalRevenue: 184500,
          totalLeadsPicked: 48,
          activeApplications: 12,
          applicationsPaymentPending: 3,
        ),
        recentNotifications: [
          NotificationEntity(
            id: 'ntf_1',
            title: 'New Lead Available',
            message: 'A new lead from Mumbai matches your filters.',
            timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
            isRead: false,
            type: NotificationType.lead,
          ),
          NotificationEntity(
            id: 'ntf_2',
            title: 'Application Status Updated',
            message: 'Application for Riya Sharma moved to Processing.',
            timestamp: DateTime.now().subtract(const Duration(hours: 5)),
            isRead: false,
            type: NotificationType.application,
          ),
          NotificationEntity(
            id: 'ntf_3',
            title: 'Commission Credited',
            message: '₹4,500 commission credited for ABC Institute.',
            timestamp: DateTime.now().subtract(const Duration(days: 1)),
            isRead: true,
            type: NotificationType.commission,
          ),
          NotificationEntity(
            id: 'ntf_4',
            title: 'KYC Reminder',
            message: 'Please complete your KYC to unlock payouts.',
            timestamp: DateTime.now().subtract(const Duration(days: 2)),
            isRead: true,
            type: NotificationType.kyc,
          ),
        ],
        activeReverts: [
          RevertAlertEntity(
            id: 'rev_1',
            applicationId: 'APP-10293',
            studentName: 'Aarav Mehta',
            collegeName: 'ABC Institute of Technology',
            reason: 'Fee receipt mismatch — please re-upload or transfer.',
            revertMarkedAt: DateTime.now().subtract(const Duration(days: 2)),
          ),
        ],
        bannerType: DashboardBannerType.profileIncomplete,
        firstRechargeAmount: null,
        memberProfile: const MemberProfileEntity(
          memberId: 'CC-2024-00847',
          fullName: 'Sunny Bankawat',
          phone: '+91 9876543210',
          email: null,
          isPhoneVerified: true,
          isEmailVerified: false,
        ),
        kycAadhaar: const KycDocumentEntity(type: DocumentType.aadhaar, status: KycStatus.notAdded),
        kycPan: const KycDocumentEntity(type: DocumentType.pan, status: KycStatus.notAdded),
      ),
    );
  }

  void _onCompleteProfileSubmitted(CompleteProfileSubmitted event, Emitter<DashboardState> emit) async {
    final current = state;
    if (current is! DashboardLoaded) return;

    if ((event.fullName == null || event.fullName!.trim().isEmpty)) {
      emit(const DashboardError('Please enter your full name.'));
      emit(current);
      return;
    }

    emit(DashboardLoading());
    await Future.delayed(const Duration(milliseconds: 800));

    emit(ProfileCompleted());
    emit(current.copyWith(bannerType: DashboardBannerType.none));
  }

  void _onRaiseConcernSubmitted(RaiseConcernSubmitted event, Emitter<DashboardState> emit) async {
    final current = state;
    if (current is! DashboardLoaded) return;

    if (event.comment.trim().length < 50 || event.comment.trim().length > 500) {
      emit(const DashboardError('Comment must be between 50 and 500 characters.'));
      emit(current);
      return;
    }

    emit(DashboardLoading());
    await Future.delayed(const Duration(milliseconds: 800));

    emit(const ConcernRaised('CT-20260611'));
    emit(current);
  }

  void _onWalletRechargeConfirmed(WalletRechargeConfirmed event, Emitter<DashboardState> emit) {
    final current = state;
    if (current is! DashboardLoaded) return;

    emit(
      current.copyWith(
        metrics: current.metrics.copyWith(
          walletBalance: current.metrics.walletBalance + event.totalCredited,
        ),
        firstRechargeAmount: current.firstRechargeAmount ?? event.totalCredited,
      ),
    );
  }

  void _onKycDocSubmitted(DashboardKycDocSubmitted event, Emitter<DashboardState> emit) {
    final current = state;
    if (current is! DashboardLoaded) return;

    final updatedDoc = (event.docType == DocumentType.aadhaar ? current.kycAadhaar : current.kycPan).copyWith(
      status: KycStatus.awaitingReview,
      documentNumber: event.docNumber,
      fileName: event.fileName,
    );

    emit(
      current.copyWith(
        kycAadhaar: event.docType == DocumentType.aadhaar ? updatedDoc : current.kycAadhaar,
        kycPan: event.docType == DocumentType.pan ? updatedDoc : current.kycPan,
      ),
    );
  }
}
