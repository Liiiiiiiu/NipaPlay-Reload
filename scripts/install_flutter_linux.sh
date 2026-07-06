#!/usr/bin/env bash
# 下载并解压 Flutter SDK（国内 storage.flutter-io.cn 镜像）
set -euo pipefail

DEST="${1:-/mnt/jx/30_播放器/flutter}"
ARCHIVE="$(dirname "$DEST")/flutter_linux_stable.tar.xz"
URL="https://storage.flutter-io.cn/flutter_infra_release/releases/stable/linux/flutter_linux_3.32.4-stable.tar.xz"
PARENT="$(dirname "$DEST")"

mkdir -p "$PARENT"

if [[ -x "$DEST/bin/flutter" ]]; then
  echo "Flutter 已存在: $DEST/bin/flutter"
  "$DEST/bin/flutter" --version
  exit 0
fi

echo "下载 Flutter SDK (~1.3GB) -> $ARCHIVE"
echo "镜像: $URL"
curl -L --retry 3 --continue-at - -o "$ARCHIVE" "$URL"

echo "解压到 $PARENT ..."
tar -xf "$ARCHIVE" -C "$PARENT"
# 官方包内顶层目录名为 flutter/
if [[ "$DEST" != "$PARENT/flutter" ]]; then
  rm -rf "$DEST"
  mv "$PARENT/flutter" "$DEST"
fi

"$DEST/bin/flutter" config --enable-linux-desktop
"$DEST/bin/flutter" doctor

echo ""
echo "完成。运行播放器:"
echo "  bash $(dirname "$0")/run_in_yolov8.sh"
