#!/usr/bin/env bash
# Build and install kwin-effects-glass (the KWin effect) and Glass (app style
# + window decoration) from source. Run this again after every Plasma/KWin/Qt
# update, or the effect silently stops loading.
#   usage: ./rebuild.sh            # update sources and rebuild both
#          ./rebuild.sh --no-pull  # rebuild what is in ~/src as-is (your own edits)
set -euo pipefail

SRC=${GLASS_SRC:-$HOME/src}
EFFECT_REPO=${EFFECT_REPO:-https://github.com/4v3ngR/kwin-effects-glass}
THEME_REPO=${THEME_REPO:-https://github.com/4v3ngR/Glass}
DECO_REPO=${DECO_REPO:-https://github.com/paulmcauley/klassy}
PULL=1; [[ ${1:-} == --no-pull ]] && PULL=0

if (( EUID == 0 )); then echo "Run as your normal user; it asks for sudo itself." >&2; exit 1; fi

# Build dependencies (Arch/CachyOS, Wayland, Qt6 only)
sudo pacman -S --needed base-devel git cmake extra-cmake-modules qt6-tools kwin \
  kdecoration qt6-declarative kcoreaddons kcmutils kcolorscheme kconfig \
  kguiaddons kiconthemes kwindowsystem vulkan-headers wayland-protocols plasma-wayland-protocols \
  frameworkintegration ki18n kwidgetsaddons qt6-svg

# The AUR copy would fight with this one over the same files
if pacman -Q kwin-effects-glass-git &>/dev/null; then
  sudo pacman -R --noconfirm kwin-effects-glass-git
fi

mkdir -p "$SRC"
fetch() { # repo dir
  if [[ ! -d $SRC/$2/.git ]]; then git clone "$1" "$SRC/$2"
  elif (( PULL )); then git -C "$SRC/$2" pull --ff-only; fi
}
fetch "$EFFECT_REPO" kwin-effects-glass
fetch "$THEME_REPO"  Glass
fetch "$DECO_REPO"   klassy

echo "== Building kwin-effects-glass against $(kwin_wayland --version)"
cd "$SRC/kwin-effects-glass"
rm -rf build
cmake -B build -S . -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=Release
cmake --build build -j"$(nproc)"
sudo cmake --install build

echo "== Building Glass style + decoration (Qt6)"
cd "$SRC/Glass"
CMAKE_BUILD_TYPE=Release JOBS=$(nproc) ./install.sh QT6

echo "== Building Klassy window decoration (normal-style buttons, see-through titlebar)"
cd "$SRC/klassy"
rm -rf build
cmake -B build -S . -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=Release \
  -DBUILD_TESTING=OFF -DKDE_INSTALL_USE_QT_SYS_PATHS=ON -DBUILD_QT5=OFF
cmake --build build -j"$(nproc)"
sudo cmake --install build

echo
echo "Done. Log out and back in (KWin only loads the new effect on a fresh session)."
