import 'package:nipaplay/media_server/media_server_facade.dart';
import 'package:nipaplay/utils/video_player_state.dart';

/// 串流域 Session：Jellyfin/Emby 路径解析与转码状态。
class StreamingSession {
  StreamingSession(this._owner);

  final VideoPlayerState _owner;

  String? get currentPath => _owner.currentVideoPath;

  bool get isServerStreaming =>
      MediaServerFacade.isServerStreamingPath(currentPath);

  MediaServerKind? get serverKind =>
      MediaServerFacade.kindForPath(currentPath);

  bool get isTranscodeEnabled =>
      MediaServerFacade.isTranscodeEnabledForPath(currentPath);

  String? get itemId => MediaServerFacade.itemIdForPath(currentPath);
}
