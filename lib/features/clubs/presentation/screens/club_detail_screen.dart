import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/constants/club_detail_assets.dart';
import 'package:ketabna/core/constants/discussion_assets.dart';
import 'package:ketabna/core/widgets/detail_screen_app_bar.dart';
import 'package:ketabna/core/widgets/discussion_overflow_menu_button.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/widgets/premium_avatar.dart';
import 'package:ketabna/core/widgets/premium_trial_modal.dart';
import 'package:ketabna/core/services/premium_trial_service.dart';
import 'package:ketabna/core/widgets/skeleton_loader.dart';
import 'package:ketabna/features/auth/domain/models/user_model.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/clubs/data/repositories/clubs_repository.dart';
import 'package:ketabna/features/clubs/domain/models/book_club_model.dart';
import 'package:ketabna/features/clubs/domain/models/discussion_model.dart';
import 'package:ketabna/features/clubs/presentation/providers/clubs_provider.dart';
import 'package:ketabna/features/clubs/presentation/utils/club_invite_share.dart';
import 'package:ketabna/core/utils/timeago_format.dart';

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

  PreferredSizeWidget _buildClubDetailAppBar(
    BuildContext context,
    AppStrings t, {
    required BookClub? club,
    required String? currentUserId,
    required bool showLeaveInMenu,
    required bool isClubOwner,
    VoidCallback? onLeaveClub,
    VoidCallback? onShareInvite,
    VoidCallback? onTogglePrivacy,
  }) {
    final theme = Theme.of(context);
    final showShare = club != null &&
        onShareInvite != null &&
        canShareClubInvite(club, currentUserId);
    final showPrivacyToggle =
        isClubOwner && club != null && onTogglePrivacy != null;
    final showMenu = showShare ||
        showPrivacyToggle ||
        (showLeaveInMenu && onLeaveClub != null);

    return buildDetailScreenAppBar(
      context,
      title: t.clubDetails,
      onBackPressed: () => context.pop(),
      trailing: SizedBox(
        width: 48,
        height: 48,
        child: showMenu
            ? PopupMenuButton<String>(
                color: AppTheme.surfaceColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                offset: const Offset(0, 8),
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.more_horiz,
                  color: theme.colorScheme.onSurface,
                ),
                itemBuilder: (context) => [
                  if (showShare)
                    PopupMenuItem<String>(
                      value: 'share',
                      child: Row(
                        children: [
                          Icon(
                            Icons.ios_share_rounded,
                            size: 20,
                            color: theme.colorScheme.onSurface,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            t.shareClubInvite,
                            style: TextStyle(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (showPrivacyToggle)
                    PopupMenuItem<String>(
                      value: 'privacy',
                      child: Row(
                        children: [
                          Icon(
                            club!.isPrivate
                                ? Icons.public_rounded
                                : Icons.lock_outline_rounded,
                            size: 20,
                            color: theme.colorScheme.onSurface,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            club.isPrivate ? t.makeClubPublic : t.makeClubPrivate,
                            style: TextStyle(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (showLeaveInMenu && onLeaveClub != null)
                    PopupMenuItem<String>(
                      value: 'leave',
                      child: Row(
                        children: [
                          const Icon(
                            Icons.logout_rounded,
                            size: 20,
                            color: Color(0xFFF34747),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            t.leaveClub,
                            style: const TextStyle(
                              color: Color(0xFFF34747),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                onSelected: (value) {
                  if (value == 'share') {
                    onShareInvite?.call();
                  } else if (value == 'privacy') {
                    onTogglePrivacy?.call();
                  } else if (value == 'leave') {
                    onLeaveClub?.call();
                  }
                },
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  Future<void> _shareClubInvite(BookClub club) async {
    final t = AppStrings.get(ref.read(localeProvider));
    try {
      await shareClubInvite(club: club, strings: t);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _handleTogglePrivacy(BookClub club) async {
    final user = ref.read(currentUserProvider);
    if (user == null || user.uid != club.creatorId) return;

    final t = AppStrings.get(ref.read(localeProvider));
    final makePrivate = !club.isPrivate;

    try {
      await ref.read(clubsRepositoryProvider).setClubPrivacy(
            clubId: club.id,
            creatorId: user.uid,
            isPrivate: makePrivate,
          );
      ref.invalidate(clubDetailProvider(widget.clubId));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            makePrivate ? t.clubPrivacyNowPrivate : t.clubPrivacyNowPublic,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _handleKickMember(BookClub club, String memberId) async {
    final user = ref.read(currentUserProvider);
    if (user == null || user.uid != club.creatorId) return;
    if (memberId == club.creatorId) return;

    final t = AppStrings.get(ref.read(localeProvider));
    final memberName =
        ref.read(userDataByIdProvider(memberId)).valueOrNull?.displayName?.trim();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.kickMemberTitle),
        content: Text(t.kickMemberConfirm(memberName ?? t.members)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(t.kickMember),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await ref.read(clubsRepositoryProvider).kickMember(
            clubId: club.id,
            creatorId: user.uid,
            memberId: memberId,
          );
      ref.invalidate(clubDetailProvider(widget.clubId));
      if (!mounted) return;
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.memberKicked)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _handleJoinLeave(BookClub club) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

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
              showPremiumTrialModal(
                context,
                ref,
                trigger: TrialTrigger.clubLimit,
                onActivated: () => _handleJoinLeave(club),
              );
            }
            return;
          }
        }

        // Join club
        await repository.joinClub(clubId: club.id, userId: user.uid);
        if (userData?.isTrial == true && userData?.trialActivatedAt != null) {
          await ref.read(premiumTrialServiceProvider).logTrialFeatureUsed(
                feature: 'unlimited_clubs',
                activatedAt: userData!.trialActivatedAt!,
              );
        }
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
    }    ).timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        final t = AppStrings.get(ref.read(localeProvider));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(t.clubDiscussionPostTakingLong),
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
              '${t.clubDiscussionPostFailed}: ${e.toString().replaceAll('Exception: ', '')}',
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: t.retry,
              textColor: Colors.white,
              onPressed: () {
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

    final clubForMenu = clubAsync.valueOrNull;
    final isClubOwner = currentUser != null &&
        clubForMenu != null &&
        clubForMenu.creatorId == currentUser.uid;
    final showLeaveInMenu = currentUser != null &&
        clubForMenu != null &&
        clubForMenu.memberIds.contains(currentUser.uid) &&
        !isClubOwner;
    final canShare = clubForMenu != null &&
        canShareClubInvite(clubForMenu, currentUser?.uid);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildClubDetailAppBar(
        context,
        t,
        club: clubForMenu,
        currentUserId: currentUser?.uid,
        isClubOwner: isClubOwner,
        showLeaveInMenu: showLeaveInMenu,
        onLeaveClub:
            showLeaveInMenu ? () => _handleJoinLeave(clubForMenu) : null,
        onShareInvite: canShare ? () => _shareClubInvite(clubForMenu) : null,
        onTogglePrivacy: isClubOwner && clubForMenu != null
            ? () => _handleTogglePrivacy(clubForMenu)
            : null,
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
                        ColoredBox(
                          color: AppTheme.surfaceColor,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _ClubHeader(
                                club: club,
                                t: t,
                                currentUserId: currentUser?.uid,
                                onKickMember: isClubOwner
                                    ? (memberId) =>
                                        _handleKickMember(club, memberId)
                                    : null,
                              ),
                              if (canShareClubInvite(club, currentUser?.uid) ||
                                  !isMember)
                                Padding(
                                  padding: AppSpacing.screenPage,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (!isMember)
                                        ElevatedButton.icon(
                                          onPressed: () =>
                                              _handleJoinLeave(club),
                                          icon: const Icon(Icons.group_add),
                                          label: Text(
                                            t.joinClub,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 16,
                                            ),
                                            backgroundColor: Theme.of(context)
                                                .colorScheme
                                                .primaryContainer,
                                            foregroundColor: Theme.of(context)
                                                .colorScheme
                                                .onPrimaryContainer,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            elevation: 2,
                                          ),
                                        ),
                                      if (canShareClubInvite(
                                        club,
                                        currentUser?.uid,
                                      )) ...[
                                        if (!isMember)
                                          const SizedBox(height: 8),
                                        OutlinedButton.icon(
                                          onPressed: () =>
                                              _shareClubInvite(club),
                                          icon: const Icon(
                                            Icons.ios_share_rounded,
                                          ),
                                          label: Text(t.shareClubInvite),
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 16,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              const Divider(height: 1),
                            ],
                          ),
                        ),

                        // Discussions Section Header
                        Padding(
                          padding: AppSpacing.screenPage,
                          child: Text(
                            t.clubDiscussionsTitle,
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
                                  t.clubNoDiscussionsYet,
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                      ),
                                ),
                                if (isMember) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    t.clubBeFirstDiscussion,
                                    style: const TextStyle(fontSize: 14),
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.screenHorizontal,
                            ),
                            itemCount: discussions.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 16),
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
                                        SnackBar(content: Text(t.discussionDeleted)),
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
                        loading: () => ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.screenHorizontal,
                          ),
                          itemCount: 3,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 16),
                          itemBuilder: (context, index) =>
                              const _DiscussionCardSkeleton(),
                        ),
                        error: (err, _) => Padding(
                          padding: AppSpacing.screenPage,
                          child: Text(
                            '${t.clubDiscussionsLoadError}: $err',
                            textAlign: TextAlign.start,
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
                          ),
                          const SizedBox(width: 12),
                          // Input field
                          Expanded(
                            child: TextField(
                              controller: _discussionController,
                              decoration: InputDecoration(
                                hintText: t.clubDiscussionInputHint,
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
                                : SvgPicture.asset(
                                    DiscussionAssets.comment,
                                    width: 22,
                                    height: 22,
                                    colorFilter: ColorFilter.mode(
                                      _discussionController.text.trim().isEmpty
                                          ? Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant
                                              .withValues(alpha: 0.3)
                                          : Theme.of(context).colorScheme.primary,
                                      BlendMode.srcIn,
                                    ),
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

void _showClubMembersDialog(
  BuildContext context,
  BookClub club,
  AppStrings t, {
  required String creatorId,
  Future<void> Function(String memberId)? onKickMember,
}) {
  final canKick = onKickMember != null;
  showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final maxH = MediaQuery.sizeOf(context).height * 0.6;
      final w = MediaQuery.sizeOf(context).width;
      return Dialog(
        backgroundColor: AppTheme.surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: SizedBox(
          width: w > 420 ? 400 : w - 48,
          height: maxH,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 4, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        t.members,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(dialogContext),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  itemCount: club.memberIds.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 4),
                  itemBuilder: (ctx, index) {
                    final memberId = club.memberIds[index];
                    return _ClubMemberDialogRow(
                      memberId: memberId,
                      creatorId: creatorId,
                      canKick: canKick && memberId != creatorId,
                      onKick: onKickMember,
                      ownerBadgeLabel: t.clubOwnerBadge,
                      kickLabel: t.kickMember,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _ClubMemberDialogRow extends ConsumerWidget {
  const _ClubMemberDialogRow({
    required this.memberId,
    required this.creatorId,
    required this.canKick,
    required this.ownerBadgeLabel,
    required this.kickLabel,
    this.onKick,
  });

  final String memberId;
  final String creatorId;
  final bool canKick;
  final String ownerBadgeLabel;
  final String kickLabel;
  final Future<void> Function(String memberId)? onKick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userDataByIdProvider(memberId)).valueOrNull;
    final name = _displayNameForMember(user);
    final photoUrl = user?.photoUrl;
    final isPremium = user?.isPremium ?? false;
    final isOwner = memberId == creatorId;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          PremiumAvatar(
            radius: 26,
            photoUrl: photoUrl,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isOwner) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      ownerBadgeLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                ],
                if (isPremium) ...[
                  const SizedBox(width: 6),
                  const PremiumBadgeInline(size: 18),
                ],
              ],
            ),
          ),
          if (canKick && onKick != null)
            IconButton(
              tooltip: kickLabel,
              icon: Icon(
                Icons.person_remove_outlined,
                color: Theme.of(context).colorScheme.error,
                size: 22,
              ),
              onPressed: () => onKick!(memberId),
            ),
        ],
      ),
    );
  }

  String _displayNameForMember(UserModel? user) {
    if (user == null) return '…';
    final d = user.displayName?.trim();
    if (d != null && d.isNotEmpty) return d;
    final p = user.phoneNumber?.trim();
    if (p != null && p.isNotEmpty) return p;
    final e = user.email.trim();
    if (e.isNotEmpty) return e;
    return 'User';
  }
}

class _MemberStackSlot extends ConsumerWidget {
  const _MemberStackSlot({
    required this.memberId,
    required this.radius,
  });

  final String memberId;
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userDataByIdProvider(memberId)).valueOrNull;
    final url = user?.photoUrl;

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.surfaceColor, width: 2),
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        backgroundImage: url != null && url.isNotEmpty
            ? CachedNetworkImageProvider(url)
            : null,
        child: url == null || url.isEmpty
            ? Icon(
                Icons.person_rounded,
                size: radius,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              )
            : null,
      ),
    );
  }
}

class _ClubMembersPreview extends ConsumerWidget {
  const _ClubMembersPreview({
    required this.club,
    required this.t,
    this.currentUserId,
    this.onKickMember,
  });

  final BookClub club;
  final AppStrings t;
  final String? currentUserId;
  final Future<void> Function(String memberId)? onKickMember;

  /// 24×24 logical px faces (radius 12), with slight horizontal overlap.
  static const double _avatarRadius = 12;
  /// [_MemberStackSlot] uses this border; total slot height = 2×radius + 2×border.
  static const double _avatarBorderWidth = 2;
  static const double _step = 15;

  static const double _stackHeight =
      2 * _avatarRadius + 2 * _avatarBorderWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (club.memberIds.isEmpty) return const SizedBox.shrink();

    final previewIds = club.memberIds.take(4).toList();
    final n = previewIds.length;
    final stackWidth = 2 * _avatarRadius + (n - 1) * _step;
    final metaColor = Theme.of(context).colorScheme.onSurfaceVariant;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showClubMembersDialog(
          context,
          club,
          t,
          creatorId: club.creatorId,
          onKickMember: onKickMember,
        ),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: stackWidth.toDouble(),
                height: _stackHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var i = 0; i < n; i++)
                      Positioned(
                        left: i * _step,
                        top: 0,
                        child: _MemberStackSlot(
                          memberId: previewIds[i],
                          radius: _avatarRadius,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                height: _stackHeight,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    t.membersCount(club.memberCount),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1,
                      color: metaColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClubHeader extends ConsumerWidget {
  const _ClubHeader({
    required this.club,
    required this.t,
    this.currentUserId,
    this.onKickMember,
  });

  final BookClub club;
  final AppStrings t;
  final String? currentUserId;
  final Future<void> Function(String memberId)? onKickMember;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      color: AppTheme.surfaceColor,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Club cover
                ClipRRect(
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
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                      ),
                      if (club.description.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          club.description,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF8B8B8B),
                            height: 1.5,
                          ),
                        ),
                      ],
                      if (club.genre != null || club.language.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 16,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (club.genre != null)
                              _SvgMetaChip(
                                assetPath: ClubDetailAssets.category,
                                label: t.genreOptionLabel(club.genre!),
                              ),
                            _SvgMetaChip(
                              assetPath: ClubDetailAssets.language,
                              label: t.clubLanguageOptionLabel(club.language),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      _ClubMembersPreview(
                        club: club,
                        t: t,
                        currentUserId: currentUserId,
                        onKickMember: onKickMember,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (club.bookTitle != null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Badge(
                    icon: Icons.menu_book_outlined,
                    label: club.bookTitle!,
                    context: context,
                  ),
                ],
              ),
            ],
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

class _SvgMetaChip extends StatelessWidget {
  const _SvgMetaChip({
    required this.assetPath,
    required this.label,
  });

  final String assetPath;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const accent = AppTheme.clubsCreateActionColor;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          assetPath,
          width: 14,
          height: 14,
          colorFilter: const ColorFilter.mode(accent, BlendMode.srcIn),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            height: 1.2,
            color: accent,
          ),
        ),
      ],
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
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final authorData = ref.watch(userDataByIdProvider(discussion.authorId)).valueOrNull;
    final photoUrl = (discussion.authorPhotoURL != null && discussion.authorPhotoURL!.isNotEmpty)
        ? discussion.authorPhotoURL
        : (authorData?.photoUrl != null && authorData!.photoUrl!.isNotEmpty ? authorData.photoUrl : null);
    final isPremium = discussion.authorIsPremium || (authorData?.isPremium ?? false);
    final metaColor = Theme.of(context).colorScheme.onSurfaceVariant;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: AppSpacing.screenPage,
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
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
                        style: TextStyle(
                          fontSize: 12,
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
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(t.deleteDiscussionTitle),
                          content: Text(t.deleteDiscussionConfirm),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text(t.cancel),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              style: TextButton.styleFrom(
                                foregroundColor: DiscussionUi.deleteColor,
                              ),
                              child: Text(t.delete),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true && context.mounted) {
                        onDelete();
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              discussion.content,
              textAlign: TextAlign.start,
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                SvgPicture.asset(
                  DiscussionAssets.reply,
                  width: 16,
                  height: 16,
                  colorFilter: const ColorFilter.mode(
                    DiscussionUi.replyRowColor,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    t.discussionReplies(discussion.repliesCount),
                    textAlign: TextAlign.start,
                    style: const TextStyle(
                      fontSize: 13,
                      color: DiscussionUi.replyRowColor,
                    ),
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
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: AppSpacing.screenPage,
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
