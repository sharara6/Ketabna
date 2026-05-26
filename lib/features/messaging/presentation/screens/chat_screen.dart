import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/utils/app_icons.dart';
import 'package:ketabna/core/utils/timeago_format.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/widgets/premium_avatar.dart';
import 'package:ketabna/core/widgets/skeleton_loader.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/messaging/data/repositories/messaging_repository.dart';
import 'package:ketabna/features/messaging/domain/models/message_model.dart';
import 'package:ketabna/features/messaging/presentation/providers/messaging_provider.dart';
import 'package:ketabna/features/swap_requests/domain/models/swap_request_model.dart';
import 'package:ketabna/features/swap_requests/presentation/providers/swap_requests_provider.dart';
import 'package:ketabna/features/moderation/domain/models/report_context_type.dart';
import 'package:ketabna/features/moderation/presentation/providers/moderation_provider.dart';
import 'package:ketabna/features/moderation/presentation/widgets/user_safety_menu_button.dart';
import 'package:intl/intl.dart' hide TextDirection;

class ChatScreen extends ConsumerStatefulWidget {
  final String conversationId;

  const ChatScreen({
    super.key,
    required this.conversationId,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSending = false;
  int _messagesRetryCount = 0;
  int _conversationRetryCount = 0;
  int _lastMessageCount = 0;
  bool _isAccepting = false;
  bool _isCompleting = false;
  static const int _maxAutoRetries = 3;

  @override
  void initState() {
    super.initState();
    // Mark conversation as read when opened (with slight delay for stream to settle)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _markAsRead();
      });
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _markAsRead() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    try {
      final repository = ref.read(messagingRepositoryProvider);
      await repository.markConversationAsRead(
        conversationId: widget.conversationId,
        userId: user.uid,
      );
      // Refresh conversations list to update unread counts
      ref.invalidate(userConversationsProvider);
    } catch (e) {
      debugPrint('Error marking as read: $e');
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || _isSending) return;

    final user = ref.read(currentUserProvider);
    final userData = ref.read(currentUserDataProvider).valueOrNull;
    final conversationAsync = ref.read(conversationDetailProvider(widget.conversationId));
    final t = AppStrings.get(ref.read(localeProvider));

    if (user == null) return;

    final conversation = conversationAsync.valueOrNull;
    if (conversation == null) return;

    final text = _messageController.text.trim();
    final receiverId = conversation.getOtherUserId(user.uid);
    if (ref.read(isUserBlockedProvider(receiverId))) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.cannotMessageBlockedUser)),
      );
      return;
    }
    final senderName = userData?.displayName?.trim().isNotEmpty == true
        ? userData!.displayName!
        : (user.phoneNumber ?? 'User');

    // Clear field immediately for better UX
    _messageController.clear();
    setState(() => _isSending = false);

    // Scroll to bottom
    _scrollToBottom();

    // Send in background
    final repository = ref.read(messagingRepositoryProvider);
    repository
        .sendMessage(
      conversationId: widget.conversationId,
      senderId: user.uid,
      receiverId: receiverId,
      text: text,
      senderName: senderName,
      senderPhotoURL: userData?.photoUrl,
    )
        .timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(t.chatMessageSendingSlow),
              backgroundColor: Theme.of(context).colorScheme.tertiary,
            ),
          );
        }
        throw Exception('Timeout');
      },
    ).catchError((e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${t.chatMessageSendFailed}: ${e.toString().replaceAll('Exception: ', '')}',
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: t.retry,
              textColor: Colors.white,
              onPressed: () {
                _messageController.text = text;
              },
            ),
          ),
        );
      }
      return '';
    });
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  Future<void> _acceptSwapRequest() async {
    if (_isAccepting) return;
    final t = AppStrings.get(ref.read(localeProvider));
    final user = ref.read(currentUserProvider);
    final userData = ref.read(currentUserDataProvider).valueOrNull;
    if (user == null || userData == null) return;

    setState(() => _isAccepting = true);
    try {
      final swapRequest = await ref.read(
        swapRequestByConversationIdProvider(widget.conversationId).future,
      );
      final ownerName = userData.displayName?.trim().isNotEmpty == true
          ? userData.displayName!
          : (user.phoneNumber ?? 'User');

      if (swapRequest != null) {
        await ref.read(swapRequestsRepositoryProvider).acceptRequest(
              requestId: swapRequest.id,
              conversationId: widget.conversationId,
              requesterId: swapRequest.requesterId,
              ownerName: ownerName,
              ownerPhotoURL: userData.photoUrl,
              bookTitle: swapRequest.requestedBookTitle,
            );
      } else {
        await ref
            .read(messagingRepositoryProvider)
            .acceptConversation(widget.conversationId);
      }

      if (mounted) {
        ref.invalidate(conversationDetailProvider(widget.conversationId));
        ref.invalidate(
          swapRequestByConversationIdProvider(widget.conversationId),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.chatSwapAcceptedSnack)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${t.chatSwapAcceptFailed}: ${e.toString().replaceAll('Exception: ', '')}',
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isAccepting = false);
    }
  }

  Future<void> _markSwapComplete(SwapRequestModel request) async {
    if (_isCompleting) return;
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    setState(() => _isCompleting = true);
    try {
      await ref.read(swapRequestsRepositoryProvider).confirmCompletionByUser(
            requestId: request.id,
            userId: user.uid,
          );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isCompleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final conversationAsync = ref.watch(conversationDetailProvider(widget.conversationId));
    final messagesAsync = ref.watch(conversationMessagesProvider(widget.conversationId));
    final user = ref.watch(currentUserProvider);
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(AppIcons.back),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.conversations);
            }
          },
        ),
        title: conversationAsync.when(
          data: (conversation) {
            if (conversation == null || user == null) {
              return Text(t.chatScreenTitle);
            }
            final otherUserId = conversation.getOtherUserId(user.uid);
            final otherUserName = conversation.getOtherUserName(user.uid);
            final storedPhoto = conversation.getOtherUserPhoto(user.uid);
            final otherUserIsPremium = conversation.getOtherUserIsPremium(user.uid);
            final otherUserAsync = ref.watch(userDataByIdProvider(otherUserId));
            final fetchedPhoto = otherUserAsync.valueOrNull?.photoUrl;
            final photoUrl = (storedPhoto != null && storedPhoto.isNotEmpty)
                ? storedPhoto
                : (fetchedPhoto != null && fetchedPhoto.isNotEmpty ? fetchedPhoto : null);
            final isPremium = otherUserIsPremium || (otherUserAsync.valueOrNull?.isPremium ?? false);

            return Row(
              children: [
                PremiumAvatar(
                  radius: 18,
                  photoUrl: photoUrl,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          otherUserName,
                          style: const TextStyle(fontSize: 18),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isPremium) ...[
                        const SizedBox(width: 4),
                        const PremiumBadgeInline(size: 18),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
          loading: () => Text(t.chatScreenTitle),
          error: (_, __) => Text(t.chatScreenTitle),
        ),
        centerTitle: false,
        actions: [
          conversationAsync.maybeWhen(
            data: (conversation) {
              if (conversation == null || user == null) {
                return const SizedBox.shrink();
              }
              final otherUserId = conversation.getOtherUserId(user.uid);
              final otherUserName = conversation.getOtherUserName(user.uid);
              final storedPhoto = conversation.getOtherUserPhoto(user.uid);
              return UserSafetyMenuButton(
                targetUserId: otherUserId,
                targetDisplayName: otherUserName,
                targetPhotoUrl: storedPhoto,
                contextType: ReportContextType.chat,
                contextId: widget.conversationId,
                onBlocked: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(AppRoutes.conversations);
                  }
                },
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: conversationAsync.when(
        data: (conversation) {
          // Reset retry counter on successful load
          _conversationRetryCount = 0;
          if (conversation == null) {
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
                    t.chatConversationNotFound,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Messages List
              Expanded(
                child: messagesAsync.when(
                  data: (messages) {
                    // Reset retry counter on successful load
                    _messagesRetryCount = 0;
                    if (messages.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.chat_outlined,
                              size: 64,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant
                                  .withValues(alpha: 0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              t.noMessagesYet,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              t.startConversation,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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

                    // Scroll to bottom only when new messages arrive
                    if (messages.length > _lastMessageCount) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        _scrollToBottom();
                        _lastMessageCount = messages.length;
                      });
                    }

                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenHorizontal, vertical: 16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        final isMe = message.senderId == user?.uid;
                        final showTimestamp = index == 0 ||
                            messages[index - 1]
                                    .createdAt
                                    .difference(message.createdAt)
                                    .inMinutes
                                    .abs() >
                                5;

                        return Column(
                          children: [
                            if (showTimestamp)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16.0),
                                child: _DateDivider(
                                  date: message.createdAt,
                                  locale: locale,
                                ),
                              ),
                            _MessageBubble(
                              message: message,
                              isMe: isMe,
                              locale: locale,
                            ),
                          ],
                        );
                      },
                    );
                  },
                  loading: () => const _ScrollableChatLoadingSkeleton(),
                  error: (error, stack) {
                    // Auto-retry on transient errors (e.g., cold security rule cache)
                    if (_messagesRetryCount < _maxAutoRetries) {
                      _messagesRetryCount++;
                      Future.delayed(Duration(milliseconds: 500 * _messagesRetryCount), () {
                        if (mounted) {
                          ref.invalidate(conversationMessagesProvider(widget.conversationId));
                        }
                      });
                      return const _ScrollableChatLoadingSkeleton();
                    }

                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Theme.of(context).colorScheme.error,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            t.chatErrorLoadingMessages,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          FilledButton.icon(
                            onPressed: () {
                              _messagesRetryCount = 0;
                              ref.invalidate(conversationMessagesProvider(widget.conversationId));
                            },
                            icon: const Icon(Icons.refresh),
                            label: Text(t.retry),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Accept swap request bar (recipient only, when not yet accepted)
              if (conversation.requesterId != null &&
                  user?.uid != conversation.requesterId &&
                  !conversation.accepted)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenHorizontal, vertical: 10),
                  color: Theme.of(context).colorScheme.tertiaryContainer.withValues(alpha: 0.5),
                  child: FilledButton.icon(
                    onPressed: _isAccepting ? null : _acceptSwapRequest,
                    icon: _isAccepting
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Theme.of(context).colorScheme.onTertiaryContainer,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline, size: 20),
                    label: Text(_isAccepting ? '...' : t.acceptSwapRequest),
                    style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.tertiary,
                      foregroundColor: Theme.of(context).colorScheme.onTertiary,
                    ),
                  ),
                ),

              // Mark as complete bar (when this chat is for an accepted swap request)
              Consumer(
                builder: (context, ref, _) {
                  final swapRequestAsync = ref.watch(
                      swapRequestByConversationIdProvider(widget.conversationId));
                  return swapRequestAsync.when(
                    data: (SwapRequestModel? swapRequest) {
                      if (swapRequest == null) return const SizedBox.shrink();
                      if (swapRequest.status == SwapRequestStatus.completed) {
                        return const SizedBox.shrink();
                      }
                      if (swapRequest.status != SwapRequestStatus.accepted) {
                        return const SizedBox.shrink();
                      }
                      final isRequester = user?.uid == swapRequest.requesterId;
                      final iConfirmed = isRequester
                          ? swapRequest.completedByRequester
                          : swapRequest.completedByOwner;
                      final otherName = isRequester
                          ? swapRequest.ownerName
                          : swapRequest.requesterName;
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.screenHorizontal, vertical: 10),
                        color: Theme.of(context)
                            .colorScheme
                            .primaryContainer
                            .withValues(alpha: 0.4),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (iConfirmed)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text(
                                  t.youHaveConfirmed,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              )
                            else
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text(
                                  t.waitingForToConfirm(otherName),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                      ),
                                ),
                              ),
                            if (!iConfirmed)
                              FilledButton.icon(
                                onPressed: _isCompleting
                                    ? null
                                    : () => _markSwapComplete(swapRequest),
                                icon: _isCompleting
                                    ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onPrimary,
                                        ),
                                      )
                                    : const Icon(Icons.handshake, size: 20),
                                label: Text(t.markAsComplete),
                              ),
                          ],
                        ),
                      );
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  );
                },
              ),

              // Message Input
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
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
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            decoration: InputDecoration(
                              hintText: t.chatInputHint,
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
                              fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              isDense: true,
                            ),
                            maxLines: 5,
                            minLines: 1,
                            textCapitalization: TextCapitalization.sentences,
                            onChanged: (value) => setState(() {}),
                            onSubmitted: (_) => _sendMessage(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Send button
                        Container(
                          decoration: BoxDecoration(
                            color: _messageController.text.trim().isEmpty
                                ? Theme.of(context).colorScheme.surfaceContainerHighest
                                : AppTheme.clubsCreateActionColor,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            tooltip: t.chatSendTooltip,
                            onPressed: _messageController.text.trim().isEmpty || _isSending
                                ? null
                                : _sendMessage,
                            icon: _isSending
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: const AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Icon(
                                    Icons.send_rounded,
                                    color: _messageController.text.trim().isEmpty
                                        ? Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant
                                            .withValues(alpha: 0.5)
                                        : Colors.white,
                                    size: 22,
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
        },
        loading: () => const _ScrollableChatLoadingSkeleton(),
        error: (error, stack) {
          // Auto-retry on transient errors (e.g., cold Firestore connection)
          if (_conversationRetryCount < _maxAutoRetries) {
            _conversationRetryCount++;
            Future.delayed(Duration(milliseconds: 500 * _conversationRetryCount), () {
              if (mounted) {
                ref.invalidate(conversationDetailProvider(widget.conversationId));
              }
            });
            return const _ScrollableChatLoadingSkeleton();
          }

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
                  t.chatErrorLoadingConversation,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () {
                    _conversationRetryCount = 0;
                    ref.invalidate(conversationDetailProvider(widget.conversationId));
                  },
                  icon: const Icon(Icons.refresh),
                  label: Text(t.retry),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Message Bubble Widget
class _MessageBubble extends StatelessWidget {
  final Message message;
  final bool isMe;
  final Locale locale;

  const _MessageBubble({
    required this.message,
    required this.isMe,
    required this.locale,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenHorizontal, vertical: 10),
        decoration: BoxDecoration(
          color: isMe
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: isMe ? const Radius.circular(20) : const Radius.circular(4),
            bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(20),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: TextStyle(
                fontSize: 15,
                height: 1.4,
                color: isMe
                    ? Theme.of(context).colorScheme.onPrimaryContainer
                    : Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  formatTimeAgo(message.createdAt, locale),
                  style: TextStyle(
                    fontSize: 11,
                    color: isMe
                        ? Theme.of(context)
                            .colorScheme
                            .onPrimaryContainer
                            .withValues(alpha: 0.7)
                        : Theme.of(context)
                            .colorScheme
                            .onSurfaceVariant
                            .withValues(alpha: 0.7),
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.isRead ? Icons.done_all : Icons.done,
                    size: 14,
                    color: message.isRead
                        ? Theme.of(context).colorScheme.tertiary
                        : Theme.of(context)
                            .colorScheme
                            .onPrimaryContainer
                            .withValues(alpha: 0.7),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Date Divider Widget
class _DateDivider extends StatelessWidget {
  final DateTime date;
  final Locale locale;

  const _DateDivider({required this.date, required this.locale});

  String _formatDate(BuildContext context, DateTime date) {
    final t = AppStrings.get(locale);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(date.year, date.month, date.day);
    final loc = intlDateLocaleId(locale);

    if (messageDate == today) {
      return t.chatDateToday;
    }
    if (messageDate == yesterday) {
      return t.chatDateYesterday;
    }
    if (now.difference(date).inDays < 7) {
      return DateFormat.EEEE(loc).format(date);
    }
    return DateFormat.yMMMd(loc).format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _formatDate(context, date),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

/// Skeleton while messages/conversation load — scrollable so it never overflows
/// the [Expanded] message area or short viewports.
class _ScrollableChatLoadingSkeleton extends StatelessWidget {
  const _ScrollableChatLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: const _ChatLoadingSkeleton(),
    );
  }
}

// Chat Loading Skeleton
class _ChatLoadingSkeleton extends StatelessWidget {
  const _ChatLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenHorizontal, vertical: 16),
      child: Column(
        children: [
          // Date divider skeleton
          Center(
            child: SkeletonLoader(
              child: Container(
                width: 80,
                height: 20,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Received message skeleton
          _MessageBubbleSkeleton(isMe: false),
          const SizedBox(height: 12),
          // Sent message skeleton
          _MessageBubbleSkeleton(isMe: true),
          const SizedBox(height: 12),
          // Received message skeleton (short)
          _MessageBubbleSkeleton(isMe: false, widthFraction: 0.4),
          const SizedBox(height: 12),
          // Sent message skeleton (long)
          _MessageBubbleSkeleton(isMe: true, widthFraction: 0.7),
          const SizedBox(height: 12),
          // Received message skeleton
          _MessageBubbleSkeleton(isMe: false, widthFraction: 0.55),
          const SizedBox(height: 12),
          // Sent message skeleton
          _MessageBubbleSkeleton(isMe: true, widthFraction: 0.45),
        ],
      ),
    );
  }
}

class _MessageBubbleSkeleton extends StatelessWidget {
  final bool isMe;
  final double widthFraction;

  const _MessageBubbleSkeleton({
    required this.isMe,
    this.widthFraction = 0.6,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: SkeletonLoader(
        child: Container(
          width: MediaQuery.of(context).size.width * widthFraction,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenHorizontal, vertical: 14),
          decoration: BoxDecoration(
            color: isMe
                ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.5)
                : Theme.of(context).colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: isMe ? const Radius.circular(20) : const Radius.circular(4),
              bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(20),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 14,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                height: 14,
                width: 100,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  height: 10,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4),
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
