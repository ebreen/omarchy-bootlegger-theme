#!/usr/bin/env python3
"""King Gizzard & The Lizard Wizard — Bootlegger Tour Catalog & Palettes.

Every tour stop pairs an official Bootlegger live release cover artwork
(openly licensed under the K.G.L.W. Bootlegger program) with a curated
screenprint spot-ink palette tuned for WCAG AA readability on dark vinyl ink.
"""

from dataclasses import dataclass
from pathlib import Path

HUB_DIR = Path.home() / ".config/omarchy/bootlegger"
COVERS_DIR = HUB_DIR / "covers"
THUMBS_DIR = HUB_DIR / "thumbs"
THEME_DIR = Path.home() / ".config/omarchy/themes/bootlegger"
STATE_DIR = Path.home() / ".local/state/omarchy/bootlegger"

# Shared archival vinyl-substrate neutrals (consistent across all stops so
# switching tour stops re-inks the desktop without jarring contrast shifts).
SUBSTRATE = {
    "background": "#0a0b0e",
    "dark_background": "#07080a",
    "darker_background": "#040507",
    "lighter_background": "#14161c",
    "surface": "#0e1015",
    "foreground": "#f1ede3",       # warm archival poster paper (~16.5:1 on bg)
    "dark_foreground": "#b8b3a6",  # aged cream ink (~9.4:1 on bg)
    "light_foreground": "#f7f4ec",
    "bright_foreground": "#ffffff",
    "muted": "#878b96",            # graphite newsprint (~5.7:1 on bg)
    "black": "#14161d",
    "bright_black": "#525866",
    "white": "#d8d4c9",
    "bright_white": "#faf8f2",
}


@dataclass(frozen=True)
class TourStop:
    slug: str
    catalog_no: str
    short_label: str
    title: str
    display_line1: str
    display_line2: str
    location: str
    venue: str
    year: str
    artist: str
    cover_file: str
    # Spot-ink palette (all bright enough for WCAG AA >= 4.5:1 on #0a0b0e)
    accent: str          # primary spot ink (border top, active indicators, cursor)
    accent2: str         # secondary spot ink (gradient tail, liquid shader partner)
    wax: str             # tertiary bootlegger highlight (bar active, vinyl label)
    selection: str       # subtle tinted selection bg
    red: str
    bright_red: str
    green: str
    bright_green: str
    yellow: str
    bright_yellow: str
    blue: str
    bright_blue: str
    magenta: str
    bright_magenta: str
    cyan: str
    bright_cyan: str
    orange: str
    brown: str
    gnome_accent: str    # gnome interface accent-color enum
    tracks: tuple[str, ...]
    tagline: str


STOPS: tuple[TourStop, ...] = (
    TourStop(
        slug="red-rocks-22",
        catalog_no="KGLW-BL-01",
        short_label="RED ROCKS '22",
        title="Live At Red Rocks '22",
        display_line1="RED ROCKS",
        display_line2="AMPHITHEATRE '22",
        location="Morrison, CO — USA",
        venue="Red Rocks Amphitheatre · Oct–Nov 2022",
        year="2022",
        artist="Jason Galea",
        cover_file="red-rocks-22.jpg",
        accent="#42f56c",
        accent2="#ff4fc3",
        wax="#ffe145",
        selection="#15321e",
        red="#ff5e6c",
        bright_red="#ff8c96",
        green="#42f56c",
        bright_green="#88ff9f",
        yellow="#ffe145",
        bright_yellow="#ffef8a",
        blue="#66b3ff",
        bright_blue="#99ccff",
        magenta="#ff4fc3",
        bright_magenta="#ff8cd8",
        cyan="#4de8d5",
        bright_cyan="#94f5ea",
        orange="#ff8a47",
        brown="#c48a5a",
        gnome_accent="green",
        tracks=(
            "Mars For The Rich",
            "Magenta Mountain",
            "Inner Cell / Loyalty / Horology",
            "The River",
            "Magma",
        ),
        tagline="NONAGON INFINITY OPENS THE DOOR",
    ),
    TourStop(
        slug="chicago-23",
        catalog_no="KGLW-BL-02",
        short_label="CHICAGO '23",
        title="Live In Chicago '23",
        display_line1="CHICAGO",
        display_line2="SALT SHED '23",
        location="Chicago, IL — USA",
        venue="The Salt Shed · June 11–13, 2023",
        year="2023",
        artist="Jason Galea",
        cover_file="chicago-23.jpg",
        accent="#ff8a3d",
        accent2="#eb57d4",
        wax="#8be34b",
        selection="#331d12",
        red="#ff6363",
        bright_red="#ff9494",
        green="#8be34b",
        bright_green="#b5f285",
        yellow="#ffd15c",
        bright_yellow="#ffe499",
        blue="#6caeff",
        bright_blue="#9cc9ff",
        magenta="#eb57d4",
        bright_magenta="#f590e5",
        cyan="#5ce1d6",
        bright_cyan="#99efe8",
        orange="#ff8a3d",
        brown="#c98850",
        gnome_accent="orange",
        tracks=(
            "Pleura",
            "Nuclear Fusion",
            "Gaia / Motor Spirit",
            "Witchcraft",
            "Evil Death Roll",
        ),
        tagline="CONJURE THE LIZARD WIZARD",
    ),
    TourStop(
        slug="berlin-25",
        catalog_no="KGLW-BL-03",
        short_label="BERLIN '25",
        title="Live in Berlin '25",
        display_line1="BERLIN",
        display_line2="COLUMBIAHALLE '25",
        location="Berlin — Germany",
        venue="Columbiahalle · Nov 10, 2025",
        year="2025",
        artist="Amy Jean",
        cover_file="berlin-25.jpg",
        accent="#ff6b3d",
        accent2="#f5eb3b",
        wax="#5ef268",
        selection="#331710",
        red="#ff5e52",
        bright_red="#ff8f85",
        green="#5ef268",
        bright_green="#9af7a0",
        yellow="#f5eb3b",
        bright_yellow="#faf489",
        blue="#6bb5ff",
        bright_blue="#9ecfff",
        magenta="#f06ce6",
        bright_magenta="#f7a1f0",
        cyan="#5ce6d8",
        bright_cyan="#99f2e9",
        orange="#ff6b3d",
        brown="#c7834e",
        gnome_accent="orange",
        tracks=(
            "Theia / The Silver Cord",
            "Set",
            "Chang'e",
            "Gilgamesh",
            "Extinction",
        ),
        tagline="STARE INTO THE SPIRAL PORTAL",
    ),
    TourStop(
        slug="prague-25",
        catalog_no="KGLW-BL-04",
        short_label="PRAGUE '25",
        title="Live in Prague '25",
        display_line1="PRAGUE",
        display_line2="SAŠAZU '25",
        location="Prague — Czechia",
        venue="SaSaZu · Nov 11, 2025",
        year="2025",
        artist="Amy Jean",
        cover_file="prague-25.jpg",
        accent="#3df279",
        accent2="#52a8ff",
        wax="#ff6354",
        selection="#112e1e",
        red="#ff6354",
        bright_red="#ff968c",
        green="#3df279",
        bright_green="#82f7a9",
        yellow="#ffe054",
        bright_yellow="#ffed99",
        blue="#52a8ff",
        bright_blue="#8cc5ff",
        magenta="#d47aff",
        bright_magenta="#e6adff",
        cyan="#4ce8e0",
        bright_cyan="#8ef2ed",
        orange="#ff8c4a",
        brown="#bd8a5c",
        gnome_accent="green",
        tracks=(
            "Swan Song",
            "Gondii",
            "Intrasport",
            "Magenta Mountain",
            "Kepler-22b",
        ),
        tagline="MOONLIT BOTANICAL SYNTH JAM",
    ),
    TourStop(
        slug="field-of-vision-26",
        catalog_no="KGLW-BL-05",
        short_label="FIELD OF VISION",
        title="Live at Field of Vision II '26",
        display_line1="FIELD OF",
        display_line2="VISION II '26",
        location="Buena Vista, CO — USA",
        venue="Meadow Creek · Aug 2026",
        year="2026",
        artist="Jason Galea",
        cover_file="field-of-vision-26.jpg",
        accent="#6bff4d",
        accent2="#ff47b8",
        wax="#47e5ff",
        selection="#183014",
        red="#ff5e73",
        bright_red="#ff919f",
        green="#6bff4d",
        bright_green="#a3ff91",
        yellow="#ffe84d",
        bright_yellow="#fff294",
        blue="#5eb8ff",
        bright_blue="#94d0ff",
        magenta="#ff47b8",
        bright_magenta="#ff8ad2",
        cyan="#47e5ff",
        bright_cyan="#8fefff",
        orange="#ff9147",
        brown="#c48c58",
        gnome_accent="green",
        tracks=(
            "Self-Immolate",
            "Extinction",
            "Am I In Heaven?",
            "Open Water",
            "Smoke & Mirrors",
        ),
        tagline="COSMIC GATOR TRANSMISSION",
    ),
    TourStop(
        slug="austin-24",
        catalog_no="KGLW-BL-06",
        short_label="AUSTIN '24",
        title="Live in Austin '24",
        display_line1="AUSTIN",
        display_line2="GERMANIA '24",
        location="Austin, TX — USA",
        venue="Germania Insurance Amphitheater · Nov 15, 2024",
        year="2024",
        artist="Jason Galea",
        cover_file="austin-24.jpg",
        accent="#34ed7b",
        accent2="#ff45a8",
        wax="#ffd447",
        selection="#122e1d",
        red="#ff5c6c",
        bright_red="#ff8f9a",
        green="#34ed7b",
        bright_green="#7df5ac",
        yellow="#ffd447",
        bright_yellow="#ffe58f",
        blue="#63b3ff",
        bright_blue="#99ceff",
        magenta="#ff45a8",
        bright_magenta="#ff85c6",
        cyan="#47e8d8",
        bright_cyan="#8cf2e8",
        orange="#ff8a45",
        brown="#c28a58",
        gnome_accent="pink",
        tracks=(
            "Head On/Pill",
            "Field of Vision",
            "Interior People",
            "Treaty",
            "Le Risque",
        ),
        tagline="CYBERNETIC GATOR OVERDRIVE",
    ),
    TourStop(
        slug="brisbane-25",
        catalog_no="KGLW-BL-07",
        short_label="BRISBANE '25",
        title="Live in Brisbane '25",
        display_line1="BRISBANE",
        display_line2="FORTITUDE '25",
        location="Brisbane — Australia",
        venue="Fortitude Music Hall · Dec 7, 2025",
        year="2025",
        artist="Ernie Houk",
        cover_file="brisbane-25.png",
        accent="#c47aff",
        accent2="#4ae8d8",
        wax="#ff7a96",
        selection="#271936",
        red="#ff7088",
        bright_red="#ff9ead",
        green="#6be89c",
        bright_green="#9ff2bf",
        yellow="#f5d76e",
        bright_yellow="#fae6a0",
        blue="#78b4ff",
        bright_blue="#a6ceff",
        magenta="#c47aff",
        bright_magenta="#dcb0ff",
        cyan="#4ae8d8",
        bright_cyan="#8ef2e8",
        orange="#ff9966",
        brown="#ba8b68",
        gnome_accent="purple",
        tracks=(
            "Minimum Brain Size",
            "Doom City",
            "K.G.L.W.",
            "Static Electricity",
            "East West Link",
        ),
        tagline="ULTRAVIOLET CONSERVATORY GROOVE",
    ),
    TourStop(
        slug="gorge-24",
        catalog_no="KGLW-BL-08",
        short_label="THE GORGE '24",
        title="Live at The Gorge '24",
        display_line1="THE GORGE",
        display_line2="AMPHITHEATRE '24",
        location="George, WA — USA",
        venue="The Gorge Amphitheatre · Sep 14, 2024",
        year="2024",
        artist="Jason Galea",
        cover_file="gorge-24.jpg",
        accent="#ff5757",
        accent2="#ffb83d",
        wax="#6ecbff",
        selection="#331518",
        red="#ff5757",
        bright_red="#ff8c8c",
        green="#6be387",
        bright_green="#9ef0b0",
        yellow="#ffb83d",
        bright_yellow="#ffd485",
        blue="#6ecbff",
        bright_blue="#a3dfff",
        magenta="#e873d4",
        bright_magenta="#f2a6e6",
        cyan="#5ce1d6",
        bright_cyan="#99efe8",
        orange="#ff8a42",
        brown="#c4855c",
        gnome_accent="red",
        tracks=(
            "Rattlesnake",
            "Sleep Drifter",
            "The Lord of Lightning",
            "The Balrog",
            "Road Train",
        ),
        tagline="HEAVY METAL MECHA MARATHON",
    ),
    TourStop(
        slug="los-angeles-24",
        catalog_no="KGLW-BL-09",
        short_label="LA FORUM '24",
        title="Live in Los Angeles '24",
        display_line1="LOS ANGELES",
        display_line2="THE FORUM '24",
        location="Inglewood, CA — USA",
        venue="Kia Forum · Nov 1, 2024",
        year="2024",
        artist="Jason Galea",
        cover_file="los-angeles-24.jpg",
        accent="#87f538",
        accent2="#ff5252",
        wax="#ffe14d",
        selection="#1e3011",
        red="#ff5252",
        bright_red="#ff8787",
        green="#87f538",
        bright_green="#b3fa80",
        yellow="#ffe14d",
        bright_yellow="#ffed91",
        blue="#66b8ff",
        bright_blue="#99d1ff",
        magenta="#f065c8",
        bright_magenta="#f79cde",
        cyan="#4de8d0",
        bright_cyan="#8ff2e3",
        orange="#ff8742",
        brown="#c48956",
        gnome_accent="green",
        tracks=(
            "Mars For The Rich",
            "Planet B",
            "Slow Jam 1",
            "Dragon",
            "Flamethrower",
        ),
        tagline="VENOM HYDRA MARATHON SET",
    ),
    TourStop(
        slug="sydney-25",
        catalog_no="KGLW-BL-10",
        short_label="SYDNEY '25",
        title="Live in Sydney '25",
        display_line1="SYDNEY",
        display_line2="ENMORE '25",
        location="Sydney — Australia",
        venue="Enmore Theatre · Dec 2025",
        year="2025",
        artist="Jason Galea",
        cover_file="sydney-25.png",
        accent="#ffd633",
        accent2="#ff5252",
        wax="#52f09e",
        selection="#332b0f",
        red="#ff5252",
        bright_red="#ff8a8a",
        green="#52f09e",
        bright_green="#91f7c1",
        yellow="#ffd633",
        bright_yellow="#ffe680",
        blue="#69b5ff",
        bright_blue="#9cd0ff",
        magenta="#ec6ee0",
        bright_magenta="#f5a3ed",
        cyan="#52e8e0",
        bright_cyan="#94f2ed",
        orange="#ff8e42",
        brown="#c78c52",
        gnome_accent="yellow",
        tracks=(
            "Billabong Valley",
            "All Is Known",
            "Rattlesnake",
            "Automation",
            "O.N.E.",
        ),
        tagline="GATOR BRAIN FREQUENCY",
    ),
)

STOPS_BY_SLUG = {s.slug: s for s in STOPS}
DEFAULT_STOP = "red-rocks-22"


def hex_to_rgb(h: str) -> tuple[int, int, int]:
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


def rel_luminance(h: str) -> float:
    def ch(c: int) -> float:
        s = c / 255.0
        return s / 12.92 if s <= 0.03928 else ((s + 0.055) / 1.055) ** 2.4
    r, g, b = hex_to_rgb(h)
    return 0.2126 * ch(r) + 0.7152 * ch(g) + 0.0722 * ch(b)


def contrast_ratio(fg: str, bg: str) -> float:
    l1, l2 = rel_luminance(fg), rel_luminance(bg)
    hi, lo = max(l1, l2), min(l1, l2)
    return (hi + 0.05) / (lo + 0.05)


def verify_all_palettes() -> None:
    """Enforce WCAG AA >= 4.5:1 on every readable foreground/accent pair."""
    bg = SUBSTRATE["background"]
    surf = SUBSTRATE["surface"]
    for s in STOPS:
        checks = [
            ("foreground/bg", SUBSTRATE["foreground"], bg, 7.0),
            ("muted/bg", SUBSTRATE["muted"], bg, 4.5),
            ("accent/bg", s.accent, bg, 4.5),
            ("accent/surface", s.accent, surf, 4.5),
            ("accent2/bg", s.accent2, bg, 4.5),
            ("wax/bg", s.wax, bg, 4.5),
            ("red/bg", s.red, bg, 4.5),
            ("green/bg", s.green, bg, 4.5),
            ("yellow/bg", s.yellow, bg, 4.5),
            ("blue/bg", s.blue, bg, 4.5),
            ("magenta/bg", s.magenta, bg, 4.5),
            ("cyan/bg", s.cyan, bg, 4.5),
            ("bright_fg/selection", SUBSTRATE["bright_foreground"], s.selection, 7.0),
        ]
        for name, fg, b, minimum in checks:
            cr = contrast_ratio(fg, b)
            if cr < minimum:
                raise ValueError(
                    f"Contrast check failed for {s.slug} {name}: {fg} on {b} = {cr:.2f} < {minimum}"
                )


if __name__ == "__main__":
    verify_all_palettes()
    print(f"All {len(STOPS)} tour stop palettes passed strict WCAG AA+ verification.")
