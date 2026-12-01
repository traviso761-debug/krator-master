"""Godot-Native 1K PBR Wardrobe Kit for Upper Ria · Eastern Hongsa Dynasty (`upper_ria`).

Builds the complete 100% Godot-native v2 `upper_ria` cultural wardrobe directly into `godot/data/characters/`:
  - 10 symmetric `mpfb_male` + `mpfb_female` tiers x 6 slots = `120` rigged 1K PBR + `UV2` beveled garments
    (`60` `uri_m_*` + `60` `uri_f_*` `.glb` + `.gshapes.bin`)
  - Arms-matched by eye & `hold` bindings to ALL **9 `msh_upper_ria_*` Meshy 1K PBR weapons, scabbard & shields**
  - Isolated v2 culture manifest (`godot/tools/godot_native_garments/out/upper_ria_manifest.json`)

Canonical Cultural Synthesis (`CROOK-RIA-SCOPE.md` §1.2, §3.2, §3.3, §4; `kits/ria/README.md`):
  - Eastern Dynasty (*Ākwala-Līwayi* / `Upper Ria` `1186,118` + `Springhollows` *Sikwīngi-Khālōyi* `1135,153` +
    *The Pioneers / Society of the Needle* + *Compass Hills* `Lodestone` `85 mT` superconductor delver cantons +
    *Weeping Fort* Sap-Breakers):
  - Dark-skinned Rian ethnicity (`#7a4e34 .. #3b2215`) with **brown-to-black hair** (`#110e0d .. #4a3324`),
    Thai, Egyptian, Minoan & Chaldean hairstyles, and common long Chaldean/Egyptian/Minoan/Thai-sage beards (`0.85`).
  - Imperial porphyry-plum & crimson lacquer (`armor.lamellar.urushi`), brushed silver-white `paktong`
    (`metal.paktong.brushed`) & warm gold (`metal.gold`) *Hongsa* Water-Swan wings & Angkor *Prang* medallions,
    cream karst dolomite/linen & *Lake-Sheen Gossamer* silk (`cloth.silk.spider`).
  - **STRICT LORE LAW (`CROOK-RIA-SCOPE.md` §3.2)**: On `compass_hills_lodestone_delver` & `pioneer_flux_technician`,
    enforce **100% non-ferrous `tin-bronze` (`metal.bronze`) & sawn `nephrite-jade` (`stone.nephrite`) hardware**
    (`0` ferrous iron/steel parts, verified by build-time assertion!) for `85 mT` `Lodestone` superconductor work.

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/upper_ria_native.py
"""
from __future__ import annotations

from contextlib import contextmanager
import json
import math
import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

import numpy as np
from scipy.spatial import cKDTree

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"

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
from garments import core
from garments import paint as paint_mod
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame
from garments.paint import P, B, PN, C
from garments.types.torso import torso_tube, stand_collar, collar_disc, band, cape
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import head_landmarks_exact, crown_band, brim, wing, horn
from garments.types.accoutrements import blob, tube as _acc_tube, rosette
from garments.types import plate_forge as pf


CULTURE_ID = "upper_ria"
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
# 1. EYE-MATCHED UPPER RIA PALETTE (`lower_and_upper_ria_arsenal_verified.png` Panels 12–20)
# ===========================================================================================================
URI_PALETTE_HEX: Dict[str, str] = {
    "uri_porphyry_lac":    "#8A1726",  # Imperial crimson-porphyry shield/scabbard/crossbow urushi lacquer
    "uri_porphyry_plum":   "#581224",  # Deep red-plum porphyry shadow lacquer
    "uri_crimson_silk":    "#AE202E",  # Cinnabar-crimson silk sabai & Hongsa backing
    "uri_paktong_silver":  "#DCE2E8",  # Brushed silver-white Hongsa Water-Swan & marine paktong
    "uri_paktong_shadow":  "#A6B0BC",  # Shadowed silver-bronze feather relief
    "uri_prang_gold":      "#DFB03A",  # Warm burnished Angkor Prang & lotus border gold
    "uri_antique_gold":    "#B58524",  # Chased gold shadow
    "uri_bagan_bronze":    "#BE8438",  # Non-ferrous Compass Hills / Pioneer work-hardened tin-bronze
    "uri_bagan_copper":    "#B45E34",  # Springhollows & Weeping Fort patinated copper/brass
    "uri_nephrite_jade":   "#287D5C",  # Sawn non-ferrous Compass Hills nephrite-jade (0 iron!)
    "uri_cabochon_turq":   "#1E9A96",  # Turquoise-celadon cabochons on Upper Ria shield/staff rims
    "uri_dolomite_cream":  "#EDE6DA",  # Karst dolomite linen & Lake-Sheen Gossamer silk
    "uri_alabaster_silk":  "#F4F0E8",  # Pale-alabaster dromos & Lanna shrine gossamer
    "uri_indigo_slate":    "#3A3F5E",  # Northern Lanna indigo-lavender slate cloth
    "uri_alkali_ochre":    "#9E7842",  # Weeping Fort alkali-proofed oiled canvas & varnish amber
    "uri_buckskin_ochre":  "#8B663E",  # Compass Hills heavy delve buckskin
    "uri_dark_leather":    "#32201C",  # Oiled porphyry-dyed saddle & boot leather
}

URI_EXTRA_FABRICS: Dict[str, Tuple[float, Dict[str, Any]]] = {
    "stone.nephrite":          (0.20, {"rough": 0.20, "metal": 0.00, "cc": (0.84, 0.09), "detail": -1, "bevel": 0.0064}),
    "ceramic.celadon.crackle": (0.22, {"rough": 0.18, "metal": 0.00, "cc": (0.84, 0.09), "detail": -1, "bevel": 0.0064}),
    "stone.alabaster":         (0.24, {"rough": 0.64, "metal": 0.00, "detail": 0, "bevel": 0.0058}),
    "wood.lacquer.crimson":    (0.22, {"rough": 0.16, "metal": 0.00, "cc": (0.88, 0.08), "detail": -1, "bevel": 0.0068}),
    "metal.gold.sheet.beaten": (0.24, {"rough": 0.23, "metal": 0.96, "aniso": 0.38, "detail": 3, "bevel": 0.0068}),
}


# ===========================================================================================================
# 2. PROCEDURAL HIGH-RIA (`Līwa-Tōga`) HERALDIC & TEXTILE MOTIFS (Zero Cross-Cultural Glyph Borrowing!)
# ===========================================================================================================
def _render_uri_motif(style: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0) -> Optional[np.ndarray]:
    H, W = max(int(h), 1), max(int(w), 1)
    fg_a = np.asarray(fg, dtype=np.float64)
    bg_a = np.asarray(bg, dtype=np.float64)
    v, u = np.meshgrid(
        (np.arange(H, dtype=np.float64) + 0.5) / H,
        (np.arange(W, dtype=np.float64) + 0.5) / W,
        indexing="ij",
    )
    img = np.empty((H, W, 3), dtype=np.float64)
    silv = np.array(paint_mod.C.get("uri_paktong_silver", (0.72, 0.77, 0.82)), dtype=np.float64)
    gold = np.array(paint_mod.C.get("uri_prang_gold", (0.74, 0.44, 0.06)), dtype=np.float64)
    turq = np.array(paint_mod.C.get("uri_cabochon_turq", (0.03, 0.33, 0.32)), dtype=np.float64)
    jade = np.array(paint_mod.C.get("uri_nephrite_jade", (0.04, 0.22, 0.12)), dtype=np.float64)

    if style == "uri_hongsa_swan":
        # Crested silver-white Hongsa Water-Swan with spread outcurved wings + golden Prang spire & turquoise roundels
        img[:] = bg_a
        nx = max(2.0, round(3.0 * max(aspect, 0.5)))
        cu = ((u * nx) % 1.0) - 0.5
        ax = np.abs(cu)
        # Outspread upward-sweeping Hongsa wings
        wing_y = 0.56 - 0.34 * (ax / 0.44) ** 1.15
        in_wing = (ax >= 0.06) & (ax <= 0.44) & (np.abs(v - wing_y) < 0.11 * (1.0 - 0.45 * ax / 0.44))
        feather_rib = (np.sin(ax * 48.0) > -0.25)
        # Swan body + graceful S-curved neck + crested crown
        in_body = np.hypot(cu * 1.6, (v - 0.62) * 1.9) < 0.14
        neck_x = 0.045 * np.sin((v - 0.36) * 11.0)
        in_neck = (v >= 0.22) & (v <= 0.58) & (np.abs(cu - neck_x) < 0.032)
        in_crest = (v >= 0.13) & (v < 0.24) & (np.abs(cu) < 0.024)
        # Flanking turquoise-set gold border roundels
        cab = np.hypot((ax - 0.40) * 1.6, (v - 0.78) * 1.6) < 0.075
        img[(in_wing & feather_rib) | in_body | in_neck] = silv
        img[in_crest | (v < 0.07) | (v > 0.93)] = fg_a
        img[cab] = 0.65 * turq + 0.35 * gold
        return img

    if style == "uri_prang_cavetto":
        # Stepped Angkor-Bagan Shikhara-Prang & Egyptian cavetto pylon frieze with turquoise cabochons
        img[:] = bg_a
        nx = max(3.0, round(5.0 * max(aspect, 0.5)))
        cu = ((u * nx) % 1.0) - 0.5
        ax = np.abs(cu)
        p1 = (v >= 0.54) & (v <= 0.84) & (ax < 0.27)
        p2 = (v >= 0.34) & (v < 0.54) & (ax < 0.18)
        p3 = (v >= 0.16) & (v < 0.34) & (ax < 0.10)
        lotus_top = (v >= 0.08) & (v < 0.16) & (ax < 0.04)
        flutes = (np.sin(cu * 36.0) > -0.3)
        cab = np.hypot((ax - 0.38) * 1.5, (v - 0.44) * 1.5) < 0.070
        img[(p1 | p2 | p3 | lotus_top) & flutes] = fg_a
        img[cab] = 0.65 * turq + 0.35 * fg_a
        img[(v < 0.07) | (v > 0.93)] = fg_a
        return img

    if style == "uri_gossamer_ikat":
        # Lake-Sheen Gossamer Lanna-Khmer chevron & water-swan diamond brocade
        img[:] = bg_a
        nx = max(4.0, round(6.0 * max(aspect, 0.5)))
        ny = max(2.0, round(3.0 / max(aspect, 0.4)))
        kx = np.abs(((u * nx) % 1.0) - 0.5) * 2.0
        ky = np.abs(((v * ny) % 1.0) - 0.5) * 2.0
        chev = np.abs((v * ny * 2.0 + kx) % 1.0 - 0.5) < 0.16
        loz = (kx + ky >= 0.72) & (kx + ky <= 0.90)
        center_dot = (kx < 0.18) & (ky < 0.18)
        img[chev | loz] = fg_a
        img[center_dot] = 0.55 * silv + 0.45 * fg_a
        return img

    if style == "uri_lodestone_flux":
        # Pioneers / Society of the Needle 85 mT toroidal magnetic dipole flux-lines & High-Ria needle ticks
        img[:] = bg_a
        nx = max(2.0, round(3.5 * max(aspect, 0.5)))
        cu = ((u * nx) % 1.0) - 0.5
        cv = v - 0.5
        r_d = np.hypot(cu * 1.3, cv * 1.5)
        dip1 = np.abs(np.hypot((np.abs(cu) - 0.18) * 1.35, cv * 1.45) - 0.19) < 0.032
        dip2 = np.abs(np.hypot((np.abs(cu) - 0.26) * 1.25, cv * 1.35) - 0.28) < 0.025
        needle = (np.abs(cu) < 0.024) & (np.abs(cv) < 0.36)
        core_j = r_d < 0.085
        img[dip1 | dip2 | needle | (v < 0.08) | (v > 0.92)] = fg_a
        img[core_j] = 0.70 * jade + 0.30 * fg_a
        return img

    if style == "uri_nephrite_fret":
        # Non-ferrous Compass Hills sawn nephrite-jade & tin-bronze interlocking key-fret
        img[:] = bg_a
        nx = max(4.0, round(7.0 * max(aspect, 0.5)))
        gu = (u * nx) % 1.0
        outer = (v >= 0.18) & (v <= 0.82) & ((gu < 0.16) | (gu > 0.84) | (v < 0.28) | (v > 0.72))
        inner_jade = (v >= 0.36) & (v <= 0.64) & (gu >= 0.32) & (gu <= 0.68)
        img[outer | (v < 0.08) | (v > 0.92)] = fg_a
        img[inner_jade] = jade
        return img

    return None


@contextmanager
def upper_ria_scope():
    register_palette(URI_PALETTE_HEX)
    orig_motif = paint_mod.motif
    saved_fab = {k: paint_mod.FABRIC.get(k) for k in URI_EXTRA_FABRICS}
    saved_spec = {k: _compiler.FABRIC_PBR_SPEC.get(k) for k in URI_EXTRA_FABRICS}
    for k, (tile_m, spec_d) in URI_EXTRA_FABRICS.items():
        paint_mod.FABRIC[k] = tile_m
        _compiler.FABRIC_PBR_SPEC[k] = spec_d

    def _wrapped_motif(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        res = _render_uri_motif(base, w, h, fg, bg, aspect=aspect)
        if res is not None:
            return res
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped_motif
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        for k, v in saved_fab.items():
            if v is None:
                paint_mod.FABRIC.pop(k, None)
            else:
                paint_mod.FABRIC[k] = v
        for k, v in saved_spec.items():
            if v is None:
                _compiler.FABRIC_PBR_SPEC.pop(k, None)
            else:
                _compiler.FABRIC_PBR_SPEC[k] = v


# ===========================================================================================================
# 3. ZERO-FAULT LAYER-AUDIT GEOMETRY & NON-FERROUS ASSERTION HELPERS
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


def _restore_jade_nonferrous(parts_or_part: Any, jade_paint: Dict[str, Any]) -> Any:
    """Restore sawn `stone.nephrite` (`metallic=0.0`, `clearcoat=0.84`) after `plate_forge.ensure_armor_metal`."""
    for pt in _flat([parts_or_part]):
        pt.paint = dict(jade_paint)
        _tag_pbr(pt, metallic=0.0, roughness=0.20, clearcoat=(0.84, 0.09), disable_auto_band_metal=True)
    return parts_or_part


def _assert_zero_ferrous(tier_id: str, parts: Sequence[Any]) -> None:
    """Enforce `CROOK-RIA-SCOPE.md` §3.2: `0` ferrous iron/steel on `85 mT` `Lodestone` & `Pioneer` tiers!"""
    forbidden = ("iron", "steel", "hamata", "segmentata", "lorica.lames", "uruk")
    for pt in _flat(parts):
        fab = str((getattr(pt, "paint", None) or {}).get("fabric") or "").lower()
        for bad in forbidden:
            if bad in fab:
                raise AssertionError(f"[LORE VIOLATION] Ferrous fabric '{fab}' on non-ferrous tier '{tier_id}' part '{pt.name}'!")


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


def _ria_sleeves(gid: str, paint: Any, ease: float = 0.015, ease_end: float = 0.0078, f_end: float = 0.84, rows: int = 14) -> List[Part]:
    out = []
    for s in (L, R):
        a, e, h = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        path = [a, e, e + (h - e) * f_end] if f_end > 0.52 else [a, a + (e - a) * (f_end / 0.50)]
        out.append(limb_tube(
            f"{gid}_slv_{s[0]}", None, None, ease, paint, n=28, rows=rows,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.135, role="sleeve", side=s[0],
        ))
    return out


def _proud_cavetto_collar(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.088, scallop: float = 0.12, clearance: float = 0.0098) -> Part:
    """Egyptian-Ptolemaic & Angkor *Prang* cavetto collar (`role='band'`, clamped medial to acromion)."""
    sh = collar_disc(name, min(float(width), 0.120), paint, drop=min(float(drop), 0.100),
                     rows=9, n=52, scallop=scallop, ease=0.022)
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


def _proud_sabai_sash(name: str, paint: Any, host_parts: Any, width: float = 0.062, clearance: float = 0.0098) -> Part:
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


def _centerline_medallion(name: str, z_pos: float, radius: float, paint: Any, host_parts: Any, x_off: float = 0.0) -> Part:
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
    p_ctr = np.array([tx, y_front - 0.0042, float(z_pos)], dtype=np.float64)
    pt = rosette(name, p_ctr, n_out, side_v, float(radius), paint, n=16, thick=0.011)
    pt.role = "band"
    pt.no_conform = True
    return pt


def _gossamer_sampot(
    gid: str,
    sampot_paint: Any,
    with_tassets: bool = False,
    tasset_paint: Any = None,
    trim_paint: Any = None,
) -> List[Part]:
    pts = list(trousers(gid, sampot_paint, ease=0.013, ease_end=0.0078, cuff=core.ANKLE + 0.026, bag=0.009))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 3:
        Qp = pts[0].P.copy()
        Qp[0, :, 2] = np.maximum(Qp[0, :, 2], core.WAIST + 0.022)
        C_p = Qp.shape[1]
        angs = np.linspace(0.0, 2.0 * math.pi, C_p, endpoint=False)
        front_fold = np.exp(-(((angs - math.pi) / 0.24) ** 2))
        pleat_rib = 0.5 + 0.5 * np.cos((angs - math.pi) * 22.0)
        for ri in range(1, Qp.shape[0]):
            v_r = ri / float(Qp.shape[0] - 1)
            c2 = spine_at(float(Qp[ri, :, 2].mean()))[:2]
            d_xy = Qp[ri, :, :2] - c2
            rad = np.linalg.norm(d_xy, axis=1)
            u_d = d_xy / np.maximum(rad[:, None], 1e-6)
            boost = (0.0046 + 0.0026 * pleat_rib) * front_fold * math.sin(math.pi * min(1.0, v_r * 1.15))
            Qp[ri, :, :2] = c2 + u_d * (rad + boost)[:, None]
        pts[0].P = Qp
    if with_tassets and tasset_paint is not None:
        pts.extend(pf.forged_tassets(gid, tasset_paint, trim_paint=trim_paint or tasset_paint, lames=3, ease=0.028))
    return pts


def _ria_cuff_wraps(gid: str, paint: Any, bangle_paint: Any = None, f0: float = 0.52, f1: float = 0.95) -> List[Part]:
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
        if bangle_paint is not None:
            for kb, fb in enumerate((0.66, 0.83)):
                bg = sleeve(f"{gid}_bangle{kb}_{side[0]}", side, bangle_paint, f0=fb - 0.038, f1=fb + 0.038,
                            ease=0.0162, flare=0.001, rows=4, n=28)
                bg.role = "cuff"
                bg.side = side[0]
                out.append(bg)
    return out


def _ria_sealed_gloves(gid: str, cuff_paint: Any, hand_paint: Any, finger_paint: Any = None, f0: float = 0.44, ease: float = 0.0155) -> List[Part]:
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


def _ria_boots(gid: str, sole_paint: Any, shaft_paint: Any, cuff_paint: Any = None, top: float = 0.36, swan_toe_paint: Any = None) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=0.0090, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], -0.0010)
    if swan_toe_paint is not None:
        for s_tag, s_full in (("L", "Left"), ("R", "Right")):
            foot_pt = next((p for p in bt if getattr(p, "name", "").endswith(f"_foot_{s_tag}")), None)
            if foot_pt is not None:
                v_ft = foot_pt.P.reshape(-1, 3)
                p_tip = v_ft[int(np.argmin(v_ft[:, 1]))].copy()
                curl_pts = [
                    np.array([p_tip[0], p_tip[1] + 0.018, 0.049]),
                    np.array([p_tip[0], p_tip[1] + 0.005, 0.057]),
                    np.array([p_tip[0], p_tip[1] + 0.004, 0.068]),
                    np.array([p_tip[0], p_tip[1] + 0.015, 0.073]),
                ]
                curl = tube(f"{gid}_swan_toe_{s_tag}", curl_pts, [0.010, 0.008, 0.006, 0.0035],
                            swan_toe_paint, n=8, rigid_joint=s_full + "ToeBase")
                curl.role = "cuff"
                curl.side = s_tag
                bt.append(curl)
    return bt


def _outside_in_respirator_mask(gid: str, mask_paint: Any, lens_paint: Any, rim_paint: Any) -> List[Part]:
    """Outside-in raycast (`t_in = first_hit(c_ax + d_r*0.30, -d_r, maxd=0.30)`) Sap-Breaker respirator (`+19.5 mm` nose-safe!)."""
    a, b, up, bk, left = head_frame()
    fwd, rgt = -bk, -left
    h_span = max(0.16, float(b[2] - a[2]))
    hc = a + up * (0.50 * h_span)
    R_v, C_v = 13, 25
    Q_m = np.zeros((R_v, C_v, 3), dtype=np.float64)
    az_vals = np.linspace(-0.48 * math.pi, 0.48 * math.pi, C_v)
    for ri in range(R_v):
        vf = ri / float(R_v - 1)
        f_cur = 0.68 * (1.0 - vf) + (-0.08) * vf
        c_ax = a + up * (f_cur * h_span)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            h_hit = (0.30 - float(t_in)) if t_in is not None else None
            r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.195) else 0.116
            snout = 0.018 * math.exp(-(((vf - 0.66) / 0.20) ** 2)) * (max(0.0, math.cos(az)) ** 2.6)
            Q_m[ri, cj] = c_ax + d_r * (r_skin + 0.0195 + snout)
    plate = pf.solidify_plate_grid(f"{gid}_resp_plate", Q_m, mask_paint, ref_origin=hc, thick=0.0040, rim_lip=0.0016, rigid_joint="Head")
    out = [plate]
    # Twin leaded-glass ocular goggles + twin copper alkali filter canisters on lower cheeks
    for sgn, tg in ((-1.0, "L"), (1.0, "R")):
        ci_g = int(round((0.5 + sgn * 0.18) * (C_v - 1)))
        pg = Q_m[3, ci_g]
        og = pg - hc
        og[2] *= 0.25
        og /= max(float(np.linalg.norm(og)), 1e-6)
        sg = np.cross(up, og)
        sg /= max(float(np.linalg.norm(sg)), 1e-6)
        out.append(rosette(f"{gid}_gog_rim_{tg}", pg + og * 0.004, og, sg, 0.019, rim_paint, n=12, thick=0.008, rigid_joint="Head"))
        out.append(rosette(f"{gid}_gog_lens_{tg}", pg + og * 0.008, og, sg, 0.014, lens_paint, n=12, thick=0.006, rigid_joint="Head"))
        ci_f = int(round((0.5 + sgn * 0.22) * (C_v - 1)))
        pf_pt = Q_m[9, ci_f]
        out.append(rosette(f"{gid}_filter_{tg}", pf_pt + og * 0.010, og, sg, 0.021, rim_paint, n=12, thick=0.016, rigid_joint="Head"))
    return out


def _hongsa_temple_wings(gid: str, host_band: Part, silver_paint: Any) -> List[Part]:
    """Seated silver-white *Hongsa* Water-Swan swept temple wings mounted cleanly to brow band/helm."""
    a, b, up, bk, left = head_frame()
    fwd, rgt = -bk, -left
    ring = host_band.P[len(host_band.P) // 2]
    wings = []
    for sgn, tg in ((-1.0, "L"), (1.0, "R")):
        idx = int(np.argmax((ring - a) @ (rgt * sgn * 0.88 + fwd * 0.20)))
        p0 = ring[idx].copy()
        Q_w = np.zeros((5, 7, 3), dtype=np.float64)
        for ri, v_r in enumerate(np.linspace(0.0, 1.0, 5)):
            for cj, u_c in enumerate(np.linspace(0.0, 1.0, 7)):
                sweep_bk = -fwd * (0.078 * u_c)
                lift_up = up * (0.044 * (u_c ** 1.25) + 0.022 * v_r * (1.0 - 0.35 * u_c))
                flare_lat = rgt * (sgn * (0.004 + 0.018 * math.sin(u_c * math.pi)))
                Q_w[ri, cj] = p0 + sweep_bk + lift_up + flare_lat
        wings.append(pf.solidify_plate_grid(
            f"{gid}_hwing_{tg}", Q_w, silver_paint, ref_origin=a, thick=0.0034, rim_lip=0.0014, rigid_joint="Head"
        ))
    return wings


def _dorsal_pad(gid: str, pad_paint: Any, size: Tuple[float, float, float] = (0.19, 0.042, 0.23), z_center: Optional[float] = None) -> Tuple[List[Part], np.ndarray]:
    zc = (core.CHEST - 0.012) if z_center is None else float(z_center)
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


def _dorsal_box(name: str, p_mount: np.ndarray, dz: float, dx: float, width: float, height: float, depth: float, paint: Any, sink: float = 0.0030) -> Tuple[Part, np.ndarray]:
    cy = float(p_mount[1]) + 0.5 * float(depth) - float(sink)
    c = np.array([float(p_mount[0]) + float(dx), cy, float(p_mount[2]) + float(dz)], dtype=np.float64)
    ring = []
    for ang in np.linspace(0.0, 2.0 * math.pi, 16, endpoint=False):
        ca, sa = math.cos(ang), math.sin(ang)
        k = 0.82 * (1.0 / max(abs(ca), abs(sa))) + 0.18 * (1.0 / math.hypot(ca, sa))
        ring.append([-ca * k * width * 0.5, sa * k * depth * 0.5, 0.0])
    ring_arr = np.array(ring, dtype=np.float64)
    rows = [c + np.array([0.0, 0.0, z_off]) + ring_arr * sc for z_off, sc in (
        (height * 0.5, 0.04), (height * 0.5, 1.0), (height * 0.25, 1.0),
        (0.0, 1.0), (-height * 0.25, 1.0), (-height * 0.5, 1.0), (-height * 0.5, 0.04),
    )]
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


def _monotone_silk_cape(gid: str, paint: Any, z_bot: float, span: float = 0.48, flare: float = 0.075) -> List[Part]:
    cp = cape(f"{gid}_cape", z_bot=z_bot, paint=paint, z_top=core.SHOULDER - 0.008, span=span, ease=0.018, flare=flare, rows=16, n=26)
    Qc = cp.P.copy()
    R_c = Qc.shape[0]
    y_prev_med = -1.0
    for ri in range(R_c):
        v = ri / float(R_c - 1)
        Qc[ri, :, 1] += 0.004 + 0.056 * (v ** 1.35)
        row_med = float(np.median(Qc[ri, :, 1]))
        if y_prev_med > 0.0 and row_med < y_prev_med - 0.0015:
            Qc[ri, :, 1] += (y_prev_med - 0.0015 - row_med)
        y_prev_med = float(np.median(Qc[ri, :, 1]))
    cp.P = Qc
    return [cp]


def _uri_compile(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
    non_ferrous_tier: Optional[str] = None,
) -> Dict[str, Any]:
    flat_pts = _flat(parts)
    if non_ferrous_tier is not None:
        _assert_zero_ferrous(non_ferrous_tier, flat_pts)
    ent = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture=CULTURE_ID,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    if open_torso and "hide_parts" in ent:
        ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
    return ent


# ===========================================================================================================
# 4. TEN SYMMETRIC `upper_ria` TIERS x 6 SLOTS (`60M + 60F = 120` 1K PBR GARMENTS)
# ===========================================================================================================
def build_upper_ria_for_sex(sex_tag: str) -> List[Dict[str, Any]]:
    s = sex_tag
    items: List[Dict[str, Any]] = []
    a, b, up, bk, left = head_frame()
    fwd, rgt = -bk, -left

    # Shared canonical Upper Ria PBR paints
    p_porphyry_lac = P("uri_porphyry_lac", 0.04, bands=[
        B("top", 0.0, 0.04, "uri_prang_cavetto", "uri_prang_gold", "uri_porphyry_plum"),
        B("bottom", 0.0, 0.05, "uri_prang_cavetto", "uri_prang_gold", "uri_porphyry_plum"),
    ], fabric="armor.lamellar.urushi")
    p_paktong = P("uri_paktong_silver", 0.04, bands=[
        B("bottom", 0.0, 0.05, "uri_hongsa_swan", "uri_prang_gold", "uri_paktong_shadow"),
    ], fabric="metal.paktong.brushed")
    _tag_s_kw = {"silver_trim": True}
    p_paktong_plain = P("uri_paktong_silver", 0.04, fabric="metal.paktong.brushed")
    p_prang_gold = P("uri_prang_gold", 0.04, bands=[
        B("bottom", 0.0, 0.05, "uri_prang_cavetto", "uri_antique_gold", "uri_prang_gold"),
    ], fabric="metal.gold")
    p_gold_plain = P("uri_prang_gold", 0.04, fabric="metal.gold")
    p_tin_bronze = P("uri_bagan_bronze", 0.05, bands=[
        B("bottom", 0.0, 0.05, "uri_nephrite_fret", "uri_bagan_bronze", "uri_bagan_copper"),
    ], fabric="metal.bronze")
    p_bronze_plain = P("uri_bagan_bronze", 0.05, fabric="metal.bronze")
    p_bagan_copper = P("uri_bagan_copper", 0.05, fabric="metal.bronze")
    p_nephrite = P("uri_nephrite_jade", 0.03, fabric="stone.nephrite")
    p_turq_cab = P("uri_cabochon_turq", 0.03, fabric="ceramic.celadon.crackle")
    p_leaded_lens = P("uri_cabochon_turq", 0.02, fabric="glass.moonglass.leaded")

    p_dolomite_linen = P("uri_dolomite_cream", 0.06, bands=[
        B("bottom", 0.0, 0.06, "uri_prang_cavetto", "uri_indigo_slate", "uri_dolomite_cream"),
    ], fabric="cloth.linen.sea")
    p_gossamer_silk = P("uri_alabaster_silk", 0.04, bands=[
        B("bottom", 0.0, 0.07, "uri_hongsa_swan", "uri_prang_gold", "uri_porphyry_lac"),
    ], fabric="cloth.silk.spider")
    p_crimson_sabai = P("uri_crimson_silk", 0.04, bands=[
        B("bottom", 0.0, 0.05, "uri_hongsa_swan", "uri_paktong_silver", "uri_porphyry_plum"),
    ], fabric="cloth.silk.shot")
    p_porphyry_ikat = P("uri_porphyry_lac", 0.04, panels=[
        PN(0.0, 1.0, "uri_gossamer_ikat", "uri_prang_gold", "uri_porphyry_plum"),
    ], fabric="cloth.silk.golden_cable")
    p_slate_cloth = P("uri_indigo_slate", 0.06, bands=[
        B("bottom", 0.0, 0.05, "uri_gossamer_ikat", "uri_dolomite_cream", "uri_indigo_slate"),
    ], fabric="cloth.weave.twill")
    p_pioneer_silk = P("uri_indigo_slate", 0.04, bands=[
        B("bottom", 0.0, 0.08, "uri_lodestone_flux", "uri_bagan_bronze", "uri_indigo_slate"),
    ], panels=[
        PN(0.0, 1.0, "uri_lodestone_flux", "uri_dolomite_cream", "uri_indigo_slate"),
    ], fabric="cloth.silk.spider")
    p_alkali_canvas = P("uri_alkali_ochre", 0.07, fabric="cloth.oiled.alkali")
    p_delve_buckskin = P("uri_buckskin_ochre", 0.07, bands=[
        B("bottom", 0.0, 0.06, "uri_nephrite_fret", "uri_bagan_bronze", "uri_buckskin_ochre"),
    ], fabric="leather.buckskin")
    p_dark_leather = P("uri_dark_leather", 0.06, fabric="leather.polished")

    # -------------------------------------------------------------------------------------------------------
    # TIER 1: `springhollows_boatlift_tender` — Sikwīngi-Khālōyi Karst Boat-Lift Tender (open-crown headband -> shows hair!)
    # -------------------------------------------------------------------------------------------------------
    hb1_s = crown_band(f"uri_{s}_bl_wrap", p_slate_cloth, 0.61, 0.76, ease=0.021, flare=0.005, rows=5, n=42)
    hb1_c = crown_band(f"uri_{s}_bl_trim", p_dolomite_linen, 0.64, 0.72, ease=0.024, flare=0.003, rows=4, n=42)
    pb1 = hb1_c.P[2, int(np.argmax((hb1_c.P[2] - a) @ fwd))].copy()
    pb1[0] = 0.0
    pin1 = rosette(f"uri_{s}_bl_pin", pb1 + fwd * 0.004, fwd, rgt, 0.015, p_bagan_copper, n=12, thick=0.007, rigid_joint="Head")
    items.append(_uri_compile(f"uri_{s}_boatlift_slate_wrap", "Springhollows Open-Crown Lanna-Slate & Copper Sluice Fillet", "head", [hb1_s, hb1_c, pin1], covers_hair=False))

    tr1 = torso_tube(f"uri_{s}_bl_trunk", core.TOP - 0.005, core.WAIST - 0.054, 0.020, p_dolomite_linen, n=48, rows=20)
    slv1 = _ria_sleeves(f"uri_{s}_bl", p_slate_cloth, ease=0.015, f_end=0.80)
    _pre_expand_trunk_for_sleeves(tr1, slv1)
    col1 = _proud_cavetto_collar(f"uri_{s}_bl_col", 0.106, p_slate_cloth, [tr1], drop=0.080, scallop=0.08)
    bal1 = _proud_sabai_sash(f"uri_{s}_bl_strap", p_dark_leather, [tr1, col1], width=0.052)
    blt1 = _proud_belt(f"uri_{s}_bl_belt", core.WAIST - 0.044, core.WAIST + 0.024, p_bagan_copper, [tr1, bal1], clearance=0.010)
    med1 = _centerline_medallion(f"uri_{s}_bl_gauge", core.WAIST - 0.010, 0.025, p_bagan_copper, [tr1, blt1])
    items.append(_uri_compile(f"uri_{s}_springhollows_tunic", "Springhollows Dolomite-Linen & Copper Counterweight Tunic", "torso", [tr1, slv1, col1, bal1, blt1, med1]))

    items.append(_uri_compile(f"uri_{s}_hawser_work_cuffs", "Springhollows Leather & Bagan-Copper Hawser Cuffs", "gloves", _ria_cuff_wraps(f"uri_{s}_bl_cuff", p_dark_leather, bangle_paint=p_bagan_copper)))
    items.append(_uri_compile(f"uri_{s}_karst_sluice_breeches", "Springhollows Indigo-Slate Karst Sluice Breeches", "legs", _gossamer_sampot(f"uri_{s}_bl_legs", p_slate_cloth), legged=True))
    items.append(_uri_compile(f"uri_{s}_quay_counterweight_boots", "Springhollows Oiled-Leather & Copper Quay Boots", "feet", _ria_boots(f"uri_{s}_bl_ft", p_dark_leather, p_dark_leather, cuff_paint=p_bagan_copper, top=0.36)))

    pad1, pm1 = _dorsal_pad(f"uri_{s}_bl_bk", p_dark_leather, size=(0.19, 0.042, 0.22))
    can1, cc1 = _dorsal_box(f"uri_{s}_bl_canister", pm1, -0.02, 0.0, 0.15, 0.18, 0.068, p_bagan_copper)
    haw1 = tube(f"uri_{s}_bl_hawser", [pm1 + np.array([0.060 * math.cos(an), 0.044, 0.060 * math.sin(an) + 0.02]) for an in np.linspace(0.0, 2.0 * math.pi, 15)], 0.015, p_alkali_canvas, n=8, rigid_joint="Spine2")
    items.append(_uri_compile(f"uri_{s}_boatlift_hawser_pack", "Springhollows Coiled Boat-Lift Hawser & Copper Grease-Flask Pack", "back", _lock_dorsal(pad1 + [can1, haw1])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 2: `compass_hills_lodestone_delver` — STRICT ZERO FERROUS IRON (`tin-bronze` + `nephrite-jade` ONLY!)
    # -------------------------------------------------------------------------------------------------------
    NF_DELVER = "compass_hills_lodestone_delver"
    helm2 = pf.forged_galea(f"uri_{s}_ld_helm", p_tin_bronze, p_bronze_plain, cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    # Add sawn nephrite-jade brow insulator & bronze oil-lamp boss (`0` iron!)
    rib2 = helm2[1].P[2]
    pb2 = rib2[int(np.argmax((rib2 - a) @ fwd))].copy()
    pb2[0] = 0.0
    jade_b2 = rosette(f"uri_{s}_ld_jadebrow", pb2 + fwd * 0.006, fwd, rgt, 0.022, p_nephrite, n=14, thick=0.009, rigid_joint="Head")
    _restore_jade_nonferrous(jade_b2, p_nephrite)
    lamp2 = rosette(f"uri_{s}_ld_lamp", pb2 + fwd * 0.012, fwd, rgt, 0.012, p_bronze_plain, n=12, thick=0.010, rigid_joint="Head")
    items.append(_uri_compile(f"uri_{s}_lodestone_bronze_helm", "Compass Hills Non-Ferrous Tin-Bronze & Nephrite-Jade Delve Helm", "head", helm2 + [jade_b2, lamp2], covers_hair=True, non_ferrous_tier=NF_DELVER))

    tr2 = torso_tube(f"uri_{s}_ld_trunk", core.TOP - 0.005, core.WAIST - 0.056, 0.022, p_delve_buckskin, n=48, rows=20)
    slv2 = _ria_sleeves(f"uri_{s}_ld", p_dolomite_linen, ease=0.016, f_end=0.84)
    _pre_expand_trunk_for_sleeves(tr2, slv2)
    gor2 = _proud_cavetto_collar(f"uri_{s}_ld_gor", 0.114, p_tin_bronze, [tr2], drop=0.086, scallop=0.06)
    bal2 = _proud_sabai_sash(f"uri_{s}_ld_baldric", p_tin_bronze, [tr2, gor2], width=0.056)
    blt2 = _proud_belt(f"uri_{s}_ld_belt", core.WAIST - 0.045, core.WAIST + 0.026, p_bronze_plain, [tr2, bal2], clearance=0.010)
    jmed2 = _centerline_medallion(f"uri_{s}_ld_jade_bkl", core.WAIST - 0.010, 0.028, p_nephrite, [tr2, blt2])
    _restore_jade_nonferrous(jmed2, p_nephrite)
    jpec2 = _centerline_medallion(f"uri_{s}_ld_jade_pec", core.CHEST + 0.014, 0.026, p_nephrite, [tr2, gor2, bal2])
    _restore_jade_nonferrous(jpec2, p_nephrite)
    items.append(_uri_compile(f"uri_{s}_lodestone_delver_coat", "Compass Hills Buckskin Coat with Tin-Bronze & Sawn Nephrite Hardware", "torso", [tr2, slv2, gor2, bal2, blt2, jmed2, jpec2], non_ferrous_tier=NF_DELVER))

    vam2 = pf.forged_vambraces(f"uri_{s}_ld_vam", p_tin_bronze, trim_paint=p_bronze_plain, couter=False)
    glv2 = _ria_sealed_gloves(f"uri_{s}_ld_glv", p_bronze_plain, p_delve_buckskin, f0=0.66)
    items.append(_uri_compile(f"uri_{s}_nonferrous_delve_gloves", "Compass Hills Non-Ferrous Tin-Bronze Splint Delve Gauntlets", "gloves", vam2 + glv2, non_ferrous_tier=NF_DELVER))

    legs2 = _gossamer_sampot(f"uri_{s}_ld_legs", p_delve_buckskin, with_tassets=True, tasset_paint=p_tin_bronze, trim_paint=p_bronze_plain)
    items.append(_uri_compile(f"uri_{s}_compass_canton_trews", "Compass Hills Reinforced Buckskin & Tin-Bronze Delve Trews", "legs", legs2, legged=True, non_ferrous_tier=NF_DELVER))

    ft2 = pf.forged_greaves_and_sabatons(f"uri_{s}_ld_ft", p_tin_bronze, trim_paint=p_bronze_plain, boot_leather_paint=p_dark_leather, poleyn=True, sabatons=False)
    # Restore nephrite-jade knee poleyns (`0` iron!)
    for pt_f in ft2:
        if "_poleyn_" in getattr(pt_f, "name", ""):
            _restore_jade_nonferrous(pt_f, p_nephrite)
    items.append(_uri_compile(f"uri_{s}_bronze_cleat_delve_boots", "Compass Hills Tin-Bronze Greaves & Sawn Nephrite Knee-Caps", "feet", ft2, non_ferrous_tier=NF_DELVER))

    pad2, pm2 = _dorsal_pad(f"uri_{s}_ld_bk", p_delve_buckskin, size=(0.20, 0.044, 0.23))
    cask2, cc2 = _dorsal_box(f"uri_{s}_ld_cask", pm2, 0.0, 0.0, 0.17, 0.19, 0.072, p_tin_bronze)
    torus2 = tube(f"uri_{s}_ld_jade_torus", [cc2 + np.array([0.056 * math.cos(an), 0.042, 0.056 * math.sin(an)]) for an in np.linspace(0.0, 2.0 * math.pi, 17)], 0.015, p_nephrite, n=10, rigid_joint="Spine2")
    _restore_jade_nonferrous(torus2, p_nephrite)
    core_b2 = rosette(f"uri_{s}_ld_core_boss", cc2 + np.array([0.0, 0.044, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.028, p_bronze_plain, n=14, thick=0.014, rigid_joint="Spine2")
    items.append(_uri_compile(f"uri_{s}_superconductor_core_pack", "Compass Hills Tin-Bronze & Nephrite Superconductor Torus Pack", "back", _lock_dorsal(pad2 + [cask2, torus2, core_b2]), non_ferrous_tier=NF_DELVER))

    # -------------------------------------------------------------------------------------------------------
    # TIER 3: `weeping_fort_sap_breaker` — Weeping Fort Sap-Breakers Hazard Corps (Short Sword)
    # -------------------------------------------------------------------------------------------------------
    hood3 = pf.forged_skull_bowl(f"uri_{s}_sap_dome", p_bagan_copper, f_brow=0.63, f_low=-0.10, ease=0.018)
    resp3 = _outside_in_respirator_mask(f"uri_{s}_sap_mask", p_bagan_copper, p_leaded_lens, p_bronze_plain)
    items.append(_uri_compile(f"uri_{s}_sap_breaker_respirator", "Weeping Fort Copper & Leaded-Glass Alkali Respirator Helm", "head", [hood3] + resp3, covers_hair=True, covers_face=True))

    tr3 = torso_tube(f"uri_{s}_sap_trunk", core.TOP - 0.004, core.WAIST - 0.056, 0.023, p_alkali_canvas, n=48, rows=20)
    slv3 = _ria_sleeves(f"uri_{s}_sap", p_alkali_canvas, ease=0.016, f_end=0.84)
    _pre_expand_trunk_for_sleeves(tr3, slv3)
    col3 = _proud_cavetto_collar(f"uri_{s}_sap_seal", 0.114, p_bagan_copper, [tr3], drop=0.088, scallop=0.04)
    bal3 = _proud_sabai_sash(f"uri_{s}_sap_hose_strap", p_dark_leather, [tr3, col3], width=0.054)
    blt3 = _proud_belt(f"uri_{s}_sap_belt", core.WAIST - 0.046, core.WAIST + 0.028, p_bagan_copper, [tr3, bal3], clearance=0.010)
    med3 = _centerline_medallion(f"uri_{s}_sap_valve", core.CHEST + 0.012, 0.028, p_bronze_plain, [tr3, col3, bal3])
    items.append(_uri_compile(f"uri_{s}_sap_breaker_coat", "Weeping Fort Alkali-Proofed Oiled-Canvas Sap-Breaker Coat", "torso", [tr3, slv3, col3, bal3, blt3, med3]))

    items.append(_uri_compile(f"uri_{s}_dielectric_gauntlets", "Weeping Fort Dielectric Varnish-Sealed & Copper Gauntlets", "gloves", _ria_sealed_gloves(f"uri_{s}_sap_glv", p_bagan_copper, p_dark_leather, f0=0.40)))
    items.append(_uri_compile(f"uri_{s}_weeping_fort_leggings", "Weeping Fort Oiled Alkali-Proof Hazard Breeches", "legs", _gossamer_sampot(f"uri_{s}_sap_legs", p_alkali_canvas), legged=True))
    items.append(_uri_compile(f"uri_{s}_sap_wader_boots", "Weeping Fort Defoliant-Sealed High-Shaft Wader Boots", "feet", _ria_boots(f"uri_{s}_sap_ft", p_dark_leather, p_alkali_canvas, cuff_paint=p_bagan_copper, top=0.44)))

    pad3, pm3 = _dorsal_pad(f"uri_{s}_sap_bk", p_dark_leather, size=(0.20, 0.044, 0.24))
    tanks3 = []
    for sgn, tg in ((-1.0, "L"), (1.0, "R")):
        tx = sgn * 0.054
        tanks3.append(tube(f"uri_{s}_sap_tank_{tg}", [
            pm3 + np.array([tx, 0.044, -0.09]),
            pm3 + np.array([tx, 0.044, 0.09]),
        ], [0.036, 0.036], p_bagan_copper, n=14, rigid_joint="Spine2"))
    manif3 = tube(f"uri_{s}_sap_manifold", [pm3 + np.array([-0.06, 0.048, 0.10]), pm3 + np.array([0.06, 0.048, 0.10])], 0.012, p_bronze_plain, n=8, rigid_joint="Spine2")
    gauge3 = rosette(f"uri_{s}_sap_gauge", pm3 + np.array([0.0, 0.068, 0.02]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.024, p_leaded_lens, n=12, thick=0.010, rigid_joint="Spine2")
    items.append(_uri_compile(f"uri_{s}_varnish_condenser_pack", "Weeping Fort Twin Copper Dielectric Coil-Varnish Condenser Pack", "back", _lock_dorsal(pad3 + tanks3 + [manif3, gauge3])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 4: `pioneer_flux_technician` — STRICT ZERO FERROUS IRON (`tin-bronze` + `nephrite-jade` ONLY! Staff)
    # Open-crown optical circlet -> shows hair!
    # -------------------------------------------------------------------------------------------------------
    NF_PIONEER = "pioneer_flux_technician"
    circ4_b = crown_band(f"uri_{s}_pio_fillet", p_pioneer_silk, 0.61, 0.75, ease=0.021, flare=0.005, rows=5, n=42)
    circ4_m = crown_band(f"uri_{s}_pio_band", p_tin_bronze, 0.64, 0.72, ease=0.024, flare=0.004, rows=4, n=42)
    pb4 = circ4_m.P[2, int(np.argmax((circ4_m.P[2] - a) @ fwd))].copy()
    pb4[0] = 0.0
    j_lens4 = rosette(f"uri_{s}_pio_sight", pb4 + fwd * 0.005, fwd, rgt, 0.018, p_nephrite, n=14, thick=0.008, rigid_joint="Head")
    _restore_jade_nonferrous(j_lens4, p_nephrite)
    items.append(_uri_compile(f"uri_{s}_needle_collegium_cap", "Society of the Needle Open-Crown Tin-Bronze & Nephrite Circlet", "head", [circ4_b, circ4_m, j_lens4], covers_hair=False, non_ferrous_tier=NF_PIONEER))

    tr4 = torso_tube(f"uri_{s}_pio_trunk", core.TOP - 0.004, core.WAIST - 0.056, 0.021, p_pioneer_silk, n=50, rows=22)
    slv4 = _ria_sleeves(f"uri_{s}_pio", p_gossamer_silk, ease=0.015, f_end=0.84)
    _pre_expand_trunk_for_sleeves(tr4, slv4)
    col4 = stand_collar(f"uri_{s}_pio_col", p_tin_bronze, high=0.044)
    gor4 = _proud_cavetto_collar(f"uri_{s}_pio_gor", 0.116, p_tin_bronze, [tr4], drop=0.088, scallop=0.12)
    sab4 = _proud_sabai_sash(f"uri_{s}_pio_coil_sash", p_crimson_sabai, [tr4, gor4], width=0.062)
    blt4 = _proud_belt(f"uri_{s}_pio_belt", core.WAIST - 0.044, core.WAIST + 0.026, p_tin_bronze, [tr4, sab4], clearance=0.010)
    comp4_outer = _centerline_medallion(f"uri_{s}_pio_gimbal", core.CHEST + 0.012, 0.032, p_bronze_plain, [tr4, gor4, sab4])
    comp4_jade = _centerline_medallion(f"uri_{s}_pio_flux_jade", core.CHEST + 0.012, 0.020, p_nephrite, [tr4, gor4, sab4, comp4_outer])
    _restore_jade_nonferrous(comp4_jade, p_nephrite)
    items.append(_uri_compile(f"uri_{s}_flux_collegium_robe", "Pioneer Dielectric Spider-Silk Robe & Bronze-Jade 85mT Flux-Compass", "torso", [tr4, slv4, col4, gor4, sab4, blt4, comp4_outer, comp4_jade], non_ferrous_tier=NF_PIONEER))

    glv4 = _ria_sealed_gloves(f"uri_{s}_pio_glv", p_tin_bronze, p_gossamer_silk, finger_paint=p_dark_leather, f0=0.46)
    items.append(_uri_compile(f"uri_{s}_silk_insulator_gloves", "Pioneer Dielectric Spider-Silk & Tin-Bronze Insulator Gloves", "gloves", glv4, non_ferrous_tier=NF_PIONEER))

    items.append(_uri_compile(f"uri_{s}_pioneer_survey_sampot", "Pioneer Lake-Sheen Gossamer & Indigo-Slate Geodetic Sampot", "legs", _gossamer_sampot(f"uri_{s}_pio_legs", p_pioneer_silk), legged=True, non_ferrous_tier=NF_PIONEER))
    items.append(_uri_compile(f"uri_{s}_pioneer_bronze_boots", "Pioneer Survey Boots with Non-Ferrous Tin-Bronze Clasps", "feet", _ria_boots(f"uri_{s}_pio_ft", p_dark_leather, p_dark_leather, cuff_paint=p_tin_bronze, top=0.38), non_ferrous_tier=NF_PIONEER))

    pad4, pm4 = _dorsal_pad(f"uri_{s}_pio_bk", p_dark_leather, size=(0.19, 0.042, 0.23))
    dyn4, cd4 = _dorsal_box(f"uri_{s}_pio_dynamo", pm4, 0.02, 0.0, 0.17, 0.16, 0.068, p_tin_bronze)
    spool4 = tube(f"uri_{s}_pio_wire_spool", [pm4 + np.array([-0.085, 0.042, -0.08]), pm4 + np.array([0.085, 0.042, -0.08])], 0.032, p_gossamer_silk, n=14, rigid_joint="Spine2")
    jring4 = rosette(f"uri_{s}_pio_jade_insul", cd4 + np.array([0.0, 0.040, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.030, p_nephrite, n=16, thick=0.012, rigid_joint="Spine2")
    _restore_jade_nonferrous(jring4, p_nephrite)
    items.append(_uri_compile(f"uri_{s}_hydro_dynamo_spool_pack", "Pioneer Tin-Bronze Hydro-Dynamo & Silk Telegraph Spool Pack", "back", _lock_dorsal(pad4 + [dyn4, spool4, jring4]), non_ferrous_tier=NF_PIONEER))

    # -------------------------------------------------------------------------------------------------------
    # TIER 5: `hongsa_stirrup_arbalester` — Porphyry & Paktong Stirrup-Crossbow Marksman (2H Crossbow)
    # -------------------------------------------------------------------------------------------------------
    helm5 = pf.forged_galea(f"uri_{s}_arb_helm", p_porphyry_lac, p_paktong_plain, cheek_guards=False, neck_guard=True, brow_peak=False, brim_w=0.044, brow_f=0.64)
    items.append(_uri_compile(f"uri_{s}_arbalester_kettle_helm", "Upper Ria Porphyry-Lacquer & Paktong Kettle-Casque", "head", helm5, covers_hair=True))

    cui5, ov_fn5 = pf.forged_cuirass(f"uri_{s}_arb_cui", p_porphyry_lac, trim_paint=p_paktong_plain, style="lamellar", ease=0.022)
    slv5 = _ria_sleeves(f"uri_{s}_arb", p_dolomite_linen, ease=0.015, f_end=0.84)
    _pre_expand_trunk_for_sleeves(cui5, slv5)
    ov5 = ov_fn5(cui5) if callable(ov_fn5) else []
    gor5 = pf.forged_gorget(f"uri_{s}_arb_gor", p_paktong_plain, p_prang_gold, [cui5], width=0.112, drop=0.084)
    sab5 = _proud_sabai_sash(f"uri_{s}_arb_sabai", p_gossamer_silk, [cui5, gor5], width=0.058)
    blt5 = _proud_belt(f"uri_{s}_arb_belt", core.WAIST - 0.044, core.WAIST + 0.028, p_paktong_plain, [cui5, sab5], clearance=0.010)
    items.append(_uri_compile(f"uri_{s}_hongsa_arbalester_coat", "Upper Ria Porphyry-Urushi Brigandine & Paktong Spanning-Belt", "torso", [cui5, slv5, ov5, gor5, sab5, blt5]))

    vam5 = pf.forged_vambraces(f"uri_{s}_arb_vam", p_paktong_plain, trim_paint=p_prang_gold, couter=False)
    glv5 = _ria_sealed_gloves(f"uri_{s}_arb_glv", p_paktong_plain, p_dark_leather, f0=0.66)
    items.append(_uri_compile(f"uri_{s}_crossbow_spanning_gloves", "Upper Ria Brushed Paktong Vambraces & Trigger-Finger Gloves", "gloves", vam5 + glv5))

    items.append(_uri_compile(f"uri_{s}_arbalester_sampot_trews", "Upper Ria Porphyry & Dolomite-Cream Pleated Sampot Breeches", "legs", _gossamer_sampot(f"uri_{s}_arb_legs", p_porphyry_ikat), legged=True))
    items.append(_uri_compile(f"uri_{s}_stirrup_brace_boots", "Upper Ria Paktong-Guarded Stirrup-Bracing Boots", "feet", _ria_boots(f"uri_{s}_arb_ft", p_dark_leather, p_porphyry_lac, cuff_paint=p_paktong_plain, top=0.40)))

    pad5, pm5 = _dorsal_pad(f"uri_{s}_arb_bk", p_dark_leather, size=(0.18, 0.040, 0.23))
    qbox5, cq5 = _dorsal_box(f"uri_{s}_arb_quiver", pm5, -0.01, 0.0, 0.14, 0.20, 0.064, p_porphyry_lac)
    qrim5 = _dorsal_box(f"uri_{s}_arb_qrim", pm5, 0.09, 0.0, 0.15, 0.032, 0.068, p_paktong_plain)[0]
    bolts5 = [
        tube(f"uri_{s}_bolt_{kb}", [pm5 + np.array([dx_b, 0.036, 0.10]), pm5 + np.array([dx_b, 0.038, 0.20])], [0.005, 0.007], p_crimson_sabai, n=6, rigid_joint="Spine2")
        for kb, dx_b in enumerate((-0.032, 0.0, 0.032))
    ]
    items.append(_uri_compile(f"uri_{s}_porphyry_quarrel_quiver", "Upper Ria Porphyry-Lacquer & Silver-Hongsa Quarrel Quiver", "back", _lock_dorsal(pad5 + [qbox5, qrim5] + bolts5)))

    # -------------------------------------------------------------------------------------------------------
    # TIER 6: `prang_crimson_lance_guard` — Dromos & Cavetto-Pylon Lance Guard (Spear + Curved Shield)
    # -------------------------------------------------------------------------------------------------------
    helm6 = pf.forged_galea(f"uri_{s}_lnc_helm", p_porphyry_lac, p_paktong_plain, crest_paint=p_paktong_plain, cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    items.append(_uri_compile(f"uri_{s}_prang_lance_galea", "Upper Ria Crimson-Porphyry & Silver-Hongsa Dromos Helm", "head", helm6, covers_hair=True))

    cui6, ov_fn6 = pf.forged_cuirass(f"uri_{s}_lnc_cui", p_porphyry_lac, trim_paint=p_prang_gold, style="lamellar", ease=0.023)
    slv6 = _ria_sleeves(f"uri_{s}_lnc", p_gossamer_silk, ease=0.015, f_end=0.84)
    _pre_expand_trunk_for_sleeves(cui6, slv6)
    ov6 = ov_fn6(cui6) if callable(ov_fn6) else []
    gor6 = pf.forged_gorget(f"uri_{s}_lnc_gor", p_paktong_plain, p_prang_gold, [cui6], width=0.116, drop=0.088)
    pld6 = pf.forged_pauldrons(f"uri_{s}_lnc_pld", p_paktong_plain, trim_paint=p_porphyry_lac, lames=3, haute_piece=False, ease=0.024)
    blt6 = _proud_belt(f"uri_{s}_lnc_belt", core.WAIST - 0.044, core.WAIST + 0.026, p_prang_gold, [cui6], clearance=0.010)
    med6 = _centerline_medallion(f"uri_{s}_lnc_turq", core.CHEST + 0.012, 0.026, p_turq_cab, [cui6, gor6])
    items.append(_uri_compile(f"uri_{s}_prang_lamellar_cuirass", "Upper Ria Crimson-Porphyry Lamellar Cuirass & Paktong Gorget", "torso", [cui6, slv6, ov6, gor6, pld6, blt6, med6]))

    items.append(_uri_compile(f"uri_{s}_lance_paktong_vambraces", "Upper Ria Brushed Paktong & Gold Forearm Vambrace Gauntlets", "gloves", pf.forged_plate_gauntlets(f"uri_{s}_lnc_glv", p_paktong_plain, p_prang_gold, finger_paint=p_dark_leather, couter=False)))
    items.append(_uri_compile(f"uri_{s}_prang_pteruges_kilt", "Upper Ria Porphyry-Crimson & Alabaster Pteruges War-Kilt", "legs", pf.forged_pteruges_skirt(f"uri_{s}_lnc_legs", p_porphyry_ikat, p_gossamer_silk, metal_trim_paint=p_paktong_plain, n_straps=16, with_tassets=False), legged=True))
    items.append(_uri_compile(f"uri_{s}_dromos_paktong_greaves", "Upper Ria Brushed Paktong & Gold Dromos Shin Ocreae", "feet", pf.forged_greaves_and_sabatons(f"uri_{s}_lnc_ft", p_paktong_plain, trim_paint=p_prang_gold, boot_leather_paint=p_dark_leather, poleyn=True, sabatons=False)))
    items.append(_uri_compile(f"uri_{s}_dromos_cloister_cape", "Upper Ria Alabaster-Silk & Porphyry-Bordered Dromos Mantle", "back", _monotone_silk_cape(f"uri_{s}_lnc_cape", p_gossamer_silk, z_bot=core.WAIST - 0.06, span=0.46, flare=0.072)))

    # -------------------------------------------------------------------------------------------------------
    # TIER 7: `silver_hongsa_buckler_duelist` — Silver-Hongsa Sword & Buckler Duelist (open-crown winged diadem -> shows hair!)
    # -------------------------------------------------------------------------------------------------------
    dia7_b = crown_band(f"uri_{s}_due_base", p_porphyry_lac, 0.61, 0.75, ease=0.021, flare=0.005, rows=5, n=42)
    dia7_s = crown_band(f"uri_{s}_due_silver", p_paktong_plain, 0.64, 0.73, ease=0.024, flare=0.004, rows=4, n=42)
    wings7 = _hongsa_temple_wings(f"uri_{s}_due", dia7_s, p_paktong_plain)
    pb7 = dia7_s.P[2, int(np.argmax((dia7_s.P[2] - a) @ fwd))].copy()
    pb7[0] = 0.0
    cab7 = rosette(f"uri_{s}_due_cab", pb7 + fwd * 0.005, fwd, rgt, 0.016, p_turq_cab, n=14, thick=0.008, rigid_joint="Head")
    items.append(_uri_compile(f"uri_{s}_hongsa_duelist_helm", "Upper Ria Open-Crown Winged Silver-Hongsa Duelist Diadem", "head", [dia7_b, dia7_s, cab7] + wings7, covers_hair=False))

    cui7, ov_fn7 = pf.forged_cuirass(f"uri_{s}_due_cui", p_paktong, trim_paint=p_prang_gold, style="talia_plate", ease=0.022)
    _tag_pbr(cui7, **_tag_s_kw)
    slv7 = _ria_sleeves(f"uri_{s}_due", p_crimson_sabai, ease=0.015, f_end=0.84)
    _pre_expand_trunk_for_sleeves(cui7, slv7)
    ov7 = ov_fn7(cui7) if callable(ov_fn7) else []
    gor7 = pf.forged_gorget(f"uri_{s}_due_gor", p_porphyry_lac, p_paktong_plain, [cui7], width=0.112, drop=0.084)
    sab7 = _proud_sabai_sash(f"uri_{s}_due_sabai", p_crimson_sabai, [cui7, gor7], width=0.062)
    blt7 = _proud_belt(f"uri_{s}_due_belt", core.WAIST - 0.044, core.WAIST + 0.024, p_prang_gold, [cui7, sab7], clearance=0.010)
    med7 = _centerline_medallion(f"uri_{s}_due_med", core.CHEST + 0.012, 0.026, p_turq_cab, [cui7, gor7, sab7])
    items.append(_uri_compile(f"uri_{s}_hongsa_duelist_cuirass", "Upper Ria Fluted Silver-Paktong Breastplate & Crimson Sabai", "torso", [cui7, slv7, ov7, gor7, sab7, blt7, med7]))

    items.append(_uri_compile(f"uri_{s}_duelist_winged_gauntlets", "Upper Ria Brushed Silver-Paktong Winged-Couter Gauntlets", "gloves", pf.forged_plate_gauntlets(f"uri_{s}_due_glv", p_paktong_plain, p_porphyry_lac, finger_paint=p_dark_leather, couter=True)))
    items.append(_uri_compile(f"uri_{s}_duelist_gossamer_sampot", "Upper Ria Gossamer-Silk Chong Kben & Silver-Paktong Tassets", "legs", _gossamer_sampot(f"uri_{s}_due_legs", p_gossamer_silk, with_tassets=True, tasset_paint=p_paktong_plain, trim_paint=p_prang_gold), legged=True))
    items.append(_uri_compile(f"uri_{s}_duelist_silver_greaves", "Upper Ria Brushed Silver-Paktong & Crimson Duelist Greaves", "feet", pf.forged_greaves_and_sabatons(f"uri_{s}_due_ft", p_paktong_plain, trim_paint=p_porphyry_lac, boot_leather_paint=p_dark_leather, poleyn=True, sabatons=False)))
    items.append(_uri_compile(f"uri_{s}_hongsa_duelist_stole", "Upper Ria Crimson & Silver-Hongsa Gossamer Duelist Stole", "back", _monotone_silk_cape(f"uri_{s}_due_stole", p_crimson_sabai, z_bot=core.WAIST - 0.04, span=0.40, flare=0.065)))

    # -------------------------------------------------------------------------------------------------------
    # TIER 8: `preah_khan_oval_champion` — Royal Preah Khan Temple Champion (Khmer Sword + Oval Shield)
    # -------------------------------------------------------------------------------------------------------
    helm8 = pf.forged_galea(
        f"uri_{s}_pk_helm", p_porphyry_lac, p_prang_gold,
        visor_style="praetorian_mask", visor_paint=p_paktong_plain,
        cheek_guards=False, neck_guard=True, brow_peak=False, brow_f=0.63,
    )
    wings8 = _hongsa_temple_wings(f"uri_{s}_pk", helm8[1], p_paktong_plain)
    items.append(_uri_compile(f"uri_{s}_preah_khan_visored_helm", "Preah Khan Porphyry-Lacquer & Silver-Hongsa Mask Helm", "head", helm8 + wings8, covers_hair=True, covers_face=True))

    cui8, ov_fn8 = pf.forged_cuirass(f"uri_{s}_pk_cui", p_porphyry_lac, trim_paint=p_prang_gold, style="musculata", ease=0.024)
    slv8 = _ria_sleeves(f"uri_{s}_pk", p_porphyry_ikat, ease=0.015, f_end=0.84)
    _pre_expand_trunk_for_sleeves(cui8, slv8)
    ov8 = ov_fn8(cui8) if callable(ov_fn8) else []
    gor8 = pf.forged_gorget(f"uri_{s}_pk_gor", p_prang_gold, p_paktong_plain, [cui8], width=0.118, drop=0.090)
    pld8 = pf.forged_pauldrons(f"uri_{s}_pk_pld", p_porphyry_lac, trim_paint=p_prang_gold, lames=4, haute_piece=True, besagew=True, ease=0.025)
    blt8 = _proud_belt(f"uri_{s}_pk_belt", core.WAIST - 0.044, core.WAIST + 0.028, p_prang_gold, [cui8], clearance=0.010)
    med8 = _centerline_medallion(f"uri_{s}_pk_swan", core.CHEST + 0.012, 0.032, p_paktong_plain, [cui8, gor8])
    items.append(_uri_compile(f"uri_{s}_preah_khan_plate_armor", "Preah Khan Imperial Porphyry-Urushi & Twin-Hongsa Plate Cuirass", "torso", [cui8, slv8, ov8, gor8, pld8, blt8, med8]))

    items.append(_uri_compile(f"uri_{s}_preah_khan_gauntlets", "Preah Khan Gold & Porphyry-Lacquer Articulated Gauntlets", "gloves", pf.forged_plate_gauntlets(f"uri_{s}_pk_glv", p_porphyry_lac, p_prang_gold, finger_paint=p_paktong_plain, couter=True)))
    items.append(_uri_compile(f"uri_{s}_preah_khan_tasset_kilt", "Preah Khan Porphyry-Gold Pteruges & Silver-Paktong Tassets", "legs", pf.forged_pteruges_skirt(f"uri_{s}_pk_legs", p_porphyry_ikat, p_gossamer_silk, metal_trim_paint=p_prang_gold, n_straps=18, with_tassets=True, tasset_paint=p_paktong_plain), legged=True))
    items.append(_uri_compile(f"uri_{s}_preah_khan_sabatons", "Preah Khan Porphyry, Gold & Silver-Paktong Sabatons", "feet", pf.forged_greaves_and_sabatons(f"uri_{s}_pk_ft", p_porphyry_lac, trim_paint=p_prang_gold, boot_leather_paint=p_dark_leather, poleyn=True, sabatons=True)))
    items.append(_uri_compile(f"uri_{s}_preah_khan_war_cloak", "Preah Khan Imperial Porphyry & Gold Prang Champion Cloak", "back", _monotone_silk_cape(f"uri_{s}_pk_cloak", p_porphyry_ikat, z_bot=core.CROTCH - 0.06, span=0.50, flare=0.082)))

    # -------------------------------------------------------------------------------------------------------
    # TIER 9: `silver_swan_barge_captain` — Silver-Swan Palace-Barge Commander (Khmer Sword + Scabbard; open-crown coronet -> shows hair!)
    # -------------------------------------------------------------------------------------------------------
    cor9_s = crown_band(f"uri_{s}_cap_base", p_paktong_plain, 0.61, 0.76, ease=0.021, flare=0.007, rows=5, n=42)
    cor9_g = crown_band(f"uri_{s}_cap_rim", p_prang_gold, 0.64, 0.78, ease=0.024, flare=0.009, rows=5, n=42)
    Qd9 = cor9_g.P.copy()
    angs9 = np.linspace(0.0, 2.0 * math.pi, Qd9.shape[1], endpoint=False)
    Qd9[-1, :, 2] += 0.0095 * (np.abs(np.sin(angs9 * 7.0)) ** 1.3)
    cor9_g.P = Qd9
    wings9 = _hongsa_temple_wings(f"uri_{s}_cap", cor9_g, p_paktong_plain)
    pb9 = cor9_g.P[2, int(np.argmax((cor9_g.P[2] - a) @ fwd))].copy()
    pb9[0] = 0.0
    cab9 = rosette(f"uri_{s}_cap_turq", pb9 + fwd * 0.005, fwd, rgt, 0.017, p_turq_cab, n=14, thick=0.008, rigid_joint="Head")
    items.append(_uri_compile(f"uri_{s}_swan_captain_coronet", "Upper Ria Open-Crown Silver-Hongsa & Turquoise Barge Coronet", "head", [cor9_s, cor9_g, cab9] + wings9, covers_hair=False))

    cui9, ov_fn9 = pf.forged_cuirass(f"uri_{s}_cap_cui", p_paktong, trim_paint=p_prang_gold, style="musculata", ease=0.023)
    _tag_pbr(cui9, **_tag_s_kw)
    slv9 = _ria_sleeves(f"uri_{s}_cap", p_gossamer_silk, ease=0.015, f_end=0.84)
    _pre_expand_trunk_for_sleeves(cui9, slv9)
    ov9 = ov_fn9(cui9) if callable(ov_fn9) else []
    gor9 = pf.forged_gorget(f"uri_{s}_cap_gor", p_prang_gold, p_porphyry_lac, [cui9], width=0.118, drop=0.090)
    pld9 = pf.forged_pauldrons(f"uri_{s}_cap_pld", p_paktong_plain, trim_paint=p_prang_gold, lames=4, haute_piece=True, ease=0.024)
    sab9 = _proud_sabai_sash(f"uri_{s}_cap_sabai", p_crimson_sabai, [cui9, gor9], width=0.064)
    blt9 = _proud_belt(f"uri_{s}_cap_belt", core.WAIST - 0.044, core.WAIST + 0.026, p_porphyry_lac, [cui9, sab9], clearance=0.010)
    med9 = _centerline_medallion(f"uri_{s}_cap_med", core.WAIST - 0.010, 0.028, p_turq_cab, [cui9, blt9])
    items.append(_uri_compile(f"uri_{s}_swan_barge_cuirass", "Upper Ria Silver-Swan Paktong Cuirass & Crimson Palace-Barge Sabai", "torso", [cui9, slv9, ov9, gor9, pld9, sab9, blt9, med9]))

    items.append(_uri_compile(f"uri_{s}_swan_captain_cuffs", "Upper Ria Silver-Paktong & Gold Palace-Barge Officer Gauntlets", "gloves", pf.forged_plate_gauntlets(f"uri_{s}_cap_glv", p_paktong_plain, p_prang_gold, finger_paint=p_paktong_plain, couter=True)))
    items.append(_uri_compile(f"uri_{s}_swan_captain_sampot", "Upper Ria Lake-Sheen Gossamer Sampot & Silver-Paktong Tassets", "legs", _gossamer_sampot(f"uri_{s}_cap_legs", p_gossamer_silk, with_tassets=True, tasset_paint=p_paktong_plain, trim_paint=p_prang_gold), legged=True))
    items.append(_uri_compile(f"uri_{s}_swan_captain_boots", "Upper Ria Silver-Paktong & Porphyry Swan-Toe Officer Boots", "feet", _ria_boots(f"uri_{s}_cap_ft", p_dark_leather, p_porphyry_lac, cuff_paint=p_paktong_plain, top=0.40, swan_toe_paint=p_paktong_plain)))

    pad9, pm9 = _dorsal_pad(f"uri_{s}_cap_bk", p_porphyry_lac, size=(0.19, 0.042, 0.23))
    soc9, _ = _dorsal_box(f"uri_{s}_cap_socket", pm9, 0.0, 0.0, 0.16, 0.17, 0.064, p_paktong_plain)
    pens9 = []
    for sgn, tg in ((-1.0, "L"), (1.0, "R")):
        sx = sgn * 0.066
        pens9.append(tube(f"uri_{s}_cap_staff_{tg}", [pm9 + np.array([sx, 0.042, -0.06]), pm9 + np.array([sx * 1.14, 0.056, 0.27])], [0.0085, 0.0065], p_gold_plain, n=8, rigid_joint="Spine2"))
        pens9.append(rosette(f"uri_{s}_cap_swan_{tg}", pm9 + np.array([sx * 1.14, 0.058, 0.29]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.026, p_paktong_plain, n=14, thick=0.010, rigid_joint="Spine2"))
    items.append(_uri_compile(f"uri_{s}_swan_pennant_pack", "Upper Ria Twin Silver-Hongsa Palace-Barge Command Standards", "back", _lock_dorsal(pad9 + [soc9] + pens9)))

    # -------------------------------------------------------------------------------------------------------
    # TIER 10: `akwala_liwayi_prang_archon` — Sovereign Prang Archon of Ākwala-Līwayi (2H Gilded Prang-Lotus Staff)
    # -------------------------------------------------------------------------------------------------------
    p_archon_gold = P("uri_prang_gold", 0.04, bands=[
        B("bottom", 0.0, 0.06, "uri_hongsa_swan", "uri_porphyry_lac", "uri_prang_gold"),
    ], fabric="metal.gold.sheet.beaten")
    helm10 = pf.forged_galea(f"uri_{s}_arc_helm", p_porphyry_lac, p_archon_gold, crest_paint=p_paktong_plain, cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    wings10 = _hongsa_temple_wings(f"uri_{s}_arc", helm10[1], p_paktong_plain)
    # Seated low lotus cushion crown on spherical bowl (<= 14mm seated — zero ogive spire!)
    top_r10 = helm10[0].P[-4].copy()
    Q_lot10 = np.zeros((4, top_r10.shape[0], 3), dtype=np.float64)
    for ri, (rad_sc, dz) in enumerate(((0.98, -0.002), (1.03, 0.004), (0.70, 0.011), (0.06, 0.014))):
        ctr_r = top_r10.mean(axis=0)
        Q_lot10[ri] = ctr_r + (top_r10 - ctr_r) * rad_sc + up * dz
    lot_cap10 = Part(f"uri_{s}_arc_lotus_cap", Q_lot10, True, ["body"] * 4, p_archon_gold, rigid_joint="Head")
    pb10 = helm10[1].P[2, int(np.argmax((helm10[1].P[2] - a) @ fwd))].copy()
    pb10[0] = 0.0
    cab10 = rosette(f"uri_{s}_arc_turq", pb10 + fwd * 0.006, fwd, rgt, 0.018, p_turq_cab, n=14, thick=0.009, rigid_joint="Head")
    items.append(_uri_compile(f"uri_{s}_archon_prang_crown_helm", "Ākwala-Līwayi Sovereign Porphyry, Gold & Silver-Hongsa Prang Helm", "head", helm10 + wings10 + [lot_cap10, cab10], covers_hair=True))

    cui10, ov_fn10 = pf.forged_cuirass(f"uri_{s}_arc_cui", p_porphyry_lac, trim_paint=p_archon_gold, style="talia_plate", plackart=True, ease=0.024)
    slv10 = _ria_sleeves(f"uri_{s}_arc", p_porphyry_ikat, ease=0.015, f_end=0.84)
    _pre_expand_trunk_for_sleeves(cui10, slv10)
    ov10 = ov_fn10(cui10) if callable(ov_fn10) else []
    gor10 = pf.forged_gorget(f"uri_{s}_arc_gor", p_archon_gold, p_paktong_plain, [cui10] + ov10, width=0.120, drop=0.092)
    pld10 = pf.forged_pauldrons(f"uri_{s}_arc_pld", p_paktong_plain, trim_paint=p_archon_gold, lames=4, haute_piece=True, besagew=True, ease=0.025)
    sab10 = _proud_sabai_sash(f"uri_{s}_arc_sabai", p_gossamer_silk, [cui10, gor10] + ov10, width=0.064, clearance=0.011)
    blt10 = _proud_belt(f"uri_{s}_arc_belt", core.WAIST - 0.044, core.WAIST + 0.028, p_archon_gold, [cui10, sab10] + ov10, clearance=0.011)
    med10 = _centerline_medallion(f"uri_{s}_arc_gem", core.CHEST + 0.014, 0.032, p_turq_cab, [cui10, gor10, sab10] + ov10)
    items.append(_uri_compile(f"uri_{s}_archon_porphyry_robe_armor", "Ākwala-Līwayi Porphyry-Urushi, Gold & Silver-Hongsa Archon Cuirass", "torso", [cui10, slv10, ov10, gor10, pld10, sab10, blt10, med10]))

    items.append(_uri_compile(f"uri_{s}_archon_lotus_gauntlets", "Ākwala-Līwayi Burnished-Gold & Silver-Paktong Archon Gauntlets", "gloves", pf.forged_plate_gauntlets(f"uri_{s}_arc_glv", p_archon_gold, p_paktong_plain, finger_paint=p_gold_plain, couter=True)))
    items.append(_uri_compile(f"uri_{s}_archon_imperial_sampot", "Ākwala-Līwayi Gossamer-Brocade Sampot & Gold-Paktong Tassets", "legs", pf.forged_pteruges_skirt(f"uri_{s}_arc_legs", p_porphyry_ikat, p_gossamer_silk, metal_trim_paint=p_archon_gold, n_straps=18, with_tassets=True, tasset_paint=p_archon_gold), legged=True))
    items.append(_uri_compile(f"uri_{s}_archon_prang_sabatons", "Ākwala-Līwayi Burnished-Gold & Silver-Paktong Winged Sabatons", "feet", pf.forged_greaves_and_sabatons(f"uri_{s}_arc_ft", p_archon_gold, trim_paint=p_paktong_plain, boot_leather_paint=p_dark_leather, poleyn=True, sabatons=True)))

    p_archon_mantle = P("uri_porphyry_lac", 0.04, bands=[
        B("bottom", 0.0, 0.12, "uri_hongsa_swan", "uri_paktong_silver", "uri_porphyry_plum"),
    ], panels=[
        PN(0.15, 0.85, "uri_prang_cavetto", "uri_prang_gold", "uri_porphyry_lac"),
    ], fabric="cloth.silk.golden_cable")
    items.append(_uri_compile(f"uri_{s}_archon_hongsa_mantle", "Ākwala-Līwayi Imperial Porphyry, Gold & Silver-Hongsa Archon Mantle", "back", _monotone_silk_cape(f"uri_{s}_arc_mantle", p_archon_mantle, z_bot=core.CROTCH - 0.08, span=0.52, flare=0.085)))

    return items


# ===========================================================================================================
# 5. CANONICAL `upper_ria` PEOPLE ENTRY (`sum(tiers) == 1.000000`, ALL 9 `msh_upper_ria_*` EQUIPPED!)
# ===========================================================================================================
UPPER_RIA_TIERS: List[List[Any]] = [
    ["springhollows_boatlift_tender",  0.18],
    ["compass_hills_lodestone_delver", 0.12],
    ["weeping_fort_sap_breaker",       0.09],
    ["pioneer_flux_technician",        0.10],
    ["hongsa_stirrup_arbalester",      0.11],
    ["prang_crimson_lance_guard",      0.12],
    ["silver_hongsa_buckler_duelist",  0.09],
    ["preah_khan_oval_champion",       0.07],
    ["silver_swan_barge_captain",      0.07],
    ["akwala_liwayi_prang_archon",     0.05],
]

UPPER_RIA_TIER_LABELS: Dict[str, str] = {
    "springhollows_boatlift_tender":  "Springhollows (Sikwīngi-Khālōyi) Karst Counterweight Boat-Lift Tender",
    "compass_hills_lodestone_delver": "Compass Hills Non-Ferrous Tin-Bronze & Nephrite Superconductor Delver",
    "weeping_fort_sap_breaker":       "Weeping Fort Pioneer Sap-Breaker & Dielectric Varnish Condenser",
    "pioneer_flux_technician":        "Society of the Needle (Pioneers) Non-Ferrous 85mT Flux Technician",
    "hongsa_stirrup_arbalester":      "Upper Ria Porphyry & Silver-Hongsa Stirrup-Crossbow Arbalester",
    "prang_crimson_lance_guard":      "Upper Ria Crimson-Lacquer Prang Lance & Curved-Shield Guard",
    "silver_hongsa_buckler_duelist":  "Upper Ria Silver-Hongsa Short-Sword & Lotus-Buckler Duelist",
    "preah_khan_oval_champion":       "Upper Ria Preah-Khan Royal Sword & Twin-Hongsa Oval Champion",
    "silver_swan_barge_captain":      "Upper Ria Silver-Swan Palace-Barge Captain (Sword & Scabbard)",
    "akwala_liwayi_prang_archon":     "Ākwala-Līwayi Sovereign Prang-Lotus Staff Archon",
}


def _build_people_entry() -> Dict[str, Any]:
    def _outfits_for(s: str) -> Dict[str, Dict[str, Any]]:
        is_m = (s == "m")
        out: Dict[str, Dict[str, Any]] = {
            "springhollows_boatlift_tender": {
                "head":   f"uri_{s}_boatlift_slate_wrap",
                "torso":  f"uri_{s}_springhollows_tunic",
                "gloves": f"uri_{s}_hawser_work_cuffs",
                "legs":   f"uri_{s}_karst_sluice_breeches",
                "feet":   f"uri_{s}_quay_counterweight_boots",
                "back":   f"uri_{s}_boatlift_hawser_pack",
            },
            "compass_hills_lodestone_delver": {
                "head":   f"uri_{s}_lodestone_bronze_helm",
                "torso":  f"uri_{s}_lodestone_delver_coat",
                "gloves": f"uri_{s}_nonferrous_delve_gloves",
                "legs":   f"uri_{s}_compass_canton_trews",
                "feet":   f"uri_{s}_bronze_cleat_delve_boots",
                "back":   f"uri_{s}_superconductor_core_pack",
            },
            "weeping_fort_sap_breaker": {
                "head":   f"uri_{s}_sap_breaker_respirator",
                "torso":  f"uri_{s}_sap_breaker_coat",
                "gloves": f"uri_{s}_dielectric_gauntlets",
                "legs":   f"uri_{s}_weeping_fort_leggings",
                "feet":   f"uri_{s}_sap_wader_boots",
                "back":   f"uri_{s}_varnish_condenser_pack",
                "hold":   {"R": "msh_upper_ria_short_sword"},
            },
            "pioneer_flux_technician": {
                "head":   f"uri_{s}_needle_collegium_cap",
                "torso":  f"uri_{s}_flux_collegium_robe",
                "gloves": f"uri_{s}_silk_insulator_gloves",
                "legs":   f"uri_{s}_pioneer_survey_sampot",
                "feet":   f"uri_{s}_pioneer_bronze_boots",
                "back":   f"uri_{s}_hydro_dynamo_spool_pack",
                "hold":   {"R": "msh_upper_ria_staff", "both": True},
            },
            "hongsa_stirrup_arbalester": {
                "head":   f"uri_{s}_arbalester_kettle_helm",
                "torso":  f"uri_{s}_hongsa_arbalester_coat",
                "gloves": f"uri_{s}_crossbow_spanning_gloves",
                "legs":   f"uri_{s}_arbalester_sampot_trews",
                "feet":   f"uri_{s}_stirrup_brace_boots",
                "back":   f"uri_{s}_porphyry_quarrel_quiver",
                "hold":   {"R": "msh_upper_ria_crossbow", "both": True},
            },
            "prang_crimson_lance_guard": {
                "head":   f"uri_{s}_prang_lance_galea",
                "torso":  f"uri_{s}_prang_lamellar_cuirass",
                "gloves": f"uri_{s}_lance_paktong_vambraces",
                "legs":   f"uri_{s}_prang_pteruges_kilt",
                "feet":   f"uri_{s}_dromos_paktong_greaves",
                "back":   f"uri_{s}_dromos_cloister_cape",
                "hold":   {"R": "msh_upper_ria_spear", "L": "msh_upper_ria_curved_shield"},
            },
            "silver_hongsa_buckler_duelist": {
                "head":   f"uri_{s}_hongsa_duelist_helm",
                "torso":  f"uri_{s}_hongsa_duelist_cuirass",
                "gloves": f"uri_{s}_duelist_winged_gauntlets",
                "legs":   f"uri_{s}_duelist_gossamer_sampot",
                "feet":   f"uri_{s}_duelist_silver_greaves",
                "back":   f"uri_{s}_hongsa_duelist_stole",
                "hold":   {"R": "msh_upper_ria_short_sword", "L": "msh_upper_ria_buckler_shield"},
            },
            "preah_khan_oval_champion": {
                "head":   f"uri_{s}_preah_khan_visored_helm",
                "torso":  f"uri_{s}_preah_khan_plate_armor",
                "gloves": f"uri_{s}_preah_khan_gauntlets",
                "legs":   f"uri_{s}_preah_khan_tasset_kilt",
                "feet":   f"uri_{s}_preah_khan_sabatons",
                "back":   f"uri_{s}_preah_khan_war_cloak",
                "hold":   {"R": "msh_upper_ria_khmer_sword", "L": "msh_upper_ria_oval_shield"},
            },
            "silver_swan_barge_captain": {
                "head":   f"uri_{s}_swan_captain_coronet",
                "torso":  f"uri_{s}_swan_barge_cuirass",
                "gloves": f"uri_{s}_swan_captain_cuffs",
                "legs":   f"uri_{s}_swan_captain_sampot",
                "feet":   f"uri_{s}_swan_captain_boots",
                "back":   f"uri_{s}_swan_pennant_pack",
                "hold":   {"R": "msh_upper_ria_khmer_sword", "L": "msh_upper_ria_scabbard"},
            },
            "akwala_liwayi_prang_archon": {
                "head":   f"uri_{s}_archon_prang_crown_helm",
                "torso":  f"uri_{s}_archon_porphyry_robe_armor",
                "gloves": f"uri_{s}_archon_lotus_gauntlets",
                "legs":   f"uri_{s}_archon_imperial_sampot",
                "feet":   f"uri_{s}_archon_prang_sabatons",
                "back":   f"uri_{s}_archon_hongsa_mantle",
                "hold":   {"R": "msh_upper_ria_staff", "both": True},
            },
        }
        if is_m:
            # Chaldean, Egyptian, Minoan & Thai-sage long beards (common across Upper Ria; null under sealed respirator/visor)
            out["compass_hills_lodestone_delver"]["beard"] = "beard_s1_09_woven_point"
            out["weeping_fort_sap_breaker"]["beard"] = None
            out["pioneer_flux_technician"]["beard"] = "beard_s5_10_grand_philosopher"
            out["hongsa_stirrup_arbalester"]["beard"] = "beard_s1_10_curled_spade"
            out["prang_crimson_lance_guard"]["beard"] = "beard_s1_03_chin_braid"
            out["silver_hongsa_buckler_duelist"]["beard"] = "beard_s8_06_long_tufted_chin_goatee"
            out["preah_khan_oval_champion"]["beard"] = None
            out["silver_swan_barge_captain"]["beard"] = "beard_s1_06_assyrian_tiers"
            out["akwala_liwayi_prang_archon"]["beard"] = "beard_s1_05_five_beaded"
        return out

    return {
        "id": "upper_ria",
        "aliases": ["eastern_ria", "liwa_toga", "springhollows"],
        "name": "Upper Ria · Eastern Hongsa Dynasty",
        "godot_native": True,
        "note": (
            "Eastern Dynasty of the Ria River (High-Ria Līwa-Tōga — CROOK-RIA-SCOPE.md §1.2, §3.2, §3.3, §4; kits/ria/): "
            "dark-skinned Rian lineage with brown-to-black hair and common long Chaldean/Egyptian/Minoan/Thai-sage beards; "
            "Ākwala-Līwayi capital arcology, Springhollows (Sikwīngi-Khālōyi) karst boat-lifts, non-ferrous Compass Hills "
            "85 mT Lodestone superconductor delvers, Society of the Needle (Pioneers) flux-technicians, Weeping Fort "
            "Sap-Breakers, and silver-white Hongsa Water-Swan Prang armies (10 symmetric M+F 1K PBR tiers equipping all 9 msh_upper_ria_* arms)."
        ),
        "scale": 1.0,
        "ancestry": {
            "african":   [0.35, 0.65],
            "asian":     [0.30, 0.55],
            "caucasian": [0.08, 0.25],
        },
        "skin": ["#7a4e34", "#653e28", "#4f2f1e", "#3b2215"],
        "hair": ["#110e0d", "#1b1512", "#281e18", "#38281e", "#4a3324"],
        "eyes": ["#24160e", "#362114", "#4a2e1a", "#3d3122"],
        "grey": 0.58,
        "beard": 0.85,
        "style_share": 1.0,
        "morph": {
            "muscle": [0.08, 0.64],
            "weight": [-0.18, 0.30],
            "cheek-bones-decr-incr": [0.14, 0.58],
            "eye-eyefold-angle-down-up": [0.06, 0.50],
        },
        "styles": {
            "male": [
                # Thai / Lanna / Khmer topknots & cropped mahadthai crown
                "hair_s5_01_high_scholar_topknot",
                "hair_s5_02_compact_martial_bun",
                "hair_meso_01_cropped_fringe_cap",
                "hair_s5_04_pinned_daoist_crown",
                # Egyptian stepped three-tier wig, braided locks & tucked jaw bob
                "hair_meso_04_stepped_three_tier_male",
                "hair_cm_07_full_dread_braid_curtain",
                "hair_ea_06_full_cornrow_braid_locks",
                "hair_meso_02_parted_jaw_bob",
                # Minoan Knossos fillet ringlets, corkscrew curls & temple braids
                "hair_s1_05_fillet_ringlets",
                "hair_s1_02_long_corkscrew",
                "hair_s1_08_half_up_crown_braids",
                "hair_s1_10_temple_braid_locks",
                # Chaldean / Babylonian shoulder curls & flared bell waves
                "hair_s1_01_curled_shoulder",
                "hair_s3_03_shoulder_bell_waves",
                "hair_s3_05_half_tied_curls",
            ],
            "female": [
                # Thai / Lanna / Khmer dok krathum & apsara coiled topknots
                "hair_f3_01_high_coiled_top_bun",
                "hair_f3_08_sleek_high_pillbox_bun",
                "hair_f5_10_woven_basket_chignon",
                "hair_f3_04_half_topknot_sleek_long",
                # Egyptian stepped three-tier wig, quad-braid cascades & fringe bob
                "hair_meso_06_stepped_three_tier_female",
                "hair_f5_05_quad_braid_flowing_waves",
                "hair_f5_03_crown_braid_temple_plaits",
                "hair_meso_10_stepped_fringe_shoulder_bob",
                # Minoan festooned ear coils, spiral tendrils & noble ringlets
                "hair_f2_10_festooned_ear_coils",
                "hair_f2_08_high_chignon_tendrils",
                "hair_f5_02_cascading_ringlet_mane",
                "hair_f2_09_braided_diadem_waves",
                # Chaldean / Babylonian sculpted barrel curls & cascading waves
                "hair_f4_01_voluminous_dark_waves",
                "hair_f5_01_sculpted_shoulder_curls",
                "hair_cf_08_multi_braid_low_rosette",
            ],
        },
        "tiers": UPPER_RIA_TIERS,
        "tier_labels": UPPER_RIA_TIER_LABELS,
        "outfits": {
            "male": _outfits_for("m"),
            "female": _outfits_for("f"),
        },
    }


def main() -> None:
    t0 = time.perf_counter()
    arms_manifest = json.loads((HERE / "out" / "lower_upper_ria_arms_manifest.json").read_text(encoding="utf-8"))
    expected_arms = {p["id"] for p in arms_manifest["props"] if p["id"].startswith("msh_upper_ria_")}
    assert len(expected_arms) == 9, f"Expected 9 msh_upper_ria_* arms, found {len(expected_arms)}"

    with upper_ria_scope():
        print("[upper_ria_native] Compiling 60 mpfb_male Upper Ria garments (10 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_upper_ria_for_sex("m")

        print("[upper_ria_native] Compiling 60 mpfb_female Upper Ria garments (10 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_upper_ria_for_sex("f")

    people_entry = _build_people_entry()
    tier_sum = round(sum(float(w) for _, w in people_entry["tiers"]), 6)
    assert abs(tier_sum - 1.0) < 1e-6, f"Tier shares sum to {tier_sum} != 1.000000!"
    assert len(male_items) == 60 and len(female_items) == 60, f"Expected 60M+60F, got {len(male_items)}M+{len(female_items)}F!"

    m_ids = {it["id"]: it["slot"] for it in male_items}
    f_ids = {it["id"]: it["slot"] for it in female_items}
    equipped_arms = set()
    for sex_key, id_map in (("male", m_ids), ("female", f_ids)):
        for tid, outf in people_entry["outfits"][sex_key].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                assert gid in id_map and id_map[gid] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
            for hk in ("R", "L"):
                if hk in outf.get("hold", {}):
                    pid = outf["hold"][hk]
                    assert pid in expected_arms, f"Unknown arm {pid} in {sex_key}.{tid}"
                    equipped_arms.add(pid)
    assert equipped_arms == expected_arms, f"Unmatched Upper Ria arms: {expected_arms - equipped_arms}"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
        manifest_stem="upper_ria",
    )


if __name__ == "__main__":
    main()
