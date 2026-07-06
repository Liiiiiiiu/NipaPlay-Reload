import 'package:nipaplay/providers/dandanplay_remote_provider.dart';
import 'package:nipaplay/providers/emby_provider.dart';
import 'package:nipaplay/providers/jellyfin_provider.dart';
import 'package:nipaplay/providers/watch_history_provider.dart';
import 'package:nipaplay/services/scan_service.dart';
import 'package:nipaplay/services/server_history_sync_service.dart';
import 'package:nipaplay/services/web_server_service.dart';

/// 可注入的 Service 集合 Seam。
/// ponytail: 渐进替换 `.instance` 直调；测试时可 override。
class ServiceRegistry {
  ServiceRegistry({
    WebServerService? webServer,
    JellyfinProvider? jellyfinProvider,
    EmbyProvider? embyProvider,
    DandanplayRemoteProvider? dandanplayRemoteProvider,
    WatchHistoryProvider? watchHistoryProvider,
    ScanService? scanService,
    ServerHistorySyncService? serverHistorySyncService,
  })  : webServer = webServer ?? WebServerService(),
        jellyfinProvider = jellyfinProvider ?? JellyfinProvider(),
        embyProvider = embyProvider ?? EmbyProvider(),
        dandanplayRemoteProvider =
            dandanplayRemoteProvider ?? DandanplayRemoteProvider(),
        watchHistoryProvider =
            watchHistoryProvider ?? WatchHistoryProvider(),
        scanService = scanService ?? ScanService(),
        serverHistorySyncService =
            serverHistorySyncService ?? ServerHistorySyncService.instance;

  final WebServerService webServer;
  final JellyfinProvider jellyfinProvider;
  final EmbyProvider embyProvider;
  final DandanplayRemoteProvider dandanplayRemoteProvider;
  final WatchHistoryProvider watchHistoryProvider;
  final ScanService scanService;
  final ServerHistorySyncService serverHistorySyncService;

  static ServiceRegistry? _instance;

  static ServiceRegistry get instance => _instance ??= ServiceRegistry();

  @visibleForTesting
  static void overrideForTesting(ServiceRegistry registry) {
    _instance = registry;
  }

  @visibleForTesting
  static void resetForTesting() {
    _instance = null;
  }
}
