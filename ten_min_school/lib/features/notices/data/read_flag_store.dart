import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the read flags on the phone so they survive an app restart.
class ReadFlagStore {
  const ReadFlagStore(this._preferences);

  static const _key = 'notice_read_flags';

  final SharedPreferences _preferences;

  Map<String, bool> load() {
    final saved = _preferences.getString(_key);
    if (saved == null) return {};
    return Map<String, bool>.from(jsonDecode(saved) as Map);
  }

  Future<void> save(Map<String, bool> flags) =>
      _preferences.setString(_key, jsonEncode(flags));
}
