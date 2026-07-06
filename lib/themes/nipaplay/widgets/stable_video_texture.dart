import 'package:flutter/material.dart';
import 'package:nipaplay/player_abstraction/abstract_player.dart';

/// 独立监听 textureId，父级 Consumer 刷新时不重建 Texture，避免 RTSP 播放/录制闪黑屏。
class StableVideoTexture extends StatefulWidget {
  const StableVideoTexture({
    super.key,
    required this.player,
    this.filterQuality = FilterQuality.medium,
  });

  final AbstractPlayer player;
  final FilterQuality filterQuality;

  @override
  State<StableVideoTexture> createState() => _StableVideoTextureState();
}

class _StableVideoTextureState extends State<StableVideoTexture> {
  int? _textureId;
  AbstractPlayer? _listenedPlayer;
  VoidCallback? _listener;

  @override
  void initState() {
    super.initState();
    _attachPlayer(widget.player);
  }

  @override
  void didUpdateWidget(covariant StableVideoTexture oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.player != widget.player) {
      _detachPlayer();
      _attachPlayer(widget.player);
    }
  }

  void _attachPlayer(AbstractPlayer player) {
    _listenedPlayer = player;
    _syncTextureId(player.textureId.value, allowClear: false);
    _listener = () => _syncTextureId(player.textureId.value, allowClear: false);
    player.textureId.addListener(_listener!);
  }

  void _detachPlayer() {
    final listener = _listener;
    final player = _listenedPlayer;
    if (listener != null && player != null) {
      player.textureId.removeListener(listener);
    }
    _listener = null;
    _listenedPlayer = null;
  }

  void _syncTextureId(int? next, {required bool allowClear}) {
    if (next != null && next >= 0) {
      if (next == _textureId || !mounted) {
        return;
      }
      setState(() => _textureId = next);
      return;
    }
    if (allowClear && mounted && _textureId != null) {
      setState(() => _textureId = null);
    }
  }

  @override
  void dispose() {
    _detachPlayer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textureId = _textureId;
    if (textureId == null) {
      return const ColoredBox(color: Colors.black);
    }
    return RepaintBoundary(
      child: textureId == null
          ? const ColoredBox(color: Colors.black)
          : Texture(
              key: ValueKey<int>(textureId),
              textureId: textureId,
              filterQuality: widget.filterQuality,
            ),
    );
  }
}
