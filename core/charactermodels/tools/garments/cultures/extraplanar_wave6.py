"""The Extraplanar Entities Kit — Wave 6: Surrealist & Cosmic Visionary Entities (`ext6_*`).

Compiles 64 bespoke procedural extraplanar pieces (`32` `mpfb_male` `ext6_m_*` +
`32` `mpfb_female` `ext6_f_*`, 100% M+F parity) for six new Extraplanar archetypes,
each paired with a unique subtle/translucent aura:

1. **Op-Art Ink Oculist (`monochrome_oculist` — Ref Pic 1, Bipedal, 6 slots)**:
   - Surrealist ivory-parchment & pitch-black ink split silhouette inlaid with concentric vinyl bullseye target-eyes,
     head dissolving into a tall rising plume of black/ivory ink ribbons & giant ciliated magenta/coral target-oculi,
     paired with the subtle translucent monochrome `op_art_starburst` aura.
2. **Vesper Carillon (`vesper_carillon` — Ref Pic 3, Hovering, 5 slots)**:
   - Headless floating cracked antique bronze church bell & swinging clapper inside a spiked golden sunburst-astrolabe halo,
     verdigris-sage liturgical robes, fluttering stole ribbons & brass wrist-bangles + `tolling_sonic_halo` aura.
3. **Tesseract Weaver (`tesseract_weaver` — Ref Pic 5, Hovering, 5 slots)**:
   - Nested 45-deg prismatic rainbow-glass square-spiral hologram head around a dark void with slanted white eyes,
     floating holographic square-meander wings, faceted porcelain/amethyst chassis & forearm bow + `hologram_fracture` aura.
4. **Chained Wormhole Titan (`chained_wormhole` — Ref Pic 6, Hovering, 5 slots)**:
   - Deep parallax starfield-nebula body with 4-point white star-flare visor, bound in heavy crossing golden chains
     ending in hanging golden lantern-locks, trailing purple-nebula wisps + `twin_wormholes` aura.
5. **Alabaster Eidolon (`alabaster_eidolon` — Ref Pic 7, Hovering, 5 slots)**:
   - Sculpted ivory-alabaster seraph cleft down the face & sternum by a jagged pitch-black void rift,
     crowned by three horizontal luminous ring halos & gossamer light-ribbon wings + `ascendant_light_veil` aura.
6. **Solar Eclipse Colossus (`solar_eclipse` — Ref Pic 8, Bipedal, 6 slots)**:
   - Pitch-black total solar eclipse sphere head ringed by roaring white-gold coronal prominence tongues,
     solar-fissured obsidian body & incandescent white-gold plasma hands + `solar_corona` aura.

Run standalone:
    python -u tools/garments/cultures/extraplanar_wave6.py
"""
from contextlib import contextmanager
import json
import math
import os
os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
os.environ.setdefault('OMP_NUM_THREADS', '1')
import sys
import time
from pathlib import Path
import numpy as np

CULTURES_DIR = Path(__file__).resolve().parent
ROOT = CULTURES_DIR.parents[2]
if str(ROOT / 'tools') not in sys.path:
    sys.path.insert(0, str(ROOT / 'tools'))
if str(CULTURES_DIR) not in sys.path:
    sys.path.insert(0, str(CULTURES_DIR))

from garments import core
from garments import paint as paint_mod
from garments.core import J, head_frame, chest_front, set_body
from garments.paint import P, PN, C
from garments.types.torso import torso_tube
from garments.types.limbs import sleeves, full_gloves, trousers
from garments.types.armor import cuirass_plate, sculpted_greaves, sculpted_vambraces
from garments.types.footwear import boots

from extraplanar_wave5 import (
    FULL_HEAD_HIDE_PARTS,
    bl_to_gl_pt,
    select_body_tris,
    apply_custom_hide,
    hide_full_body,
    assemble_garment,
    tag_vfx,
    _part_raw,
    _mp,
    catmull_spline,
    sweep_tube,
    ellipsoid_part,
    crystal_prism,
    torus_ring,
)

# ===============================================================================================================
# Scoped Palette Colors (Linear RGB, `ext6_` prefixed)
# ===============================================================================================================
EXT6_COLORS = {
    # 1. Monochrome Oculist (Pic 1)
    'ext6_ivory_parch':   (0.925, 0.905, 0.875),
    'ext6_ink_void':      (0.016, 0.015, 0.020),
    'ext6_target_pink':   (0.950, 0.160, 0.560),
    'ext6_target_coral':  (0.960, 0.340, 0.140),
    'ext6_target_lime':   (0.280, 0.860, 0.280),
    'ext6_target_violet': (0.480, 0.280, 0.860),
    # 2. Vesper Carillon (Pic 3)
    'ext6_sage_cloth':    (0.180, 0.280, 0.230),
    'ext6_sage_dark':     (0.085, 0.145, 0.120),
    'ext6_bell_bronze':   (0.560, 0.420, 0.200),
    'ext6_halo_gold':     (0.940, 0.760, 0.320),
    'ext6_ashen_skin':    (0.680, 0.690, 0.660),
    # 3. Tesseract Weaver (Pic 5)
    'ext6_holo_white':    (0.930, 0.920, 0.960),
    'ext6_amethyst_dk':   (0.160, 0.085, 0.260),
    'ext6_amethyst_md':   (0.420, 0.240, 0.640),
    'ext6_prism_cyan':    (0.450, 0.920, 1.000),
    # 4. Chained Wormhole (Pic 6)
    'ext6_chain_gold':    (0.980, 0.780, 0.240),
    'ext6_nebula_purple': (0.480, 0.120, 0.880),
    'ext6_cosmos_void':   (0.015, 0.010, 0.032),
    # 5. Alabaster Eidolon (Pic 7)
    'ext6_alabaster':     (0.950, 0.940, 0.920),
    'ext6_halo_ivory':    (1.000, 0.950, 0.820),
    # 6. Solar Eclipse (Pic 8)
    'ext6_char_obsidian': (0.042, 0.026, 0.018),
    'ext6_solar_gold':    (1.000, 0.780, 0.220),
    'ext6_solar_white':   (1.000, 0.960, 0.780),
}
for _k, _v in EXT6_COLORS.items():
    C.setdefault(_k, _v)

EXT6_MOTIFS = {
    'ext6_surreal_ink_targets',
    'ext6_sage_pleats',
    'ext6_alabaster_rift',
    'ext6_solar_fissure',
}


def _ext6_custom_motif(style, w, h, fg, bg, aspect=1.0):
    H, W = max(h, 1), max(w, 1)
    img = np.empty((H, W, 3), dtype=np.float64)
    img[:] = bg
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / W
    v = (yy + 0.5) / H

    if style == 'ext6_surreal_ink_targets':
        # Asymmetric cracked ivory parchment vs flowing pitch-black ink + concentric polychrome vinyl targets (Pic 1!)
        ink_split = (u + 0.14 * np.sin(v * 11.0)) > 0.56
        cracks = np.abs(np.sin(u * 37.0 + 2.2 * np.cos(v * 23.0))) < 0.045
        img[:] = C['ext6_ivory_parch']
        img[cracks] = (0.55, 0.53, 0.50)
        img[ink_split] = C['ext6_ink_void']
        # Scatter concentric bullseye circles across torso/limbs
        gu = (u * 5.0) % 1.0 - 0.5
        gv = (v * 5.0) % 1.0 - 0.5
        cid = (np.floor(u * 5.0) * 7.0 + np.floor(v * 5.0) * 13.0) % 4.0
        rr = np.hypot(gu, gv)
        has_t = ((np.floor(u * 5.0) + np.floor(v * 5.0)) % 2) == 0
        outer = has_t & (rr < 0.36) & (rr >= 0.22)
        mid   = has_t & (rr < 0.22) & (rr >= 0.10)
        core_d = has_t & (rr < 0.10)
        pal = [C['ext6_target_coral'], C['ext6_target_pink'], C['ext6_target_lime'], C['ext6_target_violet']]
        for pi_c, col_t in enumerate(pal):
            m_k = (cid >= pi_c) & (cid < pi_c + 1.0)
            img[outer & m_k] = col_t
        img[mid] = C['ext6_ivory_parch']
        img[core_d] = C['ext6_ink_void']
        return np.clip(img, 0.0, 1.0)

    elif style == 'ext6_sage_pleats':
        # Draped antique verdigris-sage liturgical folds with subtle golden dust highlights (Pic 3!)
        pleat = 0.5 + 0.5 * np.sin(u * 2.0 * math.pi * 16.0 + 0.6 * np.sin(v * 9.0))
        img[:] = (
            np.asarray(C['ext6_sage_dark'])[None, None, :] * (1.0 - pleat)[:, :, None]
            + np.asarray(C['ext6_sage_cloth'])[None, None, :] * pleat[:, :, None]
        )
        hem_gold = v > 0.92
        img[hem_gold] = C['ext6_bell_bronze']
        return np.clip(img, 0.0, 1.0)

    elif style == 'ext6_alabaster_rift':
        # Smooth ivory alabaster marble with a jagged vertical pitch-black void fissure down the center (Pic 7!)
        vein = 0.94 + 0.06 * np.sin(u * 24.0 + 2.5 * np.cos(v * 18.0))
        img[:] = np.asarray(C['ext6_alabaster'])[None, None, :] * vein[:, :, None]
        # Front-center in torso_tube UVs sits around u=0.5 (or u near 0.25/0.75 depending on seam); add subtle marble striation
        jagged = np.abs(np.sin(u * math.pi * 2.0)) < (0.16 * (1.0 - 0.65 * v) + 0.04 * np.sin(v * 31.0))
        only_front = np.cos(u * math.pi * 2.0) < -0.2
        rift = jagged & only_front
        img[rift] = C['ext6_ink_void']
        return np.clip(img, 0.0, 1.0)

    elif style == 'ext6_solar_fissure':
        # Cracked dark charcoal-obsidian veined with glowing solar-gold plasma cracks & bright upper collar flare (Pic 8!)
        img[:] = C['ext6_char_obsidian']
        f1 = np.sin(u * 26.0 + 2.6 * np.sin(v * 17.0 + u * 9.0))
        f2 = np.cos(v * 22.0 - 2.4 * np.cos(u * 19.0))
        vein = np.abs(f1 * f2) < 0.085
        hot = np.abs(f1 * f2) < 0.032
        img[vein] = C['ext6_solar_gold']
        img[hot] = C['ext6_solar_white']
        # Blazing white-gold upper shoulder/collarbone corona wash (`v < 0.22`)
        top_flare = np.clip((0.24 - v) / 0.24 + 0.08 * np.sin(u * 18.0), 0.0, 1.0)
        mask_top = top_flare > 0.35
        img[mask_top] = C['ext6_solar_white']
        return np.clip(img, 0.0, 1.0)

    return np.clip(img, 0.0, 1.0)


@contextmanager
def wave6_motif_scope():
    orig_motif = paint_mod.motif

    def _wrapped_motif(style, w, h, fg, bg, aspect=1.0):
        if style in EXT6_MOTIFS:
            return _ext6_custom_motif(style, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped_motif
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===============================================================================================================
# 1. OP-ART INK OCULIST (`monochrome_oculist` — Ref Pic 1, Bipedal, 6 slots)
# ===============================================================================================================
def _build_monochrome_oculist(sex):
    entries = []
    surreal_p = _mp('ext6_ivory_parch', 'ceramic.mask.porcelain', 'ext6_surreal_ink_targets', 'ext6_ink_void', grain=0.008)
    ivory_p   = _mp('ext6_ivory_parch', 'ceramic.mask.porcelain', grain=0.006)
    ink_p     = _mp('ext6_ink_void', 'ceramic.mask.porcelain', grain=0.004)
    pink_p    = _mp('ext6_target_pink', 'ceramic.mask.porcelain', grain=0.0)
    coral_p   = _mp('ext6_target_coral', 'ceramic.mask.porcelain', grain=0.0)
    lime_p    = _mp('ext6_target_lime', 'ceramic.mask.porcelain', grain=0.0)
    viol_p    = _mp('ext6_target_violet', 'ceramic.mask.porcelain', grain=0.0)

    a_hd, b_hd, up_h, bk_h, left_h = head_frame()
    fwd = np.array([0.0, -1.0, 0.0])
    up_w = np.array([0.0, 0.0, 1.0])

    pink_glow  = {'kind': 'emissive_blaze', 'color': '#ff3898', 'gain': 1.45, 'pulse': 0.12}
    coral_glow = {'kind': 'emissive_blaze', 'color': '#ff6830', 'gain': 1.45, 'pulse': 0.12}

    def _add_target_disc(parts_list, pfx_d, center, normal_v, rad, rim_p, core_p, joint, vfx_rim=None):
        parts_list.append(ellipsoid_part(
            pfx_d + '_outer', center, (rad, rad * 0.22, rad), ink_p, joint,
            axes=(left_h, normal_v, up_h), n=14, rows=6
        ))
        parts_list.append(ellipsoid_part(
            pfx_d + '_band', center + normal_v * 0.005, (rad * 0.76, rad * 0.20, rad * 0.76), rim_p, joint,
            axes=(left_h, normal_v, up_h), n=14, rows=6, vfx=vfx_rim
        ))
        parts_list.append(ellipsoid_part(
            pfx_d + '_ivory', center + normal_v * 0.010, (rad * 0.44, rad * 0.16, rad * 0.44), ivory_p, joint,
            axes=(left_h, normal_v, up_h), n=12, rows=5
        ))
        parts_list.append(ellipsoid_part(
            pfx_d + '_pupil', center + normal_v * 0.015, (rad * 0.20, rad * 0.14, rad * 0.20), core_p, joint,
            axes=(left_h, normal_v, up_h), n=10, rows=5
        ))

    # --- 1A. HEAD: ext6_{s}_oculist_plume (Head Dissolving into Rising Ivory/Black Ink Plume & Ciliated Target Oculi — Pic 1!) ---
    gid_h = f'ext6_{sex}_oculist_plume'
    parts_h = []
    nk = J('Neck')
    hc = np.array([0.0, float(a_hd[1]) - 0.004, float(a_hd[2]) + 0.085])

    # Tapered surrealist ivory-parchment plume column rising seamlessly from the neck upward (`+0.36m`)
    plume_pts = catmull_spline([
        nk - up_w * 0.025,
        hc - up_h * 0.02,
        hc + up_h * 0.16 + left_h * 0.018,
        hc + up_h * 0.36 - left_h * 0.015,
    ], 12)
    parts_h.append(sweep_tube(
        gid_h + '_ivory_column', plume_pts,
        [0.068, 0.078, 0.115, 0.135, 0.092], ivory_p, n=16, rigid_joint='Head', scale_xy=(1.15, 0.55), ref_dir=left_h
    ))

    # 6 Sinuous Undulating Black-Ink Ribbons spiraling upward around the ivory plume (`Pic 1` signature silhouette!)
    for ri in range(6):
        u_r = (ri / 5.0) * 2.0 - 1.0
        r_pts = catmull_spline([
            nk + left_h * (u_r * 0.065) - bk_h * 0.02,
            hc + left_h * (u_r * 0.115 + 0.03 * math.sin(ri * 2.1)) + up_h * 0.06 - bk_h * 0.025,
            hc + left_h * (u_r * 0.155 - 0.04 * math.cos(ri * 1.7)) + up_h * 0.22 - bk_h * 0.015,
            hc + left_h * (u_r * 0.210 + 0.05 * math.sin(ri * 2.9)) + up_h * 0.42,
        ], 12)
        parts_h.append(sweep_tube(
            f'{gid_h}_ink_ribbon_{ri}', r_pts,
            [0.012, 0.022, 0.026, 0.005], ink_p, n=7, rigid_joint='Head', scale_xy=(1.55, 0.25), ref_dir=left_h
        ))

    # Lower Coral-Orange Ciliated Target Eye (throat/face height) + Giant Upper Hot-Pink Ciliated Target Eye (`Pic 1`!)
    oc_low = hc + up_h * 0.065 - bk_h * 0.068 - left_h * 0.012
    _add_target_disc(parts_h, gid_h + '_eye_low', oc_low, -bk_h, 0.058, coral_p, ink_p, 'Head', vfx_rim=coral_glow)
    for ci in range(16):
        ca = (ci / 16.0) * 2.0 * math.pi
        cd = left_h * math.cos(ca) + up_h * math.sin(ca)
        parts_h.append(sweep_tube(
            f'{gid_h}_cilia_low_{ci}', [oc_low + cd * 0.054, oc_low + cd * 0.082],
            [0.004, 0.0015], ivory_p if ci % 2 == 0 else ink_p, n=5, rigid_joint='Head'
        ))

    oc_hi = hc + up_h * 0.245 - bk_h * 0.065 + left_h * 0.015
    _add_target_disc(parts_h, gid_h + '_eye_hi', oc_hi, -bk_h, 0.086, pink_p, ink_p, 'Head', vfx_rim=pink_glow)
    for ci in range(20):
        ca = (ci / 20.0) * 2.0 * math.pi
        cd = left_h * math.cos(ca) + up_h * math.sin(ca)
        parts_h.append(sweep_tube(
            f'{gid_h}_cilia_hi_{ci}', [oc_hi + cd * 0.080, oc_hi + cd * 0.118],
            [0.005, 0.0018], ink_p, n=5, rigid_joint='Head'
        ))

    ent_h = assemble_garment(
        gid_h, 'Op-Art Oculist Ink-Ribbon Plume & Ciliated Target Oculi', 'head', parts_h,
        covers_hair=True, covers_face=True
    )
    ent_h['hide_parts'] = list(FULL_HEAD_HIDE_PARTS)
    apply_custom_hide(ent_h, select_body_tris(('Head', 'Neck'), weight_thresh=0.20, mode='any'))
    entries.append(ent_h)

    # --- 1B. TORSO: ext6_{s}_oculist_body (Asymmetric Ivory/Ink Body, 3D Vinyl Target Discs & Subtle B&W `op_art_starburst` Aura!) ---
    gid_t = f'ext6_{sex}_oculist_body'
    parts_t = []
    oc_body = torso_tube(
        gid_t + '_skin', core.TOP + 0.010, core.WAIST - 0.012, ease=0.008,
        paint=surreal_p, n=36, rows=14
    )
    oc_body.no_conform = True
    parts_t.append(oc_body)

    oc_slv = sleeves(gid_t + '_ink_arms', 'elbow', 0.007, ink_p, ease_end=0.009, rows=8, n=16)
    for sp in oc_slv:
        sp.no_conform = True
    parts_t.extend(oc_slv)

    # 5 Sculpted 3D Concentric Vinyl Target-Eye Medallions inlaid asymmetrically on torso (`Pic 1`!)
    chest_targets = [
        (core.TOP - 0.01,   0.088, 0.036, lime_p),
        (core.CHEST + 0.02, 0.068, 0.040, coral_p),
        (core.CHEST - 0.05, -0.025, 0.044, ink_p),
        (core.WAIST + 0.07, -0.052, 0.038, coral_p),
        (core.WAIST + 0.04,  0.058, 0.034, viol_p),
    ]
    for ti, (zt, xt, rt, p_t) in enumerate(chest_targets):
        tc = chest_front(zt, 0.024, x=xt)
        _add_target_disc(parts_t, f'{gid_t}_tdisc_{ti}', tc, fwd, rt, p_t, ink_p, 'Spine2' if ti < 3 else 'Spine1')

    # Coiling Black Ink Ribbon wrapping diagonally from shoulder across abdomen (`Pic 1`!)
    coil_pts = catmull_spline([
        chest_front(core.TOP - 0.01, 0.032, x=-0.085),
        chest_front(core.CHEST - 0.03, 0.042, x=0.015),
        chest_front(core.WAIST + 0.03, 0.042, x=-0.045),
        np.array([0.155, -0.02, core.WAIST + 0.02]),
    ], 12)
    parts_t.append(sweep_tube(gid_t + '_ink_coil', coil_pts, [0.012, 0.020, 0.018, 0.008], ink_p, n=8, rigid_joint='Spine2'))

    ent_t = assemble_garment(
        gid_t, 'Op-Art Oculist Surrealist Target Body & Monochrome Starburst Aura', 'torso', parts_t,
        auras=[{'kind': 'op_art_starburst', 'bone': 'Spine2', 'offset': [0.0, 0.08, 0.0], 'scale': 1.46}]
    )
    hide_full_body(ent_t)
    entries.append(ent_t)

    # --- 1C. BACK: ext6_{s}_oculist_discs (Floating Surrealist Vinyl Ink Discs & Tendrils — Pic 1!) ---
    gid_b = f'ext6_{sex}_oculist_discs'
    parts_b = []
    disc_specs = [
        (-0.34, 0.14, core.SHOULDER + 0.12, 0.085, ink_p),
        ( 0.36, 0.14, core.SHOULDER + 0.10, 0.095, coral_p),
        (-0.28, 0.12, core.WAIST + 0.10,    0.062, viol_p),
        ( 0.30, 0.12, core.WAIST + 0.14,    0.072, pink_p),
    ]
    for di, (dx, dy, dz, dr, dp) in enumerate(disc_specs):
        dc = np.array([dx, dy, dz])
        kin_d = {'bone': 'Spine2', 'motion': 'bob', 'speed': 1.45, 'amp': 0.014, 'phase': di * 1.2, 'center_gl': bl_to_gl_pt(dc)}
        parts_b.append(ellipsoid_part(
            f'{gid_b}_vdisc_{di}', dc, (dr, 0.012, dr), ink_p, 'Spine2', n=16, rows=7,
            vfx={'kind': 'standard', 'kinetic': kin_d}
        ))
        parts_b.append(torus_ring(
            f'{gid_b}_vring_{di}', dc - np.array([0.0, 0.008, 0.0]), fwd, dr * 0.62, 0.010, 0.006, dp, 'Spine2',
            n_major=18, n_minor=6, vfx={'kind': 'standard', 'kinetic': kin_d}
        ))
    entries.append(assemble_garment(gid_b, 'Op-Art Oculist Floating Vinyl Discs', 'back', parts_b))

    # --- 1D. GLOVES: ext6_{s}_oculist_hands (Pitch-Black Void Arms & Curling Ink Tendrils — Pic 1!) ---
    gid_g = f'ext6_{sex}_oculist_hands'
    parts_g = list(full_gloves(gid_g, ink_p, ink_p, ink_p, f0=0.14, ease=0.006))
    for sgn, side, tag in ((1.0, 'Left', 'L'), (-1.0, 'Right', 'R')):
        el, wr = J(side + 'ForeArm'), J(side + 'Hand')
        t_pts = catmull_spline([
            el + np.array([sgn * 0.03, 0.0, 0.02]),
            0.5 * (el + wr) + np.array([sgn * 0.085, -0.02, 0.03]),
            wr + np.array([sgn * 0.065, -0.03, -0.05]),
        ], 9)
        parts_g.append(sweep_tube(f'{gid_g}_tendril_{tag}', t_pts, [0.008, 0.012, 0.003], ink_p, n=6, rigid_joint=side + 'ForeArm'))
    ent_g = assemble_garment(gid_g, 'Op-Art Oculist Pitch-Black Ink Arms', 'gloves', parts_g)
    ent_g['hide_parts'] = ['Human.fingernails']
    entries.append(ent_g)

    # --- 1E. LEGS & 1F. FEET ---
    gid_l = f'ext6_{sex}_oculist_legs'
    parts_l = list(trousers(gid_l, surreal_p, ease=0.008, cuff=core.ANKLE + 0.04, bag=0.003))
    for lp in parts_l:
        lp.no_conform = True
    ent_l = assemble_garment(gid_l, 'Op-Art Oculist Split Ivory-Ink Legs', 'legs', parts_l, legged=True)
    hide_full_body(ent_l)
    entries.append(ent_l)

    gid_f = f'ext6_{sex}_oculist_steps'
    parts_f = boots(gid_f, ink_p, ink_p, top=0.22, wraps=0, ease_top=0.012)
    entries.append(assemble_garment(gid_f, 'Op-Art Oculist Void-Ink Steps', 'feet', parts_f))
    return entries


# ===============================================================================================================
# 2. VESPER CARILLON (`vesper_carillon` — Ref Pic 3, Headless Floating Bronze Bell & Sunburst Halo, Hovering)
# ===============================================================================================================
def _build_vesper_carillon(sex):
    entries = []
    sage_p   = _mp('ext6_sage_cloth', 'cloth.silk', 'ext6_sage_pleats', 'ext6_sage_dark', grain=0.010)
    bronze_p = _mp('ext6_bell_bronze', 'ceramic.mask.porcelain', grain=0.010)
    gold_p   = _mp('ext6_halo_gold', 'ceramic.mask.porcelain', grain=0.006)
    ashen_p  = _mp('ext6_ashen_skin', 'ceramic.mask.porcelain', grain=0.008)
    void_p   = _mp('ext6_ink_void', 'ceramic.mask.porcelain', grain=0.0)

    a_hd, b_hd, up_h, bk_h, left_h = head_frame()
    fwd = np.array([0.0, -1.0, 0.0])
    up_w = np.array([0.0, 0.0, 1.0])

    halo_glow = {'kind': 'emissive_blaze', 'color': '#ffd978', 'gain': 1.25, 'pulse': 0.08}
    bronze_gl = {'kind': 'emissive_blaze', 'color': '#c89648', 'gain': 0.85, 'pulse': 0.06}

    # --- 2A. HEAD: ext6_{s}_carillon_bell (HEADLESS! Floating Antique Bronze Bell & Spiked Sunburst Astrolabe Halo — Pic 3!) ---
    gid_h = f'ext6_{sex}_carillon_bell'
    parts_h = []
    # Float bell cleanly in mid-air above empty collar (`no neck mesh` -> eerie headless levitation!)
    bell_c = np.array([0.0, float(a_hd[1]), float(a_hd[2]) + 0.095])
    kin_bell = {
        'bone': 'Head', 'motion': 'chorus_wave', 'speed': 2.15, 'amp': 0.008,
        'phase': 0.0, 'center_gl': bl_to_gl_pt(bell_c + up_h * 0.09), 'axis_gl': [0.0, 0.0, 1.0]
    }
    # Sculpted Classical Flared Church Bell (`rows` from crown down to wide flared lip!)
    b_prof = [
        ( 0.085, 0.022),
        ( 0.070, 0.048),
        ( 0.035, 0.056),
        (-0.015, 0.064),
        (-0.055, 0.088),
        (-0.075, 0.104),
    ]
    angs_b = np.linspace(0.0, 2.0 * math.pi, 24, endpoint=False)
    Q_bell = []
    for dz_b, rb in b_prof:
        Q_bell.append([bell_c + up_h * dz_b + left_h * (math.cos(a) * rb) + bk_h * (math.sin(a) * rb) for a in angs_b])
    parts_h.append(_part_raw(gid_h + '_bronze_bell', Q_bell, True, bronze_p, rigid_joint='Head', vfx=dict(bronze_gl, kinetic=kin_bell)))
    # Dark interior acoustic cavity cap + hanging bronze clapper sphere!
    parts_h.append(ellipsoid_part(
        gid_h + '_bell_cavity', bell_c - up_h * 0.066, (0.092, 0.092, 0.012), void_p, 'Head',
        axes=(left_h, bk_h, up_h), n=16, rows=5, vfx={'kind': 'standard', 'kinetic': kin_bell}
    ))
    parts_h.append(ellipsoid_part(
        gid_h + '_clapper', bell_c - up_h * 0.088, (0.020, 0.020, 0.022), gold_p, 'Head',
        n=10, rows=6, vfx=dict(halo_glow, kinetic=kin_bell)
    ))

    # Spiked Golden-Bronze Sunburst Astrolabe Halo & Lower Crescent Collar Arc (`Pic 3`!)
    parts_h.append(torus_ring(
        gid_h + '_halo_main', bell_c + up_h * 0.015, bk_h, 0.195, 0.012, 0.009, gold_p, 'Head',
        arc=(-0.18 * math.pi, 1.18 * math.pi), n_major=26, n_minor=7, closed_loop=False, vfx=halo_glow
    ))
    parts_h.append(torus_ring(
        gid_h + '_halo_lower', bell_c - up_h * 0.035, bk_h, 0.235, 0.010, 0.008, gold_p, 'Head',
        arc=(1.12 * math.pi, 1.88 * math.pi), n_major=18, n_minor=6, closed_loop=False, vfx=halo_glow
    ))
    # 9 Sharp Sunburst Spikes radiating around the upper astrolabe arc!
    for si in range(9):
        u_s = si / 8.0
        ang_s = 0.08 * math.pi + u_s * 0.84 * math.pi
        r_dir = left_h * math.cos(ang_s) + up_h * math.sin(ang_s)
        sp_len = 0.135 if si == 4 else (0.095 if si % 2 == 0 else 0.058)
        parts_h.append(sweep_tube(
            f'{gid_h}_spike_{si}', [bell_c + up_h * 0.015 + r_dir * 0.190, bell_c + up_h * 0.015 + r_dir * (0.190 + sp_len)],
            [0.013, 0.002], gold_p, n=6, rigid_joint='Head', vfx=halo_glow
        ))

    ent_h = assemble_garment(
        gid_h, 'Vesper Carillon Floating Bronze Bell & Sunburst Astrolabe', 'head', parts_h,
        covers_hair=True, covers_face=True
    )
    ent_h['hide_parts'] = list(FULL_HEAD_HIDE_PARTS)
    apply_custom_hide(ent_h, select_body_tris(('Head', 'Neck'), weight_thresh=0.15, mode='any'))
    entries.append(ent_h)

    # --- 2B. TORSO: ext6_{s}_carillon_vestment (Draped Verdigris-Sage Liturgical Vestment + `tolling_sonic_halo` Aura!) ---
    gid_t = f'ext6_{sex}_carillon_vestment'
    parts_t = []
    chas = torso_tube(
        gid_t + '_chasuble', core.TOP + 0.006, core.WAIST - 0.015, ease=0.024,
        paint=sage_p, n=36, rows=14
    )
    chas.no_conform = True
    parts_t.append(chas)

    slv_c = sleeves(gid_t + '_cape_slv', 'elbow', 0.026, sage_p, ease_end=0.052, rows=8, n=18)
    for sp in slv_c:
        sp.no_conform = True
    parts_t.extend(slv_c)

    # Golden Waist Cincture Cord (`Pic 3`!)
    parts_t.append(torus_ring(
        gid_t + '_cincture', np.array([0.0, 0.0, core.WAIST + 0.012]), up_w,
        0.156, 0.010, 0.010, gold_p, 'Spine1', n_major=24, n_minor=6, vfx=bronze_gl
    ))

    ent_t = assemble_garment(
        gid_t, 'Vesper Carillon Verdigris-Sage Liturgical Vestment', 'torso', parts_t,
        auras=[{'kind': 'tolling_sonic_halo', 'bone': 'Spine2', 'offset': [0.0, 0.14, 0.0], 'scale': 1.50}]
    )
    hide_full_body(ent_t)
    entries.append(ent_t)

    # --- 2C. BACK: ext6_{s}_carillon_ribbons (4 Billowing Wind-Swept Sage Silk Stole Ribbons — Pic 3!) ---
    gid_b = f'ext6_{sex}_carillon_ribbons'
    parts_b = []
    for sgn, tag in ((1.0, 'L'), (-1.0, 'R')):
        sh = J(('Left' if sgn > 0 else 'Right') + 'Arm')
        for ri, z_off in enumerate((0.0, -0.22)):
            p0 = sh + np.array([sgn * 0.04, 0.06, z_off])
            r_pts = catmull_spline([
                p0,
                p0 + np.array([sgn * 0.24, 0.06, -0.14]),
                p0 + np.array([sgn * 0.16, 0.10, -0.36]),
                p0 + np.array([sgn * 0.34, 0.08, -0.58]),
            ], 12)
            kin_r = {'bone': 'Spine2', 'motion': 'chorus_wave', 'speed': 1.65, 'amp': 0.022, 'phase': ri + (0.0 if sgn > 0 else 1.5), 'center_gl': bl_to_gl_pt(p0)}
            parts_b.append(sweep_tube(
                f'{gid_b}_ribbon_{tag}_{ri}', r_pts, [0.018, 0.032, 0.028, 0.010],
                sage_p, n=7, rigid_joint='Spine2', scale_xy=(1.65, 0.22),
                vfx={'kind': 'standard', 'kinetic': kin_r}
            ))
    entries.append(assemble_garment(gid_b, 'Vesper Carillon Billowing Sage Liturgical Ribbons', 'back', parts_b))

    # --- 2D. GLOVES: ext6_{s}_carillon_bangles (Ashen Sanctuary Arms & Twin Loose Brass Wrist-Bangles — Pic 3!) ---
    gid_g = f'ext6_{sex}_carillon_bangles'
    parts_g = list(full_gloves(gid_g, ashen_p, ashen_p, ashen_p, f0=0.14, ease=0.006))
    for side in ('Left', 'Right'):
        el, wr = J(side + 'ForeArm'), J(side + 'Hand')
        d_fa = wr - el
        for bi, t_f in enumerate((0.62, 0.80)):
            parts_g.append(torus_ring(
                f'{gid_g}_ring_{side}_{bi}', el + d_fa * t_f, d_fa,
                0.052, 0.007, 0.007, gold_p, side + 'ForeArm', n_major=20, n_minor=6, vfx=halo_glow
            ))
    ent_g = assemble_garment(gid_g, 'Vesper Carillon Ashen Arms & Brass Bangles', 'gloves', parts_g)
    ent_g['hide_parts'] = ['Human.fingernails']
    entries.append(ent_g)

    # --- 2E. LEGS: ext6_{s}_carillon_shroud (Hovering Mist-Eroded Verdigris-Sage Sanctuary Skirt — Pic 3!) ---
    gid_l = f'ext6_{sex}_carillon_shroud'
    rows_s = 20
    zs_s = np.linspace(core.WAIST + 0.016, 0.04, rows_s)
    angs_s = np.linspace(0.0, 2.0 * math.pi, 32, endpoint=False)
    Q_skirt = []
    for ks_i, zv in enumerate(zs_s):
        us = ks_i / (rows_s - 1)
        rx = 0.148 + 0.135 * (us ** 1.15)
        ry = 0.118 + 0.115 * (us ** 1.15)
        Q_skirt.append([
            [math.sin(a) * rx * (1.0 + 0.07 * math.sin(7.0 * a + us * 2.5)),
             math.cos(a) * ry * (1.0 + 0.07 * math.sin(7.0 * a + us * 2.5)), zv]
            for a in angs_s
        ])
    skirt_vfx = {'kind': 'alpha_erosion', 'no_push': True, 'y_top': 0.46, 'y_bot': 0.03, 'edge_color': '#5a7a68', 'smoke_color': '#18241e', 'swirl': 0.55}
    ent_l = assemble_garment(gid_l, 'Vesper Carillon Hovering Mist-Draped Sanctuary Gown', 'legs',
                             [_part_raw(gid_l + '_gown', Q_skirt, True, sage_p, rigid_joint='Hips', vfx=skirt_vfx)])
    hide_full_body(ent_l)
    entries.append(ent_l)
    return entries


# ===============================================================================================================
# 3. TESSERACT WEAVER (`tesseract_weaver` — Ref Pic 5, Prismatic Square-Spiral Hologram Automaton, Hovering)
# ===============================================================================================================
def _build_tesseract_weaver(sex):
    entries = []
    white_p  = _mp('ext6_holo_white', 'ceramic.mask.porcelain', grain=0.005)
    am_dk    = _mp('ext6_amethyst_dk', 'ceramic.mask.porcelain', grain=0.006)
    am_md    = _mp('ext6_amethyst_md', 'ceramic.mask.porcelain', grain=0.006)
    void_p   = _mp('ext6_ink_void', 'ceramic.mask.porcelain', grain=0.0)
    cyan_p   = _mp('ext6_prism_cyan', 'ceramic.mask.porcelain', grain=0.0)

    a_hd, b_hd, up_h, bk_h, left_h = head_frame()
    fwd = np.array([0.0, -1.0, 0.0])

    holo_vfx  = {'kind': 'psychedelic_surface', 'sub_mode': 0.0, 'gain': 1.28, 'scale': 1.35, 'trim_color': '#e8d8ff'}
    eye_blaze = {'kind': 'emissive_blaze', 'color': '#ffffff', 'gain': 2.60, 'pulse': 0.08}

    # --- 3A. HEAD: ext6_{s}_tesseract_frame (Nested 45-Deg Square-Spiral Hologram Head Around Void & Slanted White Eyes — Pic 5!) ---
    gid_h = f'ext6_{sex}_tesseract_frame'
    parts_h = []
    hc = np.array([0.0, float(a_hd[1]) - 0.008, float(a_hd[2]) + 0.095])

    # Central Diamond-Tilted Pitch-Black Void Cube + Two Sharp Slanted White Eyes (`Pic 5`!)
    parts_h.append(crystal_prism(
        gid_h + '_void_core', hc, bk_h, 0.115, 0.098, void_p, 'Head', sides=4
    ))
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        ec = hc + left_h * (sgn * 0.028) - bk_h * 0.062 - up_h * 0.008
        parts_h.append(sweep_tube(
            f'{gid_h}_slit_eye_{tag}',
            [ec - left_h * (sgn * 0.014) - up_h * 0.006, ec + left_h * (sgn * 0.014) + up_h * 0.008],
            [0.004, 0.0065, 0.003], white_p, n=6, rigid_joint='Head', vfx=eye_blaze
        ))

    # 3 Concentric Diamond-Rotated Prismatic Square-Meander Frames around the Void Core (`Pic 5`!)
    for fi, (rad_f, dy_f) in enumerate(((0.125, -0.025), (0.165, 0.0), (0.205, 0.025))):
        parts_h.append(torus_ring(
            f'{gid_h}_sq_frame_{fi}', hc + bk_h * dy_f, bk_h, rad_f, 0.015, 0.016,
            am_md if fi == 0 else cyan_p, 'Head', n_major=4, n_minor=6, vfx=holo_vfx
        ))

    # 3 Smaller Floating Holographic Square Satellites hovering above & beside the head (`Pic 5`!)
    for si, off_s in enumerate(((-0.14, 0.19, 0.02), (0.04, 0.26, 0.03), (0.17, 0.16, 0.01))):
        sc = hc + left_h * off_s[0] + up_h * off_s[1] + bk_h * off_s[2]
        kin_s = {'bone': 'Head', 'motion': 'bob', 'speed': 1.75, 'amp': 0.012, 'phase': si * 1.4, 'center_gl': bl_to_gl_pt(sc)}
        parts_h.append(torus_ring(
            f'{gid_h}_sat_sq_{si}', sc, bk_h, 0.052 - 0.008 * si, 0.008, 0.008, cyan_p, 'Head',
            n_major=4, n_minor=6, vfx=dict(holo_vfx, kinetic=kin_s)
        ))

    ent_h = assemble_garment(
        gid_h, 'Tesseract Weaver Square-Spiral Hologram Frame Head', 'head', parts_h,
        covers_hair=True, covers_face=True
    )
    ent_h['hide_parts'] = list(FULL_HEAD_HIDE_PARTS)
    apply_custom_hide(ent_h, select_body_tris(('Head', 'Neck'), weight_thresh=0.20, mode='any'))
    entries.append(ent_h)

    # --- 3B. TORSO: ext6_{s}_tesseract_chassis (Faceted White-Porcelain & Amethyst Chassis, Jutting Prism Pauldrons + `hologram_fracture`!) ---
    gid_t = f'ext6_{sex}_tesseract_chassis'
    parts_t = []
    cuir_t = cuirass_plate(
        gid_t + '_plate', white_p, trim_paint=am_dk, style='gothic',
        z_top=core.TOP - 0.008, z_bot=core.WAIST + 0.005, ease=0.016, keel=0.026, faulds=0
    )
    for cp in cuir_t:
        cp.no_conform = True
    parts_t.extend(cuir_t)

    slv_t = sleeves(gid_t + '_arms', 'elbow', 0.008, am_dk, ease_end=0.010, rows=7, n=12)
    for sp in slv_t:
        sp.no_conform = True
    parts_t.extend(slv_t)

    # Asymmetric Angular Prismatic Shard Pauldrons (`Pic 5` large rainbow-faceted left pauldron!)
    for sgn, side, tag, sc_p in ((1.0, 'Left', 'L', 1.25), (-1.0, 'Right', 'R', 0.90)):
        sh = J(side + 'Arm')
        p_dir = np.array([sgn * 0.78, -0.10, 0.62])
        parts_t.append(crystal_prism(
            f'{gid_t}_pauldron_{tag}', sh + np.array([sgn * 0.065, 0.0, 0.045]),
            p_dir, 0.24 * sc_p, 0.058 * sc_p, cyan_p, 'Spine2', sides=4, vfx=holo_vfx
        ))

    ent_t = assemble_garment(
        gid_t, 'Tesseract Weaver Faceted Porcelain-Amethyst Chassis', 'torso', parts_t,
        auras=[{'kind': 'hologram_fracture', 'bone': 'Spine2', 'offset': [0.0, 0.06, 0.0], 'scale': 1.48}]
    )
    hide_full_body(ent_t)
    entries.append(ent_t)

    # --- 3C. BACK: ext6_{s}_tesseract_wings (Floating Holographic Rainbow-Glass Square-Spiral Wings — Pic 5!) ---
    gid_b = f'ext6_{sex}_tesseract_wings'
    parts_b = []
    for sgn, tag in ((1.0, 'L'), (-1.0, 'R')):
        wc = np.array([sgn * 0.34, 0.13, core.SHOULDER + 0.03])
        kin_w = {'bone': 'Spine2', 'motion': 'bob', 'speed': 1.50, 'amp': 0.016, 'phase': 0.0 if sgn > 0 else 1.6, 'center_gl': bl_to_gl_pt(wc)}
        for ri, r_sq in enumerate((0.18, 0.11)):
            parts_b.append(torus_ring(
                f'{gid_b}_wing_sq_{tag}_{ri}', wc + np.array([sgn * 0.04 * ri, 0.01 * ri, 0.02 * ri]),
                np.array([sgn * 0.22, -0.97, 0.0]), r_sq, 0.013, 0.012, cyan_p, 'Spine2',
                n_major=4, n_minor=6, vfx=dict(holo_vfx, kinetic=kin_w)
            ))
    entries.append(assemble_garment(gid_b, 'Tesseract Weaver Floating Square-Spiral Hologram Wings', 'back', parts_b))

    # --- 3D. GLOVES: ext6_{s}_tesseract_gauntlets (Angular Amethyst Vambraces + Forearm Prismatic Hologram Bow — Pic 5!) ---
    gid_g = f'ext6_{sex}_tesseract_gauntlets'
    parts_g = list(full_gloves(gid_g, am_dk, am_md, am_dk, f0=0.18, ease=0.008))
    parts_g.extend(sculpted_vambraces(gid_g + '_vamb', am_dk, trim_paint=white_p, couter=True, ease=0.014))
    # Prismatic Geometric Arc-Bow mounted cleanly on Left ForeArm (`Pic 5`!)
    el_l, wr_l = J('LeftForeArm'), J('LeftHand')
    bow_c = wr_l + np.array([0.045, -0.035, 0.0])
    bow_pts = catmull_spline([
        bow_c + np.array([0.02, -0.26, 0.24]),
        bow_c + np.array([0.05, -0.06, 0.06]),
        bow_c + np.array([0.05, -0.06, -0.06]),
        bow_c + np.array([0.02, -0.26, -0.24]),
    ], 11)
    parts_g.append(sweep_tube(gid_g + '_prism_bow', bow_pts, [0.010, 0.022, 0.022, 0.010], cyan_p, n=4, rigid_joint='LeftForeArm', vfx=holo_vfx))
    parts_g.append(sweep_tube(
        gid_g + '_bow_string', [bow_pts[0], bow_pts[-1]], 0.0028, white_p, n=5, rigid_joint='LeftForeArm', vfx=eye_blaze
    ))
    ent_g = assemble_garment(gid_g, 'Tesseract Weaver Amethyst Gauntlets & Prismatic Arc-Bow', 'gloves', parts_g)
    ent_g['hide_parts'] = ['Human.fingernails']
    entries.append(ent_g)

    # --- 3E. LEGS: ext6_{s}_tesseract_spires (Sculpted White-Porcelain & Pointed Amethyst Hovering Spire-Legs — Pic 5!) ---
    gid_l = f'ext6_{sex}_tesseract_spires'
    parts_l = list(trousers(gid_l + '_base', am_dk, ease=0.008, cuff=core.ANKLE + 0.06, bag=0.002))
    parts_l.extend(sculpted_greaves(gid_l + '_plates', white_p, trim_paint=am_md, poleyn=True, ease=0.016))
    for side, tag in (('Left', 'L'), ('Right', 'R')):
        kn, ak = J(side + 'Leg'), J(side + 'Foot')
        parts_l.append(sweep_tube(
            f'{gid_l}_spire_{tag}', [kn, ak, ak - np.array([0.0, 0.0, 0.16])],
            [0.052, 0.032, 0.003], am_dk, n=4, rigid_joint=side + 'Leg'
        ))
    ent_l = assemble_garment(gid_l, 'Tesseract Weaver Faceted Porcelain & Amethyst Spire-Legs', 'legs', parts_l, legged=True)
    hide_full_body(ent_l)
    entries.append(ent_l)
    return entries


# ===============================================================================================================
# 4. CHAINED WORMHOLE TITAN (`chained_wormhole` — Ref Pic 6, Starfield Body, Golden Chains & Twin Portals, Hovering)
# ===============================================================================================================
def _build_chained_wormhole(sex):
    entries = []
    void_p   = _mp('ext6_cosmos_void', 'ceramic.mask.porcelain', grain=0.004)
    gold_p   = _mp('ext6_chain_gold', 'ceramic.mask.porcelain', grain=0.006)
    neb_p    = _mp('ext6_nebula_purple', 'ceramic.mask.porcelain', grain=0.006)
    white_p  = _mp('ext6_holo_white', 'ceramic.mask.porcelain', grain=0.0)

    a_hd, b_hd, up_h, bk_h, left_h = head_frame()

    cosmos_vfx = {
        'kind': 'nebula_rift', 'core_color': '#ffffff', 'arm1_color': '#dc68ff',
        'arm2_color': '#6e24d8', 'gold_color': '#ffe078', 'void_color': '#060312',
        'center_y': 1.24, 'galaxy_scale': 2.1,
    }
    gold_chain_vfx = {'kind': 'emissive_blaze', 'color': '#ffd248', 'gain': 1.22, 'pulse': 0.06}
    star_flare_vfx = {'kind': 'emissive_blaze', 'color': '#ffffff', 'gain': 2.75, 'pulse': 0.14}
    purple_wisp_vfx = {'kind': 'emissive_blaze', 'color': '#a838ff', 'gain': 1.55, 'pulse': 0.16}

    def _add_chain_strand(parts_list, pfx_c, pts_ctrl, n_links, joint):
        pts = catmull_spline(pts_ctrl, n_links)
        for li in range(n_links):
            tang = pts[min(li + 1, n_links - 1)] - pts[max(li - 1, 0)]
            tn = max(float(np.linalg.norm(tang)), 1e-6)
            tang = tang / tn
            u_a, v_a = core.frame(tang)
            nrm = u_a if (li % 2 == 0) else v_a
            parts_list.append(torus_ring(
                f'{pfx_c}_lk_{li}', pts[li], nrm, 0.022, 0.0065, 0.0055, gold_p, joint,
                n_major=10, n_minor=5, vfx=gold_chain_vfx
            ))

    # --- 4A. HEAD: ext6_{s}_wormhole_star (Void-Cosmos Skull & Blazing 4-Point White Star-Flare Visor — Pic 6!) ---
    gid_h = f'ext6_{sex}_wormhole_star'
    parts_h = []
    hc = np.array([0.0, float(a_hd[1]) - 0.004, float(a_hd[2]) + 0.082])
    parts_h.append(ellipsoid_part(
        gid_h + '_cosmos_skull', hc, (0.090, 0.102, 0.118), void_p, 'Head',
        axes=(left_h, bk_h, up_h), n=20, rows=13, vfx=cosmos_vfx
    ))
    # Blazing 4-Point Horizontal & Vertical Starlight Visor Flare across the brow (`Pic 6`!)
    fc_star = hc - bk_h * 0.104 + up_h * 0.012
    parts_h.append(sweep_tube(
        gid_h + '_flare_horiz', [fc_star - left_h * 0.125, fc_star, fc_star + left_h * 0.125],
        [0.002, 0.016, 0.002], white_p, n=6, rigid_joint='Head', vfx=star_flare_vfx
    ))
    parts_h.append(sweep_tube(
        gid_h + '_flare_vert', [fc_star - up_h * 0.052, fc_star, fc_star + up_h * 0.052],
        [0.002, 0.014, 0.002], white_p, n=6, rigid_joint='Head', vfx=star_flare_vfx
    ))
    ent_h = assemble_garment(
        gid_h, 'Chained Wormhole Void-Cosmos Skull & Star-Flare Visor', 'head', parts_h,
        covers_hair=True, covers_face=True
    )
    ent_h['hide_parts'] = list(FULL_HEAD_HIDE_PARTS)
    apply_custom_hide(ent_h, select_body_tris(('Head', 'Neck'), weight_thresh=0.20, mode='any'))
    entries.append(ent_h)

    # --- 4B. TORSO: ext6_{s}_wormhole_chains (Parallax Starfield Body Wrapped in Heavy Crossing Golden Chains + `twin_wormholes`!) ---
    gid_t = f'ext6_{sex}_wormhole_chains'
    parts_t = []
    cw_body = torso_tube(
        gid_t + '_cosmos_torso', core.TOP + 0.010, core.WAIST - 0.014, ease=0.009,
        paint=void_p, n=36, rows=14
    )
    tag_vfx(cw_body, cosmos_vfx, no_conform=True)
    parts_t.append(cw_body)

    cw_slv = sleeves(gid_t + '_cosmos_arms', 'elbow', 0.008, void_p, ease_end=0.009, rows=8, n=16)
    tag_vfx(cw_slv, cosmos_vfx, no_conform=True)
    parts_t.extend(cw_slv)

    # Blazing Sternum Singularity Star (`Pic 6`!)
    parts_t.append(ellipsoid_part(
        gid_t + '_chest_star', chest_front(core.CHEST + 0.03, 0.024, x=0.0),
        (0.022, 0.010, 0.022), white_p, 'Spine2', n=10, rows=6, vfx=star_flare_vfx
    ))

    # 3 Heavy Crossing Golden Chain Bandoliers & Waist Loop (`Pic 6`!)
    _add_chain_strand(parts_t, gid_t + '_ch_diagL', [
        np.array([0.14, 0.02, core.TOP + 0.01]),
        chest_front(core.CHEST, 0.038, x=0.02),
        np.array([-0.16, -0.02, core.WAIST + 0.04]),
        np.array([0.0, 0.14, core.CHEST + 0.02]),
    ], 15, 'Spine2')
    _add_chain_strand(parts_t, gid_t + '_ch_diagR', [
        np.array([-0.14, 0.02, core.TOP + 0.01]),
        chest_front(core.CHEST - 0.02, 0.042, x=-0.02),
        np.array([0.16, -0.02, core.WAIST + 0.04]),
        np.array([0.0, 0.14, core.CHEST - 0.02]),
    ], 15, 'Spine2')
    _add_chain_strand(parts_t, gid_t + '_ch_waist', [
        np.array([-0.16, -0.04, core.WAIST + 0.01]),
        chest_front(core.WAIST - 0.01, 0.038, x=0.0),
        np.array([0.16, -0.04, core.WAIST + 0.01]),
    ], 11, 'Spine1')

    ent_t = assemble_garment(
        gid_t, 'Chained Wormhole Starfield Physique & Golden Chains', 'torso', parts_t,
        auras=[{'kind': 'twin_wormholes', 'bone': 'Spine2', 'offset': [0.0, 0.08, 0.0], 'scale': 1.56}]
    )
    hide_full_body(ent_t)
    entries.append(ent_t)

    # --- 4C. BACK: ext6_{s}_wormhole_locks (4 Trailing Golden Chains & Hanging Rectangular Golden Lantern-Locks — Pic 6!) ---
    gid_b = f'ext6_{sex}_wormhole_locks'
    parts_b = []
    for sgn, tag in ((1.0, 'L'), (-1.0, 'R')):
        for li_k, (x_b, z_b, drop_l) in enumerate(((0.22, core.WAIST + 0.04, 0.34), (0.34, core.CHEST - 0.08, 0.42))):
            p_top = np.array([sgn * x_b, 0.06, z_b])
            p_bot = p_top + np.array([sgn * 0.05, 0.02, -drop_l])
            kin_lk = {'bone': 'Spine2', 'motion': 'chorus_wave', 'speed': 1.45, 'amp': 0.016, 'phase': li_k + (0.0 if sgn > 0 else 1.5), 'center_gl': bl_to_gl_pt(p_top)}
            for ck in range(6):
                uf = ck / 5.0
                cp_k = p_top * (1.0 - uf) + p_bot * uf
                parts_b.append(torus_ring(
                    f'{gid_b}_hlink_{tag}_{li_k}_{ck}', cp_k, np.array([1.0 if ck % 2 == 0 else 0.0, 1.0 if ck % 2 == 1 else 0.0, 0.0]),
                    0.020, 0.006, 0.005, gold_p, 'Spine2', n_major=10, n_minor=5, vfx=dict(gold_chain_vfx, kinetic=kin_lk)
                ))
            # Sculpted 4-sided Golden Rectangular Lantern-Lock Weight (`Pic 6`!)
            parts_b.append(crystal_prism(
                f'{gid_b}_lock_{tag}_{li_k}', p_bot - np.array([0.0, 0.0, 0.055]),
                np.array([0.0, 0.0, 1.0]), 0.115, 0.036, gold_p, 'Spine2', sides=4,
                vfx=dict(gold_chain_vfx, kinetic=kin_lk)
            ))
    entries.append(assemble_garment(gid_b, 'Chained Wormhole Hanging Golden Chains & Lantern-Locks', 'back', parts_b))

    # --- 4D. GLOVES: ext6_{s}_wormhole_grasps (Cosmos Forearms, Golden Chain Cuffs & Trailing Purple-Nebula Wisps — Pic 6!) ---
    gid_g = f'ext6_{sex}_wormhole_grasps'
    parts_g = list(full_gloves(gid_g, void_p, void_p, neb_p, f0=0.14, ease=0.007))
    tag_vfx(parts_g, cosmos_vfx, no_conform=True)
    for sgn, side, tag in ((1.0, 'Left', 'L'), (-1.0, 'Right', 'R')):
        el, wr = J(side + 'ForeArm'), J(side + 'Hand')
        _add_chain_strand(parts_g, f'{gid_g}_armch_{tag}', [
            el + np.array([sgn * 0.04, -0.03, 0.0]),
            0.5 * (el + wr) + np.array([-sgn * 0.04, 0.04, 0.0]),
            wr + np.array([sgn * 0.04, -0.03, 0.0]),
        ], 7, side + 'ForeArm')
        for wi in range(2):
            w_pts = catmull_spline([
                wr + np.array([sgn * 0.02, 0.01 * wi, -0.02]),
                wr + np.array([sgn * (0.06 - 0.03 * wi), 0.03, -0.16]),
                wr + np.array([sgn * (0.02 + 0.04 * wi), 0.04, -0.32]),
            ], 9)
            parts_g.append(sweep_tube(
                f'{gid_g}_neb_wisp_{tag}_{wi}', w_pts, [0.012, 0.008, 0.002],
                neb_p, n=6, rigid_joint=side + 'Hand', vfx=purple_wisp_vfx
            ))
    ent_g = assemble_garment(gid_g, 'Chained Wormhole Golden-Chained Arms & Nebula Wisps', 'gloves', parts_g)
    ent_g['hide_parts'] = ['Human.fingernails']
    entries.append(ent_g)

    # --- 4E. LEGS: ext6_{s}_wormhole_nebula (Hovering Starfield Legs Dissolving into Purple-Nebula Tendrils — Pic 6!) ---
    gid_l = f'ext6_{sex}_wormhole_nebula'
    parts_l = list(trousers(gid_l + '_cosmos_legs', void_p, ease=0.008, cuff=core.ANKLE + 0.03, bag=0.002))
    tag_vfx(parts_l, cosmos_vfx, no_conform=True)
    for sgn, side, tag in ((1.0, 'Left', 'L'), (-1.0, 'Right', 'R')):
        kn, ak = J(side + 'Leg'), J(side + 'Foot')
        parts_l.append(sweep_tube(
            f'{gid_l}_plasma_foot_{tag}', [kn * 0.35 + ak * 0.65, ak, ak - np.array([0.0, -0.04, 0.14])],
            [0.052, 0.038, 0.006], neb_p, n=10, rigid_joint=side + 'Leg', vfx=purple_wisp_vfx
        ))
        for wi in range(2):
            parts_l.append(sweep_tube(
                f'{gid_l}_leg_wisp_{tag}_{wi}',
                catmull_spline([
                    kn + np.array([sgn * 0.05, 0.03, -0.06 * wi]),
                    ak + np.array([sgn * (0.08 - 0.05 * wi), 0.05, 0.04]),
                    ak + np.array([sgn * 0.04, 0.06, -0.18]),
                ], 9),
                [0.014, 0.010, 0.002], neb_p, n=6, rigid_joint=side + 'Leg', vfx=purple_wisp_vfx
            ))
    ent_l = assemble_garment(gid_l, 'Chained Wormhole Hovering Starfield & Nebula Legs', 'legs', parts_l, legged=True)
    hide_full_body(ent_l)
    entries.append(ent_l)
    return entries


# ===============================================================================================================
# 5. ALABASTER EIDOLON (`alabaster_eidolon` — Ref Pic 7, Triple-Halo Split-Void Alabaster Seraph, Hovering)
# ===============================================================================================================
def _build_alabaster_eidolon(sex):
    entries = []
    alab_p   = _mp('ext6_alabaster', 'ceramic.mask.porcelain', grain=0.005)
    rift_p   = _mp('ext6_alabaster', 'ceramic.mask.porcelain', 'ext6_alabaster_rift', 'ext6_ink_void', grain=0.006)
    halo_p   = _mp('ext6_halo_ivory', 'ceramic.mask.porcelain', grain=0.0)
    void_p   = _mp('ext6_ink_void', 'ceramic.mask.porcelain', grain=0.0)

    a_hd, b_hd, up_h, bk_h, left_h = head_frame()
    up_w = np.array([0.0, 0.0, 1.0])

    ring_blaze = {'kind': 'emissive_blaze', 'color': '#fff2d2', 'gain': 2.05, 'pulse': 0.10}
    wing_ghost = {
        'kind': 'fresnel_ghost', 'core_color': '#f5eee0', 'rim_color': '#fff8e8',
        'accent_color': '#ffe2a8', 'opacity': 0.36, 'power': 1.8, 'rim_gain': 1.45,
    }

    # --- 5A. HEAD: ext6_{s}_eidolon_halos (Alabaster Skull w/ Pitch-Black Vertical Rift & 3 Horizontal Ring Halos — Pic 7!) ---
    gid_h = f'ext6_{sex}_eidolon_halos'
    parts_h = []
    hc = np.array([0.0, float(a_hd[1]) - 0.004, float(a_hd[2]) + 0.082])
    parts_h.append(ellipsoid_part(
        gid_h + '_alabaster_head', hc, (0.088, 0.100, 0.116), alab_p, 'Head',
        axes=(left_h, bk_h, up_h), n=20, rows=13
    ))
    # Pitch-black vertical void diamond cleft splitting center of face (`Pic 7`!)
    parts_h.append(ellipsoid_part(
        gid_h + '_face_rift', hc - bk_h * 0.095, (0.032, 0.014, 0.086), void_p, 'Head',
        axes=(left_h, bk_h, up_h), n=12, rows=8
    ))
    # Faint horizontal white eye-slits inside the black facial rift
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        parts_h.append(ellipsoid_part(
            f'{gid_h}_eye_slit_{tag}', hc + left_h * (sgn * 0.018) - bk_h * 0.106 + up_h * 0.012,
            (0.010, 0.004, 0.003), halo_p, 'Head', axes=(left_h, bk_h, up_h), n=8, rows=4, vfx=ring_blaze
        ))

    # 3 Horizontal Luminous Golden-White Ring Halos (1 Large Crown Halo + 2 Flanking Shoulder Halos — Pic 7!)
    c_top = hc + up_h * 0.185
    kin_h0 = {'bone': 'Head', 'motion': 'orbit', 'speed': 0.55, 'amp': 0.005, 'phase': 0.0, 'center_gl': bl_to_gl_pt(c_top), 'axis_gl': [0.0, 1.0, 0.0]}
    parts_h.append(torus_ring(
        gid_h + '_crown_halo', c_top, up_h, 0.255, 0.008, 0.005, halo_p, 'Head',
        n_major=32, n_minor=6, vfx=dict(ring_blaze, kinetic=kin_h0)
    ))
    for sgn, tag in ((1.0, 'L'), (-1.0, 'R')):
        sc_h = hc + left_h * (sgn * 0.30) - up_h * 0.04 + bk_h * 0.04
        kin_hs = {'bone': 'Head', 'motion': 'bob', 'speed': 1.45, 'amp': 0.008, 'phase': 0.0 if sgn > 0 else 1.5, 'center_gl': bl_to_gl_pt(sc_h)}
        parts_h.append(torus_ring(
            f'{gid_h}_side_halo_{tag}', sc_h, up_w, 0.165, 0.006, 0.004, halo_p, 'Head',
            n_major=26, n_minor=6, vfx=dict(ring_blaze, kinetic=kin_hs)
        ))

    ent_h = assemble_garment(
        gid_h, 'Alabaster Eidolon Void-Cleft Visage & Triple Horizontal Halos', 'head', parts_h,
        covers_hair=True, covers_face=True
    )
    ent_h['hide_parts'] = list(FULL_HEAD_HIDE_PARTS)
    apply_custom_hide(ent_h, select_body_tris(('Head', 'Neck'), weight_thresh=0.20, mode='any'))
    entries.append(ent_h)

    # --- 5B. TORSO: ext6_{s}_eidolon_rift (Sculpted Alabaster Torso Cleft by Black Sternum Rift + `ascendant_light_veil`!) ---
    gid_t = f'ext6_{sex}_eidolon_rift'
    parts_t = []
    eb = torso_tube(
        gid_t + '_marble', core.TOP + 0.010, core.WAIST - 0.014, ease=0.008,
        paint=rift_p, n=36, rows=14
    )
    eb.no_conform = True
    parts_t.append(eb)

    es = sleeves(gid_t + '_arms', 'elbow', 0.007, alab_p, ease_end=0.008, rows=8, n=16)
    for sp in es:
        sp.no_conform = True
    parts_t.extend(es)

    # Sculpted Jagged Pitch-Black Void Fissure recessed along the front sternum (`Pic 7`!)
    parts_t.append(sweep_tube(
        gid_t + '_sternum_fissure',
        [chest_front(core.TOP, 0.014, x=0.0), chest_front(core.CHEST - 0.02, 0.016, x=0.0), chest_front(core.WAIST + 0.02, 0.014, x=0.0)],
        [0.036, 0.044, 0.010], void_p, n=8, rigid_joint='Spine2', scale_xy=(1.2, 0.35), ref_dir=np.array([1.0, 0.0, 0.0])
    ))

    ent_t = assemble_garment(
        gid_t, 'Alabaster Eidolon Void-Fissured Marble Torso', 'torso', parts_t,
        auras=[{'kind': 'ascendant_light_veil', 'bone': 'Spine2', 'offset': [0.0, 0.04, 0.0], 'scale': 1.50}]
    )
    hide_full_body(ent_t)
    entries.append(ent_t)

    # --- 5C. BACK: ext6_{s}_eidolon_wings (6 Sweeping Translucent Gossamer Light-Ribbon Wings — Pic 7!) ---
    gid_b = f'ext6_{sex}_eidolon_wings'
    parts_b = []
    for sgn, tag in ((1.0, 'L'), (-1.0, 'R')):
        sh = J(('Left' if sgn > 0 else 'Right') + 'Arm')
        for wi, (x_sp, z_dr) in enumerate(((0.48, -0.34), (0.38, -0.56), (0.24, -0.74))):
            p0 = sh + np.array([-sgn * 0.02, 0.07, 0.01 - 0.03 * wi])
            w_pts = catmull_spline([
                p0,
                p0 + np.array([sgn * (0.65 * x_sp), 0.06, 0.32 * z_dr]),
                p0 + np.array([sgn * x_sp, 0.08, z_dr]),
            ], 11)
            kin_w = {'bone': 'Spine2', 'motion': 'chorus_wave', 'speed': 1.35, 'amp': 0.018, 'phase': wi * 0.7 + (0.0 if sgn > 0 else 1.5), 'center_gl': bl_to_gl_pt(p0)}
            parts_b.append(sweep_tube(
                f'{gid_b}_veil_wing_{tag}_{wi}', w_pts, [0.022, 0.052, 0.038, 0.006],
                alab_p, n=8, rigid_joint='Spine2', scale_xy=(1.75, 0.18),
                vfx=dict(wing_ghost, kinetic=kin_w)
            ))
    entries.append(assemble_garment(gid_b, 'Alabaster Eidolon Gossamer Light-Ribbon Wings', 'back', parts_b))

    # --- 5D. GLOVES & 5E. LEGS ---
    gid_g = f'ext6_{sex}_eidolon_hands'
    parts_g = list(full_gloves(gid_g, alab_p, alab_p, void_p, f0=0.14, ease=0.006))
    ent_g = assemble_garment(gid_g, 'Alabaster Eidolon Marble Forearms & Hands', 'gloves', parts_g)
    ent_g['hide_parts'] = ['Human.fingernails']
    entries.append(ent_g)

    gid_l = f'ext6_{sex}_eidolon_taper'
    parts_l = list(trousers(gid_l + '_legs', alab_p, ease=0.007, cuff=core.ANKLE + 0.03, bag=0.002))
    for side, tag in (('Left', 'L'), ('Right', 'R')):
        kn, ak = J(side + 'Leg'), J(side + 'Foot')
        parts_l.append(sweep_tube(
            f'{gid_l}_point_{tag}', [kn * 0.3 + ak * 0.7, ak, ak - np.array([0.0, 0.0, 0.13])],
            [0.048, 0.034, 0.005], alab_p, n=10, rigid_joint=side + 'Leg'
        ))
    ent_l = assemble_garment(gid_l, 'Alabaster Eidolon Hovering Tapered Marble Legs', 'legs', parts_l, legged=True)
    hide_full_body(ent_l)
    entries.append(ent_l)
    return entries


# ===============================================================================================================
# 6. SOLAR ECLIPSE COLOSSUS (`solar_eclipse` — Ref Pic 8, Total Solar Eclipse Sphere & Fissured Body, Bipedal)
# ===============================================================================================================
def _build_solar_eclipse(sex):
    entries = []
    fiss_p  = _mp('ext6_char_obsidian', 'ceramic.mask.porcelain', 'ext6_solar_fissure', 'ext6_solar_gold', grain=0.010)
    void_p  = _mp('ext6_ink_void', 'ceramic.mask.porcelain', grain=0.0)
    gold_p  = _mp('ext6_solar_gold', 'ceramic.mask.porcelain', grain=0.0)
    white_p = _mp('ext6_solar_white', 'ceramic.mask.porcelain', grain=0.0)

    a_hd, b_hd, up_h, bk_h, left_h = head_frame()
    up_w = np.array([0.0, 0.0, 1.0])

    corona_blaze = {'kind': 'emissive_blaze', 'color': '#ffea88', 'gain': 2.25, 'pulse': 0.16}
    hand_blaze   = {'kind': 'emissive_blaze', 'color': '#fff4a8', 'gain': 1.95, 'pulse': 0.14}

    # --- 6A. HEAD: ext6_{s}_eclipse_disc (Total Solar Eclipse Void Sphere & Roaring Coronal Prominence Rim — Pic 8!) ---
    gid_h = f'ext6_{sex}_eclipse_disc'
    parts_h = []
    nk = J('Neck')
    hc = np.array([0.0, float(a_hd[1]) - 0.004, float(a_hd[2]) + 0.092])

    # Blazing White-Gold Solar Plasma Neck Column (`Pic 8`!)
    parts_h.append(sweep_tube(
        gid_h + '_plasma_neck', [nk - up_w * 0.03, hc - up_h * 0.05], [0.068, 0.056],
        white_p, n=14, rigid_joint='Neck', vfx=corona_blaze
    ))
    # Perfect Pitch-Black Total Eclipse Sphere (`Pic 8`!)
    parts_h.append(ellipsoid_part(
        gid_h + '_eclipse_void', hc, (0.118, 0.118, 0.118), void_p, 'Head',
        axes=(left_h, bk_h, up_h), n=22, rows=14
    ))
    # Blazing Golden-White Coronal Ring + 14 Asymmetric Wind-Swept Solar Prominence Tongues (`Pic 8`!)
    parts_h.append(torus_ring(
        gid_h + '_corona_ring', hc + bk_h * 0.052, bk_h, 0.130, 0.018, 0.014, white_p, 'Head',
        n_major=28, n_minor=7, vfx=corona_blaze
    ))
    for pi in range(14):
        ang = (pi / 14.0) * 2.0 * math.pi
        r_dir = left_h * math.cos(ang) + up_h * math.sin(ang)
        drift = left_h * 0.05 + up_h * 0.06
        p_len = 0.105 + 0.085 * (0.5 + 0.5 * math.sin(ang + 0.8))
        f_pts = catmull_spline([
            hc + bk_h * 0.055 + r_dir * 0.124,
            hc + bk_h * 0.060 + r_dir * (0.124 + 0.5 * p_len) + drift * 0.4,
            hc + bk_h * 0.065 + r_dir * (0.124 + p_len) + drift,
        ], 8)
        parts_h.append(sweep_tube(
            f'{gid_h}_prominence_{pi}', f_pts, [0.020, 0.012, 0.002],
            white_p if pi % 2 == 0 else gold_p, n=6, rigid_joint='Head', vfx=corona_blaze
        ))

    ent_h = assemble_garment(
        gid_h, 'Solar Eclipse Pitch-Black Void Sphere & Coronal Prominences', 'head', parts_h,
        covers_hair=True, covers_face=True
    )
    ent_h['hide_parts'] = list(FULL_HEAD_HIDE_PARTS)
    apply_custom_hide(ent_h, select_body_tris(('Head', 'Neck'), weight_thresh=0.20, mode='any'))
    entries.append(ent_h)

    # --- 6B. TORSO: ext6_{s}_eclipse_mantle (Solar-Fissured Obsidian Body + `solar_corona` Aura!) ---
    gid_t = f'ext6_{sex}_eclipse_mantle'
    parts_t = []
    sb = torso_tube(
        gid_t + '_fissure_torso', core.TOP + 0.010, core.WAIST - 0.014, ease=0.008,
        paint=fiss_p, n=36, rows=14
    )
    sb.no_conform = True
    parts_t.append(sb)

    ss = sleeves(gid_t + '_fissure_arms', 'elbow', 0.007, fiss_p, ease_end=0.009, rows=8, n=16)
    for sp in ss:
        sp.no_conform = True
    parts_t.extend(ss)

    ent_t = assemble_garment(
        gid_t, 'Solar Eclipse Fissured Obsidian Body & Solar Corona', 'torso', parts_t,
        auras=[{'kind': 'solar_corona', 'bone': 'Spine2', 'offset': [0.0, 0.12, 0.0], 'scale': 1.48}]
    )
    hide_full_body(ent_t)
    entries.append(ent_t)

    # --- 6C. BACK: ext6_{s}_eclipse_flares (Sweeping Solar Prominence Shoulder Streamers — Pic 8!) ---
    gid_b = f'ext6_{sex}_eclipse_flares'
    parts_b = []
    for sgn, tag in ((1.0, 'L'), (-1.0, 'R')):
        sh = J(('Left' if sgn > 0 else 'Right') + 'Arm')
        for fi in range(3):
            p0 = sh + np.array([sgn * 0.02, 0.05, 0.02 - 0.04 * fi])
            f_pts = catmull_spline([
                p0,
                p0 + np.array([sgn * (0.16 + 0.05 * fi), 0.04, 0.14 - 0.04 * fi]),
                p0 + np.array([sgn * (0.30 + 0.06 * fi), 0.06, 0.28 - 0.06 * fi]),
            ], 9)
            kin_f = {'bone': 'Spine2', 'motion': 'chorus_wave', 'speed': 2.2, 'amp': 0.016, 'phase': fi + (0.0 if sgn > 0 else 1.4), 'center_gl': bl_to_gl_pt(p0)}
            parts_b.append(sweep_tube(
                f'{gid_b}_flare_{tag}_{fi}', f_pts, [0.018, 0.012, 0.002],
                white_p if fi == 0 else gold_p, n=6, rigid_joint='Spine2', vfx=dict(corona_blaze, kinetic=kin_f)
            ))
    entries.append(assemble_garment(gid_b, 'Solar Eclipse Prominence Streamers', 'back', parts_b))

    # --- 6D. GLOVES: ext6_{s}_eclipse_hands (Blazing White-Gold Solar Plasma Forearms & Hands — Pic 8!) ---
    gid_g = f'ext6_{sex}_eclipse_hands'
    parts_g = list(full_gloves(gid_g, white_p, white_p, gold_p, f0=0.22, ease=0.007))
    tag_vfx(parts_g, hand_blaze, no_conform=True)
    ent_g = assemble_garment(gid_g, 'Solar Eclipse Incandescent Plasma Hands', 'gloves', parts_g)
    ent_g['hide_parts'] = ['Human.fingernails']
    entries.append(ent_g)

    # --- 6E. LEGS & 6F. FEET ---
    gid_l = f'ext6_{sex}_eclipse_legs'
    parts_l = list(trousers(gid_l, fiss_p, ease=0.008, cuff=core.ANKLE + 0.04, bag=0.003))
    for lp in parts_l:
        lp.no_conform = True
    ent_l = assemble_garment(gid_l, 'Solar Eclipse Fissured Obsidian Legs', 'legs', parts_l, legged=True)
    hide_full_body(ent_l)
    entries.append(ent_l)

    gid_f = f'ext6_{sex}_eclipse_steps'
    parts_f = boots(gid_f, fiss_p, gold_p, top=0.22, wraps=1, wrap_paint=white_p, ease_top=0.012)
    entries.append(assemble_garment(gid_f, 'Solar Eclipse Plasma-Rimmed Steps', 'feet', parts_f))
    return entries


def build_wave6_kit():
    all_entries = []
    with wave6_motif_scope():
        for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
            set_body(body_id)
            for fn in (
                _build_monochrome_oculist,
                _build_vesper_carillon,
                _build_tesseract_weaver,
                _build_chained_wormhole,
                _build_alabaster_eidolon,
                _build_solar_eclipse,
            ):
                b_ents = fn(sex)
                for e in b_ents:
                    e['_body'] = body_id
                all_entries.extend(b_ents)
    return all_entries


def main():
    t0 = time.time()
    entries = build_wave6_kit()
    outfits = {}
    for sex_key, s in (('male', 'm'), ('female', 'f')):
        outfits[sex_key] = {
            'monochrome_oculist': {
                'head': f'ext6_{s}_oculist_plume', 'torso': f'ext6_{s}_oculist_body',
                'back': f'ext6_{s}_oculist_discs', 'gloves': f'ext6_{s}_oculist_hands',
                'legs': f'ext6_{s}_oculist_legs', 'feet': f'ext6_{s}_oculist_steps',
                'hair': None, 'beard': None,
            },
            'vesper_carillon': {
                'head': f'ext6_{s}_carillon_bell', 'torso': f'ext6_{s}_carillon_vestment',
                'back': f'ext6_{s}_carillon_ribbons', 'gloves': f'ext6_{s}_carillon_bangles',
                'legs': f'ext6_{s}_carillon_shroud', 'feet': None, 'hair': None, 'beard': None,
            },
            'tesseract_weaver': {
                'head': f'ext6_{s}_tesseract_frame', 'torso': f'ext6_{s}_tesseract_chassis',
                'back': f'ext6_{s}_tesseract_wings', 'gloves': f'ext6_{s}_tesseract_gauntlets',
                'legs': f'ext6_{s}_tesseract_spires', 'feet': None, 'hair': None, 'beard': None,
            },
            'chained_wormhole': {
                'head': f'ext6_{s}_wormhole_star', 'torso': f'ext6_{s}_wormhole_chains',
                'back': f'ext6_{s}_wormhole_locks', 'gloves': f'ext6_{s}_wormhole_grasps',
                'legs': f'ext6_{s}_wormhole_nebula', 'feet': None, 'hair': None, 'beard': None,
            },
            'alabaster_eidolon': {
                'head': f'ext6_{s}_eidolon_halos', 'torso': f'ext6_{s}_eidolon_rift',
                'back': f'ext6_{s}_eidolon_wings', 'gloves': f'ext6_{s}_eidolon_hands',
                'legs': f'ext6_{s}_eidolon_taper', 'feet': None, 'hair': None, 'beard': None,
            },
            'solar_eclipse': {
                'head': f'ext6_{s}_eclipse_disc', 'torso': f'ext6_{s}_eclipse_mantle',
                'back': f'ext6_{s}_eclipse_flares', 'gloves': f'ext6_{s}_eclipse_hands',
                'legs': f'ext6_{s}_eclipse_legs', 'feet': f'ext6_{s}_eclipse_steps',
                'hair': None, 'beard': None,
            },
        }
    items_by_body = {
        'mpfb_male':   [{k: v for k, v in e.items() if k != '_body'} for e in entries if e.get('_body') == 'mpfb_male'],
        'mpfb_female': [{k: v for k, v in e.items() if k != '_body'} for e in entries if e.get('_body') == 'mpfb_female'],
    }
    manifest = {
        'items': items_by_body,
        'tiers': [
            ['monochrome_oculist', 0.04],
            ['vesper_carillon', 0.04],
            ['tesseract_weaver', 0.04],
            ['chained_wormhole', 0.04],
            ['alabaster_eidolon', 0.04],
            ['solar_eclipse', 0.04],
        ],
        'outfits': outfits,
    }
    manifest_path = CULTURES_DIR / 'extraplanar_wave6_manifest.json'
    manifest_path.write_bytes((json.dumps(manifest, indent=2) + '\n').encode('utf-8'))
    print(
        f'Compiled {len(entries)} Wave-6 Extraplanar pieces '
        f'({len(items_by_body["mpfb_male"])} M + {len(items_by_body["mpfb_female"])} F) '
        f'in {time.time() - t0:.1f}s -> {manifest_path.name}'
    )


if __name__ == '__main__':
    main()
