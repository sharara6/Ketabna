import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/auth/data/repositories/auth_repository.dart';
import 'package:ketabna/features/auth/domain/models/user_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authStateProvider = StreamProvider<User?>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.authStateChanges;
});

final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.value;
});

/// Real-time stream of current user's Firestore document (AsyncValue for loading/error/data).
final currentUserDataProvider = StreamProvider<UserModel?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.streamUserData(user.uid);
});

/// Fetches any user's profile by ID (e.g. to show photo/name in messages when not stored on conversation).
final userDataByIdProvider =
    FutureProvider.family<UserModel?, String>((ref, uid) async {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.getUserData(uid);
});
