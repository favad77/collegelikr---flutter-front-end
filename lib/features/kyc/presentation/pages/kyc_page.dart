import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../domain/entities/kyc_document_entity.dart';
import '../bloc/kyc_bloc.dart';
import '../bloc/kyc_event.dart';
import '../bloc/kyc_state.dart';
import '../widgets/kyc_document_card.dart';

class KycPage extends StatelessWidget {
  const KycPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => KycBloc()..add(const KycStatusRequested()),
      child: const _KycView(),
    );
  }
}

class _KycView extends StatefulWidget {
  const _KycView();

  @override
  State<_KycView> createState() => _KycViewState();
}

class _KycViewState extends State<_KycView> {
  String _aadhaarNumber = '';
  String? _aadhaarFile;
  String _panNumber = '';
  String? _panFile;

  String _gstNumber = '';
  String? _gstFile;
  String _cinNumber = '';
  String? _cinFile;
  String _tanNumber = '';
  String? _tanFile;

  bool get _mandatoryReady =>
      _aadhaarNumber.isNotEmpty && _aadhaarFile != null && _panNumber.isNotEmpty && _panFile != null;

  bool get _optionalReady =>
      (_gstNumber.isNotEmpty && _gstFile != null) ||
      (_cinNumber.isNotEmpty && _cinFile != null) ||
      (_tanNumber.isNotEmpty && _tanFile != null);

  void _submitOptionalDocs() {
    final bloc = context.read<KycBloc>();
    if (_gstNumber.isNotEmpty && _gstFile != null) {
      bloc.add(OptionalDocSubmitted(
        docType: DocumentType.gst,
        docNumber: _gstNumber.trim().toUpperCase(),
        fileName: _gstFile!,
      ));
    }
    if (_cinNumber.isNotEmpty && _cinFile != null) {
      bloc.add(OptionalDocSubmitted(
        docType: DocumentType.cin,
        docNumber: _cinNumber.trim().toUpperCase(),
        fileName: _cinFile!,
      ));
    }
    if (_tanNumber.isNotEmpty && _tanFile != null) {
      bloc.add(OptionalDocSubmitted(
        docType: DocumentType.tan,
        docNumber: _tanNumber.trim().toUpperCase(),
        fileName: _tanFile!,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.coolOffWhite,
      appBar: AppBar(
        title: Text('KYC Documents', style: AppTextStyles.header.copyWith(fontSize: 18)),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.black,
        elevation: 0.5,
      ),
      body: BlocConsumer<KycBloc, KycState>(
        listener: (context, state) {
          if (state is KycSubmissionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is KycError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppColors.errorRed),
            );
          }
        },
        builder: (context, state) {
          if (state is! KycLoaded) {
            return const Center(child: CircularProgressIndicator(color: AppColors.navyBlue));
          }
          final mandatoryEditable = state.aadhaar.status == KycStatus.notAdded ||
              state.aadhaar.status == KycStatus.error ||
              state.pan.status == KycStatus.notAdded ||
              state.pan.status == KycStatus.error;
          final optionalEditable = [state.gst, state.cin, state.tan].any(
            (doc) =>
                doc == null ||
                doc.status == KycStatus.notAdded ||
                doc.status == KycStatus.error,
          );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Mandatory Documents', style: AppTextStyles.subheader),
              const SizedBox(height: 8),
              KycDocumentCard(
                document: state.aadhaar,
                onNumberChanged: (v) => setState(() => _aadhaarNumber = v),
                onFilePicked: (v) => setState(() => _aadhaarFile = v),
              ),
              KycDocumentCard(
                document: state.pan,
                onNumberChanged: (v) => setState(() => _panNumber = v),
                onFilePicked: (v) => setState(() => _panFile = v),
              ),
              if (mandatoryEditable) ...[
                const SizedBox(height: 4),
                AppPrimaryButton(
                  label: 'Get Verified',
                  onPressed: _mandatoryReady
                      ? () => context.read<KycBloc>().add(MandatoryKycSubmitted(
                            aadhaarNumber: _aadhaarNumber.trim(),
                            aadhaarFileName: _aadhaarFile!,
                            panNumber: _panNumber.trim().toUpperCase(),
                            panFileName: _panFile!,
                          ))
                      : null,
                ),
              ],
              const SizedBox(height: 24),
              Text('Optional Documents', style: AppTextStyles.subheader),
              const SizedBox(height: 8),
              _optionalCard(context, state.gst, DocumentType.gst),
              _optionalCard(context, state.cin, DocumentType.cin),
              _optionalCard(context, state.tan, DocumentType.tan),
              if (optionalEditable) ...[
                const SizedBox(height: 4),
                AppPrimaryButton(
                  label: 'Get Verified',
                  onPressed: _optionalReady ? _submitOptionalDocs : null,
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _optionalCard(BuildContext context, KycDocumentEntity? doc, DocumentType type) {
    final document = doc ?? KycDocumentEntity(type: type, status: KycStatus.notAdded);
    return KycDocumentCard(
      document: document,
      showVerifyButton: false,
      onNumberChanged: (v) => setState(() {
        switch (type) {
          case DocumentType.gst:
            _gstNumber = v;
          case DocumentType.cin:
            _cinNumber = v;
          case DocumentType.tan:
            _tanNumber = v;
          default:
            break;
        }
      }),
      onFilePicked: (v) => setState(() {
        switch (type) {
          case DocumentType.gst:
            _gstFile = v;
          case DocumentType.cin:
            _cinFile = v;
          case DocumentType.tan:
            _tanFile = v;
          default:
            break;
        }
      }),
      onSubmit: (number, fileName) => context.read<KycBloc>().add(
            OptionalDocSubmitted(docType: type, docNumber: number, fileName: fileName),
          ),
    );
  }
}
