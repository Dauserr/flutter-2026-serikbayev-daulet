import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:shelf/core/api/api_exception.dart';
import 'package:shelf/features/catalogue/book_cache.dart';
import 'package:shelf/features/insights/insights_repository.dart';
import 'package:shelf/features/shelf/fake_shelf_repository.dart';

import '../../support/fixtures.dart';

void main() {
  late Directory directory;
  late BookCache cache;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('shelf_insights_');
    cache = BookCache(directory: () async => directory);
  });

  tearDown(() async {
    if (await directory.exists()) await directory.delete(recursive: true);
  });

  test('uses catalogue titles and covers when the cache has them', () async {
    await cache.save([
      book(
        key: '/works/OL1W',
        title: 'Flutter in Action (cached)',
        author: 'Eric Windmill',
        coverId: 42,
      ),
    ]);

    final repo = ShelfInsightsRepository(FakeShelfRepository(), cache);
    final insights = await repo.load();
    final flutter = insights.books.firstWhere(
      (item) => item.bookKey == '/works/OL1W',
    );

    expect(flutter.title, 'Flutter in Action (cached)');
    expect(flutter.authors, 'Eric Windmill');
    expect(flutter.coverUrl, contains('42'));
  });

  test('falls back to the shelf snapshot without a cache entry', () async {
    final repo = ShelfInsightsRepository(FakeShelfRepository(), cache);
    final insights = await repo.load();
    final prague = insights.books.firstWhere(
      (item) => item.bookKey == '/works/OL2W',
    );

    expect(prague.title, 'The Pragmatic Programmer');
    expect(prague.authors, 'Andrew Hunt');
    expect(prague.coverUrl, isNull);
  });

  test('a corrupt cache falls back instead of crashing', () async {
    final file = File('${directory.path}/books.json');
    await file.writeAsString('not json');

    final repo = ShelfInsightsRepository(FakeShelfRepository(), cache);
    final insights = await repo.load();

    expect(insights.books, isNotEmpty);
    expect(insights.books.first.coverUrl, isNull);
  });

  test('a shelf failure reaches the caller', () async {
    final repo = ShelfInsightsRepository(
      FakeShelfRepository(fail: true),
      cache,
    );

    await expectLater(repo.load(), throwsA(isA<NoConnectionException>()));
  });
}
