import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/moderation/presentation/providers/moderation_provider.dart';
import 'package:ketabna/features/swap_requests/data/repositories/swap_requests_repository.dart';
import 'package:ketabna/features/swap_requests/domain/models/swap_request_model.dart';

final swapRequestsRepositoryProvider = Provider<SwapRequestsRepository>((ref) {
  return SwapRequestsRepository();
});

/// One swap request by id (detail screen).
///
/// Matches [receivedRequestsProvider]/[sentRequestsProvider]: only attaches to Firestore after
/// auth has resolved, so rules always see a signed-in user (fixes permission-denied on Received).
final swapRequestProvider = StreamProvider.family<SwapRequestModel?, String>((ref, requestId) {
  final auth = ref.watch(authStateProvider);
  return auth.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return ref.read(swapRequestsRepositoryProvider).streamSwapRequest(requestId);
    },
    loading: () {
      final controller = StreamController<SwapRequestModel?>();
      ref.onDispose(controller.close);
      return controller.stream;
    },
    error: (err, stack) => Stream<SwapRequestModel?>.error(err, stack),
  );
});

/// Stream of requests received by current user (ownerId == current user).
final receivedRequestsProvider = StreamProvider<List<SwapRequestModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  final blockedIds = ref.watch(blockedUserIdsProvider).valueOrNull ?? {};
  return ref
      .read(swapRequestsRepositoryProvider)
      .streamReceivedRequests(user.uid)
      .map((list) => list
          .where((r) => !blockedIds.contains(r.requesterId))
          .toList());
});

/// Stream of requests sent by current user (requesterId == current user).
final sentRequestsProvider = StreamProvider<List<SwapRequestModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  final blockedIds = ref.watch(blockedUserIdsProvider).valueOrNull ?? {};
  return ref
      .read(swapRequestsRepositoryProvider)
      .streamSentRequests(user.uid)
      .map((list) =>
          list.where((r) => !blockedIds.contains(r.ownerId)).toList());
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
  final auth = ref.watch(authStateProvider);
  return auth.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return ref
          .read(swapRequestsRepositoryProvider)
          .streamSwapRequestByConversationId(conversationId);
    },
    loading: () {
      final controller = StreamController<SwapRequestModel?>();
      ref.onDispose(controller.close);
      return controller.stream;
    },
    error: (err, stack) => Stream<SwapRequestModel?>.error(err, stack),
  );
});
