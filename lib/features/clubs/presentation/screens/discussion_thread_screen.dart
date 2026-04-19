import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/constants/discussion_assets.dart';
import 'package:ketabna/core/utils/timeago_format.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/widgets/discussion_overflow_menu_button.dart';
import 'package:ketabna/core/widgets/premium_avatar.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/clubs/data/repositories/clubs_repository.dart';
import 'package:ketabna/features/clubs/domain/models/discussion_model.dart';
import 'package:ketabna/features/clubs/domain/models/reply_model.dart';
import 'package:ketabna/features/clubs/presentation/providers/clubs_provider.dart';

class DiscussionThreadScreen extends ConsumerStatefulWidget {
  final String discussionId;
  final String clubId;

  const DiscussionThreadScreen({
    super.key,
    required this.discussionId,
    required this.clubId,
  });

  @override
  ConsumerState<DiscussionThreadScreen> createState() =>
      _DiscussionThreadScreenState();
}

class _DiscussionThreadScreenState
    extends ConsumerState<DiscussionThreadScreen> {
  final TextEditingController _replyController = TextEditingController();
  bool _isPosting = false;

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _handlePostReply(Discussion discussion) async {
    if (_replyController.text.trim().isEmpty) return;

    final user = ref.read(currentUserProvider);
    final userData = ref.read(currentUserDataProvider).valueOrNull;

    if (user == null || userData == null) return;

    // Store content before clearing
    final content = _replyController.text.trim();

    // Optimistic UI: Clear field immediately for better UX
    _replyController.clear();
    setState(() => _isPosting = false);

    // Post in background (streams will auto-update)
    final repository = ref.read(clubsRepositoryProvider);
    repository.createReply(
      discussionId: widget.discussionId,
      authorId: user.uid,
      authorName: userData.displayName ?? user.phoneNumber ?? 'User',
      authorPhotoURL: userData.photoUrl,
      authorIsPremium: userData.isPremium,
      content: content,
    ).timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        final t = AppStrings.get(ref.read(localeProvider));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(t.discussionReplyTakingLong),
              backgroundColor: Theme.of(context).colorScheme.tertiary,
            ),
          );
        }
        throw Exception('Timeout');
      },
    ).catchError((e) {
      final t = AppStrings.get(ref.read(localeProvider));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${t.discussionReplyPostFailed}: ${e.toString().replaceAll('Exception: ', '')}',
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: t.retry,
              textColor: Colors.white,
              onPressed: () {
                _replyController.text = content;
              },
            ),
          ),
        );
      }
    });
  }

  Future<void> _handleDeleteDiscussion(Discussion discussion) async {
    final t = AppStrings.get(ref.read(localeProvider));
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.deleteDiscussionTitle),
        content: Text(t.deleteDiscussionConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: DiscussionUi.deleteColor,
            ),
            child: Text(t.delete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final repository = ref.read(clubsRepositoryProvider);
      await repository.deleteDiscussion(widget.discussionId);

      if (!mounted) return;

      // Navigate back to club detail
      context.pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t.discussionDeleted),
          backgroundColor: Theme.of(context).colorScheme.tertiary,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t.discussionFailedDelete),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _handleDeleteReply(Reply reply) async {
    final t = AppStrings.get(ref.read(localeProvider));
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.deleteReplyTitle),
        content: Text(t.deleteReplyConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: DiscussionUi.deleteColor,
            ),
            child: Text(t.delete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final repository = ref.read(clubsRepositoryProvider);
      await repository.deleteReply(
        replyId: reply.id,
        discussionId: widget.discussionId,
      );

      if (!mounted) return;

      ref.invalidate(discussionRepliesProvider(widget.discussionId));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t.replyDeleted),
          backgroundColor: Theme.of(context).colorScheme.tertiary,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t.replyFailedDelete),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.get(ref.watch(localeProvider));
    final discussionAsync = ref.watch(discussionDetailProvider(widget.discussionId));
    final repliesAsync = ref.watch(discussionRepliesProvider(widget.discussionId));
    final user = ref.watch(currentUserProvider);
    final userData = ref.watch(currentUserDataProvider).valueOrNull;
    final isMemberAsync = ref.watch(isClubMemberProvider(widget.clubId));

    return Scaffold(
      appBar: AppBar(
        title: Text(t.discussionScreenTitle),
        centerTitle: true,
      ),
      body: discussionAsync.when(
        data: (discussion) {
          if (discussion == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    t.discussionNotFound,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            );
          }

          final isMember = isMemberAsync.valueOrNull ?? false;
          final isAuthor = user?.uid == discussion.authorId;

          return Column(
            children: [
              // Scrollable content (Discussion + Replies)
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(discussionDetailProvider(widget.discussionId));
                    ref.invalidate(discussionRepliesProvider(widget.discussionId));
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Discussion Card
                        _DiscussionCard(
                          discussion: discussion,
                          isAuthor: isAuthor,
                          onDelete: () => _handleDeleteDiscussion(discussion),
                        ),

                        const Divider(height: 1),

                        // Replies Section Header
                        Padding(
                          padding: AppSpacing.screenPage,
                          child: Row(
                            children: [
                              SvgPicture.asset(
                                DiscussionAssets.reply,
                                width: 20,
                                height: 20,
                                colorFilter: const ColorFilter.mode(
                                  DiscussionUi.replyRowColor,
                                  BlendMode.srcIn,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  t.discussionReplies(discussion.repliesCount),
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: DiscussionUi.replyRowColor,
                                      ),
                                  textAlign: TextAlign.start,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Replies List
                        repliesAsync.when(
                          data: (replies) {
                            if (replies.isEmpty) {
                              return Padding(
                                padding: const EdgeInsets.all(32.0),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.chat_bubble_outline,
                                      size: 48,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant
                                          .withValues(alpha: 0.5),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      t.discussionNoRepliesYet,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      t.discussionBeFirstToReply,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant
                                                .withValues(alpha: 0.7),
                                          ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: replies.length,
                              itemBuilder: (context, index) {
                                final reply = replies[index];
                                final isReplyAuthor = user?.uid == reply.authorId;
                                return _ReplyCard(
                                  reply: reply,
                                  isAuthor: isReplyAuthor,
                                  onDelete: () => _handleDeleteReply(reply),
                                );
                              },
                            );
                          },
                          loading: () => ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: 3,
                            itemBuilder: (context, index) => const _ReplyCardSkeleton(),
                          ),
                          error: (error, stack) => Padding(
                            padding: AppSpacing.screenPage,
                            child: Text(
                              '${t.discussionErrorLoadingReplies}: $error',
                              textAlign: TextAlign.start,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 100), // Space for input field
                      ],
                    ),
                  ),
                ),
              ),

              // Reddit-style reply input field at bottom (only for members)
              if (isMember)
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          PremiumAvatar(
                            radius: 18,
                            photoUrl: userData?.photoUrl,
                          ),
                          const SizedBox(width: 12),
                          // Input field
                          Expanded(
                            child: TextField(
                              controller: _replyController,
                              decoration: InputDecoration(
                                hintText: t.discussionWriteReplyHint,
                                hintStyle: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant
                                      .withValues(alpha: 0.6),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: BorderSide(
                                    color: Theme.of(context).colorScheme.outline,
                                  ),
                                ),
                                filled: true,
                                fillColor: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.screenHorizontal,
                                  vertical: 10,
                                ),
                                isDense: true,
                              ),
                              maxLines: 3,
                              minLines: 1,
                              textCapitalization: TextCapitalization.sentences,
                              onChanged: (value) => setState(() {}),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Send button
                          IconButton(
                            onPressed: _isPosting ||
                                    _replyController.text.trim().isEmpty
                                ? null
                                : () => _handlePostReply(discussion),
                            icon: _isPosting
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Theme.of(context).colorScheme.primary,
                                      ),
                                    ),
                                  )
                                : SvgPicture.asset(
                                    DiscussionAssets.comment,
                                    width: 22,
                                    height: 22,
                                    colorFilter: ColorFilter.mode(
                                      _replyController.text.trim().isEmpty
                                          ? Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant
                                              .withValues(alpha: 0.3)
                                          : Theme.of(context).colorScheme.primary,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  _replyController.text.trim().isEmpty
                                      ? Colors.transparent
                                      : Theme.of(context)
                                          .colorScheme
                                          .primaryContainer
                                          .withValues(alpha: 0.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                t.discussionErrorLoading,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Discussion Card Widget
class _DiscussionCard extends ConsumerWidget {
  final Discussion discussion;
  final bool isAuthor;
  final VoidCallback onDelete;

  const _DiscussionCard({
    required this.discussion,
    required this.isAuthor,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final authorData = ref.watch(userDataByIdProvider(discussion.authorId)).valueOrNull;
    final photoUrl = (discussion.authorPhotoURL != null && discussion.authorPhotoURL!.isNotEmpty)
        ? discussion.authorPhotoURL
        : (authorData?.photoUrl != null && authorData!.photoUrl!.isNotEmpty ? authorData.photoUrl : null);
    final isPremium = discussion.authorIsPremium || (authorData?.isPremium ?? false);
    final metaColor = Theme.of(context).colorScheme.onSurfaceVariant;

    return Container(
      padding: AppSpacing.screenPage,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author info and timestamp
          Row(
            children: [
              PremiumAvatar(
                radius: 20,
                photoUrl: photoUrl,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            discussion.authorName,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isPremium) ...[
                          const SizedBox(width: 4),
                          const PremiumBadgeInline(size: 16),
                        ],
                      ],
                    ),
                    Text(
                      formatTimeAgo(discussion.createdAt, locale),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: metaColor,
                          ),
                    ),
                  ],
                ),
              ),
              if (isAuthor)
                DiscussionOverflowMenuButton(
                  t: t,
                  onDeleteChosen: () async {
                    onDelete();
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            discussion.content,
            textAlign: TextAlign.start,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

// Reply Card Widget
class _ReplyCard extends ConsumerWidget {
  final Reply reply;
  final bool isAuthor;
  final VoidCallback onDelete;

  const _ReplyCard({
    required this.reply,
    required this.isAuthor,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final authorData = ref.watch(userDataByIdProvider(reply.authorId)).valueOrNull;
    final photoUrl = (reply.authorPhotoURL != null && reply.authorPhotoURL!.isNotEmpty)
        ? reply.authorPhotoURL
        : (authorData?.photoUrl != null && authorData!.photoUrl!.isNotEmpty ? authorData.photoUrl : null);
    final isPremium = reply.authorIsPremium || (authorData?.isPremium ?? false);

    return Container(
      padding: AppSpacing.screenPage,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left indicator line
          Container(
            width: 2,
            constraints: const BoxConstraints(minHeight: 48),
            color: Theme.of(context).colorScheme.primaryContainer,
            margin: const EdgeInsetsDirectional.only(end: 12),
          ),
          // Reply content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Author info
                Row(
                  children: [
                    PremiumAvatar(
                      radius: 16,
                      photoUrl: photoUrl,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  reply.authorName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isPremium) ...[
                                const SizedBox(width: 4),
                                const PremiumBadgeInline(size: 14),
                              ],
                            ],
                          ),
                          Text(
                            formatTimeAgo(reply.createdAt, locale),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color:
                                      Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    if (isAuthor)
                      DiscussionOverflowMenuButton(
                        t: t,
                        onDeleteChosen: () async {
                          onDelete();
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                // Reply content
                Text(
                  reply.content,
                  textAlign: TextAlign.start,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Reply Card Skeleton
class _ReplyCardSkeleton extends StatelessWidget {
  const _ReplyCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.screenPage,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 2,
            height: 60,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            margin: const EdgeInsetsDirectional.only(end: 12),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 120,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 200,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
