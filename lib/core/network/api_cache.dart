import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Stores API responses in SharedPreferences so the app does not spend the
/// GitHub rate limit (60 requests/hour) on data it already has.
class ApiCache {
  ApiCache(this._prefs);

  static const _prefix = 'cache:';
  static const _maxEntries = 60;
  static const _maxLength = 400 * 1000;

  final SharedPreferences _prefs;

  /// Entries saved before this moment count as old (used by pull-to-refresh).
  DateTime _staleBefore = DateTime.fromMillisecondsSinceEpoch(0);

  /// Returns the cached value, or null. When [maxAge] is given, older values
  /// are ignored; without it any saved value is returned (offline fallback).
  dynamic read(String key, {Duration? maxAge}) {
    final raw = _prefs.getString('$_prefix$key');
    if (raw == null) return null;
    final entry = jsonDecode(raw) as Map<String, dynamic>;
    final savedAt = DateTime.fromMillisecondsSinceEpoch(entry['t'] as int);
    if (maxAge != null &&
        (savedAt.isBefore(_staleBefore) ||
            DateTime.now().difference(savedAt) > maxAge)) {
      return null;
    }
    return entry['d'];
  }

  Future<void> write(String key, dynamic data) async {
    final raw = jsonEncode({
      't': DateTime.now().millisecondsSinceEpoch,
      'd': data,
    });
    if (raw.length > _maxLength) return;
    await _prefs.setString('$_prefix$key', raw);
    await _removeOldest();
  }

  void markAllStale() => _staleBefore = DateTime.now();

  Future<void> _removeOldest() async {
    final keys = _prefs.getKeys().where((k) => k.startsWith(_prefix)).toList();
    if (keys.length <= _maxEntries) return;
    int savedAt(String k) =>
        (jsonDecode(_prefs.getString(k)!) as Map<String, dynamic>)['t'] as int;
    final times = {for (final k in keys) k: savedAt(k)};
    keys.sort((a, b) => times[a]!.compareTo(times[b]!));
    for (final k in keys.take(keys.length - _maxEntries)) {
      await _prefs.remove(k);
    }
  }
}
