import 'package:flutter_test/flutter_test.dart';
import 'package:nipaplay/danmaku_abstraction/danmaku_engine_factory.dart';
import 'package:nipaplay/danmaku_abstraction/danmaku_kernel_factory.dart';

void main() {
  test('DanmakuSession 经 EngineFactory 暴露当前内核', () {
    final engine = DanmakuEngineFactory.create(
      DanmakuKernelFactory.getKernelType(),
    );
    expect(engine.displayName, isNotEmpty);
    expect(engine.usesFlutterOverlay, isA<bool>());
  });
}
