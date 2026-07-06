part of video_player_state;

/// DanmakuSessionHost 桥接：把合并结果推送到渲染层。
extension VideoPlayerStateDanmakuHostBridge on VideoPlayerState {
  Map<String, dynamic> prepareDanmakuForDisplayHost(
    Map<String, dynamic> item,
  ) =>
      _prepareDanmakuForDisplay(item);

  void requestSpoilerAnalysisHost(List<Map<String, dynamic>> mergedList) {
    _maybeStartSpoilerDanmakuAnalysis(mergedList);
  }

  void publishMergedDanmakuHost({
    required List<Map<String, dynamic>> filteredList,
    required int mergedTotal,
  }) {
    if (_erikaNativeDanmaku) {
      _syncErikaDanmakuConfig();
      unawaited(player.loadNativeDanmaku(filteredList));
      danmakuController?.clearDanmaku();
    } else {
      danmakuController?.clearDanmaku();
      danmakuController?.loadDanmaku(filteredList);
    }

    _danmakuOverlayKey =
        'danmaku_${DateTime.now().millisecondsSinceEpoch}';

    debugPrint(
      '弹幕轨道合并及过滤完成，显示${filteredList.length}条，总计$mergedTotal条',
    );
    _notifyListeners();
  }
}
