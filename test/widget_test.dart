import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:collegelinkr/app.dart';

void main() {
  testWidgets('App renders splash screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that our logo appears on the splash screen.
    expect(find.byType(Image), findsOneWidget);
  });
}
