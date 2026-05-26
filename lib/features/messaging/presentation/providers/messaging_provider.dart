import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/moderation/presentation/providers/moderation_provider.dart';
import 'package:ketabna/features/messaging/data/repositories/messaging_repository.dart';
import 'package:ketabna/features/messaging/domain/models/conversation_model.dart';
import 'package:ketabna/features/messaging/domain/models/message_model.dart';

/// Provider for user's conversations stream (sorted by most recent)
final userConversationsProvider = StreamProvider<List<Conversation>>((ref) {
  final repository = ref.watch(messagingRepositoryProvider);
  final user = ref.watch(currentUserProvider);

  if (user == null) {
    return Stream.value([]);
  }

  final blockedIds = ref.watch(blockedUserIdsProvider).valueOrNull ?? {};

  return repository.streamUserConversations(user.uid).map((conversations) {
    return conversations
        .where((c) => !blockedIds.contains(c.getOtherUserId(user.uid)))
        .toList();
  });
});

/// Provider for a single conversation (stream for real-time updates & auto-retry).
/// Waits for auth so Firestore rules (participantIds) pass on first load.
final conversationDetailProvider =
    StreamProvider.family<Conversation?, String>((ref, conversationId) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);

  final repository = ref.watch(messagingRepositoryProvider);
  return repository.streamConversation(conversationId);
});

/// Provider for conversation messages stream. Waits for auth so Firestore rules pass on first load.
final conversationMessagesProvider =
    StreamProvider.family<List<Message>, String>((ref, conversationId) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);

  final repository = ref.watch(messagingRepositoryProvider);
  return repository.streamConversationMessages(conversationId);
});

/// Provider for user's monthly conversation count (for free user limit)
final userMonthlyConversationCountProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(messagingRepositoryProvider);
  final user = ref.watch(currentUserProvider);

  if (user == null) return 0;

  return repository.getUserMonthlyConversationCount(user.uid);
});

/// Provider for total unread messages count (for badge)
final totalUnreadCountProvider = Provider<int>((ref) {
  final conversationsAsync = ref.watch(userConversationsProvider);
  final user = ref.watch(currentUserProvider);

  if (user == null) return 0;

  return conversationsAsync.when(
    data: (conversations) {
      return conversations.fold<int>(
        0,
        (sum, conversation) => sum + conversation.getUnreadCount(user.uid),
      );
    },
    loading: () => 0,
    error: (_, __) => 0,
  );
});
