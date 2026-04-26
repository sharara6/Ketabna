import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';

class ProfileLanguageScreen extends ConsumerWidget {
  const ProfileLanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.language),
        centerTitle: true,
      ),
      body: const Center(
        child: Padding(
          padding: AppSpacing.screenPage,
          child: LanguageSwitcher(forAppBar: false),
        ),
      ),
    );
  }
}
