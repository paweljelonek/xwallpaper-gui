# xwallpaper-gui 🖼️

A modern, lightweight Python GUI for [xwallpaper](https://github.com/stoeckmann/xwallpaper). Easily manage different wallpapers across multiple monitors with persistence and system tray support.

## 📖 About

This project was created due to the lack of a simple tool for setting different wallpapers across multiple monitors. I use **Linux Mint 21.3 Cinnamon**, and none of the previously available solutions worked correctly on this specific distribution. The only effective tool turned out to be [xwallpaper](https://github.com/stoeckmann/xwallpaper), which is a command-line utility.

While changing wallpapers via the terminal is fast, it has its downsides. That is why I decided to create a graphical user interface (GUI) for this excellent tool.

### ✨ Features
- **Native GTK3 Interface**: Beautiful, fast, and fully integrated with your desktop theme.
- **Multi-Monitor Support**: Automatically detects all connected displays via XRandR.
- **Per-Monitor Styling**: Set individual wallpapers with different scaling modes (stretch, zoom, center, tile, max).
- **Live Preview**: See a thumbnail of your wallpaper before applying.
- **System Tray Integration**: Runs quietly in the background using a pure GTK3 native tray icon.
- **Persistence**: Remembers your wallpaper paths and settings between reboots.
- **Autostart**: Built-in option to launch minimized to tray when your system starts, with a separate toggle to automatically apply your saved wallpapers on startup.
- **Update Notifications**: Lets you know when a new release is available (can be disabled).
- **Single Instance**: Prevents multiple windows; clicking the tray or launching again brings the existing window to focus.

### ✅ Compatibility

| Distribution | Session | Status |
|---|---|---|
| Linux Mint 21.3 Cinnamon | X11 | ✅ Tested, works |
| Linux Mint 22.3 Cinnamon | X11 | ✅ Tested, works |
| Any distribution | Wayland | ❌ Not supported |

It should also work on other Debian/Ubuntu-based distributions running an X11 session, but these have not been tested.

**Why not Wayland?** `xwallpaper` sets the wallpaper on the X11 root window, which does not exist under Wayland - the compositor draws the background itself. Monitor detection (`xrandr`) and the tray icon (`Gtk.StatusIcon`) are X11-only as well. Linux Mint Cinnamon uses X11 by default; if you enabled the experimental Wayland session, pick **Cinnamon** (not *Cinnamon on Wayland*) on the login screen. You can check your current session with `echo $XDG_SESSION_TYPE`.

## 🚀 Installation

> Requires an **X11** session - see [Compatibility](#-compatibility).

### Option 1 - `.deb` package (recommended)

Download `xwallpaper-gui_<version>_all.deb` from [Releases](https://github.com/paweljelonek/xwallpaper-gui/releases) and install it:

```bash
sudo apt install ./xwallpaper-gui_*_all.deb
```

`apt` pulls in `xwallpaper` and the GTK3 Python bindings automatically. The app then shows up in the menu as **xwallpaper gui** and can be started from a terminal with `xwallpaper-gui`.

> The note `Download is performed unsandboxed as root ...` shown by `apt` for local files is harmless.

### Option 2 - Run from source

The GTK3 Python bindings come preinstalled on Linux Mint Cinnamon, so usually only `xwallpaper` is missing. There are **no pip dependencies**.

```bash
sudo apt install xwallpaper x11-xserver-utils python3-gi gir1.2-gtk-3.0 gir1.2-gdkpixbuf-2.0
git clone https://github.com/paweljelonek/xwallpaper-gui
cd xwallpaper-gui
./main.py
```

`main.py` runs with the system Python (`/usr/bin/python3`), so no virtual environment is needed.

## 🔄 Updates

The app checks GitHub for a newer release once a day on startup and shows a notification bar with a **Download** button when one is available. You can also check manually via **Help → Check for Updates**. The automatic check can be turned off in **Preferences → Check for updates on startup** - it is the only network request the app makes.

- **`.deb` package:** download the new `.deb` and install it the same way - `apt` upgrades the existing installation and keeps your settings:
  ```bash
  sudo apt install ./xwallpaper-gui_<new-version>_all.deb
  ```
- **From source:** `git pull` in the cloned directory.

## 🗑️ Uninstall

### `.deb` package

```bash
sudo apt remove xwallpaper-gui
```

### From source

A source checkout installs nothing system-wide - it is just a directory:

```bash
# 1. Disable "Run on System Startup" in the app, or remove the entry manually:
rm -f ~/.config/autostart/xwallpaper-gui.desktop
# 2. Quit the app (tray icon -> Exit) and delete the cloned directory:
rm -rf /path/to/xwallpaper-gui
```

### Optional cleanup (both methods)

```bash
rm -rf ~/.config/xwallpaper-gui   # your settings
sudo apt remove xwallpaper        # only if nothing else needs it
```

> ⚠️ **Do not remove `python3-gi`, `gir1.2-gtk-3.0` or `gir1.2-gdkpixbuf-2.0`.** They are part of the Cinnamon desktop itself (`cinnamon-session`, `xapps-common`, `slick-greeter`, ...) and removing them would uninstall large parts of your desktop.

### Switching from source to `.deb`

Just install the `.deb` package - both can coexist, share the same settings in `~/.config/xwallpaper-gui/`, and the autostart entry is updated automatically on the first start of the packaged version. Afterwards you can delete the cloned directory.

## 🛠 Usage

```bash
xwallpaper-gui   # installed from .deb
./main.py        # from source
```

### Command Line Arguments
- `--startup`: Starts the application minimized to the system tray. This is used by the autostart feature.

### Configuration
Settings are stored in `~/.config/xwallpaper-gui/config.json`.

## 🧑‍💻 Development

### Virtual Environment


A virtual environment is only needed for development tools such as `pytest` - the app itself has no pip dependencies. If you use one, you must give it access to the system `gi` package so Python can find the GTK3 libraries. Pick whichever tool you prefer:

**Option A - `venv`** (recommended)

```bash
/usr/bin/python3 -m venv --system-site-packages venv
source venv/bin/activate
```

> The venv must use the **system** Python (`/usr/bin/python3`), because the system `gi` package ships a compiled extension built only for that Python version. A bare `python3` may resolve to a pyenv/other interpreter and fail with `cannot import name '_gi' from partially initialized module 'gi'`.

**Option B - `pyenv`**

```bash
# the version MUST match the system Python - check with: /usr/bin/python3 -V
# e.g. 3.10 on Linux Mint 21.x (install it first if needed: pyenv install 3.10)
pyenv virtualenv 3.10 xwallpaper-gui
pyenv local xwallpaper-gui
echo "/usr/lib/python3/dist-packages" > "$(python -c 'import site; print(site.getsitepackages()[0])')/system-gi.pth"
```

**Option C - `uv`** (experimental)

[`uv`](https://github.com/astral-sh/uv) is an extremely fast Python package and project manager written in Rust, developed by [Astral](https://astral.sh/). It's a drop-in replacement for `pip`, `venv`, `pyenv` and more. See the full documentation at https://docs.astral.sh/uv/.

`uv` can pull in the system packages directly with `--system-site-packages`, so no `.pth` trick is needed. Point it at the system Python explicitly, otherwise it may pick a pyenv or uv-managed interpreter of a different version:

```bash
uv venv --python /usr/bin/python3 --system-site-packages
source .venv/bin/activate
```

### Running tests

```bash
pip install -r requirements-dev.txt
python -m pytest
```

### Building the `.deb` package

```bash
./packaging/build-deb.sh
# -> dist/xwallpaper-gui_<version>_all.deb (+ .sha256)
```

The version is taken from `VERSION` in `src/info.py` - bump it for every release, otherwise `apt` will not treat the new package as an upgrade. Add a matching entry at the top of `packaging/changelog` (Debian format, shipped as `changelog.gz`) and `CHANGELOG.md` - the build fails if `packaging/changelog` does not start with the current version.

## 🗺️ Roadmap

- [x] `.deb` package for easier installation.
- [x] Update notifications.
- [ ] Support for all Linux Mint desktop environments (MATE, Xfce).
- [ ] Testing on other Debian/Ubuntu-based distributions running X11.
- [ ] Drag-and-drop support for images.

## 🤝 Contributing

Contributions are welcome! If you have ideas for improvements or find a bug:
1. Open an Issue to discuss the change.
2. Fork the repo and submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---
Created with ❤️ for the Linux Mint community.