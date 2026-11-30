"""The Main Iziz (`izani`) Cultural Wardrobe Kit — Imperial Core & Mercenaries.

Builds 14 canon-authentic Roman / Byzantine / Western science-fantasy Main Iziz tiers across BOTH
`mpfb_male` (`iziz_m_*`) and `mpfb_female` (`iziz_f_*`) bodies (168 pieces across `head`, `torso`,
`gloves`, `legs`, `feet`, and `back`, 100% M+F parity):

Imperial Core (`core`):
 1. `peasant`           — Imperial Commoner (*Plebeius*)
 2. `trade`             — Guild Artisan & Factor (*Artifex*)
 3. `aedile`            — Curule Aedile & Magistrate (*Aedilis Curulis*)
 4. `noble`             — Senatorial Patrician (*Patricius*)
 5. `flamen`            — Solar Flamen (*Flamen Solaris*)
 6. `heliarch`          — Temple-Hill Solar Heliarch (*Heliarchus*)
 7. `pontifex`          — Pontifex Maximus of the Sun (*Pontifex Solis*, important_npc)
 8. `skirmisher`        — Sun-Spear Skirmisher (*Velites*)
 9. `legionary`         — Imperial Legionary (*Miles Legionarius*)
10. `praetorian`        — Relic-Guard Praetorian (*Praetorianus*)
11. `forgemaster_pilot` — Forgemaster Walker Pilot (*Moderator*)
12. `pc_legatus`        — Imperial Solar Legatus (PC Hero, share 0.0)

Core Mercenaries (`mercenary`):
13. `watch`             — The Watch Auxilia (`MC-02` Copper-Sallet & Hex-Lamellar)
14. `crab_marine`       — Land-Crab Auxilia Marine (`MC-07` Chitin-Carapace Coastal Guard)

Run standalone to compile all `.glb` + `.morph.bin` pieces and emit `iziz_manifest.json`:
    python -u tools/garments/cultures/iziz.py
"""
from contextlib import contextmanager
import gc
import json
import math
import os
import sys
import time
from pathlib import Path

os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
os.environ.setdefault('OMP_NUM_THREADS', '1')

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
        torso_tube, collar_disc, cape, band, stand_collar,
    )
    from ..types.armor import (
        cuirass_plate, articulated_pauldron,
        hinged_tassets, sculpted_vambraces, sculpted_greaves,
    )
    from ..types.plate_forge import (
        solidify_plate_grid, forged_cuirass, forged_gorget, forged_pauldrons,
        forged_vambraces, forged_plate_gauntlets, forged_tassets,
        forged_pteruges_skirt, forged_greaves_and_sabatons,
        forged_skull_bowl, forged_galea,
    )
    from ..types.limbs import limb_tube, trousers, full_gloves
    from ..types.footwear import boots, sandal
    from ..types.headgear import (
        head_landmarks_exact, head_rings, sculpted_faceplate,
        brim, crown_band, crest, horn, fan,
    )
    from ..types.accoutrements import (
        blob, sash_with_tail, tube, strap, rosette,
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
        torso_tube, collar_disc, cape, band, stand_collar,
    )
    from garments.types.armor import (
        cuirass_plate, articulated_pauldron,
        hinged_tassets, sculpted_vambraces, sculpted_greaves,
    )
    from garments.types.plate_forge import (
        solidify_plate_grid, forged_cuirass, forged_gorget, forged_pauldrons,
        forged_vambraces, forged_plate_gauntlets, forged_tassets,
        forged_pteruges_skirt, forged_greaves_and_sabatons,
        forged_skull_bowl, forged_galea,
    )
    from garments.types.limbs import limb_tube, trousers, full_gloves
    from garments.types.footwear import boots, sandal
    from garments.types.headgear import (
        head_landmarks_exact, head_rings, sculpted_faceplate,
        brim, crown_band, crest, horn, fan,
    )
    from garments.types.accoutrements import (
        blob, sash_with_tail, tube, strap, rosette,
    )


BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)


# ===========================================================================================================
# TIER SHARES & LABELS (non-pc_ shares sum to exact 1.00)
# ===========================================================================================================
IZIZ_TIER_SHARES = [
    ['peasant', 0.22],
    ['trade', 0.13],
    ['aedile', 0.07],
    ['noble', 0.06],
    ['flamen', 0.05],
    ['heliarch', 0.05],
    ['pontifex', 0.03],
    ['skirmisher', 0.07],
    ['legionary', 0.11],
    ['praetorian', 0.05],
    ['forgemaster_pilot', 0.04],
    ['watch', 0.07],
    ['crab_marine', 0.05],
    ['pc_legatus', 0.0],
]

IZIZ_TIER_LABELS = {
    'peasant': 'Imperial Commoner (Plebeius)',
    'trade': 'Guild Artisan & Factor (Artifex)',
    'aedile': 'Curule Aedile & Magistrate (Toga Praetexta)',
    'noble': 'Senatorial Patrician (Paludamentum & Dalmatica)',
    'flamen': 'Solar Flamen (Albogalerus & Sun-Orb Dalmatica)',
    'heliarch': 'Temple-Hill Solar Heliarch (Radiate Corona & Planeta)',
    'pontifex': 'Pontifex Maximus of the Sun (Kamelaukion & Aureole)',
    'skirmisher': 'Sun-Spear Skirmisher (Velites Mirror-Harness)',
    'legionary': 'Imperial Legionary (Galea & Lorica Segmentata)',
    'praetorian': 'Relic-Guard Praetorian (Hex-Plate Cataphract)',
    'forgemaster_pilot': 'Forgemaster Walker Pilot (Moderator Casque & Aegis Pack)',
    'watch': 'Watch Auxilia (MC-02 Copper-Sallet & Hex-Lamellar)',
    'crab_marine': 'Land-Crab Auxilia Marine (MC-07 Chitin-Carapace Guard)',
    'pc_legatus': 'Imperial Solar Legatus (PC Hero)',
}


# ===========================================================================================================
# SCOPED CUSTOM IZIZ MOTIFS (zero permanent mutation of paint.motif; all prefixed iziz_*)
# ===========================================================================================================
IZIZ_CUSTOM_MOTIFS = {
    'iziz_sun_clavus',
    'iziz_lorica_lame',
    'iziz_hex_relic',
    'iziz_pteruges_strip',
    'iziz_lamellar_watch',
    'iziz_mosaic_brocade',
    'iziz_chitin_scale',
}


def _srgb(hex_str):
    """Convert `#RRGGBB` sRGB hex directly into linear RGB tuple for `paint.py`."""
    h = hex_str.lstrip('#')
    return tuple((int(h[i:i + 2], 16) / 255.0) ** 2.2 for i in (0, 2, 4))


def _srgb_metal(hex_str):
    """Convert target sRGB metal hex into pre-specular linear RGB tuple (compensating `paint_strip` metal sheen)."""
    r, g, b = _srgb(hex_str)
    return (max(0.015, r * 0.78), max(0.015, g * 0.78), max(0.012, b * 0.76))


# Exact weapon- & shield-coordinated linear RGB swatches (`audit_iziz_colors.py` 1:1 baked texture match)
IZ_VERMILION = _srgb('#ac4c18')       # Legion scutum `#ac5518` warm imperial vermilion-madder (R > G > B, zero pink!)
IZ_BURNT_VERM = _srgb('#bc5819')      # Praetorian ornate shield `#bc5d19` warm burnt-vermilion
IZ_MADDER_RED = _srgb('#a6351b')      # Manuballista `#a92e20` & Legatus deep imperial madder-vermilion
IZ_OXBLOOD = _srgb('#9e2e1b')         # Crab corvus pike `#a12e1c` boarding oxblood-vermilion
IZ_WATCH_VERM = _srgb('#a74e15')      # Watch hexagonal shield `#a74e15` burnt-vermilion
IZ_OCHRE_GOLD = _srgb('#cfa044')      # Warm ochre-gold crest & Sun-Clavus highlight
IZ_ANTIQUE_BRASS = _srgb_metal('#a7802c')   # Legion scutum `#a7802c` & gladius `#99671a` antique brass
IZ_SOLAR_GOLD = _srgb_metal('#c79547')      # Praetorian ornate shield `#c79547` & sword `#bd8e4c` solar gold
IZ_LEGATUS_GOLD = _srgb_metal('#997d52')    # Centurion sword `#957d5b` & shield `#715938` burnished antique gold
IZ_LEGATUS_SLATE = _srgb_metal('#3b3e2c')   # Centurion shield `#393c2a` blackened bronze-charcoal
IZ_LEGATUS_SLATE_MAT = _srgb('#3b3e2c')     # Non-metal blackened bronze-slate base for hex-relic cuirass
IZ_OILED_STEEL = _srgb_metal('#7c7870')     # Warm oiled Roman steel (`#6d6760`..`#858078`, zero baby-blue!)
IZ_SILVER_RELIC = _srgb('#bfbcb2')          # Praetorian ornate sword `#bfbdb7` warm silver-ivory relic plate
IZ_WATCH_IRON = _srgb_metal('#6e6d6a')      # Watch hasta `#6e6d6a` dark oiled iron
IZ_WATCH_COPPER = _srgb_metal('#986428')    # Watch hexagonal shield `#8c6c29` hammered copper-bronze
IZ_CRAB_SLATE = _srgb('#58626c')            # Corvus pike `#757b88` weathered sea-slate chitin carapace
IZ_OLIVE_BRONZE = _srgb_metal('#6e6028')    # Corvus pike `#625623` antique olive-bronze
IZ_WALNUT_LEATHER = _srgb('#6b3610')        # Legion gladius `#793407` dark walnut-mahogany leather
IZ_SADDLE_UMBER = _srgb('#59381c')          # Dark oiled saddle-umber leather
IZ_SALT_CANVAS = _srgb('#cfc4ab')           # Weathered salt-cream marine canvas


def _iziz_custom_motif(style, w, h, fg, bg, aspect=1.0):
    ww = max(w, 1)
    hh = max(h, 1)
    img = np.empty((hh, ww, 3), dtype=np.float64)
    img[:] = bg
    yy, xx = np.mgrid[0:hh, 0:ww]
    u = (xx + 0.5) / ww
    v = (yy + 0.5) / hh

    if style == 'iziz_sun_clavus':
        img[:] = bg
        guard = (v < 0.18) | (v > 0.82)
        inner = (v >= 0.22) & (v <= 0.78)
        img[guard] = fg
        img[inner] = IZ_VERMILION
        rail = ((v >= 0.16) & (v < 0.22)) | ((v > 0.78) & (v <= 0.84))
        img[rail] = fg
        nx = max(2.0, round(3.0 * max(aspect, 0.4)))
        su = ((u * nx) % 1.0 - 0.5) * 2.0
        sv = ((v - 0.5) / 0.28)
        r = np.hypot(su, sv)
        th = np.arctan2(sv, su)
        rays = (r > 0.32) & (r < 0.78) & (((th / (2.0 * math.pi) * 16.0) % 1.0) < 0.46)
        disc = r <= 0.34
        img[inner & (rays | disc)] = fg
        img[inner & (r < 0.16)] = IZ_MADDER_RED
        clav_tex = sample_cultural_tex('tex.iziz_clavus_sun_orb', ww, hh, fg, bg, pal_blend=0.30)
        img = 0.52 * img + 0.48 * clav_tex

    elif style == 'iziz_lorica_lame':
        # Planished Roman steel girth-hoop micro-banding with lobate riveted brass hinge straps & embossed studs
        ny = max(6.0, round(7.5 / max(aspect, 0.4)))
        lv = (v * ny) % 1.0
        bg_arr = np.asarray(bg, dtype=np.float64)
        fg_arr = np.asarray(fg, dtype=np.float64)
        # Subtle planished steel curvature shading across each girth hoop
        planish = 1.0 + 0.11 * np.sin(lv * math.pi) + 0.03 * np.sin(u * 42.0 * math.pi)
        img = np.clip(bg_arr[None, None, :] * planish[:, :, None], 0.0, 1.0)
        # Crisp top bevel specular lip & deep overlap shadow groove under each stepped lame
        img[lv < 0.10] = np.clip(bg_arr * 1.22, 0.0, 1.0)
        img[(lv >= 0.10) & (lv < 0.16)] = 0.65 * bg_arr + 0.35 * fg_arr
        img[lv > 0.88] = np.clip(bg_arr * 0.44, 0.0, 1.0)
        # Articulated vertical brass hinge-straps with paired lobate terminals and embossed bronze/gold rivets
        nx = max(4.0, round(6.0 * max(aspect, 0.4)))
        lu = (u * nx) % 1.0
        du = np.abs(lu - 0.5)
        strap_body = (du < 0.055) & (lv >= 0.14) & (lv <= 0.86)
        lobe_top = np.hypot(du * 2.2, (lv - 0.26) * 1.8) < 0.19
        lobe_bot = np.hypot(du * 2.2, (lv - 0.74) * 1.8) < 0.19
        hinge_pin = (du < 0.085) & (np.abs(lv - 0.50) < 0.055)
        img[strap_body | lobe_top | lobe_bot] = fg_arr
        img[hinge_pin] = np.clip(fg_arr * 0.72, 0.0, 1.0)
        riv_top = np.hypot(du * 2.6, (lv - 0.26) * 2.1)
        riv_bot = np.hypot(du * 2.6, (lv - 0.74) * 2.1)
        riv = np.minimum(riv_top, riv_bot)
        img[riv < 0.14] = np.clip(fg_arr * 0.68, 0.0, 1.0)
        img[riv < 0.10] = np.clip(fg_arr * 1.25, 0.0, 1.0)

    elif style == 'iziz_hex_relic':
        # ~3.5 cm Ancient ceramic-titanium micro-hex tesserae respecting `bg` & `fg` palette
        nx = max(14.0, round(18.0 * max(aspect, 0.5)))
        ny = max(10.0, round(14.0 / max(aspect, 0.5)))
        gx = u * nx
        gy = v * ny
        row = np.floor(gy).astype(int)
        col = np.floor(gx + 0.5 * (row % 2)).astype(int)
        gx_off = (gx + 0.5 * (row % 2)) % 1.0 - 0.5
        gy_off = (gy % 1.0) - 0.5
        d_hex = np.maximum(np.abs(gx_off) * 1.1547 + np.abs(gy_off) * 0.5774, np.abs(gy_off) * 1.1547)
        anc_arr = np.asarray(bg, dtype=np.float64)
        fg_arr = np.asarray(fg, dtype=np.float64)
        facet_var = 1.0 + 0.045 * (((row * 7 + col * 13) % 5) - 2.0) / 2.0 - 0.07 * (d_hex ** 2)
        img = np.clip(anc_arr[None, None, :] * facet_var[:, :, None], 0.0, 1.0)
        bevel_hi = (d_hex > 0.38) & (d_hex <= 0.445) & ((gx_off + gy_off) < 0.0)
        bevel_lo = (d_hex > 0.38) & (d_hex <= 0.445) & ((gx_off + gy_off) >= 0.0)
        img[bevel_hi] = np.clip(anc_arr * 1.12, 0.0, 1.0)
        img[bevel_lo] = np.clip(anc_arr * 0.84, 0.0, 1.0)
        seam = d_hex > 0.445
        img[seam] = 0.78 * fg_arr + 0.22 * anc_arr
        r_nd = np.hypot(gx_off, gy_off)
        cap_cell = ((row % 4) == 0) & ((col % 4) == ((row // 4) * 2 % 4))
        img[(r_nd >= 0.11) & (r_nd < 0.165) & cap_cell] = fg_arr
        # Keep Aegis turquoise capacitor nodes only on cool-white Ancient pilot rigs; use warm solar-amber on military plate
        use_turq = float(anc_arr[2]) > float(anc_arr[0])
        img[(r_nd < 0.11) & cap_cell] = C['turq'] if use_turq else IZ_OCHRE_GOLD

    elif style == 'iziz_pteruges_strip':
        # Channeled Roman leather/brocade pteruges straps with double saddle-stitch rails & embossed metal studs
        nx = max(12.0, round(16.0 * max(aspect, 0.5)))
        lu = (u * nx) % 1.0
        bg_arr = np.asarray(bg, dtype=np.float64)
        fg_arr = np.asarray(fg, dtype=np.float64)
        strap_crown = 0.90 + 0.16 * np.sin(np.clip((lu - 0.08) / 0.84, 0.0, 1.0) * math.pi)
        img = np.clip(bg_arr[None, None, :] * strap_crown[:, :, None], 0.0, 1.0)
        gap = (lu < 0.08) | (lu > 0.92)
        bevel = ((lu >= 0.08) & (lu < 0.12)) | ((lu > 0.88) & (lu <= 0.92))
        stitch = (((lu >= 0.14) & (lu < 0.175)) | ((lu > 0.825) & (lu <= 0.86))) & (((v * 36.0) % 1.0) < 0.68)
        img[gap] = C['soot']
        img[bevel] = np.clip(bg_arr * 0.62, 0.0, 1.0)
        img[stitch] = fg_arr
        # Upper lappet overlap shadow at v ~ 0.43 + embossed metal stud bosses with specular centers
        img[(v > 0.42) & (v < 0.46) & (~gap)] = np.clip(bg_arr * 0.52, 0.0, 1.0)
        ny = max(4.0, round(5.5 / max(aspect, 0.5)))
        lv = (v * ny) % 1.0
        r_st = np.hypot((lu - 0.5) * 2.4, (lv - 0.5) * 2.4)
        img[(r_st >= 0.22) & (r_st < 0.29)] = np.clip(bg_arr * 0.50, 0.0, 1.0)
        img[r_st < 0.22] = np.clip(fg_arr * 0.82, 0.0, 1.0)
        img[r_st < 0.11] = np.clip(fg_arr * 1.18, 0.0, 1.0)

    elif style == 'iziz_lamellar_watch':
        # MC-02 Watch hammered copper-bronze & dark oiled iron imbricated lamellar plates with rawhide lacing
        nx = max(10.0, round(15.0 * max(aspect, 0.5)))
        ny = max(7.0, round(9.5 / max(aspect, 0.5)))
        gy = v * ny
        row = np.floor(gy).astype(int)
        gx = u * nx + 0.5 * (row % 2)
        col = np.floor(gx).astype(int)
        lu = (gx % 1.0) - 0.5
        lv = gy % 1.0
        bg_arr = np.asarray(bg, dtype=np.float64)
        fg_arr = np.asarray(fg, dtype=np.float64)
        # Alternating dark oiled iron salvage lames (~1 in 4 plates) matching `hasta` `#6e6d6a`
        is_salvage = ((row * 5 + col * 11) % 4) == 0
        plate_col = np.where(is_salvage[:, :, None], fg_arr[None, None, :], bg_arr[None, None, :])
        shade = 0.88 + 0.20 * np.sin(lv * math.pi) - 0.18 * (lu ** 2)
        img = np.clip(plate_col * shade[:, :, None], 0.0, 1.0)
        arch_d = np.hypot(lu * 1.85, (lv - 0.55) * 1.35)
        seam_v = (np.abs(lu) > 0.44) | (lv > 0.88)
        bevel_top = (lv < 0.12) & (np.abs(lu) <= 0.42)
        img[bevel_top] = np.clip(plate_col[bevel_top] * 1.20, 0.0, 1.0)
        img[seam_v | (arch_d > 1.02)] = np.clip(bg_arr * 0.36, 0.0, 1.0)
        # Burnt-vermilion & rawhide lacing thongs echoing hexagonal shield `#a74e15`
        lace = (np.abs(np.abs(lu) - 0.24) < 0.048) & ((lv < 0.25) | (lv > 0.73))
        img[lace] = IZ_WATCH_VERM
        r_rv = np.hypot(lu * 2.6, (lv - 0.46) * 2.6)
        img[r_rv < 0.18] = IZ_ANTIQUE_BRASS
        img[r_rv < 0.09] = np.clip( np.asarray(IZ_ANTIQUE_BRASS) * 1.35, 0.0, 1.0)

    elif style == 'iziz_mosaic_brocade':
        img[:] = bg
        nx = max(2.0, round(3.5 * max(aspect, 0.4)))
        ny = max(2.0, round(3.5 / max(aspect, 0.4)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = ((v * ny) % 1.0 - 0.5) * 2.0
        d = np.abs(gu) + np.abs(gv)
        r = np.hypot(gu, gv)
        img[(d > 0.88) & (d < 1.05)] = fg
        img[r < 0.28] = IZ_VERMILION
        img[r < 0.14] = fg
        broc_tex = sample_cultural_tex('tex.iziz_brocade', ww, hh, fg, bg, pal_blend=0.25)
        img = 0.42 * img + 0.58 * broc_tex

    elif style == 'iziz_chitin_scale':
        # Weathered sea-slate & dark kelp-verdigris crab carapace scutes rimmed in olive-bronze (`corvus_pike` match)
        bg_arr = np.asarray(bg, dtype=np.float64)
        fg_arr = np.asarray(fg, dtype=np.float64)
        nx = max(5.0, round(8.0 * max(aspect, 0.5)))
        ny = max(5.0, round(8.0 / max(aspect, 0.5)))
        gy = v * ny
        row = np.floor(gy).astype(int)
        su = ((u * nx + 0.5 * (row % 2)) % 1.0 - 0.5) * 2.0
        sv = (gy % 1.0) * 1.1
        r = np.hypot(su * 0.85, sv)
        shade = 0.86 + 0.22 * np.cos(np.clip(r, 0.0, 1.0) * 0.5 * math.pi)
        img = np.clip(bg_arr[None, None, :] * shade[:, :, None], 0.0, 1.0)
        rim = (r > 0.78) & (r < 0.96)
        seam = r >= 0.96
        rib = (np.abs(su) < 0.10) & (r < 0.78)
        img[rim] = fg_arr
        img[seam] = np.clip(bg_arr * 0.45, 0.0, 1.0)
        img[rib] = _srgb('#3d544b')

    return np.clip(img, 0.0, 1.0)


@contextmanager
def iziz_motif_scope():
    """Temporarily extend `paint.motif` with Iziz Roman-Imperial motifs during compilation."""
    orig_motif = paint_mod.motif

    def _wrapped_motif(style, w, h, fg, bg, aspect=1.0):
        if style in IZIZ_CUSTOM_MOTIFS:
            return _iziz_custom_motif(style, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped_motif
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# SHARED IZIZ PAINTS
# ===========================================================================================================
def _p_linen(base='cream', trim='sunorange', fabric='cloth.linen.sea'):
    return P(base, 0.04, [
        B('bottom', 0.0, 0.032, 'iziz_sun_clavus', 'gold', base),
        B('top', 0.0, 0.016, 'solid', trim),
    ], fabric=fabric)


def _p_clavus_robe(base='cream', accent='sunorange', fabric='cloth.silk'):
    return P(base, 0.04, [
        B('bottom', 0.0, 0.055, 'iziz_sun_clavus', 'gold', base),
        B('top', 0.0, 0.025, 'solid', accent),
    ], [
        PN(0.0, 1.0, 'iziz_mosaic_brocade', 'gold', base, 0.16),
    ], fabric=fabric)


def _p_lorica(base='steel', trim='bronze', fabric='metal.steel'):
    return P(base, 0.03, [
        B('top', 0.0, 0.022, 'solid', trim),
        B('bottom', 0.0, 0.026, 'solid', trim),
    ], [
        PN(0.0, 1.0, 'iziz_lorica_lame', trim, base, 0.36),
    ], fabric=fabric)


def _p_hex_relic(base='ancient', trim='bronze'):
    return P(base, 0.03, [
        B('top', 0.0, 0.022, 'solid', trim),
        B('bottom', 0.0, 0.024, 'solid', trim),
    ], [
        PN(0.0, 1.0, 'iziz_hex_relic', trim, base, 0.36),
    ], fabric='armor.ancient.hex_weave')


def _p_pteruges(base=IZ_VERMILION, trim=IZ_ANTIQUE_BRASS):
    return leathery(P(base, 0.05, [
        B('bottom', 0.0, 0.025, 'solid', trim),
        B('top', 0.0, 0.016, 'solid', trim),
    ], [
        PN(0.0, 1.0, 'iziz_pteruges_strip', trim, base, 0.32),
    ], fabric='leather.pteruges.studded'))


def _p_watch_lamellar():
    return P(IZ_WATCH_COPPER, 0.03, [
        B('top', 0.0, 0.020, 'solid', IZ_WATCH_IRON),
        B('bottom', 0.0, 0.024, 'solid', IZ_WATCH_VERM),
    ], [
        PN(0.0, 1.0, 'iziz_lamellar_watch', IZ_WATCH_IRON, IZ_WATCH_COPPER, 0.34),
    ], fabric='metal.bronze')


def _p_chitin_armor():
    return P(IZ_CRAB_SLATE, 0.05, [
        B('top', 0.0, 0.020, 'solid', IZ_OLIVE_BRONZE),
        B('bottom', 0.0, 0.024, 'solid', IZ_OXBLOOD),
    ], [
        PN(0.0, 1.0, 'iziz_chitin_scale', IZ_OLIVE_BRONZE, IZ_CRAB_SLATE, 0.18),
    ], fabric='leather.chitin.carapace')


def _p_bronze(base='bronze', fabric='metal.bronze'):
    return P(base, 0.03, fabric=fabric)


def _p_gold(base='gold'):
    return P(base, 0.02, fabric='metal.gold')


def _p_leather(base='saddle', trim='bronze'):
    return leathery(P(base, 0.05, [
        B('bottom', 0.0, 0.016, 'solid', trim),
    ], fabric='leather.cuir_bouilli'))


def _p_paludamentum(base='sunorange', trim='gold'):
    return P(base, 0.04, [
        B('bottom', 0.0, 0.050, 'iziz_sun_clavus', trim, base),
        B('top', 0.0, 0.018, 'solid', trim),
    ], fabric='cloth.silk')


def _assemble(gid, label, slot, parts, covers_hair=False, covers_face=False, open_torso=False, legged=False):
    """Wrap `assemble_garment` while preserving `made_by: 'garments'` for regression & manifest checks."""
    ent = assemble_garment(
        gid, label, slot, 'izani', parts,
        covers_hair=covers_hair, covers_face=covers_face,
        open_torso=open_torso, legged=legged,
    )
    ent['made_by'] = 'garments'
    return ent


# ===========================================================================================================
# PROVEN LAYER-SAFE GEOMETRY HELPERS (ZERO BLEED, ZERO SUNKEN PACKS, ZERO BALD OCCIPUTS)
# ===========================================================================================================
def _host_anchor(host_part, target_pt):
    if isinstance(host_part, (list, tuple)):
        pts = np.vstack([hp.P.reshape(-1, 3) for hp in host_part if hp is not None and getattr(hp, 'P', None) is not None])
    else:
        pts = host_part.P.reshape(-1, 3)
    idx = int(np.argmin(np.linalg.norm(pts - np.asarray(target_pt, dtype=np.float64), axis=1)))
    return pts[idx].copy()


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
    """Dense subdivided bare-body trunk surface points for waist/hip clearance checks."""
    CO = core.CO
    TRIS = core.BT
    v_mask = (CO[:, 2] >= core.WAIST - 0.12) & (CO[:, 2] <= core.TOP + 0.05) & (np.abs(CO[:, 0]) <= 0.25)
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


def _pre_expand_trunk_for_sleeves(trunk_pt, slv_parts):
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


def _iziz_sleeves(gid, end, paint, ease=0.017, ease_end=None, rows=12, n=24, rmax=0.135):
    """Tapered Iziz sleeves (`ease=0.017 -> ease_end=0.009` on wrist sleeves) with deep shoulder-root tuck."""
    if ease_end is None:
        ease_end = 0.009 if end in ('wrist', 'gauntlet') else 0.012
    out = []
    for s in (L, R):
        a, e, h = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
        if end == 'elbow':
            path = [a, a + (e - a) * 0.92]
        elif end == 'gauntlet':
            path = [a, e, e + (h - e) * 0.80]
        elif end == 'wrist':
            path = [a, e, h - (h - e) * 0.10]
        else:
            path = [a, a + (e - a) * float(end)]
        out.append(limb_tube(
            f'{gid}_sleeve_{s[0]}', None, None, ease, paint, n=n, rows=rows,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=rmax, role='sleeve', side=s[0],
        ))
    return out


def _proud_shawl(name, width, paint, host_parts, drop=0.090, v_point=False, clearance=0.0098):
    """52-col proud shoulder shawl / superhumeral / gorget clamped medial to acromion (+9.8mm proud, <13mm hover)."""
    sh = collar_disc(name, min(float(width), 0.125), paint, drop=min(float(drop), 0.100),
                     rows=9, n=52, scallop=0.0, ease=0.022)
    sh.P[0, :, 2] += 0.006
    sh.P[1, :, 2] += 0.003
    R_s, C_s = sh.P.shape[:2]
    if v_point:
        angs = np.linspace(0.0, 2.0 * math.pi, C_s, endpoint=False)
        front_v = np.power(np.clip(-np.cos(angs), 0.0, 1.0), 3.0)
        for r_i in range(1, R_s):
            s_u = r_i / float(R_s - 1)
            sh.P[r_i, :, 2] -= 0.024 * (s_u ** 1.2) * front_v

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
                if abs(dy_cl) <= 0.065 and pz >= core.SHOULDER - 0.035:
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


def _proud_crossed_sash(name, paint, host_parts, width=0.072, clearance=0.0098):
    """64-col proud diagonal toga praetexta / imperial loros / mirror-harness (+9.8mm proud, <14mm hover)."""
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    surf = _dense_surface_pts(host_parts)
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
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.085]]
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


def _proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0092, extra_kilt_ease=0.0):
    """52-col proud waist cingulum/cincture/belt (`+9.2mm` proud, `role='band'`, `no_conform=True`)."""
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
    return b_pt


def _proud_pouch_belt(gid, belt_paint, pouch_paint, host_parts, z_bot=None, z_top=None, clearance=0.0092, extra_kilt_ease=0.0):
    """52-col proud waist belt with two sculpted utility pouches seated flush onto the belt surface."""
    zb = core.WAIST - 0.045 if z_bot is None else z_bot
    zt = core.WAIST + 0.026 if z_top is None else z_top
    belt = _proud_belt(f'{gid}_belt', zb, zt, belt_paint, host_parts, clearance=clearance, extra_kilt_ease=extra_kilt_ease)
    parts = [belt]
    c_mid = spine_at(0.5 * (zb + zt))
    for k, d_raw in enumerate((np.array([-0.82, -0.57, 0.0]), np.array([0.88, -0.47, 0.0]))):
        d_u = d_raw / np.linalg.norm(d_raw)
        p_anc = _host_anchor(belt, c_mid + d_u * 0.18)
        pch = blob(f'{gid}_pouch{k}', p_anc + d_u * 0.008, (0.068, 0.034, 0.072), pouch_paint,
                   n=12, rows=6, out=d_u, role='trinket')
        pch.no_conform = True
        parts.append(pch)
    return parts


def _proud_sash_with_tail(gid, sash_paint, tail_paint, host_parts, clearance=0.0092):
    """52-col proud silk cummerbund sash with seated hip-knot bolster and 3D double-sided hanging sash ribbon."""
    _, knot_orig, t_pt = sash_with_tail(gid, sash_paint, tail_paint, ease=0.022, tail=0.28)
    sash_band = _proud_belt(f'{gid}_sash', core.WAIST - 0.044, core.WAIST + 0.030, sash_paint, host_parts, clearance=clearance)
    d_kn = np.array([0.85, -0.50, 0.0], dtype=np.float64)
    d_kn /= np.linalg.norm(d_kn)
    p_anch = _host_anchor(sash_band, knot_orig.P.mean(axis=(0, 1)))
    knot_pt = blob(f'{gid}_sash_knot', p_anch + d_kn * 0.007, (0.064, 0.034, 0.062), sash_paint,
                   n=12, rows=6, out=d_kn, role='trinket')
    knot_pt.no_conform = True
    return [sash_band, knot_pt, t_pt]


def _push_arm_out(part, side, dr=0.011):
    """Push upper-arm pauldron Part radially outward from `Arm -> ForeArm` axis so sleeves never bleed through."""
    a, e = J(side + 'Arm'), J(side + 'ForeArm')
    ax = e - a
    ax_u = ax / max(float(np.linalg.norm(ax)), 1e-6)
    x_lim = abs(float(a[0])) - 0.014
    P_new = part.P.copy()
    for r in range(P_new.shape[0]):
        for c in range(P_new.shape[1]):
            v = P_new[r, c] - a
            proj = float(np.dot(v, ax_u))
            rad_v = v - ax_u * proj
            rn = float(np.linalg.norm(rad_v))
            if rn > 1e-6:
                P_new[r, c] = P_new[r, c] + (rad_v / rn) * float(dr)
            if abs(float(P_new[r, c, 0])) < x_lim:
                P_new[r, c, 0] = math.copysign(x_lim, float(a[0]))
    part.P = P_new
    return part


def _iziz_pauldrons(gid, plate_paint, trim_paint=None, sides=(L, R), lames=3, ease=0.024, dr=0.011):
    """Articulated Roman-Imperial shoulder cops & lames pushed cleanly outside sleeves and lateral to gorget."""
    out = []
    for s in sides:
        pts = articulated_pauldron(gid, s, plate_paint, trim_paint=trim_paint, lames=lames, haute_piece=False, ease=ease)
        for pt in pts:
            out.append(_push_arm_out(pt, s, dr=dr))
    return out


def _expand_cuffs(parts_or_part, extra=0.0070):
    """Expand forearm bracers/vambraces/cuffs radially outward (`+7.0mm`) so tapered sleeves never bleed through."""
    plist = parts_or_part if isinstance(parts_or_part, (list, tuple)) else [parts_or_part]
    for pt in plist:
        if pt is None or getattr(pt, 'P', None) is None or pt.P.ndim != 3:
            continue
        nm = getattr(pt, 'name', '')
        if any(tok in nm for tok in ('bracer', 'trim', 'vambrace', 'couter', 'cuff')):
            for r_i in range(pt.P.shape[0]):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + extra) / np.maximum(nrm, 1e-6))
    return parts_or_part


def _sealed_full_gloves(gid, cuff_paint, hand_paint, finger_paint=None, f0=0.48, ease=0.018):
    """Articulated gauntlets/gloves with `+7.5mm` forearm cuff clearance and sealed distal wrist rim."""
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
                    pt.P[r_i] = ctr + d * ((nrm + 0.0075) / np.maximum(nrm, 1e-6))
        elif '_palm_' in nm:
            for r_i in (0, 1, 2):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + 0.0038) / np.maximum(nrm, 1e-6))
    return pts


def _iziz_bracers(gid, paint_main, paint_trim=None, length_f=0.46):
    """Paired forearm cuffs/bracers expanded `+7.0mm` outside tapered wrist sleeves."""
    parts = []
    for side in (L, R):
        tag = 'L' if side == L else 'R'
        e_j = J(f'{side}ForeArm')
        w_j = J(f'{side}Hand')
        a = e_j + (1.0 - length_f) * (w_j - e_j)
        b = w_j - 0.03 * (w_j - e_j)
        parts.append(limb_tube(
            f'{gid}_bracer_{tag}', a, b, 0.015, paint_main, n=20, rows=8, ease_end=0.014, side=tag,
        ))
        if paint_trim is not None:
            parts.append(limb_tube(
                f'{gid}_trim_{tag}', a + 0.06 * (b - a), a + 0.28 * (b - a), 0.018, paint_trim,
                n=20, rows=4, ease_end=0.018, side=tag,
            ))
    return _expand_cuffs(parts, extra=0.0070)


def _iziz_vambraces(gid, plate_paint, trim_paint=None, couter=True):
    """Sculpted forearm plate vambraces seated +7..11mm outside tapered sleeves while staying <=16.5mm (<18mm) off forearm skin."""
    return _expand_cuffs(sculpted_vambraces(gid, plate_paint, trim_paint=trim_paint, couter=couter, ease=0.0145), extra=0.0018)


def _iziz_trousers(gid, paint, ease=0.011, ease_end=0.009, bag=0.004, cuff=None, ankle_f=None):
    """Tailored Roman-Imperial *braccae* / *feminalia* reaching `WAIST + 0.020` cleanly under waist belts."""
    cuff_use = (core.ANKLE + 0.020) if (cuff is None and ankle_f is None) else cuff
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cuff_use, ankle_f=ankle_f, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _iziz_pteruges_kilt(gid, kilt_paint, under_paint, z_bot=None):
    """Roman military *pteruges* war-kilt (`z_top = WAIST + 0.018`) cleanly overlapping the waist cingulum."""
    if z_bot is None:
        z_bot = core.KNEE + 0.055
    z_top = core.WAIST + 0.018
    parts = _iziz_trousers(f'{gid}_sub', under_paint, ease=0.010, ease_end=0.009, bag=0.003, ankle_f=0.58)
    kilt = torso_tube(
        f'{gid}_pteruges', z_bot, z_top, 0.022, kilt_paint,
        n=42, rows=14, hang_from=core.WAIST - 0.025, flare=0.062,
    )
    parts.append(kilt)
    return parts


def _iziz_cape(name, z_bot, paint, flare=0.12, host_torso=None):
    """Dorsal *paludamentum* / *pluviale* seated +15mm behind the paired `torso` upper back (`<36mm` Gate 5B & `>-4mm` clip),
    monotonically non-dipping across the lumbar spine (Gate 5D), and sweeping smoothly to `+84..90mm`
    behind bare glutes/robe-skirts by `CROTCH` (`stiff=0.88`, `no_conform=True`)."""
    pt = cape(name, z_bot, paint, ease=0.024, flare=0.11, rows=28, n=38, stiff=0.88, back_push=0.0)
    R_p, C_p = pt.P.shape[:2]
    z_sh_lo = core.SHOULDER - 0.180
    z_cr = core.CROTCH

    # 1. Conform scapular rows (`SHOULDER - 0.180 <= z <= SHOULDER - 0.030`) to +8mm behind paired `torso` dorsal surface
    #    while keeping the top collar clasp (`k <= 3`, `z > SHOULDER - 0.015`) close (<24mm off bare collar for core.py Check)!
    if host_torso is not None:
        dorsal_hosts = [hp for hp in host_torso if getattr(hp, 'role', None) != 'pauldron']
        t_surf = _dense_surface_pts(dorsal_hosts)
        if t_surf is not None and len(t_surf):
            tb_pts = t_surf[(t_surf[:, 1] > 0.035) & (np.abs(t_surf[:, 0]) <= 0.155)]
            if len(tb_pts):
                for k in range(R_p):
                    z_r = float(pt.P[k, :, 2].mean())
                    w_top_keep = float(np.clip((core.SHOULDER - 0.014 - z_r) / 0.014, 0.0, 1.0))
                    if w_top_keep > 0.02 and z_r >= z_sh_lo - 0.015:
                        w_lo = 1.0 if z_r >= z_sh_lo else max(0.0, (z_r - (z_sh_lo - 0.015)) / 0.015)
                        w_u = w_top_keep * w_lo
                        y_row = pt.P[k, :, 1].copy()
                        for j in range(C_p):
                            px, py, pz = float(pt.P[k, j, 0]), float(pt.P[k, j, 1]), float(pt.P[k, j, 2])
                            near_tb = tb_pts[
                                (np.abs(tb_pts[:, 0] - px) <= 0.020)
                                & (np.abs(tb_pts[:, 2] - pz) <= 0.016)
                            ]
                            if len(near_tb):
                                y_tb = float(np.percentile(near_tb[:, 1], 95))
                                y_want = y_tb + 0.0085
                                y_row[j] = (1.0 - w_u) * py + w_u * y_want
                        if C_p >= 6:
                            y_sm = y_row.copy()
                            y_sm[1:-1] = 0.60 * y_row[1:-1] + 0.20 * (y_row[:-2] + y_row[2:])
                            y_row = y_sm
                        pt.P[k, :, 1] = y_row

    # 2. Enforce Gate 5D midline smoothness (`|x| <= 0.085`: max `-8.7mm` per 6cm > `-11mm`, normalized by row dz)
    for k in range(2, R_p):
        z_r = float(pt.P[k, :, 2].mean())
        if z_sh_lo < z_r <= core.SHOULDER - 0.040:
            dz_k = max(0.015, float(pt.P[k - 1, :, 2].mean()) - z_r)
            mid_step = 0.145 * dz_k
            for j in range(C_p):
                ax = abs(float(pt.P[k, j, 0]))
                max_in = mid_step if ax <= 0.082 else (mid_step + 0.012 * min(1.0, (ax - 0.082) / 0.040))
                if pt.P[k, j, 1] < pt.P[k - 1, j, 1] - max_in:
                    pt.P[k, j, 1] = pt.P[k - 1, j, 1] - max_in

    # 3. Below Gate 5B window (`z < SHOULDER - 0.180`), sweep smoothly outward in +Y to reach >= +84mm behind bare glutes by CROTCH
    glute_m = (np.abs(core.CO[:, 0]) <= 0.14) & (np.abs(core.CO[:, 2] - z_cr) <= 0.045) & (core.CO[:, 1] > 0.04)
    y_glute = float(core.CO[glute_m, 1].max()) if glute_m.any() else 0.140
    y_target_cr = y_glute + 0.086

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
            t_s = t_mid ** 1.08
            y_ramp = y_anchor + np.maximum(0.032, y_target_cr - y_anchor) * t_s
            pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], y_ramp)
        else:
            t_low = min(1.0, (z_cr - z_r) / 0.65)
            y_cr_row = np.maximum(pt.P[k - 1, :, 1], y_target_cr)
            pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], y_cr_row + 0.018 * t_low)
        pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], pt.P[k - 1, :, 1] + 0.0010)

    z_lim = float(core.J('Spine1')[2]) - 0.030
    r_spine = int(np.argmin(np.abs(pt.P[:, :, 2].mean(axis=1) - z_lim)))
    while r_spine < R_p - 3 and float(pt.P[r_spine, :, 2].max()) + 0.02 >= float(core.J('Spine1')[2]) - 1e-4:
        r_spine += 1
    pt.cloth = {'start': r_spine, 'stiff': 0.88, 'layer': 2}
    pt.no_conform = True
    return pt


def _mark_rigid_dorsal(parts):
    """Lock all rigid Spine2 dorsal pack parts (`no_conform=True`, `role='drape'`) so `core.py` `D_back` never pulls them inward."""
    for pt in parts:
        if pt is not None:
            pt.no_conform = True
            pt.role = 'drape'
    return parts


def _dorsal_pad(gid, pad_paint, z_off=-0.015, pad_size=(0.20, 0.044, 0.24), clearance=0.053, host_torso=None):
    """Coat-clearing `Spine2` dorsal backing pad (`>=52mm` off bare back skin AND `>=10mm` clear behind paired `torso`)."""
    c_sp = spine_at(core.CHEST + z_off)
    anc = surface_out(c_sp, BACK_DIR, max(float(clearance), 0.052) + 0.14 * pad_size[1], bvh=core.BVH_T)
    if host_torso is not None:
        t_surf = _dense_surface_pts(host_torso)
        if t_surf is not None and len(t_surf):
            hw = max(pad_size[0] * 0.60, 0.135)
            hh = max(pad_size[2] * 0.60, 0.155)
            m_t = (
                (t_surf[:, 1] > 0.035)
                & (np.abs(t_surf[:, 0]) <= hw)
                & (np.abs(t_surf[:, 2] - float(anc[2])) <= hh)
            )
            if m_t.any():
                y_torso_max = float(t_surf[m_t, 1].max())
                # Inner face of blob sits at `anc[1] - 0.125 * pad_size[1]`; seat it >= 10mm behind `y_torso_max`
                min_anc_y = y_torso_max + 0.010 + 0.125 * pad_size[1]
                if float(anc[1]) < min_anc_y:
                    anc = np.array([float(anc[0]), min_anc_y, float(anc[2])], dtype=np.float64)
    pad = blob(f'{gid}_dpad', anc, pad_size, pad_paint, n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    return pad, anc


def _iziz_dorsal_pack(gid, pack_paint, trim_paint, strap_paint, dims=(0.22, 0.105, 0.24),
                      bedroll_paint=None, canisters=False, clearance=0.054, host_torso=None):
    """Coat-clearing rigid dorsal pack on full-footprint `_dorsal_pad` with optional bedroll or cooling coils."""
    pad_w = max(0.19, dims[0] * 0.92)
    pad_h = max(0.22, dims[2] * 0.92)
    pad, anc = _dorsal_pad(gid, strap_paint, z_off=-0.020, pad_size=(pad_w, 0.044, pad_h),
                           clearance=clearance, host_torso=host_torso)
    c_pack = anc + BACK_DIR * (0.020 + 0.14 * dims[1])
    parts = [
        pad,
        blob(f'{gid}_body', c_pack, dims, pack_paint, n=18, rows=9, out=BACK_DIR, rigid_joint='Spine2'),
        blob(f'{gid}_band', c_pack + BACK_DIR * 0.004, (dims[0] * 1.04, dims[1] * 1.04, dims[2] * 0.24),
             trim_paint, n=18, rows=5, out=BACK_DIR, rigid_joint='Spine2'),
    ]
    if bedroll_paint is not None:
        top_c = c_pack + np.array([0.0, 0.012, dims[2] * 0.46])
        hw = dims[0] * 0.56
        parts.append(tube(
            f'{gid}_roll',
            [top_c - np.array([hw, 0.0, 0.0]), top_c, top_c + np.array([hw, 0.0, 0.0])],
            0.036, bedroll_paint, n=14, rigid_joint='Spine2',
        ))
    if canisters:
        for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
            cc = c_pack + np.array([sgn * dims[0] * 0.46, 0.014, 0.0])
            hh = dims[2] * 0.38
            parts.append(tube(
                f'{gid}_coil_{tag}',
                [cc - np.array([0.0, 0.0, hh]), cc, cc + np.array([0.0, 0.0, hh])],
                0.025, trim_paint, n=12, rigid_joint='Spine2',
            ))
    return _mark_rigid_dorsal(parts)


def _solar_pectoral_boss(gid, paint_boss, paint_rim, host_parts, radius=0.050):
    """Flush-seated embossed Roman Solar-Mirror pectoral medallion anchored cleanly outside all chest/sash/gorget layers."""
    z_c = core.CHEST - 0.015
    surf = _dense_surface_pts(host_parts)
    y_front = None
    if surf is not None and len(surf):
        m = (
            (np.abs(surf[:, 0]) <= radius * 0.92)
            & (np.abs(surf[:, 2] - z_c) <= radius * 0.92)
            & (surf[:, 1] < 0.0)
        )
        if m.any():
            y_front = float(surf[m, 1].min())
    if y_front is None:
        p_def = chest_front(z_c, 0.028)
        y_front = float(p_def[1])
    p = np.array([0.0, y_front - 0.005, z_c], dtype=np.float64)
    side = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    rim = rosette(f'{gid}_boss_rim', p, FRONT, side, radius=radius, paint=paint_rim, n=16, thick=0.010, rigid_joint='Spine2')
    core_b = rosette(f'{gid}_boss_core', p + FRONT * 0.004, FRONT, side, radius=radius * 0.62, paint=paint_boss, n=12, thick=0.010, rigid_joint='Spine2')
    rim.role = 'trinket'
    core_b.role = 'trinket'
    rim.no_conform = True
    core_b.no_conform = True
    return [rim, core_b]


# ===========================================================================================================
# SHARED HEADGEAR PRIMITIVES (OCCIPITAL SKULLCAPS, GALEAE, RADIATE CORONAE & BARE CIRCLETS)
# ===========================================================================================================
def _head_basis():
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


def _iziz_skullcap_crown(name, paint, f_brow=0.61, f_low=-0.09, high=1.14, ease=0.018, rows=16, n=38, bulge=0.0, peak_back=0.0):
    """Watertight occipital-covering cap/galerus/coif dome using fixed mid-cranium spherical raycasts
    (`~18-22 mm` above bare skull crown on both male & female, zero crown bulb/plug, `REAR_SCALP_BALD == 0 px`)."""
    a, b, up, bk, left, f_nose, f_eyes, _, f_crown_lm, _ = head_landmarks_exact()
    H = max(0.16, float(np.linalg.norm(b - a)))
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.09, 0.60)
    ease_use = max(float(ease), 0.0175)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    f_rim = np.full(n, float(f_low), dtype=np.float64)
    half_span = 0.54 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = f_low + (f_brow_use - f_low) * (w ** 0.78)

    c_dome = a + up * (max(f_brow_use, 0.58) * H)
    extra_tiara = max(0.0, (float(high) - 1.12) * H * 1.35) if float(high) >= 1.17 else 0.0

    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        t_eq = first_hit(c_dome + d * 0.24, -d, maxd=0.24, bvh=core.BVH)
        rh_eq = (0.24 - float(t_eq)) if t_eq is not None else None
        r_eq[j] = float(rh_eq) if (rh_eq is not None and 0.035 < rh_eq < 0.185) else 0.088

    R_raw = np.zeros((rows, n), dtype=np.float64)
    valid_m = np.zeros((rows, n), dtype=bool)
    C_orig = np.zeros((rows, n, 3), dtype=np.float64)
    D_dir = np.zeros((rows, n, 3), dtype=np.float64)

    for i in range(rows):
        v = i / float(max(rows - 1, 1))
        for j, d in enumerate(ds):
            if v <= 0.28:
                u_low = v / 0.28
                c_row = (1.0 - u_low) * (a + up * (float(f_rim[j]) * H)) + u_low * c_dome
                ray_d = d
            else:
                c_row = c_dome + up * (extra_tiara * ((v - 0.28) / 0.72))
                elev = ((v - 0.28) / 0.72) * (0.5 * math.pi)
                ray_d = math.cos(elev) * d + math.sin(elev) * up
            ray_d = ray_d / max(float(np.linalg.norm(ray_d)), 1e-9)
            t_in = first_hit(c_row + ray_d * 0.24, -ray_d, maxd=0.24, bvh=core.BVH)
            r_hit = (0.24 - float(t_in)) if t_in is not None else None
            if r_hit is not None and 0.025 < r_hit < 0.190:
                R_raw[i, j] = float(r_hit)
                valid_m[i, j] = True
            else:
                R_raw[i, j] = r_eq[j] * (0.92 if v <= 0.28 else 0.85)
            C_orig[i, j] = c_row
            D_dir[i, j] = ray_d

        if not valid_m[i].all() and valid_m[i].any():
            vi = np.nonzero(valid_m[i])[0]
            ang_ext = np.concatenate([angles[vi] - 2.0 * math.pi, angles[vi], angles[vi] + 2.0 * math.pi])
            R_raw[i] = np.interp(angles, ang_ext, np.tile(R_raw[i, vi], 3))

    R_grid = R_raw.copy()
    for _ in range(3):
        R_sm = 0.50 * R_grid + 0.25 * (np.roll(R_grid, 1, axis=1) + np.roll(R_grid, -1, axis=1))
        R_sm[1:-1, :] = 0.50 * R_sm[1:-1, :] + 0.25 * (R_sm[:-2, :] + R_sm[2:, :])
        R_grid = np.maximum(R_raw, R_sm)

    t_zen = first_hit(c_dome + up * 0.24, -up, maxd=0.24, bvh=core.BVH)
    r_zen = float(0.24 - t_zen) if (t_zen is not None and 0.03 < (0.24 - t_zen) < 0.16) else float(R_grid[-1].mean())
    r_zen = max(r_zen, float(R_grid[-1].mean()))

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        v = i / float(max(rows - 1, 1))
        crown_swell = float(bulge) * (math.sin(math.pi * min(1.0, max(0.0, (v - 0.14) / 0.80))) ** 0.85)
        pk_shift = bk * (float(peak_back) * (v ** 1.4))
        for j, d in enumerate(ds):
            if i == rows - 1:
                Q[i, j] = c_dome + up * (r_zen + ease_use + extra_tiara + float(bulge) * 0.35) + pk_shift + d * 0.0020
            else:
                Q[i, j] = C_orig[i, j] + D_dir[i, j] * (R_grid[i, j] + ease_use + crown_swell) + pk_shift
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _iziz_circlet(gid, band_paint, gem_paint, leaves=False, wings=False):
    """Snug bare-head Roman laurel circlet / *Velites* war-diadem (`f = 0.66..0.75`, `ease=0.004`, `<12mm` Gate 2D, `covers_hair=False`)."""
    band_pt = head_rings(f'{gid}_band', 0.66, 0.75, 0.004, band_paint, n=38, rows=5)
    parts = [band_pt]
    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()
    ring_mid = band_pt.P[len(band_pt.P) // 2]

    p_f, out_f = _ring_pt_along(ring_mid, fwd)
    side_f = np.cross(up, out_f)
    side_f /= max(np.linalg.norm(side_f), 1e-6)
    parts.append(rosette(
        f'{gid}_brow_orb', p_f + out_f * 0.002, out_f, side_f,
        radius=0.014, paint=gem_paint, n=12, thick=0.007, rigid_joint='Head',
    ))

    if leaves:
        for ang_deg in (-75, -50, -25, 25, 50, 75):
            ang = math.radians(ang_deg)
            d_dir = fwd * math.cos(ang) + rgt * math.sin(ang)
            p_b, out_b = _ring_pt_along(ring_mid, d_dir)
            s_v = np.cross(up, out_b)
            s_v /= max(np.linalg.norm(s_v), 1e-6)
            parts.append(rosette(
                f'{gid}_leaf_{ang_deg}', p_b + out_b * 0.002 + up * 0.003,
                out_b, s_v, radius=0.010, paint=band_paint, n=8, thick=0.004, rigid_joint='Head',
            ))

    if wings:
        # Sculpted bronze temple sun-wings welded directly into the lateral band so they never float or pierce hair
        bk = -fwd
        for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
            side_v = rgt * sgn
            p_w, _ = _ring_pt_along(ring_mid, side_v * 0.94 + fwd * 0.28)
            rows_w, cols_w = 5, 8
            Qw = np.zeros((rows_w, cols_w, 3), dtype=np.float64)
            for ri in range(rows_w):
                vr = ri / float(rows_w - 1) - 0.35
                for cj in range(cols_w):
                    uc = cj / float(cols_w - 1)
                    Qw[ri, cj] = (
                        p_w
                        + side_v * (0.048 * uc + 0.002)
                        + bk * (0.042 * (uc ** 1.15))
                        + up * (0.022 * (uc ** 1.4) - vr * 0.036 * (0.55 + 0.45 * uc))
                    )
            parts.append(Part(f'{gid}_wing_{tag}', Qw, False, ['body'] * rows_w, band_paint, rigid_joint='Head'))
    return parts


def _iziz_radiate_crown(gid, skull_paint, band_paint, gem_paint, n_rays=12, ray_len=0.062, f_low=-0.06):
    """Occipital-covered Sol Invictus / Patrician solar crown (`covers_hair=True`, zero `HAIR_IN_CROWN`, zero `REAR_SCALP_BALD`)."""
    skull = _iziz_skullcap_crown(f'{gid}_skullcap', skull_paint, f_brow=0.62, f_low=f_low, high=1.13, ease=0.018, rows=15, n=38)
    diadem = crown_band(f'{gid}_diadem', band_paint, 0.62, 0.72, ease=0.020, flare=0.005, rows=4, n=38)
    parts = [skull, diadem]
    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()
    ring_mid = diadem.P[len(diadem.P) // 2]
    ring_top = diadem.P[0]

    p_f, out_f = _ring_pt_along(ring_mid, fwd)
    side_f = np.cross(up, out_f)
    side_f /= max(np.linalg.norm(side_f), 1e-6)
    parts.append(rosette(
        f'{gid}_brow_orb', p_f + out_f * 0.003, out_f, side_f,
        radius=0.016, paint=gem_paint, n=12, thick=0.008, rigid_joint='Head',
    ))

    for i in range(n_rays):
        ang = -0.58 * math.pi + (1.16 * math.pi) * (i / max(n_rays - 1, 1))
        d_dir = fwd * math.cos(ang) + rgt * math.sin(ang)
        p_t, out_t = _ring_pt_along(ring_top, d_dir)
        h_scale = 1.0 - 0.28 * abs(ang) / (0.58 * math.pi)
        r_dir = out_t * 0.44 + up * 0.90
        r_dir /= max(np.linalg.norm(r_dir), 1e-6)
        p0 = p_t - up * 0.006 - out_t * 0.002
        p1 = p_t + r_dir * (0.52 * ray_len * h_scale)
        p2 = p_t + r_dir * (ray_len * h_scale)
        parts.append(horn(
            f'{gid}_ray_{i}', [p0, p1, p2], 0.0072, 0.0014,
            band_paint, n=8, rows=5, rigid_joint='Head',
        ))
    return parts


def _iziz_galea(gid, bowl_paint, trim_paint, crest_paint=None, transverse=False,
                visor_paint=None, cheek_guards=True, neck_guard=True, brow_f=0.61, f_low=-0.10):
    """Roman Imperial Gallic / Praetorian *galea* with full occipital bowl (`f_low=-0.10`), brow peak, nape flange, bucculae & crest."""
    bp_m = dict(bowl_paint)
    if not (bp_m.get('fabric') or '').startswith(('metal.', 'armor.')):
        bp_m['fabric'] = 'metal.steel'
    tp_m = dict(trim_paint)
    if not (tp_m.get('fabric') or '').startswith(('metal.', 'armor.')):
        tp_m['fabric'] = 'metal.bronze'

    bowl = _iziz_skullcap_crown(f'{gid}_bowl', bp_m, f_brow=brow_f, f_low=f_low, high=1.14, ease=0.019, rows=16, n=40)
    brow_rib = crown_band(f'{gid}_brow_rib', tp_m, brow_f, brow_f + 0.07, ease=0.022, flare=0.006, rows=4, n=40)
    parts = [bowl, brow_rib]
    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()

    if visor_paint is not None:
        vp_m = dict(visor_paint)
        if not (vp_m.get('fabric') or '').startswith(('metal.', 'armor.')):
            vp_m['fabric'] = 'metal.bronze'
        fp = sculpted_faceplate(
            f'{gid}_visor', vp_m, f_top=brow_f + 0.05, f_bot=-0.04,
            ease=0.018, span=0.48, rows=14, cols=21,
            brow_relief=0.012, nose_relief=0.018, cheek_relief=0.009, chin_relief=0.010,
        )
        parts.append(fp)
        Q = fp.P
        p_slit = P('soot', 0.02)
        for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
            e_pts = [Q[5, int(round((0.5 + 0.5 * sgn * u) * (Q.shape[1] - 1)))] + fwd * 0.0045 for u in (0.18, 0.36, 0.54)]
            parts.append(tube(f'{gid}_eyeslit_{tag}', e_pts, 0.0045, p_slit, n=6, rigid_joint='Head'))
        n_pts = [Q[r_i, Q.shape[1] // 2] + fwd * 0.0045 for r_i in (3, 5, 7)]
        parts.append(tube(f'{gid}_nasal', n_pts, 0.0046, tp_m, n=6, rigid_joint='Head'))
    elif cheek_guards:
        rib_bot = brow_rib.P[-1]
        C_n = rib_bot.shape[0]
        angs = np.linspace(0.0, 2.0 * math.pi, C_n, endpoint=False)
        for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
            a_center = (0.64 * math.pi) if sgn < 0 else (1.36 * math.pi)
            d_ang = np.abs(((angs - a_center + math.pi) % (2.0 * math.pi)) - math.pi)
            cols = np.nonzero(d_ang <= 0.19 * math.pi)[0]
            if len(cols) >= 3:
                order = np.argsort(((angs[cols] - a_center + math.pi) % (2.0 * math.pi)) - math.pi)
                cols = cols[order]
                base_arc = rib_bot[cols].copy()
                Q_ch = np.zeros((5, len(cols), 3), dtype=np.float64)
                for ri, frac in enumerate((0.0, 0.25, 0.55, 0.82, 1.0)):
                    taper_in = 0.011 * (frac ** 1.4)
                    fwd_shift = 0.016 * (frac ** 1.2)
                    drop_z = 0.082 * frac
                    for j_i in range(len(cols)):
                        u_edge = math.sin((j_i / float(max(len(cols) - 1, 1))) * math.pi)
                        Q_ch[ri, j_i] = (
                            base_arc[j_i]
                            - up * (drop_z * (0.72 + 0.28 * u_edge))
                            + fwd * fwd_shift
                            - rgt * (sgn * taper_in)
                        )
                parts.append(Part(f'{gid}_cheek_{tag}', Q_ch, False, ['body'] * 5, tp_m, rigid_joint='Head'))

    if neck_guard:
        bowl_bot = bowl.P[0]
        C_n = bowl_bot.shape[0]
        angs = np.linspace(0.0, 2.0 * math.pi, C_n, endpoint=False)
        d_bk = ((angs + math.pi) % (2.0 * math.pi)) - math.pi
        cols_bk = np.nonzero(np.abs(d_bk) <= 0.36 * math.pi)[0]
        if len(cols_bk) >= 5:
            order = np.argsort(d_bk[cols_bk])
            cols_bk = cols_bk[order]
            base_bk = bowl_bot[cols_bk].copy()
            Q_ng = np.zeros((4, len(cols_bk), 3), dtype=np.float64)
            c_xy = np.array([hc[0], hc[1], 0.0])
            for ri, frac in enumerate((0.0, 0.35, 0.72, 1.0)):
                drop_z = 0.022 * frac
                flare_out = 0.020 * (frac ** 1.4) + 0.002
                for j_i in range(len(cols_bk)):
                    u_mid = math.sin((j_i / float(max(len(cols_bk) - 1, 1))) * math.pi)
                    p0 = base_bk[j_i]
                    rad_v = np.array([p0[0] - c_xy[0], p0[1] - c_xy[1], 0.0])
                    rad_v /= max(float(np.linalg.norm(rad_v)), 1e-6)
                    Q_ng[ri, j_i] = p0 - up * (drop_z * (0.65 + 0.35 * u_mid)) + rad_v * (flare_out * (0.55 + 0.45 * u_mid))
            parts.append(Part(f'{gid}_neckguard', Q_ng, False, ['body'] * 4, tp_m, rigid_joint='Head'))

    if crest_paint is not None:
        if transverse:
            crown_p = _host_anchor(bowl, b + up * 0.030)
            parts.append(blob(
                f'{gid}_crest_box', crown_p + up * 0.005, (0.048, 0.026, 0.022), tp_m, out=fwd, rigid_joint='Head',
            ))
            parts.append(fan(
                f'{gid}_tcrest', r0=0.008, r1=0.092, spread=2.30, paint=crest_paint,
                rows=8, cols=18, tilt=0.04, back=0.0, curl=0.06, stiff=0.85,
                center=crown_p + up * 0.008, up_vec=up, side_vec=rgt, rigid_joint='Head',
            ))
        else:
            parts.append(crest(
                f'{gid}_crest', height=0.068, paint=crest_paint,
                rows=8, cols=16, sweep=0.045, a0=-0.48, a1=0.78,
                base_ease=0.019, thick=0.014, host_part=bowl,
            ))
    return parts


# ===========================================================================================================
# TIER BUILDERS (ALL 14 MAIN IZIZ TIERS, 100% M+F PARITY)
# ===========================================================================================================
def _build_peasant(sex):
    entries = []
    p_hood = P('oat', 0.05, [B('bottom', 0.0, 0.022, 'solid', 'earth')], fabric=COTTON)
    p_tunic = _p_linen('oat', 'earth', fabric=COTTON)
    p_trousers = P('earth', 0.05, fabric=COTTON)
    p_leather = _p_leather('saddle', 'bronze')
    p_reed = P('sand', 0.06, [B('top', 0.0, 0.022, 'solid', 'earth')], fabric='straw.reed.plaited')

    # 1. HEAD: Peasant linen cucullus coif-hood (full occipital coverage down to f_low=-0.12, peaked crown)
    gid = f'iziz_{sex}_peasant_hood'
    parts_h = [
        _iziz_skullcap_crown(f'{gid}_cucullus', p_hood, f_brow=0.61, f_low=-0.12, high=1.16, ease=0.020, bulge=0.012, peak_back=0.036),
        crown_band(f'{gid}_roll', P('earth', 0.05, fabric=COTTON), 0.61, 0.68, ease=0.022, flare=0.004, rows=4, n=38),
    ]
    entries.append(_assemble(gid, 'Izani Commoner Linen Cucullus Hood', 'head', parts_h, covers_hair=True))

    # 2. TORSO: Single-wall belted linen tunica + stand collar + sleeve-tucked elbow sleeves + proud pouch belt
    gid = f'iziz_{sex}_peasant_tunic'
    tunic = torso_tube(f'{gid}_body', core.KNEE + 0.08, core.TOP - 0.004, 0.023, p_tunic,
                       n=42, rows=18, hang_from=core.WAIST - 0.02, flare=0.105)
    slvs = _iziz_sleeves(gid, 'elbow', p_tunic)
    _pre_expand_trunk_for_sleeves(tunic, slvs)
    belt_pts = _proud_pouch_belt(gid, p_leather, _p_leather('leather', 'bronze'), [tunic], clearance=0.0092)
    parts_t = [tunic, stand_collar(gid, p_tunic, high=0.028), *slvs, *belt_pts]
    entries.append(_assemble(gid, 'Izani Commoner Belted Linen Tunica', 'torso', parts_t))

    # 3. GLOVES: Hemp & leather work-wraps expanded cleanly outside arms
    gid = f'iziz_{sex}_peasant_cuffs'
    entries.append(_assemble(
        gid, 'Izani Commoner Hemp & Leather Work-Wraps', 'gloves',
        _iziz_bracers(gid, p_leather, p_hood, length_f=0.45),
    ))

    # 4. LEGS: Tailored oat-earth linen braccae
    gid = f'iziz_{sex}_peasant_trousers'
    entries.append(_assemble(
        gid, 'Izani Commoner Linen Braccae', 'legs',
        _iziz_trousers(gid, p_trousers), legged=True,
    ))

    # 5. FEET: Leather-strapped work sandals
    gid = f'iziz_{sex}_peasant_wraps'
    entries.append(_assemble(
        gid, 'Izani Commoner Strapped Work Sandals', 'feet',
        sandal(gid, p_leather, _p_leather('hide', 'earth'), laces=True),
    ))

    # 6. BACK: Plaited reed market burden-basket on coat-clearing dorsal pad
    gid = f'iziz_{sex}_peasant_basket'
    entries.append(_assemble(
        gid, 'Izani Commoner Reed Market Burden-Basket', 'back',
        _iziz_dorsal_pack(gid, p_reed, p_leather, p_leather, dims=(0.23, 0.115, 0.25), clearance=0.054, host_torso=parts_t),
    ))
    return entries


def _build_trade(sex):
    entries = []
    p_cap = _p_leather('saddle', 'verdigris')
    p_coat = P('verdigris', 0.04, [
        B('bottom', 0.0, 0.040, 'iziz_sun_clavus', 'gold', 'verdigris'),
        B('top', 0.0, 0.018, 'solid', 'sunorange'),
    ], fabric=WOOL)
    p_trous = P('slate', 0.04, fabric=WOOL)
    p_boot = _p_leather('leather', 'bronze')
    p_brass = _p_bronze('brass')

    # 1. HEAD: Leather guild cap (`f_low=-0.10`) with brass brow band & flip-loupe lens
    gid = f'iziz_{sex}_trade_cap'
    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()
    cap_bowl = _iziz_skullcap_crown(f'{gid}_bowl', p_cap, f_brow=0.61, f_low=-0.10, high=1.14, ease=0.019, bulge=0.008)
    cap_trim = crown_band(f'{gid}_trim', p_brass, 0.61, 0.68, ease=0.021, flare=0.004, rows=4, n=38)
    p_f, out_f = _ring_pt_along(cap_trim.P[len(cap_trim.P) // 2], fwd * 0.90 + rgt * 0.42)
    s_f = np.cross(up, out_f)
    s_f /= max(np.linalg.norm(s_f), 1e-6)
    parts_h = [
        cap_bowl,
        cap_trim,
        rosette(f'{gid}_loupe', p_f + out_f * 0.003, out_f, s_f, radius=0.015, paint=p_brass, n=12, thick=0.008, rigid_joint='Head'),
    ]
    entries.append(_assemble(gid, 'Izani Guild Cap & Brass Flip-Loupe', 'head', parts_h, covers_hair=True))

    # 2. TORSO: Verdigris wool guild coat with tapered wrist sleeves & proud pouch belt
    gid = f'iziz_{sex}_trade_coat'
    coat = torso_tube(f'{gid}_body', core.KNEE + 0.06, core.TOP - 0.004, 0.023, p_coat,
                      n=42, rows=18, hang_from=core.WAIST - 0.02, flare=0.110)
    slvs = _iziz_sleeves(gid, 'wrist', p_coat)
    _pre_expand_trunk_for_sleeves(coat, slvs)
    belt_pts = _proud_pouch_belt(gid, p_boot, p_cap, [coat], clearance=0.0092)
    parts_t = [coat, stand_collar(gid, p_coat, high=0.036), *slvs, *belt_pts]
    entries.append(_assemble(gid, 'Izani Guild Verdigris Wool Tunica-Coat', 'torso', parts_t))

    # 3. GLOVES: Leather artisan cuff-bracers expanded +7.0mm outside tapered wrist sleeves
    gid = f'iziz_{sex}_trade_cuffs'
    entries.append(_assemble(
        gid, 'Izani Guild Leather Cuff-Bracers', 'gloves',
        _iziz_bracers(gid, p_boot, p_brass, length_f=0.48),
    ))

    # 4. LEGS: Tailored slate wool braccae
    gid = f'iziz_{sex}_trade_trousers'
    entries.append(_assemble(
        gid, 'Izani Guild Slate Wool Braccae', 'legs',
        _iziz_trousers(gid, p_trous), legged=True,
    ))

    # 5. FEET: Oiled leather merchant calcei boots
    gid = f'iziz_{sex}_trade_boots'
    entries.append(_assemble(
        gid, 'Izani Guild Oiled Leather Calcei Boots', 'feet',
        boots(gid, _p_leather('umber', 'bronze'), p_boot, top=0.56, cuff_paint=p_brass, ease_top=0.009),
    ))

    # 6. BACK: Blueprint scroll-tube & surveyor satchel on coat-clearing dorsal pad
    gid = f'iziz_{sex}_trade_satchel'
    entries.append(_assemble(
        gid, 'Izani Guild Blueprint Tube & Surveyor Satchel', 'back',
        _iziz_dorsal_pack(gid, p_boot, p_brass, p_boot, dims=(0.21, 0.098, 0.22), bedroll_paint=p_cap, clearance=0.054, host_torso=parts_t),
    ))
    return entries


def _build_aedile(sex):
    entries = []
    p_gold = _p_gold()
    p_amber = P('amber', 0.02, fabric='glass.moonglass.leaded')
    p_toga = _p_clavus_robe('cream', 'sunorange', fabric='cloth.linen.sea')
    p_sash = _p_paludamentum('sunorange', 'gold')
    p_crimson = _p_leather(IZ_MADDER_RED, 'gold')
    p_ivory = P('cream', 0.03, fabric='cloth.linen.sea')

    # 1. HEAD: Open gilded laurel circlet (`covers_hair=False`, `f=0.66..0.75`) + amber magistrate spectacles
    gid = f'iziz_{sex}_aedile_wreath'
    parts_h = _iziz_circlet(gid, p_gold, _p_paludamentum(IZ_MADDER_RED, 'gold'), leaves=True)
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    fwd = -bk
    rgt = -left
    z_eye = float(a[2]) + f_eyes * (float(b[2]) - float(a[2]))
    hc_eye = a + up * (z_eye - float(a[2]))
    d_nose = first_hit(hc_eye, fwd, 0.25) or 0.095
    p_bridge = hc_eye + fwd * (float(d_nose) + 0.015)
    for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
        p_lens = p_bridge + rgt * (sgn * x_eye * 0.94) - fwd * 0.003
        parts_h.append(rosette(f'{gid}_rim_{tag}', p_lens, fwd, rgt, radius=0.014, paint=p_gold, n=12, thick=0.004, rigid_joint='Head'))
        parts_h.append(rosette(f'{gid}_lens_{tag}', p_lens + fwd * 0.002, fwd, rgt, radius=0.011, paint=p_amber, n=12, thick=0.003, rigid_joint='Head'))
    ring_mid = parts_h[0].P[len(parts_h[0].P) // 2]
    parts_h.append(tube(f'{gid}_bridge', [p_bridge - rgt * 0.016, p_bridge, p_bridge + rgt * 0.016], 0.0025, p_gold, n=8, rigid_joint='Head'))
    for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
        p_t, out_t = _ring_pt_along(ring_mid, rgt * (sgn * 0.92) + fwd * 0.35)
        p_outer = p_bridge + rgt * (sgn * (x_eye * 0.94 + 0.012)) - fwd * 0.003
        p_mid = 0.5 * (p_outer + p_t) + rgt * (sgn * 0.006) + up * 0.004
        parts_h.append(tube(f'{gid}_arm_{tag}', [p_outer, p_mid, p_t + out_t * 0.001], 0.0022, p_gold, n=8, rigid_joint='Head'))
    entries.append(_assemble(gid, 'Curule Aedile Laurel Wreath & Amber Spectacles', 'head', parts_h, covers_hair=False))

    # 2. TORSO: Cream tunica laticlavia + proud 64-col toga praetexta sash + proud 52-col waist belt + Solar boss
    gid = f'iziz_{sex}_aedile_toga'
    tunica = torso_tube(f'{gid}_tunica', core.KNEE + 0.02, core.TOP - 0.004, 0.023, p_toga,
                        n=42, rows=20, hang_from=core.WAIST - 0.02, flare=0.095)
    slvs = _iziz_sleeves(gid, 'wrist', p_toga)
    _pre_expand_trunk_for_sleeves(tunica, slvs)
    praetexta = _proud_crossed_sash(f'{gid}_praetexta', p_sash, [tunica] + slvs, width=0.088, clearance=0.0098)
    belt = _proud_belt(f'{gid}_belt', core.WAIST - 0.038, core.WAIST + 0.028, p_sash, [tunica, praetexta], clearance=0.0092)
    boss = _solar_pectoral_boss(gid, p_gold, p_sash, [tunica, praetexta], radius=0.038)
    parts_t = [tunica, stand_collar(gid, p_toga, high=0.028), *slvs, praetexta, belt, *boss]
    entries.append(_assemble(gid, 'Curule Aedile Tunica Laticlavia & Toga Praetexta', 'torso', parts_t))

    # 3. GLOVES: Linen magistrate cuffs & gold signet bands expanded +7.0mm over tapered sleeves
    gid = f'iziz_{sex}_aedile_rings'
    entries.append(_assemble(
        gid, 'Curule Aedile Linen Cuffs & Gold Signet Bands', 'gloves',
        _iziz_bracers(gid, p_ivory, p_gold, length_f=0.42),
    ))

    # 4. LEGS: Tailored ivory ceremonial braccae
    gid = f'iziz_{sex}_aedile_trousers'
    entries.append(_assemble(
        gid, 'Curule Aedile Ivory Ceremonial Braccae', 'legs',
        _iziz_trousers(gid, p_ivory), legged=True,
    ))

    # 5. FEET: Crimson calcei patricii laced senatorial boots
    gid = f'iziz_{sex}_aedile_calcei'
    entries.append(_assemble(
        gid, 'Curule Aedile Crimson Calcei Patricii', 'feet',
        boots(gid, _p_leather('umber', 'gold'), p_crimson, top=0.38, wraps=3, wrap_paint=p_gold, ease_top=0.008),
    ))

    # 6. BACK: Draped sun-orange toga praetexta back-mantle sweeping +82mm clear of seat pushOut
    gid = f'iziz_{sex}_aedile_drape'
    entries.append(_assemble(
        gid, 'Curule Aedile Sun-Orange Toga Praetexta Drape', 'back',
        [_iziz_cape(f'{gid}_cape', core.KNEE + 0.04, p_sash, flare=0.12, host_torso=parts_t)],
    ))
    return entries


def _build_noble(sex):
    entries = []
    p_gold = _p_gold()
    p_brocade = _p_clavus_robe(IZ_MADDER_RED, 'gold', fabric='cloth.silk')
    p_cream = _p_clavus_robe('cream', IZ_MADDER_RED, fabric='cloth.silk')
    p_mantle = _p_paludamentum('sunorange', 'gold')
    p_boot = _p_leather(IZ_MADDER_RED, 'gold')

    # 1. HEAD: Senatorial patrician silk-and-gold solar diadem cap (`covers_hair=True`, `f_low=-0.08`)
    gid = f'iziz_{sex}_noble_crown'
    entries.append(_assemble(
        gid, 'Izani Patrician Gilded Sun-Diadem', 'head',
        _iziz_radiate_crown(gid, p_brocade, p_gold, p_mantle, n_rays=5, ray_len=0.042, f_low=-0.08),
        covers_hair=True,
    ))

    # 2. TORSO: Preserve canonical IDs `iziz_m_noble_robe` / `iziz_f_noble_gown`
    gid = f'iziz_{sex}_noble_robe' if sex == 'm' else f'iziz_{sex}_noble_gown'
    label_t = 'Izani Patrician Imperial Brocade Dalmatica' if sex == 'm' else 'Izani Patrician Imperial Silk Stola Gown'
    robe = torso_tube(f'{gid}_body', core.ANKLE + 0.16, core.TOP - 0.004, 0.023, p_brocade,
                      n=44, rows=24, hang_from=core.WAIST - 0.02, flare=0.082)
    slvs = _iziz_sleeves(gid, 'wrist', p_brocade)
    _pre_expand_trunk_for_sleeves(robe, slvs)
    shawl = _proud_shawl(f'{gid}_collar', 0.105, p_gold, [robe] + slvs, drop=0.082, clearance=0.0098)
    sash_pts = _proud_sash_with_tail(gid, p_mantle, p_gold, [robe, shawl], clearance=0.0092)
    parts_t = [robe, stand_collar(gid, p_gold, high=0.028), *slvs, shawl, *sash_pts]
    entries.append(_assemble(gid, label_t, 'torso', parts_t))

    # 3. GLOVES: Filigree gold & crimson silk bracers expanded +7.0mm over tapered sleeves
    gid = f'iziz_{sex}_noble_bracers'
    entries.append(_assemble(
        gid, 'Izani Patrician Gold Filigree Wrist-Bracers', 'gloves',
        _iziz_bracers(gid, p_gold, p_brocade, length_f=0.44),
    ))

    # 4. LEGS: Preserve canonical IDs `iziz_m_noble_trousers` / `iziz_f_noble_skirt`
    if sex == 'm':
        gid = 'iziz_m_noble_trousers'
        entries.append(_assemble(
            gid, 'Izani Patrician Cream Silk Braccae', 'legs',
            _iziz_trousers(gid, p_cream), legged=True,
        ))
    else:
        gid = 'iziz_f_noble_skirt'
        entries.append(_assemble(
            gid, 'Izani Patrician Pleated Silk Under-Stola', 'legs',
            [torso_tube(f'{gid}_skirt', core.ANKLE + 0.06, core.WAIST + 0.016, 0.019, p_cream,
                        n=40, rows=18, hang_from=core.WAIST - 0.030, flare=0.055)],
        ))

    # 5. FEET: Crimson & gilt patrician boots
    gid = f'iziz_{sex}_noble_boots'
    entries.append(_assemble(
        gid, 'Izani Patrician Crimson & Gilt Boots', 'feet',
        boots(gid, _p_leather('umber', 'gold'), p_boot, top=0.56, cuff_paint=p_gold, ease_top=0.009),
    ))

    # 6. BACK: Flowing sun-orange silk paludamentum sweeping +84mm clear behind dalmatica/stola
    gid = f'iziz_{sex}_noble_mantle'
    entries.append(_assemble(
        gid, 'Izani Patrician Sun-Orange Silk Paludamentum', 'back',
        [_iziz_cape(f'{gid}_cape', core.ANKLE + 0.14, p_mantle, flare=0.12, host_torso=parts_t)],
    ))
    return entries


def _build_flamen(sex):
    entries = []
    p_white = P('white', 0.03, [B('bottom', 0.0, 0.022, 'solid', 'gold')], fabric='leather.polished')
    p_dalm = _p_clavus_robe('cream', 'sunorange', fabric='cloth.linen.sea')
    p_orange = _p_paludamentum('sunorange', 'gold')
    p_gold = _p_gold()
    p_alb = _p_linen('cream', 'gold', fabric='cloth.linen.sea')
    p_sand = _p_leather('saddle', 'gold')

    # 1. HEAD: Roman albogalerus solar-rod miter with full occipital coverage (`f_low=-0.08`)
    gid = f'iziz_{sex}_flamen_apex'
    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()
    cap = _iziz_skullcap_crown(f'{gid}_galerus', p_white, f_brow=0.61, f_low=-0.08, high=1.14, ease=0.019)
    top_p = _host_anchor(cap, b + up * 0.030)
    parts_h = [
        cap,
        crown_band(f'{gid}_rim', p_gold, 0.61, 0.68, ease=0.021, flare=0.004, rows=4, n=38),
        rosette(f'{gid}_disc', top_p + up * 0.002, up, rgt, radius=0.030, paint=p_gold, n=16, thick=0.008, rigid_joint='Head'),
        horn(f'{gid}_rod', [top_p - up * 0.006, top_p + up * 0.052, top_p + up * 0.102], 0.008, 0.003, p_gold, n=10, rows=6, rigid_joint='Head'),
    ]
    entries.append(_assemble(gid, 'Solar Flamen Albogalerus & Apex Rod', 'head', parts_h, covers_hair=True))

    # 2. TORSO: Sun-Orb dalmatica with tapered wrist sleeves, proud cincture & Solar Mirror pectoral
    gid = f'iziz_{sex}_flamen_vestment'
    dalm = torso_tube(f'{gid}_dalmatica', core.KNEE + 0.04, core.TOP - 0.004, 0.023, p_dalm,
                      n=42, rows=20, hang_from=core.WAIST - 0.02, flare=0.082)
    slvs = _iziz_sleeves(gid, 'wrist', p_dalm)
    _pre_expand_trunk_for_sleeves(dalm, slvs)
    cincture = _proud_belt(f'{gid}_cincture', core.WAIST - 0.038, core.WAIST + 0.028, p_orange, [dalm], clearance=0.0092)
    boss = _solar_pectoral_boss(gid, p_gold, p_orange, [dalm], radius=0.048)
    parts_t = [dalm, stand_collar(gid, p_orange, high=0.028), *slvs, cincture, *boss]
    entries.append(_assemble(gid, 'Solar Flamen Sun-Orb Dalmatica', 'torso', parts_t))

    # 3. GLOVES: Liturgical epimanikia wrist-cuffs expanded +7.0mm over tapered sleeves
    gid = f'iziz_{sex}_flamen_cuffs'
    entries.append(_assemble(
        gid, 'Solar Flamen Sun-Clavus Epimanikia', 'gloves',
        _iziz_bracers(gid, p_orange, p_gold, length_f=0.46),
    ))

    # 4. LEGS: Full-length pleated cream liturgical alb
    gid = f'iziz_{sex}_flamen_alb'
    entries.append(_assemble(
        gid, 'Solar Flamen Pleated Cream Alb', 'legs',
        [torso_tube(f'{gid}_alb', core.ANKLE + 0.06, core.WAIST + 0.016, 0.019, p_alb,
                    n=40, rows=18, hang_from=core.WAIST - 0.030, flare=0.056)],
    ))

    # 5. FEET: Gilded-strap temple sandals
    gid = f'iziz_{sex}_flamen_sandals'
    entries.append(_assemble(
        gid, 'Solar Flamen Gilded Temple Sandals', 'feet',
        sandal(gid, p_sand, p_gold, laces=True),
    ))

    # 6. BACK: Imperial sun-orange pluviale cope sweeping +84mm clear behind dalmatica & alb
    gid = f'iziz_{sex}_flamen_stole_cape'
    entries.append(_assemble(
        gid, 'Solar Flamen Sun-Orange Pluviale Cope', 'back',
        [_iziz_cape(f'{gid}_pluviale', core.ANKLE + 0.14, p_orange, flare=0.12, host_torso=parts_t)],
    ))
    return entries


def _build_heliarch(sex):
    entries = []
    p_gold = _p_gold()
    p_verd = P('verdigris', 0.04, [
        B('bottom', 0.0, 0.055, 'iziz_sun_clavus', 'gold', 'verdigris'),
        B('top', 0.0, 0.022, 'solid', 'sunorange'),
    ], [
        PN(0.0, 1.0, 'heliarch_solar', 'gold', 'verdigris', 0.18),
    ], fabric='cloth.silk')
    p_orange = _p_paludamentum('sunorange', 'gold')
    p_cream = _p_linen('cream', 'verdigris', fabric='cloth.silk')
    p_boot = _p_leather('verdigris', 'gold')

    # 1. HEAD: 12-ray Sol Invictus radiate corona with golden occipital skullcap (`covers_hair=True`, `f_low=-0.06`)
    gid = f'iziz_{sex}_heliarch_corona'
    entries.append(_assemble(
        gid, 'Temple-Hill Heliarch 12-Ray Sol Invictus Corona', 'head',
        _iziz_radiate_crown(gid, p_gold, p_gold, p_orange, n_rays=12, ray_len=0.066, f_low=-0.06),
        covers_hair=True,
    ))

    # 2. TORSO: Verdigris planeta + proud 52-col gilded solar collar + proud 52-col cincture + Solar Mirror boss
    gid = f'iziz_{sex}_heliarch_planeta'
    planeta = torso_tube(f'{gid}_planeta', core.KNEE + 0.06, core.TOP - 0.004, 0.023, p_verd,
                         n=44, rows=20, hang_from=core.WAIST - 0.02, flare=0.082)
    slvs = _iziz_sleeves(gid, 'wrist', p_verd)
    _pre_expand_trunk_for_sleeves(planeta, slvs)
    shawl = _proud_shawl(f'{gid}_collar', 0.110, p_gold, [planeta] + slvs, drop=0.085, clearance=0.0098)
    belt = _proud_belt(f'{gid}_belt', core.WAIST - 0.038, core.WAIST + 0.028, p_orange, [planeta, shawl], clearance=0.0092)
    boss = _solar_pectoral_boss(gid, p_gold, p_verd, [planeta, shawl], radius=0.054)
    parts_t = [planeta, stand_collar(gid, p_gold, high=0.028), *slvs, shawl, belt, *boss]
    entries.append(_assemble(gid, 'Temple-Hill Heliarch Verdigris Planeta & Solar Mirror', 'torso', parts_t))

    # 3. GLOVES: Verdigris & gold brocade epimanikia gauntlets (wrist-sealed +7.5mm over tapered sleeves)
    gid = f'iziz_{sex}_heliarch_epimanikia'
    entries.append(_assemble(
        gid, 'Temple-Hill Heliarch Brocade Epimanikia', 'gloves',
        _sealed_full_gloves(gid, p_gold, p_verd, finger_paint=p_cream, f0=0.50, ease=0.018),
    ))

    # 4. LEGS: Cream & verdigris Sun-Orb liturgical skirt
    gid = f'iziz_{sex}_heliarch_skirt'
    entries.append(_assemble(
        gid, 'Temple-Hill Heliarch Liturgical Sun-Skirt', 'legs',
        [torso_tube(f'{gid}_skirt', core.ANKLE + 0.07, core.WAIST + 0.016, 0.019, p_cream,
                    n=40, rows=18, hang_from=core.WAIST - 0.030, flare=0.056)],
    ))

    # 5. FEET: Verdigris & gold laced campagi boots
    gid = f'iziz_{sex}_heliarch_campagi'
    entries.append(_assemble(
        gid, 'Temple-Hill Heliarch Verdigris Campagi', 'feet',
        boots(gid, _p_leather('umber', 'gold'), p_boot, top=0.38, wraps=3, wrap_paint=p_gold, ease_top=0.008),
    ))

    # 6. BACK: Radiant sun-orange solar cape sweeping +84mm clear behind planeta & skirt
    gid = f'iziz_{sex}_heliarch_cape'
    entries.append(_assemble(
        gid, 'Temple-Hill Heliarch Solar Cape', 'back',
        [_iziz_cape(f'{gid}_cape', core.ANKLE + 0.14, p_orange, flare=0.12, host_torso=parts_t)],
    ))
    return entries


def _build_pontifex(sex):
    entries = []
    p_gold = _p_gold()
    p_sakkos = _p_clavus_robe(IZ_MADDER_RED, 'gold', fabric='cloth.silk')
    p_hex = _p_hex_relic(IZ_SILVER_RELIC, 'gold')
    p_boot = _p_leather(IZ_MADDER_RED, 'gold')

    # 1. HEAD: Byzantine Triple Solar Kamelaukion Tiara (`f_low=-0.08`) with temple pearl pendilia
    gid = f'iziz_{sex}_pontifex_tiara'
    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()
    dome = _iziz_skullcap_crown(f'{gid}_dome', p_sakkos, f_brow=0.61, f_low=-0.08, high=1.18, ease=0.019, bulge=0.012)
    tier1 = crown_band(f'{gid}_tier1', p_gold, 0.61, 0.70, ease=0.021, flare=0.005, rows=4, n=38)
    tier2 = crown_band(f'{gid}_tier2', p_hex, 0.73, 0.82, ease=0.022, flare=0.005, rows=4, n=38)
    tier3 = crown_band(f'{gid}_tier3', p_gold, 0.85, 0.94, ease=0.022, flare=0.005, rows=4, n=38)
    parts_h = [dome, tier1, tier2, tier3]
    p_pearl = P('white', 0.02, fabric='beads.glass')
    t1_bot = tier1.P[-1]
    for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
        p_t, out_t = _ring_pt_along(t1_bot, rgt * (sgn * 0.95) + fwd * 0.22)
        pend_pts = [p_t + up * 0.004, p_t - up * 0.046 + out_t * 0.004, p_t - up * 0.090 + out_t * 0.006]
        parts_h.append(tube(f'{gid}_pendilia_{tag}', pend_pts, 0.0055, p_gold, n=6, rigid_joint='Head'))
        parts_h.append(blob(f'{gid}_pearl_{tag}', pend_pts[-1], (0.016, 0.016, 0.022), p_pearl, out=out_t, rigid_joint='Head'))
    top_p = _host_anchor(dome, b + up * 0.040)
    parts_h.append(rosette(f'{gid}_finial', top_p + up * 0.006, fwd, rgt, radius=0.026, paint=p_gold, n=14, thick=0.010, rigid_joint='Head'))
    entries.append(_assemble(
        gid, 'Pontifex Maximus Triple Kamelaukion & Pearl Pendilia', 'head',
        parts_h, covers_hair=True, covers_face=False,
    ))

    # 2. TORSO: Crimson sakkos + proud 52-col hex superhumeral + proud 64-col imperial loros + proud gold belt + Solar boss
    gid = f'iziz_{sex}_pontifex_sakkos'
    sakkos = torso_tube(f'{gid}_sakkos', core.ANKLE + 0.16, core.TOP - 0.004, 0.023, p_sakkos,
                        n=44, rows=24, hang_from=core.WAIST - 0.02, flare=0.085)
    slvs = _iziz_sleeves(gid, 'wrist', p_sakkos)
    _pre_expand_trunk_for_sleeves(sakkos, slvs)
    superhumeral = _proud_shawl(f'{gid}_superhumeral', 0.115, p_hex, [sakkos] + slvs, drop=0.088, clearance=0.0098)
    loros = _proud_crossed_sash(f'{gid}_loros', p_hex, [sakkos, superhumeral] + slvs, width=0.082, clearance=0.0098)
    belt = _proud_belt(f'{gid}_belt', core.WAIST - 0.040, core.WAIST + 0.030, p_gold, [sakkos, superhumeral, loros], clearance=0.0092)
    boss = _solar_pectoral_boss(gid, p_gold, p_hex, [sakkos, superhumeral, loros], radius=0.056)
    parts_t = [sakkos, stand_collar(gid, p_gold, high=0.028), *slvs, superhumeral, loros, belt, *boss]
    entries.append(_assemble(gid, 'Pontifex Maximus Hex-Relic Loros & Sakkos', 'torso', parts_t))

    # 3. GLOVES: Gilded relic-plate & crimson silk gauntlets (wrist-sealed +7.5mm over tapered sleeves)
    gid = f'iziz_{sex}_pontifex_cuffs'
    entries.append(_assemble(
        gid, 'Pontifex Maximus Gilded Relic Gauntlets', 'gloves',
        _sealed_full_gloves(gid, p_gold, p_hex, finger_paint=p_sakkos, f0=0.50, ease=0.018),
    ))

    # 4. LEGS: Crimson & gold ceremonial train under-skirt
    gid = f'iziz_{sex}_pontifex_train'
    entries.append(_assemble(
        gid, 'Pontifex Maximus Crimson Imperial Under-Train', 'legs',
        [torso_tube(f'{gid}_train', core.ANKLE + 0.06, core.WAIST + 0.016, 0.019, p_sakkos,
                    n=40, rows=18, hang_from=core.WAIST - 0.030, flare=0.056)],
    ))

    # 5. FEET: Crimson & gold jeweled campagi buskins
    gid = f'iziz_{sex}_pontifex_buskins'
    entries.append(_assemble(
        gid, 'Pontifex Maximus Jeweled Imperial Buskins', 'feet',
        boots(gid, _p_leather('umber', 'gold'), p_boot, top=0.56, cuff_paint=p_gold, ease_top=0.009),
    ))

    # 6. BACK: Dorsal 16-ray Sol Invictus aureole mounted on gilded hex dorsal pad (`clearance=0.058`, >=56mm clear of sakkos+superhumeral)
    gid = f'iziz_{sex}_pontifex_halo_rig'
    pad, anc = _dorsal_pad(gid, p_hex, z_off=0.00, pad_size=(0.18, 0.044, 0.22), clearance=0.058, host_torso=parts_t)
    hub = anc + BACK_DIR * 0.022
    rgt_b = np.array([-1.0, 0.0, 0.0], dtype=np.float64)
    up_b = np.array([0.0, 0.0, 1.0], dtype=np.float64)
    halo_c = hub + up_b * 0.24 + BACK_DIR * 0.012
    parts_b = [
        pad,
        rosette(f'{gid}_hub', hub, BACK_DIR, rgt_b, radius=0.058, paint=p_hex, n=16, thick=0.016, rigid_joint='Spine2'),
        tube(f'{gid}_mast', [hub - up_b * 0.07, hub, halo_c], 0.013, p_gold, n=10, rigid_joint='Spine2'),
        rosette(f'{gid}_halo_core', halo_c, BACK_DIR, rgt_b, radius=0.086, paint=p_gold, n=18, thick=0.014, rigid_joint='Spine2'),
    ]
    for i in range(16):
        ang = 2.0 * math.pi * (i / 16.0)
        d_ray = rgt_b * math.cos(ang) + up_b * math.sin(ang)
        r_len = 0.20 if (i % 2 == 0) else 0.145
        p0 = halo_c + d_ray * 0.070
        p1 = halo_c + d_ray * (0.5 * (0.070 + r_len))
        p2 = halo_c + d_ray * r_len
        parts_b.append(horn(f'{gid}_ray_{i}', [p0, p1, p2], 0.009, 0.002, p_gold, n=8, rows=5, rigid_joint='Spine2'))
    entries.append(_assemble(gid, 'Pontifex Maximus 16-Ray Dorsal Solar Aureole', 'back', _mark_rigid_dorsal(parts_b)))
    return entries


def _build_skirmisher(sex):
    entries = []
    # Coordinated 1:1 with held `msh_izani_legion_manuballista` (`#a92e20` warm madder, `#9f7b3c` antique brass, `#595959` dark iron)
    p_bronze = _p_bronze(IZ_ANTIQUE_BRASS)
    p_iron = _p_bronze(_srgb_metal('#595959'), fabric='metal.iron')
    p_gold = _p_gold(IZ_SOLAR_GOLD)
    p_madder = _p_paludamentum(IZ_MADDER_RED, IZ_OCHRE_GOLD)
    p_sub = P('cream', 0.04, [
        B('bottom', 0.0, 0.030, 'solid', IZ_MADDER_RED),
        B('top', 0.0, 0.016, 'solid', IZ_OCHRE_GOLD),
    ], fabric='cloth.linen.sea')
    p_leather = _p_leather(IZ_WALNUT_LEATHER, IZ_ANTIQUE_BRASS)
    p_kilt = _p_pteruges(IZ_MADDER_RED, IZ_OCHRE_GOLD)

    # 1. HEAD: Open Velites winged war-diadem (`covers_hair=False`, `f=0.66..0.75`, temple wings welded onto band, zero hair spikes)
    gid = f'iziz_{sex}_skirmisher_crest'
    entries.append(_assemble(
        gid, 'Sun-Spear Velites Winged War-Diadem', 'head',
        _iziz_circlet(gid, p_bronze, p_madder, leaves=False, wings=True),
        covers_hair=False,
    ))

    # 2. TORSO: Cropped linen subarmalis + elbow sleeves + forged bronze/iron gorget + proud leather mirror-harness + proud belt + left 3-lame pauldron w/ besagew + Solar boss
    gid = f'iziz_{sex}_skirmisher_harness'
    sub = torso_tube(f'{gid}_subarmalis', core.WAIST - 0.048, core.TOP - 0.004, 0.023, p_sub, n=44, rows=16)
    slvs = _iziz_sleeves(gid, 'elbow', p_sub)
    _pre_expand_trunk_for_sleeves(sub, slvs)
    gorget_pts = forged_gorget(f'{gid}_gorget', p_bronze, p_iron, [sub], width=0.112, drop=0.082, v_point=True)
    harness = _proud_crossed_sash(f'{gid}_harness', p_leather, [sub, gorget_pts[1]], width=0.062, clearance=0.0098)
    belt = _proud_belt(f'{gid}_belt', core.WAIST - 0.045, core.WAIST + 0.026, p_leather, [sub, harness],
                       clearance=0.0092, extra_kilt_ease=0.028)
    pauld_l = forged_pauldrons(gid, p_bronze, trim_paint=p_iron, sides=(L,), lames=3, haute_piece=False, besagew=True)
    boss = _solar_pectoral_boss(gid, p_gold, p_iron, [sub, gorget_pts[1], harness], radius=0.058)
    parts_t = [sub, *slvs, *gorget_pts, harness, belt, *pauld_l, *boss]
    entries.append(_assemble(gid, 'Sun-Spear Skirmisher Solar-Mirror Harness', 'torso', parts_t))

    # 3. GLOVES: Forged antique bronze & dark iron javelin vambraces
    gid = f'iziz_{sex}_skirmisher_vambraces'
    entries.append(_assemble(
        gid, 'Sun-Spear Skirmisher Bronze Vambraces', 'gloves',
        forged_vambraces(gid, p_bronze, trim_paint=p_iron, couter=False),
    ))

    # 4. LEGS: Sculpted 3D 16-strap warm madder-vermilion & sun-ochre pteruges war-kilt over linen feminalia
    gid = f'iziz_{sex}_skirmisher_kilt'
    entries.append(_assemble(
        gid, 'Sun-Spear Skirmisher Madder Pteruges Kilt', 'legs',
        forged_pteruges_skirt(gid, p_kilt, under_paint=p_sub, metal_trim_paint=p_bronze, n_straps=16, with_tassets=False),
        legged=True,
    ))

    # 5. FEET: Open laced Roman caligae sandals
    gid = f'iziz_{sex}_skirmisher_caligae'
    entries.append(_assemble(
        gid, 'Sun-Spear Skirmisher Caligae Sandals', 'feet',
        sandal(gid, p_leather, _p_leather(IZ_SADDLE_UMBER, IZ_ANTIQUE_BRASS), laces=True),
    ))

    # 6. BACK: Dorsal plumbata quiver on coat-clearing dorsal pad (`clearance=0.055`, `no_conform=True`, `role='drape'`)
    gid = f'iziz_{sex}_skirmisher_quiver'
    pad, anc = _dorsal_pad(gid, p_leather, z_off=-0.020, pad_size=(0.18, 0.044, 0.25), clearance=0.055, host_torso=parts_t)
    rgt_b = np.array([-1.0, 0.0, 0.0], dtype=np.float64)
    up_b = np.array([0.0, 0.0, 1.0], dtype=np.float64)
    q_bot = anc + BACK_DIR * 0.050 - up_b * 0.13 - rgt_b * 0.052
    q_top = anc + BACK_DIR * 0.058 + up_b * 0.13 + rgt_b * 0.062
    parts_b = [
        pad,
        tube(f'{gid}_quiver', [q_bot, 0.5 * (q_bot + q_top), q_top], 0.044, p_leather, n=14, rigid_joint='Spine2'),
        tube(f'{gid}_rim', [q_top - up_b * 0.020, q_top + up_b * 0.008], 0.048, p_bronze, n=14, rigid_joint='Spine2'),
    ]
    q_dir = (q_top - q_bot) / max(np.linalg.norm(q_top - q_bot), 1e-6)
    for k, off in enumerate((-0.016, 0.0, 0.016)):
        d0 = q_top - q_dir * 0.025 + rgt_b * off
        d1 = q_top + q_dir * 0.095 + rgt_b * (off * 1.35)
        parts_b.append(tube(f'{gid}_dart_{k}', [d0, d1], 0.007, p_madder, n=8, rigid_joint='Spine2'))
    entries.append(_assemble(gid, 'Sun-Spear Skirmisher Plumbata Quiver', 'back', _mark_rigid_dorsal(parts_b)))
    return entries


def _build_legionary(sex):
    entries = []
    # Coordinated 1:1 with `msh_izani_legion_scutum` (`#ac5518` vermilion, `#a7802c` brass) & `legion_gladius` (`#793407` walnut)
    p_steel = _p_lorica(IZ_OILED_STEEL, IZ_ANTIQUE_BRASS)
    p_bronze = _p_bronze(IZ_ANTIQUE_BRASS)
    p_vermilion = P(IZ_VERMILION, 0.04, [B('bottom', 0.0, 0.026, 'solid', IZ_OCHRE_GOLD)], fabric=WOOL)
    p_crest = P(IZ_VERMILION, 0.04, [
        B('top', 0.0, 0.022, 'solid', IZ_OCHRE_GOLD),
        B('bottom', 0.0, 0.016, 'solid', IZ_OCHRE_GOLD),
    ], fabric='plumage.feathers.raptor')
    p_pteruges = _p_pteruges(IZ_WALNUT_LEATHER, IZ_ANTIQUE_BRASS)
    p_leather = _p_leather(IZ_WALNUT_LEATHER, IZ_ANTIQUE_BRASS)
    p_roll = P(IZ_SALT_CANVAS, 0.05, [B('bottom', 0.0, 0.020, 'solid', IZ_VERMILION)], fabric='cloth.canvas.duck.army')

    # 1. HEAD: Forged Imperial Gallic galea with solid double-sided bucculae, stepped lobster-tail neckguard, scrolled brow peak & sagittal horsehair crest
    gid = f'iziz_{sex}_legion_galea'
    entries.append(_assemble(
        gid, 'Imperial Legionary Gallic Galea', 'head',
        forged_galea(
            gid, bowl_paint=p_steel, trim_paint=p_bronze, crest_paint=p_crest,
            transverse=False, cheek_guards=True, neck_guard=True, brow_peak=True, f_low=-0.10,
        ),
        covers_hair=True,
    ))

    # 2. TORSO: 7-hoop forged lorica segmentata w/ 3 brass chest-hasps + vermilion elbow sleeves + forged gorget + 4-lame pauldrons + proud pouch belt
    gid = f'iziz_{sex}_legion_segmentata'
    cuirass, build_ov = forged_cuirass(
        gid, p_steel, trim_paint=p_bronze, style='segmentata', plackart=False, rivets=True,
    )
    slvs = _iziz_sleeves(gid, 'elbow', p_vermilion)
    _pre_expand_trunk_for_sleeves(cuirass, slvs)
    ov_pts = build_ov(cuirass)
    gorget_pts = forged_gorget(f'{gid}_gorget', p_steel, p_bronze, [cuirass], width=0.115, drop=0.082, v_point=True)
    paulds = forged_pauldrons(gid, p_steel, trim_paint=p_bronze, lames=4, haute_piece=False, besagew=False)
    belt_pts = _proud_pouch_belt(gid, p_leather, p_bronze, [cuirass, *ov_pts], clearance=0.0092, extra_kilt_ease=0.028)
    parts_t = [cuirass, *slvs, *ov_pts, *gorget_pts, *paulds, *belt_pts]
    entries.append(_assemble(gid, 'Imperial Legionary Lorica Segmentata', 'torso', parts_t))

    # 3. GLOVES: 5-hoop laminated Roman manica forearm cannons + solid winged elbow couters
    gid = f'iziz_{sex}_legion_manica'
    entries.append(_assemble(
        gid, 'Imperial Legionary Laminated Manica', 'gloves',
        forged_vambraces(gid, p_steel, trim_paint=p_bronze, couter=True, laminated_manica=True),
    ))

    # 4. LEGS: 3D channeled & scalloped 16-strap walnut-leather pteruges over warm vermilion feminalia
    gid = f'iziz_{sex}_legion_pteruges'
    entries.append(_assemble(
        gid, 'Imperial Legionary Pteruges & Feminalia', 'legs',
        forged_pteruges_skirt(gid, p_pteruges, under_paint=p_vermilion, metal_trim_paint=p_bronze, n_straps=16, with_tassets=False),
        legged=True,
    ))

    # 5. FEET: Hobnailed caligae boots + sculpted antique-brass shin ocreae
    gid = f'iziz_{sex}_legion_caligae'
    entries.append(_assemble(
        gid, 'Imperial Legionary Hobnailed Caligae & Ocreae', 'feet',
        forged_greaves_and_sabatons(
            gid, p_bronze, trim_paint=p_steel,
            boot_leather_paint=_p_leather(IZ_SADDLE_UMBER, IZ_ANTIQUE_BRASS), poleyn=False, sabatons=False,
        ),
    ))

    # 6. BACK: Legionary marching sarcina pack with bedroll on coat-clearing dorsal pad
    gid = f'iziz_{sex}_legion_sarcina'
    entries.append(_assemble(
        gid, 'Imperial Legionary Marching Sarcina Pack', 'back',
        _iziz_dorsal_pack(gid, p_leather, p_bronze, p_leather, dims=(0.22, 0.105, 0.24), bedroll_paint=p_roll, clearance=0.054, host_torso=parts_t),
    ))
    return entries


def _outer_skull_hit(c_ax, d_r):
    """Outside-in raycast (`+0.30m` inward along `-d_r`) so internal oral/nasal cavity submeshes never false-trigger."""
    d_u = d_r / max(float(np.linalg.norm(d_r)), 1e-6)
    h_in = first_hit(c_ax + d_u * 0.30, -d_u, maxd=0.30, bvh=core.BVH)
    if h_in is not None and 0.08 < float(h_in) < 0.265:
        return 0.30 - float(h_in)
    h_out = first_hit(c_ax, d_u, maxd=0.24, bvh=core.BVH)
    if h_out is not None and 0.035 < float(h_out) < 0.185:
        return float(h_out)
    return 0.118


def _resculpt_outer_visor(parts, gid, visor_paint, brow_f=0.62):
    """Ensure `forged_galea(..., visor_style='praetorian_mask')` clears outer nose-tip, lips, chin & cheeks by >= +16mm
    using outside-in raycasts (preventing MakeHuman's internal mouth/throat cavity at r~0.043m from collapsing the mask)."""
    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()
    h_span = max(0.16, z_top - z_bot)
    R_v, C_v = 14, 25
    f_v_top = max(float(brow_f), 0.62) + 0.045
    f_v_bot = -0.06
    az_vals = np.linspace(-0.46 * math.pi, 0.46 * math.pi, C_v)

    R_raw = np.zeros((R_v, C_v), dtype=np.float64)
    for ri in range(R_v):
        v_f = ri / float(R_v - 1)
        f_cur = f_v_top * (1.0 - v_f) + f_v_bot * v_f
        c_ax = a + up * (f_cur * h_span)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            R_raw[ri, cj] = _outer_skull_hit(c_ax, d_r)

    # Smooth while strictly preserving outer skin envelope (never dipping inside R_raw!)
    R_env = R_raw.copy()
    for _ in range(2):
        R_sm = R_env.copy()
        R_sm[1:-1, :] = 0.50 * R_env[1:-1, :] + 0.25 * (R_env[:-2, :] + R_env[2:, :])
        R_sm[:, 1:-1] = 0.50 * R_sm[:, 1:-1] + 0.25 * (R_sm[:, :-2] + R_sm[:, 2:])
        R_env = np.maximum(R_raw, R_sm)

    Q_vis = np.zeros((R_v, C_v, 3), dtype=np.float64)
    for ri in range(R_v):
        v_f = ri / float(R_v - 1)
        f_cur = f_v_top * (1.0 - v_f) + f_v_bot * v_f
        c_ax = a + up * (f_cur * h_span)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            u_mid = math.cos(az) ** 2.2
            brow_m = 0.006 * math.exp(-(((v_f - 0.18) / 0.08) ** 2)) * u_mid
            nose_m = 0.008 * math.exp(-(((v_f - 0.46) / 0.16) ** 2)) * (math.cos(az) ** 5.0)
            # +20.5mm outer offset -> >= +16.3mm inner wall clearance after 4.2mm solidify_plate_grid!
            r_req = R_env[ri, cj] + 0.0205 + brow_m + nose_m
            Q_vis[ri, cj] = c_ax + d_r * r_req

    vis_solid = solidify_plate_grid(
        f'{gid}_visor', Q_vis, visor_paint, ref_origin=hc,
        thick=0.0042, rim_lip=0.0018, rigid_joint='Head',
    )
    p_slit = P('soot', 0.02)
    r_eye = 3
    slit_parts = []
    for sgn, tag in ((-1, 'L'), (1, 'R')):
        c_idx = [int(round((0.5 + sgn * u) * (C_v - 1))) for u in (0.10, 0.24, 0.38)]
        e_pts = [Q_vis[r_eye, ci] + fwd * 0.0052 for ci in c_idx]
        slit_parts.append(tube(f'{gid}_eyeslit_{tag}', e_pts, 0.0042, p_slit, n=6, rigid_joint='Head'))

    drop_names = {f'{gid}_visor', f'{gid}_eyeslit_L', f'{gid}_eyeslit_R'}
    kept = [pt for pt in parts if getattr(pt, 'name', '') not in drop_names]
    return kept + [vis_solid, *slit_parts]


def _build_praetorian(sex):
    entries = []
    # Coordinated 1:1 with `iziz_ornate_shield` (`#bc5d19` burnt-vermilion, `#c79547` solar gold) & `iziz_ornate_sword` (`#bd8e4c`, `#bfbdb7`)
    p_hex = _p_hex_relic(IZ_SILVER_RELIC, IZ_SOLAR_GOLD)
    p_bronze = _p_bronze(_srgb_metal('#ad7e38'))
    p_gold = _p_gold(IZ_SOLAR_GOLD)
    p_vermilion = P(IZ_BURNT_VERM, 0.04, [B('bottom', 0.0, 0.030, 'iziz_sun_clavus', IZ_OCHRE_GOLD, IZ_BURNT_VERM)], fabric=WOOL)
    p_pter_verm = _p_pteruges(IZ_BURNT_VERM, IZ_SOLAR_GOLD)
    p_cape = _p_paludamentum(IZ_BURNT_VERM, IZ_OCHRE_GOLD)
    p_crest = P(IZ_BURNT_VERM, 0.04, [
        B('top', 0.0, 0.022, 'solid', IZ_OCHRE_GOLD),
        B('bottom', 0.0, 0.016, 'solid', IZ_OCHRE_GOLD),
    ], fabric='plumage.feathers.raptor')
    p_cream = P('cream', 0.04, fabric=WOOL)
    p_amber_boss = P(IZ_OCHRE_GOLD, 0.02, fabric='glass.moonglass.leaded')

    # 1. HEAD: Forged silver-relic galea with nose-safe Sol Invictus solar-gold visage mask & transverse burnt-vermilion crest
    gid = f'iziz_{sex}_praetorian_helm'
    helm_pts = _resculpt_outer_visor(
        forged_galea(
            gid, p_hex, p_gold, crest_paint=p_crest,
            transverse=True, visor_style='praetorian_mask', visor_paint=p_gold, neck_guard=True,
        ),
        gid, p_gold,
    )
    entries.append(_assemble(
        gid, 'Relic-Guard Praetorian Hex-Visor Galea', 'head',
        helm_pts, covers_hair=True, covers_face=True,
    ))

    # 2. TORSO: Monobloc faceted silver-hex cuirass + cusped solar-gold plackart + burnt-vermilion wrist sleeves + forged gorget + 4-lame haute-piece/besagew pauldrons + belt + solar-amber boss
    gid = f'iziz_{sex}_praetorian_lorica'
    cuirass, build_ov = forged_cuirass(
        gid, p_hex, trim_paint=p_gold, style='ancient_hex', plackart=True, rivets=True,
    )
    slvs = _iziz_sleeves(gid, 'wrist', p_vermilion)
    _pre_expand_trunk_for_sleeves(cuirass, slvs)
    ov_pts = build_ov(cuirass)
    gorget_pts = forged_gorget(f'{gid}_gorget', p_gold, p_bronze, [cuirass], width=0.115, drop=0.072, v_point=True)
    paulds = forged_pauldrons(gid, p_hex, trim_paint=p_gold, lames=4, haute_piece=True, besagew=True)
    belt = _proud_belt(f'{gid}_belt', core.WAIST - 0.045, core.WAIST + 0.026, p_gold, [cuirass, *ov_pts],
                       clearance=0.0092, extra_kilt_ease=0.030)
    boss = _solar_pectoral_boss(gid, p_amber_boss, p_gold,
                                [cuirass, *ov_pts, gorget_pts[1]], radius=0.050)
    parts_t = [cuirass, *slvs, *ov_pts, *gorget_pts, *paulds, belt, *boss]
    entries.append(_assemble(gid, 'Relic-Guard Praetorian Ancient-Hex Lorica', 'torso', parts_t))

    # 3. GLOVES: Flared hourglass silver-hex/solar-gold plate gauntlets with knuckle gadlings & solid winged elbow couters
    gid = f'iziz_{sex}_praetorian_manica'
    entries.append(_assemble(
        gid, 'Relic-Guard Praetorian Hex-Plate Manica Gauntlets', 'gloves',
        forged_plate_gauntlets(gid, p_hex, p_gold, finger_paint=p_vermilion, couter=True),
    ))

    # 4. LEGS: Burnt-vermilion/gold 3D pteruges + solid 3-lame silver-hex thigh tassets over cream braccae
    gid = f'iziz_{sex}_praetorian_tassets'
    entries.append(_assemble(
        gid, 'Relic-Guard Praetorian Pteruges Tassets & Braccae', 'legs',
        forged_pteruges_skirt(
            gid, p_pter_verm, under_paint=p_cream, metal_trim_paint=p_gold,
            with_tassets=True, tasset_paint=p_hex,
        ),
        legged=True,
    ))

    # 5. FEET: Fluted solar-gold greaves, solid winged knee poleyns & articulated sabatons over burnt-vermilion leather
    gid = f'iziz_{sex}_praetorian_greaves'
    entries.append(_assemble(
        gid, 'Relic-Guard Praetorian Fluted Bronze Greaves & Sabatons', 'feet',
        forged_greaves_and_sabatons(
            gid, p_gold, trim_paint=p_bronze,
            boot_leather_paint=_p_leather(IZ_BURNT_VERM, IZ_OCHRE_GOLD), poleyn=True, sabatons=True,
        ),
    ))

    # 6. BACK: Imperial burnt-vermilion & solar-gold paludamentum sweeping +82mm clear behind tassets
    gid = f'iziz_{sex}_praetorian_cape'
    entries.append(_assemble(
        gid, 'Relic-Guard Praetorian Burnt-Vermilion Paludamentum', 'back',
        [_iziz_cape(f'{gid}_cape', core.KNEE - 0.06, p_cape, flare=0.12, host_torso=parts_t)],
    ))
    return entries


def _build_forgemaster_pilot(sex):
    entries = []
    p_bronze = _p_bronze()
    p_hex = _p_hex_relic('ancient', 'bronze')
    p_slate = P('slate', 0.04, [B('bottom', 0.0, 0.020, 'solid', 'copper')], fabric='cloth.quilted.diamond')
    p_ruby = P('holyred', 0.02, fabric='glass.moonglass.leaded')
    p_copper = _p_bronze('copper')
    p_leather = _p_leather('umber', 'copper')
    p_turq = P('turq', 0.02, fabric='glass.moonglass.leaded')

    # 1. HEAD: Forged walker-pilot Roman casque with solid copper bucculae, neckguard & twin ruby flight goggles
    gid = f'iziz_{sex}_pilot_casque'
    parts_h = forged_galea(
        gid, p_bronze, p_copper, crest_paint=None, cheek_guards=True,
        neck_guard=True, brow_peak=False, goggles_lens_paint=p_ruby, f_low=-0.10,
    )
    entries.append(_assemble(gid, 'Forgemaster Pilot Ruby-Goggle Roman Casque', 'head', parts_h, covers_hair=True))

    # 2. TORSO: Faceted ancient-hex cuirass + copper plackart + slate wrist sleeves + copper gorget + 3-lame haute-piece pauldrons + pouch belt + turq boss
    gid = f'iziz_{sex}_pilot_harness'
    cuirass, build_ov = forged_cuirass(
        gid, p_hex, trim_paint=p_copper, style='ancient_hex', plackart=True, rivets=True,
    )
    slvs = _iziz_sleeves(gid, 'wrist', p_slate)
    _pre_expand_trunk_for_sleeves(cuirass, slvs)
    ov_pts = build_ov(cuirass)
    gorget_pts = forged_gorget(f'{gid}_gorget', p_copper, p_bronze, [cuirass], width=0.112, drop=0.082, v_point=True)
    paulds = forged_pauldrons(gid, p_copper, trim_paint=p_bronze, lames=3, haute_piece=True, besagew=False)
    belt_pts = _proud_pouch_belt(gid, p_leather, p_copper, [cuirass, *ov_pts], clearance=0.0092)
    boss = _solar_pectoral_boss(gid, p_turq, p_copper, [cuirass, *ov_pts, gorget_pts[1]], radius=0.044)
    parts_t = [cuirass, *slvs, *ov_pts, *gorget_pts, *paulds, *belt_pts, *boss]
    entries.append(_assemble(gid, 'Forgemaster Pilot Hydraulic-Port Lorica & Coveralls', 'torso', parts_t))

    # 3. GLOVES: Forged copper & leather hydraulic control plate gauntlets with solid winged elbow couters
    gid = f'iziz_{sex}_pilot_gauntlets'
    entries.append(_assemble(
        gid, 'Forgemaster Pilot Hydraulic Control Gauntlets', 'gloves',
        forged_plate_gauntlets(gid, p_copper, p_leather, finger_paint=p_slate, couter=True),
    ))

    # 4. LEGS: Tailored quilted slate walker-pilot breeches (tapered ankle for sabaton/greave clearance)
    gid = f'iziz_{sex}_pilot_breeches'
    entries.append(_assemble(
        gid, 'Forgemaster Pilot Quilted Slate Breeches', 'legs',
        _iziz_trousers(gid, p_slate, ease=0.010, ease_end=0.008), legged=True,
    ))

    # 5. FEET: Forged copper greaves, bronze winged poleyns & articulated hydraulic pedal sabatons
    gid = f'iziz_{sex}_pilot_boots'
    entries.append(_assemble(
        gid, 'Forgemaster Pilot Copper Greaves & Sabatons', 'feet',
        forged_greaves_and_sabatons(
            gid, p_copper, trim_paint=p_bronze,
            boot_leather_paint=p_leather, poleyn=True, sabatons=True,
        ),
    ))

    # 6. BACK: Dorsal Ancient-hex Aegis capacitor pack with copper coils on coat-clearing dorsal pad
    gid = f'iziz_{sex}_pilot_aegis_pack'
    parts_b = _iziz_dorsal_pack(gid, p_hex, p_copper, p_leather, dims=(0.22, 0.105, 0.26), canisters=True, clearance=0.055, host_torso=parts_t)
    p_back_face = _host_anchor(parts_b[1], parts_b[1].P.mean(axis=(0, 1)) + BACK_DIR * 0.08)
    cap_ring = rosette(
        f'{gid}_cap_ring', p_back_face + BACK_DIR * 0.005, BACK_DIR, np.array([-1.0, 0.0, 0.0]),
        radius=0.044, paint=p_turq, n=14, thick=0.010, rigid_joint='Spine2',
    )
    parts_b.append(cap_ring)
    entries.append(_assemble(gid, 'Forgemaster Pilot Dorsal Aegis Capacitor Pack', 'back', _mark_rigid_dorsal(parts_b)))
    return entries


def _build_watch(sex):
    entries = []
    # Coordinated 1:1 with `msh_izani_hasta` (`#6e6d6a` oiled iron) & `legion_hexagonal_shield` (`#a74e15` burnt-vermilion, `#8c6c29` copper-brass)
    p_copper = _p_bronze(IZ_WATCH_COPPER)
    p_iron = _p_bronze(IZ_WATCH_IRON, fabric='metal.iron')
    p_lam = _p_watch_lamellar()
    p_gamb = P(_srgb('#5c4832'), 0.05, [
        B('bottom', 0.0, 0.028, 'solid', IZ_WATCH_VERM),
        B('top', 0.0, 0.018, 'solid', IZ_WATCH_VERM),
    ], fabric='cloth.quilted.diamond')
    p_trous = P(IZ_SADDLE_UMBER, 0.05, [B('bottom', 0.0, 0.022, 'solid', IZ_WATCH_VERM)], fabric=WOOL)
    p_boot = _p_leather(IZ_WALNUT_LEATHER, IZ_WATCH_COPPER)
    p_bedroll = P(IZ_WATCH_VERM, 0.05, [B('bottom', 0.0, 0.020, 'solid', IZ_OCHRE_GOLD)], fabric='cloth.canvas.duck.army')

    # 1. HEAD: Forged copper-bronze kettle-sallet bowl (`f_low=-0.10`) + sloped brim (`0.056m`) + dark oiled iron brow-rib & nasal guard
    gid = f'iziz_{sex}_watch_sallet'
    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()
    h_span = max(0.16, z_top - z_bot)
    bowl = forged_skull_bowl(f'{gid}_bowl', p_copper, f_brow=0.62, f_low=-0.10, high=1.15, ease=0.0175, rows=18, n=42)
    brow_rib = crown_band(f'{gid}_brow_rib', p_iron, 0.62, 0.68, ease=0.0210, flare=0.005, rows=4, n=42)
    sal_brim = brim(f'{gid}_brim', 0.62, 0.056, p_copper, ease=0.0195, rows=5, n=42, droop=0.012)

    # Measure max outer nose-tip protrusion via outside-in raycast (`_outer_skull_hit`) so inner face clears nose tip by >= +17mm on both M & F
    max_nose_r = 0.115
    for f_scan in np.linspace(0.24, 0.62, 14):
        c_sc = a + up * (f_scan * h_span)
        for az_sc in (-0.06, 0.0, 0.06):
            d_sc = math.cos(az_sc) * fwd + math.sin(az_sc) * rgt
            max_nose_r = max(max_nose_r, _outer_skull_hit(c_sc, d_sc))

    R_n, C_n = 8, 7
    Q_nas = np.zeros((R_n, C_n, 3), dtype=np.float64)
    f_n_top, f_n_bot = 0.635, 0.25
    for ri in range(R_n):
        v_n = ri / float(R_n - 1)
        f_cur = f_n_top * (1.0 - v_n) + f_n_bot * v_n
        c_ax = a + up * (f_cur * h_span)
        half_w = 0.011 + 0.004 * (v_n ** 1.2)
        r_skin = _outer_skull_hit(c_ax, fwd)
        if ri == 0:
            r_bar = r_skin + 0.022
        else:
            ramp = min(1.0, v_n / 0.50)
            r_bar = max(r_skin + 0.022, (1.0 - ramp) * (r_skin + 0.022) + ramp * (max_nose_r + 0.022))
        for cj in range(C_n):
            u_c = (cj / float(C_n - 1)) * 2.0 - 1.0
            keel = 0.0028 * (1.0 - u_c ** 2)
            Q_nas[ri, cj] = c_ax + fwd * (r_bar + keel) + rgt * (u_c * half_w)

    nasal_solid = solidify_plate_grid(
        f'{gid}_nasal', Q_nas, p_iron, ref_origin=hc,
        thick=0.0042, rim_lip=0.0015, rigid_joint='Head',
    )
    parts_h = [bowl, brow_rib, sal_brim, nasal_solid]
    entries.append(_assemble(gid, 'Watch Auxilia Copper Kettle-Sallet & Iron Nasal Guard', 'head', parts_h, covers_hair=True))

    # 2. TORSO: Forged copper-bronze & oiled-iron lamellar cuirass + plackart + vermilion-trimmed quilted sleeves + gorget + 3-lame pauldrons + pouch belt
    gid = f'iziz_{sex}_watch_cuirass'
    cuirass, build_ov = forged_cuirass(
        gid, p_lam, trim_paint=p_iron, style='lamellar', plackart=True, rivets=True,
    )
    slvs = _iziz_sleeves(gid, 'wrist', p_gamb)
    _pre_expand_trunk_for_sleeves(cuirass, slvs)
    ov_pts = build_ov(cuirass)
    gorget_pts = forged_gorget(f'{gid}_gorget', p_iron, p_copper, [cuirass], width=0.112, drop=0.084, v_point=True)
    paulds = forged_pauldrons(gid, p_lam, trim_paint=p_iron, lames=3, haute_piece=True, besagew=False)
    belt_pts = _proud_pouch_belt(gid, p_boot, p_copper, [cuirass, *ov_pts], clearance=0.0092, extra_kilt_ease=0.026)
    parts_t = [cuirass, *slvs, *ov_pts, *gorget_pts, *paulds, *belt_pts]
    entries.append(_assemble(gid, 'Watch Auxilia Copper & Iron Salvage Lamellar', 'torso', parts_t))

    # 3. GLOVES: Forged riveted oiled-iron & copper patrol vambraces + solid winged elbow couters
    gid = f'iziz_{sex}_watch_bracers'
    entries.append(_assemble(
        gid, 'Watch Auxilia Riveted Copper & Iron Patrol Bracers', 'gloves',
        forged_vambraces(gid, p_iron, trim_paint=p_copper, couter=True),
    ))

    # 4. LEGS: Saddle-brown patrol braccae + solid 2-lame copper/iron thigh tassets
    gid = f'iziz_{sex}_watch_trousers'
    entries.append(_assemble(
        gid, 'Watch Auxilia Patrol Braccae & Copper Tassets', 'legs',
        _iziz_trousers(gid, p_trous, ease=0.010, ease_end=0.008)
        + forged_tassets(gid, p_copper, trim_paint=p_iron, lames=2, ease=0.024),
        legged=True,
    ))

    # 5. FEET: Hobnailed patrol boots + sculpted copper-bronze shin greaves & oiled-iron winged knee poleyns
    gid = f'iziz_{sex}_watch_boots'
    entries.append(_assemble(
        gid, 'Watch Auxilia Copper Greaves & Patrol Boots', 'feet',
        forged_greaves_and_sabatons(
            gid, p_copper, trim_paint=p_iron,
            boot_leather_paint=p_boot, poleyn=True, sabatons=False,
        ),
    ))

    # 6. BACK: Mercenary grapple-coil & manacle patrol pack with burnt-vermilion bedroll
    gid = f'iziz_{sex}_watch_pack'
    entries.append(_assemble(
        gid, 'Watch Auxilia Grapple & Shackle Patrol Pack', 'back',
        _iziz_dorsal_pack(gid, p_boot, p_iron, p_boot, dims=(0.21, 0.102, 0.24), bedroll_paint=p_bedroll, clearance=0.054, host_torso=parts_t),
    ))
    return entries


def _build_crab_marine(sex):
    entries = []
    # Coordinated 1:1 with `msh_izani_crab_boarding_corvus_pike` (`#757b88` sea-slate, `#a12e1c` oxblood-vermilion, `#625623` olive-bronze)
    p_chitin = _p_chitin_armor()
    p_olive_brz = _p_bronze(IZ_OLIVE_BRONZE)
    p_slate_steel = _p_bronze(_srgb_metal('#6b727d'), fabric='metal.steel')
    p_canvas = P(IZ_SALT_CANVAS, 0.05, [
        B('bottom', 0.0, 0.026, 'solid', IZ_OXBLOOD),
        B('top', 0.0, 0.016, 'solid', IZ_OLIVE_BRONZE),
    ], fabric='cloth.canvas.duck.army')
    p_crest = P(IZ_OXBLOOD, 0.04, [B('top', 0.0, 0.022, 'solid', IZ_OCHRE_GOLD)], fabric='plumage.feathers.raptor')
    p_kilt = _p_pteruges(IZ_OXBLOOD, IZ_OLIVE_BRONZE)
    p_leather = _p_leather(IZ_SADDLE_UMBER, IZ_OLIVE_BRONZE)
    p_net = P(IZ_SALT_CANVAS, 0.06, [B('bottom', 0.0, 0.022, 'solid', IZ_OXBLOOD)], fabric='straw.reed.plaited')

    # 1. HEAD: Weathered sea-slate chitin & olive-bronze coastal galea with oxblood-vermilion boarding crest
    gid = f'iziz_{sex}_crab_galea'
    entries.append(_assemble(
        gid, 'Land-Crab Marine Chitin-Carapace Galea', 'head',
        forged_galea(gid, p_chitin, p_olive_brz, crest_paint=p_crest, cheek_guards=True, neck_guard=True, f_low=-0.10),
        covers_hair=True,
    ))

    # 2. TORSO: Sea-slate chitin carapace lamellar lorica + salt-cream canvas elbow sleeves + olive-bronze gorget + 4-lame chitin pauldrons + belt
    gid = f'iziz_{sex}_crab_lorica'
    cuirass, build_ov = forged_cuirass(
        gid, p_chitin, trim_paint=p_olive_brz, style='lamellar', plackart=False, rivets=True,
    )
    slvs = _iziz_sleeves(gid, 'elbow', p_canvas)
    _pre_expand_trunk_for_sleeves(cuirass, slvs)
    ov_pts = build_ov(cuirass)
    gorget_pts = forged_gorget(f'{gid}_gorget', p_olive_brz, p_slate_steel, [cuirass], width=0.115, drop=0.084, v_point=True)
    paulds = forged_pauldrons(gid, p_chitin, trim_paint=p_olive_brz, lames=4, haute_piece=True, besagew=False)
    belt = _proud_belt(f'{gid}_belt', core.WAIST - 0.045, core.WAIST + 0.026, p_leather, [cuirass, *ov_pts],
                       clearance=0.0092, extra_kilt_ease=0.028)
    parts_t = [cuirass, *slvs, *ov_pts, *gorget_pts, *paulds, belt]
    entries.append(_assemble(gid, 'Land-Crab Marine Chitin-Carapace Lorica', 'torso', parts_t))

    # 3. GLOVES: Sea-slate chitin & olive-bronze marine boarding plate gauntlets with solid winged elbow couters
    gid = f'iziz_{sex}_crab_claws'
    entries.append(_assemble(
        gid, 'Land-Crab Marine Chitin Claw-Gauntlets', 'gloves',
        forged_plate_gauntlets(gid, p_chitin, p_olive_brz, finger_paint=p_leather, couter=True),
    ))

    # 4. LEGS: 14-strap sculpted 3D oxblood-madder & olive-bronze boarding pteruges skirt over salt-cream canvas breeches
    gid = f'iziz_{sex}_crab_kilt'
    entries.append(_assemble(
        gid, 'Land-Crab Marine Oxblood & Olive-Bronze Boarding Kilt', 'legs',
        forged_pteruges_skirt(gid, p_kilt, under_paint=p_canvas, metal_trim_paint=p_olive_brz, n_straps=14, with_tassets=False),
        legged=True,
    ))

    # 5. FEET: Cord-laced marine deck caligae sandals
    gid = f'iziz_{sex}_crab_sandals'
    entries.append(_assemble(
        gid, 'Land-Crab Marine Deck Caligae Sandals', 'feet',
        sandal(gid, p_leather, p_olive_brz, laces=True),
    ))

    # 6. BACK: Rolled boarding-net & sea-slate carapace dorsal pack on coat-clearing dorsal pad
    gid = f'iziz_{sex}_crab_net_pack'
    entries.append(_assemble(
        gid, 'Land-Crab Marine Boarding-Net & Carapace Pack', 'back',
        _iziz_dorsal_pack(gid, p_chitin, p_olive_brz, p_leather, dims=(0.22, 0.105, 0.24), bedroll_paint=p_net, clearance=0.054, host_torso=parts_t),
    ))
    return entries


def _build_pc_legatus(sex):
    entries = []
    # Coordinated 1:1 with `msh_centurion_sword` (`#957d5b` antique bronze-gold) & `msh_centurion_shield` (`#393c2a` blackened bronze-slate & `#715938` antique gold)
    p_gold = _p_gold(IZ_LEGATUS_GOLD)
    p_dark_slate = _p_bronze(IZ_LEGATUS_SLATE, fabric='metal.bronze')
    p_hex = _p_hex_relic(IZ_LEGATUS_SLATE_MAT, IZ_LEGATUS_GOLD)
    p_madder = _p_clavus_robe(IZ_MADDER_RED, IZ_OCHRE_GOLD, fabric='cloth.silk')
    p_pter_madder = _p_pteruges(IZ_MADDER_RED, IZ_LEGATUS_GOLD)
    p_palud = _p_paludamentum(IZ_MADDER_RED, IZ_OCHRE_GOLD)
    p_crest = P(IZ_MADDER_RED, 0.04, [
        B('top', 0.0, 0.022, 'solid', IZ_OCHRE_GOLD),
        B('bottom', 0.0, 0.016, 'solid', IZ_OCHRE_GOLD),
    ], fabric='plumage.feathers.raptor')
    p_cream = P('cream', 0.03, fabric='cloth.silk')

    # 1. HEAD: Blackened bronze-slate & burnished antique-gold Legatus galea with Sol Invictus visage mask & transverse madder-and-gold crest
    gid = f'iziz_{sex}_pc_legatus_helm'
    helm_pts = _resculpt_outer_visor(
        forged_galea(
            gid, p_dark_slate, p_gold, crest_paint=p_crest,
            transverse=True, visor_style='praetorian_mask', visor_paint=p_gold, neck_guard=True,
        ),
        gid, p_gold,
    )
    entries.append(_assemble(
        gid, 'Imperial Solar Legatus Sun-Visor Galea', 'head',
        helm_pts, covers_hair=True, covers_face=True,
    ))

    # 2. TORSO: Blackened bronze-slate & antique-gold musculata cuirass + antique-gold plackart + madder silk wrist sleeves + gilded gorget + 4-lame pauldrons + belt & boss
    gid = f'iziz_{sex}_pc_legatus_cuirass'
    cuirass, build_ov = forged_cuirass(
        gid, p_hex, trim_paint=p_gold, style='musculata', plackart=True, rivets=True,
    )
    slvs = _iziz_sleeves(gid, 'wrist', p_madder)
    _pre_expand_trunk_for_sleeves(cuirass, slvs)
    ov_pts = build_ov(cuirass)
    gorget_pts = forged_gorget(f'{gid}_gorget', p_gold, p_dark_slate, [cuirass], width=0.115, drop=0.072, v_point=True)
    paulds = forged_pauldrons(gid, p_gold, trim_paint=p_dark_slate, lames=4, haute_piece=True, besagew=True)
    cingulum = _proud_belt(f'{gid}_cingulum', core.WAIST - 0.045, core.WAIST + 0.026, p_gold, [cuirass, *ov_pts],
                           clearance=0.0092, extra_kilt_ease=0.030)
    boss = _solar_pectoral_boss(gid, p_gold, p_dark_slate, [cuirass, *ov_pts, gorget_pts[1]], radius=0.054)
    parts_t = [cuirass, *slvs, *ov_pts, *gorget_pts, *paulds, cingulum, *boss]
    entries.append(_assemble(gid, 'Imperial Solar Legatus Blackened-Slate & Antique-Gold Lorica', 'torso', parts_t))

    # 3. GLOVES: Burnished antique-gold & blackened-slate plate gauntlets with knuckle gadlings & solid winged elbow couters
    gid = f'iziz_{sex}_pc_legatus_gauntlets'
    entries.append(_assemble(
        gid, 'Imperial Solar Legatus Gilded Manica Gauntlets', 'gloves',
        forged_plate_gauntlets(gid, p_gold, p_dark_slate, finger_paint=p_madder, couter=True),
    ))

    # 4. LEGS: Madder-vermilion/gold 3D pteruges + solid 3-lame antique-gold thigh tassets over ivory-cream silk braccae
    gid = f'iziz_{sex}_pc_legatus_tassets'
    entries.append(_assemble(
        gid, 'Imperial Solar Legatus Pteruges & Gilded Tassets', 'legs',
        forged_pteruges_skirt(
            gid, p_pter_madder, under_paint=p_cream, metal_trim_paint=p_gold,
            with_tassets=True, tasset_paint=p_gold,
        ),
        legged=True,
    ))

    # 5. FEET: Burnished antique-gold greaves, blackened-slate winged poleyns & articulated sabatons over madder/gold leather
    gid = f'iziz_{sex}_pc_legatus_greaves'
    entries.append(_assemble(
        gid, 'Imperial Solar Legatus Fluted Gilded Greaves & Sabatons', 'feet',
        forged_greaves_and_sabatons(
            gid, p_gold, trim_paint=p_dark_slate,
            boot_leather_paint=_p_leather(IZ_MADDER_RED, IZ_LEGATUS_GOLD), poleyn=True, sabatons=True,
        ),
    ))

    # 6. BACK: Imperial madder-vermilion & gold paludamentum + dorsal antique-gold Sun-Orb vexillum standard
    gid = f'iziz_{sex}_pc_legatus_vexillum'
    palud = _iziz_cape(f'{gid}_paludamentum', core.ANKLE + 0.16, p_palud, flare=0.12, host_torso=parts_t)
    cape_v = palud.P.reshape(-1, 3)

    def _cape_back_y(z_q, r_win=0.036):
        m_c = (np.abs(cape_v[:, 0]) <= r_win) & (np.abs(cape_v[:, 2] - z_q) <= r_win)
        if m_c.any():
            return float(cape_v[m_c, 1].max())
        return float(cape_v[:, 1].min())

    z_p0 = core.CHEST - 0.035
    z_p1 = core.TOP - 0.012
    z_p2 = core.TOP + 0.255
    z_pm = 0.5 * (z_p0 + z_p1)
    y_p0 = _cape_back_y(z_p0) + 0.022
    y_pm = _cape_back_y(z_pm) + 0.024
    y_p1 = max(_cape_back_y(z_p1) + 0.026, 0.148)
    y_p2 = max(y_p0, y_pm, y_p1) + 0.008
    pole_pts = [
        np.array([0.0, y_p0, z_p0]),
        np.array([0.0, y_pm, z_pm]),
        np.array([0.0, y_p1, z_p1]),
        np.array([0.0, y_p2, z_p2]),
    ]
    rgt_b = np.array([-1.0, 0.0, 0.0], dtype=np.float64)
    top_p = pole_pts[-1]
    y_clasp = _cape_back_y(z_pm, r_win=0.058) + 0.014
    vex_parts = _mark_rigid_dorsal([
        rosette(f'{gid}_clasp', np.array([0.0, y_clasp, z_pm]),
                BACK_DIR, rgt_b, radius=0.026, paint=p_gold, n=12, thick=0.010, rigid_joint='Spine2'),
        tube(f'{gid}_pole', pole_pts, 0.010, p_dark_slate, n=10, rigid_joint='Spine2'),
        rosette(f'{gid}_orb', top_p, BACK_DIR, rgt_b, radius=0.054, paint=p_gold, n=16, thick=0.012, rigid_joint='Spine2'),
        tube(f'{gid}_xbar', [top_p - np.array([0.10, 0.0, 0.06]), top_p + np.array([0.10, 0.0, -0.06])],
             0.007, p_gold, n=8, rigid_joint='Spine2'),
    ])
    entries.append(_assemble(gid, 'Imperial Solar Legatus Paludamentum & Sun Vexillum', 'back', [palud, *vex_parts]))
    return entries


# ===========================================================================================================
# OUTFIT MAP & PEOPLES.JSON ENTRY BUILDER
# ===========================================================================================================
def _outfits_for_sex(sex):
    praetorian_spec = {
        'region': 'core',
        'head': f'iziz_{sex}_praetorian_helm',
        'torso': f'iziz_{sex}_praetorian_lorica',
        'gloves': f'iziz_{sex}_praetorian_manica',
        'legs': f'iziz_{sex}_praetorian_tassets',
        'feet': f'iziz_{sex}_praetorian_greaves',
        'back': f'iziz_{sex}_praetorian_cape',
    }
    pc_legatus_spec = {
        'region': 'core',
        'head': f'iziz_{sex}_pc_legatus_helm',
        'torso': f'iziz_{sex}_pc_legatus_cuirass',
        'gloves': f'iziz_{sex}_pc_legatus_gauntlets',
        'legs': f'iziz_{sex}_pc_legatus_tassets',
        'feet': f'iziz_{sex}_pc_legatus_greaves',
        'back': f'iziz_{sex}_pc_legatus_vexillum',
        'type': 'pc',
        'label': 'Imperial Solar Legatus (PC Hero)',
    }
    if sex == 'm':
        praetorian_spec['beard'] = None
        pc_legatus_spec['beard'] = None

    return {
        'peasant': {
            'region': 'core',
            'head': f'iziz_{sex}_peasant_hood',
            'torso': f'iziz_{sex}_peasant_tunic',
            'gloves': f'iziz_{sex}_peasant_cuffs',
            'legs': f'iziz_{sex}_peasant_trousers',
            'feet': f'iziz_{sex}_peasant_wraps',
            'back': f'iziz_{sex}_peasant_basket',
        },
        'trade': {
            'region': 'core',
            'head': f'iziz_{sex}_trade_cap',
            'torso': f'iziz_{sex}_trade_coat',
            'gloves': f'iziz_{sex}_trade_cuffs',
            'legs': f'iziz_{sex}_trade_trousers',
            'feet': f'iziz_{sex}_trade_boots',
            'back': f'iziz_{sex}_trade_satchel',
        },
        'aedile': {
            'region': 'core',
            'head': f'iziz_{sex}_aedile_wreath',
            'torso': f'iziz_{sex}_aedile_toga',
            'gloves': f'iziz_{sex}_aedile_rings',
            'legs': f'iziz_{sex}_aedile_trousers',
            'feet': f'iziz_{sex}_aedile_calcei',
            'back': f'iziz_{sex}_aedile_drape',
        },
        'noble': {
            'region': 'core',
            'head': f'iziz_{sex}_noble_crown',
            'torso': 'iziz_m_noble_robe' if sex == 'm' else 'iziz_f_noble_gown',
            'gloves': f'iziz_{sex}_noble_bracers',
            'legs': 'iziz_m_noble_trousers' if sex == 'm' else 'iziz_f_noble_skirt',
            'feet': f'iziz_{sex}_noble_boots',
            'back': f'iziz_{sex}_noble_mantle',
        },
        'flamen': {
            'region': 'core',
            'head': f'iziz_{sex}_flamen_apex',
            'torso': f'iziz_{sex}_flamen_vestment',
            'gloves': f'iziz_{sex}_flamen_cuffs',
            'legs': f'iziz_{sex}_flamen_alb',
            'feet': f'iziz_{sex}_flamen_sandals',
            'back': f'iziz_{sex}_flamen_stole_cape',
        },
        'heliarch': {
            'region': 'core',
            'head': f'iziz_{sex}_heliarch_corona',
            'torso': f'iziz_{sex}_heliarch_planeta',
            'gloves': f'iziz_{sex}_heliarch_epimanikia',
            'legs': f'iziz_{sex}_heliarch_skirt',
            'feet': f'iziz_{sex}_heliarch_campagi',
            'back': f'iziz_{sex}_heliarch_cape',
        },
        'pontifex': {
            'region': 'core',
            'head': f'iziz_{sex}_pontifex_tiara',
            'torso': f'iziz_{sex}_pontifex_sakkos',
            'gloves': f'iziz_{sex}_pontifex_cuffs',
            'legs': f'iziz_{sex}_pontifex_train',
            'feet': f'iziz_{sex}_pontifex_buskins',
            'back': f'iziz_{sex}_pontifex_halo_rig',
            'type': 'important_npc',
        },
        'skirmisher': {
            'region': 'core',
            'head': f'iziz_{sex}_skirmisher_crest',
            'torso': f'iziz_{sex}_skirmisher_harness',
            'gloves': f'iziz_{sex}_skirmisher_vambraces',
            'legs': f'iziz_{sex}_skirmisher_kilt',
            'feet': f'iziz_{sex}_skirmisher_caligae',
            'back': f'iziz_{sex}_skirmisher_quiver',
        },
        'legionary': {
            'region': 'core',
            'head': f'iziz_{sex}_legion_galea',
            'torso': f'iziz_{sex}_legion_segmentata',
            'gloves': f'iziz_{sex}_legion_manica',
            'legs': f'iziz_{sex}_legion_pteruges',
            'feet': f'iziz_{sex}_legion_caligae',
            'back': f'iziz_{sex}_legion_sarcina',
        },
        'praetorian': praetorian_spec,
        'forgemaster_pilot': {
            'region': 'core',
            'head': f'iziz_{sex}_pilot_casque',
            'torso': f'iziz_{sex}_pilot_harness',
            'gloves': f'iziz_{sex}_pilot_gauntlets',
            'legs': f'iziz_{sex}_pilot_breeches',
            'feet': f'iziz_{sex}_pilot_boots',
            'back': f'iziz_{sex}_pilot_aegis_pack',
        },
        'watch': {
            'region': 'mercenary',
            'head': f'iziz_{sex}_watch_sallet',
            'torso': f'iziz_{sex}_watch_cuirass',
            'gloves': f'iziz_{sex}_watch_bracers',
            'legs': f'iziz_{sex}_watch_trousers',
            'feet': f'iziz_{sex}_watch_boots',
            'back': f'iziz_{sex}_watch_pack',
        },
        'crab_marine': {
            'region': 'mercenary',
            'head': f'iziz_{sex}_crab_galea',
            'torso': f'iziz_{sex}_crab_lorica',
            'gloves': f'iziz_{sex}_crab_claws',
            'legs': f'iziz_{sex}_crab_kilt',
            'feet': f'iziz_{sex}_crab_sandals',
            'back': f'iziz_{sex}_crab_net_pack',
        },
        'pc_legatus': pc_legatus_spec,
    }


def build_iziz_peoples_entry():
    """Construct complete `peoples.json` entry for Main Iziz (`izani`) preserving canonical phenotype."""
    return {
        'id': 'izani',
        'name': 'Izani',
        'note': (
            "The Empire of Iziz (Main Imperial Core & Core Mercenaries — LORE.md §6.2): Roman / Byzantine / "
            "Western science-fantasy civilization — bronze & ghost-white Ancient hex loricae, crimson/verdigris "
            "pteruges, Imperial sun-orange (#e07a2a) paludamenta, Curule togae praetextae, Solar Flamen / Heliarch "
            "/ Pontifex vestments, Forgemaster walker pilots, Copper-Sallet Watch (MC-02), and chitin-carapace "
            "Land-Crab Auxilia (MC-07) at 100% mpfb_male & mpfb_female parity (tools/garments/cultures/iziz.py)."
        ),
        'ancestry': {
            'african': [0.15, 0.4],
            'asian': [0.15, 0.35],
            'caucasian': [0.35, 0.6],
        },
        'skin': [
            '#d8b08c',
            '#bf9068',
            '#9c6e4a',
            '#7a5235',
        ],
        'hair': [
            '#1a1410',
            '#2a1f17',
            '#3d2c1f',
            '#5a3e27',
        ],
        'eyes': [
            '#2a1a10',
            '#3b2414',
            '#5a3a22',
        ],
        'grey': 0.5,
        'beard': 0.35,
        'styles': {
            'male': [
                'Short_Hair_B',
                'mhair02',
                'elvs_maxwell_hair',
                'culturalibre_hair_05',
                'short02',
            ],
            'female': [
                'elvs_50s_updo',
                'elvs_braid_bun',
                'Messy_Bun',
                'elvs_island_princess_hair',
                'braid01',
            ],
        },
        'tiers': IZIZ_TIER_SHARES,
        'tier_labels': IZIZ_TIER_LABELS,
        'outfits': {
            'male': _outfits_for_sex('m'),
            'female': _outfits_for_sex('f'),
        },
    }


def build_iziz_kit():
    """Compile all 14 Main Iziz tiers across `mpfb_male` and `mpfb_female` inside `iziz_motif_scope()`."""
    builders = [
        _build_peasant,
        _build_trade,
        _build_aedile,
        _build_noble,
        _build_flamen,
        _build_heliarch,
        _build_pontifex,
        _build_skirmisher,
        _build_legionary,
        _build_praetorian,
        _build_forgemaster_pilot,
        _build_watch,
        _build_crab_marine,
        _build_pc_legatus,
    ]
    entries = []
    with iziz_motif_scope():
        for body_id, sex in (('mpfb_male', 'm'), ('mpfb_female', 'f')):
            set_body(body_id)
            for fn in builders:
                for ent in fn(sex):
                    ent['_body'] = body_id
                    entries.append(ent)
                gc.collect()
    return entries


def _validate_manifest(kit_entries, peoples_entry):
    stranger_sum = sum(sh for tid, sh in peoples_entry['tiers'] if not tid.startswith('pc_'))
    assert abs(stranger_sum - 1.0) < 1e-9, f'Stranger tier shares sum to {stranger_sum}, expected 1.00'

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

    for sex_key, body_id in (('male', 'mpfb_male'), ('female', 'mpfb_female')):
        sex_outfits = peoples_entry['outfits'][sex_key]
        assert len(sex_outfits) == 14, f'Expected 14 {sex_key} tiers, got {len(sex_outfits)}'
        for tid, spec in sex_outfits.items():
            for slot in ('head', 'torso', 'gloves', 'legs', 'feet', 'back'):
                if slot in spec:
                    pid = spec[slot]
                    assert (body_id, pid) in by_body_id, f'Outfit {sex_key}.{tid}.{slot} -> {pid} missing from {body_id}'
                    assert by_body_id[(body_id, pid)]['slot'] == slot, (
                        f'Slot mismatch on {pid}: expected {slot}, got {by_body_id[(body_id, pid)]["slot"]}'
                    )


def main():
    t0 = time.perf_counter()
    kit_entries = build_iziz_kit()
    peoples_entry = build_iziz_peoples_entry()
    _validate_manifest(kit_entries, peoples_entry)

    manifest_path = CULTURES_DIR / 'iziz_manifest.json'
    manifest_data = {
        'culture': 'izani',
        'kit_entries': kit_entries,
        'peoples_entry': peoples_entry,
    }
    manifest_path.write_text(json.dumps(manifest_data, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = sum(1 for e in kit_entries if e['_body'] == 'mpfb_male')
    n_f = sum(1 for e in kit_entries if e['_body'] == 'mpfb_female')
    print(f'Successfully built {len(kit_entries)} Main Iziz pieces ({n_m} male, {n_f} female) across 14 tiers in {dt:.2f}s.')
    print(f'Saved manifest to {manifest_path}')


if __name__ == '__main__':
    main()
