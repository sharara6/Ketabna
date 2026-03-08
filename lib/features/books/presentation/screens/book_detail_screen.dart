import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
import 'package:ketabna/core/widgets/skeleton_loader.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/books/domain/models/book_model.dart';
import 'package:ketabna/features/books/presentation/providers/books_provider.dart';
import 'package:ketabna/features/swap_requests/data/repositories/swap_requests_repository.dart';
import 'package:ketabna/features/swap_requests/presentation/providers/swap_requests_provider.dart';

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
        title: Text(t.bookTitle),
        actions: const [LanguageSwitcher()],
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
          return SingleChildScrollView(
            child: Column(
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
                      // Shadow overlay for better depth
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 100,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Theme.of(context).colorScheme.surface,
                              ],
                            ),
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
                      elevation: 4,
                      shadowColor: Colors.black.withValues(alpha: 0.1),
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
                // Owner section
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
                // Action button
                if (currentUser != null && currentUser.uid != book.ownerId)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                    child: _RequestSwapButton(book: book, t: t),
                  )
                else if (currentUser != null && currentUser.uid == book.ownerId)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 20,
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              t.yourListing,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
        loading: () => Scaffold(
          appBar: AppBar(
            title: const Text(''),
            actions: const [LanguageSwitcher()],
          ),
          body: SingleChildScrollView(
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
        color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.secondaryContainer,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _RequestSwapButton extends ConsumerWidget {
  const _RequestSwapButton({required this.book, required this.t});

  final BookModel book;
  final AppStrings t;

  static void _showRequestSwapSheet(BuildContext context, WidgetRef ref, BookModel book, AppStrings t) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _RequestSwapSheet(book: book, t: t),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton.icon(
      onPressed: () => _showRequestSwapSheet(context, ref, book, t),
      icon: const Icon(Icons.swap_horiz, size: 22),
      label: Text(t.requestSwap),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
      ),
    );
  }
}

class _RequestSwapSheet extends ConsumerStatefulWidget {
  const _RequestSwapSheet({required this.book, required this.t});

  final BookModel book;
  final AppStrings t;

  @override
  ConsumerState<_RequestSwapSheet> createState() => _RequestSwapSheetState();
}

class _RequestSwapSheetState extends ConsumerState<_RequestSwapSheet> {
  BookModel? _selectedBook;
  final _messageController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendRequest() async {
    if (_isSending) return;
    final user = ref.read(currentUserProvider);
    final userData = ref.read(currentUserDataProvider).valueOrNull;
    if (user == null || userData == null || _selectedBook == null) return;

    if (!userData.isPremium) {
      final repo = ref.read(swapRequestsRepositoryProvider);
      final active = await repo.countActiveSwapRequests(user.uid);
      if (active >= AppConstants.freeUserActiveSwapRequestsLimit && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Free users can have up to 5 active swap requests. Upgrade to Premium for unlimited.',
            ),
          ),
        );
        return;
      }
      final monthly = await repo.countNewSwapRequestsThisMonth(user.uid);
      if (monthly >= AppConstants.freeUserNewSwapRequestsPerMonth && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Free users can send up to 10 new swap requests per month. Upgrade to Premium for unlimited.',
            ),
          ),
        );
        return;
      }
    }

    setState(() => _isSending = true);
    try {
      await ref.read(swapRequestsRepositoryProvider).createSwapRequest(
            requesterId: user.uid,
            requesterName: userData.displayName ?? user.phoneNumber ?? 'User',
            requesterPhoto: userData.photoUrl,
            ownerId: widget.book.ownerId,
            ownerName: widget.book.ownerName,
            ownerPhoto: widget.book.ownerPhotoURL,
            requestedBookId: widget.book.id,
            requestedBookTitle: widget.book.title,
            requestedBookCover: widget.book.coverImageURL.isNotEmpty ? widget.book.coverImageURL : null,
            offeredBookId: _selectedBook!.id,
            offeredBookTitle: _selectedBook!.title,
            offeredBookCover: _selectedBook!.coverImageURL.isNotEmpty ? _selectedBook!.coverImageURL : null,
            message: _messageController.text.trim().isEmpty ? null : _messageController.text.trim(),
          );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.t.requestSent)),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send request: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final myBooksAsync = ref.watch(myBooksProvider);
    final availableBooks = myBooksAsync.valueOrNull
            ?.where((b) => b.isAvailable && b.id != widget.book.id)
            .toList() ??
        [];

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewPadding.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.t.requestSwap,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 20),
          Text(widget.t.selectBookToOffer,
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          if (availableBooks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                widget.t.noBooksToOfferForSwap,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            DropdownButtonFormField<BookModel>(
              value: _selectedBook,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
              ),
              hint: Text(widget.t.selectBookToOffer),
              items: availableBooks
                  .map((b) => DropdownMenuItem(
                        value: b,
                        child: Text(
                          '${b.title} by ${b.author}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ))
                  .toList(),
              onChanged: (b) => setState(() => _selectedBook = b),
            ),
          const SizedBox(height: 16),
          TextField(
            controller: _messageController,
            decoration: InputDecoration(
              hintText: widget.t.requestSwapMessageHint,
              border: const OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isSending || availableBooks.isEmpty || _selectedBook == null
                ? null
                : _sendRequest,
            child: _isSending
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(widget.t.sendRequest),
          ),
        ],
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
  void _openRequestSwapSheet() {
    final t = AppStrings.get(ref.read(localeProvider));
    _RequestSwapButton._showRequestSwapSheet(context, ref, widget.book, t);
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final isOwnBook = currentUser?.uid == widget.book.ownerId;
    final locationText = [
      if (widget.book.location.city.isNotEmpty)
        widget.t.cityOptionLabel(widget.book.location.city),
      if (widget.book.location.neighborhood.isNotEmpty)
        widget.book.location.neighborhood,
    ].join(', ');

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: isOwnBook ? null : _openRequestSwapSheet,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                backgroundImage: widget.book.ownerPhotoURL != null &&
                        widget.book.ownerPhotoURL!.isNotEmpty
                    ? CachedNetworkImageProvider(widget.book.ownerPhotoURL!)
                    : null,
                child: widget.book.ownerPhotoURL == null ||
                        widget.book.ownerPhotoURL!.isEmpty
                    ? Icon(
                        Icons.person,
                        size: 28,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.book.ownerName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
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
                    if (!isOwnBook) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 13,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Tap to message',
                            style:
                                Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: Theme.of(context).colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                isOwnBook ? Icons.person : Icons.chat_bubble_outline,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
