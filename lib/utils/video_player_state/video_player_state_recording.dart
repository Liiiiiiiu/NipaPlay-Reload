part of video_player_state;

extension VideoPlayerStateRecording on VideoPlayerState {
  bool get isStreamRecording => _isStreamRecording;

  String? get streamRecordingOutputPath => _streamRecordingOutputPath;

  bool get supportsStreamRecording {
    if (kIsWeb || !hasVideo) return false;
    return player.supportsStreamRecording;
  }

  Future<String?> startStreamRecording() async {
    if (kIsWeb || !hasVideo || _isStreamRecording) return null;
    if (!player.supportsStreamRecording) return null;
    if (player.state != PlaybackState.playing) {
      debugPrint('录制: 请先开始播放再录制');
      return null;
    }

    try {
      final filePath = await _resolveRecordingOutputPath();
      final started = await player.startStreamRecording(filePath);
      if (!started) return null;

      _isStreamRecording = true;
      _streamRecordingOutputPath = filePath;
      _notifyListeners();
      debugPrint('录制已开始: $filePath (源: $_currentVideoPath)');
      return filePath;
    } catch (e) {
      debugPrint('开始录制失败: $e');
      return null;
    }
  }

  Future<String?> stopStreamRecording() async {
    if (!_isStreamRecording) return null;

    final savedPath = _streamRecordingOutputPath;
    try {
      await player.stopStreamRecording();
    } catch (e) {
      debugPrint('停止录制失败: $e');
    } finally {
      _isStreamRecording = false;
      _streamRecordingOutputPath = null;
      _notifyListeners();
    }
    return savedPath;
  }

  Future<String?> toggleStreamRecording() async {
    if (_isStreamRecording) {
      return stopStreamRecording();
    }
    return startStreamRecording();
  }

  Future<void> _stopStreamRecordingIfNeeded() async {
    if (!_isStreamRecording) return;
    await stopStreamRecording();
  }

  void requestRecordStreamWhenPlaying() {
    _recordStreamWhenPlaying = true;
  }

  Future<void> tryStartPendingStreamRecording() async {
    if (!_recordStreamWhenPlaying || _isStreamRecording) return;
    _recordStreamWhenPlaying = false;
    if (!supportsStreamRecording) return;
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!hasVideo || player.state != PlaybackState.playing) return;
    await startStreamRecording();
  }

  Future<String> _resolveRecordingOutputPath() async {
    final directoryPath = await _resolveRecordingSaveDirectoryPath();
    final fileName = _buildRecordingFileName();
    return File(p.join(directoryPath, fileName)).absolute.path;
  }

  Future<String> _resolveRecordingSaveDirectoryPath() async {
    final source = (_currentVideoPath ?? '').trim();
    if (MediaSourceUtils.isLocalFilesystemPath(source)) {
      final local = File(source);
      if (await local.exists()) {
        return local.parent.absolute.path;
      }
      final parent = p.dirname(source);
      if (parent.isNotEmpty && parent != '.') {
        final dir = Directory(parent);
        if (await dir.exists()) {
          return dir.absolute.path;
        }
      }
    }

    String path = (_screenshotSaveDirectory ?? '').trim();
    if (path.isEmpty) {
      path = (await _getDefaultScreenshotSaveDirectory()).path;
    }

    if (Platform.isMacOS) {
      final resolved = await SecurityBookmarkService.resolveBookmark(path);
      if (resolved != null && resolved.isNotEmpty) {
        path = resolved;
      }
    }

    final directory = Directory(path);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory.path;
  }

  String _buildRecordingFileName() {
    final titleParts = <String>[
      if ((animeTitle ?? '').trim().isNotEmpty) animeTitle!.trim(),
      if ((episodeTitle ?? '').trim().isNotEmpty) episodeTitle!.trim(),
    ];

    String baseName;
    if (titleParts.isNotEmpty) {
      baseName = titleParts.join(' - ');
    } else if (MediaSourceUtils.isNetworkStreamUrl(_currentVideoPath)) {
      baseName = MediaSourceUtils.recordingBaseNameFromStreamUrl(
        _currentVideoPath!,
      );
    } else if ((_currentVideoPath ?? '').trim().isNotEmpty) {
      baseName = p.basenameWithoutExtension(_currentVideoPath!);
    } else {
      baseName = 'recording';
    }

    baseName = _sanitizeRecordingFileName(baseName);
    final timestamp = _formatRecordingTimestamp(DateTime.now());
    final ext = _recordingContainerExtension();
    return '${baseName}_$timestamp$ext';
  }

  String _recordingContainerExtension() {
    final source = (_currentVideoPath ?? '').trim();
    if (MediaSourceUtils.isNetworkStreamUrl(source)) {
      final pathExt = p.extension(Uri.parse(source).path).toLowerCase();
      if (pathExt == '.mp4' || pathExt == '.mkv' || pathExt == '.webm') {
        return pathExt;
      }
      if (source.contains('.m3u8')) return '.mkv';
      return '.mkv';
    }
    if (MediaSourceUtils.isLocalFilesystemPath(source)) {
      final sourceExt = p.extension(source).toLowerCase();
      if (sourceExt == '.mp4' || sourceExt == '.mkv' || sourceExt == '.webm') {
        return sourceExt;
      }
    }
    return '.mkv';
  }

  String _formatRecordingTimestamp(DateTime time) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${time.year}${twoDigits(time.month)}${twoDigits(time.day)}_'
        '${twoDigits(time.hour)}${twoDigits(time.minute)}${twoDigits(time.second)}';
  }

  String _sanitizeRecordingFileName(String input) {
    final sanitized = input
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (sanitized.isEmpty) return 'recording';
    const maxLength = 80;
    return sanitized.length > maxLength
        ? sanitized.substring(0, maxLength)
        : sanitized;
  }
}
