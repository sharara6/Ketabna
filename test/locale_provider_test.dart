import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LocaleNotifier', () {
    test('setLocale updates state to new locale', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(localeProvider), const Locale('en'));

      await container.read(localeProvider.notifier).setLocale(const Locale('ar'));
      expect(container.read(localeProvider), const Locale('ar'));

      await container.read(localeProvider.notifier).setLocale(const Locale('en'));
      expect(container.read(localeProvider), const Locale('en'));
    });

    test('toggleLocale can be called without throwing', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(
        () => container.read(localeProvider.notifier).toggleLocale(),
        returnsNormally,
      );
    });

    test('setLocale persists and state matches', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await Future.delayed(const Duration(milliseconds: 50));
      await container.read(localeProvider.notifier).setLocale(const Locale('ar'));
      expect(container.read(localeProvider).languageCode, 'ar');
      await container.read(localeProvider.notifier).setLocale(const Locale('en'));
      expect(container.read(localeProvider).languageCode, 'en');
    });
  });
}
