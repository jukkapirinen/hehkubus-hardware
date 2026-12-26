# AGENTS.md — AI Agent Rules for HehkuBus Hardware & Enclosures

Follow these rules whenever modifying OpenSCAD designs, build scripts, tests, the 3D web visualizer, PCB/perfboard layouts, CI workflows, or documentation in this repository.

## 1. Privacy & Secrets (Strict)
- Never write personal names, OS usernames, absolute local file paths containing OS usernames, phone numbers, Wi-Fi/HA credentials, private LAN IPs, private Google Drive/Docs links, or vehicle-specific private details into any tracked file.
- Strip EXIF/XMP metadata from any added reference photos or diagrams before committing (`test_privacy_and_secret_hygiene` checks this automatically).
- Keep documentation generic (e.g., "W-Bus cars" and "LIN-bus / Telestart T91/T100HTM cars").
- Never weaken or bypass the Gitleaks or privacy checks in `.github/workflows/enclosure-ci.yml` or `tests/test_enclosure.py`.

## 2. Automotive Mechanical & Thermal Rules
- **Filament:** Always specify **PETG, ABS, or ASA** — never recommend PLA for automotive interiors/trunks.
- **Printability:** Design enclosures `100%` support-free (`≤ 45°` overhangs, solid flat bottom at `Z = 0` for 3M VHB tape, `≥ 2.0 mm` outer walls, `0.35 mm` PETG fit play on lid lips, `+0.6 mm` PCB cradle clearance).
- **Parametric OpenSCAD:** Keep all board sizes, height profiles (`height_mode`: `"standard"`, `"slim"`, `"ultra_thin"`), front fasteners (`front_fastener`), wall thicknesses, boss positions, and buck options (`buck_option`: `"mini"` or `"mp1584"`) as named top-level parameters in `.scad` files — never hardcode magic literals inside geometry blocks.
- **Watertight & Manifold Gate:** Every printable STL must pass `is_watertight == True` (`0` boundary half-edges, `0` non-manifold half-edges) and rest flush on `Z = 0.0`.

## 3. Electrical & Assembly Safety Rules
- **USB-C backfeed protection:** Always remind users to disconnect vehicle `+12V` power (e.g. unplug the inline latching JST-SM car pigtail or inline fuse) before plugging USB-C into a PC.
- **Inline fuse:** Always document a `2A–2.5A` inline fuse near the car's `+12V` tap (never rely on a `10A–20A` car fuse to protect thin `22–24 AWG` tap wires).
- **MOSFET tab clearance:** `IRF9Z34N` TO-220 metal tab is connected to **Drain** — maintain `≥ 1.5 mm` clearance / Kapton insulation from `GND`, `+12V`, screws, and neighboring modules.
- **T-Call-A7670 V1.0 pin safety:** Keep W-Bus (`GPIO 21/19/18`) and T91 Analog (`GPIO 22/23`) strictly separate; never pull up `GPIO 12` externally (strapping pin); never use `GPIO 16/17` (PSRAM).
- **LINTTL3 safety:** Stock unmodified `LINTTL3` pulls `TX`, `RX`, and `SLP` to `5V` — always route through bi-directional MOSFET `TXI↔TXO` level shifters unless modified on-board for `3.3V` logic.

## 4. Build, Visualizer & Test Architecture
- Keep `scripts/build_variants.py` pure Python 3.9+ stdlib (zero third-party pip packages required).
- Keep `viewer/index.html` `100%` self-contained with zero external CDN `<script>`/`<link>` dependencies so it works offline and on GitHub Pages forever.
- Do not commit generated `hehkubus_tcall_a7670_*.stl`, `dist/`, or `site/` outputs into Git — CI builds and publishes all ready-to-print STLs via GitHub Pages, Actions artifacts, and `v*` GitHub Releases.
- Run `pytest tests/test_enclosure.py -v` after every change (and `HEHKUBUS_REQUIRE_SITE=1 HEHKUBUS_SITE_DIR=site pytest tests/test_enclosure.py -v` after OpenSCAD geometry edits).
