import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/constants/nav_bar_assets.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/utils/app_icons.dart';
import 'package:ketabna/core/widgets/unread_indicator.dart';
import 'package:ketabna/features/notifications/domain/models/notification_model.dart';
import 'package:ketabna/features/notifications/presentation/providers/notification_highlight_provider.dart';
import 'package:ketabna/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:ketabna/core/utils/timeago_format.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/swap_requests/domain/models/swap_request_model.dart';
import 'package:ketabna/features/swap_requests/presentation/providers/swap_requests_provider.dart';
import 'package:ketabna/features/swap_requests/presentation/widgets/swap_pair_avatars.dart';
import 'package:ketabna/features/swap_requests/presentation/widgets/swap_request_status_chip.dart';

/// List card header: avatars + name/time (bottom-aligned with avatars) + optional distance + status on the far side.
Widget _swapRequestCardHeader({
  required ThemeData theme,
  required Widget avatars,
  required String youAndName,
  required String timeAgoLabel,
  required AppStrings t,
  required Widget statusChip,
  double distanceKm = 0,
}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      avatars,
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              youAndName,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.25,
                color: theme.colorScheme.onSurface,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              timeAgoLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 10,
                height: 1.2,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      if (distanceKm > 0) ...[
        Icon(
          Icons.location_on_outlined,
          size: 12,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Text(
          t.swapRequestDistanceKm(distanceKm.round()),
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 10,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 8),
      ],
      statusChip,
    ],
  );
}

class _RequestTabLabel extends StatelessWidget {
  const _RequestTabLabel({required this.label, this.showDot = false});

  final String label;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label),
        if (showDot) ...[
          const SizedBox(width: 6),
          const UnreadDot(size: 7, borderWidth: 0),
        ],
      ],
    );
  }
}

class RequestsScreen extends ConsumerWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.get(ref.watch(localeProvider));
    final pendingCount =
        ref.watch(pendingReceivedCountProvider).valueOrNull ?? 0;
    final notifications =
        ref.watch(notificationsStreamProvider).valueOrNull ?? [];
    var unreadIncoming = 0;
    var unreadSentUpdates = 0;
    for (final n in notifications.where((n) => !n.isRead)) {
      switch (n.type) {
        case AppNotificationType.swapRequest:
          unreadIncoming++;
        case AppNotificationType.swapAccepted:
        case AppNotificationType.swapDeclined:
        case AppNotificationType.swapCompleted:
          unreadSentUpdates++;
        default:
          break;
      }
    }

    return Scaffold(
      backgroundColor: AppTheme.homeScreenBackground,
      body: DefaultTabController(
        length: 2,
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverToBoxAdapter(
              child: ColoredBox(
                color: AppTheme.surfaceColor,
                child: TabBar(
                  tabs: [
                    Tab(
                      child: _RequestTabLabel(
                        label: t.received,
                        showDot: pendingCount > 0 || unreadIncoming > 0,
                      ),
                    ),
                    Tab(
                      child: _RequestTabLabel(
                        label: t.sent,
                        showDot: unreadSentUpdates > 0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _ReceivedTab(t: t),
              _SentTab(t: t),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceivedTab extends ConsumerWidget {
  const _ReceivedTab({required this.t});

  final AppStrings t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final receivedAsync = ref.watch(receivedRequestsProvider);

    return receivedAsync.when(
      data: (list) {
        if (list.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text(
                  t.noReceivedRequests,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(
            left: AppSpacing.screenHorizontal,
            right: AppSpacing.screenHorizontal,
            top: AppSpacing.xl,
            bottom: AppSpacing.sm,
          ),
          itemCount: list.length,
          itemBuilder: (context, index) => _ReceivedRequestCard(
            request: list[index],
            t: t,
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text(err.toString())),
    );
  }
}

class _SentTab extends ConsumerWidget {
  const _SentTab({required this.t});

  final AppStrings t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sentAsync = ref.watch(sentRequestsProvider);

    return sentAsync.when(
      data: (list) {
        if (list.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.send_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text(
                  t.noSentRequests,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(
            left: AppSpacing.screenHorizontal,
            right: AppSpacing.screenHorizontal,
            top: AppSpacing.xl,
            bottom: AppSpacing.sm,
          ),
          itemCount: list.length,
          itemBuilder: (context, index) => _SentRequestCard(
            request: list[index],
            t: t,
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text(err.toString())),
    );
  }
}

/// Full swap history (non-pending); opened from shell app bar history icon.
class RequestsHistoryScreen extends ConsumerWidget {
  const RequestsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.get(ref.watch(localeProvider));
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppTheme.homeScreenBackground,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(AppIcons.back),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => context.pop(),
        ),
        title: Text(t.history),
        centerTitle: true,
      ),
      body: _HistoryTab(t: t),
    );
  }
}

class _HistoryTab extends ConsumerWidget {
  const _HistoryTab({required this.t});

  final AppStrings t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final receivedAsync = ref.watch(receivedRequestsProvider);
    final sentAsync = ref.watch(sentRequestsProvider);

    return receivedAsync.when(
      data: (received) {
        return sentAsync.when(
          data: (sent) {
            final history = <SwapRequestModel>[
              ...received.where((r) => r.status != SwapRequestStatus.pending),
              ...sent.where((r) => r.status != SwapRequestStatus.pending),
            ];
            history.sort((a, b) => b.createdAt.compareTo(a.createdAt));
            if (history.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.history,
                      size: 64,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      t.noRequestHistory,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
                vertical: 8,
              ),
              itemCount: history.length,
              itemBuilder: (context, index) => _HistoryRequestCard(
                request: history[index],
                t: t,
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text(err.toString())),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text(err.toString())),
    );
  }
}

class _ReceivedRequestCard extends ConsumerWidget {
  const _ReceivedRequestCard({required this.request, required this.t});

  final SwapRequestModel request;
  final AppStrings t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final locale = ref.watch(localeProvider);
    final myPhoto = ref.watch(currentUserDataProvider).valueOrNull?.photoUrl;
    final highlight = ref.watch(notificationHighlightIndexProvider);
    final isNew = request.status == SwapRequestStatus.pending ||
        highlight.hasSwapRequest(request.id);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      clipBehavior: Clip.antiAlias,
      child: UnreadHighlightWrapper(
        highlighted: isNew,
        child: InkWell(
          onTap: () => context.push(AppRoutes.swapRequestDetail(request.id)),
          child: Padding(
            padding: AppSpacing.screenPage,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _swapRequestCardHeader(
                        theme: theme,
                        avatars: SwapPairAvatars(
                          frontPhotoUrl: request.requesterPhoto,
                          backPhotoUrl: myPhoto,
                          backgroundColor:
                              theme.colorScheme.primaryContainer,
                        ),
                        youAndName: t.youAndPerson(request.requesterName),
                        timeAgoLabel: formatTimeAgo(request.createdAt, locale),
                        t: t,
                        statusChip: SwapRequestStatusChip(
                          theme: theme,
                          status: request.status,
                          t: t,
                        ),
                        distanceKm: request.distance,
                      ),
                    ),
                    if (isNew) ...[
                      const SizedBox(width: 8),
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: UnreadDot(size: 9, borderWidth: 0),
                      ),
                    ],
                  ],
                ),
              const SizedBox(height: 18),
              _RequestBooksRowWithSwap(
                requestedCoverUrl: request.requestedBookCover,
                offeredCoverUrl: request.offeredBookCover,
              ),
              if (request.message.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  request.message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _SentRequestCard extends ConsumerWidget {
  const _SentRequestCard({required this.request, required this.t});

  final SwapRequestModel request;
  final AppStrings t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final locale = ref.watch(localeProvider);
    final myPhoto = ref.watch(currentUserDataProvider).valueOrNull?.photoUrl;
    final highlight = ref.watch(notificationHighlightIndexProvider);
    final isNew = highlight.hasSwapRequest(request.id);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      clipBehavior: Clip.antiAlias,
      child: UnreadHighlightWrapper(
        highlighted: isNew,
        child: InkWell(
          onTap: () => context.push(AppRoutes.swapRequestDetail(request.id)),
          child: Padding(
            padding: AppSpacing.screenPage,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _swapRequestCardHeader(
                        theme: theme,
                        avatars: SwapPairAvatars(
                          frontPhotoUrl: request.ownerPhoto,
                          backPhotoUrl: myPhoto,
                          backgroundColor:
                              theme.colorScheme.primaryContainer,
                        ),
                        youAndName: t.youAndPerson(request.ownerName),
                        timeAgoLabel: formatTimeAgo(request.createdAt, locale),
                        t: t,
                        statusChip: SwapRequestStatusChip(
                          theme: theme,
                          status: request.status,
                          t: t,
                        ),
                        distanceKm: request.distance,
                      ),
                    ),
                    if (isNew) ...[
                      const SizedBox(width: 8),
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: UnreadDot(size: 9, borderWidth: 0),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 18),
                _RequestBooksRowWithSwap(
                  requestedCoverUrl: request.requestedBookCover,
                  offeredCoverUrl: request.offeredBookCover,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryRequestCard extends ConsumerWidget {
  const _HistoryRequestCard({required this.request, required this.t});

  final SwapRequestModel request;
  final AppStrings t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final locale = ref.watch(localeProvider);
    final isOwner = ref.watch(currentUserProvider)?.uid == request.ownerId;
    final otherName = isOwner ? request.requesterName : request.ownerName;
    final otherPhoto = isOwner ? request.requesterPhoto : request.ownerPhoto;
    final myPhoto = ref.watch(currentUserDataProvider).valueOrNull?.photoUrl;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.swapRequestDetail(request.id)),
        child: Padding(
          padding: AppSpacing.screenPage,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _swapRequestCardHeader(
                theme: theme,
                avatars: SwapPairAvatars(
                  frontPhotoUrl: otherPhoto,
                  backPhotoUrl: myPhoto,
                  backgroundColor: theme.colorScheme.primaryContainer,
                ),
                youAndName: t.youAndPerson(otherName),
                timeAgoLabel: formatTimeAgo(request.createdAt, locale),
                t: t,
                statusChip: SwapRequestStatusChip(theme: theme, status: request.status, t: t),
                distanceKm: request.distance,
              ),
              const SizedBox(height: 18),
              _RequestBooksRowWithSwap(
                requestedCoverUrl: request.requestedBookCover,
                offeredCoverUrl: request.offeredBookCover,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Centered between the two book covers: grey ring + app blue swap glyph ([NavBarAssets.swap]).
class _RequestBooksSwapIcon extends StatelessWidget {
  const _RequestBooksSwapIcon();

  static const double _diameter = 44;
  static const double _iconSize = 22;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: _diameter,
      height: _diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.colorScheme.surface,
        border: Border.all(
          color: theme.colorScheme.outlineVariant,
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: SvgPicture.asset(
        NavBarAssets.swap,
        width: _iconSize,
        height: _iconSize,
        colorFilter: const ColorFilter.mode(
          AppTheme.clubsCreateActionColor,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}

/// Book cover size aligned with club list cards (86×129).
abstract final class _SwapRequestBookCover {
  static const double width = 86;
  static const double height = 129;
  static const double radius = 10;
}

class _BookThumb extends StatelessWidget {
  const _BookThumb({
    required this.coverUrl,
    required this.title,
    required this.label,
  });

  final String coverUrl;
  final String title;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: _SwapRequestBookCover.width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label.isNotEmpty) ...[
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
          ],
          ClipRRect(
            borderRadius: BorderRadius.circular(_SwapRequestBookCover.radius),
            child: coverUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: coverUrl,
                    width: _SwapRequestBookCover.width,
                    height: _SwapRequestBookCover.height,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      width: _SwapRequestBookCover.width,
                      height: _SwapRequestBookCover.height,
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (_, __, ___) => _placeholder(theme),
                  )
                : _placeholder(theme),
          ),
          if (title.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              title,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _placeholder(ThemeData theme) {
    return Container(
      width: _SwapRequestBookCover.width,
      height: _SwapRequestBookCover.height,
      color: theme.colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.menu_book,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Overlapping covers with the swap badge centered on the seam (sits on both books).
class _RequestBooksRowWithSwap extends StatelessWidget {
  const _RequestBooksRowWithSwap({
    required this.requestedCoverUrl,
    required this.offeredCoverUrl,
  });

  final String requestedCoverUrl;
  final String offeredCoverUrl;

  /// Second cover shifted left so both meet under the swap icon.
  static const double _coverOverlap = -8;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final overlapDx = rtl ? _coverOverlap : -_coverOverlap;

    return SizedBox(
      height: _SwapRequestBookCover.height,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _BookThumb(
                coverUrl: requestedCoverUrl,
                title: '',
                label: '',
              ),
              Transform.translate(
                offset: Offset(overlapDx, 0),
                child: _BookThumb(
                  coverUrl: offeredCoverUrl,
                  title: '',
                  label: '',
                ),
              ),
            ],
          ),
          const _RequestBooksSwapIcon(),
        ],
      ),
    );
  }
}
