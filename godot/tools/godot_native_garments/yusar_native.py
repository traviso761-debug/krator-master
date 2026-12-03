#!/usr/bin/env python3
"""Godot-Native Living Yusar (`Carcosa` & `Henge` — `21.5k` Techno-Heretics) Full 1K PBR Wardrobe Builder.

Compiles **15 M+F Tiers = 180 (`90M + 90F`) 100% v2 1K PBR + `UV2` beveled garments** (`0` legacy v1 items left):
  - **Visually Unmistakable from `Wheel`'s 4-Arm Porcelain Cyber-Liches**:
      * `0%` white skull-porcelain death-masks, `0%` undead baroque-ossuary gold, `0%` 4-arm necro robes!
      * Living human **Dark-Shibuya** arcology scavengers, cyber-surgeons & HV conduit-priests:
          - Matte vulcanized black & wet-slate rain-slicks (`cloth.oilskin.tarred_seams`, `rubber.tyre`, `cloth.canvas.oiled`)
          - Woven copper Faraday hoods, cowls & RF-shielded shawls (`metal.brass.braid` / `metal.bronze` + `yusar/cyber-shibuya-conduit`)
          - Glowing amber (`#f59e24`) & electric-teal (`#1ad4c6`) HV capacitor packs, vacuum-tube filaments & biogel surgical vials (`emissiveTexture`)
          - Cyber-surgical prosthetic gauntlets, articulated titanium/copper finger-splints & forearm telemetry terminals
          - Whispered pre-Cataclysm Latin safety stencils (*ISNESLAY STILSTA*, *HV-BUS*, *SPEK-STAK*, *CARCOSA-09*, *HENGE-HV*)
            un-mirrored (`[:, ::-1]`) for clockwise `torso_tube`/`band` UVs!
  - **All 15 M+F Tiers (`12` positive crowd tiers summing to exact `Decimal("1.000000")` + `3` `0.0`-share Heroes/PC strictly last)**:
      1. `carcosa_scavenger`               (`0.140000`, `carcosa`)
      2. `henge_kiln_worker`               (`0.120000`, `henge`)
      3. `carcosa_citizen`                 (`0.130000`, `carcosa`)
      4. `cyber_surgeon`                   (`0.080000`, `carcosa`, R: `msh_yusar_surgical_bone_saw_whip`)
      5. `spek_stak_caller`                (`0.090000`, `carcosa`)
      6. `relay_linesman`                  (`0.080000`, `henge`)
      7. `lightkeeper`                     (`0.080000`, `carcosa`)
      8. `dronemaster`                     (`0.070000`, `henge`)
      9. `electropriest`                   (`0.060000`, `carcosa`, R: `msh_yusar_voltaic_ley_rifle`)
     10. `electromonk`                     (`0.060000`, `henge`,   R: `msh_yusar_carcosa_halberd`)
     11. `corsair`                         (`0.050000`, `carcosa`, R: `msh_yusar_shumar_notched_blade`, L: `msh_yusar_pallid_aegis`)
     12. `hierophant`                      (`0.040000`, `carcosa`)
     13. `crescent_vigilant`               (`0.000000`, `carcosa`, R: `msh_yusar_shumar_notched_blade`, L: `msh_yusar_pallid_aegis`)
     14. `hero_high_hierophant_of_carcosa` (`0.000000`, `carcosa`, R: `msh_yusar_voltaic_ley_rifle`,    L: `msh_yusar_pallid_aegis`)
     15. `pc_carcosa_dronemaster`          (`0.000000`, `henge`,   R: `msh_yusar_surgical_bone_saw_whip`)

Strict File Isolation:
  - Writes ONLY `godot/tools/godot_native_garments/out/yusar_manifest.json` + `.glb`/`.gshapes.bin` in `pieces/{mpfb_male,mpfb_female}/ysr_*`
  - Overwrites 100% of legacy `ysr_{m,f}_*` GIDs in `kit.json` while giving all 15 tiers 6 bespoke M+F garments (`90M + 90F = 180`)
  - Touches `0` files in `core/charactermodels/*`, `comments.json`, or `merge_native_overlay.py`.
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from concurrent.futures import ProcessPoolExecutor
from contextlib import contextmanager
import copy
from decimal import Decimal
import json
import math
import struct
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image, ImageDraw
from scipy.sparse import csr_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
GODOT_TOOLS_DIR = HERE.parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
OUT_MANIFEST_DIR = HERE / "out"

for _p in (str(HERE), str(GODOT_TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

from compiler import (  # noqa: E402
    compile_godot_garment,
    register_palette,
    srgb_hex_to_lin,
)
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, first_hit  # noqa: E402
from garments.paint import P, B, PN, C  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube, collar_disc, band  # noqa: E402
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.headgear import head_landmarks_exact, head_rings, crown_band, brim, tower_hat, turban, horn  # noqa: E402
from garments.types.accoutrements import tube as _acc_tube, rosette  # noqa: E402

CULTURE_ID = "yusar"
BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)


def tube(name: str, path: Sequence[Any], r: Any, paint: Any, n: int = 8, rigid_joint: Optional[str] = None) -> Part:
    if isinstance(r, (list, tuple)):
        pts = np.asarray(path, dtype=np.float64)
        r0, r1 = float(r[0]), float(r[-1])
        d0 = pts[1] - pts[0]
        d0 /= max(float(np.linalg.norm(d0)), 1e-9)
        d1 = pts[-1] - pts[-2]
        d1 /= max(float(np.linalg.norm(d1)), 1e-9)
        body_part = horn(name, pts, r0, r1, paint, n=n, rows=max(5, len(pts) * 2), rigid_joint=rigid_joint)
        Q_body = body_part.P
        c_top = pts[0] - d0 * (r0 * 0.06)
        c_bot = pts[-1] + d1 * (r1 * 0.06)
        Q_cap = np.concatenate([
            [c_top + (Q_body[0] - pts[0]) * 0.02, c_top + (Q_body[0] - pts[0]) * 0.94],
            Q_body,
            [c_bot + (Q_body[-1] - pts[-1]) * 0.94, c_bot + (Q_body[-1] - pts[-1]) * 0.02],
        ], axis=0)
        return Part(name, Q_cap, True, ["body"] * len(Q_cap), paint, rigid_joint=rigid_joint)
    return _acc_tube(name, path, float(r), paint, n=n, rigid_joint=rigid_joint)


# ===========================================================================================================
# 1. DARK-SHIBUYA LIVING YUSAR PALETTE, ON-DISK CONDUIT SHEET & PRE-CATACLYSM LATIN SAFETY STENCILS
# ===========================================================================================================
YSR_PALETTE_HEX: Dict[str, str] = {
    "ysr_vulcan_black":  "#13161c",  # Matte vulcanized black Dark-Shibuya rain-slick rubber
    "ysr_shibuya_slate": "#232a35",  # Wet arcology terrace slate oilskin
    "ysr_petrol_slate":  "#1c303b",  # Deep petrol-slate conduit weaver canvas
    "ysr_asphalt_grey":  "#363f4a",  # Salvaged Carcosa stack utility duck-cloth
    "ysr_faraday_copper":"#bd6029",  # Woven copper Faraday RF-shielding hood & busbar braid
    "ysr_oxid_copper":   "#8c431c",  # Weathered Henge induction-coil copper
    "ysr_bus_brass":     "#c99738",  # Vacuum-tube base & dielectric terminal brass
    "ysr_dark_titanium": "#505964",  # Cyber-surgical prosthetic splint & dark visor alloy (0% bone porcelain!)
    "ysr_surgical_steel":"#8d98a4",  # Sterile chirurgeon bone-saw & micro-prosthetic steel
    "ysr_steatite_grey": "#7b827e",  # Industrial Henge grey-olive steatite HV insulator ceramic
    "ysr_kiln_tan":      "#9c8d74",  # Unbleached Henge foundry pigskin & stoneware apron
    "ysr_hv_amber":      "#f59e24",  # Glowing amber HV capacitor & vacuum-cathode filament
    "ysr_hv_teal":       "#1ad4c6",  # Glowing electric-teal HV bus & telemetry optic
    "ysr_biogel_mint":   "#25cc96",  # Living chirurgeon biogel splice fluid
    "ysr_stencil_cream": "#dfd9c8",  # Faded pre-Cataclysm Latin industrial safety stencil ink
    "ysr_caution_ochre": "#e09a28",  # Industrial HV-BUS hazard stripe ochre
}

YSR_PATTERNS: Dict[str, str] = {
    "pat_shibuya_conduit": "yusar/cyber-shibuya-conduit",
    "pat_glyph_band":      "ancients/glyph-band",
    "pat_glyph_band_b":    "ancients/glyph-band-b",
}

_PAT_CACHE: Dict[str, np.ndarray] = {}
_STENCIL_CACHE: Dict[Tuple[str, int, int, bool], np.ndarray] = {}

# Crisp 5x7 industrial pre-Cataclysm Latin stencil font (`ISNESLAY STILSTA`, `HV-BUS`, `SPEK-STAK`, `CARCOSA`, `HENGE`)
_FONT_5X7: Dict[str, Tuple[str, ...]] = {
    "A": ("01110", "10001", "10001", "11111", "10001", "10001", "10001"),
    "B": ("11110", "10001", "10001", "11110", "10001", "10001", "11110"),
    "C": ("01111", "10000", "10000", "10000", "10000", "10000", "01111"),
    "D": ("11110", "10001", "10001", "10001", "10001", "10001", "11110"),
    "E": ("11111", "10000", "10000", "11110", "10000", "10000", "11111"),
    "F": ("11111", "10000", "10000", "11110", "10000", "10000", "10000"),
    "G": ("01111", "10000", "10000", "10011", "10001", "10001", "01111"),
    "H": ("10001", "10001", "10001", "11111", "10001", "10001", "10001"),
    "I": ("01110", "00100", "00100", "00100", "00100", "00100", "01110"),
    "K": ("10001", "10010", "10100", "11000", "10100", "10010", "10001"),
    "L": ("10000", "10000", "10000", "10000", "10000", "10000", "11111"),
    "M": ("10001", "11011", "10101", "10101", "10001", "10001", "10001"),
    "N": ("10001", "11001", "10101", "10011", "10001", "10001", "10001"),
    "O": ("01110", "10001", "10001", "10001", "10001", "10001", "01110"),
    "P": ("11110", "10001", "10001", "11110", "10000", "10000", "10000"),
    "R": ("11110", "10001", "10001", "11110", "10100", "10010", "10001"),
    "S": ("01111", "10000", "10000", "01110", "00001", "00001", "11110"),
    "T": ("11111", "00100", "00100", "00100", "00100", "00100", "00100"),
    "U": ("10001", "10001", "10001", "10001", "10001", "10001", "01110"),
    "V": ("10001", "10001", "10001", "10001", "10001", "01010", "00100"),
    "Y": ("10001", "10001", "01010", "00100", "00100", "00100", "00100"),
    "0": ("01110", "10011", "10101", "10101", "11001", "10001", "01110"),
    "4": ("10010", "10010", "10010", "11111", "00010", "00010", "00010"),
    "9": ("01110", "10001", "10001", "01111", "00001", "00001", "01110"),
    "-": ("00000", "00000", "00000", "01110", "00000", "00000", "00000"),
    " ": ("00000", "00000", "00000", "00000", "00000", "00000", "00000"),
}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 1024:
        with open(rp, "rb") as f:
            if f.read(32).startswith(b"version https://git-lfs"):
                return None
        return rp
    return None


def verify_all_patterns() -> None:
    for k, rel in YSR_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None:
            raise FileNotFoundError(f"Missing on-disk Yusar pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_sheet(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.28) -> np.ndarray:
    if key not in _PAT_CACHE:
        rel = YSR_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _PAT_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _PAT_CACHE[key]
    H, W = max(int(h), 1), max(int(w), 1)
    sh, sw = src.shape[:2]
    rx = max(1.0, round(max(aspect, 0.5) * 1.5))
    ry = max(1.0, round(1.5 / max(aspect, 0.5)))
    yy = ((np.linspace(0.0, ry, H, endpoint=False) % 1.0) * sh).astype(int) % sh
    xx = ((np.linspace(0.0, rx, W, endpoint=False) % 1.0) * sw).astype(int) % sw
    samp = src[np.ix_(yy, xx)].astype(np.float64)
    lum = 0.299 * samp[..., 0] + 0.587 * samp[..., 1] + 0.114 * samp[..., 2]
    p10, p90 = float(np.percentile(lum, 10)), float(np.percentile(lum, 90))
    t = np.clip((lum - p10) / max(p90 - p10, 0.06), 0.0, 1.0)[..., None]
    pal = np.asarray(bg)[None, None, :] * (1.0 - t) + np.asarray(fg)[None, None, :] * t
    return np.clip((1.0 - blend) * samp + blend * pal, 0.0, 1.0)


def _render_latin_stencil_mask(text: str, w: int, h: int, unmirror_u: bool = True) -> np.ndarray:
    """Render pre-Cataclysm Latin industrial safety stencil (`ISNESLAY STILSTA` / `HV-BUS`) into `(H, W)` mask.
    Un-mirrored (`[:, ::-1]`) for clockwise `torso_tube`/`band` UV wrap!"""
    H_t, W_t = max(int(h), 1), max(int(w), 1)
    ck = (text.upper(), W_t, H_t, bool(unmirror_u))
    if ck in _STENCIL_CACHE:
        return _STENCIL_CACHE[ck]
    txt = text.upper()
    W_u, H_u = max(W_t, 160), max(H_t, 40)
    im = Image.new("L", (W_u, H_u), 0)
    dr = ImageDraw.Draw(im)
    n_ch = max(len(txt), 1)
    tot_cols = n_ch * 6 - 1
    sc = min((W_u * 0.84) / max(tot_cols, 1), (H_u * 0.62) / 7.0)
    ox = 0.5 * (W_u - tot_cols * sc)
    oy = 0.5 * (H_u - 7.0 * sc)
    for idx, ch in enumerate(txt):
        grid = _FONT_5X7.get(ch, _FONT_5X7[" "])
        bx = ox + idx * 6.0 * sc
        for r_i, row_s in enumerate(grid):
            # Subtle stencil bridge gap on middle row for authentic industrial spray-stencil feel
            for c_i, bit in enumerate(row_s):
                if bit == "1":
                    x0 = bx + c_i * sc
                    y0 = oy + r_i * sc
                    dr.rectangle([x0, y0, x0 + sc * 0.88, y0 + sc * 0.88], fill=255)
    mask = (np.asarray(im, dtype=np.float32) / 255.0).astype(np.float64)
    if unmirror_u:
        mask = mask[:, ::-1].copy()
    if W_t != W_u or H_t != H_u:
        yi = np.linspace(0, H_u - 1, H_t).astype(int)
        xi = np.linspace(0, W_u - 1, W_t).astype(int)
        mask = mask[np.ix_(yi, xi)]
    _STENCIL_CACHE[ck] = mask
    return mask


def _custom_yusar_motif(style: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0) -> Optional[np.ndarray]:
    parts_s = style.split(":") if isinstance(style, str) else [""]
    base = parts_s[0]
    arg = parts_s[1] if len(parts_s) > 1 else ""
    H, W = max(int(h), 1), max(int(w), 1)
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / W
    v = (yy + 0.5) / H
    fg_a = np.asarray(fg, dtype=np.float64)
    bg_a = np.asarray(bg, dtype=np.float64)

    if base == "ysr_faraday_weave":
        # Woven copper Faraday RF-shielding mesh fused with `yusar/cyber-shibuya-conduit`
        tex = _sample_sheet("pat_shibuya_conduit", W, H, fg_a, bg_a, aspect=aspect, blend=0.32)
        nx = max(10.0, round(20.0 * max(aspect, 0.5)))
        ny = max(10.0, round(20.0 / max(aspect, 0.5)))
        gu = (u * nx) % 1.0
        gv = (v * ny) % 1.0
        warp = (np.abs(gu - 0.5) < 0.24)
        weft = (np.abs(gv - 0.5) < 0.24)
        mesh = np.broadcast_to(bg_a, (H, W, 3)).copy()
        mesh[warp | weft] = C["ysr_faraday_copper"]
        mesh[warp & weft] = np.clip(np.asarray(C["ysr_faraday_copper"]) * 1.18, 0.0, 1.0)
        return np.clip(0.56 * mesh + 0.44 * tex, 0.0, 1.0)

    if base == "ysr_rainslick_conduit":
        # Matte vulcanized black/slate Dark-Shibuya rain-slick w/ welded seam channels + amber/teal conduit piping
        tex = _sample_sheet("pat_shibuya_conduit", W, H, fg_a, bg_a, aspect=aspect, blend=0.35)
        seam_v = (np.abs(((v * 5.0) % 1.0) - 0.5) < 0.045)
        seam_u = (np.abs(((u * 4.0) % 1.0) - 0.5) < 0.035)
        trace = (np.abs(((v * 5.0) % 1.0) - 0.18) < 0.025) & (((np.floor(u * 16.0) % 3) != 0))
        out = 0.62 * np.broadcast_to(bg_a, (H, W, 3)).copy() + 0.38 * tex
        out[seam_v | seam_u] *= 0.62
        out[trace] = fg_a
        return np.clip(out, 0.0, 1.0)

    if base == "ysr_latin_stencil":
        # Whispered pre-Cataclysm Latin safety stencil (`ISNESLAY STILSTA` / `HV-BUS` / `SPEK-STAK`) + hazard chevrons
        label_map = {
            "isneslay": "ISNESLAY STILSTA",
            "hvbus":    "HV-BUS 440V",
            "spek":     "SPEK-STAK",
            "carcosa":  "CARCOSA-09",
            "henge":    "HENGE-HV",
        }
        phrase = label_map.get(arg, "ISNESLAY STILSTA")
        out = np.broadcast_to(bg_a, (H, W, 3)).copy()
        chev = (((u * 22.0 + v * 4.0) % 1.0) < 0.42) & ((v < 0.14) | (v > 0.86))
        out[chev] = C["ysr_caution_ochre"]
        sm = _render_latin_stencil_mask(phrase, W, H, unmirror_u=True)[..., None]
        # Slightly weathered stencil ink (`88%` opacity)
        ink = np.asarray(C["ysr_stencil_cream"])[None, None, :]
        return np.clip(out * (1.0 - 0.88 * sm) + ink * (0.88 * sm), 0.0, 1.0)

    if base == "ysr_hv_capacitor_grid":
        # Glowing amber & teal HV capacitor cells framed by dark-titanium busbars
        cu = (u * 6.0) % 1.0
        cv = (v * 4.0) % 1.0
        frame_m = (cu < 0.13) | (cu > 0.87) | (cv < 0.11) | (cv > 0.89)
        core_m = (np.abs(cu - 0.50) < 0.16) & (cv > 0.20) & (cv < 0.80)
        glow = np.exp(-((cu - 0.50) / 0.24) ** 2) * np.exp(-((cv - 0.50) / 0.34) ** 2)
        out = bg_a[None, None, :] * (1.0 - 0.55 * glow[..., None]) + fg_a[None, None, :] * (0.55 * glow[..., None])
        out[frame_m] = C["ysr_vulcan_black"]
        out[core_m] = fg_a
        return np.clip(out, 0.0, 1.0)

    if base == "ysr_steatite_rib":
        # Industrial Henge ribbed steatite HV insulator ceramic + braided copper busbars (0% bone-white skull porcelain!)
        rib = 0.76 + 0.24 * np.cos(v * 20.0 * math.pi)
        bus = np.abs(((u * 4.0) % 1.0) - 0.5) < 0.075
        out = bg_a[None, None, :] * rib[..., None]
        out[bus] = C["ysr_faraday_copper"]
        out[(v < 0.08) | (v > 0.92)] = fg_a
        return np.clip(out, 0.0, 1.0)

    if base == "ysr_spek_waveform":
        bar_u = (u * 14.0) % 1.0
        amp = 0.16 + 0.30 * np.abs(np.sin(np.floor(u * 14.0) * 1.7 + 0.6))
        on = (bar_u > 0.20) & (bar_u < 0.80) & (np.abs(v - 0.50) < amp)
        mid = np.abs(v - 0.50) < 0.035
        out = np.broadcast_to(bg_a, (H, W, 3)).copy()
        out[on] = fg_a
        out[mid] = C["ysr_hv_teal"]
        return np.clip(out, 0.0, 1.0)

    return None


@contextmanager
def yusar_motif_scope():
    verify_all_patterns()
    register_palette(YSR_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in YSR_PATTERNS:
            return _sample_sheet(base, w, h, fg, bg, aspect=aspect)
        cust = _custom_yusar_motif(style, w, h, fg, bg, aspect=aspect)
        if cust is not None:
            return cust
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# 2. GEOMETRY, OUTSIDE-IN TECHNO-HERETIC VISORS, PROSTHETIC GAUNTLETS & ZERO-HEAD-WEIGHT HELPERS
# ===========================================================================================================
def _flat(items: Sequence[Any]) -> List[Part]:
    out: List[Part] = []
    for it in items:
        if it is None:
            continue
        if isinstance(it, (list, tuple)):
            out.extend(_flat(it))
        else:
            out.append(it)
    return out


def _tag_pbr(parts_or_part: Any, **pbr_kwargs: Any) -> Any:
    for pt in _flat([parts_or_part]):
        cur = dict(getattr(pt, "pbr", None) or {})
        cur.update(pbr_kwargs)
        pt.pbr = cur
    return parts_or_part


def _dense_surface_pts(host_parts: Any) -> Optional[np.ndarray]:
    chunks = []
    for hp in _flat([host_parts]):
        if getattr(hp, "P", None) is None or hp.P.ndim != 3:
            continue
        Pg = hp.P
        Pw = np.concatenate([Pg, Pg[:, :1]], axis=1) if getattr(hp, "closed", False) else Pg
        chunks.append(Pg.reshape(-1, 3))
        if Pw.shape[1] >= 2:
            for uc in (0.25, 0.50, 0.75):
                chunks.append(((1.0 - uc) * Pw[:, :-1] + uc * Pw[:, 1:]).reshape(-1, 3))
        if Pw.shape[0] >= 2:
            for ur in (0.25, 0.50, 0.75):
                Pr = (1.0 - ur) * Pw[:-1] + ur * Pw[1:]
                chunks.append(Pr[:, :-1].reshape(-1, 3) if getattr(hp, "closed", False) else Pr.reshape(-1, 3))
                if Pr.shape[1] >= 2:
                    chunks.append((0.5 * (Pr[:, :-1] + Pr[:, 1:])).reshape(-1, 3))
    return np.vstack(chunks) if chunks else None


def _nearest_pt(pts_flat: np.ndarray, target: np.ndarray) -> np.ndarray:
    idx = int(np.argmin(np.linalg.norm(pts_flat - np.asarray(target, dtype=np.float64), axis=1)))
    return pts_flat[idx].copy()


def _pre_expand_trunk_for_sleeves(trunk_pt: Part, slv_parts: Sequence[Part]) -> None:
    if not slv_parts or trunk_pt is None:
        return
    SHOULDER, TOP = core.SHOULDER, core.TOP
    x_sh_piv = abs(float(J("LeftArm")[0]))
    n_ang = 72
    ang_grid = np.linspace(0.0, 2.0 * math.pi, n_ang, endpoint=False)
    R_t = trunk_pt.P.shape[0]
    zs_t = np.array([float(trunk_pt.P[r, :, 2].mean()) for r in range(R_t)])
    order_z = np.argsort(zs_t)
    zs_s = zs_t[order_z]
    r_prof = np.zeros((R_t, n_ang), dtype=np.float64)
    xmax_s = np.zeros(R_t, dtype=np.float64)
    for idx_r, r in enumerate(order_z):
        c2 = spine_at(zs_s[idx_r])[:2]
        dx = trunk_pt.P[r, :, 0] - c2[0]
        dy = trunk_pt.P[r, :, 1] - c2[1]
        rr = np.hypot(dx, dy)
        aa = np.mod(np.arctan2(dx, dy), 2.0 * math.pi)
        ord_a = np.argsort(aa)
        r_prof[idx_r] = np.interp(
            ang_grid,
            np.concatenate([aa[ord_a] - 2.0 * math.pi, aa[ord_a], aa[ord_a] + 2.0 * math.pi]),
            np.tile(rr[ord_a], 3),
        )
        xmax_s[idx_r] = float(np.abs(trunk_pt.P[r, :, 0]).max())

    def _eval_r(pz: float, ang: float) -> float:
        z_cl = float(np.clip(pz, zs_s[0], zs_s[-1]))
        i_hi = int(np.searchsorted(zs_s, z_cl, side="right"))
        i_lo = max(0, min(len(zs_s) - 1, i_hi - 1))
        i_hi = max(0, min(len(zs_s) - 1, i_hi))
        tz = 0.0 if i_lo == i_hi else (z_cl - zs_s[i_lo]) / max(zs_s[i_hi] - zs_s[i_lo], 1e-9)
        a_f = (float(ang) % (2.0 * math.pi)) / (2.0 * math.pi) * n_ang
        j0 = int(math.floor(a_f)) % n_ang
        j1 = (j0 + 1) % n_ang
        ta = a_f - math.floor(a_f)
        return (1.0 - tz) * ((1.0 - ta) * r_prof[i_lo, j0] + ta * r_prof[i_lo, j1]) + tz * (
            (1.0 - ta) * r_prof[i_hi, j0] + ta * r_prof[i_hi, j1]
        )

    for sp in slv_parts:
        if sp.P.shape[0] < 1:
            continue
        for c_i in range(sp.P.shape[1]):
            px, py, pz = float(sp.P[0, c_i, 0]), float(sp.P[0, c_i, 1]), float(sp.P[0, c_i, 2])
            ax = abs(px)
            if ax < x_sh_piv + 0.008 and pz >= SHOULDER - 0.045:
                c2 = spine_at(min(pz, TOP))[:2]
                dx, dy = px - c2[0], py - c2[1]
                r_cur = math.hypot(dx, dy)
                ang = math.atan2(dx, dy) % (2.0 * math.pi)
                r_lim = _eval_r(min(pz, float(zs_s[-1])), ang) - 0.0058
                if r_cur > r_lim > 0.04 and r_cur > 1e-6:
                    sp.P[0, c_i, 1] = c2[1] + dy * (r_lim / r_cur)
                if abs(dy) < 0.064:
                    valid_zm = zs_s[xmax_s >= ax - 0.005]
                    if len(valid_zm):
                        z_roof_m = float(valid_zm.max()) - 0.0048
                        if pz > z_roof_m:
                            sp.P[0, c_i, 2] = z_roof_m

    chunks_s = []
    for sp in slv_parts:
        if sp.P.shape[0] < 2:
            continue
        P_top = sp.P[: min(5, sp.P.shape[0])]
        P_w = np.concatenate([P_top, P_top[:, :1]], axis=1)
        chunks_s.extend([P_top.reshape(-1, 3), (0.5 * (P_w[:, :-1] + P_w[:, 1:])).reshape(-1, 3)])
    if not chunks_s:
        return
    slv_root_pts = np.vstack(chunks_s)
    slv_med = slv_root_pts[(np.abs(slv_root_pts[:, 0]) <= 0.295) & (slv_root_pts[:, 2] >= SHOULDER - 0.095)]
    if len(slv_med):
        slv_tree = cKDTree(slv_med)
        for r_m_i in range(trunk_pt.P.shape[0]):
            for c_m_i in range(trunk_pt.P.shape[1]):
                mp_pt = trunk_pt.P[r_m_i, c_m_i]
                if abs(float(mp_pt[0])) >= 0.085 and float(mp_pt[2]) >= SHOULDER - 0.090:
                    d_s, idx_s = slv_tree.query(mp_pt)
                    if float(d_s) < 0.042:
                        sp_v = slv_med[int(idx_s)]
                        c2 = spine_at(min(float(mp_pt[2]), TOP))[:2]
                        dx_m, dy_m = float(mp_pt[0] - c2[0]), float(mp_pt[1] - c2[1])
                        r_m_cur = math.hypot(dx_m, dy_m)
                        r_s_cur = math.hypot(float(sp_v[0] - c2[0]), float(sp_v[1] - c2[1]))
                        if r_m_cur < r_s_cur + 0.0130 and r_m_cur > 1e-6:
                            scale_m = (r_s_cur + 0.0130) / r_m_cur
                            trunk_pt.P[r_m_i, c_m_i, 0] = c2[0] + dx_m * scale_m
                            trunk_pt.P[r_m_i, c_m_i, 1] = c2[1] + dy_m * scale_m
                        if abs(dy_m) < 0.078 and float(mp_pt[2]) < float(sp_v[2]) + 0.0090:
                            trunk_pt.P[r_m_i, c_m_i, 2] = float(sp_v[2]) + 0.0090


def _tapered_sleeves(gid: str, paint: Any, ease: float = 0.0155) -> List[Part]:
    out = []
    for s in (L, R):
        a, e, h = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        pt = limb_tube(
            f"{gid}_slv_{s[0]}", None, None, ease, paint, n=28, rows=14,
            ease_end=0.0078, start_back=0.054, path=[a, e, e + (h - e) * 0.84], bvh=core.BVH_A,
            rmax=0.132, role="sleeve", side=s[0],
        )
        pt.P[..., 2] = np.minimum(pt.P[..., 2], core.TOP - 0.010)
        out.append(pt)
    return out


def _proud_belt(name: str, z_bot: float, z_top: float, paint: Any, host_parts: Any, clearance: float = 0.0095) -> Part:
    z0, z1 = max(float(z_bot), float(z_top)), min(float(z_bot), float(z_top))
    b_pt = torso_tube(name, z0, z1, 0.035, paint, n=52, rows=7, hull_from=z0, role="band")
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        R_b, C_b = b_pt.P.shape[:2]
        for r_i in range(R_b):
            pz = float(np.median(b_pt.P[r_i, :, 2]))
            b_pt.P[r_i, :, 2] = pz
            bolster = 0.0022 * math.sin(math.pi * r_i / max(R_b - 1, 1))
            c2 = spine_at(min(pz, core.TOP))[:2]
            z_m = np.abs(surf[:, 2] - pz) <= 0.024
            tv = surf[z_m] if z_m.any() else surf
            tv_d = tv[:, :2] - c2[None, :]
            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
            for c_i in range(C_b):
                dx, dy = float(b_pt.P[r_i, c_i, 0] - c2[0]), float(b_pt.P[r_i, c_i, 1] - c2[1])
                rc = math.hypot(dx, dy)
                if rc > 1e-6:
                    u_dir = np.array([dx / rc, dy / rc])
                    sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.32)
                    if sec.any():
                        r_req = float(tv_r[sec].max()) + clearance + bolster
                        b_pt.P[r_i, c_i, 0] = c2[0] + u_dir[0] * r_req
                        b_pt.P[r_i, c_i, 1] = c2[1] + u_dir[1] * r_req
        b_pt.no_conform = True
    b_pt.role = "band"
    return b_pt


def _safe_neck_ring(name: str, paint: Any, host_parts: Any) -> Part:
    z_top = core.TOP - 0.010
    z_bot = core.TOP - 0.035
    ring = _proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0068)
    ring.P[..., 2] = np.minimum(ring.P[..., 2], z_top)
    return ring


def _proud_faraday_shawl(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.088, clearance: float = 0.0098) -> Part:
    sh = collar_disc(name, min(float(width), 0.120), paint, drop=min(float(drop), 0.100), rows=9, n=52, scallop=0.0, ease=0.022)
    R_s, C_s = sh.P.shape[:2]
    x_acromion = abs(float(J("LeftArm")[0])) - 0.006
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.092 + (x_acromion - 0.092) * (u_r ** 0.75)
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            if abs(px) > x_cap:
                sh.P[r_i, c_i, 0] = math.copysign(x_cap, px)
                c2_cl = spine_at(min(pz, core.TOP))[:2]
                if abs(py - float(c2_cl[1])) <= 0.065 and pz >= core.SHOULDER - 0.035:
                    ro = np.array([sh.P[r_i, c_i, 0], py, core.TOP + 0.12])
                    hd = first_hit(ro, np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                    if hd is not None:
                        sh.P[r_i, c_i, 2] = (core.TOP + 0.12 - float(hd)) + 0.018

    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.040]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        for r_i in range(R_s):
            clr = clearance + 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            for c_i in range(C_s):
                px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
                c2 = spine_at(min(pz, core.TOP))[:2]
                c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.024)], dtype=np.float64)
                v_out = sh.P[r_i, c_i] - c_ref
                L_out = float(np.linalg.norm(v_out))
                req_L = L_out
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = tree.query(sh.P[r_i, c_i], k=min(48, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.11]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.38)
                        if ok.any():
                            req_L = max(req_L, float((nb_v[ok] @ u_out).max()) + clr)
                if req_L > L_out and L_out > 1e-6:
                    sh.P[r_i, c_i] = c_ref + (v_out / L_out) * req_L
                px2, py2, pz2 = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
                if pz2 < core.TOP - 0.018:
                    dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_xy = np.array([dx / rc, dy / rc])
                        z_m = np.abs(surf[:, 2] - pz2) <= 0.022
                        if z_m.any():
                            tv = surf[z_m]
                            tv_d = tv[:, :2] - c2[None, :]
                            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.32)
                            if sec.any():
                                r_req = float(tv_r[sec].max()) + clr
                                if rc < r_req:
                                    sh.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                    sh.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
        sh.no_conform = True
    sh.P[..., 2] = np.minimum(sh.P[..., 2], core.TOP - 0.010)
    sh.role = "band"
    return sh


def _proud_stencil_bib(name: str, z_bot: float, z_top: float, width: float, paint: Any, host_parts: Any, clearance: float = 0.0094) -> Part:
    zt_c = min(float(z_top), core.TOP - 0.016)
    rows_b, cols_b = 11, 25
    zs = np.linspace(zt_c, float(z_bot), rows_b)
    hw = 0.5 * min(float(width), 0.21)
    xs = np.linspace(-hw, hw, cols_b)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[(surf[:, 1] < 0.01) & (np.abs(surf[:, 0]) <= hw + 0.045)]
    Q = np.zeros((rows_b, cols_b, 3), dtype=np.float64)
    for r_i, pz in enumerate(zs):
        c2 = spine_at(min(pz, core.TOP))[:2]
        clr = clearance + 0.0018 * math.sin(math.pi * r_i / max(rows_b - 1, 1))
        z_m = (np.abs(surf[:, 2] - pz) <= 0.022) if (surf is not None and len(surf)) else None
        tv = surf[z_m] if (z_m is not None and z_m.any()) else surf
        for c_i, px in enumerate(xs):
            d_raw = np.array([px - float(c2[0]), -0.14], dtype=np.float64)
            u_xy = d_raw / max(float(np.linalg.norm(d_raw)), 1e-6)
            r_req = 0.135
            if tv is not None and len(tv):
                tv_d = tv[:, :2] - c2[None, :]
                tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.24)
                if sec.any():
                    r_req = float(tv_r[sec].max()) + clr
            Q[r_i, c_i] = [float(c2[0]) + u_xy[0] * r_req, float(c2[1]) + u_xy[1] * r_req, pz]
    pt = Part(name, Q, False, ["body"] * rows_b, paint, role="band")
    pt.no_conform = True
    return pt


def _proud_crossed_sash(name: str, paint: Any, host_parts: Any, width: float = 0.056, clearance: float = 0.0098) -> Part:
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.008, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.040]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        for r_i in range(R_s):
            clr = clearance + 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            for c_i in range(C_s):
                px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
                x_lim = (1.0 - u_sh) * 0.144 + u_sh * 0.104
                if abs(px) > x_lim:
                    px = math.copysign(x_lim, px)
                    s.P[r_i, c_i, 0] = px
                c2 = spine_at(min(pz, core.TOP))[:2]
                c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.020)], dtype=np.float64)
                v_out = s.P[r_i, c_i] - c_ref
                L_out = float(np.linalg.norm(v_out))
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = tree.query(s.P[r_i, c_i], k=min(48, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.085]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.42)
                        if ok.any():
                            s.P[r_i, c_i] = c_ref + u_out * (float((nb_v[ok] @ u_out).max()) + clr)
                px2, py2, pz2 = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                if pz2 < core.TOP - 0.025:
                    dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_xy = np.array([dx / rc, dy / rc])
                        z_m = np.abs(surf[:, 2] - pz2) <= 0.020
                        if z_m.any():
                            tv = surf[z_m]
                            tv_d = tv[:, :2] - c2[None, :]
                            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.30)
                            if sec.any():
                                r_req = float(tv_r[sec].max()) + clr
                                if rc < r_req:
                                    s.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                    s.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
        s.no_conform = True
    s.P[..., 2] = np.minimum(s.P[..., 2], core.TOP - 0.010)
    s.role = "band"
    return s


def _chest_hv_capacitor_node(name: str, z_pos: float, frame_paint: Any, glow_paint: Any, glow_hex: str, host_parts: Any) -> List[Part]:
    """3D Dark-Shibuya chest HV bus junction & glowing amber/teal capacitor lens (`<= 5mm` off chest garment)."""
    surf = _dense_surface_pts(host_parts)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    y_front = -0.142
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0] - float(c2[0])) <= 0.024) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.024) & (surf[:, 1] < -0.03)
        if m.any():
            y_front = float(np.percentile(surf[m, 1], 6))
    ctr = np.array([float(c2[0]), y_front - 0.0040, float(z_pos)], dtype=np.float64)
    n_out = np.array([0.0, -1.0, 0.0])
    rgt = np.array([1.0, 0.0, 0.0])
    housing = rosette(f"{name}_bus", ctr + n_out * 0.002, n_out, rgt, 0.026, frame_paint, n=8, thick=0.009)
    cell = _tag_pbr(
        rosette(f"{name}_cell", ctr + n_out * 0.007, n_out, rgt, 0.015, glow_paint, n=12, thick=0.008),
        emissive=glow_hex, emissive_energy=2.0,
    )
    for p in (housing, cell):
        p.role = "band"
        p.no_conform = True
    return [housing, cell]


def _outside_in_shibuya_optic_visor(gid: str, mask_paint: Any, copper_paint: Any, lens_paint: Any, lens_hex: str) -> List[Part]:
    """Outside-in raycast dark-titanium & copper respirator/optic visor (0% white skull porcelain!)."""
    a, b, up, bk, left, f_nose, _, f_brow, _, _ = head_landmarks_exact()
    a_sym = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    b_sym = np.array([0.0, float(b[1]), float(b[2])], dtype=np.float64)
    fwd = -bk
    rgt = -left

    rows_v, cols_v = 13, 21
    fs = np.linspace(max(float(f_brow), 0.65), -0.05, rows_v)
    angs = np.linspace(-0.44 * math.pi, 0.44 * math.pi, cols_v)
    Q_out = np.zeros((rows_v, cols_v, 3), dtype=np.float64)
    for r_i, fv in enumerate(fs):
        c_ax = a_sym + (b_sym - a_sym) * fv
        jaw_taper = 1.0 - 0.16 * max(0.0, (-fv + 0.18) / 0.28)
        for c_i, th in enumerate(angs):
            d_r = fwd * math.cos(th) + rgt * math.sin(th)
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30)
            r_skin = (0.30 - float(t_in)) if (t_in is not None and 0.035 < (0.30 - float(t_in)) < 0.190) else 0.102
            resp_box = 0.010 * math.exp(-((th / 0.24) ** 2)) * math.exp(-(((fv - float(f_nose) + 0.08) / 0.18) ** 2))
            r_tot = max(r_skin * jaw_taper + 0.0195, 0.096 * jaw_taper + 0.0195) + resp_box
            Q_out[r_i, c_i] = c_ax + d_r * r_tot

    plate = pf.solidify_plate_grid(f"{gid}_visor", Q_out, mask_paint, thick=0.0038, rim_lip=0.0016, rigid_joint="Head")
    plate.paint = mask_paint

    r_eye = 5
    r_jaw = 9
    c_mid = cols_v // 2
    optic_l = _tag_pbr(
        tube(f"{gid}_opt_l", [Q_out[r_eye, k] + fwd * 0.0042 for k in range(4, c_mid - 1)], 0.0048, lens_paint, n=8, rigid_joint="Head"),
        emissive=lens_hex, emissive_energy=2.2,
    )
    optic_r = _tag_pbr(
        tube(f"{gid}_opt_r", [Q_out[r_eye, k] + fwd * 0.0042 for k in range(c_mid + 2, cols_v - 4)], 0.0048, lens_paint, n=8, rigid_joint="Head"),
        emissive=lens_hex, emissive_energy=2.2,
    )
    copper_brow = tube(
        f"{gid}_bus_brow", [Q_out[2, k] + fwd * 0.0038 for k in range(3, cols_v - 3, 2)], 0.0044, copper_paint, n=6, rigid_joint="Head",
    )
    vocoder = rosette(
        f"{gid}_vocoder", Q_out[r_jaw, c_mid] + fwd * 0.0045, fwd, rgt, 0.019, copper_paint, n=8, thick=0.009, rigid_joint="Head",
    )
    return [plate, optic_l, optic_r, copper_brow, vocoder]


def _faraday_hood_shell(gid: str, hood_paint: Any, trim_paint: Any) -> List[Part]:
    """Spherical woven-copper Faraday cowl / rain-hood clearing skull (`ease=0.019`) with brow copper busbar."""
    bowl = pf.forged_skull_bowl(f"{gid}_cowl", hood_paint, f_brow=0.63, f_low=-0.09, ease=0.0190, medial_comb=0.0022)
    bowl.paint = hood_paint
    rim = crown_band(f"{gid}_rim", trim_paint, 0.62, 0.70, ease=0.022, flare=0.005, rows=5, n=42)
    return [bowl, rim]


def _prosthetic_gauntlets(
    gid: str,
    cuff_paint: Any,
    hand_paint: Any,
    splint_paint: Any,
    glow_paint: Any = None,
    glow_hex: Optional[str] = None,
    armored_vambrace: bool = False,
) -> List[Part]:
    """Cyber-surgical prosthetic gauntlets/bracers with articulated finger splints & forearm telemetry terminal!"""
    raw = list(full_gloves(gid, cuff_paint, hand_paint, finger_paint=splint_paint, f0=0.45, ease=0.0155, knuckle_paint=splint_paint))
    pts: List[Part] = []
    for pt in raw:
        nm = getattr(pt, "name", "")
        if "_cuff_" in nm:
            side = L if nm.endswith("_L") else R
            c28 = sleeve(nm, side, cuff_paint, f0=0.45, f1=1.00, ease=0.0155, flare=0.004, rows=9, n=28)
            c28.role = "cuff"
            c28.side = side[0]
            R_c = c28.P.shape[0]
            for r_i in range(R_c):
                ctr = c28.P[r_i].mean(axis=0)
                d = c28.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                if r_i == R_c - 1:
                    c28.P[r_i] = ctr + d * 0.58
                elif r_i == R_c - 2:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0038) / np.maximum(nrm, 1e-6))
                else:
                    c28.P[r_i] = ctr + d * ((nrm + (0.0080 if r_i == 0 else 0.0073)) / np.maximum(nrm, 1e-6))
            pts.append(c28)
            # Mount a compact wrist data-terminal / capacitor node directly onto dorsal forearm cuff (`<= 4mm` gap)
            if glow_paint is not None and glow_hex is not None and side == L:
                p_w = c28.P[R_c // 2, 0].copy()
                ctr_w = c28.P[R_c // 2].mean(axis=0)
                n_w = p_w - ctr_w
                n_w /= max(float(np.linalg.norm(n_w)), 1e-6)
                ax_w = J("LeftHand") - J("LeftForeArm")
                ax_w /= max(float(np.linalg.norm(ax_w)), 1e-6)
                term = _tag_pbr(
                    rosette(f"{gid}_term", p_w + n_w * 0.0035, n_w, ax_w, 0.014, glow_paint, n=8, thick=0.006, rigid_joint="LeftForeArm"),
                    emissive=glow_hex, emissive_energy=1.9,
                )
                pts.append(term)
        elif "_palm_" in nm:
            for r_i in (0, 1, 2):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + 0.0040) / np.maximum(nrm, 1e-6))
            pts.append(pt)
        else:
            pts.append(pt)
    if armored_vambrace:
        pts.extend(pf.forged_vambraces(f"{gid}_vb", splint_paint, cuff_paint, couter=True))
    return pts


def _tucked_trousers(gid: str, paint: Any, ease: float = 0.012, bag: float = 0.006) -> List[Part]:
    pts = list(trousers(gid, paint, ease=ease, ease_end=0.0076, cuff=core.ANKLE + 0.025, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _clean_boots(gid: str, sole_paint: Any, shaft_paint: Any, cuff_paint: Any = None, top: float = 0.36) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=0.0090, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], -0.0010)
    return bt


def _dorsal_pad(gid: str, pad_paint: Any, size: Tuple[float, float, float] = (0.19, 0.042, 0.23)) -> Tuple[List[Part], np.ndarray]:
    zc = core.CHEST - 0.012
    hw, hh = 0.5 * float(size[0]), 0.5 * float(size[2])
    sc_m = (
        (core.CO[:, 1] > 0.03)
        & (np.abs(core.CO[:, 0]) <= hw + 0.025)
        & (core.CO[:, 2] >= zc - hh - 0.045)
        & (core.CO[:, 2] <= zc + hh + 0.055)
    )
    y_bare_p95 = float(np.percentile(core.CO[sc_m, 1], 95)) if sc_m.any() else 0.115
    y_mount = y_bare_p95 + 0.055

    rows_p, n_half = 9, 8
    Q = np.zeros((rows_p, 2 * n_half, 3), dtype=np.float64)
    xs_f = np.linspace(-hw, hw, n_half)
    xs_b = xs_f[::-1]
    for r_i in range(rows_p):
        v = r_i / float(rows_p - 1)
        zz = (zc + hh) - 2.0 * hh * v
        taper = 0.90 + 0.10 * math.sin(math.pi * v)
        for j, x_raw in enumerate(xs_f):
            xx = x_raw * taper
            Q[r_i, j] = [xx, y_mount - 0.0020 * ((x_raw / max(hw, 1e-4)) ** 2), zz]
        for j, x_raw in enumerate(xs_b):
            xx = x_raw * taper * 0.92
            ro = np.array([xx, 0.36, zz], dtype=np.float64)
            hd = first_hit(ro, np.array([0.0, -1.0, 0.0]), maxd=0.34, bvh=core.BVH_T)
            y_skin = (0.36 - float(hd)) if hd is not None else (y_bare_p95 - 0.006)
            Q[r_i, n_half + j] = [xx, min(y_skin + 0.012, y_mount - 0.016), zz]

    pad = Part(f"{gid}_dorsal_pad", Q, True, ["body"] * rows_p, pad_paint, rigid_joint="Spine2", role="drape")
    pad.no_conform = True

    rows_m, cols_m = 5, 7
    Q_m = np.zeros((rows_m, cols_m, 3), dtype=np.float64)
    for rm in range(rows_m):
        uz = (rm / float(rows_m - 1) - 0.5) * 2.0
        for cm in range(cols_m):
            ux = (cm / float(cols_m - 1) - 0.5) * 2.0
            Q_m[rm, cm] = [ux * hw * 0.84, y_mount + 0.001 - 0.0022 * (ux * ux + uz * uz), zc - uz * hh * 0.84]
    lashmat = Part(f"{gid}_lashmat", Q_m, False, ["body"] * rows_m, pad_paint, rigid_joint="Spine2", role="drape")
    lashmat.no_conform = True
    return [pad, lashmat], np.array([0.0, y_mount, zc], dtype=np.float64)


def _dorsal_cylinder(name: str, p_mount: np.ndarray, dx: float, dz: float, radius: float, height: float, paint: Any, tilt_x: float = 0.0, emissive_hex: Optional[str] = None) -> Part:
    cy = float(p_mount[1]) + float(radius) - 0.0030
    c = np.array([float(p_mount[0]) + dx, cy, float(p_mount[2]) + dz], dtype=np.float64)
    p0 = c + np.array([math.sin(tilt_x) * 0.5 * height, 0.0, math.cos(tilt_x) * 0.5 * height])
    p1 = c - np.array([math.sin(tilt_x) * 0.5 * height, 0.0, math.cos(tilt_x) * 0.5 * height])
    pt = tube(name, [p0, 0.5 * (p0 + p1), p1], [radius, radius * 0.96, radius * 0.92], paint, n=16, rigid_joint="Spine2")
    pt.role = "drape"
    pt.no_conform = True
    if emissive_hex is not None:
        _tag_pbr(pt, emissive=emissive_hex, emissive_energy=2.1)
    return pt


def _dorsal_box(name: str, p_mount: np.ndarray, dx: float, dz: float, width: float, height: float, depth: float, paint: Any) -> Part:
    cy = float(p_mount[1]) + 0.5 * float(depth) - 0.0030
    c = np.array([float(p_mount[0]) + dx, cy, float(p_mount[2]) + dz], dtype=np.float64)
    ring = []
    for ang in np.linspace(0.0, 2.0 * math.pi, 16, endpoint=False):
        ca, sa = math.cos(ang), math.sin(ang)
        k = 0.82 * (1.0 / max(abs(ca), abs(sa))) + 0.18 * (1.0 / math.hypot(ca, sa))
        ring.append([-ca * k * width * 0.5, sa * k * depth * 0.5, 0.0])
    ring_arr = np.array(ring, dtype=np.float64)
    rows = [
        c + np.array([0.0, 0.0, z_off]) + ring_arr * sc
        for z_off, sc in (
            (height * 0.5, 0.04), (height * 0.5, 1.0), (height * 0.25, 1.0),
            (0.0, 1.0), (-height * 0.25, 1.0), (-height * 0.5, 1.0), (-height * 0.5, 0.04),
        )
    ]
    pt = Part(name, np.array(rows), True, ["body"] * len(rows), paint, rigid_joint="Spine2", role="drape")
    pt.no_conform = True
    return pt


def _monotonic_rain_cape(gid: str, paint: Any) -> Part:
    zt, zb = core.SHOULDER - 0.008, core.CROTCH - 0.06
    R_c, C_c = 15, 19
    Q = np.zeros((R_c, C_c, 3), dtype=np.float64)
    y_prev_mid = -999.0
    for ri in range(R_c):
        v = ri / float(R_c - 1)
        zz = zt * (1.0 - v) + zb * v
        hw = 0.145 + 0.105 * (v ** 0.90)
        xs = np.linspace(-hw, hw, C_c)
        ro_mid = np.array([0.0, 0.36, min(zz, core.TOP - 0.025)], dtype=np.float64)
        hd_mid = first_hit(ro_mid, np.array([0.0, -1.0, 0.0]), maxd=0.34, bvh=core.BVH_T)
        y_skin_m = (0.36 - float(hd_mid)) if hd_mid is not None else 0.105
        y_base = max(y_prev_mid + 0.0028, y_skin_m + 0.018 + 0.062 * (v ** 1.15))
        y_prev_mid = y_base
        for cj, xx in enumerate(xs):
            u_x = xx / max(hw, 1e-4)
            pleat = 0.0036 * math.cos(u_x * 4.0 * math.pi) * min(1.0, v * 2.0)
            wrap_y = -0.015 * (u_x * u_x) * (1.0 - 0.55 * v)
            Q[ri, cj] = [xx, y_base + wrap_y + pleat, zz]
    cp = Part(f"{gid}_cape", Q, False, ["body"] * R_c, paint, role="drape")
    cp.no_conform = True
    return cp


def _strip_nonhead_head_weights_glb(glb_path: Path, slot: str, z_max_torso: float = 999.0) -> None:
    """Guarantee `0` `Head`/`face_*`/`Jaw`/`Eye` skin weights on non-`head` slots and `Y <= z_max_torso` on `torso`."""
    if slot == "head":
        return
    j, b = glbio.read_glb(glb_path.read_bytes())
    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    changed = False
    bv_blobs: Dict[int, bytes] = {
        idx_bv: bytes(b[bv_meta.get("byteOffset", 0):bv_meta.get("byteOffset", 0) + bv_meta["byteLength"]])
        for idx_bv, bv_meta in enumerate(j["bufferViews"])
    }
    if slot == "torso" and "POSITION" in at:
        pos_acc = j["accessors"][at["POSITION"]]
        P_arr = glbio.accessor(j, b, at["POSITION"]).astype(np.float32).copy()
        if float(P_arr[:, 1].max()) > z_max_torso:
            P_arr[:, 1] = np.minimum(P_arr[:, 1], np.float32(z_max_torso))
            pos_acc["min"] = [float(x) for x in P_arr.min(axis=0)]
            pos_acc["max"] = [float(x) for x in P_arr.max(axis=0)]
            pos_bv = pos_acc["bufferView"]
            j["bufferViews"][pos_bv].pop("byteStride", None)
            bv_blobs[pos_bv] = np.ascontiguousarray(P_arr).tobytes()
            changed = True
    if j.get("skins") and "JOINTS_0" in at and "WEIGHTS_0" in at:
        sk_joints = j["skins"][0]["joints"]
        j_names = [str(j["nodes"][ni].get("name", "")).split(":")[-1] for ni in sk_joints]
        head_set = {
            idx for idx, nm in enumerate(j_names)
            if nm == "Head" or nm.startswith("Head") or nm.startswith("face_") or "Jaw" in nm or "Eye" in nm
        }
        if head_set:
            fallback_idx = next((idx for idx, nm in enumerate(j_names) if nm == "Spine2"), 0)
            j_acc = j["accessors"][at["JOINTS_0"]]
            w_acc = j["accessors"][at["WEIGHTS_0"]]
            j_dt = glbio.CT[j_acc["componentType"]]
            J0 = glbio.accessor(j, b, at["JOINTS_0"]).astype(np.int32).copy()
            is_u8 = (w_acc["componentType"] == 5121)
            W_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).astype(np.float32).copy()
            W_f = (W_raw / 255.0) if is_u8 else W_raw
            bad_mask = np.isin(J0, list(head_set)) & (W_f > 0.0)
            if bad_mask.any():
                for vr in np.nonzero(bad_mask.any(axis=1))[0]:
                    acc_fb, fb_slot = 0.0, -1
                    for k in range(4):
                        if int(J0[vr, k]) in head_set:
                            acc_fb += float(W_f[vr, k])
                            J0[vr, k] = fallback_idx
                            W_f[vr, k] = 0.0
                        elif int(J0[vr, k]) == fallback_idx and fb_slot < 0:
                            fb_slot = k
                    if acc_fb > 0.0:
                        if fb_slot >= 0:
                            W_f[vr, fb_slot] += acc_fb
                        else:
                            zero_k = int(np.argmin(W_f[vr]))
                            J0[vr, zero_k] = fallback_idx
                            W_f[vr, zero_k] += acc_fb
                j_bv, w_bv = j_acc["bufferView"], w_acc["bufferView"]
                j["bufferViews"][j_bv].pop("byteStride", None)
                j["bufferViews"][w_bv].pop("byteStride", None)
                bv_blobs[j_bv] = np.ascontiguousarray(J0.astype(j_dt)).tobytes()
                W_n = np.clip(W_f / np.maximum(W_f.sum(axis=1, keepdims=True), 1e-6), 0.0, 1.0)
                if is_u8:
                    W_i = np.clip(np.rint(W_n * 255.0), 0, 255).astype(np.int32)
                    diff_w = 255 - W_i.sum(axis=1)
                    max_c = np.argmax(W_i, axis=1)
                    W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
                    bv_blobs[w_bv] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
                else:
                    bv_blobs[w_bv] = np.ascontiguousarray(W_n.astype(np.float32)).tobytes()
                changed = True
    if not changed:
        return
    buf_parts: List[bytes] = []
    off = 0
    for kbv, bv_meta in enumerate(j["bufferViews"]):
        data = bv_blobs[kbv]
        pad = (-off) % 4
        buf_parts.append(b"\0" * pad)
        off += pad
        bv_meta["byteOffset"] = off
        bv_meta["byteLength"] = len(data)
        buf_parts.append(data)
        off += len(data)
    binb = b"".join(buf_parts) + b"\0" * ((-off) % 4)
    j["buffers"] = [{"byteLength": len(binb)}]
    js = json.dumps(j, separators=(",", ":")).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    glb_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )


def _ysr_compile(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
) -> Dict[str, Any]:
    flat_pts = _flat(parts)
    for pt in flat_pts:
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d["disable_auto_band_metal"] = True
        pt.pbr = pbr_d
        if slot == "torso" and getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.minimum(pt.P[..., 2], core.TOP - 0.010)
        elif slot == "back" and getattr(pt, "rigid_joint", None) is None and getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.minimum(pt.P[..., 2], core.SHOULDER - 0.006)
    rec = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture=CULTURE_ID,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
    )
    _strip_nonhead_head_weights_glb(GODOT_CHAR_DIR / rec["glb"], slot, z_max_torso=float(core.TOP) - 0.008)
    return rec


def _rainslick_jacket(
    gid: str,
    trunk_paint: Any,
    collar_paint: Any,
    sleeve_paint: Any,
    belt_paint: Any,
    shawl_paint: Any = None,
    bib_paint: Any = None,
    sash_paint: Any = None,
    glow_paint: Any = None,
    glow_hex: Optional[str] = None,
    long_coat: bool = False,
) -> List[Part]:
    if long_coat:
        trunk = torso_tube(
            f"{gid}_coat", core.TOP - 0.012, core.KNEE - 0.035,
            0.023, trunk_paint, n=50, rows=22, hang_from=core.WAIST - 0.02, flare=0.072,
        )
    else:
        trunk = torso_tube(f"{gid}_jkt", core.TOP - 0.012, core.WAIST - 0.052, 0.022, trunk_paint, n=50, rows=18)
    slvs = _tapered_sleeves(gid, sleeve_paint)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    hosts: List[Part] = [trunk]
    extras: List[Part] = [_safe_neck_ring(f"{gid}_neck", collar_paint, hosts)]
    if shawl_paint is not None:
        sh = _proud_faraday_shawl(f"{gid}_faraday_shawl", 0.118, shawl_paint, hosts, drop=0.088)
        extras.append(sh)
        hosts.append(sh)
    if bib_paint is not None:
        bb = _proud_stencil_bib(f"{gid}_bib", core.WAIST + 0.032, core.TOP - 0.070, 0.185, bib_paint, hosts)
        extras.append(bb)
        hosts.append(bb)
    if sash_paint is not None:
        cs = _proud_crossed_sash(f"{gid}_bandolier", sash_paint, hosts)
        extras.append(cs)
        hosts.append(cs)
    belt = _proud_belt(f"{gid}_belt", core.WAIST - 0.042, core.WAIST + 0.025, belt_paint, hosts)
    extras.append(belt)
    if glow_paint is not None and glow_hex is not None:
        z_node = 0.56 * core.TOP + 0.44 * core.WAIST
        extras.extend(_chest_hv_capacitor_node(f"{gid}_hvnode", z_node, collar_paint, glow_paint, glow_hex, hosts))
    return [trunk, *slvs, *extras]


# ===========================================================================================================
# 3. ALL 15 LIVING YUSAR TIERS (`90M + 90F = 180` 1K PBR + `UV2` BEVELED GARMENTS)
# ===========================================================================================================
def _yusar_materials() -> Dict[str, Any]:
    return {
        "vulcan_isneslay": P(
            "ysr_vulcan_black", 0.04, fabric="cloth.oilskin.tarred_seams",
            bands=[
                B("top", 0.00, 0.048, "ysr_faraday_weave", "ysr_faraday_copper", "ysr_vulcan_black"),
                B("bottom", 0.00, 0.095, "ysr_latin_stencil:isneslay", "ysr_stencil_cream", "ysr_vulcan_black"),
            ],
            panels=[PN(0.00, 1.00, "ysr_rainslick_conduit", "ysr_hv_amber", "ysr_vulcan_black", 0.22)],
        ),
        "slate_hvbus": P(
            "ysr_shibuya_slate", 0.04, fabric="cloth.oilskin.tarred_seams",
            bands=[
                B("top", 0.00, 0.045, "ysr_faraday_weave", "ysr_faraday_copper", "ysr_shibuya_slate"),
                B("bottom", 0.00, 0.095, "ysr_latin_stencil:hvbus", "ysr_stencil_cream", "ysr_vulcan_black"),
            ],
            panels=[PN(0.00, 1.00, "ysr_rainslick_conduit", "ysr_hv_teal", "ysr_shibuya_slate", 0.22)],
        ),
        "petrol_carcosa": P(
            "ysr_petrol_slate", 0.05, fabric="cloth.canvas.oiled",
            bands=[
                B("top", 0.00, 0.042, "solid", "ysr_faraday_copper"),
                B("bottom", 0.00, 0.090, "ysr_latin_stencil:carcosa", "ysr_stencil_cream", "ysr_vulcan_black"),
            ],
            panels=[PN(0.00, 1.00, "pat_shibuya_conduit", "ysr_hv_teal", "ysr_petrol_slate", 0.25)],
        ),
        "spek_vestment": P(
            "ysr_vulcan_black", 0.04, fabric="cloth.oilskin.tarred_seams",
            bands=[B("bottom", 0.00, 0.095, "ysr_latin_stencil:spek", "ysr_stencil_cream", "ysr_vulcan_black")],
            panels=[PN(0.00, 1.00, "ysr_spek_waveform", "ysr_hv_amber", "ysr_vulcan_black", 0.24)],
        ),
        "faraday_copper": P(
            "ysr_faraday_copper", 0.04, fabric="metal.brass.braid",
            bands=[B("bottom", 0.00, 0.05, "solid", "ysr_vulcan_black")],
            panels=[PN(0.00, 1.00, "ysr_faraday_weave", "ysr_faraday_copper", "ysr_vulcan_black", 0.25)],
        ),
        "stencil_bib_isneslay": P(
            "ysr_vulcan_black", 0.03, fabric="rubber.tyre",
            bands=[B("top", 0.00, 0.06, "solid", "ysr_faraday_copper"), B("bottom", 0.00, 0.06, "solid", "ysr_faraday_copper")],
            panels=[PN(0.08, 0.92, "ysr_latin_stencil:isneslay", "ysr_stencil_cream", "ysr_vulcan_black")],
        ),
        "stencil_bib_hvbus": P(
            "ysr_shibuya_slate", 0.03, fabric="rubber.tyre",
            bands=[B("top", 0.00, 0.06, "solid", "ysr_caution_ochre"), B("bottom", 0.00, 0.06, "solid", "ysr_caution_ochre")],
            panels=[PN(0.08, 0.92, "ysr_latin_stencil:hvbus", "ysr_stencil_cream", "ysr_vulcan_black")],
        ),
        "steatite_kiln": P(
            "ysr_steatite_grey", 0.05, fabric="leather.foundry.pigskin",
            bands=[B("bottom", 0.00, 0.08, "ysr_latin_stencil:henge", "ysr_stencil_cream", "ysr_vulcan_black")],
            panels=[PN(0.00, 1.00, "ysr_steatite_rib", "ysr_faraday_copper", "ysr_steatite_grey", 0.22)],
        ),
        "chirurgeon_slate": P(
            "ysr_asphalt_grey", 0.03, fabric="cloth.cryo.elastomer",
            bands=[
                B("top", 0.00, 0.045, "solid", "ysr_biogel_mint"),
                B("bottom", 0.00, 0.085, "ysr_latin_stencil:isneslay", "ysr_stencil_cream", "ysr_vulcan_black"),
            ],
            panels=[PN(0.00, 1.00, "pat_shibuya_conduit", "ysr_biogel_mint", "ysr_asphalt_grey", 0.22)],
        ),
        "rubber_black": P("ysr_vulcan_black", 0.05, fabric="rubber.tyre"),
        "copper_solid": P("ysr_faraday_copper", 0.03, fabric="metal.bronze"),
        "brass_solid":  P("ysr_bus_brass", 0.03, fabric="metal.brass"),
        "titanium":     P("ysr_dark_titanium", 0.03, fabric="metal.steel.brushed"),
        "surg_steel":   P("ysr_surgical_steel", 0.02, fabric="metal.paktong.brushed"),
        "amber_glass":  P("ysr_hv_amber", 0.01, fabric="beads.glass"),
        "teal_glass":   P("ysr_hv_teal", 0.01, fabric="beads.glass"),
        "biogel_glass": P("ysr_biogel_mint", 0.01, fabric="armor.biogel.vat"),
        "kiln_hide":    P("ysr_kiln_tan", 0.06, fabric="leather.foundry.pigskin"),
    }


def build_yusar_shard_a(s: str) -> List[Dict[str, Any]]:
    """Tiers 1–8 (`48` garments per sex)."""
    items: List[Dict[str, Any]] = []
    M = _yusar_materials()
    a_h, b_h, up_h, bk_h, lf_h, _, _, _, _, _ = head_landmarks_exact()
    a_sym = np.array([0.0, float(a_h[1]), float(a_h[2])], dtype=np.float64)
    b_sym = np.array([0.0, float(b_h[1]), float(b_h[2])], dtype=np.float64)
    fwd_h, rgt_h = -bk_h, -lf_h

    # 1. `carcosa_scavenger`
    cowl1 = _faraday_hood_shell(f"ysr_{s}_scav", M["slate_hvbus"], M["faraday_copper"])
    p_f1 = _nearest_pt(cowl1[0].P.reshape(-1, 3), a_sym + (b_sym - a_sym) * 0.74 + fwd_h * 0.12)
    lamp1 = _tag_pbr(rosette(f"ysr_{s}_scav_lamp", p_f1 + fwd_h * 0.005, fwd_h, rgt_h, 0.022, M["amber_glass"], n=12, thick=0.013, rigid_joint="Head"), emissive="#f59e24", emissive_energy=2.0)
    items.append(_ysr_compile(f"ysr_{s}_scav_cap", "Carcosa Faraday-Rimmed Salvager Headlamp Hood", "head", [*cowl1, lamp1], covers_hair=True))
    items.append(_ysr_compile(
        f"ysr_{s}_scav_jacket", "Carcosa Vulcanized Rain-Slick & ISNESLAY Stencil Salvager Jacket", "torso",
        _rainslick_jacket(f"ysr_{s}_scav_jacket", M["vulcan_isneslay"], M["faraday_copper"], M["slate_hvbus"], M["rubber_black"], sash_paint=M["faraday_copper"], glow_paint=M["amber_glass"], glow_hex="#f59e24"),
    ))
    items.append(_ysr_compile(f"ysr_{s}_terminal_bracers", "Yusar Cyber-Prosthetic Wrist-Terminal Bracers", "gloves", _prosthetic_gauntlets(f"ysr_{s}_t1_gl", M["rubber_black"], M["slate_hvbus"], M["titanium"], M["teal_glass"], "#1ad4c6")))
    items.append(_ysr_compile(f"ysr_{s}_conduit_trousers", "Carcosa Vulcanized Conduit-Weave Rain Trousers", "legs", _tucked_trousers(f"ysr_{s}_conduit_trousers", M["vulcan_isneslay"]), legged=True))
    items.append(_ysr_compile(f"ysr_{s}_insulator_boots", "Yusar Dielectric Vulcanized-Rubber Arcology Boots", "feet", _clean_boots(f"ysr_{s}_insulator_boots", M["rubber_black"], M["slate_hvbus"], cuff_paint=M["faraday_copper"], top=0.38)))
    pad1, pm1 = _dorsal_pad(f"ysr_{s}_scav_pack", M["rubber_black"])
    sp1_l = _dorsal_cylinder(f"ysr_{s}_scav_spL", pm1, -0.056, 0.0, 0.036, 0.21, M["copper_solid"])
    sp1_r = _dorsal_cylinder(f"ysr_{s}_scav_spR", pm1, 0.056, 0.0, 0.034, 0.21, M["amber_glass"], emissive_hex="#f59e24")
    items.append(_ysr_compile(f"ysr_{s}_scav_pack", "Carcosa Copper-Spool & Amber HV Capacitor Pack", "back", [pad1, sp1_l, sp1_r]))

    # 2. `henge_kiln_worker`
    cowl2 = _faraday_hood_shell(f"ysr_{s}_kiln", M["steatite_kiln"], M["copper_solid"])
    p_l2 = _nearest_pt(cowl2[1].P.reshape(-1, 3), a_sym + (b_sym - a_sym) * 0.66 + lf_h * 0.065 + fwd_h * 0.08)
    p_m2 = _nearest_pt(cowl2[1].P.reshape(-1, 3), a_sym + (b_sym - a_sym) * 0.67 + fwd_h * 0.12)
    p_r2 = _nearest_pt(cowl2[1].P.reshape(-1, 3), a_sym + (b_sym - a_sym) * 0.66 - lf_h * 0.065 + fwd_h * 0.08)
    glare2 = _tag_pbr(tube(f"ysr_{s}_kiln_glare", [p_l2 + fwd_h * 0.004, p_m2 + fwd_h * 0.008, p_r2 + fwd_h * 0.004], 0.010, M["amber_glass"], n=8, rigid_joint="Head"), emissive="#f59e24", emissive_energy=1.8)
    items.append(_ysr_compile(f"ysr_{s}_kiln_visor", "Henge Amber Glare-Bar & Steatite Kiln Hood", "head", [*cowl2, glare2], covers_hair=True))
    items.append(_ysr_compile(
        f"ysr_{s}_kiln_apron", "Henge HV-BUS Stenciled Vulcanized & Steatite Kiln Jerkin", "torso",
        _rainslick_jacket(f"ysr_{s}_kiln_apron", M["steatite_kiln"], M["copper_solid"], M["kiln_hide"], M["copper_solid"], bib_paint=M["stencil_bib_hvbus"]),
    ))
    items.append(_ysr_compile(f"ysr_{s}_insulator_gauntlets", "Henge Steatite-Cuff & Copper-Splint Kiln Gauntlets", "gloves", _prosthetic_gauntlets(f"ysr_{s}_t2_gl", M["steatite_kiln"], M["rubber_black"], M["copper_solid"])))
    items.append(_ysr_compile(f"ysr_{s}_kiln_breeches", "Henge Foundry-Pigskin & Copper-Bus Breeches", "legs", _tucked_trousers(f"ysr_{s}_kiln_breeches", M["steatite_kiln"]), legged=True))
    items.append(_ysr_compile(f"ysr_{s}_kiln_boots", "Henge Thick-Sole Dielectric Kiln Boots", "feet", _clean_boots(f"ysr_{s}_kiln_boots", M["rubber_black"], M["kiln_hide"], cuff_paint=M["copper_solid"], top=0.37)))
    pad2, pm2 = _dorsal_pad(f"ysr_{s}_kiln_rack", M["kiln_hide"])
    ins2 = _dorsal_cylinder(f"ysr_{s}_kiln_col", pm2, 0.0, 0.0, 0.048, 0.24, M["steatite_kiln"])
    cap2 = _dorsal_cylinder(f"ysr_{s}_kiln_cap", pm2, 0.0, 0.12, 0.052, 0.032, M["copper_solid"])
    items.append(_ysr_compile(f"ysr_{s}_kiln_rack", "Henge Ribbed Steatite HV Insulator & Copper-Bus Rack", "back", [pad2, ins2, cap2]))

    # 3. `carcosa_citizen`
    ber3 = tower_hat(f"ysr_{s}_cit_ber", 0.115, lambda u: 1.0 + 0.20 * math.sin(u * math.pi) - 0.34 * (u ** 2), M["petrol_carcosa"], f=0.63, ease=0.018, rows=9, n=38)
    bd3 = crown_band(f"ysr_{s}_cit_bd", M["faraday_copper"], 0.62, 0.68, ease=0.020, flare=0.003, rows=4, n=38)
    items.append(_ysr_compile(f"ysr_{s}_cit_beret", "Carcosa Copper-Faraday Jacquard Coder Beret", "head", [ber3, bd3], covers_hair=True))
    items.append(_ysr_compile(
        f"ysr_{s}_cit_coat", "Carcosa Stack-Terrace Rain-Slick Trenchcoat", "torso",
        _rainslick_jacket(f"ysr_{s}_cit_coat", M["petrol_carcosa"], M["faraday_copper"], M["slate_hvbus"], M["faraday_copper"], shawl_paint=M["vulcan_isneslay"], long_coat=True),
    ))
    items.append(_ysr_compile(f"ysr_{s}_cit_cuffs", "Carcosa Loom-Coder Copper-Splint Terminal Gloves", "gloves", _prosthetic_gauntlets(f"ysr_{s}_t3_gl", M["petrol_carcosa"], M["rubber_black"], M["copper_solid"], M["amber_glass"], "#f59e24")))
    items.append(_ysr_compile(f"ysr_{s}_arcology_slacks", "Carcosa Stack-Terrace Oilskin Slacks", "legs", _tucked_trousers(f"ysr_{s}_arcology_slacks", M["petrol_carcosa"]), legged=True))
    items.append(_ysr_compile(f"ysr_{s}_terrace_boots", "Carcosa Copper-Buckled Rain-Terrace Boots", "feet", _clean_boots(f"ysr_{s}_terrace_boots", M["rubber_black"], M["petrol_carcosa"], cuff_paint=M["brass_solid"], top=0.36)))
    pad3, pm3 = _dorsal_pad(f"ysr_{s}_cit_satchel", M["rubber_black"], size=(0.18, 0.040, 0.20))
    deck3 = _dorsal_box(f"ysr_{s}_cit_deck", pm3, 0.0, 0.0, 0.17, 0.21, 0.052, M["faraday_copper"])
    items.append(_ysr_compile(f"ysr_{s}_cit_satchel", "Carcosa Faraday-Shielded Loom-Card Deck Case", "back", [pad3, deck3]))

    # 4. `cyber_surgeon` (R: `msh_yusar_surgical_bone_saw_whip`)
    hb4 = head_rings(f"ysr_{s}_surg_hb", 0.64, 0.72, 0.0045, M["titanium"], n=40, rows=5)
    hb4.rigid_joint = "Head"
    p_l4 = _nearest_pt(hb4.P.reshape(-1, 3), a_sym + (b_sym - a_sym) * 0.67 + rgt_h * 0.036 + fwd_h * 0.12)
    lp4_b = rosette(f"ysr_{s}_surg_lpb", p_l4 + fwd_h * 0.004, fwd_h, rgt_h, 0.020, M["surg_steel"], n=12, thick=0.012, rigid_joint="Head")
    lp4_g = _tag_pbr(rosette(f"ysr_{s}_surg_lpg", p_l4 + fwd_h * 0.010, fwd_h, rgt_h, 0.012, M["biogel_glass"], n=10, thick=0.007, rigid_joint="Head"), emissive="#25cc96", emissive_energy=2.2)
    items.append(_ysr_compile(f"ysr_{s}_surg_loupe", "Yusar Splice-Chirurgeon Glowing Biogel Loupe Headband", "head", [hb4, lp4_b, lp4_g], covers_hair=False))
    items.append(_ysr_compile(
        f"ysr_{s}_surg_smock", "Yusar Chirurgeon Vulcanized & Biogel-Trace Splice Smock", "torso",
        _rainslick_jacket(f"ysr_{s}_surg_smock", M["chirurgeon_slate"], M["surg_steel"], M["vulcan_isneslay"], M["surg_steel"], bib_paint=M["stencil_bib_isneslay"], glow_paint=M["biogel_glass"], glow_hex="#25cc96", long_coat=True),
    ))
    items.append(_ysr_compile(f"ysr_{s}_splice_gloves", "Yusar Cyber-Surgical Prosthetic Micro-Splint Gauntlets", "gloves", _prosthetic_gauntlets(f"ysr_{s}_t4_gl", M["surg_steel"], M["chirurgeon_slate"], M["surg_steel"], M["biogel_glass"], "#25cc96", armored_vambrace=True)))
    items.append(_ysr_compile(f"ysr_{s}_surg_trousers", "Yusar Oilskin Chirurgeon Theatre Slacks", "legs", _tucked_trousers(f"ysr_{s}_surg_trousers", M["chirurgeon_slate"]), legged=True))
    items.append(_ysr_compile(f"ysr_{s}_surg_boots", "Yusar Sterile Steel-Toe Chirurgeon Boots", "feet", _clean_boots(f"ysr_{s}_surg_boots", M["surg_steel"], M["rubber_black"], cuff_paint=M["surg_steel"], top=0.36)))
    pad4, pm4 = _dorsal_pad(f"ysr_{s}_surg_rig", M["titanium"])
    vl4_l = _dorsal_cylinder(f"ysr_{s}_surg_vL", pm4, -0.052, 0.0, 0.030, 0.20, M["biogel_glass"], emissive_hex="#25cc96")
    vl4_r = _dorsal_cylinder(f"ysr_{s}_surg_vR", pm4, 0.052, 0.0, 0.030, 0.20, M["amber_glass"], emissive_hex="#f59e24")
    items.append(_ysr_compile(f"ysr_{s}_surg_rig", "Yusar Twin Glowing Biogel & Amber Capacitor Perfusion Rig", "back", [pad4, vl4_l, vl4_r]))

    # 5. `spek_stak_caller`
    hb5 = head_rings(f"ysr_{s}_call_hb", 0.63, 0.71, 0.0045, M["faraday_copper"], n=40, rows=5)
    hb5.rigid_joint = "Head"
    cups5: List[Part] = [hb5]
    for sgn, tg in ((1.0, "L"), (-1.0, "R")):
        pe5 = _nearest_pt(hb5.P.reshape(-1, 3), a_sym + (b_sym - a_sym) * 0.63 + lf_h * (sgn * 0.095))
        cups5.append(rosette(f"ysr_{s}_call_cp{tg}", pe5 + lf_h * (sgn * 0.004), lf_h * sgn, fwd_h, 0.023, M["copper_solid"], n=12, thick=0.013, rigid_joint="Head"))
    items.append(_ysr_compile(f"ysr_{s}_caller_headset", "Spek-Stak Copper Acoustic Transceiver Headset", "head", cups5, covers_hair=False))
    items.append(_ysr_compile(
        f"ysr_{s}_caller_vestment", "Spek-Stak Waveform & Copper-Faraday Shawl Rain-Tunic", "torso",
        _rainslick_jacket(f"ysr_{s}_caller_vestment", M["spek_vestment"], M["copper_solid"], M["vulcan_isneslay"], M["copper_solid"], shawl_paint=M["faraday_copper"], glow_paint=M["amber_glass"], glow_hex="#f59e24"),
    ))
    items.append(_ysr_compile(f"ysr_{s}_caller_bracers", "Spek-Stak Copper Tuning-Key Prosthetic Bracers", "gloves", _prosthetic_gauntlets(f"ysr_{s}_t5_gl", M["faraday_copper"], M["rubber_black"], M["copper_solid"], M["amber_glass"], "#f59e24")))
    items.append(_ysr_compile(f"ysr_{s}_caller_trousers", "Spek-Stak Acoustic-Weave Slate Trousers", "legs", _tucked_trousers(f"ysr_{s}_caller_trousers", M["slate_hvbus"]), legged=True))
    items.append(_ysr_compile(f"ysr_{s}_caller_boots", "Spek-Stak Copper-Rimmed Crier Boots", "feet", _clean_boots(f"ysr_{s}_caller_boots", M["rubber_black"], M["vulcan_isneslay"], cuff_paint=M["copper_solid"], top=0.36)))
    pad5, pm5 = _dorsal_pad(f"ysr_{s}_caller_hornpack", M["rubber_black"])
    amp5 = _dorsal_box(f"ysr_{s}_call_amp", pm5, 0.0, -0.02, 0.17, 0.19, 0.056, M["titanium"])
    hn5_l = _dorsal_cylinder(f"ysr_{s}_call_hL", pm5, -0.062, 0.09, 0.026, 0.16, M["copper_solid"], tilt_x=-0.22)
    hn5_r = _dorsal_cylinder(f"ysr_{s}_call_hR", pm5, 0.062, 0.09, 0.026, 0.16, M["copper_solid"], tilt_x=0.22)
    items.append(_ysr_compile(f"ysr_{s}_caller_hornpack", "Spek-Stak Twin Copper Acoustic Relay Horns & Tube-Amp", "back", [pad5, amp5, hn5_l, hn5_r]))

    # 6. `relay_linesman`
    bw6 = pf.forged_skull_bowl(f"ysr_{s}_line_bw", M["brass_solid"], f_brow=0.63, f_low=-0.09, ease=0.0185, medial_comb=0.0028)
    br6 = brim(f"ysr_{s}_line_br", 0.63, 0.038, M["copper_solid"], ease=0.018, rows=4, n=42, droop=0.010)
    items.append(_ysr_compile(f"ysr_{s}_line_helm", "Henge High-Tension Dielectric Brass & Copper Casque", "head", [bw6, br6], covers_hair=True))
    items.append(_ysr_compile(
        f"ysr_{s}_line_harness", "Henge HV-BUS Vulcanized Pylon-Climber Jerkin & Faraday Sash", "torso",
        _rainslick_jacket(f"ysr_{s}_line_harness", M["slate_hvbus"], M["brass_solid"], M["vulcan_isneslay"], M["brass_solid"], sash_paint=M["stencil_bib_hvbus"], glow_paint=M["teal_glass"], glow_hex="#1ad4c6"),
    ))
    items.append(_ysr_compile(f"ysr_{s}_line_gauntlets", "Henge High-Voltage Rubber & Copper-Clamp Gauntlets", "gloves", _prosthetic_gauntlets(f"ysr_{s}_t6_gl", M["rubber_black"], M["kiln_hide"], M["brass_solid"], armored_vambrace=True)))
    items.append(_ysr_compile(f"ysr_{s}_line_breeches", "Henge Insulated Oilskin Pylon Breeches", "legs", _tucked_trousers(f"ysr_{s}_line_breeches", M["slate_hvbus"]), legged=True))
    items.append(_ysr_compile(f"ysr_{s}_line_boots", "Henge Copper-Spiked Pylon Climber Greave-Boots", "feet", pf.forged_greaves_and_sabatons(f"ysr_{s}_line_boots", M["titanium"], trim_paint=M["copper_solid"], boot_leather_paint=M["rubber_black"], poleyn=True, sabatons=False)))
    pad6, pm6 = _dorsal_pad(f"ysr_{s}_line_coilpack", M["rubber_black"])
    coil6 = rosette(f"ysr_{s}_line_coil", pm6 + np.array([0.0, 0.048, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.088, M["copper_solid"], n=18, thick=0.026, rigid_joint="Spine2")
    coil6.role = "drape"
    coil6.no_conform = True
    cap6 = _dorsal_cylinder(f"ysr_{s}_line_hv", pm6, 0.0, 0.0, 0.028, 0.14, M["amber_glass"], emissive_hex="#f59e24")
    items.append(_ysr_compile(f"ysr_{s}_line_coilpack", "Henge Braided Copper Tether Coil & Glowing HV Core", "back", [pad6, coil6, cap6]))

    # 7. `lightkeeper`
    tb7 = turban(f"ysr_{s}_lk_tb", M["faraday_copper"], f0=0.60, f1=1.12, bulge=0.032, ease=0.017)
    vs7 = _outside_in_shibuya_optic_visor(f"ysr_{s}_lk", M["titanium"], M["copper_solid"], M["amber_glass"], "#f59e24")
    items.append(_ysr_compile(f"ysr_{s}_lightkeeper_turban", "Carcosa Woven-Copper Faraday Turban & Amber Cathode Visor", "head", [tb7, vs7], covers_hair=True, covers_face=True))
    items.append(_ysr_compile(
        f"ysr_{s}_lightkeeper_robe", "Carcosa Light-Keeper Vulcanized & Cathode-Grid Long Coat", "torso",
        _rainslick_jacket(f"ysr_{s}_lightkeeper_robe", M["vulcan_isneslay"], M["brass_solid"], M["faraday_copper"], M["brass_solid"], shawl_paint=M["faraday_copper"], glow_paint=M["amber_glass"], glow_hex="#f59e24", long_coat=True),
    ))
    items.append(_ysr_compile(f"ysr_{s}_lightkeeper_bracers", "Carcosa Brass-Filament & Prosthetic Cathode Gauntlets", "gloves", _prosthetic_gauntlets(f"ysr_{s}_t7_gl", M["faraday_copper"], M["rubber_black"], M["brass_solid"], M["amber_glass"], "#f59e24")))
    items.append(_ysr_compile(f"ysr_{s}_lightkeeper_trousers", "Carcosa Vulcanized Cathode-Keeper Trousers", "legs", _tucked_trousers(f"ysr_{s}_lightkeeper_trousers", M["vulcan_isneslay"]), legged=True))
    items.append(_ysr_compile(f"ysr_{s}_lightkeeper_boots", "Carcosa Brass-Cuffed Dielectric Keeper Boots", "feet", _clean_boots(f"ysr_{s}_lightkeeper_boots", M["rubber_black"], M["vulcan_isneslay"], cuff_paint=M["brass_solid"], top=0.37)))
    pad7, pm7 = _dorsal_pad(f"ysr_{s}_lightkeeper_pack", M["titanium"])
    tube7 = _dorsal_cylinder(f"ysr_{s}_lk_cath", pm7, 0.0, 0.01, 0.042, 0.24, M["amber_glass"], emissive_hex="#f59e24")
    cage7_t = _dorsal_cylinder(f"ysr_{s}_lk_top", pm7, 0.0, 0.13, 0.046, 0.028, M["brass_solid"])
    cage7_b = _dorsal_cylinder(f"ysr_{s}_lk_bot", pm7, 0.0, -0.11, 0.046, 0.028, M["brass_solid"])
    items.append(_ysr_compile(f"ysr_{s}_lightkeeper_pack", "Carcosa Glowing Amber Vacuum-Cathode Lantern Pack", "back", [pad7, tube7, cage7_t, cage7_b]))

    # 8. `dronemaster`
    cowl8 = _faraday_hood_shell(f"ysr_{s}_dm", M["titanium"], M["faraday_copper"])
    vs8 = _outside_in_shibuya_optic_visor(f"ysr_{s}_dm", M["titanium"], M["copper_solid"], M["teal_glass"], "#1ad4c6")
    ant8 = []
    for sgn, tg in ((-1.0, "R"), (1.0, "L")):
        pa8 = _nearest_pt(cowl8[0].P.reshape(-1, 3), a_sym + (b_sym - a_sym) * 0.80 + lf_h * (sgn * 0.10))
        ant8.append(tube(f"ysr_{s}_dm_ant{tg}", [pa8, pa8 + up_h * 0.095 + lf_h * (sgn * 0.018)], [0.007, 0.003], M["copper_solid"], n=8, rigid_joint="Head"))
    items.append(_ysr_compile(f"ysr_{s}_dronemaster_helm", "Henge Multi-Lens Telemetry Visor & Copper-Dipole Helm", "head", [*cowl8, vs8, ant8], covers_hair=True, covers_face=True))
    items.append(_ysr_compile(
        f"ysr_{s}_dronemaster_coat", "Henge Drone-Caller Vulcanized Rain-Slick Telemetry Trenchcoat", "torso",
        _rainslick_jacket(f"ysr_{s}_dronemaster_coat", M["slate_hvbus"], M["titanium"], M["vulcan_isneslay"], M["copper_solid"], shawl_paint=M["faraday_copper"], sash_paint=M["stencil_bib_isneslay"], glow_paint=M["teal_glass"], glow_hex="#1ad4c6", long_coat=True),
    ))
    items.append(_ysr_compile(f"ysr_{s}_node_gauntlets", "Yusar Neural-Bus Articulated Prosthetic Gauntlets", "gloves", _prosthetic_gauntlets(f"ysr_{s}_t8_gl", M["titanium"], M["rubber_black"], M["titanium"], M["teal_glass"], "#1ad4c6", armored_vambrace=True)))
    items.append(_ysr_compile(f"ysr_{s}_dronemaster_trousers", "Henge Telemetry-Conduit Oilskin Breeches", "legs", _tucked_trousers(f"ysr_{s}_dronemaster_trousers", M["slate_hvbus"]), legged=True))
    items.append(_ysr_compile(f"ysr_{s}_cyber_greaves", "Yusar Linked-Node Dark-Titanium & Rubber Shin-Greaves", "feet", pf.forged_greaves_and_sabatons(f"ysr_{s}_cyber_greaves", M["titanium"], trim_paint=M["copper_solid"], boot_leather_paint=M["rubber_black"], poleyn=True, sabatons=False)))
    pad8, pm8 = _dorsal_pad(f"ysr_{s}_dronemaster_rack", M["titanium"], size=(0.20, 0.044, 0.23))
    box8 = _dorsal_box(f"ysr_{s}_dm_dock", pm8, 0.0, -0.01, 0.19, 0.21, 0.056, M["vulcan_isneslay"])
    rt8_l = _tag_pbr(rosette(f"ysr_{s}_dm_rotL", pm8 + np.array([-0.068, 0.062, 0.05]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.048, M["teal_glass"], n=14, thick=0.014, rigid_joint="Spine2"), emissive="#1ad4c6", emissive_energy=1.9)
    rt8_r = _tag_pbr(rosette(f"ysr_{s}_dm_rotR", pm8 + np.array([0.068, 0.062, 0.05]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.048, M["amber_glass"], n=14, thick=0.014, rigid_joint="Spine2"), emissive="#f59e24", emissive_energy=1.9)
    rt8_l.role = rt8_r.role = "drape"
    rt8_l.no_conform = rt8_r.no_conform = True
    items.append(_ysr_compile(f"ysr_{s}_dronemaster_rack", "Henge Stowed Twin-Rotor Recon-Drone & Capacitor Cradle", "back", [pad8, box8, rt8_l, rt8_r]))

    return items


def build_yusar_shard_b(s: str) -> List[Dict[str, Any]]:
    """Tiers 9–15 (`42` garments per sex)."""
    items: List[Dict[str, Any]] = []
    M = _yusar_materials()
    a_h, b_h, up_h, bk_h, lf_h, _, _, _, _, _ = head_landmarks_exact()
    a_sym = np.array([0.0, float(a_h[1]), float(a_h[2])], dtype=np.float64)
    b_sym = np.array([0.0, float(b_h[1]), float(b_h[2])], dtype=np.float64)
    fwd_h, rgt_h = -bk_h, -lf_h

    p_hv_grid_amber = P(
        "ysr_vulcan_black", 0.03, fabric="cloth.oilskin.tarred_seams",
        bands=[
            B("top", 0.00, 0.05, "ysr_faraday_weave", "ysr_faraday_copper", "ysr_vulcan_black"),
            B("bottom", 0.00, 0.095, "ysr_latin_stencil:hvbus", "ysr_stencil_cream", "ysr_vulcan_black"),
        ],
        panels=[PN(0.00, 1.00, "ysr_hv_capacitor_grid", "ysr_hv_amber", "ysr_vulcan_black", 0.24)],
    )
    p_hv_grid_teal = P(
        "ysr_shibuya_slate", 0.03, fabric="cloth.oilskin.tarred_seams",
        bands=[
            B("top", 0.00, 0.05, "ysr_faraday_weave", "ysr_faraday_copper", "ysr_shibuya_slate"),
            B("bottom", 0.00, 0.095, "ysr_latin_stencil:isneslay", "ysr_stencil_cream", "ysr_vulcan_black"),
        ],
        panels=[PN(0.00, 1.00, "ysr_hv_capacitor_grid", "ysr_hv_teal", "ysr_shibuya_slate", 0.24)],
    )

    # 9. `electropriest` (R: `msh_yusar_voltaic_ley_rifle`)
    cowl9 = _faraday_hood_shell(f"ysr_{s}_ep", M["faraday_copper"], M["vulcan_isneslay"])
    vs9 = _outside_in_shibuya_optic_visor(f"ysr_{s}_ep", M["titanium"], M["copper_solid"], M["teal_glass"], "#1ad4c6")
    items.append(_ysr_compile(f"ysr_{s}_electropriest_hood", "Carcosa Woven-Copper Faraday Cowl & Voltaic Optic Grille", "head", [*cowl9, vs9], covers_hair=True, covers_face=True))
    items.append(_ysr_compile(
        f"ysr_{s}_electropriest_robe", "Carcosa Electro-Priest HV-BUS Cassock & Copper Induction Mantle", "torso",
        _rainslick_jacket(f"ysr_{s}_electropriest_robe", p_hv_grid_amber, M["copper_solid"], M["faraday_copper"], M["copper_solid"], shawl_paint=M["faraday_copper"], bib_paint=M["stencil_bib_hvbus"], glow_paint=M["teal_glass"], glow_hex="#1ad4c6", long_coat=True),
    ))
    items.append(_ysr_compile(f"ysr_{s}_electropriest_gauntlets", "Carcosa Induction-Coil Copper & Titanium Priest Gauntlets", "gloves", _prosthetic_gauntlets(f"ysr_{s}_t9_gl", M["faraday_copper"], M["rubber_black"], M["copper_solid"], M["teal_glass"], "#1ad4c6", armored_vambrace=True)))
    items.append(_ysr_compile(f"ysr_{s}_electropriest_trousers", "Carcosa Dielectric Oilskin Celebrant Trousers", "legs", _tucked_trousers(f"ysr_{s}_electropriest_trousers", M["vulcan_isneslay"]), legged=True))
    items.append(_ysr_compile(f"ysr_{s}_electropriest_boots", "Carcosa Copper-Grounded Dielectric Celebrant Boots", "feet", _clean_boots(f"ysr_{s}_electropriest_boots", M["copper_solid"], M["rubber_black"], cuff_paint=M["faraday_copper"], top=0.38)))
    pad9, pm9 = _dorsal_pad(f"ysr_{s}_electropriest_coils", M["titanium"])
    core9 = _dorsal_box(f"ysr_{s}_ep_xform", pm9, 0.0, -0.01, 0.17, 0.21, 0.058, M["copper_solid"])
    coils9 = [
        _dorsal_cylinder(f"ysr_{s}_ep_c{k}", pm9, xo, 0.09, 0.020, 0.16, M["teal_glass"] if k % 2 == 0 else M["amber_glass"], tilt_x=tx, emissive_hex="#1ad4c6" if k % 2 == 0 else "#f59e24")
        for k, (xo, tx) in enumerate(((-0.070, -0.30), (0.0, 0.0), (0.070, 0.30)))
    ]
    items.append(_ysr_compile(f"ysr_{s}_electropriest_coils", "Carcosa Tri-Prong Glowing HV Capacitor & Induction Transformer", "back", [pad9, core9, coils9]))

    # 10. `electromonk` (R: `msh_yusar_carcosa_halberd`)
    cowl10 = _faraday_hood_shell(f"ysr_{s}_em", M["vulcan_isneslay"], M["copper_solid"])
    vs10 = _outside_in_shibuya_optic_visor(f"ysr_{s}_em", M["titanium"], M["copper_solid"], M["amber_glass"], "#f59e24")
    p_top10 = _nearest_pt(cowl10[0].P.reshape(-1, 3), b_sym + up_h * 0.015)
    cath10 = _tag_pbr(rosette(f"ysr_{s}_em_cath", p_top10 + up_h * 0.010, up_h, rgt_h, 0.024, M["amber_glass"], n=12, thick=0.016, rigid_joint="Head"), emissive="#f59e24", emissive_energy=2.2)
    items.append(_ysr_compile(f"ysr_{s}_electromonk_mask", "Henge Electro-Monk Cathode-Crown & Dark-Titanium Visor", "head", [*cowl10, vs10, cath10], covers_hair=True, covers_face=True))
    items.append(_ysr_compile(
        f"ysr_{s}_electromonk_harness", "Henge Live-Conduit Vulcanized Chassis & Copper Busbar Harness", "torso",
        _rainslick_jacket(f"ysr_{s}_electromonk_harness", p_hv_grid_teal, M["copper_solid"], M["faraday_copper"], M["copper_solid"], sash_paint=M["faraday_copper"], glow_paint=M["amber_glass"], glow_hex="#f59e24"),
    ))
    items.append(_ysr_compile(f"ysr_{s}_electromonk_bracers", "Henge Live-Conduit Copper-Bus Prosthetic Vambraces", "gloves", _prosthetic_gauntlets(f"ysr_{s}_t10_gl", M["copper_solid"], M["rubber_black"], M["titanium"], M["amber_glass"], "#f59e24", armored_vambrace=True)))
    items.append(_ysr_compile(f"ysr_{s}_electromonk_trousers", "Henge Ascetic Rubberized Conduit Leggings", "legs", _tucked_trousers(f"ysr_{s}_electromonk_trousers", p_hv_grid_teal), legged=True))
    items.append(_ysr_compile(f"ysr_{s}_electromonk_greaves", "Henge Copper-Rimmed Dielectric Halberdier Greaves", "feet", pf.forged_greaves_and_sabatons(f"ysr_{s}_electromonk_greaves", M["titanium"], trim_paint=M["copper_solid"], boot_leather_paint=M["rubber_black"], poleyn=True, sabatons=True)))
    pad10, pm10 = _dorsal_pad(f"ysr_{s}_electromonk_pack", M["rubber_black"])
    box10 = _dorsal_box(f"ysr_{s}_em_box", pm10, 0.0, 0.0, 0.16, 0.20, 0.052, M["titanium"])
    tor10 = _tag_pbr(rosette(f"ysr_{s}_em_wheel", pm10 + np.array([0.0, 0.052, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.078, M["teal_glass"], n=16, thick=0.024, rigid_joint="Spine2"), emissive="#1ad4c6", emissive_energy=2.1)
    tor10.role = "drape"
    tor10.no_conform = True
    items.append(_ysr_compile(f"ysr_{s}_electromonk_pack", "Henge Glowing Teal Toroidal HV Capacitor Wheel", "back", [pad10, box10, tor10]))

    # 11. `corsair` (R: `msh_yusar_shumar_notched_blade`, L: `msh_yusar_pallid_aegis`)
    h11 = pf.forged_galea(f"ysr_{s}_corsair_helm", M["titanium"], M["copper_solid"], crest_paint=M["copper_solid"], transverse=False, cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    vs11 = _outside_in_shibuya_optic_visor(f"ysr_{s}_cor_vs", M["titanium"], M["copper_solid"], M["amber_glass"], "#f59e24")
    items.append(_ysr_compile(f"ysr_{s}_corsair_helm", "Carcosa Hive-Corsair Dark-Titanium & Amber-Optic Casque", "head", [h11, vs11], covers_hair=True, covers_face=True))

    t11 = _rainslick_jacket(f"ysr_{s}_corsair_coat", M["vulcan_isneslay"], M["titanium"], M["slate_hvbus"], M["copper_solid"], shawl_paint=M["faraday_copper"], sash_paint=M["stencil_bib_isneslay"], glow_paint=M["teal_glass"], glow_hex="#1ad4c6", long_coat=True)
    pld11 = pf.forged_pauldrons(f"ysr_{s}_cor_pld", M["titanium"], M["copper_solid"], lames=3, haute_piece=False)
    items.append(_ysr_compile(f"ysr_{s}_corsair_coat", "Carcosa Hive-Corsair Armored Rain-Slick & Faraday Trenchcoat", "torso", [*t11, pld11]))
    items.append(_ysr_compile(f"ysr_{s}_corsair_gauntlets", "Carcosa Hive-Corsair Titanium Plate & Prosthetic Gauntlets", "gloves", pf.forged_plate_gauntlets(f"ysr_{s}_corsair_gauntlets", M["titanium"], M["copper_solid"], finger_paint=M["rubber_black"], couter=True)))

    c_legs11 = _tucked_trousers(f"ysr_{s}_corsair_pants", M["vulcan_isneslay"], ease=0.012)
    for pt in c_legs11:
        if "_L" in pt.name:
            pt.paint = M["slate_hvbus"]
    tas11 = pf.forged_tassets(f"ysr_{s}_cor_tas", M["titanium"], trim_paint=M["copper_solid"], lames=3, ease=0.027)
    items.append(_ysr_compile(f"ysr_{s}_corsair_pants", "Carcosa Hive-Corsair Asymmetrical Oilskin & Titanium-Tasset Pants", "legs", c_legs11 + tas11, legged=True))
    items.append(_ysr_compile(f"ysr_{s}_corsair_greaves", "Carcosa Hive-Corsair Dark-Titanium & Copper Sabaton-Greaves", "feet", pf.forged_greaves_and_sabatons(f"ysr_{s}_corsair_greaves", M["titanium"], trim_paint=M["copper_solid"], boot_leather_paint=M["rubber_black"], poleyn=True, sabatons=True)))
    pad11, pm11 = _dorsal_pad(f"ysr_{s}_corsair_node", M["titanium"])
    nd11 = _dorsal_box(f"ysr_{s}_cor_nd", pm11, 0.0, 0.0, 0.17, 0.22, 0.058, M["vulcan_isneslay"])
    fn11_l = _dorsal_cylinder(f"ysr_{s}_cor_fL", pm11, -0.068, 0.08, 0.016, 0.18, M["amber_glass"], tilt_x=-0.24, emissive_hex="#f59e24")
    fn11_r = _dorsal_cylinder(f"ysr_{s}_cor_fR", pm11, 0.068, 0.08, 0.016, 0.18, M["teal_glass"], tilt_x=0.24, emissive_hex="#1ad4c6")
    items.append(_ysr_compile(f"ysr_{s}_corsair_node", "Carcosa Hive-Corsair Linked-Node Transceiver & HV Pack", "back", [pad11, nd11, fn11_l, fn11_r]))

    # 12. `hierophant`
    tw12 = tower_hat(f"ysr_{s}_hiero_tw", 0.24, lambda u: 1.0 - 0.16 * u, M["faraday_copper"], f=0.62, ease=0.016, rows=12, n=38)
    bd12 = crown_band(f"ysr_{s}_hiero_bd", M["brass_solid"], 0.61, 0.69, ease=0.020, flare=0.004, rows=4, n=38)
    items.append(_ysr_compile(f"ysr_{s}_hierophant_stack", "Carcosa Woven-Copper Faraday Memory-Tower Mitre", "head", [tw12, bd12], covers_hair=True))
    items.append(_ysr_compile(
        f"ysr_{s}_hierophant_robe", "Carcosa Stack-Hierophant ISNESLAY STILSTA & Copper-Bus Vestment", "torso",
        _rainslick_jacket(f"ysr_{s}_hierophant_robe", p_hv_grid_amber, M["brass_solid"], M["faraday_copper"], M["brass_solid"], shawl_paint=M["faraday_copper"], bib_paint=M["stencil_bib_isneslay"], glow_paint=M["amber_glass"], glow_hex="#f59e24", long_coat=True),
    ))
    items.append(_ysr_compile(f"ysr_{s}_hierophant_gauntlets", "Carcosa Stack-Hierophant Copper-Bus Prosthetic Gauntlets", "gloves", _prosthetic_gauntlets(f"ysr_{s}_t12_gl", M["faraday_copper"], M["vulcan_isneslay"], M["brass_solid"], M["amber_glass"], "#f59e24")))
    items.append(_ysr_compile(f"ysr_{s}_hierophant_trousers", "Carcosa Memory-Stack Oilskin Court Slacks", "legs", _tucked_trousers(f"ysr_{s}_hierophant_trousers", M["vulcan_isneslay"]), legged=True))
    items.append(_ysr_compile(f"ysr_{s}_hierophant_boots", "Carcosa Brass-Bus Stack-Hierophant Boots", "feet", _clean_boots(f"ysr_{s}_hierophant_boots", M["brass_solid"], M["vulcan_isneslay"], cuff_paint=M["faraday_copper"], top=0.37)))
    pad12, pm12 = _dorsal_pad(f"ysr_{s}_hierophant_bus", M["titanium"], size=(0.19, 0.044, 0.24))
    mono12 = _dorsal_box(f"ysr_{s}_hiero_rk", pm12, 0.0, 0.01, 0.17, 0.26, 0.064, p_hv_grid_amber)
    items.append(_ysr_compile(f"ysr_{s}_hierophant_bus", "Carcosa Dorsal Memory-Blade & HV Bus Monolith", "back", [pad12, mono12]))

    # 13. `crescent_vigilant` (`0.0`, `carcosa`, R: `msh_yusar_shumar_notched_blade`, L: `msh_yusar_pallid_aegis`)
    bw13 = pf.forged_skull_bowl(f"ysr_{s}_vig_bw", M["vulcan_isneslay"], f_brow=0.63, f_low=-0.08, ease=0.0180, medial_comb=0.0020)
    bw13.paint = M["vulcan_isneslay"]
    br13 = brim(f"ysr_{s}_vig_br", 0.635, 0.082, M["faraday_copper"], ease=0.020, rows=6, n=44, droop=0.018)
    vs13 = _outside_in_shibuya_optic_visor(f"ysr_{s}_vig", M["titanium"], M["surg_steel"], M["teal_glass"], "#1ad4c6")
    items.append(_ysr_compile(f"ysr_{s}_vigilant_hat", "Crescent Vigilant Copper-Brimmed Rain-Jingasa & Optic Visor", "head", [bw13, br13, vs13], covers_hair=True, covers_face=True))
    items.append(_ysr_compile(
        f"ysr_{s}_vigilant_coat", "Crescent Vigilant Vulcanized Astral Watch-Coat", "torso",
        _rainslick_jacket(f"ysr_{s}_vigilant_coat", M["vulcan_isneslay"], M["surg_steel"], M["slate_hvbus"], M["surg_steel"], shawl_paint=M["faraday_copper"], glow_paint=M["teal_glass"], glow_hex="#1ad4c6", long_coat=True),
    ))
    items.append(_ysr_compile(f"ysr_{s}_vigilant_gauntlets", "Crescent Vigilant Cyber-Prosthetic Pallid-Steel Gauntlets", "gloves", _prosthetic_gauntlets(f"ysr_{s}_t13_gl", M["surg_steel"], M["rubber_black"], M["surg_steel"], M["teal_glass"], "#1ad4c6", armored_vambrace=True)))
    items.append(_ysr_compile(f"ysr_{s}_vigilant_trousers", "Crescent Vigilant Pleated Rain-Slick Hakama-Breeches", "legs", _tucked_trousers(f"ysr_{s}_vigilant_trousers", M["slate_hvbus"], ease=0.016, bag=0.012), legged=True))
    items.append(_ysr_compile(f"ysr_{s}_vigilant_boots", "Crescent Vigilant Silent Vulcanized Night-Stalker Boots", "feet", _clean_boots(f"ysr_{s}_vigilant_boots", M["rubber_black"], M["vulcan_isneslay"], cuff_paint=M["surg_steel"], top=0.38)))
    items.append(_ysr_compile(f"ysr_{s}_vigilant_cloak", "Crescent Vigilant Vulcanized & Copper-Faraday Rain Mantle", "back", [_monotonic_rain_cape(f"ysr_{s}_vigilant_cloak", M["vulcan_isneslay"])]))

    # 14. NAMED HERO `hero_high_hierophant_of_carcosa` (`0.0`, R: `msh_yusar_voltaic_ley_rifle`, L: `msh_yusar_pallid_aegis`)
    tw14 = tower_hat(f"ysr_{s}_hh_mitre", 0.25, lambda u: 1.0 + 0.08 * math.sin(u * math.pi) - 0.18 * u, M["faraday_copper"], f=0.63, ease=0.018, rows=12, n=40)
    vs14 = _outside_in_shibuya_optic_visor(f"ysr_{s}_hh_vs", M["titanium"], M["brass_solid"], M["amber_glass"], "#f59e24")
    spires14 = []
    for k_c, ang_c in enumerate((-0.34, 0.0, 0.34)):
        d_c = fwd_h * math.cos(ang_c) + rgt_h * math.sin(ang_c)
        pc0 = _nearest_pt(tw14.P[6], a_sym + (b_sym - a_sym) * 0.88 + d_c * 0.11)
        gl_p = M["amber_glass"] if k_c != 1 else M["teal_glass"]
        gl_h = "#f59e24" if k_c != 1 else "#1ad4c6"
        spires14.append(_tag_pbr(tube(f"ysr_{s}_hh_cath{k_c}", [pc0, pc0 + up_h * 0.070 + d_c * 0.010], [0.012, 0.009], gl_p, n=10, rigid_joint="Head"), emissive=gl_h, emissive_energy=2.3))
    items.append(_ysr_compile(f"ysr_{s}_hero_hiero_crown", "High Hierophant of Carcosa Faraday Mitre-Hood & Tri-Cathode Visor", "head", [tw14, vs14, spires14], covers_hair=True, covers_face=True))

    t14 = _rainslick_jacket(
        f"ysr_{s}_hero_hiero_vestment", p_hv_grid_amber, M["brass_solid"], M["faraday_copper"], M["brass_solid"],
        shawl_paint=M["faraday_copper"], bib_paint=M["stencil_bib_isneslay"], sash_paint=M["stencil_bib_hvbus"],
        glow_paint=M["amber_glass"], glow_hex="#f59e24", long_coat=True,
    )
    pld14 = pf.forged_pauldrons(f"ysr_{s}_hh_pld", M["copper_solid"], M["brass_solid"], lames=4, haute_piece=False, besagew=True)
    items.append(_ysr_compile(f"ysr_{s}_hero_hiero_vestment", "High Hierophant Vulcanized Rain-Slick, Faraday & ISNESLAY Arch-Vestment", "torso", [*t14, pld14]))
    items.append(_ysr_compile(f"ysr_{s}_hero_hiero_gauntlets", "High Hierophant Cyber-Surgical Copper & Brass Prosthetic Gauntlets", "gloves", _prosthetic_gauntlets(f"ysr_{s}_t14_gl", M["faraday_copper"], M["vulcan_isneslay"], M["brass_solid"], M["amber_glass"], "#f59e24", armored_vambrace=True)))
    tr14 = _tucked_trousers(f"ysr_{s}_hh_lg", p_hv_grid_amber, ease=0.013)
    tas14 = pf.forged_tassets(f"ysr_{s}_hh_tas", M["copper_solid"], trim_paint=M["brass_solid"], lames=4, ease=0.027)
    items.append(_ysr_compile(f"ysr_{s}_hero_hiero_trousers", "High Hierophant Copper-Bus Tassets & Conduit Trousers", "legs", tr14 + tas14, legged=True))
    items.append(_ysr_compile(f"ysr_{s}_hero_hiero_greaves", "High Hierophant Copper-Inlaid Dielectric Arch-Greaves", "feet", pf.forged_greaves_and_sabatons(f"ysr_{s}_hero_hiero_greaves", M["titanium"], trim_paint=M["brass_solid"], boot_leather_paint=M["rubber_black"], poleyn=True, sabatons=True)))

    pad14, pm14 = _dorsal_pad(f"ysr_{s}_hero_hiero_capacitor_rig", M["titanium"], size=(0.20, 0.045, 0.25))
    bus14 = _dorsal_box(f"ysr_{s}_hh_bus", pm14, 0.0, 0.0, 0.19, 0.25, 0.064, M["faraday_copper"])
    cap14_l = _dorsal_cylinder(f"ysr_{s}_hh_capL", pm14, -0.068, 0.03, 0.030, 0.23, M["amber_glass"], emissive_hex="#f59e24")
    cap14_r = _dorsal_cylinder(f"ysr_{s}_hh_capR", pm14, 0.068, 0.03, 0.030, 0.23, M["teal_glass"], emissive_hex="#1ad4c6")
    items.append(_ysr_compile(f"ysr_{s}_hero_hiero_capacitor_rig", "High Hierophant Twin-Bank Glowing Amber & Teal HV Capacitor Tower", "back", [pad14, bus14, cap14_l, cap14_r]))

    # 15. NAMED PC `pc_carcosa_dronemaster` (`0.0`, R: `msh_yusar_surgical_bone_saw_whip`)
    cowl15 = _faraday_hood_shell(f"ysr_{s}_pcdm", M["faraday_copper"], M["vulcan_isneslay"])
    p_br15 = _nearest_pt(cowl15[1].P.reshape(-1, 3), a_sym + (b_sym - a_sym) * 0.68 + fwd_h * 0.125)
    p_br15_r = _nearest_pt(cowl15[1].P.reshape(-1, 3), a_sym + (b_sym - a_sym) * 0.68 + rgt_h * 0.038 + fwd_h * 0.115)
    lens15_c = _tag_pbr(rosette(f"ysr_{s}_pcdm_lc", p_br15 + fwd_h * 0.004, fwd_h, rgt_h, 0.020, M["teal_glass"], n=12, thick=0.013, rigid_joint="Head"), emissive="#1ad4c6", emissive_energy=2.2)
    lens15_r = _tag_pbr(rosette(f"ysr_{s}_pcdm_lr", p_br15_r + fwd_h * 0.004, fwd_h, rgt_h, 0.013, M["amber_glass"], n=10, thick=0.010, rigid_joint="Head"), emissive="#f59e24", emissive_energy=2.0)
    items.append(_ysr_compile(f"ysr_{s}_pc_drone_hood", "Carcosa Street-Dronemaster Woven-Copper Faraday Hood & Tri-Lens Optic", "head", [*cowl15, lens15_c, lens15_r], covers_hair=True))
    items.append(_ysr_compile(
        f"ysr_{s}_pc_drone_coat", "Dark-Shibuya Vulcanized Rain-Slick & ISNESLAY Capacitor Trenchcoat (PC)", "torso",
        _rainslick_jacket(f"ysr_{s}_pc_drone_coat", M["vulcan_isneslay"], M["copper_solid"], M["slate_hvbus"], M["copper_solid"], shawl_paint=M["faraday_copper"], sash_paint=M["stencil_bib_isneslay"], glow_paint=M["teal_glass"], glow_hex="#1ad4c6", long_coat=True),
    ))
    items.append(_ysr_compile(f"ysr_{s}_pc_drone_gauntlets", "Cyber-Surgical Bone-Saw Prosthetic Gauntlets & Telemetry Terminal (PC)", "gloves", _prosthetic_gauntlets(f"ysr_{s}_t15_gl", M["faraday_copper"], M["rubber_black"], M["surg_steel"], M["teal_glass"], "#1ad4c6", armored_vambrace=True)))
    items.append(_ysr_compile(f"ysr_{s}_pc_drone_trousers", "Dark-Shibuya Vulcanized Cargo & Conduit Trousers (PC)", "legs", _tucked_trousers(f"ysr_{s}_pc_drone_trousers", M["slate_hvbus"]), legged=True))
    items.append(_ysr_compile(f"ysr_{s}_pc_drone_boots", "Copper-Buckled Dielectric Arcology Runner Boots (PC)", "feet", _clean_boots(f"ysr_{s}_pc_drone_boots", M["rubber_black"], M["vulcan_isneslay"], cuff_paint=M["faraday_copper"], top=0.37)))

    pad15, pm15 = _dorsal_pad(f"ysr_{s}_pc_drone_cradle", M["rubber_black"], size=(0.20, 0.044, 0.24))
    dk15 = _dorsal_box(f"ysr_{s}_pcdm_dk", pm15, 0.0, -0.01, 0.18, 0.22, 0.058, M["titanium"])
    dr15_l = _tag_pbr(rosette(f"ysr_{s}_pcdm_dL", pm15 + np.array([-0.062, 0.055, 0.05]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.048, M["teal_glass"], n=14, thick=0.014, rigid_joint="Spine2"), emissive="#1ad4c6", emissive_energy=2.1)
    dr15_r = _tag_pbr(rosette(f"ysr_{s}_pcdm_dR", pm15 + np.array([0.062, 0.055, 0.05]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.048, M["amber_glass"], n=14, thick=0.014, rigid_joint="Spine2"), emissive="#f59e24", emissive_energy=2.1)
    dr15_l.role = dr15_r.role = "drape"
    dr15_l.no_conform = dr15_r.no_conform = True
    hv15 = _dorsal_cylinder(f"ysr_{s}_pcdm_hv", pm15, 0.0, -0.05, 0.026, 0.14, M["amber_glass"], emissive_hex="#f59e24")
    items.append(_ysr_compile(f"ysr_{s}_pc_drone_cradle", "Carcosa Hunter-Drone Twin-Rotor & HV Capacitor Rig (PC)", "back", [pad15, dk15, dr15_l, dr15_r, hv15]))

    return items


def _run_compile_shard(shard_id: str) -> Tuple[str, List[Dict[str, Any]], float]:
    t0 = time.perf_counter()
    grp, sex = shard_id.rsplit("_", 1)
    set_body("mpfb_male" if sex == "m" else "mpfb_female")
    with yusar_motif_scope():
        if grp == "ysa":
            out = build_yusar_shard_a(sex)
        else:
            out = build_yusar_shard_b(sex)
    return shard_id, out, round(time.perf_counter() - t0, 2)


# ===========================================================================================================
# 4. ALL 15 `yusar` TIERS (`12` POSITIVE SUMMING TO `Decimal("1.000000")` + `3` `0.0`-SHARE STRICTLY LAST)
# ===========================================================================================================
YUSAR_TIERS_15: List[Tuple[str, str]] = [
    ("carcosa_scavenger",               "0.140000"),
    ("henge_kiln_worker",               "0.120000"),
    ("carcosa_citizen",                 "0.130000"),
    ("cyber_surgeon",                   "0.080000"),
    ("spek_stak_caller",                "0.090000"),
    ("relay_linesman",                  "0.080000"),
    ("lightkeeper",                     "0.080000"),
    ("dronemaster",                     "0.070000"),
    ("electropriest",                   "0.060000"),
    ("electromonk",                     "0.060000"),
    ("corsair",                         "0.050000"),
    ("hierophant",                      "0.040000"),
    # 3 Zero-share Named/Important/PC tiers strictly LAST!
    ("crescent_vigilant",               "0.000000"),
    ("hero_high_hierophant_of_carcosa", "0.000000"),
    ("pc_carcosa_dronemaster",          "0.000000"),
]

YUSAR_TIER_LABELS: Dict[str, str] = {
    "carcosa_scavenger":               "Carcosa Arcology Conduit-Scavenger",
    "henge_kiln_worker":               "Henge Steatite-Insulator Kiln & HV Relay Worker",
    "carcosa_citizen":                 "Carcosa Stack-Terrace Citizen & Loom-Coder",
    "cyber_surgeon":                   "Yusar Splice-Chirurgeon & Biogel Grafter",
    "spek_stak_caller":                "Spek-Stak Cant-Caller & Copper-Horn Relay Crier",
    "relay_linesman":                  "Frontier High-Tension Pylon & Tether Linesman",
    "lightkeeper":                     "Carcosa Light-Keeper (Vacuum-Cathode Mystic)",
    "dronemaster":                     "Henge Drone-Caller (Multi-Lens Telemetry Rig)",
    "electropriest":                   "Carcosa Electro-Priest (Faraday-Cowl HV Celebrant)",
    "electromonk":                     "Henge Electro-Monk (Live-Conduit Ascetic)",
    "corsair":                         "Carcosa Hive-Corsair (Linked-Node Enforcer)",
    "hierophant":                      "Stack-Hierophant (Memory-Tower Speaker)",
    "crescent_vigilant":               "Crescent Vigilant (Astral Night-Watcher)",
    "hero_high_hierophant_of_carcosa": "High Hierophant of Carcosa (Arch-Speaker of the Listeners)",
    "pc_carcosa_dronemaster":          "Dark-Shibuya Street Chirurgeon & Hunter-Drone Caller (PC)",
}


def _yusar_outfits_for_sex(s: str) -> Dict[str, Dict[str, Any]]:
    no_beard = {"beard": None} if s == "m" else {}
    return {
        "carcosa_scavenger": {
            "head": f"ysr_{s}_scav_cap",
            "torso": f"ysr_{s}_scav_jacket",
            "gloves": f"ysr_{s}_terminal_bracers",
            "legs": f"ysr_{s}_conduit_trousers",
            "feet": f"ysr_{s}_insulator_boots",
            "back": f"ysr_{s}_scav_pack",
            "region": "carcosa",
        },
        "henge_kiln_worker": {
            "head": f"ysr_{s}_kiln_visor",
            "torso": f"ysr_{s}_kiln_apron",
            "gloves": f"ysr_{s}_insulator_gauntlets",
            "legs": f"ysr_{s}_kiln_breeches",
            "feet": f"ysr_{s}_kiln_boots",
            "back": f"ysr_{s}_kiln_rack",
            "region": "henge",
        },
        "carcosa_citizen": {
            "head": f"ysr_{s}_cit_beret",
            "torso": f"ysr_{s}_cit_coat",
            "gloves": f"ysr_{s}_cit_cuffs",
            "legs": f"ysr_{s}_arcology_slacks",
            "feet": f"ysr_{s}_terrace_boots",
            "back": f"ysr_{s}_cit_satchel",
            "region": "carcosa",
        },
        "cyber_surgeon": {
            "head": f"ysr_{s}_surg_loupe",
            "torso": f"ysr_{s}_surg_smock",
            "gloves": f"ysr_{s}_splice_gloves",
            "legs": f"ysr_{s}_surg_trousers",
            "feet": f"ysr_{s}_surg_boots",
            "back": f"ysr_{s}_surg_rig",
            "region": "carcosa",
            "hold": {"R": "msh_yusar_surgical_bone_saw_whip"},
        },
        "spek_stak_caller": {
            "head": f"ysr_{s}_caller_headset",
            "torso": f"ysr_{s}_caller_vestment",
            "gloves": f"ysr_{s}_caller_bracers",
            "legs": f"ysr_{s}_caller_trousers",
            "feet": f"ysr_{s}_caller_boots",
            "back": f"ysr_{s}_caller_hornpack",
            "region": "carcosa",
        },
        "relay_linesman": {
            "head": f"ysr_{s}_line_helm",
            "torso": f"ysr_{s}_line_harness",
            "gloves": f"ysr_{s}_line_gauntlets",
            "legs": f"ysr_{s}_line_breeches",
            "feet": f"ysr_{s}_line_boots",
            "back": f"ysr_{s}_line_coilpack",
            "region": "henge",
        },
        "lightkeeper": {
            "head": f"ysr_{s}_lightkeeper_turban",
            "torso": f"ysr_{s}_lightkeeper_robe",
            "gloves": f"ysr_{s}_lightkeeper_bracers",
            "legs": f"ysr_{s}_lightkeeper_trousers",
            "feet": f"ysr_{s}_lightkeeper_boots",
            "back": f"ysr_{s}_lightkeeper_pack",
            "region": "carcosa",
            **no_beard,
        },
        "dronemaster": {
            "head": f"ysr_{s}_dronemaster_helm",
            "torso": f"ysr_{s}_dronemaster_coat",
            "gloves": f"ysr_{s}_node_gauntlets",
            "legs": f"ysr_{s}_dronemaster_trousers",
            "feet": f"ysr_{s}_cyber_greaves",
            "back": f"ysr_{s}_dronemaster_rack",
            "region": "henge",
            **no_beard,
        },
        "electropriest": {
            "head": f"ysr_{s}_electropriest_hood",
            "torso": f"ysr_{s}_electropriest_robe",
            "gloves": f"ysr_{s}_electropriest_gauntlets",
            "legs": f"ysr_{s}_electropriest_trousers",
            "feet": f"ysr_{s}_electropriest_boots",
            "back": f"ysr_{s}_electropriest_coils",
            "region": "carcosa",
            **no_beard,
            "hold": {"R": "msh_yusar_voltaic_ley_rifle"},
        },
        "electromonk": {
            "head": f"ysr_{s}_electromonk_mask",
            "torso": f"ysr_{s}_electromonk_harness",
            "gloves": f"ysr_{s}_electromonk_bracers",
            "legs": f"ysr_{s}_electromonk_trousers",
            "feet": f"ysr_{s}_electromonk_greaves",
            "back": f"ysr_{s}_electromonk_pack",
            "region": "henge",
            **no_beard,
            "hold": {"R": "msh_yusar_carcosa_halberd"},
        },
        "corsair": {
            "head": f"ysr_{s}_corsair_helm",
            "torso": f"ysr_{s}_corsair_coat",
            "gloves": f"ysr_{s}_corsair_gauntlets",
            "legs": f"ysr_{s}_corsair_pants",
            "feet": f"ysr_{s}_corsair_greaves",
            "back": f"ysr_{s}_corsair_node",
            "region": "carcosa",
            **no_beard,
            "hold": {"R": "msh_yusar_shumar_notched_blade", "L": "msh_yusar_pallid_aegis"},
        },
        "hierophant": {
            "head": f"ysr_{s}_hierophant_stack",
            "torso": f"ysr_{s}_hierophant_robe",
            "gloves": f"ysr_{s}_hierophant_gauntlets",
            "legs": f"ysr_{s}_hierophant_trousers",
            "feet": f"ysr_{s}_hierophant_boots",
            "back": f"ysr_{s}_hierophant_bus",
            "region": "carcosa",
        },
        "crescent_vigilant": {
            "head": f"ysr_{s}_vigilant_hat",
            "torso": f"ysr_{s}_vigilant_coat",
            "gloves": f"ysr_{s}_vigilant_gauntlets",
            "legs": f"ysr_{s}_vigilant_trousers",
            "feet": f"ysr_{s}_vigilant_boots",
            "back": f"ysr_{s}_vigilant_cloak",
            "region": "carcosa",
            **no_beard,
            "hair": None,
            "type": "important_npc",
            "label": YUSAR_TIER_LABELS["crescent_vigilant"],
            "hold": {"R": "msh_yusar_shumar_notched_blade", "L": "msh_yusar_pallid_aegis"},
        },
        "hero_high_hierophant_of_carcosa": {
            "head": f"ysr_{s}_hero_hiero_crown",
            "torso": f"ysr_{s}_hero_hiero_vestment",
            "gloves": f"ysr_{s}_hero_hiero_gauntlets",
            "legs": f"ysr_{s}_hero_hiero_trousers",
            "feet": f"ysr_{s}_hero_hiero_greaves",
            "back": f"ysr_{s}_hero_hiero_capacitor_rig",
            "region": "carcosa",
            **no_beard,
            "type": "important_npc",
            "label": YUSAR_TIER_LABELS["hero_high_hierophant_of_carcosa"],
            "hold": {"R": "msh_yusar_voltaic_ley_rifle", "L": "msh_yusar_pallid_aegis"},
        },
        "pc_carcosa_dronemaster": {
            "head": f"ysr_{s}_pc_drone_hood",
            "torso": f"ysr_{s}_pc_drone_coat",
            "gloves": f"ysr_{s}_pc_drone_gauntlets",
            "legs": f"ysr_{s}_pc_drone_trousers",
            "feet": f"ysr_{s}_pc_drone_boots",
            "back": f"ysr_{s}_pc_drone_cradle",
            "region": "henge",
            "type": "pc",
            "label": YUSAR_TIER_LABELS["pc_carcosa_dronemaster"],
            "hold": {"R": "msh_yusar_surgical_bone_saw_whip"},
        },
    }


def _build_people_and_heroes() -> Tuple[Dict[str, Any], List[Dict[str, Any]]]:
    peoples_raw = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))
    base = copy.deepcopy(next(p for p in peoples_raw["peoples"] if p["id"] == CULTURE_ID))
    base["godot_native"] = True
    base["note"] = (
        "Living human techno-heretics (21.5k souls; LORE.md S6.19) inhabiting the rain-swept ruined arcologies of Carcosa "
        "and Henge: Dark-Shibuya vulcanized black/slate rain-slicks, woven copper Faraday hoods, glowing amber/teal HV "
        "capacitor packs, cyber-surgical prosthetic gauntlets, Spek-Stak acoustic cant, and whispered pre-Cataclysm Latin "
        "safety stencils (ISNESLAY STILSTA / HV-BUS) — visually unmistakable from Wheel's 4-arm porcelain Cyber-Liches."
    )
    tiers_list = [[tid, float(Decimal(w_s))] for tid, w_s in YUSAR_TIERS_15]
    base["tiers"] = tiers_list
    base["tier_shares"] = {tid: float(Decimal(w_s)) for tid, w_s in YUSAR_TIERS_15}
    base["tier_labels"] = dict(YUSAR_TIER_LABELS)
    m_out = _yusar_outfits_for_sex("m")
    f_out = _yusar_outfits_for_sex("f")
    base["outfits"] = {"male": m_out, "female": f_out}

    def _slots(d: Dict[str, Any]) -> Dict[str, str]:
        return {sl: d[sl] for sl in ("head", "torso", "gloves", "legs", "feet", "back")}

    named = [
        {
            "id": "hero_high_hierophant_of_carcosa",
            "name": "Arch-Hierophant Valen-09 of Carcosa",
            "title": "Memory-Stack Nine of Carcosa · Living Arch-Speaker of the Listeners (ISNESLAY)",
            "char_type": "important_npc",
            "role": "important_npc",
            "people": "yusar",
            "tier": "hero_high_hierophant_of_carcosa",
            "region": "carcosa",
            "body": "mpfb_male",
            "sex": "m",
            "seed": 9611,
            "skin": "#be926e",
            "hair": "short02",
            "beard": None,
            "morph": {"height": 0.20, "muscle": 0.36, "weight": 0.12, "age": 0.44},
            "outfit": _slots(m_out["hero_high_hierophant_of_carcosa"]),
            "hold": {"R": "msh_yusar_voltaic_ley_rifle", "L": "msh_yusar_pallid_aegis"},
        },
        {
            "id": "pc_carcosa_dronemaster",
            "name": "Sora Stak-Splice of Henge",
            "title": "Dark-Shibuya Street Chirurgeon & Multi-Lens Hunter-Drone Caller (PC)",
            "char_type": "pc",
            "role": "pc",
            "people": "yusar",
            "tier": "pc_carcosa_dronemaster",
            "region": "henge",
            "body": "mpfb_female",
            "sex": "f",
            "seed": 9612,
            "skin": "#d8b496",
            "hair": "toigo_blunt_bob_with_bangs",
            "beard": None,
            "morph": {"height": 0.12, "muscle": 0.42, "weight": 0.06, "age": -0.04},
            "outfit": _slots(f_out["pc_carcosa_dronemaster"]),
            "hold": {"R": "msh_yusar_surgical_bone_saw_whip"},
        },
    ]
    return base, named


# ===========================================================================================================
# 5. FULL GEOMETRY, PBR, LEGACY-REPLACEMENT & ZERO-HEAD-WEIGHT SELF-VERIFICATION
# ===========================================================================================================
def _mesh_components(n_verts: int, tris: np.ndarray) -> List[np.ndarray]:
    re_i = np.concatenate([tris[:, 0], tris[:, 1], tris[:, 2]])
    ce_i = np.concatenate([tris[:, 1], tris[:, 2], tris[:, 0]])
    adj = csr_matrix((np.ones(len(re_i), dtype=np.int8), (re_i, ce_i)), shape=(n_verts, n_verts))
    n_comp, labels = connected_components(adj, directed=False)
    order = np.argsort(labels, kind="mergesort")
    counts = np.bincount(labels, minlength=n_comp)
    splits = np.cumsum(counts)[:-1]
    return [grp for grp in np.split(order, splits) if len(grp) > 1]


def _dense_tri_samples(P_arr: np.ndarray, T_arr: np.ndarray) -> np.ndarray:
    if not len(T_arr):
        return P_arr
    va, vb, vc = P_arr[T_arr[:, 0]], P_arr[T_arr[:, 1]], P_arr[T_arr[:, 2]]
    return np.vstack([P_arr, (va + vb + vc) / 3.0, 0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va)])


def verify_yusar_outputs(
    people_entry: Dict[str, Any],
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
) -> None:
    assert len(male_items) == 90 and len(female_items) == 90, (
        f"Expected 90M + 90F = 180 garments, got {len(male_items)}M + {len(female_items)}F!"
    )
    assert len(people_entry["tiers"]) == 15, f"Expected 15 tiers, got {len(people_entry['tiers'])}"

    pos_dec = [Decimal(f"{float(w):.6f}") for _, w in people_entry["tiers"] if float(w) > 0.0]
    assert len(pos_dec) == 12 and sum(pos_dec) == Decimal("1.000000"), f"Positive shares sum={sum(pos_dec)} != 1.000000"
    assert [t[0] for t in people_entry["tiers"][-3:]] == [
        "crescent_vigilant", "hero_high_hierophant_of_carcosa", "pc_carcosa_dronemaster",
    ]

    m_slot_map = {it["id"]: it["slot"] for it in male_items}
    f_slot_map = {it["id"]: it["slot"] for it in female_items}

    # Verify 100% of legacy `ysr_{m,f}_*` items in `kit.json` are overwritten by our v2 items (`0` v1 leftovers!)
    for body_id, s_map in (("mpfb_male", m_slot_map), ("mpfb_female", f_slot_map)):
        core_kit = json.loads((GODOT_CHAR_DIR / body_id / "kit.json").read_text(encoding="utf-8"))
        legacy_ysr = {it["id"] for it in core_kit["items"] if str(it["id"]).startswith("ysr_")}
        missing_leg = legacy_ysr - set(s_map.keys())
        assert not missing_leg, f"{body_id} still has un-overwritten v1 ysr_* items: {sorted(missing_leg)}!"

    props_map = {p["id"]: p for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}
    for sex_k, slot_map in (("male", m_slot_map), ("female", f_slot_map)):
        outfits = people_entry["outfits"][sex_k]
        assert set(outfits.keys()) == {t[0] for t in people_entry["tiers"]}
        for tid, _ in people_entry["tiers"]:
            outf = outfits[tid]
            assert outf.get("region") in ("carcosa", "henge"), f"{tid} missing valid region!"
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                assert gid and gid.startswith("ysr_"), f"{tid}.{sl} must use ysr_* prefix, got {gid!r}"
                assert gid in slot_map and slot_map[gid] == sl, f"yusar.{sex_k}.{tid}.{sl} invalid gid={gid!r}!"
            for hk, pid in (outf.get("hold") or {}).items():
                assert pid in props_map and props_map[pid].get("hand") == hk, f"Prop/hand mismatch {pid} on {hk}"

    max_island_mm = 0.0
    emissive_count = 0
    for body_id, batch in (("mpfb_male", male_items), ("mpfb_female", female_items)):
        set_body(body_id)
        top_z = float(core.TOP)
        y_head = float(core.RIG.jpos[core.RIG.J["Head"]][1])
        bj, bb = glbio.read_glb((GODOT_CHAR_DIR / "pieces" / body_id / "base.glb").read_bytes())
        bnd = next(n for n in bj["nodes"] if "mesh" in n)
        bpr = bj["meshes"][bnd["mesh"]]["primitives"][0]
        BP = glbio.accessor(bj, bb, bpr["attributes"]["POSITION"]).astype(np.float64)
        BT = glbio.accessor(bj, bb, bpr["indices"]).reshape(-1, 3)
        body_dense = _dense_tri_samples(BP, BT)
        body_tree = cKDTree(body_dense)
        skull_tree = cKDTree(body_dense[body_dense[:, 1] >= y_head - 0.04])

        for it in batch:
            gid, slot = it["id"], it["slot"]
            gp = GODOT_CHAR_DIR / it["glb"]
            gsh = gp.with_suffix(".gshapes.bin")
            assert gp.is_file() and gp.stat().st_size > 4096
            assert gsh.is_file() and gsh.stat().st_size > 64

            j, b = glbio.read_glb(gp.read_bytes())
            n_imgs = len(j.get("images", []))
            assert n_imgs >= 3, f"{gid} has <3 PBR textures!"
            if n_imgs >= 4:
                emissive_count += 1
            prim = j["meshes"][0]["primitives"][0]
            at = prim["attributes"]
            for req in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1", "JOINTS_0", "WEIGHTS_0"):
                assert req in at, f"{gid} missing {req}!"

            P_arr = glbio.accessor(j, b, at["POSITION"]).astype(np.float64)
            T_arr = glbio.accessor(j, b, prim["indices"]).reshape(-1, 3)

            if slot == "torso":
                y_max = float(P_arr[:, 1].max())
                assert y_max <= top_z - 0.008 + 1e-3, f"{gid} neckline y_max={y_max:.4f} > TOP-0.008 ({top_z - 0.008:.4f})!"

            if slot != "head" and j.get("skins"):
                sk_joints = j["skins"][0]["joints"]
                j_names = [str(j["nodes"][ni].get("name", "")).split(":")[-1] for ni in sk_joints]
                head_set = [
                    idx for idx, nm in enumerate(j_names)
                    if nm == "Head" or nm.startswith("Head") or nm.startswith("face_") or "Jaw" in nm or "Eye" in nm
                ]
                if head_set:
                    J0 = glbio.accessor(j, b, at["JOINTS_0"])
                    W0 = glbio.accessor(j, b, at["WEIGHTS_0"])
                    bad_v = int((np.isin(J0, head_set) & (W0 > 0)).any(axis=1).sum())
                    assert bad_v == 0, f"{gid} ({slot}) has {bad_v} vertices weighted to Head/face_*!"

            if slot == "head" and not it.get("covers_hair", False):
                d_sk, _ = skull_tree.query(P_arr)
                med_mm = float(np.median(d_sk)) * 1000.0
                assert med_mm <= 12.0, f"{gid} bare-head band hovers {med_mm:.2f}mm > 12.0mm!"

            comps = _mesh_components(len(P_arr), T_arr)
            if len(comps) >= 2:
                max_len = max(len(c) for c in comps)
                for comp in comps:
                    if len(comp) == max_len or len(comp) > 280:
                        continue
                    cp_chk = P_arr[comp]
                    d_body = float(body_tree.query(cp_chk)[0].min())
                    other_v = np.ones(len(P_arr), dtype=bool)
                    other_v[comp] = False
                    other_t = other_v[T_arr].all(axis=1)
                    ref_dense = P_arr[other_v]
                    if other_t.any():
                        ref_dense = np.vstack([ref_dense, _dense_tri_samples(P_arr, T_arr[other_t])])
                    d_garm = float(cKDTree(ref_dense).query(cp_chk)[0].min())
                    d_min_mm = min(d_body, d_garm) * 1000.0
                    max_island_mm = max(max_island_mm, d_min_mm)
                    assert d_min_mm <= 18.0, f"{body_id}/{gid} island ({len(comp)}v) floats {d_min_mm:.2f}mm > 18.0mm!"

    assert emissive_count >= 40, f"Expected glowing HV capacitor/optic emissive textures across Yusar kit, got {emissive_count}!"
    print(
        f"[VERIFY PASS] All 180 Living Yusar 1K PBR garments (15 tiers, {emissive_count} emissive HV pieces) verified: "
        f"0 Head-weight leaks, 100% legacy ysr_* overwritten, max island gap={max_island_mm:.2f}mm <= 18.0mm."
    )


def main() -> None:
    t0 = time.perf_counter()
    verify_all_patterns()
    shards = ["ysa_m", "ysa_f", "ysb_m", "ysb_f"]
    print("[yusar_native] Compiling 180 M+F 1K PBR garments (15 Living Yusar tiers x 6 slots) across 4 workers...")
    shard_map: Dict[str, List[Dict[str, Any]]] = {}
    with ProcessPoolExecutor(max_workers=4) as pool:
        for sid, items_out, sec_s in pool.map(_run_compile_shard, shards):
            shard_map[sid] = items_out
            print(f"  [shard {sid}] compiled {len(items_out)} garments in {sec_s:.2f}s")

    male_items = shard_map["ysa_m"] + shard_map["ysb_m"]
    female_items = shard_map["ysa_f"] + shard_map["ysb_f"]
    people_entry, named_characters = _build_people_and_heroes()

    verify_yusar_outputs(people_entry, male_items, female_items)

    clean_m = [{k: v for k, v in it.items() if k != "_body"} for it in male_items]
    clean_f = [{k: v for k, v in it.items() if k != "_body"} for it in female_items]
    m_bytes = sum((GODOT_CHAR_DIR / it["glb"]).stat().st_size for it in clean_m)
    f_bytes = sum((GODOT_CHAR_DIR / it["glb"]).stat().st_size for it in clean_f)
    avg_kb = (m_bytes + f_bytes) / 1024.0 / max(1, len(clean_m) + len(clean_f))
    total_mb = (m_bytes + f_bytes) / (1024.0 * 1024.0)
    elapsed = round(time.perf_counter() - t0, 2)

    OUT_MANIFEST_DIR.mkdir(parents=True, exist_ok=True)
    out_path = OUT_MANIFEST_DIR / "yusar_manifest.json"
    payload: Dict[str, Any] = {
        "compiler_version": 2,
        "culture": CULTURE_ID,
        "module": CULTURE_ID,
        "compile_seconds": elapsed,
        "male_count": len(clean_m),
        "female_count": len(clean_f),
        "prop_count": 0,
        "avg_garment_kb": round(avg_kb, 1),
        "total_glb_mb": round(total_mb, 2),
        "people": people_entry,
        "named_characters": named_characters,
        "male_items": clean_m,
        "female_items": clean_f,
        "props": [],
    }
    out_path.write_text(json.dumps(payload, indent=1), encoding="utf-8", newline="\n")
    print(
        f"[GODOT-NATIVE v2 OK] yusar: {len(clean_m)}M + {len(clean_f)}F = {len(clean_m) + len(clean_f)} garments "
        f"(avg {avg_kb:.1f} KB, {total_mb:.2f} MiB) compiled in {elapsed:.2f}s -> {out_path}"
    )


if __name__ == "__main__":
    main()
