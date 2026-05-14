class AppConstants {
  // Egyptian Cities
  static const List<String> egyptianCities = [
    'Cairo',
    'Giza',
    'Alexandria',
    'Other',
  ];

  // Book Genres
  static const List<String> bookGenres = [
    'Fiction',
    'Non-Fiction',
    'Science',
    'Politics',
    'History',
    'Biography',
    'Philosophy',
    'Religion',
    'Literature',
    'Poetry',
    'Mystery',
    'Thriller',
    'Romance',
    'Fantasy',
    'Science Fiction',
    'Horror',
    'Self-Help',
    'Business',
    'Art',
    'Music',
    'Other',
  ];

  // Languages
  static const List<String> languages = [
    'Arabic',
    'English',
    'Other languages',
  ];

  // Common Cairo Neighborhoods
  static const List<String> cairoNeighborhoods = [
    'Zamalek',
    'Maadi',
    'Heliopolis',
    'Nasr City',
    'New Cairo',
    '6th of October',
    'Dokki',
    'Mohandessin',
    'Garden City',
    'Downtown',
    'Giza Square',
    'Shubra',
    'Abbasia',
    'Tawfiq',
    'Rod El Farag',
    'Imbaba',
    'Kasr El Nile',
    'Bulaq',
    'Fatih',
    'Other',
  ];

  // Common Giza Neighborhoods
  static const List<String> gizaNeighborhoods = [
    'Dokki',
    'Haraneya',
    'Agouza',
    'Mohandessin',
    '6th of October City',
    'Sheikh Zayed',
    'New Giza',
    'Haram',
    'Kerdasa',
    'Wahat',
    'Badrasheen',
    'Fayoum Road',
    'Imbaba',
    'Bulaq',
    'Pyramids Area',
    'Giza Square',
    'Zamalek',
    '15 May City',
    'Nahia City',
    'Other',
  ];

  // Common Alexandria Neighborhoods
  static const List<String> alexandriaNeighborhoods = [
    'Stanley',
    'Sidi Bishr',
    'Gleem',
    'Saba Pasha',
    'Smouha',
    'Miami',
    'Montaza',
    'Assafra',
    'Mandara',
    'Bahary',
    'Azarita',
    'Sporting',
    'Mahatet Masr',
    'Nuzha',
    'Loran',
    'Muharam Beh',
    'Ramleh Station',
    'Cleopatra',
    'San Stefano',
    'Rushdy',
    'Agami',
    'New Alamein',
    'Other',
  ];

  // Book condition (for listing)
  static const List<String> bookConditions = [
    'Like New',
    'Good',
    'Fair',
    'Poor',
  ];

  // Book language (for listing: Arabic, English, Other)
  static const List<String> bookLanguages = [
    'Arabic',
    'English',
    'Other',
  ];

  // Club languages (for clubs: Arabic, English, Both)
  static const List<String> clubLanguages = [
    'Arabic',
    'English',
    'Both',
  ];

  /// Free users can list up to this many books.
  static const int freeUserBookLimit = 5;

  /// Free users can join up to this many clubs.
  static const int freeUserClubLimit = 3;

  /// Free users can start this many new conversations per month.
  static const int freeUserChatLimitPerMonth = 10;

  /// Free users can have this many active (pending) swap requests at once.
  static const int freeUserActiveSwapRequestLimit = 5;

  /// Free users can send this many new swap requests per month.
  static const int freeUserNewRequestsPerMonth = 10;

  /// Neighborhoods for a given city (Cairo, Giza, Alexandria get lists; others get [Other]).
  static List<String> neighborhoodsForCity(String? city) {
    if (city == null || city.isEmpty) return ['Other'];
    switch (city) {
      case 'Cairo':
        return cairoNeighborhoods;
      case 'Giza':
        return gizaNeighborhoods;
      case 'Alexandria':
        return alexandriaNeighborhoods;
      default:
        return ['Other'];
    }
  }

  /// Public privacy policy URL (open from profile menu). Replace with your live page.
  static const String privacyPolicyUrl = 'https://ketabna.app/privacy';

  /// HTTPS invite links (clickable in chat apps). Hosted on Firebase; opens the app.
  static const String clubInviteWebHost = 'ketabna-53a81.web.app';
  static const String clubInviteScheme = 'ketabna';
  static const String clubInviteHost = 'ketabna.app';
  static const String clubInvitePathPrefix = '/club';

  /// Shareable https URL — tappable in WhatsApp, SMS, etc.
  static String clubInviteUrl(String clubId) =>
      'https://$clubInviteWebHost$clubInvitePathPrefix/$clubId';

  /// In-app / redirect target used by the hosting page.
  static String clubInviteAppUrl(String clubId) =>
      '$clubInviteScheme://$clubInviteHost$clubInvitePathPrefix/$clubId';

  /// Parses a club id from [uri] (`ketabna://…/club/{id}` or legacy `https://…/club/{id}`).
  static String? parseClubIdFromInviteUri(Uri uri) {
    final path = uri.path;
    const prefix = '$clubInvitePathPrefix/';
    if (path.startsWith(prefix) && path.length > prefix.length) {
      return path.substring(prefix.length).split('/').first;
    }
    return null;
  }

  static String? parseClubIdFromInviteLink(String link) {
    try {
      return parseClubIdFromInviteUri(Uri.parse(link.trim()));
    } catch (_) {
      return null;
    }
  }
}
