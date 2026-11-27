#!/usr/bin/env python3
"""Switch the active K.G.L.W. Bootlegger Tour Pressing.

Usage:
  bootlegger-switch <slug>      Switch to a specific pressing (e.g. berlin-25)
  bootlegger-switch --next      Cycle to the next tour stop
  bootlegger-switch --prev      Cycle to the previous tour stop
  bootlegger-switch --random    Spin a random pressing (different from current)
  bootlegger-switch --list      List all available tour pressings
  bootlegger-switch --current   Print the current pressing slug
"""

from __future__ import annotations

import fcntl
import json
import os
import random
import subprocess
import sys
from pathlib import Path

HUB_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(HUB_DIR))

from build import build_theme  # noqa: E402
from catalog import DEFAULT_STOP, STATE_DIR, STOPS, STOPS_BY_SLUG, THEME_DIR  # noqa: E402

STOP_FILE = STATE_DIR / "active-stop.txt"
LOCK_FILE = STATE_DIR / ".switch.lock"
CURRENT_THEME = Path.home() / ".local/state/omarchy/current/theme.name"


def read_current_slug() -> str:
    try:
        s = STOP_FILE.read_text().strip()
        if s in STOPS_BY_SLUG:
            return s
    except OSError:
        pass
    return DEFAULT_STOP


def wallpaper_for(slug: str) -> Path:
    for idx, s in enumerate(STOPS, 1):
        if s.slug == slug:
            for ext in (".webp", ".png"):
                p = THEME_DIR / "backgrounds" / f"{idx:02d}-{s.slug}{ext}"
                if p.exists():
                    return p
            return THEME_DIR / "backgrounds" / f"{idx:02d}-{s.slug}.webp"
    raise KeyError(slug)


def set_background(wp: Path) -> None:
    """Apply the exact tour stop wallpaper via Omarchy's own bg-set command."""
    if not wp.exists():
        return
    # Try native omarchy-theme-bg-set / omarchy theme bg set first
    for cmd in (
        ["omarchy", "theme", "bg", "set", str(wp)],
        ["omarchy-theme-bg-set", str(wp)],
    ):
        try:
            r = subprocess.run(cmd, capture_output=True, text=True, timeout=10)
            if r.returncode == 0:
                return
        except (OSError, subprocess.SubprocessError):
            continue


def trigger_stamp(slug: str) -> None:
    try:
        subprocess.Popen(
            ["omarchy-shell", "bootlegger", "stamp", slug],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
    except OSError:
        pass


def apply_stop(slug: str, silent_stamp: bool = False) -> None:
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    with LOCK_FILE.open("w") as lf:
        fcntl.flock(lf, fcntl.LOCK_EX)
        stop = build_theme(slug)
        STOP_FILE.write_text(stop.slug + "\n")
        wp = wallpaper_for(stop.slug)

        # Ensure staged wallpaper ordering puts the active stop first if Omarchy picks [0]
        # while keeping all 10 wallpapers browsable via `omarchy theme bg next`.
        r = subprocess.run(
            ["omarchy", "theme", "set", "bootlegger"],
            capture_output=True,
            text=True,
            timeout=25,
        )
        if r.returncode != 0:
            sys.stderr.write(r.stderr or "omarchy theme set bootlegger failed\n")
            sys.exit(r.returncode)

        # Explicitly pin this stop's gatefold wallpaper
        set_background(wp)

        # Update GNOME accent color if running under Bootlegger
        try:
            subprocess.run(
                ["gsettings", "set", "org.gnome.desktop.interface", "accent-color", stop.gnome_accent],
                capture_output=True,
                timeout=5,
            )
        except (OSError, subprocess.SubprocessError):
            pass

        if not silent_stamp:
            trigger_stamp(stop.slug)


def main() -> None:
    args = sys.argv[1:]
    if not args or args[0] in ("-h", "--help"):
        print(__doc__.strip())
        return

    cmd = args[0]
    if cmd == "--list":
        cur = read_current_slug()
        for idx, s in enumerate(STOPS, 1):
            mark = "*" if s.slug == cur else " "
            print(f"{mark} {idx:02d}. {s.slug:20s}  {s.catalog_no}  {s.title:30s} ({s.artist})")
        return

    if cmd == "--current":
        print(read_current_slug())
        return

    if cmd == "--json":
        print(json.dumps({"current": read_current_slug(), "stops": [s.slug for s in STOPS]}))
        return

    slugs = [s.slug for s in STOPS]
    cur = read_current_slug()
    idx = slugs.index(cur) if cur in slugs else 0

    if cmd == "--next":
        target = slugs[(idx + 1) % len(slugs)]
    elif cmd == "--prev":
        target = slugs[(idx - 1) % len(slugs)]
    elif cmd == "--random":
        pool = [s for s in slugs if s != cur]
        target = random.choice(pool)
    elif cmd in STOPS_BY_SLUG:
        target = cmd
    else:
        sys.stderr.write(f"Unknown stop or flag '{cmd}'. Run `bootlegger-switch --list`.\n")
        sys.exit(2)

    silent = "--no-stamp" in args
    apply_stop(target, silent_stamp=silent)
    print(target)


if __name__ == "__main__":
    main()
