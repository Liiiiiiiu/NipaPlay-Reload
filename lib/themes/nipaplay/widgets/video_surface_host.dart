import 'package:flutter/material.dart';
import 'package:nipaplay/player_abstraction/abstract_player.dart';

import 'stable_video_texture.dart';

/// 与弹幕/控制条解耦的常驻视频层：黑底 + 稳定宽高比 + 独立重绘边界。
class VideoSurfaceHost extends StatefulWidget {
  const VideoSurfaceHost({
    super.key,
    required this.player,
    required this.aspectRatio,
    required this.sessionKey,
    this.fullBleed = false,
  });

  final AbstractPlayer player;
  final double aspectRatio;
  final String sessionKey;
  final bool fullBleed;

  @override
  State<VideoSurfaceHost> createState() => _VideoSurfaceHostState();
}

class _VideoSurfaceHostState extends State<VideoSurfaceHost>
    with AutomaticKeepAliveClientMixin {
  double _stableAspectRatio = 16 / 9;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _stableAspectRatio = _normalizeAspectRatio(widget.aspectRatio);
  }

  @override
  void didUpdateWidget(covariant VideoSurfaceHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _normalizeAspectRatio(widget.aspectRatio);
    if ((next - _stableAspectRatio).abs() > 0.02) {
      _stableAspectRatio = next;
    }
  }

  double _normalizeAspectRatio(double value) {
    if (!value.isFinite || value <= 0) {
      return 16 / 9;
    }
    return value.clamp(0.2, 5.0);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final surface = StableVideoTexture(
      key: ValueKey<String>(widget.sessionKey),
      player: widget.player,
    );

    if (widget.fullBleed) {
      return RepaintBoundary(
        child: ColoredBox(
          color: Colors.black,
          child: surface,
        ),
      );
    }

    return RepaintBoundary(
      child: ColoredBox(
        color: Colors.black,
        child: Center(
          child: AspectRatio(
            aspectRatio: _stableAspectRatio,
            child: surface,
          ),
        ),
      ),
    );
  }
}
