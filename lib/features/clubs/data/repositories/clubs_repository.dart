import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/clubs/domain/models/book_club_model.dart';
import 'package:ketabna/features/clubs/domain/models/discussion_model.dart';
import 'package:ketabna/features/clubs/domain/models/reply_model.dart';
import 'package:ketabna/features/notifications/data/repositories/notifications_repository.dart';

final clubsRepositoryProvider = Provider<ClubsRepository>((ref) {
  return ClubsRepository(FirebaseFirestore.instance);
});

class ClubsRepository {
  final FirebaseFirestore _firestore;
  final _notifications = NotificationsRepository(FirebaseFirestore.instance);
  static const String _collection = 'bookClubs';

  ClubsRepository(this._firestore);

  /// Upload club cover image to Firebase Storage
  Future<String> uploadClubCover({
    required String clubId,
    required Uint8List bytes,
  }) async {
    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child('club_covers')
          .child('$clubId.jpg');

      await ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      final url = await ref.getDownloadURL();
      return url;
    } catch (e) {
      debugPrint('ClubsRepository.uploadClubCover: $e');
      throw Exception('Failed to upload cover image: $e');
    }
  }

  /// Stream public clubs with optional filters
  /// 
  /// Firestore indexes required:
  /// - isPrivate (ASC) + lastActivityAt (DESC)
  /// - isPrivate (ASC) + genre (ASC) + lastActivityAt (DESC)
  /// - isPrivate (ASC) + language (ASC) + lastActivityAt (DESC)
  Stream<List<BookClub>> streamPublicClubs({
    String? genre,
    String? language,
  }) {
    try {
      Query query = _firestore
          .collection(_collection)
          .where('isPrivate', isEqualTo: false)
          .orderBy('lastActivityAt', descending: true);

      if (genre != null && genre.isNotEmpty) {
        query = _firestore
            .collection(_collection)
            .where('isPrivate', isEqualTo: false)
            .where('genre', isEqualTo: genre)
            .orderBy('lastActivityAt', descending: true);
      }

      if (language != null && language.isNotEmpty) {
        query = _firestore
            .collection(_collection)
            .where('isPrivate', isEqualTo: false)
            .where('language', isEqualTo: language)
            .orderBy('lastActivityAt', descending: true);
      }

      return query.snapshots().map((snapshot) {
        return snapshot.docs.map(BookClub.fromFirestore).toList();
      });
    } catch (e) {
      debugPrint('ClubsRepository.streamPublicClubs: $e');
      rethrow;
    }
  }

  /// Get a single club by ID
  Future<BookClub?> getClub(String clubId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(clubId).get();
      if (!doc.exists) return null;
      return BookClub.fromFirestore(doc);
    } catch (e) {
      debugPrint('ClubsRepository.getClub: $e');
      return null;
    }
  }

  /// Stream clubs the user is a member of
  Stream<List<BookClub>> streamUserClubs(String userId) {
    try {
      return _firestore
          .collection(_collection)
          .where('memberIds', arrayContains: userId)
          .orderBy('lastActivityAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map(BookClub.fromFirestore).toList();
      });
    } catch (e) {
      debugPrint('ClubsRepository.streamUserClubs: $e');
      rethrow;
    }
  }

  /// Join a club
  Future<void> joinClub({
    required String clubId,
    required String userId,
  }) async {
    try {
      await _firestore.collection(_collection).doc(clubId).update({
        'memberIds': FieldValue.arrayUnion([userId]),
        'memberCount': FieldValue.increment(1),
      });
    } catch (e) {
      debugPrint('ClubsRepository.joinClub: $e');
      throw Exception('Failed to join club: $e');
    }
  }

  /// Leave a club
  Future<void> leaveClub({
    required String clubId,
    required String userId,
  }) async {
    try {
      await _firestore.collection(_collection).doc(clubId).update({
        'memberIds': FieldValue.arrayRemove([userId]),
        'memberCount': FieldValue.increment(-1),
      });
    } catch (e) {
      debugPrint('ClubsRepository.leaveClub: $e');
      throw Exception('Failed to leave club: $e');
    }
  }

  /// Club creator removes a member (cannot remove self).
  Future<void> kickMember({
    required String clubId,
    required String creatorId,
    required String memberId,
  }) async {
    if (memberId == creatorId) {
      throw Exception('Cannot remove the club owner');
    }
    try {
      final club = await getClub(clubId);
      if (club == null) throw Exception('Club not found');
      if (club.creatorId != creatorId) {
        throw Exception('Only the club owner can remove members');
      }
      if (!club.memberIds.contains(memberId)) {
        throw Exception('User is not a member');
      }

      await _firestore.collection(_collection).doc(clubId).update({
        'memberIds': FieldValue.arrayRemove([memberId]),
        'memberCount': FieldValue.increment(-1),
      });
    } catch (e) {
      debugPrint('ClubsRepository.kickMember: $e');
      if (e is Exception) rethrow;
      throw Exception('Failed to remove member: $e');
    }
  }

  /// Club creator toggles public / private visibility.
  Future<void> setClubPrivacy({
    required String clubId,
    required String creatorId,
    required bool isPrivate,
  }) async {
    try {
      final club = await getClub(clubId);
      if (club == null) throw Exception('Club not found');
      if (club.creatorId != creatorId) {
        throw Exception('Only the club owner can change privacy');
      }

      await _firestore.collection(_collection).doc(clubId).update({
        'isPrivate': isPrivate,
      });
    } catch (e) {
      debugPrint('ClubsRepository.setClubPrivacy: $e');
      if (e is Exception) rethrow;
      throw Exception('Failed to update club privacy: $e');
    }
  }

  /// Create a new club (Premium only)
  Future<String> createClub({
    required String name,
    required String description,
    String? coverImageURL,
    required String creatorId,
    String? bookTitle,
    String? genre,
    required String language,
    required bool isPrivate,
  }) async {
    try {
      final docRef = _firestore.collection(_collection).doc();
      final now = DateTime.now();
      
      final club = BookClub(
        id: docRef.id,
        name: name,
        description: description,
        coverImageURL: coverImageURL,
        creatorId: creatorId,
        bookTitle: bookTitle,
        genre: genre,
        language: language,
        isPrivate: isPrivate,
        memberIds: [creatorId], // Creator auto-joins
        memberCount: 1,
        createdAt: now,
        lastActivityAt: now,
      );

      await docRef.set(club.toMap());
      return docRef.id;
    } catch (e) {
      debugPrint('ClubsRepository.createClub: $e');
      throw Exception('Failed to create club: $e');
    }
  }

  /// Returns true if [uid1] and [uid2] are both members of at least one common club.
  Future<bool> areInSameClub(String uid1, String uid2) async {
    if (uid1 == uid2) return true;
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('memberIds', arrayContains: uid1)
          .get();
      for (final doc in snapshot.docs) {
        final memberIds = List<String>.from(doc.data()['memberIds'] ?? []);
        if (memberIds.contains(uid2)) return true;
      }
      return false;
    } catch (e) {
      debugPrint('ClubsRepository.areInSameClub: $e');
      return false;
    }
  }

  /// Get count of clubs user has joined (for free user limit check)
  Future<int> getUserClubsCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('memberIds', arrayContains: userId)
          .count()
          .get();
      return snapshot.count ?? 0;
    } catch (e) {
      debugPrint('ClubsRepository.getUserClubsCount: $e');
      return 0;
    }
  }

  /// Check if user is a member of a club
  Future<bool> isUserMember(String clubId, String userId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(clubId).get();
      if (!doc.exists) return false;
      final club = BookClub.fromFirestore(doc);
      return club.memberIds.contains(userId);
    } catch (e) {
      debugPrint('ClubsRepository.isUserMember: $e');
      return false;
    }
  }

  // ==================== DISCUSSIONS ====================

  /// Stream discussions for a club
  Stream<List<Discussion>> streamClubDiscussions(String clubId) {
    try {
      return _firestore
          .collection('discussions')
          .where('clubId', isEqualTo: clubId)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => Discussion.fromMap(doc.data()))
            .toList();
      });
    } catch (e) {
      debugPrint('ClubsRepository.streamClubDiscussions: $e');
      rethrow;
    }
  }

  /// Create a new discussion
  Future<String> createDiscussion({
    required String clubId,
    required String authorId,
    required String authorName,
    String? authorPhotoURL,
    bool authorIsPremium = false,
    required String content,
  }) async {
    try {
      final docRef = _firestore.collection('discussions').doc();
      final now = DateTime.now();

      final discussion = Discussion(
        id: docRef.id,
        clubId: clubId,
        authorId: authorId,
        authorName: authorName,
        authorPhotoURL: authorPhotoURL,
        authorIsPremium: authorIsPremium,
        content: content,
        createdAt: now,
        likesCount: 0,
        repliesCount: 0,
      );

      await docRef.set(discussion.toMap());

      // Update club's lastActivityAt
      final clubRef = _firestore.collection(_collection).doc(clubId);
      await clubRef.update({'lastActivityAt': Timestamp.fromDate(now)});

      // Notify all club members except the author (fire-and-forget)
      unawaited(() async {
        try {
          final clubSnap = await clubRef.get();
          if (clubSnap.exists) {
            final memberIds =
                List<String>.from(clubSnap.data()?['memberIds'] ?? []);
            final clubName = clubSnap.data()?['name'] as String? ?? '';
            await _notifications.notifyNewDiscussion(
              memberIds: memberIds,
              authorId: authorId,
              authorName: authorName,
              authorPhotoURL: authorPhotoURL,
              clubId: clubId,
              clubName: clubName,
              discussionId: docRef.id,
              contentPreview: content,
            );
          }
        } catch (e) {
          debugPrint('ClubsRepository.createDiscussion notify: $e');
        }
      }());

      return docRef.id;
    } catch (e) {
      debugPrint('ClubsRepository.createDiscussion: $e');
      throw Exception('Failed to create discussion: $e');
    }
  }

  /// Delete a discussion
  Future<void> deleteDiscussion(String discussionId) async {
    try {
      await _firestore.collection('discussions').doc(discussionId).delete();
    } catch (e) {
      debugPrint('ClubsRepository.deleteDiscussion: $e');
      throw Exception('Failed to delete discussion: $e');
    }
  }

  /// Get a single discussion by ID
  Future<Discussion?> getDiscussion(String discussionId) async {
    try {
      final doc = await _firestore.collection('discussions').doc(discussionId).get();
      if (!doc.exists) return null;
      return Discussion.fromMap(doc.data()!);
    } catch (e) {
      debugPrint('ClubsRepository.getDiscussion: $e');
      return null;
    }
  }

  /// Stream a single discussion by ID (real-time updates)
  Stream<Discussion?> streamDiscussion(String discussionId) {
    try {
      return _firestore
          .collection('discussions')
          .doc(discussionId)
          .snapshots()
          .map((doc) {
        if (!doc.exists) return null;
        return Discussion.fromMap(doc.data()!);
      });
    } catch (e) {
      debugPrint('ClubsRepository.streamDiscussion: $e');
      rethrow;
    }
  }

  // ==================== REPLIES ====================

  /// Stream replies for a discussion
  Stream<List<Reply>> streamDiscussionReplies(String discussionId) {
    try {
      return _firestore
          .collection('replies')
          .where('discussionId', isEqualTo: discussionId)
          .orderBy('createdAt', descending: false) // Oldest first
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => Reply.fromMap(doc.data()))
            .toList();
      });
    } catch (e) {
      debugPrint('ClubsRepository.streamDiscussionReplies: $e');
      rethrow;
    }
  }

  /// Create a new reply
  Future<String> createReply({
    required String discussionId,
    required String authorId,
    required String authorName,
    String? authorPhotoURL,
    bool authorIsPremium = false,
    required String content,
  }) async {
    try {
      final docRef = _firestore.collection('replies').doc();
      final now = DateTime.now();

      final reply = Reply(
        id: docRef.id,
        discussionId: discussionId,
        authorId: authorId,
        authorName: authorName,
        authorPhotoURL: authorPhotoURL,
        authorIsPremium: authorIsPremium,
        content: content,
        createdAt: now,
      );

      await docRef.set(reply.toMap());

      // Update discussion's repliesCount
      final discussionRef = _firestore.collection('discussions').doc(discussionId);
      await discussionRef.update({'repliesCount': FieldValue.increment(1)});

      // Notify discussion author if they're not the one replying (fire-and-forget)
      unawaited(() async {
        try {
          final discSnap = await discussionRef.get();
          if (discSnap.exists) {
            final discAuthorId = discSnap.data()?['authorId'] as String? ?? '';
            final clubId = discSnap.data()?['clubId'] as String? ?? '';
            if (discAuthorId.isNotEmpty && discAuthorId != authorId) {
              await _notifications.notifyNewReply(
                recipientId: discAuthorId,
                authorId: authorId,
                authorName: authorName,
                authorPhotoURL: authorPhotoURL,
                clubId: clubId,
                discussionId: discussionId,
                contentPreview: content,
              );
            }
          }
        } catch (e) {
          debugPrint('ClubsRepository.createReply notify: $e');
        }
      }());

      return docRef.id;
    } catch (e) {
      debugPrint('ClubsRepository.createReply: $e');
      throw Exception('Failed to create reply: $e');
    }
  }

  /// Delete a reply
  Future<void> deleteReply({
    required String replyId,
    required String discussionId,
  }) async {
    try {
      await _firestore.collection('replies').doc(replyId).delete();

      // Update discussion's repliesCount
      await _firestore.collection('discussions').doc(discussionId).update({
        'repliesCount': FieldValue.increment(-1),
      });
    } catch (e) {
      debugPrint('ClubsRepository.deleteReply: $e');
      throw Exception('Failed to delete reply: $e');
    }
  }
}
