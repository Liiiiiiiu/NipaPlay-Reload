#!/usr/bin/env bash
# 直接运行已编译的 Linux 包（无需 flutter run）
set -eo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUNDLE="${BUNDLE:-$ROOT/build/linux/x64/debug/bundle}"
LINUX_DEPS="${LINUX_DEPS:-/mnt/jx/nipaplay-linux-deps}"

if [[ ! -x "$BUNDLE/NipaPlay" ]]; then
  echo "未找到可执行文件，请先编译:"
  echo "  bash $ROOT/scripts/run_in_yolov8.sh"
  echo "或:"
  echo "  flutter build linux --debug"
  exit 1
fi

if command -v conda >/dev/null 2>&1; then
  # shellcheck disable=SC1091
  source "$(conda info --base)/etc/profile.d/conda.sh"
  conda activate yolov8 2>/dev/null || true
fi

export DISPLAY="${DISPLAY:-:1}"
export LD_LIBRARY_PATH="$BUNDLE/lib:${LINUX_DEPS}/lib/x86_64-linux-gnu:${CONDA_PREFIX:+$CONDA_PREFIX/lib:}${LD_LIBRARY_PATH:-}"

cd "$BUNDLE"
exec ./NipaPlay "$@"
