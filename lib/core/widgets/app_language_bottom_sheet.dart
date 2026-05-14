import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';

/// Modal sheet for choosing app UI language (English / Arabic).
Future<void> showAppLanguageBottomSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    // Root overlay so the sheet sits above the shell bottom navigation bar.
    useRootNavigator: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheetContext) {
      return Consumer(
        builder: (context, ref, _) {
          final locale = ref.watch(localeProvider);
          final t = AppStrings.get(locale);
          final bottomInset = MediaQuery.paddingOf(context).bottom;

          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.md,
              AppSpacing.screenHorizontal,
              AppSpacing.lg + bottomInset,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    t.language,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                const LanguageSwitcher(forAppBar: false),
              ],
            ),
          );
        },
      );
    },
  );
}
