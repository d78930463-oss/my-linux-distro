#!/bin/bash
# LiteSur builder - Debian trixie + XFCE, target ISO under 1 GB
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
WORK=/tmp/litesur-work
mkdir -p "$WORK" && cd "$WORK"
echo "Source: $SRC  Build dir: $WORK"
echo "== LiteSur builder =="
echo "Needs: ~6 GB free disk, internet, 15-40 min. It will ask for sudo."
command -v apt-get >/dev/null || { echo "This script runs inside the Debian container, not on Windows/macOS. Use BUILD-WINDOWS.bat or BUILD-MACOS.command"; exit 1; }

apt-get update
apt-get install -y live-build debootstrap xorriso squashfs-tools \
  curl git ca-certificates rsync sassc libglib2.0-dev-bin libgtk-3-bin

mkdir -p build
cd build
if [ -d chroot ]; then
  echo "Old build found, cleaning it first..."
  lb clean --purge || true
fi

lb config --mode debian \
  --distribution trixie \
  --architectures amd64 \
  --linux-flavours amd64 \
  --binary-images iso-hybrid \
  --archive-areas "main contrib non-free non-free-firmware" \
  --apt-recommends false \
  --debian-installer none \
  --memtest none \
  --win32-loader false \
  --firmware-chroot false \
  --firmware-binary false \
  --compression xz \
  --checksums sha256 \
  --iso-application "LiteSur" \
  --iso-volume "LiteSur" \
  --bootappend-live "boot=live components username=litesur hostname=litesur quiet"

# Our packages / config / wallpaper on top of the stock live-build tree
rsync -a "$SRC/overlay/" config/

# --- WhiteSur theme + icons (dark only, to save space). Failure = fallback theme, not a dead build.
if [ "${SKIP_THEME:-0}" != "1" ]; then
  echo "== Grabbing WhiteSur theme (dark only) =="
  THEMES="$PWD/config/includes.chroot/usr/share/themes"
  ICONS="$PWD/config/includes.chroot/usr/share/icons"
  mkdir -p "$THEMES" "$ICONS" "$WORK/.cache"
  (
    set +e
    [ -d "$WORK/.cache"/WhiteSur-gtk-theme ] || git clone --depth=1 https://github.com/vinceliuice/WhiteSur-gtk-theme.git "$WORK/.cache"/WhiteSur-gtk-theme
    (cd "$WORK/.cache"/WhiteSur-gtk-theme && ./install.sh --dest "$THEMES" -c dark) || \
    (cd "$WORK/.cache"/WhiteSur-gtk-theme && ./install.sh -d "$THEMES" -c dark)
    [ -d "$WORK/.cache"/WhiteSur-icon-theme ] || git clone --depth=1 https://github.com/vinceliuice/WhiteSur-icon-theme.git "$WORK/.cache"/WhiteSur-icon-theme
    (cd "$WORK/.cache"/WhiteSur-icon-theme && ./install.sh -d "$ICONS") || \
    (cd "$WORK/.cache"/WhiteSur-icon-theme && ./install.sh --dest "$ICONS")
    # Keep only the dark variants, delete the rest - this is real ISO size
    find "$THEMES" -mindepth 1 -maxdepth 1 ! -name 'WhiteSur-Dark*' -exec rm -rf {} + 2>/dev/null
    find "$ICONS" -mindepth 1 -maxdepth 1 ! -iname 'WhiteSur-dark' -exec rm -rf {} + 2>/dev/null
    # Drop desktop shells we do not ship
    rm -rf "$THEMES"/WhiteSur-Dark*/gnome-shell "$THEMES"/WhiteSur-Dark*/cinnamon \
           "$THEMES"/WhiteSur-Dark*/metacity-1 "$THEMES"/WhiteSur-Dark*/plank 2>/dev/null
    true
  )
  ls "$THEMES" "$ICONS" || true
fi

echo "== Building ISO (this is the long part) =="
lb build 2>&1 | tee "$SRC/build.log"

ISO=$(ls -1 live-image-amd64.hybrid.iso 2>/dev/null || ls -1 *.iso | head -1)
if [ -z "$ISO" ] || [ ! -f "$ISO" ]; then
  echo "ERROR: live-build completed without producing an ISO."
  exit 1
fi
cp -f "$ISO" "$SRC/LiteSur-1.0-amd64.iso"
SIZE=$(du -m "$SRC/LiteSur-1.0-amd64.iso" | cut -f1)
(cd "$SRC" && sha256sum LiteSur-1.0-amd64.iso | tee LiteSur-1.0-amd64.iso.sha256)
echo ""
echo "DONE: LiteSur-1.0-amd64.iso  (${SIZE} MB)"
if [ "$SIZE" -ge 1024 ]; then
  echo "OVER 1 GB. Biggest cuts: remove firefox-esr from overlay/package-lists/litesur.list.chroot,"
  echo "or rebuild with SKIP_THEME=1"
else
  echo "Under 1 GB. Test it in a VM first, then Ventoy or Rufus (DD mode)."
fi
echo "Live login: user litesur / password live (it autologins anyway)"
