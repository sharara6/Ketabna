import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/widgets/premium_avatar.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/swap_requests/domain/models/swap_request_model.dart';
import 'package:ketabna/features/swap_requests/presentation/providers/swap_requests_provider.dart';
import 'package:ketabna/features/messaging/data/repositories/messaging_repository.dart';

class RequestsScreen extends ConsumerStatefulWidget {
  const RequestsScreen({super.key});

  @override
  ConsumerState<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends ConsumerState<RequestsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverToBoxAdapter(
            child: Consumer(
              builder: (context, ref, _) {
                final receivedAsync = ref.watch(receivedRequestsProvider);
                final sentAsync = ref.watch(sentRequestsProvider);
                final receivedCount = receivedAsync.valueOrNull?.length ?? 0;
                final sentCount = sentAsync.valueOrNull?.length ?? 0;
                final historyCount = () {
                  final rec = receivedAsync.valueOrNull ?? [];
                  final sent = sentAsync.valueOrNull ?? [];
                  final fromRec = rec.where((r) => r.status != SwapRequestStatus.pending).length;
                  final fromSent = sent.where((r) => r.status != SwapRequestStatus.pending).length;
                  return fromRec + fromSent;
                }();
                return TabBar(
                  controller: _tabController,
                  tabs: [
                    Tab(text: '${t.received} ($receivedCount)'),
                    Tab(text: '${t.sent} ($sentCount)'),
                    Tab(text: historyCount > 0 ? '${t.history} ($historyCount)' : t.history),
                  ],
                );
              },
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _ReceivedTab(t: t),
            _SentTab(t: t),
            _HistoryTab(t: t),
          ],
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
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(
                t.requestsYouReceived,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: list.length,
                itemBuilder: (context, index) => _ReceivedRequestCard(
                  request: list[index],
                  t: t,
                ),
              ),
            ),
          ],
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
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(
                t.requestsYouSent,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: list.length,
                itemBuilder: (context, index) => _SentRequestCard(
                  request: list[index],
                  t: t,
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text(err.toString())),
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
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Text(
                    t.requestsHistory,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    itemCount: history.length,
                    itemBuilder: (context, index) => _HistoryRequestCard(
                      request: history[index],
                      t: t,
                    ),
                  ),
                ),
              ],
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

class _ReceivedRequestCard extends ConsumerStatefulWidget {
  const _ReceivedRequestCard({required this.request, required this.t});

  final SwapRequestModel request;
  final AppStrings t;

  @override
  ConsumerState<_ReceivedRequestCard> createState() => _ReceivedRequestCardState();
}

class _ReceivedRequestCardState extends ConsumerState<_ReceivedRequestCard> {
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
    final theme = Theme.of(context);
    final request = widget.request;
    final requesterData = ref.watch(userDataByIdProvider(request.requesterId)).valueOrNull;
    final trustScore = requesterData?.swapsCount ?? 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                PremiumAvatar(
                  radius: 24,
                  photoUrl: request.requesterPhoto,
                  backgroundColor: theme.colorScheme.primaryContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.requesterName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.star_outline,
                            size: 14,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.t.trustScore}: $trustScore',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          if (request.distance > 0) ...[
                            const SizedBox(width: 12),
                            Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${request.distance.toStringAsFixed(0)} km',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BookThumb(
                  coverUrl: request.requestedBookCover,
                  title: request.requestedBookTitle,
                  label: 'Your book',
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.swap_horiz, color: Colors.grey),
                ),
                _BookThumb(
                  coverUrl: request.offeredBookCover,
                  title: request.offeredBookTitle,
                  label: 'Offered',
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _ReceivedStatusChip(theme: theme, status: request.status, t: widget.t),
                const Spacer(),
                Text(
                  _timeAgo(request.createdAt),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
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
            if (request.status == SwapRequestStatus.pending) ...[
              const SizedBox(height: 16),
              Row(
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
              ),
            ] else if (request.status == SwapRequestStatus.accepted &&
                request.conversationId != null &&
                request.conversationId!.isNotEmpty) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => context.push(AppRoutes.chat(request.conversationId!)),
                icon: const Icon(Icons.chat_bubble_outline, size: 20),
                label: Text(widget.t.openChat),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _timeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
}

class _ReceivedStatusChip extends StatelessWidget {
  const _ReceivedStatusChip({
    required this.theme,
    required this.status,
    required this.t,
  });

  final ThemeData theme;
  final SwapRequestStatus status;
  final AppStrings t;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      SwapRequestStatus.pending => (t.statusPending, theme.colorScheme.tertiaryContainer),
      SwapRequestStatus.accepted => (t.statusAccepted, theme.colorScheme.primaryContainer),
      SwapRequestStatus.declined => (t.statusDeclined, theme.colorScheme.errorContainer),
      SwapRequestStatus.completed => (t.statusCompleted, theme.colorScheme.secondaryContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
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

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                PremiumAvatar(
                  radius: 20,
                  photoUrl: request.ownerPhoto,
                  backgroundColor: theme.colorScheme.primaryContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    request.ownerName,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _BookThumb(
                  coverUrl: request.requestedBookCover,
                  title: request.requestedBookTitle,
                  label: 'Requested',
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.swap_horiz, color: Colors.grey),
                ),
                _BookThumb(
                  coverUrl: request.offeredBookCover,
                  title: request.offeredBookTitle,
                  label: 'You offer',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _statusChip(theme, request.status),
                const Spacer(),
                Text(
                  _timeAgo(request.createdAt),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            if (request.status == SwapRequestStatus.accepted &&
                request.conversationId != null &&
                request.conversationId!.isNotEmpty) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => context.push(AppRoutes.chat(request.conversationId!)),
                icon: const Icon(Icons.chat_bubble_outline, size: 20),
                label: Text(t.openChat),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statusChip(ThemeData theme, SwapRequestStatus status) {
    final (label, color) = switch (status) {
      SwapRequestStatus.pending => (t.statusPending, theme.colorScheme.tertiaryContainer),
      SwapRequestStatus.accepted => (t.statusAccepted, theme.colorScheme.primaryContainer),
      SwapRequestStatus.declined => (t.statusDeclined, theme.colorScheme.errorContainer),
      SwapRequestStatus.completed => (t.statusCompleted, theme.colorScheme.secondaryContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _timeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
}

class _HistoryRequestCard extends ConsumerWidget {
  const _HistoryRequestCard({required this.request, required this.t});

  final SwapRequestModel request;
  final AppStrings t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isOwner = ref.watch(currentUserProvider)?.uid == request.ownerId;
    final otherName = isOwner ? request.requesterName : request.ownerName;
    final otherPhoto = isOwner ? request.requesterPhoto : request.ownerPhoto;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                PremiumAvatar(
                  radius: 20,
                  photoUrl: otherPhoto,
                  backgroundColor: theme.colorScheme.primaryContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    otherName,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                _statusChip(theme, request.status),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BookThumb(
                  coverUrl: request.requestedBookCover,
                  title: request.requestedBookTitle,
                  label: '',
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(Icons.swap_horiz, size: 20, color: Colors.grey),
                ),
                _BookThumb(
                  coverUrl: request.offeredBookCover,
                  title: request.offeredBookTitle,
                  label: '',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _statusChip(theme, request.status),
                const Spacer(),
                Text(
                  _timeAgo(request.createdAt),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            if (request.status == SwapRequestStatus.accepted &&
                request.conversationId != null &&
                request.conversationId!.isNotEmpty) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => context.push(AppRoutes.chat(request.conversationId!)),
                icon: const Icon(Icons.chat_bubble_outline, size: 20),
                label: Text(t.openChat),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statusChip(ThemeData theme, SwapRequestStatus status) {
    final (label, color) = switch (status) {
      SwapRequestStatus.pending => (t.statusPending, theme.colorScheme.tertiaryContainer),
      SwapRequestStatus.accepted => (t.statusAccepted, theme.colorScheme.primaryContainer),
      SwapRequestStatus.declined => (t.statusDeclined, theme.colorScheme.errorContainer),
      SwapRequestStatus.completed => (t.statusCompleted, theme.colorScheme.secondaryContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _timeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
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
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty)
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: coverUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: coverUrl,
                    height: 80,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      height: 80,
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (_, __, ___) => _placeholder(theme),
                  )
                : _placeholder(theme),
          ),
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
      ),
    );
  }

  Widget _placeholder(ThemeData theme) {
    return Container(
      height: 80,
      color: theme.colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.menu_book,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
