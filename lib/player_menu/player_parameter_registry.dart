import 'package:flutter/foundation.dart';
import 'package:nipaplay/playback/playback_coordinator.dart';
import 'package:nipaplay/player_menu/player_menu_models.dart';
import 'package:nipaplay/player_menu/player_menu_pane_controllers.dart';
import 'package:nipaplay/utils/video_player_state.dart';

enum PlayerParameterType { bool, double, string, enumValue, readonly }

/// 远程遥控与菜单共享的参数描述。
class PlayerParameterDescriptor {
  final PlayerMenuPaneId paneId;
  final String key;
  final String label;
  final PlayerParameterType type;
  final dynamic Function(VideoPlayerState state) read;
  final Future<void> Function(VideoPlayerState state, dynamic value)? write;
  final double? min;
  final double? max;
  final double? step;

  const PlayerParameterDescriptor({
    required this.paneId,
    required this.key,
    required this.label,
    required this.type,
    required this.read,
    this.write,
    this.min,
    this.max,
    this.step,
  });

  Map<String, dynamic> toJson(VideoPlayerState state) {
    final map = <String, dynamic>{
      'paneId': paneId.name,
      'key': key,
      'label': label,
      'type': type.name,
      'value': read(state),
    };
    if (min != null) map['min'] = min;
    if (max != null) map['max'] = max;
    if (step != null) map['step'] = step;
    return map;
  }
}

/// 播放参数 Registry — Bridge / Web API 的唯一 Schema 来源。
class PlayerParameterRegistry {
  PlayerParameterRegistry._();

  static final List<PlayerParameterDescriptor> _descriptors = [
    PlayerParameterDescriptor(
      paneId: PlayerMenuPaneId.playbackRate,
      key: 'playback.rate',
      label: '播放速度',
      type: PlayerParameterType.double,
      read: (s) => s.playbackRate,
      write: (s, v) => s.setPlaybackRate(_asDouble(v, s.playbackRate)),
      min: VideoPlayerState.minPlaybackRate,
      max: VideoPlayerState.maxPlaybackRate,
      step: 0.05,
    ),
    PlayerParameterDescriptor(
      paneId: PlayerMenuPaneId.danmakuSettings,
      key: 'danmaku.visible',
      label: '显示弹幕',
      type: PlayerParameterType.bool,
      read: (s) => s.danmakuVisible,
      write: (s, v) async => s.setDanmakuVisible(_asBool(v, s.danmakuVisible)),
    ),
    PlayerParameterDescriptor(
      paneId: PlayerMenuPaneId.danmakuSettings,
      key: 'danmaku.opacity',
      label: '弹幕透明度',
      type: PlayerParameterType.double,
      read: (s) => s.danmakuOpacity,
      write: (s, v) => s.setDanmakuOpacity(_asDouble(v, s.danmakuOpacity)),
      min: 0,
      max: 1,
      step: 0.01,
    ),
    PlayerParameterDescriptor(
      paneId: PlayerMenuPaneId.danmakuSettings,
      key: 'danmaku.fontSize',
      label: '弹幕字体大小',
      type: PlayerParameterType.double,
      read: (s) =>
          s.danmakuFontSize <= 0 ? s.actualDanmakuFontSize : s.danmakuFontSize,
      write: (s, v) => s.setDanmakuFontSize(
        _asDouble(v, s.actualDanmakuFontSize),
      ),
      min: 8,
      max: 100,
      step: 1,
    ),
    PlayerParameterDescriptor(
      paneId: PlayerMenuPaneId.danmakuOffset,
      key: 'danmaku.manualOffset',
      label: '弹幕手动偏移',
      type: PlayerParameterType.double,
      read: (s) => s.manualDanmakuOffset,
      write: (s, v) async =>
          s.setManualDanmakuOffset(_asDouble(v, s.manualDanmakuOffset)),
      min: -30,
      max: 30,
      step: 0.1,
    ),
    PlayerParameterDescriptor(
      paneId: PlayerMenuPaneId.subtitleSettings,
      key: 'subtitle.scale',
      label: '字幕大小',
      type: PlayerParameterType.double,
      read: (s) => s.subtitleScale,
      write: (s, v) => s.setSubtitleScale(_asDouble(v, s.subtitleScale)),
      min: VideoPlayerState.minSubtitleScale,
      max: VideoPlayerState.maxSubtitleScale,
      step: 0.05,
    ),
    PlayerParameterDescriptor(
      paneId: PlayerMenuPaneId.playbackInfo,
      key: 'playbackInfo.detailed',
      label: '播放信息',
      type: PlayerParameterType.readonly,
      read: (s) => s.player.getDetailedMediaInfo(),
    ),
  ];

  static List<PlayerParameterDescriptor> descriptorsForPane(
    PlayerMenuPaneId paneId,
  ) =>
      _descriptors.where((d) => d.paneId == paneId).toList(growable: false);

  static List<Map<String, dynamic>> buildParameters(
    VideoPlayerState state, {
    String? paneId,
    Set<String>? visiblePaneIds,
  }) {
    final params = <Map<String, dynamic>>[];
    for (final descriptor in _descriptors) {
      if (visiblePaneIds != null &&
          !visiblePaneIds.contains(descriptor.paneId.name)) {
        continue;
      }
      if (paneId != null &&
          paneId.isNotEmpty &&
          descriptor.paneId.name != paneId) {
        continue;
      }
      params.add(descriptor.toJson(state));
    }
    return params;
  }

  static Future<bool> tryApply(
    VideoPlayerState state,
    String key,
    dynamic value,
  ) async {
    for (final descriptor in _descriptors) {
      if (descriptor.key != key) continue;
      final write = descriptor.write;
      if (write == null) return false;
      await write(state, value);
      return true;
    }
    return false;
  }

  static PlayerMenuPaneController? paneControllerFor(
    PlayerMenuPaneId paneId,
    VideoPlayerState state,
  ) =>
      PlayerMenuPaneControllerFactory.tryCreate(paneId, state);

  static PlaybackCoordinator coordinatorFor(VideoPlayerState state) =>
      state.playback;

  static double _asDouble(dynamic value, double fallback) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static bool _asBool(dynamic value, bool fallback) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final text = value?.toString().trim().toLowerCase();
    if (text == 'true' || text == '1') return true;
    if (text == 'false' || text == '0') return false;
    return fallback;
  }
}
