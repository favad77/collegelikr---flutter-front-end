import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class SetNewPasswordPage extends StatefulWidget {
  const SetNewPasswordPage({super.key});

  @override
  State<SetNewPasswordPage> createState() => _SetNewPasswordPageState();
}

class _SetNewPasswordPageState extends State<SetNewPasswordPage> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() => setState(() {}));
    _confirmPasswordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool get _isPasswordValid {
    final password = _passwordController.text;
    final hasMinLength = password.length >= 8 && password.length <= 15;
    final hasLetter = RegExp(r'[a-zA-Z]').hasMatch(password);
    final hasDigit = RegExp(r'\d').hasMatch(password);
    final hasSpecial = RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password);
    return hasMinLength && hasLetter && hasDigit && hasSpecial;
  }

  bool get _isFormValid =>
      _isPasswordValid && _confirmPasswordController.text == _passwordController.text;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthBloc(),
      child: Scaffold(
        backgroundColor: AppColors.coolOffWhite,
        appBar: AppBar(
          backgroundColor: AppColors.coolOffWhite,
          elevation: 0,
        ),
        body: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message), backgroundColor: AppColors.errorRed),
              );
            } else if (state is AuthPasswordResetSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Password reset successfully. Please login with your new password.'),
                  backgroundColor: AppColors.navyBlue,
                ),
              );
              context.go('/login');
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading;

            return Stack(
              children: [
                SafeArea(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 16),
                        Text('Set New Password', style: AppTextStyles.header),
                        const SizedBox(height: 8),
                        Text(
                          'Your new password must be different from previously used passwords.',
                          style: AppTextStyles.body.copyWith(color: AppColors.darkGrey),
                        ),
                        const SizedBox(height: 32),
                        AppTextField(
                          label: 'New Password',
                          controller: _passwordController,
                          hintText: 'Enter new password',
                          obscureText: !_isPasswordVisible,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isPasswordVisible ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
                              color: AppColors.darkGrey,
                              size: 20,
                            ),
                            onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '8-15 characters with letters, numbers and a special character.',
                          style: AppTextStyles.caption,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Confirm New Password',
                          controller: _confirmPasswordController,
                          hintText: 'Re-enter new password',
                          obscureText: !_isConfirmPasswordVisible,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isConfirmPasswordVisible ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
                              color: AppColors.darkGrey,
                              size: 20,
                            ),
                            onPressed: () =>
                                setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
                          ),
                        ),
                        const SizedBox(height: 24),
                        AppPrimaryButton(
                          label: 'Reset Password',
                          isLoading: isLoading,
                          onPressed: _isFormValid
                              ? () {
                                  FocusScope.of(context).unfocus();
                                  BlocProvider.of<AuthBloc>(context).add(
                                    NewPasswordSet(
                                      otp: '',
                                      newPassword: _passwordController.text,
                                      confirmPassword: _confirmPasswordController.text,
                                    ),
                                  );
                                }
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
                if (isLoading) const LoadingOverlay(),
              ],
            );
          },
        ),
      ),
    );
  }
}
