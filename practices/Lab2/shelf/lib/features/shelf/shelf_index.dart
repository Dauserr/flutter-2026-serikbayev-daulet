import 'package:shared_preferences/shared_preferences.dart';

abstract interface class ShelfIndex {
  Future<List<String>> ids();
  Future<void> add(String id);
  Future<void> remove(String id);
}

class PrefsShelfIndex implements ShelfIndex {
  PrefsShelfIndex(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const _key = 'shelfIds';

  @override
  Future<List<String>> ids() async {
    final stored = await _prefs.getStringList(_key);

    return stored == null ? <String>[] : List<String>.of(stored);
  }

  @override
  Future<void> add(String id) async {
    final current = await ids();

    if (current.contains(id)) return;

    current.add(id);
    await _prefs.setStringList(_key, current);
  }

  @override
  Future<void> remove(String id) async {
    final current = await ids();

    current.remove(id);
    await _prefs.setStringList(_key, current);
  }
}
