#!/usr/bin/env python3
"""Bootlegger reversible desktop integration (pre/post theme-set hooks).

Hook ordering relative to existing desktop helpers:
  85-fathom       (pre)
  86-bootlegger   (pre)   -> if leaving bootlegger, restore user bar/GTK/prefs
                             if entering bootlegger, snapshot current bar/GTK/prefs
  90-golden-gate          -> macOS 27 helper
  97-fathom       (post)
  98-bootlegger   (post)  -> if entering bootlegger, install Bootlegger bar slot,
                             enable ebreen.bootlegger-stage service, point GTK CSS.

Re-applying `bootlegger` while already inside `bootlegger` (e.g. switching live
tour stops via `bootlegger-switch`) preserves any bar edits the user made and
only updates GTK CSS + GNOME accent color.
"""

from __future__ import annotations

import copy
import fcntl
import json
import os
import subprocess
import sys
from pathlib import Path

HOME = Path.home()
CONFIG = HOME / ".config"
SHELL = CONFIG / "omarchy/shell.json"
HUB = CONFIG / "omarchy/bootlegger"
PLUGINS = CONFIG / "omarchy/plugins"
THEME_DIR = CONFIG / "omarchy/themes/bootlegger"
STATE_DIR = HOME / ".local/state/omarchy/bootlegger"
STATE = STATE_DIR / "desktop.json"
LOCK = STATE_DIR / ".desktop.lock"
THEME_NAME = HOME / ".local/state/omarchy/current/theme.name"
THEME = "bootlegger"

CSS_TARGETS = {
    CONFIG / "gtk-3.0/gtk.css": THEME_DIR / "gtk-3.0.css",
    CONFIG / "gtk-4.0/gtk.css": THEME_DIR / "gtk.css",
}
PREF_KEY = "org.gnome.desktop.interface accent-color"
SECTIONS = ("left", "centerBegin", "center", "centerEnd", "right")
RETIRED_LEFT = {"ebreen.fathom", "ebreen.apple-menu", "ebreen.menu", "omarchy.workspaces", "ebreen.spaces"}


def write_atomic(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_text(text)
    os.replace(tmp, path)


def read_json(path: Path) -> dict | None:
    try:
        data = json.loads(path.read_text())
        return data if isinstance(data, dict) else None
    except (OSError, ValueError):
        return None


def gsettings_get(key: str) -> str | None:
    try:
        r = subprocess.run(["gsettings", "get", *key.split()], capture_output=True, text=True, timeout=5)
        return r.stdout.strip() if r.returncode == 0 and r.stdout.strip() else None
    except (OSError, subprocess.SubprocessError):
        return None


def gsettings_set(key: str, value: str) -> None:
    try:
        subprocess.run(["gsettings", "set", *key.split(), value], capture_output=True, timeout=5)
    except (OSError, subprocess.SubprocessError):
        pass


def current_theme() -> str:
    try:
        return THEME_NAME.read_text().strip()
    except OSError:
        return ""


def active_stop_gnome_accent() -> str:
    sys.path.insert(0, str(HUB))
    try:
        from catalog import DEFAULT_STOP, STOPS_BY_SLUG
        slug = (STATE_DIR / "active-stop.txt").read_text().strip() if (STATE_DIR / "active-stop.txt").exists() else DEFAULT_STOP
        return STOPS_BY_SLUG.get(slug, STOPS_BY_SLUG[DEFAULT_STOP]).gnome_accent
    except Exception:
        return "green"


def ensure_stage_plugin(shell_cfg: dict) -> None:
    plugins = shell_cfg.setdefault("plugins", [])
    if not any(isinstance(p, dict) and p.get("id") == "ebreen.bootlegger-stage" for p in plugins):
        plugins.append({"id": "ebreen.bootlegger-stage"})


def apply_bootlegger_bar(shell_cfg: dict) -> None:
    bar = shell_cfg.setdefault("bar", {})
    layout = bar.setdefault("layout", {})
    left = [e for e in (layout.get("left") or []) if isinstance(e, dict) and e.get("id") not in RETIRED_LEFT]

    # Put Omarchy menu + Bootlegger Record Crate cleanly at the left of the bar
    if not any(e.get("id") == "omarchy.menu" for e in left):
        left.insert(0, {"id": "omarchy.menu"})
    if not any(e.get("id") == "ebreen.bootlegger" for e in left):
        insert_at = 1 if left and left[0].get("id") == "omarchy.menu" else 0
        left.insert(insert_at, {"id": "ebreen.bootlegger"})
    ws_id = "ebreen.soundings" if (PLUGINS / "ebreen.soundings/manifest.json").exists() else "omarchy.workspaces"
    if not any(e.get("id") == ws_id for e in left):
        idx = next((i for i, e in enumerate(left) if e.get("id") == "ebreen.bootlegger"), 0) + 1
        left.insert(idx, {"id": ws_id})

    layout["left"] = left
    ensure_stage_plugin(shell_cfg)


def apply_gtk_css() -> None:
    for dest, src in CSS_TARGETS.items():
        if src.exists():
            write_atomic(dest, f'@import url("file://{src}");\n')


def snapshot_outside() -> dict:
    shell_cfg = read_json(SHELL) or {}
    gtk_saved = {}
    for dest in CSS_TARGETS:
        gtk_saved[str(dest)] = dest.read_text() if dest.exists() else None
    return {
        "bar": copy.deepcopy(shell_cfg.get("bar")),
        "gtk": gtk_saved,
        "accent": gsettings_get(PREF_KEY),
    }


def restore_outside(state: dict) -> None:
    shell_cfg = read_json(SHELL)
    if shell_cfg is not None and isinstance(state.get("bar"), dict):
        # Restore saved bar layout while preserving any newly added right-side widgets
        shell_cfg["bar"] = state["bar"]
        write_atomic(SHELL, json.dumps(shell_cfg, indent=2) + "\n")

    for dest_str, content in (state.get("gtk") or {}).items():
        dest = Path(dest_str)
        if content is None:
            try:
                dest.unlink(missing_ok=True)
            except OSError:
                pass
        else:
            write_atomic(dest, content)

    accent = state.get("accent")
    if accent:
        gsettings_set(PREF_KEY, accent.strip("'\""))


def run(phase: str, target_theme: str) -> None:
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    with LOCK.open("w") as lf:
        fcntl.flock(lf, fcntl.LOCK_EX)
        inside = STATE.exists()

        if phase == "pre":
            if target_theme == THEME:
                if not inside:
                    write_atomic(STATE, json.dumps(snapshot_outside(), indent=2) + "\n")
            else:
                if inside:
                    state = read_json(STATE)
                    if state:
                        restore_outside(state)
                    STATE.unlink(missing_ok=True)

        elif phase == "post":
            if target_theme != THEME:
                return
            if current_theme() and current_theme() != THEME:
                return
            if not inside:
                write_atomic(STATE, json.dumps(snapshot_outside(), indent=2) + "\n")
            shell_cfg = read_json(SHELL)
            if shell_cfg is not None:
                before = json.dumps(shell_cfg, sort_keys=True)
                apply_bootlegger_bar(shell_cfg)
                if json.dumps(shell_cfg, sort_keys=True) != before:
                    write_atomic(SHELL, json.dumps(shell_cfg, indent=2) + "\n")
            apply_gtk_css()
            gsettings_set(PREF_KEY, active_stop_gnome_accent())


if __name__ == "__main__":
    if len(sys.argv) >= 3:
        run(sys.argv[1], sys.argv[2])
