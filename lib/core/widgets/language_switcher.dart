import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';

/// Pill control with globe: switches English ↔ Arabic.
/// When UI is English, shows **عربي** (Cairo). When Arabic, shows **ENG english**.
/// [forAppBar] uses slightly tighter padding in app bars.
/// Set [outlineOnDark] on dark full-bleed backgrounds: white border and text, no fill.
class LanguageSwitcher extends ConsumerWidget {
  // ignore: prefer_const_constructors_in_immutables -- non-const allows hot reload after field changes.
  LanguageSwitcher({
    super.key,
    this.forAppBar = true,
    this.outlineOnDark = false,
  });

  final bool forAppBar;
  final bool outlineOnDark;

  static const double _iconSize = 20;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final isAr = locale.languageCode == 'ar';
    final primary = Theme.of(context).colorScheme.primary;
    final borderColor = outlineOnDark ? Colors.white : primary;
    final foreground = outlineOnDark ? Colors.white : primary;
    final fillColor = outlineOnDark ? Colors.transparent : Colors.white;

    final hPad = forAppBar ? 14.0 : 16.0;
    final vPad = forAppBar ? 8.0 : 10.0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => ref.read(localeProvider.notifier).toggleLocale(),
        borderRadius: BorderRadius.circular(999),
        splashColor: outlineOnDark ? Colors.white24 : null,
        highlightColor: outlineOnDark ? Colors.white10 : null,
        child: Ink(
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: borderColor,
              width: outlineOnDark ? 1.5 : 1,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isAr)
                  Text(
                    t.languagePillSwitchToEnglish,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                  )
                else
                  Text(
                    t.languagePillSwitchToArabic,
                    style: GoogleFonts.cairo(
                      color: foreground,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                const SizedBox(width: 8),
                Icon(Icons.public_rounded, size: _iconSize, color: foreground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
