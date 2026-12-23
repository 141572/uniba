import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan riwayat kueri Search Engine Skripsi secara lokal.
class SearchHistoryService {
  static const _key = 'thesis_search_history';
  static const int maxItems = 8;

  Future<List<String>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_key) ?? <String>[];
    } catch (_) {
      return <String>[];
    }
  }

  Future<List<String>> add(String query) async {
    final q = query.trim();
    final list = await load();
    if (q.length < 2) return list;
    list.removeWhere((e) => e.toLowerCase() == q.toLowerCase());
    list.insert(0, q);
    final trimmed = list.take(maxItems).toList();
    await _save(trimmed);
    return trimmed;
  }

  Future<List<String>> removeItem(String query) async {
    final list = await load()..remove(query);
    await _save(list);
    return list;
  }

  Future<void> clear() => _save(<String>[]);

  Future<void> _save(List<String> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, list);
    } catch (_) {}
  }
}
