/// App logo and other brand imagery (paths match [pubspec.yaml] `flutter.assets`).
///
/// Use [logoRaster]: the committed `logo.svg` embeds a PNG that `flutter_svg` does not
/// paint reliably on device; the extracted [logo.png] is used for UI.
abstract final class AppBrandAssets {
  static const String logoRaster = 'android/app/assets/logo.png';
}
