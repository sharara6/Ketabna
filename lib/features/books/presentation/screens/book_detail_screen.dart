import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/books/domain/models/book_model.dart';
import 'package:ketabna/features/books/presentation/providers/books_provider.dart';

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
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: book.coverImageURL.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: book.coverImageURL,
                            width: 200,
                            height: 300,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => const SizedBox(
                              width: 200,
                              height: 300,
                              child: Center(child: CircularProgressIndicator()),
                            ),
                            errorWidget: (_, __, ___) => _coverPlaceholder(context, 200, 300),
                          )
                        : _coverPlaceholder(context, 200, 300),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  book.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  book.author,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 16),
                _DetailChip(
                  label: t.genres,
                  value: t.genreOptionLabel(book.genre),
                ),
                _DetailChip(
                  label: t.bookLanguageLabel,
                  value: t.bookLanguageOptionLabel(book.language),
                ),
                _DetailChip(
                  label: t.conditionLabel,
                  value: t.bookConditionOptionLabel(book.condition),
                ),
                if (book.description != null && book.description!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    t.descriptionLabel,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    book.description!,
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  t.viewProfile,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                _OwnerTile(book: book, t: t),
                const SizedBox(height: 32),
                if (currentUser != null && currentUser.uid != book.ownerId)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(t.requestSwap),
                          ),
                        );
                        // Stage 4: Navigate to chat
                      },
                      icon: const Icon(Icons.swap_horiz),
                      label: Text(t.requestSwap),
                    ),
                  )
                else if (currentUser != null && currentUser.uid == book.ownerId)
                  Text(
                    t.yourListing,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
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

class _DetailChip extends StatelessWidget {
  const _DetailChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }
}

class _OwnerTile extends ConsumerWidget {
  const _OwnerTile({required this.book, required this.t});

  final BookModel book;
  final AppStrings t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationText = [
      if (book.location.city.isNotEmpty) t.cityOptionLabel(book.location.city),
      if (book.location.neighborhood.isNotEmpty) book.location.neighborhood,
    ].join(', ');
    return InkWell(
      onTap: () {
        // Stage 4 or later: navigate to user public profile
        // context.push(AppRoutes.userProfile(book.ownerId));
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              backgroundImage: book.ownerPhotoURL != null &&
                      book.ownerPhotoURL!.isNotEmpty
                  ? CachedNetworkImageProvider(book.ownerPhotoURL!)
                  : null,
              child: book.ownerPhotoURL == null || book.ownerPhotoURL!.isEmpty
                  ? Icon(
                      Icons.person,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.ownerName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  if (locationText.isNotEmpty)
                    Text(
                      locationText,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
