#!/usr/bin/env bash
# Sets up the XMB wave as a live wallpaper: Hidamari page, login autostart, commands, and GNOME shortcuts.
# Safe to run again, for example after moving the repo.
set -euo pipefail
HERE="$(cd "$(dirname "$(realpath "$0")")" && pwd)"
REPO="$(dirname "$HERE")"
APP=io.github.jeffshee.Hidamari
CONFIG="$HOME/.var/app/$APP/config/hidamari/config.json"
BIN="$HOME/.local/bin"

for c in flatpak python3 notify-send; do
  command -v "$c" >/dev/null || { echo "Missing: $c. Please install it first." >&2; exit 1; }
done
flatpak info "$APP" >/dev/null 2>&1 || {
  echo "Hidamari is not installed. Run: flatpak install flathub $APP" >&2; exit 1; }
[ -f "$CONFIG" ] || {
  echo "Open Hidamari once so it creates its settings, close it, then run this again." >&2; exit 1; }

for c in xmb-ctl xmb-wallpaper; do
  if [ -e "$BIN/$c" ] && [ ! -L "$BIN/$c" ]; then
    echo "$BIN/$c already exists and isn't a link. Move it away first." >&2; exit 1
  fi
done

echo "Pointing Hidamari at the wave"
flatpak kill "$APP" >/dev/null 2>&1 || true
flatpak override --user --filesystem="$REPO:ro" "$APP"
[ -e "$CONFIG.before-xmb" ] || cp -p "$CONFIG" "$CONFIG.before-xmb"
python3 - "$CONFIG" "$REPO/ps3xmbwave/index.html" <<'PY'
import json, pathlib, sys
path, page = sys.argv[1:]
with open(path) as f:
    config = json.load(f)
config["mode"] = "MODE_WEBPAGE"
config.setdefault("data_source", {})["Default"] = pathlib.Path(page).as_uri() + "?clean=1"
with open(path, "w") as f:
    json.dump(config, f, indent=3)
PY

echo "Installing the commands and login autostart"
mkdir -p "$BIN" "$HOME/.config/autostart"
ln -sfn "$HERE/xmb-ctl" "$BIN/xmb-ctl"
ln -sfn "$HERE/xmb-wallpaper" "$BIN/xmb-wallpaper"
cat > "$HOME/.config/autostart/ps3-xmb-wallpaper.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=PS3 XMB Wallpaper
Exec="$BIN/xmb-wallpaper" on
Terminal=false
X-GNOME-Autostart-enabled=true
X-GNOME-Autostart-Delay=3
DESKTOP

if command -v gsettings >/dev/null && gsettings list-schemas | grep -qx org.gnome.settings-daemon.plugins.media-keys; then
  echo "Adding the keyboard shortcuts"
  python3 "$HERE/shortcuts.py" add "$BIN"
else
  echo "Not GNOME: bind the xmb-ctl commands in your desktop's keyboard settings yourself."
fi

"$BIN/xmb-wallpaper" on
echo "Done. Try Super+Ctrl+Down, then Super+Ctrl+Right."
