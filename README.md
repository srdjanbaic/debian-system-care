# Debian System Care 2.2.2

Debian System Care is a GTK 3 desktop utility for Debian-based Linux systems. It combines package maintenance, system information, ClamAV scanning and UFW firewall controls.

## What's new in 2.2.2

- Fixed oversized application logo in the GTK header bar by loading a 36×36 scaled pixbuf.
- Kept the separate panel/tray icon unchanged.

- Added a GTK panel/tray icon with Open and Quit actions. Closing the main window hides it to the panel; use the tray menu to quit.
- Added live antivirus progress based on the number of files ClamAV reports as scanned, plus current-file and threat counts.
- Added a stop-scan request that also works while the initial file count is being collected.
- Centralized application name, version, icon and project URL in `settings.py`.
- Added an application icon in scalable SVG and 256-pixel PNG formats and refreshed the Debian package scripts.
- The Debian package installs ClamAV, freshclam and UFW through package dependencies.

## Features

- Debian version, kernel, architecture and hostname overview
- APT update checks and update installation
- APT cache cleanup, autoremove preview and thumbnail cleanup
- ClamAV directory scanning with progress and stop control
- UFW status, enable and disable controls
- Activity log and desktop notifications

## Requirements

On Debian 13, the `.deb` package installs these dependencies automatically:

- Python 3, `python3-apt`, `python3-gi`, GTK 3
- ClamAV and `clamav-freshclam`
- UFW, `pkexec` and `libnotify-bin`

## Build the Debian package

```bash
git clone https://github.com/srdjanbaic/debian-system-care.git
cd debian-system-care
./build-deb.sh
```

The package is created at `dist/debian-system-care_2.2.2_all.deb`.

Install it with:

```bash
sudo apt install ./dist/debian-system-care_2.2.2_all.deb
```

## Build the AppImage

The AppImage build script downloads the official `appimagetool` if it is not already present:

```bash
./build-appimage.sh
```

The resulting file is `dist/Debian-System-Care-2.2.2-x86_64.AppImage`.

**AppImage dependency note:** this build uses the host's `/usr/bin/python3` and system GTK/Python modules rather than bundling a complete Linux runtime. It therefore requires the same runtime dependencies as the Debian package. On Debian, install them with:

```bash
./install-appimage-dependencies.sh
```

For running AppImages on Debian 13, `libfuse2t64` is included in that dependency script. If FUSE is unavailable, try `APPIMAGE_EXTRACT_AND_RUN=1 ./dist/Debian-System-Care-2.2.2-x86_64.AppImage`.

## Panel icon (MATE)

The application uses GTK's status icon interface, which is supported by the XFCE panel when a **Notification Area** item is present. Add it from Panel → Add New Items → Notification Area. Some XFCE setups use the **Status Notifier Plugin** instead; enable the notification-area compatibility item if the icon does not appear. The normal application launcher icon is installed separately in the hicolor icon theme.

Closing the main window hides the application to the panel. Choose **Quit** from the tray menu to exit completely.

## Firewall safety

UFW is installed as a package dependency, but this installer does **not** silently enable the firewall. The user can enable it from the application after reviewing the confirmation dialog. This avoids unexpectedly changing network access during installation.

## Antivirus notes

The progress bar is based on ClamAV's verbose per-file output compared with a preliminary count of regular files. It is an estimate: unreadable, changing, excluded or unsupported files can make the final count differ. The application reports ClamAV errors and does not automatically delete detected files.

ClamAV signature updates are handled by the `clamav-freshclam` package/service. If signatures are not current, check the `clamav-freshclam` service and network connectivity.

## Project

https://github.com/srdjanbaic/debian-system-care

## License

MIT. See [LICENSE](LICENSE).
