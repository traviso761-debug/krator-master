"""Royal Jimjam Skywatch Astrologers, Astronomer-Priest, Visiting Monk Scholar & Civilian Wardrobe (`jimjam_skywatch_wave.py`).

Extends the Kingdom of Jimjam (`jimjam`) wardrobe at 100% `mpfb_male` & `mpfb_female` parity (`jjm_{m,f}_*`)
with 9 complete, canon-grounded outfits (`JJ1`–`JJ4` & `HM-13` Longsong–Skywatch chapterhouse):

A. **3 Royal Jimjam Skywatch Astrologers (`+3,745 m` Royal Observatory & Raja's Eye Dome)**:
   1. `skywatch_royal_eye`    — Royal Astrologer of the Raja's Eye (Dual Emerald Refractor Pagri, Qiviut-Lined Star-Postin & Brass Telescope)
   2. `skywatch_ephemerist`   — Royal Skywatch Star-Chart Ephemerist (Fluted Kulah-Taj, Constellation Angarkha, Brass Epaulettes & Planisphere)
   3. `skywatch_heliographer` — Royal Skywatch Solstice & Beacon Astrologer (Smoked-Glare Visor Diadem, Qiviut Choga & Sunray Heliograph Mirror)

B. **1 Astronomer-Priest (`astronomer_priest`)**:
   4. `astronomer_priest`     — Jamṭōkku Astronomer-Priest of the Solstice & Three Wheels (Alabaster Sunburst Mitre-Mukut, Liturgy Vestment & Sanctuary Mantle)

C. **1 Visiting Monk Scholar (`visiting_monk_scholar`)**:
   5. `visiting_monk_scholar` — Visiting Order of Historians Long-Count Scholar (`HM-13` Pandita Cap w/ Brass Spectacles, Maroon/Saffron Kesa w/ Five-Wanderer Guest Stole & Bamboo Pothi Book-Frame)

D. **4 New Jimjam Civilian Outfits (`JJ1` Capital, Step-Tanks & `JJ4` Upland Towns)**:
   6. `lotus_weaver`          — Sunboll Muslin & Kalamkari Bazaar Weaver / Draper
   7. `spice_merchant`        — Tāmarai-āṟu Emerald-Sadri Spice, Tea & Arrack Guild Factor
   8. `lotus_gardener`        — Kuḷam Step-Tank Lotus-Tender & Monsoon Reed-Hat Orchardist
   9. `cempu_townsfolk`       — Cempu-Malai & Skywatch Upland Wool-Pheran & Kullu-Topi Townsfolk

Run standalone:
    python -u tools/garments/cultures/jimjam_skywatch_wave.py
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
from garments.core import (
    L, R, set_body, first_hit, head_frame, chest_front, assemble_garment,
)
from garments.paint import P, B, PN, C, COTTON, WOOL
from garments.types.torso import (
    torso_tube, stand_collar, collar_disc, cape, tabard, crossed_sash, pauldron,
)
from garments.types.limbs import sleeve, sleeves, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import (
    head_rings, brim, tower_hat, turban, crown_band, horn,
)
from garments.types.accoutrements import (
    blob, belt_sash, pouch_belt, button_row, tube, rosette,
)

from garments.cultures.jimjam import (
    BACK_DIR,
    JJM_COLORS,
    _jjm_motif_ctx,
    _open_brow_kulah,
    _low_nape_turban,
    _mukut_kulah,
    _proud_crossed_sash,
    _proud_belt,
    _court_mantle,
    _expand_cuffs,
    _dorsal_pad,
    _host_anchor,
)

WAVE_COLORS = {
    'jjm_falu_red':    (0.340, 0.052, 0.032),  # Skywatch / Cempu-malai iron-node falu red
    'jjm_copper_warm': (0.720, 0.340, 0.140),  # Hammered Cempu-malai copper
    'jjm_lotus_pink':  (0.680, 0.180, 0.320),  # Kuḷam lotus blossom pink
    'jjm_citron_yel':  (0.780, 0.620, 0.080),  # Ghost-gum / citron yellow
    'jjm_qiviut_fur':  (0.910, 0.895, 0.855),  # Sasquatch silent-barter winter qiviut
    'jjm_mica_smoke':  (0.055, 0.075, 0.068),  # Smoked mica / beryl solar glare lens
}
for _k, _v in WAVE_COLORS.items():
    C.setdefault(_k, _v)
for _k, _v in JJM_COLORS.items():
    C.setdefault(_k, _v)

WAVE_MOTIFS = {
    'jjm_star_ephemeris',
    'jjm_sun_wheel_liturgy',
    'jjm_kalamkari_lotus',
    'jjm_kullu_border',
    'jjm_monk_kesa_pleats',
}


def _jjm_wave_motif(style, w, h, fg, bg):
    H, W = max(h, 1), max(w, 1)
    img = np.empty((H, W, 3), dtype=np.float64)
    img[:] = bg
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / W
    v = (yy + 0.5) / H

    if style == 'jjm_star_ephemeris':
        # Royal Skywatch celestial ephemeris brocade: golden declination arcs, Companion dial & star clusters
        cu = (u * 3.0) % 1.0 - 0.5
        cv = (v * 3.0) % 1.0 - 0.5
        r = np.hypot(cu, cv)
        decl = (np.abs(r - 0.34) < 0.024) | (np.abs(r - 0.18) < 0.020)
        cross = ((np.abs(cu) < 0.016) | (np.abs(cv) < 0.016)) & (r < 0.38)
        stars = (np.sin(u * 67.0 + v * 43.0) * np.cos(u * 53.0 - v * 71.0)) > 0.90
        teal_neb = (r < 0.32) & (r > 0.20)
        img[teal_neb] = 0.65 * np.asarray(bg) + 0.35 * np.asarray(C['jjm_frost'])
        img[decl | cross] = fg
        img[stars] = C['jjm_veil']
        return np.clip(img, 0.0, 1.0)

    elif style == 'jjm_sun_wheel_liturgy':
        # Sacred Solstice & Three-Wheels liturgical silk: golden solar rays, solstice arch & crimson borders
        cu = (u * 4.0) % 1.0 - 0.5
        cv = (v * 3.0) % 1.0 - 0.5
        r = np.hypot(cu, cv)
        ang = np.arctan2(cv, cu)
        rays = (r < 0.38) & (r > 0.12) & (np.cos(ang * 12.0) > 0.62)
        wheel = (np.abs(r - 0.28) < 0.030) | (r < 0.08)
        border = (v < 0.07) | (v > 0.93)
        img[rays | wheel] = fg
        img[border] = C['jjm_rust']
        return np.clip(img, 0.0, 1.0)

    elif style == 'jjm_kalamkari_lotus':
        # Block-printed Sunboll-muslin kalamkari: stylized lotus medallions & indigo/madder creeping vines
        cu = (u * 5.0) % 1.0 - 0.5
        cv = (v * 5.0) % 1.0 - 0.5
        r = np.hypot(cu, cv)
        ang = np.arctan2(cv, cu)
        petal = r < (0.24 + 0.09 * np.cos(ang * 8.0))
        core_l = r < 0.09
        vine = np.abs(np.sin(u * 2.0 * math.pi * 5.0 + 0.8 * np.sin(v * 18.0))) < 0.11
        img[vine] = fg
        img[petal] = C['jjm_lotus_pink']
        img[core_l] = C['jjm_crown']
        return np.clip(img, 0.0, 1.0)

    elif style == 'jjm_kullu_border':
        # Highland Cempu-malai / Skywatch tapestry band: stepped diamond & chevron keys in frost-teal, gold & red
        su = (u * 14.0) % 1.0 - 0.5
        sv = (v * 4.0) % 1.0 - 0.5
        d_man = np.abs(su) + np.abs(sv)
        d1 = d_man < 0.42
        d2 = d_man < 0.24
        d3 = d_man < 0.10
        img[d1] = C['jjm_frost']
        img[d2] = C['jjm_crown']
        img[d3] = C['jjm_veil']
        stripe = (v < 0.10) | (v > 0.90)
        img[stripe] = fg
        return np.clip(img, 0.0, 1.0)

    elif style == 'jjm_monk_kesa_pleats':
        # Order of Historians patched monastic kesa grid: madder-maroon panels framed by saffron & indigo seams
        gu = (u * 7.0) % 1.0
        gv = (v * 5.0) % 1.0
        seam = (gu < 0.09) | (gv < 0.10)
        pleat = 0.90 + 0.10 * np.sin(u * 2.0 * math.pi * 28.0)
        img[:] = np.asarray(bg)[None, None, :] * pleat[:, :, None]
        img[seam] = fg
        return np.clip(img, 0.0, 1.0)

    return np.clip(img, 0.0, 1.0)


@contextmanager
def _jjm_wave_ctx():
    with _jjm_motif_ctx():
        prev = paint_mod.motif

        def _patched_wave(style, w, h, fg, bg, aspect=1.0):
            if style in WAVE_MOTIFS:
                return _jjm_wave_motif(style, w, h, fg, bg)
            return prev(style, w, h, fg, bg, aspect=aspect)

        paint_mod.motif = _patched_wave
        try:
            yield
        finally:
            paint_mod.motif = prev


# ===============================================================================================================
# SHARED LOWERS, FOOTWEAR & CUFFS FOR WAVE-2 JIMJAM / SKYWATCH / MONK OUTFITS
# ===============================================================================================================
def _build_wave_shared(sex):
    entries = []

    # 1. Skywatch Fleece-Lined Leather & Skarn-Brass Observatory Boots (`feet`)
    p_qboot = P('jjm_ash', 0.04, [
        B('top', 0.0, 0.16, 'solid', 'jjm_qiviut_fur'),
        B('top', 0.16, 0.21, 'solid', 'jjm_skarn_brass'),
    ], fabric='leather.cuir_bouilli')
    entries.append(assemble_garment(
        f'jjm_{sex}_qiviut_boots', 'Skywatch Qiviut-Lined Leather & Skarn-Brass Observatory Boots', 'feet', 'jimjam',
        boots(f'jjm_{sex}_qiviut_boots', P('soot', 0.06), p_qboot, top=0.44, wraps=2,
              wrap_paint=P('jjm_skarn_brass', 0.02, fabric='metal.gold'), ease_top=0.026),
    ))

    # 2. Visiting Monk Spiral Wool Puttees & Highland Travel Boots (`feet`)
    p_puttee = P('orderblue', 0.05, [
        B('top', 0.0, 0.08, 'solid', 'osaffron'),
    ], fabric=WOOL)
    entries.append(assemble_garment(
        f'jjm_{sex}_monk_puttees', 'Historian Monk Order-Blue Spiral Shin-Puttees & Travel Boots', 'feet', 'jimjam',
        boots(f'jjm_{sex}_monk_puttees', P('leather', 0.06), p_puttee, top=0.46, wraps=3,
              wrap_paint=P('osaffron', 0.04, fabric=COTTON), ease_top=0.024),
    ))

    # 3. Double-Dark Indigo & Gold-Zari Royal Skywatch Churidar (`legs`)
    p_tw_chur = P('jjm_twilight', 0.03, [
        B('bottom', 0.0, 0.05, 'solid', 'jjm_skarn_brass'),
    ], [PN(0.0, 1.0, 'star_stole', 'jjm_skarn_brass', 'jjm_twilight', 0.16)], fabric='cloth.silk')
    entries.append(assemble_garment(
        f'jjm_{sex}_twilight_churidar', 'Skywatch Double-Dark Indigo & Gold-Zari Wool-Silk Churidar', 'legs', 'jimjam',
        trousers(f'jjm_{sex}_twilight_churidar', p_tw_chur, cuff=core.ANKLE + 0.08, ease=0.015, bag=0.008, rows=14, n=22),
        legged=True,
    ))

    # 4. Visiting Monk Gathered Highland Wool Trousers (`legs`)
    p_mnk_tr = P('orderblue', 0.05, [B('bottom', 0.0, 0.05, 'solid', 'omaroon')], fabric=WOOL)
    entries.append(assemble_garment(
        f'jjm_{sex}_monk_trousers', 'Order of Historians Gathered Wool Scholar Trousers', 'legs', 'jimjam',
        trousers(f'jjm_{sex}_monk_trousers', p_mnk_tr, cuff=core.ANKLE + 0.08, ease=0.017, bag=0.012, rows=14, n=22),
        legged=True,
    ))

    # 5. Astronomer-Priest Saffron & Veḷḷai-White Liturgical Temple Dhoti (`legs`, `legged=False`)
    p_pr_dh = P('jjm_veil', 0.03, [
        B('bottom', 0.0, 0.12, 'jjm_sun_wheel_liturgy', 'jjm_skarn_brass', 'jjm_crown', 0.14),
        B('top', 0.0, 0.04, 'solid', 'jjm_rust'),
    ], [PN(0.0, 1.0, 'jjm_three_wheels', 'jjm_crown', 'jjm_veil', 0.18)], fabric='cloth.silk')
    entries.append(assemble_garment(
        f'jjm_{sex}_priest_dhoti', 'Solstice Sanctuary Saffron & Alabaster-White Silk Temple Dhoti', 'legs', 'jimjam',
        [torso_tube(f'jjm_{sex}_priest_dhoti', core.WAIST + 0.015, core.ANKLE + 0.06, 0.025, p_pr_dh,
                    n=42, rows=21, hang_from=core.WAIST - 0.035, flare=0.095)],
        legged=False,
    ))

    # 6. Kalamkari Block-Printed Sunboll-Cotton Bazaar Wrap Skirt / Veshti (`legs`, `legged=False`)
    p_kal_sk = P('jjm_veil', 0.03, [
        B('bottom', 0.0, 0.10, 'solid', 'indigo'),
        B('bottom', 0.10, 0.14, 'solid', 'jjm_crown'),
    ], [PN(0.0, 1.0, 'jjm_kalamkari_lotus', 'indigo', 'jjm_veil', 0.18)], fabric='cloth.cotton.muslin')
    entries.append(assemble_garment(
        f'jjm_{sex}_kalamkari_skirt', 'Block-Printed Kalamkari Lotus & Indigo Sunboll Wrap-Skirt', 'legs', 'jimjam',
        [torso_tube(f'jjm_{sex}_kalamkari_skirt', core.WAIST + 0.015, core.ANKLE + 0.08, 0.025, p_kal_sk,
                    n=42, rows=20, hang_from=core.WAIST - 0.035, flare=0.10)],
        legged=False,
    ))

    # 7. Kuḷam Step-Tank Turquoise & Citron-Bordered Gardener Lungi (`legs`, `legged=False`)
    p_gar_lu = P('jjm_frost', 0.04, [
        B('bottom', 0.0, 0.08, 'solid', 'jjm_citron_yel'),
        B('top', 0.0, 0.04, 'solid', 'jjm_rust'),
    ], [PN(0.0, 1.0, 'jjm_lungi_check', 'jjm_veil', 'jjm_frost', 0.16)], fabric='cloth.cotton.muslin')
    entries.append(assemble_garment(
        f'jjm_{sex}_lotus_lungi', 'Kulham Step-Tank Turquoise & Citron Checked Cotton Lungi', 'legs', 'jimjam',
        [torso_tube(f'jjm_{sex}_lotus_lungi', core.WAIST + 0.015, core.KNEE - 0.04, 0.025, p_gar_lu,
                    n=42, rows=16, hang_from=core.WAIST - 0.035, flare=0.072)],
        legged=False,
    ))

    # 8. Cempu-Malai Upland Woollen Kullu-Bordered Shalwar (`legs`, `legged=True`)
    p_up_sh = P('indigo', 0.05, [
        B('bottom', 0.0, 0.08, 'jjm_kullu_border', 'jjm_falu_red', 'indigo', 0.12),
    ], fabric=WOOL)
    entries.append(assemble_garment(
        f'jjm_{sex}_upland_shalwar', 'Cempu-Malai Indigo Woollen Shalwar with Kullu Tapestry Cuffs', 'legs', 'jimjam',
        trousers(f'jjm_{sex}_upland_shalwar', p_up_sh, cuff=core.ANKLE + 0.08, ease=0.017, bag=0.012, rows=14, n=22),
        legged=True,
    ))

    # 9. Skywatch Qiviut-Cuffed & Skarn-Brass Observatory Gloves (`gloves`)
    p_qglv = P('jjm_twilight', 0.04, [
        B('top', 0.0, 0.22, 'solid', 'jjm_qiviut_fur'),
        B('bottom', 0.0, 0.06, 'solid', 'jjm_skarn_brass'),
    ], fabric='leather.polished')
    entries.append(assemble_garment(
        f'jjm_{sex}_qiviut_mitts', 'Skywatch Qiviut-Fur Cuffed & Brass-Splinted Observatory Gloves', 'gloves', 'jimjam',
        _expand_cuffs(
            full_gloves(f'jjm_{sex}_qiviut_mitts', p_qglv, P('jjm_ash', 0.04, fabric='leather.polished'),
                        f0=0.55, ease=0.018, knuckle_paint=P('jjm_skarn_brass', 0.02, fabric='metal.gold')),
            extra=0.0065,
        ),
    ))

    # 10. Civilian Lacquer, Glass & Copper Bazaar Wrist-Bangles (`gloves`)
    p_lac = P('jjm_lotus_pink', 0.02, [
        B('top', 0.0, 0.12, 'solid', 'jjm_crown'),
        B('bottom', 0.0, 0.12, 'solid', 'jjm_frost'),
    ], fabric='ceramic.mask.porcelain')
    entries.append(assemble_garment(
        f'jjm_{sex}_bazaar_lac_bangles', 'Jamtōkku Polychrome Lacquer & Turquoise Glass Bazaar Bangles', 'gloves', 'jimjam',
        _expand_cuffs([
            sleeve(f'jjm_{sex}_lac_L', L, p_lac, f0=0.66, f1=0.95, ease=0.019, flare=0.005, rows=6, n=20),
            sleeve(f'jjm_{sex}_lac_R', R, p_lac, f0=0.66, f1=0.95, ease=0.019, flare=0.005, rows=6, n=20),
        ], extra=0.0065),
    ))

    # 11. Visiting Monk Quilted Order-Blue & Brass Scholar Bracers (`gloves`)
    p_mbrc = P('orderblue', 0.04, [
        B('top', 0.0, 0.08, 'solid', 'osaffron'),
        B('bottom', 0.0, 0.08, 'solid', 'jjm_skarn_brass'),
    ], fabric=WOOL)
    entries.append(assemble_garment(
        f'jjm_{sex}_monk_bracers', 'Order of Historians Quilted Ink-Scribe Forearm Cuffs', 'gloves', 'jimjam',
        _expand_cuffs([
            sleeve(f'jjm_{sex}_mbrc_L', L, p_mbrc, f0=0.56, f1=0.95, ease=0.019, flare=0.005, rows=6, n=20),
            sleeve(f'jjm_{sex}_mbrc_R', R, p_mbrc, f0=0.56, f1=0.95, ease=0.019, flare=0.005, rows=6, n=20),
        ], extra=0.0065),
    ))

    return entries


# ===============================================================================================================
# 9 COMPLETE NEW TIERS (3 SKYWATCH ASTROLOGERS + 1 ASTRONOMER-PRIEST + 1 MONK SCHOLAR + 4 CIVILIANS)
# ===============================================================================================================
def _build_wave_tiers(sex):
    entries = []
    a, b, up, bk, left = head_frame()
    fwd = -bk

    brass_p   = P('jjm_skarn_brass', 0.02, fabric='metal.gold')
    emerald_p = P('jjm_emerald', 0.01, [B('top', 0.0, 0.03, 'solid', 'jjm_skarn_brass')], fabric='ceramic.mask.porcelain')
    alab_p    = P('jjm_veil', 0.02, fabric='ceramic.mask.porcelain')
    qiviut_p  = P('jjm_qiviut_fur', 0.05, fabric='fur.caribou')

    # ===========================================================================================================
    # 1. `skywatch_royal_eye` — Royal Astrologer of the Raja's Eye (Dome Master & Dual-Lens Refractor Seer)
    # ===========================================================================================================
    gid_h = f'jjm_{sex}_royal_eye_pagri'
    re_turb_p = P('jjm_twilight', 0.03, [
        B('bottom', 0.0, 0.06, 'solid', 'jjm_skarn_brass'),
    ], [PN(0.0, 1.0, 'jjm_star_ephemeris', 'jjm_skarn_brass', 'jjm_twilight', 0.20)], fabric='cloth.silk')
    re_turb = _low_nape_turban(f'{gid_h}_pagri', re_turb_p, bulge=0.040, high=1.14, ease=0.018)
    p_crest = _host_anchor(re_turb, a + (b - a) * 0.80 + fwd * 0.11)
    re_sarpech = rosette(f'{gid_h}_sarpech', p_crest + fwd * 0.005, fwd, left, 0.028, brass_p, n=14, thick=0.014, rigid_joint='Head')
    parts_re_h = [re_turb, re_sarpech]
    p_br = _host_anchor(re_turb, a + (b - a) * 0.60 - left * 0.034 + fwd * 0.10)
    c_re_eye = a + (b - a) * 0.365
    p_eye = c_re_eye - left * 0.032 + fwd * ((first_hit(c_re_eye, fwd) or 0.105) + 0.010)
    parts_re_h.append(tube(f'{gid_h}_arm_R', [p_br, p_eye], 0.0048, brass_p, n=8, rigid_joint='Head'))
    parts_re_h.append(rosette(f'{gid_h}_loupe_base', p_eye + fwd * 0.004, fwd, left, 0.021, brass_p, n=14, thick=0.014, rigid_joint='Head'))
    parts_re_h.append(rosette(f'{gid_h}_loupe_lens', p_eye + fwd * 0.013, fwd, left, 0.015, emerald_p, n=12, thick=0.012, rigid_joint='Head'))
    entries.append(assemble_garment(gid_h, "Raja's Eye Royal Star-Pagri & Hinged Vernier Refractor Loupe", 'head', 'jimjam',
                                    parts_re_h, covers_hair=True))

    gid_t = f'jjm_{sex}_royal_eye_postin'
    re_coat_p = P('jjm_twilight', 0.03, [
        B('bottom', 0.0, 0.09, 'jjm_three_wheels', 'jjm_skarn_brass', 'jjm_rust', 0.12),
        B('top', 0.0, 0.04, 'solid', 'jjm_skarn_brass'),
    ], [PN(0.0, 1.0, 'jjm_star_ephemeris', 'jjm_skarn_brass', 'jjm_twilight', 0.22)], fabric='cloth.brocade.damask')
    re_coat = torso_tube(f'{gid_t}_postin', core.TOP, core.KNEE + 0.03, 0.025, re_coat_p, n=44, rows=21, hang_from=core.WAIST, flare=0.062)
    re_qiv_col = collar_disc(f'{gid_t}_qiviut_shawl', 0.102, qiviut_p, drop=0.076, ease=0.024)
    re_slv = sleeves(gid_t, 'wrist', 0.017, re_coat_p, ease_end=0.010, rows=10)
    re_sash = _proud_crossed_sash(f'{gid_t}_wanderer_baldric',
                                  P('jjm_rust', 0.03, [], [PN(0.0, 1.0, 'jjm_five_wanderers', 'jjm_skarn_brass', 'jjm_rust', 0.20)], fabric='cloth.silk'),
                                  [re_coat, re_qiv_col] + re_slv, width=0.080)
    re_btns = button_row(gid_t, core.CHEST + 0.04, core.WAIST + 0.02, n_buttons=5, paint=emerald_p, ease=0.032)
    entries.append(assemble_garment(gid_t, "Raja's Eye Qiviut-Collared Star-Postin & Five-Wanderer Baldric", 'torso', 'jimjam',
                                    [re_coat, re_qiv_col, re_slv, re_sash] + re_btns))

    gid_b = f'jjm_{sex}_royal_eye_telescope'
    pad, anc = _dorsal_pad(gid_b, P('jjm_rust', 0.04, fabric='leather.polished'), clearance=0.044)
    tele_tube = horn(f'{gid_b}_refractor_tube',
                     [anc - left * 0.07 - up * 0.16 + BACK_DIR * 0.024, anc + left * 0.08 + up * 0.22 + BACK_DIR * 0.028],
                     0.036, 0.048, brass_p, n=16, rows=8, rigid_joint='Spine2')
    tele_lens = rosette(f'{gid_b}_obj_lens', anc + left * 0.08 + up * 0.22 + BACK_DIR * 0.030, up, left, 0.046,
                        emerald_p, n=14, thick=0.014, rigid_joint='Spine2')
    arc_ring = rosette(f'{gid_b}_vernier_arc', anc + BACK_DIR * 0.022, BACK_DIR, left, 0.095, brass_p, n=18, thick=0.016, rigid_joint='Spine2')
    for _p in (tele_tube, tele_lens, arc_ring):
        _p.no_conform = True
    entries.append(assemble_garment(gid_b, "Skywatch Brass Refractor Telescope & Zenith Vernier Cradle", 'back', 'jimjam',
                                    [pad, tele_tube, tele_lens, arc_ring]))

    # ===========================================================================================================
    # 2. `skywatch_ephemerist` — Royal Skywatch Star-Chart Ephemerist (Companion-Dial & Cinder-Splitter)
    # ===========================================================================================================
    gid_h = f'jjm_{sex}_ephemerist_taj'
    ep_taj_p = P('jjm_frost', 0.03, [
        B('bottom', 0.0, 0.08, 'jjm_three_wheels', 'jjm_skarn_brass', 'jjm_twilight', 0.12),
    ], [PN(0.0, 1.0, 'jjm_star_ephemeris', 'jjm_skarn_brass', 'jjm_frost', 0.18)], fabric='cloth.brocade.damask')
    ep_kulah = _open_brow_kulah(f'{gid_h}_kulah_taj', ep_taj_p, f_brow=0.60, f_low=0.14, high=1.24, ease=0.018)
    ep_rim = crown_band(f'{gid_h}_brass_diadem', brass_p, f0=0.59, f1=0.71, ease=0.022, flare=0.008)
    p_ep_b = _host_anchor(ep_rim, a + (b - a) * 0.65 + fwd * 0.11)
    ep_brooch = rosette(f'{gid_h}_companion_brooch', p_ep_b + fwd * 0.005, fwd, left, 0.024, emerald_p, n=12, thick=0.012, rigid_joint='Head')
    entries.append(assemble_garment(gid_h, 'Royal Skywatch Fluted Frost-Teal Kulah-Taj & Companion Brooch', 'head', 'jimjam',
                                    [ep_kulah, ep_rim, ep_brooch], covers_hair=True))

    gid_t = f'jjm_{sex}_ephemerist_angarkha'
    ep_ang_p = P('jjm_frost', 0.03, [
        B('bottom', 0.0, 0.10, 'brocade_skirt', 'jjm_skarn_brass', 'jjm_twilight', 0.12),
        B('top', 0.0, 0.04, 'solid', 'jjm_crown'),
    ], [PN(0.0, 1.0, 'jjm_star_ephemeris', 'jjm_skarn_brass', 'jjm_frost', 0.20)], fabric='cloth.silk.shot')
    ep_robe = torso_tube(f'{gid_t}_angarkha', core.TOP, core.KNEE + 0.04, 0.025, ep_ang_p, n=44, rows=21, hang_from=core.WAIST, flare=0.062)
    ep_col = collar_disc(f'{gid_t}_astrolabe_collar', 0.096, brass_p, drop=0.072, ease=0.022)
    ep_belt = _proud_belt(f'{gid_t}_kamarband', core.WAIST - 0.018, core.WAIST + 0.032,
                          P('jjm_rust', 0.03, [B('top', 0.0, 0.02, 'solid', 'jjm_skarn_brass')], fabric='cloth.silk'), [ep_robe])
    entries.append(assemble_garment(gid_t, 'Royal Skywatch Frost-Teal Star-Chart Angarkha & Brass Astrolabe Epaulettes', 'torso', 'jimjam',
                                    [ep_robe, ep_col, sleeves(gid_t, 'wrist', 0.017, ep_ang_p, ease_end=0.010, rows=10), ep_belt,
                                     pauldron(f'{gid_t}_pL', L, brass_p), pauldron(f'{gid_t}_pR', R, brass_p)]))

    gid_b = f'jjm_{sex}_ephemerist_planisphere'
    pad, anc = _dorsal_pad(gid_b, P('jjm_twilight', 0.04), clearance=0.042)
    plani = rosette(f'{gid_b}_planisphere', anc + up * 0.04 + BACK_DIR * 0.022, BACK_DIR, left, 0.145,
                    P('jjm_frost', 0.02, [B('top', 0.0, 0.05, 'solid', 'jjm_skarn_brass')],
                      [PN(0.0, 1.0, 'jjm_star_ephemeris', 'jjm_skarn_brass', 'jjm_frost', 0.25)], fabric='metal.gold'),
                    n=24, thick=0.020, rigid_joint='Spine2')
    sc_l = horn(f'{gid_b}_scroll_L', [anc - left * 0.11 - up * 0.10 + BACK_DIR * 0.016, anc - left * 0.11 + up * 0.16 + BACK_DIR * 0.016],
                0.022, 0.022, P('jjm_rust', 0.03, [B('top', 0.0, 0.08, 'solid', 'jjm_skarn_brass')], fabric='leather.polished'),
                n=10, rows=5, rigid_joint='Spine2')
    sc_r = horn(f'{gid_b}_scroll_R', [anc + left * 0.11 - up * 0.10 + BACK_DIR * 0.016, anc + left * 0.11 + up * 0.16 + BACK_DIR * 0.016],
                0.022, 0.022, P('jjm_rust', 0.03, [B('top', 0.0, 0.08, 'solid', 'jjm_skarn_brass')], fabric='leather.polished'),
                n=10, rows=5, rigid_joint='Spine2')
    for _p in (plani, sc_l, sc_r):
        _p.no_conform = True
    entries.append(assemble_garment(gid_b, 'Gilded Skywatch Celestial Planisphere & Star-Atlas Scroll Cylinders', 'back', 'jimjam',
                                    [pad, plani, sc_l, sc_r]))

    # ===========================================================================================================
    # 3. `skywatch_heliographer` — Royal Skywatch Solstice & Beacon Astrologer (Glare-Visor & Heliograph Mirror)
    # ===========================================================================================================
    gid_h = f'jjm_{sex}_heliograph_diadem'
    hg_cap = _open_brow_kulah(f'{gid_h}_topi',
                              P('jjm_ash', 0.03, [B('bottom', 0.0, 0.05, 'solid', 'jjm_ruby')],
                                [PN(0.0, 1.0, 'jjm_three_wheels', 'jjm_skarn_brass', 'jjm_ash', 0.16)], fabric='cloth.brocade.damask'),
                              f_brow=0.59, f_low=0.12, high=1.15, ease=0.018)
    c_eye_v = a + (b - a) * 0.39
    d_vis = (first_hit(c_eye_v, fwd) or 0.105) + 0.012
    vis_pts = [
        a + (b - a) * 0.42 - left * 0.072 + fwd * 0.045,
        c_eye_v - left * 0.042 + fwd * d_vis,
        c_eye_v + fwd * (d_vis + 0.005),
        c_eye_v + left * 0.042 + fwd * d_vis,
        a + (b - a) * 0.42 + left * 0.072 + fwd * 0.045,
    ]
    glare_bar = tube(f'{gid_h}_glare_visor', vis_pts, 0.013,
                     P('jjm_mica_smoke', 0.01, [B('top', 0.0, 0.18, 'solid', 'jjm_skarn_brass')], fabric='metal.bronze'),
                     n=10, rigid_joint='Head')
    entries.append(assemble_garment(gid_h, 'Skywatch Horizon-Astrologer Topi & Smoked-Mica Solar Glare Visor', 'head', 'jimjam',
                                    [hg_cap, glare_bar], covers_hair=True))

    gid_t = f'jjm_{sex}_heliograph_choga'
    hg_choga_p = P('jjm_ash', 0.03, [
        B('bottom', 0.0, 0.09, 'jjm_three_wheels', 'jjm_skarn_brass', 'jjm_ruby', 0.12),
    ], [PN(0.0, 1.0, 'diamond_quilt', 'jjm_ruby', 'jjm_ash', 0.18)], fabric='cloth.quilted.diamond')
    hg_coat = torso_tube(f'{gid_t}_choga', core.TOP, core.KNEE + 0.02, 0.025, hg_choga_p, n=42, rows=20, hang_from=core.WAIST, flare=0.060)
    hg_waistcoat = tabard(f'{gid_t}_saffron_vest', core.WAIST - 0.02, core.TOP - 0.01,
                          P('jjm_crown', 0.03, [B('bottom', 0.0, 0.06, 'solid', 'jjm_skarn_brass')],
                            [PN(0.0, 1.0, 'jjm_sun_wheel_liturgy', 'jjm_skarn_brass', 'jjm_crown', 0.20)], fabric='cloth.silk'),
                          width=0.19, front=True, back=False, ease=0.033)
    hg_belt = _proud_belt(f'{gid_t}_kamarband', core.WAIST - 0.022, core.WAIST + 0.028,
                          P('jjm_ruby', 0.03, [B('top', 0.0, 0.16, 'solid', 'jjm_skarn_brass')], fabric='cloth.silk'),
                          [hg_coat, hg_waistcoat])
    hg_ret = rosette(f'{gid_t}_sun_reticule', chest_front(core.CHEST + 0.02, 0.044), np.array([0.0, -1.0, 0.0]), left,
                     0.046, brass_p, n=16, thick=0.014, rigid_joint='Spine2')
    entries.append(assemble_garment(gid_t, 'Royal Skywatch Ash-and-Ruby Quilted Choga, Saffron Vest & Qiviut Shoulders', 'torso', 'jimjam',
                                    [hg_coat, hg_waistcoat, hg_belt, hg_ret, sleeves(gid_t, 'wrist', 0.017, hg_choga_p, ease_end=0.010, rows=10),
                                     pauldron(f'{gid_t}_qL', L, qiviut_p), pauldron(f'{gid_t}_qR', R, qiviut_p)]))

    gid_b = f'jjm_{sex}_heliograph_mirror'
    pad, anc = _dorsal_pad(gid_b, brass_p, clearance=0.042)
    h_mir = rosette(f'{gid_b}_shutter_mirror', anc + up * 0.05 + BACK_DIR * 0.024, BACK_DIR, left, 0.135,
                    brass_p, n=20, thick=0.020, rigid_joint='Spine2')
    stave = horn(f'{gid_b}_tripod_staves', [anc + left * 0.10 - up * 0.16 + BACK_DIR * 0.018, anc + left * 0.10 + up * 0.18 + BACK_DIR * 0.018],
                 0.020, 0.016, P('leather', 0.05), n=8, rows=5, rigid_joint='Spine2')
    for _p in (h_mir, stave):
        _p.no_conform = True
    entries.append(assemble_garment(gid_b, 'Skywatch Polished Brass Signal-Heliograph Mirror & Tripod Staves', 'back', 'jimjam',
                                    [pad, h_mir, stave]))

    # ===========================================================================================================
    # 4. `astronomer_priest` — Jamṭōkku Astronomer-Priest of the Solstice & Three Wheels
    # ===========================================================================================================
    gid_h = f'jjm_{sex}_priest_mukut'
    pr_mk_p = P('jjm_veil', 0.02, [
        B('bottom', 0.0, 0.10, 'solid', 'jjm_skarn_brass'),
        B('top', 0.0, 0.12, 'solid', 'jjm_skarn_brass'),
    ], [PN(0.0, 1.0, 'jjm_jali_tracery', 'jjm_skarn_brass', 'jjm_veil', 0.16)], fabric='ceramic.mask.porcelain')
    pr_mukut = _mukut_kulah(f'{gid_h}_mukut', pr_mk_p, extra_h=0.21, taper=0.56, ease=0.019)
    p_halo = _host_anchor(pr_mukut, a + (b - a) * 0.95 - fwd * 0.02)
    sun_disc = rosette(f'{gid_h}_sun_halo', p_halo - fwd * 0.010 + up * 0.04, fwd, left, 0.092,
                       brass_p, n=20, thick=0.012, rigid_joint='Head')
    p_til = _host_anchor(pr_mukut, a + (b - a) * 0.64 + fwd * 0.10)
    tilaka = rosette(f'{gid_h}_tilaka_gem', p_til + fwd * 0.005, fwd, left, 0.020, emerald_p, n=12, thick=0.012, rigid_joint='Head')
    entries.append(assemble_garment(gid_h, 'Solstice Sanctuary Carved Alabaster & Gold Sun-Wheel Mukut', 'head', 'jimjam',
                                    [pr_mukut, sun_disc, tilaka], covers_hair=True))

    gid_t = f'jjm_{sex}_priest_vestment'
    pr_v_p = P('jjm_crown', 0.03, [
        B('bottom', 0.0, 0.06, 'solid', 'jjm_rust'),
    ], [PN(0.0, 1.0, 'jjm_sun_wheel_liturgy', 'jjm_veil', 'jjm_crown', 0.20)], fabric='cloth.silk')
    pr_bod = torso_tube(f'{gid_t}_tunic', core.TOP, core.WAIST - 0.068, 0.019, pr_v_p, n=42, rows=13)
    pr_slv = sleeves(gid_t, 'elbow', 0.017, pr_v_p)
    pr_pect = collar_disc(f'{gid_t}_alabaster_pectoral', 0.106,
                          P('jjm_veil', 0.02, [B('bottom', 0.0, 0.05, 'solid', 'jjm_skarn_brass')],
                            [PN(0.0, 1.0, 'jjm_jali_tracery', 'jjm_skarn_brass', 'jjm_veil', 0.16)], fabric='ceramic.mask.porcelain'),
                          drop=0.078, scallop=0.05, ease=0.023)
    pr_sash = _proud_crossed_sash(f'{gid_t}_sacred_cord',
                                  P('jjm_veil', 0.02, [], [PN(0.0, 1.0, 'jjm_five_wanderers', 'jjm_skarn_brass', 'jjm_veil', 0.18)], fabric='cloth.silk'),
                                  [pr_bod, pr_pect] + pr_slv, width=0.076)
    pr_belt = _proud_belt(f'{gid_t}_kamarband', core.WAIST - 0.052, core.WAIST + 0.026, brass_p, [pr_bod, pr_sash])
    entries.append(assemble_garment(gid_t, 'Astronomer-Priest Saffron Sun-Wheel Vestment & Alabaster Pectoral', 'torso', 'jimjam',
                                    [pr_bod, pr_pect, pr_slv, pr_sash, pr_belt]))

    gid_b = f'jjm_{sex}_priest_mantle'
    pr_cape = _court_mantle(f'{gid_b}_uttariya_cape', core.CROTCH + 0.05,
                            P('jjm_veil', 0.02, [B('bottom', 0.0, 0.08, 'jjm_sun_wheel_liturgy', 'jjm_skarn_brass', 'jjm_rust', 0.12)],
                              [PN(0.0, 1.0, 'jjm_three_wheels', 'jjm_skarn_brass', 'jjm_veil', 0.18)], fabric='cloth.silk'),
                            flare=0.12)
    entries.append(assemble_garment(gid_b, 'Solstice Sanctuary Vellhai-White & Three-Wheel Gold Liturgical Mantle', 'back', 'jimjam', [pr_cape]))

    # ===========================================================================================================
    # 5. `visiting_monk_scholar` — Visiting Order of Historians Long-Count Scholar (`HM-13` Envoy)
    # ===========================================================================================================
    gid_h = f'jjm_{sex}_monk_pandita'
    pan_p = P('orderblue', 0.04, [
        B('bottom', 0.0, 0.16, 'solid', 'osaffron'),
        B('top', 0.0, 0.10, 'solid', 'omaroon'),
    ], fabric=WOOL)
    pan_cap = _open_brow_kulah(f'{gid_h}_pandita', pan_p, f_brow=0.61, f_low=0.16, high=1.18, ease=0.018)
    p_mbadge = _host_anchor(pan_cap, a + (b - a) * 0.67 + fwd * 0.10)
    m_badge = rosette(f'{gid_h}_hourglass_badge', p_mbadge + fwd * 0.004, fwd, left, 0.019, brass_p, n=12, thick=0.010, rigid_joint='Head')
    parts_mk_h = [pan_cap, m_badge]
    lens_p = P('godteal', 0.01, [B('top', 0.0, 0.12, 'solid', 'jjm_skarn_brass')], fabric='ceramic.mask.porcelain')
    c_ey = a + (b - a) * 0.37
    h_nb = first_hit(c_ey, fwd) or 0.110
    inners = {}
    for sd in (-1, 1):
        pr_e = c_ey + left * (sd * 0.032)
        h_sk = first_hit(pr_e, fwd) or (h_nb - 0.016)
        dl = max(h_sk + 0.009, h_nb - 0.004)
        lp = pr_e + fwd * dl
        inners[sd] = lp - left * (sd * 0.015)
        parts_mk_h.append(blob(f'{gid_h}_spec_{sd}', lp, (0.032, 0.009, 0.030), lens_p, n=14, rows=5, out=fwd, rigid_joint='Head'))
        p_out = lp + left * (sd * 0.016)
        c_ear = a + (b - a) * 0.34
        h_tp = first_hit(c_ear + fwd * 0.02, left * sd) or 0.078
        ear_pt = c_ear + left * (sd * (h_tp + 0.003)) - fwd * 0.005
        parts_mk_h.append(horn(f'{gid_h}_temple_{sd}', [p_out, 0.5 * (p_out + ear_pt) + left * (sd * 0.004), ear_pt],
                               0.0032, 0.0028, brass_p, n=6, rows=5, rigid_joint='Head'))
    parts_mk_h.append(horn(f'{gid_h}_bridge', [inners[-1], c_ey + up * 0.003 + fwd * (h_nb + 0.003), inners[1]],
                           0.0035, 0.0035, brass_p, n=6, rows=5, rigid_joint='Head'))
    entries.append(assemble_garment(gid_h, 'Order of Historians Pandita Cap & Brass Scholar Spectacles', 'head', 'jimjam',
                                    parts_mk_h, covers_hair=True, covers_face=False))

    gid_t = f'jjm_{sex}_monk_kesa'
    kesa_p = P('omaroon', 0.04, [
        B('bottom', 0.0, 0.08, 'solid', 'osaffron'),
        B('top', 0.0, 0.05, 'solid', 'orderblue'),
    ], [PN(0.0, 1.0, 'jjm_monk_kesa_pleats', 'osaffron', 'omaroon', 0.22)], fabric=WOOL)
    mk_robe = torso_tube(f'{gid_t}_chuba', core.TOP, core.KNEE + 0.02, 0.025, kesa_p, n=42, rows=20, hang_from=core.WAIST, flare=0.058)
    mk_col = stand_collar(f'{gid_t}_collar', P('orderblue', 0.04, [B('top', 0.0, 0.18, 'solid', 'osaffron')], fabric=COTTON), high=0.055)
    mk_slv = sleeves(gid_t, 'wrist', 0.017, P('osaffron', 0.04, fabric=COTTON), ease_end=0.010, rows=10)
    mk_stole = _proud_crossed_sash(f'{gid_t}_guest_stole',
                                   P('osaffron', 0.03, [], [PN(0.0, 1.0, 'jjm_five_wanderers', 'jjm_skarn_brass', 'osaffron', 0.20)], fabric='cloth.silk'),
                                   [mk_robe] + mk_slv, width=0.082)
    mk_belt = _proud_belt(f'{gid_t}_chronobelt', core.WAIST - 0.038, core.WAIST + 0.022, P('leather', 0.05), [mk_robe, mk_stole])
    mk_pouch = rosette(f'{gid_t}_chronometer', chest_front(core.WAIST - 0.008, 0.048, x=0.065), np.array([0.35, -0.94, 0.0]), left,
                       0.030, brass_p, n=14, thick=0.016, rigid_joint='Spine1')
    entries.append(assemble_garment(gid_t, 'Visiting History Monk Maroon-Saffron Kesa, Five-Wanderer Guest Stole & Chronometer Belt',
                                    'torso', 'jimjam', [mk_robe, mk_col, mk_slv, mk_stole, mk_belt, mk_pouch]))

    gid_b = f'jjm_{sex}_monk_bookpack'
    pad, anc = _dorsal_pad(gid_b, P('bamboo', 0.04, fabric='straw.reed.plaited'), pad_size=(0.19, 0.045, 0.25), clearance=0.044)
    codex1 = blob(f'{gid_b}_codex_low', anc - up * 0.05 + BACK_DIR * 0.030, (0.21, 0.055, 0.11),
                  P('orderblue', 0.04, [B('top', 0.0, 0.10, 'solid', 'jjm_skarn_brass')], fabric='leather.polished'),
                  n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    codex2 = blob(f'{gid_b}_pothi_top', anc + up * 0.06 + BACK_DIR * 0.028, (0.20, 0.050, 0.10),
                  P('osaffron', 0.03, [B('top', 0.0, 0.12, 'solid', 'omaroon')], fabric=COTTON),
                  n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    scroll_top = horn(f'{gid_b}_star_scroll',
                      [anc - left * 0.11 + up * 0.14 + BACK_DIR * 0.024, anc + left * 0.11 + up * 0.14 + BACK_DIR * 0.024],
                      0.024, 0.024, brass_p, n=10, rows=5, rigid_joint='Spine2')
    for _p in (codex1, codex2, scroll_top):
        _p.no_conform = True
    entries.append(assemble_garment(gid_b, 'Bamboo Travelling Scholar Book-Rack with Longsong Codices & Palm-Leaf Pothis',
                                    'back', 'jimjam', [pad, codex1, codex2, scroll_top]))

    # ===========================================================================================================
    # 6. `lotus_weaver` — Sunboll Muslin & Kalamkari Bazaar Weaver / Draper (Civilian 1)
    # ===========================================================================================================
    gid_h = f'jjm_{sex}_weaver_headwrap'
    if sex == 'm':
        wv_h = _low_nape_turban(f'{gid_h}_pagri',
                                P('indigo', 0.03, [B('bottom', 0.0, 0.06, 'solid', 'jjm_lotus_pink')],
                                  [PN(0.0, 1.0, 'jjm_kalamkari_lotus', 'jjm_veil', 'indigo', 0.18)], fabric='cloth.cotton.muslin'),
                                bulge=0.034, high=1.12, ease=0.018)
        entries.append(assemble_garment(gid_h, 'Kalamkari Block-Printed Indigo Dyer Pagri', 'head', 'jimjam', [wv_h], covers_hair=True))
    else:
        wv_fil = head_rings(f'{gid_h}_fillet', 0.60, 0.72, 0.005,
                            P('jjm_lotus_pink', 0.03, [B('bottom', 0.0, 0.15, 'solid', 'jjm_crown')], fabric='cloth.silk'), n=36, rows=5)
        entries.append(assemble_garment(gid_h, 'Lotus-Pink & Saffron Silk Weaver Braid-Fillet', 'head', 'jimjam', [wv_fil], covers_hair=False))

    gid_t = f'jjm_{sex}_weaver_kurta'
    wv_p = P('jjm_veil', 0.03, [
        B('bottom', 0.0, 0.06, 'solid', 'indigo'),
    ], [PN(0.0, 1.0, 'jjm_kalamkari_lotus', 'indigo', 'jjm_veil', 0.18)], fabric='cloth.cotton.muslin')
    wv_bod = torso_tube(f'{gid_t}_kurti', core.TOP, core.WAIST - 0.068, 0.019, wv_p, n=42, rows=13)
    wv_slv = sleeves(gid_t, 'elbow', 0.017, wv_p)
    wv_dup = _proud_crossed_sash(f'{gid_t}_dupatta',
                                 P('jjm_lotus_pink', 0.03, [B('bottom', 0.0, 0.08, 'solid', 'jjm_crown')], fabric='cloth.cotton.muslin'),
                                 [wv_bod] + wv_slv, width=0.082)
    wv_belt = _proud_belt(f'{gid_t}_waist', core.WAIST - 0.052, core.WAIST + 0.026, P('indigo', 0.04, fabric=COTTON), [wv_bod, wv_dup])
    entries.append(assemble_garment(gid_t, 'Block-Printed Kalamkari Sunboll-Muslin Kurta & Lotus-Pink Dupatta', 'torso', 'jimjam',
                                    [wv_bod, wv_slv, wv_dup, wv_belt]))

    gid_b = f'jjm_{sex}_weaver_bolts'
    pad, anc = _dorsal_pad(gid_b, P('bamboo', 0.04), clearance=0.044)
    bolts = [pad]
    for bi, (dz_b, col_b) in enumerate(((-0.06, 'indigo'), (0.02, 'jjm_crown'), (0.10, 'jjm_lotus_pink'))):
        hb = horn(
            f'{gid_b}_bolt_{bi}',
            [anc - left * 0.13 + up * dz_b + BACK_DIR * 0.022, anc + left * 0.13 + up * dz_b + BACK_DIR * 0.022],
            0.032, 0.032, P(col_b, 0.03, [B('top', 0.0, 0.10, 'solid', 'jjm_veil')], fabric='cloth.cotton.muslin'),
            n=12, rows=5, rigid_joint='Spine2'
        )
        hb.no_conform = True
        bolts.append(hb)
    entries.append(assemble_garment(gid_b, 'Draper Rack of Rolled Indigo, Saffron & Lotus-Pink Sunboll Muslin Bolts', 'back', 'jimjam', bolts))

    # ===========================================================================================================
    # 7. `spice_merchant` — Tāmarai-āṟu Spice, Tea & Arrack Guild Factor (Civilian 2)
    # ===========================================================================================================
    gid_h = f'jjm_{sex}_merchant_pagri'
    mr_t = _low_nape_turban(f'{gid_h}_pagri',
                            P('jjm_crown', 0.03, [B('bottom', 0.0, 0.07, 'solid', 'jjm_emerald')],
                              [PN(0.0, 1.0, 'star_stole', 'jjm_emerald', 'jjm_crown', 0.16)], fabric='cloth.silk'),
                            bulge=0.038, high=1.13, ease=0.018)
    p_mc = _host_anchor(mr_t, a + (b - a) * 0.76 + left * 0.025 + fwd * 0.105)
    mr_pin = rosette(f'{gid_h}_guild_coin', p_mc + fwd * 0.004, fwd, left, 0.018, alab_p, n=12, thick=0.010, rigid_joint='Head')
    entries.append(assemble_garment(gid_h, 'Saffron & Barada-Emerald Silk Guild Factor Pagri', 'head', 'jimjam', [mr_t, mr_pin], covers_hair=True))

    gid_t = f'jjm_{sex}_merchant_sadri'
    mr_shirt_p = P('jjm_veil', 0.03, [
        B('bottom', 0.0, 0.14, 'brocade_skirt', 'jjm_skarn_brass', 'jjm_rust', 0.12),
    ], [PN(0.0, 1.0, 'star_stole', 'jjm_crown', 'jjm_veil', 0.16)], fabric='cloth.cotton.muslin')
    mr_sadri_p = P('jjm_emerald', 0.03, [
        B('top', 0.0, 0.05, 'solid', 'jjm_veil'),
        B('top', 0.05, 0.09, 'solid', 'jjm_skarn_brass'),
        B('bottom', 0.0, 0.06, 'solid', 'jjm_skarn_brass'),
    ], [PN(0.09, 0.94, 'jjm_three_wheels', 'jjm_skarn_brass', 'jjm_emerald', 0.18)], fabric='cloth.brocade.damask')
    mr_vest = torso_tube(f'{gid_t}_sadri_vest', core.TOP, core.WAIST - 0.028, 0.025, mr_sadri_p, n=42, rows=13)
    mr_skirt = torso_tube(f'{gid_t}_jama_skirt', core.WAIST + 0.008, core.KNEE - 0.04, 0.023, mr_shirt_p, n=42, rows=14, hang_from=core.WAIST - 0.025, flare=0.056)
    mr_patka = _proud_belt(f'{gid_t}_patka', core.WAIST - 0.044, core.WAIST + 0.024,
                           P('jjm_rust', 0.03, [B('top', 0.0, 0.15, 'solid', 'jjm_skarn_brass')], fabric='cloth.silk'),
                           [mr_vest, mr_skirt])
    mr_btns = button_row(gid_t, core.CHEST + 0.05, core.WAIST + 0.03, n_buttons=5, paint=alab_p, ease=0.030)
    entries.append(assemble_garment(gid_t, 'Emerald-Brocade Sadri Waistcoat over White Sunboll Jama & Crimson Patka', 'torso', 'jimjam',
                                    [mr_vest, mr_skirt, sleeves(gid_t, 'wrist', 0.017, mr_shirt_p, ease_end=0.010, rows=10), mr_patka] + mr_btns))

    gid_b = f'jjm_{sex}_merchant_chest'
    pad, anc = _dorsal_pad(gid_b, P('leather', 0.05), clearance=0.044)
    coffer = blob(f'{gid_b}_spice_coffer', anc + BACK_DIR * 0.026, (0.21, 0.055, 0.16),
                  P('jjm_rust', 0.03, [B('top', 0.0, 0.10, 'solid', 'jjm_skarn_brass')], fabric='leather.polished'),
                  n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    scale_bar = horn(f'{gid_b}_balance_beam',
                     [anc - left * 0.12 + up * 0.11 + BACK_DIR * 0.024, anc + left * 0.12 + up * 0.11 + BACK_DIR * 0.024],
                     0.012, 0.012, brass_p, n=8, rows=5, rigid_joint='Spine2')
    coffer.no_conform = True
    scale_bar.no_conform = True
    entries.append(assemble_garment(gid_b, 'Brass-Bound Spice & Saffron Sample Coffer with Balance Beam', 'back', 'jimjam',
                                    [pad, coffer, scale_bar]))

    # ===========================================================================================================
    # 8. `lotus_gardener` — Kuḷam Step-Tank Lotus-Tender & Monsoon Reed-Hat Orchardist (Civilian 3)
    # ===========================================================================================================
    gid_h = f'jjm_{sex}_gardener_hat'
    reed_p = P('totorareed', 0.05, [B('bottom', 0.0, 0.10, 'solid', 'jjm_frost')], fabric='straw.reed.plaited')
    gh_crown = _open_brow_kulah(f'{gid_h}_crown', reed_p, f_brow=0.60, f_low=0.16, high=1.15, ease=0.019)
    gh_brim = brim(f'{gid_h}_brim', 0.60, 0.125, reed_p, ease=0.020, rows=5, n=40, droop=0.032)
    entries.append(assemble_garment(gid_h, 'Wide Plaited Mat-Reed Monsoon Sun-Hat with Turquoise Band', 'head', 'jimjam',
                                    [gh_crown, gh_brim], covers_hair=True))

    gid_t = f'jjm_{sex}_gardener_vest'
    gv_shirt_p = P('jjm_veil', 0.04, [B('bottom', 0.0, 0.05, 'solid', 'jjm_citron_yel')], fabric='cloth.cotton.muslin')
    gv_vest_p  = P('jjm_rust', 0.04, [
        B('top', 0.0, 0.07, 'solid', 'jjm_veil'),
        B('bottom', 0.0, 0.08, 'solid', 'jjm_citron_yel'),
    ], [PN(0.07, 0.92, 'jjm_brick_ogee', 'jjm_citron_yel', 'jjm_rust', 0.16)], fabric=COTTON)
    gv_vs = torso_tube(f'{gid_t}_vest', core.TOP, core.WAIST - 0.068, 0.022, gv_vest_p, n=42, rows=14)
    gv_blt = _proud_belt(f'{gid_t}_cord', core.WAIST - 0.054, core.WAIST + 0.024,
                         P('totorareed', 0.05, fabric='straw.reed.plaited'), [gv_vs])
    entries.append(assemble_garment(gid_t, 'Kulham Lotus-Tender Terracotta Work-Vest over Rolled Sunboll Shirt', 'torso', 'jimjam',
                                    [gv_vs, sleeves(gid_t, 'elbow', 0.017, gv_shirt_p), gv_blt]))

    gid_b = f'jjm_{sex}_gardener_basket'
    pad, anc = _dorsal_pad(gid_b, P('bamboo', 0.05), clearance=0.044)
    creel = horn(f'{gid_b}_creel', [anc - up * 0.12 + BACK_DIR * 0.020, anc + up * 0.11 + BACK_DIR * 0.038],
                 0.064, 0.098, P('bamboo', 0.05, [B('top', 0.0, 0.08, 'solid', 'jjm_frost')], fabric='straw.reed.plaited'),
                 n=16, rows=8, rigid_joint='Spine2')
    lotus1 = blob(f'{gid_b}_lotus_pod', anc - left * 0.03 + up * 0.13 + BACK_DIR * 0.038, (0.045, 0.042, 0.042),
                  P('jjm_lotus_pink', 0.03, fabric='ceramic.mask.porcelain'), n=10, rows=5, out=up, rigid_joint='Spine2')
    citron1 = blob(f'{gid_b}_citron', anc + left * 0.04 + up * 0.12 + BACK_DIR * 0.036, (0.040, 0.038, 0.040),
                   P('jjm_citron_yel', 0.03, fabric='ceramic.mask.porcelain'), n=10, rows=5, out=up, rigid_joint='Spine2')
    for _p in (creel, lotus1, citron1):
        _p.no_conform = True
    entries.append(assemble_garment(gid_b, 'Woven Bamboo Harvest Creel with Lotus Pods & Citron Fruit', 'back', 'jimjam',
                                    [pad, creel, lotus1, citron1]))

    # ===========================================================================================================
    # 9. `cempu_townsfolk` — Cempu-Malai & Skywatch Upland Copper-Town Civilian (Civilian 4)
    # ===========================================================================================================
    gid_h = f'jjm_{sex}_upland_topi'
    ut_p = P('jjm_ash', 0.04, [
        B('bottom', 0.0, 0.42, 'jjm_kullu_border', 'jjm_falu_red', 'jjm_ash', 0.12),
    ], fabric=WOOL)
    ut_cap = _open_brow_kulah(f'{gid_h}_kullu_topi', ut_p, f_brow=0.60, f_low=0.15, high=1.15, ease=0.019)
    entries.append(assemble_garment(gid_h, 'Cempu-Malai Highland Wool Pillbox Kullu-Topi', 'head', 'jimjam',
                                    [ut_cap], covers_hair=True))

    gid_t = f'jjm_{sex}_upland_pheran'
    up_ph_p = P('jjm_falu_red', 0.05, [
        B('bottom', 0.0, 0.10, 'jjm_kullu_border', 'jjm_crown', 'jjm_falu_red', 0.14),
        B('top', 0.0, 0.06, 'jjm_kullu_border', 'jjm_frost', 'jjm_falu_red', 0.12),
    ], fabric=WOOL)
    up_ph = torso_tube(f'{gid_t}_pheran', core.TOP, core.KNEE - 0.03, 0.025, up_ph_p, n=42, rows=19, hang_from=core.WAIST, flare=0.058)
    up_slv = sleeves(gid_t, 'wrist', 0.017, up_ph_p, ease_end=0.010, rows=10)
    up_shawl = _proud_crossed_sash(f'{gid_t}_wool_shawl',
                                   P('jjm_veil', 0.05, [B('bottom', 0.0, 0.12, 'solid', 'jjm_frost')],
                                     [PN(0.0, 1.0, 'jjm_kullu_border', 'jjm_falu_red', 'jjm_veil', 0.16)], fabric=WOOL),
                                   [up_ph] + up_slv, width=0.092)
    cop_p = P('jjm_copper_warm', 0.03, fabric='metal.bronze')
    brooch = rosette(f'{gid_t}_copper_brooch', chest_front(core.CHEST + 0.04, 0.042, x=-0.04), np.array([0.0, -1.0, 0.0]), left,
                     0.028, cop_p, n=14, thick=0.012, rigid_joint='Spine2')
    entries.append(assemble_garment(gid_t, 'Cempu-Malai Falu-Red Woollen Pheran, Kullu Shawl & Copper Brooch', 'torso', 'jimjam',
                                    [up_ph, up_slv, up_shawl, brooch]))

    gid_b = f'jjm_{sex}_upland_samovar'
    pad, anc = _dorsal_pad(gid_b, P('leather', 0.05), clearance=0.044)
    samovar = horn(f'{gid_b}_copper_kettle',
                   [anc - up * 0.10 + BACK_DIR * 0.022, anc + up * 0.12 + BACK_DIR * 0.024],
                   0.046, 0.058, P('jjm_copper_warm', 0.02, [B('top', 0.0, 0.12, 'solid', 'jjm_skarn_brass')], fabric='metal.bronze'),
                   n=16, rows=7, rigid_joint='Spine2')
    herb = horn(f'{gid_b}_ivanchai_bundle',
                [anc + left * 0.09 - up * 0.08 + BACK_DIR * 0.020, anc + left * 0.09 + up * 0.13 + BACK_DIR * 0.020],
                0.026, 0.034, P('jjm_frost', 0.05, [B('top', 0.0, 0.25, 'solid', 'jjm_lotus_pink')], fabric='straw.reed.plaited'),
                n=10, rows=5, rigid_joint='Spine2')
    samovar.no_conform = True
    herb.no_conform = True
    entries.append(assemble_garment(gid_b, 'Hammered Cempu-Malai Copper Tea-Samovar & Ivanchai Herb Bundle', 'back', 'jimjam',
                                    [pad, samovar, herb]))

    return entries


NEW_TIER_LABELS = {
    'skywatch_royal_eye':    "Royal Skywatch Astrologer of the Raja's Eye (Dual Refractor Loupes & Qiviut Star-Postin)",
    'skywatch_ephemerist':   'Royal Skywatch Star-Chart Ephemerist (Fluted Kulah-Taj & Celestial Planisphere)',
    'skywatch_heliographer': 'Royal Skywatch Solstice & Beacon Heliographer (Smoked-Mica Glare Visor & Sun Mirror)',
    'astronomer_priest':     'Jamtōkku Astronomer-Priest of the Solstice & Three Wheels (Alabaster Sunburst Mukut)',
    'visiting_monk_scholar': 'Visiting History Monk Long-Count Scholar (HM-13 Pandita Cap, Kesa & Five-Wanderer Guest Stole)',
    'lotus_weaver':          'Sunboll Muslin & Kalamkari Lotus Bazaar Weaver / Draper',
    'spice_merchant':        'Thāmarai-ārru Emerald-Sadri Spice, Tea & Arrack Guild Factor',
    'lotus_gardener':        'Kulham Step-Tank Lotus-Tender & Monsoon Reed-Hat Orchardist',
    'cempu_townsfolk':       'Cempu-Malai & Skywatch Upland Wool-Pheran & Kullu-Topi Townsfolk',
}


def wave_outfits_for_sex(sex):
    return {
        'skywatch_royal_eye': {
            'head':   f'jjm_{sex}_royal_eye_pagri',
            'torso':  f'jjm_{sex}_royal_eye_postin',
            'gloves': f'jjm_{sex}_qiviut_mitts',
            'legs':   f'jjm_{sex}_twilight_churidar',
            'feet':   f'jjm_{sex}_qiviut_boots',
            'back':   f'jjm_{sex}_royal_eye_telescope',
        },
        'skywatch_ephemerist': {
            'head':   f'jjm_{sex}_ephemerist_taj',
            'torso':  f'jjm_{sex}_ephemerist_angarkha',
            'gloves': f'jjm_{sex}_skywatch_bazuband',
            'legs':   f'jjm_{sex}_royal_churidar',
            'feet':   f'jjm_{sex}_qiviut_boots',
            'back':   f'jjm_{sex}_ephemerist_planisphere',
        },
        'skywatch_heliographer': {
            'head':   f'jjm_{sex}_heliograph_diadem',
            'torso':  f'jjm_{sex}_heliograph_choga',
            'gloves': f'jjm_{sex}_qiviut_mitts',
            'legs':   f'jjm_{sex}_twilight_churidar',
            'feet':   f'jjm_{sex}_work_jutti',
            'back':   f'jjm_{sex}_heliograph_mirror',
        },
        'astronomer_priest': {
            'head':   f'jjm_{sex}_priest_mukut',
            'torso':  f'jjm_{sex}_priest_vestment',
            'gloves': f'jjm_{sex}_sibyl_bangles',
            'legs':   f'jjm_{sex}_priest_dhoti',
            'feet':   f'jjm_{sex}_sibyl_paduka',
            'back':   f'jjm_{sex}_priest_mantle',
        },
        'visiting_monk_scholar': {
            'head':   f'jjm_{sex}_monk_pandita',
            'torso':  f'jjm_{sex}_monk_kesa',
            'gloves': f'jjm_{sex}_monk_bracers',
            'legs':   f'jjm_{sex}_monk_trousers',
            'feet':   f'jjm_{sex}_monk_puttees',
            'back':   f'jjm_{sex}_monk_bookpack',
        },
        'lotus_weaver': {
            'head':   f'jjm_{sex}_weaver_headwrap',
            'torso':  f'jjm_{sex}_weaver_kurta',
            'gloves': f'jjm_{sex}_bazaar_lac_bangles',
            'legs':   f'jjm_{sex}_kalamkari_skirt',
            'feet':   f'jjm_{sex}_lagoon_sandals',
            'back':   f'jjm_{sex}_weaver_bolts',
        },
        'spice_merchant': {
            'head':   f'jjm_{sex}_merchant_pagri',
            'torso':  f'jjm_{sex}_merchant_sadri',
            'gloves': f'jjm_{sex}_scribe_cuffs',
            'legs':   f'jjm_{sex}_veil_churidar',
            'feet':   f'jjm_{sex}_court_mojri',
            'back':   f'jjm_{sex}_merchant_chest',
        },
        'lotus_gardener': {
            'head':   f'jjm_{sex}_gardener_hat',
            'torso':  f'jjm_{sex}_gardener_vest',
            'gloves': f'jjm_{sex}_bazaar_lac_bangles',
            'legs':   f'jjm_{sex}_lotus_lungi',
            'feet':   f'jjm_{sex}_lagoon_sandals',
            'back':   f'jjm_{sex}_gardener_basket',
        },
        'cempu_townsfolk': {
            'head':   f'jjm_{sex}_upland_topi',
            'torso':  f'jjm_{sex}_upland_pheran',
            'gloves': f'jjm_{sex}_scribe_cuffs',
            'legs':   f'jjm_{sex}_upland_shalwar',
            'feet':   f'jjm_{sex}_work_jutti',
            'back':   f'jjm_{sex}_upland_samovar',
        },
    }


def build_wave_kit():
    entries = []
    with _jjm_wave_ctx():
        for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
            set_body(body_id)
            b_ents = _build_wave_shared(sex) + _build_wave_tiers(sex)
            for e in b_ents:
                e['_body'] = body_id
            entries.extend(b_ents)
    return entries


build_jimjam_skywatch_wave_kit = build_wave_kit


def main():
    t0 = time.perf_counter()
    entries = build_wave_kit()
    items_by_body = {
        'mpfb_male':   [{k: v for k, v in e.items() if k != '_body'} for e in entries if e.get('_body') == 'mpfb_male'],
        'mpfb_female': [{k: v for k, v in e.items() if k != '_body'} for e in entries if e.get('_body') == 'mpfb_female'],
    }
    manifest = {
        'culture': 'jimjam',
        'items': items_by_body,
        'tier_labels': NEW_TIER_LABELS,
        'outfits': {
            'male':   wave_outfits_for_sex('m'),
            'female': wave_outfits_for_sex('f'),
        },
    }
    mp = CULTURES_DIR / 'jimjam_skywatch_wave_manifest.json'
    mp.write_bytes((json.dumps(manifest, indent=2) + '\n').encode('utf-8'))
    print(
        f'Compiled {len(entries)} Jimjam/Skywatch/Monk pieces '
        f'({len(items_by_body["mpfb_male"])} M + {len(items_by_body["mpfb_female"])} F) '
        f'across 9 new outfits in {time.perf_counter() - t0:.1f}s -> {mp.name}'
    )


if __name__ == '__main__':
    main()
