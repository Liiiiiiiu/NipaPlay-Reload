import 'package:flutter/foundation.dart';

import 'package:nipaplay/playback/danmaku_block_words_store.dart';
import 'package:nipaplay/playback/danmaku_export_codec.dart';
import 'package:nipaplay/playback/danmaku_session_host.dart';

/// 弹幕域 Implementation：列表、轨道、屏蔽词、合并与导出。
class DanmakuSessionImpl {
  DanmakuSessionImpl(this._host);

  final DanmakuSessionHost _host;

  List<Map<String, dynamic>> list = [];
  int listVersion = 0;
  final Map<String, Map<String, dynamic>> tracks = {};
  final Map<String, bool> trackEnabled = {};
  List<String> blockWords = [];
  int totalCount = 0;

  List<Map<String, dynamic>> getFilteredList() => list
      .where((danmaku) => !_host.shouldBlockDanmaku(danmaku))
      .toList();

  List<Map<String, dynamic>> activeWindow(
    double currentTimeSeconds, {
    double windowSeconds = 15,
  }) {
    return getFilteredList().where((d) {
      final t = d['time'] as double? ?? 0.0;
      return t >= currentTimeSeconds - windowSeconds &&
          t <= currentTimeSeconds + windowSeconds;
    }).toList();
  }

  void resetTracksAndList({bool runMerge = true}) {
    list = [];
    listVersion++;
    tracks.clear();
    trackEnabled.clear();
    _host.danmakuController?.clearDanmaku();
    if (runMerge) {
      updateMerged();
    }
  }

  void updateMerged() {
    final mergedList = <Map<String, dynamic>>[];

    for (final trackId in tracks.keys) {
      if (trackEnabled[trackId] == true) {
        final trackData = tracks[trackId]!;
        final trackDanmaku =
            trackData['danmakuList'] as List<Map<String, dynamic>>;
        mergedList.addAll(trackDanmaku);
      }
    }

    mergedList.sort((a, b) {
      final timeA = (a['time'] as num?)?.toDouble() ?? 0.0;
      final timeB = (b['time'] as num?)?.toDouble() ?? 0.0;
      return timeA.compareTo(timeB);
    });

    debugPrint('[updateMerged] 合并后的总弹幕: ${mergedList.length}');

    totalCount = mergedList.length;
    _host.requestSpoilerAnalysis(mergedList);

    final filteredList = mergedList
        .where((d) => !_host.shouldBlockDanmaku(d))
        .map(_host.prepareDanmakuForDisplay)
        .toList();

    list = filteredList;
    listVersion++;

    _host.publishMergedDanmaku(
      filteredList: filteredList,
      mergedTotal: mergedList.length,
    );
  }

  Future<void> loadBlockWords() async {
    blockWords = await DanmakuBlockWordsStore.load();
    _host.notifyDanmakuListeners();
  }

  Future<void> addBlockWord(String word) async {
    if (word.isEmpty || blockWords.contains(word)) return;
    blockWords.add(word);
    await DanmakuBlockWordsStore.save(blockWords);
    updateMerged();
  }

  Future<void> removeBlockWord(String word) async {
    if (!blockWords.contains(word)) return;
    blockWords.remove(word);
    await DanmakuBlockWordsStore.save(blockWords);
    updateMerged();
  }

  List<Map<String, dynamic>> collectForExport({
    bool includeDisabledTracks = false,
    bool includeTimeline = false,
  }) {
    final exportList = <Map<String, dynamic>>[];

    for (final entry in tracks.entries) {
      final trackId = entry.key;
      if (!includeTimeline && trackId == 'timeline') continue;
      if (!includeDisabledTracks && trackEnabled[trackId] != true) {
        continue;
      }

      final trackDanmaku = entry.value['danmakuList'];
      if (trackDanmaku is List<Map<String, dynamic>>) {
        exportList.addAll(trackDanmaku);
      } else if (trackDanmaku is List) {
        for (final item in trackDanmaku) {
          if (item is Map<String, dynamic>) {
            exportList.add(item);
          } else if (item is Map) {
            exportList.add(Map<String, dynamic>.from(item));
          }
        }
      }
    }

    exportList.sort((a, b) {
      final timeA =
          DanmakuExportCodec.resolveTimeValue(a['time'] ?? a['t']);
      final timeB =
          DanmakuExportCodec.resolveTimeValue(b['time'] ?? b['t']);
      return timeA.compareTo(timeB);
    });

    return exportList;
  }

  String buildJsonExport(List<Map<String, dynamic>> items) =>
      DanmakuExportCodec.buildJson(items);

  String buildXmlExport(List<Map<String, dynamic>> items) =>
      DanmakuExportCodec.buildXml(items);

  void toggleTrack(String trackId, bool enabled) {
    if (!tracks.containsKey(trackId)) return;
    trackEnabled[trackId] = enabled;
    updateMerged();
    _host.notifyDanmakuListeners();
    debugPrint('弹幕轨道 $trackId ${enabled ? "启用" : "禁用"}');
  }

  void removeTrack(String trackId) {
    if (trackId == 'dandanplay') {
      debugPrint('不能删除弹弹play轨道');
      return;
    }
    if (!tracks.containsKey(trackId)) return;
    tracks.remove(trackId);
    trackEnabled.remove(trackId);
    updateMerged();
    _host.notifyDanmakuListeners();
    debugPrint('删除弹幕轨道: $trackId');
  }
}
