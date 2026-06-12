import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../domain/entities/kyc_document_entity.dart';
import 'kyc_status_badge.dart';

/// Status-gated card for a single KYC document.
/// - notAdded / error → number field + file picker (+ optional submit button)
/// - awaitingReview → disabled, "Under review by admin"
/// - verified → read-only (masked number for Aadhaar/PAN) + file name
///
/// For mandatory docs (Aadhaar/PAN) the page owns the combined "Get Verified"
/// button, so [onSubmit] is null and [onNumberChanged]/[onFilePicked] report
/// edits upward. Optional docs pass [onSubmit] to submit independently.
class KycDocumentCard extends StatefulWidget {
  const KycDocumentCard({
    super.key,
    required this.document,
    this.onNumberChanged,
    this.onFilePicked,
    this.onSubmit,
    this.submitLabel,
    this.showVerifyButton = true,
  });

  final KycDocumentEntity document;
  final ValueChanged<String>? onNumberChanged;
  final ValueChanged<String>? onFilePicked;

  /// When non-null, renders a per-document Submit button (optional docs).
  final void Function(String number, String fileName)? onSubmit;

  /// Overrides the default "Submit {label}" text on the per-document button.
  final String? submitLabel;

  /// When false, hides the per-document verify button after a file is
  /// picked — used when a page-level combined "Get Verified" button
  /// submits multiple cards at once.
  final bool showVerifyButton;

  @override
  State<KycDocumentCard> createState() => _KycDocumentCardState();
}

class _KycDocumentCardState extends State<KycDocumentCard> {
  final TextEditingController _numberController = TextEditingController();
  String? _fileName;
  int? _fileSizeBytes;

  @override
  void dispose() {
    _numberController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.single;
    if (file.size > 5 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File must be 5MB or smaller.')),
        );
      }
      return;
    }
    setState(() {
      _fileName = file.name;
      _fileSizeBytes = file.size;
    });
    widget.onFilePicked?.call(file.name);
  }

  void _removeFile() {
    setState(() {
      _fileName = null;
      _fileSizeBytes = null;
    });
  }

  String _formattedFileSize(int bytes) {
    final mb = bytes / (1024 * 1024);
    if (mb >= 1) return '${mb.toStringAsFixed(mb >= 10 ? 0 : 1)} MB';
    return '${(bytes / 1024).ceil()} KB';
  }

  String? _validate(String number) {
    switch (widget.document.type) {
      case DocumentType.aadhaar:
        return RegExp(r'^\d{12}$').hasMatch(number)
            ? null
            : 'Aadhaar must be 12 digits';
      case DocumentType.pan:
        return RegExp(r'^[A-Z]{5}\d{4}[A-Z]$').hasMatch(number)
            ? null
            : 'Invalid PAN format';
      case DocumentType.gst:
        return number.length == 15 ? null : 'GST must be 15 characters';
      case DocumentType.cin:
        return number.length == 21 ? null : 'CIN must be 21 characters';
      case DocumentType.tan:
        return number.length == 10 ? null : 'TAN must be 10 characters';
    }
  }

  String _maskedNumber(String number) {
    switch (widget.document.type) {
      case DocumentType.aadhaar:
        return AppFormatters.maskAadhaar(number);
      case DocumentType.pan:
        return AppFormatters.maskPan(number);
      default:
        return number;
    }
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.document;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.white, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    doc.type.label,
                    style: AppTextStyles.bodyBold.copyWith(fontSize: 16),
                  ),
                  if (doc.type.isMandatory)
                    Text(
                      ' *',
                      style: AppTextStyles.bodyBold.copyWith(
                        color: AppColors.errorRed,
                      ),
                    ),
                ],
              ),
              KycStatusBadge(status: doc.status),
            ],
          ),
          const SizedBox(height: 12),
          switch (doc.status) {
            KycStatus.verified => _verifiedView(doc),
            KycStatus.awaitingReview => _awaitingView(),
            KycStatus.notAdded || KycStatus.error => _editableView(doc),
          },
        ],
      ),
    );
  }

  Widget _verifiedView(KycDocumentEntity doc) {
    return Row(
      children: [
        SvgPicture.asset(
          'assets/icons/figma/verify.svg',
          width: 18,
          height: 18,
          colorFilter: const ColorFilter.mode(
            Color(0xFF2E7D32),
            BlendMode.srcIn,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                doc.documentNumber != null
                    ? _maskedNumber(doc.documentNumber!)
                    : '—',
                style: AppTextStyles.bodyBold,
              ),
              if (doc.fileName != null)
                Text(doc.fileName!, style: AppTextStyles.caption),
            ],
          ),
        ),
        IconButton(
          icon: SvgPicture.asset(
            'assets/icons/figma/preview.svg',
            width: 20,
            height: 20,
            colorFilter: const ColorFilter.mode(
              AppColors.navyBlue,
              BlendMode.srcIn,
            ),
          ),
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Downloading ${doc.fileName ?? doc.type.label}...'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _awaitingView() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightOrange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            'assets/icons/figma/clock.svg',
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(
              AppColors.lightOrange,
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text('Under review by admin', style: AppTextStyles.caption),
          ),
        ],
      ),
    );
  }

  Widget _editableView(KycDocumentEntity doc) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(doc.type.description, style: AppTextStyles.caption),
        const SizedBox(height: 12),
        const Divider(color: AppColors.grey, height: 1),
        const SizedBox(height: 12),
        if (doc.status == KycStatus.error && doc.rejectionReason != null) ...[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.errorRed.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              doc.rejectionReason!,
              style: AppTextStyles.caption.copyWith(color: AppColors.errorRed),
            ),
          ),
          const SizedBox(height: 10),
        ],
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.outlineGrey),
          ),
          child: TextField(
            controller: _numberController,
            textCapitalization: TextCapitalization.characters,
            onChanged: (v) => widget.onNumberChanged?.call(v),
            decoration: InputDecoration(
              hintText: '${doc.type.label} Number',
              hintStyle: AppTextStyles.inputPlaceholder,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: InputBorder.none,
              isDense: true,
            ),
            style: AppTextStyles.inputText,
          ),
        ),
        if (_fileName != null) ...[
          const SizedBox(height: 8),
          InkWell(
            onTap: _removeFile,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.coolOffWhite,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.outlineGrey),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/figma/pdf_icon.svg',
                    width: 28,
                    height: 34,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _fileName!,
                          style: AppTextStyles.bodyBold,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (_fileSizeBytes != null)
                          Text(
                            _formattedFileSize(_fileSizeBytes!),
                            style: AppTextStyles.caption,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.outlineGrey,
                  ),
                ],
              ),
            ),
          ),
        ] else if (widget.onSubmit == null) ...[
          const SizedBox(height: 8),
          InkWell(
            onTap: _pickFile,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.coolOffWhite,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.outlineGrey),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/figma/upload.svg',
                    width: 18,
                    height: 18,
                    colorFilter: const ColorFilter.mode(
                      AppColors.navyBlue,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Upload PDF/JPG/PNG (max 5MB)',
                      style: AppTextStyles.caption,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (widget.onSubmit != null) ...[
          if (_fileName == null) ...[
            const SizedBox(height: 12),
            FractionallySizedBox(
              widthFactor: 0.5,
              alignment: Alignment.centerLeft,
              child: AppPrimaryButton(
                label: 'Upload Document',
                height: 12,
                onPressed: _pickFile,
              ),
            ),
          ] else if (widget.showVerifyButton) ...[
            const SizedBox(height: 12),
            AppPrimaryButton(
              label: widget.submitLabel ?? 'Submit ${doc.type.label}',
              height: 12,
              onPressed: () {
                final number = _numberController.text.trim().toUpperCase();
                final error = _validate(number);
                if (error != null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(error)));
                  return;
                }
                widget.onSubmit!(number, _fileName!);
              },
            ),
          ],
        ],
      ],
    );
  }
}
