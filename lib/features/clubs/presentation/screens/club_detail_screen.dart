import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/widgets/premium_avatar.dart';
import 'package:ketabna/core/widgets/premium_upgrade_modal.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
import 'package:ketabna/core/widgets/skeleton_loader.dart';
import 'package:ketabna/features/auth/domain/models/user_model.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/clubs/data/repositories/clubs_repository.dart';
import 'package:ketabna/features/messaging/data/repositories/messaging_repository.dart';
import 'package:ketabna/features/messaging/presentation/providers/messaging_provider.dart';
import 'package:ketabna/features/clubs/domain/models/book_club_model.dart';
import 'package:ketabna/features/clubs/domain/models/discussion_model.dart';
import 'package:ketabna/features/clubs/presentation/providers/clubs_provider.dart';
import 'package:timeago/timeago.dart' as timeago;

class ClubDetailScreen extends ConsumerStatefulWidget {
  final String clubId;

  const ClubDetailScreen({super.key, required this.clubId});

  @override
  ConsumerState<ClubDetailScreen> createState() => _ClubDetailScreenState();
}

class _ClubDetailScreenState extends ConsumerState<ClubDetailScreen> {
  final _discussionController = TextEditingController();
  bool _isPosting = false;

  @override
  void dispose() {
    _discussionController.dispose();
    super.dispose();
  }

  Future<void> _handleJoinLeave(BookClub club) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final t = AppStrings.get(ref.read(localeProvider));
    final repository = ref.read(clubsRepositoryProvider);
    final isMember = club.memberIds.contains(user.uid);

    try {
      if (isMember) {
        // Leave club
        await repository.leaveClub(clubId: club.id, userId: user.uid);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Left the club')),
          );
        }
      } else {
        // Check if free user has reached club limit
        final userData = ref.read(currentUserDataProvider).valueOrNull;
        if (userData != null && !userData.isPremium) {
          final clubsCount = await repository.getUserClubsCount(user.uid);
          if (clubsCount >= AppConstants.freeUserClubLimit) {
            if (mounted) {
              showPremiumUpgradeModal(context, ref);
            }
            return;
          }
        }

        // Join club
        await repository.joinClub(clubId: club.id, userId: user.uid);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Joined the club!')),
          );
        }
      }

      // Refresh club data
      ref.invalidate(clubDetailProvider(widget.clubId));
      ref.invalidate(isClubMemberProvider(widget.clubId));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _openChatWithMember(
    BuildContext context,
    WidgetRef ref,
    String currentUserId,
    UserModel currentUserData,
    String otherUserId,
  ) async {
    final otherData = await ref.read(userDataByIdProvider(otherUserId).future);
    if (otherData == null || !context.mounted) return;

    final user = ref.read(currentUserProvider);
    if (user == null || !context.mounted) return;

    try {
      final messagingRepo = ref.read(messagingRepositoryProvider);
      final conversationId = await messagingRepo.startOrOpenConversation(
        currentUserId: currentUserId,
        currentUserName: currentUserData.displayName ?? user.phoneNumber ?? 'User',
        currentUserPhoto: currentUserData.photoUrl,
        currentUserIsPremium: currentUserData.isPremium,
        otherUserId: otherUserId,
        otherUserName: otherData.displayName ?? 'User',
        otherUserPhoto: otherData.photoUrl,
        otherUserIsPremium: otherData.isPremium,
      );
      if (!context.mounted) return;
      context.push(AppRoutes.chat(conversationId));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to open chat: ${e.toString().replaceAll('Exception: ', '')}'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _handlePostDiscussion(BookClub club) async {
    if (_discussionController.text.trim().isEmpty) return;

    final user = ref.read(currentUserProvider);
    final userData = ref.read(currentUserDataProvider).valueOrNull;

    if (user == null || userData == null) return;

    // Store content before clearing
    final content = _discussionController.text.trim();

    // Optimistic UI: Clear field immediately for better UX
    _discussionController.clear();
    setState(() => _isPosting = false);
    
    // Post in background
    final repository = ref.read(clubsRepositoryProvider);
    repository.createDiscussion(
      clubId: club.id,
      authorId: user.uid,
      authorName: userData.displayName ?? user.phoneNumber ?? 'User',
      authorPhotoURL: userData.photoUrl,
      authorIsPremium: userData.isPremium,
      content: content,
    ).then((_) {
      // Success - refresh to show the new discussion
      if (mounted) {
        ref.invalidate(clubDiscussionsProvider(widget.clubId));
      }
    }).timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        // Timeout - show warning but don't fail completely
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Discussion is taking longer than expected...'),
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
            content: Text('Failed to post discussion: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () {
                // Restore the text for retry
                _discussionController.text = content;
              },
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final clubAsync = ref.watch(clubDetailProvider(widget.clubId));
    final discussionsAsync = ref.watch(clubDiscussionsProvider(widget.clubId));
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Club Details'),
        actions: const [LanguageSwitcher()],
      ),
      body: clubAsync.when(
        data: (BookClub? club) {
          if (club == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Club not found'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.pop(),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            );
          }

          final isMember = currentUser != null && club.memberIds.contains(currentUser.uid);
          final userData = ref.watch(currentUserDataProvider).valueOrNull;

          return Column(
            children: [
              // Scrollable content
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(clubDetailProvider(widget.clubId));
                    ref.invalidate(clubDiscussionsProvider(widget.clubId));
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Club Header
                        _ClubHeader(club: club, t: t),
                        
                        // Join/Leave Button
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: ElevatedButton.icon(
                            onPressed: () => _handleJoinLeave(club),
                            icon: Icon(isMember ? Icons.exit_to_app : Icons.group_add),
                            label: Text(
                              isMember ? 'Leave Club' : 'Join Club',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: isMember
                                  ? Theme.of(context).colorScheme.errorContainer
                                  : Theme.of(context).colorScheme.primaryContainer,
                              foregroundColor: isMember
                                  ? Theme.of(context).colorScheme.onErrorContainer
                                  : Theme.of(context).colorScheme.onPrimaryContainer,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                          ),
                        ),

                        // Members (only for members; Message opens chat - same club allowed)
                        if (isMember && club.memberIds.isNotEmpty) ...[
                          const Divider(height: 1),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                            child: Text(
                              t.members,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              children: [
                                for (final memberId in club.memberIds)
                                  if (memberId != currentUser?.uid)
                                    _ClubMemberTile(
                                      memberId: memberId,
                                      onMessage: () => _openChatWithMember(
                                        context,
                                        ref,
                                        currentUser!.uid,
                                        userData!,
                                        memberId,
                                      ),
                                    ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],

                        const Divider(height: 1),

                        // Discussions Section Header
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            'Discussions',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),

                        // Discussions List
                        discussionsAsync.when(
                    data: (List<Discussion> discussions) {
                      if (discussions.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.forum_outlined,
                                  size: 64,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant
                                      .withValues(alpha: 0.5),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No discussions yet',
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                      ),
                                ),
                                if (isMember) ...[
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Be the first to start a discussion!',
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }

                          return ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: discussions.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final discussion = discussions[index];
                              return _DiscussionCard(
                                discussion: discussion,
                                isAuthor: currentUser?.uid == discussion.authorId,
                                onTap: () {
                                  context.push(
                                    AppRoutes.discussionThread(
                                      widget.clubId,
                                      discussion.id,
                                    ),
                                  );
                                },
                                onDelete: () async {
                                  try {
                                    final repository = ref.read(clubsRepositoryProvider);
                                    await repository.deleteDiscussion(discussion.id);
                                    ref.invalidate(clubDiscussionsProvider(widget.clubId));
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Discussion deleted')),
                                      );
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Error: $e'),
                                          backgroundColor: Theme.of(context).colorScheme.error,
                                        ),
                                      );
                                    }
                                  }
                                },
                              );
                            },
                          );
                        },
                        loading: () => ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: 3,
                          itemBuilder: (context, index) => const _DiscussionCardSkeleton(),
                        ),
                        error: (err, _) => Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            'Error loading discussions: $err',
                            style: TextStyle(color: Theme.of(context).colorScheme.error),
                          ),
                        ),
                      ),

                        const SizedBox(height: 100), // Space for input field
                      ],
                    ),
                  ),
                ),
              ),
              
              // Reddit-style input field at bottom (only for members)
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
                            isPremium: userData?.isPremium ?? false,
                          ),
                          const SizedBox(width: 12),
                          // Input field
                          Expanded(
                            child: TextField(
                              controller: _discussionController,
                              decoration: InputDecoration(
                                hintText: 'Share your thoughts...',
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
                                    _discussionController.text.trim().isEmpty
                                ? null
                                : () => _handlePostDiscussion(club),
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
                                    color: _discussionController.text.trim().isEmpty
                                        ? Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant
                                            .withValues(alpha: 0.3)
                                        : Theme.of(context).colorScheme.primary,
                                  ),
                            style: IconButton.styleFrom(
                              backgroundColor: _discussionController.text.trim().isEmpty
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
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Error: $err',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(clubDetailProvider(widget.clubId)),
                child: Text(t.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClubHeader extends StatelessWidget {
  const _ClubHeader({required this.club, required this.t});

  final BookClub club;
  final AppStrings t;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primaryContainer,
            Theme.of(context).colorScheme.secondaryContainer,
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Club cover
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: club.coverImageURL != null && club.coverImageURL!.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: club.coverImageURL!,
                            width: 100,
                            height: 140,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => SkeletonLoader(
                              child: Container(
                                width: 100,
                                height: 140,
                                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                              ),
                            ),
                            errorWidget: (_, __, ___) => _coverPlaceholder(context),
                          )
                        : _coverPlaceholder(context),
                  ),
                ),
                const SizedBox(width: 16),
                // Club info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        club.name,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.people,
                            size: 16,
                            color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${club.memberCount} members',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              club.description,
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (club.genre != null)
                  _Badge(
                    icon: Icons.category_outlined,
                    label: t.genreOptionLabel(club.genre!),
                    context: context,
                  ),
                if (club.bookTitle != null)
                  _Badge(
                    icon: Icons.menu_book_outlined,
                    label: club.bookTitle!,
                    context: context,
                  ),
                _Badge(
                  icon: Icons.language_outlined,
                  label: club.language,
                  context: context,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _coverPlaceholder(BuildContext context) {
    return Container(
      width: 100,
      height: 140,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.groups,
        size: 50,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _ClubMemberTile extends ConsumerWidget {
  const _ClubMemberTile({
    required this.memberId,
    required this.onMessage,
  });

  final String memberId;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memberData = ref.watch(userDataByIdProvider(memberId)).valueOrNull;
    final name = memberData?.displayName ?? 'User';
    final photoUrl = memberData?.photoUrl;
    final isPremium = memberData?.isPremium ?? false;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
      leading: PremiumAvatar(
        radius: 22,
        photoUrl: photoUrl,
        isPremium: isPremium,
      ),
      title: Text(
        name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.message_outlined),
        tooltip: AppStrings.get(ref.watch(localeProvider)).openChat,
        onPressed: onMessage,
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.icon,
    required this.label,
    required this.context,
  });

  final IconData icon;
  final String label;
  final BuildContext context;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscussionCard extends ConsumerWidget {
  const _DiscussionCard({
    required this.discussion,
    required this.isAuthor,
    required this.onDelete,
    required this.onTap,
  });

  final Discussion discussion;
  final bool isAuthor;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authorData = ref.watch(userDataByIdProvider(discussion.authorId)).valueOrNull;
    final photoUrl = (discussion.authorPhotoURL != null && discussion.authorPhotoURL!.isNotEmpty)
        ? discussion.authorPhotoURL
        : (authorData?.photoUrl != null && authorData!.photoUrl!.isNotEmpty ? authorData.photoUrl : null);
    final isPremium = discussion.authorIsPremium || (authorData?.isPremium ?? false);

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                PremiumAvatar(
                  radius: 20,
                  photoUrl: photoUrl,
                  isPremium: isPremium,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        discussion.authorName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        timeago.format(discussion.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isAuthor)
                  IconButton(
                    onPressed: () {
                      showDialog<void>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete Discussion'),
                          content: const Text('Are you sure you want to delete this discussion?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                onDelete();
                              },
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.delete_outline, size: 20),
                    color: Theme.of(context).colorScheme.error,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              discussion.content,
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.comment_outlined,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  '${discussion.repliesCount} replies',
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _DiscussionCardSkeleton extends StatelessWidget {
  const _DiscussionCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SkeletonLoader(
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonLoader(
                        child: Container(
                          height: 14,
                          width: 120,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SkeletonLoader(
                        child: Container(
                          height: 12,
                          width: 80,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SkeletonLoader(
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
