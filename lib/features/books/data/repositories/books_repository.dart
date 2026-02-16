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

  /// Stream of available books for swap feed. Optional filters: city, genre, language, condition.
  ///
  /// Index design (see firestore.indexes.json):
  /// - Field order in the query matches index: equality filters first (most selective
  ///   first would be ideal; we use a fixed order for predictable composite indexes),
  ///   then orderBy(createdAt). Each filter combination requires its own composite index.
  /// - Single-filter indexes are defined; combined filters (e.g. city+genre) will
  ///   trigger a missing-index error with a console link — add those to
  ///   firestore.indexes.json if they become common.
  /// - Doc IDs are auto-generated (scatter), avoiding write hotspots.
  Stream<List<BookModel>> streamAvailableBooks({
    String? city,
    String? genre,
    String? language,
    String? condition,
  }) {
    Query<Map<String, dynamic>> query = _firestore
        .collection(_collection)
        .where('isAvailable', isEqualTo: true);

    if (city != null && city.isNotEmpty) {
      query = query.where('location.city', isEqualTo: city);
    }
    if (genre != null && genre.isNotEmpty) {
      query = query.where('genre', isEqualTo: genre);
    }
    if (language != null && language.isNotEmpty) {
      query = query.where('language', isEqualTo: language);
    }
    if (condition != null && condition.isNotEmpty) {
      query = query.where('condition', isEqualTo: condition);
    }

    return query
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => BookModel.fromMap({
                  ...doc.data(),
                  'id': doc.id,
                }))
            .toList());
  }

  /// Fetches a single book by id. Returns null if not found.
  Future<BookModel?> getBook(String bookId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(bookId).get();
      if (doc.exists && doc.data() != null) {
        return BookModel.fromMap({...doc.data()!, 'id': doc.id});
      }
      return null;
    } catch (e) {
      debugPrint('BooksRepository.getBook: $e');
      rethrow;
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

  /// Updates an existing book in Firestore. Only updates the provided fields.
  Future<void> updateBook({
    required String bookId,
    String? title,
    String? author,
    String? genre,
    String? language,
    String? condition,
    String? description,
    String? coverImageURL,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (title != null) data['title'] = title;
      if (author != null) data['author'] = author;
      if (genre != null) data['genre'] = genre;
      if (language != null) data['language'] = language;
      if (condition != null) data['condition'] = condition;
      if (description != null) data['description'] = description;
      if (coverImageURL != null) data['coverImageURL'] = coverImageURL;
      
      if (data.isEmpty) return;
      
      await _firestore.collection(_collection).doc(bookId).update(data);
    } catch (e) {
      debugPrint('BooksRepository.updateBook: $e');
      throw Exception('Failed to update book: $e');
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

  /// Stream of books owned by [ownerId] for "My Books" screen.
  Stream<List<BookModel>> streamMyBooks(String ownerId) {
    return _firestore
        .collection(_collection)
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => BookModel.fromMap({
                  ...doc.data(),
                  'id': doc.id,
                }))
            .toList());
  }

  /// One-shot: list books owned by [ownerId] that are available for swap.
  Future<List<BookModel>> getMyBooksForSwap(String ownerId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('ownerId', isEqualTo: ownerId)
          .where('isAvailable', isEqualTo: true)
          .get();
      final list = snapshot.docs
          .map((doc) => BookModel.fromMap({
                ...doc.data(),
                'id': doc.id,
              }))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    } catch (e) {
      debugPrint('BooksRepository.getMyBooksForSwap: $e');
      return [];
    }
  }

  /// Updates book availability status (true = available for swap, false = swapped/unavailable).
  Future<void> updateBookAvailability(String bookId, bool isAvailable) async {
    try {
      await _firestore.collection(_collection).doc(bookId).update({
        'isAvailable': isAvailable,
        if (!isAvailable) 'swappedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('BooksRepository.updateBookAvailability: $e');
      throw Exception('Failed to update book availability: $e');
    }
  }

  /// Deletes a book and decrements user's booksCount.
  Future<void> deleteBook(String bookId, String ownerId) async {
    try {
      await _firestore.collection(_collection).doc(bookId).delete();
      // Decrement user's count (non-fatal if it fails)
      try {
        await _firestore.collection('users').doc(ownerId).update({
          'booksCount': FieldValue.increment(-1),
        });
      } catch (e) {
        debugPrint('BooksRepository.deleteBook: failed to decrement count: $e');
      }
    } catch (e) {
      debugPrint('BooksRepository.deleteBook: $e');
      throw Exception('Failed to delete book: $e');
    }
  }
}
