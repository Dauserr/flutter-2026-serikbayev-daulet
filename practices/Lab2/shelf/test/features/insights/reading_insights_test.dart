import 'package:flutter_test/flutter_test.dart';

import 'package:shelf/features/insights/reading_insights.dart';

import '../../support/fixtures.dart';

void main() {
  test('joins cached catalogue data with the shelf snapshots', () {
    final insights = ReadingInsights.join(
      entries: [
        shelfEntry(
          bookKey: '/works/OL1W',
          title: 'Flutter snapshot',
          pagesRead: 100,
          rating: 4,
        ),
        shelfEntry(
          bookKey: '/works/OL2W',
          title: 'Pragmatic snapshot',
          status: 'read',
          pagesRead: 200,
          rating: 5,
          finished: true,
        ),
        shelfEntry(bookKey: '/works/OL3W', title: 'Clean Code', status: 'want'),
      ],
      cached: [
        book(
          key: '/works/OL1W',
          title: 'Flutter in Action',
          author: 'Eric Windmill',
          coverId: 123,
        ),
        book(
          key: '/works/OL2W',
          title: 'The Pragmatic Programmer',
          author: 'Andrew Hunt',
        ),
      ],
    );

    expect(insights.books, hasLength(3));
    expect(insights.books.first.title, 'Clean Code');
    expect(insights.books.first.authors, 'Snapshot Author');

    final flutter = insights.books.firstWhere(
      (item) => item.bookKey == '/works/OL1W',
    );

    expect(flutter.title, 'Flutter in Action');
    expect(flutter.authors, 'Eric Windmill');
    expect(flutter.coverUrl, contains('123'));
    expect(flutter.pagesRead, 100);
    expect(flutter.rating, 4);

    expect(insights.finished, 1);
    expect(insights.reading, 1);
    expect(insights.want, 1);
    expect(insights.totalPages, 300);
    expect(insights.averageRating, 4.5);
    expect(insights.finishedShare, closeTo(1 / 3, 0.001));
  });

  test('an empty shelf is an empty insight', () {
    final insights = ReadingInsights.join(entries: const [], cached: null);

    expect(insights.isEmpty, isTrue);
    expect(insights.totalBooks, 0);
    expect(insights.averageRating, isNull);
    expect(insights.finishedShare, 0);
  });

  test('status labels and finished flags follow the entry status', () {
    final insights = ReadingInsights.join(
      entries: [
        shelfEntry(bookKey: '1', title: 'A', status: 'reading'),
        shelfEntry(bookKey: '2', title: 'B', status: 'read', finished: true),
        shelfEntry(bookKey: '3', title: 'C', status: 'want'),
      ],
      cached: null,
    );

    expect(insights.books[0].statusLabel, 'Reading');
    expect(insights.books[1].statusLabel, 'Read');
    expect(insights.books[1].finished, isTrue);
    expect(insights.books[2].statusLabel, 'Want to read');
  });
}
