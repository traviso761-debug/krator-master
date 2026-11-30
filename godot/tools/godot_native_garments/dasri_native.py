#!/usr/bin/env python3
"""Godot-Native Dasri, Juss-Chevron & Jabal Arms-Matched Wardrobe Builder (`dasri_native.py`).

Preserves 100% of `dasri`'s existing 16 tiers from `godot/data/characters/peoples.json` (cleaning any
legacy `msh_ash_nomad_*` hold references on `clan_herder`, `canyon_warden`, and `aquifer_warden` to
authentic Dasri / Juss-Chevron arms) and authors 6 bespoke, color-and-material-matched Godot-native v2
1K PBR + `UV2` beveled M+F martial tiers (`16 -> 22` M+F tiers; `6 x 6 x 2 = 72` garments, prefix `dsn_{m,f}_*`):

  1. `dasri_ixtle_agave_skirmisher`  — `R: msh_chevron_straight_sword`, `L: msh_chevron_scabbard`
  2. `dasri_solta_chevron_spearman`  — `R: msh_chevron_spear`,          `L: msh_dasri_oryx_buckler`
  3. `dasri_jabal_copper_camel_warden` — `R: msh_dasri_camel_lance`,    `L: msh_dasri_oryx_buckler`
  4. `dasri_juss_chevron_saber_rider` — `R: msh_chevron_curved_saber`,  `L: msh_chevron_scabbard`
  5. `dasri_juss_chevron_mace_guard` — `R: msh_chevron_mace`,           `L: msh_dasri_oryx_buckler`
  6. `dasri_jabal_reflex_bowman`     — `L: msh_dasri_jabal_reflex_bow`

Uses ONLY authentic `patterns/dasri/*` and `patterns/nomad/*` sheets (`0` `ash_nomad` or `andaru` references!).
Keeps `0.0`-share `pc_mezcalero_corsair` strictly LAST, enforces `z <= core.TOP - 0.008` and `0` `Head` weights
on non-head slots, cleans orphaned old `dsn_{m,f}_{obsidian_shell,tachylite_warden,brimstone_scout}_*` files,
and writes isolated manifest `godot/tools/godot_native_garments/out/dasri_manifest.json` (`0` files touched in
`core/charactermodels/`).

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/dasri_native.py
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from contextlib import contextmanager
import copy
from decimal import Decimal
import json
import math
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))
if str(CHAR_TOOLS) not in sys.path:
    sys.path.insert(0, str(CHAR_TOOLS))

from compiler import (  # noqa: E402
    compile_godot_garment,
    register_palette,
    srgb_hex_to_lin,
    write_culture_manifest,
)
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import Part, J, L, R, set_body, head_frame  # noqa: E402
from garments.paint import P, B, PN, COTTON, WOOL  # noqa: E402
from garments.types.torso import torso_tube  # noqa: E402
from garments.types.armor import hinged_tassets  # noqa: E402
from garments.types.headgear import crest, horn  # noqa: E402
from garments.types.accoutrements import tube as _acc_tube, rosette  # noqa: E402

from chichani_native import (  # noqa: E402
    BACK_DIR,
    _flat,
    _tag_pbr,
    _pre_expand_trunk_for_sleeves,
    _tapered_sleeves,
    _proud_gorget,
    _proud_pauldrons,
    _proud_baldric,
    _proud_belt,
    _centerline_medallion,
    _sealed_gloves,
    _tucked_trousers,
    _proud_boots,
    _spherical_skull_bowl,
    _extrude_nape_guard_from_bowl,
    _brow_band,
    _dorsal_pad,
    _dorsal_box,
    _lock_dorsal,
    _dorsal_cape,
)
from tabisti_native import _outside_in_litham_veil  # noqa: E402
from andaru_native import _strip_head_weights_and_clamp_torso_glb  # noqa: E402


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
# 1. AUTHENTIC DASRI, JUSS-CHEVRON & JABAL PALETTE & ON-DISK PATTERN BINDINGS
# ===========================================================================================================
DSN_PALETTE_HEX: Dict[str, str] = {
    "dsn_juss_chalk":     "#e2dacb",   # Sana'a / Jabal gypsum tower-plaster white
    "dsn_halite_rose":    "#dfc4be",   # Solta crystalline pink-white halite salt-crust
    "dsn_ixtle_agave":    "#bfa67a",   # Woven maguey / agave *ixtle* fiber tan
    "dsn_smoke_buck":     "#9c6b3b",   # Chiricahua / Shade smoke-cured buckskin ochre
    "dsn_oryx_umber":     "#4e3420",   # Boiled-oryx buckler & camel-saddle leather
    "dsn_goat_black":     "#1c1a19",   # Black goat-hair 'iqal coil & tent wool
    "dsn_ebad_indigo":    "#1e2c54",   # Deep Jabal / Wahat *ebad* indigo-dyed bazin
    "dsn_dragon_crimson": "#9e1f1c",   # Mantis Dragon's-Blood resin & Jabal reflex-bow crimson
    "dsn_nahhas_copper":  "#b86330",   # Hammered Jabal *nahhas* copper-disk & alembic copper
    "dsn_chevron_amber":  "#cc8a29",   # Juss-Chevron flanged-mace & saber brass-amber
    "dsn_niello_silver":  "#b7b9bd",   # Juss-Chevron silver-niello & jambiya filigree
    "dsn_sadu_green":     "#3d5935",   # Wahat & Jabal oasis sadu-band green
    "dsn_oasis_turq":     "#1f7d75",   # Kimberlite & hirz turquoise cabochon
    "dsn_horn_dark":      "#382315",   # Ibex/oryx horn & dark walnut
}

DSN_PATTERNS: Dict[str, str] = {
    "dsn_juss_hirz":      "dasri/juss-qamariya-hirz",
    "dsn_sadu_horn":      "dasri/sadu-desert-horn",
    "dsn_sadu_band":      "nomad/sadu-band",
    "dsn_sadu_green_p":   "nomad/sadu-band.green",
    "dsn_lining_muted":   "nomad/lining-muted",
    "dsn_lining_green":   "nomad/lining-muted.green",
}
_DSN_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size > 2048:
        return rp
    return None


def verify_dasri_patterns() -> None:
    for k, rel in DSN_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None:
            raise FileNotFoundError(f"Missing Dasri/Nomad pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _procedural_dasri_motif(style: str, w: int, h: int, fg: Any, bg: Any) -> np.ndarray:
    """Synthesize Jabal woven agave-*ixtle* chevron bands & hammered *nahhas* copper-disk rosettes."""
    H, W = max(int(h), 1), max(int(w), 1)
    v = np.linspace(0.0, 1.0, H, endpoint=False)[:, None]
    u = np.linspace(0.0, 1.0, W, endpoint=False)[None, :]
    fg_c = np.asarray(fg, dtype=np.float64)[None, None, :]
    bg_c = np.asarray(bg, dtype=np.float64)[None, None, :]

    if style == "dsn_copper_disk":
        c_turq = np.asarray(srgb_hex_to_lin("#1f7d75"), dtype=np.float64)[None, None, :]
        nx, ny = 6.0, 4.0
        row = np.floor(v * ny)
        gu = ((u * nx + 0.5 * (row % 2.0)) % 1.0 - 0.5) * 2.0
        gv = ((v * ny) % 1.0 - 0.5) * 2.0
        rr = np.hypot(gu, gv)
        disk = (rr <= 0.72).astype(np.float64)[..., None]
        boss = (rr <= 0.22).astype(np.float64)[..., None]
        out = bg_c * (1.0 - 0.85 * disk) + fg_c * (0.85 * disk)
        return np.clip(out * (1.0 - 0.85 * boss) + c_turq * (0.85 * boss), 0.0, 1.0)

    # `dsn_ixtle_chevron`: Sana'a / Chiricahua stepped juss-chevron weave
    zig = 0.5 + 0.24 * (2.0 * np.abs(((u * 8.0) % 1.0) - 0.5) - 0.5)
    c_chalk = np.asarray(srgb_hex_to_lin("#e2dacb"), dtype=np.float64)[None, None, :]
    band1 = (np.abs(v - zig) < 0.12).astype(np.float64)[..., None]
    band2 = (np.abs(v - zig) < 0.045).astype(np.float64)[..., None]
    weave = 0.92 + 0.08 * np.cos(v * 30.0 * math.pi) * np.cos(u * 24.0 * math.pi)
    out = (bg_c * weave[..., None]) * (1.0 - 0.88 * band1) + fg_c * (0.88 * band1)
    return np.clip(out * (1.0 - 0.80 * band2) + c_chalk * (0.80 * band2), 0.0, 1.0)


def _sample_dsn_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.24) -> np.ndarray:
    if key in ("dsn_ixtle_chevron", "dsn_copper_disk"):
        return _procedural_dasri_motif(key, w, h, fg, bg)
    if key not in _DSN_MOTIF_CACHE:
        rel = DSN_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _DSN_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _DSN_MOTIF_CACHE[key]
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


@contextmanager
def dasri_native_motif_scope():
    verify_dasri_patterns()
    register_palette(DSN_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in DSN_PATTERNS or base in ("dsn_ixtle_chevron", "dsn_copper_disk"):
            return _sample_dsn_motif(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


def _dsn_low_neckline(name: str, paint: Any, host_parts: Any) -> Part:
    z_hi = core.TOP - 0.011
    z_lo = core.TOP - 0.032
    nb = _proud_belt(name, z_lo, z_hi, paint, host_parts, clearance=0.0065)
    nb.P[..., 2] = np.minimum(nb.P[..., 2], z_hi)
    return nb


def _dsn_safe_gorget(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.090, v_point: float = 0.022) -> Part:
    g = _proud_gorget(name, width, paint, host_parts, drop=drop, v_point=v_point)
    g.P[..., 2] = np.minimum(g.P[..., 2], core.TOP - 0.010)
    return g


def _dsn_compile(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
) -> Dict[str, Any]:
    flat_pts = _flat(parts)
    z_torso_cap = float(core.TOP) - 0.0095
    for pt in flat_pts:
        if slot == "torso" and getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.minimum(pt.P[..., 2], z_torso_cap)
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d.setdefault("disable_auto_band_metal", True)
        pnt = getattr(pt, "paint", None) or {}
        if pnt.get("bands") and "pbr_bands" not in pbr_d:
            _, len_m = pt.lengths()
            len_m = max(float(len_m), 1e-4)
            p_bands = []
            for b_tup in pnt.get("bands", []):
                if len(b_tup) >= 5 and isinstance(b_tup[0], str):
                    where_b, f0_b, f1_b, _, fg_c = b_tup[:5]
                    fg_arr = np.asarray(fg_c, dtype=np.float32)
                    is_brass_gold = (fg_arr[0] > 0.32 and fg_arr[1] > 0.16 and fg_arr[0] > fg_arr[2] * 1.55)
                    is_silver = (fg_arr.min() > 0.42 and (fg_arr.max() - fg_arr.min()) < 0.10)
                    if is_brass_gold or is_silver:
                        if where_b == "bottom":
                            z0_b, z1_b = max(0.0, len_m - float(f1_b)), max(0.0, len_m - float(f0_b))
                        else:
                            z0_b, z1_b = float(f0_b), float(f1_b)
                        if z1_b > z0_b:
                            p_bands.append((z0_b, z1_b, 0.90, 0.27))
            if p_bands:
                pbr_d["pbr_bands"] = p_bands
        pt.pbr = pbr_d
    ent = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture="dasri",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    _strip_head_weights_and_clamp_torso_glb(GODOT_CHAR_DIR / ent["glb"], slot=slot, z_max_torso=float(core.TOP) - 0.0082)
    return ent


# ===========================================================================================================
# 2. SIX 100% AUTHENTIC DASRI, JUSS-CHEVRON & JABAL MARTIAL TIERS (`dsn_{m,f}_*`, `6 x 6 x 2 = 72` PIECES)
# ===========================================================================================================
def _tier_1_dasri_ixtle_agave_skirmisher(s: str) -> List[Dict[str, Any]]:
    """1. `dasri_ixtle_agave_skirmisher` — `R: msh_chevron_straight_sword`, `L: msh_chevron_scabbard`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_ixtle = P("dsn_ixtle_agave", 0.07, [
        B("bottom", 0.0, 0.048, "dsn_ixtle_chevron", "dsn_dragon_crimson", "dsn_ixtle_agave", 0.05),
    ], [PN(0.0, 1.0, "dsn_sadu_horn", "dsn_dragon_crimson", "dsn_ixtle_agave", 0.18)], fabric="cloth.weave.burlap")
    p_buck = P("dsn_smoke_buck", 0.05, [
        B("bottom", 0.0, 0.036, "dsn_sadu_band", "dsn_juss_chalk", "dsn_dragon_crimson", 0.05),
    ], fabric="leather.buckskin")
    p_crimson = P("dsn_dragon_crimson", 0.04, [
        B("bottom", 0.0, 0.020, "solid", "dsn_juss_chalk"),
    ], fabric=COTTON)
    p_copper = P("dsn_nahhas_copper", 0.03, fabric="metal.bronze")
    p_turq = P("dsn_oasis_turq", 0.02, fabric="metal.bronze")

    gid_h = f"dsn_{s}_ixtle_skirmisher_headband"
    cap = _tag_pbr(_spherical_skull_bowl(gid_h + "_cap", p_ixtle, f_brow=0.65, ease=0.0182, crown_lift=0.0175), pattern="dasri/sadu-desert-horn", pat_albedo_mix=0.45)
    warband = _tag_pbr(_brow_band(gid_h + "_warband", p_crimson, f0=0.65, f1=0.79, ease=0.022), pattern="nomad/sadu-band", pat_albedo_mix=0.55)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_suncloth", cap, p_ixtle, drop=0.064, flare=0.022)
    items.append(_dsn_compile(gid_h, "Jabal Agave-Ixtle & Crimson War-Headband", "head", [cap, warband, nape], covers_hair=True))

    gid_t = f"dsn_{s}_ixtle_skirmisher_jerkin"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_jerkin", TOP - 0.011, WAIST - 0.058, 0.021, p_ixtle, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="dasri/sadu-desert-horn", pat_albedo_mix=0.50,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_buck), pattern="nomad/sadu-band", pat_albedo_mix=0.42)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    yoke = _dsn_safe_gorget(gid_t + "_buckskin_yoke", 0.114, p_buck, [trunk], drop=0.090, v_point=0.024)
    ncol = _dsn_low_neckline(gid_t + "_neck", p_crimson, [trunk, yoke])
    baldric = _proud_baldric(gid_t + "_sword_baldric", p_copper, [trunk, yoke], width=0.048, clearance=0.0106)
    belt = _tag_pbr(_proud_belt(gid_t + "_sash", WAIST - 0.038, WAIST + 0.030, p_crimson, [trunk, baldric], clearance=0.0104), pattern="nomad/sadu-band", pat_albedo_mix=0.56)
    concho = _centerline_medallion(gid_t + "_turq_concho", CHEST + 0.014, 0.029, p_turq, [trunk, yoke, baldric])
    items.append(_dsn_compile(gid_t, "Jabal Agave-Ixtle & Smoke-Buckskin Skirmisher War-Shirt", "torso", [trunk, slvs, yoke, ncol, baldric, belt, concho]))

    gid_g = f"dsn_{s}_ixtle_skirmisher_wraps"
    items.append(_dsn_compile(gid_g, "Jabal Woven-Ixtle & Copper Sword-Skirmisher Wraps", "gloves", _sealed_gloves(gid_g, p_ixtle, p_buck, finger_paint=p_copper)))

    gid_l = f"dsn_{s}_ixtle_skirmisher_sirwal"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_buck, bag=0.014), pattern="nomad/lining-muted", pat_albedo_mix=0.42)
    items.append(_dsn_compile(gid_l, "Arfwai Smoke-Buckskin & Sadu Skirmisher Breeches", "legs", trw, legged=True))

    gid_f = f"dsn_{s}_ixtle_skirmisher_boots"
    sole_p = P("dsn_goat_black", 0.04, fabric="leather.cuir_bouilli")
    items.append(_dsn_compile(gid_f, "Chiricahua-Jabal Upturned Ndee Cactus-Stalker Boots", "feet", _proud_boots(gid_f, sole_p, p_buck, cuff_paint=p_crimson, upturned_paint=p_buck)))

    gid_b = f"dsn_{s}_ixtle_skirmisher_pack"
    pad_pts, pm = _dorsal_pad(gid_b, p_ixtle, host_torso=[trunk])
    satchel, pc = _dorsal_box(gid_b + "_ixtle_bag", pm, -0.02, 0.0, 0.15, 0.19, 0.052, p_ixtle)
    flask = tube(gid_b + "_mezcal_flask", [pc + np.array([-0.068, 0.024, -0.05]), pc + np.array([0.068, 0.024, 0.09])], [0.026, 0.022], p_copper, n=12, rigid_joint="Spine2")
    items.append(_dsn_compile(gid_b, "Jabal Woven-Ixtle Scrip & Copper Mezcal Canteen", "back", _lock_dorsal([pad_pts, satchel, flask])))
    return items


def _tier_2_dasri_solta_chevron_spearman(s: str) -> List[Dict[str, Any]]:
    """2. `dasri_solta_chevron_spearman` — `R: msh_chevron_spear`, `L: msh_dasri_oryx_buckler`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_chalk = P("dsn_juss_chalk", 0.05, [
        B("bottom", 0.0, 0.048, "dsn_sadu_band", "dsn_dragon_crimson", "dsn_goat_black", 0.05),
    ], [PN(0.0, 1.0, "dsn_juss_hirz", "dsn_chevron_amber", "dsn_juss_chalk", 0.16)], fabric=COTTON)
    p_indigo = P("dsn_ebad_indigo", 0.04, [
        B("bottom", 0.0, 0.042, "dsn_ixtle_chevron", "dsn_chevron_amber", "dsn_ebad_indigo", 0.05),
    ], fabric="cloth.bazin.damask")
    p_oryx = P("dsn_oryx_umber", 0.04, [
        B("bottom", 0.0, 0.014, "solid", "dsn_chevron_amber"),
    ], fabric="leather.cuir_bouilli")
    p_iqal = P("dsn_goat_black", 0.06, fabric="cloth.tent.black")

    gid_h = f"dsn_{s}_solta_spearman_wrap"
    keff = _tag_pbr(_spherical_skull_bowl(gid_h + "_keffiyeh", p_chalk, f_brow=0.64, ease=0.0188), pattern="dasri/juss-qamariya-hirz", pat_albedo_mix=0.46)
    iqal = _brow_band(gid_h + "_iqal_coils", p_iqal, f0=0.65, f1=0.80, ease=0.023)
    litham = _outside_in_litham_veil(gid_h + "_salt_litham", p_indigo)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_tail", keff, p_chalk, drop=0.070, flare=0.024)
    items.append(_dsn_compile(gid_h, "Solta Chalk Keffiyeh, Goat-Hair Iqal & Indigo Litham", "head", [keff, iqal, litham, nape], covers_hair=True, covers_face=True))

    gid_t = f"dsn_{s}_solta_spearman_tunic"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_tunic", TOP - 0.011, WAIST - 0.058, 0.021, p_indigo, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="dasri/juss-qamariya-hirz", pat_albedo_mix=0.48,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_chalk), pattern="nomad/sadu-band", pat_albedo_mix=0.46)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gor = _dsn_safe_gorget(gid_t + "_oryx_gorget", 0.114, p_oryx, [trunk], drop=0.092, v_point=0.024)
    ncol = _dsn_low_neckline(gid_t + "_neck", p_oryx, [trunk, gor])
    plds = _proud_pauldrons(gid_t, p_oryx, [trunk, gor])
    belt = _tag_pbr(_proud_belt(gid_t + "_sadu_belt", WAIST - 0.040, WAIST + 0.032, p_chalk, [trunk]), pattern="nomad/sadu-band", pat_albedo_mix=0.58)
    boss = _centerline_medallion(gid_t + "_oryx_boss", CHEST + 0.014, 0.031, P("dsn_chevron_amber", 0.03, fabric="metal.brass"), [trunk, gor])
    items.append(_dsn_compile(gid_t, "Solta Indigo-Bazin & Boiled-Oryx Chevron Spearman Tunic", "torso", [trunk, slvs, gor, ncol, plds, belt, boss]))

    gid_g = f"dsn_{s}_solta_spearman_bracers"
    items.append(_dsn_compile(gid_g, "Solta Boiled-Oryx & Sadu Spearman Bracers", "gloves", _sealed_gloves(gid_g, p_oryx, p_chalk)))

    gid_l = f"dsn_{s}_solta_spearman_sirwal"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_chalk, bag=0.015), pattern="nomad/lining-muted", pat_albedo_mix=0.38)
    tas = hinged_tassets(gid_l, p_oryx, trim_paint=p_indigo, lames=2, ease=0.024)
    items.append(_dsn_compile(gid_l, "Solta Salt-Pan Chalk Sirwal & Oryx Thigh-Flaps", "legs", [trw, tas], legged=True))

    gid_f = f"dsn_{s}_solta_spearman_boots"
    items.append(_dsn_compile(gid_f, "Solta Salt-Crusted Oryx-Hide March Boots", "feet", _proud_boots(gid_f, p_iqal, p_oryx, cuff_paint=p_indigo)))

    gid_b = f"dsn_{s}_solta_spearman_mantle"
    cp = _tag_pbr(_dorsal_cape(gid_b, core.WAIST - 0.12, p_chalk, [trunk, gor, belt]), pattern="nomad/sadu-band", pat_albedo_mix=0.54)
    items.append(_dsn_compile(gid_b, "Solta Sadu-Striped Desert Aba Mantle", "back", [cp]))
    return items


def _tier_3_dasri_jabal_copper_camel_warden(s: str) -> List[Dict[str, Any]]:
    """3. `dasri_jabal_copper_camel_warden` — `R: msh_dasri_camel_lance`, `L: msh_dasri_oryx_buckler`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_cop_lam = P("dsn_nahhas_copper", 0.03, [
        B("top", 0.0, 0.012, "solid", "dsn_oasis_turq"),
        B("bottom", 0.0, 0.016, "solid", "dsn_chevron_amber"),
    ], [PN(0.0, 1.0, "dsn_copper_disk", "dsn_nahhas_copper", "dsn_oryx_umber", 0.18)], fabric="armor.lamellar.bronze")
    p_indigo = P("dsn_ebad_indigo", 0.04, [
        B("bottom", 0.0, 0.044, "dsn_sadu_horn", "dsn_juss_chalk", "dsn_dragon_crimson", 0.05),
    ], fabric="cloth.bazin.damask")
    p_horn = P("dsn_horn_dark", 0.04, fabric="armor.lamellar.horn")
    p_plume = P("dsn_juss_chalk", 0.05, [B("top", 0.0, 0.018, "solid", "dsn_dragon_crimson")], fabric="plumage.feathers.raptor")

    gid_h = f"dsn_{s}_copper_camel_helm"
    bowl = _spherical_skull_bowl(gid_h + "_kulah", p_cop_lam, f_brow=0.645, ease=0.0185)
    brow = _tag_pbr(_brow_band(gid_h + "_turban_rim", p_indigo, f0=0.645, f1=0.80, ease=0.023), pattern="dasri/sadu-desert-horn", pat_albedo_mix=0.54)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_cop_lam, drop=0.070, flare=0.024)
    a, b, up, bk, left = head_frame()
    horns = [
        tube(f"{gid_h}_ibex_{tg}", [
            a + (b - a) * 0.78 + left * (sx * 0.068) - bk * 0.012,
            a + (b - a) * 0.92 + left * (sx * 0.088) + bk * 0.016,
            a + (b - a) * 1.02 + left * (sx * 0.062) + bk * 0.048,
        ], [0.013, 0.009, 0.004], p_horn, n=8, rigid_joint="Head")
        for sx, tg in ((-1.0, "R"), (1.0, "L"))
    ]
    items.append(_dsn_compile(gid_h, "Jabal Sign-of-the-Horns Copper Kulah Helm", "head", [bowl, brow, nape, horns], covers_hair=True))

    gid_t = f"dsn_{s}_copper_camel_corselet"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_corselet", TOP - 0.011, WAIST - 0.058, 0.022, p_cop_lam, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="dasri/juss-qamariya-hirz", pat_albedo_mix=0.34,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_indigo), pattern="dasri/sadu-desert-horn", pat_albedo_mix=0.52)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gor = _dsn_safe_gorget(gid_t + "_copper_gorget", 0.116, p_cop_lam, [trunk], drop=0.092, v_point=0.024)
    ncol = _dsn_low_neckline(gid_t + "_neck", p_horn, [trunk, gor])
    plds = _proud_pauldrons(gid_t, p_cop_lam, [trunk, gor])
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.032, p_indigo, [trunk]), pattern="nomad/sadu-band", pat_albedo_mix=0.56)
    turq_med = _centerline_medallion(gid_t + "_hirz_turq", CHEST + 0.014, 0.033, P("dsn_oasis_turq", 0.02, fabric="metal.bronze"), [trunk, gor])
    items.append(_dsn_compile(gid_t, "Jabal Nahhas Copper-Disk Lamellar Camel-Warden Corselet", "torso", [trunk, slvs, gor, ncol, plds, belt, turq_med]))

    gid_g = f"dsn_{s}_copper_camel_gauntlets"
    items.append(_dsn_compile(gid_g, "Jabal Hammered-Copper & Indigo Camel-Lancer Gauntlets", "gloves", _sealed_gloves(gid_g, p_cop_lam, p_horn)))

    gid_l = f"dsn_{s}_copper_camel_breeches"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_indigo, bag=0.015), pattern="dasri/sadu-desert-horn", pat_albedo_mix=0.46)
    tas = hinged_tassets(gid_l, p_cop_lam, trim_paint=p_horn, lames=3, ease=0.025)
    items.append(_dsn_compile(gid_l, "Jabal Indigo Riding Sirwal & Copper-Disk Tassets", "legs", [trw, tas], legged=True))

    gid_f = f"dsn_{s}_copper_camel_boots"
    items.append(_dsn_compile(gid_f, "Jabal Copper-Cuffed Ndee Camel-Lancer Boots", "feet", _proud_boots(gid_f, p_horn, p_cop_lam, cuff_paint=p_indigo, upturned_paint=p_cop_lam)))

    gid_b = f"dsn_{s}_copper_camel_pack"
    pad_pts, pm = _dorsal_pad(gid_b, p_indigo, host_torso=[trunk])
    case_pt, pc = _dorsal_box(gid_b + "_saddle_bag", pm, -0.02, 0.0, 0.16, 0.20, 0.054, p_horn)
    _tag_pbr(case_pt, pattern="dasri/sadu-desert-horn", pat_albedo_mix=0.54)
    plume_rod = tube(gid_b + "_ostrich_tuft", [pc + np.array([0.0, 0.024, 0.06]), pc + np.array([0.0, 0.032, 0.17])], [0.014, 0.022], p_plume, n=10, rigid_joint="Spine2")
    items.append(_dsn_compile(gid_b, "Jabal Ostrich-Plumed Dromedary Patrol Saddle-Pack", "back", _lock_dorsal([pad_pts, case_pt, plume_rod])))
    return items


def _tier_4_dasri_juss_chevron_saber_rider(s: str) -> List[Dict[str, Any]]:
    """4. `dasri_juss_chevron_saber_rider` — `R: msh_chevron_curved_saber`, `L: msh_chevron_scabbard`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_juss = P("dsn_juss_chalk", 0.04, [
        B("bottom", 0.0, 0.046, "dsn_juss_hirz", "dsn_chevron_amber", "dsn_dragon_crimson", 0.05),
    ], [PN(0.0, 1.0, "dsn_juss_hirz", "dsn_chevron_amber", "dsn_juss_chalk", 0.18)], fabric="cloth.brocade.damask")
    p_silver = P("dsn_niello_silver", 0.02, [
        B("bottom", 0.0, 0.008, "solid", "dsn_oasis_turq"),
    ], fabric="metal.steel.brushed")
    p_amber = P("dsn_chevron_amber", 0.03, [B("bottom", 0.0, 0.008, "solid", "dsn_horn_dark")], fabric="metal.brass")
    p_crimson = P("dsn_dragon_crimson", 0.05, [
        B("bottom", 0.0, 0.038, "dsn_sadu_horn", "dsn_juss_chalk", "dsn_dragon_crimson", 0.05),
    ], fabric=WOOL)

    gid_h = f"dsn_{s}_chevron_saber_kulah"
    bowl = _spherical_skull_bowl(gid_h + "_kulah", p_silver, f_brow=0.645, ease=0.0185)
    iqal = _tag_pbr(_brow_band(gid_h + "_iqal_keffiyeh", p_juss, f0=0.645, f1=0.81, ease=0.023), pattern="dasri/juss-qamariya-hirz", pat_albedo_mix=0.55)
    nape = _tag_pbr(_extrude_nape_guard_from_bowl(gid_h + "_keffiyeh_tail", bowl, p_crimson, drop=0.072, flare=0.024), pattern="dasri/sadu-desert-horn", pat_albedo_mix=0.52)
    finial = crest(gid_h + "_spike", 0.024, p_amber, a0=-0.5, a1=0.7, host_part=bowl)
    items.append(_dsn_compile(gid_h, "Juss-Chevron Silver-Niello Kulah & Keffiyeh", "head", [bowl, iqal, nape, finial], covers_hair=True))

    gid_t = f"dsn_{s}_chevron_saber_coat"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_coat", TOP - 0.011, WAIST - 0.058, 0.021, p_juss, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="dasri/juss-qamariya-hirz", pat_albedo_mix=0.56,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_crimson), pattern="dasri/sadu-desert-horn", pat_albedo_mix=0.48)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gorget = _dsn_safe_gorget(gid_t + "_niello_gorget", 0.112, p_silver, [trunk], drop=0.090, v_point=0.022)
    ncol = _dsn_low_neckline(gid_t + "_neck", p_amber, [trunk, gorget])
    baldric = _proud_baldric(gid_t + "_saber_baldric", p_amber, [trunk, gorget], width=0.050, clearance=0.0108)
    belt = _tag_pbr(_proud_belt(gid_t + "_sadu_belt", WAIST - 0.038, WAIST + 0.032, p_crimson, [trunk, baldric], clearance=0.0106), pattern="nomad/sadu-band", pat_albedo_mix=0.55)
    hirz = _centerline_medallion(gid_t + "_hirz_box", CHEST + 0.014, 0.032, p_silver, [trunk, gorget, baldric])
    items.append(_dsn_compile(gid_t, "Juss-Chevron Qamariya Cavalry Coat & Silver Hirz", "torso", [trunk, slvs, gorget, ncol, baldric, belt, hirz]))

    gid_g = f"dsn_{s}_chevron_saber_bazuband"
    hand_p = P("dsn_horn_dark", 0.04, fabric="leather.polished")
    items.append(_dsn_compile(gid_g, "Juss-Chevron Silver-Niello Cavalry Bazubands", "gloves", _sealed_gloves(gid_g, p_silver, hand_p, finger_paint=p_amber)))

    gid_l = f"dsn_{s}_chevron_saber_sirwal"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_crimson, ease=0.015, bag=0.016), pattern="dasri/sadu-desert-horn", pat_albedo_mix=0.45)
    tas = hinged_tassets(gid_l, P("dsn_horn_dark", 0.04, fabric="leather.cuir_bouilli"), trim_paint=p_amber, lames=3, ease=0.025)
    items.append(_dsn_compile(gid_l, "Juss-Chevron Sadu Cavalry Sirwal & Riding Tassets", "legs", [trw, tas], legged=True))

    gid_f = f"dsn_{s}_chevron_saber_boots"
    sole_p = P("dsn_goat_black", 0.04, fabric="leather.polished")
    shaft_p = P("dsn_horn_dark", 0.04, [B("top", 0.0, 0.024, "solid", "dsn_chevron_amber")], fabric="leather.polished")
    items.append(_dsn_compile(gid_f, "Juss-Chevron Brass-Cuffed Ndee Cavalry Boots", "feet", _proud_boots(gid_f, sole_p, shaft_p, cuff_paint=p_silver, upturned_paint=p_amber)))

    gid_b = f"dsn_{s}_chevron_saber_bisht"
    cp = _tag_pbr(_dorsal_cape(gid_b, core.CROTCH - 0.08, p_crimson, [trunk, gorget, baldric, belt]), pattern="dasri/juss-qamariya-hirz", pat_albedo_mix=0.45)
    items.append(_dsn_compile(gid_b, "Juss-Chevron Crimson & Qamariya Cavalry Bisht", "back", [cp]))
    return items


def _tier_5_dasri_juss_chevron_mace_guard(s: str) -> List[Dict[str, Any]]:
    """5. `dasri_juss_chevron_mace_guard` — `R: msh_chevron_mace`, `L: msh_dasri_oryx_buckler`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_brz = P("dsn_chevron_amber", 0.03, [
        B("top", 0.0, 0.012, "solid", "dsn_juss_chalk"),
        B("bottom", 0.0, 0.014, "solid", "dsn_horn_dark"),
    ], fabric="armor.lamellar.bronze")
    p_sadu = P("dsn_horn_dark", 0.05, [
        B("bottom", 0.0, 0.044, "dsn_sadu_band", "dsn_juss_chalk", "dsn_dragon_crimson", 0.05),
    ], [PN(0.0, 1.0, "dsn_sadu_horn", "dsn_chevron_amber", "dsn_horn_dark", 0.16)], fabric="cloth.quilted.diamond")
    p_silver = P("dsn_niello_silver", 0.02, fabric="metal.iron")

    gid_h = f"dsn_{s}_chevron_mace_casque"
    bowl = _spherical_skull_bowl(gid_h + "_bowl", p_brz, f_brow=0.645, ease=0.0185)
    brow = _tag_pbr(_brow_band(gid_h + "_sadu_brow", p_sadu, f0=0.645, f1=0.79, ease=0.0225), pattern="nomad/sadu-band", pat_albedo_mix=0.58)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_mail_nape", bowl, p_silver, drop=0.072, flare=0.024)
    comb = crest(gid_h + "_chevron_comb", 0.028, p_brz, host_part=bowl)
    items.append(_dsn_compile(gid_h, "Juss-Chevron Bronze & Mail Citadel Guard Casque", "head", [bowl, brow, nape, comb], covers_hair=True))

    gid_t = f"dsn_{s}_chevron_mace_cuirass"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_cuirass", TOP - 0.011, WAIST - 0.058, 0.023, p_brz, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="dasri/juss-qamariya-hirz", pat_albedo_mix=0.35,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_sadu), pattern="nomad/sadu-band", pat_albedo_mix=0.52)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gorget = _dsn_safe_gorget(gid_t + "_gorget", 0.116, p_silver, [trunk], drop=0.094, v_point=0.024)
    ncol = _dsn_low_neckline(gid_t + "_neck", p_silver, [trunk, gorget])
    plds = _proud_pauldrons(gid_t, p_brz, [trunk, gorget])
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.032, p_sadu, [trunk]), pattern="dasri/sadu-desert-horn", pat_albedo_mix=0.55)
    boss = _centerline_medallion(gid_t + "_chevron_boss", CHEST + 0.014, 0.034, p_brz, [trunk, gorget])
    items.append(_dsn_compile(gid_t, "Juss-Chevron Bronze Lamellar Citadel Cuirass", "torso", [trunk, slvs, gorget, ncol, plds, belt, boss]))

    gid_g = f"dsn_{s}_chevron_mace_gauntlets"
    items.append(_dsn_compile(gid_g, "Juss-Chevron Bronze-Splint Mace Gauntlets", "gloves", _sealed_gloves(gid_g, p_brz, p_sadu, finger_paint=p_silver)))

    gid_l = f"dsn_{s}_chevron_mace_tassets"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_sadu, bag=0.010), pattern="nomad/lining-muted", pat_albedo_mix=0.45)
    tas = hinged_tassets(gid_l, p_brz, trim_paint=p_silver, lames=4, ease=0.025)
    items.append(_dsn_compile(gid_l, "Juss-Chevron Quilted Trews & Bronze-Chevron Tassets", "legs", [trw, tas], legged=True))

    gid_f = f"dsn_{s}_chevron_mace_greaves"
    sole_p = P("dsn_goat_black", 0.04, fabric="leather.cuir_bouilli")
    items.append(_dsn_compile(gid_f, "Juss-Chevron Bronze-Greaved Citadel Boots", "feet", _proud_boots(gid_f, sole_p, p_brz, cuff_paint=p_silver)))

    gid_b = f"dsn_{s}_chevron_mace_pack"
    pad_pts, pm = _dorsal_pad(gid_b, p_sadu, host_torso=[trunk])
    chest_pt, pc = _dorsal_box(gid_b + "_watch_chest", pm, -0.02, 0.0, 0.16, 0.19, 0.056, p_sadu)
    _tag_pbr(chest_pt, pattern="dasri/juss-qamariya-hirz", pat_albedo_mix=0.52)
    shield_boss = rosette(gid_b + "_tower_seal", pc + np.array([0.0, 0.032, 0.01]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.054, p_brz, n=16, thick=0.012, rigid_joint="Spine2")
    items.append(_dsn_compile(gid_b, "Juss-Chevron Tower-Watch Brass-Bound Pack", "back", _lock_dorsal([pad_pts, chest_pt, shield_boss])))
    return items


def _tier_6_dasri_jabal_reflex_bowman(s: str) -> List[Dict[str, Any]]:
    """6. `dasri_jabal_reflex_bowman` — `L: msh_dasri_jabal_reflex_bow`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_crimson = P("dsn_dragon_crimson", 0.04, [
        B("bottom", 0.0, 0.044, "dsn_sadu_green_p", "dsn_juss_chalk", "dsn_sadu_green", 0.05),
    ], [PN(0.0, 1.0, "dsn_sadu_horn", "dsn_juss_chalk", "dsn_dragon_crimson", 0.18)], fabric=COTTON)
    p_green = P("dsn_sadu_green", 0.05, [
        B("bottom", 0.0, 0.038, "dsn_sadu_green_p", "dsn_juss_chalk", "dsn_dragon_crimson", 0.05),
    ], [PN(0.0, 1.0, "dsn_lining_green", "dsn_juss_chalk", "dsn_sadu_green", 0.16)], fabric=WOOL)
    p_horn = P("dsn_horn_dark", 0.04, [
        B("top", 0.0, 0.012, "solid", "dsn_juss_chalk"),
        B("bottom", 0.0, 0.012, "solid", "dsn_dragon_crimson"),
    ], fabric="armor.lamellar.horn")
    p_turq = P("dsn_oasis_turq", 0.02, fabric="metal.bronze")

    gid_h = f"dsn_{s}_jabal_bowman_headband"
    cap = _tag_pbr(_spherical_skull_bowl(gid_h + "_cap", p_green, f_brow=0.66, ease=0.0180, crown_lift=0.0170), pattern="nomad/lining-muted.green", pat_albedo_mix=0.52)
    headband = _tag_pbr(_brow_band(gid_h + "_warband", p_crimson, f0=0.66, f1=0.79, ease=0.0215), pattern="nomad/sadu-band.green", pat_albedo_mix=0.58)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_sun_cloth", cap, P("dsn_juss_chalk", 0.05, [B("bottom", 0.0, 0.016, "solid", "dsn_dragon_crimson")], fabric=COTTON), drop=0.062, flare=0.020)
    items.append(_dsn_compile(gid_h, "Jabal Crimson & Oasis-Sadu Bowman Head-Wrap", "head", [cap, headband, nape], covers_hair=True))

    gid_t = f"dsn_{s}_jabal_bowman_jerkin"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_tunic", TOP - 0.011, WAIST - 0.058, 0.020, p_crimson, ease_bottom=0.018, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="dasri/sadu-desert-horn", pat_albedo_mix=0.54,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_green), pattern="nomad/sadu-band.green", pat_albedo_mix=0.48)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    chest_guard = _dsn_safe_gorget(gid_t + "_horn_guard", 0.110, p_horn, [trunk], drop=0.088, v_point=0.020)
    ncol = _dsn_low_neckline(gid_t + "_neck", p_horn, [trunk, chest_guard])
    baldric = _proud_baldric(gid_t + "_quiver_strap", p_horn, [trunk, chest_guard], width=0.048, clearance=0.0106)
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.036, WAIST + 0.030, p_green, [trunk, baldric], clearance=0.0104), pattern="nomad/sadu-band.green", pat_albedo_mix=0.55)
    concho = _centerline_medallion(gid_t + "_turq_concho", CHEST + 0.014, 0.028, p_turq, [trunk, chest_guard, baldric])
    items.append(_dsn_compile(gid_t, "Jabal Sadu-Horn Archer Tunic & Ibex-Horn String-Guard", "torso", [trunk, slvs, chest_guard, ncol, baldric, belt, concho]))

    gid_g = f"dsn_{s}_jabal_bowman_bracers"
    items.append(_dsn_compile(gid_g, "Jabal Ibex-Horn & Sinew Reflex-Bow Bracers", "gloves", _sealed_gloves(gid_g, p_horn, P("dsn_smoke_buck", 0.05, fabric="leather.buckskin"))))

    gid_l = f"dsn_{s}_jabal_bowman_sirwal"
    sir_p = P("dsn_juss_chalk", 0.05, [
        B("bottom", 0.0, 0.044, "dsn_sadu_green_p", "dsn_dragon_crimson", "dsn_sadu_green", 0.05),
    ], fabric=COTTON)
    trw = _tag_pbr(_tucked_trousers(gid_l, sir_p, ease=0.014, bag=0.014), pattern="nomad/lining-muted.green", pat_albedo_mix=0.36)
    items.append(_dsn_compile(gid_l, "Jabal Chalk-Linen & Oasis-Sadu Bowman Sirwal", "legs", trw, legged=True))

    gid_f = f"dsn_{s}_jabal_bowman_boots"
    sole_p = P("dsn_goat_black", 0.04, fabric="leather.buckskin")
    items.append(_dsn_compile(gid_f, "Jabal Crimson-Cuffed Wadi Bowman Boots", "feet", _proud_boots(gid_f, sole_p, p_horn, cuff_paint=p_crimson, upturned_paint=p_horn)))

    gid_b = f"dsn_{s}_jabal_bowman_quiver"
    pad_pts, pm = _dorsal_pad(gid_b, p_green, host_torso=[trunk])
    bow_case, _ = _dorsal_box(gid_b + "_bow_holster", pm, -0.03, -0.02, 0.13, 0.21, 0.048, p_horn)
    q_bot = pm + np.array([-0.045, 0.028, -0.11])
    q_top = pm + np.array([0.065, 0.032, 0.12])
    quiver = _tag_pbr(tube(gid_b + "_quiver", [q_bot, q_top], [0.030, 0.034], p_crimson, n=12, rigid_joint="Spine2"), pattern="dasri/sadu-desert-horn", pat_albedo_mix=0.55)
    arrows = [
        tube(
            f"{gid_b}_arrow_{ai}",
            [q_top + np.array([dx_a, 0.0, -0.02]), q_top + np.array([dx_a + 0.038, 0.005, 0.095])],
            [0.0045, 0.0055],
            P("dsn_juss_chalk", 0.03, [B("top", 0.0, 0.024, "solid", "dsn_dragon_crimson")], fabric="plumage.feathers.raptor"),
            n=6,
            rigid_joint="Spine2",
        )
        for ai, dx_a in enumerate((-0.015, -0.005, 0.005, 0.015))
    ]
    items.append(_dsn_compile(gid_b, "Jabal Horn-and-Sadu Reflex-Bow Quiver", "back", _lock_dorsal([pad_pts, bow_case, quiver, arrows])))
    return items


def build_dasri_for_sex(sex: str) -> List[Dict[str, Any]]:
    out: List[Dict[str, Any]] = []
    out.extend(_tier_1_dasri_ixtle_agave_skirmisher(sex))
    out.extend(_tier_2_dasri_solta_chevron_spearman(sex))
    out.extend(_tier_3_dasri_jabal_copper_camel_warden(sex))
    out.extend(_tier_4_dasri_juss_chevron_saber_rider(sex))
    out.extend(_tier_5_dasri_juss_chevron_mace_guard(sex))
    out.extend(_tier_6_dasri_jabal_reflex_bowman(sex))
    return out


# ===========================================================================================================
# 3. PRESERVE BASE `peoples.json` TIERS (WITH CLEAN DASRI HOLDS) + APPEND 6 AUTHENTIC DASRI MARTIAL TIERS
# ===========================================================================================================
BASE_DASRI_HOLD_OVERRIDES: Dict[str, Dict[str, str]] = {
    "clan_herder":    {"R": "msh_chevron_spear",          "L": "msh_dasri_oryx_buckler"},
    "canyon_warden":  {"R": "msh_chevron_straight_sword", "L": "msh_chevron_scabbard"},
    "aquifer_warden": {"R": "msh_dasri_nimcha_sabre",     "L": "msh_dasri_oryx_buckler"},
}

ORPHANED_OLD_DSN_PREFIXES: Tuple[str, ...] = (
    "obsidian_shell_",
    "tachylite_warden_",
    "brimstone_scout_",
)

NEW_DASRI_TIERS: List[Tuple[str, float, str, Dict[str, str], Dict[str, str]]] = [
    (
        "dasri_ixtle_agave_skirmisher",
        0.025000,
        "Jabal & Arfwai Agave-Ixtle Straight-Sword Skirmisher",
        {
            "head": "ixtle_skirmisher_headband",
            "torso": "ixtle_skirmisher_jerkin",
            "gloves": "ixtle_skirmisher_wraps",
            "legs": "ixtle_skirmisher_sirwal",
            "feet": "ixtle_skirmisher_boots",
            "back": "ixtle_skirmisher_pack",
        },
        {"R": "msh_chevron_straight_sword", "L": "msh_chevron_scabbard"},
    ),
    (
        "dasri_solta_chevron_spearman",
        0.025000,
        "Solta Salt-Pan & Juss-Chevron Spearman",
        {
            "head": "solta_spearman_wrap",
            "torso": "solta_spearman_tunic",
            "gloves": "solta_spearman_bracers",
            "legs": "solta_spearman_sirwal",
            "feet": "solta_spearman_boots",
            "back": "solta_spearman_mantle",
        },
        {"R": "msh_chevron_spear", "L": "msh_dasri_oryx_buckler"},
    ),
    (
        "dasri_jabal_copper_camel_warden",
        0.025000,
        "Jabal Copper-Disk Lamellar Camel-Lance Warden",
        {
            "head": "copper_camel_helm",
            "torso": "copper_camel_corselet",
            "gloves": "copper_camel_gauntlets",
            "legs": "copper_camel_breeches",
            "feet": "copper_camel_boots",
            "back": "copper_camel_pack",
        },
        {"R": "msh_dasri_camel_lance", "L": "msh_dasri_oryx_buckler"},
    ),
    (
        "dasri_juss_chevron_saber_rider",
        0.025000,
        "Dasri Juss-Chevron Silver-Niello Saber Cavalryman",
        {
            "head": "chevron_saber_kulah",
            "torso": "chevron_saber_coat",
            "gloves": "chevron_saber_bazuband",
            "legs": "chevron_saber_sirwal",
            "feet": "chevron_saber_boots",
            "back": "chevron_saber_bisht",
        },
        {"R": "msh_chevron_curved_saber", "L": "msh_chevron_scabbard"},
    ),
    (
        "dasri_juss_chevron_mace_guard",
        0.025000,
        "Dasri Juss-Chevron Flanged-Mace Citadel Guard",
        {
            "head": "chevron_mace_casque",
            "torso": "chevron_mace_cuirass",
            "gloves": "chevron_mace_gauntlets",
            "legs": "chevron_mace_tassets",
            "feet": "chevron_mace_greaves",
            "back": "chevron_mace_pack",
        },
        {"R": "msh_chevron_mace", "L": "msh_dasri_oryx_buckler"},
    ),
    (
        "dasri_jabal_reflex_bowman",
        0.025000,
        "Jabal Wadi Horn-and-Sinew Reflex-Bow Marksman",
        {
            "head": "jabal_bowman_headband",
            "torso": "jabal_bowman_jerkin",
            "gloves": "jabal_bowman_bracers",
            "legs": "jabal_bowman_sirwal",
            "feet": "jabal_bowman_boots",
            "back": "jabal_bowman_quiver",
        },
        {"L": "msh_dasri_jabal_reflex_bow"},
    ),
]


def _remove_orphaned_andaru_dsn_pieces() -> int:
    removed = 0
    for body_id, s_ch in (("mpfb_male", "m"), ("mpfb_female", "f")):
        pdir = GODOT_CHAR_DIR / "pieces" / body_id
        for stem in ORPHANED_OLD_DSN_PREFIXES:
            for fp in pdir.glob(f"dsn_{s_ch}_{stem}*"):
                if fp.is_file():
                    fp.unlink()
                    removed += 1
    return removed


def _build_people_entry() -> Dict[str, Any]:
    peoples_data = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    base_entry = copy.deepcopy(next(p for p in peoples_data if p["id"] == "dasri"))

    # Replace legacy Ash-Nomad holds inherited from base `peoples.json` with authentic Dasri / Juss-Chevron holds
    for sex_key in ("male", "female"):
        for tid_ov, hold_ov in BASE_DASRI_HOLD_OVERRIDES.items():
            if tid_ov in base_entry["outfits"].get(sex_key, {}):
                base_entry["outfits"][sex_key][tid_ov]["hold"] = dict(hold_ov)

    new_share_total = sum(Decimal(f"{w:.6f}") for _, w, _, _, _ in NEW_DASRI_TIERS)  # 0.150000
    remain_scale = Decimal("1.000000") - new_share_total                              # 0.850000

    pos_tiers: List[List[Any]] = []
    zero_tiers: List[List[Any]] = []
    for tid, w in base_entry["tiers"]:
        if float(w) > 0.0:
            scaled = (Decimal(str(w)) * remain_scale).quantize(Decimal("0.000001"))
            pos_tiers.append([tid, float(scaled)])
        else:
            zero_tiers.append([tid, 0.0])

    for tid, w, lbl, slots_stem, hold_dict in NEW_DASRI_TIERS:
        pos_tiers.append([tid, round(float(w), 6)])
        base_entry.setdefault("tier_labels", {})[tid] = lbl
        for sex_key, s_ch in (("male", "m"), ("female", "f")):
            outf: Dict[str, Any] = {sl: f"dsn_{s_ch}_{stem}" for sl, stem in slots_stem.items()}
            outf["hold"] = dict(hold_dict)
            outf["godot_native"] = True
            base_entry["outfits"][sex_key][tid] = outf

    dec_sum = sum(Decimal(f"{w:.6f}") for _, w in pos_tiers)
    if dec_sum != Decimal("1.000000"):
        diff = Decimal("1.000000") - dec_sum
        pos_tiers[0][1] = float(Decimal(f"{pos_tiers[0][1]:.6f}") + diff)

    base_entry["tiers"] = pos_tiers + zero_tiers
    base_entry["godot_native"] = True
    return base_entry


def main() -> None:
    t0 = time.perf_counter()
    n_removed = _remove_orphaned_andaru_dsn_pieces()
    if n_removed:
        print(f"[dasri_native] Cleaned {n_removed} orphaned Andaru `dsn_*` files from pieces/.")

    with dasri_native_motif_scope():
        print("[dasri_native] Compiling 36 mpfb_male Dasri/Juss-Chevron/Jabal martial garments (6 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_dasri_for_sex("m")

        print("[dasri_native] Compiling 36 mpfb_female Dasri/Juss-Chevron/Jabal martial garments (6 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_dasri_for_sex("f")

    people_entry = _build_people_entry()
    props_map = {
        p["id"]: p
        for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]
    }

    assert len(male_items) == 36 and len(female_items) == 36, f"Expected 36M+36F, got {len(male_items)}M+{len(female_items)}F!"
    tiers = people_entry["tiers"]
    assert len(tiers) == 22, f"Expected 22 tiers (16 base + 6 new), got {len(tiers)}!"
    seen_zero = False
    pos_dec_sum = Decimal("0.000000")
    for tid, w in tiers:
        if float(w) == 0.0:
            seen_zero = True
        else:
            assert not seen_zero, f"Positive-share tier {tid} placed AFTER a 0.0-share tier!"
            pos_dec_sum += Decimal(f"{w:.6f}")
    assert pos_dec_sum == Decimal("1.000000"), f"Positive shares sum to {pos_dec_sum} != 1.000000!"
    assert tiers[-1] == ["pc_mezcalero_corsair", 0.0], f"pc_mezcalero_corsair must sit strictly LAST, got {tiers[-1]}!"

    m_ids = {it["id"]: it["slot"] for it in male_items}
    f_ids = {it["id"]: it["slot"] for it in female_items}
    for sex_key, id_map in (("male", m_ids), ("female", f_ids)):
        for tid, _ in tiers:
            outf = people_entry["outfits"][sex_key][tid]
            for hk, pid in outf.get("hold", {}).items():
                assert pid in props_map, f"Unknown prop {pid} in {sex_key}.{tid}"
                assert props_map[pid]["hand"] == hk, f"Hand mismatch on {pid}: expected {props_map[pid]['hand']}, got {hk}"
                assert props_map[pid].get("people") != "andaru" and "ash_nomad" not in pid, f"Forbidden Ash-Nomad prop {pid} on Dasri {tid}!"
        for tid, _, _, _, _ in NEW_DASRI_TIERS:
            outf = people_entry["outfits"][sex_key][tid]
            assert outf.get("godot_native") is True
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf[sl]
                assert gid in id_map and id_map[gid] == sl, f"Slot mismatch {sex_key}.{tid}.{sl}: {gid}"

    ser_check = json.dumps(people_entry).lower()
    assert "ash_nomad" not in ser_check and "andaru" not in ser_check, "Found forbidden ash_nomad/andaru string in Dasri people_entry!"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="dasri",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
