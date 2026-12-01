#!/usr/bin/env python3
"""Godot-Native Tabisti (*Ibisen & Reed-Lake*) Arms-Matched Wardrobe Builder (`tabisti_native.py`).

Preserves 100% of `tabisti`'s existing 15 tiers from `godot/data/characters/peoples.json` and authors
5 bespoke, color-and-material-matched Godot-native v2 1K PBR + `UV2` beveled M+F martial tiers
(`15 -> 20` M+F tiers; `5 x 6 x 2 = 60` new garments, prefix `tbn_{m,f}_*`) equipping 100% of the
unequipped Tabisti Tuareg-Amazigh & Andean-Inka arms (`msh_tabisti_*`):

  1. `ibisen_takouba_adarga_nobles`   — `R: msh_tabisti_takouba_sword`, `L: msh_tabisti_adarga`
  2. `reed_inka_star_mace_guard`      — `R: msh_tabisti_star_mace`, `L: msh_tabisti_inka_square_shield`
  3. `scarp_copper_axe_warden`        — `R: msh_tabisti_copper_axe`, `L: msh_tabisti_fusion_shield`
  4. `verge_round_shield_skirmisher`  — `R: msh_tabisti_waraka_sling`, `L: msh_tabisti_round_hide_shield`
  5. `tin_terrace_hide_buckler_scout` — `R: msh_tabisti_flyssa_dagger`, `L: msh_tabisti_tuareg_arer`

Writes isolated manifest `godot/tools/godot_native_garments/out/tabisti_manifest.json` (`0` files touched
in `core/charactermodels/`). Keeps `0.0`-share `pc_azure_emir` & `pc_scarp_warden` strictly LAST.

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/tabisti_native.py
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
from scipy.spatial import cKDTree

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

import compiler as _compiler  # noqa: E402
from compiler import (  # noqa: E402
    compile_godot_garment,
    register_palette,
    write_culture_manifest,
)
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame  # noqa: E402
from garments.paint import P, B, PN, COTTON, WOOL  # noqa: E402
from garments.types.torso import torso_tube, stand_collar, collar_disc, band, cape, pauldron  # noqa: E402
from garments.types.armor import hinged_tassets  # noqa: E402
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.headgear import head_landmarks_exact, crest, horn  # noqa: E402
from garments.types.accoutrements import blob, tube as _acc_tube, rosette  # noqa: E402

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
# 1. TABISTI (`Ibisen` & `Reed-Lake`) PALETTE & PATTERN BINDINGS (`patterns/tabisti/*`, `patterns/reedlake/*`)
# ===========================================================================================================
TBN_PALETTE_HEX = {
    "tbn_alasho_indigo":  "#142352",   # Deep metallic-sheen indigo tagelmust/bazin
    "tbn_midnight_veil":  "#0d1533",   # Darkest indigo litham shadow fold
    "tbn_liikofi_teal":   "#196256",   # Liikofi shore-market teal-turquoise
    "tbn_adarga_parch":   "#d6b894",   # Embossed white/parchment adarga antelope hide (#b6997a..#e09b62)
    "tbn_adarga_ochre":   "#bd834d",   # Tooled ochre-tan adarga & arer hide (#bc8655 / #aa733e)
    "tbn_russet_hide":    "#6e3f28",   # Fusion-shield & sling russet leather (#6e4130 / #843f2e)
    "tbn_oxblood_tooled": "#5c1b12",   # Takouba grip & sheath oxblood-crimson leather (#58250a / #7a1e10)
    "tbn_cochineal_red":  "#8c2224",   # Andean chakana cochineal crimson (#4e212f..#9a1a22)
    "tbn_terracotta":     "#a84a2a",   # Terrace chakana terracotta (#c36b23)
    "tbn_hammer_copper":  "#b86c22",   # Hammered scarp copper & star-mace bronze (#cd8904 / #a25e23)
    "tbn_tin_bronze":     "#db9534",   # Bright tin-bronze & Tuareg yaz brass (#ed912d / #f9af36)
    "tbn_tin_mirror":     "#c7ced6",   # Brushed Ibisen tin-mirror & silver tizerzai (#858491)
    "tbn_totora_reed":    "#b89348",   # Reed-Lake plaited totora sedge (#d0a756)
    "tbn_peat_umber":     "#2c2119",   # Dark chonta-palm & abyssal peat (#362112 / #2c2319)
    "tbn_salt_ecru":      "#ebe4d6",   # Sub-Rim salt-bleached cotton
}

TBN_PATTERNS = {
    "tbn_chakana_uncu":   "tabisti/chakana-tocapu-uncu",
    "tbn_tin_tizerzai":   "tabisti/tin-mirror-tizerzai",
    "tbn_awayo":          "reedlake/awayo",
    "tbn_reed_band":      "reedlake/band",
    "tbn_chakana":        "reedlake/chakana",
    "tbn_chakana_red":    "reedlake/chakana-textile-red",
    "tbn_chakana_terra":  "reedlake/chakana-textile-terracotta",
    "tbn_reed_lattice":   "reedlake/reed-lattice",
}
_TBN_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size > 2048:
        return rp
    return None


def verify_tabisti_patterns() -> None:
    for k, rel in TBN_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None:
            raise FileNotFoundError(f"Missing Tabisti/Reed-Lake pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_tbn_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.24) -> np.ndarray:
    if key not in _TBN_MOTIF_CACHE:
        rel = TBN_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _TBN_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _TBN_MOTIF_CACHE[key]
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
def tabisti_motif_scope():
    verify_tabisti_patterns()
    register_palette(TBN_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in TBN_PATTERNS:
            return _sample_tbn_motif(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# 2. LAYER-SAFE GEOMETRY, OUTSIDE-IN LITHAM VEIL & PBR TAGGING HELPERS
# ===========================================================================================================
from chichani_native import (  # noqa: E402
    _flat,
    _tag_pbr,
    _dense_surface_pts,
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


def _outside_in_litham_veil(name: str, paint: Any, f_bot: float = -0.11, span_pi: float = 0.56, clearance: float = 0.0195) -> Part:
    """Oral-cavity-safe outside-in raycast Tuareg *litham* lower-face veil (`garments-and-armor.md` §3.3: `0.035 < r_skin < 0.190` + `>= 19 mm`)."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    f_top = max(0.28, float(f_eyes) - 0.10)  # Bridge of nose just below pupils -> covers_face=True
    R_v, C_v = 12, 25
    Q = np.zeros((R_v, C_v, 3), dtype=np.float64)
    az_vals = np.linspace(-span_pi * math.pi, span_pi * math.pi, C_v)
    for ri in range(R_v):
        vf = ri / float(R_v - 1)
        f_cur = f_top * (1.0 - vf) + float(f_bot) * vf
        c_ax = a + up * (f_cur * h_span)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            h_hit = (0.30 - float(t_in)) if t_in is not None else None
            r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.190) else 0.112
            pleat = 0.0038 * (vf ** 1.25) * (0.5 + 0.5 * math.cos(az * 9.0))
            Q[ri, cj] = c_ax + d_r * (r_skin + clearance + pleat)
    return Part(name, Q, False, ["body"] * R_v, paint, rigid_joint="Head")


def _tbn_compile(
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
    for pt in flat_pts:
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
                    is_warm_metal = (fg_arr[0] > 0.32 and fg_arr[1] > 0.16 and fg_arr[0] > fg_arr[2] * 1.5)
                    is_tin_silver = (fg_arr.min() > 0.45 and (fg_arr.max() - fg_arr.min()) < 0.12)
                    if is_warm_metal or is_tin_silver:
                        if where_b == "bottom":
                            z0_b, z1_b = max(0.0, len_m - float(f1_b)), max(0.0, len_m - float(f0_b))
                        else:
                            z0_b, z1_b = float(f0_b), float(f0_b) + max(0.004, float(f1_b) - float(f0_b))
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
        culture="tabisti",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    return ent


# ===========================================================================================================
# 3. FIVE TABISTI ARMS-MATCHED MARTIAL TIERS (`tbn_{m,f}_*`, `5 x 6 x 2 = 60` PIECES)
# ===========================================================================================================
def _tier_1_takouba_adarga_nobles(s: str) -> List[Dict[str, Any]]:
    """1. `ibisen_takouba_adarga_nobles` — `R: msh_tabisti_takouba_sword`, `L: msh_tabisti_adarga`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_bazin = P("tbn_alasho_indigo", 0.04, [
        B("bottom", 0.0, 0.044, "tbn_chakana_uncu", "tbn_tin_bronze", "tbn_alasho_indigo", 0.05),
    ], [PN(0.0, 1.0, "tbn_tin_tizerzai", "tbn_tin_mirror", "tbn_alasho_indigo", 0.16)], fabric="cloth.bazin.damask")
    p_adarga = P("tbn_adarga_parch", 0.04, [
        B("top", 0.0, 0.012, "solid", "tbn_oxblood_tooled"),
        B("bottom", 0.0, 0.014, "solid", "tbn_hammer_copper"),
    ], [PN(0.0, 1.0, "tbn_chakana_uncu", "tbn_adarga_ochre", "tbn_adarga_parch", 0.14)], fabric="leather.cuir_bouilli")
    p_copper = P("tbn_hammer_copper", 0.03, [B("bottom", 0.0, 0.010, "solid", "tbn_tin_mirror")], fabric="metal.bronze")
    p_tin = P("tbn_tin_mirror", 0.02, [B("bottom", 0.0, 0.008, "solid", "tbn_alasho_indigo")], fabric="metal.paktong.brushed")
    p_oxblood = P("tbn_oxblood_tooled", 0.04, [
        B("top", 0.0, 0.008, "solid", "tbn_tin_bronze"),
        B("bottom", 0.0, 0.008, "solid", "tbn_tin_bronze"),
    ], fabric="leather.polished")

    # HEAD: Deep indigo bazin tagelmust turban + outside-in litham veil + tin-mirror tizerzai brow fibula
    gid_h = f"tbn_{s}_noble_indigo_tagelmust"
    crown = _tag_pbr(_spherical_skull_bowl(gid_h + "_crown", p_bazin, f_brow=0.635, ease=0.020, bulge=0.008), pattern="tabisti/tin-mirror-tizerzai", pat_albedo_mix=0.45)
    coil = _tag_pbr(_brow_band(gid_h + "_coil", p_bazin, f0=0.635, f1=0.83, ease=0.024, flare=0.007), pattern="tabisti/tin-mirror-tizerzai", pat_albedo_mix=0.48)
    veil = _tag_pbr(_outside_in_litham_veil(gid_h + "_litham", p_bazin), pattern="tabisti/tin-mirror-tizerzai", pat_albedo_mix=0.38)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_tail", crown, p_bazin, drop=0.070, flare=0.022)
    a, b, _, bk, _ = head_frame()
    fibula = rosette(gid_h + "_tizerzai", a + (b - a) * 0.74 - bk * 0.122, -bk, np.array([1.0, 0.0, 0.0]), 0.022, p_tin, n=12, thick=0.009, rigid_joint="Head")
    items.append(_tbn_compile(gid_h, "Ibisen Alasho-Indigo Tagelmust & Tizerzai Litham", "head", [crown, coil, veil, nape, fibula], covers_hair=True, covers_face=True))

    # TORSO: Indigo bazin-damask & embossed adarga-hide noble surcoat + copper gorget + oxblood takouba baldric
    gid_t = f"tbn_{s}_noble_bazin_uncu_robe"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_surcoat", TOP - 0.004, WAIST - 0.058, 0.021, p_bazin, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="tabisti/chakana-tocapu-uncu", pat_albedo_mix=0.48,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_bazin), pattern="tabisti/tin-mirror-tizerzai", pat_albedo_mix=0.45)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_copper, high=0.028)
    gorget = _proud_gorget(gid_t + "_adarga_yoke", 0.114, p_adarga, [trunk], drop=0.092, v_point=0.024)
    baldric = _proud_baldric(gid_t + "_takouba_baldric", p_oxblood, [trunk, gorget], width=0.050, clearance=0.0108)
    belt = _proud_belt(gid_t + "_belt", WAIST - 0.038, WAIST + 0.032, p_adarga, [trunk, baldric], clearance=0.0106)
    khamsa = _centerline_medallion(gid_t + "_khamsa", CHEST + 0.016, 0.032, p_copper, [trunk, gorget, baldric])
    items.append(_tbn_compile(gid_t, "Ibisen Indigo Bazin & Adarga-Hide Imajaghan Surcoat", "torso", [trunk, slvs, col, gorget, baldric, belt, khamsa]))

    # GLOVES: Hammered copper & embossed adarga-parchment noble vambraces
    gid_g = f"tbn_{s}_noble_copper_vambraces"
    items.append(_tbn_compile(gid_g, "Ibisen Hammered Copper & Adarga-Hide Vambraces", "gloves", _sealed_gloves(gid_g, p_adarga, p_oxblood, finger_paint=p_copper)))

    # LEGS: Voluminous indigo bazin riding serouel
    gid_l = f"tbn_{s}_noble_indigo_serouel"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_bazin, ease=0.016, bag=0.018), pattern="tabisti/chakana-tocapu-uncu", pat_albedo_mix=0.42)
    items.append(_tbn_compile(gid_l, "Ibisen Indigo Bazin & Tocapu Riding Serouel", "legs", trw, legged=True))

    # FEET: Oxblood & ochre tooled Maghrebi cavalry boots
    gid_f = f"tbn_{s}_noble_tooled_boots"
    items.append(_tbn_compile(gid_f, "Ibisen Oxblood-and-Ochre Tooled Cavalry Boots", "feet", _proud_boots(gid_f, p_oxblood, p_oxblood, cuff_paint=p_adarga)))

    # BACK: Sweeping indigo & ochre-bordered noble burnous mantle
    gid_b = f"tbn_{s}_noble_burnous_mantle"
    cp = _tag_pbr(_dorsal_cape(gid_b, core.CROTCH - 0.08, p_bazin, [trunk, gorget, baldric, belt]), pattern="tabisti/tin-mirror-tizerzai", pat_albedo_mix=0.45)
    items.append(_tbn_compile(gid_b, "Ibisen Indigo Bazin & Ochre-Bordered Burnous Mantle", "back", [cp]))
    return items


def _tier_2_reed_inka_star_mace_guard(s: str) -> List[Dict[str, Any]]:
    """2. `reed_inka_star_mace_guard` — `R: msh_tabisti_star_mace`, `L: msh_tabisti_inka_square_shield`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_uncu = P("tbn_cochineal_red", 0.05, [
        B("bottom", 0.0, 0.048, "tbn_chakana_uncu", "tbn_tin_bronze", "tbn_cochineal_red", 0.05),
    ], [PN(0.0, 1.0, "tbn_chakana_red", "tbn_tin_bronze", "tbn_cochineal_red", 0.18)], fabric="cloth.quilted.diamond")
    p_brz = P("tbn_tin_bronze", 0.03, [
        B("top", 0.0, 0.012, "solid", "tbn_hammer_copper"),
        B("bottom", 0.0, 0.012, "solid", "tbn_cochineal_red"),
    ], fabric="metal.bronze")
    p_reed = P("tbn_totora_reed", 0.06, [
        B("bottom", 0.0, 0.024, "tbn_reed_band", "tbn_cochineal_red", "tbn_totora_reed", 0.05),
    ], fabric="straw.reed.plaited")

    # HEAD: Hammered tin-bronze & totora-plaited Inka montera war-casque + crescent tumi brow-crest
    gid_h = f"tbn_{s}_starmace_montera_helm"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_brz, f_brow=0.645, ease=0.0185), pattern="reedlake/chakana", pat_albedo_mix=0.35)
    band_h = _tag_pbr(_brow_band(gid_h + "_chakana_band", p_uncu, f0=0.645, f1=0.79, ease=0.022), pattern="tabisti/chakana-tocapu-uncu", pat_albedo_mix=0.55)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_ear_nape", bowl, p_uncu, drop=0.068, flare=0.022)
    comb = crest(gid_h + "_tumi_crest", 0.028, p_brz, host_part=bowl)
    items.append(_tbn_compile(gid_h, "Reed-Lake Tin-Bronze & Chakana Montera War-Casque", "head", [bowl, band_h, nape, comb], covers_hair=True))

    # TORSO: Cochineal-crimson chakana-tocapu quilted uncu + hammered bronze pura pectoral gorget & pauldrons
    gid_t = f"tbn_{s}_starmace_tocapu_uncu"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_uncu", TOP - 0.004, WAIST - 0.058, 0.022, p_uncu, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="tabisti/chakana-tocapu-uncu", pat_albedo_mix=0.58,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_uncu, f_end=0.82), pattern="reedlake/chakana-textile-red", pat_albedo_mix=0.52)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_brz, high=0.028)
    pura = _proud_gorget(gid_t + "_pura_pectoral", 0.116, p_brz, [trunk], drop=0.095, v_point=0.026)
    plds = _proud_pauldrons(gid_t, p_brz, [trunk, pura])
    chumpi = _tag_pbr(_proud_belt(gid_t + "_chumpi", WAIST - 0.040, WAIST + 0.032, p_uncu, [trunk]), pattern="reedlake/awayo", pat_albedo_mix=0.60)
    sun_disc = _centerline_medallion(gid_t + "_chakana_disc", CHEST + 0.016, 0.034, p_brz, [trunk, pura])
    items.append(_tbn_compile(gid_t, "Reed-Lake Chakana-Tocapu Uncu & Bronze Pura Pectoral", "torso", [trunk, slvs, col, pura, plds, chumpi, sun_disc]))

    # GLOVES: Hammered tin-bronze splint vambraces
    gid_g = f"tbn_{s}_starmace_bronze_bracers"
    hand_p = P("tbn_peat_umber", 0.05, fabric="leather.cuir_bouilli")
    items.append(_tbn_compile(gid_g, "Reed-Lake Tin-Bronze Splint Mace-Guard Bracers", "gloves", _sealed_gloves(gid_g, p_brz, hand_p)))

    # LEGS: Awayo-striped knee-trews + bronze-studded uncu hinged tassets
    gid_l = f"tbn_{s}_starmace_chakana_wara_trews"
    awayo_p = P("tbn_peat_umber", 0.05, [
        B("bottom", 0.0, 0.045, "tbn_awayo", "tbn_tin_bronze", "tbn_cochineal_red", 0.05),
    ], [PN(0.0, 1.0, "tbn_awayo", "tbn_tin_bronze", "tbn_peat_umber", 0.15)], fabric=WOOL)
    trw = _tag_pbr(_tucked_trousers(gid_l, awayo_p, bag=0.010), pattern="reedlake/awayo", pat_albedo_mix=0.52)
    tas = hinged_tassets(gid_l, p_brz, trim_paint=p_uncu, lames=3, ease=0.025)
    items.append(_tbn_compile(gid_l, "Reed-Lake Awayo Trews & Bronze-Studded Uncu Tassets", "legs", [trw, tas], legged=True))

    # FEET: Rawhide & bronze shin-guarded pukara war-boots
    gid_f = f"tbn_{s}_starmace_pukara_greaves"
    sole_p = P("tbn_peat_umber", 0.05, fabric="leather.cuir_bouilli")
    items.append(_tbn_compile(gid_f, "Reed-Lake Bronze-Shod Pukara Greave-Boots", "feet", _proud_boots(gid_f, sole_p, p_brz, cuff_paint=p_uncu)))

    # BACK: Plaited totora-reed & chakana-cloth campaign ration q'epi pack
    gid_b = f"tbn_{s}_starmace_totora_pack"
    pad_pts, pm = _dorsal_pad(gid_b, p_uncu, host_torso=[trunk])
    creel, pc = _dorsal_box(gid_b + "_totora_creel", pm, -0.02, 0.0, 0.16, 0.20, 0.062, p_reed)
    _tag_pbr(creel, pattern="reedlake/reed-lattice", pat_albedo_mix=0.58)
    roll = _tag_pbr(tube(gid_b + "_awayo_roll", [pc + np.array([-0.085, 0.010, 0.115]), pc + np.array([0.085, 0.010, 0.115])], 0.028, p_uncu, n=12, rigid_joint="Spine2"), pattern="reedlake/awayo", pat_albedo_mix=0.60)
    boss = rosette(gid_b + "_bronze_seal", pc + np.array([0.0, 0.034, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.044, p_brz, n=14, thick=0.010, rigid_joint="Spine2")
    items.append(_tbn_compile(gid_b, "Reed-Lake Plaited Totora & Awayo Q'epi Pack", "back", _lock_dorsal([pad_pts, creel, roll, boss])))
    return items


def _tier_3_scarp_copper_axe_warden(s: str) -> List[Dict[str, Any]]:
    """3. `scarp_copper_axe_warden` — `R: msh_tabisti_copper_axe`, `L: msh_tabisti_fusion_shield`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_cop_lam = P("tbn_hammer_copper", 0.03, [
        B("top", 0.0, 0.012, "solid", "tbn_tin_bronze"),
        B("bottom", 0.0, 0.014, "solid", "tbn_tin_mirror"),
    ], fabric="armor.lamellar.bronze")
    p_terra = P("tbn_terracotta", 0.05, [
        B("bottom", 0.0, 0.044, "tbn_chakana_terra", "tbn_tin_bronze", "tbn_terracotta", 0.05),
    ], [PN(0.0, 1.0, "tbn_chakana_terra", "tbn_tin_bronze", "tbn_terracotta", 0.18)], fabric=WOOL)
    p_indigo = P("tbn_alasho_indigo", 0.04, [B("bottom", 0.0, 0.018, "solid", "tbn_tin_bronze")], fabric="cloth.bazin")
    p_russet = P("tbn_russet_hide", 0.05, [B("top", 0.0, 0.012, "solid", "tbn_hammer_copper")], fabric="leather.cuir_bouilli")

    # HEAD: Spherical hammered copper cliff-warden cabasset wrapped with indigo & terracotta sweat-coil
    gid_h = f"tbn_{s}_copper_cabasset_tagelmust"
    bowl = _spherical_skull_bowl(gid_h + "_cabasset", p_cop_lam, f_brow=0.645, ease=0.0185)
    coil = _tag_pbr(_brow_band(gid_h + "_sweat_coil", p_indigo, f0=0.645, f1=0.79, ease=0.0225), pattern="tabisti/tin-mirror-tizerzai", pat_albedo_mix=0.42)
    nape = _tag_pbr(_extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_terra, drop=0.066, flare=0.022), pattern="reedlake/chakana-textile-terracotta", pat_albedo_mix=0.55)
    comb = crest(gid_h + "_keel", 0.024, p_cop_lam, host_part=bowl)
    items.append(_tbn_compile(gid_h, "Scarp Warden Hammered-Copper Cabasset & Tagelmust Coil", "head", [bowl, coil, nape, comb], covers_hair=True))

    # TORSO: Hammered copper lamellar cuirass + chakana-terracotta poncho yoke & copper climbing belt
    gid_t = f"tbn_{s}_copper_scale_poncho"
    trunk = torso_tube(gid_t + "_cuirass", TOP - 0.004, WAIST - 0.058, 0.022, p_cop_lam, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02)
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_terra), pattern="reedlake/chakana-textile-terracotta", pat_albedo_mix=0.52)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_indigo, high=0.028)
    poncho_yoke = _tag_pbr(_proud_gorget(gid_t + "_poncho_yoke", 0.118, p_terra, [trunk], drop=0.098, v_point=0.028), pattern="reedlake/chakana-textile-terracotta", pat_albedo_mix=0.58)
    plds = _proud_pauldrons(gid_t, p_cop_lam, [trunk, poncho_yoke])
    belt = _proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.032, p_russet, [trunk])
    boss = _centerline_medallion(gid_t + "_yaz_boss", CHEST + 0.015, 0.032, p_cop_lam, [trunk, poncho_yoke])
    items.append(_tbn_compile(gid_t, "Scarp Warden Copper Lamellar & Chakana-Poncho Cuirass", "torso", [trunk, slvs, col, poncho_yoke, plds, belt, boss]))

    # GLOVES: Riveted copper-plate cliff-warden gauntlets
    gid_g = f"tbn_{s}_copper_gauntlets"
    items.append(_tbn_compile(gid_g, "Scarp Warden Riveted Copper Cliff Gauntlets", "gloves", _sealed_gloves(gid_g, p_cop_lam, p_russet)))

    # LEGS: Peat-umber & indigo wool serouel breeches + copper-riveted leather thigh-tassets
    gid_l = f"tbn_{s}_copper_scarp_breeches"
    trw_p = P("tbn_peat_umber", 0.05, [
        B("bottom", 0.0, 0.042, "tbn_chakana_terra", "tbn_tin_bronze", "tbn_terracotta", 0.05),
    ], fabric="cloth.wool.fulled")
    trw = _tucked_trousers(gid_l, trw_p, bag=0.012)
    tas = hinged_tassets(gid_l, p_russet, trim_paint=p_cop_lam, lames=3, ease=0.025)
    items.append(_tbn_compile(gid_l, "Scarp Warden Wool Breeches & Copper-Riveted Tassets", "legs", [trw, tas], legged=True))

    # FEET: Russet leather & copper-shod cliff-switchback boots
    gid_f = f"tbn_{s}_copper_crampon_boots"
    sole_p = P("tbn_peat_umber", 0.04, fabric="leather.cuir_bouilli")
    items.append(_tbn_compile(gid_f, "Scarp Warden Copper-Shod Switchback Boots", "feet", _proud_boots(gid_f, sole_p, p_russet, cuff_paint=p_cop_lam)))

    # BACK: Coiled cliff-rope & hammered copper anchor pack
    gid_b = f"tbn_{s}_copper_grapnel_pack"
    pad_pts, pm = _dorsal_pad(gid_b, p_terra, host_torso=[trunk])
    box_pt, pc = _dorsal_box(gid_b + "_gear_chest", pm, -0.02, 0.0, 0.16, 0.19, 0.058, p_russet)
    rope_coil = rosette(gid_b + "_rope_coil", pc + np.array([0.0, 0.032, 0.02]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.068, P("tbn_totora_reed", 0.06, fabric="straw.reed.plaited"), n=18, thick=0.016, rigid_joint="Spine2")
    plate = rosette(gid_b + "_copper_cap", pc + np.array([0.0, 0.042, 0.02]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.032, p_cop_lam, n=12, thick=0.010, rigid_joint="Spine2")
    items.append(_tbn_compile(gid_b, "Scarp Warden Cliff-Rope & Hammered Copper Pack", "back", _lock_dorsal([pad_pts, box_pt, rope_coil, plate])))
    return items


def _tier_4_verge_round_shield_skirmisher(s: str) -> List[Dict[str, Any]]:
    """4. `verge_round_shield_skirmisher` — `R: msh_tabisti_waraka_sling`, `L: msh_tabisti_round_hide_shield`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_hide = P("tbn_adarga_ochre", 0.05, [
        B("top", 0.0, 0.012, "solid", "tbn_cochineal_red"),
        B("bottom", 0.0, 0.038, "tbn_reed_band", "tbn_cochineal_red", "tbn_adarga_parch", 0.05),
    ], fabric="leather.cuir_bouilli")
    p_red_wool = P("tbn_cochineal_red", 0.06, [
        B("bottom", 0.0, 0.038, "tbn_awayo", "tbn_adarga_parch", "tbn_cochineal_red", 0.05),
    ], [PN(0.0, 1.0, "tbn_awayo", "tbn_adarga_ochre", "tbn_cochineal_red", 0.16)], fabric=WOOL)
    p_parch = P("tbn_adarga_parch", 0.05, [B("bottom", 0.0, 0.014, "solid", "tbn_cochineal_red")], fabric="leather.buckskin")
    p_copper = P("tbn_hammer_copper", 0.03, fabric="metal.bronze")

    # HEAD: Knit Andean chullo cap wrapped with spare braided russet-and-ochre warak'a sling headband
    gid_h = f"tbn_{s}_skirmisher_waraka_chullo"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_chullo", p_red_wool, f_brow=0.64, ease=0.0185), pattern="reedlake/awayo", pat_albedo_mix=0.52)
    sling_band = _tag_pbr(_brow_band(gid_h + "_waraka_wrap", p_hide, f0=0.64, f1=0.78, ease=0.022), pattern="reedlake/band", pat_albedo_mix=0.55)
    earflaps = _extrude_nape_guard_from_bowl(gid_h + "_earflaps", bowl, p_red_wool, drop=0.064, flare=0.018, span_cols=19)
    items.append(_tbn_compile(gid_h, "Lower-Verge Knit Chullo & Braided Warak'a Headband", "head", [bowl, sling_band, earflaps], covers_hair=True))

    # TORSO: Boiled ochre rawhide & cochineal-awayo skirmisher jerkin + sling-stone pouch baldric
    gid_t = f"tbn_{s}_skirmisher_hide_vest"
    trunk = torso_tube(gid_t + "_jerkin", TOP - 0.004, WAIST - 0.058, 0.021, p_hide, ease_bottom=0.018, n=48, rows=16, hull_from=CHEST + 0.02)
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_red_wool, f_end=0.82), pattern="reedlake/awayo", pat_albedo_mix=0.50)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_red_wool, high=0.026)
    yoke = _tag_pbr(_proud_gorget(gid_t + "_awayo_shawl", 0.112, p_red_wool, [trunk], drop=0.088, v_point=0.020), pattern="reedlake/band", pat_albedo_mix=0.55)
    baldric = _proud_baldric(gid_t + "_sling_baldric", p_parch, [trunk, yoke], width=0.052, clearance=0.0108)
    belt = _proud_belt(gid_t + "_belt", WAIST - 0.038, WAIST + 0.030, p_red_wool, [trunk, baldric], clearance=0.0106)
    buckle = _centerline_medallion(gid_t + "_buckle", WAIST - 0.004, 0.028, p_copper, [trunk, belt])
    items.append(_tbn_compile(gid_t, "Lower-Verge Boiled-Hide & Awayo Skirmisher Jerkin", "torso", [trunk, slvs, col, yoke, baldric, belt, buckle]))

    # GLOVES: Braided rawhide & copper-stud sling-wrist guards
    gid_g = f"tbn_{s}_skirmisher_sling_wraps"
    items.append(_tbn_compile(gid_g, "Lower-Verge Braided Rawhide Warak'a Wrist-Guards", "gloves", _sealed_gloves(gid_g, p_hide, p_parch, finger_paint=p_copper)))

    # LEGS: Salt-ochre & indigo wool terrace skirmisher breeches
    gid_l = f"tbn_{s}_skirmisher_terrace_breeches"
    trw_p = P("tbn_salt_ecru", 0.06, [
        B("bottom", 0.0, 0.044, "tbn_reed_band", "tbn_cochineal_red", "tbn_alasho_indigo", 0.05),
    ], fabric=COTTON)
    items.append(_tbn_compile(gid_l, "Lower-Verge Salt-Ochre & Awayo Skirmisher Breeches", "legs", _tucked_trousers(gid_l, trw_p, bag=0.010), legged=True))

    # FEET: Agile laced rawhide & cochineal-wool cuff skirmisher boots
    gid_f = f"tbn_{s}_skirmisher_rawhide_boots"
    sole_p = P("tbn_peat_umber", 0.05, fabric="leather.cuir_bouilli")
    items.append(_tbn_compile(gid_f, "Lower-Verge Laced Rawhide Skirmisher Boots", "feet", _proud_boots(gid_f, sole_p, p_hide, cuff_paint=p_red_wool)))

    # BACK: Woven totora-reed & rawhide sling-stone ammunition creel
    gid_b = f"tbn_{s}_skirmisher_stone_creel"
    pad_pts, pm = _dorsal_pad(gid_b, p_hide, host_torso=[trunk])
    creel_p = P("tbn_totora_reed", 0.06, [B("top", 0.0, 0.020, "solid", "tbn_cochineal_red")], fabric="straw.reed.plaited")
    creel, pc = _dorsal_box(gid_b + "_stone_basket", pm, -0.02, 0.0, 0.15, 0.19, 0.058, creel_p)
    _tag_pbr(creel, pattern="reedlake/reed-lattice", pat_albedo_mix=0.58)
    lid = rosette(gid_b + "_hide_patch", pc + np.array([0.0, 0.032, 0.01]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.052, p_hide, n=16, thick=0.012, rigid_joint="Spine2")
    items.append(_tbn_compile(gid_b, "Lower-Verge Totora Sling-Stone Ammunition Creel", "back", _lock_dorsal([pad_pts, creel, lid])))
    return items


def _tier_5_tin_terrace_hide_buckler_scout(s: str) -> List[Dict[str, Any]]:
    """5. `tin_terrace_hide_buckler_scout` — `R: msh_tabisti_flyssa_dagger`, `L: msh_tabisti_tuareg_arer`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_teal = P("tbn_liikofi_teal", 0.04, [
        B("bottom", 0.0, 0.042, "tbn_tin_tizerzai", "tbn_tin_mirror", "tbn_alasho_indigo", 0.05),
    ], [PN(0.0, 1.0, "tbn_tin_tizerzai", "tbn_tin_bronze", "tbn_liikofi_teal", 0.15)], fabric="cloth.bazin")
    p_arer = P("tbn_adarga_ochre", 0.05, [
        B("top", 0.0, 0.012, "solid", "tbn_tin_bronze"),
        B("bottom", 0.0, 0.014, "solid", "tbn_peat_umber"),
    ], fabric="leather.buckskin")
    p_brass = P("tbn_tin_bronze", 0.02, [B("bottom", 0.0, 0.008, "solid", "tbn_peat_umber")], fabric="metal.brass")
    p_tin = P("tbn_tin_mirror", 0.02, fabric="metal.paktong.brushed")

    # HEAD: Liikofi-teal & indigo scout tagelmust + outside-in litham veil + tin-mirror brow amulets
    gid_h = f"tbn_{s}_scout_liikofi_litham"
    crown = _tag_pbr(_spherical_skull_bowl(gid_h + "_crown", p_teal, f_brow=0.635, ease=0.0195), pattern="tabisti/tin-mirror-tizerzai", pat_albedo_mix=0.45)
    coil = _brow_band(gid_h + "_coil", P("tbn_alasho_indigo", 0.04, [B("bottom", 0.0, 0.010, "solid", "tbn_tin_bronze")], fabric="cloth.bazin"), f0=0.635, f1=0.81, ease=0.0235)
    veil = _outside_in_litham_veil(gid_h + "_veil", P("tbn_midnight_veil", 0.04, [B("bottom", 0.0, 0.014, "solid", "tbn_tin_bronze")], fabric="cloth.bazin"))
    nape = _extrude_nape_guard_from_bowl(gid_h + "_nape", crown, p_teal, drop=0.064, flare=0.020)
    a, b, _, bk, _ = head_frame()
    amulet = rosette(gid_h + "_tin_amulet", a + (b - a) * 0.74 - bk * 0.120, -bk, np.array([1.0, 0.0, 0.0]), 0.020, p_tin, n=12, thick=0.008, rigid_joint="Head")
    items.append(_tbn_compile(gid_h, "Ibisen Liikofi-Teal Tagelmust & Tin-Mirror Litham", "head", [crown, coil, veil, nape, amulet], covers_hair=True, covers_face=True))

    # TORSO: Antelope-hide & Liikofi-teal bazin scout jerkin + brushed tin-mirror & brass pectoral discs
    gid_t = f"tbn_{s}_scout_tizerzai_jerkin"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_jerkin", TOP - 0.004, WAIST - 0.058, 0.020, p_arer, ease_bottom=0.018, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="tabisti/tin-mirror-tizerzai", pat_albedo_mix=0.32,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_teal), pattern="tabisti/tin-mirror-tizerzai", pat_albedo_mix=0.45)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_brass, high=0.026)
    yoke = _tag_pbr(_proud_gorget(gid_t + "_yoke", 0.110, p_teal, [trunk], drop=0.088, v_point=0.022), pattern="tabisti/tin-mirror-tizerzai", pat_albedo_mix=0.50)
    baldric = _proud_baldric(gid_t + "_flyssa_strap", p_brass, [trunk, yoke], width=0.046, clearance=0.0106)
    belt = _proud_belt(gid_t + "_belt", WAIST - 0.036, WAIST + 0.030, p_brass, [trunk, baldric], clearance=0.0104)
    mirror_disc = _centerline_medallion(gid_t + "_tizerzai_disc", CHEST + 0.016, 0.032, p_tin, [trunk, yoke, baldric])
    items.append(_tbn_compile(gid_t, "Ibisen Antelope-Hide & Tin-Mirror Arer-Scout Jerkin", "torso", [trunk, slvs, col, yoke, baldric, belt, mirror_disc]))

    # GLOVES: Engraved brass-and-hide flyssa duelist cuffs
    gid_g = f"tbn_{s}_scout_brass_cuffs"
    hand_p = P("tbn_peat_umber", 0.04, fabric="leather.polished")
    items.append(_tbn_compile(gid_g, "Ibisen Engraved-Brass Flyssa Duelist Cuffs", "gloves", _sealed_gloves(gid_g, p_brass, hand_p, finger_paint=p_tin)))

    # LEGS: Liikofi-teal & peat-umber desert scout serouel
    gid_l = f"tbn_{s}_scout_desert_serouel"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_teal, ease=0.014, bag=0.014), pattern="tabisti/tin-mirror-tizerzai", pat_albedo_mix=0.40)
    items.append(_tbn_compile(gid_l, "Ibisen Liikofi-Teal Desert Scout Serouel", "legs", trw, legged=True))

    # FEET: High-ankled ochre & brass-buckled Amazigh scout boots
    gid_f = f"tbn_{s}_scout_babouche_boots"
    sole_p = P("tbn_peat_umber", 0.04, fabric="leather.polished")
    items.append(_tbn_compile(gid_f, "Ibisen Ochre-Hide & Brass Amazigh Scout Boots", "feet", _proud_boots(gid_f, sole_p, p_arer, cuff_paint=p_brass)))

    # BACK: Lightweight ochre-and-indigo Amazigh akhnif scout cape
    gid_b = f"tbn_{s}_scout_wayfinder_cloak"
    cloak_p = P("tbn_peat_umber", 0.05, [
        B("bottom", 0.0, 0.050, "tbn_chakana_uncu", "tbn_tin_bronze", "tbn_alasho_indigo", 0.05),
    ], [PN(0.0, 1.0, "tbn_tin_tizerzai", "tbn_adarga_ochre", "tbn_peat_umber", 0.16)], fabric="cloth.wool.fulled")
    cp = _tag_pbr(_dorsal_cape(gid_b, core.WAIST - 0.10, cloak_p, [trunk, yoke, baldric, belt]), pattern="tabisti/chakana-tocapu-uncu", pat_albedo_mix=0.45)
    items.append(_tbn_compile(gid_b, "Ibisen Akhnif Wayfinder Scout Cloak", "back", [cp]))
    return items


def build_tabisti_for_sex(sex: str) -> List[Dict[str, Any]]:
    out: List[Dict[str, Any]] = []
    out.extend(_tier_1_takouba_adarga_nobles(sex))
    out.extend(_tier_2_reed_inka_star_mace_guard(sex))
    out.extend(_tier_3_scarp_copper_axe_warden(sex))
    out.extend(_tier_4_verge_round_shield_skirmisher(sex))
    out.extend(_tier_5_tin_terrace_hide_buckler_scout(sex))
    return out


# ===========================================================================================================
# 4. PRESERVE 100% OF EXISTING `peoples.json` TIERS + APPEND 5 NEW MARTIAL TIERS BEFORE `pc_*`
# ===========================================================================================================
NEW_TABISTI_TIERS: List[Tuple[str, float, str, Dict[str, str], Dict[str, str]]] = [
    (
        "ibisen_takouba_adarga_nobles",
        0.030000,
        "Ibisen Indigo-Tagelmust Takouba & Adarga Imajaghan Noble",
        {
            "head": "noble_indigo_tagelmust",
            "torso": "noble_bazin_uncu_robe",
            "gloves": "noble_copper_vambraces",
            "legs": "noble_indigo_serouel",
            "feet": "noble_tooled_boots",
            "back": "noble_burnous_mantle",
        },
        {"R": "msh_tabisti_takouba_sword", "L": "msh_tabisti_adarga"},
    ),
    (
        "reed_inka_star_mace_guard",
        0.030000,
        "Reed-Lake Pukara Star-Mace & Tocapu-Shield Guard",
        {
            "head": "starmace_montera_helm",
            "torso": "starmace_tocapu_uncu",
            "gloves": "starmace_bronze_bracers",
            "legs": "starmace_chakana_wara_trews",
            "feet": "starmace_pukara_greaves",
            "back": "starmace_totora_pack",
        },
        {"R": "msh_tabisti_star_mace", "L": "msh_tabisti_inka_square_shield"},
    ),
    (
        "scarp_copper_axe_warden",
        0.030000,
        "Sub-Rim Scarp Hammered-Copper Axe & Fusion-Shield Warden",
        {
            "head": "copper_cabasset_tagelmust",
            "torso": "copper_scale_poncho",
            "gloves": "copper_gauntlets",
            "legs": "copper_scarp_breeches",
            "feet": "copper_crampon_boots",
            "back": "copper_grapnel_pack",
        },
        {"R": "msh_tabisti_copper_axe", "L": "msh_tabisti_fusion_shield"},
    ),
    (
        "verge_round_shield_skirmisher",
        0.030000,
        "Lower-Verge Warak'a Sling & Round-Hide Skirmisher",
        {
            "head": "skirmisher_waraka_chullo",
            "torso": "skirmisher_hide_vest",
            "gloves": "skirmisher_sling_wraps",
            "legs": "skirmisher_terrace_breeches",
            "feet": "skirmisher_rawhide_boots",
            "back": "skirmisher_stone_creel",
        },
        {"R": "msh_tabisti_waraka_sling", "L": "msh_tabisti_round_hide_shield"},
    ),
    (
        "tin_terrace_hide_buckler_scout",
        0.030000,
        "Ibisen Tin-Terrace Flyssa & Tuareg-Arer Scout",
        {
            "head": "scout_liikofi_litham",
            "torso": "scout_tizerzai_jerkin",
            "gloves": "scout_brass_cuffs",
            "legs": "scout_desert_serouel",
            "feet": "scout_babouche_boots",
            "back": "scout_wayfinder_cloak",
        },
        {"R": "msh_tabisti_flyssa_dagger", "L": "msh_tabisti_tuareg_arer"},
    ),
]


def _build_people_entry() -> Dict[str, Any]:
    peoples_data = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    base_entry = copy.deepcopy(next(p for p in peoples_data if p["id"] == "tabisti"))

    new_share_total = sum(Decimal(f"{w:.6f}") for _, w, _, _, _ in NEW_TABISTI_TIERS)  # 0.150000
    remain_scale = Decimal("1.000000") - new_share_total                                # 0.850000

    pos_tiers: List[List[Any]] = []
    zero_tiers: List[List[Any]] = []
    for tid, w in base_entry["tiers"]:
        if float(w) > 0.0:
            scaled = (Decimal(str(w)) * remain_scale).quantize(Decimal("0.000001"))
            pos_tiers.append([tid, float(scaled)])
        else:
            zero_tiers.append([tid, 0.0])

    for tid, w, lbl, slots_stem, hold_dict in NEW_TABISTI_TIERS:
        pos_tiers.append([tid, round(float(w), 6)])
        base_entry.setdefault("tier_labels", {})[tid] = lbl
        for sex_key, s_ch in (("male", "m"), ("female", "f")):
            outf: Dict[str, Any] = {sl: f"tbn_{s_ch}_{stem}" for sl, stem in slots_stem.items()}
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
    with tabisti_motif_scope():
        print("[tabisti_native] Compiling 30 mpfb_male Tabisti martial garments (5 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_tabisti_for_sex("m")

        print("[tabisti_native] Compiling 30 mpfb_female Tabisti martial garments (5 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_tabisti_for_sex("f")

    people_entry = _build_people_entry()
    props_map = {
        p["id"]: p
        for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]
    }

    assert len(male_items) == 30 and len(female_items) == 30, f"Expected 30M+30F, got {len(male_items)}M+{len(female_items)}F!"
    tiers = people_entry["tiers"]
    assert len(tiers) == 20, f"Expected 20 tiers (15 base + 5 new), got {len(tiers)}!"
    seen_zero = False
    pos_dec_sum = Decimal("0.000000")
    for tid, w in tiers:
        if float(w) == 0.0:
            seen_zero = True
        else:
            assert not seen_zero, f"Positive-share tier {tid} placed AFTER a 0.0-share tier!"
            pos_dec_sum += Decimal(f"{w:.6f}")
    assert pos_dec_sum == Decimal("1.000000"), f"Positive shares sum to {pos_dec_sum} != 1.000000!"
    assert [t for t, _ in tiers[-2:]] == ["pc_azure_emir", "pc_scarp_warden"], f"PCs must sit strictly LAST, got {tiers[-2:]}!"

    m_ids = {it["id"]: it["slot"] for it in male_items}
    f_ids = {it["id"]: it["slot"] for it in female_items}
    for sex_key, id_map in (("male", m_ids), ("female", f_ids)):
        for tid, _, _, _, _ in NEW_TABISTI_TIERS:
            outf = people_entry["outfits"][sex_key][tid]
            assert outf.get("godot_native") is True
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf[sl]
                assert gid in id_map and id_map[gid] == sl, f"Slot mismatch {sex_key}.{tid}.{sl}: {gid}"
            for hk, pid in outf.get("hold", {}).items():
                assert pid in props_map, f"Unknown prop {pid} in {sex_key}.{tid}"
                assert props_map[pid]["hand"] == hk, f"Hand mismatch on {pid}: expected {props_map[pid]['hand']}, got {hk}"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="tabisti",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
