import 'package:cloud_firestore/cloud_firestore.dart';

/// Status of a swap request.
enum SwapRequestStatus {
  pending,
  accepted,
  declined,
  completed,
  cancelled,
}

/// Swap request document: swapRequests/{requestId}.
/// Matches Firestore schema from Stage 4.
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
  final String requestedBookCover;
  final String offeredBookId;
  final String offeredBookTitle;
  final String offeredBookCover;
  final String message;
  final double distance;
  final String? declineReason;
  final DateTime createdAt;
  final DateTime? respondedAt;
  final DateTime? completedAt;
  final String? conversationId;
  final bool completedByRequester;
  final bool completedByOwner;

  const SwapRequestModel({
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
    required this.requestedBookCover,
    required this.offeredBookId,
    required this.offeredBookTitle,
    required this.offeredBookCover,
    this.message = '',
    this.distance = 0,
    this.declineReason,
    required this.createdAt,
    this.respondedAt,
    this.completedAt,
    this.conversationId,
    this.completedByRequester = false,
    this.completedByOwner = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'status': status.name,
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
      'distance': distance,
      'declineReason': declineReason,
      'createdAt': Timestamp.fromDate(createdAt),
      'respondedAt': respondedAt != null ? Timestamp.fromDate(respondedAt!) : null,
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'conversationId': conversationId,
      'completedByRequester': completedByRequester,
      'completedByOwner': completedByOwner,
    };
  }

  static SwapRequestStatus _statusFromString(String? value) {
    switch (value) {
      case 'pending':
        return SwapRequestStatus.pending;
      case 'accepted':
        return SwapRequestStatus.accepted;
      case 'declined':
        return SwapRequestStatus.declined;
      case 'completed':
        return SwapRequestStatus.completed;
      case 'cancelled':
        return SwapRequestStatus.cancelled;
      default:
        return SwapRequestStatus.pending;
    }
  }

  static DateTime _dateFrom(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value != null) {
      final parsed = DateTime.tryParse(value.toString());
      if (parsed != null) return parsed;
    }
    return DateTime.now();
  }

  factory SwapRequestModel.fromMap(Map<String, dynamic> map) {
    final createdAt = map['createdAt'];
    final respondedAt = map['respondedAt'];
    final completedAt = map['completedAt'];
    return SwapRequestModel(
      id: map['id'] ?? '',
      status: _statusFromString(map['status']?.toString()),
      requesterId: map['requesterId'] ?? '',
      requesterName: map['requesterName'] ?? '',
      requesterPhoto: map['requesterPhoto'],
      ownerId: map['ownerId'] ?? '',
      ownerName: map['ownerName'] ?? '',
      ownerPhoto: map['ownerPhoto'],
      requestedBookId: map['requestedBookId'] ?? '',
      requestedBookTitle: map['requestedBookTitle'] ?? '',
      requestedBookCover: map['requestedBookCover'] ?? '',
      offeredBookId: map['offeredBookId'] ?? '',
      offeredBookTitle: map['offeredBookTitle'] ?? '',
      offeredBookCover: map['offeredBookCover'] ?? '',
      message: map['message'] ?? '',
      distance: (map['distance'] is num) ? (map['distance'] as num).toDouble() : 0,
      declineReason: map['declineReason'],
      createdAt: _dateFrom(createdAt),
      respondedAt: respondedAt != null ? _dateFrom(respondedAt) : null,
      completedAt: completedAt != null ? _dateFrom(completedAt) : null,
      conversationId: map['conversationId'],
      completedByRequester: map['completedByRequester'] == true,
      completedByOwner: map['completedByOwner'] == true,
    );
  }
}
