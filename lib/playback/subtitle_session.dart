import 'package:flutter/material.dart';
import 'package:nipaplay/utils/subtitle_manager.dart';
import 'package:nipaplay/utils/video_player_state.dart';

/// 字幕域 Session：轨道 + 样式 + 偏移的窄 Interface。
class SubtitleSession {
  SubtitleSession(this._owner);

  final VideoPlayerState _owner;

  SubtitleManager get manager => _owner.subtitleManager;

  double get scale => _owner.subtitleScale;

  double get delaySeconds => _owner.subtitleDelaySeconds;

  double get opacity => _owner.subtitleOpacity;

  Color get color => _owner.subtitleColor;

  Future<void> setScale(double scale) => _owner.setSubtitleScale(scale);

  Future<void> setDelaySeconds(double seconds) =>
      _owner.setSubtitleDelaySeconds(seconds);

  Future<void> setOpacity(double opacity) =>
      _owner.setSubtitleOpacity(opacity);

  Future<void> setColor(Color color) => _owner.setSubtitleColor(color);

  String getCurrentText() => _owner.getCurrentSubtitleText();

  Map<String, dynamic> get trackInfo => _owner.subtitleTrackInfo;
}
