import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/features/notifications/domain/models/notification_model.dart';

/// Pending tap from a push notification (no [BuildContext] when received).
class PendingNotificationRoute {
  const PendingNotificationRoute(this.type, this.data);
  final AppNotificationType type;
  final Map<String, dynamic> data;
}

class PendingNotificationRouteNotifier
    extends StateNotifier<PendingNotificationRoute?> {
  PendingNotificationRouteNotifier() : super(null);

  void setPending(AppNotificationType type, Map<String, dynamic> data) {
    state = PendingNotificationRoute(type, data);
  }

  PendingNotificationRoute? take() {
    final value = state;
    state = null;
    return value;
  }
}

final pendingNotificationRouteProvider =
    StateNotifierProvider<PendingNotificationRouteNotifier,
        PendingNotificationRoute?>(
  (ref) => PendingNotificationRouteNotifier(),
);

/// Merges Firestore nested `data` with top-level FCM fields.
Map<String, dynamic> normalizeNotificationData(Map<String, dynamic> raw) {
  final merged = Map<String, dynamic>.from(raw);
  final nested = raw['data'];
  if (nested is Map) {
    for (final entry in nested.entries) {
      merged[entry.key.toString()] = entry.value;
    }
  }
  return merged;
}

String? _readString(Map<String, dynamic> data, String key) {
  final value = data[key];
  if (value == null) return null;
  final text = value is String ? value : value.toString();
  return text.isEmpty ? null : text;
}

/// Resolves the destination path for this notification, or `null` if unknown.
String? notificationDestinationPath({
  required AppNotificationType type,
  required Map<String, dynamic> data,
}) {
  final d = normalizeNotificationData(data);

  switch (type) {
    case AppNotificationType.bookSuggestion:
      final bookId = _readString(d, 'bookId');
      if (bookId != null) return AppRoutes.bookDetail(bookId);
      return AppRoutes.home;

    case AppNotificationType.clubSuggestion:
      final clubId = _readString(d, 'clubId');
      if (clubId != null) return AppRoutes.clubDetail(clubId);
      return AppRoutes.clubs;

    case AppNotificationType.swapAccepted:
      final conversationId = _readString(d, 'conversationId');
      if (conversationId != null) return AppRoutes.chat(conversationId);
      final acceptedRequestId = _readString(d, 'requestId');
      if (acceptedRequestId != null) {
        return AppRoutes.swapRequestDetail(acceptedRequestId);
      }
      return AppRoutes.requests;

    case AppNotificationType.swapRequest:
    case AppNotificationType.swapDeclined:
    case AppNotificationType.swapCompleted:
      final requestId = _readString(d, 'requestId');
      if (requestId != null) return AppRoutes.swapRequestDetail(requestId);
      return AppRoutes.requests;

    case AppNotificationType.newMessage:
      final conversationId = _readString(d, 'conversationId');
      if (conversationId != null) return AppRoutes.chat(conversationId);
      return AppRoutes.conversations;

    case AppNotificationType.newDiscussion:
    case AppNotificationType.newReply:
      final clubId = _readString(d, 'clubId');
      final discussionId = _readString(d, 'discussionId');
      if (clubId != null && discussionId != null) {
        return AppRoutes.discussionThread(clubId, discussionId);
      }
      if (clubId != null) return AppRoutes.clubDetail(clubId);
      return AppRoutes.clubs;
  }
}

/// Navigates via [GoRouter] (e.g. after a push-notification tap).
bool navigateWithGoRouter(
  GoRouter router, {
  required AppNotificationType type,
  required Map<String, dynamic> data,
}) {
  final path = notificationDestinationPath(type: type, data: data);
  if (path == null) return false;
  router.push(path);
  return true;
}

/// Navigates to the screen for this notification. Returns `true` if a route was opened.
bool navigateForNotification(
  BuildContext context, {
  required AppNotificationType type,
  required Map<String, dynamic> data,
}) {
  final path = notificationDestinationPath(type: type, data: data);
  if (path == null) return false;
  context.push(path);
  return true;
}

bool navigateForAppNotification(BuildContext context, AppNotification notification) {
  return navigateForNotification(
    context,
    type: notification.type,
    data: notification.data,
  );
}

bool navigateAppNotificationWithGoRouter(
  GoRouter router,
  AppNotification notification,
) {
  return navigateWithGoRouter(
    router,
    type: notification.type,
    data: notification.data,
  );
}

/// Consumes [pendingNotificationRouteProvider] after push-notification taps.
class NotificationNavigationListener extends ConsumerWidget {
  const NotificationNavigationListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<PendingNotificationRoute?>(pendingNotificationRouteProvider,
        (previous, next) {
      if (next == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        final pending =
            ref.read(pendingNotificationRouteProvider.notifier).take();
        if (pending == null) return;
        final router = GoRouter.of(context);
        navigateWithGoRouter(
          router,
          type: pending.type,
          data: pending.data,
        );
      });
    });
    return child;
  }
}
