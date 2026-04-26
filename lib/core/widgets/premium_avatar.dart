import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// User photo only (no premium overlay). Use [PremiumBadgeInline] beside the name.
class PremiumAvatar extends StatelessWidget {
  const PremiumAvatar({
    super.key,
    this.photoUrl,
    required this.radius,
    this.backgroundColor,
  });

  final String? photoUrl;
  final double radius;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = backgroundColor ?? theme.colorScheme.primaryContainer;

    return CircleAvatar(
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
    );
  }
}

/// Premium crown beside a user’s name (not on the avatar).
class PremiumBadgeInline extends StatelessWidget {
  const PremiumBadgeInline({super.key, this.size = 16});

  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Icon(
      Icons.workspace_premium,
      size: size,
      color: theme.colorScheme.tertiary,
    );
  }
}
