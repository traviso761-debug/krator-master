"""Shared procedural motifs and Bedouin × Chiricahua/Mescalero Apache 3D garment primitives for `dasri`.

Provides:
- `dasri_motif_scope()`: Clean context manager wrapping `paint.motif` with 6 custom Dasri syncretic
  textile/leather/metalwork motifs (restoring `paint.motif` on exit with zero permanent mutation).
- Layer-safe geometry helpers (`_pre_expand_trunk_for_sleeves`, `dasri_sleeves`, `dasri_occipital_dome`,
  `dasri_proud_collar_yoke`, `dasri_proud_crossed_sash`, `dasri_proud_belt`, `dasri_proud_apron`,
  `dasri_proud_chest_chain`, `dorsal_pad`, `mark_rigid_dorsal`, `dasri_proud_back_cape`,
  `dasri_proud_short_mantle`, `snap_on_part`, `dasri_assemble`).
- Cultural sub-assemblies (`ndee_boots`, `jambiya_daggers`, `hirz_amulet_box`, `apache_war_headband`,
  `keffiyeh_iqal_head`, `apache_warshirt_yoke`, `breechclout_sirwal`, `dasri_bracers`).
"""
from contextlib import contextmanager
import math
import numpy as np
from scipy.spatial import cKDTree

from .. import core
from .. import paint as paint_mod
from ..core import (
    Part, J, L, R, FRONT, spine_at, first_hit, head_frame,
    surface_out, chest_front, assemble_garment,
)
from ..paint import P, B, PN, C, COTTON, WOOL, leathery, sample_cultural_tex
from ..types.torso import torso_tube, collar_disc, cape, tabard, band, pauldron
from ..types.limbs import limb_tube, sleeve, trousers, full_gloves
from ..types.footwear import _foot_skin_slice, _leg_skin_ring, _strip_top_bands
from ..types.headgear import hood, crown_band, sculpted_faceplate, horn
from ..types.accoutrements import blob, tube, rosette


BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

DASRI_CUSTOM_MOTIFS = {
    'sadu_apache_chevron',
    'juss_qamariya',
    'buckskin_concho',
    'hirz_filigree',
    'horned_sun_shield',
    'dasri_horns_blazon',
}


def _dasri_custom_motif(style, w, h, fg, bg, aspect=1.0):
    img = np.empty((max(h, 1), max(w, 1), 3), dtype=np.float64)
    img[:] = bg
    yy, xx = np.mgrid[0:max(h, 1), 0:max(w, 1)]
    u = (xx + 0.5) / max(w, 1)
    v = (yy + 0.5) / max(h, 1)

    if style == 'sadu_apache_chevron':
        img[:] = C['goatblack']
        band_r = (v * 5.0) % 1.0
        band_id = (np.floor(v * 5.0).astype(int)) % 5
        img[band_id == 0] = C['dragoncrimson']
        img[band_id == 1] = C['goatblack']
        img[band_id == 2] = C['ebadindigo']
        img[band_id == 3] = C['jusschalk']
        img[band_id == 4] = C['rabbitgold']
        rail = (band_r < 0.08) | (band_r > 0.92)
        img[rail] = C['jusschalk']
        nx = max(2.0, round(3.5 * max(aspect, 0.4)))
        su = ((u * nx) % 1.0 - 0.5) * 2.0
        sv = (band_r - 0.5) * 2.0
        step_d = np.floor(np.abs(su) * 5.0) / 5.0 + np.floor(np.abs(sv) * 4.0) / 4.0
        in_diam = (step_d >= 0.45) & (step_d <= 0.85)
        core_diam = step_d < 0.30
        img[in_diam & (band_id != 3)] = C['jusschalk']
        img[in_diam & (band_id == 3)] = C['dragoncrimson']
        img[core_diam] = fg
        tri_u = ((u * nx * 3.0) % 1.0) - 0.5
        bead_tri = ((band_r > 0.08) & (band_r < 0.24) & (np.abs(tri_u) < (0.24 - band_r) * 1.8))
        img[bead_tri] = C['oasisturq']
        sadu_tex = sample_cultural_tex('tex.dasri_sadu_desert_horn', max(w, 1), max(h, 1), fg, bg, pal_blend=0.20)
        img = 0.44 * img + 0.56 * sadu_tex

    elif style == 'juss_qamariya':
        img[:] = bg
        nx = max(2.0, round(2.8 * max(aspect, 0.4)))
        ny = max(2.0, round(2.8 / max(aspect, 0.4)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = ((v * ny) % 1.0 - 0.5) * 2.0
        cell_idx = (np.floor(u * nx).astype(int) + np.floor(v * ny).astype(int)) % 3
        d_lat = np.abs(gu) + np.abs(gv)
        r = np.hypot(gu, gv)
        th = np.arctan2(gv, gu)
        in_win = r < 0.68
        petal_col = np.where(cell_idx == 0, 0, np.where(cell_idx == 1, 1, 2))
        sec = (np.floor((th + math.pi) / (math.pi / 4.0)).astype(int)) % 3
        m_crim = in_win & (((petal_col + sec) % 3) == 0)
        m_emer = in_win & (((petal_col + sec) % 3) == 1)
        m_gold = in_win & (((petal_col + sec) % 3) == 2)
        img[m_crim] = C['dragoncrimson']
        img[m_emer] = C['emerald']
        img[m_gold] = C['rabbitgold']
        petal_rib = in_win & ((np.abs(np.sin(3.0 * th)) < 0.14) | (np.abs(r - 0.42) < 0.065) | (np.abs(r - 0.68) < 0.075))
        lattice = (np.abs(d_lat - 1.02) < 0.09) | (np.abs(gu) > 0.88) | (np.abs(gv) > 0.88)
        chev = np.abs(gv - (0.72 - 0.45 * np.abs(gu))) < 0.07
        img[petal_rib | lattice | (chev & ~in_win)] = C['jusschalk']
        img[r < 0.14] = fg
        juss_tex = sample_cultural_tex('tex.dasri_juss_qamariya', max(w, 1), max(h, 1), fg, bg, pal_blend=0.18)
        img = 0.42 * img + 0.58 * juss_tex

    elif style == 'buckskin_concho':
        img[:] = C['smokebuck']
        nx = max(2.0, round(4.2 * max(aspect, 0.4)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v - 0.46) * 2.4
        r = np.hypot(gu, gv)
        th = np.arctan2(gv, gu)
        scallop_r = 0.56 + 0.06 * np.cos(12.0 * th)
        in_concho = r < scallop_r
        inner_groove = (r > 0.34) & (r < 0.41)
        cabochon = r < 0.22
        img[in_concho] = C['silver']
        img[inner_groove] = C['charcoal']
        img[cabochon] = C['oasisturq']
        zig_top = np.abs((v - 0.13) * 14.0 - np.abs(((u * nx * 2.0) % 2.0) - 1.0) * 0.7) < 0.18
        zig_bot = np.abs((v - 0.78) * 14.0 - np.abs(((u * nx * 2.0) % 2.0) - 1.0) * 0.7) < 0.18
        img[zig_top | zig_bot] = C['jusschalk']
        stud = (np.hypot(((u * nx * 2.0) % 1.0) - 0.5, (v - 0.46) * 4.0) < 0.12) & (~in_concho)
        img[stud] = C['brass']
        fringe_slit = (v > 0.84) & (((u * nx * 6.0) % 1.0) < 0.28)
        img[fringe_slit] = C['umber']

    elif style == 'hirz_filigree':
        img[:] = C['silver']
        nx = max(2.0, round(3.2 * max(aspect, 0.4)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v - 0.5) * 2.0
        niello = (np.abs(gv) > 0.74) & (np.abs(gv) < 0.86)
        img[niello] = C['goatblack']
        step_top = (gv < -0.52) & (gv > -0.74) & (((np.floor(u * nx * 6.0)) % 2) == 0)
        img[step_top] = C['goatblack']
        cart = (np.abs(gu) < 0.68) & (np.abs(gv) < 0.44)
        cart_rim = (np.abs(gu) < 0.76) & (np.abs(gv) < 0.52) & (~cart)
        img[cart_rim] = C['goatblack']
        arabesque = cart & ((np.abs(np.sin(gu * 6.0) * 0.25 - gv) < 0.08) | (np.abs(np.cos(gu * 5.0) * 0.22 + gv) < 0.07))
        img[arabesque] = C['charcoal']
        cell_i = (np.floor(u * nx).astype(int)) % 2
        gem = np.hypot(gu * 1.2, gv * 1.6) < 0.24
        img[gem & (cell_i == 0)] = C['oasisturq']
        img[gem & (cell_i == 1)] = C['dragoncrimson']

    elif style == 'horned_sun_shield':
        dx, dy = (u - 0.5) * 2.0, (v - 0.5) * 2.0
        r = np.hypot(dx, dy)
        th = np.arctan2(dy, dx)
        img[:] = bg
        in_hoop = r < 0.88
        q_top = in_hoop & (dy < 0) & (np.abs(dx) <= np.abs(dy))
        q_bot = in_hoop & (dy >= 0) & (np.abs(dx) <= np.abs(dy))
        q_lft = in_hoop & (dx < 0) & (np.abs(dx) > np.abs(dy))
        q_rgt = in_hoop & (dx >= 0) & (np.abs(dx) > np.abs(dy))
        img[q_top] = C['goatblack']
        img[q_bot] = C['rabbitgold']
        img[q_lft] = C['dragoncrimson']
        img[q_rgt] = C['jusschalk']
        img[(r >= 0.82) & (r < 0.90)] = C['oasisturq']
        img[(r >= 0.90) & (r < 0.96)] = C['goatblack']
        diag1 = np.abs((dx + dy) * 0.707 + 0.06 * np.sin((dx - dy) * 14.0)) < 0.055
        diag2 = np.abs((dx - dy) * 0.707 + 0.06 * np.sin((dx + dy) * 14.0)) < 0.055
        img[in_hoop & (diag1 | diag2)] = C['oasisturq']
        sun_rays = (r < 0.42) & (r > 0.24) & (((th / (2 * math.pi) * 16.0) % 1.0) < 0.48)
        img[sun_rays] = C['rabbitgold']
        img[r < 0.25] = C['dragoncrimson']
        img[r < 0.14] = C['oasisturq']
        horn_arc = (dy < 0.05) & (np.abs(np.hypot(np.abs(dx) - 0.26, dy + 0.26) - 0.28) < 0.065) & (np.abs(dx) > 0.06)
        img[horn_arc] = fg

    elif style == 'dasri_horns_blazon':
        dx, dy = (u - 0.5) * 2.0, (v - 0.5) * 2.0
        ax = np.abs(dx)
        img[:] = bg
        step_h = 0.42 + 0.14 * np.floor((1.0 - np.minimum(ax, 0.85)) * 4.0)
        parapet = (dy > step_h) & (dy < 0.86) & (ax < 0.82)
        img[parapet] = C['jusschalk']
        h_rad = np.hypot(ax - 0.28, dy - 0.02)
        in_horn = (h_rad > 0.30) & (h_rad < 0.44) & (dy < 0.36) & (~((ax < 0.16) & (dy < -0.26)))
        ridges = ((np.arctan2(dy - 0.02, ax - 0.28) * 14.0) % 1.0) < 0.25
        img[in_horn] = fg
        img[in_horn & ridges] = C['nahhascopper']
        r_st = np.hypot(dx, dy + 0.06)
        sq1 = (ax < 0.16) & (np.abs(dy + 0.06) < 0.16)
        sq2 = (np.abs(dx + (dy + 0.06)) < 0.22) & (np.abs(dx - (dy + 0.06)) < 0.22)
        img[sq1 | sq2] = C['oasisturq']
        img[r_st < 0.08] = C['rabbitgold']
        border = (ax > 0.88) | (np.abs(dy) > 0.88)
        img[border] = fg

    return np.clip(img, 0.0, 1.0)


@contextmanager
def dasri_motif_scope():
    """Temporarily extend `paint.motif` with Dasri syncretic motifs during compilation."""
    orig_motif = paint_mod.motif

    def _wrapped_motif(style, w, h, fg, bg, aspect=1.0):
        base = style.split(':')[0] if isinstance(style, str) else ''
        if style in DASRI_CUSTOM_MOTIFS or base in DASRI_CUSTOM_MOTIFS:
            return _dasri_custom_motif(base or style, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped_motif
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# LAYER-SAFE GEOMETRY & CONFORM HELPERS (ZERO BLEED, ZERO BALD OCCIPUTS, ZERO SUNKEN PACKS, ZERO SLEEVE SHRED)
# ===========================================================================================================

def dasri_assemble(gid, label, slot, culture, parts, covers_hair=False, covers_face=False,
                   open_torso=False, legged=False, bare_fingers=False):
    """Assemble piece and preserve `_body`, `made_by`, `covers_face`, and `open_torso` metadata."""
    ent = assemble_garment(
        gid, label, slot, culture, parts,
        covers_hair=covers_hair, covers_face=covers_face,
        open_torso=open_torso, legged=legged,
    )
    if bare_fingers and slot == 'gloves':
        ent.pop('hide_parts', None)
    ent['_body'] = core.BODY_ID
    ent['made_by'] = 'garments'
    if covers_face:
        ent['covers_face'] = True
    if open_torso:
        ent['open_torso'] = True
    return ent


def _dense_surface_pts(host_parts):
    """Build dense subdivided vertex + edge + interior sample cloud across host `Part` grids."""
    if host_parts is None:
        return None
    if not isinstance(host_parts, (list, tuple)):
        host_parts = [host_parts]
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


def snap_on_part(host_part, target_pt, out_push=0.004):
    """Snap a 3D point onto the dense surface of `host_part` (or list of parts) plus outward push."""
    pts = _dense_surface_pts(host_part)
    if pts is None or not len(pts):
        if isinstance(host_part, (list, tuple)):
            pts = np.vstack([hp.P.reshape(-1, 3) for hp in host_part if hp is not None and getattr(hp, 'P', None) is not None])
        else:
            pts = host_part.P.reshape(-1, 3)
    idx = int(np.argmin(np.linalg.norm(pts - np.asarray(target_pt, float), axis=1)))
    p = pts[idx].copy()
    c_ax = spine_at(min(max(float(p[2]), 0.50), core.TOP)) if p[2] < core.NECK[2] + 0.04 else J('Head')
    d_out = np.array([p[0] - c_ax[0], p[1] - c_ax[1], 0.0], dtype=np.float64)
    nrm = float(np.linalg.norm(d_out))
    if nrm > 1e-6:
        d_out /= nrm
    else:
        d_out = np.array([0.0, -1.0, 0.0])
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
                        if r_m_cur < r_s_cur + 0.0128 and r_m_cur > 1e-6:
                            scale_m = (r_s_cur + 0.0128) / r_m_cur
                            trunk_pt.P[r_m_i, c_m_i, 0] = c2[0] + dx_m * scale_m
                            trunk_pt.P[r_m_i, c_m_i, 1] = c2[1] + dy_m * scale_m
                        if abs(dy_m) < 0.078 and float(mp_pt[2]) < float(sp_v[2]) + 0.0088:
                            trunk_pt.P[r_m_i, c_m_i, 2] = float(sp_v[2]) + 0.0088


def dasri_sleeves(gid, end, ease, paint, ease_end=0.0088, rows=12, n=24, rmax=0.135):
    """Tapered sleeves (`ease=0.017 -> ease_end=0.0088`) with deep shoulder tuck (`start_back=0.055`)
    so forearm cuffs, bracers, wraps, and gauntlets clear them with `SLEEVE_IN_GLOVE == 0 px`."""
    out = []
    for side in (L, R):
        a, e, h = J(side + 'Arm'), J(side + 'ForeArm'), J(side + 'Hand')
        if end == 'elbow':
            path = [a, a + (e - a) * 0.85]
            ee = min(max(float(ease_end), 0.0105), 0.0125)
        elif end == 'cap':
            path = [a, a + (e - a) * 0.34]
            ee = max(float(ease_end), 0.014)
        elif end == 'wrist':
            path = [a, e, e + (h - e) * 0.84]
            ee = min(float(ease_end), 0.0092)
        else:
            path = [a, a + (e - a) * float(end)]
            ee = min(max(float(ease_end), 0.0105), 0.0125)
        out.append(limb_tube(
            f'{gid}_sleeve_{side[0]}', None, None, float(ease), paint,
            n=n, rows=rows, ease_end=ee, start_back=0.055,
            path=path, bvh=core.BVH_A, rmax=rmax, role='sleeve', side=side[0],
        ))
    return out


def dasri_occipital_dome(name, paint, f_brow=0.62, f_low=-0.08, high=1.13, ease=0.0185, rows=15, n=38, bulge=0.0):
    """Open-brow cranial cap/helm/turban-liner sweeping smoothly down the rear occiput & nape (`f_low = -0.08`)
    while arching cleanly to `f_brow >= 0.62` across the front brow so eyes stay 100% clear (`Gate 2E`) and
    rear skulls never show bald skin (`REAR_SCALP_BALD == 0 px`, `HAIR_IN_CROWN == 0 px`)."""
    a, b, up, bk, left = head_frame()
    H = float(np.linalg.norm(b - a))
    high_use = max(float(high), 1.06)
    ease_use = float(ease)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]

    f_rim = np.full(n, float(f_low), dtype=np.float64)
    half_span = 0.55 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = float(f_low) + (float(f_brow) - float(f_low)) * (w ** 0.78)

    c_eq = a + (b - a) * 0.58
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        h_eq = first_hit(c_eq, d)
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.096) + ease_use
    r_eq = np.array([np.mean([r_eq[(j + dj) % n] for dj in (-2, -1, 0, 1, 2)]) for j in range(n)])

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u_from_bot = 1.0 - (i / float(max(rows - 1, 1)))
        crown_swell = float(bulge) * (math.sin(math.pi * min(1.0, max(0.0, (u_from_bot - 0.16) / 0.74))) ** 0.85)
        for j, d in enumerate(ds):
            f_ij = float(f_rim[j]) + (high_use - float(f_rim[j])) * u_from_bot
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
    apex = b + up * max(0.024, (high_use - 1.0) * H + ease_use * 0.5)
    Q[0] = apex + (Q[0] - apex) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def dasri_safe_hood(name, paint, ease=0.015, ease_low=0.017, open_front=0.86, low=-0.12, rows=12, n=36, peak=0.016):
    """Draped Bedouin hood/shayla/cowl paired with an occipital liner so rear scalps never show skin
    AND lateral shoulder edges never dip inside `torso` shoulder seams (`Gate 5E` == 0.0 mm)."""
    h_pt = hood(name, paint, ease=ease, ease_low=ease_low, open_front=open_front,
                low=max(float(low), -0.14), rows=rows, n=n, peak=peak, high=1.02)
    # Clamp lateral overhang `|x| > 0.148` softly inward/upward so rigid Head-jointed hoods never clip torso shoulders
    z_arm_sh = float(J('LeftArm')[2]) + 0.082
    for ri in range(h_pt.P.shape[0]):
        for cj in range(h_pt.P.shape[1]):
            px, py, pz = float(h_pt.P[ri, cj, 0]), float(h_pt.P[ri, cj, 1]), float(h_pt.P[ri, cj, 2])
            if abs(px) > 0.148:
                h_pt.P[ri, cj, 0] = math.copysign(0.148, px)
            if abs(float(h_pt.P[ri, cj, 0])) >= 0.125 and pz < z_arm_sh:
                h_pt.P[ri, cj, 2] = z_arm_sh
    return h_pt


def dasri_proud_collar_yoke(name, width, paint, host_parts, drop=0.095, v_point=0.0, clearance=0.0098):
    """52-col proud Apache/Bedouin pectoral yoke or shawl (`468 < 510` verts) clamped medial to acromion
    and conformed `+9.8 mm` proud of `host_parts` with `role='band'` + `no_conform=True`."""
    sh = collar_disc(name, min(float(width), 0.122), paint, drop=min(float(drop), 0.105),
                     rows=9, n=52, scallop=0.0, ease=0.022)
    sh.P[0, :, 2] += 0.006
    sh.P[1, :, 2] += 0.003
    R_s, C_s = sh.P.shape[:2]
    if v_point > 0.0:
        angs = np.linspace(0.0, 2.0 * math.pi, C_s, endpoint=False)
        front_v = np.power(np.clip(-np.cos(angs), 0.0, 1.0), 3.0)
        for r_i in range(1, R_s):
            s_u = r_i / float(R_s - 1)
            sh.P[r_i, :, 2] -= float(v_point) * (s_u ** 1.2) * front_v

    x_acromion = abs(float(J('LeftArm')[0])) - 0.006
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.092 + (x_acromion - 0.092) * (u_r ** 0.75)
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

    surf = _dense_surface_pts(host_parts)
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


def dasri_proud_crossed_sash(name, paint, host_parts, width=0.050, clearance=0.0102):
    """64-col, 7-row diagonal sash/baldric seated `+10.2 mm` proud of `host_parts` (`role='band'`, `no_conform=True`)."""
    s = band(name, core.WAIST - 0.022, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    surf = _dense_surface_pts(host_parts)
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
                    d_nn, i_nn = tree.query(s.P[r_i, c_i], k=min(36, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.048]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.34)
                        if ok.any():
                            proj = min(float((nb_v[ok] @ u_out).max()), L_out + 0.016)
                            s.P[r_i, c_i] = c_ref + u_out * max(L_out, proj + clr)
                px2, py2, pz2 = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                if pz2 < core.SHOULDER - 0.055:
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


def dasri_proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0094):
    """52-col, 7-row waist belt/cummerbund seated `+9.4 mm` proud of `host_parts` (`role='band'`, `no_conform=True`)."""
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
    b_pt = torso_tube(name, z0, z1, 0.034, paint, n=52, rows=7, hull_from=z0, role='band')
    surf = _dense_surface_pts(host_parts)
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


def _proud_closed_front_panel(name, z_top, z_bot, ang_half_w, paint, host_parts, clearance=0.0110, n_rows=14, n_half=10):
    """Radially conformed closed 3D front apron/bib/stole panel (`role='band'`, `no_conform=True`, `< 18 mm` hover)."""
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.045]
    an_ctr = math.pi
    u_angs = np.linspace(-ang_half_w, ang_half_w, n_half)
    Q = np.zeros((n_rows, 2 * n_half, 3), dtype=np.float64)
    for ri in range(n_rows):
        v = ri / float(max(n_rows - 1, 1))
        pz = float(z_top) * (1.0 - v) + float(z_bot) * v
        c2 = spine_at(min(pz, core.TOP))[:2]
        w_scale = 0.94 + 0.10 * v
        z_m = np.abs(surf[:, 2] - pz) <= 0.026 if (surf is not None and len(surf)) else None
        tv = surf[z_m] if (z_m is not None and z_m.any()) else surf
        tv_d = (tv[:, :2] - c2[None, :]) if (tv is not None and len(tv)) else None
        tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1]) if tv_d is not None else None

        r_surf_cols = []
        dirs_cols = []
        for ua in u_angs:
            ang = an_ctr + ua * w_scale
            u_dir = np.array([math.sin(ang), math.cos(ang)], dtype=np.float64)
            r_base = 0.145
            if tv_d is not None and len(tv_d):
                sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.26)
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
            Q[ri, jc] = [c2[0] + u_dir[0] * (r_mid + thk), c2[1] + u_dir[1] * (r_mid + thk), pz]
            back_idx = 2 * n_half - 1 - jc
            Q[ri, back_idx] = [c2[0] + u_dir[0] * (r_mid - thk), c2[1] + u_dir[1] * (r_mid - thk), pz]

    pt = Part(name, Q, True, ['body'] * n_rows, paint, role='band')
    pt.no_conform = True
    return pt


def dasri_proud_apron(gid, apron_paint, host_parts, z_bib_top, z_skirt_bot, clearance=0.0110):
    """Two-piece cinch-waisted scorch-buckskin apron (`apron_bib` above waist + `sash_tail` skirt apron below waist).
    Because `sash_tail` sits below `Spine1 + 0.04`, `core.py` transfers exact cloth-chain weights from the tunic skirt
    so the apron moves in 100% LBS + cloth lockstep with `SASH_BLEED == 0 px`!"""
    bib = _proud_closed_front_panel(
        f'{gid}_apron_bib', z_bib_top, core.WAIST - 0.010, 0.36,
        apron_paint, host_parts, clearance=clearance, n_rows=9, n_half=9,
    )
    sk_apron = _proud_closed_front_panel(
        f'{gid}_sash_tail', core.WAIST + 0.002, z_skirt_bot, 0.40,
        apron_paint, host_parts, clearance=clearance + 0.0005, n_rows=15, n_half=10,
    )
    return [bib, sk_apron]


def dasri_proud_pauldrons(gid, paint, host_parts, reach=0.33, clearance=0.0085):
    """Conformed left/right shoulder pauldrons seated `+8.5 mm` proud of `host_parts` (`no_conform=True`)."""
    surf = _dense_surface_pts(host_parts)
    out = []
    for side in (L, R):
        pl = pauldron(f'{gid}_pauldron_{side[0]}', side, paint, reach=reach, ease=0.025, flare_end=0.96)
        if surf is not None and len(surf) >= 16:
            tree = cKDTree(surf)
            R_p, C_p = pl.P.shape[:2]
            c_piv = J(side + 'Arm').copy()
            for r_i in range(R_p):
                clr = float(clearance) + 0.0015 * math.sin(math.pi * r_i / max(R_p - 1, 1))
                for c_i in range(C_p):
                    p_cur = pl.P[r_i, c_i]
                    v_out = p_cur - c_piv
                    L_v = float(np.linalg.norm(v_out))
                    if L_v > 1e-6:
                        u_v = v_out / L_v
                        d_nn, i_nn = tree.query(p_cur, k=min(36, len(surf)))
                        nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.085]]
                        if len(nb):
                            nb_v = nb - c_piv[None, :]
                            nb_L = np.linalg.norm(nb_v, axis=1)
                            ok = ((nb_v @ u_v) / np.maximum(nb_L, 1e-6)) >= math.cos(0.40)
                            if ok.any():
                                req_L = float((nb_v[ok] @ u_v).max()) + clr
                                if L_v < req_L:
                                    pl.P[r_i, c_i] = c_piv + u_v * req_L
        pl.no_conform = True
        out.append(pl)
    return out


def dasri_proud_chest_chain(gid_prefix, z_neck, w_loop, drop_z, host_parts, paint, n_links=21, clearance=0.0098):
    """Continuous 3D silver/gold pectoral chain snapped `+9.8..11 mm` proud of `host_parts` (`<= 14 mm`, `0 px` bleed)."""
    parts = []
    curve_pts = []
    n_curve = 21
    for k in range(n_curve):
        u = k / float(n_curve - 1)
        ang = (u - 0.5) * 0.90 * math.pi
        bx = math.sin(ang) * w_loop
        bz = z_neck - math.cos(ang) * drop_z
        tgt = chest_front(bz, 0.030, x=bx)
        p_s, _ = snap_on_part(host_parts, tgt, out_push=clearance)
        curve_pts.append(p_s)
    cord = horn(f'{gid_prefix}_cord', curve_pts, 0.0052, 0.0052, paint, n=8, rows=n_curve,
                rigid_joint='Spine2', role='trinket')
    cord.no_conform = True
    parts.append(cord)
    for k in range(n_links):
        u = k / float(n_links - 1)
        ang = (u - 0.5) * 0.90 * math.pi
        bx = math.sin(ang) * w_loop
        bz = z_neck - math.cos(ang) * drop_z
        tgt = chest_front(bz, 0.030, x=bx)
        p_b, d_out = snap_on_part(host_parts, tgt, out_push=clearance + 0.0012)
        sx = 0.013 if (k % 2 == 0) else 0.010
        sz = 0.010 if (k % 2 == 0) else 0.013
        lk = blob(f'{gid_prefix}_link_{k}', p_b, (sx, 0.0085, sz), paint,
                  n=8, rows=4, out=d_out, rigid_joint='Spine2', role='trinket')
        lk.no_conform = True
        parts.append(lk)
    return parts


def mark_rigid_dorsal(parts):
    """Lock all rigid Spine2 dorsal pack parts at coat-clearing depth (`clearance >= 0.053`)
    so `core.py` `Rule D_back` NEVER pulls them inward to `30 mm` (`COAT_THROUGH_BACK == 0 px`)."""
    out = []
    for item in parts:
        if isinstance(item, (list, tuple)):
            out.extend(mark_rigid_dorsal(item))
        elif item is not None:
            item.no_conform = True
            item.role = 'drape'
            out.append(item)
    return out


def dorsal_pad(gid, pad_paint, z_offset=-0.015, size=(0.18, 0.048, 0.19), clearance=0.055):
    """Full-footprint `Spine2` dorsal mounting pad seated `clearance = 0.055` off bare back skin."""
    c_sp = spine_at(J('Spine2')[2] + z_offset)
    bp = surface_out(c_sp, BACK_DIR, max(float(clearance), 0.055), bvh=core.BVH_T)
    pad = blob(gid + '_dpad', bp + np.array([0.0, 0.016, 0.0]), (min(size[0], 0.19), max(size[1], 0.046), min(size[2], 0.20)),
               pad_paint, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    pad.no_conform = True
    pad.role = 'drape'
    return bp, pad


def dasri_proud_back_cape(name, z_bot, paint, host_torso_parts):
    """Posterior-sweeping dorsal cape (`10. canyon_warden`, `14. jabal_syndic`, `15. patriarch`):
    - Upper back rows `0..3` seated at `15–23 mm` behind `torso` (`< 36 mm` Gate 5B, `<= 28 mm` off bare neck).
    - Monotonic lumbar slope (`Gate 5D`).
    - When extending below `CROTCH`, sweeps smoothly posterior `+Y` to `+85 mm` behind bare glutes by `CROTCH`
      with `cloth={'start': r_spine, 'stiff': 0.88, 'layer': 2}` and `no_conform=True` (`COAT_THROUGH_BACK == 0 px`)."""
    is_long = float(z_bot) < core.CROTCH + 0.02
    zb = min(float(z_bot), core.CROTCH - 0.14) if is_long else float(z_bot)
    pt = cape(name, zb, paint, ease=0.024, flare=0.11 if is_long else 0.08,
              rows=26 if is_long else 18, n=36, stiff=0.88, back_push=0.0)
    coat_part = host_torso_parts[0] if isinstance(host_torso_parts, (list, tuple)) and host_torso_parts else host_torso_parts
    coat_surf = _dense_surface_pts(coat_part)
    all_surf = _dense_surface_pts(host_torso_parts)
    body_tree = cKDTree(core.CO)
    R_c, C_c = pt.P.shape[:2]
    zt = float(pt.P[0, :, 2].mean())
    z_arm = float(J('LeftArm')[2])

    # 1. Seat top clasp rows (ri = 0..3) cleanly onto rear neck/trapezius medial to sleeve caps
    for ri in range(min(4, R_c)):
        w_clasp = 1.0 - ri / 4.0
        x_cap = 0.090 * w_clasp + 0.146 * (1.0 - w_clasp)
        for cj in range(C_c):
            px, py, pz = float(pt.P[ri, cj, 0]), float(pt.P[ri, cj, 1]), float(pt.P[ri, cj, 2])
            if abs(px) > x_cap:
                px = math.copysign(x_cap, px)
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

    # Keep short upper-back state mantles medial to armscye sleeve caps (`|x| <= 0.148`) so sleeves never poke through
    if not is_long:
        for ri in range(R_c):
            u_r = ri / float(max(R_c - 1, 1))
            x_lim_m = 0.092 + 0.064 * u_r
            pt.P[ri, :, 0] = np.clip(pt.P[ri, :, 0], -x_lim_m, x_lim_m)

    # 2. Conform dorsal drape rows smoothly outside coat + yoke/belt with monotonic outward sweep
    y_med_prev = None
    for ri in range(R_c):
        u = ri / float(R_c - 1)
        pz_row = float(pt.P[ri, :, 2].mean())
        u_crotch = min(1.0, max(0.0, (zt - pz_row) / max(0.10, zt - core.CROTCH)))
        if pz_row >= z_arm - 0.185:
            sweep_extra = 0.006 * u
            surf_use = all_surf if not is_long else coat_surf
            clr_min, clr_max = (0.008, 0.015) if ri <= 2 else (0.015, 0.022)
        else:
            u_low = min(1.0, max(0.0, (z_arm - 0.185 - pz_row) / max(0.12, (z_arm - 0.185) - core.CROTCH)))
            sweep_extra = 0.012 + (0.058 if is_long else 0.024) * (u_low ** 1.05)
            surf_use = all_surf
            clr_min, clr_max = 0.026 + 0.020 * u_low, 0.99

        z_m = (np.abs(surf_use[:, 2] - pz_row) <= 0.026) & (surf_use[:, 1] > 0.02) if (surf_use is not None and len(surf_use)) else None
        tv = surf_use[z_m] if (z_m is not None and z_m.any()) else None

        for cj in range(C_c):
            px, py, pz = float(pt.P[ri, cj, 0]), float(pt.P[ri, cj, 1]), float(pt.P[ri, cj, 2])
            y_req = py + sweep_extra
            if tv is not None:
                nx_m = np.abs(tv[:, 0] - px) <= 0.030
                if nx_m.any():
                    y_coat = float(np.percentile(tv[nx_m, 1], 92))
                    y_req = min(max(y_req, y_coat + clr_min), y_coat + clr_max)
            if is_long and ri >= 6 and u_crotch >= 0.84:
                c_cr = spine_at(core.CROTCH + 0.02)
                hy_cr = first_hit(np.array([px * 0.55, float(c_cr[1]), core.CROTCH + 0.02]), BACK_DIR, maxd=0.26, bvh=core.BVH_T)
                y_glute = float(c_cr[1]) + (float(hy_cr) if hy_cr is not None else 0.112)
                w_cr = min(1.0, (u_crotch - 0.84) / 0.16)
                y_req = max(y_req, (1.0 - w_cr) * y_req + w_cr * (y_glute + 0.086))
            pt.P[ri, cj, 1] = y_req

        if ri == 0:
            for cj in range(C_c):
                d_sk0, idx_sk0 = body_tree.query(pt.P[0, cj])
                if float(d_sk0) > 0.028:
                    p_sk0 = core.CO[int(idx_sk0)]
                    v_sk0 = pt.P[0, cj] - p_sk0
                    pt.P[0, cj] = p_sk0 + v_sk0 * (0.028 / max(float(d_sk0), 1e-6))
        elif ri >= 2:
            row_cp = pt.P[ri].copy()
            pt.P[ri, 1:-1, 1] = 0.50 * row_cp[1:-1, 1] + 0.25 * (row_cp[:-2, 1] + row_cp[2:, 1])
            if tv is not None:
                for cj in range(C_c):
                    nx_c = np.abs(tv[:, 0] - float(pt.P[ri, cj, 0])) <= 0.028
                    if nx_c.any():
                        pt.P[ri, cj, 1] = max(float(pt.P[ri, cj, 1]), float(np.percentile(tv[nx_c, 1], 92)) + clr_min)

        y_med = float(np.median(pt.P[ri, C_c // 2 - 3:C_c // 2 + 4, 1]))
        if y_med_prev is not None and (is_long and ri >= 2 or pz_row < z_arm - 0.185):
            dz_row = max(0.01, float(pt.P[ri - 1, :, 2].mean() - pz_row))
            min_dy = (-0.11 if pz_row >= z_arm - 0.185 else 0.05) * dz_row
            max_dy = 0.38 * dz_row
            if y_med < y_med_prev + min_dy:
                pt.P[ri, :, 1] += (y_med_prev + min_dy) - y_med
                y_med = y_med_prev + min_dy
            elif y_med > y_med_prev + max_dy:
                pt.P[ri, :, 1] -= y_med - (y_med_prev + max_dy)
                y_med = y_med_prev + max_dy
        y_med_prev = y_med

    if is_long:
        z_spine_anchor = float(J('Spine')[2])
        r_spine = int(np.argmin(np.abs(pt.P[:, :, 2].mean(axis=1) - z_spine_anchor)))
        r_spine = min(max(r_spine, 4), R_c - 3)
        pt.cloth = {'start': r_spine, 'stiff': 0.88, 'layer': 2}
    else:
        pt.cloth = {'start': 5, 'stiff': 0.88, 'layer': 2}
    pt.role = 'drape'
    pt.no_conform = True
    return pt


# ===========================================================================================================
# SHARED 3D SIGNATURE SUB-ASSEMBLIES (BEDOUIN × CHIRICAHUA / MESCALERO APACHE)
# ===========================================================================================================

def ndee_boots(gid, upper_paint, sole_paint=None, cuff_paint=None, top=0.78, ease_top=0.015,
               upturned=True, concho_paint=None, wraps=0, wrap_paint=None):
    """Chiricahua/Mescalero Apache knee-high folded-top upturned-toe cactus-boots (*ndee* boots)."""
    sp = leathery(sole_paint or P('umber', 0.08, [B('top', 0.0, 0.012, 'solid', 'smokebuck')]))
    up_p = leathery(upper_paint)
    vamp_p = _strip_top_bands(up_p)
    ease_base = max(0.013, min(float(ease_top), 0.017))
    ease_foot = 0.013
    n = 20
    thetas = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    cos_t = np.cos(thetas)
    sin_t = np.sin(thetas)
    parts = []

    for side in (L, R):
        sgn = 1.0 if side == L else -1.0
        foot, knee = J(side + 'Foot'), J(side + 'Leg')
        fv = core.CO[(core.CO[:, 0] * sgn > 0.01) & (core.CO[:, 2] < foot[2] + 0.03)]
        y_heel_skin = float(fv[:, 1].max())
        y_toe_skin = float(fv[:, 1].min())

        shaft_frac = max(0.32, min(0.92, float(top)))
        up_pt = foot + (knee - foot) * shaft_frac
        leg_v = core.CO[(core.CO[:, 0] * sgn > 0.01) & (core.CO[:, 2] >= 0.0) & (core.CO[:, 2] <= up_pt[2] + 0.05)]

        y_heel = y_heel_skin + ease_foot
        y_ank_front = float(foot[1]) - 0.046
        _, _, z_ank_top = _foot_skin_slice(fv, 0.5 * (y_heel + y_ank_front), ease_foot)
        z_ank_top = max(z_ank_top, float(foot[2]) + 0.014)

        R_ank = np.zeros((n, 3), dtype=np.float64)
        for j in range(n):
            u_front = 0.5 * (1.0 + cos_t[j])
            yj = y_heel + (y_ank_front - y_heel) * u_front
            xc_j, hw_j, zmax_j = _foot_skin_slice(fv, yj, ease_foot)
            arch = max(0.0, cos_t[j]) ** 0.65
            zj = 0.009 + arch * (max(z_ank_top, zmax_j) - 0.009)
            R_ank[j] = [xc_j + sin_t[j] * hw_j, yj, zj]

        rows_sh = 9
        Q_sh = np.zeros((rows_sh, n, 3), dtype=np.float64)
        e_sh_top = max(ease_base, 0.015)
        e_sh_bot = max(ease_foot + 0.002, 0.015)
        for r in range(6):
            u_r = r / 5.0
            z_r = float(up_pt[2] * (1.0 - u_r) + z_ank_top * u_r)
            calf_swell = 0.0050 * math.sin(u_r * math.pi)
            e_r = e_sh_top * (1.0 - u_r) + e_sh_bot * u_r + calf_swell
            ring_r, _, _, _, _ = _leg_skin_ring(leg_v, z_r, e_r, thetas)
            Q_sh[r] = ring_r
        for r in range(6, rows_sh):
            w = (r - 5) / float(rows_sh - 1 - 5)
            for j in range(n):
                p_mix = Q_sh[5, j] * (1.0 - w) + R_ank[j] * w
                xc_j, hw_j, _ = _foot_skin_slice(fv, p_mix[1], ease_foot)
                p_mix[0] = xc_j + sin_t[j] * max(abs(p_mix[0] - xc_j), hw_j)
                if cos_t[j] < 0.0:
                    p_mix[1] = max(p_mix[1], y_heel * w + Q_sh[5, j, 1] * (1.0 - w))
                p_mix[2] = max(0.009, p_mix[2])
                Q_sh[r, j] = p_mix
        shaft = Part(f'{gid}_shaft_{side[0]}', Q_sh, True, ['top'] + ['body'] * (rows_sh - 2) + ['bottom'],
                     up_p, role='shaft', side=side[0])

        rows_u = 11
        Q_u = np.zeros((rows_u, n, 3), dtype=np.float64)
        Q_u[0] = Q_sh[-1].copy()
        y_toe = y_toe_skin - ease_foot - (0.012 if upturned else 0.004)
        for k in range(1, rows_u):
            v = k / float(rows_u - 1)
            for j in range(n):
                y0_j = Q_u[0, j, 1]
                yj = y0_j * (1.0 - v) + y_toe * v
                xc_j, hw_j, zmax_j = _foot_skin_slice(fv, min(max(yj, y_toe_skin), y_heel_skin), ease_foot)
                if k == rows_u - 1:
                    hw_use = hw_j * (0.28 if upturned else 0.24)
                    z_bot_row = 0.034 if upturned else 0.009
                    z_top_use = 0.044 if upturned else 0.014
                elif k == rows_u - 2:
                    hw_use = hw_j * (0.68 if upturned else 0.86)
                    z_bot_row = 0.018 if upturned else 0.009
                    z_top_use = max(0.038 if upturned else 0.028, zmax_j)
                else:
                    hw_use = hw_j
                    z_bot_row = 0.0065
                    z_top_use = max(0.030, zmax_j)
                arch = max(0.0, cos_t[j]) ** 0.62
                zj = z_bot_row + arch * max(0.004, z_top_use - z_bot_row)
                Q_u[k, j] = [xc_j + sin_t[j] * hw_use, yj, zj]
        u_part = Part(f'{gid}_foot_{side[0]}', Q_u, True, ['top'] + ['body'] * (rows_u - 2) + ['bottom'],
                      vamp_p, role='foot', side=side[0])

        rows_s, n_s = 12, 20
        angles_s = np.linspace(0.0, 2.0 * math.pi, n_s, endpoint=False)
        y_s_heel = y_heel + 0.003
        y_s_toe = y_toe - 0.003
        Q_s = np.zeros((rows_s, n_s, 3), dtype=np.float64)
        for k in range(rows_s):
            vs = k / float(rows_s - 1)
            ys = y_s_heel * (1.0 - vs) + y_s_toe * vs
            xc_s, hw_s, _ = _foot_skin_slice(fv, min(max(ys, y_toe_skin), y_heel_skin), ease_foot)
            taper = 0.48 if k in (0, rows_s - 1) else (0.88 if k in (1, rows_s - 2) else 1.0)
            w_s = (hw_s + 0.002) * taper
            for j, a in enumerate(angles_s):
                dy_cap = (0.003 * abs(math.cos(a))) * (1.0 if k == 0 else -1.0 if k == rows_s - 1 else 0.0)
                Q_s[k, j] = [xc_s + math.cos(a) * w_s, ys + dy_cap, 0.0075 + 0.0075 * math.sin(a)]
        sole = Part(f'{gid}_sole_{side[0]}', Q_s, True, ['body'] * rows_s, sp, role='sole', side=side[0])
        parts.extend([sole, shaft, u_part])

        cp = leathery(cuff_paint or P('smokebuck', 0.06, [
            B('bottom', 0.0, 0.024, 'sadu_apache_chevron', 'oasisturq', 'dragoncrimson', 0.045),
            B('top', 0.0, 0.012, 'solid', 'jusschalk'),
        ], fabric='leather.buckskin'))
        Q_cuff = np.zeros((4, n, 3), dtype=np.float64)
        z_c_top = float(up_pt[2] + 0.008)
        z_c_bot = float(up_pt[2] - max(0.052, (knee[2] - foot[2]) * 0.15))
        for rc, z_c in enumerate(np.linspace(z_c_top, z_c_bot, 4)):
            u_sh_c = float(np.clip((up_pt[2] - z_c) / max(up_pt[2] - z_ank_top, 0.02), 0.0, 1.0))
            e_sh_at_c = e_sh_top * (1.0 - u_sh_c) + e_sh_bot * u_sh_c + 0.0050 * math.sin(u_sh_c * math.pi)
            flare_c = 0.0035 + 0.0018 * (rc / 3.0)
            ring_c, _, _, _, _ = _leg_skin_ring(leg_v, float(z_c), e_sh_at_c + flare_c, thetas)
            if rc == 3:
                for j in range(n):
                    ring_c[j, 2] -= 0.008 * (0.5 - 0.5 * math.cos(6.0 * thetas[j]))
            Q_cuff[rc] = ring_c
        cuff_pt = Part(f'{gid}_cuff_{side[0]}', Q_cuff, True, ['top', 'body', 'body', 'bottom'],
                       cp, role='cuff', side=side[0])
        parts.append(cuff_pt)

        if concho_paint is not None and z_c_bot > 0.16:
            z_con = 0.5 * (z_c_top + z_c_bot)
            p_con_s, _ = snap_on_part(cuff_pt, np.array([sgn * 0.16, float(foot[1]), z_con]), out_push=0.002)
            parts.append(rosette(f'{gid}_concho_{side[0]}', p_con_s, np.array([sgn, 0.0, 0.0]),
                                 np.array([0.0, -1.0, 0.0]), 0.015, concho_paint, n=10, thick=0.005))

        if wraps:
            wp = leathery(wrap_paint or upper_paint)
            for i in range(wraps):
                f_w = 0.18 + (shaft_frac - 0.24) * i / max(1, wraps - 1)
                c_w = foot + (knee - foot) * f_w
                u_sh = float(np.clip((up_pt[2] - c_w[2]) / max(up_pt[2] - z_ank_top, 0.02), 0.0, 1.0))
                e_wrap = e_sh_top * (1.0 - u_sh) + e_sh_bot * u_sh + 0.0050 * math.sin(u_sh * math.pi) + 0.0045
                Q_w = np.zeros((3, n, 3), dtype=np.float64)
                for rw, zw in enumerate(np.linspace(float(c_w[2]) + 0.020, float(c_w[2]), 3)):
                    ring_w, _, _, _, _ = _leg_skin_ring(leg_v, float(zw), e_wrap, thetas)
                    Q_w[rw] = ring_w
                parts.append(Part(f'{gid}_wrap{i}_{side[0]}', Q_w, True, ['top', 'body', 'bottom'],
                                  wp, role='band', side=side[0]))
    return parts


def jambiya_daggers(gid, z_waist, host_parts, hilt_paint=None, scabbard_paint=None, twin=False):
    """Curved Yemeni/Jabal *jambiya* dagger(s) snapped proud onto `host_parts` (`belt` + `trunk`, `<= 14 mm`)."""
    hp = hilt_paint or P('goatblack', 0.03, [
        B('top', 0.0, 0.014, 'solid', 'silver'),
        B('bottom', 0.0, 0.012, 'solid', 'silver'),
    ], fabric='metal.iron')
    sp = scabbard_paint or P('nahhascopper', 0.02, [
        B('top', 0.0, 0.018, 'hirz_filigree', 'silver', 'nahhascopper', 0.03),
        B('bottom', 0.0, 0.022, 'solid', 'silver'),
    ], fabric='metal.bronze')
    out = []
    configs = ((-1.0, 'R', -0.028), (1.0, 'L', 0.028)) if twin else ((1.0, 'main', 0.0),)
    for sgn, tag, x_shift in configs:
        p_hilt_top, _ = snap_on_part(host_parts, chest_front(z_waist + 0.048, 0.035, x=x_shift - sgn * 0.022), out_push=0.008)
        p_throat, _ = snap_on_part(host_parts, chest_front(z_waist + 0.004, 0.035, x=x_shift - sgn * 0.004), out_push=0.007)
        p_elbow, _ = snap_on_part(host_parts, chest_front(z_waist - 0.040, 0.035, x=x_shift + sgn * 0.030), out_push=0.008)
        p_tip, _ = snap_on_part(host_parts, chest_front(z_waist - 0.014, 0.035, x=x_shift + sgn * 0.072), out_push=0.010)
        grip = tube(f'{gid}_jambiya_grip_{tag}', [p_hilt_top, p_throat], 0.011, hp, n=10, rigid_joint='Spine1')
        grip.no_conform = True
        pom_dir = np.array([0.85, 0.0, 0.45 * sgn])
        pom_dir /= np.linalg.norm(pom_dir)
        pom = tube(f'{gid}_jambiya_pommel_{tag}',
                   [p_hilt_top - pom_dir * 0.022, p_hilt_top + pom_dir * 0.022],
                   0.0085, hp, n=8, rigid_joint='Spine1')
        pom.no_conform = True
        scab = horn(f'{gid}_jambiya_scab_{tag}', [p_throat, p_elbow, p_tip],
                    0.015, 0.005, sp, n=10, rows=9, rigid_joint='Spine1', role='trinket')
        scab.no_conform = True
        out.extend([grip, pom, scab])
    return out


def hirz_amulet_box(name, center_pt, out_vec, silver_paint=None, inlay='oasisturq',
                    width=0.056, height=0.034, bells=True, rigid_joint='Spine2',
                    host_parts=None, out_push=0.008):
    """Rectangular sterling silver Yemeni-Bedouin *hirz* talisman case with cabochon & 3 silver bells."""
    sp = silver_paint or P('silver', 0.02, [
        B('top', 0.0, 0.008, 'solid', inlay),
        B('bottom', 0.0, 0.008, 'solid', 'nahhascopper'),
    ], fabric='metal.iron')
    if host_parts is not None:
        center_pt, d_snap = snap_on_part(host_parts, center_pt, out_push=out_push)
        if rigid_joint != 'Head':
            out_vec = d_snap
    out_u = np.asarray(out_vec, dtype=np.float64)
    out_u /= max(np.linalg.norm(out_u), 1e-9)
    side_u = np.cross(np.array([0.0, 0.0, 1.0]), out_u)
    if np.linalg.norm(side_u) < 1e-6:
        side_u = np.array([1.0, 0.0, 0.0])
    else:
        side_u /= np.linalg.norm(side_u)
    up_u = np.cross(out_u, side_u)
    up_u /= max(np.linalg.norm(up_u), 1e-9)

    p_l = center_pt - side_u * (width * 0.5)
    p_r = center_pt + side_u * (width * 0.5)
    parts = [
        tube(f'{name}_case', [p_l, p_r], height * 0.44, sp, n=8, rigid_joint=rigid_joint),
        blob(f'{name}_gem', center_pt + out_u * (height * 0.36), (0.017, 0.009, 0.017),
             P(inlay, 0.02, fabric='metal.iron'), n=8, rows=4, out=out_u, rigid_joint=rigid_joint, role='trinket'),
    ]
    if bells:
        for idx, u_s in enumerate((-0.34, 0.0, 0.34)):
            b_pt = center_pt + side_u * (width * u_s) - up_u * (height * 0.52)
            parts.append(blob(f'{name}_bell_{idx}', b_pt, (0.011, 0.010, 0.013),
                              P('silver', 0.02, fabric='metal.iron'), n=8, rows=4,
                              out=out_u, rigid_joint=rigid_joint, role='trinket'))
    if host_parts is not None:
        for pt in parts:
            pt.no_conform = True
    return parts


def apache_war_headband(gid_h, band_paint, concho_paint=None, brow_hirz=False,
                        feather_paint=None, n_conchos=6, knot_tails=True, litham_paint=None):
    """360-degree closed Chiricahua Apache cloth war-headband (`closed=True` -> snug ~4mm skull fit, Gate 2D <= 12mm)."""
    a, b, up, bk, left = head_frame()
    band_pt = crown_band(gid_h + '_band', band_paint, f0=0.58, f1=0.72, ease=0.0038, flare=0.0008, rows=6, n=40)
    parts = [band_pt]

    c_mid = a + (b - a) * 0.65
    if concho_paint is not None and n_conchos > 0:
        for k in range(n_conchos):
            an = math.pi * (0.64 + 0.72 * k / max(1, n_conchos - 1))
            if brow_hirz and abs(an - math.pi) < 0.18:
                continue
            d = bk * math.cos(an) + left * math.sin(an)
            p_s, _ = snap_on_part(band_pt, c_mid + d * 0.11, out_push=0.0025)
            parts.append(rosette(f'{gid_h}_concho_{k}', p_s, d, up,
                                 0.012, concho_paint, n=10, thick=0.0045, rigid_joint='Head'))

    if brow_hirz:
        p_bh, _ = snap_on_part(band_pt, c_mid - bk * 0.12, out_push=0.0045)
        parts.extend(hirz_amulet_box(gid_h + '_brow_hirz', p_bh, -bk,
                                     width=0.040, height=0.020, bells=False, rigid_joint='Head'))

    if feather_paint is not None:
        d_pl = left * 0.94 - bk * 0.24
        d_pl /= np.linalg.norm(d_pl)
        root_pl, _ = snap_on_part(band_pt, c_mid + d_pl * 0.11, out_push=0.002)
        mid_pl = root_pl + up * 0.082 + bk * 0.014 + left * 0.010
        tip_pl = root_pl + up * 0.160 + bk * 0.032 + left * 0.016
        parts.append(horn(gid_h + '_plume_quill', [root_pl, mid_pl, tip_pl], 0.012, 0.004,
                          feather_paint, n=8, rows=8, rigid_joint='Head'))

    if knot_tails:
        knot_c, _ = snap_on_part(band_pt, c_mid + bk * 0.12, out_push=0.004)
        parts.append(blob(gid_h + '_occiput_knot', knot_c, (0.026, 0.013, 0.020),
                          band_paint, n=10, rows=4, out=bk, rigid_joint='Head'))
        for sd, tag in ((-1.0, 'R'), (1.0, 'L')):
            d_nape1 = bk * 0.96 + left * (sd * 0.26)
            d_nape1 /= np.linalg.norm(d_nape1)
            c_n1 = a + (b - a) * 0.24
            c_n2 = a + (b - a) * (-0.06)
            h_n1 = first_hit(c_n1, d_nape1) or 0.072
            h_n2 = first_hit(c_n2, d_nape1) or 0.064
            t0 = knot_c + left * (sd * 0.010) - up * 0.006
            t1 = c_n1 + d_nape1 * (h_n1 + 0.008)
            t2 = c_n2 + d_nape1 * (h_n2 + 0.010) + left * (sd * 0.006)
            parts.append(horn(f'{gid_h}_tail_{tag}', [t0, t1, t2], 0.009, 0.005,
                              band_paint, n=8, rows=7, rigid_joint='Head'))

    if litham_paint is not None:
        parts.append(sculpted_faceplate(gid_h + '_litham', litham_paint,
                                        f_top=0.40, f_bot=-0.06, ease=0.012, span=0.48, rows=12, cols=23,
                                        brow_relief=0.002, nose_relief=0.020, cheek_relief=0.009, chin_relief=0.010))
    return parts


def keffiyeh_iqal_head(gid_h, cloth_paint, iqal_paint=None, litham_paint=None,
                       brow_hirz=False, ibex_horns_paint=None):
    """Draped Bedouin *keffiyeh* headcloth + occipital skullcap (`f_low = -0.08`, `f_brow = 0.62`) + double *'iqāl*."""
    a, b, up, bk, left = head_frame()
    iq_p = iqal_paint or P('goatblack', 0.05, [
        B('top', 0.0, 0.006, 'stripes', 'rabbitgold', 'goatblack', 0.025),
    ], fabric='cloth.tent.black')
    liner = dasri_occipital_dome(gid_h + '_liner', cloth_paint, f_brow=0.62, f_low=-0.08, high=1.08, ease=0.0135)
    kef = dasri_safe_hood(gid_h + '_keffiyeh', cloth_paint, ease=0.0155, ease_low=0.0175,
                          open_front=0.84, low=-0.12, rows=12, n=36, peak=0.016)
    iq_lo = crown_band(gid_h + '_iqal_lo', iq_p, f0=0.62, f1=0.70, ease=0.0185, flare=0.002, rows=4, n=36)
    iq_hi = crown_band(gid_h + '_iqal_hi', iq_p, f0=0.71, f1=0.79, ease=0.0175, flare=0.002, rows=4, n=36)
    parts = [liner, kef, iq_lo, iq_hi]

    c_brow = a + (b - a) * 0.68
    if brow_hirz:
        p_bh, _ = snap_on_part([iq_lo, kef], c_brow - bk * 0.13, out_push=0.005)
        parts.extend(hirz_amulet_box(gid_h + '_brow_hirz', p_bh, -bk,
                                     width=0.044, height=0.024, bells=False, rigid_joint='Head'))
    if ibex_horns_paint is not None:
        for sd, tag in ((-1.0, 'R'), (1.0, 'L')):
            d_s = left * (sd * 0.86) - bk * 0.50
            d_s /= np.linalg.norm(d_s)
            r0, _ = snap_on_part([iq_lo, kef], c_brow + d_s * 0.12, out_push=0.001)
            r1 = r0 + left * (sd * 0.052) + up * 0.075 + bk * 0.015
            r2 = r1 + left * (sd * 0.018) + up * 0.088 + bk * 0.055
            r3 = r2 - left * (sd * 0.032) + up * 0.052 + bk * 0.048
            parts.append(horn(f'{gid_h}_ibex_{tag}', [r0, r1, r2, r3], 0.021, 0.005,
                              ibex_horns_paint, n=10, rows=10, rigid_joint='Head'))
    if litham_paint is not None:
        parts.append(sculpted_faceplate(gid_h + '_litham', litham_paint,
                                        f_top=0.40, f_bot=-0.06, ease=0.014, span=0.48, rows=12, cols=23,
                                        brow_relief=0.002, nose_relief=0.020, cheek_relief=0.009, chin_relief=0.010))
    return parts


def apache_warshirt_yoke(gid_t, yoke_paint, host_parts, drop=0.098, v_point=0.024, clearance=0.0098):
    """52-col V-fringed Chiricahua smoke-buckskin war-shirt yoke (`role='band'`, clamped medial to acromion, `+9.8 mm` proud)."""
    return [dasri_proud_collar_yoke(gid_t + '_buckyoke', 0.118, yoke_paint, host_parts,
                                    drop=drop, v_point=v_point, clearance=clearance)]


def breechclout_sirwal(gid_l, sirwal_paint, clout_paint, ease=0.013, bag=0.005):
    """Tailored desert *sirwāl* trousers paired with front & back beaded Apache buckskin breechclout aprons
    conformed `+8.5 mm` proud of `sirwal` so zero intra-slot Z-fighting occurs."""
    sirwal = trousers(gid_l, sirwal_paint, ease=min(ease, 0.013), ease_end=0.009, bag=min(bag, 0.005), rows=14, n=22)
    clouts = tabard(gid_l + '_breechclout', core.KNEE + 0.03, core.WAIST - 0.012,
                    clout_paint, width=0.20, ease=ease + 0.020, front=True, back=True)
    surf = _dense_surface_pts(sirwal)
    if surf is not None and len(surf) >= 16:
        for cp in clouts:
            R_c, C_c = cp.P.shape[:2]
            for ri in range(R_c):
                pz = float(cp.P[ri, :, 2].mean())
                c2 = spine_at(min(max(pz, core.CROTCH), core.TOP))[:2]
                z_m = np.abs(surf[:, 2] - pz) <= 0.026
                tv = surf[z_m] if z_m.any() else surf
                tv_d = tv[:, :2] - c2[None, :]
                tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                for cj in range(C_c):
                    dx, dy = float(cp.P[ri, cj, 0] - c2[0]), float(cp.P[ri, cj, 1] - c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_dir = np.array([dx / rc, dy / rc])
                        sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.32)
                        if sec.any():
                            r_req = float(tv_r[sec].max()) + 0.0085
                            if rc < r_req:
                                cp.P[ri, cj, 0] = c2[0] + u_dir[0] * r_req
                                cp.P[ri, cj, 1] = c2[1] + u_dir[1] * r_req
    return list(sirwal) + list(clouts)


def dasri_bracers(gid_g, cuff_paint, palm_paint=None, concho_paint=None, bells_paint=None, f0=0.56):
    """Forearm thorn-wraps, alembic gauntlets, archer bracers, or hawk-bell ritual cuffs.
    Expanded `+6.8..7.2 mm` outside tapered `0.0088` wrist sleeves (`~15.8-16.5 mm` off bare wrist skin,
    safely `< 18 mm` and `0 px` `SLEEVE_IN_GLOVE`)."""
    if palm_paint is not None and gid_g.endswith(('_gloves', '_gauntlets')):
        pts = list(full_gloves(gid_g, cuff_paint, palm_paint, f0=f0, ease=0.0175))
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
                        pt.P[r_i] = ctr + d * ((nrm + 0.0038) / np.maximum(nrm, 1e-6))
                    else:
                        pt.P[r_i] = ctr + d * ((nrm + 0.0072) / np.maximum(nrm, 1e-6))
            elif '_palm_' in nm:
                for r_i in (0, 1, 2):
                    ctr = pt.P[r_i].mean(axis=0)
                    d = pt.P[r_i] - ctr
                    nrm = np.linalg.norm(d, axis=1, keepdims=True)
                    pt.P[r_i] = ctr + d * ((nrm + 0.0035) / np.maximum(nrm, 1e-6))
        for s, sgn in ((L, 1.0), (R, -1.0)):
            cuff_pt = next((p for p in pts if p.name == f'{gid_g}_cuff_{s[0]}'), None)
            if cuff_pt is None:
                continue
            if concho_paint is not None:
                mid_r = cuff_pt.P[min(2, len(cuff_pt.P) - 2)]
                idx_top = int(np.argmax(mid_r[:, 2]))
                p_con = mid_r[idx_top] + np.array([0.0, 0.0, 0.0035])
                pts.append(rosette(f'{gid_g}_concho_{s[0]}', p_con, np.array([0.0, 0.0, 1.0]),
                                   np.array([sgn, 0.0, 0.0]), 0.013, concho_paint, n=10, thick=0.0045,
                                   rigid_joint=s + 'ForeArm'))
            if bells_paint is not None:
                for bi, ri in enumerate((1, 2, 3)):
                    ring_b = cuff_pt.P[min(ri, len(cuff_pt.P) - 2)]
                    idx_bot = int(np.argmin(ring_b[:, 2]))
                    p_bl = ring_b[idx_bot] - np.array([0.0, 0.0, 0.007])
                    pts.append(blob(f'{gid_g}_bell_{s[0]}_{bi}', p_bl, (0.013, 0.013, 0.015),
                                    bells_paint, n=8, rows=4, out=np.array([0.0, 0.0, -1.0]),
                                    rigid_joint=s + 'ForeArm', role='trinket'))
        return pts

    parts = []
    for s, sgn in ((L, 1.0), (R, -1.0)):
        e, w_pt = J(s + 'ForeArm'), J(s + 'Hand')
        slv = limb_tube(f'{gid_g}_bracer_{s[0]}', e + (w_pt - e) * f0, e + (w_pt - e) * 0.95,
                        0.0185, cuff_paint, n=22, rows=8, side=s[0])
        for r_i in range(slv.P.shape[0]):
            ctr = slv.P[r_i].mean(axis=0)
            d = slv.P[r_i] - ctr
            nrm = np.linalg.norm(d, axis=1, keepdims=True)
            slv.P[r_i] = ctr + d * ((nrm + 0.0068) / np.maximum(nrm, 1e-6))
        parts.append(slv)

        if concho_paint is not None:
            mid_r = slv.P[3]
            idx_top = int(np.argmax(mid_r[:, 2]))
            p_con = mid_r[idx_top] + np.array([0.0, 0.0, 0.0035])
            parts.append(rosette(f'{gid_g}_concho_{s[0]}', p_con, np.array([0.0, 0.0, 1.0]),
                                 np.array([sgn, 0.0, 0.0]), 0.013, concho_paint, n=10, thick=0.0045,
                                 rigid_joint=s + 'ForeArm'))
        if bells_paint is not None:
            for bi, ri in enumerate((1, 3, 5)):
                ring_b = slv.P[min(ri, len(slv.P) - 1)]
                idx_bot = int(np.argmin(ring_b[:, 2]))
                p_bl = ring_b[idx_bot] - np.array([0.0, 0.0, 0.007])
                parts.append(blob(f'{gid_g}_bell_{s[0]}_{bi}', p_bl, (0.013, 0.013, 0.015),
                                  bells_paint, n=8, rows=4, out=np.array([0.0, 0.0, -1.0]),
                                  rigid_joint=s + 'ForeArm', role='trinket'))
        if palm_paint is not None:
            idx1, pnk1 = J(s + 'HandIndex1'), J(s + 'HandPinky1')
            knuckles = 0.25 * (idx1 + J(s + 'HandMiddle1') + J(s + 'HandRing1') + pnk1)
            d_hand = knuckles - w_pt
            u_ax = d_hand / np.linalg.norm(d_hand)
            x_ax = (idx1 - pnk1) - u_ax * np.dot(idx1 - pnk1, u_ax)
            x_ax /= np.linalg.norm(x_ax)
            y_ax = np.cross(u_ax, x_ax)
            y_ax /= np.linalg.norm(y_ax)
            rows_p = []
            for t in np.linspace(-0.08, 0.88, 6):
                cc = w_pt + d_hand * t
                rx, ry = 0.042 + 0.005 * max(t, 0.0), 0.023 * (1.0 - 0.10 * max(t, 0.0))
                rows_p.append([cc + x_ax * (math.cos(an) * rx) + y_ax * (math.sin(an) * ry)
                               for an in np.linspace(0, 2 * math.pi, 20, endpoint=False)])
            palm = Part(f'{gid_g}_palm_{s[0]}', np.array(rows_p), True, ['helper-tights'] * 6, palm_paint,
                        rigid_joint=s + 'Hand', role='cuff', side=s[0])
            palm.is_arm = True
            parts.append(palm)
    return parts
