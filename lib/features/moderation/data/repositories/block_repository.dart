import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/moderation/domain/models/blocked_user_model.dart';

final blockRepositoryProvider = Provider<BlockRepository>((ref) {
  return BlockRepository(FirebaseFirestore.instance);
});

/// `users/{blockerId}/blocked/{blockedUserId}`
class BlockRepository {
  BlockRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _blockedCol(String blockerId) {
    return _firestore.collection('users').doc(blockerId).collection('blocked');
  }

  Stream<Set<String>> streamBlockedUserIds(String blockerId) {
    return _blockedCol(blockerId).snapshots().map(
          (snap) => snap.docs.map((d) => d.id).toSet(),
        );
  }

  Stream<List<BlockedUser>> streamBlockedUsers(String blockerId) {
    return _blockedCol(blockerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => BlockedUser.fromMap(d.id, d.data()))
              .toList(),
        );
  }

  Future<void> blockUser({
    required String blockerId,
    required String blockedUserId,
    required String displayName,
    String? photoUrl,
  }) async {
    if (blockerId == blockedUserId) {
      throw Exception('Cannot block yourself');
    }
    try {
      await _blockedCol(blockerId).doc(blockedUserId).set({
        'blockedUserId': blockedUserId,
        'displayName': displayName,
        if (photoUrl != null && photoUrl.isNotEmpty) 'photoUrl': photoUrl,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('BlockRepository.blockUser: $e');
      rethrow;
    }
  }

  Future<void> unblockUser({
    required String blockerId,
    required String blockedUserId,
  }) async {
    try {
      await _blockedCol(blockerId).doc(blockedUserId).delete();
    } catch (e) {
      debugPrint('BlockRepository.unblockUser: $e');
      rethrow;
    }
  }
}
