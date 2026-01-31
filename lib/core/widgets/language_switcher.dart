import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';

/// Tappable EN | ع to switch between English and Arabic.
/// [forAppBar] false when used on a light background (e.g. login body).
class LanguageSwitcher extends ConsumerWidget {
  const LanguageSwitcher({super.key, this.forAppBar = true});

  final bool forAppBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final isAr = locale.languageCode == 'ar';
    final primary = forAppBar
        ? Theme.of(context).colorScheme.onPrimary
        : Theme.of(context).colorScheme.onSurface;
    final muted = primary.withValues(alpha: 0.7);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => ref.read(localeProvider.notifier).toggleLocale(),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                t.languageEn,
                style: TextStyle(
                  fontWeight: isAr ? FontWeight.normal : FontWeight.bold,
                  color: isAr ? muted : primary,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text('|', style: TextStyle(color: muted, fontSize: 12)),
              ),
              Text(
                t.languageAr,
                style: TextStyle(
                  fontWeight: isAr ? FontWeight.bold : FontWeight.normal,
                  color: isAr ? primary : muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
