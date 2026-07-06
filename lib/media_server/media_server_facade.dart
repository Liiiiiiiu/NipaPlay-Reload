import 'package:nipaplay/services/emby_service.dart';
import 'package:nipaplay/services/jellyfin_service.dart';
import 'package:nipaplay/services/media_server_service_base.dart';

enum MediaServerKind { jellyfin, emby }

/// 统一 Jellyfin / Emby 访问 Seam。
class MediaServerFacade {
  MediaServerFacade._();

  static const jellyfinPrefix = 'jellyfin://';
  static const embyPrefix = 'emby://';

  static MediaServerKind? kindForPath(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith(jellyfinPrefix)) return MediaServerKind.jellyfin;
    if (path.startsWith(embyPrefix)) return MediaServerKind.emby;
    return null;
  }

  static bool isServerStreamingPath(String? path) => kindForPath(path) != null;

  static String? itemIdForPath(String? path) {
    final kind = kindForPath(path);
    if (kind == null || path == null) return null;
    switch (kind) {
      case MediaServerKind.jellyfin:
        return path.replaceFirst(jellyfinPrefix, '');
      case MediaServerKind.emby:
        return path.replaceFirst(embyPrefix, '');
    }
  }

  static MediaServerServiceBase? serviceForPath(String? path) {
    switch (kindForPath(path)) {
      case MediaServerKind.jellyfin:
        return JellyfinService.instance;
      case MediaServerKind.emby:
        return EmbyService.instance;
      case null:
        return null;
    }
  }

  static MediaServerServiceBase serviceForKind(MediaServerKind kind) {
    switch (kind) {
      case MediaServerKind.jellyfin:
        return JellyfinService.instance;
      case MediaServerKind.emby:
        return EmbyService.instance;
    }
  }

  static bool isTranscodeEnabledForPath(String? path) {
    switch (kindForPath(path)) {
      case MediaServerKind.jellyfin:
        return JellyfinService.instance.isTranscodeEnabled;
      case MediaServerKind.emby:
        return EmbyService.instance.isTranscodeEnabled;
      case null:
        return true;
    }
  }
}
