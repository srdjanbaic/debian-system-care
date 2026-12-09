#!/bin/sh
set -eu
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
PKG="$ROOT/debian-system-care-package"

for file in main.py antivirus.py firewall.py monitor.py cleanup.py updater.py settings.py notifier.py; do
    install -m 0644 "$ROOT/$file" "$PKG/usr/lib/debian-system-care/$file"
done
chmod 0755 "$PKG/usr/bin/debian-system-care"
chmod g-s "$PKG/DEBIAN"
chmod 0755 "$PKG/DEBIAN"
mkdir -p "$ROOT/dist"
dpkg-deb --root-owner-group --build "$PKG" "$ROOT/dist/debian-system-care_2.2.2_all.deb"
echo "Built: $ROOT/dist/debian-system-care_2.2.2_all.deb"
