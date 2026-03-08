import 'package:cloud_firestore/cloud_firestore.dart';

/// Status of a swap request.
enum SwapRequestStatus {
  pending,
  accepted,
  declined,
  completed,
}

/// Structured swap request (book-for-book). Matches Firestore swapRequests/{requestId}.
class SwapRequestModel {
  final String id;
  final SwapRequestStatus status;

  final String requesterId;
  final String requesterName;
  final String? requesterPhoto;

  final String ownerId;
  final String ownerName;
  final String? ownerPhoto;

  final String requestedBookId;
  final String requestedBookTitle;
  final String? requestedBookCover;

  final String offeredBookId;
  final String offeredBookTitle;
  final String? offeredBookCover;

  final String? message;
  final double? distanceKm;

  final String? declineReason;
  final DateTime createdAt;
  final DateTime? respondedAt;
  final DateTime? completedAt;

  final String? conversationId;

  /// Set when requester marks swap complete.
  final bool completedByRequester;
  /// Set when owner marks swap complete. When both true, status becomes completed.
  final bool completedByOwner;

  SwapRequestModel({
    required this.id,
    required this.status,
    required this.requesterId,
    required this.requesterName,
    this.requesterPhoto,
    required this.ownerId,
    required this.ownerName,
    this.ownerPhoto,
    required this.requestedBookId,
    required this.requestedBookTitle,
    this.requestedBookCover,
    required this.offeredBookId,
    required this.offeredBookTitle,
    this.offeredBookCover,
    this.message,
    this.distanceKm,
    this.declineReason,
    required this.createdAt,
    this.respondedAt,
    this.completedAt,
    this.conversationId,
    this.completedByRequester = false,
    this.completedByOwner = false,
  });

  static String _statusToString(SwapRequestStatus s) {
    switch (s) {
      case SwapRequestStatus.pending:
        return 'pending';
      case SwapRequestStatus.accepted:
        return 'accepted';
      case SwapRequestStatus.declined:
        return 'declined';
      case SwapRequestStatus.completed:
        return 'completed';
    }
  }

  static SwapRequestStatus _statusFromString(String? s) {
    switch (s) {
      case 'accepted':
        return SwapRequestStatus.accepted;
      case 'declined':
        return SwapRequestStatus.declined;
      case 'completed':
        return SwapRequestStatus.completed;
      default:
        return SwapRequestStatus.pending;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'status': _statusToString(status),
      'requesterId': requesterId,
      'requesterName': requesterName,
      'requesterPhoto': requesterPhoto,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'ownerPhoto': ownerPhoto,
      'requestedBookId': requestedBookId,
      'requestedBookTitle': requestedBookTitle,
      'requestedBookCover': requestedBookCover,
      'offeredBookId': offeredBookId,
      'offeredBookTitle': offeredBookTitle,
      'offeredBookCover': offeredBookCover,
      'message': message,
      'distance': distanceKm,
      'declineReason': declineReason,
      'createdAt': Timestamp.fromDate(createdAt),
      'respondedAt': respondedAt != null ? Timestamp.fromDate(respondedAt!) : null,
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'conversationId': conversationId,
      'completedByRequester': completedByRequester,
      'completedByOwner': completedByOwner,
    };
  }

  factory SwapRequestModel.fromMap(Map<String, dynamic> map) {
    final createdAt = map['createdAt'];
    final respondedAt = map['respondedAt'];
    final completedAt = map['completedAt'];
    return SwapRequestModel(
      id: map['id'] as String? ?? '',
      status: _statusFromString(map['status'] as String?),
      requesterId: map['requesterId'] as String? ?? '',
      requesterName: map['requesterName'] as String? ?? '',
      requesterPhoto: map['requesterPhoto'] as String?,
      ownerId: map['ownerId'] as String? ?? '',
      ownerName: map['ownerName'] as String? ?? '',
      ownerPhoto: map['ownerPhoto'] as String?,
      requestedBookId: map['requestedBookId'] as String? ?? '',
      requestedBookTitle: map['requestedBookTitle'] as String? ?? '',
      requestedBookCover: map['requestedBookCover'] as String?,
      offeredBookId: map['offeredBookId'] as String? ?? '',
      offeredBookTitle: map['offeredBookTitle'] as String? ?? '',
      offeredBookCover: map['offeredBookCover'] as String?,
      message: map['message'] as String?,
      distanceKm: (map['distance'] as num?)?.toDouble(),
      declineReason: map['declineReason'] as String?,
      createdAt: createdAt is Timestamp
          ? createdAt.toDate()
          : DateTime.tryParse(createdAt?.toString() ?? '') ?? DateTime.now(),
      respondedAt: respondedAt is Timestamp
          ? respondedAt.toDate()
          : respondedAt != null
              ? DateTime.tryParse(respondedAt.toString())
              : null,
      completedAt: completedAt is Timestamp
          ? completedAt.toDate()
          : completedAt != null
              ? DateTime.tryParse(completedAt.toString())
              : null,
      conversationId: map['conversationId'] as String?,
      completedByRequester: map['completedByRequester'] as bool? ?? false,
      completedByOwner: map['completedByOwner'] as bool? ?? false,
    );
  }

  SwapRequestModel copyWith({
    String? id,
    SwapRequestStatus? status,
    String? requesterId,
    String? requesterName,
    String? requesterPhoto,
    String? ownerId,
    String? ownerName,
    String? ownerPhoto,
    String? requestedBookId,
    String? requestedBookTitle,
    String? requestedBookCover,
    String? offeredBookId,
    String? offeredBookTitle,
    String? offeredBookCover,
    String? message,
    double? distanceKm,
    String? declineReason,
    DateTime? createdAt,
    DateTime? respondedAt,
    DateTime? completedAt,
    String? conversationId,
    bool? completedByRequester,
    bool? completedByOwner,
  }) {
    return SwapRequestModel(
      id: id ?? this.id,
      status: status ?? this.status,
      requesterId: requesterId ?? this.requesterId,
      requesterName: requesterName ?? this.requesterName,
      requesterPhoto: requesterPhoto ?? this.requesterPhoto,
      ownerId: ownerId ?? this.ownerId,
      ownerName: ownerName ?? this.ownerName,
      ownerPhoto: ownerPhoto ?? this.ownerPhoto,
      requestedBookId: requestedBookId ?? this.requestedBookId,
      requestedBookTitle: requestedBookTitle ?? this.requestedBookTitle,
      requestedBookCover: requestedBookCover ?? this.requestedBookCover,
      offeredBookId: offeredBookId ?? this.offeredBookId,
      offeredBookTitle: offeredBookTitle ?? this.offeredBookTitle,
      offeredBookCover: offeredBookCover ?? this.offeredBookCover,
      message: message ?? this.message,
      distanceKm: distanceKm ?? this.distanceKm,
      declineReason: declineReason ?? this.declineReason,
      createdAt: createdAt ?? this.createdAt,
      respondedAt: respondedAt ?? this.respondedAt,
      completedAt: completedAt ?? this.completedAt,
      conversationId: conversationId ?? this.conversationId,
      completedByRequester: completedByRequester ?? this.completedByRequester,
      completedByOwner: completedByOwner ?? this.completedByOwner,
    );
  }
}
