import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/moderation/domain/models/report_context_type.dart';

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ReportRepository(FirebaseFirestore.instance);
});

class ReportRepository {
  ReportRepository(this._firestore);

  final FirebaseFirestore _firestore;
  static const String _collection = 'reports';

  Future<void> submitReport({
    required String reporterId,
    required String reportedUserId,
    required String reasonCode,
    String? details,
    required ReportContextType contextType,
    String? contextId,
  }) async {
    if (reporterId == reportedUserId) {
      throw Exception('Cannot report yourself');
    }
    try {
      final doc = _firestore.collection(_collection).doc();
      await doc.set({
        'id': doc.id,
        'reporterId': reporterId,
        'reportedUserId': reportedUserId,
        'reasonCode': reasonCode,
        'details': details?.trim().isEmpty == true ? null : details?.trim(),
        'contextType': contextType.value,
        if (contextId != null && contextId.isNotEmpty) 'contextId': contextId,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('ReportRepository.submitReport: $e');
      rethrow;
    }
  }
}
