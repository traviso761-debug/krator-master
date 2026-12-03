#!/usr/bin/env python3
"""Godot-Native Hayrant (`Circuit E6` · `Utari-Kuran` + `Kuruneva Suudme`) Full 1K PBR Wardrobe Builder.

Compiles **19 M+F Tiers = 228 (`114M + 114F`) 100% v2 1K PBR + `UV2` beveled garments** (`0` legacy v1 items left):
  - **14 Alpine `Utari-Kuran` (`Circuit E6` — `Kuran-Horu`, `Mirabilis`, `Kep-Kotan`, `Sheritu`, `Veilpass`, `Loess Benches`) Tiers**:
      * 10 Ported Legacy Tiers (`hyr_{m,f}_*`, replacing 100% of v1 `hyr_*` items in `kit.json`):
          1. `yaodong_terrace_farmer`      (`loess_benches`, L: `hayrant_millet_garlic_skewer`)
          2. `kep_saltpeter_miner`         (`kep_kotan`,     R: `msh_hayrant_kep_saltpeter_musket`)
          3. `sheritu_flume_logger`        (`sheritu`,       R: `msh_hayrant_makiri_sword`)
          4. `mirabilis_insulator_glazier` (`mirabilis`,     L: `hayrant_buckwheat_beer_kaen_mug`)
          5. `kuran_horu_burgher`          (`kuran_horu`,    R: `hayrant_shaved_willow_inau`)
          6. `cyber_totem_tuner`           (`mirabilis`,     R: `msh_hayrant_insulator_staff`)
          7. `yeti_watch_soldier`          (`veilpass`,      R: `etn_song_repeating_crossbow`)
          8. `censorate_pass_picket`       (`veilpass`,      R: `msh_hayrant_kep_saltpeter_musket`, L: `etn_closed_eye_hex_shield`)
          9. `kuran_legation_elder`        (`kuran_horu`,    R: `msh_hayrant_insulator_staff`, L: `hayrant_shaved_willow_inau`)
         10. `pc_veilpass_fence`           (`0.0`, `veilpass`, L: `msh_hayrant_larch_bow`)
      * 1 Quality-Passed Existing Native Alpine Tier (`hyn_{m,f}_cyber_*`):
         11. `hayrant_yeti_cyber_warden`   (`veilpass`,      R: `msh_hayrant_yeti_boar_spear` [M] / `msh_hayrant_makiri_sword` [F], L: `msh_hayrant_cyber_tate`)
      * 2 Net-New Alpine `Circuit E6` Tiers (`hyr_{m,f}_*`):
         12. `mirabilis_clock_observer`    (`mirabilis`,     R: `etn_clock_escapement_rod`)
         13. `ukor_tera_jade_carrier`      (`sheritu`,       R: `msh_hayrant_makiri_sword`)
      * 1 Named Hero Tier (`0.0`, `hyr_{m,f}_*`):
         14. `hero_utari_elder_of_kuran_horu` (`kuran_horu`, R: `msh_hayrant_insulator_staff`, L: `hayrant_shaved_willow_inau`)
  - **5 Quality-Passed `Kuruneva Suudme` River-Court Tiers (`hyn_{m,f}_suud_*`)**:
      * Strictly tagged `region: "kuruneva_suudme"` so `KChar.stranger(..., "hayrant", "kuran_horu"/"mirabilis"/"sheritu"/"kep_kotan"/"veilpass")`
        draws 100% pure alpine `Utari-Kuran` tiers!

Canonical `Circuit E6` `Utari-Kuran` Guardrails:
  - White winter quilted gambesons w/ 3D brushed-silver studs (`hyr_winter_white` + `hyr_silver_stud`)
  - Ainu-inspired *attush* elm-bark cloth w/ bold indigo-teal-ochre *moreu*/*ayus* thorn-spirals
  - `Mirabilis` celadon/white HV porcelain pin-insulator pauldrons, crests, stoles & dorsal racks
  - Sawn `Ukor-Tera` emerald-nephrite seismic chimes & pectoral plaques
  - Censorate-enforced **100% closed horizontal eyes** (`draw_closed_eye_medallion_pil` + outside-in closed-slit 3D visors)
  - `Utari-Tuka` `sã-ma` small coda consonants (`draw_eternian_board_pil(..., ["~utari", "~kuran"], scheme="garment_white")`)
  - **0% RED** across all `Utari-Kuran` & Eternian-garrisoned military tiers (`yeti_watch_soldier`, `censorate_pass_picket`, `hayrant_yeti_cyber_warden`)

Strict File Isolation:
  - Writes ONLY `godot/tools/godot_native_garments/out/hayrant_manifest.json` + `.glb`/`.gshapes.bin` in `pieces/{mpfb_male,mpfb_female}/`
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

from _eternian_script_svg import (  # noqa: E402
    draw_closed_eye_medallion_pil,
    draw_eternian_board_pil,
)
from compiler import (  # noqa: E402
    compile_godot_garment,
    register_palette,
    srgb_hex_to_lin,
)
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame  # noqa: E402
from garments.paint import P, B, PN, C  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube, collar_disc, band, cape  # noqa: E402
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.headgear import head_landmarks_exact, head_rings, crown_band, brim, crest, horn  # noqa: E402
from garments.types.accoutrements import blob, tube as _acc_tube, rosette  # noqa: E402

CULTURE_ID = "hayrant"
BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# Props built in parallel by sibling Eternian/Hayrant arms subagents (validated by hand & name if not yet merged)
PARALLEL_EWAVE_PROPS: Dict[str, Tuple[str, ...]] = {
    "hayrant_millet_garlic_skewer": ("L", "R"),
    "hayrant_buckwheat_beer_kaen_mug": ("L", "R"),
    "hayrant_shaved_willow_inau": ("R", "L"),
    "etn_song_repeating_crossbow": ("R",),
    "etn_closed_eye_hex_shield": ("L",),
    "etn_clock_escapement_rod": ("R", "L"),
}

FORBIDDEN_RED_TOKENS = {
    "repred", "crimson", "scarlet", "holyred", "maroon", "omaroon",
    "pomegranate", "madder", "rustred", "lacrose", "oxblood", "wine",
    "dragoncrimson", "abysslac", "terracotta",
}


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
# 1. CANONICAL CIRCUIT E6 UTARI-KURAN & KURUNEVA SUUDME PALETTE + ON-DISK PBR PATTERNS (0% RED!)
# ===========================================================================================================
HYR_PALETTE_HEX: Dict[str, str] = {
    # --- Alpine `Utari-Kuran` (`Circuit E6`: Winter Gambeson, Elm-Bark Attush, Indigo-Teal-Ochre Moreu, Porcelain & Nephrite) ---
    "hyr_winter_white":  "#efede5",  # Quilted alpine winter gambeson wool & ceremonial snow-mantle white
    "hyr_snow_cream":    "#e2ded2",  # Warm unbleached highland fleece & willow-inau curl white
    "hyr_silver_stud":   "#d2d9e0",  # Brushed paktong/silver gambeson boss studs & Sutar-Pira crown silver
    "hyr_pewter":        "#9aa3ad",  # Tarnished highland tin-pewter & Censorate steel trim
    "hyr_state_black":   "#15171b",  # Matte Eternian Censorate State-Black / cured birch-tar
    "hyr_slate_char":    "#2a3038",  # Megabreccia charcoal patrol slate
    "hyr_attush_elm":    "#bfa06a",  # Woven golden-tan Ainu *attush* elm-bark cloth
    "hyr_loess_ochre":   "#c9963b",  # Bold Utari-Kuran golden-ochre *moreu* & bench-plaid dye
    "hyr_broom_gold":    "#dfb249",  # Highland broom-blossom & transit-loupe brass-gold
    "hyr_moreu_indigo":  "#172a4a",  # Deep Utari-Kuran *attush* indigo
    "hyr_woad_blue":     "#2c4d75",  # Highland bench-plaid woad blue
    "hyr_moreu_teal":    "#1d6d69",  # Bold Utari-Kuran verdigris-teal *ayus* thorn-spiral accent
    "hyr_celadon_glaze": "#98bdb0",  # Mirabilis Longquan celadon HV porcelain glaze
    "hyr_porcelain_hv":  "#f2f4f0",  # Ribbed Mirabilis high-voltage white porcelain pin-insulator
    "hyr_nephrite_jade": "#146b48",  # Sawn Ukor-Tera translucent emerald-nephrite chime jade
    "hyr_larch_bark":    "#6d4c32",  # Steamed Sheritu fur-larch timber & waxed bark-hide
    "hyr_larch_dark":    "#422e20",  # Pitch-waxed larch boot & harness leather
    "hyr_fur_larch":     "#8e7254",  # Thick alpine snow-hare / fur-larch winter pelt trim
    "hyr_transit_brass": "#c4963e",  # Mirabilis observatory transit-loupe & escapement brass
    "hyr_boar_bronze":   "#a6783a",  # Yeti-stopping winged bronze & miner lamp bezel

    # --- Kuruneva `Suudme` River-Court (`region: "kuruneva_suudme"`) ---
    "hyn_suud_emerald":   "#164e3e",
    "hyn_suud_deep":      "#0e352a",
    "hyn_temple_gold":    "#dfb74c",
    "hyn_sun_brass":      "#c99d3e",
    "hyn_celadon_star":   "#e0ddd0",
    "hyn_rattan_emerald": "#1d5d46",
    "hyn_rattan_gold":    "#ceb570",
    "hyn_steel_boss":     "#c2cbd4",
    "hyn_mahogany_rear":  "#402922",
}

HYR_PATTERNS: Dict[str, str] = {
    "pat_ainu_silver":     "hayrant/ainu-silver-applique",
    "pat_cyber_a":         "hayrant/cyber-formline",
    "pat_cyber_b":         "hayrant/cyber-formline.b",
    "pat_cyber_c":         "hayrant/cyber-formline.c",
    "pat_closed_damask":   "eternian/closed-eye-ancestor-damask",
    "pat_circuit_maze":    "eternian/circuit-maze",
    "pat_circuit_rank":    "eternian/circuit-maze-rank",
    "pat_nw_totemic":      "highlands/frieze-nw-totemic",
    "pat_teal_gold":       "highlands/frieze-teal-gold",
    "pat_cloud_lotus":     "highlands/frieze-cloud-lotus",
    "pat_crane_floral":    "highlands/crane-floral",
}

_PATTERN_CACHE: Dict[str, np.ndarray] = {}
_SAMA_BOARD_CACHE: Dict[Tuple[Tuple[str, ...], str, int, int, bool], np.ndarray] = {}
_MEDALLION_CACHE: Dict[Tuple[int, int, str], np.ndarray] = {}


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
    for k, rel in HYR_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None:
            raise FileNotFoundError(f"Missing on-disk pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_sheet(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.26) -> np.ndarray:
    if key not in _PATTERN_CACHE:
        rel = HYR_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        if key in ("pat_cyber_a", "pat_cyber_b", "pat_cyber_c", "pat_closed_damask"):
            # Censorate 0%-RED rule: shift any PNW vermilion strokes in disk sheets to Utari-Kuran golden-ochre!
            red_m = (px[..., 0] > px[..., 1] * 1.30) & (px[..., 0] > px[..., 2] * 1.30)
            px = px.copy()
            px[..., 1] = np.where(red_m, np.maximum(px[..., 1], px[..., 0] * 0.80), px[..., 1])
        _PATTERN_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _PATTERN_CACHE[key]
    H, W = max(int(h), 1), max(int(w), 1)
    sh, sw = src.shape[:2]
    rx = max(1.0, round(max(aspect, 0.5) * 1.5))
    ry = max(1.0, round(1.5 / max(aspect, 0.5)))
    yy = ((np.linspace(0.0, ry, H, endpoint=False) % 1.0) * sh).astype(int) % sh
    xx = ((np.linspace(0.0, rx, W, endpoint=False) % 1.0) % 1.0 * sw).astype(int) % sw
    samp = src[np.ix_(yy, xx)].astype(np.float64)
    lum = 0.299 * samp[..., 0] + 0.587 * samp[..., 1] + 0.114 * samp[..., 2]
    p10, p90 = float(np.percentile(lum, 10)), float(np.percentile(lum, 90))
    t = np.clip((lum - p10) / max(p90 - p10, 0.06), 0.0, 1.0)[..., None]
    pal = np.asarray(bg)[None, None, :] * (1.0 - t) + np.asarray(fg)[None, None, :] * t
    return np.clip((1.0 - blend) * samp + blend * pal, 0.0, 1.0)


def _render_utari_sama_board(items: Sequence[str], scheme: str, w: int, h: int, unmirror_u: bool = True) -> np.ndarray:
    """Rasterize `Utari-Tuka` `sã-ma` coda script via `_eternian_script_svg.py:draw_eternian_board_pil` (`0%` RED!)."""
    H_t, W_t = max(int(h), 1), max(int(w), 1)
    key = (tuple(items), scheme, W_t, H_t, bool(unmirror_u))
    if key in _SAMA_BOARD_CACHE:
        return _SAMA_BOARD_CACHE[key]
    W_u, H_u = max(W_t, 96), max(H_t, 36)
    im = Image.new("RGB", (W_u, H_u), (20, 20, 22))
    dr = ImageDraw.Draw(im)
    pad_x, pad_y = max(4.0, W_u * 0.05), max(2.0, H_u * 0.08)
    draw_eternian_board_pil(
        dr,
        None,
        items,
        (pad_x, pad_y, W_u - pad_x, H_u - pad_y),
        direction="h",
        scheme=scheme,
        fill_bg=True,
    )
    arr_srgb = np.asarray(im, dtype=np.float32) / 255.0
    arr_lin = np.power(np.clip(arr_srgb, 0.0, 1.0), 2.2).astype(np.float64)
    if unmirror_u:
        arr_lin = arr_lin[:, ::-1, :].copy()
    if W_t != W_u or H_t != H_u:
        yi = np.linspace(0, H_u - 1, H_t).astype(int)
        xi = np.linspace(0, W_u - 1, W_t).astype(int)
        arr_lin = arr_lin[np.ix_(yi, xi)]
    _SAMA_BOARD_CACHE[key] = arr_lin
    return arr_lin


def _render_sutar_pira_medallion_panel(w: int, h: int, mode: str = "silver_jade") -> np.ndarray:
    """Rasterize Censorate-mandated `100%` closed-eye *Sutar-Pira* medallion + `["~utari", "~kuran"]` coda script."""
    H_t, W_t = max(int(h), 1), max(int(w), 1)
    key = (W_t, H_t, mode)
    if key in _MEDALLION_CACHE:
        return _MEDALLION_CACHE[key]
    W_u, H_u = max(W_t, 160), max(H_t, 160)
    bg_rgb = (22, 36, 62) if mode == "indigo_silver" else ((236, 234, 226) if mode == "winter_white" else (20, 22, 26))
    im = Image.new("RGB", (W_u, H_u), bg_rgb)
    dr = ImageDraw.Draw(im)

    rim_rgb = (210, 217, 224) if mode != "gold_jade" else (223, 178, 72)
    face_rgb = (238, 236, 228) if mode != "jade_silver" else (152, 189, 176)
    rad = min(W_u, H_u) * 0.25
    draw_closed_eye_medallion_pil(
        dr, None, cx=W_u * 0.5, cy=H_u * 0.40, rad=rad,
        rim_rgb=rim_rgb, face_rgb=face_rgb, slit_rgb=(20, 20, 22),
    )
    # Flank with Utari-Tuka `sã-ma` small coda consonants (`~utari`, `~kuran`) in lower register (`scheme="garment_white"`)
    draw_eternian_board_pil(
        dr, None,
        ["~utari", "~kuran"],
        (W_u * 0.12, H_u * 0.70, W_u * 0.88, H_u * 0.93),
        direction="h",
        scheme="garment_white",
        fill_bg=True,
    )
    arr_srgb = np.asarray(im, dtype=np.float32) / 255.0
    arr_lin = np.power(np.clip(arr_srgb, 0.0, 1.0), 2.2).astype(np.float64)
    # Unmirror horizontally for clockwise `torso_tube` UV wrap so `~utari ~kuran` reads left-to-right on chest!
    arr_lin = arr_lin[:, ::-1, :].copy()
    if W_t != W_u or H_t != H_u:
        yi = np.linspace(0, H_u - 1, H_t).astype(int)
        xi = np.linspace(0, W_u - 1, W_t).astype(int)
        arr_lin = arr_lin[np.ix_(yi, xi)]
    _MEDALLION_CACHE[key] = arr_lin
    return arr_lin


def _custom_hayrant_motif(style: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0) -> Optional[np.ndarray]:
    parts_s = style.split(":") if isinstance(style, str) else [""]
    base = parts_s[0]
    arg = parts_s[1] if len(parts_s) > 1 else ""
    H, W = max(int(h), 1), max(int(w), 1)
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / W
    v = (yy + 0.5) / H
    fg_a = np.asarray(fg, dtype=np.float64)
    bg_a = np.asarray(bg, dtype=np.float64)

    if base == "hyr_attush_moreu":
        # Bold Ainu *attush* elm-bark & indigo-teal-ochre-white *moreu* whorl-spirals + *ayus* thorn-brackets!
        tex = _sample_sheet("pat_ainu_silver", W, H, fg_a, bg_a, aspect=aspect, blend=0.25)
        nx = max(2.0, round(3.5 * max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v - 0.5) * 2.0
        r1 = np.hypot(gu - 0.42, gv)
        r2 = np.hypot(gu + 0.42, gv)
        th1 = np.arctan2(gv, gu - 0.42)
        th2 = np.arctan2(gv, gu + 0.42)
        sp1 = (r1 < 0.56) & (np.abs((r1 * 4.2 + th1 / (2.0 * math.pi)) % 1.0 - 0.5) < 0.17)
        sp2 = (r2 < 0.56) & (np.abs((r2 * 4.2 - th2 / (2.0 * math.pi)) % 1.0 - 0.5) < 0.17)
        ayus_thorn = (np.abs(np.abs(gu) + np.abs(gv) * 0.80 - 0.58) < 0.095) | ((np.abs(gu) < 0.085) & (np.abs(gv) < 0.64))
        rail_ochre = (np.abs(gv) > 0.78) & (np.abs(gv) < 0.91)
        eye_core = (r1 < 0.14) | (r2 < 0.14)

        proc = np.broadcast_to(bg_a, (H, W, 3)).copy()
        proc[sp1 | sp2] = C["hyr_winter_white"]
        proc[ayus_thorn] = C["hyr_moreu_teal"]
        proc[rail_ochre] = C["hyr_loess_ochre"]
        proc[eye_core] = C["hyr_loess_ochre"]
        return np.clip(0.54 * proc + 0.46 * tex, 0.0, 1.0)

    if base == "hyr_winter_gambeson":
        # White alpine winter quilted gambeson w/ brushed-silver intersection studs & subtle indigo stitch channels
        out = np.broadcast_to(bg_a, (H, W, 3)).copy()
        nx = max(5.0, round(9.0 * max(aspect, 0.5)))
        ny = max(5.0, round(9.0 / max(aspect, 0.5)))
        du = (u * nx + v * ny) % 1.0
        dv = (u * nx - v * ny) % 1.0
        pillow = 0.90 + 0.10 * np.sin(du * math.pi) * np.sin(dv * math.pi)
        out *= pillow[..., None]
        seam = (du < 0.065) | (du > 0.935) | (dv < 0.065) | (dv > 0.935)
        out[seam] = 0.65 * bg_a + 0.35 * np.asarray(C["hyr_moreu_indigo"])
        # Brushed-silver studs at diamond quilt vertices
        stud_r = np.hypot(((du + 0.5) % 1.0) - 0.5, ((dv + 0.5) % 1.0) - 0.5)
        stud = stud_r <= 0.135
        stud_hi = stud_r <= 0.065
        out[stud] = C["hyr_silver_stud"]
        out[stud_hi] = np.clip(np.asarray(C["hyr_silver_stud"]) * 1.15, 0.0, 1.0)
        return np.clip(out, 0.0, 1.0)

    if base == "hyr_utari_sama_band":
        # Crisp Utari-Tuka `sã-ma` small coda consonant rank/prayer frieze (`~utari ~kuran`, 0% RED!)
        word_map = {
            "mirabilis": ["house:star", "~mirapir", "~utari"],
            "kep":       ["office:shield", "~kep", "~kuran"],
            "veilpass":  ["office:gate", "~utari", "~kuran"],
            "sutar":     ["!gold", "house:eye", "~sutar", "~pira"],
        }
        seq = word_map.get(arg, ["~utari", "~kuran"])
        sch = "garment_gold" if arg == "sutar" else "garment_white"
        board = _render_utari_sama_board(seq, sch, W, H, unmirror_u=True)
        rail = (v < 0.10) | (v > 0.90)
        board = board.copy()
        board[rail] = fg_a
        return np.clip(board, 0.0, 1.0)

    if base == "hyr_sutar_closed_panel":
        return _render_sutar_pira_medallion_panel(W, H, mode=arg or "silver_jade")

    if base == "hyr_cyber_ovoid":
        # Syncretic PNW/Ainu sleeping ovoid (`100%` closed horizontal slit, `0%` open pupils) + cyber-formline sheet
        sk = {"b": "pat_cyber_b", "c": "pat_cyber_c"}.get(arg, "pat_cyber_a")
        tex = _sample_sheet(sk, W, H, fg_a, bg_a, aspect=aspect, blend=0.24)
        nx = max(1.0, round(2.4 * max(aspect, 0.5)))
        ny = max(1.0, round(2.0 / max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = ((v * ny) % 1.0 - 0.5) * 2.0
        ov_d = (np.abs(gu / 0.74) ** 2.6 + np.abs((gv + 0.04 * (gu ** 2)) / 0.54) ** 2.6) ** (1.0 / 2.6)
        ring = (ov_d >= 0.72) & (ov_d <= 0.98)
        inner = ov_d <= 0.52
        closed_slit = (np.abs(gv) <= 0.068) & (np.abs(gu) <= 0.44)
        proc = np.broadcast_to(bg_a, (H, W, 3)).copy()
        proc[ring] = fg_a
        proc[inner] = 0.50 * bg_a + 0.50 * np.asarray(C["hyr_celadon_glaze"])
        proc[closed_slit] = C["hyr_state_black"]
        return np.clip(0.42 * proc + 0.58 * tex, 0.0, 1.0)

    if base == "hyr_bench_plaid":
        # Highland Utari-Kuran twill plaid: woad-blue, loess-ochre, moreu-teal, state-black (0% RED!)
        nx = max(3.0, round(5.0 * max(aspect, 0.5)))
        ny = max(3.0, round(5.0 / max(aspect, 0.5)))
        gu = (u * nx) % 1.0
        gv = (v * ny) % 1.0
        twill = ((xx + yy) % 4) < 2
        w_woad = (gu > 0.16) & (gu < 0.44)
        f_woad = (gv > 0.16) & (gv < 0.44)
        w_teal = (gu > 0.66) & (gu < 0.84)
        f_teal = (gv > 0.66) & (gv < 0.84)
        over_ochre = (np.abs(gu - 0.30) < 0.034) | (np.abs(gv - 0.30) < 0.034)
        over_white = (np.abs(gu - 0.56) < 0.024) | (np.abs(gv - 0.56) < 0.024)
        img = np.broadcast_to(bg_a, (H, W, 3)).copy()
        img[w_woad & f_woad] = C["hyr_woad_blue"]
        img[w_woad ^ f_woad] = np.where(twill[w_woad ^ f_woad, None], C["hyr_woad_blue"], bg_a)
        img[w_teal & f_teal] = C["hyr_moreu_teal"]
        img[w_teal ^ f_teal] = np.where(twill[w_teal ^ f_teal, None], C["hyr_moreu_teal"], img[w_teal ^ f_teal])
        img[over_ochre] = C["hyr_loess_ochre"]
        img[over_white] = C["hyr_winter_white"]
        return np.clip(img, 0.0, 1.0)

    if base in ("kur_suud_sun_pagoda_lotus", "kur_suud_star_frieze", "kur_suud_emerald_basketry"):
        # Strictly scoped to `kuruneva_suudme` River-Court tiers
        if base == "kur_suud_sun_pagoda_lotus":
            c_gold = np.asarray(C["hyn_temple_gold"])[None, None, :]
            c_star = np.asarray(C["hyn_celadon_star"])[None, None, :]
            out = np.broadcast_to(bg_a, (H, W, 3)).copy()
            dx_s, dy_s = (u - 0.5) * 2.4, (v - 0.26) * 2.6
            rr_s, ang_s = np.hypot(dx_s, dy_s), np.arctan2(dy_s, dx_s)
            sun_core = (rr_s <= 0.18).astype(np.float64)
            sun_rays = np.exp(-((np.sin(ang_s * 8.0) * rr_s / 0.038) ** 2)) * ((rr_s > 0.18) & (rr_s <= 0.52)).astype(np.float64)
            au = np.abs(u - 0.5) * 2.0
            pagoda_w = 0.06 + 0.34 * np.clip((v - 0.42) / 0.28, 0.0, 1.0) + 0.05 * np.cos(v * 32.0 * math.pi)
            pagoda = ((v >= 0.42) & (v <= 0.70) & (np.abs(au - pagoda_w) < 0.045)).astype(np.float64)
            wave_p = (v * 9.0 + 0.14 * np.sin(u * 8.0 * math.pi)) % 1.0
            waves = np.exp(-(((wave_p - 0.5) / 0.13) ** 2)) * (v >= 0.70).astype(np.float64)
            lotus = ((np.hypot((u - 0.5) * 2.4, (v - 0.84) * 2.8) <= 0.26) & (v <= 0.90)).astype(np.float64)
            w_gold = np.clip(sun_core + sun_rays + pagoda + 0.75 * waves + 0.90 * lotus, 0.0, 1.0)[..., None]
            out = out * (1.0 - w_gold) + c_gold * w_gold
            lat_star = (((u < 0.10) | (u > 0.90)) & (((v * 8.0) % 1.0) < 0.45)).astype(np.float64)[..., None]
            return np.clip(out * (1.0 - 0.75 * lat_star) + c_star * (0.75 * lat_star), 0.0, 1.0)
        if base == "kur_suud_star_frieze":
            c_gold = np.asarray(C["hyn_temple_gold"])[None, None, :]
            c_star = np.asarray(C["hyn_celadon_star"])[None, None, :]
            lu = (((u * 8.0) % 1.0) - 0.5) * 2.0
            lv = (v - 0.5) * 2.0
            rr, ang = np.hypot(lu, lv), np.arctan2(lv, lu)
            petals = (rr <= 0.52 + 0.22 * np.cos(ang * 8.0)).astype(np.float64) * (rr >= 0.12).astype(np.float64)
            rails = ((v < 0.14) | (v > 0.86)).astype(np.float64)[..., None]
            out = bg_a[None, None, :] * (1.0 - 0.88 * petals[..., None]) + c_star * (0.88 * petals[..., None])
            return np.clip(out * (1.0 - 0.90 * rails) + c_gold * (0.90 * rails), 0.0, 1.0)
        coil = 0.88 + 0.12 * np.cos(v * 30.0 * math.pi)
        stitch = (((u * 24.0) % 1.0) < 0.18).astype(np.float64) * ((v < 0.18) | (v > 0.82)).astype(np.float64)
        out = bg_a[None, None, :] * coil[..., None]
        return np.clip(out * (1.0 - 0.85 * stitch[..., None]) + fg_a[None, None, :] * (0.85 * stitch[..., None]), 0.0, 1.0)

    return None


@contextmanager
def hayrant_motif_scope():
    verify_all_patterns()
    register_palette(HYR_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in HYR_PATTERNS:
            return _sample_sheet(base, w, h, fg, bg, aspect=aspect)
        cust = _custom_hayrant_motif(style, w, h, fg, bg, aspect=aspect)
        if cust is not None:
            return cust
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# 2. GEOMETRY, OUTSIDE-IN CLOSED-EYE VISORS & ZERO-HEAD-WEIGHT COMPILER HELPERS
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


def _restore_nonmetal_paint(parts_or_part: Any, paint: Any) -> Any:
    for pt in _flat([parts_or_part]):
        pt.paint = paint
    return parts_or_part


def _assert_zero_red(gid: str, parts: Sequence[Part]) -> None:
    def _chk(val: Any) -> None:
        if isinstance(val, str):
            tok = val.split(":")[0]
            if tok in FORBIDDEN_RED_TOKENS:
                raise ValueError(f"Censorate NO-RED violation on {gid}: {val!r}")
        elif isinstance(val, dict):
            for v in val.values():
                _chk(v)
        elif isinstance(val, (list, tuple)):
            for v in val:
                _chk(v)

    for pt in parts:
        _chk(getattr(pt, "paint", None))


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
    """Collar band strictly clamped `z <= core.TOP - 0.010` (`role='band'`, 0 Head/face_* weights!)."""
    z_top = core.TOP - 0.010
    z_bot = core.TOP - 0.035
    ring = _proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0068)
    ring.P[..., 2] = np.minimum(ring.P[..., 2], z_top)
    return ring


def _proud_shawl(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.088, clearance: float = 0.0098) -> Part:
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


def _proud_chest_stole(name: str, z_bot: float, z_top: float, width: float, paint: Any, host_parts: Any, clearance: float = 0.0094) -> Part:
    """Sculpted front chest stole / pectoral panel seated +9.4mm proud of `[trunk]` (`z <= TOP - 0.014`)."""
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


def _closed_eye_chest_medallion(name: str, z_pos: float, radius: float, rim_paint: Any, jade_paint: Any, slit_paint: Any, host_parts: Any) -> List[Part]:
    """Sculpted 3D *Sutar-Pira* octagonal pectoral medallion with 3D CLOSED HORIZONTAL EYELID BAR (`0` open eyes!)."""
    surf = _dense_surface_pts(host_parts)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    y_front = -0.142
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0] - float(c2[0])) <= 0.026) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.026) & (surf[:, 1] < -0.03)
        if m.any():
            y_front = float(np.percentile(surf[m, 1], 6))
    ctr = np.array([float(c2[0]), y_front - 0.0040, float(z_pos)], dtype=np.float64)
    n_out = np.array([0.0, -1.0, 0.0])
    rgt = np.array([1.0, 0.0, 0.0])
    rim_p = rosette(f"{name}_oct", ctr + n_out * 0.002, n_out, rgt, radius, rim_paint, n=8, thick=0.008)
    face_p = rosette(f"{name}_face", ctr + n_out * 0.006, n_out, rgt, radius * 0.72, jade_paint, n=8, thick=0.007)
    slit_p = tube(
        f"{name}_closedslit",
        [ctr + n_out * 0.011 - rgt * (radius * 0.48), ctr + n_out * 0.012, ctr + n_out * 0.011 + rgt * (radius * 0.48)],
        0.0028, slit_paint, n=6,
    )
    for p in (rim_p, face_p, slit_p):
        p.role = "band"
        p.no_conform = True
    return [rim_p, face_p, slit_p]


def _gambeson_silver_stud_row(name: str, z_pos: float, stud_paint: Any, host_parts: Any, xs: Sequence[float] = (-0.075, -0.026, 0.026, 0.075)) -> List[Part]:
    """3D brushed-silver gambeson boss studs snapped `+3.8mm` onto `[trunk]` (`<= 4mm` gap rule!)."""
    surf = _dense_surface_pts(host_parts)
    if surf is None or not len(surf):
        return []
    out = []
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    for k, x_off in enumerate(xs):
        m = (np.abs(surf[:, 0] - (float(c2[0]) + x_off)) <= 0.022) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.022) & (surf[:, 1] < -0.02)
        if not m.any():
            continue
        y_f = float(np.percentile(surf[m, 1], 8))
        p_c = np.array([float(c2[0]) + x_off, y_f - 0.0032, float(z_pos)], dtype=np.float64)
        st = rosette(f"{name}_s{k}", p_c, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.0095, stud_paint, n=8, thick=0.0055)
        st.role = "band"
        st.no_conform = True
        out.append(st)
    return out


def _outside_in_closed_eye_visor(gid: str, mask_paint: Any, trim_paint: Any, slit_paint: Any) -> List[Part]:
    """Outside-in raycast (`garments-and-armor.md §3.3`) solidified 3D *Sutar-Pira* ancestor faceplate
    with strictly CLOSED HORIZONTAL EYELID SLITS (`0%` open pupils, `0%` oral-bag cave-in!)."""
    a, b, up, bk, left, f_nose, f_eyes, f_brow, _, _ = head_landmarks_exact()
    # Zero out sagittal X asymmetry
    a_sym = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    b_sym = np.array([0.0, float(b[1]), float(b[2])], dtype=np.float64)
    fwd = -bk
    rgt = -left

    rows_v, cols_v = 13, 21
    fs = np.linspace(max(float(f_brow), 0.65), -0.06, rows_v)
    angs = np.linspace(-0.44 * math.pi, 0.44 * math.pi, cols_v)
    Q_out = np.zeros((rows_v, cols_v, 3), dtype=np.float64)
    for r_i, fv in enumerate(fs):
        c_ax = a_sym + (b_sym - a_sym) * fv
        jaw_taper = 1.0 - 0.14 * max(0.0, (-fv + 0.18) / 0.28)
        for c_i, th in enumerate(angs):
            d_r = fwd * math.cos(th) + rgt * math.sin(th)
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30)
            r_skin = (0.30 - float(t_in)) if (t_in is not None and 0.035 < (0.30 - float(t_in)) < 0.190) else 0.102
            # Smooth serene ancestor bridge across nose & cheeks + >= 19.5 mm outer clearance
            nose_bridge = 0.008 * math.exp(-((th / 0.16) ** 2)) * math.exp(-(((fv - float(f_nose) - 0.04) / 0.16) ** 2))
            r_tot = max(r_skin * jaw_taper + 0.0195, 0.096 * jaw_taper + 0.0195) + nose_bridge
            Q_out[r_i, c_i] = c_ax + d_r * r_tot

    plate = pf.solidify_plate_grid(f"{gid}_visor", Q_out, mask_paint, thick=0.0038, rim_lip=0.0016, rigid_joint="Head")
    plate.paint = mask_paint

    # Raised 3D brow ridge, nasal keel, TWO CLOSED HORIZONTAL EYELID BARS, and serene sealed mouth line
    r_brow = 2
    r_eye = 5
    r_mouth = 9
    c_mid = cols_v // 2
    brow_bar = tube(
        f"{gid}_brow",
        [Q_out[r_brow, k] + fwd * 0.0035 for k in range(3, cols_v - 3, 2)],
        0.0046, trim_paint, n=6, rigid_joint="Head",
    )
    nose_keel = tube(
        f"{gid}_keel",
        [Q_out[r, c_mid] + fwd * 0.0036 for r in range(r_brow, r_mouth - 1)],
        0.0040, trim_paint, n=6, rigid_joint="Head",
    )
    lid_l = tube(
        f"{gid}_closed_lid_l",
        [Q_out[r_eye, k] + fwd * 0.0038 for k in range(4, c_mid - 1)],
        0.0038, slit_paint, n=6, rigid_joint="Head",
    )
    lid_r = tube(
        f"{gid}_closed_lid_r",
        [Q_out[r_eye, k] + fwd * 0.0038 for k in range(c_mid + 2, cols_v - 4)],
        0.0038, slit_paint, n=6, rigid_joint="Head",
    )
    mouth_line = tube(
        f"{gid}_sealed_mouth",
        [Q_out[r_mouth, c_mid - 2] + fwd * 0.0032, Q_out[r_mouth, c_mid] + fwd * 0.0035, Q_out[r_mouth, c_mid + 2] + fwd * 0.0032],
        0.0028, slit_paint, n=6, rigid_joint="Head",
    )
    return [plate, brow_bar, nose_keel, lid_l, lid_r, mouth_line]


def _porcelain_insulator_sheds(prefix: str, p_base: np.ndarray, axis_u: np.ndarray, side_u: np.ndarray, length: float, radius: float, porc_paint: Any, metal_paint: Any, joint: str = "Spine2", n_sheds: int = 3) -> List[Part]:
    """Sculpted `Mirabilis` HV porcelain pin-insulator (`n_sheds` ribbed glazed petticoat discs on bronze/silver pin)."""
    p0 = np.asarray(p_base, dtype=np.float64)
    ax = np.asarray(axis_u, dtype=np.float64)
    ax /= max(float(np.linalg.norm(ax)), 1e-6)
    p1 = p0 + ax * float(length)
    pts = [tube(f"{prefix}_pin", [p0, 0.5 * (p0 + p1), p1], 0.0080, metal_paint, n=8, rigid_joint=joint)]
    for k in range(n_sheds):
        frac = 0.26 + 0.58 * (k / float(max(n_sheds - 1, 1)))
        pk = p0 + ax * (float(length) * frac)
        rk = float(radius) * (1.0 - 0.11 * k)
        pts.append(rosette(f"{prefix}_shed{k}", pk, ax, side_u, rk, porc_paint, n=12, thick=0.015, rigid_joint=joint))
    pts.append(rosette(f"{prefix}_cap", p1, ax, side_u, radius * 0.44, metal_paint, n=10, thick=0.012, rigid_joint=joint))
    if joint == "Spine2":
        for pt in pts:
            pt.role = "drape"
            pt.no_conform = True
    return pts


def _lotus_umbo_rosette(name: str, ctr: np.ndarray, n_out: np.ndarray, side_v: np.ndarray, radius: float, gold_paint: Any, steel_paint: Any, joint: Optional[str] = "Head", role: Optional[str] = None) -> List[Part]:
    calyx = rosette(f"{name}_lotus", ctr + n_out * 0.003, n_out, side_v, radius, gold_paint, n=12, thick=0.009, rigid_joint=joint)
    boss = rosette(f"{name}_umbo", ctr + n_out * 0.008, n_out, side_v, radius * 0.48, steel_paint, n=14, thick=0.009, rigid_joint=joint)
    if role is not None:
        for p in (calyx, boss):
            p.role = role
            p.no_conform = True
    return [calyx, boss]


def _chest_lotus_umbo(name: str, z_pos: float, radius: float, gold_paint: Any, steel_paint: Any, host_parts: Any) -> List[Part]:
    surf = _dense_surface_pts(host_parts)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    y_front = -0.140
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0] - float(c2[0])) <= 0.024) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.024) & (surf[:, 1] < -0.03)
        if m.any():
            y_front = float(np.percentile(surf[m, 1], 8))
    ctr = np.array([float(c2[0]), y_front - 0.0042, float(z_pos)], dtype=np.float64)
    return _lotus_umbo_rosette(name, ctr, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), radius, gold_paint, steel_paint, joint=None, role="band")


def _sealed_gloves(gid: str, cuff_paint: Any, hand_paint: Any, f0: float = 0.46, ease: float = 0.0155, knuckle_paint: Any = None, ring_paint: Any = None) -> List[Part]:
    raw = list(full_gloves(gid, cuff_paint, hand_paint, f0=f0, ease=ease, knuckle_paint=knuckle_paint, ring_paint=ring_paint))
    pts = []
    for pt in raw:
        nm = getattr(pt, "name", "")
        if "_cuff_" in nm:
            side = L if nm.endswith("_L") else R
            c28 = sleeve(nm, side, cuff_paint or hand_paint, f0=f0, f1=1.00, ease=ease, flare=0.004, rows=9, n=28)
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
        elif "_palm_" in nm:
            for r_i in (0, 1, 2):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + 0.0040) / np.maximum(nrm, 1e-6))
            pts.append(pt)
        else:
            pts.append(pt)
    return pts


def _tucked_trousers(gid: str, paint: Any, ease: float = 0.011, bag: float = 0.005) -> List[Part]:
    pts = list(trousers(gid, paint, ease=ease, ease_end=0.0076, cuff=core.ANKLE + 0.025, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _clean_boots(gid: str, sole_paint: Any, shaft_paint: Any, cuff_paint: Any = None, top: float = 0.35) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=0.0090, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], -0.0010)
    return bt


def _dorsal_pad(gid: str, pad_paint: Any, size: Tuple[float, float, float] = (0.19, 0.042, 0.23)) -> Tuple[List[Part], np.ndarray]:
    """Two-surface dorsal saddle pad (`+12mm` inner face off bare skin, `+55mm` outer mounting face, `5x7` open lashing patch)."""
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


def _dorsal_cylinder(name: str, p_mount: np.ndarray, dx: float, dz: float, radius: float, height: float, paint: Any, tilt_x: float = 0.0) -> Part:
    cy = float(p_mount[1]) + float(radius) - 0.0030
    c = np.array([float(p_mount[0]) + dx, cy, float(p_mount[2]) + dz], dtype=np.float64)
    p0 = c + np.array([math.sin(tilt_x) * 0.5 * height, 0.0, math.cos(tilt_x) * 0.5 * height])
    p1 = c - np.array([math.sin(tilt_x) * 0.5 * height, 0.0, math.cos(tilt_x) * 0.5 * height])
    pt = tube(name, [p0, 0.5 * (p0 + p1), p1], [radius, radius * 0.96, radius * 0.92], paint, n=16, rigid_joint="Spine2")
    pt.role = "drape"
    pt.no_conform = True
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


def _monotonic_alpine_cape(gid: str, paint: Any, z_bot_off: float = -0.04) -> Part:
    """Monotonic dorsal cape (`z_top = SHOULDER - 0.008`, scapular `+18mm < 36mm`, zero Head weights, zero rigid sub-parts)."""
    zt, zb = core.SHOULDER - 0.008, core.CROTCH + float(z_bot_off)
    R_c, C_c = 15, 19
    Q = np.zeros((R_c, C_c, 3), dtype=np.float64)
    y_prev_mid = -999.0
    for ri in range(R_c):
        v = ri / float(R_c - 1)
        zz = zt * (1.0 - v) + zb * v
        hw = 0.142 + 0.105 * (v ** 0.90)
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


def _hyr_compile(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    enforce_no_red: bool = True,
) -> Dict[str, Any]:
    flat_pts = _flat(parts)
    if enforce_no_red:
        _assert_zero_red(gid, flat_pts)
    for pt in flat_pts:
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d["disable_auto_band_metal"] = True
        pt.pbr = pbr_d
        # Guarantee 0 Head/Jaw/face_* weights and clean neckline on non-head slots!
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


def _short_alpine_tunic(
    gid: str,
    trunk_paint: Any,
    collar_paint: Any,
    sleeve_paint: Any,
    belt_paint: Any,
    shawl_paint: Any = None,
    sash_paint: Any = None,
    stud_paint: Any = None,
) -> List[Part]:
    trunk = torso_tube(f"{gid}_trunk", core.TOP - 0.012, core.WAIST - 0.055, 0.022, trunk_paint, n=50, rows=18)
    slvs = _tapered_sleeves(gid, sleeve_paint)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    hosts: List[Part] = [trunk]
    extras: List[Part] = [_safe_neck_ring(f"{gid}_neck", collar_paint, hosts)]
    if shawl_paint is not None:
        sh = _proud_shawl(f"{gid}_shawl", 0.118, shawl_paint, hosts, drop=0.088)
        extras.append(sh)
        hosts.append(sh)
    if sash_paint is not None:
        cs = _proud_crossed_sash(f"{gid}_sash", sash_paint, hosts)
        extras.append(cs)
        hosts.append(cs)
    belt = _proud_belt(f"{gid}_belt", core.WAIST - 0.042, core.WAIST + 0.024, belt_paint, hosts)
    extras.append(belt)
    if stud_paint is not None:
        extras.extend(_gambeson_silver_stud_row(f"{gid}_studs_hi", core.CHEST + 0.024, stud_paint, [trunk]))
        extras.extend(_gambeson_silver_stud_row(f"{gid}_studs_lo", core.CHEST - 0.042, stud_paint, [trunk]))
    return [trunk, *slvs, *extras]


def _long_alpine_coat(
    gid: str,
    coat_paint: Any,
    collar_paint: Any,
    sleeve_paint: Any,
    belt_paint: Any,
    shawl_paint: Any = None,
    stole_paint: Any = None,
    sash_paint: Any = None,
    medallion_rim: Any = None,
    medallion_jade: Any = None,
    medallion_slit: Any = None,
    stud_paint: Any = None,
    z_bot_off: float = -0.045,
) -> List[Part]:
    coat = torso_tube(
        f"{gid}_coat", core.TOP - 0.012, core.KNEE + float(z_bot_off),
        0.023, coat_paint, n=50, rows=22, hang_from=core.WAIST - 0.02, flare=0.068,
    )
    slvs = _tapered_sleeves(gid, sleeve_paint)
    _pre_expand_trunk_for_sleeves(coat, slvs)
    hosts: List[Part] = [coat]
    extras: List[Part] = [_safe_neck_ring(f"{gid}_neck", collar_paint, hosts)]
    if shawl_paint is not None:
        sh = _proud_shawl(f"{gid}_shawl", 0.118, shawl_paint, hosts, drop=0.088)
        extras.append(sh)
        hosts.append(sh)
    if stole_paint is not None:
        st = _proud_chest_stole(f"{gid}_stole", core.WAIST + 0.032, core.TOP - 0.072, 0.185, stole_paint, hosts)
        extras.append(st)
        hosts.append(st)
    if sash_paint is not None:
        cs = _proud_crossed_sash(f"{gid}_sash", sash_paint, hosts)
        extras.append(cs)
        hosts.append(cs)
    belt = _proud_belt(f"{gid}_belt", core.WAIST - 0.042, core.WAIST + 0.026, belt_paint, hosts)
    extras.append(belt)
    if stud_paint is not None:
        extras.extend(_gambeson_silver_stud_row(f"{gid}_studs", core.CHEST + 0.026, stud_paint, [coat]))
    if medallion_rim is not None and medallion_jade is not None and medallion_slit is not None:
        z_med = 0.56 * core.TOP + 0.44 * core.WAIST
        extras.extend(_closed_eye_chest_medallion(f"{gid}_med", z_med, 0.030, medallion_rim, medallion_jade, medallion_slit, hosts))
    return [coat, *slvs, *extras]


# ===========================================================================================================
# 3. SHARD A: 14 ALPINE `UTARI-KURAN` (`CIRCUIT E6`) M+F TIERS (`84M + 84F = 168` GARMENTS)
# ===========================================================================================================
def build_utari_kuran_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    a_h, b_h, up_h, bk_h, lf_h, _, _, _, _, _ = head_landmarks_exact()
    a_sym = np.array([0.0, float(a_h[1]), float(a_h[2])], dtype=np.float64)
    b_sym = np.array([0.0, float(b_h[1]), float(b_h[2])], dtype=np.float64)
    fwd_h = -bk_h
    rgt_h = -lf_h

    # --- Core Alpine Utari-Kuran 1K PBR Material Recipes ---
    p_winter_gambeson = P(
        "hyr_winter_white", 0.04, fabric="cloth.quilted.diamond",
        bands=[
            B("top", 0.00, 0.045, "hyr_attush_moreu", "hyr_winter_white", "hyr_moreu_indigo"),
            B("bottom", 0.00, 0.078, "hyr_attush_moreu", "hyr_winter_white", "hyr_moreu_indigo"),
        ],
        panels=[PN(0.00, 1.00, "hyr_winter_gambeson", "hyr_silver_stud", "hyr_winter_white", 0.24)],
    )
    p_winter_Mantle = P(
        "hyr_winter_white", 0.04, fabric="cloth.wool.fulled",
        bands=[
            B("top", 0.00, 0.065, "hyr_utari_sama_band:sutar", "hyr_broom_gold", "hyr_state_black"),
            B("bottom", 0.00, 0.140, "hyr_attush_moreu", "hyr_winter_white", "hyr_moreu_indigo"),
        ],
        panels=[PN(0.24, 0.76, "hyr_sutar_closed_panel:winter_white", "hyr_silver_stud", "hyr_winter_white")],
    )
    p_attush_elm = P(
        "hyr_attush_elm", 0.06, fabric="cloth.bark.cedar",
        bands=[
            B("top", 0.00, 0.040, "solid", "hyr_moreu_indigo"),
            B("bottom", 0.00, 0.095, "hyr_attush_moreu", "hyr_winter_white", "hyr_moreu_indigo"),
        ],
    )
    p_attush_indigo = P(
        "hyr_moreu_indigo", 0.05, fabric="cloth.bark.cedar",
        bands=[
            B("top", 0.00, 0.045, "hyr_utari_sama_band", "hyr_winter_white", "hyr_state_black"),
            B("bottom", 0.00, 0.100, "hyr_attush_moreu", "hyr_winter_white", "hyr_moreu_indigo"),
        ],
        panels=[PN(0.00, 1.00, "hyr_attush_moreu", "hyr_loess_ochre", "hyr_moreu_indigo", 0.22)],
    )
    p_bench_plaid = P(
        "hyr_loess_ochre", 0.05, fabric="cloth.wool.fulled",
        bands=[B("bottom", 0.00, 0.070, "hyr_attush_moreu", "hyr_winter_white", "hyr_moreu_indigo")],
        panels=[PN(0.00, 1.00, "hyr_bench_plaid", "hyr_woad_blue", "hyr_loess_ochre", 0.20)],
    )
    p_sama_stole_white = P(
        "hyr_state_black", 0.03, fabric="cloth.brocade.damask",
        bands=[
            B("top", 0.00, 0.06, "solid", "hyr_silver_stud"),
            B("bottom", 0.00, 0.08, "hyr_utari_sama_band", "hyr_winter_white", "hyr_state_black"),
        ],
        panels=[PN(0.08, 0.92, "hyr_sutar_closed_panel:silver_jade", "hyr_silver_stud", "hyr_state_black")],
    )
    p_sama_stole_mirabilis = P(
        "hyr_porcelain_hv", 0.02, fabric="ceramic.mask.porcelain",
        bands=[
            B("top", 0.00, 0.07, "solid", "hyr_transit_brass"),
            B("bottom", 0.00, 0.12, "hyr_utari_sama_band:mirabilis", "hyr_winter_white", "hyr_state_black"),
        ],
        panels=[PN(0.10, 0.90, "hyr_sutar_closed_panel:winter_white", "hyr_transit_brass", "hyr_porcelain_hv")],
    )
    p_cyber_black = P(
        "hyr_state_black", 0.03, fabric="cloth.brocade.damask",
        bands=[
            B("top", 0.00, 0.05, "hyr_utari_sama_band:veilpass", "hyr_winter_white", "hyr_state_black"),
            B("bottom", 0.00, 0.085, "hyr_cyber_ovoid:b", "hyr_silver_stud", "hyr_state_black"),
        ],
        panels=[PN(0.00, 1.00, "pat_closed_damask", "hyr_celadon_glaze", "hyr_state_black", 0.26)],
    )
    p_cyber_plate = P(
        "hyr_moreu_indigo", 0.04, fabric="armor.ancient.hex_weave",
        bands=[
            B("top", 0.00, 0.055, "hyr_utari_sama_band:veilpass", "hyr_winter_white", "hyr_state_black"),
            B("bottom", 0.00, 0.080, "hyr_attush_moreu", "hyr_silver_stud", "hyr_moreu_indigo"),
        ],
        panels=[PN(0.00, 1.00, "hyr_cyber_ovoid:a", "hyr_moreu_teal", "hyr_moreu_indigo", 0.24)],
    )
    p_silver = P("hyr_silver_stud", 0.03, fabric="metal.paktong.brushed")
    p_pewter = P("hyr_pewter", 0.04, fabric="metal.steel.brushed")
    p_brass = P("hyr_transit_brass", 0.03, fabric="metal.brass")
    p_bronze = P("hyr_boar_bronze", 0.04, fabric="metal.bronze")
    p_gold = P("hyr_broom_gold", 0.03, fabric="metal.gold")
    p_porcelain_hv = P("hyr_porcelain_hv", 0.02, [B("bottom", 0.0, 0.06, "solid", "hyr_celadon_glaze")], fabric="ceramic.mask.porcelain")
    p_celadon_hv = P("hyr_celadon_glaze", 0.02, [B("bottom", 0.0, 0.06, "solid", "hyr_porcelain_hv")], fabric="ceramic.mask.porcelain")
    p_nephrite = P("hyr_nephrite_jade", 0.02, [B("top", 0.0, 0.04, "solid", "hyr_silver_stud")], fabric="stone.ammolite.opalshell")
    p_larch_leather = P("hyr_larch_bark", 0.06, fabric="leather.cuir_bouilli")
    p_dark_leather = P("hyr_larch_dark", 0.05, fabric="leather.polished")
    p_fur_larch = P("hyr_fur_larch", 0.08, fabric="fur.wolf")
    p_snow_fur = P("hyr_snow_cream", 0.07, fabric="fur.caribou")
    p_slit_black = P("hyr_state_black", 0.02, fabric="metal.iron")
    p_plaited_reed = P("hyr_attush_elm", 0.07, fabric="straw.plaited")

    # -------------------------------------------------------------------------------------------------------
    # 1. `yaodong_terrace_farmer` (`loess_benches`, L: `hayrant_millet_garlic_skewer`)
    # -------------------------------------------------------------------------------------------------------
    hb1 = head_rings(f"hyr_{s}_t1_mb", 0.65, 0.73, 0.0045, p_attush_indigo, n=40, rows=5)
    hb1.rigid_joint = "Head"
    p_f1 = _nearest_pt(hb1.P.reshape(-1, 3), a_sym + (b_sym - a_sym) * 0.69 + fwd_h * 0.12)
    kn1 = rosette(f"hyr_{s}_t1_med", p_f1 + fwd_h * 0.0025, fwd_h, rgt_h, 0.015, p_silver, n=8, thick=0.006, rigid_joint="Head")
    items.append(_hyr_compile(f"hyr_{s}_farmer_matampus", "Embroidered Ainu Matampus Headband", "head", [hb1, kn1], covers_hair=False))

    t1 = _short_alpine_tunic(
        f"hyr_{s}_farmer_attus", p_attush_elm, p_attush_indigo, p_bench_plaid, p_attush_indigo,
        shawl_paint=p_winter_gambeson, stud_paint=p_silver,
    )
    items.append(_hyr_compile(f"hyr_{s}_farmer_attus", "Utari-Kuran Elm-Bark Attush & Moreu Farmer Tunic", "torso", t1))
    items.append(_hyr_compile(f"hyr_{s}_farmer_wraps", "Elm-Bark Attush & Leather Harvest Wraps", "gloves", _sealed_gloves(f"hyr_{s}_t1_gl", p_attush_indigo, p_larch_leather)))
    tr1 = _tucked_trousers(f"hyr_{s}_t1_lg", p_winter_gambeson)
    items.append(_hyr_compile(f"hyr_{s}_farmer_leggings", "Quilted Winter-White & Indigo Hos Leggings", "legs", tr1, legged=True))
    items.append(_hyr_compile(f"hyr_{s}_farmer_shoes", "Steamed-Larch & Rawhide Loess-Bench Shoes", "feet", _clean_boots(f"hyr_{s}_t1_ft", p_dark_leather, p_larch_leather, cuff_paint=p_attush_indigo, top=0.31)))

    pad1, pm1 = _dorsal_pad(f"hyr_{s}_t1_bk", p_larch_leather)
    hod1 = _dorsal_cylinder(f"hyr_{s}_t1_hod", pm1, 0.0, 0.0, 0.072, 0.24, p_plaited_reed)
    mil1 = _dorsal_cylinder(f"hyr_{s}_t1_millet", pm1, 0.0, 0.11, 0.064, 0.042, P("hyr_broom_gold", 0.08, fabric="straw.plaited"))
    items.append(_hyr_compile(f"hyr_{s}_farmer_hod", "Steamed-Larch Dustmillet & Wallhemp Dorsal Hod", "back", [pad1, hod1, mil1]))

    # -------------------------------------------------------------------------------------------------------
    # 2. `kep_saltpeter_miner` (`kep_kotan`, R: `msh_hayrant_kep_saltpeter_musket`)
    # -------------------------------------------------------------------------------------------------------
    bw2 = pf.forged_skull_bowl(f"hyr_{s}_t2_bw", p_larch_leather, f_brow=0.63, f_low=-0.09, ease=0.0178, medial_comb=0.0024)
    bw2.paint = p_larch_leather
    br2 = brim(f"hyr_{s}_t2_br", 0.63, 0.040, p_bronze, ease=0.018, rows=4, n=42, droop=0.011)
    p_l2 = _nearest_pt(bw2.P.reshape(-1, 3), a_sym + (b_sym - a_sym) * 0.76 + fwd_h * 0.12)
    lp2 = rosette(f"hyr_{s}_t2_lamp", p_l2 + fwd_h * 0.003, fwd_h, rgt_h, 0.024, p_celadon_hv, n=12, thick=0.013, rigid_joint="Head")
    gl2 = _tag_pbr(rosette(f"hyr_{s}_t2_glow", p_l2 + fwd_h * 0.009, fwd_h, rgt_h, 0.013, p_gold, n=10, thick=0.008, rigid_joint="Head"), emissive="#f4b840", emissive_energy=1.6)
    items.append(_hyr_compile(f"hyr_{s}_miner_helm", "Kep-Kotan Leather & Celadon Lamp-Boss Adit Helm", "head", [bw2, br2, lp2, gl2], covers_hair=True))

    t2 = _short_alpine_tunic(
        f"hyr_{s}_miner_coat", p_winter_gambeson, p_bronze, p_attush_elm, p_dark_leather,
        shawl_paint=p_larch_leather, sash_paint=p_sama_stole_white, stud_paint=p_silver,
    )
    items.append(_hyr_compile(f"hyr_{s}_miner_coat", "Kep-Kotan Studded Winter Gambeson & Powder Bandolier Coat", "torso", t2))
    items.append(_hyr_compile(f"hyr_{s}_miner_mitts", "Bronze-Knuckle Birch-Tar Saltpeter Delver Mitts", "gloves", _sealed_gloves(f"hyr_{s}_t2_gl", p_dark_leather, p_larch_leather, knuckle_paint=p_bronze)))
    items.append(_hyr_compile(f"hyr_{s}_miner_breeches", "Megabreccia-Grey Tarred Adit Breeches", "legs", _tucked_trousers(f"hyr_{s}_t2_lg", P("hyr_slate_char", 0.06, fabric="cloth.oilskin.tarred_seams")), legged=True))
    items.append(_hyr_compile(f"hyr_{s}_miner_boots", "Iron-Shod Kep-Kotan Saltpeter Adit Boots", "feet", _clean_boots(f"hyr_{s}_t2_ft", p_pewter, p_dark_leather, cuff_paint=p_bronze, top=0.35)))

    pad2, pm2 = _dorsal_pad(f"hyr_{s}_t2_bk", p_dark_leather)
    box2 = _dorsal_box(f"hyr_{s}_t2_pan", pm2, 0.0, -0.01, 0.19, 0.22, 0.068, p_larch_leather)
    nit2 = _dorsal_cylinder(f"hyr_{s}_t2_niter", pm2, -0.045, 0.09, 0.036, 0.08, P("hyr_winter_white", 0.03, fabric="ceramic.mask.porcelain"))
    ore2 = _dorsal_cylinder(f"hyr_{s}_t2_ore", pm2, 0.045, 0.09, 0.036, 0.08, p_nephrite)
    items.append(_hyr_compile(f"hyr_{s}_miner_pannier", "Kep-Kotan Saltpeter Crystal & Nephrite Ore Pannier", "back", [pad2, box2, nit2, ore2]))

    # -------------------------------------------------------------------------------------------------------
    # 3. `sheritu_flume_logger` (`sheritu`, R: `msh_hayrant_makiri_sword`)
    # -------------------------------------------------------------------------------------------------------
    bw3 = pf.forged_skull_bowl(f"hyr_{s}_t3_cp", p_larch_leather, f_brow=0.63, f_low=-0.09, ease=0.0178, medial_comb=0.0018)
    bw3.paint = p_larch_leather
    fr3 = crown_band(f"hyr_{s}_t3_fur", p_fur_larch, 0.62, 0.71, ease=0.022, flare=0.005, rows=5, n=42)
    items.append(_hyr_compile(f"hyr_{s}_logger_cap", "Sheritu Fur-Larch & Waxed-Bark Flume Cap", "head", [bw3, fr3], covers_hair=True))

    t3 = _short_alpine_tunic(
        f"hyr_{s}_logger_tunic", p_attush_indigo, p_fur_larch, p_bench_plaid, p_dark_leather,
        shawl_paint=p_attush_elm, stud_paint=p_silver,
    )
    items.append(_hyr_compile(f"hyr_{s}_logger_tunic", "Sheritu Indigo-Moreu Attush Tunic & Elm-Bark Rain-Shawl", "torso", t3))
    items.append(_hyr_compile(f"hyr_{s}_logger_gauntlets", "Pitch-Waxed Larch-Hide Timber-Flume Gauntlets", "gloves", _sealed_gloves(f"hyr_{s}_t3_gl", p_larch_leather, p_dark_leather, ring_paint=p_silver)))
    items.append(_hyr_compile(f"hyr_{s}_logger_leggings", "Oiled Utari-Kuran Bench-Plaid Flume Trousers", "legs", _tucked_trousers(f"hyr_{s}_t3_lg", p_bench_plaid), legged=True))
    items.append(_hyr_compile(
        f"hyr_{s}_logger_crag_boots", "Bronze-Crampon Sheritu Flume & Crag Greave-Boots", "feet",
        pf.forged_greaves_and_sabatons(f"hyr_{s}_t3_ft", p_bronze, trim_paint=p_silver, boot_leather_paint=p_dark_leather, poleyn=False, sabatons=False),
    ))

    pad3, pm3 = _dorsal_pad(f"hyr_{s}_t3_bk", p_larch_leather)
    frm3 = _dorsal_box(f"hyr_{s}_t3_frm", pm3, 0.0, 0.0, 0.18, 0.22, 0.056, p_larch_leather)
    coil3 = rosette(f"hyr_{s}_t3_coil", pm3 + np.array([0.0, 0.062, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.072, p_bronze, n=16, thick=0.020, rigid_joint="Spine2")
    coil3.role = "drape"
    coil3.no_conform = True
    items.append(_hyr_compile(f"hyr_{s}_logger_rig", "Sheritu Bronze Cable-Coil & Log-Dog Dorsal Rig", "back", [pad3, frm3, coil3]))

    # -------------------------------------------------------------------------------------------------------
    # 4. `mirabilis_insulator_glazier` (`mirabilis`, L: `hayrant_buckwheat_beer_kaen_mug`)
    # -------------------------------------------------------------------------------------------------------
    bw4 = pf.forged_skull_bowl(f"hyr_{s}_t4_cp", p_attush_indigo, f_brow=0.63, f_low=-0.09, ease=0.0178, medial_comb=0.0016)
    bw4.paint = p_attush_indigo
    bd4 = crown_band(f"hyr_{s}_t4_bd", p_celadon_hv, 0.62, 0.70, ease=0.021, flare=0.004, rows=5, n=42)
    items.append(_hyr_compile(f"hyr_{s}_glazier_cap", "Mirabilis Celadon-Glazed & Moreu Kiln-Wright Cap", "head", [bw4, bd4], covers_hair=True))

    t4 = _long_alpine_coat(
        f"hyr_{s}_glazier_apron_coat", p_attush_indigo, p_celadon_hv, p_winter_gambeson, p_bronze,
        stole_paint=p_sama_stole_mirabilis, stud_paint=p_silver,
    )
    items.append(_hyr_compile(f"hyr_{s}_glazier_apron_coat", "Mirabilis HV Porcelain-Bib & Indigo-Moreu Glazier Coat", "torso", t4))
    items.append(_hyr_compile(f"hyr_{s}_glazier_mitts", "Mirabilis Kaolin-Quilted & Celadon Muffle Kiln Mitts", "gloves", _sealed_gloves(f"hyr_{s}_t4_gl", p_porcelain_hv, p_winter_gambeson)))
    items.append(_hyr_compile(f"hyr_{s}_glazier_trousers", "Indigo Attush Mirabilis Kiln Trousers", "legs", _tucked_trousers(f"hyr_{s}_t4_lg", p_attush_indigo), legged=True))
    items.append(_hyr_compile(f"hyr_{s}_glazier_boots", "Celadon-Trimmed Ash-Sole Kiln Boots", "feet", _clean_boots(f"hyr_{s}_t4_ft", p_dark_leather, P("hyr_slate_char", 0.05, fabric="leather.cuir_bouilli"), cuff_paint=p_celadon_hv, top=0.33)))

    pad4, pm4 = _dorsal_pad(f"hyr_{s}_t4_bk", p_larch_leather)
    rk4 = _dorsal_box(f"hyr_{s}_t4_rack", pm4, 0.0, -0.02, 0.20, 0.20, 0.052, p_larch_leather)
    ins4 = []
    for k_i, xo in enumerate((-0.062, 0.0, 0.062)):
        pp_i = p_porcelain_hv if k_i != 1 else p_celadon_hv
        ins4.extend(_porcelain_insulator_sheds(f"hyr_{s}_t4_ins{k_i}", pm4 + np.array([xo, 0.036, 0.03]), np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), 0.145, 0.026, pp_i, p_bronze, joint="Spine2", n_sheds=3))
    items.append(_hyr_compile(f"hyr_{s}_glazier_insulator_rack", "Mirabilis 3-Pin HV Porcelain & Celadon Insulator Rack", "back", [pad4, rk4, ins4]))

    # -------------------------------------------------------------------------------------------------------
    # 5. `kuran_horu_burgher` (`kuran_horu`, R: `hayrant_shaved_willow_inau`)
    # -------------------------------------------------------------------------------------------------------
    bw5 = pf.forged_skull_bowl(f"hyr_{s}_t5_cp", p_attush_indigo, f_brow=0.63, f_low=-0.09, ease=0.0180, medial_comb=0.0020)
    bw5.paint = p_attush_indigo
    bd5 = crown_band(f"hyr_{s}_t5_bd", p_sama_stole_white, 0.62, 0.71, ease=0.021, flare=0.004, rows=5, n=42)
    p_f5 = _nearest_pt(bd5.P.reshape(-1, 3), a_sym + (b_sym - a_sym) * 0.67 + fwd_h * 0.12)
    med5 = rosette(f"hyr_{s}_t5_seal", p_f5 + fwd_h * 0.003, fwd_h, rgt_h, 0.018, p_silver, n=8, thick=0.008, rigid_joint="Head")
    items.append(_hyr_compile(f"hyr_{s}_burgher_cap", "Kuran-Horu Utari-Tuka & Moreu Town Factor Cap", "head", [bw5, bd5, med5], covers_hair=True))

    t5 = _long_alpine_coat(
        f"hyr_{s}_burgher_coat", p_attush_indigo, p_silver, p_bench_plaid, p_silver,
        shawl_paint=p_winter_gambeson, medallion_rim=p_silver, medallion_jade=p_nephrite, medallion_slit=p_slit_black, stud_paint=p_silver,
    )
    items.append(_hyr_compile(f"hyr_{s}_burgher_coat", "Kuran-Horu Silver-Studded Winter Shawl & Nephrite Medallion Coat", "torso", t5))
    items.append(_hyr_compile(f"hyr_{s}_burgher_cuffs", "Silver-Applique Indigo Moreu Factor Cuffs", "gloves", _sealed_gloves(f"hyr_{s}_t5_gl", p_attush_indigo, P("hyr_state_black", 0.04, fabric="cloth.silk"), ring_paint=p_silver)))
    items.append(_hyr_compile(f"hyr_{s}_burgher_trousers", "Tailored Kuran-Horu Highland Plaid Trousers", "legs", _tucked_trousers(f"hyr_{s}_t5_lg", p_bench_plaid), legged=True))
    items.append(_hyr_compile(f"hyr_{s}_burgher_boots", "Silver-Piped Kuran-Horu Town Factor Boots", "feet", _clean_boots(f"hyr_{s}_t5_ft", p_dark_leather, p_dark_leather, cuff_paint=p_silver, top=0.34)))

    pad5, pm5 = _dorsal_pad(f"hyr_{s}_t5_bk", p_dark_leather)
    ch5 = _dorsal_box(f"hyr_{s}_t5_chest", pm5, 0.0, -0.01, 0.19, 0.22, 0.066, p_larch_leather)
    jd5 = rosette(f"hyr_{s}_t5_jade", pm5 + np.array([0.0, 0.068, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.038, p_nephrite, n=8, thick=0.011, rigid_joint="Spine2")
    jd5.role = "drape"
    jd5.no_conform = True
    bolt5 = _dorsal_cylinder(f"hyr_{s}_t5_bolt", pm5, 0.0, 0.12, 0.032, 0.18, p_bench_plaid, tilt_x=math.pi * 0.5)
    items.append(_hyr_compile(f"hyr_{s}_burgher_chest", "Nephrite-Inlaid Ledger & Attush Bolt Factor Chest", "back", [pad5, ch5, jd5, bolt5]))

    # -------------------------------------------------------------------------------------------------------
    # 6. `cyber_totem_tuner` (`mirabilis`, R: `msh_hayrant_insulator_staff`)
    # -------------------------------------------------------------------------------------------------------
    bw6 = pf.forged_skull_bowl(f"hyr_{s}_t6_dm", p_cyber_black, f_brow=0.63, f_low=-0.09, ease=0.0185, medial_comb=0.0024)
    bw6.paint = p_cyber_black
    vs6 = _outside_in_closed_eye_visor(f"hyr_{s}_t6", p_silver, p_gold, p_slit_black)
    p_top6 = _nearest_pt(bw6.P.reshape(-1, 3), b_sym + up_h * 0.02)
    fin6 = _porcelain_insulator_sheds(f"hyr_{s}_t6_fin", p_top6, up_h, rgt_h, 0.075, 0.024, p_porcelain_hv, p_gold, joint="Head", n_sheds=2)
    items.append(_hyr_compile(f"hyr_{s}_tuner_mask_crown", "Sutar-Pira Closed-Eye Silver Ancestor Mask & HV Insulator Crown", "head", [bw6, vs6, fin6], covers_hair=True, covers_face=True))

    t6 = _long_alpine_coat(
        f"hyr_{s}_tuner_vestment", p_cyber_black, p_gold, p_attush_indigo, p_gold,
        shawl_paint=p_winter_gambeson, stole_paint=p_sama_stole_white,
        medallion_rim=p_gold, medallion_jade=p_nephrite, medallion_slit=p_slit_black, stud_paint=p_silver,
    )
    items.append(_hyr_compile(f"hyr_{s}_tuner_vestment", "Sutar-Pira Closed-Eye Medallion & Utari-Tuka Cyber-Totem Vestment", "torso", t6))
    items.append(_hyr_compile(f"hyr_{s}_tuner_cuffs", "Silver & Nephrite-Ring Sutar-Pira Ritualist Cuffs", "gloves", _sealed_gloves(f"hyr_{s}_t6_gl", p_cyber_black, p_silver, ring_paint=p_nephrite)))
    items.append(_hyr_compile(f"hyr_{s}_tuner_trousers", "State-Black & Indigo Moreu Ritualist Trousers", "legs", _tucked_trousers(f"hyr_{s}_t6_lg", p_cyber_black), legged=True))
    items.append(_hyr_compile(f"hyr_{s}_tuner_boots", "Porcelain-Boss & Brushed-Silver Ritualist Boots", "feet", _clean_boots(f"hyr_{s}_t6_ft", p_silver, p_dark_leather, cuff_paint=p_porcelain_hv, top=0.35)))

    pad6, pm6 = _dorsal_pad(f"hyr_{s}_t6_bk", p_dark_leather)
    bus6 = _dorsal_box(f"hyr_{s}_t6_bus", pm6, 0.0, 0.0, 0.18, 0.22, 0.058, p_silver)
    ch6_l = _dorsal_cylinder(f"hyr_{s}_t6_chL", pm6, -0.055, -0.02, 0.015, 0.20, p_nephrite)
    ch6_r = _dorsal_cylinder(f"hyr_{s}_t6_chR", pm6, 0.055, -0.02, 0.015, 0.20, p_nephrite)
    ins6_l = _porcelain_insulator_sheds(f"hyr_{s}_t6_inL", pm6 + np.array([-0.068, 0.036, 0.09]), np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), 0.105, 0.022, p_porcelain_hv, p_gold, joint="Spine2", n_sheds=2)
    ins6_r = _porcelain_insulator_sheds(f"hyr_{s}_t6_inR", pm6 + np.array([0.068, 0.036, 0.09]), np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), 0.105, 0.022, p_porcelain_hv, p_gold, joint="Spine2", n_sheds=2)
    items.append(_hyr_compile(f"hyr_{s}_tuner_chime_rig", "Sutar-Pira Nephrite Seismic-Chime & HV Porcelain Insulator Rig", "back", [pad6, bus6, ch6_l, ch6_r, ins6_l, ins6_r]))

    # -------------------------------------------------------------------------------------------------------
    # 7. `yeti_watch_soldier` (`veilpass`, R: `etn_song_repeating_crossbow` — STRICT 0% RED!)
    # -------------------------------------------------------------------------------------------------------
    bw7 = pf.forged_skull_bowl(f"hyr_{s}_t7_hm", p_celadon_hv, f_brow=0.63, f_low=-0.09, ease=0.0185, medial_comb=0.0028)
    fr7 = crown_band(f"hyr_{s}_t7_fur", p_snow_fur, 0.62, 0.70, ease=0.022, flare=0.005, rows=5, n=42)
    vs7 = _outside_in_closed_eye_visor(f"hyr_{s}_t7", p_silver, p_pewter, p_slit_black)
    items.append(_hyr_compile(f"hyr_{s}_soldier_helm", "Closed-Eye Silver-Visor & Snow-Fur Yeti-Watch Helm", "head", [bw7, fr7, vs7], covers_hair=True, covers_face=True))

    c7, ov7 = pf.forged_cuirass(f"hyr_{s}_t7_br", p_winter_gambeson, p_silver, style="lamellar", z_top=core.TOP - 0.012, rivets=True)
    c7.paint = p_winter_gambeson
    slv7 = _tapered_sleeves(f"hyr_{s}_t7_br", p_attush_indigo)
    _pre_expand_trunk_for_sleeves(c7, slv7)
    gorg7 = _proud_shawl(f"hyr_{s}_t7_gorg", 0.114, p_sama_stole_white, [c7], drop=0.082)
    pauld7 = _restore_nonmetal_paint(pf.forged_pauldrons(f"hyr_{s}_t7_pld", p_porcelain_hv, p_silver, lames=3, haute_piece=False), p_porcelain_hv)
    belt7 = _proud_belt(f"hyr_{s}_t7_blt", core.WAIST - 0.038, core.WAIST + 0.025, p_silver, [c7, gorg7])
    studs7 = _gambeson_silver_stud_row(f"hyr_{s}_t7_st", core.CHEST + 0.018, p_silver, [c7])
    items.append(_hyr_compile(
        f"hyr_{s}_soldier_brigandine", "White Winter Quilted Gambeson, Silver-Stud & HV Porcelain Yeti-Watch Brigandine", "torso",
        [c7, slv7, ov7(c7), gorg7, pauld7, belt7, studs7],
    ))
    items.append(_hyr_compile(
        f"hyr_{s}_soldier_bracers", "Brushed-Silver & Celadon-Lacquer Yeti-Watch Vambraces", "gloves",
        _sealed_gloves(f"hyr_{s}_t7_gl", p_winter_gambeson, p_dark_leather) + pf.forged_vambraces(f"hyr_{s}_t7_vb", p_silver, p_pewter, couter=True),
    ))
    tr7 = _tucked_trousers(f"hyr_{s}_t7_lg", p_winter_gambeson, ease=0.012)
    tas7 = pf.forged_tassets(f"hyr_{s}_t7_ts", p_silver, trim_paint=p_pewter, lames=3, ease=0.026)
    items.append(_hyr_compile(f"hyr_{s}_soldier_trousers", "Winter-Quilted & Silver-Tasset Veilpass Auxiliary Breeches", "legs", tr7 + tas7, legged=True))
    items.append(_hyr_compile(
        f"hyr_{s}_soldier_boots", "Brushed-Silver & Celadon Yeti-Watch Snow-Greaves", "feet",
        pf.forged_greaves_and_sabatons(f"hyr_{s}_t7_ft", p_silver, trim_paint=p_pewter, boot_leather_paint=p_dark_leather, poleyn=True, sabatons=False),
    ))

    pad7, pm7 = _dorsal_pad(f"hyr_{s}_t7_bk", p_dark_leather)
    qbox7 = _dorsal_box(f"hyr_{s}_t7_mag", pm7, 0.0, 0.0, 0.16, 0.24, 0.062, p_cyber_black)
    sn_l = _dorsal_cylinder(f"hyr_{s}_t7_snL", pm7, -0.088, 0.0, 0.024, 0.24, p_larch_leather)
    sn_r = _dorsal_cylinder(f"hyr_{s}_t7_snR", pm7, 0.088, 0.0, 0.024, 0.24, p_larch_leather)
    items.append(_hyr_compile(f"hyr_{s}_soldier_quiver_pack", "Repeating-Crossbow Bolt Magazine & Bent-Larch Snowshoe Pack", "back", [pad7, qbox7, sn_l, sn_r]))

    # -------------------------------------------------------------------------------------------------------
    # 8. `censorate_pass_picket` (`veilpass`, R: `msh_hayrant_kep_saltpeter_musket`, L: `etn_closed_eye_hex_shield` — 0% RED!)
    # -------------------------------------------------------------------------------------------------------
    bw8 = pf.forged_skull_bowl(f"hyr_{s}_t8_hm", p_silver, f_brow=0.63, f_low=-0.09, ease=0.0185, medial_comb=0.0032)
    cr8 = crest(f"hyr_{s}_t8_cr", 0.036, p_porcelain_hv, rows=6, cols=16, sweep=0.040, a0=-0.75, a1=1.65, base_ease=0.015, thick=0.010, host_part=bw8)
    vs8 = _outside_in_closed_eye_visor(f"hyr_{s}_t8", p_silver, p_pewter, p_slit_black)
    items.append(_hyr_compile(f"hyr_{s}_picket_helm", "Closed-Eye Silver Ancestor Visor & HV Porcelain-Crest Censorate Helm", "head", [bw8, cr8, vs8], covers_hair=True, covers_face=True))

    t8 = _long_alpine_coat(
        f"hyr_{s}_picket_greatcoat", p_cyber_black, p_silver, p_winter_gambeson, p_silver,
        shawl_paint=p_sama_stole_white, sash_paint=p_winter_gambeson,
        medallion_rim=p_silver, medallion_jade=p_celadon_hv, medallion_slit=p_slit_black, stud_paint=p_silver,
    )
    pauld8 = pf.forged_pauldrons(f"hyr_{s}_t8_pld", p_silver, p_pewter, lames=3, haute_piece=False)
    items.append(_hyr_compile(f"hyr_{s}_picket_greatcoat", "State-Black, Winter-Gambeson & Utari-Tuka Censorate Warden Greatcoat", "torso", [*t8, pauld8]))
    items.append(_hyr_compile(
        f"hyr_{s}_picket_gauntlets", "Brushed-Silver Censorate Veilpass Plate Gauntlets", "gloves",
        pf.forged_plate_gauntlets(f"hyr_{s}_t8_gl", p_silver, p_pewter, finger_paint=p_dark_leather, couter=True),
    ))
    items.append(_hyr_compile(f"hyr_{s}_picket_breeches", "State-Slate & Winter-Quilted Censorate Patrol Breeches", "legs", _tucked_trousers(f"hyr_{s}_t8_lg", P("hyr_slate_char", 0.04, fabric="cloth.wool.fulled")), legged=True))
    items.append(_hyr_compile(
        f"hyr_{s}_picket_boots", "Silver-Greaved Censorate Veilpass Warden Boots", "feet",
        pf.forged_greaves_and_sabatons(f"hyr_{s}_t8_ft", p_silver, trim_paint=p_pewter, boot_leather_paint=p_dark_leather, poleyn=True, sabatons=True),
    ))

    pad8, pm8 = _dorsal_pad(f"hyr_{s}_t8_bk", p_dark_leather)
    py8 = _dorsal_box(f"hyr_{s}_t8_box", pm8, 0.0, -0.01, 0.18, 0.22, 0.062, p_cyber_black)
    ins8 = _porcelain_insulator_sheds(f"hyr_{s}_t8_ins", pm8 + np.array([0.0, 0.036, 0.09]), np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), 0.125, 0.026, p_porcelain_hv, p_silver, joint="Spine2", n_sheds=3)
    items.append(_hyr_compile(f"hyr_{s}_picket_pylon", "Censorate HV Porcelain Telemetry-Insulator Dorsal Pylon", "back", [pad8, py8, ins8]))

    # -------------------------------------------------------------------------------------------------------
    # 9. `kuran_legation_elder` (`kuran_horu`, R: `msh_hayrant_insulator_staff`, L: `hayrant_shaved_willow_inau`)
    # -------------------------------------------------------------------------------------------------------
    bw9 = pf.forged_skull_bowl(f"hyr_{s}_t9_cp", p_celadon_hv, f_brow=0.63, f_low=-0.09, ease=0.0182, medial_comb=0.0022)
    bd9 = crown_band(f"hyr_{s}_t9_bd", p_gold, 0.62, 0.72, ease=0.021, flare=0.005, rows=5, n=42)
    p_br9 = _nearest_pt(bd9.P.reshape(-1, 3), a_sym + (b_sym - a_sym) * 0.68 + fwd_h * 0.12)
    anc9 = rosette(f"hyr_{s}_t9_anc", p_br9 + fwd_h * 0.004, fwd_h, rgt_h, 0.024, p_gold, n=8, thick=0.009, rigid_joint="Head")
    slit9 = tube(f"hyr_{s}_t9_slit", [p_br9 + fwd_h * 0.010 - rgt_h * 0.013, p_br9 + fwd_h * 0.010 + rgt_h * 0.013], 0.0026, p_slit_black, n=6, rigid_joint="Head")
    kaen9 = []
    for i_k, ang_k in enumerate((-0.40, -0.20, 0.0, 0.20, 0.40)):
        d_k = fwd_h * math.cos(ang_k) + rgt_h * math.sin(ang_k)
        pk0 = _nearest_pt(bd9.P[-1], a_sym + (b_sym - a_sym) * 0.72 + d_k * 0.12)
        hk = 0.062 * (1.0 - 0.16 * abs(i_k - 2))
        kaen9.append(tube(f"hyr_{s}_t9_kn{i_k}", [pk0 - up_h * 0.005, pk0 + up_h * (0.5 * hk) + d_k * 0.006, pk0 + up_h * hk + d_k * 0.012], 0.0078, p_celadon_hv, n=8, rigid_joint="Head"))
    items.append(_hyr_compile(f"hyr_{s}_elder_crown", "Closed-Eye Ancestor & Celadon Kaen-Doki Legation Crown", "head", [bw9, bd9, anc9, slit9, kaen9], covers_hair=True))

    t9 = _long_alpine_coat(
        f"hyr_{s}_elder_robe", p_attush_indigo, p_gold, p_winter_gambeson, p_gold,
        stole_paint=p_sama_stole_white, medallion_rim=p_gold, medallion_jade=p_nephrite, medallion_slit=p_slit_black, stud_paint=p_silver,
    )
    items.append(_hyr_compile(f"hyr_{s}_elder_robe", "Kuran-Horu Utari-Tuka & Nephrite Legation Assessor Robe", "torso", t9))
    items.append(_hyr_compile(f"hyr_{s}_elder_cuffs", "Gilded Moreu & Nephrite-Ring Legation Cuffs", "gloves", _sealed_gloves(f"hyr_{s}_t9_gl", p_attush_indigo, P("hyr_state_black", 0.03, fabric="cloth.silk"), ring_paint=p_gold)))
    items.append(_hyr_compile(f"hyr_{s}_elder_trousers", "Indigo Silk & Moreu Assessor Court Trousers", "legs", _tucked_trousers(f"hyr_{s}_t9_lg", P("hyr_moreu_indigo", 0.03, fabric="cloth.silk")), legged=True))
    items.append(_hyr_compile(f"hyr_{s}_elder_boots", "Gilded Celadon & Brushed-Silver Legation Boots", "feet", _clean_boots(f"hyr_{s}_t9_ft", p_gold, p_dark_leather, cuff_paint=p_celadon_hv, top=0.34)))
    items.append(_hyr_compile(f"hyr_{s}_elder_mantle", "Moreu-Bordered Winter-White & Celadon Legation Mantle", "back", [_monotonic_alpine_cape(f"hyr_{s}_t9_mn", p_winter_Mantle)]))

    # -------------------------------------------------------------------------------------------------------
    # 10. `pc_veilpass_fence` (`0.0`, `veilpass`, L: `msh_hayrant_larch_bow`)
    # -------------------------------------------------------------------------------------------------------
    bw10 = pf.forged_skull_bowl(f"hyr_{s}_t10_hd", p_attush_indigo, f_brow=0.63, f_low=-0.09, ease=0.0185, medial_comb=0.0020)
    bw10.paint = p_attush_indigo
    vs10 = crown_band(f"hyr_{s}_t10_vs", p_silver, 0.65, 0.80, ease=0.022, flare=0.006, rows=5, n=42)
    p_v10 = _nearest_pt(vs10.P.reshape(-1, 3), a_sym + (b_sym - a_sym) * 0.72 + fwd_h * 0.13)
    sl10 = tube(f"hyr_{s}_t10_sl", [p_v10 + fwd_h * 0.004 - rgt_h * 0.028, p_v10 + fwd_h * 0.005, p_v10 + fwd_h * 0.004 + rgt_h * 0.028], 0.0034, p_slit_black, n=6, rigid_joint="Head")
    items.append(_hyr_compile(f"hyr_{s}_pc_fence_hood", "Pushed-Up Closed-Eye Silver Visor & Moreu Runner Hood", "head", [bw10, vs10, sl10], covers_hair=True))

    t10 = _long_alpine_coat(
        f"hyr_{s}_pc_fence_coat", p_winter_gambeson, p_silver, p_attush_indigo, p_bronze,
        shawl_paint=p_attush_elm, sash_paint=p_bench_plaid,
        medallion_rim=p_silver, medallion_jade=p_nephrite, medallion_slit=p_slit_black, stud_paint=p_silver,
    )
    items.append(_hyr_compile(f"hyr_{s}_pc_fence_coat", "Reversible Winter-Gambeson & Attush Veilpass Runner Coat", "torso", t10))
    items.append(_hyr_compile(f"hyr_{s}_pc_fence_bracers", "Silver-Studded Attush & Bronze Archer Bracers", "gloves", _sealed_gloves(f"hyr_{s}_t10_gl", p_attush_indigo, p_dark_leather, knuckle_paint=p_bronze)))
    items.append(_hyr_compile(f"hyr_{s}_pc_fence_breeches", "Bench-Plaid & Tarred-Knee Veilpass Runner Breeches", "legs", _tucked_trousers(f"hyr_{s}_t10_lg", p_bench_plaid), legged=True))
    items.append(_hyr_compile(f"hyr_{s}_pc_fence_boots", "Snow-Fur Cuffed Veilpass Crag-Runner Boots", "feet", _clean_boots(f"hyr_{s}_t10_ft", p_dark_leather, p_larch_leather, cuff_paint=p_snow_fur, top=0.35)))

    pad10, pm10 = _dorsal_pad(f"hyr_{s}_t10_bk", p_dark_leather)
    pk10 = _dorsal_box(f"hyr_{s}_t10_pack", pm10, -0.015, 0.0, 0.17, 0.23, 0.062, p_larch_leather)
    qv10 = _dorsal_cylinder(f"hyr_{s}_t10_quiv", pm10, 0.068, 0.01, 0.034, 0.27, p_attush_indigo, tilt_x=0.16)
    items.append(_hyr_compile(f"hyr_{s}_pc_fence_pack", "Contraband Nephrite-Cache & Larch-Arrow Runner Pack", "back", [pad10, pk10, qv10]))

    # -------------------------------------------------------------------------------------------------------
    # 11. `hayrant_yeti_cyber_warden` (`veilpass`, `hyn_{s}_cyber_*` quality-passed — STRICT 0% RED!)
    # -------------------------------------------------------------------------------------------------------
    g_h11 = f"hyn_{s}_cyber_yeti_helm"
    bw11 = pf.forged_skull_bowl(f"{g_h11}_bw", p_silver, f_brow=0.63, f_low=-0.09, ease=0.0185, medial_comb=0.0030)
    cr11 = crest(f"{g_h11}_cr", 0.036, p_celadon_hv, rows=6, cols=16, sweep=0.042, a0=-0.75, a1=1.65, base_ease=0.015, thick=0.010, host_part=bw11)
    vs11 = _outside_in_closed_eye_visor(g_h11, p_silver, p_bronze, p_slit_black)
    items.append(_hyr_compile(g_h11, "Hayrant Closed-Eye Silver & Celadon-Insulator Cyber-Warden Helm", "head", [bw11, cr11, vs11], covers_hair=True, covers_face=True))

    g_t11 = f"hyn_{s}_cyber_formline_cuirass"
    c11, ov11 = pf.forged_cuirass(g_t11, p_cyber_plate, p_silver, style="ancient_hex", z_top=core.TOP - 0.012, plackart=True, rivets=True)
    _tag_pbr(c11, pattern="eternian/circuit-maze", pat_albedo_mix=0.22)
    slv11 = _tapered_sleeves(g_t11, p_winter_gambeson)
    _pre_expand_trunk_for_sleeves(c11, slv11)
    gorg11 = _proud_shawl(f"{g_t11}_gorg", 0.116, p_sama_stole_white, [c11], drop=0.084)
    pauld11 = _restore_nonmetal_paint(pf.forged_pauldrons(f"{g_t11}_pld", p_celadon_hv, p_silver, lames=4, haute_piece=False, besagew=True), p_celadon_hv)
    belt11 = _proud_belt(f"{g_t11}_blt", core.WAIST - 0.036, core.WAIST + 0.025, p_silver, [c11, gorg11], clearance=0.014)
    med11 = _closed_eye_chest_medallion(f"{g_t11}_med", core.CHEST + 0.016, 0.028, p_silver, p_nephrite, p_slit_black, [c11, gorg11])
    items.append(_hyr_compile(g_t11, "Hayrant Cyber-Formline, Winter-Gambeson & HV Celadon-Pauldron Cuirass", "torso", [c11, slv11, ov11(c11), gorg11, pauld11, belt11, med11]))

    g_gl11 = f"hyn_{s}_cyber_makiri_vambraces"
    items.append(_hyr_compile(g_gl11, "Hayrant Brushed-Silver & Moreu Cyber-Warden Vambraces", "gloves", _sealed_gloves(g_gl11, p_winter_gambeson, p_dark_leather) + pf.forged_vambraces(f"{g_gl11}_vb", p_silver, p_bronze, couter=True)))

    g_lg11 = f"hyn_{s}_cyber_tassets"
    tr11 = _tucked_trousers(g_lg11, p_winter_gambeson, ease=0.012)
    tas11 = pf.forged_tassets(g_lg11, p_cyber_plate, trim_paint=p_silver, lames=4, ease=0.028)
    _tag_pbr(tas11, pattern="eternian/circuit-maze", pat_albedo_mix=0.22)
    items.append(_hyr_compile(g_lg11, "Hayrant Cyber-Formline Tassets & Winter-Gambeson Breeches", "legs", tr11 + tas11, legged=True))

    g_ft11 = f"hyn_{s}_cyber_crag_greaves"
    items.append(_hyr_compile(g_ft11, "Hayrant Brushed-Silver & Winged-Bronze Veilpass Snow-Greaves", "feet", pf.forged_greaves_and_sabatons(g_ft11, p_silver, trim_paint=p_bronze, boot_leather_paint=p_dark_leather, poleyn=True, sabatons=True)))

    g_bk11 = f"hyn_{s}_cyber_insulator_rig"
    pad11, pm11 = _dorsal_pad(g_bk11, p_dark_leather, size=(0.19, 0.042, 0.24))
    pylon11 = _dorsal_box(f"{g_bk11}_box", pm11, 0.0, -0.01, 0.18, 0.22, 0.062, p_cyber_plate)
    _tag_pbr(pylon11, pattern="eternian/circuit-maze", pat_albedo_mix=0.22)
    in11_l = _porcelain_insulator_sheds(f"{g_bk11}_inL", pm11 + np.array([-0.068, 0.036, 0.08]), np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), 0.125, 0.024, p_celadon_hv, p_silver, joint="Spine2", n_sheds=3)
    in11_r = _porcelain_insulator_sheds(f"{g_bk11}_inR", pm11 + np.array([0.068, 0.036, 0.08]), np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), 0.125, 0.024, p_celadon_hv, p_silver, joint="Spine2", n_sheds=3)
    items.append(_hyr_compile(g_bk11, "Hayrant HV Celadon Pin-Insulator & Cyber-Formline Pack", "back", [pad11, pylon11, in11_l, in11_r]))

    # -------------------------------------------------------------------------------------------------------
    # 12. NET-NEW `mirabilis_clock_observer` (`mirabilis`, R: `etn_clock_escapement_rod`)
    #     Brass transit-loupe hood & HV porcelain stole!
    # -------------------------------------------------------------------------------------------------------
    bw12 = pf.forged_skull_bowl(f"hyr_{s}_obs_hood_bw", p_winter_gambeson, f_brow=0.63, f_low=-0.09, ease=0.0185, medial_comb=0.0020)
    bw12.paint = p_winter_gambeson
    bd12 = crown_band(f"hyr_{s}_obs_arc", p_brass, 0.62, 0.72, ease=0.022, flare=0.005, rows=5, n=42)
    p_loupe = _nearest_pt(bd12.P.reshape(-1, 3), a_sym + (b_sym - a_sym) * 0.68 + rgt_h * 0.042 + fwd_h * 0.12)
    loupe_ring = rosette(f"hyr_{s}_obs_loupe_b", p_loupe + fwd_h * 0.005, fwd_h, rgt_h, 0.022, p_brass, n=12, thick=0.013, rigid_joint="Head")
    loupe_lens = rosette(f"hyr_{s}_obs_loupe_g", p_loupe + fwd_h * 0.011, fwd_h, rgt_h, 0.013, p_celadon_hv, n=10, thick=0.007, rigid_joint="Head")
    p_zen = _nearest_pt(bw12.P.reshape(-1, 3), b_sym + up_h * 0.015)
    zen_arc = rosette(f"hyr_{s}_obs_vernier", p_zen + up_h * 0.010, rgt_h, fwd_h, 0.030, p_brass, n=14, thick=0.007, rigid_joint="Head")
    items.append(_hyr_compile(f"hyr_{s}_observer_hood", "Mirabilis Brass Transit-Loupe & Winter-Quilted Observatory Hood", "head", [bw12, bd12, loupe_ring, loupe_lens, zen_arc], covers_hair=True))

    t12 = _long_alpine_coat(
        f"hyr_{s}_observer_coat", p_winter_gambeson, p_brass, p_attush_indigo, p_brass,
        shawl_paint=p_porcelain_hv, stole_paint=p_sama_stole_mirabilis,
        medallion_rim=p_brass, medallion_jade=p_celadon_hv, medallion_slit=p_slit_black, stud_paint=p_silver,
    )
    items.append(_hyr_compile(f"hyr_{s}_observer_coat", "Mirabilis HV Porcelain Stole & Studded Winter Clock-Observer Coat", "torso", t12))
    items.append(_hyr_compile(f"hyr_{s}_observer_bracers", "Mirabilis Brass Vernier-Scale & Porcelain-Cuff Observer Gloves", "gloves", _sealed_gloves(f"hyr_{s}_t12_gl", p_porcelain_hv, p_dark_leather, ring_paint=p_brass)))
    items.append(_hyr_compile(f"hyr_{s}_observer_trousers", "Indigo-Moreu & Winter-Quilted Observatory Trousers", "legs", _tucked_trousers(f"hyr_{s}_t12_lg", p_attush_indigo), legged=True))
    items.append(_hyr_compile(f"hyr_{s}_observer_boots", "Brass-Cleated Mirabilis Observatory Snow-Boots", "feet", _clean_boots(f"hyr_{s}_t12_ft", p_brass, p_dark_leather, cuff_paint=p_porcelain_hv, top=0.35)))

    pad12, pm12 = _dorsal_pad(f"hyr_{s}_t12_bk", p_dark_leather)
    chr12 = _dorsal_box(f"hyr_{s}_t12_case", pm12, 0.0, -0.01, 0.18, 0.22, 0.058, p_porcelain_hv)
    ring12 = rosette(f"hyr_{s}_t12_dial", pm12 + np.array([0.0, 0.064, 0.01]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.064, p_brass, n=16, thick=0.014, rigid_joint="Spine2")
    ring12.role = "drape"
    ring12.no_conform = True
    ins12 = _porcelain_insulator_sheds(f"hyr_{s}_t12_ins", pm12 + np.array([0.062, 0.035, 0.09]), np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), 0.110, 0.022, p_celadon_hv, p_brass, joint="Spine2", n_sheds=2)
    items.append(_hyr_compile(f"hyr_{s}_observer_transit_pack", "Mirabilis Brass Meridian-Circle & HV Insulator Horology Pack", "back", [pad12, chr12, ring12, ins12]))

    # -------------------------------------------------------------------------------------------------------
    # 13. NET-NEW `ukor_tera_jade_carrier` (`sheritu`, R: `msh_hayrant_makiri_sword`)
    #     Nephrite-chime pack-frame & fur-larch snow-cape!
    # -------------------------------------------------------------------------------------------------------
    bw13 = pf.forged_skull_bowl(f"hyr_{s}_car_cap", p_attush_elm, f_brow=0.63, f_low=-0.09, ease=0.0182, medial_comb=0.0018)
    bw13.paint = p_attush_elm
    fr13 = crown_band(f"hyr_{s}_car_fur", p_fur_larch, 0.62, 0.72, ease=0.022, flare=0.006, rows=5, n=42)
    p_f13 = _nearest_pt(fr13.P.reshape(-1, 3), a_sym + (b_sym - a_sym) * 0.67 + fwd_h * 0.12)
    jd13 = rosette(f"hyr_{s}_car_jade", p_f13 + fwd_h * 0.004, fwd_h, rgt_h, 0.018, p_nephrite, n=8, thick=0.008, rigid_joint="Head")
    items.append(_hyr_compile(f"hyr_{s}_carrier_cap", "Ukor-Tera Fur-Larch & Nephrite-Boss Trail Cap", "head", [bw13, fr13, jd13], covers_hair=True))

    t13 = _short_alpine_tunic(
        f"hyr_{s}_carrier_tunic", p_winter_gambeson, p_nephrite, p_attush_elm, p_larch_leather,
        shawl_paint=p_fur_larch, sash_paint=p_attush_indigo, stud_paint=p_silver,
    )
    items.append(_hyr_compile(f"hyr_{s}_carrier_tunic", "Ukor-Tera Fur-Larch Snow-Capelet & Studded Winter Gambeson Jerkin", "torso", t13))
    items.append(_hyr_compile(f"hyr_{s}_carrier_mitts", "Sheritu Fur-Larch & Silver-Ring Jade-Hauler Mitts", "gloves", _sealed_gloves(f"hyr_{s}_t13_gl", p_fur_larch, p_larch_leather, ring_paint=p_silver)))
    items.append(_hyr_compile(f"hyr_{s}_carrier_leggings", "Elm-Bark Attush & Indigo-Teal-Ochre Moreu Snow-Leggings", "legs", _tucked_trousers(f"hyr_{s}_t13_lg", p_attush_elm), legged=True))
    items.append(_hyr_compile(f"hyr_{s}_carrier_boots", "Fur-Larch Cuffed & Silver-Buckled Trail Crampon Boots", "feet", _clean_boots(f"hyr_{s}_t13_ft", p_bronze, p_larch_leather, cuff_paint=p_fur_larch, top=0.36)))

    pad13, pm13 = _dorsal_pad(f"hyr_{s}_t13_bk", p_fur_larch, size=(0.20, 0.044, 0.25))
    frm13 = _dorsal_box(f"hyr_{s}_t13_aframe", pm13, 0.0, -0.01, 0.20, 0.25, 0.056, p_larch_leather)
    chimes13 = [
        _dorsal_cylinder(f"hyr_{s}_t13_jade{k_j}", pm13, xo_j, 0.02, 0.019, 0.22, p_nephrite)
        for k_j, xo_j in enumerate((-0.062, 0.0, 0.062))
    ]
    bar13 = _dorsal_cylinder(f"hyr_{s}_t13_crossbar", pm13, 0.0, 0.13, 0.016, 0.21, p_silver, tilt_x=math.pi * 0.5)
    items.append(_hyr_compile(f"hyr_{s}_carrier_jade_pack", "Ukor-Tera Sawn Emerald-Nephrite Chime Frame & Fur-Larch Pack", "back", [pad13, frm13, chimes13, bar13]))

    # -------------------------------------------------------------------------------------------------------
    # 14. NAMED HERO `hero_utari_elder_of_kuran_horu` (`0.0`, `kuran_horu`, R: `msh_hayrant_insulator_staff`, L: `hayrant_shaved_willow_inau`)
    #     Grand Sutar-Pira closed-eye silver-and-nephrite crown + moreu-embroidered white winter mantle!
    # -------------------------------------------------------------------------------------------------------
    bw14 = pf.forged_skull_bowl(f"hyr_{s}_hero_cr_bw", p_silver, f_brow=0.63, f_low=-0.09, ease=0.0185, medial_comb=0.0026)
    bd14 = crown_band(f"hyr_{s}_hero_cr_bd", p_nephrite, 0.62, 0.73, ease=0.022, flare=0.006, rows=5, n=42)
    p_br14 = _nearest_pt(bd14.P.reshape(-1, 3), a_sym + (b_sym - a_sym) * 0.69 + fwd_h * 0.125)
    med14_o = rosette(f"hyr_{s}_hero_cr_oct", p_br14 + fwd_h * 0.004, fwd_h, rgt_h, 0.028, p_silver, n=8, thick=0.010, rigid_joint="Head")
    med14_j = rosette(f"hyr_{s}_hero_cr_jd", p_br14 + fwd_h * 0.009, fwd_h, rgt_h, 0.019, p_nephrite, n=8, thick=0.008, rigid_joint="Head")
    sl14 = tube(f"hyr_{s}_hero_cr_slit", [p_br14 + fwd_h * 0.014 - rgt_h * 0.016, p_br14 + fwd_h * 0.015, p_br14 + fwd_h * 0.014 + rgt_h * 0.016], 0.0030, p_slit_black, n=6, rigid_joint="Head")
    spires14 = []
    for i_k, ang_k in enumerate((-0.46, -0.23, 0.0, 0.23, 0.46)):
        d_k = fwd_h * math.cos(ang_k) + rgt_h * math.sin(ang_k)
        pk0 = _nearest_pt(bd14.P[-1], a_sym + (b_sym - a_sym) * 0.73 + d_k * 0.12)
        hk = 0.076 * (1.0 - 0.14 * abs(i_k - 2))
        mat_sp = p_nephrite if (i_k % 2 == 1) else p_silver
        spires14.append(tube(f"hyr_{s}_hero_sp{i_k}", [pk0 - up_h * 0.006, pk0 + up_h * (0.5 * hk) + d_k * 0.008, pk0 + up_h * hk + d_k * 0.015], 0.0085, mat_sp, n=8, rigid_joint="Head"))
    items.append(_hyr_compile(f"hyr_{s}_hero_utari_crown", "Grand Sutar-Pira Closed-Eye Silver & Emerald-Nephrite Crown", "head", [bw14, bd14, med14_o, med14_j, sl14, spires14], covers_hair=True))

    t14 = _long_alpine_coat(
        f"hyr_{s}_hero_utari_robe", p_winter_gambeson, p_silver, p_attush_indigo, p_silver,
        stole_paint=p_sama_stole_white,
        medallion_rim=p_silver, medallion_jade=p_nephrite, medallion_slit=p_slit_black, stud_paint=p_silver,
    )
    items.append(_hyr_compile(f"hyr_{s}_hero_utari_robe", "Utari-Kuran Studded Winter-White, Moreu & Sutar-Pira Elder Robe", "torso", t14))
    items.append(_hyr_compile(f"hyr_{s}_hero_utari_cuffs", "Brushed-Silver, Moreu & Emerald-Nephrite Elder Cuffs", "gloves", _sealed_gloves(f"hyr_{s}_t14_gl", p_attush_indigo, p_winter_gambeson, ring_paint=p_nephrite)))
    items.append(_hyr_compile(f"hyr_{s}_hero_utari_trousers", "Indigo-Teal-Ochre Moreu & Winter-Wool Sovereign Trousers", "legs", _tucked_trousers(f"hyr_{s}_t14_lg", p_attush_indigo), legged=True))
    items.append(_hyr_compile(f"hyr_{s}_hero_utari_boots", "Brushed-Silver & Nephrite-Inlaid Kuran-Horu Elder Boots", "feet", _clean_boots(f"hyr_{s}_t14_ft", p_silver, p_dark_leather, cuff_paint=p_nephrite, top=0.35)))
    items.append(_hyr_compile(f"hyr_{s}_hero_utari_mantle", "Moreu-Embroidered White Winter & Closed-Eye Sutar-Pira Mantle", "back", [_monotonic_alpine_cape(f"hyr_{s}_t14_mn", p_winter_Mantle, z_bot_off=-0.08)]))

    return items


# ===========================================================================================================
# 4. SHARD B: 5 QUALITY-PASSED `KURUNEVA SUUDME` RIVER-COURT TIERS (`30M + 30F = 60` GARMENTS)
# ===========================================================================================================
def build_kuruneva_suudme_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []

    p_suud_royal = P(
        "hyn_suud_emerald", 0.04, fabric="armor.lamellar.urushi",
        bands=[
            B("top", 0.00, 0.055, "kur_suud_star_frieze", "hyn_celadon_star", "hyn_suud_emerald"),
            B("bottom", 0.00, 0.075, "kur_suud_star_frieze", "hyn_celadon_star", "hyn_suud_emerald"),
        ],
        panels=[PN(0.28, 0.72, "kur_suud_sun_pagoda_lotus", "hyn_temple_gold", "hyn_suud_emerald")],
    )
    p_suud_emerald = P(
        "hyn_suud_emerald", 0.04, fabric="armor.lamellar.urushi",
        bands=[B("bottom", 0.00, 0.055, "kur_suud_star_frieze", "hyn_celadon_star", "hyn_suud_emerald")],
    )
    p_suud_basketry = P(
        "hyn_rattan_emerald", 0.08, fabric="straw.reed.plaited",
        bands=[B("bottom", 0.00, 0.065, "kur_suud_emerald_basketry", "hyn_rattan_gold", "hyn_rattan_emerald")],
    )
    p_rattan_gold = P("hyn_rattan_gold", 0.07, fabric="straw.plaited")
    p_gold = P("hyn_temple_gold", 0.03, fabric="metal.gold")
    p_brass = P("hyn_sun_brass", 0.04, fabric="metal.brass")
    p_steel = P("hyn_steel_boss", 0.03, fabric="metal.steel")
    p_river_silk = P(
        "hyn_suud_deep", 0.06, fabric="cloth.brocade.damask",
        bands=[B("bottom", 0.00, 0.065, "pat_cloud_lotus", "hyn_temple_gold", "hyn_suud_emerald")],
    )
    p_leather = P("hyn_mahogany_rear", 0.06, fabric="leather.polished")

    # 1. `kur_suud_lotus_dha_captain`
    g_h1 = f"hyn_{s}_suud_lotus_kabuto"
    h1_parts = pf.forged_galea(g_h1, p_suud_emerald, p_gold, crest_paint=p_gold, transverse=False, cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    _, fwd1, rgt1, up1, _, _, _, _ = pf._skull_basis()
    p_fr1 = h1_parts[0].P[3, h1_parts[0].P.shape[1] // 4].copy() + fwd1 * 0.005 + up1 * 0.010
    h1_parts.extend(_lotus_umbo_rosette(f"{g_h1}_lotus", p_fr1, fwd1, rgt1, 0.026, p_gold, p_steel, joint="Head"))
    items.append(_hyr_compile(g_h1, "Kuruneva Suudme Gilded-Lotus Emerald Kabuto", "head", h1_parts, covers_hair=True))

    g_t1 = f"hyn_{s}_suud_lotus_cuirass"
    c1, ov_fn1 = pf.forged_cuirass(g_t1, p_suud_royal, p_gold, style="lamellar", z_top=core.TOP - 0.012)
    slv1 = _tapered_sleeves(g_t1, p_river_silk)
    _tag_pbr(slv1, pattern="highlands/frieze-cloud-lotus", pat_albedo_mix=0.38)
    _pre_expand_trunk_for_sleeves(c1, slv1)
    gorg1 = pf.forged_gorget(f"{g_t1}_gorget", p_gold, p_suud_emerald, [c1])
    pauld1 = pf.forged_pauldrons(f"{g_t1}_lotus_sode", p_gold, p_suud_emerald, lames=4, haute_piece=False, besagew=True)
    belt1 = _proud_belt(f"{g_t1}_obi", core.WAIST + 0.025, core.WAIST - 0.035, p_gold, [c1])
    lotus1 = _chest_lotus_umbo(f"{g_t1}_umbo", core.CHEST + 0.014, 0.028, p_gold, p_steel, [c1])
    items.append(_hyr_compile(g_t1, "Kuruneva Suudme Lotus-Calyx & Emerald-Urushi Cuirass", "torso", [c1, slv1, ov_fn1(c1), gorg1, pauld1, belt1, lotus1]))
    items.append(_hyr_compile(f"hyn_{s}_suud_lotus_gauntlets", "Kuruneva Suudme Floral-Star Emerald & Gold Gauntlets", "gloves", pf.forged_plate_gauntlets(f"hyn_{s}_suud_lotus_gauntlets", p_suud_emerald, p_gold, finger_paint=p_leather, couter=True)))
    items.append(_hyr_compile(f"hyn_{s}_suud_lotus_kusazuri", "Kuruneva Suudme Gilded-Lotus Kusazuri & Tassets", "legs", pf.forged_pteruges_skirt(f"hyn_{s}_suud_lotus_kusazuri", p_suud_emerald, p_river_silk, metal_trim_paint=p_gold, n_straps=16, with_tassets=True, tasset_paint=p_gold), legged=True))
    items.append(_hyr_compile(f"hyn_{s}_suud_lotus_greaves", "Kuruneva Suudme Steel-Boss Emerald Greaves & Boots", "feet", pf.forged_greaves_and_sabatons(f"hyn_{s}_suud_lotus_greaves", p_suud_emerald, trim_paint=p_gold, boot_leather_paint=p_leather, poleyn=True, sabatons=False)))

    g_bk1 = f"hyn_{s}_suud_lotus_standard_pack"
    pad1, pm1 = _dorsal_pad(g_bk1, p_leather)
    box1 = _dorsal_box(f"{g_bk1}_reliquary", pm1, 0.0, 0.0, 0.16, 0.24, 0.068, p_suud_royal)
    lt_b1 = _lotus_umbo_rosette(f"{g_bk1}_lotus", pm1 + np.array([0.0, 0.070, 0.02]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.032, p_gold, p_steel, joint="Spine2", role="drape")
    items.append(_hyr_compile(g_bk1, "Kuruneva Suudme Lotus-Umbo River-Court Standard Case", "back", [pad1, box1, lt_b1]))

    # 2. `kur_suud_sunburst_longswordsman`
    g_h2 = f"hyn_{s}_suud_sunburst_helm"
    h2_parts = pf.forged_galea(g_h2, p_suud_emerald, p_gold, visor_style="praetorian_mask", visor_paint=p_gold, cheek_guards=False, neck_guard=True, brow_peak=False, crest_paint=p_gold, transverse=True, brow_f=0.63)
    items.append(_hyr_compile(g_h2, "Kuruneva Suudme Solar-Mask & Gold-Crest Court Helm", "head", h2_parts, covers_hair=True, covers_face=True))

    g_t2 = f"hyn_{s}_suud_sunburst_plate"
    c2, ov_fn2 = pf.forged_cuirass(g_t2, p_suud_royal, p_gold, style="talia_plate", z_top=core.TOP - 0.012, plackart=True, rivets=True)
    slv2 = _tapered_sleeves(g_t2, p_river_silk)
    _tag_pbr(slv2, pattern="highlands/crane-floral", pat_albedo_mix=0.40)
    _pre_expand_trunk_for_sleeves(c2, slv2)
    gorg2 = pf.forged_gorget(f"{g_t2}_gorget", p_suud_emerald, p_gold, [c2])
    pauld2 = pf.forged_pauldrons(f"{g_t2}_pauld", p_suud_emerald, p_gold, lames=4, haute_piece=False, besagew=True)
    belt2 = _proud_belt(f"{g_t2}_belt", core.WAIST + 0.025, core.WAIST - 0.035, p_gold, [c2], clearance=0.0145)
    items.append(_hyr_compile(g_t2, "Kuruneva Suudme 16-Ray Rising-Sun & Pagoda Breastplate", "torso", [c2, slv2, ov_fn2(c2), gorg2, pauld2, belt2]))
    items.append(_hyr_compile(f"hyn_{s}_suud_sunburst_gauntlets", "Kuruneva Suudme Burnished-Gold & Emerald Court Gauntlets", "gloves", pf.forged_plate_gauntlets(f"hyn_{s}_suud_sunburst_gauntlets", p_gold, p_suud_emerald, finger_paint=p_leather, couter=True)))

    g_lg2 = f"hyn_{s}_suud_sunburst_tassets"
    tr2 = _tucked_trousers(g_lg2, p_river_silk, ease=0.013)
    _tag_pbr(tr2, pattern="highlands/frieze-cloud-lotus", pat_albedo_mix=0.38)
    tas2 = pf.forged_tassets(g_lg2, p_suud_royal, trim_paint=p_gold, lames=4, ease=0.028)
    items.append(_hyr_compile(g_lg2, "Kuruneva Suudme Solar-Crest Tassets & Brocade Breeches", "legs", tr2 + tas2, legged=True))
    items.append(_hyr_compile(f"hyn_{s}_suud_sunburst_sabatons", "Kuruneva Suudme Gilded-Sabaton & Emerald Greaves", "feet", pf.forged_greaves_and_sabatons(f"hyn_{s}_suud_sunburst_sabatons", p_suud_emerald, trim_paint=p_gold, boot_leather_paint=p_leather, poleyn=True, sabatons=True)))
    items.append(_hyr_compile(f"hyn_{s}_suud_sunburst_cape", "Kuruneva Suudme Rising-Sun & Pagoda Court Mantle", "back", [_monotonic_alpine_cape(f"hyn_{s}_suud_sunburst_cape", p_suud_royal)]))

    # 3. `kur_suud_pagoda_rect_axeman`
    g_h3 = f"hyn_{s}_suud_pagoda_helm"
    h3_parts = pf.forged_galea(g_h3, p_suud_emerald, p_brass, crest_paint=p_brass, transverse=False, cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    items.append(_hyr_compile(g_h3, "Kuruneva Suudme Temple-Spire Comb Axeman Helm", "head", h3_parts, covers_hair=True))

    g_t3 = f"hyn_{s}_suud_pagoda_brigandine"
    c3, ov_fn3 = pf.forged_cuirass(g_t3, p_suud_royal, p_brass, style="uruk_slab", z_top=core.TOP - 0.012, rivets=True)
    slv3 = _tapered_sleeves(g_t3, p_river_silk)
    _pre_expand_trunk_for_sleeves(c3, slv3)
    gorg3 = pf.forged_gorget(f"{g_t3}_gorget", p_brass, p_suud_emerald, [c3])
    pauld3 = pf.forged_pauldrons(f"{g_t3}_pauld", p_suud_emerald, p_brass, lames=3, haute_piece=False)
    sash3 = _proud_crossed_sash(f"{g_t3}_baldric", p_suud_emerald, [c3], width=0.054)
    belt3 = _proud_belt(f"{g_t3}_belt", core.WAIST + 0.025, core.WAIST - 0.034, p_brass, [c3], clearance=0.0145)
    items.append(_hyr_compile(g_t3, "Kuruneva Suudme Pagoda-Plank & Floral-Star Brigandine", "torso", [c3, slv3, ov_fn3(c3), gorg3, pauld3, sash3, belt3]))

    g_gl3 = f"hyn_{s}_suud_pagoda_vambraces"
    items.append(_hyr_compile(g_gl3, "Kuruneva Suudme Floral-Star Emerald Axeman Vambraces", "gloves", _sealed_gloves(g_gl3, p_suud_emerald, p_leather) + pf.forged_vambraces(f"{g_gl3}_vb", p_suud_emerald, p_brass, couter=True)))
    items.append(_hyr_compile(f"hyn_{s}_suud_pagoda_kilt", "Kuruneva Suudme Pagoda-Wave Plank Kilt & Breeches", "legs", pf.forged_pteruges_skirt(f"hyn_{s}_suud_pagoda_kilt", p_suud_royal, p_river_silk, metal_trim_paint=p_brass, n_straps=16, with_tassets=False), legged=True))
    items.append(_hyr_compile(f"hyn_{s}_suud_pagoda_greaves", "Kuruneva Suudme Brass-Rimmed Emerald Axeman Greaves", "feet", pf.forged_greaves_and_sabatons(f"hyn_{s}_suud_pagoda_greaves", p_suud_emerald, trim_paint=p_brass, boot_leather_paint=p_leather, poleyn=True, sabatons=False)))

    g_bk3 = f"hyn_{s}_suud_pagoda_chest_pack"
    pad3, pm3 = _dorsal_pad(g_bk3, p_leather)
    chest3 = _dorsal_box(f"{g_bk3}_plank_box", pm3, 0.0, 0.0, 0.20, 0.24, 0.064, p_suud_royal)
    cyl3_l = _dorsal_cylinder(f"{g_bk3}_lotus_cyl_l", pm3, -0.088, 0.01, 0.018, 0.28, p_brass)
    cyl3_r = _dorsal_cylinder(f"{g_bk3}_lotus_cyl_r", pm3, 0.088, 0.01, 0.018, 0.28, p_brass)
    items.append(_hyr_compile(g_bk3, "Kuruneva Suudme Pagoda-Plank & Lotus-Ferrule Pack", "back", [pad3, chest3, cyl3_l, cyl3_r]))

    # 4. `kur_suud_emerald_oval_spearman`
    g_h4 = f"hyn_{s}_suud_rattan_jingasa"
    bowl4 = pf.forged_skull_bowl(f"{g_h4}_bowl", p_suud_basketry, f_brow=0.63, f_low=-0.07, ease=0.0175, medial_comb=0.0020)
    bowl4.paint = p_suud_basketry
    rb4 = crown_band(f"{g_h4}_band", p_rattan_gold, 0.62, 0.69, ease=0.021, flare=0.005, rows=4, n=42)
    br4 = brim(f"{g_h4}_brim", 0.635, 0.068, p_rattan_gold, ease=0.020, rows=6, n=42, droop=0.016)
    _, fwd4, rgt4, up4, _, _, _, _ = pf._skull_basis()
    p_fr4 = bowl4.P[4, bowl4.P.shape[1] // 4].copy() + fwd4 * 0.005 + up4 * 0.010
    lt4 = _lotus_umbo_rosette(f"{g_h4}_lotus", p_fr4, fwd4, rgt4, 0.022, p_gold, p_steel, joint="Head")
    items.append(_hyr_compile(g_h4, "Kuruneva Suudme Dyed-Emerald Basketry & Gold-Rattan Jingasa", "head", [bowl4, rb4, br4, lt4], covers_hair=True))

    g_t4 = f"hyn_{s}_suud_basketry_cuirass"
    c4, ov_fn4 = pf.forged_cuirass(g_t4, p_suud_emerald, p_gold, style="segmentata", z_top=core.TOP - 0.012, rivets=True)
    slv4 = _tapered_sleeves(g_t4, p_river_silk)
    _pre_expand_trunk_for_sleeves(c4, slv4)
    col4 = _safe_neck_ring(f"{g_t4}_neck", p_rattan_gold, [c4])
    pauld4 = _restore_nonmetal_paint(pf.forged_pauldrons(f"{g_t4}_rattan_sode", p_suud_basketry, p_rattan_gold, lames=3, haute_piece=False), p_suud_basketry)
    belt4 = _proud_belt(f"{g_t4}_belt", core.WAIST + 0.025, core.WAIST - 0.033, p_rattan_gold, [c4])
    items.append(_hyr_compile(g_t4, "Kuruneva Suudme Emerald-Lacquer & Coiled-Rattan Spearman Cuirass", "torso", [c4, slv4, ov_fn4(c4), col4, pauld4, belt4]))
    items.append(_hyr_compile(f"hyn_{s}_suud_rattan_bracers", "Kuruneva Suudme Coiled-Rattan & Emerald Spearman Bracers", "gloves", _sealed_gloves(f"hyn_{s}_suud_rattan_bracers", p_suud_basketry, p_rattan_gold)))

    g_lg4 = f"hyn_{s}_suud_basketry_tassets"
    tr4 = _tucked_trousers(g_lg4, p_river_silk, ease=0.012)
    tas4 = _restore_nonmetal_paint(pf.forged_tassets(g_lg4, p_suud_basketry, trim_paint=p_rattan_gold, lames=3, ease=0.027), p_suud_basketry)
    items.append(_hyr_compile(g_lg4, "Kuruneva Suudme Dyed-Emerald Basketry Tassets & Trews", "legs", tr4 + tas4, legged=True))
    items.append(_hyr_compile(f"hyn_{s}_suud_river_boots", "Kuruneva Suudme Golden-Rattan Cuffed River Warboots", "feet", _clean_boots(f"hyn_{s}_suud_river_boots", p_leather, p_suud_emerald, cuff_paint=p_rattan_gold, top=0.37)))

    g_bk4 = f"hyn_{s}_suud_basketry_creel"
    pad4, pm4 = _dorsal_pad(g_bk4, p_leather)
    bask4 = _dorsal_cylinder(f"{g_bk4}_basket", pm4, 0.0, -0.01, 0.070, 0.24, p_suud_basketry)
    rim4 = _dorsal_cylinder(f"{g_bk4}_gold_rim", pm4, 0.0, 0.11, 0.074, 0.032, p_rattan_gold)
    items.append(_hyr_compile(g_bk4, "Kuruneva Suudme Dyed-Emerald & Gold-Rattan Pannier", "back", [pad4, bask4, rim4]))

    # 5. `kur_suud_gullwing_archer`
    g_h5 = f"hyn_{s}_suud_archer_cap"
    bowl5 = pf.forged_skull_bowl(f"{g_h5}_cap", p_suud_emerald, f_brow=0.64, f_low=-0.08, ease=0.0175, medial_comb=0.0018)
    band5 = crown_band(f"{g_h5}_band", p_gold, 0.63, 0.70, ease=0.021, flare=0.004, rows=4, n=42)
    items.append(_hyr_compile(g_h5, "Kuruneva Suudme Floral-Star Emerald Archer Cap", "head", [bowl5, band5], covers_hair=True))

    g_t5 = f"hyn_{s}_suud_archer_dogi"
    tr5 = torso_tube(f"{g_t5}_trunk", core.TOP - 0.012, core.WAIST - 0.050, 0.020, p_suud_royal, n=52, rows=22)
    slv5 = _tapered_sleeves(g_t5, p_river_silk, ease=0.0135)
    _tag_pbr(slv5, pattern="highlands/crane-floral", pat_albedo_mix=0.38)
    _pre_expand_trunk_for_sleeves(tr5, slv5)
    col5 = _safe_neck_ring(f"{g_t5}_neck", p_gold, [tr5])
    pauld5 = pf.forged_pauldrons(f"{g_t5}_r_lotus_cop", p_gold, p_suud_emerald, sides=(R,), lames=3, haute_piece=False)
    sash5 = _proud_crossed_sash(f"{g_t5}_bowstrap", p_rattan_gold, [tr5], width=0.048)
    belt5 = _proud_belt(f"{g_t5}_obi", core.WAIST + 0.024, core.WAIST - 0.032, p_suud_emerald, [tr5], clearance=0.014)
    items.append(_hyr_compile(g_t5, "Kuruneva Suudme Gull-Wing Emerald & Gold Archer Dogi", "torso", [tr5, slv5, col5, pauld5, sash5, belt5]))
    items.append(_hyr_compile(f"hyn_{s}_suud_yugake_gloves", "Kuruneva Suudme Gold-Trimmed Emerald Yugake Gloves", "gloves", _sealed_gloves(f"hyn_{s}_suud_yugake_gloves", p_suud_emerald, p_gold)))
    items.append(_hyr_compile(f"hyn_{s}_suud_archer_breeches", "Kuruneva Suudme Floral-Star River-Archer Breeches", "legs", _tucked_trousers(f"hyn_{s}_suud_archer_breeches", p_river_silk, ease=0.011, bag=0.005), legged=True))
    items.append(_hyr_compile(f"hyn_{s}_suud_archer_boots", "Kuruneva Suudme Gold-Laced Emerald Stalker Boots", "feet", _clean_boots(f"hyn_{s}_suud_archer_boots", p_leather, p_suud_emerald, cuff_paint=p_gold, top=0.35)))

    g_bk5 = f"hyn_{s}_suud_quiver_pack"
    pad5, pm5 = _dorsal_pad(g_bk5, p_leather, size=(0.17, 0.040, 0.22))
    quiv5 = _dorsal_cylinder(f"{g_bk5}_quiver", pm5, 0.025, -0.01, 0.044, 0.30, p_suud_royal, tilt_x=0.18)
    q_rim5 = _dorsal_cylinder(f"{g_bk5}_gold_throat", pm5, 0.050, 0.13, 0.048, 0.038, p_gold, tilt_x=0.18)
    p_em_fletch = P("hyn_suud_emerald", 0.04, fabric="plumage.feathers.raptor")
    arrows5 = [
        _dorsal_cylinder(f"{g_bk5}_arr_{k_a}", pm5, 0.062 + dx_a, 0.19, 0.0055, 0.11, p_em_fletch, tilt_x=0.18)
        for k_a, dx_a in enumerate((-0.018, -0.006, 0.006, 0.018))
    ]
    items.append(_hyr_compile(g_bk5, "Kuruneva Suudme Pagoda & Lotus Emerald Arrow Quiver", "back", [pad5, quiv5, q_rim5, arrows5]))

    return items


def _run_compile_shard(shard_id: str) -> Tuple[str, List[Dict[str, Any]], float]:
    t0 = time.perf_counter()
    grp, sex = shard_id.rsplit("_", 1)
    set_body("mpfb_male" if sex == "m" else "mpfb_female")
    with hayrant_motif_scope():
        if grp == "utari":
            out = build_utari_kuran_for_sex(sex)
        else:
            out = build_kuruneva_suudme_for_sex(sex)
    return shard_id, out, round(time.perf_counter() - t0, 2)


# ===========================================================================================================
# 5. ALL 19 `hayrant` TIERS (`17` POSITIVE SUMMING TO `Decimal("1.000000")` + `2` `0.0`-SHARE STRICTLY LAST)
# ===========================================================================================================
KUR_SUUDME_SKIN: List[str] = ["#c99864", "#b27e50", "#96633c", "#7a4c2d", "#5e3820"]
KUR_SUUDME_HAIR: List[str] = ["#2e1e15", "#462d1e", "#5c3a25", "#6e311e", "#843a23", "#964429"]
KUR_WIDE_EYES: List[str] = ["#382214", "#634120", "#8c6428", "#4a683c", "#37655e", "#496580", "#6e7682"]

HAYRANT_TIERS_19: List[Tuple[str, str]] = [
    # 17 Positive-share crowd tiers -> exact Decimal("1.000000")
    ("yaodong_terrace_farmer",          "0.115000"),
    ("kep_saltpeter_miner",             "0.075000"),
    ("sheritu_flume_logger",            "0.070000"),
    ("mirabilis_insulator_glazier",     "0.065000"),
    ("kuran_horu_burgher",              "0.075000"),
    ("cyber_totem_tuner",               "0.055000"),
    ("yeti_watch_soldier",              "0.065000"),
    ("censorate_pass_picket",           "0.055000"),
    ("kuran_legation_elder",            "0.045000"),
    ("mirabilis_clock_observer",        "0.055000"),
    ("ukor_tera_jade_carrier",          "0.055000"),
    ("hayrant_yeti_cyber_warden",       "0.050000"),
    ("kur_suud_lotus_dha_captain",      "0.045000"),
    ("kur_suud_sunburst_longswordsman", "0.045000"),
    ("kur_suud_pagoda_rect_axeman",     "0.045000"),
    ("kur_suud_emerald_oval_spearman",  "0.045000"),
    ("kur_suud_gullwing_archer",        "0.040000"),
    # 2 Zero-share Named Hero & PC strictly LAST!
    ("hero_utari_elder_of_kuran_horu",  "0.000000"),
    ("pc_veilpass_fence",               "0.000000"),
]

HAYRANT_TIER_LABELS: Dict[str, str] = {
    "yaodong_terrace_farmer":          "Loess-Bench Dustmillet & Wallhemp Farmer",
    "kep_saltpeter_miner":             "Kep-Kotan Saltpeter Cave & Ore Delver",
    "sheritu_flume_logger":            "Sheritu Fur-Larch Timber-Flume Driver",
    "mirabilis_insulator_glazier":     "Mirabilis Celadon & HV Porcelain Insulator Kiln-Wright",
    "kuran_horu_burgher":              "Kuran-Horu Utari-Tuka Town Factor & Attush Weaver",
    "cyber_totem_tuner":               "Sutar-Pira Closed-Eye Cyber-Totem & Seismic-Chime Ritualist",
    "yeti_watch_soldier":              "Outer-Wall Yeti-Watch & Repeating-Crossbow Auxiliary",
    "censorate_pass_picket":           "Anti-Smuggling Censorate Veilpass Warden",
    "kuran_legation_elder":            "Kuran-Horu Clan Headman & Prefect's Assessor",
    "mirabilis_clock_observer":        "Mirabilis Brass Transit-Loupe & HV Porcelain Clock-Observer",
    "ukor_tera_jade_carrier":          "Ukor-Tera Sawn Nephrite-Chime & Fur-Larch Trail Carrier",
    "hayrant_yeti_cyber_warden":       "Hayrant Cyber-Tate, Makiri & Yeti Boar-Spear Warden",
    "kur_suud_lotus_dha_captain":      "Kuruneva Suudme Gilded-Lotus Dha & Umbo Captain",
    "kur_suud_sunburst_longswordsman": "Kuruneva Suudme Rising-Sun Longsword & Heater Guard",
    "kur_suud_pagoda_rect_axeman":     "Kuruneva Suudme Pagoda-Shield & Bearded-Axe Heavy",
    "kur_suud_emerald_oval_spearman":  "Kuruneva Suudme Emerald-Basketry Shield & Lotus Spearman",
    "kur_suud_gullwing_archer":        "Kuruneva Suudme Gull-Wing Composite Bow & Emerald Archer",
    "hero_utari_elder_of_kuran_horu":  "Utari High Elder of Kuran-Horu (Sutar-Pira Sovereign Assessor)",
    "pc_veilpass_fence":               "Cousin-Network Veilpass Contraband Runner (PC)",
}


def _hayrant_outfits_for_sex(s: str) -> Dict[str, Dict[str, Any]]:
    captain_shield = "kur_suud_round_shield" if s == "m" else "kur_suud_buckler"
    cyber_weapon = "msh_hayrant_yeti_boar_spear" if s == "m" else "msh_hayrant_makiri_sword"
    suud_pheno = {
        "skin": list(KUR_SUUDME_SKIN),
        "hair_colors": list(KUR_SUUDME_HAIR),
        "eye_colors": list(KUR_WIDE_EYES),
    }
    no_beard = {"beard": None} if s == "m" else {}

    return {
        "yaodong_terrace_farmer": {
            "head": f"hyr_{s}_farmer_matampus",
            "torso": f"hyr_{s}_farmer_attus",
            "gloves": f"hyr_{s}_farmer_wraps",
            "legs": f"hyr_{s}_farmer_leggings",
            "feet": f"hyr_{s}_farmer_shoes",
            "back": f"hyr_{s}_farmer_hod",
            "region": "loess_benches",
            "hold": {"L": "hayrant_millet_garlic_skewer"},
        },
        "kep_saltpeter_miner": {
            "head": f"hyr_{s}_miner_helm",
            "torso": f"hyr_{s}_miner_coat",
            "gloves": f"hyr_{s}_miner_mitts",
            "legs": f"hyr_{s}_miner_breeches",
            "feet": f"hyr_{s}_miner_boots",
            "back": f"hyr_{s}_miner_pannier",
            "region": "kep_kotan",
            "hold": {"R": "msh_hayrant_kep_saltpeter_musket"},
        },
        "sheritu_flume_logger": {
            "head": f"hyr_{s}_logger_cap",
            "torso": f"hyr_{s}_logger_tunic",
            "gloves": f"hyr_{s}_logger_gauntlets",
            "legs": f"hyr_{s}_logger_leggings",
            "feet": f"hyr_{s}_logger_crag_boots",
            "back": f"hyr_{s}_logger_rig",
            "region": "sheritu",
            "hold": {"R": "msh_hayrant_makiri_sword"},
        },
        "mirabilis_insulator_glazier": {
            "head": f"hyr_{s}_glazier_cap",
            "torso": f"hyr_{s}_glazier_apron_coat",
            "gloves": f"hyr_{s}_glazier_mitts",
            "legs": f"hyr_{s}_glazier_trousers",
            "feet": f"hyr_{s}_glazier_boots",
            "back": f"hyr_{s}_glazier_insulator_rack",
            "region": "mirabilis",
            "hold": {"L": "hayrant_buckwheat_beer_kaen_mug"},
        },
        "kuran_horu_burgher": {
            "head": f"hyr_{s}_burgher_cap",
            "torso": f"hyr_{s}_burgher_coat",
            "gloves": f"hyr_{s}_burgher_cuffs",
            "legs": f"hyr_{s}_burgher_trousers",
            "feet": f"hyr_{s}_burgher_boots",
            "back": f"hyr_{s}_burgher_chest",
            "region": "kuran_horu",
            "hold": {"R": "hayrant_shaved_willow_inau"},
        },
        "cyber_totem_tuner": {
            "head": f"hyr_{s}_tuner_mask_crown",
            "torso": f"hyr_{s}_tuner_vestment",
            "gloves": f"hyr_{s}_tuner_cuffs",
            "legs": f"hyr_{s}_tuner_trousers",
            "feet": f"hyr_{s}_tuner_boots",
            "back": f"hyr_{s}_tuner_chime_rig",
            "region": "mirabilis",
            **no_beard,
            "hold": {"R": "msh_hayrant_insulator_staff"},
        },
        "yeti_watch_soldier": {
            "head": f"hyr_{s}_soldier_helm",
            "torso": f"hyr_{s}_soldier_brigandine",
            "gloves": f"hyr_{s}_soldier_bracers",
            "legs": f"hyr_{s}_soldier_trousers",
            "feet": f"hyr_{s}_soldier_boots",
            "back": f"hyr_{s}_soldier_quiver_pack",
            "region": "veilpass",
            **no_beard,
            "hold": {"R": "etn_song_repeating_crossbow"},
        },
        "censorate_pass_picket": {
            "head": f"hyr_{s}_picket_helm",
            "torso": f"hyr_{s}_picket_greatcoat",
            "gloves": f"hyr_{s}_picket_gauntlets",
            "legs": f"hyr_{s}_picket_breeches",
            "feet": f"hyr_{s}_picket_boots",
            "back": f"hyr_{s}_picket_pylon",
            "region": "veilpass",
            **no_beard,
            "hold": {"R": "msh_hayrant_kep_saltpeter_musket", "L": "etn_closed_eye_hex_shield"},
        },
        "kuran_legation_elder": {
            "head": f"hyr_{s}_elder_crown",
            "torso": f"hyr_{s}_elder_robe",
            "gloves": f"hyr_{s}_elder_cuffs",
            "legs": f"hyr_{s}_elder_trousers",
            "feet": f"hyr_{s}_elder_boots",
            "back": f"hyr_{s}_elder_mantle",
            "region": "kuran_horu",
            "hold": {"R": "msh_hayrant_insulator_staff", "L": "hayrant_shaved_willow_inau"},
        },
        "mirabilis_clock_observer": {
            "head": f"hyr_{s}_observer_hood",
            "torso": f"hyr_{s}_observer_coat",
            "gloves": f"hyr_{s}_observer_bracers",
            "legs": f"hyr_{s}_observer_trousers",
            "feet": f"hyr_{s}_observer_boots",
            "back": f"hyr_{s}_observer_transit_pack",
            "region": "mirabilis",
            "hold": {"R": "etn_clock_escapement_rod"},
        },
        "ukor_tera_jade_carrier": {
            "head": f"hyr_{s}_carrier_cap",
            "torso": f"hyr_{s}_carrier_tunic",
            "gloves": f"hyr_{s}_carrier_mitts",
            "legs": f"hyr_{s}_carrier_leggings",
            "feet": f"hyr_{s}_carrier_boots",
            "back": f"hyr_{s}_carrier_jade_pack",
            "region": "sheritu",
            "hold": {"R": "msh_hayrant_makiri_sword"},
        },
        "hayrant_yeti_cyber_warden": {
            "head": f"hyn_{s}_cyber_yeti_helm",
            "torso": f"hyn_{s}_cyber_formline_cuirass",
            "gloves": f"hyn_{s}_cyber_makiri_vambraces",
            "legs": f"hyn_{s}_cyber_tassets",
            "feet": f"hyn_{s}_cyber_crag_greaves",
            "back": f"hyn_{s}_cyber_insulator_rig",
            "region": "veilpass",
            **no_beard,
            "hold": {"R": cyber_weapon, "L": "msh_hayrant_cyber_tate"},
        },
        # CRITICAL BUG FIX: all 5 `kur_suud_*` tiers tagged `region: "kuruneva_suudme"`!
        "kur_suud_lotus_dha_captain": {
            "head": f"hyn_{s}_suud_lotus_kabuto",
            "torso": f"hyn_{s}_suud_lotus_cuirass",
            "gloves": f"hyn_{s}_suud_lotus_gauntlets",
            "legs": f"hyn_{s}_suud_lotus_kusazuri",
            "feet": f"hyn_{s}_suud_lotus_greaves",
            "back": f"hyn_{s}_suud_lotus_standard_pack",
            "region": "kuruneva_suudme",
            **suud_pheno,
            "hold": {"R": "kur_suud_dha_sword", "L": captain_shield},
        },
        "kur_suud_sunburst_longswordsman": {
            "head": f"hyn_{s}_suud_sunburst_helm",
            "torso": f"hyn_{s}_suud_sunburst_plate",
            "gloves": f"hyn_{s}_suud_sunburst_gauntlets",
            "legs": f"hyn_{s}_suud_sunburst_tassets",
            "feet": f"hyn_{s}_suud_sunburst_sabatons",
            "back": f"hyn_{s}_suud_sunburst_cape",
            "region": "kuruneva_suudme",
            **no_beard,
            **suud_pheno,
            "hold": {"R": "kur_suud_longsword", "L": "kur_suud_curved_shield"},
        },
        "kur_suud_pagoda_rect_axeman": {
            "head": f"hyn_{s}_suud_pagoda_helm",
            "torso": f"hyn_{s}_suud_pagoda_brigandine",
            "gloves": f"hyn_{s}_suud_pagoda_vambraces",
            "legs": f"hyn_{s}_suud_pagoda_kilt",
            "feet": f"hyn_{s}_suud_pagoda_greaves",
            "back": f"hyn_{s}_suud_pagoda_chest_pack",
            "region": "kuruneva_suudme",
            **suud_pheno,
            "hold": {"R": "kur_suud_axe", "L": "kur_suud_rectangular_shield"},
        },
        "kur_suud_emerald_oval_spearman": {
            "head": f"hyn_{s}_suud_rattan_jingasa",
            "torso": f"hyn_{s}_suud_basketry_cuirass",
            "gloves": f"hyn_{s}_suud_rattan_bracers",
            "legs": f"hyn_{s}_suud_basketry_tassets",
            "feet": f"hyn_{s}_suud_river_boots",
            "back": f"hyn_{s}_suud_basketry_creel",
            "region": "kuruneva_suudme",
            **suud_pheno,
            "hold": {"R": "kur_suud_spear", "L": "kur_suud_oval_shield"},
        },
        "kur_suud_gullwing_archer": {
            "head": f"hyn_{s}_suud_archer_cap",
            "torso": f"hyn_{s}_suud_archer_dogi",
            "gloves": f"hyn_{s}_suud_yugake_gloves",
            "legs": f"hyn_{s}_suud_archer_breeches",
            "feet": f"hyn_{s}_suud_archer_boots",
            "back": f"hyn_{s}_suud_quiver_pack",
            "region": "kuruneva_suudme",
            **suud_pheno,
            "hold": {"L": "kur_suud_bow"},
        },
        # 0.0-share Hero & PC strictly last!
        "hero_utari_elder_of_kuran_horu": {
            "head": f"hyr_{s}_hero_utari_crown",
            "torso": f"hyr_{s}_hero_utari_robe",
            "gloves": f"hyr_{s}_hero_utari_cuffs",
            "legs": f"hyr_{s}_hero_utari_trousers",
            "feet": f"hyr_{s}_hero_utari_boots",
            "back": f"hyr_{s}_hero_utari_mantle",
            "region": "kuran_horu",
            "type": "important_npc",
            "label": HAYRANT_TIER_LABELS["hero_utari_elder_of_kuran_horu"],
            "hold": {"R": "msh_hayrant_insulator_staff", "L": "hayrant_shaved_willow_inau"},
        },
        "pc_veilpass_fence": {
            "head": f"hyr_{s}_pc_fence_hood",
            "torso": f"hyr_{s}_pc_fence_coat",
            "gloves": f"hyr_{s}_pc_fence_bracers",
            "legs": f"hyr_{s}_pc_fence_breeches",
            "feet": f"hyr_{s}_pc_fence_boots",
            "back": f"hyr_{s}_pc_fence_pack",
            "region": "veilpass",
            "type": "pc",
            "label": HAYRANT_TIER_LABELS["pc_veilpass_fence"],
            "hold": {"L": "msh_hayrant_larch_bow"},
        },
    }


def _build_people_and_heroes() -> Tuple[Dict[str, Any], List[Dict[str, Any]]]:
    peoples_raw = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))
    base = copy.deepcopy(next(p for p in peoples_raw["peoples"] if p["id"] == CULTURE_ID))
    # Keep canonical Utari-Kuran alpine phenotype on root `hayrant` (Suudme overrides live strictly on `kur_suud_*`!)
    base["godot_native"] = True
    base["note"] = (
        "Conquered eastern Utari-Kuran alpine highlanders of Eternal State Circuit E6 across Kuran-Horu, Mirabilis, "
        "Kep-Kotan, Sheritu, and Veilpass (37,000 souls; LORE.md S6.25): white winter quilted gambesons with brushed-silver "
        "studs, Ainu attush elm-bark cloth with indigo-teal-ochre moreu/ayus thorn-spirals, Mirabilis HV porcelain "
        "pin-insulators, sawn emerald-nephrite chimes, Utari-Tuka sa-ma small coda consonants, and Censorate-mandated "
        "100% closed-eye Sutar-Pira ancestor medallions (plus 5 region-isolated Kuruneva Suudme River-Court tiers)."
    )
    tiers_list = [[tid, float(Decimal(w_s))] for tid, w_s in HAYRANT_TIERS_19]
    base["tiers"] = tiers_list
    base["tier_shares"] = {tid: float(Decimal(w_s)) for tid, w_s in HAYRANT_TIERS_19}
    base["tier_labels"] = dict(HAYRANT_TIER_LABELS)
    m_out = _hayrant_outfits_for_sex("m")
    f_out = _hayrant_outfits_for_sex("f")
    base["outfits"] = {"male": m_out, "female": f_out}

    def _slots(d: Dict[str, Any]) -> Dict[str, str]:
        return {sl: d[sl] for sl in ("head", "torso", "gloves", "legs", "feet", "back")}

    named = [
        {
            "id": "hero_utari_elder_of_kuran_horu",
            "name": "High Elder Ekasi-Rikun of Kuran-Horu",
            "title": "Circuit E6 Legation Hall · Sutar-Pira Sovereign Clan Elder of Kuran-Horu",
            "char_type": "important_npc",
            "role": "important_npc",
            "people": "hayrant",
            "tier": "hero_utari_elder_of_kuran_horu",
            "region": "kuran_horu",
            "body": "mpfb_male",
            "sex": "m",
            "seed": 9601,
            "skin": "#d5b192",
            "hair": "long01",
            "beard": "grinsegold_full_beard",
            "morph": {"height": 0.16, "muscle": 0.32, "weight": 0.18, "age": 0.56},
            "outfit": _slots(m_out["hero_utari_elder_of_kuran_horu"]),
            "hold": {"R": "msh_hayrant_insulator_staff", "L": "hayrant_shaved_willow_inau"},
        },
        {
            "id": "pc_veilpass_fence",
            "name": "pirka-Mina of Veilpass",
            "title": "Cousin-Network Contraband Runner of the Outer Wall (PC)",
            "char_type": "pc",
            "role": "pc",
            "people": "hayrant",
            "tier": "pc_veilpass_fence",
            "region": "veilpass",
            "body": "mpfb_female",
            "sex": "f",
            "seed": 9602,
            "skin": "#d5b192",
            "hair": "elvs_braid_bun",
            "beard": None,
            "morph": {"height": 0.10, "muscle": 0.44, "weight": 0.08, "age": -0.06},
            "outfit": _slots(f_out["pc_veilpass_fence"]),
            "hold": {"L": "msh_hayrant_larch_bow"},
        },
    ]
    return base, named


# ===========================================================================================================
# 6. FULL GEOMETRY, PBR, 0%-RED & ZERO-HEAD-WEIGHT SELF-VERIFICATION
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


def verify_hayrant_outputs(
    people_entry: Dict[str, Any],
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
) -> None:
    assert len(male_items) == 114 and len(female_items) == 114, (
        f"Expected 114M + 114F = 228 garments, got {len(male_items)}M + {len(female_items)}F!"
    )
    assert len(people_entry["tiers"]) == 19, f"Expected 19 tiers, got {len(people_entry['tiers'])}"

    pos_dec = [Decimal(f"{float(w):.6f}") for _, w in people_entry["tiers"] if float(w) > 0.0]
    assert len(pos_dec) == 17, f"Expected 17 positive tiers, got {len(pos_dec)}"
    assert sum(pos_dec) == Decimal("1.000000"), f"Positive shares sum to {sum(pos_dec)} != 1.000000"
    assert [t[0] for t in people_entry["tiers"][-2:]] == ["hero_utari_elder_of_kuran_horu", "pc_veilpass_fence"]

    m_slot_map = {it["id"]: it["slot"] for it in male_items}
    f_slot_map = {it["id"]: it["slot"] for it in female_items}

    props_map = {p["id"]: p for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}
    if (GODOT_CHAR_DIR / "godot_native_props.json").exists():
        for p in json.loads((GODOT_CHAR_DIR / "godot_native_props.json").read_text(encoding="utf-8")).get("props", []):
            props_map[p["id"]] = p
    for mp in sorted(OUT_MANIFEST_DIR.glob("*_manifest.json")):
        if mp.name == "hayrant_manifest.json":
            continue
        d = json.loads(mp.read_text(encoding="utf-8"))
        for p in d.get("props", []):
            props_map[p["id"]] = p

    alpine_regions = {"kuran_horu", "mirabilis", "sheritu", "kep_kotan", "veilpass", "loess_benches"}
    for sex_k, slot_map in (("male", m_slot_map), ("female", f_slot_map)):
        outfits = people_entry["outfits"][sex_k]
        assert set(outfits.keys()) == {t[0] for t in people_entry["tiers"]}
        for tid, _ in people_entry["tiers"]:
            outf = outfits[tid]
            reg = outf.get("region")
            if tid.startswith("kur_suud_"):
                assert reg == "kuruneva_suudme", f"{tid} must have region='kuruneva_suudme', got {reg!r}!"
            else:
                assert reg in alpine_regions, f"Alpine tier {tid} has unexpected region={reg!r}!"
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                assert gid in slot_map and slot_map[gid] == sl, f"hayrant.{sex_k}.{tid}.{sl} missing/uncompiled native GID {gid!r}!"
            hold = outf.get("hold") or {}
            assert "msh_eternian_yumi" not in hold.values(), f"Retired msh_eternian_yumi still in {tid}!"
            for hk, pid in hold.items():
                if pid in PARALLEL_EWAVE_PROPS:
                    assert hk in PARALLEL_EWAVE_PROPS[pid], f"Hand mismatch {pid} on {hk}"
                else:
                    assert pid in props_map, f"Unknown prop {pid!r} in {tid}"
                    assert props_map[pid].get("hand") == hk, f"Hand mismatch {pid}: expected {props_map[pid].get('hand')}, got {hk}"

    # Inspect all 228 GLBs for 3+ PBR textures, UV2, 0 Head/face_* weights on non-head, <=18mm islands, and 0% RED on garrison military!
    garrison_gids: set[str] = set()
    for tid_g in ("yeti_watch_soldier", "censorate_pass_picket", "hayrant_yeti_cyber_warden"):
        for sex_k in ("male", "female"):
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                garrison_gids.add(people_entry["outfits"][sex_k][tid_g][sl])

    import io
    max_island_mm = 0.0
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
            assert len(j.get("images", [])) >= 3, f"{gid} has <3 PBR textures!"
            prim = j["meshes"][0]["primitives"][0]
            at = prim["attributes"]
            for req in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1", "JOINTS_0", "WEIGHTS_0"):
                assert req in at, f"{gid} missing {req}!"

            if gid in garrison_gids or gid.startswith("hyr_"):
                bv0 = j["bufferViews"][j["images"][0]["bufferView"]]
                alb_im = np.asarray(Image.open(io.BytesIO(b[bv0["byteOffset"]:bv0["byteOffset"] + bv0["byteLength"]])).convert("RGB"), dtype=np.float32) / 255.0
                red_mask = (alb_im[..., 0] > 0.45) & (alb_im[..., 1] < 0.22) & (alb_im[..., 0] > alb_im[..., 1] * 2.0) & (alb_im[..., 0] > alb_im[..., 2] * 1.8)
                red_pct = float(red_mask.mean()) * 100.0
                assert red_pct < 0.01, f"Censorate NO-RED violation on {gid}: {red_pct:.4f}% crimson pixels!"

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
                assert med_mm <= 12.0, f"{gid} bare-head headband hovers {med_mm:.2f}mm > 12.0mm!"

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

    print(
        f"[VERIFY PASS] All 228 Hayrant 1K PBR garments (19 tiers) verified: "
        f"0 Head-weight leaks, 0% garrison red, Suudme isolated to 'kuruneva_suudme', max island gap={max_island_mm:.2f}mm <= 18.0mm."
    )


def main() -> None:
    t0 = time.perf_counter()
    verify_all_patterns()
    shards = ["utari_m", "utari_f", "suud_m", "suud_f"]
    print("[hayrant_native] Compiling 228 M+F 1K PBR garments (168 Utari-Kuran + 60 Kuruneva Suudme) across 4 workers...")
    shard_map: Dict[str, List[Dict[str, Any]]] = {}
    with ProcessPoolExecutor(max_workers=4) as pool:
        for sid, items_out, sec_s in pool.map(_run_compile_shard, shards):
            shard_map[sid] = items_out
            print(f"  [shard {sid}] compiled {len(items_out)} garments in {sec_s:.2f}s")

    male_items = shard_map["utari_m"] + shard_map["suud_m"]
    female_items = shard_map["utari_f"] + shard_map["suud_f"]
    people_entry, named_characters = _build_people_and_heroes()

    verify_hayrant_outputs(people_entry, male_items, female_items)

    clean_m = [{k: v for k, v in it.items() if k != "_body"} for it in male_items]
    clean_f = [{k: v for k, v in it.items() if k != "_body"} for it in female_items]
    m_bytes = sum((GODOT_CHAR_DIR / it["glb"]).stat().st_size for it in clean_m)
    f_bytes = sum((GODOT_CHAR_DIR / it["glb"]).stat().st_size for it in clean_f)
    avg_kb = (m_bytes + f_bytes) / 1024.0 / max(1, len(clean_m) + len(clean_f))
    total_mb = (m_bytes + f_bytes) / (1024.0 * 1024.0)
    elapsed = round(time.perf_counter() - t0, 2)

    OUT_MANIFEST_DIR.mkdir(parents=True, exist_ok=True)
    out_path = OUT_MANIFEST_DIR / "hayrant_manifest.json"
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
        f"[GODOT-NATIVE v2 OK] hayrant: {len(clean_m)}M + {len(clean_f)}F = {len(clean_m) + len(clean_f)} garments "
        f"(avg {avg_kb:.1f} KB, {total_mb:.2f} MiB) compiled in {elapsed:.2f}s -> {out_path}"
    )


if __name__ == "__main__":
    main()
