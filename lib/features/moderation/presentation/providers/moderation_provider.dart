import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/moderation/data/repositories/block_repository.dart';
import 'package:ketabna/features/moderation/domain/models/blocked_user_model.dart';

/// Set of user IDs blocked by the current user.
final blockedUserIdsProvider = StreamProvider<Set<String>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value({});

  return ref.watch(blockRepositoryProvider).streamBlockedUserIds(user.uid);
});

/// Blocked users with display info (manage screen).
final blockedUsersListProvider = StreamProvider<List<BlockedUser>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);

  return ref.watch(blockRepositoryProvider).streamBlockedUsers(user.uid);
});

/// Returns true if [userId] is blocked by the current user.
final isUserBlockedProvider = Provider.family<bool, String>((ref, userId) {
  final blocked = ref.watch(blockedUserIdsProvider).valueOrNull ?? {};
  return blocked.contains(userId);
});
