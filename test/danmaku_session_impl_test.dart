import 'package:flutter_test/flutter_test.dart';
import 'package:nipaplay/playback/danmaku_session_host.dart';
import 'package:nipaplay/playback/danmaku_session_impl.dart';

class _FakeHost implements DanmakuSessionHost {
  bool blocked = false;
  int publishCount = 0;

  @override
  dynamic get danmakuController => null;

  @override
  void notifyDanmakuListeners() {}

  @override
  Map<String, dynamic> prepareDanmakuForDisplay(Map<String, dynamic> item) =>
      item;

  @override
  void publishMergedDanmaku({
    required List<Map<String, dynamic>> filteredList,
    required int mergedTotal,
  }) {
    publishCount++;
  }

  @override
  void requestSpoilerAnalysis(List<Map<String, dynamic>> mergedList) {}

  @override
  bool shouldBlockDanmaku(Map<String, dynamic> danmaku) => blocked;
}

void main() {
  test('DanmakuSessionImpl 合并启用轨道', () {
    final host = _FakeHost();
    final impl = DanmakuSessionImpl(host);

    impl.tracks['a'] = {
      'danmakuList': [
        {'time': 2.0, 'content': 'b', 'type': 'scroll'},
      ],
    };
    impl.trackEnabled['a'] = true;
    impl.tracks['b'] = {
      'danmakuList': [
        {'time': 1.0, 'content': 'a', 'type': 'scroll'},
      ],
    };
    impl.trackEnabled['b'] = false;

    impl.updateMerged();

    expect(impl.list.length, 1);
    expect(impl.totalCount, 1);
    expect(host.publishCount, 1);
    expect(impl.list.first['content'], 'b');
  });

  test('DanmakuSessionImpl 导出排序', () {
    final impl = DanmakuSessionImpl(_FakeHost());
    impl.tracks['t'] = {
      'danmakuList': [
        {'time': 5, 'content': 'late'},
        {'time': 1, 'content': 'early'},
      ],
    };
    impl.trackEnabled['t'] = true;

    final exported = impl.collectForExport();
    expect(exported.first['content'], 'early');
    expect(exported.last['content'], 'late');
  });
}
