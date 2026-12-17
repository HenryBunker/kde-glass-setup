#!/usr/bin/env bash
# Auto-tile ONLY Konsole windows, "dwindle" style: first terminal fills the
# screen, the next takes half, the next halves that half, and so on.
# Every other app keeps floating like normal.
set -euo pipefail
SRC=${GLASS_SRC:-$HOME/src}
if (( EUID == 0 )); then echo "Run as your normal user." >&2; exit 1; fi

# Build Polonium from source (the KDE Store copy can lag behind)
sudo pacman -S --needed npm zip git
if [[ ! -d $SRC/polonium/.git ]]; then
  git clone https://github.com/zeroxoneafour/polonium "$SRC/polonium"
else
  git -C "$SRC/polonium" pull --ff-only
fi
make -C "$SRC/polonium"

w() { kwriteconfig6 --file kwinrc --group Script-polonium --key "$1" "$2"; }
# Polonium has no "only tile these" list, so ignore every class that is NOT Konsole.
# To tile more terminals later, e.g. Kitty: '^(?!((org\.kde\.)?konsole|kitty)$)'
w RawRegex true
w IgnoreWindowClasses '^(?!(org\.kde\.)?konsole$)'
w DefaultEngine 0            # binary tree
w BTreeInsertionStyle 1      # 0 shallow, 1 dwindle (halves of halves), 2 spiral
# A lone terminal takes the left half instead of the whole screen
w UltrawideEnabled true
w UltrawideWidth 0.5         # 0.15-0.85
w UltrawidePosition 1        # 0 center, 1 left, 2 right
w TiledWindowsBelow false    # new terminals open on top, not behind other windows
kwriteconfig6 --file kwinrc --group Plugins --key poloniumEnabled true

qdbus6 org.kde.KWin /KWin reconfigure
echo "Done. Open a few Konsole windows to try it."
echo "If they don't tile, toggle Polonium off and on under System Settings > Window Management > KWin Scripts."
