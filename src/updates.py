import json
import re
import urllib.request

RELEASES_API = "https://api.github.com/repos/paweljelonek/xwallpaper-gui/releases/latest"
CHECK_INTERVAL = 24 * 60 * 60  # seconds between automatic checks


def parse_version(text):
    """'v1.2.3' / '1.2.3' -> (1, 2, 3); anything else -> None."""
    match = re.match(r'^v?(\d+(?:\.\d+)*)$', text.strip())
    if not match:
        return None
    return tuple(int(part) for part in match.group(1).split("."))


def is_newer(latest, current):
    latest_v = parse_version(latest)
    current_v = parse_version(current)
    if latest_v is None or current_v is None:
        return False
    # Pad so that 1.0 == 1.0.0
    length = max(len(latest_v), len(current_v))
    latest_v += (0,) * (length - len(latest_v))
    current_v += (0,) * (length - len(current_v))
    return latest_v > current_v


def fetch_latest_release(timeout=5):
    """Returns (version, page_url) of the latest GitHub release.
    Raises OSError / ValueError on network or parsing problems."""
    request = urllib.request.Request(
        RELEASES_API,
        headers={"Accept": "application/vnd.github+json", "User-Agent": "xwallpaper-gui"},
    )
    with urllib.request.urlopen(request, timeout=timeout) as response:
        data = json.load(response)
    tag = data.get("tag_name", "")
    if parse_version(tag) is None:
        raise ValueError(f"Unexpected release tag: {tag!r}")
    return tag.lstrip("v"), data.get("html_url", "")
