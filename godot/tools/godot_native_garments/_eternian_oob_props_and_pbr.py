"""Polearm Geometry Fixer, Bespoke 1K PBR Props, Custom PBR Atlas Hook, and Canon Audit Engine
for the Eternian Order of Battle & State Officials (`_eternian_oob_props_and_pbr.py`).

Enforces:
  1. Repair of `msh_eternian_naginata` (rot_x(180) so blade rises at +Y [+0.83..+1.268m] with +Z edge,
     haft slimmed from 7.6-9.9cm -> ~2.9cm), `msh_eternian_yari` (haft slimmed from 7.8cm -> ~2.96cm),
     and `msh_eternian_porcelain_monk_spade` (haft slimmed to ~2.9cm, +Y 28.4cm celadon shovel head
     preserved upright & -Y butt crescent balanced) -> `pieces/props/etn_fixed_{naginata,yari,monk_spade}.glb`
     with manifest override records for `msh_eternian_{naginata,yari,porcelain_monk_spade}` (0 touches to
     `core/charactermodels/`!).
  2. 10 Bespoke Eternian 1K PBR Hand Props matching all 10 Reference Designs.
  3. Strict Eternal State Canon Guardrails:
       - `0` red/crimson/scarlet/maroon pixels across ALL garments, fixed polearms, and bespoke props.
       - `0` `Head`-weighted vertices on all non-`head` slots (`torso`, `gloves`, `legs`, `feet`, `back`)
         and collar heights strictly `z <= core.TOP - 0.010`.
"""
from __future__ import annotations

from contextlib import contextmanager
import copy
import io
import json
import math
import os
import struct
import sys
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms2  # noqa: E402
import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402


# ===========================================================================================================
# 1. CANONICAL ETERNIAN SUMPTUARY PALETTE (STRICT ZERO-RED, GRADED RANK 1 -> RANK 9B GOLD!)
# ===========================================================================================================

ETNO_HEX: Dict[str, str] = {
    # Neutrals, Urushi Lacquers, Indigos, Drabs & Stones
    "etno_obsidian":      "#0d0e13",  # Mirror/matte obsidian urushi lacquer & stele void
    "etno_jet":           "#14161e",  # Deep court charcoal-black silk/velvet
    "etno_charcoal":      "#252934",  # Gunmetal-slate under-tunic & hakama pleat
    "etno_gunmetal":      "#383f4d",  # Sanctum Tech-Sentinel disc-helm & chassis steel
    "etno_ash_grey":      "#6d737d",  # Auxiliary kozane grey & knotted silk rope-spheres
    "etno_silver_grey":   "#aeb5bf",  # Pale mask bone/steel & court shoe trim
    "etno_ivory":         "#edeae0",  # Crisp white silk obi/streamers & parchment scroll
    "etno_cream":         "#dfd5be",  # Inner raw-silk archivist sleeve & scroll paper
    "etno_drab_tan":      "#8b7958",  # Rank 1 Auxiliary rawhide kozane & bloused trousers
    "etno_olive_earth":   "#5b533e",  # Rank 1 Auxiliary field gambeson & gaiter wrap
    "etno_fur_brown":     "#584833",  # Rank 1 Auxiliary mountain-fur helm crown
    "etno_walnut":        "#473828",  # Cuir-bouilli shoulder-wing leather & rifle stock
    "etno_slate_indigo":  "#243044",  # Rank 2 Time-Auditor & Rank 7 Sentinel deep slate-indigo
    "etno_diviner_teal":  "#27545c",  # Rank 5 Circuit Magistrate slate-teal diviner apron
    "etno_lapis":         "#1d589c",  # Rank 9B Sarcophagus Archon royal lapis-lazuli enamel
    "etno_lapis_hi":      "#3582cc",  # Bright lapis-cyan pharaonic stripe highlight
    # Celadon, Emerald-Jade & Sanctum Cyan Accents
    "etno_celadon":       "#58ab88",  # Imperial Sanctum celadon-jade bi disc & lantern glaze
    "etno_celadon_hi":    "#8ad4b4",  # Luminous celadon-nephrite highlight
    "etno_emerald":       "#169c62",  # Rank 9A Golden Yoroi throat emerald cabochon
    "etno_cyber_cyan":    "#38e4ff",  # Rank 7 Tech-Sentinel visor & buckler plasma rim
    # Graded Sumptuary Bronzes, Ochres, Imperial Yellows & 24k Golds
    "etno_dark_bronze":   "#6e552c",  # Low-rank auxiliary studding & censer patinated bronze
    "etno_brass":         "#b5903b",  # Mid-rank coin-charms, khakkhara staff & bell brass
    "etno_mustard_ochre": "#a98834",  # Rank 8 Masked Proxy draped cowl-shroud mustard-ochre
    "etno_ochre_gold":    "#cf9b2e",  # Rank 4/5/6/7 imperial ochre-yellow brocade & sentinel cloak
    "etno_saffron_gold":  "#dca62c",  # Rank 6 Grand Scroll-Inquisitor saffron-gold robe
    "etno_imp_yellow":    "#ebb928",  # Rank 2/3/9A gleaming Imperial State yellow lacquer & trigrams
    "etno_gold_24k":      "#ecc044",  # High-rank hammered 24k True-Heir Sanctum gold
    "etno_gold_hi":       "#f7de7e",  # Specular 24k gold leaf highlight
}

ETNO_PATTERNS: Dict[str, str] = {
    "etno_p_maze_rank":  "eternian/circuit-maze-rank",
    "etno_p_maze":       "eternian/circuit-maze",
    "etno_p_maze_b":     "eternian/circuit-maze.b",
    "etno_p_maze_c":     "eternian/circuit-maze.c",
    "etno_p_ancestors":  "eternian/closed-eye-ancestor-damask",
    "etno_p_frieze":     "eternian/face-frieze",
    "etno_p_fish_scale": "eternian/fish-scale-court",
    "etno_p_screen":     "eternian/screen-pierced",
    "etno_p_screen_col": "eternian/screen-pierced-collar",
    "etno_p_sign":       "eternian/sign",
}


def lin_c(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


def sanitize_zero_red_srgb01(rgb01: np.ndarray) -> np.ndarray:
    """Guarantee 0 pixels violate the Eternal State Zero-Red Law (`R > 0.24` and `R > 2.15*G` and `R > 1.75*B`)
    by smoothly shifting any warm-rust/reddish texel in imported patterns or Meshy textures into burnished
    imperial ochre-bronze (`G = max(G, 0.62 * R)`). Pure golds/yellows (`R/G ~ 1.1..1.55`) are untouched!
    """
    out = rgb01.copy()
    r = out[..., 0]
    g = out[..., 1]
    b = out[..., 2]
    warm_mask = (r > 0.22) & (r > 1.95 * np.maximum(g, 0.015)) & (r > 1.65 * np.maximum(b, 0.015))
    if warm_mask.any():
        out[..., 1] = np.where(warm_mask, np.maximum(g, r * 0.68), g)
        out[..., 2] = np.where(warm_mask, np.minimum(b, r * 0.32), b)
    return out


# ===========================================================================================================
# 2. CUSTOM 1K PBR HOOK & PROCEDURAL TRIGRAM / BROCADE / KOZANE / HAMMERED-GOLD RELIEF HELPERS
# ===========================================================================================================

def trigram_bar_mask(
    u: np.ndarray,
    v: np.ndarray,
    u0: float,
    u1: float,
    v0: float,
    v1: float,
    n_bars: int = 3,
    broken_mask: Tuple[bool, ...] = (False, True, False),
) -> np.ndarray:
    """Render crisp East-Asian / Eternian `bagua` trigram bar motifs inside `[u0..u1, v0..v1]`."""
    in_box = (u >= u0) & (u <= u1) & (v >= v0) & (v <= v1)
    lu = np.clip((u - u0) / max(u1 - u0, 1e-5), 0.0, 1.0)
    lv = np.clip((v - v0) / max(v1 - v0, 1e-5), 0.0, 1.0)
    out = np.zeros_like(u, dtype=np.float32)
    for k in range(n_bars):
        yc = (k + 0.5) / float(n_bars)
        bar_h = 0.28 / float(n_bars)
        on_row = np.abs(lv - yc) <= bar_h
        if k < len(broken_mask) and broken_mask[k]:
            on_col = (lu >= 0.06) & (lu <= 0.94) & (np.abs(lu - 0.50) >= 0.09)
        else:
            on_col = (lu >= 0.06) & (lu <= 0.94)
        out = np.maximum(out, (in_box & on_row & on_col).astype(np.float32))
    return out


def cloud_brocade_field(u: np.ndarray, v: np.ndarray, scale_u: float = 5.0, scale_v: float = 5.0) -> Tuple[np.ndarray, np.ndarray]:
    """Swirling Eternian imperial cloud-and-tiger-stripe damask brocade `(motif_mask_01, emboss_01)`."""
    su = u * scale_u * (2.0 * math.pi)
    sv = v * scale_v * (2.0 * math.pi)
    w1 = np.sin(su + 0.85 * np.sin(sv * 1.3)) + np.cos(sv - 0.85 * np.cos(su * 1.1))
    w2 = np.sin(su * 1.8 - sv * 1.4 + 1.2 * np.sin(su * 0.7 + sv * 0.9))
    band = 0.5 + 0.28 * w1 + 0.22 * w2
    mask = np.clip((band - 0.56) / 0.14, 0.0, 1.0).astype(np.float32)
    rib = (0.5 + 0.5 * np.sin(su * 6.0 + sv * 4.0)).astype(np.float32)
    return mask, mask * (0.45 + 0.55 * rib)


def kozane_stud_field(u: np.ndarray, v: np.ndarray, cols: int = 24, rows: int = 12) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Imbricated Japanese/Eternian `kozane` lamellar scales with raised capsule lacing studs (Ref #10!).
    Returns `(lame_height_01, stud_mask_01, ao_01)`.
    """
    cu = (u * cols) % 1.0
    rv = (v * rows) % 1.0
    arch = 1.0 - 0.55 * ((cu - 0.5) * 2.0) ** 2
    step = np.clip(rv * 1.15, 0.0, 1.0) * (0.65 + 0.35 * arch)
    seam = (cu < 0.08) | (cu > 0.92) | (rv < 0.11)
    # Raised vertical capsule stud/lacing boss inside every 2nd scale cell
    stud_dx = np.abs(cu - 0.50) / 0.20
    stud_dy = np.maximum(0.0, np.abs(rv - 0.56) - 0.14) / 0.14
    stud_r = np.hypot(stud_dx, stud_dy)
    stud = np.clip((1.0 - stud_r) / 0.22, 0.0, 1.0).astype(np.float32)
    hgt = np.where(seam, 0.14, 0.34 + 0.36 * step + 0.28 * stud).astype(np.float32)
    ao = np.where(seam, 0.58, 0.88 + 0.12 * step).astype(np.float32)
    return hgt, stud, ao


def hammered_metal_field(u: np.ndarray, v: np.ndarray, freq: float = 26.0) -> np.ndarray:
    """Hand-planished hammered 24k gold / obsidian dimple relief (Ref #3 split mask!)."""
    p1 = np.sin(u * freq * 2.1 + np.cos(v * freq * 1.7)) * np.cos(v * freq * 2.3 - np.sin(u * freq * 1.9))
    p2 = np.sin((u + v) * freq * 3.1) * np.cos((u - v) * freq * 2.9)
    return np.clip(0.52 + 0.30 * p1 + 0.18 * p2, 0.0, 1.0).astype(np.float32)


@contextmanager
def etno_pbr_hook():
    """In-memory extension of `gnat.synthesize_godot_native_pbr_atlas` supporting per-Part `custom_pbr_fn`
    (albedo_lin, roughness, metallic, height, ao, optional emissive_lin, optional alpha) AND automatic
    Zero-Red sanitization across all atlas pixels! Zero changes to `compiler.py` on disk.
    """
    orig_synth = gnat.synthesize_godot_native_pbr_atlas

    def _wrapped_synth(parts, lens, share, base_albedo_lin, ao_3d_512=None, culture=""):
        alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta = orig_synth(
            parts, lens, share, base_albedo_lin, ao_3d_512=ao_3d_512, culture=culture
        )
        H = W = gnat.TEX_NATIVE
        ao_1k = np.repeat(np.repeat(orm_rgb[:, :, 0], 2, axis=0), 2, axis=1)
        rgh_1k = np.repeat(np.repeat(orm_rgb[:, :, 1], 2, axis=0), 2, axis=1)
        met_1k = np.repeat(np.repeat(orm_rgb[:, :, 2], 2, axis=0), 2, axis=1)
        nrm_xyz = nrm_rgb01 * 2.0 - 1.0
        nrm_xyz /= np.maximum(np.linalg.norm(nrm_xyz, axis=-1, keepdims=True), 1e-6)

        touched = False
        em_accum: Optional[np.ndarray] = None
        em_peak = float(em_factor[0]) if (em_tex01 is not None and em_factor) else 0.0
        if em_tex01 is not None and em_peak > 0.0:
            em_accum = em_tex01.astype(np.float32) * em_peak

        y0 = 0
        for k, p in enumerate(parts):
            sh_h = H - y0 if k == len(parts) - 1 else max(4, int(round(share[k] * H)))
            if y0 + sh_h > H:
                sh_h = max(1, H - y0)
            fn: Optional[Callable[..., Any]] = getattr(p, "custom_pbr_fn", None)
            if fn is not None:
                touched = True
                res = fn(sh_h, W)
                alb[y0:y0 + sh_h] = np.clip(res["albedo_lin"].astype(np.float32), 0.0, 1.0)
                rgh_1k[y0:y0 + sh_h] = np.clip(res["roughness"].astype(np.float32), 0.08, 0.96)
                met_1k[y0:y0 + sh_h] = np.clip(res["metallic"].astype(np.float32), 0.0, 1.0)
                ao_1k[y0:y0 + sh_h] = np.clip(ao_1k[y0:y0 + sh_h] * res["ao"].astype(np.float32), 0.24, 1.0)
                c_nrm = gnat._sobel_height_to_normal(res["height"].astype(np.float32), strength=float(res.get("normal_strength", 3.4)))
                nrm_xyz[y0:y0 + sh_h] = gnat._blend_rnm(nrm_xyz[y0:y0 + sh_h], c_nrm, float(res.get("normal_blend", 0.86)))

                if res.get("emissive_lin") is not None:
                    if em_accum is None:
                        em_accum = np.zeros((H, W, 3), dtype=np.float32)
                    em_part = res["emissive_lin"].astype(np.float32)
                    em_accum[y0:y0 + sh_h] = em_part
                    em_peak = max(em_peak, float(em_part.max()))

                if res.get("alpha") is not None:
                    if alpha_full is None:
                        alpha_full = np.ones((H, W), dtype=np.float32)
                    alpha_full[y0:y0 + sh_h] = np.clip(res["alpha"].astype(np.float32), 0.0, 1.0)
                    meta["alpha_cut"] = round(max(float(meta.get("alpha_cut", 0.0)), float(res.get("alpha_cut", 0.45))), 3)

            y0 = min(H - 1, y0 + sh_h)

        # Enforce strict Zero-Red sRGB sanitization across the entire 1K Albedo atlas!
        srgb = np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2)
        srgb_clean = sanitize_zero_red_srgb01(srgb)
        alb = np.power(np.clip(srgb_clean, 0.0, 1.0), 2.2).astype(np.float32)

        if touched:
            ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
            rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
            met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
            orm_rgb = np.dstack([np.clip(ao_512, 0.0, 1.0), np.clip(rgh_512, 0.06, 1.0), np.clip(met_512, 0.0, 1.0)])
            nrm_rgb01 = np.clip(nrm_xyz * 0.5 + 0.5, 0.0, 1.0)
            mip_lo, mip_hi = gnat._compute_normal_mip_variance(nrm_xyz)
            meta["mip_var_lo"] = mip_lo
            meta["mip_var_hi"] = mip_hi
            if em_accum is not None and em_peak > 1e-4:
                em_tex01 = np.clip(em_accum / em_peak, 0.0, 1.0)
                em_factor = [round(em_peak, 4)] * 3
                meta["has_emissive"] = True

        return alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta

    gnat.synthesize_godot_native_pbr_atlas = _wrapped_synth
    try:
        yield
    finally:
        gnat.synthesize_godot_native_pbr_atlas = orig_synth


# ===========================================================================================================
# 3. HEAD-BONE WEIGHT STRIPPER, COLLAR Z-CLAMP & CANON GLB VERIFICATION GATE
# ===========================================================================================================

def conform_cape_behind_garments(
    mp: Any,
    host_ents: Sequence[Optional[Dict[str, Any]]],
    margin: float = 0.022,
    walk_flare_below_waist: float = 0.028,
) -> None:
    """Push every vertex of dorsal cloth cape `mp` cleanly posterior (`+Y`) to all compiled `torso`/`legs`
    garment surfaces (`+margin` at scapula/trunk, `+margin + walk_flare_below_waist` toward hem for walk stride),
    with smooth lateral smoothing and monotonic posterior slope so `debug_mode = 1` RGB Layer Audit has 0 px poke-through!
    """
    chunks = []
    for ent in host_ents:
        if ent is None or "glb" not in ent:
            continue
        gp = GODOT_CHAR_DIR / ent["glb"]
        if not gp.exists():
            continue
        gj, gb = glbio.read_glb(gp.read_bytes())
        pr = gj["meshes"][0]["primitives"][0]
        Pg = arms2.from_gl(glbio.accessor(gj, gb, pr["attributes"]["POSITION"]).astype(np.float64))
        Tg = glbio.accessor(gj, gb, pr["indices"]).reshape(-1, 3)
        va, vb, vc = Pg[Tg[:, 0]], Pg[Tg[:, 1]], Pg[Tg[:, 2]]
        surf = np.vstack([Pg, (va + vb + vc) / 3.0, 0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va)])
        bk = surf[surf[:, 1] > 0.02]
        if len(bk):
            chunks.append(bk)
    if not chunks:
        return
    bk_all = np.vstack(chunks)
    bk_all = bk_all[np.abs(bk_all[:, 0]) <= 0.38]
    if not len(bk_all):
        return
    R_m, C_m = mp.P.shape[:2]
    # Keep scapular rows `0..4` untouched (`< 28 mm` off bare shoulders for `Gate 5B` `<= 36 mm` compliance!),
    # and smoothly ramp gentle posterior garment clearance across rows `5 .. R_m - 1`!
    for ri in range(5, R_m):
        ramp = min(1.0, (ri - 4) / 5.0)
        y_req = mp.P[ri, :, 1].copy()
        eff_m = float(margin)
        for cj in range(C_m):
            px, py, pz = float(mp.P[ri, cj, 0]), float(mp.P[ri, cj, 1]), float(mp.P[ri, cj, 2])
            near = bk_all[(np.abs(bk_all[:, 0] - px) <= 0.042) & (np.abs(bk_all[:, 2] - pz) <= 0.032)]
            if len(near):
                tgt_y = float(np.percentile(near[:, 1], 96)) + eff_m
                y_req[cj] = max(py, py * (1.0 - ramp) + tgt_y * ramp)
        if C_m >= 5:
            y_sm = y_req.copy()
            y_sm[1:-1] = 0.50 * y_req[1:-1] + 0.25 * (y_req[:-2] + y_req[2:])
            y_req = np.maximum(y_req, y_sm)
        y_req = np.maximum(y_req, mp.P[ri - 1, :, 1] + 0.0006)
        mp.P[ri, :, 1] = y_req


def clamp_non_head_parts_z(parts: Sequence[Any], slot: str) -> None:
    """Keep all non-`head` vertices (`torso`, `gloves`, `legs`, `feet`) safely below `core.TOP - 0.010`
    (except dorsal `back` banners/scrolls/incense-pillars explicitly bound `rigid_joint='Spine2'`)."""
    if slot in ("head", "back"):
        return
    z_cap = float(core.TOP) - 0.011
    for pt in parts:
        if pt is None or getattr(pt, "P", None) is None:
            continue
        rj = getattr(pt, "rigid_joint", None)
        if rj in ("LeftShoulder", "RightShoulder", "LeftArm", "RightArm"):
            # Allow upturned shoulder-wings (`prefect`, `archon`, `yoroi` sode) lateral to neck (`|x| > 0.115`)
            med = np.abs(pt.P[..., 0]) <= 0.105
            pt.P[..., 2] = np.where(med & (pt.P[..., 2] > z_cap), z_cap, pt.P[..., 2])
        else:
            med = np.abs(pt.P[..., 0]) <= 0.115
            pt.P[..., 2] = np.where(med & (pt.P[..., 2] > z_cap), z_cap, pt.P[..., 2])


def strip_non_head_bone_weights(glb_path: Path, slot: str) -> None:
    """Transfer any residual `Head` or `Neck`->`Head` skin weight on non-`head` slots cleanly onto `Spine2`."""
    if slot == "head":
        return
    j, b = glbio.read_glb(glb_path.read_bytes())
    if not j.get("skins"):
        return
    skin = j["skins"][0]
    jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in skin["joints"]]
    if "Head" not in jnames or "Spine2" not in jnames:
        return
    head_idx = jnames.index("Head")
    sp2_idx = jnames.index("Spine2")

    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    JJ = glbio.accessor(j, b, at["JOINTS_0"]).copy()
    w_acc = j["accessors"][at["WEIGHTS_0"]]
    WW_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).copy()

    has_head = (JJ == head_idx) & (WW_raw > 0)
    if not has_head.any():
        return

    is_u8 = (w_acc.get("componentType") == 5121)
    WW = WW_raw.astype(np.float32) / (255.0 if is_u8 else 1.0)
    for r_i in np.nonzero(has_head.any(axis=1))[0]:
        add_sp2 = 0.0
        for c_i in range(4):
            if int(JJ[r_i, c_i]) == head_idx and WW[r_i, c_i] > 0.0:
                add_sp2 += float(WW[r_i, c_i])
                WW[r_i, c_i] = 0.0
                JJ[r_i, c_i] = sp2_idx
        sp2_cols = [c_i for c_i in range(4) if int(JJ[r_i, c_i]) == sp2_idx]
        if sp2_cols:
            tot = add_sp2 + sum(float(WW[r_i, c_i]) for c_i in sp2_cols)
            for c_i in sp2_cols:
                WW[r_i, c_i] = 0.0
            WW[r_i, sp2_cols[0]] = tot
        else:
            mc = int(np.argmin(WW[r_i]))
            JJ[r_i, mc] = sp2_idx
            WW[r_i, mc] = add_sp2

    WW /= np.maximum(WW.sum(axis=1, keepdims=True), 1e-6)
    blobs: Dict[int, bytes] = {}
    j_bv = j["accessors"][at["JOINTS_0"]]["bufferView"]
    blobs[j_bv] = np.ascontiguousarray(JJ.astype(np.uint16 if j["accessors"][at["JOINTS_0"]]["componentType"] == 5123 else np.uint8)).tobytes()
    w_bv = w_acc["bufferView"]
    if is_u8:
        W_i = np.clip(np.rint(WW * 255.0), 0, 255).astype(np.int32)
        diff_w = 255 - W_i.sum(axis=1)
        max_c = np.argmax(W_i, axis=1)
        W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
        blobs[w_bv] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
    else:
        blobs[w_bv] = np.ascontiguousarray(WW.astype(np.float32)).tobytes()

    _rewrite_glb_blobs(glb_path, j, b, blobs)


def _rewrite_glb_blobs(glb_path: Path, j: Dict[str, Any], b: bytes, blobs: Dict[int, bytes]) -> None:
    buf_parts, off = [], 0
    for k_bv, v_bv in enumerate(j["bufferViews"]):
        o = v_bv.get("byteOffset", 0)
        data = blobs.get(k_bv, bytes(b[o:o + v_bv["byteLength"]]))
        pad = (-off) % 4
        buf_parts.append(b"\0" * pad)
        off += pad
        v_bv["byteOffset"], v_bv["byteLength"] = off, len(data)
        buf_parts.append(data)
        off += len(data)
    binb = b"".join(buf_parts) + b"\0" * ((-off) % 4)
    j["buffers"] = [{"byteLength": len(binb)}]
    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    glb_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )


def compile_etno_piece(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
) -> Dict[str, Any]:
    clamp_non_head_parts_z(parts, slot)
    ent = gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=parts,
        culture="eternian",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    strip_non_head_bone_weights(GODOT_CHAR_DIR / ent["glb"], slot)
    return ent


# ===========================================================================================================
# 4. ETERNIAN POLEARM GLB FIXER (`etn_fixed_{naginata,yari,monk_spade}.glb`)
# ===========================================================================================================

def _smoothstep(edge0: float, edge1: float, x: np.ndarray) -> np.ndarray:
    t = np.clip((x - edge0) / max(edge1 - edge0, 1e-6), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def _transform_and_save_polearm(
    src_glb: Path,
    dst_glb: Path,
    rot_x_180: bool,
    y_shift: float,
    scale_fn: Callable[[np.ndarray], Tuple[np.ndarray, np.ndarray]],
) -> Tuple[np.ndarray, np.ndarray]:
    """Read raw polearm GLB, apply optional `rot_x(180)` + `y_shift` + smooth Y-dependent `(sx, sz)` shaft
    slimming around the shaft centerline, recompute area-weighted vertex normals, sanitize Albedo for 0% red,
    and write `dst_glb` without touching `src_glb`!
    """
    j, b = glbio.read_glb(src_glb.read_bytes())
    j = copy.deepcopy(j)
    blobs: Dict[int, bytes] = {}

    all_v_min = []
    all_v_max = []

    for mesh in j.get("meshes", []):
        for prim in mesh.get("primitives", []):
            at = prim["attributes"]
            pos_ai = at["POSITION"]
            V = glbio.accessor(j, b, pos_ai).astype(np.float64).copy()
            if rot_x_180:
                # Preserve +1 determinant (`det(diag(1, -1, -1)) = +1`) so triangle winding stays outward!
                V[:, 1] = -V[:, 1]
                V[:, 2] = -V[:, 2]
            V[:, 1] += float(y_shift)

            # Center shaft X/Z on the grip region (`y in [-0.25 .. +0.35]`)
            grip_m = (V[:, 1] >= -0.25) & (V[:, 1] <= 0.35)
            cx = float(np.median(V[grip_m, 0])) if grip_m.any() else 0.0
            cz = float(np.median(V[grip_m, 2])) if grip_m.any() else 0.0
            V[:, 0] -= cx
            V[:, 2] -= cz

            sx, sz = scale_fn(V[:, 1])
            V[:, 0] *= sx
            V[:, 2] *= sz

            V_f32 = np.ascontiguousarray(V.astype(np.float32))
            p_acc = j["accessors"][pos_ai]
            p_acc["min"] = [float(x) for x in V_f32.min(axis=0)]
            p_acc["max"] = [float(x) for x in V_f32.max(axis=0)]
            blobs[p_acc["bufferView"]] = V_f32.tobytes()
            all_v_min.append(V_f32.min(axis=0))
            all_v_max.append(V_f32.max(axis=0))

            if "NORMAL" in at and "indices" in prim:
                T = glbio.accessor(j, b, prim["indices"]).reshape(-1, 3).astype(np.int32)
                va, vb, vc = V[T[:, 0]], V[T[:, 1]], V[T[:, 2]]
                fn = np.cross(vb - va, vc - va)
                vn = np.zeros_like(V)
                for k_c in range(3):
                    np.add.at(vn, T[:, k_c], fn)
                n_len = np.linalg.norm(vn, axis=1, keepdims=True)
                vn = np.where(n_len > 1e-9, vn / np.maximum(n_len, 1e-9), np.array([0.0, 0.0, 1.0]))
                N_f32 = np.ascontiguousarray(vn.astype(np.float32))
                blobs[j["accessors"][at["NORMAL"]]["bufferView"]] = N_f32.tobytes()

    # Sanitize baseColorTexture image (index 0) to guarantee 0% red pixels on imported Meshy textures
    if j.get("images"):
        im0 = j["images"][0]
        if "bufferView" in im0:
            bv_i = int(im0["bufferView"])
            bv0 = j["bufferViews"][bv_i]
            raw0 = bytes(b[bv0.get("byteOffset", 0):bv0.get("byteOffset", 0) + bv0["byteLength"]])
            pil0 = Image.open(io.BytesIO(raw0)).convert("RGB")
            arr0 = np.asarray(pil0, dtype=np.float32) / 255.0
            clean0 = sanitize_zero_red_srgb01(arr0)
            if not np.allclose(arr0, clean0):
                out_io = io.BytesIO()
                fmt = "PNG" if im0.get("mimeType") == "image/png" else "JPEG"
                Image.fromarray(np.rint(clean0 * 255.0).astype(np.uint8), "RGB").save(
                    out_io, fmt, **({"quality": 95} if fmt == "JPEG" else {"optimize": True})
                )
                blobs[bv_i] = out_io.getvalue()

    dst_glb.parent.mkdir(parents=True, exist_ok=True)
    _rewrite_glb_blobs(dst_glb, j, b, blobs)
    return np.min(all_v_min, axis=0), np.max(all_v_max, axis=0)


def fix_eternian_polearms() -> List[Dict[str, Any]]:
    """Repair `msh_eternian_naginata`, `msh_eternian_yari`, and `msh_eternian_porcelain_monk_spade`:
    Reads pristine raw `.glb`s from `core/charactermodels/pieces/props/` (NEVER touching `core/charactermodels/`!),
    writes repaired `.glb`s to BOTH `godot/data/characters/pieces/props/etn_fixed_{naginata,yari,monk_spade}.glb`
    AND `godot/data/characters/pieces/props/msh_eternian_{naginata,yari,porcelain_monk_spade}.glb` (because
    `kchar_figure.gd` line 865 loads `%s/pieces/props/%s.glb` directly by prop `id`, and `sync_core.py` explicitly
    skips existing `godot/data/characters/pieces/props/*.glb`!), and emits override records in `props`!
    """
    import shutil

    props_base = {
        p["id"]: copy.deepcopy(p)
        for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]
    }
    core_props_dir = REPO_ROOT / "core" / "charactermodels" / "pieces" / "props"
    props_dir = GODOT_CHAR_DIR / "pieces" / "props"
    fixed_records: List[Dict[str, Any]] = []

    def _src_of(fname: str) -> Path:
        cp = core_props_dir / fname
        return cp if cp.exists() else (props_dir / fname)

    # 1. Naginata: flip 180° around X (`y -> -y, z -> -z`) + shift `y += +0.585m` so curved blade rises at
    #    `[+0.83 .. +1.268m]` with razor `+Z` cutting edge, and slim fat 7.6-9.9cm shaft down to ~2.9cm!
    def _naginata_scale(y: np.ndarray) -> Tuple[np.ndarray, np.ndarray]:
        w_blade = _smoothstep(0.71, 0.83, y)
        s = 0.375 * (1.0 - w_blade) + 1.00 * w_blade
        return s, s

    dst_nag = props_dir / "etn_fixed_naginata.glb"
    _transform_and_save_polearm(
        _src_of("msh_eternian_naginata.glb"),
        dst_nag,
        rot_x_180=True,
        y_shift=0.585,
        scale_fn=_naginata_scale,
    )
    shutil.copyfile(dst_nag, props_dir / "msh_eternian_naginata.glb")
    nag_rec = props_base["msh_eternian_naginata"]
    nag_rec["glb"] = "pieces/props/etn_fixed_naginata.glb"
    nag_rec["blade"] = [0.83, 1.268]
    nag_rec["support"] = [0.0, 0.25, 0.0, 0.0, 0.68, 0.0]
    nag_rec["godot_native"] = True
    fixed_records.append(nag_rec)

    # 2. Yari: blade already upright at `[+0.81 .. +1.268m]`; slim 7.8cm cylinder shaft down to ~2.95cm!
    def _yari_scale(y: np.ndarray) -> Tuple[np.ndarray, np.ndarray]:
        w_head = _smoothstep(0.72, 0.82, y)
        s = 0.378 * (1.0 - w_head) + 1.00 * w_head
        return s, s

    dst_yari = props_dir / "etn_fixed_yari.glb"
    _transform_and_save_polearm(
        _src_of("msh_eternian_yari.glb"),
        dst_yari,
        rot_x_180=False,
        y_shift=0.0,
        scale_fn=_yari_scale,
    )
    shutil.copyfile(dst_yari, props_dir / "msh_eternian_yari.glb")
    yari_rec = props_base["msh_eternian_yari"]
    yari_rec["glb"] = "pieces/props/etn_fixed_yari.glb"
    yari_rec["blade"] = [0.82, 1.268]
    yari_rec["support"] = [0.0, 0.25, 0.0, 0.0, 0.68, 0.0]
    yari_rec["godot_native"] = True
    fixed_records.append(yari_rec)

    # 3. Porcelain Monk-Spade: keep +Y 28.4cm Celadon-medallion shovel spade head upright at `[+0.94..+1.222m]`,
    #    slim 4.0-4.4cm shaft down to ~2.95cm, and compact -Y butt crescent (`22.1cm -> 13.8cm`) so top spade dominates!
    def _spade_scale(y: np.ndarray) -> Tuple[np.ndarray, np.ndarray]:
        w_top = _smoothstep(0.84, 0.93, y)
        w_butt = 1.0 - _smoothstep(-0.60, -0.53, y)
        sx = 0.73 * (1.0 - w_top) * (1.0 - w_butt) + 1.00 * w_top + 0.72 * w_butt
        sz = 0.70 * (1.0 - w_top) * (1.0 - w_butt) + 1.00 * w_top + 0.62 * w_butt
        return sx, sz

    dst_spade = props_dir / "etn_fixed_monk_spade.glb"
    _transform_and_save_polearm(
        _src_of("msh_eternian_porcelain_monk_spade.glb"),
        dst_spade,
        rot_x_180=False,
        y_shift=0.0,
        scale_fn=_spade_scale,
    )
    shutil.copyfile(dst_spade, props_dir / "msh_eternian_porcelain_monk_spade.glb")
    sp_rec = props_base["msh_eternian_porcelain_monk_spade"]
    sp_rec["glb"] = "pieces/props/etn_fixed_monk_spade.glb"
    sp_rec["blade"] = [0.94, 1.222]
    sp_rec["support"] = [0.0, 0.24, 0.0, 0.0, 0.60, 0.0]
    sp_rec["godot_native"] = True
    fixed_records.append(sp_rec)

    return fixed_records


# ===========================================================================================================
# 5. 3D CURVE-SWEEP HELPER ON `gnat.NativePropMesh` & 10 BESPOKE ETERNIAN PROPS
# ===========================================================================================================

def add_swept_tube(
    mesh: gnat.NativePropMesh,
    spine_pts: Sequence[Tuple[float, float, float]],
    radii: Sequence[Tuple[float, float]],
    mat_slot: int = 0,
    n_seg: int = 14,
    cap_ends: bool = True,
) -> None:
    """Sweep an elliptical `(r_nrm, r_bin)` tube along an arbitrary 3D polyline `spine_pts`."""
    pts_c = np.asarray(spine_pts, dtype=np.float64)
    r_arr = np.asarray(radii, dtype=np.float64)
    if cap_ends:
        t0 = pts_c[1] - pts_c[0]
        t0 /= max(float(np.linalg.norm(t0)), 1e-9)
        t1 = pts_c[-1] - pts_c[-2]
        t1 /= max(float(np.linalg.norm(t1)), 1e-9)
        pts_c = np.vstack([pts_c[0] - t0 * 0.002, pts_c, pts_c[-1] + t1 * 0.002])
        r_arr = np.vstack([[r_arr[0] * 0.04], r_arr, [r_arr[-1] * 0.04]])

    R_n = len(pts_c)
    C_n = n_seg + 1
    grid = np.zeros((R_n, C_n, 3), dtype=np.float32)
    uvs = np.zeros((R_n, C_n, 2), dtype=np.float32)
    uv2s = np.zeros((R_n, C_n, 2), dtype=np.float32)

    prev_n = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    for i in range(R_n):
        if i == 0:
            tang = pts_c[1] - pts_c[0]
        elif i == R_n - 1:
            tang = pts_c[-1] - pts_c[-2]
        else:
            tang = pts_c[i + 1] - pts_c[i - 1]
        tang /= max(float(np.linalg.norm(tang)), 1e-9)
        n_vec = prev_n - tang * float(np.dot(prev_n, tang))
        if float(np.linalg.norm(n_vec)) < 1e-5:
            alt = np.array([0.0, 0.0, 1.0]) if abs(tang[2]) < 0.85 else np.array([0.0, 1.0, 0.0])
            n_vec = np.cross(tang, alt)
        n_vec /= max(float(np.linalg.norm(n_vec)), 1e-9)
        b_vec = np.cross(tang, n_vec)
        b_vec /= max(float(np.linalg.norm(b_vec)), 1e-9)
        prev_n = n_vec

        rn, rb = float(r_arr[i, 0]), float(r_arr[i, 1])
        vc = i / float(max(R_n - 1, 1))
        for j in range(C_n):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            grid[i, j] = pts_c[i] + n_vec * (math.cos(ang) * rn) + b_vec * (math.sin(ang) * rb)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def build_eternian_bespoke_props() -> List[Dict[str, Any]]:
    """Build all 10 bespoke 1K PBR Eternian hand props (`etno_*`) matching Refs #1-#10."""
    out: List[Dict[str, Any]] = []

    # --- Prop 1 (Ref #10): `etno_auxiliary_bayonet_rifle` (`R`, `kind: "rifle"`, `grip: "trigger"`, +Z barrel!) ---
    m1 = gnat.NativePropMesh()
    # Walnut buttstock (`z = -0.37 .. -0.04`, top `+Y`, drop `-Y`)
    add_swept_tube(
        m1,
        [(0.0, -0.055, -0.37), (0.0, -0.038, -0.24), (0.0, -0.018, -0.10), (0.0, 0.004, -0.02)],
        [(0.016, 0.052), (0.016, 0.044), (0.015, 0.028), (0.016, 0.024)],
        mat_slot=0, n_seg=12,
    )
    # Brass & gunmetal receiver housing (`z = -0.03 .. +0.19`)
    m1.add_box((0.0, 0.016, 0.08), (0.018, 0.028, 0.11), mat_slot=1, bevel=0.004)
    m1.add_box((0.0, -0.026, 0.04), (0.012, 0.022, 0.045), mat_slot=2, bevel=0.003)
    # Fluted bronze barrel + under-lug rod (`z = +0.18 .. +0.74`)
    add_swept_tube(
        m1,
        [(0.0, 0.022, 0.18), (0.0, 0.022, 0.46), (0.0, 0.022, 0.74)],
        [(0.0145, 0.0145), (0.0135, 0.0135), (0.0130, 0.0130)],
        mat_slot=1, n_seg=14,
    )
    for zb in (0.28, 0.50, 0.70):
        m1.add_box((0.0, 0.015, zb), (0.0165, 0.020, 0.014), mat_slot=2, bevel=0.003)
    # Steel halberd-bayonet spear blade (`z = +0.72 .. +1.05`, edge dropping toward `-Y` like Ref #10!)
    add_swept_tube(
        m1,
        [(0.0, 0.005, 0.72), (0.0, -0.012, 0.80), (0.0, -0.008, 0.92), (0.0, 0.014, 1.05)],
        [(0.0045, 0.018), (0.0040, 0.034), (0.0032, 0.022), (0.0012, 0.003)],
        mat_slot=3, n_seg=8,
    )
    out.append(gnat.export_native_prop_glb(
        "etno_auxiliary_bayonet_rifle", m1,
        [
            {"color": "#5d462e", "roughness": 0.56, "metallic": 0.0},
            {"color": "#9a7a38", "roughness": 0.30, "metallic": 0.92},
            {"color": "#3d424b", "roughness": 0.34, "metallic": 0.90},
            {"color": "#cfd5de", "roughness": 0.24, "metallic": 0.95},
        ],
        {
            "label": "Eternian Auxiliary Bronze Arquebus-Bayonet Lance",
            "hand": "R", "kind": "rifle", "grip": "trigger", "people": "eternian",
            "culture_label": "Eternians", "subset": "Eternian Order of Battle",
            "support": [0.0, 0.05, 0.16, 0.0, 0.05, 0.44],
            "stock": [0.0, 0.0, -0.08, 0.0, 0.0, -0.37, 0.045, 0.02, 0.06],
        },
    ))

    # --- Prop 2 (Ref #7): `etno_canopy_audit_staff` (`R`, `kind: "spear"`, `grip: "fist"`) ---
    m2 = gnat.NativePropMesh()
    # Slightly gnarled dark wood staff (`y = -0.68 .. +1.18, r = 0.0145m`)
    staff_pts = [(0.005 * math.sin(k * 1.3), -0.68 + k * 0.155, 0.005 * math.cos(k * 1.1)) for k in range(13)]
    add_swept_tube(m2, staff_pts, [(0.0145, 0.0145)] * 13, mat_slot=0, n_seg=12)
    # Bronze butt-ferrule & upper collar
    m2.add_lathe([(-0.69, 0.003), (-0.62, 0.017), (-0.56, 0.016)], n_seg=12, mat_slot=1)
    m2.add_lathe([(1.04, 0.017), (1.10, 0.026), (1.15, 0.020)], n_seg=14, mat_slot=1)
    # Wide flat octagonal Celadon-Bronze Trigram Parasol Canopy (`y = +1.14 .. +1.21, r = 0.235m`)
    m2.add_lathe([(1.135, 0.235), (1.155, 0.240), (1.185, 0.115), (1.215, 0.095), (1.230, 0.010)], n_seg=8, mat_slot=2)
    # 4 Hanging Imperial-Yellow Trigram Talisman Streamers around canopy rim
    for ang_t in (0.25 * math.pi, 0.75 * math.pi, 1.25 * math.pi, 1.75 * math.pi):
        tx, tz = 0.21 * math.cos(ang_t), 0.21 * math.sin(ang_t)
        add_swept_tube(
            m2,
            [(tx, 1.14, tz), (tx * 1.06, 1.05, tz * 1.06), (tx * 1.10, 0.95, tz * 1.10)],
            [(0.003, 0.022), (0.003, 0.024), (0.002, 0.016)],
            mat_slot=3, n_seg=6,
        )
    # Double-bulb Calabash Gourd lashed under canopy (`y = +0.82 .. +1.02, z = +0.085`)
    m2.add_lathe(
        [(0.0, 0.005), (0.03, 0.052), (0.07, 0.056), (0.11, 0.026), (0.15, 0.040), (0.19, 0.018), (0.21, 0.006)],
        n_seg=16, offset=(0.0, 0.81, 0.082), mat_slot=0,
    )
    m2.add_lathe([(0.10, 0.031), (0.12, 0.031)], n_seg=14, offset=(0.0, 0.81, 0.082), mat_slot=3)
    out.append(gnat.export_native_prop_glb(
        "etno_canopy_audit_staff", m2,
        [
            {"color": "#4b3926", "roughness": 0.58, "metallic": 0.0},
            {"color": "#947434", "roughness": 0.30, "metallic": 0.90},
            {"color": "#4f8d78", "roughness": 0.24, "metallic": 0.35, "pattern": "eternian/circuit-maze", "pat_mix": 0.35},
            {"color": "#e8b628", "roughness": 0.36, "metallic": 0.25},
        ],
        {
            "label": "Time-Auditor's Celadon Canopy & Calabash Staff",
            "hand": "R", "kind": "spear", "grip": "fist", "people": "eternian",
            "culture_label": "Eternians", "subset": "Eternian Order of Battle",
            "support": [0.0, 0.24, 0.0, 0.0, 0.62, 0.0],
        },
    ))

    # --- Prop 3 (Ref #6): `etno_enforcer_twin_scabbard` (`L`, `kind: "sheath"`, `grip: "fist"`) ---
    m3 = gnat.NativePropMesh()
    for sgn_x, z_tilt in ((-0.012, 0.055), (0.012, -0.025)):
        add_swept_tube(
            m3,
            [(sgn_x, 0.16, -0.02), (sgn_x, -0.18, 0.01 + 0.5 * z_tilt), (sgn_x, -0.54, 0.05 + z_tilt)],
            [(0.011, 0.022), (0.010, 0.020), (0.008, 0.016)],
            mat_slot=0, n_seg=10,
        )
        m3.add_box((sgn_x, 0.15, -0.02), (0.016, 0.022, 0.028), mat_slot=1, bevel=0.003)
    m3.add_box((0.0, 0.02, 0.0), (0.024, 0.040, 0.028), mat_slot=2, bevel=0.004)
    out.append(gnat.export_native_prop_glb(
        "etno_enforcer_twin_scabbard", m3,
        [
            {"color": "#161820", "roughness": 0.22, "metallic": 0.0},
            {"color": "#e5b52c", "roughness": 0.24, "metallic": 0.94},
            {"color": "#d8a428", "roughness": 0.42, "metallic": 0.15},
        ],
        {
            "label": "Relic-Cordon Enforcer's Twin Urushi & Gold Scabbards",
            "hand": "L", "kind": "sheath", "grip": "fist", "people": "eternian",
            "culture_label": "Eternians", "subset": "Eternian Order of Battle",
            "for_weapon": "msh_eternian_katana",
        },
    ))

    # --- Prop 4 (Ref #2): `etno_censor_wakizashi_scabbard` (`L`, `kind: "sheath"`, `grip: "fist"`) ---
    m4 = gnat.NativePropMesh()
    add_swept_tube(
        m4,
        [(0.0, 0.16, -0.01), (0.0, -0.15, 0.015), (0.0, -0.46, 0.065)],
        [(0.011, 0.022), (0.010, 0.020), (0.008, 0.015)],
        mat_slot=0, n_seg=10,
    )
    # Tsuba & wrapped hilt of companion wakizashi protruding above scabbard mouth (`y = +0.16 .. +0.32`)
    m4.add_lathe([(0.16, 0.038), (0.172, 0.038)], n_seg=16, offset=(0.0, 0.0, -0.01), mat_slot=1)
    add_swept_tube(
        m4,
        [(0.0, 0.172, -0.01), (0.0, 0.31, -0.022)],
        [(0.010, 0.018), (0.010, 0.018)],
        mat_slot=2, n_seg=10,
    )
    out.append(gnat.export_native_prop_glb(
        "etno_censor_wakizashi_scabbard", m4,
        [
            {"color": "#181920", "roughness": 0.20, "metallic": 0.0},
            {"color": "#e6bc44", "roughness": 0.22, "metallic": 0.96},
            {"color": "#b88a32", "roughness": 0.52, "metallic": 0.10},
        ],
        {
            "label": "Wandering Censor-Blade's Companion Wakizashi & Gold Tsuba",
            "hand": "L", "kind": "sheath", "grip": "fist", "people": "eternian",
            "culture_label": "Eternians", "subset": "Eternian Order of Battle",
            "for_weapon": "msh_eternian_katana",
        },
    ))

    # --- Prop 5 (Ref #4): `etno_prefect_ritual_bell` (`R`, `kind: "mace"`, `grip: "fist"`) ---
    m5 = gnat.NativePropMesh()
    # Celadon-jade & brass grip (`y = -0.10 .. +0.11`) + flared octagonal trigram ritual bell (`y = +0.11 .. +0.28`)
    m5.add_lathe([(-0.10, 0.016), (-0.08, 0.013), (0.08, 0.014), (0.11, 0.022)], n_seg=14, mat_slot=1)
    m5.add_lathe(
        [(0.11, 0.020), (0.15, 0.044), (0.22, 0.056), (0.27, 0.068), (0.28, 0.064), (0.25, 0.012)],
        n_seg=8, mat_slot=0,
    )
    # 3 Brass coin-rings on braided obsidian cord loop
    for ang_c in (-0.7, 0.0, 0.7):
        m5.add_box((0.0, -0.12 - 0.02 * math.cos(ang_c), 0.038 * math.sin(ang_c)), (0.003, 0.018, 0.018), mat_slot=2, bevel=0.002)
    out.append(gnat.export_native_prop_glb(
        "etno_prefect_ritual_bell", m5,
        [
            {"color": "#c99c38", "roughness": 0.26, "metallic": 0.94, "pattern": "eternian/circuit-maze", "pat_mix": 0.30},
            {"color": "#58ad88", "roughness": 0.18, "metallic": 0.04},
            {"color": "#ebb93c", "roughness": 0.22, "metallic": 0.96},
        ],
        {
            "label": "Diviner-Prefect's Cast-Bronze Trigram Bell & Coin-Cord",
            "hand": "R", "kind": "mace", "grip": "fist", "people": "eternian",
            "culture_label": "Eternians", "subset": "Eternian Order of Battle",
            "blade": [0.12, 0.28],
        },
    ))

    # --- Prop 6 (Ref #5): `etno_khakkhara_ring_staff` (`R`, `kind: "spear"`, `grip: "fist"`) ---
    m6 = gnat.NativePropMesh()
    # Sleek bronze-and-urushi `1.96m` staff (`y = -0.68 .. +0.86, r = 0.0145m`) + pointed butt-cone
    m6.add_lathe(
        [(-0.70, 0.002), (-0.65, 0.020), (-0.61, 0.015), (-0.12, 0.0145), (0.16, 0.0150), (0.78, 0.0145), (0.85, 0.024)],
        n_seg=14, mat_slot=0,
    )
    m6.add_lathe([(-0.66, 0.021), (-0.60, 0.016)], n_seg=14, mat_slot=1)
    m6.add_lathe([(0.76, 0.018), (0.83, 0.030), (0.89, 0.022)], n_seg=16, mat_slot=1)
    # Central golden spire (`+0.88 .. +1.20`)
    m6.add_lathe([(0.88, 0.018), (0.98, 0.022), (1.12, 0.009), (1.21, 0.002)], n_seg=12, mat_slot=2)
    # Twin open horseshoe 24k-gold crescents (`z = ±0.03 .. ±0.135`, `y = +0.90 .. +1.28`, Ref #5!)
    for sgn_z in (-1.0, 1.0):
        horn_pts = [
            (0.0, 0.89, sgn_z * 0.018),
            (0.0, 0.95, sgn_z * 0.095),
            (0.0, 1.06, sgn_z * 0.132),
            (0.0, 1.19, sgn_z * 0.118),
            (0.0, 1.27, sgn_z * 0.056),
        ]
        add_swept_tube(m6, horn_pts, [(0.010, 0.016), (0.011, 0.020), (0.011, 0.022), (0.010, 0.019), (0.008, 0.012)], mat_slot=2, n_seg=10)
        # 2 Interlocking 24k-gold jingling rings hung on each horn (`4` rings total!)
        for ry, rz, tilt_x in ((0.99, sgn_z * 0.115, 0.35), (1.08, sgn_z * 0.130, -0.35)):
            ring_pts = [
                (0.042 * math.sin(a) * math.cos(tilt_x), ry - 0.042 + 0.042 * math.cos(a), rz + 0.042 * math.sin(a) * math.sin(tilt_x))
                for a in np.linspace(0.0, 2.0 * math.pi, 15)
            ]
            add_swept_tube(m6, ring_pts, [(0.0048, 0.0048)] * 15, mat_slot=2, n_seg=8, cap_ends=False)
    out.append(gnat.export_native_prop_glb(
        "etno_khakkhara_ring_staff", m6,
        [
            {"color": "#3c3224", "roughness": 0.44, "metallic": 0.15},
            {"color": "#a88332", "roughness": 0.28, "metallic": 0.92},
            {"color": "#ecc042", "roughness": 0.20, "metallic": 0.96},
        ],
        {
            "label": "Grand Scroll-Inquisitor's Ringed Golden Khakkhara Staff",
            "hand": "R", "kind": "spear", "grip": "fist", "people": "eternian",
            "culture_label": "Eternians", "subset": "Eternian Order of Battle",
            "support": [0.0, 0.24, 0.0, 0.0, 0.62, 0.0],
            "blade": [0.89, 1.28],
        },
    ))

    # --- Prop 7 (Ref #5): `etno_celadon_censor_lantern` (`L`, `kind: "tool"`, `hang: [0, 0, 1]`, +Z downward!) ---
    m7 = gnat.NativePropMesh()
    # Brass suspension bail at `[0, 0, 0] .. z = +0.07`
    bail_pts = [(0.0, 0.032 * math.sin(a), 0.036 - 0.036 * math.cos(a)) for a in np.linspace(-0.85 * math.pi, 0.85 * math.pi, 13)]
    add_swept_tube(m7, bail_pts, [(0.0045, 0.0045)] * 13, mat_slot=0, n_seg=8)
    # Pagoda-eave brass top canopy (`z = 0.065 .. 0.125`), glowing celadon glass cylinder (`z = 0.125 .. 0.225`), brass base (`z = 0.225 .. 0.285`)
    add_swept_tube(
        m7,
        [(0.0, 0.0, 0.062), (0.0, 0.0, 0.088), (0.0, 0.0, 0.112), (0.0, 0.0, 0.126)],
        [(0.014, 0.014), (0.052, 0.052), (0.082, 0.082), (0.056, 0.056)],
        mat_slot=0, n_seg=16,
    )
    add_swept_tube(
        m7,
        [(0.0, 0.0, 0.124), (0.0, 0.0, 0.175), (0.0, 0.0, 0.226)],
        [(0.048, 0.048), (0.050, 0.050), (0.044, 0.044)],
        mat_slot=1, n_seg=16, cap_ends=False,
    )
    for ang_r in (0.0, 0.5 * math.pi, math.pi, 1.5 * math.pi):
        rx, ry = 0.053 * math.cos(ang_r), 0.053 * math.sin(ang_r)
        add_swept_tube(m7, [(rx, ry, 0.120), (rx * 0.94, ry * 0.94, 0.230)], [(0.0038, 0.0038)] * 2, mat_slot=0, n_seg=6)
    add_swept_tube(
        m7,
        [(0.0, 0.0, 0.224), (0.0, 0.0, 0.246), (0.0, 0.0, 0.286)],
        [(0.062, 0.062), (0.042, 0.042), (0.003, 0.003)],
        mat_slot=0, n_seg=16,
    )
    out.append(gnat.export_native_prop_glb(
        "etno_celadon_censor_lantern", m7,
        [
            {"color": "#d4a83c", "roughness": 0.24, "metallic": 0.94},
            {"color": "#8ef5d4", "roughness": 0.14, "metallic": 0.0, "emissive": "#68f2c8", "emissive_energy": 2.6},
        ],
        {
            "label": "Censorate Glowing Celadon-Jade Pagoda Lantern",
            "hand": "L", "kind": "tool", "grip": "fist", "people": "eternian",
            "culture_label": "Eternians", "subset": "Eternian Order of Battle",
            "hang": [0, 0, 1], "hang_clear": [0.085, 0.085, 0.29], "lit": True,
        },
    ))

    # --- Prop 8 (Ref #9): `etno_tech_sentinel_buckler` (`L`, `kind: "shield"`, `-X` outward boss!) ---
    m8 = gnat.NativePropMesh()
    # Domed circular shield centered at `x = -0.055m`, outer boss apex at `x = -0.112m`, grip bar at `x = -0.008m`!
    n_seg_s = 32
    # Outer face (0 = central gold boss `r <= 0.14m`, 1 = gunmetal bevel `0.14..0.235m`, 2 = glowing cyan rim `0.235..0.26m`)
    ring_specs = [
        (0.002, -0.112, 0),
        (0.075, -0.106, 0),
        (0.138, -0.090, 0),
        (0.142, -0.088, 1),
        (0.232, -0.062, 1),
        (0.236, -0.060, 2),
        (0.262, -0.052, 2),
    ]
    for si_s in range(len(ring_specs) - 1):
        r0_s, x0_s, m_id = ring_specs[si_s]
        r1_s, x1_s, _ = ring_specs[si_s + 1]
        pts_f = np.zeros((2, n_seg_s + 1, 3), dtype=np.float32)
        pts_b = np.zeros((2, n_seg_s + 1, 3), dtype=np.float32)
        uv_s = np.zeros((2, n_seg_s + 1, 2), dtype=np.float32)
        uv2_s = np.zeros((2, n_seg_s + 1, 2), dtype=np.float32)
        for j_s in range(n_seg_s + 1):
            ang = (j_s % n_seg_s) * (2.0 * math.pi / n_seg_s)
            cy_s, cz_s = math.cos(ang), math.sin(ang)
            pts_f[0, j_s] = (x0_s, cy_s * r0_s, cz_s * r0_s)
            pts_f[1, j_s] = (x1_s, cy_s * r1_s, cz_s * r1_s)
            pts_b[0, j_s] = (x0_s + 0.011, cy_s * r0_s, cz_s * r0_s)
            pts_b[1, j_s] = (x1_s + 0.011, cy_s * r1_s, cz_s * r1_s)
            uv_s[0, j_s] = (j_s / float(n_seg_s), 0.2)
            uv_s[1, j_s] = (j_s / float(n_seg_s), 0.8)
        # Note: facing `-X`, so `flip=True` makes front face normals point toward `-X` (outward)!
        m8._append_grid(pts_f, uv_s, m_id, flip=True, uv2s=uv2_s)
        m8._append_grid(pts_b, uv_s, 1, flip=False, uv2s=uv2_s)
    # Rear grip handle bar at `x = [-0.045 .. +0.004]`
    add_swept_tube(
        m8,
        [(-0.050, -0.075, 0.0), (-0.006, -0.055, 0.0), (-0.006, 0.055, 0.0), (-0.050, 0.075, 0.0)],
        [(0.010, 0.012)] * 4, mat_slot=1, n_seg=8,
    )
    out.append(gnat.export_native_prop_glb(
        "etno_tech_sentinel_buckler", m8,
        [
            {"color": "#e5ba3e", "roughness": 0.22, "metallic": 0.96, "pattern": "eternian/circuit-maze-rank", "pat_mix": 0.28},
            {"color": "#2f3644", "roughness": 0.30, "metallic": 0.92},
            {"color": "#5ff0ff", "roughness": 0.14, "metallic": 0.10, "emissive": "#38e4ff", "emissive_energy": 2.8},
        ],
        {
            "label": "Sanctum Tech-Sentinel's Cyan-Rimmed Gold & Gunmetal Buckler",
            "hand": "L", "kind": "shield", "grip": "fist", "low_turn": 90,
            "people": "eternian", "culture_label": "Eternians", "subset": "Eternian Order of Battle",
        },
    ))

    # --- Prop 9 (Ref #1): `etno_paladin_gold_scabbard` (`L`, `kind: "sheath"`, `grip: "fist"`) ---
    m9 = gnat.NativePropMesh()
    add_swept_tube(
        m9,
        [(0.0, 0.20, -0.015), (0.0, -0.18, 0.015), (0.0, -0.60, 0.085)],
        [(0.012, 0.023), (0.011, 0.021), (0.008, 0.016)],
        mat_slot=0, n_seg=12,
    )
    for yb_s, z_s in ((0.18, -0.014), (0.02, -0.002), (-0.56, 0.076)):
        m9.add_box((0.0, yb_s, z_s), (0.015, 0.028, 0.026), mat_slot=1, bevel=0.003)
    m9.add_box((0.0, 0.08, -0.006), (0.016, 0.036, 0.027), mat_slot=2, bevel=0.004)
    out.append(gnat.export_native_prop_glb(
        "etno_paladin_gold_scabbard", m9,
        [
            {"color": "#1c1816", "roughness": 0.18, "metallic": 0.0},
            {"color": "#f0c646", "roughness": 0.19, "metallic": 0.97},
            {"color": "#efece4", "roughness": 0.45, "metallic": 0.0},
        ],
        {
            "label": "Golden Yoroi Paladin's Imperial Tachi Scabbard",
            "hand": "L", "kind": "sheath", "grip": "fist", "people": "eternian",
            "culture_label": "Eternians", "subset": "Eternian Order of Battle",
            "for_weapon": "msh_eternian_katana",
        },
    ))

    # --- Prop 10 (Ref #8): `etno_archon_sarcophagus_cleaver` (`R`, `kind: "scimitar"`, colossal 1.25m Gold & Lapis Cleaver!) ---
    m10 = gnat.NativePropMesh()
    # Hooked obsidian crook-pommel (`y = -0.25 .. -0.14`) + ribbed dark grip (`y = -0.14 .. +0.08`)
    crook_pts = [
        (0.0, -0.14, 0.0),
        (0.0, -0.21, -0.015),
        (0.0, -0.25, 0.025),
        (0.0, -0.22, 0.065),
        (0.0, -0.18, 0.048),
    ]
    add_swept_tube(m10, crook_pts, [(0.015, 0.018), (0.013, 0.015), (0.011, 0.013), (0.009, 0.011), (0.006, 0.008)], mat_slot=2, n_seg=10)
    m10.add_lathe([(-0.14, 0.018), (-0.03, 0.019), (0.07, 0.022)], n_seg=12, mat_slot=2)
    # Winged 24k-Gold & Lapis-Lazuli Solar Crossguard (`y = +0.07 .. +0.16, dz = 0.26m`)
    m10.add_box((0.0, 0.11, 0.0), (0.028, 0.036, 0.125), mat_slot=0, bevel=0.006)
    m10.add_box((0.0, 0.145, 0.095), (0.022, 0.032, 0.032), mat_slot=1, bevel=0.004)
    m10.add_box((0.0, 0.145, -0.095), (0.022, 0.032, 0.032), mat_slot=1, bevel=0.004)
    # Monumental Flaring 24k-Gold Sarcophagus Broad-Cleaver Blade (`y = +0.13 .. +0.98`, flaring to `25cm` wide at tip!)
    m10.add_blade([
        (0.13, 0.000, 0.115, 0.018),
        (0.32, 0.004, 0.132, 0.017),
        (0.54, 0.010, 0.158, 0.016),
        (0.76, 0.018, 0.205, 0.015),
        (0.91, 0.026, 0.252, 0.013),
        (0.99, 0.020, 0.195, 0.005),
    ], mat_slot=0)
    # Raised Lapis-Lazuli segmented royal teeth along curved tip rim + glowing cyan-gold Sanctum eye-cartouches (0% red!)
    for ang_tip in (-0.85, -0.42, 0.0, 0.42, 0.85):
        tz_i = 0.022 + 0.105 * math.sin(ang_tip)
        ty_i = 0.94 + 0.048 * math.cos(ang_tip)
        m10.add_box((0.0, ty_i, tz_i), (0.014, 0.026, 0.022), mat_slot=1, bevel=0.003)
        m10.add_box((0.0, ty_i - 0.055, tz_i * 0.82), (0.016, 0.018, 0.012), mat_slot=3, bevel=0.002)
    # Raised golden ankh/key spine down both blade faces
    m10.add_box((0.0, 0.52, 0.008), (0.020, 0.28, 0.018), mat_slot=0, bevel=0.004)
    out.append(gnat.export_native_prop_glb(
        "etno_archon_sarcophagus_cleaver", m10,
        [
            {"color": "#f0c33e", "roughness": 0.20, "metallic": 0.97, "pattern": "eternian/circuit-maze-rank", "pat_mix": 0.24},
            {"color": "#2368b8", "roughness": 0.22, "metallic": 0.15},
            {"color": "#151720", "roughness": 0.34, "metallic": 0.40},
            {"color": "#3ce6ff", "roughness": 0.16, "metallic": 0.10, "emissive": "#2ed8ff", "emissive_energy": 2.2},
        ],
        {
            "label": "True-Heir Sarcophagus Golden & Lapis Broad-Cleaver",
            "hand": "R", "kind": "scimitar", "grip": "fist", "people": "eternian",
            "culture_label": "Eternians", "subset": "Eternian Order of Battle",
            "support": [0.0, -0.12, 0.0, 0.0, -0.02, 0.0],
            "blade": [0.14, 0.99],
        },
    ))

    return out


# ===========================================================================================================
# 6. UNIFIED CANON AUDIT ACROSS GARMENTS & PROPS (0% RED, 0 HEAD BLEED, >=3 PBR TEXTURES)
# ===========================================================================================================

def audit_eternian_oob_assets(garment_items: Sequence[Dict[str, Any]], prop_items: Sequence[Dict[str, Any]]) -> Dict[str, Any]:
    """Run strict automated verification across all compiled Eternian garments and props."""
    total_red_px = 0
    total_head_bleed = 0

    for it in garment_items:
        glb_p = GODOT_CHAR_DIR / it["glb"]
        gsh_p = glb_p.with_suffix(".gshapes.bin")
        assert glb_p.exists() and gsh_p.exists(), f"Missing GLB or GSH1: {glb_p}"
        j, b = glbio.read_glb(glb_p.read_bytes())
        prim = j["meshes"][0]["primitives"][0]
        at = prim["attributes"]
        for req in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1", "JOINTS_0", "WEIGHTS_0"):
            assert req in at, f"{it['id']}: missing {req}"
        assert len(j.get("images", [])) >= 3, f"{it['id']}: expected >=3 PBR textures"

        if it["slot"] != "head":
            skin = j["skins"][0]
            jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in skin["joints"]]
            if "Head" in jnames:
                h_idx = jnames.index("Head")
                JJ = glbio.accessor(j, b, at["JOINTS_0"])
                WW = glbio.accessor(j, b, at["WEIGHTS_0"])
                bad = int(((JJ == h_idx) & (WW > 0)).any(axis=1).sum())
                total_head_bleed += bad
                assert bad == 0, f"{it['id']} ({it['slot']}): {bad} vertices have Head bone weight!"

        im0 = j["images"][0]
        bv0 = j["bufferViews"][im0["bufferView"]]
        raw0 = bytes(b[bv0.get("byteOffset", 0):bv0.get("byteOffset", 0) + bv0["byteLength"]])
        rgb = np.asarray(Image.open(io.BytesIO(raw0)).convert("RGB"), dtype=np.float32) / 255.0
        rc, gc, bc = rgb[..., 0], rgb[..., 1], rgb[..., 2]
        red_px = int(((rc > 0.28) & (rc > 2.35 * np.maximum(gc, 0.02)) & (rc > 1.85 * np.maximum(bc, 0.02))).sum())
        total_red_px += red_px
        assert red_px == 0, f"{it['id']}: Zero-Red violation ({red_px} red px)!"

    for pr in prop_items:
        glb_p = GODOT_CHAR_DIR / pr["glb"]
        assert glb_p.exists(), f"Missing prop GLB: {glb_p}"
        j, b = glbio.read_glb(glb_p.read_bytes())
        if j.get("images"):
            im0 = j["images"][0]
            if "bufferView" in im0:
                bv0 = j["bufferViews"][im0["bufferView"]]
                raw0 = bytes(b[bv0.get("byteOffset", 0):bv0.get("byteOffset", 0) + bv0["byteLength"]])
                rgb = np.asarray(Image.open(io.BytesIO(raw0)).convert("RGB"), dtype=np.float32) / 255.0
                rc, gc, bc = rgb[..., 0], rgb[..., 1], rgb[..., 2]
                red_px = int(((rc > 0.28) & (rc > 2.35 * np.maximum(gc, 0.02)) & (rc > 1.85 * np.maximum(bc, 0.02))).sum())
                total_red_px += red_px
                assert red_px == 0, f"Prop {pr['id']}: Zero-Red violation ({red_px} red px)!"

    return {"garments_checked": len(garment_items), "props_checked": len(prop_items), "red_px": total_red_px, "head_bleed_verts": total_head_bleed}
