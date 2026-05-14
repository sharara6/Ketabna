import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/clubs/data/repositories/clubs_repository.dart';
import 'package:ketabna/features/clubs/domain/models/book_club_model.dart';
import 'package:ketabna/features/clubs/domain/models/discussion_model.dart';
import 'package:ketabna/features/clubs/domain/models/reply_model.dart';

/// Club list filters
class ClubFilters {
  final String? genre;
  final String? language;
  final String searchQuery;

  ClubFilters({
    this.genre,
    this.language,
    this.searchQuery = '',
  });

  ClubFilters copyWith({
    String? genre,
    String? language,
    String? searchQuery,
  }) {
    return ClubFilters(
      genre: genre ?? this.genre,
      language: language ?? this.language,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

/// Club filters state notifier
class ClubFiltersNotifier extends StateNotifier<ClubFilters> {
  ClubFiltersNotifier() : super(ClubFilters());

  void setGenre(String? genre) {
    state = state.copyWith(genre: genre);
  }

  void setLanguage(String? language) {
    state = state.copyWith(language: language);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void clearFilters() {
    state = ClubFilters();
  }
}

/// Provider for club filters
final clubFiltersProvider =
    StateNotifierProvider<ClubFiltersNotifier, ClubFilters>((ref) {
  return ClubFiltersNotifier();
});

/// Provider for public clubs stream with filters applied.
/// Waits for auth so Firestore rules (isSignedIn) pass on first load.
final publicClubsProvider = StreamProvider<List<BookClub>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);

  final repository = ref.watch(clubsRepositoryProvider);
  final filters = ref.watch(clubFiltersProvider);

  final clubsStream = repository.streamPublicClubs(
    genre: filters.genre,
    language: filters.language,
  );

  return clubsStream.map((clubs) {
    var result =
        clubs.where((club) => !club.memberIds.contains(user.uid)).toList();

    if (filters.searchQuery.isNotEmpty) {
      final query = filters.searchQuery.toLowerCase();
      result = result.where((club) {
        return club.name.toLowerCase().contains(query) ||
            club.description.toLowerCase().contains(query) ||
            (club.bookTitle?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    return result;
  });
});

/// Provider for a single club. Waits for auth so Firestore rules pass on first load.
final clubDetailProvider =
    FutureProvider.family<BookClub?, String>((ref, clubId) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;

  final repository = ref.watch(clubsRepositoryProvider);
  return repository.getClub(clubId);
});

/// Provider for user's joined clubs count (for free user limit)
final userClubsCountProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(clubsRepositoryProvider);
  final user = ref.watch(currentUserProvider);
  
  if (user == null) return 0;
  
  return repository.getUserClubsCount(user.uid);
});

/// Provider to check if user is a member of a club
final isClubMemberProvider =
    FutureProvider.family<bool, String>((ref, clubId) async {
  final repository = ref.watch(clubsRepositoryProvider);
  final user = ref.watch(currentUserProvider);
  
  if (user == null) return false;
  
  return repository.isUserMember(clubId, user.uid);
});

/// Provider for club discussions stream. Waits for auth so Firestore rules pass on first load.
final clubDiscussionsProvider =
    StreamProvider.family<List<Discussion>, String>((ref, clubId) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);

  final repository = ref.watch(clubsRepositoryProvider);
  return repository.streamClubDiscussions(clubId);
});

/// Provider for a single discussion (real-time stream). Waits for auth so Firestore rules pass on first load.
final discussionDetailProvider =
    StreamProvider.family<Discussion?, String>((ref, discussionId) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);

  final repository = ref.watch(clubsRepositoryProvider);
  return repository.streamDiscussion(discussionId);
});

/// Provider for discussion replies stream. Waits for auth so Firestore rules pass on first load.
final discussionRepliesProvider =
    StreamProvider.family<List<Reply>, String>((ref, discussionId) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);

  final repository = ref.watch(clubsRepositoryProvider);
  return repository.streamDiscussionReplies(discussionId);
});

/// Provider for user's joined clubs stream
final myClubsProvider = StreamProvider<List<BookClub>>((ref) {
  final repository = ref.watch(clubsRepositoryProvider);
  final user = ref.watch(currentUserProvider);
  
  if (user == null) {
    return Stream.value([]);
  }
  
  return repository.streamUserClubs(user.uid);
});
