import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/utils/app_icons.dart';
import 'package:ketabna/core/widgets/premium_avatar.dart';
import 'package:ketabna/core/widgets/premium_upgrade_modal.dart';
import 'package:ketabna/core/widgets/skeleton_loader.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/books/domain/models/book_model.dart';
import 'package:ketabna/features/books/presentation/providers/books_provider.dart';
import 'package:ketabna/features/messaging/data/repositories/messaging_repository.dart';
import 'package:ketabna/features/swap_requests/domain/models/swap_request_model.dart';
import 'package:ketabna/features/swap_requests/presentation/providers/swap_requests_provider.dart';
import 'package:ketabna/features/moderation/domain/models/report_context_type.dart';
import 'package:ketabna/features/moderation/presentation/widgets/user_safety_menu_button.dart';

Future<void> _toggleOwnerBookAvailability(
  BuildContext context,
  WidgetRef ref,
  BookModel book,
) async {
  final repo = ref.read(booksRepositoryProvider);
  final newStatus = !book.isAvailable;
  try {
    await repo.updateBookAvailability(book.id, newStatus);
    ref.invalidate(bookDetailProvider(book.id));
    ref.invalidate(myBooksProvider);
    if (!context.mounted) return;
    final tSnack = AppStrings.get(ref.read(localeProvider));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          newStatus ? tSnack.markAsAvailable : tSnack.markAsSwapped,
        ),
      ),
    );
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e.toString()),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }
}

Future<void> _deleteOwnerBook(
  BuildContext context,
  WidgetRef ref,
  BookModel book,
  AppStrings t,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(t.deleteBook),
      content: Text(t.deleteBookConfirm),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(t.cancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(ctx).colorScheme.error,
            foregroundColor: Theme.of(ctx).colorScheme.onError,
          ),
          child: Text(t.deleteBook),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  final repo = ref.read(booksRepositoryProvider);
  try {
    await repo.deleteBook(book.id, book.ownerId);
    ref.invalidate(myBooksProvider);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(t.bookDeleted)),
    );
    context.pop();
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e.toString()),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }
}

class BookDetailScreen extends ConsumerWidget {
  const BookDetailScreen({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final bookAsync = ref.watch(bookDetailProvider(bookId));
    final currentUser = ref.watch(currentUserProvider);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(AppIcons.back),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => context.pop(),
        ),
        title: bookAsync.maybeWhen(
          data: (BookModel? book) => book == null
              ? const SizedBox.shrink()
              : Text(
                  book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
          orElse: () => const SizedBox.shrink(),
        ),
        actions: [
          ...bookAsync.maybeWhen(
            data: (BookModel? book) {
              if (book == null || currentUser == null) {
                return <Widget>[];
              }
              if (currentUser.uid == book.ownerId) {
                return [
                  _BookOwnerAppBarMenu(book: book, t: t),
                ];
              }
              return [
                UserSafetyMenuButton(
                  targetUserId: book.ownerId,
                  targetDisplayName: book.ownerName,
                  targetPhotoUrl: book.ownerPhotoURL,
                  contextType: ReportContextType.book,
                  contextId: book.id,
                  onBlocked: () => context.pop(),
                ),
              ];
            },
            orElse: () => <Widget>[],
          ),
        ],
      ),
      body: bookAsync.when(
        data: (BookModel? book) {
          if (book == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(t.noBooksAvailable),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text(t.retry),
                  ),
                ],
              ),
            );
          }
          final isOwner = currentUser != null && currentUser.uid == book.ownerId;
          final ownerBarBottomPad =
              32.0 + MediaQuery.paddingOf(context).bottom;

          final scrollableContent = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
                // Hero cover image
                Container(
                  height: (MediaQuery.of(context).size.height * 0.45).clamp(280.0, 450.0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Theme.of(context).colorScheme.surface,
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Hero(
                          tag: 'book-cover-$bookId',
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: book.coverImageURL.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: book.coverImageURL,
                                    width: 220,
                                    height: 330,
                                    fit: BoxFit.cover,
                                    placeholder: (_, __) => SizedBox(
                                      width: 220,
                                      height: 330,
                                      child: SkeletonLoader(
                                        child: Container(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .surfaceContainerHighest,
                                        ),
                                      ),
                                    ),
                                    errorWidget: (_, __, ___) => _coverPlaceholder(context, 220, 330),
                                  )
                                : _coverPlaceholder(context, 220, 330),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Book info card
                Transform.translate(
                  offset: const Offset(0, -20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              book.title,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    height: 1.2,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              book.author,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(height: 20),
                            // Info chips in a wrap
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _InfoChip(
                                  icon: Icons.category_outlined,
                                  label: t.genreOptionLabel(book.genre),
                                  context: context,
                                ),
                                _InfoChip(
                                  icon: Icons.language_outlined,
                                  label: t.bookLanguageOptionLabel(book.language),
                                  context: context,
                                ),
                                _InfoChip(
                                  icon: Icons.star_outline,
                                  label: t.bookConditionOptionLabel(book.condition),
                                  context: context,
                                ),
                              ],
                            ),
                            if (book.description != null && book.description!.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              Text(
                                t.descriptionLabel,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                book.description!,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                      height: 1.5,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Owner / swap contact (not shown when viewing your own listing)
                if (currentUser == null || currentUser.uid != book.ownerId)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.viewProfile,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 12),
                        _OwnerTile(book: book, t: t),
                      ],
                    ),
                  ),
              ],
          );

          if (isOwner) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: scrollableContent,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(24, 8, 24, ownerBarBottomPad),
                  child: _OwnerBookActions(book: book, t: t),
                ),
              ],
            );
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                scrollableContent,
                // Action button (non-owner)
                if (currentUser != null && currentUser.uid != book.ownerId)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                    child: _RequestSwapButton(book: book, t: t),
                  ),
              ],
            ),
          );
        },
        loading: () => SingleChildScrollView(
          child: Column(
            children: [
              SkeletonLoader(
                child: Container(
                  height: 300,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLoader(
                      child: Container(
                        height: 32,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SkeletonLoader(
                      child: Container(
                        height: 20,
                        width: 150,
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        error: (err, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(err.toString()),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(bookDetailProvider(bookId)),
                child: Text(t.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _coverPlaceholder(BuildContext context, double w, double h) {
    return Container(
      width: w,
      height: h,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.menu_book,
        size: 64,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _BookOwnerAppBarMenu extends ConsumerWidget {
  const _BookOwnerAppBarMenu({required this.book, required this.t});

  final BookModel book;
  final AppStrings t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      icon: Icon(
        Icons.more_vert,
        color: Theme.of(context).colorScheme.onSurface,
      ),
      tooltip: MaterialLocalizations.of(context).showMenuTooltip,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      onSelected: (value) async {
        if (value == 'edit') {
          if (!context.mounted) return;
          await context.push(
            AppRoutes.editBook(book.id),
            extra: book,
          );
          if (context.mounted) {
            ref.invalidate(bookDetailProvider(book.id));
          }
          return;
        }
        if (value == 'delete') {
          await _deleteOwnerBook(context, ref, book, t);
        }
      },
      itemBuilder: (context) {
        final errorColor = Theme.of(context).colorScheme.error;
        return [
          PopupMenuItem<String>(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit_outlined, color: Theme.of(context).colorScheme.onSurface),
                const SizedBox(width: 12),
                Text(t.edit),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete_outline, color: errorColor),
                const SizedBox(width: 12),
                Text(
                  t.deleteBook,
                  style: TextStyle(
                    color: errorColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ];
      },
    );
  }
}

class _OwnerBookActions extends ConsumerWidget {
  const _OwnerBookActions({required this.book, required this.t});

  final BookModel book;
  final AppStrings t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      height: AppTheme.primaryCtaButtonHeight,
      child: ElevatedButton.icon(
        style: AppTheme.primaryCtaElevatedButtonStyle(),
        onPressed: () => _toggleOwnerBookAvailability(context, ref, book),
        icon: Icon(
          book.isAvailable ? Icons.swap_horiz : Icons.check_circle_outline,
          size: 22,
        ),
        label: Text(
          book.isAvailable ? t.markAsSwapped : t.markAsAvailable,
        ),
      ),
    );
  }
}

class _RequestSwapButton extends ConsumerWidget {
  const _RequestSwapButton({required this.book, required this.t});

  final BookModel book;
  final AppStrings t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton.icon(
      onPressed: () => _openRequestSwapSheet(context, ref),
      icon: const Icon(Icons.swap_horiz, size: 22),
      label: Text(t.requestSwap),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: 32,
          vertical: 16,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 2,
      ),
    );
  }

  void _openRequestSwapSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => _RequestSwapSheet(
        book: book,
        t: t,
        onSent: () {
          Navigator.of(sheetContext).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t.requestSent)),
          );
        },
      ),
    );
  }
}

class _RequestSwapSheet extends ConsumerStatefulWidget {
  const _RequestSwapSheet({
    required this.book,
    required this.t,
    required this.onSent,
  });

  final BookModel book;
  final AppStrings t;
  final VoidCallback onSent;

  @override
  ConsumerState<_RequestSwapSheet> createState() => _RequestSwapSheetState();
}

class _RequestSwapSheetState extends ConsumerState<_RequestSwapSheet> {
  List<BookModel> _myBooks = [];
  bool _loadingBooks = true;
  BookModel? _selectedBook;
  final TextEditingController _messageController = TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _loadMyBooks();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadMyBooks() async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      setState(() => _loadingBooks = false);
      return;
    }
    final booksRepo = ref.read(booksRepositoryProvider);
    final list = await booksRepo.getMyBooksForSwap(user.uid);
    if (mounted) {
      setState(() {
        _myBooks = list;
        _loadingBooks = false;
        if (list.isNotEmpty && _selectedBook == null) {
          _selectedBook = list.first;
        }
      });
    }
  }

  Future<void> _sendRequest() async {
    if (_sending || _selectedBook == null) return;

    final user = ref.read(currentUserProvider);
    final userData = ref.read(currentUserDataProvider).valueOrNull;
    if (user == null || userData == null) return;

    // Premium gate for free users
    if (!userData.isPremium) {
      final swapRepo = ref.read(swapRequestsRepositoryProvider);
      final canSend = await swapRepo.canFreeUserSendRequest(user.uid);
      if (!canSend && mounted) {
        showPremiumUpgradeModal(context, ref);
        return;
      }
    }

    setState(() => _sending = true);

    try {
      final requesterName = userData.displayName?.trim().isNotEmpty == true
          ? userData.displayName!
          : (user.phoneNumber ?? 'User');

      final request = SwapRequestModel(
        id: '',
        status: SwapRequestStatus.pending,
        requesterId: user.uid,
        requesterName: requesterName,
        requesterPhoto: userData.photoUrl,
        ownerId: widget.book.ownerId,
        ownerName: widget.book.ownerName,
        ownerPhoto: widget.book.ownerPhotoURL,
        requestedBookId: widget.book.id,
        requestedBookTitle: widget.book.title,
        requestedBookCover: widget.book.coverImageURL,
        offeredBookId: _selectedBook!.id,
        offeredBookTitle: _selectedBook!.title,
        offeredBookCover: _selectedBook!.coverImageURL,
        message: _messageController.text.trim(),
        distance: 0,
        createdAt: DateTime.now(),
      );

      final swapRepo = ref.read(swapRequestsRepositoryProvider);
      final requestId = await swapRepo.createSwapRequest(request);

      // Deliver the optional note as a real chat message (not only on the swap doc).
      final note = _messageController.text.trim();
      if (note.isNotEmpty) {
        final messagingRepo = ref.read(messagingRepositoryProvider);
        final conversationId = await messagingRepo.startOrOpenConversation(
          currentUserId: user.uid,
          currentUserName: requesterName,
          currentUserPhoto: userData.photoUrl,
          currentUserIsPremium: userData.isPremium,
          otherUserId: widget.book.ownerId,
          otherUserName: widget.book.ownerName,
          otherUserPhoto: widget.book.ownerPhotoURL,
          otherUserIsPremium: false,
          initialMessage: note,
          requestedBookId: widget.book.id,
          requestedBookTitle: widget.book.title,
          offeredBookTitles: [_selectedBook!.title],
          accepted: false,
        );
        await swapRepo.linkConversation(
          requestId: requestId,
          conversationId: conversationId,
        );
      }

      if (!mounted) return;
      widget.onSent();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                child: Row(
                children: [
                  Text(
                    widget.t.requestSwap,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            if (_loadingBooks)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_myBooks.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.t.noBooksToOfferForSwap,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(widget.t.cancel),
                    ),
                  ],
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.t.selectBookToOffer,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<BookModel>(
                      value: _selectedBook,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.screenHorizontal,
                          vertical: 12,
                        ),
                      ),
                      items: _myBooks
                          .map((b) => DropdownMenuItem<BookModel>(
                                value: b,
                                child: Text(
                                  '${b.title} — ${b.author}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (b) => setState(() => _selectedBook = b),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      widget.t.swapMessageHint,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _messageController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: widget.t.swapMessageHint,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.screenHorizontal,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _sending ? null : _sendRequest,
                      icon: _sending
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  theme.colorScheme.onPrimary,
                                ),
                              ),
                            )
                          : const Icon(Icons.send, size: 20),
                      label: Text(widget.t.sendRequest),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OwnerTile extends ConsumerStatefulWidget {
  const _OwnerTile({required this.book, required this.t});

  final BookModel book;
  final AppStrings t;

  @override
  ConsumerState<_OwnerTile> createState() => _OwnerTileState();
}

class _OwnerTileState extends ConsumerState<_OwnerTile> {
  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final ownerData = ref.watch(userDataByIdProvider(widget.book.ownerId)).valueOrNull;
    final ownerPhotoUrl = (ownerData?.photoUrl != null && ownerData!.photoUrl!.isNotEmpty)
        ? ownerData.photoUrl
        : widget.book.ownerPhotoURL;
    final ownerIsPremium = ownerData?.isPremium ?? widget.book.ownerIsPremium;
    final isOwnBook = currentUser?.uid == widget.book.ownerId;
    final locationText = [
      if (widget.book.location.city.isNotEmpty) widget.book.location.city,
      if (widget.book.location.neighborhood.isNotEmpty)
        widget.book.location.neighborhood,
    ].join(', ');

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            PremiumAvatar(
              radius: 30,
              photoUrl: ownerPhotoUrl,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          widget.book.ownerName,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (ownerIsPremium) ...[
                        const SizedBox(width: 6),
                        const PremiumBadgeInline(size: 18),
                      ],
                    ],
                  ),
                  if (locationText.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            locationText,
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
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (isOwnBook)
              Icon(
                Icons.person,
                color: Theme.of(context).colorScheme.primary,
              ),
          ],
        ),
      ),
    );
  }
}
