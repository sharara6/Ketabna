import 'package:flutter_test/flutter_test.dart';
import 'package:ketabna/core/utils/validators.dart';

void main() {
  group('Validators', () {
    group('email', () {
      test('returns error when null or empty', () {
        expect(Validators.email(null), 'Email is required');
        expect(Validators.email(''), 'Email is required');
      });

      test('returns error for invalid email', () {
        expect(Validators.email('invalid'), 'Please enter a valid email');
        expect(Validators.email('a@'), 'Please enter a valid email');
        expect(Validators.email('@b.com'), 'Please enter a valid email');
      });

      test('returns null for valid email', () {
        expect(Validators.email('user@example.com'), isNull);
        expect(Validators.email('test@gmail.com'), isNull);
      });
    });

    group('password', () {
      test('returns error when null or empty', () {
        expect(Validators.password(null), 'Password is required');
        expect(Validators.password(''), 'Password is required');
      });

      test('returns error when shorter than 6', () {
        expect(Validators.password('12345'), 'Password must be at least 6 characters');
      });

      test('returns null for valid password', () {
        expect(Validators.password('123456'), isNull);
        expect(Validators.password('password'), isNull);
      });
    });

    group('confirmPassword', () {
      test('returns error when empty', () {
        expect(Validators.confirmPassword('', 'pass'), 'Please confirm your password');
      });

      test('returns error when mismatch', () {
        expect(
          Validators.confirmPassword('other', 'pass'),
          'Passwords do not match',
        );
      });

      test('returns null when match', () {
        expect(Validators.confirmPassword('mypass', 'mypass'), isNull);
      });
    });

    group('required', () {
      test('returns error when null or empty', () {
        expect(Validators.required(null, 'Name'), 'Name is required');
        expect(Validators.required('', 'Name'), 'Name is required');
      });

      test('returns null when not empty', () {
        expect(Validators.required('John', 'Name'), isNull);
      });
    });
  });
}
