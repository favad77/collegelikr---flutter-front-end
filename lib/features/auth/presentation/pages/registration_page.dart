import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _phoneOtpController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _emailOtpController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  bool _isPhoneOtpSent = false;
  bool _isPhoneVerified = false;
  int _phoneOtpSeconds = 0;
  Timer? _phoneOtpTimer;

  bool _isEmailOtpSent = false;
  bool _isEmailVerified = false;
  int _emailOtpSeconds = 0;
  Timer? _emailOtpTimer;

  @override
  void initState() {
    super.initState();
    for (final controller in [
      _nameController,
      _phoneController,
      _phoneOtpController,
      _emailController,
      _emailOtpController,
      _passwordController,
      _confirmPasswordController,
    ]) {
      controller.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _phoneOtpController.dispose();
    _emailController.dispose();
    _emailOtpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneOtpTimer?.cancel();
    _emailOtpTimer?.cancel();
    super.dispose();
  }

  bool get _isPhoneValid =>
      _phoneController.text.replaceAll(RegExp(r'\D'), '').length == 10;

  bool get _isEmailValid => RegExp(
    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
  ).hasMatch(_emailController.text.trim());

  bool get _isPasswordValid {
    final password = _passwordController.text;
    final hasMinLength = password.length >= 8 && password.length <= 15;
    final hasLetter = RegExp(r'[a-zA-Z]').hasMatch(password);
    final hasDigit = RegExp(r'\d').hasMatch(password);
    final hasSpecial = RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password);
    return hasMinLength && hasLetter && hasDigit && hasSpecial;
  }

  bool get _isFormValid {
    final name = _nameController.text.trim();
    return name.length >= 3 &&
        name.length <= 150 &&
        _isPhoneVerified &&
        _isEmailVerified &&
        _isPasswordValid &&
        _confirmPasswordController.text == _passwordController.text;
  }

  void _startPhoneOtpTimer() {
    _phoneOtpTimer?.cancel();
    setState(() {
      _isPhoneOtpSent = true;
      _phoneOtpSeconds = 30;
    });
    _phoneOtpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_phoneOtpSeconds <= 1) {
        timer.cancel();
        setState(() => _phoneOtpSeconds = 0);
      } else {
        setState(() => _phoneOtpSeconds--);
      }
    });
  }

  void _startEmailOtpTimer() {
    _emailOtpTimer?.cancel();
    setState(() {
      _isEmailOtpSent = true;
      _emailOtpSeconds = 30;
    });
    _emailOtpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_emailOtpSeconds <= 1) {
        timer.cancel();
        setState(() => _emailOtpSeconds = 0);
      } else {
        setState(() => _emailOtpSeconds--);
      }
    });
  }

  void _verifyPhoneOtp() {
    if (_phoneOtpController.text.length != 4) return;
    _phoneOtpTimer?.cancel();
    setState(() {
      _isPhoneVerified = true;
      _isPhoneOtpSent = false;
    });
    FocusScope.of(context).unfocus();
  }

  void _verifyEmailOtp() {
    if (_emailOtpController.text.length != 4) return;
    _emailOtpTimer?.cancel();
    setState(() {
      _isEmailVerified = true;
      _isEmailOtpSent = false;
    });
    FocusScope.of(context).unfocus();
  }

  Future<void> _launchUrl(String urlString) async {
    final uri = Uri.parse(urlString);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not launch $urlString')));
      }
    }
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
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.errorRed,
                ),
              );
            } else if (state is AuthAuthenticated) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Welcome to CollegeLinkr, ${state.member.fullName}!',
                  ),
                  backgroundColor: AppColors.navyBlue,
                ),
              );
              context.go('/home/dashboard');
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading;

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
                        // Custom Back Action row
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
                        const SizedBox(height: 16),

                        // Top Logo
                        Center(
                          child: Image.asset(
                            'assets/images/logo_2.png',
                            height: 24,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Welcome Title
                        Center(
                          child: RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: GoogleFonts.publicSans(
                                fontSize: 24,
                                color: AppColors.black,
                              ),
                              children: [
                                const TextSpan(
                                  text: 'Welcome to ',
                                  style: TextStyle(fontWeight: FontWeight.w300),
                                ),
                                const TextSpan(
                                  text: 'College',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.navyBlue,
                                  ),
                                ),
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: ShaderMask(
                                    shaderCallback: (bounds) =>
                                        const LinearGradient(
                                          colors: [
                                            Color(0xFFF8BA55),
                                            Color(0xFFEF3E23),
                                          ],
                                        ).createShader(
                                          Offset.zero & bounds.size,
                                        ),
                                    child: Text(
                                      'linkr',
                                      style: GoogleFonts.publicSans(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Complete your setup to get started',
                          style: GoogleFonts.publicSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: AppColors.darkGrey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),

                        // Form Fields
                        AppTextField(
                          label: 'Full Name',
                          controller: _nameController,
                          hintText: 'Your Legal Name',
                          keyboardType: TextInputType.name,
                          maxLength: 150,
                        ),
                        const SizedBox(height: 16),
                        _buildPhoneField(),
                        const SizedBox(height: 16),
                        _buildEmailField(),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Password',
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
                              () => _isPasswordVisible = !_isPasswordVisible,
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
                        const SizedBox(height: 32),
                        AppPrimaryButton(
                          label: 'Enter Dashboard',
                          isLoading: isLoading,
                          onPressed: _isFormValid
                              ? () {
                                  FocusScope.of(context).unfocus();
                                  BlocProvider.of<AuthBloc>(context).add(
                                    RegistrationFormSubmitted(
                                      fullName: _nameController.text.trim(),
                                      phone: _phoneController.text.replaceAll(
                                        RegExp(r'\D'),
                                        '',
                                      ),
                                      email: _emailController.text.trim(),
                                      password: _passwordController.text,
                                      confirmPassword:
                                          _confirmPasswordController.text,
                                    ),
                                  );
                                }
                              : null,
                        ),
                        const SizedBox(height: 32),
                        _buildLegalFooter(),
                        const SizedBox(height: 16),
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

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          label: 'Phone Number',
          controller: _phoneController,
          hintText: '+91 XXXXX XXXXX',
          keyboardType: TextInputType.phone,
          enabled: !_isPhoneVerified,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          suffixIcon: _buildSuffixButton(
            isVerified: _isPhoneVerified,
            isValid: _isPhoneValid,
            isOtpSent: _isPhoneOtpSent,
            otpController: _phoneOtpController,
            onSend: _startPhoneOtpTimer,
            onVerify: _verifyPhoneOtp,
          ),
        ),
        if (_isPhoneOtpSent && !_isPhoneVerified)
          _buildOtpSection(
            infoText: "We've sent a 6-digit verification code to this number.",
            controller: _phoneOtpController,
            secondsRemaining: _phoneOtpSeconds,
            onResend: _startPhoneOtpTimer,
            onCompleted: _verifyPhoneOtp,
          ),
      ],
    );
  }

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          label: 'Email ID',
          controller: _emailController,
          hintText: 'Enter Your Email ID',
          keyboardType: TextInputType.emailAddress,
          enabled: !_isEmailVerified,
          suffixIcon: _buildSuffixButton(
            isVerified: _isEmailVerified,
            isValid: _isEmailValid,
            isOtpSent: _isEmailOtpSent,
            otpController: _emailOtpController,
            onSend: _startEmailOtpTimer,
            onVerify: _verifyEmailOtp,
          ),
        ),
        if (_isEmailOtpSent && !_isEmailVerified)
          _buildOtpSection(
            infoText: "We've sent a 6-digit verification code to this email.",
            controller: _emailOtpController,
            secondsRemaining: _emailOtpSeconds,
            onResend: _startEmailOtpTimer,
            onCompleted: _verifyEmailOtp,
          ),
      ],
    );
  }

  Widget? _buildSuffixButton({
    required bool isVerified,
    required bool isValid,
    required bool isOtpSent,
    required TextEditingController otpController,
    required VoidCallback onSend,
    required VoidCallback onVerify,
  }) {
    if (isVerified) {
      return Padding(
        padding: const EdgeInsets.only(right: 12.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.string(_verifiedSvg, width: 16, height: 16),
            const SizedBox(width: 6),
            Text(
              'Verified',
              style: GoogleFonts.publicSans(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.darkOrange,
              ),
            ),
          ],
        ),
      );
    }

    if (!isValid) {
      return null;
    }

    final String labelText = isOtpSent ? 'Verify' : 'Send OTP';
    final bool isEnabled = !isOtpSent || (otpController.text.length == 4);

    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.navyBlue,
              foregroundColor: AppColors.white,
              disabledBackgroundColor: AppColors.navyBlue.withValues(
                alpha: 0.5,
              ),
              disabledForegroundColor: AppColors.white.withValues(alpha: 0.5),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            onPressed: isEnabled ? (isOtpSent ? onVerify : onSend) : null,
            child: Text(
              labelText,
              style: GoogleFonts.publicSans(
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpSection({
    required String infoText,
    required TextEditingController controller,
    required int secondsRemaining,
    required VoidCallback onResend,
    required VoidCallback onCompleted,
  }) {
    final defaultPinTheme = PinTheme(
      width: 46,
      height: 46,
      textStyle: GoogleFonts.publicSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.black,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.outlineGrey, width: 1.0),
      ),
    );
    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: AppColors.navyBlue, width: 1.5),
    );
    final errorPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: AppColors.errorRed, width: 1.5),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          infoText,
          style: GoogleFonts.publicSans(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.darkGrey,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'OTP',
          style: GoogleFonts.publicSans(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.darkGrey,
          ),
        ),
        const SizedBox(height: 6),
        Pinput(
          length: 4,
          controller: controller,
          autofocus: true,
          defaultPinTheme: defaultPinTheme,
          focusedPinTheme: focusedPinTheme,
          errorPinTheme: errorPinTheme,
          keyboardType: TextInputType.number,
          separatorBuilder: (index) => const SizedBox(width: 12),
          onCompleted: (_) => onCompleted(),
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
              onTap: secondsRemaining > 0 ? null : onResend,
              child: Text(
                'Resend',
                style: GoogleFonts.publicSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: secondsRemaining > 0
                      ? AppColors.darkGrey
                      : AppColors.linkColor,
                ),
              ),
            ),
            if (secondsRemaining > 0)
              Text(
                ' in ${secondsRemaining}s',
                style: GoogleFonts.publicSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.darkGrey,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildLegalFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          Text(
            'By continuing, you agree to Collegelinkr',
            style: GoogleFonts.publicSans(
              color: AppColors.darkGrey,
              fontSize: 11,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: GoogleFonts.publicSans(
                fontSize: 11,
                color: AppColors.darkGrey,
              ),
              children: [
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: GestureDetector(
                    onTap: () => _launchUrl('https://collegelinkr.com/terms'),
                    child: Text(
                      'Terms & Condition',
                      style: GoogleFonts.publicSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.linkColor,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
                const TextSpan(text: ' and '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: GestureDetector(
                    onTap: () => _launchUrl('https://collegelinkr.com/privacy'),
                    child: Text(
                      'Privacy Policy',
                      style: GoogleFonts.publicSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.linkColor,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const String _verifiedSvg = '''
<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5.33333 8.22222L6.97436 10L10.6667 6M14 8C14 11.3137 11.3137 14 8 14C4.68629 14 2 11.3137 2 8C2 4.68629 4.68629 2 8 2C11.3137 2 14 4.68629 14 8Z" stroke="#EF3E23" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';
