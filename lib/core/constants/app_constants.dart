class AppConstants {
  // Egyptian Cities
  static const List<String> egyptianCities = [
    'Cairo',
    'Alexandria',
    'Giza',
    'Shubra El Kheima',
    'Port Said',
    'Suez',
    'Luxor',
    'Aswan',
    'Mansoura',
    'Tanta',
    'Ismailia',
    'Damietta',
    'Zagazig',
    'Asyut',
    'Minya',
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

  // Common Cairo Neighborhoods (example)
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
    'Other',
  ];

  // Common Alexandria Neighborhoods (example)
  static const List<String> alexandriaNeighborhoods = [
    'Stanley',
    'Sidi Bishr',
    'Gleem',
    'Saba Pasha',
    'Smouha',
    'Miami',
    'Montaza',
    'Other',
  ];

  /// Neighborhoods for a given city (Cairo, Alexandria get lists; others get [Other]).
  static List<String> neighborhoodsForCity(String? city) {
    if (city == null || city.isEmpty) return ['Other'];
    switch (city) {
      case 'Cairo':
        return cairoNeighborhoods;
      case 'Alexandria':
        return alexandriaNeighborhoods;
      default:
        return ['Other'];
    }
  }
}
