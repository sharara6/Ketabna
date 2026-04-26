import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/auth/domain/models/user_model.dart';

enum TrialTrigger {
  bookLimit('book_limit'),
  clubLimit('club_limit'),
  messageLimit('message_limit'),
  createClub('create_club'),
  upgradeModal('upgrade_modal');

  const TrialTrigger(this.value);
  final String value;
}

final premiumTrialServiceProvider = Provider<PremiumTrialService>((ref) {
  return PremiumTrialService(
    firestore: FirebaseFirestore.instance,
    analytics: FirebaseAnalytics.instance,
  );
});

class PremiumTrialService {
  PremiumTrialService({
    required FirebaseFirestore firestore,
    required FirebaseAnalytics analytics,
  })  : _firestore = firestore,
        _analytics = analytics;

  final FirebaseFirestore _firestore;
  final FirebaseAnalytics _analytics;

  Future<void> activateTrial({
    required String uid,
    required TrialTrigger trigger,
    required DateTime signupDate,
  }) async {
    final now = DateTime.now();
    final expiresAt = now.add(const Duration(days: 30));
    await _firestore.collection('users').doc(uid).set({
      'isPremium': true,
      'premiumExpiresAt': Timestamp.fromDate(expiresAt),
      'isTrial': true,
      'trialActivatedAt': Timestamp.fromDate(now),
      'trialEnded': false,
      'trialEndedAt': null,
    }, SetOptions(merge: true));

    await _analytics.logEvent(
      name: 'trial_activated',
      parameters: {
        'trigger': trigger.value,
        'days_since_signup': DateTime.now().difference(signupDate).inDays,
      },
    );
  }

  Future<void> joinWaitlist({
    required String uid,
    String? email,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'premiumWaitlist': {
        'joined': true,
        'joinedAt': FieldValue.serverTimestamp(),
        'email': email,
      },
    }, SetOptions(merge: true));
  }

  Future<void> handleTrialExpiryIfNeeded(UserModel user) async {
    if (!user.isTrial || user.premiumExpiresAt == null) return;
    if (user.premiumExpiresAt!.isAfter(DateTime.now())) return;

    final usage = await getTrialUsage(user.uid);
    await _firestore.collection('users').doc(user.uid).set({
      'isPremium': false,
      'premiumExpiresAt': null,
      'isTrial': false,
      'trialEnded': true,
      'trialEndedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await _analytics.logEvent(
      name: 'trial_expired',
      parameters: {
        'books_used': usage.booksListed,
        'clubs_joined': usage.clubsJoined,
        'messages_sent': usage.messagesSent,
        'converted_to_waitlist': user.premiumWaitlist.joined,
      },
    );
  }

  Future<void> logTrialFeatureUsed({
    required String feature,
    required DateTime activatedAt,
  }) async {
    await _analytics.logEvent(
      name: 'trial_feature_used',
      parameters: {
        'feature': feature,
        'days_into_trial': DateTime.now().difference(activatedAt).inDays,
      },
    );
  }

  int trialDaysRemaining(DateTime? premiumExpiresAt) {
    if (premiumExpiresAt == null) return 0;
    final days = premiumExpiresAt.difference(DateTime.now()).inDays + 1;
    return days < 0 ? 0 : days;
  }

  Future<TrialUsageStats> getTrialUsage(String uid) async {
    final booksCount = (await _firestore
                .collection('books')
                .where('ownerId', isEqualTo: uid)
                .count()
                .get())
            .count ??
        0;
    final clubsCount = (await _firestore
                .collection('bookClubs')
                .where('memberIds', arrayContains: uid)
                .count()
                .get())
            .count ??
        0;
    final messagesCount = (await _firestore
                .collection('messages')
                .where('senderId', isEqualTo: uid)
                .count()
                .get())
            .count ??
        0;
    return TrialUsageStats(
      booksListed: booksCount,
      clubsJoined: clubsCount,
      messagesSent: messagesCount,
    );
  }
}

class TrialUsageStats {
  const TrialUsageStats({
    required this.booksListed,
    required this.clubsJoined,
    required this.messagesSent,
  });

  final int booksListed;
  final int clubsJoined;
  final int messagesSent;
}
