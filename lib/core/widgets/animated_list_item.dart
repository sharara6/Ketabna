import 'package:flutter/material.dart';
import 'package:ketabna/core/theme/app_spacing.dart';

/// Wraps a child widget with a staggered fade+slide-up entrance animation.
/// Use inside ListView/GridView builders for smooth list entrance effects.
class AnimatedListItem extends StatefulWidget {
  final int index;
  final Widget child;

  /// Base delay before the first item starts animating.
  final Duration baseDelay;

  /// Stagger delay between consecutive items.
  final Duration staggerDelay;

  const AnimatedListItem({
    super.key,
    required this.index,
    required this.child,
    this.baseDelay = const Duration(milliseconds: 50),
    this.staggerDelay = const Duration(milliseconds: 50),
  });

  @override
  State<AnimatedListItem> createState() => _AnimatedListItemState();
}

class _AnimatedListItemState extends State<AnimatedListItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppSpacing.durationMedium,
    );

    final curve = CurvedAnimation(
      parent: _controller,
      curve: AppSpacing.curveEnter,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curve);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(curve);

    // Cap stagger so deep items don't wait too long
    final cappedIndex = widget.index.clamp(0, 12);
    final delay = widget.baseDelay + widget.staggerDelay * cappedIndex;

    Future.delayed(delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: widget.child,
      ),
    );
  }
}
