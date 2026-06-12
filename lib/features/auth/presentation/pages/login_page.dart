import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Controllers
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Focus Nodes
  final FocusNode _identifierFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  // Form Keys & Validation State
  final _credentialsFormKey = GlobalKey<FormState>();

  bool _isPasswordVisible = false;
  bool _areCredentialsValid = false;

  @override
  void initState() {
    super.initState();

    // Listen to changes to dynamically update button enablement states
    _identifierController.addListener(_validateCredentialsInput);
    _passwordController.addListener(_validateCredentialsInput);
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    _identifierFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _validateCredentialsInput() {
    final identifier = _identifierController.text.trim();
    final password = _passwordController.text;

    final isEmail = RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    ).hasMatch(identifier);
    final isMemberId = RegExp(
      r'^COLKr\d{6}$',
      caseSensitive: false,
    ).hasMatch(identifier);
    final isIdentifierValid = isEmail || isMemberId;

    final isPasswordValid = password.length >= 8 && password.length <= 15;

    setState(() {
      _areCredentialsValid = isIdentifierValid && isPasswordValid;
    });
  }

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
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
                  content: Text('Welcome, ${state.member.fullName}!'),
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
                        const SizedBox(height: 16),
                        // Top Logo
                        _buildLogo(),
                        const SizedBox(height: 30),

                        // Welcome Texts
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
                        const SizedBox(height: 12),
                        Text(
                          'Choose your preferred way to access your dashboard.',
                          style: GoogleFonts.publicSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: AppColors.darkGrey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 30),

                        // Flow 1: WhatsApp Login
                        Center(child: _buildWhatsAppButton(context, isLoading)),

                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Center(
                            child: Text(
                              'Or Use Credentials',
                              style: GoogleFonts.publicSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.darkGrey,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Flow 2: Credentials Login
                        Form(
                          key: _credentialsFormKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildIdentifierField(),
                              const SizedBox(height: 20),
                              _buildPasswordField(),
                              const SizedBox(height: 20),
                              _buildCredentialsLoginButton(context, isLoading),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        const SizedBox(height: 24),

                        _buildSocialLoginsRow(context, isLoading),

                        const SizedBox(height: 32),

                        // Register text
                        _buildRegisterLink(),
                        const SizedBox(height: 32),

                        // Terms and Privacy Footer
                        _buildLegalFooter(),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                if (isLoading)
                  Container(
                    color: Colors.black.withValues(alpha: 0.3),
                    child: const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.navyBlue,
                        ),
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

  // --- Widget Builders ---

  Widget _buildLogo() {
    return Image.asset(
      'assets/images/logo_2.png',
      height: 24,
      fit: BoxFit.contain,
    );
  }

  Widget _buildWhatsAppButton(BuildContext context, bool isLoading) {
    return InkWell(
      onTap: !isLoading
          ? () {
              FocusScope.of(context).unfocus();
              context.push('/whatsapp-login');
            }
          : null,
      borderRadius: BorderRadius.circular(4),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isLoading
              ? const Color(0xFF25D366).withValues(alpha: 0.5)
              : const Color(0xFF25D366),
          borderRadius: BorderRadius.circular(4),
          boxShadow: isLoading
              ? null
              : [
                  BoxShadow(
                    color: const Color(0xFF25D366).withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/whatsapp_icon.png',
              width: 18,
              height: 18,
              color: Colors.white,
            ),
            const SizedBox(width: 10),
            Text(
              'Continue with WhatsApp',
              style: GoogleFonts.publicSans(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIdentifierField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'MEMBER ID / EMAIL ID',
          style: GoogleFonts.publicSans(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.darkGrey,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: _identifierFocus.hasFocus
                  ? AppColors.navyBlue
                  : AppColors.outlineGrey,
              width: _identifierFocus.hasFocus ? 1.5 : 1.0,
            ),
          ),
          child: TextFormField(
            controller: _identifierController,
            focusNode: _identifierFocus,
            decoration: InputDecoration(
              hintText: 'Enter Your Member ID / Email ID',
              hintStyle: GoogleFonts.publicSans(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.outlineGrey,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              border: InputBorder.none,
              isDense: true,
            ),
            style: GoogleFonts.publicSans(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColors.black,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'PASSWORD',
              style: GoogleFonts.publicSans(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.darkGrey,
              ),
            ),
            GestureDetector(
              onTap: () => context.push('/forgot-password'),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Text(
                  'Forgot Password?',
                  style: GoogleFonts.publicSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.linkColor,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: _passwordFocus.hasFocus
                  ? AppColors.navyBlue
                  : AppColors.outlineGrey,
              width: _passwordFocus.hasFocus ? 1.5 : 1.0,
            ),
          ),
          child: TextFormField(
            controller: _passwordController,
            focusNode: _passwordFocus,
            obscureText: !_isPasswordVisible,
            decoration: InputDecoration(
              hintText: 'Enter Your Password',
              hintStyle: GoogleFonts.publicSans(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.outlineGrey,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              border: InputBorder.none,
              isDense: true,
              suffixIcon: IconButton(
                icon: Image.asset(
                  _isPasswordVisible
                      ? 'assets/images/eye_slash.png'
                      : 'assets/images/eye.png',
                  width: 18,
                  height: 18,
                  color: AppColors.darkGrey,
                ),
                onPressed: () {
                  setState(() {
                    _isPasswordVisible = !_isPasswordVisible;
                  });
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCredentialsLoginButton(BuildContext context, bool isLoading) {
    return InkWell(
      onTap: (_areCredentialsValid && !isLoading)
          ? () {
              FocusScope.of(context).unfocus();
              BlocProvider.of<AuthBloc>(context).add(
                PasswordLoginRequested(
                  identifier: _identifierController.text,
                  password: _passwordController.text,
                ),
              );
            }
          : null,
      borderRadius: BorderRadius.circular(4),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: _areCredentialsValid
              ? AppColors.navyBlue
              : AppColors.navyBlue.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(4),
          boxShadow: _areCredentialsValid
              ? [
                  BoxShadow(
                    color: AppColors.navyBlue.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            'Login to Dashboard',
            style: GoogleFonts.publicSans(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialLoginsRow(BuildContext context, bool isLoading) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSocialButton(
          imagePath: 'assets/images/google_logo.png',
          onTap: isLoading
              ? () {}
              : () => BlocProvider.of<AuthBloc>(
                  context,
                ).add(const SocialLoginRequested(SocialProvider.google)),
        ),
        const SizedBox(width: 16),
        _buildSocialButton(
          imagePath: 'assets/images/facebook_logo.png',
          onTap: isLoading
              ? () {}
              : () => BlocProvider.of<AuthBloc>(
                  context,
                ).add(const SocialLoginRequested(SocialProvider.facebook)),
        ),
        const SizedBox(width: 16),
        _buildSocialButton(
          imagePath: 'assets/images/linkedin_logo.png',
          onTap: isLoading
              ? () {}
              : () => BlocProvider.of<AuthBloc>(
                  context,
                ).add(const SocialLoginRequested(SocialProvider.linkedin)),
        ),
        const SizedBox(width: 16),
        _buildSocialButton(
          imagePath: 'assets/images/apple_logo.png',
          onTap: isLoading
              ? () {}
              : () => BlocProvider.of<AuthBloc>(
                  context,
                ).add(const SocialLoginRequested(SocialProvider.apple)),
        ),
      ],
    );
  }

  Widget _buildSocialButton({
    required String imagePath,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Image.asset(
          imagePath,
          width: 24,
          height: 24,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  Widget _buildRegisterLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'New to the Application? ',
          style: GoogleFonts.publicSans(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.darkGrey,
          ),
        ),
        GestureDetector(
          onTap: () => context.push('/register'),
          child: Text(
            'Register',
            style: GoogleFonts.publicSans(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.linkColor,
            ),
          ),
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
