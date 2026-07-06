import 'dart:convert';
import 'dart:io' as io;

import 'package:file_selector/file_selector.dart';
import 'package:nipaplay/player_menu/player_menu_pane_controllers.dart';
import 'package:nipaplay/themes/cupertino/cupertino_imports.dart';

import 'package:nipaplay/services/manual_danmaku_matcher.dart';
import 'package:nipaplay/themes/cupertino/widgets/cupertino_bottom_sheet.dart';
import 'package:nipaplay/themes/cupertino/widgets/player_menu/cupertino_pane_back_button.dart';
import 'package:nipaplay/themes/cupertino/widgets/player_menu/cupertino_player_slider.dart';
import 'package:nipaplay/themes/nipaplay/widgets/blur_snackbar.dart';
import 'package:nipaplay/utils/danmaku_history_sync.dart';
import 'package:nipaplay/danmaku_abstraction/danmaku_kernel_factory.dart';
import 'package:nipaplay/utils/video_player_state.dart';
import 'package:path/path.dart' as p;

enum _DanmakuExportFormat { json, xml }

class CupertinoDanmakuSettingsPane extends StatefulWidget {
  const CupertinoDanmakuSettingsPane({
    super.key,
    required this.videoState,
    required this.onBack,
  });

  final VideoPlayerState videoState;
  final VoidCallback onBack;

  @override
  State<CupertinoDanmakuSettingsPane> createState() =>
      _CupertinoDanmakuSettingsPaneState();
}

class _CupertinoDanmakuSettingsPaneState
    extends State<CupertinoDanmakuSettingsPane> {
  final TextEditingController _blockWordController = TextEditingController();
  String? _blockWordError;
  bool _isSavingDanmaku = false;
  late final DanmakuSettingsPaneController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        DanmakuSettingsPaneController(videoState: widget.videoState);
  }

  @override
  void dispose() {
    _controller.dispose();
    _blockWordController.dispose();
    super.dispose();
  }

  void _addBlockWord() {
    final word = _blockWordController.text.trim();
    if (word.isEmpty) {
      setState(() => _blockWordError = '屏蔽词不能为空');
      return;
    }

    if (_controller.blockWords.contains(word)) {
      setState(() => _blockWordError = '该屏蔽词已存在');
      return;
    }

    _controller.addBlockWord(word);
    setState(() {
      _blockWordController.clear();
      _blockWordError = null;
    });
  }

  Future<void> _handleManualMatch() async {
    final initialVideoPath = _controller.currentVideoPath;
    final String? initialSearchKeyword = initialVideoPath == null
        ? null
        : (initialVideoPath.startsWith('jellyfin://') ||
                initialVideoPath.startsWith('emby://'))
            ? (_controller.animeTitle?.trim().isNotEmpty == true
                ? _controller.animeTitle!.trim()
                : null)
            : p.basenameWithoutExtension(initialVideoPath);
    final result = await ManualDanmakuMatcher.instance.showManualMatchDialog(
      context,
      initialVideoTitle: initialSearchKeyword,
    );
    if (result == null) return;

    if (_controller.isDisposed ||
        _controller.currentVideoPath != initialVideoPath) {
      debugPrint('视频已切换或播放器已销毁，取消加载弹幕');
      return;
    }

    final episodeId = result['episodeId']?.toString() ?? '';
    final animeId = result['animeId']?.toString() ?? '';

    if (episodeId.isEmpty || animeId.isEmpty) {
      if (mounted) {
        BlurSnackBar.show(context, '未选择有效的弹幕记录');
      }
      return;
    }

    try {
      final currentPath = _controller.currentVideoPath;
      if (currentPath != null) {
        await DanmakuHistorySync.updateHistoryWithDanmakuInfo(
          videoPath: currentPath,
          episodeId: episodeId,
          animeId: animeId,
          animeTitle: result['animeTitle']?.toString(),
          episodeTitle: result['episodeTitle']?.toString(),
        );
        _controller.setAnimeTitle(result['animeTitle']?.toString() ?? '');
        _controller.setEpisodeTitle(result['episodeTitle']?.toString() ?? '');
      }
    } catch (_) {}

    _controller.loadDanmaku(episodeId, animeId);
    if (mounted) {
      BlurSnackBar.show(context, '已开始加载弹幕');
    }
  }

  Future<void> _saveDanmaku(_DanmakuExportFormat format) async {
    if (_isSavingDanmaku) return;

    final exportList = _controller.collectForExport();
    if (exportList.isEmpty) {
      _showMessage('当前没有可保存的弹幕');
      return;
    }

    setState(() => _isSavingDanmaku = true);
    try {
      final extension = format == _DanmakuExportFormat.xml ? 'xml' : 'json';
      final fileName =
          _buildDanmakuExportFileName(_controller, extension);
      final savePath = await getSaveLocation(
        suggestedName: fileName,
        acceptedTypeGroups: [
          XTypeGroup(
            label: extension.toUpperCase(),
            extensions: [extension],
          ),
        ],
      );

      if (savePath == null) return;

      final content = format == _DanmakuExportFormat.xml
          ? _controller.buildXmlExport(exportList)
          : _controller.buildJsonExport(exportList);
      final file = io.File(savePath.path);
      await file.writeAsString(content, encoding: utf8);

      _showMessage('弹幕已保存到: ${savePath.path}');
    } catch (e) {
      _showMessage('保存弹幕失败: $e');
    } finally {
      if (mounted) {
        setState(() => _isSavingDanmaku = false);
      }
    }
  }

  String _buildDanmakuExportFileName(
    DanmakuSettingsPaneController controller,
    String extension,
  ) {
    final title = controller.animeTitle?.trim();
    final fallback = controller.currentVideoPath == null
        ? 'danmaku'
        : p.basenameWithoutExtension(controller.currentVideoPath!);
    final baseName = (title == null || title.isEmpty) ? fallback : title;
    final timestamp = _formatTimestamp(DateTime.now());
    return '${baseName}_danmaku_$timestamp.$extension';
  }

  String _formatTimestamp(DateTime time) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${time.year}'
        '${twoDigits(time.month)}'
        '${twoDigits(time.day)}_'
        '${twoDigits(time.hour)}'
        '${twoDigits(time.minute)}'
        '${twoDigits(time.second)}';
  }

  void _showMessage(String message) {
    if (!mounted) return;
    BlurSnackBar.show(context, message);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return CupertinoBottomSheetContentLayout(
      sliversBuilder: (context, topSpacing) => [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20, topSpacing, 20, 12),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '弹幕设置',
                  style: CupertinoTheme.of(context).textTheme.navTitleTextStyle,
                ),
                const SizedBox(height: 4),
                Text(
                  '控制弹幕开关、透明度、字体大小以及屏蔽词',
                  style: CupertinoTheme.of(context)
                      .textTheme
                      .textStyle
                      .copyWith(
                        fontSize: 13,
                        color:
                            CupertinoColors.secondaryLabel.resolveFrom(context),
                      ),
                ),
              ],
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildListDelegate([
            CupertinoListSection.insetGrouped(
              header: const Text('显示设置'),
              children: [
                _buildSwitchTile(
                  context,
                  title: '显示弹幕',
                  subtitle: '在画面上渲染实时弹幕',
                  value: _controller.visible,
                  onChanged: _controller.setVisible,
                ),
                _buildSwitchTile(
                  context,
                  title: '显示密度曲线',
                  subtitle: '在底部进度条显示弹幕密度',
                  value: widget.videoState.showDanmakuDensityChart,
                  onChanged: widget.videoState.setShowDanmakuDensityChart,
                ),
                _buildSwitchTile(
                  context,
                  title: '随机染色',
                  subtitle: '忽略原始颜色，按预设彩色随机分配',
                  value: widget.videoState.danmakuRandomColorEnabled,
                  onChanged: widget.videoState.setDanmakuRandomColorEnabled,
                ),
                CupertinoListTile(
                  title: const Text('手动匹配弹幕'),
                  subtitle: const Text('选择指定番剧/剧集的弹幕'),
                  trailing: const Icon(CupertinoIcons.right_chevron),
                  onTap: _handleManualMatch,
                ),
              ],
            ),
            CupertinoListSection.insetGrouped(
              header: const Text('保存弹幕'),
              children: [
                CupertinoListTile(
                  title: const Text('保存为 JSON'),
                  subtitle: const Text('通用格式，便于再次导入'),
                  trailing: const Icon(CupertinoIcons.right_chevron),
                  onTap: () => _saveDanmaku(_DanmakuExportFormat.json),
                ),
                CupertinoListTile(
                  title: const Text('保存为 XML'),
                  subtitle: const Text('Bilibili XML 格式'),
                  trailing: const Icon(CupertinoIcons.right_chevron),
                  onTap: () => _saveDanmaku(_DanmakuExportFormat.xml),
                ),
              ],
            ),
            CupertinoListSection.insetGrouped(
              header: const Text('弹幕样式'),
              children: [
                _buildSliderTile(
                  context,
                  title: '透明度',
                  description:
                      '${(_controller.opacity * 100).round()}%',
                  value: _controller.opacity,
                  min: 0.0,
                  max: 1.0,
                  divisions: 20,
                  onChanged: _controller.setOpacity,
                ),
                _buildSliderTile(
                  context,
                  title: '字体大小',
                  description: '${_controller.configuredFontSize.round()}px',
                  value: _controller.configuredFontSize,
                  min: 12.0,
                  max: 36.0,
                  divisions: 24,
                  onChanged: _controller.setFontSize,
                ),
                _buildSliderTile(
                  context,
                  title: '滚动速度',
                  description:
                      '${_controller.speedMultiplier.toStringAsFixed(2)}x',
                  value: _controller.speedMultiplier,
                  min: 0.5,
                  max: 2.0,
                  divisions: 15,
                  onChanged: _controller.setSpeedMultiplier,
                ),
                if (DanmakuKernelFactory.getKernelType() ==
                    DanmakuRenderEngine.dfmPlus)
                  _buildSliderTile(
                    context,
                    title: '轨道间距',
                    description:
                        '${(widget.videoState.danmakuDfmPlusTrackGap * 100).round()}%',
                    value: widget.videoState.danmakuDfmPlusTrackGap,
                    min: 0.0,
                    max: 0.5,
                    divisions: 50,
                    onChanged: widget.videoState.setDanmakuDfmPlusTrackGap,
                  ),
              ],
            ),
            CupertinoListSection.insetGrouped(
              header: const Text('屏蔽词管理'),
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CupertinoTextField(
                        controller: _blockWordController,
                        placeholder: '输入要屏蔽的词语',
                        onSubmitted: (_) => _addBlockWord(),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: CupertinoButton(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          onPressed: _addBlockWord,
                          child: const Text('添加'),
                        ),
                      ),
                      if (_blockWordError != null)
                        Text(
                          _blockWordError!,
                          style: TextStyle(
                            fontSize: 12,
                            color:
                                CupertinoColors.systemRed.resolveFrom(context),
                          ),
                        ),
                      const SizedBox(height: 12),
                      _buildBlockWordWrap(context),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ]),
        ),
        SliverToBoxAdapter(
          child: CupertinoPaneBackButton(onPressed: widget.onBack),
        ),
      ],
    );
      },
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return CupertinoListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: CupertinoSwitch(
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildSliderTile(
    BuildContext context, {
    required String title,
    required String description,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    final double safeValue = value.clamp(min, max);
    final textTheme = CupertinoTheme.of(context).textTheme.textStyle;
    final valueStyle = textTheme.copyWith(
      fontSize: 13,
      color: CupertinoColors.secondaryLabel.resolveFrom(context),
    );

    return CupertinoListTile(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 16),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: textTheme.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              Text(description, style: valueStyle),
            ],
          ),
          const SizedBox(height: 12),
          CupertinoPlayerSlider(
            value: safeValue,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildBlockWordWrap(BuildContext context) {
    if (_controller.blockWords.isEmpty) {
      return Text(
        '尚未添加屏蔽词',
        style: CupertinoTheme.of(context).textTheme.textStyle.copyWith(
              fontSize: 13,
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _controller.blockWords.map((word) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: CupertinoColors.systemGrey6
                .resolveFrom(context)
                .withOpacity(0.8),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_getDisplayText(word)),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _controller.removeBlockWord(word),
                child: const Icon(
                  CupertinoIcons.clear_circled_solid,
                  size: 18,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  bool _isRegexRule(String word) {
    if (!word.contains('/')) return false;
    final parts = word.split('/');
    return parts.length >= 3 && parts.first.isNotEmpty && parts.last.isEmpty;
  }

  String _getDisplayText(String word) {
    if (_isRegexRule(word)) {
      final firstSlash = word.indexOf('/');
      final name = word.substring(0, firstSlash);
      return '规则：$name';
    }
    return word;
  }
}
