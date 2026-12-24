#!/usr/bin/env python3
"""Adds or removes the GNOME shortcuts, leaving your other custom shortcuts alone.

Usage: shortcuts.py add BIN_DIR | shortcuts.py remove
"""
import ast, shlex, subprocess, sys

SCHEMA = "org.gnome.settings-daemon.plugins.media-keys"
BASE = "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings"
SHORTCUTS = {
    "xmb-toggle": ("Wallpaper: on/off", "xmb-wallpaper", "toggle", "<Super><Shift>w"),
    "xmb-next": ("Wallpaper: next setting", "xmb-ctl", "next", "<Super><Control>Down"),
    "xmb-prev": ("Wallpaper: previous setting", "xmb-ctl", "prev", "<Super><Control>Up"),
    "xmb-up": ("Wallpaper: increase", "xmb-ctl", "up", "<Super><Control>Right"),
    "xmb-down": ("Wallpaper: decrease", "xmb-ctl", "down", "<Super><Control>Left"),
    "xmb-reset": ("Wallpaper: reset setting", "xmb-ctl", "reset", "<Super><Control>BackSpace"),
    "xmb-reset-all": ("Wallpaper: reset everything", "xmb-ctl", "reset-all", "<Super><Control><Shift>BackSpace"),
}


def gsettings(*args):
    return subprocess.run(["gsettings", *args], check=True, capture_output=True, text=True).stdout.strip()


def main():
    action = sys.argv[1] if len(sys.argv) > 1 else ""
    if not ((action == "add" and len(sys.argv) == 3) or action == "remove"):
        sys.exit(__doc__)
    paths = [f"{BASE}/{k}/" for k in SHORTCUTS]
    current = ast.literal_eval(gsettings("get", SCHEMA, "custom-keybindings").removeprefix("@as "))
    others = [p for p in current if p not in paths]
    if action == "add":
        taken = {gsettings("get", f"{SCHEMA}.custom-keybinding:{p}", "binding").strip("'").lower() for p in others}
        for path, (name, command, arg, keys) in zip(list(paths), SHORTCUTS.values()):
            if keys.lower() in taken:
                print(f"  Skipped {keys} ({name}): you already use it for something else")
                paths.remove(path)
                continue
            target = f"{SCHEMA}.custom-keybinding:{path}"
            gsettings("set", target, "name", name)
            gsettings("set", target, "command", f"{shlex.quote(sys.argv[2] + '/' + command)} {arg}")
            gsettings("set", target, "binding", keys)
        others += paths
    gsettings("set", SCHEMA, "custom-keybindings", str(others))
    if action == "remove":
        for path in paths:
            gsettings("reset-recursively", f"{SCHEMA}.custom-keybinding:{path}")


main()
