import 'package:flutter_test/flutter_test.dart';
import 'package:nipaplay/playback/danmaku_export_codec.dart';

void main() {
  test('DanmakuExportCodec JSON 导出', () {
    final json = DanmakuExportCodec.buildJson([
      {'time': 1.5, 'content': 'hello', 'type': 'scroll'},
    ]);
    expect(json, contains('"count":1'));
    expect(json, contains('hello'));
  });

  test('DanmakuExportCodec XML 导出', () {
    final xml = DanmakuExportCodec.buildXml([
      {
        'time': 12.5,
        'content': 'test',
        'type': 'top',
        'color': 'rgb(255,255,255)',
      },
    ]);
    expect(xml, contains('<?xml'));
    expect(xml, contains('<d p='));
    expect(xml, contains('test'));
  });

  test('DanmakuExportCodec 时间格式化', () {
    expect(DanmakuExportCodec.formatTime(1.5), '1.5');
    expect(DanmakuExportCodec.formatTime(2.0), '2');
  });
}
