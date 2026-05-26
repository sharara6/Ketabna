import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/widgets/detail_screen_app_bar.dart';
import 'package:ketabna/core/widgets/premium_avatar.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/moderation/data/repositories/block_repository.dart';
import 'package:ketabna/features/moderation/domain/models/blocked_user_model.dart';
import 'package:ketabna/features/moderation/presentation/providers/moderation_provider.dart';

class BlockedUsersScreen extends ConsumerWidget {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.get(ref.watch(localeProvider));
    final blockedAsync = ref.watch(blockedUsersListProvider);

    return Scaffold(
      appBar: buildDetailScreenAppBar(
        context,
        title: t.blockedUsers,
        onBackPressed: () => Navigator.of(context).pop(),
      ),
      body: blockedAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: AppSpacing.screenPadding,
                child: Text(
                  t.blockedUsersEmpty,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(
              vertical: 8,
              horizontal: AppSpacing.screenHorizontal,
            ),
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final blocked = list[index];
              return _BlockedUserTile(blocked: blocked, t: t);
            },
          );
        },
      ),
    );
  }
}

class _BlockedUserTile extends ConsumerWidget {
  const _BlockedUserTile({required this.blocked, required this.t});

  final BlockedUser blocked;
  final AppStrings t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: PremiumAvatar(
        radius: 24,
        photoUrl: blocked.photoUrl,
        backgroundColor: theme.colorScheme.primaryContainer,
      ),
      title: Text(
        blocked.displayName.isNotEmpty
            ? blocked.displayName
            : t.defaultUserDisplayName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: TextButton(
        onPressed: () => _unblock(context, ref),
        child: Text(t.unblockUser),
      ),
    );
  }

  Future<void> _unblock(BuildContext context, WidgetRef ref) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    try {
      await ref.read(blockRepositoryProvider).unblockUser(
            blockerId: user.uid,
            blockedUserId: blocked.blockedUserId,
          );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.userUnblocked)),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }
}
