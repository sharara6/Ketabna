import 'package:cloud_firestore/cloud_firestore.dart';

class Reply {
  final String id;
  final String discussionId;
  final String authorId;
  final String authorName;
  final String? authorPhotoURL;
  final bool authorIsPremium;
  final String content;
  final DateTime createdAt;

  Reply({
    required this.id,
    required this.discussionId,
    required this.authorId,
    required this.authorName,
    this.authorPhotoURL,
    this.authorIsPremium = false,
    required this.content,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'discussionId': discussionId,
      'authorId': authorId,
      'authorName': authorName,
      'authorPhotoURL': authorPhotoURL,
      'authorIsPremium': authorIsPremium,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Reply.fromMap(Map<String, dynamic> map) {
    return Reply(
      id: map['id'] as String,
      discussionId: map['discussionId'] as String,
      authorId: map['authorId'] as String,
      authorName: map['authorName'] as String,
      authorPhotoURL: map['authorPhotoURL'] as String?,
      authorIsPremium: map['authorIsPremium'] as bool? ?? false,
      content: map['content'] as String,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Reply copyWith({
    String? id,
    String? discussionId,
    String? authorId,
    String? authorName,
    String? authorPhotoURL,
    bool? authorIsPremium,
    String? content,
    DateTime? createdAt,
  }) {
    return Reply(
      id: id ?? this.id,
      discussionId: discussionId ?? this.discussionId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorPhotoURL: authorPhotoURL ?? this.authorPhotoURL,
      authorIsPremium: authorIsPremium ?? this.authorIsPremium,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
