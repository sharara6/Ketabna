import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/notifications/domain/models/notification_model.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>((ref) {
  return NotificationsRepository(FirebaseFirestore.instance);
});

/// Manages the `notifications` Firestore collection.
///
/// Push delivery is handled by a Cloud Function that listens to new documents
/// in this collection and calls FCM with the recipient's stored `fcmToken`.
///
/// Example Cloud Function (deploy separately):
/// ```js
/// exports.sendPushOnNotification = functions.firestore
///   .document('notifications/{id}')
///   .onCreate(async (snap) => {
///     const n = snap.data();
///     const userSnap = await admin.firestore().collection('users').doc(n.userId).get();
///     const token = userSnap.data()?.fcmToken;
///     if (!token) return;
///     await admin.messaging().send({
///       token,
///       notification: { title: n.title, body: n.body },
///       data: { type: n.type, ...Object.fromEntries(
///         Object.entries(n.data).map(([k, v]) => [k, String(v)])
///       )},
///       android: { notification: { channelId: 'ketabna_general' } },
///     });
///   });
/// ```
class NotificationsRepository {
  final FirebaseFirestore _firestore;
  static const String _collection = 'notifications';

  const NotificationsRepository(this._firestore);

  // ─── Reads ──────────────────────────────────────────────────────────────────

  /// Stream notifications for [userId], newest first.
  ///
  /// Uses a single-field `userId` filter (no composite index required). Sorting
  /// and the 50-item cap are applied client-side.
  Stream<List<AppNotification>> streamNotifications(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(_parseAndSortNotifications);
  }

  static List<AppNotification> _parseAndSortNotifications(
    QuerySnapshot<Map<String, dynamic>> snap,
  ) {
    final list = snap.docs
        .map((doc) => AppNotification.fromMap({...doc.data(), 'id': doc.id}))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (list.length <= 50) return list;
    return list.sublist(0, 50);
  }

  // ─── Writes ─────────────────────────────────────────────────────────────────

  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(notificationId)
          .update({'isRead': true});
    } catch (e) {
      debugPrint('NotificationsRepository.markAsRead: $e');
    }
  }

  Future<void> markAllAsRead(String userId) async {
    try {
      final snap = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .get();
      final batch = _firestore.batch();
      for (final doc in snap.docs) {
        if (doc.data()['isRead'] == true) continue;
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      debugPrint('NotificationsRepository.markAllAsRead: $e');
    }
  }

  Future<void> _create({
    required String userId,
    required AppNotificationType type,
    required String title,
    required String body,
    required Map<String, dynamic> data,
    String? senderName,
    String? senderPhotoURL,
  }) async {
    try {
      final docRef = _firestore.collection(_collection).doc();
      final notification = AppNotification(
        id: docRef.id,
        userId: userId,
        type: type,
        title: title,
        body: body,
        data: data,
        isRead: false,
        createdAt: DateTime.now(),
        senderName: senderName,
        senderPhotoURL: senderPhotoURL,
      );
      await docRef.set(notification.toMap());
    } catch (e) {
      // Notifications are non-critical; log but don't rethrow.
      debugPrint('NotificationsRepository._create: $e');
    }
  }

  // ─── Event helpers ───────────────────────────────────────────────────────────

  /// Notifies book owner that [senderName] wants to swap for their [bookTitle].
  Future<void> notifySwapRequest({
    required String recipientId,
    required String senderName,
    String? senderPhotoURL,
    required String requestId,
    required String bookTitle,
  }) =>
      _create(
        userId: recipientId,
        type: AppNotificationType.swapRequest,
        title: 'New swap request',
        body: '$senderName wants to swap for your "$bookTitle"',
        data: {'requestId': requestId},
        senderName: senderName,
        senderPhotoURL: senderPhotoURL,
      );

  /// Notifies requester that their swap request for [bookTitle] was accepted.
  Future<void> notifySwapAccepted({
    required String recipientId,
    required String ownerName,
    String? ownerPhotoURL,
    required String requestId,
    required String conversationId,
    required String bookTitle,
  }) =>
      _create(
        userId: recipientId,
        type: AppNotificationType.swapAccepted,
        title: 'Swap accepted! 🎉',
        body: '$ownerName accepted your request for "$bookTitle"',
        data: {'requestId': requestId, 'conversationId': conversationId},
        senderName: ownerName,
        senderPhotoURL: ownerPhotoURL,
      );

  /// Notifies requester that their swap request was declined.
  Future<void> notifySwapDeclined({
    required String recipientId,
    required String ownerName,
    String? ownerPhotoURL,
    required String requestId,
    required String bookTitle,
  }) =>
      _create(
        userId: recipientId,
        type: AppNotificationType.swapDeclined,
        title: 'Swap request declined',
        body: '$ownerName declined your request for "$bookTitle"',
        data: {'requestId': requestId},
        senderName: ownerName,
        senderPhotoURL: ownerPhotoURL,
      );

  /// Notifies the other participant that the swap was completed.
  Future<void> notifySwapCompleted({
    required String recipientId,
    required String otherName,
    String? otherPhotoURL,
    required String requestId,
    required String bookTitle,
  }) =>
      _create(
        userId: recipientId,
        type: AppNotificationType.swapCompleted,
        title: 'Swap completed! ✅',
        body: 'Your swap of "$bookTitle" with $otherName is complete.',
        data: {'requestId': requestId},
        senderName: otherName,
        senderPhotoURL: otherPhotoURL,
      );

  /// Notifies [recipientId] that [senderName] sent a new message.
  Future<void> notifyNewMessage({
    required String recipientId,
    required String senderName,
    String? senderPhotoURL,
    required String conversationId,
    required String messagePreview,
  }) =>
      _create(
        userId: recipientId,
        type: AppNotificationType.newMessage,
        title: senderName,
        body: messagePreview.length > 80
            ? '${messagePreview.substring(0, 80)}…'
            : messagePreview,
        data: {'conversationId': conversationId},
        senderName: senderName,
        senderPhotoURL: senderPhotoURL,
      );

  /// Notifies each club member (except author) of a new discussion.
  Future<void> notifyNewDiscussion({
    required List<String> memberIds,
    required String authorId,
    required String authorName,
    String? authorPhotoURL,
    required String clubId,
    required String clubName,
    required String discussionId,
    required String contentPreview,
  }) async {
    final recipients = memberIds.where((id) => id != authorId).toList();
    for (final recipientId in recipients) {
      await _create(
        userId: recipientId,
        type: AppNotificationType.newDiscussion,
        title: 'New discussion in $clubName',
        body: '$authorName: ${contentPreview.length > 80 ? '${contentPreview.substring(0, 80)}…' : contentPreview}',
        data: {'clubId': clubId, 'discussionId': discussionId},
        senderName: authorName,
        senderPhotoURL: authorPhotoURL,
      );
    }
  }

  /// Notifies the discussion author (and other repliers) of a new reply.
  Future<void> notifyNewReply({
    required String recipientId,
    required String authorId,
    required String authorName,
    String? authorPhotoURL,
    required String clubId,
    required String discussionId,
    required String contentPreview,
  }) =>
      _create(
        userId: recipientId,
        type: AppNotificationType.newReply,
        title: '$authorName replied',
        body: contentPreview.length > 80
            ? '${contentPreview.substring(0, 80)}…'
            : contentPreview,
        data: {'clubId': clubId, 'discussionId': discussionId},
        senderName: authorName,
        senderPhotoURL: authorPhotoURL,
      );

  /// Nearby book match (daily Cloud Function or manual trigger).
  ///
  /// Navigation payload includes only `bookId` — opens book detail on tap.
  Future<void> notifyBookSuggestion({
    required String recipientId,
    required String bookId,
    required String bookTitle,
    required String neighborhood,
  }) =>
      _create(
        userId: recipientId,
        type: AppNotificationType.bookSuggestion,
        title: '📚 New book near you!',
        body:
            '"$bookTitle" available in $neighborhood - matches your interests',
        data: {'bookId': bookId},
        senderName: 'Ketabna',
      );
}
