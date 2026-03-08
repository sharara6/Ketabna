import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Avatar that shows a premium badge (gold crown) overlay when [isPremium] is true.
/// Use for profile pictures so other users can see at a glance that the user is premium.
class PremiumAvatar extends StatelessWidget {
  const PremiumAvatar({
    super.key,
    this.photoUrl,
    required this.radius,
    this.isPremium = false,
    this.backgroundColor,
  });

  final String? photoUrl;
  final double radius;
  final bool isPremium;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = backgroundColor ?? theme.colorScheme.primaryContainer;
    final badgeSize = radius * 0.45;
    final iconSize = radius * 0.5;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: radius,
          backgroundColor: bg,
          backgroundImage: photoUrl != null && photoUrl!.isNotEmpty
              ? CachedNetworkImageProvider(photoUrl!)
              : null,
          child: photoUrl == null || photoUrl!.isEmpty
              ? Icon(
                  Icons.person,
                  size: radius * 1.0,
                  color: theme.colorScheme.onPrimaryContainer,
                )
              : null,
        ),
        if (isPremium)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: badgeSize * 2,
              height: badgeSize * 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.tertiary,
                border: Border.all(
                  color: theme.colorScheme.surface,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: theme.colorScheme.tertiary.withValues(alpha: 0.5),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Icon(
                Icons.workspace_premium,
                size: iconSize,
                color: theme.colorScheme.onTertiary,
              ),
            ),
          ),
      ],
    );
  }
}
