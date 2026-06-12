import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';

const List<String> kConcernTypes = [
  'Documentation and Account Verification',
  'Application Form',
  'Commission',
  'Payment Link',
  'Admission Related',
  'Other Issues',
];

/// Shows the "Raise Concern" form as a modal bottom sheet. The
/// [DashboardBloc] is passed through via [BlocProvider.value] since
/// `showModalBottomSheet` builds outside the page's widget subtree.
Future<void> showRaiseConcernBottomSheet(BuildContext context) {
  final bloc = context.read<DashboardBloc>();
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider.value(
      value: bloc,
      child: const _RaiseConcernSheetContent(),
    ),
  );
}

class _RaiseConcernSheetContent extends StatefulWidget {
  const _RaiseConcernSheetContent();

  @override
  State<_RaiseConcernSheetContent> createState() => _RaiseConcernSheetContentState();
}

class _RaiseConcernSheetContentState extends State<_RaiseConcernSheetContent> {
  final TextEditingController _commentController = TextEditingController();
  String? _concernType;
  PlatformFile? _attachedFile;
  String? _fileError;

  static const _maxFileSizeBytes = 5 * 1024 * 1024;

  @override
  void initState() {
    super.initState();
    _commentController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result == null || result.files.isEmpty) return;

    final file = result.files.single;
    if (file.size > _maxFileSizeBytes) {
      setState(() {
        _fileError = 'File must be 5MB or smaller.';
        _attachedFile = null;
      });
      return;
    }

    setState(() {
      _attachedFile = file;
      _fileError = null;
    });
  }

  bool get _isFormValid {
    final len = _commentController.text.trim().length;
    return _concernType != null && len >= 50 && len <= 500;
  }

  @override
  Widget build(BuildContext context) {
    final commentLength = _commentController.text.trim().length;

    return BlocListener<DashboardBloc, DashboardState>(
      listener: (context, state) {
        if (state is ConcernRaised) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Concern raised. Ticket #${state.ticketNumber}')),
          );
        } else if (state is DashboardError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppColors.errorRed),
          );
        }
      },
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.coolOffWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Raise a Concern', style: AppTextStyles.header.copyWith(fontSize: 18)),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.darkGrey),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('CONCERN TYPE', style: AppTextStyles.label),
              const SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.outlineGrey),
                ),
                child: DropdownButtonFormField<String>(
                  initialValue: _concernType,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down),
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    border: InputBorder.none,
                  ),
                  hint: Text('Select concern type', style: AppTextStyles.inputPlaceholder),
                  items: kConcernTypes
                      .map((type) => DropdownMenuItem(value: type, child: Text(type, style: AppTextStyles.inputText)))
                      .toList(),
                  onChanged: (value) => setState(() => _concernType = value),
                ),
              ),
              const SizedBox(height: 16),
              Text('COMMENT', style: AppTextStyles.label),
              const SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.outlineGrey),
                ),
                child: TextFormField(
                  controller: _commentController,
                  maxLines: 5,
                  maxLength: 500,
                  decoration: InputDecoration(
                    hintText: 'Describe your concern (minimum 50 characters)',
                    hintStyle: AppTextStyles.inputPlaceholder,
                    contentPadding: const EdgeInsets.all(16),
                    border: InputBorder.none,
                    counterText: '',
                  ),
                  style: AppTextStyles.inputText,
                ),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '$commentLength/500 (min 50)',
                  style: AppTextStyles.caption.copyWith(
                    color: commentLength < 50 || commentLength > 500 ? AppColors.errorRed : AppColors.darkGrey,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text('ATTACHMENT (OPTIONAL)', style: AppTextStyles.label),
              const SizedBox(height: 6),
              InkWell(
                onTap: _pickFile,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.outlineGrey, style: BorderStyle.solid),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.attach_file, color: AppColors.darkGrey, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _attachedFile?.name ?? 'Upload PDF, JPG or PNG (max 5MB)',
                          style: AppTextStyles.body,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_fileError != null) ...[
                const SizedBox(height: 4),
                Text(_fileError!, style: AppTextStyles.caption.copyWith(color: AppColors.errorRed)),
              ],
              const SizedBox(height: 24),
              BlocBuilder<DashboardBloc, DashboardState>(
                builder: (context, state) {
                  final isLoading = state is DashboardLoading;
                  return AppPrimaryButton(
                    label: 'Submit',
                    isLoading: isLoading,
                    onPressed: _isFormValid && !isLoading
                        ? () => context.read<DashboardBloc>().add(
                              RaiseConcernSubmitted(
                                concernType: _concernType!,
                                comment: _commentController.text.trim(),
                                filePath: _attachedFile?.path,
                              ),
                            )
                        : null,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
