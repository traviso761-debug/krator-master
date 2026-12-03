"""Godot-Native Wheel Cyberliches 4-Arm *Unleft* Wardrobe Kit (`cyberliches_native.py`).

Builds the complete 100% Godot-native v2 `cyberliches` (`Wheel` `405,886`) cultural kit directly into
`godot/data/characters/`:
  - **8 symmetric M+F crowd tiers (`Decimal("1.00")` exact sum) + 1 sovereign `0.0`-share hero tier (`hero_arch_director_of_wheel`, strictly last) = 9 tiers x 6 slots = `108` rigged 1K PBR + `UV2` beveled garments**
    (`54` `mpfb_male` `whl_m_*` + `54` `mpfb_female` `whl_f_*`)
  - **Intact 4-Arm *Unleft* Rigging**:
    * People entry equips `"mods": ["mod_arms_cyber_up", "mod_arms_cyber"]` (`4` bronze cybernetic arms: upper replacement pair + lower rib-mounted pair, `KChar.arms == 4`).
    * Every `torso` piece compiles with `arms=4`, `mods.add_joints(...)`, `ent["arms"] = 4`, sleeveless upper & lower arm clearances, and sculpted lateral 4-arm neural-busbar rib-socket bezels!
  - **Canonical `Wheel` Visual Identity**:
    * Smooth white porcelain death-masks (`ceramic.mask.porcelain`), cryo-biogel manifolds (`armor.biogel.vat`), MLI gold/slate voidsuits (`cloth.voidsuit.mlis`), Ancient hex-weave (`armor.ancient.hex_weave`), and un-mirrored pre-Cataclysm English technical block stencils (`MEM-STK 01`, `HV-BUS 405`, `CRYO-SYS 3`, `ORB-TEL 04`, `ISO-DIELEC`, `PHYL-ARC 6`, `SPINDLE-07`, `PRIME-DIR`, `WHEEL-00`).
  - Zero files touched in `core/charactermodels/`.

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/cyberliches_native.py
"""
from __future__ import annotations

from contextlib import contextmanager
from decimal import Decimal
import gc
import json
import math
import os
import struct
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image, ImageDraw
from scipy.spatial import cKDTree

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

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

import compiler as _compiler
from compiler import (
    compile_godot_garment,
    register_palette,
    srgb_hex_to_lin,
    write_culture_manifest,
)
import glbio
import mods
from garments import core
from garments import paint as paint_mod
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame
from garments.paint import P, B, PN
from garments.types.torso import torso_tube, stand_collar, collar_disc, band
from garments.types.limbs import sleeve, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import head_landmarks_exact, horn
from garments.types.accoutrements import blob, tube as _acc_tube, rosette
from garments.types import plate_forge as pf


BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# 1. WHEEL CYBERLICHES (`cyberliches`) PALETTE, PATTERNS & PRE-CATACLYSM ENGLISH TECHNICAL STENCILS
# ===========================================================================================================
WHL_PALETTE_HEX: Dict[str, str] = {
    "whl_porcelain":     "#eceae3",
    "whl_porcelain_sh":  "#c8c5bc",
    "whl_void_slate":    "#1c2128",
    "whl_void_deep":     "#111419",
    "whl_hex_graphite":  "#2a313b",
    "whl_hex_silver":    "#8b95a2",
    "whl_brushed_steel": "#78828e",
    "whl_dark_steel":    "#373e47",
    "whl_solar_gold":    "#dfb14b",
    "whl_antique_gold":  "#a87c28",
    "whl_conduit_brass": "#b98c3e",
    "whl_mli_foil":      "#d29c38",
    "whl_cryo_teal":     "#1e444d",
    "whl_biogel_vat":    "#2a7c68",
    "whl_biogel_glow":   "#4cf2b8",
    "whl_cyan_glow":     "#54e8ff",
    "whl_amber_glow":    "#ffba38",
    "whl_elastomer":     "#262b31",
    "whl_oxide_violet":  "#2d243b",
    "whl_lead_grey":     "#4a5058",
}

WHL_PATTERNS: Dict[str, str] = {
    "whl_glyph_a":    "ancients/glyph-band",
    "whl_glyph_b":    "ancients/glyph-band-b",
    "whl_baroque":    "ancient/baroque-scroll",
    "whl_hex_grille": "pylon/hex-grille",
    "whl_bezel_trim": "pylon/tombstone-bezel-trim",
}
_WHL_MOTIF_CACHE: Dict[str, np.ndarray] = {}

# Pre-Cataclysm English technical block glyphs (permitted for `Wheel` *Unleft* by In-World Script Law §2.5)
_GLYPH_3X5: Dict[str, Tuple[int, ...]] = {
    "A": (0b010, 0b101, 0b111, 0b101, 0b101),
    "B": (0b110, 0b101, 0b110, 0b101, 0b110),
    "C": (0b011, 0b100, 0b100, 0b100, 0b011),
    "D": (0b110, 0b101, 0b101, 0b101, 0b110),
    "E": (0b111, 0b100, 0b110, 0b100, 0b111),
    "F": (0b111, 0b100, 0b110, 0b100, 0b100),
    "G": (0b011, 0b100, 0b101, 0b101, 0b011),
    "H": (0b101, 0b101, 0b111, 0b101, 0b101),
    "I": (0b111, 0b010, 0b010, 0b010, 0b111),
    "K": (0b101, 0b101, 0b110, 0b101, 0b101),
    "L": (0b100, 0b100, 0b100, 0b100, 0b111),
    "M": (0b101, 0b111, 0b111, 0b101, 0b101),
    "N": (0b101, 0b111, 0b111, 0b101, 0b101),
    "O": (0b010, 0b101, 0b101, 0b101, 0b010),
    "P": (0b110, 0b101, 0b110, 0b100, 0b100),
    "R": (0b110, 0b101, 0b110, 0b101, 0b101),
    "S": (0b011, 0b100, 0b010, 0b001, 0b110),
    "T": (0b111, 0b010, 0b010, 0b010, 0b010),
    "U": (0b101, 0b101, 0b101, 0b101, 0b010),
    "V": (0b101, 0b101, 0b101, 0b101, 0b010),
    "W": (0b101, 0b101, 0b111, 0b111, 0b101),
    "Y": (0b101, 0b101, 0b010, 0b010, 0b010),
    "0": (0b111, 0b101, 0b101, 0b101, 0b111),
    "1": (0b010, 0b110, 0b010, 0b010, 0b111),
    "2": (0b110, 0b001, 0b010, 0b100, 0b111),
    "3": (0b110, 0b001, 0b010, 0b001, 0b110),
    "4": (0b101, 0b101, 0b111, 0b001, 0b001),
    "5": (0b111, 0b100, 0b110, 0b001, 0b110),
    "6": (0b011, 0b100, 0b110, 0b101, 0b010),
    "7": (0b111, 0b001, 0b010, 0b010, 0b010),
    "8": (0b010, 0b101, 0b010, 0b101, 0b010),
    "9": (0b111, 0b101, 0b111, 0b001, 0b110),
    "-": (0b000, 0b000, 0b111, 0b000, 0b000),
    " ": (0b000, 0b000, 0b000, 0b000, 0b000),
}


def _render_wheel_tech_stencil(sh_h: int, W: int, label: str, u_center: float = 0.50, mirror_u: bool = True) -> np.ndarray:
    """Render an un-mirrored pre-Cataclysm `Wheel` English technical stencil + registration bars into `(sh_h, W)`."""
    H_draw = max(20, int(sh_h))
    im = Image.new("L", (W, H_draw), 0)
    dr = ImageDraw.Draw(im)
    bw = max(72, int(W * 0.22))
    bh = max(14, int(H_draw * 0.24))
    x0 = int(u_center * W - bw * 0.5)
    y0 = int(H_draw * 0.52)
    cell = max(2, min(bw // max(1, len(label) * 4), bh // 7))
    tot_w = len(label) * 4 * cell
    sx = x0 + (bw - tot_w) // 2
    sy = y0 + max(2, (bh - 5 * cell) // 2)
    dr.rectangle([sx - 3 * cell, sy - 2 * cell, sx + tot_w + 2 * cell, sy - cell - 1], fill=195)
    dr.rectangle([sx - 3 * cell, sy + 6 * cell, sx + tot_w + 2 * cell, sy + 7 * cell - 1], fill=195)
    for ci, ch in enumerate(label.upper()):
        rows = _GLYPH_3X5.get(ch)
        if not rows:
            continue
        gx = sx + ci * 4 * cell
        for ry, bits in enumerate(rows):
            for rx in range(3):
                if (bits >> (2 - rx)) & 1:
                    dr.rectangle([gx + rx * cell, sy + ry * cell, gx + (rx + 1) * cell - 1, sy + (ry + 1) * cell - 1], fill=245)
    arr = np.asarray(im, dtype=np.float32) / 255.0
    if mirror_u:
        c_px = int(round(u_center * W))
        hw = min(c_px, W - c_px, bw // 2 + 6 * cell)
        if hw > 4:
            arr[:, c_px - hw:c_px + hw] = arr[:, c_px - hw:c_px + hw][:, ::-1]
    if arr.shape[0] != sh_h:
        iy = np.linspace(0, arr.shape[0] - 1, sh_h).round().astype(int)
        arr = arr[iy]
    return arr


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 512:
        return rp
    return None


def verify_whl_patterns() -> None:
    for k, rel in WHL_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None or rp.stat().st_size < 2048:
            raise FileNotFoundError(f"Missing/unpulled Wheel pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_whl_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.28) -> np.ndarray:
    if key not in _WHL_MOTIF_CACHE:
        rel = WHL_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _WHL_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _WHL_MOTIF_CACHE[key]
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
def whl_motif_scope():
    verify_whl_patterns()
    register_palette(WHL_PALETTE_HEX)
    orig_motif = paint_mod.motif
    orig_synth = _compiler.synthesize_godot_native_pbr_atlas

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in WHL_PATTERNS:
            return _sample_whl_motif(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    def _wrapped_synth(parts, lens, share, base_albedo_lin, ao_3d_512=None, culture=""):
        alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta = orig_synth(
            parts, lens, share, base_albedo_lin, ao_3d_512=ao_3d_512, culture=culture
        )
        H = W = _compiler.TEX_NATIVE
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
            st_spec = getattr(p, "whl_stencil", None)
            if st_spec is not None and sh_h >= 12:
                touched = True
                lbl, hx_col, u_ctr, mir_u = st_spec
                mask = _render_wheel_tech_stencil(sh_h, W, lbl, u_center=float(u_ctr), mirror_u=bool(mir_u))
                col_lin = np.asarray(srgb_hex_to_lin(hx_col), dtype=np.float32)
                m3 = (mask * 0.88)[..., None]
                alb[y0:y0 + sh_h] = np.clip(alb[y0:y0 + sh_h] * (1.0 - m3) + col_lin[None, None, :] * m3, 0.0, 1.0)
                rgh_1k[y0:y0 + sh_h] = np.where(mask > 0.25, 0.52, rgh_1k[y0:y0 + sh_h])
                met_1k[y0:y0 + sh_h] = np.where(mask > 0.25, 0.12, met_1k[y0:y0 + sh_h])
                st_nrm = _compiler._sobel_height_to_normal(mask * 0.32, strength=2.1)
                nrm_xyz[y0:y0 + sh_h] = _compiler._blend_rnm(nrm_xyz[y0:y0 + sh_h], st_nrm, 0.50)
            y0 = min(H - 1, y0 + sh_h)

        if touched:
            ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
            rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
            met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
            orm_rgb = np.dstack([np.clip(ao_512, 0.0, 1.0), np.clip(rgh_512, 0.06, 1.0), np.clip(met_512, 0.0, 1.0)])
            nrm_rgb01 = np.clip(nrm_xyz * 0.5 + 0.5, 0.0, 1.0)
            mip_lo, mip_hi = _compiler._compute_normal_mip_variance(nrm_xyz)
            meta["mip_var_lo"] = mip_lo
            meta["mip_var_hi"] = mip_hi

        return alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta

    paint_mod.motif = _wrapped
    _compiler.synthesize_godot_native_pbr_atlas = _wrapped_synth
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        _compiler.synthesize_godot_native_pbr_atlas = orig_synth


# ===========================================================================================================
# 2. GEOMETRY, HEAD-WEIGHT SANITIZER, 4-ARM BUSBAR SOCKETS & LAYER-AUDIT SAFE HELPERS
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


def _tag_stencil(part: Part, label: str, hex_col: str, u_center: float = 0.50, mirror_u: bool = True) -> Part:
    part.whl_stencil = (label, hex_col, u_center, mirror_u)
    return part


def clamp_non_head_parts_z(parts: Sequence[Part], slot: str) -> None:
    """Keep all non-`head` vertices (`torso`, `gloves`, `legs`, `feet`) safely below `core.TOP - 0.011` medially."""
    if slot in ("head", "back"):
        return
    z_cap = float(core.TOP) - 0.011
    for pt in parts:
        if pt is None or getattr(pt, "P", None) is None:
            continue
        rj = getattr(pt, "rigid_joint", None)
        x_thr = 0.105 if rj in ("LeftShoulder", "RightShoulder", "LeftArm", "RightArm") else 0.115
        med = np.abs(pt.P[..., 0]) <= x_thr
        pt.P[..., 2] = np.where(med & (pt.P[..., 2] > z_cap), z_cap, pt.P[..., 2])


def strip_non_head_bone_weights(glb_path: Path, slot: str) -> None:
    """Transfer any residual `Head` / `Head*` / `face_*` skin weights on non-`head` slots cleanly onto `Spine2`."""
    if slot == "head" or not glb_path.exists():
        return
    j, b = glbio.read_glb(glb_path.read_bytes())
    if not j.get("skins"):
        return
    skin = j["skins"][0]
    jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in skin["joints"]]
    if "Spine2" not in jnames:
        return
    sp2_idx = jnames.index("Spine2")
    bad_indices = [
        idx for idx, nm in enumerate(jnames)
        if nm == "Head" or nm.startswith("Head") or nm.startswith("face_")
    ]
    if not bad_indices:
        return

    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    JJ = glbio.accessor(j, b, at["JOINTS_0"]).copy()
    w_acc = j["accessors"][at["WEIGHTS_0"]]
    WW_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).copy()

    has_bad = np.isin(JJ, bad_indices) & (WW_raw > 0)
    if not has_bad.any():
        return

    bad_set = set(bad_indices)
    is_u8 = (w_acc.get("componentType") == 5121)
    WW = WW_raw.astype(np.float32) / (255.0 if is_u8 else 1.0)
    for r_i in np.nonzero(has_bad.any(axis=1))[0]:
        add_sp2 = 0.0
        for c_i in range(4):
            if int(JJ[r_i, c_i]) in bad_set and WW[r_i, c_i] > 0.0:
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
    j_dt = np.uint16 if j["accessors"][at["JOINTS_0"]]["componentType"] == 5123 else np.uint8
    blobs[j_bv] = np.ascontiguousarray(JJ.astype(j_dt)).tobytes()
    w_bv = w_acc["bufferView"]
    if is_u8:
        W_i = np.clip(np.rint(WW * 255.0), 0, 255).astype(np.int32)
        diff_w = 255 - W_i.sum(axis=1)
        max_c = np.argmax(W_i, axis=1)
        W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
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


def _fourarm_busbar_sockets(gid: str, rim_paint: Any, host_parts: Any, radius: float = 0.035) -> List[Part]:
    """Sculpted lateral ribcage neural-busbar socket bezels (`z ~ WAIST + 0.11`) framing `mod_arms_cyber` lower-arm mounts!"""
    surf = _dense_surface_pts(host_parts)
    z_sock = float(core.WAIST) + 0.112
    out: List[Part] = []
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        x_lat = sgn * 0.132
        y_lat = -0.012
        if surf is not None and len(surf):
            m = (np.sign(surf[:, 0]) == sgn) & (np.abs(surf[:, 2] - z_sock) <= 0.025) & (np.abs(surf[:, 1] - y_lat) <= 0.038)
            if m.any():
                x_lat = sgn * (float(np.percentile(np.abs(surf[m, 0]), 92)) + 0.003)
        n_out = np.array([sgn, -0.18, 0.0], dtype=np.float64)
        n_out /= np.linalg.norm(n_out)
        pt = rosette(
            f"{gid}_arm2_bus_{tag}",
            np.array([x_lat, y_lat, z_sock], dtype=np.float64),
            n_out, np.array([0.0, 0.0, 1.0]),
            float(radius), rim_paint, n=14, thick=0.009, rigid_joint="Spine2",
        )
        pt.role = "band"
        pt.no_conform = True
        out.append(pt)
    return out


def _proud_gorget(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.088, scallop: float = 0.0, clearance: float = 0.0098) -> Part:
    """Clavicle-safe `role='band'` collar/gorget clamped below `core.TOP - 0.011` and medial to `|LeftArm.x| - 0.008`."""
    sh = collar_disc(name, min(float(width), 0.118), paint, drop=min(float(drop), 0.098),
                     rows=9, n=52, scallop=scallop, ease=0.022)
    R_s, C_s = sh.P.shape[:2]
    x_acromion = abs(float(J("LeftArm")[0])) - 0.008
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.090 + (x_acromion - 0.090) * (u_r ** 0.75)
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            if abs(px) > x_cap:
                sh.P[r_i, c_i, 0] = math.copysign(x_cap, px)
                c2_cl = spine_at(min(pz, core.TOP))[:2]
                if abs(py - float(c2_cl[1])) <= 0.065 and pz >= core.SHOULDER - 0.035:
                    ro = np.array([sh.P[r_i, c_i, 0], py, core.TOP + 0.12])
                    hd = first_hit(ro, np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                    if hd is not None:
                        sh.P[r_i, c_i, 2] = min(core.TOP - 0.012, (core.TOP + 0.12 - float(hd)) + 0.020)

    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.035]
        tree = cKDTree(surf)
        for r_i in range(R_s):
            clr = clearance + 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            for c_i in range(C_s):
                px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
                c2 = spine_at(min(pz, core.TOP))[:2]
                c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.024)], dtype=np.float64)
                v_out = sh.P[r_i, c_i] - c_ref
                L_out = float(np.linalg.norm(v_out))
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = tree.query(sh.P[r_i, c_i], k=min(48, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.11]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.38)
                        if ok.any():
                            req_L = float((nb_v[ok] @ u_out).max()) + clr
                            if req_L > L_out:
                                sh.P[r_i, c_i] = c_ref + u_out * req_L
        sh.no_conform = True
    sh.P[..., 2] = np.minimum(sh.P[..., 2], core.TOP - 0.012)
    sh.role = "band"
    return sh


def _proud_sash(name: str, paint: Any, host_parts: Any, flip_side: bool = False, width: float = 0.054, clearance: float = 0.0098) -> Part:
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.010, width, 0.030, paint, high=math.pi * 0.45, rows=7, n=64)
    if flip_side:
        s.P[..., 0] *= -1.0
        s.P = s.P[:, ::-1, :]
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.035]
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        for r_i in range(R_s):
            clr = clearance + 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            for c_i in range(C_s):
                px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
                x_lim = (1.0 - u_sh) * 0.142 + u_sh * 0.100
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
    s.P[..., 2] = np.minimum(s.P[..., 2], core.TOP - 0.012)
    s.role = "band"
    return s


def _proud_belt(name: str, z_bot: float, z_top: float, paint: Any, host_parts: Any, clearance: float = 0.0094) -> Part:
    z0, z1 = max(float(z_bot), float(z_top)), min(float(z_bot), float(z_top))
    b_pt = torso_tube(name, z0, z1, 0.034, paint, n=52, rows=7, hull_from=z0, role="band")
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
                dx = float(b_pt.P[r_i, c_i, 0] - c2[0])
                dy = float(b_pt.P[r_i, c_i, 1] - c2[1])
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


def _centerline_disc(name: str, z_pos: float, radius: float, paint: Any, host_parts: Any, x_off: float = 0.0, thick: float = 0.012) -> Part:
    surf = _dense_surface_pts(host_parts)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    tx = float(c2[0]) + float(x_off)
    y_front = -0.140
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0] - tx) <= 0.018) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.022) & (surf[:, 1] < -0.03)
        if not m.any():
            m = (np.abs(surf[:, 0] - tx) <= 0.030) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.030) & (surf[:, 1] < -0.03)
        if m.any():
            y_front = float(np.percentile(surf[m, 1], 8))
    n_out = np.array([float(x_off) * 1.6, -1.0, 0.0], dtype=np.float64)
    n_out /= np.linalg.norm(n_out)
    side_v = np.cross(np.array([0.0, 0.0, 1.0]), n_out)
    side_v /= np.linalg.norm(side_v)
    p_ctr = np.array([tx, y_front - 0.0035, float(z_pos)], dtype=np.float64)
    pt = rosette(name, p_ctr, n_out, side_v, float(radius), paint, n=16, thick=thick)
    pt.role = "band"
    pt.no_conform = True
    return pt


def _high_cyber_epaulettes(gid: str, paint: Any, host_parts: Any, lift: float = 0.024, span_x: float = 0.075) -> List[Part]:
    """High-arched shoulder capacitor epaulettes leaving `mod_arms_cyber_up` & `mod_arms_cyber` 100% open."""
    surf = _dense_surface_pts(host_parts)
    out = []
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        sh_j = J(("Right" if sgn < 0 else "Left") + "Arm")
        x_in = sgn * max(0.112, abs(float(sh_j[0])) - 0.056)
        x_out = sgn * (abs(float(sh_j[0])) + float(span_x) * 0.42)
        z_anchor = float(sh_j[2]) + 0.018
        if surf is not None and len(surf):
            m = (np.abs(surf[:, 0] - x_in) <= 0.024) & (np.abs(surf[:, 1]) <= 0.055) & (surf[:, 2] >= core.SHOULDER - 0.03)
            if m.any():
                z_anchor = min(core.TOP - 0.014, float(surf[m, 2].max()) - 0.002)
        R_p, C_p = 6, 9
        Q = np.zeros((R_p, C_p, 3), dtype=np.float64)
        xs = np.linspace(x_in, x_out, R_p)
        ys = np.linspace(-0.058, 0.058, C_p)
        for ri, xv in enumerate(xs):
            u = ri / float(R_p - 1)
            arch_z = z_anchor + float(lift) * math.sin(math.pi * (0.18 + 0.72 * u)) - 0.012 * u
            for cj, yv in enumerate(ys):
                vy = yv / 0.058
                Q[ri, cj] = [xv, yv * (1.0 - 0.16 * u), arch_z - 0.016 * (vy * vy)]
        ep = pf.solidify_plate_grid(
            f"{gid}_epaulette_{tag}", Q, paint,
            ref_origin=np.array([0.5 * (x_in + x_out), 0.0, z_anchor - 0.08]),
            thick=0.0042, rim_lip=0.0018, role="band", no_conform=True,
        )
        out.append(ep)
    return out


def _whl_cyber_talon_gloves(
    gid: str,
    cuff_paint: Any,
    hand_paint: Any,
    talon_paint: Any,
    conduit_paint: Optional[Any] = None,
    f0: float = 0.50,
) -> List[Part]:
    raw = list(full_gloves(gid, cuff_paint, hand_paint, finger_paint=talon_paint, f0=f0, ease=0.0155))
    pts: List[Part] = []
    for pt in raw:
        nm = getattr(pt, "name", "")
        if "_cuff_" in nm:
            side = L if nm.endswith("_L") else R
            s_tag = side[0]
            c28 = sleeve(nm, side, cuff_paint, f0=f0, f1=1.00, ease=0.0155, flare=0.004, rows=9, n=28)
            c28.role = "cuff"
            c28.side = s_tag
            R_c = c28.P.shape[0]
            for r_i in range(R_c):
                ctr = c28.P[r_i].mean(axis=0)
                d = c28.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                if r_i == R_c - 1:
                    c28.P[r_i] = ctr + d * 0.58
                elif r_i == R_c - 2:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0038) / np.maximum(nrm, 1e-6))
                elif r_i == 0:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0080) / np.maximum(nrm, 1e-6))
                else:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0072) / np.maximum(nrm, 1e-6))
            pts.append(c28)
            if conduit_paint is not None:
                rail_pts = []
                for r_k in (1, 3, 5, 7):
                    row_v = c28.P[min(r_k, R_c - 2)]
                    idx_top = int(np.argmax(row_v[:, 2] - 0.35 * np.abs(row_v[:, 1])))
                    ctr_k = row_v.mean(axis=0)
                    v_top = row_v[idx_top] - ctr_k
                    v_top /= max(float(np.linalg.norm(v_top)), 1e-6)
                    rail_pts.append(row_v[idx_top] + v_top * 0.0035)
                rail = tube(f"{gid}_conduit_{s_tag}", rail_pts, [0.0065, 0.0055], conduit_paint, n=8,
                            rigid_joint=("Left" if side == L else "Right") + "ForeArm")
                rail.role = "cuff"
                rail.side = s_tag
                pts.append(rail)
        elif "_palm_" in nm:
            for r_i in (0, 1, 2):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + 0.0042) / np.maximum(nrm, 1e-6))
            pts.append(pt)
        elif "_finger_" in nm:
            Rf = pt.P.shape[0]
            if Rf >= 4:
                c_pen = pt.P[-2].mean(axis=0)
                c_tip = pt.P[-1].mean(axis=0)
                d_ext = c_tip - c_pen
                d_ext /= max(float(np.linalg.norm(d_ext)), 1e-6)
                pt.P[-2] = c_pen + (pt.P[-2] - c_pen) * 0.62
                pt.P[-1] = c_tip + d_ext * 0.009 + (pt.P[-1] - c_tip) * 0.18
            pts.append(pt)
        else:
            pts.append(pt)
    return pts


def _whl_trousers(gid: str, paint: Any, ease: float = 0.012, ease_end: float = 0.0078, bag: float = 0.005) -> List[Part]:
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=core.ANKLE + 0.026, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _whl_boots(gid: str, sole_paint: Any, shaft_paint: Any, cuff_paint: Any = None, top: float = 0.36) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=0.0092, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], -0.0015)
    return bt


def _spherical_skull_dome(
    name: str,
    paint: Any,
    f_brow: float = 0.65,
    f_low: float = -0.09,
    ease: float = 0.0175,
    crown_lift: float = 0.0180,
    bulge: float = 0.0,
    rows: int = 16,
    n: int = 40,
) -> Part:
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.10, 0.64)
    ease_use = max(float(ease), 0.0165)
    z_skull_apex = float(core.CO[:, 2].max())
    z_cap_max = z_skull_apex + min(float(crown_lift), 0.0200)

    c_sph = a + (b - a) * 0.54
    h_top = first_hit(c_sph, up)
    r_top = (float(h_top) if (h_top is not None and 0.05 < h_top < 0.18) else 0.112) + min(float(crown_lift), 0.0185)
    apex = c_sph + up * r_top
    if float(apex[2]) > z_cap_max:
        apex[2] = z_cap_max

    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]

    f_rim = np.full(n, float(f_low), dtype=np.float64)
    half_span = 0.54 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = float(f_low) + (f_brow_use - float(f_low)) * (w ** 0.78)

    rim_pts = np.zeros((n, 3), dtype=np.float64)
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        he = first_hit(c_sph, d)
        r_eq[j] = (float(he) if (he is not None and 0.045 < he < 0.155) else 0.096) + ease_use
        f0 = float(f_rim[j])
        c_ray0 = a + (b - a) * max(f0, 0.18)
        h0 = first_hit(c_ray0, d)
        r0 = (float(h0) if (h0 is not None and 0.040 < h0 < 0.155) else (r_eq[j] - ease_use)) + ease_use
        rim_pts[j] = (a + (b - a) * f0) + d * r0

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    Q[0] = rim_pts
    for j, d in enumerate(ds):
        v0 = rim_pts[j] - c_sph
        z0_rel = float(np.dot(v0, up))
        r0_hor = float(np.dot(v0, d))
        phi0 = math.atan2(z0_rel, max(r0_hor, 1e-4))
        phi_top = 0.5 * math.pi - 0.035
        for i in range(1, rows):
            u = i / float(rows - 1)
            phi = phi0 + (phi_top - phi0) * u
            lat_swell = float(bulge) * (math.sin(math.pi * min(1.0, max(0.0, (u - 0.12) / 0.76))) ** 0.90) * math.cos(max(0.0, phi))
            if phi < 0.04:
                z_cur = float(c_sph[2]) + math.tan(phi) * r_eq[j] if phi > -0.65 else (float(rim_pts[j, 2]) + (float(c_sph[2]) - float(rim_pts[j, 2])) * (u / 0.45))
                z_cur = max(float(rim_pts[j, 2]), min(float(c_sph[2]) + 0.008, z_cur))
                f_eqv = (z_cur - float(a[2])) / max(float(b[2] - a[2]), 0.16)
                c_ray = a + (b - a) * max(f_eqv, 0.18)
                hh = first_hit(c_ray, d)
                rr = (float(hh) if (hh is not None and 0.040 < hh < 0.155) else (r_eq[j] - ease_use)) + ease_use + lat_swell
                pt = np.array([float(c_sph[0]), float(c_sph[1]), z_cur]) + d * rr
            else:
                u_sph = d * math.cos(phi) + up * math.sin(phi)
                u_sph /= max(float(np.linalg.norm(u_sph)), 1e-9)
                hs = first_hit(c_sph, u_sph)
                rs_base = float(hs) if (hs is not None and 0.045 < hs < 0.165) else (r_eq[j] - ease_use)
                s_top = math.sin(phi) ** 2
                clr_s = (1.0 - s_top) * ease_use + s_top * min(float(crown_lift), 0.0185)
                pt = c_sph + u_sph * (rs_base + clr_s) + d * lat_swell
            if float(pt[2]) > z_cap_max:
                pt[2] = z_cap_max
            Q[i, j] = pt

    Q[-1] = apex + (Q[-1] - apex) * 0.05
    Q[-1, :, 2] = np.minimum(Q[-1, :, 2], z_cap_max)
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")


def _porcelain_lich_mask(
    name: str,
    paint: Any,
    f_top: float = 0.68,
    f_bot: float = -0.08,
    span_pi: float = 0.52,
    clearance: float = 0.0195,
) -> Tuple[Part, np.ndarray]:
    """Smooth white porcelain technocrat death-mask (`>= +19.5 mm` nose clearance + solidified 3D bevel rim)."""
    a, b, up, bk, left = head_frame()
    a = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    b = np.array([0.0, float(b[1]), float(b[2])], dtype=np.float64)
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    R_v, C_v = 13, 25
    Q = np.zeros((R_v, C_v, 3), dtype=np.float64)
    az_vals = np.linspace(-span_pi * math.pi, span_pi * math.pi, C_v)
    for ri in range(R_v):
        vf = ri / float(R_v - 1)
        f_cur = f_top * (1.0 - vf) + f_bot * vf
        c_ax = a + up * (f_cur * h_span)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            h_hit = (0.30 - float(t_in)) if t_in is not None else None
            r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.190) else 0.112
            u_mid = max(0.0, math.cos(az)) ** 2.2
            brow_ridge = 0.0065 * math.exp(-(((vf - 0.18) / 0.08) ** 2)) * u_mid
            nasal_keel = 0.0095 * math.exp(-(((vf - 0.45) / 0.16) ** 2)) * (max(0.0, math.cos(az)) ** 5.0)
            cheek_facet = 0.0040 * math.exp(-(((vf - 0.52) / 0.14) ** 2)) * math.exp(-(((abs(az) - 0.42) / 0.18) ** 2))
            Q[ri, cj] = c_ax + d_r * (r_skin + clearance + brow_ridge + nasal_keel + cheek_facet)
    hc = a + up * (0.50 * h_span)
    sol = pf.solidify_plate_grid(name, Q, paint, ref_origin=hc, thick=0.0042, rim_lip=0.0018, rigid_joint="Head")
    return sol, Q


def _mask_optic_nodes(gid: str, mask_Q: np.ndarray, optic_paint: Any, third_eye: bool = False) -> List[Part]:
    _, _, up, bk, _ = head_frame()
    fwd = -bk
    pts_flat = mask_Q.reshape(-1, 3)
    out = []
    z_eye = float(mask_Q[4, mask_Q.shape[1] // 2, 2])
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        target = np.array([sgn * 0.032, float(mask_Q[4, mask_Q.shape[1] // 2, 1]), z_eye])
        p_surf = pts_flat[int(np.argmin(np.linalg.norm(pts_flat - target, axis=1)))]
        lens = rosette(f"{gid}_optic_{tag}", p_surf + fwd * 0.002, fwd, up, 0.013, optic_paint, n=12, thick=0.008, rigid_joint="Head")
        out.append(lens)
    if third_eye:
        p_brow = mask_Q[2, mask_Q.shape[1] // 2]
        out.append(rosette(f"{gid}_optic_brow", p_brow + fwd * 0.002, fwd, up, 0.011, optic_paint, n=12, thick=0.008, rigid_joint="Head"))
    return out


def _dorsal_pad(
    gid: str,
    pad_paint: Any,
    size: Tuple[float, float, float] = (0.19, 0.042, 0.23),
    host_torso: Any = None,
) -> Tuple[List[Part], np.ndarray]:
    zc = core.CHEST - 0.012
    hw = 0.5 * float(size[0])
    hh = 0.5 * float(size[2])

    sc_m = (
        (core.CO[:, 1] > 0.03)
        & (np.abs(core.CO[:, 0]) <= hw + 0.025)
        & (core.CO[:, 2] >= zc - hh - 0.045)
        & (core.CO[:, 2] <= zc + hh + 0.055)
    )
    y_bare_p95 = float(np.percentile(core.CO[sc_m, 1], 95)) if sc_m.any() else 0.115
    y_mount = y_bare_p95 + 0.056
    if host_torso is not None:
        ts = _dense_surface_pts(host_torso)
        if ts is not None and len(ts):
            tm = (
                (ts[:, 1] > 0.03)
                & (np.abs(ts[:, 0]) <= hw + 0.035)
                & (ts[:, 2] >= zc - hh - 0.045)
                & (ts[:, 2] <= zc + hh + 0.055)
            )
            if tm.any():
                y_mount = max(y_mount, float(np.percentile(ts[tm, 1], 98)) + 0.015)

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


def _dorsal_box(
    name: str, p_mount: np.ndarray, dz: float, dx: float, width: float, height: float, depth: float, paint: Any, sink: float = 0.0040
) -> Tuple[Part, np.ndarray]:
    cy = float(p_mount[1]) + 0.5 * float(depth) - float(sink)
    c = np.array([float(p_mount[0]) + float(dx), cy, float(p_mount[2]) + float(dz)], dtype=np.float64)
    n = 16
    ring = []
    for ang in np.linspace(0.0, 2.0 * math.pi, n, endpoint=False):
        ca, sa = math.cos(ang), math.sin(ang)
        k = 0.82 * (1.0 / max(abs(ca), abs(sa))) + 0.18 * (1.0 / math.hypot(ca, sa))
        ring.append([-ca * k * width * 0.5, sa * k * depth * 0.5, 0.0])
    ring_arr = np.array(ring, dtype=np.float64)
    rows = []
    for z_off, sc in (
        (height * 0.5, 0.04), (height * 0.5, 1.0), (height * 0.25, 1.0),
        (0.0, 1.0), (-height * 0.25, 1.0), (-height * 0.5, 1.0), (-height * 0.5, 0.04),
    ):
        rows.append(c + np.array([0.0, 0.0, z_off]) + ring_arr * sc)
    pt = Part(name, np.array(rows), True, ["body"] * len(rows), paint, rigid_joint="Spine2", role="drape")
    pt.no_conform = True
    return pt, c


def _mount_blob_on_pad(
    name: str, p_mount: np.ndarray, dz: float, dx: float, size: Tuple[float, float, float], paint: Any, sink: float = 0.0040
) -> Tuple[Part, np.ndarray]:
    c = np.array([
        float(p_mount[0]) + float(dx),
        float(p_mount[1]) + 0.125 * float(size[1]) - float(sink),
        float(p_mount[2]) + float(dz),
    ], dtype=np.float64)
    pt = blob(name, c, size, paint, n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2", role="drape")
    pt.no_conform = True
    return pt, c


def _lock_dorsal(parts: Sequence[Any]) -> List[Part]:
    flat = _flat(parts)
    for pt in flat:
        pt.no_conform = True
        pt.role = "drape"
        pt.rigid_joint = "Spine2"
    return flat


def _whl_compile(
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
    ckpt_p = os.environ.get("KRATOR_GNAT_CKPT")
    body_id = core.BODY_ID
    out_dir = GODOT_CHAR_DIR / "pieces" / body_id
    if ckpt_p and Path(ckpt_p).exists():
        ck = json.loads(Path(ckpt_p).read_text(encoding="utf-8"))
        k_id = f"{body_id}:{gid}"
        if k_id in ck and (out_dir / f"{gid}.glb").exists() and (out_dir / f"{gid}.gshapes.bin").exists():
            return dict(ck[k_id])
    for pt in flat_pts:
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d["disable_auto_band_metal"] = True
        pt.pbr = pbr_d
    clamp_non_head_parts_z(flat_pts, slot)
    dst_glb = out_dir / f"{gid}.glb"
    if not dst_glb.exists():
        dst_glb.write_bytes(b"")
    is_4arm_torso = (slot == "torso")
    for _att in range(5):
        try:
            ent = compile_godot_garment(
                gid=gid,
                label=label,
                slot=slot,
                parts=flat_pts,
                culture="cyberliches",
                covers_hair=covers_hair,
                covers_face=covers_face,
                legged=legged,
                open_torso=open_torso,
                arms=(4 if is_4arm_torso else 2),
                auto_clone_lower_sleeves=False,
            )
            break
        except PermissionError:
            if _att == 4:
                raise
            time.sleep(0.5 * (_att + 1))
    glb_path = GODOT_CHAR_DIR / ent["glb"]
    if is_4arm_torso:
        # Ensure `KChar.fits()` (`int(it.get("arms", 2)) == 4`) passes 100% and 4-arm joint nodes exist in skin!
        ent["arms"] = 4
        mods.add_joints(str(glb_path))
    strip_non_head_bone_weights(glb_path, slot)
    if ckpt_p:
        Path(ckpt_p).parent.mkdir(parents=True, exist_ok=True)
        ck = json.loads(Path(ckpt_p).read_text(encoding="utf-8")) if Path(ckpt_p).exists() else {}
        ck[f"{body_id}:{gid}"] = ent
        Path(ckpt_p).write_text(json.dumps(ck), encoding="utf-8")
    gc.collect()
    return ent


# ===========================================================================================================
# 3. EIGHT CROWD TIERS + `hero_arch_director_of_wheel` (`share = 0.0` STRICTLY LAST) = `108` PIECES (`54M + 54F`)
# ===========================================================================================================
WHL_TIERS: List[List[Any]] = [
    ["archivist",                    0.18],
    ["conduit",                      0.16],
    ["cryo_stasis_warden",           0.15],
    ["telemetry_augur",              0.14],
    ["isotope_bus_weaver",           0.13],
    ["phylactery_custodian",         0.10],
    ["hierophant",                   0.09],
    ["wheel_prime_director",         0.05],
    ["hero_arch_director_of_wheel",  0.0],
]

WHL_TIER_LABELS: Dict[str, str] = {
    "archivist":                   "Wheel Vault-Lich (Memory-Stack Preserver)",
    "conduit":                     "Wheel Live-Conduit Ascetic",
    "cryo_stasis_warden":          "Wheel Cryo-Stasis Manifold Warden",
    "telemetry_augur":             "Wheel Orbital-Telemetry Augur",
    "isotope_bus_weaver":          "Wheel Isotope-Bus & Dielectric Weaver",
    "phylactery_custodian":        "Wheel Phylactery Reliquary Custodian",
    "hierophant":                  "Wheel Spindle-Hierophant",
    "wheel_prime_director":        "Wheel Prime Continuum Director",
    "hero_arch_director_of_wheel": "Arch-Director of Wheel (Sovereign Unleft 4-Arm Continuum Hierarch)",
}


def build_cyberliches_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    a_h, b_h, up_h, bk_h, lf_h = head_frame()

    m_porc = P("whl_porcelain", 0.015, [B("bottom", 0.0, 0.08, "whl_glyph_a", "whl_solar_gold", "whl_porcelain", 0.14)], fabric="ceramic.mask.porcelain")
    m_porc_pure = P("whl_porcelain", 0.01, fabric="ceramic.mask.porcelain")
    m_porc_gold = P("whl_porcelain", 0.015, [B("top", 0.0, 0.12, "whl_baroque", "whl_solar_gold", "whl_porcelain", 0.16)], fabric="ceramic.mask.porcelain")
    m_void_a = P("whl_void_slate", 0.04, [
        B("bottom", 0.0, 0.16, "whl_glyph_a", "whl_solar_gold", "whl_void_deep", 0.18),
        B("top", 0.0, 0.08, "solid", "whl_solar_gold"),
    ], [PN(0.18, 0.86, "whl_glyph_a", "whl_hex_silver", "whl_void_slate", 0.22)], fabric="cloth.voidsuit.mlis")
    m_void_b = P("whl_void_deep", 0.04, [
        B("bottom", 0.0, 0.18, "whl_glyph_b", "whl_cyan_glow", "whl_void_slate", 0.18),
    ], [PN(0.12, 0.88, "whl_glyph_b", "whl_solar_gold", "whl_void_deep", 0.22)], fabric="cloth.voidsuit.mlis")
    m_mli_gold = P("whl_mli_foil", 0.03, [
        B("bottom", 0.0, 0.16, "whl_baroque", "whl_porcelain", "whl_antique_gold", 0.18),
    ], [PN(0.10, 0.90, "whl_baroque", "whl_solar_gold", "whl_void_slate", 0.24)], fabric="cloth.voidsuit.mlis")
    m_hex = P("whl_hex_graphite", 0.03, [
        B("bottom", 0.0, 0.10, "whl_bezel_trim", "whl_solar_gold", "whl_dark_steel", 0.14),
        B("top", 0.0, 0.08, "solid", "whl_solar_gold"),
    ], [PN(0.12, 0.88, "whl_hex_grille", "whl_hex_silver", "whl_hex_graphite", 0.20)], fabric="armor.ancient.hex_weave")
    m_hex_cryo = P("whl_cryo_teal", 0.03, [
        B("bottom", 0.0, 0.12, "whl_glyph_b", "whl_biogel_glow", "whl_void_deep", 0.15),
    ], [PN(0.12, 0.88, "whl_hex_grille", "whl_hex_silver", "whl_cryo_teal", 0.20)], fabric="armor.ancient.hex_weave")
    m_steel = P("whl_brushed_steel", 0.02, [
        B("bottom", 0.0, 0.10, "whl_bezel_trim", "whl_solar_gold", "whl_dark_steel", 0.14),
    ], fabric="metal.steel.brushed")
    m_dark_steel = P("whl_dark_steel", 0.03, [
        B("top", 0.0, 0.08, "solid", "whl_brushed_steel"),
    ], fabric="metal.steel.brushed")
    m_gold = P("whl_solar_gold", 0.02, [
        B("bottom", 0.0, 0.14, "whl_baroque", "whl_porcelain", "whl_antique_gold", 0.18),
    ], [PN(0.08, 0.92, "whl_baroque", "whl_solar_gold", "whl_antique_gold", 0.22)], fabric="metal.gold")
    m_brass = P("whl_conduit_brass", 0.03, [
        B("bottom", 0.0, 0.12, "whl_glyph_a", "whl_solar_gold", "whl_dark_steel", 0.16),
    ], fabric="metal.gold")
    m_biogel = P("whl_biogel_vat", 0.02, [
        B("top", 0.0, 0.10, "solid", "whl_dark_steel"),
        B("bottom", 0.0, 0.10, "solid", "whl_dark_steel"),
    ], fabric="armor.biogel.vat")
    m_elast = P("whl_elastomer", 0.04, [
        B("bottom", 0.0, 0.10, "whl_bezel_trim", "whl_brushed_steel", "whl_void_deep", 0.14),
    ], fabric="cloth.cryo.elastomer")
    m_cyan = P("whl_cyan_glow", 0.01, fabric="glass.moonglass.leaded")
    m_amber = P("whl_amber_glow", 0.01, fabric="glass.moonglass.leaded")
    m_virid = P("whl_biogel_glow", 0.01, fabric="armor.biogel.vat")

    # -------------------------------------------------------------------------------------------------------
    # TIER 1: `archivist` (0.18) — Vault-Lich Memory-Stack Preserver (`MEM-STK 01`)
    # -------------------------------------------------------------------------------------------------------
    cowl1 = _tag_pbr(_spherical_skull_dome(f"whl_{s}_arch1_dome", m_void_a, f_brow=0.66, crown_lift=0.0175), pattern="ancients/glyph-band")
    mask1, mq1 = _porcelain_lich_mask(f"whl_{s}_arch1_mask", m_porc_pure)
    opt1 = _tag_pbr(_mask_optic_nodes(f"whl_{s}_arch1", mq1, m_cyan, third_eye=True), emissive="#54e8ff", emissive_energy=2.2)
    items.append(_whl_compile(f"whl_{s}_archivist_cowl", "Wheel Porcelain Visage & Memory-Glyph Cowl", "head",
                              [cowl1, mask1, *opt1], covers_hair=True, covers_face=True))

    tr1 = _tag_stencil(_tag_pbr(torso_tube(f"whl_{s}_arch1_tr", core.WAIST - 0.048, core.TOP - 0.012, 0.016, m_void_a, n=42, rows=16), pattern="ancients/glyph-band"),
                       "MEM-STK 01", "#dfb14b", u_center=0.50, mirror_u=True)
    col1 = stand_collar(f"whl_{s}_arch1_col", m_porc, high=0.020)
    col1.role = "band"
    gor1 = _tag_pbr(_proud_gorget(f"whl_{s}_arch1_gor", 0.108, m_gold, [tr1], drop=0.082), pattern="ancients/glyph-band")
    sash1 = _tag_pbr(_proud_sash(f"whl_{s}_arch1_sash", m_gold, [tr1, gor1], width=0.052), pattern="ancients/glyph-band-b")
    belt1 = _proud_belt(f"whl_{s}_arch1_belt", core.WAIST - 0.046, core.WAIST + 0.022, m_steel, [tr1, sash1])
    seal1 = _tag_pbr(_centerline_disc(f"whl_{s}_arch1_seal", core.CHEST + 0.015, 0.030, m_cyan, [tr1, gor1, sash1]), emissive="#54e8ff", emissive_energy=1.8)
    bus1 = _fourarm_busbar_sockets(f"whl_{s}_arch1", m_steel, [tr1])
    items.append(_whl_compile(f"whl_{s}_archivist_vestment", "4-Arm Sleeveless MLI Voidsuit & Memory-Wafer Archivist Vestment", "torso",
                              [tr1, col1, gor1, sash1, belt1, seal1, *bus1]))

    items.append(_whl_compile(f"whl_{s}_archivist_talons", "Porcelain & Brushed-Steel Stylus Cyber-Talons", "gloves",
                              _whl_cyber_talon_gloves(f"whl_{s}_archivist_talons", m_steel, m_porc_pure, m_gold, conduit_paint=m_cyan, f0=0.52)))

    sk1 = _tag_pbr(torso_tube(f"whl_{s}_arch1_sk", core.ANKLE + 0.14, core.WAIST + 0.020, 0.024, m_void_b, n=44, rows=16,
                              hang_from=core.WAIST - 0.02, flare=0.082), pattern="ancients/glyph-band-b")
    items.append(_whl_compile(f"whl_{s}_archivist_skirt", "Pleated MLI & Ancient-Glyph Vault Robe-Skirt", "legs", [sk1], legged=False))

    items.append(_whl_compile(f"whl_{s}_archivist_buskins", "Brushed-Steel & Cryo-Elastomer Vault Buskins", "feet",
                              _whl_boots(f"whl_{s}_archivist_buskins", m_dark_steel, m_elast, cuff_paint=m_steel, top=0.34)))

    pads1, mnt1 = _dorsal_pad(f"whl_{s}_archivist_stack", m_dark_steel, host_torso=[tr1, gor1])
    rack1, cr1 = _dorsal_box(f"whl_{s}_arch1_rack", mnt1, dz=0.0, dx=0.0, width=0.19, height=0.25, depth=0.075, paint=m_steel)
    _tag_stencil(rack1, "MEM-01", "#1c2128", u_center=0.25, mirror_u=True)
    spind_l1 = _tag_pbr(tube(f"whl_{s}_arch1_sp_L", [cr1 + np.array([-0.065, 0.022, -0.09]), cr1 + np.array([-0.065, 0.026, 0.16])],
                             [0.018, 0.012], m_cyan, n=10, rigid_joint="Spine2"), emissive="#54e8ff", emissive_energy=2.0)
    spind_r1 = _tag_pbr(tube(f"whl_{s}_arch1_sp_R", [cr1 + np.array([0.065, 0.022, -0.09]), cr1 + np.array([0.065, 0.026, 0.16])],
                             [0.018, 0.012], m_cyan, n=10, rigid_joint="Spine2"), emissive="#54e8ff", emissive_energy=2.0)
    wafer_hub1 = rosette(f"whl_{s}_arch1_hub", cr1 + BACK_DIR * 0.036, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.048, m_porc_gold, n=14, thick=0.014, rigid_joint="Spine2")
    items.append(_whl_compile(f"whl_{s}_archivist_stack", "Dorsal Memory-Stack Wafer Rack & Optical Spindles", "back",
                              [*pads1, *_lock_dorsal([rack1, spind_l1, spind_r1, wafer_hub1])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 2: `conduit` (0.16) — Wheel Live-Conduit Ascetic (`HV-BUS 405`)
    # -------------------------------------------------------------------------------------------------------
    dome2 = _tag_pbr(_spherical_skull_dome(f"whl_{s}_cond2_dome", m_hex, f_brow=0.65, crown_lift=0.0180), pattern="pylon/tombstone-bezel-trim")
    mask2, mq2 = _porcelain_lich_mask(f"whl_{s}_cond2_mask", m_porc_pure)
    opt2 = _tag_pbr(_mask_optic_nodes(f"whl_{s}_cond2", mq2, m_cyan), emissive="#54e8ff", emissive_energy=2.4)
    elec2 = []
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        p_t = a_h + (b_h - a_h) * 0.62 + lf_h * (sgn * 0.098) - bk_h * 0.015
        elec2.append(tube(f"whl_{s}_cond2_elec_{tag}", [p_t - lf_h * (sgn * 0.010), p_t + lf_h * (sgn * 0.032) + up_h * 0.045],
                          [0.014, 0.008], m_brass, n=10, rigid_joint="Head"))
    items.append(_whl_compile(f"whl_{s}_conduit_mitre", "Porcelain Ascetic Visage & Tesla-Electrode Dome", "head",
                              [dome2, mask2, *opt2, *elec2], covers_hair=True, covers_face=True))

    tr2 = _tag_stencil(_tag_pbr(torso_tube(f"whl_{s}_cond2_tr", core.WAIST - 0.048, core.TOP - 0.012, 0.017, m_hex, n=42, rows=16), pattern="pylon/hex-grille"),
                       "HV-BUS 405", "#eceae3", u_center=0.50, mirror_u=True)
    sa2 = _proud_sash(f"whl_{s}_cond2_sa", m_brass, [tr2], flip_side=False, width=0.050, clearance=0.0095)
    sb2 = _proud_sash(f"whl_{s}_cond2_sb", m_brass, [tr2, sa2], flip_side=True, width=0.050, clearance=0.0110)
    belt2 = _proud_belt(f"whl_{s}_cond2_belt", core.WAIST - 0.046, core.WAIST + 0.024, m_brass, [tr2, sa2, sb2])
    node2 = _tag_pbr(_centerline_disc(f"whl_{s}_cond2_node", core.CHEST + 0.010, 0.034, m_cyan, [tr2, sa2, sb2]), emissive="#54e8ff", emissive_energy=2.5)
    bus2 = _fourarm_busbar_sockets(f"whl_{s}_cond2", m_brass, [tr2])
    items.append(_whl_compile(f"whl_{s}_conduit_harness", "4-Arm Sleeveless Hex-Weave Dielectric Vest & Crossed Busbars", "torso",
                              [tr2, sa2, sb2, belt2, node2, *bus2]))

    items.append(_whl_compile(f"whl_{s}_conduit_claws", "Voltaic Brass Conduit Bracers & Discharge Talons", "gloves",
                              _whl_cyber_talon_gloves(f"whl_{s}_conduit_claws", m_brass, m_dark_steel, m_steel, conduit_paint=m_cyan, f0=0.48)))

    items.append(_whl_compile(f"whl_{s}_conduit_breeches", "Cryo-Elastomer & Hex-Weave Conduit Breeches", "legs",
                              _whl_trousers(f"whl_{s}_conduit_breeches", m_elast, ease=0.012), legged=True))

    items.append(_whl_compile(f"whl_{s}_conduit_sabatons", "Grounded Brass-Rimmed Dielectric Sabatons", "feet",
                              _whl_boots(f"whl_{s}_conduit_sabatons", m_dark_steel, m_steel, cuff_paint=m_brass, top=0.36)))

    pads2, mnt2 = _dorsal_pad(f"whl_{s}_conduit_capacitor", m_dark_steel, host_torso=[tr2, sa2, sb2])
    cap_box2, cc2 = _dorsal_box(f"whl_{s}_cond2_core", mnt2, dz=-0.01, dx=0.0, width=0.18, height=0.22, depth=0.072, paint=m_hex)
    _tag_stencil(cap_box2, "HV-405", "#dfb14b", u_center=0.25, mirror_u=True)
    ins_l2 = tube(f"whl_{s}_cond2_ins_L", [cc2 + np.array([-0.062, 0.018, 0.06]), cc2 + np.array([-0.082, 0.036, 0.21])],
                  [0.020, 0.011], m_porc_pure, n=10, rigid_joint="Spine2")
    ins_r2 = tube(f"whl_{s}_cond2_ins_R", [cc2 + np.array([0.062, 0.018, 0.06]), cc2 + np.array([0.082, 0.036, 0.21])],
                  [0.020, 0.011], m_porc_pure, n=10, rigid_joint="Spine2")
    arc_orb2 = _tag_pbr(rosette(f"whl_{s}_cond2_orb", cc2 + BACK_DIR * 0.035, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.044, m_cyan, n=16, thick=0.018, rigid_joint="Spine2"),
                        emissive="#54e8ff", emissive_energy=2.6)
    items.append(_whl_compile(f"whl_{s}_conduit_capacitor", "Dorsal Toroidal Arc-Capacitor & Porcelain Insulators", "back",
                              [*pads2, *_lock_dorsal([cap_box2, ins_l2, ins_r2, arc_orb2])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 3: `cryo_stasis_warden` (0.15) — Wheel Cryo-Stasis Manifold Warden (`CRYO-SYS 3`)
    # -------------------------------------------------------------------------------------------------------
    dome3 = _tag_pbr(_spherical_skull_dome(f"whl_{s}_cryo3_dome", m_hex_cryo, f_brow=0.65, crown_lift=0.0185), pattern="pylon/hex-grille")
    mask3, mq3 = _porcelain_lich_mask(f"whl_{s}_cryo3_mask", m_porc_pure)
    opt3 = _tag_pbr(_mask_optic_nodes(f"whl_{s}_cryo3", mq3, m_virid), emissive="#4cf2b8", emissive_energy=2.2)
    items.append(_whl_compile(f"whl_{s}_cryo_helm", "Frosted Porcelain Rebreather & Hex-Weave Cryo-Helm", "head",
                              [dome3, mask3, *opt3], covers_hair=True, covers_face=True))

    tr3 = _tag_stencil(_tag_pbr(torso_tube(f"whl_{s}_cryo3_tr", core.WAIST - 0.048, core.TOP - 0.012, 0.018, m_hex_cryo, n=44, rows=16), pattern="pylon/hex-grille"),
                       "CRYO-SYS 3", "#eceae3", u_center=0.50, mirror_u=True)
    col3 = stand_collar(f"whl_{s}_cryo3_col", m_steel, high=0.020)
    col3.role = "band"
    gor3 = _proud_gorget(f"whl_{s}_cryo3_gor", 0.112, m_steel, [tr3], drop=0.086)
    ep3 = _high_cyber_epaulettes(f"whl_{s}_cryo3", m_steel, [tr3, gor3], lift=0.024)
    belt3 = _proud_belt(f"whl_{s}_cryo3_belt", core.WAIST - 0.046, core.WAIST + 0.024, m_steel, [tr3])
    vcore3 = _tag_pbr(_centerline_disc(f"whl_{s}_cryo3_vcore", core.CHEST + 0.012, 0.032, m_virid, [tr3, gor3]), emissive="#4cf2b8", emissive_energy=2.0)
    bus3 = _fourarm_busbar_sockets(f"whl_{s}_cryo3", m_steel, [tr3])
    items.append(_whl_compile(f"whl_{s}_cryo_cuirass", "4-Arm Sleeveless Hex-Weave Cryo-Warden Cuirass & Shoulder Valves", "torso",
                              [tr3, col3, gor3, *ep3, belt3, vcore3, *bus3]))

    items.append(_whl_compile(f"whl_{s}_cryo_gauntlets", "Biogel-Valved Brushed-Steel Cryo-Talon Gauntlets", "gloves",
                              _whl_cyber_talon_gloves(f"whl_{s}_cryo_gauntlets", m_steel, m_hex_cryo, m_dark_steel, conduit_paint=m_virid, f0=0.46)))

    tr_legs3 = _whl_trousers(f"whl_{s}_cryo_cuisses", m_elast, ease=0.0125)
    items.append(_whl_compile(f"whl_{s}_cryo_cuisses", "Pressurized MLI & Cryo-Elastomer Warden Cuisses", "legs", tr_legs3, legged=True))

    items.append(_whl_compile(f"whl_{s}_cryo_boots", "Heavy Cryo-Lock Brushed-Steel & Elastomer Boots", "feet",
                              _whl_boots(f"whl_{s}_cryo_boots", m_dark_steel, m_steel, cuff_paint=m_hex_cryo, top=0.40)))

    pads3, mnt3 = _dorsal_pad(f"whl_{s}_cryo_manifold", m_steel, host_torso=[tr3, gor3])
    vat_l3, _ = _mount_blob_on_pad(f"whl_{s}_cryo3_vat_L", mnt3, dz=0.0, dx=-0.056, size=(0.088, 0.088, 0.23), paint=m_biogel)
    vat_r3, _ = _mount_blob_on_pad(f"whl_{s}_cryo3_vat_R", mnt3, dz=0.0, dx=0.056, size=(0.088, 0.088, 0.23), paint=m_biogel)
    bridge3, _ = _dorsal_box(f"whl_{s}_cryo3_bridge", mnt3, dz=0.02, dx=0.0, width=0.17, height=0.09, depth=0.072, paint=m_steel)
    _tag_stencil(bridge3, "BIOGEL", "#1c2128", u_center=0.25, mirror_u=True)
    _tag_pbr([vat_l3, vat_r3], emissive="#2a7c68", emissive_energy=1.2)
    items.append(_whl_compile(f"whl_{s}_cryo_manifold", "Dorsal Twin Biogel Cryo-Vats & Heat-Exchanger Manifold", "back",
                              [*pads3, *_lock_dorsal([vat_l3, vat_r3, bridge3])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 4: `telemetry_augur` (0.14) — Wheel Orbital-Telemetry Augur (`ORB-TEL 04`)
    # -------------------------------------------------------------------------------------------------------
    dome4 = _tag_pbr(_spherical_skull_dome(f"whl_{s}_aug4_dome", m_mli_gold, f_brow=0.65, crown_lift=0.0180), pattern="ancient/baroque-scroll")
    mask4, mq4 = _porcelain_lich_mask(f"whl_{s}_aug4_mask", m_porc_gold)
    opt4 = _tag_pbr(_mask_optic_nodes(f"whl_{s}_aug4", mq4, m_amber, third_eye=True), emissive="#ffba38", emissive_energy=2.3)
    items.append(_whl_compile(f"whl_{s}_augur_oculus", "Porcelain Seer-Mask & Multi-Oculus Baroque Crown", "head",
                              [dome4, mask4, *opt4], covers_hair=True, covers_face=True))

    tr4 = _tag_stencil(_tag_pbr(torso_tube(f"whl_{s}_aug4_tr", core.WAIST - 0.048, core.TOP - 0.012, 0.016, m_mli_gold, n=42, rows=16), pattern="ancient/baroque-scroll"),
                       "ORB-TEL 04", "#1c2128", u_center=0.50, mirror_u=True)
    gor4 = _tag_pbr(_proud_gorget(f"whl_{s}_aug4_shawl", 0.116, m_void_a, [tr4], drop=0.092, scallop=0.012), pattern="ancients/glyph-band")
    belt4 = _proud_belt(f"whl_{s}_aug4_belt", core.WAIST - 0.046, core.WAIST + 0.022, m_gold, [tr4])
    disc4 = _tag_pbr(_centerline_disc(f"whl_{s}_aug4_astrolabe", core.CHEST + 0.014, 0.036, m_gold, [tr4, gor4]), metallic=0.96, roughness=0.22)
    bus4 = _fourarm_busbar_sockets(f"whl_{s}_aug4", m_gold, [tr4])
    items.append(_whl_compile(f"whl_{s}_augur_mantle", "4-Arm Sleeveless Gold-Foil MLI & Glyph-Shawl Telemetry Jerkin", "torso",
                              [tr4, gor4, belt4, disc4, *bus4]))

    items.append(_whl_compile(f"whl_{s}_augur_gloves", "Gold-Filigree & Porcelain Sensor-Tip Cyber-Gloves", "gloves",
                              _whl_cyber_talon_gloves(f"whl_{s}_augur_gloves", m_gold, m_porc_gold, m_steel, conduit_paint=m_amber, f0=0.54)))

    sk4 = _tag_pbr(torso_tube(f"whl_{s}_aug4_sk", core.ANKLE + 0.12, core.WAIST + 0.020, 0.024, m_void_a, n=44, rows=16,
                              hang_from=core.WAIST - 0.02, flare=0.084), pattern="ancient/baroque-scroll")
    items.append(_whl_compile(f"whl_{s}_augur_robe_legs", "Baroque-Scroll & MLI Orbital Telemetry Skirt", "legs", [sk4], legged=False))

    items.append(_whl_compile(f"whl_{s}_augur_greaves", "Brushed-Steel & Gold Telemetry Greave-Boots", "feet",
                              _whl_boots(f"whl_{s}_augur_greaves", m_dark_steel, m_steel, cuff_paint=m_gold, top=0.38)))

    pads4, mnt4 = _dorsal_pad(f"whl_{s}_augur_dish", m_dark_steel, host_torso=[tr4, gor4])
    gim4, cg4 = _dorsal_box(f"whl_{s}_aug4_gimbal", mnt4, dz=-0.015, dx=0.0, width=0.16, height=0.18, depth=0.068, paint=m_steel)
    dish4 = rosette(f"whl_{s}_aug4_dish", cg4 + BACK_DIR * 0.034 + np.array([0.0, 0.0, 0.04]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                    0.105, m_gold, n=20, thick=0.018, rigid_joint="Spine2")
    ant_l4 = tube(f"whl_{s}_aug4_ant_L", [cg4 + np.array([-0.065, 0.016, 0.05]), cg4 + np.array([-0.095, 0.032, 0.25])],
                  [0.010, 0.004], m_gold, n=8, rigid_joint="Spine2")
    ant_r4 = tube(f"whl_{s}_aug4_ant_R", [cg4 + np.array([0.065, 0.016, 0.05]), cg4 + np.array([0.095, 0.032, 0.25])],
                  [0.010, 0.004], m_gold, n=8, rigid_joint="Spine2")
    items.append(_whl_compile(f"whl_{s}_augur_dish", "Dorsal Gimbaled Gold Telemetry Dish & Dipole Array", "back",
                              [*pads4, *_lock_dorsal([gim4, dish4, ant_l4, ant_r4])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 5: `isotope_bus_weaver` (0.13) — Wheel Isotope-Bus & Dielectric Weaver (`ISO-DIELEC`)
    # -------------------------------------------------------------------------------------------------------
    dome5 = _tag_pbr(_spherical_skull_dome(f"whl_{s}_iso5_dome", m_void_b, f_brow=0.65, crown_lift=0.0180), pattern="ancients/glyph-band-b")
    mask5, mq5 = _porcelain_lich_mask(f"whl_{s}_iso5_mask", m_porc_pure)
    opt5 = _tag_pbr(_mask_optic_nodes(f"whl_{s}_iso5", mq5, m_amber), emissive="#ffba38", emissive_energy=2.2)
    items.append(_whl_compile(f"whl_{s}_weaver_hood", "Lead-Lined MLI Casque & Porcelain Isotope Visor", "head",
                              [dome5, mask5, *opt5], covers_hair=True, covers_face=True))

    tr5 = _tag_stencil(_tag_pbr(torso_tube(f"whl_{s}_iso5_tr", core.WAIST - 0.048, core.TOP - 0.012, 0.017, m_void_b, n=42, rows=16), pattern="ancients/glyph-band-b"),
                       "ISO-DIELEC", "#dfb14b", u_center=0.50, mirror_u=True)
    col5 = stand_collar(f"whl_{s}_iso5_col", m_brass, high=0.020)
    col5.role = "band"
    sash5 = _proud_sash(f"whl_{s}_iso5_sash", m_mli_gold, [tr5], flip_side=True, width=0.056)
    belt5 = _proud_belt(f"whl_{s}_iso5_belt", core.WAIST - 0.046, core.WAIST + 0.024, m_dark_steel, [tr5, sash5])
    dos5 = _tag_pbr(_centerline_disc(f"whl_{s}_iso5_dos", core.CHEST + 0.008, 0.028, m_amber, [tr5, sash5]), emissive="#ffba38", emissive_energy=2.1)
    bus5 = _fourarm_busbar_sockets(f"whl_{s}_iso5", m_brass, [tr5])
    items.append(_whl_compile(f"whl_{s}_weaver_coat", "4-Arm Sleeveless MLI Isotope-Shielding Vest & Bus Ribbon", "torso",
                              [tr5, col5, sash5, belt5, dos5, *bus5]))

    items.append(_whl_compile(f"whl_{s}_weaver_tongs", "Insulated Elastomer & Gold-Clawed Isotope Gauntlets", "gloves",
                              _whl_cyber_talon_gloves(f"whl_{s}_weaver_tongs", m_elast, m_brass, m_gold, conduit_paint=m_amber, f0=0.48)))

    items.append(_whl_compile(f"whl_{s}_weaver_trousers", "Shielded MLI & Hex-Grille Isotope Weaver Trousers", "legs",
                              _whl_trousers(f"whl_{s}_weaver_trousers", m_void_b, ease=0.0125), legged=True))

    items.append(_whl_compile(f"whl_{s}_weaver_treads", "Lead-Steel & Elastomer Isotope Deck-Boots", "feet",
                              _whl_boots(f"whl_{s}_weaver_treads", m_dark_steel, m_elast, cuff_paint=m_brass, top=0.36)))

    pads5, mnt5 = _dorsal_pad(f"whl_{s}_weaver_spool", m_dark_steel, host_torso=[tr5, sash5])
    drum5, cd5 = _mount_blob_on_pad(f"whl_{s}_iso5_drum", mnt5, dz=0.0, dx=0.0, size=(0.21, 0.11, 0.21), paint=m_brass)
    cell_l5 = _tag_pbr(tube(f"whl_{s}_iso5_cell_L", [cd5 + np.array([-0.085, 0.012, -0.08]), cd5 + np.array([-0.085, 0.018, 0.11])],
                            [0.022, 0.022], m_amber, n=10, rigid_joint="Spine2"), emissive="#ffba38", emissive_energy=2.0)
    cell_r5 = _tag_pbr(tube(f"whl_{s}_iso5_cell_R", [cd5 + np.array([0.085, 0.012, -0.08]), cd5 + np.array([0.085, 0.018, 0.11])],
                            [0.022, 0.022], m_amber, n=10, rigid_joint="Spine2"), emissive="#ffba38", emissive_energy=2.0)
    items.append(_whl_compile(f"whl_{s}_weaver_spool", "Dorsal Dielectric Cable-Spool & Amber Isotope Cells", "back",
                              [*pads5, *_lock_dorsal([drum5, cell_l5, cell_r5])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 6: `phylactery_custodian` (0.10) — Wheel Phylactery Reliquary Custodian (`PHYL-ARC 6`)
    # -------------------------------------------------------------------------------------------------------
    dome6 = _tag_pbr(_spherical_skull_dome(f"whl_{s}_cus6_dome", m_steel, f_brow=0.64, crown_lift=0.0190), pattern="ancient/baroque-scroll")
    mask6, mq6 = _porcelain_lich_mask(f"whl_{s}_cus6_mask", m_porc_gold)
    opt6 = _tag_pbr(_mask_optic_nodes(f"whl_{s}_cus6", mq6, m_virid, third_eye=True), emissive="#4cf2b8", emissive_energy=2.3)
    items.append(_whl_compile(f"whl_{s}_custodian_casque", "Gilded Porcelain Death-Mask & Brushed-Steel Reliquary Casque", "head",
                              [dome6, mask6, *opt6], covers_hair=True, covers_face=True))

    tr6 = _tag_stencil(_tag_pbr(torso_tube(f"whl_{s}_cus6_tr", core.WAIST - 0.048, core.TOP - 0.012, 0.018, m_steel, n=44, rows=16), pattern="pylon/tombstone-bezel-trim"),
                       "PHYL-ARC 6", "#1c2128", u_center=0.50, mirror_u=True)
    gor6 = _tag_pbr(_proud_gorget(f"whl_{s}_cus6_gor", 0.115, m_gold, [tr6], drop=0.090), pattern="ancient/baroque-scroll")
    ep6 = _high_cyber_epaulettes(f"whl_{s}_cus6", m_gold, [tr6, gor6], lift=0.026)
    belt6 = _proud_belt(f"whl_{s}_cus6_belt", core.WAIST - 0.046, core.WAIST + 0.026, m_gold, [tr6])
    pcore6 = _tag_pbr(_centerline_disc(f"whl_{s}_cus6_core", core.CHEST + 0.014, 0.035, m_virid, [tr6, gor6]), emissive="#4cf2b8", emissive_energy=2.4)
    bus6 = _fourarm_busbar_sockets(f"whl_{s}_cus6", m_gold, [tr6])
    items.append(_whl_compile(f"whl_{s}_custodian_lorica", "4-Arm Sleeveless Brushed-Steel & Gold Reliquary Lorica", "torso",
                              [tr6, gor6, *ep6, belt6, pcore6, *bus6]))

    items.append(_whl_compile(f"whl_{s}_custodian_vambraces", "Chased Gold & Steel Articulated Custodian Gauntlets", "gloves",
                              _whl_cyber_talon_gloves(f"whl_{s}_custodian_vambraces", m_gold, m_steel, m_gold, conduit_paint=m_virid, f0=0.45)))

    items.append(_whl_compile(f"whl_{s}_custodian_tassets", "Hex-Weave & Brushed-Steel Custodian Cuisses", "legs",
                              _whl_trousers(f"whl_{s}_custodian_tassets", m_hex, ease=0.013), legged=True))

    items.append(_whl_compile(f"whl_{s}_custodian_sabatons", "Forged Brushed-Steel & Gold Reliquary Sabatons", "feet",
                              _whl_boots(f"whl_{s}_custodian_sabatons", m_dark_steel, m_steel, cuff_paint=m_gold, top=0.42)))

    pads6, mnt6 = _dorsal_pad(f"whl_{s}_custodian_shrine", m_gold, host_torso=[tr6, gor6])
    casket6, cc6 = _dorsal_box(f"whl_{s}_cus6_casket", mnt6, dz=0.0, dx=0.0, width=0.18, height=0.24, depth=0.080, paint=m_porc_gold)
    _tag_stencil(casket6, "PHYL-06", "#1c2128", u_center=0.25, mirror_u=True)
    soul6 = _tag_pbr(rosette(f"whl_{s}_cus6_soul", cc6 + BACK_DIR * 0.039, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.046, m_virid, n=16, thick=0.018, rigid_joint="Spine2"),
                     emissive="#4cf2b8", emissive_energy=2.5)
    fin_l6 = horn(f"whl_{s}_cus6_fin_L", [cc6 + np.array([-0.072, 0.015, 0.10]), cc6 + np.array([-0.088, 0.025, 0.21])], 0.016, 0.004, m_gold, n=8, rows=5, rigid_joint="Spine2")
    fin_r6 = horn(f"whl_{s}_cus6_fin_R", [cc6 + np.array([0.072, 0.015, 0.10]), cc6 + np.array([0.088, 0.025, 0.21])], 0.016, 0.004, m_gold, n=8, rows=5, rigid_joint="Spine2")
    items.append(_whl_compile(f"whl_{s}_custodian_shrine", "Dorsal Gilded Porcelain Phylactery Shrine & Biogel Soul-Cell", "back",
                              [*pads6, *_lock_dorsal([casket6, soul6, fin_l6, fin_r6])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 7: `hierophant` (0.09) — Wheel Spindle-Hierophant (`SPINDLE-07`)
    # -------------------------------------------------------------------------------------------------------
    dome7 = _tag_pbr(_spherical_skull_dome(f"whl_{s}_hier7_dome", m_gold, f_brow=0.65, crown_lift=0.0190), pattern="ancients/glyph-band")
    mask7, mq7 = _porcelain_lich_mask(f"whl_{s}_hier7_mask", m_porc_gold)
    opt7 = _tag_pbr(_mask_optic_nodes(f"whl_{s}_hier7", mq7, m_cyan, third_eye=True), emissive="#54e8ff", emissive_energy=2.6)
    halo_pts7 = [
        a_h + (b_h - a_h) * (0.76 + 0.34 * math.sin(th)) + lf_h * (0.132 * math.cos(th)) + bk_h * 0.020
        for th in np.linspace(-0.15 * math.pi, 1.15 * math.pi, 13)
    ]
    halo7 = tube(f"whl_{s}_hier7_halo", halo_pts7, [0.011, 0.011], m_gold, n=10, rigid_joint="Head")
    items.append(_whl_compile(f"whl_{s}_hierophant_tiara", "Porcelain Spindle-Hierophant Visage & Golden Wheel Halo", "head",
                              [dome7, mask7, *opt7, halo7], covers_hair=True, covers_face=True))

    tr7 = _tag_stencil(_tag_pbr(torso_tube(f"whl_{s}_hier7_tr", core.WAIST - 0.048, core.TOP - 0.012, 0.017, m_mli_gold, n=44, rows=16), pattern="ancients/glyph-band"),
                       "SPINDLE-07", "#1c2128", u_center=0.50, mirror_u=True)
    col7 = stand_collar(f"whl_{s}_hier7_col", m_gold, high=0.020)
    col7.role = "band"
    gor7 = _tag_pbr(_proud_gorget(f"whl_{s}_hier7_gor", 0.118, m_gold, [tr7], drop=0.095, scallop=0.014), pattern="ancient/baroque-scroll")
    sash7 = _tag_pbr(_proud_sash(f"whl_{s}_hier7_sash", m_porc_gold, [tr7, gor7], width=0.056), pattern="ancients/glyph-band")
    belt7 = _proud_belt(f"whl_{s}_hier7_belt", core.WAIST - 0.046, core.WAIST + 0.026, m_gold, [tr7, sash7])
    wheel_pec7 = _tag_pbr(_centerline_disc(f"whl_{s}_hier7_pec", core.CHEST + 0.012, 0.038, m_cyan, [tr7, gor7, sash7]), emissive="#54e8ff", emissive_energy=2.5)
    bus7 = _fourarm_busbar_sockets(f"whl_{s}_hier7", m_gold, [tr7])
    items.append(_whl_compile(f"whl_{s}_hierophant_dalmatic", "4-Arm Sleeveless Gold-MLI & Baroque-Glyph Hierophant Dalmatic", "torso",
                              [tr7, col7, gor7, sash7, belt7, wheel_pec7, *bus7]))

    items.append(_whl_compile(f"whl_{s}_hierophant_manicles", "Mirror-Gold & Porcelain Liturgical Cyber-Talons", "gloves",
                              _whl_cyber_talon_gloves(f"whl_{s}_hierophant_manicles", m_gold, m_porc_gold, m_gold, conduit_paint=m_cyan, f0=0.46)))

    sk7 = _tag_pbr(torso_tube(f"whl_{s}_hier7_sk", core.ANKLE + 0.08, core.WAIST + 0.020, 0.025, m_mli_gold, n=46, rows=18,
                              hang_from=core.WAIST - 0.02, flare=0.090), pattern="ancients/glyph-band")
    items.append(_whl_compile(f"whl_{s}_hierophant_train", "Ceremonial Gold-Foil & Ancient-Glyph Spindle Vesture", "legs", [sk7], legged=False))

    items.append(_whl_compile(f"whl_{s}_hierophant_calcei", "Gilded Porcelain & Mirror-Gold Hierophant Calcei", "feet",
                              _whl_boots(f"whl_{s}_hierophant_calcei", m_gold, m_porc_gold, cuff_paint=m_gold, top=0.36)))

    pads7, mnt7 = _dorsal_pad(f"whl_{s}_hierophant_wheel", m_gold, host_torso=[tr7, gor7])
    hub7, ch7 = _dorsal_box(f"whl_{s}_hier7_hub", mnt7, dz=0.0, dx=0.0, width=0.16, height=0.20, depth=0.070, paint=m_gold)
    w_ring7 = [
        ch7 + BACK_DIR * 0.028 + np.array([0.145 * math.cos(th), 0.0, 0.04 + 0.145 * math.sin(th)])
        for th in np.linspace(0.0, 1.72 * math.pi, 18)  # Canonical "Broken Wheel" open arc!
    ]
    bwheel7 = tube(f"whl_{s}_hier7_bwheel", w_ring7, [0.015, 0.015], m_gold, n=10, rigid_joint="Spine2")
    pcol_l7 = _tag_pbr(tube(f"whl_{s}_hier7_pcol_L", [ch7 + np.array([-0.068, 0.015, -0.08]), ch7 + np.array([-0.068, 0.020, 0.14])],
                            [0.016, 0.014], m_cyan, n=10, rigid_joint="Spine2"), emissive="#54e8ff", emissive_energy=2.4)
    pcol_r7 = _tag_pbr(tube(f"whl_{s}_hier7_pcol_R", [ch7 + np.array([0.068, 0.015, -0.08]), ch7 + np.array([0.068, 0.020, 0.14])],
                            [0.016, 0.014], m_cyan, n=10, rigid_joint="Spine2"), emissive="#54e8ff", emissive_energy=2.4)
    items.append(_whl_compile(f"whl_{s}_hierophant_wheel", "Dorsal Golden Broken-Wheel Reliquary & Cyan Plasma Columns", "back",
                              [*pads7, *_lock_dorsal([hub7, bwheel7, pcol_l7, pcol_r7])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 8: `wheel_prime_director` (0.05) — Wheel Prime Continuum Director (`PRIME-DIR`)
    # -------------------------------------------------------------------------------------------------------
    dome8 = _tag_pbr(_spherical_skull_dome(f"whl_{s}_dir8_dome", m_gold, f_brow=0.64, crown_lift=0.0195), pattern="ancient/baroque-scroll")
    mask8, mq8 = _porcelain_lich_mask(f"whl_{s}_dir8_mask", m_porc_gold)
    opt8 = _tag_pbr(_mask_optic_nodes(f"whl_{s}_dir8", mq8, m_cyan, third_eye=True), emissive="#54e8ff", emissive_energy=2.8)
    rays8 = []
    for ang_d in (-0.34, 0.0, 0.34):
        r_dir = up_h * math.cos(ang_d) + lf_h * math.sin(ang_d)
        p_base = a_h + (b_h - a_h) * 0.94 + lf_h * (0.055 * math.sin(ang_d)) + bk_h * 0.005
        rays8.append(horn(f"whl_{s}_dir8_ray_{int((ang_d+1)*10)}", [p_base - r_dir * 0.010, p_base + r_dir * 0.068],
                          0.013, 0.003, m_gold, n=8, rows=5, rigid_joint="Head"))
    items.append(_whl_compile(f"whl_{s}_director_crown", "Sovereign White-Porcelain Mask & Solar-Spindle Continuum Crown", "head",
                              [dome8, mask8, *opt8, *rays8], covers_hair=True, covers_face=True))

    tr8 = _tag_stencil(_tag_pbr(torso_tube(f"whl_{s}_dir8_tr", core.WAIST - 0.048, core.TOP - 0.012, 0.018, m_gold, n=44, rows=16), pattern="ancient/baroque-scroll"),
                       "PRIME-DIR", "#1c2128", u_center=0.50, mirror_u=True)
    col8 = stand_collar(f"whl_{s}_dir8_col", m_porc_gold, high=0.020)
    col8.role = "band"
    gor8 = _tag_pbr(_proud_gorget(f"whl_{s}_dir8_gor", 0.118, m_porc_gold, [tr8], drop=0.096, scallop=0.014), pattern="ancients/glyph-band")
    ep8 = _high_cyber_epaulettes(f"whl_{s}_dir8", m_gold, [tr8, gor8], lift=0.028)
    sa8 = _tag_pbr(_proud_sash(f"whl_{s}_dir8_sa", m_void_a, [tr8, gor8], flip_side=False, width=0.050, clearance=0.0100), pattern="ancients/glyph-band")
    sb8 = _tag_pbr(_proud_sash(f"whl_{s}_dir8_sb", m_void_a, [tr8, gor8, sa8], flip_side=True, width=0.050, clearance=0.0115), pattern="ancients/glyph-band-b")
    belt8 = _proud_belt(f"whl_{s}_dir8_belt", core.WAIST - 0.046, core.WAIST + 0.028, m_gold, [tr8, sa8, sb8])
    heart8 = _tag_pbr(_centerline_disc(f"whl_{s}_dir8_heart", core.CHEST + 0.012, 0.040, m_cyan, [tr8, gor8, sa8, sb8]), emissive="#54e8ff", emissive_energy=3.0)
    bus8 = _fourarm_busbar_sockets(f"whl_{s}_dir8", m_porc_gold, [tr8], radius=0.037)
    items.append(_whl_compile(f"whl_{s}_director_aegis", "4-Arm Sleeveless Mirror-Gold Continuum Cuirass & Crossed Glyph Stoles", "torso",
                              [tr8, col8, gor8, *ep8, sa8, sb8, belt8, heart8, *bus8]))

    items.append(_whl_compile(f"whl_{s}_director_talons", "Mirror-Gold & Porcelain Sovereign Neural-Conduit Talons", "gloves",
                              _whl_cyber_talon_gloves(f"whl_{s}_director_talons", m_gold, m_porc_gold, m_gold, conduit_paint=m_cyan, f0=0.44)))

    sk8 = _tag_pbr(torso_tube(f"whl_{s}_dir8_sk", core.ANKLE + 0.07, core.WAIST + 0.020, 0.026, m_void_a, n=48, rows=18,
                              hang_from=core.WAIST - 0.02, flare=0.092), pattern="ancient/baroque-scroll")
    items.append(_whl_compile(f"whl_{s}_director_vesture", "Imperial Baroque-Scroll & MLI Continuum Vesture", "legs", [sk8], legged=False))

    items.append(_whl_compile(f"whl_{s}_director_sabatons", "Mirror-Gold & Porcelain Continuum Sovereign Sabatons", "feet",
                              _whl_boots(f"whl_{s}_director_sabatons", m_gold, m_gold, cuff_paint=m_porc_gold, top=0.40)))

    pads8, mnt8 = _dorsal_pad(f"whl_{s}_director_continuum", m_gold, size=(0.20, 0.044, 0.24), host_torso=[tr8, gor8, sa8, sb8])
    throne8, ct8 = _dorsal_box(f"whl_{s}_dir8_throne", mnt8, dz=0.0, dx=0.0, width=0.19, height=0.25, depth=0.082, paint=m_gold)
    vat_l8, _ = _mount_blob_on_pad(f"whl_{s}_dir8_vat_L", mnt8, dz=0.01, dx=-0.075, size=(0.072, 0.075, 0.21), paint=m_biogel)
    vat_r8, _ = _mount_blob_on_pad(f"whl_{s}_dir8_vat_R", mnt8, dz=0.01, dx=0.075, size=(0.072, 0.075, 0.21), paint=m_biogel)
    halo_arc8 = [
        ct8 + BACK_DIR * 0.032 + np.array([0.16 * math.cos(th), 0.0, 0.06 + 0.16 * math.sin(th)])
        for th in np.linspace(-0.10 * math.pi, 1.10 * math.pi, 16)
    ]
    crown_arc8 = tube(f"whl_{s}_dir8_arc", halo_arc8, [0.016, 0.016], m_porc_gold, n=10, rigid_joint="Spine2")
    orb8 = _tag_pbr(rosette(f"whl_{s}_dir8_orb", ct8 + BACK_DIR * 0.041, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.050, m_cyan, n=18, thick=0.020, rigid_joint="Spine2"),
                    emissive="#54e8ff", emissive_energy=3.0)
    items.append(_whl_compile(f"whl_{s}_director_continuum", "Dorsal Prime Continuum Life-Support Throne & Golden Wheel-Arc", "back",
                              [*pads8, *_lock_dorsal([throne8, vat_l8, vat_r8, crown_arc8, orb8])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 9 (HERO, `share = 0.0`, STRICTLY LAST): `hero_arch_director_of_wheel` (`WHEEL-00`)
    # Sovereign porcelain-and-24k-gold 4-arm neural-busbar regalia (`msh_lich_voltaic_phylactery_crozier` + `msh_yusar_pallid_aegis`)
    # -------------------------------------------------------------------------------------------------------
    dome9 = _tag_pbr(_spherical_skull_dome(f"whl_{s}_archdir_dome", m_porc_gold, f_brow=0.64, crown_lift=0.0195), pattern="ancient/baroque-scroll")
    mask9, mq9 = _porcelain_lich_mask(f"whl_{s}_archdir_mask", m_porc_pure, clearance=0.0200)
    opt9 = _tag_pbr(_mask_optic_nodes(f"whl_{s}_archdir", mq9, m_cyan, third_eye=True), emissive="#54e8ff", emissive_energy=3.1)
    rays9 = []
    for k_r, ang_r in enumerate((-0.52, -0.26, 0.0, 0.26, 0.52)):
        r_dir9 = up_h * math.cos(ang_r) + lf_h * math.sin(ang_r)
        p_b9 = a_h + (b_h - a_h) * 0.92 + lf_h * (0.068 * math.sin(ang_r)) + bk_h * 0.006
        len_r9 = 0.088 if k_r == 2 else (0.072 if k_r in (1, 3) else 0.056)
        rays9.append(horn(
            f"whl_{s}_archdir_ray_{k_r}",
            [p_b9 - r_dir9 * 0.010, p_b9 + r_dir9 * len_r9],
            0.014, 0.003, m_gold, n=8, rows=5, rigid_joint="Head",
        ))
    halo_pts9 = [
        a_h + (b_h - a_h) * (0.78 + 0.36 * math.sin(th)) + lf_h * (0.145 * math.cos(th)) + bk_h * 0.026
        for th in np.linspace(-0.12 * math.pi, 1.12 * math.pi, 15)
    ]
    halo9 = tube(f"whl_{s}_archdir_halo", halo_pts9, [0.012, 0.012], m_gold, n=10, rigid_joint="Head")
    items.append(_whl_compile(f"whl_{s}_arch_director_crown", "Arch-Director Sovereign Porcelain Death-Mask & Five-Ray Broken-Wheel Crown", "head",
                              [dome9, mask9, *opt9, *rays9, halo9], covers_hair=True, covers_face=True))

    cuir9, cuir9_ov = pf.forged_cuirass(
        f"whl_{s}_archdir_cuir", m_porc_gold, trim_paint=m_gold,
        style="ancient_hex", z_top=core.TOP - 0.012, z_bot=core.WAIST - 0.048, ease=0.022, keel=0.018, plackart=True,
    )
    _tag_stencil(cuir9, "WHEEL-00", "#1c2128", u_center=0.50, mirror_u=True)
    cuir9_pts = [cuir9, *_flat(cuir9_ov(cuir9))]
    col9 = stand_collar(f"whl_{s}_archdir_col", m_gold, high=0.021)
    col9.role = "band"
    gor9 = _tag_pbr(_proud_gorget(f"whl_{s}_archdir_gor", 0.118, m_gold, [cuir9], drop=0.096, scallop=0.015), pattern="ancient/baroque-scroll")
    ep9 = _high_cyber_epaulettes(f"whl_{s}_archdir", m_gold, [cuir9, gor9], lift=0.030, span_x=0.082)
    sa9 = _tag_pbr(_proud_sash(f"whl_{s}_archdir_sa", m_gold, [*cuir9_pts, gor9], flip_side=False, width=0.052, clearance=0.0105), pattern="ancients/glyph-band")
    sb9 = _tag_pbr(_proud_sash(f"whl_{s}_archdir_sb", m_porc_gold, [*cuir9_pts, gor9, sa9], flip_side=True, width=0.052, clearance=0.0120), pattern="ancient/baroque-scroll")
    belt9 = _proud_belt(f"whl_{s}_archdir_belt", core.WAIST - 0.046, core.WAIST + 0.030, m_gold, [*cuir9_pts, sa9, sb9])
    heart9 = _tag_pbr(_centerline_disc(f"whl_{s}_archdir_heart", core.CHEST + 0.016, 0.042, m_cyan, [*cuir9_pts, gor9, sa9, sb9], thick=0.014), emissive="#54e8ff", emissive_energy=3.2)
    bus9_outer = _fourarm_busbar_sockets(f"whl_{s}_archdir_bus", m_gold, cuir9_pts, radius=0.040)
    bus9_core = _tag_pbr(_fourarm_busbar_sockets(f"whl_{s}_archdir_glow", m_cyan, cuir9_pts, radius=0.022), emissive="#54e8ff", emissive_energy=2.5)
    items.append(_whl_compile(f"whl_{s}_arch_director_regalia", "Arch-Director Sovereign Porcelain-and-Gold 4-Arm Neural-Busbar Regalia", "torso",
                              [*cuir9_pts, col9, gor9, *ep9, sa9, sb9, belt9, heart9, *bus9_outer, *bus9_core]))

    items.append(_whl_compile(f"whl_{s}_arch_director_talons", "Arch-Director Sovereign White-Porcelain & 24k-Gold Neural Cyber-Talons", "gloves",
                              _whl_cyber_talon_gloves(f"whl_{s}_arch_director_talons", m_porc_gold, m_gold, m_porc_pure, conduit_paint=m_cyan, f0=0.44)))

    sk9 = _tag_pbr(torso_tube(f"whl_{s}_archdir_sk", core.ANKLE + 0.06, core.WAIST + 0.020, 0.026, m_porc_gold, n=48, rows=18,
                              hang_from=core.WAIST - 0.02, flare=0.095), pattern="ancient/baroque-scroll")
    tas9 = _flat(pf.forged_tassets(f"whl_{s}_archdir_tas", m_gold, trim_paint=m_porc_pure, lames=4, ease=0.032))
    items.append(_whl_compile(f"whl_{s}_arch_director_vesture", "Arch-Director Sovereign Porcelain, Gold-Tasset & Baroque Continuum Vesture", "legs",
                              [sk9, *tas9], legged=False))

    items.append(_whl_compile(f"whl_{s}_arch_director_sabatons", "Arch-Director Forged White-Porcelain & 24k-Gold Sabatons", "feet",
                              pf.forged_greaves_and_sabatons(f"whl_{s}_arch_director_sabatons", m_porc_pure, trim_paint=m_gold, boot_leather_paint=m_void_a)))

    pads9, mnt9 = _dorsal_pad(f"whl_{s}_arch_director_spindle", m_gold, size=(0.21, 0.046, 0.25), host_torso=[*cuir9_pts, gor9, sa9, sb9])
    throne9, ct9 = _dorsal_box(f"whl_{s}_archdir_throne", mnt9, dz=0.0, dx=0.0, width=0.20, height=0.26, depth=0.086, paint=m_porc_gold)
    _tag_stencil(throne9, "WHEEL-00", "#1c2128", u_center=0.25, mirror_u=True)
    vat_l9, _ = _mount_blob_on_pad(f"whl_{s}_archdir_vat_L", mnt9, dz=0.01, dx=-0.080, size=(0.076, 0.078, 0.23), paint=m_biogel)
    vat_r9, _ = _mount_blob_on_pad(f"whl_{s}_archdir_vat_R", mnt9, dz=0.01, dx=0.080, size=(0.076, 0.078, 0.23), paint=m_biogel)
    _tag_pbr([vat_l9, vat_r9], emissive="#4cf2b8", emissive_energy=1.5)
    wheel_outer9 = [
        ct9 + BACK_DIR * 0.036 + np.array([0.175 * math.cos(th), 0.0, 0.06 + 0.175 * math.sin(th)])
        for th in np.linspace(-0.08 * math.pi, 1.68 * math.pi, 20)
    ]
    wheel_inner9 = [
        ct9 + BACK_DIR * 0.032 + np.array([0.125 * math.cos(th), 0.0, 0.06 + 0.125 * math.sin(th)])
        for th in np.linspace(0.05 * math.pi, 1.55 * math.pi, 16)
    ]
    arc_out9 = tube(f"whl_{s}_archdir_wout", wheel_outer9, [0.016, 0.016], m_gold, n=10, rigid_joint="Spine2")
    arc_in9 = tube(f"whl_{s}_archdir_win", wheel_inner9, [0.011, 0.011], m_porc_pure, n=10, rigid_joint="Spine2")
    spokes9 = [
        tube(
            f"whl_{s}_archdir_spk_{ks}",
            [
                ct9 + BACK_DIR * 0.034 + np.array([0.048 * math.cos(ang_s), 0.0, 0.06 + 0.048 * math.sin(ang_s)]),
                ct9 + BACK_DIR * 0.035 + np.array([0.172 * math.cos(ang_s), 0.0, 0.06 + 0.172 * math.sin(ang_s)]),
            ],
            [0.008, 0.007], m_gold, n=8, rigid_joint="Spine2",
        )
        for ks, ang_s in enumerate((0.15 * math.pi, 0.50 * math.pi, 0.85 * math.pi, 1.25 * math.pi))
    ]
    orb9 = _tag_pbr(rosette(f"whl_{s}_archdir_orb", ct9 + BACK_DIR * 0.044 + np.array([0.0, 0.0, 0.04]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                            0.054, m_cyan, n=18, thick=0.022, rigid_joint="Spine2"), emissive="#54e8ff", emissive_energy=3.2)
    items.append(_whl_compile(f"whl_{s}_arch_director_spindle", "Arch-Director Sovereign Double Broken-Wheel Continuum Spindle & Cryo-Biogel Ark", "back",
                              [*pads9, *_lock_dorsal([throne9, vat_l9, vat_r9, arc_out9, arc_in9, *spokes9, orb9])]))

    assert len(items) == 54, f"Expected 54 Wheel pieces for sex={s}, got {len(items)}"
    return items


def _outfits_for(s: str) -> Dict[str, Dict[str, Any]]:
    return {
        "archivist": {
            "head":   f"whl_{s}_archivist_cowl",
            "torso":  f"whl_{s}_archivist_vestment",
            "gloves": f"whl_{s}_archivist_talons",
            "legs":   f"whl_{s}_archivist_skirt",
            "feet":   f"whl_{s}_archivist_buskins",
            "back":   f"whl_{s}_archivist_stack",
            "hold":   {"R": "soundgrid_stylus", "L": "abacus_ledger"},
        },
        "conduit": {
            "head":   f"whl_{s}_conduit_mitre",
            "torso":  f"whl_{s}_conduit_harness",
            "gloves": f"whl_{s}_conduit_claws",
            "legs":   f"whl_{s}_conduit_breeches",
            "feet":   f"whl_{s}_conduit_sabatons",
            "back":   f"whl_{s}_conduit_capacitor",
            "hold":   {"R": "msh_yusar_voltaic_ley_rifle"},
        },
        "cryo_stasis_warden": {
            "head":   f"whl_{s}_cryo_helm",
            "torso":  f"whl_{s}_cryo_cuirass",
            "gloves": f"whl_{s}_cryo_gauntlets",
            "legs":   f"whl_{s}_cryo_cuisses",
            "feet":   f"whl_{s}_cryo_boots",
            "back":   f"whl_{s}_cryo_manifold",
            "hold":   {"R": "msh_ancient_pneumatic_harpoon_rifle"},
        },
        "telemetry_augur": {
            "head":   f"whl_{s}_augur_oculus",
            "torso":  f"whl_{s}_augur_mantle",
            "gloves": f"whl_{s}_augur_gloves",
            "legs":   f"whl_{s}_augur_robe_legs",
            "feet":   f"whl_{s}_augur_greaves",
            "back":   f"whl_{s}_augur_dish",
            "hold":   {"R": "brass_astrolabe"},
        },
        "isotope_bus_weaver": {
            "head":   f"whl_{s}_weaver_hood",
            "torso":  f"whl_{s}_weaver_coat",
            "gloves": f"whl_{s}_weaver_tongs",
            "legs":   f"whl_{s}_weaver_trousers",
            "feet":   f"whl_{s}_weaver_treads",
            "back":   f"whl_{s}_weaver_spool",
            "hold":   {"R": "relic_futuristic_carbine"},
        },
        "phylactery_custodian": {
            "head":   f"whl_{s}_custodian_casque",
            "torso":  f"whl_{s}_custodian_lorica",
            "gloves": f"whl_{s}_custodian_vambraces",
            "legs":   f"whl_{s}_custodian_tassets",
            "feet":   f"whl_{s}_custodian_sabatons",
            "back":   f"whl_{s}_custodian_shrine",
            "hold":   {"R": "msh_lich_voltaic_phylactery_crozier", "L": "msh_yusar_pallid_aegis"},
        },
        "hierophant": {
            "head":   f"whl_{s}_hierophant_tiara",
            "torso":  f"whl_{s}_hierophant_dalmatic",
            "gloves": f"whl_{s}_hierophant_manicles",
            "legs":   f"whl_{s}_hierophant_train",
            "feet":   f"whl_{s}_hierophant_calcei",
            "back":   f"whl_{s}_hierophant_wheel",
            "hold":   {"R": "msh_lich_voltaic_phylactery_crozier"},
        },
        "wheel_prime_director": {
            "head":   f"whl_{s}_director_crown",
            "torso":  f"whl_{s}_director_aegis",
            "gloves": f"whl_{s}_director_talons",
            "legs":   f"whl_{s}_director_vesture",
            "feet":   f"whl_{s}_director_sabatons",
            "back":   f"whl_{s}_director_continuum",
            "hold":   {"R": "msh_lich_voltaic_phylactery_crozier", "L": "iridescent_opal_prism"},
        },
        "hero_arch_director_of_wheel": {
            "head":   f"whl_{s}_arch_director_crown",
            "torso":  f"whl_{s}_arch_director_regalia",
            "gloves": f"whl_{s}_arch_director_talons",
            "legs":   f"whl_{s}_arch_director_vesture",
            "feet":   f"whl_{s}_arch_director_sabatons",
            "back":   f"whl_{s}_arch_director_spindle",
            "hold":   {"R": "msh_lich_voltaic_phylactery_crozier", "L": "msh_yusar_pallid_aegis"},
        },
    }


def _build_people_entry() -> Dict[str, Any]:
    return {
        "id": "cyberliches",
        "name": "Cyberliches (Wheel)",
        "godot_native": True,
        "note": (
            "Post-human 4-arm *Unleft* cybernetic ancients of Wheel (405, 886) on the NW edge of Ancient's Valley "
            "(120 souls @ 0.15x metabolic cal-eq; Ruling #53): desiccated ash-pallor pre-Cataclysm technocrats "
            "sustained by dorsal life-support manifolds, smooth white porcelain death-masks, cryo-biogel cells, "
            "pre-Cataclysm English technical stencils, and quad bronze cybernetic arms (`mod_arms_cyber_up` + "
            "`mod_arms_cyber`, 8 crowd tiers + `hero_arch_director_of_wheel` = 108 pieces)."
        ),
        "mods": ["mod_arms_cyber_up", "mod_arms_cyber"],
        "ancestry": {
            "african":   [0.15, 0.40],
            "asian":     [0.30, 0.60],
            "caucasian": [0.20, 0.50],
        },
        "skin": ["#c2c0ba", "#a4a29c", "#86847e"],
        "hair": ["#d8d6d0", "#b4b2ac", "#7a7874", "#262422"],
        "eyes": ["#6aa8b8", "#8ac0cc", "#c8963e"],
        "grey": 0.20,
        "beard": 0.0,
        "morph": {
            "age":    [0.55, 1.00],
            "weight": [-1.00, -0.55],
            "muscle": [-0.60, -0.10],
        },
        "styles": {
            "male":   ["short02", "ponytail01"],
            "female": ["short03", "braid01"],
        },
        "tiers": WHL_TIERS,
        "tier_labels": WHL_TIER_LABELS,
        "outfits": {
            "male":   _outfits_for("m"),
            "female": _outfits_for("f"),
        },
    }


def _verify_compiled_items(items: Sequence[Dict[str, Any]]) -> None:
    for it in items:
        assert it["id"].startswith("whl_"), f"Non-whl ID: {it['id']}"
        gp = GODOT_CHAR_DIR / it["glb"]
        assert gp.exists(), f"Missing GLB: {gp}"
        if it["slot"] == "torso":
            assert int(it.get("arms", 2)) == 4, f"4-arm Wheel torso {it['id']} missing arms=4!"
        j, b = glbio.read_glb(gp.read_bytes())
        pr = j["meshes"][0]["primitives"][0]
        at = pr["attributes"]
        assert "TEXCOORD_1" in at, f"{it['id']} missing UV2 TEXCOORD_1!"
        if it["slot"] != "head" and j.get("skins"):
            jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in j["skins"][0]["joints"]]
            bad_j = [idx for idx, nm in enumerate(jnames) if nm == "Head" or nm.startswith("Head") or nm.startswith("face_")]
            if bad_j:
                JJ = glbio.accessor(j, b, at["JOINTS_0"])
                WW = glbio.accessor(j, b, at["WEIGHTS_0"])
                leaks = int((np.isin(JJ, bad_j) & (WW > 0)).any(axis=1).sum())
                assert leaks == 0, f"{it['id']} ({it['slot']}) has {leaks} Head/face_* leaked vertices!"


def main() -> None:
    t0 = time.perf_counter()
    props_db = json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))
    raw_props = props_db.get("props", props_db)
    valid_props = set(raw_props.keys()) if isinstance(raw_props, dict) else {p["id"] for p in raw_props}

    with whl_motif_scope():
        print("[cyberliches_native] Compiling 54 mpfb_male Wheel 4-Arm Cyberlich garments (9 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_cyberliches_for_sex("m")

        print("[cyberliches_native] Compiling 54 mpfb_female Wheel 4-Arm Cyberlich garments (9 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_cyberliches_for_sex("f")

    people_entry = _build_people_entry()
    pos_tiers = [(t, Decimal(str(w))) for t, w in people_entry["tiers"] if Decimal(str(w)) > 0]
    zero_tiers = [(i, t, Decimal(str(w))) for i, (t, w) in enumerate(people_entry["tiers"]) if Decimal(str(w)) == 0]
    pos_sum = sum(w for _, w in pos_tiers)
    assert pos_sum == Decimal("1.00") or pos_sum == Decimal("1.000000"), f"Positive tier shares sum to {pos_sum} != 1.0!"
    assert len(zero_tiers) == 1 and zero_tiers[0][0] == len(people_entry["tiers"]) - 1 and zero_tiers[0][1] == "hero_arch_director_of_wheel"
    assert len(male_items) == 54 and len(female_items) == 54, f"Expected 54M+54F, got {len(male_items)}M+{len(female_items)}F!"

    _verify_compiled_items(male_items)
    _verify_compiled_items(female_items)

    m_ids = {it["id"]: it["slot"] for it in male_items}
    f_ids = {it["id"]: it["slot"] for it in female_items}
    for sex_key, id_map in (("male", m_ids), ("female", f_ids)):
        assert len(people_entry["outfits"][sex_key]) == 9
        for tid, outf in people_entry["outfits"][sex_key].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                assert gid in id_map and id_map[gid] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
                assert gid.startswith("whl_"), f"Borrowed non-whl garment {gid} in {sex_key}.{tid}.{sl}!"
            for hk in ("R", "L"):
                if hk in outf.get("hold", {}):
                    pid = outf["hold"][hk]
                    assert pid in valid_props, f"Unverified prop {pid} in {sex_key}.{tid}!"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="cyberliches",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
