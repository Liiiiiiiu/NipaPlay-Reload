import 'package:flutter/material.dart';
import 'package:nipaplay/utils/video_player_state.dart';
import 'package:provider/provider.dart';

class MinimalProgressBar extends StatelessWidget {
  const MinimalProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    final videoState = context.read<VideoPlayerState>();
    return Selector<VideoPlayerState, (bool, Color)>(
      selector: (_, state) => (
        state.hasVideo && state.minimalProgressBarEnabled,
        state.minimalProgressBarColor,
      ),
      builder: (context, data, _) {
        final (visible, color) = data;
        if (!visible) return const SizedBox.shrink();

        return ValueListenableBuilder<double>(
          valueListenable: videoState.playbackProgress,
          builder: (context, progress, __) {
            final safeProgress =
                progress.isNaN || !progress.isFinite ? 0.0 : progress.clamp(0.0, 1.0);
            return Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SizedBox(
                height: 2,
                child: FractionallySizedBox(
                  widthFactor: safeProgress,
                  alignment: Alignment.centerLeft,
                  child: Container(
                    height: 2,
                    color: color,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
