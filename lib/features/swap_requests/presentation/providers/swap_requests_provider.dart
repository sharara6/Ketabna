import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/swap_requests/data/repositories/swap_requests_repository.dart';
import 'package:ketabna/features/swap_requests/domain/models/swap_request_model.dart';

/// Received requests (current user is owner).
final receivedSwapRequestsProvider = StreamProvider<List<SwapRequestModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return ref.watch(swapRequestsRepositoryProvider).streamReceivedRequests(user.uid);
});

/// Count of pending received requests (for Requests tab badge).
final pendingReceivedCountProvider = Provider<int>((ref) {
  final received = ref.watch(receivedSwapRequestsProvider).valueOrNull ?? [];
  return received.where((r) => r.status == SwapRequestStatus.pending).length;
});

/// Sent requests (current user is requester).
final sentSwapRequestsProvider = StreamProvider<List<SwapRequestModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return ref.watch(swapRequestsRepositoryProvider).streamSentRequests(user.uid);
});

/// Single request by id.
final swapRequestDetailProvider =
    FutureProvider.family<SwapRequestModel?, String>((ref, requestId) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  return ref.watch(swapRequestsRepositoryProvider).getRequest(requestId);
});

/// Count of active (pending) swap requests for current user (for premium gate).
final activeSwapRequestsCountProvider = FutureProvider<int>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return 0;
  return ref.watch(swapRequestsRepositoryProvider).countActiveSwapRequests(user.uid);
});

/// Count of new swap requests created this month by current user (for premium gate).
final newSwapRequestsThisMonthCountProvider = FutureProvider<int>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return 0;
  return ref.watch(swapRequestsRepositoryProvider).countNewSwapRequestsThisMonth(user.uid);
});
