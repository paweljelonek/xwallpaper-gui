<p align="center">
  <img src="src/assets/icon.png" alt="xwallpaper-gui icon" width="128">
</p>

<h1 align="center">xwallpaper-gui</h1>

<p align="center">
  A lightweight GTK3 GUI for <a href="https://github.com/stoeckmann/xwallpaper">xwallpaper</a> - set a different wallpaper on each monitor in an X11 session.
</p>

<p align="center">
  <a href="https://github.com/paweljelonek/xwallpaper-gui/releases/latest"><img src="https://img.shields.io/github/v/release/paweljelonek/xwallpaper-gui" alt="Latest release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/paweljelonek/xwallpaper-gui" alt="License: MIT"></a>
</p>

<p align="center">
  <img src="docs/screenshot.png" alt="xwallpaper-gui main window with two monitors configured" width="800">
</p>

> [!IMPORTANT]
> **X11 only.** The app does not work under Wayland - see [Compatibility](#-compatibility).

## ✨ Features

- **Multi-monitor** - detects all connected displays via XRandR.
- **Per-monitor wallpapers** with scaling modes: stretch, zoom, center, tile, max.
- **Thumbnail preview** before applying.
- **System tray** - runs in the background; launching it again focuses the existing window.
- **Autostart** - starts minimized to tray and can re-apply your wallpapers on login.
- **Update notifications** when a new release is available (can be disabled).
- Settings are kept in `~/.config/xwallpaper-gui/`.

## ✅ Compatibility

| Distribution | Session | Status |
|---|---|---|
| Linux Mint 21.3 Cinnamon | X11 | ✅ Tested |
| Linux Mint 22.3 Cinnamon | X11 | ✅ Tested |
| Any distribution | Wayland | ❌ Not supported |

Other Debian/Ubuntu-based distributions with an X11 session should work but have not been tested.

**Why X11 only?** Everything the app relies on is X11-specific:
- `xwallpaper` draws the wallpaper on the X11 root window, which does not exist under Wayland - there the compositor draws the background itself.
- Monitors are detected with `xrandr`.
- The tray icon uses `Gtk.StatusIcon` (X11 system tray).

Check your session with `echo $XDG_SESSION_TYPE` - it must print `x11`. On Linux Mint Cinnamon X11 is the default; if you switched to Wayland, pick **Cinnamon** (not *Cinnamon on Wayland*) on the login screen.

## 🚀 Installation

Requires an **X11** session.

Download `xwallpaper-gui_<version>_all.deb` from the [latest release](https://github.com/paweljelonek/xwallpaper-gui/releases/latest) and install it:

```bash
sudo apt install ./xwallpaper-gui_*_all.deb
```

`apt` installs all dependencies (including `xwallpaper`) automatically. Start the app from the menu (**xwallpaper gui**) or with `xwallpaper-gui`.

To **update**, install a newer `.deb` the same way - your settings are kept.

To **uninstall**:

```bash
sudo apt remove xwallpaper-gui
rm -rf ~/.config/xwallpaper-gui   # optional: remove your settings
```

<details>
<summary><b>Alternative: run from source with Python</b></summary>

No pip packages are needed - only system packages:

```bash
sudo apt install xwallpaper x11-xserver-utils python3-gi gir1.2-gtk-3.0 gir1.2-gdkpixbuf-2.0
git clone https://github.com/paweljelonek/xwallpaper-gui
cd xwallpaper-gui
./main.py
```

Use the system Python (`/usr/bin/python3`, which `./main.py` does). Update with `git pull`. To remove, turn off autostart in the app and delete the directory.

</details>

## 🛠 Usage

- `xwallpaper-gui --startup` - start minimized to tray (used by autostart).
- **Preferences** - autostart, apply wallpapers on startup, update check.
- **Help → Check for Updates** - manual update check. This is the only network request the app makes.

## 🧑‍💻 Development

```bash
/usr/bin/python3 -m venv --system-site-packages venv   # system Python is required for the gi bindings
source venv/bin/activate
pip install -r requirements-dev.txt
python -m pytest
```

Build the package with `./packaging/build-deb.sh` (output in `dist/`). For a new release bump `VERSION` in `src/info.py` and add matching entries to `packaging/changelog` and [CHANGELOG.md](CHANGELOG.md).

## 📄 License

[MIT](LICENSE). This app is a frontend for [xwallpaper](https://github.com/stoeckmann/xwallpaper) by Tobias Stoeckmann.
