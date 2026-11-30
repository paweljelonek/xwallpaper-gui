#!/bin/sh
# Builds an architecture-independent .deb package into dist/
set -eu
umask 022

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
NAME="xwallpaper-gui"
VERSION="$(cd "$ROOT/src" && python3 -c 'import info; print(info.VERSION)')"
MAINTAINER="Paweł Jelonek <dev@jazzcat.pl>"

case "$VERSION" in
    [0-9]*) ;;
    *) echo "error: VERSION in src/info.py must start with a digit, got '$VERSION'" >&2; exit 1 ;;
esac

CHANGELOG_VERSION="$(sed -n '1s/^[^(]*(\([^)]*\)).*/\1/p' "$ROOT/packaging/changelog")"
if [ "$CHANGELOG_VERSION" != "$VERSION" ]; then
    echo "error: packaging/changelog starts with '$CHANGELOG_VERSION', expected '$VERSION' - add an entry for this version" >&2
    exit 1
fi

PKG="$ROOT/build/${NAME}_${VERSION}_all"
APP="$PKG/usr/share/$NAME"

rm -rf "$PKG"
mkdir -p "$PKG/DEBIAN" "$APP/src/assets" "$PKG/usr/bin" \
         "$PKG/usr/share/applications" "$PKG/usr/share/pixmaps" "$PKG/usr/share/doc/$NAME"

# Application code (without __pycache__ and other local leftovers)
install -m 755 "$ROOT/main.py" "$APP/main.py"
install -m 644 "$ROOT"/src/*.py "$APP/src/"
install -m 644 "$ROOT"/src/assets/* "$APP/src/assets/"
install -m 644 "$ROOT/LICENSE" "$APP/LICENSE"

# Launcher, menu entry, icon, copyright
cat > "$PKG/usr/bin/$NAME" <<LAUNCHER
#!/bin/sh
exec /usr/bin/python3 /usr/share/$NAME/main.py "\$@"
LAUNCHER
chmod 755 "$PKG/usr/bin/$NAME"
install -m 644 "$ROOT/packaging/$NAME.desktop" "$PKG/usr/share/applications/$NAME.desktop"
install -m 644 "$ROOT/src/assets/icon.png" "$PKG/usr/share/pixmaps/$NAME.png"
install -m 644 "$ROOT/LICENSE" "$PKG/usr/share/doc/$NAME/copyright"
gzip -9n -c "$ROOT/packaging/changelog" > "$PKG/usr/share/doc/$NAME/changelog.gz"
chmod 644 "$PKG/usr/share/doc/$NAME/changelog.gz"

cat > "$PKG/DEBIAN/control" <<CONTROL
Package: $NAME
Version: $VERSION
Section: graphics
Priority: optional
Architecture: all
Depends: python3 (>= 3.8), python3-gi, gir1.2-gtk-3.0, gir1.2-gdkpixbuf-2.0, x11-xserver-utils, xwallpaper
Installed-Size: $(du -sk "$PKG/usr" | cut -f1)
Maintainer: $MAINTAINER
Homepage: https://github.com/paweljelonek/xwallpaper-gui
Description: GTK3 GUI for xwallpaper
 Lightweight GTK3 interface for xwallpaper that sets a different
 wallpaper on each monitor, with system tray icon, autostart and
 persistent settings. Requires an X11 session.
CONTROL

mkdir -p "$ROOT/dist"
# xz instead of the zstd default on newer Ubuntu/Mint - readable by every dpkg version
dpkg-deb -Zxz --build --root-owner-group "$PKG" "$ROOT/dist/${NAME}_${VERSION}_all.deb"
(cd "$ROOT/dist" && sha256sum "${NAME}_${VERSION}_all.deb" > "${NAME}_${VERSION}_all.deb.sha256")
echo "Built: dist/${NAME}_${VERSION}_all.deb"
