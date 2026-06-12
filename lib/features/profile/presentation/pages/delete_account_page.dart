import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class DeleteAccountPage extends StatelessWidget {
  const DeleteAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileBloc()..add(const ProfileRequested()),
      child: const _DeleteAccountView(),
    );
  }
}

class _DeleteAccountView extends StatefulWidget {
  const _DeleteAccountView();

  @override
  State<_DeleteAccountView> createState() => _DeleteAccountViewState();
}

class _DeleteAccountViewState extends State<_DeleteAccountView> {
  static const List<String> _reasons = [
    'I no longer use the app',
    'I found a better alternative',
    'I have privacy concerns',
    'The commissions are not worth it',
    'Other',
  ];

  String? _selectedReason;
  final _otherController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _declarationAccepted = false;

  @override
  void initState() {
    super.initState();
    _otherController.addListener(() => setState(() {}));
    _confirmController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _otherController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool get _otherValid {
    if (_selectedReason != 'Other') return true;
    final len = _otherController.text.trim().length;
    return len >= 10 && len <= 250;
  }

  bool get _canSubmit =>
      _selectedReason != null &&
      _otherValid &&
      _declarationAccepted &&
      _confirmController.text.trim().toUpperCase() == 'DELETE';

  void _confirmDelete(BuildContext context) {
    final bloc = context.read<ProfileBloc>();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete account permanently?'),
        content: const Text('This action cannot be undone. All your data will be permanently removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Cancel')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.errorRed),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              bloc.add(DeleteAccountSubmitted(
                questionAnswers: [_selectedReason!],
                otherText: _selectedReason == 'Other' ? _otherController.text.trim() : null,
                confirmationText: _confirmController.text.trim(),
              ));
            },
            child: const Text('Yes, Delete Permanently'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.coolOffWhite,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.black,
        elevation: 0.5,
        title: Text('Delete Account', style: AppTextStyles.header.copyWith(fontSize: 18)),
      ),
      body: BlocListener<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is AccountDeleted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Your account has been deleted.')),
            );
            context.go('/login');
          } else if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppColors.errorRed),
            );
          }
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.errorRed.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/figma/error.svg',
                    width: 22,
                    height: 22,
                    colorFilter: const ColorFilter.mode(AppColors.errorRed, BlendMode.srcIn),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Deleting your account is permanent and cannot be undone.',
                      style: AppTextStyles.caption.copyWith(color: AppColors.errorRed),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Why are you leaving?', style: AppTextStyles.bodyBold.copyWith(fontSize: 16)),
            const SizedBox(height: 8),
            RadioGroup<String>(
              groupValue: _selectedReason,
              onChanged: (v) => setState(() => _selectedReason = v),
              child: Column(
                children: [
                  for (final reason in _reasons)
                    RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      activeColor: AppColors.navyBlue,
                      value: reason,
                      title: Text(reason, style: AppTextStyles.body),
                    ),
                ],
              ),
            ),
            if (_selectedReason == 'Other') ...[
              const SizedBox(height: 8),
              AppTextField(
                label: 'Tell us more (10–250 chars)',
                controller: _otherController,
                maxLines: 3,
                maxLength: 250,
              ),
            ],
            const SizedBox(height: 16),
            AppTextField(label: 'Type DELETE to confirm', controller: _confirmController),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: _declarationAccepted,
                  activeColor: AppColors.navyBlue,
                  onChanged: (v) => setState(() => _declarationAccepted = v ?? false),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      'I understand that this action is permanent and all my data will be deleted.',
                      style: AppTextStyles.caption,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppPrimaryButton(
              label: 'Delete My Account',
              backgroundColor: AppColors.errorRed,
              onPressed: _canSubmit ? () => _confirmDelete(context) : null,
            ),
          ],
        ),
      ),
    );
  }
}
