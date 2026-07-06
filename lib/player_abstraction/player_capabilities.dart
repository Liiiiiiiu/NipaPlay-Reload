import 'dart:ui' show Rect;

import 'package:flutter/widgets.dart';
import 'package:nipaplay/player_abstraction/player_data_models.dart';
import 'package:video_player/video_player.dart';

/// 可选 Player 能力 Seam — Adapter 显式实现，替代 dynamic 探测。

abstract class PlatformVideoSurfaceCapability {
  bool get prefersPlatformVideoSurface;

  bool get usesWindowOverlayVideoSurface;

  Future<void> attachPlatformVideoSurface({
    required int viewHandle,
    int? windowHandle,
    int? platformViewId,
  });

  Future<void> detachPlatformVideoSurface({int? platformViewId});

  Widget? buildPlatformVideoSurface({
    String? debugLabel,
    ValueChanged<int?>? onPlatformViewIdChanged,
    ValueChanged<Rect?>? onFrameRectChanged,
  });
}

abstract class DetailedMediaInfoCapability {
  Map<String, dynamic> getDetailedMediaInfo();

  Future<Map<String, dynamic>> getDetailedMediaInfoAsync();
}

abstract class UpscalerCapability {
  bool get supportsUpscaler;

  Future<void> setUpscaler(PlayerUpscalerMode mode);

  Future<PlayerUpscalerStatus?> getUpscalerStatus();
}

abstract class NativeDanmakuCapability {
  bool get supportsNativeDanmaku;

  Future<void> loadDanmakuList(List<Map<String, dynamic>> danmakuList);

  Future<void> clearDanmaku();

  Future<void> setDanmakuConfig({
    bool? enabled,
    double? opacity,
    double? fontSize,
    double? displayArea,
    bool? mergeDuplicates,
    bool? allowStacking,
    double? scrollDurationSeconds,
    double? trackGapRatio,
    double? outlineWidth,
    String? customFontFamily,
    String? customFontFilePath,
  });

  Future<void> setDanmakuGlobalOffset(Duration offset);
}

abstract class WebVideoControllerCapability {
  VideoPlayerController? get controller;
}

T? playerCapability<T>(Object delegate) =>
    delegate is T ? delegate as T : null;
