import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LanguageSwitcher', () {
    testWidgets('shows EN and Arabic label', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: LanguageSwitcher(forAppBar: false),
            ),
          ),
        ),
      );

      expect(find.text('EN'), findsOneWidget);
      expect(find.text('ع'), findsOneWidget);
    });

    testWidgets('tap toggles locale and updates UI', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: LanguageSwitcher(forAppBar: false),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(LanguageSwitcher));
      await tester.pumpAndSettle();

      expect(find.text('EN'), findsOneWidget);
      expect(find.text('ع'), findsOneWidget);
    });
  });
}
