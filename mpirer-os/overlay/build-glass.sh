#!/usr/bin/env bash
# Baut den Refraction-Effekt passend zur installierten KWin-Version.
set -euo pipefail
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
dnf -y install --skip-unavailable git cmake extra-cmake-modules gcc-c++ kwin-devel \
  plasma-workspace-devel libplasma-devel kdecoration-devel qt6-qtbase-devel qt6-qtbase-private-devel \
  kf6-kwindowsystem-devel kf6-knotifications-devel kf6-kio-devel kf6-kcrash-devel kf6-ki18n-devel \
  kf6-kguiaddons-devel kf6-kglobalaccel-devel kf6-kcmutils-devel kf6-kconfigwidgets-devel \
  kf6-kdeclarative-devel libepoxy-devel wayland-devel libdrm-devel
git clone --depth 1 https://github.com/4v3ngR/kwin-effects-glass.git "$TMP/glass"
cmake -S "$TMP/glass" -B "$TMP/build" -DCMAKE_INSTALL_PREFIX=/usr
cmake --build "$TMP/build" -j"$(nproc)"
cmake --install "$TMP/build"
