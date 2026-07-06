import 'package:flutter/foundation.dart';

import 'package:nipaplay/media_server/media_server_facade.dart';
import 'package:nipaplay/models/jellyfin_transcode_settings.dart';
import 'package:nipaplay/playback/danmaku_session.dart';
import 'package:nipaplay/player_menu/player_menu_models.dart';
import 'package:nipaplay/providers/emby_transcode_provider.dart';
import 'package:nipaplay/providers/jellyfin_transcode_provider.dart';
import 'package:nipaplay/utils/video_player_state.dart';

/// 基类：封装子菜单所依赖的逻辑控制器
abstract class PlayerMenuPaneController extends ChangeNotifier {
  PlayerMenuPaneController({required this.videoState}) {
    videoState.addListener(_handleVideoStateChanged);
  }

  final VideoPlayerState videoState;

  /// 每个控制器都对应一个 Pane 方便外部识别
  PlayerMenuPaneId get paneId;

  void _handleVideoStateChanged() => onVideoStateChanged();

  @protected
  void onVideoStateChanged() {
    // 默认直接把 VideoPlayerState 的变化同步给 UI
    notifyListeners();
  }

  @mustCallSuper
  @override
  void dispose() {
    videoState.removeListener(_handleVideoStateChanged);
    super.dispose();
  }
}

/// 倍速菜单控制器：提供统一的倍速数据与操作
class PlaybackRatePaneController extends PlayerMenuPaneController {
  PlaybackRatePaneController({required super.videoState});

  static const List<double> _speedOptions = [
    0.25,
    0.5,
    0.75,
    1.0,
    1.25,
    1.5,
    2.0,
    2.5,
    3.0,
    4.0,
    5.0,
  ];

  List<double> get speedOptions => _speedOptions;

  double get currentRate => videoState.playbackRate;

  double get minCustomRate => VideoPlayerState.minPlaybackRate;

  double get maxCustomRate => VideoPlayerState.maxPlaybackRate;

  bool get isSpeedBoostActive => videoState.isSpeedBoostActive;

  Future<void> setPlaybackRate(double rate) => videoState.setPlaybackRate(rate);

  @override
  PlayerMenuPaneId get paneId => PlayerMenuPaneId.playbackRate;
}

/// 播放设置控制器：同一套逻辑供不同主题的 UI 复用
class SeekStepPaneController extends PlayerMenuPaneController {
  SeekStepPaneController({required super.videoState}) {
    videoState.refreshSeekStepFrameRateEstimate();
  }

  static const List<double> _seekStepPresetOptions = [
    0.5,
    1.0,
    5.0,
    10.0,
    15.0,
    30.0,
    60.0,
  ];
  static const List<double> _speedBoostOptions = [
    1.25,
    1.5,
    2.0,
    2.5,
    3.0,
    4.0,
    5.0,
  ];

  static const int minSkipSeconds = 10;
  static const int maxSkipSeconds = 600;

  List<double> get seekStepOptions {
    final min = seekStepMinSeconds;
    final max = seekStepMaxSeconds;
    final values = <double>[min, ..._seekStepPresetOptions];
    final result = <double>[];
    for (final raw in values) {
      final clamped = raw.clamp(min, max).toDouble();
      final alreadyAdded = result.any(
        (value) =>
            (value - clamped).abs() <
            VideoPlayerState.seekStepComparisonEpsilon,
      );
      if (!alreadyAdded) {
        result.add(clamped);
      }
    }
    return result;
  }

  List<double> get speedBoostOptions => _speedBoostOptions;

  double get seekStepSeconds => videoState.seekStepSeconds;

  double get seekStepMinSeconds => videoState.seekStepMinSeconds;

  double get seekStepMaxSeconds => videoState.seekStepMaxSeconds;

  bool get hasSeekStepDurationLimit => videoState.hasSeekStepDurationLimit;

  double get seekStepFrameRate => videoState.seekStepFrameRate;

  String get seekStepDisplayLabel => videoState.seekStepDisplayLabel;

  String get seekStepSummaryLabel => videoState.seekStepSummaryLabel;

  String get seekStepInputValue =>
      videoState.formatSeekStepSecondsValue(seekStepSeconds);

  String get seekStepMinimumInputValue =>
      videoState.formatSeekStepSecondsValue(seekStepMinSeconds);

  String get seekStepMaximumInputValue =>
      videoState.formatSeekStepSecondsValue(seekStepMaxSeconds);

  String get seekStepInputRangeHint {
    final minimum = seekStepMinimumInputValue;
    final maximum = seekStepMaximumInputValue;
    if (hasSeekStepDurationLimit) {
      return '可输入 $minimum ~ $maximum 秒，最大不会超过当前视频时长';
    }
    return '可输入 $minimum ~ $maximum 秒，时长未就绪时先按默认上限处理';
  }

  String formatSeekStepLabel(
    double seconds, {
    bool preferFrameLabel = false,
    bool includeFrameApproximation = false,
  }) =>
      videoState.formatSeekStepLabel(
        seconds,
        preferFrameLabel: preferFrameLabel,
        includeFrameApproximation: includeFrameApproximation,
      );

  bool isSeekStepSelected(double seconds) =>
      (seekStepSeconds - seconds).abs() <
      VideoPlayerState.seekStepComparisonEpsilon;

  bool isFrameSeekStep(double seconds) =>
      videoState.isFrameSeekStepValue(seconds);

  double get speedBoostRate => videoState.speedBoostRate;

  int get skipSeconds => videoState.skipSeconds;

  Future<void> setSeekStepSeconds(double seconds) =>
      videoState.setSeekStepSeconds(seconds);

  Future<void> setSpeedBoostRate(double rate) =>
      videoState.setSpeedBoostRate(rate);

  Future<void> setSkipSeconds(int seconds) =>
      videoState.setSkipSeconds(_clampSkipSeconds(seconds));

  Future<void> increaseSkipSeconds([int delta = 10]) =>
      setSkipSeconds(skipSeconds + delta);

  Future<void> decreaseSkipSeconds([int delta = 10]) =>
      setSkipSeconds(skipSeconds - delta);

  int _clampSkipSeconds(int value) =>
      value.clamp(minSkipSeconds, maxSkipSeconds).toInt();

  @override
  PlayerMenuPaneId get paneId => PlayerMenuPaneId.seekStep;
}

/// 字幕设置控制器：提供字幕大小设置（Media Kit / libass）
class SubtitleSettingsPaneController extends PlayerMenuPaneController {
  SubtitleSettingsPaneController({required super.videoState});

  double get subtitleScale => videoState.subtitleScale;

  bool get supportsFullSubtitleStyle =>
      videoState.player.getPlayerKernelName() == 'Media Kit';

  bool get supportsScaleOnlySubtitleStyle =>
      videoState.player.getPlayerKernelName() == 'Erika';

  Future<void> setSubtitleScale(double scale) =>
      videoState.setSubtitleScale(scale);

  Future<void> resetSubtitleScale() =>
      setSubtitleScale(VideoPlayerState.defaultSubtitleScale);

  double get minScale => VideoPlayerState.minSubtitleScale;

  double get maxScale => VideoPlayerState.maxSubtitleScale;

  @override
  PlayerMenuPaneId get paneId => PlayerMenuPaneId.subtitleSettings;
}

/// 弹幕设置 Pane 控制器
class DanmakuSettingsPaneController extends PlayerMenuPaneController {
  DanmakuSettingsPaneController({required super.videoState});

  DanmakuSession get _danmaku => videoState.playback.danmaku;

  bool get visible => _danmaku.visible;

  double get opacity => _danmaku.opacity;

  double get fontSize => _danmaku.fontSize;

  double get speedMultiplier => _danmaku.speedMultiplier;

  double get displayArea => _danmaku.displayArea;

  bool get mergeDanmaku => _danmaku.mergeDanmaku;

  bool get stacking => _danmaku.stacking;

  List<String> get blockWords => _danmaku.blockWords;

  String? get animeTitle => _danmaku.animeTitle;

  String? get currentVideoPath => _danmaku.currentVideoPath;

  bool get isDisposed => _danmaku.isDisposed;

  void setVisible(bool value) => _danmaku.setVisible(value);

  void toggleVisible() => videoState.toggleDanmakuVisible();

  double get configuredFontSize => videoState.danmakuFontSize;

  Future<void> setOpacity(double value) => _danmaku.setOpacity(value);

  Future<void> setFontSize(double value) => _danmaku.setFontSize(value);

  Future<void> setSpeedMultiplier(double value) =>
      _danmaku.setSpeedMultiplier(value);

  Future<void> setDisplayArea(double value) => _danmaku.setDisplayArea(value);

  Future<void> setMergeDanmaku(bool value) => _danmaku.setMergeDanmaku(value);

  Future<void> setStacking(bool value) => _danmaku.setStacking(value);

  Future<void> addBlockWord(String word) => _danmaku.addBlockWord(word);

  Future<void> removeBlockWord(String word) => _danmaku.removeBlockWord(word);

  Future<void> loadDanmaku(String episodeId, String animeId) =>
      _danmaku.loadDanmaku(episodeId, animeId);

  void setAnimeTitle(String? title) => _danmaku.setAnimeTitle(title);

  void setEpisodeTitle(String? title) => _danmaku.setEpisodeTitle(title);

  List<Map<String, dynamic>> collectForExport() => _danmaku.collectForExport();

  String buildXmlExport(List<Map<String, dynamic>> items) =>
      _danmaku.buildXmlExport(items);

  String buildJsonExport(List<Map<String, dynamic>> items) =>
      _danmaku.buildJsonExport(items);

  @override
  PlayerMenuPaneId get paneId => PlayerMenuPaneId.danmakuSettings;
}

/// 弹幕偏移 Pane 控制器
class DanmakuOffsetPaneController extends PlayerMenuPaneController {
  DanmakuOffsetPaneController({required super.videoState});

  DanmakuSession get _danmaku => videoState.playback.danmaku;

  double get manualOffset => _danmaku.manualOffset;

  double get autoOffset => videoState.autoDanmakuOffset;

  void setManualOffset(double value) => _danmaku.setManualOffset(value);

  @override
  PlayerMenuPaneId get paneId => PlayerMenuPaneId.danmakuOffset;
}

/// 音频轨道 Pane 控制器
class AudioTracksPaneController extends PlayerMenuPaneController {
  AudioTracksPaneController({required super.videoState});

  List<dynamic> get tracks => videoState.player.mediaInfo.audio ?? const [];

  int get activeTrackIndex => videoState.player.activeAudioTracks.isEmpty
      ? -1
      : videoState.player.activeAudioTracks.first;

  set activeTrackIndex(int index) {
    videoState.player.activeAudioTracks =
        index < 0 ? [] : [index];
  }

  @override
  PlayerMenuPaneId get paneId => PlayerMenuPaneId.audioTracks;
}

/// 串流清晰度 Pane 控制器
class JellyfinQualityPaneController extends PlayerMenuPaneController {
  JellyfinQualityPaneController({required super.videoState});

  MediaServerKind? get serverKind =>
      MediaServerFacade.kindForPath(videoState.currentVideoPath);

  String? get itemId =>
      MediaServerFacade.itemIdForPath(videoState.currentVideoPath);

  Future<JellyfinVideoQuality> currentQuality() async {
    final kind = serverKind;
    if (kind == MediaServerKind.jellyfin) {
      final provider = JellyfinTranscodeProvider();
      await provider.initialize();
      return provider.currentVideoQuality;
    }
    if (kind == MediaServerKind.emby) {
      final provider = EmbyTranscodeProvider();
      await provider.initialize();
      return provider.currentVideoQuality;
    }
    return JellyfinVideoQuality.bandwidth5m;
  }

  Future<bool> transcodeEnabled() async {
    final kind = serverKind;
    if (kind == MediaServerKind.jellyfin) {
      final provider = JellyfinTranscodeProvider();
      await provider.initialize();
      return provider.transcodeEnabled;
    }
    if (kind == MediaServerKind.emby) {
      final provider = EmbyTranscodeProvider();
      await provider.initialize();
      return provider.transcodeEnabled;
    }
    return true;
  }

  @override
  PlayerMenuPaneId get paneId => PlayerMenuPaneId.jellyfinQuality;
}

/// 弹幕轨道 Pane 控制器
class DanmakuTracksPaneController extends PlayerMenuPaneController {
  DanmakuTracksPaneController({required super.videoState});

  DanmakuSession get _danmaku => videoState.playback.danmaku;

  Map<String, Map<String, dynamic>> get tracks => _danmaku.tracks;

  int get totalCount => _danmaku.totalCount;

  int get filteredCount => _danmaku.list.length;

  String? get animeTitle => _danmaku.animeTitle;

  String? get episodeTitle => _danmaku.episodeTitle;

  String? get currentVideoPath => _danmaku.currentVideoPath;

  bool get isDisposed => _danmaku.isDisposed;

  bool isTrackEnabled(String trackId) => _danmaku.isTrackEnabled(trackId);

  void toggleTrack(String trackId, bool enabled) =>
      _danmaku.toggleTrack(trackId, enabled);

  Future<void> loadFromLocal(
    Map<String, dynamic> jsonData, {
    String? trackName,
  }) =>
      videoState.loadDanmakuFromLocal(jsonData, trackName: trackName);

  void removeTrack(String trackId) => videoState.removeDanmakuTrack(trackId);

  @override
  PlayerMenuPaneId get paneId => PlayerMenuPaneId.danmakuTracks;
}

/// 弹幕列表 Pane 控制器
class DanmakuListPaneController extends PlayerMenuPaneController {
  DanmakuListPaneController({required super.videoState});

  DanmakuSession get _danmaku => videoState.playback.danmaku;

  int get totalCount => _danmaku.totalCount;

  int get filteredCount => _danmaku.list.length;

  int get positionMs => _danmaku.positionMs;

  List<Map<String, dynamic>> filteredList() => _danmaku.filteredList;

  bool shouldBlock(Map<String, dynamic> danmaku) => _danmaku.shouldBlock(danmaku);

  void seekTo(Duration position) => _danmaku.seekTo(position);

  List<Map<String, dynamic>> windowList({double windowSeconds = 30}) =>
      _danmaku.activeWindow(windowSeconds: windowSeconds);

  @override
  PlayerMenuPaneId get paneId => PlayerMenuPaneId.danmakuList;
}

/// 字幕轨道 Pane 控制器
class SubtitleTracksPaneController extends PlayerMenuPaneController {
  SubtitleTracksPaneController({required super.videoState});

  List<dynamic> get tracks => videoState.player.mediaInfo.subtitle ?? const [];

  int get activeTrackIndex => videoState.player.activeSubtitleTracks.isEmpty
      ? -1
      : videoState.player.activeSubtitleTracks.first;

  @override
  PlayerMenuPaneId get paneId => PlayerMenuPaneId.subtitleTracks;
}

/// 字幕列表 Pane 控制器
class SubtitleListPaneController extends PlayerMenuPaneController {
  SubtitleListPaneController({required super.videoState});

  String get currentLine => videoState.getCurrentSubtitleText();

  int get currentPositionMs => videoState.position.inMilliseconds;

  @override
  PlayerMenuPaneId get paneId => PlayerMenuPaneId.subtitleList;
}

/// 播放信息 Pane 控制器
class PlaybackInfoPaneController extends PlayerMenuPaneController {
  PlaybackInfoPaneController({required super.videoState});

  Map<String, dynamic> get detailedInfo =>
      videoState.player.getDetailedMediaInfo();

  @override
  PlayerMenuPaneId get paneId => PlayerMenuPaneId.playbackInfo;
}

/// 播放列表 Pane 控制器
class PlaylistPaneController extends PlayerMenuPaneController {
  PlaylistPaneController({required super.videoState});

  String? get currentVideoPath => videoState.currentVideoPath;

  String? get animeTitle => videoState.animeTitle;

  @override
  PlayerMenuPaneId get paneId => PlayerMenuPaneId.playlist;
}

typedef PlayerMenuPaneControllerBuilder = PlayerMenuPaneController Function(
    VideoPlayerState videoState);

/// 注册已经完成逻辑解耦的 Pane，方便主题统一取用
class PlayerMenuPaneControllerFactory {
  PlayerMenuPaneControllerFactory._();

  static final Map<PlayerMenuPaneId, PlayerMenuPaneControllerBuilder>
      _builders = {
    PlayerMenuPaneId.playbackRate: (videoState) =>
        PlaybackRatePaneController(videoState: videoState),
    PlayerMenuPaneId.seekStep: (videoState) =>
        SeekStepPaneController(videoState: videoState),
    PlayerMenuPaneId.subtitleSettings: (videoState) =>
        SubtitleSettingsPaneController(videoState: videoState),
    PlayerMenuPaneId.danmakuSettings: (videoState) =>
        DanmakuSettingsPaneController(videoState: videoState),
    PlayerMenuPaneId.danmakuOffset: (videoState) =>
        DanmakuOffsetPaneController(videoState: videoState),
    PlayerMenuPaneId.audioTracks: (videoState) =>
        AudioTracksPaneController(videoState: videoState),
    PlayerMenuPaneId.jellyfinQuality: (videoState) =>
        JellyfinQualityPaneController(videoState: videoState),
    PlayerMenuPaneId.danmakuTracks: (videoState) =>
        DanmakuTracksPaneController(videoState: videoState),
    PlayerMenuPaneId.danmakuList: (videoState) =>
        DanmakuListPaneController(videoState: videoState),
    PlayerMenuPaneId.subtitleTracks: (videoState) =>
        SubtitleTracksPaneController(videoState: videoState),
    PlayerMenuPaneId.subtitleList: (videoState) =>
        SubtitleListPaneController(videoState: videoState),
    PlayerMenuPaneId.playbackInfo: (videoState) =>
        PlaybackInfoPaneController(videoState: videoState),
    PlayerMenuPaneId.playlist: (videoState) =>
        PlaylistPaneController(videoState: videoState),
  };

  static bool supports(PlayerMenuPaneId paneId) =>
      _builders.containsKey(paneId);

  static PlayerMenuPaneController? tryCreate(
    PlayerMenuPaneId paneId,
    VideoPlayerState videoState,
  ) {
    final builder = _builders[paneId];
    return builder?.call(videoState);
  }
}
