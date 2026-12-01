import 'package:shelf/features/catalogue/book.dart';
import 'package:shelf/features/shelf/shelf_entry.dart';

Book book({
  required String key,
  required String title,
  String author = 'Author',
  int? coverId,
}) {
  return Book(
    key: key,
    title: title,
    authors: [BookAuthor(name: author, key: 'OL1A')],
    coverId: coverId,
    firstPublishYear: 2020,
    editionCount: 1,
    ebookAccess: 'unknown',
    languages: const ['eng'],
  );
}

ShelfEntry shelfEntry({
  required String bookKey,
  required String title,
  String status = 'reading',
  double? rating,
  int pagesRead = 0,
  bool finished = false,
}) {
  return ShelfEntry(
    id: bookKey,
    bookKey: bookKey,
    title: title,
    authors: 'Snapshot Author',
    status: status,
    rating: rating,
    pagesRead: pagesRead,
    notes: '',
    targetDate: DateTime(2026, 12, 1),
    finished: finished,
  );
}
