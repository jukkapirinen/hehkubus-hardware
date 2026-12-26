# Contributing to HehkuBus Hardware & Enclosures

Thanks for contributing! Please follow these guidelines so every enclosure prints cleanly and safely in automotive environments.

## Editing OpenSCAD Models

1. Edit top-level named parameters in [`hehkubus_tcall_a7670.scad`](hehkubus_tcall_a7670.scad) (avoid hardcoded magic literals inside geometry modules).
2. Keep all printable parts **100% support-free** with a solid flat bottom at `Z = 0` (for 3M VHB automotive tape) and **PETG / ABS / ASA** fit tolerances (`0.35 mm` lid lip clearance, `+0.6 mm` PCB drop-in play).
3. If you change outer dimensions, wing length, or the CI variant list, update `EXPECTED_DIMENSIONS` in [`tests/test_enclosure.py`](tests/test_enclosure.py) and the dimension tables in [`README.md`](README.md) and [`COMPONENTS.md`](COMPONENTS.md).

## Running Tests & Local 3D Preview

```bash
# Fast unit, privacy, license & viewer checks (no OpenSCAD required)
pytest tests/test_enclosure.py -v

# Full 6-edition OpenSCAD compile + watertightness verification + site packaging
python3 scripts/build_variants.py --all --package-site site

# Full geometry & assembled-envelope regression suite
HEHKUBUS_REQUIRE_SITE=1 HEHKUBUS_SITE_DIR=site pytest tests/test_enclosure.py -v

# Preview the interactive 3D Explorer locally at http://localhost:8000
python3 -m http.server 8000 -d site
```

## Privacy & Safety Checklist

- Do **not** commit generated `.stl` files (`dist/`, `site/`, `hehkubus_tcall_a7670_*.stl`). GitHub Actions builds and publishes them automatically.
- Do **not** include personal paths, phone numbers, credentials, private IPs, or EXIF metadata in images.
- Keep automotive safety notes intact (`2A–2.5A` inline `+12V` fuse, PETG/ABS/ASA only, USB-C backfeed disconnection, `IRF9Z34N` Drain tab clearance, `LINTTL3` `5V` level shifting).
