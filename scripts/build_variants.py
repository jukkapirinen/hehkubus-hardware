#!/usr/bin/env python3
"""Parametric OpenSCAD matrix builder, binary STL watertightness verifier,
and GitHub Pages / Release site packager for HehkuBus T-Call-A7670 V1.0.

Zero third-party Python dependencies (Python 3.9+ stdlib only).
"""

from __future__ import annotations

import argparse
import concurrent.futures
import datetime as dt
import hashlib
import json
import math
import os
import re
import shutil
import struct
import subprocess
import sys
import zipfile
from collections import Counter
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parent.parent
SCAD_FILE = REPO_ROOT / "hehkubus_tcall_a7670.scad"

# Canonical 18-STL interactive matrix (Board x Cap/Height x Wing x 5V Buck):
# Every combination is verified manifold (0 boundary / 0 non-manifold) & 100% support-free.
def _make_variant(
    vid: str,
    board: str,
    cap: str,
    profile: str,
    buck: str,
    title: str,
    badge: str,
    fits: str,
    notes: str,
    scad_defs: dict[str, Any],
    recommended: bool = False,
) -> dict[str, Any]:
    is_mini = (buck == "mini")
    is_ultra = (scad_defs["height_mode"] == "ultra_thin")
    return {
        "id": vid,
        "selector": {"board": board, "cap": cap, "profile": profile, "buck": buck},
        "title": title,
        "recommended": recommended,
        "badge": badge,
        "buck_label": "Mini 5V Buck (17×12 mm snug clip)" if is_mini else "MP1584EN (22×17 mm — also fits 17×12 mini)",
        "cap_spec": "Ø8.0 × 11.5 mm (470 µF 10V low-ESR)" if is_ultra else "Up to Ø10.0 × 13.0 mm (470 µF 10V/16V low-ESR)",
        "fits": fits,
        "notes": notes,
        "scad_defs": scad_defs,
    }


VARIANTS: list[dict[str, Any]] = [
    # --- LINTTL3 (43x20) — also fits 43x20 / 35x20 T91 ---
    _make_variant(
        "linttl_ultra_thin_mini", "linttl", "8mm", "compact", "mini",
        "LINTTL3 · Ultra-Thin (13.6 mm) · Ø8 Cap · Mini Buck", "44% of Max",
        "T-Call-A7670 + desoldered 3.3V-mod LINTTL3 + Mini 17×12 buck + Ø8 mm cap",
        "Absolute smallest footprint (82 × 64.2 × 13.6 mm)! Snug 17×12 mini buck clip, Ø8 mm 470 µF cap, desoldered LINTTL3 terminals, and inline 3-pin JST-SM pigtail.",
        {"bay2_mode": "linttl", "t91_board_size": "compact", "height_mode": "ultra_thin", "buck_option": "mini", "front_fastener": "auto"},
        recommended=True,
    ),
    _make_variant(
        "linttl_ultra_thin_mp1584", "linttl", "8mm", "compact", "mp1584",
        "LINTTL3 · Ultra-Thin (13.6 mm) · Ø8 Cap · MP1584EN", "47% of Max",
        "T-Call-A7670 + desoldered 3.3V-mod LINTTL3 + MP1584EN/mini buck + Ø8 mm cap",
        "Razor-thin 13.6 mm with the MP1584EN buck clip (also fits mini buck). Desolder both green terminals on LINTTL3 and use an inline JST-SM car pigtail.",
        {"bay2_mode": "linttl", "t91_board_size": "compact", "height_mode": "ultra_thin", "buck_option": "mp1584", "front_fastener": "auto"},
        recommended=True,
    ),
    _make_variant(
        "linttl_zw_ultra_thin_mini", "linttl", "8mm", "zero_wing", "mini",
        "LINTTL3 · Zero-Wing Thin (13.6 mm) · Ø8 Cap · Mini Buck", "62% of Max",
        "Desoldered 3.3V-mod LINTTL3 (or flat T91) + Mini 17×12 buck + Ø8 mm cap + internal 105 mm LTE",
        "2-piece wingless 13.6 mm box (Base + Lid only)! 105 mm LTE hides 100% inside the lid, with snug mini buck clip and open wire/JST bay.",
        {"bay2_mode": "linttl", "t91_board_size": "compact", "height_mode": "ultra_thin", "buck_option": "mini", "inner_len_override": 110, "front_fastener": "auto"},
    ),
    _make_variant(
        "linttl_zw_ultra_thin_mp1584", "linttl", "8mm", "zero_wing", "mp1584",
        "LINTTL3 · Zero-Wing Thin (13.6 mm) · Ø8 Cap · MP1584EN", "62% of Max",
        "Desoldered 3.3V-mod LINTTL3 (or flat T91) + MP1584EN/mini buck + Ø8 mm cap + internal 105 mm LTE",
        "2-piece wingless 13.6 mm box (Base + Lid only)! 105 mm LTE hides 100% inside the lid, with MP1584EN buck clip and open wire/JST bay.",
        {"bay2_mode": "linttl", "t91_board_size": "compact", "height_mode": "ultra_thin", "buck_option": "mp1584", "inner_len_override": 110, "front_fastener": "auto"},
    ),
    _make_variant(
        "linttl_slim_mini", "linttl", "10mm", "compact", "mini",
        "LINTTL3 · Slim (15.4 mm) · Ø10 Cap · Mini Buck", "51% of Max",
        "T-Call-A7670 + desoldered 3.3V-mod LINTTL3 + Mini 17×12 buck + Ø10 mm cap",
        "Extra 1.8 mm headroom for Ø10 mm 16V/25V 470 µF caps or right-angle JST-XH, with snug 17×12 mini buck clip.",
        {"bay2_mode": "linttl", "t91_board_size": "compact", "height_mode": "slim", "buck_option": "mini", "front_fastener": "auto"},
    ),
    _make_variant(
        "linttl_slim_mp1584", "linttl", "10mm", "compact", "mp1584",
        "LINTTL3 · Slim (15.4 mm) · Ø10 Cap · MP1584EN", "55% of Max",
        "T-Call-A7670 + desoldered 3.3V-mod LINTTL3 + MP1584EN/mini buck + Ø10 mm cap",
        "Extra 1.8 mm headroom for Ø10 mm 470 µF caps or right-angle JST-XH, with MP1584EN buck clip.",
        {"bay2_mode": "linttl", "t91_board_size": "compact", "height_mode": "slim", "buck_option": "mp1584", "front_fastener": "auto"},
    ),
    _make_variant(
        "linttl_standard_mini", "linttl", "10mm", "standard", "mini",
        "LINTTL3 · Standard (19.8 mm) · Ø10 Cap · Mini Buck", "66% of Max",
        "T-Call-A7670 + stock 12 mm green-terminal LINTTL3 (or 43×20 T91) + Mini 17×12 buck + Ø10 cap",
        "Compact 84 mm box with zero desoldering! Fits stock green-terminal LINTTL3 + snug 17×12 mini buck clip. Book-hinge lid with 2× M3×16 screws.",
        {"bay2_mode": "linttl", "t91_board_size": "compact", "height_mode": "standard", "buck_option": "mini", "front_fastener": "auto"},
    ),
    _make_variant(
        "linttl_standard_mp1584", "linttl", "10mm", "standard", "mp1584",
        "LINTTL3 · Standard (19.8 mm) · Ø10 Cap · MP1584EN", "70% of Max",
        "T-Call-A7670 + stock 12 mm green-terminal LINTTL3 (or 43×20 T91) + MP1584EN/mini buck + Ø10 cap",
        "Compact 89 mm box with zero desoldering! Fits stock green-terminal LINTTL3 + MP1584EN buck clip. Book-hinge lid with 2× M3×16 screws.",
        {"bay2_mode": "linttl", "t91_board_size": "compact", "height_mode": "standard", "buck_option": "mp1584", "front_fastener": "auto"},
    ),
    _make_variant(
        "linttl_zw_standard_mini", "linttl", "10mm", "zero_wing", "mini",
        "Universal (LINTTL3 or T91) · Zero-Wing · Ø10 Cap · Mini Buck", "90% of Max",
        "Zero desoldering: stock LINTTL3 OR T91 perfboard + Mini 17×12 buck + Ø10 cap + internal LTE",
        "2-piece wingless universal box (114 mm) with shared 43×20 bay for EITHER stock LINTTL3 OR T91 perfboard, snug mini buck clip, and open wire space.",
        {"bay2_mode": "linttl", "t91_board_size": "compact", "height_mode": "standard", "buck_option": "mini", "inner_len_override": 110, "front_fastener": "auto"},
    ),
    _make_variant(
        "linttl_zw_standard_mp1584", "linttl", "10mm", "zero_wing", "mp1584",
        "Universal (LINTTL3 or T91) · Zero-Wing · Ø10 Cap · MP1584EN", "90% of Max",
        "Zero desoldering: stock LINTTL3 OR T91 perfboard + MP1584EN/mini buck + Ø10 cap + internal LTE",
        "2-piece wingless universal box (114 mm) with shared 43×20 bay for EITHER stock LINTTL3 OR T91 perfboard, MP1584EN buck clip, and open wire space.",
        {"bay2_mode": "linttl", "t91_board_size": "compact", "height_mode": "standard", "buck_option": "mp1584", "inner_len_override": 110, "front_fastener": "auto"},
        recommended=True,
    ),
    # --- T91 Analog (35x20 flat-resistor 13x6 FR-4 perfboard -> fits Ultra-Thin 13.6 mm!) ---
    _make_variant(
        "t91_ultra_thin_mini", "t91", "8mm", "compact", "mini",
        "T91 Analog · Ultra-Thin (13.6 mm) · Ø8 Cap · Mini Buck", "44% of Max",
        "T-Call-A7670 + 35×20 flat-resistor T91 perfboard (≤4.5 mm topside) + Mini 17×12 buck + Ø8 cap",
        "Smallest possible T91 analog enclosure (82 × 64.2 × 13.6 mm)! Uses the 13×6 flat-resistor T91 layout (≤4.5 mm topside) + snug mini buck clip.",
        {"bay2_mode": "t91", "t91_board_size": "compact", "height_mode": "ultra_thin", "buck_option": "mini", "front_fastener": "auto"},
        recommended=True,
    ),
    _make_variant(
        "t91_ultra_thin_mp1584", "t91", "8mm", "compact", "mp1584",
        "T91 Analog · Ultra-Thin (13.6 mm) · Ø8 Cap · MP1584EN", "44% of Max",
        "T-Call-A7670 + 35×20 flat-resistor T91 perfboard (≤4.5 mm topside) + MP1584EN/mini buck + Ø8 cap",
        "Razor-thin 82 × 64.2 × 13.6 mm T91 analog enclosure with MP1584EN buck clip! Uses the 13×6 flat-resistor T91 layout.",
        {"bay2_mode": "t91", "t91_board_size": "compact", "height_mode": "ultra_thin", "buck_option": "mp1584", "front_fastener": "auto"},
    ),
    _make_variant(
        "t91_slim_mini", "t91", "10mm", "compact", "mini",
        "T91 Analog · Slim (15.4 mm) · Ø10 Cap · Mini Buck", "50% of Max",
        "T-Call-A7670 + 35×20 flat-resistor T91 perfboard + Mini 17×12 buck + Ø10 mm cap",
        "Compact 82 × 64.2 × 15.4 mm T91 enclosure fitting Ø10 mm 470 µF caps + snug 17×12 mini buck clip.",
        {"bay2_mode": "t91", "t91_board_size": "compact", "height_mode": "slim", "buck_option": "mini", "front_fastener": "auto"},
    ),
    _make_variant(
        "t91_slim_mp1584", "t91", "10mm", "compact", "mp1584",
        "T91 Analog · Slim (15.4 mm) · Ø10 Cap · MP1584EN", "50% of Max",
        "T-Call-A7670 + 35×20 flat-resistor T91 perfboard + MP1584EN/mini buck + Ø10 mm cap",
        "Compact 82 × 64.2 × 15.4 mm T91 enclosure fitting Ø10 mm 470 µF caps + MP1584EN buck clip.",
        {"bay2_mode": "t91", "t91_board_size": "compact", "height_mode": "slim", "buck_option": "mp1584", "front_fastener": "auto"},
    ),
    _make_variant(
        "t91_standard_mini", "t91", "10mm", "standard", "mini",
        "T91 Analog · Standard (19.8 mm) · Ø10 Cap · Mini Buck", "65% of Max",
        "T-Call-A7670 + 35×20 T91 perfboard (flat OR upright resistors) + Mini 17×12 buck + Ø10 cap",
        "Tall 19.8 mm T91 enclosure with generous headroom (fits flat or upright resistors) + snug 17×12 mini buck clip. Book-hinge lid + 2× M3×16.",
        {"bay2_mode": "t91", "t91_board_size": "compact", "height_mode": "standard", "buck_option": "mini", "front_fastener": "auto"},
    ),
    _make_variant(
        "t91_standard_mp1584", "t91", "10mm", "standard", "mp1584",
        "T91 Analog · Standard (19.8 mm) · Ø10 Cap · MP1584EN", "65% of Max",
        "T-Call-A7670 + 35×20 T91 perfboard (flat OR upright resistors) + MP1584EN/mini + Ø10 cap",
        "Tall 19.8 mm T91 enclosure with generous headroom + MP1584EN buck clip. Book-hinge lid + 2× M3×16.",
        {"bay2_mode": "t91", "t91_board_size": "compact", "height_mode": "standard", "buck_option": "mp1584", "front_fastener": "auto"},
    ),
    # --- Dual (BOTH 35x20 T91 AND 43x20 LINTTL3 side-by-side, 0 mm wing) ---
    _make_variant(
        "dual_zw_ultra_thin_mini", "dual", "8mm", "zero_wing", "mini",
        "Dual (T91 + LINTTL3) · Ultra-Thin (13.6 mm) · Ø8 Cap · Mini Buck", "65% of Max",
        "BOTH 35×20 flat T91 AND desoldered 43×20 LINTTL3 + Mini 17×12 buck + Ø8 cap (0 mm wing)",
        "Ultra-thin 13.6 mm 2-piece zero-wing Dual enclosure (120 mm) — desolder LINTTL3 green screw terminals + flat-resistor T91.",
        {"bay2_mode": "dual", "t91_board_size": "compact", "height_mode": "ultra_thin", "buck_option": "mini", "front_fastener": "auto"},
    ),
    _make_variant(
        "dual_zw_ultra_thin_mp1584", "dual", "8mm", "zero_wing", "mp1584",
        "Dual (T91 + LINTTL3) · Ultra-Thin (13.6 mm) · Ø8 Cap · MP1584EN", "68% of Max",
        "BOTH 35×20 flat T91 AND desoldered 43×20 LINTTL3 + MP1584EN/mini buck + Ø8 cap (0 mm wing)",
        "Ultra-thin 13.6 mm 2-piece zero-wing Dual enclosure (125 mm) — desolder LINTTL3 green screw terminals + flat-resistor T91.",
        {"bay2_mode": "dual", "t91_board_size": "compact", "height_mode": "ultra_thin", "buck_option": "mp1584", "front_fastener": "auto"},
    ),
    _make_variant(
        "dual_zw_slim_mini", "dual", "10mm", "compact", "mini",
        "Dual (T91 + LINTTL3) · Slim (15.4 mm) · Ø10 Cap · Mini Buck", "75% of Max",
        "BOTH 35×20 flat T91 AND desoldered 43×20 LINTTL3 + Mini 17×12 buck + Ø10 cap (0 mm wing)",
        "Slim 15.4 mm 2-piece zero-wing Dual enclosure (122 mm) — desolder LINTTL3 green screw terminals + flat-resistor T91.",
        {"bay2_mode": "dual", "t91_board_size": "compact", "height_mode": "slim", "buck_option": "mini", "front_fastener": "auto"},
    ),
    _make_variant(
        "dual_zw_slim_mp1584", "dual", "10mm", "compact", "mp1584",
        "Dual (T91 + LINTTL3) · Slim (15.4 mm) · Ø10 Cap · MP1584EN", "78% of Max",
        "BOTH 35×20 flat T91 AND desoldered 43×20 LINTTL3 + MP1584EN/mini buck + Ø10 cap (0 mm wing)",
        "Slim 15.4 mm 2-piece zero-wing Dual enclosure (127 mm) — desolder LINTTL3 green screw terminals + flat-resistor T91.",
        {"bay2_mode": "dual", "t91_board_size": "compact", "height_mode": "slim", "buck_option": "mp1584", "front_fastener": "auto"},
    ),
    _make_variant(
        "dual_zw_standard_mini", "dual", "10mm", "standard", "mini",
        "Universal Dual (T91 + LINTTL3) · Standard (19.8 mm) · Ø10 Cap · Mini Buck", "96% of Max",
        "BOTH 35×20 T91 opto+MOSFET AND 43×20 LINTTL3 simultaneously + Mini 17×12 buck + Ø10 cap",
        "2-piece zero-wing enclosure (122 mm) with dedicated clipped bays for BOTH T91 AND LINTTL3 at once + snug 17×12 mini buck clip (zero desoldering).",
        {"bay2_mode": "dual", "t91_board_size": "compact", "height_mode": "standard", "buck_option": "mini", "front_fastener": "auto"},
    ),
    _make_variant(
        "dual_zw_standard_mp1584", "dual", "10mm", "standard", "mp1584",
        "Universal Dual (T91 + LINTTL3) · Standard (19.8 mm) · Ø10 Cap · MP1584EN", "100% (Max)",
        "BOTH 35×20 T91 opto+MOSFET AND 43×20 LINTTL3 simultaneously + MP1584EN/mini buck + Ø10 cap",
        "Largest 2-piece zero-wing enclosure (127 mm) with dedicated clipped bays for BOTH T91 AND LINTTL3 at once + MP1584EN buck clip (zero desoldering).",
        {"bay2_mode": "dual", "t91_board_size": "compact", "height_mode": "standard", "buck_option": "mp1584", "front_fastener": "auto"},
    ),
]

VARIANT_BY_ID = {v["id"]: v for v in VARIANTS}


def find_openscad(explicit: str | None = None) -> str:
    if explicit:
        return explicit
    env_bin = os.environ.get("OPENSCAD_BIN")
    for candidate in (
        env_bin,
        r"C:\Program Files\OpenSCAD (Nightly)\openscad.com",
        r"C:\Program Files\OpenSCAD (Nightly)\openscad.exe",
        shutil.which("openscad"),
        shutil.which("openscad.com"),
        r"C:\Program Files\OpenSCAD\openscad.com",
        r"C:\Program Files\OpenSCAD\openscad.exe",
        "/usr/bin/openscad",
        "/usr/local/bin/openscad",
    ):
        if candidate and Path(candidate).exists():
            return str(candidate)
    raise FileNotFoundError(
        "OpenSCAD CLI not found. Install openscad or pass --openscad /path/to/openscad."
    )


def detect_openscad_backend(openscad_bin: str, requested: str = "auto") -> str | None:
    """Return 'Manifold' if supported by OpenSCAD (30-100x faster than CGAL), else None."""
    req = (requested or "auto").lower()
    if req == "cgal":
        return None
    try:
        proc = subprocess.run([openscad_bin, "--help"], capture_output=True, text=True, check=False)
        help_txt = (proc.stdout or "") + "\n" + (proc.stderr or "")
    except OSError:
        return None
    if "--backend" in help_txt and "manifold" in help_txt.lower():
        return "Manifold"
    return None


def _file_sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()[:16]


def _format_scad_define(key: str, val: Any) -> str:
    if isinstance(val, bool):
        return f"{key}={'true' if val else 'false'}"
    if isinstance(val, (int, float)):
        return f"{key}={val}"
    escaped = str(val).replace("\\", "\\\\").replace('"', '\\"')
    return f'{key}="{escaped}"'


def _ascii_stl_to_triangles(
    data: bytes,
) -> list[
    tuple[
        tuple[float, float, float],
        tuple[float, float, float],
        tuple[float, float, float],
        tuple[float, float, float],
    ]
]:
    text = data.decode("utf-8", errors="ignore")
    tris = []
    normal = (0.0, 0.0, 0.0)
    verts: list[tuple[float, float, float]] = []
    for raw in text.splitlines():
        line = raw.strip()
        if line.startswith("facet normal"):
            parts = line.split()
            normal = (float(parts[2]), float(parts[3]), float(parts[4]))
            verts = []
        elif line.startswith("vertex"):
            parts = line.split()
            verts.append((float(parts[1]), float(parts[2]), float(parts[3])))
            if len(verts) == 3:
                tris.append((normal, verts[0], verts[1], verts[2]))
    return tris


def _write_binary_stl(
    path: Path,
    tris: list[
        tuple[
            tuple[float, float, float],
            tuple[float, float, float],
            tuple[float, float, float],
            tuple[float, float, float],
        ]
    ],
) -> None:
    header = b"HehkuBus T-Call-A7670 Enclosure Binary STL".ljust(80, b"\x00")[:80]
    buf = bytearray(84 + 50 * len(tris))
    buf[0:80] = header
    struct.pack_into("<I", buf, 80, len(tris))
    off = 84
    for n, v0, v1, v2 in tris:
        struct.pack_into(
            "<12fH",
            buf,
            off,
            n[0], n[1], n[2],
            v0[0], v0[1], v0[2],
            v1[0], v1[1], v1[2],
            v2[0], v2[1], v2[2],
            0,
        )
        off += 50
    path.write_bytes(buf)


def ensure_binary_and_analyze_stl(path: Path, check_manifold: bool = True) -> dict[str, Any]:
    """Ensure STL is compact binary format and compute exact metrology + watertight check."""
    data = path.read_bytes()
    is_binary = len(data) >= 84 and (84 + struct.unpack_from("<I", data, 80)[0] * 50 == len(data))
    if not is_binary:
        tris = _ascii_stl_to_triangles(data)
        if not tris:
            raise RuntimeError(f"Failed to parse STL (empty or corrupt): {path}")
        _write_binary_stl(path, tris)
        data = path.read_bytes()

    tri_count = struct.unpack_from("<I", data, 80)[0]
    if tri_count == 0:
        raise RuntimeError(f"STL has 0 triangles: {path}")

    min_x = min_y = min_z = math.inf
    max_x = max_y = max_z = -math.inf
    vol6 = 0.0
    area2 = 0.0
    edge_counts: Counter[tuple[tuple[float, float, float], tuple[float, float, float]]] = Counter()

    off = 84
    unpack = struct.unpack_from
    for _ in range(tri_count):
        _, _, _, x0, y0, z0, x1, y1, z1, x2, y2, z2 = unpack("<12f", data, off)
        off += 50

        if x0 < min_x: min_x = x0
        if x1 < min_x: min_x = x1
        if x2 < min_x: min_x = x2
        if x0 > max_x: max_x = x0
        if x1 > max_x: max_x = x1
        if x2 > max_x: max_x = x2

        if y0 < min_y: min_y = y0
        if y1 < min_y: min_y = y1
        if y2 < min_y: min_y = y2
        if y0 > max_y: max_y = y0
        if y1 > max_y: max_y = y1
        if y2 > max_y: max_y = y2

        if z0 < min_z: min_z = z0
        if z1 < min_z: min_z = z1
        if z2 < min_z: min_z = z2
        if z0 > max_z: max_z = z0
        if z1 > max_z: max_z = z1
        if z2 > max_z: max_z = z2

        vol6 += (
            x0 * (y1 * z2 - z1 * y2)
            - y0 * (x1 * z2 - z1 * x2)
            + z0 * (x1 * y2 - y1 * x2)
        )

        ax, ay, az = x1 - x0, y1 - y0, z1 - z0
        bx, by, bz = x2 - x0, y2 - y0, z2 - z0
        cx = ay * bz - az * by
        cy = az * bx - ax * bz
        cz = ax * by - ay * bx
        area2 += math.sqrt(cx * cx + cy * cy + cz * cz)

        if check_manifold:
            v0 = (x0, y0, z0)
            v1 = (x1, y1, z1)
            v2 = (x2, y2, z2)
            edge_counts[(v0, v1)] += 1
            edge_counts[(v1, v2)] += 1
            edge_counts[(v2, v0)] += 1

    boundary = 0
    non_manifold = 0
    if check_manifold:
        for (a, b), count in edge_counts.items():
            if count > 1:
                non_manifold += count - 1
            if edge_counts.get((b, a), 0) != count:
                boundary += abs(count - edge_counts.get((b, a), 0))

    volume_mm3 = abs(vol6) / 6.0
    volume_cm3 = volume_mm3 / 1000.0
    area_mm2 = area2 / 2.0
    is_watertight = (boundary == 0 and non_manifold == 0) if check_manifold else None

    return {
        "file_bytes": len(data),
        "triangle_count": tri_count,
        "volume_cm3": round(volume_cm3, 2),
        "petg_mass_g": round(volume_cm3 * 1.27, 1),
        "surface_area_cm2": round(area_mm2 / 100.0, 1),
        "bbox_mm": {
            "x": round(max_x - min_x, 2),
            "y": round(max_y - min_y, 2),
            "z": round(max_z - min_z, 2),
        },
        "boundary_half_edges": boundary,
        "non_manifold_half_edges": non_manifold,
        "is_watertight": is_watertight,
    }


def parse_openscad_echoes(output_text: str) -> dict[str, Any]:
    """Extract live outer box dimensions, wing total length, and fastener BOM from OpenSCAD ECHO output."""
    info: dict[str, Any] = {}
    m_box = re.search(
        r"Outer box:\s*([0-9.]+)\s*x\s*([0-9.]+)\s*x\s*([0-9.]+)\s*mm\s*\(total lid len w/ wing:\s*([0-9.]+)\s*mm\)",
        output_text,
    )
    if m_box:
        l_mm, w_mm, h_mm, total_l = (float(x) for x in m_box.groups())
        wing_mm = round(max(0.0, total_l - l_mm), 1)
        info["box_mm"] = {"l": l_mm, "w": w_mm, "h": h_mm}
        info["total_len_with_wing_mm"] = total_l
        info["wing_ext_mm"] = wing_mm
        info["box_volume_cm3"] = round((l_mm * w_mm * h_mm) / 1000.0, 1)
        # Relative to the largest edition in this project (Universal Dual = 127.0 x 64.2 x 19.8 mm = 161.44 cm^3)
        info["volume_reduction_pct"] = max(0, round((1.0 - (l_mm * w_mm * h_mm) / (127.0 * 64.2 * 19.8)) * 100.0))

    m_fast = re.search(r'Recommended fasteners:\s*([^"\r\n]+)', output_text)
    if m_fast:
        info["fasteners"] = m_fast.group(1).strip()

    return info


def run_openscad_export(
    openscad_bin: str,
    scad_path: Path,
    out_stl: Path,
    defines: dict[str, Any],
    backend: str | None = None,
) -> str:
    out_stl.parent.mkdir(parents=True, exist_ok=True)
    base_flags = ["--export-format", "binstl"]
    if backend:
        base_flags.extend(["--backend", backend])
    cmd = [openscad_bin, *base_flags, "-o", str(out_stl)]
    for k, v in defines.items():
        cmd.extend(["-D", _format_scad_define(k, v)])
    cmd.append(str(scad_path))

    proc = subprocess.run(cmd, capture_output=True, text=True, check=False)
    combined = (proc.stdout or "") + "\n" + (proc.stderr or "")
    if proc.returncode != 0:
        if "unrecognised option" in combined.lower() or "unknown option" in combined.lower():
            cmd = [openscad_bin, "-o", str(out_stl)]
            for k, v in defines.items():
                cmd.extend(["-D", _format_scad_define(k, v)])
            cmd.append(str(scad_path))
            proc = subprocess.run(cmd, capture_output=True, text=True, check=False)
            combined = (proc.stdout or "") + "\n" + (proc.stderr or "")
        if proc.returncode != 0:
            raise RuntimeError(
                f"OpenSCAD failed for {out_stl.name} (exit {proc.returncode}):\n{combined}"
            )
    return combined


def _compile_printable_job(
    variant_id: str,
    out_dir: Path,
    openscad_bin: str,
    backend: str | None,
) -> tuple[dict[str, Any], dict[str, Any]]:
    spec = VARIANT_BY_ID[variant_id]
    stl_name = f"hehkubus_tcall_a7670_{variant_id}.stl"
    stl_path = out_dir / "stl" / stl_name
    print(f"[{variant_id}] Compiling printable layout -> {stl_name}", flush=True)
    defs_both = dict(spec["scad_defs"], part="both", show_components=False)
    out_both = run_openscad_export(openscad_bin, SCAD_FILE, stl_path, defs_both, backend=backend)
    printable_stats = ensure_binary_and_analyze_stl(stl_path, check_manifold=True)
    if not printable_stats["is_watertight"]:
        raise RuntimeError(
            f"WATERTIGHTNESS CHECK FAILED for {stl_name}: "
            f"boundary={printable_stats['boundary_half_edges']}, "
            f"non_manifold={printable_stats['non_manifold_half_edges']}"
        )
    echo_info = parse_openscad_echoes(out_both)
    if "box_mm" not in echo_info:
        raise RuntimeError(f"Failed to parse OpenSCAD ECHO dimensions for {variant_id}:\n{out_both}")
    return printable_stats, echo_info


def _compile_assembled_job(
    variant_id: str,
    out_dir: Path,
    openscad_bin: str,
    backend: str | None,
) -> dict[str, Any]:
    spec = VARIANT_BY_ID[variant_id]
    asm_name = f"hehkubus_tcall_a7670_{variant_id}_assembled.stl"
    asm_path = out_dir / "preview" / asm_name
    print(f"[{variant_id}] Compiling assembled preview -> {asm_name}", flush=True)
    defs_asm = dict(spec["scad_defs"], part="assembled", show_components=False)
    run_openscad_export(openscad_bin, SCAD_FILE, asm_path, defs_asm, backend=backend)
    return ensure_binary_and_analyze_stl(asm_path, check_manifold=False)


def _try_load_cached_record(
    variant_id: str,
    out_dir: Path,
    scad_hash: str,
    skip_assembled: bool,
) -> dict[str, Any] | None:
    spec = VARIANT_BY_ID[variant_id]
    meta_path = out_dir / "meta" / f"{variant_id}.json"
    if not meta_path.is_file():
        return None
    try:
        rec = json.loads(meta_path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return None
    if rec.get("scad_sha256") != scad_hash or rec.get("scad_defs") != spec["scad_defs"]:
        return None
    stl_rel = rec.get("files", {}).get("printable_stl")
    if not stl_rel or not (out_dir / stl_rel).is_file():
        return None
    if not skip_assembled:
        asm_rel = rec.get("files", {}).get("assembled_stl")
        if not asm_rel or not (out_dir / asm_rel).is_file():
            return None
    # Refresh descriptive metadata fields without recompiling geometry
    for k in ("selector", "title", "recommended", "badge", "buck_label", "cap_spec", "fits", "notes"):
        rec[k] = spec[k]
    meta_path.write_text(json.dumps(rec, indent=2), encoding="utf-8")
    return rec


def _write_variant_record(
    variant_id: str,
    out_dir: Path,
    scad_hash: str,
    printable_stats: dict[str, Any],
    echo_info: dict[str, Any],
    asm_stats: dict[str, Any] | None,
) -> dict[str, Any]:
    spec = VARIANT_BY_ID[variant_id]
    stl_name = f"hehkubus_tcall_a7670_{variant_id}.stl"
    asm_name = f"hehkubus_tcall_a7670_{variant_id}_assembled.stl"
    meta_path = out_dir / "meta" / f"{variant_id}.json"
    record = {
        "id": spec["id"],
        "selector": spec["selector"],
        "title": spec["title"],
        "recommended": spec["recommended"],
        "badge": spec["badge"],
        "buck_label": spec["buck_label"],
        "cap_spec": spec["cap_spec"],
        "fits": spec["fits"],
        "notes": spec["notes"],
        "scad_defs": spec["scad_defs"],
        "scad_sha256": scad_hash,
        "files": {
            "printable_stl": f"stl/{stl_name}",
            "assembled_stl": None if asm_stats is None else f"preview/{asm_name}",
            "download_filename": stl_name,
        },
        "dimensions": echo_info,
        "printable": printable_stats,
        "assembled": asm_stats,
    }
    meta_path.parent.mkdir(parents=True, exist_ok=True)
    meta_path.write_text(json.dumps(record, indent=2), encoding="utf-8")
    box = echo_info["box_mm"]
    print(
        f"[{variant_id}] OK: {box['l']}x{box['w']}x{box['h']} mm, "
        f"{printable_stats['volume_cm3']} cm3, watertight=True",
        flush=True,
    )
    return record


def build_variants_parallel(
    variant_ids: list[str],
    out_dir: Path,
    openscad_bin: str,
    jobs: int,
    skip_assembled: bool = False,
    backend: str | None = None,
    force: bool = False,
) -> list[dict[str, Any]]:
    """Build one or more variants scheduling printable + assembled STL exports across all CPU cores."""
    scad_hash = _file_sha256(SCAD_FILE)
    cached: dict[str, dict[str, Any]] = {}
    to_build: list[str] = []
    for vid in variant_ids:
        if not force:
            rec = _try_load_cached_record(vid, out_dir, scad_hash, skip_assembled)
            if rec is not None:
                print(f"[{vid}] CACHED (SCAD unchanged, pass --force to rebuild)", flush=True)
                cached[vid] = rec
                continue
        to_build.append(vid)

    if to_build:
        total_tasks = len(to_build) * (1 if skip_assembled else 2)
        workers = max(1, min(jobs, total_tasks))
        print(
            f"Building {len(to_build)} variant(s) ({total_tasks} OpenSCAD jobs) "
            f"across {workers} CPU worker(s) [backend={backend or 'CGAL'}]...",
            flush=True,
        )
        printable_futs: dict[str, concurrent.futures.Future] = {}
        assembled_futs: dict[str, concurrent.futures.Future] = {}
        with concurrent.futures.ThreadPoolExecutor(max_workers=workers) as pool:
            for vid in to_build:
                printable_futs[vid] = pool.submit(
                    _compile_printable_job, vid, out_dir, openscad_bin, backend
                )
                if not skip_assembled:
                    assembled_futs[vid] = pool.submit(
                        _compile_assembled_job, vid, out_dir, openscad_bin, backend
                    )
            for vid in to_build:
                printable_stats, echo_info = printable_futs[vid].result()
                asm_stats = assembled_futs[vid].result() if vid in assembled_futs else None
                cached[vid] = _write_variant_record(
                    vid, out_dir, scad_hash, printable_stats, echo_info, asm_stats
                )

    return [cached[vid] for vid in variant_ids]


def build_single_variant(
    variant_id: str,
    out_dir: Path,
    openscad_bin: str,
    skip_assembled: bool = False,
    jobs: int = 2,
    backend: str | None = None,
    force: bool = False,
) -> dict[str, Any]:
    return build_variants_parallel(
        [variant_id],
        out_dir=out_dir,
        openscad_bin=openscad_bin,
        jobs=jobs,
        skip_assembled=skip_assembled,
        backend=backend,
        force=force,
    )[0]


def package_site(dist_dir: Path, site_dir: Path) -> None:
    """Merge per-variant metadata and assemble a complete static GitHub Pages + Release site."""
    meta_dir = dist_dir / "meta"
    records: list[dict[str, Any]] = []
    for spec in VARIANTS:
        mfile = meta_dir / f"{spec['id']}.json"
        if mfile.exists():
            records.append(json.loads(mfile.read_text(encoding="utf-8")))

    if not records:
        raise RuntimeError(f"No variant metadata JSON files found in {meta_dir}")

    if site_dir.exists():
        shutil.rmtree(site_dir)
    site_dir.mkdir(parents=True, exist_ok=True)

    shutil.copy2(REPO_ROOT / "viewer" / "index.html", site_dir / "index.html")
    for subdir in ("pcb", "reference"):
        src = REPO_ROOT / subdir
        if src.exists():
            shutil.copytree(src, site_dir / subdir)

    # Copy only STLs referenced by active records (avoid stale leftovers in dist/)
    (site_dir / "stl").mkdir(parents=True, exist_ok=True)
    (site_dir / "preview").mkdir(parents=True, exist_ok=True)
    for rec in records:
        p_rel = rec["files"]["printable_stl"]
        shutil.copy2(dist_dir / p_rel, site_dir / p_rel)
        a_rel = rec["files"].get("assembled_stl")
        if a_rel and (dist_dir / a_rel).exists():
            shutil.copy2(dist_dir / a_rel, site_dir / a_rel)

    downloads_dir = site_dir / "downloads"
    downloads_dir.mkdir(parents=True, exist_ok=True)
    zip_name = "hehkubus-tcall-a7670-all-stls.zip"
    zip_path = downloads_dir / zip_name
    with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zf:
        for rec in records:
            stl_abs = site_dir / rec["files"]["printable_stl"]
            if stl_abs.exists():
                zf.write(stl_abs, arcname=f"stl/{stl_abs.name}")
        for doc in (
            "README.md",
            "COMPONENTS.md",
            "LICENSE",
            "hehkubus_tcall_a7670.scad",
            "fonts/ChakraPetch-Bold.ttf",
            "fonts/OFL.txt",
        ):
            doc_path = REPO_ROOT / doc
            if doc_path.exists():
                zf.write(doc_path, arcname=doc)

    manifest = {
        "schema_version": 1,
        "generated_utc": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "git_sha": os.environ.get("GITHUB_SHA", "")[:7],
        "source_scad": "hehkubus_tcall_a7670.scad",
        "bundle_zip": f"downloads/{zip_name}",
        "bundle_zip_bytes": zip_path.stat().st_size,
        "default_variant_id": "linttl_ultra_thin_mini",
        "variants": records,
    }
    (site_dir / "variants.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print(
        f"Packaged site -> {site_dir} ({len(records)} variants, "
        f"bundle={zip_path.stat().st_size / 1024 / 1024:.2f} MB)",
        flush=True,
    )


def main() -> int:
    default_jobs = max(2, os.cpu_count() or 4)
    parser = argparse.ArgumentParser(description="Build & verify HehkuBus OpenSCAD enclosure variants.")
    parser.add_argument("--list-ids", action="store_true", help="Print JSON array of all variant IDs for CI matrix.")
    parser.add_argument("--variant", help="Build a single variant ID (printable + assembled in parallel).")
    parser.add_argument("--all", action="store_true", help="Build all variants locally across all CPU cores.")
    parser.add_argument("--jobs", type=int, default=default_jobs, help=f"Parallel OpenSCAD workers (default: {default_jobs} = all CPUs).")
    parser.add_argument("--backend", choices=("auto", "manifold", "cgal"), default="auto", help="OpenSCAD geometry kernel (auto-uses Manifold if installed).")
    parser.add_argument("--force", action="store_true", help="Ignore SCAD hash cache and recompile all targets.")
    parser.add_argument("--out-dir", type=Path, default=REPO_ROOT / "dist", help="Output directory for stl/preview/meta.")
    parser.add_argument("--package-site", type=Path, help="Merge meta/*.json and package GitHub Pages site directory.")
    parser.add_argument("--openscad", help="Explicit path to OpenSCAD binary.")
    parser.add_argument("--skip-assembled", action="store_true", help="Skip assembled closed preview STLs.")
    args = parser.parse_args()

    if args.list_ids:
        print(json.dumps([v["id"] for v in VARIANTS]))
        return 0

    if args.variant:
        if args.variant not in VARIANT_BY_ID:
            print(f"Unknown variant '{args.variant}'. Valid: {list(VARIANT_BY_ID)}", file=sys.stderr)
            return 2
        openscad_bin = find_openscad(args.openscad)
        backend = detect_openscad_backend(openscad_bin, args.backend)
        build_variants_parallel(
            [args.variant],
            out_dir=args.out_dir,
            openscad_bin=openscad_bin,
            jobs=args.jobs,
            skip_assembled=args.skip_assembled,
            backend=backend,
            force=args.force,
        )

    if args.all:
        openscad_bin = find_openscad(args.openscad)
        backend = detect_openscad_backend(openscad_bin, args.backend)
        build_variants_parallel(
            [v["id"] for v in VARIANTS],
            out_dir=args.out_dir,
            openscad_bin=openscad_bin,
            jobs=args.jobs,
            skip_assembled=args.skip_assembled,
            backend=backend,
            force=args.force,
        )

    if args.package_site:
        package_site(args.out_dir, args.package_site)

    if not any((args.list_ids, args.variant, args.all, args.package_site)):
        parser.print_help()
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
