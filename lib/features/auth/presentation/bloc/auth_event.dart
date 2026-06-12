import 'package:equatable/equatable.dart';

enum OtpPurpose { login, register, forgotPassword }
enum SocialProvider { google, facebook, linkedin, apple }

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class PhoneSubmitted extends AuthEvent {
  final String phone;

  const PhoneSubmitted(this.phone);

  @override
  List<Object?> get props => [phone];
}

class OtpSubmitted extends AuthEvent {
  final String phone;
  final String otp;
  final OtpPurpose purpose;

  const OtpSubmitted({
    required this.phone,
    required this.otp,
    required this.purpose,
  });

  @override
  List<Object?> get props => [phone, otp, purpose];
}

class ResendOtpRequested extends AuthEvent {
  final String phone;

  const ResendOtpRequested(this.phone);

  @override
  List<Object?> get props => [phone];
}

class PasswordLoginRequested extends AuthEvent {
  final String identifier; // Member ID or email
  final String password;

  const PasswordLoginRequested({
    required this.identifier,
    required this.password,
  });

  @override
  List<Object?> get props => [identifier, password];
}

class SocialLoginRequested extends AuthEvent {
  final SocialProvider provider;

  const SocialLoginRequested(this.provider);

  @override
  List<Object?> get props => [provider];
}

class RegistrationFormSubmitted extends AuthEvent {
  final String fullName;
  final String phone;
  final String email;
  final String password;
  final String confirmPassword;

  const RegistrationFormSubmitted({
    required this.fullName,
    required this.phone,
    required this.email,
    required this.password,
    required this.confirmPassword,
  });

  @override
  List<Object?> get props => [
        fullName,
        phone,
        email,
        password,
        confirmPassword,
      ];
}

class ForgotPasswordOtpRequested extends AuthEvent {
  final String emailOrPhone;

  const ForgotPasswordOtpRequested(this.emailOrPhone);

  @override
  List<Object?> get props => [emailOrPhone];
}

class NewPasswordSet extends AuthEvent {
  final String otp;
  final String newPassword;
  final String confirmPassword;

  const NewPasswordSet({
    required this.otp,
    required this.newPassword,
    required this.confirmPassword,
  });

  @override
  List<Object?> get props => [otp, newPassword, confirmPassword];
}

class LogoutRequested extends AuthEvent {}

class CooldownTick extends AuthEvent {
  final int secondsRemaining;
  const CooldownTick(this.secondsRemaining);

  @override
  List<Object?> get props => [secondsRemaining];
}
