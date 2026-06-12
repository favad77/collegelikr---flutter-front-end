import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/kyc_document_entity.dart';
import 'kyc_event.dart';
import 'kyc_state.dart';

class KycBloc extends Bloc<KycEvent, KycState> {
  KycBloc() : super(const KycInitial()) {
    on<KycStatusRequested>(_onStatusRequested);
    on<MandatoryKycSubmitted>(_onMandatorySubmitted);
    on<OptionalDocSubmitted>(_onOptionalSubmitted);
  }

  KycDocumentEntity _aadhaar = const KycDocumentEntity(type: DocumentType.aadhaar, status: KycStatus.notAdded);
  KycDocumentEntity _pan = const KycDocumentEntity(type: DocumentType.pan, status: KycStatus.notAdded);
  KycDocumentEntity? _gst;
  KycDocumentEntity? _cin;
  KycDocumentEntity? _tan;

  Future<void> _onStatusRequested(KycStatusRequested event, Emitter<KycState> emit) async {
    emit(const KycLoading());
    await Future.delayed(const Duration(milliseconds: 500));
    // Mock starting state: PAN already verified, Aadhaar awaiting review, GST rejected.
    _aadhaar = const KycDocumentEntity(
      type: DocumentType.aadhaar,
      status: KycStatus.awaitingReview,
      documentNumber: '1234 5678 9012',
      fileName: 'aadhaar.pdf',
    );
    _pan = const KycDocumentEntity(
      type: DocumentType.pan,
      status: KycStatus.verified,
      documentNumber: 'ABCDE1234F',
      fileName: 'pan.pdf',
    );
    _gst = const KycDocumentEntity(
      type: DocumentType.gst,
      status: KycStatus.error,
      documentNumber: '29ABCDE1234F1Z5',
      fileName: 'gst.pdf',
      rejectionReason: 'Document image is blurry. Please re-upload a clear copy.',
    );
    emit(_buildLoaded());
  }

  void _onMandatorySubmitted(MandatoryKycSubmitted event, Emitter<KycState> emit) {
    _aadhaar = _aadhaar.copyWith(
      status: KycStatus.awaitingReview,
      documentNumber: event.aadhaarNumber,
      fileName: event.aadhaarFileName,
    );
    _pan = _pan.copyWith(
      status: KycStatus.awaitingReview,
      documentNumber: event.panNumber,
      fileName: event.panFileName,
    );
    emit(const KycSubmissionSuccess('Documents submitted for review.'));
    emit(_buildLoaded());
  }

  void _onOptionalSubmitted(OptionalDocSubmitted event, Emitter<KycState> emit) {
    final doc = KycDocumentEntity(
      type: event.docType,
      status: KycStatus.awaitingReview,
      documentNumber: event.docNumber,
      fileName: event.fileName,
    );
    switch (event.docType) {
      case DocumentType.gst:
        _gst = doc;
      case DocumentType.cin:
        _cin = doc;
      case DocumentType.tan:
        _tan = doc;
      case DocumentType.aadhaar:
      case DocumentType.pan:
        break;
    }
    emit(KycSubmissionSuccess('${event.docType.label} submitted for review.'));
    emit(_buildLoaded());
  }

  KycLoaded _buildLoaded() => KycLoaded(aadhaar: _aadhaar, pan: _pan, gst: _gst, cin: _cin, tan: _tan);
}
