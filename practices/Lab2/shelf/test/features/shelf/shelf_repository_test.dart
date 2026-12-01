import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:shelf/core/api/api_client.dart';
import 'package:shelf/core/api/api_exception.dart';
import 'package:shelf/features/shelf/shelf_entry.dart';
import 'package:shelf/features/shelf/shelf_index.dart';
import 'package:shelf/features/shelf/shelf_repository.dart';

import '../../support/memory_store.dart';
import '../../support/prefs.dart';

ShelfEntry entry({String? id = '7'}) {
  return ShelfEntry(
    id: id,
    bookKey: '/works/OL1W',
    title: 'Flutter in Action',
    authors: 'Eric Windmill',
    status: 'reading',
    rating: 4,
    pagesRead: 20,
    notes: '',
    targetDate: DateTime(2026, 12, 1),
    finished: false,
  );
}

String body(String id) {
  return '{"id":"$id","name":"Flutter in Action","data":{'
      '"bookKey":"/works/OL1W","title":"Flutter in Action",'
      '"authors":"Eric Windmill","status":"reading","rating":4,'
      '"pagesRead":20,"notes":"","targetDate":"2026-12-01T00:00:00.000",'
      '"finished":false}}';
}

void main() {
  setUp(useMemoryPrefs);

  test('create posts the wrapper and indexes the server id', () async {
    final prefs = memoryPrefs();
    final index = PrefsShelfIndex(prefs);
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.headers['Content-Type'], contains('application/json'));

      return http.Response(body('7'), 200);
    });
    final repo = HttpShelfRepository(
      ApiClient(store: MemoryStore(), client: client, host: 'example.com'),
      index,
    );

    final saved = await repo.create(entry(id: null));

    expect(saved.id, '7');
    expect(saved.title, 'Flutter in Action');
    expect(await index.ids(), ['7']);
  });

  test('getAll fetches each indexed id and drops 404s', () async {
    final prefs = memoryPrefs();
    final index = PrefsShelfIndex(prefs);
    await index.add('1');
    await index.add('2');
    await index.add('gone');
    final client = MockClient((request) async {
      if (request.url.path == '/objects/1') {
        return http.Response(body('1'), 200);
      }

      if (request.url.path == '/objects/2') {
        return http.Response(body('2'), 200);
      }

      return http.Response('{}', 404);
    });
    final repo = HttpShelfRepository(
      ApiClient(store: MemoryStore(), client: client, host: 'example.com'),
      index,
    );

    final entries = await repo.getAll();

    expect(entries, hasLength(2));
    expect(entries.map((item) => item.id), containsAll(['1', '2']));
    expect(await index.ids(), isNot(contains('gone')));
  });

  test('delete accepts 204 and removes the index id', () async {
    final prefs = memoryPrefs();
    final index = PrefsShelfIndex(prefs);
    await index.add('7');
    final client = MockClient((_) async => http.Response('', 204));
    final repo = HttpShelfRepository(
      ApiClient(store: MemoryStore(), client: client, host: 'example.com'),
      index,
    );

    await repo.delete('7');

    expect(await index.ids(), isEmpty);
  });

  test('getById maps 404 to NotFoundException', () async {
    final repo = HttpShelfRepository(
      ApiClient(
        store: MemoryStore(),
        client: MockClient((_) async => http.Response('{}', 404)),
        host: 'example.com',
      ),
      PrefsShelfIndex(memoryPrefs()),
    );

    await expectLater(
      repo.getById('missing'),
      throwsA(isA<NotFoundException>()),
    );
  });
}
