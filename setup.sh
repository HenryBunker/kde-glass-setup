#!/usr/bin/env bash
# One-shot setup: run from this folder with  bash setup.sh
# 1. builds + installs the Glass effect, Glass style and Klassy (rebuild.sh)
# 2. installs a pacman hook that rebuilds them automatically after KDE/Qt updates
# 3. sets up Polonium terminal tiling, the Konsole profile, and the glass look
set -euo pipefail
HERE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
cd "$HERE"
if (( EUID == 0 )); then echo "Run as your normal user; it asks for sudo itself." >&2; exit 1; fi

bash rebuild.sh

echo "== Installing auto-rebuild hook for future updates"
tmp=$(mktemp); sed "s/@USER@/$USER/" hooks/glass-rebuild > "$tmp"
sudo install -m 755 "$tmp" /usr/local/bin/glass-rebuild; rm -f "$tmp"
sudo install -Dm 644 hooks/90-glass-rebuild.hook /etc/pacman.d/hooks/90-glass-rebuild.hook

echo "== Konsole profile"
mkdir -p ~/.local/share/konsole
cp konsole/GlassNavy.colorscheme konsole/Glass.profile ~/.local/share/konsole/
kwriteconfig6 --file konsolerc --group 'Desktop Entry' --key DefaultProfile Glass.profile

bash polonium-terminals.sh
bash apply-look.sh

echo
echo "All done. Log out and back in."
