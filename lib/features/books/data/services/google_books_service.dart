import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Result from Google Books API search (title, author, thumbnail URL).
class GoogleBookResult {
  final String title;
  final String author;
  final String? thumbnailUrl;

  GoogleBookResult({
    required this.title,
    required this.author,
    this.thumbnailUrl,
  });
}

/// Fetches book search results from Google Books API (no API key required).
class GoogleBooksService {
  static const String _baseUrl = 'https://www.googleapis.com/books/v1/volumes';

  Future<List<GoogleBookResult>> search(String query) async {
    if (query.trim().isEmpty) return [];
    try {
      final encoded = Uri.encodeQueryComponent(query.trim());
      final uri = Uri.parse('$_baseUrl?q=$encoded&maxResults=10');
      final response = await http.get(uri).timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception('Request timed out'),
          );
      if (response.statusCode != 200) return [];
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final items = json['items'] as List<dynamic>?;
      if (items == null || items.isEmpty) return [];
      final results = <GoogleBookResult>[];
      for (final item in items) {
        final volumeInfo =
            (item as Map<String, dynamic>)['volumeInfo'] as Map<String, dynamic>?;
        if (volumeInfo == null) continue;
        final title = volumeInfo['title'] as String? ?? '';
        final authors = volumeInfo['authors'] as List<dynamic>?;
        final author = (authors != null && authors.isNotEmpty)
            ? (authors.first as String)
            : '';
        final imageLinks =
            volumeInfo['imageLinks'] as Map<String, dynamic>?;
        String? thumbnailUrl;
        if (imageLinks != null) {
          thumbnailUrl = imageLinks['thumbnail'] as String? ??
              imageLinks['smallThumbnail'] as String?;
          if (thumbnailUrl != null && thumbnailUrl.startsWith('http:')) {
            thumbnailUrl = 'https:${thumbnailUrl.substring(5)}';
          }
        }
        if (title.isNotEmpty) {
          results.add(GoogleBookResult(
            title: title,
            author: author,
            thumbnailUrl: thumbnailUrl,
          ));
        }
      }
      return results;
    } catch (e) {
      debugPrint('GoogleBooksService.search: $e');
      return [];
    }
  }
}
