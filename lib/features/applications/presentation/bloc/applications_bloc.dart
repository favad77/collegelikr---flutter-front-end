import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/application_entity.dart';
import '../../domain/entities/revert_entity.dart';
import 'applications_event.dart';
import 'applications_state.dart';

class ApplicationsBloc extends Bloc<ApplicationsEvent, ApplicationsState> {
  ApplicationsBloc() : super(const ApplicationsInitial()) {
    on<ApplicationsRequested>(_onRequested);
    on<ApplicationsFilterApplied>(_onApplicationsFilter);
    on<ProcessingFilterApplied>(_onProcessingFilter);
    on<FeeReceiptUploadRequested>(_onFeeReceiptUpload);
    on<PaymentLinkGenerateRequested>(_onPaymentLinkGenerate);
    on<WalletCredited>(_onWalletCredited);
    on<RevertWalletAdjustRequested>(_onRevertWalletAdjust);
    on<RevertAccountTransferSubmitted>(_onRevertAccountTransfer);
  }

  // Canonical (unfiltered) data held on the bloc.
  final List<ApplicationEntity> _applications = [];
  final List<ApplicationEntity> _processing = [];
  final List<ApplicationEntity> _conflict = [];
  final List<RevertEntity> _reverts = [];
  double _walletBalance = 0;

  ApplicationStatus? _applicationsFilter;
  ProcessingStatus? _processingFilter;

  Future<void> _onRequested(ApplicationsRequested event, Emitter<ApplicationsState> emit) async {
    emit(const ApplicationsLoading());
    await Future.delayed(const Duration(milliseconds: 600));
    _applications
      ..clear()
      ..addAll(_mockApplications());
    _processing
      ..clear()
      ..addAll(_mockProcessing());
    _conflict
      ..clear()
      ..addAll(_mockConflict());
    _reverts
      ..clear()
      ..addAll(_mockReverts());
    _walletBalance = 4200;
    _applicationsFilter = null;
    _processingFilter = null;
    emit(_buildLoaded());
  }

  void _onApplicationsFilter(ApplicationsFilterApplied event, Emitter<ApplicationsState> emit) {
    _applicationsFilter = event.status;
    emit(_buildLoaded());
  }

  void _onProcessingFilter(ProcessingFilterApplied event, Emitter<ApplicationsState> emit) {
    _processingFilter = event.status;
    emit(_buildLoaded());
  }

  void _onFeeReceiptUpload(FeeReceiptUploadRequested event, Emitter<ApplicationsState> emit) {
    final index = _applications.indexWhere((a) => a.id == event.applicationId);
    if (index == -1) return;
    final app = _applications.removeAt(index);
    _processing.insert(
      0,
      app.copyWith(
        status: ApplicationStatus.completed,
        processingStatus: ProcessingStatus.inReview,
        receiptSubmittedDate: DateTime.now(),
        receiptFileName: event.fileName,
        receiptFileSize: event.fileSize,
      ),
    );
    emit(FeeReceiptUploaded(event.applicationId));
    emit(_buildLoaded());
  }

  void _onPaymentLinkGenerate(PaymentLinkGenerateRequested event, Emitter<ApplicationsState> emit) {
    final app = _applications.firstWhere(
      (a) => a.id == event.applicationId,
      orElse: () => _applications.first,
    );
    final link = 'https://collegelinkr.com/pay/${app.applicationNumber}?ref=COLKr776655';
    Clipboard.setData(ClipboardData(text: link));
    emit(PaymentLinkGenerated(applicationId: event.applicationId, paymentLink: link));
    emit(_buildLoaded());
  }

  void _onWalletCredited(WalletCredited event, Emitter<ApplicationsState> emit) {
    _walletBalance += event.totalCredit;
    emit(_buildLoaded());
  }

  void _onRevertWalletAdjust(RevertWalletAdjustRequested event, Emitter<ApplicationsState> emit) {
    final index = _reverts.indexWhere((r) => r.id == event.revertId);
    if (index == -1) return;
    final revert = _reverts[index];
    if (_walletBalance < revert.amountToRevert) {
      emit(RevertWalletInsufficient(revertId: revert.id, shortfall: revert.amountToRevert - _walletBalance));
      emit(_buildLoaded());
      return;
    }
    _walletBalance -= revert.amountToRevert;
    _reverts[index] = revert.copyWith(status: RevertStatus.refundReceived);
    emit(const RevertRefundSubmitted('Commission adjusted from your wallet.'));
    emit(_buildLoaded());
  }

  void _onRevertAccountTransfer(RevertAccountTransferSubmitted event, Emitter<ApplicationsState> emit) {
    final index = _reverts.indexWhere((r) => r.id == event.revertId);
    if (index == -1) return;
    _reverts[index] = _reverts[index].copyWith(status: RevertStatus.inReview);
    emit(const RevertRefundSubmitted('Transfer details submitted. Pending Admin review.'));
    emit(_buildLoaded());
  }

  ApplicationsLoaded _buildLoaded() {
    final filteredApps = _applicationsFilter == null
        ? _applications
        : _applications.where((a) => a.status == _applicationsFilter).toList();
    final filteredProcessing = _processingFilter == null
        ? _processing
        : _processing.where((a) => a.processingStatus == _processingFilter).toList();

    return ApplicationsLoaded(
      applications: List.of(filteredApps),
      processingApps: List.of(filteredProcessing),
      conflictApps: List.of(_conflict),
      reverts: List.of(_reverts),
      totalApplicationsCount: _applications.length,
      totalProcessingCount: _processing.length,
      totalConflictCount: _conflict.length,
      totalRevertCount: _reverts.length,
      walletBalance: _walletBalance,
      applicationsFilter: _applicationsFilter,
      processingFilter: _processingFilter,
    );
  }

  // ── Mock data ──────────────────────────────────────────────────────────

  static const _expert = ExpertEntity(
    name: 'Rajesh Kumar',
    phone: '+91 98765 00001',
    email: 'rajesh@collegelinkr.com',
  );

  List<ApplicationEntity> _mockApplications() => [
        ApplicationEntity(
          id: 'app_1',
          applicationNumber: 'CL-00123',
          leadName: 'Priya Mehta',
          collegeName: 'IIM Bangalore',
          stream: 'Management',
          subStream: 'MBA Marketing',
          phone: '+91 98765 11111',
          email: 'priya@email.com',
          status: ApplicationStatus.inProgress,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          assignedExpert: _expert,
        ),
        ApplicationEntity(
          id: 'app_2',
          applicationNumber: 'CL-00124',
          leadName: 'Karan Verma',
          collegeName: 'BITS Pilani',
          stream: 'Engineering',
          subStream: 'Computer Science',
          phone: '+91 98765 22222',
          email: 'karan@email.com',
          status: ApplicationStatus.actionRequired,
          createdAt: DateTime.now().subtract(const Duration(days: 4)),
          assignedExpert: _expert,
        ),
        ApplicationEntity(
          id: 'app_3',
          applicationNumber: 'CL-00125',
          leadName: 'Sara Khan',
          collegeName: 'Christ University',
          stream: 'Management',
          subStream: 'BBA',
          phone: '+91 98765 33333',
          email: 'sara@email.com',
          status: ApplicationStatus.completed,
          createdAt: DateTime.now().subtract(const Duration(days: 6)),
        ),
      ];

  List<ApplicationEntity> _mockProcessing() => [
        ApplicationEntity(
          id: 'proc_1',
          applicationNumber: 'CL-00120',
          leadName: 'Aditya Rao',
          collegeName: 'VIT Vellore',
          stream: 'Engineering',
          subStream: 'Electronics',
          phone: '+91 98765 44444',
          email: 'aditya@email.com',
          status: ApplicationStatus.completed,
          createdAt: DateTime.now().subtract(const Duration(days: 9)),
          processingStatus: ProcessingStatus.inReview,
          receiptSubmittedDate: DateTime.now().subtract(const Duration(days: 1)),
          receiptFileName: 'fee_receipt.pdf',
          receiptFileSize: 2202009,
          assignedExpert: _expert,
        ),
        ApplicationEntity(
          id: 'proc_2',
          applicationNumber: 'CL-00121',
          leadName: 'Neha Joshi',
          collegeName: 'Symbiosis Pune',
          stream: 'Management',
          subStream: 'MBA HR',
          phone: '+91 98765 55555',
          email: 'neha@email.com',
          status: ApplicationStatus.completed,
          createdAt: DateTime.now().subtract(const Duration(days: 12)),
          processingStatus: ProcessingStatus.initiatedToCollege,
          receiptSubmittedDate: DateTime.now().subtract(const Duration(days: 5)),
          receiptFileName: 'receipt_neha.jpg',
          receiptFileSize: 1048576,
          assignedExpert: _expert,
        ),
      ];

  List<ApplicationEntity> _mockConflict() => [
        ApplicationEntity(
          id: 'conf_1',
          applicationNumber: 'CL-00110',
          leadName: 'Rohit Das',
          collegeName: 'Amity University',
          stream: 'Law',
          subStream: 'BA LLB',
          phone: '+91 98765 66666',
          email: 'rohit@email.com',
          status: ApplicationStatus.completed,
          createdAt: DateTime.now().subtract(const Duration(days: 15)),
          receiptRejectedDate: DateTime.now().subtract(const Duration(days: 2)),
          conflictReason: 'Receipt was submitted by another member for the same student.',
        ),
      ];

  List<RevertEntity> _mockReverts() => [
        RevertEntity(
          id: 'rev_1',
          applicationNumber: 'CL-00100',
          studentName: 'Priya Mehta',
          collegeName: 'IIM Bangalore',
          stream: 'Management',
          subStream: 'MBA Marketing',
          amountToRevert: 15000,
          reason: 'Student Reverted Admission',
          revertMarkedAt: DateTime.now().subtract(const Duration(days: 3)),
          status: RevertStatus.revert,
        ),
        RevertEntity(
          id: 'rev_2',
          applicationNumber: 'CL-00101',
          studentName: 'Karan Verma',
          collegeName: 'BITS Pilani',
          stream: 'Engineering',
          subStream: 'Computer Science',
          amountToRevert: 8000,
          reason: 'Admission Cancelled by College',
          revertMarkedAt: DateTime.now().subtract(const Duration(days: 6)),
          status: RevertStatus.error,
          errorReason: 'Transaction ID could not be verified. Please re-submit.',
        ),
      ];
}
