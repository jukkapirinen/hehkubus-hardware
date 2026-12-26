"""Automated static, privacy, license, STL-verifier, and geometry regression tests for HehkuBus enclosures.

Run locally:
    pytest tests/test_enclosure.py -v

Run full built-site metrology verification (used by GitHub Actions CI):
    HEHKUBUS_REQUIRE_SITE=1 HEHKUBUS_SITE_DIR=site pytest tests/test_enclosure.py -v
"""

from __future__ import annotations

import json
import os
import re
import struct
import sys
import zipfile
from pathlib import Path

import pytest

REPO_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO_ROOT / "scripts"))

import build_variants as bv  # noqa: E402

SITE_DIR = Path(os.environ.get("HEHKUBUS_SITE_DIR", str(REPO_ROOT / "site")))
REQUIRE_SITE = os.environ.get("HEHKUBUS_REQUIRE_SITE", "0") == "1"

EXPECTED_DIMENSIONS: dict[str, tuple[float, float, float, float]] = {
    # id: (outer_len, outer_w, outer_h, wing_ext_mm)
    "linttl_ultra_thin_mini": (82.0, 64.2, 13.6, 31.8),
    "linttl_ultra_thin_mp1584": (87.0, 64.2, 13.6, 26.8),
    "linttl_zw_ultra_thin_mini": (114.0, 64.2, 13.6, 0.0),
    "linttl_zw_ultra_thin_mp1584": (114.0, 64.2, 13.6, 0.0),
    "linttl_slim_mini": (84.0, 64.2, 15.4, 29.8),
    "linttl_slim_mp1584": (89.0, 64.2, 15.4, 24.8),
    "linttl_standard_mini": (84.0, 64.2, 19.8, 29.8),
    "linttl_standard_mp1584": (89.0, 64.2, 19.8, 24.8),
    "linttl_zw_standard_mini": (114.0, 64.2, 19.8, 0.0),
    "linttl_zw_standard_mp1584": (114.0, 64.2, 19.8, 0.0),
    "t91_ultra_thin_mini": (82.0, 64.2, 13.6, 31.8),
    "t91_ultra_thin_mp1584": (82.0, 64.2, 13.6, 31.8),
    "t91_slim_mini": (82.0, 64.2, 15.4, 31.8),
    "t91_slim_mp1584": (82.0, 64.2, 15.4, 31.8),
    "t91_standard_mini": (82.0, 64.2, 19.8, 31.8),
    "t91_standard_mp1584": (82.0, 64.2, 19.8, 31.8),
    "dual_zw_ultra_thin_mini": (120.0, 64.2, 13.6, 0.0),
    "dual_zw_ultra_thin_mp1584": (125.0, 64.2, 13.6, 0.0),
    "dual_zw_slim_mini": (122.0, 64.2, 15.4, 0.0),
    "dual_zw_slim_mp1584": (127.0, 64.2, 15.4, 0.0),
    "dual_zw_standard_mini": (122.0, 64.2, 19.8, 0.0),
    "dual_zw_standard_mp1584": (127.0, 64.2, 19.8, 0.0),
}


def _make_cube_tris(size: float = 10.0, drop_top: bool = False):
    """Build consistently oriented outward-winding triangles for a [0..size]^3 cube."""
    s = size
    p = [
        (0.0, 0.0, 0.0), (s, 0.0, 0.0), (s, s, 0.0), (0.0, s, 0.0),
        (0.0, 0.0, s), (s, 0.0, s), (s, s, s), (0.0, s, s),
    ]
    faces = [
        ((0, 0, -1), (p[0], p[3], p[2]), (p[0], p[2], p[1])),
        ((0, -1, 0), (p[0], p[1], p[5]), (p[0], p[5], p[4])),
        ((1, 0, 0),  (p[1], p[2], p[6]), (p[1], p[6], p[5])),
        ((0, 1, 0),  (p[2], p[3], p[7]), (p[2], p[7], p[6])),
        ((-1, 0, 0), (p[3], p[0], p[4]), (p[3], p[4], p[7])),
    ]
    if not drop_top:
        faces.append(((0, 0, 1), (p[4], p[5], p[6]), (p[4], p[6], p[7])))
    tris = []
    for n, t1, t2 in faces:
        tris.append((n, t1[0], t1[1], t1[2]))
        tris.append((n, t2[0], t2[1], t2[2]))
    return tris


def _stl_z_min(path: Path) -> float:
    data = path.read_bytes()
    tri_count = struct.unpack_from("<I", data, 80)[0]
    z_min = float("inf")
    off = 84
    for _ in range(tri_count):
        _, _, _, _, _, z0, _, _, z1, _, _, z2 = struct.unpack_from("<12f", data, off)
        off += 50
        z_min = min(z_min, z0, z1, z2)
    return z_min


# =============================================================================
# 1. Static, Privacy, License & Script Unit Tests (zero OpenSCAD needed)
# =============================================================================
def test_mit_license_present_and_clean():
    lic = (REPO_ROOT / "LICENSE").read_text(encoding="utf-8")
    assert "MIT License" in lic
    assert "HehkuBus contributors" in lic
    assert "Permission is hereby granted, free of charge" in lic


def test_privacy_and_secret_hygiene():
    """Enforce AGENTS.md privacy rules across all source, docs, and image headers."""
    patterns = [
        ("JWT token", re.compile(r"eyJ[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{20,}")),
        ("Private key", re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----")),
        ("Google Drive/Docs link", re.compile(r"(?:docs|drive)\.google\.com/(?:document|file|spreadsheets)/d/[A-Za-z0-9_-]{15,}")),
        ("OS user home path", re.compile(r"(?:[A-Za-z]:\\Users\\|/Users/|/home/)[A-Za-z0-9._-]+")),
        ("Private LAN IPv4", re.compile(r"\b(?:192\.168\.(?!4\.1\b)\d{1,3}\.\d{1,3}|10\.\d{1,3}\.\d{1,3}\.\d{1,3})\b")),
    ]
    phone_re = re.compile(r"(?:\+358|00358|0)[\s-]*(?:4\d|50)[\s-]*\d{3}[\s-]*\d{3,4}\b")
    allowed_phones = {"500000000", "501234567", "501234568", "509999999", "401234567"}

    scan_exts = {".scad", ".md", ".py", ".html", ".yml", ".yaml", ".json"}
    skip_dirs = {".git", "dist", "site", "__pycache__", ".pytest_cache"}
    skip_files = {
        Path("tests/test_enclosure.py"),
        Path(".github/workflows/enclosure-ci.yml"),
    }

    findings = []
    for p in REPO_ROOT.rglob("*"):
        if not p.is_file():
            continue
        rel = p.relative_to(REPO_ROOT)
        if any(part in skip_dirs for part in rel.parts) or rel in skip_files:
            continue
        if p.suffix.lower() in {".jpg", ".jpeg", ".png"}:
            hdr = p.read_bytes()[:8192]
            if b"Exif" in hdr or b"http://ns.adobe.com" in hdr:
                findings.append(f"{rel}: Image contains EXIF/XMP metadata")
            continue
        if p.suffix.lower() not in scan_exts:
            continue
        text = p.read_text(encoding="utf-8", errors="ignore")
        for lineno, line in enumerate(text.splitlines(), 1):
            for label, rx in patterns:
                if rx.search(line):
                    findings.append(f"{rel}:{lineno}: {label}")
            for m in phone_re.finditer(line):
                digits = re.sub(r"\D", "", m.group(0))
                if len(digits) >= 9 and digits[-9:] not in allowed_phones:
                    findings.append(f"{rel}:{lineno}: Non-placeholder phone number")

    assert not findings, "Privacy check violations:\n" + "\n".join(findings)


def test_scad_required_parametric_variables_present():
    """Guard against accidental deletion of critical port/button/safety parameters."""
    scad = (REPO_ROOT / "hehkubus_tcall_a7670.scad").read_text(encoding="utf-8")
    required = [
        "part =",
        "bay2_mode =",
        "t91_board_size =",
        "buck_option =",
        "height_mode =",
        "front_fastener =",
        "enable_antenna_wing =",
        "enable_front_vents =",
        "lid_font =",
        "wall = 2.0;",
        "usbc_x_from_sim =",
        "sim_y_from_usbc =",
        "boot_x_from_sim =",
        "rst_x_from_sim =",
        "btn_y_from_usbc =",
        "btn_pinhole_d =",
    ]
    missing = [token for token in required if token not in scad]
    assert not missing, f"Missing required OpenSCAD parameters: {missing}"


def test_variant_matrix_structure():
    """Verify the 22-STL interactive matrix has unique IDs, selectors, and valid buck options."""
    assert len(bv.VARIANTS) == 22
    ids = [v["id"] for v in bv.VARIANTS]
    assert len(set(ids)) == len(ids), "Duplicate variant IDs"
    assert set(ids) == set(EXPECTED_DIMENSIONS.keys())
    selectors = [(v["selector"]["board"], v["selector"]["cap"], v["selector"]["profile"], v["selector"]["buck"]) for v in bv.VARIANTS]
    assert len(set(selectors)) == len(selectors), "Duplicate selector tuple"
    assert all(v["scad_defs"]["buck_option"] in {"mini", "mp1584"} for v in bv.VARIANTS)


def test_binary_stl_verifier_good_and_broken(tmp_path: Path):
    """Prove our pure-Python STL analyzer passes watertight solids and catches open meshes."""
    good_stl = tmp_path / "good_cube.stl"
    bv._write_binary_stl(good_stl, _make_cube_tris(10.0, drop_top=False))
    stats_good = bv.ensure_binary_and_analyze_stl(good_stl, check_manifold=True)
    assert stats_good["is_watertight"] is True
    assert stats_good["boundary_half_edges"] == 0
    assert stats_good["non_manifold_half_edges"] == 0
    assert stats_good["volume_cm3"] == pytest.approx(1.0, abs=0.01)
    assert stats_good["bbox_mm"] == {"x": 10.0, "y": 10.0, "z": 10.0}

    bad_stl = tmp_path / "open_cube.stl"
    bv._write_binary_stl(bad_stl, _make_cube_tris(10.0, drop_top=True))
    stats_bad = bv.ensure_binary_and_analyze_stl(bad_stl, check_manifold=True)
    assert stats_bad["is_watertight"] is False
    assert stats_bad["boundary_half_edges"] == 4


def test_ascii_stl_auto_converts_to_binary(tmp_path: Path):
    """Ensure ASCII STL output from older OpenSCAD builds auto-converts cleanly to binary STL."""
    ascii_stl = tmp_path / "ascii_cube.stl"
    lines = ["solid cube"]
    for n, v0, v1, v2 in _make_cube_tris(10.0, drop_top=False):
        lines.append(f"  facet normal {n[0]} {n[1]} {n[2]}")
        lines.append("    outer loop")
        for v in (v0, v1, v2):
            lines.append(f"      vertex {v[0]} {v[1]} {v[2]}")
        lines.append("    endloop")
        lines.append("  endfacet")
    lines.append("endsolid cube")
    ascii_stl.write_text("\n".join(lines), encoding="utf-8")

    stats = bv.ensure_binary_and_analyze_stl(ascii_stl, check_manifold=True)
    assert stats["is_watertight"] is True
    assert stats["volume_cm3"] == pytest.approx(1.0, abs=0.01)
    assert ascii_stl.stat().st_size == 84 + 12 * 50


def test_openscad_echo_parser():
    stderr = (
        'ECHO: "Variant: height_mode=ultra_thin, bay2_mode=linttl"\n'
        'ECHO: "Outer box: 82 x 64.2 x 13.6 mm (total lid len w/ wing: 113.8 mm)"\n'
        'ECHO: "Recommended fasteners: 2x M3 x 12 mm (Bay 2) + 2x M3 nuts + 2x M2.5 x 10 mm (front T-Call holes)"\n'
    )
    info = bv.parse_openscad_echoes(stderr)
    assert info["box_mm"] == {"l": 82.0, "w": 64.2, "h": 13.6}
    assert info["total_len_with_wing_mm"] == 113.8
    assert info["wing_ext_mm"] == 31.8
    assert info["volume_reduction_pct"] == 56
    assert "M2.5 x 10 mm" in info["fasteners"]


def test_viewer_html_self_contained_and_options_match():
    """Verify the 3D visualizer has zero external CDN scripts and matches all selector buttons."""
    html = (REPO_ROOT / "viewer" / "index.html").read_text(encoding="utf-8")
    assert not re.search(r'<script[^>]+src=["\']https?://', html, re.I), "External script CDN found"
    assert not re.search(r'<link[^>]+href=["\']https?://', html, re.I), "External stylesheet CDN found"

    for v in bv.VARIANTS:
        sel = v["selector"]
        assert f'data-board="{sel["board"]}"' in html
        assert f'data-cap="{sel["cap"]}"' in html
        assert f'data-profile="{sel["profile"]}"' in html
        assert f'data-buck="{sel["buck"]}"' in html


# =============================================================================
# 2. Compiled STL & Site Metrology Tests (runs in CI + locally after build)
# =============================================================================
def _load_manifest():
    manifest_path = SITE_DIR / "variants.json"
    if not manifest_path.exists():
        if REQUIRE_SITE:
            pytest.fail(f"HEHKUBUS_REQUIRE_SITE=1 but {manifest_path} does not exist")
        pytest.skip(f"Built site not present at {SITE_DIR} (run scripts/build_variants.py --all --package-site site)")
    return json.loads(manifest_path.read_text(encoding="utf-8"))


def test_all_variants_watertight_and_grounded():
    manifest = _load_manifest()
    variants = manifest["variants"]
    assert len(variants) == 22

    for rec in variants:
        stl_path = SITE_DIR / rec["files"]["printable_stl"]
        assert stl_path.is_file(), f"Missing printable STL: {stl_path}"
        stats = bv.ensure_binary_and_analyze_stl(stl_path, check_manifold=True)
        assert stats["is_watertight"] is True, f"{rec['id']} is NOT watertight!"
        assert stats["boundary_half_edges"] == 0
        assert stats["non_manifold_half_edges"] == 0
        assert stats["triangle_count"] >= 15000
        assert 20.0 <= stats["volume_cm3"] <= 55.0
        assert _stl_z_min(stl_path) == pytest.approx(0.0, abs=0.02), f"{rec['id']} not flat on print bed Z=0"


def test_exact_variant_dimensions_regression():
    manifest = _load_manifest()
    by_id = {v["id"]: v for v in manifest["variants"]}
    assert set(by_id.keys()) == set(EXPECTED_DIMENSIONS.keys())

    for vid, (exp_l, exp_w, exp_h, exp_wing) in EXPECTED_DIMENSIONS.items():
        dim = by_id[vid]["dimensions"]
        box = dim["box_mm"]
        assert box["l"] == pytest.approx(exp_l, abs=0.1), f"{vid} length mismatch"
        assert box["w"] == pytest.approx(exp_w, abs=0.1), f"{vid} width mismatch"
        assert box["h"] == pytest.approx(exp_h, abs=0.1), f"{vid} height mismatch"
        assert dim["wing_ext_mm"] == pytest.approx(exp_wing, abs=0.1), f"{vid} wing length mismatch"
        assert dim.get("fasteners"), f"{vid} missing fastener BOM string"


def test_assembled_previews_match_closed_box_envelope():
    manifest = _load_manifest()
    for rec in manifest["variants"]:
        asm_rel = rec["files"]["assembled_stl"]
        assert asm_rel, f"Missing assembled preview path for {rec['id']}"
        asm_path = SITE_DIR / asm_rel
        assert asm_path.is_file(), f"Missing assembled preview file: {asm_path}"
        stats = bv.ensure_binary_and_analyze_stl(asm_path, check_manifold=False)
        dim = rec["dimensions"]
        exp_total_x = dim["total_len_with_wing_mm"]
        exp_y = dim["box_mm"]["w"]
        exp_z = dim["box_mm"]["h"]
        assert stats["bbox_mm"]["x"] == pytest.approx(exp_total_x, abs=0.2), f"{rec['id']} assembled X mismatch"
        assert stats["bbox_mm"]["y"] == pytest.approx(exp_y, abs=0.2), f"{rec['id']} assembled Y mismatch"
        assert stats["bbox_mm"]["z"] == pytest.approx(exp_z, abs=0.2), f"{rec['id']} assembled Z mismatch"


def test_site_bundle_and_assets_complete():
    manifest = _load_manifest()
    assert (SITE_DIR / "index.html").is_file()
    assert (SITE_DIR / "pcb" / "t91_perfboard.html").is_file()

    zip_path = SITE_DIR / manifest["bundle_zip"]
    assert zip_path.is_file()
    with zipfile.ZipFile(zip_path) as zf:
        names = set(zf.namelist())
    for rec in manifest["variants"]:
        assert f"stl/{rec['files']['download_filename']}" in names
    assert "hehkubus_tcall_a7670.scad" in names
    assert "README.md" in names
    assert "COMPONENTS.md" in names
    assert "LICENSE" in names
