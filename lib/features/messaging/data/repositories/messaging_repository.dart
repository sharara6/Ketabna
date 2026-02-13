import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/messaging/domain/models/conversation_model.dart';
import 'package:ketabna/features/messaging/domain/models/message_model.dart';

final messagingRepositoryProvider = Provider<MessagingRepository>((ref) {
  return MessagingRepository(FirebaseFirestore.instance);
});

class MessagingRepository {
  final FirebaseFirestore _firestore;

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
    required String user2Id,
    required String user2Name,
    String? user2Photo,
    required String initialMessage,
  }) async {
    try {
      final docRef = _firestore.collection('conversations').doc();
      final now = DateTime.now();

      final conversation = Conversation(
        id: docRef.id,
        participantIds: [user1Id, user2Id],
        participantNames: [user1Name, user2Name],
        participantPhotos: [user1Photo, user2Photo],
        lastMessage: initialMessage,
        lastMessageAt: now,
        unreadCount: {
          user1Id: 0,
          user2Id: 1, // Other user has 1 unread
        },
      );

      await docRef.set(conversation.toMap());
      return docRef.id;
    } catch (e) {
      debugPrint('MessagingRepository.createConversation: $e');
      throw Exception('Failed to create conversation: $e');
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

      // Update conversation
      await _firestore.collection('conversations').doc(conversationId).update({
        'lastMessage': text,
        'lastMessageAt': Timestamp.fromDate(now),
        'unreadCount.$receiverId': FieldValue.increment(1),
      });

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
  /// This is the main entry point for starting a conversation from book detail
  /// or user profile.
  Future<String> startOrOpenConversation({
    required String currentUserId,
    required String currentUserName,
    String? currentUserPhoto,
    required String otherUserId,
    required String otherUserName,
    String? otherUserPhoto,
    String? initialMessage,
  }) async {
    try {
      // Check if conversation already exists between these two users
      final existing = await findConversationBetweenUsers(
        currentUserId,
        otherUserId,
      );

      if (existing != null) {
        return existing.id;
      }

      // Create a new conversation
      final conversationId = await createConversation(
        user1Id: currentUserId,
        user1Name: currentUserName,
        user1Photo: currentUserPhoto,
        user2Id: otherUserId,
        user2Name: otherUserName,
        user2Photo: otherUserPhoto,
        initialMessage: initialMessage ?? '',
      );

      // If there's an initial message, send it as the first message
      if (initialMessage != null && initialMessage.isNotEmpty) {
        await sendMessage(
          conversationId: conversationId,
          senderId: currentUserId,
          receiverId: otherUserId,
          text: initialMessage,
        );
      }

      return conversationId;
    } catch (e) {
      debugPrint('MessagingRepository.startOrOpenConversation: $e');
      throw Exception('Failed to start conversation: $e');
    }
  }
}
