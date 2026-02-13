import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF1B4965);
  static const Color primaryLight = Color(0xFF5FA8D3);
  static const Color secondaryColor = Color(0xFFB5651D);
  static const Color secondaryLight = Color(0xFFE8C77B);
  static const Color backgroundColor = Color(0xFFF8F6F3);
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color errorColor = Color(0xFFC44536);
  static const Color successColor = Color(0xFF2D6A4F);
  static const Color onSurfaceVariant = Color(0xFF5C5C5C);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        primaryContainer: primaryLight.withValues(alpha: 0.2),
        secondary: secondaryColor,
        secondaryContainer: secondaryLight.withValues(alpha: 0.3),
        tertiary: successColor,
        tertiaryContainer: successColor.withValues(alpha: 0.15),
        error: errorColor,
        surface: surfaceColor,
        surfaceContainerHighest: backgroundColor,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onTertiary: Colors.white,
        onSurface: const Color(0xFF1A1A1A),
        onSurfaceVariant: onSurfaceVariant,
        outline: const Color(0xFFD4D4D4),
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: backgroundColor,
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
        elevation: 0.5,
        shadowColor: primaryColor.withValues(alpha: 0.08),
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
