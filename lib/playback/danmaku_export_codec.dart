import 'dart:convert';

import 'package:nipaplay/utils/danmaku_xml_utils.dart';

/// 弹幕 JSON/XML 导出编解码 — 从 video_player_state_danmaku part 物理迁出。
class DanmakuExportCodec {
  DanmakuExportCodec._();

  static String buildJson(List<Map<String, dynamic>> danmakuList) {
    final payload = <String, dynamic>{
      'count': danmakuList.length,
      'comments': danmakuList,
    };
    return json.encode(payload);
  }

  static String buildXml(List<Map<String, dynamic>> danmakuList) {
    final buffer = StringBuffer();
    buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
    buffer.writeln('<i>');

    for (final item in danmakuList) {
      final content = _resolveContent(item);
      if (content.isEmpty) continue;

      final timeValue = resolveTimeValue(item['time'] ?? item['t']);
      final timeText = formatTime(timeValue);
      final typeCode = resolveTypeCode(item);
      final fontSize = resolveFontSize(item);
      final colorCode = parseDanmakuColorToInt(item['color'] ?? item['r']);
      final timestamp = resolveTimestamp(item);
      final escaped = encodeDanmakuXmlText(content);

      buffer.writeln(
        '<d p="$timeText,$typeCode,$fontSize,$colorCode,$timestamp,0,0,0">$escaped</d>',
      );
    }

    buffer.writeln('</i>');
    return buffer.toString();
  }

  static double resolveTimeValue(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static String formatTime(double value) {
    if (value.isNaN || value.isInfinite) return '0';
    final safeValue = value < 0 ? 0.0 : value;
    final text = safeValue.toStringAsFixed(3);
    return text.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  static int resolveTypeCode(Map<String, dynamic> item) {
    final originalType = item['originalType'];
    if (originalType is num) {
      final code = originalType.toInt();
      if (code > 0) return code;
    }

    final typeValue = item['type'] ?? item['y'];
    if (typeValue is num) {
      final code = typeValue.toInt();
      if (code > 0) return code;
    }

    final typeText = typeValue?.toString().toLowerCase();
    switch (typeText) {
      case 'top':
        return 5;
      case 'bottom':
        return 4;
      case 'scroll':
      case 'right':
      default:
        return 1;
    }
  }

  static int resolveFontSize(Map<String, dynamic> item) {
    final sizeValue = item['fontSize'] ?? item['size'] ?? item['fontsize'];
    if (sizeValue is num) return sizeValue.round();
    if (sizeValue is String) {
      final parsed = double.tryParse(sizeValue);
      if (parsed != null) return parsed.round();
    }
    return 25;
  }

  static int resolveTimestamp(Map<String, dynamic> item) {
    final value = item['timestamp'] ?? item['d'];
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static String _resolveContent(Map<String, dynamic> item) {
    final content = item['content'] ?? item['c'];
    if (content == null) return '';
    return content.toString();
  }
}
