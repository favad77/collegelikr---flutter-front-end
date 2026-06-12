import 'package:equatable/equatable.dart';

import '../../domain/entities/bank_account_entity.dart';
import '../../domain/entities/invoice_info_entity.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the member profile, bank accounts, and invoice info.
class ProfileRequested extends ProfileEvent {
  const ProfileRequested();
}

class ProfileUpdateSubmitted extends ProfileEvent {
  const ProfileUpdateSubmitted({this.fullName, this.whatsappNumber, this.companyName, this.profileImagePath});
  final String? fullName;
  final String? whatsappNumber;
  final String? companyName;
  final String? profileImagePath;

  @override
  List<Object?> get props => [fullName, whatsappNumber, companyName, profileImagePath];
}

class PasswordUpdateSubmitted extends ProfileEvent {
  const PasswordUpdateSubmitted({this.currentPassword, required this.newPassword, required this.confirmPassword});
  final String? currentPassword; // null for the Set-password flow
  final String newPassword;
  final String confirmPassword;

  @override
  List<Object?> get props => [currentPassword, newPassword, confirmPassword];
}

class BankAccountAdded extends ProfileEvent {
  const BankAccountAdded(this.account);
  final BankAccountEntity account;

  @override
  List<Object?> get props => [account];
}

class BankAccountDeleted extends ProfileEvent {
  const BankAccountDeleted(this.accountId);
  final String accountId;

  @override
  List<Object?> get props => [accountId];
}

class BankAccountSetPrimary extends ProfileEvent {
  const BankAccountSetPrimary(this.accountId);
  final String accountId;

  @override
  List<Object?> get props => [accountId];
}

class InvoiceInfoSaved extends ProfileEvent {
  const InvoiceInfoSaved(this.info);
  final InvoiceInfoEntity info;

  @override
  List<Object?> get props => [info];
}

class PincodeEntered extends ProfileEvent {
  const PincodeEntered(this.pincode);
  final String pincode;

  @override
  List<Object?> get props => [pincode];
}

class DeleteAccountSubmitted extends ProfileEvent {
  const DeleteAccountSubmitted({required this.questionAnswers, this.otherText, required this.confirmationText});
  final List<String> questionAnswers;
  final String? otherText;
  final String confirmationText;

  @override
  List<Object?> get props => [questionAnswers, otherText, confirmationText];
}

class LogoutRequested extends ProfileEvent {
  const LogoutRequested();
}
