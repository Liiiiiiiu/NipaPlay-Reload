import 'package:nipaplay/danmaku_abstraction/danmaku_engine.dart';
import 'package:nipaplay/danmaku_abstraction/danmaku_engine_factory.dart';
import 'package:nipaplay/playback/danmaku_session_impl.dart';
import 'package:nipaplay/utils/video_player_state.dart';

/// 弹幕域 Session 窄 Interface；Implementation 在 [DanmakuSessionImpl]。
class DanmakuSession {
  DanmakuSession(VideoPlayerState owner)
      : _owner = owner,
        _core = owner.danmakuCore;

  final VideoPlayerState _owner;
  final DanmakuSessionImpl _core;

  DanmakuEngine get engine => DanmakuEngineFactory.currentEngine;

  bool get visible => _owner.danmakuVisible;

  double get opacity => _owner.danmakuOpacity;

  double get fontSize => _owner.actualDanmakuFontSize;

  double get manualOffset => _owner.manualDanmakuOffset;

  double get speedMultiplier => _owner.danmakuSpeedMultiplier;

  double get displayArea => _owner.danmakuDisplayArea;

  bool get mergeDanmaku => _owner.mergeDanmaku;

  bool get stacking => _owner.danmakuStacking;

  List<Map<String, dynamic>> get list => _core.list;

  List<Map<String, dynamic>> get filteredList => _core.getFilteredList();

  int get totalCount => _core.totalCount;

  int get positionMs => _owner.position.inMilliseconds;

  List<String> get blockWords => List<String>.from(_core.blockWords);

  bool shouldBlock(Map<String, dynamic> danmaku) =>
      _owner.shouldBlockDanmaku(danmaku);

  Map<String, Map<String, dynamic>> get tracks => _core.tracks;

  String? get animeTitle => _owner.animeTitle;

  String? get episodeTitle => _owner.episodeTitle;

  String? get currentVideoPath => _owner.currentVideoPath;

  bool get isDisposed => _owner.isDisposed;

  void setVisible(bool value) => _owner.setDanmakuVisible(value);

  Future<void> setOpacity(double value) => _owner.setDanmakuOpacity(value);

  Future<void> setFontSize(double value) => _owner.setDanmakuFontSize(value);

  void setManualOffset(double value) => _owner.setManualDanmakuOffset(value);

  Future<void> setSpeedMultiplier(double value) =>
      _owner.setDanmakuSpeedMultiplier(value);

  Future<void> setDisplayArea(double value) =>
      _owner.setDanmakuDisplayArea(value);

  Future<void> setMergeDanmaku(bool value) => _owner.setMergeDanmaku(value);

  Future<void> setStacking(bool value) => _owner.setDanmakuStacking(value);

  Future<void> addBlockWord(String word) => _core.addBlockWord(word);

  Future<void> removeBlockWord(String word) => _core.removeBlockWord(word);

  Future<void> loadDanmaku(String episodeId, String animeId) =>
      _owner.loadDanmaku(episodeId, animeId);

  void setAnimeTitle(String? title) => _owner.setAnimeTitle(title);

  void setEpisodeTitle(String? title) => _owner.setEpisodeTitle(title);

  List<Map<String, dynamic>> collectForExport() => _core.collectForExport();

  String buildXmlExport(List<Map<String, dynamic>> items) =>
      _core.buildXmlExport(items);

  String buildJsonExport(List<Map<String, dynamic>> items) =>
      _core.buildJsonExport(items);

  void seekTo(Duration position) => _owner.seekTo(position);

  bool isTrackEnabled(String trackId) => _core.trackEnabled[trackId] ?? true;

  void toggleTrack(String trackId, bool enabled) =>
      _core.toggleTrack(trackId, enabled);

  List<Map<String, dynamic>> activeWindow({
    double windowSeconds = 30,
  }) =>
      _core.activeWindow(
        _owner.position.inMilliseconds / 1000.0,
        windowSeconds: windowSeconds,
      );
}
