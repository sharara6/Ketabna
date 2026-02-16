import 'package:cloud_firestore/cloud_firestore.dart';

class Conversation {
  final String id;
  final List<String> participantIds;
  final List<String> participantNames;
  final List<String?> participantPhotos;
  final List<bool> participantIsPremium;
  final String lastMessage;
  final DateTime lastMessageAt;
  final Map<String, int> unreadCount;
  /// Swap request: whether the recipient has accepted the swap.
  final bool accepted;
  /// User ID who requested the swap (book detail requester).
  final String? requesterId;
  /// Book the requester wants (owner's book).
  final String? requestedBookId;
  final String? requestedBookTitle;
  /// Titles of books the requester offered for swap (for auto-accept matching).
  final List<String> offeredBookTitles;

  Conversation({
    required this.id,
    required this.participantIds,
    required this.participantNames,
    required this.participantPhotos,
    List<bool>? participantIsPremium,
    required this.lastMessage,
    required this.lastMessageAt,
    required this.unreadCount,
    this.accepted = true,
    this.requesterId,
    this.requestedBookId,
    this.requestedBookTitle,
    List<String>? offeredBookTitles,
  })  : participantIsPremium = participantIsPremium ?? [false, false],
        offeredBookTitles = offeredBookTitles ?? [];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'participantIds': participantIds,
      'participantNames': participantNames,
      'participantPhotos': participantPhotos,
      'participantIsPremium': participantIsPremium,
      'lastMessage': lastMessage,
      'lastMessageAt': Timestamp.fromDate(lastMessageAt),
      'unreadCount': unreadCount,
      'accepted': accepted,
      'requesterId': requesterId,
      'requestedBookId': requestedBookId,
      'requestedBookTitle': requestedBookTitle,
      'offeredBookTitles': offeredBookTitles,
    };
  }

  factory Conversation.fromMap(Map<String, dynamic> map) {
    final photos = map['participantPhotos'];
    final premium = map['participantIsPremium'];
    final offered = map['offeredBookTitles'];
    return Conversation(
      id: map['id'] as String,
      participantIds: List<String>.from(map['participantIds'] as List),
      participantNames: List<String>.from(map['participantNames'] as List),
      participantPhotos: photos != null
          ? (photos as List).map((e) => e as String?).toList()
          : [null, null],
      participantIsPremium: premium != null
          ? List<bool>.from(premium as List)
          : [false, false],
      lastMessage: map['lastMessage'] as String,
      lastMessageAt: (map['lastMessageAt'] as Timestamp).toDate(),
      unreadCount: Map<String, int>.from(map['unreadCount'] as Map),
      accepted: map['accepted'] as bool? ?? true, // old convos without field = accepted
      requesterId: map['requesterId'] as String?,
      requestedBookId: map['requestedBookId'] as String?,
      requestedBookTitle: map['requestedBookTitle'] as String?,
      offeredBookTitles: offered != null
          ? List<String>.from(offered as List)
          : [],
    );
  }

  Conversation copyWith({
    String? id,
    List<String>? participantIds,
    List<String>? participantNames,
    List<String?>? participantPhotos,
    List<bool>? participantIsPremium,
    String? lastMessage,
    DateTime? lastMessageAt,
    Map<String, int>? unreadCount,
    bool? accepted,
    String? requesterId,
    String? requestedBookId,
    String? requestedBookTitle,
    List<String>? offeredBookTitles,
  }) {
    return Conversation(
      id: id ?? this.id,
      participantIds: participantIds ?? this.participantIds,
      participantNames: participantNames ?? this.participantNames,
      participantPhotos: participantPhotos ?? this.participantPhotos,
      participantIsPremium: participantIsPremium ?? this.participantIsPremium,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
      accepted: accepted ?? this.accepted,
      requesterId: requesterId ?? this.requesterId,
      requestedBookId: requestedBookId ?? this.requestedBookId,
      requestedBookTitle: requestedBookTitle ?? this.requestedBookTitle,
      offeredBookTitles: offeredBookTitles ?? this.offeredBookTitles,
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

  /// Get whether the other user is premium (not current user)
  bool getOtherUserIsPremium(String currentUserId) {
    if (participantIsPremium.length < 2) return false;
    final otherIndex = participantIds.indexOf(currentUserId) == 0 ? 1 : 0;
    return participantIsPremium[otherIndex];
  }

  /// Get unread count for current user
  int getUnreadCount(String currentUserId) {
    return unreadCount[currentUserId] ?? 0;
  }
}
