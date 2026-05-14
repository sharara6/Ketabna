import 'package:cloud_firestore/cloud_firestore.dart';

class Discussion {
  final String id;
  final String clubId;
  final String authorId;
  final String authorName;
  final String? authorPhotoURL;
  final bool authorIsPremium;
  final String content;
  final DateTime createdAt;
  final int likesCount;
  final int repliesCount;

  Discussion({
    required this.id,
    required this.clubId,
    required this.authorId,
    required this.authorName,
    this.authorPhotoURL,
    this.authorIsPremium = false,
    required this.content,
    required this.createdAt,
    required this.likesCount,
    required this.repliesCount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clubId': clubId,
      'authorId': authorId,
      'authorName': authorName,
      'authorPhotoURL': authorPhotoURL,
      'authorIsPremium': authorIsPremium,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
      'likesCount': likesCount,
      'repliesCount': repliesCount,
    };
  }

  factory Discussion.fromMap(Map<String, dynamic> map) {
    return Discussion(
      id: map['id'] as String,
      clubId: map['clubId'] as String,
      authorId: map['authorId'] as String,
      authorName: map['authorName'] as String,
      authorPhotoURL: map['authorPhotoURL'] as String?,
      authorIsPremium: map['authorIsPremium'] as bool? ?? false,
      content: map['content'] as String,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      likesCount: map['likesCount'] as int? ?? 0,
      repliesCount: map['repliesCount'] as int? ?? 0,
    );
  }

  Discussion copyWith({
    String? id,
    String? clubId,
    String? authorId,
    String? authorName,
    String? authorPhotoURL,
    bool? authorIsPremium,
    String? content,
    DateTime? createdAt,
    int? likesCount,
    int? repliesCount,
  }) {
    return Discussion(
      id: id ?? this.id,
      clubId: clubId ?? this.clubId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorPhotoURL: authorPhotoURL ?? this.authorPhotoURL,
      authorIsPremium: authorIsPremium ?? this.authorIsPremium,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      likesCount: likesCount ?? this.likesCount,
      repliesCount: repliesCount ?? this.repliesCount,
    );
  }
}
