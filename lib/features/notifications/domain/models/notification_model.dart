import 'package:cloud_firestore/cloud_firestore.dart';

enum AppNotificationType {
  swapRequest,
  swapAccepted,
  swapDeclined,
  swapCompleted,
  newMessage,
  newDiscussion,
  newReply,
  bookSuggestion,
  clubSuggestion,
}

extension AppNotificationTypeX on AppNotificationType {
  String get value {
    switch (this) {
      case AppNotificationType.swapRequest:
        return 'swap_request';
      case AppNotificationType.swapAccepted:
        return 'swap_accepted';
      case AppNotificationType.swapDeclined:
        return 'swap_declined';
      case AppNotificationType.swapCompleted:
        return 'swap_completed';
      case AppNotificationType.newMessage:
        return 'new_message';
      case AppNotificationType.newDiscussion:
        return 'new_discussion';
      case AppNotificationType.newReply:
        return 'new_reply';
      case AppNotificationType.bookSuggestion:
        return 'book_suggestion';
      case AppNotificationType.clubSuggestion:
        return 'club_suggestion';
    }
  }

  static AppNotificationType fromValue(String value) {
    switch (value) {
      case 'swap_request':
        return AppNotificationType.swapRequest;
      case 'swap_accepted':
        return AppNotificationType.swapAccepted;
      case 'swap_declined':
        return AppNotificationType.swapDeclined;
      case 'swap_completed':
        return AppNotificationType.swapCompleted;
      case 'new_message':
        return AppNotificationType.newMessage;
      case 'new_discussion':
        return AppNotificationType.newDiscussion;
      case 'new_reply':
        return AppNotificationType.newReply;
      case 'book_suggestion':
        return AppNotificationType.bookSuggestion;
      case 'club_suggestion':
        return AppNotificationType.clubSuggestion;
      default:
        return AppNotificationType.newMessage;
    }
  }
}

class AppNotification {
  final String id;
  final String userId;
  final AppNotificationType type;
  final String title;
  final String body;

  /// Navigation data: requestId, conversationId, clubId, discussionId, etc.
  final Map<String, dynamic> data;

  final bool isRead;
  final DateTime createdAt;
  final String? senderName;
  final String? senderPhotoURL;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    required this.data,
    required this.isRead,
    required this.createdAt,
    this.senderName,
    this.senderPhotoURL,
  });

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    final ts = map['createdAt'];
    final createdAt = ts is Timestamp
        ? ts.toDate()
        : ts is DateTime
            ? ts
            : DateTime.now();
    return AppNotification(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      type: AppNotificationTypeX.fromValue(map['type'] as String? ?? ''),
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      data: Map<String, dynamic>.from(map['data'] as Map? ?? {}),
      isRead: map['isRead'] as bool? ?? false,
      createdAt: createdAt,
      senderName: map['senderName'] as String?,
      senderPhotoURL: map['senderPhotoURL'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type.value,
      'title': title,
      'body': body,
      'data': data,
      'isRead': isRead,
      'createdAt': Timestamp.fromDate(createdAt),
      if (senderName != null) 'senderName': senderName,
      if (senderPhotoURL != null) 'senderPhotoURL': senderPhotoURL,
    };
  }

  AppNotification copyWith({
    String? id,
    String? userId,
    AppNotificationType? type,
    String? title,
    String? body,
    Map<String, dynamic>? data,
    bool? isRead,
    DateTime? createdAt,
    String? senderName,
    String? senderPhotoURL,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      data: data ?? this.data,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      senderName: senderName ?? this.senderName,
      senderPhotoURL: senderPhotoURL ?? this.senderPhotoURL,
    );
  }
}
