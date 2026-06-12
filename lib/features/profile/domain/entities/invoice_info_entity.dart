import 'package:equatable/equatable.dart';

class InvoiceInfoEntity extends Equatable {
  const InvoiceInfoEntity({
    required this.legalName,
    required this.addressLine,
    required this.pincode,
    required this.city,
    required this.state,
    this.gstNumber,
  });

  final String legalName;
  final String addressLine;
  final String pincode;
  final String city;
  final String state;
  final String? gstNumber;

  @override
  List<Object?> get props => [legalName, addressLine, pincode, city, state, gstNumber];
}
