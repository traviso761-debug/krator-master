"""The Painted Men (*Payntja-Mana*, speaking *Payntja-Tuka*) Wardrobe Kit (`painted_men`).

Grounded in canonical `LORE.md` S6.5 (2026-11-27): an independent people of the northeast
3,000-4,000 m `danxia` sandstone & polychrome `badland` plateau (`231 mm/yr` steppe, zero bamboo,
zero tall straight cedar/spruce, zero kiln-fired pottery), synthesizing **Australian Aboriginal
(Arnhem Land / Kimberley)** and **Amazonian (Xingu / Kayapo)** material culture:
  - Mineral pigments from plateau beds: `danxia` red ochre (`pmn_red_ochre`), rabbitbrush/limonite
    yellow ochre (`pmn_yellow_ochre`), kaolin pipeclay white (`pmn_pipeclay`), lignite/pinyon-soot
    charcoal black (`pmn_charcoal`), and seep-zone celadonite-teal (`pmn_celadonite`).
  - Canonical faction sign (`pmn_hand_track_rings`): stencilled open hand inside concentric
    waterhole-and-track Dreaming rings.
  - Fine Arnhem Land reed-brush *rarrk* cross-hatching & X-ray spirit figures (`pmn_rarrk_crosshatch`,
    blending `core/materials/patterns/painted/rarrk-bark/albedo.jpg`), Amazonian Kayapo/Xingu
    geometric bands & dot-meshes (`pmn_kayapo_dots`), cured canyon-oak & juniper bark-cloth and
    `Stripe bunchgrass` / willow-withe weave (`pmn_cured_bark`), and iridescent Korona-trench
    scarlet/teal/yellow plumage (`pmn_korona_plume`).
  - Pottery-free plateau vessels & arms: pinyon-pitch-sealed coiled willow *tus* water-baskets,
    carved oak/juniper-burl *coolamon* troughs, *Pukamani* / *Lorrkon* painted hollow-log poles,
    whirling bullroarers, mountain-mahogany woomera darts, hardwood spears, war-clubs, and
    painted bark/rawhide shields.

Builds 156 M+F procedural garments (`78` `mpfb_male` `pmn_m_*` + `78` `mpfb_female` `pmn_f_*`)
across all 13 backward-compatible tier keys (`sum = 1.00` + 3 PC/Hero tiers at `0.00`).

Run standalone in manifest-only mode (does NOT touch shared `kit.json` or `peoples.json`):
    python -u tools/garments/cultures/painted_men.py
"""
from contextlib import contextmanager
import json
import math
import os
os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
os.environ.setdefault('OMP_NUM_THREADS', '1')
import struct
import sys
import time
from pathlib import Path
import numpy as np
from PIL import Image
from scipy.sparse import csr_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree

CULTURES_DIR = Path(__file__).resolve().parent
ROOT = CULTURES_DIR.parents[2]  # core/charactermodels
REPO_ROOT = ROOT.parent.parent
if str(ROOT / 'tools') not in sys.path:
    sys.path.insert(0, str(ROOT / 'tools'))

import glbio
from garments import core
from garments import paint as paint_mod
from garments.core import (
    Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame,
    chest_front, assemble_garment,
)
from garments.paint import P, B, PN, C
from garments.types.torso import (
    torso_tube, stand_collar, collar_disc, cape, band, pauldron,
)
from garments.types.limbs import limb_tube, sleeve, trousers
from garments.types.footwear import boots, sandal
from garments.types.headgear import (
    head_landmarks_exact, head_rings, brim, crest, horn,
)
from garments.types.accoutrements import blob, rosette

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# 1. CANONICAL PAYNTJA-MANA MINERAL PIGMENTS (`pmn_*` linear RGB) & SCOPED PROCEDURAL MOTIFS
# ===========================================================================================================
PMN_COLORS = {
    'pmn_red_ochre':     (0.485, 0.052, 0.021),  # Danxia hematite red-ochre
    'pmn_crimson_hi':    (0.665, 0.078, 0.026),  # Scarlet Korona-feather & bright red ochre
    'pmn_yellow_ochre':  (0.685, 0.385, 0.048),  # Rabbitbrush & limonite yellow-ochre
    'pmn_pipeclay':      (0.885, 0.865, 0.815),  # Kaolin pipeclay white stencil & dot pigment
    'pmn_charcoal':      (0.015, 0.015, 0.018),  # Lignite & pinyon-soot charcoal black
    'pmn_celadonite':    (0.018, 0.235, 0.215),  # Seep-contact volcanic celadonite-teal
    'pmn_celadonite_hi': (0.042, 0.395, 0.345),  # Iridescent Korona-plume & bright celadonite
    'pmn_oak_bark':      (0.365, 0.205, 0.105),  # Cured beaten canyon-oak (`paintedoak`) bark-cloth
    'pmn_juniper_bark':  (0.205, 0.110, 0.058),  # Dark oiled `paintedjuniper` & mountain mahogany
    'pmn_bunchgrass':    (0.595, 0.495, 0.285),  # Sun-cured `Stripe bunchgrass` & canyon willow-withe
    'pmn_pinyon_pitch':  (0.052, 0.036, 0.025),  # Waterproof pinyon-pine resin (*tus* water-baskets)
    'pmn_pronghorn':     (0.545, 0.375, 0.205),  # Smoke-cured plateau pronghorn hide
    'pmn_winter_pelt':   (0.305, 0.220, 0.150),  # Thick cliff-winter pronghorn & canyon-wolf pelt
    'pmn_bone_seed':     (0.835, 0.790, 0.685),  # Polished pronghorn bone & canyon seed beads
}

_RARRK_TEX_PATH = REPO_ROOT / 'core' / 'materials' / 'patterns' / 'painted' / 'rarrk-bark' / 'albedo.jpg'
_PMN_TEX_CACHE = {}

PMN_CUSTOM_MOTIFS = {
    'pmn_rarrk_crosshatch',
    'pmn_hand_track_rings',
    'pmn_kayapo_dots',
    'pmn_cured_bark',
    'pmn_korona_plume',
}


def _load_rarrk_tex(W, H, fg, bg, blend=0.30):
    if 'rarrk' not in _PMN_TEX_CACHE:
        arr = None
        rp = paint_mod._resolve_lfs(_RARRK_TEX_PATH)
        if rp.exists() and rp.stat().st_size > 500:
            try:
                px = np.asarray(Image.open(rp).convert('RGB'), dtype=np.float32) / 255.0
                arr = np.power(np.clip(px, 0.0, 1.0), 2.2)
            except Exception:
                arr = None
        _PMN_TEX_CACHE['rarrk'] = arr
    src = _PMN_TEX_CACHE['rarrk']
    if src is None:
        out = np.empty((H, W, 3), dtype=np.float64)
        out[:] = bg
        return out
    sh, sw = src.shape[:2]
    yy = (np.linspace(0.0, 1.0, H, endpoint=False) * sh).astype(int) % sh
    xx = (np.linspace(0.0, 1.0, W, endpoint=False) * sw).astype(int) % sw
    samp = src[np.ix_(yy, xx)].astype(np.float64)
    lum = 0.299 * samp[..., 0] + 0.587 * samp[..., 1] + 0.114 * samp[..., 2]
    p10, p90 = float(np.percentile(lum, 10)), float(np.percentile(lum, 90))
    t = np.clip((lum - p10) / max(p90 - p10, 0.06), 0.0, 1.0)[..., None]
    pal = np.asarray(bg)[None, None, :] * (1.0 - t) + np.asarray(fg)[None, None, :] * t
    return np.clip((1.0 - blend) * samp + blend * pal, 0.0, 1.0)


def _pmn_custom_motif(style, w, h, fg, bg, aspect=1.0):
    base = style.split(':')[0]
    H, W = max(int(h), 1), max(int(w), 1)
    img = np.empty((H, W, 3), dtype=np.float64)
    img[:] = bg
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / W
    v = (yy + 0.5) / H
    fg_a = np.asarray(fg, dtype=np.float64)
    bg_a = np.asarray(bg, dtype=np.float64)

    if base == 'pmn_rarrk_crosshatch':
        # Fine polychrome Arnhem Land reed-brush *rarrk* cross-hatching & X-ray diamond bands
        nx = max(3.0, round(5.0 * max(aspect, 0.5)))
        ny = max(2.0, round(3.0 / max(aspect, 0.5)))
        cu = (u * nx) % 1.0 - 0.5
        cv = (v * ny) % 1.0 - 0.5
        diam = np.abs(cu) + np.abs(cv)
        zone = (np.floor(u * nx).astype(int) + np.floor(v * ny).astype(int)) % 4
        hatch_a = (((u * nx * 16.0 + v * ny * 16.0) % 1.0) < 0.34)
        hatch_b = (((u * nx * 16.0 - v * ny * 16.0) % 1.0) < 0.34)
        c_fill = np.copy(img)
        c_fill[zone == 0] = C['pmn_red_ochre']
        c_fill[zone == 1] = C['pmn_yellow_ochre']
        c_fill[zone == 2] = C['pmn_celadonite']
        c_fill[zone == 3] = bg_a
        img[:] = c_fill
        img[hatch_a & (zone % 2 == 0)] = C['pmn_pipeclay']
        img[hatch_b & (zone % 2 == 1)] = fg_a
        # Crisp charcoal & pipeclay X-ray spine/diamond divider lines
        border = (np.abs(diam - 0.48) < 0.045) | (np.abs(cu) < 0.028)
        spine_ribs = (np.abs(cu) < 0.14) & (((v * ny * 10.0) % 1.0) < 0.24) & (diam < 0.44)
        img[border] = C['pmn_charcoal']
        img[spine_ribs] = C['pmn_pipeclay']
        tex = _load_rarrk_tex(W, H, fg_a, bg_a, blend=0.28)
        img = 0.52 * img + 0.48 * tex

    elif base == 'pmn_hand_track_rings':
        # Canonical faction sign (LORE.md S6.5): stencilled open hand inside concentric waterhole-and-track rings
        nx = max(1.0, round(2.0 * max(aspect, 0.6)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v - 0.5) * 2.0
        r = np.hypot(gu, gv)
        # Concentric Dreaming waterhole rings + dotted track ring
        ring1 = (r >= 0.72) & (r <= 0.84)
        ring2 = (r >= 0.56) & (r <= 0.65)
        ang = np.arctan2(gv, gu)
        track_dots = (r >= 0.87) & (r <= 0.96) & (np.cos(16.0 * ang) > 0.35)
        spray_halo = r < 0.54
        # 5-fingered stencilled open hand (palm + thumb + 4 splayed fingers; v=0 top, v=1 bottom)
        palm = ((gu / 0.20) ** 2 + ((gv - 0.10) / 0.20) ** 2) <= 1.0
        f_mid = (np.abs(gu - 0.00) < 0.036) & (gv >= -0.34) & (gv <= 0.02)
        f_idx = (np.abs(gu + 0.09 - 0.08 * (gv + 0.10)) < 0.034) & (gv >= -0.30) & (gv <= 0.04)
        f_rng = (np.abs(gu - 0.09 + 0.08 * (gv + 0.10)) < 0.034) & (gv >= -0.30) & (gv <= 0.04)
        f_lit = (np.abs(gu - 0.17 + 0.16 * (gv + 0.06)) < 0.030) & (gv >= -0.22) & (gv <= 0.08)
        f_thm = (np.abs(gu + 0.20 - 0.42 * (gv - 0.08)) < 0.036) & (gv >= -0.08) & (gv <= 0.18)
        hand = palm | f_mid | f_idx | f_rng | f_lit | f_thm
        img[:] = bg_a
        img[ring1] = C['pmn_celadonite_hi']
        img[ring2] = C['pmn_pipeclay']
        img[track_dots] = C['pmn_yellow_ochre']
        img[spray_halo] = C['pmn_red_ochre']
        img[hand] = fg_a

    elif base == 'pmn_kayapo_dots':
        # Bold Amazonian Xingu / Kayapo geometric chevron-meanders & polychrome pipeclay/celadonite dot-meshes
        nx = max(4.0, round(8.0 * max(aspect, 0.5)))
        ny = max(3.0, round(6.0 / max(aspect, 0.5)))
        zig = np.abs(((u * nx) % 1.0 - 0.5) * 2.0)
        chev = np.abs(((v * 3.0 + 0.45 * zig) % 1.0) - 0.5) * 2.0
        band_blk = chev < 0.46
        band_red = (chev >= 0.46) & (chev < 0.74)
        du = ((u * nx * 2.5) % 1.0 - 0.5) * 2.0
        dv = ((v * ny * 2.5) % 1.0 - 0.5) * 2.0
        dot = np.hypot(du, dv) < 0.42
        dot_teal = np.hypot(du, dv) < 0.36
        img[:] = bg_a
        img[band_blk] = C['pmn_charcoal']
        img[band_red] = C['pmn_crimson_hi']
        img[dot & band_blk] = C['pmn_pipeclay']
        img[dot_teal & (~band_blk) & (~band_red)] = C['pmn_celadonite_hi']
        guard = np.abs(chev - 0.46) < 0.055
        img[guard] = fg_a

    elif base == 'pmn_cured_bark':
        # Beaten canyon-oak & juniper bark-cloth (*tapa*-like plateau bark weave) + twined bunchgrass/willow courses
        nx = max(10.0, round(22.0 * max(aspect, 0.5)))
        fib_v = 0.86 + 0.14 * np.sin(u * 2.0 * math.pi * nx + 0.65 * np.sin(v * 20.0))
        beat_h = 0.90 + 0.10 * np.cos(v * 2.0 * math.pi * 16.0)
        twine = (((v * 7.0) % 1.0) < 0.12)
        stitch = twine & (((u * nx * 0.8) % 1.0) < 0.55)
        img[:] = bg_a[None, None, :] * (fib_v * beat_h)[:, :, None]
        img[twine] = C['pmn_juniper_bark']
        img[stitch] = fg_a

    elif base == 'pmn_korona_plume':
        # Radiant Korona-trench iridescent radial plumage (scarlet, celadonite-teal, yellow-ochre & pipeclay tips)
        nx = max(6.0, round(14.0 * max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        barb = 0.84 + 0.16 * np.sin((v * 30.0 - np.abs(gu) * 8.0) * math.pi)
        shaft = np.abs(gu) < 0.08
        c_pl = np.empty_like(img)
        c_pl[:] = C['pmn_crimson_hi']
        c_pl[v < 0.62] = C['pmn_yellow_ochre']
        c_pl[v < 0.40] = C['pmn_celadonite_hi']
        c_pl[v < 0.18] = C['pmn_charcoal']
        c_pl[v < 0.09] = C['pmn_pipeclay']
        img[:] = c_pl * barb[:, :, None]
        img[shaft] = C['pmn_pipeclay']

    return np.clip(img, 0.0, 1.0)


@contextmanager
def painted_men_motif_scope():
    orig_motif = paint_mod.motif
    paint_mod.FABRIC.setdefault('plumage.feathers.raptor', 0.22)
    added = []
    for k, val in PMN_COLORS.items():
        if k not in C:
            C[k] = val
            added.append(k)

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(':')[0] if isinstance(style, str) else ''
        if base in PMN_CUSTOM_MOTIFS:
            return _pmn_custom_motif(style, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        for k in added:
            C.pop(k, None)


def _pmn_assemble(gid, label, slot, parts, covers_hair=False, covers_face=False, open_torso=False, legged=False):
    entry = assemble_garment(
        gid, label, slot, 'painted_men', parts,
        covers_hair=covers_hair, covers_face=covers_face,
        open_torso=open_torso, legged=legged,
    )
    entry['made_by'] = 'garments'
    if slot == 'torso' and open_torso:
        entry['open_torso'] = True
        if 'hide_parts' in entry:
            hp = [x for x in entry['hide_parts'] if x != 'Human.nipple']
            if hp:
                entry['hide_parts'] = hp
            else:
                entry.pop('hide_parts', None)
    return entry


# ===========================================================================================================
# 2. LAYER-SAFE GEOMETRY PRIMITIVES (ZERO CONCENTRIC BLEED, ZERO FLOATING DOODADS, TWO-SURFACE DORSAL PADS)
# ===========================================================================================================
def _gl_to_bl(P_gl):
    return np.column_stack([P_gl[:, 0], -P_gl[:, 2], P_gl[:, 1]])


def _snap_to_part(host_part, target_pt, push=0.002):
    if isinstance(host_part, (list, tuple)):
        P_flat = np.vstack([hp.P.reshape(-1, 3) for hp in host_part if hp is not None and getattr(hp, 'P', None) is not None])
    else:
        P_flat = host_part.P.reshape(-1, 3)
    tgt = np.asarray(target_pt, dtype=np.float64)
    idx = int(np.argmin(np.linalg.norm(P_flat - tgt[None, :], axis=1)))
    p = P_flat[idx].copy()
    c_ref = spine_at(min(max(float(p[2]), core.CROTCH), core.TOP)) if p[2] < core.NECK[2] + 0.02 else core.HEAD
    nrm = np.array([p[0] - c_ref[0], p[1] - c_ref[1], 0.0], dtype=np.float64)
    L_n = float(np.linalg.norm(nrm))
    nrm = (nrm / L_n) if L_n > 1e-5 else FRONT.copy()
    return p + nrm * float(push), nrm


def _dense_surface_pts(host_parts):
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
    CO = core.CO
    TRIS = core.BT
    v_mask = (~core.ARM) & (CO[:, 2] >= core.WAIST - 0.10) & (CO[:, 2] <= core.TOP + 0.05) & (np.abs(CO[:, 0]) <= 0.25)
    t_mask = v_mask[TRIS].all(axis=1)
    if not t_mask.any():
        return CO[v_mask]
    sub_t = TRIS[t_mask]
    va, vb, vc = CO[sub_t[:, 0]], CO[sub_t[:, 1]], CO[sub_t[:, 2]]
    return np.vstack([
        CO[v_mask],
        (va + vb + vc) / 3.0,
        0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va),
        0.6 * va + 0.2 * vb + 0.2 * vc,
        0.2 * va + 0.6 * vb + 0.2 * vc,
        0.2 * va + 0.2 * vb + 0.6 * vc,
    ])


def _pre_expand_trunk_for_sleeves(trunk_pt, slv_parts):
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


def _pmn_sleeves(gid, end, paint, ease=0.0155, ease_end=None, rows=14, n=28, rmax=0.135):
    if ease_end is None:
        ease_end = 0.0075 if end == 'wrist' else 0.011
    out = []
    for s in (L, R):
        a_j, e_j, h_j = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
        if end == 'elbow':
            path = [a_j, a_j + (e_j - a_j) * 0.90]
        elif end == 'wrist':
            path = [a_j, e_j, h_j - (h_j - e_j) * 0.11]
        else:
            path = [a_j, a_j + (e_j - a_j) * float(end)]
        pt_s = limb_tube(
            f'{gid}_sleeve_{s[0]}', None, None, ease, paint, n=n, rows=rows,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=rmax, role='sleeve', side=s[0],
        )
        if end == 'wrist':
            ax = h_j - e_j
            ax_len = max(float(np.linalg.norm(ax)), 1e-6)
            ax_u = ax / ax_len
            for r_i in range(pt_s.P.shape[0]):
                ctr = pt_s.P[r_i].mean(axis=0)
                t_f = float(np.dot(ctr - e_j, ax_u)) / ax_len
                if t_f > 0.02:
                    w_tap = float(np.clip(t_f / 0.45, 0.0, 1.0))
                    d = pt_s.P[r_i] - ctr
                    nrm = np.linalg.norm(d, axis=1, keepdims=True)
                    pt_s.P[r_i] = ctr + d * (np.maximum(0.015, nrm - 0.0028 * w_tap) / np.maximum(nrm, 1e-6))
        out.append(pt_s)
    return out


def _push_arm_out(part, side, dr=0.012):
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
    return part


def _open_brow_cap(name, paint, f_brow=0.63, f_nape=-0.09, f_top=1.15, ease=0.019, peak=0.0, rows=15, n=40):
    """Closed 360-degree occipital skullcap/war-casque (`f_nape <= -0.085` -> `0 px` `REAR_SCALP_BALD`,
    `f_brow >= max(f_eyes + 0.098, 0.63)` -> `Gate 2E` eyeline clear)."""
    a, b, up, bk, left, _fn, f_eyes, _fb, _fc, _xe = head_landmarks_exact()
    H = float(np.linalg.norm(b - a))
    f_brow_eff = max(float(f_brow), float(f_eyes) + 0.098, 0.63)
    f_low_eff = min(float(f_nape), -0.082)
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


def _korona_feather_fan(name, host_cap, paint, height=0.115, spread=1.12, tilt_back=0.18, f_plane=0.72, thick=0.009, cols=19):
    """Volumetric 3D Kayapo / Wandjina radial feather-arc welded `-2.5 mm` directly into `host_cap` (`0 mm` gap)."""
    a, b, up, bk, left = head_frame()
    c = a + (b - a) * float(f_plane)
    up_fan = up * math.cos(tilt_back) + bk * math.sin(tilt_back)
    up_fan /= max(float(np.linalg.norm(up_fan)), 1e-9)
    nrm_fan = np.cross(left, up_fan)
    nrm_fan /= max(float(np.linalg.norm(nrm_fan)), 1e-9)

    hp = host_cap.P
    Rh, Ch = hp.shape[:2]
    htris = []
    hverts = hp.reshape(-1, 3)
    for i_r in range(Rh - 1):
        for j_c in range(Ch):
            j1 = (j_c + 1) % Ch
            v00, v10 = i_r * Ch + j_c, (i_r + 1) * Ch + j_c
            v11, v01 = (i_r + 1) * Ch + j1, i_r * Ch + j1
            htris.append((v00, v10, v11))
            htris.append((v00, v11, v01))
    host_bvh = core.FastBVH(hverts, np.array(htris, dtype=np.int32))

    dirs = []
    r_roots = []
    for j in range(cols):
        an = -spread + 2.0 * spread * j / max(cols - 1, 1)
        d = left * math.sin(an) + up_fan * math.cos(an)
        d /= max(float(np.linalg.norm(d)), 1e-9)
        t_in = host_bvh.ray_cast(c + d * 0.32, -d, maxd=0.30)
        if t_in is not None:
            r_rt = max(0.035, (0.32 - float(t_in)) - 0.0025)
        else:
            idx_n = int(np.argmin(np.linalg.norm(hverts - (c + d * 0.10)[None, :], axis=1)))
            v_near = hverts[idx_n] - c
            L_near = max(float(np.linalg.norm(v_near)), 1e-6)
            d = v_near / L_near
            r_rt = max(0.035, L_near - 0.0025)
        dirs.append(d)
        r_roots.append(r_rt)

    n_arch = 9
    mid_i = n_arch // 2
    half_t = 0.5 * float(thick)
    Q = np.zeros((n_arch, cols, 3), dtype=np.float64)
    for i in range(n_arch):
        if i <= mid_i:
            sgn = 1.0
            v = i / float(mid_i)
        else:
            sgn = -1.0
            v = (n_arch - 1 - i) / float(mid_i)
        lat = sgn * half_t * ((1.0 - 0.80 * (v ** 1.4)) if i != mid_i else 0.0)
        for j in range(cols):
            u_j = abs(2.0 * j / max(cols - 1, 1) - 1.0)
            h_col = float(height) * (1.0 - 0.28 * (u_j ** 1.6))
            scallop = 1.0 + 0.04 * math.cos(j * math.pi) * v
            r_cur = r_roots[j] + h_col * v * scallop
            Q[i, j] = c + dirs[j] * r_cur + nrm_fan * lat + bk * (0.012 * (v ** 2))
    return Part(name, Q, False, ['body'] * n_arch, paint, rigid_joint='Head')


def _proud_shawl(name, width, paint, host_parts, drop=0.095, clearance=0.0102, bare_trunk=False):
    sh = collar_disc(name, min(float(width), 0.125), paint, drop=min(float(drop), 0.105),
                     rows=9, n=52, scallop=0.025, ease=0.022)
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

    chunks = []
    if host_parts:
        hp_pts = _dense_surface_pts(host_parts)
        if hp_pts is not None:
            chunks.append(hp_pts)
    if bare_trunk:
        chunks.append(_bare_trunk_surface_pts())
    surf = np.vstack(chunks) if chunks else None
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


def _proud_crossed_sash(name, paint, host_parts, width=0.068, clearance=0.0112, bare_trunk=False, flip_x=False):
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    if flip_x:
        s.P[:, :, 0] *= -1.0
        s.P = s.P[:, ::-1, :].copy()
    chunks = []
    if host_parts:
        hp_pts = _dense_surface_pts(host_parts)
        if hp_pts is not None:
            chunks.append(hp_pts)
    if bare_trunk:
        chunks.append(_bare_trunk_surface_pts())
    surf = np.vstack(chunks) if chunks else None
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


def _proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0096, bare_trunk=False, extra_kilt_ease=0.0):
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
    b_pt = torso_tube(name, z0, z1, 0.035, paint, n=52, rows=7, hull_from=z0, role='band')
    chunks = []
    if host_parts:
        hp_pts = _dense_surface_pts(host_parts)
        if hp_pts is not None:
            chunks.append(hp_pts)
    if bare_trunk or extra_kilt_ease > 0.0:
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
    b_pt.role = 'band'
    return b_pt


def _conform_front_ornament(part, host_parts, clearance=0.0098, bare_trunk=False):
    chunks = []
    if host_parts:
        hp = _dense_surface_pts(host_parts)
        if hp is not None:
            chunks.append(hp)
    if bare_trunk:
        chunks.append(_bare_trunk_surface_pts())
    surf = np.vstack(chunks) if chunks else None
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
            near = surf[(np.abs(surf[:, 0] - v[0]) <= 0.020) & (np.abs(surf[:, 2] - v[2]) <= 0.020)]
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


def _hand_track_medallion(gid, host_parts, z_center, radius=0.044, bare_trunk=False):
    """Stencilled-hand & concentric Dreaming-ring pectoral medallion (`+9.8 mm` proud over host/bare chest)."""
    r_use = min(float(radius), 0.048)
    tgt = chest_front(z_center, 0.022)
    if host_parts:
        p_anc, nrm = _snap_to_part(host_parts, tgt, push=0.004)
    else:
        p_anc = tgt
        nrm = np.array([0.0, -1.0, 0.0], dtype=np.float64)
    p_med = P('pmn_charcoal', 0.04, [
        B('bottom', 0.0, 0.22, 'pmn_hand_track_rings', 'pmn_pipeclay', 'pmn_red_ochre', 0.06),
    ], [PN(0.0, 1.0, 'pmn_hand_track_rings', 'pmn_pipeclay', 'pmn_charcoal', 0.22)], fabric='shell.nacre')
    disc = rosette(f'{gid}_hand_medallion', p_anc, nrm, np.array([1.0, 0.0, 0.0]), r_use, p_med, n=18, thick=0.007)
    disc.role = 'band'
    _conform_front_ornament(disc, host_parts, clearance=0.0098, bare_trunk=bare_trunk)
    return disc


def _bark_wrap_kilt(gid, paint_main, z_bot=None, flare=0.075):
    """Woven bunchgrass / cured-bark / feather wrap-kilt reaching `WAIST + 0.022` (`legged=False`, `cloth` chains)."""
    WAIST, CROTCH = core.WAIST, core.CROTCH
    zb = (core.KNEE + 0.045) if z_bot is None else float(z_bot)
    z_top = WAIST + 0.022
    kilt = torso_tube(
        f'{gid}_wrap', zb, z_top, ease=0.022, paint=paint_main,
        n=44, rows=18, hang_from=WAIST - 0.035, flare=max(float(flare), 0.065),
        group_below=CROTCH + 0.02, hull_from=WAIST - 0.020,
    )
    P_k = kilt.P
    P_k[0, :, 2] = np.maximum(P_k[0, :, 2], z_top)
    P_k[1, :, 2] = np.maximum(P_k[1, :, 2], WAIST + 0.004)
    for r_i in range(P_k.shape[0]):
        z_r = float(P_k[r_i, :, 2].mean())
        c_r = spine_at(min(max(z_r, CROTCH + 0.02), core.TOP))
        dx = P_k[r_i, :, 0] - c_r[0]
        dy = P_k[r_i, :, 1] - c_r[1]
        rad = np.maximum(np.hypot(dx, dy), 1e-6)
        if z_r >= WAIST - 0.052:
            t_w = float(np.clip((z_r - (WAIST - 0.052)) / 0.074, 0.0, 1.0))
            shrink = 0.0095 * t_w
            scale = np.maximum(0.05, rad - shrink) / rad
            P_k[r_i, :, 0] = c_r[0] + dx * scale
            P_k[r_i, :, 1] = c_r[1] + dy * scale
        else:
            u_z = float(np.clip(((WAIST - 0.052) - z_r) / 0.032, 0.0, 1.0))
            w_z = u_z * u_z * (3.0 - 2.0 * u_z)
            front_w = np.clip(-dy / rad, 0.0, 1.0) ** 1.4
            P_k[r_i, :, 1] -= 0.012 * w_z * front_w
    return [kilt]


def _pmn_trousers(gid, paint, cuff=None, ease=0.012, ease_end=0.0085, bag=0.005):
    cf = (core.ANKLE + 0.06) if cuff is None else float(cuff)
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cf, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.022)
    return pts


def _pmn_vambraces(gid, paint_main, f0=0.46, f1=0.93, ease=0.011, over_sleeve=False):
    pts = []
    extra_r = 0.0072 if over_sleeve else 0.0
    for s in (L, R):
        cuff = sleeve(f'{gid}_vam_{s[0]}', s, paint_main, f0=f0, f1=f1, ease=ease, flare=0.002, rows=9, n=28)
        if extra_r > 0.0:
            for r_i in range(cuff.P.shape[0]):
                ctr = cuff.P[r_i].mean(axis=0)
                d = cuff.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                cuff.P[r_i] = ctr + d * ((nrm + extra_r) / np.maximum(nrm, 1e-6))
        pts.append(cuff)
    return pts


def _dorsal_pack_pad(gid, torso_ent, paint=None, w_pad=0.17, h_pad=0.20, z_center=None, gap=0.0068, thick=0.026):
    """Two-surface contoured `Spine2` dorsal saddle cushion + open woven lashing-mat (`closed=False` bypasses
    `Rule D_back` so `core.py` never pulls packs inward into `torso` coats; `0 px` `COAT_THROUGH_BACK` & `0 mm` float)."""
    zc = float(z_center) if z_center is not None else (core.CHEST + 0.010)
    c_sp = spine_at(zc)
    hw, hh = 0.5 * float(w_pad), 0.5 * float(h_pad)

    ref_chunks = [core.CO[(~core.ARM) & (core.CO[:, 1] > 0.01) & (np.abs(core.CO[:, 0]) <= hw + 0.045) & (np.abs(core.CO[:, 2] - zc) <= hh + 0.045)]]
    y_coat_p96 = 0.0
    if torso_ent is not None and 'glb' in torso_ent:
        tglb = ROOT / torso_ent['glb']
        if tglb.exists():
            tj, tb = glbio.read_glb(tglb.read_bytes())
            pr_t = tj['meshes'][0]['primitives'][0]
            Pt = _gl_to_bl(glbio.accessor(tj, tb, pr_t['attributes']['POSITION']).astype(np.float64))
            Tt = glbio.accessor(tj, tb, pr_t['indices']).reshape(-1, 3)
            va, vb, vc = Pt[Tt[:, 0]], Pt[Tt[:, 1]], Pt[Tt[:, 2]]
            T_sub = np.vstack([Pt, (va + vb + vc) / 3.0, 0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va)])
            T_bk = T_sub[(T_sub[:, 1] > 0.01) & (np.abs(T_sub[:, 0]) <= hw + 0.045) & (np.abs(T_sub[:, 2] - zc) <= hh + 0.045)]
            if len(T_bk):
                ref_chunks.append(T_bk)
                T_ctr = T_bk[np.abs(T_bk[:, 0]) <= 0.125]
                if len(T_ctr):
                    y_coat_p96 = float(np.percentile(T_ctr[:, 1], 96))
    ref_pts = np.vstack(ref_chunks)

    def _y_back_at(qx, qz):
        near = ref_pts[(np.abs(ref_pts[:, 0] - qx) <= 0.028) & (np.abs(ref_pts[:, 2] - qz) <= 0.028)]
        if len(near):
            return max(float(near[:, 1].max()), y_coat_p96)
        near2 = ref_pts[(np.abs(ref_pts[:, 0] - qx) <= 0.052) & (np.abs(ref_pts[:, 2] - qz) <= 0.052)]
        if len(near2):
            return max(float(near2[:, 1].max()), y_coat_p96)
        h_b = first_hit(spine_at(qz), BACK_DIR, bvh=core.BVH_T) or 0.11
        return max(float(spine_at(qz)[1]) + float(h_b) + 0.024, y_coat_p96)

    rows_p, cols_p = 14, 22
    angs = np.linspace(0.0, 2.0 * math.pi, cols_p, endpoint=False)
    Q = np.zeros((rows_p, cols_p, 3), dtype=np.float64)
    for i in range(rows_p):
        v = i / float(rows_p - 1)
        z_i = (zc + hh) - 2.0 * hh * v
        taper = 0.24 if i in (0, rows_p - 1) else (0.78 if i in (1, rows_p - 2) else 1.0)
        for j, an in enumerate(angs):
            px = float(c_sp[0]) + math.cos(an) * hw * taper
            yb = _y_back_at(px, z_i)
            u_depth = 0.5 * (1.0 + math.sin(an))
            py = yb + float(gap) + float(thick) * taper * u_depth
            Q[i, j] = [px, py, z_i]

    pad_p = paint or P('pmn_oak_bark', 0.07, [
        B('bottom', 0.0, 0.06, 'pmn_cured_bark', 'pmn_bunchgrass', 'pmn_oak_bark', 0.08),
    ], fabric='cloth.bark.tapa')
    pad = Part(f'{gid}_dorsal_pad', Q, True, ['body'] * rows_p, pad_p, rigid_joint='Spine2', role='drape')
    pad.no_conform = True
    y_post = float(Q[rows_p // 2, :, 1].max())

    rows_m, cols_m = 5, 7
    Q_m = np.zeros((rows_m, cols_m, 3), dtype=np.float64)
    for r_m in range(rows_m):
        uz = (r_m / float(rows_m - 1) - 0.5) * 2.0
        for c_m in range(cols_m):
            ux = (c_m / float(cols_m - 1) - 0.5) * 2.0
            Q_m[r_m, c_m] = [float(c_sp[0]) + ux * hw * 0.78, y_post - 0.002 - 0.003 * (ux * ux + uz * uz), zc - uz * hh * 0.78]
    lashmat = Part(f'{gid}_lashmat', Q_m, False, ['body'] * rows_m, pad_p, rigid_joint='Spine2', role='drape')
    lashmat.no_conform = True

    p_back_ctr = np.array([float(c_sp[0]), y_post, zc], dtype=np.float64)
    return [pad, lashmat], p_back_ctr


def _mark_dorsal_parts(parts):
    out = []
    for pt in parts:
        if isinstance(pt, (list, tuple)):
            out.extend(_mark_dorsal_parts(pt))
        elif pt is not None:
            pt.rigid_joint = 'Spine2'
            pt.role = 'drape'
            pt.no_conform = True
            out.append(pt)
    return out


def _pmn_dorsal_cape(name, paint, torso_ent=None, z_bot=None):
    """Ceremonial / Shock-Champion dorsal pelt & Korona-feather mantle contoured `+9..16 mm` behind paired
    `torso_ent` upper back (`Gate 5B` `< 36 mm` & `> -4 mm` clip), parented below `Spine1` (`Gate 4` & `5F` clean),
    and monotonically sloped across the female lumbar hollow (`Gate 5D` clean)."""
    zb = (core.KNEE + 0.08) if z_bot is None else float(z_bot)
    pt = cape(name, zb, paint, ease=0.022, flare=0.10, rows=28, n=38, stiff=0.88, back_push=0.0)
    R_p, C_p = pt.P.shape[:2]
    z_sh_lo = core.SHOULDER - 0.180
    z_cr = core.CROTCH

    tb_pts = None
    if torso_ent is not None and 'glb' in torso_ent:
        tglb = ROOT / torso_ent['glb']
        if tglb.exists():
            tj, tb = glbio.read_glb(tglb.read_bytes())
            pr_t = tj['meshes'][0]['primitives'][0]
            Pt = _gl_to_bl(glbio.accessor(tj, tb, pr_t['attributes']['POSITION']).astype(np.float64))
            Tt = glbio.accessor(tj, tb, pr_t['indices']).reshape(-1, 3)
            va, vb, vc = Pt[Tt[:, 0]], Pt[Tt[:, 1]], Pt[Tt[:, 2]]
            T_sub = np.vstack([Pt, (va + vb + vc) / 3.0, 0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va)])
            cand = T_sub[(T_sub[:, 1] > 0.030) & (np.abs(T_sub[:, 0]) <= 0.180)]
            if len(cand):
                tb_pts = cand

    if tb_pts is not None:
        for k in range(R_p):
            z_r = float(pt.P[k, :, 2].mean())
            w_top_keep = float(np.clip((core.SHOULDER - 0.012 - z_r) / 0.032, 0.0, 1.0))
            if w_top_keep > 0.02 and z_r >= z_sh_lo - 0.015:
                w_lo = 1.0 if z_r >= z_sh_lo else max(0.0, (z_r - (z_sh_lo - 0.015)) / 0.015)
                w_u = w_top_keep * w_lo
                y_row = pt.P[k, :, 1].copy()
                for j in range(C_p):
                    px, py, pz = float(pt.P[k, j, 0]), float(pt.P[k, j, 1]), float(pt.P[k, j, 2])
                    near_tb = tb_pts[(np.abs(tb_pts[:, 0] - px) <= 0.026) & (np.abs(tb_pts[:, 2] - pz) <= 0.026)]
                    if len(near_tb):
                        y_tb_outer = float(np.percentile(near_tb[:, 1], 96))
                        y_tb_base = float(np.percentile(near_tb[:, 1], 90))
                        y_lo = y_tb_outer + 0.0085
                        y_hi = max(y_lo + 0.0010, y_tb_base + 0.016)
                        y_want = float(np.clip(py, y_lo, y_hi))
                        y_row[j] = (1.0 - w_u) * py + w_u * y_want
                if C_p >= 6:
                    y_sm = y_row.copy()
                    y_sm[1:-1] = 0.50 * y_row[1:-1] + 0.25 * (y_row[:-2] + y_row[2:])
                    y_row = y_sm
                pt.P[k, :, 1] = y_row

    glute_m = (np.abs(core.CO[:, 0]) <= 0.14) & (np.abs(core.CO[:, 2] - z_cr) <= 0.045) & (core.CO[:, 1] > 0.04)
    y_glute = float(core.CO[glute_m, 1].max()) if glute_m.any() else 0.140
    y_target_cr = y_glute + 0.078

    k_anchor = 0
    for k in range(R_p):
        if float(pt.P[k, :, 2].mean()) >= z_sh_lo:
            k_anchor = k
    y_anchor = pt.P[k_anchor, :, 1].copy()
    z_anchor = float(pt.P[k_anchor, :, 2].mean())

    for k in range(k_anchor + 1, R_p):
        z_r = float(pt.P[k, :, 2].mean())
        if z_r >= z_cr:
            t_mid = float(np.clip((z_anchor - z_r) / max(z_anchor - z_cr, 1e-6), 0.0, 1.0))
            t_s = t_mid ** 1.12
            y_ramp = y_anchor + np.maximum(0.024, y_target_cr - y_anchor) * t_s
            pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], y_ramp)
        else:
            t_low = min(1.0, (z_cr - z_r) / 0.65)
            y_cr_row = np.maximum(pt.P[k - 1, :, 1], y_target_cr)
            pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], y_cr_row + 0.016 * t_low)

    for k in range(2, R_p):
        z_r = float(pt.P[k, :, 2].mean())
        if z_r <= core.SHOULDER - 0.045:
            dz_row = max(0.01, float(pt.P[k - 1, :, 2].mean() - z_r))
            max_step = 0.030 * (dz_row / 0.060)
            if z_r >= z_sh_lo:
                min_step = np.where(np.abs(pt.P[k, :, 0]) <= 0.085, -0.006 * (dz_row / 0.060), -0.034)
            else:
                min_step = np.full(C_p, 0.0008, dtype=np.float64)
            pt.P[k, :, 1] = np.clip(pt.P[k, :, 1], pt.P[k - 1, :, 1] + min_step, pt.P[k - 1, :, 1] + max_step)

    z_lim = float(core.J('Spine1')[2]) - 0.030
    r_spine = int(np.argmin(np.abs(pt.P[:, :, 2].mean(axis=1) - z_lim)))
    while r_spine < R_p - 3 and float(pt.P[r_spine, :, 2].max()) + 0.02 >= float(core.J('Spine1')[2]) - 1e-4:
        r_spine += 1
    pt.cloth = {'start': r_spine, 'stiff': 0.88, 'layer': 2}
    pt.no_conform = True
    return pt


# ===========================================================================================================
# 3. ALL 13 PAYNTJA-MANA TIER BUILDERS (`mpfb_male` & `mpfb_female` PARITY)
# ===========================================================================================================
def _build_all_tiers_for_sex(sex):
    entries = []
    is_f = (sex == 'f')
    up = np.array([0.0, 0.0, 1.0], dtype=np.float64)
    left = np.array([1.0, 0.0, 0.0], dtype=np.float64)

    # Canonical Payntja-Mana Paints
    p_rarrk_bark = P('pmn_oak_bark', 0.06, [
        B('bottom', 0.0, 0.08, 'pmn_rarrk_crosshatch', 'pmn_pipeclay', 'pmn_red_ochre', 0.10),
        B('top', 0.0, 0.04, 'solid', 'pmn_charcoal'),
    ], [PN(0.0, 1.0, 'pmn_rarrk_crosshatch', 'pmn_pipeclay', 'pmn_oak_bark', 0.22)], fabric='cloth.bark.tapa')

    p_rarrk_crimson = P('pmn_red_ochre', 0.05, [
        B('bottom', 0.0, 0.10, 'pmn_hand_track_rings', 'pmn_pipeclay', 'pmn_charcoal', 0.12),
        B('top', 0.0, 0.04, 'solid', 'pmn_celadonite_hi'),
    ], [PN(0.0, 1.0, 'pmn_rarrk_crosshatch', 'pmn_yellow_ochre', 'pmn_red_ochre', 0.22)], fabric='cloth.bark.tapa')

    p_kayapo_war = P('pmn_charcoal', 0.05, [
        B('bottom', 0.0, 0.08, 'pmn_hand_track_rings', 'pmn_pipeclay', 'pmn_red_ochre', 0.10),
        B('top', 0.0, 0.04, 'solid', 'pmn_crimson_hi'),
    ], [PN(0.0, 1.0, 'pmn_kayapo_dots', 'pmn_pipeclay', 'pmn_charcoal', 0.22)], fabric='armor.lamellar.rawhide')

    p_hand_dreaming = P('pmn_juniper_bark', 0.05, [
        B('bottom', 0.0, 0.08, 'pmn_rarrk_crosshatch', 'pmn_yellow_ochre', 'pmn_red_ochre', 0.10),
        B('top', 0.0, 0.04, 'solid', 'pmn_pipeclay'),
    ], [PN(0.0, 1.0, 'pmn_hand_track_rings', 'pmn_pipeclay', 'pmn_juniper_bark', 0.24)], fabric='armor.lamellar.horn')

    p_cured_bark = P('pmn_oak_bark', 0.07, [
        B('bottom', 0.0, 0.06, 'pmn_rarrk_crosshatch', 'pmn_pipeclay', 'pmn_red_ochre', 0.08),
    ], [PN(0.0, 1.0, 'pmn_cured_bark', 'pmn_bunchgrass', 'pmn_oak_bark', 0.18)], fabric='cloth.bark.tapa')

    p_bunchgrass = P('pmn_bunchgrass', 0.07, [
        B('bottom', 0.0, 0.06, 'pmn_rarrk_crosshatch', 'pmn_red_ochre', 'pmn_charcoal', 0.08),
    ], [PN(0.0, 1.0, 'pmn_cured_bark', 'pmn_red_ochre', 'pmn_bunchgrass', 0.16)], fabric='straw.reed.plaited')

    p_pronghorn = P('pmn_pronghorn', 0.06, [
        B('bottom', 0.0, 0.06, 'pmn_kayapo_dots', 'pmn_pipeclay', 'pmn_red_ochre', 0.09),
    ], [PN(0.0, 1.0, 'pmn_cured_bark', 'pmn_pipeclay', 'pmn_pronghorn', 0.16)], fabric='leather.buckskin')

    p_korona_plume = P('pmn_crimson_hi', 0.04, [
        B('bottom', 0.0, 0.06, 'solid', 'pmn_pipeclay'),
        B('top', 0.0, 0.05, 'solid', 'pmn_celadonite_hi'),
    ], [PN(0.0, 1.0, 'pmn_korona_plume', 'pmn_celadonite_hi', 'pmn_crimson_hi', 0.20)], fabric='plumage.feathers.raptor')

    p_wandjina_halo = P('pmn_pipeclay', 0.04, [
        B('bottom', 0.0, 0.07, 'pmn_rarrk_crosshatch', 'pmn_red_ochre', 'pmn_charcoal', 0.08),
        B('top', 0.0, 0.05, 'rays', 'pmn_red_ochre', 'pmn_pipeclay', 0.03),
    ], [PN(0.0, 1.0, 'pmn_hand_track_rings', 'pmn_red_ochre', 'pmn_pipeclay', 0.22)], fabric='plumage.feathers.raptor')

    p_seed_bead = P('pmn_red_ochre', 0.04, [
        B('bottom', 0.0, 0.04, 'beads', 'pmn_pipeclay', 'pmn_celadonite_hi', 0.025),
        B('top', 0.0, 0.04, 'beads', 'pmn_yellow_ochre', 'pmn_charcoal', 0.025),
    ], [PN(0.0, 1.0, 'pmn_kayapo_dots', 'pmn_pipeclay', 'pmn_red_ochre', 0.18)], fabric='beads.glass')

    p_pitch_tus = P('pmn_pinyon_pitch', 0.06, [
        B('top', 0.0, 0.06, 'pmn_rarrk_crosshatch', 'pmn_yellow_ochre', 'pmn_red_ochre', 0.08),
    ], [PN(0.0, 1.0, 'pmn_cured_bark', 'pmn_bunchgrass', 'pmn_pinyon_pitch', 0.16)], fabric='straw.reed.plaited')

    p_winter_fur = P('pmn_winter_pelt', 0.06, [
        B('bottom', 0.0, 0.08, 'pmn_rarrk_crosshatch', 'pmn_pipeclay', 'pmn_red_ochre', 0.10),
    ], fabric='fur.wolf')

    # -------------------------------------------------------------------------------------------------------
    # 1. `cliff_folk` (0.18) — Alcove Camas-Digger & Rarrk Bark-Cloth Commoner
    # -------------------------------------------------------------------------------------------------------
    hb1 = head_rings(f'pmn_{sex}_cliff_hb', 0.67, 0.73, 0.004, p_bunchgrass, n=36, rows=5)
    entries.append(_pmn_assemble(f'pmn_{sex}_cliff_headband', 'Payntja Bunchgrass & Pipeclay Brow-Headband', 'head',
                                 [hb1], covers_hair=False))

    t1_tr = torso_tube(f'pmn_{sex}_cliff_tr', core.TOP - 0.004, core.WAIST - 0.062, 0.024, p_rarrk_bark, n=42, rows=14)
    t1_col = stand_collar(f'pmn_{sex}_cliff_col', p_bunchgrass, high=0.024)
    t1_slv = _pmn_sleeves(f'pmn_{sex}_cliff', 'wrist', p_cured_bark)
    _pre_expand_trunk_for_sleeves(t1_tr, t1_slv)
    t1_belt = _proud_belt(f'pmn_{sex}_cliff_belt', core.WAIST - 0.048, core.WAIST + 0.026, p_bunchgrass, [t1_tr])
    t1_ent = _pmn_assemble(f'pmn_{sex}_cliff_bark_tunic', 'Alcove Rarrk Bark-Cloth & Pronghorn Plateau Tunic', 'torso',
                           [t1_tr, t1_col] + t1_slv + [t1_belt])
    entries.append(t1_ent)

    entries.append(_pmn_assemble(f'pmn_{sex}_cliff_wristwraps', 'Twined Willow-Withe & Pronghorn Sinew Wristwraps', 'gloves',
                                 _pmn_vambraces(f'pmn_{sex}_cliff_wrp', p_bunchgrass, f0=0.58, f1=0.93, over_sleeve=True)))
    entries.append(_pmn_assemble(f'pmn_{sex}_cliff_bark_leggings', 'Woven Bunchgrass & Cured-Bark Plateau Leggings', 'legs',
                                 _pmn_trousers(f'pmn_{sex}_cliff_bark_leggings', p_cured_bark), legged=True))
    entries.append(_pmn_assemble(f'pmn_{sex}_cliff_buck_moccasins', 'Sinew-Sewn Pronghorn Hide Alcove Moccasins', 'feet',
                                 boots(f'pmn_{sex}_cliff_buck_moccasins', P('pmn_charcoal', 0.07), p_pronghorn, top=0.38, ease_top=0.019)))

    b1_pad, b1_ctr = _dorsal_pack_pad(f'pmn_{sex}_cliff_tus', t1_ent, paint=p_bunchgrass, w_pad=0.17, h_pad=0.20)
    b1_tus = horn(f'pmn_{sex}_tus_jar',
                  [b1_ctr - up * 0.11 - BACK_DIR * 0.004, b1_ctr + BACK_DIR * 0.045, b1_ctr + up * 0.12 + BACK_DIR * 0.032],
                  0.068, 0.052, p_pitch_tus, n=20, rows=15, rigid_joint='Spine2')
    b1_stick = horn(f'pmn_{sex}_camas_stick',
                    [b1_ctr + left * 0.062 - up * 0.14 + BACK_DIR * 0.025, b1_ctr + left * 0.072 + up * 0.18 + BACK_DIR * 0.030],
                    0.013, 0.009, P('pmn_juniper_bark', 0.05, fabric='armor.lamellar.horn'), n=10, rows=8, rigid_joint='Spine2')
    entries.append(_pmn_assemble(f'pmn_{sex}_cliff_tus_basket', 'Pinyon-Pitch Sealed Coiled Willow Tus Water-Basket', 'back',
                                 _mark_dorsal_parts([b1_pad, b1_tus, b1_stick])))

    # -------------------------------------------------------------------------------------------------------
    # 2. `woodcarver` (0.12) — Coolamon & Pukamani Juniper-Log Carver & Pigment-Grinder
    # -------------------------------------------------------------------------------------------------------
    hb2 = head_rings(f'pmn_{sex}_carver_hb', 0.67, 0.73, 0.004, p_rarrk_crimson, n=36, rows=5)
    entries.append(_pmn_assemble(f'pmn_{sex}_carver_headband', 'Rarrk-Painted Bark & Ochre Carver Brow-Headband', 'head',
                                 [hb2], covers_hair=False))

    t2_tr = torso_tube(f'pmn_{sex}_carver_tr', core.TOP - 0.004, core.WAIST - 0.062, 0.024, p_pronghorn, n=42, rows=14)
    t2_col = stand_collar(f'pmn_{sex}_carver_col', p_rarrk_bark, high=0.024)
    t2_slv = _pmn_sleeves(f'pmn_{sex}_carver', 0.45, p_pronghorn, rows=7)
    _pre_expand_trunk_for_sleeves(t2_tr, t2_slv)
    t2_sash = _proud_crossed_sash(f'pmn_{sex}_carver_strap', p_rarrk_bark, [t2_tr], width=0.066)
    t2_belt = _proud_belt(f'pmn_{sex}_carver_belt', core.WAIST - 0.050, core.WAIST + 0.028, p_rarrk_crimson, [t2_tr, t2_sash])
    t2_ent = _pmn_assemble(f'pmn_{sex}_carver_apron_tunic', 'Ochre-Stained Pronghorn & Rarrk Bark Carver Apron-Tunic', 'torso',
                           [t2_tr, t2_col] + t2_slv + [t2_sash, t2_belt])
    entries.append(t2_ent)

    entries.append(_pmn_assemble(f'pmn_{sex}_carver_bone_cuffs', 'Ochre-Wiped Rawhide & Bone-Bead Carver Forearm Wraps', 'gloves',
                                 _pmn_vambraces(f'pmn_{sex}_carver_cuf', p_seed_bead, f0=0.52, f1=0.92, over_sleeve=False)))
    entries.append(_pmn_assemble(f'pmn_{sex}_carver_ochre_leggings', 'Danxia Ochre-Dusted Bark & Hide Carver Leggings', 'legs',
                                 _pmn_trousers(f'pmn_{sex}_carver_ochre_leggings', p_pronghorn), legged=True))
    entries.append(_pmn_assemble(f'pmn_{sex}_carver_crag_boots', 'Rawhide-Lashed Juniper-Carver Crag Boots', 'feet',
                                 boots(f'pmn_{sex}_carver_crag_boots', P('pmn_charcoal', 0.07), p_cured_bark, top=0.39, ease_top=0.019)))

    b2_pad, b2_ctr = _dorsal_pack_pad(f'pmn_{sex}_carver_hod', t2_ent, paint=p_cured_bark, w_pad=0.18, h_pad=0.22)
    b2_cool = blob(f'pmn_{sex}_coolamon_trough', b2_ctr + BACK_DIR * 0.022, (0.20, 0.058, 0.28),
                   p_rarrk_bark, n=20, rows=15, out=BACK_DIR, rigid_joint='Spine2')
    b2_slab = blob(f'pmn_{sex}_ochre_slab', b2_ctr - up * 0.04 + BACK_DIR * 0.048, (0.12, 0.028, 0.14),
                   p_rarrk_crimson, n=14, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(_pmn_assemble(f'pmn_{sex}_carver_coolamon_hod', 'Carved Juniper-Burl Coolamon Trough & Ochre Grinding Hod', 'back',
                                 _mark_dorsal_parts([b2_pad, b2_cool, b2_slab])))

    # -------------------------------------------------------------------------------------------------------
    # 3. `cliff_fisher` (0.12) — Moat-Seep Bunchgrass Cape & Willow-Trap Fisher
    # -------------------------------------------------------------------------------------------------------
    h3_cap = _open_brow_cap(f'pmn_{sex}_fisher_cap', p_bunchgrass, f_brow=0.63, f_nape=-0.09, f_top=1.18, ease=0.019, peak=0.035)
    h3_brim = brim(f'pmn_{sex}_fisher_brim', 0.65, 0.125, p_bunchgrass, ease=0.014, rows=5, n=40, lift=0.018, scallop=0.08)
    entries.append(_pmn_assemble(f'pmn_{sex}_fisher_sun_hat', 'Woven Canyon-Willow & Bunchgrass Sun-and-Spray Hat', 'head',
                                 [h3_cap, h3_brim], covers_hair=True))

    t3_tr = torso_tube(f'pmn_{sex}_fisher_tr', core.TOP - 0.004, core.WAIST - 0.062, 0.024, p_cured_bark, n=42, rows=14)
    t3_col = stand_collar(f'pmn_{sex}_fisher_col', p_bunchgrass, high=0.024)
    t3_slv = _pmn_sleeves(f'pmn_{sex}_fisher', 'wrist', p_cured_bark)
    _pre_expand_trunk_for_sleeves(t3_tr, t3_slv)
    t3_shawl = _proud_shawl(f'pmn_{sex}_fisher_rainshawl', 0.125, p_bunchgrass, [t3_tr], drop=0.102)
    t3_belt = _proud_belt(f'pmn_{sex}_fisher_belt', core.WAIST - 0.048, core.WAIST + 0.026, p_pitch_tus, [t3_tr])
    t3_ent = _pmn_assemble(f'pmn_{sex}_fisher_bunchgrass_cape', 'Stripe-Bunchgrass & Cured-Bark Rain-Shawl Tunic', 'torso',
                           [t3_tr, t3_col] + t3_slv + [t3_shawl, t3_belt])
    entries.append(t3_ent)

    entries.append(_pmn_assemble(f'pmn_{sex}_fisher_willow_wraps', 'Plaited Willow-Withe & Pitch-Cord Wristwraps', 'gloves',
                                 _pmn_vambraces(f'pmn_{sex}_fisher_wrp', p_bunchgrass, f0=0.56, f1=0.93, over_sleeve=True)))
    entries.append(_pmn_assemble(f'pmn_{sex}_fisher_bunchgrass_kilt', 'Woven Bunchgrass & Cured-Oak Bark Fisher Wrap-Kilt', 'legs',
                                 _bark_wrap_kilt(f'pmn_{sex}_fisher_kilt', p_bunchgrass), legged=False))
    entries.append(_pmn_assemble(f'pmn_{sex}_fisher_cliff_sandals', 'Strapped Rawhide & Willow-Cord Moat-Wall Cliff Sandals', 'feet',
                                 sandal(f'pmn_{sex}_fisher_cliff_sandals', P('pmn_juniper_bark', 0.06), P('pmn_pronghorn', 0.05), guard=False, laces=2)))

    b3_pad, b3_ctr = _dorsal_pack_pad(f'pmn_{sex}_fisher_creel', t3_ent, paint=p_bunchgrass, w_pad=0.17, h_pad=0.20)
    b3_creel = horn(f'pmn_{sex}_willow_creel_cone',
                    [b3_ctr - up * 0.12 - BACK_DIR * 0.004, b3_ctr + BACK_DIR * 0.042, b3_ctr + up * 0.13 + BACK_DIR * 0.036],
                    0.054, 0.078, p_bunchgrass, n=20, rows=15, rigid_joint='Spine2')
    entries.append(_pmn_assemble(f'pmn_{sex}_fisher_willow_creel', 'Coiled Canyon-Willow Seep Fish-Creel', 'back',
                                 _mark_dorsal_parts([b3_pad, b3_creel])))

    # -------------------------------------------------------------------------------------------------------
    # 4. `sling_hunter` (0.12) — Playa Pronghorn & Woomera Stalker (`open_torso=True` on M, closed on F)
    # -------------------------------------------------------------------------------------------------------
    h4_cap = _open_brow_cap(f'pmn_{sex}_stalker_hood_cap', p_pronghorn, f_brow=0.63, f_nape=-0.095, f_top=1.16, ease=0.020)
    h4_ears = []
    a_h, b_h, up_h, bk_h, left_h = head_frame()
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        pe, _ = _snap_to_part(h4_cap, a_h + (b_h - a_h) * 0.92 + left_h * (sgn * 0.068) - bk_h * 0.010, push=-0.003)
        h4_ears.append(horn(f'pmn_{sex}_prong_ear_{tag}', [pe, pe + up_h * 0.065 + left_h * (sgn * 0.020) + bk_h * 0.012],
                            0.018, 0.004, p_pronghorn, n=10, rows=6, rigid_joint='Head'))
    entries.append(_pmn_assemble(f'pmn_{sex}_stalker_pronghorn_hood', 'Playa Pronghorn-Hide Decoy Stalker Hood', 'head',
                                 [h4_cap] + h4_ears, covers_hair=True))

    if not is_f:
        t4_s1 = _proud_crossed_sash(f'pmn_{sex}_stalker_band_a', p_seed_bead, [], width=0.064, bare_trunk=True, flip_x=False)
        t4_s2 = _proud_crossed_sash(f'pmn_{sex}_stalker_band_b', p_kayapo_war, [t4_s1], width=0.060, clearance=0.0105, bare_trunk=True, flip_x=True)
        t4_belt = _proud_belt(f'pmn_{sex}_stalker_belt', core.WAIST - 0.044, core.WAIST + 0.028, p_pronghorn, [t4_s1, t4_s2], bare_trunk=True, extra_kilt_ease=0.015)
        t4_med = _hand_track_medallion(f'pmn_{sex}_stalker', [t4_s1, t4_s2], core.CHEST + 0.030, radius=0.040, bare_trunk=True)
        t4_arms = _pmn_vambraces(f'pmn_{sex}_stalker_bicep', p_seed_bead, f0=0.22, f1=0.44, ease=0.011, over_sleeve=False)
        t4_ent = _pmn_assemble(f'pmn_{sex}_stalker_harness', 'Kayapo Body-Paint Bandoliers & Stencilled-Hand Stalker Harness', 'torso',
                               [t4_s1, t4_s2, t4_belt, t4_med] + t4_arms, open_torso=True)
    else:
        t4_tr = torso_tube(f'pmn_{sex}_stalker_bod', core.TOP - 0.004, core.WAIST - 0.062, 0.024, p_pronghorn, n=42, rows=14)
        t4_col = stand_collar(f'pmn_{sex}_stalker_col', p_seed_bead, high=0.024)
        t4_slv = _pmn_sleeves(f'pmn_{sex}_stalker', 0.42, p_pronghorn, rows=7)
        _pre_expand_trunk_for_sleeves(t4_tr, t4_slv)
        t4_s1 = _proud_crossed_sash(f'pmn_{sex}_stalker_band_f', p_seed_bead, [t4_tr], width=0.064)
        t4_belt = _proud_belt(f'pmn_{sex}_stalker_belt_f', core.WAIST - 0.048, core.WAIST + 0.028, p_kayapo_war, [t4_tr, t4_s1])
        t4_med = _hand_track_medallion(f'pmn_{sex}_stalker_f', [t4_tr, t4_s1], core.CHEST + 0.035, radius=0.040)
        t4_ent = _pmn_assemble(f'pmn_{sex}_stalker_harness', 'Pronghorn-Hide & Rarrk Woomera Stalker Hunt-Bodice', 'torso',
                               [t4_tr, t4_col] + t4_slv + [t4_s1, t4_belt, t4_med], open_torso=False)
    entries.append(t4_ent)

    entries.append(_pmn_assemble(f'pmn_{sex}_stalker_sinew_bracers', 'Pronghorn Rawhide & Bone-Bead Woomera Bracers', 'gloves',
                                 _pmn_vambraces(f'pmn_{sex}_stalker_brc', p_pronghorn, f0=0.50, f1=0.92, over_sleeve=False)))
    entries.append(_pmn_assemble(f'pmn_{sex}_stalker_pronghorn_leggings', 'Playa Brush-Tanned Pronghorn Stalker Leggings', 'legs',
                                 _pmn_trousers(f'pmn_{sex}_stalker_pronghorn_leggings', p_pronghorn), legged=True))
    entries.append(_pmn_assemble(f'pmn_{sex}_stalker_playa_moccasins', 'Soft-Soled Pronghorn Playa Stalker Moccasins', 'feet',
                                 boots(f'pmn_{sex}_stalker_playa_moccasins', P('pmn_juniper_bark', 0.07), p_pronghorn, top=0.38, ease_top=0.019)))

    b4_pad, b4_ctr = _dorsal_pack_pad(f'pmn_{sex}_stalker_quiv', t4_ent, paint=p_pronghorn, w_pad=0.16, h_pad=0.20)
    b4_tube = horn(f'pmn_{sex}_dart_quiver_body',
                   [b4_ctr - left * 0.045 - up * 0.13 - BACK_DIR * 0.004,
                    b4_ctr + BACK_DIR * 0.030,
                    b4_ctr + left * 0.055 + up * 0.15 + BACK_DIR * 0.032],
                   0.044, 0.048, p_rarrk_bark, n=20, rows=15, rigid_joint='Spine2')
    b4_darts = horn(f'pmn_{sex}_woomera_darts',
                    [b4_ctr + left * 0.040 + up * 0.11 + BACK_DIR * 0.028,
                     b4_ctr + left * 0.068 + up * 0.23 + BACK_DIR * 0.035],
                    0.024, 0.030, p_korona_plume, n=12, rows=6, rigid_joint='Spine2')
    entries.append(_pmn_assemble(f'pmn_{sex}_stalker_dart_quiver', 'Woven Willow & Rarrk Bark Woomera-Dart Quiver', 'back',
                                 _mark_dorsal_parts([b4_pad, b4_tube, b4_darts])))

    # -------------------------------------------------------------------------------------------------------
    # 5. `whistle_scout` (0.14) — Canyon-Lip Bullroarer & Track-Ring Scout
    # -------------------------------------------------------------------------------------------------------
    hb5 = head_rings(f'pmn_{sex}_scout_hb', 0.67, 0.73, 0.004, p_seed_bead, n=36, rows=5)
    entries.append(_pmn_assemble(f'pmn_{sex}_scout_headband', 'Canyon-Lip Rarrk & Celadonite-Bead Scout Headband', 'head',
                                 [hb5], covers_hair=False))

    t5_tr = torso_tube(f'pmn_{sex}_scout_tr', core.TOP - 0.004, core.WAIST - 0.062, 0.024, p_hand_dreaming, n=42, rows=14)
    t5_col = stand_collar(f'pmn_{sex}_scout_col', p_seed_bead, high=0.025)
    t5_slv = _pmn_sleeves(f'pmn_{sex}_scout', 'elbow', p_cured_bark, rows=9)
    _pre_expand_trunk_for_sleeves(t5_tr, t5_slv)
    t5_sash = _proud_crossed_sash(f'pmn_{sex}_scout_cord', p_seed_bead, [t5_tr], width=0.064)
    t5_belt = _proud_belt(f'pmn_{sex}_scout_belt', core.WAIST - 0.048, core.WAIST + 0.028, p_kayapo_war, [t5_tr, t5_sash])
    t5_med = _hand_track_medallion(f'pmn_{sex}_scout', [t5_tr, t5_sash], core.CHEST + 0.032, radius=0.040)
    entries.append((t5_ent := _pmn_assemble(f'pmn_{sex}_scout_bark_jerkin', 'Cured-Bark & Track-Ring Bullroarer Scout Jerkin', 'torso',
                                            [t5_tr, t5_col] + t5_slv + [t5_sash, t5_belt, t5_med])))

    entries.append(_pmn_assemble(f'pmn_{sex}_scout_seed_armlets', 'Beaded Bone & Canyon-Seed Scout Armlets', 'gloves',
                                 _pmn_vambraces(f'pmn_{sex}_scout_arm', p_seed_bead, f0=0.52, f1=0.92, over_sleeve=False)))
    entries.append(_pmn_assemble(f'pmn_{sex}_scout_track_leggings', 'Charcoal & Ochre Track-Painted Runner Leggings', 'legs',
                                 _pmn_trousers(f'pmn_{sex}_scout_track_leggings', p_kayapo_war), legged=True))
    entries.append(_pmn_assemble(f'pmn_{sex}_scout_crag_boots', 'Lashed Rawhide Canyon-Lip Runner Boots', 'feet',
                                 boots(f'pmn_{sex}_scout_crag_boots', P('pmn_charcoal', 0.07), p_hand_dreaming, top=0.40, ease_top=0.019)))

    b5_pad, b5_ctr = _dorsal_pack_pad(f'pmn_{sex}_scout_shd', t5_ent, paint=p_cured_bark, w_pad=0.17, h_pad=0.21)
    b5_shd = blob(f'pmn_{sex}_oval_bark_shield', b5_ctr + BACK_DIR * 0.020, (0.23, 0.036, 0.31),
                  p_hand_dreaming, n=20, rows=15, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(_pmn_assemble(f'pmn_{sex}_scout_bark_shield', 'Oval Track-Ring & Stencilled-Hand Painted Bark Shield', 'back',
                                 _mark_dorsal_parts([b5_pad, b5_shd])))

    # -------------------------------------------------------------------------------------------------------
    # 6. `slat_warrior` (0.10) — Painted Bark & Hardwood-Rod Warra Heavy Foot
    # -------------------------------------------------------------------------------------------------------
    h6_cap = _open_brow_cap(f'pmn_{sex}_warra_casque', p_hand_dreaming, f_brow=0.63, f_nape=-0.09, f_top=1.15, ease=0.019)
    h6_crest = crest(f'pmn_{sex}_warra_plume_crest', 0.095, p_korona_plume, rows=5, cols=16, a0=-0.65, a1=1.35, thick=0.012, host_part=h6_cap)
    entries.append(_pmn_assemble(f'pmn_{sex}_warra_feather_casque', 'Korona Feather-Crested Mountain-Mahogany Warra Casque', 'head',
                                 [h6_cap, h6_crest], covers_hair=True))

    t6_tr = torso_tube(f'pmn_{sex}_warra_cuir', core.TOP - 0.004, core.WAIST - 0.062, 0.025, p_rarrk_crimson, n=44, rows=15)
    t6_col = stand_collar(f'pmn_{sex}_warra_col', p_hand_dreaming, high=0.028)
    t6_slv = _pmn_sleeves(f'pmn_{sex}_warra', 'wrist', p_rarrk_bark)
    _pre_expand_trunk_for_sleeves(t6_tr, t6_slv)
    t6_pld = [_push_arm_out(pauldron(f'pmn_{sex}_warra_pld_{s[0]}', s, p_hand_dreaming), s, dr=0.012) for s in (L, R)]
    t6_belt = _proud_belt(f'pmn_{sex}_warra_belt', core.WAIST - 0.050, core.WAIST + 0.030, p_kayapo_war, [t6_tr])
    t6_ent = _pmn_assemble(f'pmn_{sex}_warra_bark_cuirass', 'Cured-Oak Bark & Mahogany-Rod X-Ray Spirit Warra Cuirass', 'torso',
                           [t6_tr, t6_col] + t6_slv + t6_pld + [t6_belt])
    entries.append(t6_ent)

    entries.append(_pmn_assemble(f'pmn_{sex}_warra_bark_vambraces', 'Sinew-Lashed Rarrk Bark & Hardwood Vambraces', 'gloves',
                                 _pmn_vambraces(f'pmn_{sex}_warra_vam', p_hand_dreaming, f0=0.46, f1=0.93, over_sleeve=True)))
    entries.append(_pmn_assemble(f'pmn_{sex}_warra_ochre_leggings', 'Kayapo-Banded Charcoal & Red-Ochre Warra Leggings', 'legs',
                                 _pmn_trousers(f'pmn_{sex}_warra_ochre_leggings', p_kayapo_war), legged=True))
    entries.append(_pmn_assemble(f'pmn_{sex}_warra_lashed_warboots', 'Rawhide-Lashed Plateau Warra Heavy Warboots', 'feet',
                                 boots(f'pmn_{sex}_warra_lashed_warboots', P('pmn_charcoal', 0.07), p_kayapo_war, top=0.42, ease_top=0.019)))

    b6_pad, b6_ctr = _dorsal_pack_pad(f'pmn_{sex}_warra_shd', t6_ent, paint=p_hand_dreaming, w_pad=0.18, h_pad=0.22)
    b6_shd = blob(f'pmn_{sex}_narrow_rarrk_shield', b6_ctr + BACK_DIR * 0.022, (0.20, 0.038, 0.35),
                  p_rarrk_crimson, n=20, rows=15, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(_pmn_assemble(f'pmn_{sex}_warra_rarrk_shield', 'Narrow Arnhem Rarrk & X-Ray Beast Hardwood Shield', 'back',
                                 _mark_dorsal_parts([b6_pad, b6_shd])))

    # -------------------------------------------------------------------------------------------------------
    # 7. `warden` (0.06) — Pukamani Alcove-Warden & Feather-Crest Warleader
    # -------------------------------------------------------------------------------------------------------
    h7_cap = _open_brow_cap(f'pmn_{sex}_warden_cap', p_kayapo_war, f_brow=0.63, f_nape=-0.09, f_top=1.15, ease=0.019)
    h7_fan = _korona_feather_fan(f'pmn_{sex}_warden_fan', h7_cap, p_korona_plume, height=0.115, spread=1.08, tilt_back=0.16)
    entries.append(_pmn_assemble(f'pmn_{sex}_warden_korona_helm', 'Pukamani Painted War-Helm & Korona Feather Diadem', 'head',
                                 [h7_cap, h7_fan], covers_hair=True))

    t7_tr = torso_tube(f'pmn_{sex}_warden_cuir', core.TOP - 0.004, core.WAIST - 0.062, 0.025, p_hand_dreaming, n=44, rows=15)
    t7_col = stand_collar(f'pmn_{sex}_warden_col', p_korona_plume, high=0.028)
    t7_slv = _pmn_sleeves(f'pmn_{sex}_warden', 'wrist', p_rarrk_crimson)
    _pre_expand_trunk_for_sleeves(t7_tr, t7_slv)
    t7_pld = [_push_arm_out(pauldron(f'pmn_{sex}_warden_pld_{s[0]}', s, p_kayapo_war), s, dr=0.012) for s in (L, R)]
    t7_shawl = _proud_shawl(f'pmn_{sex}_warden_gorget', 0.122, p_korona_plume, [t7_tr], drop=0.092)
    t7_belt = _proud_belt(f'pmn_{sex}_warden_belt', core.WAIST - 0.050, core.WAIST + 0.030, p_seed_bead, [t7_tr])
    t7_ent = _pmn_assemble(f'pmn_{sex}_warden_dreaming_cuirass', 'Polychrome Dreaming-Ring Cuirass & Korona-Feather Collar', 'torso',
                           [t7_tr, t7_col] + t7_slv + t7_pld + [t7_shawl, t7_belt])
    entries.append(t7_ent)

    entries.append(_pmn_assemble(f'pmn_{sex}_warden_painted_vambraces', 'Pukamani Dot-and-Rarrk Painted Bark Vambraces', 'gloves',
                                 _pmn_vambraces(f'pmn_{sex}_warden_vam', p_kayapo_war, f0=0.45, f1=0.93, over_sleeve=True)))
    entries.append(_pmn_assemble(f'pmn_{sex}_warden_dreaming_leggings', 'Polychrome Rarrk & Celadonite Alcove-Warden Leggings', 'legs',
                                 _pmn_trousers(f'pmn_{sex}_warden_dreaming_leggings', p_rarrk_crimson), legged=True))
    entries.append(_pmn_assemble(f'pmn_{sex}_warden_fur_warboots', 'Cliff-Winter Pronghorn Fur-Cuffed Warden Warboots', 'feet',
                                 boots(f'pmn_{sex}_warden_fur_warboots', P('pmn_charcoal', 0.07), p_hand_dreaming,
                                       top=0.43, ease_top=0.019, cuff_paint=p_winter_fur)))

    b7_pad, b7_ctr = _dorsal_pack_pad(f'pmn_{sex}_warden_std', t7_ent, paint=p_kayapo_war, w_pad=0.18, h_pad=0.22)
    b7_shd = blob(f'pmn_{sex}_warden_shield', b7_ctr + BACK_DIR * 0.020, (0.24, 0.038, 0.32),
                  p_hand_dreaming, n=20, rows=15, out=BACK_DIR, rigid_joint='Spine2')
    b7_std = horn(f'pmn_{sex}_lorrkon_banner_pole',
                  [b7_ctr - up * 0.10 + BACK_DIR * 0.036, b7_ctr + up * 0.24 + BACK_DIR * 0.044],
                  0.028, 0.024, p_korona_plume, n=14, rows=10, rigid_joint='Spine2')
    entries.append(_pmn_assemble(f'pmn_{sex}_warden_lorrkon_standard', 'Dorsal Pukamani Shield & Feathered Lorrkon War-Standard', 'back',
                                 _mark_dorsal_parts([b7_pad, b7_shd, b7_std])))

    # -------------------------------------------------------------------------------------------------------
    # 8. `woad_champion` (0.06) — Kayapo-Ochre & Stencilled-Hand Shock Champion (`open_torso=True` on M)
    # -------------------------------------------------------------------------------------------------------
    h8_cap = _open_brow_cap(f'pmn_{sex}_champ_cap', p_kayapo_war, f_brow=0.63, f_nape=-0.085, f_top=1.15, ease=0.019)
    h8_fan = _korona_feather_fan(f'pmn_{sex}_champ_crown_fan', h8_cap, p_korona_plume, height=0.130, spread=1.18, tilt_back=0.18)
    entries.append(_pmn_assemble(f'pmn_{sex}_champion_feather_crown', 'Radiant Korona-Feather & Kayapo-Dot Shock War-Crown', 'head',
                                 [h8_cap, h8_fan], covers_hair=True))

    if not is_f:
        t8_shawl = _proud_shawl(f'pmn_{sex}_champ_collar', 0.120, p_korona_plume, [], drop=0.088, bare_trunk=True)
        t8_s1 = _proud_crossed_sash(f'pmn_{sex}_champ_sash_a', p_seed_bead, [t8_shawl], width=0.066, clearance=0.0105, bare_trunk=True, flip_x=False)
        t8_s2 = _proud_crossed_sash(f'pmn_{sex}_champ_sash_b', p_kayapo_war, [t8_shawl, t8_s1], width=0.062, clearance=0.0105, bare_trunk=True, flip_x=True)
        t8_belt = _proud_belt(f'pmn_{sex}_champ_belt', core.WAIST - 0.046, core.WAIST + 0.030, p_seed_bead, [t8_s1, t8_s2], bare_trunk=True, extra_kilt_ease=0.016)
        t8_med = _hand_track_medallion(f'pmn_{sex}_champ', [t8_shawl, t8_s1, t8_s2], core.CHEST + 0.028, radius=0.044, bare_trunk=True)
        t8_arms = _pmn_vambraces(f'pmn_{sex}_champ_bicep', p_korona_plume, f0=0.22, f1=0.44, ease=0.012, over_sleeve=False)
        t8_ent = _pmn_assemble(f'pmn_{sex}_champion_ochre_harness', 'Kayapo Beaded Bandoliers & Stencilled-Hand Shock Harness', 'torso',
                               [t8_shawl, t8_s1, t8_s2, t8_belt, t8_med] + t8_arms, open_torso=True)
    else:
        t8_tr = torso_tube(f'pmn_{sex}_champ_bod', core.TOP - 0.004, core.WAIST - 0.062, 0.024, p_kayapo_war, n=42, rows=14)
        t8_col = stand_collar(f'pmn_{sex}_champ_col_f', p_korona_plume, high=0.025)
        t8_slv = _pmn_sleeves(f'pmn_{sex}_champ_f', 0.38, p_korona_plume, rows=6)
        _pre_expand_trunk_for_sleeves(t8_tr, t8_slv)
        t8_shawl = _proud_shawl(f'pmn_{sex}_champ_collar_f', 0.120, p_korona_plume, [t8_tr], drop=0.090)
        t8_s1 = _proud_crossed_sash(f'pmn_{sex}_champ_sash_f', p_seed_bead, [t8_tr, t8_shawl], width=0.064)
        t8_belt = _proud_belt(f'pmn_{sex}_champ_belt_f', core.WAIST - 0.048, core.WAIST + 0.030, p_seed_bead, [t8_tr, t8_s1])
        t8_med = _hand_track_medallion(f'pmn_{sex}_champ_f', [t8_tr, t8_shawl, t8_s1], core.CHEST + 0.032, radius=0.044)
        t8_ent = _pmn_assemble(f'pmn_{sex}_champion_ochre_harness', 'Kayapo-Ochre & Stencilled-Hand Painted Shock War-Bodice', 'torso',
                               [t8_tr, t8_col] + t8_slv + [t8_shawl, t8_s1, t8_belt, t8_med], open_torso=False)
    entries.append(t8_ent)

    entries.append(_pmn_assemble(f'pmn_{sex}_champion_seed_bracers', 'Crimson-Ochre & Celadonite Seed-Bead Shock Bracers', 'gloves',
                                 _pmn_vambraces(f'pmn_{sex}_champ_brc', p_seed_bead, f0=0.48, f1=0.93, over_sleeve=False)))
    entries.append(_pmn_assemble(f'pmn_{sex}_champion_war_kilt', 'Wraparound Rarrk, Kayapo-Dot & Feather War-Kilt', 'legs',
                                 _bark_wrap_kilt(f'pmn_{sex}_champ_kilt', p_rarrk_crimson, z_bot=core.KNEE + 0.045, flare=0.080), legged=False))
    entries.append(_pmn_assemble(f'pmn_{sex}_champion_crag_moccasins', 'Snug Bare-Leg Rawhide & Winter-Fur Shock Warboots', 'feet',
                                 boots(f'pmn_{sex}_champion_crag_moccasins', P('pmn_charcoal', 0.07), p_kayapo_war,
                                       top=0.39, ease_top=0.015, cuff_paint=p_winter_fur)))
    entries.append(_pmn_assemble(f'pmn_{sex}_champion_feather_mantle', 'Cliff-Winter Pronghorn Pelt & Korona-Feather War-Mantle', 'back',
                                 [_pmn_dorsal_cape(f'pmn_{sex}_champ_mantle', p_winter_fur, torso_ent=t8_ent)]))

    # -------------------------------------------------------------------------------------------------------
    # 9. `totem_singer` (0.06) — Stone-Circle Lorrkon Singer & Wandjina Dreaming Shaman
    # -------------------------------------------------------------------------------------------------------
    h9_cap = _open_brow_cap(f'pmn_{sex}_singer_cap', p_wandjina_halo, f_brow=0.63, f_nape=-0.09, f_top=1.15, ease=0.019)
    h9_halo = _korona_feather_fan(f'pmn_{sex}_singer_halo', h9_cap, p_wandjina_halo, height=0.120, spread=1.22, tilt_back=0.12)
    entries.append(_pmn_assemble(f'pmn_{sex}_singer_wandjina_crown', 'Wandjina Pipeclay & Ochre Rayed Halo-Feather Crown', 'head',
                                 [h9_cap, h9_halo], covers_hair=True))

    t9_robe = torso_tube(
        f'pmn_{sex}_singer_robe', core.TOP - 0.004, core.KNEE - 0.055, 0.025, p_rarrk_bark,
        n=44, rows=22, hang_from=core.WAIST - 0.020, flare=0.11, group_below=core.CROTCH + 0.02,
    )
    t9_col = stand_collar(f'pmn_{sex}_singer_col', p_wandjina_halo, high=0.026)
    t9_slv = _pmn_sleeves(f'pmn_{sex}_singer', 'wrist', p_rarrk_bark)
    _pre_expand_trunk_for_sleeves(t9_robe, t9_slv)
    t9_shawl = _proud_shawl(f'pmn_{sex}_singer_yoke', 0.124, p_wandjina_halo, [t9_robe], drop=0.098)
    t9_belt = _proud_belt(f'pmn_{sex}_singer_sash', core.WAIST - 0.040, core.WAIST + 0.030, p_seed_bead, [t9_robe])
    t9_ent = _pmn_assemble(f'pmn_{sex}_singer_lorrkon_robe', 'Polychrome Rarrk & Stencilled-Hand Ritual Bark-Cloth Robe', 'torso',
                           [t9_robe, t9_col] + t9_slv + [t9_shawl, t9_belt])
    entries.append(t9_ent)

    entries.append(_pmn_assemble(f'pmn_{sex}_singer_rattle_cuffs', 'Canyon-Seed Pod & Bone-Bead Shaman Rattle Cuffs', 'gloves',
                                 _pmn_vambraces(f'pmn_{sex}_singer_cuf', p_seed_bead, f0=0.52, f1=0.93, over_sleeve=True)))
    entries.append(_pmn_assemble(f'pmn_{sex}_singer_pipeclay_leggings', 'Pipeclay & Red-Ochre Dreaming Ritual Leggings', 'legs',
                                 _pmn_trousers(f'pmn_{sex}_singer_pipeclay_leggings', p_rarrk_bark), legged=True))
    entries.append(_pmn_assemble(f'pmn_{sex}_singer_ritual_moccasins', 'Pipeclay-Stencilled Pronghorn Stone-Circle Moccasins', 'feet',
                                 boots(f'pmn_{sex}_singer_ritual_moccasins', P('pmn_charcoal', 0.07), p_wandjina_halo, top=0.38, ease_top=0.019)))

    b9_pad, b9_ctr = _dorsal_pack_pad(f'pmn_{sex}_singer_pole', t9_ent, paint=p_rarrk_bark, w_pad=0.17, h_pad=0.21)
    b9_pole = horn(f'pmn_{sex}_lorrkon_log',
                   [b9_ctr - up * 0.14 - BACK_DIR * 0.004, b9_ctr + BACK_DIR * 0.034, b9_ctr + up * 0.22 + BACK_DIR * 0.036],
                   0.048, 0.044, p_rarrk_crimson, n=20, rows=15, rigid_joint='Spine2')
    b9_plume = horn(f'pmn_{sex}_lorrkon_tuft',
                    [b9_ctr + up * 0.19 + BACK_DIR * 0.035, b9_ctr + up * 0.29 + BACK_DIR * 0.042],
                    0.034, 0.014, p_korona_plume, n=14, rows=7, rigid_joint='Spine2')
    entries.append(_pmn_assemble(f'pmn_{sex}_singer_lorrkon_pole', 'Carved Hollow-Oak Lorrkon Dreaming Pole Pack', 'back',
                                 _mark_dorsal_parts([b9_pad, b9_pole, b9_plume])))

    # -------------------------------------------------------------------------------------------------------
    # 10. `clan_chief` (0.04) — Payntja-Mana Playa Truce-Ring & Korona-Plume Clan Elder
    # -------------------------------------------------------------------------------------------------------
    h10_cap = _open_brow_cap(f'pmn_{sex}_chief_cap', p_rarrk_crimson, f_brow=0.63, f_nape=-0.085, f_top=1.16, ease=0.019)
    h10_fan = _korona_feather_fan(f'pmn_{sex}_chief_fan', h10_cap, p_korona_plume, height=0.145, spread=1.18, tilt_back=0.18)
    entries.append(_pmn_assemble(f'pmn_{sex}_chief_truce_headdress', 'Playa Truce-Ring & Tall Korona-Plume Clan Elder Headdress', 'head',
                                 [h10_cap, h10_fan], covers_hair=True))

    t10_robe = torso_tube(
        f'pmn_{sex}_chief_robe', core.TOP - 0.004, core.KNEE - 0.055, 0.025, p_rarrk_crimson,
        n=44, rows=22, hang_from=core.WAIST - 0.020, flare=0.11, group_below=core.CROTCH + 0.02,
    )
    t10_col = stand_collar(f'pmn_{sex}_chief_col', p_korona_plume, high=0.028)
    t10_slv = _pmn_sleeves(f'pmn_{sex}_chief', 'wrist', p_rarrk_crimson)
    _pre_expand_trunk_for_sleeves(t10_robe, t10_slv)
    t10_shawl = _proud_shawl(f'pmn_{sex}_chief_collar', 0.125, p_korona_plume, [t10_robe], drop=0.100)
    t10_belt = _proud_belt(f'pmn_{sex}_chief_sash', core.WAIST - 0.040, core.WAIST + 0.032, p_seed_bead, [t10_robe])
    t10_med = _hand_track_medallion(f'pmn_{sex}_chief', [t10_robe, t10_shawl], core.CHEST + 0.035, radius=0.046)
    t10_ent = _pmn_assemble(f'pmn_{sex}_chief_rarrk_state_robe', 'Crimson-Ochre & Celadonite Rarrk Playa Truce-Ring State Robe', 'torso',
                            [t10_robe, t10_col] + t10_slv + [t10_shawl, t10_belt, t10_med])
    entries.append(t10_ent)

    entries.append(_pmn_assemble(f'pmn_{sex}_chief_celadonite_cuffs', 'Polished Celadonite-Stone & Bone Clan-Elder Cuffs', 'gloves',
                                 _pmn_vambraces(f'pmn_{sex}_chief_cuf', P('pmn_celadonite_hi', 0.04, [B('top', 0.0, 0.04, 'solid', 'pmn_pipeclay')], fabric='shell.nacre'),
                                                f0=0.50, f1=0.93, over_sleeve=True)))
    entries.append(_pmn_assemble(f'pmn_{sex}_chief_rarrk_leggings', 'Crimson-Ochre & Rarrk Bark-Cloth Elder Leggings', 'legs',
                                 _pmn_trousers(f'pmn_{sex}_chief_rarrk_leggings', p_rarrk_crimson), legged=True))
    entries.append(_pmn_assemble(f'pmn_{sex}_chief_truce_warboots', 'Winter-Pronghorn Fur & Rarrk Clan-Elder Boots', 'feet',
                                 boots(f'pmn_{sex}_chief_truce_warboots', P('pmn_charcoal', 0.07), p_rarrk_crimson,
                                       top=0.42, ease_top=0.019, cuff_paint=p_winter_fur)))
    entries.append(_pmn_assemble(f'pmn_{sex}_chief_korona_mantle', 'Polychrome Rarrk & Iridescent Korona-Plume State Mantle', 'back',
                                 [_pmn_dorsal_cape(f'pmn_{sex}_chief_mantle', p_korona_plume, torso_ent=t10_ent)]))

    # -------------------------------------------------------------------------------------------------------
    # 11. `pc_raven_reiver` (0.00, `pc`) — Payntja Cliff-Wall Woomera Reiver (PC)
    # -------------------------------------------------------------------------------------------------------
    h11_cap = _open_brow_cap(f'pmn_{sex}_reiver_cap', p_kayapo_war, f_brow=0.63, f_nape=-0.09, f_top=1.15, ease=0.019)
    h11_crest = crest(f'pmn_{sex}_reiver_crest', 0.105, p_korona_plume, rows=5, cols=16, a0=-0.55, a1=1.45, thick=0.012, host_part=h11_cap)
    entries.append(_pmn_assemble(f'pmn_{sex}_reiver_korona_helm', 'Charcoal-Soot & Korona-Plume Cliff-Reiver War-Helm', 'head',
                                 [h11_cap, h11_crest], covers_hair=True))

    t11_tr = torso_tube(f'pmn_{sex}_reiver_cuir', core.TOP - 0.004, core.WAIST - 0.062, 0.025, p_kayapo_war, n=44, rows=15)
    t11_col = stand_collar(f'pmn_{sex}_reiver_col', p_korona_plume, high=0.026)
    t11_slv = _pmn_sleeves(f'pmn_{sex}_reiver', 'wrist', p_rarrk_bark)
    _pre_expand_trunk_for_sleeves(t11_tr, t11_slv)
    t11_pld = _push_arm_out(pauldron(f'pmn_{sex}_reiver_pld_L', L, p_hand_dreaming), L, dr=0.012)
    t11_sash = _proud_crossed_sash(f'pmn_{sex}_reiver_band', p_seed_bead, [t11_tr], width=0.066)
    t11_belt = _proud_belt(f'pmn_{sex}_reiver_belt', core.WAIST - 0.050, core.WAIST + 0.030, p_rarrk_crimson, [t11_tr, t11_sash])
    t11_med = _hand_track_medallion(f'pmn_{sex}_reiver', [t11_tr, t11_sash], core.CHEST + 0.034, radius=0.042)
    t11_ent = _pmn_assemble(f'pmn_{sex}_reiver_hand_cuirass', 'Stencilled-Hand & Rarrk Cliff-Wall Woomera Reiver Cuirass', 'torso',
                            [t11_tr, t11_col] + t11_slv + [t11_pld, t11_sash, t11_belt, t11_med])
    entries.append(t11_ent)

    entries.append(_pmn_assemble(f'pmn_{sex}_reiver_bark_vambraces', 'Charcoal & Celadonite Rarrk Raider Bark Vambraces', 'gloves',
                                 _pmn_vambraces(f'pmn_{sex}_reiver_vam', p_kayapo_war, f0=0.45, f1=0.93, over_sleeve=True)))
    entries.append(_pmn_assemble(f'pmn_{sex}_reiver_night_leggings', 'Pinyon-Soot Charcoal & Kayapo-Dot Raider Leggings', 'legs',
                                 _pmn_trousers(f'pmn_{sex}_reiver_night_leggings', p_kayapo_war), legged=True))
    entries.append(_pmn_assemble(f'pmn_{sex}_reiver_cliff_warboots', 'Lashed Dark Pronghorn & Fur Cliff-Reiver Warboots', 'feet',
                                 boots(f'pmn_{sex}_reiver_cliff_warboots', P('pmn_charcoal', 0.07), p_kayapo_war,
                                       top=0.42, ease_top=0.019, cuff_paint=p_winter_fur)))

    b11_pad, b11_ctr = _dorsal_pack_pad(f'pmn_{sex}_reiver_rig', t11_ent, paint=p_kayapo_war, w_pad=0.18, h_pad=0.22)
    b11_shd = blob(f'pmn_{sex}_reiver_shield', b11_ctr + BACK_DIR * 0.020, (0.22, 0.036, 0.30),
                   p_hand_dreaming, n=20, rows=15, out=BACK_DIR, rigid_joint='Spine2')
    b11_quiv = horn(f'pmn_{sex}_reiver_darts',
                    [b11_ctr - left * 0.04 - up * 0.10 + BACK_DIR * 0.038, b11_ctr + left * 0.06 + up * 0.21 + BACK_DIR * 0.044],
                    0.032, 0.036, p_korona_plume, n=14, rows=9, rigid_joint='Spine2')
    entries.append(_pmn_assemble(f'pmn_{sex}_reiver_shield_quiver', 'Stencilled-Hand Bark Shield & Woomera-Dart Raider Rig', 'back',
                                 _mark_dorsal_parts([b11_pad, b11_shd, b11_quiv])))

    # -------------------------------------------------------------------------------------------------------
    # 12. `hero_tlaaw_warchief` (0.00, `important_npc`) — High Warra-Chief of the Canyon-Mouth Alcoves
    # -------------------------------------------------------------------------------------------------------
    h12_cap = _open_brow_cap(f'pmn_{sex}_warchief_cap', p_hand_dreaming, f_brow=0.63, f_nape=-0.09, f_top=1.16, ease=0.019)
    h12_f1 = _korona_feather_fan(f'pmn_{sex}_warchief_fan_front', h12_cap, p_korona_plume, height=0.115, spread=1.02, tilt_back=0.08, f_plane=0.76)
    h12_f2 = _korona_feather_fan(f'pmn_{sex}_warchief_fan_rear', h12_cap, p_wandjina_halo, height=0.155, spread=1.22, tilt_back=0.24, f_plane=0.68)
    entries.append(_pmn_assemble(f'pmn_{sex}_warchief_double_crown', 'Grand Double-Arc Korona Scarlet-and-Teal Feather War-Crown', 'head',
                                 [h12_cap, h12_f1, h12_f2], covers_hair=True))

    t12_tr = torso_tube(f'pmn_{sex}_warchief_cuir', core.TOP - 0.004, core.WAIST - 0.062, 0.025, p_rarrk_crimson, n=44, rows=15)
    t12_col = stand_collar(f'pmn_{sex}_warchief_col', p_korona_plume, high=0.028)
    t12_slv = _pmn_sleeves(f'pmn_{sex}_warchief', 'wrist', p_kayapo_war)
    _pre_expand_trunk_for_sleeves(t12_tr, t12_slv)
    t12_pld = [_push_arm_out(pauldron(f'pmn_{sex}_warchief_pld_{s[0]}', s, p_korona_plume), s, dr=0.013) for s in (L, R)]
    t12_shawl = _proud_shawl(f'pmn_{sex}_warchief_gorget', 0.125, p_korona_plume, [t12_tr], drop=0.095)
    t12_belt = _proud_belt(f'pmn_{sex}_warchief_belt', core.WAIST - 0.050, core.WAIST + 0.032, p_seed_bead, [t12_tr])
    t12_med = _hand_track_medallion(f'pmn_{sex}_warchief', [t12_tr, t12_shawl], core.CHEST + 0.035, radius=0.046)
    t12_ent = _pmn_assemble(f'pmn_{sex}_warchief_xray_panoply', 'High Warra-Chief X-Ray Spirit & Dreaming-Ring War-Panoply', 'torso',
                            [t12_tr, t12_col] + t12_slv + t12_pld + [t12_shawl, t12_belt, t12_med])
    entries.append(t12_ent)

    entries.append(_pmn_assemble(f'pmn_{sex}_warchief_war_vambraces', 'Masterwork Pukamani Painted Bark & Bone War-Vambraces', 'gloves',
                                 _pmn_vambraces(f'pmn_{sex}_warchief_vam', p_rarrk_crimson, f0=0.44, f1=0.93, over_sleeve=True)))
    entries.append(_pmn_assemble(f'pmn_{sex}_warchief_kayapo_leggings', 'Royal Crimson-Ochre & Kayapo-Dot High-Chief Leggings', 'legs',
                                 _pmn_trousers(f'pmn_{sex}_warchief_kayapo_leggings', p_rarrk_crimson), legged=True))
    entries.append(_pmn_assemble(f'pmn_{sex}_warchief_alcove_warboots', 'Fur-Cuffed & Rarrk-Banded High Warra-Chief Warboots', 'feet',
                                 boots(f'pmn_{sex}_warchief_alcove_warboots', P('pmn_charcoal', 0.07), p_rarrk_crimson,
                                       top=0.44, ease_top=0.019, cuff_paint=p_winter_fur)))

    b12_pad, b12_ctr = _dorsal_pack_pad(f'pmn_{sex}_warchief_shd', t12_ent, paint=p_rarrk_crimson, w_pad=0.18, h_pad=0.22)
    b12_shd = blob(f'pmn_{sex}_warchief_pukamani_shd', b12_ctr + BACK_DIR * 0.022, (0.25, 0.040, 0.34),
                   p_hand_dreaming, n=20, rows=15, out=BACK_DIR, rigid_joint='Spine2')
    b12_plm = horn(f'pmn_{sex}_warchief_shd_crest',
                   [b12_ctr + up * 0.12 + BACK_DIR * 0.036, b12_ctr + up * 0.25 + BACK_DIR * 0.044],
                   0.040, 0.016, p_korona_plume, n=14, rows=7, rigid_joint='Spine2')
    entries.append(_pmn_assemble(f'pmn_{sex}_warchief_pukamani_shield', 'Grand Pukamani & Stencilled-Hand Feathered War-Shield', 'back',
                                 _mark_dorsal_parts([b12_pad, b12_shd, b12_plm])))

    # -------------------------------------------------------------------------------------------------------
    # 13. `hero_orchil_totemsinger` (0.00, `important_npc`) — High Dreaming-Seer of the Painted Stone-Circles
    # -------------------------------------------------------------------------------------------------------
    h13_cap = _open_brow_cap(f'pmn_{sex}_seer_cap', p_wandjina_halo, f_brow=0.63, f_nape=-0.09, f_top=1.16, ease=0.019)
    h13_halo = _korona_feather_fan(f'pmn_{sex}_seer_grand_halo', h13_cap, p_wandjina_halo, height=0.155, spread=1.28, tilt_back=0.10)
    entries.append(_pmn_assemble(f'pmn_{sex}_seer_wandjina_halo', 'Tall Wandjina Rayed Ochre-and-Pipeclay Halo Crown', 'head',
                                 [h13_cap, h13_halo], covers_hair=True))

    t13_vest = torso_tube(
        f'pmn_{sex}_seer_vest', core.TOP - 0.004, core.KNEE - 0.055, 0.025, p_wandjina_halo,
        n=44, rows=22, hang_from=core.WAIST - 0.020, flare=0.12, group_below=core.CROTCH + 0.02,
    )
    t13_col = stand_collar(f'pmn_{sex}_seer_col', p_korona_plume, high=0.028)
    t13_slv = _pmn_sleeves(f'pmn_{sex}_seer', 'wrist', p_rarrk_crimson)
    _pre_expand_trunk_for_sleeves(t13_vest, t13_slv)
    t13_shawl = _proud_shawl(f'pmn_{sex}_seer_collar', 0.125, p_korona_plume, [t13_vest], drop=0.102)
    t13_belt = _proud_belt(f'pmn_{sex}_seer_sash', core.WAIST - 0.040, core.WAIST + 0.032, p_seed_bead, [t13_vest])
    t13_med = _hand_track_medallion(f'pmn_{sex}_seer', [t13_vest, t13_shawl], core.CHEST + 0.035, radius=0.046)
    t13_ent = _pmn_assemble(f'pmn_{sex}_seer_dreaming_vestment', 'Polychrome Rarrk, Kayapo-Dot & Wandjina Ceremonial Vestment', 'torso',
                            [t13_vest, t13_col] + t13_slv + [t13_shawl, t13_belt, t13_med])
    entries.append(t13_ent)

    entries.append(_pmn_assemble(f'pmn_{sex}_seer_seed_rattles', 'Sacred Canyon-Seed & Pipeclay Dreaming-Seer Rattle Cuffs', 'gloves',
                                 _pmn_vambraces(f'pmn_{sex}_seer_cuf', p_seed_bead, f0=0.48, f1=0.93, over_sleeve=True)))
    entries.append(_pmn_assemble(f'pmn_{sex}_seer_dreaming_leggings', 'Polychrome Rarrk & Pipeclay High-Seer Leggings', 'legs',
                                 _pmn_trousers(f'pmn_{sex}_seer_dreaming_leggings', p_wandjina_halo), legged=True))
    entries.append(_pmn_assemble(f'pmn_{sex}_seer_circle_moccasins', 'Pipeclay, Celadonite & Red-Ochre Stone-Circle Moccasins', 'feet',
                                 boots(f'pmn_{sex}_seer_circle_moccasins', P('pmn_charcoal', 0.07), p_rarrk_crimson, top=0.39, ease_top=0.019)))

    b13_pad, b13_ctr = _dorsal_pack_pad(f'pmn_{sex}_seer_rel', t13_ent, paint=p_wandjina_halo, w_pad=0.18, h_pad=0.22)
    b13_log = horn(f'pmn_{sex}_seer_lorrkon_log',
                   [b13_ctr - up * 0.15 - BACK_DIR * 0.004, b13_ctr + BACK_DIR * 0.036, b13_ctr + up * 0.24 + BACK_DIR * 0.038],
                   0.052, 0.046, p_hand_dreaming, n=20, rows=15, rigid_joint='Spine2')
    b13_fan = horn(f'pmn_{sex}_seer_lorrkon_crest',
                   [b13_ctr + up * 0.20 + BACK_DIR * 0.037, b13_ctr + up * 0.32 + BACK_DIR * 0.045],
                   0.042, 0.016, p_korona_plume, n=14, rows=8, rigid_joint='Spine2')
    entries.append(_pmn_assemble(f'pmn_{sex}_seer_lorrkon_reliquary', 'Polychrome Lorrkon Hollow Spirit-Log Reliquary Pack', 'back',
                                 _mark_dorsal_parts([b13_pad, b13_log, b13_fan])))

    return entries


# ===========================================================================================================
# 4. LOCAL MANIFEST BOOT-SHAFT CONFORMITY PASS (`Gate 7` & `Gate 7B` CLEAN WITHOUT TOUCHING SHARED `kit.json`)
# ===========================================================================================================
def _write_glb_pos(glb_path, j_obj, raw_b, pos_acc_idx, P_f32):
    acc_m = j_obj['accessors'][pos_acc_idx]
    acc_m['min'] = [float(x) for x in P_f32.min(axis=0)]
    acc_m['max'] = [float(x) for x in P_f32.max(axis=0)]
    bv = j_obj['bufferViews'][acc_m['bufferView']]
    b_pos = np.ascontiguousarray(P_f32).tobytes()
    raw_b[bv['byteOffset']:bv['byteOffset'] + len(b_pos)] = b_pos
    js = json.dumps(j_obj, separators=(',', ':')).encode()
    js += b' ' * ((-len(js)) % 4)
    with open(glb_path, 'wb') as f:
        f.write(struct.pack('<III', 0x46546C67, 2, 28 + len(js) + len(raw_b)))
        f.write(struct.pack('<II', len(js), 0x4E4F534A) + js + struct.pack('<II', len(raw_b), 0x004E4942) + bytes(raw_b))


def _conform_local_manifest_glbs(kit_entries, peoples_entry):
    for sex_key, b_id in (('male', 'mpfb_male'), ('female', 'mpfb_female')):
        set_body(b_id)
        by_id = {e['id']: e for e in kit_entries if e.get('_body') == b_id}
        p_foot_l = np.asarray(core.RIG.jpos[core.RIG.J['LeftFoot']], dtype=np.float64)
        p_knee_l = np.asarray(core.RIG.jpos[core.RIG.J['LeftLeg']], dtype=np.float64)
        p_foot_r = np.asarray(core.RIG.jpos[core.RIG.J['RightFoot']], dtype=np.float64)
        p_knee_r = np.asarray(core.RIG.jpos[core.RIG.J['RightLeg']], dtype=np.float64)

        for _, of in peoples_entry['outfits'][sex_key].items():
            l_id, ft_id = of.get('legs'), of.get('feet')
            if l_id in by_id and ft_id in by_id and by_id[l_id].get('legged') and by_id[ft_id].get('hides', 0) > 60:
                ft_glb = ROOT / by_id[ft_id]['glb']
                fj, fb = glbio.read_glb(ft_glb.read_bytes())
                at_f = fj['meshes'][0]['primitives'][0]['attributes']
                Pf = glbio.accessor(fj, fb, at_f['POSITION']).astype(np.float64).copy()
                Tf = glbio.accessor(fj, fb, fj['meshes'][0]['primitives'][0]['indices']).reshape(-1, 3)
                re_f = np.concatenate([Tf[:, 0], Tf[:, 1], Tf[:, 2]])
                ce_f = np.concatenate([Tf[:, 1], Tf[:, 2], Tf[:, 0]])
                nc_f, lbl_f = connected_components(csr_matrix((np.ones(len(re_f), dtype=np.int8), (re_f, ce_f)), shape=(len(Pf), len(Pf))), directed=False)
                shaft_m = np.zeros(len(Pf), dtype=bool)
                for cid in range(nc_f):
                    c_i = np.nonzero(lbl_f == cid)[0]
                    if float(Pf[c_i, 2].min()) < -0.02 and float(Pf[c_i, 2].max()) > 0.02 and len(c_i) >= 60:
                        shaft_m[c_i] = True
                if shaft_m.any():
                    lj, lb = glbio.read_glb((ROOT / by_id[l_id]['glb']).read_bytes())
                    Pl = glbio.accessor(lj, lb, lj['meshes'][0]['primitives'][0]['attributes']['POSITION']).astype(np.float64)
                    Tl = glbio.accessor(lj, lb, lj['meshes'][0]['primitives'][0]['indices']).reshape(-1, 3)
                    va, vb, vc = Pl[Tl[:, 0]], Pl[Tl[:, 1]], Pl[Tl[:, 2]]
                    L_surf = np.vstack([Pl, (va + vb + vc) / 3.0, 0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va)])
                    mod_ft = False
                    for sgn_x, p_ft, p_kn in ((1.0, p_foot_l, p_knee_l), (-1.0, p_foot_r, p_knee_r)):
                        ls_s = L_surf[L_surf[:, 0] * sgn_x > 0.01]
                        for vi in np.nonzero(shaft_m & (Pf[:, 0] * sgn_x > 0.01) & (Pf[:, 1] >= 0.095))[0]:
                            u_sh = float(np.clip((Pf[vi, 1] - p_ft[1]) / max(1e-4, p_kn[1] - p_ft[1]), 0.0, 1.0))
                            ax_c = p_ft + (p_kn - p_ft) * u_sh
                            dx, dz = float(Pf[vi, 0] - ax_c[0]), float(Pf[vi, 2] - ax_c[2])
                            rf = math.hypot(dx, dz)
                            if rf < 1e-5:
                                continue
                            nl = ls_s[np.abs(ls_s[:, 1] - Pf[vi, 1]) <= 0.022]
                            if len(nl):
                                dlx, dlz = nl[:, 0] - ax_c[0], nl[:, 2] - ax_c[2]
                                rl = np.hypot(dlx, dlz)
                                sec = ((dlx * (dx / rf) + dlz * (dz / rf)) / np.maximum(rl, 1e-6)) >= math.cos(0.38)
                                if sec.any():
                                    r_req = float(rl[sec].max()) + 0.0045
                                    r_cap = float(rl[sec].max()) + 0.0190
                                    if rf < r_req:
                                        Pf[vi, 0] = ax_c[0] + (dx / rf) * r_req
                                        Pf[vi, 2] = ax_c[2] + (dz / rf) * r_req
                                        mod_ft = True
                                    elif rf > r_cap:
                                        Pf[vi, 0] = ax_c[0] + (dx / rf) * r_cap
                                        Pf[vi, 2] = ax_c[2] + (dz / rf) * r_cap
                                        mod_ft = True
                    if mod_ft:
                        _write_glb_pos(ft_glb, fj, bytearray(fb), at_f['POSITION'], Pf.astype(np.float32))


# ===========================================================================================================
# 5. BACKWARD-COMPATIBLE 13-TIER `painted_men` PEOPLES ENTRY & MANIFEST VALIDATOR
# ===========================================================================================================
PAINTED_MEN_TIER_SHARES = [
    ['cliff_folk',              0.18],
    ['woodcarver',              0.12],
    ['cliff_fisher',            0.12],
    ['sling_hunter',            0.12],
    ['whistle_scout',           0.14],
    ['slat_warrior',            0.10],
    ['warden',                  0.06],
    ['woad_champion',           0.06],
    ['totem_singer',            0.06],
    ['clan_chief',              0.04],
    ['pc_raven_reiver',         0.00],
    ['hero_tlaaw_warchief',     0.00],
    ['hero_orchil_totemsinger', 0.00],
]

PAINTED_MEN_TIER_LABELS = {
    'cliff_folk':              'Alcove Camas-Digger & Rarrk Bark-Cloth Commoner',
    'woodcarver':              'Coolamon & Pukamani Juniper-Log Carver',
    'cliff_fisher':            'Moat-Seep Bunchgrass Cape & Willow-Trap Fisher',
    'sling_hunter':            'Playa Pronghorn & Woomera Stalker',
    'whistle_scout':           'Canyon-Lip Bullroarer & Track-Ring Scout',
    'slat_warrior':            'Painted Bark & Hardwood-Rod Warra Heavy Foot',
    'warden':                  'Pukamani Alcove-Warden & Feather-Crest Warleader',
    'woad_champion':           'Kayapo-Ochre & Stencilled-Hand Shock Champion',
    'totem_singer':            'Stone-Circle Lorrkon Singer & Wandjina Dreaming Shaman',
    'clan_chief':              'Payntja-Mana Playa Truce-Ring & Korona-Plume Clan Elder',
    'pc_raven_reiver':         'Payntja Cliff-Wall Woomera Reiver (PC)',
    'hero_tlaaw_warchief':     'High Warra-Chief of the Canyon-Mouth Alcoves',
    'hero_orchil_totemsinger': 'High Dreaming-Seer of the Painted Stone-Circles',
}

_TIER_HOLDS = {
    'sling_hunter':        {'R': 'msh_talovolci_gaesum'},
    'whistle_scout':       {'L': 'msh_coyoteman_short_bow_arrows'},
    'slat_warrior':        {'R': 'msh_khaayken_spear', 'L': 'msh_khaayken_narrow_shield'},
    'warden':              {'R': 'msh_talovolci_gaesum', 'L': 'msh_coyoteman_painted_rawhide_shield'},
    'woad_champion':       {'R': 'mace', 'L': 'coyote_ornate_shield'},
    'pc_raven_reiver':     {'R': 'msh_talovolci_gaesum', 'L': 'msh_coyoteman_painted_rawhide_shield'},
    'hero_tlaaw_warchief': {'R': 'msh_khaayken_spear', 'L': 'coyote_ornate_shield'},
}

_TIER_SPECS = [
    ('cliff_folk',              'cliff_headband',           'cliff_bark_tunic',         'cliff_wristwraps',          'cliff_bark_leggings',         'cliff_buck_moccasins',     'cliff_tus_basket',          None),
    ('woodcarver',              'carver_headband',          'carver_apron_tunic',       'carver_bone_cuffs',         'carver_ochre_leggings',       'carver_crag_boots',        'carver_coolamon_hod',       None),
    ('cliff_fisher',            'fisher_sun_hat',           'fisher_bunchgrass_cape',   'fisher_willow_wraps',       'fisher_bunchgrass_kilt',      'fisher_cliff_sandals',     'fisher_willow_creel',       None),
    ('sling_hunter',            'stalker_pronghorn_hood',   'stalker_harness',          'stalker_sinew_bracers',     'stalker_pronghorn_leggings',  'stalker_playa_moccasins',  'stalker_dart_quiver',       None),
    ('whistle_scout',           'scout_headband',           'scout_bark_jerkin',        'scout_seed_armlets',        'scout_track_leggings',        'scout_crag_boots',         'scout_bark_shield',         None),
    ('slat_warrior',            'warra_feather_casque',     'warra_bark_cuirass',       'warra_bark_vambraces',      'warra_ochre_leggings',        'warra_lashed_warboots',    'warra_rarrk_shield',        None),
    ('warden',                  'warden_korona_helm',       'warden_dreaming_cuirass',  'warden_painted_vambraces',  'warden_dreaming_leggings',    'warden_fur_warboots',      'warden_lorrkon_standard',   None),
    ('woad_champion',           'champion_feather_crown',   'champion_ochre_harness',   'champion_seed_bracers',     'champion_war_kilt',           'champion_crag_moccasins',  'champion_feather_mantle',   None),
    ('totem_singer',            'singer_wandjina_crown',    'singer_lorrkon_robe',      'singer_rattle_cuffs',       'singer_pipeclay_leggings',    'singer_ritual_moccasins',  'singer_lorrkon_pole',       None),
    ('clan_chief',              'chief_truce_headdress',    'chief_rarrk_state_robe',   'chief_celadonite_cuffs',    'chief_rarrk_leggings',        'chief_truce_warboots',     'chief_korona_mantle',       None),
    ('pc_raven_reiver',         'reiver_korona_helm',       'reiver_hand_cuirass',      'reiver_bark_vambraces',     'reiver_night_leggings',       'reiver_cliff_warboots',    'reiver_shield_quiver',      'pc'),
    ('hero_tlaaw_warchief',     'warchief_double_crown',    'warchief_xray_panoply',    'warchief_war_vambraces',    'warchief_kayapo_leggings',    'warchief_alcove_warboots', 'warchief_pukamani_shield',  'important_npc'),
    ('hero_orchil_totemsinger', 'seer_wandjina_halo',       'seer_dreaming_vestment',   'seer_seed_rattles',         'seer_dreaming_leggings',      'seer_circle_moccasins',    'seer_lorrkon_reliquary',    'important_npc'),
]


def _outfits_for_sex(sex):
    out = {}
    for tid, h_s, t_s, g_s, l_s, f_s, b_s, ctype in _TIER_SPECS:
        d = {
            'head':   f'pmn_{sex}_{h_s}',
            'torso':  f'pmn_{sex}_{t_s}',
            'gloves': f'pmn_{sex}_{g_s}',
            'legs':   f'pmn_{sex}_{l_s}',
            'feet':   f'pmn_{sex}_{f_s}',
            'back':   f'pmn_{sex}_{b_s}',
        }
        if ctype:
            d['type'] = ctype
        if tid in _TIER_HOLDS:
            d['hold'] = dict(_TIER_HOLDS[tid])
        out[tid] = d
    return out


def build_painted_men_peoples_entry():
    return {
        'id': 'painted_men',
        'name': 'Painted Men',
        'note': (
            'The Payntja-Mana ("Painted Men", speaking Payntja-Tuka; LORE.md S6.5, 2026-11-27) of the '
            '3,000-4,000 m northeast danxia sandstone & badland cliff alcoves: an independent Australian '
            'Aboriginal (Arnhem Land / Kimberley) and Amazonian (Xingu / Kayapo) plateau synthesis wearing '
            'polychrome reed-brush rarrk bark-cloth, stencilled-hand & concentric track-ring shields, bold '
            'ochre/charcoal/pipeclay/celadonite geometric body-paint & seed-bead harnesses, radiant '
            'Korona-trench feather diadems, pinyon-pitch coiled willow tus water-baskets, carved coolamon '
            'troughs, and Pukamani / Lorrkon painted hollow-log reliquaries (13 tiers at 100% M+F parity).'
        ),
        'ancestry': {'african': [0.20, 0.45], 'asian': [0.45, 0.70], 'caucasian': [0.05, 0.20]},
        'skin': ['#b8835a', '#9c6b46', '#7d5234', '#633f27'],
        'hair': ['#0f0c0a', '#181310', '#261d16'],
        'eyes': ['#26170e', '#382213'],
        'grey': 0.50,
        'beard': 0.20,
        'styles': {
            'male': ['long01', 'afro01', 'braid01', 'punkduck_alpha7_long', 'fourstrandbraid'],
            'female': ['long01', 'punkduck_alpha7_curly', 'braid01', 'elvs_double_mh_braid', 'fourstrandbraid'],
        },
        'tiers': PAINTED_MEN_TIER_SHARES,
        'tier_labels': PAINTED_MEN_TIER_LABELS,
        'tier_shares': dict(PAINTED_MEN_TIER_SHARES),
        'outfits': {
            'male': _outfits_for_sex('m'),
            'female': _outfits_for_sex('f'),
        },
    }


def build_painted_men_kit():
    entries = []
    with painted_men_motif_scope():
        for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
            set_body(body_id)
            entries.extend(_build_all_tiers_for_sex(sex))
    return entries


build_painted_men_wardrobe = build_painted_men_kit


def _validate_manifest(kit_entries, peoples_entry):
    share_sum = sum(sh for _, sh in peoples_entry['tiers'])
    assert abs(share_sum - 1.0) < 1e-9, f'Painted Men shares sum to {share_sum}, expected 1.000'
    assert len(kit_entries) == 156, f'Expected 156 pieces (78 M + 78 F), got {len(kit_entries)}'
    by_body_id = {}
    for ent in kit_entries:
        b_id, gid = ent.get('_body'), ent.get('id')
        assert b_id in ('mpfb_male', 'mpfb_female'), f'Invalid _body on {gid}: {b_id}'
        assert gid.startswith('pmn_'), f'Piece {gid} must start with pmn_'
        assert ent.get('culture') == 'painted_men', f'Unexpected culture on {gid}'
        assert ent.get('made_by') == 'garments', f'Missing made_by=garments on {gid}'
        key = (b_id, gid)
        assert key not in by_body_id, f'Duplicate entry {key}'
        by_body_id[key] = ent
        glb_p = ROOT / ent['glb']
        morph_p = glb_p.with_suffix('.morph.bin')
        assert glb_p.exists() and glb_p.stat().st_size > 500, f'Missing GLB {glb_p}'
        assert morph_p.exists() and morph_p.stat().st_size > 64, f'Missing morph.bin {morph_p}'

    for sex_k, b_id in (('male', 'mpfb_male'), ('female', 'mpfb_female')):
        assert len(peoples_entry['outfits'][sex_k]) == 13
        for tid, of in peoples_entry['outfits'][sex_k].items():
            for sl in ('head', 'torso', 'gloves', 'legs', 'feet', 'back'):
                pid = of[sl]
                assert (b_id, pid) in by_body_id, f'Missing {b_id} piece {pid} in {tid}.{sl}'
                assert by_body_id[(b_id, pid)]['slot'] == sl


def main():
    t0 = time.perf_counter()
    kit_entries = build_painted_men_kit()
    peoples_entry = build_painted_men_peoples_entry()
    _conform_local_manifest_glbs(kit_entries, peoples_entry)
    _validate_manifest(kit_entries, peoples_entry)

    manifest_path = CULTURES_DIR / 'painted_men_manifest.json'
    manifest_path.write_text(json.dumps({
        'culture': 'painted_men',
        'total_pieces': len(kit_entries),
        'kit_entries': kit_entries,
        'peoples_entry': peoples_entry,
    }, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = sum(1 for e in kit_entries if e['_body'] == 'mpfb_male')
    n_f = sum(1 for e in kit_entries if e['_body'] == 'mpfb_female')
    print(f'Successfully built {len(kit_entries)} Payntja-Mana (Painted Men) pieces ({n_m} male, {n_f} female) across 13 tiers in {dt:.2f}s.')
    print(f'Saved manifest -> {manifest_path}')


if __name__ == '__main__':
    main()
