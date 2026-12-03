"""Godot-Native Ancient's Valley Cyber-Thralls & True-Heir Revenants Kit (`ancients_valley_native.py`).

Builds the complete 100% Godot-native v2 `ancients_valley` cultural kit directly into
`godot/data/characters/`:
  - 8 symmetric M+F tiers x 6 slots = 96 rigged 1K PBR + `UV2` beveled garments
    (`48` `mpfb_male` + `48` `mpfb_female` `anv_{m,f}_*.{glb,gshapes.bin}`)
  - Zero `Head` / `face_*` bone-weight leaks on any non-`head` slot
  - Crisp un-mirrored salvaged Ancient chassis stencils & etched True-Heir metallic circuit reliefs
  - Exact `Decimal("1.000000")` positive crowd tier share sum
  - Isolated culture manifest (`godot/tools/godot_native_garments/out/ancients_valley_manifest.json`)
  - Zero files touched in `core/charactermodels/`.

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/ancients_valley_native.py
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
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image, ImageDraw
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

import compiler as _compiler
from compiler import (
    compile_godot_garment,
    register_palette,
    srgb_hex_to_lin,
    write_culture_manifest,
)
import glbio
from garments import core
from garments import paint as paint_mod
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame
from garments.paint import P, B, PN, leathery
from garments.types.torso import torso_tube, stand_collar, collar_disc, band
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import head_landmarks_exact, horn
from garments.types.accoutrements import blob, tube as _acc_tube, rosette
from garments.types import plate_forge as pf


BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# 1. ANCIENT'S VALLEY (`ancients_valley`) PALETTE & PATTERN BINDINGS
# ===========================================================================================================
ANV_PALETTE_HEX: Dict[str, str] = {
    # Spliced Thrall Salvage, Rust, Putty & Biogel
    "anv_rust_iron":     "#5e3120",
    "anv_dark_rust":     "#381d14",
    "anv_slag_steel":    "#3b4046",
    "anv_gunmetal":      "#262a30",
    "anv_soot_black":    "#16181c",
    "anv_putty_graft":   "#9e9383",
    "anv_pigskin":       "#574132",
    "anv_tar_apron":     "#222528",
    "anv_hazard_ochre":  "#c68b24",
    "anv_crimson_vial":  "#d62420",
    "anv_biogel_green":  "#288264",
    "anv_biogel_bright": "#52f5b4",
    "anv_censer_lime":   "#9be838",
    # True-Heir Metallic Castes (Bronze/Gunmetal, Silver, Solar-Gold)
    "anv_heir_bronze":   "#a8723e",
    "anv_heir_verdigris":"#3c6e62",
    "anv_heir_silver":   "#c8d0da",
    "anv_heir_platinum": "#8e98a6",
    "anv_heir_gold":     "#e2b448",
    "anv_heir_deepgold": "#9e7422",
    "anv_heir_porcelain":"#eae7df",
    "anv_heir_void":     "#1b2029",
    "anv_heir_cyan":     "#4ce8ff",
}

ANV_PATTERNS: Dict[str, str] = {
    "anv_glyph_a":     "ancients/glyph-band",
    "anv_glyph_b":     "ancients/glyph-band-b",
    "anv_baroque":     "ancient/baroque-scroll",
    "anv_hex_grille":  "pylon/hex-grille",
    "anv_bezel_trim":  "pylon/tombstone-bezel-trim",
    "anv_caution":     "pylon/caution-legion-stencil",
    "anv_shipbreaker": "bandits/shipbreaker-riveted-patchwork",
}
_ANV_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 512:
        return rp
    return None


def verify_anv_patterns() -> None:
    for k, rel in ANV_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None or rp.stat().st_size < 2048:
            raise FileNotFoundError(f"Missing/unpulled Valley pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_anv_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.28) -> np.ndarray:
    if key not in _ANV_MOTIF_CACHE:
        rel = ANV_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _ANV_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _ANV_MOTIF_CACHE[key]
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


# Crisp 3x5 vector block glyphs for salvaged pre-Cataclysm Ancient chassis markings (permitted by In-World Script Law)
_GLYPH_3X5: Dict[str, Tuple[int, ...]] = {
    "A": (0b010, 0b101, 0b111, 0b101, 0b101),
    "B": (0b110, 0b101, 0b110, 0b101, 0b110),
    "C": (0b011, 0b100, 0b100, 0b100, 0b011),
    "D": (0b110, 0b101, 0b101, 0b101, 0b110),
    "E": (0b111, 0b100, 0b110, 0b100, 0b111),
    "G": (0b011, 0b100, 0b101, 0b101, 0b011),
    "H": (0b101, 0b101, 0b111, 0b101, 0b101),
    "I": (0b111, 0b010, 0b010, 0b010, 0b111),
    "L": (0b100, 0b100, 0b100, 0b100, 0b111),
    "N": (0b101, 0b111, 0b111, 0b101, 0b101),
    "O": (0b010, 0b101, 0b101, 0b101, 0b010),
    "P": (0b110, 0b101, 0b110, 0b100, 0b100),
    "R": (0b110, 0b101, 0b110, 0b101, 0b101),
    "S": (0b011, 0b100, 0b010, 0b001, 0b110),
    "T": (0b111, 0b010, 0b010, 0b010, 0b010),
    "U": (0b101, 0b101, 0b101, 0b101, 0b010),
    "V": (0b101, 0b101, 0b101, 0b101, 0b010),
    "0": (0b111, 0b101, 0b101, 0b101, 0b111),
    "1": (0b010, 0b110, 0b010, 0b010, 0b111),
    "2": (0b110, 0b001, 0b010, 0b100, 0b111),
    "3": (0b110, 0b001, 0b010, 0b001, 0b110),
    "4": (0b101, 0b101, 0b111, 0b001, 0b001),
    "5": (0b111, 0b100, 0b110, 0b001, 0b110),
    "7": (0b111, 0b001, 0b010, 0b010, 0b010),
    "9": (0b111, 0b101, 0b111, 0b001, 0b110),
    "-": (0b000, 0b000, 0b111, 0b000, 0b000),
}


def _render_salvage_stencil_mask(sh_h: int, W: int, label: str, u_center: float = 0.50, mirror_u: bool = True) -> np.ndarray:
    """Render an un-mirrored salvaged Ancient chassis block stencil + hazard chevron bar into `(sh_h, W)`."""
    im = Image.new("L", (W, sh_h), 0)
    dr = ImageDraw.Draw(im)
    bw = max(64, int(W * 0.22))
    bh = max(14, int(sh_h * 0.22))
    x0 = int(u_center * W - bw * 0.5)
    y0 = int(sh_h * 0.34)
    cell = max(2, min(bw // max(1, len(label) * 4), bh // 7))
    tot_w = len(label) * 4 * cell
    sx = x0 + (bw - tot_w) // 2
    sy = y0 + max(2, (bh - 5 * cell) // 2)
    # Hazard frame ticks
    dr.rectangle([sx - 3 * cell, sy - 2 * cell, sx + tot_w + 2 * cell, sy - cell], fill=210)
    dr.rectangle([sx - 3 * cell, sy + 6 * cell, sx + tot_w + 2 * cell, sy + 7 * cell], fill=210)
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
        # `torso_tube` wraps clockwise (`u` decreases left-to-right across `-Y` front) -> flip local strip around `u_center`!
        c_px = int(round(u_center * W))
        hw = min(c_px, W - c_px, bw // 2 + 6 * cell)
        if hw > 4:
            arr[:, c_px - hw:c_px + hw] = arr[:, c_px - hw:c_px + hw][:, ::-1]
    return arr


@contextmanager
def anv_motif_scope():
    verify_anv_patterns()
    register_palette(ANV_PALETTE_HEX)
    orig_motif = paint_mod.motif
    orig_synth = _compiler.synthesize_godot_native_pbr_atlas

    def _wrapped_motif(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in ANV_PATTERNS:
            return _sample_anv_motif(base, w, h, fg, bg, aspect=aspect)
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
            st_cfg = (getattr(p, "pbr", None) or {}).get("salvage_stencil")
            if st_cfg:
                touched = True
                lbl, hx_col = st_cfg
                mask = _render_salvage_stencil_mask(sh_h, W, lbl, u_center=0.50, mirror_u=True)
                col_lin = np.asarray(srgb_hex_to_lin(hx_col), dtype=np.float32)
                m3 = (mask * 0.86)[..., None]
                alb[y0:y0 + sh_h] = np.clip(alb[y0:y0 + sh_h] * (1.0 - m3) + col_lin[None, None, :] * m3, 0.0, 1.0)
                rgh_1k[y0:y0 + sh_h] = np.where(mask > 0.25, 0.62, rgh_1k[y0:y0 + sh_h])
                met_1k[y0:y0 + sh_h] = np.where(mask > 0.25, 0.08, met_1k[y0:y0 + sh_h])
                st_nrm = _compiler._sobel_height_to_normal(mask * 0.35, strength=2.2)
                nrm_xyz[y0:y0 + sh_h] = _compiler._blend_rnm(nrm_xyz[y0:y0 + sh_h], st_nrm, 0.55)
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

    paint_mod.motif = _wrapped_motif
    _compiler.synthesize_godot_native_pbr_atlas = _wrapped_synth
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        _compiler.synthesize_godot_native_pbr_atlas = orig_synth


# ===========================================================================================================
# 2. GEOMETRY, HEAD-WEIGHT SANITIZER & LAYER-AUDIT SAFE HELPERS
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
        aa_ext = np.concatenate([aa[ord_a] - 2.0 * math.pi, aa[ord_a], aa[ord_a] + 2.0 * math.pi])
        rr_ext = np.tile(rr[ord_a], 3)
        r_prof[idx_r] = np.interp(ang_grid, aa_ext, rr_ext)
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
        r0 = (1.0 - ta) * r_prof[i_lo, j0] + ta * r_prof[i_lo, j1]
        r1 = (1.0 - ta) * r_prof[i_hi, j0] + ta * r_prof[i_hi, j1]
        return (1.0 - tz) * r0 + tz * r1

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
        P_top = sp.P[:min(5, sp.P.shape[0])]
        P_w = np.concatenate([P_top, P_top[:, :1]], axis=1)
        chunks_s.extend([P_top.reshape(-1, 3), (0.5 * (P_w[:, :-1] + P_w[:, 1:])).reshape(-1, 3)])
        for ur_s in (0.25, 0.50, 0.75):
            Pr_s = (1.0 - ur_s) * P_w[:-1] + ur_s * P_w[1:]
            chunks_s.append(Pr_s[:, :-1].reshape(-1, 3))
            chunks_s.append((0.5 * (Pr_s[:, :-1] + Pr_s[:, 1:])).reshape(-1, 3))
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


def _anv_sleeves(gid: str, paint: Any, ease: float = 0.015, ease_end: float = 0.0078, f_end: float = 0.84, rows: int = 14) -> List[Part]:
    out = []
    for side in (L, R):
        a, e, h = J(side + "Arm"), J(side + "ForeArm"), J(side + "Hand")
        path = [a, e, e + (h - e) * f_end] if f_end > 0.52 else [a, a + (e - a) * (f_end / 0.50)]
        out.append(limb_tube(
            f"{gid}_slv_{side[0]}", None, None, ease, paint, n=28, rows=rows,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.135, role="sleeve", side=side[0],
        ))
    return out


def _proud_gorget(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.088, scallop: float = 0.0, clearance: float = 0.0098) -> Part:
    sh = collar_disc(name, min(float(width), 0.120), paint, drop=min(float(drop), 0.100),
                     rows=9, n=52, scallop=scallop, ease=0.022)
    sh.P[0, :, 2] = np.minimum(sh.P[0, :, 2] + 0.002, core.TOP - 0.012)
    sh.P[1, :, 2] = np.minimum(sh.P[1, :, 2] + 0.001, core.TOP - 0.014)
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
                        sh.P[r_i, c_i, 2] = min((core.TOP + 0.12 - float(hd)) + 0.022, core.TOP - 0.012)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.040]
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
    sh.role = "band"
    return sh


def _proud_sash(name: str, paint: Any, host_parts: Any, flip_side: bool = False, width: float = 0.056, clearance: float = 0.0098) -> Part:
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    if flip_side:
        s.P[..., 0] *= -1.0
        s.P = s.P[:, ::-1, :]
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.040]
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
    s.role = "band"
    return s


def _proud_belt(name: str, z_bot: float, z_top: float, paint: Any, host_parts: Any, clearance: float = 0.0094) -> Part:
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


def _centerline_disc(name: str, z_pos: float, radius: float, paint: Any, host_parts: Any, x_off: float = 0.0) -> Part:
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
    p_ctr = np.array([tx, y_front - 0.0036, float(z_pos)], dtype=np.float64)
    pt = rosette(name, p_ctr, n_out, side_v, float(radius), paint, n=16, thick=0.012, rigid_joint="Spine2")
    pt.role = "band"
    pt.no_conform = True
    return pt


def _anv_pauldrons(gid: str, paint_r: Any, paint_l: Any, host_parts: Any, lift_r: float = 0.026, lift_l: float = 0.026) -> List[Part]:
    surf = _dense_surface_pts(host_parts)
    out = []
    for sgn, tag, pnt, lift in ((-1.0, "R", paint_r, lift_r), (1.0, "L", paint_l, lift_l)):
        arm_j = ("Right" if sgn < 0 else "Left") + "Arm"
        sh_j = J(arm_j)
        x_in = sgn * max(0.108, abs(float(sh_j[0])) - 0.058)
        x_out = sgn * (abs(float(sh_j[0])) + 0.038)
        z_anchor = float(sh_j[2]) + 0.018
        if surf is not None and len(surf):
            m = (np.abs(surf[:, 0] - x_in) <= 0.024) & (np.abs(surf[:, 1]) <= 0.055) & (surf[:, 2] >= core.SHOULDER - 0.03)
            if m.any():
                z_anchor = min(float(surf[m, 2].max()) - 0.002, core.TOP - 0.016)
        R_p, C_p = 6, 9
        Q = np.zeros((R_p, C_p, 3), dtype=np.float64)
        xs = np.linspace(x_in, x_out, R_p)
        ys = np.linspace(-0.062, 0.062, C_p)
        for ri, xv in enumerate(xs):
            u = ri / float(R_p - 1)
            arch_z = z_anchor + float(lift) * math.sin(math.pi * (0.18 + 0.72 * u)) - 0.012 * u
            for cj, yv in enumerate(ys):
                vy = yv / 0.062
                Q[ri, cj] = [xv, yv * (1.0 - 0.14 * u), arch_z - 0.018 * (vy * vy)]
        ep = pf.solidify_plate_grid(
            f"{gid}_pauldron_{tag}", Q, pnt,
            ref_origin=np.array([0.5 * (x_in + x_out), 0.0, z_anchor - 0.08]),
            thick=0.0044, rim_lip=0.0018, rigid_joint=arm_j, role="band", no_conform=True,
        )
        out.append(ep)
    return out


def _anv_cyber_gloves(
    gid: str,
    cuff_paint: Any,
    hand_paint: Any,
    finger_paint: Any,
    claw_tips: bool = True,
    piston_paint: Optional[Any] = None,
    f0: float = 0.44,
) -> List[Part]:
    raw = list(full_gloves(gid, cuff_paint, hand_paint, finger_paint=finger_paint, f0=f0, ease=0.0155))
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
                    c28.P[r_i] = ctr + d * ((nrm + 0.0073) / np.maximum(nrm, 1e-6))
            pts.append(c28)
            if piston_paint is not None:
                rail_pts = []
                for r_k in (1, 3, 5, 7):
                    row_v = c28.P[min(r_k, R_c - 2)]
                    idx_top = int(np.argmax(row_v[:, 2] - 0.35 * np.abs(row_v[:, 1])))
                    ctr_k = row_v.mean(axis=0)
                    v_top = row_v[idx_top] - ctr_k
                    v_top /= max(float(np.linalg.norm(v_top)), 1e-6)
                    rail_pts.append(row_v[idx_top] + v_top * 0.0040)
                p_rod = tube(f"{gid}_piston_{s_tag}", rail_pts, [0.0080, 0.0065], piston_paint, n=8,
                             rigid_joint=("Left" if side == L else "Right") + "ForeArm")
                p_rod.role = "cuff"
                p_rod.side = s_tag
                pts.append(p_rod)
        elif "_palm_" in nm:
            for r_i in (0, 1, 2):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + 0.0040) / np.maximum(nrm, 1e-6))
            pts.append(pt)
        elif "_finger_" in nm and claw_tips:
            Rf = pt.P.shape[0]
            if Rf >= 4:
                c_pen = pt.P[-2].mean(axis=0)
                c_tip = pt.P[-1].mean(axis=0)
                d_ext = c_tip - c_pen
                d_ext /= max(float(np.linalg.norm(d_ext)), 1e-6)
                pt.P[-2] = c_pen + (pt.P[-2] - c_pen) * 0.65
                pt.P[-1] = c_tip + d_ext * 0.0085 + (pt.P[-1] - c_tip) * 0.20
            pts.append(pt)
        else:
            pts.append(pt)
    return pts


def _anv_trousers(gid: str, paint: Any, ease: float = 0.012, ease_end: float = 0.0078, bag: float = 0.006) -> List[Part]:
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=core.ANKLE + 0.026, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _anv_boots(gid: str, sole_paint: Any, shaft_paint: Any, cuff_paint: Any = None, top: float = 0.38) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=0.0094, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.000)
    return bt


def _spherical_skull_dome(
    name: str,
    paint: Any,
    f_brow: float = 0.66,
    f_low: float = -0.09,
    ease: float = 0.0175,
    crown_lift: float = 0.0180,
    rows: int = 16,
    n: int = 40,
) -> Part:
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.12, 0.66)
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
            if phi < 0.04:
                z_cur = float(c_sph[2]) + math.tan(phi) * r_eq[j] if phi > -0.65 else (float(rim_pts[j, 2]) + (float(c_sph[2]) - float(rim_pts[j, 2])) * (u / 0.45))
                z_cur = max(float(rim_pts[j, 2]), min(float(c_sph[2]) + 0.008, z_cur))
                f_eqv = (z_cur - float(a[2])) / max(float(b[2] - a[2]), 0.16)
                c_ray = a + (b - a) * max(f_eqv, 0.18)
                hh = first_hit(c_ray, d)
                rr = (float(hh) if (hh is not None and 0.040 < hh < 0.155) else (r_eq[j] - ease_use)) + ease_use
                pt = np.array([float(c_sph[0]), float(c_sph[1]), z_cur]) + d * rr
            else:
                u_sph = d * math.cos(phi) + up * math.sin(phi)
                u_sph /= max(float(np.linalg.norm(u_sph)), 1e-9)
                hs = first_hit(c_sph, u_sph)
                rs_base = float(hs) if (hs is not None and 0.045 < hs < 0.165) else (r_eq[j] - ease_use)
                s_top = math.sin(phi) ** 2
                clr_s = (1.0 - s_top) * ease_use + s_top * min(float(crown_lift), 0.0185)
                pt = c_sph + u_sph * (rs_base + clr_s)
            if float(pt[2]) > z_cap_max:
                pt[2] = z_cap_max
            Q[i, j] = pt

    Q[-1] = apex + (Q[-1] - apex) * 0.05
    Q[-1, :, 2] = np.minimum(Q[-1, :, 2], z_cap_max)
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")


def _thrall_visor_plate(name: str, paint: Any, f_top: float = 0.68, f_bot: float = -0.08) -> Tuple[Part, np.ndarray]:
    a, b, up, bk, left = head_frame()
    a = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    b = np.array([0.0, float(b[1]), float(b[2])], dtype=np.float64)
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    R_v, C_v = 13, 25
    Q = np.zeros((R_v, C_v, 3), dtype=np.float64)
    az_vals = np.linspace(-0.52 * math.pi, 0.52 * math.pi, C_v)
    for ri in range(R_v):
        vf = ri / float(R_v - 1)
        f_cur = f_top * (1.0 - vf) + f_bot * vf
        c_ax = a + up * (f_cur * h_span)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            h_hit = (0.30 - float(t_in)) if t_in is not None else None
            r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.190) else 0.112
            jaw_bulge = 0.0085 * math.exp(-(((vf - 0.72) / 0.18) ** 2)) * (max(0.0, math.cos(az)) ** 1.6)
            Q[ri, cj] = c_ax + d_r * (r_skin + 0.0195 + jaw_bulge)
    hc = a + up * (0.50 * h_span)
    sol = pf.solidify_plate_grid(name, Q, paint, ref_origin=hc, thick=0.0044, rim_lip=0.0018, rigid_joint="Head")
    return sol, Q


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


def _anv_compile(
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
        pbr_d["disable_auto_band_metal"] = True
        pt.pbr = pbr_d
    clamp_non_head_parts_z(flat_pts, slot)
    ent = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture="ancients_valley",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    strip_non_head_bone_weights(GODOT_CHAR_DIR / ent["glb"], slot)
    return ent


# ===========================================================================================================
# 3. EIGHT SYMMETRIC M+F ANCIENT'S VALLEY TIERS (`96` PIECES = `48M + 48F`, `anv_{m,f}_*`)
# ===========================================================================================================
ANV_TIERS: List[List[Any]] = [
    ["valley_thrall_harvester",  0.19],
    ["valley_thrall_crusher",    0.16],
    ["biogel_vat_tender",        0.15],
    ["defoliant_censer_stalker", 0.13],
    ["slag_conduit_dragger",     0.12],
    ["valley_thrall_revenant",   0.10],
    ["silver_heir_sentinel",     0.09],
    ["golden_heir_archon",       0.06],
]

ANV_TIER_LABELS: Dict[str, str] = {
    "valley_thrall_harvester":  "Ancient's Valley Spliced Harvester Cyber-Thrall",
    "valley_thrall_crusher":    "Ancient's Valley Asymmetric Crusher Cyber-Brute",
    "biogel_vat_tender":        "Ancient's Valley Biogel-Vat Splicer & Nutrient Tender",
    "defoliant_censer_stalker": "Ancient's Valley Defoliant-Censer Perimeter Stalker",
    "slag_conduit_dragger":     "Ancient's Valley Slag-Trench Conduit Dragger",
    "valley_thrall_revenant":   "Ancient's Valley Exhumed True-Heir Necro-Cyber Revenant",
    "silver_heir_sentinel":     "Ancient's Valley Silver-Skinned True-Heir Sentinel",
    "golden_heir_archon":       "Ancient's Valley Golden-Skinned True-Heir Archon",
}


def build_ancients_valley_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    a_h, b_h, up_h, bk_h, lf_h = head_frame()
    fwd_h = -bk_h

    # Industrial Thrall Paints
    m_salvage = P("anv_rust_iron", 0.04, [
        B("bottom", 0.0, 0.12, "anv_caution", "anv_hazard_ochre", "anv_dark_rust", 0.16),
    ], [PN(0.10, 0.90, "anv_shipbreaker", "anv_slag_steel", "anv_rust_iron", 0.24)], fabric="armor.salvage.tread_plate")
    m_tread = P("anv_slag_steel", 0.04, [
        B("bottom", 0.0, 0.14, "anv_caution", "anv_hazard_ochre", "anv_gunmetal", 0.16),
    ], [PN(0.12, 0.88, "anv_shipbreaker", "anv_rust_iron", "anv_slag_steel", 0.22)], fabric="armor.uruk.slab_iron")
    m_putty = leathery(P("anv_putty_graft", 0.05, [B("bottom", 0.0, 0.10, "solid", "anv_dark_rust")], fabric="leather.foundry.pigskin"))
    m_pigskin = leathery(P("anv_pigskin", 0.05, [B("bottom", 0.0, 0.12, "solid", "anv_soot_black")], fabric="leather.foundry.pigskin"))
    m_quilt = P("anv_gunmetal", 0.05, [B("bottom", 0.0, 0.12, "anv_bezel_trim", "anv_rust_iron", "anv_soot_black", 0.14)], fabric="cloth.quilted")
    m_tar = leathery(P("anv_tar_apron", 0.04, [B("bottom", 0.0, 0.12, "anv_caution", "anv_biogel_bright", "anv_soot_black", 0.15)], fabric="cloth.oilskin.tarred_seams"))
    m_lead_cloth = P("anv_slag_steel", 0.04, [
        B("bottom", 0.0, 0.14, "anv_caution", "anv_censer_lime", "anv_soot_black", 0.16),
    ], [PN(0.12, 0.88, "anv_hex_grille", "anv_gunmetal", "anv_slag_steel", 0.20)], fabric="cloth.lead.oiled")
    m_biogel = P("anv_biogel_green", 0.02, [B("top", 0.0, 0.10, "solid", "anv_gunmetal")], fabric="armor.biogel.vat")
    m_crimson = P("anv_crimson_vial", 0.01, fabric="glass.moonglass.leaded")
    m_virid = P("anv_biogel_bright", 0.01, fabric="armor.biogel.vat")
    m_lime = P("anv_censer_lime", 0.01, fabric="glass.moonglass.leaded")

    # Exhumed True-Heir Paints (Bronze/Verdigris, Silver/Platinum, Solar-Gold/Porcelain)
    m_heir_bronze = P("anv_heir_bronze", 0.03, [
        B("bottom", 0.0, 0.14, "anv_glyph_a", "anv_heir_verdigris", "anv_gunmetal", 0.18),
    ], [PN(0.10, 0.90, "anv_glyph_a", "anv_heir_bronze", "anv_heir_verdigris", 0.22)], fabric="metal.bronze.verdigris")
    m_heir_hex = P("anv_heir_void", 0.03, [
        B("bottom", 0.0, 0.12, "anv_bezel_trim", "anv_heir_bronze", "anv_soot_black", 0.15),
    ], [PN(0.12, 0.88, "anv_hex_grille", "anv_heir_silver", "anv_heir_void", 0.20)], fabric="armor.ancient.hex_weave")
    m_heir_silver = P("anv_heir_silver", 0.02, [
        B("bottom", 0.0, 0.14, "anv_glyph_b", "anv_heir_cyan", "anv_heir_platinum", 0.18),
    ], [PN(0.10, 0.90, "anv_glyph_b", "anv_heir_silver", "anv_heir_void", 0.22)], fabric="metal.paktong.brushed")
    m_heir_gold = P("anv_heir_gold", 0.02, [
        B("bottom", 0.0, 0.16, "anv_baroque", "anv_heir_porcelain", "anv_heir_deepgold", 0.20),
    ], [PN(0.08, 0.92, "anv_baroque", "anv_heir_gold", "anv_heir_deepgold", 0.24)], fabric="metal.gold")
    m_heir_porc = P("anv_heir_porcelain", 0.02, [
        B("bottom", 0.0, 0.14, "anv_baroque", "anv_heir_gold", "anv_heir_porcelain", 0.18),
    ], fabric="ceramic.mask.porcelain")
    m_heir_cyan = P("anv_heir_cyan", 0.01, fabric="glass.moonglass.leaded")

    # -------------------------------------------------------------------------------------------------------
    # TIER 1: `valley_thrall_harvester` (0.19) — Spliced Harvester Cyber-Thrall
    # -------------------------------------------------------------------------------------------------------
    d1 = _spherical_skull_dome(f"anv_{s}_harv1_dome", m_putty, f_brow=0.65, crown_lift=0.0180)
    vis1, vq1 = _thrall_visor_plate(f"anv_{s}_harv1_jaw", m_salvage)
    p_eye_l1 = vq1[4, vq1.shape[1] // 2 - 4]
    lens1 = _tag_pbr(rosette(f"anv_{s}_harv1_eye_L", p_eye_l1 + fwd_h * 0.003, fwd_h, up_h, 0.016, m_crimson, n=12, thick=0.009, rigid_joint="Head"),
                     emissive="#d62420", emissive_energy=2.4)
    items.append(_anv_compile(f"anv_{s}_harvester_head", "Spliced Putty-Dome & Rusted Jaw-Cage Harvester Casque", "head",
                              [d1, vis1, lens1], covers_hair=True, covers_face=True))

    tr1 = _tag_pbr(torso_tube(f"anv_{s}_harv1_tr", core.WAIST - 0.048, core.TOP - 0.012, 0.016, m_salvage, n=42, rows=16),
                   pattern="bandits/shipbreaker-riveted-patchwork", salvage_stencil=("HRV-04", "#c68b24"))
    slv1 = _anv_sleeves(f"anv_{s}_harv1", m_quilt)
    _pre_expand_trunk_for_sleeves(tr1, slv1)
    gor1 = _proud_gorget(f"anv_{s}_harv1_bladder", 0.114, m_putty, [tr1], drop=0.088)
    pld1 = _anv_pauldrons(f"anv_{s}_harv1", m_salvage, m_tread, [tr1, gor1], lift_r=0.028, lift_l=0.022)
    belt1 = _proud_belt(f"anv_{s}_harv1_belt", core.WAIST - 0.046, core.WAIST + 0.024, m_pigskin, [tr1])
    vial1 = _tag_pbr(_centerline_disc(f"anv_{s}_harv1_vial", core.CHEST + 0.010, 0.032, m_crimson, [tr1, gor1]), emissive="#d62420", emissive_energy=2.2)
    items.append(_anv_compile(f"anv_{s}_harvester_rig", "Spliced Bladder-Collar & Salvage-Plate Harvester Rig", "torso",
                              [tr1, *slv1, gor1, *pld1, belt1, vial1]))

    items.append(_anv_compile(f"anv_{s}_harvester_claws", "Rusted Scythe-Talon & Hydraulic Harvester Gauntlets", "gloves",
                              _anv_cyber_gloves(f"anv_{s}_harvester_claws", m_salvage, m_tread, m_salvage, claw_tips=True, piston_paint=m_crimson)))

    items.append(_anv_compile(f"anv_{s}_harvester_trousers", "Quilted Foundry-Cloth & Salvage Harvester Trousers", "legs",
                              _anv_trousers(f"anv_{s}_harvester_trousers", m_quilt), legged=True))

    items.append(_anv_compile(f"anv_{s}_harvester_boots", "Iron-Shod Pigskin & Tread-Plate Harvester Boots", "feet",
                              _anv_boots(f"anv_{s}_harvester_boots", m_tread, m_pigskin, cuff_paint=m_salvage, top=0.38)))

    pads1, mnt1 = _dorsal_pad(f"anv_{s}_harvester_tank", m_tread, host_torso=[tr1, gor1])
    tk1, ctk1 = _mount_blob_on_pad(f"anv_{s}_harv1_tank", mnt1, dz=0.0, dx=0.0, size=(0.20, 0.10, 0.24), paint=m_salvage)
    cv_l1 = _tag_pbr(tube(f"anv_{s}_harv1_cv_L", [ctk1 + np.array([-0.070, 0.015, -0.09]), ctk1 + np.array([-0.070, 0.020, 0.11])],
                          [0.022, 0.022], m_crimson, n=10, rigid_joint="Spine2"), emissive="#d62420", emissive_energy=2.0)
    cv_r1 = _tag_pbr(tube(f"anv_{s}_harv1_cv_R", [ctk1 + np.array([0.070, 0.015, -0.09]), ctk1 + np.array([0.070, 0.020, 0.11])],
                          [0.022, 0.022], m_crimson, n=10, rigid_joint="Spine2"), emissive="#d62420", emissive_energy=2.0)
    items.append(_anv_compile(f"anv_{s}_harvester_tank", "Dorsal Pressurized Crimson-Splicer Harvester Tank", "back",
                              [*pads1, *_lock_dorsal([tk1, cv_l1, cv_r1])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 2: `valley_thrall_crusher` (0.16) — Asymmetric Crusher Cyber-Brute
    # -------------------------------------------------------------------------------------------------------
    d2 = _tag_pbr(_spherical_skull_dome(f"anv_{s}_crsh2_dome", m_tread, f_brow=0.64, crown_lift=0.0190), pattern="pylon/caution-legion-stencil")
    vis2, vq2 = _thrall_visor_plate(f"anv_{s}_crsh2_visor", m_tread)
    slit2 = _tag_pbr(rosette(f"anv_{s}_crsh2_eye", vq2[4, vq2.shape[1] // 2] + fwd_h * 0.003, fwd_h, up_h, 0.018, m_crimson, n=12, thick=0.008, rigid_joint="Head"),
                     emissive="#d62420", emissive_energy=2.2)
    items.append(_anv_compile(f"anv_{s}_crusher_helm", "Heavy Bunker-Slit Slab-Iron Crusher Helm", "head",
                              [d2, vis2, slit2], covers_hair=True, covers_face=True))

    tr2 = _tag_pbr(torso_tube(f"anv_{s}_crsh2_tr", core.WAIST - 0.048, core.TOP - 0.012, 0.018, m_tread, n=44, rows=16),
                   pattern="pylon/caution-legion-stencil", salvage_stencil=("CRSH-09", "#c68b24"))
    slv2 = _anv_sleeves(f"anv_{s}_crsh2", m_pigskin)
    _pre_expand_trunk_for_sleeves(tr2, slv2)
    gor2 = _proud_gorget(f"anv_{s}_crsh2_gor", 0.118, m_tread, [tr2], drop=0.092)
    pld2 = _anv_pauldrons(f"anv_{s}_crsh2", m_tread, m_salvage, [tr2, gor2], lift_r=0.036, lift_l=0.020)
    sash2 = _proud_sash(f"anv_{s}_crsh2_sash", m_salvage, [tr2, gor2], width=0.060)
    belt2 = _proud_belt(f"anv_{s}_crsh2_belt", core.WAIST - 0.046, core.WAIST + 0.028, m_tread, [tr2, sash2])
    items.append(_anv_compile(f"anv_{s}_crusher_harness", "Asymmetric Slab-Iron & Hydraulic Crusher Harness", "torso",
                              [tr2, *slv2, gor2, *pld2, sash2, belt2]))

    items.append(_anv_compile(f"anv_{s}_crusher_pincer", "Pneumatic Piston & Slab-Iron Crusher Pincer-Gauntlets", "gloves",
                              _anv_cyber_gloves(f"anv_{s}_crusher_pincer", m_tread, m_salvage, m_tread, claw_tips=True, piston_paint=m_tread, f0=0.42)))

    items.append(_anv_compile(f"anv_{s}_crusher_trousers", "Reinforced Hydraulic-Braced Crusher Trousers", "legs",
                              _anv_trousers(f"anv_{s}_crusher_trousers", m_pigskin, ease=0.013), legged=True))

    items.append(_anv_compile(f"anv_{s}_crusher_stompers", "Heavy Slab-Iron & Hazard-Trim Crusher Stompers", "feet",
                              _anv_boots(f"anv_{s}_crusher_stompers", m_tread, m_tread, cuff_paint=m_salvage, top=0.42)))

    pads2, mnt2 = _dorsal_pad(f"anv_{s}_crusher_pack", m_tread, size=(0.20, 0.044, 0.24), host_torso=[tr2, gor2, sash2])
    acc2, ca2 = _dorsal_box(f"anv_{s}_crsh2_acc", mnt2, dz=0.0, dx=0.0, width=0.20, height=0.24, depth=0.084, paint=m_tread)
    cyl_l2 = tube(f"anv_{s}_crsh2_cyl_L", [ca2 + np.array([-0.072, 0.015, -0.10]), ca2 + np.array([-0.072, 0.024, 0.16])],
                  [0.026, 0.022], m_salvage, n=10, rigid_joint="Spine2")
    cyl_r2 = tube(f"anv_{s}_crsh2_cyl_R", [ca2 + np.array([0.072, 0.015, -0.10]), ca2 + np.array([0.072, 0.024, 0.16])],
                  [0.026, 0.022], m_salvage, n=10, rigid_joint="Spine2")
    items.append(_anv_compile(f"anv_{s}_crusher_pack", "Dorsal Twin Hydraulic Accumulator Crusher Pack", "back",
                              [*pads2, *_lock_dorsal([acc2, cyl_l2, cyl_r2])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 3: `biogel_vat_tender` (0.15) — Biogel-Vat Splicer & Nutrient Tender
    # -------------------------------------------------------------------------------------------------------
    d3 = _spherical_skull_dome(f"anv_{s}_vat3_dome", m_tar, f_brow=0.65, crown_lift=0.0175)
    vis3, vq3 = _thrall_visor_plate(f"anv_{s}_vat3_mask", m_putty)
    gogg_l3 = _tag_pbr(rosette(f"anv_{s}_vat3_gog_L", vq3[4, vq3.shape[1] // 2 - 4] + fwd_h * 0.003, fwd_h, up_h, 0.015, m_virid, n=12, thick=0.009, rigid_joint="Head"),
                       emissive="#52f5b4", emissive_energy=2.2)
    gogg_r3 = _tag_pbr(rosette(f"anv_{s}_vat3_gog_R", vq3[4, vq3.shape[1] // 2 + 4] + fwd_h * 0.003, fwd_h, up_h, 0.015, m_virid, n=12, thick=0.009, rigid_joint="Head"),
                       emissive="#52f5b4", emissive_energy=2.2)
    items.append(_anv_compile(f"anv_{s}_vattender_hood", "Tarred-Oilskin Hood & Biogel-Goggle Vat Respirator", "head",
                              [d3, vis3, gogg_l3, gogg_r3], covers_hair=True, covers_face=True))

    tr3 = _tag_pbr(torso_tube(f"anv_{s}_vat3_tr", core.WAIST - 0.048, core.TOP - 0.012, 0.016, m_tar, n=42, rows=16),
                   salvage_stencil=("BIO-VAT7", "#52f5b4"))
    slv3 = _anv_sleeves(f"anv_{s}_vat3", m_putty)
    _pre_expand_trunk_for_sleeves(tr3, slv3)
    col3 = stand_collar(f"anv_{s}_vat3_col", m_biogel, high=0.022)
    col3.role = "band"
    sash3 = _proud_sash(f"anv_{s}_vat3_sash", m_biogel, [tr3], width=0.054)
    belt3 = _proud_belt(f"anv_{s}_vat3_belt", core.WAIST - 0.046, core.WAIST + 0.024, m_salvage, [tr3, sash3])
    gauge3 = _tag_pbr(_centerline_disc(f"anv_{s}_vat3_gauge", core.CHEST + 0.012, 0.030, m_virid, [tr3, sash3]), emissive="#52f5b4", emissive_energy=2.0)
    items.append(_anv_compile(f"anv_{s}_vattender_coat", "Tarred-Seam Vat-Splicer Jerkin & Biogel Feed-Sash", "torso",
                              [tr3, *slv3, col3, sash3, belt3, gauge3]))

    items.append(_anv_compile(f"anv_{s}_vattender_gloves", "Acid-Proof Tarred-Seam & Injector Vat Gauntlets", "gloves",
                              _anv_cyber_gloves(f"anv_{s}_vattender_gloves", m_tar, m_biogel, m_tread, claw_tips=False, piston_paint=m_virid)))

    items.append(_anv_compile(f"anv_{s}_vattender_trousers", "Waterproof Tarred-Oilskin Vat-Wader Trousers", "legs",
                              _anv_trousers(f"anv_{s}_vattender_trousers", m_tar), legged=True))

    items.append(_anv_compile(f"anv_{s}_vattender_boots", "Vulcanized Vat-Sump & Iron-Capped Boots", "feet",
                              _anv_boots(f"anv_{s}_vattender_boots", m_tread, m_tar, cuff_paint=m_biogel, top=0.40)))

    pads3, mnt3 = _dorsal_pad(f"anv_{s}_vattender_vat", m_salvage, host_torso=[tr3, sash3])
    vat3, cv3 = _mount_blob_on_pad(f"anv_{s}_vat3_drum", mnt3, dz=0.0, dx=0.0, size=(0.21, 0.11, 0.25), paint=m_biogel)
    _tag_pbr(vat3, emissive="#288264", emissive_energy=1.3)
    cap_hi3 = rosette(f"anv_{s}_vat3_cap", cv3 + BACK_DIR * 0.052, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.048, m_tread, n=14, thick=0.016, rigid_joint="Spine2")
    items.append(_anv_compile(f"anv_{s}_vattender_vat", "Dorsal Glowing Viridian Biogel Nutrient-Vat", "back",
                              [*pads3, *_lock_dorsal([vat3, cap_hi3])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 4: `defoliant_censer_stalker` (0.13) — Defoliant-Censer Perimeter Stalker
    # -------------------------------------------------------------------------------------------------------
    d4 = _tag_pbr(_spherical_skull_dome(f"anv_{s}_stlk4_dome", m_lead_cloth, f_brow=0.65, crown_lift=0.0180), pattern="pylon/hex-grille")
    vis4, vq4 = _thrall_visor_plate(f"anv_{s}_stlk4_mask", m_tread)
    opt_l4 = _tag_pbr(rosette(f"anv_{s}_stlk4_opt_L", vq4[4, vq4.shape[1] // 2 - 4] + fwd_h * 0.003, fwd_h, up_h, 0.014, m_lime, n=12, thick=0.008, rigid_joint="Head"),
                      emissive="#9be838", emissive_energy=2.4)
    opt_r4 = _tag_pbr(rosette(f"anv_{s}_stlk4_opt_R", vq4[4, vq4.shape[1] // 2 + 4] + fwd_h * 0.003, fwd_h, up_h, 0.014, m_lime, n=12, thick=0.008, rigid_joint="Head"),
                      emissive="#9be838", emissive_energy=2.4)
    items.append(_anv_compile(f"anv_{s}_stalker_rebreather", "Oiled-Lead Casque & Lime-Optic Defoliant Rebreather", "head",
                              [d4, vis4, opt_l4, opt_r4], covers_hair=True, covers_face=True))

    tr4 = _tag_pbr(torso_tube(f"anv_{s}_stlk4_tr", core.WAIST - 0.048, core.TOP - 0.012, 0.016, m_lead_cloth, n=42, rows=16),
                   pattern="pylon/caution-legion-stencil", salvage_stencil=("DEFO-12", "#9be838"))
    slv4 = _anv_sleeves(f"anv_{s}_stlk4", m_lead_cloth)
    _pre_expand_trunk_for_sleeves(tr4, slv4)
    gor4 = _proud_gorget(f"anv_{s}_stlk4_shawl", 0.116, m_tar, [tr4], drop=0.092)
    belt4 = _proud_belt(f"anv_{s}_stlk4_belt", core.WAIST - 0.046, core.WAIST + 0.024, m_tread, [tr4])
    items.append(_anv_compile(f"anv_{s}_stalker_brigandine", "Oiled-Lead & Caution-Stencil Defoliant Brigandine", "torso",
                              [tr4, *slv4, gor4, belt4]))

    items.append(_anv_compile(f"anv_{s}_stalker_gauntlets", "Hook-Clawed Oiled-Lead Perimeter Stalker Gauntlets", "gloves",
                              _anv_cyber_gloves(f"anv_{s}_stalker_gauntlets", m_lead_cloth, m_tread, m_salvage, claw_tips=True, piston_paint=m_lime)))

    items.append(_anv_compile(f"anv_{s}_stalker_breeches", "Sealed Oiled-Lead & Hex-Grille Stalker Breeches", "legs",
                              _anv_trousers(f"anv_{s}_stalker_breeches", m_lead_cloth), legged=True))

    items.append(_anv_compile(f"anv_{s}_stalker_boots", "Steel-Shod Ash-Trench Stalker Boots", "feet",
                              _anv_boots(f"anv_{s}_stalker_boots", m_tread, m_tar, cuff_paint=m_lead_cloth, top=0.38)))

    pads4, mnt4 = _dorsal_pad(f"anv_{s}_stalker_alembic", m_tread, host_torso=[tr4, gor4])
    alm4, cal4 = _dorsal_box(f"anv_{s}_stlk4_alm", mnt4, dz=-0.01, dx=0.0, width=0.18, height=0.22, depth=0.076, paint=m_salvage)
    flue_l4 = tube(f"anv_{s}_stlk4_fl_L", [cal4 + np.array([-0.060, 0.012, 0.08]), cal4 + np.array([-0.078, 0.024, 0.22])],
                   [0.018, 0.022], m_tread, n=10, rigid_joint="Spine2")
    flue_r4 = tube(f"anv_{s}_stlk4_fl_R", [cal4 + np.array([0.060, 0.012, 0.08]), cal4 + np.array([0.078, 0.024, 0.22])],
                   [0.018, 0.022], m_tread, n=10, rigid_joint="Spine2")
    orb4 = _tag_pbr(rosette(f"anv_{s}_stlk4_orb", cal4 + BACK_DIR * 0.037, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.040, m_lime, n=14, thick=0.016, rigid_joint="Spine2"),
                    emissive="#9be838", emissive_energy=2.2)
    items.append(_anv_compile(f"anv_{s}_stalker_alembic", "Dorsal Defoliant-Censer Alembic & Twin Exhaust Flues", "back",
                              [*pads4, *_lock_dorsal([alm4, flue_l4, flue_r4, orb4])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 5: `slag_conduit_dragger` (0.12) — Slag-Trench Conduit Dragger
    # -------------------------------------------------------------------------------------------------------
    d5 = _tag_pbr(_spherical_skull_dome(f"anv_{s}_drag5_dome", m_salvage, f_brow=0.65, crown_lift=0.0185), pattern="bandits/shipbreaker-riveted-patchwork")
    vis5, _ = _thrall_visor_plate(f"anv_{s}_drag5_cage", m_salvage)
    items.append(_anv_compile(f"anv_{s}_dragger_helm", "Welded Shipbreaker-Plate & Slag-Cage Dragger Helm", "head",
                              [d5, vis5], covers_hair=True, covers_face=True))

    tr5 = _tag_pbr(torso_tube(f"anv_{s}_drag5_tr", core.WAIST - 0.048, core.TOP - 0.012, 0.016, m_pigskin, n=42, rows=16),
                   salvage_stencil=("SLAG-05", "#c68b24"))
    slv5 = _anv_sleeves(f"anv_{s}_drag5", m_quilt)
    _pre_expand_trunk_for_sleeves(tr5, slv5)
    sa5 = _proud_sash(f"anv_{s}_drag5_sa", m_salvage, [tr5], flip_side=False, width=0.058, clearance=0.0098)
    sb5 = _proud_sash(f"anv_{s}_drag5_sb", m_salvage, [tr5, sa5], flip_side=True, width=0.058, clearance=0.0114)
    belt5 = _proud_belt(f"anv_{s}_drag5_belt", core.WAIST - 0.046, core.WAIST + 0.026, m_tread, [tr5, sa5, sb5])
    items.append(_anv_compile(f"anv_{s}_dragger_harness", "Foundry-Pigskin & Crossed Salvage-Chain Dragger Yoke", "torso",
                              [tr5, *slv5, sa5, sb5, belt5]))

    items.append(_anv_compile(f"anv_{s}_dragger_mitts", "Heavy Insulated Cable-Hauler & Iron Dragger Gauntlets", "gloves",
                              _anv_cyber_gloves(f"anv_{s}_dragger_mitts", m_pigskin, m_tread, m_salvage, claw_tips=False, piston_paint=m_salvage)))

    items.append(_anv_compile(f"anv_{s}_dragger_trousers", "Splint-Reinforced Foundry-Pigskin Dragger Trousers", "legs",
                              _anv_trousers(f"anv_{s}_dragger_trousers", m_pigskin, ease=0.013), legged=True))

    items.append(_anv_compile(f"anv_{s}_dragger_treads", "Weighted Slag-Trench Tread-Plate Boots", "feet",
                              _anv_boots(f"anv_{s}_dragger_treads", m_tread, m_pigskin, cuff_paint=m_tread, top=0.38)))

    pads5, mnt5 = _dorsal_pad(f"anv_{s}_dragger_winch", m_tread, host_torso=[tr5, sa5, sb5])
    wn5, cwn5 = _mount_blob_on_pad(f"anv_{s}_drag5_reel", mnt5, dz=0.0, dx=0.0, size=(0.22, 0.11, 0.22), paint=m_tread)
    hub5 = rosette(f"anv_{s}_drag5_hub", cwn5 + BACK_DIR * 0.054, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.062, m_salvage, n=16, thick=0.018, rigid_joint="Spine2")
    items.append(_anv_compile(f"anv_{s}_dragger_winch", "Dorsal High-Tension Conduit Winch & Cable Drum", "back",
                              [*pads5, *_lock_dorsal([wn5, hub5])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 6: `valley_thrall_revenant` (0.10) — Exhumed Bronze/Gunmetal True-Heir Necro-Cyber Revenant
    # Open-face (`covers_face=False`, `f_brow=0.68`) + sleeveless so True-Heir bronze/gunmetal skin gleams!
    # -------------------------------------------------------------------------------------------------------
    d6 = _tag_pbr(_spherical_skull_dome(f"anv_{s}_rev6_dome", m_heir_bronze, f_brow=0.68, crown_lift=0.0180), pattern="ancients/glyph-band")
    horns6 = []
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        pb6 = a_h + (b_h - a_h) * 0.72 + lf_h * (sgn * 0.092) - bk_h * 0.035
        horns6.append(horn(f"anv_{s}_rev6_fin_{tag}", [pb6 - lf_h * (sgn * 0.008), pb6 + lf_h * (sgn * 0.022) + up_h * 0.058],
                           0.013, 0.004, m_heir_bronze, n=8, rows=5, rigid_joint="Head"))
    items.append(_anv_compile(f"anv_{s}_revenant_skull", "Exhumed True-Heir Verdigris-Bronze Cranial Diadem", "head",
                              [d6, *horns6], covers_hair=True, covers_face=False))

    tr6 = _tag_pbr(torso_tube(f"anv_{s}_rev6_tr", core.WAIST - 0.048, core.TOP - 0.012, 0.017, m_heir_hex, n=44, rows=16), pattern="pylon/hex-grille")
    gor6 = _tag_pbr(_proud_gorget(f"anv_{s}_rev6_gor", 0.114, m_heir_bronze, [tr6], drop=0.088), pattern="ancients/glyph-band")
    pld6 = _anv_pauldrons(f"anv_{s}_rev6", m_heir_bronze, m_heir_bronze, [tr6, gor6], lift_r=0.025, lift_l=0.025)
    belt6 = _proud_belt(f"anv_{s}_rev6_belt", core.WAIST - 0.046, core.WAIST + 0.024, m_heir_bronze, [tr6])
    core6 = _tag_pbr(_centerline_disc(f"anv_{s}_rev6_core", core.CHEST + 0.012, 0.034, m_crimson, [tr6, gor6]), emissive="#d62420", emissive_energy=2.4)
    items.append(_anv_compile(f"anv_{s}_revenant_chassis", "Sleeveless True-Heir Hex-Weave & Bronze Rib-Lame Chassis", "torso",
                              [tr6, gor6, *pld6, belt6, core6]))

    items.append(_anv_compile(f"anv_{s}_revenant_talons", "Exhumed True-Heir Verdigris-Bronze Cyber-Talons", "gloves",
                              _anv_cyber_gloves(f"anv_{s}_revenant_talons", m_heir_bronze, m_heir_hex, m_heir_bronze, claw_tips=True, piston_paint=m_crimson, f0=0.48)))

    items.append(_anv_compile(f"anv_{s}_revenant_cyberlegs", "True-Heir Hex-Weave & Patinated-Bronze Cyber-Cuisses", "legs",
                              _anv_trousers(f"anv_{s}_revenant_cyberlegs", m_heir_hex, ease=0.0125), legged=True))

    items.append(_anv_compile(f"anv_{s}_revenant_cyberfeet", "Exhumed True-Heir Bronze & Gunmetal Cyber-Sabatons", "feet",
                              _anv_boots(f"anv_{s}_revenant_cyberfeet", m_tread, m_heir_bronze, cuff_paint=m_heir_hex, top=0.40)))

    pads6, mnt6 = _dorsal_pad(f"anv_{s}_revenant_spine", m_heir_bronze, host_torso=[tr6, gor6])
    sp6, csp6 = _dorsal_box(f"anv_{s}_rev6_spine", mnt6, dz=0.0, dx=0.0, width=0.17, height=0.24, depth=0.076, paint=m_heir_bronze)
    rcell6 = _tag_pbr(rosette(f"anv_{s}_rev6_rcell", csp6 + BACK_DIR * 0.037, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.044, m_crimson, n=16, thick=0.018, rigid_joint="Spine2"),
                      emissive="#d62420", emissive_energy=2.5)
    items.append(_anv_compile(f"anv_{s}_revenant_spine", "Dorsal Exhumed True-Heir Cryo-Spine & Necro-Reactor", "back",
                              [*pads6, *_lock_dorsal([sp6, rcell6])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 7: `silver_heir_sentinel` (0.09) — Silver-Skinned True-Heir Sentinel
    # -------------------------------------------------------------------------------------------------------
    d7 = _tag_pbr(_spherical_skull_dome(f"anv_{s}_silv7_dome", m_heir_silver, f_brow=0.68, crown_lift=0.0185), pattern="ancients/glyph-band-b")
    wings7 = []
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        pw7 = a_h + (b_h - a_h) * 0.68 + lf_h * (sgn * 0.096) - bk_h * 0.020
        wings7.append(horn(f"anv_{s}_silv7_wing_{tag}", [pw7 - lf_h * (sgn * 0.008), pw7 + lf_h * (sgn * 0.026) + up_h * 0.065 + bk_h * 0.025],
                           0.014, 0.004, m_heir_silver, n=8, rows=5, rigid_joint="Head"))
    items.append(_anv_compile(f"anv_{s}_silver_diadem", "Brushed-Silver & Ancient-Glyph True-Heir Sentinel Casque", "head",
                              [d7, *wings7], covers_hair=True, covers_face=False))

    tr7 = _tag_pbr(torso_tube(f"anv_{s}_silv7_tr", core.WAIST - 0.048, core.TOP - 0.012, 0.017, m_heir_silver, n=44, rows=16), pattern="ancients/glyph-band-b")
    col7 = stand_collar(f"anv_{s}_silv7_col", m_heir_silver, high=0.022)
    col7.role = "band"
    gor7 = _tag_pbr(_proud_gorget(f"anv_{s}_silv7_gor", 0.115, m_heir_hex, [tr7], drop=0.088), pattern="pylon/hex-grille")
    pld7 = _anv_pauldrons(f"anv_{s}_silv7", m_heir_silver, m_heir_silver, [tr7, gor7], lift_r=0.026, lift_l=0.026)
    sash7 = _tag_pbr(_proud_sash(f"anv_{s}_silv7_sash", m_heir_porc, [tr7, gor7], width=0.052), pattern="ancients/glyph-band")
    belt7 = _proud_belt(f"anv_{s}_silv7_belt", core.WAIST - 0.046, core.WAIST + 0.026, m_heir_silver, [tr7, sash7])
    core7 = _tag_pbr(_centerline_disc(f"anv_{s}_silv7_core", core.CHEST + 0.014, 0.034, m_heir_cyan, [tr7, gor7, sash7]), emissive="#4ce8ff", emissive_energy=2.5)
    items.append(_anv_compile(f"anv_{s}_silver_cuirass", "Sleeveless Brushed-Silver & Hex-Weave True-Heir Cuirass", "torso",
                              [tr7, col7, gor7, *pld7, sash7, belt7, core7]))

    items.append(_anv_compile(f"anv_{s}_silver_gauntlets", "Articulated Platinum-Silver True-Heir Sentinel Gauntlets", "gloves",
                              _anv_cyber_gloves(f"anv_{s}_silver_gauntlets", m_heir_silver, m_heir_hex, m_heir_silver, claw_tips=True, piston_paint=m_heir_cyan, f0=0.46)))

    items.append(_anv_compile(f"anv_{s}_silver_greaves", "Silver-Trimmed Hex-Weave Sentinel Cuisses", "legs",
                              _anv_trousers(f"anv_{s}_silver_greaves", m_heir_hex, ease=0.0125), legged=True))

    items.append(_anv_compile(f"anv_{s}_silver_sabatons", "Polished Platinum-Silver True-Heir Sabatons", "feet",
                              _anv_boots(f"anv_{s}_silver_sabatons", m_heir_hex, m_heir_silver, cuff_paint=m_heir_porc, top=0.40)))

    pads7, mnt7 = _dorsal_pad(f"anv_{s}_silver_reactor", m_heir_silver, host_torso=[tr7, gor7, sash7])
    rx7, crx7 = _dorsal_box(f"anv_{s}_silv7_rx", mnt7, dz=0.0, dx=0.0, width=0.18, height=0.23, depth=0.076, paint=m_heir_silver)
    vane_l7 = horn(f"anv_{s}_silv7_vn_L", [crx7 + np.array([-0.068, 0.015, 0.06]), crx7 + np.array([-0.105, 0.032, 0.21])], 0.018, 0.005, m_heir_silver, n=8, rows=5, rigid_joint="Spine2")
    vane_r7 = horn(f"anv_{s}_silv7_vn_R", [crx7 + np.array([0.068, 0.015, 0.06]), crx7 + np.array([0.105, 0.032, 0.21])], 0.018, 0.005, m_heir_silver, n=8, rows=5, rigid_joint="Spine2")
    orb7 = _tag_pbr(rosette(f"anv_{s}_silv7_orb", crx7 + BACK_DIR * 0.037, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.044, m_heir_cyan, n=16, thick=0.018, rigid_joint="Spine2"),
                    emissive="#4ce8ff", emissive_energy=2.6)
    items.append(_anv_compile(f"anv_{s}_silver_reactor", "Dorsal Silver Wing-Vane Continuum Reactor", "back",
                              [*pads7, *_lock_dorsal([rx7, vane_l7, vane_r7, orb7])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 8: `golden_heir_archon` (0.06) — Golden-Skinned True-Heir Archon
    # -------------------------------------------------------------------------------------------------------
    d8 = _tag_pbr(_spherical_skull_dome(f"anv_{s}_gold8_dome", m_heir_gold, f_brow=0.68, crown_lift=0.0195), pattern="ancient/baroque-scroll")
    rays8 = []
    for ang_d in (-0.36, 0.0, 0.36):
        r_dir = up_h * math.cos(ang_d) + lf_h * math.sin(ang_d)
        p_base = a_h + (b_h - a_h) * 0.92 + lf_h * (0.058 * math.sin(ang_d))
        rays8.append(horn(f"anv_{s}_gold8_ray_{int((ang_d+1)*10)}", [p_base - r_dir * 0.010, p_base + r_dir * 0.070],
                          0.014, 0.003, m_heir_gold, n=8, rows=5, rigid_joint="Head"))
    items.append(_anv_compile(f"anv_{s}_archon_crown", "Mirror-Gold & Porcelain True-Heir Archon Solar-Crown", "head",
                              [d8, *rays8], covers_hair=True, covers_face=False))

    tr8 = _tag_pbr(torso_tube(f"anv_{s}_gold8_tr", core.WAIST - 0.048, core.TOP - 0.012, 0.018, m_heir_gold, n=44, rows=16), pattern="ancient/baroque-scroll")
    col8 = stand_collar(f"anv_{s}_gold8_col", m_heir_porc, high=0.022)
    col8.role = "band"
    gor8 = _tag_pbr(_proud_gorget(f"anv_{s}_gold8_gor", 0.118, m_heir_porc, [tr8], drop=0.095, scallop=0.014), pattern="ancients/glyph-band")
    pld8 = _anv_pauldrons(f"anv_{s}_gold8", m_heir_gold, m_heir_gold, [tr8, gor8], lift_r=0.028, lift_l=0.028)
    sa8 = _tag_pbr(_proud_sash(f"anv_{s}_gold8_sa", m_heir_hex, [tr8, gor8], flip_side=False, width=0.052, clearance=0.0100), pattern="ancients/glyph-band")
    sb8 = _tag_pbr(_proud_sash(f"anv_{s}_gold8_sb", m_heir_hex, [tr8, gor8, sa8], flip_side=True, width=0.052, clearance=0.0115), pattern="ancients/glyph-band-b")
    belt8 = _proud_belt(f"anv_{s}_gold8_belt", core.WAIST - 0.046, core.WAIST + 0.028, m_heir_gold, [tr8, sa8, sb8])
    sun8 = _tag_pbr(_centerline_disc(f"anv_{s}_gold8_sun", core.CHEST + 0.012, 0.040, m_heir_cyan, [tr8, gor8, sa8, sb8]), emissive="#4ce8ff", emissive_energy=2.8)
    items.append(_anv_compile(f"anv_{s}_archon_lorica", "Sleeveless Mirror-Gold & Baroque-Scroll True-Heir Archon Lorica", "torso",
                              [tr8, col8, gor8, *pld8, sa8, sb8, belt8, sun8]))

    items.append(_anv_compile(f"anv_{s}_archon_talons", "Mirror-Gold & Porcelain True-Heir Archon Talon-Gauntlets", "gloves",
                              _anv_cyber_gloves(f"anv_{s}_archon_talons", m_heir_gold, m_heir_porc, m_heir_gold, claw_tips=True, piston_paint=m_heir_cyan, f0=0.44)))

    sk8 = _tag_pbr(torso_tube(f"anv_{s}_gold8_sk", core.ANKLE + 0.09, core.WAIST + 0.020, 0.025, m_heir_porc, n=46, rows=18,
                              hang_from=core.WAIST - 0.02, flare=0.088), pattern="ancient/baroque-scroll")
    items.append(_anv_compile(f"anv_{s}_archon_vesture", "Porcelain & Baroque-Gold True-Heir Archon Vesture", "legs", [sk8], legged=False))

    items.append(_anv_compile(f"anv_{s}_archon_sabatons", "Mirror-Gold & Porcelain True-Heir Archon Sabatons", "feet",
                              _anv_boots(f"anv_{s}_archon_sabatons", m_heir_gold, m_heir_gold, cuff_paint=m_heir_porc, top=0.40)))

    pads8, mnt8 = _dorsal_pad(f"anv_{s}_archon_pylon", m_heir_gold, size=(0.20, 0.044, 0.24), host_torso=[tr8, gor8, sa8, sb8])
    pyl8, cpy8 = _dorsal_box(f"anv_{s}_gold8_pylon", mnt8, dz=0.0, dx=0.0, width=0.19, height=0.25, depth=0.082, paint=m_heir_gold)
    vat_l8, _ = _mount_blob_on_pad(f"anv_{s}_gold8_vat_L", mnt8, dz=0.01, dx=-0.074, size=(0.072, 0.075, 0.21), paint=m_biogel)
    vat_r8, _ = _mount_blob_on_pad(f"anv_{s}_gold8_vat_R", mnt8, dz=0.01, dx=0.074, size=(0.072, 0.075, 0.21), paint=m_biogel)
    halo8 = [
        cpy8 + BACK_DIR * 0.032 + np.array([0.155 * math.cos(th), 0.0, 0.05 + 0.155 * math.sin(th)])
        for th in np.linspace(-0.08 * math.pi, 1.08 * math.pi, 15)
    ]
    arc8 = tube(f"anv_{s}_gold8_arc", halo8, [0.015, 0.015], m_heir_porc, n=10, rigid_joint="Spine2")
    orb8 = _tag_pbr(rosette(f"anv_{s}_gold8_orb", cpy8 + BACK_DIR * 0.040, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.048, m_heir_cyan, n=18, thick=0.020, rigid_joint="Spine2"),
                    emissive="#4ce8ff", emissive_energy=2.8)
    items.append(_anv_compile(f"anv_{s}_archon_pylon", "Dorsal Golden Solar-Pylon & Immortality Biogel Vats", "back",
                              [*pads8, *_lock_dorsal([pyl8, vat_l8, vat_r8, arc8, orb8])]))

    return items


def _outfits_for(s: str) -> Dict[str, Dict[str, Any]]:
    return {
        "valley_thrall_harvester": {
            "head":   f"anv_{s}_harvester_head",
            "torso":  f"anv_{s}_harvester_rig",
            "gloves": f"anv_{s}_harvester_claws",
            "legs":   f"anv_{s}_harvester_trousers",
            "feet":   f"anv_{s}_harvester_boots",
            "back":   f"anv_{s}_harvester_tank",
            "hold":   {"R": "msh_mutant_biogel_cleaver"},
        },
        "valley_thrall_crusher": {
            "head":   f"anv_{s}_crusher_helm",
            "torso":  f"anv_{s}_crusher_harness",
            "gloves": f"anv_{s}_crusher_pincer",
            "legs":   f"anv_{s}_crusher_trousers",
            "feet":   f"anv_{s}_crusher_stompers",
            "back":   f"anv_{s}_crusher_pack",
            "hold":   {"R": "msh_tungang_pneumatic_bolt_driver"},
        },
        "biogel_vat_tender": {
            "head":   f"anv_{s}_vattender_hood",
            "torso":  f"anv_{s}_vattender_coat",
            "gloves": f"anv_{s}_vattender_gloves",
            "legs":   f"anv_{s}_vattender_trousers",
            "feet":   f"anv_{s}_vattender_boots",
            "back":   f"anv_{s}_vattender_vat",
            "hold":   {"R": "msh_mutant_biogel_spine_lobber"},
        },
        "defoliant_censer_stalker": {
            "head":   f"anv_{s}_stalker_rebreather",
            "torso":  f"anv_{s}_stalker_brigandine",
            "gloves": f"anv_{s}_stalker_gauntlets",
            "legs":   f"anv_{s}_stalker_breeches",
            "feet":   f"anv_{s}_stalker_boots",
            "back":   f"anv_{s}_stalker_alembic",
            "hold":   {"R": "msh_mutant_rc6_starlight_censer_staff"},
        },
        "slag_conduit_dragger": {
            "head":   f"anv_{s}_dragger_helm",
            "torso":  f"anv_{s}_dragger_harness",
            "gloves": f"anv_{s}_dragger_mitts",
            "legs":   f"anv_{s}_dragger_trousers",
            "feet":   f"anv_{s}_dragger_treads",
            "back":   f"anv_{s}_dragger_winch",
            "hold":   {"R": "msh_hazmat_cauterizing_fumarole_lance"},
        },
        "valley_thrall_revenant": {
            "head":   f"anv_{s}_revenant_skull",
            "torso":  f"anv_{s}_revenant_chassis",
            "gloves": f"anv_{s}_revenant_talons",
            "legs":   f"anv_{s}_revenant_cyberlegs",
            "feet":   f"anv_{s}_revenant_cyberfeet",
            "back":   f"anv_{s}_revenant_spine",
            "skin":   ["#b87d4b", "#8c5930", "#5a5e66"],
            "hold":   {"R": "msh_ancient_pneumatic_harpoon_rifle"},
        },
        "silver_heir_sentinel": {
            "head":   f"anv_{s}_silver_diadem",
            "torso":  f"anv_{s}_silver_cuirass",
            "gloves": f"anv_{s}_silver_gauntlets",
            "legs":   f"anv_{s}_silver_greaves",
            "feet":   f"anv_{s}_silver_sabatons",
            "back":   f"anv_{s}_silver_reactor",
            "skin":   ["#c8ced6", "#9aa2ad"],
            "hold":   {"R": "relic_ornate_assault_rifle"},
        },
        "golden_heir_archon": {
            "head":   f"anv_{s}_archon_crown",
            "torso":  f"anv_{s}_archon_lorica",
            "gloves": f"anv_{s}_archon_talons",
            "legs":   f"anv_{s}_archon_vesture",
            "feet":   f"anv_{s}_archon_sabatons",
            "back":   f"anv_{s}_archon_pylon",
            "skin":   ["#d8b458", "#b8923a"],
            "hold":   {"R": "msh_ancient_pneumatic_harpoon_rifle"},
        },
    }


def _build_people_entry() -> Dict[str, Any]:
    return {
        "id": "ancients_valley",
        "name": "Ancient's Valley Cyber-Thralls & True-Heir Revenants",
        "godot_native": True,
        "note": (
            "Exhumed metallic-skinned True-Heir necro-cyber revenants, silver sentinels, and golden archons "
            "(LORE.md §6.19, §7: gold, silver, bronze, and gunmetal skin via per-tier skin overrides), alongside "
            "spliced biogel harvesters, vat-tenders, defoliant stalkers, and asymmetric hydraulic crusher-thralls "
            "of Ancient's Valley (8 symmetric M+F Godot-native v2 tiers = 96 `anv_*` pieces)."
        ),
        "ancestry": {
            "african":   [0.05, 0.35],
            "asian":     [0.25, 0.65],
            "caucasian": [0.20, 0.60],
        },
        "skin": ["#ded7d0", "#cfc6be", "#bfb6ae", "#9e9894"],
        "hair": ["#181616", "#2a2624", "#c8ced6", "#d8b458"],
        "eyes": ["#c82828", "#dce8f2", "#3a3634", "#e6b84c"],
        "grey": 0.50,
        "beard": 0.0,
        "morph": {
            "muscle": [0.35, 0.90],
            "height": [0.05, 0.65],
        },
        "styles": {
            "male":   ["short02", "ponytail01"],
            "female": ["short03", "braid01"],
        },
        "tiers": ANV_TIERS,
        "tier_labels": ANV_TIER_LABELS,
        "outfits": {
            "male":   _outfits_for("m"),
            "female": _outfits_for("f"),
        },
    }


def _verify_zero_head_leaks(items: Sequence[Dict[str, Any]]) -> None:
    for it in items:
        gp = GODOT_CHAR_DIR / it["glb"]
        assert gp.exists(), f"Missing GLB {gp}"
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

    with anv_motif_scope():
        print("[ancients_valley_native] Compiling 48 mpfb_male Ancient's Valley garments (8 tiers x 6 slots, anv_m_*)...")
        set_body("mpfb_male")
        male_items = build_ancients_valley_for_sex("m")
        _compiler._PATTERN_PBR_CACHE.clear()
        _compiler._LIB_PBR_CACHE.clear()
        gc.collect()

        print("[ancients_valley_native] Compiling 48 mpfb_female Ancient's Valley garments (8 tiers x 6 slots, anv_f_*)...")
        set_body("mpfb_female")
        female_items = build_ancients_valley_for_sex("f")
        _compiler._PATTERN_PBR_CACHE.clear()
        _compiler._LIB_PBR_CACHE.clear()
        gc.collect()

    people_entry = _build_people_entry()
    dec_sum = sum(Decimal(str(w)) for _, w in people_entry["tiers"] if float(w) > 0.0)
    assert dec_sum == Decimal("1.000000"), f"Tier shares sum to {dec_sum} != 1.000000!"
    assert len(male_items) == 48 and len(female_items) == 48, f"Expected 48M+48F, got {len(male_items)}M+{len(female_items)}F!"

    m_ids = {it["id"]: it["slot"] for it in male_items}
    f_ids = {it["id"]: it["slot"] for it in female_items}
    for sex_key, id_map in (("male", m_ids), ("female", f_ids)):
        for tid, outf in people_entry["outfits"][sex_key].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                assert gid in id_map and id_map[gid] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
                assert gid.startswith("anv_"), f"Non-anv garment {gid} in {sex_key}.{tid}.{sl}!"
            for hk in ("R", "L"):
                if hk in outf.get("hold", {}):
                    pid = outf["hold"][hk]
                    assert pid in valid_props, f"Unverified prop {pid} in {sex_key}.{tid}!"

    _verify_zero_head_leaks(male_items + female_items)

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="ancients_valley",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
