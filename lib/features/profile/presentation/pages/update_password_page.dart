import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class UpdatePasswordPage extends StatelessWidget {
  const UpdatePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileBloc()..add(const ProfileRequested()),
      child: const _UpdatePasswordView(),
    );
  }
}

class _UpdatePasswordView extends StatefulWidget {
  const _UpdatePasswordView();

  @override
  State<_UpdatePasswordView> createState() => _UpdatePasswordViewState();
}

class _UpdatePasswordViewState extends State<_UpdatePasswordView> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.coolOffWhite,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.black,
        elevation: 0.5,
        title: Text('Password', style: AppTextStyles.header.copyWith(fontSize: 18)),
      ),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is PasswordUpdateSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Password updated. Please sign in again.')),
            );
            context.go('/login');
          } else if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppColors.errorRed),
            );
          }
        },
        builder: (context, state) {
          if (state is! ProfileLoaded) {
            return const Center(child: CircularProgressIndicator(color: AppColors.navyBlue));
          }
          final hasPassword = state.hasPassword;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                hasPassword ? 'Update Password' : 'Set Password',
                style: AppTextStyles.header.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 8),
              Text(
                hasPassword
                    ? 'Your new password must be different from your current one.'
                    : 'Create a password to enable email/password sign-in.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 24),
              if (hasPassword) ...[
                AppTextField(label: 'Current Password', controller: _currentController, obscureText: true),
                const SizedBox(height: 16),
              ],
              AppTextField(label: 'New Password', controller: _newController, obscureText: true),
              const SizedBox(height: 16),
              AppTextField(label: 'Confirm Password', controller: _confirmController, obscureText: true),
              const SizedBox(height: 24),
              AppPrimaryButton(
                label: hasPassword ? 'Update Password' : 'Set Password',
                onPressed: () => context.read<ProfileBloc>().add(PasswordUpdateSubmitted(
                      currentPassword: hasPassword ? _currentController.text : null,
                      newPassword: _newController.text,
                      confirmPassword: _confirmController.text,
                    )),
              ),
            ],
          );
        },
      ),
    );
  }
}
