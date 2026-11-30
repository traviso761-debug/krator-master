#!/usr/bin/env python3
"""Godot-Native Dasri & Andaru Ash-Nomads Arms-Matched Wardrobe Builder (`dasri_native.py`).

Preserves 100% of `dasri`'s existing 16 tiers from `godot/data/characters/peoples.json` and authors
6 bespoke, color-and-material-matched Godot-native v2 1K PBR + `UV2` beveled M+F martial tiers
(`16 -> 22` M+F tiers; `6 x 6 x 2 = 72` new garments, prefix `dsn_{m,f}_*`) equipping 100% of all 9
previously unequipped Andaru Ash-Nomad (`5`), Juss-Chevron (`3`), and Jabal (`1`) cultural arms:

  1. `andaru_obsidian_shell_raider`   — `R: msh_ash_nomad_obsidian_blade`, `L: msh_ash_nomad_oval_shell_shield`
  2. `andaru_tachylite_panel_warden`  — `R: msh_ash_nomad_hatchet`, `L: msh_ash_nomad_tall_panel_shield`
  3. `andaru_brimstone_buckler_scout` — `R: msh_chevron_spear`, `L: msh_ash_nomad_buckler`
  4. `dasri_juss_chevron_saber_rider` — `R: msh_chevron_curved_saber`, `L: msh_dasri_oryx_buckler`
  5. `dasri_juss_chevron_mace_guard`  — `R: msh_chevron_mace`, `L: msh_ash_nomad_curved_shield`
  6. `dasri_jabal_reflex_bowman`      — `L: msh_dasri_jabal_reflex_bow`

Coordinates directly with on-disk `core/materials/patterns/andaru/*`, `patterns/ashnomad/*`,
`patterns/dasri/*`, and `patterns/nomad/*` sheets. Keeps `0.0`-share `pc_mezcalero_corsair` strictly LAST.
Writes isolated manifest `godot/tools/godot_native_garments/out/dasri_manifest.json` (`0` files touched
in `core/charactermodels/`).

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

import compiler as _compiler  # noqa: E402
from compiler import (  # noqa: E402
    compile_godot_garment,
    register_palette,
    write_culture_manifest,
)
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import Part, J, L, R, set_body, head_frame  # noqa: E402
from garments.paint import P, B, PN, COTTON, WOOL  # noqa: E402
from garments.types.torso import torso_tube, stand_collar  # noqa: E402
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
# 1. ANDARU ASH-NOMAD & DASRI JUSS-CHEVRON / JABAL PALETTE & ON-DISK PATTERN BINDINGS
# ===========================================================================================================
DSN_PALETTE_HEX = {
    "dsn_tachylite":      "#26292d",   # Obsidian-tachylite volcanic glass (#242b2d / #36373c)
    "dsn_ash_charcoal":   "#1d1b19",   # Andaru soot-black tent wool & hatchet haft (#1c1916 / #22221f)
    "dsn_shell_umber":    "#594129",   # Oval-shell carapace & sinew brown (#76522c / #48331d)
    "dsn_ash_tan":        "#8f7657",   # Tall-panel shield rawhide & ash-buckskin (#8b6f52 / #a1845e)
    "dsn_brimstone_gold": "#d6a92e",   # Brimstone-plume sulphur yellow-gold (#d6ae34 / #f5b31c)
    "dsn_ember_rust":     "#ba4c18",   # Ash-nomad lining-ember & chevron spear rust (#d56c13 / #ba2905)
    "dsn_nazca_slate":    "#475c7d",   # Medallion-giant & nazca-panel.blue ash-slate (#4f6994)
    "dsn_juss_chalk":     "#e2dacb",   # Juss gypsum tower-plaster white (#e2dacb)
    "dsn_dragon_crimson": "#9e1f1c",   # Jabal reflex-bow & Dragon's-Blood crimson (#c32d16 / #561102)
    "dsn_chevron_amber":  "#cc8a29",   # Juss-Chevron flanged-mace & saber brass-amber (#efaf54 / #b36e1a)
    "dsn_niello_silver":  "#b5b7ba",   # Juss-Chevron curved-saber burnished steel/silver (#b4b3b2)
    "dsn_sadu_green":     "#3d5935",   # Wahat & Jabal oasis sadu-band green
    "dsn_oasis_turq":     "#1f7d75",   # Kimberlite & hirz turquoise cabochon
    "dsn_horn_dark":      "#382315",   # Ibex/oryx horn & dark walnut (#322410 / #4b2c0a)
}

DSN_PATTERNS = {
    "dsn_brimstone_weave":  "andaru/brimstone-plume-weave",
    "dsn_tachylite_scale":  "andaru/obsidian-tachylite-scale",
    "dsn_fret_band":        "ashnomad/fret-band",
    "dsn_fret_blue":        "ashnomad/fret-band.blue",
    "dsn_lining_crawlers":  "ashnomad/lining-crawlers",
    "dsn_lining_ember":     "ashnomad/lining-ember",
    "dsn_med_giant":        "ashnomad/medallion-giant",
    "dsn_med_sun":          "ashnomad/medallion-sun",
    "dsn_nazca_panel":      "ashnomad/nazca-panel",
    "dsn_nazca_blue":       "ashnomad/nazca-panel.blue",
    "dsn_juss_hirz":        "dasri/juss-qamariya-hirz",
    "dsn_sadu_horn":        "dasri/sadu-desert-horn",
    "dsn_sadu_band":        "nomad/sadu-band",
    "dsn_sadu_green_p":     "nomad/sadu-band.green",
    "dsn_lining_muted":     "nomad/lining-muted",
    "dsn_lining_green":     "nomad/lining-muted.green",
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
            raise FileNotFoundError(f"Missing Andaru/Ash-Nomad/Dasri pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_dsn_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.24) -> np.ndarray:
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
        if base in DSN_PATTERNS:
            return _sample_dsn_motif(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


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
    return compile_godot_garment(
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


# ===========================================================================================================
# 2. SIX ANDARU ASH-NOMAD & DASRI ARMS-MATCHED MARTIAL TIERS (`dsn_{m,f}_*`, `6 x 6 x 2 = 72` PIECES)
# ===========================================================================================================
def _tier_1_andaru_obsidian_shell_raider(s: str) -> List[Dict[str, Any]]:
    """1. `andaru_obsidian_shell_raider` — `R: msh_ash_nomad_obsidian_blade`, `L: msh_ash_nomad_oval_shell_shield`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_tachy = P("dsn_tachylite", 0.04, [
        B("top", 0.0, 0.012, "solid", "dsn_ash_tan"),
        B("bottom", 0.0, 0.014, "dsn_fret_band", "dsn_brimstone_gold", "dsn_shell_umber", 0.05),
    ], [PN(0.0, 1.0, "dsn_tachylite_scale", "dsn_ash_tan", "dsn_tachylite", 0.16)], fabric="stone.obsidian.pancake_flaked")
    p_shell = P("dsn_shell_umber", 0.05, [
        B("bottom", 0.0, 0.016, "solid", "dsn_tachylite"),
    ], [PN(0.0, 1.0, "dsn_lining_crawlers", "dsn_ember_rust", "dsn_shell_umber", 0.16)], fabric="leather.chitin.carapace")
    p_ash_hide = P("dsn_ash_tan", 0.05, [
        B("bottom", 0.0, 0.040, "dsn_lining_crawlers", "dsn_ember_rust", "dsn_ash_charcoal", 0.05),
    ], fabric="leather.buckskin")

    # HEAD: Sculpted oval-carapace & flaked-tachylite ash-raider helm + cinder-veil litham
    gid_h = f"dsn_{s}_obsidian_shell_helm"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_shell, f_brow=0.64, ease=0.0185), pattern="andaru/obsidian-tachylite-scale", pat_albedo_mix=0.45)
    brow = _tag_pbr(_brow_band(gid_h + "_fret_brow", p_tachy, f0=0.64, f1=0.79, ease=0.0225), pattern="ashnomad/fret-band", pat_albedo_mix=0.52)
    veil = _tag_pbr(_outside_in_litham_veil(gid_h + "_ash_veil", P("dsn_ash_charcoal", 0.05, [B("bottom", 0.0, 0.016, "solid", "dsn_ember_rust")], fabric="cloth.tent.black")), pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.35)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_tachy, drop=0.068, flare=0.022)
    items.append(_dsn_compile(gid_h, "Andaru Oval-Carapace & Tachylite Ash-Raider Helm", "head", [bowl, brow, veil, nape], covers_hair=True, covers_face=True))

    # TORSO: Obsidian-tachylite scale corselet over crawler-lined ash buckskin + shell pauldrons
    gid_t = f"dsn_{s}_obsidian_shell_corselet"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_corselet", TOP - 0.004, WAIST - 0.058, 0.022, p_tachy, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="andaru/obsidian-tachylite-scale", pat_albedo_mix=0.58,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_ash_hide), pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.45)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_shell, high=0.028)
    gorget = _tag_pbr(_proud_gorget(gid_t + "_shell_gorget", 0.114, p_shell, [trunk], drop=0.092, v_point=0.024), pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.48)
    plds = _proud_pauldrons(gid_t, p_shell, [trunk, gorget])
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.032, p_ash_hide, [trunk]), pattern="ashnomad/fret-band", pat_albedo_mix=0.55)
    boss = _centerline_medallion(gid_t + "_obs_disc", CHEST + 0.016, 0.032, p_tachy, [trunk, gorget])
    items.append(_dsn_compile(gid_t, "Andaru Obsidian-Tachylite Scale & Carapace Corselet", "torso", [trunk, slvs, col, gorget, plds, belt, boss]))

    # GLOVES: Carapace-splint & smoked ash-buckskin raider vambraces
    gid_g = f"dsn_{s}_obsidian_shell_vambraces"
    items.append(_dsn_compile(gid_g, "Andaru Carapace-Splint & Obsidian Raider Vambraces", "gloves", _sealed_gloves(gid_g, p_shell, p_ash_hide)))

    # LEGS: Ash-buckskin breeches + tachylite-scale hinged tassets
    gid_l = f"dsn_{s}_obsidian_shell_trews"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_ash_hide, bag=0.012), pattern="ashnomad/lining-crawlers", pat_albedo_mix=0.42)
    tas = hinged_tassets(gid_l, p_shell, trim_paint=p_tachy, lames=3, ease=0.025)
    items.append(_dsn_compile(gid_l, "Andaru Crawler-Lined Breeches & Carapace Tassets", "legs", [trw, tas], legged=True))

    # FEET: Smoked ash-hide & carapace-guarded wasteland boots
    gid_f = f"dsn_{s}_obsidian_shell_boots"
    sole_p = P("dsn_ash_charcoal", 0.05, fabric="leather.cuir_bouilli")
    items.append(_dsn_compile(gid_f, "Andaru Carapace-Shod Ash-Waste Raider Boots", "feet", _proud_boots(gid_f, sole_p, p_shell, cuff_paint=p_tachy)))

    # BACK: Oval shell dorsal buckler-pack & obsidian-blade whetstone kit
    gid_b = f"dsn_{s}_obsidian_shell_pack"
    pad_pts, pm = _dorsal_pad(gid_b, p_ash_hide, host_torso=[trunk])
    case_pt, pc = _dorsal_box(gid_b + "_ash_satchel", pm, -0.02, 0.0, 0.15, 0.19, 0.054, p_ash_hide)
    shell_dome = rosette(gid_b + "_dorsal_shell", pc + np.array([0.0, 0.032, 0.01]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.074, p_shell, n=18, thick=0.016, rigid_joint="Spine2")
    items.append(_dsn_compile(gid_b, "Andaru Dorsal Carapace Satchel & Obsidian Kit", "back", _lock_dorsal([pad_pts, case_pt, shell_dome])))
    return items


def _tier_2_andaru_tachylite_panel_warden(s: str) -> List[Dict[str, Any]]:
    """2. `andaru_tachylite_panel_warden` — `R: msh_ash_nomad_hatchet`, `L: msh_ash_nomad_tall_panel_shield`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_nazca = P("dsn_shell_umber", 0.05, [
        B("bottom", 0.0, 0.044, "dsn_fret_blue", "dsn_brimstone_gold", "dsn_nazca_slate", 0.05),
    ], [PN(0.0, 1.0, "dsn_nazca_panel", "dsn_ash_tan", "dsn_ash_charcoal", 0.18)], fabric="leather.cuir_bouilli")
    p_giant = P("dsn_nazca_slate", 0.05, [
        B("top", 0.0, 0.012, "solid", "dsn_brimstone_gold"),
        B("bottom", 0.0, 0.012, "solid", "dsn_ash_tan"),
    ], [PN(0.0, 1.0, "dsn_med_giant", "dsn_ash_tan", "dsn_nazca_slate", 0.16)], fabric="armor.lamellar.horn")
    p_tachy = P("dsn_tachylite", 0.03, fabric="stone.obsidian.pancake_flaked")

    # HEAD: Horn-lamellar & Ringed-Giant medallion caldera warden casque
    gid_h = f"dsn_{s}_tachylite_warden_helm"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_giant, f_brow=0.645, ease=0.0185), pattern="ashnomad/medallion-giant", pat_albedo_mix=0.48)
    brow = _tag_pbr(_brow_band(gid_h + "_fret_band", p_nazca, f0=0.645, f1=0.79, ease=0.0225), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.55)
    nape = _tag_pbr(_extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_nazca, drop=0.070, flare=0.024), pattern="ashnomad/nazca-panel", pat_albedo_mix=0.50)
    comb = crest(gid_h + "_horn_comb", 0.026, p_tachy, host_part=bowl)
    items.append(_dsn_compile(gid_h, "Andaru Horn-Lamellar & Giant-Medallion Warden Casque", "head", [bowl, brow, nape, comb], covers_hair=True))

    # TORSO: Nazca-panel boiled rawhide & tachylite lamellar warden coat + slate-blue medallion yoke
    gid_t = f"dsn_{s}_tachylite_warden_coat"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_coat", TOP - 0.004, WAIST - 0.058, 0.022, p_nazca, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="ashnomad/nazca-panel", pat_albedo_mix=0.56,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_giant), pattern="andaru/obsidian-tachylite-scale", pat_albedo_mix=0.48)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_tachy, high=0.028)
    yoke = _tag_pbr(_proud_gorget(gid_t + "_medallion_yoke", 0.116, p_giant, [trunk], drop=0.094, v_point=0.025), pattern="ashnomad/medallion-giant", pat_albedo_mix=0.52)
    plds = _proud_pauldrons(gid_t, p_nazca, [trunk, yoke])
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.032, p_giant, [trunk]), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.55)
    med = _centerline_medallion(gid_t + "_giant_disc", CHEST + 0.016, 0.034, p_tachy, [trunk, yoke])
    items.append(_dsn_compile(gid_t, "Andaru Nazca-Panel Rawhide & Horn-Lamellar Warden Coat", "torso", [trunk, slvs, col, yoke, plds, belt, med]))

    # GLOVES: Horn-lamellar heavy hatchet gauntlets
    gid_g = f"dsn_{s}_tachylite_warden_gauntlets"
    items.append(_dsn_compile(gid_g, "Andaru Horn-Lamellar Hatchet Warden Gauntlets", "gloves", _sealed_gloves(gid_g, p_giant, p_nazca)))

    # LEGS: Ash-slate & Nazca-panel breeches + horn-lamellar tassets
    gid_l = f"dsn_{s}_tachylite_warden_breeches"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_giant, bag=0.012), pattern="ashnomad/nazca-panel.blue", pat_albedo_mix=0.50)
    tas = hinged_tassets(gid_l, p_nazca, trim_paint=p_tachy, lames=3, ease=0.025)
    items.append(_dsn_compile(gid_l, "Andaru Slate-Nazca Breeches & Rawhide-Panel Tassets", "legs", [trw, tas], legged=True))

    # FEET: Cuir-bouilli & horn-shod caldera march boots
    gid_f = f"dsn_{s}_tachylite_warden_boots"
    sole_p = P("dsn_ash_charcoal", 0.05, fabric="leather.cuir_bouilli")
    items.append(_dsn_compile(gid_f, "Andaru Rawhide & Tachylite Caldera Warden Boots", "feet", _proud_boots(gid_f, sole_p, p_nazca, cuff_paint=p_giant)))

    # BACK: Painted Nazca-panel plank-frame ration & spare hatchet pack
    gid_b = f"dsn_{s}_tachylite_warden_pack"
    pad_pts, pm = _dorsal_pad(gid_b, p_nazca, host_torso=[trunk])
    box_pt, pc = _dorsal_box(gid_b + "_panel_case", pm, -0.02, 0.0, 0.16, 0.21, 0.056, p_nazca)
    _tag_pbr(box_pt, pattern="ashnomad/nazca-panel", pat_albedo_mix=0.58)
    roll = _tag_pbr(tube(gid_b + "_tent_roll", [pc + np.array([-0.085, 0.010, 0.12]), pc + np.array([0.085, 0.010, 0.12])], 0.028, p_giant, n=12, rigid_joint="Spine2"), pattern="ashnomad/fret-band.blue", pat_albedo_mix=0.55)
    items.append(_dsn_compile(gid_b, "Andaru Nazca-Panel Caldera Patrol Pack", "back", _lock_dorsal([pad_pts, box_pt, roll])))
    return items


def _tier_3_andaru_brimstone_buckler_scout(s: str) -> List[Dict[str, Any]]:
    """3. `andaru_brimstone_buckler_scout` — `R: msh_chevron_spear`, `L: msh_ash_nomad_buckler`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_brim = P("dsn_shell_umber", 0.05, [
        B("bottom", 0.0, 0.044, "dsn_fret_band", "dsn_brimstone_gold", "dsn_ash_charcoal", 0.05),
    ], [PN(0.0, 1.0, "dsn_brimstone_weave", "dsn_brimstone_gold", "dsn_shell_umber", 0.20)], fabric=WOOL)
    p_ember = P("dsn_ember_rust", 0.05, [
        B("top", 0.0, 0.012, "solid", "dsn_brimstone_gold"),
        B("bottom", 0.0, 0.016, "dsn_fret_band", "dsn_brimstone_gold", "dsn_ember_rust", 0.05),
    ], [PN(0.0, 1.0, "dsn_lining_ember", "dsn_brimstone_gold", "dsn_ember_rust", 0.16)], fabric="cloth.quilted")
    p_buck = P("dsn_ash_tan", 0.05, [B("bottom", 0.0, 0.014, "solid", "dsn_brimstone_gold")], fabric="leather.buckskin")
    p_bronze = P("dsn_chevron_amber", 0.03, fabric="metal.bronze")

    # HEAD: Brimstone-plume woven scout turban & ember-ash dust litham
    gid_h = f"dsn_{s}_brimstone_scout_wrap"
    crown = _tag_pbr(_spherical_skull_bowl(gid_h + "_crown", p_brim, f_brow=0.64, ease=0.0190), pattern="andaru/brimstone-plume-weave", pat_albedo_mix=0.58)
    band_h = _tag_pbr(_brow_band(gid_h + "_fret_coil", p_ember, f0=0.64, f1=0.80, ease=0.023), pattern="ashnomad/fret-band", pat_albedo_mix=0.56)
    veil = _tag_pbr(_outside_in_litham_veil(gid_h + "_fumarole_veil", P("dsn_ash_charcoal", 0.05, [B("bottom", 0.0, 0.014, "solid", "dsn_brimstone_gold")], fabric="cloth.tent.black")), pattern="ashnomad/lining-ember", pat_albedo_mix=0.36)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_nape", crown, p_brim, drop=0.064, flare=0.020)
    items.append(_dsn_compile(gid_h, "Andaru Brimstone-Plume Head-Wrap & Fumarole Veil", "head", [crown, band_h, veil, nape], covers_hair=True, covers_face=True))

    # TORSO: Brimstone-plume weave scout tunic + ember-lined shawl yoke & buckskin baldric
    gid_t = f"dsn_{s}_brimstone_scout_tunic"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_tunic", TOP - 0.004, WAIST - 0.058, 0.020, p_brim, ease_bottom=0.018, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="andaru/brimstone-plume-weave", pat_albedo_mix=0.60,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_ember), pattern="ashnomad/lining-ember", pat_albedo_mix=0.48)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_buck, high=0.026)
    yoke = _tag_pbr(_proud_gorget(gid_t + "_yoke", 0.112, p_ember, [trunk], drop=0.090, v_point=0.022), pattern="ashnomad/medallion-sun", pat_albedo_mix=0.52)
    baldric = _proud_baldric(gid_t + "_baldric", p_buck, [trunk, yoke], width=0.048, clearance=0.0106)
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.038, WAIST + 0.030, p_buck, [trunk, baldric], clearance=0.0104), pattern="ashnomad/fret-band", pat_albedo_mix=0.52)
    sun_med = _centerline_medallion(gid_t + "_sun_boss", CHEST + 0.016, 0.030, p_bronze, [trunk, yoke, baldric])
    items.append(_dsn_compile(gid_t, "Andaru Brimstone-Plume Weave & Sun-Medallion Scout Tunic", "torso", [trunk, slvs, col, yoke, baldric, belt, sun_med]))

    # GLOVES: Smoked buckskin & bronze-rimmed spear-scout bracers
    gid_g = f"dsn_{s}_brimstone_scout_bracers"
    items.append(_dsn_compile(gid_g, "Andaru Brimstone-Fret Buckskin Scout Bracers", "gloves", _sealed_gloves(gid_g, p_buck, P("dsn_ash_charcoal", 0.05, fabric="leather.buckskin"), finger_paint=p_bronze)))

    # LEGS: Ash-charcoal & brimstone-fret frontier sirwal
    gid_l = f"dsn_{s}_brimstone_scout_sirwal"
    trw_p = P("dsn_ash_charcoal", 0.05, [
        B("bottom", 0.0, 0.044, "dsn_fret_band", "dsn_brimstone_gold", "dsn_ember_rust", 0.05),
    ], fabric=COTTON)
    trw = _tag_pbr(_tucked_trousers(gid_l, trw_p, bag=0.014), pattern="ashnomad/fret-band", pat_albedo_mix=0.38)
    items.append(_dsn_compile(gid_l, "Andaru Brimstone-Fret Frontier Scout Sirwal", "legs", trw, legged=True))

    # FEET: Upturned Ndee-style ash-buckskin desert runner boots
    gid_f = f"dsn_{s}_brimstone_scout_boots"
    sole_p = P("dsn_ash_charcoal", 0.05, fabric="leather.buckskin")
    items.append(_dsn_compile(gid_f, "Andaru Brimstone-Cuffed Desert Runner Boots", "feet", _proud_boots(gid_f, sole_p, p_buck, cuff_paint=p_ember, upturned_paint=p_buck)))

    # BACK: Brimstone-plume woven desert poncho-cape
    gid_b = f"dsn_{s}_brimstone_scout_mantle"
    cp = _tag_pbr(_dorsal_cape(gid_b, core.WAIST - 0.10, p_brim, [trunk, yoke, baldric, belt]), pattern="andaru/brimstone-plume-weave", pat_albedo_mix=0.58)
    items.append(_dsn_compile(gid_b, "Andaru Brimstone-Plume Woven Frontier Mantle", "back", [cp]))
    return items


def _tier_4_dasri_juss_chevron_saber_rider(s: str) -> List[Dict[str, Any]]:
    """4. `dasri_juss_chevron_saber_rider` — `R: msh_chevron_curved_saber`, `L: msh_dasri_oryx_buckler`."""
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

    # HEAD: Juss-Chevron silver-niello cavalry kulah helm wrapped with keffiyeh & black iqal coils
    gid_h = f"dsn_{s}_chevron_saber_kulah"
    bowl = _spherical_skull_bowl(gid_h + "_kulah", p_silver, f_brow=0.645, ease=0.0185)
    iqal = _tag_pbr(_brow_band(gid_h + "_iqal_keffiyeh", p_juss, f0=0.645, f1=0.81, ease=0.023), pattern="dasri/juss-qamariya-hirz", pat_albedo_mix=0.55)
    nape = _tag_pbr(_extrude_nape_guard_from_bowl(gid_h + "_keffiyeh_tail", bowl, p_crimson, drop=0.072, flare=0.024), pattern="dasri/sadu-desert-horn", pat_albedo_mix=0.52)
    finial = crest(gid_h + "_spike", 0.024, p_amber, a0=-0.5, a1=0.7, host_part=bowl)
    items.append(_dsn_compile(gid_h, "Juss-Chevron Silver-Niello Kulah & Keffiyeh", "head", [bowl, iqal, nape, finial], covers_hair=True))

    # TORSO: Juss-chalk qamariya brocade cavalry coat + silver-niello hirz pectoral & saber baldric
    gid_t = f"dsn_{s}_chevron_saber_coat"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_coat", TOP - 0.004, WAIST - 0.058, 0.021, p_juss, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="dasri/juss-qamariya-hirz", pat_albedo_mix=0.56,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_crimson), pattern="dasri/sadu-desert-horn", pat_albedo_mix=0.48)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_amber, high=0.028)
    gorget = _proud_gorget(gid_t + "_niello_gorget", 0.112, p_silver, [trunk], drop=0.090, v_point=0.022)
    baldric = _proud_baldric(gid_t + "_saber_baldric", p_amber, [trunk, gorget], width=0.050, clearance=0.0108)
    belt = _tag_pbr(_proud_belt(gid_t + "_sadu_belt", WAIST - 0.038, WAIST + 0.032, p_crimson, [trunk, baldric], clearance=0.0106), pattern="nomad/sadu-band", pat_albedo_mix=0.55)
    hirz = _centerline_medallion(gid_t + "_hirz_box", CHEST + 0.016, 0.032, p_silver, [trunk, gorget, baldric])
    items.append(_dsn_compile(gid_t, "Juss-Chevron Qamariya Cavalry Coat & Silver Hirz", "torso", [trunk, slvs, col, gorget, baldric, belt, hirz]))

    # GLOVES: Silver-niello & brass-chevron saber cavalry bazuband bracers
    gid_g = f"dsn_{s}_chevron_saber_bazuband"
    hand_p = P("dsn_horn_dark", 0.04, fabric="leather.polished")
    items.append(_dsn_compile(gid_g, "Juss-Chevron Silver-Niello Cavalry Bazubands", "gloves", _sealed_gloves(gid_g, p_silver, hand_p, finger_paint=p_amber)))

    # LEGS: Crimson sadu-trimmed cavalry sirwal + brass-rimmed leather thigh guards
    gid_l = f"dsn_{s}_chevron_saber_sirwal"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_crimson, ease=0.015, bag=0.016), pattern="dasri/sadu-desert-horn", pat_albedo_mix=0.45)
    tas = hinged_tassets(gid_l, P("dsn_horn_dark", 0.04, fabric="leather.cuir_bouilli"), trim_paint=p_amber, lames=3, ease=0.025)
    items.append(_dsn_compile(gid_l, "Juss-Chevron Sadu Cavalry Sirwal & Riding Tassets", "legs", [trw, tas], legged=True))

    # FEET: Upturned turquoise-concho & brass Ndee cavalry boots
    gid_f = f"dsn_{s}_chevron_saber_boots"
    sole_p = P("dsn_ash_charcoal", 0.04, fabric="leather.polished")
    shaft_p = P("dsn_horn_dark", 0.04, [B("top", 0.0, 0.024, "solid", "dsn_chevron_amber")], fabric="leather.polished")
    items.append(_dsn_compile(gid_f, "Juss-Chevron Brass-Cuffed Ndee Cavalry Boots", "feet", _proud_boots(gid_f, sole_p, shaft_p, cuff_paint=p_silver, upturned_paint=p_amber)))

    # BACK: Flowing crimson & Juss-qamariya cavalry bisht cape
    gid_b = f"dsn_{s}_chevron_saber_bisht"
    cp = _tag_pbr(_dorsal_cape(gid_b, core.CROTCH - 0.08, p_crimson, [trunk, gorget, baldric, belt]), pattern="dasri/juss-qamariya-hirz", pat_albedo_mix=0.45)
    items.append(_dsn_compile(gid_b, "Juss-Chevron Crimson & Qamariya Cavalry Bisht", "back", [cp]))
    return items


def _tier_5_dasri_juss_chevron_mace_guard(s: str) -> List[Dict[str, Any]]:
    """5. `dasri_juss_chevron_mace_guard` — `R: msh_chevron_mace`, `L: msh_ash_nomad_curved_shield`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_brz = P("dsn_chevron_amber", 0.03, [
        B("top", 0.0, 0.012, "solid", "dsn_juss_chalk"),
        B("bottom", 0.0, 0.014, "solid", "dsn_horn_dark"),
    ], fabric="armor.lamellar.bronze")
    p_sadu = P("dsn_horn_dark", 0.05, [
        B("bottom", 0.0, 0.044, "dsn_sadu_band", "dsn_juss_chalk", "dsn_dragon_crimson", 0.05),
    ], [PN(0.0, 1.0, "dsn_nazca_blue", "dsn_chevron_amber", "dsn_horn_dark", 0.16)], fabric="cloth.quilted.diamond")
    p_silver = P("dsn_niello_silver", 0.02, fabric="metal.iron")

    # HEAD: Flanged-comb bronze-and-iron Juss citadel guard casque
    gid_h = f"dsn_{s}_chevron_mace_casque"
    bowl = _spherical_skull_bowl(gid_h + "_bowl", p_brz, f_brow=0.645, ease=0.0185)
    brow = _tag_pbr(_brow_band(gid_h + "_sadu_brow", p_sadu, f0=0.645, f1=0.79, ease=0.0225), pattern="nomad/sadu-band", pat_albedo_mix=0.58)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_mail_nape", bowl, p_silver, drop=0.072, flare=0.024)
    comb = crest(gid_h + "_chevron_comb", 0.028, p_brz, host_part=bowl)
    items.append(_dsn_compile(gid_h, "Juss-Chevron Bronze & Mail Citadel Guard Casque", "head", [bowl, brow, nape, comb], covers_hair=True))

    # TORSO: Bronze-chevron lamellar cuirass over quilted sadu gambeson + flanged pauldrons
    gid_t = f"dsn_{s}_chevron_mace_cuirass"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_cuirass", TOP - 0.004, WAIST - 0.058, 0.023, p_brz, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="dasri/juss-qamariya-hirz", pat_albedo_mix=0.35,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_sadu), pattern="nomad/sadu-band", pat_albedo_mix=0.52)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_silver, high=0.030)
    gorget = _proud_gorget(gid_t + "_gorget", 0.116, p_silver, [trunk], drop=0.094, v_point=0.024)
    plds = _proud_pauldrons(gid_t, p_brz, [trunk, gorget])
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.032, p_sadu, [trunk]), pattern="dasri/sadu-desert-horn", pat_albedo_mix=0.55)
    boss = _centerline_medallion(gid_t + "_chevron_boss", CHEST + 0.016, 0.034, p_brz, [trunk, gorget])
    items.append(_dsn_compile(gid_t, "Juss-Chevron Bronze Lamellar Citadel Cuirass", "torso", [trunk, slvs, col, gorget, plds, belt, boss]))

    # GLOVES: Bronze-splint heavy mace gauntlets
    gid_g = f"dsn_{s}_chevron_mace_gauntlets"
    items.append(_dsn_compile(gid_g, "Juss-Chevron Bronze-Splint Mace Gauntlets", "gloves", _sealed_gloves(gid_g, p_brz, p_sadu, finger_paint=p_silver)))

    # LEGS: Quilted sadu gambeson trews + bronze-chevron hinged tassets
    gid_l = f"dsn_{s}_chevron_mace_tassets"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_sadu, bag=0.010), pattern="nomad/lining-muted", pat_albedo_mix=0.45)
    tas = hinged_tassets(gid_l, p_brz, trim_paint=p_silver, lames=4, ease=0.025)
    items.append(_dsn_compile(gid_l, "Juss-Chevron Quilted Trews & Bronze-Chevron Tassets", "legs", [trw, tas], legged=True))

    # FEET: Bronze-greaved tower-gate guard boots
    gid_f = f"dsn_{s}_chevron_mace_greaves"
    sole_p = P("dsn_ash_charcoal", 0.04, fabric="leather.cuir_bouilli")
    items.append(_dsn_compile(gid_f, "Juss-Chevron Bronze-Greaved Citadel Boots", "feet", _proud_boots(gid_f, sole_p, p_brz, cuff_paint=p_silver)))

    # BACK: Brass-bound Juss tower-watch water-flask & hirz standard pack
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

    # HEAD: Jabal crimson & oasis-green archer war-headband over open-brow desert skullcap (clear bow sightlines!)
    gid_h = f"dsn_{s}_jabal_bowman_headband"
    cap = _tag_pbr(_spherical_skull_bowl(gid_h + "_cap", p_green, f_brow=0.66, ease=0.0180, crown_lift=0.0170), pattern="nomad/lining-muted.green", pat_albedo_mix=0.52)
    headband = _tag_pbr(_brow_band(gid_h + "_warband", p_crimson, f0=0.66, f1=0.79, ease=0.0215), pattern="nomad/sadu-band.green", pat_albedo_mix=0.58)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_sun_cloth", cap, P("dsn_juss_chalk", 0.05, [B("bottom", 0.0, 0.016, "solid", "dsn_dragon_crimson")], fabric=COTTON), drop=0.062, flare=0.020)
    items.append(_dsn_compile(gid_h, "Jabal Crimson & Oasis-Sadu Bowman Head-Wrap", "head", [cap, headband, nape], covers_hair=True))

    # TORSO: Dragon's-Blood crimson & sadu-horn archer tunic + ibex-horn bowstring chest-guard & quiver baldric
    gid_t = f"dsn_{s}_jabal_bowman_jerkin"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_tunic", TOP - 0.004, WAIST - 0.058, 0.020, p_crimson, ease_bottom=0.018, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="dasri/sadu-desert-horn", pat_albedo_mix=0.54,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_green), pattern="nomad/sadu-band.green", pat_albedo_mix=0.48)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_horn, high=0.026)
    chest_guard = _proud_gorget(gid_t + "_horn_guard", 0.110, p_horn, [trunk], drop=0.088, v_point=0.020)
    baldric = _proud_baldric(gid_t + "_quiver_strap", p_horn, [trunk, chest_guard], width=0.048, clearance=0.0106)
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.036, WAIST + 0.030, p_green, [trunk, baldric], clearance=0.0104), pattern="nomad/sadu-band.green", pat_albedo_mix=0.55)
    concho = _centerline_medallion(gid_t + "_turq_concho", CHEST + 0.018, 0.028, p_turq, [trunk, chest_guard, baldric])
    items.append(_dsn_compile(gid_t, "Jabal Sadu-Horn Archer Tunic & Ibex-Horn String-Guard", "torso", [trunk, slvs, col, chest_guard, baldric, belt, concho]))

    # GLOVES: Ibex-horn & smoked-buckskin reflex-bow archer bracers
    gid_g = f"dsn_{s}_jabal_bowman_bracers"
    items.append(_dsn_compile(gid_g, "Jabal Ibex-Horn & Sinew Reflex-Bow Bracers", "gloves", _sealed_gloves(gid_g, p_horn, P("dsn_ash_tan", 0.05, fabric="leather.buckskin"))))

    # LEGS: Juss-chalk & oasis-green sadu wadi archer sirwal
    gid_l = f"dsn_{s}_jabal_bowman_sirwal"
    sir_p = P("dsn_juss_chalk", 0.05, [
        B("bottom", 0.0, 0.044, "dsn_sadu_green_p", "dsn_dragon_crimson", "dsn_sadu_green", 0.05),
    ], fabric=COTTON)
    trw = _tag_pbr(_tucked_trousers(gid_l, sir_p, ease=0.014, bag=0.014), pattern="nomad/lining-muted.green", pat_albedo_mix=0.36)
    items.append(_dsn_compile(gid_l, "Jabal Chalk-Linen & Oasis-Sadu Bowman Sirwal", "legs", trw, legged=True))

    # FEET: Crimson-cuffed Ndee wadi-stalker boots
    gid_f = f"dsn_{s}_jabal_bowman_boots"
    sole_p = P("dsn_ash_charcoal", 0.04, fabric="leather.buckskin")
    items.append(_dsn_compile(gid_f, "Jabal Crimson-Cuffed Wadi Bowman Boots", "feet", _proud_boots(gid_f, sole_p, p_horn, cuff_paint=p_crimson, upturned_paint=p_horn)))

    # BACK: Tooled horn-and-rawhide Jabal arrow quiver + 4 crimson-fletched reed arrows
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
    out.extend(_tier_1_andaru_obsidian_shell_raider(sex))
    out.extend(_tier_2_andaru_tachylite_panel_warden(sex))
    out.extend(_tier_3_andaru_brimstone_buckler_scout(sex))
    out.extend(_tier_4_dasri_juss_chevron_saber_rider(sex))
    out.extend(_tier_5_dasri_juss_chevron_mace_guard(sex))
    out.extend(_tier_6_dasri_jabal_reflex_bowman(sex))
    return out


# ===========================================================================================================
# 3. PRESERVE 100% OF EXISTING `peoples.json` TIERS + APPEND 6 NEW MARTIAL TIERS BEFORE `pc_mezcalero_corsair`
# ===========================================================================================================
NEW_DASRI_TIERS: List[Tuple[str, float, str, Dict[str, str], Dict[str, str]]] = [
    (
        "andaru_obsidian_shell_raider",
        0.025000,
        "Andaru Obsidian-Blade & Oval-Carapace Ash-Raider",
        {
            "head": "obsidian_shell_helm",
            "torso": "obsidian_shell_corselet",
            "gloves": "obsidian_shell_vambraces",
            "legs": "obsidian_shell_trews",
            "feet": "obsidian_shell_boots",
            "back": "obsidian_shell_pack",
        },
        {"R": "msh_ash_nomad_obsidian_blade", "L": "msh_ash_nomad_oval_shell_shield"},
    ),
    (
        "andaru_tachylite_panel_warden",
        0.025000,
        "Andaru Tachylite-Scale Hatchet & Tall-Shield Warden",
        {
            "head": "tachylite_warden_helm",
            "torso": "tachylite_warden_coat",
            "gloves": "tachylite_warden_gauntlets",
            "legs": "tachylite_warden_breeches",
            "feet": "tachylite_warden_boots",
            "back": "tachylite_warden_pack",
        },
        {"R": "msh_ash_nomad_hatchet", "L": "msh_ash_nomad_tall_panel_shield"},
    ),
    (
        "andaru_brimstone_buckler_scout",
        0.025000,
        "Andaru Brimstone-Plume Spear & Ash-Buckler Scout",
        {
            "head": "brimstone_scout_wrap",
            "torso": "brimstone_scout_tunic",
            "gloves": "brimstone_scout_bracers",
            "legs": "brimstone_scout_sirwal",
            "feet": "brimstone_scout_boots",
            "back": "brimstone_scout_mantle",
        },
        {"R": "msh_chevron_spear", "L": "msh_ash_nomad_buckler"},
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
        {"R": "msh_chevron_curved_saber", "L": "msh_dasri_oryx_buckler"},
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
        {"R": "msh_chevron_mace", "L": "msh_ash_nomad_curved_shield"},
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


def _build_people_entry() -> Dict[str, Any]:
    peoples_data = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    base_entry = copy.deepcopy(next(p for p in peoples_data if p["id"] == "dasri"))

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
    with dasri_native_motif_scope():
        print("[dasri_native] Compiling 36 mpfb_male Dasri/Andaru martial garments (6 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_dasri_for_sex("m")

        print("[dasri_native] Compiling 36 mpfb_female Dasri/Andaru martial garments (6 tiers x 6 slots)...")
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
        for tid, _, _, _, _ in NEW_DASRI_TIERS:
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
        culture_id="dasri",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
