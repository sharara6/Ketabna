import 'package:flutter/material.dart';
import 'package:ketabna/core/theme/app_theme.dart';

/// Small red dot for unread / new-item indicators.
class UnreadDot extends StatelessWidget {
  const UnreadDot({
    super.key,
    this.size = 9,
    this.borderWidth = 2,
  });

  final double size;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.errorColor,
        border: Border.all(
          color: Theme.of(context).colorScheme.surface,
          width: borderWidth,
        ),
      ),
    );
  }
}

/// Wraps [child] with a left accent bar and subtle tint when [highlighted].
class UnreadHighlightWrapper extends StatelessWidget {
  const UnreadHighlightWrapper({
    super.key,
    required this.highlighted,
    required this.child,
    this.borderRadius = 16,
  });

  final bool highlighted;
  final Widget child;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    if (!highlighted) return child;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTheme.errorColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(borderRadius),
        border: const Border(
          left: BorderSide(color: AppTheme.errorColor, width: 3),
        ),
      ),
      child: child,
    );
  }
}

/// Icon with optional numeric badge or a dot-only indicator.
class NavIconWithUnreadIndicator extends StatelessWidget {
  const NavIconWithUnreadIndicator({
    super.key,
    required this.child,
    this.badgeCount = 0,
    this.showDot = false,
  });

  final Widget child;
  final int badgeCount;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    Widget icon = child;
    if (badgeCount > 0) {
      icon = Badge(
        label: Text(badgeCount > 9 ? '9+' : '$badgeCount'),
        isLabelVisible: true,
        backgroundColor: AppTheme.errorColor,
        child: icon,
      );
    } else if (showDot) {
      icon = Badge(
        isLabelVisible: false,
        backgroundColor: AppTheme.errorColor,
        smallSize: 8,
        child: icon,
      );
    }
    if (showDot && badgeCount > 0) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          icon,
          const Positioned(
            top: -2,
            right: -2,
            child: UnreadDot(size: 8, borderWidth: 1.5),
          ),
        ],
      );
    }
    return icon;
  }
}
