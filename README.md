# LiteSur 1.0 - builder kit

A Linux ISO under 1 GB with a macOS-ish look. Not a macOS copy:
no Apple logo, no Finder clone, own name, own wallpaper, XFCE underneath.

## Look
- Top bar: LiteSur menu left, Wi-Fi / sound / battery / clock right
- Plank dock, bottom center, zoom on hover, intelligent hide
- WhiteSur-Dark theme + icons, traffic-light buttons on the LEFT
- Inter font, dark mode, clean desktop (no icons)
- Thunar files, XFCE terminal, Mousepad, Ristretto, Firefox ESR

## Why it can stay under 1 GB
Debian trixie base + XFCE core only (not the xfce4 metapackage),
no LibreOffice, no CUPS printing, no GNOME/KDE, xz squashfs,
docs/man/non-English locales stripped, dark theme only.
pearOS is ~3.1 GB and Cutefish ~1.6 GB for comparison - they ship way more.

## Build (Windows or macOS only, no Linux install)
The ISO itself is Linux, so the build runs inside a throwaway
Debian container. Your OS stays Windows / macOS.

Windows: double-click BUILD-WINDOWS.bat
macOS:   double-click BUILD-MACOS.command
         (first time may need: chmod +x BUILD-MACOS.command,
          and right-click > Open if Gatekeeper blocks it)

No Docker? Use GitHub instead: upload this folder to a repo,
Actions tab > "Build LiteSur ISO" > Run workflow, then download
the artifact. Nothing to install at all.

Needs ~6 GB free and internet. Output: LiteSur-1.0-amd64.iso
Do NOT run build-inside.sh directly on Windows/macOS, that one
only runs inside the container.
Live login: litesur / live (autologin is on).

## Honest limits
- LIVE ONLY, no installer. A Debian installer / Calamares adds
  150-300 MB and blows the 1 GB budget. Use it as a live USB,
  or tell me and we do a v2 with an installer and no Firefox.
- Not tested on real hardware yet. VM first. Then Ventoy / Rufus DD.
- If the WhiteSur download fails, it falls back to Arc-Dark + Adwaita
  instead of dying. Still boots, just less Mac-looking.
- Over 1 GB? Remove firefox-esr from
  overlay/package-lists/litesur.list.chroot and rebuild.

## Change stuff
- Apps: overlay/package-lists/litesur.list.chroot
- Dock apps: overlay/includes.chroot/etc/skel/.config/plank/dock1/launchers/
- Wallpaper: overlay/includes.chroot/usr/share/backgrounds/litesur.jpg
- Top bar: overlay/includes.chroot/etc/skel/.config/xfce4/.../xfce4-panel.xml

## GitHub Actions build
Push this repository to GitHub, open **Actions**, select **Build LiteSur ISO**,
and choose **Run workflow**. Download the `LiteSur-1.0-amd64` artifact when
the build completes.

The workflow and all build assets are included; it does not require secrets.
