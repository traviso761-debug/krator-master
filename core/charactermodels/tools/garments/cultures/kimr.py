"""The Kimr Wardrobe Kit (`kimr` — Ancestral Pueblo / Hopi-Zuni × Neolithic Welsh Megafauna Herders).

Builds 8 canon-organic Kimr tiers across both `mpfb_male` (`kimr_m_*`) and `mpfb_female` (`kimr_f_*`)
bodies:

1. `keeper`        — Canyon Megafauna Herder & Counter (M: tally-strap & breechclout; F: one-shoulder manta dress)
2. `first_keeper`  — Tawn Geid Hall of Heroes Vigil (strict ascetic taboo: undyed white yucca only, unmasked, zero turquoise)
3. `teller`        — Telyn Oral Bard & Genealogist (turquoise/spondylus mosaic diadem, wild-turkey feather capelet)
4. `hero_dwsgr`    — Hero Dancer (M: two-horn Hirw case-mask + prayer sticks; F: stepped tablita crown + carried Hirw mask)
5. `hero_hemr`     — Sloth-Claw Heavy Canyon Warden (ochre-soot case-mask, sloth pelt, trophy scapula, bone-claw gauntlets)
6. `clown`         — Sacred Mudhead / Klown (kaolin-ochre horned mudhead mask, soot-kaolin ring stripes, gourd bundle)
7. `bogi`          — Ogre Discipline Enforcer (toothed juniper-snout case-mask, crow-feather mantle, coiled burden-basket)
8. `hawrog`        — Crisis War-Leader / Awrog (megafauna skull war-helm, osteoderm & spondylus panoply, bone war-standard)

Canon Material Law:
- ZERO metal, ZERO coal, ZERO domestic sheep, ZERO Celtic knotwork.
- Exclusively stone/obsidian, megafauna bone/scapula, glyptodont osteoderms, coiled reed basketry,
  yucca cordage, mountain-goat wool, wild-turkey/crow feathers, kaolin/ochre/madder/soot pigments,
  and turquoise + black jet + spiny-oyster shell mosaic.

Run standalone to compile all `.glb` + `.morph.bin` pieces and emit `kimr_manifest.json`:
    python tools/garments/cultures/kimr.py
"""
import json
import math
import sys
import time
from pathlib import Path
import numpy as np
from scipy.spatial import cKDTree

import os
os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
os.environ.setdefault('OMP_NUM_THREADS', '1')

CULTURES_DIR = Path(__file__).resolve().parent
ROOT = CULTURES_DIR.parents[2]  # core/charactermodels
if str(ROOT / 'tools') not in sys.path:
    sys.path.insert(0, str(ROOT / 'tools'))

from garments import core
from garments.core import (
    Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame,
    surface_out, chest_front, assemble_garment, frame,
)
from garments.paint import P, B, PN, COTTON, WOOL, leathery
from garments.types.torso import (
    torso_tube, collar_disc, band, pauldron,
)
from garments.types.limbs import limb_tube, sleeves, trousers, full_gloves
from garments.types.footwear import boots, sandal
from garments.types.headgear import (
    head_landmarks_exact, head_rings, horn,
)
from garments.types.accoutrements import (
    flap, blob, tube, strap, rosette,
)


BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

KIMR_TIER_SHARES = [
    ['keeper', 0.34],
    ['first_keeper', 0.04],
    ['teller', 0.10],
    ['hero_dwsgr', 0.14],
    ['hero_hemr', 0.12],
    ['clown', 0.10],
    ['bogi', 0.10],
    ['hawrog', 0.06],
]

KIMR_TIER_LABELS = {
    'keeper': 'Canyon Megafauna Herder & Counter',
    'first_keeper': 'Tawn Geid Hall of Heroes Vigil',
    'teller': 'Telyn Oral Bard & Genealogist',
    'hero_dwsgr': 'Hirw Hero Dancer & Mask-Carrier',
    'hero_hemr': 'Sloth-Claw Heavy Canyon Warden',
    'clown': 'Sacred Mudhead / Klown',
    'bogi': 'Bogi Ogre Discipline Enforcer',
    'hawrog': 'Awrog Crisis War-Leader',
}


def _assemble(gid, label, slot, parts, covers_hair=False, covers_face=False, open_torso=False, legged=False):
    """Wrap `assemble_garment` while preserving `made_by`, `open_torso`, and `covers_face` flags in `kimr_manifest.json`."""
    ent = assemble_garment(
        gid, label, slot, 'kimr', parts,
        covers_hair=covers_hair, covers_face=covers_face,
        open_torso=open_torso, legged=legged,
    )
    ent['made_by'] = 'garments'
    if open_torso:
        ent['open_torso'] = True
    if covers_face:
        ent['covers_face'] = True
    return ent


# ===========================================================================================================
# SHARED KIMR PAINTS (STRICTLY ZERO METAL)
# ===========================================================================================================
def _p_labyrinth(base='madder', border='jusschalk'):
    return P(base, 0.05, [
        B('bottom', 0.0, 0.045, 'kimr_madder_labyrinth', border, base),
        B('top', 0.0, 0.020, 'solid', border),
    ], [
        PN(0.0, 1.0, 'kimr_madder_labyrinth', border, base, 0.18),
    ], fabric=WOOL)


def _p_spondylus(base='oasisturq', fg='coral'):
    return P(base, 0.04, [
        B('top', 0.0, 0.012, 'solid', 'soot'),
        B('bottom', 0.0, 0.012, 'solid', 'soot'),
    ], [
        PN(0.0, 1.0, 'kimr_spondylus_mosaic', fg, base, 0.14),
    ], fabric='beads.glass')


def _p_osteoderm(base='bone', trim='madder'):
    return P(base, 0.06, [
        B('bottom', 0.0, 0.018, 'solid', trim),
        B('top', 0.0, 0.014, 'solid', 'smokebuck'),
    ], [
        PN(0.0, 1.0, 'osteoderm_scute', 'umber', base, 0.16),
    ], fabric='armor.osteoderm.scute')


def _p_yucca_white():
    return P('jusschalk', 0.04, [
        B('bottom', 0.0, 0.025, 'solid', 'ash'),
        B('top', 0.0, 0.010, 'solid', 'oat'),
    ], fabric='cloth.cotton.coarse')


def _p_buckskin(base='buck', trim='madder'):
    return leathery(P(base, 0.06, [
        B('bottom', 0.0, 0.018, 'solid', trim),
    ], fabric='leather.buckskin'))


def _p_crow_feathers():
    return P('soot', 0.05, [
        B('bottom', 0.0, 0.032, 'trim_feather_fringe', 'charcoal', 'soot'),
    ], fabric='plumage.contour.corvid')


def _p_sloth_pelt():
    return P('yakbrown', 0.07, [
        B('bottom', 0.0, 0.028, 'solid', 'umber'),
    ], fabric='fur.yak')


def _p_basketry():
    return P('oat', 0.05, [
        B('top', 0.0, 0.016, 'solid', 'soot'),
        B('bottom', 0.0, 0.032, 'solid', 'madder'),
    ], fabric='straw.reed.plaited')


def _p_obsidian():
    return P('soot', 0.03, fabric='stone.obsidian.pancake_flaked')


# ===========================================================================================================
# LOCAL PROVEN GEOMETRY HELPERS (ZERO CROSS-CULTURE IMPORTS)
# ===========================================================================================================
def _open_brow_kulah(name, paint, f_brow=0.60, f_low=0.14, high=1.14, ease=0.018, rows=14, n=40):
    """Single-mesh skullcap/basket-cap/helm dome extending smoothly down to `f_low=0.14` on rear skull while keeping brow open."""
    a, b, up, bk, left = head_frame()
    H = float(np.linalg.norm(b - a))
    high_use = max(float(high), 1.13)
    ease_use = max(float(ease), 0.018)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    f_rim = np.full(n, float(f_low), dtype=np.float64)
    half_span = 0.56 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = f_low + (f_brow - f_low) * (w ** 0.78)
    c_eq = a + (b - a) * 0.56
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        h_eq = first_hit(c_eq, d)
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.095) + ease_use
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u = i / float(max(rows - 1, 1))
        for j, d in enumerate(ds):
            f_ij = float(f_rim[j]) + (high_use - float(f_rim[j])) * u
            c_pos = a + (b - a) * f_ij
            if f_ij <= 0.72:
                c_ray = a + (b - a) * max(f_ij, 0.15)
                h_hit = first_hit(c_ray, d)
                r_ij = (float(h_hit) if (h_hit is not None and 0.045 < h_hit < 0.145) else (r_eq[j] - ease_use)) + ease_use
            else:
                u_top = min(1.0, (f_ij - 0.72) / max(0.08, high_use - 0.72))
                r_ij = r_eq[j] * max(0.04, math.sqrt(max(0.0, 1.0 - u_top ** 1.65)))
                if f_ij <= 0.96:
                    h_hit = first_hit(c_pos, d)
                    if h_hit is not None and 0.020 < h_hit < 0.145:
                        r_ij = max(r_ij, float(h_hit) + ease_use)
            Q[i, j] = c_pos + d * r_ij
    apex = b + up * max(0.028, (high_use - 1.0) * H + ease_use * 0.6)
    Q[-1] = apex + (Q[-1] - apex) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _dense_surface_pts(host_parts):
    """Build dense subdivided vertex + edge + interior sample cloud across host `Part` grids."""
    chunks = []
    for hp in host_parts:
        if isinstance(hp, (list, tuple)):
            sub = _dense_surface_pts(hp)
            if sub is not None:
                chunks.append(sub)
            continue
        if hp is None or getattr(hp, 'P', None) is None or hp.P.ndim != 3:
            continue
        Pg = hp.P
        Pw = np.concatenate([Pg, Pg[:, :1]], axis=1) if getattr(hp, 'closed', False) else Pg
        chunks.append(Pg.reshape(-1, 3))
        if Pw.shape[1] >= 2:
            for uc in (0.25, 0.50, 0.75):
                chunks.append(((1.0 - uc) * Pw[:, :-1] + uc * Pw[:, 1:]).reshape(-1, 3))
        if Pw.shape[0] >= 2:
            for ur in (0.25, 0.50, 0.75):
                Pr = (1.0 - ur) * Pw[:-1] + ur * Pw[1:]
                chunks.append(Pr[:, :-1].reshape(-1, 3) if getattr(hp, 'closed', False) else Pr.reshape(-1, 3))
                if Pr.shape[1] >= 2:
                    chunks.append((0.5 * (Pr[:, :-1] + Pr[:, 1:])).reshape(-1, 3))
    return np.vstack(chunks) if chunks else None


def _bare_trunk_surface_pts():
    """Dense subdivided bare-body trunk & clavicle surface points for `open_torso=True` harnesses."""
    CO = core.CO
    TRIS = core.BT
    v_mask = (CO[:, 2] >= core.WAIST - 0.10) & (CO[:, 2] <= core.TOP + 0.05) & (np.abs(CO[:, 0]) <= 0.25)
    t_mask = v_mask[TRIS].all(axis=1)
    if not t_mask.any():
        return CO[v_mask]
    sub_t = TRIS[t_mask]
    va, vb, vc = CO[sub_t[:, 0]], CO[sub_t[:, 1]], CO[sub_t[:, 2]]
    blocks = [
        CO[v_mask],
        (va + vb + vc) / 3.0,
        0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va),
        0.6 * va + 0.2 * vb + 0.2 * vc,
        0.2 * va + 0.6 * vb + 0.2 * vc,
        0.2 * va + 0.2 * vb + 0.6 * vc,
    ]
    return np.vstack(blocks)


def _pre_expand_trunk_for_sleeves(trunk_pt, slv_parts):
    """Pre-apply `assemble_garment`'s sleeve-root tuck & shoulder-cap expansion to `trunk_pt` BEFORE conforming overlays."""
    if not slv_parts or trunk_pt is None:
        return
    SHOULDER, TOP = core.SHOULDER, core.TOP
    x_sh_piv = abs(float(J('LeftArm')[0]))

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

    def _eval_r(pz, ang):
        z_cl = float(np.clip(pz, zs_s[0], zs_s[-1]))
        i_hi = int(np.searchsorted(zs_s, z_cl, side='right'))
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
                        if r_m_cur < r_s_cur + 0.0128 and r_m_cur > 1e-6:
                            scale_m = (r_s_cur + 0.0128) / r_m_cur
                            trunk_pt.P[r_m_i, c_m_i, 0] = c2[0] + dx_m * scale_m
                            trunk_pt.P[r_m_i, c_m_i, 1] = c2[1] + dy_m * scale_m
                        if abs(dy_m) < 0.078 and float(mp_pt[2]) < float(sp_v[2]) + 0.0088:
                            trunk_pt.P[r_m_i, c_m_i, 2] = float(sp_v[2]) + 0.0088


def _proud_shawl(name, width, paint, host_parts, drop=0.10, scallop=0.0, clearance=0.0108):
    """54-col proud shoulder shawl / feather capelet / gorget (`495 < 510` verts) tapered cleanly inside acromion."""
    sh = collar_disc(name, min(float(width), 0.13), paint, drop=min(float(drop), 0.105),
                     rows=9, n=54, scallop=0.0, ease=0.022)
    # Seat top collar ring 6mm higher so underlying tunic/cuirass neckline never peeks out above row 0
    sh.P[0, :, 2] += 0.007
    sh.P[1, :, 2] += 0.004
    x_acromion = abs(float(J('LeftArm')[0])) - 0.004
    R_s, C_s = sh.P.shape[:2]
    # Keep lateral shoulder overhang medial to the rotating glenohumeral joint so lowering arms in `idle` never folds it!
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.095 + (x_acromion - 0.095) * (u_r ** 0.75)
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            if abs(px) > x_cap:
                sh.P[r_i, c_i, 0] = math.copysign(x_cap, px)
                # Re-seat Z/Y smoothly on clavicle/chest at clamped X
                c2_cl = spine_at(min(pz, core.TOP))[:2]
                dy_cl = py - float(c2_cl[1])
                if abs(dy_cl) <= 0.065 and pz >= core.SHOULDER - 0.035:
                    ro = np.array([sh.P[r_i, c_i, 0], py, core.TOP + 0.12])
                    hd = first_hit(ro, np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                    if hd is not None:
                        sh.P[r_i, c_i, 2] = (core.TOP + 0.12 - float(hd)) + 0.022

    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        for r_i in range(R_s):
            bolster = 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            clr = clearance + bolster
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
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.12]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.38)
                        if ok.any():
                            req_L = max(req_L, float((nb_v[ok] @ u_out).max()) + clr)
                if req_L > L_out and L_out > 1e-6:
                    sh.P[r_i, c_i] = c_ref + (v_out / L_out) * req_L
                px2, py2, pz2 = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
                if pz2 < core.TOP - 0.020:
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
    return sh


def _proud_crossed_sash(name, paint, host_parts, width=0.066, clearance=0.0108, bare_trunk=False):
    """High-density 64-col, 7-row diagonal sash/strap seated +10.8mm proud of trunk/chest (<13mm hover)."""
    s = band(name, core.WAIST - 0.028, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    chunks = []
    if host_parts:
        hp_pts = _dense_surface_pts(host_parts)
        if hp_pts is not None:
            chunks.append(hp_pts)
    if bare_trunk:
        chunks.append(_bare_trunk_surface_pts())
    surf = np.vstack(chunks) if chunks else None
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        for r_i in range(R_s):
            bolster = 0.0018 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            clr = clearance + bolster
            for c_i in range(C_s):
                px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
                x_lim = (1.0 - u_sh) * 0.144 + u_sh * 0.106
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
                # Also enforce XY cylindrical sector clearance below shoulder so diagonal chords never graze chest
                px2, py2, pz2 = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                if pz2 < core.SHOULDER - 0.015:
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
    return s


def _proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0088, bare_trunk=False, extra_kilt_ease=0.0):
    """High-density 52-col waist belt (`WAIST - 0.046 .. WAIST + 0.026`, +8.8mm proud, `no_conform=True`)."""
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
    b_pt = torso_tube(name, z0, z1, 0.036, paint, n=52, rows=7, hull_from=z0, role='band')
    chunks = []
    if host_parts:
        hp_pts = _dense_surface_pts(host_parts)
        if hp_pts is not None:
            chunks.append(hp_pts)
    if bare_trunk:
        bt = _bare_trunk_surface_pts().copy()
        if extra_kilt_ease > 0.0:
            for k_i in range(len(bt)):
                c2_b = spine_at(min(float(bt[k_i, 2]), core.TOP))[:2]
                dxy = bt[k_i, :2] - c2_b
                rn = math.hypot(float(dxy[0]), float(dxy[1]))
                if rn > 1e-6:
                    bt[k_i, :2] = c2_b + dxy * ((rn + extra_kilt_ease) / rn)
        chunks.append(bt)
    surf = np.vstack(chunks) if chunks else None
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
    return b_pt


def _expand_cuffs(parts_or_part, extra=0.0060):
    """Expand forearm bracers/cuffs/gauntlets radially outward so tunic sleeves never bleed through."""
    plist = parts_or_part if isinstance(parts_or_part, (list, tuple)) else [parts_or_part]
    for pt in plist:
        if pt is None or getattr(pt, 'P', None) is None or pt.P.ndim != 3:
            continue
        nm = getattr(pt, 'name', '')
        if any(tok in nm for tok in ('bracer', 'cuff', 'gauntlet', 'glove', 'claw', 'band', 'wrap')):
            if '_finger_' in nm or '_claw_' in nm:
                continue
            for r_i in range(pt.P.shape[0]):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + extra) / np.maximum(nrm, 1e-6))
    return parts_or_part


def _dorsal_pad(gid, pad_paint, z_off=-0.01, pad_size=(0.20, 0.044, 0.25), clearance=0.049):
    """Rigid Spine2 dorsal cushion (`0.048..0.052` clear of bare back skin) + outward woven lashing-mat."""
    c_sp = spine_at(core.CHEST + z_off)
    # Offset center by clearance + 0.25*pad_size[1] so the inner face sits >= clearance (48..52mm) off bare back skin
    anc = surface_out(c_sp, BACK_DIR, max(float(clearance), 0.047) + 0.26 * pad_size[1], bvh=core.BVH_T)
    pad = blob(f'{gid}_pad', anc, pad_size, pad_paint, n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    pad.no_conform = True
    # Flush outward-facing woven lashing mat on dorsal face of pad (prevents D_back pull-in & seals inter-rod slits)
    rows_m, cols_m = 5, 7
    Q_m = np.zeros((rows_m, cols_m, 3), dtype=np.float64)
    hw = pad_size[0] * 0.42
    hh = pad_size[2] * 0.42
    y_out = float(anc[1]) + pad_size[1] * 0.46
    for r in range(rows_m):
        uz = (r / float(rows_m - 1) - 0.5) * 2.0
        for c in range(cols_m):
            ux = (c / float(cols_m - 1) - 0.5) * 2.0
            Q_m[r, c] = [float(anc[0]) + ux * hw, y_out - 0.004 * (ux * ux + uz * uz), float(anc[2]) - uz * hh]
    mat = Part(f'{gid}_lashmat', Q_m, False, ['body'] * rows_m, pad_paint, rigid_joint='Spine2')
    mat.no_conform = True
    return [pad, mat], anc


def _mark_no_conform(parts):
    for pt in parts:
        if pt is not None:
            pt.no_conform = True
    return parts


def _host_anchor(host_part, target_pt):
    pts = host_part.P.reshape(-1, 3) if not isinstance(host_part, (list, tuple)) else np.vstack([hp.P.reshape(-1, 3) for hp in host_part])
    idx = int(np.argmin(np.linalg.norm(pts - np.asarray(target_pt, dtype=np.float64), axis=1)))
    return pts[idx].copy()


# ===========================================================================================================
# SHARED KIMR PROCEDURAL PRIMITIVES
# ===========================================================================================================
def _kimr_head_box():
    """Return `(hc, fwd, rgt, up, z_bot, z_top, rx, ry)` from `head_landmarks_exact()` and skull vertices."""
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    fwd = -bk
    rgt = -left
    z_bot = float(a[2])
    z_top = float(b[2])
    head_v = core.CO[core.CO[:, 2] >= z_bot]
    xc = 0.5 * (float(head_v[:, 0].min()) + float(head_v[:, 0].max()))
    yc = 0.5 * (float(head_v[:, 1].min()) + float(head_v[:, 1].max()))
    rx = 0.5 * (float(head_v[:, 0].max()) - float(head_v[:, 0].min()))
    ry = 0.5 * (float(head_v[:, 1].max()) - float(head_v[:, 1].min()))
    hc = np.array([xc, yc, 0.5 * (z_bot + z_top)], dtype=np.float64)
    return hc, fwd, rgt, up, z_bot, z_top, rx, ry


def _kimr_headband(gid, band_paint, plaque_paint=None, n_plaques=0, tails=True):
    """Snug 360-degree braided yucca/mosaic brow-band (`ease=0.004`, passes Gate 2D < 12 mm)."""
    band_part = head_rings(f'{gid}_band', 0.59, 0.71, 0.004, band_paint, n=36, rows=5)
    parts = [band_part]
    hc, fwd, rgt, up, z_bot, z_top, rx, ry = _kimr_head_box()
    ring_mid = band_part.P[len(band_part.P) // 2]
    ring_c = ring_mid.mean(axis=0)

    def _band_pt(dir_vec):
        d_xy = dir_vec / max(np.linalg.norm(dir_vec), 1e-6)
        vecs = ring_mid - ring_c
        dots = vecs @ d_xy
        idx = int(np.argmax(dots))
        p = ring_mid[idx]
        out = p - ring_c
        out[2] = 0.0
        out /= max(np.linalg.norm(out), 1e-6)
        return p, out

    if plaque_paint is not None and n_plaques > 0:
        angs = np.linspace(-0.32 * math.pi, 0.32 * math.pi, n_plaques) if n_plaques > 1 else [0.0]
        for i, ang in enumerate(angs):
            d_out = fwd * math.cos(ang) + rgt * math.sin(ang)
            p_b, out_v = _band_pt(d_out)
            side_v = np.cross(up, out_v)
            side_v /= max(np.linalg.norm(side_v), 1e-6)
            parts.append(rosette(
                f'{gid}_plaque_{i}', p_b + out_v * 0.002, out_v, side_v,
                radius=0.015 if i == n_plaques // 2 else 0.011,
                paint=plaque_paint, n=12, thick=0.007, rigid_joint='Head',
            ))

    if tails:
        p_bk, out_bk = _band_pt(-fwd)
        knot_p = p_bk + out_bk * 0.003
        parts.append(blob(f'{gid}_knot', knot_p, (0.014, 0.012, 0.013), band_paint, rigid_joint='Head'))
        for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
            p0 = knot_p + rgt * (sgn * 0.007)
            p1 = p0 + out_bk * 0.010 + rgt * (sgn * 0.014) - up * 0.055
            p2 = p1 + out_bk * 0.012 + rgt * (sgn * 0.016) - up * 0.065
            parts.append(strap(f'{gid}_tail_{tag}', [p0, p1, p2], 0.014, band_paint, rigid_joint='Head'))
    return parts


def _case_mask(gid, cyl_paint, top_paint, ruff_paint, horns=None, snout=False,
               eye_paint=None, mouth_paint=None, tusks=False):
    """Cylindrical Pueblo rawhide *katsina* / *Hirw* case-mask with flush-seated horns, eyes, snout & ruff."""
    hc, fwd, rgt, up, z_bot0, z_top0, rx0, ry0 = _kimr_head_box()
    z_bot = z_bot0 - 0.018
    z_top = z_top0 + 0.055
    r_x = rx0 + 0.022
    r_y = ry0 + 0.024

    n = 36
    rows = 12
    thetas = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for r in range(rows):
        u = r / float(rows - 1)
        z = z_bot + (z_top - z_bot) * u
        swell = 1.0 + 0.04 * math.sin(u * math.pi)
        for j, th in enumerate(thetas):
            Q[r, j] = (
                hc * np.array([1.0, 1.0, 0.0])
                + np.array([0.0, 0.0, z])
                + rgt * (math.sin(th) * r_x * swell)
                + fwd * (math.cos(th) * r_y * swell)
            )
    roles = ['bottom'] + ['body'] * (rows - 2) + ['top']
    parts = [Part(f'{gid}_cyl', Q, True, roles, cyl_paint, rigid_joint='Head')]

    Q_cap = np.zeros((5, n, 3), dtype=np.float64)
    for r in range(5):
        u = r / 4.0
        sc = 1.0 - 0.96 * u
        zc = z_top + 0.016 * math.sin(u * math.pi * 0.5)
        for j, th in enumerate(thetas):
            Q_cap[r, j] = (
                hc * np.array([1.0, 1.0, 0.0])
                + np.array([0.0, 0.0, zc])
                + rgt * (math.sin(th) * r_x * sc)
                + fwd * (math.cos(th) * r_y * sc)
            )
    parts.append(Part(f'{gid}_cap', Q_cap, True, ['bottom', 'body', 'body', 'body', 'top'], top_paint, rigid_joint='Head'))

    Q_ruff = np.zeros((5, n, 3), dtype=np.float64)
    for r in range(5):
        u = r / 4.0
        zr = z_bot + 0.016 * (1.0 - u) - 0.014 * u
        rad_mul = 0.96 + 0.14 * u
        for j, th in enumerate(thetas):
            scallop = 1.0 + 0.05 * math.sin(th * 12.0) * u
            Q_ruff[r, j] = (
                hc * np.array([1.0, 1.0, 0.0])
                + np.array([0.0, 0.0, zr])
                + rgt * (math.sin(th) * r_x * rad_mul * scallop)
                + fwd * (math.cos(th) * r_y * rad_mul * scallop)
            )
    parts.append(Part(f'{gid}_ruff', Q_ruff, True, ['top', 'body', 'body', 'body', 'bottom'], ruff_paint, rigid_joint='Head'))

    z_eye = z_bot + (z_top - z_bot) * 0.56
    ep = eye_paint or P('jusschalk', 0.03, [B('top', 0.0, 0.008, 'solid', 'soot')], fabric=COTTON)
    for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
        base_e = np.array([hc[0], hc[1], z_eye]) + rgt * (sgn * r_x * 0.34) + fwd * (r_y * 0.84)
        tip_e = base_e + fwd * 0.032 + rgt * (sgn * 0.006)
        parts.append(tube(f'{gid}_eye_{tag}', [base_e, tip_e], 0.016, ep, n=12, rigid_joint='Head'))
        parts.append(blob(f'{gid}_pupil_{tag}', tip_e + fwd * 0.003, (0.010, 0.006, 0.010),
                          P('soot', 0.02, fabric=COTTON), rigid_joint='Head'))

    z_mouth = z_bot + (z_top - z_bot) * 0.28
    mp = mouth_paint or P('madder', 0.04, fabric='wood.painted')
    if snout:
        base_s = np.array([hc[0], hc[1], z_mouth]) + fwd * (r_y * 0.78)
        mid_s = base_s + fwd * 0.065 - up * 0.006
        tip_s = mid_s + fwd * 0.048 - up * 0.010
        parts.append(horn(f'{gid}_snout', [base_s, mid_s, tip_s], 0.036, 0.022, mp, n=12, rows=8, rigid_joint='Head'))
        bone_p = P('ivory', 0.03, fabric='armor.osteoderm.scute')
        for ti in range(-2, 3):
            t_base = mid_s + rgt * (ti * 0.011) - up * 0.014 + fwd * 0.010
            t_tip = t_base - up * 0.020 + fwd * 0.004
            parts.append(horn(f'{gid}_tooth_{ti + 2}', [t_base, t_tip], 0.005, 0.001, bone_p, n=6, rows=4, rigid_joint='Head'))
    else:
        base_m = np.array([hc[0], hc[1], z_mouth]) + fwd * (r_y * 0.85)
        tip_m = base_m + fwd * 0.030
        parts.append(tube(f'{gid}_mouth', [base_m, tip_m], 0.019, mp, n=12, rigid_joint='Head'))

    if horns is not None:
        h_paint, h_len, h_r0, h_r1, h_curve = horns
        z_h = z_bot + (z_top - z_bot) * 0.78
        for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
            p0 = np.array([hc[0], hc[1], z_h]) + rgt * (sgn * r_x * 0.78) + fwd * (r_y * 0.12)
            p1 = p0 + rgt * (sgn * h_len * 0.48) + up * (h_len * 0.36) + fwd * (h_len * 0.14)
            p2 = p1 + rgt * (sgn * h_len * 0.24 * h_curve) + up * (h_len * 0.56) + fwd * (h_len * 0.22)
            p3 = p2 - rgt * (sgn * h_len * 0.18) + up * (h_len * 0.34) + fwd * (h_len * 0.10)
            parts.append(horn(f'{gid}_horn_{tag}', [p0, p1, p2, p3], h_r0, h_r1, h_paint, n=12, rows=10, rigid_joint='Head'))

    if tusks:
        bone_p = P('ivory', 0.03, fabric='armor.osteoderm.scute')
        z_tk = z_bot + (z_top - z_bot) * 0.26
        for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
            p0 = np.array([hc[0], hc[1], z_tk]) + rgt * (sgn * r_x * 0.62) + fwd * (r_y * 0.60)
            p1 = p0 + rgt * (sgn * 0.035) + fwd * 0.035 + up * 0.018
            p2 = p1 + rgt * (sgn * 0.012) + fwd * 0.022 + up * 0.042
            parts.append(horn(f'{gid}_tusk_{tag}', [p0, p1, p2], 0.014, 0.003, bone_p, n=10, rows=7, rigid_joint='Head'))

    return parts


def _tablita_crown(gid, band_paint, board_paint, whorl_paint):
    """Stepped Ancestral Pueblo turquoise & spiny-oyster *tablita* whorl crown (open face, clear eyeline)."""
    band_part = head_rings(f'{gid}_band', 0.60, 0.74, 0.005, band_paint, n=36, rows=5)
    parts = [band_part]
    hc, fwd, rgt, up, z_bot, z_top, rx, ry = _kimr_head_box()
    ring_top = band_part.P[-1]
    ring_mid = band_part.P[len(band_part.P) // 2]
    ring_c = ring_mid.mean(axis=0)
    z_base = float(ring_top[:, 2].mean()) - 0.010

    tiers = [
        (0.105, 0.000, 0.055),
        (0.074, 0.050, 0.098),
        (0.040, 0.093, 0.135),
    ]
    for ti, (hw, dz0, dz1) in enumerate(tiers):
        rows_t, cols_t = 4, 11
        Q = np.zeros((rows_t, cols_t, 3), dtype=np.float64)
        for r in range(rows_t):
            u = r / float(rows_t - 1)
            z = z_base + dz0 + (dz1 - dz0) * u
            for c in range(cols_t):
                v = (c / float(cols_t - 1) - 0.5) * 2.0
                ang = v * 0.55
                Q[r, c] = (
                    np.array([ring_c[0], ring_c[1], z])
                    + rgt * (v * hw)
                    + fwd * (0.010 + 0.022 * (1.0 - math.cos(ang)))
                )
        parts.append(Part(f'{gid}_tier_{ti}', Q, False, ['bottom', 'body', 'body', 'top'], board_paint, rigid_joint='Head'))

    for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
        dots = (ring_mid - ring_c) @ (rgt * sgn)
        p_t = ring_mid[int(np.argmax(dots))]
        c_w = p_t + rgt * (sgn * 0.005) + up * 0.008
        parts.append(rosette(f'{gid}_whorl_{tag}', c_w, rgt * sgn, fwd, 0.038, whorl_paint, n=16, thick=0.010, rigid_joint='Head'))
        parts.append(rosette(f'{gid}_whorl_core_{tag}', c_w + rgt * (sgn * 0.007), rgt * sgn, fwd, 0.016,
                             P('coral', 0.03, fabric='beads.glass'), n=12, thick=0.007, rigid_joint='Head'))
    return parts


def _hawrog_skullhelm(gid):
    """Procedural Awrog Megafauna Skull & Turquoise Mosaic War-Helm (`f_low=0.14`, `f_brow=0.60`, `covers_hair=True`)."""
    a, b, up, bk, left = head_frame()
    fwd = -bk
    rgt = -left
    skull_p = P('ivory', 0.05, [
        B('bottom', 0.0, 0.042, 'kimr_spondylus_mosaic', 'coral', 'oasisturq'),
        B('top', 0.0, 0.028, 'solid', 'bone'),
    ], [
        PN(0.0, 1.0, 'osteoderm_scute', 'umber', 'ivory', 0.14),
    ], fabric='armor.osteoderm.scute')
    dome = _open_brow_kulah(f'{gid}_dome', skull_p, f_brow=0.60, f_low=0.14, high=1.16, ease=0.020, rows=15, n=42)
    parts = [dome]

    # Front spondylus & turquoise mosaic war-boss seated flush on upper brow of skull dome
    p_brow = _host_anchor(dome, a + (b - a) * 0.68 + fwd * 0.11)
    parts.append(rosette(f'{gid}_brow_mosaic', p_brow + fwd * 0.003, fwd, left, 0.024,
                         _p_spondylus('oasisturq', 'coral'), n=14, thick=0.010, rigid_joint='Head'))

    # Sweeping megafauna bone war-horns + temple crow-feather pendants rooted directly into skull dome
    horn_p = P('bone', 0.04, [
        B('bottom', 0.0, 0.025, 'solid', 'soot'),
        B('top', 0.0, 0.025, 'solid', 'oasisturq'),
    ], fabric='armor.osteoderm.scute')
    feath_p = _p_crow_feathers()
    for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
        side_v = rgt * sgn
        h_anc = _host_anchor(dome, a + (b - a) * 0.72 + side_v * 0.10 + fwd * 0.02)
        h0 = h_anc - side_v * 0.008
        h1 = h0 + side_v * 0.068 + up * 0.046 + fwd * 0.016
        h2 = h1 + side_v * 0.036 + up * 0.072 + fwd * 0.024
        h3 = h2 - side_v * 0.018 + up * 0.048 + fwd * 0.012
        parts.append(horn(f'{gid}_horn_{tag}', [h0, h1, h2, h3], 0.026, 0.005, horn_p, n=12, rows=10, rigid_joint='Head'))

        t_anc = _host_anchor(dome, a + (b - a) * 0.44 + side_v * 0.10 - fwd * 0.02)
        parts.append(rosette(f'{gid}_temple_disc_{tag}', t_anc + side_v * 0.003, side_v, fwd, 0.018,
                             _p_spondylus('coral', 'oasisturq'), n=12, thick=0.008, rigid_joint='Head'))
        f0 = t_anc + side_v * 0.006 - up * 0.006
        f1 = f0 + side_v * 0.012 - fwd * 0.008 - up * 0.065
        f2 = f1 + side_v * 0.010 - fwd * 0.010 - up * 0.070
        parts.append(strap(f'{gid}_plume_{tag}', [f0, f1, f2], 0.022, feath_p, rigid_joint='Head'))

    return parts


def _kilt(gid, paint, sash_paint, z_bot=None, z_top=None, flare=0.055, ease=0.022):
    """Pueblo woven dance/herder kilt (`z_top = WAIST + 0.018`, `hang_from = WAIST - 0.032`, `legged=False`)."""
    WAIST, CROTCH, KNEE = core.WAIST, core.CROTCH, core.KNEE
    zb = z_bot if z_bot is not None else KNEE + 0.05
    zt = z_top if z_top is not None else WAIST + 0.018
    kilt_part = torso_tube(
        f'{gid}_kilt', zb, zt, ease=ease, paint=paint, flare=max(flare, 0.060),
        hang_from=WAIST - 0.032, rows=18, n=44,
    )
    # Suprapubic & anterior thigh ease so front pelvis never clips during walk or run animations
    P_k = kilt_part.P
    for r_i in range(P_k.shape[0]):
        z_r = float(P_k[r_i, :, 2].mean())
        u_z = float(np.clip(((WAIST + 0.005) - z_r) / 0.028, 0.0, 1.0))
        w_z = u_z * u_z * (3.0 - 2.0 * u_z)
        if w_z <= 1e-4:
            continue
        c_r = spine_at(max(z_r, CROTCH + 0.02))
        dx = P_k[r_i, :, 0] - c_r[0]
        dy = P_k[r_i, :, 1] - c_r[1]
        rad = np.maximum(np.hypot(dx, dy), 1e-6)
        front_w = np.clip(-dy / rad, 0.0, 1.0) ** 1.4
        P_k[r_i, :, 1] -= 0.014 * w_z * front_w
    return [kilt_part]


def _bracers(gid, paint, f0=0.54, f1=0.92, ease=0.017):
    """Open-handed Kimr rawhide / bone-splint / shell-mosaic forearm bracers expanded outside sleeves."""
    parts = []
    for s in (L, R):
        e, w = J(s + 'ForeArm'), J(s + 'Hand')
        a = e + (w - e) * f0
        b = e + (w - e) * f1
        parts.append(limb_tube(f'{gid}_bracer_{s[0]}', a, b, ease, paint, n=20, rows=8, side=s[0]))
    return _expand_cuffs(parts, extra=0.0060)


def _sloth_claw_gauntlets(gid):
    """Heavy sloth-hide `full_gloves` expanded outside sleeves with 3 curved megafauna bone claws per hand."""
    cuff_p = _p_sloth_pelt()
    hand_p = _p_buckskin('smokebuck', 'madder')
    claw_p = P('ivory', 0.03, [B('bottom', 0.0, 0.012, 'solid', 'umber')], fabric='armor.osteoderm.scute')
    parts = list(_expand_cuffs(full_gloves(gid, cuff_p, hand_p, finger_paint=hand_p, f0=0.55, ease=0.016), extra=0.0060))
    for s in (L, R):
        hand = J(s + 'Hand')
        fa = J(s + 'ForeArm')
        fwd_h = hand - fa
        fwd_h /= max(np.linalg.norm(fwd_h), 1e-6)
        up_h = np.array([0.0, 0.0, 1.0])
        side_h = np.cross(fwd_h, up_h)
        side_h /= max(np.linalg.norm(side_h), 1e-6)
        dors_h = np.cross(side_h, fwd_h)
        dors_h /= max(np.linalg.norm(dors_h), 1e-6)
        knuckle = hand + fwd_h * 0.055 + dors_h * 0.016
        for ci, off in enumerate((-0.022, 0.0, 0.022)):
            p0 = knuckle + side_h * off - fwd_h * 0.015
            p1 = p0 + fwd_h * 0.055 + dors_h * 0.014
            p2 = p1 + fwd_h * 0.052 - dors_h * 0.024
            parts.append(horn(f'{gid}_claw_{s[0]}_{ci}', [p0, p1, p2], 0.0085, 0.0018, claw_p,
                              n=8, rows=7, rigid_joint=s + 'Hand'))
    return parts


# ===========================================================================================================
# RIGID DORSAL PACKS (`0.048..0.052` CLEAR OF BARE BACK SKIN, `.no_conform = True`)
# ===========================================================================================================
def _back_quiver(gid, pelt_paint, strap_paint):
    """Ground-sloth hide quiver & fletched darts seated on proud dorsal mount pad (`rigid_joint='Spine2'`)."""
    pad_parts, anc = _dorsal_pad(gid, strap_paint, z_off=-0.03, pad_size=(0.17, 0.044, 0.25), clearance=0.049)
    p_bot = anc + BACK_DIR * 0.020 + np.array([-0.055, 0.0, -0.15])
    p_mid = anc + BACK_DIR * 0.024 + np.array([0.010, 0.0, -0.01])
    p_top = anc + BACK_DIR * 0.028 + np.array([0.075, 0.0, 0.14])
    extra = [horn(f'{gid}_quiver', [p_bot, p_mid, p_top], 0.044, 0.056, pelt_paint, n=14, rows=10, rigid_joint='Spine2')]
    shaft_p = P('oat', 0.04, fabric='wood.painted')
    fletch_p = P('madder', 0.04, fabric='plumage.contour.corvid')
    axis = (p_top - p_mid)
    axis /= max(np.linalg.norm(axis), 1e-6)
    for di, ox in enumerate((-0.020, 0.0, 0.020)):
        d0 = p_top - axis * 0.06 + np.array([ox, 0.005 * (di - 1), 0.0])
        d1 = d0 + axis * 0.13
        extra.append(tube(f'{gid}_dart_{di}', [d0, d1], 0.0055, shaft_p, n=6, rigid_joint='Spine2'))
        extra.append(blob(f'{gid}_fletch_{di}', d1 - axis * 0.02, (0.014, 0.008, 0.028), fletch_p, rigid_joint='Spine2'))
    return pad_parts + _mark_no_conform(extra)


def _back_story_bundle(gid, scroll_paint, bone_paint, strap_paint):
    """Telyn bard carved-bone *Telling* tally-rods & rolled hide scroll backed by solid reed-mat dorsal pad."""
    pad_parts, anc = _dorsal_pad(gid, _p_basketry(), z_off=-0.01, pad_size=(0.24, 0.044, 0.29), clearance=0.050)
    c_roll = anc + BACK_DIR * 0.028 + np.array([0.0, 0.0, -0.06])
    extra = [
        tube(f'{gid}_scroll', [c_roll + np.array([-0.14, 0.0, 0.0]), c_roll + np.array([0.14, 0.0, 0.0])],
             0.044, scroll_paint, n=14, rigid_joint='Spine2'),
    ]
    for ri, ox in enumerate(np.linspace(-0.080, 0.080, 5)):
        r0 = anc + BACK_DIR * 0.020 + np.array([ox, 0.0, -0.10])
        r1 = anc + BACK_DIR * 0.026 + np.array([ox * 1.15, 0.0, 0.16 + (0.025 if ri == 2 else 0.0)])
        extra.append(tube(f'{gid}_rod_{ri}', [r0, r1], 0.009, bone_paint, n=8, rigid_joint='Spine2'))
        extra.append(blob(f'{gid}_rod_tip_{ri}', r1, (0.016, 0.012, 0.018), _p_spondylus(), rigid_joint='Spine2'))
    return pad_parts + _mark_no_conform(extra)


def _back_prayer_sticks(gid, strap_paint):
    """Feathered *paho* prayer-stick bundle seated on solid labyrinth-woven dorsal mat (male `hero_dwsgr`)."""
    pad_parts, anc = _dorsal_pad(gid, _p_labyrinth(), z_off=-0.01, pad_size=(0.22, 0.044, 0.29), clearance=0.050)
    c_b = anc + BACK_DIR * 0.024 + np.array([0.0, 0.0, -0.04])
    extra = [blob(f'{gid}_wrap', c_b, (0.14, 0.038, 0.12), strap_paint, out=BACK_DIR, rigid_joint='Spine2')]
    stick_p = P('oasisturq', 0.04, fabric='wood.painted')
    feath_p = P('jusschalk', 0.04, [B('top', 0.0, 0.014, 'solid', 'soot')], fabric='plumage.contour.corvid')
    for i, ang in enumerate(np.linspace(-0.36, 0.36, 5)):
        p0 = c_b + np.array([math.sin(ang) * 0.04, 0.002, -0.05])
        p1 = c_b + np.array([math.sin(ang) * 0.15, 0.010, 0.21 + 0.03 * math.cos(ang * 2.0)])
        extra.append(tube(f'{gid}_paho_{i}', [p0, p1], 0.0085, stick_p, n=8, rigid_joint='Spine2'))
        extra.append(blob(f'{gid}_plume_{i}', p1, (0.018, 0.012, 0.036), feath_p, rigid_joint='Spine2'))
    return pad_parts + _mark_no_conform(extra)


def _back_carried_hirw(gid, strap_paint):
    """Matrilineal clan *Hirw* cylindrical case-mask mounted on proud dorsal pad (female `hero_dwsgr`)."""
    pad_parts, anc = _dorsal_pad(gid, strap_paint, z_off=-0.02, pad_size=(0.19, 0.044, 0.25), clearance=0.050)
    c_m = anc + BACK_DIR * 0.058 + np.array([0.0, 0.0, -0.01])
    mask_p = P('oasisturq', 0.05, [
        B('top', 0.0, 0.024, 'solid', 'jusschalk'),
        B('bottom', 0.0, 0.028, 'kimr_madder_labyrinth', 'jusschalk', 'madder'),
    ], [PN(0.0, 1.0, 'kimr_spondylus_mosaic', 'coral', 'oasisturq', 0.14)], fabric='leather.buckskin')
    extra = [
        tube(f'{gid}_mask_cyl', [c_m + np.array([0.0, 0.0, -0.11]), c_m + np.array([0.0, 0.0, 0.11])],
             0.072, mask_p, n=18, rigid_joint='Spine2'),
        blob(f'{gid}_mask_ruff', c_m + np.array([0.0, 0.0, -0.112]), (0.092, 0.082, 0.032),
             P('pine', 0.06, fabric='plumage.contour.corvid'), out=BACK_DIR, rigid_joint='Spine2'),
    ]
    horn_p = P('soot', 0.04, [B('top', 0.0, 0.018, 'solid', 'oasisturq')], fabric='armor.osteoderm.scute')
    for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
        h0 = c_m + np.array([sgn * 0.058, 0.0, 0.065])
        h1 = h0 + np.array([sgn * 0.062, 0.016, 0.052])
        h2 = h1 + np.array([sgn * 0.014, 0.010, 0.070])
        extra.append(horn(f'{gid}_horn_{tag}', [h0, h1, h2], 0.021, 0.005, horn_p, n=10, rows=7, rigid_joint='Spine2'))
    eye_p = P('jusschalk', 0.03, fabric=COTTON)
    for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
        e0 = c_m + np.array([sgn * 0.030, 0.060, 0.025])
        e1 = e0 + np.array([0.0, 0.024, 0.0])
        extra.append(tube(f'{gid}_eye_{tag}', [e0, e1], 0.012, eye_p, n=8, rigid_joint='Spine2'))
    return pad_parts + _mark_no_conform(extra)


def _back_trophy_scapula(gid, strap_paint):
    """Carved giant ground-sloth trophy scapula shield/rack on proud dorsal pad (`hero_hemr`)."""
    pad_parts, anc = _dorsal_pad(gid, strap_paint, z_off=-0.01, pad_size=(0.20, 0.044, 0.27), clearance=0.050)
    c_s = anc + BACK_DIR * 0.022
    bone_p = _p_osteoderm('ivory', 'madder')
    rows_s, cols_s = 8, 13
    Q = np.zeros((rows_s, cols_s, 3), dtype=np.float64)
    for r in range(rows_s):
        u = r / float(rows_s - 1)
        z = c_s[2] - 0.16 + 0.34 * u
        hw = 0.055 + 0.130 * (u ** 0.85)
        for c in range(cols_s):
            v = (c / float(cols_s - 1) - 0.5) * 2.0
            curve_y = 0.022 * (1.0 - v * v) + 0.014 * math.sin(u * math.pi)
            Q[r, c] = [c_s[0] + v * hw, c_s[1] + curve_y, z]
    scap = Part(f'{gid}_scapula', Q, False, ['bottom'] + ['body'] * (rows_s - 2) + ['top'], bone_p, rigid_joint='Spine2')
    r0 = np.array([c_s[0], c_s[1] + 0.018, c_s[2] - 0.14])
    r1 = np.array([c_s[0], c_s[1] + 0.052, c_s[2] + 0.14])
    ridge = horn(f'{gid}_ridge', [r0, r1], 0.022, 0.010, P('bone', 0.04, fabric='armor.osteoderm.scute'),
                 n=8, rows=6, rigid_joint='Spine2')
    return pad_parts + _mark_no_conform([scap, ridge])


def _back_clown_bundle(gid, strap_paint):
    """Dorsal woven yucca-net trickster bundle & rattle gourds on proud dorsal pad (`clown`)."""
    pad_parts, anc = _dorsal_pad(gid, strap_paint, z_off=-0.03, pad_size=(0.18, 0.044, 0.22), clearance=0.049)
    c_b = anc + BACK_DIR * 0.036 + np.array([0.0, 0.0, -0.02])
    net_p = P('oat', 0.06, [B('top', 0.0, 0.02, 'solid', 'soot')], fabric='straw.reed.plaited')
    extra = [blob(f'{gid}_sack', c_b, (0.18, 0.088, 0.20), net_p, out=BACK_DIR, rigid_joint='Spine2')]
    gourd_p = P('ochre', 0.05, [B('bottom', 0.0, 0.015, 'solid', 'madder')], fabric='wood.painted')
    for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
        g_c = c_b + np.array([sgn * 0.088, 0.018, -0.04])
        extra.append(blob(f'{gid}_gourd_{tag}', g_c, (0.055, 0.052, 0.072), gourd_p, out=BACK_DIR, rigid_joint='Spine2'))
    return pad_parts + _mark_no_conform(extra)


def _back_bogi_basket(gid, strap_paint):
    """Tall conical coiled-reed burden-basket on proud dorsal pad (`bogi`)."""
    pad_parts, anc = _dorsal_pad(gid, strap_paint, z_off=-0.02, pad_size=(0.19, 0.044, 0.26), clearance=0.050)
    b0 = anc + BACK_DIR * 0.038 + np.array([0.0, 0.0, -0.18])
    b1 = anc + BACK_DIR * 0.060 + np.array([0.0, 0.0, 0.03])
    b2 = anc + BACK_DIR * 0.074 + np.array([0.0, 0.0, 0.22])
    extra = [
        horn(f'{gid}_basket', [b0, b1, b2], 0.048, 0.130, _p_basketry(), n=18, rows=12, rigid_joint='Spine2'),
        tube(f'{gid}_rim', [b2 + np.array([-0.115, 0.0, -0.01]), b2 + np.array([0.115, 0.0, -0.01])],
             0.016, P('soot', 0.04, fabric='leather.buckskin'), n=8, rigid_joint='Spine2'),
    ]
    return pad_parts + _mark_no_conform(extra)


def _back_hawrog_standard(gid, strap_paint):
    """Tall dorsal carved-bone & crow-feather war-standard rack on solid osteoderm-trimmed dorsal pad (`hawrog`)."""
    pad_parts, anc = _dorsal_pad(gid, strap_paint, z_off=-0.01, pad_size=(0.22, 0.044, 0.28), clearance=0.050)
    c_b = anc + BACK_DIR * 0.024
    bone_p = P('ivory', 0.04, [B('top', 0.0, 0.02, 'solid', 'oasisturq')], fabric='armor.osteoderm.scute')
    p0 = c_b + np.array([0.0, 0.0, -0.13])
    p1 = c_b + np.array([0.0, 0.018, 0.38])
    c_bar = c_b + np.array([0.0, 0.015, 0.25])
    extra = [
        tube(f'{gid}_pole', [p0, p1], 0.014, bone_p, n=10, rigid_joint='Spine2'),
        tube(f'{gid}_crossbar', [c_bar + np.array([-0.18, 0.0, 0.0]), c_bar + np.array([0.18, 0.0, 0.0])],
             0.011, bone_p, n=8, rigid_joint='Spine2'),
        rosette(f'{gid}_medallion', c_bar + np.array([0.0, 0.010, 0.0]), BACK_DIR,
                np.array([1.0, 0.0, 0.0]), 0.046, _p_spondylus(), n=16, thick=0.014, rigid_joint='Spine2'),
    ]
    for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
        extra.append(flap(f'{gid}_streamer_{tag}', c_bar + np.array([sgn * 0.15, 0.008, 0.0]),
                          0.055, 0.24, BACK_DIR, _p_crow_feathers(),
                          cols=5, rows=8, push=False, rigid_joint='Spine2'))
    return pad_parts + _mark_no_conform(extra)


# ===========================================================================================================
# TIER BUILDERS (1..8)
# ===========================================================================================================
def _build_tier_keeper(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE = core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE
    entries = []

    if sex == 'm':
        # HEAD: Snug braided yucca & madder brow-band
        gid_h = 'kimr_m_headband'
        band_p = P('madder', 0.05, [
            B('top', 0.0, 0.008, 'solid', 'jusschalk'),
            B('bottom', 0.0, 0.008, 'solid', 'oat'),
        ], [PN(0.0, 1.0, 'kimr_madder_labyrinth', 'jusschalk', 'madder', 0.10)], fabric=COTTON)
        parts_h = _kimr_headband(gid_h, band_p, plaque_paint=_p_spondylus(), n_plaques=1, tails=True)
        entries.append(_assemble(gid_h, 'Kimr Braided Yucca & Madder Headband', 'head', parts_h,
                                 covers_hair=False, covers_face=False))

        # TORSO: Bare-chested diagonal tally-cord strap (`n=64, rows=7`, +9.0mm proud, `open_torso=True`) + waist girdle
        gid_t = 'kimr_m_keeper_strap'
        strap_p = _p_buckskin('buck', 'madder')
        girdle_p = P('oat', 0.05, [
            B('bottom', 0.0, 0.016, 'solid', 'madder'),
            B('top', 0.0, 0.012, 'solid', 'soot'),
        ], fabric=WOOL)
        sash_pt = _proud_crossed_sash(f'{gid_t}_sash', strap_p, [], width=0.066, clearance=0.0112, bare_trunk=True)
        # Radial anterior chest/ribcage breathing-pose ease so 0px of bare skin ever pokes through in `idle`
        for r_k in range(sash_pt.P.shape[0]):
            for c_k in range(sash_pt.P.shape[1]):
                px_k, py_k, pz_k = float(sash_pt.P[r_k, c_k, 0]), float(sash_pt.P[r_k, c_k, 1]), float(sash_pt.P[r_k, c_k, 2])
                c2_k = spine_at(min(pz_k, TOP))[:2]
                dx_k, dy_k = px_k - float(c2_k[0]), py_k - float(c2_k[1])
                if dy_k < 0.010 and WAIST - 0.03 < pz_k < TOP - 0.02:
                    rk_cur = math.hypot(dx_k, dy_k)
                    if rk_cur > 1e-6:
                        w_ant = min(1.0, max(0.35, (0.010 - dy_k) / 0.085))
                        sash_pt.P[r_k, c_k, 0] = c2_k[0] + dx_k * ((rk_cur + 0.0080 * w_ant) / rk_cur)
                        sash_pt.P[r_k, c_k, 1] = c2_k[1] + dy_k * ((rk_cur + 0.0080 * w_ant) / rk_cur)
        belt_pt = _proud_belt(f'{gid_t}_girdle', WAIST - 0.046, WAIST + 0.026, girdle_p, [sash_pt],
                              clearance=0.0088, bare_trunk=True, extra_kilt_ease=0.022)
        cf_anc = _host_anchor(sash_pt, np.array([0.0, -0.16, CHEST - 0.02]))
        tally_pt = rosette(f'{gid_t}_tally', cf_anc + np.array([0.0, -0.003, 0.0]),
                           np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]),
                           0.024, _p_osteoderm('ivory', 'madder'), n=12, thick=0.009)
        tally_pt.no_conform = True
        entries.append(_assemble(gid_t, 'Kimr Herder Tally-Cord Chest Harness', 'torso',
                                 [sash_pt, belt_pt, tally_pt], open_torso=True))

        # LEGS: Labyrinth-woven breechclout kilt (`z_top = WAIST + 0.018`, `hang_from = WAIST - 0.032`)
        gid_l = 'kimr_m_breechclout'
        parts_l = _kilt(gid_l, _p_labyrinth('madder', 'jusschalk'), girdle_p,
                        z_bot=KNEE + 0.06, flare=0.055)
        entries.append(_assemble(gid_l, 'Kimr Labyrinth-Woven Breechclout Kilt', 'legs', parts_l, legged=False))
    else:
        # HEAD: Coiled basketry skullcap extending smoothly down rear skull (`f_low=0.14`, `f_brow=0.60`)
        gid_h = 'kimr_f_basket_cap'
        cap_pt = _open_brow_kulah(f'{gid_h}_cap', _p_basketry(), f_brow=0.60, f_low=0.14, high=1.13, ease=0.018, rows=14, n=40)
        entries.append(_assemble(gid_h, 'Kimr Coiled Basketry Skullcap', 'head', [cap_pt],
                                 covers_hair=True, covers_face=False))

        # TORSO: One-shoulder Pueblo mountain-goat wool *manta* dress with proud woven waist sash
        gid_t = 'kimr_f_manta_dress'
        manta_p = P('soot', 0.06, [
            B('bottom', 0.0, 0.075, 'kimr_madder_labyrinth', 'jusschalk', 'madder'),
            B('top', 0.0, 0.032, 'solid', 'madder'),
        ], fabric=WOOL)
        sash_p = P('madder', 0.05, [B('top', 0.0, 0.014, 'solid', 'jusschalk')], fabric=WOOL)
        dress_pt = torso_tube(f'{gid_t}_dress', KNEE + 0.05, CHEST + 0.075, ease=0.025, paint=manta_p,
                              flare=0.075, hang_from=WAIST - 0.032, rows=22, n=44)
        belt_pt = _proud_belt(f'{gid_t}_girdle', WAIST - 0.046, WAIST + 0.026, sash_p, [dress_pt], clearance=0.0088)
        # Single right-shoulder manta strap anchored cleanly into front & back upper manta rim
        sh_r = J(R + 'Shoulder')
        p_f = _host_anchor(dress_pt, np.array([sh_r[0] * 0.75, -0.14, CHEST + 0.06]))
        p_b = _host_anchor(dress_pt, np.array([sh_r[0] * 0.75, 0.14, CHEST + 0.06]))
        ro_sh = np.array([sh_r[0] * 0.82, sh_r[1], TOP + 0.12])
        hd_sh = first_hit(ro_sh, np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
        z_sh_surf = (TOP + 0.12 - float(hd_sh)) if hd_sh is not None else (TOP + 0.005)
        p_t = np.array([sh_r[0] * 0.82, sh_r[1], z_sh_surf + 0.014])
        sh_strap = strap(f'{gid_t}_shoulder_strap', [p_f, p_t, p_b], 0.058, manta_p)
        sh_strap.no_conform = True
        entries.append(_assemble(gid_t, 'Kimr One-Shoulder Manta Dress', 'torso', [dress_pt, belt_pt, sh_strap]))

        # LEGS: Pueblo white buckskin wrapped under-leggings (`legged=True`)
        gid_l = 'kimr_f_manta_leggings'
        leg_p = _p_buckskin('jusschalk', 'madder')
        parts_l = list(trousers(gid_l, leg_p, ease=0.014, bag=0.010))
        entries.append(_assemble(gid_l, 'Kimr Buckskin Manta Under-Leggings', 'legs', parts_l, legged=True))

    # Shared Keeper pieces (back, gloves, feet)
    gid_b = f'kimr_{sex}_sloth_quiver'
    entries.append(_assemble(gid_b, 'Kimr Ground-Sloth Hide Quiver', 'back',
                             _back_quiver(gid_b, _p_sloth_pelt(), _p_buckskin('buck', 'madder'))))

    gid_g = f'kimr_{sex}_rawhide_bracer'
    entries.append(_assemble(gid_g, 'Kimr Rawhide Archer Bracers', 'gloves',
                             _bracers(gid_g, _p_buckskin('buck', 'soot'), f0=0.54, f1=0.90)))

    gid_f = f'kimr_{sex}_yucca_sandals'
    entries.append(_assemble(gid_f, 'Kimr Woven Yucca Cordage Sandals', 'feet',
                             sandal(gid_f, P('umber', 0.06, fabric='straw.reed.plaited'),
                                    P('oat', 0.05, fabric='straw.reed.plaited'), guard=True, laces=2)))
    return entries


def _build_tier_first_keeper(sex, body_id):
    """Tawn Geid Hall of Heroes Vigil — strict ascetic taboo: undyed white yucca only, unmasked, zero turquoise."""
    set_body(body_id)
    TOP, WAIST, KNEE = core.TOP, core.WAIST, core.KNEE
    entries = []
    wp = _p_yucca_white()
    ash_p = P('ash', 0.04, [B('top', 0.0, 0.012, 'solid', 'oat')], fabric='cloth.cotton.coarse')

    gid_t = f'kimr_{sex}_vigil_shawl'
    tunic = torso_tube(f'{gid_t}_tunic', WAIST - 0.060, TOP + 0.006, ease=0.021, paint=wp, rows=16, n=44)
    slv = sleeves(gid_t, 0.42, 0.020, wp)
    _pre_expand_trunk_for_sleeves(tunic, slv)
    shawl = _proud_shawl(f'{gid_t}_shawl', 0.16, wp, [tunic] + slv, drop=0.095, scallop=0.06, clearance=0.0095)
    girdle = _proud_belt(f'{gid_t}_girdle', WAIST - 0.046, WAIST + 0.026, ash_p, [tunic], clearance=0.0088)
    entries.append(_assemble(gid_t, 'Tawn Geid Undyed Yucca Vigil Shawl', 'torso', [tunic, slv, shawl, girdle]))

    gid_l = f'kimr_{sex}_vigil_kilt'
    entries.append(_assemble(gid_l, 'Tawn Geid Undyed Yucca Vigil Kilt', 'legs',
                             _kilt(gid_l, wp, ash_p, z_bot=KNEE + 0.04, flare=0.055), legged=False))

    gid_f = f'kimr_{sex}_vigil_sandals'
    entries.append(_assemble(gid_f, 'Tawn Geid Undyed Yucca Sandals', 'feet',
                             sandal(gid_f, P('oat', 0.05, fabric='straw.reed.plaited'), wp, guard=True, laces=1)))
    return entries


def _build_tier_teller(sex, body_id):
    """Telyn Oral Bard & Genealogist."""
    set_body(body_id)
    TOP, WAIST, KNEE = core.TOP, core.WAIST, core.KNEE
    entries = []

    gid_h = f'kimr_{sex}_teller_diadem'
    parts_h = _kimr_headband(gid_h, _p_spondylus('oasisturq', 'coral'),
                             plaque_paint=_p_spondylus('coral', 'oasisturq'), n_plaques=5, tails=True)
    entries.append(_assemble(gid_h, 'Kimr Telyn Turquoise & Spondylus Diadem', 'head', parts_h,
                             covers_hair=False, covers_face=False))

    gid_t = f'kimr_{sex}_teller_mantle'
    tunic_p = _p_labyrinth('madder', 'jusschalk')
    feath_p = _p_crow_feathers()
    tunic = torso_tube(f'{gid_t}_tunic', WAIST - 0.060, TOP + 0.006, ease=0.021, paint=tunic_p, rows=16, n=44)
    slv = sleeves(gid_t, 0.50, 0.020, tunic_p)
    _pre_expand_trunk_for_sleeves(tunic, slv)
    capelet = _proud_shawl(f'{gid_t}_capelet', 0.20, feath_p, [tunic] + slv, drop=0.115, scallop=0.12, clearance=0.0095)
    girdle = _proud_belt(f'{gid_t}_girdle', WAIST - 0.046, WAIST + 0.026, _p_spondylus(), [tunic], clearance=0.0088)
    entries.append(_assemble(gid_t, 'Kimr Telyn Feather Mantle & Labyrinth Tunic', 'torso',
                             [tunic, slv, capelet, girdle]))

    gid_b = f'kimr_{sex}_story_bundle'
    entries.append(_assemble(gid_b, 'Kimr Telyn Carved-Bone Telling Bundle', 'back',
                             _back_story_bundle(gid_b, _p_buckskin('buck', 'madder'),
                                                P('ivory', 0.04, fabric='armor.osteoderm.scute'),
                                                _p_buckskin('smokebuck', 'oasisturq'))))

    gid_g = f'kimr_{sex}_shell_cuffs'
    cuff_p = P('smokebuck', 0.05, [
        B('top', 0.0, 0.020, 'solid', 'oasisturq'),
        B('bottom', 0.0, 0.020, 'solid', 'coral'),
    ], [PN(0.15, 0.85, 'kimr_spondylus_mosaic', 'coral', 'oasisturq', 0.14)], fabric='leather.buckskin')
    entries.append(_assemble(gid_g, 'Kimr Spondylus & Turquoise Mosaic Cuffs', 'gloves',
                             _bracers(gid_g, cuff_p, f0=0.60, f1=0.92)))

    gid_l = f'kimr_{sex}_teller_kilt'
    entries.append(_assemble(gid_l, 'Kimr Telyn Labyrinth Dance Kilt', 'legs',
                             _kilt(gid_l, tunic_p, _p_spondylus(), z_bot=KNEE + 0.05, flare=0.055), legged=False))

    gid_f = f'kimr_{sex}_buckskin_moccasins'
    entries.append(_assemble(gid_f, 'Kimr Smoked-Buckskin Mosaic Moccasins', 'feet',
                             boots(gid_f, P('umber', 0.06, fabric='leather.buckskin'),
                                   _p_buckskin('smokebuck', 'oasisturq'), top=0.34, wraps=2,
                                   wrap_paint=_p_spondylus(), ease_top=0.007)))
    return entries


def _build_tier_hero_dwsgr(sex, body_id):
    """Hero Dancer (M: Hirw two-horn case-mask + paho) / Matrilineal Mask-Carrier (F: tablita + carried Hirw)."""
    set_body(body_id)
    TOP, WAIST, KNEE = core.TOP, core.WAIST, core.KNEE
    entries = []

    if sex == 'm':
        gid_h = 'kimr_m_hirw_dwsgr'
        cyl_p = P('oasisturq', 0.05, [
            B('top', 0.0, 0.025, 'solid', 'jusschalk'),
            B('bottom', 0.0, 0.032, 'kimr_madder_labyrinth', 'jusschalk', 'madder'),
        ], [PN(0.0, 1.0, 'kimr_spondylus_mosaic', 'ochre', 'oasisturq', 0.14)], fabric='leather.buckskin')
        top_p = P('jusschalk', 0.04, fabric='leather.buckskin')
        ruff_p = P('pine', 0.06, [B('bottom', 0.0, 0.024, 'trim_feather_fringe', 'deepgreen', 'pine')],
                   fabric='plumage.contour.corvid')
        horn_p = P('soot', 0.04, [B('top', 0.0, 0.024, 'solid', 'oasisturq')], fabric='armor.osteoderm.scute')
        parts_h = _case_mask(gid_h, cyl_p, top_p, ruff_p, horns=(horn_p, 0.16, 0.026, 0.006, 1.0))
        entries.append(_assemble(gid_h, 'Kimr Two-Horn Hirw Case-Mask', 'head', parts_h,
                                 covers_hair=True, covers_face=True))

        gid_b = 'kimr_m_prayer_sticks'
        entries.append(_assemble(gid_b, 'Kimr Feathered Paho Prayer-Stick Bundle', 'back',
                                 _back_prayer_sticks(gid_b, _p_buckskin('buck', 'oasisturq'))))
    else:
        gid_h = 'kimr_f_turq_whorl_crown'
        parts_h = _tablita_crown(gid_h, P('madder', 0.05, fabric=WOOL),
                                 _p_spondylus('oasisturq', 'coral'),
                                 _p_spondylus('oasisturq', 'jusschalk'))
        entries.append(_assemble(gid_h, 'Kimr Turquoise & Spondylus Tablita Crown', 'head', parts_h,
                                 covers_hair=False, covers_face=False))

        gid_b = 'kimr_f_carried_hirw'
        entries.append(_assemble(gid_b, 'Kimr Matrilineal Carried Hirw Mask', 'back',
                                 _back_carried_hirw(gid_b, _p_buckskin('buck', 'madder'))))

    # TORSO: Single-wall collar-yoked glyptodont osteoderm scute cuirass (ZERO competing inner chest tube!)
    gid_t = f'kimr_{sex}_scute_cuirass'
    tunic_p = _p_labyrinth('madder', 'jusschalk')
    cuirass_p = P('bone', 0.06, [
        B('top', 0.0, 0.080, 'kimr_madder_labyrinth', 'jusschalk', 'madder'),
        B('bottom', 0.0, 0.060, 'kimr_madder_labyrinth', 'jusschalk', 'madder'),
    ], [
        PN(0.14, 0.84, 'osteoderm_scute', 'umber', 'bone', 0.16),
    ], fabric='armor.osteoderm.scute')
    cuirass = torso_tube(f'{gid_t}_cuirass', WAIST - 0.060, TOP + 0.006, ease=0.023, paint=cuirass_p, rows=16, n=44)
    slv = sleeves(gid_t, 0.36, 0.020, tunic_p)
    _pre_expand_trunk_for_sleeves(cuirass, slv)
    yoke = _proud_shawl(f'{gid_t}_yoke', 0.16, _p_osteoderm('ivory', 'oasisturq'), [cuirass] + slv,
                        drop=0.085, scallop=0.08, clearance=0.0095)
    girdle = _proud_belt(f'{gid_t}_girdle', WAIST - 0.046, WAIST + 0.026, _p_spondylus(), [cuirass], clearance=0.0088)
    pauld_l = pauldron(f'{gid_t}_pauld_L', L, _p_osteoderm('bone', 'madder'), reach=0.28, ease=0.025)
    pauld_r = pauldron(f'{gid_t}_pauld_R', R, _p_osteoderm('bone', 'madder'), reach=0.28, ease=0.025)
    entries.append(_assemble(gid_t, 'Kimr Glyptodont Osteoderm Scute Cuirass', 'torso',
                             [cuirass, slv, yoke, girdle, pauld_l, pauld_r]))

    gid_g = f'kimr_{sex}_bone_vambraces'
    vam_p = P('bone', 0.06, [
        B('top', 0.0, 0.022, 'solid', 'madder'),
        B('bottom', 0.0, 0.022, 'solid', 'madder'),
    ], [PN(0.0, 1.0, 'osteoderm_scute', 'umber', 'bone', 0.16)], fabric='armor.osteoderm.scute')
    entries.append(_assemble(gid_g, 'Kimr Carved Bone-Splint Vambraces', 'gloves',
                             _bracers(gid_g, vam_p, f0=0.50, f1=0.92)))

    gid_l = f'kimr_{sex}_dance_kilt'
    dance_p = P('madder', 0.05, [
        B('bottom', 0.0, 0.055, 'kimr_spondylus_mosaic', 'coral', 'oasisturq'),
        B('top', 0.0, 0.024, 'solid', 'jusschalk'),
    ], [PN(0.0, 1.0, 'kimr_madder_labyrinth', 'jusschalk', 'madder', 0.16)], fabric=WOOL)
    entries.append(_assemble(gid_l, 'Kimr Ceremonial Labyrinth Dance Kilt', 'legs',
                             _kilt(gid_l, dance_p, _p_spondylus(), z_bot=KNEE + 0.05, flare=0.058), legged=False))

    gid_f = f'kimr_{sex}_dance_moccasins'
    entries.append(_assemble(gid_f, 'Kimr Ankle-Wrapped Dance Moccasins', 'feet',
                             boots(gid_f, P('umber', 0.06, fabric='leather.buckskin'),
                                   _p_buckskin('buck', 'madder'), top=0.38, wraps=3,
                                   wrap_paint=P('jusschalk', 0.04, fabric=COTTON), ease_top=0.007)))
    return entries


def _build_tier_hero_hemr(sex, body_id):
    """Sloth-Claw Heavy Canyon Warden."""
    set_body(body_id)
    TOP, WAIST, KNEE = core.TOP, core.WAIST, core.KNEE
    entries = []

    gid_h = f'kimr_{sex}_hirw_hemr'
    cyl_p = P('soot', 0.06, [
        B('top', 0.0, 0.026, 'solid', 'madder'),
        B('bottom', 0.0, 0.032, 'solid', 'terracotta'),
    ], [PN(0.0, 1.0, 'kimr_madder_labyrinth', 'terracotta', 'soot', 0.14)], fabric='leather.buckskin')
    parts_h = _case_mask(gid_h, cyl_p, P('madder', 0.05, fabric='leather.buckskin'),
                         _p_sloth_pelt(), tusks=True,
                         eye_paint=P('ochre', 0.04, fabric=COTTON),
                         mouth_paint=P('terracotta', 0.04, fabric='wood.painted'))
    entries.append(_assemble(gid_h, 'Kimr Hemr Soot & Ochre Case-Mask', 'head', parts_h,
                             covers_hair=True, covers_face=True))

    gid_t = f'kimr_{sex}_sloth_pelt_harness'
    tunic_p = _p_labyrinth('terracotta', 'jusschalk')
    pelt_p = _p_sloth_pelt()
    tunic = torso_tube(f'{gid_t}_tunic', WAIST - 0.060, TOP + 0.006, ease=0.021, paint=tunic_p, rows=16, n=44)
    slv = sleeves(gid_t, 0.42, 0.020, tunic_p)
    _pre_expand_trunk_for_sleeves(tunic, slv)
    pelt = _proud_shawl(f'{gid_t}_pelt', 0.13, pelt_p, [tunic] + slv, drop=0.098, scallop=0.08, clearance=0.0105)
    harness = _proud_crossed_sash(f'{gid_t}_harness', _p_buckskin('smokebuck', 'madder'), [tunic, pelt] + slv,
                                  width=0.058, clearance=0.0110)
    girdle = _proud_belt(f'{gid_t}_girdle', WAIST - 0.046, WAIST + 0.026, _p_buckskin('madder', 'bone'),
                         [tunic, harness], clearance=0.0088)
    pauld_l = pauldron(f'{gid_t}_pauld_L', L, pelt_p, reach=0.34, ease=0.026)
    pauld_r = pauldron(f'{gid_t}_pauld_R', R, pelt_p, reach=0.34, ease=0.026)
    entries.append(_assemble(gid_t, 'Kimr Ground-Sloth Pelt & Bone Harness', 'torso',
                             [tunic, slv, pelt, harness, girdle, pauld_l, pauld_r]))

    gid_b = f'kimr_{sex}_trophy_scapula'
    entries.append(_assemble(gid_b, 'Kimr Ground-Sloth Trophy Scapula', 'back',
                             _back_trophy_scapula(gid_b, _p_buckskin('smokebuck', 'madder'))))

    gid_g = f'kimr_{sex}_sloth_claws'
    entries.append(_assemble(gid_g, 'Kimr Sloth-Hide Bone-Claw Gauntlets', 'gloves',
                             _sloth_claw_gauntlets(gid_g)))

    gid_l = f'kimr_{sex}_warden_kilt'
    wk_p = leathery(P('smokebuck', 0.06, [
        B('bottom', 0.0, 0.050, 'osteoderm_scute', 'umber', 'bone'),
        B('top', 0.0, 0.020, 'solid', 'madder'),
    ], fabric='leather.buckskin'))
    entries.append(_assemble(gid_l, 'Kimr Osteoderm-Bordered Canyon Kilt', 'legs',
                             _kilt(gid_l, wk_p, _p_buckskin('madder', 'bone'), z_bot=KNEE + 0.04, flare=0.055),
                             legged=False))

    gid_f = f'kimr_{sex}_warden_boots'
    entries.append(_assemble(gid_f, 'Kimr Wrapped Buckskin Canyon Boots', 'feet',
                             boots(gid_f, P('soot', 0.06, fabric='leather.buckskin'),
                                   _p_buckskin('smokebuck', 'madder'), top=0.72, wraps=3,
                                   wrap_paint=_p_buckskin('buck', 'soot'), ease_top=0.007)))
    return entries


def _build_tier_clown(sex, body_id):
    """Sacred Mudhead / *Klown*."""
    set_body(body_id)
    TOP, WAIST, KNEE = core.TOP, core.WAIST, core.KNEE
    entries = []

    gid_h = f'kimr_{sex}_clown_horncap'
    mud_p = P('clay', 0.06, [
        B('top', 0.0, 0.024, 'solid', 'jusschalk'),
        B('bottom', 0.0, 0.024, 'solid', 'soot'),
    ], fabric='cloth.cotton.coarse')
    husk_p = P('jusschalk', 0.05, [B('top', 0.0, 0.020, 'solid', 'soot')], fabric='cloth.cotton.coarse')
    parts_h = _case_mask(gid_h, mud_p, mud_p, P('soot', 0.05, fabric=COTTON),
                         horns=(husk_p, 0.14, 0.032, 0.014, 0.7),
                         eye_paint=P('jusschalk', 0.03, fabric=COTTON),
                         mouth_paint=P('soot', 0.04, fabric=COTTON))
    entries.append(_assemble(gid_h, 'Kimr Sacred Mudhead Horned Mask', 'head', parts_h,
                             covers_hair=True, covers_face=True))

    # TORSO: Soot & kaolin horizontal ring-painted cotton tunic (`TOP + 0.008` down to `WAIST - 0.060`) + neck yoke + gourd belt
    gid_t = f'kimr_{sex}_clown_stripes'
    stripe_p = P('jusschalk', 0.05, [
        B('top', 0.0, 0.035, 'solid', 'soot'),
        B('bottom', 0.0, 0.035, 'solid', 'soot'),
        B('mid', 0.0, 0.040, 'solid', 'soot'),
    ], fabric='cloth.cotton.coarse')
    tunic = torso_tube(f'{gid_t}_tunic', WAIST - 0.060, TOP + 0.008, ease=0.022, paint=stripe_p, rows=16, n=44)
    slv = sleeves(gid_t, 0.48, 0.020, stripe_p)
    _pre_expand_trunk_for_sleeves(tunic, slv)
    neck_yoke = _proud_shawl(f'{gid_t}_neckwrap', 0.11, P('soot', 0.05, [B('bottom', 0.0, 0.018, 'solid', 'jusschalk')], fabric=COTTON),
                             [tunic] + slv, drop=0.072, scallop=0.0, clearance=0.0090)
    girdle = _proud_belt(f'{gid_t}_girdle', WAIST - 0.046, WAIST + 0.026,
                         P('soot', 0.05, [B('top', 0.0, 0.014, 'solid', 'ochre')], fabric=COTTON),
                         [tunic], clearance=0.0088)
    parts_t = [tunic, slv, neck_yoke, girdle]
    gourd_p = P('ochre', 0.05, fabric='wood.painted')
    for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
        d = np.array([sgn * 0.82, -0.57, 0.0])
        d /= np.linalg.norm(d)
        pt_g = _host_anchor(girdle, np.array([sgn * 0.14, -0.09, WAIST - 0.01]))
        g_blob = blob(f'{gid_t}_gourd_{tag}', pt_g + d * 0.008 + np.array([0.0, 0.0, -0.010]),
                      (0.030, 0.026, 0.038), gourd_p, out=d)
        parts_t.append(g_blob)
    entries.append(_assemble(gid_t, 'Kimr Klown Soot & Kaolin Striped Tunic', 'torso', parts_t))

    gid_b = f'kimr_{sex}_clown_bundle'
    entries.append(_assemble(gid_b, 'Kimr Klown Yucca-Net Gourd Bundle', 'back',
                             _back_clown_bundle(gid_b, P('oat', 0.05, fabric='straw.reed.plaited'))))

    gid_g = f'kimr_{sex}_clown_bands'
    entries.append(_assemble(gid_g, 'Kimr Klown Striped Wrist Bands', 'gloves',
                             _bracers(gid_g, stripe_p, f0=0.68, f1=0.93)))

    gid_l = f'kimr_{sex}_clown_loincloth'
    entries.append(_assemble(gid_l, 'Kimr Klown Striped Loincloth Kilt', 'legs',
                             _kilt(gid_l, stripe_p, P('soot', 0.05, fabric=COTTON),
                                   z_bot=KNEE + 0.06, flare=0.052), legged=False))

    gid_f = f'kimr_{sex}_clown_sandals'
    entries.append(_assemble(gid_f, 'Kimr Klown Yucca Sandals', 'feet',
                             sandal(gid_f, P('clay', 0.06, fabric='straw.reed.plaited'),
                                    P('jusschalk', 0.04, fabric='straw.reed.plaited'), guard=True, laces=2)))
    return entries


def _build_tier_bogi(sex, body_id):
    """Bogi Ogre Discipline Enforcer."""
    set_body(body_id)
    TOP, WAIST, KNEE = core.TOP, core.WAIST, core.KNEE
    entries = []

    gid_h = f'kimr_{sex}_bogi_mask'
    cyl_p = P('soot', 0.05, [
        B('top', 0.0, 0.025, 'solid', 'madder'),
        B('bottom', 0.0, 0.028, 'solid', 'madder'),
    ], fabric='leather.buckskin')
    parts_h = _case_mask(gid_h, cyl_p, P('soot', 0.05, fabric='leather.buckskin'),
                         _p_crow_feathers(), snout=True,
                         eye_paint=P('jusschalk', 0.03, fabric='beads.glass'),
                         mouth_paint=P('madder', 0.05, fabric='wood.painted'))
    entries.append(_assemble(gid_h, 'Kimr Bogi Toothed-Snout Ogre Mask', 'head', parts_h,
                             covers_hair=True, covers_face=True))

    gid_t = f'kimr_{sex}_bogi_mantle'
    tunic_p = P('soot', 0.06, [
        B('bottom', 0.0, 0.045, 'kimr_madder_labyrinth', 'madder', 'soot'),
        B('top', 0.0, 0.020, 'solid', 'madder'),
    ], fabric=WOOL)
    feath_p = _p_crow_feathers()
    tunic = torso_tube(f'{gid_t}_tunic', WAIST - 0.060, TOP + 0.006, ease=0.021, paint=tunic_p, rows=16, n=44)
    slv = sleeves(gid_t, 0.46, 0.020, tunic_p)
    _pre_expand_trunk_for_sleeves(tunic, slv)
    mantle = _proud_shawl(f'{gid_t}_mantle', 0.22, feath_p, [tunic] + slv, drop=0.125, scallop=0.14, clearance=0.0095)
    girdle = _proud_belt(f'{gid_t}_girdle', WAIST - 0.046, WAIST + 0.026,
                         P('madder', 0.05, [B('bottom', 0.0, 0.015, 'solid', 'soot')], fabric=WOOL),
                         [tunic], clearance=0.0088)
    entries.append(_assemble(gid_t, 'Kimr Bogi Crow-Feather Mantle & Tunic', 'torso',
                             [tunic, slv, mantle, girdle]))

    gid_b = f'kimr_{sex}_bogi_basket'
    entries.append(_assemble(gid_b, 'Kimr Bogi Coiled-Reed Burden-Basket', 'back',
                             _back_bogi_basket(gid_b, _p_buckskin('soot', 'madder'))))

    gid_g = f'kimr_{sex}_bogi_wraps'
    entries.append(_assemble(gid_g, 'Kimr Bogi Soot-Dyed Forearm Wraps', 'gloves',
                             _bracers(gid_g, _p_buckskin('soot', 'madder'), f0=0.54, f1=0.92)))

    gid_l = f'kimr_{sex}_bogi_kilt'
    entries.append(_assemble(gid_l, 'Kimr Bogi Soot & Madder Ogre Kilt', 'legs',
                             _kilt(gid_l, tunic_p, P('madder', 0.05, fabric=WOOL),
                                   z_bot=KNEE + 0.04, flare=0.055), legged=False))
    return entries


def _build_tier_hawrog(sex, body_id):
    """Crisis War-Leader (*Awrog*) — megafauna skull war-helm, single-wall osteoderm panoply & bone war-standard."""
    set_body(body_id)
    TOP, CHEST, WAIST, KNEE = core.TOP, core.CHEST, core.WAIST, core.KNEE
    entries = []

    # HEAD: Procedural Awrog Megafauna Skull & Turquoise Mosaic War-Helm (`f_low=0.14` rear skull wrap)
    gid_h = f'kimr_{sex}_hawrog_skullhelm'
    entries.append(_assemble(gid_h, 'Kimr Awrog Megafauna Skull & Turquoise Mosaic War-Helm', 'head',
                             _hawrog_skullhelm(gid_h), covers_hair=True, covers_face=False))

    # TORSO: Single-wall collar-yoked glyptodont osteoderm & spondylus inlaid war-cuirass (ZERO competing inner chest tube!)
    gid_t = f'kimr_{sex}_hawrog_panoply'
    tunic_p = _p_labyrinth('madder', 'jusschalk')
    cuirass_p = P('ivory', 0.06, [
        B('top', 0.0, 0.080, 'kimr_madder_labyrinth', 'jusschalk', 'madder'),
        B('bottom', 0.0, 0.060, 'kimr_spondylus_mosaic', 'coral', 'oasisturq'),
    ], [
        PN(0.14, 0.84, 'osteoderm_scute', 'umber', 'ivory', 0.16),
    ], fabric='armor.osteoderm.scute')
    mosaic_p = _p_spondylus('oasisturq', 'coral')
    cuirass = torso_tube(f'{gid_t}_cuirass', WAIST - 0.060, TOP + 0.006, ease=0.024, paint=cuirass_p, rows=16, n=44)
    slv = sleeves(gid_t, 0.45, 0.020, tunic_p)
    _pre_expand_trunk_for_sleeves(cuirass, slv)
    gorget = _proud_shawl(f'{gid_t}_gorget', 0.17, mosaic_p, [cuirass] + slv, drop=0.092, scallop=0.10, clearance=0.0095)
    girdle = _proud_belt(f'{gid_t}_girdle', WAIST - 0.046, WAIST + 0.026, mosaic_p, [cuirass], clearance=0.0088)
    pauld_l = pauldron(f'{gid_t}_pauld_L', L, _p_crow_feathers(), reach=0.35, ease=0.026)
    pauld_r = pauldron(f'{gid_t}_pauld_R', R, _p_crow_feathers(), reach=0.35, ease=0.026)
    parts_t = [cuirass, slv, gorget, girdle, pauld_l, pauld_r]

    # Turquoise & spondylus pectoral medallion seated flush on front cuirass
    cf_anc = _host_anchor([cuirass, gorget], np.array([0.0, -0.17, CHEST - 0.02]))
    parts_t.append(rosette(f'{gid_t}_pectoral', cf_anc + np.array([0.0, -0.004, 0.0]),
                           np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]),
                           0.036, mosaic_p, n=14, thick=0.010))

    # Flaked obsidian war-tally blades anchored directly outside left hip of proud girdle
    d_l = np.array([-0.88, -0.46, 0.0])
    d_l /= np.linalg.norm(d_l)
    pt_l = _host_anchor(girdle, np.array([-0.14, -0.07, WAIST - 0.01]))
    obs_p = _p_obsidian()
    for bi in range(2):
        p0 = pt_l + d_l * 0.006 + np.array([0.0, bi * 0.022 - 0.010, 0.004])
        p1 = p0 + np.array([-0.010, -0.006, -0.095])
        parts_t.append(horn(f'{gid_t}_obsidian_{bi}', [p0, p1], 0.014, 0.003, obs_p,
                            n=6, rows=5, rigid_joint='Spine1'))
    entries.append(_assemble(gid_t, 'Kimr Awrog Osteoderm & Spondylus War-Panoply', 'torso', parts_t))

    gid_b = f'kimr_{sex}_hawrog_standard'
    entries.append(_assemble(gid_b, 'Kimr Awrog Bone & Crow-Feather War-Standard', 'back',
                             _back_hawrog_standard(gid_b, _p_buckskin('smokebuck', 'oasisturq'))))

    gid_l = f'kimr_{sex}_hawrog_tassets'
    tasset_p = P('bone', 0.06, [
        B('bottom', 0.0, 0.055, 'kimr_madder_labyrinth', 'jusschalk', 'madder'),
        B('top', 0.0, 0.025, 'kimr_spondylus_mosaic', 'coral', 'oasisturq'),
    ], [PN(0.0, 1.0, 'osteoderm_scute', 'umber', 'bone', 0.16)], fabric='armor.osteoderm.scute')
    entries.append(_assemble(gid_l, 'Kimr Awrog Osteoderm War-Tassets', 'legs',
                             _kilt(gid_l, tasset_p, mosaic_p, z_bot=KNEE + 0.03, flare=0.058), legged=False))
    return entries


# ===========================================================================================================
# OUTFIT MATRIX, PEOPLES ENTRY & MODULE ENTRYPOINT
# ===========================================================================================================
def _outfits_for_sex(sex):
    outfits = {
        'keeper': {
            'head': 'kimr_m_headband' if sex == 'm' else 'kimr_f_basket_cap',
            'torso': 'kimr_m_keeper_strap' if sex == 'm' else 'kimr_f_manta_dress',
            'back': f'kimr_{sex}_sloth_quiver',
            'gloves': f'kimr_{sex}_rawhide_bracer',
            'legs': 'kimr_m_breechclout' if sex == 'm' else 'kimr_f_manta_leggings',
            'feet': f'kimr_{sex}_yucca_sandals',
        },
        'first_keeper': {
            'torso': f'kimr_{sex}_vigil_shawl',
            'legs': f'kimr_{sex}_vigil_kilt',
            'feet': f'kimr_{sex}_vigil_sandals',
        },
        'teller': {
            'head': f'kimr_{sex}_teller_diadem',
            'torso': f'kimr_{sex}_teller_mantle',
            'back': f'kimr_{sex}_story_bundle',
            'gloves': f'kimr_{sex}_shell_cuffs',
            'legs': f'kimr_{sex}_teller_kilt',
            'feet': f'kimr_{sex}_buckskin_moccasins',
        },
        'hero_dwsgr': {
            'head': 'kimr_m_hirw_dwsgr' if sex == 'm' else 'kimr_f_turq_whorl_crown',
            'torso': f'kimr_{sex}_scute_cuirass',
            'back': 'kimr_m_prayer_sticks' if sex == 'm' else 'kimr_f_carried_hirw',
            'gloves': f'kimr_{sex}_bone_vambraces',
            'legs': f'kimr_{sex}_dance_kilt',
            'feet': f'kimr_{sex}_dance_moccasins',
        },
        'hero_hemr': {
            'head': f'kimr_{sex}_hirw_hemr',
            'torso': f'kimr_{sex}_sloth_pelt_harness',
            'back': f'kimr_{sex}_trophy_scapula',
            'gloves': f'kimr_{sex}_sloth_claws',
            'legs': f'kimr_{sex}_warden_kilt',
            'feet': f'kimr_{sex}_warden_boots',
            'hold': {
                'R': 'msh_talovolci_gallic_spear',
                'L': 'msh_talovolci_oblong_shield',
            },
        },
        'clown': {
            'head': f'kimr_{sex}_clown_horncap',
            'torso': f'kimr_{sex}_clown_stripes',
            'back': f'kimr_{sex}_clown_bundle',
            'gloves': f'kimr_{sex}_clown_bands',
            'legs': f'kimr_{sex}_clown_loincloth',
            'feet': f'kimr_{sex}_clown_sandals',
        },
        'bogi': {
            'head': f'kimr_{sex}_bogi_mask',
            'torso': f'kimr_{sex}_bogi_mantle',
            'back': f'kimr_{sex}_bogi_basket',
            'gloves': f'kimr_{sex}_bogi_wraps',
            'legs': f'kimr_{sex}_bogi_kilt',
            'feet': f'kimr_{sex}_dance_moccasins',
            'hold': {
                'R': 'msh_eternian_kanabo',
            },
        },
        'hawrog': {
            'head': f'kimr_{sex}_hawrog_skullhelm',
            'torso': f'kimr_{sex}_hawrog_panoply',
            'back': f'kimr_{sex}_hawrog_standard',
            'gloves': f'kimr_{sex}_bone_vambraces',
            'legs': f'kimr_{sex}_hawrog_tassets',
            'feet': f'kimr_{sex}_warden_boots',
            'hold': {
                'R': 'msh_talovolci_la_tene_long_sword',
                'L': 'msh_talovolci_hexagonal_shield',
            },
        },
    }
    return outfits


def build_kimr_peoples_entry():
    return {
        'id': 'kimr',
        'name': 'Kimr (Labyrinth Canyon)',
        'note': (
            'Ancestral Pueblo / Hopi-Zuni × Neolithic Welsh megafauna-herders of the Labyrinth. '
            'Strict zero-metal material law: glyptodont osteoderms, megafauna bone/scapula, flaked obsidian, '
            'coiled reed basketry, yucca cordage, mountain-goat wool, wild-turkey/crow feathers, '
            'kaolin/madder/ochre/soot pigments, and turquoise + spiny-oyster shell mosaic.'
        ),
        'ancestry': {'african': [0.05, 0.15], 'asian': [0.55, 0.75], 'caucasian': [0.15, 0.35]},
        'skin': ['#c7936e', '#ae7854', '#94613f', '#7a4d30'],
        'hair': ['#121010', '#1c1714', '#261e19'],
        'eyes': ['#24160e', '#382214', '#4d301c'],
        'grey': 0.35,
        'beard': 0.15,
        'styles': {
            'male': ['long01', 'braid01', 'ponytail01', 'fourstrandbraid', 'Short_Hair_B'],
            'female': ['long01', 'braid01', 'elvs_double_mh_braid', 'fourstrandbraid', 'fhair01'],
        },
        'tiers': KIMR_TIER_SHARES,
        'tier_labels': KIMR_TIER_LABELS,
        'outfits': {
            'male': _outfits_for_sex('m'),
            'female': _outfits_for_sex('f'),
        },
    }


def build_kimr_kit():
    """Compile all 8 Kimr tiers across `mpfb_male` and `mpfb_female`."""
    entries = []
    builders = (
        _build_tier_keeper,
        _build_tier_first_keeper,
        _build_tier_teller,
        _build_tier_hero_dwsgr,
        _build_tier_hero_hemr,
        _build_tier_clown,
        _build_tier_bogi,
        _build_tier_hawrog,
    )
    for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
        for fn in builders:
            entries.extend(fn(sex, body_id))
    return entries


def main():
    t0 = time.perf_counter()
    kit_entries = build_kimr_kit()
    peoples_entry = build_kimr_peoples_entry()
    manifest_path = CULTURES_DIR / 'kimr_manifest.json'
    manifest_path.write_text(json.dumps({
        'culture': 'kimr',
        'kit_entries': kit_entries,
        'peoples_entry': peoples_entry,
    }, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = sum(1 for e in kit_entries if e['_body'] == 'mpfb_male')
    n_f = sum(1 for e in kit_entries if e['_body'] == 'mpfb_female')
    print(f'Successfully built {len(kit_entries)} Kimr pieces ({n_m} male, {n_f} female) across 8 tiers in {dt:.2f}s.')


if __name__ == '__main__':
    main()
