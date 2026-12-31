#!/usr/bin/env bash
# Pass a folder containing all four Linux binaries, then the output directory.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
bin="${1:?Specify the Linux binary directory.}"
dest="${2:-$root/dist}"
pkg=waypoint-gpui-preview
stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
app="$stage/usr/lib/$pkg"
meta="$stage/usr/share/doc/$pkg"
mkdir -p "$dest" "$app" "$stage/usr/bin" "$meta" "$stage/DEBIAN" "$stage/usr/share/applications"
for name in waypoint waypoint-runtime waypoint-image waypoint-web; do
    install -m755 "$bin/$name" "$app/$name"
    strip --strip-unneeded "$app/$name"
done
ln -s "../lib/$pkg/waypoint" "$stage/usr/bin/$pkg"
install -m644 "$root/LICENSE" "$meta/copyright"
install -m644 "$root/GPUI.md" "$root/installer/COMPATIBILITY-NOTICES.txt" "$root/installer/THIRD-PARTY.txt" "$root/installer/GPUI-NOTICES.txt" \
    "$root/components/browser-shell/src/GPUI-LICENSE.txt" "$root/components/browser-shell/src/RUSTIUM-LICENSE.txt" "$meta/"
icon="$stage/usr/share/pixmaps"
mkdir -p "$icon"
convert "$root/installer/waypoint.ico[6]" "$icon/$pkg.png"
cat > "$stage/usr/share/applications/$pkg.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Waypoint Browser
Comment=Browse public test pages with Rustium
Icon=$pkg
Exec=$pkg
Terminal=false
Categories=Network;WebBrowser;
Actions=Private;

[Desktop Action Private]
Name=New private window
Exec=$pkg --private
DESKTOP
cat > "$stage/DEBIAN/control" <<CONTROL
Package: $pkg
Version: 0.6.0
Architecture: amd64
Maintainer: Waypoint Browser <pramit-maity@users.noreply.github.com>
Section: web
Priority: optional
Installed-Size: $(du -sk "$stage/usr" | cut -f1)
Depends: libc6 (>= 2.39), libgcc-s1, libxcb1, libxkbcommon0, libxkbcommon-x11-0, libvulkan1, libfontconfig1, ca-certificates, libwebkit2gtk-4.1-0, libgtk-3-0t64 | libgtk-3-0, libglib2.0-0t64 | libglib2.0-0, libx11-6
Recommends: xdg-desktop-portal, xdg-utils
Description: Waypoint GPUI desktop preview with Rustium
 Experimental browser for public test pages on Linux with X11 or XWayland.
 Requires a working Vulkan driver. The profile is shared with Waypoint.
CONTROL
chmod 755 "$stage" "$stage/DEBIAN"
dpkg-deb --root-owner-group -Zxz -z1 --threads-max=3 --build "$stage" "$dest/Waypoint-GPUI-0.6.0-amd64.deb"
