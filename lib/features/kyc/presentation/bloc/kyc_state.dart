import 'package:equatable/equatable.dart';

import '../../domain/entities/kyc_document_entity.dart';

abstract class KycState extends Equatable {
  const KycState();

  @override
  List<Object?> get props => [];
}

class KycInitial extends KycState {
  const KycInitial();
}

class KycLoading extends KycState {
  const KycLoading();
}

class KycLoaded extends KycState {
  const KycLoaded({
    required this.aadhaar,
    required this.pan,
    this.gst,
    this.cin,
    this.tan,
  });

  final KycDocumentEntity aadhaar;
  final KycDocumentEntity pan;
  final KycDocumentEntity? gst;
  final KycDocumentEntity? cin;
  final KycDocumentEntity? tan;

  /// Account is verified once both mandatory docs are verified.
  bool get isAccountVerified => aadhaar.status == KycStatus.verified && pan.status == KycStatus.verified;

  @override
  List<Object?> get props => [aadhaar, pan, gst, cin, tan];
}

/// Transient signal: a submission succeeded.
class KycSubmissionSuccess extends KycState {
  const KycSubmissionSuccess(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class KycError extends KycState {
  const KycError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
