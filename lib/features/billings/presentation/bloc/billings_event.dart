import 'package:equatable/equatable.dart';

abstract class BillingsEvent extends Equatable {
  const BillingsEvent();

  @override
  List<Object?> get props => [];
}

/// Loads all four billing tabs at once.
class BillingsRequested extends BillingsEvent {
  const BillingsRequested();
}
