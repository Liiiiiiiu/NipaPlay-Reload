#!/usr/bin/env bash
# ponytail: 无 UI 后台录 RTSP，不碰 Flutter Texture，零闪屏
set -euo pipefail

RTSP_URL="${1:-}"
OUT_DIR="${2:-${NIPAPLAY_RECORD_DIR:-$HOME/Videos/nipaplay-recordings}}"
DURATION="${3:-}" # 可选秒数，空=一直录

if [[ -z "$RTSP_URL" ]]; then
  echo "用法: $0 <rtsp-url> [输出目录] [时长秒数]" >&2
  exit 1
fi

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "未找到 ffmpeg，请先安装" >&2
  exit 1
fi

mkdir -p "$OUT_DIR"
STAMP="$(date +%Y%m%d_%H%M%S)"
BASE="$(basename "${RTSP_URL%%\?*}" | tr '/:@' '____')"
OUT_FILE="$OUT_DIR/${BASE}_${STAMP}.mkv"
LOG_FILE="$OUT_FILE.log"
PID_FILE="$OUT_FILE.pid"

FFMPEG_ARGS=(
  -hide_banner
  -loglevel warning
  -rtsp_transport tcp
  -i "$RTSP_URL"
  -c copy
  -f matroska
  -y
)
if [[ -n "$DURATION" ]]; then
  FFMPEG_ARGS=(-t "$DURATION" "${FFMPEG_ARGS[@]}")
fi
FFMPEG_ARGS+=("$OUT_FILE")

nohup ffmpeg "${FFMPEG_ARGS[@]}" >"$LOG_FILE" 2>&1 &
echo $! >"$PID_FILE"

echo "后台录制已启动"
echo "  URL:  $RTSP_URL"
echo "  文件: $OUT_FILE"
echo "  日志: $LOG_FILE"
echo "  PID:  $(cat "$PID_FILE")"
echo "停止: kill \$(cat '$PID_FILE')"
