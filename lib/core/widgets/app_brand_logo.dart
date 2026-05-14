import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ketabna/core/constants/app_brand_assets.dart';

/// SVG app mark at **native** colors (no [ColorFilter]).
///
/// Same usage as the home tab app bar in [MainShellScreen] when [height] is omitted.
class AppBrandLogo extends StatelessWidget {
  const AppBrandLogo({
    super.key,
    required this.semanticsLabel,
    this.height = AppBrandAssets.logoHeightShellHomeAppBar,
  });

  final String semanticsLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      child: SvgPicture.asset(
        AppBrandAssets.logoSvg,
        height: height,
        fit: BoxFit.contain,
      ),
    );
  }
}
