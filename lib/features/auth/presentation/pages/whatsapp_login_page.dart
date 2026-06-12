import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class WhatsAppLoginPage extends StatefulWidget {
  const WhatsAppLoginPage({super.key});

  @override
  State<WhatsAppLoginPage> createState() => _WhatsAppLoginPageState();
}

class _WhatsAppLoginPageState extends State<WhatsAppLoginPage> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  final FocusNode _pinFocus = FocusNode();

  bool _otpSent = false;
  bool _isNewUser = false;
  int _secondsRemaining = 0;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() => setState(() {}));
    _pinController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _pinController.dispose();
    _pinFocus.dispose();
    super.dispose();
  }

  bool get _isPhoneValid =>
      _phoneController.text.replaceAll(RegExp(r'\D'), '').length == 10;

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
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.errorRed,
                ),
              );
            } else if (state is AuthOtpSent) {
              setState(() {
                _otpSent = true;
                _isNewUser = state.isNewUser;
                _secondsRemaining = 30;
              });
            } else if (state is AuthResendCooldown) {
              setState(() {
                _secondsRemaining = state.secondsRemaining;
              });
            } else if (state is AuthAuthenticated) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Welcome, ${state.member.fullName}!'),
                  backgroundColor: AppColors.navyBlue,
                ),
              );
              context.go('/home/dashboard');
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
                        // Spacing to match Figma y: 239 vertical offset
                        const SizedBox(height: 120),

                        // Main Content Column
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // WhatsApp Icon
                            Image.asset(
                              'assets/images/whatsapp_icon.png',
                              width: 50,
                              height: 50,
                              color: const Color(0xFF25D366),
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 20),

                            // Connect with WhatsApp Title
                            RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                style: GoogleFonts.publicSans(
                                  fontSize: 24,
                                  color: AppColors.black,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Connect with ',
                                    style: GoogleFonts.publicSans(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w300,
                                      color: AppColors.black,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'WhatsApp',
                                    style: GoogleFonts.publicSans(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.navyBlue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Subtitle
                            Text(
                              'Receive login codes and application updates directly on WhatsApp for faster access.',
                              style: GoogleFonts.publicSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: AppColors.darkGrey,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 64),

                            // PHONE NUMBER Field
                            AppTextField(
                              label: 'Phone Number',
                              controller: _phoneController,
                              hintText: '+91 XXXXX XXXXX',
                              keyboardType: TextInputType.phone,
                              enabled: !_otpSent,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                              trailing: _otpSent
                                  ? GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _otpSent = false;
                                          _pinController.clear();
                                        });
                                      },
                                      child: Text(
                                        'Edit Number',
                                        style: GoogleFonts.publicSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.linkColor,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                            if (_otpSent) ...[
                              const SizedBox(height: 16),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "We've sent a 6-digit verification code to WhatsApp.",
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
                                        phone: _phoneController.text.replaceAll(
                                          RegExp(r'\D'),
                                          '',
                                        ),
                                        otp: pin,
                                        purpose: _isNewUser
                                            ? OtpPurpose.register
                                            : OtpPurpose.login,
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
                                              ResendOtpRequested(
                                                _phoneController.text
                                                    .replaceAll(
                                                      RegExp(r'\D'),
                                                      '',
                                                    ),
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
                            const SizedBox(height: 20),

                            // Send OTP / Submit Button
                            AppPrimaryButton(
                              label: _otpSent ? 'Submit' : 'Send OTP',
                              backgroundColor: _otpSent
                                  ? const Color(0xFF7ADFBB)
                                  : const Color(0xFF25D366),
                              isLoading: isLoading,
                              onPressed: _otpSent
                                  ? (_pinController.text.length == 6
                                        ? () {
                                            FocusScope.of(context).unfocus();
                                            BlocProvider.of<AuthBloc>(
                                              context,
                                            ).add(
                                              OtpSubmitted(
                                                phone: _phoneController.text
                                                    .replaceAll(
                                                      RegExp(r'\D'),
                                                      '',
                                                    ),
                                                otp: _pinController.text,
                                                purpose: _isNewUser
                                                    ? OtpPurpose.register
                                                    : OtpPurpose.login,
                                              ),
                                            );
                                          }
                                        : null)
                                  : (_isPhoneValid
                                        ? () {
                                            FocusScope.of(context).unfocus();
                                            BlocProvider.of<AuthBloc>(
                                              context,
                                            ).add(
                                              PhoneSubmitted(
                                                _phoneController.text
                                                    .replaceAll(
                                                      RegExp(r'\D'),
                                                      '',
                                                    ),
                                              ),
                                            );
                                          }
                                        : null),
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
}
