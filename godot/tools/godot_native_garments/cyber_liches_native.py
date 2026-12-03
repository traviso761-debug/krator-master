"""Godot-Native Cyber-Liches (`Cyber-Liches`) Full 10-Tier v2 Kit (`cyber_liches_native.py`).

Builds the complete 100% Godot-native v2 `cyber_liches` (`clh_*`) cultural kit across all **10 symmetric M+F tiers**
(`55` `mpfb_male` `clh_m_*` + `55` `mpfb_female` `clh_f_*` = **`110` 1K PBR + `UV2` beveled garments**):
  - ** Tiers 1–5 (Ported Legacy Archetypes -> 100% v2 1K PBR + `UV2` Bevel, `clh_{m,f}_*`)**:
      1. `voltaic_lich`           (`clh_{s}_voltaic_*`, `msh_ancient_pneumatic_harpoon_rifle`)
      2. `reliquary_lich`         (`clh_{s}_reliquary_*`, `msh_lich_voltaic_phylactery_crozier`)
      3. `alchemical_lich`        (`clh_{s}_alchemical_*`)
      4. `tentacle_lich`          (`clh_{s}_cyber_*` + `clh_{s}_spine_tentacles` full skeletal prosthetics)
      5. `tentacle_lich_deployed` (`clh_{s}_cyber_*` + `clh_{s}_spine_tentacles_extended` deployed fan)
  - ** Tiers 6–10 (Quality-Passed Native Necro-Cybernetic Orders -> `clh_{m,f}_*`, `0` Head-weight leaks)**:
      6. `cryo_sarcophagus_warden` (`msh_ancient_pneumatic_harpoon_rifle`)
      7. `plasma_lance_cenobite`   (`msh_yuni_thermal_breach_lance`)
      8. `neural_choir_hierophant` (`msh_lich_voltaic_phylactery_crozier`)
      9. `brass_ossuary_artificer` (`msh_yusar_surgical_bone_saw_whip`)
     10. `arch_revenant_overlord`  (`relic_ornate_assault_rifle`)

Emits isolated manifest `godot/tools/godot_native_garments/out/cyber_liches_manifest.json` (`Decimal("1.000000")` exact sum).
Zero files touched in `core/charactermodels/`.

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/cyber_liches_native.py
"""
from __future__ import annotations

from contextlib import contextmanager
import copy
from decimal import Decimal
import gc
import importlib
import json
import math
import os
import struct
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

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

from compiler import (
    compile_godot_garment,
    register_palette,
    write_culture_manifest,
)
import glbio
from garments import core
from garments import paint as paint_mod
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame
from garments.paint import P, B, PN
from garments.types.torso import torso_tube, stand_collar, band, cape
from garments.types.limbs import limb_tube, trousers
from garments.types.headgear import head_landmarks_exact, crown_band, crest, horn
from garments.types.accoutrements import rosette
from garments.types import plate_forge as pf


CULTURE_ID = "cyber_liches"
BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# 1. NECRO-CYBERNETIC PALETTE & ANCIENT PATTERN BINDINGS
# ===========================================================================================================
CLH_PALETTE_HEX: Dict[str, str] = {
    "cln_porcelain_bone":  "#e6e2da",  # Polished white ceramic death-mask porcelain
    "cln_porcelain_frost": "#cddbe4",  # Cryo-frosted stasis porcelain (`msh_ancient_pneumatic_harpoon_rifle` match)
    "cln_hex_obsidian":    "#1c2028",  # Dark Ancient carbon-titanium hex-weave
    "cln_hex_cobalt":      "#26344a",  # Cryo-stasis cobalt hex-weave
    "cln_hex_violet":      "#2d1c42",  # Necro-arcane royal-violet hex-weave
    "cln_biogel_cryo":     "#2ee6f2",  # Luminous cryo-cyan stasis biogel vat fluid
    "cln_biogel_lime":     "#38f24a",  # Voltaic phylactery emerald-lime biogel (`msh_lich_voltaic_phylactery_crozier` match)
    "cln_biogel_plasma":   "#eb2f64",  # High-energy cenobite plasma-crimson biogel
    "cln_biogel_teal":     "#1ca88a",  # Deep preserved neural-vat teal
    "cln_ancient_gold":    "#e6b63c",  # Burnished Ancient sovereign gold
    "cln_ossuary_brass":   "#b88e3e",  # Tarnished ossuary reliquary brass
    "cln_busbar_copper":   "#c45624",  # Voltaic crozier busbar copper
    "cln_titanium_grey":   "#7e8694",  # Brushed titanium chassis alloy
    "cln_necrotic_plum":   "#3b1634",  # Ceremonial lich brocade plum
    "cln_void_black":      "#111217",  # Deep void under-chassis black
}

CLH_PATTERNS: Dict[str, str] = {
    "cln_baroque": "ancient/baroque-scroll",
    "cln_glyph_a": "ancients/glyph-band",
    "cln_glyph_b": "ancients/glyph-band-b",
}
_CLH_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 2048:
        return rp
    return None


def verify_clh_patterns() -> None:
    for k, rel in CLH_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None:
            raise FileNotFoundError(f"Missing pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_clh_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.28) -> np.ndarray:
    if key not in _CLH_MOTIF_CACHE:
        rel = CLH_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _CLH_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _CLH_MOTIF_CACHE[key]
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
def clh_motif_scope():
    verify_clh_patterns()
    register_palette(CLH_PALETTE_HEX)
    leg_mod = importlib.import_module("garments.cultures.cyber_liches")
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in CLH_PATTERNS:
            return _sample_clh_motif(base, w, h, fg, bg, aspect=aspect)
        if isinstance(style, str) and style in leg_mod.CLICH_CUSTOM_MOTIFS:
            return leg_mod._clich_custom_motif(style, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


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
    """Keep medial non-`head` vertices safely below `core.TOP - 0.011` so `Head` skin weights never leak."""
    if slot in ("head", "back"):
        return
    z_cap = float(core.TOP) - 0.011
    for pt in parts:
        if pt is None or getattr(pt, "P", None) is None:
            continue
        rj = getattr(pt, "rigid_joint", None)
        if rj == "Neck":
            # Rigidly bound to `Neck` (`0% Head`); preserve diving-helmet throat seal height
            continue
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
        return (1.0 - tz) * ((1.0 - ta) * r_prof[i_lo, j0] + ta * r_prof[i_lo, j1]) + tz * ((1.0 - ta) * r_prof[i_hi, j0] + ta * r_prof[i_hi, j1])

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
        z_max_trunk = float(TOP) - 0.012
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
                            trunk_pt.P[r_m_i, c_m_i, 2] = min(z_max_trunk, float(sp_v[2]) + 0.0090)


def _clh_sleeves(gid: str, paint: Any, f_end: float = 0.84) -> List[Part]:
    out = []
    for s in (L, R):
        a, e, h = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        path = [a, e, e + (h - e) * f_end]
        out.append(limb_tube(
            f"{gid}_slv_{s[0]}", None, None, 0.015, paint, n=28, rows=14,
            ease_end=0.0078, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.135, role="sleeve", side=s[0],
        ))
    return out


def _proud_crossed_sash(name: str, paint: Any, host_parts: Any, width: float = 0.056, clearance: float = 0.0108) -> Part:
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.010, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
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
                            proj = float((nb_v[ok] @ u_out).max())
                            s.P[r_i, c_i] = c_ref + u_out * (proj + clr)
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


def _proud_belt(name: str, z_bot: float, z_top: float, paint: Any, host_parts: Any, clearance: float = 0.0105) -> Part:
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


def _centerline_disc(name: str, z_pos: float, radius: float, paint: Any, host_parts: Any, emissive_hex: Optional[str] = None) -> Part:
    surf = _dense_surface_pts(host_parts)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    tx = float(c2[0])
    y_front = -0.140
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0] - tx) <= 0.018) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.022) & (surf[:, 1] < -0.03)
        if m.any():
            y_front = float(np.percentile(surf[m, 1], 8))
    p_ctr = np.array([tx, y_front - 0.0045, float(z_pos)], dtype=np.float64)
    pt = rosette(name, p_ctr, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), float(radius), paint, n=16, thick=0.012)
    pt.role = "band"
    pt.no_conform = True
    if emissive_hex:
        _tag_pbr(pt, emissive=emissive_hex, emissive_energy=2.2)
    return pt


def _clh_trousers(gid: str, paint: Any) -> List[Part]:
    pts = list(trousers(gid, paint, ease=0.012, ease_end=0.0078, cuff=core.ANKLE + 0.026, bag=0.005))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _spherical_skull_dome(name: str, paint: Any, f_brow: float = 0.64, f_low: float = -0.09, ease: float = 0.0180, crown_lift: float = 0.0185) -> Part:
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.10, 0.635)
    ease_use = max(float(ease), 0.0170)
    z_skull_apex = float(core.CO[:, 2].max())
    z_cap_max = z_skull_apex + min(float(crown_lift), 0.0205)

    c_sph = a + (b - a) * 0.54
    h_top = first_hit(c_sph, up)
    r_top = (float(h_top) if (h_top is not None and 0.05 < h_top < 0.18) else 0.112) + min(float(crown_lift), 0.0190)
    apex = c_sph + up * r_top
    if float(apex[2]) > z_cap_max:
        apex[2] = z_cap_max

    rows, n = 16, 40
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
        h0 = first_hit(a + (b - a) * max(f0, 0.18), d)
        r0 = (float(h0) if (h0 is not None and 0.040 < h0 < 0.155) else (r_eq[j] - ease_use)) + ease_use
        rim_pts[j] = (a + (b - a) * f0) + d * r0

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    Q[0] = rim_pts
    for j, d in enumerate(ds):
        v0 = rim_pts[j] - c_sph
        phi0 = math.atan2(float(np.dot(v0, up)), max(float(np.dot(v0, d)), 1e-4))
        phi_top = 0.5 * math.pi - 0.035
        for i in range(1, rows):
            u = i / float(rows - 1)
            phi = phi0 + (phi_top - phi0) * u
            if phi < 0.04:
                z_cur = float(c_sph[2]) + math.tan(phi) * r_eq[j] if phi > -0.65 else (float(rim_pts[j, 2]) + (float(c_sph[2]) - float(rim_pts[j, 2])) * (u / 0.45))
                z_cur = max(float(rim_pts[j, 2]), min(float(c_sph[2]) + 0.008, z_cur))
                f_eqv = (z_cur - float(a[2])) / max(float(b[2] - a[2]), 0.16)
                hh = first_hit(a + (b - a) * max(f_eqv, 0.18), d)
                rr = (float(hh) if (hh is not None and 0.040 < hh < 0.155) else (r_eq[j] - ease_use)) + ease_use
                pt = np.array([float(c_sph[0]), float(c_sph[1]), z_cur]) + d * rr
            else:
                u_sph = d * math.cos(phi) + up * math.sin(phi)
                u_sph /= max(float(np.linalg.norm(u_sph)), 1e-9)
                hs = first_hit(c_sph, u_sph)
                rs_base = float(hs) if (hs is not None and 0.045 < hs < 0.165) else (r_eq[j] - ease_use)
                s_top = math.sin(phi) ** 2
                pt = c_sph + u_sph * (rs_base + (1.0 - s_top) * ease_use + s_top * min(float(crown_lift), 0.0190))
            if float(pt[2]) > z_cap_max:
                pt[2] = z_cap_max
            Q[i, j] = pt
    Q[-1] = apex + (Q[-1] - apex) * 0.05
    Q[-1, :, 2] = np.minimum(Q[-1, :, 2], z_cap_max)
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")


def _porcelain_skull_visor(
    gid: str,
    mask_paint: Any,
    eye_paint: Any,
    eye_emissive_hex: str,
    third_eye: bool = False,
) -> List[Part]:
    """Outside-in raycast porcelain skull death-mask (`>= +19.5 mm` clearance) + glowing cybernetic ocular lenses!"""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    R_v, C_v = 14, 27
    Q = np.zeros((R_v, C_v, 3), dtype=np.float64)
    az_vals = np.linspace(-0.50 * math.pi, 0.50 * math.pi, C_v)
    for ri in range(R_v):
        vf = ri / float(R_v - 1)
        f_cur = 0.68 * (1.0 - vf) + (-0.08) * vf
        c_ax = a + up * (f_cur * h_span)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            h_hit = (0.30 - float(t_in)) if t_in is not None else None
            r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.195) else 0.112
            cheek_m = 0.0065 * math.exp(-(((vf - 0.42) / 0.12) ** 2)) * math.exp(-(((abs(az) - 0.42) / 0.18) ** 2))
            nose_m = 0.0095 * math.exp(-(((vf - 0.46) / 0.14) ** 2)) * (max(0.0, math.cos(az)) ** 5.0)
            jaw_m = 0.0045 * math.exp(-(((vf - 0.78) / 0.10) ** 2)) * (max(0.0, math.cos(az * 6.0)) * (1.0 if abs(az) < 0.42 else 0.0))
            Q[ri, cj] = c_ax + d_r * (r_skin + 0.0195 + cheek_m + nose_m + jaw_m)
    hc = a + up * (0.50 * h_span)
    plate = pf.solidify_plate_grid(f"{gid}_skull_face", Q, mask_paint, ref_origin=hc, thick=0.0040, rim_lip=0.0016, rigid_joint="Head")

    out = [plate]
    z_eye = float(a[2]) + float(f_eyes) * h_span
    c_eye_ax = a + up * (float(f_eyes) * h_span)
    for s_tag, sgn in (("L", 1.0), ("R", -1.0)):
        az_e = sgn * 0.28
        d_e = math.cos(az_e) * fwd + math.sin(az_e) * rgt
        t_e = first_hit(c_eye_ax + d_e * 0.30, -d_e, maxd=0.30, bvh=core.BVH)
        r_e = ((0.30 - float(t_e)) if (t_e is not None and 0.035 < (0.30 - float(t_e)) < 0.195) else 0.108) + 0.0255
        p_e = np.array([c_eye_ax[0] + d_e[0] * r_e, c_eye_ax[1] + d_e[1] * r_e, z_eye], dtype=np.float64)
        lens = rosette(f"{gid}_optic_{s_tag}", p_e, d_e, up, 0.014, eye_paint, n=12, thick=0.009, rigid_joint="Head")
        _tag_pbr(lens, emissive=eye_emissive_hex, emissive_energy=2.6)
        out.append(lens)

    if third_eye:
        c_b_ax = a + up * ((float(f_eyes) + 0.11) * h_span)
        t_b = first_hit(c_b_ax + fwd * 0.30, -fwd, maxd=0.30, bvh=core.BVH)
        r_b = ((0.30 - float(t_b)) if (t_b is not None and 0.035 < (0.30 - float(t_b)) < 0.195) else 0.110) + 0.026
        lens_c = rosette(f"{gid}_cortex_eye", c_b_ax + fwd * r_b, fwd, left, 0.015, eye_paint, n=12, thick=0.010, rigid_joint="Head")
        _tag_pbr(lens_c, emissive=eye_emissive_hex, emissive_energy=2.8)
        out.append(lens_c)

    return out


def _dorsal_pad(gid: str, pad_paint: Any, size: Tuple[float, float, float] = (0.19, 0.042, 0.23), host_torso: Any = None) -> Tuple[List[Part], np.ndarray]:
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
            hd = first_hit(np.array([xx, 0.36, zz], dtype=np.float64), np.array([0.0, -1.0, 0.0]), maxd=0.34, bvh=core.BVH_T)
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


def _dorsal_box(name: str, p_mount: np.ndarray, dz: float, dx: float, width: float, height: float, depth: float, paint: Any, sink: float = 0.0030) -> Tuple[Part, np.ndarray]:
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


def _lock_dorsal(parts: Sequence[Any]) -> List[Part]:
    flat = _flat(parts)
    for pt in flat:
        pt.no_conform = True
        pt.role = "drape"
        pt.rigid_joint = "Spine2"
    return flat


def _clh_compile(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
    allow_floating: bool = False,
) -> Dict[str, Any]:
    flat_pts = _flat(parts)
    ckpt_p = os.environ.get("KRATOR_GNAT_CKPT")
    body_id = core.BODY_ID
    out_dir = GODOT_CHAR_DIR / "pieces" / body_id
    if ckpt_p and Path(ckpt_p).exists():
        ck = json.loads(Path(ckpt_p).read_text(encoding="utf-8"))
        k_id = f"{body_id}:{gid}"
        if k_id in ck and (out_dir / f"{gid}.glb").exists() and (out_dir / f"{gid}.gshapes.bin").exists():
            return copy.deepcopy(ck[k_id])
    for pt in flat_pts:
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d.setdefault("disable_auto_band_metal", True)
        pt.pbr = pbr_d
    clamp_non_head_parts_z(flat_pts, slot)
    dst_glb = out_dir / f"{gid}.glb"
    if not dst_glb.exists():
        dst_glb.write_bytes(b"")
    for _att in range(5):
        try:
            res = compile_godot_garment(
                gid=gid,
                label=label,
                slot=slot,
                parts=flat_pts,
                culture=CULTURE_ID,
                covers_hair=covers_hair,
                covers_face=covers_face,
                legged=legged,
                open_torso=open_torso,
                allow_floating=allow_floating,
            )
            break
        except PermissionError:
            if _att == 4:
                raise
            time.sleep(0.5 * (_att + 1))
    strip_non_head_bone_weights(GODOT_CHAR_DIR / res["glb"], slot)
    if ckpt_p:
        Path(ckpt_p).parent.mkdir(parents=True, exist_ok=True)
        ck = json.loads(Path(ckpt_p).read_text(encoding="utf-8")) if Path(ckpt_p).exists() else {}
        ck[f"{body_id}:{gid}"] = res
        Path(ckpt_p).write_text(json.dumps(ck), encoding="utf-8")
    gc.collect()
    return res


# ===========================================================================================================
# 3. PORT OF ALL 5 LEGACY `cyber_liches` TIERS TO `clh_{m,f}_*` 1K PBR + `UV2` BEVEL (`25M + 25F = 50` PIECES)
# ===========================================================================================================
def _enrich_legacy_lich_parts(flat_parts: Sequence[Part]) -> None:
    """Promote legacy `cyber_liches.py` `vfx`, glowing optics/vials/cores, and PBR material classes to v2 1K PBR."""
    base_glow_hex = {
        "clich_acidcore":    ("#5eff68", 2.35),
        "clich_acidgreen":   ("#3cff52", 2.20),
        "clich_emcore":      ("#4eff98", 2.30),
        "clich_emerald":     ("#2ee888", 2.15),
        "clich_jadecore":    ("#78ff72", 2.25),
        "clich_cybercyan":   ("#48f8ff", 2.30),
        "clich_cyancore":    ("#72ffff", 2.35),
        "clich_magentacore": ("#e25cff", 2.25),
        "clich_arcane_v":    ("#d850ff", 2.15),
        "clich_moon_glow":   ("#4eff98", 2.25),
    }
    name_glow_rules = (
        ("_eye_glow_",       "#68ff78", 2.40),
        ("_eye_bulb_",       "#5eff68", 2.45),
        ("_optic3_lens",     "#5eff68", 2.45),
        ("_cheek_vial_",     "#46f560", 2.25),
        ("_snout_glow",      "#46f560", 2.25),
        ("_chest_port_glow", "#5eff68", 2.35),
        ("_alembic_flask_",  "#46f560", 2.25),
        ("_canister_",       "#34eb78", 2.20),
        ("_knee_core_",      "#78ff72", 2.25),
    )

    def _set_fab(pt_obj: Part, fab: str) -> None:
        p0 = getattr(pt_obj, "paint", None)
        if isinstance(p0, dict):
            pt_obj.paint = {**p0, "fabric": fab}

    for pt in flat_parts:
        pnm = getattr(pt, "name", "") or ""
        pnt = getattr(pt, "paint", None)
        pbase = pnt.get("base", "") if isinstance(pnt, dict) else getattr(pnt, "base", "")
        panels = (pnt.get("panels") if isinstance(pnt, dict) else getattr(pnt, "panels", None)) or []
        pstyles = {(pn.get("style", "") if isinstance(pn, dict) else getattr(pn, "style", "")) for pn in panels}
        pfab = pnt.get("fabric", "") if isinstance(pnt, dict) else getattr(pnt, "fabric", "")

        # Upgrade PBR material classes for richer 1K normal/roughness/clearcoat differentiation
        if "clich_moon_obs_blade" in pstyles:
            _set_fab(pt, "stone.obsidian.pancake_flaked")
        elif "clich_voltaic_robe" in pstyles or "clich_reliquary_robe" in pstyles:
            _set_fab(pt, "cloth.brocade.damask")
        elif "clich_circuit_poncho" in pstyles:
            _set_fab(pt, "cloth.voidsuit.mlis")
        elif pbase == "clich_chrome":
            _set_fab(pt, "metal.paktong.brushed")
        elif pbase == "clich_verdigris":
            _set_fab(pt, "metal.bronze.verdigris")

        # 1. Explicit `pt.vfx` (`emissive_blaze`)
        vfx = getattr(pt, "vfx", None)
        if isinstance(vfx, dict) and vfx.get("color"):
            if pfab == "beads.glass":
                _set_fab(pt, "armor.biogel.vat")
            _tag_pbr(pt, emissive=str(vfx["color"]), emissive_energy=float(vfx.get("gain", 2.2)))
            continue

        # 2. Named glowing bulbs, alembic vials, canisters & cores
        matched_nm = False
        for sub, hx, en in name_glow_rules:
            if sub in pnm:
                _set_fab(pt, "armor.biogel.vat")
                _tag_pbr(pt, emissive=hx, emissive_energy=en)
                matched_nm = True
                break
        if matched_nm:
            continue

        # 3. Luminous core palette paints (tentacle joint rings, etc.)
        if pbase in base_glow_hex:
            hx, en = base_glow_hex[pbase]
            _set_fab(pt, "armor.biogel.vat")
            _tag_pbr(pt, emissive=hx, emissive_energy=en)


def _port_legacy_5_tiers_for_sex(sex: str) -> List[Dict[str, Any]]:
    """Compile all 25 legacy Cyber-Lich pieces (`voltaic`, `reliquary`, `alchemical`, `tentacle` + `deployed`)
    for `sex` directly into v2 1K PBR + `UV2` beveled `clh_{sex}_*.{glb,gshapes.bin}`, preserving prosthetic `hide`s!"""
    leg_mod = importlib.import_module("garments.cultures.cyber_liches")
    body_id = "mpfb_male" if sex == "m" else "mpfb_female"
    ported: List[Dict[str, Any]] = []
    orig_assemble = leg_mod.assemble_garment

    remap_suffix = {
        "reliquary_boots":       "reliquary_sabatons",
        "alchemical_rebreather": "alchem_rebreather",
        "alchemical_coat":       "alchem_coat",
        "alchemical_manifold":   "alchem_manifold",
    }

    def _intercepted_assemble(gid: str, label: str, slot: str, parts: Any, **kw: Any) -> Dict[str, Any]:
        if gid.startswith(f"clich_{sex}_"):
            sfx = gid[len(f"clich_{sex}_"):]
            sfx = remap_suffix.get(sfx, sfx)
            new_gid = f"clh_{sex}_{sfx}"
        else:
            new_gid = "clh_" + gid[6:] if gid.startswith("clich_") else gid
        flat_p = _flat(parts)
        _enrich_legacy_lich_parts(flat_p)
        ent = _clh_compile(
            gid=new_gid,
            label=label,
            slot=slot,
            parts=flat_p,
            covers_hair=bool(kw.get("covers_hair", False)),
            covers_face=bool(kw.get("covers_face", False)),
            legged=bool(kw.get("legged", False)),
            open_torso=bool(kw.get("open_torso", False)),
            allow_floating=bool(kw.get("allow_floating", False)),
        )
        ported.append(ent)
        return ent

    leg_mod.assemble_garment = _intercepted_assemble
    try:
        leg_mod._build_voltaic_lich(sex, body_id)
        leg_mod._build_reliquary_lich(sex, body_id)
        leg_mod._build_alchemical_lich(sex, body_id)
        leg_mod._build_tentacle_lich(sex, body_id)
    finally:
        leg_mod.assemble_garment = orig_assemble

    assert len(ported) == 25, f"Expected 25 ported Cyber-Lich pieces for sex={sex}, got {len(ported)}"
    return ported


# ===========================================================================================================
# 4. 5 QUALITY-PASSED NATIVE CYBER-LICH TIERS (`30M + 30F = 60` `clh_*` GARMENTS, `0` HEAD-WEIGHT LEAKS)
# ===========================================================================================================
def build_native_cyber_liches_for_sex(sex: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    a_h, b_h, up_h, bk_h, left_h = head_frame()

    p_porcelain = P("cln_porcelain_bone", 0.01, fabric="ceramic.mask.porcelain")
    p_porcelain_frost = P("cln_porcelain_frost", 0.01, fabric="ceramic.mask.porcelain")
    p_gold = P("cln_ancient_gold", 0.02, fabric="metal.gold")
    p_brass = P("cln_ossuary_brass", 0.02, fabric="metal.brass")
    p_copper = P("cln_busbar_copper", 0.02, fabric="metal.bronze")
    p_titanium = P("cln_titanium_grey", 0.02, fabric="metal.steel.brushed")

    p_hex_cobalt = P("cln_hex_cobalt", 0.03, [
        B("bottom", 0.00, 0.040, "cln_glyph_a", "cln_biogel_cryo", "cln_hex_cobalt"),
    ], panels=[PN(0.10, 0.90, "cln_glyph_a", "cln_porcelain_frost", "cln_hex_cobalt")], fabric="armor.ancient.hex_weave")

    p_hex_obsidian = P("cln_hex_obsidian", 0.03, [
        B("bottom", 0.00, 0.042, "cln_glyph_b", "cln_biogel_plasma", "cln_hex_obsidian"),
    ], panels=[PN(0.10, 0.90, "cln_glyph_b", "cln_ossuary_brass", "cln_hex_obsidian")], fabric="armor.ancient.hex_weave")

    p_hex_violet = P("cln_hex_violet", 0.03, [
        B("bottom", 0.00, 0.045, "cln_baroque", "cln_ancient_gold", "cln_hex_violet"),
    ], panels=[PN(0.08, 0.92, "cln_baroque", "cln_ancient_gold", "cln_hex_violet")], fabric="armor.ancient.hex_weave")

    p_biogel_cryo = P("cln_biogel_cryo", 0.01, fabric="armor.biogel.vat")
    p_biogel_lime = P("cln_biogel_lime", 0.01, fabric="armor.biogel.vat")
    p_biogel_plasma = P("cln_biogel_plasma", 0.01, fabric="armor.biogel.vat")
    p_biogel_teal = P("cln_biogel_teal", 0.01, fabric="armor.biogel.vat")
    p_brocade_plum = P("cln_necrotic_plum", 0.05, [
        B("bottom", 0.00, 0.065, "cln_baroque", "cln_ancient_gold", "cln_necrotic_plum"),
    ], panels=[PN(0.10, 0.90, "cln_baroque", "cln_ancient_gold", "cln_necrotic_plum")], fabric="cloth.brocade.damask")

    def _build_lich_cuirass_torso(
        gid: str,
        label: str,
        plate_p: Any,
        trim_p: Any,
        slv_p: Any,
        sash_p: Any,
        core_p: Any,
        em_hex: str,
        pat_sash: str,
    ) -> Tuple[Dict[str, Any], List[Part]]:
        c_main, c_ov_fn = pf.forged_cuirass(
            f"{gid}_cuir", plate_p, trim_paint=trim_p,
            style="ancient_hex", z_top=core.TOP - 0.012, z_bot=core.WAIST - 0.046, ease=0.023, keel=0.017, plackart=True,
        )
        slvs = _clh_sleeves(gid, slv_p)
        _pre_expand_trunk_for_sleeves(c_main, slvs)
        c_pts = [c_main, *_flat(c_ov_fn(c_main))]
        col = stand_collar(f"{gid}_col", trim_p, high=0.022)
        col.role = "band"
        gor = _flat(pf.forged_gorget(f"{gid}_gor", plate_p, trim_p, [c_main], width=0.114, drop=0.084))
        pld = _flat(pf.forged_pauldrons(f"{gid}_pld", plate_p, trim_paint=trim_p, lames=3, haute_piece=True, ease=0.025))
        sash = _proud_crossed_sash(f"{gid}_stole", sash_p, [*c_pts, *gor], width=0.054)
        _tag_pbr(sash, pattern=pat_sash, pat_albedo_mix=0.68)
        blt = _proud_belt(f"{gid}_belt", core.WAIST - 0.028, core.WAIST + 0.026, trim_p, [*c_pts, *gor, sash])
        heart = _centerline_disc(f"{gid}_phylactery", core.CHEST + 0.026, 0.026, core_p, [*c_pts, *gor, sash], emissive_hex=em_hex)
        all_pts = [*c_pts, *slvs, col, *gor, *pld, sash, blt, heart]
        return _clh_compile(gid, label, "torso", all_pts), [c_main, *gor, blt]

    # -------------------------------------------------------------------------------------------------------
    # TIER 6: `cryo_sarcophagus_warden` (`msh_ancient_pneumatic_harpoon_rifle`)
    # -------------------------------------------------------------------------------------------------------
    bw1 = _spherical_skull_dome(f"clh_{sex}_cryo_helm_b", p_porcelain_frost, f_brow=0.64, f_low=-0.09, ease=0.0182)
    crn1 = crown_band(f"clh_{sex}_cryo_helm_r", p_titanium, f0=0.61, f1=0.71, ease=0.0208, flare=0.004)
    vis1 = _porcelain_skull_visor(f"clh_{sex}_cryo_helm", p_porcelain_frost, p_biogel_cryo, "#2ee6f2")
    items.append(_clh_compile(f"clh_{sex}_cryo_skull_helm", "Frosted Porcelain & Cryo-Optic Sarcophagus Warden Skull-Helm", "head",
                              [bw1, crn1, *vis1], covers_hair=True, covers_face=True))

    e_t1, h_t1 = _build_lich_cuirass_torso(
        f"clh_{sex}_cryo_hex_cuirass", "Cobalt Hex-Weave & Cryo-Biogel Sarcophagus Warden Cuirass",
        p_hex_cobalt, p_titanium, p_biogel_teal, p_hex_cobalt, p_biogel_cryo, "#2ee6f2", "ancients/glyph-band",
    )
    items.append(e_t1)
    items.append(_clh_compile(f"clh_{sex}_cryo_gauntlets", "Titanium & Cryo-Biogel Prosthetic Warden Gauntlets", "gloves",
                              pf.forged_plate_gauntlets(f"clh_{sex}_cryo_gauntlets", p_hex_cobalt, p_porcelain_frost, finger_paint=p_titanium)))
    tr1 = _clh_trousers(f"clh_{sex}_cryo_greave_legs", p_hex_cobalt)
    tas1 = _flat(pf.forged_tassets(f"clh_{sex}_cryo_tas", p_porcelain_frost, trim_paint=p_titanium, lames=4, ease=0.025))
    items.append(_clh_compile(f"clh_{sex}_cryo_greave_legs", "Porcelain-Tasseted Ancient Hex-Weave Stasis Trousers", "legs", [*tr1, *tas1], legged=True))
    items.append(_clh_compile(f"clh_{sex}_cryo_sabatons", "Porcelain & Titanium Stasis Sabaton-Greaves", "feet",
                              pf.forged_greaves_and_sabatons(f"clh_{sex}_cryo_sabatons", p_porcelain_frost, trim_paint=p_titanium, boot_leather_paint=p_hex_cobalt)))
    pads1, mnt1 = _dorsal_pad(f"clh_{sex}_cryo_sarcophagus_pack", p_titanium, host_torso=h_t1)
    cask1, c_c1 = _dorsal_box(f"clh_{sex}_stasis_casket", mnt1, -0.01, 0.0, 0.20, 0.29, 0.10, p_porcelain_frost)
    vat1L = _tag_pbr(horn(f"clh_{sex}_cryo_vat_L", [mnt1 + np.array([-0.068, 0.055, -0.10]), mnt1 + np.array([-0.068, 0.055, 0.14])], 0.024, 0.024, p_biogel_cryo, n=12, rows=6, rigid_joint="Spine2"), emissive="#2ee6f2", emissive_energy=2.0)
    vat1R = _tag_pbr(horn(f"clh_{sex}_cryo_vat_R", [mnt1 + np.array([0.068, 0.055, -0.10]), mnt1 + np.array([0.068, 0.055, 0.14])], 0.024, 0.024, p_biogel_cryo, n=12, rows=6, rigid_joint="Spine2"), emissive="#2ee6f2", emissive_energy=2.0)
    seal1 = rosette(f"clh_{sex}_cryo_valve", c_c1 + np.array([0.0, 0.054, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.026, p_gold, n=12, thick=0.009, rigid_joint="Spine2")
    items.append(_clh_compile(f"clh_{sex}_cryo_sarcophagus_pack", "Dorsal Porcelain Stasis-Casket & Twin Cryo-Biogel Vats", "back", [*pads1, *_lock_dorsal([cask1, vat1L, vat1R, seal1])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 7: `plasma_lance_cenobite` (`msh_yuni_thermal_breach_lance`)
    # -------------------------------------------------------------------------------------------------------
    bw2 = _spherical_skull_dome(f"clh_{sex}_cenobite_helm_b", p_porcelain, f_brow=0.64, f_low=-0.09, ease=0.0182)
    vis2 = _porcelain_skull_visor(f"clh_{sex}_cenobite_helm", p_porcelain, p_biogel_plasma, "#eb2f64")
    c_hd2 = a_h + (b_h - a_h) * 0.54
    v_bw2 = bw2.P.reshape(-1, 3)
    pins2 = []
    for kp, ang_p in enumerate((-0.72, -0.36, 0.0, 0.36, 0.72)):
        u_dir_p = left_h * math.sin(ang_p) + up_h * math.cos(ang_p) - bk_h * 0.12
        u_dir_p /= max(float(np.linalg.norm(u_dir_p)), 1e-9)
        target_p = c_hd2 + u_dir_p * 0.115
        p_surf = v_bw2[int(np.argmin(np.linalg.norm(v_bw2 - target_p[None, :], axis=1)))].copy()
        pins2.append(horn(
            f"clh_{sex}_ceno_pin_{kp}",
            [p_surf - u_dir_p * 0.004, p_surf + u_dir_p * 0.032],
            0.005, 0.002, p_brass, n=6, rows=4, rigid_joint="Head",
        ))
    items.append(_clh_compile(f"clh_{sex}_cenobite_pin_skull", "Pin-Crowned Porcelain & Plasma-Optic Cenobite Death-Mask", "head",
                              [bw2, *vis2, *pins2], covers_hair=True, covers_face=True))

    e_t2, h_t2 = _build_lich_cuirass_torso(
        f"clh_{sex}_cenobite_cuirass", "Obsidian Hex-Weave & Brass-Glyph Plasma-Cenobite Cuirass",
        p_hex_obsidian, p_brass, p_biogel_plasma, p_brocade_plum, p_biogel_plasma, "#eb2f64", "ancients/glyph-band-b",
    )
    items.append(e_t2)
    items.append(_clh_compile(f"clh_{sex}_cenobite_gauntlets", "Brass-Clawed Hex-Weave & Plasma-Conduit Gauntlets", "gloves",
                              pf.forged_plate_gauntlets(f"clh_{sex}_cenobite_gauntlets", p_hex_obsidian, p_brass, finger_paint=p_porcelain)))
    tr2 = _clh_trousers(f"clh_{sex}_cenobite_legs", p_hex_obsidian)
    tas2 = _flat(pf.forged_tassets(f"clh_{sex}_cenobite_tas", p_hex_obsidian, trim_paint=p_brass, lames=4, ease=0.025))
    items.append(_clh_compile(f"clh_{sex}_cenobite_legs", "Brass-Tasseted Obsidian Hex-Weave Cenobite Greave-Breeches", "legs", [*tr2, *tas2], legged=True))
    items.append(_clh_compile(f"clh_{sex}_cenobite_sabatons", "Obsidian Hex-Weave & Brass Cenobite Sabatons", "feet",
                              pf.forged_greaves_and_sabatons(f"clh_{sex}_cenobite_sabatons", p_hex_obsidian, trim_paint=p_brass, boot_leather_paint=p_brocade_plum)))
    pads2, mnt2 = _dorsal_pad(f"clh_{sex}_cenobite_halo_pack", p_brass, host_torso=h_t2)
    cap2, _ = _dorsal_box(f"clh_{sex}_plasma_bus", mnt2, -0.015, 0.0, 0.19, 0.25, 0.095, p_hex_obsidian)
    halo_pts = [
        mnt2 + np.array([-0.075, 0.042, 0.04]),
        *[
            mnt2 + np.array([math.sin(th) * 0.145, 0.048, 0.14 + math.cos(th) * 0.145])
            for th in np.linspace(-0.62 * math.pi, 0.62 * math.pi, 12)
        ],
        mnt2 + np.array([0.075, 0.042, 0.04]),
    ]
    halo2 = horn(f"clh_{sex}_plasma_halo", halo_pts, 0.012, 0.012, p_brass, n=10, rows=14, rigid_joint="Spine2")
    core2 = _tag_pbr(rosette(f"clh_{sex}_plasma_node", mnt2 + np.array([0.0, 0.056, 0.02]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.032, p_biogel_plasma, n=14, thick=0.012, rigid_joint="Spine2"), emissive="#eb2f64", emissive_energy=2.4)
    items.append(_clh_compile(f"clh_{sex}_cenobite_halo_pack", "Dorsal Brass Busbar Halo & Plasma-Biogel Capacitor", "back", [*pads2, *_lock_dorsal([cap2, halo2, core2])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 8: `neural_choir_hierophant` (`msh_lich_voltaic_phylactery_crozier`)
    # -------------------------------------------------------------------------------------------------------
    bw3 = _spherical_skull_dome(f"clh_{sex}_hierophant_mitre_b", p_gold, f_brow=0.64, f_low=-0.09, ease=0.0184)
    cr3 = crest(f"clh_{sex}_hierophant_crest", 0.064, p_gold, rows=5, cols=15, a0=-1.0, a1=1.8, thick=0.012, host_part=bw3)
    vis3 = _porcelain_skull_visor(f"clh_{sex}_hierophant_mitre", p_porcelain, p_biogel_lime, "#38f24a", third_eye=True)
    items.append(_clh_compile(f"clh_{sex}_hierophant_mitre", "Gilded Neural-Choir Mitre & Tri-Optic Porcelain Skull", "head",
                              [bw3, cr3, *vis3], covers_hair=True, covers_face=True))

    e_t3, h_t3 = _build_lich_cuirass_torso(
        f"clh_{sex}_hierophant_vestment", "Royal-Violet Hex-Weave & Gold Baroque Neural-Choir Vestment",
        p_hex_violet, p_gold, p_brocade_plum, p_brocade_plum, p_biogel_lime, "#38f24a", "ancient/baroque-scroll",
    )
    items.append(e_t3)
    items.append(_clh_compile(f"clh_{sex}_hierophant_gauntlets", "Gilded Porcelain & Biogel-Synapse Hierophant Gauntlets", "gloves",
                              pf.forged_plate_gauntlets(f"clh_{sex}_hierophant_gauntlets", p_gold, p_porcelain, finger_paint=p_copper)))
    tr3 = _clh_trousers(f"clh_{sex}_hierophant_robes", p_brocade_plum)
    _tag_pbr(tr3, pattern="ancient/baroque-scroll", pat_albedo_mix=0.65)
    tas3 = _flat(pf.forged_tassets(f"clh_{sex}_hierophant_tas", p_gold, trim_paint=p_copper, lames=4, ease=0.025))
    items.append(_clh_compile(f"clh_{sex}_hierophant_robes", "Gold-Tasseted Baroque-Scroll Hierophant Under-Robes", "legs", [*tr3, *tas3], legged=True))
    items.append(_clh_compile(f"clh_{sex}_hierophant_sabatons", "Gilded Copper-and-Porcelain Hierophant Sabatons", "feet",
                              pf.forged_greaves_and_sabatons(f"clh_{sex}_hierophant_sabatons", p_gold, trim_paint=p_copper, boot_leather_paint=p_brocade_plum)))
    pads3, mnt3 = _dorsal_pad(f"clh_{sex}_neural_choir_rack", p_gold, host_torso=h_t3)
    organ3, _ = _dorsal_box(f"clh_{sex}_choir_plinth", mnt3, -0.02, 0.0, 0.21, 0.24, 0.095, p_copper)
    pipes3 = [
        _tag_pbr(horn(
            f"clh_{sex}_synapse_vial_{kv}",
            [
                mnt3 + np.array([dx_v, 0.010, 0.04]),
                mnt3 + np.array([dx_v, 0.046, 0.12]),
                mnt3 + np.array([dx_v, 0.048, 0.22 + (0.035 if kv == 1 else 0.0)]),
            ],
            0.022, 0.020, p_biogel_lime, n=10, rows=6, rigid_joint="Spine2",
        ), emissive="#38f24a", emissive_energy=2.2)
        for kv, dx_v in enumerate((-0.062, 0.0, 0.062))
    ]
    items.append(_clh_compile(f"clh_{sex}_neural_choir_rack", "Tri-Phylactery Biogel Neural-Choir Dorsal Organ-Rack", "back", [*pads3, *_lock_dorsal([organ3, *pipes3])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 9: `brass_ossuary_artificer` (`msh_yusar_surgical_bone_saw_whip`)
    # -------------------------------------------------------------------------------------------------------
    bw4 = _spherical_skull_dome(f"clh_{sex}_ossuary_dome_b", p_brass, f_brow=0.64, f_low=-0.09, ease=0.0182)
    bnd4 = crown_band(f"clh_{sex}_ossuary_dome_r", p_porcelain, f0=0.61, f1=0.71, ease=0.0208, flare=0.004)
    vis4 = _porcelain_skull_visor(f"clh_{sex}_ossuary_dome", p_porcelain, p_biogel_teal, "#38f24a")
    items.append(_clh_compile(f"clh_{sex}_ossuary_skull_dome", "Hammered Brass & Porcelain Cranial-Artificer Skull-Dome", "head",
                              [bw4, bnd4, *vis4], covers_hair=True, covers_face=True))

    e_t4, h_t4 = _build_lich_cuirass_torso(
        f"clh_{sex}_ossuary_thorax", "Ribbed Brass-Ossuary & Hex-Weave Cranial Artificer Cuirass",
        p_brass, p_porcelain, p_hex_obsidian, p_hex_obsidian, p_biogel_teal, "#38f24a", "ancients/glyph-band",
    )
    items.append(e_t4)
    items.append(_clh_compile(f"clh_{sex}_ossuary_claws", "Articulated Brass & Porcelain Surgical Artificer Gauntlets", "gloves",
                              pf.forged_plate_gauntlets(f"clh_{sex}_ossuary_claws", p_brass, p_porcelain, finger_paint=p_brass)))
    tr4 = _clh_trousers(f"clh_{sex}_ossuary_legs", p_hex_obsidian)
    tas4 = _flat(pf.forged_tassets(f"clh_{sex}_ossuary_tas", p_brass, trim_paint=p_porcelain, lames=4, ease=0.025))
    items.append(_clh_compile(f"clh_{sex}_ossuary_legs", "Brass-Ossuary Tasseted Hex-Weave Artificer Trousers", "legs", [*tr4, *tas4], legged=True))
    items.append(_clh_compile(f"clh_{sex}_ossuary_sabatons", "Brass & Porcelain Ossuary Artificer Greave-Sabatons", "feet",
                              pf.forged_greaves_and_sabatons(f"clh_{sex}_ossuary_sabatons", p_brass, trim_paint=p_porcelain, boot_leather_paint=p_hex_obsidian)))
    pads4, mnt4 = _dorsal_pad(f"clh_{sex}_ossuary_reliquary", p_brass, host_torso=h_t4)
    rel4, c_r4 = _dorsal_box(f"clh_{sex}_ossuary_ark", mnt4, -0.01, 0.0, 0.21, 0.27, 0.105, p_brass)
    arm4L = horn(f"clh_{sex}_servo_L", [mnt4 + np.array([-0.068, 0.008, 0.06]), mnt4 + np.array([-0.135, 0.065, 0.20]), mnt4 + np.array([-0.095, 0.035, 0.28])], 0.014, 0.007, p_titanium, n=8, rows=6, rigid_joint="Spine2")
    arm4R = horn(f"clh_{sex}_servo_R", [mnt4 + np.array([0.068, 0.008, 0.06]), mnt4 + np.array([0.135, 0.065, 0.20]), mnt4 + np.array([0.095, 0.035, 0.28])], 0.014, 0.007, p_titanium, n=8, rows=6, rigid_joint="Spine2")
    skull_med4 = rosette(f"clh_{sex}_ossuary_med", c_r4 + np.array([0.0, 0.056, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.030, p_porcelain, n=12, thick=0.010, rigid_joint="Spine2")
    items.append(_clh_compile(f"clh_{sex}_ossuary_reliquary", "Gilded Brass Ossuary Ark & Twin Surgical Servo-Arms", "back", [*pads4, *_lock_dorsal([rel4, arm4L, arm4R, skull_med4])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 10: `arch_revenant_overlord` (`relic_ornate_assault_rifle`)
    # -------------------------------------------------------------------------------------------------------
    bw5 = _spherical_skull_dome(f"clh_{sex}_overlord_crown_b", p_gold, f_brow=0.64, f_low=-0.09, ease=0.0185)
    vis5 = _porcelain_skull_visor(f"clh_{sex}_overlord_crown", p_porcelain, p_biogel_cryo, "#2ee6f2", third_eye=True)
    c_hd5 = a_h + (b_h - a_h) * 0.54
    v_bw5 = bw5.P.reshape(-1, 3)
    horns5 = []
    for s_tag, sgn in (("L", 1.0), ("R", -1.0)):
        u_sp = left_h * (sgn * 0.85) + up_h * 0.52 - bk_h * 0.10
        u_sp /= max(float(np.linalg.norm(u_sp)), 1e-9)
        p_t5 = v_bw5[int(np.argmin(np.linalg.norm(v_bw5 - (c_hd5 + u_sp * 0.115)[None, :], axis=1)))].copy()
        horns5.append(horn(
            f"clh_{sex}_overlord_spire_{s_tag}",
            [
                p_t5 - u_sp * 0.005,
                p_t5 + left_h * (sgn * 0.024) + up_h * 0.048,
                p_t5 + left_h * (sgn * 0.008) + up_h * 0.092 + bk_h * 0.014,
            ],
            0.015, 0.005, p_gold, n=10, rows=6, rigid_joint="Head",
        ))
    items.append(_clh_compile(f"clh_{sex}_overlord_crown_skull", "Crowned Sovereign Gold & Porcelain Arch-Revenant Death-Mask", "head",
                              [bw5, *vis5, *horns5], covers_hair=True, covers_face=True))

    e_t5, _ = _build_lich_cuirass_torso(
        f"clh_{sex}_overlord_cuirass", "Imperial Gold, Porcelain & Hex-Weave Arch-Revenant Cuirass",
        p_gold, p_porcelain, p_hex_violet, p_brocade_plum, p_biogel_cryo, "#2ee6f2", "ancient/baroque-scroll",
    )
    items.append(e_t5)
    items.append(_clh_compile(f"clh_{sex}_overlord_gauntlets", "Imperial Gold & Porcelain Arch-Revenant Claw-Gauntlets", "gloves",
                              pf.forged_plate_gauntlets(f"clh_{sex}_overlord_gauntlets", p_gold, p_porcelain, finger_paint=p_gold)))
    tr5 = _clh_trousers(f"clh_{sex}_overlord_legs", p_hex_violet)
    _tag_pbr(tr5, pattern="ancient/baroque-scroll", pat_albedo_mix=0.68)
    tas5 = _flat(pf.forged_tassets(f"clh_{sex}_overlord_tas", p_gold, trim_paint=p_porcelain, lames=4, ease=0.026))
    items.append(_clh_compile(f"clh_{sex}_overlord_legs", "Gold-and-Porcelain Tasseted Hex-Weave Overlord Greave-Breeches", "legs", [*tr5, *tas5], legged=True))
    items.append(_clh_compile(f"clh_{sex}_overlord_sabatons", "Sovereign Gold & Porcelain Arch-Revenant Sabatons", "feet",
                              pf.forged_greaves_and_sabatons(f"clh_{sex}_overlord_sabatons", p_gold, trim_paint=p_porcelain, boot_leather_paint=p_hex_violet)))
    cp5 = cape(f"clh_{sex}_overlord_mantle_c", core.KNEE - 0.08, p_brocade_plum, span=0.52, ease=0.032, flare=0.090, back_push=0.022)
    _tag_pbr(cp5, pattern="ancient/baroque-scroll", pat_albedo_mix=0.72)
    items.append(_clh_compile(f"clh_{sex}_overlord_mantle", "Imperial Baroque-Scroll & Gold Arch-Revenant Sovereign Mantle", "back", [cp5]))

    assert len(items) == 30, f"Expected 30 native expansion pieces for sex={sex}, got {len(items)}"
    return items


# ===========================================================================================================
# 5. 10-TIER `peoples.json` OVERLAY (`10/10` 100% NATIVE `clh_*`, `Decimal("1.000000")`)
# ===========================================================================================================
CYBER_LICHES_TIERS: List[List[Any]] = [
    ["voltaic_lich",            0.14],
    ["reliquary_lich",          0.13],
    ["alchemical_lich",         0.13],
    ["tentacle_lich",           0.09],
    ["tentacle_lich_deployed",  0.06],
    ["cryo_sarcophagus_warden", 0.11],
    ["plasma_lance_cenobite",   0.10],
    ["neural_choir_hierophant", 0.09],
    ["brass_ossuary_artificer", 0.09],
    ["arch_revenant_overlord",  0.06],
]

ALL_LICH_LABELS: Dict[str, str] = {
    "voltaic_lich":            "Voltaic Arc-Lich (Tesla Capacitor & Violet Brocade Robes)",
    "reliquary_lich":          "Pharaonic Reliquary-Lich (Obsidian-Gold Twin Pylons & Servo-Claws)",
    "alchemical_lich":         "Alchemical Rebreather-Lich (Tri-Optic Brass Dome & Alembic Tabard)",
    "tentacle_lich":           "Spine-Tentacle Cyber-Lich (Full Skeletal Prosthetics & 6 Tentacles)",
    "tentacle_lich_deployed":  "Spine-Tentacle Cyber-Lich (Extended 6-Tentacle Interface)",
    "cryo_sarcophagus_warden": "Cryo-Sarcophagus Stasis Warden (Porcelain Skull & Biogel Hex-Weave)",
    "plasma_lance_cenobite":   "Plasma-Lance Necro-Cenobite (Hex-Weave Cuirass & Voltaic Halo)",
    "neural_choir_hierophant": "Neural-Choir Phylactery Hierophant (Gold Mitre & Biogel Synapse Robes)",
    "brass_ossuary_artificer": "Brass-Ossuary Cranial Artificer (Gilded Reliquary & Servo-Claws)",
    "arch_revenant_overlord":  "Arch-Revenant Sovereign Overlord (Imperial Gold, Porcelain & Hex-Weave)",
}


def _all_outfits_for_sex(s: str, base_outfits: Dict[str, Any]) -> Dict[str, Dict[str, Any]]:
    def _keep_hold(tid: str, fallback: Optional[Dict[str, str]] = None) -> Optional[Dict[str, str]]:
        cur = (base_outfits.get(tid) or {}).get("hold")
        return copy.deepcopy(cur) if cur else fallback

    out: Dict[str, Dict[str, Any]] = {
        "voltaic_lich": {
            "head":   f"clh_{s}_voltaic_skull",
            "torso":  f"clh_{s}_voltaic_robe",
            "back":   f"clh_{s}_voltaic_capacitor",
            "gloves": f"clh_{s}_voltaic_gauntlets",
            "legs":   f"clh_{s}_voltaic_greaves",
            "feet":   f"clh_{s}_voltaic_boots",
            "beard":  None,
        },
        "reliquary_lich": {
            "head":   f"clh_{s}_reliquary_headdress",
            "torso":  f"clh_{s}_reliquary_robe",
            "back":   f"clh_{s}_reliquary_servo_arms",
            "gloves": f"clh_{s}_reliquary_gauntlets",
            "legs":   f"clh_{s}_reliquary_trousers",
            "feet":   f"clh_{s}_reliquary_sabatons",
            "beard":  None,
        },
        "alchemical_lich": {
            "head":   f"clh_{s}_alchem_rebreather",
            "torso":  f"clh_{s}_alchem_coat",
            "back":   f"clh_{s}_alchem_manifold",
            "gloves": f"clh_{s}_alchemical_gauntlets",
            "legs":   f"clh_{s}_alchemical_trousers",
            "feet":   f"clh_{s}_alchemical_boots",
            "beard":  None,
        },
        "tentacle_lich": {
            "head":   f"clh_{s}_cyber_skull",
            "torso":  f"clh_{s}_cyber_chassis",
            "back":   f"clh_{s}_spine_tentacles",
            "gloves": f"clh_{s}_cyber_arms",
            "legs":   f"clh_{s}_cyber_legs",
            "feet":   f"clh_{s}_cyber_feet",
            "beard":  None,
        },
        "tentacle_lich_deployed": {
            "head":   f"clh_{s}_cyber_skull",
            "torso":  f"clh_{s}_cyber_chassis",
            "back":   f"clh_{s}_spine_tentacles_extended",
            "gloves": f"clh_{s}_cyber_arms",
            "legs":   f"clh_{s}_cyber_legs",
            "feet":   f"clh_{s}_cyber_feet",
            "beard":  None,
        },
        "cryo_sarcophagus_warden": {
            "head":   f"clh_{s}_cryo_skull_helm",
            "torso":  f"clh_{s}_cryo_hex_cuirass",
            "gloves": f"clh_{s}_cryo_gauntlets",
            "legs":   f"clh_{s}_cryo_greave_legs",
            "feet":   f"clh_{s}_cryo_sabatons",
            "back":   f"clh_{s}_cryo_sarcophagus_pack",
            "beard":  None,
            "hold":   {"R": "msh_ancient_pneumatic_harpoon_rifle"},
        },
        "plasma_lance_cenobite": {
            "head":   f"clh_{s}_cenobite_pin_skull",
            "torso":  f"clh_{s}_cenobite_cuirass",
            "gloves": f"clh_{s}_cenobite_gauntlets",
            "legs":   f"clh_{s}_cenobite_legs",
            "feet":   f"clh_{s}_cenobite_sabatons",
            "back":   f"clh_{s}_cenobite_halo_pack",
            "beard":  None,
            "hold":   {"R": "msh_yuni_thermal_breach_lance"},
        },
        "neural_choir_hierophant": {
            "head":   f"clh_{s}_hierophant_mitre",
            "torso":  f"clh_{s}_hierophant_vestment",
            "gloves": f"clh_{s}_hierophant_gauntlets",
            "legs":   f"clh_{s}_hierophant_robes",
            "feet":   f"clh_{s}_hierophant_sabatons",
            "back":   f"clh_{s}_neural_choir_rack",
            "beard":  None,
            "hold":   {"R": "msh_lich_voltaic_phylactery_crozier"},
        },
        "brass_ossuary_artificer": {
            "head":   f"clh_{s}_ossuary_skull_dome",
            "torso":  f"clh_{s}_ossuary_thorax",
            "gloves": f"clh_{s}_ossuary_claws",
            "legs":   f"clh_{s}_ossuary_legs",
            "feet":   f"clh_{s}_ossuary_sabatons",
            "back":   f"clh_{s}_ossuary_reliquary",
            "beard":  None,
            "hold":   {"R": "msh_yusar_surgical_bone_saw_whip"},
        },
        "arch_revenant_overlord": {
            "head":   f"clh_{s}_overlord_crown_skull",
            "torso":  f"clh_{s}_overlord_cuirass",
            "gloves": f"clh_{s}_overlord_gauntlets",
            "legs":   f"clh_{s}_overlord_legs",
            "feet":   f"clh_{s}_overlord_sabatons",
            "back":   f"clh_{s}_overlord_mantle",
            "beard":  None,
            "hold":   {"R": "relic_ornate_assault_rifle"},
        },
    }
    for tid_leg, fb in (
        ("voltaic_lich", {"R": "msh_ancient_pneumatic_harpoon_rifle"}),
        ("reliquary_lich", {"R": "msh_lich_voltaic_phylactery_crozier"}),
        ("alchemical_lich", None),
        ("tentacle_lich", None),
        ("tentacle_lich_deployed", None),
    ):
        hld = _keep_hold(tid_leg, fb)
        if hld:
            out[tid_leg]["hold"] = hld
    return out


def _build_people_entry() -> Dict[str, Any]:
    peoples_raw = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    base_entry = copy.deepcopy(next(p for p in peoples_raw if p["id"] == CULTURE_ID))
    base_m = base_entry.get("outfits", {}).get("male", {})
    base_f = base_entry.get("outfits", {}).get("female", {})
    base_entry["godot_native"] = True
    base_entry["note"] = (
        "100% Godot-native v2 (`clh_*`, 10 symmetric M+F tiers = 110 pieces): Necro-cybernetic arch-technomancers "
        "and skeletal prosthetic liches uniting all 5 core Cyber-Lich archetypes (`voltaic_lich`, `reliquary_lich`, "
        "`alchemical_lich`, `tentacle_lich`, `tentacle_lich_deployed`) with 5 sovereign necro-cybernetic orders "
        "(`cryo_sarcophagus_warden`, `plasma_lance_cenobite`, `neural_choir_hierophant`, `brass_ossuary_artificer`, "
        "`arch_revenant_overlord`) in 1K PBR + `UV2` beveled regalia."
    )
    base_entry["tiers"] = CYBER_LICHES_TIERS
    base_entry["tier_labels"] = ALL_LICH_LABELS
    base_entry["outfits"] = {
        "male":   _all_outfits_for_sex("m", base_m),
        "female": _all_outfits_for_sex("f", base_f),
    }
    return base_entry


def _verify_compiled_items(items: Sequence[Dict[str, Any]]) -> None:
    for it in items:
        assert it["id"].startswith("clh_"), f"Non-clh ID: {it['id']}"
        gp = GODOT_CHAR_DIR / it["glb"]
        assert gp.exists(), f"Missing GLB: {gp}"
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
    with clh_motif_scope():
        print("[cyber_liches_native] Compiling 55 mpfb_male Cyber-Lich garments (10 tiers, clh_m_*)...")
        set_body("mpfb_male")
        male_items = _port_legacy_5_tiers_for_sex("m") + build_native_cyber_liches_for_sex("m")

        print("[cyber_liches_native] Compiling 55 mpfb_female Cyber-Lich garments (10 tiers, clh_f_*)...")
        set_body("mpfb_female")
        female_items = _port_legacy_5_tiers_for_sex("f") + build_native_cyber_liches_for_sex("f")

    people_entry = _build_people_entry()
    dec_sum = sum(Decimal(str(w)) for _, w in people_entry["tiers"])
    assert dec_sum == Decimal("1.000000") or dec_sum == Decimal("1.00"), f"Tier shares sum to {dec_sum} != 1.0!"
    assert len(people_entry["tiers"]) == 10, f"Expected 10 tiers, got {len(people_entry['tiers'])}!"
    assert len(male_items) == 55 and len(female_items) == 55, f"Expected 55M+55F, got {len(male_items)}M+{len(female_items)}F!"

    _verify_compiled_items(male_items)
    _verify_compiled_items(female_items)

    m_ids = {it["id"]: it["slot"] for it in male_items}
    f_ids = {it["id"]: it["slot"] for it in female_items}
    props_db = {p["id"] for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}

    for sex_key, id_map in (("male", m_ids), ("female", f_ids)):
        assert len(people_entry["outfits"][sex_key]) == 10
        for tid, outf in people_entry["outfits"][sex_key].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                assert gid in id_map and id_map[gid] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
                assert gid.startswith("clh_"), f"Non-clh outfit piece {gid} in {sex_key}.{tid}.{sl}"
            for hk in ("R", "L"):
                if hk in outf.get("hold", {}):
                    assert outf["hold"][hk] in props_db, f"Missing prop {outf['hold'][hk]} in {sex_key}.{tid}"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
