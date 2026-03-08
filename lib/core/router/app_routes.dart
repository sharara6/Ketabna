/// Named route paths for go_router (supports deep linking).
abstract class AppRoutes {
  /// Root path; app opens here (redirect sends unauthenticated users to phone verification).
  static const String root = '/';
  static const String login = '/login';
  static const String phoneVerification = '/phone-verification';
  /// Main app shell (bottom nav) paths: Home, My Books, Add Book, Clubs, Profile
  static const String app = '/app';
  static const String home = '$app/home';
  static const String myBooks = '$app/my-books';
  static const String addBook = '$app/add-book';
  static const String clubs = '$app/clubs';
  static const String profile = '$app/profile';

  static const String onboarding = '/onboarding';
  static const String profileSetup = '/profile-setup';

  /// Standalone (opened from top bar only, not in bottom nav)
  static const String requests = '/requests';
  static const String conversations = '/conversations';

  /// Book detail path; use bookDetail(id) for full path.
  static const String bookDetailPath = '/book';
  static String bookDetail(String bookId) => '$bookDetailPath/$bookId';

  /// Edit book path; use editBook(id) for full path.
  static const String editBookPath = '/edit-book';
  static String editBook(String bookId) => '$editBookPath/$bookId';
  
  /// Club detail path; use clubDetail(id) for full path.
  static const String clubDetailPath = '/club';
  static String clubDetail(String clubId) => '$clubDetailPath/$clubId';
  
  /// Create club
  static const String createClub = '/create-club';

  /// My clubs (user's joined clubs)
  static const String myClubs = '/my-clubs';

  /// Discussion thread path; use discussionThread(clubId, discussionId) for full path.
  static const String discussionThreadPath = '/discussion';
  static String discussionThread(String clubId, String discussionId) =>
      '$discussionThreadPath/$clubId/$discussionId';

  /// Chat screen path; use chat(id) for full path.
  static const String chatPath = '/chat';
  static String chat(String conversationId) => '$chatPath/$conversationId';
}
