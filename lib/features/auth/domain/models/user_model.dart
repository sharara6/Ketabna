import 'package:cloud_firestore/cloud_firestore.dart';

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
  final DateTime? premiumExpiresAt;
  final bool isTrial;
  final DateTime? trialActivatedAt;
  final bool trialEnded;
  final DateTime? trialEndedAt;
  final PremiumWaitlist premiumWaitlist;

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
    this.premiumExpiresAt,
    this.isTrial = false,
    this.trialActivatedAt,
    this.trialEnded = false,
    this.trialEndedAt,
    this.premiumWaitlist = const PremiumWaitlist(),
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
      'premiumExpiresAt': premiumExpiresAt == null
          ? null
          : Timestamp.fromDate(premiumExpiresAt!),
      'isTrial': isTrial,
      'trialActivatedAt': trialActivatedAt == null
          ? null
          : Timestamp.fromDate(trialActivatedAt!),
      'trialEnded': trialEnded,
      'trialEndedAt':
          trialEndedAt == null ? null : Timestamp.fromDate(trialEndedAt!),
      'premiumWaitlist': premiumWaitlist.toMap(),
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
      premiumExpiresAt: _dateFromAny(map['premiumExpiresAt']),
      isTrial: map['isTrial'] ?? false,
      trialActivatedAt: _dateFromAny(map['trialActivatedAt']),
      trialEnded: map['trialEnded'] ?? false,
      trialEndedAt: _dateFromAny(map['trialEndedAt']),
      premiumWaitlist: PremiumWaitlist.fromMap(
        Map<String, dynamic>.from(map['premiumWaitlist'] ?? const {}),
      ),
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
    DateTime? premiumExpiresAt,
    bool? isTrial,
    DateTime? trialActivatedAt,
    bool? trialEnded,
    DateTime? trialEndedAt,
    PremiumWaitlist? premiumWaitlist,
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
      premiumExpiresAt: premiumExpiresAt ?? this.premiumExpiresAt,
      isTrial: isTrial ?? this.isTrial,
      trialActivatedAt: trialActivatedAt ?? this.trialActivatedAt,
      trialEnded: trialEnded ?? this.trialEnded,
      trialEndedAt: trialEndedAt ?? this.trialEndedAt,
      premiumWaitlist: premiumWaitlist ?? this.premiumWaitlist,
    );
  }
}

DateTime? _dateFromAny(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  return DateTime.tryParse(value.toString());
}

class PremiumWaitlist {
  final bool joined;
  final DateTime? joinedAt;
  final String? email;

  const PremiumWaitlist({
    this.joined = false,
    this.joinedAt,
    this.email,
  });

  Map<String, dynamic> toMap() {
    return {
      'joined': joined,
      'joinedAt': joinedAt == null ? null : Timestamp.fromDate(joinedAt!),
      'email': email,
    };
  }

  factory PremiumWaitlist.fromMap(Map<String, dynamic> map) {
    return PremiumWaitlist(
      joined: map['joined'] ?? false,
      joinedAt: _dateFromAny(map['joinedAt']),
      email: map['email'],
    );
  }
}
