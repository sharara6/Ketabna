/// Named route paths for go_router (supports deep linking).
abstract class AppRoutes {
  /// Root path; app opens here (redirect sends unauthenticated users to phone verification).
  static const String root = '/';
  static const String login = '/login';
  static const String phoneVerification = '/phone-verification';
  static const String home = '/home';
  static const String onboarding = '/onboarding';
  static const String profileSetup = '/profile-setup';
  static const String profile = '/profile';
  /// Full-screen profile overflow: my books, edit profile, language, privacy, etc.
  static const String profileMenu = '/profile/menu';
  static const String addBook = '/add-book';
  static const String myBooks = '/my-books';

  /// Book detail path; use bookDetail(id) for full path.
  static const String bookDetailPath = '/book';
  static String bookDetail(String bookId) => '$bookDetailPath/$bookId';

  /// Edit book path; use editBook(id) for full path.
  static const String editBookPath = '/edit-book';
  static String editBook(String bookId) => '$editBookPath/$bookId';

  /// Book clubs routes
  static const String clubs = '/clubs';
  static String clubsWithTab(String tab) => '$clubs?tab=$tab';
  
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

  /// Messaging routes
  static const String conversations = '/conversations';

  /// Swap requests screen (Received / Sent tabs; history is a separate route).
  static const String requests = '/requests';
  static const String requestsHistory = '/requests/history';

  /// Single swap request detail; use [swapRequestDetail] for full path.
  static const String swapRequestDetailPath = '/requests/request';
  static String swapRequestDetail(String requestId) => '$swapRequestDetailPath/$requestId';

  /// Chat screen path; use chat(id) for full path.
  static const String chatPath = '/chat';
  static String chat(String conversationId) => '$chatPath/$conversationId';

  /// Blocked users management (profile menu).
  static const String blockedUsers = '/profile/blocked-users';
}
