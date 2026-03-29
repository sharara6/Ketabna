import 'package:cloud_firestore/cloud_firestore.dart';

class BookClub {
  final String id;
  final String name;
  final String description;
  final String? coverImageURL;
  final String creatorId;
  final String? bookTitle; // If book-specific club
  final String? genre; // If genre-based club
  final String language;
  final bool isPrivate;
  final List<String> memberIds;
  final int memberCount;
  final DateTime createdAt;
  final DateTime lastActivityAt;

  BookClub({
    required this.id,
    required this.name,
    required this.description,
    this.coverImageURL,
    required this.creatorId,
    this.bookTitle,
    this.genre,
    required this.language,
    required this.isPrivate,
    required this.memberIds,
    required this.memberCount,
    required this.createdAt,
    required this.lastActivityAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'coverImageURL': coverImageURL,
      'creatorId': creatorId,
      'bookTitle': bookTitle,
      'genre': genre,
      'language': language,
      'isPrivate': isPrivate,
      'memberIds': memberIds,
      'memberCount': memberCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastActivityAt': Timestamp.fromDate(lastActivityAt),
    };
  }

  /// Reads a club from Firestore. [DocumentSnapshot.id] is always used as [id]
  /// so list, detail, and navigation stay aligned even if the stored `id`
  /// field is missing or out of date.
  factory BookClub.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data();
    if (data == null) {
      throw ArgumentError.value(doc.id, 'doc', 'Club document has no data');
    }
    final map = Map<String, dynamic>.from(data as Map);
    map['id'] = doc.id;
    return BookClub.fromMap(map);
  }

  factory BookClub.fromMap(Map<String, dynamic> map) {
    return BookClub(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      coverImageURL: map['coverImageURL'] as String?,
      creatorId: map['creatorId'] as String,
      bookTitle: map['bookTitle'] as String?,
      genre: map['genre'] as String?,
      language: map['language'] as String,
      isPrivate: map['isPrivate'] as bool,
      memberIds: List<String>.from(map['memberIds'] as List),
      memberCount: map['memberCount'] as int,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      lastActivityAt: (map['lastActivityAt'] as Timestamp).toDate(),
    );
  }

  BookClub copyWith({
    String? id,
    String? name,
    String? description,
    String? coverImageURL,
    String? creatorId,
    String? bookTitle,
    String? genre,
    String? language,
    bool? isPrivate,
    List<String>? memberIds,
    int? memberCount,
    DateTime? createdAt,
    DateTime? lastActivityAt,
  }) {
    return BookClub(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      coverImageURL: coverImageURL ?? this.coverImageURL,
      creatorId: creatorId ?? this.creatorId,
      bookTitle: bookTitle ?? this.bookTitle,
      genre: genre ?? this.genre,
      language: language ?? this.language,
      isPrivate: isPrivate ?? this.isPrivate,
      memberIds: memberIds ?? this.memberIds,
      memberCount: memberCount ?? this.memberCount,
      createdAt: createdAt ?? this.createdAt,
      lastActivityAt: lastActivityAt ?? this.lastActivityAt,
    );
  }
}
