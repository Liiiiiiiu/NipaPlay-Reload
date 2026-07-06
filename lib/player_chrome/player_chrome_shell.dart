import 'package:flutter/material.dart';
import 'package:nipaplay/utils/video_player_state.dart';
import 'package:provider/provider.dart';

/// 主题无关的播放页骨架：生命周期、手势区、overlay 槽位。
class PlayerChromeShell extends StatelessWidget {
  const PlayerChromeShell({
    super.key,
    required this.videoState,
    required this.videoLayer,
    this.controlsOverlay,
    this.topOverlay,
    this.sideOverlay,
    this.bottomOverlay,
    this.floatingIndicators,
  });

  final VideoPlayerState videoState;
  final Widget videoLayer;
  final Widget? controlsOverlay;
  final Widget? topOverlay;
  final Widget? sideOverlay;
  final Widget? bottomOverlay;
  final Widget? floatingIndicators;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<VideoPlayerState>.value(
      value: videoState,
      child: Stack(
        fit: StackFit.expand,
        children: [
          videoLayer,
          if (controlsOverlay != null) controlsOverlay!,
          if (topOverlay != null) topOverlay!,
          if (sideOverlay != null) sideOverlay!,
          if (bottomOverlay != null) bottomOverlay!,
          if (floatingIndicators != null) floatingIndicators!,
        ],
      ),
    );
  }
}
