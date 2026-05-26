import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:ketabna/core/widgets/unread_indicator.dart';
import 'package:ketabna/features/notifications/domain/models/notification_model.dart';
import 'package:timeago/timeago.dart' as timeago;

class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUnread = !notification.isRead;

    return UnreadHighlightWrapper(
      highlighted: isUnread,
      borderRadius: 0,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _NotificationAvatar(
                      photoURL: notification.senderPhotoURL,
                      type: notification.type,
                    ),
                    if (isUnread)
                      const Positioned(
                        top: -1,
                        right: -1,
                        child: UnreadDot(size: 11, borderWidth: 2),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: isUnread
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 3),
                    Text(
                      notification.body,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeago.format(notification.createdAt),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.outlineVariant,
                        fontSize: 11,
                      ),
                    ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationAvatar extends StatelessWidget {
  const _NotificationAvatar({required this.photoURL, required this.type});

  final String? photoURL;
  final AppNotificationType type;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (bgColor, iconColor, icon) = _typeStyle(theme);

    return Stack(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.colorScheme.surfaceContainerHighest,
          ),
          child: photoURL != null && photoURL!.isNotEmpty
              ? ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: photoURL!,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _fallbackIcon(theme),
                  ),
                )
              : _fallbackIcon(theme),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: bgColor,
              border: Border.all(
                color: theme.colorScheme.surface,
                width: 1.5,
              ),
            ),
            child: Icon(icon, size: 10, color: iconColor),
          ),
        ),
      ],
    );
  }

  Widget _fallbackIcon(ThemeData theme) {
    return Icon(
      Icons.person_rounded,
      size: 22,
      color: theme.colorScheme.onSurfaceVariant,
    );
  }

  (Color, Color, IconData) _typeStyle(ThemeData theme) {
    switch (type) {
      case AppNotificationType.swapRequest:
        return (
          theme.colorScheme.primary,
          theme.colorScheme.onPrimary,
          Icons.swap_horiz_rounded,
        );
      case AppNotificationType.swapAccepted:
        return (
          Colors.green.shade600,
          Colors.white,
          Icons.check_circle_outline_rounded,
        );
      case AppNotificationType.swapDeclined:
        return (
          theme.colorScheme.error,
          theme.colorScheme.onError,
          Icons.cancel_outlined,
        );
      case AppNotificationType.swapCompleted:
        return (
          Colors.green.shade700,
          Colors.white,
          Icons.handshake_outlined,
        );
      case AppNotificationType.newMessage:
        return (
          theme.colorScheme.secondary,
          theme.colorScheme.onSecondary,
          Icons.chat_bubble_outline_rounded,
        );
      case AppNotificationType.newDiscussion:
        return (
          Colors.deepPurple,
          Colors.white,
          Icons.forum_outlined,
        );
      case AppNotificationType.newReply:
        return (
          Colors.indigo,
          Colors.white,
          Icons.reply_rounded,
        );
    }
  }
}
