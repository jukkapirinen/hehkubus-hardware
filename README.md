# HehkuBus Hardware & 3D-Printed Enclosures

[![Enclosure CI & 3D Explorer](https://github.com/jukkapirinen/hehkubus-hardware/actions/workflows/enclosure-ci.yml/badge.svg)](https://github.com/jukkapirinen/hehkubus-hardware/actions/workflows/enclosure-ci.yml)
[![Interactive 3D Explorer](https://img.shields.io/badge/3D_Explorer-GitHub_Pages-1f6feb)](https://jukkapirinen.github.io/hehkubus-hardware/)

Parametric OpenSCAD enclosures, component dimensions, and perfboard layouts for the [HehkuBus](https://github.com/jukkapirinen/hehkubus) automotive Webasto remote controller.

> **Interactive 3D Enclosure Explorer & Ready STLs:** Open the hosted [3D Enclosure Explorer](https://jukkapirinen.github.io/hehkubus-hardware/) to orbit, cross-section slice, and download verified watertight `.stl` files (or grab them from [Releases](https://github.com/jukkapirinen/hehkubus-hardware/releases)).

## Contents

| Path | Description |
| --- | --- |
| [`hehkubus_tcall_a7670.scad`](hehkubus_tcall_a7670.scad) | Parametric automotive clamshell for `LILYGO T-Call-A7670 V1.0` with **3 height profiles** (`height_mode`: `"standard"` `19.8 mm` w/ book-hinge hooks, `"slim"` `15.4 mm` & `"ultra_thin"` `13.6 mm` w/ `2 × M2.5` through-PCB front screws), `4.5 mm` corner standoffs with calibrated below-PCB USB-C & Nano-SIM cutouts, **low Bay 2 locator curbs + `45°` front tuck-under ledges & tapered-root snap-in PCB clips**, switchable `T91` 6-row FR-4 / `LINTTL3` W-Bus / `dual` (both together) Bay 2, selectable `Mini` / `MP1584EN` `5V` buck, left-corner `470 µF` cap, dual-side optional air vents, dual wall zip-tie holes, `BOOT`/`RST` pinholes, bundled `Chakra Petch Bold` lid logo, and overhang-free internal lid LTE antenna channel with **clip-in wing cover** |
| [`viewer/index.html`](viewer/index.html) | Zero-CDN interactive WebGL **3D Enclosure Explorer** (interactive **Board × 470 µF Cap × Style/Wing × 5V Buck** selectors across all `22` verified ready-to-print STLs, toggleable **Enclosure** & **3D Internal Boards + Wiring** overlay, **Printable Bed** vs **Assembled Closed** toggle, live X/Y/Z cross-section slicer, X-Ray view, direct STL & ZIP downloads, selection-aware BOM & Wiring Guide, and embedded `T91` Perfboard tab) — deployed automatically to **GitHub Pages** |
| [`scripts/build_variants.py`](scripts/build_variants.py) | Multi-CPU parametric OpenSCAD matrix builder (`22` verified editions), pure-Python binary STL watertightness & manifold verifier, and static GitHub Pages + Release ZIP packager |
| [`tests/test_enclosure.py`](tests/test_enclosure.py) | Automated `pytest` suite verifying MIT license, privacy/EXIF hygiene, required OpenSCAD parameters, STL verifier unit checks, watertightness (`0` non-manifold edges), bed grounding (`Z=0`), exact box/wing dimensions, and assembled-envelope regression |
| [`.github/workflows/enclosure-ci.yml`](.github/workflows/enclosure-ci.yml) | GitHub Actions CI pipeline: Gitleaks + privacy check → parallel OpenSCAD build → full `pytest` metrology gate → automatic **GitHub Pages** 3D Explorer deploy & tag (`v*`) **GitHub Release** STL publishing |
| [`AGENTS.md`](AGENTS.md) & [`CONTRIBUTING.md`](CONTRIBUTING.md) | Hardware safety, privacy, printability, and local test/build guidelines for contributors and AI agents |
| [`COMPONENTS.md`](COMPONENTS.md) | Measured & datasheet dimensions, mounting clearances, and BOM for `LILYGO T-Call-A7670 V1.0`, buck converter options, `LINTTL3` W-Bus transceiver, and `T91/T100HTM` analog daughterboard |
| [`pcb/t91_perfboard.html`](pcb/t91_perfboard.html) | Interactive browser visualizer (Top + Mirrored Bottom solder view, net highlighter, SVG export) for the 6-row green FR-4 T91 analog perfboard |
| [`pcb/t91_perfboard_layout.png`](pcb/t91_perfboard_layout.png) | High-resolution Top & Mirrored Bottom solder layout diagram (`IRF9Z34N` + `2× LTV-817-C` + resistors) |
| [`reference/`](reference/) | Calibrated CAD dimension drawing and orthographic photos for `LILYGO T-Call-A7670 V1.0` |
| [`hehkubus_a7670e.scad`](hehkubus_a7670e.scad) / [`.stl`](hehkubus_a7670e.stl) | Earlier parametric 2-part clamshell draft for `LILYGO T-A7670E/G R2` + `LINTTL3` + `5V` buck *(legacy reference)* |

## Ready-to-Print 22-STL Interactive Matrix (Built by CI)

Pick **Interface Board × 470 µF Capacitor (`Ø8`/`Ø10`) × Enclosure Style × 5V Buck** directly in the [3D Enclosure Explorer](https://jukkapirinen.github.io/hehkubus-hardware/) (with toggleable 3D internal boards!). Every combination is compiled and manifold-verified automatically by GitHub Actions:

| Board | Cap & Profile | Mini Buck (`17×12`) | MP1584EN Buck (`22×17`) | LTE Wing | Fasteners |
| --- | --- | --- | --- | --- | --- |
| **`LINTTL3` (`43×20`)** | `Ø8` Cap · Ultra-Thin (`13.6 mm`) | `82.0 × 64.2 × 13.6 mm` | `87.0 × 64.2 × 13.6 mm` | `+31.8` / `+26.8 mm` | `2× M3×12` + `2× M2.5×10` |
| **`LINTTL3` (`43×20`)** | `Ø8` Cap · Zero-Wing (`13.6 mm`) | `114.0 × 64.2 × 13.6 mm` | `114.0 × 64.2 × 13.6 mm` | **`0 mm`** *(internal)* | `2× M3×12` + `2× M2.5×10` |
| **`LINTTL3` (`43×20`)** | `Ø10` Cap · Slim (`15.4 mm`) | `84.0 × 64.2 × 15.4 mm` | `89.0 × 64.2 × 15.4 mm` | `+29.8` / `+24.8 mm` | `2× M3×12` + `2× M2.5×12` |
| **`LINTTL3` (`43×20`)** | `Ø10` Cap · Standard (`19.8 mm`) | `84.0 × 64.2 × 19.8 mm` | `89.0 × 64.2 × 19.8 mm` | `+29.8` / `+24.8 mm` | `2× M3×16` + book hooks |
| **`Universal` (`LINTTL3` or `T91`)** | `Ø10` Cap · Zero-Wing (`19.8 mm`) | `114.0 × 64.2 × 19.8 mm` | `114.0 × 64.2 × 19.8 mm` | **`0 mm`** *(internal)* | `2× M3×16` + book hooks |
| **`T91` Analog (`35×20` flat)** | `Ø8` Cap · Ultra-Thin (`13.6 mm`) | **`82.0 × 64.2 × 13.6 mm`** | **`82.0 × 64.2 × 13.6 mm`** | `+31.8 mm` | `2× M3×12` + `2× M2.5×10` |
| **`T91` Analog (`35×20` flat)** | `Ø10` Cap · Slim (`15.4 mm`) | `82.0 × 64.2 × 15.4 mm` | `82.0 × 64.2 × 15.4 mm` | `+31.8 mm` | `2× M3×12` + `2× M2.5×12` |
| **`T91` Analog (`35×20`)** | `Ø10` Cap · Standard (`19.8 mm`) | `82.0 × 64.2 × 19.8 mm` | `82.0 × 64.2 × 19.8 mm` | `+31.8 mm` | `2× M3×16` + book hooks |
| **`Dual` (`T91` + `LINTTL3`)** | `Ø8` Cap · Ultra-Thin (`13.6 mm`, no terminals) | `120.0 × 64.2 × 13.6 mm` | `125.0 × 64.2 × 13.6 mm` | **`0 mm`** *(internal)* | `2× M3×12` + `2× M2.5×10` |
| **`Dual` (`T91` + `LINTTL3`)** | `Ø10` Cap · Slim (`15.4 mm`, no terminals) | `122.0 × 64.2 × 15.4 mm` | `127.0 × 64.2 × 15.4 mm` | **`0 mm`** *(internal)* | `2× M3×12` + `2× M2.5×12` |
| **`Dual` (`T91` + `LINTTL3`)** | `Ø10` Cap · Standard (`19.8 mm`) | `122.0 × 64.2 × 19.8 mm` | `127.0 × 64.2 × 19.8 mm` | **`0 mm`** *(internal)* | `2× M3×16` + book hooks |

*(All other combinations remain 1-click toggles inside [`hehkubus_tcall_a7670.scad`](hehkubus_tcall_a7670.scad) via OpenSCAD Customizer.)*

## Local Build, Tests & 3D Preview

```bash
# 1. Run fast static, privacy, license & STL-verifier unit tests
pytest tests/test_enclosure.py -v

# 2. Build all 22 verified watertight STLs + assembled previews + static 3D Explorer
python3 scripts/build_variants.py --all --package-site site

# 3. Run full geometry, watertightness & dimensional regression tests
HEHKUBUS_REQUIRE_SITE=1 HEHKUBUS_SITE_DIR=site pytest tests/test_enclosure.py -v

# 4. Open interactive 3D Explorer locally (http://localhost:8000)
python3 -m http.server 8000 -d site
```

To enable the hosted 3D Explorer on GitHub, go to **Repository Settings → Pages → Source: GitHub Actions** and push to `main`. Tagging a release (`git tag v1.0.0 && git push --tags`) automatically publishes all 22 verified `.stl` files + the combined `.zip` bundle as Release assets.

## Printing & Automotive Guidelines

- **Filament:** Print in **PETG, ABS, or ASA only** — **never PLA** (warps inside a parked car in summer sun).
- **Nozzle / Perimeters:** `0.4 mm` nozzle, `0.2 mm` layer height, `4–5` perimeters (`2.0 mm` walls), `100%` support-free geometry.
- **Fit Clearance:** `0.35 mm` per side for PETG clamshell lid alignment lips, `+0.6 mm` drop-in cradle tolerance for PCBs.
- **Safety:** Always include an external inline **`2A–2.5A` fuse** on the `+12V` input cable, and **unplug the external `+12V` car harness / inline connector** (or pull the inline fuse) before connecting USB-C to a PC to prevent `5V` backfeed.

## License

MIT — see [`LICENSE`](LICENSE). The bundled lid logo font [`fonts/ChakraPetch-Bold.ttf`](fonts/ChakraPetch-Bold.ttf) is licensed under the SIL Open Font License 1.1 — see [`fonts/OFL.txt`](fonts/OFL.txt).
