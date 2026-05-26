import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/books/data/repositories/books_repository.dart';
import 'package:ketabna/features/books/domain/models/book_model.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/moderation/presentation/providers/moderation_provider.dart';

final booksRepositoryProvider = Provider<BooksRepository>((ref) {
  return BooksRepository();
});

/// Filter state for the swap feed (home screen).
class SwapFeedFilters {
  final String? city;
  final String? genre;
  final String? language;
  final String? condition;
  final String searchQuery;

  const SwapFeedFilters({
    this.city,
    this.genre,
    this.language,
    this.condition,
    this.searchQuery = '',
  });

  SwapFeedFilters copyWith({
    String? city,
    String? genre,
    String? language,
    String? condition,
    String? searchQuery,
  }) {
    return SwapFeedFilters(
      city: city ?? this.city,
      genre: genre ?? this.genre,
      language: language ?? this.language,
      condition: condition ?? this.condition,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

final swapFeedFiltersProvider =
    StateNotifierProvider<SwapFeedFiltersNotifier, SwapFeedFilters>((ref) {
  return SwapFeedFiltersNotifier();
});

class SwapFeedFiltersNotifier extends StateNotifier<SwapFeedFilters> {
  SwapFeedFiltersNotifier() : super(const SwapFeedFilters());

  void setCity(String? city) => state = state.copyWith(city: city);
  void setGenre(String? genre) => state = state.copyWith(genre: genre);
  void setLanguage(String? language) => state = state.copyWith(language: language);
  void setCondition(String? condition) => state = state.copyWith(condition: condition);
  void setSearchQuery(String query) => state = state.copyWith(searchQuery: query);
  void clearFilters() => state = const SwapFeedFilters();
}

/// Stream of books for the swap feed with filters applied. Search (title/author) is applied client-side.
/// Excludes books owned by the current user. Waits for auth so Firestore rules pass on first load.
final swapFeedBooksProvider = StreamProvider<List<BookModel>>((ref) {
  final currentUser = ref.watch(currentUserProvider);
  if (currentUser == null) return Stream.value([]);

  final repo = ref.watch(booksRepositoryProvider);
  final filters = ref.watch(swapFeedFiltersProvider);
  final currentUserId = currentUser.uid;
  final blockedIds = ref.watch(blockedUserIdsProvider).valueOrNull ?? {};

  return repo.streamAvailableBooks(
    city: filters.city,
    genre: filters.genre,
    language: filters.language,
    condition: filters.condition,
  ).map((books) {
    var filtered = books
        .where((b) =>
            b.ownerId != currentUserId && !blockedIds.contains(b.ownerId))
        .toList();

    // Apply search query
    final q = filters.searchQuery.trim().toLowerCase();
    if (q.isEmpty) return filtered;
    return filtered.where((b) {
      return b.title.toLowerCase().contains(q) ||
          b.author.toLowerCase().contains(q);
    }).toList();
  });
});

/// Fetches a single book by id for the detail screen. Waits for auth so Firestore rules pass on first load.
final bookDetailProvider =
    FutureProvider.family<BookModel?, String>((ref, bookId) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;

  final repo = ref.watch(booksRepositoryProvider);
  return repo.getBook(bookId);
});

/// Stream of books owned by the current user for "My Books" screen.
final myBooksProvider = StreamProvider<List<BookModel>>((ref) {
  final repo = ref.watch(booksRepositoryProvider);
  final currentUser = ref.watch(currentUserProvider);
  final userId = currentUser?.uid;

  if (userId == null) {
    return Stream.value([]);
  }

  return repo.streamMyBooks(userId);
});
