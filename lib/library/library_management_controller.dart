import 'package:flutter/foundation.dart';
import 'package:nipaplay/services/scan_service.dart';

enum LibraryManagementSection { local, webdav, smb }

/// 库管理域 Controller — 从 [LibraryManagementTab] 抽出的状态 Module。
class LibraryManagementController extends ChangeNotifier {
  LibraryManagementController({ScanService? scanService})
      : _scanService = scanService;

  ScanService? _scanService;

  LibraryManagementSection section = LibraryManagementSection.local;
  int sortOption = 0;
  String searchQuery = '';

  bool isRemoteScraping = false;
  double? remoteScrapeProgress;
  String remoteScrapeMessage = '';
  int remoteScrapeTotal = 0;
  int remoteScrapeLastProcessed = -1;

  static const List<String> sortOptionLabels = [
    '文件名 (A→Z)',
    '文件名 (Z→A)',
    '修改时间 (旧→新)',
    '修改时间 (新→旧)',
    '文件大小 (小→大)',
    '文件大小 (大→小)',
  ];

  ScanService? get scanService => _scanService;

  bool get isScanning => _scanService?.isScanning ?? false;

  List<String> get scannedFolders => _scanService?.scannedFolders ?? const [];

  String get normalizedSearchQuery => searchQuery.toLowerCase().trim();

  void attachScanService(ScanService service) {
    if (identical(_scanService, service)) return;
    _scanService = service;
    notifyListeners();
  }

  void setSection(LibraryManagementSection value) {
    if (section == value) return;
    section = value;
    notifyListeners();
  }

  void setSortOption(int value) {
    if (sortOption == value) return;
    sortOption = value;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    if (searchQuery == value) return;
    searchQuery = value;
    notifyListeners();
  }

  void updateRemoteScrape({
    bool? active,
    double? progress,
    String? message,
    int? total,
    bool clearProgress = false,
  }) {
    if (active != null) isRemoteScraping = active;
    if (message != null) remoteScrapeMessage = message;
    if (clearProgress) {
      remoteScrapeProgress = null;
    } else if (progress != null) {
      remoteScrapeProgress = progress;
    }
    if (total != null) remoteScrapeTotal = total;
    notifyListeners();
  }

  void updateRemoteScrapeProgress({
    required String sourceLabel,
    required String folderName,
    required int processed,
    required int total,
  }) {
    if (processed == remoteScrapeLastProcessed && total == remoteScrapeTotal) {
      return;
    }
    remoteScrapeLastProcessed = processed;
    remoteScrapeTotal = total;
    final progress =
        total > 0 ? (processed / total).clamp(0.0, 1.0).toDouble() : 0.0;
    updateRemoteScrape(
      message: '$sourceLabel 刮削中：$folderName ($processed/$total)',
      progress: progress,
      total: total,
    );
  }

  void finishRemoteScrape(String message) {
    remoteScrapeLastProcessed = -1;
    remoteScrapeTotal = 0;
    updateRemoteScrape(
      active: false,
      message: message,
      clearProgress: true,
    );
  }

  void attachScanServiceListener(VoidCallback listener) {
    _scanService?.addListener(listener);
  }

  void detachScanServiceListener(VoidCallback listener) {
    _scanService?.removeListener(listener);
  }

  final Set<String> expandedLocalFolders = {};
  final Set<String> loadingLocalFolders = {};
  final Set<String> expandedWebdavFolders = {};
  final Set<String> loadingWebdavFolders = {};
  final Set<String> expandedSmbFolders = {};
  final Set<String> loadingSmbFolders = {};

  String? largeScreenSelectedLocalFolder;
  String? largeScreenSelectedWebdavConnectionName;
  String? largeScreenSelectedSmbConnectionName;

  bool isLocalFolderExpanded(String path) => expandedLocalFolders.contains(path);

  bool isLocalFolderLoading(String path) => loadingLocalFolders.contains(path);

  void setLocalFolderExpanded(String path, bool expanded) {
    final changed = expanded
        ? expandedLocalFolders.add(path)
        : expandedLocalFolders.remove(path);
    if (changed) notifyListeners();
  }

  void setLocalFolderLoading(String path, bool loading) {
    final changed = loading
        ? loadingLocalFolders.add(path)
        : loadingLocalFolders.remove(path);
    if (changed) notifyListeners();
  }

  bool isWebdavFolderExpanded(String path) =>
      expandedWebdavFolders.contains(path);

  bool isWebdavFolderLoading(String path) => loadingWebdavFolders.contains(path);

  void setWebdavFolderExpanded(String path, bool expanded) {
    final changed = expanded
        ? expandedWebdavFolders.add(path)
        : expandedWebdavFolders.remove(path);
    if (changed) notifyListeners();
  }

  void setWebdavFolderLoading(String path, bool loading) {
    final changed = loading
        ? loadingWebdavFolders.add(path)
        : loadingWebdavFolders.remove(path);
    if (changed) notifyListeners();
  }

  bool isSmbFolderExpanded(String path) => expandedSmbFolders.contains(path);

  bool isSmbFolderLoading(String path) => loadingSmbFolders.contains(path);

  void setSmbFolderExpanded(String path, bool expanded) {
    final changed = expanded
        ? expandedSmbFolders.add(path)
        : expandedSmbFolders.remove(path);
    if (changed) notifyListeners();
  }

  void setSmbFolderLoading(String path, bool loading) {
    final changed =
        loading ? loadingSmbFolders.add(path) : loadingSmbFolders.remove(path);
    if (changed) notifyListeners();
  }

  void selectLargeScreenLocalFolder(String folderPath) {
    if (largeScreenSelectedLocalFolder == folderPath) return;
    largeScreenSelectedLocalFolder = folderPath;
    notifyListeners();
  }

  void selectLargeScreenWebdavConnection(String connectionName) {
    if (largeScreenSelectedWebdavConnectionName == connectionName) return;
    largeScreenSelectedWebdavConnectionName = connectionName;
    notifyListeners();
  }

  void selectLargeScreenSmbConnection(String connectionName) {
    if (largeScreenSelectedSmbConnectionName == connectionName) return;
    largeScreenSelectedSmbConnectionName = connectionName;
    notifyListeners();
  }
}
