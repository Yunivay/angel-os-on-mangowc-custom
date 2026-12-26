#!/bin/sh
# Mango session autostart. Noctalia (bar, dock, wallpaper, notifications,
# polkit agent) is started separately via exec_once=noctalia in config.conf.

# Let portals / D-Bus activated services see the Wayland session.
if command -v dbus-update-activation-environment >/dev/null 2>&1; then
    dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_DESKTOP >/dev/null 2>&1 || true
fi

# Live wallpapers (mpvpaper): restore the saved live wallpaper and watch Noctalia.
if [ -x "$HOME/.local/bin/live-wall" ]; then
    nohup "$HOME/.local/bin/live-wall" daemon >/dev/null 2>&1 &
fi

# Game mode: compositor effects off while a fullscreen game/video is on screen.
if [ -x "$HOME/.local/bin/mango-game-mode" ]; then
    nohup "$HOME/.local/bin/mango-game-mode" auto >/dev/null 2>&1 &
fi
