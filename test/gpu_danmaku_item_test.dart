import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nipaplay/danmaku_gpu/lib/gpu_danmaku_item.dart';
import 'package:nipaplay/danmaku_abstraction/danmaku_content_item.dart';

void main() {
  test('GPUDanmakuItem 使用视频时间轴而非 createdAt', () {
    final item = GPUDanmakuItem(
      text: 'test',
      color: Colors.white,
      type: DanmakuItemType.scroll,
      timeOffset: 5000,
      createdAt: 999999,
    );

    expect(item.shouldShow(4000), isFalse);
    expect(item.shouldShow(5000), isTrue);
    expect(item.getElapsedTime(8000), 3000);
    expect(item.isExpired(8000, 2000), isFalse);
    expect(item.isExpired(8000, 2500), isTrue);
  });
}
