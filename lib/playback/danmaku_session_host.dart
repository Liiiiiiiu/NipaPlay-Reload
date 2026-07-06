/// 弹幕 Session 向 [VideoPlayerState] 索取的窄 Host 面。
/// ponytail: 先抽合并/导出/屏蔽词，loadDanmaku 仍留在 VPS extension。
abstract class DanmakuSessionHost {
  bool shouldBlockDanmaku(Map<String, dynamic> danmaku);

  Map<String, dynamic> prepareDanmakuForDisplay(Map<String, dynamic> item);

  void requestSpoilerAnalysis(List<Map<String, dynamic>> mergedList);

  void publishMergedDanmaku({
    required List<Map<String, dynamic>> filteredList,
    required int mergedTotal,
  });

  void notifyDanmakuListeners();

  dynamic get danmakuController;
}
