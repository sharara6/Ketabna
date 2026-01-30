import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ketabna/features/auth/data/utils/auth_error_messages.dart';

void main() {
  group('authErrorMessage', () {
    test('weak-password', () {
      expect(
        authErrorMessage(FirebaseAuthException(code: 'weak-password')),
        'The password provided is too weak.',
      );
    });
    test('email-already-in-use', () {
      expect(
        authErrorMessage(FirebaseAuthException(code: 'email-already-in-use')),
        'An account already exists for that email.',
      );
    });
    test('user-not-found', () {
      expect(
        authErrorMessage(FirebaseAuthException(code: 'user-not-found')),
        'No user found for that email.',
      );
    });
    test('wrong-password', () {
      expect(
        authErrorMessage(FirebaseAuthException(code: 'wrong-password')),
        'Wrong password provided.',
      );
    });
    test('invalid-email', () {
      expect(
        authErrorMessage(FirebaseAuthException(code: 'invalid-email')),
        'The email address is invalid.',
      );
    });
    test('user-disabled', () {
      expect(
        authErrorMessage(FirebaseAuthException(code: 'user-disabled')),
        'This user account has been disabled.',
      );
    });
    test('too-many-requests', () {
      expect(
        authErrorMessage(FirebaseAuthException(code: 'too-many-requests')),
        'Too many requests. Please try again later.',
      );
    });
    test('operation-not-allowed', () {
      expect(
        authErrorMessage(FirebaseAuthException(code: 'operation-not-allowed')),
        'This operation is not allowed.',
      );
    });
    test('unknown code uses message when present', () {
      expect(
        authErrorMessage(FirebaseAuthException(
          code: 'other',
          message: 'Custom message',
        )),
        'Custom message',
      );
    });
    test('unknown code without message returns default', () {
      expect(
        authErrorMessage(FirebaseAuthException(code: 'other', message: null)),
        'An error occurred during authentication.',
      );
    });
    test('non-FirebaseAuthException returns error toString', () {
      expect(authErrorMessage(ArgumentError('bad')), contains('bad'));
    });
  });
}
