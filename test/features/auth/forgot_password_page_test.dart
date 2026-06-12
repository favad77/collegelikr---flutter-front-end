import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinput/pinput.dart';
import 'package:go_router/go_router.dart';
import 'package:collegelinkr/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:collegelinkr/core/widgets/app_text_field.dart';

void main() {
  Widget createWidgetForTesting() {
    final router = GoRouter(
      initialLocation: '/forgot-password',
      routes: [
        GoRoute(
          path: '/forgot-password',
          builder: (context, state) => const ForgotPasswordPage(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const Scaffold(body: Text('Login Page')),
        ),
      ],
    );

    return MaterialApp.router(routerConfig: router);
  }

  testWidgets('ForgotPassword Page inline OTP and inline Set Password flow test', (
    WidgetTester tester,
  ) async {
    // 1. Pump the page
    await tester.pumpWidget(createWidgetForTesting());
    await tester.pumpAndSettle();

    // Verify initial layout: Email ID text field is visible, Send OTP button is visible, Pinput/Password fields do not exist
    expect(find.byType(AppTextField), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
    expect(find.byType(Pinput), findsNothing);
    expect(find.text('CREATE PASSWORD'), findsNothing);

    // Enter valid email address
    await tester.enterText(
      find.byType(TextFormField).first,
      'test@example.com',
    );
    await tester.pump();

    // Tap "Send OTP"
    await tester.tap(find.text('Send OTP'));
    await tester.pump(); // Start loading state

    // Pump to pass simulated 800ms delay in AuthBloc
    await tester.pump(const Duration(milliseconds: 900));

    // Verify OTP input is shown inline and method selector is hidden
    expect(find.byType(Pinput), findsOneWidget);
    expect(
      find.text("We've sent a 6-digit verification code to test@example.com."),
      findsOneWidget,
    );
    expect(find.text('Submit'), findsOneWidget);
    expect(find.text('Change'), findsOneWidget);

    // Simulate OTP entry by entering 6 digits (triggers auto-submit)
    await tester.enterText(find.byType(EditableText).last, '123456');
    await tester.pump(); // Start loading state from auto-submit

    // Pump to pass simulated 800ms delay for OTP verification in AuthBloc
    await tester.pump(const Duration(milliseconds: 900));

    // Verify it transitioned to the New Password step
    expect(find.byType(Pinput), findsNothing);
    expect(find.text('CREATE PASSWORD'), findsOneWidget);
    expect(find.text('CONFIRM PASSWORD'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    // Enter new password (create) and confirm password
    final passwordFields = find.byType(TextFormField);
    // There are 3 textfields now: the read-only email, create password, and confirm password
    await tester.enterText(passwordFields.at(1), 'Secret123!');
    await tester.enterText(passwordFields.at(2), 'Secret123!');
    await tester.pump();

    // Scroll the Continue button into view and tap it
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pump(); // Start loading state for Password Reset

    // Pump to pass simulated 800ms delay for password reset in AuthBloc
    await tester.pump(const Duration(milliseconds: 900));
  });
}
