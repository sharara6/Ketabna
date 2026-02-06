import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:ketabna/features/books/domain/models/book_model.dart';

class BooksRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  static const String _collection = 'books';

  /// Number of books owned by [ownerId] (for free-user limit check).
  Future<int> countBooksByOwner(String ownerId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('ownerId', isEqualTo: ownerId)
          .get();
      return snapshot.docs.length;
    } catch (e) {
      debugPrint('BooksRepository.countBooksByOwner: $e');
      rethrow;
    }
  }

  /// Uploads book cover to Storage from compressed bytes (JPEG). Prefer this over [uploadBookCover] to avoid large files.
  /// Path: books/{ownerId}/{bookId}.jpg
  Future<String> uploadBookCoverBytes({
    required String ownerId,
    required String bookId,
    required Uint8List bytes,
  }) async {
    try {
      final ref = _storage
          .ref()
          .child('books')
          .child(ownerId)
          .child('$bookId.jpg');
      await ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint('BooksRepository.uploadBookCoverBytes: $e');
      throw Exception('Failed to upload book photo: $e');
    }
  }

  /// Uploads book cover from file. Prefer compressing first and using [uploadBookCoverBytes].
  /// Path: books/{ownerId}/{bookId}.jpg
  Future<String> uploadBookCover({
    required String ownerId,
    required String bookId,
    required File file,
  }) async {
    try {
      final ref = _storage
          .ref()
          .child('books')
          .child(ownerId)
          .child('$bookId.jpg');
      await ref.putFile(
        file,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint('BooksRepository.uploadBookCover: $e');
      throw Exception('Failed to upload book photo: $e');
    }
  }

  /// Saves a new book to Firestore. [book.id] must be set (e.g. new doc id).
  Future<void> addBook(BookModel book) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(book.id)
          .set(book.toMap());
    } catch (e) {
      debugPrint('BooksRepository.addBook: $e');
      throw Exception('Failed to save book: $e');
    }
  }

  /// Increments user's booksCount in users/{uid}. Call after adding a book.
  Future<void> incrementUserBooksCount(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'booksCount': FieldValue.increment(1),
      });
    } catch (e) {
      debugPrint('BooksRepository.incrementUserBooksCount: $e');
      // Non-fatal; book is already saved
    }
  }
}
