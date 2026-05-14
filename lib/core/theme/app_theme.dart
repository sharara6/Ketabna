import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ketabna/core/theme/app_spacing.dart';

class AppTheme {
  /// App brand primary (buttons, FAB, focused inputs, accents).
  static const Color primaryColor = Color(0xFF000000);
  static const Color secondaryColor = Color(0xFFB5651D);
  static const Color secondaryLight = Color(0xFFE8C77B);
  /// Primary screen background (scaffold behind scrollable content).
  static const Color backgroundColor = Color(0xFFFFFFFF);
  /// Book clubs list, home swap feed, requests: soft grey behind white cards.
  static const Color clubsListScreenBackground = Color(0xFFF5F4F7);
  static const Color homeScreenBackground = clubsListScreenBackground;
  /// Cards, inputs, and surface-tinted panels (contrasts with [backgroundColor]).
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color errorColor = Color(0xFFC44536);
  static const Color successColor = Color(0xFF2D6A4F);
  static const Color onSurfaceVariant = Color(0xFF5C5C5C);
  /// Discover clubs app bar: text + icon for create club (no fill).
  static const Color clubsCreateActionColor = Color(0xFF075BCD);

  /// Swap request status chip text color (fill uses this at 6% opacity).
  static const Color swapStatusPending = Color(0xFF8B8B8B);
  static const Color swapStatusDeclined = Color(0xFFFF383C);
  static const Color swapStatusCompleted = Color(0xFF01A669);
  static const Color swapStatusCancelled = Color(0xFFFF6B00);

  /// Primary CTA height (phone login, mark available / swapped on own book detail).
  static const double primaryCtaButtonHeight = 54;
  /// Pill corner radius for [primaryCtaElevatedButtonStyle].
  static const double primaryCtaButtonRadius = 30;

  /// Matches phone verification continue / login [ElevatedButton]s.
  static ButtonStyle primaryCtaElevatedButtonStyle() {
    return ElevatedButton.styleFrom(
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
      disabledBackgroundColor: primaryColor.withValues(alpha: 0.45),
      minimumSize: const Size(0, primaryCtaButtonHeight),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(primaryCtaButtonRadius),
      ),
      textStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
    );
  }

  static ThemeData get lightTheme {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.light,
    ).copyWith(
      primary: primaryColor,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFE8E8E8),
      onPrimaryContainer: const Color(0xFF1A1A1A),
      secondary: secondaryColor,
      secondaryContainer: secondaryLight.withValues(alpha: 0.3),
      onSecondary: Colors.white,
      tertiary: successColor,
      tertiaryContainer: successColor.withValues(alpha: 0.15),
      onTertiary: Colors.white,
      error: errorColor,
      surface: surfaceColor,
      onSurface: const Color(0xFF1A1A1A),
      onSurfaceVariant: onSurfaceVariant,
      outline: const Color(0xFFD4D4D4),
    );
    final scheme = baseScheme.copyWith(
      surface: surfaceColor,
      surfaceContainerLowest: surfaceColor,
      surfaceContainerLow: surfaceColor,
      surfaceContainer: surfaceColor,
      surfaceContainerHigh: surfaceColor,
      surfaceContainerHighest: surfaceColor,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: surfaceColor,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: true,
        foregroundColor: primaryColor,
        titleTextStyle: TextStyle(
          color: Color(0xFF1A1A1A),
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: primaryColor, size: 24),
      ),
      textTheme: _buildTextTheme(),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: const BorderSide(color: primaryColor, width: 1.5),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: errorColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: errorColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        labelStyle: const TextStyle(color: onSurfaceVariant),
        hintStyle: const TextStyle(color: Color(0xFF9E9E9E), fontSize: 15),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        color: surfaceColor,
        clipBehavior: Clip.antiAlias,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surfaceColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        showDragHandle: true,
        dragHandleColor: onSurfaceVariant.withValues(alpha: 0.3),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentTextStyle: const TextStyle(fontSize: 14),
      ),
      dividerTheme: DividerThemeData(
        color: const Color(0xFFD4D4D4).withValues(alpha: 0.5),
        thickness: 1,
        space: 0,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  /// Typography: [Poppins] for English, [Cairo] for Arabic (`languageCode == ar`).
  static ThemeData lightThemeForLocale(Locale locale) {
    final base = lightTheme;
    final isArabic = locale.languageCode == 'ar';

    final textTheme = isArabic
        ? GoogleFonts.cairoTextTheme(base.textTheme)
        : GoogleFonts.poppinsTextTheme(base.textTheme);
    final primaryTextTheme = isArabic
        ? GoogleFonts.cairoTextTheme(base.primaryTextTheme)
        : GoogleFonts.poppinsTextTheme(base.primaryTextTheme);

    TextStyle appFont(TextStyle baseStyle) =>
        (isArabic ? GoogleFonts.cairo() : GoogleFonts.poppins()).merge(baseStyle);

    return base.copyWith(
      textTheme: textTheme,
      primaryTextTheme: primaryTextTheme,
      appBarTheme: base.appBarTheme.copyWith(
        titleTextStyle: appFont(
          const TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
          textStyle: appFont(
            const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
            ),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: appFont(
            const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
            ),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: const BorderSide(color: primaryColor, width: 1.5),
          textStyle: appFont(
            const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
            ),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          textStyle: appFont(
            const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        labelStyle: appFont(
          const TextStyle(color: onSurfaceVariant),
        ),
        hintStyle: appFont(
          const TextStyle(color: Color(0xFF9E9E9E), fontSize: 15),
        ),
        helperStyle: appFont(
          const TextStyle(color: onSurfaceVariant),
        ),
        errorStyle: appFont(
          TextStyle(color: base.colorScheme.error, fontSize: 12),
        ),
      ),
      snackBarTheme: base.snackBarTheme.copyWith(
        contentTextStyle: appFont(
          const TextStyle(fontSize: 14),
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme() {
    const base = TextStyle(
      fontFamily: null,
      color: Color(0xFF1A1A1A),
      letterSpacing: -0.2,
    );
    return TextTheme(
      displayLarge: base.copyWith(fontSize: 32, fontWeight: FontWeight.w700),
      displayMedium: base.copyWith(fontSize: 28, fontWeight: FontWeight.w700),
      displaySmall: base.copyWith(fontSize: 24, fontWeight: FontWeight.w600),
      headlineLarge: base.copyWith(fontSize: 22, fontWeight: FontWeight.w600),
      headlineMedium: base.copyWith(fontSize: 20, fontWeight: FontWeight.w600),
      headlineSmall: base.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
      titleLarge: base.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
      titleMedium: base.copyWith(fontSize: 16, fontWeight: FontWeight.w500),
      titleSmall: base.copyWith(fontSize: 15, fontWeight: FontWeight.w500),
      bodyLarge: base.copyWith(fontSize: 16, fontWeight: FontWeight.w400),
      bodyMedium: base.copyWith(fontSize: 15, fontWeight: FontWeight.w400),
      bodySmall: base.copyWith(fontSize: 14, fontWeight: FontWeight.w400),
      labelLarge: base.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
      labelMedium: base.copyWith(fontSize: 14, fontWeight: FontWeight.w500),
      labelSmall: base.copyWith(fontSize: 12, fontWeight: FontWeight.w500),
    );
  }
}
