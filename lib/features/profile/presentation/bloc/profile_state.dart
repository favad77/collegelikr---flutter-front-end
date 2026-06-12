import 'package:equatable/equatable.dart';

import '../../domain/entities/bank_account_entity.dart';
import '../../domain/entities/invoice_info_entity.dart';
import '../../domain/entities/member_profile_entity.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

class ProfileLoaded extends ProfileState {
  const ProfileLoaded({
    required this.profile,
    required this.bankAccounts,
    required this.hasPassword,
    this.invoiceInfo,
  });

  final MemberProfileEntity profile;
  final List<BankAccountEntity> bankAccounts;
  final InvoiceInfoEntity? invoiceInfo;
  final bool hasPassword;

  @override
  List<Object?> get props => [profile, bankAccounts, invoiceInfo, hasPassword];
}

/// Transient signals (the page caches the last [ProfileLoaded]).
class ProfileUpdateSuccess extends ProfileState {
  const ProfileUpdateSuccess();
}

class PasswordUpdateSuccess extends ProfileState {
  const PasswordUpdateSuccess();
}

class BankAccountSaveSuccess extends ProfileState {
  const BankAccountSaveSuccess(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class InvoiceInfoSaveSuccess extends ProfileState {
  const InvoiceInfoSaveSuccess();
}

class PincodeResolved extends ProfileState {
  const PincodeResolved({required this.city, required this.state});
  final String city;
  final String state;

  @override
  List<Object?> get props => [city, state];
}

class AccountDeleted extends ProfileState {
  const AccountDeleted();
}

class LoggedOut extends ProfileState {
  const LoggedOut();
}

class ProfileError extends ProfileState {
  const ProfileError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
