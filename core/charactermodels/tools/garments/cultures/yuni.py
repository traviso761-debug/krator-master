"""Yuni Wardrobe Kit (`yuni`, Tiers 1–8) + Shared Yuni Geometry Helpers + Re-Homed Abyssal Helpers.

Implements Yuni cultural tiers 1–8 across BOTH `mpfb_male` (`m`) and `mpfb_female` (`f`) at 100% M/F parity:
1. `peasant`   — Outback Jackaroo & Bush-Hand (Cork-Hat Stockman)
2. `trade`     — Caravan Drover & Station Factor (Oilskin Duster & Goggles)
3. `trooper`   — Light-Horse Trooper (Butternut & Tan Slouch-Hat Cavalry)
4. `geomancer` — Alchemical Geomancer (Pith-Helmet Ley-Scanner Explorer)
5. `noble`     — UNIV. Convocation Fellow (Trencadis Hood & Mortarboard)
6. `emmo`      — High Emmo / Emeritus Court (Hyperboloid Crown Regalia)
7. `sentinel`  — Outer-Wall Sentinel (Butte-Gate Warden — M+F Verdigris Dome-Helm, Split Heraldic Surcoat & Gauntlets)
8. `breacher`  — Vault-Breacher (Hazmat Salvage Corps — M+F Sealed Dive-Helm, Stencilled Hazmat Greatcoat, Gauntlets & Boots)

Also coordinates with `build_yuni_military.py` (Tiers 9–13) to emit `tools/garments/cultures/yuni_manifest.json`
(leaving Tier 14 `yuni_hero_qiblai_legate` Meshy hero untouched).
"""
import copy
import json
import math
import os
import time
from pathlib import Path

os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
os.environ.setdefault('MKL_NUM_THREADS', '1')
os.environ.setdefault('OMP_NUM_THREADS', '1')

import numpy as np
from scipy.spatial import cKDTree

from .. import core
from ..core import (
    Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame,
    surface_out, chest_front, ring_points, smooth_push, assemble_garment,
)
from ..paint import P, B, PN, C
from ..types.torso import torso_tube, collar, stand_collar, collar_disc, cape, band, pauldron
from ..types.limbs import limb_tube, sleeve, sleeves, trousers, full_gloves
from ..types.footwear import boots, sandal
from ..types.headgear import head_landmarks_exact, head_rings, brim, tower_hat, fan, horn
from ..types.accoutrements import (
    flap, blob, pouch_belt, button_row, strap, tube, tassel, rosette,
)

CULTURES_DIR = Path(__file__).resolve().parent
ROOT = CULTURES_DIR.parents[2]
BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)


# ===========================================================================================================
# SHARED ZERO-BLEED GEOMETRY & SKINNING HELPERS (Used by `yuni.py` and `build_yuni_military.py`)
# ===========================================================================================================
def yuni_assemble(gid, label, slot, culture, parts, covers_hair=False, covers_face=False, open_torso=False, legged=False):
    """Flatten `parts`, invoke `core.assemble_garment`, and stamp `_body` & `made_by='garments'`."""
    flat = []
    for item in parts:
        if isinstance(item, (list, tuple)):
            flat.extend(x for x in item if x is not None)
        elif item is not None:
            flat.append(item)
    ent = assemble_garment(
        gid, label, slot, culture, flat,
        covers_hair=covers_hair, covers_face=covers_face,
        open_torso=open_torso, legged=legged,
    )
    ent['_body'] = core.BODY_ID
    ent['made_by'] = 'garments'
    ent['culture'] = culture
    if covers_face:
        ent['covers_face'] = True
    if open_torso:
        ent['open_torso'] = True
    return ent


def dense_surface_pts(host_parts):
    """Build dense subdivided vertex + edge + interior sample cloud across host `Part` grids."""
    if host_parts is None:
        return None
    if not isinstance(host_parts, (list, tuple)):
        host_parts = [host_parts]
    chunks = []
    for hp in host_parts:
        if isinstance(hp, (list, tuple)):
            sub = dense_surface_pts(hp)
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


def snap_on_part(host_part, target_pt, out_push=0.004):
    """Snap a 3D point onto the nearest subdivided surface point of `host_part` plus outward push."""
    pts = dense_surface_pts(host_part)
    if pts is None or not len(pts):
        pts = host_part.P.reshape(-1, 3)
    idx = int(np.argmin(np.linalg.norm(pts - np.asarray(target_pt, float), axis=1)))
    p = pts[idx].copy()
    c_ax = spine_at(min(max(float(p[2]), 0.50), core.TOP)) if p[2] < core.NECK[2] + 0.04 else J('Head')
    d_out = np.array([p[0] - c_ax[0], p[1] - c_ax[1], 0.0], dtype=np.float64)
    nrm = float(np.linalg.norm(d_out))
    if nrm > 1e-6:
        d_out /= nrm
    else:
        d_out = np.array([0.0, -1.0, 0.0], dtype=np.float64)
    return p + d_out * float(out_push), d_out


def pre_expand_trunk_for_sleeves(trunk_pt, slv_parts):
    """Pre-apply `assemble_garment`'s sleeve-root tuck & armscye expansion to `trunk_pt` BEFORE conforming overlays."""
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
                if abs(float(mp_pt[0])) >= 0.085 and float(mp_pt[2]) >= SHOULDER - 0.058:
                    d_s, idx_s = slv_tree.query(mp_pt)
                    if float(d_s) < 0.042:
                        sp_v = slv_med[int(idx_s)]
                        c2 = spine_at(min(float(mp_pt[2]), TOP))[:2]
                        dx_m, dy_m = float(mp_pt[0] - c2[0]), float(mp_pt[1] - c2[1])
                        r_m_cur = math.hypot(dx_m, dy_m)
                        r_s_cur = math.hypot(float(sp_v[0] - c2[0]), float(sp_v[1] - c2[1]))
                        if r_m_cur < r_s_cur + 0.0125 and r_m_cur > 1e-6:
                            scale_m = (r_s_cur + 0.0125) / r_m_cur
                            trunk_pt.P[r_m_i, c_m_i, 0] = c2[0] + dx_m * scale_m
                            trunk_pt.P[r_m_i, c_m_i, 1] = c2[1] + dy_m * scale_m
                        if abs(dy_m) < 0.078 and float(mp_pt[2]) < float(sp_v[2]) + 0.0085:
                            trunk_pt.P[r_m_i, c_m_i, 2] = float(sp_v[2]) + 0.0085


def tapered_sleeves(gid, end, ease, paint, ease_end=0.0088, rows=12, n=24, rmax=0.135):
    """Tapered sleeves (`0.017 -> 0.0088` at wrist) with deep shoulder tuck (`start_back=0.055`)
    so forearm cuffs and gloves clear them with `SLEEVE_IN_GLOVE == 0 px`."""
    out = []
    for side in (L, R):
        a, e, h = J(side + 'Arm'), J(side + 'ForeArm'), J(side + 'Hand')
        if end == 'elbow':
            path = [a, a + (e - a) * 0.90]
            ee = max(float(ease_end), 0.014)
        elif end == 'wrist':
            path = [a, e, e + (h - e) * 0.84]
            ee = float(ease_end)
        else:
            path = [a, a + (e - a) * float(end)]
            ee = max(float(ease_end), 0.013)
        out.append(limb_tube(
            f'{gid}_sleeve_{side[0]}', None, None, float(ease), paint,
            n=n, rows=rows, ease_end=ee, start_back=0.055,
            path=path, bvh=core.BVH_A, rmax=rmax, role='sleeve', side=side[0],
        ))
    return out


def proud_collar_capelet(name, width, paint, host_parts, drop=0.095, v_point=0.0, clearance=0.0098, scallop=0.0):
    """52-col proud shoulder capelet / degree hood / kerchief clamped medial to acromion
    and conformed `+9.8 mm` proud of `host_parts` with `role='band'` + `no_conform=True`."""
    sh = collar_disc(name, min(float(width), 0.125), paint, drop=min(float(drop), 0.105),
                     rows=9, n=52, scallop=scallop, ease=0.022)
    sh.P[0, :, 2] += 0.006
    sh.P[1, :, 2] += 0.003
    R_s, C_s = sh.P.shape[:2]
    if v_point > 0.0:
        angs = np.linspace(0.0, 2.0 * math.pi, C_s, endpoint=False)
        front_v = np.power(np.clip(-np.cos(angs), 0.0, 1.0), 3.0)
        for r_i in range(1, R_s):
            s_u = r_i / float(R_s - 1)
            sh.P[r_i, :, 2] -= float(v_point) * (s_u ** 1.2) * front_v

    x_acromion = abs(float(J('LeftArm')[0])) - 0.005
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.094 + (x_acromion - 0.094) * (u_r ** 0.75)
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            if abs(px) > x_cap:
                sh.P[r_i, c_i, 0] = math.copysign(x_cap, px)
                c2_cl = spine_at(min(pz, core.TOP))[:2]
                dy_cl = py - float(c2_cl[1])
                if abs(dy_cl) <= 0.068 and pz >= core.SHOULDER - 0.040:
                    ro = np.array([sh.P[r_i, c_i, 0], py, core.TOP + 0.12])
                    hd = first_hit(ro, np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                    if hd is not None:
                        sh.P[r_i, c_i, 2] = (core.TOP + 0.12 - float(hd)) + 0.022

    surf = dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.045]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        for r_i in range(R_s):
            bolster = 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            clr = float(clearance) + bolster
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
                sh.P[r_i, c_i, 2] = min(float(sh.P[r_i, c_i, 2]), core.TOP + 0.008)
        sh.no_conform = True
    sh.cloth = None
    sh.role = 'band'
    sh.rigid_joint = None
    return sh


def proud_crossed_sash(name, paint, host_parts, width=0.054, clearance=0.0118, high=math.pi * 0.45):
    """64-col, 7-row diagonal bandolier/sash seated `+11.8 mm` proud of `host_parts` (`role='band'`, `no_conform=True`)."""
    s = band(name, core.WAIST - 0.020, core.SHOULDER + 0.015, width, 0.032, paint, high=high, rows=7, n=64)
    surf = dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.045]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        for r_i in range(R_s):
            bolster = 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            clr = float(clearance) + bolster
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
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.095]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.44)
                        if ok.any():
                            proj = float((nb_v[ok] @ u_out).max())
                            s.P[r_i, c_i] = c_ref + u_out * (proj + clr)
                px2, py2, pz2 = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                if pz2 < core.TOP - 0.020:
                    dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_xy = np.array([dx / rc, dy / rc])
                        z_m = np.abs(surf[:, 2] - pz2) <= 0.026
                        if z_m.any():
                            tv = surf[z_m]
                            tv_d = tv[:, :2] - c2[None, :]
                            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.36)
                            if sec.any():
                                r_req = float(tv_r[sec].max()) + clr
                                if rc < r_req:
                                    s.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                    s.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
        s.no_conform = True
    s.role = 'band'
    return s


def proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0094):
    """52-col, 7-row waist belt/cummerbund seated `+9.4 mm` proud of `host_parts` (`role='band'`, `no_conform=True`)."""
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
    b_pt = torso_tube(name, z0, z1, 0.034, paint, n=52, rows=7, hull_from=z0, role='band')
    b_pt.cloth = None
    surf = dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.045]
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
                        r_req = float(tv_r[sec].max()) + float(clearance) + bolster
                        b_pt.P[r_i, c_i, 0] = c2[0] + u_dir[0] * r_req
                        b_pt.P[r_i, c_i, 1] = c2[1] + u_dir[1] * r_req
        b_pt.no_conform = True
    b_pt.role = 'band'
    return b_pt


def proud_pouch_belt(gid, belt_paint, pouch_paint, host_parts, z_bot=None, z_top=None, clearance=0.0094):
    """52-col proud waist belt + twin hip utility pouches snapped flush onto the belt (`<= 4 mm` contact)."""
    zb = core.WAIST - 0.044 if z_bot is None else float(z_bot)
    zt = core.WAIST + 0.026 if z_top is None else float(z_top)
    belt_pt = proud_belt(f'{gid}_belt', zb, zt, belt_paint, host_parts, clearance=clearance)
    out = [belt_pt]
    z_mid = 0.5 * (zb + zt)
    c_mid = spine_at(z_mid)
    for k, d_raw in enumerate((np.array([-0.82, -0.57, 0.0]), np.array([0.82, -0.57, 0.0]))):
        d_u = d_raw / np.linalg.norm(d_raw)
        p_surf, d_out = snap_on_part(belt_pt, c_mid + d_u * 0.18, out_push=0.011)
        pch = blob(f'{gid}_pouch{k}', p_surf, (0.064, 0.030, 0.072), pouch_paint, n=10, rows=5, out=d_out, role='trinket')
        pch.no_conform = True
        out.append(pch)
    return out


def proud_hanging_sash_panels(gid, belt_paint, panel_paint, host_parts, z_end, clearance=0.0132):
    """52-col proud obi belt + closed 3D front & rear hanging sash panels (`+13.2 mm` proud outside tunic skirt,
    `role='sash_tail'`, `closed=True`, `no_conform=True` — inherits exact post-cloth barycentric trunk weights!)."""
    zb = core.WAIST - 0.042
    zt = core.WAIST + 0.032
    belt_pt = proud_belt(f'{gid}_obi', zb, zt, belt_paint, host_parts, clearance=0.0096)
    out = [belt_pt]

    surf = dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= 0.32]
    n_rows, n_half = 16, 8
    z_start = core.WAIST - 0.006
    ang_half_w = 0.25
    u_angs = np.linspace(-ang_half_w, ang_half_w, n_half)

    for tag, an_ctr in (('front', math.pi), ('back', 0.0)):
        Q_tail = np.zeros((n_rows, 2 * n_half, 3), dtype=np.float64)
        for ri in range(n_rows):
            v = ri / float(n_rows - 1)
            pz = z_start - (z_start - float(z_end)) * v
            c2 = spine_at(min(pz, core.TOP))[:2]
            w_scale = 0.84 if ri == 0 else (0.96 if ri == n_rows - 1 else (1.0 + 0.08 * v))
            z_m = np.abs(surf[:, 2] - pz) <= 0.026 if (surf is not None and len(surf)) else None
            tv = surf[z_m] if (z_m is not None and z_m.any()) else surf
            tv_d = (tv[:, :2] - c2[None, :]) if (tv is not None and len(tv)) else None
            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1]) if tv_d is not None else None

            r_surf_cols = []
            dirs_cols = []
            for ua in u_angs:
                ang = an_ctr + ua * w_scale
                u_dir = np.array([math.sin(ang), math.cos(ang)], dtype=np.float64)
                r_base = 0.148
                if tv_d is not None and len(tv_d):
                    sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.28)
                    if sec.any():
                        r_base = float(tv_r[sec].max())
                r_surf_cols.append(r_base)
                dirs_cols.append(u_dir)

            r_sm = np.array(r_surf_cols, dtype=np.float64)
            r_sm = np.maximum(r_sm, 0.5 * r_sm + 0.25 * np.roll(r_sm, 1) + 0.25 * np.roll(r_sm, -1))
            for jc in range(n_half):
                u_edg = (jc / float(max(n_half - 1, 1))) - 0.5
                edg_round = math.sqrt(max(0.14, 1.0 - (2.0 * u_edg) ** 2))
                thk = (0.0020 if ri in (0, n_rows - 1) else 0.0030) * edg_round
                r_mid = r_sm[jc] + float(clearance)
                u_dir = dirs_cols[jc]
                Q_tail[ri, jc] = [c2[0] + u_dir[0] * (r_mid + thk), c2[1] + u_dir[1] * (r_mid + thk), pz]
                back_idx = 2 * n_half - 1 - jc
                Q_tail[ri, back_idx] = [c2[0] + u_dir[0] * (r_mid - thk), c2[1] + u_dir[1] * (r_mid - thk), pz]

        t_pt = Part(f'{gid}_sash_tail_{tag}', Q_tail, True, ['body'] * n_rows, panel_paint, role='sash_tail')
        t_pt.no_conform = True
        out.append(t_pt)
    return out


def sealed_full_gloves(gid, cuff_paint, hand_paint, finger_paint=None, f0=0.54, ease=0.017, knuckle_paint=None):
    """Expand gauntlet cuffs `+7.0 mm` outside tapered sleeves (`~15.8 mm` off bare wrist `< 18.0 mm`)
    while sealing distal wrist rim onto `palm` (`SLEEVE_IN_GLOVE == 0 px`)."""
    pts = list(full_gloves(gid, cuff_paint, hand_paint, finger_paint=finger_paint,
                           f0=f0, ease=ease, knuckle_paint=knuckle_paint))
    for pt in pts:
        nm = getattr(pt, 'name', '')
        if '_cuff_' in nm:
            R_c = pt.P.shape[0]
            for r_i in range(R_c):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                if r_i == R_c - 1:
                    pt.P[r_i] = ctr + d * 0.58
                elif r_i == R_c - 2:
                    pt.P[r_i] = ctr + d * ((nrm + 0.0035) / np.maximum(nrm, 1e-6))
                else:
                    pt.P[r_i] = ctr + d * ((nrm + 0.0070) / np.maximum(nrm, 1e-6))
        elif '_palm_' in nm:
            for r_i in (0, 1, 2):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + 0.0035) / np.maximum(nrm, 1e-6))
    return pts


def dorsal_pad(gid, pad_paint, z_offset=-0.015, size=(0.20, 0.042, 0.24), clearance=0.053):
    """Full-footprint `Spine2` dorsal mounting pad seated `clearance = 0.053` off bare back skin."""
    c_sp = spine_at(J('Spine2')[2] + z_offset)
    bp = surface_out(c_sp, BACK_DIR, max(float(clearance), 0.052), bvh=core.BVH_T)
    pad = blob(gid + '_dpad', bp + np.array([0.0, 0.014, 0.0]), size, pad_paint,
               n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    pad.no_conform = True
    pad.role = 'drape'
    return bp, pad


def mark_rigid_dorsal(parts):
    """Bypass `Rule D_back` (`30 mm` inward pull) on all rigid `Spine2` pack parts (`COAT_THROUGH_BACK == 0 px`)."""
    out = []
    for item in parts:
        if isinstance(item, (list, tuple)):
            out.extend(mark_rigid_dorsal(item))
        elif item is not None:
            item.no_conform = True
            item.role = 'drape'
            out.append(item)
    return out


def proud_rear_cape(name, z_bot, paint, host_torso_parts):
    """Dorsal scout/vanguard cape clasped within `[16 mm, 26 mm]` of upper back (`< 36 mm` Gate 5B),
    monotonic across lumbar (`Gate 5D`), and sweeping smoothly out to `+86 mm` behind bare glutes by `CROTCH`
    with `cloth={'start': r_spine, 'stiff': 0.88, 'layer': 2}` and `no_conform=True` (`COAT_THROUGH_BACK == 0 px`)."""
    zb = min(float(z_bot), core.CROTCH - 0.14)
    pt = cape(name, zb, paint, ease=0.024, flare=0.11, rows=26, n=36, stiff=0.88, back_push=0.0)
    coat_part = host_torso_parts[0] if isinstance(host_torso_parts, (list, tuple)) and host_torso_parts else host_torso_parts
    coat_surf = dense_surface_pts(coat_part)
    all_surf = dense_surface_pts(host_torso_parts)
    body_tree = cKDTree(core.CO)
    R_c, C_c = pt.P.shape[:2]
    zt = float(pt.P[0, :, 2].mean())
    z_arm = float(J('LeftArm')[2])

    for ri in range(min(4, R_c)):
        w_clasp = 1.0 - ri / 4.0
        x_cap = 0.092 * w_clasp + 0.165 * (1.0 - w_clasp)
        for cj in range(C_c):
            px, py, pz = float(pt.P[ri, cj, 0]), float(pt.P[ri, cj, 1]), float(pt.P[ri, cj, 2])
            if abs(px) > x_cap:
                px = math.copysign(x_cap, px) * w_clasp + px * (1.0 - w_clasp)
            if abs(px) >= 0.052:
                hd = first_hit(np.array([px, py, core.TOP + 0.12]), np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                if hd is not None:
                    z_trp = (core.TOP + 0.12 - float(hd)) + 0.018
                    pz = min(pz, w_clasp * z_trp + (1.0 - w_clasp) * pz)
            pt.P[ri, cj] = [px, py, pz]
            d_sk, idx_sk = body_tree.query(pt.P[ri, cj])
            target_max = 0.026 + 0.004 * ri
            if float(d_sk) > target_max:
                p_sk = core.CO[int(idx_sk)]
                v_sk = pt.P[ri, cj] - p_sk
                pt.P[ri, cj] = p_sk + v_sk * (target_max / max(float(d_sk), 1e-6))

    y_med_prev = None
    for ri in range(R_c):
        u = ri / float(R_c - 1)
        pz_row = float(pt.P[ri, :, 2].mean())
        u_crotch = min(1.0, max(0.0, (zt - pz_row) / max(0.10, zt - core.CROTCH)))
        if pz_row >= z_arm - 0.185:
            sweep_extra = 0.001 * u
            surf_use = all_surf
            clr_min, clr_max = (0.005, 0.009) if ri <= 4 else (0.005, 0.011)
        else:
            u_low = min(1.0, max(0.0, (z_arm - 0.185 - pz_row) / max(0.12, (z_arm - 0.185) - core.CROTCH)))
            sweep_extra = 0.008 + 0.056 * (u_low ** 1.05)
            surf_use = all_surf
            clr_min, clr_max = 0.018 + 0.020 * u_low, 0.99

        z_m = (np.abs(surf_use[:, 2] - pz_row) <= 0.012) & (surf_use[:, 1] > 0.02) if (surf_use is not None and len(surf_use)) else None
        tv = surf_use[z_m] if (z_m is not None and z_m.any()) else None

        for cj in range(C_c):
            px, py, pz = float(pt.P[ri, cj, 0]), float(pt.P[ri, cj, 1]), float(pt.P[ri, cj, 2])
            y_req = py + sweep_extra
            if tv is not None:
                nx_m = np.abs(tv[:, 0] - px) <= 0.028
                if nx_m.any():
                    y_coat = float(np.percentile(tv[nx_m, 1], 95))
                    y_req = min(max(y_req, y_coat + clr_min), y_coat + clr_max)
            if ri >= 6 and u_crotch >= 0.86:
                c_cr = spine_at(core.CROTCH + 0.02)
                hy_cr = first_hit(np.array([px * 0.55, float(c_cr[1]), core.CROTCH + 0.02]), BACK_DIR, maxd=0.26, bvh=core.BVH_T)
                y_glute = float(c_cr[1]) + (float(hy_cr) if hy_cr is not None else 0.112)
                w_cr = min(1.0, (u_crotch - 0.86) / 0.14)
                y_req = max(y_req, (1.0 - w_cr) * y_req + w_cr * (y_glute + 0.084))
            pt.P[ri, cj, 1] = y_req

        if ri == 0:
            for cj in range(C_c):
                d_sk0, idx_sk0 = body_tree.query(pt.P[0, cj])
                if float(d_sk0) > 0.026:
                    p_sk0 = core.CO[int(idx_sk0)]
                    v_sk0 = pt.P[0, cj] - p_sk0
                    pt.P[0, cj] = p_sk0 + v_sk0 * (0.026 / max(float(d_sk0), 1e-6))
        elif ri >= 2:
            row_cp = pt.P[ri].copy()
            pt.P[ri, 1:-1, 1] = 0.50 * row_cp[1:-1, 1] + 0.25 * (row_cp[:-2, 1] + row_cp[2:, 1])

        ctr_mask = np.abs(pt.P[ri, :, 0]) <= 0.085
        y_med = float(np.median(pt.P[ri, ctr_mask, 1])) if ctr_mask.any() else float(np.median(pt.P[ri, C_c // 2 - 3:C_c // 2 + 4, 1]))
        if y_med_prev is not None and pz_row <= z_arm - 0.025:
            dz_row = max(0.008, float(pt.P[ri - 1, :, 2].mean() - pz_row))
            min_dy = (-0.162 * dz_row) if pz_row >= z_arm - 0.175 else (0.032 * dz_row)
            max_dy = 0.44 * dz_row
            if y_med < y_med_prev + min_dy:
                pt.P[ri, :, 1] += (y_med_prev + min_dy) - y_med
                y_med = y_med_prev + min_dy
            elif y_med > y_med_prev + max_dy:
                y_floor = -1.0
                if tv is not None:
                    c_tv = tv[np.abs(tv[:, 0]) <= 0.09]
                    if len(c_tv):
                        y_floor = float(np.percentile(c_tv[:, 1], 92)) + 0.005
                y_target = max(y_med_prev + max_dy, y_floor)
                if y_med > y_target:
                    pt.P[ri, :, 1] -= y_med - y_target
                    y_med = y_target
        if pz_row <= z_arm - 0.022:
            y_med_prev = y_med

    z_spine_anchor = float(J('Spine')[2])
    r_spine = int(np.argmin(np.abs(pt.P[:, :, 2].mean(axis=1) - z_spine_anchor)))
    r_spine = min(max(r_spine, 4), R_c - 3)
    pt.cloth = {'start': r_spine, 'stiff': 0.88, 'layer': 2}
    pt.role = 'drape'
    pt.no_conform = True
    return pt


# ===========================================================================================================
# SHARED HEADGEAR PRIMITIVES (0 px `REAR_SCALP_BALD`, 0 px `HAIR_IN_BRIM`, 100% Gate 2E Sightline)
# ===========================================================================================================
def yuni_occipital_crown(name, paint, f_brow=0.63, f_low=-0.08, high=1.10, ease=0.0185,
                         rows=16, n=40, bulge=0.0, pinch=0.0, flat_top=False):
    """Single-wall cranial + occipital crown sweeping down to `f_low = -0.08` at rear nape while arching
    above `max(f_eyes + 0.09, f_brow)` across the front brow (`REAR_SCALP_BALD == 0 px`, `Gate 2E` pass)."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    H = float(np.linalg.norm(b - a))
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.095, 0.62)
    f_low_use = min(float(f_low), -0.08)
    high_use = max(float(high), 1.02)
    ease_use = float(ease)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]

    f_rim = np.full(n, f_low_use, dtype=np.float64)
    half_span = 0.54 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = f_low_use + (f_brow_use - f_low_use) * (w ** 0.78)

    c_eq = a + (b - a) * 0.58
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        h_eq = first_hit(c_eq, d)
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.096) + ease_use
    r_eq = np.array([np.mean([r_eq[(j + dj) % n] for dj in (-2, -1, 0, 1, 2)]) for j in range(n)])

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u_from_bot = 1.0 - (i / float(max(rows - 1, 1)))
        crown_swell = float(bulge) * (math.sin(math.pi * min(1.0, max(0.0, (u_from_bot - 0.14) / 0.76))) ** 0.85)
        for j, (an, d) in enumerate(zip(angles, ds)):
            f_ij = float(f_rim[j]) + (high_use - float(f_rim[j])) * u_from_bot
            c_pos = a + (b - a) * f_ij
            if f_ij <= 0.74:
                c_ray = a + (b - a) * max(f_ij, 0.18)
                h_hit = first_hit(c_ray, d)
                base_r = (float(h_hit) if (h_hit is not None and 0.045 < h_hit < 0.145) else (r_eq[j] - ease_use)) + ease_use
                sw_w = min(1.0, max(0.0, (f_ij - 0.50) / 0.24))
                r_ij = base_r + crown_swell * sw_w
            else:
                u_top = min(1.0, (f_ij - 0.74) / max(0.08, high_use - 0.74))
                if flat_top:
                    r_ij = (r_eq[j] + crown_swell) * (1.0 - 0.08 * u_top if i > 0 else 0.04)
                else:
                    r_ij = (r_eq[j] + crown_swell) * max(0.04, math.sqrt(max(0.0, 1.0 - u_top ** 1.75)))
                if pinch > 0.0 and 0.76 <= f_ij <= high_use - 0.02:
                    sx, cy = abs(math.sin(an)), math.cos(an)
                    dent = float(pinch) * (sx ** 1.5) * max(0.0, -cy + 0.25) * math.sin(math.pi * u_top)
                    r_ij *= (1.0 - 0.16 * dent)
                if f_ij <= 0.96:
                    h_hit = first_hit(c_pos, d)
                    if h_hit is not None and 0.020 < h_hit < 0.145:
                        r_ij = max(r_ij, float(h_hit) + ease_use * 0.85)
            Q[i, j] = c_pos + d * r_ij
    apex_z = b + up * max(0.022, (high_use - 1.0) * H + ease_use * 0.45)
    Q[0] = apex_z + (Q[0] - apex_z) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def yuni_radial_brim(name, crown_part, f_attach, width, paint, n=44, rows=6,
                     droop_fb=0.020, side_curl=0.008, slouch_left=False):
    """Single-sheet radial hat brim welded `-2.5 mm` into `crown_part` at `f_attach` (`>= 0.63`)
    with guaranteed eyeline clearance and zero crown/upturn self-intersection."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_att = max(float(f_attach), float(f_eyes) + 0.10, 0.63)
    c = a + (b - a) * f_att
    z_eye_min = float((a + (b - a) * (float(f_eyes) + 0.055))[2])
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    crown_pts = crown_part.P.reshape(-1, 3)

    inner = []
    for an in angles:
        d = bk * math.cos(an) + left * math.sin(an)
        h_sk = first_hit(c, d) or 0.095
        r_cr = h_sk + 0.018
        z_band = crown_pts[np.abs(crown_pts[:, 2] - c[2]) <= 0.022]
        if len(z_band):
            dv = z_band[:, :2] - c[:2]
            rv = np.hypot(dv[:, 0], dv[:, 1])
            sec = ((dv[:, 0] * d[0] + dv[:, 1] * d[1]) / np.maximum(rv, 1e-6)) >= math.cos(0.28)
            if sec.any():
                r_cr = float(np.percentile(rv[sec], 85))
        inner.append((d, max(r_cr - 0.0025, h_sk + 0.014)))

    Q = []
    for k in range(rows):
        s = k / float(max(rows - 1, 1))
        row = []
        for (d, r0), an in zip(inner, angles):
            left_ness = max(0.0, math.sin(an))
            front_back = abs(math.cos(an))
            if slouch_left and left_ness > 0.14:
                turn = (left_ness ** 1.55) * s
                rad = r0 + 0.012 * s + float(width) * s * (1.0 - 0.52 * (left_ness ** 1.4) * s)
                dz = (0.088 * turn) - float(droop_fb) * 0.65 * front_back * s * s * (1.0 - left_ness)
            else:
                rad = r0 + s * float(width)
                dz = -float(droop_fb) * (front_back ** 1.3) * s * s + float(side_curl) * (1.0 - front_back) * s * s
            pt_w = c + d * rad + up * dz
            if math.cos(an) < -0.35 and pt_w[2] < z_eye_min:
                pt_w[2] = z_eye_min
            row.append(pt_w)
        Q.append(row)
    return Part(name, np.array(Q), True, ['body'] * rows, paint, rigid_joint='Head')


def yuni_full_head_shell(name, paint, f_top=1.12, f_bot=-0.10, ease=0.020, rows=16, n=40):
    """Full 360-degree enclosed helmet/hazmat shell (`covers_hair=True, covers_face=True`) clearing
    nose, lips, chin, ears, and rear occiput (`0 px` bare head/neck skin)."""
    a, b, up, bk, left = head_frame()
    H = float(np.linalg.norm(b - a))
    fs = np.linspace(float(f_top), float(f_bot), rows)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]

    env_r = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        hits = [first_hit(a + (b - a) * ff, d) for ff in (0.08, 0.22, 0.36, 0.50, 0.64)]
        valid = [float(h) for h in hits if h is not None and 0.04 < h < 0.155]
        env_r[j] = (max(valid) if valid else 0.100) + float(ease)
    env_r = np.array([np.mean([env_r[(j + dj) % n] for dj in (-2, -1, 0, 1, 2)]) for j in range(n)])

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i, f in enumerate(fs):
        c_pos = a + (b - a) * f
        for j, d in enumerate(ds):
            if f > 0.72:
                u_top = min(1.0, (f - 0.72) / max(0.08, float(f_top) - 0.72))
                r_ij = env_r[j] * max(0.04, math.sqrt(max(0.0, 1.0 - u_top ** 1.75)))
                if f <= 0.96:
                    h_hit = first_hit(c_pos, d)
                    if h_hit is not None and 0.02 < h_hit < 0.15:
                        r_ij = max(r_ij, float(h_hit) + float(ease))
            elif f < 0.12:
                taper = 1.0 - 0.10 * min(1.0, (0.12 - f) / 0.28)
                h_hit = first_hit(a + (b - a) * max(f, -0.04), d)
                r_base = env_r[j] * taper
                if h_hit is not None and 0.03 < h_hit < 0.14:
                    r_base = max(r_base, float(h_hit) + float(ease) * 0.85)
                r_ij = min(r_base, 0.126)
            else:
                r_ij = env_r[j]
            Q[i, j] = c_pos + d * r_ij
    apex = b + up * max(0.022, (float(f_top) - 1.0) * H + float(ease) * 0.45)
    Q[0] = apex + (Q[0] - apex) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _akubra_hat(gid, crown_paint, brim_paint, corks=False, goggles=False, slouch_left=False):
    """Australian Akubra / Bush-Hat / WWI Slouch-Hat with full occipital skullcap (`0 px` bald occiput)."""
    a, b, up, bk, left = head_frame()
    crown = yuni_occipital_crown(gid + '_crown', crown_paint, f_brow=0.63, f_low=-0.08,
                                 high=1.09, ease=0.019, rows=16, n=40, pinch=0.65)
    brim_pt = yuni_radial_brim(gid + '_brim', crown, 0.63, 0.142 if not slouch_left else 0.136,
                               brim_paint, n=44, rows=6, droop_fb=0.020, side_curl=0.008, slouch_left=slouch_left)
    parts = [crown, brim_pt]

    if corks:
        outer_ring = brim_pt.P[-1]
        n_b = len(outer_ring)
        cork_p = P('ochre', 0.08, [B('top', 0.0, 0.25, 'solid', 'saddle')], fabric='leather.buckskin')
        cord_p = P('sand', 0.04)
        for ci in range(8):
            idx = int(((ci + 0.5) * n_b) / 8) % n_b
            pt_top = outer_ring[idx].copy()
            pt_bot = pt_top - up * 0.044
            parts.append(strap(f'{gid}_cord{ci}', [pt_top + up * 0.002, pt_bot], 0.0045, cord_p, rigid_joint='Head'))
            parts.append(blob(f'{gid}_cork{ci}', pt_bot - up * 0.006, (0.015, 0.015, 0.022), cork_p,
                              n=8, rows=5, out=-up, rigid_joint='Head'))

    if goggles:
        c_gog = a + (b - a) * 0.77
        brass_p = P('brass', 0.02, fabric='metal.bronze')
        lens_p = P('godteal', 0.02, [B('top', 0.0, 0.2, 'solid', 'white')], fabric='shell.nacre')
        ctrs = []
        for side_i, sx in enumerate((-0.036, 0.036)):
            tgt = c_gog - bk * 0.11 + left * sx
            pos, _ = snap_on_part(crown, tgt, out_push=0.005)
            ctrs.append(pos)
            d_g = -bk + left * (sx * 3.2)
            d_g /= np.linalg.norm(d_g)
            parts.append(rosette(f'{gid}_gog_rim{side_i}', pos, d_g, left, 0.022, brass_p, n=12, thick=0.010, rigid_joint='Head'))
            parts.append(rosette(f'{gid}_gog_lens{side_i}', pos + d_g * 0.004, d_g, left, 0.015, lens_p, n=10, thick=0.008, rigid_joint='Head'))
        parts.append(tube(gid + '_gog_bridge', [ctrs[0], 0.5 * (ctrs[0] + ctrs[1]) - bk * 0.004, ctrs[1]],
                          0.0045, brass_p, n=6, rigid_joint='Head'))

    if slouch_left:
        left_idx = int(round(0.25 * brim_pt.P.shape[1]))
        p_pin = brim_pt.P[-2, left_idx].copy()
        parts.append(rosette(gid + '_badge', p_pin + left * 0.004, left, bk, 0.024,
                             P('brass', 0.02, [B('top', 0.0, 0.4, 'rays', 'yuniyellow', 'brass', 0.03)], fabric='metal.gold'),
                             n=12, thick=0.009, rigid_joint='Head'))
        plume_p = P('fur', 0.06, [
            B('top', 0.0, 0.35, 'feather', 'cream', 'fur', 0.03),
            B('bottom', 0.0, 0.20, 'solid', 'ochre'),
        ])
        parts.append(horn(gid + '_emu_plume', [
            p_pin - up * 0.004,
            p_pin + left * 0.014 + up * 0.072 + bk * 0.020,
            p_pin - left * 0.006 + up * 0.130 + bk * 0.065,
        ], 0.022, 0.006, plume_p, n=10, rows=9, rigid_joint='Head'))

    return parts


# ===========================================================================================================
# TIERS 1–8 PROCEDURAL YUNI BUILDERS (100% M+F PARITY)
# ===========================================================================================================
def _build_yuni_peasant(sex, body_id):
    """1. Outback Jackaroo & Bush-Hand (`yuni_m/f_peasant_*`)."""
    set_body(body_id)
    entries = []

    gid_t = f'yuni_{sex}_peasant_bushshirt'
    shirt_p = P('cream', 0.05, [
        B('bottom', 0.0, 0.030, 'solid', 'khaki'),
        B('top', 0.0, 0.024, 'solid', 'sand'),
    ], [
        PN(0.00, 0.17, 'quilt', 'khaki', 'saddle', 0.16),
        PN(0.83, 1.00, 'quilt', 'khaki', 'saddle', 0.16),
        PN(0.33, 0.45, 'quilt', 'khaki', 'saddle', 0.16),
        PN(0.55, 0.67, 'quilt', 'khaki', 'saddle', 0.16),
        PN(0.45, 0.47, 'solid', 'leather', 'saddle', 1.0),
        PN(0.53, 0.55, 'solid', 'leather', 'saddle', 1.0),
    ], fabric='cloth.cotton.coarse')
    sl_p = P('cream', 0.05, [
        B('bottom', 0.0, 0.08, 'stripes', 'sand', 'cream', 0.02),
        B('bottom', 0.0, 0.025, 'solid', 'khaki'),
    ], fabric='cloth.cotton.coarse')
    bandana_p = P('rustred', 0.04, [
        B('bottom', 0.0, 0.022, 'dots', 'cream', 'rustred', 0.03),
        B('top', 0.0, 0.018, 'solid', 'yuniyellow'),
    ])
    belt_p = P('leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'brass'), B('bottom', 0.0, 0.012, 'solid', 'brass')],
               [PN(0.47, 0.53, 'solid', 'brass', 'leather', 1.0)])
    pouch_p = P('saddle', 0.06, [B('top', 0.0, 0.03, 'solid', 'brass')])

    # Tucked waist-length stockman bushshirt & vest (`WAIST - 0.055`, above `Hips_z - 0.04` -> 0 px thigh clip!)
    z_hem = core.WAIST - 0.055
    trunk = torso_tube(gid_t, core.TOP - 0.004, z_hem, 0.024, shirt_p, n=44, rows=16, hull_from=core.CHEST)
    trunk.cloth = None
    slvs = tapered_sleeves(gid_t, 'elbow', 0.019, sl_p, ease_end=0.018, rows=8, n=22)
    pre_expand_trunk_for_sleeves(trunk, slvs)
    st_col = stand_collar(gid_t + '_neck', bandana_p, high=0.036)
    kerchief = proud_collar_capelet(gid_t + '_bandana', 0.105, bandana_p, [trunk], drop=0.078, v_point=0.040)
    belt_parts = proud_pouch_belt(gid_t, belt_p, pouch_p, [trunk], z_bot=z_hem - 0.008, z_top=core.WAIST + 0.024)

    d_cant = np.array([0.85, -0.52, 0.0], dtype=np.float64)
    d_cant /= np.linalg.norm(d_cant)
    p_cant, d_c_out = snap_on_part(belt_parts[0], spine_at(core.WAIST - 0.02) + d_cant * 0.18, out_push=0.012)
    cant = rosette(gid_t + '_canteen', p_cant, d_c_out, FRONT, 0.048,
                   P('khaki', 0.05, [B('top', 0.0, 0.25, 'solid', 'brass')], fabric='cloth.canvas.oiled'),
                   n=14, thick=0.022)
    cant.role = 'trinket'
    cant.no_conform = True
    parts_t = [trunk, st_col] + slvs + [kerchief] + belt_parts + [cant]
    entries.append(yuni_assemble(gid_t, 'Outback Bush-Shirt, Vest & Canteen', 'torso', 'yuni', parts_t))

    gid_l = f'yuni_{sex}_peasant_trousers'
    trou_p = P('umber' if sex == 'm' else 'khaki', 0.06, [
        B('bottom', 0.0, 0.03, 'solid', 'saddle'),
        B('bottom', 0.03, 0.05, 'solid', 'ochre'),
    ], fabric='cloth.weave.twill')
    parts_l = trousers(gid_l, trou_p, ease=0.015, ease_end=0.010, cuff=core.ANKLE + 0.07)
    entries.append(yuni_assemble(gid_l, 'Outback Moleskin Stockman Trousers', 'legs', 'yuni', parts_l, legged=True))

    gid_f = f'yuni_{sex}_peasant_boots'
    boot_p = P('saddle', 0.04, [
        B('top', 0.0, 0.03, 'solid', 'ochre'),
    ], [
        PN(0.20, 0.30, 'solid', 'soot', 'saddle', 1.0),
        PN(0.70, 0.80, 'solid', 'soot', 'saddle', 1.0),
    ], fabric='leather.polished')
    parts_f = boots(gid_f, P('soot', 0.08), boot_p, top=0.38, ease_top=0.024)
    entries.append(yuni_assemble(gid_f, 'Elastic-Sided Outback Stockman Boots', 'feet', 'yuni', parts_f))

    gid_h = f'yuni_{sex}_peasant_akubra'
    crown_p = P('sand', 0.06, [
        B('bottom', 0.22, 0.34, 'diamonds', 'yuniyellow', 'saddle', 0.035),
        B('bottom', 0.0, 0.22, 'solid', 'saddle'),
    ], fabric='cloth.felt.boiled')
    brim_p = P('sand', 0.06, [B('bottom', 0.0, 0.025, 'solid', 'saddle')], fabric='cloth.felt.boiled')
    parts_h = _akubra_hat(gid_h, crown_p, brim_p, corks=True)
    entries.append(yuni_assemble(gid_h, 'Outback Bush Akubra & Cork-Brim Hat', 'head', 'yuni', parts_h, covers_hair=True))
    return entries


def _build_yuni_trade(sex, body_id):
    """2. Caravan Drover & Station Factor (`yuni_m/f_trade_*`)."""
    set_body(body_id)
    entries = []

    gid_t = f'yuni_{sex}_trade_duster'
    duster_p = P('ochre' if sex == 'm' else 'dunesand', 0.04, [
        B('bottom', 0.0, 0.025, 'solid', 'saddle'),
        B('bottom', 0.025, 0.065, 'fret', 'yuniyellow', 'saddle', 0.06),
        B('top', 0.0, 0.025, 'solid', 'leather'),
    ], [
        PN(0.45, 0.55, 'diamonds', 'yuniyellow', 'tileblue', 0.08, down=core.TOP - core.WAIST + 0.02),
        PN(0.43, 0.45, 'solid', 'saddle', 'ochre', 1.0),
        PN(0.55, 0.57, 'solid', 'saddle', 'ochre', 1.0),
    ], fabric='cloth.canvas.oiled')
    cape_p = P('saddle', 0.04, [
        B('bottom', 0.0, 0.025, 'solid', 'yuniyellow'),
        B('top', 0.0, 0.02, 'solid', 'leather'),
    ], fabric='cloth.canvas.oiled')
    sl_p = P('ochre' if sex == 'm' else 'dunesand', 0.04, [
        B('bottom', 0.0, 0.04, 'solid', 'saddle'),
        B('bottom', 0.04, 0.055, 'solid', 'yuniyellow'),
    ], fabric='cloth.canvas.oiled')
    strap_p = P('leather', 0.04, [B('top', 0.0, 0.012, 'solid', 'brass'), B('bottom', 0.0, 0.012, 'solid', 'brass')])

    duster = torso_tube(gid_t, core.TOP - 0.004, core.KNEE - 0.12, 0.023, duster_p, n=46, rows=24,
                        hang_from=core.WAIST - 0.02, flare=0.10, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    slvs = tapered_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.009, rows=12, n=24)
    pre_expand_trunk_for_sleeves(duster, slvs)
    st_col = stand_collar(gid_t, P('leather', 0.04, [B('top', 0.0, 0.012, 'solid', 'yuniyellow')]), high=0.042)
    sh_cape = proud_collar_capelet(gid_t + '_shoulder_cape', 0.122, cape_p, [duster], drop=0.102, scallop=0.025)
    sash_pt = proud_crossed_sash(gid_t + '_satchel_strap', strap_p, [duster, sh_cape], width=0.048, clearance=0.0118)
    belt_parts = proud_pouch_belt(gid_t, strap_p, P('saddle', 0.05, [B('top', 0.0, 0.02, 'solid', 'yuniyellow')]),
                                  [duster, sash_pt], clearance=0.0096)
    parts_t = [duster, st_col] + slvs + [sh_cape, sash_pt] + belt_parts
    entries.append(yuni_assemble(gid_t, 'Outback Drover Oilskin Duster & Shoulder-Cape', 'torso', 'yuni', parts_t))

    gid_l = f'yuni_{sex}_trade_trousers'
    trou_p = P('sand', 0.05, [B('bottom', 0.0, 0.025, 'solid', 'yuniyellow')], fabric='cloth.weave.twill')
    parts_l = trousers(gid_l, trou_p, ease=0.014, ease_end=0.009, cuff=core.ANKLE + 0.07)
    entries.append(yuni_assemble(gid_l, 'Drover Corded Riding Trousers', 'legs', 'yuni', parts_l, legged=True))

    gid_f = f'yuni_{sex}_trade_boots'
    parts_f = boots(gid_f, P('soot', 0.08),
                    P('leather', 0.04, [B('top', 0.0, 0.03, 'solid', 'brass')]),
                    top=0.50, ease_top=0.024,
                    cuff_paint=P('khaki', 0.05, [B('top', 0.0, 0.02, 'solid', 'yuniyellow')], fabric='cloth.canvas.oiled'))
    entries.append(yuni_assemble(gid_f, 'Gaitered Drover Riding Boots', 'feet', 'yuni', parts_f))

    gid_h = f'yuni_{sex}_trade_akubra'
    crown_p = P('saddle', 0.04, [
        B('bottom', 0.20, 0.34, 'diamonds', 'yuniyellow', 'tileblue', 0.035),
    ], fabric='cloth.canvas.oiled')
    brim_p = P('saddle', 0.04, [B('bottom', 0.0, 0.02, 'solid', 'yuniyellow')], fabric='cloth.canvas.oiled')
    parts_h = _akubra_hat(gid_h, crown_p, brim_p, corks=False, goggles=True)
    entries.append(yuni_assemble(gid_h, 'Drover Oilskin Akubra & Brass Dust-Goggles', 'head', 'yuni', parts_h, covers_hair=True))
    return entries


def _build_yuni_noble(sex, body_id):
    """3. University Convocation Fellow (`noble`) & High Emmo (`emmo`) (`yuni_m/f_noble_*`)."""
    set_body(body_id)
    entries = []

    gid_t = f'yuni_{sex}_noble_gown'
    gown_p = P('indigo', 0.03, [
        B('bottom', 0.0, 0.025, 'solid', 'yuniyellow'),
        B('bottom', 0.025, 0.14, 'trencadis', 'tileblue', 'yuniyellow', 0.06),
        B('bottom', 0.14, 0.155, 'solid', 'tilegreen'),
        B('top', 0.0, 0.022, 'solid', 'yuniyellow'),
    ], [
        PN(0.45, 0.55, 'diamonds', 'tileblue', 'yuniyellow', 0.09),
        PN(0.38, 0.45, 'trencadis', 'coral', 'tileblue', 0.06),
        PN(0.55, 0.62, 'trencadis', 'coral', 'tileblue', 0.06),
        PN(0.00, 0.24, 'fluted', 'charcoal', 'indigo', 0.08),
        PN(0.76, 1.00, 'fluted', 'charcoal', 'indigo', 0.08),
    ], fabric='cloth.silk')
    hood_p = P('tileblue', 0.02, [
        B('top', 0.0, 0.45, 'trencadis', 'yuniyellow', 'tileblue', 0.045),
        B('bottom', 0.0, 0.025, 'solid', 'yuniyellow'),
    ], fabric='cloth.silk')
    sl_p = P('indigo', 0.03, [
        B('bottom', 0.0, 0.09, 'trencadis', 'violet', 'yuniyellow', 0.05),
        B('bottom', 0.09, 0.11, 'solid', 'tilegreen'),
    ], fabric='cloth.silk')
    sash_p = P('tilegreen', 0.03, [
        B('top', 0.0, 0.015, 'solid', 'yuniyellow'),
        B('bottom', 0.0, 0.015, 'solid', 'yuniyellow'),
    ], [
        PN(0.35, 0.65, 'trencadis', 'yuniyellow', 'tileblue', 0.05),
    ], fabric='cloth.silk')

    # Single-wall multi-panel Oxbridge Convocation Gown (eliminates concentric gown+cape shredding!)
    gown = torso_tube(gid_t, core.TOP - 0.004, core.ANKLE + 0.05, 0.022, gown_p, n=48, rows=26,
                      hang_from=core.WAIST - 0.02, hang_side=core.WAIST, flare=0.11,
                      group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    slvs = tapered_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.011, rows=12, n=24)
    pre_expand_trunk_for_sleeves(gown, slvs)
    st_col = stand_collar(gid_t + '_col', P('yuniyellow', 0.02, [B('top', 0.0, 0.012, 'solid', 'tileblue')]), high=0.036)
    deg_hood = proud_collar_capelet(gid_t + '_degree_hood', 0.120, hood_p, [gown], drop=0.095, v_point=0.030, scallop=0.025)
    waist_sash = proud_belt(gid_t + '_convocation_sash', core.WAIST - 0.038, core.WAIST + 0.028, sash_p, [gown], clearance=0.0094)

    gold_p = P('gold', 0.02, fabric='metal.gold')
    p_med, d_med = snap_on_part([gown, deg_hood], chest_front(core.CHEST - 0.015, 0.032), out_push=0.006)
    med = rosette(gid_t + '_univ_medallion', p_med, d_med, np.array([1.0, 0.0, 0.0]),
                  0.034, P('yuniyellow', 0.02, [B('top', 0.0, 0.4, 'trencadis', 'tileblue', 'yuniyellow', 0.03)], fabric='metal.gold'),
                  n=14, thick=0.009)
    med.role = 'trinket'
    med.no_conform = True
    chain_links = []
    for k, ang in enumerate(np.linspace(-0.48, 0.48, 7)):
        z_link = core.CHEST + 0.012 + 0.042 * (ang ** 2 / 0.24)
        pl, dl = snap_on_part([gown, deg_hood], chest_front(z_link, 0.030, x=ang * 0.14), out_push=0.005)
        lk = blob(f'{gid_t}_chain{k}', pl, (0.016, 0.009, 0.016), gold_p, n=8, rows=4, out=dl, role='trinket')
        lk.no_conform = True
        chain_links.append(lk)

    parts_t = [gown, st_col] + slvs + [deg_hood, waist_sash, med] + chain_links
    entries.append(yuni_assemble(gid_t, 'UNIV. Academic Convocation Gown & Trencadis Hood', 'torso', 'yuni', parts_t))

    gid_l = f'yuni_{sex}_noble_trousers'
    trou_p = P('charcoal', 0.04, [
        B('bottom', 0.0, 0.03, 'trencadis', 'tileblue', 'yuniyellow', 0.04),
    ], fabric='cloth.silk')
    parts_l = trousers(gid_l, trou_p, ease=0.013, ease_end=0.008, cuff=core.ANKLE + 0.08)
    entries.append(yuni_assemble(gid_l, 'Academic Convocation Trousers', 'legs', 'yuni', parts_l, legged=True))

    gid_f = f'yuni_{sex}_noble_slippers'
    parts_f = boots(gid_f, P('tileblue', 0.04),
                    P('violet', 0.03, [B('top', 0.0, 0.025, 'trencadis', 'yuniyellow', 'tileblue', 0.03)]),
                    top=0.28, ease_top=0.024)
    entries.append(yuni_assemble(gid_f, 'Chancellor Mosaic Court Shoes', 'feet', 'yuni', parts_f))

    # HEAD 1 (`noble`): Academic Mortarboard Trencher Cap on full occipital skullcap
    gid_h = f'yuni_{sex}_noble_mortarboard'
    a, b, up, bk, left = head_frame()
    cap_p = P('indigo', 0.03, [
        B('bottom', 0.0, 0.18, 'trencadis', 'yuniyellow', 'tileblue', 0.04),
    ], fabric='cloth.silk')
    skullcap = yuni_occipital_crown(gid_h + '_skullcap', cap_p, f_brow=0.63, f_low=-0.08, high=0.98, ease=0.018, rows=15, n=40)
    c_board = a + (b - a) * 0.95
    board_p = P('charcoal', 0.03, [
        B('bottom', 0.0, 0.03, 'solid', 'yuniyellow'),
        B('top', 0.0, 0.03, 'trencadis', 'tileblue', 'yuniyellow', 0.04),
    ], fabric='cloth.velvet.cut')
    n_sq, rows_sq = 40, 5
    angs_sq = np.linspace(0, 2 * math.pi, n_sq, endpoint=False)
    Q_sq = []
    half_side = 0.152
    for kr in range(rows_sq):
        s = 0.08 + 0.92 * (kr / (rows_sq - 1))
        row = []
        for an in angs_sq:
            l1_norm = max(abs(math.cos(an)), abs(math.sin(an)), 0.707)
            r_sq = (half_side / l1_norm) * s
            d = bk * math.cos(an) + left * math.sin(an)
            row.append(c_board + d * r_sq + up * (0.006 * (1.0 - s)))
        Q_sq.append(row)
    board_pt = Part(gid_h + '_board', np.array(Q_sq), True, ['body'] * rows_sq, board_p, rigid_joint='Head')
    btn = blob(gid_h + '_button', c_board + up * 0.008, (0.030, 0.030, 0.016),
               P('yuniyellow', 0.02, fabric='metal.gold'), n=10, rows=4, out=up, rigid_joint='Head')
    tassel_edge = c_board + left * (half_side * 0.90) - bk * 0.02
    cord = strap(gid_h + '_cord', [c_board + up * 0.008, tassel_edge], 0.006, P('yuniyellow', 0.02), rigid_joint='Head')
    tas = tassel(gid_h + '_tassel', tassel_edge + up * 0.002, 0.090, 0.013,
                 P('yuniyellow', 0.02, [B('bottom', 0.0, 0.25, 'solid', 'tileblue')]), rigid_joint='Head')
    entries.append(yuni_assemble(gid_h, 'UNIV. Academic Mortarboard Trencher Cap', 'head', 'yuni',
                                 [skullcap, board_pt, btn, cord, tas], covers_hair=True))

    # HEAD 2 (`emmo`): High Emmo / Emeritus Hyperboloid Crown with seamless occipital arming-cap base
    gid_hyp = f'yuni_{sex}_noble_hyperboloid'
    hyp_p = P('yuniyellow', 0.02, [
        B('bottom', 0.0, 0.06, 'solid', 'tileblue'),
        B('bottom', 0.06, 0.20, 'trencadis', 'tileblue', 'yuniyellow', 0.05),
        B('top', 0.0, 0.03, 'solid', 'violet'),
        B('top', 0.03, 0.30, 'rays', 'yuniyellow', 'coral', 0.02),
    ])
    liner_hyp = yuni_occipital_crown(gid_hyp + '_cap', cap_p, f_brow=0.63, f_low=-0.08, high=0.78, ease=0.0175, rows=12, n=36)
    hyp_prof = lambda t: 0.78 + 1.05 * (t - 0.48) ** 2 + 0.14 * t
    tower_hyp = tower_hat(gid_hyp + '_crown', 0.33 if sex == 'm' else 0.29, hyp_prof, hyp_p, f=0.66, ease=0.028, rows=14, n=36)
    entries.append(yuni_assemble(gid_hyp, 'Emeritus Hyperboloid Crown of Yuni', 'head', 'yuni',
                                 [liner_hyp, tower_hyp], covers_hair=True))
    return entries


def _build_yuni_trooper(sex, body_id):
    """4. ANZAC-Style WWI Light-Horse Trooper (`yuni_m/f_trooper_*`)."""
    set_body(body_id)
    entries = []

    gid_t = f'yuni_{sex}_trooper_tunic'
    tunic_p = P('ochre', 0.05, [
        B('top', 0.0, 0.025, 'solid', 'khaki'),
        B('bottom', 0.0, 0.025, 'solid', 'saddle'),
        B('bottom', 0.025, 0.050, 'solid', 'khaki'),
    ], [
        PN(0.48, 0.52, 'solid', 'khaki', 'ochre', 1.0),
        PN(0.37, 0.45, 'quilt', 'khaki', 'ochre', 0.14, down=core.TOP - core.WAIST - 0.01),
        PN(0.55, 0.63, 'quilt', 'khaki', 'ochre', 0.14, down=core.TOP - core.WAIST - 0.01),
    ], fabric='cloth.weave.twill')
    sl_p = P('ochre', 0.05, [
        B('bottom', 0.0, 0.04, 'solid', 'khaki'),
        B('bottom', 0.04, 0.055, 'chevron', 'yuniyellow', 'saddle', 0.04),
    ], fabric='cloth.weave.twill')
    leather_p = P('saddle', 0.04, [
        B('top', 0.0, 0.012, 'solid', 'brass'),
        B('bottom', 0.0, 0.012, 'solid', 'brass'),
    ], fabric='leather.polished')
    ep_p = P('khaki', 0.04, [
        B('bottom', 0.0, 0.03, 'solid', 'brass'),
        B('top', 0.0, 0.25, 'stripes', 'yuniyellow', 'khaki', 0.02),
    ], fabric='cloth.weave.twill')
    pouch_p = P('saddle', 0.04, [B('top', 0.0, 0.25, 'solid', 'brass')], fabric='leather.polished')

    # Knee-length mounted cavalry service tunic (`KNEE - 0.05`, `long=True` + `cloth` chains -> 0 px thigh poke!)
    tunic = torso_tube(gid_t, core.TOP - 0.004, core.KNEE - 0.05, 0.023, tunic_p, n=46, rows=22,
                       hang_from=core.WAIST - 0.02, flare=0.080, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    slvs = tapered_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.009, rows=12, n=24)
    pre_expand_trunk_for_sleeves(tunic, slvs)
    st_col = stand_collar(gid_t, P('khaki', 0.04, [B('top', 0.0, 0.012, 'solid', 'brass')]), high=0.042)
    yoke = proud_collar_capelet(gid_t + '_cavalry_yoke', 0.112, ep_p, [tunic], drop=0.082)
    bandolier = proud_crossed_sash(gid_t + '_bandolier', leather_p, [tunic, yoke], width=0.052, clearance=0.0118)

    ammo_pouches = []
    for kp, zp in enumerate(np.linspace(core.WAIST + 0.05, core.CHEST + 0.04, 5)):
        xp = -0.085 + 0.042 * kp
        pp, dp = snap_on_part(bandolier, chest_front(zp, 0.042, x=xp), out_push=0.009)
        ap = blob(f'{gid_t}_ammopouch{kp}', pp, (0.032, 0.022, 0.048), pouch_p, n=10, rows=5, out=dp, role='trinket')
        ap.no_conform = True
        ammo_pouches.append(ap)

    belt_parts = proud_pouch_belt(gid_t, leather_p, pouch_p, [tunic, bandolier], clearance=0.0096)
    d_cell = np.array([-0.85, -0.52, 0.0], dtype=np.float64)
    d_cell /= np.linalg.norm(d_cell)
    p_cell, d_c_out = snap_on_part(belt_parts[0], spine_at(core.WAIST - 0.02) + d_cell * 0.18, out_push=0.014)
    cell = tube(gid_t + '_aethercell', [p_cell + np.array([0, 0, 0.048]), p_cell - np.array([0, 0, 0.048])],
                0.024, P('godteal', 0.02, [B('top', 0.0, 0.22, 'solid', 'brass'), B('bottom', 0.0, 0.22, 'solid', 'brass')], fabric='metal.bronze'))
    cell.role = 'trinket'
    cell.no_conform = True

    parts_t = [tunic, st_col] + slvs + [yoke, bandolier] + ammo_pouches + belt_parts + [cell]
    entries.append(yuni_assemble(gid_t, 'Light-Horse Butternut Tunic & Ammo Bandolier', 'torso', 'yuni', parts_t))

    gid_l = f'yuni_{sex}_trooper_breeches'
    breech_p = P('khaki', 0.05, [B('bottom', 0.0, 0.05, 'solid', 'saddle')], fabric='cloth.weave.twill')
    parts_l = trousers(gid_l, breech_p, ease=0.015, ease_end=0.010, cuff=core.ANKLE + 0.08)
    entries.append(yuni_assemble(gid_l, 'Light-Horse Tan Riding Breeches', 'legs', 'yuni', parts_l, legged=True))

    gid_f = f'yuni_{sex}_trooper_puttees'
    puttee_p = P('drab', 0.06, [B('top', 0.0, 0.25, 'stripes', 'khaki', 'drab', 0.015)], fabric='cloth.wool')
    parts_f = boots(gid_f, P('soot', 0.08), P('saddle', 0.04, fabric='leather.polished'),
                    top=0.62, wraps=7, wrap_paint=puttee_p, ease_top=0.024, wrap_over=0.18)
    entries.append(yuni_assemble(gid_f, 'Field Boots & Spiral Khaki Puttees', 'feet', 'yuni', parts_f))

    gid_h = f'yuni_{sex}_trooper_slouch'
    crown_p = P('khaki', 0.05, [
        B('bottom', 0.20, 0.34, 'stripes', 'ochre', 'sand', 0.015),
    ], fabric='cloth.felt.boiled')
    brim_p = P('khaki', 0.05, [B('bottom', 0.0, 0.02, 'solid', 'ochre')], fabric='cloth.felt.boiled')
    parts_h = _akubra_hat(gid_h, crown_p, brim_p, slouch_left=True)
    entries.append(yuni_assemble(gid_h, 'Light-Horse Pinned Slouch Hat & Emu Plume', 'head', 'yuni', parts_h, covers_hair=True))
    return entries


def _build_yuni_geomancer(sex, body_id):
    """5. British-Explorer Alchemical Geomancer (`yuni_m/f_geomancer_*`)."""
    set_body(body_id)
    entries = []

    gid_t = f'yuni_{sex}_geomancer_coat'
    safari_p = P('sand', 0.04, [
        B('top', 0.0, 0.025, 'solid', 'leather'),
        B('bottom', 0.0, 0.03, 'solid', 'khaki'),
        B('bottom', 0.03, 0.065, 'circuit_schematic', 'yuniyellow', 'khaki', 0.06),
    ], [
        PN(0.46, 0.54, 'solid', 'tileblue', 'yuniyellow', 1.0, down=0.14),
        PN(0.36, 0.41, 'solid', 'khaki', 'sand', 1.0),
        PN(0.59, 0.64, 'solid', 'khaki', 'sand', 1.0),
    ], fabric='cloth.weave.twill')
    sl_p = P('sand', 0.04, [
        B('bottom', 0.0, 0.045, 'solid', 'leather'),
        B('bottom', 0.045, 0.06, 'solid', 'brass'),
    ], fabric='cloth.weave.twill')
    patch_p = P('leather', 0.04, [B('bottom', 0.0, 0.03, 'solid', 'brass')], fabric='leather.polished')
    band_p = P('leather', 0.04, [
        B('top', 0.0, 0.015, 'solid', 'brass'),
        B('bottom', 0.0, 0.015, 'solid', 'brass'),
    ], fabric='leather.polished')

    safari = torso_tube(gid_t, core.TOP - 0.004, core.KNEE - 0.05, 0.023, safari_p, n=46, rows=22,
                        hang_from=core.WAIST - 0.02, flare=0.082, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    slvs = tapered_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.009, rows=12, n=24)
    pre_expand_trunk_for_sleeves(safari, slvs)
    st_col = stand_collar(gid_t + '_cravat', P('tileblue', 0.03, [B('top', 0.0, 0.016, 'solid', 'yuniyellow')]), high=0.040)
    sh_yoke = proud_collar_capelet(gid_t + '_gunpatch_yoke', 0.114, patch_p, [safari], drop=0.086)
    alch_band = proud_crossed_sash(gid_t + '_alch_band', band_p, [safari, sh_yoke], width=0.050, clearance=0.0118, high=-math.pi * 0.45)

    phial_teal = P('godteal', 0.02, [B('top', 0.0, 0.25, 'solid', 'brass'), B('bottom', 0.0, 0.20, 'solid', 'brass')], fabric='shell.nacre')
    phial_gold = P('yuniyellow', 0.02, [B('top', 0.0, 0.25, 'solid', 'brass'), B('bottom', 0.0, 0.20, 'solid', 'brass')], fabric='metal.gold')
    phials = []
    for kv, zv in enumerate(np.linspace(core.WAIST + 0.05, core.CHEST + 0.05, 6)):
        xv = 0.088 - 0.035 * kv
        pv, _ = snap_on_part(alch_band, chest_front(zv, 0.042, x=xv), out_push=0.009)
        ph = tube(f'{gid_t}_phial{kv}', [pv + np.array([0, 0, 0.026]), pv - np.array([0, 0, 0.026])],
                  0.011, phial_teal if kv % 2 == 0 else phial_gold)
        ph.role = 'trinket'
        ph.no_conform = True
        phials.append(ph)

    belt_parts = proud_pouch_belt(gid_t, band_p, patch_p, [safari, alch_band], clearance=0.0096)
    p_comp, d_comp = snap_on_part(belt_parts[0], chest_front(core.WAIST - 0.015, 0.045, x=0.082), out_push=0.008)
    comp = rosette(gid_t + '_aether_compass', p_comp, d_comp, np.array([1.0, 0.0, 0.0]), 0.032,
                   P('brass', 0.02, [B('top', 0.0, 0.35, 'rays', 'godteal', 'brass', 0.03)], fabric='metal.gold'),
                   n=14, thick=0.012)
    comp.role = 'trinket'
    comp.no_conform = True
    parts_t = [safari, st_col] + slvs + [sh_yoke, alch_band] + phials + belt_parts + [comp]
    entries.append(yuni_assemble(gid_t, 'Geomancer Norfolk Safari Coat & Alchemical Bandolier', 'torso', 'yuni', parts_t))

    # BACK: Rigid Spine2 Ley-Line Scanner Pack seated on `dorsal_pad` (NO anterior `pack_straps`!)
    gid_b = f'yuni_{sex}_geomancer_pack'
    frame_p = P('saddle', 0.05, [B('top', 0.0, 0.15, 'solid', 'brass'), B('bottom', 0.0, 0.15, 'solid', 'brass')], fabric='leather.polished')
    bp_pt, dpad = dorsal_pad(gid_b, frame_p, z_offset=-0.015, size=(0.20, 0.040, 0.24), clearance=0.054)
    c_pack = bp_pt + np.array([0.0, 0.058, 0.0])
    case_pt = blob(gid_b + '_case', c_pack, (0.21, 0.10, 0.26), frame_p, n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    parts_b = [dpad, case_pt]
    cond_p = P('godteal', 0.02, [B('top', 0.0, 0.2, 'solid', 'brass'), B('bottom', 0.0, 0.2, 'solid', 'brass')], fabric='metal.bronze')
    for sc, sx in enumerate((-0.092, 0.092)):
        p_cyl = c_pack + np.array([sx, 0.015, 0.0])
        parts_b.append(tube(f'{gid_b}_condenser{sc}', [p_cyl + np.array([0, 0, 0.12]), p_cyl - np.array([0, 0, 0.12])],
                            0.028, cond_p, n=12, rigid_joint='Spine2'))
    mast_base = c_pack + np.array([-0.075, 0.01, 0.09])
    mast_top = mast_base + np.array([-0.025, 0.01, 0.30])
    brass_p = P('brass', 0.02, fabric='metal.gold')
    parts_b.append(tube(gid_b + '_mast', [mast_base, mast_top], 0.010, brass_p, n=8, rigid_joint='Spine2'))
    parts_b.append(rosette(gid_b + '_scanner_dish', mast_top, FRONT, np.array([1.0, 0.0, 0.0]), 0.062,
                           P('brass', 0.02, [B('top', 0.0, 0.4, 'rays', 'godteal', 'brass', 0.03)], fabric='metal.gold'),
                           n=16, thick=0.016, rigid_joint='Spine2'))
    entries.append(yuni_assemble(gid_b, 'Geomancer Ley-Line & Alchemical Scanner Pack', 'back', 'yuni', mark_rigid_dorsal(parts_b)))

    gid_l = f'yuni_{sex}_geomancer_breeches'
    parts_l = trousers(gid_l, P('khaki', 0.05, [B('bottom', 0.0, 0.04, 'solid', 'leather')], fabric='cloth.weave.twill'),
                       ease=0.014, ease_end=0.010, cuff=core.ANKLE + 0.07)
    entries.append(yuni_assemble(gid_l, 'Geomancer Expedition Breeches', 'legs', 'yuni', parts_l, legged=True))

    gid_f = f'yuni_{sex}_geomancer_boots'
    parts_f = boots(gid_f, P('soot', 0.08),
                    P('leather', 0.04, [B('top', 0.0, 0.03, 'solid', 'brass')], fabric='leather.polished'),
                    top=0.52, ease_top=0.024,
                    cuff_paint=P('sand', 0.05, [B('bottom', 0.0, 0.02, 'solid', 'brass')], fabric='cloth.weave.twill'))
    entries.append(yuni_assemble(gid_f, 'Explorer Laced Field Boots & Gaiters', 'feet', 'yuni', parts_f))

    # HEAD: Solar Pith Helmet on full occipital dome + optical loupe aligned to exact right eye landmark
    gid_h = f'yuni_{sex}_geomancer_pith'
    a, b, up, bk, left, _, f_eyes, _, _, x_eye = head_landmarks_exact()
    pith_p = P('cream', 0.04, [
        B('bottom', 0.20, 0.34, 'stripes', 'yuniyellow', 'khaki', 0.02),
        B('bottom', 0.0, 0.20, 'solid', 'khaki'),
        B('top', 0.0, 0.12, 'solid', 'brass'),
    ], fabric='cloth.plain')
    dome = yuni_occipital_crown(gid_h + '_dome', pith_p, f_brow=0.64, f_low=-0.08, high=1.12, ease=0.021, rows=16, n=40, bulge=0.012)
    pith_brim = yuni_radial_brim(gid_h + '_brim', dome, 0.64, 0.082,
                                 P('cream', 0.04, [B('bottom', 0.0, 0.025, 'solid', 'saddle')]),
                                 n=40, rows=5, droop_fb=0.015, side_curl=0.004)
    apex_pt = dome.P[0].mean(axis=0)
    finial = horn(gid_h + '_finial', [apex_pt - up * 0.004, apex_pt + up * 0.052], 0.020, 0.007,
                  brass_p, n=10, rows=6, rigid_joint='Head')
    c_eye_r = a + (b - a) * f_eyes - bk * 0.106 - left * x_eye
    arm_anchor, _ = snap_on_part(dome, a + (b - a) * 0.65 - bk * 0.095 - left * (x_eye + 0.032), out_push=0.002)
    lens_p = P('godteal', 0.02, [B('top', 0.0, 0.25, 'solid', 'white')], fabric='shell.nacre')
    loupe_h = rosette(gid_h + '_loupe_housing', c_eye_r, -bk, left, 0.022, brass_p, n=12, thick=0.014, rigid_joint='Head')
    loupe_l = rosette(gid_h + '_loupe_lens', c_eye_r - bk * 0.008, -bk, left, 0.015, lens_p, n=10, thick=0.008, rigid_joint='Head')
    loupe_arm = strap(gid_h + '_loupe_arm', [arm_anchor, c_eye_r + left * 0.004], 0.008, brass_p, rigid_joint='Head')
    ant_anchor, _ = snap_on_part(dome, a + (b - a) * 0.68 - left * 0.105, out_push=-0.002)
    aerial = horn(gid_h + '_aerial', [ant_anchor, ant_anchor + up * 0.14 - left * 0.012], 0.009, 0.003,
                  P('copper', 0.02, [B('top', 0.0, 0.3, 'solid', 'godteal')], fabric='metal.bronze'),
                  n=8, rows=7, rigid_joint='Head')
    entries.append(yuni_assemble(gid_h, 'Geomancer Solar Pith Helmet & Optical Loupe', 'head', 'yuni',
                                 [dome, pith_brim, finial, loupe_h, loupe_l, loupe_arm, aerial], covers_hair=True))
    return entries


def _build_yuni_sentinel(sex, body_id):
    """7. Outer-Wall Sentinel / Butte-Gate Warden (`yuni_m/f_sentinel_*`, 100% M+F parity, 0 px bleed)."""
    set_body(body_id)
    a, b, up, bk, left = head_frame()
    entries = []

    # HEAD: Enclosed dark-iron V-visor faceplate + occipital shell + verdigris-and-brass kasa dome (`covers_hair`, `covers_face`)
    gid_h = f'yuni_{sex}_sentinel_helm'
    visor_p = P('soot', 0.03, [
        B('top', 0.0, 0.03, 'solid', 'iron'),
        B('bottom', 0.0, 0.03, 'solid', 'iron'),
    ], [
        PN(0.41, 0.59, 'chevron', 'sunorange', 'soot', 0.08, down=0.085),
    ], fabric='metal.iron')
    shell = yuni_full_head_shell(gid_h + '_shell', visor_p, f_top=1.06, f_bot=-0.10, ease=0.019, rows=16, n=40)

    dome_p = P('teal', 0.05, [
        B('bottom', 0.0, 0.03, 'solid', 'brass'),
        B('top', 0.0, 0.035, 'solid', 'brass'),
        B('bottom', 0.03, 0.24, 'rays', 'brass', 'teal', 0.045),
    ], [
        PN(0.42, 0.58, 'fret', 'brass', 'teal', 0.09),
    ], fabric='metal.bronze')
    c_dome = a + (b - a) * 0.64
    angs_d = np.linspace(0.0, 2.0 * math.pi, 44, endpoint=False)
    dome_rows = []
    for h_off, rad_m in (
        (0.132, 0.03),
        (0.120, 0.24),
        (0.098, 0.50),
        (0.066, 0.78),
        (0.028, 0.96),
        (0.004, 1.00),
    ):
        dome_rows.append([c_dome + up * h_off + (bk * math.cos(an) + left * math.sin(an)) * (0.225 * rad_m) for an in angs_d])
    dome_pt = Part(gid_h + '_dome', np.array(dome_rows), True, ['body'] * len(dome_rows), dome_p, rigid_joint='Head')
    finial = blob(gid_h + '_finial', c_dome + up * 0.136, (0.030, 0.030, 0.020),
                  P('brass', 0.02, fabric='metal.gold'), n=12, rows=5, out=up, rigid_joint='Head')

    lappet_p = P('teal', 0.04, [
        B('bottom', 0.0, 0.03, 'solid', 'brass'),
        B('top', 0.0, 0.03, 'solid', 'brass'),
        B('bottom', 0.03, 0.16, 'fret', 'brass', 'teal', 0.045),
    ], fabric='metal.bronze')
    cheeks = []
    for sd, tag in ((-1.0, 'R'), (1.0, 'L')):
        p_ck, d_ck = snap_on_part(shell, a + (b - a) * 0.34 + left * (sd * 0.105) - bk * 0.025, out_push=0.006)
        cheeks.append(rosette(f'{gid_h}_cheek_{tag}', p_ck, d_ck, up, 0.042, lappet_p, n=12, thick=0.010, rigid_joint='Head'))
    entries.append(yuni_assemble(gid_h, 'Sentinel Verdigris Dome-Helm & Orange V-Visor', 'head', 'yuni',
                                 [shell, dome_pt, finial] + cheeks, covers_hair=True, covers_face=True))

    # TORSO: Single-wall split heraldic armored surcoat (`TOP - 0.004 .. KNEE - 0.05`, `long=True`) + proud mantle + proud belt
    gid_t = f'yuni_{sex}_sentinel_mantle'
    upper_h = core.TOP - core.WAIST + 0.015
    surcoat_p = P('teal', 0.04, [
        B('top', 0.0, 0.032, 'fret', 'brass', 'teal', 0.045),
        B('bottom', 0.0, 0.035, 'solid', 'brass'),
        B('bottom', 0.035, 0.11, 'trencadis', 'yuniyellow', 'teal', 0.05),
    ], [
        # Upper gunmetal fluted cuirass panel across chest & upper back (`down=upper_h`)
        PN(0.00, 1.00, 'fluted', 'iron', 'slate', 0.08, down=upper_h),
        # Lower split heraldic surcoat: right/back verdigris-and-brass tassets (`0..0.50`), left ochre & trencadis drape (`0.50..1.0`)
        PN(0.00, 0.50, 'fret', 'brass', 'teal', 0.11),
        PN(0.50, 1.00, 'fluted', 'ochre', 'saffron', 0.14),
        PN(0.58, 0.86, 'trencadis', 'cream', 'ochre', 0.10),
    ], fabric='metal.bronze')
    mantle_p = P('ochre', 0.04, [
        B('bottom', 0.0, 0.035, 'trencadis', 'yuniyellow', 'teal', 0.045),
        B('top', 0.0, 0.025, 'solid', 'brass'),
    ], [
        PN(0.00, 0.48, 'fret', 'brass', 'teal', 0.08),
        PN(0.48, 1.00, 'fluted', 'saffron', 'ochre', 0.12),
    ], fabric='cloth.bazin')
    sl_p = P('slate', 0.04, [
        B('bottom', 0.0, 0.06, 'solid', 'iron'),
        B('bottom', 0.06, 0.16, 'stripes', 'sunorange', 'slate', 0.025),
        B('top', 0.0, 0.06, 'solid', 'soot'),
    ], fabric='metal.iron')
    belt_p = P('umber', 0.04, [
        B('top', 0.0, 0.015, 'solid', 'brass'),
        B('bottom', 0.0, 0.015, 'solid', 'brass'),
    ], [
        PN(0.20, 0.80, 'dentils', 'brass', 'teal', 0.045),
    ], fabric='leather.cuir_bouilli')

    surcoat = torso_tube(gid_t, core.TOP - 0.004, core.KNEE - 0.05, 0.023, surcoat_p, n=48, rows=22,
                         hang_from=core.WAIST - 0.02, flare=0.082, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    slvs = tapered_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.009, rows=12, n=24)
    pre_expand_trunk_for_sleeves(surcoat, slvs)
    st_col = stand_collar(gid_t + '_gorget', P('brass', 0.03, [B('top', 0.0, 0.015, 'solid', 'teal')], fabric='metal.bronze'),
                          high=0.040)
    mantle = proud_collar_capelet(gid_t + '_mantle', 0.122, mantle_p, [surcoat], drop=0.100, v_point=0.025)
    belt_pt = proud_belt(gid_t + '_belt', core.WAIST - 0.042, core.WAIST + 0.028, belt_p, [surcoat], clearance=0.0096)
    pld_r = pauldron(gid_t + '_pauldron_R', R, P('teal', 0.04, [
        B('bottom', 0.0, 0.03, 'solid', 'brass'),
        B('bottom', 0.03, 0.12, 'fret', 'brass', 'teal', 0.05),
    ], fabric='metal.bronze'), reach=0.42, ease=0.034, flare_end=1.12)

    p_core, d_core = snap_on_part([surcoat, mantle], chest_front(core.CHEST + 0.01, 0.034), out_push=0.007)
    core_rim = rosette(gid_t + '_core_rim', p_core, d_core, np.array([1.0, 0.0, 0.0]), 0.036,
                       P('brass', 0.02, fabric='metal.gold'), n=14, thick=0.010)
    core_rim.role = 'trinket'
    core_rim.no_conform = True
    core_lens = rosette(gid_t + '_core_lens', p_core + d_core * 0.005, d_core, np.array([1.0, 0.0, 0.0]), 0.022,
                        P('sunorange', 0.01, [B('top', 0.0, 0.2, 'solid', 'yuniyellow')]), n=12, thick=0.008)
    core_lens.role = 'trinket'
    core_lens.no_conform = True
    p_bkl, d_bkl = snap_on_part(belt_pt, chest_front(core.WAIST - 0.008, 0.040), out_push=0.006)
    buckle = rosette(gid_t + '_buckle', p_bkl, d_bkl, np.array([1.0, 0.0, 0.0]), 0.028,
                     P('brass', 0.02, fabric='metal.gold'), n=12, thick=0.009)
    buckle.role = 'trinket'
    buckle.no_conform = True

    parts_t = [surcoat, st_col] + slvs + [mantle, pld_r, belt_pt, core_rim, core_lens, buckle]
    entries.append(yuni_assemble(gid_t, 'Sentinel Split Heraldic Surcoat, Orange-Core & Mantle', 'torso', 'yuni', parts_t))

    # GLOVES: Sentinel Armored Gauntlets (`yuni_m/f_sentinel_gloves`)
    gid_g = f'yuni_{sex}_sentinel_gloves'
    cuff_p = P('teal', 0.04, [B('top', 0.0, 0.04, 'solid', 'brass'), B('bottom', 0.0, 0.04, 'solid', 'brass')], fabric='metal.bronze')
    hand_p = P('slate', 0.03, [B('top', 0.0, 0.03, 'solid', 'brass')], fabric='metal.iron')
    parts_g = sealed_full_gloves(gid_g, cuff_p, hand_p, f0=0.54, ease=0.017, knuckle_paint=P('brass', 0.02, fabric='metal.gold'))
    entries.append(yuni_assemble(gid_g, 'Sentinel Verdigris & Gunmetal Armored Gauntlets', 'gloves', 'yuni', parts_g))
    return entries


def _build_yuni_breacher(sex, body_id):
    """8. Vault-Breacher / Hazmat Salvage Corps (`yuni_m/f_breacher_*`, 100% M+F parity, sealed hazmat enclosure)."""
    set_body(body_id)
    a, b, up, bk, left = head_frame()
    entries = []

    # HEAD: Sealed Pressurized Hazmat Dive-Helm & Bowl-Collar (`yuni_m/f_breacher_collar`, `covers_hair`, `covers_face`)
    gid_h = f'yuni_{sex}_breacher_collar'
    helm_p = P('teal', 0.03, [
        B('top', 0.0, 0.06, 'solid', 'yuniyellow'),
        B('bottom', 0.0, 0.08, 'dentils', 'repred', 'yuniyellow', 0.04),
    ], [
        PN(0.35, 0.65, 'caution_legion_stencil', 'yuniyellow', 'teal', 0.14),
    ], fabric='cloth.canvas.oiled')
    shell = yuni_full_head_shell(gid_h + '_dome', helm_p, f_top=1.14, f_bot=-0.11, ease=0.022, rows=16, n=40)
    # Pressurized viewport faceplate + dual side rebreather canisters snapped onto jaw
    p_vp, _ = snap_on_part(shell, a + (b - a) * 0.44 - bk * 0.115, out_push=0.005)
    vp_rim = rosette(gid_h + '_viewport_rim', p_vp, -bk, left, 0.052,
                     P('brass', 0.02, fabric='metal.bronze'), n=16, thick=0.012, rigid_joint='Head')
    vp_glass = rosette(gid_h + '_viewport_glass', p_vp - bk * 0.005, -bk, left, 0.038,
                       P('amber', 0.01, [B('top', 0.0, 0.25, 'solid', 'yuniyellow')], fabric='beads.glass'),
                       n=14, thick=0.009, rigid_joint='Head')
    filters = []
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        pf, df = snap_on_part(shell, a + (b - a) * 0.18 - bk * 0.075 + left * (sgn * 0.065), out_push=0.006)
        filters.append(rosette(f'{gid_h}_rebreather_{tag}', pf, df, up, 0.026,
                               P('yuniyellow', 0.03, [B('top', 0.0, 0.25, 'solid', 'repred')], fabric='metal.iron'),
                               n=12, thick=0.016, rigid_joint='Head'))
    entries.append(yuni_assemble(gid_h, 'Yuni Vault-Breacher Sealed Hazmat Dive-Helm', 'head', 'yuni',
                                 [shell, vp_rim, vp_glass] + filters, covers_hair=True, covers_face=True))

    # TORSO: Stencilled Hazmat Greatcoat (`yuni_m/f_breacher_coat`, `KNEE - 0.06`, `long=True`)
    gid_t = f'yuni_{sex}_breacher_coat'
    coat_p = P('teal', 0.04, [
        B('bottom', 0.0, 0.09, 'dentils', 'yuniyellow', 'teal', 0.06),
        B('top', 0.0, 0.05, 'solid', 'yuniyellow'),
    ], [
        PN(0.42, 0.58, 'caution_legion_stencil', 'repred', 'yuniyellow', 0.18),
        PN(0.18, 0.40, 'circuit_strata', 'yuniyellow', 'teal', 0.18),
        PN(0.60, 0.82, 'circuit_strata', 'yuniyellow', 'teal', 0.18),
    ], fabric='cloth.canvas.oiled')
    haz_yoke_p = P('yuniyellow', 0.03, [
        B('bottom', 0.0, 0.035, 'dentils', 'repred', 'soot', 0.04),
        B('top', 0.0, 0.025, 'solid', 'brass'),
    ], fabric='cloth.canvas.oiled')
    strap_p = P('yuniyellow', 0.03, [
        B('top', 0.0, 0.016, 'solid', 'soot'),
        B('bottom', 0.0, 0.016, 'solid', 'repred'),
    ], fabric='leather.polished')

    coat = torso_tube(gid_t, core.TOP - 0.004, core.KNEE - 0.06, 0.024, coat_p, n=46, rows=24,
                      hang_from=core.WAIST - 0.02, flare=0.088, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    slvs = tapered_sleeves(gid_t, 'wrist', 0.017, coat_p, ease_end=0.009, rows=12, n=24)
    pre_expand_trunk_for_sleeves(coat, slvs)
    st_col = stand_collar(gid_t + '_seal_ring', P('brass', 0.02, [B('top', 0.0, 0.02, 'solid', 'yuniyellow')], fabric='metal.bronze'),
                          high=0.044)
    yoke = proud_collar_capelet(gid_t + '_hazmat_yoke', 0.118, haz_yoke_p, [coat], drop=0.092)
    sash_pt = proud_crossed_sash(gid_t + '_strap', strap_p, [coat, yoke], width=0.052, clearance=0.0118)
    belt_parts = proud_pouch_belt(gid_t, strap_p, P('teal', 0.04, [B('top', 0.0, 0.03, 'solid', 'yuniyellow')]),
                                  [coat, sash_pt], clearance=0.0096)
    p_reg, d_reg = snap_on_part([coat, yoke, sash_pt], chest_front(core.CHEST + 0.01, 0.042), out_push=0.008)
    reg_box = blob(gid_t + '_regulator', p_reg, (0.056, 0.026, 0.052),
                   P('brass', 0.02, [B('top', 0.0, 0.25, 'solid', 'godteal')], fabric='metal.bronze'),
                   n=12, rows=5, out=d_reg, role='trinket')
    reg_box.no_conform = True
    parts_t = [coat, st_col] + slvs + [yoke, sash_pt] + belt_parts + [reg_box]
    entries.append(yuni_assemble(gid_t, 'Yuni Vault-Breacher Stencilled Hazmat Greatcoat', 'torso', 'yuni', parts_t))

    # GLOVES: Sealed Rubberized Hazmat Gauntlets (`yuni_m/f_breacher_gloves`)
    gid_g = f'yuni_{sex}_breacher_gloves'
    g_cuff_p = P('yuniyellow', 0.03, [B('top', 0.0, 0.04, 'solid', 'repred'), B('bottom', 0.0, 0.04, 'solid', 'soot')], fabric='leather.polished')
    g_hand_p = P('soot', 0.04, [B('top', 0.0, 0.03, 'solid', 'yuniyellow')], fabric='rubber.tyre')
    parts_g = sealed_full_gloves(gid_g, g_cuff_p, g_hand_p, f0=0.54, ease=0.017)
    entries.append(yuni_assemble(gid_g, 'Yuni Vault-Breacher Sealed Hazmat Gauntlets', 'gloves', 'yuni', parts_g))

    # FEET: Heavy Chemical Salvage Boots (`yuni_m/f_breacher_boots`)
    gid_f = f'yuni_{sex}_breacher_boots'
    boot_p = P('yuniyellow', 0.04, [
        B('bottom', 0.0, 0.05, 'solid', 'repred'),
        B('top', 0.0, 0.06, 'stripes', 'soot', 'yuniyellow', 0.03),
    ], fabric='leather.polished')
    parts_f = boots(gid_f, P('soot', 0.08), boot_p, top=0.48, ease_top=0.024)
    entries.append(yuni_assemble(gid_f, 'Yuni Vault-Breacher Heavy Salvage Boots', 'feet', 'yuni', parts_f))
    return entries


def _build_rehomed_abyssal(sex, body_id):
    """Legacy Sahelian re-homed pieces (`abyssal_m/f_peasant_*`, `abyssal_m/f_trade_*`) kept for backward compatibility."""
    set_body(body_id)
    entries = []
    gid_pt = f'abyssal_{sex}_peasant_boubou'
    marsh_cloth = P('teal', 0.05, [
        B('bottom', 0.0, 0.015, 'solid', 'gold'),
        B('bottom', 0.018, 0.08, 'bogolan', 'cream', 'holyred', 0.06),
        B('top', 0.0, 0.015, 'solid', 'gold'),
        B('top', 0.03, 0.09, 'steps', 'gold', 'teal', 0.06),
    ])
    if sex == 'm':
        p_boubou = torso_tube(gid_pt, core.TOP, core.CROTCH - 0.16, 0.018, marsh_cloth,
                              hang_from=core.WAIST - 0.02, hang_side=core.WAIST,
                              flare=0.085, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    else:
        p_boubou = torso_tube(gid_pt, core.TOP, core.WAIST - 0.034, 0.015, marsh_cloth, hull_from=core.CHEST + 0.02)
        p_boubou.cloth = None
    parts_pt = [p_boubou] + sleeves(gid_pt, 'elbow', 0.024, P('teal', 0.05, [B('bottom', 0.0, 0.035, 'steps', 'gold', 'holyred', 0.04)]),
                                    ease_end=0.05, rows=6, wide=True)
    entries.append(yuni_assemble(gid_pt, 'Abyssal Marsh-Weaver Boubou' if sex == 'm' else 'Abyssal Marsh-Weaver Blouse',
                                 'torso', 'abyssal', parts_pt))
    if sex == 'm':
        gid_pl = 'abyssal_m_peasant_trousers'
        entries.append(yuni_assemble(gid_pl, 'Abyssal Marsh Trousers', 'legs', 'abyssal',
                                     trousers(gid_pl, P('cream', 0.05, [B('bottom', 0.0, 0.025, 'solid', 'holyred')]),
                                              ease=0.008, ease_end=0.014, cuff=core.ANKLE + 0.04), legged=True))
    else:
        gid_pl = 'abyssal_f_peasant_wrapper'
        wrap_p = P('holyred', 0.05, [
            B('top', 0.0, 0.03, 'solid', 'gold'),
            B('bottom', 0.0, 0.02, 'solid', 'gold'),
            B('bottom', 0.025, 0.12, 'bogolan', 'cream', 'teal', 0.07),
        ])
        w_tube = torso_tube(gid_pl, core.WAIST + 0.01, core.ANKLE + 0.06, 0.014, wrap_p,
                            hang_from=core.WAIST - 0.02, flare=0.11, group_below=core.CROTCH + 0.04, rows=22, hull_from=core.WAIST)
        entries.append(yuni_assemble(gid_pl, 'Abyssal Lacquer-Red & Teal Wrapper', 'legs', 'abyssal', [w_tube], legged=False))
    gid_pf = f'abyssal_{sex}_sandals'
    entries.append(yuni_assemble(gid_pf, 'Abyssal Delta Sandals', 'feet', 'abyssal',
                                 sandal(gid_pf, P('umber', 0.08), P('teal', 0.05))))
    if sex == 'm':
        gid_ph = 'abyssal_m_peasant_hat'
        parts_ph = [
            brim(gid_ph, 0.74, 0.20, P('sand', 0.07, [
                B('top', 0.0, 0.3, 'rays', 'teal', 'sand', 0.025),
                B('bottom', 0.0, 0.018, 'solid', 'holyred'),
            ], fabric='straw.reed.plaited'), droop=0.06, rows=6, n=40, ease=0.012),
            head_rings(gid_ph + '_crown', 0.74, 1.0, 0.016, P('holyred', 0.04, [B('bottom', 0.0, 0.02, 'solid', 'gold')]), n=32, rows=5, apex=True),
            horn(gid_ph + '_tip', [J('Head', 'tail'), J('Head', 'tail') + np.array([0, 0, 0.17])], 0.05, 0.006,
                 P('gold', 0.03, [B('top', 0.0, 0.3, 'stripes', 'holyred', 'gold', 0.0)], fabric='metal.gold'), n=16, rows=6),
        ]
        entries.append(yuni_assemble(gid_ph, 'Abyssal Gilded-Tip Reed Cone Hat', 'head', 'abyssal', parts_ph, covers_hair=True))
    else:
        gid_ph = 'abyssal_f_peasant_wrap'
        parts_ph = [head_rings(gid_ph, 0.50, 1.0, 0.03, P('godteal', 0.04, [B('bottom', 0.0, 0.025, 'solid', 'holyred')]), n=32, rows=8, apex=True)]
        entries.append(yuni_assemble(gid_ph, 'Abyssal Teal & Lacquer Head-Wrap', 'head', 'abyssal', parts_ph, covers_hair=True))
    return entries


def build_yuni_kit(include_abyssal=False):
    """Build all Yuni male & female tiers (`01..08`: `peasant`, `trade`, `noble`/`emmo`, `trooper`, `geomancer`, `sentinel`, `breacher`)."""
    entries = []
    for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
        entries.extend(_build_yuni_peasant(sex, body_id))
        entries.extend(_build_yuni_trade(sex, body_id))
        entries.extend(_build_yuni_noble(sex, body_id))
        entries.extend(_build_yuni_trooper(sex, body_id))
        entries.extend(_build_yuni_geomancer(sex, body_id))
        entries.extend(_build_yuni_sentinel(sex, body_id))
        entries.extend(_build_yuni_breacher(sex, body_id))
        if include_abyssal:
            entries.extend(_build_rehomed_abyssal(sex, body_id))
    set_body('mpfb_male')
    return entries


def build_yuni_peoples_entry():
    """Return the updated `peoples.json` entry for `yuni` with 100% M+F parity across all 14 tiers
    (populating `female.sentinel` and `female.breacher` + paired M/F gauntlets, keeping Tier 14 verbatim)."""
    peoples_data = json.loads((ROOT / 'data' / 'peoples.json').read_text(encoding='utf-8'))
    yuni_src = next(p for p in peoples_data['peoples'] if p.get('id') == 'yuni')
    yuni_ent = copy.deepcopy(yuni_src)

    m_out = yuni_ent['outfits']['male']
    f_out = yuni_ent['outfits']['female']

    m_out['sentinel'] = {
        'head': 'yuni_m_sentinel_helm',
        'torso': 'yuni_m_sentinel_mantle',
        'gloves': 'yuni_m_sentinel_gloves',
        'legs': 'yuni_m_trooper_breeches',
        'feet': 'yuni_m_trooper_puttees',
        'hold': {'R': 'relic_ornate_assault_rifle'},
    }
    m_out['breacher'] = {
        'head': 'yuni_m_breacher_collar',
        'torso': 'yuni_m_breacher_coat',
        'gloves': 'yuni_m_breacher_gloves',
        'legs': 'yuni_m_trooper_breeches',
        'feet': 'yuni_m_breacher_boots',
    }

    # Preserve exact tier ordering across `female` (`01..14`) matching `tiers`
    ordered_f = {}
    for tid, _ in yuni_ent['tiers']:
        if tid == 'sentinel':
            ordered_f['sentinel'] = {
                'head': 'yuni_f_sentinel_helm',
                'torso': 'yuni_f_sentinel_mantle',
                'gloves': 'yuni_f_sentinel_gloves',
                'legs': 'yuni_f_trooper_breeches',
                'feet': 'yuni_f_trooper_puttees',
                'hold': {'R': 'relic_ornate_assault_rifle'},
            }
        elif tid == 'breacher':
            ordered_f['breacher'] = {
                'head': 'yuni_f_breacher_collar',
                'torso': 'yuni_f_breacher_coat',
                'gloves': 'yuni_f_breacher_gloves',
                'legs': 'yuni_f_trooper_breeches',
                'feet': 'yuni_f_breacher_boots',
            }
        elif tid in f_out:
            ordered_f[tid] = f_out[tid]
    for extra_k, extra_v in f_out.items():
        if extra_k not in ordered_f:
            ordered_f[extra_k] = extra_v
    yuni_ent['outfits']['female'] = ordered_f
    return yuni_ent


def build_yuni_manifest():
    """Compile all 13 procedural Yuni tiers (`yuni.py` + `build_yuni_military.py`) and write `yuni_manifest.json`."""
    from .build_yuni_military import build_yuni_military_kit
    t0 = time.perf_counter()
    kit_entries = []
    kit_entries.extend(build_yuni_kit(include_abyssal=False))
    kit_entries.extend(build_yuni_military_kit())
    peoples_entry = build_yuni_peoples_entry()

    manifest_path = CULTURES_DIR / 'yuni_manifest.json'
    manifest_data = {
        'culture': 'yuni',
        'kit_entries': kit_entries,
        'peoples_entry': peoples_entry,
    }
    manifest_path.write_text(json.dumps(manifest_data, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = sum(1 for e in kit_entries if e.get('_body') == 'mpfb_male')
    n_f = sum(1 for e in kit_entries if e.get('_body') == 'mpfb_female')
    print(f'Compiled {len(kit_entries)} procedural Yuni pieces ({n_m} male, {n_f} female) in {dt:.2f}s -> {manifest_path}')
    return manifest_data


if __name__ == '__main__':
    build_yuni_manifest()
