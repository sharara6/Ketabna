import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/widgets/unread_indicator.dart';
import 'package:ketabna/features/notifications/presentation/providers/notification_highlight_provider.dart';
import 'package:ketabna/core/widgets/animated_list_item.dart';
import 'package:ketabna/core/widgets/detail_screen_app_bar.dart';
import 'package:ketabna/core/widgets/main_shell_scope.dart';
import 'package:ketabna/core/widgets/premium_avatar.dart';
import 'package:ketabna/core/widgets/skeleton_loader.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/messaging/domain/models/conversation_model.dart';
import 'package:ketabna/core/utils/timeago_format.dart';
import 'package:ketabna/features/messaging/presentation/providers/messaging_provider.dart';

class ConversationsListScreen extends ConsumerWidget {
  const ConversationsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversationsAsync = ref.watch(userConversationsProvider);
    final user = ref.watch(currentUserProvider);

    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final body = conversationsAsync.when(
        data: (conversations) {
          if (conversations.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(userConversationsProvider);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height - 200,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 80,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant
                              .withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          t.noMessagesYet,
                          style:
                              Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 48.0),
                          child: Text(
                            t.startConversation,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        FilledButton.icon(
                          onPressed: () => context.go(AppRoutes.home),
                          icon: const Icon(Icons.search),
                          label: Text(t.browseBooks),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(userConversationsProvider);
            },
            child: ListView.separated(
              itemCount: conversations.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                indent: 88,
                color: Theme.of(context)
                    .colorScheme
                    .outlineVariant
                    .withValues(alpha: 0.5),
              ),
              itemBuilder: (context, index) {
                final conversation = conversations[index];
                return AnimatedListItem(
                  index: index,
                  child: _ConversationTile(
                    conversation: conversation,
                    currentUserId: user?.uid ?? '',
                  ),
                );
              },
            ),
          );
        },
        loading: () => ListView.builder(
          itemCount: 8,
          itemBuilder: (context, index) => const _ConversationTileSkeleton(),
        ),
        error: (error, stack) {
          final isNetwork = error.toString().contains('SocketException') ||
              error.toString().contains('Connection') ||
              error.toString().contains('network');
          final message = isNetwork ? t.checkConnection : error.toString().replaceAll('Exception: ', '');
          return Center(
            child: Padding(
              padding: AppSpacing.screenPage,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isNetwork ? Icons.wifi_off_rounded : Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => ref.invalidate(userConversationsProvider),
                    icon: const Icon(Icons.refresh),
                    label: Text(t.retry),
                  ),
                ],
              ),
            ),
          );
        },
      );

    if (MainShellScope.isInShell(context)) return body;
    return Scaffold(
      appBar: buildDetailScreenAppBar(
        context,
        title: t.messages,
        onBackPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(AppRoutes.home);
          }
        },
      ),
      body: body,
    );
  }
}

class _ConversationTile extends ConsumerWidget {
  final Conversation conversation;
  final String currentUserId;

  const _ConversationTile({
    required this.conversation,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final otherUserId = conversation.getOtherUserId(currentUserId);
    final otherUserName = conversation.getOtherUserName(currentUserId);
    final storedPhoto = conversation.getOtherUserPhoto(currentUserId);
    final otherUserIsPremium = conversation.getOtherUserIsPremium(currentUserId);
    final unreadCount = conversation.getUnreadCount(currentUserId);
    final highlight = ref.watch(notificationHighlightIndexProvider);
    final hasUnread = unreadCount > 0;
    final hasNewActivity =
        hasUnread || highlight.hasConversation(conversation.id);
    final otherUserAsync = ref.watch(userDataByIdProvider(otherUserId));
    final fetchedPhoto = otherUserAsync.valueOrNull?.photoUrl;
    final photoUrl = (storedPhoto != null && storedPhoto.isNotEmpty)
        ? storedPhoto
        : (fetchedPhoto != null && fetchedPhoto.isNotEmpty ? fetchedPhoto : null);
    final isPremium = otherUserIsPremium || (otherUserAsync.valueOrNull?.isPremium ?? false);

    return UnreadHighlightWrapper(
      highlighted: hasNewActivity,
      borderRadius: 12,
      child: ListTile(
        onTap: () {
          context.push(AppRoutes.chat(conversation.id));
        },
        tileColor: hasNewActivity
            ? AppTheme.errorColor.withValues(alpha: 0.04)
            : null,
        leading: Stack(
          clipBehavior: Clip.none,
          children: [
            PremiumAvatar(
              radius: 28,
              photoUrl: photoUrl,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            ),
            if (hasNewActivity)
              const Positioned(
                right: 0,
                bottom: 0,
                child: UnreadDot(size: 14, borderWidth: 2),
              ),
          ],
        ),
      title: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    otherUserName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight:
                              hasNewActivity ? FontWeight.w700 : FontWeight.w600,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isPremium) ...[
                  const SizedBox(width: 4),
                  const PremiumBadgeInline(size: 16),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatTimeAgo(conversation.lastMessageAt, locale),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: hasNewActivity
                      ? AppTheme.errorColor
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight:
                      hasNewActivity ? FontWeight.w600 : FontWeight.normal,
                ),
          ),
        ],
      ),
      subtitle: Row(
        children: [
          Expanded(
            child: Text(
              conversation.lastMessage,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: hasNewActivity
                        ? Theme.of(context).colorScheme.onSurface
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight:
                        hasNewActivity ? FontWeight.w600 : FontWeight.normal,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (hasUnread) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.clubsCreateActionColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$unreadCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
          vertical: 8,
        ),
      ),
    );
  }
}

class _ConversationTileSkeleton extends StatelessWidget {
  const _ConversationTileSkeleton();

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      child: ListTile(
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
        title: Row(
          children: [
            Expanded(
              child: Container(
                height: 16,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(width: 48),
            Container(
              height: 12,
              width: 50,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Container(
            height: 14,
            width: 200,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
          vertical: 8,
        ),
      ),
    );
  }
}
