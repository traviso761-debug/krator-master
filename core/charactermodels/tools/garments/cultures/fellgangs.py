"""The Fellgangs Wardrobe Kit (`fellgangs` — Blakhed, West Rift Rim, Wildcat, Travellers & Kradz).

Builds all 8 canon Fellgangs tiers across both `mpfb_male` (`fg_m_*`) and `mpfb_female` (`fg_f_*`)
bodies (plus procedural upper-face Wildcat war-helm `fell_m_wildcat_mask` / `fell_f_wildcat_mask`
on the `wildcat_boast_hero` tier):

1. `blakhed_stairman`  — Chimes Gorge Porter & Townsfolk (flatcap, padded jerkin, A-frame gorge kreel, clogs)
2. `fowler_icecutter`  — Cliff Fowler & Glacier Ice-Sawyer (tarred sou'wester, oiled smock, ice-hook coil, crampon boots)
3. `drover_slate`      — Drovers' Rest & Slatebank Quarrier (drover brim, slate-rust maud plaid, salt pannier, hobnails)
4. `coppersmith`       — West-Rift Malachite Smelter (perforated copper-mesh furnace hood, riveted copper apron, tinker frame)
5. `traveller`         — Winterings Vardo Wagon Trader (vardo hat, painted harlequin oilcloth longcoat, pedlar box)
6. `barricade_picket`  — Highway-Choke Toll Raider (cut gas-cylinder rebar helm, roadsign/tyre brigandine, STOP buckler)
7. `wildcat_boast_hero`— Wildcat Fellgang-Kimr Boss (Wildcat war-helm, sloth/roadsign cuirass, trophy rack)
8. `kradz_caver`       — Feral Deep-Karst Blind-Caver (jawbone coif, cave-chitin harness, glow-fungus rib cage, karst sandals)

Run standalone to compile all `.glb` + `.morph.bin` pieces and emit `fellgangs_manifest.json`:
    python tools/garments/cultures/fellgangs.py
"""
import json
import math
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
    surface_out, chest_front, assemble_garment,
)
from garments.paint import P, B, PN, WOOL, leathery
from garments.types.torso import (
    torso_tube, stand_collar, collar_disc, band, pauldron,
)
from garments.types.limbs import limb_tube, trousers, full_gloves
from garments.types.footwear import boots, sandal
from garments.types.headgear import (
    head_landmarks_exact, head_rings, brim, horn, sculpted_faceplate,
)
from garments.types.accoutrements import (
    blob, button_row, tube, rosette,
)

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)


FELLGANGS_TIER_SHARES = [
    ['blakhed_stairman', 0.18],
    ['fowler_icecutter', 0.14],
    ['drover_slate', 0.14],
    ['coppersmith', 0.12],
    ['traveller', 0.12],
    ['barricade_picket', 0.14],
    ['wildcat_boast_hero', 0.08],
    ['kradz_caver', 0.08],
]

FELLGANGS_TIER_LABELS = {
    'blakhed_stairman': 'Blakhed Chimes-Gorge Stairman & Porter',
    'fowler_icecutter': 'Cliff Fowler & Glacier Ice-Sawyer',
    'drover_slate': "Drovers' Rest & Slatebank Quarrier",
    'coppersmith': 'West-Rift Malachite Smelter & Tinker',
    'traveller': 'Winterings Vardo Wagon Trader',
    'barricade_picket': 'Highway-Choke Barricade Toll Raider',
    'wildcat_boast_hero': 'Wildcat Fellgang-Kimr Boast Boss',
    'kradz_caver': 'Kradz Deep-Karst Blind-Caver',
}


# ===========================================================================================================
# SHARED FELLGANGS PAINTS
# ===========================================================================================================
def _p_roadsign(base='repochre', trim='soot'):
    return P(base, 0.05, [
        B('top', 0.0, 0.018, 'solid', trim),
        B('bottom', 0.0, 0.022, 'solid', trim),
    ], [
        PN(0.0, 1.0, 'fellgang_roadsign_plaid', 'soot', base, 0.18),
    ], fabric='metal.iron')


def _p_maud_plaid():
    return P('slate', 0.06, [
        B('bottom', 0.0, 0.036, 'fellgang_roadsign_plaid', 'rust', 'slate'),
        B('top', 0.0, 0.016, 'solid', 'peatumber'),
    ], [
        PN(0.0, 1.0, 'fellgang_roadsign_plaid', 'rust', 'slate', 0.22),
    ], fabric=WOOL)


def _p_peat_wool(base='peatumber', trim='slate'):
    return P(base, 0.06, [
        B('bottom', 0.0, 0.022, 'solid', trim),
        B('top', 0.0, 0.014, 'solid', trim),
    ], fabric=WOOL)


def _p_oiled(base='slate', trim='charcoal'):
    return P(base, 0.04, [
        B('bottom', 0.0, 0.020, 'solid', trim),
    ], fabric='cloth.oiled')


def _p_tyre():
    return leathery(P('charcoal', 0.05, [
        B('top', 0.0, 0.012, 'solid', 'soot'),
        B('bottom', 0.0, 0.012, 'solid', 'soot'),
    ], fabric='leather.cuir_bouilli'))


def _p_copper():
    return P('copper', 0.03, [
        B('bottom', 0.0, 0.018, 'solid', 'verdigris'),
        B('top', 0.0, 0.012, 'solid', 'soot'),
    ], fabric='metal.brass')


def _p_sloth_fur():
    return P('yakbrown', 0.07, [
        B('bottom', 0.0, 0.024, 'solid', 'umber'),
    ], fabric='fur.yak')


def _p_chitin():
    return P('bone', 0.05, [
        B('bottom', 0.0, 0.016, 'solid', 'taupe'),
    ], fabric='armor.lamellar.chitin')


# ===========================================================================================================
# SHARED FELLGANGS PROCEDURAL PRIMITIVES & LAYER-SAFE GEOMETRY HELPERS
# ===========================================================================================================
def _host_anchor(host_part, target_pt):
    pts = host_part.P.reshape(-1, 3)
    idx = int(np.argmin(np.linalg.norm(pts - np.asarray(target_pt, dtype=np.float64), axis=1)))
    return pts[idx].copy()


def _fg_skullcap_crown(name, paint, f_brow=0.60, f_low=-0.10, high=1.14, ease=0.019, rows=15, n=38, bulge=0.0):
    """Open-brow Fellgangs cap/sou'wester/hat/helm bowl sweeping down the rear occiput & upper nape (`f_low=-0.10`)
    so `covers_hair=True` headgear never leaves a bald rear cranium while keeping the front eyeline completely clear."""
    a, b, up, bk, left = head_frame()
    H = float(np.linalg.norm(b - a))
    high_use = max(float(high), 1.13)
    ease_use = max(float(ease), 0.018)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    f_rim = np.full(n, float(f_low), dtype=np.float64)
    half_span = 0.55 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = f_low + (f_brow - f_low) * (w ** 0.78)
    c_eq = a + (b - a) * 0.58
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        h_eq = first_hit(c_eq, d)
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.095) + ease_use
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u = i / float(max(rows - 1, 1))
        crown_swell = float(bulge) * (math.sin(math.pi * min(1.0, max(0.0, (u - 0.16) / 0.74))) ** 0.85)
        for j, d in enumerate(ds):
            f_ij = float(f_rim[j]) + (high_use - float(f_rim[j])) * u
            c_pos = a + (b - a) * f_ij
            if f_ij <= 0.74:
                c_ray = a + (b - a) * max(f_ij, 0.18)
                h_hit = first_hit(c_ray, d)
                base_r = (float(h_hit) if (h_hit is not None and 0.045 < h_hit < 0.145) else (r_eq[j] - ease_use)) + ease_use
                sw_w = min(1.0, max(0.0, (f_ij - 0.52) / 0.22))
                r_ij = base_r + crown_swell * sw_w
            else:
                u_top = min(1.0, (f_ij - 0.74) / max(0.08, high_use - 0.74))
                r_ij = (r_eq[j] + crown_swell) * max(0.04, math.sqrt(max(0.0, 1.0 - u_top ** 1.68)))
                if f_ij <= 0.96:
                    h_hit = first_hit(c_pos, d)
                    if h_hit is not None and 0.020 < h_hit < 0.145:
                        r_ij = max(r_ij, float(h_hit) + ease_use)
            Q[i, j] = c_pos + d * r_ij
    apex = b + up * max(0.030, (high_use - 1.0) * H + ease_use * 0.6)
    Q[-1] = apex + (Q[-1] - apex) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _dense_surface_pts(host_parts):
    """Dense subdivided point cloud over host trunk/drape/sleeve grids so overlays clear every triangle chord."""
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


def _pre_tuck_and_expand_armscye(main_pt, slv_parts):
    """Pre-apply `core.py` Rule A sleeve-root tuck & armscye sleeve-cap expansion on `main_pt` BEFORE building
    capelets, shoulder-plaids, crossed harnesses, or belts so `assemble_garment` never expands `main_pt` through them."""
    if not slv_parts:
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


def _proud_capelet(name, paint, host_parts, width=0.118, drop=0.082, clearance=0.0098):
    """High-density 56-col shoulder capelet / maud-plaid / pelt mantle conformed +9.8mm proud of trunk+sleeves
    in XY and over the sloped shoulder roof WITHOUT lifting the neck rim upward into an open funnel."""
    cp = collar_disc(name, width, paint, drop=drop, rows=10, n=56, scallop=0.02, ease=0.022)
    # its outer rows clamped inside the acromion, as `proud_collar_shawl` and the Iziz subjects' capelet are: running out
    # past it, the edge stood flat off the shoulder and the deltoid came through it as the arm swung (the owner's review of
    # 2026-12-14, Fowler "layer clipping on shoulders")
    x_acr = abs(float(core.J('LeftArm')[0])) - 0.006
    R_k = cp.P.shape[0]
    for r_i in range(R_k):
        x_cap = 0.090 + (x_acr - 0.090) * ((r_i / float(max(R_k - 1, 1))) ** 0.75)
        cp.P[r_i, :, 0] = np.clip(cp.P[r_i, :, 0], -x_cap, x_cap)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        R_c, C_c = cp.P.shape[:2]
        for r_i in range(R_c):
            bolster = 0.0020 * math.sin(math.pi * r_i / max(R_c - 1, 1))
            clr_r = clearance + bolster
            for c_i in range(C_c):
                px, py, pz = float(cp.P[r_i, c_i, 0]), float(cp.P[r_i, c_i, 1]), float(cp.P[r_i, c_i, 2])
                c2 = spine_at(min(pz, core.TOP))[:2]
                dx, dy = px - float(c2[0]), py - float(c2[1])
                rc = math.hypot(dx, dy)
                if rc > 1e-6:
                    u_dir = np.array([dx / rc, dy / rc])
                    z_m = np.abs(surf[:, 2] - pz) <= 0.022
                    if z_m.any():
                        tv = surf[z_m]
                        tv_d = tv[:, :2] - c2[None, :]
                        tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                        sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.32)
                        if sec.any():
                            r_req = float(tv_r[sec].max()) + clr_r
                            if rc < r_req:
                                px = float(c2[0]) + u_dir[0] * r_req
                                py = float(c2[1]) + u_dir[1] * r_req
                                cp.P[r_i, c_i, 0] = px
                                cp.P[r_i, c_i, 1] = py
                if abs(px) >= 0.068 and abs(dy) <= 0.075 and pz >= core.SHOULDER - 0.065:
                    sh_m = (np.abs(surf[:, 0] - px) <= 0.020) & (np.abs(surf[:, 1] - py) <= 0.020) & (surf[:, 2] >= core.SHOULDER - 0.080)
                    if sh_m.any():
                        z_req = min(core.TOP + 0.004, float(surf[sh_m, 2].max()) + clr_r)
                        if pz < z_req:
                            cp.P[r_i, c_i, 2] = z_req
                cp.P[r_i, c_i, 2] = min(float(cp.P[r_i, c_i, 2]), core.TOP + 0.004)
        cp.no_conform = True
    cp.role = 'band'
    return cp


def _proud_crossed_sash(name, paint, host_parts, width=0.056, clearance=0.0092):
    """High-density 64-col diagonal harness/baldric/sash seated cleanly outside all underlying trunk, capelet & sleeve triangles."""
    s = band(name, core.WAIST - 0.015, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        for r_i in range(R_s):
            bolster = 0.0024 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            for c_i in range(C_s):
                px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
                x_lim = (1.0 - u_sh) * 0.144 + u_sh * 0.106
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
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.068]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.40)
                        if ok.any():
                            proj = float((nb_v[ok] @ u_out).max())
                            s.P[r_i, c_i] = c_ref + u_out * (proj + clearance + bolster)
        s.no_conform = True
    s.role = 'band'
    return s


def _proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0090):
    """High-density 52-col waist belt/sash seated cleanly outside all underlying trunk, capelet & harness layers."""
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
    b_pt = torso_tube(name, z0, z1, 0.034, paint, n=52, rows=7, hull_from=z0, role='band')
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        R_b, C_b = b_pt.P.shape[:2]
        for r_i in range(R_b):
            pz = float(np.median(b_pt.P[r_i, :, 2]))
            b_pt.P[r_i, :, 2] = pz
            bolster = 0.0024 * math.sin(math.pi * r_i / max(R_b - 1, 1))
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


def _expand_cuffs(parts_or_part, extra=0.0070):
    """Expand forearm cuffs/bracers/gauntlets radially outward from each ring centroid so tapered coat sleeves never bleed through."""
    plist = parts_or_part if isinstance(parts_or_part, (list, tuple)) else [parts_or_part]
    for pt in plist:
        if pt is None or getattr(pt, 'P', None) is None or pt.P.ndim != 3:
            continue
        nm = getattr(pt, 'name', '')
        if any(tok in nm for tok in ('cuff', 'bracer', 'trim')):
            for r_i in range(pt.P.shape[0]):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + extra) / np.maximum(nrm, 1e-6))
    return parts_or_part


def _sealed_full_gloves(gid, cuff_paint, hand_paint, f0=0.52, ease=0.018):
    """Expand gauntlet cuffs +7mm over sleeves while sealing the distal wrist rim (`r_i == -1`) snugly onto `palm`
    so no camera angle can ever peek into the wrist mouth to see the tucked sleeve inside."""
    pts = list(full_gloves(gid, cuff_paint, hand_paint, f0=f0, ease=ease))
    for pt in pts:
        nm = getattr(pt, 'name', '')
        if '_cuff_' in nm:
            R_c = pt.P.shape[0]
            for r_i in range(R_c):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                if r_i == R_c - 1:
                    # Tuck distal wrist edge cleanly inside `palm` wrist collar
                    pt.P[r_i] = ctr + d * 0.58
                elif r_i == R_c - 2:
                    pt.P[r_i] = ctr + d * ((nrm + 0.0035) / np.maximum(nrm, 1e-6))
                else:
                    pt.P[r_i] = ctr + d * ((nrm + 0.0075) / np.maximum(nrm, 1e-6))
        elif '_palm_' in nm:
            for r_i in (0, 1, 2):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + 0.0035) / np.maximum(nrm, 1e-6))
    return pts


def _push_arm_out(part, side, dr):
    """Push a pauldron/arm Part radially outward from the shoulder-to-elbow axis by `dr`."""
    a, e = J(side + 'Arm'), J(side + 'ForeArm')
    ax = e - a
    ax_len = max(float(np.linalg.norm(ax)), 1e-6)
    ax_u = ax / ax_len
    P_new = part.P.copy()
    for r in range(P_new.shape[0]):
        for c in range(P_new.shape[1]):
            v = P_new[r, c] - a
            proj = float(np.dot(v, ax_u))
            rad_v = v - ax_u * proj
            rn = float(np.linalg.norm(rad_v))
            if rn > 1e-6:
                P_new[r, c] = P_new[r, c] + (rad_v / rn) * float(dr)
    part.P = P_new
    return part


def _build_wildcat_mask(sex, gid_h):
    """Solid high-res procedural upper-face Wildcat war-helm (`fell_{m,f}_wildcat_mask`)."""
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    fwd = -bk
    hv = core.CO[core.CO[:, 2] > float(a[2]) + 0.01]
    z_skull_top = float(hv[:, 2].max()) if len(hv) else float(b[2])
    c_mid = a + (b - a) * 0.54

    sign_p = _p_roadsign('repochre', 'soot')
    iron_p = P('iron', 0.05, [B('bottom', 0.0, 0.02, 'solid', 'rust')], fabric='metal.iron')
    bone_p = P('ivory', 0.04, [B('bottom', 0.0, 0.02, 'solid', 'umber')], fabric='armor.osteoderm.scute')

    n = 40
    rows = 16
    ease = 0.021
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]

    base_rs = []
    for d in ds:
        hits = []
        for ff in (0.25, 0.42, 0.58, 0.74, 0.86):
            h = first_hit(a + (b - a) * ff, d, maxd=0.28)
            if h is not None and 0.04 < h < 0.20:
                hits.append(float(h))
        base_rs.append((max(hits) if hits else 0.098) + ease)
    base_rs = np.array(base_rs, dtype=np.float64)
    base_rs = np.array([np.mean([base_rs[(j + dj) % n] for dj in (-2, -1, 0, 1, 2)]) for j in range(n)])

    f_front_visor = max(f_eyes + 0.04, f_brow - 0.01)
    f_rim = np.zeros(n, dtype=np.float64)
    for j, an in enumerate(angles):
        ang_front = abs(an - math.pi)
        if ang_front < 0.72:
            w = 0.5 + 0.5 * math.cos(math.pi * ang_front / 0.72)
            f_rim[j] = 0.22 + (f_front_visor - 0.22) * (w ** 1.15)
        elif ang_front < 1.55:
            t = (ang_front - 0.72) / (1.55 - 0.72)
            f_rim[j] = 0.22 * (1.0 - t) + (-0.10) * t
        else:
            f_rim[j] = -0.10

    z_dome_start = max(float((a + (b - a) * 0.78)[2]), z_skull_top - 0.020)
    z_apex = z_skull_top + 0.026
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u = i / float(max(rows - 1, 1))
        for j, (an, d) in enumerate(zip(angles, ds)):
            z_rim_j = float((a + (b - a) * f_rim[j])[2])
            if u < 0.68:
                t = u / 0.68
                z_ij = z_rim_j + (z_dome_start - z_rim_j) * t
                keel = 0.006 * math.exp(-((abs(an - math.pi) if abs(an - math.pi) < 0.5 else min(an, 2 * math.pi - an)) / 0.22) ** 2)
                r_scale = 1.0 + 0.03 * (1.0 - t)
                r_ij = base_rs[j] * r_scale + keel * t
            else:
                t = (u - 0.68) / 0.32
                phi = t * (0.5 * math.pi)
                z_ij = z_dome_start + (z_apex - z_dome_start) * math.sin(phi)
                r_ij = base_rs[j] * max(0.005, math.cos(phi) ** 0.88)
            Q[i, j] = np.array([c_mid[0], c_mid[1], z_ij], dtype=np.float64) + d * r_ij
    apex_pt = np.array([c_mid[0], c_mid[1], z_apex + 0.002], dtype=np.float64)
    for j, d in enumerate(ds):
        Q[-1, j] = apex_pt + d * 0.0005

    helm_dome = Part(f'{gid_h}_dome', Q, True, ['body'] * rows, sign_p, rigid_joint='Head')

    Q_brow = np.zeros((3, n, 3), dtype=np.float64)
    for bi, dz_b in enumerate((0.0, 0.011, 0.022)):
        for j, d in enumerate(ds):
            p_base = Q[0, j] if bi == 0 else (0.5 * Q[0, j] + 0.5 * Q[1, j] if bi == 1 else Q[1, j])
            Q_brow[bi, j] = p_base + d * 0.0045 + up * (dz_b * 0.35)
    brow_band = Part(f'{gid_h}_brow_band', Q_brow, True, ['body'] * 3, iron_p, rigid_joint='Head')

    j_front = int(np.argmin(np.abs(angles - math.pi)))
    p_brow_f = Q[1, j_front] + fwd * 0.004
    nasal_pts = [
        p_brow_f + up * 0.018,
        p_brow_f - up * 0.018 + fwd * 0.008,
        p_brow_f - up * 0.044 + fwd * 0.006,
    ]
    nasal = horn(f'{gid_h}_nasal', nasal_pts, 0.014, 0.006, iron_p, n=8, rows=6, rigid_joint='Head')

    parts = [helm_dome, brow_band, nasal]

    for sgn, tag in ((1.0, 'L'), (-1.0, 'R')):
        side_v = left * sgn
        e0 = _host_anchor(helm_dome, apex_pt - up * 0.036 + side_v * 0.058 + fwd * 0.024)
        e1 = e0 + up * 0.042 + side_v * 0.018 + fwd * 0.006
        e2 = e1 + up * 0.028 + side_v * 0.006 - fwd * 0.008
        parts.append(horn(f'{gid_h}_ear_{tag}', [e0, e1, e2], 0.020, 0.004, iron_p, n=8, rows=6, rigid_joint='Head'))

        h0 = _host_anchor(helm_dome, np.array([c_mid[0], c_mid[1], z_dome_start - 0.010]) + side_v * (float(base_rs.mean()) * 0.96) + fwd * 0.012)
        h1 = h0 + side_v * 0.058 + up * 0.036 - fwd * 0.018
        h2 = h1 + side_v * 0.034 + up * 0.068 - fwd * 0.032
        h3 = h2 - side_v * 0.014 + up * 0.052 + fwd * 0.016
        parts.append(horn(f'{gid_h}_horn_{tag}', [h0, h1, h2, h3], 0.024, 0.005, bone_p, n=12, rows=9, rigid_joint='Head'))

    return assemble_garment(
        gid_h, 'Wildcat Riveted Highway-Sign & Bone-Horn Upper-Face War-Helm', 'head', 'fellgangs',
        parts, covers_hair=True, covers_face=False,
    )


def _fg_sleeves(gid, end, ease, paint, ease_end=0.009, rows=12, n=24, rmax=0.135):
    """Fellgangs sleeves with deep shoulder-root tuck (`start_back=0.055`) and tapered wrist (`ease_end=0.009`)
    so forearm cuffs, bracers, and gauntlets clear them cleanly with zero sleeve-in-glove bleed."""
    out = []
    for s in (L, R):
        a, e, h = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
        if end == 'elbow':
            path = [a, e]
        elif end == 'gauntlet':
            path = [a, e, e + (h - e) * 0.80]
        elif end == 'wrist':
            path = [a, e, h - (h - e) * 0.10]
        else:
            path = [a, a + (e - a) * float(end)]
        out.append(limb_tube(f'{gid}_sleeve_{s[0]}', None, None, ease, paint, n=n, rows=rows,
                             ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
                             rmax=rmax, role='sleeve', side=s[0]))
    return out


def _bracers(gid, paint, f0=0.52, f1=0.97, ease=0.019, trim_paint=None):
    parts = []
    for s in (L, R):
        e, w = J(s + 'ForeArm'), J(s + 'Hand')
        parts.append(limb_tube(f'{gid}_bracer_{s[0]}', e + (w - e) * f0, e + (w - e) * f1,
                               ease, paint, n=20, rows=8, side=s[0]))
        if trim_paint is not None:
            parts.append(limb_tube(f'{gid}_trim_{s[0]}', e + (w - e) * (f0 + 0.08), e + (w - e) * (f1 - 0.08),
                                   ease + 0.004, trim_paint, n=20, rows=4, side=s[0]))
    return _expand_cuffs(parts, extra=0.0070)


def _mark_rigid_dorsal(parts):
    """Lock all rigid Spine2 dorsal pack parts at their coat-clearing depth (`clearance=0.048..0.055`)
    so `core.py` `D_back` never pulls them inward into thick Fellgangs coats, plaids, or oilskin capelets."""
    for pt in parts:
        if pt is not None:
            pt.no_conform = True
            pt.role = 'drape'
    return parts


def _dorsal_pad(gid, pad_paint, z_off=-0.02, pad_size=(0.20, 0.042, 0.25), clearance=0.049):
    """Coat-clearing Spine2 dorsal backing pad seated +49mm off bare back skin."""
    c_sp = spine_at(core.CHEST + z_off)
    anc = surface_out(c_sp, BACK_DIR, max(float(clearance), 0.046), bvh=core.BVH_T)
    pad = blob(f'{gid}_dpad', anc, pad_size, pad_paint, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    return pad, anc


def _back_gorge_kreel(gid, wood_p, sack_p, strap_p):
    """Ash-wood A-frame Chimes Gorge *kreel* + lashed salt/grain sacks on full-height woven back-board pad."""
    pad, anc = _dorsal_pad(gid, strap_p, z_off=-0.015, pad_size=(0.24, 0.044, 0.36), clearance=0.050)
    c_k = anc + BACK_DIR * 0.018
    parts = [pad]
    for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
        p0 = c_k + np.array([sgn * 0.095, 0.004, -0.15])
        p1 = c_k + np.array([sgn * 0.068, 0.008, 0.16])
        parts.append(tube(f'{gid}_rail_{tag}', [p0, p1], 0.014, wood_p, n=8, rigid_joint='Spine2'))
    for ci, dz in enumerate((-0.11, 0.01, 0.12)):
        hw = 0.092 - 0.010 * ci
        parts.append(tube(f'{gid}_rung_{ci}',
                          [c_k + np.array([-hw, 0.006, dz]), c_k + np.array([hw, 0.006, dz])],
                          0.011, wood_p, n=8, rigid_joint='Spine2'))
    parts.append(blob(f'{gid}_sack_lo', c_k + np.array([0.0, 0.012, -0.06]), (0.145, 0.068, 0.105),
                      sack_p, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2'))
    parts.append(blob(f'{gid}_sack_hi', c_k + np.array([0.0, 0.012, 0.075]), (0.125, 0.062, 0.092),
                      sack_p, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2'))
    return _mark_rigid_dorsal(parts)


def _back_ice_hook_coil(gid, rope_p, iron_p, strap_p):
    """Coiled tarred abseil rope & forged glacier ice-hook on tarred oilskin dorsal apron-pad."""
    pad, anc = _dorsal_pad(gid, strap_p, z_off=-0.02, pad_size=(0.23, 0.042, 0.27), clearance=0.050)
    c_r = anc + BACK_DIR * 0.018
    parts = [pad]
    n_c = 18
    pts = [c_r + np.array([math.cos(a) * 0.102, 0.004, math.sin(a) * 0.112])
           for a in np.linspace(0.0, 2.0 * math.pi, n_c + 1)]
    parts.append(tube(f'{gid}_coil', pts, 0.024, rope_p, n=10, rigid_joint='Spine2'))
    h0 = c_r + np.array([-0.095, 0.014, -0.17])
    h1 = c_r + np.array([0.095, 0.016, 0.20])
    parts.append(tube(f'{gid}_haft', [h0, h1], 0.013, P('umber', 0.05, fabric='wood.painted'), n=8, rigid_joint='Spine2'))
    hook_pts = [h1 - np.array([0.018, 0.0, 0.018]), h1 + np.array([0.055, 0.008, 0.018]), h1 + np.array([0.092, 0.008, -0.036])]
    parts.append(horn(f'{gid}_hook', hook_pts, 0.014, 0.004, iron_p, n=8, rows=6, rigid_joint='Spine2'))
    return _mark_rigid_dorsal(parts)


def _back_box_or_pannier(gid, body_p, trim_p, strap_p, dims=(0.165, 0.080, 0.180), lid=True):
    """Dorsal salt pannier or painted vardo pedlar's box on coat-clearing dorsal mounting pad."""
    pad, anc = _dorsal_pad(gid, strap_p, z_off=-0.025, pad_size=(0.20, 0.040, 0.22), clearance=0.049)
    c_b = anc + BACK_DIR * 0.026
    parts = [pad, blob(f'{gid}_box', c_b, dims, body_p, n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2')]
    if lid:
        parts.append(blob(f'{gid}_lid', c_b + np.array([0.0, 0.002, dims[2] * 0.42]),
                          (dims[0] * 1.05, dims[1] * 1.05, 0.036), trim_p, n=16, rows=5, out=BACK_DIR, rigid_joint='Spine2'))
    return _mark_rigid_dorsal(parts)


def _back_tinker_frame(gid, copper_p, wood_p, strap_p):
    """West-Rift smelter's copper-pipe & ingot tinker frame on scorched-hide dorsal board."""
    pad, anc = _dorsal_pad(gid, strap_p, z_off=-0.02, pad_size=(0.22, 0.042, 0.28), clearance=0.050)
    c_f = anc + BACK_DIR * 0.018
    parts = [pad]
    for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
        p0 = c_f + np.array([sgn * 0.068, 0.016, -0.14])
        p1 = c_f + np.array([sgn * 0.068, 0.016, 0.17])
        parts.append(tube(f'{gid}_cyl_{tag}', [p0, p1], 0.042, copper_p, n=12, rigid_joint='Spine2'))
    parts.append(tube(f'{gid}_pipe', [c_f + np.array([-0.068, 0.016, 0.16]),
                                      c_f + np.array([0.0, 0.020, 0.22]),
                                      c_f + np.array([0.068, 0.016, 0.16])],
                      0.014, wood_p, n=8, rigid_joint='Spine2'))
    return _mark_rigid_dorsal(parts)


def _back_barricade_buckler(gid, sign_p, rim_p, strap_p):
    """Octagonal sheared-highway STOP/YIELD sign buckler slung on coat-clearing dorsal mounting pad."""
    pad, anc = _dorsal_pad(gid, strap_p, z_off=-0.02, pad_size=(0.21, 0.044, 0.23), clearance=0.054)
    c_s = anc + BACK_DIR * 0.022
    parts = [
        pad,
        rosette(f'{gid}_oct_sign', c_s, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                0.20, sign_p, n=8, thick=0.018, rigid_joint='Spine2'),
        rosette(f'{gid}_boss', c_s + BACK_DIR * 0.010, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                0.056, rim_p, n=8, thick=0.015, rigid_joint='Spine2'),
    ]
    return _mark_rigid_dorsal(parts)


def _back_wildcat_trophy_rack(gid, iron_p, bone_p, sign_p, strap_p):
    """Spiked rebar & megafauna-horn boast-trophy rack on coat-clearing dorsal mounting pad."""
    pad, anc = _dorsal_pad(gid, strap_p, z_off=-0.015, pad_size=(0.23, 0.044, 0.30), clearance=0.051)
    c_r = anc + BACK_DIR * 0.022
    parts = [
        pad,
        rosette(f'{gid}_plate', c_r, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                0.135, sign_p, n=8, thick=0.018, rigid_joint='Spine2'),
    ]
    for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
        r0 = c_r + np.array([sgn * 0.04, 0.002, -0.09])
        r1 = c_r + np.array([sgn * 0.15, 0.016, 0.28])
        parts.append(tube(f'{gid}_rebar_{tag}', [r0, r1], 0.011, iron_p, n=8, rigid_joint='Spine2'))
        h0 = c_r + np.array([sgn * 0.068, 0.004, 0.07])
        h1 = h0 + np.array([sgn * 0.115, 0.024, 0.085])
        h2 = h1 + np.array([sgn * 0.038, 0.014, 0.105])
        parts.append(horn(f'{gid}_horn_{tag}', [h0, h1, h2], 0.024, 0.005, bone_p, n=10, rows=7, rigid_joint='Spine2'))
    return _mark_rigid_dorsal(parts)


def _back_kradz_bone_cage(gid, bone_p, glow_p, strap_p):
    """Curved cave-predator ribcage basket holding luminous pale-cyan glow-fungus on bat-leather reflector pad."""
    pad, anc = _dorsal_pad(gid, strap_p, z_off=-0.02, pad_size=(0.19, 0.042, 0.23), clearance=0.049)
    c_g = anc + BACK_DIR * 0.024
    parts = [
        pad,
        blob(f'{gid}_fungus', c_g, (0.082, 0.056, 0.105), glow_p, n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2'),
    ]
    for ri, dz in enumerate((-0.065, -0.020, 0.025, 0.070)):
        rib_pts = [
            c_g + np.array([-0.072, -0.006, dz]),
            c_g + np.array([-0.055, 0.036, dz + 0.008]),
            c_g + np.array([0.0, 0.050, dz + 0.012]),
            c_g + np.array([0.055, 0.036, dz + 0.008]),
            c_g + np.array([0.072, -0.006, dz]),
        ]
        parts.append(tube(f'{gid}_rib_{ri}', rib_pts, 0.010, bone_p, n=6, rigid_joint='Spine2'))
    return _mark_rigid_dorsal(parts)


# ===========================================================================================================
# TIER BUILDERS (1..8)
# ===========================================================================================================
def _build_blakhed_stairman(sex, body_id):
    set_body(body_id)
    TOP, WAIST = core.TOP, core.WAIST
    entries = []
    peat_p = _p_peat_wool('peatumber', 'slate')
    slate_p = _p_peat_wool('slate', 'peatumber')

    # HEAD: Greased slate-wool pit flatcap with full occipital/nape skullcap (`f_low=-0.10`) & forward peak
    gid_h = f'fg_{sex}_flatcap'
    parts_h = [
        _fg_skullcap_crown(f'{gid_h}_crown', slate_p, f_brow=0.60, f_low=-0.10, high=1.14, ease=0.020, bulge=0.010),
        brim(f'{gid_h}_peak', 0.61, 0.046, P('charcoal', 0.05, fabric=WOOL), ease=0.021, droop=0.008),
    ]
    entries.append(assemble_garment(gid_h, 'Blakhed Slate-Wool Pit Flatcap', 'head', 'fellgangs', parts_h,
                                    covers_hair=True, covers_face=False))

    # TORSO: Single-wall padded porter jerkin + leather shoulder bolsters + proud 52-col saddle belt
    gid_t = f'fg_{sex}_porter_jerkin'
    bolster_p = leathery(P('saddle', 0.06, [B('bottom', 0.0, 0.016, 'solid', 'soot')], fabric='leather.polished'))
    jerkin = torso_tube(f'{gid_t}_jerkin', TOP + 0.010, WAIST - 0.055, ease=0.022, paint=peat_p, n=44)
    slvs = _fg_sleeves(gid_t, 'wrist', 0.017, slate_p, ease_end=0.009)
    _pre_tuck_and_expand_armscye(jerkin, slvs)
    bol_l = _push_arm_out(pauldron(f'{gid_t}_bolster_L', L, bolster_p, reach=0.28, ease=0.025), L, 0.010)
    bol_r = _push_arm_out(pauldron(f'{gid_t}_bolster_R', R, bolster_p, reach=0.28, ease=0.025), R, 0.010)
    belt = _proud_belt(f'{gid_t}_waist', WAIST - 0.026, WAIST + 0.028, bolster_p, [jerkin], clearance=0.0090)
    parts_t = [jerkin, stand_collar(gid_t, slate_p, high=0.036), bol_l, bol_r, belt] + slvs
    entries.append(assemble_garment(gid_t, 'Blakhed Padded Porter Jerkin', 'torso', 'fellgangs', parts_t))

    # BACK: Ash-wood A-frame Chimes Gorge kreel
    gid_b = f'fg_{sex}_gorge_kreel'
    entries.append(assemble_garment(gid_b, 'Chimes Gorge Ash-Wood A-Frame Kreel', 'back', 'fellgangs',
                                    _back_gorge_kreel(gid_b, P('umber', 0.05, fabric='wood.painted'),
                                                      P('oat', 0.06, [B('bottom', 0.0, 0.02, 'solid', 'peatumber')],
                                                        fabric='cloth.cotton.coarse'),
                                                      bolster_p)))

    # GLOVES: Tarred hemp rope-hauling wraps (expanded +7mm outside tapered sleeves)
    gid_g = f'fg_{sex}_hemp_grips'
    entries.append(assemble_garment(gid_g, 'Blakhed Tarred Hemp Rope-Grips', 'gloves', 'fellgangs',
                                    _bracers(gid_g, P('oat', 0.06, fabric='straw.reed.plaited'), f0=0.58, f1=0.97)))

    # LEGS: Heavy peat-brown corduroy pit breeches
    gid_l = f'fg_{sex}_cord_breeches'
    entries.append(assemble_garment(gid_l, 'Blakhed Peat-Wool Pit Breeches', 'legs', 'fellgangs',
                                    list(trousers(gid_l, peat_p, ease=0.011, ease_end=0.010,
                                                  cuff=core.ANKLE + 0.015, bag=0.004)), legged=True))

    # FEET: Iron-shod wooden-soled clog-boots
    gid_f = f'fg_{sex}_clog_boots'
    entries.append(assemble_garment(gid_f, 'Blakhed Iron-Shod Clog-Boots', 'feet', 'fellgangs',
                                    boots(gid_f, P('umber', 0.05, fabric='wood.painted'),
                                          leathery(P('charcoal', 0.05, fabric='leather.polished')),
                                          top=0.42, wraps=1, wrap_paint=P('iron', 0.03, fabric='metal.iron'))))
    return entries


def _build_fowler_icecutter(sex, body_id):
    set_body(body_id)
    TOP, WAIST = core.TOP, core.WAIST
    entries = []
    oil_p = _p_oiled('slate', 'charcoal')
    oil_dk = _p_oiled('charcoal', 'soot')

    # HEAD: Broad-brimmed tarred oilcloth sou'wester with full occipital rain-liner (`f_low=-0.10`)
    gid_h = f'fg_{sex}_tarred_souwester'
    parts_h = [
        _fg_skullcap_crown(f'{gid_h}_dome', oil_dk, f_brow=0.60, f_low=-0.10, high=1.14, ease=0.020, bulge=0.008),
        brim(f'{gid_h}_brim', 0.61, 0.095, oil_dk, ease=0.021, droop=0.022),
    ]
    entries.append(assemble_garment(gid_h, 'Fellgang Tarred Oilcloth Souwester', 'head', 'fellgangs', parts_h,
                                    covers_hair=True, covers_face=False))

    # TORSO: Single-wall oiled smock + proud 56-col oilskin capelet + proud 64-col hemp abseil harness + proud 52-col belt
    gid_t = f'fg_{sex}_fowler_smock'
    hemp_p = P('oat', 0.06, fabric='straw.reed.plaited')
    smock = torso_tube(f'{gid_t}_smock', TOP + 0.010, WAIST - 0.055, ease=0.022, paint=oil_p, n=44)
    slvs = _fg_sleeves(gid_t, 'gauntlet', 0.017, oil_p, ease_end=0.009)
    _pre_tuck_and_expand_armscye(smock, slvs)
    capelet = _proud_capelet(f'{gid_t}_capelet', oil_dk, [smock] + slvs, width=0.118, drop=0.082, clearance=0.0095)
    abseil = _proud_crossed_sash(f'{gid_t}_abseil', hemp_p, [smock, capelet] + slvs, width=0.050, clearance=0.0090)
    belt = _proud_belt(f'{gid_t}_waist', WAIST - 0.026, WAIST + 0.028, hemp_p, [smock, capelet, abseil], clearance=0.0090)
    parts_t = [smock, stand_collar(gid_t, oil_dk, high=0.038), capelet, abseil, belt] + slvs
    entries.append(assemble_garment(gid_t, 'Fowler Oiled Smock & Abseil Harness', 'torso', 'fellgangs', parts_t))

    # BACK: Coiled tarred abseil rope & glacier ice-hook
    gid_b = f'fg_{sex}_ice_hook_coil'
    entries.append(assemble_garment(gid_b, 'Glacier Ice-Hook & Abseil Rope Coil', 'back', 'fellgangs',
                                    _back_ice_hook_coil(gid_b, hemp_p, P('iron', 0.03, fabric='metal.iron'), oil_dk)))

    # GLOVES: Tallow-greased climbing mitts (wrist-sealed +7mm outside tapered sleeves)
    gid_g = f'fg_{sex}_tallow_mitts'
    entries.append(assemble_garment(gid_g, 'Fowler Tallow-Greased Climbing Mitts', 'gloves', 'fellgangs',
                                    _sealed_full_gloves(gid_g, oil_dk, leathery(P('umber', 0.05, fabric='leather.buckskin')),
                                                        f0=0.52, ease=0.018)))

    # LEGS: Tarred oilcloth overtrousers
    gid_l = f'fg_{sex}_oiled_overtrousers'
    entries.append(assemble_garment(gid_l, 'Fowler Tarred Oilcloth Overtrousers', 'legs', 'fellgangs',
                                    list(trousers(gid_l, oil_dk, ease=0.011, ease_end=0.010,
                                                  cuff=core.ANKLE + 0.015, bag=0.004)), legged=True))

    # FEET: Iron-strapped glacier crampon boots
    gid_f = f'fg_{sex}_crampon_boots'
    entries.append(assemble_garment(gid_f, 'Ice-Sawyer Iron-Strapped Crampon Boots', 'feet', 'fellgangs',
                                    boots(gid_f, P('iron', 0.03, fabric='metal.iron'), oil_dk,
                                          top=0.52, wraps=3, wrap_paint=P('steel', 0.03, fabric='metal.iron'))))
    return entries


def _build_drover_slate(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    entries = []
    plaid_p = _p_maud_plaid()
    slate_p = _p_peat_wool('slate', 'rust')

    # HEAD: Wide-brimmed felted slate-wool drover hat with full occipital skullcap (`f_low=-0.10`)
    gid_h = f'fg_{sex}_drover_brim'
    parts_h = [
        _fg_skullcap_crown(f'{gid_h}_crown', slate_p, f_brow=0.60, f_low=-0.10, high=1.14, ease=0.019),
        brim(f'{gid_h}_brim', 0.61, 0.088, slate_p, ease=0.020, droop=0.014),
        head_rings(f'{gid_h}_cord', 0.61, 0.69, 0.021, P('rust', 0.05, fabric=WOOL), n=38, rows=3),
    ]
    entries.append(assemble_garment(gid_h, 'Drovers Rest Felted Slate Brim-Hat', 'head', 'fellgangs', parts_h,
                                    covers_hair=True, covers_face=False))

    # TORSO: Single-wall slate tunic + proud 56-col maud-plaid shawl + copper ring-brooch + proud 52-col leather belt
    gid_t = f'fg_{sex}_drover_plaid'
    tunic = torso_tube(f'{gid_t}_tunic', TOP + 0.010, WAIST - 0.055, ease=0.022, paint=slate_p, n=44)
    slvs = _fg_sleeves(gid_t, 'gauntlet', 0.017, slate_p, ease_end=0.009)
    _pre_tuck_and_expand_armscye(tunic, slvs)
    maud = _proud_capelet(f'{gid_t}_maud', plaid_p, [tunic] + slvs, width=0.118, drop=0.082, clearance=0.0098)
    belt = _proud_belt(f'{gid_t}_waist', WAIST - 0.026, WAIST + 0.028,
                       leathery(P('saddle', 0.05, fabric='leather.polished')), [tunic, maud], clearance=0.0090)
    cf = _host_anchor(maud, chest_front(CHEST + 0.055, 0.036) + np.array([0.042, 0.0, 0.0])) + np.array([0.0, -0.005, 0.0])
    brooch = rosette(f'{gid_t}_brooch', cf, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]),
                     0.026, _p_copper(), n=14, thick=0.010, rigid_joint='Spine2')
    brooch.no_conform = True
    parts_t = [tunic, stand_collar(gid_t, slate_p, high=0.038), maud, belt, brooch] + slvs
    entries.append(assemble_garment(gid_t, 'Slatebank Maud-Plaid & Copper Brooch', 'torso', 'fellgangs', parts_t))

    # BACK: Woven willow salt pannier basket
    gid_b = f'fg_{sex}_salt_pannier'
    entries.append(assemble_garment(gid_b, 'Drovers Rest Salt-Block Pannier', 'back', 'fellgangs',
                                    _back_box_or_pannier(gid_b, P('oat', 0.06, [B('top', 0.0, 0.02, 'solid', 'rust')],
                                                                  fabric='straw.reed.plaited'),
                                                         plaid_p, leathery(P('saddle', 0.05, fabric='leather.polished')))))

    # GLOVES: Quarryman's cuffed leather gloves (wrist-sealed +7mm outside tapered sleeves)
    gid_g = f'fg_{sex}_cuff_gloves'
    entries.append(assemble_garment(gid_g, 'Slatebank Cuffed Quarry Gloves', 'gloves', 'fellgangs',
                                    _sealed_full_gloves(gid_g, leathery(P('saddle', 0.05, fabric='leather.polished')),
                                                        leathery(P('umber', 0.05, fabric='leather.buckskin')),
                                                        f0=0.52, ease=0.018)))

    # LEGS: Slate-wool trousers with buckled gaiters
    gid_l = f'fg_{sex}_gaiter_trousers'
    entries.append(assemble_garment(gid_l, 'Drovers Slate-Wool Gaiter Trousers', 'legs', 'fellgangs',
                                    list(trousers(gid_l, slate_p, ease=0.011, ease_end=0.010,
                                                  cuff=core.ANKLE + 0.015, bag=0.004)), legged=True))

    # FEET: Stout hobnailed quarry boots
    gid_f = f'fg_{sex}_hobnail_boots'
    entries.append(assemble_garment(gid_f, 'Slatebank Hobnailed Quarry Boots', 'feet', 'fellgangs',
                                    boots(gid_f, P('soot', 0.04, fabric='metal.iron'),
                                          leathery(P('saddle', 0.05, fabric='leather.polished')),
                                          top=0.48, wraps=2, wrap_paint=P('umber', 0.05, fabric='leather.polished'))))
    return entries


def _build_coppersmith(sex, body_id):
    set_body(body_id)
    TOP, WAIST, KNEE = core.TOP, core.WAIST, core.KNEE
    entries = []
    cop_p = _p_copper()
    hide_p = leathery(P('umber', 0.06, [B('bottom', 0.0, 0.028, 'solid', 'copper')], fabric='leather.cuir_bouilli'))
    smelter_apron_p = leathery(P('umber', 0.05, [
        B('top', 0.0, 0.34, 'solid', 'copper'),
        B('top', 0.34, 0.38, 'solid', 'verdigris'),
        B('bottom', 0.0, 0.048, 'solid', 'copper'),
    ], fabric='leather.cuir_bouilli'))

    # HEAD: Perforated copper-mesh furnace visor hood (`covers_hair=True, covers_face=True`)
    gid_h = f'fg_{sex}_smelter_hood'
    parts_h = [
        head_rings(f'{gid_h}_hood', -0.10, 1.08, 0.021, hide_p, n=38, rows=14, apex=True),
        sculpted_faceplate(f'{gid_h}_visor', cop_p, f_top=0.74, f_bot=0.02, ease=0.019, span=0.48),
    ]
    entries.append(assemble_garment(gid_h, 'West-Rift Copper-Mesh Smelter Hood', 'head', 'fellgangs', parts_h,
                                    covers_hair=True, covers_face=True))

    # TORSO: Single-wall riveted copper-bib & scorched-hide smelter apron (cloth-sim below waist) + proud copper yoke & belt
    gid_t = f'fg_{sex}_smith_apron'
    apron = torso_tube(f'{gid_t}_apron', KNEE - 0.04, TOP + 0.008, ease=0.022, paint=smelter_apron_p,
                       hang_from=WAIST, flare=0.12, rows=22, n=44)
    slvs = _fg_sleeves(gid_t, 'gauntlet', 0.017, _p_peat_wool('charcoal', 'copper'), ease_end=0.009)
    _pre_tuck_and_expand_armscye(apron, slvs)
    yoke = _proud_capelet(f'{gid_t}_copper_yoke', cop_p, [apron] + slvs, width=0.112, drop=0.078, clearance=0.0095)
    belt = _proud_belt(f'{gid_t}_waist', WAIST - 0.028, WAIST + 0.028, cop_p, [apron], clearance=0.0092)
    parts_t = [apron, stand_collar(gid_t, cop_p, high=0.036), yoke, belt] + slvs
    entries.append(assemble_garment(gid_t, 'West-Rift Riveted Copper Smelter Apron', 'torso', 'fellgangs', parts_t))

    # BACK: Copper-pipe & ingot tinker frame
    gid_b = f'fg_{sex}_tinker_frame'
    entries.append(assemble_garment(gid_b, 'Malachite Smelter Copper Tinker Frame', 'back', 'fellgangs',
                                    _back_tinker_frame(gid_b, cop_p, P('umber', 0.05, fabric='wood.painted'), hide_p)))

    # GLOVES: Elbow-length copper-cuffed furnace gauntlets (wrist-sealed +7mm outside tapered sleeves)
    gid_g = f'fg_{sex}_furnace_gauntlets'
    entries.append(assemble_garment(gid_g, 'Smelter Copper-Cuffed Furnace Gauntlets', 'gloves', 'fellgangs',
                                    _sealed_full_gloves(gid_g, cop_p, hide_p, f0=0.46, ease=0.018)))

    # LEGS: Charred-leather & soot-wool smelter trousers
    gid_l = f'fg_{sex}_smith_trousers'
    entries.append(assemble_garment(gid_l, 'West-Rift Soot-Wool Smelter Trousers', 'legs', 'fellgangs',
                                    list(trousers(gid_l, _p_peat_wool('charcoal', 'umber'), ease=0.011,
                                                  ease_end=0.010, cuff=core.ANKLE + 0.015, bag=0.004)),
                                    legged=True))
    return entries


def _build_traveller(sex, body_id):
    set_body(body_id)
    TOP, WAIST, KNEE = core.TOP, core.WAIST, core.KNEE
    entries = []
    vardo_p = P('crimson', 0.04, [
        B('bottom', 0.0, 0.065, 'fellgang_roadsign_plaid', 'repochre', 'teal'),
        B('top', 0.0, 0.022, 'solid', 'repochre'),
    ], [PN(0.0, 1.0, 'diamonds', 'repochre', 'crimson', 0.14)], fabric='cloth.oiled')
    teal_p = P('teal', 0.04, [B('bottom', 0.0, 0.018, 'solid', 'repochre')], fabric='cloth.oiled')

    # HEAD: Tall-crowned painted vardo trader's brimmed hat with full occipital skullcap (`f_low=-0.10`)
    gid_h = f'fg_{sex}_vardo_hat'
    parts_h = [
        _fg_skullcap_crown(f'{gid_h}_crown', teal_p, f_brow=0.60, f_low=-0.10, high=1.18, ease=0.019, bulge=0.008),
        brim(f'{gid_h}_brim', 0.61, 0.092, teal_p, ease=0.020, droop=0.012),
        head_rings(f'{gid_h}_ribbon', 0.61, 0.72, 0.021, P('crimson', 0.04, fabric='cloth.silk'), n=38, rows=4),
    ]
    entries.append(assemble_garment(gid_h, 'Winterings Vardo Painted Oilcloth Hat', 'head', 'fellgangs', parts_h,
                                    covers_hair=True, covers_face=False))

    # TORSO: Painted harlequin/scroll oilcloth longcoat (cloth-sim below waist) + proud 52-col teal waist sash
    gid_t = f'fg_{sex}_vardo_coat'
    coat = torso_tube(f'{gid_t}_coat', KNEE - 0.04, TOP + 0.008, ease=0.022, paint=vardo_p,
                      hang_from=WAIST, flare=0.14, rows=22, n=44)
    slvs = _fg_sleeves(gid_t, 'wrist', 0.017, vardo_p, ease_end=0.009)
    _pre_tuck_and_expand_armscye(coat, slvs)
    sash = _proud_belt(f'{gid_t}_sash', WAIST - 0.030, WAIST + 0.030, teal_p, [coat], clearance=0.0092)
    parts_t = [coat, stand_collar(gid_t, teal_p, high=0.038), sash]
    parts_t.extend(button_row(gid_t, TOP - 0.03, WAIST + 0.045, n_buttons=5,
                              paint=P('brass', 0.02, fabric='metal.brass'), ease=0.024))
    parts_t.extend(slvs)
    entries.append(assemble_garment(gid_t, 'Winterings Vardo Painted Oilcloth Longcoat', 'torso', 'fellgangs', parts_t))

    # BACK: Painted wooden vardo pedlar's trinket box
    gid_b = f'fg_{sex}_pedlar_box'
    entries.append(assemble_garment(gid_b, 'Winterings Vardo Painted Pedlar Box', 'back', 'fellgangs',
                                    _back_box_or_pannier(gid_b, P('teal', 0.04, [B('top', 0.0, 0.02, 'solid', 'repochre')],
                                                                  fabric='wood.painted'),
                                                         P('crimson', 0.04, fabric='wood.painted'),
                                                         leathery(P('oxblood', 0.05, fabric='leather.polished')),
                                                         dims=(0.16, 0.078, 0.17))))

    # GLOVES: Brass-ringed fingerless trader wristlets (expanded +7mm outside tapered sleeves)
    gid_g = f'fg_{sex}_fingerless_rings'
    entries.append(assemble_garment(gid_g, 'Vardo Brass-Ringed Trader Wristlets', 'gloves', 'fellgangs',
                                    _bracers(gid_g, leathery(P('oxblood', 0.05, fabric='leather.polished')),
                                             f0=0.58, f1=0.97, trim_paint=P('brass', 0.02, fabric='metal.brass'))))

    # LEGS: Checked plaid wool trousers
    gid_l = f'fg_{sex}_checked_trousers'
    entries.append(assemble_garment(gid_l, 'Winterings Checked Wool Trousers', 'legs', 'fellgangs',
                                    list(trousers(gid_l, _p_maud_plaid(), ease=0.011, ease_end=0.010,
                                                  cuff=core.ANKLE + 0.015, bag=0.004)), legged=True))

    # FEET: Brass-buttoned oxblood trader boots
    gid_f = f'fg_{sex}_button_boots'
    entries.append(assemble_garment(gid_f, 'Vardo Brass-Buttoned Oxblood Boots', 'feet', 'fellgangs',
                                    boots(gid_f, P('soot', 0.04, fabric='leather.polished'),
                                          leathery(P('oxblood', 0.05, fabric='leather.polished')),
                                          top=0.58, wraps=2, wrap_paint=P('brass', 0.02, fabric='metal.brass'))))
    return entries


def _build_barricade_picket(sex, body_id):
    set_body(body_id)
    TOP, WAIST = core.TOP, core.WAIST
    entries = []
    sign_p = _p_roadsign('repochre', 'soot')
    tyre_p = _p_tyre()
    iron_p = P('iron', 0.05, [B('bottom', 0.0, 0.018, 'solid', 'rust')], fabric='metal.iron')
    brig_p = P('repochre', 0.05, [
        B('top', 0.0, 0.22, 'solid', 'charcoal'),
        B('bottom', 0.0, 0.16, 'solid', 'charcoal'),
    ], [
        PN(0.22, 0.84, 'fellgang_roadsign_plaid', 'soot', 'repochre', 0.20),
    ], fabric='metal.iron')

    # HEAD: Cut gas-cylinder pot-helm with full occipital neck-guard (`f_low=-0.10`), hazard rim & rebar brow-bar
    gid_h = f'fg_{sex}_rebar_helm'
    a_h, b_h, up_h, bk_h, left_h = head_frame()
    fwd_h = -bk_h
    pot = _fg_skullcap_crown(f'{gid_h}_pot', iron_p, f_brow=0.60, f_low=-0.10, high=1.14, ease=0.020)
    hazard = head_rings(f'{gid_h}_hazard', 0.60, 0.69, 0.022, sign_p, n=38, rows=4)
    p_l = _host_anchor(hazard, a_h + (b_h - a_h) * 0.63 + fwd_h * 0.08 + left_h * 0.068)
    p_m = _host_anchor(hazard, a_h + (b_h - a_h) * 0.63 + fwd_h * 0.11) + fwd_h * 0.010
    p_r = _host_anchor(hazard, a_h + (b_h - a_h) * 0.63 + fwd_h * 0.08 - left_h * 0.068)
    parts_h = [pot, hazard, tube(f'{gid_h}_rebar', [p_l, p_m, p_r], 0.0080, iron_p, n=8, rigid_joint='Head')]
    entries.append(assemble_garment(gid_h, 'Barricade Cut-Cylinder Rebar Pot-Helm', 'head', 'fellgangs', parts_h,
                                    covers_hair=True, covers_face=False))

    # TORSO: Single-wall riveted highway-sign & tyre brigandine + asymmetric sheared-sign pauldron + proud baldric & belt
    gid_t = f'fg_{sex}_sign_brigandine'
    brig = torso_tube(f'{gid_t}_brigandine', TOP + 0.010, WAIST - 0.055, ease=0.023, paint=brig_p, n=44)
    slvs = _fg_sleeves(gid_t, 'wrist', 0.017, _p_peat_wool('charcoal', 'rust'), ease_end=0.009)
    _pre_tuck_and_expand_armscye(brig, slvs)
    pauld_r = _push_arm_out(pauldron(f'{gid_t}_pauld_R', R, sign_p, reach=0.36, ease=0.026), R, 0.011)
    pauld_l = _push_arm_out(pauldron(f'{gid_t}_pauld_L', L, tyre_p, reach=0.26, ease=0.024), L, 0.010)
    baldric = _proud_crossed_sash(f'{gid_t}_baldric', tyre_p, [brig] + slvs, width=0.050, clearance=0.0092)
    belt = _proud_belt(f'{gid_t}_waist', WAIST - 0.026, WAIST + 0.028, tyre_p, [brig, baldric], clearance=0.0090)
    parts_t = [brig, stand_collar(gid_t, tyre_p, high=0.036), pauld_r, pauld_l, baldric, belt] + slvs
    entries.append(assemble_garment(gid_t, 'Barricade Highway-Sign & Tyre Brigandine', 'torso', 'fellgangs', parts_t))

    # BACK: Octagonal STOP/YIELD highway-sign buckler
    gid_b = f'fg_{sex}_barricade_buckler'
    stop_p = P('repred', 0.04, [B('top', 0.0, 0.022, 'solid', 'jusschalk'),
                                B('bottom', 0.0, 0.022, 'solid', 'jusschalk')],
               [PN(0.0, 1.0, 'fellgang_roadsign_plaid', 'jusschalk', 'repred', 0.22)], fabric='metal.iron')
    entries.append(assemble_garment(gid_b, 'Barricade Octagonal Road-Sign Buckler', 'back', 'fellgangs',
                                    _back_barricade_buckler(gid_b, stop_p, iron_p, tyre_p)))

    # GLOVES: Ribbed conveyor-belt tyre-tread bracers (expanded +7mm outside tapered sleeves)
    gid_g = f'fg_{sex}_tyre_bracers'
    entries.append(assemble_garment(gid_g, 'Barricade Tyre-Tread Forearm Bracers', 'gloves', 'fellgangs',
                                    _bracers(gid_g, tyre_p, f0=0.46, f1=0.97, trim_paint=iron_p)))

    # LEGS: Charcoal trousers with riveted scrap-tin knee/shin plates
    gid_l = f'fg_{sex}_scrap_greaves_legs'
    entries.append(assemble_garment(gid_l, 'Barricade Scrap-Tin Greaved Trousers', 'legs', 'fellgangs',
                                    list(trousers(gid_l, _p_peat_wool('charcoal', 'rust'), ease=0.011,
                                                  ease_end=0.010, cuff=core.ANKLE + 0.015, bag=0.004)),
                                    legged=True))

    # FEET: Vulcanized truck-tyre tread raider boots
    gid_f = f'fg_{sex}_tyre_boots'
    entries.append(assemble_garment(gid_f, 'Fellgang Truck-Tyre Tread Boots', 'feet', 'fellgangs',
                                    boots(gid_f, P('soot', 0.05, fabric='leather.cuir_bouilli'), tyre_p,
                                          top=0.55, wraps=3, wrap_paint=iron_p)))
    return entries


def _build_wildcat_boast_hero(sex, body_id):
    """Wildcat Fellgang-Kimr Boss — builds procedural `fell_{m,f}_wildcat_mask` + single-wall boss cuirass."""
    set_body(body_id)
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    entries = []
    sign_p = _p_roadsign('repochre', 'soot')
    fur_p = _p_sloth_fur()
    tyre_p = _p_tyre()
    iron_p = P('iron', 0.05, [B('bottom', 0.0, 0.02, 'solid', 'rust')], fabric='metal.iron')
    boss_cuirass_p = P('charcoal', 0.05, [
        B('top', 0.0, 0.20, 'solid', 'soot'),
        B('bottom', 0.0, 0.22, 'fellgang_roadsign_plaid', 'rust', 'slate'),
    ], [
        PN(0.20, 0.78, 'fellgang_roadsign_plaid', 'repochre', 'charcoal', 0.16),
    ], fabric='leather.cuir_bouilli')

    # HEAD: Procedural solid closed-apex Wildcat upper-face war-helm (`fell_{m,f}_wildcat_mask`)
    entries.append(_build_wildcat_mask(sex, f'fell_{sex}_wildcat_mask'))

    # TORSO: Single-wall boss cuirass + proud 56-col sloth-pelt mantle + asymmetric fur/sign pauldrons + proud belt
    gid_t = f'fg_{sex}_wildcat_cuirass'
    cuirass = torso_tube(f'{gid_t}_cuirass', TOP + 0.010, WAIST - 0.055, ease=0.023, paint=boss_cuirass_p, n=44)
    slvs = _fg_sleeves(gid_t, 'gauntlet', 0.017, _p_peat_wool('slate', 'soot'), ease_end=0.009)
    _pre_tuck_and_expand_armscye(cuirass, slvs)
    fur_mantle = _proud_capelet(f'{gid_t}_fur_mantle', fur_p, [cuirass] + slvs, width=0.120, drop=0.082, clearance=0.0098)
    pauld_l = _push_arm_out(pauldron(f'{gid_t}_pauld_L', L, fur_p, reach=0.38, ease=0.026), L, 0.012)
    pauld_r = _push_arm_out(pauldron(f'{gid_t}_pauld_R', R, sign_p, reach=0.38, ease=0.026), R, 0.012)
    belt = _proud_belt(f'{gid_t}_waist', WAIST - 0.028, WAIST + 0.028, sign_p, [cuirass, fur_mantle], clearance=0.0092)
    cf = _host_anchor(cuirass, chest_front(CHEST - 0.035, 0.035)) + np.array([0.0, -0.005, 0.0])
    boss_sign = rosette(f'{gid_t}_boss_sign', cf, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]),
                        0.044, sign_p, n=8, thick=0.012, rigid_joint='Spine2')
    boss_sign.no_conform = True
    parts_t = [cuirass, stand_collar(gid_t, tyre_p, high=0.038), fur_mantle, pauld_l, pauld_r, belt, boss_sign] + slvs
    entries.append(assemble_garment(gid_t, 'Wildcat Sloth-Pelt & Road-Sign Boss Cuirass', 'torso', 'fellgangs', parts_t))

    # BACK: Spiked rebar & megafauna-horn boast-trophy rack
    gid_b = f'fg_{sex}_wildcat_trophy_rack'
    entries.append(assemble_garment(gid_b, 'Wildcat Rebar & Megafauna-Horn Trophy Rack', 'back', 'fellgangs',
                                    _back_wildcat_trophy_rack(gid_b, iron_p,
                                                              P('ivory', 0.04, fabric='armor.osteoderm.scute'),
                                                              sign_p, tyre_p)))

    # GLOVES: Riveted steel & rebar-spiked boss gauntlets (wrist-sealed +7mm outside tapered sleeves)
    gid_g = f'fg_{sex}_spiked_vambraces'
    entries.append(assemble_garment(gid_g, 'Wildcat Riveted Boss Gauntlets', 'gloves', 'fellgangs',
                                    _sealed_full_gloves(gid_g, sign_p, tyre_p, f0=0.48, ease=0.018)))

    # LEGS: Roadsign-plaid & scrap-tin tasset breeches
    gid_l = f'fg_{sex}_wildcat_kilt_tassets'
    entries.append(assemble_garment(gid_l, 'Wildcat Roadsign-Plaid Boss Breeches', 'legs', 'fellgangs',
                                    list(trousers(gid_l, _p_maud_plaid(), ease=0.011, ease_end=0.010,
                                                  cuff=core.ANKLE + 0.015, bag=0.004)), legged=True))
    return entries


def _build_kradz_caver(sex, body_id):
    set_body(body_id)
    TOP, WAIST = core.TOP, core.WAIST
    entries = []
    bat_p = leathery(P('taupe', 0.06, [B('bottom', 0.0, 0.018, 'solid', 'charcoal')], fabric='leather.buckskin'))
    chitin_p = _p_chitin()
    bone_p = P('ivory', 0.04, fabric='armor.osteoderm.scute')
    glow_p = P('cybercyan', 0.02, [B('top', 0.0, 0.02, 'solid', 'mint')], fabric='beads.glass')
    kradz_jerkin_p = leathery(P('taupe', 0.05, [
        B('top', 0.0, 0.24, 'solid', 'charcoal'),
        B('top', 0.24, 0.66, 'solid', 'bone'),
        B('bottom', 0.0, 0.14, 'solid', 'charcoal'),
    ], fabric='leather.buckskin'))

    # HEAD: Pale bat-leather karst coif with full occipital skullcap (`f_low=-0.10`) & twin cave-predator jawbones
    gid_h = f'fg_{sex}_kradz_jaw_coif'
    a_h, b_h, up_h, bk_h, left_h = head_frame()
    fwd_h = -bk_h
    rgt_h = -left_h
    cap = _fg_skullcap_crown(f'{gid_h}_coif', bat_p, f_brow=0.60, f_low=-0.10, high=1.13, ease=0.019)
    parts_h = [cap]
    for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
        p0 = _host_anchor(cap, a_h + (b_h - a_h) * 0.78 + fwd_h * 0.045 + rgt_h * (sgn * 0.072))
        p1 = p0 + fwd_h * 0.022 + rgt_h * (sgn * 0.018) + up_h * 0.048
        p2 = p1 - fwd_h * 0.014 - rgt_h * (sgn * 0.026) + up_h * 0.042
        parts_h.append(horn(f'{gid_h}_jaw_{tag}', [p0, p1, p2], 0.016, 0.005, bone_p, n=8, rows=6, rigid_joint='Head'))
    entries.append(assemble_garment(gid_h, 'Kradz Bat-Leather & Jawbone Karst Coif', 'head', 'fellgangs', parts_h,
                                    covers_hair=True, covers_face=False))

    # TORSO: Single-wall Kradz caver jerkin + proud 64-col cave-chitin crossed climbing harness + proud bone belt
    gid_t = f'fg_{sex}_kradz_chitin_harness'
    jerkin = torso_tube(f'{gid_t}_jerkin', TOP + 0.010, WAIST - 0.055, ease=0.022, paint=kradz_jerkin_p, n=44)
    slvs = _fg_sleeves(gid_t, 'elbow', 0.017, bat_p, ease_end=0.014, rows=9, n=22)
    _pre_tuck_and_expand_armscye(jerkin, slvs)
    harness = _proud_crossed_sash(f'{gid_t}_chitin_harness', chitin_p, [jerkin] + slvs, width=0.056, clearance=0.0095)
    belt = _proud_belt(f'{gid_t}_waist', WAIST - 0.026, WAIST + 0.028, bone_p, [jerkin, harness], clearance=0.0090)
    parts_t = [jerkin, stand_collar(gid_t, bat_p, high=0.032), harness, belt] + slvs
    entries.append(assemble_garment(gid_t, 'Kradz Cave-Chitin & Fungus-Leather Harness', 'torso', 'fellgangs', parts_t))

    # BACK: Curved cave-predator ribcage basket holding luminous glow-fungus
    gid_b = f'fg_{sex}_kradz_bone_cage'
    entries.append(assemble_garment(gid_b, 'Kradz Glow-Fungus Rib Lantern Cage', 'back', 'fellgangs',
                                    _back_kradz_bone_cage(gid_b, bone_p, glow_p, bat_p)))

    # GLOVES: Bone-clawed karst climbing wraps
    gid_g = f'fg_{sex}_kradz_claw_wraps'
    entries.append(assemble_garment(gid_g, 'Kradz Bone-Splint Karst Climbing Wraps', 'gloves', 'fellgangs',
                                    _bracers(gid_g, bat_p, f0=0.48, f1=0.96, ease=0.018, trim_paint=bone_p)))

    # LEGS: Fungus-leather & chitin-plated karst climbing trousers
    gid_l = f'fg_{sex}_kradz_loin_kneepads'
    entries.append(assemble_garment(gid_l, 'Kradz Fungus-Leather Karst Trousers', 'legs', 'fellgangs',
                                    list(trousers(gid_l, bat_p, ease=0.011, ease_end=0.010,
                                                  cuff=core.ANKLE + 0.015, bag=0.004)), legged=True))

    # FEET: Open bare-toe karst climbing sandals
    gid_f = f'fg_{sex}_kradz_heel_straps'
    entries.append(assemble_garment(gid_f, 'Kradz Bare-Toe Karst Climbing Sandals', 'feet', 'fellgangs',
                                    sandal(gid_f, P('charcoal', 0.05, fabric='leather.buckskin'),
                                           bat_p, guard=True, laces=2)))
    return entries


# ===========================================================================================================
# OUTFIT MATRIX, PEOPLES ENTRY & MODULE ENTRYPOINT
# ===========================================================================================================
def _outfits_for_sex(sex):
    return {
        'blakhed_stairman': {
            'head': f'fg_{sex}_flatcap',
            'torso': f'fg_{sex}_porter_jerkin',
            'back': f'fg_{sex}_gorge_kreel',
            'gloves': f'fg_{sex}_hemp_grips',
            'legs': f'fg_{sex}_cord_breeches',
            'feet': f'fg_{sex}_clog_boots',
        },
        'fowler_icecutter': {
            'head': f'fg_{sex}_tarred_souwester',
            'torso': f'fg_{sex}_fowler_smock',
            'back': f'fg_{sex}_ice_hook_coil',
            'gloves': f'fg_{sex}_tallow_mitts',
            'legs': f'fg_{sex}_oiled_overtrousers',
            'feet': f'fg_{sex}_crampon_boots',
        },
        'drover_slate': {
            'head': f'fg_{sex}_drover_brim',
            'torso': f'fg_{sex}_drover_plaid',
            'back': f'fg_{sex}_salt_pannier',
            'gloves': f'fg_{sex}_cuff_gloves',
            'legs': f'fg_{sex}_gaiter_trousers',
            'feet': f'fg_{sex}_hobnail_boots',
        },
        'coppersmith': {
            'head': f'fg_{sex}_smelter_hood',
            'torso': f'fg_{sex}_smith_apron',
            'back': f'fg_{sex}_tinker_frame',
            'gloves': f'fg_{sex}_furnace_gauntlets',
            'legs': f'fg_{sex}_smith_trousers',
            'feet': f'fg_{sex}_clog_boots',
        },
        'traveller': {
            'head': f'fg_{sex}_vardo_hat',
            'torso': f'fg_{sex}_vardo_coat',
            'back': f'fg_{sex}_pedlar_box',
            'gloves': f'fg_{sex}_fingerless_rings',
            'legs': f'fg_{sex}_checked_trousers',
            'feet': f'fg_{sex}_button_boots',
        },
        'barricade_picket': {
            'head': f'fg_{sex}_rebar_helm',
            'torso': f'fg_{sex}_sign_brigandine',
            'back': f'fg_{sex}_barricade_buckler',
            'gloves': f'fg_{sex}_tyre_bracers',
            'legs': f'fg_{sex}_scrap_greaves_legs',
            'feet': f'fg_{sex}_tyre_boots',
        },
        'wildcat_boast_hero': {
            'head': f'fell_{sex}_wildcat_mask',
            'torso': f'fg_{sex}_wildcat_cuirass',
            'back': f'fg_{sex}_wildcat_trophy_rack',
            'gloves': f'fg_{sex}_spiked_vambraces',
            'legs': f'fg_{sex}_wildcat_kilt_tassets',
            'feet': f'fg_{sex}_tyre_boots',
        },
        'kradz_caver': {
            'head': f'fg_{sex}_kradz_jaw_coif',
            'torso': f'fg_{sex}_kradz_chitin_harness',
            'back': f'fg_{sex}_kradz_bone_cage',
            'gloves': f'fg_{sex}_kradz_claw_wraps',
            'legs': f'fg_{sex}_kradz_loin_kneepads',
            'feet': f'fg_{sex}_kradz_heel_straps',
        },
    }


def build_fellgangs_peoples_entry():
    return {
        'id': 'fellgangs',
        'name': 'Fellgangs (West Rift & Blakhed)',
        'note': (
            'Daylight surface pit-clans of Blakhed, Chimes Gorge, West Rift Rim, Winterings Vardo Travellers, '
            'Wildcat, and deep-karst Kradz: sheared Ancient highway-sign pauldrons & bucklers, conveyor-belt '
            'tyre brigandines, greased slate-wool maud plaids, A-frame gorge kreels, painted vardo oilcloth coats, '
            'and pale cave-chitin karst harnesses.'
        ),
        'ancestry': {'african': [0.05, 0.15], 'asian': [0.10, 0.25], 'caucasian': [0.60, 0.80]},
        'skin': ['#e2c3ad', '#cfa990', '#b88e72', '#9b7459'],
        'hair': ['#1a1512', '#382418', '#5e341e', '#785a3a', '#4a4540'],
        'eyes': ['#3b4a56', '#4a5a3a', '#523822', '#2c343c'],
        'grey': 0.40,
        'beard': 0.65,
        'styles': {
            'male': ['short02', 'Short_Hair_B', 'ponytail01', 'long01', 'braid01'],
            'female': ['long01', 'braid01', 'fhair01', 'elvs_double_mh_braid', 'fourstrandbraid'],
        },
        'tiers': FELLGANGS_TIER_SHARES,
        'tier_labels': FELLGANGS_TIER_LABELS,
        'outfits': {
            'male': _outfits_for_sex('m'),
            'female': _outfits_for_sex('f'),
        },
    }


def build_fellgangs_kit():
    """Compile all 8 Fellgangs tiers across `mpfb_male` and `mpfb_female`."""
    entries = []
    builders = (
        _build_blakhed_stairman,
        _build_fowler_icecutter,
        _build_drover_slate,
        _build_coppersmith,
        _build_traveller,
        _build_barricade_picket,
        _build_wildcat_boast_hero,
        _build_kradz_caver,
    )
    for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
        for fn in builders:
            entries.extend(fn(sex, body_id))
    return entries


def main():
    t0 = time.perf_counter()
    kit_entries = build_fellgangs_kit()
    peoples_entry = build_fellgangs_peoples_entry()
    manifest_path = CULTURES_DIR / 'fellgangs_manifest.json'
    manifest_path.write_text(json.dumps({
        'culture': 'fellgangs',
        'kit_entries': kit_entries,
        'peoples_entry': peoples_entry,
    }, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = sum(1 for e in kit_entries if e['_body'] == 'mpfb_male')
    n_f = sum(1 for e in kit_entries if e['_body'] == 'mpfb_female')
    print(f'Successfully built {len(kit_entries)} Fellgangs pieces ({n_m} male, {n_f} female) across 8 tiers in {dt:.2f}s.')


if __name__ == '__main__':
    main()
