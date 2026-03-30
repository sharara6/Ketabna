import 'package:flutter/material.dart';
import 'package:ketabna/core/widgets/premium_avatar.dart';

/// Overlapping 28×28 avatars (radius 14): [backPhotoUrl] (you) behind, [frontPhotoUrl] (partner) on top.
class SwapPairAvatars extends StatelessWidget {
  const SwapPairAvatars({
    super.key,
    required this.frontPhotoUrl,
    required this.backPhotoUrl,
    required this.backgroundColor,
  });

  final String? frontPhotoUrl;
  final String? backPhotoUrl;
  final Color backgroundColor;

  static const double radius = 14;
  static const double _overlap = 9;

  @override
  Widget build(BuildContext context) {
    final ringColor = Theme.of(context).colorScheme.outlineVariant;
    final width = radius * 2 + (radius * 2 - _overlap);
    return SizedBox(
      width: width,
      height: radius * 2,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: PremiumAvatar(
              radius: radius,
              photoUrl: backPhotoUrl,
              backgroundColor: backgroundColor,
            ),
          ),
          Positioned(
            left: radius * 2 - _overlap,
            top: 0,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ringColor, width: 2),
              ),
              child: PremiumAvatar(
                radius: radius,
                photoUrl: frontPhotoUrl,
                backgroundColor: backgroundColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
