import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/commission_entity.dart';
import '../../domain/entities/paid_application_entity.dart';
import '../../domain/entities/refund_entity.dart';
import '../../domain/entities/wallet_transaction_entity.dart';
import 'billings_event.dart';
import 'billings_state.dart';

class BillingsBloc extends Bloc<BillingsEvent, BillingsState> {
  BillingsBloc() : super(const BillingsInitial()) {
    on<BillingsRequested>(_onRequested);
  }

  Future<void> _onRequested(BillingsRequested event, Emitter<BillingsState> emit) async {
    emit(const BillingsLoading());
    await Future.delayed(const Duration(milliseconds: 600));
    emit(BillingsLoaded(
      transactions: _mockTransactions(),
      paidApplications: _mockPaidApplications(),
      commissions: _mockCommissions(),
      refunds: _mockRefunds(),
    ));
  }

  // ── Mock data ──────────────────────────────────────────────────────────

  List<WalletTransactionEntity> _mockTransactions() {
    final now = DateTime.now();
    return [
      WalletRechargeTransaction(
        id: 'tx_1',
        date: now.subtract(const Duration(days: 1)),
        baseAmount: 100000,
        extraCredit: 15000,
        invoiceNumber: 'INV-10231',
      ),
      LeadPickedWalletTransaction(
        id: 'tx_2',
        date: now.subtract(const Duration(days: 2)),
        leadName: 'Rahul Sharma',
        amountPaid: 500,
        pickedDate: now.subtract(const Duration(days: 2)),
      ),
      LeadPickedOnlineTransaction(
        id: 'tx_3',
        date: now.subtract(const Duration(days: 4)),
        leadName: 'Priya Nair',
        amountPaid: 750,
        invoiceNumber: 'INV-10245',
      ),
      CommissionRefundWalletTransaction(
        id: 'tx_4',
        date: now.subtract(const Duration(days: 7)),
        amountDeducted: 15000,
        applicationNumber: 'CL-00100',
        creditNoteNumber: 'CN-5012',
        invoiceNumber: 'INV-9980',
      ),
    ];
  }

  List<PaidApplicationEntity> _mockPaidApplications() {
    final now = DateTime.now();
    return [
      PaidApplicationEntity(
        id: 'pa_1',
        applicationNumber: 'CL-00118',
        studentName: 'Aditya Rao',
        collegeName: 'VIT Vellore',
        courseName: 'B.Tech Electronics',
        amountPaid: 45000,
        paidDate: now.subtract(const Duration(days: 8)),
        invoiceNumber: 'INV-10120',
      ),
      PaidApplicationEntity(
        id: 'pa_2',
        applicationNumber: 'CL-00112',
        studentName: 'Neha Joshi',
        collegeName: 'Symbiosis Pune',
        courseName: 'MBA HR',
        amountPaid: 120000,
        paidDate: now.subtract(const Duration(days: 14)),
        invoiceNumber: 'INV-10090',
      ),
    ];
  }

  List<CommissionEntity> _mockCommissions() {
    final now = DateTime.now();
    return [
      CommissionEntity(
        id: 'cm_1',
        applicationNumber: 'CL-00118',
        studentName: 'Aditya Rao',
        collegeName: 'VIT Vellore',
        courseName: 'B.Tech Electronics',
        commissionAmount: 18000,
        creditedDate: now.subtract(const Duration(days: 5)),
        invoiceNumber: 'CINV-3021',
      ),
      CommissionEntity(
        id: 'cm_2',
        applicationNumber: 'CL-00112',
        studentName: 'Neha Joshi',
        collegeName: 'Symbiosis Pune',
        courseName: 'MBA HR',
        commissionAmount: 40000,
        creditedDate: now.subtract(const Duration(days: 11)),
        invoiceNumber: 'CINV-2980',
      ),
    ];
  }

  List<RefundEntity> _mockRefunds() {
    final now = DateTime.now();
    return [
      RefundEntity(
        id: 'rf_1',
        applicationNumber: 'CL-00099',
        studentName: 'Mohit Gupta',
        amount: 12000,
        processedDate: now.subtract(const Duration(days: 9)),
        transactionId: 'TXN8890021',
        creditNoteNumber: 'CN-4980',
      ),
    ];
  }
}
