"""Hero Character Wardrobe Builder — **The Primarch of the Eternal State** (`eternian_primarch`).

Supreme Human Chancellor of the Six Ministries & public voice of the secluded True Heirs in Fulcrum/Sanctum.
Synthesizes the three user-supplied design references under strict Eternal State Canon Law:
  - **Architectural Massing & Layering (Ref #2)**:
      * Monumental 2-sided diamond-quilted high cradle-collar / open funnel hood-shell (`charcoal` quilted satin
        interior lining, `jet-black & 24k gold` exterior) flowing into wide quilted front lapels;
      * Broad sculptural diamond-quilted upper bell-cap sleeves (`dark charcoal` deltoid inset + fluted `black/gold`
        elbow bell-flare) over voluminous dark silk bishop lower sleeves gathered into sleek forearm cuffs;
      * Deep V-neck inner micro-pleated tunic with a long heavy 24k gold V-chain & sculpted hexagonal
        Imperial Celadon-Jade Relic Seal Cylinder pendant;
      * High-waisted sculpted 24k gold frame belt & central Deco-Gothic clasp over a plush 2-sided diamond-quilted
        floor-length wrap-skirt with an asymmetric front-left diagonal overlap split framing the striding left leg
        and metallic pewter/gold cap-toe court boot.
  - **Coloration & Botanical / Concentric Spiral Embroidery (Ref #1 + Ref #3)**:
      * Jet-black satin/velvet (`#101115`), gleaming 24k gold (`#e2b646`) cascading ginkgo-leaf fan clusters (`#1`)
        and bold concentric Deco-labyrinth spiral-scrolls (`#3`), silver-pewter (`#ced4dc`) beaded concentric
        circuit chest plastron (`#3`), gold ginkgo-fan ear-drop tassels (`#1`), gloss-black leather vambraces (`#3`),
        and jet-satin / burnished-gold court trousers (`#1` + `#3`).
  - **Ceremonial Merit-Circuit Cranial & Cheekbone Makeup (Ref #3 + Canon Lore Law)**:
      * Ultra-flush (`+1.4 mm`) second-skin skull/brow/temple/zygomatic makeup shell (`covers_hair=True`,
        `covers_face=False`, wide open almond eye apertures & bare nose-tip/mouth/chin/ears) in matte
        porcelain-alabaster rice-powder (`#eee9df`) painted with symmetrical jet-black & 24k gold circuit-maze
        merit bars, stepped under-eye cheekbone merit ticks, and a 3D circular **Celadon-Jade & 24k Gold
        Closed-Eye Sanctum Merit Seal** on the forehead.
  - **Strict Eternal State Canon Guardrails**:
      * `0%` red / crimson / scarlet / maroon pixels anywhere (verified by automated HSV/RGB pixel audit!).
      * `0%` spiky sun-rays.
      * `0.000` `Head` bone weight on all non-`head` slots (`torso`, `gloves`, `legs`, `feet`, `back`).
      * Preserves `etn_rounded_tate_citadel_guard` and all 25 core `eternian` tiers in `out/eternian_manifest.json`
        (positive shares summing to `1.000000`) with `["eternian_primarch", 0.0]` strictly LAST!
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
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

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
from garments.core import Part, J, L, R, FRONT, set_body, spine_at, first_hit, ring_points  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types.torso import torso_tube, cape  # noqa: E402
from garments.types.limbs import limb_tube, trousers  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.headgear import head_landmarks_exact  # noqa: E402


# ===========================================================================================================
# 1. CANONICAL ETERNIAN PRIMARCH PALETTE (STRICT ZERO-RED, ZERO-SUN-RAY!)
# ===========================================================================================================

PRIMARCH_HEX: Dict[str, str] = {
    "etn_prim_jet":        "#101115",  # Deep jet-black court satin/velvet
    "etn_prim_obsidian":   "#0b0c0f",  # Mirror-gloss black lacquer / patent leather
    "etn_prim_charcoal":   "#252831",  # Dark charcoal-slate quilted hood & skirt lining (Ref #2)
    "etn_prim_pleat":      "#17171c",  # Inner micro-pleated silk tunic base (Ref #2/#3)
    "etn_prim_gold":       "#e2b646",  # Gleaming 24k Sanctum gold brocade & clasps (Ref #1/#3)
    "etn_prim_gold_hi":    "#f3d87d",  # Bright 24k gold specular highlight thread
    "etn_prim_gold_ant":   "#9e792d",  # Burnished antique-gold shot-silk sheen (Ref #3)
    "etn_prim_pewter":     "#cfd5de",  # Gleaming silver-pewter beadwork & cap-toe metal (Ref #2/#3)
    "etn_prim_porcelain":  "#eee9df",  # Matte porcelain-alabaster ceremonial rice-powder makeup (Ref #3)
    "etn_prim_celadon":    "#4da37c",  # Imperial Sanctum celadon-jade seal & relic cylinder (Ref #2 + Lore)
    "etn_prim_celadon_hi": "#8ac7aa",  # Pale celadon-nephrite inner glow
}

PRIMARCH_PATTERNS: Dict[str, str] = {
    "etn_p_maze_rank":   "eternian/circuit-maze-rank",
    "etn_p_maze":        "eternian/circuit-maze",
    "etn_p_maze_b":      "eternian/circuit-maze.b",
    "etn_p_ancestors":   "eternian/closed-eye-ancestor-damask",
    "etn_p_fish_scale":  "eternian/fish-scale-court",
    "etn_p_screen_col":  "eternian/screen-pierced-collar",
}


def _lin(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


# ===========================================================================================================
# 2. PROCEDURAL 1K PBR ARTWORK GENERATORS (GINKGO FANS #1, CONCENTRIC SPIRALS #3, BEADWORK #3, MAKEUP #3)
# ===========================================================================================================

def _ginkgo_cluster_mask(
    u: np.ndarray,
    v: np.ndarray,
    centers: Sequence[Tuple[float, float, float, float]],
    aspect_u: float = 1.0,
) -> Tuple[np.ndarray, np.ndarray]:
    """Render crisp botanical Ginkgo-biloba fan leaves & delicate stems (Ref #1!).
    Each entry in `centers` is `(cu, cv, radius, angle_rad)`.
    Returns `(fill_mask_01, vein_height_01)`.
    """
    fill = np.zeros_like(u, dtype=np.float32)
    vein = np.zeros_like(u, dtype=np.float32)
    for cu, cv, rad, ang in centers:
        du = (u - cu) * aspect_u
        dv = (v - cv)
        ca, sa = math.cos(ang), math.sin(ang)
        lx = (du * ca + dv * sa) / max(rad, 1e-4)
        ly = (-du * sa + dv * ca) / max(rad, 1e-4)
        # Ginkgo fan blade opens upward (`ly > 0`) from slender cuneate base (`(0, 0)`) across +-56 degrees
        r = np.hypot(lx, np.maximum(ly, -0.40))
        th = np.arctan2(lx, np.maximum(ly, 1e-5))
        # Characteristic bilobed central cleft + delicate ruffled fan margin
        bilobe_notch = 0.24 * np.exp(-((th / 0.13) ** 2))
        scallop = 0.038 * np.cos(th * 22.0) + 0.020 * np.sin(th * 37.0)
        r_outer = 1.0 - bilobe_notch + scallop
        in_fan = (ly > 0.01) & (np.abs(th) < 0.96) & (r < r_outer)
        edge_soft = (
            np.clip((r_outer - r) / 0.045, 0.0, 1.0)
            * np.clip((0.96 - np.abs(th)) / 0.06, 0.0, 1.0)
            * np.clip(ly / 0.045, 0.0, 1.0)
        )
        # Fine radiating dichotomous ginkgo veins + subtle central cleft crease!
        vein_rib = 0.5 + 0.5 * np.cos(th * 54.0)
        cleft_line = np.exp(-((th / 0.045) ** 2)) * np.clip((r - 0.35) / 0.45, 0.0, 1.0)
        rim_welt = np.exp(-(((r - (r_outer - 0.04)) / 0.038) ** 2))
        leaf_m = np.where(in_fan, edge_soft * (1.0 - 0.55 * cleft_line), 0.0).astype(np.float32)
        # Slender curved petiole stem (`ly` in `[-0.55 .. 0.06]`)
        stem_x = 0.10 * (ly ** 2)
        stem = ((ly >= -0.52) & (ly <= 0.06) & (np.abs(lx - stem_x) < 0.034)).astype(np.float32)
        m_tot = np.maximum(leaf_m, stem * 0.92)
        h_tot = leaf_m * (0.42 + 0.38 * vein_rib + 0.20 * rim_welt) + stem * 0.68
        fill = np.maximum(fill, m_tot)
        vein = np.maximum(vein, h_tot.astype(np.float32))
    return fill, vein


def _concentric_deco_spirals(
    u: np.ndarray,
    v: np.ndarray,
    aspect_u: float = 2.0,
    centers: Optional[Sequence[Tuple[float, float, float, float]]] = None,
) -> Tuple[np.ndarray, np.ndarray]:
    """Render bold Ref-#3 gold-and-black concentric spiral-scrolls & fluted gold shell ribs!
    Returns `(gold_mask_01, rib_height_01)`.
    """
    if centers is None:
        centers = [
            (0.18, 0.28, 0.20, 1.0),
            (0.82, 0.28, 0.20, -1.0),
            (0.36, 0.62, 0.22, -1.0),
            (0.64, 0.62, 0.22, 1.0),
            (0.14, 0.84, 0.18, 1.0),
            (0.86, 0.84, 0.18, -1.0),
            (0.50, 0.24, 0.16, 1.0),
        ]
    gold = np.zeros_like(u, dtype=np.float32)
    rib = np.zeros_like(u, dtype=np.float32)
    for cu, cv, rad, chiral in centers:
        dx = (u - cu) * aspect_u
        dy = (v - cv)
        r = np.hypot(dx, dy) / max(rad, 1e-4)
        th = np.arctan2(dy, dx) * chiral
        # Archimedean spiral band + concentric target rings (matching Ref #3's bold gold-on-black spirals!)
        phase = (r * 2.85 + th / (2.0 * math.pi)) % 1.0
        band = np.clip(1.0 - np.abs(phase - 0.5) / 0.27, 0.0, 1.0)
        # Crisp step so gold bands & black velvet channels have sharp couture contrast
        step_band = np.clip((band - 0.30) / 0.16, 0.0, 1.0)
        envelope = np.clip((1.18 - r) / 0.18, 0.0, 1.0)
        # Center gold bullseye ring
        eye_ring = np.clip(1.0 - np.abs(r - 0.20) / 0.075, 0.0, 1.0)
        m = np.maximum(step_band * envelope, eye_ring)
        # Fluted radial gold cord couching inside each spiral band (Ref #3's pleated gold texture!)
        flute = 0.55 + 0.45 * np.sin(th * 28.0 + r * 8.0)
        gold = np.maximum(gold, m.astype(np.float32))
        rib = np.maximum(rib, (m * (0.42 + 0.58 * flute)).astype(np.float32))
    return gold, rib


def _diamond_quilt_field(u: np.ndarray, v: np.ndarray, nu: int, nv: int) -> Tuple[np.ndarray, np.ndarray]:
    """Deep plush diamond-quilted cushion relief `(puff_height_01, stitch_ao_01)` matching Ref #2!"""
    d1 = np.abs(((u * nu + v * nv) % 1.0) - 0.5) * 2.0
    d2 = np.abs(((u * nu - v * nv) % 1.0) - 0.5) * 2.0
    stitch = np.minimum(d1, d2)
    # Smooth pillowy cosine dome inside each diamond cell, sharp recessed stitch channel at `stitch ~ 0`
    puff = np.sin(np.clip(stitch, 0.0, 1.0) * (0.5 * math.pi)) ** 0.62
    ao = np.clip(0.52 + 0.48 * (stitch ** 0.45), 0.48, 1.0)
    return puff.astype(np.float32), ao.astype(np.float32)


@contextmanager
def primarch_pbr_hook():
    """Extend `gnat.synthesize_godot_native_pbr_atlas` cleanly in-memory so any `Part` carrying
    `p.custom_pbr_fn(sh_h, W)` writes exact 1K per-pixel `(alb_lin, rgh, met, hgt_01, ao_01, optional_alpha_01)`!
    Zero modifications to `compiler.py` on disk.
    """
    orig_synth = gnat.synthesize_godot_native_pbr_atlas

    def _custom_synth(parts, lens, share, base_albedo_lin, ao_3d_512=None, culture=""):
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
        y0 = 0
        for k, p in enumerate(parts):
            sh_h = H - y0 if k == len(parts) - 1 else max(4, int(round(share[k] * H)))
            if y0 + sh_h > H:
                sh_h = max(1, H - y0)
            fn: Optional[Callable[..., Any]] = getattr(p, "custom_pbr_fn", None)
            if fn is not None:
                touched = True
                res = fn(sh_h, W)
                c_alb = res["albedo_lin"].astype(np.float32)
                c_rgh = res["roughness"].astype(np.float32)
                c_met = res["metallic"].astype(np.float32)
                c_hgt = res["height"].astype(np.float32)
                c_ao = res["ao"].astype(np.float32)
                n_str = float(res.get("normal_strength", 3.6))

                alb[y0:y0 + sh_h] = np.clip(c_alb, 0.0, 1.0)
                rgh_1k[y0:y0 + sh_h] = np.clip(c_rgh, 0.08, 0.96)
                met_1k[y0:y0 + sh_h] = np.clip(c_met, 0.0, 1.0)
                ao_1k[y0:y0 + sh_h] = np.clip(ao_1k[y0:y0 + sh_h] * c_ao, 0.24, 1.0)
                c_nrm = gnat._sobel_height_to_normal(c_hgt, strength=n_str)
                nrm_xyz[y0:y0 + sh_h] = gnat._blend_rnm(nrm_xyz[y0:y0 + sh_h], c_nrm, float(res.get("normal_blend", 0.88)))

                if res.get("alpha") is not None:
                    if alpha_full is None:
                        alpha_full = np.ones((H, W), dtype=np.float32)
                    alpha_full[y0:y0 + sh_h] = np.clip(res["alpha"].astype(np.float32), 0.0, 1.0)
                    meta["alpha_cut"] = round(max(float(meta.get("alpha_cut", 0.0)), float(res.get("alpha_cut", 0.45))), 3)

            y0 = min(H - 1, y0 + sh_h)

        if touched:
            ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
            rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
            met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
            orm_rgb = np.dstack([
                np.clip(ao_512, 0.0, 1.0),
                np.clip(rgh_512, 0.06, 1.0),
                np.clip(met_512, 0.0, 1.0),
            ])
            nrm_rgb01 = np.clip(nrm_xyz * 0.5 + 0.5, 0.0, 1.0)
            mip_lo, mip_hi = gnat._compute_normal_mip_variance(nrm_xyz)
            meta["mip_var_lo"] = mip_lo
            meta["mip_var_hi"] = mip_hi

        return alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta

    gnat.synthesize_godot_native_pbr_atlas = _custom_synth
    try:
        yield
    finally:
        gnat.synthesize_godot_native_pbr_atlas = orig_synth


# ===========================================================================================================
# 3. 2-SIDED QUILTED ARCHITECTURAL SHELL & POST-COMPILE BONE-WEIGHT SANITIZER
# ===========================================================================================================

def build_two_sided_quilted_shell(
    name: str,
    P_outer: np.ndarray,
    inward_normals: np.ndarray,
    thick: float,
    paint: Any,
    role: Optional[str] = None,
    rigid_joint: Optional[str] = None,
    row_joints: Optional[List[Optional[str]]] = None,
    cloth: Optional[Dict[str, Any]] = None,
) -> Part:
    """Build a watertight 2-sided padded quilted shell (`closed=True`) from an `(R, C_open, 3)` outer grid:
      - Columns `0 .. C_open - 1` (`u` in `[0.0, 0.5)`): Outer brocade face
      - Columns `C_open .. 2*C_open - 1` (`u` in `[0.5, 1.0)`): Inner charcoal satin lining (`[::-1]` reversed so
        both outer AND inner faces have true outward/camera-facing normals!)
      - Top & bottom rows (`0` and `R - 1`) pinch smoothly into a rounded plush cushion rim!
    """
    R_cnt, C_open, _ = P_outer.shape
    n_in = inward_normals / np.maximum(np.linalg.norm(inward_normals, axis=-1, keepdims=True), 1e-8)
    P_inner = np.zeros_like(P_outer)
    P_out_adj = P_outer.copy()

    for i in range(R_cnt):
        # Taper thickness cleanly at top & bottom cushion rims so top/bottom seams close with a rounded welt
        if i == 0 or i == R_cnt - 1:
            t_f = 0.12
        elif i == 1 or i == R_cnt - 2:
            t_f = 0.78
        else:
            t_f = 1.0
        for j in range(C_open):
            # Also round lateral lapel/slit edges (`j == 0, C_open - 1`) into a plush piped welt
            if j == 0 or j == C_open - 1:
                c_f = 0.25
            elif j == 1 or j == C_open - 2:
                c_f = 0.82
            else:
                c_f = 1.0
            eff_t = float(thick) * t_f * c_f
            mid_pt = P_outer[i, j] + n_in[i, j] * (0.5 * float(thick))
            P_out_adj[i, j] = mid_pt - n_in[i, j] * (0.5 * eff_t)
            P_inner[i, j] = mid_pt + n_in[i, j] * (0.5 * eff_t)

    Q = np.concatenate([P_out_adj, P_inner[:, ::-1, :]], axis=1)
    grp = ["helper-skirt" if (cloth is not None and float(Q[k, :, 2].mean()) < core.CROTCH + 0.03) else "body" for k in range(R_cnt)]
    pt = Part(name, Q, True, grp, paint, rigid_joint=rigid_joint, role=role)
    pt._solidified_open_cols = C_open
    pt.no_conform = True
    if row_joints is not None:
        pt.row_joints = row_joints
    if cloth is not None:
        pt.cloth = cloth
    return pt


def _strip_non_head_bone_weights(glb_path: Path, slot: str) -> None:
    """Guarantee `0.000` `Head` bone weight on every non-`head` GLB (`torso`, `gloves`, `legs`, `feet`, `back`),
    transferring any residual neck-top `Head` weight cleanly onto `Spine2` and re-normalizing `u8` weights to `255`!
    """
    if slot == "head":
        return
    j, b = glbio.read_glb(glb_path.read_bytes())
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
    rows_hit = np.nonzero(has_head.any(axis=1))[0]
    for r_i in rows_hit:
        add_sp2 = 0.0
        for c_i in range(4):
            if int(JJ[r_i, c_i]) == head_idx and WW[r_i, c_i] > 0.0:
                add_sp2 += float(WW[r_i, c_i])
                WW[r_i, c_i] = 0.0
                JJ[r_i, c_i] = sp2_idx
        # Merge duplicate Spine2 slots on the vertex if present
        sp2_cols = [c_i for c_i in range(4) if int(JJ[r_i, c_i]) == sp2_idx]
        if sp2_cols:
            first_c = sp2_cols[0]
            tot_sp2 = add_sp2 + sum(float(WW[r_i, c_i]) for c_i in sp2_cols)
            for c_i in sp2_cols:
                WW[r_i, c_i] = 0.0
            WW[r_i, first_c] = tot_sp2
        else:
            min_c = int(np.argmin(WW[r_i]))
            JJ[r_i, min_c] = sp2_idx
            WW[r_i, min_c] = add_sp2

    w_sum = np.maximum(WW.sum(axis=1, keepdims=True), 1e-6)
    WW /= w_sum

    blobs: Dict[int, bytes] = {}
    j_bv = j["accessors"][at["JOINTS_0"]]["bufferView"]
    blobs[j_bv] = np.ascontiguousarray(JJ.astype(np.uint16 if j["accessors"][at["JOINTS_0"]]["componentType"] == 5123 else np.uint8)).tobytes()

    w_bv = w_acc["bufferView"]
    if is_u8:
        W_i = np.clip(np.rint(WW * 255.0), 0, 255).astype(np.int32)
        diff_w = 255 - W_i.sum(axis=1)
        max_col = np.argmax(W_i, axis=1)
        W_i[np.arange(len(W_i)), max_col] = np.clip(W_i[np.arange(len(W_i)), max_col] + diff_w, 0, 255)
        blobs[w_bv] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
    else:
        blobs[w_bv] = np.ascontiguousarray(WW.astype(np.float32)).tobytes()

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


def _compile_primarch_piece(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
) -> Dict[str, Any]:
    ent = gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=parts,
        culture="eternian",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=False,
    )
    glb_p = GODOT_CHAR_DIR / ent["glb"]
    _strip_non_head_bone_weights(glb_p, slot)
    return ent


# ===========================================================================================================
# 4. SLOT 1 (`head`): `etn_{s}_primarch_merit_makeup` — SECOND-SKIN MAKEUP + JADE FOREHEAD SEAL + GOLD EAR-DROPS
# ===========================================================================================================

def _build_primarch_head(s: str) -> Dict[str, Any]:
    gid = f"etn_{s}_primarch_merit_makeup"
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    # Zero sagittal X asymmetry so forehead seal & labyrinth lines sit strictly on x = 0.0!
    a_sym = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    b_sym = np.array([0.0, float(b[1]), float(b[2])], dtype=np.float64)
    h_ab = float(np.linalg.norm(b_sym - a_sym))
    fwd = -bk / max(float(np.linalg.norm(bk)), 1e-9)
    lat = left / max(float(np.linalg.norm(left)), 1e-9)
    up_u = up / max(float(np.linalg.norm(up)), 1e-9)

    z_eye = float(a_sym[2]) + f_eyes * h_ab
    z_brow = float(a_sym[2]) + f_brow * h_ab
    z_nose = float(a_sym[2]) + f_nose * h_ab
    z_seal = z_brow + 0.30 * (float(a_sym[2]) + f_crown * h_ab - z_brow)

    # Locate exact 3D ear bounding box & earlobe coordinates on `core.CO`
    hv = core.CO[core.CO[:, 2] > float(a_sym[2]) - 0.01]
    x_ear_thresh = 0.073 if s == "m" else 0.062
    ears = hv[hv[:, 0] > x_ear_thresh]
    z_ear_lo = float(ears[:, 2].min())
    z_ear_hi = float(ears[:, 2].max())
    y_ear_lo = float(ears[:, 1].min())
    y_ear_hi = float(ears[:, 1].max())
    lobe_pts = ears[np.argsort(ears[:, 2])[:10]]
    lobe_x = float(lobe_pts[:, 0].mean())
    lobe_y = float(lobe_pts[:, 1].mean())
    lobe_z = float(lobe_pts[:, 2].min())

    # Build ultra-flush (+1.4 mm) outside-in conformed 360-degree cranial + brow + temple + upper-cheekbone shell
    c_sph = a_sym + up_u * (0.48 * h_ab)
    R_sh, C_sh = 46, 76
    thetas = np.linspace(0.012, 1.88, R_sh)           # 0 = crown zenith -> 1.88 = lower cheekbone / nape
    azims = np.linspace(-math.pi, math.pi, C_sh, endpoint=False)  # 0.0 = dead-front (`u = 0.50`), seamless 360°!

    raw_r = np.zeros((R_sh, C_sh), dtype=np.float64)
    dirs = np.zeros((R_sh, C_sh, 3), dtype=np.float64)
    in_ear_or_eye = np.zeros((R_sh, C_sh), dtype=bool)

    for i, th in enumerate(thetas):
        st, ct = math.sin(th), math.cos(th)
        for j, az in enumerate(azims):
            d = up_u * ct + (fwd * math.cos(az) + lat * math.sin(az)) * st
            d /= max(float(np.linalg.norm(d)), 1e-9)
            dirs[i, j] = d
            # Outside-in raycast from 0.28 m outside skull straight toward `c_sph` (immune to oral cavity!)
            t_in = first_hit(c_sph + d * 0.28, -d, maxd=0.25)
            r_sk = (0.28 - float(t_in)) if (t_in is not None and 0.045 < (0.28 - float(t_in)) < 0.175) else 0.098
            pt_test = c_sph + d * r_sk
            # Flag vertices landing on protruding ear helix or eyeball pit so we smooth across them cleanly
            is_ear = (abs(float(pt_test[0])) > x_ear_thresh - 0.005) and (y_ear_lo - 0.008 <= float(pt_test[1]) <= y_ear_hi + 0.010) and (z_ear_lo - 0.008 <= float(pt_test[2]) <= z_ear_hi + 0.008)
            is_eye = (float(pt_test[1]) < float(c_sph[1]) - 0.04) and (abs(abs(float(pt_test[0])) - x_eye) < 0.019) and (abs(float(pt_test[2]) - z_eye) < 0.011)
            in_ear_or_eye[i, j] = is_ear or is_eye
            raw_r[i, j] = r_sk

    # Replace ear/eyeball-pit ray samples with smooth temple/orbital bridge before applying +1.45 mm second-skin offset
    clean_r = raw_r.copy()
    valid_ij = np.argwhere(~in_ear_or_eye)
    bad_ij = np.argwhere(in_ear_or_eye)
    if len(bad_ij) and len(valid_ij):
        ij_tree = cKDTree(valid_ij.astype(np.float64))
        d_k, idx_k = ij_tree.query(bad_ij.astype(np.float64), k=min(6, len(valid_ij)))
        w_k = 1.0 / np.maximum(d_k, 0.5)
        w_k /= w_k.sum(axis=1, keepdims=True)
        for bi, (ri, ci) in enumerate(bad_ij):
            nb_rc = valid_ij[idx_k[bi]]
            clean_r[ri, ci] = float(np.sum(raw_r[nb_rc[:, 0], nb_rc[:, 1]] * w_k[bi]))

    # Gentle 1-pass smoothing only over discarded ear/eye bridge, preserving exact `+1.45 mm` skin conform elsewhere!
    sm_r = 0.60 * clean_r + 0.20 * np.roll(clean_r, 1, axis=1) + 0.20 * np.roll(clean_r, -1, axis=1)
    final_r = np.where(in_ear_or_eye, sm_r, clean_r) + 0.00145
    Q_shell = c_sph[None, None, :] + dirs * final_r[..., None]

    p_shell_paint = P(
        "etn_prim_porcelain", 0.03,
        panels=[PN(0.02, 0.98, "etn_p_maze_rank", "etn_prim_gold", "etn_prim_porcelain", 0.20)],
        fabric="ceramic.mask.porcelain",
    )
    shell_pt = Part(f"{gid}_shell", Q_shell, True, ["body"] * R_sh, p_shell_paint, rigid_joint="Head", role="accessory")
    shell_pt.no_conform = True
    shell_pt.pbr = {"allow_cutout": True, "alpha_cut": 0.45, "roughness": 0.62, "detail_layer": 1, "edge_bevel": 0.004}

    # Custom 1K PBR + Cutout Alpha evaluated in EXACT 3D head-space coordinates `(X, Y, Z)`!
    pat_maze = lib.lfs_load_pattern_pbr("eternian/circuit-maze-rank", size=512)

    def _head_shell_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        Q_wrap = np.concatenate([Q_shell, Q_shell[:, :1, :]], axis=1)
        C_uv = Q_wrap.shape[1]
        vf = np.linspace(0.0, R_sh - 1, sh_h, dtype=np.float32)
        uf = np.linspace(0.0, C_uv - 1, W, dtype=np.float32)
        i0 = np.floor(vf).astype(np.int32)
        j0 = np.floor(uf).astype(np.int32)
        i1 = np.minimum(i0 + 1, R_sh - 1)
        j1 = np.minimum(j0 + 1, C_uv - 1)
        wy = (vf - i0)[:, None, None]
        wx = (uf - j0)[None, :, None]
        P_px = (
            (1.0 - wy) * ((1.0 - wx) * Q_wrap[np.ix_(i0, j0)] + wx * Q_wrap[np.ix_(i0, j1)])
            + wy * ((1.0 - wx) * Q_wrap[np.ix_(i1, j0)] + wx * Q_wrap[np.ix_(i1, j1)])
        ).astype(np.float32)

        X = P_px[..., 0]
        Y = P_px[..., 1]   # negative = front face, positive = back occiput
        Z = P_px[..., 2]
        AX = np.abs(X)
        is_front = Y < float(c_sph[1]) + 0.015

        # 1. Exact Cutout Alpha (`alpha_01`):
        #    a) Wide almond apertures around L & R eyes + eyelashes (`±x_eye, z_eye`)
        eye_dx = (AX - float(x_eye)) / 0.0235
        eye_dz = (Z - float(z_eye) - 0.0015 * ((AX - float(x_eye)) / 0.020)) / 0.0128
        eye_r = np.hypot(eye_dx, eye_dz)
        keep_eye = np.where(Y < float(c_sph[1]) - 0.02, np.clip((eye_r - 0.96) / 0.08, 0.0, 1.0), 1.0)

        #    b) Clean ear windows around L & R ears so 100% of human ears stay bare (Ref #3!)
        ear_dy = (Y - 0.5 * (y_ear_lo + y_ear_hi)) / max(0.5 * (y_ear_hi - y_ear_lo) + 0.011, 0.018)
        ear_dz = (Z - 0.5 * (z_ear_lo + z_ear_hi)) / max(0.5 * (z_ear_hi - z_ear_lo) + 0.010, 0.026)
        ear_r = np.hypot(ear_dy, ear_dz)
        keep_ear = np.where(AX > x_ear_thresh - 0.016, np.clip((ear_r - 0.95) / 0.09, 0.0, 1.0), 1.0)

        #    c) Lower facial boundary (Ref #3!): arches cleanly across nasal bridge (`z_eye - 0.007`), sweeps under
        #       the lower orbital rim across the upper zygomatic cheekbones (`z_eye - 0.026`) with crisp stepped
        #       merit notches, and rises smoothly behind the ears to the occipital hairline (`a_sym[2] + 0.015`)!
        step_tooth = 0.0045 * ((np.floor(AX / 0.0075) % 2.0) * 2.0 - 1.0) * np.clip((AX - 0.016) / 0.008, 0.0, 1.0)
        z_front_cut = (
            (z_eye - 0.0065) * np.exp(-((AX / 0.014) ** 2))
            + (z_eye - 0.0265 + step_tooth) * (1.0 - np.exp(-((AX / 0.014) ** 2)))
            + 0.008 * np.clip((AX - 0.052) / 0.025, 0.0, 1.0)
        )
        z_back_cut = float(a_sym[2]) + 0.016
        w_fb = np.clip((float(c_sph[1]) - Y + 0.015) / 0.045, 0.0, 1.0)
        z_cut = w_fb * z_front_cut + (1.0 - w_fb) * z_back_cut
        keep_low = np.clip((Z - z_cut) / 0.0035, 0.0, 1.0)

        alpha = np.clip(keep_eye * keep_ear * keep_low, 0.0, 1.0).astype(np.float32)

        # 2. Matte Porcelain-Alabaster Rice-Powder Base (`#eee9df`) + Symmetrical Black & 24k Gold Merit Circuitry!
        c_porc = _lin("#eee9df")
        c_blk = _lin("#0e0f13")
        c_gld = _lin("#e5ba49")
        c_cel = _lin("#54a882")

        alb = np.broadcast_to(c_porc, (sh_h, W, 3)).copy()
        rgh = np.full((sh_h, W), 0.66, dtype=np.float32)
        met = np.zeros((sh_h, W), dtype=np.float32)
        hgt = np.full((sh_h, W), 0.35, dtype=np.float32)
        ao = np.ones((sh_h, W), dtype=np.float32)

        # Forehead concentric Sanctum merit target centered at `(0.0, z_seal)` (Ref #3!)
        r_fh = np.hypot(X, Z - float(z_seal))
        ang_fh = np.arctan2(Z - float(z_seal), AX + 1e-6)
        in_fh_front = (Y < float(c_sph[1]) - 0.03)

        # Concentric black & 24k gold rings around the 3D Jade Forehead Seal (`r = 0.019..0.044 m`)
        ring_g1 = in_fh_front & (np.abs(r_fh - 0.0215) < 0.0024)
        ring_b1 = in_fh_front & (np.abs(r_fh - 0.0265) < 0.0028)
        ring_g2 = in_fh_front & (np.abs(r_fh - 0.0325) < 0.0024)
        ring_b2 = in_fh_front & (np.abs(r_fh - 0.0385) < 0.0030)

        # Radial cranial & temple Deco-Labyrinth bars over Porcelain-Alabaster crown (Ref #3's bold black/white/gold cranial geometry!)
        s_arc = np.arctan2(Y - float(c_sph[1]), Z - float(c_sph[2]))
        rad_sector = np.abs(((ang_fh / (math.pi / 8.0)) % 1.0) - 0.5) * 2.0
        # Keep nasal root (`AX < 0.011, Z < z_brow + 0.004`) clean porcelain-white like Ref #3!
        nasal_bridge_clear = in_fh_front & (AX < 0.011) & (Z < z_brow + 0.005)

        cranial_ribs_blk = (r_fh > 0.040) & (~nasal_bridge_clear) & (
            ((rad_sector < 0.36) & (((np.floor(r_fh / 0.0125) % 2.0) == 0.0) | ((Z > z_seal + 0.024) & (Z < z_seal + 0.058))))
            | ((np.abs(((s_arc * 10.0) % 1.0) - 0.5) < 0.20) & (np.abs(((AX * 54.0) % 1.0) - 0.5) < 0.36) & (Z > z_brow + 0.016))
        )
        cranial_ribs_gld = (r_fh > 0.040) & (~nasal_bridge_clear) & (
            ((np.abs(rad_sector - 0.44) < 0.11) & (Z > z_brow + 0.008))
            | ((AX < 0.0040) & (Z > z_seal + 0.021))  # Sagittal gold crown spine
            | ((np.abs(((s_arc * 10.0) % 1.0) - 0.24) < 0.06) & (Z > z_seal + 0.028))
        )

        # Temple & Under-Eye Stepped Cheekbone Merit Ticks (Ref #3 signature!)
        under_eye_zone = in_fh_front & (Z < z_eye + 0.002) & (Z > z_cut - 0.002) & (AX > 0.014) & (AX < 0.068)
        tick_phase = (AX * 130.0) % 1.0
        cheek_blk = under_eye_zone & (
            ((tick_phase < 0.44) & (Z < z_eye - 0.0115))
            | (np.abs(Z - (z_eye - 0.0128)) < 0.0022)
        )
        cheek_gld = under_eye_zone & (
            ((np.abs(tick_phase - 0.62) < 0.15) & (Z < z_eye - 0.0105))
            | (np.abs(Z - (z_eye - 0.0168)) < 0.0018)
        )

        # Brow arch gold & black framing bars (cleanly split across porcelain nasal root!)
        brow_arch_z = z_brow + 0.0045 - 0.0055 * ((AX - float(x_eye)) / 0.028) ** 2
        brow_blk = in_fh_front & (AX > 0.013) & (AX < 0.058) & (np.abs(Z - brow_arch_z) < 0.0024)
        brow_gld = in_fh_front & (AX > 0.013) & (AX < 0.058) & (np.abs(Z - (brow_arch_z + 0.0038)) < 0.0018)

        # Subtle `eternian/circuit-maze-rank` black & gold traces ONLY on the rear occiput (`Y >= c_sph[1] + 0.01`),
        # keeping the entire front/top cranium crisp porcelain-alabaster + black + 24k gold like Ref #3!
        if pat_maze is not None:
            pm_alb = gnat._tile_sample_2d(pat_maze["albedo_lin"], sh_h, W, 3.0, 2.0)
            pm_lum = pm_alb.mean(axis=-1)
            back_occ = (Y >= float(c_sph[1]) + 0.012)
            maze_blk = back_occ & (pm_lum < 0.14)
            maze_gld = back_occ & (pm_lum > 0.38) & (pm_alb[..., 0] > pm_alb[..., 2] * 1.35)
            maze_cel = back_occ & (pm_alb[..., 1] > pm_alb[..., 0] * 1.12) & (pm_lum > 0.22) & (pm_lum < 0.36)
        else:
            maze_blk = np.zeros((sh_h, W), dtype=bool)
            maze_gld = np.zeros((sh_h, W), dtype=bool)
            maze_cel = np.zeros((sh_h, W), dtype=bool)

        all_blk = ring_b1 | ring_b2 | cranial_ribs_blk | cheek_blk | brow_blk | maze_blk
        all_gld = ring_g1 | ring_g2 | cranial_ribs_gld | cheek_gld | brow_gld | maze_gld

        alb[all_blk] = c_blk
        rgh[all_blk] = 0.22
        hgt[all_blk] = 0.52

        alb[maze_cel] = c_cel
        rgh[maze_cel] = 0.20
        hgt[maze_cel] = 0.58

        alb[all_gld] = c_gld
        rgh[all_gld] = 0.20
        met[all_gld] = 0.96
        hgt[all_gld] = 0.78
        ao[all_blk | all_gld] = 0.94

        return {
            "albedo_lin": alb,
            "roughness": rgh,
            "metallic": met,
            "height": hgt,
            "ao": ao,
            "alpha": alpha,
            "alpha_cut": 0.45,
            "normal_strength": 3.2,
        }

    shell_pt.custom_pbr_fn = _head_shell_pbr

    # 2. 3D Sculpted Circular Forehead Sanctum Seal (`r = 0.0185 m`, `thick = 0.0038 m`) in Celadon-Jade & 24k Gold!
    d_seal = (c_sph - np.array([0.0, float(c_sph[1]), float(z_seal)]))
    d_fh = up_u * ((float(z_seal) - float(c_sph[2])) / 0.10) + fwd
    d_fh /= max(float(np.linalg.norm(d_fh)), 1e-9)
    t_fh = first_hit(c_sph + d_fh * 0.26, -d_fh, maxd=0.24)
    r_fh_sk = (0.26 - float(t_fh)) if t_fh is not None else 0.102
    seal_base = c_sph + d_fh * (r_fh_sk + 0.0010)
    seal_tan_x = lat
    seal_tan_y = np.cross(d_fh, seal_tan_x)
    seal_tan_y /= max(float(np.linalg.norm(seal_tan_y)), 1e-9)

    n_seal_c = 28
    angs_s = np.linspace(0.0, 2.0 * math.pi, n_seal_c, endpoint=False)
    # Profile `(rad_m, out_m)`: center apex -> jade cabochon -> raised gold bezel -> seated rim
    seal_prof = [
        (0.0005, 0.0042),
        (0.0065, 0.0040),
        (0.0125, 0.0034),
        (0.0145, 0.0044),  # Raised 24k gold bezel ring
        (0.0182, 0.0036),
        (0.0190, 0.0002),
    ]
    Q_seal = np.zeros((len(seal_prof), n_seal_c, 3), dtype=np.float64)
    for ri_s, (rad_s, out_s) in enumerate(seal_prof):
        for ci_s, an_s in enumerate(angs_s):
            # Subtle hexagonal-round Sanctum modulation on outer gold bezel
            hex_mod = 1.0 + (0.045 * math.cos(6.0 * an_s) if ri_s >= 3 else 0.0)
            rr = rad_s * hex_mod
            # Curve slightly backward with forehead curvature `r^2 / (2 * R_skull)` so rim seats 100% flush!
            curv_drop = (rr * rr) / (2.0 * 0.095)
            Q_seal[ri_s, ci_s] = (
                seal_base
                + (seal_tan_x * math.cos(an_s) + seal_tan_y * math.sin(an_s)) * rr
                + d_fh * (out_s - curv_drop)
            )
    p_seal_paint = P("etn_prim_celadon", 0.02, bands=[B("bottom", 0.0, 0.42, "etn_p_maze", "etn_prim_gold", "etn_prim_celadon", 0.15)], fabric="ceramic.mask.porcelain")
    seal_pt = Part(f"{gid}_jade_seal", Q_seal, True, ["body"] * len(seal_prof), p_seal_paint, rigid_joint="Head")
    seal_pt.no_conform = True

    def _seal_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        vv = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        uu = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_cel = _lin("#4ba67e")
        c_cel_hi = _lin("#89cbb0")
        c_gld = _lin("#e6bc4c")
        c_blk = _lin("#101412")
        # Inner jade (`vv < 0.56`), outer 24k gold bezel (`vv >= 0.56`), + gold closed-eye sigil across center!
        ang = uu * (2.0 * math.pi)
        px = vv * np.cos(ang)
        py = vv * np.sin(ang)
        # Closed-eye horizontal Sanctum slit & crescent lid in 24k gold across the jade cabochon!
        closed_lid = (vv < 0.46) & (np.abs(py + 0.10 * (px * 2.2) ** 2) < 0.065) & (np.abs(px) < 0.38)
        hex_ring = (np.abs(vv - 0.44) < 0.045)
        bezel = vv >= 0.56
        is_gold = closed_lid | hex_ring | bezel

        jade_glow = np.clip(1.0 - vv / 0.56, 0.0, 1.0)
        alb = c_cel[None, None, :] * (1.0 - 0.38 * jade_glow[..., None]) + c_cel_hi[None, None, :] * (0.38 * jade_glow[..., None])
        # Subtle celadon craquelure veins
        craze = np.abs(np.sin(uu * 34.0 + np.cos(vv * 22.0)) * np.cos(vv * 29.0)) < 0.05
        alb = np.where(craze[..., None] & (~is_gold[..., None]), alb * 0.76, alb)
        alb = np.where(is_gold[..., None], c_gld[None, None, :], alb)
        # Crisp dark recess border around bezel
        recess = np.abs(vv - 0.55) < 0.025
        alb = np.where(recess[..., None], c_blk[None, None, :], alb)

        rgh = np.where(is_gold, 0.19, 0.14).astype(np.float32)
        met = np.where(is_gold, 0.96, 0.02).astype(np.float32)
        hgt = np.where(is_gold, 0.82, 0.52 + 0.18 * jade_glow).astype(np.float32)
        ao = np.where(recess, 0.62, 0.98).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.4}

    seal_pt.custom_pbr_fn = _seal_pbr

    # 3. Delicate 3D 24k Gold Ginkgo-Fan Ear-Drop Tassels at L & R Earlobes (Ref #1!)
    ear_parts: List[Part] = []
    p_gold_ear = P("etn_prim_gold", 0.02, fabric="metal.gold")
    for side_tag, sgn_x in (("l", 1.0), ("r", -1.0)):
        top_e = np.array([sgn_x * (lobe_x - 0.002), lobe_y + 0.002, lobe_z + 0.002], dtype=np.float64)
        # Ginkgo fan drop flaring from gold stud (`w=2mm`) down `26mm` to scalloped fan edge (`w=13mm`, `thick=3mm`)
        fan_rows = [
            (0.000, 0.0020, 0.0020),
            (0.005, 0.0016, 0.0016),
            (0.012, 0.0052, 0.0022),
            (0.020, 0.0082, 0.0024),
            (0.026, 0.0098, 0.0018),
            (0.028, 0.0012, 0.0006),
        ]
        n_ec = 14
        e_angs = np.linspace(0.0, 2.0 * math.pi, n_ec, endpoint=False)
        Q_ear = np.zeros((len(fan_rows), n_ec, 3), dtype=np.float64)
        for ri_e, (dz_e, wx_e, wy_e) in enumerate(fan_rows):
            for ci_e, an_e in enumerate(e_angs):
                # Orient wide face visibly in front/3-quarter view
                lx = math.cos(an_e) * wx_e * 0.45 - math.sin(an_e) * wy_e * 0.85
                ly = math.cos(an_e) * wx_e * 0.85 + math.sin(an_e) * wy_e * 0.45
                scallop_z = -0.0015 * abs(math.cos(3.0 * an_e)) if ri_e == 4 else 0.0
                Q_ear[ri_e, ci_e] = top_e + np.array([sgn_x * lx, ly, -dz_e + scallop_z])
        ep = Part(f"{gid}_eardrop_{side_tag}", Q_ear, True, ["body"] * len(fan_rows), p_gold_ear, rigid_joint="Head")
        ep.no_conform = True
        ear_parts.append(ep)

    return _compile_primarch_piece(
        gid=gid,
        label="Primarch's Sanctum Merit-Circuit Makeup & Jade Seal",
        slot="head",
        parts=[shell_pt, seal_pt] + ear_parts,
        covers_hair=True,
        covers_face=False,
    )


# ===========================================================================================================
# 5. SLOT 2 (`torso`): `etn_{s}_primarch_sanctum_robes` — ARCHITECTURAL QUILTED ROBES (#2 + #1 & #3)
# ===========================================================================================================

def _build_primarch_torso(s: str) -> Dict[str, Any]:
    gid = f"etn_{s}_primarch_sanctum_robes"

    # --- A. Single-Wall Inner Plastron Trunk (`z <= TOP - 0.004`, full clavicle coverage, zero Head weight!) ---
    # Combines Ref #2's fine vertical dark micro-pleats with Ref #3's silver-pewter & gold beaded chest circuit plastron!
    p_inner = P(
        "etn_prim_pleat", 0.05,
        panels=[PN(0.04, 0.96, "etn_p_maze_rank", "etn_prim_pewter", "etn_prim_pleat", 0.18)],
        fabric="cloth.silk.beadcone",
    )
    inner_trunk = torso_tube(
        f"{gid}_inner_trunk",
        core.TOP - 0.004,
        core.WAIST - 0.052,
        0.020,
        p_inner,
        n=52,
        rows=18,
    )

    def _inner_plastron_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        # Note: in `ring_points`, `ang = 0` is back (`+Y`), `ang = pi` (`u = 0.50`) is dead-front (`-Y`)!
        du_front = np.abs(u - 0.50) * 2.0  # 0 at front sternum midline, 1 at back midline

        c_silk = _lin("#131318")
        c_pewter = _lin("#d0d6df")
        c_gold = _lin("#e0b548")
        c_obsidian = _lin("#0c0d10")

        # Fine vertical micro-pleats (`Ref #2` chest texture!)
        pleat = 0.5 + 0.5 * np.cos(u * (2.0 * math.pi * 68.0))
        alb = c_silk[None, None, :] * (0.82 + 0.30 * pleat[..., None])
        rgh = np.full((sh_h, W), 0.42, dtype=np.float32)
        met = np.zeros((sh_h, W), dtype=np.float32)
        hgt = (0.28 + 0.34 * pleat).astype(np.float32)
        ao = (0.76 + 0.24 * pleat).astype(np.float32)

        # Gloss-black satin lower waist zone (`v > 0.68`, matching Ref #3's sleek black waist!)
        low_waist = v > 0.68
        alb = np.where(low_waist[..., None], c_obsidian[None, None, :] * (0.90 + 0.10 * pleat[..., None]), alb)
        rgh = np.where(low_waist, 0.24, rgh)

        # Ref #3 Silver-Pewter & Pale-Gold Beaded Concentric Circuit Plastron on upper-mid front chest (`du_front < 0.34, v < 0.68`)!
        # Includes Ref #3's central vertical dark silk seam & upper sternum keyhole framing the 3D Jade Pendant!
        plastron_env = (du_front < 0.33 * (1.0 - 0.35 * v)) & (v < 0.66)
        keyhole = (np.hypot(du_front / 0.065, (v - 0.22) / 0.11) < 1.0) | (du_front < 0.016)
        in_plastron = plastron_env & (~keyhole)

        # Concentric Deco-circuit tracks + fine seed-bead grid (`bead_dot`)
        r_c1 = np.hypot((du_front - 0.12) / 0.14, (v - 0.36) / 0.20)
        r_c2 = np.hypot(du_front / 0.26, (v - 0.48) / 0.24)
        track = (np.abs(((r_c1 * 5.0) % 1.0) - 0.5) < 0.30) | (np.abs(((r_c2 * 6.0) % 1.0) - 0.5) < 0.26)
        gold_accent = (np.abs(((r_c1 * 5.0) % 1.0) - 0.5) < 0.10)
        bx = ((u * 190.0) % 1.0) - 0.5
        by = ((v * 110.0) % 1.0) - 0.5
        bead = np.clip(1.0 - np.hypot(bx, by) / 0.46, 0.0, 1.0)

        pew_m = in_plastron & track & (~gold_accent) & (bead > 0.18)
        gld_m = in_plastron & gold_accent & (bead > 0.18)

        alb = np.where(pew_m[..., None], c_pewter[None, None, :] * (0.78 + 0.28 * bead[..., None]), alb)
        rgh = np.where(pew_m, 0.24, rgh)
        met = np.where(pew_m, 0.92, met)
        hgt = np.where(pew_m, 0.48 + 0.48 * bead, hgt)

        alb = np.where(gld_m[..., None], c_gold[None, None, :] * (0.80 + 0.25 * bead[..., None]), alb)
        rgh = np.where(gld_m, 0.20, rgh)
        met = np.where(gld_m, 0.96, met)
        hgt = np.where(gld_m, 0.52 + 0.48 * bead, hgt)

        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.4}

    inner_trunk.custom_pbr_fn = _inner_plastron_pbr

    # --- B. Voluminous Billowing Charcoal-Black Silk Lower Bishop Sleeves (`Ref #2` upper-forearm blouson!) ---
    # Billows generously right under the quilted elbow bell-sleeve (`s_fa = 0.0..0.42`) and tapers cleanly (`0.0068`)
    # BEFORE mid-forearm so `lacquer_cuffs` (`s_fa = 0.36..0.95`) showcase sleek gloss-black leather & gold (`Ref #3`)!
    p_bishop = P(
        "etn_prim_jet", 0.04,
        fabric="cloth.silk.shot",
    )
    bishop_sleeves: List[Part] = []
    for side_name in (L, R):
        a_j, e_j, h_j = J(side_name + "Arm"), J(side_name + "ForeArm"), J(side_name + "Hand")
        path_slv = [a_j, e_j, e_j + (h_j - e_j) * 0.86]
        slv = limb_tube(
            f"{gid}_sleeve_{side_name[0]}",
            None, None, 0.015, p_bishop,
            n=28, rows=16, ease_end=0.0068, start_back=0.050,
            path=path_slv, bvh=core.BVH_A, rmax=0.135, role="sleeve", side=side_name[0],
        )
        R_sl = slv.P.shape[0]
        # Puff ONLY around elbow / upper-forearm (`rows 3..9`), keeping lower forearm (`rows 10..15`) sleek & tucked inside vambrace!
        for r_i in range(3, 10):
            u_bl = (r_i - 3) / 6.0
            puff_m = 0.026 * math.sin(math.pi * u_bl)
            c_ring = slv.P[r_i].mean(axis=0)
            dv = slv.P[r_i] - c_ring[None, :]
            d_len = np.maximum(np.linalg.norm(dv, axis=1, keepdims=True), 1e-6)
            slv.P[r_i] = c_ring[None, :] + dv * ((d_len + puff_m) / d_len)
            slv.P[r_i, :, 2] -= 0.010 * math.sin(math.pi * u_bl)

        def _bishop_pbr(sh_h: int, W: int) -> Dict[str, Any]:
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            pleat = 0.5 + 0.5 * np.cos(u * (2.0 * math.pi * 32.0))
            c_ch = _lin("#16171d")
            alb = c_ch[None, None, :] * (0.82 + 0.28 * pleat[..., None])
            rgh = np.full((sh_h, W), 0.36, dtype=np.float32)
            met = np.zeros((sh_h, W), dtype=np.float32)
            hgt = (0.30 + 0.36 * pleat).astype(np.float32)
            ao = (0.78 + 0.22 * pleat).astype(np.float32)
            return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 2.8}

        slv.custom_pbr_fn = _bishop_pbr
        bishop_sleeves.append(slv)

    lib.pre_expand_trunk_for_sleeves(inner_trunk, bishop_sleeves)

    # --- C. Monumental Padded Diamond-Quilted Fluted Bell-Cap Upper Sleeves (`Ref #2` shoulders + `#1`/`#3` gold!) ---
    p_bell_quilt = P(
        "etn_prim_jet", 0.04,
        panels=[PN(0.02, 0.98, "etn_p_ancestors", "etn_prim_gold", "etn_prim_jet", 0.20)],
        fabric="cloth.quilted.diamond",
    )
    bell_oversleeves: List[Part] = []
    for side_name, sgn_x in ((L, 1.0), (R, -1.0)):
        a_j, e_j = J(side_name + "Arm"), J(side_name + "ForeArm")
        ax_u = e_j - a_j
        L_arm = float(np.linalg.norm(ax_u))
        ax_u /= max(L_arm, 1e-8)
        # Orthonormal frame around upper arm axis
        perp1 = np.cross(ax_u, np.array([0.0, 1.0, 0.0]))
        perp1 /= max(float(np.linalg.norm(perp1)), 1e-8)
        perp2 = np.cross(ax_u, perp1)
        perp2 /= max(float(np.linalg.norm(perp2)), 1e-8)

        R_bl, C_bl = 13, 32
        angs_bl = np.linspace(0.0, 2.0 * math.pi, C_bl, endpoint=False)
        # Rows `0..10` = outer quilted bell-cap (`s = -0.04 -> 0.88`), Rows `11..12` = rolled inner charcoal cuff lip (`s = 0.88 -> 0.62`)
        Q_bl = np.zeros((R_bl, C_bl, 3), dtype=np.float64)
        for i_b in range(R_bl):
            if i_b <= 10:
                t_b = i_b / 10.0
                s_pos = -0.03 + 0.91 * t_b
                # Smooth dome cap at shoulder root (`t_b=0`) flaring into Ref #2's dramatic wide fluted bell (`t_b=0.55..1.0`)!
                r_base = 0.068 + 0.022 * math.sin(0.5 * math.pi * min(1.0, t_b / 0.35)) + 0.044 * (max(0.0, (t_b - 0.38) / 0.62) ** 1.25)
                flute_amp = 0.0085 * (max(0.0, (t_b - 0.42) / 0.58) ** 1.3)
            elif i_b == 11:
                s_pos = 0.87
                r_base = 0.120
                flute_amp = 0.0045
            else:
                s_pos = 0.64
                r_base = 0.088
                flute_amp = 0.0

            c_b = a_j + ax_u * (s_pos * L_arm)
            for j_b, an_b in enumerate(angs_bl):
                d_rad = perp1 * math.cos(an_b) + perp2 * math.sin(an_b)
                # Ensure outer clearance over inner bishop sleeve (`+16 mm`)
                h_arm = first_hit(c_b + d_rad * 0.22, -d_rad, maxd=0.20, bvh=core.BVH_A)
                r_arm_sk = (0.22 - float(h_arm)) if (h_arm is not None and 0.03 < (0.22 - float(h_arm)) < 0.11) else 0.052
                r_fluted = max(r_arm_sk + (0.018 if i_b == 12 else 0.028), r_base + flute_amp * math.cos(9.0 * an_b))
                # Clamp medial armpit penetration (`|x| >= abs(a_j[0]) - 0.055`)
                pt_cand = c_b + d_rad * r_fluted
                if abs(float(pt_cand[0])) < abs(float(a_j[0])) - 0.052 and float(pt_cand[2]) < float(a_j[2]) - 0.015:
                    pt_cand[0] = math.copysign(abs(float(a_j[0])) - 0.052, sgn_x)
                Q_bl[i_b, j_b] = pt_cand

        bl_pt = Part(f"{gid}_bellcap_{side_name[0]}", Q_bl, True, ["body"] * R_bl, p_bell_quilt, role="pauldron", side=side_name[0])
        bl_pt.is_arm = True
        bl_pt.no_conform = True

        is_left_arm = (side_name == L)

        def _make_bell_pbr(left_flag: bool):
            def _bell_pbr(sh_h: int, W: int) -> Dict[str, Any]:
                v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
                u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
                puff, q_ao = _diamond_quilt_field(u, v, nu=14, nv=7)
                c_jet = _lin("#101115")
                c_char = _lin("#23262f")
                c_gld = _lin("#e3b848")
                c_gld_hi = _lin("#f2d77b")

                # Ref #2 upper-shoulder dark charcoal diamond-quilted inset (`v < 0.34`) + jet-black & gold fluted bell (`0.34 <= v <= 0.84`)
                # + inner charcoal rolled lining (`v > 0.84`)
                upper_inset = v < 0.34
                inner_lining = v > 0.84
                bell_zone = (~upper_inset) & (~inner_lining)

                alb = np.where(
                    (upper_inset | inner_lining)[..., None],
                    c_char[None, None, :] * (0.78 + 0.30 * puff[..., None]),
                    c_jet[None, None, :] * (0.76 + 0.32 * puff[..., None]),
                )
                rgh = np.where(upper_inset | inner_lining, 0.64, 0.44).astype(np.float32)
                met = np.zeros((sh_h, W), dtype=np.float32)
                hgt = (0.22 + 0.56 * puff).astype(np.float32)

                # Gold piping arch separating the charcoal deltoid inset from the fluted bell-flare (`v ~ 0.34`) + bottom rim (`v ~ 0.83`)
                arch_pipe = (np.abs(v - (0.34 + 0.035 * np.cos(u * 2.0 * math.pi * 2.0))) < 0.018) | (np.abs(v - 0.83) < 0.018)

                # Ref #3 bold concentric gold spirals + Ref #1 cascading gold ginkgo fans (extra lush on Left arm `#1`!)
                sp_g, sp_h = _concentric_deco_spirals(u, v, aspect_u=2.4, centers=[
                    (0.25, 0.58, 0.22, 1.0),
                    (0.75, 0.58, 0.22, -1.0),
                ])
                gk_centers = [
                    (0.48, 0.52, 0.095, 0.25),
                    (0.55, 0.66, 0.105, -0.30),
                    (0.40, 0.69, 0.092, 0.42),
                ] if left_flag else [
                    (0.50, 0.64, 0.095, -0.20),
                ]
                gk_g, gk_h = _ginkgo_cluster_mask(u, v, gk_centers, aspect_u=1.55)

                emb_m = np.where(bell_zone, np.maximum(sp_g * 0.95, gk_g), 0.0)
                emb_m = np.maximum(emb_m, arch_pipe.astype(np.float32))
                emb_h = np.maximum(sp_h, gk_h)

                g_col = c_gld[None, None, :] * (0.78 + 0.28 * emb_h[..., None]) + c_gld_hi[None, None, :] * (0.16 * puff[..., None])
                alb = alb * (1.0 - emb_m[..., None]) + g_col * emb_m[..., None]
                rgh = rgh * (1.0 - emb_m) + 0.21 * emb_m
                met = np.maximum(met, emb_m * 0.95)
                hgt = np.clip(hgt + 0.26 * emb_m * (0.5 + 0.5 * emb_h), 0.0, 1.0)
                return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": q_ao, "normal_strength": 3.8}
            return _bell_pbr

        bl_pt.custom_pbr_fn = _make_bell_pbr(is_left_arm)
        bell_oversleeves.append(bl_pt)

    # --- D. Architectural 2-Sided Diamond-Quilted High Cradle-Collar & Wide Front Lapels (`Ref #2` Iconic Hood-Collar!) ---
    # Rises from high waist (`WAIST + 0.020`) along L/R edges of V-chest (`±0.050 -> ±0.140`), sweeping wide around
    # the shoulders & framing the head up to mid-temple height (`Head[2] + 0.095 m`) with `charcoal` quilted lining inside!
    a_hd = J("Head")
    z_hood_top = float(a_hd[2]) + (0.098 if s == "m" else 0.088)
    z_waist_lapel = core.WAIST + 0.020

    R_col, C_col_open = 18, 39
    # Parameter `s_c` in `[-1.0 .. +1.0]`: `-1.0` = front-right lapel (`x < 0`), `0.0` = dead-back hood center (`+Y`), `+1.0` = front-left lapel (`x > 0`)
    s_cols = np.linspace(-1.0, 1.0, C_col_open)
    P_col_outer = np.zeros((R_col, C_col_open, 3), dtype=np.float64)
    N_col_inward = np.zeros((R_col, C_col_open, 3), dtype=np.float64)

    # Pre-sample inner trunk + shoulder root surface so lapels sit cleanly `+14 mm` outside `[inner_trunk]`
    trunk_surf = lib.dense_surface_pts([inner_trunk])
    trunk_tree = cKDTree(trunk_surf)

    for j_c, sc in enumerate(s_cols):
        asc = abs(sc)
        # Angle around spine/head: `0.0` at back (`sc=0`), sweeping to `±0.86*pi` at front V-lapels (`asc=1`)
        ang_c = sc * (0.86 * math.pi)
        dx_u, dy_u = math.sin(ang_c), math.cos(ang_c)  # `ang_c=0 -> (0, +1)` back; `|ang_c|=0.86*pi -> (±0.43, -0.90)` front lapels

        # Top edge height `z_top_col(sc)`: high cradle-hood around back & sides (`asc <= 0.55`), sloping smoothly down the front V-lapels (`asc > 0.55 -> z_waist_lapel + 0.08`)!
        hood_arch = 1.0 - (max(0.0, (asc - 0.36) / 0.64) ** 1.55)
        z_hi_j = (core.SHOULDER + 0.025) + (z_hood_top - (core.SHOULDER + 0.025)) * hood_arch
        # Bottom edge height `z_lo_j(sc)`: reaches `z_waist_lapel` on front lapels (`asc >= 0.62`), and drapes cleanly onto upper back/scapulae (`SHOULDER - 0.075`) at rear (`asc == 0`)
        front_reach = max(0.0, (asc - 0.32) / 0.68) ** 1.25
        z_lo_j = (core.SHOULDER - 0.075) * (1.0 - front_reach) + z_waist_lapel * front_reach

        for i_c in range(R_col):
            v_c = i_c / float(R_col - 1)  # 0 = top rim of hood/lapel roll, 1 = bottom/outer base
            pz = z_hi_j * (1.0 - v_c) + z_lo_j * v_c

            if pz > core.TOP - 0.005:
                # Upper open funnel cradle-hood zone framing the head (Ref #2 wide sculpted quilted hood!)
                u_up = min(1.0, (pz - (core.TOP - 0.005)) / max(z_hood_top - (core.TOP - 0.005), 0.04))
                # Wide architectural cradle radius (`0.168 m` laterally, `0.150 m` posteriorly), cupping slightly inward at very top rim (`i_c == 0..2`)
                cup_in = 0.014 * ((max(0.0, 1.0 - i_c / 3.5)) ** 1.6)
                rx_h = (0.125 + 0.062 * math.sin(0.65 * math.pi * u_up) - cup_in) * (1.0 + 0.10 * (1.0 - asc))
                ry_h = 0.118 + 0.046 * u_up - cup_in * 0.7
                c_xy = np.array([0.0, float(a_hd[1]) + 0.012], dtype=np.float64)
                # Widen front opening smoothly so cheeks & gold ear-drops are 100% framed in open space!
                if dy_u < 0.0:
                    px = math.copysign(max(abs(dx_u) * rx_h, 0.125 + 0.038 * u_up), sc)
                    py = c_xy[1] + dy_u * (0.085 - 0.020 * u_up)
                else:
                    px = c_xy[0] + dx_u * rx_h
                    py = c_xy[1] + dy_u * ry_h
                P_col_outer[i_c, j_c] = [px, py, pz]
                n_vec = np.array([c_xy[0] - px, c_xy[1] - py, -0.12 * u_up], dtype=np.float64)
                N_col_inward[i_c, j_c] = n_vec / max(float(np.linalg.norm(n_vec)), 1e-8)
            else:
                # Shoulder saddle & thick quilted front V-lapels (`WAIST + 0.020 .. TOP`)
                c_sp = spine_at(min(pz, core.TOP))
                if dy_u < -0.15:
                    # Front V-lapels framing the beaded inner plastron!
                    # Inner lapel edge (`v_c = 0`) frames V from `|x| = 0.046` at waist to `|x| = 0.115` at clavicle;
                    # Outer lapel edge (`v_c = 1`) spans `+0.068 m` wider across chest/pectorals!
                    u_chest = np.clip((pz - z_waist_lapel) / max(core.TOP - z_waist_lapel, 0.10), 0.0, 1.0)
                    x_inner_v = 0.044 + 0.074 * (u_chest ** 0.85)
                    x_outer_v = x_inner_v + 0.062 + 0.022 * u_chest
                    px = math.copysign(x_inner_v * (1.0 - v_c) + x_outer_v * v_c, sc)
                    # Seat `+22 mm` proud in front of `inner_trunk` so 15 mm thick 2-sided lapel clears `inner_trunk` by `+7 mm`!
                    near_t = trunk_surf[(np.abs(trunk_surf[:, 0] - px) <= 0.024) & (np.abs(trunk_surf[:, 2] - pz) <= 0.024) & (trunk_surf[:, 1] < 0.0)]
                    y_tr = float(np.percentile(near_t[:, 1], 15)) if len(near_t) else (float(c_sp[1]) - 0.125)
                    py = y_tr - 0.022
                    # Over clavicle roof (`pz > SHOULDER - 0.02`), lift Z above shoulder slope
                    if abs(px) >= 0.075 and pz >= core.SHOULDER - 0.025:
                        hd_cl = first_hit(np.array([px, py + 0.02, core.TOP + 0.12]), np.array([0.0, 0.0, -1.0]), maxd=0.26, bvh=core.BVH_T)
                        if hd_cl is not None:
                            pz = max(pz, (core.TOP + 0.12 - float(hd_cl)) + 0.026)
                    P_col_outer[i_c, j_c] = [px, py, pz]
                    N_col_inward[i_c, j_c] = np.array([-0.15 * math.copysign(1.0, sc), 0.98, -0.10], dtype=np.float64)
                else:
                    # Lateral shoulder & upper-back shawl base of the cradle-hood
                    r_dir = np.array([dx_u, dy_u, 0.0], dtype=np.float64)
                    r_dir /= max(float(np.linalg.norm(r_dir)), 1e-8)
                    h_tr = first_hit(c_sp, r_dir, bvh=core.BVH_T) or 0.115
                    r_out = float(h_tr) + 0.034 + 0.010 * (1.0 - v_c)
                    px = float(c_sp[0]) + r_dir[0] * r_out
                    py = float(c_sp[1]) + r_dir[1] * r_out
                    if abs(px) >= 0.075 and abs(py - float(c_sp[1])) <= 0.075 and pz >= core.SHOULDER - 0.03:
                        hd_sh = first_hit(np.array([px, py, core.TOP + 0.14]), np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                        if hd_sh is not None:
                            pz = max(pz, (core.TOP + 0.14 - float(hd_sh)) + 0.028)
                    P_col_outer[i_c, j_c] = [px, py, pz]
                    N_col_inward[i_c, j_c] = np.array([-r_dir[0], -r_dir[1], -0.12], dtype=np.float64)

    # Light tangential smoothing across `(R_col, C_col_open)` so hood-to-lapel transition is pure architectural sculpture
    for _ in range(2):
        P_nb = P_col_outer.copy()
        P_nb[:, 1:-1] = 0.55 * P_col_outer[:, 1:-1] + 0.225 * (P_col_outer[:, :-2] + P_col_outer[:, 2:])
        P_nb[1:-1, :] = 0.65 * P_nb[1:-1, :] + 0.175 * (P_nb[:-2, :] + P_nb[2:, :])
        P_col_outer = P_nb

    cradle_collar = build_two_sided_quilted_shell(
        f"{gid}_cradle_collar",
        P_col_outer,
        N_col_inward,
        thick=0.015,
        paint=p_bell_quilt,
        role="band",  # `role='band'` prevents `Neck` pitch dive in `Idle` AND inherits clean `Spine1/Spine2` trunk weights!
    )

    def _collar_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        is_inner_lining = u >= 0.50
        u_face = np.where(is_inner_lining, (1.0 - u) * 2.0, u * 2.0)  # `0..1` across hood/lapels (`0` right, `1` left)

        puff, q_ao = _diamond_quilt_field(u_face, v, nu=16, nv=9)
        c_jet = _lin("#101115")
        c_char = _lin("#262932")
        c_gld = _lin("#e4b949")
        c_gld_hi = _lin("#f4da82")

        alb = np.where(
            is_inner_lining[..., None],
            c_char[None, None, :] * (0.80 + 0.28 * puff[..., None]),
            c_jet[None, None, :] * (0.76 + 0.32 * puff[..., None]),
        )
        rgh = np.where(is_inner_lining, 0.62, 0.43).astype(np.float32)
        met = np.zeros((sh_h, W), dtype=np.float32)
        hgt = (0.24 + 0.56 * puff).astype(np.float32)

        # Exterior (`~is_inner_lining`): Ref #1 cascading gold ginkgo leaves along Left Lapel (`u_face > 0.58`) + Ref #3 concentric gold spirals!
        sp_g, sp_h = _concentric_deco_spirals(u_face, v, aspect_u=2.6, centers=[
            (0.18, 0.48, 0.22, 1.0),
            (0.82, 0.48, 0.22, -1.0),
            (0.50, 0.42, 0.24, 1.0),
        ])
        gk_g, gk_h = _ginkgo_cluster_mask(u_face, v, [
            (0.88, 0.24, 0.088, -0.35),
            (0.83, 0.42, 0.095, 0.20),
            (0.90, 0.62, 0.092, -0.45),
            (0.80, 0.78, 0.088, 0.30),
            (0.13, 0.30, 0.084, 0.40),
        ], aspect_u=2.2)
        # Gold piped cord along top hood/lapel fold (`v < 0.055`) & lateral lapel borders (`u_face < 0.03 | u_face > 0.97`)
        rim_pipe = (v < 0.055) | (u_face < 0.028) | (u_face > 0.972)

        ext_emb = np.where(~is_inner_lining, np.maximum(sp_g * 0.90, gk_g), 0.0)
        ext_emb = np.maximum(ext_emb, rim_pipe.astype(np.float32))
        emb_h = np.maximum(sp_h, gk_h)

        g_col = c_gld[None, None, :] * (0.78 + 0.28 * emb_h[..., None]) + c_gld_hi[None, None, :] * (0.16 * puff[..., None])
        alb = alb * (1.0 - ext_emb[..., None]) + g_col * ext_emb[..., None]
        rgh = rgh * (1.0 - ext_emb) + 0.20 * ext_emb
        met = np.maximum(met, ext_emb * 0.96)
        hgt = np.clip(hgt + 0.28 * ext_emb * (0.5 + 0.5 * emb_h), 0.0, 1.0)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": q_ao, "normal_strength": 3.8}

    cradle_collar.custom_pbr_fn = _collar_pbr

    # --- E. 3D Sculpted Gold Collar Chain + Long V-Chain + Hexagonal Celadon-Jade Relic Seal Pendant (`Ref #2` Chest!) ---
    p_gold_metal = P("etn_prim_gold", 0.02, fabric="metal.gold")
    z_clav = core.TOP - 0.024
    z_pend = core.CHEST - (0.018 if s == "m" else 0.012)

    def _front_y_on_trunk(qx: float, qz: float) -> float:
        near = trunk_surf[(np.abs(trunk_surf[:, 0] - qx) <= 0.016) & (np.abs(trunk_surf[:, 2] - qz) <= 0.018) & (trunk_surf[:, 1] < 0.0)]
        if len(near):
            return float(np.percentile(near[:, 1], 15))
        return float(spine_at(qz)[1]) - 0.125

    # 1) Upper beaded gold collar choker arc across open V-neck (`Ref #2` upper neck chain!)
    choker_pts = []
    for x_ck in np.linspace(-0.052, 0.052, 9):
        z_ck = z_clav - 0.014 * (1.0 - (x_ck / 0.052) ** 2)
        choker_pts.append([x_ck, _front_y_on_trunk(x_ck, z_ck) - 0.0055, z_ck])
    choker_pt = lib.capped_tube(f"{gid}_gold_choker", choker_pts, 0.0038, 0.0038, p_gold_metal, n=10, rigid_joint="Spine2")
    choker_pt.no_conform = True

    # 2) Long 24k Gold V-chain (`L` & `R` strands) suspending the Celadon-Jade Cylinder
    y_pend = _front_y_on_trunk(0.0, z_pend) - 0.016
    chain_parts: List[Part] = [choker_pt]
    for side_c, sgn_c in (("l", 1.0), ("r", -1.0)):
        c_path = []
        for u_ch in np.linspace(0.0, 1.0, 7):
            xc = sgn_c * 0.048 * (1.0 - u_ch)
            zc = z_clav * (1.0 - u_ch) + (z_pend + 0.030) * u_ch
            yc = _front_y_on_trunk(xc, zc) - (0.0065 + 0.0075 * u_ch)
            c_path.append([xc, yc, zc])
        ch_pt = lib.capped_tube(f"{gid}_vchain_{side_c}", c_path, 0.0040, 0.0042, p_gold_metal, n=8, rigid_joint="Spine2")
        ch_pt.no_conform = True
        chain_parts.append(ch_pt)

    # 3) Hexagonal Celadon-Jade & 24k Gold Sanctum Relic Seal Cylinder (`Ref #2` glowing teal-jade chest pendant!)
    pend_prof = [
        (0.033, 0.0025),  # Top bail cap
        (0.029, 0.0138),  # Upper 24k gold hexagonal crown cap
        (0.021, 0.0162),  # Upper gold collar
        (0.019, 0.0155),  # Celadon-jade cylinder top
        (-0.019, 0.0155), # Celadon-jade cylinder bottom
        (-0.021, 0.0162), # Lower gold collar
        (-0.029, 0.0132), # Lower 24k gold hexagonal base cap
        (-0.035, 0.0025), # Bottom finial tip
    ]
    n_hex = 12
    hex_angs = np.linspace(0.0, 2.0 * math.pi, n_hex, endpoint=False)
    Q_pend = np.zeros((len(pend_prof), n_hex, 3), dtype=np.float64)
    for ri_p, (dz_p, rad_p) in enumerate(pend_prof):
        for ci_p, an_p in enumerate(hex_angs):
            facet = 1.0 + 0.06 * math.cos(6.0 * an_p)
            Q_pend[ri_p, ci_p] = [
                math.cos(an_p) * rad_p * facet,
                y_pend + math.sin(an_p) * rad_p * 0.78 * facet,
                z_pend + dz_p,
            ]
    p_pend_paint = P("etn_prim_celadon", 0.02, bands=[B("top", 0.0, 0.25, "etn_p_maze", "etn_prim_gold", "etn_prim_celadon", 0.14)], fabric="ceramic.mask.porcelain")
    pend_pt = Part(f"{gid}_jade_pendant", Q_pend, True, ["body"] * len(pend_prof), p_pend_paint, rigid_joint="Spine2")
    pend_pt.no_conform = True

    def _pendant_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        vv = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        uu = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_gld = _lin("#e6bc4c")
        c_cel = _lin("#45a87e")
        c_cel_hi = _lin("#8fd4b6")
        # Gold end-caps (`vv < 0.30` or `vv > 0.70`) + vertical gold cage mullions (`6` ribs) over translucent celadon jade!
        mullion = np.abs(np.sin(uu * math.pi * 6.0)) > 0.92
        is_gold = (vv < 0.30) | (vv > 0.70) | mullion
        core_glow = np.sin(np.clip((vv - 0.30) / 0.40, 0.0, 1.0) * math.pi)
        alb = c_cel[None, None, :] * (1.0 - 0.42 * core_glow[..., None]) + c_cel_hi[None, None, :] * (0.42 * core_glow[..., None])
        alb = np.where(is_gold[..., None], c_gld[None, None, :], alb)
        rgh = np.where(is_gold, 0.19, 0.14).astype(np.float32)
        met = np.where(is_gold, 0.96, 0.02).astype(np.float32)
        hgt = np.where(is_gold, 0.84, 0.48 + 0.18 * core_glow).astype(np.float32)
        ao = np.full((sh_h, W), 0.96, dtype=np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.4}

    pend_pt.custom_pbr_fn = _pendant_pbr

    # --- F. Thick 2-Sided Diamond-Quilted Asymmetric Overlap Floor-Skirt (`Ref #2` Silhouette + `#1`/`#3` Black & Gold!) ---
    # Hangs from `WAIST + 0.016` down to low shin (`ANKLE + 0.145`), with Ref #2's signature front-left diagonal
    # overlap split over `+X` (`LeftUpLeg` / `LeftLeg`) so the gloss silk left leg & pewter/gold boot stride through!
    z_sk_top = core.WAIST + 0.016
    z_sk_bot = core.ANKLE + (0.145 if s == "m" else 0.132)
    R_sk, C_sk_open = 22, 46
    zs_sk = np.linspace(z_sk_top, z_sk_bot, R_sk)

    P_sk_outer = np.zeros((R_sk, C_sk_open, 3), dtype=np.float64)
    N_sk_inward = np.zeros((R_sk, C_sk_open, 3), dtype=np.float64)

    for i_k, pz in enumerate(zs_sk):
        v_k = i_k / float(R_sk - 1)  # 0 = waist, 1 = low-shin hem
        c_sp = spine_at(max(pz, core.CROTCH))
        # Diagonal front-apron leading edge (`u_c = 0`): starts at front-left waist (`0.78*pi`, `x > 0`) and sweeps
        # diagonally across dead-front (`pi`) to front-right shin (`1.06*pi`, `x ~ -0.04`) — EXACT Ref #2 overlap line!
        ang_start = (0.78 + 0.28 * (v_k ** 0.92)) * math.pi
        # Outer-left hip/skirt edge (`u_c = 1`): wraps all the way around right (`1.5*pi`), back (`2.0*pi`), and left (`2.5*pi`),
        # starting overlapped at waist (`2.80*pi`) and opening along outer-left leg (`2.58*pi`) to frame `+X` LeftLeg!
        ang_end = (2.80 - 0.22 * (v_k ** 0.85)) * math.pi

        angs_row = np.linspace(ang_start, ang_end, C_sk_open)
        # Generous architectural quilted bell-cone radius clearing slim silk trousers (`ease=0.0115`) by >35 mm everywhere
        flare_r = 0.032 + 0.112 * (v_k ** 1.08)
        for j_k, an_k in enumerate(angs_row):
            u_c = j_k / float(C_sk_open - 1)
            dx_u, dy_u = math.sin(an_k), math.cos(an_k)
            r_dir = np.array([dx_u, dy_u, 0.0], dtype=np.float64)
            # Sample trunk/hip hull radius at `max(pz, CROTCH)` so skirt hangs smoothly in a crisp architectural A-line cone
            z_hull = max(pz, core.CROTCH + 0.02)
            h_hull = first_hit(spine_at(z_hull), r_dir, bvh=core.BVH_T) or 0.135
            # Outer overlap apron (`u_c < 0.18`) steps smoothly `+10 mm` proud over the underlying wrap start at waist!
            overlap_step = 0.010 * (1.0 - v_k * 0.5) * max(0.0, 1.0 - u_c / 0.22)
            r_tot = max(float(h_hull), 0.122) + flare_r + overlap_step
            # Slight lateral broadening (`+12%` in X) for Ref #2's sculptural wide hip/coat volume
            px = float(c_sp[0]) + dx_u * r_tot * (1.0 + 0.12 * v_k)
            py = float(c_sp[1]) + dy_u * r_tot
            # Gentle rounded corner curve at bottom diagonal apron tip (`i_k >= R_sk - 3, j_k <= 4`) like Ref #2!
            corner_lift = 0.022 * max(0.0, 1.0 - j_k / 5.0) * max(0.0, (v_k - 0.82) / 0.18)
            P_sk_outer[i_k, j_k] = [px, py, pz + corner_lift]
            N_sk_inward[i_k, j_k] = np.array([-dx_u, -dy_u, 0.0], dtype=np.float64)

    r_hip_cloth = int(np.argmin(np.abs(zs_sk - (core.CROTCH + 0.03))))
    quilted_skirt = build_two_sided_quilted_shell(
        f"{gid}_quilted_skirt",
        P_sk_outer,
        N_sk_inward,
        thick=0.012,
        paint=p_bell_quilt,
        cloth={"start": max(2, r_hip_cloth), "stiff": 0.84, "layer": 1},
    )

    def _skirt_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        is_inner_lining = u >= 0.50
        u_ext = np.where(is_inner_lining, (1.0 - u) * 2.0, u * 2.0)
        # Note on `u_ext` (`0..1`):
        #   `0.00..0.28` = Front diagonal overlap apron!
        #   `0.28..0.52` = Right hip/flank
        #   `0.52..0.78` = Back skirt
        #   `0.78..1.00` = Left hip/flank framing the striding left leg!

        puff, q_ao = _diamond_quilt_field(u_ext, v, nu=18, nv=11)
        c_jet = _lin("#101115")
        c_char = _lin("#242730")
        c_gld = _lin("#e3b747")
        c_gld_hi = _lin("#f4da82")

        alb = np.where(
            is_inner_lining[..., None],
            c_char[None, None, :] * (0.80 + 0.28 * puff[..., None]),
            c_jet[None, None, :] * (0.76 + 0.32 * puff[..., None]),
        )
        rgh = np.where(is_inner_lining, 0.62, 0.42).astype(np.float32)
        met = np.zeros((sh_h, W), dtype=np.float32)
        hgt = (0.24 + 0.58 * puff).astype(np.float32)

        # Asymmetric cascading 24k Gold Ginkgo-leaf botanical clusters (`Ref #1`!) sweeping down the diagonal front overlap
        # apron (`u_ext = 0.04..0.28`) AND clustering along the right-ankle & left-flank lower hem (`v = 0.68..0.95`)!
        gk_g, gk_h = _ginkgo_cluster_mask(u_ext, v, [
            (0.07, 0.14, 0.068, 0.35),
            (0.11, 0.22, 0.074, -0.25),
            (0.06, 0.32, 0.078, 0.42),
            (0.13, 0.41, 0.072, -0.35),
            (0.08, 0.52, 0.082, 0.22),
            (0.15, 0.62, 0.076, -0.28),
            (0.09, 0.73, 0.080, 0.36),
            (0.16, 0.82, 0.084, -0.18),
            (0.24, 0.87, 0.078, 0.45),
            (0.32, 0.89, 0.074, -0.22),
            (0.90, 0.30, 0.072, -0.38),
            (0.93, 0.46, 0.076, 0.25),
            (0.89, 0.62, 0.078, -0.30),
            (0.92, 0.78, 0.076, 0.20),
        ], aspect_u=1.65)
        # Ref #3 Concentric Gold Spiral-Scrolls on lateral/rear panels & lower border
        sp_g, sp_h = _concentric_deco_spirals(u_ext, v, aspect_u=2.6, centers=[
            (0.42, 0.48, 0.18, 1.0),
            (0.66, 0.62, 0.20, -1.0),
            (0.46, 0.84, 0.15, -1.0),
        ])
        # Gold piped trim along diagonal front split (`u_ext < 0.022`), left split (`u_ext > 0.978`), & bottom hem (`v > 0.955`)
        slit_pipe = (u_ext < 0.022) | (u_ext > 0.978) | (v > 0.958)

        ext_emb = np.where(~is_inner_lining, np.maximum(gk_g, sp_g * 0.88), 0.0)
        ext_emb = np.maximum(ext_emb, slit_pipe.astype(np.float32))
        emb_h = np.maximum(gk_h, sp_h)

        g_col = c_gld[None, None, :] * (0.78 + 0.28 * emb_h[..., None]) + c_gld_hi[None, None, :] * (0.16 * puff[..., None])
        alb = alb * (1.0 - ext_emb[..., None]) + g_col * ext_emb[..., None]
        rgh = rgh * (1.0 - ext_emb) + 0.20 * ext_emb
        met = np.maximum(met, ext_emb * 0.96)
        hgt = np.clip(hgt + 0.28 * ext_emb * (0.5 + 0.5 * emb_h), 0.0, 1.0)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": q_ao, "normal_strength": 3.8}

    quilted_skirt.custom_pbr_fn = _skirt_pbr

    # --- G. High-Waisted Sculpted 24k Gold Frame Belt & Central Deco Clasp (`Ref #1` + `Ref #2`!) ---
    p_belt = P(
        "etn_prim_obsidian", 0.03,
        bands=[
            B("top", 0.0, 0.22, "etn_p_maze_b", "etn_prim_gold", "etn_prim_obsidian", 0.14),
            B("bottom", 0.0, 0.22, "etn_p_maze_b", "etn_prim_gold", "etn_prim_obsidian", 0.14),
        ],
        fabric="leather.polished",
    )
    belt_pt = lib.proud_waist_belt(
        f"{gid}_waist_belt",
        core.WAIST - 0.004,
        core.WAIST + 0.040,
        p_belt,
        host_parts=[inner_trunk, cradle_collar, quilted_skirt],
    )

    def _belt_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_lth = _lin("#0e0f13")
        c_gld = _lin("#e5ba49")
        # Ref #1's rectangular gold frame rails along top/bottom edges + vertical gold keepers & eyelets!
        rail = (v < 0.20) | (v > 0.80) | (np.abs(((u * 14.0) % 1.0) - 0.5) < 0.07)
        eyelet = (np.abs(v - 0.50) < 0.10) & (np.abs(((u * 28.0) % 1.0) - 0.5) < 0.09)
        is_g = rail | eyelet
        alb = np.where(is_g[..., None], c_gld[None, None, :], c_lth[None, None, :])
        rgh = np.where(is_g, 0.20, 0.24).astype(np.float32)
        met = np.where(is_g, 0.96, 0.0).astype(np.float32)
        hgt = np.where(is_g, 0.78, 0.36).astype(np.float32)
        ao = np.full((sh_h, W), 0.95, dtype=np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.2}

    belt_pt.custom_pbr_fn = _belt_pbr

    # 3D Central Pointed Deco-Gothic Gold & Celadon-Jade Clasp Buckle (`Ref #2` + `Ref #1` center buckle!)
    z_b_mid = core.WAIST + 0.018
    belt_front_pts = belt_pt.P.reshape(-1, 3)
    bf_mid = belt_front_pts[(np.abs(belt_front_pts[:, 0]) <= 0.025) & (belt_front_pts[:, 1] < 0.0)]
    y_buckle = float(bf_mid[:, 1].min()) - 0.004 if len(bf_mid) else (float(spine_at(z_b_mid)[1]) - 0.155)
    buckle_prof = [
        (0.032, 0.004, 0.003),  # Top spire point (Ref #2!)
        (0.022, 0.042, 0.008),  # Wide rectangular gold frame top (Ref #1!)
        (0.000, 0.046, 0.010),  # Center celadon-gold boss
        (-0.022, 0.042, 0.008), # Wide rectangular gold frame bottom
        (-0.034, 0.004, 0.003), # Bottom spire point (Ref #2!)
    ]
    n_bk = 16
    bk_angs = np.linspace(0.0, 2.0 * math.pi, n_bk, endpoint=False)
    Q_buckle = np.zeros((len(buckle_prof), n_bk, 3), dtype=np.float64)
    for ri_bk, (dz_bk, wx_bk, wy_bk) in enumerate(buckle_prof):
        for ci_bk, an_bk in enumerate(bk_angs):
            Q_buckle[ri_bk, ci_bk] = [
                math.cos(an_bk) * wx_bk,
                y_buckle + math.sin(an_bk) * wy_bk,
                z_b_mid + dz_bk,
            ]
    buckle_pt = Part(f"{gid}_gold_buckle", Q_buckle, True, ["body"] * len(buckle_prof), p_gold_metal, rigid_joint="Spine")
    buckle_pt.no_conform = True

    all_torso_parts: List[Part] = (
        [inner_trunk]
        + bishop_sleeves
        + bell_oversleeves
        + [cradle_collar]
        + chain_parts
        + [pend_pt, quilted_skirt, belt_pt, buckle_pt]
    )

    return _compile_primarch_piece(
        gid=gid,
        label="Primarch's Quilted Gold-Scroll Architectural Robe & Jade Seal",
        slot="torso",
        parts=all_torso_parts,
    )


# ===========================================================================================================
# 6. SLOT 3 (`gloves`): `etn_{s}_primarch_lacquer_cuffs` — GLOSS-BLACK LEATHER & GOLD-FILIGREE VAMBRACES (#3)
# ===========================================================================================================

def _build_primarch_gloves(s: str) -> Dict[str, Any]:
    gid = f"etn_{s}_primarch_lacquer_cuffs"
    p_cuff = P(
        "etn_prim_obsidian", 0.03,
        bands=[
            B("top", 0.0, 0.18, "etn_p_maze_b", "etn_prim_gold", "etn_prim_obsidian", 0.14),
            B("bottom", 0.0, 0.20, "etn_p_maze_b", "etn_prim_gold", "etn_prim_obsidian", 0.14),
        ],
        fabric="armor.lamellar.urushi",
    )
    cuff_parts: List[Part] = []
    for side_name in (L, R):
        e_j, h_j = J(side_name + "ForeArm"), J(side_name + "Hand")
        # Starts at upper-mid forearm (`0.34` along forearm, cleanly receiving the tapered bishop sleeve!) down to wrist (`0.95`)
        path_c = [
            e_j + (h_j - e_j) * 0.34,
            e_j + (h_j - e_j) * 0.65,
            e_j + (h_j - e_j) * 0.95,
        ]
        cf = limb_tube(
            f"{gid}_{side_name[0]}",
            None, None, 0.0115, p_cuff,
            n=24, rows=10, ease_end=0.0092, start_back=0.0,
            path=path_c, bvh=core.BVH_A, rmax=0.078, role="sleeve", side=side_name[0],
        )
        cf.is_arm = True

        def _cuff_pbr(sh_h: int, W: int) -> Dict[str, Any]:
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            c_lac = _lin("#0c0d11")
            c_gld = _lin("#e4b949")
            c_cel = _lin("#52a680")
            # Sleek high-gloss black leather forearm vambrace (`Ref #3`!) with 24k gold Deco circuit cuffs & wrist jade pip
            fret = (
                ((v < 0.14) | (v > 0.85)) & (np.abs(((u * 16.0) % 1.0) - 0.5) < 0.34)
                | (np.abs(v - 0.15) < 0.022)
                | (np.abs(v - 0.84) < 0.022)
            )
            jade_pip = (np.hypot((u - 0.50) * 5.5, (v - 0.88) * 3.5) < 0.16)
            seam = np.abs(((u * 6.0) % 1.0) - 0.5) < 0.025
            alb = c_lac[None, None, :] * (0.94 + 0.08 * seam[..., None])
            alb = np.where(fret[..., None], c_gld[None, None, :], alb)
            alb = np.where(jade_pip[..., None], c_cel[None, None, :], alb)
            rgh = np.where(fret | jade_pip, 0.18, 0.21).astype(np.float32)
            met = np.where(fret, 0.96, 0.0).astype(np.float32)
            hgt = np.where(fret | jade_pip, 0.80, 0.42 + 0.12 * seam).astype(np.float32)
            ao = np.full((sh_h, W), 0.96, dtype=np.float32)
            return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.0}

        cf.custom_pbr_fn = _cuff_pbr
        cuff_parts.append(cf)

    return _compile_primarch_piece(
        gid=gid,
        label="Primarch's Gloss-Black Leather & Gold-Filigree Court Vambraces",
        slot="gloves",
        parts=cuff_parts,
    )


# ===========================================================================================================
# 7. SLOT 4 (`legs`): `etn_{s}_primarch_silk_trousers` — GLOSS JET-SATIN & GOLD GINKGO COURT TROUSERS (#1/#2/#3)
# ===========================================================================================================

def _build_primarch_legs(s: str) -> Dict[str, Any]:
    gid = f"etn_{s}_primarch_silk_trousers"
    p_tr = P(
        "etn_prim_jet", 0.04,
        bands=[B("bottom", 0.0, 0.20, "etn_p_maze_b", "etn_prim_gold", "etn_prim_jet", 0.14)],
        panels=[PN(0.05, 0.95, "etn_p_maze", "etn_prim_gold_ant", "etn_prim_jet", 0.16)],
        fabric="cloth.silk.shot",
    )
    # Tailored court trousers (`bag=0.010, ease=0.0155`) with full quadriceps/hip clearance during forward walk strides
    # while staying well inside the generous `flare=0.14` asymmetric quilted floor-skirt, and `ease_end=0.0075` tucking into `sanctum_boots`!
    tr_parts = list(trousers(gid, p_tr, ease=0.0155, ease_end=0.0075, bag=0.010, cuff=core.ANKLE + 0.024))

    for p_leg in tr_parts:
        is_left_leg = float(p_leg.P[:, :, 0].mean()) > 0.0

        def _make_leg_pbr(left_flag: bool):
            def _leg_pbr(sh_h: int, W: int) -> Dict[str, Any]:
                v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
                u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
                c_jet = _lin("#111216")
                c_brz_sheen = _lin("#3a2e16")  # Subtle Ref-#3 burnished antique-gold shot-silk sheen along creases
                c_gld = _lin("#e3b747")

                # Tailored silk-leather sheen folds (`Ref #2` visible leg!)
                fold = 0.5 + 0.5 * np.sin(v * 26.0 + 1.8 * np.cos(u * 2.0 * math.pi * 2.0))
                alb = c_jet[None, None, :] * (1.0 - 0.22 * (fold ** 2)[..., None]) + c_brz_sheen[None, None, :] * (0.22 * (fold ** 2)[..., None])
                rgh = (0.25 + 0.08 * fold).astype(np.float32)
                met = np.full((sh_h, W), 0.04, dtype=np.float32)
                hgt = (0.36 + 0.22 * fold).astype(np.float32)
                ao = (0.86 + 0.14 * fold).astype(np.float32)

                # Cascading 24k Gold Ginkgo leaves & gold outseam piping down the visible striding Left Leg (`Ref #1` + `Ref #2`)!
                centers = [
                    (0.50, 0.38, 0.090, 0.30),
                    (0.45, 0.54, 0.098, -0.25),
                    (0.53, 0.69, 0.098, 0.35),
                    (0.48, 0.84, 0.092, -0.20),
                ] if left_flag else [
                    (0.50, 0.82, 0.090, 0.25),
                ]
                gk_g, gk_h = _ginkgo_cluster_mask(u, v, centers, aspect_u=0.85)
                seam_g = (np.abs(u - 0.25) < 0.012).astype(np.float32) * 0.85
                emb = np.maximum(gk_g, seam_g)

                alb = alb * (1.0 - emb[..., None]) + (c_gld[None, None, :] * (0.80 + 0.24 * gk_h[..., None])) * emb[..., None]
                rgh = rgh * (1.0 - emb) + 0.21 * emb
                met = np.maximum(met, emb * 0.95)
                hgt = np.clip(hgt + 0.28 * emb, 0.0, 1.0)
                return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.0}
            return _leg_pbr

        p_leg.custom_pbr_fn = _make_leg_pbr(is_left_leg and p_leg.P.shape[0] >= 10)

    return _compile_primarch_piece(
        gid=gid,
        label="Primarch's Jet-Satin & Burnished-Gold Court Trousers",
        slot="legs",
        parts=tr_parts,
        legged=True,
    )


# ===========================================================================================================
# 8. SLOT 5 (`feet`): `etn_{s}_primarch_sanctum_boots` — PEWTER-AND-GOLD CAP-TOE GLOSS COURT BOOTS (#1 & #2)
# ===========================================================================================================

def _build_primarch_feet(s: str) -> Dict[str, Any]:
    gid = f"etn_{s}_primarch_sanctum_boots"
    p_vamp = P(
        "etn_prim_pewter", 0.03,
        bands=[B("top", 0.0, 0.25, "etn_p_maze_b", "etn_prim_gold", "etn_prim_obsidian", 0.14)],
        fabric="leather.polished",
    )
    p_shaft = P(
        "etn_prim_obsidian", 0.03,
        bands=[B("top", 0.0, 0.20, "etn_p_maze_b", "etn_prim_gold", "etn_prim_obsidian", 0.14)],
        fabric="armor.lamellar.urushi",
    )
    bt_parts = list(boots(gid, p_vamp, p_shaft, top=0.40, cuff_paint=p_shaft, ease_top=0.0096))

    for bp in bt_parts:
        nm_low = (bp.name or "").lower()
        if "sole" in nm_low:
            continue
        is_foot_vamp = ("foot" in nm_low) or (float(bp.P[:, :, 2].max()) < core.ANKLE + 0.06)

        def _make_boot_pbr(vamp_flag: bool):
            def _boot_pbr(sh_h: int, W: int) -> Dict[str, Any]:
                v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
                u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
                c_lac = _lin("#0d0e12")
                c_pew = _lin("#d2d8e2")
                c_gld = _lin("#e5ba49")

                if vamp_flag:
                    # Ref #2's signature gleaming Pewter-Silver Cap-Toe (`v > 0.62`) + 24k Gold chevron cap-border (`v ~ 0.60`)
                    # over mirror-gloss black patent leather vamp (`Ref #1` & `Ref #2`)!
                    chevron_v = 0.60 + 0.06 * np.cos(u * 2.0 * math.pi)
                    cap_pew = v > chevron_v + 0.025
                    cap_gld = np.abs(v - chevron_v) <= 0.028
                    alb = np.broadcast_to(c_lac, (sh_h, W, 3)).copy()
                    alb = np.where(cap_pew[..., None], c_pew[None, None, :], alb)
                    alb = np.where(cap_gld[..., None], c_gld[None, None, :], alb)
                    rgh = np.where(cap_pew | cap_gld, 0.20, 0.18).astype(np.float32)
                    met = np.where(cap_pew | cap_gld, 0.95, 0.0).astype(np.float32)
                    hgt = np.where(cap_gld, 0.85, np.where(cap_pew, 0.62, 0.40)).astype(np.float32)
                else:
                    # Sleek mirror-gloss black shaft (`Ref #1` & `#2`) with vertical silver-pewter shin spine & gold top cuff!
                    shin_rib = np.abs(u - 0.50) < 0.032
                    top_gld = (v < 0.12) & (np.abs(((u * 16.0) % 1.0) - 0.5) < 0.34)
                    wrinkle = 0.5 + 0.5 * np.sin(v * 34.0)
                    alb = c_lac[None, None, :] * (0.92 + 0.10 * wrinkle[..., None])
                    alb = np.where(shin_rib[..., None], c_pew[None, None, :] * 0.88, alb)
                    alb = np.where(top_gld[..., None], c_gld[None, None, :], alb)
                    rgh = np.where(shin_rib | top_gld, 0.21, 0.19).astype(np.float32)
                    met = np.where(shin_rib | top_gld, 0.94, 0.0).astype(np.float32)
                    hgt = np.where(top_gld, 0.80, np.where(shin_rib, 0.65, 0.38 + 0.12 * wrinkle)).astype(np.float32)

                ao = np.full((sh_h, W), 0.95, dtype=np.float32)
                return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.0}
            return _boot_pbr

        bp.custom_pbr_fn = _make_boot_pbr(is_foot_vamp)

    return _compile_primarch_piece(
        gid=gid,
        label="Primarch's Pewter-and-Gold Cap-Toe Gloss Court Boots",
        slot="feet",
        parts=bt_parts,
    )


# ===========================================================================================================
# 9. SLOT 6 (`back`): `etn_{s}_primarch_scroll_mantle` — CONCENTRIC GOLD-SPIRAL QUILTED SANCTUM MANTLE (#2 & #3)
# ===========================================================================================================

def _build_primarch_back(s: str, torso_ent: Dict[str, Any]) -> Dict[str, Any]:
    gid = f"etn_{s}_primarch_scroll_mantle"
    p_mantle = P(
        "etn_prim_jet", 0.04,
        panels=[PN(0.02, 0.98, "etn_p_ancestors", "etn_prim_gold", "etn_prim_jet", 0.22)],
        fabric="cloth.quilted.diamond",
    )
    z_hem = core.KNEE - 0.05
    mantle_parts = lib.dorsal_cloth_cape(gid, torso_ent, p_mantle, z_hem=z_hem)
    mp = mantle_parts[0]

    # Smooth kink-free posterior slope from row 0 (`+6 mm`, `< 34 mm` Gate 5B) to calf hem (`+38 mm`), clearing quilted robes cleanly!
    R_m, C_m = mp.P.shape[:2]
    u_lat = np.linspace(-1.0, 1.0, C_m)
    for k in range(R_m):
        v_all = k / float(max(R_m - 1, 1))
        mp.P[k, :, 1] += 0.006 + 0.034 * v_all
        if k >= 5:
            v_m = (k - 4) / float(max(R_m - 5, 1))
            mp.P[k, :, 0] = mp.P[k, :, 0] * (1.0 - 0.28 * v_m) + (u_lat * (0.17 + 0.14 * v_m)) * (0.28 * v_m)

    pat_anc = lib.lfs_load_pattern_pbr("eternian/closed-eye-ancestor-damask", size=512)

    def _mantle_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        puff, q_ao = _diamond_quilt_field(u, v, nu=14, nv=11)

        c_jet = _lin("#0f1014")
        c_gld = _lin("#e4b848")
        c_gld_hi = _lin("#f4da82")
        c_cel = _lin("#4ca27b")

        alb = c_jet[None, None, :] * (0.76 + 0.30 * puff[..., None])
        rgh = np.full((sh_h, W), 0.45, dtype=np.float32)
        met = np.zeros((sh_h, W), dtype=np.float32)
        hgt = (0.24 + 0.54 * puff).astype(np.float32)

        # Monumental Ref-#3 Concentric Gold Spiral-Labyrinth Volutes + cascading Ref-#1 Gold Ginkgo accents!
        sp_g, sp_h = _concentric_deco_spirals(u, v, aspect_u=1.35, centers=[
            (0.24, 0.26, 0.21, 1.0),
            (0.76, 0.26, 0.21, -1.0),
            (0.50, 0.52, 0.26, 1.0),
            (0.22, 0.78, 0.22, -1.0),
            (0.78, 0.78, 0.22, 1.0),
        ])
        gk_g, gk_h = _ginkgo_cluster_mask(u, v, [
            (0.50, 0.18, 0.13, 0.0),
            (0.36, 0.88, 0.13, 0.30),
            (0.64, 0.88, 0.13, -0.30),
        ])

        # Center Sanctum Closed-Eye Ancestor Roundel (`eternian/closed-eye-ancestor-damask`, strictly re-mapped to Gold + Celadon + Jet!)
        med_r = np.hypot((u - 0.50) * 1.35, v - 0.52)
        in_med = med_r < 0.15
        med_ring = np.abs(med_r - 0.155) < 0.016
        anc_gold = np.zeros((sh_h, W), dtype=np.float32)
        anc_cel = np.zeros((sh_h, W), dtype=bool)
        if pat_anc is not None:
            pa_alb = gnat._tile_sample_2d(pat_anc["albedo_lin"], sh_h, W, 1.0, 1.0)
            pa_lum = pa_alb.mean(axis=-1)
            anc_gold = np.where(in_med & (pa_lum > 0.24), np.clip((pa_lum - 0.20) / 0.35, 0.0, 1.0), 0.0).astype(np.float32)
            anc_cel = in_med & (pa_alb[..., 1] > pa_alb[..., 0] * 1.06) & (pa_lum <= 0.26)

        border_g = (u < 0.032) | (u > 0.968) | (v > 0.955) | med_ring
        emb = np.maximum(np.maximum(sp_g * (1.0 - in_med.astype(np.float32)), gk_g), np.maximum(anc_gold, border_g.astype(np.float32)))
        emb_h = np.maximum(sp_h, gk_h)

        alb = np.where(anc_cel[..., None], c_cel[None, None, :], alb)
        rgh = np.where(anc_cel, 0.22, rgh)

        g_col = c_gld[None, None, :] * (0.78 + 0.28 * emb_h[..., None]) + c_gld_hi[None, None, :] * (0.16 * puff[..., None])
        alb = alb * (1.0 - emb[..., None]) + g_col * emb[..., None]
        rgh = rgh * (1.0 - emb) + 0.20 * emb
        met = np.maximum(met, emb * 0.96)
        hgt = np.clip(hgt + 0.28 * emb * (0.5 + 0.5 * emb_h), 0.0, 1.0)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": q_ao, "normal_strength": 3.8}

    mp.custom_pbr_fn = _mantle_pbr

    return _compile_primarch_piece(
        gid=gid,
        label="Primarch's Concentric Gold-Spiral Quilted Sanctum Mantle",
        slot="back",
        parts=mantle_parts,
    )


# ===========================================================================================================
# 10. FULL M+F HERO BUILD, STRICT PIXEL & BONE AUDIT, AND MANIFEST MERGE
# ===========================================================================================================

def build_primarch_for_sex(s: str) -> List[Dict[str, Any]]:
    h_ent = _build_primarch_head(s)
    t_ent = _build_primarch_torso(s)
    g_ent = _build_primarch_gloves(s)
    l_ent = _build_primarch_legs(s)
    f_ent = _build_primarch_feet(s)
    b_ent = _build_primarch_back(s, t_ent)
    return [h_ent, t_ent, g_ent, l_ent, f_ent, b_ent]


def primarch_outfit_for_sex(s: str) -> Dict[str, Any]:
    return {
        "head":   f"etn_{s}_primarch_merit_makeup",
        "torso":  f"etn_{s}_primarch_sanctum_robes",
        "gloves": f"etn_{s}_primarch_lacquer_cuffs",
        "legs":   f"etn_{s}_primarch_silk_trousers",
        "feet":   f"etn_{s}_primarch_sanctum_boots",
        "back":   f"etn_{s}_primarch_scroll_mantle",
        "region": "sanctum",
        "type":   "important_npc",
        "hold":   {},
    }


def audit_primarch_glbs(items: Sequence[Dict[str, Any]]) -> None:
    """Hard verification gate on all 12 compiled Primarch GLBs:
      1. `TANGENT`, `TEXCOORD_1` (`UV2` bevels), `JOINTS_0`, `WEIGHTS_0`, and `3` PBR textures present.
      2. Strictly `0` vertices with `Head` bone weight > 0 on all non-`head` slots.
      3. Strictly `0` red/crimson/scarlet/maroon pixels in any Albedo texture (Canon Zero-Red Law!).
    """
    for it in items:
        glb_p = GODOT_CHAR_DIR / it["glb"]
        gsh_p = glb_p.with_suffix(".gshapes.bin")
        assert glb_p.exists() and gsh_p.exists(), f"Missing GLB or GSH1: {glb_p}"
        j, b = glbio.read_glb(glb_p.read_bytes())
        prim = j["meshes"][0]["primitives"][0]
        at = prim["attributes"]
        for req_at in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1", "JOINTS_0", "WEIGHTS_0"):
            assert req_at in at, f"{it['id']}: missing attribute {req_at}"
        assert len(j.get("images", [])) >= 3, f"{it['id']}: expected >=3 PBR textures (Albedo, ORM, Normal)"

        # Check Head bone weight == 0 on non-head slots
        if it["slot"] != "head":
            skin = j["skins"][0]
            jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in skin["joints"]]
            if "Head" in jnames:
                head_idx = jnames.index("Head")
                JJ = glbio.accessor(j, b, at["JOINTS_0"])
                WW = glbio.accessor(j, b, at["WEIGHTS_0"])
                bad_v = int(((JJ == head_idx) & (WW > 0)).any(axis=1).sum())
                assert bad_v == 0, f"{it['id']} ({it['slot']}): found {bad_v} vertices with non-zero Head weight!"

        # Check Zero-Red pixel law on Albedo image (index 0)
        im0 = j["images"][0]
        bv0 = j["bufferViews"][im0["bufferView"]]
        raw0 = bytes(b[bv0.get("byteOffset", 0):bv0.get("byteOffset", 0) + bv0["byteLength"]])
        rgb = np.asarray(Image.open(io.BytesIO(raw0)).convert("RGB"), dtype=np.float32) / 255.0
        r_c, g_c, b_c = rgb[..., 0], rgb[..., 1], rgb[..., 2]
        # True red/crimson/maroon has high R and suppressed G (`R > 0.26` and `R > 2.35 * max(G, 0.02)`),
        # whereas 24k gold / bronze always has rich green (`R / G ~ 1.15..1.65`)!
        red_px = int(((r_c > 0.26) & (r_c > 2.35 * np.maximum(g_c, 0.02)) & (r_c > 1.85 * np.maximum(b_c, 0.02))).sum())
        assert red_px == 0, f"{it['id']}: Canon Zero-Red violation! Found {red_px} red pixels in albedo!"


def compile_and_merge_eternian_primarch(
    existing_male_items: Optional[List[Dict[str, Any]]] = None,
    existing_female_items: Optional[List[Dict[str, Any]]] = None,
    existing_people: Optional[Dict[str, Any]] = None,
    t0_override: Optional[float] = None,
) -> Path:
    """Compile all 12 `etn_{m,f}_primarch_*` hero pieces and update `out/eternian_manifest.json`
    non-destructively while keeping `etn_rounded_tate_citadel_guard` and all 25 core tiers intact!
    """
    t0 = t0_override if t0_override is not None else time.perf_counter()

    with lib.cultural_motif_scope(PRIMARCH_HEX, PRIMARCH_PATTERNS), primarch_pbr_hook():
        set_body("mpfb_male")
        prim_m = build_primarch_for_sex("m")
        set_body("mpfb_female")
        prim_f = build_primarch_for_sex("f")

    audit_primarch_glbs(prim_m + prim_f)

    manifest_p = gnat.OUT_MANIFEST_DIR / "eternian_manifest.json"
    if existing_people is None or existing_male_items is None or existing_female_items is None:
        assert manifest_p.exists(), f"Expected existing {manifest_p} to preserve etn_rounded_tate_citadel_guard!"
        prev_doc = json.loads(manifest_p.read_text(encoding="utf-8"))
        base_people = copy.deepcopy(prev_doc["people"])
        prev_m = [it for it in prev_doc.get("male_items", []) if not str(it["id"]).startswith("etn_m_primarch_")]
        prev_f = [it for it in prev_doc.get("female_items", []) if not str(it["id"]).startswith("etn_f_primarch_")]
    else:
        base_people = copy.deepcopy(existing_people)
        prev_m = [it for it in existing_male_items if not str(it["id"]).startswith("etn_m_primarch_")]
        prev_f = [it for it in existing_female_items if not str(it["id"]).startswith("etn_f_primarch_")]

    # Preserve all positive crowd tiers (`sum == 1.000000`) and place `["eternian_primarch", 0.0]` STRICTLY LAST!
    tiers_clean = [[str(tid), float(w)] for tid, w in base_people["tiers"] if str(tid) != "eternian_primarch"]
    pos_tiers = [tw for tw in tiers_clean if tw[1] > 0.0]
    zero_tiers = [tw for tw in tiers_clean if tw[1] == 0.0]
    pos_sum = round(sum(tw[1] for tw in pos_tiers), 6)
    assert abs(pos_sum - 1.0) < 1e-6, f"eternian positive tier shares sum to {pos_sum} != 1.000000"
    assert any(tw[0] == "etn_rounded_tate_citadel_guard" for tw in pos_tiers), "Missing etn_rounded_tate_citadel_guard!"

    base_people["tiers"] = pos_tiers + zero_tiers + [["eternian_primarch", 0.0]]
    base_people.setdefault("tier_labels", {})["eternian_primarch"] = "The Primarch · Supreme Human Voice of the Sanctum"
    base_people["outfits"]["male"]["eternian_primarch"] = primarch_outfit_for_sex("m")
    base_people["outfits"]["female"]["eternian_primarch"] = primarch_outfit_for_sex("f")
    base_people["godot_native"] = True

    merged_m = prev_m + prim_m
    merged_f = prev_f + prim_f

    assert base_people["tiers"][-1] == ["eternian_primarch", 0.0], "eternian_primarch 0.0 hero tier must be strictly LAST!"
    lib.verify_props_and_outfits("eternian", base_people, merged_m, merged_f, ["msh_eternian_rounded_top_tate"])

    prev_props = prev_doc.get("props", []) if "prev_doc" in locals() else []
    return gnat.write_culture_manifest(
        "eternian",
        base_people,
        merged_m,
        merged_f,
        prev_props,
        time.perf_counter() - t0,
        manifest_stem="eternian",
    )


if __name__ == "__main__":
    compile_and_merge_eternian_primarch()
