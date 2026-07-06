import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// 弹幕屏蔽词持久化 — 从 video_player_state part 物理迁出。
class DanmakuBlockWordsStore {
  DanmakuBlockWordsStore._();

  static const storageKey = 'danmaku_block_words';

  static Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final blockWordsJson = prefs.getString(storageKey);
    if (blockWordsJson == null || blockWordsJson.isEmpty) {
      return [];
    }
    try {
      final decodedList = json.decode(blockWordsJson);
      if (decodedList is! List) return [];
      return decodedList.map((e) => e.toString()).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> save(List<String> words) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, json.encode(words));
  }
}
