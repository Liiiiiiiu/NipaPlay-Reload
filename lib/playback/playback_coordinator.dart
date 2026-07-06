import 'package:nipaplay/playback/danmaku_session.dart';
import 'package:nipaplay/playback/streaming_session.dart';
import 'package:nipaplay/playback/subtitle_session.dart';
import 'package:nipaplay/utils/video_player_state.dart';

/// 播放域编排 Module：持有各 Session，对外窄 Interface。
/// ponytail: VideoPlayerState 仍是主 Implementation，Coordinator 是迁移 Seam。
class PlaybackCoordinator {
  PlaybackCoordinator(this._owner);

  final VideoPlayerState _owner;

  late final SubtitleSession subtitle = SubtitleSession(_owner);
  late final DanmakuSession danmaku = DanmakuSession(_owner);
  late final StreamingSession streaming = StreamingSession(_owner);

  bool get hasVideo => _owner.hasVideo;

  String? get currentVideoPath => _owner.currentVideoPath;

  Duration get position => _owner.position;

  Duration get duration => _owner.duration;

  double get progress => _owner.progress;
}
