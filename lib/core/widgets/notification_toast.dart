import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/core/router/notification_navigation.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/features/notifications/domain/models/notification_model.dart';
import 'package:ketabna/features/notifications/presentation/providers/notifications_provider.dart';

/// Wraps its [child] and shows an in-app overlay toast whenever
/// [notificationToastProvider] carries a notification.
class NotificationToastWrapper extends ConsumerStatefulWidget {
  const NotificationToastWrapper({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<NotificationToastWrapper> createState() =>
      _NotificationToastWrapperState();
}

class _NotificationToastWrapperState
    extends ConsumerState<NotificationToastWrapper>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppSpacing.durationMedium,
      reverseDuration: AppSpacing.durationFast,
    );
    _slideAnim = Tween<double>(begin: -80, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: AppSpacing.curveEnter),
    );
    _fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: AppSpacing.curveEnter,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  AppNotification? _current;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  void _show(AppNotification notification) async {
    _current = notification;
    await _controller.forward(from: 0);
    await Future.delayed(const Duration(seconds: 4));
    if (!mounted) return;
    await _controller.reverse();
    if (mounted) {
      ref.read(notificationToastProvider.notifier).dismiss();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(notificationToastProvider, (prev, next) {
      if (next != null && next != prev) {
        _show(next);
      }
    });

    final current = _current;

    return Stack(
      children: [
        widget.child,
        if (current != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) => Opacity(
                opacity: _fadeAnim.value,
                child: Transform.translate(
                  offset: Offset(0, _slideAnim.value),
                  child: child,
                ),
              ),
              child: _ToastCard(
                notification: current,
                onTap: () {
                  _controller.reverse();
                  ref.read(notificationToastProvider.notifier).dismiss();
                  navigateForAppNotification(context, current);
                },
                onDismiss: () {
                  _controller.reverse();
                  ref.read(notificationToastProvider.notifier).dismiss();
                },
              ),
            ),
          ),
      ],
    );
  }

}

class _ToastCard extends StatelessWidget {
  const _ToastCard({
    required this.notification,
    required this.onTap,
    required this.onDismiss,
  });

  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final topPad = MediaQuery.paddingOf(context).top;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          top: topPad > 0 ? 4 : 8,
          left: 12,
          right: 12,
        ),
        child: Material(
          borderRadius: BorderRadius.circular(14),
          color: theme.colorScheme.inverseSurface,
          elevation: 6,
          shadowColor: Colors.black38,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _avatar(theme),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          notification.title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onInverseSurface,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (notification.body.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            notification.body,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onInverseSurface
                                  .withValues(alpha: 0.8),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onDismiss,
                    icon: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: theme.colorScheme.onInverseSurface
                          .withValues(alpha: 0.6),
                    ),
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _avatar(ThemeData theme) {
    final photo = notification.senderPhotoURL;
    if (photo != null && photo.isNotEmpty) {
      return ClipOval(
        child: SizedBox(
          width: 36,
          height: 36,
          child: CachedNetworkImage(
            imageUrl: photo,
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => _iconBadge(theme),
          ),
        ),
      );
    }
    return _iconBadge(theme);
  }

  Widget _iconBadge(ThemeData theme) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.colorScheme.primaryContainer,
      ),
      child: Icon(
        _typeIcon,
        size: 18,
        color: theme.colorScheme.onPrimaryContainer,
      ),
    );
  }

  IconData get _typeIcon {
    switch (notification.type) {
      case AppNotificationType.swapRequest:
        return Icons.swap_horiz_rounded;
      case AppNotificationType.swapAccepted:
        return Icons.check_circle_outline_rounded;
      case AppNotificationType.swapDeclined:
        return Icons.cancel_outlined;
      case AppNotificationType.swapCompleted:
        return Icons.handshake_outlined;
      case AppNotificationType.newMessage:
        return Icons.chat_bubble_outline_rounded;
      case AppNotificationType.newDiscussion:
        return Icons.forum_outlined;
      case AppNotificationType.newReply:
        return Icons.reply_rounded;
      case AppNotificationType.bookSuggestion:
        return Icons.menu_book_rounded;
      case AppNotificationType.clubSuggestion:
        return Icons.groups_rounded;
    }
  }
}
