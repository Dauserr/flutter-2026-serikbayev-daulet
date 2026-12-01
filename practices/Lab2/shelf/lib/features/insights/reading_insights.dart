import '../catalogue/book.dart';
import '../shelf/shelf_entry.dart';

class BookInsight {
  const BookInsight({
    required this.bookKey,
    required this.title,
    required this.authors,
    required this.coverUrl,
    required this.status,
    required this.pagesRead,
    required this.rating,
  });

  final String bookKey;
  final String title;
  final String authors;
  final String? coverUrl;
  final String status;
  final int pagesRead;
  final double? rating;

  bool get finished => status == 'read';

  String get statusLabel {
    return switch (status) {
      'reading' => 'Reading',
      'read' => 'Read',
      _ => 'Want to read',
    };
  }
}

class ReadingInsights {
  const ReadingInsights({
    required this.books,
    required this.totalPages,
    required this.finished,
    required this.reading,
    required this.want,
  });

  final List<BookInsight> books;
  final int totalPages;
  final int finished;
  final int reading;
  final int want;

  int get totalBooks => books.length;

  bool get isEmpty => books.isEmpty;

  double get finishedShare => totalBooks == 0 ? 0 : finished / totalBooks;

  double? get averageRating {
    var total = 0.0;
    var rated = 0;

    for (final book in books) {
      final value = book.rating;

      if (value == null) continue;

      total += value;
      rated += 1;
    }

    return rated == 0 ? null : total / rated;
  }

  factory ReadingInsights.join({
    required List<ShelfEntry> entries,
    required List<Book>? cached,
  }) {
    final byKey = <String, Book>{
      for (final book in cached ?? const <Book>[]) book.key: book,
    };
    final books = <BookInsight>[];

    for (final entry in entries) {
      final book = byKey[entry.bookKey];
      final cachedAuthors = book?.authors
          .map((author) => author.name)
          .join(', ');

      books.add(
        BookInsight(
          bookKey: entry.bookKey,
          title: book?.title ?? entry.title,
          authors: cachedAuthors == null || cachedAuthors.isEmpty
              ? entry.authors
              : cachedAuthors,
          coverUrl: book?.coverUrl,
          status: entry.status,
          pagesRead: entry.pagesRead,
          rating: entry.rating,
        ),
      );
    }

    books.sort(
      (first, second) =>
          first.title.toLowerCase().compareTo(second.title.toLowerCase()),
    );

    return ReadingInsights.fromBooks(books);
  }

  factory ReadingInsights.fromBooks(List<BookInsight> books) {
    var pages = 0;
    var finished = 0;
    var reading = 0;
    var want = 0;

    for (final book in books) {
      pages += book.pagesRead;

      if (book.finished) {
        finished += 1;
      } else if (book.status == 'reading') {
        reading += 1;
      } else {
        want += 1;
      }
    }

    return ReadingInsights(
      books: books,
      totalPages: pages,
      finished: finished,
      reading: reading,
      want: want,
    );
  }
}
