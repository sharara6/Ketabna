import 'package:cloud_firestore/cloud_firestore.dart';

class Conversation {
  final String id;
  final List<String> participantIds;
  final List<String> participantNames;
  final List<String?> participantPhotos;
  final String lastMessage;
  final DateTime lastMessageAt;
  final Map<String, int> unreadCount;

  Conversation({
    required this.id,
    required this.participantIds,
    required this.participantNames,
    required this.participantPhotos,
    required this.lastMessage,
    required this.lastMessageAt,
    required this.unreadCount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'participantIds': participantIds,
      'participantNames': participantNames,
      'participantPhotos': participantPhotos,
      'lastMessage': lastMessage,
      'lastMessageAt': Timestamp.fromDate(lastMessageAt),
      'unreadCount': unreadCount,
    };
  }

  factory Conversation.fromMap(Map<String, dynamic> map) {
    return Conversation(
      id: map['id'] as String,
      participantIds: List<String>.from(map['participantIds'] as List),
      participantNames: List<String>.from(map['participantNames'] as List),
      participantPhotos: (map['participantPhotos'] as List).map((e) => e as String?).toList(),
      lastMessage: map['lastMessage'] as String,
      lastMessageAt: (map['lastMessageAt'] as Timestamp).toDate(),
      unreadCount: Map<String, int>.from(map['unreadCount'] as Map),
    );
  }

  Conversation copyWith({
    String? id,
    List<String>? participantIds,
    List<String>? participantNames,
    List<String?>? participantPhotos,
    String? lastMessage,
    DateTime? lastMessageAt,
    Map<String, int>? unreadCount,
  }) {
    return Conversation(
      id: id ?? this.id,
      participantIds: participantIds ?? this.participantIds,
      participantNames: participantNames ?? this.participantNames,
      participantPhotos: participantPhotos ?? this.participantPhotos,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  /// Get the other user's name (not current user)
  String getOtherUserName(String currentUserId) {
    final currentIndex = participantIds.indexOf(currentUserId);
    final otherIndex = currentIndex == 0 ? 1 : 0;
    return participantNames[otherIndex];
  }

  /// Get the other user's photo (not current user)
  String? getOtherUserPhoto(String currentUserId) {
    final currentIndex = participantIds.indexOf(currentUserId);
    final otherIndex = currentIndex == 0 ? 1 : 0;
    return participantPhotos[otherIndex];
  }

  /// Get the other user's ID (not current user)
  String getOtherUserId(String currentUserId) {
    return participantIds.firstWhere((id) => id != currentUserId);
  }

  /// Get unread count for current user
  int getUnreadCount(String currentUserId) {
    return unreadCount[currentUserId] ?? 0;
  }
}
