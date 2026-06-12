import 'package:equatable/equatable.dart';

/// A single lead. In the Locked tab [phone]/[email] are null (never shown);
/// they are only populated once the lead has been picked (Unlocked tab).
class LeadEntity extends Equatable {
  const LeadEntity({
    required this.id,
    required this.name,
    required this.currentLocationCity,
    required this.preferredLocationCity,
    required this.stream,
    required this.subStream,
    required this.budget,
    required this.costToPick,
    required this.isPicked,
    this.phone,
    this.email,
    this.pickedDate,
    this.invoiceNumber,
  });

  final String id;
  final String name;
  final String currentLocationCity;
  final String preferredLocationCity;
  final String stream;
  final String subStream;
  final double budget;
  final double costToPick;
  final bool isPicked;

  /// Null in the Locked tab — never display.
  final String? phone;
  final String? email;

  /// Unlocked only.
  final DateTime? pickedDate;
  final String? invoiceNumber;

  LeadEntity copyWith({
    bool? isPicked,
    String? phone,
    String? email,
    DateTime? pickedDate,
    String? invoiceNumber,
  }) {
    return LeadEntity(
      id: id,
      name: name,
      currentLocationCity: currentLocationCity,
      preferredLocationCity: preferredLocationCity,
      stream: stream,
      subStream: subStream,
      budget: budget,
      costToPick: costToPick,
      isPicked: isPicked ?? this.isPicked,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      pickedDate: pickedDate ?? this.pickedDate,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        currentLocationCity,
        preferredLocationCity,
        stream,
        subStream,
        budget,
        costToPick,
        isPicked,
        phone,
        email,
        pickedDate,
        invoiceNumber,
      ];
}
