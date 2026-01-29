// Basic smoke test: app shell builds (no Firebase in test to avoid hanging).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ketabna/core/theme/app_theme.dart';

void main() {
  testWidgets('Theme builds without error', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: Center(child: Text('Login')),
        ),
      ),
    );

    expect(find.text('Login'), findsOneWidget);
  });
}
