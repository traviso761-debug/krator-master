"""The Tabisti (`tabisti` / *Ibisen* & Reed-Lake — Maghrebi Amazigh + Andean) — Part 2 (Tiers 9–15).

Implements Categories III–VI (Dense-Air Cavalry, Crystal-Fire Altar Clergy, Governors & Nobles, and
100% Procedural Flagship PC Heroes) across both `mpfb_male` (`m`) and `mpfb_female` (`f`):
  9.  `lizard_lancer`   — Dense-Air Riding-Lizard & Marsh-Emu Outrider (`6 x 2 = 12` pieces)
  10. `altar_priest`    — Priest of the Crystal-Fire Altar (`ⵣ` Yaz Banner-Keeper) (`6 x 2 = 12` pieces)
  11. `salt_oracle`     — Tifinagh Salt-Mark Diviner & Swamp-Copal Mystic (`6 x 2 = 12` pieces)
  12. `verge_mayor`     — Lower Verge Magistracy & Treaty-Port Syndic (`6 x 2 = 12` pieces)
  13. `headman`         — Kasbah-Pukara Headman of Tabist & Liikofi (`6 x 2 = 12` pieces)
  14. `pc_azure_emir`   — Indigo Tagelmust & Tocapu-Mirror Envoy (PC Hero, 100% procedural) (`6 x 2 = 12` pieces)
  15. `pc_scarp_warden` — Atlas-Burnous & Uncu Cliff-Champion (PC Hero, 100% procedural) (`6 x 2 = 12` pieces)
"""
import math
import numpy as np

from .. import core
from ..core import (
    Part, L, R, FRONT, set_body, spine_at, chest_front,
)
from ..paint import P, B, PN, COTTON, WOOL
from ..types.torso import torso_tube, stand_collar
from ..types.limbs import trousers
from ..types.footwear import boots, sandal
from ..types.headgear import (
    sculpted_faceplate, hood, brim, tower_hat, crest, horn, turban,
)
from ..types.accoutrements import (
    blob, tube, rosette,
)
from .tabisti_terraces_reed import (
    BACK_DIR, _tab_assemble, _head_landmarks, _tab_occipital_dome, _tab_asym_band,
    _snap_on_part, _pre_expand_trunk_for_sleeves, _tab_sleeves, _cuff_palm_gloves,
    _tab_proud_shawl, _tab_proud_crossed_sash, _tab_proud_belt, _tab_proud_pauldron,
    _dorsal_pad, _mark_rigid_dorsal, _mark_trinket_parts,
    _tizerzai_fibula, _yaz_emblem, _eight_star_boss, _swoop_horn_pair,
    _chullo_earflaps, _koummya_hip, _chuspa_pouch,
)


def _chest_chain(gid_prefix, host_parts, z_neck, w_loop, drop_z, link_p, n_links=25):
    """Continuous 3D silver/tin chain loop snapped proud (`+5.5 mm`, `xspan <= 0.145 m` trim) onto `host_parts`."""
    w_eff = min(float(w_loop), 0.066)
    parts = []
    curve_pts = []
    for k in range(23):
        u = k / 22.0
        ang = (u - 0.5) * 0.90 * math.pi
        bx = math.sin(ang) * w_eff
        bz = z_neck - math.cos(ang) * drop_z
        curve_pts.append(_snap_on_part(host_parts, chest_front(bz, 0.028, x=bx), FRONT, offset=0.0055))
    parts.append(horn(f'{gid_prefix}_cord', curve_pts, 0.0044, 0.0044, link_p,
                      n=8, rows=23, rigid_joint='Spine2', role='trinket'))
    for k in range(n_links):
        u = k / float(n_links - 1)
        ang = (u - 0.5) * 0.90 * math.pi
        bx = math.sin(ang) * w_eff
        bz = z_neck - math.cos(ang) * drop_z
        b_pos = _snap_on_part(host_parts, chest_front(bz, 0.028, x=bx), FRONT, offset=0.0058)
        sx = 0.013 if (k % 2 == 0) else 0.010
        sz = 0.010 if (k % 2 == 0) else 0.013
        parts.append(blob(f'{gid_prefix}_link_{k}', b_pos, (sx, 0.008, sz), link_p,
                          n=8, rows=4, out=FRONT, rigid_joint='Spine2', role='trinket'))
    return _mark_trinket_parts(parts)


def _dorsal_banner_panel(name, back_b, width, z_bot_off, z_top_off, y_off, paint):
    """Taut flat woven standard/banner panel (`Part`, `rigid_joint='Spine2'`) suspended between dorsal poles."""
    rows, cols = 9, 9
    zs = np.linspace(float(back_b[2]) + z_top_off, float(back_b[2]) + z_bot_off, rows)
    xs = np.linspace(-0.5 * width, 0.5 * width, cols)
    Q = np.zeros((rows, cols, 3), dtype=np.float64)
    for i, zv in enumerate(zs):
        v = i / float(rows - 1)
        for j, xv in enumerate(xs):
            sway = 0.006 * math.sin(v * math.pi)
            Q[i, j] = [float(back_b[0]) + xv, float(back_b[1]) + y_off + sway, zv]
    return Part(name, Q, False, ['body'] * rows, paint, rigid_joint='Spine2')


# ===========================================================================================================
# TIER 9: `lizard_lancer` — Dense-Air Riding-Lizard & Marsh-Emu Outrider (`6 x 2 = 12` pieces)
# ===========================================================================================================
def _build_lizard_lancer(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
    )
    a, b, up, bk, left, f_nose, _fe, f_brow, _fc = _head_landmarks()
    entries = []
    silver_p = P('silver', 0.02, fabric='metal.iron')
    cerul_p = P('altarcerulean', 0.02, fabric='beads.glass')

    # 9.1 Head: Full indigo-and-saffron Amazigh tagelmust (`f_low = -0.08`) + litham face-veil w/ silver tizerzai star
    gid_h = f'tab_{sex}_lancer_tagelmust'
    tag_p = P('atlasindigo', 0.04, [
        B('bottom', 0.0, 0.020, 'solid', 'saffron'),
        B('top', 0.0, 0.024, 'stripes', 'saffron', 'atlasindigo', 0.022),
    ], fabric=COTTON)
    coil_p = P('saffron', 0.04, [
        B('top', 0.0, 0.010, 'solid', 'atlasindigo'),
        B('bottom', 0.0, 0.010, 'solid', 'abysslac'),
    ], [PN(0.0, 1.0, 'chevrons', 'atlasindigo', 'saffron', 0.04)], fabric=COTTON)
    veil_p = P('atlasindigo', 0.04, [
        B('top', 0.0, 0.014, 'solid', 'saffron'),
        B('bottom', 0.0, 0.018, 'awayo_stripe', 'saffron', 'abysslac', 0.035),
    ], fabric=COTTON)
    dome_h = _tab_occipital_dome(gid_h + '_crown', tag_p, f_brow=0.62, f_low=-0.08, high=1.10, ease=0.0185)
    brow_wrap = _tab_asym_band(gid_h + '_turban_coil', coil_p, f_front0=0.58, f_front1=0.86, f_back0=0.40, f_back1=0.72,
                               ease=0.023, flare=0.010, rows=7, n=38)
    parts_h = [
        dome_h,
        brow_wrap,
        sculpted_faceplate(
            gid_h + '_litham_veil', veil_p,
            f_top=f_nose + 0.025, f_bot=max(0.01, f_nose - 0.30),
            ease=0.021, span=0.48, rows=12, cols=23,
            brow_relief=0.0, nose_relief=0.018, cheek_relief=0.010, chin_relief=0.012,
        ),
    ]
    star_pt = _snap_on_part(brow_wrap, a + (b - a) * (f_brow + 0.08) - bk * 0.12, -bk, offset=0.003)
    parts_h.extend(_tizerzai_fibula(gid_h + '_tizerzai', star_pt, -bk, left, up, 0.80, silver_p, cerul_p, rigid_joint='Head'))
    entries.append(_tab_assemble(
        gid_h, 'Outrider Indigo-Saffron Tagelmust & Litham Veil', 'head', 'tabisti', parts_h,
        covers_hair=True, covers_face=True,
    ))

    # 9.2 Torso: Single-wall split-panel cavalry selham w/ embossed reptile-scale upper cuirass (`KNEE - 0.045`, `INNER_VEST_BLEED == 0 px`)
    gid_t = f'tab_{sex}_lancer_selham'
    rep_p = P('olive', 0.04, [
        B('top', 0.0, 0.020, 'solid', 'brass'),
        B('bottom', 0.0, 0.024, 'solid', 'bark'),
    ], [PN(0.0, 1.0, 'lamellar_scale', 'bark', 'olive', 0.085)], fabric='leather.polished')
    lancer_uncu_p = P('atlasindigo', 0.04, [
        B('top', 0.0, 0.44, 'lamellar_scale', 'bark', 'olive', 0.085),
        B('top', 0.44, 0.47, 'solid', 'brass'),
        B('bottom', 0.0, 0.042, 'awayo_stripe', 'saffron', 'abysslac', 0.05),
    ], [
        PN(0.45, 0.55, 'solid', 'saffron', 'atlasindigo', 1.0, down=0.46),
    ], fabric=WOOL)
    belt_l = P('bark', 0.04, [B('top', 0.0, 0.010, 'beads', 'silver', 'bark', 0.03)], fabric='leather.polished')

    trunk = torso_tube(gid_t + '_selham', TOP - 0.004, KNEE - 0.045, 0.019, lancer_uncu_p,
                       n=46, rows=20, hang_from=WAIST - 0.02, flare=0.11,
                       group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    slvs = _tab_sleeves(gid_t, 'wrist', 0.017,
                        P('atlasindigo', 0.04, [B('bottom', 0.0, 0.030, 'solid', 'saffron')], fabric=WOOL),
                        ease_end=0.0085, rows=11)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    shawl = _tab_proud_shawl(gid_t + '_scale_yoke', 0.092, rep_p, [trunk], drop=0.084)
    baldric = _tab_proud_crossed_sash(gid_t + '_baldric', rep_p, [trunk, shawl], width=0.052, clearance=0.0115)
    belt_pt = _tab_proud_belt(gid_t + '_belt', WAIST - 0.036, WAIST + 0.032, belt_l, [trunk, baldric], clearance=0.0095)
    parts_t = [
        trunk,
        stand_collar(gid_t, P('saffron', 0.04, [B('top', 0.0, 0.008, 'solid', 'olive')], fabric=WOOL), high=0.030),
        shawl,
        baldric,
        *slvs,
        belt_pt,
    ]
    for sd_p in (L, R):
        parts_t.append(_tab_proud_pauldron(f'{gid_t}_scale_sh_{sd_p[0]}', sd_p, rep_p, [trunk, shawl, *slvs], reach=0.32, ease=0.024))
    d_gd = np.array([0.82, -0.57, 0.0])
    d_gd /= np.linalg.norm(d_gd)
    p_gd = _snap_on_part(belt_pt, spine_at(WAIST - 0.012) + d_gd * 0.18, d_gd, offset=0.006)
    goad = tube(gid_t + '_lizard_goad',
                [p_gd + np.array([0.0, 0.0, 0.080]), p_gd - np.array([0.0, 0.0, 0.095])],
                0.010, P('brass', 0.02, [B('bottom', 0.0, 0.04, 'solid', 'bark')], fabric='metal.bronze'),
                n=8, rigid_joint='Hips')
    goad.no_conform = True
    goad.role = 'trinket'
    parts_t.append(goad)
    parts_t.extend(_koummya_hip(gid_t, belt_pt, WAIST, silver_p, P('brass', 0.02, fabric='metal.gold'), side_sgn=-1.0))
    entries.append(_tab_assemble(
        gid_t, 'Split-Skirted Cavalry Selham & Reptile-Scale Vest', 'torso', 'tabisti', parts_t,
    ))

    # 9.3 Gloves: Reptile-hide riding gauntlets (`+7.2 mm` cuff over tapered sleeve)
    gid_g = f'tab_{sex}_lancer_gauntlets'
    entries.append(_tab_assemble(
        gid_g, 'Embossed Reptile-Hide & Brass Cavalry Gauntlets', 'gloves', 'tabisti',
        _cuff_palm_gloves(gid_g, rep_p, P('bark', 0.05, fabric='leather.buckskin'), f0=0.55),
    ))

    # 9.4 Legs: Wide saffron/indigo serouel tapered at calf into cavalry boots
    gid_l = f'tab_{sex}_lancer_serouel'
    ser_l = P('saffron', 0.04, [
        B('bottom', 0.0, 0.065, 'solid', 'atlasindigo'),
        B('top', 0.0, 0.030, 'solid', 'atlasindigo'),
    ], [PN(0.28, 0.72, 'lamellar_scale', 'bark', 'olive', 0.14)], fabric=WOOL)
    entries.append(_tab_assemble(
        gid_l, 'Saffron-Indigo Cavalry Serouel & Reptile Knee-Grips', 'legs', 'tabisti',
        trousers(gid_l, ser_l, ease=0.020, ease_end=0.011, bag=0.024, cuff=ANKLE + 0.06),
        legged=True,
    ))

    # 9.5 Feet: Studded reptile-leather cavalry boots (`Gate 7B` snug collar)
    gid_f = f'tab_{sex}_lancer_boots'
    entries.append(_tab_assemble(
        gid_f, 'Brass-Studded Reptile-Leather Cavalry Boots', 'feet', 'tabisti',
        boots(gid_f, P('bark', 0.05, fabric='leather.polished'),
              P('olive', 0.04, [B('top', 0.0, 0.042, 'beads', 'brass', 'atlasindigo', 0.035)], fabric='leather.polished'),
              top=0.54, wraps=2, wrap_paint=P('saffron', 0.04, fabric=WOOL), ease_top=0.024),
    ))

    # 9.6 Back: Marsh-javelin quiver on `_dorsal_pad` (zero `pack_straps`)
    gid_b = f'tab_{sex}_lancer_quiver'
    quiv_p = P('olive', 0.04, [
        B('top', 0.0, 0.038, 'awayo_stripe', 'saffron', 'abysslac', 0.045),
        B('bottom', 0.0, 0.030, 'solid', 'brass'),
    ], [PN(0.0, 1.0, 'lamellar_scale', 'bark', 'olive', 0.09)], fabric='leather.polished')
    bp, dpad = _dorsal_pad(gid_b, P('bark', 0.04, fabric='leather.polished'), z_offset=-0.015, size=(0.18, 0.040, 0.24), clearance=0.054)
    q_top = bp + np.array([0.072, 0.058, 0.160])
    q_bot = bp + np.array([-0.052, 0.054, -0.165])
    raw_b = [
        dpad,
        tube(gid_b + '_quiver_body', [q_top, q_bot], 0.046, quiv_p, n=14, rigid_joint='Spine2'),
    ]
    jav_p = P('totorareed', 0.05, [B('top', 0.0, 0.06, 'solid', 'abysslac')], fabric='straw.reed.plaited')
    for idx_j, dx_j in enumerate((-0.022, 0.0, 0.022)):
        j0 = q_top + np.array([dx_j + 0.036, 0.0, 0.140])
        j1 = q_top + np.array([dx_j - 0.010, 0.0, -0.055])
        raw_b.append(horn(f'{gid_b}_javelin_{idx_j}', [j1, j0], 0.008, 0.005, jav_p, n=8, rows=6, rigid_joint='Spine2'))
    entries.append(_tab_assemble(
        gid_b, 'Reptile-Hide Marsh-Javelin Quiver', 'back', 'tabisti', _mark_rigid_dorsal(raw_b),
    ))
    return entries


# ===========================================================================================================
# TIER 10: `altar_priest` — Priest of the Crystal-Fire Altar (`ⵣ` Yaz Banner-Keeper) (`6 x 2 = 12` pieces)
# ===========================================================================================================
def _build_altar_priest(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, ANKLE = (
        core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.ANKLE
    )
    a, b, up, bk, left, _fn, _fe, f_brow, _fc = _head_landmarks()
    entries = []
    tin_p = P('tinmirror', 0.02, fabric='metal.tin.patchwork')
    gilt_p = P('gold', 0.02, fabric='metal.gold')
    cerul_p = P('altarcerulean', 0.02, fabric='glass.moonglass.leaded')

    # 10.1 Head: Tall stepped salt-white & gilded mitre-crown over occipital skullcap (`f_low = -0.08`) w/ swoop-horns & Yaz crystal
    gid_h = f'tab_{sex}_priest_mitre'
    mitre_p = P('saltlime', 0.03, [
        B('bottom', 0.0, 0.026, 'solid', 'gold'),
        B('bottom', 0.026, 0.062, 'solid', 'abysslac'),
        B('bottom', 0.062, 0.098, 'solid', 'liikofiteal'),
        B('top', 0.0, 0.032, 'solid', 'gold'),
    ], [
        PN(0.38, 0.62, 'steps', 'gold', 'saltlime', 0.07),
    ], fabric='cloth.silk')
    liner_h = _tab_occipital_dome(gid_h + '_skullcap', P('saltlime', 0.03, [B('bottom', 0.0, 0.02, 'solid', 'gold')], fabric='cloth.silk'),
                                  f_brow=0.63, f_low=-0.08, high=1.04, ease=0.0165)
    mitre_hat = tower_hat(
        gid_h + '_stepped_mitre', 0.205,
        lambda s: 1.04 - 0.16 * math.floor(s * 3.99) / 3.0 - 0.08 * s,
        mitre_p, f=0.63, ease=0.0175, rows=13, n=40,
    )
    diadem_h = _tab_asym_band(
        gid_h + '_gilt_rim',
        P('gold', 0.02, [B('top', 0.0, 0.012, 'tin_patchwork', 'tinmirror', 'gold', 0.04)], fabric='metal.gold'),
        f_front0=0.63, f_front1=0.76, f_back0=0.52, f_back1=0.68, ease=0.020,
    )
    parts_h = [liner_h, mitre_hat, diadem_h]
    parts_h.extend(_swoop_horn_pair(gid_h, mitre_hat, up, bk, left, 0.72, 0.092, 0.135,
                                    P('saltlime', 0.03, [B('top', 0.0, 0.04, 'solid', 'gold')], fabric='metal.gold'), gilt_p))
    brow_c = _snap_on_part(mitre_hat, a + (b - a) * (f_brow + 0.14) - bk * 0.12, -bk, offset=0.003)
    parts_h.append(blob(gid_h + '_crystal_cabochon', brow_c, (0.026, 0.014, 0.026),
                        cerul_p, n=10, rows=4, out=-bk, rigid_joint='Head'))
    parts_h.extend(_yaz_emblem(gid_h, brow_c - bk * 0.004, -bk, left, up, 0.028, gilt_p, rigid_joint='Head'))
    entries.append(_tab_assemble(
        gid_h, 'Stepped Alettar Salt-White Mitre & Gilded Swoop-Horns', 'head', 'tabisti', parts_h,
        covers_hair=True, covers_face=False,
    ))

    # 10.2 Torso: Floor-length salt-white pleated robe + proud yoke, belt, crystal pectoral & copal censer
    gid_t = f'tab_{sex}_priest_robe'
    robe_p = P('saltlime', 0.03, [
        B('top', 0.0, 0.022, 'solid', 'gold'),
        B('bottom', 0.0, 0.035, 'solid', 'gold'),
        B('bottom', 0.035, 0.085, 'solid', 'abysslac'),
        B('bottom', 0.085, 0.135, 'solid', 'liikofiteal'),
    ], [
        PN(0.41, 0.59, 'chakana_red', 'gold', 'abysslac', 0.14),
        PN(0.38, 0.41, 'solid', 'gold', 'saltlime', 1.0),
        PN(0.59, 0.62, 'solid', 'gold', 'saltlime', 1.0),
    ], fabric='cloth.silk')
    yoke_p = P('saltlime', 0.03, [
        B('bottom', 0.0, 0.024, 'solid', 'gold'),
        B('bottom', 0.024, 0.048, 'solid', 'liikofiteal'),
    ], fabric='cloth.silk')
    sash_pr = P('abysslac', 0.03, [
        B('top', 0.0, 0.010, 'solid', 'gold'),
        B('bottom', 0.0, 0.010, 'solid', 'gold'),
    ], [PN(0.0, 1.0, 'steps', 'gold', 'liikofiteal', 0.06)], fabric='cloth.silk')

    trunk = torso_tube(gid_t + '_robe', TOP - 0.004, ANKLE + 0.06, 0.018, robe_p,
                       n=48, rows=22, hang_from=WAIST - 0.02, flare=0.16,
                       group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    slvs = _tab_sleeves(gid_t, 'wrist', 0.017,
                        P('saltlime', 0.03, [
                            B('bottom', 0.0, 0.025, 'solid', 'gold'),
                            B('bottom', 0.025, 0.062, 'solid', 'abysslac'),
                        ], fabric='cloth.silk'),
                        ease_end=0.0085, rows=11)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    shawl = _tab_proud_shawl(gid_t + '_alettar_yoke', 0.094, yoke_p, [trunk], drop=0.084)
    belt_pt = _tab_proud_belt(gid_t + '_sash', WAIST - 0.036, WAIST + 0.032, sash_pr, [trunk])
    parts_t = [trunk, shawl, *slvs, belt_pt]
    parts_t.extend(_chest_chain(gid_t + '_chain', [trunk, shawl], TOP - 0.020, 0.080, 0.112, tin_p, n_links=25))
    pec_c = _snap_on_part([trunk, shawl], chest_front(CHEST + 0.015, 0.026, x=0.0), FRONT, offset=0.003)
    parts_t.extend(_eight_star_boss(
        gid_t + '_sun_pectoral', pec_c,
        FRONT, np.array([1.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0]), 0.052, tin_p, cerul_p,
    ))
    d_cn = np.array([-0.78, -0.62, 0.0])
    d_cn /= np.linalg.norm(d_cn)
    p_cn = _snap_on_part(belt_pt, spine_at(WAIST - 0.018) + d_cn * 0.18, d_cn, offset=0.012)
    censer = blob(gid_t + '_copal_censer', p_cn, (0.060, 0.056, 0.068),
                  P('gold', 0.02, [B('top', 0.0, 0.025, 'solid', 'altarcerulean')], fabric='metal.gold'),
                  n=12, rows=6, out=d_cn, rigid_joint='Hips', role='trinket')
    censer.no_conform = True
    parts_t.append(censer)
    entries.append(_tab_assemble(
        gid_t, 'Alettar Salt-White Liturgical Robe & Crystal-Star Pectoral', 'torso', 'tabisti', parts_t,
    ))

    # 10.3 Gloves: Salt-white & tin-mirror liturgical cuffs (`+6.8 mm` expansion)
    gid_g = f'tab_{sex}_priest_cuffs'
    entries.append(_tab_assemble(
        gid_g, 'Salt-White Silk & Tin-Mirror Liturgical Cuffs', 'gloves', 'tabisti',
        _cuff_palm_gloves(gid_g,
                          P('saltlime', 0.03, [B('top', 0.0, 0.020, 'solid', 'gold'),
                                               B('bottom', 0.0, 0.020, 'solid', 'liikofiteal')], fabric='cloth.silk'),
                          P('saltlime', 0.03, fabric='cloth.silk'), f0=0.56),
    ))

    # 10.4 Legs: Pleated sanctum under-trousers tapered cleanly into temple boots
    gid_l = f'tab_{sex}_priest_undertrousers'
    entries.append(_tab_assemble(
        gid_l, 'Alettar Salt-White & Verdigris Sanctum Trousers', 'legs', 'tabisti',
        trousers(gid_l, P('saltlime', 0.03, [B('bottom', 0.0, 0.048, 'solid', 'liikofiteal')], fabric='cloth.silk'),
                 ease=0.017, ease_end=0.011, cuff=ANKLE + 0.06),
        legged=True,
    ))

    # 10.5 Feet: Gilded & salt-white liturgical sandals (`hides <= 40` for `Gate 2B`)
    gid_f = f'tab_{sex}_priest_sandals'
    entries.append(_tab_assemble(
        gid_f, 'Gilded Salt-White & Lac-Crimson Liturgical Sandals', 'feet', 'tabisti',
        sandal(gid_f, gilt_p,
               P('saltlime', 0.03, [B('top', 0.0, 0.010, 'solid', 'abysslac')], fabric='leather.polished'),
               guard=True, laces=3, strap_paint2=P('abysslac', 0.03, fabric='cloth.silk')),
    ))

    # 10.6 Back: Upright dorsal Alettar Yaz (ⵣ) & 8-Pointed Star crystal-fire banner-frame on `_dorsal_pad` (zero `pack_straps`)
    gid_b = f'tab_{sex}_priest_banner'
    ban_p = P('saltlime', 0.03, [
        B('top', 0.0, 0.038, 'solid', 'gold'),
        B('bottom', 0.0, 0.045, 'solid', 'abysslac'),
        B('bottom', 0.045, 0.085, 'solid', 'liikofiteal'),
    ], [
        PN(0.12, 0.88, 'zellij_star', 'liikofiteal', 'saltlime', 0.14),
    ], fabric='cloth.silk')
    bp, dpad = _dorsal_pad(
        gid_b,
        P('abysslac', 0.04, [B('top', 0.0, 0.02, 'solid', 'gold')], fabric='leather.polished'),
        z_offset=-0.010, size=(0.20, 0.044, 0.20), clearance=0.054,
    )
    y_frame = 0.038
    z_top_b, z_bot_b = 0.40, -0.14
    raw_b = [
        dpad,
        _dorsal_banner_panel(gid_b + '_banner_cloth', bp, 0.25, -0.09, z_top_b - 0.02, y_frame, ban_p),
        tube(gid_b + '_crossbar',
             [bp + np.array([-0.155, y_frame, z_top_b]), bp + np.array([0.155, y_frame, z_top_b])],
             0.013, gilt_p, n=10, rigid_joint='Spine2'),
    ]
    for sd_p, tg_p in ((-1.0, 'R'), (1.0, 'L')):
        px = sd_p * 0.125
        raw_b.append(tube(f'{gid_b}_pole_{tg_p}',
                          [bp + np.array([px, y_frame - 0.005, z_top_b + 0.02]),
                           bp + np.array([px, y_frame - 0.005, z_bot_b])],
                          0.012, gilt_p, n=10, rigid_joint='Spine2'))
        hb_root = bp + np.array([sd_p * 0.148, y_frame, z_top_b])
        raw_b.append(horn(f'{gid_b}_bar_horn_{tg_p}',
                          [hb_root,
                           hb_root + np.array([sd_p * 0.045, 0.0, 0.040]),
                           hb_root + np.array([sd_p * 0.032, 0.0, 0.095])],
                          0.012, 0.003, gilt_p, n=8, rows=6, rigid_joint='Spine2'))
    fin_c = bp + np.array([0.0, y_frame, z_top_b + 0.036])
    raw_b.append(rosette(gid_b + '_fire_ring', fin_c, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                         0.042, gilt_p, n=14, thick=0.009, rigid_joint='Spine2'))
    raw_b.append(blob(gid_b + '_crystal_flame', fin_c + BACK_DIR * 0.005, (0.040, 0.020, 0.050),
                      cerul_p, n=10, rows=5, out=BACK_DIR, rigid_joint='Spine2'))
    em_c = bp + np.array([0.0, y_frame + 0.007, 0.16])
    raw_b.extend(_eight_star_boss(gid_b + '_star', em_c, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                                  np.array([0.0, 0.0, 1.0]), 0.086, tin_p, cerul_p, rigid_joint='Spine2'))
    raw_b.extend(_yaz_emblem(gid_b, em_c + BACK_DIR * 0.008, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                             np.array([0.0, 0.0, 1.0]), 0.052, gilt_p, rigid_joint='Spine2'))
    entries.append(_tab_assemble(
        gid_b, 'Upright Alettar Yaz & Crystal-Fire Temple Banner', 'back', 'tabisti', _mark_rigid_dorsal(raw_b),
    ))
    return entries


# ===========================================================================================================
# TIER 11: `salt_oracle` — Tifinagh Salt-Mark Diviner & Swamp-Copal Mystic (`6 x 2 = 12` pieces)
# ===========================================================================================================
def _build_salt_oracle(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, ANKLE = (
        core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.ANKLE
    )
    a, b, _up, bk, left, f_nose, _fe, f_brow, _fc = _head_landmarks()
    entries = []
    tin_p = P('tinmirror', 0.02, fabric='metal.tin.patchwork')
    cerul_p = P('altarcerulean', 0.02, fabric='glass.moonglass.leaded')

    # 11.1 Head: Oversized Atlas burnous hood (`low=-0.16`, `Gate 5E` safe) + hanging tin-mirror forehead coin-veil (`cf=True`)
    gid_h = f'tab_{sex}_oracle_hood'
    hood_p = P('peatumber', 0.05, [
        B('top', 0.0, 0.030, 'solid', 'atlasindigo'),
        B('bottom', 0.0, 0.036, 'tifinagh_lime', 'saltlime', 'peatumber', 0.055),
    ], [
        PN(0.32, 0.68, 'tifinagh_lime', 'saltlime', 'atlasindigo', 0.11),
    ], fabric=WOOL)
    veil_p = P('tinmirror', 0.03, [
        B('top', 0.0, 0.018, 'solid', 'saltlime'),
    ], [PN(0.0, 1.0, 'coin_veil', 'tinmirror', 'atlasindigo', 0.09)], fabric='metal.tin.patchwork')
    or_hood = _tab_occipital_dome(
        gid_h + '_burnous_hood', hood_p,
        f_brow=0.62, f_low=-0.10, high=1.12, ease=0.020, rows=15, n=38, bulge=0.026,
    )
    or_cowl = _tab_asym_band(
        gid_h + '_cowl_fold', hood_p,
        f_front0=0.62, f_front1=0.86, f_back0=0.04, f_back1=0.68, ease=0.024, flare=0.010, rows=6, n=38,
    )
    coin_v = sculpted_faceplate(
        gid_h + '_mirror_veil', veil_p,
        f_top=f_brow + 0.04, f_bot=max(0.02, f_nose - 0.28),
        ease=0.020, span=0.46, rows=13, cols=23,
        brow_relief=0.010, nose_relief=0.018, cheek_relief=0.010, chin_relief=0.010,
    )
    parts_h = [or_hood, or_cowl, coin_v]
    for k_d, u_d in enumerate(np.linspace(-0.34, 0.34, 5)):
        d_dir = -bk * math.cos(u_d * math.pi) + left * math.sin(u_d * math.pi)
        d_dir /= np.linalg.norm(d_dir)
        p_disc = _snap_on_part(coin_v, a + (b - a) * (f_brow + 0.02) + d_dir * 0.11, d_dir, offset=0.003)
        disc_p = cerul_p if (k_d == 2) else tin_p
        parts_h.append(blob(f'{gid_h}_brow_talisman_{k_d}', p_disc, (0.024, 0.009, 0.026),
                            disc_p, n=10, rows=4, out=d_dir, rigid_joint='Head'))
    entries.append(_tab_assemble(
        gid_h, 'Oversized Burnous Hood & Tin-Mirror Coin-Veil', 'head', 'tabisti', parts_h,
        covers_hair=True, covers_face=True,
    ))

    # 11.2 Torso: Patchwork awayo & Tifinagh lime-painted robe + proud talisman yoke, khipu belt & chimes
    gid_t = f'tab_{sex}_oracle_robe'
    robe_o = P('peatumber', 0.05, [
        B('top', 0.0, 0.022, 'solid', 'saltlime'),
        B('bottom', 0.0, 0.055, 'awayo_stripe', 'saffron', 'abysslac', 0.055),
        B('bottom', 0.055, 0.125, 'tifinagh_lime', 'saltlime', 'atlasindigo', 0.075),
    ], [
        PN(0.20, 0.42, 'awayo_stripe', 'abysslac', 'liikofiteal', 0.12),
        PN(0.42, 0.58, 'tifinagh_lime', 'saltlime', 'peatumber', 0.12),
        PN(0.58, 0.80, 'tin_patchwork', 'tinmirror', 'atlasindigo', 0.12),
    ], fabric=WOOL)
    khipu_p = P('saltlime', 0.05, [
        B('top', 0.0, 0.010, 'solid', 'abysslac'),
        B('bottom', 0.0, 0.012, 'beads', 'tinmirror', 'atlasindigo', 0.03),
    ], fabric=COTTON)

    trunk = torso_tube(gid_t + '_robe', TOP - 0.004, ANKLE + 0.06, 0.018, robe_o,
                       n=48, rows=22, hang_from=WAIST - 0.02, flare=0.16,
                       group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    slvs = _tab_sleeves(gid_t, 'wrist', 0.017,
                        P('atlasindigo', 0.05, [B('bottom', 0.0, 0.045, 'tifinagh_lime', 'saltlime', 'peatumber', 0.05)], fabric=WOOL),
                        ease_end=0.0085, rows=11)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    shawl = _tab_proud_shawl(
        gid_t + '_talisman_yoke', 0.092,
        P('atlasindigo', 0.04, [B('bottom', 0.0, 0.032, 'tin_patchwork', 'tinmirror', 'atlasindigo', 0.045)], fabric=WOOL),
        [trunk], drop=0.082,
    )
    belt_pt = _tab_proud_belt(gid_t + '_khipu_sash', WAIST - 0.036, WAIST + 0.032, khipu_p, [trunk])
    parts_t = [trunk, shawl, *slvs, belt_pt]
    for idx_tm, (tx, tz, tp_c) in enumerate((
        (-0.062, CHEST + 0.035, tin_p),
        (-0.022, CHEST + 0.012, cerul_p),
        (0.022, CHEST + 0.012, tin_p),
        (0.062, CHEST + 0.035, cerul_p),
        (0.0, CHEST - 0.026, tin_p),
    )):
        mc = _snap_on_part([trunk, shawl], chest_front(tz, 0.026, x=tx), FRONT, offset=0.003)
        m_pt = blob(f'{gid_t}_chest_mirror_{idx_tm}', mc,
                    (0.026, 0.009, 0.028), tp_c, n=10, rows=4, out=FRONT, rigid_joint='Spine2', role='trinket')
        m_pt.no_conform = True
        parts_t.append(m_pt)
    for k_ch in range(6):
        an_ch = math.pi * (0.65 + 0.14 * k_ch)
        d_ch = np.array([math.sin(an_ch), math.cos(an_ch), 0.0])
        p_ch = _snap_on_part(belt_pt, spine_at(WAIST - 0.026) + d_ch * 0.18, d_ch, offset=0.005)
        ch_pt = blob(f'{gid_t}_chime_{k_ch}', p_ch, (0.020, 0.009, 0.028), tin_p,
                     n=8, rows=4, out=d_ch, rigid_joint='Hips', role='trinket')
        ch_pt.no_conform = True
        parts_t.append(ch_pt)
    entries.append(_tab_assemble(
        gid_t, 'Tifinagh Lime-Painted Patchwork Robe & Mirror-Chime Sash', 'torso', 'tabisti', parts_t,
    ))

    # 11.3 Gloves: Lime-inscribed diviner hand-wraps (`+6.8 mm` expansion)
    gid_g = f'tab_{sex}_oracle_wraps'
    entries.append(_tab_assemble(
        gid_g, 'Salt-Mark Inscribed Wool & Tin-Ring Diviner Wraps', 'gloves', 'tabisti',
        _cuff_palm_gloves(gid_g,
                          P('peatumber', 0.05, [B('top', 0.0, 0.022, 'tifinagh_lime', 'saltlime', 'peatumber', 0.035)], fabric=WOOL),
                          P('saltlime', 0.05, fabric=COTTON), f0=0.56),
    ))

    # 11.4 Legs: Patchwork mystic trousers
    gid_l = f'tab_{sex}_oracle_trousers'
    entries.append(_tab_assemble(
        gid_l, 'Patchwork Awayo & Peat-Umber Mystic Trousers', 'legs', 'tabisti',
        trousers(gid_l, P('peatumber', 0.05, [B('bottom', 0.0, 0.060, 'awayo_stripe', 'saltlime', 'abysslac', 0.05)], fabric=WOOL),
                 ease=0.017, ease_end=0.014, cuff=ANKLE + 0.06),
        legged=True,
    ))

    # 11.5 Feet: Salt-flat reed & rubber sandals
    gid_f = f'tab_{sex}_oracle_sandals'
    entries.append(_tab_assemble(
        gid_f, 'Salt-Flat Reed & Rubber Chime-Laced Sandals', 'feet', 'tabisti',
        sandal(gid_f, P('peatumber', 0.05, fabric='rubber.tyre'),
               P('saltlime', 0.05, fabric='straw.reed.plaited'),
               guard=True, laces=3, strap_paint2=tin_p),
    ))

    # 11.6 Back: Inscribed salt-tablet satchel & swamp-copal brazier on `_dorsal_pad` (zero `pack_straps`)
    gid_b = f'tab_{sex}_oracle_satchel'
    sat_p = P('peatumber', 0.05, [
        B('top', 0.0, 0.035, 'tifinagh_lime', 'saltlime', 'atlasindigo', 0.045),
        B('bottom', 0.0, 0.030, 'tin_patchwork', 'tinmirror', 'peatumber', 0.045),
    ], fabric=WOOL)
    bp, dpad = _dorsal_pad(gid_b, sat_p, z_offset=-0.018, size=(0.20, 0.042, 0.24), clearance=0.054)
    satchel = blob(gid_b + '_tablet_satchel', bp + np.array([-0.015, 0.044, -0.020]), (0.22, 0.11, 0.25),
                   sat_p, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    hk_top = bp + np.array([0.084, 0.068, 0.19])
    raw_b = [
        dpad,
        satchel,
        horn(gid_b + '_brazier_hook',
             [bp + np.array([0.084, 0.046, -0.11]),
              bp + np.array([0.084, 0.052, 0.13]),
              hk_top,
              hk_top + np.array([0.0, 0.040, -0.022])],
             0.011, 0.008, P('brass', 0.02, fabric='metal.bronze'), n=8, rows=9, rigid_joint='Spine2'),
        blob(gid_b + '_copal_brazier', hk_top + np.array([0.0, 0.040, -0.046]), (0.068, 0.064, 0.070),
             P('brass', 0.02, [B('top', 0.0, 0.025, 'solid', 'amber')], fabric='metal.gold'),
             n=12, rows=5, out=BACK_DIR, rigid_joint='Spine2'),
    ]
    entries.append(_tab_assemble(
        gid_b, 'Inscribed Salt-Tablet Satchel & Swamp-Copal Brazier', 'back', 'tabisti', _mark_rigid_dorsal(raw_b),
    ))
    return entries


# ===========================================================================================================
# TIER 12: `verge_mayor` — Lower Verge Magistracy & Treaty-Port Syndic (`6 x 2 = 12` pieces)
# ===========================================================================================================
def _build_verge_mayor(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, ANKLE = (
        core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.ANKLE
    )
    a, b, up, bk, left, _fn, _fe, f_brow, _fc = _head_landmarks()
    entries = []
    silver_p = P('silver', 0.02, fabric='metal.iron')
    gilt_p = P('gold', 0.02, fabric='metal.gold')

    # 12.1 Head: Verdigris-and-gold tagelmust over crimson velvet pillbox & occipital skullcap (`f_low = -0.08`)
    gid_h = f'tab_{sex}_mayor_tagelmust'
    velvet_p = P('abysslac', 0.03, [B('top', 0.0, 0.018, 'solid', 'gold')], fabric='cloth.velvet.cut')
    tag_m = P('liikofiteal', 0.03, [
        B('top', 0.0, 0.018, 'solid', 'gold'),
        B('bottom', 0.0, 0.018, 'zellij_star', 'gold', 'liikofiteal', 0.04),
    ], fabric='cloth.silk')
    liner_m = _tab_occipital_dome(gid_h + '_skullcap', velvet_p, f_brow=0.63, f_low=-0.08, high=1.04, ease=0.0165)
    pill_m = tower_hat(gid_h + '_velvet_pillbox', 0.112, lambda s: 1.02 - 0.06 * s, velvet_p, f=0.63, ease=0.018, rows=8, n=38)
    wrap_m = _tab_asym_band(gid_h + '_tagelmust_coil', tag_m, f_front0=0.63, f_front1=0.81, f_back0=0.46, f_back1=0.70,
                            ease=0.022, flare=0.008, rows=6, n=38)
    parts_h = [liner_m, pill_m, wrap_m]
    for sgn_t, tg_t in ((-1.0, 'R'), (1.0, 'L')):
        d_tf = -bk + left * (0.28 * sgn_t)
        d_tf /= np.linalg.norm(d_tf)
        p_tf = _snap_on_part(wrap_m, a + (b - a) * (f_brow + 0.09) + d_tf * 0.11, d_tf, offset=0.003)
        parts_h.extend(_tizerzai_fibula(f'{gid_h}_tizerzai_{tg_t}', p_tf, d_tf, left, up, 0.72, silver_p,
                                        P('abysslac', 0.02, fabric='beads.glass'), rigid_joint='Head'))
    entries.append(_tab_assemble(
        gid_h, 'Verdigris-Gold Tagelmust, Velvet Pillbox & Twin Tizerzai', 'head', 'tabisti', parts_h,
        covers_hair=True, covers_face=False,
    ))

    # 12.2 Torso: Single-wall open-selham magistrate robe (`ANKLE + 0.06`, `INNER_VEST_BLEED == 0 px`) + proud velvet mantle & treaty belt
    gid_t = f'tab_{sex}_mayor_selham'
    robe_m = P('liikofiteal', 0.03, [
        B('top', 0.0, 0.022, 'solid', 'gold'),
        B('bottom', 0.0, 0.036, 'solid', 'gold'),
        B('bottom', 0.036, 0.105, 'chakana_red', 'gold', 'abysslac', 0.07),
    ], [
        PN(0.0, 0.33, 'zellij_star', 'gold', 'abysslac', 0.14),
        PN(0.33, 0.36, 'solid', 'silver', 'liikofiteal', 1.0),
        PN(0.36, 0.64, 'zellij_star', 'gold', 'liikofiteal', 0.12),
        PN(0.64, 0.67, 'solid', 'silver', 'liikofiteal', 1.0),
        PN(0.67, 1.0, 'zellij_star', 'gold', 'abysslac', 0.14),
    ], fabric='cloth.silk')
    cape_m = P('abysslac', 0.03, [
        B('bottom', 0.0, 0.038, 'zellij_star', 'gold', 'liikofiteal', 0.06),
        B('top', 0.0, 0.018, 'solid', 'silver'),
    ], fabric='cloth.velvet.cut')
    belt_m = P('silver', 0.02, [
        B('top', 0.0, 0.009, 'solid', 'gold'),
        B('bottom', 0.0, 0.009, 'solid', 'abysslac'),
    ], fabric='metal.iron')

    trunk = torso_tube(gid_t + '_robe', TOP - 0.004, ANKLE + 0.06, 0.018, robe_m,
                       n=48, rows=22, hang_from=WAIST - 0.02, flare=0.16,
                       group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    slvs = _tab_sleeves(gid_t, 'wrist', 0.017,
                        P('liikofiteal', 0.03, [B('bottom', 0.0, 0.048, 'zellij_star', 'gold', 'abysslac', 0.05)], fabric='cloth.silk'),
                        ease_end=0.0085, rows=11)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    shawl = _tab_proud_shawl(gid_t + '_lliclla_mantle', 0.094, cape_m, [trunk], drop=0.084)
    belt_pt = _tab_proud_belt(gid_t + '_belt', WAIST - 0.036, WAIST + 0.032, belt_m, [trunk])
    parts_t = [
        trunk,
        stand_collar(gid_t, P('abysslac', 0.03, [B('top', 0.0, 0.008, 'solid', 'gold')], fabric='cloth.velvet.cut'), high=0.032),
        shawl,
        *slvs,
        belt_pt,
    ]
    parts_t.extend(_chest_chain(gid_t + '_office_chain', [trunk, shawl], TOP - 0.020, 0.082, 0.108, silver_p, n_links=25))
    tupu_c = _snap_on_part([trunk, shawl], chest_front(CHEST + 0.048, 0.028, x=0.0), FRONT, offset=0.003)
    parts_t.extend(_tizerzai_fibula(
        gid_t + '_giant_tupu', tupu_c,
        FRONT, np.array([1.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0]), 1.08, silver_p, gilt_p,
    ))
    for idx_sl, an_sl in enumerate((0.64 * math.pi, 0.78 * math.pi, 1.32 * math.pi)):
        d_sl = np.array([math.sin(an_sl), math.cos(an_sl), 0.0])
        p_sl = _snap_on_part(belt_pt, spine_at(WAIST - 0.012) + d_sl * 0.18, d_sl, offset=0.006)
        seal = tube(f'{gid_t}_treaty_seal_{idx_sl}',
                    [p_sl + np.array([0.0, 0.0, 0.042]), p_sl - np.array([0.0, 0.0, 0.042])],
                    0.013, P('silver', 0.02, [B('top', 0.0, 0.016, 'solid', 'abysslac')], fabric='metal.iron'),
                    n=10, rigid_joint='Hips')
        seal.no_conform = True
        seal.role = 'trinket'
        parts_t.append(seal)
    entries.append(_tab_assemble(
        gid_t, 'Tocapu-Zellige Magistrate Robe, Selham & Chain of Office', 'torso', 'tabisti', parts_t,
    ))

    # 12.3 Gloves: Velvet & silver court gloves (`+7.2 mm` cuff over tapered sleeve)
    gid_g = f'tab_{sex}_mayor_gloves'
    entries.append(_tab_assemble(
        gid_g, 'Crimson Velvet & Silver-Filigree Syndic Gloves', 'gloves', 'tabisti',
        _cuff_palm_gloves(gid_g,
                          P('abysslac', 0.03, [B('top', 0.0, 0.020, 'solid', 'silver')], fabric='cloth.velvet.cut'),
                          P('saltlime', 0.03, fabric='cloth.silk'), f0=0.56),
    ))

    # 12.4 Legs: Cream-teal silk serouel tapered at calf into syndic boots
    gid_l = f'tab_{sex}_mayor_serouel'
    entries.append(_tab_assemble(
        gid_l, 'Salt-Cream & Verdigris Silk Magistrate Serouel', 'legs', 'tabisti',
        trousers(gid_l, P('saltlime', 0.03, [B('bottom', 0.0, 0.055, 'zellij_star', 'gold', 'liikofiteal', 0.045)], fabric='cloth.silk'),
                 ease=0.019, ease_end=0.011, bag=0.022, cuff=ANKLE + 0.06),
        legged=True,
    ))

    # 12.5 Feet: Silver-toed Morocco treaty-port boots
    gid_f = f'tab_{sex}_mayor_boots'
    entries.append(_tab_assemble(
        gid_f, 'Silver-Toed Verdigris & Crimson Syndic Boots', 'feet', 'tabisti',
        boots(gid_f, silver_p,
              P('liikofiteal', 0.03, [B('top', 0.0, 0.038, 'solid', 'abysslac'),
                                      B('bottom', 0.0, 0.026, 'solid', 'silver')], fabric='leather.polished'),
              top=0.45, ease_top=0.024),
    ))

    # 12.6 Back: Silver-bound Treaty-Charter case & cableway ledger tube on `_dorsal_pad` (zero `pack_straps`)
    gid_b = f'tab_{sex}_mayor_case'
    case_p = P('abysslac', 0.03, [B('top', 0.0, 0.03, 'solid', 'silver')],
               [PN(0.15, 0.85, 'zellij_star', 'gold', 'liikofiteal', 0.09)], fabric='cloth.velvet.cut')
    bp, dpad = _dorsal_pad(gid_b, case_p, z_offset=-0.018, size=(0.20, 0.042, 0.23), clearance=0.054)
    raw_b = [
        dpad,
        blob(gid_b + '_dispatch_case', bp + np.array([0.0, 0.042, -0.020]), (0.22, 0.09, 0.24),
             case_p, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2'),
        tube(gid_b + '_charter_cylinder',
             [bp + np.array([-0.140, 0.050, 0.105]), bp + np.array([0.140, 0.050, 0.105])],
             0.030, P('silver', 0.02, [B('top', 0.0, 0.04, 'solid', 'gold'), B('bottom', 0.0, 0.04, 'solid', 'gold')], fabric='metal.iron'),
             n=12, rigid_joint='Spine2'),
    ]
    entries.append(_tab_assemble(
        gid_b, 'Silver-Bound Mungo Treaty-Charter Case', 'back', 'tabisti', _mark_rigid_dorsal(raw_b),
    ))
    return entries


# ===========================================================================================================
# TIER 13: `headman` — Kasbah-Pukara Headman of Tabist & Liikofi (`6 x 2 = 12` pieces)
# ===========================================================================================================
def _build_headman(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
    )
    a, b, up, bk, left, _fn, _fe, f_brow, _fc = _head_landmarks()
    entries = []
    tin_p = P('tinmirror', 0.02, fabric='metal.tin.patchwork')
    gilt_p = P('gold', 0.02, fabric='metal.gold')
    silver_p = P('silver', 0.02, fabric='metal.iron')

    # 13.1 Head: Sovereign indigo/crimson diadem-turban over occipital skullcap (`f_low = -0.08`) w/ gilded swoop-horns
    gid_h = f'tab_{sex}_headman_crown'
    turb_p = P('atlasindigo', 0.03, [
        B('top', 0.0, 0.022, 'solid', 'gold'),
        B('bottom', 0.0, 0.022, 'solid', 'abysslac'),
    ], [PN(0.0, 1.0, 'zellij_star', 'gold', 'atlasindigo', 0.08)], fabric='cloth.silk')
    diad_p = P('gold', 0.02, [
        B('bottom', 0.0, 0.016, 'solid', 'abysslac'),
        B('top', 0.0, 0.012, 'tin_patchwork', 'tinmirror', 'gold', 0.035),
    ], fabric='metal.gold')
    fringe_p = P('abysslac', 0.04, [B('top', 0.0, 0.008, 'solid', 'gold')],
                 [PN(0.0, 1.0, 'vstripes', 'gold', 'abysslac', 0.016)], fabric='cloth.silk')
    liner_h = _tab_occipital_dome(gid_h + '_skullcap', turb_p, f_brow=0.63, f_low=-0.08, high=1.06, ease=0.017)
    dom_h = turban(gid_h + '_royal_turban', turb_p, f0=0.63, f1=1.16, bulge=0.044, ease=0.018, rows=12, n=40)
    diad_b = _tab_asym_band(gid_h + '_mascapaicha_diadem', diad_p, f_front0=0.64, f_front1=0.83, f_back0=0.50, f_back1=0.72,
                            ease=0.022, flare=0.010, rows=6, n=40)
    fringe_b = _tab_asym_band(gid_h + '_crimson_fringe', fringe_p, f_front0=0.62, f_front1=0.70, f_back0=0.46, f_back1=0.58,
                              ease=0.020, flare=0.003, rows=4, n=40)
    parts_h = [liner_h, dom_h, diad_b, fringe_b]
    parts_h.extend(_swoop_horn_pair(gid_h, diad_b, up, bk, left, 0.68, 0.095, 0.130, gilt_p, tin_p))
    star_c = _snap_on_part(diad_b, a + (b - a) * (f_brow + 0.11) - bk * 0.12, -bk, offset=0.003)
    parts_h.extend(_eight_star_boss(gid_h + '_brow_star', star_c, -bk, left, up, 0.036, gilt_p,
                                    P('abysslac', 0.02, fabric='beads.glass'), rigid_joint='Head'))
    entries.append(_tab_assemble(
        gid_h, 'Sovereign Swoop-Horn Mascapaicha Diadem-Turban', 'head', 'tabisti', parts_h,
        covers_hair=True, covers_face=False,
    ))

    # 13.2 Torso: Single-wall royal gold/crimson/verdigris tocapu uncu (`KNEE - 0.045`, centered silhouette, `TRUNK_SKIN_HIP_GAP == 0 px`)
    gid_t = f'tab_{sex}_headman_uncu'
    uncu_h = P('abysslac', 0.03, [
        B('top', 0.0, 0.024, 'solid', 'gold'),
        B('bottom', 0.0, 0.038, 'solid', 'gold'),
        B('bottom', 0.038, 0.105, 'chakana_red', 'gold', 'liikofiteal', 0.065),
    ], [
        PN(0.0, 0.28, 'zellij_star', 'gold', 'saltlime', 0.10),
        PN(0.28, 0.31, 'solid', 'gold', 'abysslac', 1.0),
        PN(0.31, 0.69, 'chakana_tocapu', 'gold', 'liikofiteal', 0.11),
        PN(0.69, 0.72, 'solid', 'gold', 'abysslac', 1.0),
        PN(0.72, 1.0, 'zellij_star', 'gold', 'saltlime', 0.10),
    ], fabric='cloth.silk')
    burnous_h = P('saltlime', 0.03, [
        B('bottom', 0.0, 0.038, 'solid', 'gold'),
        B('bottom', 0.038, 0.082, 'zellij_star', 'gold', 'abysslac', 0.065),
        B('top', 0.0, 0.020, 'solid', 'gold'),
    ], fabric='cloth.silk')
    sash_h = P('gold', 0.02, [
        B('top', 0.0, 0.010, 'solid', 'abysslac'),
        B('bottom', 0.0, 0.010, 'solid', 'liikofiteal'),
    ], [PN(0.0, 1.0, 'awayo_stripe', 'abysslac', 'gold', 0.055)], fabric='metal.gold')
    pauld_p = P('tinmirror', 0.02, [B('bottom', 0.0, 0.024, 'solid', 'gold')],
                [PN(0.0, 1.0, 'zellij_star', 'gold', 'tinmirror', 0.06)], fabric='metal.tin.patchwork')

    trunk = torso_tube(gid_t + '_royal_uncu', TOP - 0.004, KNEE - 0.045, 0.020, uncu_h,
                       n=48, rows=21, hang_from=WAIST - 0.02, flare=0.12,
                       group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    slvs = _tab_sleeves(gid_t, 'wrist', 0.017,
                        P('atlasindigo', 0.03, [B('bottom', 0.0, 0.048, 'solid', 'gold')], fabric='cloth.silk'),
                        ease_end=0.0085, rows=11)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    shawl = _tab_proud_shawl(gid_t + '_burnous_yoke', 0.096, burnous_h, [trunk], drop=0.086)
    belt_pt = _tab_proud_belt(gid_t + '_khipu_belt', WAIST - 0.038, WAIST + 0.034, sash_h, [trunk], clearance=0.0094)
    parts_t = [
        trunk,
        stand_collar(gid_t, gilt_p, high=0.032),
        shawl,
        *slvs,
        belt_pt,
    ]
    for sd_p in (L, R):
        parts_t.append(_tab_proud_pauldron(f'{gid_t}_star_pauldron_{sd_p[0]}', sd_p, pauld_p, [trunk, shawl, *slvs], reach=0.35, ease=0.025))
    for sx_h, tg_h in ((-0.056, 'R'), (0.056, 'L')):
        fc = _snap_on_part([trunk, shawl], chest_front(CHEST + 0.050, 0.028, x=sx_h), FRONT, offset=0.003)
        parts_t.extend(_tizerzai_fibula(
            f'{gid_t}_tizerzai_{tg_h}', fc,
            FRONT, np.array([1.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0]), 0.90, gilt_p, silver_p,
        ))
    parts_t.extend(_koummya_hip(gid_t, belt_pt, WAIST, gilt_p, tin_p, side_sgn=-1.0))
    for k_kp in range(5):
        an_kp = math.pi * (0.64 + 0.09 * k_kp)
        d_kp = np.array([math.sin(an_kp), math.cos(an_kp), 0.0])
        p_kp = _snap_on_part(belt_pt, spine_at(WAIST - 0.026) + d_kp * 0.18, d_kp, offset=0.005)
        kp_pt = blob(f'{gid_t}_khipu_{k_kp}', p_kp, (0.017, 0.010, 0.036), gilt_p,
                     n=8, rows=4, out=d_kp, rigid_joint='Hips', role='trinket')
        kp_pt.no_conform = True
        parts_t.append(kp_pt)
    entries.append(_tab_assemble(
        gid_t, 'Royal Tocapu Uncu, White-Gold Burnous & Star Pauldrons', 'torso', 'tabisti', parts_t,
    ))

    # 13.3 Gloves: Gilded & tin-mirror sovereign bracers (`+6.8 mm` expansion)
    gid_g = f'tab_{sex}_headman_bracers'
    entries.append(_tab_assemble(
        gid_g, 'Gilded Sovereign Star & Tin-Mirror Bracers', 'gloves', 'tabisti',
        _cuff_palm_gloves(gid_g, pauld_p, P('abysslac', 0.03, fabric='leather.polished'), f0=0.56),
    ))

    # 13.4 Legs: Royal crimson & indigo silk serouel (`>= 7 cm` waist overlap, tapered calf)
    gid_l = f'tab_{sex}_headman_serouel'
    entries.append(_tab_assemble(
        gid_l, 'Royal Lac-Crimson & Gold Chakana Serouel', 'legs', 'tabisti',
        trousers(gid_l, P('atlasindigo', 0.03, [B('bottom', 0.0, 0.065, 'chakana_red', 'gold', 'abysslac', 0.05)], fabric='cloth.silk'),
                 ease=0.019, ease_end=0.011, bag=0.022, cuff=ANKLE + 0.06),
        legged=True,
    ))

    # 13.5 Feet: Gilded crimson Kasbah sovereign boots
    gid_f = f'tab_{sex}_headman_boots'
    entries.append(_tab_assemble(
        gid_f, 'Gilded Lac-Crimson Kasbah Sovereign Boots', 'feet', 'tabisti',
        boots(gid_f, gilt_p,
              P('abysslac', 0.03, [B('top', 0.0, 0.045, 'solid', 'gold'),
                                   B('bottom', 0.0, 0.028, 'solid', 'gold')], fabric='leather.polished'),
              top=0.50, wraps=2, wrap_paint=gilt_p, ease_top=0.024),
    ))

    # 13.6 Back: Dorsal Sovereign Star & Yaz (ⵣ) Kasbah-Pukara Crest-Standard on `_dorsal_pad` (zero `pack_straps`)
    gid_b = f'tab_{sex}_headman_standard'
    std_p = P('abysslac', 0.03, [
        B('top', 0.0, 0.035, 'solid', 'gold'),
        B('bottom', 0.0, 0.035, 'solid', 'gold'),
    ], [PN(0.10, 0.90, 'zellij_star', 'gold', 'atlasindigo', 0.12)], fabric='cloth.silk')
    bp, dpad = _dorsal_pad(gid_b, std_p, z_offset=-0.010, size=(0.20, 0.042, 0.22), clearance=0.054)
    sc_h = bp + np.array([0.0, 0.044, 0.055])
    raw_b = [
        dpad,
        _dorsal_banner_panel(gid_b + '_tapestry', bp, 0.24, -0.14, 0.26, 0.038, std_p),
        tube(gid_b + '_gilt_bar',
             [bp + np.array([-0.145, 0.038, 0.262]), bp + np.array([0.145, 0.038, 0.262])],
             0.013, gilt_p, n=10, rigid_joint='Spine2'),
    ]
    for sd_p, tg_p in ((-1.0, 'R'), (1.0, 'L')):
        raw_b.append(tube(f'{gid_b}_std_pole_{tg_p}',
                          [bp + np.array([sd_p * 0.118, 0.034, 0.265]), bp + np.array([sd_p * 0.118, 0.034, -0.135])],
                          0.011, gilt_p, n=8, rigid_joint='Spine2'))
    raw_b.extend(_eight_star_boss(gid_b + '_star', sc_h, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                                  np.array([0.0, 0.0, 1.0]), 0.085, gilt_p, tin_p, rigid_joint='Spine2'))
    raw_b.extend(_yaz_emblem(gid_b, sc_h + BACK_DIR * 0.008, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                             np.array([0.0, 0.0, 1.0]), 0.050, silver_p, rigid_joint='Spine2'))
    entries.append(_tab_assemble(
        gid_b, 'Kasbah-Pukara Sovereign Star & Yaz Tapestry Standard', 'back', 'tabisti', _mark_rigid_dorsal(raw_b),
    ))
    return entries


# ===========================================================================================================
# TIER 14: `pc_azure_emir` — Indigo Tagelmust & Tocapu-Mirror Envoy (PC Hero, 100% Procedural) (`6 x 2 = 12`)
# ===========================================================================================================
def _build_pc_azure_emir(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
    )
    a, b, up, bk, left, _fn, _fe, f_brow, _fc = _head_landmarks()
    entries = []
    tin_p = P('tinmirror', 0.02, fabric='metal.tin.patchwork')
    silver_p = P('silver', 0.02, fabric='metal.iron')
    cerul_p = P('altarcerulean', 0.02, fabric='glass.moonglass.leaded')
    gilt_p = P('gold', 0.02, fabric='metal.gold')

    # 14.1 Head: Deep Chefchaouen-indigo tagelmust over occipital skullcap (`f_low = -0.08`) w/ silver tizerzai star
    gid_h = f'tab_{sex}_pc_emir_tagelmust'
    az_base = P('atlasindigo', 0.03, [
        B('top', 0.0, 0.020, 'stripes', 'saffron', 'cobalt', 0.022),
        B('bottom', 0.0, 0.018, 'solid', 'cobalt'),
    ], fabric=WOOL)
    az_wrap = P('cobalt', 0.03, [
        B('top', 0.0, 0.008, 'solid', 'saffron'),
        B('bottom', 0.0, 0.008, 'solid', 'tinmirror'),
    ], fabric='cloth.silk')
    liner_e = _tab_occipital_dome(gid_h + '_skullcap', az_base, f_brow=0.63, f_low=-0.08, high=1.06, ease=0.017)
    t_emir = turban(gid_h + '_tagelmust', az_base, wrap_paint=az_wrap, size=0.72, ribbons=4)
    for tp in t_emir:
        tp.rigid_joint = 'Head'
    parts_h = [liner_e, *t_emir]
    brow_e = _snap_on_part(t_emir[0], a + (b - a) * (f_brow + 0.14) - bk * 0.12, -bk, offset=0.003)
    parts_h.extend(_tizerzai_fibula(gid_h + '_tizerzai', brow_e, -bk, left, up, 0.88, silver_p, cerul_p, rigid_joint='Head'))
    entries.append(_tab_assemble(
        gid_h, 'Chefchaouen-Indigo Envoy Tagelmust & Silver Tizerzai', 'head', 'tabisti', parts_h,
        covers_hair=True, covers_face=False,
    ))

    # 14.2 Torso: Single-wall Chefchaouen-indigo selham & tocapu-zellige uncu (`KNEE - 0.045`, `INNER_VEST_BLEED == 0 px`)
    gid_t = f'tab_{sex}_pc_emir_selham'
    uncu_e = P('atlasindigo', 0.03, [
        B('top', 0.0, 0.020, 'solid', 'gold'),
        B('bottom', 0.0, 0.038, 'chakana_red', 'gold', 'abysslac', 0.055),
    ], [
        PN(0.0, 0.32, 'awayo_stripe', 'saffron', 'cobalt', 0.09),
        PN(0.32, 0.35, 'solid', 'silver', 'atlasindigo', 1.0),
        PN(0.35, 0.65, 'zellij_star', 'gold', 'abysslac', 0.12),
        PN(0.65, 0.68, 'solid', 'silver', 'atlasindigo', 1.0),
        PN(0.68, 1.0, 'awayo_stripe', 'saffron', 'cobalt', 0.09),
    ], fabric=WOOL)
    selham_e = P('cobalt', 0.03, [
        B('bottom', 0.0, 0.032, 'awayo_stripe', 'saffron', 'abysslac', 0.05),
        B('top', 0.0, 0.018, 'solid', 'silver'),
    ], fabric=WOOL)
    chumpi_e = P('abysslac', 0.03, [
        B('top', 0.0, 0.010, 'solid', 'gold'),
        B('bottom', 0.0, 0.010, 'solid', 'silver'),
    ], [PN(0.0, 1.0, 'awayo_stripe', 'saffron', 'liikofiteal', 0.055)], fabric=WOOL)

    trunk = torso_tube(gid_t + '_tocapu_uncu', TOP - 0.004, KNEE - 0.045, 0.019, uncu_e,
                       n=48, rows=21, hang_from=WAIST - 0.02, flare=0.11,
                       group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    slvs = _tab_sleeves(gid_t, 'wrist', 0.017,
                        P('atlasindigo', 0.03, [
                            B('bottom', 0.0, 0.024, 'solid', 'silver'),
                            B('bottom', 0.024, 0.060, 'chakana_red', 'gold', 'abysslac', 0.045),
                        ], fabric=WOOL),
                        ease_end=0.0085, rows=11)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    shawl = _tab_proud_shawl(gid_t + '_selham_yoke', 0.094, selham_e, [trunk], drop=0.084)
    belt_pt = _tab_proud_belt(gid_t + '_chumpi', WAIST - 0.036, WAIST + 0.032, chumpi_e, [trunk])
    parts_t = [
        trunk,
        stand_collar(gid_t, P('cobalt', 0.03, [B('top', 0.0, 0.008, 'solid', 'silver')], fabric=WOOL), high=0.030),
        shawl,
        *slvs,
        belt_pt,
    ]
    for sx_e, tg_e in ((-0.058, 'R'), (0.058, 'L')):
        fc = _snap_on_part([trunk, shawl], chest_front(CHEST + 0.054, 0.028, x=sx_e), FRONT, offset=0.003)
        parts_t.extend(_tizerzai_fibula(
            f'{gid_t}_tizerzai_{tg_e}', fc,
            FRONT, np.array([1.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0]), 0.88, silver_p, cerul_p,
        ))
    pec_c = _snap_on_part([trunk, shawl], chest_front(CHEST + 0.006, 0.026, x=0.0), FRONT, offset=0.003)
    parts_t.extend(_eight_star_boss(
        gid_t + '_star_pectoral', pec_c,
        FRONT, np.array([1.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0]), 0.046, tin_p, cerul_p,
    ))
    parts_t.extend(_koummya_hip(gid_t, belt_pt, WAIST, silver_p, gilt_p, side_sgn=-1.0))
    parts_t.append(_chuspa_pouch(gid_t, belt_pt, WAIST, 0.72 * math.pi, chumpi_e))
    entries.append(_tab_assemble(
        gid_t, 'Chefchaouen Selham, Tocapu-Zellige Uncu & Tin-Star Pectoral', 'torso', 'tabisti', parts_t,
    ))

    # 14.3 Gloves: Studded indigo envoy bracer-gloves (`+7.2 mm` cuff over tapered sleeve)
    gid_g = f'tab_{sex}_pc_emir_gloves'
    entries.append(_tab_assemble(
        gid_g, 'Silver-Studded Indigo Envoy Bracer-Gloves', 'gloves', 'tabisti',
        _cuff_palm_gloves(gid_g,
                          P('atlasindigo', 0.03, [B('top', 0.0, 0.018, 'beads', 'silver', 'cobalt', 0.03)], fabric='leather.polished'),
                          P('cobalt', 0.04, fabric='leather.buckskin'), f0=0.55),
    ))

    # 14.4 Legs: Chakana-hem indigo serouel tapered into kasbah boots
    gid_l = f'tab_{sex}_pc_emir_serouel'
    entries.append(_tab_assemble(
        gid_l, 'Chefchaouen-Indigo & Chakana-Hem Envoy Serouel', 'legs', 'tabisti',
        trousers(gid_l, P('atlasindigo', 0.03, [B('bottom', 0.0, 0.065, 'chakana_red', 'gold', 'abysslac', 0.05)], fabric=WOOL),
                 ease=0.019, ease_end=0.011, bag=0.022, cuff=ANKLE + 0.06),
        legged=True,
    ))

    # 14.5 Feet: Saffron-crimson mountain-kasbah boots
    gid_f = f'tab_{sex}_pc_emir_boots'
    entries.append(_tab_assemble(
        gid_f, 'Saffron & Lac-Crimson Mountain-Kasbah Envoy Boots', 'feet', 'tabisti',
        boots(gid_f, P('peatumber', 0.04, [B('top', 0.0, 0.010, 'solid', 'silver')], fabric='leather.polished'),
              P('abysslac', 0.03, [B('top', 0.0, 0.042, 'solid', 'saffron'),
                                   B('bottom', 0.0, 0.028, 'solid', 'saffron')], fabric='leather.polished'),
              top=0.52, wraps=2, wrap_paint=P('cobalt', 0.03, fabric=WOOL), ease_top=0.024),
    ))

    # 14.6 Back: Awayo scroll-pack & tin-mirror envoy targe on `_dorsal_pad` (zero `pack_straps`)
    gid_b = f'tab_{sex}_pc_emir_pack'
    roll_p = P('cobalt', 0.03, [
        B('top', 0.0, 0.040, 'awayo_stripe', 'saffron', 'abysslac', 0.05),
        B('bottom', 0.0, 0.040, 'awayo_stripe', 'saffron', 'liikofiteal', 0.05),
    ], [PN(0.15, 0.85, 'awayo_stripe', 'saffron', 'abysslac', 0.08)], fabric=WOOL)
    bp, dpad = _dorsal_pad(gid_b, P('leather', 0.03, fabric='leather.polished'), z_offset=-0.015, size=(0.20, 0.042, 0.24), clearance=0.054)
    tc_e = bp + np.array([0.0, 0.039, -0.020])
    raw_b = [
        dpad,
        tube(gid_b + '_awayo_bedroll',
             [bp + np.array([-0.140, 0.046, 0.130]), bp + np.array([0.140, 0.046, 0.130])],
             0.040, roll_p, n=14, rigid_joint='Spine2'),
        rosette(gid_b + '_envoy_targe', tc_e, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.145,
                P('atlasindigo', 0.03, [B('top', 0.0, 0.025, 'solid', 'silver')], fabric='metal.iron'),
                n=18, thick=0.015, rigid_joint='Spine2'),
    ]
    raw_b.extend(_eight_star_boss(gid_b + '_targe_star', tc_e + BACK_DIR * 0.014, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                                  np.array([0.0, 0.0, 1.0]), 0.072, tin_p, cerul_p, rigid_joint='Spine2'))
    entries.append(_tab_assemble(
        gid_b, 'Envoy Awayo Scroll-Roll & Tin-Mirror Star Targe', 'back', 'tabisti', _mark_rigid_dorsal(raw_b),
    ))
    return entries


# ===========================================================================================================
# TIER 15: `pc_scarp_warden` — Atlas-Burnous & Uncu Cliff-Champion (PC Hero, 100% Procedural) (`6 x 2 = 12`)
# ===========================================================================================================
def _build_pc_scarp_warden(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
    )
    a, b, up, bk, left, _fn, f_eyes, *_ = _head_landmarks()
    entries = []
    tin_p = P('tinmirror', 0.02, [B('top', 0.0, 0.03, 'tin_patchwork', 'tinmirror', 'steel', 0.05)], fabric='metal.tin.patchwork')
    gilt_p = P('gold', 0.02, fabric='metal.gold')

    # 15.1 Head: Crested gilded-horn cabasset (`covers_hair=True`, `f_low = -0.08`) over crimson chullo ear-flaps & warak'a brow-sling
    gid_h = f'tab_{sex}_pc_warden_helm'
    helm_w = P('tinmirror', 0.02, [
        B('bottom', 0.0, 0.024, 'awayo_stripe', 'abysslac', 'saffron', 0.045),
        B('top', 0.0, 0.026, 'solid', 'abysslac'),
    ], [PN(0.0, 1.0, 'fluted', 'gold', 'steel', 0.05)], fabric='metal.iron')
    sling_w = P('saffron', 0.04, [
        B('top', 0.0, 0.008, 'solid', 'abysslac'),
        B('bottom', 0.0, 0.008, 'solid', 'atlasindigo'),
    ], [PN(0.0, 1.0, 'chevrons', 'abysslac', 'saffron', 0.032)], fabric=WOOL)
    f_brim_safe = max(0.64, float(f_eyes) + 0.105)
    w_dome = _tab_occipital_dome(gid_h + '_cabasset', helm_w, f_brow=f_brim_safe - 0.01, f_low=-0.08, high=1.12, ease=0.0175)
    w_brim = brim(gid_h + '_brim', f_brim_safe, 0.046, gilt_p, ease=0.018, rows=4, n=38, droop=0.0, lift=0.020)
    w_brim.rigid_joint = 'Head'
    parts_h = [
        w_dome,
        w_brim,
        _tab_asym_band(gid_h + '_waraka_band', sling_w, f_front0=f_brim_safe, f_front1=f_brim_safe + 0.14,
                       f_back0=0.54, f_back1=0.72, ease=0.022),
        crest(gid_h + '_gilt_crest', 0.058, P('abysslac', 0.03, [B('top', 0.0, 0.018, 'solid', 'gold')], fabric='metal.gold'),
              rows=5, cols=15, sweep=0.020, a0=-0.70, a1=0.78, host_part=w_dome),
    ]
    parts_h.extend(_chullo_earflaps(gid_h, P('abysslac', 0.04, [B('bottom', 0.0, 0.02, 'awayo_stripe', 'saffron', 'liikofiteal', 0.04)], fabric=WOOL),
                                    gilt_p))
    parts_h.extend(_swoop_horn_pair(gid_h, w_dome, up, bk, left, 0.70, 0.092, 0.125, gilt_p, tin_p))
    entries.append(_tab_assemble(
        gid_h, "Gilded-Horn Cabasset over Chullo & Warak'a Sling", 'head', 'tabisti', parts_h,
        covers_hair=True, covers_face=False,
    ))

    # 15.2 Torso: Single-wall lac-red & tin-mirror chakana lamellar cuirass over quilted gambeson (`KNEE - 0.045`, `INNER_VEST_BLEED == 0 px`)
    gid_t = f'tab_{sex}_pc_warden_cuirass'
    lam_p = P('abysslac', 0.03, [
        B('top', 0.0, 0.024, 'solid', 'gold'),
        B('bottom', 0.0, 0.034, 'chakana_red', 'gold', 'tinmirror', 0.055),
    ], [
        PN(0.28, 0.72, 'chakana_red', 'tinmirror', 'abysslac', 0.11),
        PN(0.0, 0.28, 'lamellar_scale', 'tinmirror', 'abysslac', 0.08),
        PN(0.72, 1.0, 'lamellar_scale', 'tinmirror', 'abysslac', 0.08),
    ], fabric='metal.tin.patchwork')
    warden_uncu_p = P('atlasindigo', 0.04, [
        B('top', 0.0, 0.45, 'chakana_red', 'tinmirror', 'abysslac', 0.085),
        B('top', 0.45, 0.48, 'solid', 'gold'),
        B('bottom', 0.0, 0.052, 'awayo_stripe', 'saffron', 'abysslac', 0.05),
    ], [
        PN(0.0, 0.30, 'lamellar_scale', 'tinmirror', 'abysslac', 0.08),
        PN(0.30, 0.70, 'diamond_quilt', 'saffron', 'atlasindigo', 0.09, down=0.48),
        PN(0.70, 1.0, 'lamellar_scale', 'tinmirror', 'abysslac', 0.08),
    ], fabric='cloth.quilted.channel')
    gamb_slv_p = P('atlasindigo', 0.04, [
        B('bottom', 0.0, 0.040, 'awayo_stripe', 'saffron', 'abysslac', 0.045),
    ], [PN(0.0, 1.0, 'diamond_quilt', 'saffron', 'atlasindigo', 0.09)], fabric='cloth.quilted.channel')
    burn_w = P('saffron', 0.04, [
        B('bottom', 0.0, 0.032, 'awayo_stripe', 'abysslac', 'atlasindigo', 0.05),
        B('top', 0.0, 0.018, 'solid', 'gold'),
    ], fabric=WOOL)
    sash_w = P('abysslac', 0.04, [B('top', 0.0, 0.012, 'solid', 'gold')],
               [PN(0.0, 1.0, 'awayo_stripe', 'saffron', 'liikofiteal', 0.05)], fabric=WOOL)
    pauld_w = P('gold', 0.02, [B('bottom', 0.0, 0.024, 'solid', 'abysslac')],
                [PN(0.0, 1.0, 'zellij_star', 'tinmirror', 'gold', 0.06)], fabric='metal.gold')

    trunk = torso_tube(gid_t + '_gambeson_cuirass', TOP - 0.004, KNEE - 0.045, 0.020, warden_uncu_p,
                       n=48, rows=21, hang_from=WAIST - 0.02, flare=0.10,
                       group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    slvs = _tab_sleeves(gid_t, 'wrist', 0.017, gamb_slv_p, ease_end=0.0085, rows=11)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    shawl = _tab_proud_shawl(gid_t + '_burnous_mantle', 0.096, burn_w, [trunk], drop=0.086)
    belt_pt = _tab_proud_belt(gid_t + '_sash', WAIST - 0.038, WAIST + 0.034, sash_w, [trunk], clearance=0.0094)
    parts_t = [
        trunk,
        stand_collar(gid_t, gilt_p, high=0.032),
        shawl,
        *slvs,
        belt_pt,
    ]
    for sd_p in (L, R):
        parts_t.append(_tab_proud_pauldron(f'{gid_t}_star_pauldron_{sd_p[0]}', sd_p, pauld_w, [trunk, shawl, *slvs], reach=0.35, ease=0.025))
    pec_c = _snap_on_part([trunk, shawl], chest_front(CHEST + 0.030, 0.028, x=0.0), FRONT, offset=0.003)
    parts_t.extend(_eight_star_boss(
        gid_t + '_chest_boss', pec_c,
        FRONT, np.array([1.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0]), 0.048, tin_p, gilt_p,
    ))
    parts_t.extend(_koummya_hip(gid_t, belt_pt, WAIST, gilt_p, tin_p, side_sgn=-1.0))
    parts_t.append(_chuspa_pouch(gid_t, belt_pt, WAIST, 0.70 * math.pi, sash_w))
    entries.append(_tab_assemble(
        gid_t, 'Lac-Red & Tin-Mirror Chakana Lamellar Cuirass', 'torso', 'tabisti', parts_t,
    ))

    # 15.3 Gloves: Tin-splint rubberized cliff-champion gauntlets (`+7.2 mm` cuff over tapered `0.0085` sleeve)
    gid_g = f'tab_{sex}_pc_warden_gauntlets'
    entries.append(_tab_assemble(
        gid_g, 'Tin-Splint & Vulcanized Rubber Champion Gauntlets', 'gloves', 'tabisti',
        _cuff_palm_gloves(gid_g, lam_p, P('soot', 0.04, fabric='rubber.tyre'), f0=0.55),
    ))

    # 15.4 Legs: Quilted combat breeches tapered cleanly into champion boots
    gid_l = f'tab_{sex}_pc_warden_greaves'
    gr_p = P('atlasindigo', 0.04, [
        B('bottom', 0.0, 0.065, 'lamellar_scale', 'tinmirror', 'abysslac', 0.045),
        B('top', 0.0, 0.040, 'chakana_red', 'gold', 'abysslac', 0.05),
    ], [PN(0.0, 1.0, 'diamond_quilt', 'saffron', 'atlasindigo', 0.09)], fabric='cloth.quilted.channel')
    entries.append(_tab_assemble(
        gid_l, 'Quilted Saffron-Indigo & Chakana Lamellar Greave-Breeches', 'legs', 'tabisti',
        trousers(gid_l, gr_p, ease=0.018, ease_end=0.011, cuff=ANKLE + 0.06),
        legged=True,
    ))

    # 15.5 Feet: Vulcanized rubber-lug mountain champion boots (`Gate 7B` snug collar)
    gid_f = f'tab_{sex}_pc_warden_boots'
    entries.append(_tab_assemble(
        gid_f, 'Rubber-Lugged & Lacquer-Greaved Cliff-Champion Boots', 'feet', 'tabisti',
        boots(gid_f, P('soot', 0.05, fabric='rubber.tyre'),
              P('abysslac', 0.03, [B('top', 0.0, 0.045, 'lamellar_scale', 'tinmirror', 'gold', 0.04)], fabric='leather.polished'),
              top=0.54, wraps=3, wrap_paint=P('saffron', 0.04, fabric=WOOL), ease_top=0.024),
    ))

    # 15.6 Back: Yaz (ⵣ) star-buckler & twin cliff-javelins on `_dorsal_pad` (zero `pack_straps`)
    gid_b = f'tab_{sex}_pc_warden_buckler'
    bp, dpad = _dorsal_pad(gid_b, P('leather', 0.03, fabric='leather.polished'), z_offset=-0.015, size=(0.20, 0.044, 0.24), clearance=0.055)
    bc_w = bp + np.array([0.0, 0.040, 0.015])
    raw_b = [
        dpad,
        rosette(gid_b + '_champion_buckler', bc_w, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.192,
                P('abysslac', 0.03, [B('top', 0.0, 0.032, 'solid', 'gold'),
                                     B('bottom', 0.0, 0.032, 'chakana_red', 'tinmirror', 'atlasindigo', 0.045)],
                  fabric='metal.tin.patchwork'),
                n=22, thick=0.018, rigid_joint='Spine2'),
    ]
    for sd_j, tg_j in ((-1.0, 'R'), (1.0, 'L')):
        raw_b.append(horn(f'{gid_b}_cliff_jav_{tg_j}',
                          [bc_w + np.array([sd_j * 0.105, -0.006, -0.20]),
                           bc_w + np.array([sd_j * 0.130, -0.006, 0.26])],
                          0.009, 0.005, P('gold', 0.02, [B('bottom', 0.0, 0.12, 'solid', 'abysslac')], fabric='metal.bronze'),
                          n=8, rows=7, rigid_joint='Spine2'))
    raw_b.extend(_eight_star_boss(gid_b + '_star', bc_w + BACK_DIR * 0.016, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                                  np.array([0.0, 0.0, 1.0]), 0.095, tin_p, gilt_p, rigid_joint='Spine2'))
    raw_b.extend(_yaz_emblem(gid_b, bc_w + BACK_DIR * 0.024, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                             np.array([0.0, 0.0, 1.0]), 0.054, gilt_p, rigid_joint='Spine2'))
    entries.append(_tab_assemble(
        gid_b, 'Cliff-Champion Yaz & Tin-Mirror Star Buckler', 'back', 'tabisti', _mark_rigid_dorsal(raw_b),
    ))
    return entries


def build_tabisti_abyss_altar_for_sex(sex, body_id):
    """Build Tiers 9–15 (`84` pieces across M+F) for `sex` (`'m'` or `'f'`)."""
    out = []
    out.extend(_build_lizard_lancer(sex, body_id))
    out.extend(_build_altar_priest(sex, body_id))
    out.extend(_build_salt_oracle(sex, body_id))
    out.extend(_build_verge_mayor(sex, body_id))
    out.extend(_build_headman(sex, body_id))
    out.extend(_build_pc_azure_emir(sex, body_id))
    out.extend(_build_pc_scarp_warden(sex, body_id))
    return out
