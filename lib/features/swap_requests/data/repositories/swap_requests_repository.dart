import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/features/notifications/data/repositories/notifications_repository.dart';
import 'package:ketabna/features/swap_requests/domain/models/swap_request_model.dart';

class SwapRequestsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationsRepository _notifications = NotificationsRepository(
    FirebaseFirestore.instance,
  );

  static const String _collection = 'swapRequests';

  /// Number of active (pending) swap requests where [requesterId] is the requester.
  Future<int> countActiveByRequester(String requesterId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('requesterId', isEqualTo: requesterId)
          .where('status', isEqualTo: 'pending')
          .get();
      return snapshot.docs.length;
    } catch (e) {
      debugPrint('SwapRequestsRepository.countActiveByRequester: $e');
      return 0;
    }
  }

  /// Number of new swap requests created by [requesterId] in the current month.
  Future<int> countNewRequestsThisMonthByRequester(String requesterId) async {
    try {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final snapshot = await _firestore
          .collection(_collection)
          .where('requesterId', isEqualTo: requesterId)
          .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
          .get();
      return snapshot.docs.length;
    } catch (e) {
      debugPrint('SwapRequestsRepository.countNewRequestsThisMonthByRequester: $e');
      return 0;
    }
  }

  /// Creates a new swap request. Caller must enforce premium limits for free users.
  /// Returns the created request id.
  Future<String> createSwapRequest(SwapRequestModel request) async {
    try {
      final docRef = _firestore.collection(_collection).doc();
      final data = request.toMap();
      data['id'] = docRef.id;
      await docRef.set(data);

      // Notify the book owner
      unawaited(_notifications.notifySwapRequest(
        recipientId: request.ownerId,
        senderName: request.requesterName,
        senderPhotoURL: request.requesterPhoto,
        requestId: docRef.id,
        bookTitle: request.requestedBookTitle,
      ));

      return docRef.id;
    } catch (e) {
      debugPrint('SwapRequestsRepository.createSwapRequest: $e');
      throw Exception('Failed to send swap request: $e');
    }
  }

  /// Checks if a free user can send a new swap request (active limit + monthly limit).
  Future<bool> canFreeUserSendRequest(String requesterId) async {
    final active = await countActiveByRequester(requesterId);
    final monthly = await countNewRequestsThisMonthByRequester(requesterId);
    return active < AppConstants.freeUserActiveSwapRequestLimit &&
        monthly < AppConstants.freeUserNewRequestsPerMonth;
  }

  /// Single swap request document stream (for detail screen).
  ///
  /// Call only when [AuthStateProvider] has finished loading and the user is signed in
  /// (see [swapRequestProvider]); avoids subscribing before `request.auth` is available.
  Stream<SwapRequestModel?> streamSwapRequest(String requestId) {
    if (requestId.isEmpty) return Stream.value(null);
    return _firestore.collection(_collection).doc(requestId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return SwapRequestModel.fromMap({...doc.data()!, 'id': doc.id});
    });
  }

  /// Stream of requests where [ownerId] is the owner (received by current user).
  Stream<List<SwapRequestModel>> streamReceivedRequests(String ownerId) {
    return _firestore
        .collection(_collection)
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => SwapRequestModel.fromMap({
                  ...doc.data(),
                  'id': doc.id,
                }))
            .toList());
  }

  /// Stream of requests where [requesterId] is the requester (sent by current user).
  Stream<List<SwapRequestModel>> streamSentRequests(String requesterId) {
    return _firestore
        .collection(_collection)
        .where('requesterId', isEqualTo: requesterId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => SwapRequestModel.fromMap({
                  ...doc.data(),
                  'id': doc.id,
                }))
            .toList());
  }

  /// Count of pending requests where [ownerId] is the owner (for badge).
  Stream<int> streamPendingReceivedCount(String ownerId) {
    return _firestore
        .collection(_collection)
        .where('ownerId', isEqualTo: ownerId)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snap) => snap.docs.length);
  }

  /// Links a chat conversation to a pending swap request (requester opened chat).
  Future<void> linkConversation({
    required String requestId,
    required String conversationId,
  }) async {
    try {
      await _firestore.collection(_collection).doc(requestId).update({
        'conversationId': conversationId,
      });
    } catch (e) {
      debugPrint('SwapRequestsRepository.linkConversation: $e');
    }
  }

  /// Mark request as accepted, set conversationId and respondedAt.
  Future<void> acceptRequest({
    required String requestId,
    required String conversationId,
    String? requesterId,
    String? ownerName,
    String? ownerPhotoURL,
    String? bookTitle,
  }) async {
    try {
      await _firestore.collection(_collection).doc(requestId).update({
        'status': 'accepted',
        'conversationId': conversationId,
        'respondedAt': FieldValue.serverTimestamp(),
      });

      if (requesterId != null && ownerName != null) {
        unawaited(_notifications.notifySwapAccepted(
          recipientId: requesterId,
          ownerName: ownerName,
          ownerPhotoURL: ownerPhotoURL,
          requestId: requestId,
          conversationId: conversationId,
          bookTitle: bookTitle ?? '',
        ));
      }
    } catch (e) {
      debugPrint('SwapRequestsRepository.acceptRequest: $e');
      rethrow;
    }
  }

  /// Cancels an accepted swap request. Either participant can cancel.
  /// Marks the request as cancelled; books stay available.
  Future<void> cancelSwap({required String requestId}) async {
    try {
      await _firestore.collection(_collection).doc(requestId).update({
        'status': 'cancelled',
        'respondedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('SwapRequestsRepository.cancelSwap: $e');
      rethrow;
    }
  }

  /// Mark request as declined with optional reason.
  Future<void> declineRequest({
    required String requestId,
    String? declineReason,
    String? requesterId,
    String? ownerName,
    String? ownerPhotoURL,
    String? bookTitle,
  }) async {
    try {
      await _firestore.collection(_collection).doc(requestId).update({
        'status': 'declined',
        if (declineReason != null && declineReason.isNotEmpty) 'declineReason': declineReason,
        'respondedAt': FieldValue.serverTimestamp(),
      });

      if (requesterId != null && ownerName != null) {
        unawaited(_notifications.notifySwapDeclined(
          recipientId: requesterId,
          ownerName: ownerName,
          ownerPhotoURL: ownerPhotoURL,
          requestId: requestId,
          bookTitle: bookTitle ?? '',
        ));
      }
    } catch (e) {
      debugPrint('SwapRequestsRepository.declineRequest: $e');
      rethrow;
    }
  }

  /// Returns the conversationId of an accepted swap request between [uid1] and [uid2], if any.
  Future<String?> findAcceptedConversationIdBetween(String uid1, String uid2) async {
    try {
      // Requester uid1, owner uid2
      final q1 = await _firestore
          .collection(_collection)
          .where('requesterId', isEqualTo: uid1)
          .where('ownerId', isEqualTo: uid2)
          .where('status', isEqualTo: 'accepted')
          .limit(1)
          .get();
      for (final doc in q1.docs) {
        final cid = doc.data()['conversationId'] as String?;
        if (cid != null && cid.isNotEmpty) return cid;
      }
      // Requester uid2, owner uid1
      final q2 = await _firestore
          .collection(_collection)
          .where('requesterId', isEqualTo: uid2)
          .where('ownerId', isEqualTo: uid1)
          .where('status', isEqualTo: 'accepted')
          .limit(1)
          .get();
      for (final doc in q2.docs) {
        final cid = doc.data()['conversationId'] as String?;
        if (cid != null && cid.isNotEmpty) return cid;
      }
      return null;
    } catch (e) {
      debugPrint('SwapRequestsRepository.findAcceptedConversationIdBetween: $e');
      return null;
    }
  }

  /// Stream the swap request linked to this conversation (if any). At most one.
  Stream<SwapRequestModel?> streamSwapRequestByConversationId(String conversationId) {
    if (conversationId.isEmpty) return Stream.value(null);
    return _firestore
        .collection(_collection)
        .where('conversationId', isEqualTo: conversationId)
        .limit(1)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return null;
      final doc = snap.docs.first;
      return SwapRequestModel.fromMap({...doc.data(), 'id': doc.id});
    });
  }

  /// Current user confirms they completed the swap in person. When BOTH requester and owner
  /// have confirmed, marks request completed, marks both books as swapped, increments swapsCount for both users.
  /// Returns true if the swap was fully completed (both confirmed) as a result of this call.
  Future<bool> confirmCompletionByUser({
    required String requestId,
    required String userId,
  }) async {
    try {
      var didComplete = false;
      await _firestore.runTransaction((tx) async {
        final docRef = _firestore.collection(_collection).doc(requestId);
        final docSnap = await tx.get(docRef);
        if (!docSnap.exists || docSnap.data() == null) {
          throw Exception('Swap request not found');
        }
        final data = docSnap.data()!;
        final status = data['status'] as String?;
        if (status != 'accepted') {
          throw Exception('Request is not accepted');
        }
        final requesterId = data['requesterId'] as String? ?? '';
        final ownerId = data['ownerId'] as String? ?? '';
        bool completedByRequester = data['completedByRequester'] == true;
        bool completedByOwner = data['completedByOwner'] == true;

        if (userId == requesterId) {
          completedByRequester = true;
        } else if (userId == ownerId) {
          completedByOwner = true;
        } else {
          throw Exception('Not a participant in this swap');
        }

        tx.update(docRef, {
          'completedByRequester': completedByRequester,
          'completedByOwner': completedByOwner,
        });

        if (completedByRequester && completedByOwner) {
          didComplete = true;
          final requestedBookId = data['requestedBookId'] as String? ?? '';
          final requestedBookTitle = data['requestedBookTitle'] as String? ?? '';
          final offeredBookId = data['offeredBookId'] as String? ?? '';
          final now = FieldValue.serverTimestamp();

          tx.update(docRef, {
            'status': 'completed',
            'completedAt': now,
          });

          final booksRef = _firestore.collection('books');
          if (requestedBookId.isNotEmpty) {
            tx.update(booksRef.doc(requestedBookId), {
              'isAvailable': false,
              'swappedAt': now,
            });
          }
          if (offeredBookId.isNotEmpty) {
            tx.update(booksRef.doc(offeredBookId), {
              'isAvailable': false,
              'swappedAt': now,
            });
          }

          final usersRef = _firestore.collection('users');
          tx.update(usersRef.doc(requesterId), {'swapsCount': FieldValue.increment(1)});
          tx.update(usersRef.doc(ownerId), {'swapsCount': FieldValue.increment(1)});

          // Notify the other participant
          final otherUserId = userId == requesterId ? ownerId : requesterId;
          final currentUserName = userId == requesterId
              ? (data['requesterName'] as String? ?? '')
              : (data['ownerName'] as String? ?? '');
          final currentUserPhoto = userId == requesterId
              ? (data['requesterPhoto'] as String?)
              : (data['ownerPhoto'] as String?);
          unawaited(_notifications.notifySwapCompleted(
            recipientId: otherUserId,
            otherName: currentUserName,
            otherPhotoURL: currentUserPhoto,
            requestId: requestId,
            bookTitle: requestedBookTitle,
          ));
        }
      });
      return didComplete;
    } catch (e) {
      debugPrint('SwapRequestsRepository.confirmCompletionByUser: $e');
      rethrow;
    }
  }
}
