"""Dasri Wardrobe Part 2 (`dasri_confederacy`): Martial Units, Clergy & Oracles, Nobles & PC Hero (Tiers 9–16).

Builds 100% procedural male (`mpfb_male`, `dsr_m_*`) and female (`mpfb_female`, `dsr_f_*`) pieces for:
9.  `dune_raider`          — N1 Shade Dune Raider / Ndee-Bisht Lancer
10. `canyon_warden`        — Shade Canyon Guard & Khafara Escort
11. `horse_outrider`       — Wahat al-Shamal Steppe-Horse Outrider
12. `aquifer_warden`       — Warden of the Deep Aquifer (Shade Waterfall Shrine)
13. `oracle`               — Gaan-Horned Desert Spirit-Dancer & Sand-Oracle
14. `jabal_syndic`         — Jabal Mafraj Tower-Syndic / Qamariya Emir
15. `patriarch`            — Majlis Paramount Shaykh of the Horns
16. `pc_mezcalero_corsair` — Crimson Bisht & Buckskin Desert-Stalker (100% Procedural PC Hero)
"""
import math
import numpy as np

from .. import core
from ..core import (
    Part, FRONT, set_body, spine_at, head_frame, chest_front,
)
from ..paint import P, B, PN, COTTON, WOOL
from ..types.torso import torso_tube, stand_collar
from ..types.limbs import trousers
from ..types.headgear import sculpted_faceplate, tower_hat, crown_band, horn
from ..types.accoutrements import blob, tube, rosette
from .dasri_common import (
    BACK_DIR, dasri_assemble, snap_on_part, pre_expand_trunk_for_sleeves,
    dasri_sleeves, dasri_occipital_dome, dasri_safe_hood,
    dasri_proud_collar_yoke, dasri_proud_crossed_sash, dasri_proud_belt,
    dasri_proud_pauldrons, dasri_proud_chest_chain,
    dorsal_pad, mark_rigid_dorsal, dasri_proud_back_cape,
    ndee_boots, jambiya_daggers, hirz_amulet_box,
    apache_war_headband, keffiyeh_iqal_head,
    apache_warshirt_yoke, breechclout_sirwal, dasri_bracers,
)


# ===========================================================================================================
# 9. DUNE RAIDER: N1 Shade Dune Raider / Ndee-Bisht Lancer (`dune_raider`)
# ===========================================================================================================
def _build_dune_raider(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    entries = []

    # HEAD: Concho-studded crimson Apache war-headband + black lower-face raid litham veil (ch=False, cf=True)
    gid_h = f'dsr_{sex}_raider_headband'
    band_p = P('dragoncrimson', 0.04, [
        B('top', 0.0, 0.006, 'solid', 'silver'),
        B('bottom', 0.0, 0.006, 'solid', 'silver'),
    ], [PN(0.0, 1.0, 'buckskin_concho', 'oasisturq', 'dragoncrimson', 0.06)], fabric=COTTON)
    concho_p = P('silver', 0.02, [B('top', 0.0, 0.006, 'solid', 'oasisturq')], fabric='metal.iron')
    lith_p = P('goatblack', 0.05, [
        B('top', 0.0, 0.012, 'solid', 'dragoncrimson'),
        B('bottom', 0.0, 0.018, 'sadu_band', 'dragoncrimson', 'goatblack', 0.04),
    ], fabric='cloth.tent.black')
    parts_h = apache_war_headband(gid_h, band_p, concho_paint=concho_p, n_conchos=7,
                                  knot_tails=True, litham_paint=lith_p)
    entries.append(dasri_assemble(gid_h, 'Concho Crimson War-Headband & Black Raid Litham', 'head', 'dasri', parts_h,
                                  covers_hair=False, covers_face=True))

    # TORSO: Closed rawhide-and-brass lamellar war-shirt (`WAIST - 0.058`) + ONE unified proud aba/buckskin yoke
    gid_t = f'dsr_{sex}_raider_cuirass'
    shirt_p = P('smokebuck', 0.06, [
        B('bottom', 0.0, 0.045, 'buckskin_concho', 'silver', 'smokebuck', 0.055),
    ], [
        PN(0.32, 0.68, 'lorica_lames', 'nahhascopper', 'smokebuck', 0.16, down=0.52),
        PN(0.0, 0.32, 'bone_lamellar', 'nahhascopper', 'goatblack', 0.16, down=0.46),
        PN(0.68, 1.0, 'bone_lamellar', 'nahhascopper', 'goatblack', 0.16, down=0.46),
    ], fabric='leather.buckskin')
    rd_shirt = torso_tube(gid_t + '_cuirass_shirt', TOP + 0.010, WAIST - 0.058, 0.024, shirt_p,
                          ease_bottom=0.019, n=46, rows=16, hull_from=CHEST + 0.02)
    rd_shirt.cloth = None

    sl_p = P('smokebuck', 0.06, [
        B('bottom', 0.0, 0.045, 'lorica_lames', 'nahhascopper', 'goatblack', 0.045),
    ], fabric='leather.buckskin')
    slvs = dasri_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.0088, rows=11)
    pre_expand_trunk_for_sleeves(rd_shirt, slvs)

    col = stand_collar(gid_t, P('goatblack', 0.04, [B('top', 0.0, 0.010, 'solid', 'dragoncrimson')], fabric='cloth.tent.black'),
                       high=0.030)
    yoke_p = P('goatblack', 0.05, [
        B('top', 0.0, 0.018, 'solid', 'dragoncrimson'),
        B('bottom', 0.0, 0.036, 'buckskin_concho', 'oasisturq', 'smokebuck', 0.05),
    ], [PN(0.0, 1.0, 'sadu_apache_chevron', 'dragoncrimson', 'goatblack', 0.08)], fabric='cloth.tent.black')
    yoke = apache_warshirt_yoke(gid_t, yoke_p, [rd_shirt], drop=0.100, v_point=0.022, clearance=0.0098)

    belt_p = P('goatblack', 0.05, [], [
        PN(0.0, 1.0, 'buckskin_concho', 'silver', 'goatblack', 0.055),
    ], fabric='leather.polished')
    belt = dasri_proud_belt(gid_t + '_belt', WAIST - 0.042, WAIST + 0.032, belt_p, [rd_shirt], clearance=0.0094)
    daggers = jambiya_daggers(
        gid_t, WAIST - 0.002, [belt, rd_shirt],
        hilt_paint=P('silver', 0.02, [B('top', 0.0, 0.012, 'solid', 'oasisturq')], fabric='metal.iron'),
        scabbard_paint=P('nahhascopper', 0.02, [B('bottom', 0.0, 0.022, 'solid', 'silver')], fabric='metal.bronze'),
        twin=True,
    )
    c_hip = spine_at(WAIST - 0.030)
    d_can = np.array([0.85, -0.52, 0.0]) / np.linalg.norm([0.85, -0.52, 0.0])
    p_can, can_out = snap_on_part(belt, c_hip + d_can * 0.19, out_push=0.013)
    canteen = blob(gid_t + '_mezcal_canteen', p_can, (0.062, 0.040, 0.078),
                   P('nahhascopper', 0.02, [B('top', 0.0, 0.016, 'solid', 'oasisturq')], fabric='metal.bronze'),
                   n=12, rows=5, out=can_out, role='trinket')
    canteen.no_conform = True
    entries.append(dasri_assemble(gid_t, 'Dune Raider Rawhide-Lamellar War-Shirt & Black Aba', 'torso', 'dasri',
                                  [rd_shirt, slvs, col, yoke, belt, daggers, canteen]))

    # GLOVES: Studded rawhide & brass-splint lancer bracers (`+6.8 mm` proud of tapered sleeves)
    gid_g = f'dsr_{sex}_raider_bracers'
    br_p = P('leather', 0.05, [
        B('top', 0.0, 0.016, 'solid', 'nahhascopper'),
        B('bottom', 0.0, 0.016, 'solid', 'nahhascopper'),
    ], [PN(0.0, 1.0, 'lorica_lames', 'nahhascopper', 'goatblack', 0.05)], fabric='leather.polished')
    entries.append(dasri_assemble(gid_g, 'Dune Raider Brass-Splint Lancer Bracers', 'gloves', 'dasri',
                                  dasri_bracers(gid_g, br_p, palm_paint=None, concho_paint=concho_p, f0=0.52),
                                  bare_fingers=True))

    # LEGS: Beaded breechclout sirwal
    gid_l = f'dsr_{sex}_raider_sirwal'
    sir_p = P('goatblack', 0.05, [
        B('bottom', 0.0, 0.045, 'sadu_apache_chevron', 'dragoncrimson', 'goatblack', 0.045),
    ], fabric=COTTON)
    clout_p = P('dragoncrimson', 0.05, [
        B('bottom', 0.0, 0.045, 'buckskin_concho', 'silver', 'smokebuck', 0.05),
    ], [PN(0.0, 1.0, 'sadu_apache_chevron', 'oasisturq', 'dragoncrimson', 0.08)], fabric='leather.buckskin')
    entries.append(dasri_assemble(gid_l, 'Dune Raider Beaded Breechclout & Raid Sirwal', 'legs', 'dasri',
                                  breechclout_sirwal(gid_l, sir_p, clout_p), legged=True))

    # FEET: Turquoise-concho ndee boots
    gid_f = f'dsr_{sex}_raider_boots'
    boot_p = P('smokebuck', 0.06, [B('bottom', 0.0, 0.018, 'solid', 'goatblack')], fabric='leather.buckskin')
    cuff_p = P('goatblack', 0.05, [
        B('bottom', 0.0, 0.028, 'buckskin_concho', 'oasisturq', 'goatblack', 0.045),
        B('top', 0.0, 0.012, 'solid', 'dragoncrimson'),
    ], fabric='leather.buckskin')
    entries.append(dasri_assemble(gid_f, 'Turquoise-Concho Dune Raider Ndee Boots', 'feet', 'dasri',
                                  ndee_boots(gid_f, boot_p, cuff_paint=cuff_p, top=0.82, upturned=True, concho_paint=concho_p)))

    # BACK: Painted horned-sun Apache rawhide shield & 3-javelin quiver on `_dorsal_pad` (NO `pack_straps`!)
    gid_b = f'dsr_{sex}_raider_buckler'
    bp, dpad = dorsal_pad(gid_b, P('smokebuck', 0.05, fabric='leather.buckskin'), z_offset=-0.010, size=(0.20, 0.044, 0.24), clearance=0.055)
    sh_c = bp + np.array([0.0, 0.042, 0.0])
    shield_p = P('smokebuck', 0.05, [
        B('bottom', 0.0, 0.022, 'solid', 'dragoncrimson'),
    ], [PN(0.0, 1.0, 'horned_sun_shield', 'nahhascopper', 'smokebuck', 0.22)], fabric='leather.buckskin')
    buckler = rosette(gid_b + '_rawhide_buckler', sh_c, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                      0.190, shield_p, n=24, thick=0.018, rigid_joint='Spine2')
    q_bot = sh_c + np.array([-0.080, 0.022, -0.14])
    q_top = sh_c + np.array([0.090, 0.022, 0.14])
    quiver = tube(gid_b + '_quiver', [q_bot, q_top], 0.030,
                  P('smokebuck', 0.05, [B('top', 0.0, 0.028, 'sadu_apache_chevron', 'dragoncrimson', 'goatblack', 0.04),
                                        B('bottom', 0.0, 0.022, 'solid', 'nahhascopper')], fabric='leather.buckskin'),
                  n=12, rigid_joint='Spine2')
    javs = [
        horn(f'{gid_b}_jav_{ji}', [q_top + np.array([off_j, 0.0, -0.02]), q_top + np.array([off_j + 0.052, 0.004, 0.105])],
             0.006, 0.004, P('maguey', 0.05, [B('top', 0.0, 0.025, 'solid', 'dragoncrimson')]),
             n=6, rows=5, rigid_joint='Spine2')
        for ji, off_j in enumerate((-0.015, 0.0, 0.015))
    ]
    entries.append(dasri_assemble(gid_b, 'Painted Horned-Sun Apache Rawhide Shield & Javelin Quiver', 'back', 'dasri',
                                  mark_rigid_dorsal([dpad, buckler, quiver, javs])))
    return entries


# ===========================================================================================================
# 10. CANYON WARDEN: Shade Canyon Guard & Khafara Escort (`canyon_warden`)
# ===========================================================================================================
def _build_canyon_warden(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE = core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE
    a, b, up, bk, left = head_frame()
    entries = []

    # HEAD: Fluted steel-and-brass kulah helmet w/ integrated occipital mail aventail (`f_brow=0.62`, `f_low=-0.08`)
    gid_h = f'dsr_{sex}_warden_helm'
    steel_mail_p = P('iron', 0.03, [
        B('bottom', 0.0, 0.020, 'solid', 'dragoncrimson'),
        B('bottom', 0.020, 0.095, 'lamellar_scale', 'nahhascopper', 'iron', 0.05),
    ], [PN(0.0, 1.0, 'fluted', 'nahhascopper', 'iron', 0.08)], fabric='metal.iron')
    kef_band_p = P('dragoncrimson', 0.04, [
        B('top', 0.0, 0.008, 'solid', 'nahhascopper'),
        B('bottom', 0.0, 0.008, 'solid', 'jusschalk'),
    ], [PN(0.0, 1.0, 'sadu_apache_chevron', 'jusschalk', 'dragoncrimson', 0.06)], fabric=WOOL)
    kulah = dasri_occipital_dome(gid_h + '_kulah_dome', steel_mail_p, f_brow=0.62, f_low=-0.08, high=1.08, ease=0.018)
    kwrap = crown_band(gid_h + '_keffiyeh_wrap', kef_band_p, f0=0.61, f1=0.75, ease=0.021, flare=0.003, rows=5, n=36)
    parts_h = [kulah, kwrap]

    apex_pt = kulah.P[0].mean(axis=0)
    parts_h.append(horn(gid_h + '_apex_spike', [apex_pt - up * 0.008, apex_pt + up * 0.068], 0.015, 0.003,
                        P('nahhascopper', 0.02, fabric='metal.bronze'), n=8, rows=6, rigid_joint='Head'))
    c_br = a + (b - a) * 0.66
    brow_root, _ = snap_on_part(kwrap, c_br - bk * 0.13, out_push=0.004)
    parts_h.append(rosette(gid_h + '_brow_boss', brow_root, -bk, up, 0.016,
                           P('nahhascopper', 0.02, fabric='metal.bronze'), n=10, thick=0.006, rigid_joint='Head'))
    for sd, tag in ((-1.0, 'R'), (1.0, 'L')):
        r0, _ = snap_on_part(kwrap, brow_root + left * (sd * 0.024), out_push=0.002)
        r1 = r0 + left * (sd * 0.032) + up * 0.042
        r2 = r1 + left * (sd * 0.008) + up * 0.045 + bk * 0.012
        parts_h.append(horn(f'{gid_h}_brow_horn_{tag}', [r0, r1, r2], 0.011, 0.003,
                            P('nahhascopper', 0.02, fabric='metal.bronze'), n=8, rows=7, rigid_joint='Head'))
    entries.append(dasri_assemble(gid_h, 'Shade Canyon Guard Kulah Helm & Mail Aventail', 'head', 'dasri', parts_h,
                                  covers_hair=True, covers_face=False))

    # TORSO: Riveted mail-and-scale cuirass (`KNEE - 0.045` -> `long=True`) + proud pauldrons & Khafara medallion
    gid_t = f'dsr_{sex}_warden_cuirass'
    cuir_p = P('dragoncrimson', 0.04, [
        B('bottom', 0.0, 0.030, 'solid', 'nahhascopper'),
        B('bottom', 0.030, 0.095, 'sadu_apache_chevron', 'jusschalk', 'dragoncrimson', 0.06),
    ], [
        PN(0.0, 1.0, 'lamellar_scale', 'nahhascopper', 'iron', 0.14, down=0.46),
        PN(0.40, 0.60, 'dasri_horns_blazon', 'nahhascopper', 'dragoncrimson', 0.18, down=0.36),
    ], fabric='metal.iron')
    cuirass = torso_tube(gid_t + '_cuirass', TOP + 0.008, KNEE - 0.045, 0.023, cuir_p,
                         n=46, rows=20, hang_from=WAIST - 0.01, flare=0.15,
                         group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    sl_p = P('dragoncrimson', 0.04, [
        B('bottom', 0.0, 0.065, 'lamellar_scale', 'nahhascopper', 'iron', 0.045),
    ], fabric=WOOL)
    slvs = dasri_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.0088, rows=12)
    pre_expand_trunk_for_sleeves(cuirass, slvs)

    col = stand_collar(gid_t, P('nahhascopper', 0.02, [B('top', 0.0, 0.008, 'solid', 'iron')], fabric='metal.bronze'),
                       high=0.024)
    paul_p = P('iron', 0.03, [
        B('bottom', 0.0, 0.022, 'solid', 'nahhascopper'),
        B('top', 0.0, 0.016, 'solid', 'dragoncrimson'),
    ], [PN(0.0, 1.0, 'lorica_lames', 'nahhascopper', 'iron', 0.06)], fabric='metal.iron')
    pauldrons = dasri_proud_pauldrons(gid_t, paul_p, [cuirass] + slvs, reach=0.34, clearance=0.0085)

    p_med, med_out = snap_on_part(cuirass, chest_front(CHEST + 0.01, 0.034, x=0.0), out_push=0.006)
    med = rosette(gid_t + '_khafara_medallion', p_med, med_out, np.array([1.0, 0.0, 0.0]), 0.032,
                  P('nahhascopper', 0.02, [], [PN(0.0, 1.0, 'dasri_horns_blazon', 'rabbitgold', 'nahhascopper', 0.06)], fabric='metal.bronze'),
                  n=14, thick=0.009, rigid_joint='Spine2')
    med.no_conform = True

    belt_p = P('iron', 0.03, [
        B('top', 0.0, 0.010, 'solid', 'nahhascopper'),
        B('bottom', 0.0, 0.010, 'solid', 'nahhascopper'),
    ], fabric='metal.iron')
    belt = dasri_proud_belt(gid_t + '_belt', WAIST - 0.040, WAIST + 0.034, belt_p, [cuirass], clearance=0.0094)
    daggers = jambiya_daggers(
        gid_t, WAIST - 0.002, [belt, cuirass],
        hilt_paint=P('nahhascopper', 0.02, fabric='metal.bronze'),
        scabbard_paint=P('iron', 0.03, [B('bottom', 0.0, 0.024, 'solid', 'nahhascopper')], fabric='metal.iron'),
    )
    entries.append(dasri_assemble(gid_t, 'Shade Canyon Guard Scale Cuirass & Khafara Surcoat', 'torso', 'dasri',
                                  [cuirass, slvs, col, pauldrons, med, belt, daggers]))

    # GLOVES: Brass-splint bazuband gauntlets (sealed full gauntlets expanded `+7.2 mm`)
    gid_g = f'dsr_{sex}_warden_gauntlets'
    gaunt_p = P('iron', 0.03, [
        B('top', 0.0, 0.018, 'solid', 'nahhascopper'),
        B('bottom', 0.0, 0.016, 'solid', 'nahhascopper'),
    ], [PN(0.0, 1.0, 'fluted', 'nahhascopper', 'iron', 0.045)], fabric='metal.iron')
    entries.append(dasri_assemble(gid_g, 'Shade Canyon Guard Brass-Splint Gauntlets', 'gloves', 'dasri',
                                  dasri_bracers(gid_g, gaunt_p, palm_paint=P('leather', 0.05, fabric='leather.polished'), f0=0.50)))

    # LEGS: Armored scale-banded crimson/black guard breeches
    gid_l = f'dsr_{sex}_warden_tassets'
    br_p = P('goatblack', 0.05, [
        B('bottom', 0.0, 0.045, 'solid', 'dragoncrimson'),
        B('top', 0.10, 0.34, 'lorica_lames', 'nahhascopper', 'iron', 0.06),
    ], fabric=WOOL)
    entries.append(dasri_assemble(gid_l, 'Shade Canyon Guard Scale-Banded Breeches', 'legs', 'dasri',
                                  trousers(gid_l, br_p, ease=0.009, ease_end=0.009, bag=0.0), legged=True))

    # FEET: Brass-greaved canyon-guard boots
    gid_f = f'dsr_{sex}_warden_greaves'
    boot_p = P('iron', 0.03, [
        B('bottom', 0.0, 0.020, 'solid', 'nahhascopper'),
    ], [PN(0.25, 0.75, 'fluted', 'nahhascopper', 'iron', 0.05)], fabric='metal.iron')
    cuff_p = P('nahhascopper', 0.02, [B('bottom', 0.0, 0.020, 'solid', 'dragoncrimson')], fabric='metal.bronze')
    entries.append(dasri_assemble(gid_f, 'Shade Canyon Guard Brass-Greaved Boots', 'feet', 'dasri',
                                  ndee_boots(gid_f, boot_p, cuff_paint=cuff_p, top=0.78, upturned=True)))

    # BACK: Posterior-sweeping `_proud_back_cape` (`+85 mm` behind glutes at `CROTCH`) + dorsal scimitar scabbard
    gid_b = f'dsr_{sex}_warden_cape'
    cape_p = P('dragoncrimson', 0.05, [
        B('top', 0.0, 0.025, 'solid', 'nahhascopper'),
        B('bottom', 0.0, 0.085, 'sadu_apache_chevron', 'jusschalk', 'goatblack', 0.06),
    ], [
        PN(0.20, 0.80, 'dasri_horns_blazon', 'nahhascopper', 'dragoncrimson', 0.24),
    ], fabric=WOOL)
    sadu_cape = dasri_proud_back_cape(gid_b + '_sadu_cape', KNEE - 0.045, cape_p, [cuirass, belt])

    # Conform dorsal scabbard `+14 mm` behind upper-back cape rows (`0 mm` clip into cape, `< 18 mm` float, Gate 5F clean!)
    sc_pts = []
    cape_v = sadu_cape.P.reshape(-1, 3)
    for u_s in np.linspace(0.0, 1.0, 5):
        x_s = 0.072 * (1.0 - 2.0 * u_s)
        z_s = (CHEST + 0.06) * (1.0 - u_s) + (WAIST + 0.07) * u_s
        near_c = cape_v[(np.abs(cape_v[:, 0] - x_s) <= 0.032) & (np.abs(cape_v[:, 2] - z_s) <= 0.032)]
        y_c = float(near_c[:, 1].max()) if len(near_c) else float(sadu_cape.P[3, sadu_cape.P.shape[1] // 2, 1])
        sc_pts.append(np.array([x_s, y_c + 0.015, z_s]))
    scab = horn(gid_b + '_scimitar_scabbard', sc_pts, 0.016, 0.010,
                P('goatblack', 0.04, [B('top', 0.0, 0.04, 'solid', 'nahhascopper'),
                                      B('bottom', 0.0, 0.04, 'solid', 'nahhascopper')], fabric='leather.polished'),
                n=10, rows=9, rigid_joint='Spine2')
    scab.no_conform = True
    scab.role = 'drape'
    entries.append(dasri_assemble(gid_b, 'Shade Canyon Guard Sadu Cape & Dorsal Scabbard', 'back', 'dasri',
                                  [sadu_cape, scab]))
    return entries


# ===========================================================================================================
# 11. HORSE OUTRIDER: Wahat al-Shamal Steppe-Horse Outrider (`horse_outrider`)
# ===========================================================================================================
def _build_horse_outrider(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE = core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE
    entries = []

    # HEAD: Indigo/gold Apache headband w/ upright hawk-feather temple plume (ch=False, cf=False)
    gid_h = f'dsr_{sex}_outrider_headband'
    band_p = P('ebadindigo', 0.04, [
        B('top', 0.0, 0.006, 'solid', 'rabbitgold'),
        B('bottom', 0.0, 0.006, 'solid', 'rabbitgold'),
    ], [PN(0.0, 1.0, 'sadu_apache_chevron', 'rabbitgold', 'ebadindigo', 0.06)], fabric=WOOL)
    concho_p = P('silver', 0.02, [B('top', 0.0, 0.006, 'solid', 'oasisturq')], fabric='metal.iron')
    feather_p = P('jusschalk', 0.04, [
        B('top', 0.0, 0.045, 'stripes', 'goatblack', 'jusschalk', 0.025),
        B('bottom', 0.0, 0.025, 'solid', 'rabbitgold'),
    ])
    parts_h = apache_war_headband(gid_h, band_p, concho_paint=concho_p, feather_paint=feather_p,
                                  n_conchos=5, knot_tails=True)
    entries.append(dasri_assemble(gid_h, 'Steppe-Horse Outrider Hawk-Plume Headband', 'head', 'dasri', parts_h,
                                  covers_hair=False, covers_face=False))

    # TORSO: Asymmetric buckskin-and-indigo cavalry coat (`KNEE - 0.045` -> `long=True`) + proud yoke & cartridge baldric
    gid_t = f'dsr_{sex}_outrider_coat'
    coat_p = P('ebadindigo', 0.05, [
        B('top', 0.0, 0.020, 'solid', 'rabbitgold'),
        B('bottom', 0.0, 0.040, 'buckskin_concho', 'oasisturq', 'smokebuck', 0.055),
    ], [
        PN(0.0, 0.48, 'solid', 'smokebuck', 'ebadindigo', 1.0),
        PN(0.46, 0.51, 'sadu_apache_chevron', 'rabbitgold', 'ebadindigo', 0.08),
    ], fabric=WOOL)
    coat = torso_tube(gid_t + '_cavalry_coat', TOP + 0.008, KNEE - 0.045, 0.023, coat_p,
                      n=46, rows=20, hang_from=WAIST - 0.02, flare=0.13 if sex == 'f' else 0.11,
                      group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    sl_p = P('smokebuck', 0.06, [
        B('bottom', 0.0, 0.045, 'sadu_apache_chevron', 'rabbitgold', 'ebadindigo', 0.045),
    ], fabric='leather.buckskin')
    slvs = dasri_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.0088, rows=12)
    pre_expand_trunk_for_sleeves(coat, slvs)

    col = stand_collar(gid_t, P('rabbitgold', 0.04, [B('top', 0.0, 0.010, 'solid', 'oasisturq')], fabric=WOOL),
                       high=0.032)
    f_sh = P('smokebuck', 0.06, [
        B('top', 0.0, 0.014, 'solid', 'rabbitgold'),
        B('bottom', 0.0, 0.026, 'buckskin_concho', 'oasisturq', 'smokebuck', 0.045),
    ], fabric='leather.buckskin')
    yoke = dasri_proud_collar_yoke(gid_t + '_buck_yoke', 0.112, f_sh, [coat], drop=0.082, clearance=0.0094)

    baldric = dasri_proud_crossed_sash(
        gid_t + '_baldric',
        P('smokebuck', 0.05, [B('top', 0.0, 0.008, 'solid', 'brass'),
                              B('bottom', 0.0, 0.008, 'solid', 'brass')], fabric='leather.buckskin'),
        [coat, yoke], width=0.048, clearance=0.0078,
    )
    carts = []
    for idx, (zf, xf) in enumerate(((CHEST + 0.025, 0.052), (CHEST - 0.012, 0.015), (CHEST - 0.048, -0.022))):
        pc, _ = snap_on_part([baldric, coat], chest_front(zf, 0.038, x=xf), out_push=0.007)
        ct = tube(f'{gid_t}_cartridge_{idx}',
                  [pc - np.array([0.0, 0.0, 0.020]), pc + np.array([0.0, 0.0, 0.020])],
                  0.0085, P('brass', 0.02, [B('top', 0.0, 0.010, 'solid', 'dragoncrimson')], fabric='metal.gold'),
                  n=8, rigid_joint='Spine2')
        ct.no_conform = True
        carts.append(ct)

    belt_p = P('leather', 0.05, [], [PN(0.0, 1.0, 'buckskin_concho', 'silver', 'leather', 0.055)], fabric='leather.polished')
    belt = dasri_proud_belt(gid_t + '_belt', WAIST - 0.038, WAIST + 0.032, belt_p, [coat, baldric], clearance=0.0082)
    daggers = jambiya_daggers(gid_t, WAIST - 0.002, [belt, coat])
    c_hip = spine_at(WAIST - 0.030)
    d_sp = np.array([0.85, -0.52, 0.0]) / np.linalg.norm([0.85, -0.52, 0.0])
    p_sp, _ = snap_on_part(belt, c_hip + d_sp * 0.19, out_push=0.012)
    spy = tube(gid_t + '_spyglass', [p_sp + np.array([0.0, 0.0, 0.042]), p_sp - np.array([0.0, 0.0, 0.042])],
               0.014, P('brass', 0.02, [B('top', 0.0, 0.016, 'solid', 'oasisturq'),
                                        B('bottom', 0.0, 0.016, 'solid', 'leather')], fabric='metal.gold'),
               n=10, rigid_joint='Spine1')
    spy.no_conform = True
    entries.append(dasri_assemble(gid_t, 'Wahat al-Shamal Asymmetric Cavalry Coat & Spyglass Baldric', 'torso', 'dasri',
                                  [coat, slvs, col, yoke, baldric, carts, belt, daggers, spy]))

    # GLOVES: Horse-archer thumb-ringed bracers (`+6.8 mm` proud of tapered sleeves)
    gid_g = f'dsr_{sex}_outrider_bracers'
    br_p = P('smokebuck', 0.05, [
        B('top', 0.0, 0.014, 'solid', 'rabbitgold'),
        B('bottom', 0.0, 0.014, 'solid', 'oasisturq'),
    ], fabric='leather.buckskin')
    entries.append(dasri_assemble(gid_g, 'Outrider Buckskin & Turquoise Archer Bracers', 'gloves', 'dasri',
                                  dasri_bracers(gid_g, br_p, palm_paint=P('ebadindigo', 0.04, fabric='leather.buckskin'),
                                                concho_paint=concho_p, f0=0.52),
                                  bare_fingers=True))

    # LEGS: Buckskin-reinforced indigo riding breeches
    gid_l = f'dsr_{sex}_outrider_breeches'
    br_l_p = P('ebadindigo', 0.05, [
        B('bottom', 0.0, 0.040, 'solid', 'rabbitgold'),
    ], [
        PN(0.35, 0.65, 'solid', 'smokebuck', 'ebadindigo', 1.0),
    ], fabric=WOOL)
    entries.append(dasri_assemble(gid_l, 'Buckskin-Reinforced Cavalry Breeches', 'legs', 'dasri',
                                  trousers(gid_l, br_l_p, ease=0.011, ease_end=0.009, bag=0.004), legged=True))

    # FEET: High-cuff horseman ndee riding boots
    gid_f = f'dsr_{sex}_outrider_boots'
    boot_p = P('smokebuck', 0.06, [B('bottom', 0.0, 0.018, 'solid', 'rabbitgold')], fabric='leather.buckskin')
    cuff_p = P('ebadindigo', 0.05, [
        B('bottom', 0.0, 0.026, 'buckskin_concho', 'oasisturq', 'smokebuck', 0.045),
        B('top', 0.0, 0.012, 'solid', 'rabbitgold'),
    ], fabric='leather.buckskin')
    entries.append(dasri_assemble(gid_f, 'High-Cuff Horseman Ndee Riding Boots', 'feet', 'dasri',
                                  ndee_boots(gid_f, boot_p, cuff_paint=cuff_p, top=0.84, upturned=True, concho_paint=concho_p)))

    # BACK: Tooled buckskin bow/carbine quiver & rolled sadu saddle-blanket on `_dorsal_pad` (NO `pack_straps`!)
    gid_b = f'dsr_{sex}_outrider_quiver'
    bp, dpad = dorsal_pad(gid_b, P('smokebuck', 0.05, fabric='leather.buckskin'), z_offset=-0.015, size=(0.22, 0.046, 0.27), clearance=0.055)
    pk_c = bp + np.array([0.0, 0.048, 0.0])
    case_p = P('smokebuck', 0.05, [
        B('top', 0.0, 0.032, 'sadu_apache_chevron', 'rabbitgold', 'ebadindigo', 0.045),
        B('bottom', 0.0, 0.024, 'solid', 'brass'),
    ], [PN(0.0, 1.0, 'buckskin_concho', 'silver', 'smokebuck', 0.08)], fabric='leather.buckskin')
    qcase = tube(gid_b + '_bow_carbine_case',
                 [pk_c + np.array([-0.085, 0.008, -0.14]), pk_c + np.array([0.080, 0.014, 0.14])],
                 0.040, case_p, n=14, rigid_joint='Spine2')
    broll = tube(gid_b + '_sadu_blanket_roll',
                 [pk_c + np.array([-0.125, 0.012, -0.125]), pk_c + np.array([0.125, 0.012, -0.125])],
                 0.036, P('ebadindigo', 0.05, [], [PN(0.0, 1.0, 'sadu_apache_chevron', 'rabbitgold', 'dragoncrimson', 0.07)], fabric=WOOL),
                 n=12, rigid_joint='Spine2')
    entries.append(dasri_assemble(gid_b, 'Outrider Bow-Carbine Quiver & Rolled Sadu Blanket', 'back', 'dasri',
                                  mark_rigid_dorsal([dpad, qcase, broll])))
    return entries


# ===========================================================================================================
# 12. AQUIFER WARDEN: Warden of the Deep Aquifer (`aquifer_warden`)
# ===========================================================================================================
def _build_aquifer_warden(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, ANKLE = core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.ANKLE
    entries = []

    # HEAD: Draped travertine-white & oasis-turquoise hood w/ silver ibex-horn circlet (ch=True, cf=False)
    gid_h = f'dsr_{sex}_aquifer_hood'
    hood_p = P('jusschalk', 0.03, [
        B('bottom', 0.0, 0.040, 'hirz_filigree', 'silver', 'oasisturq', 0.06),
    ], [
        PN(0.35, 0.65, 'wave', 'oasisturq', 'jusschalk', 0.08),
    ], fabric='cloth.silk')
    circ_p = P('silver', 0.02, [B('top', 0.0, 0.008, 'solid', 'oasisturq')], fabric='metal.iron')
    silver_horn_p = P('silver', 0.02, [
        B('bottom', 0.0, 0.022, 'solid', 'oasisturq'),
    ], [PN(0.0, 1.0, 'stripes', 'oasisturq', 'silver', 0.03)], fabric='metal.iron')
    parts_h = keffiyeh_iqal_head(gid_h, hood_p, iqal_paint=circ_p, brow_hirz=True, ibex_horns_paint=silver_horn_p)
    entries.append(dasri_assemble(gid_h, 'Deep Aquifer Travertine Hood & Silver Ibex Circlet', 'head', 'dasri', parts_h,
                                  covers_hair=True, covers_face=False))

    # TORSO: Ankle-sweeping pleated robe + proud turquoise-silver cascade pectoral & 5 hirz scroll-tubes
    gid_t = f'dsr_{sex}_aquifer_robe'
    robe_p = P('jusschalk', 0.03, [
        B('top', 0.0, 0.022, 'solid', 'oasisturq'),
        B('bottom', 0.0, 0.028, 'solid', 'silver'),
        B('bottom', 0.028, 0.115, 'hirz_filigree', 'silver', 'oasisturq', 0.07),
    ], [
        PN(0.10, 0.38, 'pleated_kilt', 'oasisturq', 'jusschalk', 0.18),
        PN(0.62, 0.90, 'pleated_kilt', 'oasisturq', 'jusschalk', 0.18),
        PN(0.38, 0.62, 'wave', 'oasisturq', 'jusschalk', 0.14),
    ], fabric='cloth.silk')
    robe = torso_tube(gid_t + '_robe', TOP + 0.008, ANKLE + 0.06, 0.022, robe_p,
                      n=50, rows=24, hang_from=WAIST - 0.01, flare=0.17,
                      group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    sl_p = P('jusschalk', 0.03, [
        B('bottom', 0.0, 0.025, 'solid', 'silver'),
        B('bottom', 0.025, 0.085, 'hirz_filigree', 'silver', 'oasisturq', 0.05),
    ], fabric='cloth.silk')
    slvs = dasri_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.0088, rows=12)
    pre_expand_trunk_for_sleeves(robe, slvs)

    col = stand_collar(gid_t, P('silver', 0.02, [B('top', 0.0, 0.010, 'solid', 'oasisturq')], fabric='metal.iron'),
                       high=0.032)
    pect_p = P('oasisturq', 0.02, [
        B('bottom', 0.0, 0.024, 'hirz_filigree', 'silver', 'oasisturq', 0.05),
        B('top', 0.0, 0.014, 'solid', 'silver'),
    ], fabric='metal.iron')
    pectoral = dasri_proud_collar_yoke(gid_t + '_cascade_pectoral', 0.106, pect_p, [robe], drop=0.082, clearance=0.0096)

    silv_p = P('silver', 0.02, [B('top', 0.0, 0.008, 'solid', 'oasisturq')], fabric='metal.iron')
    chain_pts = dasri_proud_chest_chain(gid_t + '_chain', TOP - 0.04, 0.088, 0.115, [robe, pectoral], silv_p, n_links=21, clearance=0.0098)
    scroll_tubes = []
    for hi, x_h in enumerate((-0.060, -0.030, 0.0, 0.030, 0.060)):
        z_h = CHEST + 0.012 - 0.016 * (1.0 - abs(x_h) / 0.065)
        p_h, _ = snap_on_part([robe, pectoral], chest_front(z_h, 0.035, x=x_h), out_push=0.0085)
        st = tube(f'{gid_t}_hirz_tube_{hi}',
                  [p_h - np.array([0.0, 0.0, 0.018]), p_h + np.array([0.0, 0.0, 0.018])],
                  0.0075, silv_p, n=8, rigid_joint='Spine2')
        st.no_conform = True
        scroll_tubes.append(st)

    rosary_p = P('oasisturq', 0.03, [
        B('top', 0.0, 0.012, 'beads', 'jusschalk', 'silver', 0.028),
        B('bottom', 0.0, 0.012, 'beads', 'jusschalk', 'silver', 0.028),
    ], fabric='cloth.silk')
    belt = dasri_proud_belt(gid_t + '_belt', WAIST - 0.036, WAIST + 0.032, rosary_p, [robe], clearance=0.0094)
    entries.append(dasri_assemble(gid_t, 'Deep Aquifer Cascade Pectoral & Liturgical Robe', 'torso', 'dasri',
                                  [robe, slvs, col, pectoral, chain_pts, scroll_tubes, belt]))

    # GLOVES: Engraved silver hirz cuffs (`+6.8 mm` proud of tapered sleeves)
    gid_g = f'dsr_{sex}_aquifer_cuffs'
    cuff_g = P('silver', 0.02, [
        B('top', 0.0, 0.012, 'solid', 'oasisturq'),
        B('bottom', 0.0, 0.012, 'solid', 'oasisturq'),
    ], [PN(0.0, 1.0, 'hirz_filigree', 'silver', 'oasisturq', 0.05)], fabric='metal.iron')
    entries.append(dasri_assemble(gid_g, 'Deep Aquifer Silver Hirz Liturgical Cuffs', 'gloves', 'dasri',
                                  dasri_bracers(gid_g, cuff_g, palm_paint=None, concho_paint=silv_p, f0=0.60),
                                  bare_fingers=True))

    # LEGS: Slim travertine-white & turquoise silk under-sirwal
    gid_l = f'dsr_{sex}_aquifer_sirwal'
    sir_p = P('jusschalk', 0.03, [
        B('bottom', 0.0, 0.055, 'hirz_filigree', 'silver', 'oasisturq', 0.045),
    ], fabric='cloth.silk')
    entries.append(dasri_assemble(gid_l, 'Deep Aquifer Travertine & Turquoise Sirwal', 'legs', 'dasri',
                                  trousers(gid_l, sir_p, ease=0.010, ease_end=0.009, bag=0.0), legged=True))

    # FEET: Low-ankle white beaded shrine moccasins
    gid_f = f'dsr_{sex}_aquifer_moccasins'
    moc_p = P('jusschalk', 0.04, [B('bottom', 0.0, 0.018, 'solid', 'oasisturq')], fabric='leather.buckskin')
    moc_cuff = P('jusschalk', 0.04, [
        B('bottom', 0.0, 0.022, 'hirz_filigree', 'silver', 'oasisturq', 0.045),
        B('top', 0.0, 0.010, 'solid', 'silver'),
    ], fabric='leather.buckskin')
    entries.append(dasri_assemble(gid_f, 'White Beaded Aquifer Shrine Moccasins', 'feet', 'dasri',
                                  ndee_boots(gid_f, moc_p, cuff_paint=moc_cuff, top=0.32, ease_top=0.015, upturned=True)))

    # BACK: Copper & alabaster aquifer-libation amphora on `_dorsal_pad` (NO `pack_straps`!)
    gid_b = f'dsr_{sex}_aquifer_amphora'
    bp, dpad = dorsal_pad(gid_b, silv_p, z_offset=-0.015, size=(0.20, 0.044, 0.25), clearance=0.055)
    am_c = bp + np.array([0.0, 0.062, 0.0])
    amph_p = P('jusschalk', 0.03, [
        B('top', 0.0, 0.045, 'solid', 'nahhascopper'),
        B('bottom', 0.0, 0.050, 'solid', 'nahhascopper'),
    ], [
        PN(0.0, 1.0, 'hirz_filigree', 'oasisturq', 'jusschalk', 0.14),
    ], fabric='shell.nacre')
    abody = blob(gid_b + '_amphora_body', am_c, (0.175, 0.135, 0.28), amph_p,
                 n=18, rows=8, out=BACK_DIR, rigid_joint='Spine2')
    aneck = tube(gid_b + '_amphora_neck',
                 [am_c + np.array([0.0, 0.0, 0.125]), am_c + np.array([0.0, 0.0, 0.185])],
                 0.036, P('nahhascopper', 0.02, [B('top', 0.0, 0.015, 'solid', 'oasisturq')], fabric='metal.bronze'),
                 n=14, rigid_joint='Spine2')
    handles = [
        horn(f'{gid_b}_amphora_handle_{tag}',
             [am_c + np.array([sd * 0.036, 0.0, 0.168]),
              am_c + np.array([sd * 0.098, 0.008, 0.090]),
              am_c + np.array([sd * 0.074, 0.0, 0.015])],
             0.011, 0.011, silv_p, n=8, rows=7, rigid_joint='Spine2')
        for sd, tag in ((-1.0, 'R'), (1.0, 'L'))
    ]
    entries.append(dasri_assemble(gid_b, 'Copper & Alabaster Aquifer-Libation Amphora', 'back', 'dasri',
                                  mark_rigid_dorsal([dpad, abody, aneck, handles])))
    return entries


# ===========================================================================================================
# 13. ORACLE: Gaan-Horned Desert Spirit-Dancer & Sand-Oracle (`oracle`)
# ===========================================================================================================
def _build_oracle(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    a, b, up, bk, left = head_frame()
    entries = []

    # HEAD: Syncretic Apache Gaan Crown-Dancer + Dasri Horn-Sign headdress (ch=True, cf=True)
    gid_h = f'dsr_{sex}_oracle_crown'
    cowl_p = P('goatblack', 0.05, [
        B('bottom', 0.0, 0.032, 'sadu_apache_chevron', 'dragoncrimson', 'rabbitgold', 0.05),
    ], fabric='cloth.tent.black')
    mask_p = P('goatblack', 0.04, [
        B('top', 0.0, 0.018, 'solid', 'oasisturq'),
        B('bottom', 0.0, 0.022, 'chevrons', 'rabbitgold', 'goatblack', 0.04),
    ], [
        PN(0.22, 0.78, 'horned_sun_shield', 'oasisturq', 'goatblack', 0.18),
    ], fabric='cloth.tent.black')
    base_ring_p = P('smokebuck', 0.05, [
        B('top', 0.0, 0.008, 'solid', 'nahhascopper'),
        B('bottom', 0.0, 0.008, 'solid', 'oasisturq'),
    ], [PN(0.0, 1.0, 'buckskin_concho', 'silver', 'smokebuck', 0.055)], fabric='leather.buckskin')

    liner = dasri_occipital_dome(gid_h + '_liner', cowl_p, f_brow=0.62, f_low=-0.08, high=1.08, ease=0.014)
    cowl = dasri_safe_hood(gid_h + '_black_cowl', cowl_p, ease=0.016, ease_low=0.018, open_front=0.88, low=-0.12, rows=12, n=34)
    mask = sculpted_faceplate(gid_h + '_gaan_mask', mask_p, f_top=0.72, f_bot=-0.06, ease=0.016, span=0.46, rows=14, cols=23)
    cring = crown_band(gid_h + '_crown_ring', base_ring_p, f0=0.61, f1=0.78, ease=0.020, flare=0.004, rows=5, n=36)
    parts_h = [liner, cowl, mask, cring]

    c_cr = a + (b - a) * 0.72
    p_front_cr, _ = snap_on_part(cring, c_cr - bk * 0.12, out_push=0.002)
    slat_c = p_front_cr + bk * 0.062
    slat_p = P('goatblack', 0.04, [
        B('top', 0.0, 0.028, 'steps', 'rabbitgold', 'dragoncrimson', 0.06),
        B('bottom', 0.0, 0.022, 'solid', 'oasisturq'),
    ], [
        PN(0.0, 1.0, 'horned_sun_shield', 'rabbitgold', 'goatblack', 0.24),
    ])
    rows_sl, cols_sl = 8, 17
    Q_sl = np.zeros((rows_sl, cols_sl, 3), dtype=np.float64)
    for ri in range(rows_sl):
        v_s = ri / float(rows_sl - 1)
        for cj in range(cols_sl):
            u_s = (cj / float(cols_sl - 1) - 0.5) * 2.0
            au = abs(u_s)
            step_lvl = 1.0 - 0.22 * math.floor(au * 3.99)
            top_h = 0.24 * step_lvl + (0.045 if au < 0.16 else 0.0)
            cur_h = top_h * (1.0 - v_s)
            lat_w = (0.19 * (1.0 - 0.34 * v_s)) * u_s
            arch_bk = -0.024 * (1.0 - au ** 2)
            Q_sl[ri, cj] = slat_c + left * lat_w + up * cur_h + bk * arch_bk
    slat_pt = Part(gid_h + '_gaan_slat_crown', Q_sl, False, ['body'] * rows_sl, slat_p, rigid_joint='Head')
    parts_h.append(slat_pt)

    cross_c = slat_c + up * 0.190 - bk * 0.024
    parts_h.append(tube(gid_h + '_gaan_crossbar',
                        [cross_c - left * 0.072, cross_c + left * 0.072], 0.010,
                        P('rabbitgold', 0.03, [B('top', 0.0, 0.015, 'solid', 'dragoncrimson'),
                                               B('bottom', 0.0, 0.015, 'solid', 'oasisturq')]),
                        n=8, rigid_joint='Head'))

    ibex_p = P('nahhascopper', 0.02, [
        B('bottom', 0.0, 0.025, 'solid', 'oasisturq'),
    ], [PN(0.0, 1.0, 'stripes', 'rabbitgold', 'nahhascopper', 0.028)], fabric='metal.bronze')
    for sd, tag in ((-1.0, 'R'), (1.0, 'L')):
        d_s = left * (sd * 0.92) - bk * 0.38
        d_s /= np.linalg.norm(d_s)
        r0, _ = snap_on_part([cring, cowl], c_cr + d_s * 0.12, out_push=0.002)
        r1 = r0 + left * (sd * 0.064) + up * 0.076 + bk * 0.010
        r2 = r1 + left * (sd * 0.024) + up * 0.092 + bk * 0.036
        r3 = r2 - left * (sd * 0.034) + up * 0.064 + bk * 0.030
        parts_h.append(horn(f'{gid_h}_ibex_horn_{tag}', [r0, r1, r2, r3], 0.021, 0.005,
                            ibex_p, n=10, rows=10, rigid_joint='Head'))

    entries.append(dasri_assemble(gid_h, 'Gaan-Horned Slatted Crown & Ibex Spirit-Mask', 'head', 'dasri', parts_h,
                                  covers_hair=True, covers_face=True))

    # TORSO: Closed ochre buckskin tunic (`WAIST - 0.058`, `stand_collar`) + proud `role='band'` yoke (ZERO clavicle dive!)
    gid_t = f'dsr_{sex}_oracle_tunic'
    tun_p = P('smokebuck', 0.06, [
        B('bottom', 0.0, 0.055, 'sadu_apache_chevron', 'oasisturq', 'dragoncrimson', 0.055),
    ], [
        PN(0.34, 0.66, 'horned_sun_shield', 'rabbitgold', 'goatblack', 0.22, down=0.48),
        PN(0.0, 0.34, 'chevrons', 'oasisturq', 'smokebuck', 0.08),
        PN(0.66, 1.0, 'chevrons', 'oasisturq', 'smokebuck', 0.08),
    ], fabric='leather.buckskin')
    or_tunic = torso_tube(gid_t + '_spirit_tunic', TOP + 0.010, WAIST - 0.058, 0.024, tun_p,
                          ease_bottom=0.019, n=46, rows=16, hull_from=CHEST + 0.02)
    or_tunic.cloth = None

    sl_p = P('smokebuck', 0.06, [
        B('bottom', 0.0, 0.050, 'sadu_apache_chevron', 'oasisturq', 'goatblack', 0.045),
    ], fabric='leather.buckskin')
    slvs = dasri_sleeves(gid_t, 'elbow', 0.016, sl_p, ease_end=0.0115, rows=8)
    pre_expand_trunk_for_sleeves(or_tunic, slvs)

    col = stand_collar(gid_t, P('goatblack', 0.04, [B('top', 0.0, 0.010, 'solid', 'oasisturq')], fabric='leather.buckskin'),
                       high=0.030)
    yoke_p = P('goatblack', 0.05, [
        B('bottom', 0.0, 0.032, 'buckskin_concho', 'oasisturq', 'smokebuck', 0.05),
        B('top', 0.0, 0.014, 'solid', 'rabbitgold'),
    ], fabric='leather.buckskin')
    yoke = apache_warshirt_yoke(gid_t, yoke_p, [or_tunic], drop=0.098, v_point=0.022, clearance=0.0098)

    p_sun, sun_out = snap_on_part([or_tunic] + yoke, chest_front(CHEST + 0.008, 0.036, x=0.0), out_push=0.007)
    sun_pec = rosette(gid_t + '_mirror_sun_pectoral', p_sun, sun_out, np.array([1.0, 0.0, 0.0]), 0.036,
                      P('silver', 0.01, [B('bottom', 0.0, 0.012, 'solid', 'rabbitgold')],
                        [PN(0.0, 1.0, 'sun', 'rabbitgold', 'oasisturq', 0.08)], fabric='metal.gold'),
                      n=16, thick=0.009, rigid_joint='Spine2')
    sun_pec.no_conform = True
    p_wh, _ = snap_on_part([or_tunic] + yoke, chest_front(CHEST - 0.042, 0.035, x=0.0), out_push=0.007)
    whistle = tube(gid_t + '_eagle_whistle',
                   [p_wh - np.array([0.026, 0.0, 0.0]), p_wh + np.array([0.026, 0.0, 0.0])],
                   0.008, P('bone', 0.03, [B('top', 0.0, 0.010, 'solid', 'oasisturq')]),
                   n=8, rigid_joint='Spine2')
    whistle.no_conform = True

    belt_p = P('goatblack', 0.05, [], [PN(0.0, 1.0, 'buckskin_concho', 'silver', 'goatblack', 0.055)], fabric='leather.polished')
    belt = dasri_proud_belt(gid_t + '_belt', WAIST - 0.042, WAIST + 0.032, belt_p, [or_tunic], clearance=0.0094)
    daggers = jambiya_daggers(
        gid_t, WAIST - 0.002, [belt, or_tunic],
        hilt_paint=P('goatblack', 0.01, [B('top', 0.0, 0.012, 'solid', 'silver')], fabric='beads.glass'),
        scabbard_paint=P('silver', 0.02, [B('bottom', 0.0, 0.024, 'solid', 'oasisturq')], fabric='metal.iron'),
    )
    c_hip = spine_at(WAIST - 0.030)
    pbags = []
    for sd, tag in ((-1.0, 'R'), (1.0, 'L')):
        dp = np.array([sd * 0.84, -0.54, 0.0]) / np.linalg.norm([sd * 0.84, -0.54, 0.0])
        p_pb, pb_out = snap_on_part(belt, c_hip + dp * 0.19, out_push=0.012)
        pb = blob(f'{gid_t}_pollen_bag_{tag}', p_pb, (0.060, 0.038, 0.074),
                  P('rabbitgold', 0.05, [B('bottom', 0.0, 0.022, 'solid', 'oasisturq')], fabric='leather.buckskin'),
                  n=10, rows=5, out=pb_out, role='trinket')
        pb.no_conform = True
        pbags.append(pb)
    entries.append(dasri_assemble(gid_t, 'Gaan Spirit-Dancer Sacred Buckskin Tunic & Mirror Pectoral', 'torso', 'dasri',
                                  [or_tunic, slvs, col, yoke, sun_pec, whistle, belt, daggers, pbags]))

    # GLOVES: Fringed buckskin hawk-bell ritual gauntlets (`f0=0.52`, clear of elbow sleeves)
    gid_g = f'dsr_{sex}_oracle_gauntlets'
    bell_cuff = P('goatblack', 0.05, [
        B('top', 0.0, 0.014, 'solid', 'oasisturq'),
        B('bottom', 0.0, 0.018, 'solid', 'rabbitgold'),
    ], [PN(0.0, 1.0, 'buckskin_concho', 'silver', 'smokebuck', 0.05)], fabric='leather.buckskin')
    entries.append(dasri_assemble(gid_g, 'Gaan Spirit-Dancer Hawk-Bell Gauntlets', 'gloves', 'dasri',
                                  dasri_bracers(gid_g, bell_cuff, palm_paint=None,
                                                bells_paint=P('brass', 0.02, fabric='metal.gold'), f0=0.52),
                                  bare_fingers=True))

    # LEGS: Fringed sadu/buckskin ritual kilt over goat-black leggings
    gid_l = f'dsr_{sex}_oracle_kilt'
    leg_p = P('goatblack', 0.05, [B('bottom', 0.0, 0.045, 'chevrons', 'oasisturq', 'rabbitgold', 0.04)], fabric='leather.buckskin')
    kilt_p = P('smokebuck', 0.06, [
        B('bottom', 0.0, 0.055, 'buckskin_concho', 'silver', 'goatblack', 0.05),
    ], [PN(0.0, 1.0, 'sadu_apache_chevron', 'rabbitgold', 'dragoncrimson', 0.08)], fabric=WOOL)
    entries.append(dasri_assemble(gid_l, 'Fringed Sadu & Buckskin Ritual Dance Kilt', 'legs', 'dasri',
                                  breechclout_sirwal(gid_l, leg_p, kilt_p), legged=True))

    # FEET: Lightning-painted ochre & turquoise ndee dance boots
    gid_f = f'dsr_{sex}_oracle_boots'
    boot_p = P('smokebuck', 0.05, [
        B('bottom', 0.0, 0.018, 'solid', 'goatblack'),
    ], [PN(0.25, 0.75, 'zigzag', 'oasisturq', 'smokebuck', 0.05)], fabric='leather.buckskin')
    cuff_p = P('goatblack', 0.05, [
        B('bottom', 0.0, 0.026, 'sadu_apache_chevron', 'rabbitgold', 'oasisturq', 0.045),
        B('top', 0.0, 0.012, 'solid', 'dragoncrimson'),
    ], fabric='leather.buckskin')
    entries.append(dasri_assemble(gid_f, 'Lightning-Painted Spirit-Dancer Ndee Boots', 'feet', 'dasri',
                                  ndee_boots(gid_f, boot_p, cuff_paint=cuff_p, top=0.82, upturned=True,
                                             concho_paint=P('oasisturq', 0.02, fabric='metal.iron'))))

    # BACK: Crossed Apache Gaan lightning-zigzag dance-wands on `_dorsal_pad` (NO `pack_straps`!)
    gid_b = f'dsr_{sex}_oracle_wands'
    bp, dpad = dorsal_pad(gid_b, P('smokebuck', 0.05, fabric='leather.buckskin'), z_offset=-0.010, size=(0.19, 0.042, 0.23), clearance=0.055)
    hub_c = bp + np.array([0.0, 0.040, 0.0])
    hub = rosette(gid_b + '_wand_hub', hub_c, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                  0.085, P('goatblack', 0.04, [], [PN(0.0, 1.0, 'horned_sun_shield', 'rabbitgold', 'oasisturq', 0.12)]),
                  n=16, thick=0.016, rigid_joint='Spine2')
    wand_p = P('rabbitgold', 0.04, [
        B('top', 0.0, 0.05, 'solid', 'oasisturq'),
        B('bottom', 0.0, 0.05, 'solid', 'dragoncrimson'),
    ], [PN(0.0, 1.0, 'slat_wood', 'goatblack', 'rabbitgold', 0.06)])
    wands = []
    for sd, tag in ((-1.0, 'R'), (1.0, 'L')):
        z_pts = [
            hub_c + np.array([sd * 0.168 * ((k / 8.0 - 0.5) * 2.0) + 0.020 * (1.0 if (k % 2 == 0) else -1.0),
                              0.014, 0.230 * ((k / 8.0 - 0.5) * 2.0)])
            for k in range(9)
        ]
        wands.append(horn(f'{gid_b}_lightning_wand_{tag}', z_pts, 0.015, 0.011, wand_p,
                          n=8, rows=9, rigid_joint='Spine2'))
    entries.append(dasri_assemble(gid_b, 'Crossed Gaan Lightning Dance-Wands', 'back', 'dasri',
                                  mark_rigid_dorsal([dpad, hub, wands])))
    return entries


# ===========================================================================================================
# 14. JABAL SYNDIC: Jabal Mafraj Tower-Syndic / Qamariya Emir (`jabal_syndic`)
# ===========================================================================================================
def _build_jabal_syndic(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, ANKLE = core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.ANKLE
    a, b, up, bk, left = head_frame()
    entries = []

    # HEAD: Towering brocade 'imama turban + occipital liner (`f_brow=0.62`, `f_low=-0.08`, ZERO bald skull!)
    gid_h = f'dsr_{sex}_syndic_imama'
    imama_p = P('jusschalk', 0.03, [
        B('bottom', 0.0, 0.020, 'solid', 'rabbitgold'),
        B('top', 0.0, 0.028, 'solid', 'dragoncrimson'),
    ], [PN(0.0, 1.0, 'juss_qamariya', 'rabbitgold', 'dragoncrimson', 0.12)], fabric='cloth.silk')
    wrap_p = P('emerald', 0.03, [
        B('top', 0.0, 0.008, 'solid', 'gold'),
        B('bottom', 0.0, 0.008, 'solid', 'gold'),
    ], [PN(0.0, 1.0, 'hirz_filigree', 'silver', 'emerald', 0.07)], fabric='cloth.silk')
    liner = dasri_occipital_dome(gid_h + '_imama_liner', wrap_p, f_brow=0.62, f_low=-0.08, high=1.10, ease=0.0175)
    dome = tower_hat(gid_h + '_imama_dome', 0.160,
                     lambda s: 0.96 + 0.18 * math.sin(s * math.pi * 0.78) - 0.10 * (s ** 2.0),
                     imama_p, f=0.62, ease=0.0205, rows=11, n=38)
    bband = crown_band(gid_h + '_brocade_band', wrap_p, f0=0.61, f1=0.78, ease=0.024, flare=0.008, rows=6, n=38)
    c_br = a + (b - a) * 0.68
    aig_c, _ = snap_on_part([bband, dome], c_br - bk * 0.14, out_push=0.006)
    parts_h = [liner, dome, bband] + hirz_amulet_box(
        gid_h + '_emerald_hirz', aig_c, -bk, inlay='emerald', width=0.046, height=0.026, bells=False, rigid_joint='Head',
    )
    parts_h.append(horn(gid_h + '_aigrette_plume',
                        [aig_c + up * 0.010,
                         aig_c + up * 0.088 - bk * 0.008 + left * 0.010,
                         aig_c + up * 0.155 + bk * 0.018 + left * 0.018],
                        0.019, 0.004,
                        P('jusschalk', 0.02, [B('bottom', 0.0, 0.028, 'solid', 'emerald'),
                                              B('top', 0.0, 0.030, 'solid', 'gold')], fabric='cloth.silk'),
                        n=10, rows=8, rigid_joint='Head'))
    entries.append(dasri_assemble(gid_h, 'Jabal Syndic Qamariya Imama & Bowl-Emerald Aigrette', 'head', 'dasri', parts_h,
                                  covers_hair=True, covers_face=False))

    # TORSO: Single-wall gold-trimmed black camel-wool bisht framing qamariya brocade robe + proud gold chain
    gid_t = f'dsr_{sex}_syndic_bisht'
    bisht_robe_p = P('goatblack', 0.04, [
        B('top', 0.0, 0.024, 'solid', 'gold'),
        B('bottom', 0.0, 0.032, 'solid', 'gold'),
        B('bottom', 0.032, 0.110, 'juss_qamariya', 'gold', 'emerald', 0.07),
    ], [
        PN(0.38, 0.62, 'juss_qamariya', 'gold', 'dragoncrimson', 0.15),
        PN(0.35, 0.38, 'hirz_filigree', 'gold', 'goatblack', 0.06),
        PN(0.62, 0.65, 'hirz_filigree', 'gold', 'goatblack', 0.06),
    ], fabric=WOOL)
    bisht = torso_tube(gid_t + '_qamariya_bisht', TOP + 0.008, ANKLE + 0.06, 0.022, bisht_robe_p,
                       n=52, rows=24, hang_from=WAIST - 0.01, flare=0.12,
                       group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    sl_p = P('goatblack', 0.04, [
        B('bottom', 0.0, 0.026, 'solid', 'gold'),
        B('bottom', 0.026, 0.088, 'juss_qamariya', 'gold', 'dragoncrimson', 0.05),
    ], fabric=WOOL)
    slvs = dasri_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.0088, rows=12)
    pre_expand_trunk_for_sleeves(bisht, slvs)

    col = stand_collar(gid_t, P('emerald', 0.03, [B('top', 0.0, 0.012, 'solid', 'gold')], fabric='cloth.silk'),
                       high=0.034)
    chain_pts = dasri_proud_chest_chain(
        gid_t + '_syndic_chain', TOP - 0.04, 0.088, 0.125, [bisht],
        P('gold', 0.02, fabric='metal.gold'), n_links=21, clearance=0.0098,
    )

    sash_p = P('emerald', 0.03, [
        B('top', 0.0, 0.010, 'solid', 'gold'),
        B('bottom', 0.0, 0.010, 'solid', 'gold'),
    ], [PN(0.0, 1.0, 'juss_qamariya', 'gold', 'emerald', 0.06)], fabric='cloth.silk')
    belt = dasri_proud_belt(gid_t + '_belt', WAIST - 0.042, WAIST + 0.038, sash_p, [bisht], clearance=0.0096)
    daggers = jambiya_daggers(
        gid_t, WAIST - 0.002, [belt, bisht],
        hilt_paint=P('gold', 0.02, [B('top', 0.0, 0.012, 'solid', 'emerald')], fabric='metal.gold'),
        scabbard_paint=P('gold', 0.02, [B('bottom', 0.0, 0.028, 'hirz_filigree', 'silver', 'emerald', 0.035)], fabric='metal.gold'),
    )
    c_hip = spine_at(WAIST - 0.030)
    d_ch = np.array([-0.85, -0.52, 0.0]) / np.linalg.norm([-0.85, -0.52, 0.0])
    p_ch, _ = snap_on_part(belt, c_hip + d_ch * 0.19, out_push=0.012)
    charter = tube(gid_t + '_charter_cylinder',
                   [p_ch - np.array([0.032, 0.0, 0.018]), p_ch + np.array([0.032, 0.0, -0.018])],
                   0.015, P('silver', 0.02, [B('top', 0.0, 0.014, 'solid', 'gold'),
                                             B('bottom', 0.0, 0.014, 'solid', 'gold')], fabric='metal.iron'),
                   n=10, rigid_joint='Spine1')
    charter.no_conform = True
    entries.append(dasri_assemble(gid_t, 'Jabal Syndic Gold-Trimmed Bisht & Qamariya Brocade Robe', 'torso', 'dasri',
                                  [bisht, slvs, col, chain_pts, belt, daggers, charter]))

    # GLOVES: Crimson velvet & silver-filigree emir cuffs (`+6.8 mm` proud of tapered sleeves)
    gid_g = f'dsr_{sex}_syndic_cuffs'
    cuff_g = P('dragoncrimson', 0.03, [
        B('top', 0.0, 0.014, 'solid', 'gold'),
        B('bottom', 0.0, 0.014, 'solid', 'gold'),
    ], [PN(0.0, 1.0, 'hirz_filigree', 'silver', 'dragoncrimson', 0.05)], fabric='cloth.velvet.cut')
    entries.append(dasri_assemble(
        gid_g, 'Jabal Syndic Velvet & Silver-Filigree Cuffs', 'gloves', 'dasri',
        dasri_bracers(gid_g, cuff_g, palm_paint=None,
                      concho_paint=P('gold', 0.02, [B('top', 0.0, 0.005, 'solid', 'emerald')], fabric='metal.gold'),
                      f0=0.60),
        bare_fingers=True,
    ))

    # LEGS: Slim cream-gold silk under-sirwal
    gid_l = f'dsr_{sex}_syndic_sirwal'
    sir_p = P('jusschalk', 0.03, [
        B('bottom', 0.0, 0.055, 'juss_qamariya', 'gold', 'emerald', 0.045),
    ], fabric='cloth.silk')
    entries.append(dasri_assemble(gid_l, 'Jabal Syndic Cream-and-Gold Silk Sirwal', 'legs', 'dasri',
                                  trousers(gid_l, sir_p, ease=0.010, ease_end=0.009, bag=0.0), legged=True))

    # FEET: Crimson Morocco-leather court ankle-boots
    gid_f = f'dsr_{sex}_syndic_boots'
    boot_p = P('dragoncrimson', 0.03, [B('bottom', 0.0, 0.022, 'solid', 'silver')], fabric='leather.polished')
    cuff_p = P('dragoncrimson', 0.03, [
        B('bottom', 0.0, 0.022, 'hirz_filigree', 'silver', 'emerald', 0.045),
        B('top', 0.0, 0.010, 'solid', 'gold'),
    ], fabric='leather.polished')
    entries.append(dasri_assemble(gid_f, 'Crimson Morocco Silver-Toe Syndic Boots', 'feet', 'dasri',
                                  ndee_boots(gid_f, boot_p, cuff_paint=cuff_p, top=0.32, ease_top=0.015, upturned=True)))

    # BACK: Proud Juss-chevron brocade state mantle conformed `+15..22 mm` behind `bisht` (`COAT_THROUGH_BACK == 0 px`)
    gid_b = f'dsr_{sex}_syndic_cape'
    cape_p = P('jusschalk', 0.03, [
        B('top', 0.0, 0.028, 'solid', 'gold'),
        B('bottom', 0.0, 0.035, 'solid', 'gold'),
        B('bottom', 0.035, 0.115, 'hirz_filigree', 'silver', 'emerald', 0.07),
    ], [
        PN(0.08, 0.92, 'juss_qamariya', 'dragoncrimson', 'jusschalk', 0.22),
        PN(0.0, 0.08, 'solid', 'gold', 'jusschalk', 1.0),
        PN(0.92, 1.0, 'solid', 'gold', 'jusschalk', 1.0),
    ], fabric='cloth.silk')
    entries.append(dasri_assemble(gid_b, 'Jabal Syndic Juss-Chevron Brocade State Cape', 'back', 'dasri',
                                  [dasri_proud_back_cape(gid_b + '_brocade_cape', WAIST + 0.045, cape_p, [bisht, col])]))
    return entries


# ===========================================================================================================
# 15. PATRIARCH: Majlis Paramount Shaykh of the Horns (`patriarch`)
# ===========================================================================================================
def _build_patriarch(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE = core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE
    entries = []

    # HEAD: Regal white/crimson keffiyeh held by twin-horned gilded brass & turquoise 'iqal-crown (ch=True, cf=False)
    gid_h = f'dsr_{sex}_patriarch_crown'
    kef_p = P('ivory', 0.03, [
        B('bottom', 0.0, 0.045, 'sadu_apache_chevron', 'dragoncrimson', 'gold', 0.06),
    ], [
        PN(0.0, 1.0, 'checks', 'dragoncrimson', 'ivory', 0.05),
    ], fabric='cloth.silk')
    crown_iq_p = P('gold', 0.02, [
        B('top', 0.0, 0.008, 'solid', 'oasisturq'),
        B('bottom', 0.0, 0.008, 'solid', 'dragoncrimson'),
    ], [PN(0.0, 1.0, 'hirz_filigree', 'silver', 'gold', 0.05)], fabric='metal.gold')
    gilt_horns_p = P('gold', 0.02, [
        B('bottom', 0.0, 0.028, 'solid', 'oasisturq'),
    ], [PN(0.0, 1.0, 'stripes', 'oasisturq', 'gold', 0.03)], fabric='metal.gold')
    parts_h = keffiyeh_iqal_head(gid_h, kef_p, iqal_paint=crown_iq_p, brow_hirz=True, ibex_horns_paint=gilt_horns_p)
    entries.append(dasri_assemble(gid_h, 'Majlis Twin-Horned Gilded Iqal-Crown & Royal Keffiyeh', 'head', 'dasri', parts_h,
                                  covers_hair=True, covers_face=False))

    # TORSO: 4-colour sadu & white royal buckskin war-coat (`KNEE - 0.045`) + proud yoke + proud silver hirz pectoral
    gid_t = f'dsr_{sex}_patriarch_coat'
    coat_p = P('ivory', 0.04, [
        B('top', 0.0, 0.024, 'solid', 'gold'),
        B('bottom', 0.0, 0.030, 'solid', 'gold'),
        B('bottom', 0.030, 0.105, 'buckskin_concho', 'silver', 'ivory', 0.06),
    ], [
        PN(0.36, 0.64, 'sadu_apache_chevron', 'gold', 'dragoncrimson', 0.14),
        PN(0.0, 0.36, 'dasri_horns_blazon', 'gold', 'ivory', 0.20, down=0.45),
        PN(0.64, 1.0, 'dasri_horns_blazon', 'gold', 'ivory', 0.20, down=0.45),
    ], fabric='leather.buckskin')
    coat = torso_tube(gid_t + '_royal_warcoat', TOP + 0.008, KNEE - 0.045, 0.023, coat_p,
                      n=48, rows=22, hang_from=WAIST - 0.02, flare=0.13 if sex == 'f' else 0.11,
                      group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    sl_p = P('ivory', 0.04, [
        B('bottom', 0.0, 0.025, 'solid', 'gold'),
        B('bottom', 0.025, 0.080, 'sadu_apache_chevron', 'gold', 'dragoncrimson', 0.045),
    ], fabric='leather.buckskin')
    slvs = dasri_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.0088, rows=12)
    pre_expand_trunk_for_sleeves(coat, slvs)

    col = stand_collar(gid_t, P('dragoncrimson', 0.03, [B('top', 0.0, 0.008, 'solid', 'gold')], fabric='cloth.silk'),
                       high=0.024)
    yoke_p = P('ivory', 0.04, [
        B('bottom', 0.0, 0.032, 'buckskin_concho', 'oasisturq', 'ivory', 0.05),
        B('top', 0.0, 0.014, 'solid', 'gold'),
    ], fabric='leather.buckskin')
    yoke = apache_warshirt_yoke(gid_t, yoke_p, [coat], drop=0.092, v_point=0.020, clearance=0.0098)

    chain_pts = dasri_proud_chest_chain(
        gid_t + '_royal_chain', TOP - 0.04, 0.088, 0.118, [coat] + yoke,
        P('silver', 0.02, fabric='metal.iron'), n_links=21, clearance=0.0096,
    )
    royal_hirz = []
    for hi, (zf, xf, inl) in enumerate(((CHEST + 0.015, 0.0, 'oasisturq'),
                                        (CHEST - 0.030, -0.044, 'dragoncrimson'),
                                        (CHEST - 0.030, 0.044, 'dragoncrimson'))):
        royal_hirz.extend(hirz_amulet_box(
            f'{gid_t}_royal_hirz_{hi}', chest_front(zf, 0.038, x=xf), FRONT,
            inlay=inl, width=0.048, height=0.028, bells=True, rigid_joint='Spine2',
            host_parts=[coat] + yoke, out_push=0.0085,
        ))

    belt_p = P('dragoncrimson', 0.04, [
        B('top', 0.0, 0.010, 'solid', 'gold'),
        B('bottom', 0.0, 0.010, 'solid', 'gold'),
    ], [PN(0.0, 1.0, 'hirz_filigree', 'silver', 'dragoncrimson', 0.055)], fabric='cloth.silk')
    belt = dasri_proud_belt(gid_t + '_belt', WAIST - 0.042, WAIST + 0.036, belt_p, [coat], clearance=0.0096)
    daggers = jambiya_daggers(
        gid_t, WAIST - 0.002, [belt, coat],
        hilt_paint=P('silver', 0.01, [B('top', 0.0, 0.014, 'solid', 'moonglass')], fabric='metal.iron'),
        scabbard_paint=P('gold', 0.02, [B('bottom', 0.0, 0.025, 'solid', 'oasisturq')], fabric='metal.gold'),
        twin=True,
    )
    c_hip = spine_at(WAIST - 0.030)
    d_ih = np.array([-0.86, -0.51, 0.0]) / np.linalg.norm([-0.86, -0.51, 0.0])
    p_ih, _ = snap_on_part(belt, c_hip + d_ih * 0.19, out_push=0.012)
    ihorn = horn(gid_t + '_ilaf_treaty_horn',
                 [p_ih + np.array([-0.010, -0.028, 0.045]), p_ih, p_ih + np.array([-0.016, 0.018, -0.052])],
                 0.018, 0.006, P('gold', 0.02, [B('top', 0.0, 0.02, 'solid', 'oasisturq')], fabric='metal.gold'),
                 n=10, rows=8, rigid_joint='Spine1', role='trinket')
    ihorn.no_conform = True
    entries.append(dasri_assemble(gid_t, 'Paramount Shaykh White Buckskin & Sadu War-Coat', 'torso', 'dasri',
                                  [coat, slvs, col, yoke, chain_pts, royal_hirz, belt, daggers, ihorn]))

    # GLOVES: White buckskin, gold & turquoise concho bracers (`+6.8 mm` proud of tapered sleeves)
    gid_g = f'dsr_{sex}_patriarch_bracers'
    br_p = P('ivory', 0.04, [
        B('top', 0.0, 0.014, 'solid', 'gold'),
        B('bottom', 0.0, 0.014, 'solid', 'oasisturq'),
    ], [PN(0.0, 1.0, 'hirz_filigree', 'gold', 'ivory', 0.05)], fabric='leather.buckskin')
    concho_g = P('gold', 0.02, [B('top', 0.0, 0.006, 'solid', 'oasisturq')], fabric='metal.gold')
    entries.append(dasri_assemble(gid_g, 'Royal White Buckskin & Turquoise Concho Bracers', 'gloves', 'dasri',
                                  dasri_bracers(gid_g, br_p, palm_paint=None, concho_paint=concho_g, f0=0.56),
                                  bare_fingers=True))

    # LEGS: Tailored royal white silk & gold-trimmed sirwal
    gid_l = f'dsr_{sex}_patriarch_sirwal'
    sir_p = P('ivory', 0.04, [
        B('bottom', 0.0, 0.045, 'sadu_apache_chevron', 'gold', 'dragoncrimson', 0.045),
        B('top', 0.10, 0.30, 'dasri_horns_blazon', 'gold', 'dragoncrimson', 0.08),
    ], fabric='cloth.silk')
    entries.append(dasri_assemble(gid_l, 'Royal White Silk & Gold-Banded Sirwal', 'legs', 'dasri',
                                  trousers(gid_l, sir_p, ease=0.010, ease_end=0.009, bag=0.0), legged=True))

    # FEET: White-tanned gold/turquoise ndee sovereign boots
    gid_f = f'dsr_{sex}_patriarch_boots'
    boot_p = P('ivory', 0.04, [B('bottom', 0.0, 0.020, 'solid', 'gold')], fabric='leather.buckskin')
    cuff_p = P('ivory', 0.04, [
        B('bottom', 0.0, 0.028, 'sadu_apache_chevron', 'gold', 'oasisturq', 0.045),
        B('top', 0.0, 0.012, 'solid', 'dragoncrimson'),
    ], fabric='leather.buckskin')
    entries.append(dasri_assemble(gid_f, 'White-Tanned Gold & Turquoise Royal Ndee Boots', 'feet', 'dasri',
                                  ndee_boots(gid_f, boot_p, cuff_paint=cuff_p, top=0.80, upturned=True, concho_paint=concho_g)))

    # BACK: Proud Dasri Horns tapestry state mantle conformed `+15..22 mm` behind `coat` + `yoke` (`COAT_THROUGH_BACK == 0 px`)
    gid_b = f'dsr_{sex}_patriarch_cape'
    cape_p = P('goatblack', 0.04, [
        B('top', 0.0, 0.030, 'solid', 'gold'),
        B('bottom', 0.0, 0.035, 'solid', 'gold'),
        B('bottom', 0.035, 0.120, 'sadu_apache_chevron', 'gold', 'dragoncrimson', 0.07),
    ], [
        PN(0.10, 0.90, 'dasri_horns_blazon', 'gold', 'goatblack', 0.28),
        PN(0.0, 0.10, 'sadu_apache_chevron', 'dragoncrimson', 'gold', 0.08),
        PN(0.90, 1.0, 'sadu_apache_chevron', 'dragoncrimson', 'gold', 0.08),
    ], fabric=WOOL)
    entries.append(dasri_assemble(gid_b, 'Paramount Shaykh Dasri Horns Tapestry State Cape', 'back', 'dasri',
                                  [dasri_proud_back_cape(gid_b + '_horns_cape', WAIST + 0.045, cape_p, [coat] + yoke + [col])]))
    return entries


# ===========================================================================================================
# 16. PC MEZCALERO CORSAIR: Crimson Bisht & Buckskin Desert-Stalker (`pc_mezcalero_corsair`)
#     100% Procedural High-Detail Hero Set on native MPFB proportions (ZERO concentric trunk bleed!)
# ===========================================================================================================
def _build_pc_mezcalero_corsair(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    entries = []

    def _tag_pc(entry_dict):
        entry_dict['type'] = 'pc'
        return entry_dict

    concho_p = P('silver', 0.02, [B('top', 0.0, 0.006, 'solid', 'oasisturq')], fabric='metal.iron')

    # HEAD: Crimson/indigo concho war-headband w/ silver hirz brow clasp & streaming tails (ch=False, cf=False)
    gid_h = f'dsr_{sex}_pc_corsair_headband'
    band_p = P('dragoncrimson', 0.04, [
        B('top', 0.0, 0.006, 'solid', 'ebadindigo'),
        B('bottom', 0.0, 0.006, 'solid', 'silver'),
    ], [PN(0.0, 1.0, 'sadu_apache_chevron', 'oasisturq', 'dragoncrimson', 0.06)], fabric='cloth.silk')
    parts_h = apache_war_headband(gid_h, band_p, concho_paint=concho_p, brow_hirz=True, n_conchos=6, knot_tails=True)
    entries.append(_tag_pc(dasri_assemble(gid_h, 'Mezcalero Corsair Concho & Hirz War-Headband', 'head', 'dasri', parts_h,
                                          covers_hair=False, covers_face=False)))

    # TORSO: Single-wall crimson/black Al-Sadu waistcoat framing smoke-buckskin war-shirt (`INNER_VEST_BLEED == 0 px`!)
    gid_t = f'dsr_{sex}_pc_corsair_vest'
    shirt_vest_p = P('dragoncrimson', 0.04, [
        B('top', 0.0, 0.018, 'solid', 'silver'),
        B('bottom', 0.0, 0.036, 'buckskin_concho', 'silver', 'smokebuck', 0.055),
    ], [
        PN(0.0, 0.40, 'sadu_apache_chevron', 'rabbitgold', 'dragoncrimson', 0.11),
        PN(0.60, 1.0, 'sadu_apache_chevron', 'rabbitgold', 'dragoncrimson', 0.11),
        PN(0.40, 0.60, 'buckskin_concho', 'oasisturq', 'smokebuck', 0.12),
        PN(0.38, 0.41, 'hirz_filigree', 'silver', 'goatblack', 0.05),
        PN(0.59, 0.62, 'hirz_filigree', 'silver', 'goatblack', 0.05),
    ], fabric='leather.buckskin')
    pc_shirt = torso_tube(gid_t + '_buckskin_shirt', TOP + 0.010, WAIST - 0.058, 0.024, shirt_vest_p,
                          ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02)
    pc_shirt.cloth = None

    sl_p = P('smokebuck', 0.05, [
        B('bottom', 0.0, 0.045, 'buckskin_concho', 'silver', 'smokebuck', 0.045),
    ], fabric='leather.buckskin')
    slvs = dasri_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.0088, rows=11)
    pre_expand_trunk_for_sleeves(pc_shirt, slvs)

    col = stand_collar(gid_t, P('goatblack', 0.04, [B('top', 0.0, 0.010, 'solid', 'oasisturq')], fabric='cloth.silk'),
                       high=0.032)
    yoke_p = P('smokebuck', 0.05, [
        B('bottom', 0.0, 0.032, 'buckskin_concho', 'oasisturq', 'smokebuck', 0.05),
        B('top', 0.0, 0.012, 'solid', 'silver'),
    ], fabric='leather.buckskin')
    yoke = apache_warshirt_yoke(gid_t, yoke_p, [pc_shirt], drop=0.092, v_point=0.020, clearance=0.0094)

    bandolier = dasri_proud_crossed_sash(
        gid_t + '_hirz_bandolier',
        P('leather', 0.04, [B('top', 0.0, 0.008, 'solid', 'silver'),
                            B('bottom', 0.0, 0.008, 'solid', 'silver')], fabric='leather.polished'),
        [pc_shirt] + yoke, width=0.050, clearance=0.0078,
    )
    band_hirz = []
    for hi, (zf, xf, inl) in enumerate(((CHEST + 0.028, 0.052, 'oasisturq'),
                                        (CHEST - 0.015, 0.010, 'dragoncrimson'),
                                        (WAIST + 0.062, -0.046, 'oasisturq'))):
        band_hirz.extend(hirz_amulet_box(
            f'{gid_t}_band_hirz_{hi}', chest_front(zf, 0.038, x=xf), FRONT,
            inl=inl if False else None, inlay=inl, width=0.046, height=0.026, bells=True, rigid_joint='Spine2',
            host_parts=[bandolier, pc_shirt], out_push=0.008,
        ) if False else hirz_amulet_box(
            f'{gid_t}_band_hirz_{hi}', chest_front(zf, 0.038, x=xf), FRONT,
            inlay=inl, width=0.046, height=0.026, bells=True, rigid_joint='Spine2',
            host_parts=[bandolier, pc_shirt], out_push=0.008,
        ))

    belt_p = P('leather', 0.04, [], [PN(0.0, 1.0, 'buckskin_concho', 'silver', 'goatblack', 0.055)], fabric='leather.polished')
    belt = dasri_proud_belt(gid_t + '_belt', WAIST - 0.042, WAIST + 0.034, belt_p, [pc_shirt, bandolier], clearance=0.0082)
    daggers = jambiya_daggers(
        gid_t, WAIST - 0.002, [belt, pc_shirt],
        hilt_paint=P('silver', 0.02, [B('top', 0.0, 0.012, 'solid', 'oasisturq')], fabric='metal.iron'),
        scabbard_paint=P('nahhascopper', 0.02, [B('bottom', 0.0, 0.025, 'hirz_filigree', 'silver', 'goatblack', 0.035)], fabric='metal.bronze'),
    )
    entries.append(_tag_pc(dasri_assemble(
        gid_t, 'Mezcalero Corsair Sadu Waistcoat & Buckskin War-Shirt', 'torso', 'dasri',
        [pc_shirt, slvs, col, yoke, bandolier, band_hirz, belt, daggers],
    )))

    # GLOVES: Archer bracer-gloves (`+6.8 mm` proud of tapered sleeves -> `SLEEVE_IN_GLOVE == 0 px`!)
    gid_g = f'dsr_{sex}_pc_corsair_bracers'
    br_p = P('smokebuck', 0.05, [
        B('top', 0.0, 0.014, 'solid', 'silver'),
        B('bottom', 0.0, 0.014, 'solid', 'oasisturq'),
    ], [PN(0.0, 1.0, 'hirz_filigree', 'silver', 'goatblack', 0.05)], fabric='leather.polished')
    palm_p = P('goatblack', 0.04, [B('top', 0.0, 0.010, 'solid', 'oasisturq')], fabric='leather.buckskin')
    entries.append(_tag_pc(dasri_assemble(
        gid_g, 'Mezcalero Corsair Concho Archer Bracers', 'gloves', 'dasri',
        dasri_bracers(gid_g, br_p, palm_paint=palm_p, concho_paint=concho_p, f0=0.52),
        bare_fingers=True,
    )))

    # LEGS: Indigo sirwal + beaded buckskin breechclout
    gid_l = f'dsr_{sex}_pc_corsair_pants'
    sir_p = P('ebadindigo', 0.04, [
        B('bottom', 0.0, 0.045, 'sadu_apache_chevron', 'dragoncrimson', 'ebadindigo', 0.045),
    ], fabric=COTTON)
    clout_p = P('smokebuck', 0.05, [
        B('bottom', 0.0, 0.050, 'sadu_apache_chevron', 'oasisturq', 'dragoncrimson', 0.05),
    ], [PN(0.0, 1.0, 'buckskin_concho', 'silver', 'smokebuck', 0.075)], fabric='leather.buckskin')
    entries.append(_tag_pc(dasri_assemble(
        gid_l, 'Mezcalero Corsair Indigo Sirwal & Beaded Breechclout', 'legs', 'dasri',
        breechclout_sirwal(gid_l, sir_p, clout_p), legged=True,
    )))

    # FEET: Knee-high folded-top Apache ndee cactus-toe boots
    gid_f = f'dsr_{sex}_pc_corsair_boots'
    boot_p = P('smokebuck', 0.05, [B('bottom', 0.0, 0.018, 'solid', 'silver')], fabric='leather.buckskin')
    cuff_p = P('dragoncrimson', 0.04, [
        B('bottom', 0.0, 0.028, 'buckskin_concho', 'oasisturq', 'goatblack', 0.045),
        B('top', 0.0, 0.012, 'solid', 'silver'),
    ], fabric='leather.buckskin')
    entries.append(_tag_pc(dasri_assemble(
        gid_f, 'Mezcalero Corsair Knee-High Ndee Cactus-Boots', 'feet', 'dasri',
        ndee_boots(gid_f, boot_p, cuff_paint=cuff_p, top=0.84, upturned=True, concho_paint=concho_p),
    )))

    # BACK: Hammered nahhas copper mezcal canteen & painted rawhide buckler on `_dorsal_pad` (NO `pack_straps`!)
    gid_b = f'dsr_{sex}_pc_corsair_pack'
    bp, dpad = dorsal_pad(gid_b, P('leather', 0.04, fabric='leather.polished'), z_offset=-0.010, size=(0.20, 0.046, 0.24), clearance=0.056)
    sh_c = bp + np.array([0.0, 0.044, 0.0])
    buckler_p = P('smokebuck', 0.05, [
        B('bottom', 0.0, 0.024, 'solid', 'silver'),
    ], [PN(0.0, 1.0, 'horned_sun_shield', 'silver', 'dragoncrimson', 0.22)], fabric='leather.buckskin')
    buckler = rosette(gid_b + '_corsair_buckler', sh_c, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                      0.185, buckler_p, n=24, thick=0.018, rigid_joint='Spine2')
    cant_c = sh_c + np.array([-0.082, 0.022, -0.098])
    cant_p = P('nahhascopper', 0.02, [
        B('top', 0.0, 0.020, 'solid', 'silver'),
        B('bottom', 0.0, 0.020, 'hirz_filigree', 'silver', 'nahhascopper', 0.035),
    ], fabric='metal.bronze')
    cant = blob(gid_b + '_copper_mezcal_canteen', cant_c, (0.102, 0.072, 0.120), cant_p,
                n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(_tag_pc(dasri_assemble(
        gid_b, 'Mezcalero Corsair Copper Mezcal Canteen & Painted Buckler', 'back', 'dasri',
        mark_rigid_dorsal([dpad, buckler, cant]),
    )))
    return entries


def build_dasri_confederacy():
    entries = []
    for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
        entries.extend(_build_dune_raider(sex, body_id))
        entries.extend(_build_canyon_warden(sex, body_id))
        entries.extend(_build_horse_outrider(sex, body_id))
        entries.extend(_build_aquifer_warden(sex, body_id))
        entries.extend(_build_oracle(sex, body_id))
        entries.extend(_build_jabal_syndic(sex, body_id))
        entries.extend(_build_patriarch(sex, body_id))
        entries.extend(_build_pc_mezcalero_corsair(sex, body_id))
    return entries
