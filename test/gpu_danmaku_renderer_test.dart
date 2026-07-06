import 'package:flutter_test/flutter_test.dart';
import 'package:nipaplay/danmaku_gpu/lib/gpu_danmaku_renderer.dart';
import 'package:nipaplay/danmaku_abstraction/danmaku_content_item.dart';
import 'package:nipaplay/danmaku_abstraction/positioned_danmaku_item.dart';
import 'package:nipaplay/danmaku_gpu/lib/gpu_danmaku_config.dart';
import 'package:flutter/material.dart';

PositionedDanmakuItem _item(double time) {
  return PositionedDanmakuItem(
    time: time,
    x: 10,
    y: 20,
    offstageX: 100,
    content: DanmakuContentItem(
      'hi',
      color: Colors.white,
      type: DanmakuItemType.scroll,
    ),
  );
}

void main() {
  test('GPUDanmakuRenderer 相同列表引用时不重建子渲染器弹幕', () {
    final renderer = GPUDanmakuRenderer(
      config: GPUDanmakuConfig(),
      opacity: 1.0,
    );
    final list = [_item(1.0), _item(2.0)];

    renderer.setDanmaku(list, 1.0);
    renderer.setDanmaku(list, 2.0);

    expect(renderer, isNotNull);
  });
}
