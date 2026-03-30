import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/messaging/data/repositories/messaging_repository.dart';
import 'package:ketabna/features/swap_requests/domain/models/swap_request_model.dart';
import 'package:ketabna/features/swap_requests/presentation/providers/swap_requests_provider.dart';
import 'package:ketabna/features/swap_requests/presentation/widgets/swap_pair_avatars.dart';
import 'package:ketabna/features/swap_requests/presentation/widgets/swap_request_status_chip.dart';

class SwapRequestDetailScreen extends ConsumerWidget {
  const SwapRequestDetailScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.get(ref.watch(localeProvider));
    final locale = ref.watch(localeProvider);
    final theme = Theme.of(context);
    final chevronBack = Directionality.of(context) == TextDirection.rtl
        ? Icons.chevron_right
        : Icons.chevron_left;
    final asyncRequest = ref.watch(swapRequestProvider(requestId));
    final uid = ref.watch(currentUserProvider)?.uid;

    final statusBar = MediaQuery.paddingOf(context).top;
    const appBarTopGap = 38.0;

    return Scaffold(
      backgroundColor: AppTheme.homeScreenBackground,
      appBar: PreferredSize(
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
                        icon: Icon(chevronBack),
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: asyncRequest.when(
        data: (request) {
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
          if (uid == null ||
              (uid != request.ownerId && uid != request.requesterId)) {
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

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.lg,
              AppSpacing.screenHorizontal,
              AppSpacing.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SwapPairAvatars(
                      frontPhotoUrl: partnerPhoto,
                      backPhotoUrl: myPhoto,
                      backgroundColor: theme.colorScheme.primaryContainer,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        t.youAndPerson(partnerName),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                          color: theme.colorScheme.onSurface,
                        ),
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
                  children: [
                    SwapRequestStatusChip(theme: theme, status: request.status, t: t),
                    const Spacer(),
                    Text(
                      '${t.swapRequestedOn} · $dateStr',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.end,
                    ),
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
                else if (request.status == SwapRequestStatus.accepted &&
                    request.conversationId != null &&
                    request.conversationId!.isNotEmpty)
                  FilledButton.icon(
                    onPressed: () => context.push(AppRoutes.chat(request.conversationId!)),
                    icon: const Icon(Icons.chat_bubble_outline, size: 20),
                    label: Text(t.openChat),
                  ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Text(e.toString()),
          ),
        ),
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
      );
      await swapRepo.acceptRequest(
        requestId: widget.request.id,
        conversationId: conversationId,
      );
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
      await ref.read(swapRequestsRepositoryProvider).declineRequest(
            requestId: widget.request.id,
            declineReason: reason,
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
