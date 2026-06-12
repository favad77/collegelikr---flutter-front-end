import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class OtpVerificationPage extends StatefulWidget {
  const OtpVerificationPage({super.key, required this.phone, required this.purpose});

  final String phone;
  final String purpose; // login | register | forgotPassword

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  late final AuthBloc _authBloc;
  final TextEditingController _pinController = TextEditingController();
  final FocusNode _pinFocus = FocusNode();
  int _secondsRemaining = 0;

  OtpPurpose get _purpose {
    switch (widget.purpose) {
      case 'register':
        return OtpPurpose.register;
      case 'forgotPassword':
        return OtpPurpose.forgotPassword;
      default:
        return OtpPurpose.login;
    }
  }

  String get _maskedDestination {
    final raw = widget.phone;
    if (raw.contains('@')) {
      return AppFormatters.maskEmail(raw);
    }
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 4) {
      return '+91 ${AppFormatters.maskPhone(digits)}';
    }
    return raw;
  }

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc();
    _authBloc.add(ResendOtpRequested(widget.phone));
    _pinController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _pinController.dispose();
    _pinFocus.dispose();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 48,
      height: 56,
      textStyle: AppTextStyles.header.copyWith(fontSize: 20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outlineGrey, width: 1.0),
      ),
    );
    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: AppColors.navyBlue, width: 1.5),
    );
    final errorPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: AppColors.errorRed, width: 1.5),
    );

    return BlocProvider.value(
      value: _authBloc,
      child: Scaffold(
        backgroundColor: AppColors.coolOffWhite,
        appBar: AppBar(
          backgroundColor: AppColors.coolOffWhite,
          elevation: 0,
          leading: BackButton(
            color: AppColors.black,
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/login');
              }
            },
          ),
        ),
        body: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthError) {
              _pinController.clear();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message), backgroundColor: AppColors.errorRed),
              );
            } else if (state is AuthResendCooldown) {
              setState(() => _secondsRemaining = state.secondsRemaining);
            } else if (state is AuthOtpSent) {
              setState(() => _secondsRemaining = 30);
            } else if (state is AuthOtpVerified) {
              // forgotPassword: OTP verified, proceed to set a new password.
              context.go('/forgot-password/set-password?phone=${widget.phone}');
            } else if (state is AuthAuthenticated) {
              context.go('/home/dashboard');
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading;

            return Stack(
              children: [
                SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 24),
                        Text('Enter OTP', style: AppTextStyles.header),
                        const SizedBox(height: 8),
                        Text(
                          'Sent to $_maskedDestination',
                          style: AppTextStyles.body.copyWith(color: AppColors.darkGrey),
                        ),
                        const SizedBox(height: 32),
                        Center(
                          child: Pinput(
                            length: 6,
                            controller: _pinController,
                            focusNode: _pinFocus,
                            autofocus: true,
                            defaultPinTheme: defaultPinTheme,
                            focusedPinTheme: focusedPinTheme,
                            errorPinTheme: errorPinTheme,
                            forceErrorState: state is AuthError,
                            keyboardType: TextInputType.number,
                            onCompleted: (pin) {
                              FocusScope.of(context).unfocus();
                              _authBloc.add(
                                OtpSubmitted(phone: widget.phone, otp: pin, purpose: _purpose),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        Center(
                          child: TextButton(
                            onPressed: (_secondsRemaining > 0 || isLoading)
                                ? null
                                : () => _authBloc.add(ResendOtpRequested(widget.phone)),
                            child: Text(
                              _secondsRemaining > 0 ? 'Resend OTP (${_secondsRemaining}s)' : 'Resend OTP',
                              style: AppTextStyles.linkText.copyWith(
                                color: _secondsRemaining > 0 ? AppColors.darkGrey : AppColors.linkColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        AppPrimaryButton(
                          label: 'Verify OTP',
                          isLoading: isLoading,
                          onPressed: _pinController.text.length == 6
                              ? () {
                                  FocusScope.of(context).unfocus();
                                  _authBloc.add(
                                    OtpSubmitted(
                                      phone: widget.phone,
                                      otp: _pinController.text,
                                      purpose: _purpose,
                                    ),
                                  );
                                }
                              : null,
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
