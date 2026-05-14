/// Onboarding walkthrough images (paths match [pubspec.yaml] `flutter.assets`).
abstract final class AppOnboardingAssets {
  static const String slide1 = 'android/app/assets/1.png';
  static const String slide2 = 'android/app/assets/2.png';
  static const String slide3 = 'android/app/assets/3.png';

  /// Light mark on dark intro slides; file: `white-logo.png`.
  static const String whiteLogo = 'android/app/assets/white-logo.png';

  static const List<String> slides = [slide1, slide2, slide3];
}
