import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/core/router/notification_navigation.dart';
import 'package:ketabna/features/notifications/domain/models/notification_model.dart';
import 'package:ketabna/features/notifications/presentation/providers/notifications_provider.dart';

/// Indexes unread notifications so list rows can show highlight + dot.
class NotificationHighlightIndex {
  const NotificationHighlightIndex({
    required this.swapRequestIds,
    required this.conversationIds,
    required this.clubIds,
  });

  final Set<String> swapRequestIds;
  final Set<String> conversationIds;
  final Set<String> clubIds;

  static const empty = NotificationHighlightIndex(
    swapRequestIds: {},
    conversationIds: {},
    clubIds: {},
  );

  bool hasSwapRequest(String id) => swapRequestIds.contains(id);
  bool hasConversation(String id) => conversationIds.contains(id);
  bool hasClub(String id) => clubIds.contains(id);

  bool get hasAny =>
      swapRequestIds.isNotEmpty ||
      conversationIds.isNotEmpty ||
      clubIds.isNotEmpty;
}

final notificationHighlightIndexProvider =
    Provider<NotificationHighlightIndex>((ref) {
  final notifications =
      ref.watch(notificationsStreamProvider).valueOrNull ?? [];
  final swapIds = <String>{};
  final convIds = <String>{};
  final clubIds = <String>{};

  for (final n in notifications.where((n) => !n.isRead)) {
    final data = normalizeNotificationData(n.data);
    switch (n.type) {
      case AppNotificationType.swapRequest:
      case AppNotificationType.swapAccepted:
      case AppNotificationType.swapDeclined:
      case AppNotificationType.swapCompleted:
        final id = _readId(data, 'requestId');
        if (id != null) swapIds.add(id);
      case AppNotificationType.newMessage:
        final id = _readId(data, 'conversationId');
        if (id != null) convIds.add(id);
      case AppNotificationType.newDiscussion:
      case AppNotificationType.newReply:
      case AppNotificationType.clubSuggestion:
        final id = _readId(data, 'clubId');
        if (id != null) clubIds.add(id);
      case AppNotificationType.bookSuggestion:
        break;
    }
  }

  return NotificationHighlightIndex(
    swapRequestIds: swapIds,
    conversationIds: convIds,
    clubIds: clubIds,
  );
});

int _countUnread(Iterable<AppNotification> list, bool Function(AppNotification) test) {
  return list.where((n) => !n.isRead && test(n)).length;
}

/// Unread swap-related notifications (Requests tab dot).
final unreadSwapNotificationCountProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsStreamProvider).valueOrNull ?? [];
  return _countUnread(
    list,
    (n) =>
        n.type == AppNotificationType.swapRequest ||
        n.type == AppNotificationType.swapAccepted ||
        n.type == AppNotificationType.swapDeclined ||
        n.type == AppNotificationType.swapCompleted,
  );
});

/// Unread club-related notifications (Clubs tab dot).
final unreadClubNotificationCountProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsStreamProvider).valueOrNull ?? [];
  return _countUnread(
    list,
    (n) =>
        n.type == AppNotificationType.newDiscussion ||
        n.type == AppNotificationType.newReply ||
        n.type == AppNotificationType.clubSuggestion,
  );
});

/// Unread message notifications (Messages icon; complements live chat unread).
final unreadMessageNotificationCountProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsStreamProvider).valueOrNull ?? [];
  return _countUnread(list, (n) => n.type == AppNotificationType.newMessage);
});

String? _readId(Map<String, dynamic> data, String key) {
  final value = data[key];
  if (value == null) return null;
  final text = value is String ? value : value.toString();
  return text.isEmpty ? null : text;
}
