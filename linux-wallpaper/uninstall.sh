#!/usr/bin/env bash
# Removes everything install.sh added. Keeps Hidamari itself and this repo.
set -euo pipefail
HERE="$(cd "$(dirname "$(realpath "$0")")" && pwd)"
APP=io.github.jeffshee.Hidamari
CONFIG="$HOME/.var/app/$APP/config/hidamari/config.json"

"$HERE/xmb-wallpaper" off
if command -v gsettings >/dev/null && gsettings list-schemas | grep -qx org.gnome.settings-daemon.plugins.media-keys; then
  python3 "$HERE/shortcuts.py" remove
fi
for c in xmb-ctl xmb-wallpaper; do
  if [ "$(readlink "$HOME/.local/bin/$c" || true)" = "$HERE/$c" ]; then rm "$HOME/.local/bin/$c"; fi
done
rm -f "$HOME/.config/autostart/ps3-xmb-wallpaper.desktop" "$HOME/.config/xmb-wallpaper/state.json" \
  "$HOME/.config/xmb-wallpaper/state.json.lock" "$HERE/../ps3xmbwave/live-settings.js"
rmdir "$HOME/.config/xmb-wallpaper" 2>/dev/null || true
if [ -f "$CONFIG.before-xmb" ]; then mv "$CONFIG.before-xmb" "$CONFIG"; fi
echo "Removed. Your previous Hidamari settings are back."
