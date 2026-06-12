# Feature: Authentication (`features/auth/`)

Handles all login, registration, OTP verification, social login, and password reset flows.

---

## Folder Structure

```
features/auth/
├── data/
│   ├── datasources/
│   │   └── auth_remote_data_source.dart
│   ├── models/
│   │   ├── member_model.dart           ← JSON ↔ entity mapping
│   │   └── otp_response_model.dart
│   └── repositories/
│       └── auth_repository_impl.dart
│
├── domain/
│   ├── entities/
│   │   └── member_entity.dart          ← Pure Dart, no JSON
│   ├── repositories/
│   │   └── auth_repository.dart        ← Abstract interface
│   └── usecases/
│       ├── send_otp_usecase.dart
│       ├── verify_otp_usecase.dart
│       ├── login_with_password_usecase.dart
│       ├── social_login_usecase.dart
│       ├── register_usecase.dart
│       └── forgot_password_usecase.dart
│
└── presentation/
    ├── bloc/
    │   ├── auth_bloc.dart
    │   ├── auth_event.dart
    │   └── auth_state.dart
    ├── pages/
    │   ├── login_page.dart
    │   ├── registration_page.dart
    │   ├── otp_verification_page.dart
    │   └── forgot_password_page.dart
    └── widgets/
        ├── phone_input_field.dart      ← +91 fixed prefix, 10-digit numeric only
        ├── otp_input_widget.dart       ← 6-digit pinput, 30s resend timer
        ├── social_login_buttons.dart   ← Google, Facebook, LinkedIn, Apple row
        └── password_field.dart        ← with eye toggle
```

---

## BLoC: Events & States

### Events

```dart
abstract class AuthEvent extends Equatable {}

class PhoneSubmitted extends AuthEvent {
  final String phone; // 10 digits, no country code
}

class OtpSubmitted extends AuthEvent {
  final String phone;
  final String otp;
  final OtpPurpose purpose; // login | register | forgotPassword
}

class ResendOtpRequested extends AuthEvent {
  final String phone;
}

class PasswordLoginRequested extends AuthEvent {
  final String identifier; // Member ID or email
  final String password;
}

class SocialLoginRequested extends AuthEvent {
  final SocialProvider provider; // google | facebook | linkedin | apple
}

class RegistrationFormSubmitted extends AuthEvent {
  final String fullName;
  final String phone;
  final String email;
  final String password;
  final String confirmPassword;
}

class ForgotPasswordOtpRequested extends AuthEvent {
  final String emailOrPhone;
}

class NewPasswordSet extends AuthEvent {
  final String otp;
  final String newPassword;
  final String confirmPassword;
}

class LogoutRequested extends AuthEvent {}
```

### States

```dart
abstract class AuthState extends Equatable {}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthOtpSent extends AuthState {
  final String phone;
  final bool isNewUser; // true → registration flow after OTP
}
class AuthOtpVerified extends AuthState {}
class AuthAuthenticated extends AuthState {
  final MemberEntity member;
}
class AuthPasswordResetSuccess extends AuthState {}
class AuthError extends AuthState {
  final String message;
}
class AuthResendCooldown extends AuthState {
  final int secondsRemaining; // counts down from 30
}
```

---

## Key Business Rules to Implement

### 1. Phone Number Check (Login vs Registration)
When a phone number is submitted, the backend returns whether it is registered or not.
- Registered → OTP sent → `AuthOtpSent(isNewUser: false)`
- Unregistered → OTP sent for registration → `AuthOtpSent(isNewUser: true)`

The BLoC handles this without the UI needing to know the difference until the state arrives.

### 2. OTP Resend Cooldown Timer
Start a 30-second countdown in `AuthBloc` when OTP is sent. Emit `AuthResendCooldown(secondsRemaining)` each second using a `Timer.periodic`. This keeps the timer logic out of the widget.

### 3. Social Login — Duplicate Email Guard
If a social provider email matches an existing account registered via form or WhatsApp, log into the existing account instead of creating a duplicate. This is a backend responsibility; the BLoC simply handles the response.

### 4. Password Rules (Validated in Domain)
- 8–15 characters
- Must contain: alpha + numeric + at least one special character
- New password ≠ current password (for update flow)

Implement in `validators.dart` under `core/utils/` so it is reused in both registration and update password flows.

---

## API Endpoints (Frontend Perspective)

| Action | Method | Endpoint |
|---|---|---|
| Check phone / send OTP | POST | `/auth/otp/send` |
| Verify OTP | POST | `/auth/otp/verify` |
| Register (form) | POST | `/auth/register` |
| Login (password) | POST | `/auth/login` |
| Social login | POST | `/auth/social` |
| Forgot password — send OTP | POST | `/auth/forgot-password/send` |
| Forgot password — reset | POST | `/auth/forgot-password/reset` |
| Logout | POST | `/auth/logout` |

All subsequent authenticated requests include `Authorization: Bearer <jwt>` via the Dio auth interceptor.

---

## OTP Widget Implementation Note

Use the `pinput` package for the 6-digit OTP input. Configure it with:
- `length: 6`
- `keyboardType: TextInputType.number`
- `autofocus: true`
- Auto-submit on last digit entry

The resend button should be disabled and show a countdown (`Resend in 28s`) driven by the `AuthResendCooldown` state.

---

## Screens Reference

- See [`/screens/login_screen.md`](../screens/login_screen.md)
- See [`/screens/registration_screen.md`](../screens/registration_screen.md)
- See [`/screens/otp_verification_screen.md`](../screens/otp_verification_screen.md)
- See [`/screens/forgot_password_screen.md`](../screens/forgot_password_screen.md)
