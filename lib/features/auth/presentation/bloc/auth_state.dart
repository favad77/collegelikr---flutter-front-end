import 'package:equatable/equatable.dart';
import '../../domain/entities/member_entity.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthOtpSent extends AuthState {
  final String phone;
  final bool isNewUser; // true -> registration flow after OTP

  const AuthOtpSent({
    required this.phone,
    required this.isNewUser,
  });

  @override
  List<Object?> get props => [phone, isNewUser];
}

class AuthOtpVerified extends AuthState {}

class ForgotPasswordOtpSent extends AuthState {
  final String identifier;

  const ForgotPasswordOtpSent(this.identifier);

  @override
  List<Object?> get props => [identifier];
}

class AuthAuthenticated extends AuthState {
  final MemberEntity member;

  const AuthAuthenticated(this.member);

  @override
  List<Object?> get props => [member];
}

class AuthPasswordResetSuccess extends AuthState {}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthResendCooldown extends AuthState {
  final int secondsRemaining; // counts down from 30

  const AuthResendCooldown(this.secondsRemaining);

  @override
  List<Object?> get props => [secondsRemaining];
}
