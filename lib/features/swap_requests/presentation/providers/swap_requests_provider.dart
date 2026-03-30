import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/swap_requests/data/repositories/swap_requests_repository.dart';
import 'package:ketabna/features/swap_requests/domain/models/swap_request_model.dart';

final swapRequestsRepositoryProvider = Provider<SwapRequestsRepository>((ref) {
  return SwapRequestsRepository();
});

/// One swap request by id (detail screen).
final swapRequestProvider = StreamProvider.family<SwapRequestModel?, String>((ref, requestId) {
  return ref.read(swapRequestsRepositoryProvider).streamSwapRequest(requestId);
});

/// Stream of requests received by current user (ownerId == current user).
final receivedRequestsProvider = StreamProvider<List<SwapRequestModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return ref.read(swapRequestsRepositoryProvider).streamReceivedRequests(user.uid);
});

/// Stream of requests sent by current user (requesterId == current user).
final sentRequestsProvider = StreamProvider<List<SwapRequestModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return ref.read(swapRequestsRepositoryProvider).streamSentRequests(user.uid);
});

/// Pending received count (for Requests tab badge).
final pendingReceivedCountProvider = StreamProvider<int>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(0);
  return ref.read(swapRequestsRepositoryProvider).streamPendingReceivedCount(user.uid);
});

/// Swap request linked to this conversation (for chat "Mark as complete").
final swapRequestByConversationIdProvider =
    StreamProvider.family<SwapRequestModel?, String>((ref, conversationId) {
  return ref
      .read(swapRequestsRepositoryProvider)
      .streamSwapRequestByConversationId(conversationId);
});
