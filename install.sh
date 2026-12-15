#!/usr/bin/env bash
# Installs the dwm-style Hyprland rice for the current user.
#
#   ./install.sh               packages + Quill + dotfiles + wallpapers
#   ./install.sh --no-packages skip pacman (dotfiles, wallpapers, Quill only)
#   ./install.sh --no-quill    skip building the Quill terminal
#
# Any file it would overwrite is first moved to ~/.rice-backup-<date>/.
set -euo pipefail
cd "$(dirname "$0")"
HERE=$PWD

DO_PKGS=1; DO_QUILL=1
for a in "$@"; do
    case $a in
        --no-packages) DO_PKGS=0 ;;
        --no-quill) DO_QUILL=0 ;;
        *) echo "unknown option: $a" >&2; exit 2 ;;
    esac
done

say() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }

# 1. packages --------------------------------------------------------------
if [ $DO_PKGS = 1 ]; then
    say "Installing packages with pacman"
    mapfile -t PKGS < <(sed 's/#.*//' packages.txt | awk 'NF {print $1}')
    # cachyos-fish-config only exists in the CachyOS repos
    if ! pacman -Si cachyos-fish-config >/dev/null 2>&1; then
        PKGS=("${PKGS[@]/cachyos-fish-config}")
    fi
    MISSING=()
    for p in "${PKGS[@]}"; do
        [ -z "$p" ] && continue
        pacman -Si "$p" >/dev/null 2>&1 || MISSING+=("$p")
    done
    if [ ${#MISSING[@]} -gt 0 ]; then
        echo "Not in your pacman repos (install from the AUR, e.g. 'paru -S ${MISSING[*]}'):"
        printf '  %s\n' "${MISSING[@]}"
        for m in "${MISSING[@]}"; do PKGS=("${PKGS[@]/$m}"); done
    fi
    # shellcheck disable=SC2046
    sudo pacman -S --needed $(printf '%s ' "${PKGS[@]}")
    command -v cargo >/dev/null || [ -x ~/.cargo/bin/cargo ] || sudo pacman -S --needed rust
fi

# 2. Quill terminal (the rice's main terminal, Super+Return) ----------------
if [ $DO_QUILL = 1 ]; then
    say "Building Quill terminal from https://github.com/dyingfunds/Quill"
    SRC=${XDG_CACHE_HOME:-$HOME/.cache}/quill-src
    if [ -d "$SRC/.git" ]; then git -C "$SRC" pull --ff-only; else git clone https://github.com/dyingfunds/Quill.git "$SRC"; fi
    "$SRC/install.sh"
fi

# 3. dotfiles + wallpapers ---------------------------------------------------
say "Copying dotfiles and wallpapers"
BACKUP="$HOME/.rice-backup-$(date +%F_%H-%M-%S)"
cd "$HERE/home"
find . -type f | while read -r f; do
    dest="$HOME/${f#./}"
    if [ -e "$dest" ] && ! cmp -s "$f" "$dest"; then
        mkdir -p "$BACKUP/$(dirname "${f#./}")"
        mv "$dest" "$BACKUP/${f#./}"
    fi
    mkdir -p "$(dirname "$dest")"
    cp "$f" "$dest"
done
cd "$HERE"
mkdir -p ~/Pictures/Screenshots

# configs from the original machine contain its home path and hostname
sed -i "s|/home/ace/|$HOME/|g" ~/.config/fuzzel/fuzzel.ini
sed -i "s|\$USER@meow|\$USER@$(cat /etc/hostname 2>/dev/null || uname -n)|" ~/.config/hypr/hyprlock.conf

# 4. shell + services --------------------------------------------------------
say "Final touches"
systemctl --user enable hyprpolkitagent.service 2>/dev/null || true
fc-cache -f >/dev/null 2>&1 || true
if [ "$(basename "${SHELL:-}")" != fish ] && command -v fish >/dev/null; then
    echo "Your login shell is ${SHELL:-unknown}. To use fish (recommended): chsh -s $(command -v fish)"
fi
[ -d "$BACKUP" ] && echo "Old files you had were moved to $BACKUP"

# void/install.sh calls this script and prints its own closing message
if [ -z "${RICE_CALLED_FROM_VOID:-}" ]; then
    say "Done. Log out and pick the Hyprland session (or run: start-hyprland)."
    echo "Super+Return terminal, Super+P apps, Super+1..9 tags, Super+Shift+Q quit."
fi
