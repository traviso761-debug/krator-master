"""Iziz Regional Subject Kits (`izani` Marches: Porta Marr, Talia, Pylon, Shell, Dilihan).

Builds ALL 22 Regional Subject tiers across BOTH `mpfb_male` (`*_m_*`) and `mpfb_female` (`*_f_*`)
bodies (44 complete M+F outfits = 264 pieces across `head`, `torso`, `gloves`, `legs`, `feet`, `back`):

Region 2 — `marr` (Porta Marr — Nautical & swashbuckling Roman-maritime):
 1. `marr_dockhand`        — De Xedaz Canal Rigger
 2. `marr_gardonz_factor`  — Qartar de Gardonz Prize-Broker
 3. `marr_navigator`       — Navigadarz Chart-Master
 4. `marr_classiarius`     — Porta Marr Harbor Guard
 5. `marr_corsair`         — MC-10 / PF-01 Hooked-Sun Privateer

Region 3 — `talia` (Talia — Blued-steel & gold damascened highland Roman-Byzantine):
 6. `tal_scholar`          — University of Talia Jurist
 7. `tal_toll_baron`       — Highland Pass Toll-Magnate
 8. `tal_pass_guard`       — Talia Damascened Pass-Gate Guard
 9. `tal_highland_auxilia` — Girder / Daridel Mountain Escort
10. `tal_cataphract`       — Talia Damascened Full-Plate Cataphract

Region 4 — `pylon` (Pylon — Arid Mad Max / Caesar's Legion salvage-Roman):
11. `pyl_salvager`         — Salvagers' Guild Ruin-Breaker
12. `pyl_conduit_warden`   — Aqueduct Ration-Magistrate
13. `pyl_decurion_guard`   — Pylon Salvage-Legion Town Guard
14. `pyl_dust_vexillarius` — Bowl VIIIb Outrider / Dust-Cloak

Region 5 — `shell` (Shell & Port Goto — Brutalist grim Uruk-Roman siege & foundry):
15. `shl_foundry_worker`   — Xelroda Smelter & Sulfur Miner
16. `shl_enforcer`         — Debt-Peon Bailiff / Manhunter
17. `shl_siege_guard`      — Shell Uruk-Roman Siege Guard
18. `shl_chain_snapper`    — BF-03 Maroon Rebel

Region 6 — `dilihan` (Dilihan & Port Visas — Cosmopolitan Cut frontier: Hykkousoi + Jimjam):
19. `dil_almanac_factor`   — Dellu-Handu Citizen (Jimjam Trend)
20. `dil_hykk_envoy`       — Cut Senator (Hykkousoi Trend)
21. `dil_cut_guard`        — Dilihan Linothorax Town Guard
22. `dil_aidol_voltigeur`  — Aidol Quiet-Copy Rifleman

Run standalone to compile all `.glb` + `.morph.bin` pieces and emit `iziz_subjects_manifest.json`:
    python -u tools/garments/cultures/iziz_subjects.py
"""
import os
os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
os.environ.setdefault('OMP_NUM_THREADS', '1')

from contextlib import contextmanager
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

if __package__:
    from .. import core
    from .. import paint as paint_mod
    from ..core import (
        Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame,
        surface_out, chest_front, assemble_garment,
    )
    from ..paint import P, B, PN, C, COTTON, WOOL, leathery, sample_cultural_tex
    from ..types.torso import (
        torso_tube, collar, stand_collar, collar_disc, cape, band, pauldron,
    )
    from ..types.armor import (
        cuirass_plate, sculpted_vambraces,
    )
    from ..types.plate_forge import (
        forged_cuirass, forged_gorget, forged_pauldrons,
        forged_vambraces, forged_plate_gauntlets,
        forged_tassets, forged_pteruges_skirt,
        forged_greaves_and_sabatons, forged_galea,
    )
    from ..types.limbs import limb_tube, full_gloves
    from ..types.footwear import boots, sandal
    from ..types.headgear import (
        head_landmarks_exact, head_rings, sculpted_faceplate,
        brim, crown_band, crest, horn,
    )
    from ..types.accoutrements import (
        blob, tube, rosette,
    )
else:
    from garments import core
    from garments import paint as paint_mod
    from garments.core import (
        Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame,
        surface_out, chest_front, assemble_garment,
    )
    from garments.paint import P, B, PN, C, COTTON, WOOL, leathery, sample_cultural_tex
    from garments.types.torso import (
        torso_tube, collar, stand_collar, collar_disc, cape, band, pauldron,
    )
    from garments.types.armor import (
        cuirass_plate, sculpted_vambraces,
    )
    from garments.types.plate_forge import (
        forged_cuirass, forged_gorget, forged_pauldrons,
        forged_vambraces, forged_plate_gauntlets,
        forged_tassets, forged_pteruges_skirt,
        forged_greaves_and_sabatons, forged_galea,
    )
    from garments.types.limbs import limb_tube, full_gloves
    from garments.types.footwear import boots, sandal
    from garments.types.headgear import (
        head_landmarks_exact, head_rings, sculpted_faceplate,
        brim, crown_band, crest, horn,
    )
    from garments.types.accoutrements import (
        blob, tube, rosette,
    )

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)


# ===========================================================================================================
# REGIONAL TIER METADATA (22 TIERS ACROSS 5 IZIZ SUBJECT REGIONS; TOTAL REGIONAL SHARE = 0.500)
# ===========================================================================================================
SUBJECT_TIER_META = {
    # Region 2: Porta Marr (5 tiers)
    'marr_dockhand':        ('marr',    'De Xedaz Canal Rigger',                          0.025),
    'marr_gardonz_factor':  ('marr',    'Qartar de Gardonz Prize-Broker',                 0.020),
    'marr_navigator':       ('marr',    'Navigadarz Chart-Master',                        0.020),
    'marr_classiarius':     ('marr',    'Porta Marr Harbor Guard (Classiarius)',          0.030),
    'marr_corsair':         ('marr',    'Hooked-Sun Privateer (MC-10 / PF-01)',           0.020),
    # Region 3: Talia (5 tiers)
    'tal_scholar':          ('talia',   'University of Talia Jurist',                     0.020),
    'tal_toll_baron':       ('talia',   'Highland Pass Toll-Magnate',                     0.015),
    'tal_pass_guard':       ('talia',   'Talia Damascened Pass-Gate Guard',               0.025),
    'tal_highland_auxilia': ('talia',   'Girder / Daridel Mountain Escort',               0.020),
    'tal_cataphract':       ('talia',   'Talia Damascened Full-Plate Cataphract',         0.015),
    # Region 4: Pylon (4 tiers)
    'pyl_salvager':         ('pylon',   "Salvagers' Guild Ruin-Breaker",                  0.025),
    'pyl_conduit_warden':   ('pylon',   'Aqueduct Ration-Magistrate',                     0.020),
    'pyl_decurion_guard':   ('pylon',   'Pylon Salvage-Legion Town Guard',                0.030),
    'pyl_dust_vexillarius': ('pylon',   'Bowl VIIIb Outrider (Dust-Cloak)',               0.020),
    # Region 5: Shell (4 tiers)
    'shl_foundry_worker':   ('shell',   'Xelroda Smelter & Sulfur Miner',                 0.025),
    'shl_enforcer':         ('shell',   'Debt-Peon Bailiff & Manhunter',                  0.025),
    'shl_siege_guard':      ('shell',   'Shell Uruk-Roman Siege Guard',                   0.030),
    'shl_chain_snapper':    ('shell',   'BF-03 Chain-Snapper Maroon Rebel',               0.015),
    # Region 6: Dilihan (4 tiers)
    'dil_almanac_factor':   ('dilihan', 'Dellu-Handu Citizen (Jimjam Trend)',             0.025),
    'dil_hykk_envoy':       ('dilihan', 'Cut Senator (Hykkousoi Trend)',                  0.020),
    'dil_cut_guard':        ('dilihan', 'Dilihan Linothorax Town Guard',                  0.030),
    'dil_aidol_voltigeur':  ('dilihan', 'Aidol Quiet-Copy Rifleman',                      0.025),
}


# ===========================================================================================================
# SCOPED REGIONAL MOTIFS (zero permanent mutation of paint.motif; all prefixed subj_*)
# ===========================================================================================================
SUBJ_CUSTOM_MOTIFS = {
    'subj_marr_compass',
    'subj_marr_stripe',
    'subj_marr_hooked_sun',
    'subj_talia_damascene',
    'subj_talia_loros',
    'subj_pylon_caution',
    'subj_pylon_hex_grille',
    'subj_pylon_tread',
    'subj_shell_slab_iron',
    'subj_shell_foundry_mark',
    'subj_shell_crossed_sun',
    'subj_dil_aegean_silk',
    'subj_dil_ys_meander',
    'subj_dil_linothorax',
    'subj_pteruges_strip',
}


def _subj_custom_motif(style, w, h, fg, bg, aspect=1.0):
    ww = max(w, 1)
    hh = max(h, 1)
    img = np.empty((hh, ww, 3), dtype=np.float64)
    img[:] = bg
    yy, xx = np.mgrid[0:hh, 0:ww]
    u = (xx + 0.5) / ww
    v = (yy + 0.5) / hh

    if style == 'subj_marr_compass':
        tex = sample_cultural_tex('tex.marr_compass_wave', ww, hh, fg, bg, pal_blend=0.20)
        guard = (v < 0.14) | (v > 0.86)
        img = 0.25 * img + 0.75 * tex
        img[guard] = fg

    elif style == 'subj_marr_stripe':
        ny = max(6.0, round(10.0 / max(aspect, 0.4)))
        stripe = ((v * ny) % 1.0) < 0.44
        img[stripe] = fg

    elif style == 'subj_marr_hooked_sun':
        tex = sample_cultural_tex('tex.pirates_hooked_sun', ww, hh, fg, bg, pal_blend=0.22)
        img = 0.22 * img + 0.78 * tex

    elif style == 'subj_talia_damascene':
        # Deep blued-niello steel ground (`bg` = deepsea/charcoal/steel) with fine high-frequency
        # gold (`fg`) & silver acanthus scroll borders, Toledo guilloche hairlines, and crisp
        # embossed Sun & Giant pectoral heraldry (replacing coarse low-frequency blobs).
        fg_a = np.asarray(fg, dtype=np.float64)
        bg_a = np.asarray(bg, dtype=np.float64)
        soot_c = np.asarray(C['soot'], dtype=np.float64)
        silver_c = np.asarray(C['silver'], dtype=np.float64)
        niello = 0.76 * bg_a + 0.24 * soot_c
        tex = sample_cultural_tex('tex.talia_damascene_niello', max(1, ww // 2), max(1, hh // 2), fg_a, niello, pal_blend=0.82)
        tex_tiled = np.resize(np.repeat(np.repeat(tex, 2, axis=0), 2, axis=1), (hh, ww, 3))
        img = 0.84 * niello + 0.16 * tex_tiled

        # 1. Fine diagonal damascene guilloche lattice across steel body
        nx_g = max(10.0, round(18.0 * max(aspect, 0.5)))
        ny_g = max(10.0, round(18.0 / max(aspect, 0.5)))
        g1 = np.abs(np.sin((u * nx_g + v * ny_g) * math.pi))
        g2 = np.abs(np.sin((u * nx_g - v * ny_g) * math.pi))
        hairline = (g1 > 0.985) | (g2 > 0.985)
        img[hairline] = 0.62 * img[hairline] + 0.38 * silver_c

        # 2. High-frequency gold & silver acanthus scroll top/bottom borders & medial keel band
        nx_sc = max(10.0, round(16.0 * max(aspect, 0.5)))
        ph = u * nx_sc * 2.0 * math.pi
        for vc_b in (0.075, 0.925):
            dv = (v - vc_b) / 0.055
            in_band = np.abs(dv) <= 1.15
            vine = in_band & (np.abs(dv - 0.52 * np.sin(ph)) < 0.16)
            leaf_ag = in_band & (np.abs(dv + 0.44 * np.sin(ph * 2.0 + 0.7)) < 0.14)
            guard_ln = (np.abs(np.abs(v - vc_b) - 0.058) < 0.009)
            img[in_band] = 0.85 * niello + 0.15 * soot_c
            img[leaf_ag] = 0.30 * img[leaf_ag] + 0.70 * silver_c
            img[vine] = fg_a
            img[guard_ln] = fg_a

        keel_band = np.abs(u - 0.50) <= 0.032
        kv_ph = v * max(12.0, round(16.0 / max(aspect, 0.5))) * 2.0 * math.pi
        keel_scroll = keel_band & (np.abs((u - 0.50) / 0.026 - 0.55 * np.sin(kv_ph)) < 0.22)
        keel_edge = np.abs(np.abs(u - 0.50) - 0.031) < 0.0045
        img[keel_scroll] = 0.35 * silver_c + 0.65 * fg_a
        img[keel_edge] = fg_a

        # 3. Embossed "Sun & Giant" pectoral medallion at sternum center (u=0.50, v=0.36)
        du = (u - 0.50) * max(aspect, 0.75)
        dv_m = v - 0.36
        rr = np.hypot(du, dv_m)
        th = np.arctan2(dv_m, du)
        halo_ring = (np.abs(rr - 0.115) < 0.009) | (np.abs(rr - 0.092) < 0.006)
        sun_rays = (rr >= 0.052) & (rr <= 0.112) & (np.cos(16.0 * th) > 0.72)
        sun_disc = np.hypot(du, dv_m + 0.034) <= 0.026
        # Stylized Giant colossus shoulders & upraised arms supporting the solar disc
        giant_torso = (np.abs(du) <= 0.020 - 0.12 * np.maximum(0.0, dv_m)) & (dv_m >= -0.005) & (dv_m <= 0.068)
        giant_arms = (np.abs(np.abs(du) - (0.018 + 0.55 * np.maximum(0.0, 0.022 - dv_m))) < 0.008) & (dv_m >= -0.028) & (dv_m <= 0.024)
        med_bg = rr <= 0.114
        img[med_bg] = 0.88 * soot_c + 0.12 * bg_a
        img[sun_rays] = 0.45 * silver_c + 0.55 * fg_a
        img[halo_ring] = fg_a
        img[giant_torso | giant_arms] = silver_c
        img[sun_disc] = fg_a

    elif style == 'subj_shell_crossed_sun':
        fg_a = np.asarray(fg, dtype=np.float64)
        bg_a = np.asarray(bg, dtype=np.float64)
        tex = sample_cultural_tex('tex.uruk_slab_iron', ww, hh, np.asarray(C['iron'], dtype=np.float64), bg_a, pal_blend=0.22)
        img = 0.28 * bg_a + 0.72 * tex
        du = (u - 0.50) * max(aspect, 0.75)
        dv_s = v - 0.40
        rr = np.hypot(du, dv_s)
        th = np.arctan2(dv_s, du)
        sun_ring = (np.abs(rr - 0.105) < 0.012) | ((rr >= 0.045) & (rr <= 0.105) & (np.cos(12.0 * th) > 0.70))
        img[sun_ring] = np.asarray(C['ash'], dtype=np.float64)
        slash1 = (np.abs(du - dv_s * 0.95) < 0.018) & (rr <= 0.145)
        slash2 = (np.abs(du + dv_s * 0.95) < 0.018) & (rr <= 0.145)
        img[slash1 | slash2] = fg_a

    elif style == 'subj_talia_loros':
        tex = sample_cultural_tex('tex.talia_loros_sun', ww, hh, fg, bg, pal_blend=0.20)
        img = 0.22 * img + 0.78 * tex

    elif style == 'subj_pylon_caution':
        tex = sample_cultural_tex('tex.pylon_caution_stencil', ww, hh, fg, bg, pal_blend=0.18)
        diag = ((u * 8.0 + v * 2.5) % 1.0) < 0.32
        img = 0.20 * img + 0.80 * tex
        img[diag & ((v < 0.16) | (v > 0.84))] = fg

    elif style == 'subj_pylon_hex_grille':
        tex = sample_cultural_tex('tex.pylon_hex_grille', ww, hh, fg, bg, pal_blend=0.25)
        img = 0.25 * img + 0.75 * tex

    elif style == 'subj_pylon_tread':
        tex = sample_cultural_tex('tex.salvage_tread_plate', ww, hh, fg, bg, pal_blend=0.25)
        img = 0.25 * img + 0.75 * tex

    elif style == 'subj_shell_slab_iron':
        tex = sample_cultural_tex('tex.uruk_slab_iron', ww, hh, fg, bg, pal_blend=0.22)
        img = 0.22 * img + 0.78 * tex

    elif style == 'subj_shell_foundry_mark':
        tex = sample_cultural_tex('tex.shell_foundry_mark', ww, hh, fg, bg, pal_blend=0.18)
        img = 0.18 * img + 0.82 * tex

    elif style == 'subj_dil_aegean_silk':
        tex = sample_cultural_tex('tex.dilihan_aegean_silk', ww, hh, fg, bg, pal_blend=0.18)
        img = 0.20 * img + 0.80 * tex

    elif style == 'subj_dil_ys_meander':
        tex = sample_cultural_tex('tex.ys_band', ww, hh, fg, bg, pal_blend=0.20)
        img = 0.20 * img + 0.80 * tex

    elif style == 'subj_dil_linothorax':
        nx = max(6.0, round(9.0 * max(aspect, 0.5)))
        ny = max(6.0, round(9.0 / max(aspect, 0.5)))
        gu = (u * nx) % 1.0 - 0.5
        gv = (v * ny) % 1.0 - 0.5
        stitch = (np.abs(np.abs(gu) + np.abs(gv) - 0.48) < 0.05)
        img[stitch] = fg

    elif style == 'subj_pteruges_strip':
        nx = max(6.0, round(10.0 * max(aspect, 0.5)))
        lu = (u * nx) % 1.0
        gap = (lu < 0.09) | (lu > 0.91)
        stitch = ((lu >= 0.14) & (lu < 0.19)) | ((lu > 0.81) & (lu <= 0.86))
        img[gap] = C['soot']
        img[stitch] = fg
        ny = max(3.0, round(4.0 / max(aspect, 0.5)))
        lv = (v * ny) % 1.0
        stud = np.hypot((lu - 0.5) * 2.2, (lv - 0.5) * 2.2) < 0.22
        img[stud] = C['bronze']

    return np.clip(img, 0.0, 1.0)


@contextmanager
def subj_motif_scope():
    """Temporarily extend `paint.motif` with regional Iziz subject motifs during compilation."""
    orig_motif = paint_mod.motif

    def _wrapped_motif(style, w, h, fg, bg, aspect=1.0):
        if style in SUBJ_CUSTOM_MOTIFS:
            return _subj_custom_motif(style, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped_motif
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# ZERO-BLEED LAYER-SAFE GEOMETRY HELPERS
# ===========================================================================================================
def _subj_assemble(gid, label, slot, parts, covers_hair=False, covers_face=False, legged=False):
    ent = assemble_garment(
        gid, label, slot, 'izani', parts,
        covers_hair=covers_hair, covers_face=covers_face, legged=legged,
    )
    ent['made_by'] = 'garments'
    return ent


def _head_basis():
    """Return `(hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b)` using exact `head_frame()`."""
    a, b, up, bk, left = head_frame()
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
    return hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b


def _ring_pt_along(ring_pts, dir_vec):
    """Find vertex on a closed ring closest to `dir_vec` in XY and its outward unit vector."""
    c = ring_pts.mean(axis=0)
    d = np.asarray(dir_vec, dtype=np.float64)
    d = d / max(np.linalg.norm(d), 1e-6)
    dots = (ring_pts - c) @ d
    idx = int(np.argmax(dots))
    p = ring_pts[idx]
    out = p - c
    out[2] = 0.0
    out /= max(np.linalg.norm(out), 1e-6)
    return p, out


def _host_anchor(host_parts, target_pt):
    """Nearest vertex on `host_parts` to `target_pt` for flush zero-float accessory seating."""
    if isinstance(host_parts, (list, tuple)):
        pts = np.vstack([hp.P.reshape(-1, 3) for hp in host_parts if hp is not None and getattr(hp, 'P', None) is not None])
    else:
        pts = host_parts.P.reshape(-1, 3)
    idx = int(np.argmin(np.linalg.norm(pts - np.asarray(target_pt, dtype=np.float64), axis=1)))
    return pts[idx].copy()


def _dense_surface_pts(host_parts):
    """Dense subdivided point cloud over host trunk/drape/sleeve grids so overlays clear every triangle chord."""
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


def _subj_skullcap_crown(name, paint, f_brow=0.61, f_low=-0.08, high=1.14, ease=0.019, rows=15, n=38, bulge=0.0):
    """Open-brow skullcap/hat/helm bowl sweeping smoothly down the rear occiput & nape (`f_low=-0.08`)
    so `covers_hair=True` headgear never leaves a bald rear skull while keeping front brow >= 0.60 above eyeline."""
    a, b, up, bk, left = head_frame()
    H = float(np.linalg.norm(b - a))
    high_use = max(float(high), 1.13)
    ease_use = max(float(ease), 0.018)
    f_brow_use = max(float(f_brow), 0.60)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    f_rim = np.full(n, float(f_low), dtype=np.float64)
    half_span = 0.55 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = f_low + (f_brow_use - f_low) * (w ** 0.78)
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


def _pre_tuck_and_expand_armscye(main_pt, slv_parts):
    """Pre-apply `core.py` Rule A sleeve-root tuck & armscye sleeve-cap expansion on `main_pt` BEFORE building
    capelets, gorgets, crossed sashes, or belts so `assemble_garment` never expands `main_pt` through them."""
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


def _stand_collar(gid, paint):
    """Crisp standing neck collar (`TOP + 0.012`) seated cleanly above `TOP - 0.004` single-wall trunks."""
    return collar(f'{gid}_collar', paint, height=0.014, flare=0.008, ease=0.023, rows=5, n=36)


def _proud_capelet(name, paint, host_parts, width=0.116, drop=0.082, clearance=0.0098):
    """54-col proud shoulder capelet / gorget / yoke clamped cleanly inside acromion and conformed +9.8mm proud
    of dense host trunk+sleeve triangles (`< 14mm` hover, `role='band'`, `no_conform=True`)."""
    cp = collar_disc(name, min(float(width), 0.124), paint, drop=min(float(drop), 0.095),
                     rows=9, n=54, scallop=0.0, ease=0.022)
    cp.P[0, :, 2] += 0.005
    cp.P[1, :, 2] += 0.003
    x_acromion = abs(float(J('LeftArm')[0])) - 0.004
    R_s, C_s = cp.P.shape[:2]
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.094 + (x_acromion - 0.094) * (u_r ** 0.75)
        for c_i in range(C_s):
            px, py, pz = float(cp.P[r_i, c_i, 0]), float(cp.P[r_i, c_i, 1]), float(cp.P[r_i, c_i, 2])
            if abs(px) > x_cap:
                cp.P[r_i, c_i, 0] = math.copysign(x_cap, px)
                c2_cl = spine_at(min(pz, core.TOP))[:2]
                if abs(py - float(c2_cl[1])) <= 0.065 and pz >= core.SHOULDER - 0.035:
                    ro = np.array([cp.P[r_i, c_i, 0], py, core.TOP + 0.12])
                    hd = first_hit(ro, np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                    if hd is not None:
                        cp.P[r_i, c_i, 2] = (core.TOP + 0.12 - float(hd)) + 0.022

    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        surf = surf[np.abs(surf[:, 0]) <= x_acromion + 0.025]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        for r_i in range(R_s):
            u_r = r_i / float(max(R_s - 1, 1))
            x_cap = 0.098 + (x_acromion + 0.006 - 0.098) * (u_r ** 0.75)
            bolster = 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            clr = clearance + bolster
            for c_i in range(C_s):
                px, py, pz = float(cp.P[r_i, c_i, 0]), float(cp.P[r_i, c_i, 1]), float(cp.P[r_i, c_i, 2])
                c2 = spine_at(min(pz, core.TOP))[:2]
                c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.024)], dtype=np.float64)
                v_out = cp.P[r_i, c_i] - c_ref
                L_out = float(np.linalg.norm(v_out))
                req_L = L_out
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = tree.query(cp.P[r_i, c_i], k=min(48, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.10]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.38)
                        if ok.any():
                            req_L = max(req_L, float((nb_v[ok] @ u_out).max()) + clr)
                if req_L > L_out and L_out > 1e-6:
                    cp.P[r_i, c_i] = c_ref + (v_out / L_out) * req_L
                px2, py2, pz2 = float(cp.P[r_i, c_i, 0]), float(cp.P[r_i, c_i, 1]), float(cp.P[r_i, c_i, 2])
                if pz2 < core.TOP - 0.018:
                    dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_xy = np.array([dx / rc, dy / rc])
                        z_m = (np.abs(surf[:, 2] - pz2) <= 0.022) & (np.abs(surf[:, 0]) <= x_acromion + 0.008)
                        if z_m.any():
                            tv = surf[z_m]
                            tv_d = tv[:, :2] - c2[None, :]
                            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.32)
                            if sec.any():
                                r_req = float(tv_r[sec].max()) + clr
                                if rc < r_req:
                                    cp.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                    cp.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
                if abs(float(cp.P[r_i, c_i, 0])) > x_cap:
                    cp.P[r_i, c_i, 0] = math.copysign(x_cap, float(cp.P[r_i, c_i, 0]))
                cp.P[r_i, c_i, 2] = min(float(cp.P[r_i, c_i, 2]), core.TOP + 0.005)
        cp.no_conform = True
    cp.role = 'band'
    return cp


def _proud_crossed_sash(name, paint, host_parts, width=0.060, clearance=0.0095):
    """64-col diagonal sash / bandolier / baldric seated +9.5mm proud of dense host trunk, capelet & sleeve triangles."""
    s = band(name, core.WAIST - 0.022, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    x_acromion = abs(float(J('LeftArm')[0]))
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        surf = surf[np.abs(surf[:, 0]) <= x_acromion + 0.015]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        for r_i in range(R_s):
            bolster = 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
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
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.075]]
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
                        z_m = (np.abs(surf[:, 2] - pz2) <= 0.020) & (np.abs(surf[:, 0]) <= 0.155)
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
                if abs(float(s.P[r_i, c_i, 0])) > 0.160:
                    s.P[r_i, c_i, 0] = math.copysign(0.160, float(s.P[r_i, c_i, 0]))
        s.no_conform = True
    s.role = 'band'
    return s


def _proud_belt(name, paint, host_parts, z_bot=None, z_top=None, clearance=0.0092, pouch_paint=None):
    """52-col proud waist belt (`WAIST - 0.045 .. WAIST + 0.028`, +9.2mm proud, `role='band'`, `no_conform=True`),
    optionally pairing flush-anchored hip pouches."""
    zb = core.WAIST - 0.048 if z_bot is None else float(z_bot)
    zt = core.WAIST + 0.032 if z_top is None else float(z_top)
    z0, z1 = max(zb, zt), min(zb, zt)
    b_pt = torso_tube(name, z0, z1, 0.034, paint, n=52, rows=7, hull_from=z0, role='band')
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
    b_pt.role = 'band'
    if pouch_paint is None:
        return [b_pt]
    out = [b_pt]
    c_mid = spine_at(0.5 * (z0 + z1))
    for k, d_xy in enumerate((np.array([-0.82, -0.57, 0.0]), np.array([0.86, -0.51, 0.0]))):
        d_u = d_xy / np.linalg.norm(d_xy)
        anc = _host_anchor(b_pt, c_mid + d_u * 0.18)
        pch = blob(f'{name}_pouch_{k}', anc + d_u * 0.016, (0.068, 0.034, 0.076), pouch_paint,
                   n=12, rows=5, out=d_u, rigid_joint='Hips', role='accessory')
        pch.no_conform = True
        out.append(pch)
    return out


def _proud_pectoral_boss(gid, host_parts, paint_boss, paint_rim, radius=0.042, z_off=-0.015):
    """Flush-seated embossed pectoral medallion clearing dense host chest triangles (`< 8.5mm` gap, zero bleed)."""
    z_c = core.CHEST + float(z_off)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        near = surf[
            (np.abs(surf[:, 0]) <= radius + 0.014)
            & (np.abs(surf[:, 2] - z_c) <= radius + 0.014)
            & (surf[:, 1] < 0.0)
        ]
        if len(near):
            y_front = float(near[:, 1].min())
            p = np.array([0.0, y_front - 0.0065, z_c], dtype=np.float64)
        else:
            p = chest_front(z_c, 0.032)
    else:
        p = chest_front(z_c, 0.032)
    side = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    rim = rosette(f'{gid}_boss_rim', p, FRONT, side, radius=radius, paint=paint_rim, n=16, thick=0.009, rigid_joint='Spine2')
    core_p = rosette(f'{gid}_boss_core', p + FRONT * 0.0045, FRONT, side, radius=radius * 0.62, paint=paint_boss, n=12, thick=0.009, rigid_joint='Spine2')
    rim.no_conform = True
    core_p.no_conform = True
    return [rim, core_p]


def _forged_pectoral_boss(gid, host_parts, paint_boss, paint_rim, radius=0.042, z_off=-0.014):
    """Centerline-snapped (`|x| <= 0.022`) embossed pectoral medallion welded `-2mm` into forged cuirass
    sternum dome (`< 6mm` gap for `Gate 2` `is_chest_btn` & `core.py` `<= 18mm`, zero female cleavage hover)."""
    z_c = core.CHEST + float(z_off)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        near = surf[
            (np.abs(surf[:, 0]) <= 0.024)
            & (np.abs(surf[:, 2] - z_c) <= 0.022)
            & (surf[:, 1] < 0.0)
        ]
        if len(near):
            y_front = float(near[:, 1].min())
            p = np.array([0.0, y_front - 0.0040, z_c], dtype=np.float64)
        else:
            p = chest_front(z_c, 0.028)
    else:
        p = chest_front(z_c, 0.028)
    side = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    rim = rosette(f'{gid}_boss_rim', p, FRONT, side, radius=radius, paint=paint_rim, n=16, thick=0.012, rigid_joint='Spine2')
    core_p = rosette(f'{gid}_boss_core', p + FRONT * 0.0042, FRONT, side, radius=radius * 0.62, paint=paint_boss, n=12, thick=0.011, rigid_joint='Spine2')
    rim.role = 'band'
    core_p.role = 'band'
    rim.no_conform = True
    core_p.no_conform = True
    return [rim, core_p]


def _mirrored_crossed_baldric(name, paint, host_parts, base_sash, clearance=0.0048):
    """Mirror `base_sash` across X (`±x` flip with reversed column winding so normals stay outward)
    and conform `+4.8mm` over `host_parts + [base_sash]` for true X-pattern rifleman cartridge cross-baldrics."""
    P_mir = base_sash.P[:, ::-1].copy()
    P_mir[:, :, 0] *= -1.0
    s2 = Part(name, P_mir, base_sash.closed, ['body'] * P_mir.shape[0], paint, role='band')
    surf = _dense_surface_pts(list(host_parts) + [base_sash])
    x_acromion = abs(float(J('LeftArm')[0]))
    if surf is not None and len(surf) >= 16:
        surf = surf[np.abs(surf[:, 0]) <= x_acromion + 0.015]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s2.P.shape[:2]
        for r_i in range(R_s):
            bolster = 0.0015 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            clr = clearance + bolster
            for c_i in range(C_s):
                px, py, pz = float(s2.P[r_i, c_i, 0]), float(s2.P[r_i, c_i, 1]), float(s2.P[r_i, c_i, 2])
                c2 = spine_at(min(pz, core.TOP))[:2]
                c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.020)], dtype=np.float64)
                v_out = s2.P[r_i, c_i] - c_ref
                L_out = float(np.linalg.norm(v_out))
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = tree.query(s2.P[r_i, c_i], k=min(48, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.065]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.40)
                        if ok.any():
                            proj = float((nb_v[ok] @ u_out).max())
                            if L_out < proj + clr:
                                s2.P[r_i, c_i] = c_ref + u_out * (proj + clr)
                if pz < core.TOP - 0.025:
                    dx = float(s2.P[r_i, c_i, 0] - c2[0])
                    dy = float(s2.P[r_i, c_i, 1] - c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_xy = np.array([dx / rc, dy / rc])
                        z_m = (np.abs(surf[:, 2] - pz) <= 0.020) & (np.abs(surf[:, 0]) <= 0.155)
                        if z_m.any():
                            tv = surf[z_m]
                            tv_d = tv[:, :2] - c2[None, :]
                            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.30)
                            if sec.any():
                                r_req = float(tv_r[sec].max()) + clr
                                if rc < r_req:
                                    s2.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                    s2.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
                if abs(float(s2.P[r_i, c_i, 0])) > 0.160:
                    s2.P[r_i, c_i, 0] = math.copysign(0.160, float(s2.P[r_i, c_i, 0]))
        s2.no_conform = True
    s2.role = 'band'
    return s2


def _snapped_shackle_cuffs(gid, iron_paint, wrap_paint):
    """Forged iron slave-manacle wrist cuffs over crimson cloth wraps with snapped shackle lugs & broken chain links."""
    parts = list(forged_vambraces(gid, iron_paint, trim_paint=wrap_paint, couter=False, laminated_manica=False))
    extra = []
    for pt in parts:
        nm = getattr(pt, 'name', '')
        if '_vambrace_' in nm:
            s_tag = 'L' if nm.endswith('_L') else 'R'
            s_full = L if s_tag == 'L' else R
            r_lug = pt.P.shape[0] - 2
            c_idx = int(np.argmax(np.abs(pt.P[r_lug, :, 0])))
            p_anc = pt.P[r_lug, c_idx].copy()
            c_ctr = pt.P[r_lug].mean(axis=0)
            out_u = p_anc - c_ctr
            out_u /= max(float(np.linalg.norm(out_u)), 1e-6)
            side_u = np.cross(np.array([0.0, 0.0, 1.0]), out_u)
            if float(np.linalg.norm(side_u)) < 1e-6:
                side_u = np.array([0.0, 1.0, 0.0])
            else:
                side_u /= float(np.linalg.norm(side_u))
            lug = rosette(f'{gid}_lug_{s_tag}', p_anc + out_u * 0.003, out_u, side_u,
                          radius=0.015, paint=iron_paint, n=8, thick=0.010, rigid_joint=s_full + 'ForeArm')
            lug.role = 'sleeve'
            lug.side = s_tag
            stub = tube(
                f'{gid}_chainstub_{s_tag}',
                [p_anc + out_u * 0.004, p_anc + out_u * 0.016 - np.array([0.0, 0.0, 0.016]),
                 p_anc + out_u * 0.022 - np.array([0.0, 0.0, 0.034])],
                0.0055, iron_paint, n=8, rigid_joint=s_full + 'ForeArm',
            )
            stub.role = 'sleeve'
            stub.side = s_tag
            extra.extend([lug, stub])
    return parts + extra


def _push_arm_out(part, side, dr):
    """Push a pauldron/arm Part radially outward from the shoulder-to-elbow axis by `dr`."""
    a, e = J(side + 'Arm'), J(side + 'ForeArm')
    ax = e - a
    ax_u = ax / max(float(np.linalg.norm(ax)), 1e-6)
    P_new = part.P.copy()
    for r in range(P_new.shape[0]):
        for c in range(P_new.shape[1]):
            v = P_new[r, c] - a
            rad_v = v - ax_u * float(np.dot(v, ax_u))
            rn = float(np.linalg.norm(rad_v))
            if rn > 1e-6:
                P_new[r, c] = P_new[r, c] + (rad_v / rn) * float(dr)
    part.P = P_new
    return part


def _proud_pauldron(gid, side, plate_paint, reach=0.30, ease=0.025, push=0.011):
    """Sculpted domed shoulder pauldron seated cleanly outside tapered sleeves (+11mm radial clearance)."""
    p_mat = _ensure_metal(plate_paint, 'metal.steel') if 'leather.' not in ((plate_paint.get('fabric') or '').lower()) else plate_paint
    cop = pauldron(f'{gid}_pauld_{side[0]}', side, p_mat, reach=reach, ease=ease, flare_end=1.04, span=1.50, rows=6, n=18)
    Q = cop.P.copy()
    a_pt = J(side + 'Arm')
    for r in range(Q.shape[0]):
        u = r / float(max(Q.shape[0] - 1, 1))
        dome = 0.006 * math.sin(u * math.pi) + (0.0035 if r == Q.shape[0] - 1 else 0.0)
        d_out = Q[r] - a_pt
        d_out /= np.maximum(np.linalg.norm(d_out, axis=1, keepdims=True), 1e-6)
        Q[r] += d_out * dome
    cop.P = Q
    return _push_arm_out(cop, side, push)


def _proud_pauldrons(gid, plate_paint, reach=0.30, ease=0.025, push=0.011):
    return [_proud_pauldron(gid, L, plate_paint, reach=reach, ease=ease, push=push),
            _proud_pauldron(gid, R, plate_paint, reach=reach, ease=ease, push=push)]


def _single_wall_cuirass(gid, plate_paint, trim_paint=None, style='laminar', ease=0.023, keel=0.016):
    """Single-wall sculpted 3D metallic cuirass trunk (`TOP - 0.004 .. WAIST - 0.055`, `faulds=0`, zero inner vest tube)."""
    parts = cuirass_plate(
        gid, plate_paint, trim_paint=trim_paint, style=style,
        z_top=core.TOP - 0.004, z_bot=core.WAIST - 0.055,
        ease=ease, keel=keel, faulds=0, n=44, rows=20,
    )
    return parts[0]


def _subj_sleeves(gid, end, paint, ease=0.017, ease_end=None, rows=12, n=24):
    """Sleeves with deep shoulder-root tuck (`start_back=0.055`) and tapered wrist (`ease_end=0.009`)
    so forearm cuffs, bracers, and gauntlets clear them with zero `SLEEVE_IN_GLOVE` bleed."""
    ee = float(ease_end) if ease_end is not None else (0.009 if end in ('wrist', 'gauntlet') else 0.013)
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
        out.append(limb_tube(
            f'{gid}_sleeve_{s[0]}', None, None, ease, paint, n=n, rows=rows,
            ease_end=ee, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.135, role='sleeve', side=s[0],
        ))
    return out


def _expand_cuffs(parts_or_part, extra=0.0068):
    """Expand forearm cuffs/bracers/vambraces radially outward (+6.8mm) so tapered sleeves never bleed through."""
    plist = parts_or_part if isinstance(parts_or_part, (list, tuple)) else [parts_or_part]
    for pt in plist:
        if pt is None or getattr(pt, 'P', None) is None or pt.P.ndim != 3:
            continue
        nm = getattr(pt, 'name', '')
        if any(tok in nm for tok in ('cuff', 'bracer', 'trim', 'vambrace', 'couter')):
            for r_i in range(pt.P.shape[0]):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + extra) / np.maximum(nrm, 1e-6))
    return parts_or_part


def _bracers(gid, paint_main, paint_trim=None, length_f=0.45):
    """Paired forearm cuffs / bracers expanded +6.8mm outside tapered sleeves."""
    parts = []
    f0 = max(0.42, 1.0 - float(length_f))
    for side in (L, R):
        tag = 'L' if side == L else 'R'
        e_j = J(f'{side}ForeArm')
        w_j = J(f'{side}Hand')
        a = e_j + f0 * (w_j - e_j)
        b = w_j - 0.03 * (w_j - e_j)
        parts.append(limb_tube(
            f'{gid}_cuff_{tag}', a, b, 0.018, paint_main, n=20, rows=8, ease_end=0.017, side=side,
        ))
        if paint_trim is not None:
            parts.append(limb_tube(
                f'{gid}_trim_{tag}', a + 0.08 * (b - a), a + 0.28 * (b - a), 0.021, paint_trim, n=20, rows=4, ease_end=0.021, side=side,
            ))
    return _expand_cuffs(parts, extra=0.0068)


def _proud_vambraces(gid, plate_paint, trim_paint=None, couter=True):
    """Sculpted metallic forearm vambraces expanded +6.5mm outside tapered sleeves."""
    parts = list(sculpted_vambraces(gid, plate_paint, trim_paint=trim_paint, couter=couter, ease=0.015))
    if not couter:
        t_mat = _ensure_metal(trim_paint if trim_paint is not None else plate_paint, 'metal.iron')
        for s in (L, R):
            e_j, w_j = J(f'{s}ForeArm'), J(f'{s}Hand')
            tr = limb_tube(
                f'{gid}_vtrim_{s[0]}', e_j + 0.14 * (w_j - e_j), e_j + 0.30 * (w_j - e_j),
                0.0175, t_mat, n=18, rows=4, ease_end=0.0175, bvh=core.BVH_A, rmax=0.11, role='sleeve', side=s[0],
            )
            tr.rigid_joint = f'{s}ForeArm'
            parts.append(tr)
    return _expand_cuffs(parts, extra=0.0065)


def _sealed_full_gloves(gid, cuff_paint, hand_paint, finger_paint=None, f0=0.48, ease=0.018):
    """Gauntlets/gloves with forearm cuffs expanded +7.2mm over tapered sleeves and distal wrist sealed into `palm`."""
    pts = list(full_gloves(gid, cuff_paint, hand_paint, finger_paint=finger_paint, f0=f0, ease=ease))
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
    return pts


def _subj_trousers(gid, paint, ease=0.011, ease_end=0.010, ankle_f=None, cuff=None):
    """Tailored trousers reaching `z_top >= WAIST + 0.019` (`>= WAIST + 0.016`) and tapered cleanly at calf (`10mm`)
    so boots clear calves with zero poke-through (Gate 7) and zero bucket flare (Gate 7B)."""
    seat = torso_tube(
        f'{gid}_seat', core.WAIST + 0.036, core.CROTCH + 0.01, ease, paint,
        n=38, rows=7, hull_from=core.WAIST, role='trunk',
    )
    seat.P[0, :, 2] = np.maximum(seat.P[0, :, 2], core.WAIST + 0.019)
    out = [seat]
    for s in (L, R):
        hip, knee, foot = J(s + 'UpLeg'), J(s + 'Leg'), J(s + 'Foot')
        if ankle_f is not None:
            f_use = min(1.0, float(ankle_f))
            end = knee + (foot - knee) * f_use
        else:
            z = cuff if cuff is not None else (core.ANKLE + 0.018)
            f_use = min(1.0, (knee[2] - z) / max(1e-6, knee[2] - foot[2]))
            end = knee + (foot - knee) * f_use
        out.append(limb_tube(
            f'{gid}_leg_{s[0]}', None, None, ease + 0.002, paint, n=22, rows=14,
            ease_end=ease_end, start_back=0.06, path=[hip, knee, end], rmax=0.22, role='leg', side=s[0],
        ))
    return out


def _subj_pteruges_kilt(gid, kilt_paint, under_paint, z_bot=None):
    """Roman military pteruges kilt over tailored under-breeches (`z_top = WAIST + 0.020 >= WAIST + 0.016`)."""
    zb = core.KNEE + 0.055 if z_bot is None else float(z_bot)
    z_kilt_top = core.WAIST - 0.036
    parts = list(_subj_trousers(f'{gid}_sub', under_paint, ease=0.011, ease_end=0.010, ankle_f=0.64))
    parts.append(torso_tube(
        f'{gid}_pteruges', zb, z_kilt_top, 0.021, kilt_paint,
        n=42, rows=12, hang_from=z_kilt_top, flare=0.055,
    ))
    return parts


def _proud_back_cape(gid, z_bot, paint, torso_parts=None, span=0.30, flare=0.072):
    """Coat-clearing `slot == 'back'` cape/cloak:
    - Upper-back clasp stays within `[15mm, 25mm]` off bare upper back (`<= 36mm` for `core.py` & Gate 5B)
      while clearing paired `torso` upper back cleanly.
    - Sweeps smoothly & monotonically outward in posterior `+Y` below `z_arm - 0.12` (`<= 28mm` per `6cm` slice for Gate 5F)
      to reach `+82..85mm` clearance behind bare glutes/coats by `CROTCH` height (defeating `50-figure.js` `pushOut`).
    - Sets `cloth = {'start': r_spine, 'stiff': 0.88, 'layer': 2}` and `.no_conform = True`."""
    zb = min(float(z_bot), core.CROTCH - 0.08)
    cp = cape(f'{gid}_cape', zb, paint, span=span, ease=0.022, flare=flare, rows=28, n=36, stiff=0.88)
    Q = cp.P.copy()
    R_p, C_p = Q.shape[:2]

    glute_v = core.CO[
        (core.CO[:, 2] >= core.CROTCH - 0.05)
        & (core.CO[:, 2] <= core.WAIST + 0.02)
        & (np.abs(core.CO[:, 0]) <= 0.17)
    ]
    y_glute_bare = float(np.percentile(glute_v[:, 1], 96)) if len(glute_v) else 0.145
    y_target_crotch = y_glute_bare + 0.095

    torso_dorsal = None
    if torso_parts is not None:
        tsurf = _dense_surface_pts(torso_parts)
        if tsurf is not None and len(tsurf):
            td = tsurf[(tsurf[:, 1] > 0.03) & (np.abs(tsurf[:, 0]) <= 0.24)]
            if len(td):
                torso_dorsal = td

    bare_dorsal = core.CO[(core.CO[:, 1] > 0.0) & (core.CO[:, 2] >= core.SHOULDER - 0.22)]
    bare_tree = cKDTree(bare_dorsal)

    z_arm = float(J('LeftArm')[2])
    z_sweep_top = z_arm - 0.155
    z_crotch = core.CROTCH

    # 1. Keep rows 0..3 tightly clasped to rear collar/trapezius ([16mm, 22mm] off bare skin, << 36mm Check),
    #    clear upper torso snugly in Gate 5B (+5.5..14mm, << 36mm), and sweep outward below z_sweep_top to +83mm at CROTCH.
    for r in range(R_p):
        zr = float(Q[r, :, 2].mean())
        u_sweep = float(np.clip((z_sweep_top - zr) / max(0.12, z_sweep_top - z_crotch), 0.0, 1.0))
        s_h = u_sweep * u_sweep * (3.0 - 2.0 * u_sweep)
        extra_below = max(0.0, (z_crotch - zr)) * 0.095

        for j in range(C_p):
            px, py, pz = float(Q[r, j, 0]), float(Q[r, j, 1]), float(Q[r, j, 2])
            if r <= 3:
                w_r = r / 4.0
                if torso_dorsal is not None and r >= 2:
                    nt0 = torso_dorsal[
                        (np.abs(torso_dorsal[:, 0] - px) <= 0.016)
                        & (np.abs(torso_dorsal[:, 2] - pz) <= 0.010)
                    ]
                    if len(nt0):
                        py = py * (1.0 - w_r) + max(py, float(np.percentile(nt0[:, 1], 90)) + 0.004) * w_r
                d_b, idx_b = bare_tree.query([px, py, pz])
                max_b = 0.020 if r == 0 else (0.024 if r <= 2 else 0.027)
                if float(d_b) > max_b:
                    bv = bare_dorsal[int(idx_b)]
                    Q[r, j] = bv + (np.array([px, py, pz]) - bv) * (max_b / float(d_b))
                else:
                    Q[r, j, 1] = py
                continue

            lat_f = 1.0 - 0.14 * min(1.0, (abs(px) / 0.22) ** 2)
            y_sweep = py * (1.0 - s_h) + (y_target_crotch * lat_f + extra_below) * s_h
            y_want = py if u_sweep <= 0.01 else max(py, y_sweep)

            if torso_dorsal is not None:
                near_t = torso_dorsal[
                    (np.abs(torso_dorsal[:, 0] - px) <= 0.020)
                    & (np.abs(torso_dorsal[:, 2] - pz) <= 0.012)
                ]
                if len(near_t):
                    y_tb = float(np.percentile(near_t[:, 1], 92))
                    if pz >= z_arm - 0.155:
                        # Gate 5B upper-back zone: snug [5.5mm, 14mm] behind paired torso/capelet (< 36mm Gate 5B!)
                        y_want = min(max(y_want, y_tb + 0.0055), y_tb + 0.014)
                    else:
                        clr_low = 0.010 + 0.055 * s_h
                        y_want = max(y_want, y_tb + clr_low)
            Q[r, j, 1] = y_want

    # 2. Smooth & cap per-row slope so Gate 5F sees zero lumbar suck-in (>-11mm/6cm) and zero shelf kink (<42mm/6cm)
    for _ in range(2):
        if C_p >= 5:
            Q[3:, 1:-1, 1] = 0.50 * Q[3:, 1:-1, 1] + 0.25 * (Q[3:, :-2, 1] + Q[3:, 2:, 1])
        for r in range(3, R_p):
            zr = float(Q[r, :, 2].mean())
            dz_r = max(0.005, float(Q[r - 1, :, 2].mean() - zr))
            max_dy = 0.58 * dz_r
            # Allow tiny -0.06 * dz_r (-3.6mm/6cm >> -11mm Gate 5F!) above z_sweep_top so capelet step eases smoothly
            min_dy = (-0.06 * dz_r) if zr >= z_sweep_top else 0.0005
            dy_cur = Q[r, :, 1] - Q[r - 1, :, 1]
            Q[r, :, 1] = Q[r - 1, :, 1] + np.clip(dy_cur, min_dy, max_dy)

    # 3. Ensure outward-only clearance over upper torso (never pulling inward below smooth profile!)
    if torso_dorsal is not None:
        for r in range(3, R_p):
            for j in range(C_p):
                px, py, pz = float(Q[r, j, 0]), float(Q[r, j, 1]), float(Q[r, j, 2])
                if z_arm - 0.18 <= pz <= z_arm - 0.03 and abs(px) <= 0.14:
                    near_t = torso_dorsal[
                        (np.abs(torso_dorsal[:, 0] - px) <= 0.020)
                        & (np.abs(torso_dorsal[:, 2] - pz) <= 0.012)
                    ]
                    if len(near_t):
                        y_tb = float(np.percentile(near_t[:, 1], 90))
                        if py < y_tb + 0.005:
                            Q[r, j, 1] = y_tb + 0.005

    cp.P = Q
    z_sp_mid = 0.5 * (float(J('Spine')[2]) + float(J('Spine1')[2])) - 0.020
    r_spine = int(np.argmin(np.abs(cp.P[:, :, 2].mean(axis=1) - z_sp_mid)))
    r_spine = min(max(r_spine, 4), R_p - 3)
    cp.cloth = {'start': r_spine, 'stiff': 0.88, 'layer': 2}
    cp.no_conform = True
    return cp


def _mark_rigid_dorsal(parts):
    """Lock all rigid Spine2 dorsal pack parts so `core.py` Rule `D_back` never pulls them inward to 30mm."""
    for pt in parts:
        if pt is not None:
            pt.no_conform = True
            pt.role = 'drape'
    return parts


def _dorsal_pad(gid, pad_paint, z_off=-0.015, pad_size=(0.22, 0.044, 0.26), clearance=0.052):
    """Full-footprint rigid `Spine2` dorsal backing pad seated at `clearance = 0.052` off bare back skin."""
    c_sp = spine_at(core.CHEST + float(z_off))
    anc = surface_out(c_sp, BACK_DIR, max(float(clearance), 0.052) + 0.22 * pad_size[1], bvh=core.BVH_T)
    pad = blob(f'{gid}_dpad', anc, pad_size, pad_paint, n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2', role='drape')
    pad.no_conform = True
    return pad, anc


def _dorsal_pack(gid, pack_paint, trim_paint, strap_paint, size=(0.18, 0.082, 0.22),
                 bedroll_paint=None, canisters=False):
    """Coat-clearing dorsal pack seated flush on a full-footprint `_dorsal_pad` (`clearance=0.052`, `no_conform=True`)."""
    rgt = np.array([-1.0, 0.0, 0.0], dtype=np.float64)
    up = np.array([0.0, 0.0, 1.0], dtype=np.float64)
    pad_w = max(0.21, size[0] * 1.12)
    pad_h = max(0.24, size[2] * 1.10)
    pad, anc = _dorsal_pad(gid, strap_paint, z_off=-0.018, pad_size=(pad_w, 0.044, pad_h), clearance=0.052)
    c_pack = anc + BACK_DIR * (0.016 + size[1] * 0.36)
    parts = [
        pad,
        blob(f'{gid}_body', c_pack, size, pack_paint, n=18, rows=9, out=BACK_DIR, rigid_joint='Spine2'),
        blob(f'{gid}_band', c_pack + BACK_DIR * 0.004, (size[0] * 1.04, size[1] * 1.02, size[2] * 0.24),
             trim_paint, n=16, rows=5, out=BACK_DIR, rigid_joint='Spine2'),
    ]
    if bedroll_paint is not None:
        top_c = c_pack + up * (size[2] * 0.46)
        p_l = top_c - rgt * (size[0] * 0.56)
        p_r = top_c + rgt * (size[0] * 0.56)
        parts.append(tube(f'{gid}_roll', [p_l, top_c, p_r], 0.032, bedroll_paint, n=12, rigid_joint='Spine2'))
    if canisters:
        for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
            cc = c_pack + rgt * (sgn * size[0] * 0.48) + BACK_DIR * 0.006
            parts.append(tube(
                f'{gid}_can_{tag}',
                [cc - up * (size[2] * 0.40), cc, cc + up * (size[2] * 0.40)],
                0.022, trim_paint, n=12, rigid_joint='Spine2',
            ))
    return _mark_rigid_dorsal(parts)


def _ensure_metal(paint, fallback='metal.steel'):
    p = dict(paint)
    fab = (p.get('fabric') or '').lower()
    if not fab.startswith(('metal.', 'armor.', 'shell.nacre', 'glass.')):
        p['fabric'] = fallback
    return p


def _subj_galea(gid, bowl_paint, trim_paint, crest_paint=None, cheek_guards=True,
                neck_guard=True, brow_f=0.61, brim_w=0.0, cocked=False,
                squared_cheeks=False, fur_band_paint=None, goggles_lens_paint=None,
                flat_brow=False):
    """Regional Roman galea helmet built on `_subj_skullcap_crown(..., f_low=-0.08)` so rear skull is 100% covered,
    front brow stays >= 0.61 above eyeline, and curved lobster-tail neck-flange stays cleanly above dorsal capes."""
    bp_m = _ensure_metal(bowl_paint, 'metal.steel')
    tp_m = _ensure_metal(trim_paint, 'metal.bronze')
    bf = max(float(brow_f), 0.61)

    bowl = _subj_skullcap_crown(f'{gid}_bowl', bp_m, f_brow=bf, f_low=-0.08, high=1.14, ease=0.019, rows=15, n=38)
    brow_flare = 0.012 if flat_brow else 0.006
    brow_rib = crown_band(f'{gid}_brow_rib', tp_m, bf, bf + 0.075, ease=0.022, flare=brow_flare, rows=4, n=38)
    parts = [bowl, brow_rib]
    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()

    if brim_w > 0.0:
        br = brim(f'{gid}_brim', bf + 0.015, brim_w, tp_m, ease=0.020, rows=5, n=38,
                  droop=0.008 if not cocked else -0.008)
        if cocked:
            Q = br.P.copy()
            angs = np.linspace(0.0, 2.0 * math.pi, Q.shape[1], endpoint=False)
            for ri in range(1, Q.shape[0]):
                s = ri / float(Q.shape[0] - 1)
                curl = np.maximum(0.0, np.cos(3.0 * angs))
                Q[ri, :, 2] += 0.042 * (s ** 1.3) * curl
            br.P = Q
        parts.append(br)

    if fur_band_paint is not None:
        parts.append(crown_band(f'{gid}_furband', fur_band_paint, bf, bf + 0.085, ease=0.025, flare=0.005, rows=4, n=38))

    if cheek_guards:
        # Anchor bucculae cheek-plates at temple ring (`brow_rib.P[-1]`, ~f=0.61) so they frame the jawline cleanly
        temple_ring = brow_rib.P[-1]
        C_n = temple_ring.shape[0]
        angs = np.linspace(0.0, 2.0 * math.pi, C_n, endpoint=False)
        for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
            a_center = (0.64 * math.pi) if sgn < 0 else (1.36 * math.pi)
            d_ang = np.abs(((angs - a_center + math.pi) % (2.0 * math.pi)) - math.pi)
            cols = np.nonzero(d_ang <= 0.21 * math.pi)[0]
            if len(cols) >= 3:
                order = np.argsort(((angs[cols] - a_center + math.pi) % (2.0 * math.pi)) - math.pi)
                cols = cols[order]
                base_arc = temple_ring[cols].copy()
                Q_ch = np.zeros((5, len(cols), 3), dtype=np.float64)
                for ri, frac in enumerate((0.0, 0.25, 0.55, 0.82, 1.0)):
                    taper_in = (0.004 if squared_cheeks else 0.011) * (frac ** 1.4)
                    fwd_shift = (0.012 if squared_cheeks else 0.016) * (frac ** 1.2)
                    drop_z = (0.088 if squared_cheeks else 0.080) * frac
                    for j_i in range(len(cols)):
                        u_edge = 1.0 if squared_cheeks else math.sin((j_i / float(max(len(cols) - 1, 1))) * math.pi)
                        Q_ch[ri, j_i] = (
                            base_arc[j_i]
                            - up * (drop_z * (0.72 + 0.28 * u_edge))
                            + fwd * fwd_shift
                            - rgt * (sgn * taper_in)
                        )
                parts.append(Part(f'{gid}_cheek_{tag}', Q_ch, False, ['body'] * 5, tp_m, rigid_joint='Head'))

    if neck_guard:
        # Compact lobster-tail occipital rim flare on `bowl.P[0]` (already at f_low=-0.08; stays strictly above cape collar)
        bowl_bot = bowl.P[0]
        C_n = bowl_bot.shape[0]
        angs = np.linspace(0.0, 2.0 * math.pi, C_n, endpoint=False)
        d_bk = ((angs + math.pi) % (2.0 * math.pi)) - math.pi
        cols_bk = np.nonzero(np.abs(d_bk) <= 0.34 * math.pi)[0]
        if len(cols_bk) >= 5:
            cols_bk = cols_bk[np.argsort(d_bk[cols_bk])]
            base_bk = bowl_bot[cols_bk].copy()
            Q_ng = np.zeros((4, len(cols_bk), 3), dtype=np.float64)
            c_xy = np.array([hc[0], hc[1], 0.0])
            for ri, frac in enumerate((0.0, 0.35, 0.72, 1.0)):
                drop_z = 0.016 * frac
                flare_out = 0.014 * (frac ** 1.4)
                for j_i in range(len(cols_bk)):
                    u_mid = math.sin((j_i / float(max(len(cols_bk) - 1, 1))) * math.pi)
                    p0 = base_bk[j_i]
                    rad_v = np.array([p0[0] - c_xy[0], p0[1] - c_xy[1], 0.0])
                    rad_v /= max(float(np.linalg.norm(rad_v)), 1e-6)
                    Q_ng[ri, j_i] = p0 - up * (drop_z * (0.65 + 0.35 * u_mid)) + rad_v * (flare_out * (0.55 + 0.45 * u_mid))
            parts.append(Part(f'{gid}_neckguard', Q_ng, False, ['body'] * 4, tp_m, rigid_joint='Head'))

    if goggles_lens_paint is not None:
        brow_ring = brow_rib.P[len(brow_rib.P) // 2]
        for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
            p_g, out_g = _ring_pt_along(brow_ring, fwd * 0.90 + rgt * (sgn * 0.42))
            s_g = np.cross(up, out_g)
            s_g /= max(np.linalg.norm(s_g), 1e-6)
            parts.append(rosette(f'{gid}_gog_rim_{tag}', p_g + out_g * 0.004, out_g, s_g, radius=0.018, paint=tp_m, n=12, thick=0.008, rigid_joint='Head'))
            parts.append(rosette(f'{gid}_gog_lens_{tag}', p_g + out_g * 0.008, out_g, s_g, radius=0.013, paint=goggles_lens_paint, n=12, thick=0.006, rigid_joint='Head'))

    if crest_paint is not None:
        parts.append(crest(
            f'{gid}_crest', height=0.068, paint=crest_paint,
            rows=8, cols=16, sweep=0.045, a0=-0.52, a1=0.82,
            base_ease=0.018, thick=0.014, host_part=bowl,
        ))
    return parts


def _cocked_hat(gid, crown_paint, brim_paint, badge_paint, style='tricorn', plume_paint=None, loupe_paint=None):
    """Nautical tricorn, bicorne, or plumed swashbuckler hat built on `_subj_skullcap_crown(..., f_low=-0.08)`
    so rear occiput is 100% covered and `covers_hair=True` hides hair cleanly."""
    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()
    bowl = _subj_skullcap_crown(f'{gid}_bowl', crown_paint, f_brow=0.61, f_low=-0.08, high=1.15, ease=0.019, rows=15, n=38)
    band_h = crown_band(f'{gid}_band', badge_paint, 0.61, 0.69, ease=0.022, flare=0.003, rows=4, n=38)
    br = brim(f'{gid}_brim', 0.62, 0.095 if style != 'swash' else 0.112, brim_paint, ease=0.020, rows=6, n=38, droop=0.004)
    Q = br.P.copy()
    angs = np.linspace(0.0, 2.0 * math.pi, Q.shape[1], endpoint=False)
    for ri in range(1, Q.shape[0]):
        s = ri / float(Q.shape[0] - 1)
        if style == 'tricorn':
            curl = np.maximum(0.0, np.cos(3.0 * angs))
            Q[ri, :, 2] += 0.058 * (s ** 1.25) * curl
        elif style == 'bicorne':
            curl = np.abs(np.cos(angs)) ** 1.6
            Q[ri, :, 2] += 0.068 * (s ** 1.2) * curl
        else:
            curl = np.clip(np.sin(angs), 0.0, 1.0) ** 1.4
            Q[ri, :, 2] += 0.062 * (s ** 1.2) * curl - 0.012 * (s ** 1.3) * np.clip(-np.sin(angs), 0.0, 1.0)
    br.P = Q
    parts = [bowl, band_h, br]

    p_c, out_c = _ring_pt_along(band_h.P[1], fwd * 0.72 - rgt * 0.68)
    s_c = np.cross(up, out_c)
    s_c /= max(np.linalg.norm(s_c), 1e-6)
    parts.append(rosette(f'{gid}_cockade', p_c + out_c * 0.004, out_c, s_c, radius=0.019, paint=badge_paint, n=12, thick=0.007, rigid_joint='Head'))

    if loupe_paint is not None:
        p_l, out_l = _ring_pt_along(band_h.P[1], fwd * 0.90 + rgt * 0.42)
        s_l = np.cross(up, out_l)
        s_l /= max(np.linalg.norm(s_l), 1e-6)
        parts.append(rosette(f'{gid}_loupe_rim', p_l + out_l * 0.005, out_l, s_l, radius=0.015, paint=badge_paint, n=12, thick=0.008, rigid_joint='Head'))
        parts.append(rosette(f'{gid}_loupe_glass', p_l + out_l * 0.009, out_l, s_l, radius=0.011, paint=loupe_paint, n=12, thick=0.006, rigid_joint='Head'))

    if plume_paint is not None:
        p0 = p_c + out_c * 0.004
        p1 = p0 + up * 0.065 - rgt * 0.035 - fwd * 0.040
        p2 = p0 + up * 0.088 - rgt * 0.055 - fwd * 0.115
        parts.append(horn(f'{gid}_plume', [p0, p1, p2], 0.016, 0.004, plume_paint, n=10, rows=7, rigid_joint='Head'))
    return parts


# ===========================================================================================================
# REGION 2: PORTA MARR (`marr`, 5 TIERS: 15..19)
# ===========================================================================================================
def _build_marr_dockhand(sex):
    entries = []
    p_band = P('deepsea', 0.05, [B('bottom', 0.0, 0.020, 'solid', 'sunorange')], fabric=COTTON)
    p_shirt = P('cream', 0.05, [], [PN(0.0, 1.0, 'subj_marr_stripe', 'deepsea', 'cream', 0.18)], fabric='cloth.slops.abaca_stripe')
    p_vest_single = leathery(P('umber', 0.05, [
        B('top', 0.0, 0.022, 'solid', 'deepsea'),
        B('bottom', 0.0, 0.048, 'subj_marr_stripe', 'deepsea', 'cream'),
    ], [
        PN(0.42, 0.58, 'subj_marr_stripe', 'deepsea', 'cream', 0.18),
    ], fabric='leather.cuir_bouilli'))
    p_bolster = leathery(P('umber', 0.05, [B('bottom', 0.0, 0.018, 'solid', 'bronze')], fabric='leather.cuir_bouilli'))
    p_slops = P('oat', 0.06, [B('bottom', 0.0, 0.022, 'solid', 'deepsea')], fabric='cloth.canvas.duck.army')
    p_boot = leathery(P('saddle', 0.05, [B('top', 0.0, 0.016, 'solid', 'brass')], fabric='leather.cuir_bouilli'))
    p_rope = P('sand', 0.06, fabric='straw.reed.plaited')

    # 1. HEAD: Knotted sea-bandana with full occipital skullcap (`f_low=-0.08`)
    gid = f'marr_{sex}_dockhand_bandana'
    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()
    bowl = _subj_skullcap_crown(f'{gid}_wrap', p_band, f_brow=0.61, f_low=-0.08, high=1.13, ease=0.018)
    cb = crown_band(f'{gid}_band', p_band, 0.61, 0.69, ease=0.021, rows=4, n=38)
    p_bk = _host_anchor(bowl, a + (b - a) * 0.16 - fwd * 0.12)
    parts_h = [
        bowl, cb,
        blob(f'{gid}_knot', p_bk - fwd * 0.010, (0.032, 0.024, 0.028), p_band, n=10, rows=5, out=-fwd, rigid_joint='Head'),
        tube(f'{gid}_tail_L', [p_bk - fwd * 0.008, p_bk - fwd * 0.022 - rgt * 0.018 - up * 0.034], 0.008, p_band, n=8, rigid_joint='Head'),
        tube(f'{gid}_tail_R', [p_bk - fwd * 0.008, p_bk - fwd * 0.022 + rgt * 0.018 - up * 0.038], 0.008, p_band, n=8, rigid_joint='Head'),
    ]
    entries.append(_subj_assemble(gid, 'De Xedaz Knotted Sea-Bandana', 'head', parts_h, covers_hair=True))

    # 2. TORSO: Single-wall oiled-leather rigger vest & striped boat-shirt trunk + bolsters + proud 52-col belt
    gid = f'marr_{sex}_dockhand_vest'
    trunk = torso_tube(f'{gid}_trunk', core.TOP - 0.004, core.WAIST - 0.055, ease=0.022, paint=p_vest_single, n=44)
    slvs = _subj_sleeves(gid, 'elbow', p_shirt, ease=0.017, ease_end=0.013)
    _pre_tuck_and_expand_armscye(trunk, slvs)
    pauld_parts = _proud_pauldrons(gid, p_bolster, reach=0.26, ease=0.024, push=0.010)
    belt_parts = _proud_belt(f'{gid}_belt', p_boot, [trunk], clearance=0.0092, pouch_paint=p_rope)
    parts_t = [trunk, _stand_collar(gid, p_shirt), *pauld_parts, *belt_parts, *slvs]
    entries.append(_subj_assemble(gid, 'De Xedaz Oiled-Leather Vest & Striped Boat-Shirt', 'torso', parts_t))

    # 3. GLOVES: Tarred rigging wraps
    gid = f'marr_{sex}_dockhand_cuffs'
    entries.append(_subj_assemble(gid, 'De Xedaz Tarred Rigging Wraps', 'gloves', _bracers(gid, p_boot, p_rope, length_f=0.42)))

    # 4. LEGS: Rolled salt-canvas slops
    gid = f'marr_{sex}_dockhand_slops'
    entries.append(_subj_assemble(gid, 'De Xedaz Rolled Salt-Canvas Slops', 'legs', _subj_trousers(gid, p_slops, ankle_f=0.72), legged=True))

    # 5. FEET: Oiled leather deck boots
    gid = f'marr_{sex}_dockhand_boots'
    entries.append(_subj_assemble(
        gid, 'De Xedaz Oiled Deck Boots', 'feet',
        boots(gid, leathery(P('soot', 0.05, fabric='leather.cuir_bouilli')), p_boot, top=0.40, ease_top=0.022),
    ))

    # 6. BACK: Coiled hawser rope pack on coat-clearing dorsal pad (`clearance=0.052`)
    gid = f'marr_{sex}_dockhand_hawser'
    rgt = np.array([-1.0, 0.0, 0.0], dtype=np.float64)
    up = np.array([0.0, 0.0, 1.0], dtype=np.float64)
    pad, anc = _dorsal_pad(gid, p_bolster, z_off=-0.018, pad_size=(0.22, 0.044, 0.25), clearance=0.052)
    c_coil = anc + BACK_DIR * 0.022
    ring_pts = [c_coil + rgt * (0.095 * math.cos(a)) + up * (0.095 * math.sin(a)) for a in np.linspace(0, 2.0 * math.pi, 17)]
    ring_in = [c_coil + rgt * (0.060 * math.cos(a)) + up * (0.060 * math.sin(a)) + BACK_DIR * 0.008 for a in np.linspace(0, 2.0 * math.pi, 15)]
    parts_b = _mark_rigid_dorsal([
        pad,
        tube(f'{gid}_coil_outer', ring_pts, 0.024, p_rope, n=10, rigid_joint='Spine2'),
        tube(f'{gid}_coil_inner', ring_in, 0.020, p_rope, n=10, rigid_joint='Spine2'),
    ])
    entries.append(_subj_assemble(gid, 'De Xedaz Coiled Hawser Pack', 'back', parts_b))
    return entries


def _build_marr_gardonz_factor(sex):
    entries = []
    p_velvet = P('deepsea', 0.04, [B('bottom', 0.0, 0.022, 'subj_marr_compass', 'gold', 'deepsea')], fabric='cloth.velvet.cut')
    p_coat = P('verdigris', 0.04, [
        B('bottom', 0.0, 0.052, 'subj_marr_compass', 'gold', 'verdigris'),
        B('top', 0.0, 0.024, 'solid', 'sunorange'),
    ], fabric='cloth.brocade.damask')
    p_gold = P('gold', 0.02, fabric='metal.gold')
    p_crimson = P('crimson', 0.04, [B('bottom', 0.0, 0.038, 'subj_marr_compass', 'gold', 'crimson')], fabric='cloth.silk')
    p_breech = P('deepsea', 0.04, fabric=WOOL)
    p_boot = leathery(P('umber', 0.04, [B('top', 0.0, 0.018, 'solid', 'brass')], fabric='leather.polished'))

    # 1. HEAD: Velvet-trimmed cocked tricorn (`f_low=-0.08`, `covers_hair=True`)
    gid = f'marr_{sex}_factor_tricorn'
    entries.append(_subj_assemble(
        gid, 'Gardonz Factor Velvet-Trimmed Tricorn', 'head',
        _cocked_hat(gid, p_velvet, p_velvet, p_gold, style='tricorn'), covers_hair=True,
    ))

    # 2. TORSO: Knee-length (`KNEE - 0.04`, `long=True`) brocade mariner coat + proud capelet + proud crimson sash
    gid = f'marr_{sex}_factor_coat'
    coat = torso_tube(f'{gid}_coat', core.KNEE - 0.04, core.TOP - 0.004, ease=0.023, paint=p_coat,
                      n=44, rows=22, hang_from=core.WAIST, flare=0.085)
    slvs = _subj_sleeves(gid, 'wrist', p_coat, ease=0.017, ease_end=0.009)
    _pre_tuck_and_expand_armscye(coat, slvs)
    capelet = _proud_capelet(f'{gid}_pelerine', p_velvet, [coat] + slvs, width=0.114, drop=0.078, clearance=0.0098)
    sash_parts = _proud_belt(f'{gid}_sash', p_crimson, [coat, capelet], clearance=0.0092)
    parts_t = [coat, _stand_collar(gid, p_coat), capelet, *sash_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Gardonz Factor Sea-Green Brocade Mariner Coat', 'torso', parts_t))

    # 3. GLOVES: Brocade & brass mariner cuffs
    gid = f'marr_{sex}_factor_cuffs'
    entries.append(_subj_assemble(gid, 'Gardonz Factor Brocade Mariner Cuffs', 'gloves', _bracers(gid, p_velvet, p_gold, length_f=0.44)))

    # 4. LEGS: Tailored deep-sea wool breeches
    gid = f'marr_{sex}_factor_breeches'
    entries.append(_subj_assemble(gid, 'Gardonz Factor Mariner Breeches', 'legs', _subj_trousers(gid, p_breech), legged=True))

    # 5. FEET: Brass-buckled deck boots
    gid = f'marr_{sex}_factor_boots'
    entries.append(_subj_assemble(
        gid, 'Gardonz Factor Brass-Buckled Deck Boots', 'feet',
        boots(gid, leathery(P('soot', 0.04, fabric='leather.polished')), p_boot, top=0.44, cuff_paint=p_gold, ease_top=0.022),
    ))

    # 6. BACK: Coat-clearing crimson boat-cape (`stiff=0.88, layer=2, no_conform=True`)
    gid = f'marr_{sex}_factor_cape'
    entries.append(_subj_assemble(
        gid, 'Gardonz Factor Crimson Boat-Cape', 'back',
        [_proud_back_cape(gid, core.CROTCH - 0.08, p_crimson, torso_parts=parts_t)],
    ))
    return entries


def _build_marr_navigator(sex):
    entries = []
    p_oiled = P('deepsea', 0.04, [B('bottom', 0.0, 0.022, 'solid', 'brass')], fabric='cloth.oilskin.tarred_seams')
    p_doublet = P('slate', 0.04, [
        B('bottom', 0.0, 0.034, 'subj_marr_compass', 'brass', 'slate'),
        B('top', 0.0, 0.020, 'solid', 'verdigris'),
    ], fabric='cloth.quilted.diamond')
    p_vbrass = P('verdigris', 0.03, [
        B('top', 0.0, 0.020, 'solid', 'brass'),
        B('bottom', 0.0, 0.052, 'subj_marr_compass', 'brass', 'slate'),
    ], fabric='metal.bronze.verdigris')
    p_brass = P('brass', 0.03, fabric='metal.bronze')
    p_glass = P('amber', 0.02, fabric='glass.moonglass.leaded')
    p_trous = P('slate', 0.04, fabric='cloth.canvas.oiled')
    p_boot = leathery(P('umber', 0.05, fabric='leather.cuir_bouilli'))

    # 1. HEAD: Oiled bicorne w/ brass sextant-loupe (`f_low=-0.08`, `covers_hair=True`)
    gid = f'marr_{sex}_navigator_bicorne'
    entries.append(_subj_assemble(
        gid, 'Navigadarz Oiled Bicorne & Sextant-Loupe', 'head',
        _cocked_hat(gid, p_oiled, p_oiled, p_brass, style='bicorne', loupe_paint=p_glass), covers_hair=True,
    ))

    # 2. TORSO: Single-wall sculpted lamellar verdigris-brass & quilted weather-doublet + proud pauldrons & belt
    gid = f'marr_{sex}_navigator_doublet'
    trunk = _single_wall_cuirass(gid, p_vbrass, trim_paint=p_brass, style='lamellar', ease=0.023)
    slvs = _subj_sleeves(gid, 'wrist', p_doublet, ease=0.017, ease_end=0.009)
    _pre_tuck_and_expand_armscye(trunk, slvs)
    pauld_parts = _proud_pauldrons(gid, p_vbrass, reach=0.30, ease=0.025, push=0.011)
    belt_parts = _proud_belt(f'{gid}_belt', p_boot, [trunk], clearance=0.0092, pouch_paint=p_brass)
    parts_t = [trunk, _stand_collar(gid, p_doublet), *pauld_parts, *belt_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Navigadarz Quilted Weather-Doublet & Brass Scales', 'torso', parts_t))

    # 3. GLOVES: Oiled leather chart-cuffs
    gid = f'marr_{sex}_navigator_cuffs'
    entries.append(_subj_assemble(gid, 'Navigadarz Oiled Leather Chart-Cuffs', 'gloves', _bracers(gid, p_boot, p_brass, length_f=0.46)))

    # 4. LEGS: Slate oilskin sea-trousers
    gid = f'marr_{sex}_navigator_trousers'
    entries.append(_subj_assemble(gid, 'Navigadarz Slate Sea-Trousers', 'legs', _subj_trousers(gid, p_trous), legged=True))

    # 5. FEET: Tarred sea-boots
    gid = f'marr_{sex}_navigator_boots'
    entries.append(_subj_assemble(
        gid, 'Navigadarz Tarred Sea-Boots', 'feet',
        boots(gid, leathery(P('soot', 0.05, fabric='leather.cuir_bouilli')), p_boot, top=0.44, cuff_paint=p_brass, ease_top=0.022),
    ))

    # 6. BACK: Dorsal brass ring-astrolabe seated flush on coat-clearing `_dorsal_pad` (`clearance=0.052`)
    gid = f'marr_{sex}_navigator_astrolabe'
    rgt = np.array([-1.0, 0.0, 0.0], dtype=np.float64)
    up = np.array([0.0, 0.0, 1.0], dtype=np.float64)
    pad, anc = _dorsal_pad(gid, p_boot, z_off=-0.015, pad_size=(0.24, 0.044, 0.25), clearance=0.052)
    c_ast = anc + BACK_DIR * 0.022
    outer_r = [c_ast + rgt * (0.112 * math.cos(a)) + up * (0.112 * math.sin(a)) for a in np.linspace(0, 2.0 * math.pi, 21)]
    inner_r = [c_ast + rgt * (0.070 * math.cos(a)) + up * (0.070 * math.sin(a)) + BACK_DIR * 0.006 for a in np.linspace(0, 2.0 * math.pi, 17)]
    parts_b = _mark_rigid_dorsal([
        pad,
        tube(f'{gid}_ring_outer', outer_r, 0.011, p_brass, n=10, rigid_joint='Spine2'),
        tube(f'{gid}_ring_inner', inner_r, 0.008, p_vbrass, n=10, rigid_joint='Spine2'),
        tube(f'{gid}_alidade', [c_ast - rgt * 0.105 - up * 0.055, c_ast, c_ast + rgt * 0.105 + up * 0.055], 0.007, p_brass, n=8, rigid_joint='Spine2'),
        rosette(f'{gid}_hub', c_ast + BACK_DIR * 0.006, BACK_DIR, rgt, radius=0.024, paint=p_brass, n=12, thick=0.010, rigid_joint='Spine2'),
    ])
    entries.append(_subj_assemble(gid, 'Navigadarz Dorsal Brass Ring-Astrolabe', 'back', parts_b))
    return entries


def _build_marr_classiarius(sex):
    entries = []
    p_bronze = P('verdigris', 0.03, [
        B('top', 0.0, 0.020, 'solid', 'brass'),
        B('bottom', 0.0, 0.046, 'subj_marr_compass', 'brass', 'deepsea'),
    ], fabric='metal.bronze.verdigris')
    p_brass = P('brass', 0.03, [B('bottom', 0.0, 0.022, 'subj_marr_compass', 'gold', 'brass')], fabric='metal.bronze')
    p_shirt = P('cream', 0.05, [], [PN(0.0, 1.0, 'subj_marr_stripe', 'deepsea', 'cream', 0.18)], fabric='cloth.slops.abaca_stripe')
    p_kilt = leathery(P('deepsea', 0.05, [B('bottom', 0.0, 0.024, 'solid', 'brass')],
                        [PN(0.0, 1.0, 'subj_pteruges_strip', 'brass', 'deepsea', 0.16)], fabric='leather.pteruges.studded'))
    p_leather = leathery(P('umber', 0.05, [B('bottom', 0.0, 0.020, 'subj_marr_compass', 'brass', 'umber')], fabric='leather.cuir_bouilli'))
    p_navy = P('deepsea', 0.04, [B('bottom', 0.0, 0.044, 'subj_marr_compass', 'brass', 'deepsea')], fabric=WOOL)
    p_breech = P('deepsea', 0.04, fabric=WOOL)

    # 1. HEAD: Cocked brass-comb morion-tricorn with solid hinged scalloped bronze cheek-guards & lobster-tail nape guard
    gid = f'marr_{sex}_classiarius_helm'
    entries.append(_subj_assemble(
        gid, 'Porta Marr Classiarius Bronze Morion-Tricorn', 'head',
        forged_galea(gid, p_bronze, p_brass, crest_paint=p_brass, brim_w=0.056, cocked=True, cheek_guards=True, neck_guard=True),
        covers_hair=True,
    ))

    # 2. TORSO: Verdigris-brass & cuir-bouilli musculata cuirass + plackart over striped naval sleeves + brass gorget + 3-lame pauldrons + compass belt
    gid = f'marr_{sex}_classiarius_lorica'
    trunk, build_ov = forged_cuirass(gid, p_bronze, trim_paint=p_brass, style='musculata', z_bot=core.WAIST - 0.058, plackart=True, rivets=True)
    slvs = _subj_sleeves(gid, 'elbow', p_shirt, ease=0.017, ease_end=0.012, n=26)
    _pre_tuck_and_expand_armscye(trunk, slvs)
    ov_parts = build_ov(trunk)
    gorget_parts = forged_gorget(f'{gid}_gorget', p_brass, p_bronze, [trunk, *ov_parts], width=0.114, drop=0.084)
    pauld_parts = forged_pauldrons(gid, p_bronze, trim_paint=p_brass, lames=3, haute_piece=False, besagew=True)
    belt_parts = _proud_belt(f'{gid}_belt', p_leather, [trunk, *ov_parts, gorget_parts[-1]], clearance=0.0095, pouch_paint=p_brass)
    parts_t = [trunk, *ov_parts, *gorget_parts, *pauld_parts, *belt_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Porta Marr Classiarius Verdigris-Brass Half-Lorica', 'torso', parts_t))

    # 3. GLOVES: Forged verdigris-brass forearm vambraces & solid winged elbow couters
    gid = f'marr_{sex}_classiarius_vambraces'
    entries.append(_subj_assemble(gid, 'Porta Marr Classiarius Verdigris Vambraces', 'gloves', forged_vambraces(gid, p_bronze, trim_paint=p_brass, couter=True)))

    # 4. LEGS: Sculpted 16-strap naval pteruges war-kilt over navy breeches
    gid = f'marr_{sex}_classiarius_kilt'
    entries.append(_subj_assemble(
        gid, 'Porta Marr Classiarius Naval Pteruges Kilt', 'legs',
        forged_pteruges_skirt(gid, p_kilt, p_breech, metal_trim_paint=p_brass, n_straps=16, with_tassets=False),
        legged=True,
    ))

    # 5. FEET: Verdigris-brass shin ocreae greaves over oiled sea-boots
    gid = f'marr_{sex}_classiarius_caligae'
    entries.append(_subj_assemble(
        gid, 'Porta Marr Classiarius Deck Caligae & Brass Ocreae', 'feet',
        forged_greaves_and_sabatons(gid, p_bronze, trim_paint=p_brass, boot_leather_paint=p_leather, poleyn=False, sabatons=False),
    ))

    # 6. BACK: Coat-clearing navy sagum cloak
    gid = f'marr_{sex}_classiarius_sagum'
    entries.append(_subj_assemble(
        gid, 'Porta Marr Classiarius Navy Sagum Cloak', 'back',
        [_proud_back_cape(gid, core.KNEE + 0.05, p_navy, torso_parts=parts_t)],
    ))
    return entries


def _build_marr_corsair(sex):
    entries = []
    p_black = P('repblack', 0.04, [B('bottom', 0.0, 0.026, 'subj_marr_hooked_sun', 'gold', 'repblack')], fabric='cloth.velvet.cut')
    p_bolero_single = P('repblack', 0.04, [
        B('top', 0.0, 0.022, 'solid', 'gold'),
        B('bottom', 0.0, 0.055, 'solid', 'cream'),
        B('bottom', 0.055, 0.082, 'subj_marr_hooked_sun', 'gold', 'repblack'),
    ], [
        PN(0.43, 0.57, 'solid', 'cream', 'cream', 1.0),
        PN(0.41, 0.43, 'solid', 'gold', 'repblack', 1.0),
        PN(0.57, 0.59, 'solid', 'gold', 'repblack', 1.0),
    ], fabric='cloth.velvet.cut')
    p_gold = P('gold', 0.02, fabric='metal.gold')
    p_brass_emb = P('brass', 0.03, [B('bottom', 0.0, 0.026, 'subj_marr_hooked_sun', 'gold', 'repblack')], fabric='metal.bronze')
    p_crimson = P('crimson', 0.04, [B('bottom', 0.0, 0.026, 'solid', 'gold')], fabric='cloth.silk')
    p_shirt = P('cream', 0.04, fabric='cloth.linen.sea')
    p_leather = leathery(P('umber', 0.05, [B('bottom', 0.0, 0.018, 'solid', 'gold')], fabric='leather.polished'))
    p_breech = P('charcoal', 0.04, fabric=WOOL)

    # 1. HEAD: Plumed swashbuckler hat (`f_low=-0.08`, `covers_hair=True`)
    gid = f'marr_{sex}_corsair_hat'
    entries.append(_subj_assemble(
        gid, 'Hooked-Sun Corsair Plumed Swashbuckler Hat', 'head',
        _cocked_hat(gid, p_black, p_black, p_gold, style='swash', plume_paint=p_crimson), covers_hair=True,
    ))

    # 2. TORSO: Embroidered bolero & sea-linen shirt + asymmetric left solid 2-lame brass pauldron & besagew + pistol-brace + crimson sash
    gid = f'marr_{sex}_corsair_bolero'
    trunk = torso_tube(f'{gid}_trunk', core.TOP - 0.004, core.WAIST - 0.058, ease=0.022, paint=p_bolero_single, n=44)
    slvs = _subj_sleeves(gid, 'wrist', p_shirt, ease=0.0165, ease_end=0.0082, n=28)
    _pre_tuck_and_expand_armscye(trunk, slvs)
    pauld_l = forged_pauldrons(gid, p_brass_emb, trim_paint=p_gold, sides=(L,), lames=2, haute_piece=False, besagew=True)
    brace = _proud_crossed_sash(f'{gid}_pistol_brace', p_leather, [trunk], width=0.062, clearance=0.0095)
    sash_parts = _proud_belt(f'{gid}_sash', p_crimson, [trunk, brace], clearance=0.0092)
    boss_parts = _forged_pectoral_boss(gid, [trunk, brace], p_gold, p_black, radius=0.034)
    parts_t = [trunk, _stand_collar(gid, p_shirt), *pauld_l, brace, *sash_parts, *boss_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Hooked-Sun Corsair Embroidered Bolero & Brass Pauldron', 'torso', parts_t))

    # 3. GLOVES: Embossed brass cuff-vambraces
    gid = f'marr_{sex}_corsair_cuffs'
    entries.append(_subj_assemble(gid, 'Hooked-Sun Corsair Embossed Brass Vambraces', 'gloves', forged_vambraces(gid, p_brass_emb, trim_paint=p_gold, couter=False)))

    # 4. LEGS: Tailored dark breeches
    gid = f'marr_{sex}_corsair_breeches'
    entries.append(_subj_assemble(gid, 'Hooked-Sun Corsair Crimson-Sash Breeches', 'legs', _subj_trousers(gid, p_breech, ease=0.010, ease_end=0.008), legged=True))

    # 5. FEET: Turned-cuff swashbuckler boots
    gid = f'marr_{sex}_corsair_boots'
    entries.append(_subj_assemble(
        gid, 'Hooked-Sun Corsair Turned-Cuff Boots', 'feet',
        boots(gid, leathery(P('soot', 0.04, fabric='leather.polished')), p_leather, top=0.46, cuff_paint=p_crimson, ease_top=0.016),
    ))

    # 6. BACK: Coat-clearing black & gold corsair cape
    gid = f'marr_{sex}_corsair_cape'
    entries.append(_subj_assemble(
        gid, 'Hooked-Sun Corsair Black & Gold Half-Cape', 'back',
        [_proud_back_cape(gid, core.CROTCH - 0.08, p_black, torso_parts=parts_t)],
    ))
    return entries


# ===========================================================================================================
# REGION 3: TALIA (`talia`, 4 TIERS: 20..23)
# ===========================================================================================================
def _build_tal_scholar(sex):
    entries = []
    p_burg = P('wine', 0.04, [B('bottom', 0.0, 0.032, 'subj_talia_loros', 'gold', 'wine')], fabric='cloth.velvet.cut')
    p_gown = P('charcoal', 0.04, [
        B('bottom', 0.0, 0.054, 'subj_talia_loros', 'gold', 'charcoal'),
        B('top', 0.0, 0.024, 'solid', 'wine'),
    ], fabric=WOOL)
    p_fur = P('sable', 0.06, fabric='fur.sable.sheared')
    p_silver = P('silver', 0.02, fabric='metal.steel.brushed')
    p_gold = P('gold', 0.02, fabric='metal.gold')
    p_trous = P('charcoal', 0.04, fabric=WOOL)
    p_shoe = leathery(P('umber', 0.04, [B('top', 0.0, 0.016, 'solid', 'silver')], fabric='leather.polished'))

    # 1. HEAD: Burgundy velvet birretta (`f_low=-0.08`, `covers_hair=True`)
    gid = f'tal_{sex}_scholar_birretta'
    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()
    bowl = _subj_skullcap_crown(f'{gid}_bowl', p_burg, f_brow=0.61, f_low=-0.08, high=1.15, ease=0.019, bulge=0.012)
    cb = crown_band(f'{gid}_band', p_burg, 0.61, 0.73, ease=0.022, flare=0.008, rows=4, n=38)
    p_f, out_f = _ring_pt_along(cb.P[1], fwd)
    s_f = np.cross(up, out_f)
    s_f /= max(np.linalg.norm(s_f), 1e-6)
    parts_h = [
        bowl, cb,
        rosette(f'{gid}_brooch', p_f + out_f * 0.004, out_f, s_f, radius=0.017, paint=p_silver, n=12, thick=0.007, rigid_joint='Head'),
    ]
    entries.append(_subj_assemble(gid, 'University of Talia Velvet Birretta', 'head', parts_h, covers_hair=True))

    # 2. TORSO: Knee-length (`KNEE - 0.04`, `long=True`) jurist gown + proud fur pellegrine + proud burgundy belt
    gid = f'tal_{sex}_scholar_gown'
    gown = torso_tube(f'{gid}_gown', core.KNEE - 0.04, core.TOP - 0.004, ease=0.023, paint=p_gown,
                      n=44, rows=22, hang_from=core.WAIST, flare=0.082)
    slvs = _subj_sleeves(gid, 'wrist', p_gown, ease=0.017, ease_end=0.009)
    _pre_tuck_and_expand_armscye(gown, slvs)
    fur_col = _proud_capelet(f'{gid}_fur_collar', p_fur, [gown] + slvs, width=0.118, drop=0.082, clearance=0.0098)
    belt_parts = _proud_belt(f'{gid}_belt', p_burg, [gown, fur_col], clearance=0.0092)
    parts_t = [gown, _stand_collar(gid, p_burg), fur_col, *belt_parts, *slvs]
    entries.append(_subj_assemble(gid, 'University of Talia Jurist Gown & Fur Pellegrine', 'torso', parts_t))

    # 3. GLOVES: Velvet & silver-trim cuffs
    gid = f'tal_{sex}_scholar_cuffs'
    entries.append(_subj_assemble(gid, 'University of Talia Velvet Jurist Cuffs', 'gloves', _bracers(gid, p_burg, p_silver, length_f=0.42)))

    # 4. LEGS: Charcoal scholar hose
    gid = f'tal_{sex}_scholar_trousers'
    entries.append(_subj_assemble(gid, 'University of Talia Charcoal Hose', 'legs', _subj_trousers(gid, p_trous), legged=True))

    # 5. FEET: Laced highland scholar shoes
    gid = f'tal_{sex}_scholar_shoes'
    entries.append(_subj_assemble(
        gid, 'University of Talia Laced Scholar Shoes', 'feet',
        boots(gid, leathery(P('soot', 0.04, fabric='leather.polished')), p_shoe, top=0.28, cuff_paint=p_silver, ease_top=0.020),
    ))

    # 6. BACK: Chained Keepwell codex satchel on `_dorsal_pad` (`clearance=0.052`)
    gid = f'tal_{sex}_scholar_codex'
    entries.append(_subj_assemble(
        gid, 'University of Talia Chained Keepwell Codex Satchel', 'back',
        _dorsal_pack(gid, p_burg, p_gold, p_shoe, size=(0.175, 0.078, 0.21)),
    ))
    return entries


def _build_tal_toll_baron(sex):
    entries = []
    p_plum = P('plum', 0.04, [
        B('bottom', 0.0, 0.054, 'subj_talia_loros', 'gold', 'plum'),
        B('top', 0.0, 0.025, 'solid', 'gold'),
    ], fabric='cloth.velvet.cut')
    p_fur = P('sable', 0.06, fabric='fur.sable.sheared')
    p_gold = P('gold', 0.02, fabric='metal.gold')
    p_niello = P('charcoal', 0.03, [], [PN(0.0, 1.0, 'subj_talia_damascene', 'gold', 'charcoal', 0.16)], fabric='metal.steel')
    p_orange = P('sunorange', 0.04, [
        B('bottom', 0.0, 0.050, 'subj_talia_loros', 'gold', 'sunorange'),
        B('top', 0.0, 0.024, 'solid', 'snowleopard'),
    ], fabric='cloth.silk')
    p_cream = P('cream', 0.04, fabric=WOOL)
    p_boot = leathery(P('wine', 0.04, [B('top', 0.0, 0.020, 'solid', 'gold')], fabric='leather.polished'))

    # 1. HEAD: Sable-trimmed brocade crown-hat (`f_low=-0.08`, `covers_hair=True`)
    gid = f'tal_{sex}_baron_hat'
    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()
    bowl = _subj_skullcap_crown(f'{gid}_bowl', p_plum, f_brow=0.61, f_low=-0.08, high=1.16, ease=0.019, bulge=0.014)
    fur_rim = crown_band(f'{gid}_sable_rim', p_fur, 0.61, 0.74, ease=0.023, flare=0.008, rows=5, n=38)
    p_f, out_f = _ring_pt_along(fur_rim.P[2], fwd)
    s_f = np.cross(up, out_f)
    s_f /= max(np.linalg.norm(s_f), 1e-6)
    parts_h = [
        bowl, fur_rim,
        rosette(f'{gid}_badge', p_f + out_f * 0.004, out_f, s_f, radius=0.019, paint=p_gold, n=12, thick=0.008, rigid_joint='Head'),
    ]
    entries.append(_subj_assemble(gid, 'Talia Toll-Baron Sable-Trimmed Crown-Hat', 'head', parts_h, covers_hair=True))

    # 2. TORSO: Knee-length (`KNEE - 0.04`, `long=True`) plum-velvet dalmatica + proud niello collar + proud gold belt
    gid = f'tal_{sex}_baron_dalmatica'
    dalm = torso_tube(f'{gid}_dalmatica', core.KNEE - 0.04, core.TOP - 0.004, ease=0.023, paint=p_plum,
                      n=44, rows=22, hang_from=core.WAIST, flare=0.085)
    slvs = _subj_sleeves(gid, 'wrist', p_plum, ease=0.017, ease_end=0.009)
    _pre_tuck_and_expand_armscye(dalm, slvs)
    niello_col = _proud_capelet(f'{gid}_niello_collar', p_niello, [dalm] + slvs, width=0.114, drop=0.076, clearance=0.0098)
    belt_parts = _proud_belt(f'{gid}_belt', p_gold, [dalm, niello_col], clearance=0.0092)
    boss_parts = _proud_pectoral_boss(gid, [dalm, niello_col], p_gold, p_niello, radius=0.040)
    parts_t = [dalm, _stand_collar(gid, p_gold), niello_col, *belt_parts, *boss_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Talia Toll-Baron Plum-Velvet & Niello Dalmatica', 'torso', parts_t))

    # 3. GLOVES: Gilded filigree cuffs
    gid = f'tal_{sex}_baron_cuffs'
    entries.append(_subj_assemble(gid, 'Talia Toll-Baron Gilded Filigree Cuffs', 'gloves', _bracers(gid, p_plum, p_gold, length_f=0.44)))

    # 4. LEGS: Tailored cream aristocratic breeches
    gid = f'tal_{sex}_baron_breeches'
    entries.append(_subj_assemble(gid, 'Talia Toll-Baron Tailored Breeches', 'legs', _subj_trousers(gid, p_cream), legged=True))

    # 5. FEET: Gilded wine-leather dress boots
    gid = f'tal_{sex}_baron_boots'
    entries.append(_subj_assemble(
        gid, 'Talia Toll-Baron Gilded Dress Boots', 'feet',
        boots(gid, leathery(P('umber', 0.04, fabric='leather.polished')), p_boot, top=0.44, cuff_paint=p_gold, ease_top=0.022),
    ))

    # 6. BACK: Coat-clearing lynx-trimmed paludamentum
    gid = f'tal_{sex}_baron_mantle'
    entries.append(_subj_assemble(
        gid, 'Talia Toll-Baron Lynx-Trimmed Paludamentum', 'back',
        [_proud_back_cape(gid, core.KNEE + 0.04, p_orange, torso_parts=parts_t)],
    ))
    return entries


def _build_tal_pass_guard(sex):
    entries = []
    p_blued = P('deepsea', 0.03, [
        B('top', 0.0, 0.020, 'solid', 'gold'),
        B('bottom', 0.0, 0.044, 'subj_talia_loros', 'gold', 'wine'),
    ], [PN(0.0, 1.0, 'subj_talia_damascene', 'gold', 'deepsea', 0.22)], fabric='metal.steel')
    p_gold = P('gold', 0.02, fabric='metal.gold')
    p_plume = P('sunorange', 0.04, [B('top', 0.0, 0.032, 'solid', 'cream')], fabric='plumage.feathers.raptor')
    p_burg = P('wine', 0.04, [B('bottom', 0.0, 0.030, 'subj_talia_loros', 'gold', 'wine')], fabric='cloth.velvet.cut')
    p_kilt = leathery(P('wine', 0.04, [B('bottom', 0.0, 0.028, 'solid', 'gold')],
                        [PN(0.0, 1.0, 'subj_pteruges_strip', 'gold', 'wine', 0.16)], fabric='leather.pteruges.studded'))
    p_cream = P('cream', 0.04, fabric=WOOL)
    p_boot = leathery(P('wine', 0.04, fabric='leather.polished'))

    # 1. HEAD: Blued-steel & gilded Attic galea w/ solid bucculae, lobster-tail nape guard, scrolled brow peak & plume
    gid = f'tal_{sex}_pass_galea'
    entries.append(_subj_assemble(
        gid, 'Talia Pass-Guard Blued-Steel Attic Galea', 'head',
        forged_galea(gid, p_blued, p_gold, crest_paint=p_plume, cheek_guards=True, neck_guard=True, brow_peak=True),
        covers_hair=True,
    ))

    # 2. TORSO: Globose fluted blued-steel cuirass + cusped plackart + gilded gorget + 4-lame pauldrons/haute-piece/besagew + belt + Sun & Giant boss
    gid = f'tal_{sex}_pass_squamata'
    trunk, build_ov = forged_cuirass(gid, p_blued, trim_paint=p_gold, style='talia_plate', z_bot=core.WAIST - 0.058, plackart=True, rivets=True)
    slvs = _subj_sleeves(gid, 'wrist', p_burg, ease=0.0165, ease_end=0.0082, n=28)
    _pre_tuck_and_expand_armscye(trunk, slvs)
    ov_parts = build_ov(trunk)
    gorget_parts = forged_gorget(f'{gid}_gorget', p_gold, p_blued, [trunk, *ov_parts], width=0.116, drop=0.086)
    pauld_parts = forged_pauldrons(gid, p_blued, trim_paint=p_gold, lames=4, haute_piece=True, besagew=True)
    belt_parts = _proud_belt(f'{gid}_belt', p_gold, [trunk, *ov_parts, gorget_parts[-1]], clearance=0.0095)
    boss_parts = _forged_pectoral_boss(gid, [trunk, *ov_parts, gorget_parts[-1]], p_gold, p_blued, radius=0.042)
    parts_t = [trunk, *ov_parts, *gorget_parts, *pauld_parts, *belt_parts, *boss_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Talia Pass-Guard Damascened Plate Cuirass', 'torso', parts_t))

    # 3. GLOVES: Articulated hourglass-cuff blued/gold plate gauntlets & solid winged elbow couters
    gid = f'tal_{sex}_pass_vambraces'
    entries.append(_subj_assemble(
        gid, 'Talia Pass-Guard Gilded Plate Gauntlets', 'gloves',
        forged_plate_gauntlets(gid, p_blued, p_gold, finger_paint=p_burg, couter=True),
    ))

    # 4. LEGS: 3D burgundy velvet 16-strap pteruges + solid 3-lame blued/gold thigh tassets
    gid = f'tal_{sex}_pass_pteruges'
    entries.append(_subj_assemble(
        gid, 'Talia Pass-Guard Velvet Pteruges & Blued Tassets', 'legs',
        forged_pteruges_skirt(gid, p_kilt, p_cream, metal_trim_paint=p_gold, n_straps=16, with_tassets=True, tasset_paint=p_blued),
        legged=True,
    ))

    # 5. FEET: Anatomical gilded acanthus greaves, solid winged knee poleyns & laminated sabatons
    gid = f'tal_{sex}_pass_greaves'
    entries.append(_subj_assemble(
        gid, 'Talia Pass-Guard Gilded Greaves & Sabatons', 'feet',
        forged_greaves_and_sabatons(gid, p_blued, trim_paint=p_gold, boot_leather_paint=p_boot, poleyn=True, sabatons=True),
    ))

    # 6. BACK: Coat-clearing burgundy pass-guard cloak
    gid = f'tal_{sex}_pass_cloak'
    entries.append(_subj_assemble(
        gid, 'Talia Pass-Guard Burgundy Cloak', 'back',
        [_proud_back_cape(gid, core.KNEE + 0.04, p_burg, torso_parts=parts_t)],
    ))
    return entries


def _build_tal_highland_auxilia(sex):
    entries = []
    p_steel = P('steel', 0.03, [
        B('top', 0.0, 0.020, 'solid', 'silver'),
        B('bottom', 0.0, 0.052, 'subj_talia_loros', 'silver', 'loden'),
    ], [PN(0.0, 1.0, 'subj_talia_damascene', 'silver', 'steel', 0.20)], fabric='metal.steel.brushed')
    p_silver = P('silver', 0.02, fabric='metal.steel.brushed')
    p_wolf = P('fur', 0.06, fabric='fur.wolf')
    p_ram = P('snowleopard', 0.06, [B('bottom', 0.0, 0.030, 'subj_talia_loros', 'gold', 'snowleopard')], fabric='fur.wolf')
    p_coat = P('loden', 0.05, [B('bottom', 0.0, 0.028, 'subj_talia_loros', 'silver', 'loden')], fabric='cloth.quilted.diamond')
    p_braccae = P('heather', 0.05, fabric='cloth.wool.fulled')
    p_boot = leathery(P('umber', 0.05, fabric='leather.cuir_bouilli'))

    # 1. HEAD: Silver-inlaid fur-trimmed forged spangenhelm (`f_low=-0.09`, `covers_hair=True`)
    gid = f'tal_{sex}_auxilia_spangenhelm'
    entries.append(_subj_assemble(
        gid, 'Talia Highland Auxilia Fur-Trimmed Spangenhelm', 'head',
        forged_galea(gid, p_steel, p_silver, crest_paint=None, cheek_guards=True, neck_guard=True, fur_band_paint=p_wolf),
        covers_hair=True,
    ))

    # 2. TORSO: Forged steel/silver musculata cuirass + quilted loden sleeves + wolf-fur capelet + 3-lame pauldrons + belt + silver boss
    gid = f'tal_{sex}_auxilia_coat'
    trunk, build_ov = forged_cuirass(gid, p_steel, trim_paint=p_silver, style='musculata', z_bot=core.WAIST - 0.058, plackart=False, rivets=True)
    slvs = _subj_sleeves(gid, 'wrist', p_coat, ease=0.0165, ease_end=0.0082, n=28)
    _pre_tuck_and_expand_armscye(trunk, slvs)
    ov_parts = build_ov(trunk)
    pelt = _proud_capelet(f'{gid}_wolf_collar', p_wolf, [trunk, *ov_parts], width=0.114, drop=0.078, clearance=0.0100)
    pauld_parts = forged_pauldrons(gid, p_steel, trim_paint=p_silver, lames=3, haute_piece=True, besagew=False)
    belt_parts = _proud_belt(f'{gid}_belt', p_boot, [trunk, *ov_parts, pelt], clearance=0.0095, pouch_paint=p_silver)
    boss_parts = _forged_pectoral_boss(gid, [trunk, *ov_parts, pelt], p_silver, p_steel, radius=0.044)
    parts_t = [trunk, _stand_collar(gid, p_coat), *ov_parts, pelt, *pauld_parts, *belt_parts, *boss_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Talia Highland Auxilia Damascened Mirror-Pectoral & Coat', 'torso', parts_t))

    # 3. GLOVES: Forged steel & silver-inlaid forearm vambraces w/ solid winged elbow couters
    gid = f'tal_{sex}_auxilia_bracers'
    entries.append(_subj_assemble(gid, 'Talia Highland Auxilia Damascened Vambraces', 'gloves', forged_vambraces(gid, p_steel, trim_paint=p_silver, couter=True)))

    # 4. LEGS: Highland wool braccae + solid 2-lame steel/silver thigh tassets
    gid = f'tal_{sex}_auxilia_braccae'
    parts_l = [
        *_subj_trousers(gid, p_braccae, ease=0.010, ease_end=0.008),
        *forged_tassets(gid, p_steel, trim_paint=p_silver, lames=2, ease=0.024),
    ]
    entries.append(_subj_assemble(gid, 'Talia Highland Wool Braccae & Tassets', 'legs', parts_l, legged=True))

    # 5. FEET: Forged steel shin greaves & knee poleyns over mountain leather boots
    gid = f'tal_{sex}_auxilia_boots'
    entries.append(_subj_assemble(
        gid, 'Talia Highland Greaves & Mountain Boots', 'feet',
        forged_greaves_and_sabatons(gid, p_steel, trim_paint=p_silver, boot_leather_paint=p_boot, poleyn=True, sabatons=False),
    ))

    # 6. BACK: Coat-clearing ram-pelt highland sagum
    gid = f'tal_{sex}_auxilia_sagum'
    entries.append(_subj_assemble(
        gid, 'Talia Highland Ram-Pelt Sagum', 'back',
        [_proud_back_cape(gid, core.CROTCH - 0.08, p_ram, torso_parts=parts_t)],
    ))
    return entries


def _build_tal_cataphract(sex):
    entries = []
    p_blued = P('charcoal', 0.025, [
        B('top', 0.0, 0.022, 'solid', 'gold'),
        B('bottom', 0.0, 0.046, 'subj_talia_loros', 'gold', 'deepsea'),
    ], [PN(0.0, 1.0, 'subj_talia_damascene', 'gold', 'deepsea', 0.24)], fabric='metal.steel')
    p_gold = P('gold', 0.02, fabric='metal.gold')
    p_gold_dam = P('gold', 0.02, [B('bottom', 0.0, 0.028, 'subj_talia_damascene', 'gold', 'charcoal')], fabric='metal.gold')
    p_plume = P('sunorange', 0.04, [B('top', 0.0, 0.036, 'solid', 'cream')], fabric='plumage.feathers.raptor')
    p_burg = P('wine', 0.04, [B('bottom', 0.0, 0.040, 'subj_talia_loros', 'gold', 'wine')], fabric='cloth.velvet.cut')
    p_kilt = leathery(P('wine', 0.04, [B('bottom', 0.0, 0.030, 'solid', 'gold')],
                        [PN(0.0, 1.0, 'subj_pteruges_strip', 'gold', 'wine', 0.16)], fabric='leather.pteruges.studded'))
    p_cream = P('cream', 0.04, fabric=WOOL)
    p_boot = leathery(P('wine', 0.04, fabric='leather.polished'))

    # 1. HEAD: Enclosed houndskull-armet bellows visor inlaid in gold + lobster-tail nape guard + tall sun-orange/cream plume
    gid = f'tal_{sex}_cataphract_armet'
    entries.append(_subj_assemble(
        gid, 'Talia Cataphract Damascened Bellows-Visor Armet', 'head',
        forged_galea(gid, p_blued, p_gold, crest_paint=p_plume, transverse=False,
                     visor_style='knight_bellows', visor_paint=p_gold, neck_guard=True),
        covers_hair=True, covers_face=True,
    ))

    # 2. TORSO: Keel-fluted blued-niello & gold talia_plate cuirass + cusped plackart + gilded gorget + 5-piece pauldrons/haute-piece/besagews + Sun & Giant boss
    gid = f'tal_{sex}_cataphract_cuirass'
    trunk, build_ov = forged_cuirass(gid, p_blued, trim_paint=p_gold, style='talia_plate',
                                     z_bot=core.WAIST - 0.058, keel=0.020, plackart=True, rivets=True)
    slvs = _subj_sleeves(gid, 'wrist', p_burg, ease=0.0165, ease_end=0.0082, n=28)
    _pre_tuck_and_expand_armscye(trunk, slvs)
    ov_parts = build_ov(trunk)
    gorget_parts = forged_gorget(f'{gid}_gorget', p_gold, p_blued, [trunk, *ov_parts], width=0.118, drop=0.088)
    pauld_parts = forged_pauldrons(gid, p_blued, trim_paint=p_gold, lames=4, haute_piece=True, besagew=True)
    belt_parts = _proud_belt(f'{gid}_belt', p_gold, [trunk, *ov_parts, gorget_parts[-1]], clearance=0.0095)
    boss_parts = _forged_pectoral_boss(gid, [trunk, *ov_parts, gorget_parts[-1]], p_gold, p_blued, radius=0.045)
    parts_t = [trunk, *ov_parts, *gorget_parts, *pauld_parts, *belt_parts, *boss_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Talia Cataphract Damascened Full-Plate Cuirass', 'torso', parts_t))

    # 3. GLOVES: Gilded & blued articulated plate gauntlets w/ knuckle gadlings & solid winged elbow couters
    gid = f'tal_{sex}_cataphract_gauntlets'
    entries.append(_subj_assemble(
        gid, 'Talia Cataphract Gilded Plate Gauntlets', 'gloves',
        forged_plate_gauntlets(gid, p_gold, p_blued, finger_paint=p_burg, couter=True),
    ))

    # 4. LEGS: Heavy gilded-and-blued fluted thigh tassets over 16-strap burgundy velvet pteruges & cream hose
    gid = f'tal_{sex}_cataphract_tassets'
    entries.append(_subj_assemble(
        gid, 'Talia Cataphract Gilded Tassets & Velvet Pteruges', 'legs',
        forged_pteruges_skirt(gid, p_kilt, p_cream, metal_trim_paint=p_blued, n_straps=16, with_tassets=True, tasset_paint=p_gold_dam),
        legged=True,
    ))

    # 5. FEET: Full gilded anatomical greaves, solid winged knee poleyns & articulated steel sabatons
    gid = f'tal_{sex}_cataphract_sabatons'
    entries.append(_subj_assemble(
        gid, 'Talia Cataphract Gilded Greaves & Sabatons', 'feet',
        forged_greaves_and_sabatons(gid, p_gold, trim_paint=p_blued, boot_leather_paint=p_boot, poleyn=True, sabatons=True),
    ))

    # 6. BACK: Coat-clearing burgundy velvet & gold loros cataphract mantle
    gid = f'tal_{sex}_cataphract_mantle'
    entries.append(_subj_assemble(
        gid, 'Talia Cataphract Burgundy Velvet Mantle', 'back',
        [_proud_back_cape(gid, core.KNEE - 0.02, p_burg, torso_parts=parts_t)],
    ))
    return entries


# ===========================================================================================================
# REGION 4: PYLON (`pylon`, 4 TIERS: 24..27)
# ===========================================================================================================
def _build_pyl_salvager(sex):
    entries = []
    p_wrap = P('rustred', 0.05, [B('bottom', 0.0, 0.022, 'solid', 'ochre')], fabric=COTTON)
    p_brass = P('brass', 0.03, fabric='metal.bronze')
    p_amber = P('amber', 0.02, fabric='glass.moonglass.leaded')
    p_tarp = P('dunesand', 0.06, [B('bottom', 0.0, 0.024, 'subj_pylon_caution', 'sunorange', 'dunesand')], fabric='cloth.canvas.oiled')
    p_tire_vest = leathery(P('charcoal', 0.06, [
        B('top', 0.0, 0.022, 'solid', 'rustred'),
        B('bottom', 0.0, 0.052, 'subj_pylon_caution', 'sunorange', 'dunesand'),
    ], [PN(0.0, 1.0, 'subj_pylon_tread', 'iron', 'charcoal', 0.20)], fabric='rubber.tyre'))
    p_tire = leathery(P('charcoal', 0.06, [], [PN(0.0, 1.0, 'subj_pylon_tread', 'iron', 'charcoal', 0.20)], fabric='rubber.tyre'))
    p_hex = P('ancient', 0.04, [], [PN(0.0, 1.0, 'subj_pylon_hex_grille', 'rust', 'ancient', 0.16)], fabric='armor.salvage.tread_plate')
    p_cargo = P('ochre', 0.05, fabric='cloth.canvas.duck.army')
    p_copper = P('copper', 0.03, fabric='metal.bronze')
    p_boot = leathery(P('umber', 0.05, fabric='rubber.tyre'))

    # 1. HEAD: Desert wrap coif (`f_low=-0.08`, zero collar bleed) + brass welding goggles
    gid = f'pyl_{sex}_salvager_wrap'
    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()
    coif = _subj_skullcap_crown(f'{gid}_coif', p_wrap, f_brow=0.61, f_low=-0.08, high=1.14, ease=0.019, bulge=0.010)
    cb = crown_band(f'{gid}_strap', p_boot, 0.61, 0.69, ease=0.022, rows=4, n=38)
    parts_h = [coif, cb]
    for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
        p_g, out_g = _ring_pt_along(cb.P[1], fwd * 0.90 + rgt * (sgn * 0.42))
        s_g = np.cross(up, out_g)
        s_g /= max(np.linalg.norm(s_g), 1e-6)
        parts_h.append(rosette(f'{gid}_gog_rim_{tag}', p_g + out_g * 0.004, out_g, s_g, radius=0.019, paint=p_brass, n=12, thick=0.008, rigid_joint='Head'))
        parts_h.append(rosette(f'{gid}_gog_lens_{tag}', p_g + out_g * 0.008, out_g, s_g, radius=0.014, paint=p_amber, n=12, thick=0.006, rigid_joint='Head'))
    entries.append(_subj_assemble(gid, 'Pylon Salvager Desert Wrap & Welding Goggles', 'head', parts_h, covers_hair=True))

    # 2. TORSO: Single-wall tire-tread & caution-tarp vest + proud hex left pauldron + proud 52-col belt
    gid = f'pyl_{sex}_salvager_vest'
    trunk = torso_tube(f'{gid}_trunk', core.TOP - 0.004, core.WAIST - 0.055, ease=0.022, paint=p_tire_vest, n=44)
    slvs = _subj_sleeves(gid, 'gauntlet', p_tarp, ease=0.017, ease_end=0.009)
    _pre_tuck_and_expand_armscye(trunk, slvs)
    pauld_l = _proud_pauldron(gid, L, p_hex, reach=0.32, ease=0.026, push=0.011)
    pauld_r = _proud_pauldron(gid, R, p_tire, reach=0.24, ease=0.024, push=0.010)
    belt_parts = _proud_belt(f'{gid}_belt', p_boot, [trunk], clearance=0.0092, pouch_paint=p_brass)
    parts_t = [trunk, _stand_collar(gid, p_tarp), pauld_l, pauld_r, *belt_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Pylon Salvager Tire-Tread Vest & Hex Pauldron', 'torso', parts_t))

    # 3. GLOVES: Wrist-sealed heavy salvage work gloves
    gid = f'pyl_{sex}_salvager_gloves'
    entries.append(_subj_assemble(
        gid, 'Pylon Salvager Heavy Work Gloves', 'gloves',
        _sealed_full_gloves(gid, p_tire, p_boot, finger_paint=p_brass, f0=0.50, ease=0.018),
    ))

    # 4. LEGS: Dusty ochre cargo trousers
    gid = f'pyl_{sex}_salvager_trousers'
    entries.append(_subj_assemble(gid, 'Pylon Salvager Dusty Cargo Trousers', 'legs', _subj_trousers(gid, p_cargo), legged=True))

    # 5. FEET: Tire-soled salvage boots
    gid = f'pyl_{sex}_salvager_boots'
    entries.append(_subj_assemble(
        gid, 'Pylon Salvager Tire-Soled Boots', 'feet',
        boots(gid, p_tire, p_boot, top=0.42, cuff_paint=p_copper, ease_top=0.022),
    ))

    # 6. BACK: Copper condenser-rig pack on `_dorsal_pad` (`clearance=0.052`)
    gid = f'pyl_{sex}_salvager_condenser'
    entries.append(_subj_assemble(
        gid, 'Pylon Salvager Copper Condenser-Rig Pack', 'back',
        _dorsal_pack(gid, p_copper, p_brass, p_tire, size=(0.185, 0.085, 0.22), bedroll_paint=p_wrap, canisters=True),
    ))
    return entries


def _build_pyl_conduit_warden(sex):
    entries = []
    p_tin = P('silver', 0.05, [B('bottom', 0.0, 0.020, 'solid', 'rust')], fabric='metal.tin.patchwork')
    p_duster = P('dunesand', 0.05, [
        B('bottom', 0.0, 0.052, 'subj_pylon_caution', 'sunorange', 'dunesand'),
        B('top', 0.0, 0.022, 'solid', 'rust'),
    ], fabric='cloth.canvas.duck.army')
    p_brass = P('brass', 0.03, fabric='metal.bronze')
    p_copper = P('copper', 0.03, fabric='metal.bronze')
    p_enamel = P('sunorange', 0.04, [], [PN(0.0, 1.0, 'subj_pylon_caution', 'cream', 'sunorange', 0.16)], fabric='armor.salvage.tread_plate')
    p_trous = P('duneumber', 0.05, fabric=COTTON)
    p_boot = leathery(P('saddle', 0.05, fabric='leather.cuir_bouilli'))

    # 1. HEAD: Corrugated-tin sun-hat (`f_low=-0.08`, `covers_hair=True`, clear front eyeline)
    gid = f'pyl_{sex}_warden_hat'
    bowl = _subj_skullcap_crown(f'{gid}_bowl', p_tin, f_brow=0.61, f_low=-0.08, high=1.14, ease=0.019)
    br = brim(f'{gid}_brim', 0.62, 0.105, p_tin, ease=0.020, rows=6, n=38, droop=0.014)
    cb = crown_band(f'{gid}_band', p_boot, 0.61, 0.69, ease=0.022, rows=3, n=38)
    entries.append(_subj_assemble(gid, 'Pylon Conduit Warden Tin Sun-Hat & Dust-Veil', 'head', [bowl, br, cb], covers_hair=True))

    # 2. TORSO: Knee-length (`KNEE - 0.04`, `long=True`) duster-dalmatica + proud enamel pauldrons + meter boss + belt
    gid = f'pyl_{sex}_warden_duster'
    duster = torso_tube(f'{gid}_duster', core.KNEE - 0.04, core.TOP - 0.004, ease=0.023, paint=p_duster,
                        n=44, rows=22, hang_from=core.WAIST, flare=0.084)
    slvs = _subj_sleeves(gid, 'wrist', p_duster, ease=0.017, ease_end=0.009)
    _pre_tuck_and_expand_armscye(duster, slvs)
    pauld_parts = _proud_pauldrons(gid, p_enamel, reach=0.30, ease=0.025, push=0.011)
    belt_parts = _proud_belt(f'{gid}_belt', p_boot, [duster], clearance=0.0092, pouch_paint=p_brass)
    boss_parts = _proud_pectoral_boss(gid, [duster], p_brass, p_enamel, radius=0.044)
    parts_t = [duster, _stand_collar(gid, p_duster), *pauld_parts, *belt_parts, *boss_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Pylon Conduit Warden Duster-Dalmatica & Meter Manifold', 'torso', parts_t))

    # 3. GLOVES: Leather & brass gauge-cuffs
    gid = f'pyl_{sex}_warden_cuffs'
    entries.append(_subj_assemble(gid, 'Pylon Conduit Warden Gauge-Cuffs', 'gloves', _bracers(gid, p_boot, p_brass, length_f=0.45)))

    # 4. LEGS: Desert wrap trousers
    gid = f'pyl_{sex}_warden_trousers'
    entries.append(_subj_assemble(gid, 'Pylon Conduit Warden Wrap Trousers', 'legs', _subj_trousers(gid, p_trous), legged=True))

    # 5. FEET: Desert patrol boots
    gid = f'pyl_{sex}_warden_boots'
    entries.append(_subj_assemble(
        gid, 'Pylon Conduit Warden Desert Boots', 'feet',
        boots(gid, leathery(P('umber', 0.05, fabric='leather.cuir_bouilli')), p_boot, top=0.42, wraps=2, wrap_paint=p_brass, ease_top=0.022),
    ))

    # 6. BACK: Copper ration tank pack on `_dorsal_pad` (`clearance=0.052`)
    gid = f'pyl_{sex}_warden_tank'
    entries.append(_subj_assemble(
        gid, 'Pylon Conduit Warden Copper Ration Tank', 'back',
        _dorsal_pack(gid, p_copper, p_brass, p_boot, size=(0.18, 0.088, 0.23), canisters=True),
    ))
    return entries


def _build_pyl_decurion_guard(sex):
    entries = []
    p_sign = P('sunorange', 0.04, [
        B('top', 0.0, 0.020, 'solid', 'iron'),
        B('bottom', 0.0, 0.046, 'solid', 'rustred'),
    ], [PN(0.0, 1.0, 'subj_pylon_caution', 'cream', 'sunorange', 0.18)], fabric='armor.salvage.tread_plate')
    p_tread = P('iron', 0.04, [B('bottom', 0.0, 0.024, 'solid', 'sunorange')],
                [PN(0.0, 1.0, 'subj_pylon_tread', 'silver', 'iron', 0.18)], fabric='armor.salvage.tread_plate')
    p_rust = P('rustred', 0.05, [B('bottom', 0.0, 0.020, 'solid', 'brass')], fabric='metal.iron')
    p_iron = P('iron', 0.04, fabric='metal.iron')
    p_amber = P('amber', 0.02, fabric='glass.moonglass.leaded')
    p_tire = leathery(P('charcoal', 0.06, [B('bottom', 0.0, 0.022, 'solid', 'sunorange')],
                        [PN(0.0, 1.0, 'subj_pteruges_strip', 'sunorange', 'charcoal', 0.16)], fabric='rubber.tyre'))
    p_sub = P('rustred', 0.05, fabric='cloth.quilted.diamond')
    p_wrap = P('dunesand', 0.05, fabric=COTTON)
    p_boot = leathery(P('umber', 0.05, fabric='rubber.tyre'))

    # 1. HEAD: Forged scrap-iron galea w/ amber welding goggles, solid cheek-plates, lobster-tail nape guard & cog-iron crest
    gid = f'pyl_{sex}_decurion_galea'
    entries.append(_subj_assemble(
        gid, 'Pylon Decurion Guard Welder Galea', 'head',
        forged_galea(gid, p_rust, p_iron, crest_paint=p_iron, cheek_guards=True, squared_cheeks=True,
                     neck_guard=True, brow_peak=False, goggles_lens_paint=p_amber),
        covers_hair=True,
    ))

    # 2. TORSO: 7-hoop 3D stepped highway-sign & red-oxide segmentata cuirass + sports-pad sleeves + riveted scrap gorget + 3-lame treadplate pauldrons + pouch belt
    gid = f'pyl_{sex}_decurion_lorica'
    trunk, build_ov = forged_cuirass(gid, p_sign, trim_paint=p_iron, style='segmentata', z_bot=core.WAIST - 0.058, plackart=False, rivets=True)
    slvs = _subj_sleeves(gid, 'wrist', p_sub, ease=0.0165, ease_end=0.0082, n=28)
    _pre_tuck_and_expand_armscye(trunk, slvs)
    ov_parts = build_ov(trunk)
    gorget_parts = forged_gorget(f'{gid}_gorget', p_iron, p_rust, [trunk, *ov_parts], width=0.114, drop=0.084)
    pauld_parts = forged_pauldrons(gid, p_tread, trim_paint=p_sign, lames=3, haute_piece=True, besagew=False)
    belt_parts = _proud_belt(f'{gid}_belt', p_tire, [trunk, *ov_parts, gorget_parts[-1]], clearance=0.0095, pouch_paint=p_iron)
    parts_t = [trunk, *ov_parts, *gorget_parts, *pauld_parts, *belt_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Pylon Decurion Highway-Sign Lorica Segmentata', 'torso', parts_t))

    # 3. GLOVES: Laminated Roman manica forearm cannons & solid winged elbow couters
    gid = f'pyl_{sex}_decurion_gauntlets'
    entries.append(_subj_assemble(
        gid, 'Pylon Decurion Laminated Manica Vambraces', 'gloves',
        forged_vambraces(gid, p_iron, trim_paint=p_rust, couter=True, laminated_manica=True),
    ))

    # 4. LEGS: Tire-tread 14-strap pteruges + salvaged road-sign solid 3-lame thigh tassets
    gid = f'pyl_{sex}_decurion_pteruges'
    entries.append(_subj_assemble(
        gid, 'Pylon Decurion Tire-Tread Pteruges & Sign Tassets', 'legs',
        forged_pteruges_skirt(gid, p_tire, p_wrap, metal_trim_paint=p_iron, n_straps=14, with_tassets=True, tasset_paint=p_sign),
        legged=True,
    ))

    # 5. FEET: Scrap-steel shin greaves & knee poleyns over tire-soled boots
    gid = f'pyl_{sex}_decurion_caligae'
    entries.append(_subj_assemble(
        gid, 'Pylon Decurion Scrap-Steel Greaves & Tire Boots', 'feet',
        forged_greaves_and_sabatons(gid, p_iron, trim_paint=p_rust, boot_leather_paint=p_boot, poleyn=True, sabatons=False),
    ))

    # 6. BACK: Salvage legionary marching pack on `_dorsal_pad` (`clearance=0.052`)
    gid = f'pyl_{sex}_decurion_pack'
    entries.append(_subj_assemble(
        gid, 'Pylon Decurion Salvage Marching Pack', 'back',
        _dorsal_pack(gid, p_sign, p_iron, p_tire, size=(0.185, 0.082, 0.21), bedroll_paint=p_wrap),
    ))
    return entries


def _build_pyl_dust_vexillarius(sex):
    entries = []
    p_hide = P('sand', 0.06, fabric='fur.wolf')
    p_bronze = P('bronze', 0.04, fabric='metal.bronze')
    p_amber = P('amber', 0.02, fabric='glass.moonglass.leaded')
    p_grille = P('iron', 0.04, [
        B('top', 0.0, 0.020, 'solid', 'bronze'),
        B('bottom', 0.0, 0.050, 'subj_pylon_caution', 'cream', 'ochre'),
    ], [PN(0.0, 1.0, 'subj_pylon_hex_grille', 'bronze', 'iron', 0.16)], fabric='armor.salvage.tread_plate')
    p_ochre = P('ochre', 0.05, [B('bottom', 0.0, 0.024, 'subj_pylon_caution', 'cream', 'ochre')], fabric=COTTON)
    p_leather = leathery(P('saddle', 0.05, fabric='leather.cuir_bouilli'))
    p_iron = P('iron', 0.04, fabric='metal.iron')

    # 1. HEAD: Amber-goggle desert forged galea w/ hide fur band, solid scrap-bronze cheek-guards & nape guard
    gid = f'pyl_{sex}_vexil_helm'
    entries.append(_subj_assemble(
        gid, 'Pylon Dust-Vexillarius Hide-Hooded Galea', 'head',
        forged_galea(gid, p_bronze, p_iron, crest_paint=None, cheek_guards=True, neck_guard=True,
                     brow_peak=False, fur_band_paint=p_hide, goggles_lens_paint=p_amber),
        covers_hair=True,
    ))

    # 2. TORSO: Faceted ancient_hex salvage cuirass + solid 2-lame scrap pauldrons + hydration bandolier + belt
    gid = f'pyl_{sex}_vexil_harness'
    trunk, build_ov = forged_cuirass(gid, p_grille, trim_paint=p_bronze, style='ancient_hex', z_bot=core.WAIST - 0.058, plackart=False, rivets=True)
    slvs = _subj_sleeves(gid, 'wrist', p_ochre, ease=0.0165, ease_end=0.0082, n=28)
    _pre_tuck_and_expand_armscye(trunk, slvs)
    ov_parts = build_ov(trunk)
    pauld_parts = forged_pauldrons(gid, p_bronze, trim_paint=p_iron, lames=2, haute_piece=False, besagew=False)
    bandolier = _proud_crossed_sash(f'{gid}_bandolier', p_leather, [trunk, *ov_parts], width=0.060, clearance=0.0098)
    belt_parts = _proud_belt(f'{gid}_belt', p_leather, [trunk, *ov_parts, bandolier], clearance=0.0095, pouch_paint=p_bronze)
    parts_t = [trunk, _stand_collar(gid, p_ochre), *ov_parts, *pauld_parts, bandolier, *belt_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Pylon Dust-Vexillarius Hex-Grille Harness', 'torso', parts_t))

    # 3. GLOVES: Forged scrap-bronze forearm vambraces & solid couters
    gid = f'pyl_{sex}_vexil_bracers'
    entries.append(_subj_assemble(
        gid, 'Pylon Dust-Vexillarius Scrap-Bronze Bracers', 'gloves',
        forged_vambraces(gid, p_bronze, trim_paint=p_iron, couter=True),
    ))

    # 4. LEGS: Arid desert outrider trousers
    gid = f'pyl_{sex}_vexil_trousers'
    entries.append(_subj_assemble(gid, 'Pylon Dust-Vexillarius Desert Trousers', 'legs', _subj_trousers(gid, p_ochre, ease=0.010, ease_end=0.008), legged=True))

    # 5. FEET: Scrap-bronze shin greaves over dust-wrapped outrider boots
    gid = f'pyl_{sex}_vexil_boots'
    entries.append(_subj_assemble(
        gid, 'Pylon Dust-Vexillarius Outrider Greave-Boots', 'feet',
        forged_greaves_and_sabatons(gid, p_bronze, trim_paint=p_iron, boot_leather_paint=p_leather, poleyn=False, sabatons=False),
    ))

    # 6. BACK: Dorsal rebar/cogwheel Sun vexillum standard seated flush on `_dorsal_pad` (`clearance=0.055`)
    gid = f'pyl_{sex}_vexil_standard'
    rgt = np.array([-1.0, 0.0, 0.0], dtype=np.float64)
    up = np.array([0.0, 0.0, 1.0], dtype=np.float64)
    pad, anc = _dorsal_pad(gid, p_leather, z_off=-0.015, pad_size=(0.22, 0.044, 0.26), clearance=0.055)
    bracket = blob(f'{gid}_bracket', anc + BACK_DIR * 0.032, (0.14, 0.060, 0.18), p_leather, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    pole_b = anc + BACK_DIR * 0.042 - up * 0.10
    pole_t = anc + BACK_DIR * 0.050 + up * 0.42
    cross_c = pole_t - up * 0.055
    Q_ban = np.zeros((5, 7, 3), dtype=np.float64)
    for ri, frac in enumerate((0.0, 0.25, 0.50, 0.75, 1.0)):
        for ji, u_x in enumerate(np.linspace(-0.11, 0.11, 7)):
            Q_ban[ri, ji] = cross_c + rgt * u_x - up * (0.19 * frac) + BACK_DIR * (0.008 * math.sin(frac * math.pi))
    parts_b = _mark_rigid_dorsal([
        pad, bracket,
        tube(f'{gid}_shaft', [pole_b, 0.5 * (pole_b + pole_t), pole_t], 0.012, p_iron, n=10, rigid_joint='Spine2'),
        tube(f'{gid}_crossbar', [cross_c - rgt * 0.13, cross_c, cross_c + rgt * 0.13], 0.009, p_bronze, n=8, rigid_joint='Spine2'),
        rosette(f'{gid}_cog_sun', pole_t, BACK_DIR, rgt, radius=0.046, paint=p_bronze, n=14, thick=0.012, rigid_joint='Spine2'),
        Part(f'{gid}_banner', Q_ban, False, ['body'] * 5, p_ochre, rigid_joint='Spine2'),
    ])
    entries.append(_subj_assemble(gid, 'Pylon Dust-Vexillarius Cogwheel Sun Vexillum', 'back', parts_b))
    return entries


# ===========================================================================================================
# REGION 5: SHELL & PORT GOTO (`shell`, 4 TIERS: 28..31)
# ===========================================================================================================
def _build_shl_foundry_worker(sex):
    entries = []
    p_soot = leathery(P('charcoal', 0.06, [B('bottom', 0.0, 0.020, 'solid', 'iron')], fabric='leather.foundry.pigskin'))
    p_apron_single = leathery(P('umber', 0.06, [
        B('top', 0.0, 0.26, 'solid', 'repgreyd'),
        B('top', 0.26, 0.29, 'solid', 'iron'),
        B('bottom', 0.0, 0.056, 'subj_shell_foundry_mark', 'ash', 'umber'),
    ], fabric='leather.foundry.pigskin'))
    p_brass = P('brass', 0.04, fabric='metal.bronze')
    p_iron = P('iron', 0.04, fabric='metal.iron')
    p_ash = P('repgreyd', 0.05, fabric=COTTON)

    # 1. HEAD: Soot-leather slag-coif (`f_low=-0.08`) + lower-face sulfur respirator half-mask & brass filter muzzle
    gid = f'shl_{sex}_foundry_hood'
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    fwd = -bk
    rgt = -left
    coif = _subj_skullcap_crown(f'{gid}_coif', p_soot, f_brow=0.61, f_low=-0.08, high=1.14, ease=0.019)
    mask = sculpted_faceplate(f'{gid}_respirator', p_soot, f_top=0.34, f_bot=0.02, ease=0.015, span=0.46)
    p_m = _host_anchor(mask, a + (b - a) * 0.16 + fwd * 0.13)
    parts_h = [
        coif, mask,
        rosette(f'{gid}_muzzle', p_m + fwd * 0.006, fwd, rgt, radius=0.024, paint=p_brass, n=14, thick=0.014, rigid_joint='Head'),
    ]
    entries.append(_subj_assemble(gid, 'Xelroda Smelter Slag-Hood & Sulfur Filter', 'head', parts_h, covers_hair=True, covers_face=True))

    # 2. TORSO: Knee-length (`KNEE - 0.04`, `long=True`) single-wall pigskin foundry apron + proud iron yoke + proud belt
    gid = f'shl_{sex}_foundry_apron'
    apron = torso_tube(f'{gid}_apron', core.KNEE - 0.04, core.TOP - 0.004, ease=0.023, paint=p_apron_single,
                       n=44, rows=22, hang_from=core.WAIST, flare=0.085)
    slvs = _subj_sleeves(gid, 'gauntlet', p_ash, ease=0.017, ease_end=0.009)
    _pre_tuck_and_expand_armscye(apron, slvs)
    yoke = _proud_capelet(f'{gid}_yoke', p_iron, [apron] + slvs, width=0.112, drop=0.076, clearance=0.0098)
    belt_parts = _proud_belt(f'{gid}_belt', p_soot, [apron, yoke], clearance=0.0092, pouch_paint=p_iron)
    parts_t = [apron, _stand_collar(gid, p_iron), yoke, *belt_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Xelroda Riveted Pigskin Foundry Apron & Chain Yoke', 'torso', parts_t))

    # 3. GLOVES: Wrist-sealed heavy smelter mitts
    gid = f'shl_{sex}_foundry_mitts'
    entries.append(_subj_assemble(
        gid, 'Xelroda Heavy Smelter Mitts', 'gloves',
        _sealed_full_gloves(gid, p_soot, p_apron_single, finger_paint=p_iron, f0=0.46, ease=0.018),
    ))

    # 4. LEGS: Ash-grey foundry trousers
    gid = f'shl_{sex}_foundry_trousers'
    entries.append(_subj_assemble(gid, 'Xelroda Ash-Grey Foundry Trousers', 'legs', _subj_trousers(gid, p_ash), legged=True))

    # 5. FEET: Iron-shod foundry clogs
    gid = f'shl_{sex}_foundry_clogs'
    entries.append(_subj_assemble(
        gid, 'Xelroda Iron-Shod Foundry Clogs', 'feet',
        boots(gid, p_iron, p_soot, top=0.34, cuff_paint=p_iron, ease_top=0.022),
    ))

    # 6. BACK: Sheet-iron ore hod on `_dorsal_pad` (`clearance=0.052`)
    gid = f'shl_{sex}_foundry_hod'
    entries.append(_subj_assemble(
        gid, 'Xelroda Sheet-Iron Ore Hod', 'back',
        _dorsal_pack(gid, p_iron, p_brass, p_soot, size=(0.195, 0.090, 0.23)),
    ))
    return entries


def _build_shl_enforcer(sex):
    entries = []
    p_iron = P('charcoal', 0.04, [
        B('top', 0.0, 0.020, 'solid', 'holyred'),
        B('bottom', 0.0, 0.048, 'subj_shell_foundry_mark', 'holyred', 'charcoal'),
    ], [PN(0.0, 1.0, 'subj_shell_slab_iron', 'iron', 'charcoal', 0.18)], fabric='armor.uruk.slab_iron')
    p_red = P('holyred', 0.04, fabric='metal.iron')
    p_leather = leathery(P('repblack', 0.05, [B('bottom', 0.0, 0.020, 'solid', 'iron')], fabric='leather.foundry.pigskin'))
    p_breech = P('charcoal', 0.04, fabric=WOOL)

    # 1. HEAD: Blackened angular forged galea w/ squared cheek-plates & brow-peak deflector (`covers_hair=True`)
    gid = f'shl_{sex}_enforcer_galea'
    entries.append(_subj_assemble(
        gid, 'Shell Enforcer Blackened Kettle-Galea', 'head',
        forged_galea(gid, p_iron, p_red, crest_paint=None, cheek_guards=True, squared_cheeks=True,
                     neck_guard=True, brow_peak=True, brow_f=0.62),
        covers_hair=True,
    ))

    # 2. TORSO: Parkerized 7-hoop segmentata cuirass + iron gorget + solid 3-lame pauldrons + manacle belt
    gid = f'shl_{sex}_enforcer_lorica'
    trunk, build_ov = forged_cuirass(gid, p_iron, trim_paint=p_red, style='segmentata', z_bot=core.WAIST - 0.058, plackart=False, rivets=True)
    slvs = _subj_sleeves(gid, 'wrist', p_leather, ease=0.0165, ease_end=0.0082, n=28)
    _pre_tuck_and_expand_armscye(trunk, slvs)
    ov_parts = build_ov(trunk)
    gorget_parts = forged_gorget(f'{gid}_gorget', p_iron, p_red, [trunk, *ov_parts], width=0.114, drop=0.082)
    pauld_parts = forged_pauldrons(gid, p_iron, trim_paint=p_red, lames=3, haute_piece=True, besagew=False)
    belt_parts = _proud_belt(f'{gid}_belt', p_leather, [trunk, *ov_parts, gorget_parts[-1]], clearance=0.0095, pouch_paint=p_iron)
    parts_t = [trunk, *ov_parts, *gorget_parts, *pauld_parts, *belt_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Shell Enforcer Parkerized Segmentata Lorica', 'torso', parts_t))

    # 3. GLOVES: Forged parkerized iron forearm vambraces & solid couters
    gid = f'shl_{sex}_enforcer_bracers'
    entries.append(_subj_assemble(gid, 'Shell Enforcer Parkerized Iron Vambraces', 'gloves', forged_vambraces(gid, p_iron, trim_paint=p_red, couter=True)))

    # 4. LEGS: Dark soot breeches
    gid = f'shl_{sex}_enforcer_breeches'
    entries.append(_subj_assemble(gid, 'Shell Enforcer Dark Breeches', 'legs', _subj_trousers(gid, p_breech, ease=0.010, ease_end=0.008), legged=True))

    # 5. FEET: Parkerized iron shin greaves & knee poleyns over heavy foundry boots
    gid = f'shl_{sex}_enforcer_boots'
    entries.append(_subj_assemble(
        gid, 'Shell Enforcer Greaves & Heavy Boots', 'feet',
        forged_greaves_and_sabatons(gid, p_iron, trim_paint=p_red, boot_leather_paint=p_leather, poleyn=True, sabatons=False),
    ))

    # 6. BACK: Catch-chain & manacle pack on `_dorsal_pad` (`clearance=0.052`)
    gid = f'shl_{sex}_enforcer_pack'
    entries.append(_subj_assemble(
        gid, 'Shell Enforcer Catch-Chain Pack', 'back',
        _dorsal_pack(gid, p_iron, p_red, p_leather, size=(0.18, 0.082, 0.21), canisters=True),
    ))
    return entries


def _build_shl_siege_guard(sex):
    entries = []
    p_slab = P('charcoal', 0.04, [
        B('top', 0.0, 0.020, 'solid', 'iron'),
        B('bottom', 0.0, 0.048, 'subj_shell_foundry_mark', 'ash', 'charcoal'),
    ], [PN(0.0, 1.0, 'subj_shell_slab_iron', 'ash', 'charcoal', 0.18)], fabric='armor.uruk.slab_iron')
    p_iron = P('iron', 0.04, fabric='metal.iron')
    p_ash = P('repgreyd', 0.05, fabric=WOOL)
    p_kilt = leathery(P('repblack', 0.06, [B('bottom', 0.0, 0.028, 'subj_shell_foundry_mark', 'ash', 'repblack')],
                        [PN(0.0, 1.0, 'subj_pteruges_strip', 'iron', 'repblack', 0.16)], fabric='leather.foundry.pigskin'))
    p_cloak = P('charcoal', 0.05, [B('bottom', 0.0, 0.042, 'subj_shell_foundry_mark', 'holyred', 'charcoal')], fabric=WOOL)
    p_boot = leathery(P('soot', 0.05, fabric='leather.foundry.pigskin'))

    # 1. HEAD: Angular flat-planed brutalist siege helm w/ ocular T-slit visor, notched iron comb & nape guard (`covers_face=True`)
    gid = f'shl_{sex}_siege_galea'
    entries.append(_subj_assemble(
        gid, 'Shell Siege Guard Brutalist Slab-Iron Galea', 'head',
        forged_galea(gid, p_slab, p_iron, crest_paint=p_iron, squared_cheeks=True,
                     visor_style='siege_slit', visor_paint=p_slab, neck_guard=True),
        covers_hair=True, covers_face=True,
    ))

    # 2. TORSO: Octagonal boiler-plate uruk_slab cuirass + square-riveted lap plackart + blackened gorget + 4-lame slab pauldrons + belt
    gid = f'shl_{sex}_siege_lorica'
    trunk, build_ov = forged_cuirass(gid, p_slab, trim_paint=p_iron, style='uruk_slab',
                                     z_bot=core.WAIST - 0.058, keel=0.019, plackart=True, rivets=True)
    slvs = _subj_sleeves(gid, 'wrist', p_cloak, ease=0.0165, ease_end=0.0082, n=28)
    _pre_tuck_and_expand_armscye(trunk, slvs)
    ov_parts = build_ov(trunk)
    gorget_parts = forged_gorget(f'{gid}_gorget', p_slab, p_iron, [trunk, *ov_parts], width=0.116, drop=0.086)
    pauld_parts = forged_pauldrons(gid, p_slab, trim_paint=p_iron, lames=4, haute_piece=True, besagew=False)
    belt_parts = _proud_belt(f'{gid}_belt', p_boot, [trunk, *ov_parts, gorget_parts[-1]], clearance=0.0095, pouch_paint=p_iron)
    parts_t = [trunk, *ov_parts, *gorget_parts, *pauld_parts, *belt_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Shell Siege Guard Slab-Iron Lorica', 'torso', parts_t))

    # 3. GLOVES: Articulated slab-iron plate gauntlets & solid winged elbow couters
    gid = f'shl_{sex}_siege_gauntlets'
    entries.append(_subj_assemble(
        gid, 'Shell Siege Guard Slab-Iron Gauntlets', 'gloves',
        forged_plate_gauntlets(gid, p_slab, p_iron, finger_paint=p_boot, couter=True),
    ))

    # 4. LEGS: Soot pigskin 14-strap pteruges + solid 3-lame slab-iron thigh tassets
    gid = f'shl_{sex}_siege_kilt'
    entries.append(_subj_assemble(
        gid, 'Shell Siege Guard Foundry Kilt & Slab Tassets', 'legs',
        forged_pteruges_skirt(gid, p_kilt, p_ash, metal_trim_paint=p_iron, n_straps=14, with_tassets=True, tasset_paint=p_slab),
        legged=True,
    ))

    # 5. FEET: Slab-iron anatomical greaves, solid knee poleyns & laminated siege sabatons
    gid = f'shl_{sex}_siege_sabatons'
    entries.append(_subj_assemble(
        gid, 'Shell Siege Guard Slab-Iron Sabatons & Greaves', 'feet',
        forged_greaves_and_sabatons(gid, p_slab, trim_paint=p_iron, boot_leather_paint=p_boot, poleyn=True, sabatons=True),
    ))

    # 6. BACK: Coat-clearing dark soot siege cloak
    gid = f'shl_{sex}_siege_cloak'
    entries.append(_subj_assemble(
        gid, 'Shell Siege Guard Soot Cloak', 'back',
        [_proud_back_cape(gid, core.KNEE + 0.04, p_cloak, torso_parts=parts_t)],
    ))
    return entries


def _build_shl_chain_snapper(sex):
    entries = []
    p_band = P('crimson', 0.05, [B('bottom', 0.0, 0.018, 'solid', 'ash')], fabric=COTTON)
    p_iron = P('iron', 0.04, fabric='metal.iron')
    p_slab_defaced = P('charcoal', 0.04, [
        B('top', 0.0, 0.020, 'solid', 'iron'),
        B('bottom', 0.0, 0.048, 'subj_shell_foundry_mark', 'crimson', 'charcoal'),
    ], [PN(0.0, 1.0, 'subj_shell_crossed_sun', 'crimson', 'charcoal', 0.22)], fabric='armor.uruk.slab_iron')
    p_slab = P('charcoal', 0.04, [B('bottom', 0.0, 0.020, 'solid', 'iron')],
               [PN(0.0, 1.0, 'subj_shell_slab_iron', 'iron', 'charcoal', 0.18)], fabric='armor.uruk.slab_iron')
    p_shirt = P('repgreyd', 0.06, fabric=COTTON)
    p_trous = P('charcoal', 0.05, fabric=COTTON)
    p_boot = leathery(P('umber', 0.05, fabric='leather.cuir_bouilli'))

    # 1. HEAD: Narrow crimson/ash rebel brow circlet (`f = 0.66..0.73`, `ease=0.004 < 12mm`, `covers_hair=False`)
    gid = f'shl_{sex}_rebel_collar'
    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()
    hb = head_rings(f'{gid}_band', 0.66, 0.73, 0.004, p_band, n=36, rows=5)
    p_bk, out_bk = _ring_pt_along(hb.P[1], -fwd)
    parts_h = [
        hb,
        blob(f'{gid}_knot', p_bk + out_bk * 0.004, (0.022, 0.014, 0.016), p_band, n=10, rows=4, out=out_bk, rigid_joint='Head'),
    ]
    entries.append(_subj_assemble(gid, 'Chain-Snapper Rebel Crimson Headband', 'head', parts_h, covers_hair=False))

    # 2. TORSO: Captured crossed-out-Sun uruk_slab cuirass + filed iron slave-collar + asymmetric left 3-lame slab pauldron + belt
    gid = f'shl_{sex}_rebel_lame'
    trunk, build_ov = forged_cuirass(gid, p_slab_defaced, trim_paint=p_iron, style='uruk_slab',
                                     z_bot=core.WAIST - 0.058, plackart=False, rivets=True)
    slvs = _subj_sleeves(gid, 'elbow', p_shirt, ease=0.017, ease_end=0.013)
    _pre_tuck_and_expand_armscye(trunk, slvs)
    ov_parts = build_ov(trunk)
    slave_col = stand_collar(f'{gid}_slave_collar', p_iron, high=0.034)
    pauld_l = forged_pauldrons(gid, p_slab, trim_paint=p_iron, sides=(L,), lames=3, haute_piece=False, besagew=False)
    belt_parts = _proud_belt(f'{gid}_belt', p_boot, [trunk, *ov_parts], clearance=0.0095, pouch_paint=p_iron)
    boss_parts = _forged_pectoral_boss(gid, [trunk, *ov_parts], p_band, p_iron, radius=0.036)
    parts_t = [trunk, slave_col, *ov_parts, *pauld_l, *belt_parts, *boss_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Chain-Snapper Filed Iron Collar & Defaced Slab-Cuirass', 'torso', parts_t))

    # 3. GLOVES: Forged iron slave-manacle wrist cuffs w/ snapped shackle lugs & broken chain links
    gid = f'shl_{sex}_rebel_bracers'
    entries.append(_subj_assemble(gid, 'Chain-Snapper Snapped Shackle Cuffs', 'gloves', _snapped_shackle_cuffs(gid, p_iron, p_band)))

    # 4. LEGS: Ragged dark work trousers
    gid = f'shl_{sex}_rebel_trousers'
    entries.append(_subj_assemble(gid, 'Chain-Snapper Ragged Work Trousers', 'legs', _subj_trousers(gid, p_trous, ease=0.010, ease_end=0.008), legged=True))

    # 5. FEET: Scavenged iron-toed boots
    gid = f'shl_{sex}_rebel_boots'
    entries.append(_subj_assemble(
        gid, 'Chain-Snapper Scavenged Boots', 'feet',
        boots(gid, p_iron, p_boot, top=0.40, wraps=2, wrap_paint=p_band, ease_top=0.016),
    ))

    # 6. BACK: Bolt-shears & rebel satchel pack on `_dorsal_pad` (`clearance=0.052`)
    gid = f'shl_{sex}_rebel_pack'
    entries.append(_subj_assemble(
        gid, 'Chain-Snapper Bolt-Shears Satchel Pack', 'back',
        _dorsal_pack(gid, p_boot, p_iron, p_band, size=(0.18, 0.080, 0.21), bedroll_paint=p_band),
    ))
    return entries


# ===========================================================================================================
# REGION 6: DILIHAN & PORT VISAS (`dilihan`, 4 TIERS: 32..35)
# ===========================================================================================================
def _build_dil_almanac_factor(sex):
    entries = []
    p_saffron = P('saffron', 0.04, [B('bottom', 0.0, 0.028, 'subj_dil_aegean_silk', 'gold', 'saffron')], fabric='cloth.silk.shot')
    p_kiln = P('pomegranate', 0.04, [B('bottom', 0.0, 0.032, 'subj_dil_aegean_silk', 'gold', 'pomegranate')], fabric='cloth.silk.shot')
    p_gold = P('gold', 0.02, fabric='metal.gold')
    p_linen = P('sealinen', 0.04, [B('bottom', 0.0, 0.048, 'subj_dil_aegean_silk', 'gold', 'sealinen')], fabric='cloth.linen.sea')
    p_turq = P('turq', 0.03, fabric='beads.glass')
    p_leather = leathery(P('saddle', 0.04, [B('top', 0.0, 0.016, 'solid', 'gold')], fabric='leather.polished'))

    # 1. HEAD: Saffron/kiln-red shot-silk turban-crown with full occipital coverage (`f_low=-0.08`, `covers_hair=True`)
    gid = f'dil_{sex}_factor_turban'
    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()
    crown_t = _subj_skullcap_crown(f'{gid}_crown', p_saffron, f_brow=0.61, f_low=-0.08, high=1.15, ease=0.019, bulge=0.034)
    wrap_t = crown_band(f'{gid}_wrap', p_kiln, 0.61, 0.76, ease=0.023, flare=0.010, rows=5, n=38)
    p_f, out_f = _ring_pt_along(wrap_t.P[2], fwd)
    s_f = np.cross(up, out_f)
    s_f /= max(np.linalg.norm(s_f), 1e-6)
    parts_h = [
        crown_t, wrap_t,
        rosette(f'{gid}_sun_jewel', p_f + out_f * 0.004, out_f, s_f, radius=0.018, paint=p_gold, n=12, thick=0.008, rigid_joint='Head'),
    ]
    entries.append(_subj_assemble(gid, 'Dilihan Almanac Factor Shot-Silk Turban-Crown', 'head', parts_h, covers_hair=True))

    # 2. TORSO: Knee-length (`KNEE - 0.04`, `long=True`) sea-linen tunica + proud bead collar + proud pallium sash + belt
    gid = f'dil_{sex}_factor_tunica'
    tunica = torso_tube(f'{gid}_tunica', core.KNEE - 0.04, core.TOP - 0.004, ease=0.023, paint=p_linen,
                        n=44, rows=22, hang_from=core.WAIST, flare=0.082)
    slvs = _subj_sleeves(gid, 'wrist', p_linen, ease=0.017, ease_end=0.009)
    _pre_tuck_and_expand_armscye(tunica, slvs)
    beads = _proud_capelet(f'{gid}_beads', p_turq, [tunica] + slvs, width=0.104, drop=0.070, clearance=0.0095)
    pallium = _proud_crossed_sash(f'{gid}_pallium', p_kiln, [tunica, beads] + slvs, width=0.068, clearance=0.0095)
    sash_parts = _proud_belt(f'{gid}_sash', p_saffron, [tunica, beads, pallium], clearance=0.0092)
    parts_t = [tunica, _stand_collar(gid, p_saffron), beads, pallium, *sash_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Dilihan Almanac Factor Sea-Linen Tunica & Shot-Silk Pallium', 'torso', parts_t))

    # 3. GLOVES: Shot-silk & gold-coin cuffs
    gid = f'dil_{sex}_factor_cuffs'
    entries.append(_subj_assemble(gid, 'Dilihan Almanac Factor Shot-Silk Cuffs', 'gloves', _bracers(gid, p_kiln, p_gold, length_f=0.42)))

    # 4. LEGS: Light sea-linen trousers
    gid = f'dil_{sex}_factor_trousers'
    entries.append(_subj_assemble(gid, 'Dilihan Almanac Factor Sea-Linen Trousers', 'legs', _subj_trousers(gid, p_linen, ankle_f=0.80), legged=True))

    # 5. FEET: Laced sea-leather sandals
    gid = f'dil_{sex}_factor_sandals'
    entries.append(_subj_assemble(gid, 'Dilihan Almanac Factor Laced Sandals', 'feet', sandal(gid, p_leather, p_gold, laces=True)))

    # 6. BACK: Almanac scroll satchel on `_dorsal_pad` (`clearance=0.052`)
    gid = f'dil_{sex}_factor_satchel'
    entries.append(_subj_assemble(
        gid, 'Dilihan Almanac Scroll Satchel', 'back',
        _dorsal_pack(gid, p_leather, p_gold, p_kiln, size=(0.175, 0.078, 0.20), bedroll_paint=p_saffron),
    ))
    return entries


def _build_dil_hykk_envoy(sex):
    entries = []
    p_bronze = P('bronze', 0.03, fabric='metal.bronze')
    p_nacre = P('nacre', 0.02, [B('bottom', 0.0, 0.024, 'subj_dil_ys_meander', 'bronze', 'nacre')], fabric='shell.nacre')
    p_seafoam = P('nacregreen', 0.04, [
        B('bottom', 0.0, 0.054, 'subj_dil_ys_meander', 'bronze', 'nacregreen'),
        B('top', 0.0, 0.024, 'solid', 'nacre'),
    ], fabric='cloth.linen.sea')
    p_gold = P('gold', 0.02, fabric='metal.gold')
    p_mantle = P('teal', 0.04, [B('bottom', 0.0, 0.048, 'subj_dil_ys_meander', 'gold', 'teal')], fabric='cloth.silk')

    # 1. HEAD: Narrow bronze & nacre stephane circlet (`f = 0.66..0.73`, `ease=0.004 < 12mm`, `covers_hair=False`)
    gid = f'dil_{sex}_envoy_stephane'
    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()
    sb = head_rings(f'{gid}_band', 0.66, 0.73, 0.004, p_bronze, n=36, rows=5)
    p_f, out_f = _ring_pt_along(sb.P[2], fwd)
    s_f = np.cross(up, out_f)
    s_f /= max(np.linalg.norm(s_f), 1e-6)
    parts_h = [
        sb,
        rosette(f'{gid}_nacre_crest', p_f + out_f * 0.003, out_f, s_f, radius=0.012, paint=p_nacre, n=12, thick=0.006, rigid_joint='Head'),
        rosette(f'{gid}_sun_core', p_f + out_f * 0.006, out_f, s_f, radius=0.007, paint=p_gold, n=10, thick=0.005, rigid_joint='Head'),
    ]
    entries.append(_subj_assemble(gid, 'Dilihan Hykkousoi Envoy Nacre Stephane', 'head', parts_h, covers_hair=False))

    # 2. TORSO: Knee-length (`KNEE - 0.04`, `long=True`) sea-foam chiton-dalmatica + proud nacre collar + belt + fibula
    gid = f'dil_{sex}_envoy_chiton'
    chiton = torso_tube(f'{gid}_chiton', core.KNEE - 0.04, core.TOP - 0.004, ease=0.023, paint=p_seafoam,
                        n=44, rows=22, hang_from=core.WAIST, flare=0.085)
    slvs = _subj_sleeves(gid, 'elbow', p_seafoam, ease=0.017, ease_end=0.013)
    _pre_tuck_and_expand_armscye(chiton, slvs)
    nacre_col = _proud_capelet(f'{gid}_nacre_collar', p_nacre, [chiton] + slvs, width=0.106, drop=0.072, clearance=0.0098)
    belt_parts = _proud_belt(f'{gid}_belt', p_nacre, [chiton, nacre_col], clearance=0.0092)
    boss_parts = _proud_pectoral_boss(gid, [chiton, nacre_col], p_gold, p_nacre, radius=0.038)
    parts_t = [chiton, _stand_collar(gid, p_nacre), nacre_col, *belt_parts, *boss_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Dilihan Hykkousoi Envoy Sea-Foam Chiton-Dalmatica', 'torso', parts_t))

    # 3. GLOVES: Bronze & nacre wave cuffs
    gid = f'dil_{sex}_envoy_cuffs'
    entries.append(_subj_assemble(gid, 'Dilihan Hykkousoi Envoy Nacre Cuffs', 'gloves', _bracers(gid, p_bronze, p_nacre, length_f=0.40)))

    # 4. LEGS: Pleated sea-foam drape trousers
    gid = f'dil_{sex}_envoy_skirt'
    entries.append(_subj_assemble(gid, 'Dilihan Hykkousoi Envoy Sea-Foam Drape Trousers', 'legs', _subj_trousers(gid, p_seafoam, ankle_f=0.80), legged=True))

    # 5. FEET: Pearl krepides sandals
    gid = f'dil_{sex}_envoy_sandals'
    entries.append(_subj_assemble(gid, 'Dilihan Hykkousoi Envoy Pearl Krepides Sandals', 'feet', sandal(gid, p_nacre, p_bronze, laces=True)))

    # 6. BACK: Coat-clearing draped teal & gold Aegean mantle
    gid = f'dil_{sex}_envoy_mantle'
    entries.append(_subj_assemble(
        gid, 'Dilihan Hykkousoi Envoy Draped Mantle', 'back',
        [_proud_back_cape(gid, core.KNEE + 0.04, p_mantle, torso_parts=parts_t)],
    ))
    return entries


def _build_dil_cut_guard(sex):
    entries = []
    p_bronze = P('bronze', 0.03, [B('bottom', 0.0, 0.022, 'subj_dil_ys_meander', 'nacre', 'bronze')], fabric='metal.bronze')
    p_nacre = P('nacre', 0.02, fabric='shell.nacre')
    p_crest = P('teal', 0.04, [B('top', 0.0, 0.032, 'solid', 'saffron')], fabric='plumage.feathers.raptor')
    p_lino = P('sealinen', 0.04, [
        B('top', 0.0, 0.022, 'solid', 'bronze'),
        B('bottom', 0.0, 0.046, 'subj_dil_ys_meander', 'bronze', 'sealinen'),
    ], [PN(0.0, 1.0, 'subj_dil_linothorax', 'bronze', 'sealinen', 0.16)], fabric='armor.linothorax.twill')
    p_sash = P('pomegranate', 0.04, [B('bottom', 0.0, 0.028, 'subj_dil_aegean_silk', 'saffron', 'pomegranate')], fabric='cloth.silk.shot')
    p_kilt = P('sealinen', 0.04, [B('bottom', 0.0, 0.028, 'subj_dil_ys_meander', 'bronze', 'sealinen')],
               [PN(0.0, 1.0, 'subj_pteruges_strip', 'bronze', 'sealinen', 0.16)], fabric='cloth.linen.sea')
    p_linen = P('sealinen', 0.04, fabric='cloth.linen.sea')
    p_chlamys = P('teal', 0.04, [B('bottom', 0.0, 0.048, 'subj_dil_aegean_silk', 'saffron', 'teal')], fabric='cloth.silk')
    p_boot = leathery(P('saddle', 0.04, fabric='leather.cuir_bouilli'))

    # 1. HEAD: Polished bronze & abalone-inlaid Italic-Corinthian forged galea w/ high teal/saffron crest
    gid = f'dil_{sex}_guard_galea'
    entries.append(_subj_assemble(
        gid, 'Dilihan Cut Guard Bronze & Nacre Aegean Galea', 'head',
        forged_galea(gid, p_bronze, p_nacre, crest_paint=p_crest, cheek_guards=True, neck_guard=True, brow_peak=True),
        covers_hair=True,
    ))

    # 2. TORSO: Quilted white sea-linen linothorax trunk + bronze Sun-Octopus pectoral plackart + bronze/nacre gorget + 3-lame bronze pauldrons/besagews + shot-silk sash
    gid = f'dil_{sex}_guard_linothorax'
    trunk, build_ov = forged_cuirass(gid, p_lino, trim_paint=p_bronze, style='musculata', z_bot=core.WAIST - 0.058, plackart=True, rivets=True)
    slvs = _subj_sleeves(gid, 'elbow', p_linen, ease=0.017, ease_end=0.012, n=26)
    _pre_tuck_and_expand_armscye(trunk, slvs)
    ov_parts = build_ov(trunk)
    for pt_ov in ov_parts:
        if '_plackart' in getattr(pt_ov, 'name', ''):
            pt_ov.paint = p_bronze
    gorget_parts = forged_gorget(f'{gid}_gorget', p_bronze, p_nacre, [trunk, *ov_parts], width=0.114, drop=0.084)
    pauld_parts = forged_pauldrons(gid, p_bronze, trim_paint=p_nacre, lames=3, haute_piece=False, besagew=True)
    sash_parts = _proud_belt(f'{gid}_sash', p_sash, [trunk, *ov_parts, gorget_parts[-1]], clearance=0.0095)
    boss_parts = _forged_pectoral_boss(gid, [trunk, *ov_parts, gorget_parts[-1]], p_bronze, p_nacre, radius=0.044)
    parts_t = [trunk, *ov_parts, *gorget_parts, *pauld_parts, *sash_parts, *boss_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Dilihan Cut Guard Sea-Linen Linothorax & Bronze Plackart', 'torso', parts_t))

    # 3. GLOVES: Forged bronze & nacre forearm vambraces & solid winged elbow couters
    gid = f'dil_{sex}_guard_vambraces'
    entries.append(_subj_assemble(gid, 'Dilihan Cut Guard Bronze Vambraces', 'gloves', forged_vambraces(gid, p_bronze, trim_paint=p_nacre, couter=True)))

    # 4. LEGS: Pleated white sea-linen 18-strap pteruges + solid 3-lame bronze/nacre thigh tassets
    gid = f'dil_{sex}_guard_kilt'
    entries.append(_subj_assemble(
        gid, 'Dilihan Cut Guard Sea-Linen Pteruges & Bronze Tassets', 'legs',
        forged_pteruges_skirt(gid, p_kilt, p_linen, metal_trim_paint=p_nacre, n_straps=18, with_tassets=True, tasset_paint=p_bronze),
        legged=True,
    ))

    # 5. FEET: Anatomical Greek bronze knemides shin greaves & solid knee poleyns
    gid = f'dil_{sex}_guard_greaves'
    entries.append(_subj_assemble(
        gid, 'Dilihan Cut Guard Bronze Knemides Greaves', 'feet',
        forged_greaves_and_sabatons(gid, p_bronze, trim_paint=p_nacre, boot_leather_paint=p_boot, poleyn=True, sabatons=False),
    ))

    # 6. BACK: Coat-clearing teal & saffron Aegean chlamys
    gid = f'dil_{sex}_guard_chlamys'
    entries.append(_subj_assemble(
        gid, 'Dilihan Cut Guard Teal & Saffron Chlamys', 'back',
        [_proud_back_cape(gid, core.KNEE + 0.05, p_chlamys, torso_parts=parts_t)],
    ))
    return entries


def _build_dil_aidol_voltigeur(sex):
    entries = []
    p_cork = P('khaki', 0.05, [B('bottom', 0.0, 0.024, 'solid', 'pomegranate')], fabric='armor.linothorax.twill')
    p_pugaree = P('pomegranate', 0.04, [B('bottom', 0.0, 0.018, 'solid', 'saffron')], fabric='cloth.silk.shot')
    p_bronze = P('bronze', 0.03, fabric='metal.bronze')
    p_lino = P('sealinen', 0.04, [
        B('top', 0.0, 0.020, 'solid', 'bronze'),
        B('bottom', 0.0, 0.052, 'solid', 'oat'),
        B('bottom', 0.052, 0.076, 'solid', 'bronze'),
    ], [PN(0.0, 1.0, 'subj_dil_linothorax', 'bronze', 'sealinen', 0.16)], fabric='armor.linothorax.twill')
    p_shirt = P('oat', 0.04, fabric='cloth.linen.sea')
    p_trous = P('khaki', 0.04, fabric='cloth.linen.sea')
    p_teak = leathery(P('saddle', 0.05, [B('bottom', 0.0, 0.018, 'solid', 'bronze')], fabric='leather.cuir_bouilli'))

    # 1. HEAD: Visored bronze/linen rifleman forged galea (`brim_w=0.048`) & shot-silk pugaree (`covers_hair=True`)
    gid = f'dil_{sex}_voltigeur_galea'
    parts_h = forged_galea(gid, p_cork, p_bronze, crest_paint=None, cheek_guards=False,
                           neck_guard=True, brow_peak=False, brow_f=0.62, brim_w=0.048)
    parts_h.append(crown_band(f'{gid}_pugaree', p_pugaree, 0.63, 0.72, ease=0.024, flare=0.004, rows=4, n=42))
    entries.append(_subj_assemble(gid, 'Aidol Voltigeur Bronze-Visored Linen Galea & Pugaree', 'head', parts_h, covers_hair=True))

    # 2. TORSO: Cropped linothorax & bronze breastplate + X-pattern cartridge cross-baldrics + asymmetric left solid 2-lame rifle-rest pauldron + belt
    gid = f'dil_{sex}_voltigeur_corslet'
    trunk, build_ov = forged_cuirass(gid, p_lino, trim_paint=p_bronze, style='musculata', z_bot=core.WAIST - 0.058, plackart=True, rivets=True)
    slvs = _subj_sleeves(gid, 'wrist', p_shirt, ease=0.0165, ease_end=0.0082, n=28)
    _pre_tuck_and_expand_armscye(trunk, slvs)
    ov_parts = build_ov(trunk)
    for pt_ov in ov_parts:
        if '_plackart' in getattr(pt_ov, 'name', ''):
            pt_ov.paint = p_bronze
    pauld_l = forged_pauldrons(gid, p_bronze, trim_paint=p_bronze, sides=(L,), lames=2, haute_piece=True, besagew=False)
    baldric_1 = _proud_crossed_sash(f'{gid}_baldric_a', p_teak, [trunk, *ov_parts], width=0.054, clearance=0.0086)
    baldric_2 = _mirrored_crossed_baldric(f'{gid}_baldric_b', p_teak, [trunk, *ov_parts], baldric_1, clearance=0.0046)
    belt_parts = _proud_belt(f'{gid}_belt', p_teak, [trunk, *ov_parts, baldric_1, baldric_2], clearance=0.0068, pouch_paint=p_bronze)
    parts_t = [trunk, _stand_collar(gid, p_shirt), *ov_parts, *pauld_l, baldric_1, baldric_2, *belt_parts, *slvs]
    entries.append(_subj_assemble(gid, 'Aidol Voltigeur Linothorax Corslet & Cross-Baldrics', 'torso', parts_t))

    # 3. GLOVES: Forged bronze rifleman bracers
    gid = f'dil_{sex}_voltigeur_gloves'
    entries.append(_subj_assemble(
        gid, 'Aidol Voltigeur Forged Bronze Bracers', 'gloves',
        forged_vambraces(gid, p_bronze, trim_paint=p_teak, couter=False),
    ))

    # 4. LEGS: Light frontier linen trousers
    gid = f'dil_{sex}_voltigeur_trousers'
    entries.append(_subj_assemble(gid, 'Aidol Voltigeur Frontier Trousers', 'legs', _subj_trousers(gid, p_trous, ease=0.010, ease_end=0.008), legged=True))

    # 5. FEET: Frontier leather ankle boots
    gid = f'dil_{sex}_voltigeur_boots'
    entries.append(_subj_assemble(
        gid, 'Aidol Voltigeur Frontier Ankle Boots', 'feet',
        boots(gid, leathery(P('umber', 0.05, fabric='leather.cuir_bouilli')), p_teak, top=0.38, cuff_paint=p_bronze, ease_top=0.016),
    ))

    # 6. BACK: Teak powder-pack on `_dorsal_pad` (`clearance=0.052`)
    gid = f'dil_{sex}_voltigeur_pack'
    entries.append(_subj_assemble(
        gid, 'Aidol Voltigeur Teak Powder-Pack', 'back',
        _dorsal_pack(gid, p_teak, p_bronze, p_pugaree, size=(0.18, 0.080, 0.21), bedroll_paint=p_pugaree),
    ))
    return entries


# ===========================================================================================================
# OUTFIT MAP & BUILD ORCHESTRATION
# ===========================================================================================================
def _outfit_slots_for_sex(sex):
    is_m = (sex == 'm')
    no_beard = {'beard': None} if is_m else {}
    return {
        # Region 2: Porta Marr
        'marr_dockhand': {
            'head': f'marr_{sex}_dockhand_bandana',
            'torso': f'marr_{sex}_dockhand_vest',
            'gloves': f'marr_{sex}_dockhand_cuffs',
            'legs': f'marr_{sex}_dockhand_slops',
            'feet': f'marr_{sex}_dockhand_boots',
            'back': f'marr_{sex}_dockhand_hawser',
        },
        'marr_gardonz_factor': {
            'head': f'marr_{sex}_factor_tricorn',
            'torso': f'marr_{sex}_factor_coat',
            'gloves': f'marr_{sex}_factor_cuffs',
            'legs': f'marr_{sex}_factor_breeches',
            'feet': f'marr_{sex}_factor_boots',
            'back': f'marr_{sex}_factor_cape',
        },
        'marr_navigator': {
            'head': f'marr_{sex}_navigator_bicorne',
            'torso': f'marr_{sex}_navigator_doublet',
            'gloves': f'marr_{sex}_navigator_cuffs',
            'legs': f'marr_{sex}_navigator_trousers',
            'feet': f'marr_{sex}_navigator_boots',
            'back': f'marr_{sex}_navigator_astrolabe',
        },
        'marr_classiarius': {
            'head': f'marr_{sex}_classiarius_helm',
            'torso': f'marr_{sex}_classiarius_lorica',
            'gloves': f'marr_{sex}_classiarius_vambraces',
            'legs': f'marr_{sex}_classiarius_kilt',
            'feet': f'marr_{sex}_classiarius_caligae',
            'back': f'marr_{sex}_classiarius_sagum',
            'hold': {'R': 'msh_izani_legion_hasta', 'L': 'msh_izani_legion_parma'},
        },
        'marr_corsair': {
            'head': f'marr_{sex}_corsair_hat',
            'torso': f'marr_{sex}_corsair_bolero',
            'gloves': f'marr_{sex}_corsair_cuffs',
            'legs': f'marr_{sex}_corsair_breeches',
            'feet': f'marr_{sex}_corsair_boots',
            'back': f'marr_{sex}_corsair_cape',
            'hold': {'R': 'msh_iziz_talia_gladius', 'L': 'msh_iziz_talia_buckler'},
        },
        # Region 3: Talia
        'tal_scholar': {
            'head': f'tal_{sex}_scholar_birretta',
            'torso': f'tal_{sex}_scholar_gown',
            'gloves': f'tal_{sex}_scholar_cuffs',
            'legs': f'tal_{sex}_scholar_trousers',
            'feet': f'tal_{sex}_scholar_shoes',
            'back': f'tal_{sex}_scholar_codex',
        },
        'tal_toll_baron': {
            'head': f'tal_{sex}_baron_hat',
            'torso': f'tal_{sex}_baron_dalmatica',
            'gloves': f'tal_{sex}_baron_cuffs',
            'legs': f'tal_{sex}_baron_breeches',
            'feet': f'tal_{sex}_baron_boots',
            'back': f'tal_{sex}_baron_mantle',
        },
        'tal_pass_guard': {
            'head': f'tal_{sex}_pass_galea',
            'torso': f'tal_{sex}_pass_squamata',
            'gloves': f'tal_{sex}_pass_vambraces',
            'legs': f'tal_{sex}_pass_pteruges',
            'feet': f'tal_{sex}_pass_greaves',
            'back': f'tal_{sex}_pass_cloak',
            'hold': {'R': 'msh_iziz_talia_spatha', 'L': 'msh_iziz_talia_scutum'},
        },
        'tal_highland_auxilia': {
            'head': f'tal_{sex}_auxilia_spangenhelm',
            'torso': f'tal_{sex}_auxilia_coat',
            'gloves': f'tal_{sex}_auxilia_bracers',
            'legs': f'tal_{sex}_auxilia_braccae',
            'feet': f'tal_{sex}_auxilia_boots',
            'back': f'tal_{sex}_auxilia_sagum',
            'hold': {'R': 'msh_iziz_talia_gladius', 'L': 'msh_iziz_talia_oval_shield'},
        },
        'tal_cataphract': {
            'head': f'tal_{sex}_cataphract_armet',
            'torso': f'tal_{sex}_cataphract_cuirass',
            'gloves': f'tal_{sex}_cataphract_gauntlets',
            'legs': f'tal_{sex}_cataphract_tassets',
            'feet': f'tal_{sex}_cataphract_sabatons',
            'back': f'tal_{sex}_cataphract_mantle',
            **no_beard,
            'hold': {'R': 'msh_iziz_talia_spatha', 'L': 'msh_iziz_talia_tower_shield'},
        },
        # Region 4: Pylon
        'pyl_salvager': {
            'head': f'pyl_{sex}_salvager_wrap',
            'torso': f'pyl_{sex}_salvager_vest',
            'gloves': f'pyl_{sex}_salvager_gloves',
            'legs': f'pyl_{sex}_salvager_trousers',
            'feet': f'pyl_{sex}_salvager_boots',
            'back': f'pyl_{sex}_salvager_condenser',
        },
        'pyl_conduit_warden': {
            'head': f'pyl_{sex}_warden_hat',
            'torso': f'pyl_{sex}_warden_duster',
            'gloves': f'pyl_{sex}_warden_cuffs',
            'legs': f'pyl_{sex}_warden_trousers',
            'feet': f'pyl_{sex}_warden_boots',
            'back': f'pyl_{sex}_warden_tank',
        },
        'pyl_decurion_guard': {
            'head': f'pyl_{sex}_decurion_galea',
            'torso': f'pyl_{sex}_decurion_lorica',
            'gloves': f'pyl_{sex}_decurion_gauntlets',
            'legs': f'pyl_{sex}_decurion_pteruges',
            'feet': f'pyl_{sex}_decurion_caligae',
            'back': f'pyl_{sex}_decurion_pack',
            'hold': {'R': 'msh_centurion_sword', 'L': 'msh_izani_legion_hexagonal_shield'},
        },
        'pyl_dust_vexillarius': {
            'head': f'pyl_{sex}_vexil_helm',
            'torso': f'pyl_{sex}_vexil_harness',
            'gloves': f'pyl_{sex}_vexil_bracers',
            'legs': f'pyl_{sex}_vexil_trousers',
            'feet': f'pyl_{sex}_vexil_boots',
            'back': f'pyl_{sex}_vexil_standard',
            'hold': {'R': 'msh_izani_legion_plumbata', 'L': 'msh_izani_legion_parma'},
        },
        # Region 5: Shell
        'shl_foundry_worker': {
            'head': f'shl_{sex}_foundry_hood',
            'torso': f'shl_{sex}_foundry_apron',
            'gloves': f'shl_{sex}_foundry_mitts',
            'legs': f'shl_{sex}_foundry_trousers',
            'feet': f'shl_{sex}_foundry_clogs',
            'back': f'shl_{sex}_foundry_hod',
            **no_beard,
        },
        'shl_enforcer': {
            'head': f'shl_{sex}_enforcer_galea',
            'torso': f'shl_{sex}_enforcer_lorica',
            'gloves': f'shl_{sex}_enforcer_bracers',
            'legs': f'shl_{sex}_enforcer_breeches',
            'feet': f'shl_{sex}_enforcer_boots',
            'back': f'shl_{sex}_enforcer_pack',
            'hold': {'R': 'msh_iziz_talia_pugio', 'L': 'msh_iziz_talia_clipeus'},
        },
        'shl_siege_guard': {
            'head': f'shl_{sex}_siege_galea',
            'torso': f'shl_{sex}_siege_lorica',
            'gloves': f'shl_{sex}_siege_gauntlets',
            'legs': f'shl_{sex}_siege_kilt',
            'feet': f'shl_{sex}_siege_sabatons',
            'back': f'shl_{sex}_siege_cloak',
            **no_beard,
            'hold': {'R': 'msh_izani_crab_boarding_corvus_pike', 'L': 'msh_iziz_talia_tower_shield'},
        },
        'shl_chain_snapper': {
            'head': f'shl_{sex}_rebel_collar',
            'torso': f'shl_{sex}_rebel_lame',
            'gloves': f'shl_{sex}_rebel_bracers',
            'legs': f'shl_{sex}_rebel_trousers',
            'feet': f'shl_{sex}_rebel_boots',
            'back': f'shl_{sex}_rebel_pack',
            'hold': {'R': 'msh_dalab_falx'},
        },
        # Region 6: Dilihan
        'dil_almanac_factor': {
            'head': f'dil_{sex}_factor_turban',
            'torso': f'dil_{sex}_factor_tunica',
            'gloves': f'dil_{sex}_factor_cuffs',
            'legs': f'dil_{sex}_factor_trousers',
            'feet': f'dil_{sex}_factor_sandals',
            'back': f'dil_{sex}_factor_satchel',
        },
        'dil_hykk_envoy': {
            'head': f'dil_{sex}_envoy_stephane',
            'torso': f'dil_{sex}_envoy_chiton',
            'gloves': f'dil_{sex}_envoy_cuffs',
            'legs': f'dil_{sex}_envoy_skirt',
            'feet': f'dil_{sex}_envoy_sandals',
            'back': f'dil_{sex}_envoy_mantle',
        },
        'dil_cut_guard': {
            'head': f'dil_{sex}_guard_galea',
            'torso': f'dil_{sex}_guard_linothorax',
            'gloves': f'dil_{sex}_guard_vambraces',
            'legs': f'dil_{sex}_guard_kilt',
            'feet': f'dil_{sex}_guard_greaves',
            'back': f'dil_{sex}_guard_chlamys',
            'hold': {'R': 'msh_hykkousoi_xiphos', 'L': 'msh_hykkousoi_thureos_shield'},
        },
        'dil_aidol_voltigeur': {
            'head': f'dil_{sex}_voltigeur_galea',
            'torso': f'dil_{sex}_voltigeur_corslet',
            'gloves': f'dil_{sex}_voltigeur_gloves',
            'legs': f'dil_{sex}_voltigeur_trousers',
            'feet': f'dil_{sex}_voltigeur_boots',
            'back': f'dil_{sex}_voltigeur_pack',
            'hold': {'R': 'msh_izani_aidol_voltigeur_musket'},
        },
    }


def build_iziz_subjects_kit():
    """Compile all 22 Iziz Regional Subject tiers across `mpfb_male` and `mpfb_female`."""
    builders = [
        _build_marr_dockhand,
        _build_marr_gardonz_factor,
        _build_marr_navigator,
        _build_marr_classiarius,
        _build_marr_corsair,
        _build_tal_scholar,
        _build_tal_toll_baron,
        _build_tal_pass_guard,
        _build_tal_highland_auxilia,
        _build_tal_cataphract,
        _build_pyl_salvager,
        _build_pyl_conduit_warden,
        _build_pyl_decurion_guard,
        _build_pyl_dust_vexillarius,
        _build_shl_foundry_worker,
        _build_shl_enforcer,
        _build_shl_siege_guard,
        _build_shl_chain_snapper,
        _build_dil_almanac_factor,
        _build_dil_hykk_envoy,
        _build_dil_cut_guard,
        _build_dil_aidol_voltigeur,
    ]
    items_by_body = {'mpfb_male': [], 'mpfb_female': []}
    kit_entries = []
    with subj_motif_scope():
        for body_id, sex in (('mpfb_male', 'm'), ('mpfb_female', 'f')):
            set_body(body_id)
            for fn in builders:
                for ent in fn(sex):
                    ent['_body'] = body_id
                    ent['made_by'] = 'garments'
                    items_by_body[body_id].append(ent)
                    kit_entries.append(ent)
    return items_by_body, kit_entries


def build_tiers_dict():
    m_slots = _outfit_slots_for_sex('m')
    f_slots = _outfit_slots_for_sex('f')
    tiers = {}
    for tid, (region, label, share) in SUBJECT_TIER_META.items():
        tiers[tid] = {
            'region': region,
            'label': label,
            'share': share,
            'm': dict(m_slots[tid], region=region),
            'f': dict(f_slots[tid], region=region),
        }
    return tiers


def _validate_manifest(items_by_body, kit_entries, tiers):
    by_body_id = {}
    for ent in kit_entries:
        b_id = ent.get('_body')
        gid = ent.get('id')
        assert b_id in ('mpfb_male', 'mpfb_female'), f'Missing/invalid _body on {gid}: {b_id}'
        assert ent.get('culture') == 'izani', f'Unexpected culture on {gid}: {ent.get("culture")}'
        key = (b_id, gid)
        assert key not in by_body_id, f'Duplicate kit_entry for {key}'
        by_body_id[key] = ent
        glb_p = ROOT / ent['glb']
        morph_p = glb_p.with_suffix('.morph.bin')
        assert glb_p.exists() and glb_p.stat().st_size > 500, f'Missing or empty GLB: {glb_p}'
        assert morph_p.exists() and morph_p.stat().st_size > 100, f'Missing or empty morph.bin: {morph_p}'

    assert len(tiers) == 22, f'Expected 22 regional subject tiers, got {len(tiers)}'
    for tid, spec in tiers.items():
        for sex_key, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
            outfit = spec[sex_key]
            for slot in ('head', 'torso', 'gloves', 'legs', 'feet', 'back'):
                assert slot in outfit, f'Missing slot {slot} in {tid}.{sex_key}'
                pid = outfit[slot]
                assert (body_id, pid) in by_body_id, f'Outfit {tid}.{sex_key}.{slot} -> {pid} missing from {body_id}'
                assert by_body_id[(body_id, pid)]['slot'] == slot, (
                    f'Slot mismatch on {pid}: expected {slot}, got {by_body_id[(body_id, pid)]["slot"]}'
                )


def main():
    t0 = time.perf_counter()
    items_by_body, kit_entries = build_iziz_subjects_kit()
    tiers = build_tiers_dict()
    _validate_manifest(items_by_body, kit_entries, tiers)

    manifest_path = CULTURES_DIR / 'iziz_subjects_manifest.json'
    manifest_data = {
        'culture': 'izani',
        'items': items_by_body,
        'kit_entries': kit_entries,
        'tiers': tiers,
    }
    manifest_path.write_text(json.dumps(manifest_data, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = len(items_by_body['mpfb_male'])
    n_f = len(items_by_body['mpfb_female'])
    print(f'Successfully built {len(kit_entries)} Iziz Regional Subject pieces ({n_m} male, {n_f} female) across {len(tiers)} tiers in {dt:.2f}s.')
    print(f'Saved manifest to {manifest_path}')


if __name__ == '__main__':
    main()
