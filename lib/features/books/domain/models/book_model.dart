import 'package:cloud_firestore/cloud_firestore.dart';

/// Location for a book (city + neighborhood).
class BookLocation {
  final String city;
  final String neighborhood;

  const BookLocation({required this.city, required this.neighborhood});

  Map<String, dynamic> toMap() => {
        'city': city,
        'neighborhood': neighborhood,
      };

  factory BookLocation.fromMap(Map<String, dynamic> map) {
    return BookLocation(
      city: map['city'] ?? '',
      neighborhood: map['neighborhood'] ?? '',
    );
  }
}

/// Book listing for swap. Matches Firestore schema books/{bookId}.
class BookModel {
  final String id;
  final String ownerId;
  final String ownerName;
  final String? ownerPhotoURL;
  final String title;
  final String author;
  final String? isbn;
  final String coverImageURL;
  final String condition; // "Like New", "Good", "Fair", "Poor"
  final String language; // "Arabic", "English", "Both"
  final String genre;
  final String? description;
  final BookLocation location;
  final bool isAvailable;
  final DateTime createdAt;
  final DateTime? swappedAt;
  final bool ownerIsPremium;

  BookModel({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    this.ownerPhotoURL,
    required this.title,
    required this.author,
    this.isbn,
    required this.coverImageURL,
    required this.condition,
    required this.language,
    required this.genre,
    this.description,
    required this.location,
    this.isAvailable = true,
    required this.createdAt,
    this.swappedAt,
    this.ownerIsPremium = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'ownerPhotoURL': ownerPhotoURL,
      'title': title,
      'author': author,
      'isbn': isbn,
      'coverImageURL': coverImageURL,
      'condition': condition,
      'language': language,
      'genre': genre,
      'description': description,
      'location': location.toMap(),
      'isAvailable': isAvailable,
      'createdAt': Timestamp.fromDate(createdAt),
      'swappedAt': swappedAt != null ? Timestamp.fromDate(swappedAt!) : null,
      'ownerIsPremium': ownerIsPremium,
    };
  }

  factory BookModel.fromMap(Map<String, dynamic> map) {
    final createdAt = map['createdAt'];
    final swappedAt = map['swappedAt'];
    return BookModel(
      id: map['id'] ?? '',
      ownerId: map['ownerId'] ?? '',
      ownerName: map['ownerName'] ?? '',
      ownerPhotoURL: map['ownerPhotoURL'],
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      isbn: map['isbn'],
      coverImageURL: map['coverImageURL'] ?? '',
      condition: map['condition'] ?? 'Good',
      language: map['language'] ?? 'English',
      genre: map['genre'] ?? '',
      description: map['description'],
      location: map['location'] != null
          ? BookLocation.fromMap(Map<String, dynamic>.from(map['location']))
          : const BookLocation(city: '', neighborhood: ''),
      isAvailable: map['isAvailable'] ?? true,
      createdAt: createdAt is Timestamp
          ? createdAt.toDate()
          : DateTime.tryParse(createdAt?.toString() ?? '') ?? DateTime.now(),
      swappedAt: swappedAt is Timestamp
          ? swappedAt.toDate()
          : swappedAt != null
              ? DateTime.tryParse(swappedAt.toString())
              : null,
      ownerIsPremium: map['ownerIsPremium'] ?? false,
    );
  }
}
