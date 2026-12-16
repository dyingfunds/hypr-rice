#!/usr/bin/env bash
# Installs the rice on Void Linux (glibc or musl, x86_64 or aarch64).
#
#   ./void/install.sh               everything
#   ./void/install.sh --no-packages skip xbps and system setup
#   ./void/install.sh --no-quill    skip building the Quill terminal
#
# Hyprland comes from the third-party repo github.com/Makrennel/hyprland-void
# (Void doesn't package it). It has Hyprland 0.49, which can't read the Lua
# config, so this uses void/hyprland.conf: the same rice in the classic syntax.
set -euo pipefail
cd "$(dirname "$0")"
VOID=$PWD
ROOT=$(dirname "$VOID")

DO_PKGS=1; SHARED_ARGS=(--no-packages)
for a in "$@"; do
    case $a in
        --no-packages) DO_PKGS=0 ;;
        --no-quill) SHARED_ARGS+=(--no-quill) ;;
        *) echo "unknown option: $a" >&2; exit 2 ;;
    esac
done

say() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }

if [ $DO_PKGS = 1 ]; then
    command -v xbps-install >/dev/null || { echo "This script is for Void Linux (xbps not found)." >&2; exit 1; }

    # 1. hyprland-void repo ---------------------------------------------------
    case "$(xbps-uhelper arch)" in
        x86_64) branch=repository-x86_64-glibc ;;
        x86_64-musl) branch=repository-x86_64-musl ;;
        aarch64) branch=repository-aarch64-glibc ;;
        aarch64-musl) branch=repository-aarch64-musl ;;
        *) echo "hyprland-void has no packages for $(xbps-uhelper arch)" >&2; exit 1 ;;
    esac
    say "Adding the hyprland-void repo ($branch)"
    echo "repository=https://raw.githubusercontent.com/Makrennel/hyprland-void/$branch" \
        | sudo tee /etc/xbps.d/hyprland-void.conf >/dev/null
    echo "xbps will ask you to accept the repo's signing key. Answer y."
    sudo xbps-install -S

    # 2. packages ---------------------------------------------------------------
    say "Installing packages"
    mapfile -t PKGS < <(sed 's/#.*//' packages.txt | awk 'NF {print $1}')
    sudo xbps-install -S "${PKGS[@]}"

    # 3. runit services -----------------------------------------------------------
    say "Enabling dbus and elogind (runit)"
    for sv in dbus elogind; do
        [ -d "/etc/sv/$sv" ] && [ ! -e "/var/service/$sv" ] && sudo ln -s "/etc/sv/$sv" /var/service/
    done

    # 4. PipeWire: let `pipewire` (started by Hyprland) launch WirePlumber and pulse
    say "Configuring PipeWire"
    sudo mkdir -p /etc/pipewire/pipewire.conf.d
    for f in /usr/share/examples/wireplumber/10-wireplumber.conf /usr/share/examples/pipewire/20-pipewire-pulse.conf; do
        [ -f "$f" ] && sudo ln -sf "$f" /etc/pipewire/pipewire.conf.d/
    done
fi

# 5. shared part: Quill, dotfiles, wallpapers, path fixes ---------------------------
RICE_CALLED_FROM_VOID=1 "$ROOT/install.sh" "${SHARED_ARGS[@]}"

# 6. swap the Lua config for the 0.49 one ------------------------------------------
say "Installing the Hyprland 0.49 config"
HYPR=~/.config/hypr
if [ -e "$HYPR/hyprland.conf" ] && ! cmp -s "$VOID/hyprland.conf" "$HYPR/hyprland.conf"; then
    mv "$HYPR/hyprland.conf" "$HYPR/hyprland.conf.bak-$(date +%F_%H-%M-%S)"
fi
cp "$VOID/hyprland.conf" "$HYPR/hyprland.conf"
rm -f "$HYPR/hyprland.lua"   # 0.49 ignores it; removing it avoids confusion
mkdir -p "$HYPR/scripts"
cp "$VOID/scripts/cycle-windows.sh" "$HYPR/scripts/"
chmod +x "$HYPR/scripts/cycle-windows.sh"
# Waybar power menu: no systemd on Void, elogind's loginctl does suspend/reboot/poweroff
sed -i 's/systemctl \(suspend\|reboot\|poweroff\)/loginctl \1/' ~/.config/waybar/scripts/power-menu.sh

# 7. cursor theme (not packaged on Void) ------------------------------------------------
say "Installing capitaine-cursors"
mkdir -p ~/.local/share/icons
tar xJf "$VOID/extras/capitaine-cursors.tar.xz" -C ~/.local/share/icons

# 8. pure prompt for fish (not packaged on Void; used outside Hyprland) ---------------
say "Installing the pure fish prompt"
PURE=$(mktemp -d)
if git clone -q --depth 1 https://github.com/pure-fish/pure "$PURE"; then
    mkdir -p ~/.config/fish/functions ~/.config/fish/conf.d
    cp "$PURE"/functions/*.fish ~/.config/fish/functions/
    cp "$PURE"/conf.d/*.fish ~/.config/fish/conf.d/
else
    echo "Couldn't download pure; skipping (your Hyprland prompt doesn't need it)."
fi
rm -rf "$PURE"

say "Done. Reboot once so dbus and elogind start, then from a TTY run:"
echo "    dbus-run-session Hyprland"
echo "Super+Return terminal, Super+P apps, Super+1..9 tags, Super+Shift+Q quit."
