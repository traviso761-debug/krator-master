"""Dasri Wardrobe Part 1 (`dasri_jabal_bowl`): Oasis Commoners, Guilds & Factors, and Free Qaba'il (Tiers 1–8).

Builds 100% procedural male (`mpfb_male`, `dsr_m_*`) and female (`mpfb_female`, `dsr_f_*`) pieces for:
1. `peasant`            — Jabal Wadi & Agave Terrace Cultivator
2. `town`               — Jabal Tower-Quarter Citizen
3. `mezcal_distiller`   — Jabal & Arfwai Copper-Alembic Mezcalier
4. `train_drover`       — Train of Jabal Salt & Borax Factor
5. `mantis_incense`     — Mantis Dragon's-Blood & Frankincense Harvester
6. `clan_herder`        — Free Qabila Dromedary & Goat Pastoralist
7. `walker`             — Chakipunku & Caliche Salt-Flat Trail-Runner
8. `badland_prospector` — Rifar al-Dhahab High-Wadi Gold & Kimberlite Panner
"""
import math
import numpy as np

from .. import core
from ..core import (
    FRONT, set_body, spine_at, head_frame, chest_front,
)
from ..paint import P, B, PN, COTTON, WOOL
from ..types.torso import torso_tube, stand_collar
from ..types.limbs import trousers
from ..types.headgear import tower_hat, conical_hat, crown_band, horn
from ..types.accoutrements import blob, tube, rosette
from .dasri_common import (
    BACK_DIR, dasri_assemble, snap_on_part, pre_expand_trunk_for_sleeves,
    dasri_sleeves, dasri_occipital_dome, dasri_safe_hood,
    dasri_proud_collar_yoke, dasri_proud_crossed_sash, dasri_proud_belt,
    dasri_proud_apron, dorsal_pad, mark_rigid_dorsal,
    ndee_boots, jambiya_daggers, hirz_amulet_box,
    apache_war_headband, keffiyeh_iqal_head,
    apache_warshirt_yoke, breechclout_sirwal, dasri_bracers,
)


# ===========================================================================================================
# 1. PEASANT: Jabal Wadi & Agave Terrace Cultivator (`peasant`)
# ===========================================================================================================
def _build_peasant(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
    )
    entries = []

    # HEAD: Crimson 'isaba / Apache headband (covers_hair=False, covers_face=False)
    gid_h = f'dsr_{sex}_peasant_headband'
    band_p = P('dragoncrimson', 0.05, [
        B('top', 0.0, 0.008, 'solid', 'jusschalk'),
        B('bottom', 0.0, 0.008, 'solid', 'jusschalk'),
    ], [
        PN(0.0, 1.0, 'sadu_band', 'jusschalk', 'dragoncrimson', 0.08),
    ], fabric=COTTON)
    concho_p = P('silver', 0.02, [B('top', 0.0, 0.006, 'solid', 'oasisturq')], fabric='metal.iron') if sex == 'f' else None
    parts_h = apache_war_headband(gid_h, band_p, concho_paint=concho_p, n_conchos=4 if sex == 'f' else 0, knot_tails=True)
    entries.append(dasri_assemble(gid_h, 'Jabal Wadi Crimson Isaba Headband', 'head', 'dasri', parts_h,
                                  covers_hair=False, covers_face=False))

    # TORSO: Chalk linen tunic (M) / flared terrace surcoat (F) + proud agave-fibre sash, jambiya & gourd canteen
    gid_t = f'dsr_{sex}_peasant_tunic'
    if sex == 'm':
        tunic_p = P('jusschalk', 0.06, [
            B('top', 0.0, 0.020, 'solid', 'dragoncrimson'),
            B('bottom', 0.0, 0.022, 'solid', 'smokebuck'),
            B('bottom', 0.022, 0.075, 'sadu_band', 'dragoncrimson', 'jusschalk', 0.06),
        ], [
            PN(0.45, 0.55, 'juss_qamariya', 'dragoncrimson', 'jusschalk', 0.10, down=0.32),
        ], fabric=COTTON)
        trunk = torso_tube(gid_t + '_tunic', TOP + 0.008, KNEE - 0.045, 0.022, tunic_p,
                           n=46, rows=20, hang_from=WAIST - 0.02, flare=0.12,
                           group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    else:
        sur_p = P('jusschalk', 0.05, [
            B('top', 0.0, 0.024, 'juss_qamariya', 'dragoncrimson', 'jusschalk', 0.05),
            B('bottom', 0.0, 0.025, 'solid', 'dragoncrimson'),
            B('bottom', 0.025, 0.095, 'sadu_apache_chevron', 'dragoncrimson', 'jusschalk', 0.07),
        ], [
            PN(0.42, 0.58, 'juss_qamariya', 'dragoncrimson', 'jusschalk', 0.12, down=0.38),
        ], fabric=COTTON)
        trunk = torso_tube(gid_t + '_surcoat', TOP + 0.008, ANKLE + 0.12, 0.022, sur_p,
                           n=48, rows=22, hang_from=WAIST - 0.01, flare=0.15,
                           group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)

    sl_p = P('jusschalk', 0.06, [
        B('bottom', 0.0, 0.028, 'juss_qamariya', 'dragoncrimson', 'jusschalk', 0.045),
    ], fabric=COTTON)
    slvs = dasri_sleeves(gid_t, 'elbow', 0.016, sl_p, ease_end=0.0115, rows=8)
    pre_expand_trunk_for_sleeves(trunk, slvs)

    col = stand_collar(gid_t, P('dragoncrimson', 0.04, [B('top', 0.0, 0.010, 'solid', 'jusschalk')], fabric=COTTON),
                       high=0.030)
    sash_p = P('maguey', 0.08, [
        B('top', 0.0, 0.010, 'solid', 'dragoncrimson'),
        B('bottom', 0.0, 0.010, 'solid', 'smokebuck'),
    ], [PN(0.0, 1.0, 'chevrons', 'smokebuck', 'maguey', 0.05)], fabric='cloth.weave.burlap')
    belt = dasri_proud_belt(gid_t + '_belt', WAIST - 0.040, WAIST + 0.032, sash_p, [trunk], clearance=0.0094)

    daggers = jambiya_daggers(
        gid_t, WAIST - 0.004, [belt, trunk],
        hilt_paint=P('bark', 0.05, [B('top', 0.0, 0.012, 'solid', 'nahhascopper')]),
        scabbard_paint=P('smokebuck', 0.05, [B('bottom', 0.0, 0.022, 'solid', 'nahhascopper')]),
    )
    c_hip = spine_at(WAIST - 0.032)
    d_rh = np.array([-0.82, -0.57, 0.0]) / np.linalg.norm([-0.82, -0.57, 0.0])
    gourd_c, g_out = snap_on_part(belt, c_hip + d_rh * 0.19, out_push=0.014)
    g_lo = blob(gid_t + '_gourd_lo', gourd_c - np.array([0.0, 0.0, 0.020]), (0.068, 0.046, 0.072),
                P('rabbitgold', 0.05, [B('top', 0.0, 0.015, 'solid', 'dragoncrimson')]),
                n=12, rows=5, out=g_out, role='trinket')
    g_lo.no_conform = True
    g_hi = blob(gid_t + '_gourd_hi', gourd_c + np.array([0.0, 0.0, 0.022]), (0.044, 0.034, 0.044),
                P('ochre', 0.05, [B('top', 0.0, 0.012, 'solid', 'bark')]),
                n=10, rows=4, out=g_out, role='trinket')
    g_hi.no_conform = True
    entries.append(dasri_assemble(gid_t, 'Jabal Agave Terrace Tunic & Coate Sash', 'torso', 'dasri',
                                  [trunk, slvs, col, belt, daggers, g_lo, g_hi]))

    # GLOVES: Rawhide agave-thorn wraps
    gid_g = f'dsr_{sex}_peasant_wraps'
    wrap_g_p = P('smokebuck', 0.07, [
        B('top', 0.0, 0.014, 'solid', 'maguey'),
        B('bottom', 0.0, 0.014, 'solid', 'dragoncrimson'),
    ], [PN(0.0, 1.0, 'stripes', 'maguey', 'smokebuck', 0.035)], fabric='leather.buckskin')
    entries.append(dasri_assemble(gid_g, 'Jabal Rawhide Agave-Thorn Forearm Wraps', 'gloves', 'dasri',
                                  dasri_bracers(gid_g, wrap_g_p, palm_paint=None, f0=0.56), bare_fingers=True))

    # LEGS: Airy chalk & buckskin-cuffed desert sirwal
    gid_l = f'dsr_{sex}_peasant_sirwal'
    sirwal_p = P('jusschalk', 0.06, [
        B('bottom', 0.0, 0.035, 'solid', 'smokebuck'),
        B('bottom', 0.035, 0.065, 'sadu_band', 'dragoncrimson', 'jusschalk', 0.04),
    ], fabric=COTTON)
    entries.append(dasri_assemble(gid_l, 'Jabal Wadi Linen Sirwal', 'legs', 'dasri',
                                  trousers(gid_l, sirwal_p, ease=0.012, ease_end=0.009, bag=0.004), legged=True))

    # FEET: Low folded-cuff buckskin Apache ndee boots
    gid_f = f'dsr_{sex}_peasant_boots'
    boot_p = P('smokebuck', 0.06, [B('bottom', 0.0, 0.018, 'solid', 'umber')], fabric='leather.buckskin')
    cuff_p = P('smokebuck', 0.06, [B('bottom', 0.0, 0.020, 'sadu_band', 'dragoncrimson', 'jusschalk', 0.04)], fabric='leather.buckskin')
    entries.append(dasri_assemble(gid_f, 'Low Folded-Cuff Buckskin Ndee Boots', 'feet', 'dasri',
                                  ndee_boots(gid_f, boot_p, cuff_paint=cuff_p, top=0.46, ease_top=0.015, upturned=True)))

    # BACK: Woven palm-rib agave-pina harvest basket seated proud on `_dorsal_pad` (NO anterior `pack_straps`!)
    gid_b = f'dsr_{sex}_peasant_basket'
    pad_p = P('smokebuck', 0.06, fabric='leather.buckskin')
    bp, dpad = dorsal_pad(gid_b, pad_p, z_offset=-0.015, size=(0.21, 0.044, 0.25), clearance=0.054)
    bsk_c = bp + np.array([0.0, 0.068, 0.0])
    bsk_p = P('maguey', 0.09, [
        B('top', 0.0, 0.025, 'sadu_band', 'dragoncrimson', 'goatblack', 0.05),
        B('bottom', 0.0, 0.022, 'solid', 'bark'),
    ], [PN(0.0, 1.0, 'checks', 'sand', 'maguey', 0.06)], fabric='straw.reed.plaited')
    bsk = blob(gid_b + '_basket', bsk_c, (0.24, 0.14, 0.28), bsk_p,
               n=18, rows=8, out=BACK_DIR, rigid_joint='Spine2')
    pina_p = P('verdigris', 0.07, [
        B('bottom', 0.0, 0.025, 'solid', 'smokebuck'),
        B('top', 0.0, 0.018, 'teeth', 'rabbitgold', 'verdigris', 0.03),
    ], [PN(0.0, 1.0, 'quilt', 'umber', 'verdigris', 0.045)])
    pinas = [
        blob(f'{gid_b}_pina_{idx}', bsk_c + np.array([dx_p, 0.004, 0.128 + (0.012 if idx == 1 else 0.0)]),
             (0.082, 0.078, 0.092), pina_p, n=12, rows=5, out=np.array([0.0, 0.0, 1.0]), rigid_joint='Spine2')
        for idx, dx_p in enumerate((-0.055, 0.0, 0.055))
    ]
    entries.append(dasri_assemble(gid_b, 'Palm-Rib Agave-Pina Harvest Basket', 'back', 'dasri',
                                  mark_rigid_dorsal([dpad, bsk, pinas])))
    return entries


# ===========================================================================================================
# 2. TOWN: Jabal Tower-Quarter Citizen (`town`)
# ===========================================================================================================
def _build_town(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
    )
    a, b, up, bk, left = head_frame()
    entries = []

    # HEAD: Embroidered qubba' pillbox + occipital liner (M) / silver-pinned shayla hood + liner (F)
    gid_h = f'dsr_{sex}_town_head'
    parts_h = []
    if sex == 'm':
        liner_p = P('ebadindigo', 0.04, [B('bottom', 0.0, 0.018, 'solid', 'jusschalk')], fabric=COTTON)
        parts_h.append(dasri_occipital_dome(gid_h + '_kufi_liner', liner_p, f_brow=0.62, f_low=-0.08, high=1.08, ease=0.0165))
        qubba_p = P('dragoncrimson', 0.04, [
            B('top', 0.0, 0.014, 'solid', 'rabbitgold'),
            B('bottom', 0.0, 0.012, 'solid', 'jusschalk'),
        ], [PN(0.0, 1.0, 'juss_qamariya', 'rabbitgold', 'dragoncrimson', 0.09)], fabric='cloth.silk')
        parts_h.append(tower_hat(gid_h + '_qubba', 0.110, lambda s: 1.0 + 0.04 * math.sin(s * math.pi),
                                 qubba_p, f=0.62, ease=0.0185, rows=8, n=36))
        coil_p = P('jusschalk', 0.05, [
            B('top', 0.0, 0.008, 'stripes', 'goatblack', 'jusschalk', 0.03),
            B('bottom', 0.0, 0.008, 'solid', 'ebadindigo'),
        ], fabric=COTTON)
        parts_h.append(crown_band(gid_h + '_keffiyeh_coil', coil_p, f0=0.61, f1=0.73, ease=0.022, flare=0.005, rows=6, n=36))
    else:
        shayla_p = P('ebadindigo', 0.04, [
            B('bottom', 0.0, 0.032, 'juss_qamariya', 'rabbitgold', 'dragoncrimson', 0.06),
        ], [
            PN(0.32, 0.68, 'hirz_filigree', 'silver', 'ebadindigo', 0.08, down=0.18),
        ], fabric='cloth.silk')
        liner_f = dasri_occipital_dome(gid_h + '_shayla_liner', shayla_p, f_brow=0.62, f_low=-0.08, high=1.08, ease=0.014)
        shayla = dasri_safe_hood(gid_h + '_shayla', shayla_p, ease=0.016, ease_low=0.018,
                                 open_front=0.88, low=-0.12, rows=12, n=36, peak=0.016)
        parts_h.extend([liner_f, shayla])
        c_pin = a + (b - a) * 0.63
        d_pin = left * 0.85 - bk * 0.52
        d_pin /= np.linalg.norm(d_pin)
        p_pin, _ = snap_on_part(shayla, c_pin + d_pin * 0.12, out_push=0.003)
        parts_h.append(rosette(gid_h + '_silver_pin', p_pin, d_pin, up,
                               0.017, P('silver', 0.02, [B('top', 0.0, 0.006, 'solid', 'oasisturq')], fabric='metal.iron'),
                               n=10, thick=0.005, rigid_joint='Head'))
    entries.append(dasri_assemble(gid_h, 'Jabal Tower-Quarter Qubba & Shayla', 'head', 'dasri', parts_h,
                                  covers_hair=True, covers_face=False))

    # TORSO: Single-wall multi-panel crimson sadriyya waistcoat + indigo Jabal robe (ZERO concentric trunk bleed!)
    gid_t = f'dsr_{sex}_town_robe'
    robe_bot = ANKLE + 0.08 if sex == 'f' else KNEE - 0.06
    bodice_frac = 0.34 if sex == 'f' else 0.42
    robe_p = P('ebadindigo', 0.04, [
        B('top', 0.0, 0.020, 'solid', 'jusschalk'),
        B('bottom', 0.0, 0.025, 'solid', 'jusschalk'),
        B('bottom', 0.025, 0.090, 'juss_qamariya', 'rabbitgold', 'ebadindigo', 0.07),
    ], [
        PN(0.0, 0.42, 'juss_qamariya', 'rabbitgold', 'dragoncrimson', 0.11, down=bodice_frac),
        PN(0.58, 1.0, 'juss_qamariya', 'rabbitgold', 'dragoncrimson', 0.11, down=bodice_frac),
        PN(0.42, 0.58, 'stripes', 'jusschalk', 'ebadindigo', 0.035),
    ], fabric=COTTON)
    robe = torso_tube(gid_t + '_robe', TOP + 0.008, robe_bot, 0.022, robe_p,
                      n=48, rows=22, hang_from=WAIST - 0.02, flare=0.15 if sex == 'f' else 0.12,
                      group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)

    sl_p = P('ebadindigo', 0.04, [
        B('bottom', 0.0, 0.022, 'solid', 'jusschalk'),
        B('bottom', 0.022, 0.070, 'juss_qamariya', 'rabbitgold', 'dragoncrimson', 0.045),
    ], fabric=COTTON)
    slvs = dasri_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.0088, rows=12)
    pre_expand_trunk_for_sleeves(robe, slvs)

    col = stand_collar(gid_t, P('jusschalk', 0.03, [B('top', 0.0, 0.009, 'solid', 'dragoncrimson')], fabric='cloth.silk'),
                       high=0.032)
    yoke_p = P('dragoncrimson', 0.04, [
        B('top', 0.0, 0.014, 'solid', 'jusschalk'),
        B('bottom', 0.0, 0.018, 'hirz_filigree', 'silver', 'dragoncrimson', 0.045),
    ], [PN(0.0, 1.0, 'juss_qamariya', 'rabbitgold', 'dragoncrimson', 0.10)], fabric='cloth.silk')
    yoke = dasri_proud_collar_yoke(gid_t + '_sadriyya_yoke', 0.114, yoke_p, [robe], drop=0.088, clearance=0.0096)

    sash_p = P('jusschalk', 0.04, [
        B('top', 0.0, 0.010, 'solid', 'rabbitgold'),
        B('bottom', 0.0, 0.010, 'solid', 'dragoncrimson'),
    ], [PN(0.0, 1.0, 'sadu_apache_chevron', 'dragoncrimson', 'ebadindigo', 0.06)], fabric='cloth.silk')
    belt = dasri_proud_belt(gid_t + '_belt', WAIST - 0.040, WAIST + 0.036, sash_p, [robe], clearance=0.0096)
    daggers = jambiya_daggers(
        gid_t, WAIST - 0.002, [belt, robe],
        hilt_paint=P('silver', 0.02, [B('top', 0.0, 0.012, 'solid', 'oasisturq')], fabric='metal.iron'),
        scabbard_paint=P('silver', 0.02, [B('bottom', 0.0, 0.025, 'hirz_filigree', 'silver', 'goatblack', 0.03)], fabric='metal.iron'),
    )
    c_hip = spine_at(WAIST - 0.030)
    d_lh = np.array([0.84, -0.54, 0.0]) / np.linalg.norm([0.84, -0.54, 0.0])
    qishr_c, q_out = snap_on_part(belt, c_hip + d_lh * 0.19, out_push=0.014)
    qishr = blob(gid_t + '_qishr_flask', qishr_c, (0.062, 0.042, 0.084),
                 P('nahhascopper', 0.02, [B('top', 0.0, 0.018, 'solid', 'silver')], fabric='metal.bronze'),
                 n=12, rows=5, out=q_out, role='trinket')
    qishr.no_conform = True
    entries.append(dasri_assemble(gid_t, 'Jabal Citizen Qamariya Waistcoat & Robe', 'torso', 'dasri',
                                  [robe, slvs, col, yoke, belt, daggers, qishr]))

    # GLOVES: Embroidered indigo & silver tiraz wrist cuffs
    gid_g = f'dsr_{sex}_town_cuffs'
    cuff_g_p = P('ebadindigo', 0.03, [
        B('top', 0.0, 0.012, 'solid', 'silver'),
        B('bottom', 0.0, 0.012, 'solid', 'jusschalk'),
    ], [PN(0.0, 1.0, 'hirz_filigree', 'silver', 'ebadindigo', 0.05)], fabric='cloth.silk')
    entries.append(dasri_assemble(gid_g, 'Jabal Embroidered Tiraz Wrist-Cuffs', 'gloves', 'dasri',
                                  dasri_bracers(gid_g, cuff_g_p, palm_paint=None, f0=0.64), bare_fingers=True))

    # LEGS: Striped indigo & chalk sirwal
    gid_l = f'dsr_{sex}_town_sirwal'
    sir_p = P('ebadindigo', 0.04, [
        B('bottom', 0.0, 0.035, 'juss_qamariya', 'jusschalk', 'dragoncrimson', 0.04),
    ], [PN(0.0, 1.0, 'vstripes', 'jusschalk', 'ebadindigo', 0.05)], fabric=COTTON)
    entries.append(dasri_assemble(gid_l, 'Jabal Striped Indigo-Chalk Sirwal', 'legs', 'dasri',
                                  trousers(gid_l, sir_p, ease=0.011, ease_end=0.009, bag=0.003), legged=True))

    # FEET: Burnished crimson & saddle zabur half-boots
    gid_f = f'dsr_{sex}_town_boots'
    zabur_p = P('saddle', 0.04, [
        B('bottom', 0.0, 0.016, 'solid', 'silver'),
    ], [PN(0.32, 0.68, 'juss_qamariya', 'rabbitgold', 'dragoncrimson', 0.07)], fabric='leather.polished')
    zabur_cuff = P('dragoncrimson', 0.04, [
        B('top', 0.0, 0.012, 'solid', 'silver'),
        B('bottom', 0.0, 0.016, 'hirz_filigree', 'silver', 'dragoncrimson', 0.04),
    ], fabric='leather.polished')
    entries.append(dasri_assemble(gid_f, 'Burnished Jabal Zabur Half-Boots', 'feet', 'dasri',
                                  ndee_boots(gid_f, zabur_p, cuff_paint=zabur_cuff, top=0.38, ease_top=0.015, upturned=True)))

    # BACK: Woven Sadu market satchel & rolled Jabal reed mat on `_dorsal_pad` (NO anterior `pack_straps`!)
    gid_b = f'dsr_{sex}_town_bag'
    bp, dpad = dorsal_pad(gid_b, P('saddle', 0.04, fabric='leather.polished'), z_offset=-0.02, size=(0.20, 0.042, 0.23), clearance=0.054)
    bag_c = bp + np.array([0.0, 0.056, -0.01])
    bag_p = P('goatblack', 0.06, [
        B('top', 0.0, 0.024, 'solid', 'dragoncrimson'),
        B('bottom', 0.0, 0.024, 'solid', 'jusschalk'),
    ], [PN(0.0, 1.0, 'sadu_apache_chevron', 'rabbitgold', 'goatblack', 0.12)], fabric=WOOL)
    bag = blob(gid_b + '_sadu_satchel', bag_c, (0.23, 0.11, 0.23), bag_p,
               n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    mat = tube(gid_b + '_reed_mat',
               [bag_c + np.array([-0.12, 0.008, 0.112]), bag_c + np.array([0.12, 0.008, 0.112])],
               0.030, P('maguey', 0.07, [B('top', 0.0, 0.025, 'solid', 'dragoncrimson'),
                                         B('bottom', 0.0, 0.025, 'solid', 'dragoncrimson')], fabric='straw.reed.plaited'),
               n=12, rigid_joint='Spine2')
    entries.append(dasri_assemble(gid_b, 'Jabal Sadu Market Satchel & Reed Mat', 'back', 'dasri',
                                  mark_rigid_dorsal([dpad, bag, mat])))
    return entries


# ===========================================================================================================
# 3. MEZCAL DISTILLER: Jabal & Arfwai Copper-Alembic Mezcalier (`mezcal_distiller`)
# ===========================================================================================================
def _build_mezcal_distiller(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE = core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE
    a, b, up, bk, _ = head_frame()
    entries = []

    # HEAD: Broad palm-and-buckskin conical_hat w/ occipital liner (`f_low = -0.08`, `covers_hair=True` on M & F!)
    gid_h = f'dsr_{sex}_mezcal_hat'
    liner = dasri_occipital_dome(
        gid_h + '_liner',
        P('charcoal', 0.05, [B('bottom', 0.0, 0.016, 'solid', 'rabbitgold')], fabric=COTTON),
        f_brow=0.62, f_low=-0.08, high=1.08, ease=0.0175,
    )
    brimhat = conical_hat(
        gid_h + '_brimhat',
        P('maguey', 0.08, [
            B('bottom', 0.0, 0.024, 'solid', 'smokebuck'),
            B('top', 0.0, 0.040, 'solid', 'nahhascopper'),
        ], [PN(0.0, 1.0, 'sadu_apache_chevron', 'rabbitgold', 'maguey', 0.12)], fabric='straw.reed.plaited'),
        f_base=0.64, f_top=1.08, r_base=0.25, r_top=0.016, rows=10, n=36,
    )
    sadu_band = crown_band(
        gid_h + '_sadu_band',
        P('dragoncrimson', 0.05, [], [PN(0.0, 1.0, 'sadu_band', 'rabbitgold', 'goatblack', 0.06)], fabric=WOOL),
        f0=0.62, f1=0.76, ease=0.021, flare=0.006, rows=5, n=36,
    )
    c_br = a + (b - a) * 0.68
    p_seal, _ = snap_on_part([sadu_band, brimhat], c_br - bk * 0.14, out_push=0.004)
    seal = rosette(gid_h + '_copper_seal', p_seal, -bk, up, 0.020,
                   P('nahhascopper', 0.02, [B('top', 0.0, 0.006, 'solid', 'rabbitgold')], fabric='metal.bronze'),
                   n=10, thick=0.006, rigid_joint='Head')
    entries.append(dasri_assemble(gid_h, 'Mezcalier Palm-and-Buckskin Sadu Hat', 'head', 'dasri',
                                  [liner, brimhat, sadu_band, seal], covers_hair=True, covers_face=False))

    # TORSO: Scorch-proof smoke-buckskin proud apron (`+11 mm` over chest & skirt!) + charcoal tunic + 3 jicaras
    gid_t = f'dsr_{sex}_mezcal_tunic'
    tun_p = P('charcoal', 0.06, [
        B('top', 0.0, 0.018, 'solid', 'rabbitgold'),
        B('bottom', 0.0, 0.024, 'sadu_band', 'rabbitgold', 'charcoal', 0.05),
    ], fabric=COTTON)
    tunic = torso_tube(gid_t + '_tunic', TOP + 0.008, KNEE - 0.045, 0.022, tun_p,
                       n=46, rows=20, hang_from=WAIST - 0.02, flare=0.13 if sex == 'f' else 0.11,
                       group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    sl_p = P('charcoal', 0.06, [
        B('bottom', 0.0, 0.032, 'solid', 'smokebuck'),
        B('bottom', 0.032, 0.046, 'solid', 'rabbitgold'),
    ], fabric=COTTON)
    slvs = dasri_sleeves(gid_t, 'elbow', 0.016, sl_p, ease_end=0.0115, rows=8)
    pre_expand_trunk_for_sleeves(tunic, slvs)

    col = stand_collar(gid_t, P('smokebuck', 0.05, [B('top', 0.0, 0.010, 'solid', 'nahhascopper')], fabric='leather.buckskin'),
                       high=0.030)
    apron_p = P('smokebuck', 0.06, [
        B('top', 0.0, 0.022, 'solid', 'nahhascopper'),
        B('bottom', 0.0, 0.026, 'buckskin_concho', 'silver', 'smokebuck', 0.06),
    ], [
        PN(0.10, 0.90, 'lorica_lames', 'nahhascopper', 'smokebuck', 0.16, down=0.45),
    ], fabric='leather.buckskin')
    apron_parts = dasri_proud_apron(gid_t, apron_p, [tunic], CHEST + 0.055, KNEE - 0.035, clearance=0.0110)

    belt_p = P('leather', 0.05, [
        B('top', 0.0, 0.009, 'solid', 'nahhascopper'),
        B('bottom', 0.0, 0.009, 'solid', 'nahhascopper'),
    ], fabric='leather.polished')
    belt = dasri_proud_belt(gid_t + '_belt', WAIST - 0.040, WAIST + 0.032, belt_p, [tunic] + apron_parts, clearance=0.0068)
    daggers = jambiya_daggers(
        gid_t, WAIST - 0.003, [belt, tunic],
        hilt_paint=P('nahhascopper', 0.02, fabric='metal.bronze'),
        scabbard_paint=P('nahhascopper', 0.02, [B('bottom', 0.0, 0.02, 'solid', 'rabbitgold')], fabric='metal.bronze'),
    )
    c_hip = spine_at(WAIST - 0.030)
    jicaras = []
    for gi, ang_g in enumerate((-0.58, -0.80, -1.02)):
        dg = np.array([math.sin(ang_g), -math.cos(ang_g), 0.0]) / np.linalg.norm([math.sin(ang_g), -math.cos(ang_g), 0.0])
        pg, g_out = snap_on_part(belt, c_hip + dg * 0.19 - np.array([0.0, 0.0, 0.010 * (gi % 2)]), out_push=0.012)
        jic = blob(f'{gid_t}_jicara_{gi}', pg, (0.046, 0.034, 0.050),
                   P('rabbitgold', 0.04, [B('top', 0.0, 0.014, 'solid', 'dragoncrimson')]),
                   n=10, rows=4, out=g_out, role='trinket')
        jic.no_conform = True
        jicaras.append(jic)
    p_hyd, _ = snap_on_part([apron_parts[0], tunic], chest_front(CHEST - 0.005, 0.035, x=0.052), out_push=0.008)
    hyd = tube(gid_t + '_hydrometer',
               [p_hyd - np.array([0.0, 0.0, 0.034]), p_hyd + np.array([0.0, 0.0, 0.034])],
               0.010, P('nahhascopper', 0.02, [B('top', 0.0, 0.014, 'solid', 'oasisturq')], fabric='metal.bronze'),
               n=10, rigid_joint='Spine2')
    hyd.no_conform = True
    entries.append(dasri_assemble(gid_t, 'Mezcalier Scorch-Buckskin Apron & Tasting-Gourd Belt', 'torso', 'dasri',
                                  [tunic, slvs, col, apron_parts, belt, daggers, jicaras, hyd]))

    # GLOVES: Heat-cured alembic gauntlets (sealed full hand protection expanded `+7.2 mm`)
    gid_g = f'dsr_{sex}_mezcal_gauntlets'
    gaunt_cuff = P('smokebuck', 0.05, [
        B('top', 0.0, 0.020, 'solid', 'nahhascopper'),
        B('bottom', 0.0, 0.016, 'solid', 'nahhascopper'),
    ], fabric='leather.buckskin')
    gaunt_palm = P('leather', 0.05, [B('top', 0.0, 0.012, 'solid', 'nahhascopper')], fabric='leather.polished')
    entries.append(dasri_assemble(gid_g, 'Heat-Cured Copper-Rimmed Alembic Gauntlets', 'gloves', 'dasri',
                                  dasri_bracers(gid_g, gaunt_cuff, palm_paint=gaunt_palm,
                                                concho_paint=P('nahhascopper', 0.02, fabric='metal.bronze'), f0=0.52)))

    # LEGS: Charcoal & buckskin-kneed distillery trousers
    gid_l = f'dsr_{sex}_mezcal_trousers'
    trou_p = P('charcoal', 0.06, [
        B('bottom', 0.0, 0.035, 'solid', 'rabbitgold'),
        B('top', 0.16, 0.30, 'solid', 'smokebuck'),
    ], fabric=COTTON)
    entries.append(dasri_assemble(gid_l, 'Mezcalier Buckskin-Kneed Distillery Trousers', 'legs', 'dasri',
                                  trousers(gid_l, trou_p, ease=0.012, ease_end=0.009, bag=0.004), legged=True))

    # FEET: Copper-studded knee ndee boots
    gid_f = f'dsr_{sex}_mezcal_boots'
    boot_p = P('smokebuck', 0.06, [B('bottom', 0.0, 0.018, 'solid', 'nahhascopper')], fabric='leather.buckskin')
    cuff_p = P('leather', 0.05, [
        B('top', 0.0, 0.014, 'solid', 'nahhascopper'),
        B('bottom', 0.0, 0.022, 'beads', 'nahhascopper', 'smokebuck', 0.035),
    ], fabric='leather.polished')
    entries.append(dasri_assemble(gid_f, 'Copper-Studded Mezcalier Ndee Boots', 'feet', 'dasri',
                                  ndee_boots(gid_f, boot_p, cuff_paint=cuff_p, top=0.72, upturned=True,
                                             concho_paint=P('nahhascopper', 0.02, fabric='metal.bronze'))))

    # BACK: Hammered nahhas copper alembic dome, cooling-coil & damajuana carboy on `_dorsal_pad` (NO `pack_straps`!)
    gid_b = f'dsr_{sex}_mezcal_alembic'
    frame_p = P('bark', 0.07, [
        B('top', 0.0, 0.020, 'solid', 'nahhascopper'),
        B('bottom', 0.0, 0.020, 'solid', 'nahhascopper'),
    ], fabric='leather.polished')
    bp, dpad = dorsal_pad(gid_b, frame_p, z_offset=-0.015, size=(0.23, 0.046, 0.27), clearance=0.054)
    pk_c = bp + np.array([0.0, 0.048, 0.0])
    rack = blob(gid_b + '_pack_frame', pk_c, (0.24, 0.085, 0.28), frame_p,
                n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    pot_c = pk_c + np.array([0.058, 0.038, 0.042])
    cop_p = P('nahhascopper', 0.02, [
        B('top', 0.0, 0.016, 'solid', 'rabbitgold'),
        B('bottom', 0.0, 0.016, 'solid', 'umber'),
    ], fabric='metal.bronze')
    pot = blob(gid_b + '_alembic_pot', pot_c, (0.115, 0.105, 0.135), cop_p,
               n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    coil_pts = [
        pot_c + np.array([0.034 * math.cos(k * 0.55 * math.pi),
                          0.034 + 0.020 * math.sin(k * 0.55 * math.pi),
                          0.060 - 0.015 * k])
        for k in range(13)
    ]
    coil = horn(gid_b + '_cooling_coil', coil_pts, 0.008, 0.007, cop_p, n=8, rows=13, rigid_joint='Spine2')
    dama_c = pk_c + np.array([-0.058, 0.038, -0.018])
    dama_p = P('emerald', 0.03, [
        B('bottom', 0.0, 0.065, 'net_mesh', 'maguey', 'emerald', 0.04),
        B('top', 0.0, 0.018, 'solid', 'nahhascopper'),
    ], fabric='beads.glass')
    dama = blob(gid_b + '_damajuana', dama_c, (0.112, 0.102, 0.158), dama_p,
                n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(dasri_assemble(gid_b, 'Hammered Nahhas Copper Alembic & Mezcal Damajuana Pack', 'back', 'dasri',
                                  mark_rigid_dorsal([dpad, rack, pot, coil, dama])))
    return entries


# ===========================================================================================================
# 4. TRAIN DROVER: Train of Jabal Salt & Borax Factor (`train_drover`)
# ===========================================================================================================
def _build_train_drover(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, ANKLE = core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.ANKLE
    a, b, up, bk, _ = head_frame()
    entries = []

    # HEAD: Full turban/keffiyeh + alkali-dust litham veil w/ double black goat-hair 'iqal (ch=True, cf=True)
    gid_h = f'dsr_{sex}_drover_turban'
    kef_p = P('jusschalk', 0.05, [
        B('bottom', 0.0, 0.038, 'sadu_apache_chevron', 'dragoncrimson', 'goatblack', 0.06),
    ], [PN(0.0, 1.0, 'checks', 'dragoncrimson', 'jusschalk', 0.045)], fabric=COTTON)
    lith_p = P('jusschalk', 0.05, [
        B('top', 0.0, 0.014, 'solid', 'dragoncrimson'),
        B('bottom', 0.0, 0.018, 'sadu_band', 'goatblack', 'jusschalk', 0.04),
    ], fabric=COTTON)
    parts_h = keffiyeh_iqal_head(gid_h, kef_p, litham_paint=lith_p)
    c_br = a + (b - a) * 0.68
    p_seal, _ = snap_on_part(parts_h[:3], c_br - bk * 0.13, out_push=0.004)
    parts_h.append(rosette(gid_h + '_train_seal', p_seal, -bk, up, 0.019,
                           P('brass', 0.02, [B('top', 0.0, 0.007, 'solid', 'dragoncrimson')], fabric='metal.gold'),
                           n=12, thick=0.006, rigid_joint='Head'))
    entries.append(dasri_assemble(gid_h, 'Train of Jabal Keffiyeh, Double Iqal & Alkali Litham', 'head', 'dasri', parts_h,
                                  covers_hair=True, covers_face=True))

    # TORSO: Single-wall black/crimson Bedouin bisht framing bleached juss-chalk tunic + lung-salt pouch & brass scales
    gid_t = f'dsr_{sex}_drover_bisht'
    bisht_robe_p = P('goatblack', 0.05, [
        B('top', 0.0, 0.022, 'solid', 'rabbitgold'),
        B('bottom', 0.0, 0.028, 'solid', 'dragoncrimson'),
        B('bottom', 0.028, 0.105, 'sadu_apache_chevron', 'dragoncrimson', 'goatblack', 0.07),
    ], [
        PN(0.39, 0.61, 'solid', 'jusschalk', 'jusschalk', 1.0),
        PN(0.35, 0.39, 'sadu_apache_chevron', 'rabbitgold', 'dragoncrimson', 0.07),
        PN(0.61, 0.65, 'sadu_apache_chevron', 'rabbitgold', 'dragoncrimson', 0.07),
    ], fabric='cloth.tent.black')
    bisht = torso_tube(gid_t + '_bisht', TOP + 0.008, ANKLE + 0.10, 0.022, bisht_robe_p,
                       n=50, rows=22, hang_from=WAIST - 0.02, flare=0.13,
                       group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    sl_p = P('goatblack', 0.05, [
        B('bottom', 0.0, 0.024, 'solid', 'rabbitgold'),
        B('bottom', 0.024, 0.080, 'sadu_apache_chevron', 'dragoncrimson', 'goatblack', 0.05),
    ], fabric='cloth.tent.black')
    slvs = dasri_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.0088, rows=12)
    pre_expand_trunk_for_sleeves(bisht, slvs)

    col = stand_collar(gid_t, P('dragoncrimson', 0.04, [B('top', 0.0, 0.010, 'solid', 'rabbitgold')], fabric=WOOL),
                       high=0.032)
    cumm_p = P('dragoncrimson', 0.05, [
        B('top', 0.0, 0.010, 'solid', 'rabbitgold'),
        B('bottom', 0.0, 0.010, 'solid', 'rabbitgold'),
    ], [PN(0.0, 1.0, 'sadu_apache_chevron', 'jusschalk', 'dragoncrimson', 0.06)], fabric=WOOL)
    belt = dasri_proud_belt(gid_t + '_belt', WAIST - 0.042, WAIST + 0.038, cumm_p, [bisht], clearance=0.0096)
    daggers = jambiya_daggers(
        gid_t, WAIST - 0.002, [belt, bisht],
        hilt_paint=P('brass', 0.02, fabric='metal.gold'),
        scabbard_paint=P('brass', 0.02, [B('bottom', 0.0, 0.022, 'solid', 'dragoncrimson')], fabric='metal.gold'),
    )
    c_hip = spine_at(WAIST - 0.028)
    accs = []
    for tag, d_v, p_acc in (
        ('lungsalt_pouch', np.array([0.82, -0.57, 0.0]),
         P('smokebuck', 0.05, [B('top', 0.0, 0.022, 'solid', 'halitepink')], fabric='leather.buckskin')),
        ('brass_scales', np.array([-0.82, -0.57, 0.0]),
         P('brass', 0.02, [B('bottom', 0.0, 0.016, 'solid', 'goatblack')], fabric='metal.gold')),
    ):
        dv = d_v / np.linalg.norm(d_v)
        p_a, d_out = snap_on_part(belt, c_hip + dv * 0.19, out_push=0.014)
        ac = blob(f'{gid_t}_{tag}', p_a, (0.068, 0.040, 0.080), p_acc, n=12, rows=5, out=d_out, role='trinket')
        ac.no_conform = True
        accs.append(ac)
    entries.append(dasri_assemble(gid_t, 'Train of Jabal Black-and-Crimson Bisht & Lung-Salt Sash', 'torso', 'dasri',
                                  [bisht, slvs, col, belt, daggers, accs]))

    # GLOVES: Salt-cured rawhide & Sadu camel-rein gloves (expanded `+7.2 mm` outside tapered sleeves)
    gid_g = f'dsr_{sex}_drover_gloves'
    cuff_g = P('sand', 0.06, [
        B('top', 0.0, 0.016, 'sadu_band', 'dragoncrimson', 'goatblack', 0.04),
        B('bottom', 0.0, 0.014, 'solid', 'brass'),
    ], fabric='leather.buckskin')
    entries.append(dasri_assemble(gid_g, 'Salt-Cured Camel-Rein Drover Gloves', 'gloves', 'dasri',
                                  dasri_bracers(gid_g, cuff_g, palm_paint=P('leather', 0.05, fabric='leather.polished'), f0=0.56)))

    # LEGS: Sadu-striped desert sirwal
    gid_l = f'dsr_{sex}_drover_sirwal'
    sir_p = P('jusschalk', 0.05, [
        B('bottom', 0.0, 0.055, 'sadu_apache_chevron', 'dragoncrimson', 'goatblack', 0.045),
    ], [PN(0.0, 1.0, 'vstripes', 'goatblack', 'jusschalk', 0.06)], fabric=COTTON)
    entries.append(dasri_assemble(gid_l, 'Train of Jabal Sadu-Striped Sirwal', 'legs', 'dasri',
                                  trousers(gid_l, sir_p, ease=0.010, ease_end=0.009, bag=0.0), legged=True))

    # FEET: Low-cut rawhide-sand Apache ndee alkali boots
    gid_f = f'dsr_{sex}_drover_boots'
    boot_p = P('sand', 0.06, [B('bottom', 0.0, 0.020, 'solid', 'goatblack')], fabric='leather.buckskin')
    cuff_p = P('goatblack', 0.05, [
        B('bottom', 0.0, 0.024, 'sadu_apache_chevron', 'dragoncrimson', 'jusschalk', 0.045),
        B('top', 0.0, 0.012, 'solid', 'rabbitgold'),
    ], fabric='leather.buckskin')
    entries.append(dasri_assemble(gid_f, 'Tall Rawhide-Sand Alkali Ndee Boots', 'feet', 'dasri',
                                  ndee_boots(gid_f, boot_p, cuff_paint=cuff_p, top=0.34, ease_top=0.015, upturned=True)))

    # BACK: Halite & borax slab-panniers + brass caravan tally-horn on `_dorsal_pad` (NO `pack_straps`!)
    gid_b = f'dsr_{sex}_drover_panniers'
    yoke_b_p = P('goatblack', 0.06, [], [
        PN(0.0, 1.0, 'sadu_apache_chevron', 'dragoncrimson', 'goatblack', 0.10),
    ], fabric='cloth.tent.black')
    bp, dpad = dorsal_pad(gid_b, yoke_b_p, z_offset=-0.015, size=(0.24, 0.046, 0.27), clearance=0.054)
    pk_c = bp + np.array([0.0, 0.046, 0.0])
    spad = blob(gid_b + '_saddle_pad', pk_c, (0.26, 0.085, 0.27), yoke_b_p,
                n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    halite_p = P('halitepink', 0.03, [
        B('top', 0.0, 0.025, 'solid', 'brucitewhite'),
        B('bottom', 0.0, 0.025, 'solid', 'smokebuck'),
    ], [PN(0.0, 1.0, 'juss_qamariya', 'white', 'halitepink', 0.09)], fabric='shell.nacre')
    slabs = [
        blob(f'{gid_b}_halite_slab_{tag}', pk_c + np.array([sd * 0.078, 0.036, 0.0]),
             (0.102, 0.082, 0.23), halite_p, n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2')
        for sd, tag in ((-1.0, 'R'), (1.0, 'L'))
    ]
    thorn = horn(gid_b + '_tally_horn',
                 [pk_c + np.array([-0.095, 0.035, 0.132]),
                  pk_c + np.array([0.0, 0.050, 0.158]),
                  pk_c + np.array([0.100, 0.032, 0.135])],
                 0.022, 0.008, P('brass', 0.02, [B('bottom', 0.0, 0.02, 'solid', 'dragoncrimson')], fabric='metal.gold'),
                 n=10, rows=8, rigid_joint='Spine2')
    entries.append(dasri_assemble(gid_b, 'Halite & Borax Slab-Panniers & Tally-Horn', 'back', 'dasri',
                                  mark_rigid_dorsal([dpad, spad, slabs, thorn])))
    return entries


# ===========================================================================================================
# 5. MANTIS INCENSE: Mantis Dragon's-Blood & Frankincense Harvester (`mantis_incense`)
# ===========================================================================================================
def _build_mantis_incense(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE = core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE
    a, b, _, bk, _ = head_frame()
    entries = []

    # HEAD: Resin-waxed cowl + occipital liner + crimson Apache headband w/ silver hirz brow-amulet (ch=True, cf=False)
    gid_h = f'dsr_{sex}_mantis_cowl'
    cowl_p = P('smokebuck', 0.05, [
        B('bottom', 0.0, 0.032, 'sadu_green', 'jusschalk', 'dragoncrimson', 0.06),
    ], fabric='cloth.oiled.alkali')
    band_p = P('dragoncrimson', 0.04, [
        B('top', 0.0, 0.007, 'solid', 'nahhascopper'),
        B('bottom', 0.0, 0.007, 'solid', 'nahhascopper'),
    ], [PN(0.0, 1.0, 'sadu_green', 'jusschalk', 'dragoncrimson', 0.06)], fabric=COTTON)
    liner = dasri_occipital_dome(gid_h + '_liner', cowl_p, f_brow=0.62, f_low=-0.08, high=1.08, ease=0.014)
    cowl = dasri_safe_hood(gid_h + '_wax_cowl', cowl_p, ease=0.016, ease_low=0.018, open_front=0.90, low=-0.12, rows=12, n=36)
    band_h = crown_band(gid_h + '_band', band_p, f0=0.61, f1=0.74, ease=0.0195, flare=0.003, rows=5, n=36)
    c_br = a + (b - a) * 0.67
    p_bh, _ = snap_on_part([band_h, cowl], c_br - bk * 0.13, out_push=0.005)
    parts_h = [liner, cowl, band_h] + hirz_amulet_box(
        gid_h + '_brow_hirz', p_bh, -bk, inlay='dragoncrimson', width=0.042, height=0.022, bells=False, rigid_joint='Head',
    )
    entries.append(dasri_assemble(gid_h, 'Mantis Resin-Waxed Cowl & Hirz Brow-Band', 'head', 'dasri', parts_h,
                                  covers_hair=True, covers_face=False))

    # TORSO: Deep dragon's-blood surcoat + proud 64-col baldric w/ hirz chest box, jambiya & myrrh pomander
    gid_t = f'dsr_{sex}_mantis_surcoat'
    sur_p = P('dragoncrimson', 0.04, [
        B('top', 0.0, 0.022, 'solid', 'nahhascopper'),
        B('bottom', 0.0, 0.025, 'solid', 'smokebuck'),
        B('bottom', 0.025, 0.095, 'sadu_green', 'jusschalk', 'dragoncrimson', 0.06),
    ], [
        PN(0.41, 0.59, 'sadu_green', 'rabbitgold', 'dragoncrimson', 0.12, down=0.45),
    ], fabric='cloth.oiled.alkali')
    surcoat = torso_tube(gid_t + '_surcoat', TOP + 0.008, KNEE - 0.045, 0.022, sur_p,
                         n=46, rows=22, hang_from=WAIST - 0.02, flare=0.13 if sex == 'f' else 0.11,
                         group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    sl_p = P('dragoncrimson', 0.04, [
        B('bottom', 0.0, 0.055, 'sadu_green', 'jusschalk', 'dragoncrimson', 0.045),
    ], fabric='cloth.oiled.alkali')
    slvs = dasri_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.0088, rows=12)
    pre_expand_trunk_for_sleeves(surcoat, slvs)

    col = stand_collar(gid_t, P('smokebuck', 0.04, [B('top', 0.0, 0.010, 'solid', 'nahhascopper')], fabric='cloth.oiled.alkali'),
                       high=0.032)
    baldric = dasri_proud_crossed_sash(
        gid_t + '_baldric',
        P('smokebuck', 0.05, [B('top', 0.0, 0.008, 'solid', 'nahhascopper'),
                              B('bottom', 0.0, 0.008, 'solid', 'nahhascopper')], fabric='leather.buckskin'),
        [surcoat], width=0.050, clearance=0.0102,
    )
    chest_hirz = hirz_amulet_box(
        gid_t + '_chest_hirz', chest_front(CHEST + 0.005, 0.038, x=0.012), FRONT,
        inlay='dragoncrimson', width=0.058, height=0.032, bells=True, rigid_joint='Spine2',
        host_parts=[baldric, surcoat], out_push=0.008,
    )
    belt_p = P('smokebuck', 0.05, [B('top', 0.0, 0.012, 'sadu_green', 'jusschalk', 'dragoncrimson', 0.04)], fabric='leather.buckskin')
    belt = dasri_proud_belt(gid_t + '_belt', WAIST - 0.038, WAIST + 0.030, belt_p, [surcoat, baldric], clearance=0.0082)
    daggers = jambiya_daggers(
        gid_t, WAIST - 0.003, [belt, surcoat],
        hilt_paint=P('nahhascopper', 0.02, fabric='metal.bronze'),
        scabbard_paint=P('silver', 0.02, [B('top', 0.0, 0.018, 'solid', 'dragoncrimson')], fabric='metal.iron'),
    )
    c_hip = spine_at(WAIST - 0.030)
    d_pom = np.array([-0.82, -0.57, 0.0]) / np.linalg.norm([-0.82, -0.57, 0.0])
    p_pom, pom_out = snap_on_part(belt, c_hip + d_pom * 0.19, out_push=0.013)
    pomander = blob(gid_t + '_myrrh_pomander', p_pom, (0.054, 0.048, 0.056),
                    P('nahhascopper', 0.02, [], [PN(0.0, 1.0, 'gold_grid', 'goatblack', 'nahhascopper', 0.03)], fabric='metal.bronze'),
                    n=12, rows=5, out=pom_out, role='trinket')
    pomander.no_conform = True
    entries.append(dasri_assemble(gid_t, "Mantis Dragon's-Blood Surcoat & Hirz Baldric", 'torso', 'dasri',
                                  [surcoat, slvs, col, baldric, chest_hirz, belt, daggers, pomander]))

    # GLOVES: Sap-resistant oiled harvester wraps (`+6.8 mm` proud of tapered sleeves)
    gid_g = f'dsr_{sex}_mantis_wraps'
    sap_p = P('smokebuck', 0.04, [
        B('top', 0.0, 0.016, 'sadu_green', 'jusschalk', 'dragoncrimson', 0.04),
        B('bottom', 0.0, 0.014, 'solid', 'dragoncrimson'),
    ], fabric='cloth.oiled.alkali')
    entries.append(dasri_assemble(gid_g, 'Mantis Sap-Resistant Harvester Wraps', 'gloves', 'dasri',
                                  dasri_bracers(gid_g, sap_p, palm_paint=P('charcoal', 0.04, fabric='cloth.oiled.alkali'), f0=0.54),
                                  bare_fingers=True))

    # LEGS: Monsoon-scrub gaiters & breeches
    gid_l = f'dsr_{sex}_mantis_leggings'
    leg_p = P('smokebuck', 0.05, [
        B('bottom', 0.0, 0.14, 'sadu_green', 'jusschalk', 'dragoncrimson', 0.05),
    ], fabric='cloth.oiled.alkali')
    entries.append(dasri_assemble(gid_l, 'Mantis Monsoon-Scrub Gaiter Breeches', 'legs', 'dasri',
                                  trousers(gid_l, leg_p, ease=0.012, ease_end=0.009, bag=0.004), legged=True))

    # FEET: Oiled cinnabar-trimmed cliff boots
    gid_f = f'dsr_{sex}_mantis_boots'
    boot_p = P('leather', 0.04, [B('bottom', 0.0, 0.018, 'solid', 'dragoncrimson')], fabric='leather.polished')
    cuff_p = P('dragoncrimson', 0.04, [
        B('bottom', 0.0, 0.024, 'sadu_green', 'jusschalk', 'dragoncrimson', 0.045),
        B('top', 0.0, 0.012, 'solid', 'nahhascopper'),
    ], fabric='leather.polished')
    entries.append(dasri_assemble(gid_f, 'Mantis Oiled Cinnabar-Trim Ndee Boots', 'feet', 'dasri',
                                  ndee_boots(gid_f, boot_p, cuff_paint=cuff_p, top=0.74, upturned=True)))

    # BACK: Wicker resin-tear chest heaped w/ cinnabar tears + brass censer on `_dorsal_pad` (NO `pack_straps`!)
    gid_b = f'dsr_{sex}_mantis_chest'
    bp, dpad = dorsal_pad(gid_b, P('smokebuck', 0.05, fabric='leather.buckskin'), z_offset=-0.015, size=(0.22, 0.044, 0.26), clearance=0.054)
    ch_c = bp + np.array([0.0, 0.062, 0.0])
    wicker_p = P('maguey', 0.08, [
        B('top', 0.0, 0.024, 'sadu_green', 'jusschalk', 'dragoncrimson', 0.05),
        B('bottom', 0.0, 0.022, 'solid', 'smokebuck'),
    ], [PN(0.0, 1.0, 'checks', 'smokebuck', 'maguey', 0.05)], fabric='straw.reed.plaited')
    wchest = blob(gid_b + '_wicker_chest', ch_c, (0.23, 0.135, 0.27), wicker_p,
                  n=18, rows=8, out=BACK_DIR, rigid_joint='Spine2')
    tears = [
        blob(f'{gid_b}_resin_tear_{idx}', ch_c + np.array([dx_r, 0.0, 0.128]),
             (0.068, 0.062, 0.064), P(col_r, 0.02, fabric='beads.glass'),
             n=10, rows=5, out=np.array([0.0, 0.0, 1.0]), rigid_joint='Spine2')
        for idx, (dx_r, col_r) in enumerate(((-0.052, 'dragoncrimson'), (0.0, 'amber'), (0.052, 'dragoncrimson')))
    ]
    censer = blob(gid_b + '_brass_censer', ch_c + np.array([-0.098, 0.014, -0.090]), (0.068, 0.068, 0.086),
                  P('nahhascopper', 0.02, [B('top', 0.0, 0.02, 'solid', 'rabbitgold')],
                    [PN(0.0, 1.0, 'gold_grid', 'goatblack', 'nahhascopper', 0.03)], fabric='metal.bronze'),
                  n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(dasri_assemble(gid_b, "Mantis Wicker Dragon's-Blood Chest & Brass Censer", 'back', 'dasri',
                                  mark_rigid_dorsal([dpad, wchest, tears, censer])))
    return entries


# ===========================================================================================================
# 6. CLAN HERDER: Free Qabila Dromedary & Goat Pastoralist (`clan_herder`)
# ===========================================================================================================
def _build_clan_herder(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    entries = []

    # HEAD: Patterned Apache headband over desert hair/braids (ch=False, cf=False)
    gid_h = f'dsr_{sex}_herder_headband'
    band_p = P('goatblack', 0.05, [
        B('top', 0.0, 0.006, 'solid', 'oasisturq'),
        B('bottom', 0.0, 0.006, 'solid', 'oasisturq'),
    ], [PN(0.0, 1.0, 'sadu_apache_chevron', 'dragoncrimson', 'goatblack', 0.07)], fabric=WOOL)
    concho_p = P('silver', 0.02, [B('top', 0.0, 0.006, 'solid', 'oasisturq')], fabric='metal.iron')
    entries.append(dasri_assemble(gid_h, 'Qabila Patterned Apache War-Headband', 'head', 'dasri',
                                  apache_war_headband(gid_h, band_p, concho_paint=concho_p, n_conchos=6, knot_tails=True),
                                  covers_hair=False, covers_face=False))

    # TORSO: Closed smoke-buckskin Apache war-shirt (`WAIST - 0.058`, `ease=0.024->0.019`) + ONE unified proud Sadu/buckskin yoke
    gid_t = f'dsr_{sex}_herder_warshirt'
    shirt_p = P('smokebuck', 0.06, [
        B('bottom', 0.0, 0.055, 'buckskin_concho', 'silver', 'smokebuck', 0.06),
    ], [
        PN(0.38, 0.62, 'sadu_apache_chevron', 'oasisturq', 'smokebuck', 0.14, down=0.34),
    ], fabric='leather.buckskin')
    ws_tube = torso_tube(gid_t + '_warshirt', TOP + 0.010, WAIST - 0.058, 0.024, shirt_p,
                         ease_bottom=0.019, n=46, rows=16, hull_from=CHEST + 0.02)
    ws_tube.cloth = None

    sl_p = P('smokebuck', 0.06, [
        B('bottom', 0.0, 0.040, 'buckskin_concho', 'oasisturq', 'smokebuck', 0.045),
    ], fabric='leather.buckskin')
    slvs = dasri_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.0088, rows=11)
    pre_expand_trunk_for_sleeves(ws_tube, slvs)

    col = stand_collar(gid_t, P('dragoncrimson', 0.04, [B('top', 0.0, 0.010, 'solid', 'oasisturq')], fabric=COTTON),
                       high=0.030)
    # Unified 52-col proud Sadu shoulder shawl + buckskin V-fringed war-yoke (`role='band'`, clamped medial to acromion)
    yoke_p = P('smokebuck', 0.06, [
        B('top', 0.0, 0.045, 'sadu_band', 'dragoncrimson', 'goatblack', 0.06),
        B('bottom', 0.0, 0.032, 'buckskin_concho', 'oasisturq', 'smokebuck', 0.05),
    ], fabric='leather.buckskin')
    yoke = apache_warshirt_yoke(gid_t, yoke_p, [ws_tube], drop=0.100, v_point=0.022, clearance=0.0098)

    belt_p = P('leather', 0.05, [], [
        PN(0.0, 1.0, 'buckskin_concho', 'silver', 'leather', 0.055),
    ], fabric='leather.polished')
    belt = dasri_proud_belt(gid_t + '_belt', WAIST - 0.042, WAIST + 0.030, belt_p, [ws_tube], clearance=0.0094)
    daggers = jambiya_daggers(
        gid_t, WAIST - 0.004, [belt, ws_tube],
        hilt_paint=P('silver', 0.02, [B('top', 0.0, 0.012, 'solid', 'oasisturq')], fabric='metal.iron'),
        scabbard_paint=P('silver', 0.02, fabric='metal.iron'),
    )
    p_wh, _ = snap_on_part([ws_tube] + yoke, chest_front(CHEST - 0.02, 0.035, x=-0.042), out_push=0.008)
    whistle = tube(gid_t + '_herd_whistle',
                   [p_wh - np.array([0.008, 0.0, 0.024]), p_wh + np.array([0.008, 0.0, 0.024])],
                   0.0085, P('bone', 0.03, [B('top', 0.0, 0.012, 'solid', 'oasisturq')]),
                   n=8, rigid_joint='Spine2')
    whistle.no_conform = True
    entries.append(dasri_assemble(gid_t, 'Fringed Buckskin Apache War-Shirt & Sadu Cape', 'torso', 'dasri',
                                  [ws_tube, slvs, col, yoke, belt, daggers, whistle]))

    # GLOVES: Beaded buckskin & turquoise concho cuffs (`+6.8 mm` proud of tapered sleeves)
    gid_g = f'dsr_{sex}_herder_cuffs'
    cuff_g = P('smokebuck', 0.06, [
        B('top', 0.0, 0.014, 'solid', 'oasisturq'),
        B('bottom', 0.0, 0.014, 'solid', 'dragoncrimson'),
    ], [PN(0.0, 1.0, 'buckskin_concho', 'silver', 'smokebuck', 0.05)], fabric='leather.buckskin')
    entries.append(dasri_assemble(gid_g, 'Beaded Buckskin & Turquoise Concho Cuffs', 'gloves', 'dasri',
                                  dasri_bracers(gid_g, cuff_g, palm_paint=None, concho_paint=concho_p, f0=0.58),
                                  bare_fingers=True))

    # LEGS: Sirwal + beaded buckskin breechclout apron
    gid_l = f'dsr_{sex}_herder_clout'
    sir_p = P('goatblack', 0.05, [B('bottom', 0.0, 0.035, 'sadu_band', 'dragoncrimson', 'jusschalk', 0.04)], fabric=COTTON)
    clout_p = P('smokebuck', 0.06, [
        B('bottom', 0.0, 0.050, 'sadu_apache_chevron', 'oasisturq', 'dragoncrimson', 0.05),
    ], [PN(0.0, 1.0, 'buckskin_concho', 'silver', 'smokebuck', 0.08)], fabric='leather.buckskin')
    entries.append(dasri_assemble(gid_l, 'Qabila Sirwal & Beaded Buckskin Breechclout', 'legs', 'dasri',
                                  breechclout_sirwal(gid_l, sir_p, clout_p), legged=True))

    # FEET: Knee-high folded-top ndee cactus-boots
    gid_f = f'dsr_{sex}_herder_boots'
    boot_p = P('smokebuck', 0.06, [B('bottom', 0.0, 0.018, 'solid', 'umber')], fabric='leather.buckskin')
    cuff_p = P('smokebuck', 0.06, [
        B('bottom', 0.0, 0.028, 'buckskin_concho', 'oasisturq', 'smokebuck', 0.045),
        B('top', 0.0, 0.012, 'solid', 'dragoncrimson'),
    ], fabric='leather.buckskin')
    entries.append(dasri_assemble(gid_f, 'Knee-High Folded-Top Apache Ndee Cactus-Boots', 'feet', 'dasri',
                                  ndee_boots(gid_f, boot_p, cuff_paint=cuff_p, top=0.82, upturned=True, concho_paint=concho_p)))

    # BACK: Goat-hide qirba waterskin & coiled camel lasso on `_dorsal_pad` (NO `pack_straps`!)
    gid_b = f'dsr_{sex}_herder_waterskin'
    bp, dpad = dorsal_pad(gid_b, P('smokebuck', 0.06, fabric='leather.buckskin'), z_offset=-0.015, size=(0.20, 0.044, 0.25), clearance=0.055)
    ws_c = bp + np.array([0.0, 0.058, -0.008])
    qirba_p = P('leather', 0.06, [
        B('top', 0.0, 0.028, 'sadu_band', 'dragoncrimson', 'jusschalk', 0.04),
        B('bottom', 0.0, 0.024, 'solid', 'nahhascopper'),
    ], fabric='leather.polished')
    qirba = blob(gid_b + '_qirba_waterskin', ws_c, (0.20, 0.115, 0.28), qirba_p,
                 n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    lasso_pts = [
        ws_c + np.array([0.090 * math.cos(an), 0.046, 0.090 * math.sin(an)])
        for an in np.linspace(0.0, 2.0 * math.pi, 15)
    ]
    lasso = horn(gid_b + '_camel_lasso', lasso_pts, 0.014, 0.014,
                 P('goatblack', 0.07, [B('top', 0.0, 0.02, 'stripes', 'jusschalk', 'goatblack', 0.03)], fabric='cloth.tent.black'),
                 n=8, rows=15, rigid_joint='Spine2')
    entries.append(dasri_assemble(gid_b, 'Goat-Hide Qirba Waterskin & Camel Lasso', 'back', 'dasri',
                                  mark_rigid_dorsal([dpad, qirba, lasso])))
    return entries


# ===========================================================================================================
# 7. WALKER: Chakipunku & Caliche Salt-Flat Trail-Runner (`walker`)
# ===========================================================================================================
def _build_walker(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE = core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE
    entries = []

    # HEAD: Indigo/gold glare litham turban + veil (ch=True, cf=True)
    gid_h = f'dsr_{sex}_walker_litham'
    kef_p = P('ebadindigo', 0.04, [
        B('bottom', 0.0, 0.035, 'sadu_apache_chevron', 'rabbitgold', 'ebadindigo', 0.06),
        B('top', 0.0, 0.020, 'solid', 'rabbitgold'),
    ], fabric=COTTON)
    iq_p = P('rabbitgold', 0.04, [B('top', 0.0, 0.008, 'stripes', 'ebadindigo', 'rabbitgold', 0.025)], fabric=WOOL)
    lith_p = P('ebadindigo', 0.04, [
        B('top', 0.0, 0.016, 'solid', 'rabbitgold'),
        B('bottom', 0.0, 0.022, 'sadu_band', 'rabbitgold', 'ebadindigo', 0.04),
    ], fabric=COTTON)
    parts_h = keffiyeh_iqal_head(gid_h, kef_p, iqal_paint=iq_p, litham_paint=lith_p)
    entries.append(dasri_assemble(gid_h, 'Caliche Salt-Glare Indigo & Gold Litham', 'head', 'dasri', parts_h,
                                  covers_hair=True, covers_face=True))

    # TORSO: Wind-streamlined woad-indigo robe (`KNEE - 0.045` -> `long=True`) + proud plaid cummerbund & star-compass
    gid_t = f'dsr_{sex}_walker_robe'
    robe_p = P('ebadindigo', 0.04, [
        B('top', 0.0, 0.020, 'solid', 'rabbitgold'),
        B('bottom', 0.0, 0.025, 'solid', 'rabbitgold'),
        B('bottom', 0.025, 0.088, 'sadu_apache_chevron', 'rabbitgold', 'ebadindigo', 0.06),
    ], [
        PN(0.44, 0.56, 'chevrons', 'rabbitgold', 'ebadindigo', 0.07, down=0.42),
    ], fabric=COTTON)
    robe = torso_tube(gid_t + '_robe', TOP + 0.008, KNEE - 0.045, 0.022, robe_p,
                      n=46, rows=21, hang_from=WAIST - 0.02, flare=0.13 if sex == 'f' else 0.11,
                      group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    sl_p = P('ebadindigo', 0.04, [
        B('bottom', 0.0, 0.045, 'tartan', 'rabbitgold', 'ebadindigo', 0.04),
    ], fabric=COTTON)
    slvs = dasri_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.0088, rows=12)
    pre_expand_trunk_for_sleeves(robe, slvs)

    col = stand_collar(gid_t, P('rabbitgold', 0.04, [B('top', 0.0, 0.010, 'solid', 'ebadindigo')], fabric=COTTON),
                       high=0.032)
    plaid_p = P('rabbitgold', 0.05, [
        B('top', 0.0, 0.010, 'solid', 'jusschalk'),
        B('bottom', 0.0, 0.010, 'solid', 'dragoncrimson'),
    ], [PN(0.0, 1.0, 'tartan', 'ebadindigo', 'rabbitgold', 0.07)], fabric=WOOL)
    belt = dasri_proud_belt(gid_t + '_belt', WAIST - 0.042, WAIST + 0.040, plaid_p, [robe], clearance=0.0094)
    daggers = jambiya_daggers(
        gid_t, WAIST - 0.002, [belt, robe],
        hilt_paint=P('brass', 0.02, fabric='metal.gold'),
        scabbard_paint=P('smokebuck', 0.05, [B('bottom', 0.0, 0.022, 'solid', 'brass')]),
    )
    p_comp, comp_out = snap_on_part(robe, chest_front(CHEST + 0.005, 0.032, x=0.0), out_push=0.006)
    comp = rosette(gid_t + '_star_compass', p_comp, comp_out, np.array([1.0, 0.0, 0.0]), 0.029,
                   P('brass', 0.02, [], [PN(0.0, 1.0, 'rays', 'oasisturq', 'brass', 0.05)], fabric='metal.gold'),
                   n=14, thick=0.008, rigid_joint='Spine2')
    comp.no_conform = True
    c_hip = spine_at(WAIST - 0.030)
    d_hn = np.array([-0.86, -0.51, 0.0]) / np.linalg.norm([-0.86, -0.51, 0.0])
    p_hn, _ = snap_on_part(belt, c_hip + d_hn * 0.19, out_push=0.012)
    nhorn = horn(gid_t + '_nitrate_horn',
                 [p_hn + np.array([0.0, -0.016, 0.040]), p_hn, p_hn + np.array([-0.012, 0.030, -0.048])],
                 0.018, 0.006, P('bone', 0.03, [B('top', 0.0, 0.018, 'solid', 'brass')]),
                 n=10, rows=7, rigid_joint='Spine1', role='trinket')
    nhorn.no_conform = True
    entries.append(dasri_assemble(gid_t, 'Caliche Trail-Runner Woad Robe & Star-Compass', 'torso', 'dasri',
                                  [robe, slvs, col, belt, daggers, comp, nhorn]))

    # GLOVES: Wind-bound indigo & rawhide runner wraps (`+6.8 mm` proud of tapered sleeves)
    gid_g = f'dsr_{sex}_walker_wraps'
    w_p = P('ebadindigo', 0.04, [
        B('top', 0.0, 0.014, 'solid', 'rabbitgold'),
        B('bottom', 0.0, 0.014, 'solid', 'sand'),
    ], fabric=COTTON)
    entries.append(dasri_assemble(gid_g, 'Trail-Runner Wind-Bound Wrist-Wraps', 'gloves', 'dasri',
                                  dasri_bracers(gid_g, w_p, palm_paint=None, f0=0.56), bare_fingers=True))

    # LEGS: Shin-bound woad-indigo sirwal
    gid_l = f'dsr_{sex}_walker_sirwal'
    sir_p = P('ebadindigo', 0.04, [
        B('bottom', 0.0, 0.12, 'stripes', 'rabbitgold', 'sand', 0.03),
    ], fabric=COTTON)
    entries.append(dasri_assemble(gid_l, 'Shin-Bound Caliche Trail Sirwal', 'legs', 'dasri',
                                  trousers(gid_l, sir_p, ease=0.011, ease_end=0.009, bag=0.004), legged=True))

    # FEET: Rawhide-soled caliche ndee trail boots
    gid_f = f'dsr_{sex}_walker_boots'
    boot_p = P('sand', 0.06, [B('bottom', 0.0, 0.020, 'solid', 'jusschalk')], fabric='leather.buckskin')
    cuff_p = P('ebadindigo', 0.05, [
        B('bottom', 0.0, 0.024, 'tartan', 'rabbitgold', 'ebadindigo', 0.04),
        B('top', 0.0, 0.012, 'solid', 'rabbitgold'),
    ], fabric='leather.buckskin')
    entries.append(dasri_assemble(gid_f, 'Rawhide-Soled Caliche Ndee Trail Boots', 'feet', 'dasri',
                                  ndee_boots(gid_f, boot_p, cuff_paint=cuff_p, top=0.78, upturned=True, wraps=2,
                                             wrap_paint=P('rabbitgold', 0.05, fabric='leather.buckskin'))))

    # BACK: Twin agave trail-canteens & corded chuno/salt sack on `_dorsal_pad` (NO `pack_straps`!)
    gid_b = f'dsr_{sex}_walker_pack'
    bp, dpad = dorsal_pad(gid_b, P('smokebuck', 0.05, fabric='leather.buckskin'), z_offset=-0.015, size=(0.21, 0.044, 0.25), clearance=0.054)
    pk_c = bp + np.array([0.0, 0.054, 0.0])
    sack_p = P('sand', 0.07, [
        B('top', 0.0, 0.025, 'tartan', 'ebadindigo', 'rabbitgold', 0.05),
        B('bottom', 0.0, 0.025, 'solid', 'smokebuck'),
    ], fabric='cloth.weave.burlap')
    sack = blob(gid_b + '_chuno_sack', pk_c, (0.20, 0.11, 0.26), sack_p,
                n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    cant_p = P('smokebuck', 0.05, [
        B('top', 0.0, 0.018, 'solid', 'brass'),
        B('bottom', 0.0, 0.018, 'solid', 'ebadindigo'),
    ], fabric='leather.buckskin')
    canteens = [
        blob(f'{gid_b}_canteen_{tag}', pk_c + np.array([sd * 0.090, 0.020, -0.018]),
             (0.074, 0.064, 0.128), cant_p, n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2')
        for sd, tag in ((-1.0, 'R'), (1.0, 'L'))
    ]
    entries.append(dasri_assemble(gid_b, 'Twin Agave Trail-Canteens & Salt Runner Pack', 'back', 'dasri',
                                  mark_rigid_dorsal([dpad, sack, canteens])))
    return entries


# ===========================================================================================================
# 8. BADLAND PROSPECTOR: Rifar al-Dhahab High-Wadi Gold & Kimberlite Panner (`badland_prospector`)
# ===========================================================================================================
def _build_badland_prospector(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE = core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE
    entries = []

    # HEAD: Fleece-lined pointed_cap + occipital liner + safe keffiyeh scarf (`f_brow >= 0.62`, `f_low = -0.08`)
    gid_h = f'dsr_{sex}_prospector_cap'
    cap_p = P('umber', 0.07, [
        B('bottom', 0.0, 0.028, 'solid', 'bone'),
        B('top', 0.0, 0.030, 'solid', 'rabbitgold'),
    ], fabric='fur.wolf')
    wrap_p = P('ebadindigo', 0.05, [
        B('top', 0.0, 0.008, 'solid', 'rabbitgold'),
        B('bottom', 0.0, 0.008, 'solid', 'bone'),
    ], [PN(0.0, 1.0, 'sadu_apache_chevron', 'rabbitgold', 'ebadindigo', 0.07)], fabric=WOOL)
    parts_h = [
        dasri_occipital_dome(gid_h + '_liner', wrap_p, f_brow=0.62, f_low=-0.08, high=1.08, ease=0.014),
        dasri_safe_hood(gid_h + '_keffiyeh_scarf', wrap_p, ease=0.016, ease_low=0.018, open_front=0.92, low=-0.12, rows=11, n=34),
        tower_hat(gid_h + '_pointed_cap', 0.160, lambda s: (1.0 - 0.72 * (s ** 1.35)), cap_p, f=0.62, ease=0.019, rows=10, n=34),
        crown_band(gid_h + '_fleece_brim', P('bone', 0.09, fabric='fur.wolf'), f0=0.61, f1=0.72, ease=0.022, flare=0.004, rows=5, n=34),
    ]
    entries.append(dasri_assemble(gid_h, 'High-Wadi Fleece Pointed Cap & Keffiyeh Wrap', 'head', 'dasri', parts_h,
                                  covers_hair=True, covers_face=False))

    # TORSO: Quilted lichen-wool coat (`KNEE - 0.045` -> `long=True`) + proud fleece collar + proud baldric
    gid_t = f'dsr_{sex}_prospector_coat'
    coat_p = P('olive', 0.06, [
        B('top', 0.0, 0.024, 'solid', 'rabbitgold'),
        B('bottom', 0.0, 0.032, 'solid', 'bone'),
        B('bottom', 0.032, 0.090, 'sadu_apache_chevron', 'rabbitgold', 'ebadindigo', 0.06),
    ], [
        PN(0.0, 0.38, 'diamond_quilt', 'umber', 'olive', 0.16),
        PN(0.62, 1.0, 'diamond_quilt', 'umber', 'olive', 0.16),
        PN(0.38, 0.62, 'diamond_quilt', 'rabbitgold', 'ebadindigo', 0.16),
    ], fabric='cloth.quilted.diamond')
    coat = torso_tube(gid_t + '_coat', TOP + 0.008, KNEE - 0.045, 0.023, coat_p,
                      n=46, rows=20, hang_from=WAIST - 0.02, flare=0.13 if sex == 'f' else 0.11,
                      group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    sl_p = P('olive', 0.06, [
        B('bottom', 0.0, 0.040, 'solid', 'bone'),
        B('bottom', 0.040, 0.058, 'solid', 'rabbitgold'),
    ], fabric=WOOL)
    slvs = dasri_sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.0088, rows=12)
    pre_expand_trunk_for_sleeves(coat, slvs)

    col = stand_collar(gid_t, P('bone', 0.08, [B('top', 0.0, 0.010, 'solid', 'rabbitgold')], fabric='fur.wolf'),
                       high=0.030)
    fleece_col = dasri_proud_collar_yoke(
        gid_t + '_fleece_collar', 0.092,
        P('bone', 0.09, [B('bottom', 0.0, 0.016, 'solid', 'rabbitgold')], fabric='fur.wolf'),
        [coat], drop=0.068, clearance=0.0094,
    )
    baldric = dasri_proud_crossed_sash(
        gid_t + '_baldric',
        P('leather', 0.05, [B('top', 0.0, 0.008, 'solid', 'rabbitgold'),
                            B('bottom', 0.0, 0.008, 'solid', 'rabbitgold')], fabric='leather.polished'),
        [coat, fleece_col], width=0.048, clearance=0.0076,
    )
    p_vial, _ = snap_on_part([baldric, coat], chest_front(CHEST + 0.008, 0.038, x=0.026), out_push=0.008)
    vial = tube(gid_t + '_kimberlite_vial',
                [p_vial - np.array([0.0, 0.0, 0.028]), p_vial + np.array([0.0, 0.0, 0.028])],
                0.012, P('moonglass', 0.02, [B('top', 0.0, 0.014, 'solid', 'silver'),
                                             B('bottom', 0.0, 0.014, 'solid', 'silver')], fabric='glass.moonglass.leaded'),
                n=10, rigid_joint='Spine2')
    vial.no_conform = True

    belt_p = P('leather', 0.05, [B('top', 0.0, 0.010, 'solid', 'brass')], fabric='leather.polished')
    belt = dasri_proud_belt(gid_t + '_belt', WAIST - 0.038, WAIST + 0.032, belt_p, [coat, baldric], clearance=0.0082)
    daggers = jambiya_daggers(
        gid_t, WAIST - 0.003, [belt, coat],
        hilt_paint=P('bone', 0.04, [B('top', 0.0, 0.012, 'solid', 'brass')]),
        scabbard_paint=P('leather', 0.05, [B('bottom', 0.0, 0.022, 'solid', 'rabbitgold')]),
    )
    c_hip = spine_at(WAIST - 0.030)
    d_sc = np.array([0.84, -0.54, 0.0]) / np.linalg.norm([0.84, -0.54, 0.0])
    p_sc, sc_out = snap_on_part(belt, c_hip + d_sc * 0.19, out_push=0.013)
    pouch = blob(gid_t + '_gold_scales_pouch', p_sc, (0.070, 0.040, 0.078),
                 P('smokebuck', 0.05, [B('top', 0.0, 0.020, 'solid', 'rabbitgold')], fabric='leather.buckskin'),
                 n=12, rows=5, out=sc_out, role='trinket')
    pouch.no_conform = True
    entries.append(dasri_assemble(gid_t, 'Rifar Quilted High-Wadi Coat & Kimberlite Vial Baldric', 'torso', 'dasri',
                                  [coat, slvs, col, fleece_col, baldric, vial, belt, daggers, pouch]))

    # GLOVES: Oiled gravel-panning leather cuffs (`+6.8 mm` proud of tapered sleeves)
    gid_g = f'dsr_{sex}_prospector_cuffs'
    cuff_g = P('leather', 0.05, [
        B('top', 0.0, 0.018, 'solid', 'bone'),
        B('bottom', 0.0, 0.014, 'solid', 'rabbitgold'),
    ], fabric='leather.polished')
    entries.append(dasri_assemble(gid_g, 'Gravel-Panning Oiled Leather Cuffs', 'gloves', 'dasri',
                                  dasri_bracers(gid_g, cuff_g, palm_paint=P('smokebuck', 0.05, fabric='leather.buckskin'), f0=0.54),
                                  bare_fingers=True))

    # LEGS: Wool trousers w/ buckskin knees
    gid_l = f'dsr_{sex}_prospector_trousers'
    trou_p = P('umber', 0.06, [
        B('bottom', 0.0, 0.035, 'solid', 'ebadindigo'),
        B('top', 0.16, 0.30, 'solid', 'smokebuck'),
    ], fabric=WOOL)
    entries.append(dasri_assemble(gid_l, 'High-Wadi Buckskin-Kneed Wool Trousers', 'legs', 'dasri',
                                  trousers(gid_l, trou_p, ease=0.012, ease_end=0.009, bag=0.004), legged=True))

    # FEET: Lug-welt fleece-top ndee mountain boots
    gid_f = f'dsr_{sex}_prospector_boots'
    sole_p = P('soot', 0.09, [B('top', 0.0, 0.014, 'solid', 'rabbitgold')])
    boot_p = P('leather', 0.05, [B('bottom', 0.0, 0.018, 'solid', 'umber')], fabric='leather.polished')
    cuff_p = P('bone', 0.09, [B('bottom', 0.0, 0.018, 'solid', 'ebadindigo')], fabric='fur.wolf')
    entries.append(dasri_assemble(gid_f, 'Lug-Welt Fleece-Cuffed Prospector Boots', 'feet', 'dasri',
                                  ndee_boots(gid_f, boot_p, sole_paint=sole_p, cuff_paint=cuff_p, top=0.70, upturned=True)))

    # BACK: Wooden/copper placer batea gold-pan & iron pickaxe pack on `_dorsal_pad` (NO `pack_straps`!)
    gid_b = f'dsr_{sex}_prospector_panpack'
    bp, dpad = dorsal_pad(gid_b, P('leather', 0.05, fabric='leather.polished'), z_offset=-0.015, size=(0.22, 0.044, 0.26), clearance=0.055)
    pk_c = bp + np.array([0.0, 0.056, 0.0])
    ruck_p = P('umber', 0.06, [
        B('top', 0.0, 0.024, 'sadu_apache_chevron', 'rabbitgold', 'ebadindigo', 0.05),
        B('bottom', 0.0, 0.022, 'solid', 'leather'),
    ], fabric=WOOL)
    ruck = blob(gid_b + '_rucksack', pk_c, (0.22, 0.115, 0.27), ruck_p,
                n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    pan_p = P('bark', 0.05, [
        B('bottom', 0.0, 0.022, 'solid', 'nahhascopper'),
    ], [PN(0.0, 1.0, 'orb', 'rabbitgold', 'bark', 0.16)], fabric='leather.polished')
    pan = rosette(gid_b + '_batea_pan', pk_c + np.array([0.0, 0.058, 0.012]),
                  BACK_DIR, np.array([1.0, 0.0, 0.0]),
                  0.150, pan_p, n=22, thick=0.016, rigid_joint='Spine2')
    h_bot = pk_c + np.array([-0.070, 0.068, -0.108])
    h_top = pk_c + np.array([0.048, 0.068, 0.088])
    haft = tube(gid_b + '_pick_haft', [h_bot, h_top], 0.012, P('bark', 0.06), n=8, rigid_joint='Spine2')
    phead = horn(gid_b + '_pick_head',
                 [h_top + np.array([-0.064, 0.005, 0.016]), h_top, h_top + np.array([0.060, 0.005, -0.028])],
                 0.014, 0.005, P('iron', 0.03, [B('top', 0.0, 0.02, 'solid', 'steel')], fabric='metal.iron'),
                 n=8, rows=7, rigid_joint='Spine2')
    entries.append(dasri_assemble(gid_b, 'Rifar Placer Batea Gold-Pan & Pickaxe Pack', 'back', 'dasri',
                                  mark_rigid_dorsal([dpad, ruck, pan, haft, phead])))
    return entries


def build_dasri_jabal_bowl():
    entries = []
    for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
        entries.extend(_build_peasant(sex, body_id))
        entries.extend(_build_town(sex, body_id))
        entries.extend(_build_mezcal_distiller(sex, body_id))
        entries.extend(_build_train_drover(sex, body_id))
        entries.extend(_build_mantis_incense(sex, body_id))
        entries.extend(_build_clan_herder(sex, body_id))
        entries.extend(_build_walker(sex, body_id))
        entries.extend(_build_badland_prospector(sex, body_id))
    return entries
