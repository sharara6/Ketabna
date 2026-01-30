import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:ketabna/features/auth/domain/models/user_model.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signUpWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: email,
            password: password,
          )
          .timeout(const Duration(seconds: 20));

      // Create user document in Firestore (best-effort; do NOT block signup UX)
      if (userCredential.user != null) {
        final userModel = UserModel(
          uid: userCredential.user!.uid,
          email: email,
          createdAt: DateTime.now(),
        );
        try {
          await _firestore
              .collection('users')
              .doc(userCredential.user!.uid)
              .set(userModel.toMap())
              .timeout(const Duration(seconds: 10));
        } catch (e, st) {
          // Non-fatal: the user is created in Firebase Auth already.
          debugPrint('Firestore user doc creation failed: $e');
          debugPrintStack(stackTrace: st);
        }
      }

      return userCredential;
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user data: $e');
    }
  }

  /// Real-time stream of user document for [uid].
  Stream<UserModel?> streamUserData(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((snap) {
      if (snap.exists && snap.data() != null) {
        return UserModel.fromMap(snap.data()!);
      }
      return null;
    });
  }

  /// Updates onboarding fields (city, neighborhood, favoriteGenres, languages).
  Future<void> updateUserOnboarding({
    required String uid,
    required String? city,
    required String? neighborhood,
    required List<String> favoriteGenres,
    required List<String> languages,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).set(
            {
              'city': city,
              'neighborhood': neighborhood,
              'favoriteGenres': favoriteGenres,
              'languages': languages,
            },
            SetOptions(merge: true),
          );
    } catch (e) {
      throw Exception('Failed to save onboarding: $e');
    }
  }

  /// Uploads profile photo to Storage and returns download URL.
  Future<String> uploadProfilePhoto({required String uid, required File file}) async {
    try {
      final ref = _storage.ref().child('users').child(uid).child('profile.jpg');
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload photo: $e');
    }
  }

  /// Updates profile fields (photoUrl, bio) in Firestore.
  Future<void> updateUserProfile({
    required String uid,
    String? photoUrl,
    String? bio,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (photoUrl != null) data['photoUrl'] = photoUrl;
      if (bio != null) data['bio'] = bio;
      if (data.isEmpty) return;
      await _firestore.collection('users').doc(uid).set(
            data,
            SetOptions(merge: true),
          );
    } catch (e) {
      throw Exception('Failed to save profile: $e');
    }
  }

  String _handleAuthError(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'weak-password':
          return 'The password provided is too weak.';
        case 'email-already-in-use':
          return 'An account already exists for that email.';
        case 'user-not-found':
          return 'No user found for that email.';
        case 'wrong-password':
          return 'Wrong password provided.';
        case 'invalid-email':
          return 'The email address is invalid.';
        case 'user-disabled':
          return 'This user account has been disabled.';
        case 'too-many-requests':
          return 'Too many requests. Please try again later.';
        case 'operation-not-allowed':
          return 'This operation is not allowed.';
        default:
          return error.message ?? 'An error occurred during authentication.';
      }
    }
    return error.toString();
  }
}
