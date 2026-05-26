import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/messaging/domain/models/conversation_model.dart';
import 'package:ketabna/features/messaging/domain/models/message_model.dart';
import 'package:ketabna/features/notifications/data/repositories/notifications_repository.dart';

final messagingRepositoryProvider = Provider<MessagingRepository>((ref) {
  return MessagingRepository(FirebaseFirestore.instance);
});

class MessagingRepository {
  final FirebaseFirestore _firestore;
  final _notifications = NotificationsRepository(FirebaseFirestore.instance);

  MessagingRepository(this._firestore);

  /// Stream conversations for current user (sorted by most recent)
  /// 
  /// Firestore index required:
  /// - participantIds (ARRAY) + lastMessageAt (DESC)
  Stream<List<Conversation>> streamUserConversations(String userId) {
    try {
      return _firestore
          .collection('conversations')
          .where('participantIds', arrayContains: userId)
          .orderBy('lastMessageAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => Conversation.fromMap(doc.data()))
            .toList();
      });
    } catch (e) {
      debugPrint('MessagingRepository.streamUserConversations: $e');
      rethrow;
    }
  }

  /// Get a single conversation by ID (one-shot)
  Future<Conversation?> getConversation(String conversationId) async {
    try {
      final doc = await _firestore
          .collection('conversations')
          .doc(conversationId)
          .get();
      
      if (!doc.exists) return null;
      return Conversation.fromMap(doc.data()!);
    } catch (e) {
      debugPrint('MessagingRepository.getConversation: $e');
      return null;
    }
  }

  /// Stream a single conversation for real-time updates & auto-reconnect
  Stream<Conversation?> streamConversation(String conversationId) {
    return _firestore
        .collection('conversations')
        .doc(conversationId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return Conversation.fromMap(doc.data()!);
    });
  }

  /// Find existing conversation between two users
  Future<Conversation?> findConversationBetweenUsers(
    String userId1,
    String userId2,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('conversations')
          .where('participantIds', arrayContains: userId1)
          .get();

      for (final doc in snapshot.docs) {
        final conversation = Conversation.fromMap(doc.data());
        if (conversation.participantIds.contains(userId2)) {
          return conversation;
        }
      }

      return null;
    } catch (e) {
      debugPrint('MessagingRepository.findConversationBetweenUsers: $e');
      return null;
    }
  }

  /// Create a new conversation
  Future<String> createConversation({
    required String user1Id,
    required String user1Name,
    String? user1Photo,
    bool user1IsPremium = false,
    required String user2Id,
    required String user2Name,
    String? user2Photo,
    bool user2IsPremium = false,
    required String initialMessage,
    bool accepted = true,
    String? requesterId,
    String? requestedBookId,
    String? requestedBookTitle,
    List<String>? offeredBookTitles,
  }) async {
    try {
      final docRef = _firestore.collection('conversations').doc();
      final now = DateTime.now();

      final conversation = Conversation(
        id: docRef.id,
        participantIds: [user1Id, user2Id],
        participantNames: [user1Name, user2Name],
        participantPhotos: [user1Photo, user2Photo],
        participantIsPremium: [user1IsPremium, user2IsPremium],
        lastMessage: initialMessage,
        lastMessageAt: now,
        unreadCount: {
          user1Id: 0,
          user2Id: 1, // Other user has 1 unread
        },
        accepted: accepted,
        requesterId: requesterId,
        requestedBookId: requestedBookId,
        requestedBookTitle: requestedBookTitle,
        offeredBookTitles: offeredBookTitles ?? [],
      );

      await docRef.set(conversation.toMap());
      return docRef.id;
    } catch (e) {
      debugPrint('MessagingRepository.createConversation: $e');
      throw Exception('Failed to create conversation: $e');
    }
  }

  /// Mark a swap request conversation as accepted.
  Future<void> acceptConversation(String conversationId) async {
    try {
      await _firestore.collection('conversations').doc(conversationId).update({
        'accepted': true,
      });
    } catch (e) {
      debugPrint('MessagingRepository.acceptConversation: $e');
      rethrow;
    }
  }

  /// Stream messages for a conversation
  /// 
  /// Firestore index required:
  /// - conversationId (ASC) + createdAt (ASC)
  Stream<List<Message>> streamConversationMessages(String conversationId) {
    try {
      return _firestore
          .collection('messages')
          .where('conversationId', isEqualTo: conversationId)
          .orderBy('createdAt', descending: false)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => Message.fromMap(doc.data()))
            .toList();
      });
    } catch (e) {
      debugPrint('MessagingRepository.streamConversationMessages: $e');
      rethrow;
    }
  }

  /// Send a message
  Future<String> sendMessage({
    required String conversationId,
    required String senderId,
    required String receiverId,
    required String text,
    String? imageURL,
    String? senderName,
    String? senderPhotoURL,
  }) async {
    try {
      final docRef = _firestore.collection('messages').doc();
      final now = DateTime.now();

      final message = Message(
        id: docRef.id,
        conversationId: conversationId,
        senderId: senderId,
        receiverId: receiverId,
        text: text,
        imageURL: imageURL,
        createdAt: now,
        isRead: false,
      );

      // Send message
      await docRef.set(message.toMap());

      // Notify the receiver (fire-and-forget; non-critical)
      if (senderName != null) {
        unawaited(_notifications.notifyNewMessage(
          recipientId: receiverId,
          senderName: senderName,
          senderPhotoURL: senderPhotoURL,
          conversationId: conversationId,
          messagePreview: imageURL != null ? '📷 Photo' : text,
        ));
      }

      final convRef = _firestore.collection('conversations').doc(conversationId);
      await convRef.update({
        'lastMessage': text,
        'lastMessageAt': Timestamp.fromDate(now),
        'unreadCount.$receiverId': FieldValue.increment(1),
      });

      // Auto-accept swap: if the sender is the book owner (not the requester) and
      // their message mentions one of the offered book titles, mark conversation accepted.
      final convSnap = await convRef.get();
      if (convSnap.exists && convSnap.data() != null) {
        final data = convSnap.data()!;
        final accepted = data['accepted'] as bool? ?? true;
        final requesterId = data['requesterId'] as String?;
        final offered = data['offeredBookTitles'] as List?;
        if (!accepted &&
            requesterId != null &&
            offered != null &&
            offered.isNotEmpty &&
            senderId != requesterId) {
          final textLower = text.toLowerCase();
          final offeredTitles = offered.map((e) => (e as String).toLowerCase()).toList();
          final matches = offeredTitles.any((t) => t.isNotEmpty && textLower.contains(t));
          if (matches) {
            await convRef.update({'accepted': true});
          }
        }
      }

      return docRef.id;
    } catch (e) {
      debugPrint('MessagingRepository.sendMessage: $e');
      throw Exception('Failed to send message: $e');
    }
  }

  /// Mark all messages in conversation as read
  Future<void> markConversationAsRead({
    required String conversationId,
    required String userId,
  }) async {
    try {
      // Update all unread messages
      final unreadMessages = await _firestore
          .collection('messages')
          .where('conversationId', isEqualTo: conversationId)
          .where('receiverId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();

      for (final doc in unreadMessages.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      // Reset unread count in conversation
      batch.update(
        _firestore.collection('conversations').doc(conversationId),
        {'unreadCount.$userId': 0},
      );

      await batch.commit();
    } catch (e) {
      debugPrint('MessagingRepository.markConversationAsRead: $e');
      throw Exception('Failed to mark as read: $e');
    }
  }

  /// Get user's monthly conversation count (for free user limit)
  Future<int> getUserMonthlyConversationCount(String userId) async {
    try {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);

      final snapshot = await _firestore
          .collection('conversations')
          .where('participantIds', arrayContains: userId)
          .where('lastMessageAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
          .get();

      return snapshot.docs.length;
    } catch (e) {
      debugPrint('MessagingRepository.getUserMonthlyConversationCount: $e');
      return 0;
    }
  }

  /// Find existing conversation or create a new one, then return conversation ID.
  ///
  /// Swap context: pass [requestedBookId] / [requestedBookTitle] and [offeredBookTitles].
  /// Set [accepted] to `false` when the requester opens a pending swap chat; pass `true`
  /// when the owner accepts (see swap request detail screen).
  Future<String> startOrOpenConversation({
    required String currentUserId,
    required String currentUserName,
    String? currentUserPhoto,
    bool currentUserIsPremium = false,
    required String otherUserId,
    required String otherUserName,
    String? otherUserPhoto,
    bool otherUserIsPremium = false,
    String? initialMessage,
    List<String>? initialMessages,
    String? requestedBookId,
    String? requestedBookTitle,
    List<String>? offeredBookTitles,
    bool? accepted,
  }) async {
    try {
      final existing = await findConversationBetweenUsers(
        currentUserId,
        otherUserId,
      );

      if (existing != null) {
        if (initialMessages != null && initialMessages.isNotEmpty) {
          for (final text in initialMessages) {
            if (text.trim().isNotEmpty) {
              await sendMessage(
                conversationId: existing.id,
                senderId: currentUserId,
                receiverId: otherUserId,
                text: text,
                senderName: currentUserName,
                senderPhotoURL: currentUserPhoto,
              );
            }
          }
        } else if (initialMessage != null && initialMessage.isNotEmpty) {
          await sendMessage(
            conversationId: existing.id,
            senderId: currentUserId,
            receiverId: otherUserId,
            text: initialMessage,
            senderName: currentUserName,
            senderPhotoURL: currentUserPhoto,
          );
        }
        return existing.id;
      }

      final hasSwapContext =
          (requestedBookId != null && requestedBookId.isNotEmpty) ||
          (requestedBookTitle != null && requestedBookTitle.isNotEmpty);
      final isSwapConversation = hasSwapContext &&
          (offeredBookTitles == null || offeredBookTitles.isNotEmpty);
      final conversationAccepted = accepted ?? !isSwapConversation;
      final firstMessage = (initialMessages != null && initialMessages.isNotEmpty)
          ? initialMessages.first
          : (initialMessage ?? '');

      final conversationId = await createConversation(
        user1Id: currentUserId,
        user1Name: currentUserName,
        user1Photo: currentUserPhoto,
        user1IsPremium: currentUserIsPremium,
        user2Id: otherUserId,
        user2Name: otherUserName,
        user2Photo: otherUserPhoto,
        user2IsPremium: otherUserIsPremium,
        initialMessage: firstMessage,
        accepted: conversationAccepted,
        requesterId: isSwapConversation ? currentUserId : null,
        requestedBookId: requestedBookId,
        requestedBookTitle: requestedBookTitle,
        offeredBookTitles: offeredBookTitles,
      );

      if (initialMessages != null && initialMessages.isNotEmpty) {
        for (final text in initialMessages) {
          if (text.trim().isNotEmpty) {
            await sendMessage(
              conversationId: conversationId,
              senderId: currentUserId,
              receiverId: otherUserId,
              text: text,
              senderName: currentUserName,
              senderPhotoURL: currentUserPhoto,
            );
          }
        }
      } else if (initialMessage != null && initialMessage.isNotEmpty) {
        await sendMessage(
          conversationId: conversationId,
          senderId: currentUserId,
          receiverId: otherUserId,
          text: initialMessage,
          senderName: currentUserName,
          senderPhotoURL: currentUserPhoto,
        );
      }

      return conversationId;
    } catch (e) {
      debugPrint('MessagingRepository.startOrOpenConversation: $e');
      throw Exception('Failed to start conversation: $e');
    }
  }
}
