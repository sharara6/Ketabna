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
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/books/data/repositories/books_repository.dart';
import 'package:ketabna/features/books/domain/models/book_model.dart';
import 'package:ketabna/features/books/presentation/providers/books_provider.dart';
import 'package:ketabna/features/messaging/data/repositories/messaging_repository.dart';
import 'package:ketabna/features/messaging/presentation/providers/messaging_provider.dart';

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

class _RequestSwapButton extends ConsumerStatefulWidget {
  const _RequestSwapButton({required this.book, required this.t});

  final BookModel book;
  final AppStrings t;

  @override
  ConsumerState<_RequestSwapButton> createState() => _RequestSwapButtonState();
}

class _RequestSwapButtonState extends ConsumerState<_RequestSwapButton> {
  bool _isLoading = false;

  Future<void> _handleRequestSwap() async {
    if (_isLoading) return;

    final user = ref.read(currentUserProvider);
    final userData = ref.read(currentUserDataProvider).valueOrNull;

    if (user == null || userData == null) return;

    // Premium gate: check monthly conversation limit for free users
    if (!userData.isPremium) {
      final monthlyCount = await ref
          .read(messagingRepositoryProvider)
          .getUserMonthlyConversationCount(user.uid);

      if (monthlyCount >= AppConstants.freeUserChatLimitPerMonth && mounted) {
        showPremiumUpgradeModal(context, ref);
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final booksRepo = ref.read(booksRepositoryProvider);
      final messagingRepo = ref.read(messagingRepositoryProvider);
      final myBooks = await booksRepo.getMyBooksForSwap(user.uid);

      final name = userData.displayName?.trim().isNotEmpty == true
          ? userData.displayName!
          : (user.phoneNumber ?? 'User');
      final cityPart = userData.city != null && userData.city!.isNotEmpty
          ? ' I\'m from ${userData.city}.'
          : '';
      final cityPartAr = userData.city != null && userData.city!.isNotEmpty
          ? ' أنا من ${userData.city}.'
          : '';
      final wantedBook = '"${widget.book.title}" by ${widget.book.author}';
      final wantedBookAr = '«${widget.book.title}» لـ ${widget.book.author}';

      String booksListEn;
      String booksListAr;
      List<String> offeredTitles;
      if (myBooks.isEmpty) {
        booksListEn =
            'I don\'t have other books listed for swap yet. I\'d still like to get your $wantedBook — we can arrange something.';
        booksListAr =
            'ليس لدي كتب أخرى معروضة للتبديل بعد. أود الحصول على كتابك $wantedBookAr — يمكننا الترتيب.';
        offeredTitles = [];
      } else {
        offeredTitles = myBooks.map((b) => b.title).toList();
        final bulletListEn = myBooks.map((b) => '• ${b.title} by ${b.author}').join('\n');
        final bulletListAr = myBooks.map((b) => '• ${b.title} لـ ${b.author}').join('\n');
        booksListEn = 'Here are books I can offer to swap:\n$bulletListEn';
        booksListAr = 'هذه كتب يمكنني عرضها للتبديل:\n$bulletListAr';
      }

      final messageEn =
          'Hi, I\'m $name.$cityPart I\'m interested in swapping your book $wantedBook. $booksListEn';
      final messageAr =
          'مرحباً، أنا $name.$cityPartAr أود تبديل كتابك $wantedBookAr. $booksListAr';

      final conversationId = await messagingRepo.startOrOpenConversation(
        currentUserId: user.uid,
        currentUserName: name,
        currentUserPhoto: userData.photoUrl,
        currentUserIsPremium: userData.isPremium,
        otherUserId: widget.book.ownerId,
        otherUserName: widget.book.ownerName,
        otherUserPhoto: widget.book.ownerPhotoURL,
        otherUserIsPremium: widget.book.ownerIsPremium,
        initialMessages: [messageEn, messageAr],
        requestedBookId: widget.book.id,
        requestedBookTitle: widget.book.title,
        offeredBookTitles: offeredTitles,
      );

      if (!mounted) return;

      context.push(AppRoutes.chat(conversationId));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to start conversation: ${e.toString().replaceAll('Exception: ', '')}'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: _isLoading ? null : _handleRequestSwap,
      icon: _isLoading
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
          : const Icon(Icons.swap_horiz, size: 22),
      label: Text(_isLoading ? 'Connecting...' : widget.t.requestSwap),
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
}

class _OwnerTile extends ConsumerStatefulWidget {
  const _OwnerTile({required this.book, required this.t});

  final BookModel book;
  final AppStrings t;

  @override
  ConsumerState<_OwnerTile> createState() => _OwnerTileState();
}

class _OwnerTileState extends ConsumerState<_OwnerTile> {
  bool _isOpening = false;

  Future<void> _openChat() async {
    final user = ref.read(currentUserProvider);
    final userData = ref.read(currentUserDataProvider).valueOrNull;

    if (user == null || userData == null) return;

    // Don't open chat with yourself
    if (user.uid == widget.book.ownerId) return;

    setState(() => _isOpening = true);

    try {
      final repository = ref.read(messagingRepositoryProvider);
      final conversationId = await repository.startOrOpenConversation(
        currentUserId: user.uid,
        currentUserName: userData.displayName ?? user.phoneNumber ?? 'User',
        currentUserPhoto: userData.photoUrl,
        currentUserIsPremium: userData.isPremium,
        otherUserId: widget.book.ownerId,
        otherUserName: widget.book.ownerName,
        otherUserPhoto: widget.book.ownerPhotoURL,
        otherUserIsPremium: widget.book.ownerIsPremium,
      );

      if (!mounted) return;
      context.push(AppRoutes.chat(conversationId));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to open chat: ${e.toString().replaceAll('Exception: ', '')}',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isOpening = false);
    }
  }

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
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: isOwnBook || _isOpening ? null : _openChat,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              PremiumAvatar(
                radius: 30,
                photoUrl: ownerPhotoUrl,
                isPremium: ownerIsPremium,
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
                          Icon(
                            Icons.workspace_premium,
                            size: 18,
                            color: Theme.of(context).colorScheme.tertiary,
                          ),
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
              if (_isOpening)
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                )
              else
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
