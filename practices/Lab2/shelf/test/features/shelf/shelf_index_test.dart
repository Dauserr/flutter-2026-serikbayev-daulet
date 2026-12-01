import 'package:flutter_test/flutter_test.dart';

import 'package:shelf/features/shelf/shelf_index.dart';

import '../../support/prefs.dart';

void main() {
  setUp(useMemoryPrefs);

  test('adds ids once and removes them', () async {
    final index = PrefsShelfIndex(memoryPrefs());

    expect(await index.ids(), isEmpty);

    await index.add('1');
    await index.add('1');
    await index.add('2');

    expect(await index.ids(), ['1', '2']);

    await index.remove('1');

    expect(await index.ids(), ['2']);
  });
}
