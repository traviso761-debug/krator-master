"""The Hykkousoi of Ys Wardrobe Override (`hykkousoi` — Tiers 1–3, Male & Female).

Rebuilds all 20 procedural Hykkousoi garments (`10` `mpfb_male` + `10` `mpfb_female`
across `peasant` Sailor, `trade` Marine, and `noble` Archon's court) to eliminate all
geometry, skinning, `mod_gills` rib-gill interference, and RGB Layer Segmentation Audit
defects while faithfully preserving Ys's Greek/Roman-Polynesian Moebius aesthetic and
`sealinen`, `slateblue`, `deepsea`, `nacre` (`ribpink`/`ribgreen`/`nacrepink`), `bronze`,
and `gold` palette:

  1. Tier 1 (`peasant` — Sailor):
     - `hykk_{sex}_peasant_hat` (Petasos, `covers_hair=True`): Full occipital-seated
       plaited-straw skullcap (`f_brow >= 0.63`, `f_low = -0.08`, `0 px` bald rear skull)
       + welded wide plaited petasos brim (`droop=0.03`, `0 px` crown/brim gap).
     - `hykk_m_peasant_exomis` (`open_torso=True`, zero `Human.nipple` hide): Continuous
       single-piece one-shoulder Greek sailor's exomis leaving the right shoulder, right
       pectoral, and all four right rib-gills (`mod_gills`) completely bare with zero
       dorsal `upper.holes` seam gap, paired with a `+9.5 mm` proud `52`-col twisted
       olive/sand rope belt (`role='band'`, `.no_conform=True`).
     - `hykk_f_peasant_exomis`: Single-wall knee-length sea-linen chiton (`TOP - 0.004 ..
       KNEE - 0.045`, `long: True`, `ease=0.024` clearing `mod_gills`), `stand_collar`,
       tidy cap sleeves, and `+9.5 mm` proud `52`-col empire rope belt (`role='band'`,
       `.no_conform=True`).
     - `hykk_{sex}_sandals`: Clean strapped sea sandals (`hides <= 40`).

  2. Tier 2 (`trade` — Marine):
     - `hykk_{sex}_trade_helm` (Crested helmet, `covers_hair=True`): Sculpted bronze Attic
       open-face marine helmet with full occipital bowl & flared nape guard (`f_brow >= 0.63`,
       `f_low = -0.10`, `Gate 2E` clean) + flush bronze/deepsea horsehair `crest(...,
       host_part=bowl)` (`Gate 2F` `0` float).
     - `hykk_{sex}_trade_lorica`: Single-wall sculpted nacre-ribbed (`ribpink`/`ribgreen`
       alternating nacre plates framed in bronze) marine cuirass ending cleanly at
       `WAIST - 0.048` (`ease=0.023`, tucked cleanly outside the pteruges waistband),
       `stand_collar`, proud bronze/nacre shoulder pauldrons, short slateblue chiton
       sleeves, and a proud dorsal deepsea cloak (`+16..22 mm` behind cuirass back,
       `< 36 mm` Gate 5B, smooth lumbar slope Gate 5D, `.no_conform=True`).
     - `hykk_{sex}_trade_pteruges` (`legs`, `legged=False`): Studded leather & bronze strip
       skirt (`WAIST + 0.018 .. CROTCH - 0.16`, `ease=0.014` at waistband tucked strictly
       inside the `ease=0.023` cuirass rim, flaring gently below `WAIST - 0.055`).
     - `hykk_{sex}_trade_greaves`: Laced bronze greaves & leather marine sandals.

  3. Tier 3 (`noble` — Archon's court):
     - `hykk_{sex}_noble_chiton`: Single-wall ankle-length sea-linen & gold wave-hem chiton
       (`TOP - 0.004 .. ANKLE + 0.05`, `long: True`, `ease=0.024` clearing `mod_gills`),
       `stand_collar`, elbow sleeves, pre-expanded armscyes, `+10.0 mm` proud `52`-col
       nacre-shell pectoral collar (`role='band'`, clamped medial to acromion, `.no_conform=True`),
       `+11.5 mm` proud `64`-col diagonal deepsea/gold himation sash (`role='band'`,
       `.no_conform=True`), and `+16..22 mm` proud dorsal court mantle (`stiff=0.88`,
       `layer=2`, `.no_conform=True`, zero skirt shredding).
     - `hykk_{sex}_noble_crown` (`covers_hair=False`): Snug proud gold/slateblue wave-band
       (`ease=0.0070`, `Gate 2D <= 12 mm`) + rigid volumetric nacre/gold scallop sun-fan
       anchored flush into the rear wave-band (`<= 2 mm` island gap).
     - `hykk_{sex}_noble_sandals`: Gilded court sandals (`hides <= 40`).

Run standalone from `core/charactermodels`:
    python -u tools/garments/cultures/hykkousoi.py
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
    ring_points, smooth_push, hang, hull_rows, assemble_garment,
)
from garments.paint import P, B
from garments.types.torso import torso_tube, collar, collar_disc, band, pauldron
from garments.types.limbs import limb_tube
from garments.types.armor import cuirass_plate
from garments.types.footwear import sandal
from garments.types.headgear import head_landmarks_exact, crown_band, crest


def _wave_hem(base_col, fg_col):
    return [
        B('bottom', 0.0, 0.015, 'solid', fg_col),
        B('bottom', 0.02, 0.07, 'wave', fg_col, base_col, 0.07),
        B('bottom', 0.075, 0.085, 'solid', fg_col),
    ]


# ===========================================================================================================
# ZERO-BLEED LAYER & GILL-SAFE GEOMETRY HELPERS
# ===========================================================================================================
def _dense_surface_pts(host_parts):
    """Subdivide host Part grids densely (<5 mm spacing) so proud overlays clear every triangle chord."""
    chunks = []
    plist = host_parts if isinstance(host_parts, (list, tuple)) else [host_parts]
    for hp in plist:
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


def _dense_host_tris_and_normals(host_parts):
    """Build dense triangle surface samples + outward unit normals (in Blender coords) for exact clearance."""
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


def _bare_trunk_dense_pts(z_lo, z_hi):
    """Dense triangle-subdivided bare trunk skin samples for snug bare-skin conformity."""
    V = core.CO
    T = core.BT
    va, vb, vc = V[T[:, 0]], V[T[:, 1]], V[T[:, 2]]
    tc = (va + vb + vc) / 3.0
    m = (np.abs(tc[:, 0]) <= 0.235) & (tc[:, 2] >= z_lo) & (tc[:, 2] <= z_hi)
    va_m, vb_m, vc_m = va[m], vb[m], vc[m]
    return np.vstack([
        V[(np.abs(V[:, 0]) <= 0.235) & (V[:, 2] >= z_lo) & (V[:, 2] <= z_hi)],
        (va_m + vb_m + vc_m) / 3.0,
        0.5 * (va_m + vb_m),
        0.5 * (vb_m + vc_m),
        0.5 * (vc_m + va_m),
    ])


def _stand_collar(gid, paint):
    """Crisp standing neck collar (`TOP + 0.014`) seated cleanly above `TOP - 0.004` single-wall trunks."""
    return collar(f'{gid}_collar', paint, height=0.014, flare=0.008, ease=0.023, rows=5, n=36)


def _hykk_sleeves(gid, end, paint, ease=0.018, ease_end=0.020, rows=8, n=22):
    """Sleeves with deep shoulder-root tuck (`start_back=0.055`) for seamless armscye co-skinning."""
    out = []
    for s in (L, R):
        a, e, h = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
        if end == 'elbow':
            path = [a, e]
        elif end == 'wrist':
            path = [a, e, h - (h - e) * 0.10]
        else:
            path = [a, a + (e - a) * float(end)]
        out.append(limb_tube(
            f'{gid}_sleeve_{s[0]}', None, None, ease, paint, n=n, rows=rows,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.135, role='sleeve', side=s[0],
        ))
    return out


def _pre_tuck_and_expand_armscye(main_pt, slv_parts):
    """Pre-apply `core.py` Rule A sleeve-root tuck & armscye expansion on `main_pt` BEFORE conforming
    collars, sashes, cloaks, or belts so `assemble_garment` never pushes `main_pt` through overlays."""
    if not slv_parts or main_pt is None:
        return
    n_ang = 72
    ang_grid = np.linspace(0.0, 2.0 * math.pi, n_ang, endpoint=False)
    R_t = main_pt.P.shape[0]
    zs_t = np.array([float(main_pt.P[r, :, 2].mean()) for r in range(R_t)])
    order_z = np.argsort(zs_t)
    zs_s = zs_t[order_z]
    r_prof = np.zeros((R_t, n_ang), dtype=np.float64)
    xmax_s = np.zeros(R_t, dtype=np.float64)
    for idx_r, r in enumerate(order_z):
        c2 = spine_at(zs_s[idx_r])[:2]
        dx = main_pt.P[r, :, 0] - c2[0]
        dy = main_pt.P[r, :, 1] - c2[1]
        rr = np.hypot(dx, dy)
        aa = np.mod(np.arctan2(dx, dy), 2.0 * math.pi)
        ord_a = np.argsort(aa)
        aa_ext = np.concatenate([aa[ord_a] - 2.0 * math.pi, aa[ord_a], aa[ord_a] + 2.0 * math.pi])
        rr_ext = np.tile(rr[ord_a], 3)
        r_prof[idx_r] = np.interp(ang_grid, aa_ext, rr_ext)
        xmax_s[idx_r] = float(np.abs(main_pt.P[r, :, 0]).max())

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

    x_cut = abs(float(J('LeftArm')[0])) + 0.008
    for sp in slv_parts:
        if sp.P.shape[0] < 1:
            continue
        for c_i in range(sp.P.shape[1]):
            px, py, pz = float(sp.P[0, c_i, 0]), float(sp.P[0, c_i, 1]), float(sp.P[0, c_i, 2])
            ax = abs(px)
            if ax < x_cut and pz >= core.SHOULDER - 0.045:
                c2 = spine_at(min(pz, core.TOP))[:2]
                dx, dy = px - c2[0], py - c2[1]
                r_cur = math.hypot(dx, dy)
                ang = math.atan2(dx, dy) % (2.0 * math.pi)
                r_lim = _eval_r(min(pz, float(zs_s[-1])), ang) - 0.0058
                if r_cur > r_lim > 0.04 and r_cur > 1e-6:
                    sp.P[0, c_i, 1] = c2[1] + dy * (r_lim / r_cur)
                if abs(dy) < 0.064:
                    valid_zm = zs_s[xmax_s >= ax - 0.005]
                    if len(valid_zm):
                        z_roof = float(valid_zm.max()) - 0.0048
                        if pz > z_roof:
                            sp.P[0, c_i, 2] = z_roof

    def _subdiv_slv_cap(P_s):
        P_top = P_s[:min(5, P_s.shape[0])]
        P_w = np.concatenate([P_top, P_top[:, :1]], axis=1)
        chunks_s = [P_top.reshape(-1, 3), (0.5 * (P_w[:, :-1] + P_w[:, 1:])).reshape(-1, 3)]
        if P_top.shape[0] >= 2:
            for ur_s in (0.25, 0.50, 0.75):
                Pr_s = (1.0 - ur_s) * P_w[:-1] + ur_s * P_w[1:]
                chunks_s.append(Pr_s[:, :-1].reshape(-1, 3))
                chunks_s.append((0.5 * (Pr_s[:, :-1] + Pr_s[:, 1:])).reshape(-1, 3))
        return np.vstack(chunks_s)

    slv_root_pts = np.vstack([_subdiv_slv_cap(sp.P) for sp in slv_parts if sp.P.shape[0] >= 2])
    slv_med = slv_root_pts[(np.abs(slv_root_pts[:, 0]) <= 0.295) & (slv_root_pts[:, 2] >= core.SHOULDER - 0.095)]
    if len(slv_med):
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


def _proud_rope_belt(name, z_bot, z_top, paint, host_parts, include_bare_skin=False, clearance=0.0095):
    """52-col proud rope/waist belt seated +9.5mm outside dense host trunk (and bare skin if `include_bare_skin`)
    with `role='band'` and `.no_conform=True` (`0 px` `SASH_BLEED`)."""
    z0, z1 = max(float(z_bot), float(z_top)), min(float(z_bot), float(z_top))
    b_pt = torso_tube(name, z0, z1, 0.032, paint, n=52, rows=7, hull_from=z0, role='band')
    surf_list = []
    h_surf = _dense_surface_pts(host_parts)
    if h_surf is not None and len(h_surf):
        surf_list.append(h_surf)
    if include_bare_skin:
        surf_list.append(_bare_trunk_dense_pts(z1 - 0.035, z0 + 0.035))
    if surf_list:
        surf = np.vstack(surf_list)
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
                    sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.30)
                    if sec.any():
                        r_req = float(tv_r[sec].max()) + clearance + bolster
                        b_pt.P[r_i, c_i, 0] = c2[0] + u_dir[0] * r_req
                        b_pt.P[r_i, c_i, 1] = c2[1] + u_dir[1] * r_req
        # Second pass: verify chord midpoints between adjacent columns also clear host surface
        for r_i in range(R_b):
            pz = float(b_pt.P[r_i, 0, 2])
            c2 = spine_at(min(pz, core.TOP))[:2]
            z_m = np.abs(surf[:, 2] - pz) <= 0.022
            tv = surf[z_m] if z_m.any() else surf
            tv_d = tv[:, :2] - c2[None, :]
            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
            mids = 0.5 * (b_pt.P[r_i] + np.roll(b_pt.P[r_i], -1, axis=0))
            for c_i in range(C_b):
                mdx, mdy = float(mids[c_i, 0] - c2[0]), float(mids[c_i, 1] - c2[1])
                mrc = math.hypot(mdx, mdy)
                if mrc > 1e-6:
                    u_dir = np.array([mdx / mrc, mdy / mrc])
                    sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.28)
                    if sec.any():
                        deficit = (float(tv_r[sec].max()) + clearance * 0.92) - mrc
                        if deficit > 0.0:
                            push_xy = u_dir * (deficit + 0.0005)
                            b_pt.P[r_i, c_i, :2] += push_xy
                            b_pt.P[r_i, (c_i + 1) % C_b, :2] += push_xy
    b_pt.role = 'band'
    b_pt.no_conform = True
    return b_pt


def _male_sailor_exomis(gid, body_paint):
    """Continuous single-piece one-shoulder Greek sailor's exomis (`closed=True`, ZERO `upper.holes`!):
    - Covers the left shoulder (`+X`, `an = pi/2`) up to `TOP - 0.006` and covers the left ribs at `ease=0.023`
      (`>= +18 mm` outside the left `mod_gills`).
    - Sweeps smoothly diagonally across the sternum and mid-back down to `WAIST + 0.008` on the right flank (`-X`,
      `an = 3*pi/2`), leaving the right shoulder, right pectoral/nipple, and ALL FOUR right rib-gills (`mod_gills`,
      `z >= WAIST + 0.012`) 100% bare!
    - Flows seamlessly from `WAIST` down to `CROTCH - 0.15` as a flared sea-linen skirt with live `cloth` chains."""
    n = 48
    n_upper = 11   # diagonal bodice rows above WAIST
    n_skirt = 13   # horizontal skirt rows from WAIST down to CROTCH - 0.15
    rows = n_upper + n_skirt

    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    x_ax, y_ax = np.array([0.0, 1.0, 0.0]), np.array([1.0, 0.0, 0.0])  # an=0:+Y back, pi/2:+X left, pi:-Y front, 3pi/2:-X right
    x_left_cap = abs(float(J('LeftArm')[0])) - 0.005

    z_left_top = core.TOP - 0.006
    # Keep entire right hemithorax (`sin(an) <= -0.22`, i.e. `x <= -0.035`) flat at `WAIST - 0.006`
    # (`>= 18mm` below lowest right `mod_gills` at `WAIST + 0.0123`) so all 4 right rib-gills are 100% bare!
    z_right_low = core.WAIST - 0.006
    z_skirt_top = core.WAIST - 0.014
    z_hem = core.CROTCH - 0.15

    z_rim = np.zeros(n, dtype=np.float64)
    for j, an in enumerate(angles):
        s_an = math.sin(an)  # +1.0 at left (+X), 0.0 at front/back midline, -1.0 at right (-X)
        u_left = float(np.clip((s_an + 0.22) / 1.22, 0.0, 1.0))
        w_left = u_left * u_left * (3.0 - 2.0 * u_left)
        z_rim[j] = z_right_low + (z_left_top - z_right_low) * w_left

    ease_bodice = 0.023
    Q_up = np.zeros((n_upper, n, 3), dtype=np.float64)
    for i in range(n_upper):
        u = i / float(n_upper)  # u=0 at diagonal top rim, u -> 1 approaching z_skirt_top
        for j, an in enumerate(angles):
            zz = float(z_rim[j] * (1.0 - u) + z_skirt_top * u)
            c_sp = spine_at(min(zz, core.TOP))
            d = x_ax * math.cos(an) + y_ax * math.sin(an)
            h_hit = first_hit(c_sp, d, bvh=core.BVH_T)
            r_hit = (float(h_hit) if (h_hit is not None and 0.045 < h_hit < 0.32) else 0.125) + ease_bodice
            px = float(c_sp[0] + d[0] * r_hit)
            py = float(c_sp[1] + d[1] * r_hit)
            # Clamp left shoulder strap medial to left acromion (`x <= x_left_cap`) and seat onto sloped clavicle/shoulder roof
            if px > x_left_cap and zz >= core.SHOULDER - 0.045:
                px = x_left_cap
                dy_rel = py - float(c_sp[1])
                dy_sgn = -1.0 if dy_rel < 0.0 else 1.0
                hy = first_hit(np.array([px, c_sp[1], min(zz, core.TOP - 0.008)]), np.array([0.0, dy_sgn, 0.0]), bvh=core.BVH_T)
                if hy is not None and float(hy) < 0.16:
                    py = float(c_sp[1]) + dy_sgn * (float(hy) + ease_bodice)
            if px >= 0.070 and abs(py - float(c_sp[1])) <= 0.068 and zz >= core.SHOULDER - 0.035:
                ro = np.array([px, py, core.TOP + 0.12])
                hd = first_hit(ro, np.array([0.0, 0.0, -1.0]), maxd=0.26, bvh=core.BVH_T)
                if hd is not None:
                    z_surf = core.TOP + 0.12 - float(hd)
                    zz = max(zz, z_surf + ease_bodice) if i == 0 else (0.5 * zz + 0.5 * max(zz, z_surf + ease_bodice))
            Q_up[i, j] = [px, py, zz]

    # Smooth tangential columns on diagonal upper bodice while keeping skin clearance >= ease_bodice
    for _ in range(2):
        Q_up = 0.64 * Q_up + 0.18 * np.roll(Q_up, 1, axis=1) + 0.18 * np.roll(Q_up, -1, axis=1)
    for i in range(n_upper):
        for j, an in enumerate(angles):
            px, py, pz = float(Q_up[i, j, 0]), float(Q_up[i, j, 1]), float(Q_up[i, j, 2])
            if px > x_left_cap and pz >= core.SHOULDER - 0.050:
                px = x_left_cap
                Q_up[i, j, 0] = px
            c_sp = spine_at(min(pz, core.TOP))
            dx, dy = px - float(c_sp[0]), py - float(c_sp[1])
            rc = math.hypot(dx, dy)
            if rc > 1e-6:
                d_u = np.array([dx / rc, dy / rc, 0.0])
                hh = first_hit(c_sp, d_u, bvh=core.BVH_T)
                if hh is not None and hh < 0.30 and rc < float(hh) + ease_bodice:
                    req = float(hh) + ease_bodice
                    Q_up[i, j, 0] = min(x_left_cap, float(c_sp[0]) + d_u[0] * req) if pz >= core.SHOULDER - 0.050 else float(c_sp[0]) + d_u[0] * req
                    Q_up[i, j, 1] = float(c_sp[1]) + d_u[1] * req

    # Horizontal sea-linen skirt rows (`z_skirt_top` down to `z_hem`)
    zs_sk = np.linspace(z_skirt_top, z_hem, n_skirt)
    Q_sk = np.array([
        ring_points(spine_at(zz), x_ax, y_ax, angles, ease_bodice, rmin=0.06, rmax=0.45, bvh=core.BVH_T)
        for zz in zs_sk
    ], dtype=np.float64)
    axes_sk = [spine_at(zz) for zz in zs_sk]
    near_sk = lambda zz: int(np.argmin([abs(zv - zz) for zv in zs_sk]))
    r_hang = near_sk(core.WAIST - 0.022)
    r_hb = near_sk(core.CROTCH + 0.02)
    start_sk = [r_hang if abs(math.sin(a)) > 0.55 else (r_hb if math.cos(a) > 0 else r_hang) for a in angles]
    Q_sk = hang(Q_sk, axes_sk, start_sk, 0.14)
    Q_sk = smooth_push(Q_sk, True, ease_bodice, iters=3, bvh=core.BVH_T)
    Q_sk = hang(Q_sk, axes_sk, start_sk, 0.14)
    Q_sk = hull_rows(Q_sk, axes_sk, list(range(n_skirt)))

    # Blend last bodice row smoothly into top skirt row so waist transition is C1-smooth
    Q_up[-1, :, :2] = 0.45 * Q_up[-1, :, :2] + 0.55 * Q_sk[0, :, :2]
    Q_all = np.concatenate([Q_up, Q_sk], axis=0)

    grp = [
        'helper-skirt' if (k >= n_upper and float(Q_all[k, :, 2].mean()) < core.CROTCH + 0.02) else 'body'
        for k in range(rows)
    ]
    pt = Part(gid, Q_all, True, grp, body_paint, role='trunk')
    pt.cloth = {'start': [n_upper + s for s in start_sk], 'stiff': 0.16}
    return pt


def _hykk_occipital_skullcap(name, paint, f_brow=0.63, f_low=-0.08, high=1.13, ease=0.018, rows=15, n=40, nape_flare=0.0):
    """Full occipital-seated skullcap/helmet bowl (`f_brow >= 0.63` above `f_eyes`, sweeping down the rear
    occiput/nape to `f_low = -0.08..-0.10` for `0 px` `REAR_SCALP_BALD`, ordered apex-to-rim so `B('bottom', ...)`
    paints the brow/nape rim cleanly)."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    H = float(np.linalg.norm(b - a))
    high_use = max(float(high), 1.12)
    ease_use = max(float(ease), 0.017)
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.095, 0.63)

    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    f_rim = np.full(n, float(f_low), dtype=np.float64)
    half_span = 0.54 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = f_low + (f_brow_use - f_low) * (w ** 0.76)

    c_eq = a + (b - a) * 0.58
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        h_eq = first_hit(c_eq, d)
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.096) + ease_use
    r_eq = 0.50 * r_eq + 0.25 * np.roll(r_eq, 1) + 0.25 * np.roll(r_eq, -1)

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        # i=0 is crown apex (UV top), i=rows-1 is brow/nape rim (UV bottom)
        u = 1.0 - i / float(max(rows - 1, 1))
        for j, (an, d) in enumerate(zip(angles, ds)):
            f_ij = float(f_rim[j]) + (high_use - float(f_rim[j])) * u
            c_pos = a + (b - a) * f_ij
            if f_ij <= 0.72:
                c_ray = a + (b - a) * max(f_ij, 0.16)
                h_hit = first_hit(c_ray, d)
                r_ij = (float(h_hit) if (h_hit is not None and 0.045 < h_hit < 0.145) else (r_eq[j] - ease_use)) + ease_use
                if nape_flare > 0.0 and f_ij < 0.12 and math.cos(an) > -0.15:
                    w_nape = ((0.12 - f_ij) / max(0.12 - float(f_low), 0.05)) * max(0.0, math.cos(an * 0.85))
                    r_ij += float(nape_flare) * (w_nape ** 1.15)
            else:
                u_top = min(1.0, (f_ij - 0.72) / max(0.08, high_use - 0.72))
                r_ij = r_eq[j] * max(0.04, math.sqrt(max(0.0, 1.0 - u_top ** 1.68)))
                if f_ij <= 0.96:
                    h_hit = first_hit(c_pos, d)
                    if h_hit is not None and 0.020 < h_hit < 0.145:
                        r_ij = max(r_ij, float(h_hit) + ease_use)
            Q[i, j] = c_pos + d * r_ij

    apex = b + up * max(0.026, (high_use - 1.0) * H + ease_use * 0.55)
    Q[0] = apex + (Q[0] - apex) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _welded_petasos_brim(name, crown_part, width, paint, f_brim=0.64, droop=0.03, rows=6, n=40):
    """Wide plaited sun-brim whose inner ring (`row 0`) is sunk 2.5mm inside `crown_part` (`0 px` crown/brim gap)
    while arching safely above `eye_y` (`Gate 2E` clean)."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_use = max(float(f_brim), float(f_eyes) + 0.11, 0.64)
    c = a + (b - a) * f_use
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]

    # Build BVH over `crown_part` so inner brim ring seats 2.5mm inside the actual crown wall at every angle
    cp = crown_part.P
    Rh, Ch = cp.shape[:2]
    htris = []
    hverts = cp.reshape(-1, 3)
    for ir in range(Rh - 1):
        for jc in range(Ch):
            j1 = (jc + 1) % Ch
            v00, v10 = ir * Ch + jc, (ir + 1) * Ch + jc
            v11, v01 = (ir + 1) * Ch + j1, ir * Ch + j1
            htris.append((v00, v10, v11))
            htris.append((v00, v11, v01))
    crown_bvh = core.FastBVH(hverts, np.array(htris, dtype=np.int32))

    inner_rs = []
    for d in ds:
        t_in = crown_bvh.ray_cast(c + d * 0.25, -d, maxd=0.23)
        if t_in is not None:
            r_in = (0.25 - float(t_in)) - 0.0025
        else:
            r_in = (first_hit(c, d) or 0.096) + 0.015
        inner_rs.append(r_in)

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for k in range(rows):
        # Row 0 is outer sun-brim edge (UV top), row rows-1 is inner root seated inside crown (UV bottom)
        s = 1.0 - k / float(max(rows - 1, 1))
        for j, (d, r0) in enumerate(zip(ds, inner_rs)):
            Q[k, j] = c + d * (r0 + s * float(width)) - up * (float(droop) * (s ** 1.65))
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _proud_pauldrons(gid, plate_paint, reach=0.22, ease=0.025, push=0.011):
    """Sculpted domed shoulder pauldrons seated +11mm outside short sleeves with full deltoid co-skinning."""
    out = []
    for side in (L, R):
        cop = pauldron(f'{gid}_pauldron_{side[0]}', side, plate_paint,
                       reach=reach, ease=ease, flare_end=1.04, span=1.48, rows=6, n=18)
        Q = cop.P.copy()
        a_pt, e_pt = J(side + 'Arm'), J(side + 'ForeArm')
        ax = e_pt - a_pt
        ax_u = ax / max(float(np.linalg.norm(ax)), 1e-6)
        for r in range(Q.shape[0]):
            u = r / float(max(Q.shape[0] - 1, 1))
            dome = 0.006 * math.sin(u * math.pi) + (0.0035 if r == Q.shape[0] - 1 else 0.0)
            for c_i in range(Q.shape[1]):
                v = Q[r, c_i] - a_pt
                rad_v = v - ax_u * float(np.dot(v, ax_u))
                rn = float(np.linalg.norm(rad_v))
                if rn > 1e-6:
                    Q[r, c_i] = Q[r, c_i] + (rad_v / rn) * (float(push) + dome)
        cop.P = Q
        cop.role = 'pauldron'
        out.append(cop)
    return out


def _proud_pectoral_collar(name, paint, host_parts, drop=0.078, clearance=0.0102):
    """52-col nacre-shell `collar_disc` pectoral clamped strictly medial to acromion (`|x| <= abs(J('LeftArm')[0]) - 0.006`)
    and conformed +10.0mm proud over dense host trunk triangles (`role='band'`, `.no_conform=True`)."""
    pt = collar_disc(name, 0.108, paint, drop=drop, rows=9, n=52, scallop=0.06, ease=0.023)
    x_max = abs(float(J('LeftArm')[0])) - 0.006
    R_p, C_p = pt.P.shape[:2]

    # Clamp lateral span strictly medial to glenohumeral joint across every row
    for r_i in range(R_p):
        u_r = r_i / float(max(R_p - 1, 1))
        x_cap_r = 0.088 + (x_max - 0.088) * (u_r ** 0.75)
        for c_i in range(C_p):
            px, py, pz = float(pt.P[r_i, c_i, 0]), float(pt.P[r_i, c_i, 1]), float(pt.P[r_i, c_i, 2])
            if abs(px) > x_cap_r:
                pt.P[r_i, c_i, 0] = math.copysign(x_cap_r, px)
                c2_cl = spine_at(min(pz, core.TOP))[:2]
                if abs(py - float(c2_cl[1])) <= 0.065 and pz >= core.SHOULDER - 0.035:
                    ro = np.array([pt.P[r_i, c_i, 0], py, core.TOP + 0.12])
                    hd = first_hit(ro, np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                    if hd is not None:
                        pt.P[r_i, c_i, 2] = (core.TOP + 0.12 - float(hd)) + 0.023

    h_pts, h_nrms = _dense_host_tris_and_normals(host_parts)
    if h_pts is not None and len(h_pts) >= 16:
        m_med = np.abs(h_pts[:, 0]) <= x_max + 0.020
        if m_med.any():
            h_pts, h_nrms = h_pts[m_med], h_nrms[m_med]
        tree = cKDTree(h_pts)
        for it_p in range(4):
            for r_i in range(R_p):
                bolster = 0.0018 * math.sin(math.pi * r_i / max(R_p - 1, 1))
                req_clr = clearance + bolster
                _, idxs = tree.query(pt.P[r_i])
                s_vals = np.sum((pt.P[r_i] - h_pts[idxs]) * h_nrms[idxs], axis=1)
                need = s_vals < req_clr
                if need.any():
                    pt.P[r_i, need] += h_nrms[idxs[need]] * (req_clr - s_vals[need])[:, None]
                # Chord midpoint clearance check
                p_next = np.roll(pt.P[r_i], -1, axis=0)
                mids = 0.5 * (pt.P[r_i] + p_next)
                _, m_idxs = tree.query(mids)
                m_s = np.sum((mids - h_pts[m_idxs]) * h_nrms[m_idxs], axis=1)
                for c_i in range(C_p):
                    if float(m_s[c_i]) < clearance * 0.94:
                        push_v = h_nrms[m_idxs[c_i]] * (clearance * 0.96 - float(m_s[c_i]))
                        pt.P[r_i, c_i] += push_v
                        pt.P[r_i, (c_i + 1) % C_p] += push_v
            if it_p < 2:
                pt.P = 0.74 * pt.P + 0.13 * np.roll(pt.P, 1, axis=1) + 0.13 * np.roll(pt.P, -1, axis=1)
            # Re-enforce strict medial-to-acromion X clamp after normal pushes
            pt.P[:, :, 0] = np.clip(pt.P[:, :, 0], -x_max, x_max)
            pt.P[:, :, 2] = np.minimum(pt.P[:, :, 2], core.TOP + 0.005)

    pt.role = 'band'
    pt.no_conform = True
    return pt


def _proud_himation_sash(name, paint, host_parts, width=0.105, clearance=0.0115):
    """64-col diagonal deepsea/gold himation sash (`WAIST + 0.025 .. SHOULDER + 0.015`, strictly above skirt `cloth`
    chains and clamped medial to acromion) conformed +11.5mm proud over `[chiton, shell_collar]` (`role='band'`,
    `.no_conform=True`, `0 px` `SASH_BLEED`)."""
    # `high = +pi/2` places the high shoulder over LEFT shoulder (+X) and low hip over RIGHT waist (-X)
    s = band(name, core.WAIST + 0.025, core.SHOULDER + 0.015, width, 0.030, paint,
             high=math.pi * 0.48, rows=7, n=64)
    x_max = abs(float(J('LeftArm')[0])) - 0.006
    R_s, C_s = s.P.shape[:2]

    # Clamp lateral span strictly medial to acromion before surface conformity
    for r_i in range(R_s):
        for c_i in range(C_s):
            px, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 2])
            u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
            x_lim = min(x_max, (1.0 - u_sh) * (x_max - 0.004) + u_sh * (x_max - 0.024))
            if abs(px) > x_lim:
                s.P[r_i, c_i, 0] = math.copysign(x_lim, px)

    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        surf = surf[np.abs(surf[:, 0]) <= x_max + 0.020]
        tree = cKDTree(surf)
        for r_i in range(R_s):
            bolster = 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            clr = clearance + bolster
            for c_i in range(C_s):
                px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                c2 = spine_at(min(pz, core.TOP))[:2]
                c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.020)], dtype=np.float64)
                v_out = s.P[r_i, c_i] - c_ref
                L_out = float(np.linalg.norm(v_out))
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = tree.query(s.P[r_i, c_i], k=min(56, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.085]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.40)
                        if ok.any():
                            proj = float((nb_v[ok] @ u_out).max())
                            s.P[r_i, c_i] = c_ref + u_out * (proj + clr)
                px2, py2, pz2 = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                if pz2 < core.SHOULDER - 0.012:
                    dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_xy = np.array([dx / rc, dy / rc])
                        z_m = np.abs(surf[:, 2] - pz2) <= 0.022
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

    # Exact surface-normal + chord-midpoint pass so 0 triangles of chiton or shell collar can pierce the sash
    h_pts, h_nrms = _dense_host_tris_and_normals(host_parts)
    if h_pts is not None and len(h_pts) >= 16:
        m_med = np.abs(h_pts[:, 0]) <= x_max + 0.022
        if m_med.any():
            h_pts, h_nrms = h_pts[m_med], h_nrms[m_med]
        ntree = cKDTree(h_pts)
        for _ in range(2):
            for r_i in range(R_s):
                _, idxs = ntree.query(s.P[r_i])
                s_vals = np.sum((s.P[r_i] - h_pts[idxs]) * h_nrms[idxs], axis=1)
                need = s_vals < clearance
                if need.any():
                    s.P[r_i, need] += h_nrms[idxs[need]] * (clearance - s_vals[need])[:, None]
                mids = 0.5 * (s.P[r_i] + np.roll(s.P[r_i], -1, axis=0))
                _, m_idxs = ntree.query(mids)
                m_s = np.sum((mids - h_pts[m_idxs]) * h_nrms[m_idxs], axis=1)
                for c_i in range(C_s):
                    if float(m_s[c_i]) < clearance * 0.92:
                        pv = h_nrms[m_idxs[c_i]] * (clearance * 0.95 - float(m_s[c_i]))
                        s.P[r_i, c_i] += pv
                        s.P[r_i, (c_i + 1) % C_s] += pv
            s.P[:, :, 0] = np.clip(s.P[:, :, 0], -x_max, x_max)

    s.role = 'band'
    s.no_conform = True
    return s


def _proud_dorsal_cloak(name, z_bot, paint, host_parts, lower_parts=None, span_half=0.28 * math.pi, flare=0.085):
    """Proud dorsal cloak / court mantle (`20 x 24 = 480 < 510` verts so never misclassified as a 2nd trunk shell):
    - Row 0 clasped cleanly at `TOP - 0.010` within `12..18 mm` of shoulder/collar (`<= 24 mm` Check #16).
    - Upper back (`rows 1..6`) conformed `+16..22 mm` behind `host_parts` dorsal surface (`< 36 mm` Gate 5B).
    - Monotonic posterior `+Y` lumbar/glute/skirt sweep (`Gate 5D` clean, `>= +22 mm` behind `host_parts` &
      `lower_parts` skirts and `>= +86 mm` behind bare glutes by `CROTCH`).
    - Anchors `cloth = {'start': r_spine, 'stiff': 0.88, 'layer': 2}` at `WAIST - 0.02` with `.no_conform = True`."""
    rows, cols = 20, 24
    zt = core.TOP - 0.010
    zb = float(z_bot)
    zs = np.linspace(zt, zb, rows)
    angs = np.linspace(-float(span_half), float(span_half), cols)
    x_ax, y_ax = np.array([0.0, 1.0, 0.0]), np.array([1.0, 0.0, 0.0])  # an=0 is +Y dorsal back

    Q = np.array([
        ring_points(spine_at(zz), x_ax, y_ax, angs, 0.024, rmin=0.05, rmax=0.45, bvh=core.BVH_T)
        for zz in zs
    ], dtype=np.float64)
    axes = [spine_at(zz) for zz in zs]
    r_hang = int(np.argmin(np.abs(zs - (core.SHOULDER - 0.03))))
    Q = hang(Q, axes, [r_hang] * cols, float(flare))

    # Taper top 5 rows into a crisp rear-clavicle clasp (`|x| <= 0.114` at row 0, medial to deltoids)
    for k in range(5):
        w_top = 1.0 - (k / 5.0)
        x_lim = 0.114 * (w_top ** 1.5) + 0.24 * (1.0 - w_top ** 1.5)
        for j in range(cols):
            px, py, pz = float(Q[k, j, 0]), float(Q[k, j, 1]), float(Q[k, j, 2])
            if abs(px) > x_lim:
                Q[k, j, 0] = math.copysign(x_lim, px)

    glute_v = core.CO[
        (core.CO[:, 2] >= core.CROTCH - 0.05)
        & (core.CO[:, 2] <= core.WAIST + 0.02)
        & (np.abs(core.CO[:, 0]) <= 0.17)
    ]
    y_glute_bare = float(np.percentile(glute_v[:, 1], 96)) if len(glute_v) else 0.145
    y_target_crotch = y_glute_bare + 0.088

    all_hosts = list(host_parts) + (list(lower_parts) if lower_parts else [])
    tsurf = _dense_surface_pts(all_hosts)
    dorsal_pts = tsurf[(tsurf[:, 1] > 0.02) & (np.abs(tsurf[:, 0]) <= 0.28)] if (tsurf is not None and len(tsurf)) else None
    bare_dorsal = core.CO[(core.CO[:, 1] > 0.0) & (core.CO[:, 2] >= core.SHOULDER - 0.22)]
    bare_tree = cKDTree(bare_dorsal)

    z_arm = float(J('LeftArm')[2])
    z_sweep_top = z_arm - 0.145

    for r in range(rows):
        zr = float(zs[r])
        u_sweep = float(np.clip((z_sweep_top - zr) / max(0.12, z_sweep_top - core.CROTCH), 0.0, 1.0))
        s_h = u_sweep * u_sweep * (3.0 - 2.0 * u_sweep)
        extra_below = max(0.0, (core.CROTCH - zr)) * 0.085

        for j in range(cols):
            px, py, pz = float(Q[r, j, 0]), float(Q[r, j, 1]), float(Q[r, j, 2])
            # Ensure strictly dorsal (+Y >= 0.035) so lateral edges never wrap onto anterior chest
            py = max(py, 0.038)
            if r <= 2:
                if dorsal_pts is not None:
                    nt0 = dorsal_pts[
                        (np.abs(dorsal_pts[:, 0] - px) <= 0.022)
                        & (np.abs(dorsal_pts[:, 2] - pz) <= 0.018)
                    ]
                    if len(nt0):
                        y_host = float(np.percentile(nt0[:, 1], 92))
                        clr_top = 0.010 if r == 0 else (0.014 if r == 1 else 0.017)
                        py = max(py, y_host + clr_top)
                d_b, idx_b = bare_tree.query([px, py, pz])
                max_b = 0.021 if r == 0 else (0.025 if r == 1 else 0.029)
                if float(d_b) > max_b:
                    bv = bare_dorsal[int(idx_b)]
                    Q[r, j] = bv + (np.array([px, py, pz]) - bv) * (max_b / float(d_b))
                else:
                    Q[r, j, 1] = py
                continue

            lat_f = 1.0 - 0.12 * min(1.0, (abs(px) / 0.24) ** 2)
            y_sweep = py * (1.0 - s_h) + (y_target_crotch * lat_f + extra_below) * s_h
            y_want = py if u_sweep <= 0.01 else max(py, y_sweep)

            if dorsal_pts is not None:
                near_t = dorsal_pts[
                    (np.abs(dorsal_pts[:, 0] - px) <= 0.026)
                    & (np.abs(dorsal_pts[:, 2] - pz) <= 0.022)
                ]
                if len(near_t):
                    y_tb = float(np.percentile(near_t[:, 1], 95))
                    if pz >= z_sweep_top:
                        # Upper back: +16..21mm behind cuirass/chiton back (< 36mm Gate 5B)
                        y_want = min(max(y_want, y_tb + 0.016), y_tb + 0.022)
                    else:
                        # Skirt / glutes: +22..32mm strictly behind chiton skirt & pteruges
                        clr_low = 0.018 + 0.014 * s_h
                        y_want = max(y_want, y_tb + clr_low)
            Q[r, j, 1] = y_want

    # Enforce smooth monotonic lumbar/skirt slope (Gate 5D: zero hollow inward dip, zero sharp waist shelf)
    for _ in range(2):
        Q[2:, 1:-1, 1] = 0.52 * Q[2:, 1:-1, 1] + 0.24 * (Q[2:, :-2, 1] + Q[2:, 2:, 1])
        for r in range(2, rows):
            dz_r = max(0.005, float(Q[r - 1, :, 2].mean() - Q[r, :, 2].mean()))
            max_dy = 0.55 * dz_r
            min_dy = (-0.04 * dz_r) if float(zs[r]) >= z_sweep_top else 0.001
            dy_cur = Q[r, :, 1] - Q[r - 1, :, 1]
            Q[r, :, 1] = Q[r - 1, :, 1] + np.clip(dy_cur, min_dy, max_dy)

    # Final outward-only radial + dorsal guarantee against all host & skirt triangles (including lateral edges)
    if dorsal_pts is not None:
        for r in range(2, rows):
            zr = float(zs[r])
            req_clr = 0.016 if zr >= z_sweep_top else 0.022
            c2 = spine_at(min(zr, core.TOP))[:2]
            z_m = np.abs(dorsal_pts[:, 2] - zr) <= 0.024
            tv = dorsal_pts[z_m] if z_m.any() else None
            for j in range(cols):
                px, py, pz = float(Q[r, j, 0]), float(Q[r, j, 1]), float(Q[r, j, 2])
                if tv is not None and len(tv):
                    dx, dy = px - float(c2[0]), py - float(c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_dir = np.array([dx / rc, dy / rc])
                        tv_d = tv[:, :2] - c2[None, :]
                        tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                        sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.24)
                        if sec.any():
                            r_req = float(tv_r[sec].max()) + req_clr
                            if rc < r_req:
                                px = float(c2[0]) + u_dir[0] * r_req
                                py = float(c2[1]) + u_dir[1] * r_req
                                Q[r, j, 0] = px
                                Q[r, j, 1] = py
                near_t = dorsal_pts[
                    (np.abs(dorsal_pts[:, 0] - px) <= 0.016)
                    & (np.abs(dorsal_pts[:, 2] - pz) <= 0.018)
                ]
                if len(near_t):
                    y_req = float(np.percentile(near_t[:, 1], 96)) + req_clr * 0.85
                    if py < y_req:
                        Q[r, j, 1] = y_req

    # Monotonic lateral X broadening from shoulder clasp to hem
    for r in range(4, rows):
        dz_k = max(0.0, float(Q[r - 1, :, 2].mean() - Q[r, :, 2].mean()))
        u_col = np.abs(np.linspace(-1.0, 1.0, cols))
        min_x_k = np.abs(Q[r - 1, :, 0]) + 0.042 * dz_k * u_col
        cur_x_k = np.abs(Q[r, :, 0])
        need_w = cur_x_k < min_x_k
        if need_w.any():
            sgn_x = np.where(Q[r, :, 0] >= 0.0, 1.0, -1.0)
            Q[r, need_w, 0] = sgn_x[need_w] * min_x_k[need_w]

    grp = ['helper-skirt' if float(Q[k, :, 2].mean()) < core.CROTCH + 0.04 else 'body' for k in range(rows)]
    pt = Part(name, Q, False, grp, paint, role='drape')
    z_cloth = core.WAIST - 0.022
    r_cloth = int(np.argmin(np.abs(Q[:, :, 2].mean(axis=1) - z_cloth)))
    if r_cloth < rows - 2:
        pt.cloth = {'start': r_cloth, 'stiff': 0.88, 'layer': 2}
    pt.no_conform = True
    return pt


def _noble_wave_sun_crown(gid, sex):
    """Wave-sun diadem (`covers_hair=False`):
    - Snug proud gold/slateblue wave-band (`f=0.64..0.72`, `ease=0.0068`, `Gate 2D` ~7.5mm <= 12mm).
    - Rigid closed 3D volumetric nacre/gold scallop sun-fan whose inner root arc is seated 2mm inside
      the rear/temple wall of `band` (`0.0mm` island gap, `<= 18mm` Check #13 & `Gate 2F`)."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f0 = max(0.64, float(f_eyes) + 0.12)
    f1 = f0 + 0.08

    p_band = P('gold', 0.02, [
        B('top', 0.0, 0.26, 'wave', 'slateblue', 'gold', 0.04),
    ], fabric='metal.gold')
    band_pt = crown_band(f'{gid}_band', p_band, f0=f0, f1=f1, ease=0.0068, flare=0.0012, rows=5, n=40)

    # Anchor closed 3D scalloped Sun-Fan directly into the posterior/temple arc of `band_pt` (row 2 mid-band)
    mid_ring = band_pt.P[band_pt.P.shape[0] // 2]
    c_band = a + (b - a) * (0.5 * (f0 + f1))
    tilt = 0.20
    up_f = up * math.cos(tilt) + bk * math.sin(tilt)
    up_f /= np.linalg.norm(up_f)
    bk_f = np.cross(left, up_f)
    bk_f /= np.linalg.norm(bk_f)

    spread = 1.32  # +-75 deg around dorsal/crown arc (stays behind coronal plane so front hair & face stay clear)
    r_span = 0.155 if sex == 'm' else 0.135
    n_rows, n_half = 8, 19
    half_thk = 0.0040
    u_fan = np.linspace(-1.0, 1.0, n_half)

    # Pre-find exact root point on `mid_ring` along each fan ray direction so row `n_rows-1` embeds 1.5mm into `band_pt`
    rel_ring = mid_ring - c_band[None, :]
    rel_ring_xy = rel_ring - np.outer(rel_ring @ up, up)
    rel_ring_L = np.maximum(np.linalg.norm(rel_ring_xy, axis=1), 1e-6)

    root_pts = []
    ray_dirs = []
    for uf in u_fan:
        an_f = uf * spread
        d_ray = left * math.sin(an_f) + up_f * math.cos(an_f)
        d_ray /= np.linalg.norm(d_ray)
        # Match horizontal projection toward back/temples (`bk * cos + left * sin`) on `band_pt`
        d_hor = bk * max(0.20, math.cos(an_f * 0.72)) + left * math.sin(an_f)
        d_hor /= np.linalg.norm(d_hor)
        best_j = int(np.argmax((rel_ring_xy @ d_hor) / rel_ring_L))
        p_root = mid_ring[best_j] - d_hor * 0.0015
        root_pts.append(p_root)
        ray_dirs.append(d_ray)

    Q_fan = []
    for ri in range(n_rows):
        # ri=0 is outer scalloped sun rim (UV top), ri=n_rows-1 is inner root welded into `band_pt` (UV bottom)
        t_rad = 1.0 - ri / float(n_rows - 1)
        thk_r = half_thk * (0.45 if ri == 0 else (0.70 if ri == n_rows - 1 else 1.0))
        ring = []
        for idx_u, uf in enumerate(u_fan):
            an_f = uf * spread
            scallop = (0.0075 * abs(math.cos(an_f * 7.0)) * t_rad) if ri <= 3 else 0.0
            dist_r = (r_span * t_rad) + scallop
            edg = math.sqrt(max(0.10, 1.0 - (uf * 0.96) ** 2))
            curl_bk = 0.014 * (t_rad ** 2)
            base_pt = root_pts[idx_u] + ray_dirs[idx_u] * dist_r + bk_f * curl_bk
            ring.append(base_pt - bk_f * (thk_r * edg))
        for idx_u in range(len(u_fan) - 1, -1, -1):
            uf = u_fan[idx_u]
            an_f = uf * spread
            scallop = (0.0075 * abs(math.cos(an_f * 7.0)) * t_rad) if ri <= 3 else 0.0
            dist_r = (r_span * t_rad) + scallop
            edg = math.sqrt(max(0.10, 1.0 - (uf * 0.96) ** 2))
            curl_bk = 0.014 * (t_rad ** 2)
            base_pt = root_pts[idx_u] + ray_dirs[idx_u] * dist_r + bk_f * curl_bk
            ring.append(base_pt + bk_f * (thk_r * edg))
        Q_fan.append(ring)

    p_fan = P('gold', 0.02, [
        B('top', 0.0, 0.42, 'rays', 'ribpink', 'gold', 0.03),
        B('bottom', 0.0, 0.035, 'solid', 'deepsea'),
        B('top', 0.0, 0.022, 'solid', 'ribgreen'),
    ], fabric='shell.nacre')
    fan_pt = Part(f'{gid}_fan', np.array(Q_fan, dtype=np.float64), True, ['body'] * n_rows,
                  p_fan, rigid_joint='Head')
    fan_pt.cloth = None
    return [band_pt, fan_pt]


# ===========================================================================================================
# TIERS 1–3 HYKKOUSOI BUILDERS (`hykk_{sex}_*`)
# ===========================================================================================================
def _build_hykk_tiers_for_sex(sex):
    entries = []

    # -------------------------------------------------------------------------------------------------------
    # TIER 1: `peasant` — Sailor (Petasos, one-shoulder gill-safe exomis / sea-linen chiton + rope, sandals)
    # -------------------------------------------------------------------------------------------------------
    gid_hat = f'hykk_{sex}_peasant_hat'
    p_straw_crown = P('sand', 0.07, [
        B('bottom', 0.0, 0.025, 'solid', 'slateblue'),
    ], fabric='straw.plaited')
    p_straw_brim = P('sand', 0.07, [
        B('bottom', 0.0, 0.018, 'solid', 'slateblue'),
        B('top', 0.0, 0.22, 'rays', 'peach', 'sand', 0.02),
    ], fabric='straw.plaited')
    petasos_crown = _hykk_occipital_skullcap(
        gid_hat, p_straw_crown, f_brow=0.63, f_low=-0.08, high=1.12, ease=0.018, rows=15, n=40,
    )
    petasos_brim = _welded_petasos_brim(
        f'{gid_hat}_brim', petasos_crown, width=0.165, paint=p_straw_brim, f_brim=0.64, droop=0.03, rows=6, n=40,
    )
    entries.append(assemble_garment(
        gid_hat, 'Petasos', 'head', 'hykkousoi',
        [petasos_crown, petasos_brim],
        covers_hair=True,
    ))

    gid_ex = f'hykk_{sex}_peasant_exomis'
    p_ex_body = P('sealinen', 0.04, _wave_hem('sealinen', 'slateblue'), fabric='cloth.linen.sea')
    p_rope = P('olive', 0.05, [
        B('top', 0.0, 0.24, 'rays', 'sand', 'olive', 0.02),
    ], fabric='straw.plaited')

    if sex == 'm':
        ex_pt = _male_sailor_exomis(gid_ex, p_ex_body)
        # Keep rope belt top (`WAIST - 0.004`) >= 16mm below lowest right rib-gill (`WAIST + 0.0123`)
        rope_pt = _proud_rope_belt(
            f'{gid_ex}_rope', core.WAIST - 0.042, core.WAIST - 0.004,
            p_rope, [ex_pt], include_bare_skin=True, clearance=0.0095,
        )
        ex_entry = assemble_garment(
            gid_ex, 'Exomis and rope', 'torso', 'hykkousoi',
            [ex_pt, rope_pt],
            open_torso=True,
        )
        ex_entry['open_torso'] = True
        ex_entry['gill_safe'] = True
        entries.append(ex_entry)
    else:
        chiton_f = torso_tube(
            gid_ex, core.TOP - 0.004, core.KNEE - 0.045, 0.024, p_ex_body,
            n=44, rows=22,
            hang_from=core.WAIST - 0.025,
            flare=0.10,
            group_below=core.CROTCH + 0.02,
            hull_from=core.CHEST + 0.02,
        )
        p_cap_slv = P('sealinen', 0.04, [B('bottom', 0.0, 0.015, 'solid', 'slateblue')], fabric='cloth.linen.sea')
        cap_slvs = _hykk_sleeves(gid_ex, 0.28, p_cap_slv, ease=0.019, ease_end=0.022, rows=6, n=22)
        _pre_tuck_and_expand_armscye(chiton_f, cap_slvs)
        st_col_f = _stand_collar(gid_ex, P('sealinen', 0.04, [B('top', 0.0, 0.02, 'solid', 'slateblue')], fabric='cloth.linen.sea'))
        emp_rope = _proud_rope_belt(
            f'{gid_ex}_rope', core.CHEST - 0.088, core.CHEST - 0.044,
            p_rope, [chiton_f], include_bare_skin=False, clearance=0.0095,
        )
        entries.append(assemble_garment(
            gid_ex, 'Short chiton and rope', 'torso', 'hykkousoi',
            [chiton_f, st_col_f] + cap_slvs + [emp_rope],
        ))

    gid_sand = f'hykk_{sex}_sandals'
    entries.append(assemble_garment(
        gid_sand, 'Sea sandals', 'feet', 'hykkousoi',
        sandal(gid_sand, P('olive', 0.08), P('leather', 0.06)),
    ))

    # -------------------------------------------------------------------------------------------------------
    # TIER 2: `trade` — Marine (Attic crested helm, single-wall nacre cuirass + cloak, tucked pteruges, greaves)
    # -------------------------------------------------------------------------------------------------------
    gid_helm = f'hykk_{sex}_trade_helm'
    p_helm_bowl = P('bronze', 0.02, [
        B('bottom', 0.0, 0.022, 'solid', 'deepsea'),
        B('bottom', 0.028, 0.068, 'nacre_meander', 'nacre', 'bronze', 0.06),
    ], fabric='metal.bronze')
    p_helm_crest = P('deepsea', 0.03, [
        B('bottom', 0.0, 0.028, 'solid', 'bronze'),
        B('top', 0.0, 0.022, 'solid', 'gold'),
        B('top', 0.022, 0.42, 'rays', 'slateblue', 'deepsea', 0.014),
    ], fabric='plumage.feathers.raptor')
    helm_bowl = _hykk_occipital_skullcap(
        gid_helm, p_helm_bowl, f_brow=0.63, f_low=-0.10, high=1.14, ease=0.019, rows=16, n=40, nape_flare=0.008,
    )
    helm_crest = crest(
        f'{gid_helm}_crest', 0.125, p_helm_crest,
        rows=6, cols=19, sweep=0.0, a0=-0.76, a1=1.18, thick=0.012, host_part=helm_bowl,
    )
    # Keep outer horsehair plume curve strictly within the front-to-back sagittal footprint of its welded root
    # so neither end overhangs into mid-air off the Attic bowl (`Gate 2F` `max_slice <= 3.0mm << 6.5mm`)!
    y_root_min = float(helm_crest.P[0, :, 1].min()) + 0.003
    y_root_max = float(helm_crest.P[0, :, 1].max()) - 0.003
    mid_cr = helm_crest.P.shape[0] // 2
    for ir_c in range(1, helm_crest.P.shape[0] - 1):
        v_c = (ir_c / float(mid_cr)) if ir_c <= mid_cr else ((helm_crest.P.shape[0] - 1 - ir_c) / float(mid_cr))
        helm_crest.P[ir_c, :, 1] = np.clip(helm_crest.P[ir_c, :, 1], y_root_min, y_root_max)
        # Preserve tall Attic sagittal silhouette upward in Z where horizontal overhang was tucked in
        helm_crest.P[ir_c, :, 2] += 0.018 * v_c * np.linspace(0.15, 0.85, helm_crest.P.shape[1])
    helm_crest.rigid_joint = 'Head'
    entries.append(assemble_garment(
        gid_helm, 'Crested helmet', 'head', 'hykkousoi',
        [helm_bowl, helm_crest],
        covers_hair=True,
    ))

    # Build `pteruges` grid first so `lorica` verifies exact waist overlap AND `lorica` cloak clears `pteruges`!
    gid_pter = f'hykk_{sex}_trade_pteruges'
    p_pter = P('leather', 0.03, [
        B('top', 0.0, 0.035, 'solid', 'bronze'),
        B('top', 0.035, 0.45, 'rays', 'bronze', 'leather', 0.05),
        B('bottom', 0.0, 0.025, 'solid', 'bronze'),
    ], fabric='leather.pteruges.studded')
    pter_pt = torso_tube(
        gid_pter, core.WAIST + 0.018, core.CROTCH - 0.16, 0.014, p_pter,
        n=42, rows=16,
        hang_from=core.WAIST - 0.058,
        flare=0.095,
        group_below=core.CROTCH + 0.03,
        hull_from=core.WAIST - 0.055,
    )

    gid_lor = f'hykk_{sex}_trade_lorica'
    p_ribs = P('nacre', 0.02, [
        B('top', 0.03 + 0.05 * k, 0.05 + 0.05 * k, 'solid', 'ribpink' if k % 2 else 'ribgreen')
        for k in range(9)
    ] + [
        B('top', 0.0, 0.022, 'solid', 'bronze'),
        B('bottom', 0.0, 0.025, 'solid', 'bronze'),
    ], fabric='shell.nacre')
    p_plates = P('nacre', 0.02, [
        B('top', 0.0, 0.025, 'solid', 'bronze'),
        B('bottom', 0.0, 0.025, 'solid', 'bronze'),
    ] + [
        B('top', 0.03 + 0.04 * k, 0.045 + 0.04 * k, 'solid', 'ribgreen' if k % 2 == 0 else 'ribpink')
        for k in range(4)
    ], fabric='shell.nacre')
    p_cloak = P('deepsea', 0.03, [
        B('bottom', 0.0, 0.022, 'solid', 'bronze'),
        B('bottom', 0.022, 0.075, 'wave', 'slateblue', 'deepsea', 0.08),
    ], fabric='cloth.linen.sea')

    cuirass_pt = cuirass_plate(
        gid_lor, p_ribs, trim_paint=P('bronze', 0.02, fabric='metal.bronze'),
        style='laminar', z_top=core.TOP - 0.004, z_bot=core.WAIST - 0.048,
        ease=0.023, keel=0.014, faulds=0, n=44, rows=20,
    )[0]
    lor_slvs = _hykk_sleeves(
        gid_lor, 0.36,
        P('slateblue', 0.03, [B('bottom', 0.0, 0.018, 'solid', 'nacre')], fabric='cloth.linen.sea'),
        ease=0.017, ease_end=0.016, rows=7, n=22,
    )
    _pre_tuck_and_expand_armscye(cuirass_pt, lor_slvs)
    lor_col = _stand_collar(gid_lor, P('bronze', 0.02, [B('top', 0.0, 0.02, 'solid', 'nacre')], fabric='metal.bronze'))
    lor_pauldrons = _proud_pauldrons(gid_lor, p_plates, reach=0.22, ease=0.024, push=0.011)

    # Guarantee `pter_pt` waistband (`z >= WAIST - 0.055`) sits strictly >= 7.5mm inside `cuirass_pt` rim
    cuir_surf = _dense_surface_pts([cuirass_pt])
    for r_p in range(pter_pt.P.shape[0]):
        pz = float(pter_pt.P[r_p, :, 2].mean())
        if pz >= core.WAIST - 0.056:
            c2 = spine_at(pz)[:2]
            z_m = np.abs(cuir_surf[:, 2] - pz) <= 0.014
            cv = cuir_surf[z_m] if z_m.any() else cuir_surf[np.argsort(np.abs(cuir_surf[:, 2] - pz))[:120]]
            cv_d = cv[:, :2] - c2[None, :]
            cv_r = np.hypot(cv_d[:, 0], cv_d[:, 1])
            for j_p in range(pter_pt.P.shape[1]):
                dx = float(pter_pt.P[r_p, j_p, 0] - c2[0])
                dy = float(pter_pt.P[r_p, j_p, 1] - c2[1])
                rp = math.hypot(dx, dy)
                if rp > 1e-6:
                    u_dir = np.array([dx / rp, dy / rp])
                    sec = (cv_d @ u_dir) / np.maximum(cv_r, 1e-6) >= math.cos(0.18)
                    if sec.any():
                        r_max_allow = float(cv_r[sec].min()) - 0.0095
                        if rp > r_max_allow and r_max_allow > 0.025:
                            pter_pt.P[r_p, j_p, 0] = c2[0] + u_dir[0] * r_max_allow
                            pter_pt.P[r_p, j_p, 1] = c2[1] + u_dir[1] * r_max_allow

    lor_cloak = _proud_dorsal_cloak(
        f'{gid_lor}_cloak', core.CROTCH - 0.08, p_cloak,
        host_parts=[cuirass_pt, lor_col], lower_parts=[pter_pt],
        span_half=0.28 * math.pi, flare=0.085,
    )

    entries.append(assemble_garment(
        gid_lor, 'Nacre cuirass and cloak', 'torso', 'hykkousoi',
        [cuirass_pt, lor_col] + lor_slvs + lor_pauldrons + [lor_cloak],
    ))
    entries.append(assemble_garment(
        gid_pter, 'Strip skirt', 'legs', 'hykkousoi',
        [pter_pt],
        legged=False,
    ))

    gid_grv = f'hykk_{sex}_trade_greaves'
    p_greave = P('bronze', 0.03, [
        B('top', 0.0, 0.015, 'solid', 'deepsea'),
        B('top', 0.02, 0.40, 'stripes', 'bronze', 'olive', 0.0),
    ], fabric='metal.bronze')
    entries.append(assemble_garment(
        gid_grv, 'Laced sandals and greaves', 'feet', 'hykkousoi',
        sandal(gid_grv, P('olive', 0.06), P('leather', 0.05), guard=True, laces=3, greave=p_greave),
    ))

    # -------------------------------------------------------------------------------------------------------
    # TIER 3: `noble` — Archon's court (Long sea-linen chiton + shell collar + himation + mantle, wave-sun diadem)
    # -------------------------------------------------------------------------------------------------------
    gid_chiton = f'hykk_{sex}_noble_chiton'
    p_nob_body = P('sealinen', 0.03, [
        B('top', 0.0, 0.016, 'solid', 'gold'),
    ] + _wave_hem('sealinen', 'gold'), fabric='cloth.linen.sea')
    p_shell = P('nacre', 0.02, [
        B('top', 0.0, 0.30, 'rays', 'nacrepink', 'nacre', 0.025),
        B('bottom', 0.0, 0.015, 'solid', 'gold'),
    ], fabric='shell.nacre')
    p_himation = P('deepsea', 0.03, [
        B('top', 0.0, 0.02, 'solid', 'gold'),
        B('bottom', 0.0, 0.02, 'solid', 'gold'),
        B('top', 0.03, 0.10, 'wave', 'gold', 'deepsea', 0.09),
    ], fabric='cloth.linen.sea')
    p_mantle = P('deepsea', 0.03, [
        B('bottom', 0.0, 0.022, 'solid', 'gold'),
        B('bottom', 0.022, 0.10, 'wave', 'slateblue', 'deepsea', 0.10),
    ], fabric='cloth.linen.sea')
    p_nob_slv = P('sealinen', 0.03, [
        B('bottom', 0.0, 0.018, 'solid', 'gold'),
    ], fabric='cloth.linen.sea')

    nob_chiton = torso_tube(
        gid_chiton, core.TOP - 0.004, core.ANKLE + 0.05, 0.024, p_nob_body,
        n=46, rows=26,
        hang_from=core.WAIST - 0.025,
        flare=0.090,
        group_below=core.CROTCH + 0.02,
        hull_from=core.CHEST + 0.02,
    )
    nob_slvs = _hykk_sleeves(gid_chiton, 'elbow', p_nob_slv, ease=0.019, ease_end=0.030, rows=9, n=22)
    _pre_tuck_and_expand_armscye(nob_chiton, nob_slvs)
    nob_col = _stand_collar(gid_chiton, P('gold', 0.02, [B('bottom', 0.0, 0.02, 'solid', 'sealinen')], fabric='metal.gold'))
    shell_col = _proud_pectoral_collar(
        f'{gid_chiton}_shell', p_shell, [nob_chiton],
        drop=0.078 if sex == 'm' else 0.072, clearance=0.0102,
    )
    himation_sash = _proud_himation_sash(
        f'{gid_chiton}_himation', p_himation, [nob_chiton, shell_col],
        width=0.105, clearance=0.0115,
    )
    court_mantle = _proud_dorsal_cloak(
        f'{gid_chiton}_cloak', core.KNEE - 0.06, p_mantle,
        host_parts=[nob_chiton, nob_col, shell_col, himation_sash],
        span_half=0.28 * math.pi, flare=0.088,
    )

    entries.append(assemble_garment(
        gid_chiton, "Archon's chiton, shell collar and himation", 'torso', 'hykkousoi',
        [nob_chiton, nob_col] + nob_slvs + [shell_col, himation_sash, court_mantle],
    ))

    gid_crown = f'hykk_{sex}_noble_crown'
    entries.append(assemble_garment(
        gid_crown, 'Wave-sun diadem', 'head', 'hykkousoi',
        _noble_wave_sun_crown(gid_crown, sex),
        covers_hair=False,
    ))

    gid_nsand = f'hykk_{sex}_noble_sandals'
    entries.append(assemble_garment(
        gid_nsand, 'Gilded sandals', 'feet', 'hykkousoi',
        sandal(
            gid_nsand,
            P('gold', 0.04, fabric='metal.gold'),
            P('slateblue', 0.04),
            guard=True,
            laces=2,
            strap_paint2=P('gold', 0.03, fabric='metal.gold'),
        ),
    ))

    return entries


def build_hykkousoi_peoples_entry():
    """Return canonical `peoples.json` entry for `hykkousoi`, preserving `mods: ['mod_gills']`,
    tier shares, labels, hair/skin/eye ranges, and Marine `hold` weapons (`xiphos` + `aspis`)."""
    def _outfits_for_sex(sex):
        return {
            'peasant': {
                'torso': f'hykk_{sex}_peasant_exomis',
                'feet': f'hykk_{sex}_sandals',
                'head': f'hykk_{sex}_peasant_hat',
            },
            'trade': {
                'torso': f'hykk_{sex}_trade_lorica',
                'legs': f'hykk_{sex}_trade_pteruges',
                'feet': f'hykk_{sex}_trade_greaves',
                'head': f'hykk_{sex}_trade_helm',
                'hold': {
                    'R': 'msh_hykkousoi_xiphos',
                    'L': 'msh_hykkousoi_aspis_shield',
                },
            },
            'noble': {
                'torso': f'hykk_{sex}_noble_chiton',
                'feet': f'hykk_{sex}_noble_sandals',
                'head': f'hykk_{sex}_noble_crown',
            },
        }

    return {
        'id': 'hykkousoi',
        'name': 'Hykkousoi',
        'mods': ['mod_gills'],
        'note': 'Seafarers of Ys; Greek and Polynesian references (proposal); rib gills (mods.py). Clothes: Greek and Roman with a Moebius line (tools/garments/cultures/hykkousoi.py)',
        'ancestry': {
            'african': [0.1, 0.25],
            'asian': [0.25, 0.45],
            'caucasian': [0.35, 0.6],
        },
        'skin': ['#d4a982', '#b88b62', '#966b47'],
        'hair': ['#16120e', '#2a2017', '#4a3524', '#6b4c2f'],
        'eyes': ['#3b2414', '#5a3a22', '#3a5a5a', '#4a6a6a'],
        'grey': 0.5,
        'beard': 0.55,
        'styles': {
            'male': [
                'afro01',
                'cortu_short_messy_hair',
                'short02',
                'long01',
                'elvs_keylth_hair',
            ],
            'female': [
                'punkduck_alpha7_curly',
                'long01',
                'elvs_lady_hippy_hair',
                'rehmanpolanski_hair_bun_brown',
                'southernbelleringlets',
                'punkduck_alpha7_curly2',
            ],
        },
        'tiers': [
            ['peasant', 0.55],
            ['trade', 0.3],
            ['noble', 0.15],
        ],
        'tier_labels': {
            'peasant': 'Sailor',
            'trade': 'Marine',
            'noble': "Archon's court",
        },
        'outfits': {
            'male': _outfits_for_sex('m'),
            'female': _outfits_for_sex('f'),
        },
    }


def build_hykkousoi_kit():
    entries = []
    for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
        set_body(body_id)
        entries.extend(_build_hykk_tiers_for_sex(sex))
    for e in entries:
        e['made_by'] = 'garments'
    return entries


def main():
    t0 = time.perf_counter()
    kit_entries = build_hykkousoi_kit()
    peoples_entry = build_hykkousoi_peoples_entry()
    manifest_path = CULTURES_DIR / 'hykkousoi_manifest.json'
    manifest_path.write_text(json.dumps({
        'culture': 'hykkousoi',
        'total_pieces': len(kit_entries),
        'kit_entries': kit_entries,
        'peoples_entry': peoples_entry,
    }, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = sum(1 for e in kit_entries if e['_body'] == 'mpfb_male')
    n_f = sum(1 for e in kit_entries if e['_body'] == 'mpfb_female')
    print(f'Successfully built {len(kit_entries)} Hykkousoi pieces ({n_m} male, {n_f} female) across Tiers 1-3 in {dt:.2f}s.')


if __name__ == '__main__':
    main()
