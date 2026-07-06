import 'package:nipaplay/danmaku_abstraction/danmaku_kernel_factory.dart';

/// 弹幕渲染 Engine 的 Adapter Interface。
abstract class DanmakuEngine {
  DanmakuRenderEngine get kind;

  String get displayName;

  /// 是否由 Flutter overlay 绘制（false = 原生/平台层合成）
  bool get usesFlutterOverlay;
}

class CpuDanmakuEngine implements DanmakuEngine {
  @override
  DanmakuRenderEngine get kind => DanmakuRenderEngine.cpu;

  @override
  String get displayName => 'CPU';

  @override
  bool get usesFlutterOverlay => true;
}

class GpuDanmakuEngine implements DanmakuEngine {
  @override
  DanmakuRenderEngine get kind => DanmakuRenderEngine.gpu;

  @override
  String get displayName => 'GPU';

  @override
  bool get usesFlutterOverlay => true;
}

class CanvasDanmakuEngine implements DanmakuEngine {
  @override
  DanmakuRenderEngine get kind => DanmakuRenderEngine.canvas;

  @override
  String get displayName => 'Canvas';

  @override
  bool get usesFlutterOverlay => true;
}

class NipaplayNextDanmakuEngine implements DanmakuEngine {
  @override
  DanmakuRenderEngine get kind => DanmakuRenderEngine.nipaplayNext;

  @override
  String get displayName => DanmakuKernelFactory.nipaplayNextDisplayName;

  @override
  bool get usesFlutterOverlay => true;
}

class Next2DanmakuEngine implements DanmakuEngine {
  @override
  DanmakuRenderEngine get kind => DanmakuRenderEngine.next2;

  @override
  String get displayName => 'NipaPlay Next2';

  @override
  bool get usesFlutterOverlay => false;
}

class DfmPlusDanmakuEngine implements DanmakuEngine {
  @override
  DanmakuRenderEngine get kind => DanmakuRenderEngine.dfmPlus;

  @override
  String get displayName => 'DFM+';

  @override
  bool get usesFlutterOverlay => false;
}
