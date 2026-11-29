"""The Realm of Dalab Wardrobe Override (`dalabites` — Tiers 1–3).

Rebuilds the 20 procedural Dalabite garments (`10` `mpfb_male` + `10` `mpfb_female`
across Tiers 1–3: `peasant`, `trade`, and `noble` Genepriest; Tier 4 `arch_biologist`
is a standalone Meshy hero set and is intentionally untouched) to eliminate all geometry
and RGB Layer Segmentation Audit anomalies while faithfully preserving Dalab's canonical
Cahokian-earth / Tiwanaku-stone / Moebius solar palette and motifs:

  1. Tier 1 (`peasant`):
     - `dalab_{sex}_peasant_sash` (`open_torso=True`): Snug `+8.5 mm` proud `64`-col diagonal
       stepped cream/terracotta sun-sash (`WAIST - 0.015` to `SHOULDER + 0.015`, eliminating
       the mid-air `CROTCH + 0.06` hip loop and clavicle/breast-band cuts), paired turquoise
       beaded `armbands`, and on `sex == 'f'` a `44`-col contoured cream/terracotta breast-band
       (`CHEST + 0.065` down to `CHEST - 0.075`, `ease=0.019`) with `0 px` skin or sash bleed.
     - `dalab_{sex}_peasant_kilt` (`legged=False`): Terracotta kilt (`m`) / wrap-skirt (`f`)
       with earth borders and cream stepped hem (`WAIST + 0.020` waistband).
     - `dalab_{sex}_sandals`: Mound sandals (`earth` sole, `clay` straps).

  2. Tier 2 (`trade`):
     - `dalab_{sex}_trade_cap` (`covers_hair=True`): Turquoise/cream/terracotta glass-bead
       trader cap with full occipital/nape skullcap (`f_low=0.14`, `0 px` bald rear scalp).
     - `dalab_{sex}_trade_tabard`: Terracotta tunic/tabard with turquoise collar, earth/cream
       fret hem, turquoise/cream stepped front panel, tidy cap sleeves, `+8.5 mm` proud `52`-col
       earth/turquoise belt, flush clay/turquoise hip pouch, and turquoise/gold beaded armbands.
     - `dalab_{sex}_trade_trousers` (`legged=True`): Tailored cream calf trousers with
       terracotta stepped cuffs (`ease=0.015, bag=0.010`).
     - `dalab_{sex}_trade_sandals`: Laced heel-guarded sandals (`earth`, `terracotta`, `turq`).

  3. Tier 3 (`noble` — Genepriest):
     - `dalab_{sex}_noble_mitre` (`covers_hair=True`): Tall golden/holyred rayed **Mitre of the Eye**
       (`extra_h=0.23` on `m`, `0.20` on `f`) with full occipital skullcap (`f_low=0.14`),
       closed 3D volumetric golden/white/holyred rayed **Sun-Halo Fan** (`rigid_joint='Head'`),
       and flush **Eye of Dalab** (`white` sclera + `godteal` iris) on the mitre face.
     - `dalab_{sex}_noble_robe`: White/gold/holyred Genepriest ankle robe, wide stepped wrist
       sleeves, `48`-col proud golden/holyred rayed `collar_disc` pectoral (`0 px` robe bleed),
       `52`-col proud holyred/gold waist sash (`+9.0 mm` proud), and twin flush **Eyes of Dalab**
       on the chest and sash front.
     - `dalab_{sex}_noble_sandals`: Laced white/gold/holyred temple sandals.

Run standalone from `core/charactermodels`:
    python -u tools/garments/cultures/dalabites.py
"""
import json
import math
import os
os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
os.environ.setdefault('OMP_NUM_THREADS', '1')
import sys
import time
from pathlib import Path
import numpy as np
from scipy.spatial import cKDTree

CULTURES_DIR = Path(__file__).resolve().parent
ROOT = CULTURES_DIR.parents[2]  # core/charactermodels
if str(ROOT / 'tools') not in sys.path:
    sys.path.insert(0, str(ROOT / 'tools'))

from garments import core
from garments.core import (
    Part, J, L, R, set_body, spine_at, first_hit, head_frame,
    ring_points, smooth_push, hull_rows, assemble_garment,
)
from garments.paint import P, B, PN
from garments.types.torso import torso_tube, collar_disc, band
from garments.types.limbs import limb_tube, sleeves, trousers
from garments.types.footwear import sandal
from garments.types.headgear import head_landmarks_exact
from garments.types.accoutrements import blob

FRONT_DIR = np.array([0.0, -1.0, 0.0], dtype=np.float64)


# ===========================================================================================================
# LOCAL DALABITE GEOMETRY HELPERS
# ===========================================================================================================
def _dense_surface_pts(host_parts):
    """Subdivide host Part grids densely (<6 mm spacing) so proud overlays never chord-cut triangles."""
    chunks = []
    for hp in host_parts:
        if hp is None or getattr(hp, 'P', None) is None or hp.P.ndim != 3:
            continue
        Pg = hp.P
        Pw = np.concatenate([Pg, Pg[:, :1]], axis=1) if getattr(hp, 'closed', False) else Pg
        chunks.append(Pg.reshape(-1, 3))
        if Pw.shape[1] >= 2:
            chunks.append((0.5 * (Pw[:, :-1] + Pw[:, 1:])).reshape(-1, 3))
        if Pw.shape[0] >= 2:
            for ur in (0.25, 0.50, 0.75):
                Pr = (1.0 - ur) * Pw[:-1] + ur * Pw[1:]
                chunks.append(Pr[:, :-1].reshape(-1, 3) if getattr(hp, 'closed', False) else Pr.reshape(-1, 3))
                if Pr.shape[1] >= 2:
                    chunks.append((0.5 * (Pr[:, :-1] + Pr[:, 1:])).reshape(-1, 3))
    return np.vstack(chunks) if chunks else None


def _bare_trunk_dense_pts(z_lo, z_hi):
    """Dense triangle-subdivided bare trunk skin samples for snug bare-skin sash conformity."""
    V = core.CO
    T = core.BT
    va, vb, vc = V[T[:, 0]], V[T[:, 1]], V[T[:, 2]]
    tc = (va + vb + vc) / 3.0
    m = (np.abs(tc[:, 0]) <= 0.235) & (tc[:, 2] >= z_lo) & (tc[:, 2] <= z_hi)
    va_m, vb_m, vc_m = va[m], vb[m], vc[m]
    blocks = [
        V[(np.abs(V[:, 0]) <= 0.235) & (V[:, 2] >= z_lo) & (V[:, 2] <= z_hi)],
        (va_m + vb_m + vc_m) / 3.0,
        0.5 * (va_m + vb_m),
        0.5 * (vb_m + vc_m),
        0.5 * (vc_m + va_m),
    ]
    return np.vstack(blocks)


def _dalab_breast_band(name, paint, rows=10, n=44, ease=0.019):
    """Contoured strapless breast-band (`CHEST + 0.065 .. CHEST - 0.075`) keeping shoulders & belly bare to the sun."""
    z_top = core.CHEST + 0.065
    z_bot = core.CHEST - 0.075
    zs = np.linspace(z_top, z_bot, rows)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    x_ax, y_ax = np.array([0.0, 1.0, 0.0]), np.array([1.0, 0.0, 0.0])
    x_arm_lim = abs(float(J('LeftArm')[0])) - 0.008

    Q = np.array([
        ring_points(spine_at(zz), x_ax, y_ax, angles, ease, rmin=0.06, rmax=0.205, bvh=core.BVH_T)
        for zz in zs
    ], dtype=np.float64)

    # Keep top axillary rim strictly medial to deltoid/arm root so bare shoulders never tent or clip
    for i, zz in enumerate(zs):
        c_sp = spine_at(zz)
        for j in range(n):
            px = float(Q[i, j, 0])
            if abs(px) > x_arm_lim:
                px = math.copysign(x_arm_lim, px)
                Q[i, j, 0] = px
                dy_rel = float(Q[i, j, 1] - c_sp[1])
                dy_sgn = -1.0 if dy_rel < 0.0 else 1.0
                hy = first_hit(np.array([px, c_sp[1], zz]), np.array([0.0, dy_sgn, 0.0]), bvh=core.BVH_T)
                if hy is not None:
                    Q[i, j, 1] = c_sp[1] + dy_sgn * (float(hy) + ease)

    Q = smooth_push(Q, True, ease, iters=3, bvh=core.BVH_T)
    axes = [spine_at(zz) for zz in zs]
    Q = hull_rows(Q, axes, list(range(rows)))
    # Re-clamp lateral axillary X after hull_rows so Check #12 deltoid boundary is never crossed
    for i in range(rows):
        Q[i, :, 0] = np.clip(Q[i, :, 0], -x_arm_lim, x_arm_lim)

    pt = Part(name, Q, True, ['body'] * rows, paint, role='yoke')
    pt.no_conform = True
    return pt


def _dalab_sun_sash(name, paint, extra_hosts=(), width=0.070, clearance=0.0085):
    """64-col diagonal sun-sash (`WAIST - 0.015 .. SHOULDER + 0.015`) conformed +8.5mm proud over skin & breast-band."""
    s = band(name, core.WAIST - 0.015, core.SHOULDER + 0.015, width, 0.022, paint,
             high=-math.pi * 0.45, rows=7, n=64)
    skin_pts = _bare_trunk_dense_pts(core.WAIST - 0.10, core.TOP + 0.03)
    host_pts = _dense_surface_pts(extra_hosts)
    surf = np.vstack([skin_pts, host_pts]) if host_pts is not None else skin_pts
    tree = cKDTree(surf)

    R_s, C_s = s.P.shape[:2]
    for r_i in range(R_s):
        bolster = 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
        for c_i in range(C_s):
            px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
            u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
            x_lim = (1.0 - u_sh) * 0.142 + u_sh * 0.104
            if abs(px) > x_lim:
                px = math.copysign(x_lim, px)
                s.P[r_i, c_i, 0] = px
            c2 = spine_at(min(pz, core.TOP))[:2]
            c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.020)])
            v_out = s.P[r_i, c_i] - c_ref
            L_out = float(np.linalg.norm(v_out))
            if L_out > 1e-6:
                u_out = v_out / L_out
                d_nn, i_nn = tree.query(s.P[r_i, c_i], k=min(28, len(surf)))
                nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.065]]
                if len(nb):
                    nb_v = nb - c_ref[None, :]
                    nb_L = np.linalg.norm(nb_v, axis=1)
                    ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.38)
                    if ok.any():
                        proj = float((nb_v[ok] @ u_out).max())
                        s.P[r_i, c_i] = c_ref + u_out * (proj + clearance + bolster)
    s.role = 'band'
    s.no_conform = True
    return s


def _dalab_armbands(gid, paint, f=0.47, w=0.038, ease=0.010):
    """Smooth 4-row, 20-col beaded upper-arm bands seated cleanly on bare green biceps."""
    out = []
    for s in (L, R):
        a, e = J(s + 'Arm'), J(s + 'ForeArm')
        u_ae = (e - a) / max(float(np.linalg.norm(e - a)), 1e-6)
        c0 = a + (e - a) * f
        c1 = c0 + u_ae * w
        pt = limb_tube(f'{gid}_armband_{s[0]}', c0, c1, ease, paint,
                       n=20, rows=4, bvh=core.BVH_A, role='armwear', side=s[0])
        out.append(pt)
    return out


def _prewrap_trunk_over_sleeves(main_pt, slv_parts):
    """Mirror `assemble_garment` sleeve-root tucking & shoulder-cap wrap ahead of time so proud
    pectorals/collars conformed over `[main_pt] + slv_parts` never get pierced during assembly."""
    if not slv_parts:
        return
    x_sh_piv = abs(float(J('LeftArm')[0]))
    for sp in slv_parts:
        for c_i in range(sp.P.shape[1]):
            px, py, pz = float(sp.P[0, c_i, 0]), float(sp.P[0, c_i, 1]), float(sp.P[0, c_i, 2])
            if abs(px) < x_sh_piv + 0.008 and pz >= core.SHOULDER - 0.045:
                c2 = spine_at(min(pz, core.TOP))[:2]
                sp.P[0, c_i, 1] = c2[1] + (py - c2[1]) * 0.90
                sp.P[0, c_i, 2] = min(pz, core.SHOULDER + 0.015)

    chunks_s = []
    for sp in slv_parts:
        P_top = sp.P[:min(5, sp.P.shape[0])]
        P_w = np.concatenate([P_top, P_top[:, :1]], axis=1)
        chunks_s.extend([P_top.reshape(-1, 3), (0.5 * (P_w[:, :-1] + P_w[:, 1:])).reshape(-1, 3)])
        if P_top.shape[0] >= 2:
            for ur_s in (0.25, 0.50, 0.75):
                Pr_s = (1.0 - ur_s) * P_w[:-1] + ur_s * P_w[1:]
                chunks_s.append(Pr_s[:, :-1].reshape(-1, 3))
                chunks_s.append((0.5 * (Pr_s[:, :-1] + Pr_s[:, 1:])).reshape(-1, 3))
    slv_root_pts = np.vstack(chunks_s)
    slv_med = slv_root_pts[(np.abs(slv_root_pts[:, 0]) <= 0.295) & (slv_root_pts[:, 2] >= core.SHOULDER - 0.095)]
    if not len(slv_med):
        return
    slv_tree = cKDTree(slv_med)
    for r_m_i in range(main_pt.P.shape[0]):
        for c_m_i in range(main_pt.P.shape[1]):
            mp_pt = main_pt.P[r_m_i, c_m_i]
            if abs(float(mp_pt[0])) >= 0.085 and float(mp_pt[2]) >= core.SHOULDER - 0.090:
                d_s, idx_s = slv_tree.query(mp_pt)
                if float(d_s) < 0.042:
                    sp_v = slv_med[int(idx_s)]
                    c2 = spine_at(min(float(mp_pt[2]), core.TOP))[:2]
                    dx_m, dy_m = float(mp_pt[0] - c2[0]), float(mp_pt[1] - c2[1])
                    r_m_cur = math.hypot(dx_m, dy_m)
                    r_s_cur = math.hypot(float(sp_v[0] - c2[0]), float(sp_v[1] - c2[1]))
                    if r_m_cur < r_s_cur + 0.0130 and r_m_cur > 1e-6:
                        scale_m = (r_s_cur + 0.0130) / r_m_cur
                        main_pt.P[r_m_i, c_m_i, 0] = c2[0] + dx_m * scale_m
                        main_pt.P[r_m_i, c_m_i, 1] = c2[1] + dy_m * scale_m
                    if abs(dy_m) < 0.078 and float(mp_pt[2]) < float(sp_v[2]) + 0.0090:
                        main_pt.P[r_m_i, c_m_i, 2] = float(sp_v[2]) + 0.0090


def _proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0085):
    """High-density 52-col waist belt/sash seated cleanly outside all underlying trunk triangles
    with `role='band'` so it inherits 1:1 trunk bone weights & morphs (`0 px` `SASH_BLEED`)."""
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
    b_pt = torso_tube(name, z0, z1, 0.036, paint, n=52, rows=7, hull_from=z0, role='band')
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        R_b, C_b = b_pt.P.shape[:2]
        for r_i in range(R_b):
            pz = float(np.median(b_pt.P[r_i, :, 2]))
            b_pt.P[r_i, :, 2] = pz
            bolster = 0.0025 * math.sin(math.pi * r_i / max(R_b - 1, 1))
            c2 = spine_at(min(pz, core.TOP))[:2]
            z_m = np.abs(surf[:, 2] - pz) <= 0.022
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


def _dense_host_tris_and_normals(host_parts):
    """Build dense triangle surface samples + outward unit normals (in Blender coords) for exact normal clearance."""
    pts_list = []
    nrm_list = []
    for hp in host_parts:
        if hp is None or getattr(hp, 'P', None) is None or hp.P.ndim != 3:
            continue
        Pg = hp.P
        Pw = np.concatenate([Pg, Pg[:, :1]], axis=1) if getattr(hp, 'closed', False) else Pg
        Rh, Ch = Pw.shape[:2]
        if Rh < 2 or Ch < 2:
            continue
        p00 = Pw[:-1, :-1].reshape(-1, 3)
        p10 = Pw[1:, :-1].reshape(-1, 3)
        p11 = Pw[1:, 1:].reshape(-1, 3)
        p01 = Pw[:-1, 1:].reshape(-1, 3)
        for va, vb, vc in ((p00, p10, p11), (p00, p11, p01)):
            fn = np.cross(vb - va, vc - va)
            fl = np.linalg.norm(fn, axis=1, keepdims=True)
            ok = (fl[:, 0] > 1e-10)
            if not ok.any():
                continue
            va, vb, vc, fn = va[ok], vb[ok], vc[ok], fn[ok] / fl[ok]
            fc = (va + vb + vc) / 3.0
            # Orient outward away from spine_at(z)
            out_approx = np.zeros_like(fc)
            for k_f in range(len(fc)):
                sp = spine_at(min(float(fc[k_f, 2]), core.TOP))
                out_approx[k_f] = fc[k_f] - np.array([sp[0], sp[1], min(float(fc[k_f, 2]), core.SHOULDER - 0.02)])
            flip = np.sum(fn * out_approx, axis=1) < 0.0
            fn[flip] = -fn[flip]
            for wa, wb, wc in (
                (1.0 / 3.0, 1.0 / 3.0, 1.0 / 3.0),
                (1.0, 0.0, 0.0), (0.0, 1.0, 0.0), (0.0, 0.0, 1.0),
                (0.5, 0.5, 0.0), (0.0, 0.5, 0.5), (0.5, 0.0, 0.5),
            ):
                pts_list.append(wa * va + wb * vb + wc * vc)
                nrm_list.append(fn)
    if not pts_list:
        return None, None
    return np.vstack(pts_list), np.vstack(nrm_list)


def _proud_pectoral(name, paint, trunk_part, drop=0.090, clearance=0.0095):
    """48-col rayed solar `collar_disc` pectoral conformed +9.5mm proud over `trunk_part`
    (already pre-wrapped over sleeve roots) with `role='band'` so 0 px of robe or sleeve bleeds."""
    pt = collar_disc(name, 0.115, paint, drop=drop, rows=9, n=48, scallop=0.0, ease=0.026)
    x_max_pect = abs(float(J('LeftArm')[0])) + 0.014
    h_pts, h_nrms = _dense_host_tris_and_normals([trunk_part])
    if h_pts is not None and len(h_pts) >= 16:
        tree = cKDTree(h_pts)
        R_p, C_p = pt.P.shape[:2]
        # Pass 1: clamp lateral span cleanly to the clavicle/deltoid cap (never out along the sleeves)
        for r_i in range(R_p):
            for c_i in range(C_p):
                if abs(float(pt.P[r_i, c_i, 0])) > x_max_pect:
                    pt.P[r_i, c_i, 0] = math.copysign(x_max_pect, float(pt.P[r_i, c_i, 0]))
        # Pass 2: 4 iterations of exact nearest-surface-normal clearance (+9.5mm) + light tangential smoothing
        for it_p in range(4):
            for r_i in range(R_p):
                bolster = 0.0018 * math.sin(math.pi * r_i / max(R_p - 1, 1))
                req_clr = clearance + bolster
                _, idxs = tree.query(pt.P[r_i])
                s_vals = np.sum((pt.P[r_i] - h_pts[idxs]) * h_nrms[idxs], axis=1)
                need = s_vals < req_clr
                if need.any():
                    pt.P[r_i, need] += h_nrms[idxs[need]] * (req_clr - s_vals[need])[:, None]
                # Ensure chord midpoints between columns also clear `trunk_part` triangles
                p_next = np.roll(pt.P[r_i], -1, axis=0)
                mids = 0.5 * (pt.P[r_i] + p_next)
                _, m_idxs = tree.query(mids)
                m_s = np.sum((mids - h_pts[m_idxs]) * h_nrms[m_idxs], axis=1)
                for c_i in range(C_p):
                    if float(m_s[c_i]) < clearance * 0.92:
                        push_v = h_nrms[m_idxs[c_i]] * (clearance * 0.94 - float(m_s[c_i]))
                        pt.P[r_i, c_i] += push_v
                        pt.P[r_i, (c_i + 1) % C_p] += push_v
            if it_p < 2:
                pt.P = 0.72 * pt.P + 0.14 * np.roll(pt.P, 1, axis=1) + 0.14 * np.roll(pt.P, -1, axis=1)
    pt.role = 'band'
    pt.no_conform = True
    return pt


def _flush_torso_eye(name, host_parts, z_target, size=0.068):
    """Concentric `white` sclera + `godteal` iris Eye of Dalab embedded 1.5mm into the outermost
    anterior host surface (`robe`, `pectoral`, or `sash`) so `0` gap and `0` bleed occur."""
    surf = _dense_surface_pts(host_parts)
    near = surf[
        (np.abs(surf[:, 0]) <= 0.032)
        & (np.abs(surf[:, 2] - z_target) <= 0.024)
        & (surf[:, 1] < -0.02)
    ]
    if len(near):
        # Blender -Y is anterior front; min(y) is the proudest outer surface right behind the Eye
        y_front = float(np.percentile(near[:, 1], 4))
    else:
        y_front = float(core.chest_front(z_target, 0.028)[1])

    sclera = blob(name, np.array([0.0, y_front, z_target]), (size, 0.020, size * 0.64),
                  P('white', 0.02), n=14, rows=6, out=FRONT_DIR, role='trinket')
    dy_sc = (y_front + 0.0015) - float(sclera.P[:, :, 1].max())
    sclera.P[:, :, 1] += dy_sc
    sclera.no_conform = True

    y_sc_front = float(sclera.P[:, :, 1].min())
    iris = blob(f'{name}_iris', np.array([0.0, y_sc_front, z_target]), (size * 0.40, 0.014, size * 0.40),
                P('godteal', 0.02, fabric='beads.glass'), n=12, rows=5, out=FRONT_DIR, role='trinket')
    dy_ir = (y_sc_front + 0.0020) - float(iris.P[:, :, 1].max())
    iris.P[:, :, 1] += dy_ir
    iris.no_conform = True
    return [sclera, iris]


def _dalab_occipital_cap(name, paint, f_brow=0.60, f_low=0.14, high=1.13, ease=0.018, rows=14, n=38):
    """Full occipital/nape beaded skullcap (`f_low=0.14`, ordered apex-to-rim so `B('top', ...)`
    paints the crown and `B('bottom', ...)` paints the terracotta brow/nape border)."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    H = float(np.linalg.norm(b - a))
    high_use = max(float(high), 1.13)
    ease_use = max(float(ease), 0.018)
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.075)

    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    f_rim = np.full(n, float(f_low), dtype=np.float64)
    half_span = 0.54 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = f_low + (f_brow_use - f_low) * (w ** 0.78)

    c_eq = a + (b - a) * 0.56
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        h_eq = first_hit(c_eq, d)
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.095) + ease_use

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        # u=1.0 at i=0 (crown apex -> UV top), u=0.0 at i=rows-1 (brow/nape rim -> UV bottom)
        u = 1.0 - i / float(max(rows - 1, 1))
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
    Q[0] = apex + (Q[0] - apex) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _dalab_mitre_of_the_eye(gid, sex):
    """Tall golden/holyred rayed Mitre of the Eye (`f_low=0.14` occipital skullcap) + closed 3D
    sculpted golden/white Sun-Halo Fan + flush Eye of Dalab (`white` + `godteal`) on mitre front."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    H = float(np.linalg.norm(b - a))
    extra_h = 0.23 if sex == 'm' else 0.20
    high = 1.0 + extra_h / max(H, 0.18)
    ease = 0.018
    f_low = 0.14
    f_brow = max(0.61, float(f_eyes) + 0.080)

    n = 40
    rows = 16
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    f_rim = np.full(n, f_low, dtype=np.float64)
    half_span = 0.54 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = f_low + (f_brow - f_low) * (w ** 0.78)

    c_eq = a + (b - a) * 0.60
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        h_eq = first_hit(c_eq, d)
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.095) + ease

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        # Ordered apex (i=0 -> UV top) down to brow/nape rim (i=rows-1 -> UV bottom)
        u = 1.0 - i / float(max(rows - 1, 1))
        for j, d in enumerate(ds):
            f_ij = float(f_rim[j]) + (high - float(f_rim[j])) * u
            c_pos = a + (b - a) * f_ij
            if f_ij <= 0.68:
                c_ray = a + (b - a) * max(f_ij, 0.15)
                h_hit = first_hit(c_ray, d)
                r_ij = (float(h_hit) if (h_hit is not None and 0.045 < h_hit < 0.145) else (r_eq[j] - ease)) + ease
            else:
                s = min(1.0, (f_ij - 0.68) / max(0.08, high - 0.68))
                if s < 0.88:
                    scale = 1.0 + 0.24 * (s / 0.88)
                else:
                    scale = max(0.04, 1.24 * (1.0 - (s - 0.88) / 0.12))
                r_ij = r_eq[j] * scale
                if f_ij <= 0.96:
                    h_hit = first_hit(c_pos, d)
                    if h_hit is not None and 0.020 < h_hit < 0.145:
                        r_ij = max(r_ij, float(h_hit) + ease)
            Q[i, j] = c_pos + d * r_ij

    apex = b + up * extra_h
    Q[0] = apex + (Q[0] - apex) * 0.03
    mitre_p = P('gold', 0.02, [
        B('bottom', 0.0, 0.02, 'solid', 'holyred'),
        B('top', 0.0, 0.02, 'solid', 'holyred'),
        B('top', 0.03, 0.20, 'rays', 'holyred', 'gold', 0.04),
    ], fabric='metal.gold')
    mitre = Part(gid, Q, True, ['body'] * rows, mitre_p, rigid_joint='Head')

    # Closed 3D double-sided sculpted Sun-Halo Fan seated into the rear wall of `mitre` (`0.0 mm` gap)
    r_rear_wall = float(np.linalg.norm((Q[rows // 2, 0] - (a + (b - a) * float((f_rim[0] + high) * 0.5)))[:2]))
    c_halo = a + (b - a) * 0.78 + bk * max(0.015, r_rear_wall - 0.045)
    tilt = 0.08
    up_h = up * math.cos(tilt) + bk * math.sin(tilt)
    up_h /= np.linalg.norm(up_h)
    bk_h = np.cross(left, up_h)
    bk_h /= np.linalg.norm(bk_h)

    r0 = 0.045
    r1 = 0.28 if sex == 'm' else 0.245
    spread = 1.62
    n_hrows, n_half = 9, 19
    half_thk = 0.0045
    u_fan = np.linspace(-1.0, 1.0, n_half)
    Q_halo = []
    for ri in range(n_hrows):
        # ri=0 is outer solar rim (UV top), ri=n_hrows-1 is inner root seated inside mitre (UV bottom)
        t_rad = 1.0 - ri / float(n_hrows - 1)
        r_cur = r0 + (r1 - r0) * t_rad
        thk_r = half_thk * (0.45 if ri == 0 else (0.70 if ri == n_hrows - 1 else 1.0))
        ring = []
        for uf in u_fan:
            an_f = uf * spread
            ray_scallop = (0.006 * math.cos(an_f * 10.0) * t_rad) if ri < 3 else 0.0
            rr = r_cur + ray_scallop
            edg = math.sqrt(max(0.10, 1.0 - (uf * 0.96) ** 2))
            base_pt = c_halo + left * (math.sin(an_f) * rr) + up_h * (math.cos(an_f) * rr)
            ring.append(base_pt - bk_h * (thk_r * edg))
        for uf in reversed(u_fan):
            an_f = uf * spread
            ray_scallop = (0.006 * math.cos(an_f * 10.0) * t_rad) if ri < 3 else 0.0
            rr = r_cur + ray_scallop
            edg = math.sqrt(max(0.10, 1.0 - (uf * 0.96) ** 2))
            base_pt = c_halo + left * (math.sin(an_f) * rr) + up_h * (math.cos(an_f) * rr)
            ring.append(base_pt + bk_h * (thk_r * edg))
        Q_halo.append(ring)

    halo_p = P('gold', 0.02, [
        B('top', 0.0, 0.50, 'rays', 'white', 'gold', 0.035),
        B('top', 0.0, 0.04, 'solid', 'holyred'),
    ], fabric='metal.gold')
    halo = Part(f'{gid}_halo', np.array(Q_halo, dtype=np.float64), True, ['body'] * n_hrows,
                halo_p, rigid_joint='Head')

    # Eye of Dalab seated flush on the front face of `mitre` (`j_front = n // 2`, `an == pi`)
    j_front = n // 2
    r_eye_row = 5  # upper-mid face of the flared solar mitre
    p_wall = 0.5 * (Q[r_eye_row, j_front] + Q[r_eye_row + 1, j_front])
    v_wall = Q[r_eye_row, j_front] - Q[r_eye_row + 2, j_front]
    v_wall /= max(float(np.linalg.norm(v_wall)), 1e-6)
    n_front = np.cross(left, v_wall)
    if float(np.dot(n_front, -bk)) < 0.0:
        n_front = -n_front
    n_front /= max(float(np.linalg.norm(n_front)), 1e-6)

    eye_size = 0.112 if sex == 'm' else 0.102
    eye_sc = blob(f'{gid}_eye', p_wall + n_front * 0.003, (eye_size, 0.020, eye_size * 0.62),
                  P('white', 0.02), n=16, rows=6, out=n_front, rigid_joint='Head')
    eye_ir = blob(f'{gid}_eye_iris', p_wall + n_front * 0.012, (eye_size * 0.38, 0.014, eye_size * 0.38),
                  P('godteal', 0.02, fabric='beads.glass'), n=14, rows=5, out=n_front, rigid_joint='Head')
    return [mitre, halo, eye_sc, eye_ir]


# ===========================================================================================================
# TIERS 1–3 DALABITE BUILDERS (`dalab_{sex}_*`)
# ===========================================================================================================
def _build_dalab_tiers_for_sex(sex):
    entries = []

    # -------------------------------------------------------------------------------------------------------
    # TIER 1: `peasant` — Commoner (Sun sash & armbands / breast-band, stepped kilt/wrap-skirt, mound sandals)
    # -------------------------------------------------------------------------------------------------------
    gid_sash = f'dalab_{sex}_peasant_sash'
    p_sash = P('cream', 0.04, [
        B('top', 0.0, 0.012, 'solid', 'terracotta'),
        B('bottom', 0.0, 0.012, 'solid', 'terracotta'),
        B('top', 0.015, 0.06, 'steps', 'terracotta', 'cream', 0.06),
    ])
    p_armband_t1 = P('turq', 0.02, [
        B('top', 0.0, 0.20, 'beads', 'cream', 'turq', 0.02),
    ], fabric='beads.glass')

    t1_parts = []
    extra_hosts = []
    if sex == 'f':
        p_bband = P('cream', 0.04, [
            B('top', 0.0, 0.015, 'solid', 'terracotta'),
            B('bottom', 0.0, 0.015, 'solid', 'terracotta'),
        ])
        bband = _dalab_breast_band(f'{gid_sash}_breast_band', p_bband, rows=10, n=44, ease=0.019)
        t1_parts.append(bband)
        extra_hosts.append(bband)

    t1_parts.append(_dalab_sun_sash(gid_sash, p_sash, extra_hosts=extra_hosts, width=0.070, clearance=0.0085))
    t1_parts.extend(_dalab_armbands(gid_sash, p_armband_t1))
    sash_entry = assemble_garment(
        gid_sash,
        'Sun sash and armbands' if sex == 'm' else 'Breast band and sun sash',
        'torso',
        'dalabites',
        t1_parts,
        open_torso=True,
    )
    sash_entry['open_torso'] = True
    entries.append(sash_entry)

    gid_kilt = f'dalab_{sex}_peasant_kilt'
    p_kilt = P('terracotta', 0.06, [
        B('top', 0.0, 0.03, 'solid', 'earth'),
        B('bottom', 0.0, 0.015, 'solid', 'earth'),
        B('bottom', 0.02, 0.08, 'steps', 'cream', 'terracotta', 0.08),
    ])
    hem_kilt = core.KNEE + 0.04 if sex == 'm' else core.ANKLE + 0.10
    entries.append(assemble_garment(
        gid_kilt,
        'Kilt' if sex == 'm' else 'Wrap skirt',
        'legs',
        'dalabites',
        [torso_tube(
            gid_kilt, core.WAIST + 0.020, hem_kilt, 0.022, p_kilt,
            n=42, rows=16 if sex == 'm' else 22,
            hang_from=core.WAIST - 0.030,
            flare=0.11 if sex == 'm' else 0.13,
            group_below=core.CROTCH + 0.03,
            hull_from=core.WAIST + 0.01,
        )],
        legged=False,
    ))

    gid_sand = f'dalab_{sex}_sandals'
    entries.append(assemble_garment(
        gid_sand,
        'Mound sandals',
        'feet',
        'dalabites',
        sandal(gid_sand, P('earth', 0.10), P('clay', 0.06)),
    ))

    # -------------------------------------------------------------------------------------------------------
    # TIER 2: `trade` — Trader (Full-occiput bead cap, fret tabard + proud belt + pouch + armbands, calf trousers)
    # -------------------------------------------------------------------------------------------------------
    # Note: `dalab_{m,f}_trade_cap.glb` serves as `core.TEMPLATE_GLB` (`TPL_J`/`TPL_B`) for all garments;
    # keep `has_pbr_metal == False` here so template `materials[0]` / `bufferViews` stay clean 1-texture cloth!
    gid_cap = f'dalab_{sex}_trade_cap'
    p_cap = P('turq', 0.07, [
        B('bottom', 0.0, 0.02, 'solid', 'terracotta'),
        B('top', 0.0, 0.30, 'beads', 'cream', 'turq', 0.025),
    ])
    entries.append(assemble_garment(
        gid_cap,
        'Bead cap',
        'head',
        'dalabites',
        [_dalab_occipital_cap(gid_cap, p_cap, f_brow=0.60, f_low=0.14, high=1.13, ease=0.018, rows=14, n=38)],
        covers_hair=True,
    ))

    gid_tab = f'dalab_{sex}_trade_tabard'
    p_tab = P('terracotta', 0.04, [
        B('top', 0.0, 0.02, 'solid', 'turq'),
        B('bottom', 0.0, 0.015, 'solid', 'earth'),
        B('bottom', 0.02, 0.09, 'fret', 'cream', 'terracotta', 0.08),
    ], [PN(0.44, 0.56, 'steps', 'turq', 'cream', 0.12)])
    hem_tab = core.KNEE + 0.03 if sex == 'm' else core.ANKLE + 0.12
    tab_pt = torso_tube(
        gid_tab, core.TOP, hem_tab, 0.024, p_tab,
        n=44, rows=20,
        hang_from=core.WAIST - 0.025,
        flare=0.095,
        group_below=core.CROTCH + 0.02,
        hull_from=core.CHEST + 0.02,
    )
    p_cap_slv = P('terracotta', 0.04, [B('bottom', 0.0, 0.015, 'solid', 'turq')])
    tab_slvs = sleeves(gid_tab, 0.22, 0.019, p_cap_slv, ease_end=0.022, rows=5, n=22)
    _prewrap_trunk_over_sleeves(tab_pt, tab_slvs)

    p_belt = P('earth', 0.05, [
        B('top', 0.0, 0.01, 'solid', 'turq'),
        B('bottom', 0.0, 0.01, 'solid', 'turq'),
    ])
    belt_pt = _proud_belt(f'{gid_tab}_kamarband', core.WAIST - 0.040, core.WAIST + 0.028, p_belt, [tab_pt], clearance=0.0085)

    # Flush trader hip pouch anchored directly onto the outer face of `belt_pt` (`0.0 mm` gap)
    d_pch = np.array([0.78, -0.62, 0.0], dtype=np.float64)
    d_pch /= np.linalg.norm(d_pch)
    belt_mid_row = belt_pt.P[belt_pt.P.shape[0] // 2]
    c_mid_b = spine_at(core.WAIST - 0.006)
    rel_b = belt_mid_row[:, :2] - c_mid_b[:2]
    idx_pch = int(np.argmax(rel_b @ d_pch[:2]))
    anc_pch = belt_mid_row[idx_pch] + d_pch * 0.011 + np.array([0.0, 0.0, -0.012])
    p_pouch = P('clay', 0.06, [B('top', 0.0, 0.018, 'solid', 'turq')])
    pouch_pt = blob(f'{gid_tab}_pouch', anc_pch, (0.068, 0.032, 0.076), p_pouch,
                    n=12, rows=5, out=d_pch, role='trinket')
    pouch_pt.no_conform = True

    p_armband_t2 = P('turq', 0.02, [
        B('top', 0.0, 0.20, 'beads', 'gold', 'turq', 0.02),
    ], fabric='beads.glass')
    t2_armbands = _dalab_armbands(gid_tab, p_armband_t2, f=0.50, w=0.038, ease=0.010)

    entries.append(assemble_garment(
        gid_tab,
        "Trader's tabard",
        'torso',
        'dalabites',
        [tab_pt] + tab_slvs + [belt_pt, pouch_pt] + t2_armbands,
    ))

    gid_trou = f'dalab_{sex}_trade_trousers'
    p_trou = P('cream', 0.05, [
        B('bottom', 0.0, 0.03, 'steps', 'terracotta', 'cream', 0.04),
    ])
    entries.append(assemble_garment(
        gid_trou,
        'Calf trousers',
        'legs',
        'dalabites',
        trousers(
            gid_trou, p_trou,
            cuff=core.ANKLE + 0.28 * (core.KNEE - core.ANKLE),
            ease=0.015, bag=0.010,
        ),
        legged=True,
    ))

    gid_tsand = f'dalab_{sex}_trade_sandals'
    entries.append(assemble_garment(
        gid_tsand,
        'Laced sandals',
        'feet',
        'dalabites',
        sandal(
            gid_tsand,
            P('earth', 0.08),
            P('terracotta', 0.05),
            guard=True,
            laces=3,
            strap_paint2=P('turq', 0.03),
        ),
    ))

    # -------------------------------------------------------------------------------------------------------
    # TIER 3: `noble` — Genepriest (Mitre of the Eye + Sun-Halo, white/gold/holyred robe + pectoral + twin Eyes)
    # -------------------------------------------------------------------------------------------------------
    gid_mitre = f'dalab_{sex}_noble_mitre'
    entries.append(assemble_garment(
        gid_mitre,
        'Mitre of the Eye',
        'head',
        'dalabites',
        _dalab_mitre_of_the_eye(gid_mitre, sex),
        covers_hair=True,
    ))

    gid_robe = f'dalab_{sex}_noble_robe'
    p_robe = P('white', 0.03, [
        B('top', 0.0, 0.015, 'solid', 'gold'),
        B('bottom', 0.0, 0.02, 'solid', 'holyred'),
        B('bottom', 0.025, 0.10, 'steps', 'holyred', 'white', 0.10),
        B('bottom', 0.105, 0.115, 'solid', 'gold'),
    ], [
        PN(0.46, 0.54, 'solid', 'holyred', 'holyred'),
        PN(0.455, 0.46, 'solid', 'gold', 'gold'),
        PN(0.54, 0.545, 'solid', 'gold', 'gold'),
    ])
    robe_pt = torso_tube(
        gid_robe, core.TOP, core.ANKLE + 0.06, 0.025, p_robe,
        n=44, rows=24,
        hang_from=core.WAIST - 0.025,
        flare=0.10,
        group_below=core.CROTCH + 0.02,
        hull_from=core.CHEST + 0.02,
    )
    p_slv = P('white', 0.03, [
        B('bottom', 0.0, 0.02, 'solid', 'holyred'),
        B('bottom', 0.02, 0.05, 'steps', 'holyred', 'white', 0.05),
    ])
    robe_slvs = sleeves(gid_robe, 'wrist', 0.018, p_slv, ease_end=0.038, rows=10, n=22)
    _prewrap_trunk_over_sleeves(robe_pt, robe_slvs)

    p_pect = P('gold', 0.02, [
        B('top', 0.0, 0.30, 'rays', 'holyred', 'gold', 0.03),
        B('bottom', 0.0, 0.015, 'solid', 'holyred'),
    ], fabric='metal.gold')
    pect_drop = 0.095 if sex == 'm' else 0.086
    pect_pt = _proud_pectoral(f'{gid_robe}_pectoral', p_pect, robe_pt, drop=pect_drop, clearance=0.0095)

    p_wsash = P('holyred', 0.03, [
        B('top', 0.0, 0.01, 'solid', 'gold'),
        B('bottom', 0.0, 0.01, 'solid', 'gold'),
    ])
    wsash_pt = _proud_belt(f'{gid_robe}_sash', core.WAIST - 0.038, core.WAIST + 0.032, p_wsash, [robe_pt], clearance=0.0090)

    # Twin Eyes of Dalab: upper Eye centered on the pectoral/chest front, lower Eye centered on the waist sash front
    z_eye_chest = core.CHEST - 0.012 if sex == 'm' else core.CHEST - 0.024
    z_eye_sash = core.WAIST - 0.003
    eyes_pts = (
        _flush_torso_eye(f'{gid_robe}_eye_chest', [robe_pt, pect_pt], z_eye_chest, size=0.068)
        + _flush_torso_eye(f'{gid_robe}_eye_sash', [robe_pt, wsash_pt], z_eye_sash, size=0.064)
    )

    entries.append(assemble_garment(
        gid_robe,
        "Genepriest's robe and pectoral",
        'torso',
        'dalabites',
        [robe_pt] + robe_slvs + [pect_pt, wsash_pt] + eyes_pts,
    ))

    gid_nsand = f'dalab_{sex}_noble_sandals'
    entries.append(assemble_garment(
        gid_nsand,
        'Temple sandals',
        'feet',
        'dalabites',
        sandal(
            gid_nsand,
            P('white', 0.03),
            P('gold', 0.03),
            guard=True,
            laces=2,
            strap_paint2=P('holyred', 0.03),
        ),
    ))

    return entries


def build_dalabites_kit():
    entries = []
    for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
        set_body(body_id)
        entries.extend(_build_dalab_tiers_for_sex(sex))
    return entries


def main():
    t0 = time.perf_counter()
    kit_entries = build_dalabites_kit()
    for e in kit_entries:
        e.setdefault('made_by', 'garments')
    manifest_path = CULTURES_DIR / 'dalabites_manifest.json'
    manifest_path.write_text(json.dumps({
        'culture': 'dalabites',
        'kit_entries': kit_entries,
    }, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = sum(1 for e in kit_entries if e['_body'] == 'mpfb_male')
    n_f = sum(1 for e in kit_entries if e['_body'] == 'mpfb_female')
    print(f'Successfully built {len(kit_entries)} Dalabite pieces ({n_m} male, {n_f} female) across Tiers 1-3 in {dt:.2f}s.')


if __name__ == '__main__':
    main()
