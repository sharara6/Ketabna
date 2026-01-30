import 'package:flutter_test/flutter_test.dart';
import 'package:ketabna/features/auth/domain/models/user_model.dart';

void main() {
  final tCreatedAt = DateTime(2025, 1, 15, 12, 0, 0);

  group('UserModel', () {
    group('fromMap', () {
      test('parses minimal map with uid and email', () {
        final map = {
          'uid': 'uid1',
          'email': 'a@b.com',
          'createdAt': tCreatedAt.toIso8601String(),
        };
        final model = UserModel.fromMap(map);
        expect(model.uid, 'uid1');
        expect(model.email, 'a@b.com');
        expect(model.displayName, isNull);
        expect(model.photoUrl, isNull);
        expect(model.city, isNull);
        expect(model.neighborhood, isNull);
        expect(model.favoriteGenres, isEmpty);
        expect(model.languages, isEmpty);
        expect(model.bio, isNull);
        expect(model.booksCount, 0);
        expect(model.clubsCount, 0);
        expect(model.swapsCount, 0);
        expect(model.createdAt, tCreatedAt);
      });

      test('parses full map', () {
        final map = {
          'uid': 'u2',
          'email': 'u@example.com',
          'displayName': 'User',
          'photoUrl': 'https://example.com/photo.jpg',
          'city': 'Cairo',
          'neighborhood': 'Maadi',
          'favoriteGenres': ['Fiction', 'Sci-Fi'],
          'languages': ['English', 'Arabic'],
          'bio': 'Book lover',
          'booksCount': 5,
          'clubsCount': 1,
          'swapsCount': 2,
          'createdAt': tCreatedAt.toIso8601String(),
        };
        final model = UserModel.fromMap(map);
        expect(model.uid, 'u2');
        expect(model.email, 'u@example.com');
        expect(model.displayName, 'User');
        expect(model.photoUrl, 'https://example.com/photo.jpg');
        expect(model.city, 'Cairo');
        expect(model.neighborhood, 'Maadi');
        expect(model.favoriteGenres, ['Fiction', 'Sci-Fi']);
        expect(model.languages, ['English', 'Arabic']);
        expect(model.bio, 'Book lover');
        expect(model.booksCount, 5);
        expect(model.clubsCount, 1);
        expect(model.swapsCount, 2);
      });

      test('handles missing optional fields with defaults', () {
        final map = <String, dynamic>{
          'uid': 'u',
          'email': 'e@e.com',
          'createdAt': tCreatedAt.toIso8601String(),
        };
        final model = UserModel.fromMap(map);
        expect(model.favoriteGenres, isEmpty);
        expect(model.languages, isEmpty);
        expect(model.booksCount, 0);
      });
    });

    group('toMap', () {
      test('round-trip fromMap(toMap()) preserves data', () {
        final model = UserModel(
          uid: 'u1',
          email: 'e@e.com',
          displayName: 'Name',
          city: 'Cairo',
          favoriteGenres: const ['Fiction'],
          languages: const ['Arabic'],
          bio: 'Bio',
          createdAt: tCreatedAt,
        );
        final map = model.toMap();
        final restored = UserModel.fromMap(map);
        expect(restored.uid, model.uid);
        expect(restored.email, model.email);
        expect(restored.displayName, model.displayName);
        expect(restored.city, model.city);
        expect(restored.favoriteGenres, model.favoriteGenres);
        expect(restored.languages, model.languages);
        expect(restored.bio, model.bio);
        expect(restored.createdAt, model.createdAt);
      });
    });

    group('copyWith', () {
      test('copies with overrides only specified fields', () {
        final model = UserModel(
          uid: 'u1',
          email: 'e@e.com',
          city: 'Cairo',
          createdAt: tCreatedAt,
        );
        final copy = model.copyWith(bio: 'New bio');
        expect(copy.uid, 'u1');
        expect(copy.email, 'e@e.com');
        expect(copy.city, 'Cairo');
        expect(copy.bio, 'New bio');
      });

      test('unchanged when copyWith with no args', () {
        final model = UserModel(
          uid: 'u1',
          email: 'e@e.com',
          createdAt: tCreatedAt,
        );
        final copy = model.copyWith();
        expect(copy.uid, model.uid);
        expect(copy.email, model.email);
      });
    });
  });
}
