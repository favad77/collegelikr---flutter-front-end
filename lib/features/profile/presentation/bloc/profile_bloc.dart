import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/bank_account_entity.dart';
import '../../domain/entities/invoice_info_entity.dart';
import '../../domain/entities/member_profile_entity.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc() : super(const ProfileInitial()) {
    on<ProfileRequested>(_onRequested);
    on<ProfileUpdateSubmitted>(_onUpdate);
    on<PasswordUpdateSubmitted>(_onPassword);
    on<BankAccountAdded>(_onBankAdded);
    on<BankAccountDeleted>(_onBankDeleted);
    on<BankAccountSetPrimary>(_onBankSetPrimary);
    on<InvoiceInfoSaved>(_onInvoiceSaved);
    on<PincodeEntered>(_onPincode);
    on<DeleteAccountSubmitted>(_onDeleteAccount);
    on<LogoutRequested>(_onLogout);
  }

  late MemberProfileEntity _profile;
  final List<BankAccountEntity> _bankAccounts = [];
  InvoiceInfoEntity? _invoiceInfo;
  bool _hasPassword = true;

  Future<void> _onRequested(ProfileRequested event, Emitter<ProfileState> emit) async {
    emit(const ProfileLoading());
    await Future.delayed(const Duration(milliseconds: 500));
    _profile = const MemberProfileEntity(
      memberId: 'COLKr776655',
      fullName: 'Aakash Sharma',
      phone: '+91 9876543210',
      email: 'aakash@email.com',
      isPhoneVerified: true,
      isEmailVerified: true,
      whatsappNumber: '+91 9876543210',
      companyName: 'Sharma Consultancy',
    );
    _bankAccounts
      ..clear()
      ..addAll(const [
        BankAccountEntity(
          id: 'bank_1',
          accountHolderName: 'Aakash Sharma',
          accountNumber: '123456789012',
          ifsc: 'HDFC0001234',
          bankName: 'HDFC Bank',
          isPrimary: true,
        ),
        BankAccountEntity(
          id: 'bank_2',
          accountHolderName: 'Aakash Sharma',
          accountNumber: '998877665544',
          ifsc: 'ICIC0005678',
          bankName: 'ICICI Bank',
          isPrimary: false,
        ),
      ]);
    _invoiceInfo = null;
    _hasPassword = true;
    emit(_buildLoaded());
  }

  void _onUpdate(ProfileUpdateSubmitted event, Emitter<ProfileState> emit) {
    _profile = _profile.copyWith(
      fullName: event.fullName,
      whatsappNumber: event.whatsappNumber,
      companyName: event.companyName,
    );
    emit(const ProfileUpdateSuccess());
    emit(_buildLoaded());
  }

  void _onPassword(PasswordUpdateSubmitted event, Emitter<ProfileState> emit) {
    if (event.newPassword != event.confirmPassword) {
      emit(const ProfileError('Passwords do not match.'));
      emit(_buildLoaded());
      return;
    }
    _hasPassword = true;
    emit(const PasswordUpdateSuccess());
  }

  void _onBankAdded(BankAccountAdded event, Emitter<ProfileState> emit) {
    // First account is always primary.
    final account = _bankAccounts.isEmpty ? event.account.copyWith(isPrimary: true) : event.account;
    if (account.isPrimary) {
      for (var i = 0; i < _bankAccounts.length; i++) {
        _bankAccounts[i] = _bankAccounts[i].copyWith(isPrimary: false);
      }
    }
    _bankAccounts.add(account);
    emit(const BankAccountSaveSuccess('Bank account added.'));
    emit(_buildLoaded());
  }

  void _onBankDeleted(BankAccountDeleted event, Emitter<ProfileState> emit) {
    if (_bankAccounts.length == 1) {
      emit(const ProfileError('At least one bank account is required. Please add a new account before deleting.'));
      emit(_buildLoaded());
      return;
    }
    final removed = _bankAccounts.firstWhere((a) => a.id == event.accountId);
    _bankAccounts.removeWhere((a) => a.id == event.accountId);
    // If the primary was deleted, promote the first remaining account.
    if (removed.isPrimary && _bankAccounts.isNotEmpty) {
      _bankAccounts[0] = _bankAccounts[0].copyWith(isPrimary: true);
    }
    emit(const BankAccountSaveSuccess('Bank account deleted.'));
    emit(_buildLoaded());
  }

  void _onBankSetPrimary(BankAccountSetPrimary event, Emitter<ProfileState> emit) {
    for (var i = 0; i < _bankAccounts.length; i++) {
      _bankAccounts[i] = _bankAccounts[i].copyWith(isPrimary: _bankAccounts[i].id == event.accountId);
    }
    emit(const BankAccountSaveSuccess('Primary account updated.'));
    emit(_buildLoaded());
  }

  void _onInvoiceSaved(InvoiceInfoSaved event, Emitter<ProfileState> emit) {
    _invoiceInfo = event.info;
    emit(const InvoiceInfoSaveSuccess());
    emit(_buildLoaded());
  }

  Future<void> _onPincode(PincodeEntered event, Emitter<ProfileState> emit) async {
    if (event.pincode.length != 6) return;
    await Future.delayed(const Duration(milliseconds: 400));
    // Mock resolution.
    const lookup = {
      '560001': ('Bengaluru', 'Karnataka'),
      '110001': ('New Delhi', 'Delhi'),
      '400001': ('Mumbai', 'Maharashtra'),
    };
    final match = lookup[event.pincode];
    if (match == null) {
      emit(const ProfileError('Invalid pincode'));
      emit(_buildLoaded());
      return;
    }
    emit(PincodeResolved(city: match.$1, state: match.$2));
  }

  Future<void> _onDeleteAccount(DeleteAccountSubmitted event, Emitter<ProfileState> emit) async {
    if (event.confirmationText.trim().toUpperCase() != 'DELETE') {
      emit(const ProfileError('Please type DELETE to confirm.'));
      emit(_buildLoaded());
      return;
    }
    await Future.delayed(const Duration(milliseconds: 600));
    emit(const AccountDeleted());
  }

  void _onLogout(LogoutRequested event, Emitter<ProfileState> emit) {
    emit(const LoggedOut());
  }

  ProfileLoaded _buildLoaded() => ProfileLoaded(
        profile: _profile,
        bankAccounts: List.of(_bankAccounts),
        invoiceInfo: _invoiceInfo,
        hasPassword: _hasPassword,
      );
}
