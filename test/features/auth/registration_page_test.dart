import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pinput/pinput.dart';
import 'package:go_router/go_router.dart';
import 'package:collegelinkr/features/auth/presentation/pages/registration_page.dart';

void main() {
  Widget createWidgetForTesting() {
    final router = GoRouter(
      initialLocation: '/register',
      routes: [
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegistrationPage(),
        ),
        GoRoute(
          path: '/home/dashboard',
          builder: (context, state) => const Scaffold(body: Text('Dashboard')),
        ),
      ],
    );

    return MaterialApp.router(routerConfig: router);
  }

  testWidgets('RegistrationPage Phone and Email inline OTP Redesign test', (
    WidgetTester tester,
  ) async {
    // Pump the widget
    await tester.pumpWidget(createWidgetForTesting());
    await tester.pumpAndSettle();

    // 1. Initial State: no suffix verification button is visible.
    expect(find.text('Send OTP'), findsNothing);
    expect(find.text('Verify'), findsNothing);
    expect(find.byType(Pinput), findsNothing);

    // 2. Enter valid phone number
    // Find textfields. The first is Full Name, second is Phone Number, third is Email ID
    final phoneFinder = find.byType(TextFormField).at(1);
    final emailFinder = find.byType(TextFormField).at(2);

    await tester.enterText(phoneFinder, '9876543210');
    await tester.pumpAndSettle();

    // Suffix button for phone should now say "Send OTP" and be enabled.
    expect(find.text('Send OTP'), findsOneWidget);
    expect(find.text('Verify'), findsNothing);

    // Tap "Send OTP"
    await tester.tap(find.text('Send OTP'));
    await tester
        .pump(); // Start OTP timer, show OTP section, change text to "Verify"

    // Suffix button text should now be "Verify" (initially disabled because length != 4)
    expect(find.text('Verify'), findsOneWidget);
    expect(find.text('Send OTP'), findsNothing);

    // Verify phone OTP section is visible
    expect(find.byType(Pinput), findsOneWidget);
    expect(
      find.text("We've sent a 6-digit verification code to this number."),
      findsOneWidget,
    );

    // 3. Enter 4-digit OTP for phone
    final pinputPhoneFinder = find.descendant(
      of: find.byType(Pinput),
      matching: find.byType(EditableText),
    );
    await tester.enterText(pinputPhoneFinder, '1234');
    await tester.pumpAndSettle();

    // Verify phone is verified (shows outline check circle SVG and "Verified" text) and OTP section is closed
    expect(find.byType(Pinput), findsNothing);
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);

    // 4. Enter valid email address
    await tester.enterText(emailFinder, 'test@example.com');
    await tester.pumpAndSettle();

    // Suffix button for email should now say "Send OTP" and be enabled
    expect(find.text('Send OTP'), findsOneWidget);
    expect(find.text('Verify'), findsNothing);

    // Tap "Send OTP"
    await tester.tap(find.text('Send OTP'));
    await tester.pump();

    // Suffix button text should now be "Verify"
    expect(find.text('Verify'), findsOneWidget);
    expect(find.text('Send OTP'), findsNothing);

    // Verify email OTP section is visible
    expect(find.byType(Pinput), findsOneWidget);
    expect(
      find.text("We've sent a 6-digit verification code to this email."),
      findsOneWidget,
    );

    // Enter 4-digit OTP for email
    final pinputEmailFinder = find.descendant(
      of: find.byType(Pinput),
      matching: find.byType(EditableText),
    );
    await tester.enterText(pinputEmailFinder, '5678');
    await tester.pumpAndSettle();

    // Verify email is verified and OTP section is closed
    expect(find.byType(Pinput), findsNothing);
    expect(find.byType(SvgPicture), findsNWidgets(2));
    expect(find.text('Verified'), findsNWidgets(2));
  });
}
