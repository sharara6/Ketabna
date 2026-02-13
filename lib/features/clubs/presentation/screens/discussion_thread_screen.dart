import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/clubs/data/repositories/clubs_repository.dart';
import 'package:ketabna/features/clubs/domain/models/discussion_model.dart';
import 'package:ketabna/features/clubs/domain/models/reply_model.dart';
import 'package:ketabna/features/clubs/presentation/providers/clubs_provider.dart';
import 'package:timeago/timeago.dart' as timeago;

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
      authorName: userData.displayName ?? 'Anonymous',
      authorPhotoURL: userData.photoUrl,
      content: content,
    ).timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        // Timeout - show warning but don't fail completely
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Reply is taking longer than expected...'),
              backgroundColor: Theme.of(context).colorScheme.tertiary,
            ),
          );
        }
        throw Exception('Timeout');
      },
    ).catchError((e) {
      // Only show error if something actually went wrong
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to post reply: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () {
                // Restore the text for retry
                _replyController.text = content;
              },
            ),
          ),
        );
      }
    });
  }

  Future<void> _handleDeleteDiscussion(Discussion discussion) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Discussion'),
        content: const Text('Are you sure you want to delete this discussion?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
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
        const SnackBar(
          content: Text('Discussion deleted'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _handleDeleteReply(Reply reply) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Reply'),
        content: const Text('Are you sure you want to delete this reply?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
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
        const SnackBar(
          content: Text('Reply deleted'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final discussionAsync = ref.watch(discussionDetailProvider(widget.discussionId));
    final repliesAsync = ref.watch(discussionRepliesProvider(widget.discussionId));
    final user = ref.watch(currentUserProvider);
    final userData = ref.watch(currentUserDataProvider).valueOrNull;
    final isMemberAsync = ref.watch(isClubMemberProvider(widget.clubId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discussion'),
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
                    'Discussion not found',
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
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              Icon(
                                Icons.comment_outlined,
                                size: 20,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${discussion.repliesCount} ${discussion.repliesCount == 1 ? 'Reply' : 'Replies'}',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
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
                                      'No replies yet',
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
                                      'Be the first to reply!',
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
                            padding: const EdgeInsets.all(16.0),
                            child: Text(
                              'Error loading replies: $error',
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
                          // User avatar
                          CircleAvatar(
                            radius: 18,
                            backgroundImage: userData?.photoUrl != null &&
                                    userData!.photoUrl!.isNotEmpty
                                ? CachedNetworkImageProvider(userData.photoUrl!)
                                : null,
                            child: userData?.photoUrl == null ||
                                    userData!.photoUrl!.isEmpty
                                ? const Icon(Icons.person, size: 18)
                                : null,
                          ),
                          const SizedBox(width: 12),
                          // Input field
                          Expanded(
                            child: TextField(
                              controller: _replyController,
                              decoration: InputDecoration(
                                hintText: 'Write a reply...',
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
                                  horizontal: 16,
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
                                : Icon(
                                    Icons.send_rounded,
                                    color: _replyController.text.trim().isEmpty
                                        ? Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant
                                            .withValues(alpha: 0.3)
                                        : Theme.of(context).colorScheme.primary,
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
                'Error loading discussion',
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
class _DiscussionCard extends StatelessWidget {
  final Discussion discussion;
  final bool isAuthor;
  final VoidCallback onDelete;

  const _DiscussionCard({
    required this.discussion,
    required this.isAuthor,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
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
              CircleAvatar(
                radius: 20,
                backgroundImage: discussion.authorPhotoURL != null &&
                        discussion.authorPhotoURL!.isNotEmpty
                    ? CachedNetworkImageProvider(discussion.authorPhotoURL!)
                    : null,
                child: discussion.authorPhotoURL == null ||
                        discussion.authorPhotoURL!.isEmpty
                    ? const Icon(Icons.person, size: 20)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      discussion.authorName,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      timeago.format(discussion.createdAt),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              if (isAuthor)
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  color: Theme.of(context).colorScheme.error,
                  tooltip: 'Delete',
                ),
            ],
          ),
          const SizedBox(height: 12),
          // Discussion content
          Text(
            discussion.content,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

// Reply Card Widget
class _ReplyCard extends StatelessWidget {
  final Reply reply;
  final bool isAuthor;
  final VoidCallback onDelete;

  const _ReplyCard({
    required this.reply,
    required this.isAuthor,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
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
            height: null,
            color: Theme.of(context).colorScheme.primaryContainer,
            margin: const EdgeInsets.only(right: 12),
          ),
          // Reply content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Author info
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundImage: reply.authorPhotoURL != null &&
                              reply.authorPhotoURL!.isNotEmpty
                          ? CachedNetworkImageProvider(reply.authorPhotoURL!)
                          : null,
                      child: reply.authorPhotoURL == null ||
                              reply.authorPhotoURL!.isEmpty
                          ? const Icon(Icons.person, size: 16)
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reply.authorName,
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                          Text(
                            timeago.format(reply.createdAt),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color:
                                      Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    if (isAuthor)
                      IconButton(
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete_outline, size: 18),
                        color: Theme.of(context).colorScheme.error,
                        tooltip: 'Delete',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                // Reply content
                Text(
                  reply.content,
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
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 2,
            height: 60,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            margin: const EdgeInsets.only(right: 12),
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
