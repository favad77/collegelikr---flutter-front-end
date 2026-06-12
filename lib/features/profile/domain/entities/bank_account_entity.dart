import 'package:equatable/equatable.dart';

class BankAccountEntity extends Equatable {
  const BankAccountEntity({
    required this.id,
    required this.accountHolderName,
    required this.accountNumber,
    required this.ifsc,
    required this.bankName,
    required this.isPrimary,
  });

  final String id;
  final String accountHolderName;
  final String accountNumber;
  final String ifsc;
  final String bankName;
  final bool isPrimary;

  BankAccountEntity copyWith({bool? isPrimary}) {
    return BankAccountEntity(
      id: id,
      accountHolderName: accountHolderName,
      accountNumber: accountNumber,
      ifsc: ifsc,
      bankName: bankName,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  @override
  List<Object?> get props => [id, accountHolderName, accountNumber, ifsc, bankName, isPrimary];
}
