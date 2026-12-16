#!/usr/bin/env bash
# Applies the illumos-style Limine boot menu theme: cream background, dark gray
# text, Terminus 8x16 font, hand-drawn wallpaper. Limine only (>= 8).
#
#   sudo ./bootloader/install.sh            apply the theme
#   sudo ./bootloader/install.sh --remove   take it out again
#
# Touches only the global settings at the top of limine.conf: your boot entries
# are left alone. limine.conf is backed up first as limine.conf.pre-rice-<date>.
set -euo pipefail
cd "$(dirname "$0")"
HERE=$PWD

REMOVE=0
[ "${1:-}" = --remove ] && REMOVE=1
[ "$(id -u)" = 0 ] || [ -n "${LIMINE_CONF:-}" ] || { echo "Run with sudo." >&2; exit 1; }

# 1. find limine.conf (override with LIMINE_CONF=/path/to/limine.conf) ----------
CONF=${LIMINE_CONF:-}
if [ -z "$CONF" ]; then
    for c in /boot/limine.conf /boot/limine/limine.conf /boot/EFI/limine/limine.conf \
             /efi/limine.conf /efi/limine/limine.conf /efi/EFI/limine/limine.conf \
             /boot/efi/limine.conf /boot/efi/EFI/limine/limine.conf; do
        [ -f "$c" ] && { CONF=$c; break; }
    done
fi
[ -n "$CONF" ] && [ -f "$CONF" ] || { echo "limine.conf not found. Is Limine your bootloader? Set LIMINE_CONF=/path/to/limine.conf to point at it." >&2; exit 1; }
echo "Using $CONF"

# boot():/ is the root of the partition limine.conf sits on
PART=${LIMINE_PART:-$(findmnt -n -o TARGET -T "$CONF")}
echo "Theme files go in $PART/limine-theme"

cp "$CONF" "$CONF.pre-rice-$(date +%F_%H-%M-%S)"

# 2. strip an old copy of the theme block, and restore settings it turned off --
TMP=$(mktemp)
awk '
    /^# >>> illumos-style theme/ { skip = 1; next }
    /^# <<< illumos-style theme/ { skip = 0; eat = 1; next }
    skip { next }
    eat && /^[[:space:]]*$/ { eat = 0; next }   # the blank line install adds after the block
    { eat = 0; sub(/^#rice-off# /, ""); print }
' "$CONF" > "$TMP"

if [ $REMOVE = 1 ]; then
    cat "$TMP" > "$CONF"; rm -f "$TMP"
    rm -rf "$PART/limine-theme"
    echo "Theme removed. Your previous settings are back."
    exit 0
fi

# 3. turn off any of the same global settings already there (before the first entry)
KEYS=$(grep -v '^#' "$HERE/theme.conf" | cut -d: -f1 | paste -sd'|')
TMP2=$(mktemp)
awk -v keys="^(${KEYS}):" '
    /^[[:space:]]*\// { entries = 1 }
    !entries && $0 ~ keys { print "#rice-off# " $0; next }
    { print }
' "$TMP" > "$TMP2"

# 4. theme block first, then the rest ----------------------------------------------
{ cat "$HERE/theme.conf"; echo; cat "$TMP2"; } > "$CONF"
rm -f "$TMP" "$TMP2"

mkdir -p "$PART/limine-theme"
cp "$HERE/limine-theme/wallpaper.png" "$HERE/limine-theme/terminus-8x16.bin" "$PART/limine-theme/"

echo "Done. Reboot to see the new boot menu."
