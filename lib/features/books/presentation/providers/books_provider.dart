import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/features/books/data/repositories/books_repository.dart';

final booksRepositoryProvider = Provider<BooksRepository>((ref) {
  return BooksRepository();
});
