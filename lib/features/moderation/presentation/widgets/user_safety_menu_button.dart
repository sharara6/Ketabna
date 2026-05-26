import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/moderation/data/repositories/block_repository.dart';
import 'package:ketabna/features/moderation/domain/models/report_context_type.dart';
import 'package:ketabna/features/moderation/presentation/providers/moderation_provider.dart';
import 'package:ketabna/features/moderation/presentation/widgets/report_user_sheet.dart';

/// Overflow menu: Report user / Block user.
class UserSafetyMenuButton extends ConsumerWidget {
  const UserSafetyMenuButton({
    super.key,
    required this.targetUserId,
    required this.targetDisplayName,
    this.targetPhotoUrl,
    required this.contextType,
    this.contextId,
    this.onBlocked,
    this.icon = Icons.more_vert,
  });

  final String targetUserId;
  final String targetDisplayName;
  final String? targetPhotoUrl;
  final ReportContextType contextType;
  final String? contextId;
  final VoidCallback? onBlocked;
  final IconData icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    if (currentUser == null || currentUser.uid == targetUserId) {
      return const SizedBox.shrink();
    }

    final t = AppStrings.get(ref.watch(localeProvider));
    final isBlocked = ref.watch(isUserBlockedProvider(targetUserId));

    return PopupMenuButton<String>(
      icon: Icon(icon),
      tooltip: MaterialLocalizations.of(context).showMenuTooltip,
      onSelected: (value) async {
        if (value == 'report') {
          final submitted = await showReportUserSheet(
            context: context,
            ref: ref,
            reportedUserId: targetUserId,
            reportedUserName: targetDisplayName,
            contextType: contextType,
            contextId: contextId,
          );
          if (submitted && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(t.reportSubmitted)),
            );
          }
        } else if (value == 'block') {
          await _confirmAndBlock(context, ref, t);
        }
      },
      itemBuilder: (ctx) {
        final scheme = Theme.of(ctx).colorScheme;
        return [
          PopupMenuItem<String>(
            value: 'report',
            child: Row(
              children: [
                Icon(Icons.flag_outlined, size: 20, color: scheme.onSurface),
                const SizedBox(width: 12),
                Expanded(child: Text(t.reportUser)),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: 'block',
            enabled: !isBlocked,
            child: Row(
              children: [
                Icon(Icons.block, size: 20, color: scheme.error),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isBlocked ? t.userAlreadyBlocked : t.blockUser,
                    style: TextStyle(
                      color: scheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ];
      },
    );
  }

  Future<void> _confirmAndBlock(
    BuildContext context,
    WidgetRef ref,
    AppStrings t,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.blockUser),
        content: Text(t.blockUserConfirm(targetDisplayName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            child: Text(t.blockUser),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    try {
      await ref.read(blockRepositoryProvider).blockUser(
            blockerId: user.uid,
            blockedUserId: targetUserId,
            displayName: targetDisplayName,
            photoUrl: targetPhotoUrl,
          );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.userBlocked)),
      );
      onBlocked?.call();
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
