import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/services/premium_trial_service.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/utils/app_icons.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/messaging/data/repositories/messaging_repository.dart';
import 'package:ketabna/features/swap_requests/domain/models/swap_request_model.dart';
import 'package:ketabna/features/swap_requests/presentation/providers/swap_requests_provider.dart';
import 'package:ketabna/features/swap_requests/presentation/widgets/swap_pair_avatars.dart';
import 'package:ketabna/features/swap_requests/presentation/widgets/swap_request_status_chip.dart';
import 'package:ketabna/features/moderation/data/repositories/block_repository.dart';
import 'package:ketabna/features/moderation/domain/models/report_context_type.dart';
import 'package:ketabna/features/moderation/presentation/providers/moderation_provider.dart';
import 'package:ketabna/features/moderation/presentation/widgets/report_user_sheet.dart';

class SwapRequestDetailScreen extends ConsumerStatefulWidget {
  const SwapRequestDetailScreen({super.key, required this.requestId});

  final String requestId;

  @override
  ConsumerState<SwapRequestDetailScreen> createState() =>
      _SwapRequestDetailScreenState();
}

class _SwapRequestDetailScreenState extends ConsumerState<SwapRequestDetailScreen> {
  bool _cancellingSwap = false;

  Future<void> _blockOtherUser({
    required String otherId,
    required String otherName,
    String? otherPhoto,
    required AppStrings t,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.blockUser),
        content: Text(t.blockUserConfirm(otherName)),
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
    if (confirmed != true || !mounted) return;

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    try {
      await ref.read(blockRepositoryProvider).blockUser(
            blockerId: user.uid,
            blockedUserId: otherId,
            displayName: otherName,
            photoUrl: otherPhoto,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.userBlocked)),
      );
      context.pop();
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

  Future<void> _runCancelSwap(SwapRequestModel request) async {
    if (_cancellingSwap) return;
    final t = AppStrings.get(ref.read(localeProvider));
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.cancelSwap),
        content: Text(t.cancelSwapConfirm),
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
            child: Text(t.cancelSwap),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _cancellingSwap = true);
    try {
      await ref.read(swapRequestsRepositoryProvider).cancelSwap(requestId: request.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.swapCancelledMessage)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _cancellingSwap = false);
    }
  }

  PreferredSizeWidget _buildAppBar({
    required AppStrings t,
    required ThemeData theme,
    SwapRequestModel? request,
    String? uid,
  }) {
    final statusBar = MediaQuery.paddingOf(context).top;
    const appBarTopGap = 38.0;

    final canAccess = request != null &&
        uid != null &&
        (uid == request.ownerId || uid == request.requesterId);
    final accepted = canAccess && request.status == SwapRequestStatus.accepted;
    final showOpenChat = accepted &&
        request.conversationId != null &&
        request.conversationId!.trim().isNotEmpty;
    final showCancelSwap = accepted;

    Widget? trailing;
    if (canAccess) {
      final r = request!;
      final u = uid!;
      final otherId = u == r.ownerId ? r.requesterId : r.ownerId;
      final otherName = u == r.ownerId ? r.requesterName : r.ownerName;
      final otherPhoto = u == r.ownerId ? r.requesterPhoto : r.ownerPhoto;
      final isOtherBlocked = ref.watch(isUserBlockedProvider(otherId));

      trailing = _cancellingSwap
          ? const Padding(
              padding: EdgeInsetsDirectional.only(end: 8),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          : PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) async {
                if (value == 'report') {
                  final submitted = await showReportUserSheet(
                    context: context,
                    ref: ref,
                    reportedUserId: otherId,
                    reportedUserName: otherName,
                    contextType: ReportContextType.swapRequest,
                    contextId: r.id,
                  );
                  if (submitted && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(t.reportSubmitted)),
                    );
                  }
                } else if (value == 'block') {
                  await _blockOtherUser(
                    otherId: otherId,
                    otherName: otherName,
                    otherPhoto: otherPhoto,
                    t: t,
                  );
                } else if (value == 'chat' && showOpenChat) {
                  context.push(AppRoutes.chat(r.conversationId!));
                } else if (value == 'cancel') {
                  _runCancelSwap(r);
                }
              },
              itemBuilder: (ctx) {
                final scheme = Theme.of(ctx).colorScheme;
                return <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'report',
                    child: Row(
                      children: [
                        Icon(Icons.flag_outlined,
                            size: 20, color: scheme.onSurface),
                        const SizedBox(width: 12),
                        Expanded(child: Text(t.reportUser)),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'block',
                    enabled: !isOtherBlocked,
                    child: Row(
                      children: [
                        Icon(Icons.block, size: 20, color: scheme.error),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            isOtherBlocked ? t.userAlreadyBlocked : t.blockUser,
                            style: TextStyle(
                              color: scheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (showOpenChat || showCancelSwap)
                    const PopupMenuDivider(),
                  if (showOpenChat)
                    PopupMenuItem<String>(
                      value: 'chat',
                      child: Row(
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 20,
                            color: scheme.onSurface,
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Text(t.openChat)),
                        ],
                      ),
                    ),
                  if (showCancelSwap)
                    PopupMenuItem<String>(
                      value: 'cancel',
                      child: Row(
                        children: [
                          Icon(
                            Icons.cancel_outlined,
                            size: 20,
                            color: scheme.error,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              t.cancelSwap,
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

    return PreferredSize(
      preferredSize: Size.fromHeight(statusBar + appBarTopGap + kToolbarHeight),
      child: Material(
        color: theme.colorScheme.surface,
        elevation: 0,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: statusBar),
            const SizedBox(height: appBarTopGap),
            SizedBox(
              height: kToolbarHeight,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: IconButton(
                      icon: const Icon(AppIcons.back),
                      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                      onPressed: () => context.pop(),
                    ),
                  ),
                  Text(
                    t.swapRequestDetails,
                    style: theme.appBarTheme.titleTextStyle ??
                        theme.textTheme.titleLarge?.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  if (trailing != null)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: trailing,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.get(ref.watch(localeProvider));
    final locale = ref.watch(localeProvider);
    final theme = Theme.of(context);
    final asyncRequest = ref.watch(swapRequestProvider(widget.requestId));
    final uid = ref.watch(currentUserProvider)?.uid;

    return asyncRequest.when(
      data: (request) {
        return Scaffold(
          backgroundColor: AppTheme.homeScreenBackground,
          appBar: _buildAppBar(t: t, theme: theme, request: request, uid: uid),
          body: _buildBody(
            request: request,
            uid: uid,
            t: t,
            locale: locale,
            theme: theme,
          ),
        );
      },
      loading: () => Scaffold(
        backgroundColor: AppTheme.homeScreenBackground,
        appBar: _buildAppBar(t: t, theme: theme, request: null, uid: uid),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: AppTheme.homeScreenBackground,
        appBar: _buildAppBar(t: t, theme: theme, request: null, uid: uid),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Text(e.toString()),
          ),
        ),
      ),
    );
  }

  Widget _buildBody({
    required SwapRequestModel? request,
    required String? uid,
    required AppStrings t,
    required Locale locale,
    required ThemeData theme,
  }) {
    if (request == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Text(
            t.swapRequestNotFound,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }
    if (uid == null || (uid != request.ownerId && uid != request.requesterId)) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Text(
            t.swapRequestAccessDenied,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    final isOwner = uid == request.ownerId;
    final partnerName = isOwner ? request.requesterName : request.ownerName;
    final partnerPhoto = isOwner ? request.requesterPhoto : request.ownerPhoto;
    final myPhoto = ref.watch(currentUserDataProvider).valueOrNull?.photoUrl;
    final dateStr = DateFormat.yMMMd(locale.toString()).add_Hm().format(request.createdAt);

    final hasBottomCta = request.status == SwapRequestStatus.accepted ||
        (isOwner && request.status == SwapRequestStatus.pending);
    final bottomScrollPadding =
        hasBottomCta ? AppSpacing.xl : AppSpacing.xxl;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.lg,
        AppSpacing.screenHorizontal,
        bottomScrollPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwapPairAvatars(
                frontPhotoUrl: partnerPhoto,
                backPhotoUrl: myPhoto,
                backgroundColor: theme.colorScheme.primaryContainer,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.youAndPerson(partnerName),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${t.swapRequestedOn} · $dateStr',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (request.distance > 0) ...[
                Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  '${request.distance.toStringAsFixed(0)} km',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SwapRequestStatusChip(theme: theme, status: request.status, t: t),
            ],
          ),
          if (request.status == SwapRequestStatus.declined &&
              request.declineReason != null &&
              request.declineReason!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              request.declineReason!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (request.message.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              t.swapRequestNoteHeading,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              request.message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          _DetailBookSection(
            label: t.requestedBookLabel,
            coverUrl: request.requestedBookCover,
            title: request.requestedBookTitle,
            bookId: request.requestedBookId,
          ),
          const SizedBox(height: AppSpacing.xl),
          _DetailBookSection(
            label: t.offeredBookLabel,
            coverUrl: request.offeredBookCover,
            title: request.offeredBookTitle,
            bookId: request.offeredBookId,
          ),
          const SizedBox(height: AppSpacing.xl),
          if (isOwner && request.status == SwapRequestStatus.pending)
            _ReceivedOwnerActions(request: request, t: t)
          else if (request.status == SwapRequestStatus.accepted)
            _SwapCompletionSection(
              request: request,
              currentUserId: uid,
              partnerName: partnerName,
              t: t,
            )
          else if (request.status == SwapRequestStatus.completed) ...[
            _CompletedBanner(t: t, theme: theme),
          ] else if (request.status == SwapRequestStatus.cancelled) ...[
            _CancelledBanner(t: t, theme: theme),
          ],
        ],
      ),
    );
  }
}

class _DetailBookSection extends StatelessWidget {
  const _DetailBookSection({
    required this.label,
    required this.coverUrl,
    required this.title,
    required this.bookId,
  });

  final String label;
  final String coverUrl;
  final String title;
  final String bookId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Material(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: bookId.isEmpty ? null : () => context.push(AppRoutes.bookDetail(bookId)),
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    child: coverUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: coverUrl,
                            width: 88,
                            height: 120,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              width: 88,
                              height: 120,
                              color: theme.colorScheme.surfaceContainerHighest,
                              child: const Center(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              ),
                            ),
                            errorWidget: (_, __, ___) => _bookPlaceholder(theme),
                          )
                        : _bookPlaceholder(theme),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _bookPlaceholder(ThemeData theme) {
    return Container(
      width: 88,
      height: 120,
      color: theme.colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.menu_book,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _CompletedBanner extends StatelessWidget {
  const _CompletedBanner({required this.t, required this.theme});

  final AppStrings t;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppTheme.swapStatusCompleted.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle,
            color: AppTheme.swapStatusCompleted,
            size: 24,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              t.swapCompletedMessage,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.swapStatusCompleted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CancelledBanner extends StatelessWidget {
  const _CancelledBanner({required this.t, required this.theme});

  final AppStrings t;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppTheme.swapStatusCancelled.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cancel_outlined,
            color: AppTheme.swapStatusCancelled,
            size: 24,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              t.swapCancelledMessage,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.swapStatusCancelled,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SwapCompletionSection extends ConsumerStatefulWidget {
  const _SwapCompletionSection({
    required this.request,
    required this.currentUserId,
    required this.partnerName,
    required this.t,
  });

  final SwapRequestModel request;
  final String currentUserId;
  final String partnerName;
  final AppStrings t;

  @override
  ConsumerState<_SwapCompletionSection> createState() =>
      _SwapCompletionSectionState();
}

class _SwapCompletionSectionState extends ConsumerState<_SwapCompletionSection> {
  bool _confirming = false;

  bool get _isRequester => widget.currentUserId == widget.request.requesterId;
  bool get _iHaveConfirmed =>
      _isRequester ? widget.request.completedByRequester : widget.request.completedByOwner;
  bool get _partnerHasConfirmed =>
      _isRequester ? widget.request.completedByOwner : widget.request.completedByRequester;

  Future<void> _confirmCompletion() async {
    if (_confirming) return;
    setState(() => _confirming = true);
    try {
      await ref.read(swapRequestsRepositoryProvider).confirmCompletionByUser(
            requestId: widget.request.id,
            userId: widget.currentUserId,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.t.youHaveConfirmed)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _confirming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = _confirming;

    if (_iHaveConfirmed) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Row(
          children: [
            Icon(Icons.hourglass_bottom, color: theme.colorScheme.primary, size: 24),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.t.youHaveConfirmed,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  if (!_partnerHasConfirmed) ...[
                    const SizedBox(height: 2),
                    Text(
                      widget.t.waitingForToConfirm(widget.partnerName),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: busy ? null : _confirmCompletion,
        icon: _confirming
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.check_circle_outline, size: 20),
        label: Text(widget.t.markAsComplete),
      ),
    );
  }
}

class _ReceivedOwnerActions extends ConsumerStatefulWidget {
  const _ReceivedOwnerActions({required this.request, required this.t});

  final SwapRequestModel request;
  final AppStrings t;

  @override
  ConsumerState<_ReceivedOwnerActions> createState() => _ReceivedOwnerActionsState();
}

class _ReceivedOwnerActionsState extends ConsumerState<_ReceivedOwnerActions> {
  bool _accepting = false;
  bool _declining = false;

  Future<void> _accept() async {
    if (_accepting || _declining) return;
    final user = ref.read(currentUserProvider);
    final userData = ref.read(currentUserDataProvider).valueOrNull;
    if (user == null || userData == null) return;

    setState(() => _accepting = true);
    try {
      final messagingRepo = ref.read(messagingRepositoryProvider);
      final swapRepo = ref.read(swapRequestsRepositoryProvider);
      final ownerName = userData.displayName?.trim().isNotEmpty == true
          ? userData.displayName!
          : (user.phoneNumber ?? 'User');
      final tEn = AppStrings.get(const Locale('en'));
      final tAr = AppStrings.get(const Locale('ar'));
      final requestedTitle = widget.request.requestedBookTitle;
      final offeredTitle = widget.request.offeredBookTitle;
      final conversationId = await messagingRepo.startOrOpenConversation(
        currentUserId: user.uid,
        currentUserName: ownerName,
        currentUserPhoto: userData.photoUrl,
        currentUserIsPremium: userData.isPremium,
        otherUserId: widget.request.requesterId,
        otherUserName: widget.request.requesterName,
        otherUserPhoto: widget.request.requesterPhoto,
        otherUserIsPremium: false,
        initialMessages: [
          tEn.coordinateMeetupWithBooksEn(requestedTitle, offeredTitle),
          tAr.coordinateMeetupWithBooksAr(requestedTitle, offeredTitle),
        ],
        requestedBookId: widget.request.requestedBookId,
        requestedBookTitle: widget.request.requestedBookTitle,
        offeredBookTitles: [widget.request.offeredBookTitle],
        accepted: true,
      );
      await swapRepo.acceptRequest(
        requestId: widget.request.id,
        conversationId: conversationId,
        requesterId: widget.request.requesterId,
        ownerName: ownerName,
        ownerPhotoURL: userData.photoUrl,
        bookTitle: widget.request.requestedBookTitle,
      );
      if (userData.isTrial && userData.trialActivatedAt != null) {
        await ref.read(premiumTrialServiceProvider).logTrialFeatureUsed(
              feature: 'unlimited_messages',
              activatedAt: userData.trialActivatedAt!,
            );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.t.swapAcceptedWithCheck)),
      );
      context.push(AppRoutes.chat(conversationId));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _accepting = false);
    }
  }

  Future<void> _showDeclineReasonAndDecline() async {
    if (_declining || _accepting) return;
    final reason = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final theme = Theme.of(context);
        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: 24 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.t.declineReason,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    title: Text(widget.t.declineReasonLocation),
                    onTap: () => Navigator.pop(ctx, widget.t.declineReasonLocation),
                  ),
                  ListTile(
                    title: Text(widget.t.declineReasonBookPreference),
                    onTap: () => Navigator.pop(ctx, widget.t.declineReasonBookPreference),
                  ),
                  ListTile(
                    title: Text(widget.t.declineReasonAlreadySwapped),
                    onTap: () => Navigator.pop(ctx, widget.t.declineReasonAlreadySwapped),
                  ),
                  const Divider(),
                  ListTile(
                    title: Text(widget.t.decline),
                    onTap: () => Navigator.pop(ctx, ''),
                  ),
                  ListTile(
                    title: Text(widget.t.cancel),
                    onTap: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (reason == null && !mounted) return;
    if (reason == null) return;
    setState(() => _declining = true);
    try {
      final userData = ref.read(currentUserDataProvider).valueOrNull;
      final user = ref.read(currentUserProvider);
      final ownerDisplayName = userData?.displayName?.trim().isNotEmpty == true
          ? userData!.displayName!
          : (user?.phoneNumber ?? 'User');
      await ref.read(swapRequestsRepositoryProvider).declineRequest(
            requestId: widget.request.id,
            declineReason: reason,
            requesterId: widget.request.requesterId,
            ownerName: ownerDisplayName,
            ownerPhotoURL: userData?.photoUrl,
            bookTitle: widget.request.requestedBookTitle,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.t.statusDeclined)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _declining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: _accepting ? null : _accept,
            icon: _accepting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check, size: 20),
            label: Text(widget.t.accept),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _declining ? null : _showDeclineReasonAndDecline,
            icon: _declining
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.close, size: 20),
            label: Text(widget.t.decline),
          ),
        ),
      ],
    );
  }
}
