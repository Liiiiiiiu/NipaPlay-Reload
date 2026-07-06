import 'dart:ui' show Rect;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nipaplay/player_abstraction/player_capabilities.dart';

class _FakeSurface implements PlatformVideoSurfaceCapability {
  @override
  bool get prefersPlatformVideoSurface => true;

  @override
  bool get usesWindowOverlayVideoSurface => false;

  @override
  Future<void> attachPlatformVideoSurface({
    required int viewHandle,
    int? windowHandle,
    int? platformViewId,
  }) async {}

  @override
  Future<void> detachPlatformVideoSurface({int? platformViewId}) async {}

  @override
  Widget? buildPlatformVideoSurface({
    String? debugLabel,
    ValueChanged<int?>? onPlatformViewIdChanged,
    ValueChanged<Rect?>? onFrameRectChanged,
  }) =>
      null;
}

void main() {
  test('playerCapability 识别已实现的 Adapter', () {
    final fake = _FakeSurface();
    expect(
      playerCapability<PlatformVideoSurfaceCapability>(fake)?.prefersPlatformVideoSurface,
      isTrue,
    );
    expect(playerCapability<NativeDanmakuCapability>(fake), isNull);
  });
}
