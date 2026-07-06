import 'package:nipaplay/danmaku_abstraction/danmaku_engine.dart';
import 'package:nipaplay/danmaku_abstraction/danmaku_kernel_factory.dart';

/// 创建当前选中的 [DanmakuEngine] Adapter。
class DanmakuEngineFactory {
  DanmakuEngineFactory._();

  static final Map<DanmakuRenderEngine, DanmakuEngine Function()> _builders = {
    DanmakuRenderEngine.cpu: () => CpuDanmakuEngine(),
    DanmakuRenderEngine.gpu: () => GpuDanmakuEngine(),
    DanmakuRenderEngine.canvas: () => CanvasDanmakuEngine(),
    DanmakuRenderEngine.nipaplayNext: () => NipaplayNextDanmakuEngine(),
    DanmakuRenderEngine.next2: () => Next2DanmakuEngine(),
    DanmakuRenderEngine.dfmPlus: () => DfmPlusDanmakuEngine(),
  };

  static DanmakuEngine get currentEngine =>
      create(DanmakuKernelFactory.getKernelType());

  static DanmakuEngine create(DanmakuRenderEngine kind) {
    final builder = _builders[kind] ?? _builders[DanmakuRenderEngine.nipaplayNext];
    return builder!();
  }
}
