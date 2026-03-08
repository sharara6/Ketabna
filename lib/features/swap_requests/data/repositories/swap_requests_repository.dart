import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/swap_requests/domain/models/swap_request_model.dart';

const String _collection = 'swapRequests';

final swapRequestsRepositoryProvider = Provider<SwapRequestsRepository>((ref) {
  return SwapRequestsRepository(FirebaseFirestore.instance);
});

class SwapRequestsRepository {
  final FirebaseFirestore _firestore;

  SwapRequestsRepository(this._firestore);

  /// Create a new swap request (requester → owner, offering a book for the requested book).
  Future<String> createSwapRequest({
    required String requesterId,
    required String requesterName,
    String? requesterPhoto,
    required String ownerId,
    required String ownerName,
    String? ownerPhoto,
    required String requestedBookId,
    required String requestedBookTitle,
    String? requestedBookCover,
    required String offeredBookId,
    required String offeredBookTitle,
    String? offeredBookCover,
    String? message,
    double? distanceKm,
  }) async {
    try {
      final docRef = _firestore.collection(_collection).doc();
      final now = DateTime.now();
      final request = SwapRequestModel(
        id: docRef.id,
        status: SwapRequestStatus.pending,
        requesterId: requesterId,
        requesterName: requesterName,
        requesterPhoto: requesterPhoto,
        ownerId: ownerId,
        ownerName: ownerName,
        ownerPhoto: ownerPhoto,
        requestedBookId: requestedBookId,
        requestedBookTitle: requestedBookTitle,
        requestedBookCover: requestedBookCover,
        offeredBookId: offeredBookId,
        offeredBookTitle: offeredBookTitle,
        offeredBookCover: offeredBookCover,
        message: message,
        distanceKm: distanceKm,
        createdAt: now,
      );
      await docRef.set(request.toMap());
      return docRef.id;
    } catch (e) {
      debugPrint('SwapRequestsRepository.createSwapRequest: $e');
      rethrow;
    }
  }

  /// Stream requests where [userId] is the owner (received).
  Stream<List<SwapRequestModel>> streamReceivedRequests(String userId) {
    return _firestore
        .collection(_collection)
        .where('ownerId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => SwapRequestModel.fromMap({...d.data(), 'id': d.id}))
            .toList());
  }

  /// Stream requests where [userId] is the requester (sent).
  Stream<List<SwapRequestModel>> streamSentRequests(String userId) {
    return _firestore
        .collection(_collection)
        .where('requesterId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => SwapRequestModel.fromMap({...d.data(), 'id': d.id}))
            .toList());
  }

  /// Get a single request by id.
  Future<SwapRequestModel?> getRequest(String requestId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(requestId).get();
      if (!doc.exists) return null;
      return SwapRequestModel.fromMap({...doc.data()!, 'id': doc.id});
    } catch (e) {
      debugPrint('SwapRequestsRepository.getRequest: $e');
      return null;
    }
  }

  /// Owner accepts: set status, conversationId, respondedAt.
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

  /// Owner declines: set status, optional declineReason, respondedAt.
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

  /// Mark that current user has confirmed completion. When both have confirmed, set status completed.
  Future<void> markCompleteByUser({
    required String requestId,
    required String userId,
    required bool isRequester,
  }) async {
    try {
      final ref = _firestore.collection(_collection).doc(requestId);
      if (isRequester) {
        await ref.update({'completedByRequester': true});
      } else {
        await ref.update({'completedByOwner': true});
      }
      final doc = await ref.get();
      if (!doc.exists) return;
      final data = doc.data()!;
      final byReq = data['completedByRequester'] as bool? ?? false;
      final byOwner = data['completedByOwner'] as bool? ?? false;
      if (byReq && byOwner) {
        await ref.update({
          'status': 'completed',
          'completedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      debugPrint('SwapRequestsRepository.markCompleteByUser: $e');
      rethrow;
    }
  }

  /// Count pending requests where [userId] is owner or requester (active = pending).
  Future<int> countActiveSwapRequests(String userId) async {
    try {
      final received = await _firestore
          .collection(_collection)
          .where('ownerId', isEqualTo: userId)
          .where('status', isEqualTo: 'pending')
          .count()
          .get();
      final sent = await _firestore
          .collection(_collection)
          .where('requesterId', isEqualTo: userId)
          .where('status', isEqualTo: 'pending')
          .count()
          .get();
      return (received.count ?? 0) + (sent.count ?? 0);
    } catch (e) {
      debugPrint('SwapRequestsRepository.countActiveSwapRequests: $e');
      return 0;
    }
  }

  /// Count new swap requests created by [userId] in the current month.
  Future<int> countNewSwapRequestsThisMonth(String userId) async {
    try {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final snap = await _firestore
          .collection(_collection)
          .where('requesterId', isEqualTo: userId)
          .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
          .count()
          .get();
      return snap.count ?? 0;
    } catch (e) {
      debugPrint('SwapRequestsRepository.countNewSwapRequestsThisMonth: $e');
      return 0;
    }
  }
}
