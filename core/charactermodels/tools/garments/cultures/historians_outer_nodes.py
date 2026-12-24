"""Order of Historians Outer Nodes & Clandestine Chapters Wardrobe Kit (`historians`).

Implements Module 4 of the Xanadu/Order Garment Expansion (`HM-11`..`HM-19` — 7 Outer-Node Tiers
across male `mpfb_male` and female `mpfb_female` bodies, 44 pieces total):
1. `maritime_almanacker` (`HM-11` Iziz / Porta Marr & `HM-12` Kautoa Ring-Sea Almanac-Keeper)
2. `astronomer_monk` (`HM-13` Jimjam, Dilihan & Skywatch Observatory Monk)
3. `ria_expeditionary` (`HM-14` Silkhead / Ria Valley & `HM-15` Roketstad Salvage Buyer)
4. `lux_envoy` (`HM-16` Lux `TOLERATED` Diplomatic Envoy & *Anker Clock* Synchronizer)
5. `tethis_diver` (`HM-17` Dalab Context-Drift Watcher & Ys / Tethis Lagoon Rubbing Diver)
6. `lu_tze_melon_monk` (`HM-18` Blakhed & The Labyrinth — Lu-Tze, "The Melon Monk" / *Mwng Melyn*)
7. `voth_underground` (`HM-19` Voth, Shim & Nazar `PERSECUTED` Clandestine Underground Operative)
"""
import math
import sys
from pathlib import Path
import numpy as np

CULTURES_DIR = Path(__file__).resolve().parent
ROOT = CULTURES_DIR.parents[2]
if str(ROOT / 'tools') not in sys.path:
    sys.path.insert(0, str(ROOT / 'tools'))
if str(CULTURES_DIR) not in sys.path:
    sys.path.insert(0, str(CULTURES_DIR))

from garments import core
from garments.core import (
    L, R, FRONT, set_body, spine_at, first_hit, head_frame,
    surface_out, chest_front, assemble_garment
)
from garments.paint import P, B, PN, COTTON, WOOL
from garments.types.torso import torso_tube, collar, stand_collar, collar_disc, pauldron
from garments.types.limbs import sleeve, sleeves
from garments.types.footwear import boots
from garments.types.headgear import (
    head_rings, sculpted_faceplate, hood, brim,
    tower_hat, crown_band, horn
)
from garments.types.accoutrements import (
    blob, pack_straps, button_row, tube, rosette
)
if __package__:
    from .historians import (
        BACK_DIR,
        _order_skullcap,
        _order_mitre_cap,
        _host_anchor,
        _proud_belt,
        _proud_pouch_belt,
        _proud_sash_with_tail,
        _order_dorsal_pad,
        _lock_rigid_pack,
    )
else:
    from historians import (
        BACK_DIR,
        _order_skullcap,
        _order_mitre_cap,
        _host_anchor,
        _proud_belt,
        _proud_pouch_belt,
        _proud_sash_with_tail,
        _order_dorsal_pad,
        _lock_rigid_pack,
    )


def _back_shoulder_straps(gid_b, strap_paint):
    """Build paired flat, body-conforming shoulder-harness loops for a `back` slot pack."""
    return pack_straps(gid_b, strap_paint)


# ===========================================================================================================
# 1. MARITIME ALMANACKER (`HM-11` Iziz / Porta Marr & `HM-12` Kautoa Ring-Sea Almanac-Keeper)
# ===========================================================================================================
def _build_maritime_almanacker(sex, body_id):
    """HM-11 / HM-12 Ring-Sea Almanac-Keeper (`order_m/f_mariner_*`)."""
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    KNEE = core.KNEE
    a, b, up, bk, left = head_frame()
    d_bk = BACK_DIR
    entries = []

    # --- HEADPIECE: Tarred Oiled-Cloth Wide-Brimmed Navigator Hat (Full Occipital Coverage) & Compass Badge ---
    gid_h = f'order_{sex}_mariner_hat'
    parts_h = []

    crown_p = P('deepsea', 0.04, [
        B('bottom', 0.0, 0.022, 'solid', 'orderblue'),
        B('bottom', 0.022, 0.030, 'solid', 'brass'),
        B('top', 0.0, 0.025, 'wave', 'orderblue', 'deepsea', 0.06),
    ], fabric='cloth.canvas.oiled')
    brim_p = P('deepsea', 0.04, [
        B('bottom', 0.0, 0.018, 'solid', 'orderblue'),
        B('top', 0.0, 0.015, 'solid', 'brass'),
    ], fabric='cloth.canvas.oiled')
    band_p = P('orderblue', 0.04, [
        B('top', 0.0, 0.008, 'solid', 'osaffron'),
        B('bottom', 0.0, 0.008, 'solid', 'brass'),
    ], fabric='cloth.canvas.oiled')

    crown_pt = _order_skullcap(gid_h + '_crown', crown_p, f_brow=0.60, f_low=0.14, high=1.11, ease=0.018, rows=13, n=38)
    parts_h.append(crown_pt)
    parts_h.append(brim(gid_h + '_brim', 0.60, 0.095, brim_p, ease=0.019, rows=6, n=40,
                        lift=0.038, droop=0.008, scallop=0.04))
    parts_h.append(crown_band(gid_h + '_hatband', band_p, f0=0.60, f1=0.71, ease=0.022, flare=0.004, rows=4, n=38))

    c_badge = a + (b - a) * 0.67
    d_badge = -bk + left * 0.16
    d_badge /= np.linalg.norm(d_badge)
    badge_pos = _host_anchor(crown_pt, c_badge + d_badge * 0.12) + d_badge * 0.008
    badge_p = P('brass', 0.02, [
        B('top', 0.0, 0.45, 'procrastinator_wheel', 'godteal', 'orderblue', 0.04),
    ], fabric='metal.gold')
    parts_h.append(rosette(gid_h + '_compass_badge', badge_pos, d_badge, left, 0.030,
                           badge_p, n=14, thick=0.011, rigid_joint='Head'))
    parts_h.append(tube(gid_h + '_compass_needle', [
        badge_pos + up * 0.024 + d_badge * 0.008,
        badge_pos - up * 0.024 + d_badge * 0.008,
    ], 0.0045, P('gold', 0.02, fabric='metal.gold'), n=8, rigid_joint='Head'))

    entries.append(assemble_garment(
        gid_h, 'Ring-Sea Tarred Navigator Hat & Compass Badge', 'head', 'historians', parts_h,
        covers_hair=True, covers_face=False
    ))

    # --- TORSO: Salt-Proof Oiled-Canvas Sea Coat, Saffron Waistcoat, Proud Maroon Sash & Sextant Belt ---
    gid_t = f'order_{sex}_mariner_coat'
    parts_t = []

    coat_p = P('orderblue', 0.05, [
        B('bottom', 0.0, 0.04, 'solid', 'deepsea'),
        B('bottom', 0.04, 0.11, 'wave', 'sealinen', 'deepsea', 0.08),
        B('bottom', 0.11, 0.125, 'solid', 'brass'),
        B('top', 0.0, 0.025, 'solid', 'sealinen'),
    ], [
        PN(0.42, 0.58, 'saffron_kesa', 'osaffron', 'gold', 0.14, down=0.46),
        PN(0.385, 0.42, 'solid', 'sealinen', 'orderblue', 1.0, down=0.48),
        PN(0.58, 0.615, 'solid', 'sealinen', 'orderblue', 1.0, down=0.48),
        PN(0.37, 0.385, 'solid', 'brass', 'orderblue', 1.0, down=0.48),
        PN(0.615, 0.63, 'solid', 'brass', 'orderblue', 1.0, down=0.48),
        PN(0.0, 0.08, 'wave', 'sealinen', 'deepsea', 0.14),
        PN(0.92, 1.0, 'wave', 'sealinen', 'deepsea', 0.14),
    ], fabric='cloth.canvas.oiled')
    sl_p = P('orderblue', 0.05, [
        B('bottom', 0.0, 0.06, 'solid', 'sealinen'),
        B('bottom', 0.06, 0.08, 'solid', 'brass'),
        B('top', 0.0, 0.04, 'wave', 'sealinen', 'deepsea', 0.06),
    ], fabric='cloth.canvas.oiled')
    capelet_p = P('sealinen', 0.05, [
        B('bottom', 0.0, 0.018, 'solid', 'orderblue'),
        B('bottom', 0.018, 0.028, 'solid', 'brass'),
    ], fabric='cloth.canvas.oiled')

    coat_body = torso_tube(gid_t + '_coat', TOP + 0.004, KNEE - 0.10, 0.018, coat_p,
                           n=48, hang_from=WAIST - 0.02, flare=0.13,
                           group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    parts_t.append(coat_body)
    parts_t.append(stand_collar(gid_t, P('deepsea', 0.04, [B('top', 0.0, 0.010, 'solid', 'sealinen')], fabric='cloth.canvas.oiled'), high=0.038))
    parts_t.append(collar_disc(gid_t + '_storm_yoke', 0.096, capelet_p, drop=0.082, rows=9, n=46, scallop=0.04, ease=0.022))
    parts_t.extend(sleeves(gid_t, 'wrist', 0.018, sl_p, ease_end=0.028, rows=10))
    parts_t.extend(button_row(gid_t + '_wc', CHEST + 0.03, WAIST + 0.05, n_buttons=4,
                              paint=P('brass', 0.02, fabric='metal.gold'), ease=0.023))

    sash_p = P('omaroon', 0.04, [
        B('top', 0.0, 0.010, 'solid', 'osaffron'),
        B('bottom', 0.0, 0.010, 'solid', 'gold'),
    ], [PN(0.0, 1.0, 'longsong_glyph', 'gold', 'omaroon', 0.08)], fabric=WOOL)
    tail_p = P('omaroon', 0.04, [
        B('bottom', 0.0, 0.05, 'wave', 'gold', 'osaffron', 0.05),
        B('bottom', 0.05, 0.07, 'solid', 'orderblue'),
    ], fabric=WOOL)
    sash_parts = _proud_sash_with_tail(gid_t, sash_p, tail_p, [coat_body], clearance=0.0088, tail=0.32)
    sash_band = sash_parts[0]
    parts_t.extend(sash_parts)

    c_hip = spine_at(WAIST - 0.02)
    d_sex = np.array([-0.76, -0.65, 0.0])
    d_sex /= np.linalg.norm(d_sex)
    pos_sex_belt = _host_anchor(sash_band, spine_at(WAIST + 0.005) + d_sex * 0.18)
    pos_sex = pos_sex_belt + d_sex * 0.010 - np.array([0.0, 0.0, 0.022])
    sex_p = P('brass', 0.02, [
        B('top', 0.0, 0.45, 'procrastinator_wheel', 'godteal', 'brass', 0.04),
    ], fabric='metal.gold')
    sb_pt = tube(gid_t + '_sextant_bracket', [pos_sex_belt, pos_sex - np.array([0.0, 0.0, 0.006])],
                 0.006, P('brass', 0.02, fabric='metal.gold'), n=8, rigid_joint='Hips')
    sa_pt = rosette(gid_t + '_sextant_arc', pos_sex - np.array([0.0, 0.0, 0.014]),
                    d_sex, np.array([1.0, 0.0, 0.0]), 0.040, sex_p, n=14, thick=0.010, rigid_joint='Hips')
    tan_sex = np.cross(np.array([0.0, 0.0, 1.0]), d_sex)
    ss_pt = tube(gid_t + '_sextant_scope', [
        pos_sex + d_sex * 0.012 + tan_sex * 0.032,
        pos_sex + d_sex * 0.012 - tan_sex * 0.032,
    ], 0.009, P('brass', 0.02, [B('top', 0.0, 0.018, 'solid', 'godteal')], fabric='metal.gold'), n=10, rigid_joint='Hips')
    for _pt in (sb_pt, sa_pt, ss_pt):
        _pt.no_conform = True
    parts_t.extend([sb_pt, sa_pt, ss_pt])

    d_alm = np.array([0.62, -0.78, 0.0])
    d_alm /= np.linalg.norm(d_alm)
    pos_alm_belt = _host_anchor(sash_band, c_hip + d_alm * 0.18)
    pos_alm = pos_alm_belt + d_alm * 0.012 - np.array([0.0, 0.0, 0.022])
    alm_p = P('saddle', 0.04, [
        B('top', 0.0, 0.022, 'solid', 'brass'),
        B('bottom', 0.0, 0.015, 'solid', 'deepsea'),
    ], [PN(0.20, 0.80, 'wave', 'gold', 'saddle', 0.06)], fabric='cloth.canvas.oiled')
    ab_pt = tube(gid_t + '_almanac_bracket', [pos_alm_belt, pos_alm + np.array([0.0, 0.0, 0.025])],
                 0.006, P('leather', 0.04, fabric='leather.polished'), n=8, rigid_joint='Hips')
    ap_pt = blob(gid_t + '_almanac_pouch', pos_alm, (0.082, 0.034, 0.094),
                 alm_p, n=12, rows=5, out=d_alm, rigid_joint='Hips')
    ab_pt.no_conform = True
    ap_pt.no_conform = True
    parts_t.extend([ab_pt, ap_pt])

    entries.append(assemble_garment(
        gid_t, 'Ring-Sea Oiled-Canvas Mariner Coat & Sextant Belt', 'torso', 'historians', parts_t
    ))

    # --- BACK: Scapula-Clear Pitch-Sealed Copper Chart Cylinder & Padded Lighthouse-Lens Crate ---
    gid_b = f'order_{sex}_mariner_pack'
    parts_b = []
    pad_b, anc_b = _order_dorsal_pad(gid_b, P('leather', 0.05, [B('top', 0.0, 0.02, 'solid', 'brass')], fabric='leather.polished'),
                                     z_off=-0.02, pad_size=(0.24, 0.048, 0.25), clearance=0.045)
    parts_b.append(pad_b)

    crate_c = anc_b + np.array([-0.030, 0.016, -0.010])
    crate_p = P('yakbrown', 0.05, [
        B('top', 0.0, 0.028, 'solid', 'brass'),
        B('bottom', 0.0, 0.028, 'solid', 'brass'),
    ], [
        PN(0.16, 0.23, 'solid', 'brass', 'yakbrown', 1.0),
        PN(0.77, 0.84, 'solid', 'brass', 'yakbrown', 1.0),
    ], fabric='leather.polished')
    parts_b.append(blob(gid_b + '_lens_crate', crate_c, (0.19, 0.10, 0.24),
                        crate_p, n=14, rows=6, out=d_bk, rigid_joint='Spine2'))

    lens_p = P('godteal', 0.01, [
        B('top', 0.0, 0.45, 'orb', 'brass', 'godteal', 0.04),
    ], fabric='glass.moonglass.leaded')
    parts_b.append(rosette(gid_b + '_quartz_lens', crate_c + d_bk * 0.052, d_bk, np.array([1.0, 0.0, 0.0]),
                           0.054, lens_p, n=16, thick=0.012, rigid_joint='Spine2'))

    cyl_c = anc_b + np.array([0.088, 0.026, 0.010])
    cyl_p = P('copper', 0.02, [
        B('top', 0.0, 0.032, 'solid', 'soot'),
        B('bottom', 0.0, 0.032, 'solid', 'soot'),
        B('top', 0.032, 0.046, 'solid', 'brass'),
        B('bottom', 0.032, 0.046, 'solid', 'brass'),
    ], [PN(0.0, 1.0, 'wave', 'brass', 'copper', 0.09)], fabric='metal.bronze')
    parts_b.append(tube(gid_b + '_chart_cylinder', [
        cyl_c + np.array([0.0, 0.0, 0.16]),
        cyl_c - np.array([0.0, 0.0, 0.15]),
    ], 0.032, cyl_p, n=14, rigid_joint='Spine2'))
    parts_b.append(blob(gid_b + '_chart_cap', cyl_c + np.array([0.0, 0.0, 0.164]), (0.068, 0.022, 0.068),
                        P('brass', 0.02, fabric='metal.gold'), n=12, rows=4, out=np.array([0.0, 0.0, 1.0]), rigid_joint='Spine2'))

    _lock_rigid_pack(parts_b)
    strap_p = P('leather', 0.04, [B('top', 0.0, 0.02, 'solid', 'brass')], fabric='leather.polished')
    parts_b.extend(_back_shoulder_straps(gid_b, strap_p))

    entries.append(assemble_garment(
        gid_b, 'Ring-Sea Copper Chart Cylinder & Lighthouse-Lens Crate', 'back', 'historians', parts_b
    ))

    # --- FEET: Salt-Proof Tarred Leather & Order-Blue Cuffed Sea Boots ---
    gid_f = f'order_{sex}_mariner_boots'
    sole_p = P('soot', 0.08, [B('top', 0.0, 0.008, 'solid', 'brass')], fabric='leather.polished')
    upper_p = P('leather', 0.05, [
        B('top', 0.0, 0.06, 'solid', 'orderblue'),
        B('top', 0.06, 0.075, 'solid', 'brass'),
        B('bottom', 0.0, 0.03, 'solid', 'soot'),
    ], fabric='leather.polished')
    cuff_p = P('orderblue', 0.04, [
        B('top', 0.0, 0.012, 'solid', 'brass'),
        B('bottom', 0.0, 0.012, 'solid', 'osaffron'),
    ], fabric='cloth.canvas.oiled')
    parts_f = boots(gid_f, sole_p, upper_p, top=0.56, cuff_paint=cuff_p, ease_top=0.028)
    entries.append(assemble_garment(
        gid_f, 'Ring-Sea Tarred Leather & Order-Blue Sea Boots', 'feet', 'historians', parts_f
    ))
    return entries


# ===========================================================================================================
# 2. ASTRONOMER-MONK (`HM-13` Jimjam, Dilihan & Skywatch — Long Count & Planet Vandrer Observatory)
# ===========================================================================================================
def _build_astronomer_monk(sex, body_id):
    """HM-13 Skywatch Observatory Monk (`order_m/f_astronomer_*`)."""
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    ANKLE = core.ANKLE
    a, b, up, bk, left = head_frame()
    d_bk = BACK_DIR
    entries = []

    # --- HEADPIECE: Indigo & Gold Star-Chart Mitre (Full Occipital Undercap) + Armillary Equator-Ring ---
    gid_h = f'order_{sex}_astronomer_mitre'
    parts_h = []

    under_p = P('omaroon', 0.04, [
        B('bottom', 0.0, 0.015, 'solid', 'gold'),
    ], fabric='cloth.silk')
    mitre_p = P('indigo', 0.04, [
        B('bottom', 0.0, 0.020, 'solid', 'gold'),
        B('bottom', 0.020, 0.045, 'fret', 'gold', 'omaroon', 0.05),
        B('top', 0.0, 0.022, 'solid', 'gold'),
        B('top', 0.04, 0.09, 'beads', 'gold', 'indigo', 0.05),
    ], [
        PN(0.38, 0.62, 'sun', 'gold', 'indigo', 0.11),
        PN(0.08, 0.34, 'beads', 'cream', 'indigo', 0.08),
        PN(0.66, 0.92, 'beads', 'cream', 'indigo', 0.08),
    ], fabric='cloth.silk')

    parts_h.append(_order_skullcap(gid_h + '_undercap', under_p, f_brow=0.60, f_low=0.14, high=1.08, ease=0.017, rows=12, n=38))
    parts_h.append(tower_hat(
        gid_h + '_mitre', 0.185,
        lambda s: 1.0 + 0.08 * math.sin(s * math.pi * 0.85) - 0.18 * (s ** 2.2),
        mitre_p, f=0.60, ease=0.019, rows=12, n=40
    ))

    c_eq = a + (b - a) * 0.84
    n_eq = up * math.cos(0.36) - bk * (math.sin(0.36) * 0.82) + left * 0.22
    n_eq /= np.linalg.norm(n_eq)
    e1 = left - n_eq * left.dot(n_eq)
    e1 /= np.linalg.norm(e1)
    e2 = np.cross(n_eq, e1)
    r_eq = 0.132
    eq_pts = [
        c_eq + (e1 * math.cos(th) + e2 * math.sin(th)) * r_eq
        for th in np.linspace(0.0, 2.0 * math.pi, 25)
    ]
    eq_p = P('brass', 0.02, [
        B('top', 0.0, 0.5, 'dentils', 'gold', 'brass', 0.03),
    ], fabric='metal.gold')
    parts_h.append(horn(gid_h + '_equator_ring', eq_pts, 0.0075, 0.0075, eq_p, n=10, rows=25, rigid_joint='Head'))

    for sd, th_s in ((1, 0.0), (-1, math.pi)):
        p_out = c_eq + (e1 * math.cos(th_s) + e2 * math.sin(th_s)) * r_eq
        p_in = c_eq + (e1 * math.cos(th_s) + e2 * math.sin(th_s)) * 0.095
        parts_h.append(tube(f'{gid_h}_strut_{sd}', [p_in, p_out], 0.0045,
                            P('brass', 0.02, fabric='metal.gold'), n=8, rigid_joint='Head'))

    th_v = -0.62 * math.pi
    vandrer_pos = c_eq + (e1 * math.cos(th_v) + e2 * math.sin(th_v)) * r_eq
    vandrer_p = P('godteal', 0.01, [
        B('top', 0.0, 0.25, 'solid', 'gold'),
    ], fabric='glass.moonglass.leaded')
    parts_h.append(blob(gid_h + '_vandrer_bead', vandrer_pos, (0.028, 0.028, 0.028),
                        vandrer_p, n=12, rows=6, out=-bk, rigid_joint='Head'))

    entries.append(assemble_garment(
        gid_h, 'Skywatch Star-Chart Mitre & Armillary Equator-Ring', 'head', 'historians', parts_h,
        covers_hair=True, covers_face=False
    ))

    # --- TORSO: Maroon & Night-Sky Indigo Observatory Robe, Star Collar, Proud Sash, Ola Bundle & Spyglass ---
    gid_t = f'order_{sex}_astronomer_robe'
    parts_t = []

    robe_p = P('omaroon', 0.04, [
        B('bottom', 0.0, 0.04, 'solid', 'indigo'),
        B('bottom', 0.04, 0.13, 'wave', 'gold', 'indigo', 0.09),
        B('bottom', 0.13, 0.15, 'solid', 'osaffron'),
        B('top', 0.0, 0.03, 'wave', 'gold', 'indigo', 0.07),
    ], [
        PN(0.37, 0.63, 'longsong_mandala', 'gold', 'indigo', 0.24, down=0.52),
        PN(0.33, 0.37, 'wave', 'gold', 'indigo', 0.10),
        PN(0.63, 0.67, 'wave', 'gold', 'indigo', 0.10),
        PN(0.0, 0.09, 'longsong_glyph', 'gold', 'indigo', 0.16),
        PN(0.91, 1.0, 'longsong_glyph', 'gold', 'indigo', 0.16),
    ], fabric=WOOL)
    col_p = P('indigo', 0.03, [
        B('bottom', 0.0, 0.018, 'solid', 'gold'),
        B('top', 0.0, 0.045, 'sun', 'gold', 'indigo', 0.06),
    ], fabric='cloth.silk')
    sl_p = P('indigo', 0.04, [
        B('bottom', 0.0, 0.07, 'wave', 'gold', 'omaroon', 0.07),
        B('bottom', 0.07, 0.09, 'solid', 'osaffron'),
    ], fabric=WOOL)

    robe_body = torso_tube(gid_t + '_robe', TOP + 0.004, ANKLE + 0.05, 0.017, robe_p,
                           n=48, hang_from=WAIST - 0.03, flare=0.16,
                           group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    parts_t.append(robe_body)
    parts_t.append(stand_collar(gid_t + '_neck', P('indigo', 0.03, [B('top', 0.0, 0.008, 'solid', 'gold')], fabric='cloth.silk'), high=0.032))
    parts_t.append(collar_disc(gid_t + '_star_collar', 0.098, col_p, drop=0.084, rows=9, n=46, scallop=0.05, ease=0.021))
    parts_t.extend(sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.032, rows=10))

    sash_p = P('osaffron', 0.04, [
        B('top', 0.0, 0.010, 'solid', 'gold'),
        B('bottom', 0.0, 0.010, 'solid', 'indigo'),
    ], [PN(0.0, 1.0, 'wave', 'gold', 'osaffron', 0.08)], fabric='cloth.silk')
    tail_p = P('indigo', 0.04, [
        B('bottom', 0.0, 0.06, 'sun', 'gold', 'indigo', 0.05),
        B('bottom', 0.06, 0.08, 'solid', 'osaffron'),
    ], fabric='cloth.silk')
    sash_parts = _proud_sash_with_tail(gid_t, sash_p, tail_p, [robe_body], clearance=0.0088, tail=0.34)
    sash_band = sash_parts[0]
    parts_t.extend(sash_parts)

    c_hip = spine_at(WAIST - 0.02)
    d_ola = np.array([0.60, -0.80, 0.0])
    d_ola /= np.linalg.norm(d_ola)
    pos_ola_belt = _host_anchor(sash_band, c_hip + d_ola * 0.18)
    pos_ola = pos_ola_belt + d_ola * 0.012 - np.array([0.0, 0.0, 0.022])
    ola_p = P('bamboo', 0.04, [
        B('top', 0.0, 0.012, 'solid', 'omaroon'),
        B('bottom', 0.0, 0.012, 'solid', 'omaroon'),
    ], [PN(0.12, 0.88, 'longsong_glyph', 'soot', 'bamboo', 0.05)], fabric='straw.reed.plaited')
    oc_pt = tube(gid_t + '_ola_cord', [pos_ola_belt, pos_ola + np.array([0.0, 0.0, 0.018])],
                 0.0055, P('omaroon', 0.03, fabric='cloth.silk'), n=8, rigid_joint='Hips')
    ob_pt = blob(gid_t + '_ola_bundle', pos_ola, (0.110, 0.030, 0.046),
                 ola_p, n=12, rows=5, out=d_ola, rigid_joint='Hips')
    oc_pt.no_conform = True
    ob_pt.no_conform = True
    parts_t.extend([oc_pt, ob_pt])

    d_spy = np.array([-0.78, -0.62, 0.0])
    d_spy /= np.linalg.norm(d_spy)
    pos_spy_belt = _host_anchor(sash_band, c_hip + d_spy * 0.18)
    pos_spy = pos_spy_belt + d_spy * 0.010 - np.array([0.0, 0.0, 0.020])
    spy_p = P('brass', 0.02, [
        B('top', 0.0, 0.025, 'solid', 'indigo'),
        B('bottom', 0.0, 0.025, 'solid', 'leather'),
    ], fabric='metal.gold')
    spb_pt = tube(gid_t + '_spyglass_bracket', [pos_spy_belt, pos_spy + np.array([0.0, 0.0, 0.030])],
                  0.006, P('brass', 0.02, fabric='metal.gold'), n=8, rigid_joint='Hips')
    spy_pt = tube(gid_t + '_spyglass', [
        pos_spy + d_spy * 0.008 + np.array([0.0, 0.0, 0.055]),
        pos_spy + d_spy * 0.008 - np.array([0.0, 0.0, 0.065]),
    ], 0.016, spy_p, n=12, rigid_joint='Hips')
    spl_pt = rosette(gid_t + '_spyglass_lens', pos_spy + d_spy * 0.008 + np.array([0.0, 0.0, 0.057]),
                     np.array([0.0, 0.0, 1.0]), d_spy, 0.017,
                     P('godteal', 0.01, fabric='glass.moonglass.leaded'), n=12, thick=0.006, rigid_joint='Hips')
    for _pt in (spb_pt, spy_pt, spl_pt):
        _pt.no_conform = True
    parts_t.extend([spb_pt, spy_pt, spl_pt])

    entries.append(assemble_garment(
        gid_t, 'Skywatch Observatory Mandala Robe & Long-Count Sash', 'torso', 'historians', parts_t
    ))

    # --- BACK: Scapula-Clear Dorsal Planisphere Cradle, Brass Armillary Sphere & Transit-Telescope ---
    gid_b = f'order_{sex}_astronomer_armillary'
    parts_b = []
    cradle_p = P('indigo', 0.04, [
        B('top', 0.0, 0.02, 'solid', 'brass'),
        B('bottom', 0.0, 0.02, 'solid', 'brass'),
    ], [PN(0.15, 0.85, 'sun', 'gold', 'indigo', 0.14)], fabric='leather.polished')
    pad_b, anc_b = _order_dorsal_pad(gid_b, cradle_p, z_off=-0.02, pad_size=(0.24, 0.048, 0.27), clearance=0.045)
    parts_b.append(pad_b)

    arm_c = anc_b + np.array([0.0, 0.098, 0.020])
    r_arm = 0.100
    ring_p = P('brass', 0.02, [B('top', 0.0, 0.5, 'dentils', 'gold', 'brass', 0.03)], fabric='metal.gold')
    colure_p = P('copper', 0.02, [B('top', 0.0, 0.5, 'solid', 'brass')], fabric='metal.bronze')

    parts_b.append(tube(gid_b + '_stanchion', [anc_b + np.array([0.0, -0.004, 0.020]), arm_c],
                        0.013, P('brass', 0.02, fabric='metal.gold'), n=10, rigid_joint='Spine2'))

    mer_pts = [
        arm_c + np.array([math.cos(th) * 0.96 * r_arm, math.cos(th) * 0.26 * r_arm, math.sin(th) * r_arm])
        for th in np.linspace(0.0, 2.0 * math.pi, 25)
    ]
    parts_b.append(horn(gid_b + '_meridian_ring', mer_pts, 0.008, 0.008, ring_p, n=10, rows=25, rigid_joint='Spine2'))

    eq_b_pts = [
        arm_c + np.array([
            math.cos(th) * r_arm,
            math.sin(th) * math.cos(0.56) * r_arm,
            math.sin(th) * math.sin(0.56) * r_arm,
        ])
        for th in np.linspace(0.0, 2.0 * math.pi, 25)
    ]
    parts_b.append(horn(gid_b + '_equatorial_ring', eq_b_pts, 0.008, 0.008, ring_p, n=10, rows=25, rigid_joint='Spine2'))

    ecl_pts = [
        arm_c + np.array([
            math.cos(th) * 0.98 * r_arm,
            math.sin(th) * math.cos(-0.60) * 0.98 * r_arm,
            math.sin(th) * math.sin(-0.60) * 0.98 * r_arm,
        ])
        for th in np.linspace(0.0, 2.0 * math.pi, 25)
    ]
    parts_b.append(horn(gid_b + '_ecliptic_ring', ecl_pts, 0.0065, 0.0065, colure_p, n=10, rows=25, rigid_joint='Spine2'))

    sun_p = P('gold', 0.01, [B('top', 0.0, 0.35, 'sun', 'osaffron', 'gold', 0.03)], fabric='metal.gold')
    parts_b.append(blob(gid_b + '_sun_core', arm_c, (0.052, 0.052, 0.052),
                        sun_p, n=14, rows=6, out=d_bk, rigid_joint='Spine2'))

    t_top = anc_b + np.array([0.130, 0.022, 0.185])
    t_bot = anc_b + np.array([-0.130, 0.022, -0.175])
    t_dir = (t_top - t_bot) / np.linalg.norm(t_top - t_bot)
    scope_p = P('brass', 0.02, [
        B('top', 0.0, 0.04, 'solid', 'gold'),
        B('bottom', 0.0, 0.04, 'solid', 'indigo'),
        B('top', 0.12, 0.17, 'solid', 'godteal'),
    ], fabric='metal.gold')
    parts_b.append(tube(gid_b + '_transit_scope', [t_top, t_bot], 0.024, scope_p, n=14, rigid_joint='Spine2'))
    parts_b.append(rosette(gid_b + '_transit_lens', t_top + t_dir * 0.004, t_dir, np.array([1.0, 0.0, 0.0]),
                           0.025, P('godteal', 0.01, fabric='glass.moonglass.leaded'), n=12, thick=0.007, rigid_joint='Spine2'))

    _lock_rigid_pack(parts_b)
    strap_p = P('indigo', 0.04, [B('top', 0.0, 0.02, 'solid', 'gold')], fabric='leather.polished')
    parts_b.extend(_back_shoulder_straps(gid_b, strap_p))

    entries.append(assemble_garment(
        gid_b, 'Skywatch Dorsal Brass Armillary Sphere & Transit Scope', 'back', 'historians', parts_b
    ))
    return entries


# ===========================================================================================================
# 3. RIA EXPEDITIONARY (`HM-14` Silkhead / Ria Valley & `HM-15` Roketstad Salvage Buyer)
# ===========================================================================================================
def _build_ria_expeditionary(sex, body_id):
    """HM-14 / HM-15 Silkhead & Roketstad Salvage Buyer (`order_m/f_silkhead_*`)."""
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    KNEE = core.KNEE
    a, b, up, bk, left = head_frame()
    d_bk = BACK_DIR
    entries = []

    # --- HEADPIECE: Wolf-Fur-Trimmed Northern Hood over Steel Skullcap Rim & Brass Brow Visor ---
    gid_h = f'order_{sex}_silkhead_hood'
    parts_h = []

    steel_rim_p = P('steel', 0.02, [
        B('bottom', 0.0, 0.012, 'solid', 'brass'),
        B('top', 0.0, 0.010, 'solid', 'iron'),
    ], fabric='metal.iron')
    parts_h.append(crown_band(gid_h + '_steel_rim', steel_rim_p, f0=0.56, f1=0.76, ease=0.014, flare=0.005, rows=5, n=36))

    c_vis = a + (b - a) * 0.60
    h_vis = first_hit(c_vis, -bk) or 0.098
    pos_vis = c_vis - bk * (h_vis + 0.020)
    vis_p = P('brass', 0.02, [
        B('top', 0.0, 0.45, 'procrastinator_wheel', 'godteal', 'brass', 0.035),
    ], fabric='metal.gold')
    parts_h.append(blob(gid_h + '_brow_visor', pos_vis, (0.096, 0.024, 0.028),
                        vis_p, n=14, rows=5, out=-bk, rigid_joint='Head'))

    hood_p = P('omaroon', 0.05, [
        B('bottom', 0.0, 0.05, 'solid', 'darkfur'),
        B('top', 0.0, 0.04, 'quilt', 'slate', 'omaroon', 0.08),
    ], [
        PN(0.0, 0.16, 'solid', 'darkfur', 'omaroon', 1.0),
        PN(0.84, 1.0, 'solid', 'darkfur', 'omaroon', 1.0),
        PN(0.35, 0.65, 'diamond_quilt', 'slate', 'omaroon', 0.10),
    ], fabric='cloth.quilted.diamond')
    parts_h.append(hood(gid_h + '_hood', hood_p, ease=0.030, ease_low=0.032,
                        open_front=0.88, low=-0.18, rows=13, n=36, peak=0.04, high=1.05))

    fur_ruff_p = P('darkfur', 0.07, [B('top', 0.0, 0.3, 'solid', 'fur')], fabric='fur.yak')
    ruff_pts = []
    for k in range(11):
        ang = -0.52 * math.pi + 1.04 * math.pi * (k / 10.0)
        d_r = up * math.cos(ang) + left * math.sin(ang) - bk * 0.38
        d_r /= np.linalg.norm(d_r)
        c_r = a + (b - a) * (0.20 + 0.60 * math.cos(ang))
        h_r = first_hit(c_r, d_r) or 0.098
        ruff_pts.append(c_r + d_r * (h_r + 0.032))
    parts_h.append(horn(gid_h + '_wolf_ruff', ruff_pts, 0.017, 0.017, fur_ruff_p, n=10, rows=11, rigid_joint='Head'))

    entries.append(assemble_garment(
        gid_h, 'Silkhead Wolf-Fur Northern Hood & Steel Brow-Visor', 'head', 'historians', parts_h,
        covers_hair=True, covers_face=False
    ))

    # --- TORSO: Quilted Frontier Greatcoat, Wolf-Fur Pauldrons, Proud Iron Splint Guard & Proud Belt ---
    gid_t = f'order_{sex}_silkhead_coat'
    parts_t = []

    coat_p = P('omaroon', 0.05, [
        B('bottom', 0.0, 0.06, 'solid', 'darkfur'),
        B('bottom', 0.06, 0.14, 'fret', 'osaffron', 'slate', 0.08),
        B('top', 0.0, 0.03, 'solid', 'darkfur'),
    ], [
        PN(0.36, 0.64, 'diamond_quilt', 'slate', 'omaroon', 0.14),
        PN(0.47, 0.53, 'solid', 'osaffron', 'omaroon', 1.0, down=0.55),
        PN(0.0, 0.12, 'diamond_quilt', 'slate', 'omaroon', 0.14),
        PN(0.88, 1.0, 'diamond_quilt', 'slate', 'omaroon', 0.14),
    ], fabric='cloth.quilted.diamond')
    sl_p = P('slate', 0.05, [
        B('bottom', 0.0, 0.06, 'solid', 'darkfur'),
        B('bottom', 0.06, 0.08, 'solid', 'osaffron'),
        B('top', 0.0, 0.08, 'diamond_quilt', 'omaroon', 'slate', 0.08),
    ], fabric='cloth.quilted.diamond')
    fur_p = P('darkfur', 0.07, [
        B('bottom', 0.0, 0.024, 'solid', 'fur'),
        B('top', 0.0, 0.016, 'solid', 'brass'),
    ], fabric='fur.yak')

    coat_body = torso_tube(gid_t + '_coat', TOP + 0.004, KNEE - 0.12, 0.018, coat_p,
                           n=48, hang_from=WAIST - 0.02, flare=0.14,
                           group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    fur_col = collar_disc(gid_t + '_fur_collar', 0.092, fur_p, drop=0.078, rows=9, n=44, scallop=0.04, ease=0.022)
    parts_t.extend([coat_body, fur_col])
    parts_t.extend(sleeves(gid_t, 'wrist', 0.018, sl_p, ease_end=0.028, rows=10))
    parts_t.append(pauldron(gid_t + '_pauldron_L', L, fur_p, reach=0.35, ease=0.024, flare_end=0.98))
    parts_t.append(pauldron(gid_t + '_pauldron_R', R, fur_p, reach=0.35, ease=0.024, flare_end=0.98))

    # High-density 58-col iron mail-splint chest corselet seated +9.0mm proud over the quilted coat
    splint_p = P('iron', 0.03, [
        B('top', 0.0, 0.012, 'solid', 'brass'),
        B('bottom', 0.0, 0.012, 'solid', 'brass'),
    ], [PN(0.0, 1.0, 'lorica_lames', 'steel', 'iron', 0.08)], fabric='metal.iron')
    splint_pt = _proud_belt(gid_t + '_splint_guard', WAIST + 0.045, CHEST - 0.014, splint_p,
                            [coat_body, fur_col], clearance=0.0090, n=58, rows=8, role='band')
    parts_t.append(splint_pt)

    belt_p = P('leather', 0.05, [
        B('top', 0.0, 0.010, 'solid', 'brass'),
        B('bottom', 0.0, 0.010, 'solid', 'iron'),
    ], fabric='leather.polished')
    pouch_p = P('saddle', 0.05, [
        B('top', 0.0, 0.022, 'solid', 'iron'),
    ], [PN(0.15, 0.85, 'circuit_schematic', 'godteal', 'saddle', 0.05)], fabric='leather.polished')
    pb_parts = _proud_pouch_belt(gid_t, belt_p, pouch_p, [coat_body, splint_pt], clearance=0.0088)
    belt_pt = pb_parts[0]
    parts_t.extend(pb_parts)

    d_chr = np.array([0.52, -0.85, 0.0])
    d_chr /= np.linalg.norm(d_chr)
    pos_chr_belt = _host_anchor(belt_pt, spine_at(WAIST) + d_chr * 0.18)
    pos_chr = pos_chr_belt + d_chr * 0.010 - np.array([0.0, 0.0, 0.022])
    chr_p = P('brass', 0.02, [
        B('top', 0.0, 0.45, 'procrastinator_wheel', 'cream', 'brass', 0.04),
    ], fabric='metal.gold')
    cc_pt = tube(gid_t + '_chrono_chain', [pos_chr_belt, pos_chr + np.array([0.0, 0.0, 0.020])],
                 0.005, P('brass', 0.02, fabric='metal.gold'), n=8, rigid_joint='Hips')
    uc_pt = rosette(gid_t + '_urverkstad_chrono', pos_chr, d_chr, np.array([1.0, 0.0, 0.0]),
                    0.032, chr_p, n=14, thick=0.012, rigid_joint='Hips')
    cc_pt.no_conform = True
    uc_pt.no_conform = True
    parts_t.extend([cc_pt, uc_pt])

    entries.append(assemble_garment(
        gid_t, 'Silkhead Quilted Frontier Greatcoat & Splint Cuirass', 'torso', 'historians', parts_t
    ))

    # --- BACK: Scapula-Clear KCAMP Wool Bedroll, Iron-Bound Salvage Strongbox & Brass Survey Alidade ---
    gid_b = f'order_{sex}_silkhead_pack'
    parts_b = []
    pad_b, anc_b = _order_dorsal_pad(gid_b, P('leather', 0.05, fabric='leather.polished'),
                                     z_off=-0.02, pad_size=(0.24, 0.048, 0.27), clearance=0.055)
    parts_b.append(pad_b)

    box_c = anc_b + np.array([0.0, 0.014, -0.025])
    box_p = P('slate', 0.03, [
        B('top', 0.0, 0.026, 'solid', 'iron'),
        B('bottom', 0.0, 0.026, 'solid', 'iron'),
    ], [
        PN(0.14, 0.22, 'solid', 'iron', 'slate', 1.0),
        PN(0.78, 0.86, 'solid', 'iron', 'slate', 1.0),
        PN(0.38, 0.62, 'circuit_schematic', 'godteal', 'slate', 0.08),
    ], fabric='metal.iron')
    parts_b.append(blob(gid_b + '_strongbox', box_c, (0.22, 0.11, 0.24),
                        box_p, n=14, rows=6, out=d_bk, rigid_joint='Spine2'))
    parts_b.append(rosette(gid_b + '_strongbox_lock', box_c + d_bk * 0.058, d_bk, np.array([1.0, 0.0, 0.0]),
                           0.028, P('brass', 0.02, fabric='metal.gold'), n=12, thick=0.010, rigid_joint='Spine2'))

    roll_p = P('osaffron', 0.05, [
        B('top', 0.0, 0.04, 'solid', 'slate'),
        B('bottom', 0.0, 0.04, 'solid', 'slate'),
        B('top', 0.08, 0.11, 'solid', 'leather'),
        B('bottom', 0.08, 0.11, 'solid', 'leather'),
    ], [PN(0.35, 0.65, 'stencil:14', 'cream', 'slate', 0.10)], fabric=WOOL)
    roll_y = float(box_c[1]) + 0.026
    roll_z = float(box_c[2]) + 0.132
    parts_b.append(tube(gid_b + '_kcamp_bedroll', [
        np.array([-0.145, roll_y, roll_z]),
        np.array([0.145, roll_y, roll_z]),
    ], 0.042, roll_p, n=14, rigid_joint='Spine2'))

    ali_c = anc_b + np.array([0.118, 0.022, -0.015])
    ali_p = P('brass', 0.02, [
        B('top', 0.0, 0.03, 'solid', 'iron'),
        B('bottom', 0.0, 0.03, 'solid', 'iron'),
    ], fabric='metal.gold')
    parts_b.append(tube(gid_b + '_survey_alidade', [
        ali_c + np.array([0.0, 0.0, 0.15]),
        ali_c - np.array([0.0, 0.0, 0.14]),
    ], 0.018, ali_p, n=12, rigid_joint='Spine2'))

    _lock_rigid_pack(parts_b)
    strap_p = P('leather', 0.05, [B('top', 0.0, 0.02, 'solid', 'iron')], fabric='leather.polished')
    parts_b.extend(_back_shoulder_straps(gid_b, strap_p))

    entries.append(assemble_garment(
        gid_b, 'Silkhead KCAMP Bedroll & Footfall Salvage Strongbox', 'back', 'historians', parts_b
    ))
    return entries


# ===========================================================================================================
# 4. LUX DIPLOMATIC ENVOY (`HM-16` Lux `TOLERATED` — Censorate-Watched Envoy & Anker Clock)
# ===========================================================================================================
def _build_lux_envoy(sex, body_id):
    """HM-16 Lux Diplomatic Envoy & Anker Clock Synchronizer (`order_m/f_lux_*`)."""
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    ANKLE = core.ANKLE
    a, b, up, bk, left = head_frame()
    entries = []

    # --- HEADPIECE: Austere Maroon & Celadon Biretta (Full Occipital Coverage) & Censorate Pass-Disc ---
    gid_h = f'order_{sex}_lux_biretta'
    parts_h = []

    biretta_p = P('omaroon', 0.04, [
        B('bottom', 0.0, 0.018, 'solid', 'celadon'),
        B('bottom', 0.018, 0.026, 'solid', 'porcelain'),
        B('top', 0.0, 0.016, 'solid', 'celadon'),
    ], [
        PN(0.42, 0.58, 'procrastinator_wheel', 'gold', 'omaroon', 0.08),
    ], fabric=WOOL)
    biretta_pt = _order_mitre_cap(
        gid_h + '_biretta', biretta_p, extra_h=0.095,
        profile_fn=lambda s: 1.0 + 0.055 * s,
        f_brow=0.60, f_low=0.14, ease=0.018, rows=14, n=40
    )
    parts_h.append(biretta_pt)

    H_hd = max(float(np.linalg.norm(b - a)), 0.18)
    c_top = a + (b - a) * (1.0 + 0.095 / H_hd)
    ridge_p = P('celadon', 0.03, [B('top', 0.0, 0.3, 'solid', 'omaroon')], fabric=WOOL)
    parts_h.append(horn(gid_h + '_ridge_fb', [c_top - bk * 0.085, c_top + up * 0.014, c_top + bk * 0.085],
                        0.008, 0.008, ridge_p, n=8, rows=5, rigid_joint='Head'))
    parts_h.append(horn(gid_h + '_ridge_lr', [c_top - left * 0.080, c_top + up * 0.014, c_top + left * 0.080],
                        0.008, 0.008, ridge_p, n=8, rows=5, rigid_joint='Head'))

    c_emb = a + (b - a) * 0.70
    pos_emb = _host_anchor(biretta_pt, c_emb - bk * 0.12) - bk * 0.006
    parts_h.append(rosette(gid_h + '_order_wheel', pos_emb, -bk, left, 0.021,
                           P('gold', 0.02, [B('top', 0.0, 0.45, 'procrastinator_wheel', 'osaffron', 'gold', 0.03)], fabric='metal.gold'),
                           n=12, thick=0.008, rigid_joint='Head'))

    c_pass = a + (b - a) * 0.68
    d_pass = -bk * 0.78 - left * 0.62
    d_pass /= np.linalg.norm(d_pass)
    pos_pass = _host_anchor(biretta_pt, c_pass + d_pass * 0.12) + d_pass * 0.006
    pass_p = P('bronze', 0.02, [
        B('top', 0.0, 0.45, 'eternian_icons', 'celadon', 'bronze', 0.04),
    ], fabric='metal.bronze')
    parts_h.append(rosette(gid_h + '_censorate_pass', pos_pass, d_pass, left, 0.026,
                           pass_p, n=14, thick=0.010, rigid_joint='Head'))

    entries.append(assemble_garment(
        gid_h, 'Lux Diplomatic Biretta & Censorate Pass-Disc', 'head', 'historians', parts_h,
        covers_hair=True, covers_face=False
    ))

    # --- TORSO: Severely Tailored Maroon Cassock-Robe & Sternum Anker Clock Synchronizer ---
    gid_t = f'order_{sex}_lux_robe'
    parts_t = []

    cassock_p = P('omaroon', 0.04, [
        B('bottom', 0.0, 0.035, 'solid', 'celadon'),
        B('bottom', 0.035, 0.050, 'solid', 'porcelain'),
        B('bottom', 0.050, 0.062, 'solid', 'osaffron'),
        B('top', 0.0, 0.020, 'solid', 'celadon'),
    ], [
        PN(0.485, 0.515, 'solid', 'celadon', 'omaroon', 1.0),
        PN(0.476, 0.485, 'solid', 'osaffron', 'omaroon', 1.0),
        PN(0.515, 0.524, 'solid', 'osaffron', 'omaroon', 1.0),
        PN(0.468, 0.476, 'solid', 'porcelain', 'omaroon', 1.0),
        PN(0.524, 0.532, 'solid', 'porcelain', 'omaroon', 1.0),
        PN(0.24, 0.255, 'solid', 'celadon', 'omaroon', 1.0),
        PN(0.745, 0.76, 'solid', 'celadon', 'omaroon', 1.0),
    ], fabric=WOOL)
    col_p = P('celadon', 0.03, [
        B('top', 0.0, 0.010, 'solid', 'porcelain'),
        B('bottom', 0.0, 0.008, 'solid', 'osaffron'),
    ], fabric='cloth.silk')
    sl_p = P('omaroon', 0.04, [
        B('bottom', 0.0, 0.04, 'solid', 'celadon'),
        B('bottom', 0.04, 0.055, 'solid', 'porcelain'),
        B('bottom', 0.055, 0.065, 'solid', 'osaffron'),
    ], fabric=WOOL)
    cinc_p = P('celadon', 0.03, [
        B('top', 0.0, 0.009, 'solid', 'porcelain'),
        B('bottom', 0.0, 0.009, 'solid', 'osaffron'),
    ], fabric='cloth.silk')

    cassock_body = torso_tube(gid_t + '_cassock', TOP + 0.005, ANKLE + 0.04, 0.017, cassock_p,
                              n=48, hang_from=WAIST - 0.02, flare=0.11,
                              group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    parts_t.append(cassock_body)
    parts_t.append(stand_collar(gid_t, col_p, high=0.045))
    parts_t.extend(sleeves(gid_t, 'wrist', 0.018, sl_p, ease_end=0.024, rows=10))
    parts_t.append(_proud_belt(gid_t + '_cincture', WAIST - 0.035, WAIST + 0.028, cinc_p,
                               [cassock_body], clearance=0.0088, n=56, rows=7, role='band'))

    clk_c = chest_front(CHEST - 0.02, 0.025)
    case_p = P('brass', 0.02, [
        B('top', 0.0, 0.02, 'solid', 'bronze'),
        B('bottom', 0.0, 0.02, 'solid', 'bronze'),
    ], [PN(0.15, 0.85, 'procrastinator_wheel', 'godteal', 'brass', 0.07)], fabric='metal.gold')
    dial_p = P('godteal', 0.01, [
        B('top', 0.0, 0.45, 'procrastinator_wheel', 'brass', 'godteal', 0.04),
    ], fabric='glass.moonglass.leaded')
    parts_t.append(blob(gid_t + '_anker_case', clk_c, (0.078, 0.022, 0.098),
                        case_p, n=14, rows=6, out=FRONT, rigid_joint='Spine2'))
    parts_t.append(rosette(gid_t + '_anker_dial', clk_c + FRONT * 0.010 + np.array([0.0, 0.0, 0.014]),
                           FRONT, np.array([1.0, 0.0, 0.0]), 0.027, dial_p, n=14, thick=0.008, rigid_joint='Spine2'))
    parts_t.append(rosette(gid_t + '_anker_pendulum', clk_c + FRONT * 0.009 - np.array([0.0, 0.0, 0.024]),
                           FRONT, np.array([1.0, 0.0, 0.0]), 0.014,
                           P('gold', 0.01, fabric='metal.gold'), n=12, thick=0.007, rigid_joint='Spine2'))

    z_mid = 0.5 * ((CHEST - 0.02) + TOP)
    cord_pts = [
        clk_c + np.array([0.022, 0.0, 0.042]),
        chest_front(z_mid, 0.026, x=0.052),
    ]
    for ang in np.linspace(0.68 * math.pi, -0.68 * math.pi, 9):
        d_n = np.array([math.sin(ang), math.cos(ang), 0.16])
        cord_pts.append(surface_out(spine_at(TOP - 0.004), d_n, 0.028, bvh=core.BVH_T))
    cord_pts.extend([
        chest_front(z_mid, 0.026, x=-0.052),
        clk_c + np.array([-0.022, 0.0, 0.042]),
    ])
    parts_t.append(horn(gid_t + '_neck_cord', cord_pts, 0.0055, 0.0055,
                        P('bronze', 0.02, fabric='metal.bronze'), n=8, rows=15, rigid_joint='Spine2'))

    entries.append(assemble_garment(
        gid_t, 'Lux Diplomatic Cassock-Robe & Anker Clock Synchronizer', 'torso', 'historians', parts_t
    ))
    return entries


# ===========================================================================================================
# 5. TETHIS LAGOON RUBBING DIVER (`HM-17` Dalab Watcher & Ys / Tethis Gene-Lab Rubbing Diver)
# ===========================================================================================================
def _build_tethis_diver(sex, body_id):
    """HM-17 Dalab Watcher & Ys / Tethis Lagoon Rubbing Diver (`order_m/f_tethis_*`)."""
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    a, b, up, bk, left = head_frame()
    d_bk = BACK_DIR
    entries = []

    # --- HEADPIECE: Cast-Bronze & Hykkousoi Nacre Lagoon Diving Half-Helm (Full Cranial Coif, `covers_hair=True`) ---
    gid_h = f'order_{sex}_tethis_mask'
    parts_h = []

    coif_p = P('slate', 0.03, [
        B('bottom', 0.0, 0.024, 'solid', 'bronze'),
        B('top', 0.0, 0.022, 'solid', 'turq'),
    ], [PN(0.0, 1.0, 'dalab_solar_weave', 'turq', 'slate', 0.12)], fabric='cloth.lead.oiled')
    coif_pt = _order_skullcap(gid_h + '_diving_coif', coif_p, f_brow=0.58, f_low=0.14, high=1.10, ease=0.017, rows=13, n=38)
    parts_h.append(coif_pt)

    strap_p = P('bronze', 0.02, [
        B('top', 0.0, 0.008, 'solid', 'nacre'),
        B('bottom', 0.0, 0.008, 'solid', 'turq'),
    ], [PN(0.42, 0.58, 'procrastinator_wheel', 'godteal', 'bronze', 0.05)], fabric='metal.bronze')
    parts_h.append(crown_band(gid_h + '_head_strap', strap_p, f0=0.40, f1=0.50, ease=0.019, flare=0.0, rows=5, n=40))

    eye_f = 0.37
    c_eye = a + (b - a) * eye_f
    h_nose = first_hit(c_eye, -bk) or 0.108
    gasket_p = P('slate', 0.04, [B('top', 0.0, 0.006, 'solid', 'bronze')], fabric='cloth.lead.oiled')
    bezel_p = P('bronze', 0.02, [B('top', 0.0, 0.3, 'solid', 'nacre')], fabric='metal.bronze')
    port_p = P('godteal', 0.01, [B('top', 0.0, 0.25, 'orb', 'turq', 'godteal', 0.03)], fabric='glass.moonglass.leaded')
    br_inners = {}
    for sd, tag in ((-1, 'R'), (1, 'L')):
        p_sock = c_eye + left * (sd * 0.032)
        d_sock = -bk + left * (sd * 0.12)
        d_sock /= np.linalg.norm(d_sock)
        h_sock = first_hit(p_sock, d_sock) or (h_nose - 0.016)
        p_face_in = p_sock + d_sock * (h_sock - 0.006)
        p_eye = p_sock + d_sock * max(h_sock + 0.010, h_nose - 0.005)
        br_inners[tag] = p_eye - d_sock * 0.004 - left * (sd * 0.018)
        parts_h.append(tube(f'{gid_h}_gasket_{tag}', [p_face_in, p_eye], 0.026, gasket_p, n=14, rigid_joint='Head'))
        parts_h.append(rosette(f'{gid_h}_bezel_{tag}', p_eye, d_sock, left, 0.027,
                               bezel_p, n=14, thick=0.008, rigid_joint='Head'))
        parts_h.append(blob(f'{gid_h}_port_{tag}', p_eye + d_sock * 0.003, (0.038, 0.010, 0.036),
                            port_p, n=12, rows=5, out=d_sock, rigid_joint='Head'))
        d_tmp = -bk * 0.45 + left * (sd * 0.89)
        d_tmp /= np.linalg.norm(d_tmp)
        p_tmp = _host_anchor(coif_pt, (a + (b - a) * 0.44) + d_tmp * 0.11)
        parts_h.append(tube(f'{gid_h}_strap_link_{tag}', [p_eye - d_sock * 0.004 + left * (sd * 0.022), p_tmp],
                            0.0055, bezel_p, n=8, rigid_joint='Head'))

    br_saddle = c_eye + up * 0.003 - bk * (h_nose + 0.002)
    parts_h.append(horn(gid_h + '_goggle_bridge', [br_inners['R'], br_saddle, br_inners['L']],
                        0.005, 0.005, bezel_p, n=8, rows=5, rigid_joint='Head'))

    c_reg = a + (b - a) * 0.15
    h_reg = first_hit(c_reg, -bk) or 0.106
    pos_reg = c_reg - bk * (h_reg + 0.005)
    reg_p = P('nacre', 0.02, [
        B('top', 0.0, 0.25, 'solid', 'bronze'),
        B('bottom', 0.0, 0.25, 'solid', 'turq'),
    ], fabric='shell.nacre')
    valve_p = P('bronze', 0.02, [
        B('top', 0.0, 0.45, 'procrastinator_wheel', 'godteal', 'bronze', 0.035),
    ], fabric='metal.bronze')
    parts_h.append(blob(gid_h + '_regulator', pos_reg, (0.074, 0.038, 0.060),
                        reg_p, n=14, rows=6, out=-bk, rigid_joint='Head'))
    parts_h.append(rosette(gid_h + '_purge_valve', pos_reg - bk * 0.016, -bk, left, 0.020,
                           valve_p, n=12, thick=0.009, rigid_joint='Head'))

    hose_p = P('slate', 0.04, [B('top', 0.0, 0.5, 'stripes', 'bronze', 'slate', 0.025)], fabric='cloth.lead.oiled')
    for sd, tag in ((-1, 'R'), (1, 'L')):
        h_a = pos_reg + left * (sd * 0.028) + bk * 0.006
        d_jb = -bk * 0.42 + left * (sd * 0.91)
        d_jb /= np.linalg.norm(d_jb)
        c_jb = c_reg - up * 0.012
        r_jb = first_hit(c_jb, d_jb) or 0.056
        h_b = c_jb + d_jb * (r_jb + 0.006)
        d_jc = bk * 0.42 + left * (sd * 0.91)
        d_jc /= np.linalg.norm(d_jc)
        c_jc = c_reg - up * 0.020
        h_c = _host_anchor(coif_pt, c_jc + d_jc * 0.10)
        parts_h.append(tube(f'{gid_h}_loop_{tag}', [h_a, h_b, h_c], 0.010, hose_p, n=10, rigid_joint='Head'))

    entries.append(assemble_garment(
        gid_h, 'Tethis Bronze & Nacre Lagoon Rebreather Half-Helm', 'head', 'historians', parts_h,
        covers_hair=True, covers_face=False
    ))

    # --- TORSO: Salt-Sealed Lead-Oiled & Order-Blue Diver's Jerkin, Proud Weight-Belt & Rubbing Slate ---
    gid_t = f'order_{sex}_tethis_jerkin'
    parts_t = []

    jerkin_p = P('orderblue', 0.04, [
        B('bottom', 0.0, 0.04, 'solid', 'slate'),
        B('bottom', 0.04, 0.09, 'wave', 'turq', 'orderblue', 0.07),
        B('top', 0.0, 0.03, 'solid', 'osaffron'),
    ], [
        PN(0.38, 0.62, 'dalab_solar_weave', 'turq', 'slate', 0.18, down=0.45),
        PN(0.18, 0.28, 'solid', 'osaffron', 'orderblue', 1.0, down=0.34),
        PN(0.72, 0.82, 'solid', 'osaffron', 'orderblue', 1.0, down=0.34),
        PN(0.35, 0.38, 'solid', 'osaffron', 'orderblue', 1.0),
        PN(0.62, 0.65, 'solid', 'osaffron', 'orderblue', 1.0),
    ], fabric='cloth.lead.oiled')
    sl_p = P('slate', 0.04, [
        B('bottom', 0.0, 0.05, 'solid', 'bronze'),
        B('top', 0.0, 0.06, 'solid', 'osaffron'),
    ], fabric='cloth.lead.oiled')
    sh_p = P('osaffron', 0.04, [
        B('bottom', 0.0, 0.02, 'solid', 'orderblue'),
        B('top', 0.0, 0.015, 'solid', 'bronze'),
    ], fabric='cloth.lead.oiled')

    jerkin_body = torso_tube(gid_t + '_jerkin', TOP + 0.005, CROTCH - 0.06, 0.018, jerkin_p,
                             n=46, hang_from=WAIST - 0.02, flare=0.07,
                             group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    parts_t.append(jerkin_body)
    parts_t.append(stand_collar(gid_t, P('bronze', 0.02, [B('top', 0.0, 0.010, 'solid', 'turq')], fabric='metal.bronze'), high=0.036))
    parts_t.extend(sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.021, rows=9))
    parts_t.append(pauldron(gid_t + '_stripe_L', L, sh_p, reach=0.33, ease=0.024, flare_end=0.98))
    parts_t.append(pauldron(gid_t + '_stripe_R', R, sh_p, reach=0.33, ease=0.024, flare_end=0.98))

    belt_p = P('slate', 0.03, [
        B('top', 0.0, 0.010, 'solid', 'bronze'),
        B('bottom', 0.0, 0.010, 'solid', 'bronze'),
    ], [PN(0.0, 1.0, 'dentils', 'iron', 'slate', 0.06)], fabric='cloth.lead.oiled')
    weight_p = P('slate', 0.02, [
        B('top', 0.0, 0.02, 'solid', 'bronze'),
        B('bottom', 0.0, 0.02, 'solid', 'iron'),
    ], fabric='metal.iron')
    pb_parts = _proud_pouch_belt(gid_t, belt_p, weight_p, [jerkin_body], clearance=0.0088)
    belt_pt = pb_parts[0]
    parts_t.extend(pb_parts)

    c_hip = spine_at(WAIST - 0.025)
    d_sl = np.array([0.74, -0.67, 0.0])
    d_sl /= np.linalg.norm(d_sl)
    pos_sl_belt = _host_anchor(belt_pt, c_hip + d_sl * 0.18)
    pos_sl = pos_sl_belt + d_sl * 0.010 - np.array([0.0, 0.0, 0.025])
    slate_p = P('ivory', 0.02, [
        B('top', 0.0, 0.018, 'solid', 'bronze'),
        B('bottom', 0.0, 0.018, 'solid', 'bronze'),
    ], [PN(0.12, 0.88, 'longsong_glyph', 'slate', 'ivory', 0.06)], fabric='shell.nacre')
    sc_pt = tube(gid_t + '_slate_clip', [pos_sl_belt, pos_sl + np.array([0.0, 0.0, 0.030])],
                 0.006, P('bronze', 0.02, fabric='metal.bronze'), n=8, rigid_joint='Hips')
    rs_pt = blob(gid_t + '_rubbing_slate', pos_sl, (0.092, 0.022, 0.112),
                 slate_p, n=12, rows=5, out=d_sl, rigid_joint='Hips')
    sc_pt.no_conform = True
    rs_pt.no_conform = True
    parts_t.extend([sc_pt, rs_pt])

    d_sty = np.array([-0.55, -0.83, 0.0])
    d_sty /= np.linalg.norm(d_sty)
    pos_sty_belt = _host_anchor(belt_pt, c_hip + d_sty * 0.18)
    pos_sty = pos_sty_belt + d_sty * 0.008 - np.array([0.0, 0.0, 0.020])
    stylus_p = P('bronze', 0.02, [B('top', 0.0, 0.022, 'solid', 'nacre')], fabric='metal.bronze')
    stc_pt = tube(gid_t + '_stylus_clip', [pos_sty_belt, pos_sty + np.array([0.0, 0.0, 0.024])],
                  0.005, stylus_p, n=8, rigid_joint='Hips')
    gs_pt = tube(gid_t + '_greek_stylus', [
        pos_sty + d_sty * 0.004 + np.array([0.0, 0.0, 0.050]),
        pos_sty + d_sty * 0.004 - np.array([0.0, 0.0, 0.052]),
    ], 0.0075, stylus_p, n=10, rigid_joint='Hips')
    stc_pt.no_conform = True
    gs_pt.no_conform = True
    parts_t.extend([stc_pt, gs_pt])

    entries.append(assemble_garment(
        gid_t, 'Tethis Salt-Sealed Diver Jerkin & Rubbing-Slate Belt', 'torso', 'historians', parts_t
    ))

    # --- BACK: Scapula-Clear Waterproof Rubbing-Plate Portfolio & Twin Bronze Air-Bladder Flasks ---
    gid_b = f'order_{sex}_tethis_pack'
    parts_b = []
    port_p = P('slate', 0.03, [
        B('top', 0.0, 0.026, 'solid', 'bronze'),
        B('bottom', 0.0, 0.022, 'solid', 'bronze'),
    ], [
        PN(0.20, 0.80, 'wave', 'orderblue', 'slate', 0.12),
    ], fabric='cloth.lead.oiled')
    pad_b, anc_b = _order_dorsal_pad(gid_b, port_p, z_off=-0.02, pad_size=(0.24, 0.048, 0.27), clearance=0.045)
    parts_b.append(pad_b)
    port_c = anc_b + np.array([0.0, 0.010, -0.008])
    parts_b.append(blob(gid_b + '_rubbing_portfolio', port_c, (0.24, 0.052, 0.28),
                        port_p, n=14, rows=6, out=d_bk, rigid_joint='Spine2'))

    flask_p = P('bronze', 0.02, [
        B('top', 0.0, 0.035, 'solid', 'nacre'),
        B('bottom', 0.0, 0.035, 'solid', 'slate'),
        B('top', 0.10, 0.14, 'solid', 'godteal'),
    ], [PN(0.0, 1.0, 'procrastinator_wheel', 'turq', 'bronze', 0.08)], fabric='metal.bronze')
    for sd, tag in ((-1, 'R'), (1, 'L')):
        fc = port_c + np.array([sd * 0.068, 0.046, 0.0])
        parts_b.append(tube(f'{gid_b}_air_flask_{tag}', [
            fc + np.array([0.0, 0.0, 0.13]),
            fc - np.array([0.0, 0.0, 0.12]),
        ], 0.036, flask_p, n=14, rigid_joint='Spine2'))
        parts_b.append(blob(f'{gid_b}_flask_dome_{tag}', fc + np.array([0.0, 0.0, 0.134]), (0.072, 0.026, 0.072),
                            P('bronze', 0.02, fabric='metal.bronze'), n=12, rows=4,
                            out=np.array([0.0, 0.0, 1.0]), rigid_joint='Spine2'))

    parts_b.append(tube(gid_b + '_manifold', [
        port_c + np.array([-0.068, 0.046, 0.142]),
        port_c + np.array([0.068, 0.046, 0.142]),
    ], 0.010, P('bronze', 0.02, fabric='metal.bronze'), n=10, rigid_joint='Spine2'))

    _lock_rigid_pack(parts_b)
    strap_p = P('slate', 0.04, [B('top', 0.0, 0.02, 'solid', 'bronze')], fabric='cloth.lead.oiled')
    parts_b.extend(_back_shoulder_straps(gid_b, strap_p))

    entries.append(assemble_garment(
        gid_b, 'Tethis Waterproof Rubbing Portfolio & Bronze Air Flasks', 'back', 'historians', parts_b
    ))

    # --- FEET: Lead-Soled Slate & Order-Blue Lagoon Diving Boots ---
    gid_f = f'order_{sex}_tethis_boots'
    sole_p = P('slate', 0.03, [B('top', 0.0, 0.010, 'solid', 'bronze')], fabric='metal.iron')
    upper_p = P('orderblue', 0.04, [
        B('top', 0.0, 0.04, 'solid', 'bronze'),
        B('bottom', 0.0, 0.035, 'solid', 'slate'),
    ], [PN(0.38, 0.62, 'solid', 'slate', 'orderblue', 1.0)], fabric='cloth.lead.oiled')
    parts_f = boots(gid_f, sole_p, upper_p, top=0.45, wraps=1,
                    wrap_paint=P('bronze', 0.02, fabric='metal.bronze'), ease_top=0.028)
    entries.append(assemble_garment(
        gid_f, 'Tethis Lead-Soled Lagoon Diving Boots', 'feet', 'historians', parts_f
    ))
    return entries


# ===========================================================================================================
# 6. LU-TZE, "THE MELON MONK" / MWNG MELYN (`HM-18` Blakhed & The Labyrinth)
# ===========================================================================================================
def _build_lu_tze_melon_monk(sex, body_id):
    """HM-18 Blakhed & The Labyrinth — Lu-Tze, 'The Melon Monk' (`order_m/f_lutze_*`)."""
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    KNEE = core.KNEE
    a, b, up, bk, left = head_frame()
    d_bk = BACK_DIR
    entries = []

    # --- HEADPIECE: Plaited-Straw Sweeper's Hat over Snug Inner Cloth/Reed Skullcap (`f_low=0.14`, `covers_hair=True`) ---
    gid_h = f'order_{sex}_lutze_hat'
    parts_h = []

    straw_crown_p = P('bamboo', 0.07, [
        B('bottom', 0.0, 0.022, 'solid', 'osaffron'),
        B('top', 0.0, 0.03, 'stripes', 'weld', 'bamboo', 0.04),
    ], fabric='straw.reed.plaited')
    straw_brim_p = P('bamboo', 0.07, [
        B('bottom', 0.0, 0.018, 'stripes', 'weld', 'ochre', 0.04),
        B('top', 0.0, 0.015, 'solid', 'osaffron'),
    ], fabric='straw.reed.plaited')
    brow_sash_p = P('osaffron', 0.05, [
        B('top', 0.0, 0.008, 'solid', 'weld'),
        B('bottom', 0.0, 0.008, 'solid', 'omaroon'),
    ], fabric=COTTON)

    # Snug skull-hugging inner cloth/reed cap (`f_low=0.14`) under the wide plaited-straw hat
    inner_cap = _order_skullcap(gid_h + '_inner_cap', brow_sash_p, f_brow=0.60, f_low=0.14, high=1.09, ease=0.017, rows=13, n=38)
    parts_h.append(inner_cap)
    # the straw crown closes over the inner cap, which `_order_skullcap` keeps at f >= 1.10 and ease >= 17 mm: at 1.04 and
    # 20 mm the cap stood through the crown's top (the owner's review of 2026-12-14, "clipping in hat")
    straw_crown = head_rings(gid_h + '_crown', 0.60, 1.13, 0.026, straw_crown_p, n=38, rows=8, apex=True)
    straw_crown.rigid_joint = 'Head'
    parts_h.append(straw_crown)
    parts_h.append(brim(gid_h + '_brim', 0.60, 0.125, straw_brim_p, ease=0.026, rows=7, n=42,
                        droop=0.028, lift=0.006, scallop=0.03))
    parts_h.append(crown_band(gid_h + '_brow_sash', brow_sash_p, f0=0.60, f1=0.71, ease=0.031, flare=0.004, rows=4, n=38))

    c_tok = a + (b - a) * 0.65
    d_tok = -bk * 0.88 + left * 0.48
    d_tok /= np.linalg.norm(d_tok)
    pos_tok = _host_anchor(straw_crown, c_tok + d_tok * 0.12) + d_tok * 0.006
    tok_p = P('bone', 0.03, [
        B('top', 0.0, 0.012, 'solid', 'madder'),
        B('bottom', 0.0, 0.012, 'solid', 'madder'),
    ], [PN(0.10, 0.90, 'labyrinth_panel', 'bone', 'madder', 0.05)], fabric='shell.nacre')
    parts_h.append(blob(gid_h + '_kimr_token', pos_tok, (0.036, 0.014, 0.042),
                        tok_p, n=12, rows=5, out=d_tok, rigid_joint='Head'))

    entries.append(assemble_garment(
        gid_h, 'Melon Monk Plaited-Straw Sweeper Hat & Kimr Token', 'head', 'historians', parts_h,
        covers_hair=True, covers_face=False
    ))

    # --- TORSO: Road-Patched Saffron Kesa Sweeper's Robe, Rolled Sleeves, Proud Kimr Sash & Pocket Procrastinator ---
    gid_t = f'order_{sex}_lutze_robe'
    parts_t = []

    robe_p = P('osaffron', 0.06, [
        B('bottom', 0.0, 0.04, 'solid', 'omaroon'),
        B('bottom', 0.04, 0.11, 'saffron_kesa', 'weld', 'omaroon', 0.12),
        B('top', 0.0, 0.025, 'solid', 'omaroon'),
    ], [
        PN(0.14, 0.86, 'saffron_kesa', 'weld', 'osaffron', 0.22),
        PN(0.44, 0.56, 'solid', 'omaroon', 'osaffron', 1.0, down=0.38),
        PN(0.28, 0.36, 'patchwork_harlequin', 'ochre', 'omaroon', 0.14),
    ], fabric=COTTON)
    sl_p = P('osaffron', 0.06, [
        B('bottom', 0.0, 0.045, 'solid', 'weld'),
        B('bottom', 0.045, 0.065, 'solid', 'omaroon'),
    ], [PN(0.0, 1.0, 'saffron_kesa', 'weld', 'osaffron', 0.16)], fabric=COTTON)

    robe_body = torso_tube(gid_t + '_robe', TOP + 0.004, KNEE - 0.14, 0.018, robe_p,
                           n=48, hang_from=WAIST - 0.02, flare=0.14,
                           group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    parts_t.append(robe_body)
    parts_t.append(collar(gid_t + '_collar', P('omaroon', 0.05, [B('top', 0.0, 0.010, 'solid', 'weld')], fabric=COTTON),
                          height=0.028, flare=0.010, ease=0.022, open_front=True, rows=5, n=32))

    parts_t.append(sleeve(gid_t + '_sleeve_L', L, sl_p, f0=0.0, f1=0.68, ease=0.019, flare=0.012, rows=10, n=22))
    parts_t.append(sleeve(gid_t + '_sleeve_R', R, sl_p, f0=0.0, f1=0.68, ease=0.019, flare=0.012, rows=10, n=22))

    kimr_sash_p = P('madder', 0.05, [
        B('top', 0.0, 0.010, 'solid', 'cream'),
        B('bottom', 0.0, 0.010, 'solid', 'cream'),
    ], [PN(0.0, 1.0, 'labyrinth_panel', 'cream', 'madder', 0.09)], fabric=WOOL)
    kimr_tail_p = P('cream', 0.05, [
        B('bottom', 0.0, 0.08, 'labyrinth_panel', 'madder', 'cream', 0.08),
        B('bottom', 0.08, 0.10, 'solid', 'madder'),
    ], fabric=WOOL)
    sash_parts = _proud_sash_with_tail(gid_t, kimr_sash_p, kimr_tail_p, [robe_body], clearance=0.0088, tail=0.35)
    sash_band = sash_parts[0]
    parts_t.extend(sash_parts)

    c_hip = spine_at(WAIST - 0.02)
    d_key = np.array([0.88, -0.46, 0.0])
    d_key /= np.linalg.norm(d_key)
    pos_key_belt = _host_anchor(sash_band, c_hip + d_key * 0.18)
    pos_key = pos_key_belt + d_key * 0.008 - np.array([0.0, 0.0, 0.020])
    iron_p = P('iron', 0.02, fabric='metal.iron')
    kh_pt = tube(gid_t + '_key_hook', [pos_key_belt, pos_key + np.array([0.0, 0.0, 0.018])],
                 0.005, iron_p, n=8, rigid_joint='Hips')
    kr_pt = rosette(gid_t + '_key_ring', pos_key, d_key, np.array([0.0, 1.0, 0.0]),
                    0.024, iron_p, n=12, thick=0.006, rigid_joint='Hips')
    kh_pt.no_conform = True
    kr_pt.no_conform = True
    parts_t.extend([kh_pt, kr_pt])
    for idx_k, dz_dx in enumerate((-0.010, 0.010)):
        sk_pt = tube(f'{gid_t}_sweeper_key_{idx_k}', [
            pos_key + np.array([0.0, dz_dx, -0.014]),
            pos_key + np.array([0.0, dz_dx * 1.2, -0.068]),
        ], 0.0045, iron_p, n=8, rigid_joint='Hips')
        sk_pt.no_conform = True
        parts_t.append(sk_pt)

    d_pip = np.array([0.55, -0.83, 0.0])
    d_pip /= np.linalg.norm(d_pip)
    pos_pip_belt = _host_anchor(sash_band, c_hip + d_pip * 0.18)
    pos_pip = pos_pip_belt + d_pip * 0.010 - np.array([0.0, 0.0, 0.022])
    pip_p = P('weld', 0.05, [
        B('top', 0.0, 0.020, 'solid', 'omaroon'),
    ], fabric=COTTON)
    pc_pt = tube(gid_t + '_pip_cord', [pos_pip_belt, pos_pip + np.array([0.0, 0.0, 0.022])],
                 0.005, P('omaroon', 0.04, fabric=COTTON), n=8, rigid_joint='Hips')
    mp_pt = blob(gid_t + '_melon_pouch', pos_pip, (0.068, 0.034, 0.076),
                 pip_p, n=12, rows=5, out=d_pip, rigid_joint='Hips')
    pc_pt.no_conform = True
    mp_pt.no_conform = True
    parts_t.extend([pc_pt, mp_pt])

    d_proc = np.array([-0.68, -0.73, 0.0])
    d_proc /= np.linalg.norm(d_proc)
    pos_proc_belt = _host_anchor(sash_band, spine_at(WAIST + 0.005) + d_proc * 0.18)
    pos_proc = pos_proc_belt + d_proc * 0.012 - np.array([0.0, 0.0, 0.018])
    proc_p = P('brass', 0.02, [
        B('top', 0.0, 0.020, 'solid', 'gold'),
        B('bottom', 0.0, 0.020, 'solid', 'gold'),
    ], [PN(0.0, 1.0, 'procrastinator_wheel', 'godteal', 'omaroon', 0.06)], fabric='metal.gold')
    prb_pt = tube(gid_t + '_proc_bracket', [pos_proc_belt, pos_proc],
                  0.0065, P('brass', 0.02, fabric='metal.gold'), n=8, rigid_joint='Hips')
    pp_pt = tube(gid_t + '_pocket_procrastinator', [
        pos_proc + np.array([-0.010, -0.004, 0.052]),
        pos_proc + np.array([0.010, 0.004, -0.052]),
    ], 0.020, proc_p, n=14, rigid_joint='Hips')
    prb_pt.no_conform = True
    pp_pt.no_conform = True
    parts_t.extend([prb_pt, pp_pt])

    entries.append(assemble_garment(
        gid_t, 'Melon Monk Patched Saffron Robe & Pocket Procrastinator', 'torso', 'historians', parts_t
    ))

    # --- BACK: Scapula-Clear Sweeper's Dorsal Reed Frame, Diagonal Bamboo Broom, Calabash Gourd & Kimr Scroll ---
    gid_b = f'order_{sex}_lutze_broom'
    parts_b = []
    pad_b, anc_b = _order_dorsal_pad(
        gid_b,
        P('omaroon', 0.05, [B('top', 0.0, 0.02, 'solid', 'osaffron'), B('bottom', 0.0, 0.02, 'solid', 'bamboo')], fabric=COTTON),
        z_off=-0.02, pad_size=(0.23, 0.048, 0.25), clearance=0.045
    )
    parts_b.append(pad_b)

    br_top = anc_b + np.array([-0.14, 0.020, 0.28])
    br_mid = anc_b + np.array([0.10, 0.022, -0.20])
    br_tip = anc_b + np.array([0.19, 0.028, -0.39])
    bamboo_p = P('bamboo', 0.04, [
        B('top', 0.0, 0.02, 'solid', 'omaroon'),
        B('top', 0.16, 0.175, 'solid', 'ochre'),
        B('top', 0.34, 0.355, 'solid', 'ochre'),
    ], fabric='straw.reed.plaited')
    broom_head_p = P('bamboo', 0.07, [
        B('top', 0.0, 0.045, 'solid', 'omaroon'),
        B('top', 0.065, 0.085, 'solid', 'omaroon'),
        B('bottom', 0.0, 0.04, 'stripes', 'weld', 'ochre', 0.03),
    ], fabric='straw.reed.plaited')
    parts_b.append(tube(gid_b + '_broom_handle', [br_top, br_mid], 0.015, bamboo_p, n=10, rigid_joint='Spine2'))
    parts_b.append(horn(gid_b + '_broom_head', [br_mid, br_tip], 0.022, 0.072,
                        broom_head_p, n=14, rows=10, rigid_joint='Spine2'))

    g_base = anc_b + np.array([-0.068, 0.026, -0.055])
    gourd_p = P('ochre', 0.04, [
        B('top', 0.0, 0.022, 'solid', 'omaroon'),
    ], fabric='leather.polished')
    parts_b.append(blob(gid_b + '_gourd_bot', g_base, (0.094, 0.082, 0.104),
                        gourd_p, n=14, rows=6, out=d_bk, rigid_joint='Spine2'))
    parts_b.append(blob(gid_b + '_gourd_top', g_base + np.array([0.0, -0.002, 0.074]), (0.062, 0.056, 0.068),
                        gourd_p, n=12, rows=5, out=d_bk, rigid_joint='Spine2'))
    parts_b.append(tube(gid_b + '_gourd_stopper', [
        g_base + np.array([0.0, -0.002, 0.104]),
        g_base + np.array([0.0, -0.002, 0.126]),
    ], 0.011, P('bamboo', 0.04, fabric='straw.reed.plaited'), n=8, rigid_joint='Spine2'))

    sc_c = anc_b + np.array([0.025, 0.024, 0.075])
    scroll_p = P('cream', 0.03, [
        B('top', 0.0, 0.022, 'solid', 'bone'),
        B('bottom', 0.0, 0.022, 'solid', 'bone'),
        B('top', 0.11, 0.14, 'solid', 'madder'),
    ], [PN(0.0, 1.0, 'labyrinth_panel', 'madder', 'cream', 0.07)], fabric=COTTON)
    parts_b.append(tube(gid_b + '_kimr_scroll', [
        sc_c + np.array([0.11, 0.0, 0.035]),
        sc_c - np.array([0.11, 0.0, 0.035]),
    ], 0.022, scroll_p, n=12, rigid_joint='Spine2'))

    _lock_rigid_pack(parts_b)
    strap_p = P('osaffron', 0.05, [B('top', 0.0, 0.015, 'solid', 'omaroon')], fabric=COTTON)
    parts_b.extend(_back_shoulder_straps(gid_b, strap_p))

    entries.append(assemble_garment(
        gid_b, 'Melon Monk Bamboo Sweeper Broom, Gourd & Kimr Scroll', 'back', 'historians', parts_b
    ))
    return entries


# ===========================================================================================================
# 7. VOTH UNDERGROUND OPERATIVE (`HM-19` Voth, Shim & Nazar `PERSECUTED` Clandestine Chronicler)
# ===========================================================================================================
def _build_voth_underground(sex, body_id):
    """HM-19 Voth, Shim & Nazar Clandestine Underground Operative (`order_m/f_voth_*`)."""
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    KNEE = core.KNEE
    d_bk = BACK_DIR
    entries = []

    # --- HEADPIECE: Deep Vothic Disguise Cowl & Blitrit Plum Lower-Face Cloth Wrap ---
    gid_h = f'order_{sex}_voth_cowl'
    parts_h = []

    cowl_p = P('ashrobe', 0.06, [
        B('bottom', 0.0, 0.04, 'voth_glyphs', 'plum', 'charcoal', 0.07),
        B('top', 0.0, 0.03, 'solid', 'charcoal'),
    ], [
        PN(0.36, 0.64, 'solid', 'charcoal', 'ashrobe', 1.0),
    ], fabric='cloth.weave.burlap')
    wrap_p = P('plum', 0.05, [
        B('top', 0.0, 0.012, 'solid', 'ashrobe'),
        B('bottom', 0.0, 0.015, 'voth_glyphs', 'charcoal', 'plum', 0.05),
    ], [PN(0.0, 1.0, 'stripes', 'wine', 'plum', 0.04)], fabric=COTTON)

    parts_h.append(hood(gid_h + '_cowl', cowl_p, ease=0.035, ease_low=0.054,
                        open_front=0.86, low=-0.54, rows=15, n=36, peak=0.05, high=1.05))
    parts_h.append(sculpted_faceplate(
        gid_h + '_blitrit_wrap', wrap_p,
        f_top=0.29, f_bot=0.04, ease=0.020, span=0.50, rows=10, cols=23,
        brow_relief=0.0, nose_relief=0.014, cheek_relief=0.008, chin_relief=0.008, jaw_narrow=0.22
    ))

    entries.append(assemble_garment(
        gid_h, 'Voth Underground Disguise Cowl & Blitrit Face-Wrap', 'head', 'historians', parts_h,
        covers_hair=True, covers_face=False
    ))

    # --- TORSO: Reversible Smuggler-Chronicler's Coat, Shroudtaupe Capelet & Proud Belt Gear ---
    gid_t = f'order_{sex}_voth_cloak'
    parts_t = []

    cloak_p = P('ashrobe', 0.06, [
        B('bottom', 0.0, 0.09, 'voth_glyphs', 'plum', 'charcoal', 0.09),
        B('bottom', 0.09, 0.105, 'solid', 'plum'),
        B('top', 0.0, 0.025, 'solid', 'charcoal'),
    ], [
        PN(0.46, 0.54, 'saffron_kesa', 'osaffron', 'omaroon', 0.14, down=0.45),
        PN(0.43, 0.46, 'solid', 'plum', 'ashrobe', 1.0),
        PN(0.54, 0.57, 'solid', 'plum', 'ashrobe', 1.0),
        PN(0.20, 0.30, 'voth_glyphs', 'charcoal', 'ashrobe', 0.20),
        PN(0.70, 0.80, 'voth_glyphs', 'charcoal', 'ashrobe', 0.20),
    ], fabric=WOOL)
    capelet_p = P('shroudtaupe', 0.06, [
        B('bottom', 0.0, 0.024, 'voth_glyphs', 'plum', 'charcoal', 0.06),
        B('top', 0.0, 0.012, 'solid', 'charcoal'),
    ], fabric='cloth.weave.burlap')
    sl_p = P('ashrobe', 0.06, [
        B('bottom', 0.0, 0.010, 'solid', 'osaffron'),
        B('bottom', 0.010, 0.055, 'voth_glyphs', 'plum', 'charcoal', 0.06),
    ], fabric=WOOL)

    coat_body = torso_tube(gid_t + '_coat', TOP + 0.005, KNEE - 0.16, 0.019, cloak_p,
                           n=48, hang_from=WAIST - 0.02, flare=0.14,
                           group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    parts_t.append(coat_body)
    parts_t.append(collar_disc(gid_t + '_capelet', 0.082, capelet_p, drop=0.068, rows=8, n=44, scallop=0.05, ease=0.020))
    parts_t.extend(sleeves(gid_t, 'wrist', 0.019, sl_p, ease_end=0.028, rows=10))

    belt_p = P('charcoal', 0.04, [
        B('top', 0.0, 0.009, 'solid', 'plum'),
        B('bottom', 0.0, 0.009, 'solid', 'bronze'),
    ], fabric='leather.polished')
    belt_pt = _proud_belt(gid_t + '_belt', WAIST - 0.038, WAIST + 0.024, belt_p,
                          [coat_body], clearance=0.0088, n=56, rows=7, role='belt')
    parts_t.append(belt_pt)

    c_hip = spine_at(WAIST - 0.018)
    d_beac = np.array([-0.72, -0.69, 0.0])
    d_beac /= np.linalg.norm(d_beac)
    pos_beac_belt = _host_anchor(belt_pt, c_hip + d_beac * 0.18)
    pos_beac = pos_beac_belt + d_beac * 0.008 - np.array([0.0, 0.0, 0.018])
    beac_p = P('bronze', 0.02, [
        B('top', 0.0, 0.45, 'procrastinator_wheel', 'godteal', 'bronze', 0.035),
    ], fabric='metal.bronze')
    bc_pt = tube(gid_t + '_beacon_clip', [pos_beac_belt, pos_beac + np.array([0.0, 0.0, 0.016])],
                 0.005, P('bronze', 0.02, fabric='metal.bronze'), n=8, rigid_joint='Hips')
    mb_pt = rosette(gid_t + '_micro_beacon', pos_beac, d_beac, np.array([1.0, 0.0, 0.0]),
                    0.026, beac_p, n=14, thick=0.012, rigid_joint='Hips')
    bc_pt.no_conform = True
    mb_pt.no_conform = True
    parts_t.extend([bc_pt, mb_pt])

    d_nkey = np.array([0.76, -0.65, 0.0])
    d_nkey /= np.linalg.norm(d_nkey)
    pos_nkey_belt = _host_anchor(belt_pt, c_hip + d_nkey * 0.18)
    pos_nkey = pos_nkey_belt + d_nkey * 0.008 - np.array([0.0, 0.0, 0.022])
    nkey_p = P('gold', 0.02, [
        B('top', 0.0, 0.02, 'solid', 'turq'),
        B('bottom', 0.0, 0.025, 'solid', 'plum'),
    ], fabric='metal.gold')
    rkl_pt = tube(gid_t + '_ruin_key_loop', [pos_nkey_belt, pos_nkey + np.array([0.0, 0.0, 0.022])],
                  0.005, nkey_p, n=8, rigid_joint='Hips')
    rkb_pt = rosette(gid_t + '_ruin_key_bow', pos_nkey + np.array([0.0, 0.0, 0.022]),
                     d_nkey, np.array([1.0, 0.0, 0.0]), 0.018, nkey_p, n=12, thick=0.007, rigid_joint='Hips')
    rks_pt = tube(gid_t + '_ruin_key_shaft', [
        pos_nkey + d_nkey * 0.004 + np.array([0.0, 0.0, 0.010]),
        pos_nkey + d_nkey * 0.004 - np.array([0.0, 0.0, 0.072]),
    ], 0.0075, nkey_p, n=10, rigid_joint='Hips')
    for _pt in (rkl_pt, rkb_pt, rks_pt):
        _pt.no_conform = True
    parts_t.extend([rkl_pt, rkb_pt, rks_pt])

    entries.append(assemble_garment(
        gid_t, 'Voth Reversible Smuggler Coat & Concealed Saffron Lining', 'torso', 'historians', parts_t
    ))

    # --- BACK: Scapula-Clear Dorsal Burlap Frame, False-Bottomed Reed Basket & Terracotta Amphora ---
    gid_b = f'order_{sex}_voth_pack'
    parts_b = []
    pad_b, anc_b = _order_dorsal_pad(gid_b, P('shroudtaupe', 0.06, [B('top', 0.0, 0.02, 'solid', 'plum')], fabric='cloth.weave.burlap'),
                                     z_off=-0.02, pad_size=(0.24, 0.048, 0.26), clearance=0.045)
    parts_b.append(pad_b)

    bsk_x = -0.036
    bsk_y = float(anc_b[1]) + 0.056
    basket_p = P('bamboo', 0.07, [
        B('top', 0.0, 0.04, 'solid', 'charcoal'),
        B('bottom', 0.0, 0.045, 'voth_glyphs', 'plum', 'bamboo', 0.06),
        B('bottom', 0.09, 0.12, 'solid', 'plum'),
    ], fabric='straw.reed.plaited')
    parts_b.append(horn(gid_b + '_reed_basket', [
        np.array([bsk_x, bsk_y - 0.006, float(anc_b[2]) - 0.14]),
        np.array([bsk_x, bsk_y + 0.008, float(anc_b[2]) + 0.13]),
    ], 0.058, 0.076, basket_p, n=16, rows=9, rigid_joint='Spine2'))
    parts_b.append(blob(gid_b + '_false_bottom', np.array([bsk_x, bsk_y - 0.006, float(anc_b[2]) - 0.144]),
                        (0.118, 0.024, 0.118), P('charcoal', 0.05, fabric='straw.reed.plaited'),
                        n=14, rows=4, out=np.array([0.0, 0.0, -1.0]), rigid_joint='Spine2'))
    parts_b.append(blob(gid_b + '_basket_fill', np.array([bsk_x, bsk_y + 0.008, float(anc_b[2]) + 0.126]),
                        (0.148, 0.022, 0.148), P('shroudtaupe', 0.06, fabric='cloth.weave.burlap'),
                        n=14, rows=4, out=np.array([0.0, 0.0, 1.0]), rigid_joint='Spine2'))

    rub_p = P('ivory', 0.03, [
        B('top', 0.02, 0.045, 'solid', 'osaffron'),
        B('top', 0.045, 0.055, 'solid', 'omaroon'),
    ], fabric=COTTON)
    for idx_r, (dx_r, dy_r) in enumerate(((-0.024, -0.010), (0.024, 0.012))):
        parts_b.append(tube(f'{gid_b}_temple_rubbing_{idx_r}', [
            np.array([bsk_x + dx_r + 0.010, bsk_y + dy_r, float(anc_b[2]) + 0.215]),
            np.array([bsk_x + dx_r, bsk_y + dy_r, float(anc_b[2]) + 0.095]),
        ], 0.017, rub_p, n=10, rigid_joint='Spine2'))

    amp_c = anc_b + np.array([0.084, 0.036, -0.030])
    amp_p = P('terracotta', 0.04, [
        B('top', 0.0, 0.03, 'voth_glyphs', 'plum', 'terracotta', 0.05),
        B('bottom', 0.0, 0.03, 'solid', 'charcoal'),
    ], fabric='leather.polished')
    parts_b.append(blob(gid_b + '_amphora_body', amp_c, (0.092, 0.084, 0.18),
                        amp_p, n=14, rows=6, out=d_bk, rigid_joint='Spine2'))
    parts_b.append(horn(gid_b + '_amphora_neck', [
        amp_c + np.array([0.0, 0.0, 0.075]),
        amp_c + np.array([0.0, 0.0, 0.145]),
    ], 0.024, 0.034, amp_p, n=12, rows=5, rigid_joint='Spine2'))
    parts_b.append(blob(gid_b + '_amphora_stopper', amp_c + np.array([0.0, 0.0, 0.150]),
                        (0.052, 0.020, 0.052), P('osaffron', 0.04, fabric='cloth.canvas.oiled'),
                        n=10, rows=4, out=np.array([0.0, 0.0, 1.0]), rigid_joint='Spine2'))

    _lock_rigid_pack(parts_b)
    strap_p = P('shroudtaupe', 0.06, [B('top', 0.0, 0.02, 'solid', 'plum')], fabric='cloth.weave.burlap')
    parts_b.extend(_back_shoulder_straps(gid_b, strap_p))

    entries.append(assemble_garment(
        gid_b, 'Voth False-Bottomed Reed Basket & Amphora Smuggler Pack', 'back', 'historians', parts_b
    ))
    return entries


# ===========================================================================================================
# ENTRY POINT
# ===========================================================================================================
def build_historians_outer_nodes_kit():
    """Build all 44 Order of Historians outer-node & clandestine chapter pieces across male & female bodies."""
    entries = []
    for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
        b_ents = []
        b_ents.extend(_build_maritime_almanacker(sex, body_id))
        b_ents.extend(_build_astronomer_monk(sex, body_id))
        b_ents.extend(_build_ria_expeditionary(sex, body_id))
        b_ents.extend(_build_lux_envoy(sex, body_id))
        b_ents.extend(_build_tethis_diver(sex, body_id))
        b_ents.extend(_build_lu_tze_melon_monk(sex, body_id))
        b_ents.extend(_build_voth_underground(sex, body_id))
        for e in b_ents:
            e['_body'] = body_id
        entries.extend(b_ents)
    return entries
