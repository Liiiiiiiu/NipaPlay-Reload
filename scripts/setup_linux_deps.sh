#!/usr/bin/env bash
# 无 sudo 环境下解压 Linux 构建依赖到 .linux-deps，并链到纯 ASCII 路径
set -eo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DEPS_DIR="$ROOT/.linux-deps"
USR="$DEPS_DIR/root/usr"
LINK="/mnt/jx/nipaplay-linux-deps"
PCDIR="$USR/lib/x86_64-linux-gnu/pkgconfig"
MIRROR="${APT_MIRROR:-http://mirrors.aliyun.com/ubuntu}"

mkdir -p "$DEPS_DIR"
cd "$DEPS_DIR"

pkgs=(
  libkeybinder-3.0-dev libkeybinder-3.0-0
  libayatana-appindicator3-dev libayatana-appindicator3-1
  libayatana-indicator3-dev libayatana-indicator3-7
  libdbusmenu-glib-dev libdbusmenu-glib4
  libayatana-ido3-dev libayatana-ido3-0.4-0
  libdbus-1-dev libdbus-1-3
  libasound2-dev libasound2
  libmpv-dev libmpv1
  libepoxy-dev libepoxy0
)

apt-get download "${pkgs[@]}"

for f in *.deb; do
  [ -f "$f" ] && dpkg-deb -x "$f" root
done

ln -sfn "$USR" "$LINK"

ABS="$LINK"
LIB="$ABS/lib/x86_64-linux-gnu"
INC="$ABS/include"
mkdir -p "$PCDIR"

write_pc() {
  local file=$1 body=$2
  cat > "$PCDIR/$file" <<EOF
Description: dev pkg
$body
EOF
}

write_pc keybinder-3.0.pc "Name: keybinder-3.0
Version: 0.3.2
Requires: gtk+-3.0
Libs: -L$LIB -lkeybinder-3.0
Cflags: -I$INC/keybinder-3.0"

write_pc ayatana-appindicator3-0.1.pc "Name: ayatana-appindicator3-0.1
Version: 0.5.4
Requires: dbusmenu-glib-0.4 gtk+-3.0
Libs: -L$LIB -layatana-appindicator3
Cflags: -I$INC/libayatana-appindicator3-0.1"

write_pc dbusmenu-glib-0.4.pc "Name: dbusmenu-glib-0.4
Version: 16.04.1
Libs: -L$LIB -ldbusmenu-glib
Cflags: -I$INC/libdbusmenu-glib-0.4"

write_pc libayatana-ido3-0.4.pc "Name: libayatana-ido3-0.4
Version: 0.4.90
Libs: -L$LIB -layatana-ido3-0.4
Cflags: -I$INC/libayatana-ido3-0.4"

write_pc mpv.pc "Name: mpv
Version: 1.107.0
Libs: -L$LIB -lmpv
Cflags: -I$INC"

write_pc epoxy.pc "Name: epoxy
Version: 1.5.4
Libs: -L$LIB -lepoxy
Cflags: -I$INC"

write_pc dbus-1.pc "Name: dbus-1
Version: 1.12.16
Libs: -L$LIB -ldbus-1
Cflags: -I$INC/dbus-1.0 -I$LIB/dbus-1.0/include"

echo "OK: $LINK"
