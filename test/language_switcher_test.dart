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
    testWidgets('shows عربي when locale is English', (WidgetTester tester) async {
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
      await tester.pumpAndSettle();

      expect(find.text('عربي'), findsOneWidget);
      expect(find.text('ENG english'), findsNothing);
    });

    testWidgets('tap toggles to Arabic and shows ENG english',
        (WidgetTester tester) async {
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
      await tester.pumpAndSettle();

      await tester.tap(find.byType(LanguageSwitcher));
      await tester.pumpAndSettle();

      expect(find.text('ENG english'), findsOneWidget);
      expect(find.text('عربي'), findsNothing);
    });
  });
}
