import 'dart:io';

import '../catalogue/book.dart';
import '../catalogue/book_cache.dart';
import '../shelf/shelf_repository.dart';
import 'reading_insights.dart';

abstract interface class InsightsRepository {
  Future<ReadingInsights> load();
}

class ShelfInsightsRepository implements InsightsRepository {
  ShelfInsightsRepository(this._shelf, this._cache);

  final ShelfRepository _shelf;
  final BookCache _cache;

  @override
  Future<ReadingInsights> load() async {
    final entries = await _shelf.getAll();
    List<Book>? cached;

    try {
      cached = await _cache.load();
    } on FormatException {
      cached = null;
    } on TypeError {
      cached = null;
    } on FileSystemException {
      cached = null;
    }

    return ReadingInsights.join(entries: entries, cached: cached);
  }
}
