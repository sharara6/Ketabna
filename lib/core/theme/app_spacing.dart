import 'package:flutter/material.dart';

/// Shared spacing, radius, and animation constants for consistent design.
abstract class AppSpacing {
  // ── Spacing scale ──
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;

  /// Standard 24px left/right inset for screen content ([xl]).
  static const double screenHorizontal = xl;

  /// Common outer padding: 24 horizontal, 16 vertical (replaces older `all(16)` pages).
  static const EdgeInsets screenPage = EdgeInsets.fromLTRB(
    screenHorizontal,
    16,
    screenHorizontal,
    16,
  );

  // ── Padding helpers ──
  static const EdgeInsets screenPadding = EdgeInsets.all(xl);
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets chipPadding = EdgeInsets.symmetric(horizontal: md, vertical: sm);

  // ── Radius scale ──
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 20;
  static const double radiusXxl = 24;

  static BorderRadius borderRadiusSm = BorderRadius.circular(radiusSm);
  static BorderRadius borderRadiusMd = BorderRadius.circular(radiusMd);
  static BorderRadius borderRadiusLg = BorderRadius.circular(radiusLg);
  static BorderRadius borderRadiusXl = BorderRadius.circular(radiusXl);
  static BorderRadius borderRadiusXxl = BorderRadius.circular(radiusXxl);

  // ── Animation durations ──
  static const Duration durationFast = Duration(milliseconds: 200);
  static const Duration durationMedium = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 500);

  // ── Curves ──
  static const Curve curveDefault = Curves.easeOutCubic;
  static const Curve curveEnter = Curves.easeOutQuart;
  static const Curve curveExit = Curves.easeInCubic;
}
