#!/usr/bin/env bash
# 在 conda yolov8 环境下启动 NipaPlay
set -eo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FLUTTER_ROOT="${FLUTTER_ROOT:-/mnt/jx/30_播放器/flutter}"
# ponytail: 纯 ASCII 路径，避免 pkg-config 在中文路径下算错 prefix
LINUX_DEPS="${LINUX_DEPS:-/mnt/jx/nipaplay-linux-deps}"
if [[ ! -d "$LINUX_DEPS/include" ]]; then
  echo "缺少 Linux 依赖，请先运行: bash $ROOT/scripts/setup_linux_deps.sh"
  exit 1
fi

if [[ ! -x "$FLUTTER_ROOT/bin/flutter" ]]; then
  echo "未找到 Flutter，请先: bash $ROOT/scripts/install_flutter_linux.sh"
  exit 1
fi

if ! command -v conda >/dev/null 2>&1; then
  echo "未找到 conda"
  exit 1
fi

# shellcheck disable=SC1091
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate yolov8

# Flutter 只认 clang++ / ninja 命令名
if [[ -x "$CONDA_PREFIX/bin/clang++-22" ]]; then
  ln -sf clang++-22 "$CONDA_PREFIX/bin/clang++" 2>/dev/null || true
  ln -sf clang-22 "$CONDA_PREFIX/bin/clang" 2>/dev/null || true
fi

export PATH="$HOME/.cargo/bin:$FLUTTER_ROOT/bin:$CONDA_PREFIX/bin:$PATH"
export RUSTC="${RUSTC:-$HOME/.cargo/bin/rustc}"
export CARGO="${CARGO:-$HOME/.cargo/bin/cargo}"
export RUSTUP_HOME="${RUSTUP_HOME:-$HOME/.rustup}"
export CARGO_HOME="${CARGO_HOME:-$HOME/.cargo}"
export PKG_CONFIG="${PKG_CONFIG:-/usr/bin/pkg-config}"
export PKG_CONFIG_PATH="$LINUX_DEPS/lib/x86_64-linux-gnu/pkgconfig:$CONDA_PREFIX/lib/pkgconfig:${PKG_CONFIG_PATH:-}"
export CMAKE_PREFIX_PATH="$CONDA_PREFIX:$LINUX_DEPS:${CMAKE_PREFIX_PATH:-}"
export LD_LIBRARY_PATH="$LINUX_DEPS/lib/x86_64-linux-gnu:$CONDA_PREFIX/lib:${LD_LIBRARY_PATH:-}"
if [[ -x "$CONDA_PREFIX/bin/llvm-ar" ]]; then
  export CMAKE_AR="$CONDA_PREFIX/bin/llvm-ar"
  export CMAKE_RANLIB="$CONDA_PREFIX/bin/llvm-ranlib"
fi
export CC="${CC:-clang}"
export CXX="${CXX:-clang++}"
export PUB_HOSTED_URL="${PUB_HOSTED_URL:-https://pub.flutter-io.cn}"
export FLUTTER_STORAGE_BASE_URL="${FLUTTER_STORAGE_BASE_URL:-https://storage.flutter-io.cn}"

cd "$ROOT"

if [[ ! -e third_party/media-kit-upstream/libs/linux/media_kit_libs_linux/pubspec.yaml ]]; then
  echo "缺少 media-kit：请把仓库放到 third_party/media-kit-upstream/media-kit-main"
  echo "并执行: ln -sfn media-kit-main/libs third_party/media-kit-upstream/libs"
  exit 1
fi

echo "conda: $(python -V 2>&1) @ $CONDA_PREFIX"
flutter pub get
echo ""
echo "启动 Linux 桌面版 (DISPLAY=${DISPLAY:-未设置})..."
exec flutter run -d linux "$@"
