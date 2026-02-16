import 'package:flutter/material.dart';

/// Whether the current screen is displayed inside the main shell (bottom nav).
/// When true, screens should render body-only without their own Scaffold/AppBar.
class MainShellScope extends InheritedWidget {
  const MainShellScope({
    super.key,
    required this.inShell,
    required super.child,
  });

  final bool inShell;

  static MainShellScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MainShellScope>();
  }

  static bool isInShell(BuildContext context) =>
      maybeOf(context)?.inShell ?? false;

  @override
  bool updateShouldNotify(MainShellScope oldWidget) =>
      inShell != oldWidget.inShell;
}
