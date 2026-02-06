import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:ketabna/features/auth/data/utils/auth_error_messages.dart';
import 'package:ketabna/features/auth/domain/models/user_model.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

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
        // Send verification email so we know the address is real
        try {
          await userCredential.user!.sendEmailVerification();
        } catch (e, st) {
          debugPrint('Send verification email failed: $e');
          debugPrintStack(stackTrace: st);
        }
      }

      return userCredential;
    } catch (e) {
      throw Exception(authErrorMessage(e));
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
      throw Exception(authErrorMessage(e));
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception(authErrorMessage(e));
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw Exception(authErrorMessage(e));
    }
  }

  /// Sends a verification email to the current user.
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      await user.sendEmailVerification();
    } catch (e) {
      throw Exception(authErrorMessage(e));
    }
  }

  /// Reloads the current user from the server (e.g. after verifying email).
  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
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
    String? email,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).set(
        {
          'city': city,
          'neighborhood': neighborhood,
          'favoriteGenres': favoriteGenres,
          'languages': languages,
          if (email != null) 'email': email,
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      throw Exception('Failed to save onboarding: $e');
    }
  }

  /// Uploads profile photo to Storage and returns download URL.
  Future<String> uploadProfilePhoto(
      {required String uid, required File file}) async {
    try {
      final ref = _storage.ref().child('users').child(uid).child('profile.jpg');
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload photo: $e');
    }
  }

  /// Updates profile fields in Firestore.
  /// Supports: photoUrl, bio, email, city, neighborhood, favoriteGenres, languages
  Future<void> updateUserProfile({
    required String uid,
    String? photoUrl,
    String? bio,
    String? email,
    String? city,
    String? neighborhood,
    List<String>? favoriteGenres,
    List<String>? languages,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (photoUrl != null) data['photoUrl'] = photoUrl;
      if (bio != null) data['bio'] = bio;
      if (email != null) data['email'] = email;
      if (city != null) data['city'] = city;
      if (neighborhood != null) data['neighborhood'] = neighborhood;
      if (favoriteGenres != null) data['favoriteGenres'] = favoriteGenres;
      if (languages != null) data['languages'] = languages;
      if (data.isEmpty) return;
      await _firestore.collection('users').doc(uid).set(
            data,
            SetOptions(merge: true),
          );
    } catch (e) {
      throw Exception('Failed to save profile: $e');
    }
  }

  /// Sign in with Google
  Future<UserCredential> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw Exception('Google sign-in cancelled');
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      // Create or update user document in Firestore
      if (userCredential.user != null) {
        final user = userCredential.user!;
        final userModel = UserModel(
          uid: user.uid,
          email: user.email ?? '',
          displayName: user.displayName,
          photoUrl: user.photoURL,
          createdAt: user.metadata.creationTime ?? DateTime.now(),
        );

        try {
          await _firestore
              .collection('users')
              .doc(user.uid)
              .set(userModel.toMap(), SetOptions(merge: true))
              .timeout(const Duration(seconds: 10));
        } catch (e, st) {
          debugPrint('Firestore user doc update failed: $e');
          debugPrintStack(stackTrace: st);
        }
      }

      return userCredential;
    } catch (e) {
      throw Exception(authErrorMessage(e));
    }
  }

  /// Sign out from Google
  Future<void> signOutGoogle() async {
    try {
      await _googleSignIn.signOut();
    } catch (e) {
      debugPrint('Google sign-out failed: $e');
    }
  }

  /// Start phone verification process following Firebase best practices
  /// 
  /// Supports both real phone numbers and Firebase test phone numbers.
  /// 
  /// TEST PHONE NUMBERS (Development Only):
  /// Use any of these to test without sending real SMS:
  /// - +1 650-253-0000
  /// - +1 650-253-0001
  /// - +1 650-253-0002
  /// - etc. (all +1 650-253-000X numbers)
  /// 
  /// Or add custom test phone numbers in Firebase Console:
  /// Project Settings → Phone Numbers for Testing
  /// 
  /// VERIFICATION STATES:
  /// 1. verificationCompleted: Auto-sign-in (instant verification on some devices)
  /// 2. codeSent: User manually enters OTP code
  /// 3. verificationFailed: Error (rate limit, device block, invalid number)
  /// 4. codeAutoRetrievalTimeout: OTP code not automatically retrieved
  /// 
  /// BEST PRACTICES:
  /// - Timeout: 60 seconds (Firebase default, prevents hanging)
  /// - Resend Token: Use to resend code efficiently without rate limiting
  /// - Error Handling: Always handle verificationFailed callback
  /// - UI: Don't block UI; use async callbacks
  /// 
  /// COMMON ISSUES & FIXES:
  /// - "Missing app identifier" error → Add SHA-1 fingerprint to Firebase Console
  /// - "Too many requests" → User hit rate limit; wait ~15-30 minutes
  /// - "Device block" → Temporary block after failed attempts; try different device/emulator
  /// - Auto-verification fails → Expected; code entry is normal flow on most devices
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(PhoneAuthCredential) onCodeSent,
    required Function(FirebaseAuthException) onError,
    required Function(PhoneAuthCredential) onCodeAutoRetrievalTimeout,
  }) async {
    try {
      // Validate phone number format
      if (!phoneNumber.startsWith('+')) {
        throw FirebaseAuthException(
          code: 'invalid-phone-number',
          message: 'Phone number must start with country code (e.g., +20XXXXXXXXXX)',
        );
      }

      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        
        /// Called when SMS is automatically verified (instant verification)
        /// Happens on some devices with Gplay Services; not common
        /// Do NOT rely on this; users usually need to enter code manually
        verificationCompleted: (PhoneAuthCredential credential) async {
          debugPrint('Phone auto-verified (instant) - attempting auto sign-in');
          try {
            await _auth.signInWithCredential(credential);
          } catch (e) {
            debugPrint('Auto sign-in failed: $e');
            // Ignore; user will sign in manually with code
          }
        },
        
        /// Called when verification fails
        /// Common causes:
        /// - Invalid phone number format
        /// - Rate limit exceeded (wait 15-30 minutes)
        /// - Device temporarily blocked after multiple failed attempts
        /// - Network connectivity issues
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('Phone verification failed: ${e.code} - ${e.message}');
          onError(e);
        },
        
        /// Called when SMS code is sent successfully
        /// Save verificationId to confirm code later
        codeSent: (String verificationId, int? resendToken) {
          debugPrint('SMS code sent. Verification ID: ${verificationId.substring(0, 10)}...');
          debugPrint('Resend token available: ${resendToken != null}');
          
          final credential = PhoneAuthProvider.credential(
            verificationId: verificationId,
            smsCode: '', // Will be filled by user
          );
          onCodeSent(credential);
        },
        
        /// Called when auto-retrieval times out (60 seconds)
        /// This is NORMAL - user must manually enter code
        codeAutoRetrievalTimeout: (String verificationId) {
          debugPrint('Auto-retrieval timeout. User must enter code manually.');
          final credential = PhoneAuthProvider.credential(
            verificationId: verificationId,
            smsCode: '',
          );
          onCodeAutoRetrievalTimeout(credential);
        },
        
        /// Resend token for efficient code resend (if available)
        // resendToken: resendToken,
      );
    } catch (e) {
      throw Exception(authErrorMessage(e));
    }
  }

  /// Sign in with phone number and OTP code
  /// 
  /// PARAMETERS:
  /// - verificationId: From codeSent callback (do NOT use as credential)
  /// - smsCode: 6-digit code from SMS message
  /// 
  /// BEST PRACTICES:
  /// - Validate OTP code is 6 digits before calling
  /// - Show user feedback that sign-in is in progress
  /// - Handle rate limits gracefully
  /// - Create Firestore user doc only after successful sign-in
  /// 
  /// COMMON ERRORS:
  /// - "invalid-verification-code" → User entered wrong code
  /// - "code-expired" → Code was valid for ~15 minutes; ask user to request new code
  /// - "too-many-requests" → Rate limit; wait before trying again
  Future<UserCredential> signInWithPhoneNumber({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      // Validate inputs
      if (verificationId.isEmpty) {
        throw FirebaseAuthException(
          code: 'invalid-verification-id',
          message: 'Verification ID not found. Please request code again.',
        );
      }
      
      if (smsCode.isEmpty || smsCode.length != 6) {
        throw FirebaseAuthException(
          code: 'invalid-code',
          message: 'Invalid code format. Must be 6 digits.',
        );
      }

      // Create credential with user's entered code
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      debugPrint('Signing in with phone credential...');
      final userCredential = await _auth.signInWithCredential(credential);

      // Success: Create/update user document in Firestore
      // Do this AFTER successful sign-in to ensure user exists in Firebase Auth
      if (userCredential.user != null) {
        final user = userCredential.user!;
        debugPrint('Phone auth successful. Checking Firestore user doc for: ${user.uid}');
        
        try {
          // Check if user document already exists
          final userDoc = await _firestore
              .collection('users')
              .doc(user.uid)
              .get()
              .timeout(const Duration(seconds: 10));
          
          if (userDoc.exists) {
            // RETURNING USER: Only update basic fields (phone, display name, photo)
            // PRESERVE onboarding data (favoriteGenres, languages, city, neighborhood, email)
            debugPrint('Returning user detected. Preserving onboarding data...');
            await _firestore
                .collection('users')
                .doc(user.uid)
                .update({
                  'phoneNumber': user.phoneNumber,
                  'displayName': user.displayName,
                  'photoUrl': user.photoURL,
                  // NOTE: NOT updating favoriteGenres, languages, city, neighborhood, email
                  // These are preserved from previous sessions
                })
                .timeout(const Duration(seconds: 10));
            debugPrint('Returning user updated successfully');
          } else {
            // NEW USER: Create full document with empty onboarding fields
            debugPrint('New user detected. Creating Firestore user doc...');
            final userModel = UserModel(
              uid: user.uid,
              email: user.email ?? '',
              phoneNumber: user.phoneNumber,
              displayName: user.displayName,
              photoUrl: user.photoURL,
              createdAt: user.metadata.creationTime ?? DateTime.now(),
            );

            await _firestore
                .collection('users')
                .doc(user.uid)
                .set(userModel.toMap(), SetOptions(merge: false))
                .timeout(const Duration(seconds: 10));
            debugPrint('New user created successfully');
          }
        } catch (e, st) {
          // Non-fatal error: User is signed in, Firestore update failed
          // Next app load will try again; user is not blocked
          debugPrint('Firestore user doc operation failed (non-fatal): $e');
          debugPrintStack(stackTrace: st);
        }
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint('Phone sign-in failed: ${e.code} - ${e.message}');
      throw Exception(authErrorMessage(e));
    } catch (e) {
      debugPrint('Unexpected error during phone sign-in: $e');
      throw Exception('Sign-in failed. Please try again.');
    }
  }

  /// Updates user email in Firestore for password recovery
  Future<void> updateUserEmail({
    required String uid,
    required String email,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).set(
        {'email': email},
        SetOptions(merge: true),
      );
    } catch (e) {
      throw Exception('Failed to update email: $e');
    }
  }
}
