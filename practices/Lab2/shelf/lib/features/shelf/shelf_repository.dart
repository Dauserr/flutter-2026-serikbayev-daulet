import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'shelf_entry.dart';
import 'shelf_index.dart';

abstract interface class ShelfRepository {
  Future<List<ShelfEntry>> getAll();
  Future<ShelfEntry> getById(String id);
  Future<ShelfEntry> create(ShelfEntry entry);
  Future<ShelfEntry> update(ShelfEntry entry);
  Future<void> delete(String id);
}

class HttpShelfRepository implements ShelfRepository {
  HttpShelfRepository(this._api, this._index);

  final ApiClient _api;
  final ShelfIndex _index;

  @override
  Future<List<ShelfEntry>> getAll() async {
    final ids = await _index.ids();
    final entries = <ShelfEntry>[];

    for (final id in ids) {
      try {
        final response = await _api.get('/objects/$id');

        entries.add(_read(response));
      } on NotFoundException {
        await _index.remove(id);
      }
    }

    return entries;
  }

  @override
  Future<ShelfEntry> getById(String id) async {
    final response = await _api.get('/objects/$id');

    return _read(response);
  }

  @override
  Future<ShelfEntry> create(ShelfEntry entry) async {
    final response = await _api.post('/objects', entry.toApiJson());

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw BadResponseException(
        'shelf: expected 200/201, got ${response.statusCode}',
      );
    }

    final saved = _read(response);
    final id = saved.id;

    if (id != null) await _index.add(id);

    return saved;
  }

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async {
    final id = entry.id;

    if (id == null) throw const BadResponseException('shelf: missing id');

    final response = await _api.put('/objects/$id', entry.toApiJson());

    if (response.statusCode == 204) return entry;

    if (response.statusCode != 200) {
      throw BadResponseException(
        'shelf: expected 200/204, got ${response.statusCode}',
      );
    }

    return _read(response);
  }

  @override
  Future<void> delete(String id) async {
    final response = await _api.delete('/objects/$id');

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw BadResponseException(
        'shelf: expected 200/204, got ${response.statusCode}',
      );
    }

    await _index.remove(id);
  }

  ShelfEntry _read(http.Response response) {
    try {
      return ShelfEntry.fromApi(_api.decode(response) as Map<String, dynamic>);
    } catch (error) {
      if (error is ApiException) rethrow;

      throw BadResponseException('shelf: $error');
    }
  }
}
