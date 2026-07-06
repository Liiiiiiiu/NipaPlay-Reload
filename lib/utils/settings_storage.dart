import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  static SharedPreferences? _cached;

  /// 启动早期调用，损坏时自动备份并重建。
  static Future<void> ensureReady() async {
    await _getPrefs();
  }

  static Future<SharedPreferences> _getPrefs() async {
    if (_cached != null) return _cached!;
    try {
      _cached = await SharedPreferences.getInstance();
      _cached!.getKeys();
      return _cached!;
    } catch (e) {
      debugPrint('SettingsStorage: 配置加载失败，尝试恢复: $e');
      await _recoverCorruptedPrefs();
      _cached = await SharedPreferences.getInstance();
      return _cached!;
    }
  }

  static Future<void> _recoverCorruptedPrefs() async {
    _cached = null;
    final candidates = <String>[];
    if (!kIsWeb) {
      try {
        final support = await getApplicationSupportDirectory();
        candidates.add(p.join(support.path, 'shared_preferences.json'));
      } catch (_) {}
      try {
        final docs = await getApplicationDocumentsDirectory();
        candidates.add(p.join(docs.path, 'shared_preferences.json'));
      } catch (_) {}
    }

    for (final path in candidates) {
      final file = File(path);
      if (!await file.exists()) continue;
      final backup =
          '$path.corrupt.${DateTime.now().millisecondsSinceEpoch}';
      try {
        await file.rename(backup);
        debugPrint('SettingsStorage: 已备份损坏配置 -> $backup');
      } catch (_) {
        await file.delete();
      }
      return;
    }
  }

  static Future<void> saveBool(String key, bool value) async {
    final prefs = await _getPrefs();
    await prefs.setBool(key, value);
  }

  static Future<bool> loadBool(String key, {bool defaultValue = false}) async {
    final prefs = await _getPrefs();
    return prefs.getBool(key) ?? defaultValue;
  }

  static Future<void> saveString(String key, String value) async {
    final prefs = await _getPrefs();
    await prefs.setString(key, value);
  }

  static Future<String> loadString(String key,
      {String defaultValue = ""}) async {
    final prefs = await _getPrefs();
    return prefs.getString(key) ?? defaultValue;
  }

  static Future<void> saveStringList(String key, List<String> value) async {
    final prefs = await _getPrefs();
    await prefs.setStringList(key, value);
  }

  static Future<List<String>> loadStringList(String key,
      {List<String> defaultValue = const []}) async {
    final prefs = await _getPrefs();
    return prefs.getStringList(key) ?? defaultValue;
  }

  static Future<void> saveInt(String key, int value) async {
    final prefs = await _getPrefs();
    await prefs.setInt(key, value);
  }

  static Future<int> loadInt(String key, {int defaultValue = 0}) async {
    final prefs = await _getPrefs();
    return prefs.getInt(key) ?? defaultValue;
  }

  static Future<void> saveDouble(String key, double value) async {
    final prefs = await _getPrefs();
    await prefs.setDouble(key, value);
  }

  static Future<double> loadDouble(String key,
      {double defaultValue = 0.0}) async {
    final prefs = await _getPrefs();
    return prefs.getDouble(key) ?? defaultValue;
  }
}
