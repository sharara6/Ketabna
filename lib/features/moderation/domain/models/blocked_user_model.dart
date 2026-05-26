import 'package:cloud_firestore/cloud_firestore.dart';

class BlockedUser {
  final String blockedUserId;
  final String displayName;
  final String? photoUrl;
  final DateTime createdAt;

  const BlockedUser({
    required this.blockedUserId,
    required this.displayName,
    this.photoUrl,
    required this.createdAt,
  });

  factory BlockedUser.fromMap(String id, Map<String, dynamic> map) {
    final ts = map['createdAt'];
    return BlockedUser(
      blockedUserId: id,
      displayName: map['displayName'] as String? ?? '',
      photoUrl: map['photoUrl'] as String?,
      createdAt: ts is Timestamp
          ? ts.toDate()
          : DateTime.tryParse(ts?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'blockedUserId': blockedUserId,
      'displayName': displayName,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
