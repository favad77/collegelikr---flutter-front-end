import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinput/pinput.dart';
import 'package:collegelinkr/features/auth/presentation/pages/whatsapp_login_page.dart';
import 'package:collegelinkr/core/widgets/app_text_field.dart';

void main() {
  Widget createWidgetForTesting() {
    return const MaterialApp(
      home: WhatsAppLoginPage(),
    );
  }

  testWidgets('WhatsApp Login inline OTP flow test', (WidgetTester tester) async {
    // 1. Pump the page
    await tester.pumpWidget(createWidgetForTesting());
    await tester.pumpAndSettle();

    // Verify initial layout: Phone number field exists, Send OTP exists, Pinput does not exist
    expect(find.byType(AppTextField), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
    expect(find.byType(Pinput), findsNothing);

    // Enter valid phone number (10 digits)
    await tester.enterText(find.byType(TextFormField), '9876543210');
    await tester.pump();

    // Tap "Send OTP"
    await tester.tap(find.text('Send OTP'));
    await tester.pump(); // Start loading state

    // Pump to pass the 800ms simulated delay in AuthBloc
    await tester.pump(const Duration(milliseconds: 900));

    // Verify OTP input is shown inline
    expect(find.byType(Pinput), findsOneWidget);
    expect(find.text("We've sent a 6-digit verification code to WhatsApp."), findsOneWidget);
    expect(find.text('Submit'), findsOneWidget);
    expect(find.text('Edit Number'), findsOneWidget);

    // Tap "Edit Number"
    await tester.tap(find.text('Edit Number'));
    await tester.pump();

    // Verify it reverted back to initial state
    expect(find.byType(Pinput), findsNothing);
    expect(find.text('Send OTP'), findsOneWidget);
    expect(find.text('Edit Number'), findsNothing);
  });
}
