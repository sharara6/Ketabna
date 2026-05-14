/// App logo and other brand imagery (paths match [pubspec.yaml] `flutter.assets`).
abstract final class AppBrandAssets {
  static const String logoSvg = 'android/app/assets/logo.svg';

  /// [MainShellScreen] home app bar (start-aligned); matches phone auth header.
  static const double logoHeightShellHomeAppBar = 48;

  /// [HomeScreen] scaffold app bar when not inside the main shell.
  static const double logoHeightStandaloneHomeAppBar = 36;

  /// Centered logo on login / signup.
  static const double logoHeightAuthCentered = 56;
}
