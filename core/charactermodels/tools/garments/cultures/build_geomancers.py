"""Build the Geomancer Faction / Hero NPC / PC Wardrobe Kit (18 Outfits + 19 Goggles & Face-Masks).

Generates skinned `.glb` and `.morph.bin` files for both `mpfb_male` and `mpfb_female` in:
  - `pieces/mpfb_male/`
  - `pieces/mpfb_female/`
and writes `geomancers_manifest.json` in `tools/garments/cultures/` in standard manifest format:
  `{ "culture": "geomancers", "kit_entries": [...], "peoples_entry": {...} }`
without modifying `data/*/kit.json` or `data/peoples.json`.
"""
from contextlib import contextmanager
import copy
import json
import math
import os
import sys
import time
from pathlib import Path
import numpy as np
from scipy.spatial import cKDTree

os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
os.environ.setdefault('OMP_NUM_THREADS', '1')
os.environ.setdefault('MKL_NUM_THREADS', '1')

CULTURES_DIR = Path(__file__).resolve().parent
ROOT = CULTURES_DIR.parents[2]          # core/charactermodels
if str(ROOT / 'tools') not in sys.path:
    sys.path.insert(0, str(ROOT / 'tools'))

import garments as bio
from garments import core
from garments import (
    C, P, B, PN, Part, J, L, R, FRONT, set_body, spine_at, first_hit,
    head_frame, surface_out, chest_front, torso_tube, stand_collar,
    collar_disc, band, pauldron, limb_tube, trousers, boots, sandal,
    head_rings, sculpted_faceplate, brim, tower_hat, conical_hat,
    crown_band, horn, blob, tube, tassel, rosette,
)
from garments.types.headgear import head_landmarks_exact
import garments.paint as gpaint

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ---------------------------------------------------------------------------------------------------------------
# 1. Extend Palette & Procedural Motifs in memory for the Geomancers Kit
# ---------------------------------------------------------------------------------------------------------------
GEO_COLORS = {
    'geo_teal':        (0.11, 0.38, 0.40),
    'geo_darkteal':    (0.06, 0.22, 0.25),
    'geo_cream':       (0.90, 0.86, 0.76),
    'geo_sand':        (0.78, 0.68, 0.52),
    'geo_ochre':       (0.76, 0.50, 0.16),
    'geo_saffron':     (0.88, 0.62, 0.18),
    'geo_mustard':     (0.78, 0.56, 0.15),
    'geo_rust':        (0.58, 0.22, 0.14),
    'geo_terracotta':  (0.66, 0.31, 0.19),
    'geo_plum':        (0.35, 0.16, 0.24),
    'geo_burgundy':    (0.42, 0.11, 0.16),
    'geo_sage':        (0.45, 0.53, 0.41),
    'geo_moss':        (0.33, 0.40, 0.28),
    'geo_olive':       (0.37, 0.39, 0.25),
    'geo_slate':       (0.27, 0.32, 0.40),
    'geo_navy':        (0.15, 0.19, 0.27),
    'geo_charcoal':    (0.16, 0.16, 0.18),
    'geo_basalt':      (0.22, 0.21, 0.22),
    'geo_stone':       (0.68, 0.65, 0.58),
    'geo_darkstone':   (0.42, 0.40, 0.37),
    'geo_ivory':       (0.91, 0.88, 0.80),
    'geo_leather':     (0.35, 0.21, 0.13),
    'geo_darkleather': (0.20, 0.13, 0.09),
    'geo_tan':         (0.62, 0.49, 0.34),
    'geo_brass':       (0.78, 0.60, 0.25),
    'geo_bronze':      (0.58, 0.41, 0.19),
    'geo_cyan':        (0.32, 0.88, 0.94),
    'geo_opal':        (0.82, 0.92, 0.90),
    'geo_amber':       (0.98, 0.64, 0.12),
    'geo_jade':        (0.24, 0.78, 0.48),
}

GEO_CUSTOM_MOTIFS = {
    'topographic',
    'opal_lens',
    'canyon_visor',
    'calcified_stone',
    'sun_compass',
    'geo_glyphs',
}


def _geo_custom_motif(style, w, h, fg, bg, aspect=1.0):
    base = style.split(':')[0]
    H, W = max(int(h), 1), max(int(w), 1)
    yy, xx = np.mgrid[0:H, 0:W]
    u, v = (xx + 0.5) / W, (yy + 0.5) / H

    if base == 'topographic':
        img = np.empty((H, W, 3), dtype=np.float64)
        img[:] = bg
        su = u * max(1.0, min(3.0, aspect * 1.2))
        sv = v * 1.6
        elev = (
            np.sin(su * 2.0 * math.pi + 0.65 * np.sin(sv * 2.0 * math.pi))
            + 0.65 * np.cos(sv * 2.0 * math.pi * 1.3 - 0.55 * np.cos(su * 2.0 * math.pi))
            + 0.35 * np.sin((su + sv) * 2.0 * math.pi * 1.7)
        )
        phase = (elev * 3.8) % 1.0
        band_shade = 0.94 + 0.10 * (np.floor((elev + 2.5) * 2.5) % 2)
        img[:] = np.clip(img * band_shade[:, :, None], 0.0, 1.0)
        is_line = np.abs(phase - 0.5) < 0.085
        is_major = np.abs(((elev * 0.95) % 1.0) - 0.5) < 0.055
        img[is_line | is_major] = fg
        tex_geo = gpaint.sample_cultural_tex('tex.geomancers_circuit_strata', max(W, 2), max(H, 2), fg, bg, pal_blend=0.24)
        return np.clip(0.48 * img + 0.52 * tex_geo, 0.0, 1.0)

    elif base == 'opal_lens':
        img = np.empty((H, W, 3), dtype=np.float64)
        dx, dy = (u - 0.5) * 2.0, (v - 0.5) * 2.0
        r = np.hypot(dx, dy)
        ang = np.arctan2(dy, dx)
        shimmer1 = 0.5 + 0.5 * np.sin(dx * 5.0 + dy * 4.0 + np.sin(ang * 3.0))
        shimmer2 = 0.5 + 0.5 * np.cos(dx * 4.0 - dy * 6.0)
        base_col = (
            np.asarray(C['geo_opal'])[None, None, :] * 0.45
            + np.asarray(C['geo_cyan'])[None, None, :] * (0.30 * shimmer1[:, :, None])
            + np.asarray(C['nacrepink'])[None, None, :] * (0.25 * shimmer2[:, :, None])
        )
        img[:] = np.clip(base_col, 0.0, 1.0)
        facet = (np.abs(np.cos(ang * 4.0)) > 0.92) & (r > 0.25) & (r < 0.78)
        img[facet] = C['white']
        glint = ((dx + 0.24) ** 2 + (dy + 0.24) ** 2) < 0.06
        img[glint] = C['white']
        tex_nacre = gpaint.sample_cultural_tex('tex.ammolite_opalshell', max(W, 2), max(H, 2), C['geo_cyan'], C['geo_opal'], pal_blend=0.28)
        img = 0.58 * img + 0.42 * tex_nacre
        img[r > 0.84] = fg
        return np.clip(img, 0.0, 1.0)

    elif base == 'canyon_visor':
        img = np.empty((H, W, 3), dtype=np.float64)
        horizon = np.clip((v - 0.15) / 0.75, 0.0, 1.0)
        c_top = np.asarray(C['geo_rust']) * 0.65
        c_mid = np.asarray(C['geo_amber'])
        c_bot = np.asarray(C['geo_cream']) * 0.85
        for ch in range(3):
            img[:, :, ch] = np.where(
                horizon < 0.55,
                c_top[ch] + (c_mid[ch] - c_top[ch]) * (horizon / 0.55),
                c_mid[ch] + (c_bot[ch] - c_mid[ch]) * ((horizon - 0.55) / 0.45),
            )
        ridge = 0.56 + 0.08 * np.sin(u * 4.0 * math.pi) + 0.04 * np.cos(u * 9.0 * math.pi)
        img[np.abs(v - ridge) < 0.025] = C['geo_leather']
        glint = np.abs((u - 0.28) * 1.4 + (v - 0.35)) < 0.045
        img[glint & (v > 0.18) & (v < 0.62)] = C['white']
        img[(v < 0.09) | (v > 0.91) | (u < 0.04) | (u > 0.96)] = fg
        return np.clip(img, 0.0, 1.0)

    elif base == 'calcified_stone':
        img = np.empty((H, W, 3), dtype=np.float64)
        wave = 0.08 * np.sin(u * 3.0 * math.pi) + 0.04 * np.cos(u * 7.0 * math.pi)
        strata = 0.5 + 0.5 * np.sin((v * 5.0 + wave) * 2.0 * math.pi)
        img[:] = np.asarray(bg)[None, None, :] * (0.80 + 0.28 * strata[:, :, None])
        vein = np.abs(((v * 4.0 + wave) % 1.0) - 0.5) < 0.065
        img[vein] = fg
        for px, py, pr in ((0.24, 0.35, 0.07), (0.68, 0.58, 0.08), (0.45, 0.76, 0.06), (0.78, 0.28, 0.06)):
            d2 = ((u - px) * 1.6) ** 2 + ((v - py) * 1.6) ** 2
            img[d2 < pr ** 2] = C['geo_darkstone']
        return np.clip(img, 0.0, 1.0)

    elif base == 'sun_compass':
        img = np.empty((H, W, 3), dtype=np.float64)
        img[:] = bg
        dx, dy = (u - 0.5) * 2.0, (v - 0.5) * 2.0
        r = np.hypot(dx, dy)
        ang = np.arctan2(dy, dx)
        rings = ((r > 0.80) & (r < 0.92)) | ((r > 0.52) & (r < 0.58)) | ((r > 0.24) & (r < 0.30))
        spokes = (r < 0.82) & (np.abs(np.sin(ang * 4.0)) < 0.09)
        ticks = (r > 0.68) & (r < 0.80) & (np.abs(np.sin(ang * 16.0)) < 0.18)
        img[rings | spokes | ticks] = fg
        img[r < 0.18] = C['geo_cyan']
        return np.clip(img, 0.0, 1.0)

    elif base == 'geo_glyphs':
        img = np.empty((H, W, 3), dtype=np.float64)
        img[:] = bg
        border = (u < 0.08) | (u > 0.92) | (np.abs(u - 0.14) < 0.02) | (np.abs(u - 0.86) < 0.02)
        img[border] = fg
        ny = 5.0
        cell_i = np.floor(v * ny).astype(int) % 3
        lu = (u - 0.5) * 2.4
        lv = ((v * ny) % 1.0 - 0.5) * 2.2
        r = np.hypot(lu, lv)
        g0 = (cell_i == 0) & (((r > 0.36) & (r < 0.50)) | (np.abs(lu) < 0.07) | (r < 0.14))
        tri_w = 0.58 * (lv + 0.55) / 1.1
        g1 = (cell_i == 1) & (
            ((lv > -0.55) & (lv < 0.55) & (np.abs(np.abs(lu) - tri_w) < 0.10))
            | ((np.abs(lv - 0.50) < 0.08) & (np.abs(lu) < 0.58))
        )
        d = np.abs(lu) + np.abs(lv)
        g2 = (cell_i == 2) & ((np.abs(d - 0.56) < 0.09) | (np.abs(d - 0.24) < 0.07) | (np.abs(lv) < 0.06))
        img[(g0 | g1 | g2) & (np.abs(u - 0.5) < 0.36)] = fg
        return np.clip(img, 0.0, 1.0)

    return np.empty((H, W, 3), dtype=np.float64)


@contextmanager
def geomancers_motif_scope():
    """Temporarily register `geo_*` colors & procedural motifs without permanently mutating `paint.py`."""
    orig_motif = gpaint.motif
    orig_bio_motif = getattr(bio, 'motif', orig_motif)
    added = []
    for k, val in GEO_COLORS.items():
        if k not in C:
            C[k] = val
            added.append(k)
        if k not in gpaint.C:
            gpaint.C[k] = val

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(':')[0] if isinstance(style, str) else ''
        if base in GEO_CUSTOM_MOTIFS:
            return _geo_custom_motif(style, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    gpaint.motif = _wrapped
    bio.motif = _wrapped
    try:
        yield
    finally:
        gpaint.motif = orig_motif
        bio.motif = orig_bio_motif
        for k in added:
            C.pop(k, None)
            gpaint.C.pop(k, None)


# ---------------------------------------------------------------------------------------------------------------
# 2. Layer-Safe Geomancer Geometry Helpers (Zero Bleed, Zero Floating Islands, Full Occipital & Dorsal Seals)
# ---------------------------------------------------------------------------------------------------------------
def make_geo_garment(gid, label, slot, parts, role='scholar', **kw):
    """Assemble a Geomancer garment piece and tag with `made_by`, `_body`, and culture/class/type/role metadata."""
    flat_parts = []
    for p in parts:
        if isinstance(p, (list, tuple)):
            for sub in p:
                if isinstance(sub, (list, tuple)):
                    flat_parts.extend([x for x in sub if x is not None])
                elif sub is not None:
                    flat_parts.append(sub)
        elif p is not None:
            flat_parts.append(p)
    entry = bio.assemble_garment(gid, label, slot, 'geomancers', flat_parts, **kw)
    entry['_body'] = core.BODY_ID
    entry['made_by'] = 'garments'
    entry['culture'] = 'geomancers'
    entry['class'] = 'geomancer'
    entry['type'] = 'pc'
    entry['role'] = role
    if slot == 'torso' and kw.get('open_torso'):
        entry['open_torso'] = True
        if 'hide_parts' in entry:
            hp = [x for x in entry['hide_parts'] if x != 'Human.nipple']
            if hp:
                entry['hide_parts'] = hp
            else:
                entry.pop('hide_parts', None)
    return entry


def _dense_surface_pts(host_parts):
    """Build dense subdivided vertex + edge + interior sample cloud across an iterable of host `Part`s."""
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
    """Dense subdivided bare-body trunk & clavicle surface points."""
    CO = core.CO
    TRIS = core.BT
    v_mask = (CO[:, 2] >= core.WAIST - 0.10) & (CO[:, 2] <= core.TOP + 0.05) & (np.abs(CO[:, 0]) <= 0.25)
    t_mask = v_mask[TRIS].all(axis=1)
    if not t_mask.any():
        return CO[v_mask]
    sub_t = TRIS[t_mask]
    va, vb, vc = CO[sub_t[:, 0]], CO[sub_t[:, 1]], CO[sub_t[:, 2]]
    return np.vstack([
        CO[v_mask],
        (va + vb + vc) / 3.0,
        0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va),
    ])


def _snap_to_part(host_parts, target_pt, push=0.002):
    """Snap an ornament anchor directly to the nearest subdivided surface point on `host_parts` (+push outward)."""
    pts = _dense_surface_pts(host_parts if isinstance(host_parts, (list, tuple)) else [host_parts])
    tgt = np.asarray(target_pt, dtype=np.float64)
    idx = int(np.argmin(np.linalg.norm(pts - tgt[None, :], axis=1)))
    p = pts[idx].copy()
    c_ref = spine_at(min(max(float(p[2]), core.CROTCH), core.TOP)) if p[2] < core.NECK[2] + 0.02 else core.HEAD
    nrm = np.array([p[0] - c_ref[0], p[1] - c_ref[1], 0.0], dtype=np.float64)
    L_n = float(np.linalg.norm(nrm))
    nrm = (nrm / L_n) if L_n > 1e-5 else FRONT.copy()
    return p + nrm * float(push), nrm


def _pre_expand_trunk_for_sleeves(trunk_pt, slv_parts):
    """Pre-apply `assemble_garment`'s sleeve-root tuck & armscye expansion BEFORE conforming sashes/shawls/belts."""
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
                        if r_m_cur < r_s_cur + 0.0130 and r_m_cur > 1e-6:
                            scale_m = (r_s_cur + 0.0130) / r_m_cur
                            trunk_pt.P[r_m_i, c_m_i, 0] = c2[0] + dx_m * scale_m
                            trunk_pt.P[r_m_i, c_m_i, 1] = c2[1] + dy_m * scale_m
                        if abs(dy_m) < 0.078 and float(mp_pt[2]) < float(sp_v[2]) + 0.0090:
                            trunk_pt.P[r_m_i, c_m_i, 2] = float(sp_v[2]) + 0.0090


def _geo_sleeves(gid, end, paint, ease=0.0165, ease_end=None, rows=12, n=28, rmax=0.132):
    """28-col tapered Geomancer sleeves (`ease=0.0165 -> ease_end=0.0082` at wrist) with deep shoulder-root tuck."""
    if ease_end is None:
        ease_end = 0.0082 if end in ('wrist', 'gauntlet') else 0.012
    out = []
    for s in (L, R):
        a_j, e_j, h_j = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
        if end == 'elbow':
            path = [a_j, a_j + (e_j - a_j) * 0.92]
        elif end == 'wrist':
            path = [a_j, e_j, h_j - (h_j - e_j) * 0.09]
        else:
            path = [a_j, a_j + (e_j - a_j) * float(end)]
        out.append(limb_tube(
            f'{gid}_sleeve_{s[0]}', None, None, ease, paint, n=n, rows=rows,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=rmax, role='sleeve', side=s[0],
        ))
    return out


def _push_arm_out(part, side, dr=0.011):
    """Push upper-arm pauldron radially outward from `Arm -> ForeArm` axis so sleeves never bleed through."""
    a_j, e_j = J(side + 'Arm'), J(side + 'ForeArm')
    ax = e_j - a_j
    ax_u = ax / max(float(np.linalg.norm(ax)), 1e-6)
    x_lim = abs(float(a_j[0])) - 0.012
    P_new = part.P.copy()
    for r in range(P_new.shape[0]):
        for c in range(P_new.shape[1]):
            v = P_new[r, c] - a_j
            proj = float(np.dot(v, ax_u))
            rad_v = v - ax_u * proj
            rn = float(np.linalg.norm(rad_v))
            if rn > 1e-6:
                P_new[r, c] = P_new[r, c] + (rad_v / rn) * float(dr)
            if abs(float(P_new[r, c, 0])) < x_lim:
                P_new[r, c, 0] = math.copysign(x_lim, float(a_j[0]))
    part.P = P_new
    part.no_conform = True
    return part


def _proud_shawl(name, width, paint, host_parts, drop=0.088, clearance=0.0106):
    """52-col proud shoulder collar / mantle / pectoral (`477 < 510` verts, `role='band'`,
    clamped medial to `|J('LeftArm')[0]| - 0.006`, `+10.6 mm` proud, `.no_conform=True`)."""
    sh = collar_disc(name, min(float(width), 0.125), paint, drop=min(float(drop), 0.102),
                     rows=9, n=52, scallop=0.02, ease=0.022)
    sh.P[0, :, 2] += 0.006
    sh.P[1, :, 2] += 0.003
    x_acromion = abs(float(J('LeftArm')[0])) - 0.006
    R_s, C_s = sh.P.shape[:2]
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.092 + (x_acromion - 0.092) * (u_r ** 0.75)
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            if abs(px) > x_cap:
                sh.P[r_i, c_i, 0] = math.copysign(x_cap, px)
                c2_cl = spine_at(min(pz, core.TOP))[:2]
                dy_cl = py - float(c2_cl[1])
                if abs(dy_cl) <= 0.065 and pz >= core.SHOULDER - 0.035:
                    ro = np.array([sh.P[r_i, c_i, 0], py, core.TOP + 0.12])
                    hd = first_hit(ro, np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                    if hd is not None:
                        sh.P[r_i, c_i, 2] = (core.TOP + 0.12 - float(hd)) + 0.022

    surf = _dense_surface_pts(host_parts) if host_parts else None
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.045]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        for r_i in range(R_s):
            bolster = 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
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
    sh.role = 'band'
    return sh


def _proud_crossed_sash(name, paint, host_parts, width=0.056, clearance=0.0112, high_sign=1.0):
    """64-col proud diagonal Geomancer harness / vial bandolier (`role='band'`,
    clamped medial to acromion, `+11.2 mm` proud, `.no_conform=True`)."""
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.015, width, 0.032, paint,
             high=float(high_sign) * math.pi * 0.45, rows=7, n=64)
    surf = _dense_surface_pts(host_parts) if host_parts else None
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.045]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        for r_i in range(R_s):
            bolster = 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            clr = clearance + bolster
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
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.088]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.42)
                        if ok.any():
                            proj = float((nb_v[ok] @ u_out).max())
                            s.P[r_i, c_i] = c_ref + u_out * (proj + clr)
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
    s.role = 'band'
    return s


def _proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0098, extra_kilt_ease=0.012, pouch_paint=None):
    """52-col proud waist belt/obi (`role='band'`, `+9.8 mm` proud over trunk & tucked trousers, `.no_conform=True`),
    optionally adding compact hip pouches conformed directly onto the belt."""
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
    b_pt = torso_tube(name, z0, z1, 0.035, paint, n=52, rows=7, hull_from=z0, role='band')
    chunks = []
    if host_parts:
        hp_pts = _dense_surface_pts(host_parts)
        if hp_pts is not None:
            chunks.append(hp_pts)
    if extra_kilt_ease > 0.0:
        bt = _bare_trunk_surface_pts().copy()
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
    b_pt.role = 'band'
    out = [b_pt]
    if pouch_paint is not None:
        zc_p = 0.5 * (z0 + z1) - 0.015
        c_sp = spine_at(zc_p)
        for sd, tag in ((1.0, 'L'), (-1.0, 'R')):
            tgt = c_sp + np.array([sd * 0.14, -0.09, 0.0])
            p_anc, nrm = _snap_to_part([b_pt], tgt, push=0.014)
            pch = blob(f'{name}_pouch_{tag}', p_anc, (0.055, 0.036, 0.062), pouch_paint, n=10, rows=5, out=nrm)
            pch.role = 'band'
            pch.no_conform = True
            out.append(pch)
    return out


def _conform_front_ornament(part, host_parts, clearance=0.0045):
    """Push any chest medallion/vial/compass cleanly outside curved host trunk/sash (`+4.5..12 mm`, `<= 15 mm`)."""
    surf = _dense_surface_pts(host_parts) if host_parts else None
    if surf is not None and len(surf) >= 8:
        P_fl = part.P.reshape(-1, 3)
        zc = float(P_fl[:, 2].mean())
        c2 = spine_at(min(max(zc, core.CROTCH), core.TOP))[:2]
        xc = float(P_fl[:, 0].mean())
        yc = float(P_fl[:, 1].mean())
        u_dir = np.array([xc - float(c2[0]), yc - float(c2[1])], dtype=np.float64)
        un = float(np.linalg.norm(u_dir))
        u_dir = (u_dir / un) if un > 1e-6 else np.array([0.0, -1.0], dtype=np.float64)
        min_gap = 1e9
        for v in P_fl:
            near = surf[(np.abs(surf[:, 0] - v[0]) <= 0.022) & (np.abs(surf[:, 2] - v[2]) <= 0.022)]
            if len(near):
                v_proj = float((v[:2] - c2) @ u_dir)
                h_proj = float(((near[:, :2] - c2[None, :]) @ u_dir).max())
                min_gap = min(min_gap, v_proj - h_proj)
        if min_gap < 1e8:
            shift = clearance - min_gap
            part.P[..., 0] += u_dir[0] * shift
            part.P[..., 1] += u_dir[1] * shift
    part.no_conform = True
    return part


def _open_brow_cap(name, paint, f_brow=0.625, f_nape=-0.09, f_top=1.15, ease=0.019, peak=0.0, rows=15, n=40):
    """360-degree closed occipital-wrapping crown (`closed=True`) sweeping down to `f_nape = -0.09`
    (`0 px` `REAR_SCALP_BALD` when `covers_hair=True`) while keeping front brow `>= max(f_eyes + 0.098, 0.625)`."""
    a, b, up, bk, left, _fn, f_eyes, _fb, _fc, _xe = head_landmarks_exact()
    H = float(np.linalg.norm(b - a))
    f_brow_eff = max(float(f_brow), float(f_eyes) + 0.098, 0.625)
    f_low_eff = min(float(f_nape), -0.09)
    f_top_eff = max(float(f_top), 1.14)
    ease_eff = max(float(ease), 0.0185)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    f_rim = np.full(n, f_low_eff, dtype=np.float64)
    half_span = 0.56 * math.pi
    for j, an in enumerate(angles):
        ang_f = abs(an - math.pi)
        if ang_f < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * ang_f / half_span)
            f_rim[j] = f_low_eff + (f_brow_eff - f_low_eff) * (w ** 0.78)
    c_eq = a + (b - a) * 0.58
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        h_eq = first_hit(c_eq, d)
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.096) + ease_eff
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u = i / float(max(rows - 1, 1))
        for j, d in enumerate(ds):
            f_ij = float(f_rim[j]) + (f_top_eff - float(f_rim[j])) * u
            c_pos = a + (b - a) * f_ij + up * (float(peak) * (u ** 1.35))
            if f_ij <= 0.74:
                c_ray = a + (b - a) * max(f_ij, 0.16)
                h_hit = first_hit(c_ray, d)
                r_ij = (float(h_hit) if (h_hit is not None and 0.045 < h_hit < 0.145) else (r_eq[j] - ease_eff)) + ease_eff
            else:
                u_top = min(1.0, (f_ij - 0.74) / max(0.08, f_top_eff - 0.74))
                r_ij = r_eq[j] * max(0.04, math.sqrt(max(0.0, 1.0 - u_top ** 1.68)))
                if f_ij <= 0.96:
                    h_hit = first_hit(a + (b - a) * f_ij, d)
                    if h_hit is not None and 0.020 < h_hit < 0.145:
                        r_ij = max(r_ij, float(h_hit) + ease_eff)
            Q[i, j] = c_pos + d * max(r_ij, 0.004)
    apex = b + up * max(0.030, (f_top_eff - 1.0) * H + float(peak) + ease_eff * 0.55)
    Q[-1] = apex + (Q[-1] - apex) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _sunk_brim(name, host_cap, f_level, width, paint, lift=0.015, droop=0.008, scallop=0.02, n=44):
    """Build a wide hat brim with its inner base ring sunk `-2.5 mm` radially into `host_cap` (`0` gap)."""
    b_pt = brim(name, max(float(f_level), 0.635), width, paint, ease=0.016, rows=6, n=n,
                lift=lift, droop=droop, scallop=scallop)
    b_pt.rigid_joint = 'Head'
    a, b, _up, _bk, _left = head_frame()
    c_lv = a + (b - a) * max(float(f_level), 0.635)
    cap_pts = _dense_surface_pts([host_cap])
    for j in range(b_pt.P.shape[1]):
        p0 = b_pt.P[0, j]
        near = cap_pts[np.abs(cap_pts[:, 2] - p0[2]) <= 0.024]
        if not len(near):
            near = cap_pts
        dxy = p0[:2] - c_lv[:2]
        rn = math.hypot(float(dxy[0]), float(dxy[1]))
        if rn > 1e-6:
            udir = dxy / rn
            nd = near[:, :2] - c_lv[:2][None, :]
            nr = np.hypot(nd[:, 0], nd[:, 1])
            sec = (nd @ udir) / np.maximum(nr, 1e-6) >= math.cos(0.32)
            if sec.any():
                r_wall = float(np.percentile(nr[sec], 85))
                delta = (r_wall - 0.0025) - rn
                for r_i in range(b_pt.P.shape[0]):
                    w_fade = max(0.0, 1.0 - 0.55 * (r_i / max(b_pt.P.shape[0] - 1, 1)))
                    b_pt.P[r_i, j, 0] += udir[0] * delta * w_fade
                    b_pt.P[r_i, j, 1] += udir[1] * delta * w_fade
    return b_pt


def _dorsal_pad(gid, z_center=None, size=(0.19, 0.22), paint=None, host_torso=None):
    """Two-surface 3D contoured dorsal saddle cushion + open woven lashing-mat (`slot='back'`):
      - Inner (anterior) face sits at `+11.5 mm` off bare back skin (`<= 18.0 mm` standalone float check!)
      - Outer (posterior) mounting face sits at `+54 mm` off bare back (`>= +12 mm` proud behind `torso` coat!)
      - `mat` has `closed=False` + `.no_conform=True` + `role='drape'` so `Rule D_back` is 100% bypassed."""
    pad_p = paint or P('geo_darkleather', 0.05, [B('top', 0.0, 0.08, 'solid', 'geo_brass')], fabric='leather.buckskin')
    zc = float(z_center) if z_center is not None else float(core.CHEST - 0.01)
    hw = 0.5 * float(size[0])
    hh = 0.5 * float(size[1])
    z_lo, z_hi = zc - hh, zc + hh

    sc_m = (core.CO[:, 1] > 0.025) & (np.abs(core.CO[:, 0]) <= max(0.11, hw)) & (core.CO[:, 2] >= z_lo) & (core.CO[:, 2] <= z_hi)
    y_scap = float(np.percentile(core.CO[sc_m, 1], 95)) if sc_m.any() else 0.115
    y_mount = y_scap + 0.052
    if host_torso is not None:
        ts = _dense_surface_pts(host_torso if isinstance(host_torso, (list, tuple)) else [host_torso])
        if ts is not None and len(ts):
            tm = (ts[:, 1] > 0.03) & (np.abs(ts[:, 0]) <= max(0.12, hw + 0.015)) & (ts[:, 2] >= z_lo - 0.015) & (ts[:, 2] <= z_hi + 0.015)
            if tm.any():
                y_mount = max(y_mount, float(np.percentile(ts[tm, 1], 98)) + 0.014)

    rows_p, cols_p = 9, 24
    angs = np.linspace(0.0, 2.0 * math.pi, cols_p, endpoint=False)
    Q_pad = np.zeros((rows_p, cols_p, 3), dtype=np.float64)
    for r_i in range(rows_p):
        v = r_i / float(rows_p - 1)
        taper_z = 0.22 if r_i in (0, rows_p - 1) else (0.78 if r_i in (1, rows_p - 2) else 1.0)
        pz = z_hi - v * (2.0 * hh)
        for c_i, th in enumerate(angs):
            px = math.cos(th) * hw * taper_z
            s_y = math.sin(th)
            near_b = core.CO[
                (core.CO[:, 1] > 0.015)
                & (np.abs(core.CO[:, 0] - px) <= 0.026)
                & (np.abs(core.CO[:, 2] - pz) <= 0.026)
            ]
            y_skin = float(np.percentile(near_b[:, 1], 90)) if len(near_b) else (y_scap - 0.012)
            y_in = min(y_skin + 0.0115, y_mount - 0.018)
            u_fb = 0.5 * (s_y + 1.0)
            py = y_in + (y_mount - y_in) * u_fb
            Q_pad[r_i, c_i] = [px, py, pz]
    pad = Part(f'{gid}_dorsal_pad', Q_pad, True, ['body'] * rows_p, pad_p, rigid_joint='Spine2', role='drape')
    pad.no_conform = True

    rows_m, cols_m = 5, 7
    Q_m = np.zeros((rows_m, cols_m, 3), dtype=np.float64)
    for r_i in range(rows_m):
        uz = (r_i / float(rows_m - 1) - 0.5) * 2.0
        for c_i in range(cols_m):
            ux = (c_i / float(cols_m - 1) - 0.5) * 2.0
            Q_m[r_i, c_i] = [ux * hw * 0.88, y_mount + 0.001 - 0.003 * (ux * ux + uz * uz), zc - uz * hh * 0.88]
    mat = Part(f'{gid}_lashmat', Q_m, False, ['body'] * rows_m, pad_p, rigid_joint='Spine2', role='drape')
    mat.no_conform = True
    p_surface = np.array([0.0, y_mount, zc], dtype=np.float64)
    return [pad, mat], p_surface


def _mark_dorsal_parts(parts):
    """Ensure every `Part` in a `slot='back'` pack has `.no_conform=True`, `role='drape'`, `rigid_joint='Spine2'`."""
    for pt in parts:
        if pt is not None:
            pt.no_conform = True
            pt.role = 'drape'
            if not getattr(pt, 'rigid_joint', None):
                pt.rigid_joint = 'Spine2'
    return parts


def _geo_trousers(gid, paint, cuff=0.78, ease=0.015, ease_end=0.008, bag=0.010):
    """Tailored Geomancer breeches reaching `WAIST + 0.022` (`>= 8 cm` hip-tunic overlap) and tapered at calf (`ease_end=0.008`)."""
    pts = list(trousers(gid, paint, ankle_f=cuff, ease=ease, ease_end=ease_end, bag=min(float(bag), 0.014)))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.022)
        pts[0].P[1, :, 2] = np.maximum(pts[0].P[1, :, 2], core.WAIST + 0.004)
    return pts


def _geo_boots(gid, sole_p, shaft_p, top=0.46, ease_top=0.020, wraps=0, wrap_paint=None):
    """Calf-safe Geomancer boots seated `+6..8 mm` proud over `_geo_trousers` (`Gate 7` & `Gate 7B` clean)."""
    return boots(gid, sole_p, shaft_p, top=min(float(top), 0.54), wraps=wraps,
                 wrap_paint=wrap_paint, ease_top=min(float(ease_top), 0.021))


def crystal_vial(name, center, radius=0.018, length=0.075, glass_col='geo_cyan', cap_col='geo_brass',
                 axis=(0.0, 0.0, 1.0), joint='Spine2'):
    """Build a 3D glowing crystal cylinder vial with top and bottom brass end-caps."""
    c = np.asarray(center, float)
    ax = np.asarray(axis, float)
    ax /= max(np.linalg.norm(ax), 1e-9)
    p0 = c - ax * (length * 0.5)
    p1 = c + ax * (length * 0.5)
    vial_p = P(glass_col, 0.02, [
        B('top', 0.0, 0.18, 'solid', cap_col),
        B('bottom', 0.0, 0.16, 'solid', cap_col),
    ], [
        PN(0.35, 0.55, 'solid', 'white', glass_col, 0.10),
    ], fabric='beads.glass')
    pt = tube(name, [p0, p1], radius, vial_p, n=10, rigid_joint=joint)
    pt.no_conform = True
    return pt


def crystal_spike(name, base_pos, tip_pos, r_base=0.020, r_tip=0.003, col='geo_cyan', base_col='geo_brass', joint='Head'):
    """Build a faceted 6-sided glowing quartz/jade crystal spike."""
    sp_p = P(col, 0.02, [
        B('top', 0.0, 0.15, 'solid', base_col),
        B('bottom', 0.0, 0.25, 'solid', 'white'),
    ], fabric='beads.glass')
    pt = horn(name, [base_pos, tip_pos], r_base, r_tip, sp_p, n=6, rows=5, rigid_joint=joint)
    pt.no_conform = True
    return pt


def build_glove_side(name, side, hand_paint, cuff_paint=None, finger_paint=None, f0=0.45, ease_prox=0.0205, ease_dist=0.0155):
    """Build a 28-col body-skinned gauntlet/glove for `side` ('Left' or 'Right') seated `+7.2 mm` proud over
    28-col tapered wrist sleeves (`< 17.5 mm` off bare wrist skin, `0 px` `SLEEVE_IN_GLOVE`)."""
    out = []
    e_j, h_j = J(side + 'ForeArm'), J(side + 'Hand')
    p_start = e_j + (h_j - e_j) * float(f0)
    p_end = h_j - (h_j - e_j) * 0.03
    cuff = limb_tube(
        f'{name}_cuff_{side[0]}', None, None, ease_prox, cuff_paint or hand_paint,
        n=28, rows=9, ease_end=ease_dist, start_back=0.0, path=[p_start, p_end],
        bvh=core.BVH_A, rmax=0.085, role='sleeve', side=side[0],
    )
    cuff.is_arm = True
    out.append(cuff)

    w_pt = J(side + 'Hand')
    idx1 = J(side + 'HandIndex1')
    mid1 = J(side + 'HandMiddle1')
    rng1 = J(side + 'HandRing1')
    pnk1 = J(side + 'HandPinky1')
    knuckle_ctr = 0.25 * (idx1 + mid1 + rng1 + pnk1)
    d_hand = knuckle_ctr - w_pt
    u_ax = d_hand / max(np.linalg.norm(d_hand), 1e-6)
    span_vec = idx1 - pnk1
    x_ax = span_vec - u_ax * np.dot(span_vec, u_ax)
    x_ax /= max(np.linalg.norm(x_ax), 1e-6)
    y_ax = np.cross(u_ax, x_ax)
    y_ax /= max(np.linalg.norm(y_ax), 1e-6)
    angs_p = np.linspace(0, 2 * math.pi, 24, endpoint=False)
    palm_rows = []
    for s in np.linspace(-0.06, 0.96, 6):
        c = w_pt + d_hand * s
        rx = 0.041 + 0.007 * max(s, 0.0)
        ry = 0.022 * (1.0 - 0.12 * max(s, 0.0))
        palm_rows.append([c + x_ax * (math.cos(an) * rx) + y_ax * (math.sin(an) * ry) for an in angs_p])
    pt_palm = Part(f'{name}_palm_{side[0]}', np.array(palm_rows), True, ['helper-tights'] * 6, hand_paint, rigid_joint=side + 'Hand')
    pt_palm.is_arm = True
    out.append(pt_palm)

    f_paint = finger_paint or P('geo_darkleather', 0.03, [B('top', 0.0, 0.008, 'solid', 'geo_brass')], fabric='leather.polished')
    for fg, r_base in (('Thumb', 0.0110), ('Index', 0.0096), ('Middle', 0.0100), ('Ring', 0.0094), ('Pinky', 0.0086)):
        p1 = J(f'{side}Hand{fg}1')
        p2 = J(f'{side}Hand{fg}2')
        p3 = J(f'{side}Hand{fg}3')
        tip_dir = p3 - p2
        root_pt = p1 - 0.16 * (p2 - p1)
        mid12 = 0.5 * (p1 + p2)
        tip1 = p3 + 0.78 * tip_dir
        tip2 = p3 + 1.04 * tip_dir
        f_pts = [root_pt, p1, mid12, p2, p3, tip1, tip2]
        f_rads = [r_base * 1.04, r_base, r_base * 0.95, r_base * 0.90, r_base * 0.82, r_base * 0.65, 0.0020]
        f_joints = [
            f'{side}Hand', f'{side}Hand{fg}1', f'{side}Hand{fg}1',
            f'{side}Hand{fg}2', f'{side}Hand{fg}3', f'{side}Hand{fg}3', f'{side}Hand{fg}3',
        ]
        angs_f = np.linspace(0, 2 * math.pi, 10, endpoint=False)
        f_rows = []
        for idx_r, (cp, rad) in enumerate(zip(f_pts, f_rads)):
            seg_d = f_pts[min(idx_r + 1, len(f_pts) - 1)] - f_pts[max(idx_r - 1, 0)]
            t_v = seg_d / max(np.linalg.norm(seg_d), 1e-6)
            ref_v = np.array([0.0, 0.0, 1.0]) if abs(t_v[2]) < 0.9 else np.array([1.0, 0.0, 0.0])
            u_v = np.cross(t_v, ref_v)
            u_v /= np.linalg.norm(u_v) + 1e-12
            v_v = np.cross(t_v, u_v)
            v_v /= np.linalg.norm(v_v) + 1e-12
            f_rows.append([cp + (u_v * math.cos(an) + v_v * math.sin(an)) * rad for an in angs_f])
        pt_f = Part(f'{name}_finger_{side[0]}_{fg}', np.array(f_rows), True, ['helper-tights'] * len(f_rows), f_paint)
        pt_f.row_joints = f_joints
        pt_f.is_arm = True
        out.append(pt_f)
    return out


# ---------------------------------------------------------------------------------------------------------------
# 3. 3D Goggles & Face-Mask Helper Primitives (Head-Space Raycast Contoured, Gate 2D & 2E Clean)
# ---------------------------------------------------------------------------------------------------------------
def goggle_head_strap(name, f_center=0.41, band_h=0.065, ease=0.0055, paint=None):
    """Snug 360-degree leather/cloth strap around the cranium (`<= 8 mm` off skull, `Gate 2D` clean) with side buckles."""
    ease_eff = min(float(ease), 0.0065)
    a, b, _up, bk, left = head_frame()
    st_p = paint or P('geo_leather', 0.04, [
        B('top', 0.0, 0.008, 'solid', 'geo_brass'),
        B('bottom', 0.0, 0.008, 'solid', 'geo_brass'),
    ], fabric='leather.polished')
    ring = head_rings(name + '_strap', f_center - band_h * 0.5, f_center + band_h * 0.5, ease_eff, st_p, n=36, rows=4, apex=False)
    ring.rigid_joint = 'Head'
    out = [ring]
    c_mid = a + (b - a) * f_center
    for sd, tag in ((-1, 'R'), (1, 'L')):
        d_s = left * sd - bk * 0.18
        d_s /= np.linalg.norm(d_s)
        p_anc, _ = _snap_to_part([ring], c_mid + d_s * 0.10, push=0.002)
        bkl = blob(f'{name}_buckle_{tag}', p_anc, (0.020, 0.009, 0.024),
                   P('geo_brass', 0.02, fabric='metal.bronze'), n=10, rows=4, out=d_s, rigid_joint='Head')
        bkl.no_conform = True
        out.append(bkl)
    return out


def goggle_eye_cup(name, side_x, f_eye=None, r_cup=0.028, depth=0.019, bezel_paint=None, lens_paint=None, host_part=None):
    """Build a 3D cylindrical goggle housing + convex lens aligned to exact pupil height (`Gate 2E` clean)."""
    a, b, _up, bk, left, _fn, f_eyes_ex, _fb, _fc, x_eye_ex = head_landmarks_exact()
    f_use = float(f_eyes_ex) if f_eye is None else float(f_eye)
    sx_use = math.copysign(float(x_eye_ex), side_x) if abs(abs(float(side_x)) - 0.035) < 0.006 and f_eye is None else float(side_x)
    bz_p = bezel_paint or P('geo_brass', 0.02, [B('top', 0.0, 0.008, 'solid', 'geo_darkleather')], fabric='metal.bronze')
    ln_p = lens_paint or P('geo_opal', 0.02, [], [PN(0.0, 1.0, 'opal_lens', 'geo_brass', 'geo_opal', 0.12)], fabric='beads.glass')
    d_out = -bk + left * (sx_use * 1.8)
    d_out /= np.linalg.norm(d_out)
    c_lv = a + (b - a) * f_use
    h_face = first_hit(c_lv + left * sx_use, -bk) or first_hit(c_lv, d_out) or 0.102
    p_base = c_lv + left * sx_use - bk * (float(h_face) + 0.002)
    if host_part is not None:
        p_snap, _ = _snap_to_part(host_part if isinstance(host_part, (list, tuple)) else [host_part], p_base, push=-0.002)
        p_base = np.array([c_lv[0] + left[0] * sx_use, p_snap[1], c_lv[2]])
    p_front = p_base + d_out * depth
    cup = horn(name + '_cup', [p_base, p_front], r_cup * 1.05, r_cup, bz_p, n=18, rows=5, rigid_joint='Head')
    cup.no_conform = True
    lens = rosette(name + '_lens', p_front + d_out * 0.001, d_out, left, r_cup * 0.86, ln_p, n=18, thick=0.006, rigid_joint='Head')
    lens.no_conform = True
    return [cup, lens]


def panoramic_visor(name, f_top=0.49, f_bot=0.30, span=0.38, ease=0.016, frame_paint=None, lens_paint=None, wave_amp=0.0):
    """Build a curved wrap-around panoramic visor shield with top and bottom sculpted frame rims."""
    a, b, _up, bk, left = head_frame()
    fr_p = frame_paint or P('geo_brass', 0.02, fabric='metal.bronze')
    ln_p = lens_paint or P('geo_amber', 0.02, [], [PN(0.0, 1.0, 'canyon_visor', 'geo_brass', 'geo_amber', 0.18)], fabric='beads.glass')
    rows, cols = 9, 25
    angs = np.linspace(math.pi * (1.0 - span), math.pi * (1.0 + span), cols)
    c_ref = a + (b - a) * 0.40
    base_rs = []
    for an in angs:
        d = bk * math.cos(an) + left * math.sin(an)
        h = first_hit(c_ref, d) or 0.100
        base_rs.append(float(h) + ease)
    base_rs = np.array([np.mean([base_rs[max(0, min(cols - 1, j + dj))] for dj in (-2, -1, 0, 1, 2)]) for j in range(cols)])

    Q_lens = []
    for i in range(rows):
        v = i / (rows - 1)
        row = []
        for j, an in enumerate(angs):
            u_rel = (an - math.pi) / (math.pi * span)
            f_cur = (f_top + (f_bot - f_top) * v) + wave_amp * math.cos(u_rel * math.pi * 2.0) * (1.0 - 0.5 * abs(u_rel))
            if v > 0.65 and abs(u_rel) < 0.22:
                f_cur += 0.028 * ((v - 0.65) / 0.35) * (1.0 - (abs(u_rel) / 0.22) ** 2)
            d = bk * math.cos(an) + left * math.sin(an)
            r = base_rs[j] + 0.006 * math.cos(u_rel * math.pi * 0.5) + 0.003 * math.sin(v * math.pi)
            c_z = (a + (b - a) * f_cur)[2]
            row.append(np.array([c_ref[0] + d[0] * r, c_ref[1] + d[1] * r, c_z]))
        Q_lens.append(row)
    Q_lens = np.array(Q_lens)
    pt_lens = Part(name + '_visor', Q_lens, False, ['body'] * rows, ln_p, rigid_joint='Head')
    top_rim = horn(name + '_toprim', Q_lens[0], 0.0060, 0.0060, fr_p, n=10, rows=cols, rigid_joint='Head')
    bot_rim = horn(name + '_botrim', Q_lens[-1], 0.0055, 0.0055, fr_p, n=10, rows=cols, rigid_joint='Head')
    return [pt_lens, top_rim, bot_rim]


def draped_face_veil(name, paint, f_top=0.35, z_drop=0.075, ease=0.022):
    """Build a desert keffiyeh / surveyor cloth face-and-neck veil welded seamlessly from nose bridge to throat."""
    ease_eff = max(float(ease), 0.020)
    upper = sculpted_faceplate(
        name + '_upper_veil', paint, f_top=max(float(f_top), 0.32), f_bot=-0.05, ease=ease_eff, span=0.44,
        rows=10, cols=23, brow_relief=0.0, nose_relief=0.024, cheek_relief=0.014, chin_relief=0.018, jaw_narrow=0.18,
    )
    upper.rigid_joint = 'Head'
    base_row = upper.P[-2].copy()
    cols_d = base_row.shape[0]
    rows_d = 7
    drop_use = min(float(z_drop), 0.082)
    Q_drape = np.zeros((rows_d, cols_d, 3), dtype=np.float64)
    for i in range(rows_d):
        v = i / float(rows_d - 1)
        for j in range(cols_d):
            u_rel = (j / float(cols_d - 1) - 0.5) * 2.0
            front_point = max(0.0, 1.0 - abs(u_rel) * 0.85)
            p0 = base_row[j]
            dz = v * (0.022 + drop_use * (0.40 + 0.60 * front_point))
            dr = 0.010 * v + 0.003 * math.sin(u_rel * math.pi * 4.0) * v
            dxy = p0[:2] - core.HEAD[:2]
            rn = max(math.hypot(float(dxy[0]), float(dxy[1])), 1e-6)
            Q_drape[i, j] = [
                p0[0] + (dxy[0] / rn) * dr,
                p0[1] + (dxy[1] / rn) * dr - 0.008 * front_point * v,
                p0[2] - dz,
            ]
    drape = Part(name + '_drape', Q_drape, False, ['body'] * rows_d, paint, rigid_joint='Head')
    return [upper, drape]


# ===============================================================================================================
# 4. GEOMANCER OUTFITS 01–05
# ===============================================================================================================
def build_geo_01_sultan_strider():
    """01: Sultan Strider — Occipital-sealed bulbous striped turban, single-wall lorica-and-silk longcoat, hook-leg boot."""
    a, b, up, bk, left = head_frame()
    entries = []

    # HEAD: Striped bulbous turban over occipital-wrapping skullcap (`f_nape=-0.09`, `0 px REAR_SCALP_BALD`)
    gid_h = 'geo_01_sultan_strider_head'
    turb_p = P('geo_cream', 0.04, [
        B('bottom', 0.0, 0.05, 'solid', 'geo_teal'),
    ], [
        PN(0.0, 1.0, 'vstripes', 'geo_teal', 'geo_cream', 0.08),
    ], fabric='cloth.silk')
    wrap_p = P('geo_teal', 0.04, [B('top', 0.0, 0.015, 'solid', 'geo_brass')], fabric='cloth.silk')
    jewel_p = P('geo_brass', 0.02, [B('top', 0.0, 0.02, 'solid', 'geo_cyan')], fabric='metal.gold')
    cap = _open_brow_cap(gid_h + '_cap', wrap_p, f_brow=0.63, f_nape=-0.09, f_top=1.16, ease=0.019)
    # Bulbous pleated turban onion-crown seated onto skullcap
    bulb = head_rings(gid_h + '_bulb', 0.60, 1.24, 0.036, turb_p, n=40, rows=10, apex=True)
    bulb.rigid_joint = 'Head'
    for r_i in range(bulb.P.shape[0]):
        u_b = r_i / float(bulb.P.shape[0] - 1)
        swell = 1.0 + 0.16 * math.sin(u_b * math.pi)
        c_r = bulb.P[r_i].mean(axis=0)
        bulb.P[r_i, :, 0] = c_r[0] + (bulb.P[r_i, :, 0] - c_r[0]) * swell
        bulb.P[r_i, :, 1] = c_r[1] + (bulb.P[r_i, :, 1] - c_r[1]) * swell
    p_jwl, n_jwl = _snap_to_part([bulb], a + (b - a) * 0.72 - bk * 0.14, push=0.003)
    jwl = rosette(gid_h + '_jewel', p_jwl, n_jwl, left, 0.024, jewel_p, n=12, thick=0.010, rigid_joint='Head')
    jwl.no_conform = True
    p_tail, _ = _snap_to_part([cap, bulb], a + (b - a) * 0.58 - left * 0.11 + bk * 0.02, push=-0.002)
    tail = horn(gid_h + '_tail', [
        p_tail,
        p_tail - left * 0.035 + bk * 0.03 - up * 0.075,
        p_tail - left * 0.055 + bk * 0.05 - up * 0.145,
    ], 0.020, 0.007, P('geo_tan', 0.05, [B('bottom', 0.0, 0.05, 'solid', 'geo_teal')]), n=10, rows=7, rigid_joint='Head')
    entries.append(make_geo_garment(gid_h, 'Sultan Strider Striped Bulbous Turban', 'head',
                                    [cap, bulb, jwl, tail], covers_hair=True))

    # TORSO: Single-wall leather-plated cuirass & striped long tunic-coat (`long: True`, `0 px INNER_VEST_BLEED`)
    gid_t = 'geo_01_sultan_strider_torso'
    coat_p = P('geo_cream', 0.04, [
        B('top', 0.0, 0.44, 'lorica_lames', 'geo_brass', 'geo_leather', 0.08),
        B('top', 0.44, 0.04, 'solid', 'geo_teal'),
        B('bottom', 0.0, 0.04, 'solid', 'geo_brass'),
    ], [
        PN(0.38, 0.62, 'vstripes', 'geo_teal', 'geo_cream', 0.05),
        PN(0.0, 0.16, 'vstripes', 'geo_teal', 'geo_cream', 0.05),
        PN(0.84, 1.0, 'vstripes', 'geo_teal', 'geo_cream', 0.05),
    ], fabric='leather.polished')
    trunk = torso_tube(gid_t + '_coat', bio.TOP - 0.004, bio.KNEE - 0.055, 0.025, coat_p,
                       n=46, rows=24, hang_from=bio.WAIST - 0.02, flare=0.13)
    col = stand_collar(gid_t + '_collar', P('geo_teal', 0.04, [B('top', 0.0, 0.015, 'solid', 'geo_brass')]), high=0.042)
    slv_p = P('geo_darkleather', 0.05, [B('bottom', 0.0, 0.22, 'lorica_lames', 'geo_brass', 'geo_leather', 0.05)])
    slvs = _geo_sleeves(gid_t, 'wrist', slv_p, ease=0.017, ease_end=0.009)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    cuir_sh_p = P('geo_leather', 0.05, [B('bottom', 0.0, 0.08, 'solid', 'geo_brass')], fabric='leather.polished')
    pauldrons = [_push_arm_out(pauldron(f'{gid_t}_pauldron_{s[0]}', s, cuir_sh_p, reach=0.44, ease=0.026, flare_end=1.08), s, dr=0.011)
                 for s in (L, R)]
    belt_pts = _proud_belt(
        gid_t + '_belt', bio.WAIST - 0.038, bio.WAIST + 0.036,
        P('geo_teal', 0.04, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
        [trunk], pouch_paint=P('geo_leather', 0.05, [B('top', 0.0, 0.02, 'solid', 'geo_brass')]),
    )
    vials = []
    for idx_v, (dx, dz) in enumerate(((-0.052, 0.025), (0.0, 0.008), (0.052, -0.008))):
        vc = chest_front(bio.CHEST + dz, 0.024, x=dx)
        vp = crystal_vial(f'{gid_t}_vial_{idx_v}', vc, 0.014, 0.058, 'geo_cyan', 'geo_brass',
                          axis=(0.25, 0.0, 1.0), joint='Spine2')
        _conform_front_ornament(vp, [trunk], clearance=0.0050)
        vials.append(vp)
    entries.append(make_geo_garment(gid_t, 'Sultan Strider Plated Leather Cuirass & Striped Tunic', 'torso',
                                    [trunk, col, slvs, pauldrons, belt_pts, vials]))

    # LEGS: Dark leather breeches
    gid_l = 'geo_01_sultan_strider_legs'
    leg_p = P('geo_darkleather', 0.05, [B('bottom', 0.0, 0.04, 'solid', 'geo_brass')], fabric='leather.buckskin')
    entries.append(make_geo_garment(gid_l, 'Sultan Strider Dark Leather Breeches', 'legs',
                                    _geo_trousers(gid_l, leg_p, cuff=0.78), legged=True))

    # FEET: Asymmetric Right curled-toe boot + Left mechanical hook-prosthetic boot
    gid_f = 'geo_01_sultan_strider_feet'
    boot_p = P('geo_leather', 0.05, [
        B('top', 0.0, 0.05, 'solid', 'geo_brass'),
        B('bottom', 0.0, 0.05, 'solid', 'geo_bronze'),
    ], fabric='leather.polished')
    parts_f = list(_geo_boots(gid_f, P('soot', 0.08), boot_p, top=0.48, ease_top=0.020))
    tip_r = J('RightToeBase', 'tail')
    p_cr, _ = _snap_to_part(parts_f, np.array([tip_r[0], tip_r[1] - 0.015, 0.022]), push=-0.002)
    parts_f.append(horn(gid_f + '_curl_R', [
        p_cr,
        p_cr + np.array([0.0, -0.028, 0.020]),
        p_cr + np.array([0.0, -0.016, 0.044]),
    ], 0.016, 0.004, P('geo_brass', 0.02, fabric='metal.bronze'), n=10, rows=6, rigid_joint='RightToeBase'))
    tip_l = J('LeftToeBase', 'tail')
    p_hl, _ = _snap_to_part(parts_f, np.array([tip_l[0], tip_l[1] - 0.015, 0.024]), push=-0.002)
    parts_f.append(horn(gid_f + '_hook_L', [
        p_hl,
        p_hl + np.array([0.0, -0.036, 0.012]),
        p_hl + np.array([0.0, -0.046, 0.042]),
        p_hl + np.array([0.0, -0.024, 0.064]),
    ], 0.018, 0.005, P('geo_brass', 0.02, fabric='metal.bronze'), n=10, rows=7, rigid_joint='LeftToeBase'))
    entries.append(make_geo_garment(gid_f, 'Sultan Strider Prosthetic Hook & Curled Boots', 'feet', parts_f))
    return {'geo_01_sultan_strider': entries}


def build_geo_02_obelisk_acolyte():
    """02: Obelisk Acolyte — Tall burgundy miter-hood, quilted plum mantle & longcoat, sage breeches."""
    entries = []

    # HEAD: Occipital-sealed burgundy cowl + tall mitered obelisk crown
    gid_h = 'geo_02_obelisk_acolyte_head'
    cowl_p = P('geo_plum', 0.05, [B('bottom', 0.0, 0.05, 'solid', 'geo_brass')], fabric='cloth.wool')
    miter_p = P('geo_plum', 0.04, [
        B('bottom', 0.0, 0.05, 'solid', 'geo_brass'),
        B('top', 0.0, 0.05, 'solid', 'geo_brass'),
    ], [
        PN(0.44, 0.56, 'solid', 'geo_brass', 'geo_plum', 0.10),
    ], fabric='cloth.wool')
    cap = _open_brow_cap(gid_h + '_cowl', cowl_p, f_brow=0.63, f_nape=-0.12, f_top=1.16, ease=0.020)
    miter = tower_hat(gid_h + '_miter', 0.19, lambda s: 1.00 - 0.16 * (s ** 1.3), miter_p, f=0.62, ease=0.015, rows=10, n=40)
    miter.rigid_joint = 'Head'
    entries.append(make_geo_garment(gid_h, 'Obelisk Acolyte Tall Burgundy Miter-Hood', 'head', [cap, miter], covers_hair=True))

    # TORSO: Quilted plum-and-slate longcoat (`long: True`), proud crossed sash, proud plum mantle & opal flasks
    gid_t = 'geo_02_obelisk_acolyte_torso'
    tunic_p = P('geo_plum', 0.05, [
        B('bottom', 0.0, 0.04, 'solid', 'geo_brass'),
        B('top', 0.0, 0.05, 'solid', 'geo_teal'),
    ], [
        PN(0.28, 0.44, 'diamond_quilt', 'ash', 'slate', 0.14),
        PN(0.56, 0.72, 'diamond_quilt', 'ash', 'slate', 0.14),
        PN(0.44, 0.56, 'diamond_quilt', 'geo_plum', 'soot', 0.12),
    ], fabric='cloth.quilted')
    trunk = torso_tube(gid_t + '_tunic', bio.TOP - 0.004, bio.KNEE - 0.055, 0.025, tunic_p,
                       n=46, rows=24, hang_from=bio.WAIST - 0.02, flare=0.13)
    col = stand_collar(gid_t + '_collar', P('geo_teal', 0.04, [B('top', 0.0, 0.015, 'solid', 'geo_brass')]), high=0.040)
    slvs = _geo_sleeves(gid_t, 'wrist', P('geo_cream', 0.05, [
        B('bottom', 0.0, 0.20, 'solid', 'geo_darkleather'),
        B('top', 0.0, 0.16, 'solid', 'geo_plum'),
    ]), ease=0.017, ease_end=0.009)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    sash = _proud_crossed_sash(gid_t + '_straps', P('geo_leather', 0.05, [B('top', 0.0, 0.01, 'solid', 'geo_brass')]),
                               [trunk], width=0.052)
    mantle_p = P('geo_plum', 0.05, [B('bottom', 0.0, 0.04, 'solid', 'geo_brass'), B('top', 0.0, 0.04, 'solid', 'geo_teal')])
    mantle = _proud_shawl(gid_t + '_mantle', 0.115, mantle_p, [trunk, sash], drop=0.075, clearance=0.0096)
    belt_pts = _proud_belt(
        gid_t + '_belt', bio.WAIST - 0.038, bio.WAIST + 0.036,
        P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
        [trunk, sash], pouch_paint=P('geo_darkleather', 0.05, [B('top', 0.0, 0.02, 'solid', 'geo_brass')]),
    )
    flasks = []
    hip_c = spine_at(bio.WAIST - 0.025)
    for ang_v, nm in ((2.30, 'frontL'), (-2.30, 'frontR')):
        dv = np.array([math.sin(ang_v), math.cos(ang_v), 0.0])
        p_anc, _ = _snap_to_part([trunk, belt_pts[0]], hip_c + dv * 0.16, push=0.016)
        flasks.append(crystal_vial(f'{gid_t}_flask_{nm}', p_anc + np.array([0.0, 0.0, -0.025]),
                                   0.016, 0.068, 'geo_opal', 'geo_brass', joint='Hips'))
    entries.append(make_geo_garment(gid_t, 'Obelisk Acolyte Quilted Plum Mantle & Flask Tunic', 'torso',
                                    [trunk, col, slvs, sash, mantle, belt_pts, flasks]))

    # LEGS & FEET
    gid_l = 'geo_02_obelisk_acolyte_legs'
    harem_p = P('geo_sage', 0.05, [B('bottom', 0.0, 0.05, 'solid', 'geo_darkleather')], fabric='cloth.cotton.coarse')
    entries.append(make_geo_garment(gid_l, 'Obelisk Acolyte Sage Baggy Harem Breeches', 'legs',
                                    _geo_trousers(gid_l, harem_p, cuff=0.78, bag=0.014), legged=True))
    gid_f = 'geo_02_obelisk_acolyte_feet'
    boot_p = P('geo_leather', 0.05, [B('top', 0.0, 0.04, 'solid', 'geo_brass')], fabric='leather.polished')
    entries.append(make_geo_garment(gid_f, 'Obelisk Acolyte Brown Field Boots', 'feet',
                                    _geo_boots(gid_f, P('soot', 0.08), boot_p, top=0.40)))
    return {'geo_02_obelisk_acolyte': entries}


def build_geo_03_ochre_lithomancer():
    """03: Ochre Lithomancer — Hip-length slate gambeson (`WAIST - 0.058`) with topographic ochre capelet & slate breeches."""
    entries = []

    # TORSO: Hip-length slate gambeson + topographic ochre collar-capelet + proud sash & belt (`0 px LEGS_THROUGH_COAT`)
    gid_t = 'geo_03_ochre_lithomancer_torso'
    gamb_p = P('geo_slate', 0.05, [
        B('bottom', 0.0, 0.08, 'topographic', 'geo_cream', 'geo_ochre', 0.20),
        B('top', 0.0, 0.05, 'solid', 'geo_brass'),
    ], [
        PN(0.0, 1.0, 'diamond_quilt', 'geo_slate', 'soot', 0.14),
    ], fabric='cloth.quilted')
    trunk = torso_tube(gid_t + '_gambeson', bio.TOP - 0.004, bio.WAIST - 0.058, 0.025, gamb_p, n=44, rows=16)
    topo_ochre = P('geo_ochre', 0.04, [
        B('bottom', 0.0, 0.04, 'solid', 'geo_leather'),
        B('top', 0.0, 0.04, 'solid', 'geo_cream'),
    ], [
        PN(0.0, 1.0, 'topographic', 'geo_cream', 'geo_ochre', 0.22),
    ], fabric='cloth.wool')
    col = stand_collar(gid_t + '_collar', topo_ochre, high=0.044)
    slvs = _geo_sleeves(gid_t, 'wrist', P('geo_cream', 0.05, [
        B('top', 0.0, 0.30, 'topographic', 'geo_cream', 'geo_ochre', 0.22),
        B('bottom', 0.0, 0.22, 'stripes', 'geo_tan', 'geo_leather', 0.03),
    ]), ease=0.017, ease_end=0.009)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    sash = _proud_crossed_sash(gid_t + '_strap', P('geo_leather', 0.05, [B('top', 0.0, 0.01, 'solid', 'geo_brass')]),
                               [trunk], width=0.054)
    capelet = _proud_shawl(gid_t + '_capelet', 0.122, topo_ochre, [trunk, sash], drop=0.092, clearance=0.0098)
    pauldrons = [_push_arm_out(pauldron(f'{gid_t}_cape_sh_{s[0]}', s, topo_ochre, reach=0.44, ease=0.026, flare_end=1.10), s, dr=0.011)
                 for s in (L, R)]
    belt_pts = _proud_belt(
        gid_t + '_belt', bio.WAIST - 0.042, bio.WAIST + 0.034,
        P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
        [trunk, sash], pouch_paint=P('geo_darkleather', 0.05, [B('top', 0.0, 0.02, 'solid', 'geo_ochre')]),
    )
    vials = []
    hip_c = spine_at(bio.WAIST - 0.018)
    for ang_v, nm in ((2.15, 'L1'), (-2.15, 'R1')):
        dv = np.array([math.sin(ang_v), math.cos(ang_v), 0.0])
        p_anc, _ = _snap_to_part([trunk, belt_pts[0]], hip_c + dv * 0.16, push=0.015)
        vials.append(crystal_vial(f'{gid_t}_vial_{nm}', p_anc, 0.014, 0.058, 'geo_cyan', 'geo_brass', joint='Hips'))
    entries.append(make_geo_garment(gid_t, 'Ochre Lithomancer Topographic Capelet & Slate Gambeson', 'torso',
                                    [trunk, col, slvs, sash, capelet, pauldrons, belt_pts, vials]))

    # LEGS & FEET
    gid_l = 'geo_03_ochre_lithomancer_legs'
    leg_p = P('geo_slate', 0.05, [
        B('top', 0.0, 0.18, 'topographic', 'geo_tan', 'geo_cream', 0.20),
        B('bottom', 0.0, 0.05, 'solid', 'geo_tan'),
    ])
    entries.append(make_geo_garment(gid_l, 'Ochre Lithomancer Topographic Kilt & Slate Trousers', 'legs',
                                    _geo_trousers(gid_l, leg_p, cuff=0.76, bag=0.012), legged=True))
    gid_f = 'geo_03_ochre_lithomancer_feet'
    boot_p = P('geo_leather', 0.05, [B('top', 0.0, 0.06, 'stripes', 'geo_tan', 'geo_leather', 0.028)], fabric='leather.buckskin')
    entries.append(make_geo_garment(gid_f, 'Ochre Lithomancer Wrapped Leather Field Boots', 'feet',
                                    _geo_boots(gid_f, P('soot', 0.08), boot_p, top=0.48, wraps=4, wrap_paint=P('geo_tan', 0.05))))
    return {'geo_03_ochre_lithomancer': entries}


def build_geo_04_crystal_warden():
    """04: Crystal Warden — Horned quartz skullcap helm, fur-crowned crimson-bordered longcoat, quartz-bladed gauntlets."""
    a, b, up, bk, left = head_frame()
    entries = []

    # HEAD: Bronze-and-slate Crystal Warden skullcap helm with horned quartz brow circlet (`covers_hair=True`)
    gid_h = 'geo_04_crystal_warden_head'
    helm_p = P('geo_slate', 0.03, [
        B('bottom', 0.0, 0.12, 'solid', 'geo_bronze'),
        B('bottom', 0.12, 0.05, 'solid', 'crimson'),
    ], [
        PN(0.0, 1.0, 'lorica_lames', 'geo_brass', 'geo_slate', 0.08),
    ], fabric='metal.iron')
    cap = _open_brow_cap(gid_h + '_helm', helm_p, f_brow=0.63, f_nape=-0.09, f_top=1.15, ease=0.019)
    parts_h = [cap]
    for sd, tag in ((-1, 'R'), (1, 'L')):
        p_base, _ = _snap_to_part([cap], a + (b - a) * 0.68 + left * (sd * 0.058) - bk * 0.095, push=-0.002)
        p_tip = p_base + up * 0.105 + left * (sd * 0.018) - bk * 0.014
        parts_h.append(crystal_spike(f'{gid_h}_horn_{tag}', p_base, p_tip, r_base=0.019, r_tip=0.004, col='geo_cyan', joint='Head'))
    entries.append(make_geo_garment(gid_h, 'Crystal Warden Horned Quartz Brow Circlet', 'head', parts_h,
                                    role='military', covers_hair=True))

    # TORSO: Single-wall dark-leather & crimson longcoat (`long: True`), proud bandolier, fur mantle & shoulder crystals
    gid_t = 'geo_04_crystal_warden_torso'
    coat_p = P('geo_darkleather', 0.05, [
        B('bottom', 0.0, 0.05, 'dentils', 'geo_teal', 'geo_brass', 0.04),
        B('bottom', 0.05, 0.10, 'zigzag', 'white', 'crimson', 0.05),
        B('top', 0.0, 0.05, 'solid', 'geo_brass'),
    ], [
        PN(0.34, 0.66, 'lorica_lames', 'geo_slate', 'geo_darkleather', 0.12),
        PN(0.0, 0.22, 'solid', 'crimson', 'crimson', 0.10),
        PN(0.78, 1.0, 'solid', 'crimson', 'crimson', 0.10),
    ], fabric='leather.buckskin')
    trunk = torso_tube(gid_t + '_longcoat', bio.TOP - 0.004, bio.KNEE - 0.065, 0.025, coat_p,
                       n=46, rows=24, hang_from=bio.WAIST - 0.02, flare=0.14)
    col = stand_collar(gid_t + '_collar', P('crimson', 0.04, [B('top', 0.0, 0.015, 'solid', 'geo_brass')]), high=0.040)
    slvs = _geo_sleeves(gid_t, 'wrist', P('geo_darkleather', 0.05), ease=0.016, ease_end=0.008)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    sash = _proud_crossed_sash(gid_t + '_bandolier', P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
                               [trunk], width=0.056)
    fur_p = P('darkfur', 0.09, [B('bottom', 0.0, 0.04, 'solid', 'crimson')], fabric='fur.short')
    fur_mantle = _proud_shawl(gid_t + '_fur_collar', 0.122, fur_p, [trunk, sash], drop=0.088, clearance=0.0098)
    belt_pts = _proud_belt(gid_t + '_belt', bio.WAIST - 0.038, bio.WAIST + 0.034,
                           P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]), [trunk, sash])
    sh_parts = []
    for s, sgn in ((L, 1.0), (R, -1.0)):
        pld = _push_arm_out(pauldron(f'{gid_t}_fur_sh_{s[0]}', s, fur_p, reach=0.46, ease=0.028, flare_end=1.12), s, dr=0.011)
        sh_parts.append(pld)
        sh_j = J(s + 'Arm')
        for k_c, (dx, dz, h_c) in enumerate(((0.035, 0.028, 0.085), (0.062, 0.010, 0.068))):
            cb, _ = _snap_to_part([pld], sh_j + np.array([sgn * dx, -0.005, dz]), push=-0.002)
            ct = cb + np.array([sgn * 0.030, 0.0, h_c])
            sh_parts.append(crystal_spike(f'{gid_t}_sh_crys_{s[0]}_{k_c}', cb, ct, r_base=0.022, r_tip=0.005,
                                          col='geo_cyan', joint=s + 'Arm'))
    entries.append(make_geo_garment(gid_t, 'Crystal Warden Fur-Crowned Longcoat & Crimson Cape', 'torso',
                                    [trunk, col, slvs, sash, fur_mantle, belt_pts, sh_parts], role='military'))

    # GLOVES: 28-col crystal-plated gauntlets (`+7.2 mm` proud over tapered sleeves)
    gid_g = 'geo_04_crystal_warden_gloves'
    gaunt_p = P('geo_slate', 0.03, [
        B('top', 0.0, 0.04, 'solid', 'geo_brass'),
        B('bottom', 0.0, 0.03, 'solid', 'geo_cyan'),
    ], fabric='metal.iron')
    parts_g = []
    for s, sgn in ((L, 1.0), (R, -1.0)):
        g_side = build_glove_side(gid_g, s, gaunt_p, cuff_paint=gaunt_p, f0=0.44)
        parts_g.extend(g_side)
        fa_j, h_j = J(s + 'ForeArm'), J(s + 'Hand')
        p_anc, _ = _snap_to_part([g_side[0]], fa_j + (h_j - fa_j) * 0.62 + np.array([sgn * 0.030, 0.0, 0.015]), push=-0.002)
        parts_g.append(crystal_spike(f'{gid_g}_blade_{s[0]}', p_anc, p_anc + (fa_j - h_j) * 0.36 + np.array([sgn * 0.020, 0.0, 0.018]),
                                     r_base=0.015, r_tip=0.004, col='geo_cyan', joint=s + 'ForeArm'))
    entries.append(make_geo_garment(gid_g, 'Crystal Warden Quartz-Bladed Gauntlets', 'gloves', parts_g, role='military'))

    # LEGS & FEET
    gid_l = 'geo_04_crystal_warden_legs'
    entries.append(make_geo_garment(gid_l, 'Crystal Warden Dark Slate Breeches', 'legs',
                                    _geo_trousers(gid_l, P('geo_slate', 0.05), cuff=0.80), role='military', legged=True))
    gid_f = 'geo_04_crystal_warden_feet'
    boot_p = P('geo_darkleather', 0.05, [B('top', 0.0, 0.05, 'solid', 'geo_brass'), B('bottom', 0.0, 0.04, 'solid', 'iron')], fabric='leather.polished')
    entries.append(make_geo_garment(gid_f, 'Crystal Warden Heavy Armored Boots', 'feet',
                                    _geo_boots(gid_f, P('soot', 0.08), boot_p, top=0.48), role='military'))
    return {'geo_04_crystal_warden': entries}


def build_geo_05_dune_chevalier():
    """05: Dune Chevalier — Occipital-sealed cavalier hat + white face-veil, single-wall sun-compass surcoat, saffron breeches."""
    entries = []

    # HEAD: Occipital-wrapping cavalier crown + sunk wide brim + pleated white desert face-veil
    gid_h = 'geo_05_dune_chevalier_head'
    hat_p = P('geo_cream', 0.04, [
        B('bottom', 0.0, 0.04, 'solid', 'geo_leather'),
        B('top', 0.0, 0.04, 'solid', 'geo_tan'),
    ], [
        PN(0.0, 1.0, 'topographic', 'geo_tan', 'geo_cream', 0.20),
    ], fabric='cloth.felt')
    cap = _open_brow_cap(gid_h + '_cap', hat_p, f_brow=0.63, f_nape=-0.09, f_top=1.18, ease=0.019)
    brm = _sunk_brim(gid_h + '_brim', cap, 0.64, 0.160, hat_p, lift=0.020, droop=0.008, scallop=0.04)
    wrap_p = P('white', 0.04, [B('bottom', 0.0, 0.03, 'solid', 'geo_brass'), B('top', 0.0, 0.02, 'solid', 'geo_cream')])
    veil = draped_face_veil(gid_h + '_neckwrap', wrap_p, f_top=0.34, z_drop=0.075, ease=0.022)
    entries.append(make_geo_garment(gid_h, 'Dune Chevalier Wide Cavalier Hat & White Neck-Wrap', 'head',
                                    [cap, brm, veil], role='military', covers_hair=True, covers_face=True))

    # TORSO: Single-wall slate breastplate & topographic cream cavalier surcoat (`long: True`, `0 px LEGS_THROUGH_COAT`)
    gid_t = 'geo_05_dune_chevalier_torso'
    surcoat_p = P('geo_cream', 0.04, [
        B('top', 0.0, 0.44, 'lorica_lames', 'geo_brass', 'geo_slate', 0.06),
        B('bottom', 0.0, 0.05, 'solid', 'geo_brass'),
    ], [
        PN(0.42, 0.58, 'geo_glyphs', 'geo_leather', 'geo_cream', 0.22),
        PN(0.0, 0.42, 'topographic', 'geo_tan', 'geo_cream', 0.24),
        PN(0.58, 1.0, 'topographic', 'geo_tan', 'geo_cream', 0.24),
    ], fabric='metal.iron')
    trunk = torso_tube(gid_t + '_surcoat', bio.TOP - 0.004, bio.KNEE - 0.055, 0.025, surcoat_p,
                       n=46, rows=24, hang_from=bio.WAIST - 0.02, flare=0.13)
    col = stand_collar(gid_t + '_collar', P('geo_slate', 0.03, [B('top', 0.0, 0.015, 'solid', 'geo_brass')]), high=0.042)
    slvs = _geo_sleeves(gid_t, 'wrist', P('geo_cream', 0.04, [
        B('bottom', 0.0, 0.35, 'lorica_lames', 'geo_brass', 'geo_slate', 0.05),
    ]), ease=0.017, ease_end=0.009)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    sash = _proud_crossed_sash(gid_t + '_baldric', P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
                               [trunk], width=0.052)
    capelet_p = P('geo_slate', 0.04, [B('bottom', 0.0, 0.05, 'solid', 'geo_brass')], [
        PN(0.0, 1.0, 'topographic', 'geo_brass', 'geo_slate', 0.16),
    ])
    capelet = _proud_shawl(gid_t + '_mantle', 0.118, capelet_p, [trunk, sash], drop=0.085, clearance=0.0098)
    plate_p = P('geo_slate', 0.03, [B('bottom', 0.0, 0.06, 'solid', 'geo_brass')], fabric='metal.iron')
    pauldrons = [_push_arm_out(pauldron(f'{gid_t}_pauldron_{s[0]}', s, plate_p, reach=0.45, ease=0.026, flare_end=1.10), s, dr=0.011)
                 for s in (L, R)]
    belt_pts = _proud_belt(
        gid_t + '_belt', bio.WAIST - 0.038, bio.WAIST + 0.036,
        P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
        [trunk, sash], pouch_paint=P('geo_leather', 0.05, [B('top', 0.0, 0.02, 'solid', 'geo_brass')]),
    )
    comp_c = chest_front(bio.CHEST + 0.02, 0.025, x=0.056)
    comp_p = P('geo_brass', 0.02, [], [PN(0.0, 1.0, 'sun_compass', 'geo_leather', 'geo_brass', 0.14)], fabric='metal.gold')
    comp = rosette(gid_t + '_sun_compass', comp_c, FRONT, np.array([1.0, 0, 0]), 0.044, comp_p, n=16, thick=0.012, rigid_joint='Spine2')
    _conform_front_ornament(comp, [trunk, sash, capelet], clearance=0.0055)
    entries.append(make_geo_garment(gid_t, 'Dune Chevalier Sun-Compass Cuirass & Topographic Cape', 'torso',
                                    [trunk, col, slvs, sash, capelet, pauldrons, belt_pts, comp], role='military'))

    # LEGS & FEET
    gid_l = 'geo_05_dune_chevalier_legs'
    pouf_p = P('geo_saffron', 0.04, [
        B('bottom', 0.0, 0.05, 'solid', 'geo_slate'),
        B('top', 0.0, 0.05, 'solid', 'geo_cream'),
    ], [
        PN(0.15, 0.35, 'topographic', 'geo_cream', 'geo_saffron', 0.18),
        PN(0.65, 0.85, 'topographic', 'geo_cream', 'geo_saffron', 0.18),
    ], fabric='cloth.silk')
    entries.append(make_geo_garment(gid_l, 'Dune Chevalier Saffron Pouf Breeches & Glyphic Stole', 'legs',
                                    _geo_trousers(gid_l, pouf_p, cuff=0.72, bag=0.012), role='military', legged=True))
    gid_f = 'geo_05_dune_chevalier_feet'
    greave_p = P('geo_slate', 0.03, [
        B('top', 0.0, 0.06, 'solid', 'geo_brass'),
        B('bottom', 0.0, 0.07, 'solid', 'geo_cream'),
    ], fabric='metal.iron')
    entries.append(make_geo_garment(gid_f, 'Dune Chevalier Steel-Greaved Cavalier Boots', 'feet',
                                    _geo_boots(gid_f, P('geo_cream', 0.04), greave_p, top=0.54), role='military'))
    return {'geo_05_dune_chevalier': entries}


# ===============================================================================================================
# 5. GEOMANCER OUTFITS 06–10
# ===============================================================================================================
def build_geo_06_chime_oracle():
    """06: Chime Oracle — Crystal-fringed parasol + goggle-mask, single-wall moss topographic poncho-robe & astrolabe."""
    a, b, _up, bk, left = head_frame()
    entries = []

    # HEAD: Occipital-sealed moss cowl + leather mask + amber goggles + wide parasol & 12 crystal chimes
    gid_h = 'geo_06_chime_oracle_head'
    cap = _open_brow_cap(gid_h + '_cowl', P('geo_moss', 0.05, [B('bottom', 0.0, 0.05, 'solid', 'geo_brass')]),
                         f_brow=0.63, f_nape=-0.10, f_top=1.15, ease=0.019)
    mask_p = P('geo_darkleather', 0.04, [B('bottom', 0.0, 0.03, 'solid', 'geo_brass')], fabric='leather.polished')
    mask = sculpted_faceplate(gid_h + '_mask', mask_p, f_top=0.64, f_bot=-0.05, ease=0.015)
    mask.rigid_joint = 'Head'
    parts_h = [cap, mask]
    for sd, tag in ((-1, 'R'), (1, 'L')):
        parts_h.extend(goggle_eye_cup(f'{gid_h}_gog_{tag}', sd * 0.034, r_cup=0.025, depth=0.018,
                                      bezel_paint=P('geo_brass', 0.02), lens_paint=P('geo_amber', 0.02), host_part=mask))
    hat_p = P('geo_tan', 0.04, [
        B('bottom', 0.0, 0.04, 'solid', 'geo_brass'),
        B('top', 0.0, 0.04, 'solid', 'geo_moss'),
    ], [
        PN(0.0, 1.0, 'topographic', 'geo_leather', 'geo_tan', 0.24),
    ])
    parasol = conical_hat(gid_h + '_parasol', hat_p, f_base=0.70, f_top=1.06, r_base=0.27, r_top=0.02, rows=9, n=40)
    parasol.rigid_joint = 'Head'
    parts_h.append(parasol)
    c_rim = a + (b - a) * 0.70
    chime_p = P('geo_amber', 0.02, [B('top', 0.0, 0.02, 'solid', 'geo_brass')], fabric='beads.glass')
    for k in range(12):
        an = 2.0 * math.pi * k / 12.0
        d_r = bk * math.cos(an) + left * math.sin(an)
        p_rim, _ = _snap_to_part([parasol], c_rim + d_r * 0.265, push=-0.002)
        ts = tassel(f'{gid_h}_chime_{k}', p_rim, 0.050, 0.008, chime_p, rigid_joint='Head')
        ts.no_conform = True
        parts_h.append(ts)
    entries.append(make_geo_garment(gid_h, 'Chime Oracle Crystal-Fringed Parasol & Goggle-Mask', 'head', parts_h,
                                    covers_hair=True, covers_face=True))

    # TORSO: Single-wall moss-topographic & fluted-cream oracle robe (`0 px INNER_VEST_BLEED`) + poncho shawl + astrolabe
    gid_t = 'geo_06_chime_oracle_torso'
    robe_p = P('geo_cream', 0.04, [
        B('top', 0.0, 0.42, 'topographic', 'geo_tan', 'geo_moss', 0.22),
        B('top', 0.42, 0.04, 'dentils', 'geo_brass', 'geo_moss', 0.04),
        B('bottom', 0.0, 0.05, 'solid', 'geo_moss'),
    ], [
        PN(0.0, 0.35, 'fluted', 'geo_sage', 'geo_moss', 0.08),
        PN(0.65, 1.0, 'fluted', 'geo_sage', 'geo_moss', 0.08),
        PN(0.35, 0.65, 'fluted', 'geo_cream', 'geo_tan', 0.06),
    ], fabric='cloth.wool')
    trunk = torso_tube(gid_t + '_robe', bio.TOP - 0.004, bio.KNEE - 0.070, 0.025, robe_p,
                       n=46, rows=24, hang_from=bio.WAIST - 0.02, flare=0.14)
    poncho_p = P('geo_moss', 0.05, [
        B('bottom', 0.0, 0.05, 'dentils', 'geo_brass', 'geo_moss', 0.04),
        B('top', 0.0, 0.04, 'solid', 'geo_brass'),
    ], [
        PN(0.0, 1.0, 'topographic', 'geo_tan', 'geo_moss', 0.22),
    ], fabric='cloth.wool')
    col = stand_collar(gid_t + '_collar', poncho_p, high=0.042)
    slvs = _geo_sleeves(gid_t, 'wrist', poncho_p, ease=0.020, ease_end=0.028)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    poncho_shawl = _proud_shawl(gid_t + '_poncho_yoke', 0.124, poncho_p, [trunk], drop=0.100)
    belt_pts = _proud_belt(
        gid_t + '_belt', bio.WAIST - 0.038, bio.WAIST + 0.036,
        P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
        [trunk], pouch_paint=P('geo_tan', 0.05, [B('top', 0.0, 0.02, 'solid', 'geo_brass')]),
    )
    astro_c = chest_front(bio.CHEST - 0.01, 0.026)
    astro_p = P('geo_brass', 0.02, [], [PN(0.0, 1.0, 'sun_compass', 'geo_leather', 'geo_brass', 0.14)], fabric='metal.gold')
    astro = rosette(gid_t + '_astrolabe', astro_c, FRONT, np.array([1.0, 0, 0]), 0.052, astro_p, n=18, thick=0.012, rigid_joint='Spine2')
    _conform_front_ornament(astro, [trunk, poncho_shawl], clearance=0.0055)
    entries.append(make_geo_garment(gid_t, 'Chime Oracle Topographic Poncho & Astrolabe Robe', 'torso',
                                    [trunk, col, slvs, poncho_shawl, belt_pts, astro]))

    # LEGS & FEET
    gid_l = 'geo_06_chime_oracle_legs'
    entries.append(make_geo_garment(gid_l, 'Chime Oracle Pleated Under-Trousers', 'legs',
                                    _geo_trousers(gid_l, P('geo_moss', 0.05), cuff=0.80), legged=True))
    gid_f = 'geo_06_chime_oracle_feet'
    entries.append(make_geo_garment(gid_f, 'Chime Oracle Dark Leather Boots', 'feet',
                                    _geo_boots(gid_f, P('soot', 0.08), P('geo_darkleather', 0.05), top=0.38)))
    return {'geo_06_chime_oracle': entries}


def build_geo_07_exo_rig_engineer():
    """07: Exo-Rig Engineer — Aviator goggle-cap, single-wall mustard jacket (`WAIST-0.058`) + full sleeves, dorsal tank pack."""
    entries = []

    # HEAD: Leather engineer aviator cap + brass forehead goggles (`covers_hair=True`, `0 px HAIR_IN_CROWN`)
    gid_h = 'geo_07_exo_rig_engineer_head'
    cap_p = P('geo_leather', 0.05, [
        B('bottom', 0.0, 0.06, 'solid', 'geo_brass'),
    ], fabric='leather.polished')
    cap = _open_brow_cap(gid_h + '_cap', cap_p, f_brow=0.63, f_nape=-0.09, f_top=1.15, ease=0.019)
    parts_h = [cap]
    for sd, tag in ((-1, 'R'), (1, 'L')):
        parts_h.extend(goggle_eye_cup(f'{gid_h}_cup_{tag}', sd * 0.036, f_eye=0.68, r_cup=0.025, depth=0.018,
                                      bezel_paint=P('geo_brass', 0.02), lens_paint=P('geo_opal', 0.02), host_part=cap))
    entries.append(make_geo_garment(gid_h, 'Exo-Rig Engineer Forehead Goggles', 'head', parts_h, covers_hair=True))

    # TORSO: Single-wall mustard & charcoal engineer jacket (`WAIST - 0.058`) + full 28-col tapered wrist sleeves
    gid_t = 'geo_07_exo_rig_engineer_torso'
    jkt_p = P('geo_mustard', 0.05, [
        B('bottom', 0.0, 0.16, 'solid', 'geo_charcoal'),
        B('bottom', 0.16, 0.04, 'solid', 'geo_brass'),
        B('top', 0.0, 0.05, 'solid', 'geo_leather'),
    ], [
        PN(0.45, 0.55, 'solid', 'geo_charcoal', 'geo_mustard', 0.10),
    ], fabric='cloth.cotton.coarse')
    trunk = torso_tube(gid_t + '_jacket', bio.TOP - 0.004, bio.WAIST - 0.058, 0.025, jkt_p, n=44, rows=16)
    col = stand_collar(gid_t + '_collar', P('geo_leather', 0.05, [B('top', 0.0, 0.015, 'solid', 'geo_brass')]), high=0.040)
    slvs = _geo_sleeves(gid_t, 'wrist', P('geo_mustard', 0.05, [
        B('bottom', 0.0, 0.42, 'solid', 'geo_charcoal'),
    ]), ease=0.016, ease_end=0.008)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    sash = _proud_crossed_sash(gid_t + '_harness', P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
                               [trunk], width=0.050)
    belt_pts = _proud_belt(
        gid_t + '_belt', bio.WAIST - 0.042, bio.WAIST + 0.034,
        P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
        [trunk, sash], pouch_paint=P('geo_leather', 0.05, [B('top', 0.0, 0.02, 'solid', 'geo_brass')]),
    )
    entries.append(make_geo_garment(gid_t, 'Exo-Rig Engineer Mustard Cropped Jacket & Harness', 'torso',
                                    [trunk, col, slvs, sash, belt_pts]))

    # BACK: Two-surface `_dorsal_pad` + brass chassis & twin glowing amber tanks
    gid_b = 'geo_07_exo_rig_engineer_back'
    pad_pts, p_surf = _dorsal_pad(gid_b, z_center=bio.CHEST - 0.01, size=(0.20, 0.23), host_torso=[trunk, sash])
    frame_p = P('geo_brass', 0.03, [B('top', 0.0, 0.05, 'solid', 'geo_leather'), B('bottom', 0.0, 0.05, 'solid', 'geo_leather')], fabric='metal.bronze')
    chassis = blob(gid_b + '_chassis', p_surf + np.array([0.0, 0.026, 0.0]), (0.19, 0.068, 0.21),
                   frame_p, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    parts_b = list(pad_pts) + [chassis]
    for sd, tag in ((-1, 'R'), (1, 'L')):
        cyl_c = p_surf + np.array([sd * 0.064, 0.052, 0.0])
        parts_b.append(crystal_vial(f'{gid_b}_tank_{tag}', cyl_c, radius=0.034, length=0.20,
                                    glass_col='geo_amber', cap_col='geo_brass', axis=(0.0, 0.0, 1.0), joint='Spine2'))
    entries.append(make_geo_garment(gid_b, 'Exo-Rig Engineer Twin Amber Tank Backpack', 'back', _mark_dorsal_parts(parts_b)))

    # GLOVES: 28-col Right powered brass exo-gauntlet + Left leather work glove (`+7.2 mm` proud over tapered sleeve)
    gid_g = 'geo_07_exo_rig_engineer_gloves'
    exo_p = P('geo_brass', 0.02, [
        B('top', 0.0, 0.04, 'solid', 'geo_amber'),
        B('bottom', 0.0, 0.03, 'solid', 'iron'),
    ], [
        PN(0.0, 1.0, 'lorica_lames', 'geo_brass', 'geo_leather', 0.06),
    ], fabric='metal.bronze')
    work_p = P('geo_leather', 0.05, [B('top', 0.0, 0.03, 'solid', 'geo_tan')], fabric='leather.buckskin')
    r_glv = build_glove_side(gid_g, R, exo_p, cuff_paint=exo_p, finger_paint=exo_p, f0=0.34, ease_prox=0.021, ease_dist=0.0155)
    fa_r, h_r = J('RightForeArm'), J('RightHand')
    p_p0, _ = _snap_to_part([r_glv[0]], fa_r + (h_r - fa_r) * 0.42 + np.array([-0.035, 0.0, 0.02]), push=0.002)
    p_p1, _ = _snap_to_part([r_glv[0]], fa_r + (h_r - fa_r) * 0.88 + np.array([-0.030, 0.0, 0.015]), push=0.002)
    piston = tube(gid_g + '_piston_R', [p_p0, p_p1], 0.012,
                  P('geo_amber', 0.02, [B('top', 0.0, 0.25, 'solid', 'geo_brass')]), n=10, rigid_joint='RightForeArm')
    piston.is_arm = True
    piston.no_conform = True
    l_glv = build_glove_side(gid_g, L, work_p, cuff_paint=work_p, f0=0.55)
    entries.append(make_geo_garment(gid_g, 'Exo-Rig Engineer Powered Right Gauntlet & Work Glove', 'gloves',
                                    r_glv + [piston] + l_glv))

    # LEGS & FEET
    gid_l = 'geo_07_exo_rig_engineer_legs'
    cargo_p = P('geo_charcoal', 0.05, [B('bottom', 0.0, 0.04, 'solid', 'geo_brass')], fabric='cloth.cotton.coarse')
    entries.append(make_geo_garment(gid_l, 'Exo-Rig Engineer Charcoal Cargo Breeches', 'legs',
                                    _geo_trousers(gid_l, cargo_p, cuff=0.74, bag=0.012), legged=True))
    gid_f = 'geo_07_exo_rig_engineer_feet'
    parts_f = list(_geo_boots(gid_f, P('soot', 0.08), P('geo_leather', 0.05, [B('top', 0.0, 0.04, 'solid', 'geo_brass')]), top=0.46))
    for s, sgn in ((L, 1.0), (R, -1.0)):
        foot = J(s + 'Foot')
        knee = J(s + 'Leg')
        p_top, _ = _snap_to_part(parts_f, foot + (knee - foot) * 0.42 + np.array([sgn * 0.055, 0.0, 0.0]), push=0.003)
        p_bot, _ = _snap_to_part(parts_f, foot + np.array([sgn * 0.048, 0.0, 0.03]), push=0.003)
        st = tube(f'{gid_f}_strut_{s[0]}', [p_top, p_bot], 0.011, P('geo_brass', 0.02, fabric='metal.bronze'), n=10, rigid_joint=s + 'Leg')
        st.no_conform = True
        hg = rosette(f'{gid_f}_hinge_{s[0]}', p_top, np.array([sgn, 0.0, 0.0]), FRONT, 0.024,
                     P('geo_brass', 0.02, [B('top', 0.0, 0.01, 'solid', 'geo_amber')]), n=12, thick=0.010, rigid_joint=s + 'Leg')
        hg.no_conform = True
        parts_f.extend([st, hg])
    entries.append(make_geo_garment(gid_f, 'Exo-Rig Engineer Brass Exo-Brace Boots', 'feet', parts_f))
    return {'geo_07_exo_rig_engineer': entries}


def build_geo_08_calcified_nomad():
    """08: Calcified Nomad — Rust keffiyeh hood + brow goggles & face-scarf, calcified stone right pauldron & longcoat."""
    entries = []

    # HEAD: Rust desert keffiyeh skullcap-cowl + brow goggles + draped rust face-scarf (`covers_hair=True, covers_face=True`)
    gid_h = 'geo_08_calcified_nomad_head'
    scarf_p = P('geo_rust', 0.05, [B('bottom', 0.0, 0.04, 'solid', 'geo_brass'), B('top', 0.0, 0.03, 'solid', 'geo_cream')])
    cap = _open_brow_cap(gid_h + '_keffiyeh', scarf_p, f_brow=0.63, f_nape=-0.10, f_top=1.15, ease=0.019)
    parts_h = [cap]
    for sd, tag in ((-1, 'R'), (1, 'L')):
        parts_h.extend(goggle_eye_cup(f'{gid_h}_gog_{tag}', sd * 0.035, f_eye=0.66, r_cup=0.024, depth=0.018,
                                      bezel_paint=P('geo_brass', 0.02), lens_paint=P('geo_amber', 0.02), host_part=cap))
    parts_h.extend(draped_face_veil(gid_h + '_scarf', scarf_p, f_top=0.33, z_drop=0.075, ease=0.021))
    entries.append(make_geo_garment(gid_h, 'Calcified Nomad Brow Goggles & Rust Face-Scarf', 'head', parts_h,
                                    covers_hair=True, covers_face=True))

    # TORSO: Single-wall rust & topographic-cream surveyor longcoat + sculpted calcified limestone Right pauldron
    gid_t = 'geo_08_calcified_nomad_torso'
    coat_p = P('geo_rust', 0.05, [
        B('bottom', 0.0, 0.05, 'solid', 'geo_darkleather'),
        B('top', 0.0, 0.05, 'solid', 'geo_rust'),
    ], [
        PN(0.32, 0.68, 'topographic', 'geo_tan', 'geo_cream', 0.22),
    ], fabric='cloth.wool')
    trunk = torso_tube(gid_t + '_coat', bio.TOP - 0.004, bio.KNEE - 0.065, 0.025, coat_p,
                       n=46, rows=24, hang_from=bio.WAIST - 0.02, flare=0.14)
    col = stand_collar(gid_t + '_collar', P('geo_rust', 0.05, [B('top', 0.0, 0.015, 'solid', 'geo_brass')]), high=0.044)
    slvs = _geo_sleeves(gid_t, 'wrist', P('geo_rust', 0.05, [B('bottom', 0.0, 0.18, 'solid', 'geo_cream')]), ease=0.017, ease_end=0.009)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    shawl = _proud_shawl(gid_t + '_scarf_mantle', 0.105, P('geo_rust', 0.05, [B('bottom', 0.0, 0.04, 'solid', 'geo_brass')]),
                         [trunk], drop=0.068)
    stone_p = P('geo_stone', 0.05, [
        B('bottom', 0.0, 0.04, 'solid', 'geo_darkstone'),
    ], [
        PN(0.0, 1.0, 'calcified_stone', 'geo_cream', 'geo_stone', 0.18),
    ])
    pld_r = _push_arm_out(pauldron(gid_t + '_pauldron_base_R', R, stone_p, reach=0.48, ease=0.028, flare_end=1.14), R, dr=0.011)
    p_st, n_st = _snap_to_part([pld_r], J('RightArm') + np.array([-0.045, 0.0, 0.025]), push=0.018)
    stone_mass = blob(gid_t + '_stone_pauldron_R', p_st, (0.15, 0.13, 0.12), stone_p,
                      n=16, rows=7, out=np.array([-0.85, -0.2, 0.45]), rigid_joint='RightArm')
    stone_mass.no_conform = True
    p_gm, _ = _snap_to_part([stone_mass], p_st + np.array([-0.04, -0.03, 0.02]), push=0.004)
    stone_gem = blob(gid_t + '_stone_gem_R', p_gm, (0.045, 0.028, 0.038),
                     P('geo_amber', 0.02, [B('top', 0.0, 0.01, 'solid', 'white')], fabric='beads.glass'),
                     n=12, rows=5, out=n_st, rigid_joint='RightArm')
    stone_gem.no_conform = True

    belt_pts = _proud_belt(
        gid_t + '_belt', bio.WAIST - 0.038, bio.WAIST + 0.036,
        P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
        [trunk], pouch_paint=P('geo_darkleather', 0.05, [B('top', 0.0, 0.02, 'solid', 'geo_brass')]),
    )
    p_rng, n_rng = _snap_to_part([trunk, belt_pts[0]], spine_at(bio.WAIST - 0.025) + np.array([-0.14, -0.10, 0.0]), push=0.012)
    s_ring = rosette(gid_t + '_survey_ring', p_rng, n_rng, np.array([0.0, 0.0, 1.0]),
                     0.038, P('geo_brass', 0.02, fabric='metal.bronze'), n=16, thick=0.009, rigid_joint='Hips')
    s_ring.no_conform = True
    entries.append(make_geo_garment(gid_t, 'Calcified Nomad Stone-Pauldron Split Surveyor Coat', 'torso',
                                    [trunk, col, slvs, shawl, pld_r, stone_mass, stone_gem, belt_pts, s_ring]))

    # LEGS & FEET
    gid_l = 'geo_08_calcified_nomad_legs'
    entries.append(make_geo_garment(gid_l, 'Calcified Nomad Dark Desert Trousers', 'legs',
                                    _geo_trousers(gid_l, P('geo_darkleather', 0.05), cuff=0.78), legged=True))
    gid_f = 'geo_08_calcified_nomad_feet'
    entries.append(make_geo_garment(gid_f, 'Calcified Nomad Laced Leather Boots', 'feet',
                                    _geo_boots(gid_f, P('soot', 0.08), P('geo_leather', 0.05, [B('top', 0.0, 0.04, 'solid', 'geo_brass')]), top=0.44)))
    return {'geo_08_calcified_nomad': entries}


def build_geo_09_amber_alchemist():
    """09: Amber Alchemist — Alchemist fume-cowl + brass respirator & goggles, olive surveyor coat, 3-vial dorsal rack."""
    a, b, _up, bk, left = head_frame()
    entries = []

    # HEAD: Leather fume-skullcap + sculpted brass respirator + amber goggles + cheek filter hoses (`covers_hair=True`)
    gid_h = 'geo_09_amber_alchemist_head'
    cap_p = P('geo_darkleather', 0.04, [B('bottom', 0.0, 0.05, 'solid', 'geo_brass')], fabric='leather.polished')
    cap = _open_brow_cap(gid_h + '_fume_cowl', cap_p, f_brow=0.63, f_nape=-0.09, f_top=1.15, ease=0.019)
    mask_p = P('geo_brass', 0.03, [
        B('bottom', 0.0, 0.04, 'solid', 'geo_darkleather'),
        B('top', 0.0, 0.03, 'solid', 'geo_leather'),
    ], fabric='metal.bronze')
    resp = sculpted_faceplate(gid_h + '_respirator', mask_p, f_top=0.46, f_bot=-0.05, ease=0.015, span=0.42)
    resp.rigid_joint = 'Head'
    parts_h = [cap, resp]
    for sd, tag in ((-1, 'R'), (1, 'L')):
        parts_h.extend(goggle_eye_cup(f'{gid_h}_gog_{tag}', sd * 0.035, r_cup=0.025, depth=0.018,
                                      bezel_paint=P('geo_brass', 0.02), lens_paint=P('geo_amber', 0.02), host_part=resp))
        p_chk, _ = _snap_to_part([resp], a + (b - a) * 0.14 + left * (sd * 0.052) - bk * 0.105, push=-0.002)
        p_mid = p_chk + left * (sd * 0.022) + bk * 0.015 - np.array([0.0, 0.0, 0.038])
        p_jaw = p_chk + left * (sd * 0.010) + bk * 0.035 - np.array([0.0, 0.0, 0.068])
        hose_p = P('geo_darkleather', 0.04, [B('top', 0.0, 0.85, 'stripes', 'geo_brass', 'geo_darkleather', 0.025)])
        hs = horn(f'{gid_h}_hose_{tag}', [p_chk, p_mid, p_jaw], 0.014, 0.012, hose_p, n=10, rows=7, rigid_joint='Head')
        hs.no_conform = True
        parts_h.append(hs)
    entries.append(make_geo_garment(gid_h, 'Amber Alchemist Dual-Tube Brass Respirator & Goggles', 'head', parts_h,
                                    covers_hair=True, covers_face=True))

    # TORSO: Single-wall olive topographic tunic-coat (`long: True`) + proud vial bandolier & belt
    gid_t = 'geo_09_amber_alchemist_torso'
    tunic_p = P('geo_olive', 0.05, [
        B('bottom', 0.0, 0.05, 'solid', 'geo_brass'),
        B('top', 0.0, 0.05, 'solid', 'geo_slate'),
    ], [
        PN(0.32, 0.68, 'topographic', 'geo_tan', 'geo_olive', 0.20),
    ], fabric='cloth.wool')
    trunk = torso_tube(gid_t + '_tunic', bio.TOP - 0.004, bio.KNEE - 0.055, 0.025, tunic_p,
                       n=46, rows=24, hang_from=bio.WAIST - 0.02, flare=0.12)
    col = stand_collar(gid_t + '_collar', P('geo_slate', 0.05, [B('top', 0.0, 0.015, 'solid', 'geo_brass')]), high=0.040)
    slvs = _geo_sleeves(gid_t, 'wrist', P('geo_charcoal', 0.05, [
        B('bottom', 0.0, 0.22, 'solid', 'geo_leather'),
        B('top', 0.0, 0.18, 'solid', 'geo_slate'),
    ]), ease=0.017, ease_end=0.009)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    sash = _proud_crossed_sash(gid_t + '_bandolier', P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
                               [trunk], width=0.054)
    belt_pts = _proud_belt(
        gid_t + '_belt', bio.WAIST - 0.038, bio.WAIST + 0.036,
        P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
        [trunk, sash], pouch_paint=P('geo_darkleather', 0.05, [B('top', 0.0, 0.02, 'solid', 'geo_brass')]),
    )
    vials = []
    hip_c = spine_at(bio.WAIST - 0.025)
    for ang_v, nm in ((-2.20, 'R1'), (2.25, 'L1')):
        dv = np.array([math.sin(ang_v), math.cos(ang_v), 0.0])
        p_anc, _ = _snap_to_part([trunk, belt_pts[0]], hip_c + dv * 0.16, push=0.015)
        vials.append(crystal_vial(f'{gid_t}_amber_vial_{nm}', p_anc + np.array([0.0, 0.0, -0.02]),
                                  0.016, 0.068, 'geo_amber', 'geo_brass', joint='Hips'))
    entries.append(make_geo_garment(gid_t, 'Amber Alchemist Topographic Tunic & Vial Bandolier', 'torso',
                                    [trunk, col, slvs, sash, belt_pts, vials]))

    # BACK: Two-surface `_dorsal_pad` + 3-vial glowing amber dorsal rack
    gid_b = 'geo_09_amber_alchemist_back'
    pad_pts, p_surf = _dorsal_pad(gid_b, z_center=bio.CHEST - 0.03, size=(0.20, 0.18), host_torso=[trunk, sash])
    rack_bar = blob(gid_b + '_rack_bar', p_surf + np.array([0.0, 0.018, 0.0]), (0.19, 0.045, 0.055),
                    P('geo_brass', 0.02, fabric='metal.bronze'), n=12, rows=5, out=BACK_DIR, rigid_joint='Spine2')
    parts_b = list(pad_pts) + [rack_bar]
    for idx_v, dx in enumerate((-0.062, 0.0, 0.062)):
        parts_b.append(crystal_vial(f'{gid_b}_back_vial_{idx_v}', p_surf + np.array([dx, 0.036, 0.0]),
                                    radius=0.021, length=0.135, glass_col='geo_amber', cap_col='geo_brass', joint='Spine2'))
    entries.append(make_geo_garment(gid_b, 'Amber Alchemist 3-Vial Dorsal Amber Rack', 'back', _mark_dorsal_parts(parts_b)))

    # LEGS & FEET
    gid_l = 'geo_09_amber_alchemist_legs'
    entries.append(make_geo_garment(gid_l, 'Amber Alchemist Baggy Olive Trousers', 'legs',
                                    _geo_trousers(gid_l, P('geo_olive', 0.05), cuff=0.76, bag=0.012), legged=True))
    gid_f = 'geo_09_amber_alchemist_feet'
    entries.append(make_geo_garment(gid_f, 'Amber Alchemist Strapped Field Boots', 'feet',
                                    _geo_boots(gid_f, P('soot', 0.08), P('geo_leather', 0.05, [B('top', 0.0, 0.04, 'solid', 'geo_brass')]), top=0.45)))
    return {'geo_09_amber_alchemist': entries}


def build_geo_10_basalt_veteran():
    """10: Basalt Veteran — Quartz-studded basalt arming cap, quilted basalt greatcoat (`0 px TRUNK_SKIN_CHEST`) & satchel."""
    a, b, _up, bk, left = head_frame()
    entries = []

    # HEAD: Quilted basalt-leather arming skullcap ringed with quartz-studded brass browband (`covers_hair=True`)
    gid_h = 'geo_10_basalt_veteran_head'
    cap_p = P('geo_basalt', 0.06, [
        B('bottom', 0.0, 0.14, 'solid', 'geo_leather'),
        B('bottom', 0.14, 0.03, 'solid', 'geo_brass'),
    ], [
        PN(0.0, 1.0, 'diamond_quilt', 'geo_basalt', 'soot', 0.16),
    ], fabric='cloth.quilted')
    cap = _open_brow_cap(gid_h + '_cap', cap_p, f_brow=0.63, f_nape=-0.09, f_top=1.15, ease=0.019)
    parts_h = [cap]
    c_mid = a + (b - a) * 0.67
    for k_i, an in enumerate(np.linspace(-0.58 * math.pi, 0.58 * math.pi, 7)):
        d = -bk * math.cos(an) + left * math.sin(an)
        p_anc, _ = _snap_to_part([cap], c_mid + d * 0.12, push=0.002)
        gm = blob(f'{gid_h}_gem_{k_i}', p_anc, (0.020, 0.010, 0.016),
                  P('geo_opal', 0.02, [B('top', 0.0, 0.008, 'solid', 'geo_cyan')], fabric='beads.glass'),
                  n=8, rows=4, out=d, rigid_joint='Head')
        gm.no_conform = True
        parts_h.append(gm)
    entries.append(make_geo_garment(gid_h, 'Basalt Veteran Quartz-Studded Headband', 'head', parts_h,
                                    role='military', covers_hair=True))

    # TORSO: Quilted basalt-and-ochre greatcoat (`long: True`) + closed `stand_collar` + satchel strap & hip bag
    gid_t = 'geo_10_basalt_veteran_torso'
    coat_p = P('geo_basalt', 0.06, [
        B('bottom', 0.0, 0.22, 'topographic', 'geo_ochre', 'geo_basalt', 0.20),
        B('top', 0.0, 0.05, 'solid', 'geo_tan'),
    ], [
        PN(0.0, 0.42, 'diamond_quilt', 'geo_basalt', 'soot', 0.16),
        PN(0.58, 1.0, 'diamond_quilt', 'geo_basalt', 'soot', 0.16),
        PN(0.42, 0.58, 'solid', 'geo_sage', 'geo_tan', 0.12),
    ], fabric='cloth.quilted')
    trunk = torso_tube(gid_t + '_greatcoat', bio.TOP - 0.004, bio.KNEE - 0.055, 0.026, coat_p,
                       n=46, rows=24, hang_from=bio.WAIST - 0.02, flare=0.14)
    col = stand_collar(gid_t + '_collar', P('geo_tan', 0.06, [B('top', 0.0, 0.02, 'solid', 'geo_brass')]), high=0.044)
    slvs = _geo_sleeves(gid_t, 'wrist', P('geo_basalt', 0.06, [
        B('bottom', 0.0, 0.16, 'solid', 'geo_tan'),
        B('top', 0.0, 0.45, 'diamond_quilt', 'geo_basalt', 'soot', 0.14),
    ]), ease=0.018, ease_end=0.010)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    sash = _proud_crossed_sash(gid_t + '_satchel_strap', P('geo_tan', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
                               [trunk], width=0.054)
    shawl = _proud_shawl(gid_t + '_collar_lapel', 0.108, P('geo_tan', 0.06, [B('bottom', 0.0, 0.04, 'solid', 'geo_brass')]),
                         [trunk, sash], drop=0.072, clearance=0.0096)
    belt_pts = _proud_belt(
        gid_t + '_belt', bio.WAIST - 0.038, bio.WAIST + 0.036,
        P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
        [trunk, sash], pouch_paint=P('geo_tan', 0.05, [B('top', 0.0, 0.02, 'solid', 'geo_brass')]),
    )
    p_bag, n_bag = _snap_to_part([trunk, belt_pts[0]], spine_at(bio.WAIST - 0.03) + np.array([-0.15, 0.09, 0.0]), push=0.024)
    bag = blob(gid_t + '_satchel_bag', p_bag, (0.11, 0.065, 0.12),
               P('geo_tan', 0.05, [B('top', 0.0, 0.03, 'solid', 'geo_leather'), B('bottom', 0.0, 0.02, 'solid', 'geo_brass')]),
               n=12, rows=6, out=n_bag, rigid_joint='Hips')
    bag.no_conform = True
    entries.append(make_geo_garment(gid_t, 'Basalt Veteran Quilted Greatcoat & Field Satchel', 'torso',
                                    [trunk, col, slvs, sash, shawl, belt_pts, bag], role='military'))

    # LEGS & FEET
    gid_l = 'geo_10_basalt_veteran_legs'
    entries.append(make_geo_garment(gid_l, 'Basalt Veteran Baggy Tan Trousers', 'legs',
                                    _geo_trousers(gid_l, P('geo_tan', 0.05), cuff=0.78, bag=0.012), role='military', legged=True))
    gid_f = 'geo_10_basalt_veteran_feet'
    entries.append(make_geo_garment(gid_f, 'Basalt Veteran Heavy Cuffed Boots', 'feet',
                                    _geo_boots(gid_f, P('soot', 0.08), P('geo_leather', 0.05, [B('top', 0.0, 0.05, 'solid', 'geo_tan')]), top=0.45),
                                    role='military'))
    return {'geo_10_basalt_veteran': entries}


# ===============================================================================================================
# 6. GEOMANCER OUTFITS 13–15
# ===============================================================================================================
def build_geo_13_bamboo_surveyor():
    """13: Bamboo Surveyor — Sage cowl-mantle & cream pauldron over rust coat, solid-backed bamboo 3-cylinder backpack."""
    entries = []

    # TORSO: Single-wall rust-and-cream topographic coat (`long: True`), proud harness & sage/cream cowl-capelet
    gid_t = 'geo_13_bamboo_surveyor_torso'
    coat_p = P('geo_rust', 0.05, [
        B('bottom', 0.0, 0.05, 'solid', 'geo_tan'),
        B('top', 0.0, 0.05, 'solid', 'geo_sage'),
    ], [
        PN(0.30, 0.70, 'topographic', 'geo_tan', 'geo_cream', 0.22),
    ], fabric='cloth.wool')
    trunk = torso_tube(gid_t + '_coat', bio.TOP - 0.004, bio.KNEE - 0.055, 0.025, coat_p,
                       n=46, rows=24, hang_from=bio.WAIST - 0.02, flare=0.13)
    cowl_p = P('geo_sage', 0.05, [B('bottom', 0.0, 0.04, 'solid', 'geo_brass'), B('top', 0.0, 0.03, 'solid', 'geo_cream')])
    col = stand_collar(gid_t + '_cowl', cowl_p, high=0.044)
    slvs = _geo_sleeves(gid_t, 'wrist', P('geo_rust', 0.05, [
        B('bottom', 0.0, 0.24, 'stripes', 'geo_tan', 'geo_leather', 0.03),
    ]), ease=0.017, ease_end=0.009)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    sash = _proud_crossed_sash(gid_t + '_harness', P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
                               [trunk], width=0.052)
    topo_cream = P('geo_cream', 0.04, [
        B('bottom', 0.0, 0.04, 'solid', 'geo_rust'),
        B('top', 0.0, 0.04, 'solid', 'geo_sage'),
    ], [
        PN(0.0, 1.0, 'topographic', 'geo_tan', 'geo_cream', 0.24),
    ])
    shawl = _proud_shawl(gid_t + '_cowl_drape', 0.120, topo_cream, [trunk, sash], drop=0.088, clearance=0.0098)
    pld_l = _push_arm_out(pauldron(gid_t + '_halfcape_L', L, topo_cream, reach=0.50, ease=0.028, flare_end=1.15), L, dr=0.011)
    belt_pts = _proud_belt(
        gid_t + '_belt', bio.WAIST - 0.038, bio.WAIST + 0.036,
        P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
        [trunk, sash], pouch_paint=P('geo_darkleather', 0.05, [B('top', 0.0, 0.02, 'solid', 'geo_brass')]),
    )
    entries.append(make_geo_garment(gid_t, 'Bamboo Surveyor Topographic Half-Cape & Rust Coat', 'torso',
                                    [trunk, col, slvs, sash, shawl, pld_l, belt_pts]))

    # BACK: Woven bamboo `_dorsal_pad` backing board (`0 px COAT_THROUGH_BACK`) + 3 bamboo sample tubes & crossbars
    gid_b = 'geo_13_bamboo_surveyor_back'
    bamboo_p = P('geo_tan', 0.04, [
        B('top', 0.0, 0.85, 'stripes', 'geo_leather', 'geo_tan', 0.03),
    ], fabric='straw.woven')
    pad_pts, p_surf = _dorsal_pad(gid_b, z_center=bio.CHEST - 0.01, size=(0.22, 0.26), paint=bamboo_p,
                                  host_torso=[trunk, sash, shawl])
    parts_b = list(pad_pts)
    for idx_p, dx in enumerate((-0.078, 0.0, 0.078)):
        p0 = p_surf + np.array([dx, 0.018, -0.125])
        p1 = p_surf + np.array([dx, 0.018, 0.135])
        parts_b.append(tube(f'{gid_b}_bamboo_tube_{idx_p}', [p0, p1], 0.024, bamboo_p, n=12, rigid_joint='Spine2'))
        parts_b.append(crystal_vial(f'{gid_b}_core_cap_{idx_p}', p1 + np.array([0.0, 0.0, 0.018]),
                                    radius=0.020, length=0.045, glass_col='geo_opal', cap_col='geo_brass', joint='Spine2'))
    for idx_c, dz in enumerate((-0.075, 0.075)):
        parts_b.append(tube(f'{gid_b}_crossbar_{idx_c}', [
            p_surf + np.array([-0.10, 0.032, dz]),
            p_surf + np.array([0.10, 0.032, dz]),
        ], 0.012, P('geo_leather', 0.05), n=10, rigid_joint='Spine2'))
    entries.append(make_geo_garment(gid_b, 'Bamboo Surveyor 3-Cylinder Core-Sample Pack', 'back', _mark_dorsal_parts(parts_b)))

    # LEGS & FEET
    gid_l = 'geo_13_bamboo_surveyor_legs'
    entries.append(make_geo_garment(gid_l, 'Bamboo Surveyor Dark Navy Breeches', 'legs',
                                    _geo_trousers(gid_l, P('geo_navy', 0.05, [B('bottom', 0.0, 0.04, 'solid', 'geo_tan')]), cuff=0.76), legged=True))
    gid_f = 'geo_13_bamboo_surveyor_feet'
    entries.append(make_geo_garment(gid_f, 'Bamboo Surveyor Laced Field Boots', 'feet',
                                    _geo_boots(gid_f, P('soot', 0.08), P('geo_leather', 0.05, [B('top', 0.0, 0.05, 'solid', 'geo_tan')]),
                                               top=0.46, wraps=3, wrap_paint=P('geo_cream', 0.04))))
    return {'geo_13_bamboo_surveyor': entries}


def build_geo_14_lantern_mason():
    """14: Lantern Mason — Mason dust-cap & half-mask, hip-length apron-jerkin (`WAIST-0.058`) + full sleeves, bracer gloves."""
    entries = []

    # HEAD: Charcoal mason dust-cap (`covers_hair=True`) + sculpted stone-dust half-mask (`covers_face=True`)
    gid_h = 'geo_14_lantern_mason_head'
    cap_p = P('geo_charcoal', 0.05, [B('bottom', 0.0, 0.05, 'solid', 'geo_tan')], fabric='cloth.cotton.coarse')
    cap = _open_brow_cap(gid_h + '_cap', cap_p, f_brow=0.63, f_nape=-0.09, f_top=1.15, ease=0.019)
    mask_p = P('geo_charcoal', 0.04, [
        B('top', 0.0, 0.03, 'solid', 'geo_brass'),
        B('bottom', 0.0, 0.03, 'solid', 'geo_leather'),
    ], fabric='leather.polished')
    mask = sculpted_faceplate(gid_h + '_halfmask', mask_p, f_top=0.38, f_bot=-0.05, ease=0.015, span=0.43,
                              nose_relief=0.024, cheek_relief=0.010, chin_relief=0.012)
    mask.rigid_joint = 'Head'
    entries.append(make_geo_garment(gid_h, 'Lantern Mason Stone-Dust Half-Mask', 'head', [cap, mask],
                                    covers_hair=True, covers_face=True))

    # TORSO: Hip-length mason apron-vest (`WAIST - 0.058`, `0 px LEGS_THROUGH_COAT`) + 28-col full wrist sleeves + hip lanterns
    gid_t = 'geo_14_lantern_mason_torso'
    vest_p = P('geo_leather', 0.05, [
        B('bottom', 0.0, 0.08, 'solid', 'geo_darkleather'),
        B('top', 0.0, 0.05, 'solid', 'geo_cream'),
    ], [
        PN(0.30, 0.70, 'lorica_lames', 'geo_brass', 'geo_leather', 0.08),
    ], fabric='leather.buckskin')
    trunk = torso_tube(gid_t + '_vest', bio.TOP - 0.004, bio.WAIST - 0.058, 0.025, vest_p, n=44, rows=16)
    col = stand_collar(gid_t + '_collar', P('geo_cream', 0.05, [B('top', 0.0, 0.015, 'solid', 'geo_leather')]), high=0.038)
    shirt_slv_p = P('geo_cream', 0.05, [B('bottom', 0.0, 0.35, 'solid', 'geo_tan'), B('top', 0.0, 0.25, 'solid', 'geo_leather')])
    slvs = _geo_sleeves(gid_t, 'wrist', shirt_slv_p, ease=0.016, ease_end=0.008)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    stone_p = P('geo_ivory', 0.04, [
        B('bottom', 0.0, 0.04, 'solid', 'geo_stone'),
    ], [
        PN(0.0, 1.0, 'calcified_stone', 'white', 'geo_ivory', 0.16),
    ])
    pld_l = _push_arm_out(pauldron(gid_t + '_stone_pauldron_L', L, stone_p, reach=0.48, ease=0.028, flare_end=1.14), L, dr=0.011)
    belt_pts = _proud_belt(
        gid_t + '_belt', bio.WAIST - 0.042, bio.WAIST + 0.034,
        P('geo_darkleather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
        [trunk], pouch_paint=P('geo_leather', 0.05, [B('top', 0.0, 0.02, 'solid', 'geo_brass')]),
    )
    lanterns = []
    hip_c = spine_at(bio.WAIST - 0.015)
    for sd, nm in ((1.0, 'L'), (-1.0, 'R')):
        dv = np.array([sd * 0.88, -0.46, 0.0])
        p_anc, _ = _snap_to_part([trunk, belt_pts[0]], hip_c + dv * 0.16, push=0.020)
        lanterns.append(crystal_vial(f'{gid_t}_lantern_{nm}', p_anc, radius=0.022, length=0.068,
                                     glass_col='geo_amber', cap_col='geo_brass', joint='Hips'))
    entries.append(make_geo_garment(gid_t, 'Lantern Mason Apron-Vest & Twin Amber Hip-Lanterns', 'torso',
                                    [trunk, col, slvs, pld_l, belt_pts, lanterns]))

    # GLOVES: 28-col leather mason bracers & work gloves (`+7.2 mm` proud over tapered sleeves)
    gid_g = 'geo_14_lantern_mason_gloves'
    bracer_p = P('geo_leather', 0.05, [
        B('top', 0.0, 0.04, 'solid', 'geo_brass'),
        B('bottom', 0.0, 0.04, 'solid', 'geo_darkleather'),
    ], fabric='leather.polished')
    parts_g = []
    for s in (L, R):
        parts_g.extend(build_glove_side(gid_g, s, bracer_p, cuff_paint=bracer_p, f0=0.42))
    entries.append(make_geo_garment(gid_g, 'Lantern Mason Leather Bracers & Work Gloves', 'gloves', parts_g))

    # LEGS & FEET
    gid_l = 'geo_14_lantern_mason_legs'
    leg_p = P('geo_cream', 0.05, [
        B('bottom', 0.0, 0.05, 'solid', 'geo_tan'),
    ], [
        PN(0.35, 0.55, 'lorica_lames', 'geo_leather', 'geo_tan', 0.08),
    ], fabric='cloth.cotton.coarse')
    entries.append(make_geo_garment(gid_l, 'Lantern Mason Cream Knee-Padded Trousers', 'legs',
                                    _geo_trousers(gid_l, leg_p, cuff=0.76, bag=0.012), legged=True))
    gid_f = 'geo_14_lantern_mason_feet'
    entries.append(make_geo_garment(gid_f, 'Lantern Mason Strapped Work Boots', 'feet',
                                    _geo_boots(gid_f, P('soot', 0.08), P('geo_darkleather', 0.05, [B('top', 0.0, 0.04, 'solid', 'geo_brass')]), top=0.44)))
    return {'geo_14_lantern_mason': entries}


def build_geo_15_crescent_sage():
    """15: Crescent Sage — Occipital-sealed wide crystal-studded hat, single-wall ivory-pectoral sage longcoat, greave-boots."""
    a, b, _up, bk, left = head_frame()
    entries = []

    # HEAD: Occipital-wrapping slate crown + sunk wide brim + 8 glowing cyan crystal crown studs (`0 px REAR_SCALP_BALD`)
    gid_h = 'geo_15_crescent_sage_head'
    hat_p = P('geo_slate', 0.04, [
        B('bottom', 0.0, 0.04, 'solid', 'geo_brass'),
        B('top', 0.0, 0.04, 'solid', 'geo_ivory'),
    ], [
        PN(0.0, 1.0, 'topographic', 'geo_ivory', 'geo_slate', 0.22),
    ], fabric='cloth.felt')
    cap = _open_brow_cap(gid_h + '_cap', hat_p, f_brow=0.63, f_nape=-0.09, f_top=1.18, ease=0.019)
    brm = _sunk_brim(gid_h + '_brim', cap, 0.64, 0.175, hat_p, lift=0.012, droop=0.010)
    parts_h = [cap, brm]
    c_crown = a + (b - a) * 0.72
    for k in range(8):
        an = 2.0 * math.pi * k / 8.0
        d_c = -bk * math.cos(an) + left * math.sin(an)
        p_st, _ = _snap_to_part([cap], c_crown + d_c * 0.12, push=0.002)
        st = blob(f'{gid_h}_stud_{k}', p_st, (0.016, 0.010, 0.016),
                  P('geo_cyan', 0.02, [B('top', 0.0, 0.008, 'solid', 'geo_brass')], fabric='beads.glass'),
                  n=8, rows=4, out=d_c, rigid_joint='Head')
        st.no_conform = True
        parts_h.append(st)
    entries.append(make_geo_garment(gid_h, 'Crescent Sage Crystal-Studded Wide Hat', 'head', parts_h, covers_hair=True))

    # TORSO: Single-wall slate & topographic-cream sage longcoat (`0 px INNER_VEST_BLEED`) + proud ivory crescent pectoral
    gid_t = 'geo_15_crescent_sage_torso'
    coat_p = P('geo_slate', 0.04, [
        B('bottom', 0.0, 0.05, 'solid', 'geo_brass'),
        B('top', 0.0, 0.05, 'solid', 'geo_ivory'),
    ], [
        PN(0.32, 0.68, 'topographic', 'geo_tan', 'geo_cream', 0.20),
    ], fabric='cloth.wool')
    trunk = torso_tube(gid_t + '_coat', bio.TOP - 0.004, bio.KNEE - 0.065, 0.025, coat_p,
                       n=46, rows=24, hang_from=bio.WAIST - 0.02, flare=0.14)
    cresc_p = P('geo_ivory', 0.03, [
        B('bottom', 0.0, 0.04, 'solid', 'geo_brass'),
        B('top', 0.0, 0.03, 'solid', 'geo_bronze'),
    ], [
        PN(0.0, 1.0, 'calcified_stone', 'geo_brass', 'geo_ivory', 0.14),
    ])
    col = stand_collar(gid_t + '_collar', cresc_p, high=0.042)
    slvs = _geo_sleeves(gid_t, 'wrist', P('geo_slate', 0.04, [
        B('bottom', 0.0, 0.28, 'lorica_lames', 'geo_brass', 'geo_ivory', 0.05),
    ]), ease=0.017, ease_end=0.009)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    pectoral = _proud_shawl(gid_t + '_crescent_pectoral', 0.124, cresc_p, [trunk], drop=0.092, clearance=0.0108)
    pauldrons = [_push_arm_out(pauldron(f'{gid_t}_pauldron_{s[0]}', s, cresc_p, reach=0.45, ease=0.026, flare_end=1.10), s, dr=0.011)
                 for s in (L, R)]
    belt_pts = _proud_belt(
        gid_t + '_belt', bio.WAIST - 0.038, bio.WAIST + 0.036,
        P('geo_bronze', 0.03, [B('top', 0.0, 0.012, 'solid', 'geo_ivory')]),
        [trunk], pouch_paint=P('geo_leather', 0.05, [B('top', 0.0, 0.02, 'solid', 'geo_brass')]),
    )
    entries.append(make_geo_garment(gid_t, 'Crescent Sage Ivory-Pectoral Coat & Topographic Cape', 'torso',
                                    [trunk, col, slvs, pectoral, pauldrons, belt_pts]))

    # LEGS & FEET
    gid_l = 'geo_15_crescent_sage_legs'
    entries.append(make_geo_garment(gid_l, 'Crescent Sage Slate Breeches', 'legs',
                                    _geo_trousers(gid_l, P('geo_slate', 0.05), cuff=0.76), legged=True))
    gid_f = 'geo_15_crescent_sage_feet'
    greave_p = P('geo_ivory', 0.03, [
        B('top', 0.0, 0.06, 'solid', 'geo_bronze'),
        B('bottom', 0.0, 0.06, 'solid', 'geo_bronze'),
    ], [
        PN(0.0, 1.0, 'lorica_lames', 'geo_bronze', 'geo_ivory', 0.06),
    ], fabric='metal.bronze')
    entries.append(make_geo_garment(gid_f, 'Crescent Sage Ivory & Bronze Greave-Boots', 'feet',
                                    _geo_boots(gid_f, P('geo_bronze', 0.03), greave_p, top=0.54)))
    return {'geo_15_crescent_sage': entries}


# ===============================================================================================================
# 7. GEOMANCER OUTFITS 19–20
# ===============================================================================================================
def build_geo_19_field_cartographer():
    """19: Field Cartographer — Hip-length charcoal-and-teal cartographer vest-tunic (`WAIST-0.058`), map-satchel, knee-plate breeches."""
    entries = []

    # TORSO: Hip-length charcoal & topographic-teal vest-tunic + proud satchel strap & teal scarf + hip map-satchel
    gid_t = 'geo_19_field_cartographer_torso'
    vest_p = P('geo_charcoal', 0.05, [
        B('bottom', 0.0, 0.08, 'topographic', 'geo_cream', 'geo_teal', 0.18),
        B('top', 0.0, 0.05, 'solid', 'geo_teal'),
    ], [
        PN(0.0, 0.35, 'topographic', 'geo_cream', 'geo_teal', 0.20),
        PN(0.65, 1.0, 'topographic', 'geo_cream', 'geo_teal', 0.20),
        PN(0.46, 0.54, 'solid', 'geo_cream', 'geo_charcoal', 0.08),
    ], fabric='cloth.wool')
    trunk = torso_tube(gid_t + '_vest_coat', bio.TOP - 0.004, bio.WAIST - 0.058, 0.025, vest_p, n=44, rows=16)
    scarf_p = P('geo_teal', 0.04, [B('bottom', 0.0, 0.03, 'solid', 'geo_brass'), B('top', 0.0, 0.03, 'solid', 'geo_cream')])
    col = stand_collar(gid_t + '_scarf_col', scarf_p, high=0.044)
    slvs = _geo_sleeves(gid_t, 'elbow', P('geo_cream', 0.04, [
        B('top', 0.0, 0.34, 'topographic', 'geo_cream', 'geo_teal', 0.20),
        B('bottom', 0.0, 0.18, 'solid', 'geo_teal'),
    ]), ease=0.017, ease_end=0.012, rows=9, n=24)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    sash = _proud_crossed_sash(gid_t + '_satchel_strap', P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
                               [trunk], width=0.052)
    shawl = _proud_shawl(gid_t + '_scarf_drape', 0.105, scarf_p, [trunk, sash], drop=0.068, clearance=0.0096)
    belt_pts = _proud_belt(
        gid_t + '_belt', bio.WAIST - 0.042, bio.WAIST + 0.034,
        P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
        [trunk, sash], pouch_paint=P('geo_darkleather', 0.05, [B('top', 0.0, 0.02, 'solid', 'geo_brass')]),
    )
    p_sat, n_sat = _snap_to_part([trunk, belt_pts[0]], spine_at(bio.WAIST - 0.015) + np.array([0.15, 0.08, 0.0]), push=0.022)
    sat = blob(gid_t + '_map_satchel', p_sat, (0.095, 0.060, 0.095),
               P('geo_leather', 0.05, [B('top', 0.0, 0.03, 'solid', 'geo_brass')]),
               n=12, rows=6, out=n_sat, rigid_joint='Hips')
    sat.no_conform = True
    entries.append(make_geo_garment(gid_t, 'Field Cartographer Teal Scarf, Vest & Map-Satchel', 'torso',
                                    [trunk, col, slvs, sash, shawl, belt_pts, sat]))

    # LEGS & FEET: Brown breeches with round ivory knee-plates + strapped boots
    gid_l = 'geo_19_field_cartographer_legs'
    parts_l = _geo_trousers(gid_l, P('geo_leather', 0.05, [B('bottom', 0.0, 0.04, 'solid', 'geo_tan')]), cuff=0.76)
    for s in (L, R):
        kj = J(s + 'Leg')
        p_kn, n_kn = _snap_to_part(parts_l, kj + np.array([0.0, -0.06, 0.01]), push=0.004)
        kp = rosette(f'{gid_l}_knee_plate_{s[0]}', p_kn, n_kn, np.array([1.0, 0, 0]), 0.030,
                     P('geo_ivory', 0.03, [B('top', 0.0, 0.01, 'solid', 'geo_brass')]), n=14, thick=0.010, rigid_joint=s + 'Leg')
        kp.no_conform = True
        parts_l.append(kp)
    entries.append(make_geo_garment(gid_l, 'Field Cartographer Knee-Plated Brown Breeches', 'legs', parts_l, legged=True))
    gid_f = 'geo_19_field_cartographer_feet'
    entries.append(make_geo_garment(gid_f, 'Field Cartographer Strapped Leather Boots', 'feet',
                                    _geo_boots(gid_f, P('soot', 0.08), P('geo_darkleather', 0.05, [B('top', 0.0, 0.05, 'solid', 'geo_tan')]),
                                               top=0.48, wraps=3, wrap_paint=P('geo_tan', 0.05))))
    return {'geo_19_field_cartographer': entries}


def build_geo_20_geode_delver():
    """20: Geode Delver — Quartz-crowned rust hood, quilted rust/sandstone coat + full sleeves, bronze/opal drum backpack, vambrace gloves."""
    a, b, up, bk, left = head_frame()
    entries = []

    # HEAD: Occipital-wrapping rust topographic hood + protruding glowing opal quartz spikes
    gid_h = 'geo_20_geode_delver_head'
    hood_p = P('geo_rust', 0.05, [
        B('bottom', 0.0, 0.04, 'solid', 'geo_brass'),
        B('top', 0.0, 0.04, 'solid', 'geo_tan'),
    ], [
        PN(0.0, 1.0, 'topographic', 'geo_tan', 'geo_rust', 0.22),
    ], fabric='cloth.wool')
    cap = _open_brow_cap(gid_h + '_hood', hood_p, f_brow=0.63, f_nape=-0.12, f_top=1.18, ease=0.020, peak=0.025)
    parts_h = [cap]
    for sd, tag in ((-1, 'R'), (1, 'L')):
        cb, _ = _snap_to_part([cap], a + (b - a) * 0.78 + left * (sd * 0.068) - bk * 0.02, push=-0.002)
        ct = cb + up * 0.080 + left * (sd * 0.040)
        parts_h.append(crystal_spike(f'{gid_h}_quartz_{tag}', cb, ct, r_base=0.020, r_tip=0.005, col='geo_opal', joint='Head'))
    entries.append(make_geo_garment(gid_h, 'Geode Delver Quartz-Crowned Rust Hood', 'head', parts_h, covers_hair=True))

    # TORSO: Single-wall quilted rust-and-sandstone longcoat (`long: True`) + 28-col full wrist sleeves + proud harness
    gid_t = 'geo_20_geode_delver_torso'
    coat_p = P('geo_rust', 0.05, [
        B('bottom', 0.0, 0.05, 'solid', 'geo_brass'),
        B('top', 0.0, 0.05, 'solid', 'geo_sand'),
    ], [
        PN(0.0, 0.36, 'diamond_quilt', 'geo_rust', 'geo_leather', 0.14),
        PN(0.64, 1.0, 'diamond_quilt', 'geo_rust', 'geo_leather', 0.14),
        PN(0.36, 0.64, 'topographic', 'geo_rust', 'geo_sand', 0.20),
    ], fabric='cloth.quilted')
    trunk = torso_tube(gid_t + '_coat', bio.TOP - 0.004, bio.KNEE - 0.055, 0.025, coat_p,
                       n=46, rows=24, hang_from=bio.WAIST - 0.02, flare=0.13)
    col = stand_collar(gid_t + '_collar', P('geo_sand', 0.05, [B('top', 0.0, 0.015, 'solid', 'geo_brass')]), high=0.040)
    slvs = _geo_sleeves(gid_t, 'wrist', coat_p, ease=0.016, ease_end=0.008)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    sash = _proud_crossed_sash(gid_t + '_harness', P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
                               [trunk], width=0.052)
    pauldrons = [_push_arm_out(pauldron(f'{gid_t}_pauldron_{s[0]}', s,
                                        P('geo_sand', 0.05, [B('bottom', 0.0, 0.04, 'solid', 'geo_brass')]),
                                        reach=0.45, ease=0.026, flare_end=1.10), s, dr=0.011)
                 for s in (L, R)]
    belt_pts = _proud_belt(
        gid_t + '_belt', bio.WAIST - 0.038, bio.WAIST + 0.036,
        P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
        [trunk, sash], pouch_paint=P('geo_tan', 0.05, [B('top', 0.0, 0.02, 'solid', 'geo_brass')]),
    )
    entries.append(make_geo_garment(gid_t, 'Geode Delver Quilted Rust & Sandstone Coat', 'torso',
                                    [trunk, col, slvs, sash, pauldrons, belt_pts]))

    # BACK: Two-surface `_dorsal_pad` + round bronze sun-compass geode drum & opal core
    gid_b = 'geo_20_geode_delver_back'
    pad_pts, p_surf = _dorsal_pad(gid_b, z_center=bio.CHEST - 0.01, size=(0.22, 0.22), host_torso=[trunk, sash])
    drum_p = P('geo_bronze', 0.03, [
        B('top', 0.0, 0.04, 'solid', 'geo_brass'),
        B('bottom', 0.0, 0.04, 'solid', 'geo_leather'),
    ], [
        PN(0.0, 1.0, 'sun_compass', 'geo_brass', 'geo_bronze', 0.16),
    ], fabric='metal.bronze')
    drum = rosette(gid_b + '_geode_drum', p_surf + np.array([0.0, 0.038, 0.0]), BACK_DIR, np.array([1.0, 0, 0]),
                   0.135, drum_p, n=20, thick=0.080, rigid_joint='Spine2')
    opal_core = rosette(gid_b + '_geode_core', p_surf + np.array([0.0, 0.080, 0.0]), BACK_DIR, np.array([1.0, 0, 0]),
                        0.064, P('geo_opal', 0.02, [], [PN(0.0, 1.0, 'opal_lens', 'geo_brass', 'geo_opal', 0.15)], fabric='beads.glass'),
                        n=16, thick=0.020, rigid_joint='Spine2')
    entries.append(make_geo_garment(gid_b, 'Geode Delver Bronze & Opal Drum Pack', 'back',
                                    _mark_dorsal_parts(list(pad_pts) + [drum, opal_core])))

    # GLOVES: 28-col ivory plate vambraces & leather gloves (`+7.2 mm` proud over tapered sleeves)
    gid_g = 'geo_20_geode_delver_gloves'
    vam_p = P('geo_ivory', 0.03, [
        B('top', 0.0, 0.04, 'solid', 'geo_brass'),
        B('bottom', 0.0, 0.04, 'solid', 'geo_bronze'),
    ], fabric='metal.bronze')
    parts_g = []
    for s in (L, R):
        parts_g.extend(build_glove_side(gid_g, s, P('geo_leather', 0.05), cuff_paint=vam_p, f0=0.38))
    entries.append(make_geo_garment(gid_g, 'Geode Delver Ivory Plate Vambraces & Gloves', 'gloves', parts_g))

    # LEGS & FEET
    gid_l = 'geo_20_geode_delver_legs'
    entries.append(make_geo_garment(gid_l, 'Geode Delver Baggy Brown Breeches', 'legs',
                                    _geo_trousers(gid_l, P('geo_leather', 0.05), cuff=0.76, bag=0.012), legged=True))
    gid_f = 'geo_20_geode_delver_feet'
    entries.append(make_geo_garment(gid_f, 'Geode Delver Heavy Delving Boots', 'feet',
                                    _geo_boots(gid_f, P('soot', 0.08), P('geo_darkleather', 0.05, [B('top', 0.0, 0.05, 'solid', 'geo_ivory')]), top=0.48)))
    return {'geo_20_geode_delver': entries}


# ===============================================================================================================
# 8. GEOMANCER OUTFITS 23–25
# ===============================================================================================================
def build_geo_23_aether_scout():
    """23: Aether Scout — Terracotta scout cap + jade forehead goggles, slate-scale mantle & terracotta coat, jade backpack."""
    entries = []

    # HEAD: Terracotta-and-leather scout aviator cap + jade-lens forehead goggles (`covers_hair=True`)
    gid_h = 'geo_23_aether_scout_head'
    cap_p = P('geo_terracotta', 0.05, [
        B('bottom', 0.0, 0.06, 'solid', 'geo_leather'),
        B('bottom', 0.06, 0.02, 'solid', 'geo_brass'),
    ], fabric='leather.buckskin')
    cap = _open_brow_cap(gid_h + '_cap', cap_p, f_brow=0.63, f_nape=-0.09, f_top=1.15, ease=0.019)
    parts_h = [cap]
    for sd, tag in ((-1, 'R'), (1, 'L')):
        parts_h.extend(goggle_eye_cup(f'{gid_h}_gog_{tag}', sd * 0.036, f_eye=0.68, r_cup=0.025, depth=0.018,
                                      bezel_paint=P('geo_brass', 0.02), lens_paint=P('geo_jade', 0.02), host_part=cap))
    entries.append(make_geo_garment(gid_h, 'Aether Scout Jade-Lens Forehead Goggles', 'head', parts_h, covers_hair=True))

    # TORSO: Single-wall terracotta & topographic-cream coat (`long: True`) + slate scale-mail mantle & full bracered sleeves
    gid_t = 'geo_23_aether_scout_torso'
    vest_p = P('geo_terracotta', 0.05, [
        B('bottom', 0.0, 0.05, 'solid', 'geo_brass'),
        B('top', 0.0, 0.05, 'solid', 'geo_slate'),
    ], [
        PN(0.30, 0.70, 'topographic', 'geo_tan', 'geo_cream', 0.22),
    ], fabric='cloth.wool')
    trunk = torso_tube(gid_t + '_vest', bio.TOP - 0.004, bio.KNEE - 0.055, 0.025, vest_p,
                       n=46, rows=24, hang_from=bio.WAIST - 0.02, flare=0.13)
    scale_p = P('geo_slate', 0.04, [
        B('bottom', 0.0, 0.06, 'scallop_lace', 'geo_brass', 'geo_slate', 0.05),
    ], [
        PN(0.0, 1.0, 'scale_mail', 'geo_ivory', 'geo_slate', 0.09),
    ], fabric='metal.iron')
    col = stand_collar(gid_t + '_collar', scale_p, high=0.040)
    slv_p = P('geo_cream', 0.04, [
        B('top', 0.0, 0.30, 'solid', 'geo_terracotta'),
        B('bottom', 0.0, 0.38, 'lorica_lames', 'geo_brass', 'geo_leather', 0.05),
    ])
    slvs = _geo_sleeves(gid_t, 'wrist', slv_p, ease=0.017, ease_end=0.009)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    mantle = _proud_shawl(gid_t + '_sh_mantle', 0.122, scale_p, [trunk], drop=0.088, clearance=0.0106)
    pauldrons = [_push_arm_out(pauldron(f'{gid_t}_pauldron_{s[0]}', s, scale_p, reach=0.48, ease=0.028, flare_end=1.14), s, dr=0.011)
                 for s in (L, R)]
    belt_pts = _proud_belt(
        gid_t + '_belt', bio.WAIST - 0.038, bio.WAIST + 0.036,
        P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
        [trunk], pouch_paint=P('geo_terracotta', 0.05, [B('top', 0.0, 0.02, 'solid', 'geo_brass')]),
    )
    entries.append(make_geo_garment(gid_t, 'Aether Scout Slate-Scale Mantle & Terracotta Vest', 'torso',
                                    [trunk, col, slvs, mantle, pauldrons, belt_pts]))

    # BACK: Two-surface `_dorsal_pad` + bronze resonance frame & 3 glowing jade crystal spikes
    gid_b = 'geo_23_aether_scout_back'
    pad_pts, p_surf = _dorsal_pad(gid_b, z_center=bio.CHEST - 0.01, size=(0.18, 0.21), host_torso=[trunk, mantle])
    frm = blob(gid_b + '_pack_frame', p_surf + np.array([0.0, 0.026, 0.0]), (0.16, 0.065, 0.19),
               P('geo_bronze', 0.03, [B('top', 0.0, 0.04, 'solid', 'geo_brass')], fabric='metal.bronze'),
               n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    parts_b = list(pad_pts) + [frm]
    for idx_c, (dx, dz, h_c) in enumerate(((-0.044, 0.05, 0.105), (0.0, 0.07, 0.135), (0.044, 0.05, 0.105))):
        cb = p_surf + np.array([dx, 0.040, dz])
        parts_b.append(crystal_spike(f'{gid_b}_jade_crys_{idx_c}', cb, cb + np.array([dx * 0.4, 0.038, h_c]),
                                     r_base=0.022, r_tip=0.005, col='geo_jade', joint='Spine2'))
    entries.append(make_geo_garment(gid_b, 'Aether Scout Jade-Crystal Resonance Pack', 'back', _mark_dorsal_parts(parts_b)))

    # LEGS & FEET
    gid_l = 'geo_23_aether_scout_legs'
    entries.append(make_geo_garment(gid_l, 'Aether Scout Charcoal Baggy Trousers', 'legs',
                                    _geo_trousers(gid_l, P('geo_charcoal', 0.05), cuff=0.76, bag=0.012), legged=True))
    gid_f = 'geo_23_aether_scout_feet'
    entries.append(make_geo_garment(gid_f, 'Aether Scout Wrapped Field Boots', 'feet',
                                    _geo_boots(gid_f, P('soot', 0.08), P('geo_leather', 0.05, [B('top', 0.0, 0.05, 'solid', 'geo_cream')]),
                                               top=0.46, wraps=3, wrap_paint=P('geo_cream', 0.04))))
    return {'geo_23_aether_scout': entries}


def build_geo_24_jade_resonance_sage():
    """24: Jade Resonance Sage — Lotus silk court-cap with jade hairpins, wide-sleeved kimono-robe, jade ankle-ring sandals."""
    a, b, up, bk, left = head_frame()
    entries = []

    # HEAD: Sage-silk & gold-brocade scholar's lotus skullcap pierced with crossed glowing jade hairpins (`covers_hair=True`)
    gid_h = 'geo_24_jade_resonance_sage_head'
    cap_p = P('geo_sage', 0.04, [
        B('bottom', 0.0, 0.14, 'solid', 'geo_brass'),
        B('bottom', 0.14, 0.04, 'solid', 'geo_jade'),
    ], [
        PN(0.0, 1.0, 'topographic', 'geo_cream', 'geo_sage', 0.18),
    ], fabric='cloth.silk')
    cap = _open_brow_cap(gid_h + '_lotus_cap', cap_p, f_brow=0.64, f_nape=-0.09, f_top=1.16, ease=0.019)
    parts_h = [cap]
    for sd, tag in ((-1, 'R'), (1, 'L')):
        p_in, _ = _snap_to_part([cap], a + (b - a) * 0.78 + left * (sd * 0.045) + bk * 0.01, push=-0.002)
        p_out = p_in + left * (sd * 0.095) + up * 0.048 + bk * 0.015
        parts_h.append(crystal_spike(f'{gid_h}_jade_pin_{tag}', p_in, p_out, r_base=0.013, r_tip=0.003, col='geo_jade', joint='Head'))
        ts = tassel(f'{gid_h}_jade_drop_{tag}', p_out - left * (sd * 0.018), 0.058, 0.007,
                    P('geo_jade', 0.02, [B('top', 0.0, 0.02, 'solid', 'geo_brass')], fabric='beads.glass'), rigid_joint='Head')
        ts.no_conform = True
        parts_h.append(ts)
    entries.append(make_geo_garment(gid_h, 'Jade Resonance Sage Crystal Hairpins & Fillet', 'head', parts_h, covers_hair=True))

    # TORSO: Wide-sleeved sage-green & cream topographic silk kimono-robe (`long: True`) + proud obi sash & jade medallion
    gid_t = 'geo_24_jade_resonance_sage_torso'
    kimono_p = P('geo_cream', 0.04, [
        B('bottom', 0.0, 0.18, 'topographic', 'geo_brass', 'geo_sage', 0.20),
        B('top', 0.0, 0.06, 'solid', 'geo_sage'),
    ], [
        PN(0.0, 0.35, 'topographic', 'geo_cream', 'geo_sage', 0.22),
        PN(0.65, 1.0, 'topographic', 'geo_cream', 'geo_sage', 0.22),
        PN(0.35, 0.65, 'topographic', 'geo_tan', 'geo_cream', 0.18),
    ], fabric='cloth.silk')
    trunk = torso_tube(gid_t + '_kimono', bio.TOP - 0.004, bio.KNEE - 0.075, 0.025, kimono_p,
                       n=46, rows=24, hang_from=bio.WAIST - 0.02, flare=0.15)
    col = stand_collar(gid_t + '_collar', P('geo_sage', 0.04, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]), high=0.044)
    wide_slv_p = P('geo_sage', 0.04, [
        B('bottom', 0.0, 0.22, 'topographic', 'geo_brass', 'geo_cream', 0.18),
    ], [
        PN(0.0, 1.0, 'topographic', 'geo_cream', 'geo_sage', 0.22),
    ], fabric='cloth.silk')
    slvs = _geo_sleeves(gid_t, 'wrist', wide_slv_p, ease=0.022, ease_end=0.045, rmax=0.132)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    obi_p = P('geo_moss', 0.04, [
        B('top', 0.0, 0.04, 'solid', 'geo_brass'),
        B('bottom', 0.0, 0.04, 'solid', 'geo_brass'),
    ], [
        PN(0.0, 1.0, 'geo_glyphs', 'geo_brass', 'geo_moss', 0.20),
    ], fabric='cloth.brocade')
    obi = _proud_belt(gid_t + '_obi', bio.WAIST - 0.040, bio.WAIST + 0.046, obi_p, [trunk])
    gem_c = chest_front(bio.CHEST + 0.02, 0.024)
    med = rosette(gid_t + '_chest_jade', gem_c, FRONT, np.array([1.0, 0, 0]), 0.034,
                  P('geo_jade', 0.02, [B('top', 0.0, 0.015, 'solid', 'geo_brass')], fabric='beads.glass'),
                  n=12, thick=0.012, rigid_joint='Spine2')
    _conform_front_ornament(med, [trunk], clearance=0.0045)
    entries.append(make_geo_garment(gid_t, 'Jade Resonance Sage Wide-Sleeved Kimono & Jade Medallion', 'torso',
                                    [trunk, col, slvs, obi, med]))

    # LEGS & FEET: Silk under-trousers + open jade-beaded sandals (`Gate 2B` clean: `sandal()` hides <= 40)
    gid_l = 'geo_24_jade_resonance_sage_legs'
    entries.append(make_geo_garment(gid_l, 'Jade Resonance Sage Dark Silk Under-Trousers', 'legs',
                                    _geo_trousers(gid_l, P('geo_charcoal', 0.04), cuff=0.78), legged=True))
    gid_f = 'geo_24_jade_resonance_sage_feet'
    parts_f = sandal(gid_f, P('geo_leather', 0.05), P('geo_brass', 0.02, [B('top', 0.0, 0.02, 'solid', 'geo_jade')]), guard=True, laces=3)
    entries.append(make_geo_garment(gid_f, 'Jade Resonance Sage Beaded Ankle-Ring Sandals', 'feet', parts_f))
    return {'geo_24_jade_resonance_sage': entries}


def build_geo_25_sphere_atlas():
    """25: Sphere Atlas — Occipital-sealed wide disc hat with crystal drops, stone-orb pauldron & robe, dorsal Atlas orb."""
    a, b, _up, bk, left = head_frame()
    entries = []

    # HEAD: Occipital-wrapping skullcap + wide topographic disc-conical hat + 8 hanging cyan crystal drops (`0 px REAR_SCALP_BALD`)
    gid_h = 'geo_25_sphere_atlas_head'
    hat_p = P('geo_tan', 0.04, [
        B('bottom', 0.0, 0.04, 'solid', 'geo_brass'),
        B('top', 0.0, 0.04, 'solid', 'geo_charcoal'),
    ], [
        PN(0.0, 1.0, 'topographic', 'geo_leather', 'geo_tan', 0.24),
    ])
    cap = _open_brow_cap(gid_h + '_cap', P('geo_charcoal', 0.05, [B('bottom', 0.0, 0.05, 'solid', 'geo_brass')]),
                         f_brow=0.63, f_nape=-0.09, f_top=1.15, ease=0.019)
    disc = conical_hat(gid_h + '_disc_hat', hat_p, f_base=0.68, f_top=0.94, r_base=0.27, r_top=0.04, rows=8, n=40)
    disc.rigid_joint = 'Head'
    parts_h = [cap, disc]
    c_rim = a + (b - a) * 0.68
    for k in range(8):
        an = 2.0 * math.pi * k / 8.0
        d_r = bk * math.cos(an) + left * math.sin(an)
        p_rm, _ = _snap_to_part([disc], c_rim + d_r * 0.255, push=-0.002)
        drp = tassel(f'{gid_h}_drop_{k}', p_rm, 0.046, 0.008,
                     P('geo_cyan', 0.02, [B('top', 0.0, 0.02, 'solid', 'geo_brass')], fabric='beads.glass'), rigid_joint='Head')
        drp.no_conform = True
        parts_h.append(drp)
    entries.append(make_geo_garment(gid_h, 'Sphere Atlas Crystal-Dropped Wide Disc Hat', 'head', parts_h, covers_hair=True))

    # TORSO: Single-wall charcoal & ochre topographic robe (`long: True`) + ochre cowl-mantle + Right stone sphere pauldron
    gid_t = 'geo_25_sphere_atlas_torso'
    robe_p = P('geo_charcoal', 0.05, [
        B('bottom', 0.0, 0.05, 'solid', 'geo_ochre'),
        B('top', 0.0, 0.05, 'solid', 'geo_ochre'),
    ], [
        PN(0.35, 0.65, 'topographic', 'geo_ochre', 'geo_charcoal', 0.20),
    ], fabric='cloth.wool')
    trunk = torso_tube(gid_t + '_robe', bio.TOP - 0.004, bio.KNEE - 0.055, 0.025, robe_p,
                       n=46, rows=24, hang_from=bio.WAIST - 0.02, flare=0.14)
    scarf_p = P('geo_ochre', 0.05, [B('bottom', 0.0, 0.04, 'solid', 'geo_brass')])
    col = stand_collar(gid_t + '_ochre_col', scarf_p, high=0.044)
    slvs = _geo_sleeves(gid_t, 'wrist', P('geo_charcoal', 0.05, [B('bottom', 0.0, 0.20, 'solid', 'geo_ochre')]), ease=0.017, ease_end=0.009)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    shawl = _proud_shawl(gid_t + '_ochre_scarf', 0.110, scarf_p, [trunk], drop=0.072)
    orb_p = P('geo_stone', 0.04, [
        B('top', 0.0, 0.05, 'solid', 'geo_bronze'),
        B('bottom', 0.0, 0.05, 'solid', 'geo_bronze'),
    ], [
        PN(0.0, 1.0, 'calcified_stone', 'geo_cream', 'geo_stone', 0.18),
    ])
    pld_r = _push_arm_out(pauldron(gid_t + '_pauldron_base_R', R, orb_p, reach=0.45, ease=0.026, flare_end=1.10), R, dr=0.011)
    p_orb, _ = _snap_to_part([pld_r], J('RightArm') + np.array([-0.042, 0.0, 0.025]), push=0.010)
    sh_orb = blob(gid_t + '_sh_sphere_R', p_orb, (0.125, 0.125, 0.125), orb_p,
                  n=18, rows=8, out=np.array([-0.85, -0.1, 0.50]), rigid_joint='RightArm')
    sh_orb.no_conform = True

    belt_pts = _proud_belt(
        gid_t + '_belt', bio.WAIST - 0.038, bio.WAIST + 0.036,
        P('geo_leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'geo_brass')]),
        [trunk], pouch_paint=P('geo_darkleather', 0.05, [B('top', 0.0, 0.02, 'solid', 'geo_brass')]),
    )
    vials = []
    hip_c = spine_at(bio.WAIST - 0.025)
    for ang_v, nm in ((2.20, 'L1'), (-2.25, 'R1')):
        dv = np.array([math.sin(ang_v), math.cos(ang_v), 0.0])
        p_anc, _ = _snap_to_part([trunk, belt_pts[0]], hip_c + dv * 0.16, push=0.015)
        vials.append(crystal_vial(f'{gid_t}_vial_{nm}', p_anc + np.array([0.0, 0.0, -0.02]),
                                  0.015, 0.066, 'geo_cyan', 'geo_brass', joint='Hips'))
    entries.append(make_geo_garment(gid_t, 'Sphere Atlas Stone-Orb Pauldron & Charcoal Robe', 'torso',
                                    [trunk, col, slvs, shawl, pld_r, sh_orb, belt_pts, vials]))

    # BACK: Two-surface `_dorsal_pad` + massive bronze-banded stone orb backpack
    gid_b = 'geo_25_sphere_atlas_back'
    pad_pts, p_surf = _dorsal_pad(gid_b, z_center=bio.CHEST, size=(0.20, 0.20), host_torso=[trunk, shawl])
    atlas_p = P('geo_stone', 0.04, [
        B('top', 0.0, 0.08, 'solid', 'geo_bronze'),
        B('bottom', 0.0, 0.08, 'solid', 'geo_bronze'),
    ], [
        PN(0.42, 0.58, 'solid', 'geo_brass', 'geo_bronze', 0.10),
        PN(0.0, 0.42, 'calcified_stone', 'geo_cream', 'geo_stone', 0.18),
        PN(0.58, 1.0, 'calcified_stone', 'geo_cream', 'geo_stone', 0.18),
    ])
    atlas_orb = blob(gid_b + '_atlas_sphere', p_surf + np.array([0.0, 0.024, 0.01]), (0.25, 0.23, 0.25),
                     atlas_p, n=20, rows=10, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(make_geo_garment(gid_b, 'Sphere Atlas Bronze-Banded Lithic Orb Backpack', 'back',
                                    _mark_dorsal_parts(list(pad_pts) + [atlas_orb])))

    # LEGS & FEET
    gid_l = 'geo_25_sphere_atlas_legs'
    entries.append(make_geo_garment(gid_l, 'Sphere Atlas Charcoal Breeches', 'legs',
                                    _geo_trousers(gid_l, P('geo_charcoal', 0.05), cuff=0.78), legged=True))
    gid_f = 'geo_25_sphere_atlas_feet'
    parts_f = list(_geo_boots(gid_f, P('soot', 0.08), P('geo_darkleather', 0.05, [B('top', 0.0, 0.05, 'solid', 'geo_brass')]), top=0.52))
    for s in (L, R):
        foot = J(s + 'Foot')
        knee = J(s + 'Leg')
        p_kn, n_kn = _snap_to_part(parts_f, foot + (knee - foot) * 0.46 + np.array([0.0, -0.05, 0.0]), push=0.003)
        kc = rosette(f'{gid_f}_knee_crys_{s[0]}', p_kn, n_kn, np.array([1.0, 0, 0]), 0.026,
                     P('geo_cyan', 0.02, [B('top', 0.0, 0.01, 'solid', 'geo_brass')], fabric='beads.glass'),
                     n=12, thick=0.012, rigid_joint=s + 'Leg')
        kc.no_conform = True
        parts_f.append(kc)
    entries.append(make_geo_garment(gid_f, 'Sphere Atlas Crystal-Knee Greave Boots', 'feet', parts_f))
    return {'geo_25_sphere_atlas': entries}


# ===============================================================================================================
# 9. GEOMANCER GOGGLES 01–10 (`slot='head'`, `covers_hair=False`, `covers_face=False`, `Gate 2D` & `2E` clean)
# ===============================================================================================================
def build_geo_goggles():
    """Build all 10 standalone 3D Geomancer Goggles (`geo_goggles_01` .. `geo_goggles_10`)."""
    a, b, _up, bk, left, _fn, f_eyes_ex, _fb, _fc, _xe = head_landmarks_exact()
    entries = []
    opal_p = P('geo_opal', 0.02, [], [PN(0.0, 1.0, 'opal_lens', 'geo_brass', 'geo_opal', 0.14)], fabric='beads.glass')
    canyon_p = P('geo_amber', 0.02, [], [PN(0.0, 1.0, 'canyon_visor', 'geo_brass', 'geo_amber', 0.18)], fabric='beads.glass')
    brass_p = P('geo_brass', 0.02, [B('top', 0.0, 0.01, 'solid', 'geo_darkleather')], fabric='metal.bronze')
    slate_p = P('geo_slate', 0.03, [B('top', 0.0, 0.01, 'solid', 'geo_brass')], fabric='metal.iron')
    jade_p = P('geo_jade', 0.02, [B('top', 0.0, 0.01, 'solid', 'white')], fabric='beads.glass')

    c_lv = a + (b - a) * float(f_eyes_ex)
    h_br = first_hit(c_lv, -bk) or 0.104
    c_br = c_lv - bk * (float(h_br) + 0.008)

    # 01: Twin round brass opal-lens goggles with leather strap
    gid = 'geo_goggles_01'
    pts = goggle_head_strap(gid, f_center=float(f_eyes_ex), band_h=0.065)
    for sd, tag in ((-1, 'R'), (1, 'L')):
        pts.extend(goggle_eye_cup(f'{gid}_{tag}', sd * 0.035, r_cup=0.028, depth=0.020, bezel_paint=brass_p, lens_paint=opal_p))
    pts.append(tube(gid + '_bridge', [c_br - left * 0.015, c_br + left * 0.015], 0.006, brass_p, n=8, rigid_joint='Head'))
    entries.append(make_geo_garment(gid, 'Geomancer Opal-Lens Brass Goggles (01)', 'head', pts,
                                    covers_hair=False, covers_face=False))

    # 02: Rectangular brass canyon-tint visor goggles with cream forehead wrap
    gid = 'geo_goggles_02'
    wrap_p = P('geo_cream', 0.04, [
        B('bottom', 0.0, 0.015, 'solid', 'geo_tan'),
        B('top', 0.0, 0.015, 'solid', 'geo_tan'),
    ], [
        PN(0.0, 1.0, 'topographic', 'geo_tan', 'geo_cream', 0.20),
    ])
    fw = crown_band(gid + '_forehead_wrap', wrap_p, f0=0.47, f1=0.67, ease=0.006, flare=0.001, rows=5, n=36)
    fw.rigid_joint = 'Head'
    pts = [fw] + panoramic_visor(gid + '_visor', f_top=0.48, f_bot=0.31, span=0.35, ease=0.016,
                                 frame_paint=brass_p, lens_paint=canyon_p)
    entries.append(make_geo_garment(gid, 'Geomancer Canyon-Tint Visor & Forehead Wrap (02)', 'head', pts,
                                    covers_hair=False, covers_face=False))

    # 03: Asymmetric big-left/small-right dual-lens brass-and-slate goggles
    gid = 'geo_goggles_03'
    pts = goggle_head_strap(gid, f_center=float(f_eyes_ex), band_h=0.065)
    pts.extend(goggle_eye_cup(gid + '_L_big', 0.035, r_cup=0.032, depth=0.023, bezel_paint=brass_p, lens_paint=opal_p))
    pts.extend(goggle_eye_cup(gid + '_R_small', -0.035, r_cup=0.023, depth=0.018, bezel_paint=slate_p, lens_paint=opal_p))
    pts.append(tube(gid + '_bridge', [c_br - left * 0.015, c_br + left * 0.015], 0.007, slate_p, n=8, rigid_joint='Head'))
    entries.append(make_geo_garment(gid, 'Geomancer Asymmetric Dual-Caliber Goggles (03)', 'head', pts,
                                    covers_hair=False, covers_face=False))

    # 04: Wide amber wrap-around visor with twin glowing side-lamps
    gid = 'geo_goggles_04'
    pts = goggle_head_strap(gid, f_center=float(f_eyes_ex), band_h=0.065)
    pts.extend(panoramic_visor(gid + '_visor', f_top=0.48, f_bot=0.30, span=0.38, ease=0.017,
                               frame_paint=brass_p, lens_paint=canyon_p))
    for sd, tag in ((-1, 'R'), (1, 'L')):
        p_lmp, _ = _snap_to_part([pts[0]], c_lv + left * (sd * 0.090) - bk * 0.045, push=0.006)
        pts.append(crystal_vial(f'{gid}_lamp_{tag}', p_lmp, radius=0.014, length=0.038,
                                glass_col='geo_amber', cap_col='geo_brass', axis=(-bk[0], -bk[1], 0.0), joint='Head'))
    entries.append(make_geo_garment(gid, 'Geomancer Wide Amber Side-Lamp Visor (04)', 'head', pts,
                                    covers_hair=False, covers_face=False))

    # 05: Round wire-rimmed scholar spectacles with flip-up left loupe magnifier
    gid = 'geo_goggles_05'
    pts = goggle_head_strap(gid, f_center=float(f_eyes_ex), band_h=0.045, paint=P('geo_brass', 0.02, fabric='metal.gold'))
    for sd, tag in ((-1, 'R'), (1, 'L')):
        pts.extend(goggle_eye_cup(f'{gid}_{tag}', sd * 0.034, r_cup=0.024, depth=0.010, bezel_paint=brass_p, lens_paint=opal_p))
    pts.extend(goggle_eye_cup(gid + '_flip_loupe_L', 0.050, f_eye=float(f_eyes_ex) + 0.09, r_cup=0.019, depth=0.014,
                              bezel_paint=brass_p, lens_paint=canyon_p))
    pts.append(tube(gid + '_bridge', [c_br - left * 0.014, c_br + left * 0.014], 0.005, brass_p, n=8, rigid_joint='Head'))
    entries.append(make_geo_garment(gid, 'Geomancer Flip-Loupe Scholar Spectacles (05)', 'head', pts,
                                    covers_hair=False, covers_face=False))

    # 06: Leather-hooded rectangular goggles with side louver vents
    gid = 'geo_goggles_06'
    louver_p = P('geo_leather', 0.04, [
        B('top', 0.0, 0.015, 'solid', 'geo_brass'),
        B('bottom', 0.0, 0.015, 'solid', 'geo_brass'),
    ], [
        PN(0.0, 1.0, 'lorica_lames', 'geo_brass', 'geo_leather', 0.05),
    ], fabric='leather.polished')
    pts = goggle_head_strap(gid, f_center=float(f_eyes_ex), band_h=0.070, paint=louver_p)
    pts.extend(panoramic_visor(gid + '_shades', f_top=0.47, f_bot=0.32, span=0.36, ease=0.017,
                               frame_paint=louver_p,
                               lens_paint=P('geo_charcoal', 0.02, [B('top', 0.0, 0.02, 'solid', 'geo_brass')], fabric='beads.glass')))
    entries.append(make_geo_garment(gid, 'Geomancer Louvered Leather Dust-Goggles (06)', 'head', pts,
                                    covers_hair=False, covers_face=False))

    # 07: Ribbed-leather green-lens round goggles
    gid = 'geo_goggles_07'
    bellows_p = P('geo_darkleather', 0.04, [
        B('top', 0.0, 0.85, 'stripes', 'geo_brass', 'geo_darkleather', 0.03),
    ], fabric='leather.polished')
    pts = goggle_head_strap(gid, f_center=float(f_eyes_ex), band_h=0.065, paint=bellows_p)
    for sd, tag in ((-1, 'R'), (1, 'L')):
        pts.extend(goggle_eye_cup(f'{gid}_{tag}', sd * 0.035, r_cup=0.027, depth=0.022, bezel_paint=bellows_p, lens_paint=jade_p))
    pts.append(tube(gid + '_bridge', [c_br - left * 0.015, c_br + left * 0.015], 0.007, brass_p, n=8, rigid_joint='Head'))
    entries.append(make_geo_garment(gid, 'Geomancer Green-Crystal Bellows Goggles (07)', 'head', pts,
                                    covers_hair=False, covers_face=False))

    # 08: Right-eye brass crystal monocle with flip-up loupe & forehead strap
    gid = 'geo_goggles_08'
    pts = goggle_head_strap(gid, f_center=float(f_eyes_ex) + 0.04, band_h=0.055)
    pts.extend(goggle_eye_cup(gid + '_monocle_R', -0.035, r_cup=0.030, depth=0.021, bezel_paint=brass_p, lens_paint=opal_p))
    pts.extend(goggle_eye_cup(gid + '_aux_loupe_R', -0.052, f_eye=float(f_eyes_ex) + 0.08, r_cup=0.018, depth=0.015,
                              bezel_paint=brass_p, lens_paint=canyon_p))
    entries.append(make_geo_garment(gid, 'Geomancer Brass Surveyor Monocle & Loupe (08)', 'head', pts,
                                    covers_hair=False, covers_face=False))

    # 09: Iridescent mother-of-pearl wave-frame panoramic visor
    gid = 'geo_goggles_09'
    ivory_frame = P('geo_ivory', 0.03, [B('top', 0.0, 0.01, 'solid', 'geo_brass')], fabric='metal.gold')
    pts = goggle_head_strap(gid, f_center=float(f_eyes_ex), band_h=0.060, paint=ivory_frame)
    pts.extend(panoramic_visor(gid + '_nacre_visor', f_top=0.49, f_bot=0.30, span=0.39, ease=0.017,
                               frame_paint=ivory_frame, lens_paint=opal_p, wave_amp=0.020))
    entries.append(make_geo_garment(gid, 'Geomancer Iridescent Nacre Wave-Visor (09)', 'head', pts,
                                    covers_hair=False, covers_face=False))

    # 10: Triple-lens (green/amber/opal) brass surveyor goggles
    gid = 'geo_goggles_10'
    pts = goggle_head_strap(gid, f_center=float(f_eyes_ex), band_h=0.065)
    pts.extend(goggle_eye_cup(gid + '_R_opal', -0.035, r_cup=0.027, depth=0.020, bezel_paint=brass_p, lens_paint=opal_p))
    pts.extend(goggle_eye_cup(gid + '_L_green', 0.035, r_cup=0.028, depth=0.022, bezel_paint=brass_p, lens_paint=jade_p))
    pts.extend(goggle_eye_cup(gid + '_L_amber_turret', 0.054, f_eye=float(f_eyes_ex) + 0.07, r_cup=0.020, depth=0.018,
                              bezel_paint=brass_p, lens_paint=canyon_p))
    pts.append(tube(gid + '_bridge', [c_br - left * 0.015, c_br + left * 0.015], 0.007, brass_p, n=8, rigid_joint='Head'))
    entries.append(make_geo_garment(gid, 'Geomancer Triple-Lens Turret Goggles (10)', 'head', pts,
                                    covers_hair=False, covers_face=False))

    return entries


# ===============================================================================================================
# 10. GEOMANCER GOGGLES + FACE-MASKS 01–05, 07–10 (SKIP 06! `covers_hair=False`, `covers_face=True`)
# ===============================================================================================================
def build_geo_masks():
    """Build the 9 Geomancer Goggle + Face-Mask combos (`geo_mask_01..05, 07..10`)."""
    a, b, up, bk, left, _fn, f_eyes_ex, _fb, _fc, _xe = head_landmarks_exact()
    entries = []
    opal_p = P('geo_opal', 0.02, [], [PN(0.0, 1.0, 'opal_lens', 'geo_brass', 'geo_opal', 0.14)], fabric='beads.glass')
    canyon_p = P('geo_amber', 0.02, [], [PN(0.0, 1.0, 'canyon_visor', 'geo_brass', 'geo_amber', 0.18)], fabric='beads.glass')
    brass_p = P('geo_brass', 0.02, [B('top', 0.0, 0.01, 'solid', 'geo_darkleather')], fabric='metal.bronze')
    jade_p = P('geo_jade', 0.02, [B('top', 0.0, 0.01, 'solid', 'white')], fabric='beads.glass')

    # 01: Twin opal goggles + dark brown topographic-stitched leather face mask
    gid = 'geo_mask_01'
    pts = goggle_head_strap(gid, f_center=float(f_eyes_ex), band_h=0.065)
    mask01_p = P('geo_darkleather', 0.04, [
        B('top', 0.0, 0.02, 'solid', 'geo_brass'),
        B('bottom', 0.0, 0.02, 'solid', 'geo_brass'),
    ], [
        PN(0.0, 1.0, 'topographic', 'geo_tan', 'geo_darkleather', 0.22),
    ], fabric='leather.polished')
    m01 = sculpted_faceplate(gid + '_mask', mask01_p, f_top=0.38, f_bot=-0.05, ease=0.014, span=0.43)
    m01.rigid_joint = 'Head'
    pts.append(m01)
    for sd, tag in ((-1, 'R'), (1, 'L')):
        pts.extend(goggle_eye_cup(f'{gid}_{tag}', sd * 0.035, r_cup=0.028, depth=0.020, bezel_paint=brass_p, lens_paint=opal_p))
    entries.append(make_geo_garment(gid, 'Geomancer Opal Goggles & Topographic Leather Mask (01)', 'head', pts,
                                    covers_hair=False, covers_face=True))

    # 02: Rectangular brass visor goggles + draped cream-and-sage desert keffiyeh neck/face wrap
    gid = 'geo_mask_02'
    fw2 = crown_band(gid + '_forehead', P('geo_cream', 0.04, [B('bottom', 0.0, 0.015, 'solid', 'geo_sage')]),
                     f0=0.47, f1=0.67, ease=0.006, flare=0.001, rows=5, n=36)
    fw2.rigid_joint = 'Head'
    pts = [fw2] + panoramic_visor(gid + '_visor', f_top=0.48, f_bot=0.31, span=0.35, ease=0.016,
                                  frame_paint=brass_p, lens_paint=canyon_p)
    keff_p = P('geo_cream', 0.04, [
        B('bottom', 0.0, 0.03, 'solid', 'geo_sage'),
        B('top', 0.0, 0.02, 'solid', 'geo_brass'),
    ], [
        PN(0.0, 1.0, 'topographic', 'geo_sage', 'geo_cream', 0.20),
    ])
    pts.extend(draped_face_veil(gid + '_keffiyeh', keff_p, f_top=0.33, z_drop=0.075, ease=0.020))
    entries.append(make_geo_garment(gid, 'Geomancer Canyon Visor & Draped Keffiyeh Wrap (02)', 'head', pts,
                                    covers_hair=False, covers_face=True))

    # 03: Left-eye crystal monocle + ivory bone respirator mask with twin cheek filters
    gid = 'geo_mask_03'
    pts = goggle_head_strap(gid, f_center=float(f_eyes_ex), band_h=0.060)
    bone_p = P('geo_ivory', 0.03, [
        B('top', 0.0, 0.02, 'solid', 'geo_brass'),
        B('bottom', 0.0, 0.02, 'solid', 'geo_slate'),
    ], [
        PN(0.38, 0.62, 'vstripes', 'geo_charcoal', 'geo_ivory', 0.04),
    ], fabric='metal.bronze')
    bm = sculpted_faceplate(gid + '_bone_mask', bone_p, f_top=0.37, f_bot=-0.05, ease=0.015, span=0.43)
    bm.rigid_joint = 'Head'
    pts.append(bm)
    pts.extend(goggle_eye_cup(gid + '_monocle_L', 0.035, r_cup=0.030, depth=0.022, bezel_paint=brass_p, lens_paint=opal_p))
    for sd, tag in ((-1, 'R'), (1, 'L')):
        p_fl, _ = _snap_to_part([bm], a + (b - a) * 0.14 + left * (sd * 0.054) - bk * 0.106, push=0.004)
        fl = rosette(f'{gid}_filter_{tag}', p_fl, -bk + left * (sd * 0.5), up, 0.020, brass_p, n=12, thick=0.012, rigid_joint='Head')
        fl.no_conform = True
        pts.append(fl)
    entries.append(make_geo_garment(gid, 'Geomancer Ivory Bone Respirator & Monocle (03)', 'head', pts,
                                    covers_hair=False, covers_face=True))

    # 04: Wide amber side-lamp visor (`geo_mask_04`)
    gid = 'geo_mask_04'
    pts = goggle_head_strap(gid, f_center=float(f_eyes_ex), band_h=0.065)
    pts.extend(panoramic_visor(gid + '_visor', f_top=0.48, f_bot=0.29, span=0.39, ease=0.017,
                               frame_paint=brass_p, lens_paint=canyon_p))
    c_lv = a + (b - a) * float(f_eyes_ex)
    for sd, tag in ((-1, 'R'), (1, 'L')):
        p_lmp, _ = _snap_to_part([pts[0]], c_lv + left * (sd * 0.090) - bk * 0.045, push=0.006)
        pts.append(crystal_vial(f'{gid}_lamp_{tag}', p_lmp, radius=0.015, length=0.040,
                                glass_col='geo_amber', cap_col='geo_brass', axis=(-bk[0], -bk[1], 0.0), joint='Head'))
    entries.append(make_geo_garment(gid, 'Geomancer Illuminated Amber Lamp-Visor (04)', 'head', pts,
                                    covers_hair=False, covers_face=True))

    # 05: Stone-brow-shielded goggles + cream topographic pleated face mask
    gid = 'geo_mask_05'
    stone_brow = P('geo_stone', 0.04, [
        B('bottom', 0.0, 0.02, 'solid', 'geo_brass'),
    ], [
        PN(0.0, 1.0, 'calcified_stone', 'geo_cream', 'geo_stone', 0.18),
    ])
    sb = crown_band(gid + '_stone_brow', stone_brow, f0=0.46, f1=0.66, ease=0.007, flare=0.001, rows=5, n=36)
    sb.rigid_joint = 'Head'
    pts = [sb]
    for sd, tag in ((-1, 'R'), (1, 'L')):
        pts.extend(goggle_eye_cup(f'{gid}_{tag}', sd * 0.035, r_cup=0.026, depth=0.019, bezel_paint=brass_p, lens_paint=canyon_p))
    pleat_p = P('geo_cream', 0.04, [
        B('bottom', 0.0, 0.03, 'solid', 'geo_tan'),
        B('top', 0.0, 0.02, 'solid', 'geo_brass'),
    ], [
        PN(0.0, 1.0, 'topographic', 'geo_tan', 'geo_cream', 0.20),
    ])
    pts.extend(draped_face_veil(gid + '_pleated_mask', pleat_p, f_top=0.34, z_drop=0.075, ease=0.020))
    entries.append(make_geo_garment(gid, 'Geomancer Stone-Brow Goggles & Pleated Mask (05)', 'head', pts,
                                    covers_hair=False, covers_face=True))

    # 07: Round brass goggles + dark ribbed leather respirator with twin green crystal filters
    gid = 'geo_mask_07'
    pts = goggle_head_strap(gid, f_center=float(f_eyes_ex), band_h=0.065)
    rib_mask_p = P('geo_darkleather', 0.04, [
        B('top', 0.0, 0.02, 'solid', 'geo_brass'),
        B('bottom', 0.0, 0.02, 'solid', 'geo_brass'),
    ], [
        PN(0.35, 0.65, 'lorica_lames', 'geo_brass', 'geo_darkleather', 0.06),
    ], fabric='leather.polished')
    rm = sculpted_faceplate(gid + '_respirator', rib_mask_p, f_top=0.37, f_bot=-0.05, ease=0.015, span=0.43)
    rm.rigid_joint = 'Head'
    pts.append(rm)
    for sd, tag in ((-1, 'R'), (1, 'L')):
        pts.extend(goggle_eye_cup(f'{gid}_{tag}', sd * 0.035, r_cup=0.027, depth=0.020, bezel_paint=brass_p, lens_paint=jade_p))
        p_fl, _ = _snap_to_part([rm], a + (b - a) * 0.14 + left * (sd * 0.054) - bk * 0.106, push=0.004)
        fl = rosette(f'{gid}_green_filter_{tag}', p_fl, -bk + left * (sd * 0.5), up, 0.022, jade_p, n=12, thick=0.014, rigid_joint='Head')
        fl.no_conform = True
        pts.append(fl)
    entries.append(make_geo_garment(gid, 'Geomancer Green-Crystal Filter Respirator & Goggles (07)', 'head', pts,
                                    covers_hair=False, covers_face=True))

    # 08: Asymmetric half-leather / half-ivory bone mask with left brass monocle
    gid = 'geo_mask_08'
    pts = goggle_head_strap(gid, f_center=float(f_eyes_ex), band_h=0.060)
    split_mask_p = P('geo_ivory', 0.04, [
        B('top', 0.0, 0.02, 'solid', 'geo_brass'),
        B('bottom', 0.0, 0.02, 'solid', 'geo_brass'),
    ], [
        PN(0.0, 0.50, 'topographic', 'geo_tan', 'geo_darkleather', 0.20),
        PN(0.50, 1.0, 'calcified_stone', 'geo_brass', 'geo_ivory', 0.16),
    ], fabric='leather.polished')
    sm = sculpted_faceplate(gid + '_split_mask', split_mask_p, f_top=0.38, f_bot=-0.05, ease=0.015, span=0.43)
    sm.rigid_joint = 'Head'
    pts.append(sm)
    pts.extend(goggle_eye_cup(gid + '_monocle_L', 0.035, r_cup=0.030, depth=0.022, bezel_paint=brass_p, lens_paint=opal_p))
    entries.append(make_geo_garment(gid, 'Geomancer Split Bone-Leather Mask & Monocle (08)', 'head', pts,
                                    covers_hair=False, covers_face=True))

    # 09: Iridescent panoramic visor + sculpted ivory-and-slate vented face mask
    gid = 'geo_mask_09'
    ivory_frame = P('geo_ivory', 0.03, [B('top', 0.0, 0.01, 'solid', 'geo_brass')], fabric='metal.gold')
    pts = goggle_head_strap(gid, f_center=float(f_eyes_ex), band_h=0.060, paint=ivory_frame)
    pts.extend(panoramic_visor(gid + '_nacre_visor', f_top=0.49, f_bot=0.31, span=0.39, ease=0.017,
                               frame_paint=ivory_frame, lens_paint=opal_p, wave_amp=0.018))
    vent_mask_p = P('geo_ivory', 0.03, [
        B('top', 0.0, 0.025, 'solid', 'geo_brass'),
        B('bottom', 0.0, 0.025, 'solid', 'geo_slate'),
    ], [
        PN(0.32, 0.68, 'lorica_lames', 'geo_slate', 'geo_ivory', 0.06),
    ], fabric='metal.bronze')
    vm = sculpted_faceplate(gid + '_vent_mask', vent_mask_p, f_top=0.34, f_bot=-0.05, ease=0.015, span=0.43)
    vm.rigid_joint = 'Head'
    pts.append(vm)
    entries.append(make_geo_garment(gid, 'Geomancer Nacre Panorama Visor & Ivory Faceplate (09)', 'head', pts,
                                    covers_hair=False, covers_face=True))

    # 10: Multi-loupe left-eye surveyor goggles + draped cream topographic face veil
    gid = 'geo_mask_10'
    pts = goggle_head_strap(gid, f_center=float(f_eyes_ex), band_h=0.065)
    pts.extend(goggle_eye_cup(gid + '_R_opal', -0.035, r_cup=0.027, depth=0.020, bezel_paint=brass_p, lens_paint=opal_p))
    pts.extend(goggle_eye_cup(gid + '_L_green', 0.035, r_cup=0.028, depth=0.022, bezel_paint=brass_p, lens_paint=jade_p))
    pts.extend(goggle_eye_cup(gid + '_L_amber_loupe', 0.054, f_eye=float(f_eyes_ex) + 0.07, r_cup=0.020, depth=0.018,
                              bezel_paint=brass_p, lens_paint=canyon_p))
    veil_p = P('geo_cream', 0.04, [
        B('bottom', 0.0, 0.03, 'solid', 'geo_brass'),
        B('top', 0.0, 0.02, 'solid', 'geo_tan'),
    ], [
        PN(0.0, 1.0, 'topographic', 'geo_tan', 'geo_cream', 0.22),
    ])
    pts.extend(draped_face_veil(gid + '_topo_veil', veil_p, f_top=0.34, z_drop=0.075, ease=0.020))
    entries.append(make_geo_garment(gid, 'Geomancer Triple-Loupe Goggles & Topographic Veil (10)', 'head', pts,
                                    covers_hair=False, covers_face=True))

    return entries


# ===============================================================================================================
# 11. MAIN BUILDER PIPELINE (Both `mpfb_male` and `mpfb_female` + Standard `geomancers_manifest.json`)
# ===============================================================================================================
OUTFIT_BUILDERS = [
    build_geo_01_sultan_strider,
    build_geo_02_obelisk_acolyte,
    build_geo_03_ochre_lithomancer,
    build_geo_04_crystal_warden,
    build_geo_05_dune_chevalier,
    build_geo_06_chime_oracle,
    build_geo_07_exo_rig_engineer,
    build_geo_08_calcified_nomad,
    build_geo_09_amber_alchemist,
    build_geo_10_basalt_veteran,
    build_geo_13_bamboo_surveyor,
    build_geo_14_lantern_mason,
    build_geo_15_crescent_sage,
    build_geo_19_field_cartographer,
    build_geo_20_geode_delver,
    build_geo_23_aether_scout,
    build_geo_24_jade_resonance_sage,
    build_geo_25_sphere_atlas,
]

FACE_COVERED_TIERS = {
    'geo_05_dune_chevalier',
    'geo_06_chime_oracle',
    'geo_08_calcified_nomad',
    'geo_09_amber_alchemist',
    'geo_14_lantern_mason',
}


def build_all_for_body(body_id):
    """Build all 18 Geomancer outfits + 10 Goggles + 9 Face-Masks for `body_id`."""
    t0 = time.time()
    set_body(body_id)
    entries = []
    outfits_map = {}

    for fn in OUTFIT_BUILDERS:
        res = fn()
        for ok, ents in res.items():
            entries.extend(ents)
            outfits_map[ok] = {e['slot']: e['id'] for e in ents}

    gog_entries = build_geo_goggles()
    entries.extend(gog_entries)

    mask_entries = build_geo_masks()
    entries.extend(mask_entries)

    dt = time.time() - t0
    print(f"[{body_id}] Built {len(entries)} Geomancer pieces ({len(outfits_map)} outfits + {len(gog_entries)} goggles + {len(mask_entries)} masks) in {dt:.1f}s")
    return entries, outfits_map


def _build_peoples_entry(outfits_m, outfits_f):
    """Build `peoples_entry` preserving 100% of tier keys, shares, labels, and `hold` props from `data/peoples.json`."""
    peoples_data = json.loads((ROOT / 'data' / 'peoples.json').read_text(encoding='utf-8'))
    orig = next(p for p in peoples_data['peoples'] if p.get('id') == 'geomancers')
    pe = copy.deepcopy(orig)
    for sex_key, omap in (('male', outfits_m), ('female', outfits_f)):
        sex_out = pe.setdefault('outfits', {}).setdefault(sex_key, {})
        for tid, slot_map in omap.items():
            cur = dict(sex_out.get(tid) or {})
            cur['type'] = cur.get('type', 'geomancer')
            for sl in ('head', 'torso', 'back', 'gloves', 'legs', 'feet'):
                cur.pop(sl, None)
            for sl, pid in slot_map.items():
                cur[sl] = pid
            if sex_key == 'male' and tid in FACE_COVERED_TIERS:
                cur['beard'] = None
            cur['label'] = pe.get('tier_labels', {}).get(tid, cur.get('label', tid))
            sex_out[tid] = cur
    return pe


def main():
    t_start = time.time()
    with geomancers_motif_scope():
        male_entries, outfits_m = build_all_for_body('mpfb_male')
        female_entries, outfits_f = build_all_for_body('mpfb_female')

    kit_entries = list(male_entries) + list(female_entries)
    peoples_entry = _build_peoples_entry(outfits_m, outfits_f)

    manifest = {
        'culture': 'geomancers',
        'kit_entries': kit_entries,
        'peoples_entry': peoples_entry,
    }
    manifest_path = CULTURES_DIR / 'geomancers_manifest.json'
    manifest_path.write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8')
    print(
        f"Saved manifest to {manifest_path} "
        f"(kit_entries={len(kit_entries)}, male={len(male_entries)}, female={len(female_entries)}, "
        f"tiers={len(peoples_entry['tiers'])}) in {time.time() - t_start:.1f}s"
    )


if __name__ == '__main__':
    main()
