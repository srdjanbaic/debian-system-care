#!/bin/sh
set -eu
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
APPDIR="$ROOT/build/AppDir"
TOOLS="$ROOT/build/tools"
TOOL="$TOOLS/appimagetool-x86_64.AppImage"

if [ "$(uname -m)" != "x86_64" ]; then
    echo "This AppImage build script currently targets x86_64." >&2
    exit 1
fi

mkdir -p "$APPDIR/usr/lib/debian-system-care" "$APPDIR/usr/share/icons/hicolor/scalable/apps" "$TOOLS" "$ROOT/dist"
for file in main.py antivirus.py firewall.py monitor.py cleanup.py updater.py settings.py notifier.py; do
    install -m 0644 "$ROOT/$file" "$APPDIR/usr/lib/debian-system-care/$file"
done
cp "$ROOT/debian-system-care-package/usr/share/icons/hicolor/scalable/apps/debian-system-care.svg" \
   "$APPDIR/usr/share/icons/hicolor/scalable/apps/debian-system-care.svg"
cp "$ROOT/debian-system-care-package/usr/share/icons/hicolor/256x256/apps/debian-system-care.png" \
   "$APPDIR/debian-system-care.png"
cat > "$APPDIR/debian-system-care.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Debian System Care
Comment=System maintenance and security manager
Exec=debian-system-care
Icon=debian-system-care
Terminal=false
Categories=System;Settings;Utility;
DESKTOP
cat > "$APPDIR/AppRun" <<'APPRUN'
#!/bin/sh
HERE="$(dirname "$(readlink -f "$0")")"
export PYTHONPATH="$HERE/usr/lib/debian-system-care${PYTHONPATH:+:$PYTHONPATH}"
exec /usr/bin/python3 "$HERE/usr/lib/debian-system-care/main.py" "$@"
APPRUN
chmod 755 "$APPDIR/AppRun"

if [ ! -x "$TOOL" ]; then
    echo "Downloading official AppImageKit appimagetool..."
    if command -v curl >/dev/null 2>&1; then
        curl -fL --retry 3 -o "$TOOL" \
          https://github.com/AppImage/AppImageKit/releases/download/continuous/appimagetool-x86_64.AppImage
    elif command -v wget >/dev/null 2>&1; then
        wget -O "$TOOL" \
          https://github.com/AppImage/AppImageKit/releases/download/continuous/appimagetool-x86_64.AppImage
    else
        echo "Install curl or wget first." >&2
        exit 1
    fi
    chmod +x "$TOOL"
fi
APPIMAGE_EXTRACT_AND_RUN=1 ARCH=x86_64 "$TOOL" "$APPDIR" "$ROOT/dist/Debian-System-Care-2.2.2-x86_64.AppImage"
echo "Built: $ROOT/dist/Debian-System-Care-2.2.2-x86_64.AppImage"
echo "Note: GTK, python3-apt, ClamAV, UFW and pkexec are host dependencies."
