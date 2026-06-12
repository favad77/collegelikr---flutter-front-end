import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/member_entity.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  Timer? _cooldownTimer;

  AuthBloc() : super(AuthInitial()) {
    on<PhoneSubmitted>(_onPhoneSubmitted);
    on<OtpSubmitted>(_onOtpSubmitted);
    on<ResendOtpRequested>(_onResendOtpRequested);
    on<PasswordLoginRequested>(_onPasswordLoginRequested);
    on<SocialLoginRequested>(_onSocialLoginRequested);
    on<RegistrationFormSubmitted>(_onRegistrationFormSubmitted);
    on<ForgotPasswordOtpRequested>(_onForgotPasswordOtpRequested);
    on<NewPasswordSet>(_onNewPasswordSet);
    on<LogoutRequested>(_onLogoutRequested);
    on<CooldownTick>((event, emit) => emit(AuthResendCooldown(event.secondsRemaining)));
  }

  void _onPhoneSubmitted(PhoneSubmitted event, Emitter<AuthState> emit) async {
    // 1. Inline validation check
    final phoneNum = event.phone.replaceAll(RegExp(r'\D'), '');
    if (phoneNum.length != 10) {
      emit(const AuthError('Phone number must be exactly 10 digits.'));
      return;
    }

    emit(AuthLoading());
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Mock check: let's treat numbers starting with '9' or ending with '0' as new users
    // to allow testing both registration and login flows.
    final bool isNewUser = phoneNum.startsWith('9') || phoneNum.endsWith('0');

    emit(AuthOtpSent(phone: phoneNum, isNewUser: isNewUser));
    _startResendCooldown();
  }

  void _onOtpSubmitted(OtpSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    await Future.delayed(const Duration(milliseconds: 800));

    // Any 6-digit OTP works for mock, but let's check for correct length
    if (event.otp.length != 6) {
      emit(const AuthError('Incorrect OTP. Must be 6 digits.'));
      return;
    }

    switch (event.purpose) {
      case OtpPurpose.login:
      case OtpPurpose.register:
        final mockMember = MemberEntity(
          id: 'usr_mock_123',
          fullName: event.purpose == OtpPurpose.register ? 'John Doe' : 'Jane Smith',
          email: event.purpose == OtpPurpose.register ? 'john.doe@example.com' : 'jane.smith@example.com',
          phone: event.phone,
          memberId: 'COLKr776655',
          memberType: 'Consultant',
        );
        emit(AuthAuthenticated(mockMember));
        break;
      case OtpPurpose.forgotPassword:
        emit(AuthOtpVerified());
        break;
    }
  }

  void _onResendOtpRequested(ResendOtpRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    await Future.delayed(const Duration(milliseconds: 500));
    
    emit(AuthOtpSent(phone: event.phone, isNewUser: false));
    _startResendCooldown();
  }

  void _onPasswordLoginRequested(PasswordLoginRequested event, Emitter<AuthState> emit) async {
    final identifier = event.identifier.trim();
    final password = event.password;

    // Validation
    if (identifier.isEmpty || password.isEmpty) {
      emit(const AuthError('Credentials cannot be empty.'));
      return;
    }

    // Check Member ID format (COLKr + 6 digits) or Email
    final isEmail = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(identifier);
    final isMemberId = RegExp(r'^COLKr\d{6}$', caseSensitive: false).hasMatch(identifier);

    if (!isEmail && !isMemberId) {
      emit(const AuthError('Invalid Member ID (COLKrXXXXXX) or Email format.'));
      return;
    }

    // Password validation: 8-15 characters, alphanumeric + special character
    final hasMinLength = password.length >= 8 && password.length <= 15;
    final hasLetter = RegExp(r'[a-zA-Z]').hasMatch(password);
    final hasDigit = RegExp(r'\d').hasMatch(password);
    final hasSpecial = RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password);

    if (!hasMinLength || !hasLetter || !hasDigit || !hasSpecial) {
      emit(const AuthError(
          'Password must be 8-15 characters and contain letters, numbers, and at least one special character.'));
      return;
    }

    emit(AuthLoading());
    await Future.delayed(const Duration(milliseconds: 800));

    // Mock Login success
    final mockMember = MemberEntity(
      id: 'usr_mock_pw',
      fullName: 'Alex Consultant',
      email: isEmail ? identifier : 'alex@collegelinkr.com',
      phone: '9876543210',
      memberId: isMemberId ? identifier.toUpperCase() : 'COLKr889900',
      memberType: 'Consultant',
    );

    emit(AuthAuthenticated(mockMember));
  }

  void _onSocialLoginRequested(SocialLoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    await Future.delayed(const Duration(milliseconds: 1000));

    // Mock Social Login Success
    final mockMember = MemberEntity(
      id: 'usr_mock_social',
      fullName: '${event.provider.name.toUpperCase()} User',
      email: 'social.${event.provider.name}@collegelinkr.com',
      phone: '8887776665',
      memberId: 'COLKr112233',
      memberType: 'Consultant',
    );

    emit(AuthAuthenticated(mockMember));
  }

  void _onRegistrationFormSubmitted(RegistrationFormSubmitted event, Emitter<AuthState> emit) async {
    if (event.fullName.length < 3 || event.fullName.length > 150) {
      emit(const AuthError('Full Name must be between 3 and 150 characters.'));
      return;
    }

    if (event.password != event.confirmPassword) {
      emit(const AuthError('Passwords do not match.'));
      return;
    }

    emit(AuthLoading());
    await Future.delayed(const Duration(milliseconds: 1000));

    final mockMember = MemberEntity(
      id: 'usr_mock_reg',
      fullName: event.fullName,
      email: event.email,
      phone: event.phone,
      memberId: 'COLKr554433',
      memberType: 'Consultant',
    );

    emit(AuthAuthenticated(mockMember));
  }

  void _onForgotPasswordOtpRequested(ForgotPasswordOtpRequested event, Emitter<AuthState> emit) async {
    final identifier = event.emailOrPhone.trim();
    if (identifier.isEmpty) {
      emit(const AuthError('Please enter your registered email or phone number.'));
      return;
    }

    emit(AuthLoading());
    await Future.delayed(const Duration(milliseconds: 800));

    emit(ForgotPasswordOtpSent(identifier));
    _startResendCooldown();
  }

  void _onNewPasswordSet(NewPasswordSet event, Emitter<AuthState> emit) async {
    final newPassword = event.newPassword;
    final hasMinLength = newPassword.length >= 8 && newPassword.length <= 15;
    final hasLetter = RegExp(r'[a-zA-Z]').hasMatch(newPassword);
    final hasDigit = RegExp(r'\d').hasMatch(newPassword);
    final hasSpecial = RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(newPassword);

    if (!hasMinLength || !hasLetter || !hasDigit || !hasSpecial) {
      emit(const AuthError(
          'Password must be 8-15 characters and contain letters, numbers, and at least one special character.'));
      return;
    }

    if (event.newPassword != event.confirmPassword) {
      emit(const AuthError('Passwords do not match.'));
      return;
    }

    emit(AuthLoading());
    await Future.delayed(const Duration(milliseconds: 800));

    emit(AuthPasswordResetSuccess());
  }

  void _onLogoutRequested(LogoutRequested event, Emitter<AuthState> emit) {
    emit(AuthInitial());
  }

  void _startResendCooldown() {
    _cooldownTimer?.cancel();
    int seconds = 30;
    add(CooldownTick(seconds)); // Initial tick
    
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      seconds--;
      if (seconds <= 0) {
        timer.cancel();
      } else {
        add(CooldownTick(seconds));
      }
    });
  }

  @override
  Future<void> close() {
    _cooldownTimer?.cancel();
    return super.close();
  }
}
