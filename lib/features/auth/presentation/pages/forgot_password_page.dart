import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

enum _ForgotPasswordMethod { email, mobile }

enum _ForgotPasswordStep { enterIdentifier, enterOtp, enterNewPassword }

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  final FocusNode _pinFocus = FocusNode();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  _ForgotPasswordMethod _method = _ForgotPasswordMethod.email;
  _ForgotPasswordStep _step = _ForgotPasswordStep.enterIdentifier;

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  int _secondsRemaining = 0;

  @override
  void initState() {
    super.initState();
    _identifierController.addListener(() => setState(() {}));
    _pinController.addListener(() => setState(() {}));
    _passwordController.addListener(() => setState(() {}));
    _confirmPasswordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _pinController.dispose();
    _pinFocus.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool get _isValid {
    final value = _identifierController.text.trim();
    if (_method == _ForgotPasswordMethod.email) {
      return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value);
    }
    return value.replaceAll(RegExp(r'\D'), '').length == 10;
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
      _isPasswordValid &&
      _confirmPasswordController.text == _passwordController.text;

  void _onMethodChanged(_ForgotPasswordMethod method) {
    if (_method == method) return;
    setState(() {
      _method = method;
      _identifierController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthBloc(),
      child: Scaffold(
        backgroundColor: AppColors.coolOffWhite,
        body: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthError) {
              _pinController.clear();
              _passwordController.clear();
              _confirmPasswordController.clear();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.errorRed,
                ),
              );
            } else if (state is ForgotPasswordOtpSent) {
              setState(() {
                _step = _ForgotPasswordStep.enterOtp;
                _secondsRemaining = 30;
              });
            } else if (state is AuthResendCooldown) {
              setState(() {
                _secondsRemaining = state.secondsRemaining;
              });
            } else if (state is AuthOtpVerified) {
              setState(() {
                _step = _ForgotPasswordStep.enterNewPassword;
              });
            } else if (state is AuthPasswordResetSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Password reset successfully. Please login with your new password.',
                  ),
                  backgroundColor: AppColors.navyBlue,
                ),
              );
              context.go('/login');
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading;

            final defaultPinTheme = PinTheme(
              width: 44,
              height: 52,
              textStyle: GoogleFonts.publicSans(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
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

            return Stack(
              children: [
                SafeArea(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 16.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Back Action Row
                        Row(
                          children: [
                            InkWell(
                              onTap: () => context.pop(),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8.0,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.chevron_left,
                                      size: 16,
                                      color: AppColors.darkGrey,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      'Back',
                                      style: GoogleFonts.publicSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.darkGrey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 120),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              'assets/icons/figma/unlock.svg',
                              width: 50,
                              height: 50,
                              colorFilter: const ColorFilter.mode(
                                AppColors.darkOrange,
                                BlendMode.srcIn,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Forgot Password',
                              style: GoogleFonts.publicSans(
                                fontSize: 24,
                                fontWeight: FontWeight.w500,
                                color: AppColors.black,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Receive login codes at your registered credentials',
                              style: GoogleFonts.publicSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: AppColors.darkGrey,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 32),
                            if (_step ==
                                _ForgotPasswordStep.enterIdentifier) ...[
                              _buildMethodSelector(),
                              const SizedBox(height: 24),
                            ],
                            if (_method == _ForgotPasswordMethod.email)
                              AppTextField(
                                label: 'Email ID',
                                controller: _identifierController,
                                hintText: 'Enter Your Email ID',
                                keyboardType: TextInputType.emailAddress,
                                enabled:
                                    _step ==
                                    _ForgotPasswordStep.enterIdentifier,
                                trailing:
                                    _step != _ForgotPasswordStep.enterIdentifier
                                    ? GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _step = _ForgotPasswordStep
                                                .enterIdentifier;
                                            _pinController.clear();
                                            _passwordController.clear();
                                            _confirmPasswordController.clear();
                                          });
                                        },
                                        child: Text(
                                          'Change',
                                          style: GoogleFonts.publicSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.linkColor,
                                          ),
                                        ),
                                      )
                                    : null,
                              )
                            else
                              AppTextField(
                                label:
                                    _step ==
                                        _ForgotPasswordStep.enterNewPassword
                                    ? 'Phone Number'
                                    : 'Mobile Number',
                                controller: _identifierController,
                                hintText: '+91 XXXXX XXXXX',
                                keyboardType: TextInputType.phone,
                                prefixText: '+91',
                                enabled:
                                    _step ==
                                    _ForgotPasswordStep.enterIdentifier,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(10),
                                ],
                                trailing:
                                    _step != _ForgotPasswordStep.enterIdentifier
                                    ? GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _step = _ForgotPasswordStep
                                                .enterIdentifier;
                                            _pinController.clear();
                                            _passwordController.clear();
                                            _confirmPasswordController.clear();
                                          });
                                        },
                                        child: Text(
                                          'Change',
                                          style: GoogleFonts.publicSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.linkColor,
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                            if (_step == _ForgotPasswordStep.enterOtp) ...[
                              const SizedBox(height: 16),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "We've sent a 6-digit verification code to ${_identifierController.text.trim()}.",
                                  style: GoogleFonts.publicSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.darkGrey,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'OTP',
                                  style: GoogleFonts.publicSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.darkGrey,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Align(
                                alignment: Alignment.centerLeft,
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
                                    BlocProvider.of<AuthBloc>(context).add(
                                      OtpSubmitted(
                                        phone: _identifierController.text
                                            .trim(),
                                        otp: pin,
                                        purpose: OtpPurpose.forgotPassword,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    "Didn't get the code? ",
                                    style: GoogleFonts.publicSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.darkGrey,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: (_secondsRemaining > 0 || isLoading)
                                        ? null
                                        : () {
                                            _pinController.clear();
                                            BlocProvider.of<AuthBloc>(
                                              context,
                                            ).add(
                                              ForgotPasswordOtpRequested(
                                                _identifierController.text
                                                    .trim(),
                                              ),
                                            );
                                          },
                                    child: Text(
                                      'Resend',
                                      style: GoogleFonts.publicSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: _secondsRemaining > 0
                                            ? AppColors.darkGrey
                                            : AppColors.linkColor,
                                      ),
                                    ),
                                  ),
                                  if (_secondsRemaining > 0)
                                    Text(
                                      ' in ${_secondsRemaining}s',
                                      style: GoogleFonts.publicSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.darkGrey,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                            if (_step ==
                                _ForgotPasswordStep.enterNewPassword) ...[
                              const SizedBox(height: 20),
                              AppTextField(
                                label: 'Create Password',
                                controller: _passwordController,
                                hintText: 'Enter Your Password',
                                obscureText: !_isPasswordVisible,
                                suffixIcon: IconButton(
                                  icon: Image.asset(
                                    _isPasswordVisible
                                        ? 'assets/images/eye_slash.png'
                                        : 'assets/images/eye.png',
                                    width: 18,
                                    height: 18,
                                    color: AppColors.darkGrey,
                                  ),
                                  onPressed: () => setState(
                                    () => _isPasswordVisible =
                                        !_isPasswordVisible,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '8-15 characters with letters, numbers and a special character.',
                                  style: GoogleFonts.publicSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.darkGrey,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              AppTextField(
                                label: 'Confirm Password',
                                controller: _confirmPasswordController,
                                hintText: 'Enter Your Password',
                                obscureText: !_isConfirmPasswordVisible,
                                suffixIcon: IconButton(
                                  icon: Image.asset(
                                    _isConfirmPasswordVisible
                                        ? 'assets/images/eye_slash.png'
                                        : 'assets/images/eye.png',
                                    width: 18,
                                    height: 18,
                                    color: AppColors.darkGrey,
                                  ),
                                  onPressed: () => setState(
                                    () => _isConfirmPasswordVisible =
                                        !_isConfirmPasswordVisible,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            AppPrimaryButton(
                              label:
                                  _step == _ForgotPasswordStep.enterNewPassword
                                  ? 'Continue'
                                  : (_step == _ForgotPasswordStep.enterOtp
                                        ? 'Submit'
                                        : 'Send OTP'),
                              isLoading: isLoading,
                              onPressed:
                                  _step == _ForgotPasswordStep.enterNewPassword
                                  ? (_isFormValid
                                        ? () {
                                            FocusScope.of(context).unfocus();
                                            BlocProvider.of<AuthBloc>(
                                              context,
                                            ).add(
                                              NewPasswordSet(
                                                otp: _pinController.text,
                                                newPassword:
                                                    _passwordController.text,
                                                confirmPassword:
                                                    _confirmPasswordController
                                                        .text,
                                              ),
                                            );
                                          }
                                        : null)
                                  : (_step == _ForgotPasswordStep.enterOtp
                                        ? (_pinController.text.length == 6
                                              ? () {
                                                  FocusScope.of(
                                                    context,
                                                  ).unfocus();
                                                  BlocProvider.of<AuthBloc>(
                                                    context,
                                                  ).add(
                                                    OtpSubmitted(
                                                      phone:
                                                          _identifierController
                                                              .text
                                                              .trim(),
                                                      otp: _pinController.text,
                                                      purpose: OtpPurpose
                                                          .forgotPassword,
                                                    ),
                                                  );
                                                }
                                              : null)
                                        : (_isValid
                                              ? () {
                                                  FocusScope.of(
                                                    context,
                                                  ).unfocus();
                                                  BlocProvider.of<AuthBloc>(
                                                    context,
                                                  ).add(
                                                    ForgotPasswordOtpRequested(
                                                      _identifierController.text
                                                          .trim(),
                                                    ),
                                                  );
                                                }
                                              : null)),
                            ),
                          ],
                        ),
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

  Widget _buildMethodSelector() {
    return RadioGroup<_ForgotPasswordMethod>(
      groupValue: _method,
      onChanged: (value) => _onMethodChanged(value!),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildMethodOption(
            label: 'Email ID',
            method: _ForgotPasswordMethod.email,
          ),
          const SizedBox(width: 24),
          _buildMethodOption(
            label: 'Mobile Number',
            method: _ForgotPasswordMethod.mobile,
          ),
        ],
      ),
    );
  }

  Widget _buildMethodOption({
    required String label,
    required _ForgotPasswordMethod method,
  }) {
    final isSelected = _method == method;
    return InkWell(
      onTap: () => _onMethodChanged(method),
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 4.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Radio<_ForgotPasswordMethod>(
              value: method,
              activeColor: AppColors.darkOrange,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
            Text(
              label,
              style: GoogleFonts.publicSans(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isSelected ? AppColors.darkOrange : AppColors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
