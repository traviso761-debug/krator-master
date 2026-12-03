"""Godot-Native Kimr (*Labyrinth Canyon Megafauna Herders & Wardens*) Expansion Builder (`kimr_native.py`).

Expands `kimr` from 8 -> 12 symmetric `mpfb_male` + `mpfb_female` tiers under STRICT `0.00` METALNESS LAW:
  - Preserves all 8 existing `peoples.json` tiers (`kimr_*` merged from `kit.json` via `KCharNativeKits.merge_kit`)
  - Compiles 4 new bespoke Godot-native v2 1K PBR + `UV2` beveled M+F tiers (`4 x 6 x 2 = 48` garments, `kmn_{m,f}_*`),
    specifically matching & equipping all 4 previously unequipped Kimr cultural props in `props.json`:
      9. `aurochs_horn_bowman`     — Labyrinth Twin-Horn Archer (`L: msh_kimr_aurochs_horn_bow`)
     10. `labyrinth_labrys_warden` — Tapu'at Gate Double-Axe Warden (`R: msh_kimr_aurochs_labrys`)
     11. `horned_dory_champion`    — Aurochs-Horned Labyrinth Dory Champion (`R: msh_kimr_bronze_horned_cestus_spear`, `L: msh_kimr_labyrinth_shield`)
     12. `melyn_cheese_steward`    — Kiva Granary Melyn-Curd & Melon Steward (`R: kimr_melyn_horn_cup`, `L: kimr_wild_melyn_wedge`)
  - STRICT KIMR `0.00` METALNESS TABOO (`garments-and-armor.md` §3.4):
      Zero `metal.*` fabrics; exclusively `armor.lamellar.horn`, `armor.osteoderm.scute`,
      `stone.obsidian.pancake_flaked`, `leather.chitin.carapace`, `armor.lamellar.chitin`,
      `straw.reed.plaited`, `leather.buckskin`, `cloth.wool`, `cloth.cotton.coarse`, and
      `patterns/kimr/*` (`madder-labyrinth-weave`, `turquoise-spondylus-mosaic`, `handprints`, `labyrinth`, `kilt-band`),
      with `metallic = 0.00` verified across 100% of pixels & glTF materials.
  - Emits isolated manifest `godot/tools/godot_native_garments/out/kimr_manifest.json` (`0` files in `core/charactermodels/`).

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/kimr_native.py
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from contextlib import contextmanager
import copy
import io
import json
import math
import struct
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

import compiler as _compiler
from compiler import (
    compile_godot_garment,
    register_palette,
    write_culture_manifest,
)
import glbio
from garments import core
from garments import paint as paint_mod
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame, frame
from garments.paint import P, B, PN, WOOL, COTTON, leathery
from garments.types.torso import torso_tube, collar_disc, band, cape
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots, sandal
from garments.types.headgear import head_landmarks_exact, brim, horn
from garments.types.accoutrements import blob, tube as _acc_tube, rosette
from garments.types import plate_forge as pf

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
# 1. KIMR ZERO-METAL PALETTE & ON-DISK PATTERN SHEETS (`patterns/kimr/*`)
# ===========================================================================================================
KMN_PALETTE_HEX = {
    "kmn_aurochs_dark":    "#483c2c",
    "kmn_aurochs_amber":   "#966e46",
    "kmn_horn_cream":      "#d8be88",
    "kmn_mammoth_ivory":   "#ebe1cc",
    "kmn_osteoderm_bone":  "#ccb997",
    "kmn_obsidian_jet":    "#191a1e",
    "kmn_chitin_ochre":    "#8f5d44",
    "kmn_chitin_dark":     "#4d3126",
    "kmn_madder_red":      "#9c2e24",
    "kmn_canyon_ochre":    "#c97a32",
    "kmn_kaolin_white":    "#e8e2d5",
    "kmn_soot_black":      "#201c1a",
    "kmn_turquoise":       "#2ca49c",
    "kmn_spondylus_coral": "#d8573b",
    "kmn_smoke_buckskin":  "#ab8964",
    "kmn_sloth_rawhide":   "#735840",
    "kmn_melyn_saffron":   "#ebb038",
    "kmn_melyn_rind":      "#5d7846",
    "kmn_yucca_reed":      "#c4ab76",
    "kmn_turkey_umber":    "#594232",
}

KMN_PATTERNS = {
    "kmn_madder_labyrinth": "kimr/madder-labyrinth-weave",
    "kmn_turq_spondylus":   "kimr/turquoise-spondylus-mosaic",
    "kmn_handprints":       "kimr/handprints",
    "kmn_labyrinth":        "kimr/labyrinth",
    "kmn_kilt_band":        "kimr/kilt-band",
    "kmn_bowl_band":        "kimr/bowl-band",
    "kmn_shield_motif":     "kimr/shield",
}
_KMN_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 512:
        return rp
    return None


def verify_kmn_patterns() -> None:
    for k, rel in KMN_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None or rp.stat().st_size < 1024:
            raise FileNotFoundError(f"Missing Kimr pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_kmn_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.22) -> np.ndarray:
    if key not in _KMN_MOTIF_CACHE:
        rel = KMN_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _KMN_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _KMN_MOTIF_CACHE[key]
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
def kmn_motif_scope():
    verify_kmn_patterns()
    register_palette(KMN_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in KMN_PATTERNS:
            return _sample_kmn_motif(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# 2. GEOMETRY, LAYER-AUDIT & STRICT ZERO-METAL ENFORCEMENT HELPERS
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
        cur["metallic"] = 0.0
        cur["disable_auto_band_metal"] = True
        pt.pbr = cur
    return parts_or_part


def _enforce_zero_metal_glb(glb_path: Path) -> None:
    """Guarantee `metallicFactor == 0.0` AND `ORM[..., 2] == 0` (PNG lossless 512x512 ORM if JPEG leaked >0 in B)."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    changed = False
    for mat in j.get("materials", []):
        pbr = mat.get("pbrMetallicRoughness")
        if isinstance(pbr, dict) and float(pbr.get("metallicFactor", 1.0)) != 0.0:
            pbr["metallicFactor"] = 0.0
            changed = True

    bv_blobs: Dict[int, bytes] = {}
    for idx_bv, bv_meta in enumerate(j["bufferViews"]):
        o = bv_meta.get("byteOffset", 0)
        bv_blobs[idx_bv] = bytes(b[o:o + bv_meta["byteLength"]])

    for im_meta in j.get("images", []):
        if str(im_meta.get("name", "")).endswith("_orm"):
            ibv = im_meta["bufferView"]
            arr = np.asarray(Image.open(io.BytesIO(bv_blobs[ibv])).convert("RGB"), dtype=np.uint8).copy()
            if int(arr[..., 2].max()) > 0 or im_meta.get("mimeType") != "image/png" or len(bv_blobs[ibv]) > 95000:
                arr[..., 2] = 0
                q_im = Image.fromarray(arr, "RGB").quantize(colors=64, method=Image.FASTOCTREE, dither=Image.NONE)
                pal = list(q_im.getpalette() or [])
                for i_p in range(len(pal) // 3):
                    pal[3 * i_p + 2] = 0
                q_im.putpalette(pal)
                buf = io.BytesIO()
                q_im.save(buf, "PNG", optimize=True)
                bv_blobs[ibv] = buf.getvalue()
                im_meta["mimeType"] = "image/png"
                changed = True

    if changed:
        buf_parts = []
        off = 0
        for idx_bv, bv_meta in enumerate(j["bufferViews"]):
            data = bv_blobs[idx_bv]
            pad = (-off) % 4
            buf_parts.append(b"\0" * pad)
            off += pad
            bv_meta["byteOffset"] = off
            bv_meta["byteLength"] = len(data)
            buf_parts.append(data)
            off += len(data)
        binb = b"".join(buf_parts) + b"\0" * ((-off) % 4)
        j["buffers"] = [{"byteLength": len(binb)}]
        js = json.dumps(j, separators=(",", ":")).encode()
        js += b" " * ((-len(js)) % 4)
        out_bytes = (
            struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
            + struct.pack("<II", len(js), 0x4E4F534A) + js
            + struct.pack("<II", len(binb), 0x004E4942) + binb
        )
        glb_path.write_bytes(out_bytes)


def _kmn_compile(gid: str, label: str, slot: str, parts: Sequence[Any], covers_hair: bool = False, covers_face: bool = False, legged: bool = False, open_torso: bool = False) -> Dict[str, Any]:
    flat_pts = _flat(parts)
    for pt in flat_pts:
        pnt = dict(getattr(pt, "paint", None) or {})
        fab = str(pnt.get("fabric") or "cloth.wool").lower()
        # Rewrite any `plate_forge.ensure_armor_metal` fallback (`metal.*`) to zero-metal Kimr horn/osteoderm!
        if fab.startswith("metal.") or "steel" in fab or "bronze" in fab or "iron" in fab or "gold" in fab or "brass" in fab:
            pnt["fabric"] = "armor.lamellar.horn"
        elif fab in ("beads.glass", "shell.nacre", "stone.ammolite.opalshell"):
            pnt["fabric"] = "leather.chitin.carapace"
        pt.paint = pnt

        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d["metallic"] = 0.0
        pbr_d["disable_auto_band_metal"] = True
        pbr_d.pop("pbr_bands", None)
        pt.pbr = pbr_d

    ent = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture="kimr",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    _enforce_zero_metal_glb(GODOT_CHAR_DIR / ent["glb"])
    if open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
    return ent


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


def _tapered_sleeves(gid: str, paint: Any, ease: float = 0.015, ease_end: float = 0.0078, f_end: float = 0.80) -> List[Part]:
    out = []
    for s in (L, R):
        a, e, h = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        path = [a, e, e + (h - e) * f_end] if f_end > 0.52 else [a, a + (e - a) * (f_end / 0.50)]
        out.append(limb_tube(
            f"{gid}_slv_{s[0]}", None, None, ease, paint, n=28, rows=14,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.135, role="sleeve", side=s[0],
        ))
    return out


def _proud_shawl(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.088, scallop: float = 0.0, clearance: float = 0.0098) -> Part:
    sh = collar_disc(name, min(float(width), 0.120), paint, drop=min(float(drop), 0.100), rows=9, n=52, scallop=scallop, ease=0.022)
    sh.P[0, :, 2] += 0.006
    sh.P[1, :, 2] += 0.003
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
                        sh.P[r_i, c_i, 2] = (core.TOP + 0.12 - float(hd)) + 0.022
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
    sh.role = "band"
    return sh


def _proud_crossed_sash(name: str, paint: Any, host_parts: Any, width: float = 0.056, clearance: float = 0.0098) -> Part:
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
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
        m = (np.abs(surf[:, 0] - tx) <= 0.016) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.020) & (surf[:, 1] < -0.03)
        if not m.any():
            m = (np.abs(surf[:, 0] - tx) <= 0.028) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.028) & (surf[:, 1] < -0.03)
        if m.any():
            y_front = float(np.percentile(surf[m, 1], 8))
    n_out = np.array([float(x_off) * 1.8, -1.0, 0.0], dtype=np.float64)
    n_out /= np.linalg.norm(n_out)
    side_v = np.cross(np.array([0.0, 0.0, 1.0]), n_out)
    side_v /= np.linalg.norm(side_v)
    p_ctr = np.array([tx, y_front - 0.0040, float(z_pos)], dtype=np.float64)
    pt = rosette(name, p_ctr, n_out, side_v, float(radius), paint, n=16, thick=0.011)
    pt.role = "band"
    pt.no_conform = True
    return pt


def _cuff_wraps(gid: str, paint: Any, f0: float = 0.50, f1: float = 0.95, bead_paint: Any = None) -> List[Part]:
    out = []
    for side in (L, R):
        c28 = sleeve(f"{gid}_cuff_{side[0]}", side, paint, f0=f0, f1=f1, ease=0.0085, flare=0.003, rows=9, n=28)
        c28.role = "cuff"
        c28.side = side[0]
        R_c = c28.P.shape[0]
        for r_i in range(R_c):
            ctr = c28.P[r_i].mean(axis=0)
            d = c28.P[r_i] - ctr
            nrm = np.linalg.norm(d, axis=1, keepdims=True)
            boost = 0.0038 if r_i == R_c - 1 else (0.0080 if r_i == 0 else 0.0073)
            c28.P[r_i] = ctr + d * ((nrm + boost) / np.maximum(nrm, 1e-6))
        out.append(c28)
        if bead_paint is not None:
            for kb, fb in enumerate((0.66, 0.84)):
                bg = sleeve(f"{gid}_shellband{kb}_{side[0]}", side, bead_paint, f0=fb - 0.04, f1=fb + 0.04, ease=0.0165, flare=0.001, rows=4, n=28)
                bg.role = "cuff"
                bg.side = side[0]
                out.append(bg)
    return out


def _sealed_gloves(gid: str, cuff_paint: Any, hand_paint: Any, finger_paint: Any = None, f0: float = 0.44, ease: float = 0.0155) -> List[Part]:
    raw = list(full_gloves(gid, cuff_paint, hand_paint, finger_paint=finger_paint, f0=f0, ease=ease))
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
                elif r_i == 0:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0080) / np.maximum(nrm, 1e-6))
                else:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0073) / np.maximum(nrm, 1e-6))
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


def _welt_boots(gid: str, sole_paint: Any, shaft_paint: Any, cuff_paint: Any = None, top: float = 0.36, ease_top: float = 0.0090) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=ease_top, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.000)
    return bt


def _safe_sandals(gid: str, sole_paint: Any, strap_paint: Any) -> List[Part]:
    pts = list(sandal(f"{gid}_snd", sole_paint, strap_paint))
    for pt in pts:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.000)
        if "strap" in getattr(pt, "name", ""):
            pt.role = "band"
    return pts


def _spherical_skull_dome(name: str, paint: Any, f_brow: float = 0.64, f_low: float = -0.09, ease: float = 0.0175, crown_lift: float = 0.0180, rows: int = 16, n: int = 40) -> Part:
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.10, 0.635)
    ease_use = max(float(ease), 0.0165)
    z_skull_apex = float(core.CO[:, 2].max())
    z_cap_max = z_skull_apex + min(float(crown_lift), 0.0205)

    c_sph = a + (b - a) * 0.54
    h_top = first_hit(c_sph, up)
    r_top = (float(h_top) if (h_top is not None and 0.05 < h_top < 0.18) else 0.112) + min(float(crown_lift), 0.0190)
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
                clr_s = (1.0 - s_top) * ease_use + s_top * min(float(crown_lift), 0.0190)
                pt = c_sph + u_sph * (rs_base + clr_s)
            if float(pt[2]) > z_cap_max:
                pt[2] = z_cap_max
            Q[i, j] = pt

    Q[-1] = apex + (Q[-1] - apex) * 0.05
    Q[-1, :, 2] = np.minimum(Q[-1, :, 2], z_cap_max)
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")


def _aurochs_horns_pair(gid: str, dome_pt: Part, horn_paint: Any, sweep_fwd: float = 0.075, rise: float = 0.095, spread: float = 0.085) -> List[Part]:
    a, b, up, bk, left = head_frame()
    fwd = -bk
    out = []
    for sgn, tag in ((1.0, "L"), (-1.0, "R")):
        lat = left * sgn
        base_c = a + (b - a) * 0.68 + lat * 0.072 + fwd * 0.015
        pts = [
            base_c - lat * 0.006,
            base_c + lat * (spread * 0.55) + up * (rise * 0.25) + fwd * (sweep_fwd * 0.30),
            base_c + lat * spread + up * (rise * 0.68) + fwd * (sweep_fwd * 0.72),
            base_c + lat * (spread * 0.78) + up * rise + fwd * sweep_fwd,
        ]
        hp = tube(f"{gid}_horn_{tag}", pts, [0.021, 0.005], horn_paint, n=10, rigid_joint="Head")
        out.append(hp)
    return out


def _dorsal_pad(gid: str, pad_paint: Any, size: Tuple[float, float, float] = (0.19, 0.042, 0.23), z_center: Optional[float] = None) -> Tuple[List[Part], np.ndarray]:
    zc = (core.CHEST - 0.012) if z_center is None else float(z_center)
    hw = 0.5 * float(size[0])
    hh = 0.5 * float(size[2])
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
            camber = -0.0020 * ((x_raw / max(hw, 1e-4)) ** 2)
            Q[r_i, j] = [xx, y_mount + camber, zz]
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


def _mount_blob_on_pad(name: str, p_mount: np.ndarray, dz: float, dx: float, size: Tuple[float, float, float], paint: Any, sink: float = 0.0030) -> Tuple[Part, np.ndarray]:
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


def _dorsal_cape(name: str, paint: Any, z_bot: float) -> Part:
    """Gate 5B / 5D / 5F compliant dorsal cloth cape (`rows 0..3` at `+16..22 mm`, monotonic posterior slope, zero rigid sub-parts)."""
    cp = cape(name, z_bot, paint, n=26, rows=16, span=0.44, flare=0.085)
    R_c = cp.P.shape[0]
    for r_i in range(R_c):
        u = r_i / float(max(R_c - 1, 1))
        zz = float(cp.P[r_i, :, 2].mean())
        for c_i in range(cp.P.shape[1]):
            xx = float(cp.P[r_i, c_i, 0])
            ro = np.array([xx, 0.36, zz], dtype=np.float64)
            hd = first_hit(ro, np.array([0.0, -1.0, 0.0]), maxd=0.34, bvh=core.BVH)
            y_skin = (0.36 - float(hd)) if hd is not None else 0.105
            target_off = 0.016 + 0.066 * (u ** 1.15)
            cp.P[r_i, c_i, 1] = max(float(cp.P[r_i, c_i, 1]), y_skin + target_off)
            if r_i > 0:
                cp.P[r_i, c_i, 1] = max(float(cp.P[r_i, c_i, 1]), float(cp.P[r_i - 1, c_i, 1]) - 0.002)
    return cp


# ===========================================================================================================
# 3. SHARED KIMR ZERO-METAL PAINTS (`patterns/kimr/*`)
# ===========================================================================================================
def _p_horn_lamellar(base: str = "kmn_aurochs_dark", trim: str = "kmn_horn_cream") -> Any:
    return P(base, 0.04, [
        B("top", 0.0, 0.016, "solid", trim),
        B("bottom", 0.0, 0.020, "solid", trim),
    ], [
        PN(0.0, 1.0, "kmn_labyrinth", trim, base, 0.18),
    ], fabric="armor.lamellar.horn")


def _p_osteoderm(base: str = "kmn_osteoderm_bone", trim: str = "kmn_madder_red") -> Any:
    return P(base, 0.05, [
        B("top", 0.0, 0.015, "solid", "kmn_mammoth_ivory"),
        B("bottom", 0.0, 0.022, "solid", trim),
    ], [
        PN(0.0, 1.0, "kmn_shield_motif", "kmn_soot_black", base, 0.18),
    ], fabric="armor.osteoderm.scute")


def _p_obsidian() -> Any:
    return P("kmn_obsidian_jet", 0.03, [
        B("top", 0.0, 0.014, "solid", "kmn_mammoth_ivory"),
        B("bottom", 0.0, 0.014, "solid", "kmn_spondylus_coral"),
    ], fabric="stone.obsidian.pancake_flaked")


def _p_chitin_carapace(base: str = "kmn_chitin_ochre", trim: str = "kmn_horn_cream") -> Any:
    return P(base, 0.04, [
        B("top", 0.0, 0.016, "solid", trim),
        B("bottom", 0.0, 0.020, "solid", "kmn_chitin_dark"),
    ], [
        PN(0.0, 1.0, "kmn_labyrinth", trim, base, 0.16),
    ], fabric="leather.chitin.carapace")


def _p_turq_spondylus() -> Any:
    return P("kmn_turquoise", 0.03, [
        B("top", 0.0, 0.012, "solid", "kmn_soot_black"),
        B("bottom", 0.0, 0.012, "solid", "kmn_spondylus_coral"),
    ], [
        PN(0.0, 1.0, "kmn_turq_spondylus", "kmn_spondylus_coral", "kmn_turquoise", 0.18),
    ], fabric="leather.chitin.carapace")


def _p_madder_weave(base: str = "kmn_madder_red", border: str = "kmn_kaolin_white") -> Any:
    return P(base, 0.06, [
        B("top", 0.0, 0.018, "solid", border),
        B("bottom", 0.0, 0.038, "kmn_madder_labyrinth", border, base),
    ], [
        PN(0.0, 1.0, "kmn_madder_labyrinth", border, base, 0.20),
    ], fabric="cloth.wool")


def _p_kilt_band(base: str = "kmn_kaolin_white", fg: str = "kmn_madder_red") -> Any:
    return P(base, 0.05, [
        B("top", 0.0, 0.018, "solid", "kmn_soot_black"),
        B("bottom", 0.0, 0.042, "kmn_kilt_band", fg, base),
    ], [
        PN(0.0, 1.0, "kmn_kilt_band", fg, base, 0.22),
    ], fabric="cloth.cotton.coarse")


# ===========================================================================================================
# 4. FOUR NEW V2 ZERO-METAL TIERS MATCHED TO UNEQUIPPED KIMR PROPS
# ===========================================================================================================
def build_kimr_expansion_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    p_horn = _p_horn_lamellar()
    p_horn_amber = _p_horn_lamellar("kmn_aurochs_amber", "kmn_mammoth_ivory")
    p_osteo = _p_osteoderm()
    p_obs = _p_obsidian()
    p_chit = _p_chitin_carapace()
    p_turq = _p_turq_spondylus()
    p_madder = _p_madder_weave()
    p_kilt = _p_kilt_band()
    p_buck = P("kmn_smoke_buckskin", 0.06, [B("bottom", 0.0, 0.018, "solid", "kmn_sloth_rawhide")], fabric="leather.buckskin")
    p_raw = P("kmn_sloth_rawhide", 0.05, [B("bottom", 0.0, 0.016, "solid", "kmn_soot_black")], fabric="armor.lamellar.rawhide")
    p_reed = P("kmn_yucca_reed", 0.06, [B("bottom", 0.0, 0.022, "kmn_bowl_band", "kmn_soot_black", "kmn_yucca_reed")], [PN(0.0, 1.0, "kmn_bowl_band", "kmn_soot_black", "kmn_yucca_reed", 0.18)], fabric="straw.reed.plaited")
    p_ivory = P("kmn_mammoth_ivory", 0.03, [B("bottom", 0.0, 0.014, "solid", "kmn_canyon_ochre")], fabric="armor.lamellar.horn")
    p_feath = P("kmn_turkey_umber", 0.05, [B("bottom", 0.0, 0.018, "solid", "kmn_kaolin_white")], fabric="plumage.feathers.raptor")

    # -------------------------------------------------------------------------------------------------------
    # TIER 9: `aurochs_horn_bowman` — Matched to `msh_kimr_aurochs_horn_bow` (`L`, dark horn + madder/sinew)
    # -------------------------------------------------------------------------------------------------------
    gid = f"kmn_{s}_bowman_horn_crest_band"
    dome_b = _tag_pbr(_spherical_skull_dome(f"{gid}_cap", p_buck, f_brow=0.65, f_low=-0.06, ease=0.0175, crown_lift=0.0170), pattern="kimr/labyrinth")
    band_b_pts = dome_b.P[1:5].copy()
    for ri in range(band_b_pts.shape[0]):
        ctr = band_b_pts[ri].mean(axis=0)
        band_b_pts[ri] = ctr + (band_b_pts[ri] - ctr) * 1.030
    brow_b = _tag_pbr(Part(f"{gid}_labyrinth_band", band_b_pts, True, ["body"] * len(band_b_pts), p_madder, rigid_joint="Head"), pattern="kimr/madder-labyrinth-weave")
    horns_b = _tag_pbr(_aurochs_horns_pair(gid, dome_b, p_horn, sweep_fwd=0.060, rise=0.075, spread=0.075))
    items.append(_kmn_compile(gid, "Twin Aurochs-Horn Tip & Labyrinth-Woven Archer Headband", "head", [dome_b, brow_b, horns_b], covers_hair=True))

    gid = f"kmn_{s}_bowman_horn_lamellar_vest"
    trunk_b = _tag_pbr(torso_tube(f"{gid}_vest", core.TOP - 0.004, core.WAIST - 0.054, 0.022, p_horn, n=52, rows=22), pattern="kimr/labyrinth")
    slv_b = _tag_pbr(_tapered_sleeves(gid, p_madder, ease=0.015, ease_end=0.0078, f_end=0.78), pattern="kimr/madder-labyrinth-weave")
    _pre_expand_trunk_for_sleeves(trunk_b, slv_b)
    col_b = _tag_pbr(_proud_shawl(f"{gid}_pectoral", 0.098, p_turq, [trunk_b], drop=0.076), pattern="kimr/turquoise-spondylus-mosaic")
    sash_b = _tag_pbr(_proud_crossed_sash(f"{gid}_quiver_sash", p_kilt, [trunk_b, col_b], width=0.054), pattern="kimr/kilt-band")
    belt_b = _tag_pbr(_proud_belt(f"{gid}_belt", core.WAIST + 0.022, core.WAIST - 0.038, p_raw, [trunk_b, sash_b]))
    med_b = _tag_pbr(_centerline_disc(f"{gid}_ivory_toggle", core.WAIST - 0.008, 0.030, p_ivory, [trunk_b, belt_b]))
    # Asymmetric left bow-arm horn guard pauldron (zero-metal!)
    paul_b = _tag_pbr(pf.forged_pauldrons(gid, p_horn, trim_paint=p_ivory, sides=(L,), lames=2, haute_piece=False, ease=0.024))
    items.append(_kmn_compile(gid, "Aurochs-Horn Lamellar Archer Guard & Spondylus Quiver-Baldric", "torso", [trunk_b, slv_b, col_b, sash_b, belt_b, med_b, paul_b]))

    gid = f"kmn_{s}_bowman_horn_bracers"
    glv_b = _sealed_gloves(gid, p_horn, p_buck, finger_paint=p_raw, f0=0.40, ease=0.0160)
    items.append(_kmn_compile(gid, "Carved Aurochs-Horn Bowstring Bracers & Sinew Drawing Gloves", "gloves", glv_b))

    gid = f"kmn_{s}_bowman_labyrinth_kilt"
    kilt_b = pf.forged_pteruges_skirt(gid, p_kilt, p_buck, metal_trim_paint=p_horn, z_bot=core.KNEE + 0.060, n_straps=14, with_tassets=False)
    _tag_pbr(kilt_b[1], pattern="kimr/kilt-band")
    items.append(_kmn_compile(gid, "Stepped Labyrinth Kilt & Smoked-Buckskin Canyon Leggings", "legs", kilt_b, legged=True))

    gid = f"kmn_{s}_bowman_canyon_moccasins"
    bt_b = _welt_boots(gid, p_raw, p_buck, cuff_paint=p_madder, top=0.34, ease_top=0.0090)
    items.append(_kmn_compile(gid, "High-Laced Smoked-Buckskin & Rawhide Canyon Moccasins", "feet", bt_b))

    gid = f"kmn_{s}_bowman_cane_arrow_quiver"
    pad_b, pm_b = _dorsal_pad(gid, p_raw, size=(0.18, 0.042, 0.23))
    quiv_tube = tube(f"{gid}_quiver_body", [
        pm_b + np.array([-0.035, 0.042, -0.11]),
        pm_b + np.array([0.010, 0.046, 0.01]),
        pm_b + np.array([0.055, 0.050, 0.13]),
    ], [0.046, 0.052], p_reed, n=14, rigid_joint="Spine2")
    _tag_pbr(quiv_tube, pattern="kimr/bowl-band")
    fletch_pts = []
    for k_arr, dx_a in enumerate((-0.016, 0.0, 0.016)):
        fletch_pts.append(tube(f"{gid}_shaft_{k_arr}", [
            pm_b + np.array([0.052 + dx_a, 0.050, 0.11]),
            pm_b + np.array([0.072 + dx_a, 0.054, 0.21]),
        ], [0.006, 0.012], p_feath, n=8, rigid_joint="Spine2"))
    items.append(_kmn_compile(gid, "Coiled-Reed & Sloth-Hide Quiver of Obsidian-Tipped Cane Arrows", "back", _lock_dorsal([pad_b, quiv_tube, fletch_pts])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 10: `labyrinth_labrys_warden` — Matched to `msh_kimr_aurochs_labrys` (`R`, warm terracotta/ivory/horn)
    # -------------------------------------------------------------------------------------------------------
    gid = f"kmn_{s}_labrys_aurochs_casque"
    dome_l = _tag_pbr(_spherical_skull_dome(f"{gid}_casque", p_osteo, f_brow=0.64, f_low=-0.09, ease=0.0180, crown_lift=0.0185), pattern="kimr/handprints")
    horns_l = _tag_pbr(_aurochs_horns_pair(gid, dome_l, p_horn_amber, sweep_fwd=0.070, rise=0.098, spread=0.088))
    crest_l_pts = [dome_l.P[r_i, dome_l.P.shape[1] // 2] + np.array([0.0, 0.0, 0.0035]) for r_i in range(2, dome_l.P.shape[0] - 1)]
    crest_l = _tag_pbr(tube(f"{gid}_ivory_ridge", crest_l_pts, 0.009, p_ivory, n=8, rigid_joint="Head"))
    items.append(_kmn_compile(gid, "Glyptodont-Osteoderm & Mammoth-Ivory Double-Horn Labrys Casque", "head", [dome_l, horns_l, crest_l], covers_hair=True))

    gid = f"kmn_{s}_labrys_chitin_cuirass"
    cuir_l, ov_fn_l = pf.forged_cuirass(gid, p_chit, trim_paint=p_ivory, style="musculata", ease=0.023, plackart=True, rivets=True)
    _tag_pbr(cuir_l, pattern="kimr/labyrinth")
    slv_l = _tag_pbr(_tapered_sleeves(gid, p_madder, ease=0.015, ease_end=0.0078), pattern="kimr/madder-labyrinth-weave")
    _pre_expand_trunk_for_sleeves(cuir_l, slv_l)
    ov_l = _tag_pbr(ov_fn_l(cuir_l))
    gor_l = _tag_pbr(_proud_shawl(f"{gid}_mosaic_collar", 0.104, p_turq, [cuir_l] + _flat([ov_l]), drop=0.082), pattern="kimr/turquoise-spondylus-mosaic")
    belt_l = _tag_pbr(_proud_belt(f"{gid}_belt", core.WAIST + 0.024, core.WAIST - 0.040, p_kilt, [cuir_l] + _flat([ov_l])), pattern="kimr/kilt-band")
    disc_l = _tag_pbr(_centerline_disc(f"{gid}_spondylus_sun", core.WAIST - 0.008, 0.036, p_turq, [cuir_l, belt_l]), pattern="kimr/turquoise-spondylus-mosaic")
    paul_l = _tag_pbr(pf.forged_pauldrons(gid, p_chit, trim_paint=p_ivory, lames=3, haute_piece=True, ease=0.025))
    items.append(_kmn_compile(gid, "Canyon Chitin-Carapace & Turquoise-Spondylus Labrys Panoply", "torso", [cuir_l, slv_l, ov_l, gor_l, belt_l, disc_l, paul_l]))

    gid = f"kmn_{s}_labrys_obsidian_vambraces"
    glv_l = _sealed_gloves(gid, p_obs, p_buck, finger_paint=p_raw, f0=0.40, ease=0.0165)
    vamb_l = _tag_pbr(pf.forged_vambraces(gid, p_obs, trim_paint=p_ivory, couter=True))
    for vp in vamb_l:
        vp.paint["fabric"] = "stone.obsidian.pancake_flaked"
    items.append(_kmn_compile(gid, "Pancake-Flaked Obsidian & Mammoth-Ivory Splinted Vambraces", "gloves", glv_l + vamb_l))

    gid = f"kmn_{s}_labrys_osteoderm_tassets"
    kilt_l = pf.forged_pteruges_skirt(gid, p_madder, p_buck, metal_trim_paint=p_ivory, z_bot=core.KNEE + 0.055, n_straps=16, with_tassets=True, tasset_paint=p_osteo)
    _tag_pbr(kilt_l[1], pattern="kimr/madder-labyrinth-weave")
    for kp in kilt_l:
        if "tasset" in kp.name:
            kp.paint["fabric"] = "armor.osteoderm.scute"
    items.append(_kmn_compile(gid, "Madder Labyrinth Kilt & Glyptodont-Osteoderm Thigh Tassets", "legs", kilt_l, legged=True))

    gid = f"kmn_{s}_labrys_chitin_greaves"
    bt_l = pf.forged_greaves_and_sabatons(gid, p_chit, trim_paint=p_ivory, boot_leather_paint=p_raw, poleyn=True, sabatons=False)
    for bp in bt_l:
        if "greave" in bp.name or "poleyn" in bp.name:
            bp.paint["fabric"] = "leather.chitin.carapace"
    items.append(_kmn_compile(gid, "Laced Chitin-Carapace & Ivory-Poleyn Canyon Greaves", "feet", bt_l))

    gid = f"kmn_{s}_labrys_totem_pillar"
    pad_l, pm_l = _dorsal_pad(gid, p_raw, size=(0.19, 0.042, 0.23))
    shrine_box, c_sh = _dorsal_box(f"{gid}_juniper_post", pm_l, 0.0, 0.0, 0.16, 0.26, 0.055, p_horn_amber, sink=0.003)
    mosaic_disc = rosette(f"{gid}_turq_roundel", c_sh + np.array([0.0, 0.032, 0.02]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.052, p_turq, n=16, thick=0.014, rigid_joint="Spine2")
    _tag_pbr(mosaic_disc, pattern="kimr/turquoise-spondylus-mosaic")
    horn_top_l = tube(f"{gid}_shrine_hl", [c_sh + np.array([-0.02, 0.02, 0.11]), c_sh + np.array([-0.09, 0.03, 0.18])], [0.015, 0.005], p_ivory, n=8, rigid_joint="Spine2")
    horn_top_r = tube(f"{gid}_shrine_hr", [c_sh + np.array([0.02, 0.02, 0.11]), c_sh + np.array([0.09, 0.03, 0.18])], [0.015, 0.005], p_ivory, n=8, rigid_joint="Spine2")
    items.append(_kmn_compile(gid, "Tapu'at Carved Horn-Crowned Shrine Pillar & Spondylus Sun-Disc", "back", _lock_dorsal([pad_l, shrine_box, mosaic_disc, horn_top_l, horn_top_r])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 11: `horned_dory_champion` — Matched to `msh_kimr_bronze_horned_cestus_spear` + `msh_kimr_labyrinth_shield`
    # -------------------------------------------------------------------------------------------------------
    gid = f"kmn_{s}_dory_horned_helm"
    dome_d = _tag_pbr(_spherical_skull_dome(f"{gid}_helm", p_horn_amber, f_brow=0.64, f_low=-0.09, ease=0.0180, crown_lift=0.0185), pattern="kimr/shield")
    horns_d = _tag_pbr(_aurochs_horns_pair(gid, dome_d, p_horn, sweep_fwd=0.088, rise=0.082, spread=0.082))
    cheek_band = _tag_pbr(brim(f"{gid}_brow_guard", 0.63, 0.024, p_ivory, ease=0.0185, droop=0.006, rows=3))
    cheek_band.rigid_joint = "Head"
    items.append(_kmn_compile(gid, "Aurochs-Horn War-Bowl & Carved Ivory Brow-Guard", "head", [dome_d, horns_d, cheek_band], covers_hair=True))

    gid = f"kmn_{s}_dory_osteoderm_panoply"
    cuir_d, ov_fn_d = pf.forged_cuirass(gid, p_osteo, trim_paint=p_horn_amber, style="segmentata", ease=0.023, plackart=False, rivets=True)
    cuir_d.paint["fabric"] = "armor.osteoderm.scute"
    _tag_pbr(cuir_d, pattern="kimr/shield")
    slv_d = _tag_pbr(_tapered_sleeves(gid, p_buck, ease=0.015, ease_end=0.0078), pattern="kimr/labyrinth")
    _pre_expand_trunk_for_sleeves(cuir_d, slv_d)
    ov_d = _tag_pbr(ov_fn_d(cuir_d))
    for op in _flat([ov_d]):
        op.paint["fabric"] = "armor.lamellar.horn"
    gor_d = _tag_pbr(_proud_shawl(f"{gid}_gorget", 0.102, p_madder, [cuir_d] + _flat([ov_d]), drop=0.080), pattern="kimr/madder-labyrinth-weave")
    belt_d = _tag_pbr(_proud_belt(f"{gid}_belt", core.WAIST + 0.024, core.WAIST - 0.040, p_horn, [cuir_d] + _flat([ov_d])), pattern="kimr/labyrinth")
    med_d = _tag_pbr(_centerline_disc(f"{gid}_labyrinth_disc", core.WAIST - 0.008, 0.034, p_turq, [cuir_d, belt_d]), pattern="kimr/turquoise-spondylus-mosaic")
    paul_d = _tag_pbr(pf.forged_pauldrons(gid, p_osteo, trim_paint=p_horn_amber, lames=3, haute_piece=False, ease=0.025))
    for pp in paul_d:
        pp.paint["fabric"] = "armor.osteoderm.scute"
    items.append(_kmn_compile(gid, "Labyrinth Hooped Osteoderm & Amber-Horn Dory Panoply", "torso", [cuir_d, slv_d, ov_d, gor_d, belt_d, med_d, paul_d]))

    gid = f"kmn_{s}_dory_cestus_gauntlets"
    glv_d = _sealed_gloves(gid, p_horn_amber, p_raw, finger_paint=p_ivory, f0=0.38, ease=0.0170)
    items.append(_kmn_compile(gid, "Horn-Studded Rawhide Cestus Knuckle-Wraps & Ivory Guards", "gloves", glv_d))

    gid = f"kmn_{s}_dory_stepped_pteruges"
    kilt_d = pf.forged_pteruges_skirt(gid, p_kilt, p_madder, metal_trim_paint=p_ivory, z_bot=core.KNEE + 0.055, n_straps=16, with_tassets=True, tasset_paint=p_horn_amber)
    _tag_pbr(kilt_d[1], pattern="kimr/kilt-band")
    for kp in kilt_d:
        if "tasset" in kp.name:
            kp.paint["fabric"] = "armor.lamellar.horn"
    items.append(_kmn_compile(gid, "Labyrinth Rawhide Pteruges & Aurochs-Horn Thigh Lames", "legs", kilt_d, legged=True))

    gid = f"kmn_{s}_dory_horn_shin_boots"
    bt_d = pf.forged_greaves_and_sabatons(gid, p_horn_amber, trim_paint=p_ivory, boot_leather_paint=p_buck, poleyn=True, sabatons=False)
    for bp in bt_d:
        if "greave" in bp.name or "poleyn" in bp.name:
            bp.paint["fabric"] = "armor.lamellar.horn"
    items.append(_kmn_compile(gid, "Aurochs-Horn Splint Greaves & Canyon War-Boots", "feet", bt_d))

    gid = f"kmn_{s}_dory_handprint_mantle"
    p_hand_cape = P("kmn_kaolin_white", 0.06, [
        B("top", 0.0, 0.022, "solid", "kmn_madder_red"),
        B("bottom", 0.0, 0.045, "kmn_handprints", "kmn_canyon_ochre", "kmn_kaolin_white"),
    ], [PN(0.0, 1.0, "kmn_handprints", "kmn_canyon_ochre", "kmn_kaolin_white", 0.24)], fabric="cloth.wool")
    cape_d = _tag_pbr(_dorsal_cape(f"{gid}_cape", p_hand_cape, core.CROTCH + 0.02), pattern="kimr/handprints")
    items.append(_kmn_compile(gid, "Kaolin & Ochre Sacred-Handprint Champion's Goat-Wool Mantle", "back", [cape_d]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 12: `melyn_cheese_steward` — Matched to `kimr_wild_melyn_wedge` (`L`) + `kimr_melyn_horn_cup` (`R`)
    # -------------------------------------------------------------------------------------------------------
    p_saffron = P("kmn_melyn_saffron", 0.06, [
        B("top", 0.0, 0.020, "solid", "kmn_melyn_rind"),
        B("bottom", 0.0, 0.038, "kmn_madder_labyrinth", "kmn_melyn_rind", "kmn_melyn_saffron"),
    ], [PN(0.0, 1.0, "kmn_madder_labyrinth", "kmn_melyn_rind", "kmn_melyn_saffron", 0.22)], fabric="cloth.cotton.coarse")
    p_rind = P("kmn_melyn_rind", 0.05, [
        B("top", 0.0, 0.016, "solid", "kmn_kaolin_white"),
        B("bottom", 0.0, 0.030, "kmn_bowl_band", "kmn_kaolin_white", "kmn_melyn_rind"),
    ], [PN(0.0, 1.0, "kmn_bowl_band", "kmn_kaolin_white", "kmn_melyn_rind", 0.20)], fabric="cloth.wool")

    gid = f"kmn_{s}_melyn_reed_sunhat"
    dome_m = _tag_pbr(_spherical_skull_dome(f"{gid}_crown", p_reed, f_brow=0.65, f_low=-0.05, ease=0.0175, crown_lift=0.0175), pattern="kimr/bowl-band")
    brim_m = _tag_pbr(brim(f"{gid}_brim", 0.64, 0.052, p_reed, ease=0.0185, droop=0.012, scallop=0.03, rows=5), pattern="kimr/bowl-band")
    brim_m.rigid_joint = "Head"
    band_m_pts = dome_m.P[1:4].copy()
    for ri in range(band_m_pts.shape[0]):
        ctr = band_m_pts[ri].mean(axis=0)
        band_m_pts[ri] = ctr + (band_m_pts[ri] - ctr) * 1.028
    band_m = _tag_pbr(Part(f"{gid}_turq_band", band_m_pts, True, ["body"] * len(band_m_pts), p_turq, rigid_joint="Head"), pattern="kimr/turquoise-spondylus-mosaic")
    items.append(_kmn_compile(gid, "Coiled-Yucca Granary Sunhat with Mimbres Bowl-Band & Turquoise Trim", "head", [dome_m, brim_m, band_m], covers_hair=True))

    gid = f"kmn_{s}_melyn_saffron_tunic"
    trunk_m = _tag_pbr(torso_tube(f"{gid}_tunic", core.TOP - 0.004, core.WAIST - 0.056, 0.021, p_saffron, n=52, rows=22), pattern="kimr/madder-labyrinth-weave")
    slv_m = _tag_pbr(_tapered_sleeves(gid, p_rind, ease=0.015, ease_end=0.0078, f_end=0.72), pattern="kimr/bowl-band")
    _pre_expand_trunk_for_sleeves(trunk_m, slv_m)
    shawl_m = _tag_pbr(_proud_shawl(f"{gid}_shawl", 0.106, p_rind, [trunk_m], drop=0.086), pattern="kimr/bowl-band")
    sash_m = _tag_pbr(_proud_crossed_sash(f"{gid}_steward_sash", p_turq, [trunk_m, shawl_m], width=0.050), pattern="kimr/turquoise-spondylus-mosaic")
    belt_m = _tag_pbr(_proud_belt(f"{gid}_belt", core.WAIST + 0.022, core.WAIST - 0.038, p_reed, [trunk_m, sash_m]), pattern="kimr/bowl-band")
    toggle_m = _tag_pbr(_centerline_disc(f"{gid}_ivory_curd_seal", core.WAIST - 0.008, 0.030, p_ivory, [trunk_m, belt_m]))
    items.append(_kmn_compile(gid, "Saffron Melyn-Weave & Ribbed-Rind Green Kiva Steward Tunic", "torso", [trunk_m, slv_m, shawl_m, sash_m, belt_m, toggle_m]))

    gid = f"kmn_{s}_melyn_reed_cuffs"
    cuffs_m = _cuff_wraps(gid, p_reed, f0=0.52, f1=0.94, bead_paint=p_turq)
    items.append(_kmn_compile(gid, "Plaited Yucca-Reed & Spondylus-Bead Steward Cuffs", "gloves", cuffs_m))

    gid = f"kmn_{s}_melyn_kilim_wrap"
    kilt_m = pf.forged_pteruges_skirt(gid, p_rind, p_kilt, metal_trim_paint=p_saffron, z_bot=core.KNEE + 0.045, n_straps=16, with_tassets=False)
    _tag_pbr(kilt_m[1], pattern="kimr/bowl-band")
    items.append(_kmn_compile(gid, "Mimbres Bowl-Band Pleated Granary Wrap-Skirt & Cotton Leggings", "legs", kilt_m, legged=True))

    gid = f"kmn_{s}_melyn_plaited_sandals"
    snd_m = _safe_sandals(gid, p_raw, p_reed)
    items.append(_kmn_compile(gid, "Coiled-Yucca & Rawhide Kiva Terrace Sandals", "feet", snd_m))

    gid = f"kmn_{s}_melyn_cheese_creel"
    pad_m, pm_m = _dorsal_pad(gid, p_reed, size=(0.20, 0.042, 0.24))
    basket_box, c_bk = _dorsal_box(f"{gid}_cooling_creel", pm_m, 0.0, 0.0, 0.21, 0.25, 0.10, p_reed, sink=0.003)
    _tag_pbr(basket_box, pattern="kimr/bowl-band")
    wheel_1 = rosette(f"{gid}_curd_wheel1", c_bk + np.array([0.0, 0.048, 0.055]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.062, p_saffron, n=16, thick=0.026, rigid_joint="Spine2")
    wheel_2 = rosette(f"{gid}_curd_wheel2", c_bk + np.array([0.0, 0.048, -0.045]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.062, p_rind, n=16, thick=0.026, rigid_joint="Spine2")
    items.append(_kmn_compile(gid, "Plaited Kiva Cooling-Basket of Saffron Melyn-Cheese Wheels & Rind", "back", _lock_dorsal([pad_m, basket_box, wheel_1, wheel_2])))

    return items


# ===========================================================================================================
# 5. 12-TIER `peoples.json` OVERRIDE BUILDER (PRESERVING EXISTING 8 TIERS + ADDING 4 NEW V2 TIERS)
# ===========================================================================================================
def _build_people_entry() -> Dict[str, Any]:
    peoples_data = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    base_km = copy.deepcopy(next(p for p in peoples_data if p["id"] == "kimr"))

    base_km["tiers"] = [
        ["keeper",                  0.24],
        ["first_keeper",            0.04],
        ["teller",                  0.08],
        ["hero_dwsgr",              0.10],
        ["hero_hemr",               0.09],
        ["clown",                   0.06],
        ["bogi",                    0.06],
        ["hawrog",                  0.05],
        ["aurochs_horn_bowman",     0.08],
        ["labyrinth_labrys_warden", 0.07],
        ["horned_dory_champion",    0.07],
        ["melyn_cheese_steward",    0.06],
    ]
    base_km["tier_labels"].update({
        "aurochs_horn_bowman":     "Labyrinth Canyon Twin-Horn Archer",
        "labyrinth_labrys_warden": "Tapu'at Gate Double-Axe Labyrinth Warden",
        "horned_dory_champion":    "Aurochs-Horned Labyrinth Dory Champion",
        "melyn_cheese_steward":    "Kiva Granary Melyn-Curd & Melon Steward",
    })

    for sex_key, s in (("male", "m"), ("female", "f")):
        base_km["outfits"][sex_key].update({
            "aurochs_horn_bowman": {
                "head":   f"kmn_{s}_bowman_horn_crest_band",
                "torso":  f"kmn_{s}_bowman_horn_lamellar_vest",
                "gloves": f"kmn_{s}_bowman_horn_bracers",
                "legs":   f"kmn_{s}_bowman_labyrinth_kilt",
                "feet":   f"kmn_{s}_bowman_canyon_moccasins",
                "back":   f"kmn_{s}_bowman_cane_arrow_quiver",
                "hold":   {"L": "msh_kimr_aurochs_horn_bow"},
            },
            "labyrinth_labrys_warden": {
                "head":   f"kmn_{s}_labrys_aurochs_casque",
                "torso":  f"kmn_{s}_labrys_chitin_cuirass",
                "gloves": f"kmn_{s}_labrys_obsidian_vambraces",
                "legs":   f"kmn_{s}_labrys_osteoderm_tassets",
                "feet":   f"kmn_{s}_labrys_chitin_greaves",
                "back":   f"kmn_{s}_labrys_totem_pillar",
                "hold":   {"R": "msh_kimr_aurochs_labrys"},
            },
            "horned_dory_champion": {
                "head":   f"kmn_{s}_dory_horned_helm",
                "torso":  f"kmn_{s}_dory_osteoderm_panoply",
                "gloves": f"kmn_{s}_dory_cestus_gauntlets",
                "legs":   f"kmn_{s}_dory_stepped_pteruges",
                "feet":   f"kmn_{s}_dory_horn_shin_boots",
                "back":   f"kmn_{s}_dory_handprint_mantle",
                "hold":   {"R": "msh_kimr_bronze_horned_cestus_spear", "L": "msh_kimr_labyrinth_shield"},
            },
            "melyn_cheese_steward": {
                "head":   f"kmn_{s}_melyn_reed_sunhat",
                "torso":  f"kmn_{s}_melyn_saffron_tunic",
                "gloves": f"kmn_{s}_melyn_reed_cuffs",
                "legs":   f"kmn_{s}_melyn_kilim_wrap",
                "feet":   f"kmn_{s}_melyn_plaited_sandals",
                "back":   f"kmn_{s}_melyn_cheese_creel",
                "hold":   {"R": "kimr_melyn_horn_cup", "L": "kimr_wild_melyn_wedge"},
            },
        })
    base_km["godot_native"] = True
    return base_km


def main() -> None:
    t0 = time.perf_counter()
    with kmn_motif_scope():
        print("[kimr_native] Compiling 24 mpfb_male zero-metal Kimr expansion garments (4 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_kimr_expansion_for_sex("m")

        print("[kimr_native] Compiling 24 mpfb_female zero-metal Kimr expansion garments (4 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_kimr_expansion_for_sex("f")

    people_entry = _build_people_entry()
    tier_sum = round(sum(float(w) for _, w in people_entry["tiers"]), 6)
    assert len(people_entry["tiers"]) == 12, f"Expected 12 tiers, got {len(people_entry['tiers'])}"
    assert abs(tier_sum - 1.0) < 1e-6, f"Tier shares sum to {tier_sum} != 1.0!"
    assert len(male_items) == 24 and len(female_items) == 24, f"Expected 24M+24F, got {len(male_items)}M+{len(female_items)}F!"

    # Verify STRICT 0.00 metallic across all 48 new Kimr GLBs
    for it in male_items + female_items:
        gp = GODOT_CHAR_DIR / it["glb"]
        j, b = glbio.read_glb(gp.read_bytes())
        mf = float(j["materials"][0]["pbrMetallicRoughness"].get("metallicFactor", 1.0))
        assert mf == 0.0, f"Kimr metallicFactor={mf} != 0.0 on {it['id']}!"
        for im_meta in j["images"]:
            if str(im_meta.get("name", "")).endswith("_orm"):
                bv = j["bufferViews"][im_meta["bufferView"]]
                raw = b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]]
                orm_b_max = int(np.asarray(Image.open(io.BytesIO(raw)).convert("RGB"))[..., 2].max())
                assert orm_b_max == 0, f"Kimr ORM blue channel max={orm_b_max} != 0 on {it['id']}!"

    m_kit = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_male" / "kit.json").read_text(encoding="utf-8"))["items"]}
    f_kit = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_female" / "kit.json").read_text(encoding="utf-8"))["items"]}
    m_kit.update({it["id"]: it["slot"] for it in male_items})
    f_kit.update({it["id"]: it["slot"] for it in female_items})
    p_ids = {pr["id"] for pr in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}

    for sex_key, id_map in (("male", m_kit), ("female", f_kit)):
        assert len(people_entry["outfits"][sex_key]) == 12
        for tid, outf in people_entry["outfits"][sex_key].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                if sl in outf:
                    gid = outf[sl]
                    assert gid in id_map and id_map[gid] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
            for hk, pid in outf.get("hold", {}).items():
                assert pid in p_ids, f"Missing prop {pid} in {sex_key}.{tid}.{hk}"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="kimr",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
