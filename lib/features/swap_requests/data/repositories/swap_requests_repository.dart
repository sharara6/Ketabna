import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/features/swap_requests/domain/models/swap_request_model.dart';

class SwapRequestsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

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

  /// Mark request as accepted, set conversationId and respondedAt.
  Future<void> acceptRequest({
    required String requestId,
    required String conversationId,
  }) async {
    try {
      await _firestore.collection(_collection).doc(requestId).update({
        'status': 'accepted',
        'conversationId': conversationId,
        'respondedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('SwapRequestsRepository.acceptRequest: $e');
      rethrow;
    }
  }

  /// Mark request as declined with optional reason.
  Future<void> declineRequest({
    required String requestId,
    String? declineReason,
  }) async {
    try {
      await _firestore.collection(_collection).doc(requestId).update({
        'status': 'declined',
        if (declineReason != null && declineReason.isNotEmpty) 'declineReason': declineReason,
        'respondedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('SwapRequestsRepository.declineRequest: $e');
      rethrow;
    }
  }
}
