import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/notifications/data/repositories/notifications_repository.dart';
import 'package:ketabna/features/notifications/domain/models/notification_model.dart';

/// Real-time stream of all notifications for the current user.
final notificationsStreamProvider = StreamProvider<List<AppNotification>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  final repo = ref.watch(notificationsRepositoryProvider);
  return repo.streamNotifications(user.uid);
});

/// Unread count derived from [notificationsStreamProvider] (same Firestore query).
final unreadNotificationsCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsStreamProvider).maybeWhen(
        data: (list) => list.where((n) => !n.isRead).length,
        orElse: () => 0,
      );
});

/// In-app notification toast state — set by NotificationService when a push
/// arrives while the app is in the foreground.
class NotificationToastNotifier extends StateNotifier<AppNotification?> {
  NotificationToastNotifier() : super(null);

  void show(AppNotification notification) => state = notification;
  void dismiss() => state = null;
}

final notificationToastProvider =
    StateNotifierProvider<NotificationToastNotifier, AppNotification?>(
  (ref) => NotificationToastNotifier(),
);
