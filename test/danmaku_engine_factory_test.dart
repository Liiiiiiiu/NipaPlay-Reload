import 'package:flutter_test/flutter_test.dart';
import 'package:nipaplay/danmaku_abstraction/danmaku_engine_factory.dart';
import 'package:nipaplay/danmaku_abstraction/danmaku_kernel_factory.dart';

void main() {
  test('DanmakuEngineFactory 为每种内核创建 Adapter', () {
    for (final kind in DanmakuRenderEngine.values) {
      final engine = DanmakuEngineFactory.create(kind);
      expect(engine.kind, kind);
      expect(engine.displayName, isNotEmpty);
    }
  });
}
