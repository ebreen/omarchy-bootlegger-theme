# Bootlegger — Omarchy Theme

A dark screenprint and vinyl-gatefold theme for [Omarchy](https://omarchy.org), inspired by the **King Gizzard & The Lizard Wizard Official Bootlegger** live series ([kinggizzardandthelizardwizard.com/bootlegger](https://kinggizzardandthelizardwizard.com/bootlegger)).

Deep vinyl-press ink surfaces (`#0a0b0e`), warm archival poster-paper typography (`#f1ede3`), WCAG AA+ spot-ink accents led by Red Rocks '22 Acid Green (`#42f56c`), Magenta Mountain (`#ff4fc3`), and Bootlegger Canary (`#ffe145`), and **10 curated 1920×1080 screenprint vinyl-gatefold wallpapers** featuring official live bootleg cover art.

![Bootlegger theme preview — Live At Red Rocks '22](screenshots/preview.webp)

---

## Install

```bash
omarchy theme install https://github.com/ebreen/omarchy-bootlegger-theme
```

Or via the Omarchy menu (`Super + Space` → **Install → Style → Theme**) and paste:

```text
https://github.com/ebreen/omarchy-bootlegger-theme
```

Cycle through all 10 included live tour gatefold wallpapers anytime with `omarchy theme bg next` (or `Super + Ctrl + Space`).

---

## Included Live Tour Pressings (10 Wallpapers)

| # | Pressing | Catalog | Cover Artist | Spot Inks |
|---|---|---|---|---|
| 01 | **Live At Red Rocks '22** *(default)* | `KGLW-BL-01` | Jason Galea | `#42f56c` · `#ff4fc3` · `#ffe145` |
| 02 | **Live In Chicago '23** | `KGLW-BL-02` | Jason Galea | `#ff8a3d` · `#eb57d4` · `#8be34b` |
| 03 | **Live in Berlin '25** | `KGLW-BL-03` | Amy Jean | `#ff6b3d` · `#f5eb3b` · `#5ef268` |
| 04 | **Live in Prague '25** | `KGLW-BL-04` | Amy Jean | `#3df279` · `#52a8ff` · `#ff6354` |
| 05 | **Live at Field of Vision II '26** | `KGLW-BL-05` | Jason Galea | `#6bff4d` · `#ff47b8` · `#47e5ff` |
| 06 | **Live in Austin '24** | `KGLW-BL-06` | Jason Galea | `#34ed7b` · `#ff45a8` · `#ffd447` |
| 07 | **Live in Brisbane '25** | `KGLW-BL-07` | Ernie Houk | `#c47aff` · `#4ae8d8` · `#ff7a96` |
| 08 | **Live at The Gorge '24** | `KGLW-BL-08` | Jason Galea | `#ff5757` · `#ffb83d` · `#6ecbff` |
| 09 | **Live in Los Angeles '24** | `KGLW-BL-09` | Jason Galea | `#87f538` · `#ff5252` · `#ffe14d` |
| 10 | **Live in Sydney '25** | `KGLW-BL-10` | Jason Galea | `#ffd633` · `#ff5252` · `#52f09e` |

---

## Optional Extras: Live Record Crate & Liquid-Light Projector

The base theme works out of the box via `omarchy theme install` with zero scripts.

If you also want the **interactive Quickshell companion suite** (Omarchy 4.5+):

- **Record Crate bar deck (`ebreen.bootlegger`)** — Nonagon mark + active pressing pill in the top bar. Left-click opens a 10-show visual cover-art crate that **dynamically re-inks your entire desktop** (palette, animated border gradient, terminals, GTK, wallpaper, and shader) to match whichever live show you press. Right-click shuffles; middle-click cycles next.
- **Liquid-Light overhead projector (`ebreen.bootlegger-stage`)** — GPU-budgeted translucent GLSL oil-plate caustic shader layered gently over the gatefold wallpaper (3/4-res cached layer, 20 fps clock, pauses automatically on fullscreen/idle, zero overhead in any other theme) plus a brief vinyl obi-strip pressing stamp on stop switches.
- **CLI switcher (`bootlegger-switch`)** — `bootlegger-switch berlin-25`, `--next`, `--random`, `--list`.

| Full Vinyl Gatefold + Liquid Lights | Record Crate Bar Popup | Live Re-Inking (`berlin-25`) |
|---|---|---|
| ![Bootlegger Gatefold Stage](screenshots/stage.webp) | ![Bootlegger Record Crate](screenshots/crate.webp) | ![Bootlegger Berlin '25](screenshots/berlin.webp) |

Install the optional extras after cloning/installing the theme:

```bash
~/.config/omarchy/themes/bootlegger/extras/install-extras.sh
omarchy theme set bootlegger
omarchy restart shell
```

Uninstall the optional extras cleanly anytime:

```bash
~/.config/omarchy/themes/bootlegger/extras/install-extras.sh --remove
```

---

## Credits & License

- Theme code, palette architecture, wallpaper composer, and Quickshell plugins: **MIT License** (see [LICENSE](LICENSE)).
- Live cover artwork sourced from the **King Gizzard & The Lizard Wizard Official Bootlegger** program ([kinggizzardandthelizardwizard.com/bootlegger](https://kinggizzardandthelizardwizard.com/bootlegger)), openly released for bootleggers and fans to remix and share. Original cover art by **Jason Galea**, **Amy Jean**, and **Ernie Houk**.
