# Changelog

All notable changes to this project are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and the project uses [Semantic Versioning](https://semver.org/).

## [0.9.0] - 2026-11-30

First public release (public preview).

### Added
- Native GTK3 interface for [xwallpaper](https://github.com/stoeckmann/xwallpaper).
- Multi-monitor support with automatic display detection via XRandR.
- Per-monitor wallpapers with scaling modes: stretch, zoom, center, tile, max.
- Thumbnail preview before applying.
- System tray icon; single instance - launching again focuses the existing window.
- Persistent settings in `~/.config/xwallpaper-gui/`.
- Autostart (minimized to tray) with a separate "Apply wallpapers on startup" toggle.
- Update notifications based on GitHub releases (once a day on startup, can be disabled; manual check in Help > Check for Updates).
- `.deb` package (`Architecture: all`).

### Known limitations
- Works only in an X11 session - Wayland is not supported.
- Tested on Linux Mint 21.3 and 22.3 Cinnamon only.

[0.9.0]: https://github.com/paweljelonek/xwallpaper-gui/releases/tag/v0.9.0
