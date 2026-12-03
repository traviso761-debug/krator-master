"""Godot-Native 1K PBR Wardrobe Kit for Lower Ria · Western Uktena Dynasty (`lower_ria`).

Builds the complete 100% Godot-native v2 `lower_ria` cultural wardrobe directly into `godot/data/characters/`:
  - 10 symmetric `mpfb_male` + `mpfb_female` tiers x 6 slots = `120` rigged 1K PBR + `UV2` beveled garments
    (`60` `lri_m_*` + `60` `lri_f_*` `.glb` + `.gshapes.bin`)
  - Arms-matched by eye & `hold` bindings to ALL **11 `msh_lower_ria_*` Meshy 1K PBR weapons, scabbard & shields**
  - Isolated v2 culture manifest (`godot/tools/godot_native_garments/out/lower_ria_manifest.json`)

Canonical Cultural Synthesis (`CROOK-RIA-SCOPE.md` §1.2, §2, §3.3, §4; `kits/ria/README.md`):
  - Western Dynasty (`Heartland` `796,176` + `+65 m` Ghost-Tsunami bluff port `Ria Sound` `626,140` +
    *Court of the Amber Seal* *Kūri-Āmpala* trans-national bond/bottomry cartel + *Arcflow* *Veche* bell-smiths):
  - Glossy Ishtar-cobalt & turquoise/emerald glazed enamel (`armor.lamellar.urushi`, `clearcoat: 0.88`),
    burnished repoussé gold (`metal.gold` / `metal.bronze`), 5-headed *Uktena* Horned River-Serpent &
    palm-lotus *Prasat* crests, and *Spider-Lake* shimmering silk (`cloth.silk.spider`, `cloth.silk.golden_cable`)
    pleated Khmer/Mississippian *sampot* / *chong kben* wraps, diagonal *sabai* sashes, and spherical
    *Prasat* helmets with seated low lotus/naga crowns (zero ogive spires).

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/lower_ria_native.py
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
from garments.types.headgear import head_landmarks_exact, crown_band, brim, crest, horn
from garments.types.accoutrements import blob, tube as _acc_tube, rosette
from garments.types import plate_forge as pf


CULTURE_ID = "lower_ria"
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
# 1. EYE-MATCHED LOWER RIA PALETTE (`lower_and_upper_ria_arsenal_verified.png` Panels 1–11)
# ===========================================================================================================
LRI_PALETTE_HEX: Dict[str, str] = {
    "lri_ishtar_cobalt":  "#163890",  # Royal Ishtar-cobalt glazed brick & shield enamel
    "lri_cobalt_deep":    "#0E2258",  # Deep lapis-indigo shadow glaze
    "lri_cobalt_silk":    "#1D46A8",  # Shimmering cobalt-dyed Spider-Lake silk
    "lri_glaze_turq":     "#198F92",  # Turquoise glazed cabochons & Uktena dorsal scales
    "lri_emerald_scale":  "#1C7A58",  # Celadon-emerald Uktena serpent scales & Phra-Prang tile
    "lri_repousse_gold":  "#E2B13B",  # Burnished repoussé gold Prasat shrines, Uktena crowns & lotus rims
    "lri_antique_gold":   "#B88422",  # Chased bronze-gold relief shadow
    "lri_golden_cable":   "#EAC662",  # Spider-Lake Golden-Cable brocade silk
    "lri_spider_ivory":   "#F0EAE0",  # Spider-Lake Cloud-Fleece / Gossamer cream-white silk
    "lri_saffron_silk":   "#DE9624",  # Ishtar saffron-ochre glazed & woven brocade
    "lri_lotus_coral":    "#C43D34",  # Rattanakosin lotus-coral silk tassel & lining accent
    "lri_travertine":     "#DCD4C4",  # Classical fluted travertine cotton/linen
    "lri_arch_nickel":    "#AEB6C0",  # Arcflow Veche Arch-nickel hoop & bell rim alloy
    "lri_veche_bronze":   "#B87D38",  # Cast Veche assembly bell-bronze
    "lri_amber_seal":     "#DF8218",  # Court of the Amber Seal (Kuri-Ampala) fossil-amber bulla gem
    "lri_cedar_bark":     "#5E3C26",  # Arcflow cedar frustum & Burmese teak wood
    "lri_teak_leather":   "#342218",  # Oiled dark water-buffalo & teak deck leather
    "lri_pigskin_soot":   "#252122",  # Kura fire-vault foundry pigskin
}

LRI_EXTRA_FABRICS: Dict[str, Tuple[float, Dict[str, Any]]] = {
    "ceramic.glaze":           (0.22, {"rough": 0.16, "metal": 0.00, "cc": (0.88, 0.08), "detail": -1, "bevel": 0.0068}),
    "ceramic.celadon.crackle": (0.22, {"rough": 0.18, "metal": 0.00, "cc": (0.84, 0.09), "detail": -1, "bevel": 0.0065}),
    "stone.nephrite":          (0.20, {"rough": 0.20, "metal": 0.00, "cc": (0.84, 0.09), "detail": -1, "bevel": 0.0062}),
    "stone.travertine":        (0.24, {"rough": 0.68, "metal": 0.00, "detail": 0, "bevel": 0.0060}),
    "metal.gold.sheet.beaten": (0.24, {"rough": 0.23, "metal": 0.96, "aniso": 0.38, "detail": 3, "bevel": 0.0068}),
}


# ===========================================================================================================
# 2. PROCEDURAL LOW-RIA (`Rīwa-Tōka`) HERALDIC & TEXTILE MOTIFS (Zero Cross-Cultural Glyph Borrowing!)
# ===========================================================================================================
def _render_lri_motif(style: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0) -> Optional[np.ndarray]:
    H, W = max(int(h), 1), max(int(w), 1)
    fg_a = np.asarray(fg, dtype=np.float64)
    bg_a = np.asarray(bg, dtype=np.float64)
    v, u = np.meshgrid(
        (np.arange(H, dtype=np.float64) + 0.5) / H,
        (np.arange(W, dtype=np.float64) + 0.5) / W,
        indexing="ij",
    )
    img = np.empty((H, W, 3), dtype=np.float64)
    turq = np.array(paint_mod.C.get("lri_glaze_turq", (0.03, 0.30, 0.32)), dtype=np.float64)

    if style == "lri_uktena_pentad":
        # 5-headed crowned Uktena Horned River-Serpent fan + undulating turquoise scale body + Prasat lotus borders
        img[:] = bg_a
        nx = max(2.0, round(3.0 * max(aspect, 0.5)))
        cu = ((u * nx) % 1.0) - 0.5
        # Sinuous serpent coil trunk + turquoise dorsal scale core
        coil_x = 0.14 * np.sin((v - 0.55) * 9.0)
        in_body = (v >= 0.34) & (v <= 0.88) & (np.abs(cu - coil_x) < 0.085)
        in_turq = (v >= 0.38) & (v <= 0.84) & (np.abs(cu - coil_x) < 0.042)
        img[in_body] = fg_a
        img[in_turq] = 0.55 * turq + 0.45 * fg_a
        # 5 radiating hooded Naga/Uktena heads across v in [0.12..0.44]
        for k_h, ang_h in enumerate((-0.46, -0.23, 0.0, 0.23, 0.46)):
            hx = ang_h * 0.62
            hy = 0.24 + 0.09 * (ang_h ** 2) * 2.4
            d_head = np.hypot((cu - hx) * 1.65, (v - hy) * 1.35)
            neck = (v >= hy) & (v <= 0.44) & (np.abs(cu - hx * (1.0 - 0.55 * (v - hy) / 0.24)) < 0.030)
            crown = (v >= hy - 0.10) & (v <= hy - 0.02) & (np.abs(cu - hx) < 0.026 * (1.0 - (hy - v) * 6.0))
            img[(d_head < 0.075) | neck | crown] = fg_a
            img[d_head < 0.032] = turq
        border = (v < 0.07) | (v > 0.93)
        img[border] = fg_a
        return img

    if style == "lri_ishtar_prasat":
        # Babylonian glazed-brick round-arch & stepped Rattanakosin Prasat spire + palm-lotus medallions
        img[:] = bg_a
        nx = max(3.0, round(5.0 * max(aspect, 0.5)))
        cu = ((u * nx) % 1.0) - 0.5
        # Stepped 3-tier Prasat tower + round Ishtar portal arch
        t1 = (v >= 0.56) & (v <= 0.84) & (np.abs(cu) < 0.28)
        t2 = (v >= 0.36) & (v < 0.56) & (np.abs(cu) < 0.19)
        t3 = (v >= 0.18) & (v < 0.36) & (np.abs(cu) < 0.10)
        spire = (v >= 0.07) & (v < 0.18) & (np.abs(cu) < 0.035)
        arch_hole = (v >= 0.62) & (np.hypot(cu * 1.4, (v - 0.78) * 1.2) < 0.14)
        lotus_cab = np.hypot((np.abs(cu) - 0.38) * 1.5, (v - 0.30) * 1.5) < 0.075
        img[(t1 | t2 | t3 | spire) & (~arch_hole)] = fg_a
        img[lotus_cab] = 0.65 * turq + 0.35 * fg_a
        img[(v < 0.06) | (v > 0.94)] = fg_a
        return img

    if style == "lri_chong_kben_ikat":
        # Khmer/Rattanakosin hol/mudmee stepped ikat diamond lattice with turquoise-gold lotus centers
        img[:] = bg_a
        nx = max(4.0, round(6.0 * max(aspect, 0.5)))
        ny = max(2.0, round(3.0 / max(aspect, 0.4)))
        kx = np.abs(((u * nx) % 1.0) - 0.5) * 2.0
        ky = np.abs(((v * ny) % 1.0) - 0.5) * 2.0
        md = kx + ky
        ikat_ring = (md >= 0.68) & (md <= 0.88)
        inner_star = (kx < 0.22) & (ky < 0.22)
        weft_feath = ((np.floor(v * H * 0.5).astype(int) % 2) == 0) & (md >= 0.62) & (md <= 0.94)
        img[ikat_ring | weft_feath] = fg_a
        img[inner_star] = 0.50 * fg_a + 0.50 * turq
        return img

    if style == "lri_amber_syllabary":
        # 64-sign Low-Ria (Riwa-Toka) Amber-Seal Syllabary frieze + circular Kuri-Ampala bulla stamps
        img[:] = bg_a
        nx = max(6.0, round(10.0 * max(aspect, 0.5)))
        gu = (u * nx) % 1.0
        cell_i = np.floor(u * nx).astype(int)
        is_seal = (cell_i % 4) == 0
        # Circular amber bulla seal every 4th cell; geometric syllabic strokes in intervening cells
        d_seal = np.hypot((gu - 0.5) * 1.3, (v - 0.5) * 1.3)
        seal_m = is_seal & (d_seal < 0.34) & ((d_seal > 0.22) | (d_seal < 0.13))
        bar_top = (~is_seal) & (v >= 0.24) & (v <= 0.34) & (gu >= 0.18) & (gu <= 0.82)
        stem = (~is_seal) & (v >= 0.24) & (v <= 0.76) & (np.abs(gu - (0.35 + 0.15 * (cell_i % 3))) < 0.08)
        hook = (~is_seal) & (v >= 0.62) & (v <= 0.74) & (gu >= 0.32) & (gu <= 0.76)
        rails = (v < 0.10) | (v > 0.90)
        img[bar_top | stem | hook | rails] = fg_a
        amber = np.array(paint_mod.C.get("lri_amber_seal", (0.72, 0.32, 0.02)), dtype=np.float64)
        img[seal_m] = 0.60 * amber + 0.40 * fg_a
        return img

    if style == "lri_veche_bell_fret":
        # Arcflow Veche Republic assembly bell silhouettes & riveted Arch-nickel hoop bands
        img[:] = bg_a
        nx = max(4.0, round(6.5 * max(aspect, 0.5)))
        cu = ((u * nx) % 1.0) - 0.5
        flare_w = 0.11 + 0.18 * np.clip((v - 0.25) / 0.52, 0.0, 1.0) ** 1.4
        bell = (v >= 0.24) & (v <= 0.76) & (np.abs(cu) <= flare_w)
        clapper = (v >= 0.74) & (v <= 0.86) & (np.hypot(cu * 1.6, (v - 0.80) * 1.6) < 0.08)
        rivet = (np.abs(cu) > 0.38) & ((np.abs(v - 0.20) < 0.05) | (np.abs(v - 0.80) < 0.05))
        img[bell | clapper | rivet | (v < 0.08) | (v > 0.92)] = fg_a
        return img

    return None


@contextmanager
def lower_ria_scope():
    register_palette(LRI_PALETTE_HEX)
    orig_motif = paint_mod.motif
    saved_fab = {k: paint_mod.FABRIC.get(k) for k in LRI_EXTRA_FABRICS}
    saved_spec = {k: _compiler.FABRIC_PBR_SPEC.get(k) for k in LRI_EXTRA_FABRICS}
    for k, (tile_m, spec_d) in LRI_EXTRA_FABRICS.items():
        paint_mod.FABRIC[k] = tile_m
        _compiler.FABRIC_PBR_SPEC[k] = spec_d

    def _wrapped_motif(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        res = _render_lri_motif(base, w, h, fg, bg, aspect=aspect)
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
# 3. ZERO-FAULT LAYER-AUDIT GEOMETRY & PBR HELPERS (`garments-and-armor.md`)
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
    """Pre-expand trunk armscyes BEFORE conforming collars, sabai sashes, gorgets, or belts."""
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
    """28-col tapered sleeves (`ease_end = 0.0078`) tucked cleanly inside cuffs/vambraces (`Gate 7`)."""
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


def _proud_lotus_collar(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.088, scallop: float = 0.14, clearance: float = 0.0098) -> Part:
    """Tiered Khmer/Prasat lotus collar (`role='band'`, clamped medial to acromion — zero `Idle` clavicle dive!)."""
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


def _proud_sabai_sash(name: str, paint: Any, host_parts: Any, width: float = 0.064, clearance: float = 0.0098) -> Part:
    """Diagonal Khmer/Ria *sabai* silk sash / baldric (`role='band'`, conformed proud over pre-expanded trunk)."""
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
    """Snap `|x| ~ x_off` pectoral/buckle medallion to host surface (`+4.2 mm` proud — zero female sternum float!)."""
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


def _chong_kben_sampot(
    gid: str,
    sampot_paint: Any,
    pleat_paint: Optional[Any] = None,
    with_tassets: bool = False,
    tasset_paint: Any = None,
    trim_paint: Any = None,
) -> List[Part]:
    """Pleated Khmer/Mississippian *sampot* / *chong kben* wrap-breeches (`ease_end=0.0078` ankle tuck + central pleat fold)."""
    pts = list(trousers(gid, sampot_paint, ease=0.013, ease_end=0.0078, cuff=core.ANKLE + 0.026, bag=0.010))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 3:
        Qp = pts[0].P.copy()
        Qp[0, :, 2] = np.maximum(Qp[0, :, 2], core.WAIST + 0.022)
        C_p = Qp.shape[1]
        angs = np.linspace(0.0, 2.0 * math.pi, C_p, endpoint=False)
        # Sculpted central anterior (-Y, ang ~ pi) *chong kben* gathered pleat fold
        front_fold = np.exp(-(((angs - math.pi) / 0.24) ** 2))
        pleat_rib = 0.5 + 0.5 * np.cos((angs - math.pi) * 22.0)
        for ri in range(1, Qp.shape[0]):
            v_r = ri / float(Qp.shape[0] - 1)
            c2 = spine_at(float(Qp[ri, :, 2].mean()))[:2]
            d_xy = Qp[ri, :, :2] - c2
            rad = np.linalg.norm(d_xy, axis=1)
            u_d = d_xy / np.maximum(rad[:, None], 1e-6)
            boost = (0.0048 + 0.0028 * pleat_rib) * front_fold * math.sin(math.pi * min(1.0, v_r * 1.15))
            Qp[ri, :, :2] = c2 + u_d * (rad + boost)[:, None]
        pts[0].P = Qp
    if with_tassets and tasset_paint is not None:
        pts.extend(pf.forged_tassets(gid, tasset_paint, trim_paint=trim_paint or tasset_paint, lames=3, ease=0.028))
    return pts


def _ria_cuff_wraps(gid: str, paint: Any, bangle_paint: Any = None, f0: float = 0.52, f1: float = 0.95) -> List[Part]:
    """28-col wrist cuffs (`+7.5 mm` proud over `0.0078` sleeves) + twin chased gold/bronze bangles."""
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
    """Articulated `full_gloves()` with 28-col sleeve-clearing forearm cuffs (`Gate 7`)."""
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


def _ria_boots(gid: str, sole_paint: Any, shaft_paint: Any, cuff_paint: Any = None, top: float = 0.36, lotus_toe_paint: Any = None) -> List[Part]:
    """Welt-safe (`z >= -0.001 m`, `ease_top = 0.0090`) Lower Ria boots + optional gilded lotus toe-scroll."""
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=0.0090, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], -0.0010)
    if lotus_toe_paint is not None:
        for s_tag, s_full in (("L", "Left"), ("R", "Right")):
            foot_pt = next((p for p in bt if getattr(p, "name", "").endswith(f"_foot_{s_tag}")), None)
            if foot_pt is not None:
                v_ft = foot_pt.P.reshape(-1, 3)
                p_tip = v_ft[int(np.argmin(v_ft[:, 1]))].copy()
                curl_pts = [
                    np.array([p_tip[0], p_tip[1] + 0.018, 0.049]),
                    np.array([p_tip[0], p_tip[1] + 0.006, 0.056]),
                    np.array([p_tip[0], p_tip[1] + 0.004, 0.066]),
                    np.array([p_tip[0], p_tip[1] + 0.013, 0.072]),
                ]
                curl = tube(f"{gid}_lotus_toe_{s_tag}", curl_pts, [0.010, 0.008, 0.006, 0.0035],
                            lotus_toe_paint, n=8, rigid_joint=s_full + "ToeBase")
                curl.role = "cuff"
                curl.side = s_tag
                bt.append(curl)
    return bt


def _spherical_cloth_cap(name: str, paint: Any, f_brow: float = 0.64, f_low: float = -0.08, ease: float = 0.0175, bulge: float = 0.012) -> Part:
    """Spherical cranium cloth cap/turban (`<= +19 mm` above skull crown — zero spire distortion)."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.10, 0.635)
    z_cap_max = float(core.CO[:, 2].max()) + 0.0195
    c_sph = a + (b - a) * 0.54
    h_top = first_hit(c_sph, up)
    r_top = (float(h_top) if (h_top is not None and 0.05 < h_top < 0.18) else 0.112) + 0.0185
    apex = c_sph + up * r_top
    apex[2] = min(float(apex[2]), z_cap_max)

    rows, n = 15, 40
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
        r_eq[j] = (float(he) if (he is not None and 0.045 < he < 0.155) else 0.096) + ease
        f0 = float(f_rim[j])
        h0 = first_hit(a + (b - a) * max(f0, 0.18), d)
        r0 = (float(h0) if (h0 is not None and 0.040 < h0 < 0.155) else (r_eq[j] - ease)) + ease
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
            lat_swell = float(bulge) * (math.sin(math.pi * min(1.0, max(0.0, (u - 0.10) / 0.78))) ** 0.90) * math.cos(max(0.0, phi))
            if phi < 0.04:
                z_cur = max(float(rim_pts[j, 2]), min(float(c_sph[2]) + 0.008, float(rim_pts[j, 2]) + (float(c_sph[2]) - float(rim_pts[j, 2])) * min(1.0, u / 0.45)))
                f_eqv = (z_cur - float(a[2])) / max(float(b[2] - a[2]), 0.16)
                hh = first_hit(a + (b - a) * max(f_eqv, 0.18), d)
                rr = (float(hh) if (hh is not None and 0.040 < hh < 0.155) else (r_eq[j] - ease)) + ease + lat_swell
                pt = np.array([float(c_sph[0]), float(c_sph[1]), z_cur]) + d * rr
            else:
                u_sph = d * math.cos(phi) + up * math.sin(phi)
                u_sph /= max(float(np.linalg.norm(u_sph)), 1e-9)
                hs = first_hit(c_sph, u_sph)
                rs_base = float(hs) if (hs is not None and 0.045 < hs < 0.165) else (r_eq[j] - ease)
                pt = c_sph + u_sph * (rs_base + ease) + d * lat_swell
            pt[2] = min(float(pt[2]), z_cap_max)
            Q[i, j] = pt
    Q[-1] = apex + (Q[-1] - apex) * 0.05
    Q[-1, :, 2] = np.minimum(Q[-1, :, 2], z_cap_max)
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")


def _seated_lotus_coronet(gid: str, bowl: Part, gold_paint: Any, gem_paint: Any = None, add_uktena_brow: bool = False) -> List[Part]:
    """Low seated *Prasat* lotus petal coronet & optional 5-headed *Uktena* brow fan (strictly low-profile, zero spire!)."""
    a, b, up, bk, left = head_frame()
    fwd = -bk
    rgt = -left
    c_mid = np.array([0.0, float(a[1] + b[1]) * 0.5, float(a[2] + b[2]) * 0.5], dtype=np.float64)

    # Low lotus-petal diadem band with scalloped upper rim
    diadem = crown_band(f"{gid}_lotus_diadem", gold_paint, f0=0.63, f1=0.76, ease=0.0235, flare=0.008, rows=5, n=42)
    Qd = diadem.P.copy()
    angs = np.linspace(0.0, 2.0 * math.pi, Qd.shape[1], endpoint=False)
    lotus_wave = 0.0095 * (np.abs(np.sin(angs * 7.0)) ** 1.3)
    Qd[-1, :, 2] += lotus_wave
    Qd[-2, :, 2] += 0.5 * lotus_wave
    diadem.P = Qd
    parts: List[Part] = [diadem]

    # Seated low lotus cushion ring around upper dome (sunk -2mm into bowl, rises <= 14mm — never a pointed bulb!)
    top_row = bowl.P[-4].copy()
    Q_lot = np.zeros((4, top_row.shape[0], 3), dtype=np.float64)
    for ri, (rad_sc, dz) in enumerate(((0.98, -0.002), (1.03, 0.004), (0.72, 0.011), (0.06, 0.014))):
        ctr_r = top_row.mean(axis=0)
        Q_lot[ri] = ctr_r + (top_row - ctr_r) * rad_sc + up * dz
    parts.append(Part(f"{gid}_lotus_cap", Q_lot, True, ["body"] * 4, gold_paint, rigid_joint="Head"))

    # Forehead turquoise/amber cabochon + optional 5-ray Uktena Naga brow plaque
    brow_ring = diadem.P[2]
    i_fr = int(np.argmax((brow_ring - c_mid) @ fwd))
    p_fr = brow_ring[i_fr].copy()
    p_fr[0] = 0.0  # Sagittal symmetry
    if gem_paint is not None:
        parts.append(rosette(f"{gid}_brow_gem", p_fr + fwd * 0.005, fwd, rgt, 0.016, gem_paint, n=14, thick=0.008, rigid_joint="Head"))
    if add_uktena_brow:
        for ang_u in (-0.42, -0.21, 0.0, 0.21, 0.42):
            dir_u = up * math.cos(ang_u) + rgt * math.sin(ang_u)
            p0 = p_fr + up * 0.006 + fwd * 0.003 + rgt * (ang_u * 0.022)
            p1 = p0 + dir_u * 0.024 + fwd * 0.005
            p2 = p1 + dir_u * 0.014 - fwd * 0.003
            parts.append(tube(f"{gid}_naga_ray_{int((ang_u+1)*100)}", [p0, p1, p2], [0.0055, 0.0070, 0.0028], gold_paint, n=7, rigid_joint="Head"))
    return parts


def _dorsal_pad(gid: str, pad_paint: Any, size: Tuple[float, float, float] = (0.19, 0.042, 0.23), z_center: Optional[float] = None) -> Tuple[List[Part], np.ndarray]:
    """Two-surface `_dorsal_pad` (`+12.0 mm` inner face, `+55.0 mm` outer face on `Spine2`) + flush `5x7` `closed=False` lashing mat."""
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
    """Pure dorsal silk cape (`0` rigid sub-parts, `rows 0..3` at `+16..22 mm`, monotonic posterior slope `Gate 5B`/`5D`)."""
    cp = cape(f"{gid}_cape", z_bot=z_bot, paint=paint, z_top=core.SHOULDER - 0.008, span=span, ease=0.018, flare=flare, rows=16, n=26)
    Qc = cp.P.copy()
    R_c = Qc.shape[0]
    y_prev_med = -1.0
    for ri in range(R_c):
        v = ri / float(R_c - 1)
        # Enforce clean scapular close-fit on rows 0..3 (+16..22mm) and monotonic posterior flare down to hem
        min_push = 0.004 + 0.056 * (v ** 1.35)
        Qc[ri, :, 1] += min_push
        row_med = float(np.median(Qc[ri, :, 1]))
        if y_prev_med > 0.0 and row_med < y_prev_med - 0.0015:
            Qc[ri, :, 1] += (y_prev_med - 0.0015 - row_med)
        y_prev_med = float(np.median(Qc[ri, :, 1]))
    cp.P = Qc
    return [cp]


def _lri_compile(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
) -> Dict[str, Any]:
    ent = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=_flat(parts),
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
# 4. TEN SYMMETRIC `lower_ria` TIERS x 6 SLOTS (`60M + 60F = 120` 1K PBR GARMENTS)
# ===========================================================================================================
def build_lower_ria_for_sex(sex_tag: str) -> List[Dict[str, Any]]:
    s = sex_tag
    items: List[Dict[str, Any]] = []

    # Shared canonical Lower Ria PBR paints
    p_cobalt_enamel = P("lri_ishtar_cobalt", 0.04, bands=[
        B("top", 0.0, 0.04, "lri_ishtar_prasat", "lri_repousse_gold", "lri_cobalt_deep"),
        B("bottom", 0.0, 0.05, "lri_ishtar_prasat", "lri_repousse_gold", "lri_cobalt_deep"),
    ], fabric="armor.lamellar.urushi")
    p_turq_enamel = P("lri_glaze_turq", 0.04, fabric="ceramic.glaze")
    p_gold_repousse = P("lri_repousse_gold", 0.05, bands=[
        B("bottom", 0.0, 0.04, "lri_ishtar_prasat", "lri_antique_gold", "lri_repousse_gold"),
    ], fabric="metal.gold")
    p_gold_plain = P("lri_repousse_gold", 0.04, fabric="metal.gold")
    p_bronze = P("lri_veche_bronze", 0.05, fabric="metal.bronze")
    p_arch_nickel = P("lri_arch_nickel", 0.04, fabric="metal.paktong.brushed")
    p_ivory_silk = P("lri_spider_ivory", 0.05, bands=[
        B("bottom", 0.0, 0.06, "lri_ishtar_prasat", "lri_repousse_gold", "lri_ishtar_cobalt"),
    ], fabric="cloth.silk.spider")
    p_cobalt_silk = P("lri_cobalt_silk", 0.05, bands=[
        B("bottom", 0.0, 0.06, "lri_chong_kben_ikat", "lri_repousse_gold", "lri_cobalt_deep"),
    ], fabric="cloth.silk.spider")
    p_golden_brocade = P("lri_golden_cable", 0.05, panels=[
        PN(0.0, 1.0, "lri_chong_kben_ikat", "lri_ishtar_cobalt", "lri_golden_cable"),
    ], fabric="cloth.silk.golden_cable")
    p_cobalt_ikat = P("lri_ishtar_cobalt", 0.05, panels=[
        PN(0.0, 1.0, "lri_chong_kben_ikat", "lri_repousse_gold", "lri_ishtar_cobalt"),
    ], fabric="cloth.silk.golden_cable")
    p_saffron_sabai = P("lri_saffron_silk", 0.05, bands=[
        B("bottom", 0.0, 0.04, "lri_ishtar_prasat", "lri_repousse_gold", "lri_ishtar_cobalt"),
    ], fabric="cloth.silk.shot")
    p_coral_sabai = P("lri_lotus_coral", 0.05, bands=[
        B("bottom", 0.0, 0.04, "lri_uktena_pentad", "lri_repousse_gold", "lri_lotus_coral"),
    ], fabric="cloth.silk.shot")
    p_amber_gem = P("lri_amber_seal", 0.03, fabric="beads.glass")
    p_nephrite = P("lri_emerald_scale", 0.04, fabric="stone.nephrite")
    p_teak_leather = P("lri_teak_leather", 0.06, fabric="leather.polished")
    p_cedar_canvas = P("lri_cedar_bark", 0.08, fabric="cloth.canvas.oiled")
    p_pigskin = P("lri_pigskin_soot", 0.07, fabric="leather.foundry.pigskin")

    # -------------------------------------------------------------------------------------------------------
    # TIER 1: `heartland_malqaf_citizen` — Heartland Malqaf Mansion & Glazed-Brick Souk Citizen (open-crown diadem -> shows hair!)
    # -------------------------------------------------------------------------------------------------------
    band1_lo = crown_band(f"lri_{s}_malqaf_base", p_cobalt_silk, 0.61, 0.75, ease=0.021, flare=0.005, rows=5, n=42)
    band1 = crown_band(f"lri_{s}_malqaf_band", p_golden_brocade, 0.64, 0.73, ease=0.024, flare=0.004, rows=4, n=42)
    a, b, up, bk, left = head_frame()
    fwd, rgt = -bk, -left
    p_b1 = band1.P[2, int(np.argmax((band1.P[2] - a) @ fwd))].copy()
    p_b1[0] = 0.0
    med1 = rosette(f"lri_{s}_malqaf_gem", p_b1 + fwd * 0.004, fwd, rgt, 0.015, p_turq_enamel, n=12, thick=0.007, rigid_joint="Head")
    items.append(_lri_compile(f"lri_{s}_malqaf_silk_diadem", "Heartland Open-Crown Cobalt-Silk & Turquoise Lotus Diadem", "head", [band1_lo, band1, med1], covers_hair=False))

    tr1 = torso_tube(f"lri_{s}_cit_trunk", core.TOP - 0.005, core.WAIST - 0.054, 0.019, p_ivory_silk, n=48, rows=20)
    slv1 = _ria_sleeves(f"lri_{s}_cit", p_ivory_silk, ease=0.015, f_end=0.82)
    _pre_expand_trunk_for_sleeves(tr1, slv1)
    col1 = stand_collar(f"lri_{s}_cit_col", p_cobalt_ikat, high=0.042)
    sab1 = _proud_sabai_sash(f"lri_{s}_cit_sabai", p_saffron_sabai, [tr1], width=0.068)
    blt1 = _proud_belt(f"lri_{s}_cit_belt", core.WAIST - 0.044, core.WAIST + 0.024, p_cobalt_ikat, [tr1, sab1], clearance=0.010)
    bkl1 = _centerline_medallion(f"lri_{s}_cit_buckle", core.WAIST - 0.010, 0.024, p_gold_plain, [tr1, blt1])
    items.append(_lri_compile(f"lri_{s}_heartland_sabai_tunic", "Heartland Spider-Silk Tunic & Saffron Sabai Sash", "torso", [tr1, slv1, col1, sab1, blt1, bkl1]))

    items.append(_lri_compile(f"lri_{s}_lotus_silk_bangles", "Heartland Cobalt-Silk Wraps & Chased Gold Lotus Bangles", "gloves", _ria_cuff_wraps(f"lri_{s}_cit_cuff", p_cobalt_silk, bangle_paint=p_gold_plain)))
    items.append(_lri_compile(f"lri_{s}_heartland_chong_kben", "Heartland Cobalt & Gold-Ikat Pleated Chong Kben", "legs", _chong_kben_sampot(f"lri_{s}_cit_legs", p_cobalt_ikat), legged=True))
    items.append(_lri_compile(f"lri_{s}_travertine_court_boots", "Heartland Teak-Leather & Cobalt-Cuffed Promenade Boots", "feet", _ria_boots(f"lri_{s}_cit_ft", p_teak_leather, p_teak_leather, cuff_paint=p_cobalt_silk, top=0.32)))
    items.append(_lri_compile(f"lri_{s}_sala_nam_silk_shawl", "Heartland Sala-Nam Spider-Silk Dorsal Shawl", "back", _monotone_silk_cape(f"lri_{s}_cit_shawl", p_ivory_silk, z_bot=core.WAIST - 0.08, span=0.44, flare=0.065)))

    # -------------------------------------------------------------------------------------------------------
    # TIER 2: `ria_sound_bluff_pilot` — Ria Sound (+65m) Ghost-Tsunami Bluff Pilot (Daab + Curved Shield)
    # -------------------------------------------------------------------------------------------------------
    p_oiled_cobalt = P("lri_cobalt_deep", 0.06, bands=[
        B("bottom", 0.0, 0.05, "lri_ishtar_prasat", "lri_glaze_turq", "lri_ishtar_cobalt"),
    ], fabric="cloth.oilskin.tarred_seams")
    cap2 = pf.forged_galea(f"lri_{s}_pilot_helm", p_bronze, p_cobalt_enamel, cheek_guards=False, neck_guard=True, brow_peak=True, brow_f=0.64)
    # Add Santa Cristina nephrite float-chime ear medallions on brow rib
    rib2 = cap2[1].P[2]
    for sgn, tg in ((-1.0, "L"), (1.0, "R")):
        pi = int(np.argmax((rib2 - a) @ (rgt * sgn)))
        chm = rosette(f"lri_{s}_chime_{tg}", rib2[pi] + rgt * (sgn * 0.005), rgt * sgn, fwd, 0.014, p_nephrite, n=12, thick=0.006, rigid_joint="Head")
        _tag_pbr(chm, metallic=0.0, roughness=0.20, clearcoat=(0.84, 0.09), disable_auto_band_metal=True)
        cap2.append(chm)
    items.append(_lri_compile(f"lri_{s}_bluff_tsunami_cap", "Ria Sound Prou-Torre Bronze Pilot Cap & Nephrite Chime-Seals", "head", cap2, covers_hair=True))

    tr2 = torso_tube(f"lri_{s}_pil_trunk", core.TOP - 0.005, core.WAIST - 0.055, 0.022, p_oiled_cobalt, n=48, rows=20)
    slv2 = _ria_sleeves(f"lri_{s}_pil", p_oiled_cobalt, ease=0.016, f_end=0.84)
    _pre_expand_trunk_for_sleeves(tr2, slv2)
    gor2 = _proud_lotus_collar(f"lri_{s}_pil_gorget", 0.108, p_turq_enamel, [tr2], drop=0.082, scallop=0.10)
    bal2 = _proud_sabai_sash(f"lri_{s}_pil_baldric", p_teak_leather, [tr2, gor2], width=0.054)
    blt2 = _proud_belt(f"lri_{s}_pil_belt", core.WAIST - 0.044, core.WAIST + 0.024, p_bronze, [tr2, bal2], clearance=0.010)
    med2 = _centerline_medallion(f"lri_{s}_pil_med", core.CHEST + 0.015, 0.026, p_gold_plain, [tr2, gor2, bal2])
    items.append(_lri_compile(f"lri_{s}_sound_pilot_coat", "Ria Sound Salt-Waxed Cobalt Bluff-Pilot Coat & Hoist Harness", "torso", [tr2, slv2, gor2, bal2, blt2, med2]))

    items.append(_lri_compile(f"lri_{s}_ferrata_grip_gloves", "Ria Sound Via-Ferrata Oiled-Hide & Bronze Gauntlets", "gloves", _ria_sealed_gloves(f"lri_{s}_pil_glv", p_bronze, p_teak_leather)))
    items.append(_lri_compile(f"lri_{s}_sound_wave_breeches", "Ria Sound Salt-Proofed Cobalt & Turquoise Sampot Breeches", "legs", _chong_kben_sampot(f"lri_{s}_pil_legs", p_oiled_cobalt), legged=True))
    items.append(_lri_compile(f"lri_{s}_bluff_hoist_boots", "Ria Sound Cleated Cliff-Hoist Deck Boots", "feet", _ria_boots(f"lri_{s}_pil_ft", p_teak_leather, p_oiled_cobalt, cuff_paint=p_bronze, top=0.38)))

    pad2, pm2 = _dorsal_pad(f"lri_{s}_pil_bk", p_teak_leather, size=(0.19, 0.042, 0.22))
    box2, cb2 = _dorsal_box(f"lri_{s}_pil_case", pm2, 0.01, 0.0, 0.17, 0.20, 0.075, p_oiled_cobalt)
    # Coiled via-ferrata rope ring + bronze tsunami warning horn
    rope_pts = [cb2 + np.array([0.055 * math.cos(an), 0.042, 0.055 * math.sin(an)]) for an in np.linspace(0.0, 2.0 * math.pi, 15)]
    rope2 = tube(f"lri_{s}_pil_rope", rope_pts, 0.013, p_cedar_canvas, n=8, rigid_joint="Spine2")
    horn2 = tube(f"lri_{s}_pil_horn", [
        pm2 + np.array([-0.085, 0.032, -0.09]),
        pm2 + np.array([-0.095, 0.048, 0.00]),
        pm2 + np.array([-0.075, 0.056, 0.09]),
    ], [0.010, 0.018, 0.030], p_gold_plain, n=10, rigid_joint="Spine2")
    items.append(_lri_compile(f"lri_{s}_tsunami_horn_pack", "Ria Sound Via-Ferrata Line & Bronze Ghost-Tsunami Horn Pack", "back", _lock_dorsal(pad2 + [box2, rope2, horn2])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 3: `arcflow_veche_bell_smith` — Arcflow Veche Republic Bell-Assembly Master Smith (open-crown headband -> shows hair!)
    # -------------------------------------------------------------------------------------------------------
    p_veche_felt = P("lri_cobalt_deep", 0.07, bands=[
        B("bottom", 0.0, 0.06, "lri_veche_bell_fret", "lri_veche_bronze", "lri_cobalt_deep"),
    ], fabric="cloth.felt.boiled")
    cap3 = crown_band(f"lri_{s}_veche_wrap", p_veche_felt, 0.61, 0.76, ease=0.021, flare=0.005, rows=5, n=42)
    hoop3 = crown_band(f"lri_{s}_veche_hoop", p_arch_nickel, 0.64, 0.72, ease=0.024, flare=0.003, rows=4, n=42)
    p_b3 = hoop3.P[2, int(np.argmax((hoop3.P[2] - a) @ fwd))].copy()
    p_b3[0] = 0.0
    bell_b3 = rosette(f"lri_{s}_veche_badge", p_b3 + fwd * 0.004, fwd, rgt, 0.016, p_bronze, n=12, thick=0.008, rigid_joint="Head")
    items.append(_lri_compile(f"lri_{s}_veche_nickel_cap", "Arcflow Veche Open-Crown Arch-Nickel & Felt Smith Headband", "head", [cap3, hoop3, bell_b3], covers_hair=False))

    tr3 = torso_tube(f"lri_{s}_sm_trunk", core.TOP - 0.005, core.WAIST - 0.056, 0.021, p_pigskin, n=48, rows=20)
    slv3 = _ria_sleeves(f"lri_{s}_sm", p_cedar_canvas, ease=0.015, f_end=0.80)
    _pre_expand_trunk_for_sleeves(tr3, slv3)
    col3 = _proud_lotus_collar(f"lri_{s}_sm_yoke", 0.112, p_arch_nickel, [tr3], drop=0.080, scallop=0.04)
    bal3 = _proud_sabai_sash(f"lri_{s}_sm_strap", p_bronze, [tr3, col3], width=0.050)
    blt3 = _proud_belt(f"lri_{s}_sm_belt", core.WAIST - 0.046, core.WAIST + 0.026, p_arch_nickel, [tr3, bal3], clearance=0.010)
    med3 = _centerline_medallion(f"lri_{s}_sm_tally", core.WAIST - 0.010, 0.026, p_bronze, [tr3, blt3])
    items.append(_lri_compile(f"lri_{s}_kura_foundry_jerkin", "Arcflow Kura-Vault Pigskin & Arch-Nickel Hooped Smith Jerkin", "torso", [tr3, slv3, col3, bal3, blt3, med3]))

    items.append(_lri_compile(f"lri_{s}_bell_caster_gauntlets", "Arcflow Foundry Pigskin & Arch-Nickel Bell-Caster Gauntlets", "gloves", _ria_sealed_gloves(f"lri_{s}_sm_glv", p_arch_nickel, p_pigskin, f0=0.40)))
    items.append(_lri_compile(f"lri_{s}_millbridge_work_trews", "Arcflow Covered Mill-Bridge Cedar-Canvas Work Trews", "legs", _chong_kben_sampot(f"lri_{s}_sm_legs", p_cedar_canvas), legged=True))
    items.append(_lri_compile(f"lri_{s}_foundry_hob_boots", "Arcflow Arch-Nickel Rim Foundry Pigskin Boots", "feet", _ria_boots(f"lri_{s}_sm_ft", p_pigskin, p_pigskin, cuff_paint=p_arch_nickel, top=0.38)))

    pad3, pm3 = _dorsal_pad(f"lri_{s}_sm_bk", p_pigskin, size=(0.20, 0.042, 0.23))
    yoke_bar = tube(f"lri_{s}_sm_yokebar", [pm3 + np.array([-0.10, 0.032, 0.09]), pm3 + np.array([0.10, 0.032, 0.09])], 0.014, p_cedar_canvas, n=8, rigid_joint="Spine2")
    crate3, _ = _dorsal_box(f"lri_{s}_sm_kura_box", pm3, -0.02, 0.0, 0.16, 0.16, 0.068, p_arch_nickel)
    bells3 = []
    for sgn, tg in ((-1.0, "L"), (1.0, "R")):
        bx = sgn * 0.065
        bells3.append(tube(f"lri_{s}_vbell_{tg}", [
            pm3 + np.array([bx, 0.055, 0.085]),
            pm3 + np.array([bx, 0.055, 0.025]),
            pm3 + np.array([bx, 0.055, -0.045]),
        ], [0.012, 0.024, 0.036], p_bronze, n=12, rigid_joint="Spine2"))
    items.append(_lri_compile(f"lri_{s}_veche_bell_yoke_pack", "Arcflow Cedar Yoke & Twin Cast-Bronze Veche Assembly Bells", "back", _lock_dorsal(pad3 + [crate3, yoke_bar] + bells3)))

    # -------------------------------------------------------------------------------------------------------
    # TIER 4: `amber_seal_bank_syndic` — Court of the Amber Seal Syndic (open-crown lotus coronet -> shows hair!)
    # -------------------------------------------------------------------------------------------------------
    p_syndic_robe = P("lri_ishtar_cobalt", 0.04, bands=[
        B("top", 0.0, 0.05, "lri_amber_syllabary", "lri_repousse_gold", "lri_cobalt_deep"),
        B("bottom", 0.0, 0.08, "lri_amber_syllabary", "lri_repousse_gold", "lri_cobalt_deep"),
    ], panels=[
        PN(0.0, 1.0, "lri_chong_kben_ikat", "lri_golden_cable", "lri_ishtar_cobalt"),
    ], fabric="cloth.silk.golden_cable")
    cor4_base = crown_band(f"lri_{s}_syn_fillet", p_golden_brocade, 0.61, 0.76, ease=0.021, flare=0.006, rows=5, n=42)
    cor4_gold = crown_band(f"lri_{s}_syn_diadem", p_gold_repousse, 0.64, 0.78, ease=0.024, flare=0.009, rows=5, n=42)
    Qd4 = cor4_gold.P.copy()
    angs4 = np.linspace(0.0, 2.0 * math.pi, Qd4.shape[1], endpoint=False)
    Qd4[-1, :, 2] += 0.010 * (np.abs(np.sin(angs4 * 7.0)) ** 1.3)
    cor4_gold.P = Qd4
    p_b4 = cor4_gold.P[2, int(np.argmax((cor4_gold.P[2] - a) @ fwd))].copy()
    p_b4[0] = 0.0
    gem4 = rosette(f"lri_{s}_syn_gem", p_b4 + fwd * 0.005, fwd, rgt, 0.017, p_amber_gem, n=14, thick=0.008, rigid_joint="Head")
    items.append(_lri_compile(f"lri_{s}_amber_seal_mitre_cap", "Court of the Amber Seal Open-Crown Lotus Coronet & Amber Cabochon", "head", [cor4_base, cor4_gold, gem4], covers_hair=False))

    tr4 = torso_tube(f"lri_{s}_syn_trunk", core.TOP - 0.004, core.WAIST - 0.056, 0.021, p_syndic_robe, n=50, rows=22)
    slv4 = _ria_sleeves(f"lri_{s}_syn", p_syndic_robe, ease=0.016, f_end=0.84)
    _pre_expand_trunk_for_sleeves(tr4, slv4)
    col4 = stand_collar(f"lri_{s}_syn_col", p_gold_repousse, high=0.046)
    shw4 = _proud_lotus_collar(f"lri_{s}_syn_shawl", 0.118, p_golden_brocade, [tr4], drop=0.092, scallop=0.16)
    sab4 = _proud_sabai_sash(f"lri_{s}_syn_sash", p_saffron_sabai, [tr4, shw4], width=0.064)
    blt4 = _proud_belt(f"lri_{s}_syn_belt", core.WAIST - 0.044, core.WAIST + 0.026, p_gold_repousse, [tr4, sab4], clearance=0.010)
    bulla4 = _centerline_medallion(f"lri_{s}_syn_bulla", core.CHEST + 0.010, 0.028, p_amber_gem, [tr4, shw4, sab4])
    items.append(_lri_compile(f"lri_{s}_amber_seal_syndic_robe", "Kuri-Ampala Cobalt & Golden-Cable Syndic Coat & Amber Bulla", "torso", [tr4, slv4, col4, shw4, sab4, blt4, bulla4]))

    items.append(_lri_compile(f"lri_{s}_amber_ring_cuffs", "Amber-Seal Golden-Cable Silk Cuffs & Signet Bangles", "gloves", _ria_cuff_wraps(f"lri_{s}_syn_cuff", p_golden_brocade, bangle_paint=p_gold_repousse)))
    items.append(_lri_compile(f"lri_{s}_syndic_brocade_sampot", "Amber-Seal Golden-Cable & Cobalt Silk Patrician Sampot", "legs", _chong_kben_sampot(f"lri_{s}_syn_legs", p_golden_brocade), legged=True))
    items.append(_lri_compile(f"lri_{s}_syndic_gilt_shoes", "Amber-Seal Cobalt-Glazed & Gilded Lotus-Toe Court Boots", "feet", _ria_boots(f"lri_{s}_syn_ft", p_teak_leather, p_cobalt_enamel, cuff_paint=p_gold_repousse, top=0.34, lotus_toe_paint=p_gold_plain)))

    pad4, pm4 = _dorsal_pad(f"lri_{s}_syn_bk", p_teak_leather, size=(0.19, 0.042, 0.22))
    chest4, cc4 = _dorsal_box(f"lri_{s}_syn_ledger", pm4, 0.0, 0.0, 0.18, 0.22, 0.072, p_cobalt_enamel)
    band4_t = tube(f"lri_{s}_syn_band_t", [cc4 + np.array([-0.092, 0.0, 0.06]), cc4 + np.array([0.092, 0.0, 0.06])], 0.008, p_gold_plain, n=8, rigid_joint="Spine2")
    band4_b = tube(f"lri_{s}_syn_band_b", [cc4 + np.array([-0.092, 0.0, -0.06]), cc4 + np.array([0.092, 0.0, -0.06])], 0.008, p_gold_plain, n=8, rigid_joint="Spine2")
    seal4 = rosette(f"lri_{s}_syn_backseal", cc4 + np.array([0.0, 0.040, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.028, p_amber_gem, n=16, thick=0.010, rigid_joint="Spine2")
    items.append(_lri_compile(f"lri_{s}_bottomry_ledger_case", "Court of the Amber Seal Sovereign Bond & Bottomry Ledger Chest", "back", _lock_dorsal(pad4 + [chest4, band4_t, band4_b, seal4])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 5: `uktena_naga_river_archer` — Uktena Naga-Bow River Marine (open-crown Naga brow-guard -> shows hair!)
    # -------------------------------------------------------------------------------------------------------
    circ5_c = crown_band(f"lri_{s}_arch_circ", p_cobalt_enamel, 0.62, 0.76, ease=0.022, flare=0.006, rows=5, n=42)
    circ5_g = crown_band(f"lri_{s}_arch_rim", p_gold_repousse, 0.65, 0.73, ease=0.025, flare=0.004, rows=4, n=42)
    p_b5 = circ5_g.P[2, int(np.argmax((circ5_g.P[2] - a) @ fwd))].copy()
    p_b5[0] = 0.0
    naga5 = rosette(f"lri_{s}_arch_naga_gem", p_b5 + fwd * 0.005, fwd, rgt, 0.016, p_turq_enamel, n=14, thick=0.008, rigid_joint="Head")
    items.append(_lri_compile(f"lri_{s}_naga_archer_casque", "Lower Ria Open-Crown Cobalt-Enamel & Gold Naga Archer Circlet", "head", [circ5_c, circ5_g, naga5], covers_hair=False))

    cui5, ov_fn5 = pf.forged_cuirass(f"lri_{s}_arch_cui", p_cobalt_enamel, trim_paint=p_gold_repousse, style="lamellar", ease=0.022)
    slv5 = _ria_sleeves(f"lri_{s}_arch", p_cobalt_silk, ease=0.015, f_end=0.84)
    _pre_expand_trunk_for_sleeves(cui5, slv5)
    ov5 = ov_fn5(cui5) if callable(ov_fn5) else []
    gor5 = pf.forged_gorget(f"lri_{s}_arch_gor", p_gold_repousse, p_turq_enamel, [cui5], width=0.112, drop=0.082)
    sab5 = _proud_sabai_sash(f"lri_{s}_arch_sabai", p_turq_enamel, [cui5, gor5], width=0.056)
    blt5 = _proud_belt(f"lri_{s}_arch_belt", core.WAIST - 0.044, core.WAIST + 0.024, p_gold_repousse, [cui5, sab5], clearance=0.010)
    items.append(_lri_compile(f"lri_{s}_river_archer_brigandine", "Lower Ria Cobalt-Urushi Scale Brigandine & Turquoise Sabai", "torso", [cui5, slv5, ov5, gor5, sab5, blt5]))

    vam5 = pf.forged_vambraces(f"lri_{s}_arch_vam", p_cobalt_enamel, trim_paint=p_gold_repousse, couter=False)
    glv5 = _ria_sealed_gloves(f"lri_{s}_arch_glv", p_gold_repousse, p_teak_leather, f0=0.68)
    items.append(_lri_compile(f"lri_{s}_naga_bowman_bracers", "Lower Ria Cobalt-Enamel Bow-Wrist Vambraces & Thumb-Ring Gloves", "gloves", vam5 + glv5))

    items.append(_lri_compile(f"lri_{s}_archer_sampot_kilts", "Lower Ria Turquoise & Cobalt-Silk Skirmisher Chong Kben", "legs", _chong_kben_sampot(f"lri_{s}_arch_legs", p_cobalt_silk), legged=True))
    items.append(_lri_compile(f"lri_{s}_barge_deck_greaves", "Lower Ria Bronze-Trimmed River-Barge Archer Boots", "feet", _ria_boots(f"lri_{s}_arch_ft", p_teak_leather, p_cobalt_enamel, cuff_paint=p_gold_repousse, top=0.40)))

    pad5, pm5 = _dorsal_pad(f"lri_{s}_arch_bk", p_teak_leather, size=(0.18, 0.040, 0.24))
    quiv5 = tube(f"lri_{s}_arch_quiver", [
        pm5 + np.array([-0.04, 0.040, -0.11]),
        pm5 + np.array([0.01, 0.044, 0.02]),
        pm5 + np.array([0.06, 0.048, 0.14]),
    ], [0.036, 0.042, 0.046], p_cobalt_enamel, n=14, rigid_joint="Spine2")
    qrim5 = tube(f"lri_{s}_arch_qrim", [
        pm5 + np.array([0.052, 0.048, 0.12]),
        pm5 + np.array([0.065, 0.048, 0.15]),
    ], 0.049, p_gold_repousse, n=14, rigid_joint="Spine2")
    shafts5 = []
    for k_a, dx_a in enumerate((-0.018, 0.0, 0.018)):
        shafts5.append(tube(f"lri_{s}_arrow_{k_a}", [
            pm5 + np.array([0.055 + dx_a, 0.048, 0.13]),
            pm5 + np.array([0.095 + dx_a, 0.052, 0.25]),
        ], [0.0045, 0.0065], p_saffron_sabai if k_a == 1 else p_coral_sabai, n=6, rigid_joint="Spine2"))
    items.append(_lri_compile(f"lri_{s}_uktena_quiver_pack", "Lower Ria Cobalt-Enamel & Gold-Filigree River Quiver", "back", _lock_dorsal(pad5 + [quiv5, qrim5] + shafts5)))

    # -------------------------------------------------------------------------------------------------------
    # TIER 6: `naga_collar_spear_levy` — Naga-Collar River Spear Levy (Spear + Oval Shield)
    # -------------------------------------------------------------------------------------------------------
    helm6 = pf.forged_galea(f"lri_{s}_levy_helm", p_bronze, p_cobalt_enamel, cheek_guards=True, neck_guard=True, brow_peak=False, brim_w=0.048, brow_f=0.63)
    items.append(_lri_compile(f"lri_{s}_levy_kettle_galea", "Lower Ria Bronze & Cobalt-Glazed Kettle-Galea", "head", helm6, covers_hair=True))

    p_levy_gamb = P("lri_travertine", 0.07, bands=[
        B("bottom", 0.0, 0.07, "lri_ishtar_prasat", "lri_ishtar_cobalt", "lri_saffron_silk"),
    ], fabric="cloth.quilted")
    tr6 = torso_tube(f"lri_{s}_levy_trunk", core.TOP - 0.005, core.WAIST - 0.054, 0.022, p_levy_gamb, n=48, rows=20)
    slv6 = _ria_sleeves(f"lri_{s}_levy", p_levy_gamb, ease=0.016, f_end=0.84)
    _pre_expand_trunk_for_sleeves(tr6, slv6)
    gor6 = pf.forged_gorget(f"lri_{s}_levy_gor", p_cobalt_enamel, p_bronze, [tr6], width=0.114, drop=0.086)
    blt6 = _proud_belt(f"lri_{s}_levy_belt", core.WAIST - 0.042, core.WAIST + 0.032, p_cobalt_enamel, [tr6], clearance=0.010)
    med6 = _centerline_medallion(f"lri_{s}_levy_boss", core.CHEST + 0.012, 0.028, p_bronze, [tr6, gor6])
    items.append(_lri_compile(f"lri_{s}_levy_lamellar_tunic", "Lower Ria Quilted Travertine Tunic & Cobalt-Bronze Naga Gorget", "torso", [tr6, slv6, gor6, blt6, med6]))

    vam6 = pf.forged_vambraces(f"lri_{s}_levy_vam", p_bronze, trim_paint=p_cobalt_enamel, couter=False)
    glv6 = _ria_sealed_gloves(f"lri_{s}_levy_glv", p_bronze, p_teak_leather, f0=0.66)
    items.append(_lri_compile(f"lri_{s}_levy_bronze_vambraces", "Lower Ria Forged Bronze Forearm Vambraces & Spear-Gloves", "gloves", vam6 + glv6))

    items.append(_lri_compile(f"lri_{s}_levy_pteruges_sampot", "Lower Ria Cobalt & Saffron Pteruges War-Sampot", "legs", pf.forged_pteruges_skirt(f"lri_{s}_levy_legs", p_cobalt_silk, p_levy_gamb, metal_trim_paint=p_bronze, n_straps=16, with_tassets=False), legged=True))
    items.append(_lri_compile(f"lri_{s}_levy_march_greaves", "Lower Ria Bronze Shin-Strapped Levy Marching Boots", "feet", _ria_boots(f"lri_{s}_levy_ft", p_teak_leather, p_teak_leather, cuff_paint=p_bronze, top=0.42)))

    pad6, pm6 = _dorsal_pad(f"lri_{s}_levy_bk", p_teak_leather, size=(0.19, 0.042, 0.22))
    pack6, cp6 = _dorsal_box(f"lri_{s}_levy_pack", pm6, -0.01, 0.0, 0.18, 0.18, 0.072, p_cedar_canvas)
    roll6 = tube(f"lri_{s}_levy_roll", [pm6 + np.array([-0.10, 0.038, 0.10]), pm6 + np.array([0.10, 0.038, 0.10])], 0.030, p_cobalt_silk, n=12, rigid_joint="Spine2")
    cant6 = rosette(f"lri_{s}_levy_canteen", cp6 + np.array([0.05, 0.042, -0.02]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.038, p_turq_enamel, n=14, thick=0.022, rigid_joint="Spine2")
    items.append(_lri_compile(f"lri_{s}_levy_ration_pack", "Lower Ria River-Levy Bedroll & Glazed Ceramic Canteen Pack", "back", _lock_dorsal(pad6 + [pack6, roll6, cant6])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 7: `krabi_buckler_barge_marine` — Palace-Barge Krabi & Buckler Marine (Krabi + Buckler)
    # -------------------------------------------------------------------------------------------------------
    helm7 = pf.forged_galea(f"lri_{s}_mar_helm", p_cobalt_enamel, p_gold_repousse, crest_paint=p_turq_enamel, cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    items.append(_lri_compile(f"lri_{s}_marine_uktena_helm", "Lower Ria Cobalt & Turquoise-Crested Barge Marine Helm", "head", helm7, covers_hair=True))

    cui7, ov_fn7 = pf.forged_cuirass(f"lri_{s}_mar_cui", p_cobalt_enamel, trim_paint=p_gold_repousse, style="lamellar", ease=0.023)
    slv7 = _ria_sleeves(f"lri_{s}_mar", p_cobalt_silk, ease=0.015, f_end=0.84)
    _pre_expand_trunk_for_sleeves(cui7, slv7)
    ov7 = ov_fn7(cui7) if callable(ov_fn7) else []
    gor7 = pf.forged_gorget(f"lri_{s}_mar_gor", p_gold_repousse, p_cobalt_enamel, [cui7], width=0.114, drop=0.086)
    pld7 = pf.forged_pauldrons(f"lri_{s}_mar_pld", p_gold_repousse, trim_paint=p_cobalt_enamel, lames=3, haute_piece=False, ease=0.024)
    sab7 = _proud_sabai_sash(f"lri_{s}_mar_sabai", p_coral_sabai, [cui7, gor7], width=0.060)
    blt7 = _proud_belt(f"lri_{s}_mar_belt", core.WAIST - 0.044, core.WAIST + 0.026, p_gold_repousse, [cui7, sab7], clearance=0.010)
    items.append(_lri_compile(f"lri_{s}_barge_marine_cuirass", "Lower Ria Cobalt-Enamel Lamellar Cuirass & Coral-Silk Sabai", "torso", [cui7, slv7, ov7, gor7, pld7, sab7, blt7]))

    items.append(_lri_compile(f"lri_{s}_krabi_duelist_gauntlets", "Lower Ria Cobalt & Gold Winged-Couter Krabi Duelist Gauntlets", "gloves", pf.forged_plate_gauntlets(f"lri_{s}_mar_glv", p_cobalt_enamel, p_gold_repousse, finger_paint=p_teak_leather, couter=True)))
    items.append(_lri_compile(f"lri_{s}_marine_tasset_sampot", "Lower Ria Turquoise-Ikat Chong Kben & Cobalt-Gold Tassets", "legs", _chong_kben_sampot(f"lri_{s}_mar_legs", p_cobalt_ikat, with_tassets=True, tasset_paint=p_cobalt_enamel, trim_paint=p_gold_repousse), legged=True))
    items.append(_lri_compile(f"lri_{s}_marine_shin_ocreae", "Lower Ria Bronze & Cobalt-Enamel Barge Marine Shin Ocreae", "feet", pf.forged_greaves_and_sabatons(f"lri_{s}_mar_ft", p_cobalt_enamel, trim_paint=p_gold_repousse, boot_leather_paint=p_teak_leather, poleyn=False, sabatons=False)))
    items.append(_lri_compile(f"lri_{s}_marine_boarding_cape", "Lower Ria Cobalt & Saffron-Brocade Barge Marine Mantle", "back", _monotone_silk_cape(f"lri_{s}_mar_cape", p_cobalt_silk, z_bot=core.WAIST - 0.04, span=0.46, flare=0.070)))

    # -------------------------------------------------------------------------------------------------------
    # TIER 8: `daab_round_prasat_guard` — Heartland Prasat Sword-Guard (Daab + Round Shield)
    # -------------------------------------------------------------------------------------------------------
    helm8 = pf.forged_galea(f"lri_{s}_prg_helm", p_gold_repousse, p_cobalt_enamel, cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    cor8 = _seated_lotus_coronet(f"lri_{s}_prg_cor", helm8[0], p_gold_repousse, gem_paint=p_turq_enamel, add_uktena_brow=True)
    items.append(_lri_compile(f"lri_{s}_prasat_guard_galea", "Heartland Gilded Prasat & Uktena-Lotus Guard Helm", "head", helm8 + cor8, covers_hair=True))

    cui8, ov_fn8 = pf.forged_cuirass(f"lri_{s}_prg_cui", p_cobalt_enamel, trim_paint=p_gold_repousse, style="musculata", ease=0.023)
    slv8 = _ria_sleeves(f"lri_{s}_prg", p_golden_brocade, ease=0.015, f_end=0.84)
    _pre_expand_trunk_for_sleeves(cui8, slv8)
    ov8 = ov_fn8(cui8) if callable(ov_fn8) else []
    gor8 = pf.forged_gorget(f"lri_{s}_prg_gor", p_gold_repousse, p_turq_enamel, [cui8], width=0.118, drop=0.090)
    pld8 = pf.forged_pauldrons(f"lri_{s}_prg_pld", p_cobalt_enamel, trim_paint=p_gold_repousse, lames=4, haute_piece=True, ease=0.024)
    blt8 = _proud_belt(f"lri_{s}_prg_belt", core.WAIST - 0.044, core.WAIST + 0.028, p_gold_repousse, [cui8], clearance=0.010)
    med8 = _centerline_medallion(f"lri_{s}_prg_uktena", core.CHEST + 0.012, 0.032, p_gold_repousse, [cui8, gor8])
    items.append(_lri_compile(f"lri_{s}_prasat_musculata_cuirass", "Heartland Cobalt-Enamel & Repoussé-Gold Prasat Cuirass", "torso", [cui8, slv8, ov8, gor8, pld8, blt8, med8]))

    items.append(_lri_compile(f"lri_{s}_prasat_plate_gauntlets", "Heartland Repoussé-Gold & Cobalt-Enamel Plate Gauntlets", "gloves", pf.forged_plate_gauntlets(f"lri_{s}_prg_glv", p_gold_repousse, p_cobalt_enamel, finger_paint=p_gold_plain, couter=True)))
    items.append(_lri_compile(f"lri_{s}_prasat_pteruges_tassets", "Heartland Cobalt-Brocade Pteruges & Gold-Rimmed Tassets", "legs", pf.forged_pteruges_skirt(f"lri_{s}_prg_legs", p_cobalt_ikat, p_golden_brocade, metal_trim_paint=p_gold_repousse, n_straps=18, with_tassets=True, tasset_paint=p_cobalt_enamel), legged=True))
    items.append(_lri_compile(f"lri_{s}_prasat_gilt_greaves", "Heartland Gilded Winged-Poleyn Greaves & Sabatons", "feet", pf.forged_greaves_and_sabatons(f"lri_{s}_prg_ft", p_gold_repousse, trim_paint=p_cobalt_enamel, boot_leather_paint=p_teak_leather, poleyn=True, sabatons=True)))
    items.append(_lri_compile(f"lri_{s}_prasat_uktena_cape", "Heartland Cobalt & Golden-Lotus Prasat Guard Cloak", "back", _monotone_silk_cape(f"lri_{s}_prg_cape", p_cobalt_ikat, z_bot=core.CROTCH - 0.05, span=0.50, flare=0.080)))

    # -------------------------------------------------------------------------------------------------------
    # TIER 9: `ishtar_tower_shield_warden` — Strategion Tower-Shield Warden (Krabi + Tower Shield)
    # -------------------------------------------------------------------------------------------------------
    helm9 = pf.forged_galea(
        f"lri_{s}_ish_helm", p_cobalt_enamel, p_gold_repousse,
        visor_style="praetorian_mask", visor_paint=p_gold_repousse,
        cheek_guards=False, neck_guard=True, brow_peak=False, brow_f=0.63,
    )
    items.append(_lri_compile(f"lri_{s}_ishtar_visored_helm", "Strategion Ishtar-Cobalt & Gilded Mask Phalanx Helm", "head", helm9, covers_hair=True, covers_face=True))

    cui9, ov_fn9 = pf.forged_cuirass(f"lri_{s}_ish_cui", p_cobalt_enamel, trim_paint=p_gold_repousse, style="segmentata", ease=0.024)
    slv9 = _ria_sleeves(f"lri_{s}_ish", p_cobalt_silk, ease=0.015, f_end=0.84)
    _pre_expand_trunk_for_sleeves(cui9, slv9)
    ov9 = ov_fn9(cui9) if callable(ov_fn9) else []
    gor9 = pf.forged_gorget(f"lri_{s}_ish_gor", p_gold_repousse, p_cobalt_enamel, [cui9], width=0.118, drop=0.092)
    pld9 = pf.forged_pauldrons(f"lri_{s}_ish_pld", p_cobalt_enamel, trim_paint=p_gold_repousse, lames=5, haute_piece=True, besagew=True, ease=0.025)
    blt9 = _proud_belt(f"lri_{s}_ish_belt", core.WAIST - 0.046, core.WAIST + 0.030, p_gold_repousse, [cui9], clearance=0.010)
    items.append(_lri_compile(f"lri_{s}_ishtar_segmentata_armor", "Strategion Ishtar-Cobalt Glazed Segmentata & Passguard Pauldrons", "torso", [cui9, slv9, ov9, gor9, pld9, blt9]))

    items.append(_lri_compile(f"lri_{s}_ishtar_heavy_manica", "Strategion Cobalt & Repoussé-Gold Heavy Phalanx Gauntlets", "gloves", pf.forged_plate_gauntlets(f"lri_{s}_ish_glv", p_cobalt_enamel, p_gold_repousse, finger_paint=p_gold_plain, couter=True, f0=0.38)))
    items.append(_lri_compile(f"lri_{s}_ishtar_armored_faulds", "Strategion Glazed-Cobalt Pteruges & Heavy Gold-Rimmed Tassets", "legs", pf.forged_pteruges_skirt(f"lri_{s}_ish_legs", p_cobalt_enamel, p_cobalt_silk, metal_trim_paint=p_gold_repousse, n_straps=16, with_tassets=True, tasset_paint=p_gold_repousse), legged=True))
    items.append(_lri_compile(f"lri_{s}_ishtar_siege_sabatons", "Strategion Ishtar-Cobalt & Gold Heavy Siege Greaves & Sabatons", "feet", pf.forged_greaves_and_sabatons(f"lri_{s}_ish_ft", p_cobalt_enamel, trim_paint=p_gold_repousse, boot_leather_paint=p_teak_leather, poleyn=True, sabatons=True)))

    pad9, pm9 = _dorsal_pad(f"lri_{s}_ish_bk", p_cobalt_enamel, size=(0.20, 0.044, 0.24))
    mnt9, _ = _dorsal_box(f"lri_{s}_ish_socket", pm9, 0.0, 0.0, 0.16, 0.18, 0.064, p_gold_repousse)
    stds9 = []
    for sgn, tg in ((-1.0, "L"), (1.0, "R")):
        sx = sgn * 0.068
        stds9.append(tube(f"lri_{s}_ish_pole_{tg}", [
            pm9 + np.array([sx, 0.042, -0.06]),
            pm9 + np.array([sx * 1.15, 0.056, 0.28]),
        ], [0.009, 0.007], p_gold_plain, n=8, rigid_joint="Spine2"))
        stds9.append(rosette(f"lri_{s}_ish_finial_{tg}", pm9 + np.array([sx * 1.15, 0.058, 0.30]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.026, p_turq_enamel, n=14, thick=0.010, rigid_joint="Spine2"))
    items.append(_lri_compile(f"lri_{s}_ishtar_banner_pack", "Strategion Twin Gilded Bussabok Lotus Dorsal Standards", "back", _lock_dorsal(pad9 + [mnt9] + stds9)))

    # -------------------------------------------------------------------------------------------------------
    # TIER 10: `royal_ngao_palace_champion` — Royal Prasat Ngao Elephant-Glaive Champion (2H Ngao Polearm)
    # -------------------------------------------------------------------------------------------------------
    p_royal_gold = P("lri_repousse_gold", 0.04, bands=[
        B("bottom", 0.0, 0.06, "lri_uktena_pentad", "lri_ishtar_cobalt", "lri_repousse_gold"),
    ], fabric="metal.gold.sheet.beaten")
    helm10 = pf.forged_galea(f"lri_{s}_roy_helm", p_royal_gold, p_cobalt_enamel, crest_paint=p_royal_gold, cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    cor10 = _seated_lotus_coronet(f"lri_{s}_roy_cor", helm10[0], p_royal_gold, gem_paint=p_turq_enamel, add_uktena_brow=True)
    items.append(_lri_compile(f"lri_{s}_royal_uktena_crown_helm", "Royal Prasat Burnished-Gold & Five-Headed Uktena Crown-Helm", "head", helm10 + cor10, covers_hair=True))

    cui10, ov_fn10 = pf.forged_cuirass(f"lri_{s}_roy_cui", p_royal_gold, trim_paint=p_cobalt_enamel, style="talia_plate", plackart=True, ease=0.024)
    slv10 = _ria_sleeves(f"lri_{s}_roy", p_cobalt_ikat, ease=0.015, f_end=0.84)
    _pre_expand_trunk_for_sleeves(cui10, slv10)
    ov10 = ov_fn10(cui10) if callable(ov_fn10) else []
    gor10 = pf.forged_gorget(f"lri_{s}_roy_gor", p_cobalt_enamel, p_royal_gold, [cui10] + ov10, width=0.120, drop=0.092)
    pld10 = pf.forged_pauldrons(f"lri_{s}_roy_pld", p_royal_gold, trim_paint=p_cobalt_enamel, lames=4, haute_piece=True, besagew=True, ease=0.025)
    sab10 = _proud_sabai_sash(f"lri_{s}_roy_sabai", p_coral_sabai, [cui10, gor10] + ov10, width=0.064, clearance=0.011)
    blt10 = _proud_belt(f"lri_{s}_roy_belt", core.WAIST - 0.044, core.WAIST + 0.028, p_cobalt_enamel, [cui10, sab10] + ov10, clearance=0.011)
    med10 = _centerline_medallion(f"lri_{s}_roy_gem", core.CHEST + 0.014, 0.032, p_turq_enamel, [cui10, gor10, sab10] + ov10)
    items.append(_lri_compile(f"lri_{s}_royal_ngao_cuirass", "Royal Prasat Repoussé-Gold & Ishtar-Cobalt Ngao Champion Cuirass", "torso", [cui10, slv10, ov10, gor10, pld10, sab10, blt10, med10]))

    items.append(_lri_compile(f"lri_{s}_royal_uktena_gauntlets", "Royal Prasat Repoussé-Gold & Turquoise-Inlaid Gauntlets", "gloves", pf.forged_plate_gauntlets(f"lri_{s}_roy_glv", p_royal_gold, p_cobalt_enamel, finger_paint=p_gold_plain, couter=True)))
    items.append(_lri_compile(f"lri_{s}_royal_golden_sampot_tassets", "Royal Golden-Cable Silk War-Sampot & Repoussé-Gold Tassets", "legs", pf.forged_pteruges_skirt(f"lri_{s}_roy_legs", p_golden_brocade, p_cobalt_ikat, metal_trim_paint=p_royal_gold, n_straps=18, with_tassets=True, tasset_paint=p_royal_gold), legged=True))
    items.append(_lri_compile(f"lri_{s}_royal_uktena_sabatons", "Royal Prasat Repoussé-Gold & Ishtar-Cobalt Winged Sabatons", "feet", pf.forged_greaves_and_sabatons(f"lri_{s}_roy_ft", p_royal_gold, trim_paint=p_cobalt_enamel, boot_leather_paint=p_teak_leather, poleyn=True, sabatons=True)))

    p_royal_mantle = P("lri_ishtar_cobalt", 0.04, bands=[
        B("bottom", 0.0, 0.12, "lri_uktena_pentad", "lri_repousse_gold", "lri_cobalt_deep"),
    ], panels=[
        PN(0.15, 0.85, "lri_ishtar_prasat", "lri_repousse_gold", "lri_ishtar_cobalt"),
    ], fabric="cloth.silk.golden_cable")
    items.append(_lri_compile(f"lri_{s}_royal_prasat_mantle", "Royal Prasat Five-Headed Uktena & Golden-Cable Palace Mantle", "back", _monotone_silk_cape(f"lri_{s}_roy_mantle", p_royal_mantle, z_bot=core.CROTCH - 0.08, span=0.52, flare=0.085)))

    return items


# ===========================================================================================================
# 5. CANONICAL `lower_ria` PEOPLE ENTRY (`sum(tiers) == 1.000000`, ALL 11 `msh_lower_ria_*` EQUIPPED!)
# ===========================================================================================================
LOWER_RIA_TIERS: List[List[Any]] = [
    ["heartland_malqaf_citizen",   0.18],
    ["ria_sound_bluff_pilot",      0.12],
    ["arcflow_veche_bell_smith",   0.11],
    ["amber_seal_bank_syndic",     0.09],
    ["uktena_naga_river_archer",   0.11],
    ["naga_collar_spear_levy",     0.12],
    ["krabi_buckler_barge_marine", 0.09],
    ["daab_round_prasat_guard",    0.08],
    ["ishtar_tower_shield_warden", 0.06],
    ["royal_ngao_palace_champion", 0.04],
]

LOWER_RIA_TIER_LABELS: Dict[str, str] = {
    "heartland_malqaf_citizen":   "Heartland Malqaf Mansion & Glazed-Souk Citizen",
    "ria_sound_bluff_pilot":      "Ria Sound (+65m) Prou-Torre Bluff Pilot & Tsunami Warden",
    "arcflow_veche_bell_smith":   "Arcflow Veche Republic Bell-Assembly & Kura-Vault Smith",
    "amber_seal_bank_syndic":     "Court of the Amber Seal (Kūri-Āmpala) Bond & Bottomry Syndic",
    "uktena_naga_river_archer":   "Lower Ria Uktena Naga-Bow Palace-Barge Archer",
    "naga_collar_spear_levy":     "Lower Ria Naga-Collar Riverine Spear & Oval-Shield Levy",
    "krabi_buckler_barge_marine": "Lower Ria Lotus-Krabi & Uktena-Buckler Barge Marine",
    "daab_round_prasat_guard":    "Heartland Prasat Gilded-Daab & Round-Shield Guard",
    "ishtar_tower_shield_warden": "Strategion Ishtar-Cobalt Tower-Shield Phalanx Warden",
    "royal_ngao_palace_champion": "Royal Prasat Ngao Elephant-Glaive Palace Champion",
}


def _build_people_entry() -> Dict[str, Any]:
    def _outfits_for(s: str) -> Dict[str, Dict[str, Any]]:
        is_m = (s == "m")
        out: Dict[str, Dict[str, Any]] = {
            "heartland_malqaf_citizen": {
                "head":   f"lri_{s}_malqaf_silk_diadem",
                "torso":  f"lri_{s}_heartland_sabai_tunic",
                "gloves": f"lri_{s}_lotus_silk_bangles",
                "legs":   f"lri_{s}_heartland_chong_kben",
                "feet":   f"lri_{s}_travertine_court_boots",
                "back":   f"lri_{s}_sala_nam_silk_shawl",
            },
            "ria_sound_bluff_pilot": {
                "head":   f"lri_{s}_bluff_tsunami_cap",
                "torso":  f"lri_{s}_sound_pilot_coat",
                "gloves": f"lri_{s}_ferrata_grip_gloves",
                "legs":   f"lri_{s}_sound_wave_breeches",
                "feet":   f"lri_{s}_bluff_hoist_boots",
                "back":   f"lri_{s}_tsunami_horn_pack",
                "hold":   {"R": "msh_lower_ria_daab", "L": "msh_lower_ria_curved_shield"},
            },
            "arcflow_veche_bell_smith": {
                "head":   f"lri_{s}_veche_nickel_cap",
                "torso":  f"lri_{s}_kura_foundry_jerkin",
                "gloves": f"lri_{s}_bell_caster_gauntlets",
                "legs":   f"lri_{s}_millbridge_work_trews",
                "feet":   f"lri_{s}_foundry_hob_boots",
                "back":   f"lri_{s}_veche_bell_yoke_pack",
            },
            "amber_seal_bank_syndic": {
                "head":   f"lri_{s}_amber_seal_mitre_cap",
                "torso":  f"lri_{s}_amber_seal_syndic_robe",
                "gloves": f"lri_{s}_amber_ring_cuffs",
                "legs":   f"lri_{s}_syndic_brocade_sampot",
                "feet":   f"lri_{s}_syndic_gilt_shoes",
                "back":   f"lri_{s}_bottomry_ledger_case",
                "hold":   {"R": "msh_lower_ria_daab", "L": "msh_lower_ria_daab_scabbard"},
            },
            "uktena_naga_river_archer": {
                "head":   f"lri_{s}_naga_archer_casque",
                "torso":  f"lri_{s}_river_archer_brigandine",
                "gloves": f"lri_{s}_naga_bowman_bracers",
                "legs":   f"lri_{s}_archer_sampot_kilts",
                "feet":   f"lri_{s}_barge_deck_greaves",
                "back":   f"lri_{s}_uktena_quiver_pack",
                "hold":   {"L": "msh_lower_ria_bow"},
            },
            "naga_collar_spear_levy": {
                "head":   f"lri_{s}_levy_kettle_galea",
                "torso":  f"lri_{s}_levy_lamellar_tunic",
                "gloves": f"lri_{s}_levy_bronze_vambraces",
                "legs":   f"lri_{s}_levy_pteruges_sampot",
                "feet":   f"lri_{s}_levy_march_greaves",
                "back":   f"lri_{s}_levy_ration_pack",
                "hold":   {"R": "msh_lower_ria_spear", "L": "msh_lower_ria_oval_shield"},
            },
            "krabi_buckler_barge_marine": {
                "head":   f"lri_{s}_marine_uktena_helm",
                "torso":  f"lri_{s}_barge_marine_cuirass",
                "gloves": f"lri_{s}_krabi_duelist_gauntlets",
                "legs":   f"lri_{s}_marine_tasset_sampot",
                "feet":   f"lri_{s}_marine_shin_ocreae",
                "back":   f"lri_{s}_marine_boarding_cape",
                "hold":   {"R": "msh_lower_ria_krabi", "L": "msh_lower_ria_buckler_shield"},
            },
            "daab_round_prasat_guard": {
                "head":   f"lri_{s}_prasat_guard_galea",
                "torso":  f"lri_{s}_prasat_musculata_cuirass",
                "gloves": f"lri_{s}_prasat_plate_gauntlets",
                "legs":   f"lri_{s}_prasat_pteruges_tassets",
                "feet":   f"lri_{s}_prasat_gilt_greaves",
                "back":   f"lri_{s}_prasat_uktena_cape",
                "hold":   {"R": "msh_lower_ria_daab", "L": "msh_lower_ria_round_shield"},
            },
            "ishtar_tower_shield_warden": {
                "head":   f"lri_{s}_ishtar_visored_helm",
                "torso":  f"lri_{s}_ishtar_segmentata_armor",
                "gloves": f"lri_{s}_ishtar_heavy_manica",
                "legs":   f"lri_{s}_ishtar_armored_faulds",
                "feet":   f"lri_{s}_ishtar_siege_sabatons",
                "back":   f"lri_{s}_ishtar_banner_pack",
                "hold":   {"R": "msh_lower_ria_krabi", "L": "msh_lower_ria_tower_shield"},
            },
            "royal_ngao_palace_champion": {
                "head":   f"lri_{s}_royal_uktena_crown_helm",
                "torso":  f"lri_{s}_royal_ngao_cuirass",
                "gloves": f"lri_{s}_royal_uktena_gauntlets",
                "legs":   f"lri_{s}_royal_golden_sampot_tassets",
                "feet":   f"lri_{s}_royal_uktena_sabatons",
                "back":   f"lri_{s}_royal_prasat_mantle",
                "hold":   {"R": "msh_lower_ria_ngao_polearm", "both": True},
            },
        }
        if is_m:
            # Chaldean, Babylonian, Egyptian-braided & Minoan flowing long beards (common across Lower Ria; null under enclosed visor)
            out["heartland_malqaf_citizen"]["beard"] = "beard_s1_07_babylonian_curls"
            out["ria_sound_bluff_pilot"]["beard"] = "beard_s1_08_wavy_cascade"
            out["arcflow_veche_bell_smith"]["beard"] = "beard_s1_04_forked_braids"
            out["amber_seal_bank_syndic"]["beard"] = "beard_s1_06_assyrian_tiers"
            out["naga_collar_spear_levy"]["beard"] = "beard_s4_08_long_patriarch"
            out["krabi_buckler_barge_marine"]["beard"] = "beard_s1_03_chin_braid"
            out["daab_round_prasat_guard"]["beard"] = "beard_s1_05_five_beaded"
            out["ishtar_tower_shield_warden"]["beard"] = None
            out["royal_ngao_palace_champion"]["beard"] = "beard_s1_01_twin_braids"
        return out

    return {
        "id": "lower_ria",
        "aliases": ["western_ria", "riwa_toka", "heartland_ria"],
        "name": "Lower Ria · Western Uktena Dynasty",
        "godot_native": True,
        "note": (
            "Western Dynasty of the Ria River (Low-Ria Rīwa-Tōka — CROOK-RIA-SCOPE.md §1.2, §2, §3.3, §4; kits/ria/): "
            "dark-skinned Rian lineage with brown-to-red hair and common long Chaldean/Egyptian/Minoan/Thai-sage beards; "
            "Heartland capital arcology, +65m Ghost-Tsunami bluff port Ria Sound, Court of the Amber Seal (Kūri-Āmpala) "
            "bond/bottomry syndics, Arcflow Veche bell-smiths, and 5-headed Uktena River-Serpent Prasat armies "
            "(10 symmetric M+F 1K PBR tiers equipping all 11 msh_lower_ria_* arms)."
        ),
        "scale": 1.0,
        "ancestry": {
            "african":   [0.35, 0.65],
            "asian":     [0.30, 0.55],
            "caucasian": [0.08, 0.25],
        },
        "skin": ["#7d5035", "#684029", "#52311f", "#3d2316"],
        "hair": ["#4a2c1b", "#5c3119", "#6e3318", "#843619", "#9a3b1c", "#782816"],
        "eyes": ["#2b1a10", "#3d2516", "#54331c", "#683c1e"],
        "grey": 0.58,
        "beard": 0.85,
        "style_share": 1.0,
        "morph": {
            "muscle": [0.08, 0.64],
            "weight": [-0.18, 0.32],
            "cheek-bones-decr-incr": [0.12, 0.55],
            "eye-eyefold-angle-down-up": [0.05, 0.48],
        },
        "styles": {
            "male": [
                # Thai / Khmer topknots & mahadthai cropped crown
                "hair_s5_02_compact_martial_bun",
                "hair_s5_01_high_scholar_topknot",
                "hair_meso_01_cropped_fringe_cap",
                "hair_s3_08_high_topknot_half_down",
                # Egyptian stepped echelon wig, braided locks & court bob
                "hair_meso_04_stepped_three_tier_male",
                "hair_cm_07_full_dread_braid_curtain",
                "hair_ea_06_full_cornrow_braid_locks",
                "hair_meso_02_parted_jaw_bob",
                # Minoan fillet ringlets, corkscrew curls & temple braids
                "hair_s1_05_fillet_ringlets",
                "hair_s1_02_long_corkscrew",
                "hair_s1_08_half_up_crown_braids",
                "hair_s1_10_temple_braid_locks",
                # Chaldean / Babylonian shoulder ringlets & flared waves
                "hair_s1_01_curled_shoulder",
                "hair_s3_03_shoulder_bell_waves",
                "hair_s3_05_half_tied_curls",
            ],
            "female": [
                # Thai / Khmer dok krathum & apsara coiled top buns
                "hair_f3_01_high_coiled_top_bun",
                "hair_f3_08_sleek_high_pillbox_bun",
                "hair_f5_10_woven_basket_chignon",
                "hair_f3_04_half_topknot_sleek_long",
                # Egyptian stepped three-tier wig, quad-braid cascades & fringe bob
                "hair_meso_06_stepped_three_tier_female",
                "hair_f5_05_quad_braid_flowing_waves",
                "hair_f5_03_crown_braid_temple_plaits",
                "hair_meso_10_stepped_fringe_shoulder_bob",
                # Minoan Knossos ear coils, spiral tendrils & cascading ringlets
                "hair_f2_10_festooned_ear_coils",
                "hair_f2_08_high_chignon_tendrils",
                "hair_f5_02_cascading_ringlet_mane",
                "hair_f2_09_braided_diadem_waves",
                # Chaldean / Babylonian barrel curls & voluminous waves
                "hair_f4_01_voluminous_dark_waves",
                "hair_f5_01_sculpted_shoulder_curls",
                "hair_cf_08_multi_braid_low_rosette",
            ],
        },
        "tiers": LOWER_RIA_TIERS,
        "tier_labels": LOWER_RIA_TIER_LABELS,
        "outfits": {
            "male": _outfits_for("m"),
            "female": _outfits_for("f"),
        },
    }


def main() -> None:
    t0 = time.perf_counter()
    arms_manifest = json.loads((HERE / "out" / "lower_upper_ria_arms_manifest.json").read_text(encoding="utf-8"))
    expected_arms = {p["id"] for p in arms_manifest["props"] if p["id"].startswith("msh_lower_ria_")}
    assert len(expected_arms) == 11, f"Expected 11 msh_lower_ria_* arms, found {len(expected_arms)}"

    with lower_ria_scope():
        print("[lower_ria_native] Compiling 60 mpfb_male Lower Ria garments (10 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_lower_ria_for_sex("m")

        print("[lower_ria_native] Compiling 60 mpfb_female Lower Ria garments (10 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_lower_ria_for_sex("f")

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
    assert equipped_arms == expected_arms, f"Unmatched Lower Ria arms: {expected_arms - equipped_arms}"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
        manifest_stem="lower_ria",
    )


if __name__ == "__main__":
    main()
