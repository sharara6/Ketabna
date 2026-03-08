import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/messaging/data/repositories/messaging_repository.dart';
import 'package:ketabna/features/swap_requests/data/repositories/swap_requests_repository.dart';
import 'package:ketabna/features/swap_requests/domain/models/swap_request_model.dart';
import 'package:ketabna/features/swap_requests/presentation/providers/swap_requests_provider.dart';
import 'package:timeago/timeago.dart' as timeago;

class RequestsScreen extends ConsumerWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.requests)),
        body: const Center(child: Text('Please sign in')),
      );
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.requests),
          actions: const [LanguageSwitcher()],
          bottom: TabBar(
            tabs: [
              Tab(text: t.received),
              Tab(text: t.sent),
              Tab(text: t.history),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _RequestsList(
              mode: _RequestListMode.received,
              currentUserId: user.uid,
            ),
            _RequestsList(
              mode: _RequestListMode.sent,
              currentUserId: user.uid,
            ),
            _RequestsList(
              mode: _RequestListMode.history,
              currentUserId: user.uid,
            ),
          ],
        ),
      ),
    );
  }
}

enum _RequestListMode { received, sent, history }

class _RequestsList extends ConsumerWidget {
  const _RequestsList({
    required this.mode,
    required this.currentUserId,
  });

  final _RequestListMode mode;
  final String currentUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final receivedAsync = ref.watch(receivedSwapRequestsProvider);
    final sentAsync = ref.watch(sentSwapRequestsProvider);

    return receivedAsync.when(
      data: (received) {
        return sentAsync.when(
          data: (sent) {
            List<SwapRequestModel> list;
            switch (mode) {
              case _RequestListMode.received:
                list = received;
                break;
              case _RequestListMode.sent:
                list = sent;
                break;
              case _RequestListMode.history:
                list = [
                  ...received.where((r) => r.status != SwapRequestStatus.pending),
                  ...sent.where((r) => r.status != SwapRequestStatus.pending),
                ];
                list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
                break;
            }
            if (list.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.swap_horiz,
                      size: 64,
                      color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _emptyMessage(mode),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (context, index) {
                return _RequestCard(
                  request: list[index],
                  currentUserId: currentUserId,
                  isReceived: mode == _RequestListMode.received,
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  String _emptyMessage(_RequestListMode mode) {
    switch (mode) {
      case _RequestListMode.received:
        return 'No requests received yet.';
      case _RequestListMode.sent:
        return 'You haven\'t sent any swap requests yet.';
      case _RequestListMode.history:
        return 'No history yet.';
    }
  }
}

class _RequestCard extends ConsumerWidget {
  const _RequestCard({
    required this.request,
    required this.currentUserId,
    required this.isReceived,
  });

  final SwapRequestModel request;
  final String currentUserId;
  final bool isReceived;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.get(ref.watch(localeProvider));
    final isOwner = request.ownerId == currentUserId;
    final otherName = isOwner ? request.requesterName : request.ownerName;
    final otherPhoto = isOwner ? request.requesterPhoto : request.ownerPhoto;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage: otherPhoto != null && otherPhoto.isNotEmpty
                      ? CachedNetworkImageProvider(otherPhoto)
                      : null,
                  child: otherPhoto == null || otherPhoto.isEmpty
                      ? const Icon(Icons.person)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        otherName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        _statusLabel(request.status),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: _statusColor(context, request.status),
                            ),
                      ),
                    ],
                  ),
                ),
                Text(
                  timeago.format(request.createdAt),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _BookThumb(coverUrl: request.requestedBookCover, title: request.requestedBookTitle),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.swap_horiz),
                ),
                _BookThumb(coverUrl: request.offeredBookCover, title: request.offeredBookTitle),
              ],
            ),
            if (request.message != null && request.message!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                request.message!,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (isReceived && request.status == SwapRequestStatus.pending) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => _RequestCard._declineRequest(context, ref, request),
                    child: Text(t.decline),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => _RequestCard._acceptRequest(context, ref, request),
                    child: Text(t.accept),
                  ),
                ],
              ),
            ],
            if (request.status == SwapRequestStatus.accepted && request.conversationId != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => context.push(AppRoutes.chat(request.conversationId!)),
                  icon: const Icon(Icons.chat_bubble_outline, size: 18),
                  label: Text(t.openChat),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static Future<void> _acceptRequest(
    BuildContext context,
    WidgetRef ref,
    SwapRequestModel request,
  ) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    final userData = ref.read(currentUserDataProvider).valueOrNull;
    final ownerName = userData?.displayName ?? user.email ?? 'Me';
    final ownerPhoto = userData?.photoUrl;
    final messagingRepo = ref.read(messagingRepositoryProvider);
    final swapRepo = ref.read(swapRequestsRepositoryProvider);
    final t = AppStrings.get(ref.read(localeProvider));
    try {
      final conversationId = await messagingRepo.startOrOpenConversation(
        currentUserId: request.ownerId,
        currentUserName: ownerName,
        currentUserPhoto: ownerPhoto,
        otherUserId: request.requesterId,
        otherUserName: request.requesterName,
        otherUserPhoto: request.requesterPhoto,
        initialMessage: t.coordinateMeetupMessage,
      );
      await swapRepo.acceptRequest(
        requestId: request.id,
        conversationId: conversationId,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.swapAccepted)),
        );
        context.push(AppRoutes.chat(conversationId));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  static Future<void> _declineRequest(
    BuildContext context,
    WidgetRef ref,
    SwapRequestModel request,
  ) async {
    final t = AppStrings.get(ref.read(localeProvider));
    final reason = await showDialog<String?>(
      context: context,
      builder: (ctx) => _DeclineReasonDialog(t: t),
    );
    if (!context.mounted) return;
    if (reason == null) return; // cancelled
    final swapRepo = ref.read(swapRequestsRepositoryProvider);
    try {
      await swapRepo.declineRequest(
        requestId: request.id,
        declineReason: reason.isEmpty ? null : reason,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.decline)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  String _statusLabel(SwapRequestStatus s) {
    switch (s) {
      case SwapRequestStatus.pending:
        return 'Pending';
      case SwapRequestStatus.accepted:
        return 'Accepted';
      case SwapRequestStatus.declined:
        return 'Declined';
      case SwapRequestStatus.completed:
        return 'Completed';
    }
  }

  Color _statusColor(BuildContext context, SwapRequestStatus s) {
    final theme = Theme.of(context).colorScheme;
    switch (s) {
      case SwapRequestStatus.pending:
        return theme.tertiary;
      case SwapRequestStatus.accepted:
        return theme.primary;
      case SwapRequestStatus.declined:
        return theme.error;
      case SwapRequestStatus.completed:
        return theme.secondary;
    }
  }
}

class _DeclineReasonDialog extends StatefulWidget {
  const _DeclineReasonDialog({required this.t});

  final AppStrings t;

  @override
  State<_DeclineReasonDialog> createState() => _DeclineReasonDialogState();
}

class _DeclineReasonDialogState extends State<_DeclineReasonDialog> {
  String? _selectedReason;

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return AlertDialog(
      title: Text(t.declineReasonTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RadioListTile<String?>(
              title: Text(t.declineReasonLocation),
              value: t.declineReasonLocation,
              groupValue: _selectedReason,
              onChanged: (v) => setState(() => _selectedReason = v),
            ),
            RadioListTile<String?>(
              title: Text(t.declineReasonBookPreference),
              value: t.declineReasonBookPreference,
              groupValue: _selectedReason,
              onChanged: (v) => setState(() => _selectedReason = v),
            ),
            RadioListTile<String?>(
              title: Text(t.declineReasonAlreadySwapped),
              value: t.declineReasonAlreadySwapped,
              groupValue: _selectedReason,
              onChanged: (v) => setState(() => _selectedReason = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: Text(t.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_selectedReason ?? ''),
          child: Text(t.decline),
        ),
      ],
    );
  }
}

class _BookThumb extends StatelessWidget {
  const _BookThumb({this.coverUrl, required this.title});

  final String? coverUrl;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: coverUrl != null && coverUrl!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: coverUrl!,
                    height: 80,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Container(
                    height: 80,
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.book),
                  ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
