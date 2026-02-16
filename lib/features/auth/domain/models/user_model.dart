class UserModel {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String? phoneNumber;
  final String? city;
  final String? neighborhood;
  final List<String> favoriteGenres;
  final List<String> languages;
  final String? bio;
  final int booksCount;
  final int clubsCount;
  final int swapsCount;
  final DateTime createdAt;
  final bool isPremium;
  final DateTime? premiumExpiryDate;

  UserModel({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.phoneNumber,
    this.city,
    this.neighborhood,
    this.favoriteGenres = const [],
    this.languages = const [],
    this.bio,
    this.booksCount = 0,
    this.clubsCount = 0,
    this.swapsCount = 0,
    required this.createdAt,
    this.isPremium = false,
    this.premiumExpiryDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'phoneNumber': phoneNumber,
      'city': city,
      'neighborhood': neighborhood,
      'favoriteGenres': favoriteGenres,
      'languages': languages,
      'bio': bio,
      'booksCount': booksCount,
      'clubsCount': clubsCount,
      'swapsCount': swapsCount,
      'createdAt': createdAt.toIso8601String(),
      'isPremium': isPremium,
      'premiumExpiryDate': premiumExpiryDate?.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'],
      photoUrl: map['photoUrl'],
      phoneNumber: map['phoneNumber'],
      city: map['city'],
      neighborhood: map['neighborhood'],
      favoriteGenres: List<String>.from(map['favoriteGenres'] ?? []),
      languages: List<String>.from(map['languages'] ?? []),
      bio: map['bio'],
      booksCount: map['booksCount'] ?? 0,
      clubsCount: map['clubsCount'] ?? 0,
      swapsCount: map['swapsCount'] ?? 0,
      createdAt:
          DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      isPremium: map['isPremium'] ?? false,
      premiumExpiryDate: map['premiumExpiryDate'] != null
          ? DateTime.tryParse(map['premiumExpiryDate'].toString())
          : null,
    );
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    String? phoneNumber,
    String? city,
    String? neighborhood,
    List<String>? favoriteGenres,
    List<String>? languages,
    String? bio,
    int? booksCount,
    int? clubsCount,
    int? swapsCount,
    DateTime? createdAt,
    bool? isPremium,
    DateTime? premiumExpiryDate,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      city: city ?? this.city,
      neighborhood: neighborhood ?? this.neighborhood,
      favoriteGenres: favoriteGenres ?? this.favoriteGenres,
      languages: languages ?? this.languages,
      bio: bio ?? this.bio,
      booksCount: booksCount ?? this.booksCount,
      clubsCount: clubsCount ?? this.clubsCount,
      swapsCount: swapsCount ?? this.swapsCount,
      createdAt: createdAt ?? this.createdAt,
      isPremium: isPremium ?? this.isPremium,
      premiumExpiryDate: premiumExpiryDate ?? this.premiumExpiryDate,
    );
  }
}
