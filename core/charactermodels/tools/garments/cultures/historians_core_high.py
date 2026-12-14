"""Order of Historians Core, Technical & High-Altitude Chapters (`HM-01`..`HM-10`).

Implements Module 3 of the Xanadu/Order Garment Expansion across male (`mpfb_male`)
and female (`mpfb_female`) bodies (`culture='historians'`):

0. Hygiene Upgrades for Existing History Monk Tiers (`9 x 2 = 18` pieces):
   - `order_{sex}_novice_shirt` (`torso`)
   - `order_{sex}_elder_trousers` (`legs`)
   - `order_{sex}_servant_boots` (`feet`)
   - `order_{sex}_monk_robe` (`torso`)
   - `order_{sex}_elder_robe` (`torso`)
   - `order_{sex}_elder_hat` (`head`)
   - `order_{sex}_agent_cowl` (`head`)
   - `order_{sex}_agent_coat` (`torso`)
   - `order_{sex}_agent_pack` (`back`)
   - `order_{sex}_pc_lancer_armor` (`torso`)
   - `order_{sex}_pc_lancer_pack` (`back`)

1. `abbot_chronicler` — `HM-01` Longsong Abbot-Chronicler & `HM-03` Qiblai Saffron Prismarch
2. `printer_artisan` — `HM-01` Sprin-Zam Movable-Type Printer, Paper Miller & Lens-Grinder
3. `oidong_courier` — `HM-01a` Oidong 9-Stage Relay Courier & `HM-06` Singing Gjar Watcher
4. `rc6_inquisitor` — `HM-10` Keepwell `RC-6` Apex-Hazard Seizure & Containment Specialist
5. `puna_excavator` — `HM-02` Tiguantin Viejo (`+4,616 m`) & `HM-05` White Gills Chronologist
6. `verge_chronicler` — `HM-09` Verge Scarp Dual-Zone Camel & East-Abyss Miasma Chronicler
"""
from contextlib import contextmanager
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
from garments import paint as paint_mod
from garments.core import (
    Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame,
    surface_out, chest_front, ring_points, smooth_push, assemble_garment
)
from garments.paint import P, B, PN, C, COTTON, WOOL
from garments.types.torso import (
    torso_tube, collar, stand_collar, collar_disc, cape, tabard, band, pauldron
)
from garments.types.limbs import limb_tube, sleeve, sleeves, trousers
from garments.types.footwear import boots
from garments.types.headgear import (
    head_rings, sculpted_faceplate, sculpted_cranium, hood, hood_throat,
    tower_hat, crown_band, crest, horn
)
from garments.types.accoutrements import (
    blob, pouch_belt, pack_straps, tube, rosette
)
if __package__:
    from .historians import (
        BACK_DIR,
        _order_skullcap,
        _order_mitre_cap,
        _host_anchor,
        _proud_crossed_sash,
        _proud_belt,
        _proud_open_panel,
        _proud_pouch_belt,
        _order_dorsal_pad,
        _lock_rigid_pack,
    )
else:
    from historians import (
        BACK_DIR,
        _order_skullcap,
        _order_mitre_cap,
        _host_anchor,
        _proud_crossed_sash,
        _proud_belt,
        _proud_open_panel,
        _proud_pouch_belt,
        _order_dorsal_pad,
        _lock_rigid_pack,
    )

LANCER_COLORS = {
    'lancer_cream':  (0.92, 0.88, 0.56),
    'lancer_red':    (0.78, 0.14, 0.14),
    'lancer_steel':  (0.46, 0.49, 0.47),
    'lancer_orange': (0.82, 0.40, 0.18),
    'lancer_cyan':   (0.28, 0.90, 0.96),
}
for _lk, _lv in LANCER_COLORS.items():
    C.setdefault(_lk, _lv)


@contextmanager
def _lancer_motif_ctx():
    orig = paint_mod.motif

    def _patched(style, w, h, fg, bg, aspect=1.0):
        if style == 'lancer_jagged_border':
            u = np.linspace(0.0, 1.0, max(w, 2), endpoint=False)[None, :]
            v = np.linspace(0.0, 1.0, max(h, 2), endpoint=False)[:, None]
            img = np.empty((max(h, 2), max(w, 2), 3), dtype=np.float64)
            img[:] = C['lancer_cream']
            au = np.abs(u - 0.5) * 2.0
            zag = 0.62 + 0.22 * np.abs(((v * 4.0) % 1.0) - 0.5) * 2.0
            in_red = (au > zag) | (v > 0.90)
            img[in_red] = C['lancer_red']
            dv = ((v * 10.0) % 1.0) - 0.5
            du = (au - 0.44) * 4.0
            dots = (np.hypot(du, dv) < 0.22) & (~in_red)
            img[dots] = C['lancer_red']
            return np.clip(img, 0.0, 1.0)
        return orig(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _patched
    try:
        yield
    finally:
        paint_mod.motif = orig


# ===========================================================================================================
# SHARED GEOMETRY HELPERS (Strict Conformance & Zero-Float Accoutrements)
# ===========================================================================================================
def _head_landmarks():
    """Return `(a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown)` calibrated to true `base.glb` eye/brow primitives."""
    from garments.types.headgear import head_landmarks_exact
    return head_landmarks_exact()[:9]


def _build_chest_chain(gid_prefix, z_neck, w_loop, drop_z, coat_ease, link_paint, n_links=33):
    """Build a continuous 3D chest chain (`horn` inner cord + overlapping `blob` links, `role='trinket'`)."""
    parts = []
    curve_pts = []
    n_curve = 25
    for k in range(n_curve):
        u = k / float(n_curve - 1)
        ang = (u - 0.5) * 0.94 * math.pi
        bx = math.sin(ang) * w_loop
        bz = z_neck - math.cos(ang) * drop_z
        curve_pts.append(chest_front(bz, coat_ease + 0.0035, x=bx))
    parts.append(horn(f'{gid_prefix}_cord', curve_pts, 0.0055, 0.0055, link_paint,
                      n=8, rows=n_curve, rigid_joint='Spine2', role='trinket'))
    for k in range(n_links):
        u = k / float(n_links - 1)
        ang = (u - 0.5) * 0.94 * math.pi
        bx = math.sin(ang) * w_loop
        bz = z_neck - math.cos(ang) * drop_z
        b_pos = chest_front(bz, coat_ease + 0.0040, x=bx)
        sx = 0.015 if (k % 2 == 0) else 0.012
        sz = 0.012 if (k % 2 == 0) else 0.015
        parts.append(blob(f'{gid_prefix}_link_{k}', b_pos, (sx, 0.010, sz), link_paint,
                          n=8, rows=4, out=FRONT, rigid_joint='Spine2', role='trinket'))
    return parts


def _build_cuff_palm_gloves(gid, cuff_p, palm_p):
    """Paired forearm cuffs + full 5-finger gloves (for `*_gloves`/`*_gauntlets`) or palm wraps (`*_cuffs`)."""
    from garments.types.limbs import full_gloves
    if gid.endswith(('_gloves', '_gauntlets')):
        return full_gloves(gid, cuff_p, palm_p, f0=0.64, ease=0.016)
    parts = []
    for s in (L, R):
        parts.append(sleeve(f'{gid}_cuff_{s[0]}', s, cuff_p, f0=0.68, f1=0.98,
                            ease=0.016, flare=0.004, rows=6, n=20))
        w_pt = J(s + 'Hand')
        idx1, pnk1 = J(s + 'HandIndex1'), J(s + 'HandPinky1')
        knuckles = 0.25 * (idx1 + J(s + 'HandMiddle1') + J(s + 'HandRing1') + pnk1)
        d_hand = knuckles - w_pt
        u_ax = d_hand / np.linalg.norm(d_hand)
        x_ax = (idx1 - pnk1) - u_ax * np.dot(idx1 - pnk1, u_ax)
        x_ax /= np.linalg.norm(x_ax)
        y_ax = np.cross(u_ax, x_ax)
        y_ax /= np.linalg.norm(y_ax)
        rows_arr = []
        for t in np.linspace(0.0, 0.92, 5):
            cc = w_pt + d_hand * t
            rx, ry = 0.041 + 0.006 * t, 0.022 * (1.0 - 0.10 * t)
            rows_arr.append([
                cc + x_ax * (math.cos(an) * rx) + y_ax * (math.sin(an) * ry)
                for an in np.linspace(0, 2 * math.pi, 20, endpoint=False)
            ])
        palm = Part(f'{gid}_palm_{s[0]}', np.array(rows_arr), True, ['helper-tights'] * 5,
                    palm_p, rigid_joint=s + 'Hand', role='cuff', side=s[0])
        palm.is_arm = True
        parts.append(palm)
    return parts


def _build_back_straps(gid_b, strap_p):
    """Paired flat shoulder-harness loops anchoring a dorsal pack flush over the clavicles & chest."""
    return pack_straps(gid_b, strap_p)


# ===========================================================================================================
# 0. HYGIENE UPGRADES FOR EXISTING HISTORY MONK TIERS
# ===========================================================================================================
def _build_hygiene_upgrades(sex, body_id):
    """Build upgraded base-tier & PC History Monk pieces for `sex`."""
    set_body(body_id)
    TOP = core.TOP
    SHOULDER = core.SHOULDER
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    KNEE = core.KNEE
    ANKLE = core.ANKLE
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown = _head_landmarks()
    d_bk = BACK_DIR
    entries = []

    # 0.1 `order_{sex}_novice_shirt` (`torso`): Extended saffron monastic shirt (`CROTCH + 0.04`)
    gid_ns = f'order_{sex}_novice_shirt'
    parts_ns = []
    placket_len = TOP - WAIST + 0.04
    shirt_p = P('osaffron', 0.04, [
        B('top', 0.0, 0.018, 'solid', 'omaroon'),
        B('bottom', 0.0, 0.024, 'solid', 'omaroon'),
    ], [
        PN(0.45, 0.55, 'saffron_kesa', 'gold', 'omaroon', 0.10, down=placket_len),
        PN(0.43, 0.45, 'solid', 'omaroon', 'osaffron', 1.0, down=placket_len),
        PN(0.55, 0.57, 'solid', 'omaroon', 'osaffron', 1.0, down=placket_len),
    ], fabric=COTTON)
    ns_body = torso_tube(gid_ns, TOP, CROTCH + 0.04, 0.015, shirt_p,
                         n=46, rows=16, hang_from=WAIST - 0.02, flare=0.04,
                         group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    parts_ns.append(ns_body)
    parts_ns.append(collar(gid_ns + '_collar',
                           P('omaroon', 0.04, [B('top', 0.0, 0.008, 'solid', 'osaffron')], fabric=COTTON),
                           height=0.028, flare=0.008, ease=0.020))
    sl_ns = P('osaffron', 0.04, [
        B('bottom', 0.0, 0.024, 'solid', 'omaroon'),
        B('bottom', 0.024, 0.045, 'saffron_kesa', 'gold', 'osaffron', 0.04),
    ], fabric=COTTON)
    parts_ns.extend(sleeves(gid_ns, 'elbow', 0.017, sl_ns, ease_end=0.026, rows=6))
    sash_ns = P('omaroon', 0.04, [
        B('top', 0.0, 0.010, 'solid', 'osaffron'),
        B('bottom', 0.0, 0.010, 'solid', 'osaffron'),
    ], fabric=WOOL)
    parts_ns.append(_proud_belt(gid_ns + '_sash', WAIST - 0.030, WAIST + 0.035, sash_ns,
                                [ns_body], clearance=0.0088, n=54, rows=7, role='band'))
    entries.append(assemble_garment(gid_ns, "Novice's Saffron Monastic Shirt", 'torso', 'historians', parts_ns))

    # 0.2 `order_{sex}_elder_trousers` (`legs`, `legged=True`): Warm `omaroon` wool under-trousers
    gid_et = f'order_{sex}_elder_trousers'
    trou_et = P('omaroon', 0.04, [
        B('bottom', 0.0, 0.022, 'solid', 'gold'),
        B('bottom', 0.022, 0.060, 'saffron_kesa', 'gold', 'osaffron', 0.045),
        B('top', 0.0, 0.025, 'solid', 'osaffron'),
    ], fabric=WOOL)
    entries.append(assemble_garment(
        gid_et, "Elder's Maroon Wool Under-Trousers", 'legs', 'historians',
        trousers(gid_et, trou_et, ease=0.014, ease_end=0.016, cuff=ANKLE + 0.055),
        legged=True
    ))

    # 0.3 `order_{sex}_servant_boots` (`feet`): Oidong felt-and-leather boots
    gid_sb = f'order_{sex}_servant_boots'
    sole_sb = P('yakbrown', 0.06, [B('top', 0.0, 0.012, 'solid', 'leather')], fabric='leather.polished')
    upper_sb = P('omaroon', 0.05, [
        B('top', 0.0, 0.038, 'stripes', 'orderblue', 'osaffron', 0.016),
        B('bottom', 0.0, 0.035, 'solid', 'yakbrown'),
    ], [
        PN(0.40, 0.60, 'cholet_pangden', 'osaffron', 'orderblue', 0.06),
    ], fabric='cloth.felt.boiled')
    entries.append(assemble_garment(
        gid_sb, 'Oidong Lower-Ward Felt & Leather Boots', 'feet', 'historians',
        boots(gid_sb, sole_sb, upper_sb, top=0.50, ease_top=0.030)
    ))

    # 0.3b `order_{sex}_monk_robe`, `order_{sex}_elder_robe`, `order_{sex}_elder_hat`
    gid_mr = f'order_{sex}_monk_robe'
    parts_mr = []
    mr_p = P('osaffron', 0.04, [
        B('top', 0.0, 0.018, 'solid', 'omaroon'),
        B('bottom', 0.0, 0.025, 'solid', 'omaroon'),
        B('bottom', 0.025, 0.068, 'saffron_kesa', 'gold', 'osaffron', 0.06),
    ], [
        PN(0.44, 0.56, 'saffron_kesa', 'gold', 'omaroon', 0.14, down=0.42),
        PN(0.42, 0.44, 'solid', 'omaroon', 'osaffron', 1.0, down=0.42),
        PN(0.56, 0.58, 'solid', 'omaroon', 'osaffron', 1.0, down=0.42),
    ], fabric=COTTON)
    mr_sl = P('osaffron', 0.04, [
        B('bottom', 0.0, 0.024, 'solid', 'omaroon'),
        B('bottom', 0.024, 0.056, 'saffron_kesa', 'gold', 'osaffron', 0.045),
    ], fabric=COTTON)
    mr_body = torso_tube(gid_mr, TOP, ANKLE + 0.05, 0.016, mr_p,
                         n=48, rows=22, hang_from=WAIST - 0.03, flare=0.16,
                         group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    parts_mr.append(mr_body)
    parts_mr.append(collar(gid_mr + '_collar',
                           P('omaroon', 0.04, [B('top', 0.0, 0.008, 'solid', 'osaffron')], fabric=COTTON),
                           height=0.028, flare=0.008, ease=0.020))
    parts_mr.append(_proud_belt(gid_mr + '_sash', WAIST - 0.030, WAIST + 0.035,
                                P('omaroon', 0.03, [B('top', 0.0, 0.008, 'solid', 'gold'),
                                                    B('bottom', 0.0, 0.008, 'solid', 'gold')], fabric=WOOL),
                                [mr_body], clearance=0.0088, n=54, rows=7, role='band'))
    parts_mr.extend(sleeves(gid_mr, 'wrist', 0.016, mr_sl, ease_end=0.052, rows=10))
    entries.append(assemble_garment(gid_mr, "Monk's saffron robe", 'torso', 'historians', parts_mr))

    # Elder robe with proud 64-col diagonal `zen` shawl + proud 56-col waist sash
    gid_er = f'order_{sex}_elder_robe'
    parts_er = []
    er_p = P('omaroon', 0.04, [
        B('top', 0.0, 0.018, 'solid', 'gold'),
        B('bottom', 0.0, 0.028, 'solid', 'osaffron'),
        B('bottom', 0.028, 0.075, 'saffron_kesa', 'gold', 'omaroon', 0.07),
    ], [
        PN(0.43, 0.57, 'saffron_kesa', 'gold', 'osaffron', 0.14, down=0.44),
        PN(0.41, 0.43, 'solid', 'gold', 'omaroon', 1.0, down=0.44),
        PN(0.57, 0.59, 'solid', 'gold', 'omaroon', 1.0, down=0.44),
    ], fabric=WOOL)
    er_zen = P('osaffron', 0.04, [
        B('top', 0.0, 0.016, 'solid', 'gold'),
        B('bottom', 0.0, 0.016, 'solid', 'gold'),
    ], [PN(0.0, 1.0, 'saffron_kesa', 'gold', 'osaffron', 0.09)], fabric=COTTON)
    er_sl = P('omaroon', 0.04, [
        B('bottom', 0.0, 0.028, 'solid', 'osaffron'),
        B('bottom', 0.028, 0.055, 'solid', 'gold'),
    ], fabric=WOOL)
    er_body = torso_tube(gid_er, TOP, ANKLE + 0.05, 0.016, er_p,
                         n=48, rows=22, hang_from=WAIST - 0.03, flare=0.16,
                         group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    er_col = collar(gid_er + '_collar',
                    P('osaffron', 0.04, [B('top', 0.0, 0.008, 'solid', 'gold')], fabric=WOOL),
                    height=0.030, flare=0.008, ease=0.020)
    er_slv = sleeves(gid_er, 'wrist', 0.016, er_sl, ease_end=0.056, rows=10)
    zen_pt = _proud_crossed_sash(gid_er + '_zen', er_zen, [er_body, er_col] + er_slv,
                                 z_low=WAIST + 0.006, z_high=TOP - 0.028,
                                 width=0.096, high=math.pi * 0.47, clearance=0.0090, rows=7, n=64)
    er_sash = _proud_belt(gid_er + '_sash', WAIST - 0.032, WAIST + 0.036,
                          P('osaffron', 0.03, [B('top', 0.0, 0.008, 'solid', 'gold'),
                                               B('bottom', 0.0, 0.008, 'solid', 'gold')], fabric=COTTON),
                          [er_body, zen_pt], clearance=0.0088, n=56, rows=7, role='band')
    parts_er.extend([er_body, er_col] + er_slv + [zen_pt, er_sash])
    entries.append(assemble_garment(gid_er, "Elder's robe and shawl", 'torso', 'historians', parts_er))

    # Elder crested pandita hat (`order_{sex}_elder_hat`) with full occipital/nape coverage (`f_low=0.14`)
    gid_eh = f'order_{sex}_elder_hat'
    eh_cap_p = P('osaffron', 0.04, [
        B('bottom', 0.0, 0.035, 'solid', 'omaroon'),
        B('top', 0.0, 0.020, 'solid', 'gold'),
    ], [PN(0.0, 1.0, 'saffron_kesa', 'gold', 'osaffron', 0.08)], fabric=WOOL)
    eh_dome = _order_skullcap(gid_eh + '_cap', eh_cap_p, f_brow=0.60, f_low=0.14, high=1.12, ease=0.019, rows=13, n=38)
    eh_crest_p = P('osaffron', 0.05, [
        B('top', 0.0, 0.5, 'stripes', 'kesar', 'osaffron', 0.012),
        B('bottom', 0.0, 0.02, 'solid', 'omaroon'),
    ], fabric=WOOL)
    eh_crest = crest(gid_eh + '_crest', 0.080, eh_crest_p, rows=6, cols=15, sweep=0.035,
                     a0=-0.78, a1=1.10, host_part=eh_dome)
    entries.append(assemble_garment(
        gid_eh, "Elder's crested hat", 'head', 'historians', [eh_dome, eh_crest],
        covers_hair=True, covers_face=False
    ))

    # 0.4 `order_{sex}_agent_cowl` (`head`): HM-10 Keepwell Field Operative road hood
    gid_ac = f'order_{sex}_agent_cowl'
    parts_ac = []
    cowl_p = P('orderblue', 0.04, [
        B('top', 0.0, 0.024, 'solid', 'omaroon'),
        B('bottom', 0.0, 0.032, 'solid', 'omaroon'),
    ], [
        PN(0.0, 0.14, 'saffron_kesa', 'osaffron', 'omaroon', 0.05),
        PN(0.86, 1.0, 'saffron_kesa', 'osaffron', 'omaroon', 0.05),
        PN(0.36, 0.64, 'diamond_quilt', 'indigo', 'orderblue', 0.10),
    ], fabric=WOOL)
    ac_hood = hood(gid_ac + '_hood', cowl_p, ease=0.032, ease_low=0.050,
                   open_front=0.90, low=-0.52, rows=14, n=34, peak=0.04, high=1.02)
    parts_ac.append(ac_hood)
    # the throat the face cut leaves bare, under the hood's edges (the owner's review of 2026-12-14: the hood did not connect)
    parts_ac.append(hood_throat(gid_ac + '_throat', cowl_p, ease_low=0.050, open_front=0.90, low=-0.52))
    V_ah = ac_hood.P.reshape(-1, 3)
    front_ah = V_ah[(np.abs(V_ah[:, 0]) <= 0.025) & (V_ah[:, 1] < float(a[1]) - 0.04) & (V_ah[:, 2] > float(a[2]) + 0.08)]
    if len(front_ah):
        brow_rim_pt = front_ah[int(np.argmin(front_ah[:, 2]))]
        target_pin = brow_rim_pt + up * 0.016
        pin_pos = V_ah[int(np.argmin(np.linalg.norm(V_ah - target_pin[None, :], axis=1)))] - bk * 0.002
    else:
        c_pin = a + (b - a) * (f_brow + 0.08)
        pin_pos = c_pin - bk * ((first_hit(c_pin, -bk) or 0.100) + 0.030)
    parts_ac.append(rosette(
        gid_ac + '_wheel_pin', pin_pos, -bk, left, 0.022,
        P('bronze', 0.02, [B('top', 0.0, 0.45, 'procrastinator_wheel', 'godteal', 'bronze', 0.035)],
          fabric='metal.bronze'),
        n=12, thick=0.009, rigid_joint='Head'
    ))
    entries.append(assemble_garment(
        gid_ac, 'Keepwell Field Operative Road Hood', 'head', 'historians', parts_ac,
        covers_hair=True, covers_face=False
    ))

    # 0.5 `order_{sex}_agent_coat` (`torso`): Upgraded knee-length HM-10 Keepwell quilted road coat
    gid_at = f'order_{sex}_agent_coat'
    parts_at = []
    coat_at = P('orderblue', 0.04, [
        B('top', 0.0, 0.022, 'solid', 'omaroon'),
        B('bottom', 0.0, 0.028, 'solid', 'omaroon'),
        B('bottom', 0.028, 0.066, 'saffron_kesa', 'osaffron', 'omaroon', 0.06),
    ], [
        PN(0.0, 1.0, 'diamond_quilt', 'indigo', 'orderblue', 0.14),
        PN(0.43, 0.47, 'saffron_kesa', 'osaffron', 'omaroon', 0.08),
        PN(0.53, 0.57, 'saffron_kesa', 'osaffron', 'omaroon', 0.08),
        PN(0.47, 0.53, 'solid', 'omaroon', 'indigo', 1.0, down=TOP - WAIST + 0.04),
    ], fabric='cloth.quilted.diamond')
    at_body = torso_tube(gid_at, TOP, KNEE + 0.02, 0.018, coat_at,
                         n=48, rows=20, hang_from=WAIST - 0.02, flare=0.12,
                         group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    parts_at.append(at_body)
    parts_at.append(stand_collar(
        gid_at, P('omaroon', 0.04, [B('top', 0.0, 0.010, 'solid', 'osaffron'),
                                    B('bottom', 0.0, 0.010, 'solid', 'bronze')], fabric=WOOL),
        high=0.036
    ))
    sh_at = P('leather', 0.04, [
        B('bottom', 0.0, 0.022, 'solid', 'bronze'),
        B('top', 0.0, 0.018, 'solid', 'omaroon'),
    ], fabric='leather.polished')
    parts_at.append(pauldron(gid_at + '_pauldron_L', L, sh_at, reach=0.34, ease=0.024, flare_end=0.98))
    parts_at.append(pauldron(gid_at + '_pauldron_R', R, sh_at, reach=0.34, ease=0.024, flare_end=0.98))
    sl_at = P('orderblue', 0.04, [
        B('bottom', 0.0, 0.030, 'solid', 'omaroon'),
        B('bottom', 0.030, 0.056, 'saffron_kesa', 'osaffron', 'omaroon', 0.045),
    ], [
        PN(0.0, 1.0, 'diamond_quilt', 'indigo', 'orderblue', 0.11),
    ], fabric='cloth.quilted.diamond')
    parts_at.extend(sleeves(gid_at, 'wrist', 0.018, sl_at, ease_end=0.026, rows=9))
    belt_at = P('omaroon', 0.04, [
        B('top', 0.0, 0.010, 'solid', 'osaffron'),
        B('bottom', 0.0, 0.010, 'solid', 'bronze'),
    ], [
        PN(0.46, 0.54, 'procrastinator_wheel', 'bronze', 'omaroon', 0.05),
    ], fabric=WOOL)
    pouch_at = P('saddle', 0.04, [
        B('top', 0.0, 0.022, 'solid', 'bronze'),
        B('bottom', 0.0, 0.014, 'solid', 'omaroon'),
    ], fabric='leather.polished')
    parts_at.extend(_proud_pouch_belt(gid_at, belt_at, pouch_at, [at_body], clearance=0.0088))
    entries.append(assemble_garment(
        gid_at, 'Keepwell Field Operative Quilted Road Coat', 'torso', 'historians', parts_at
    ))

    # 0.6 `order_{sex}_agent_pack` (`back`): Keepwell leather field pack, scroll tube & detector cylinder
    gid_ap = f'order_{sex}_agent_pack'
    parts_ap = []
    pad_ap, anc_ap = _order_dorsal_pad(gid_ap, P('leather', 0.04, fabric='leather.polished'),
                                       z_off=-0.02, pad_size=(0.23, 0.046, 0.26), clearance=0.045)
    parts_ap.append(pad_ap)
    pack_c = anc_ap + d_bk * 0.012
    pack_ap_p = P('saddle', 0.04, [
        B('top', 0.0, 0.035, 'solid', 'leather'),
        B('bottom', 0.0, 0.028, 'solid', 'leather'),
    ], [
        PN(0.20, 0.26, 'solid', 'omaroon', 'saddle', 1.0),
        PN(0.74, 0.80, 'solid', 'omaroon', 'saddle', 1.0),
    ], fabric='leather.polished')
    parts_ap.append(blob(gid_ap + '_pack', pack_c, (0.22, 0.10, 0.27), pack_ap_p,
                         n=16, rows=7, out=d_bk, rigid_joint='Spine2'))
    parts_ap.append(blob(gid_ap + '_flap', pack_c + np.array([0.0, 0.006, 0.112]), (0.21, 0.10, 0.075),
                         P('leather', 0.04, [B('bottom', 0.0, 0.016, 'solid', 'bronze')], fabric='leather.polished'),
                         n=14, rows=5, out=d_bk, rigid_joint='Spine2'))
    scr_c = pack_c + np.array([0.0, 0.018, 0.155])
    scr_p = P('omaroon', 0.03, [
        B('top', 0.0, 0.022, 'solid', 'bronze'),
        B('bottom', 0.0, 0.022, 'solid', 'bronze'),
    ], [PN(0.0, 1.0, 'longsong_glyph', 'gold', 'omaroon', 0.06)], fabric='leather.polished')
    parts_ap.append(tube(gid_ap + '_scroll_tube',
                         [scr_c - np.array([0.125, 0.0, 0.0]), scr_c + np.array([0.125, 0.0, 0.0])],
                         0.026, scr_p, n=12, rigid_joint='Spine2'))
    parts_ap.append(rosette(gid_ap + '_wax_seal', scr_c + np.array([0.0, 0.025, 0.0]), d_bk,
                            np.array([1.0, 0.0, 0.0]), 0.018,
                            P('holyred', 0.02, fabric='leather.polished'), n=10, thick=0.007, rigid_joint='Spine2'))
    det_c = pack_c + np.array([-0.115, 0.018, -0.010])
    det_p = P('bronze', 0.02, [
        B('top', 0.0, 0.020, 'solid', 'slate'),
        B('bottom', 0.0, 0.020, 'solid', 'slate'),
    ], [PN(0.0, 1.0, 'procrastinator_wheel', 'godteal', 'bronze', 0.06)], fabric='metal.bronze')
    parts_ap.append(tube(gid_ap + '_anomaly_detector',
                         [det_c + np.array([0.0, 0.0, 0.088]), det_c - np.array([0.0, 0.0, 0.088])],
                         0.028, det_p, n=14, rigid_joint='Spine2'))
    parts_ap.append(rosette(gid_ap + '_detector_dial', det_c + np.array([0.0, 0.026, 0.040]), d_bk,
                            np.array([1.0, 0.0, 0.0]), 0.018,
                            P('godteal', 0.02, [B('bottom', 0.0, 0.006, 'solid', 'bronze')],
                              fabric='glass.moonglass.leaded'),
                            n=10, thick=0.006, rigid_joint='Spine2'))
    _lock_rigid_pack(parts_ap)
    parts_ap.extend(_build_back_straps(gid_ap, P('leather', 0.04, fabric='leather.polished')))
    entries.append(assemble_garment(
        gid_ap, 'Keepwell Operative Field Pack & Anomaly Detector', 'back', 'historians', parts_ap
    ))

    # 0.7 `order_{sex}_pc_lancer_armor` (`torso`, `type='pc'`): Zero-bleed Relic-Lancer Cuirass, Proud Sash/Belt & Coat-Tails
    with _lancer_motif_ctx():
        gid_la = f'order_{sex}_pc_lancer_armor'
        parts_la = []
        cuirass_lp = P('lancer_steel', 0.03, [
            B('bottom', 0.0, 0.03, 'solid', 'soot'),
            B('top', 0.0, 0.03, 'solid', 'soot'),
        ], fabric='metal.iron')
        cuirass_lpt = torso_tube(gid_la + '_cuirass', TOP + 0.005, WAIST - 0.026, 0.024, cuirass_lp,
                                 n=48, rows=14, hull_from=CHEST + 0.02)
        parts_la.append(cuirass_lpt)

        cyan_lens_p = P('lancer_cyan', 0.01, [B('top', 0.0, 0.015, 'solid', 'lancer_steel')], fabric='beads.glass')
        for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
            l_pos = chest_front(CHEST + 0.01, 0.029, x=sgn * 0.072)
            parts_la.append(rosette(f'{gid_la}_chest_lens_{tag}', l_pos, FRONT,
                                    np.array([1.0, 0.0, 0.0]), 0.027, cyan_lens_p, n=12, thick=0.010, rigid_joint='Spine2'))

        mantle_lp = P('lancer_cream', 0.03, [
            B('bottom', 0.0, 0.035, 'dentils', 'lancer_red', 'lancer_cream', 0.03),
        ], [
            PN(0.0, 1.0, 'stripes', 'lancer_red', 'lancer_cream', 0.075),
        ], fabric='cloth.wool')
        parts_la.append(collar_disc(gid_la + '_mantle', 0.11, mantle_lp, drop=0.092, rows=9, n=46, scallop=0.06, ease=0.023, z_off=-0.001))
        pauld_by_side = {}
        for side_nm, side_c in (('Left', L), ('Right', R)):
            p_pld = pauldron(f'{gid_la}_pauldron_{side_nm}', side_c, mantle_lp, reach=0.38, ease=0.028, flare_end=1.02)
            pauld_by_side[side_nm] = p_pld
            parts_la.append(p_pld)

        V_pld_l = pauld_by_side['Left'].P.reshape(-1, 3)
        arm_l_piv = J('LeftArm')
        for idx_sp, x_off_arm in enumerate((0.028, 0.062)):
            q_sh = arm_l_piv + np.array([x_off_arm, 0.0, 0.055])
            p_surf_sh = V_pld_l[int(np.argmin(np.linalg.norm(V_pld_l - q_sh[None, :], axis=1)))]
            d_sh_sp = np.array([0.32, 0.0, 0.947])
            d_sh_sp /= np.linalg.norm(d_sh_sp)
            parts_la.append(rosette(f'{gid_la}_sh_socket_{idx_sp}', p_surf_sh, d_sh_sp, np.array([0.0, 1.0, 0.0]),
                                    0.016, P('gold', 0.01, fabric='metal.gold'), n=10, thick=0.008, rigid_joint='LeftArm'))
            sh_pts = [p_surf_sh - d_sh_sp * 0.010 + d_sh_sp * (0.125 * t) for t in np.linspace(0, 1, 5)]
            parts_la.append(horn(f'{gid_la}_sh_spike_{idx_sp}', sh_pts, 0.011, 0.002, P('gold', 0.01, fabric='metal.gold'),
                                 n=8, rows=5, rigid_joint='LeftArm'))

        tail_lp = P('lancer_cream', 0.03, [
            B('bottom', 0.0, 0.05, 'solid', 'lancer_red'),
        ], [
            PN(0.0, 1.0, 'lancer_jagged_border', 'lancer_red', 'lancer_cream', 0.42),
        ], fabric='cloth.canvas')
        coattails_pt = torso_tube(gid_la + '_coattails', WAIST + 0.010, ANKLE + 0.08, 0.026, tail_lp,
                                  n=44, rows=18, hang_from=WAIST - 0.025, ease_bottom=0.046, flare=0.14,
                                  arc=(-math.pi * 0.68, math.pi * 0.68), layer=2)
        parts_la.append(coattails_pt)

        tab_pts = tabard(gid_la + '_tabard', KNEE + 0.04, WAIST + 0.005, tail_lp, width=0.16, ease=0.030, front=True, back=False)
        for tpt in tab_pts:
            _proud_open_panel(tpt, [cuirass_lpt, coattails_pt], clearance=0.0085, z_min_conform=CROTCH - 0.01)
            parts_la.append(tpt)

        orange_sash_pt = _proud_belt(gid_la + '_orange_sash', WAIST - 0.012, WAIST + 0.048,
                                     P('lancer_orange', 0.04, fabric='cloth.cotton'),
                                     [cuirass_lpt, coattails_pt] + tab_pts, clearance=0.0085, n=56, rows=7, role='band')
        steel_belt_pt = _proud_belt(gid_la + '_steel_belt', WAIST - 0.052, WAIST + 0.006,
                                    cuirass_lp,
                                    [cuirass_lpt, coattails_pt, orange_sash_pt] + tab_pts,
                                    clearance=0.0088, n=58, rows=7, role='belt')
        parts_la.extend([orange_sash_pt, steel_belt_pt])

        belt_lens_pos = _host_anchor(steel_belt_pt, chest_front(WAIST - 0.024, 0.042)) + FRONT * 0.006
        bl_pt = rosette(gid_la + '_belt_lens', belt_lens_pos, FRONT, np.array([1.0, 0.0, 0.0]),
                        0.028, cyan_lens_p, n=12, thick=0.012, rigid_joint='Hips')
        bl_pt.no_conform = True
        parts_la.append(bl_pt)

        slv_lp = P('lancer_orange', 0.04, [
            B('bottom', 0.0, 0.06, 'stripes', 'lancer_red', 'lancer_cream', 0.03),
        ], fabric='cloth.cotton')
        for side_nm, side_c in (('Left', L), ('Right', R)):
            parts_la.append(sleeve(f'{gid_la}_sleeve_{side_nm}', side_c, slv_lp, f0=0.0, f1=0.62, ease=0.016, flare=0.010, rows=10, n=22))
        e_la = assemble_garment(gid_la, 'Order Relic-Lancer Cuirass, Mantle & Jagged Coat-Tails', 'torso', 'historians', parts_la)
        e_la['type'] = 'pc'
        entries.append(e_la)

    # 0.8 `order_{sex}_pc_lancer_pack` (`back`): Dorsal RC-6 Relic-Lancer stasis capacitor pack
    gid_lp = f'order_{sex}_pc_lancer_pack'
    parts_lp = []
    lead_p = P('slate', 0.03, [
        B('top', 0.0, 0.025, 'solid', 'bronze'),
        B('bottom', 0.0, 0.025, 'solid', 'bronze'),
    ], [PN(0.15, 0.85, 'lorica_lames', 'iron', 'slate', 0.08)], fabric='cloth.lead.oiled')
    # (clearance 3.3 cm, was 4.6: the Lancer's cuirass stands 2.2 cm off the back, so the pad hung 1.3 cm or more clear
    # of it, the owner's review of 2026-12-14 "backpack disconnected")
    pad_lp, anc_lp = _order_dorsal_pad(gid_lp, lead_p, z_off=-0.02, pad_size=(0.24, 0.048, 0.26), clearance=0.033)
    parts_lp.append(pad_lp)
    chas_c = anc_lp + d_bk * 0.012
    parts_lp.append(blob(gid_lp + '_chassis', chas_c, (0.22, 0.065, 0.26), lead_p,
                         n=14, rows=6, out=d_bk, rigid_joint='Spine2'))
    manifold_p = P('bronze', 0.02, [
        B('top', 0.0, 0.015, 'solid', 'gold'),
        B('bottom', 0.0, 0.015, 'solid', 'slate'),
    ], [PN(0.0, 1.0, 'procrastinator_wheel', 'godteal', 'bronze', 0.06)], fabric='metal.bronze')
    for tag_m, dz_m in (('top', 0.105), ('bot', -0.105)):
        mc = chas_c + np.array([0.0, 0.022, dz_m])
        parts_lp.append(tube(f'{gid_lp}_manifold_{tag_m}',
                             [mc - np.array([0.105, 0.0, 0.0]), mc + np.array([0.105, 0.0, 0.0])],
                             0.020, manifold_p, n=12, rigid_joint='Spine2'))
    coil_p = P('bronze', 0.02, [
        B('top', 0.0, 0.028, 'solid', 'slate'),
        B('bottom', 0.0, 0.028, 'solid', 'slate'),
    ], [
        PN(0.0, 1.0, 'procrastinator_wheel', 'godteal', 'bronze', 0.07),
    ], fabric='metal.bronze')
    for sd, tag_c in ((-1.0, 'R'), (1.0, 'L')):
        cc = chas_c + np.array([sd * 0.086, 0.026, 0.0])
        parts_lp.append(tube(f'{gid_lp}_stasis_coil_{tag_c}',
                             [cc + np.array([0.0, 0.0, 0.135]), cc - np.array([0.0, 0.0, 0.135])],
                             0.034, coil_p, n=14, rigid_joint='Spine2'))
    core_c = chas_c + np.array([0.0, 0.030, 0.0])
    core_p = P('godteal', 0.02, [
        B('top', 0.0, 0.025, 'solid', 'bronze'),
        B('bottom', 0.0, 0.025, 'solid', 'bronze'),
    ], [PN(0.0, 1.0, 'stripes', 'cybercyan', 'godteal', 0.025)], fabric='glass.moonglass.leaded')
    parts_lp.append(tube(gid_lp + '_stasis_core',
                         [core_c + np.array([0.0, 0.0, 0.115]), core_c - np.array([0.0, 0.0, 0.115])],
                         0.030, core_p, n=14, rigid_joint='Spine2'))
    parts_lp.append(rosette(gid_lp + '_core_bezel', core_c + d_bk * 0.030, d_bk,
                            np.array([1.0, 0.0, 0.0]), 0.032, manifold_p,
                            n=14, thick=0.010, rigid_joint='Spine2'))
    _lock_rigid_pack(parts_lp)
    parts_lp.extend(_build_back_straps(gid_lp, P('slate', 0.03, fabric='cloth.lead.oiled')))
    e_lp = assemble_garment(
        gid_lp, 'Order Relic-Lancer Dorsal Stasis Capacitor Pack', 'back', 'historians', parts_lp
    )
    e_lp['type'] = 'pc'
    entries.append(e_lp)

    return entries


# ===========================================================================================================
# 1. ABBOT-CHRONICLER — `HM-01` Longsong Abbot-Chronicler & `HM-03` Qiblai Saffron Prismarch
# ===========================================================================================================
def _build_abbot_chronicler(sex, body_id):
    """HM-01 Longsong Abbot-Chronicler & HM-03 Qiblai Saffron Prismarch (`order_m/f_abbot_*`)."""
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    ANKLE = core.ANKLE
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown = _head_landmarks()
    d_bk = BACK_DIR
    entries = []

    # 1.1 `order_{sex}_abbot_mitre` (`head`): Tall crested golden Pandit-Mitre with Full Occipital Coverage
    gid_h = f'order_{sex}_abbot_mitre'
    parts_h = []
    mitre_p = P('osaffron', 0.03, [
        B('bottom', 0.0, 0.022, 'solid', 'omaroon'),
        B('top', 0.0, 0.028, 'solid', 'gold'),
    ], [
        PN(0.0, 1.0, 'saffron_kesa', 'gold', 'osaffron', 0.09),
    ], fabric='cloth.silk')
    dome_pt = _order_skullcap(gid_h + '_mitre_dome', mitre_p, f_brow=0.60, f_low=0.14, high=1.15, ease=0.019, rows=14, n=40)
    parts_h.append(dome_pt)

    band_p = P('omaroon', 0.03, [
        B('top', 0.0, 0.010, 'solid', 'gold'),
        B('bottom', 0.0, 0.010, 'solid', 'gold'),
    ], [
        PN(0.0, 1.0, 'saffron_kesa', 'gold', 'omaroon', 0.055),
    ], fabric='cloth.silk')
    parts_h.append(crown_band(gid_h + '_mitre_band', band_p, f0=0.60, f1=0.76,
                              ease=0.023, flare=0.008, rows=6, n=40))

    # Sweeping sagittal `gold`/`kesar` fringe crest rooted directly into `dome_pt`
    crest_p = P('gold', 0.04, [
        B('top', 0.0, 0.50, 'stripes', 'kesar', 'gold', 0.012),
        B('bottom', 0.0, 0.02, 'solid', 'omaroon'),
    ], fabric='cloth.silk')
    parts_h.append(crest(gid_h + '_pandit_crest', 0.088, crest_p, rows=6, cols=16, sweep=0.04,
                         a0=-0.82, a1=1.12, host_part=dome_pt))

    # Hourglass-in-Wheel brow reliquary `rosette`
    c_br = a + (b - a) * 0.65
    rel_pos = _host_anchor(dome_pt, c_br - bk * 0.12) - bk * 0.010
    parts_h.append(rosette(
        gid_h + '_brow_reliquary', rel_pos, -bk, left, 0.032,
        P('gold', 0.02, [B('top', 0.0, 0.50, 'procrastinator_wheel', 'godteal', 'gold', 0.04)],
          fabric='metal.gold'),
        n=16, thick=0.012, rigid_joint='Head'
    ))
    entries.append(assemble_garment(
        gid_h, 'Longsong Abbot-Chronicler Crested Pandit-Mitre', 'head', 'historians', parts_h,
        covers_hair=True, covers_face=False
    ))

    # 1.2 `order_{sex}_abbot_robe` (`torso`): Floor-length kesa & mandala vestment + 7-Seal chain + hip wheel
    gid_t = f'order_{sex}_abbot_robe'
    parts_t = []
    robe_p = P('omaroon', 0.03, [
        B('top', 0.0, 0.024, 'solid', 'gold'),
        B('bottom', 0.0, 0.030, 'solid', 'gold'),
        B('bottom', 0.030, 0.115, 'saffron_kesa', 'gold', 'osaffron', 0.09),
        B('bottom', 0.115, 0.135, 'solid', 'orderblue'),
    ], [
        PN(0.10, 0.36, 'saffron_kesa', 'gold', 'osaffron', 0.18),
        PN(0.64, 0.90, 'saffron_kesa', 'gold', 'osaffron', 0.18),
        PN(0.36, 0.39, 'solid', 'gold', 'omaroon', 1.0),
        PN(0.61, 0.64, 'solid', 'gold', 'omaroon', 1.0),
        PN(0.39, 0.61, 'longsong_mandala', 'gold', 'omaroon', 0.24),
    ], fabric='cloth.silk')
    robe_body = torso_tube(gid_t, TOP, ANKLE + 0.04, 0.016, robe_p,
                           n=50, rows=24, hang_from=WAIST - 0.02, flare=0.20,
                           group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    parts_t.append(robe_body)

    cloud_p = P('orderblue', 0.03, [
        B('bottom', 0.0, 0.024, 'solid', 'gold'),
        B('bottom', 0.024, 0.068, 'saffron_kesa', 'gold', 'osaffron', 0.05),
        B('top', 0.0, 0.018, 'solid', 'gold'),
    ], fabric='cloth.silk')
    parts_t.append(collar_disc(gid_t + '_cloud_collar', 0.084, cloud_p,
                               drop=0.072, rows=6, n=46, scallop=0.07, ease=0.019))

    sl_p = P('osaffron', 0.03, [
        B('bottom', 0.0, 0.032, 'solid', 'gold'),
        B('bottom', 0.032, 0.120, 'saffron_kesa', 'gold', 'omaroon', 0.08),
        B('top', 0.0, 0.050, 'solid', 'omaroon'),
    ], fabric='cloth.silk')
    parts_t.extend(sleeves(gid_t, 'wrist', 0.019, sl_p, ease_end=0.056, rows=10, wide=True))

    sash_p = P('orderblue', 0.03, [
        B('top', 0.0, 0.012, 'solid', 'gold'),
        B('bottom', 0.0, 0.012, 'solid', 'gold'),
    ], [PN(0.0, 1.0, 'longsong_glyph', 'gold', 'orderblue', 0.05)], fabric='cloth.silk')
    sash_pt = _proud_belt(gid_t + '_sash', WAIST - 0.036, WAIST + 0.038, sash_p,
                          [robe_body], clearance=0.0088, n=56, rows=7, role='band')
    parts_t.append(sash_pt)

    gold_p = P('gold', 0.02, [B('top', 0.0, 0.006, 'solid', 'kesar')], fabric='metal.gold')
    z_neck_ch = TOP - 0.018
    w_loop_ch = 0.096
    drop_ch = 0.145
    parts_t.extend(_build_chest_chain(f'{gid_t}_seal_chain', z_neck_ch, w_loop_ch, drop_ch,
                                      0.020, gold_p, n_links=35))
    seal_p = P('gold', 0.02, [
        B('top', 0.0, 0.45, 'procrastinator_wheel', 'godteal', 'gold', 0.035),
    ], fabric='metal.gold')
    for idx_m in range(7):
        u_m = 0.10 + 0.80 * (idx_m / 6.0)
        ang_m = (u_m - 0.5) * 0.94 * math.pi
        bx_m = math.sin(ang_m) * w_loop_ch
        bz_m = z_neck_ch - math.cos(ang_m) * drop_ch
        m_pos = chest_front(bz_m, 0.026, x=bx_m)
        r_m = 0.024 if idx_m == 3 else 0.019
        parts_t.append(rosette(f'{gid_t}_longsong_seal_{idx_m}', m_pos, FRONT,
                               np.array([1.0, 0.0, 0.0]), r_m, seal_p,
                               n=12, thick=0.008, rigid_joint='Spine2'))

    d_hip = np.array([-0.78, -0.62, 0.0])
    d_hip /= np.linalg.norm(d_hip)
    p_sash_att = _host_anchor(sash_pt, spine_at(WAIST + 0.004) + d_hip * 0.18)
    p_hip_whl = p_sash_att + d_hip * 0.016
    br_pt = tube(gid_t + '_wheel_bracket', [p_sash_att, p_hip_whl + d_hip * 0.006],
                 0.009, gold_p, n=8, rigid_joint='Hips')
    br_pt.no_conform = True
    parts_t.append(br_pt)
    wheel_p = P('bronze', 0.02, [
        B('top', 0.0, 0.014, 'solid', 'gold'),
        B('bottom', 0.0, 0.014, 'solid', 'gold'),
    ], [
        PN(0.0, 1.0, 'procrastinator_wheel', 'godteal', 'bronze', 0.06),
    ], fabric='metal.bronze')
    hw_pt = tube(gid_t + '_hip_wheel',
                 [p_hip_whl + np.array([0.0, 0.0, 0.044]), p_hip_whl - np.array([0.0, 0.0, 0.044])],
                 0.024, wheel_p, n=16, rigid_joint='Hips')
    hw_pt.no_conform = True
    parts_t.append(hw_pt)
    wf_pt = blob(gid_t + '_wheel_finial', p_hip_whl + np.array([0.0, 0.0, 0.052]),
                 (0.028, 0.028, 0.032), gold_p, n=10, rows=4,
                 out=np.array([0.0, 0.0, 1.0]), rigid_joint='Hips')
    wf_pt.no_conform = True
    parts_t.append(wf_pt)
    entries.append(assemble_garment(
        gid_t, 'Abbot-Chronicler Kesa Vestment & Seven-Seal Chain', 'torso', 'historians', parts_t
    ))

    # 1.3 `order_{sex}_abbot_stave` (`back`): Scapula-clear Sutra Box & Diagonal 6-Ringed Khakkhara Staff
    gid_b = f'order_{sex}_abbot_stave'
    parts_b = []
    sutra_p = P('omaroon', 0.03, [
        B('top', 0.0, 0.024, 'solid', 'gold'),
        B('bottom', 0.0, 0.024, 'solid', 'gold'),
    ], [
        PN(0.16, 0.84, 'longsong_thangka', 'gold', 'omaroon', 0.16),
    ], fabric='leather.polished')
    pad_b, anc_b = _order_dorsal_pad(gid_b, P('omaroon', 0.04, [B('top', 0.0, 0.02, 'solid', 'gold')], fabric=WOOL),
                                     z_off=-0.02, pad_size=(0.24, 0.048, 0.25), clearance=0.045)
    parts_b.append(pad_b)
    sutra_c = anc_b + d_bk * 0.012
    parts_b.append(blob(gid_b + '_sutra_box', sutra_c, (0.24, 0.085, 0.20), sutra_p,
                        n=16, rows=6, out=d_bk, rigid_joint='Spine2'))

    st_bot = sutra_c + np.array([0.135, 0.040, -0.23])
    st_top = sutra_c + np.array([-0.145, 0.042, 0.28])
    shaft_p = P('omaroon', 0.03, [
        B('top', 0.0, 0.06, 'solid', 'brass'),
        B('bottom', 0.0, 0.05, 'solid', 'brass'),
    ], [PN(0.0, 1.0, 'stripes', 'gold', 'omaroon', 0.08)], fabric='metal.gold')
    parts_b.append(tube(gid_b + '_khakkhara_shaft', [st_top, st_bot], 0.013, shaft_p,
                        n=10, rigid_joint='Spine2'))

    st_dir = (st_top - st_bot) / np.linalg.norm(st_top - st_bot)
    fin_c = st_top + st_dir * 0.058
    parts_b.append(blob(gid_b + '_quartz_core', fin_c, (0.036, 0.028, 0.046),
                        P('godteal', 0.02, [B('bottom', 0.0, 0.012, 'solid', 'gold')],
                          fabric='glass.moonglass.leaded'),
                        n=12, rows=5, out=d_bk, rigid_joint='Spine2'))
    loop_pts = [
        fin_c + np.array([math.cos(an) * 0.056, 0.0, math.sin(an) * 0.064])
        for an in np.linspace(0, 2 * math.pi, 15)
    ]
    parts_b.append(horn(gid_b + '_finial_loop', loop_pts, 0.0075, 0.0075,
                        P('brass', 0.02, fabric='metal.gold'), n=8, rows=15, rigid_joint='Spine2'))
    for idx_r, an_r in enumerate((-0.25, 0.0, 0.25, math.pi - 0.25, math.pi, math.pi + 0.25)):
        r_pos = fin_c + np.array([math.cos(an_r) * 0.058, 0.0, math.sin(an_r) * 0.058 - 0.014])
        parts_b.append(blob(f'{gid_b}_jingle_ring_{idx_r}', r_pos, (0.024, 0.009, 0.028),
                            gold_p, n=10, rows=4, out=d_bk, rigid_joint='Spine2'))
    _lock_rigid_pack(parts_b)
    parts_b.extend(_build_back_straps(gid_b, P('omaroon', 0.04, [B('top', 0.0, 0.008, 'solid', 'gold')], fabric=WOOL)))
    entries.append(assemble_garment(
        gid_b, 'Abbot-Chronicler Six-Ringed Khakkhara Crozier & Sutra Box', 'back', 'historians', parts_b
    ))

    # 1.4 `order_{sex}_abbot_boots` (`feet`): Ceremonial upturned monastic boots
    gid_f = f'order_{sex}_abbot_boots'
    sole_f = P('gold', 0.03, [B('top', 0.0, 0.012, 'solid', 'orderblue')], fabric='metal.gold')
    upper_f = P('omaroon', 0.04, [
        B('top', 0.0, 0.042, 'saffron_kesa', 'gold', 'osaffron', 0.035),
        B('bottom', 0.0, 0.032, 'solid', 'orderblue'),
    ], [
        PN(0.38, 0.62, 'longsong_mandala', 'gold', 'orderblue', 0.09),
    ], fabric='leather.polished')
    entries.append(assemble_garment(
        gid_f, 'Abbot-Chronicler Ceremonial Upturned Monastic Boots', 'feet', 'historians',
        boots(gid_f, sole_f, upper_f, top=0.52, ease_top=0.032)
    ))

    return entries


# ===========================================================================================================
# 2. PRINTER-ARTISAN — `HM-01` Sprin-Zam Movable-Type Printer, Paper Miller & Lens-Grinder
# ===========================================================================================================
def _build_printer_artisan(sex, body_id):
    """HM-01 Sprin-Zam Movable-Type Printer, Chalice-Paper Miller & Lens-Grinder (`order_m/f_printer_*`)."""
    set_body(body_id)
    TOP = core.TOP
    SHOULDER = core.SHOULDER
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    KNEE = core.KNEE
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown = _head_landmarks()
    d_bk = BACK_DIR
    entries = []

    # 2.1 `order_{sex}_printer_cap` (`head`, `covers_hair=True`, full occipital/nape skull coverage)
    gid_h = f'order_{sex}_printer_cap'
    parts_h = []
    cap_p = P('cream', 0.04, [
        B('bottom', 0.0, 0.028, 'longsong_glyph', 'orderblue', 'cream', 0.055),
        B('top', 0.0, 0.014, 'solid', 'orderblue'),
    ], [
        PN(0.22, 0.28, 'solid', 'ivory', 'cream', 1.0),
        PN(0.72, 0.78, 'solid', 'ivory', 'cream', 1.0),
    ], fabric=COTTON)
    boxcap_pt = _order_mitre_cap(
        gid_h + '_boxcap', cap_p, extra_h=0.092,
        profile_fn=lambda s: (1.0 + 0.042 * s),
        f_brow=0.60, f_low=0.14, ease=0.018, rows=14, n=40
    )
    parts_h.append(boxcap_pt)

    # Nose-seated brass spectacles + swing-down quartz magnification loupe & temple arms to the ears
    brass_p = P('brass', 0.02, fabric='metal.bronze')
    loupe_lens_p = P('godteal', 0.02, [B('top', 0.0, 0.010, 'solid', 'brass'),
                                       B('bottom', 0.0, 0.010, 'solid', 'brass')],
                     fabric='glass.moonglass.leaded')
    c_ey = a + (b - a) * f_eyes
    c_nb = a + (b - a) * (f_eyes - 0.008)
    h_nb = first_hit(c_nb, -bk) or 0.110
    c_bar = a + (b - a) * 0.61
    lens_inners = {}
    for sd, tag_l, rad_x in ((-1.0, 'R', 0.033), (1.0, 'L', 0.031)):
        p_sock = c_ey + left * (sd * 0.031)
        h_sock = first_hit(p_sock, -bk) or (h_nb - 0.016)
        d_lens = max(h_sock + 0.009, h_nb - 0.004)
        lens_pos = p_sock - bk * d_lens
        lens_inners[tag_l] = lens_pos - left * (sd * 0.014)
        parts_h.append(rosette(f'{gid_h}_spec_rim_{tag_l}', lens_pos, -bk, left, rad_x * 0.52,
                               brass_p, n=14, thick=0.005, rigid_joint='Head'))
        parts_h.append(blob(f'{gid_h}_loupe_lens_{tag_l}', lens_pos - bk * 0.001, (rad_x, 0.009, rad_x),
                            loupe_lens_p, n=14, rows=5, out=-bk, rigid_joint='Head'))
        if tag_l == 'R':
            parts_h.append(tube(f'{gid_h}_loupe_barrel', [lens_pos + bk * 0.002, lens_pos - bk * 0.014],
                                0.014, brass_p, n=12, rigid_joint='Head'))
            parts_h.append(rosette(f'{gid_h}_loupe_front', lens_pos - bk * 0.015, -bk, left, 0.014,
                                   loupe_lens_p, n=12, thick=0.004, rigid_joint='Head'))
            piv_cap = _host_anchor(boxcap_pt, c_bar + left * (sd * 0.032) - bk * 0.12)
            parts_h.append(tube(f'{gid_h}_loupe_arm_{tag_l}', [piv_cap, lens_pos + up * 0.015 - bk * 0.004],
                                0.0035, brass_p, n=8, rigid_joint='Head'))
        p_outer = lens_pos + left * (sd * 0.017)
        c_ear_p = a + (b - a) * (f_eyes - 0.02)
        h_tmp = first_hit(c_ear_p - bk * 0.02, left * sd) or 0.078
        p_mid_t = 0.5 * (p_outer + (c_ear_p + left * (sd * (h_tmp + 0.003)) - bk * 0.024)) + left * (sd * 0.004)
        p_ear = c_ear_p + left * (sd * (h_tmp + 0.002)) + bk * 0.006
        parts_h.append(horn(f'{gid_h}_temple_{tag_l}', [p_outer, p_mid_t, p_ear],
                            0.0030, 0.0026, brass_p, n=6, rows=5, rigid_joint='Head'))
    br_saddle = c_nb + up * 0.004 - bk * (h_nb + 0.0015)
    parts_h.append(horn(gid_h + '_nose_bridge', [lens_inners['R'], br_saddle, lens_inners['L']],
                        0.0034, 0.0034, brass_p, n=6, rows=5, rigid_joint='Head'))
    entries.append(assemble_garment(
        gid_h, "Sprin-Zam Printer's Paper Box-Cap & Optical Loupe", 'head', 'historians', parts_h,
        covers_hair=True, covers_face=False
    ))

    # 2.2 `order_{sex}_printer_apron` (`torso`): Saffron shirt, proud indigo apron, proud bandolier & belt
    gid_t = f'order_{sex}_printer_apron'
    parts_t = []
    shirt_p = P('osaffron', 0.04, [
        B('top', 0.0, 0.018, 'solid', 'omaroon'),
        B('bottom', 0.0, 0.022, 'solid', 'omaroon'),
    ], [
        PN(0.47, 0.53, 'solid', 'omaroon', 'osaffron', 1.0, down=0.28),
    ], fabric=COTTON)
    shirt_body = torso_tube(gid_t + '_shirt', TOP, CROTCH + 0.03, 0.015, shirt_p,
                            n=48, rows=16, hang_from=WAIST - 0.02, flare=0.05,
                            group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    sl_p = P('osaffron', 0.04, [
        B('bottom', 0.0, 0.032, 'solid', 'cream'),
        B('bottom', 0.032, 0.048, 'solid', 'indigo'),
    ], fabric=COTTON)
    slv_pts = sleeves(gid_t, 'elbow', 0.017, sl_p, ease_end=0.025, rows=6)
    parts_t.extend([shirt_body] + slv_pts)

    apron_p = P('indigo', 0.05, [
        B('top', 0.0, 0.045, 'solid', 'leather'),
        B('bottom', 0.0, 0.090, 'longsong_glyph', 'cream', 'soot', 0.08),
        B('bottom', 0.090, 0.105, 'solid', 'leather'),
    ], [
        PN(0.485, 0.515, 'solid', 'soot', 'indigo', 1.0),
        PN(0.12, 0.24, 'solid', 'soot', 'indigo', 0.22),
    ], fabric='cloth.canvas.oiled')
    apron_pts = tabard(gid_t + '_apron', KNEE + 0.04, CHEST + 0.01, apron_p,
                       width=0.26, ease=0.026, front=True, back=False)
    for apt in apron_pts:
        _proud_open_panel(apt, [shirt_body], clearance=0.0088, z_min_conform=CROTCH - 0.01)
        parts_t.append(apt)

    # Proud 64-col diagonal bandolier + proud 56-col waist belt
    band_p = P('leather', 0.05, [B('top', 0.0, 0.008, 'solid', 'bronze')], fabric='leather.polished')
    bandolier_pt = _proud_crossed_sash(gid_t + '_bandolier', band_p, [shirt_body] + apron_pts + slv_pts,
                                       z_low=WAIST + 0.008, z_high=SHOULDER - 0.010,
                                       width=0.042, high=math.pi * 0.43, clearance=0.0090, rows=7, n=64)
    belt_pt = _proud_belt(gid_t + '_belt', WAIST - 0.036, WAIST + 0.032, band_p,
                          [shirt_body, bandolier_pt] + apron_pts, clearance=0.0088, n=56, rows=7, role='belt')
    parts_t.extend([bandolier_pt, belt_pt])

    stick_p = P('bronze', 0.02, [
        B('top', 0.0, 0.014, 'solid', 'soot'),
        B('bottom', 0.0, 0.014, 'solid', 'soot'),
    ], [PN(0.30, 0.70, 'longsong_glyph', 'silver', 'soot', 0.04)], fabric='metal.bronze')
    for idx_s, (z_off, x_off) in enumerate(((0.035, 0.048), (0.00, 0.010), (-0.035, -0.028))):
        st_pos = _host_anchor(bandolier_pt, chest_front(CHEST + z_off, 0.032, x=x_off)) + FRONT * 0.008
        st_pt = tube(
            f'{gid_t}_composing_stick_{idx_s}',
            [st_pos + np.array([0.012, 0.0, 0.042]), st_pos - np.array([0.012, 0.0, 0.042])],
            0.010, stick_p, n=10, rigid_joint='Spine2'
        )
        st_pt.no_conform = True
        parts_t.append(st_pt)

    dab_ball_p = P('soot', 0.05, [B('top', 0.0, 0.018, 'solid', 'leather')], fabric='leather.buckskin')
    dab_hdl_p = P('leather', 0.04, [B('top', 0.0, 0.010, 'solid', 'bronze')], fabric='leather.polished')
    c_w = spine_at(WAIST - 0.020)
    for tag_d, d_vec in (('L', np.array([0.74, -0.67, 0.0])), ('R', np.array([-0.74, -0.67, 0.0]))):
        d_u = d_vec / np.linalg.norm(d_vec)
        p_ball = _host_anchor(belt_pt, c_w + d_u * 0.18) + d_u * 0.014
        db_pt = blob(f'{gid_t}_ink_dabber_{tag_d}', p_ball - np.array([0.0, 0.0, 0.018]),
                     (0.054, 0.042, 0.054), dab_ball_p, n=12, rows=5, out=d_u, rigid_joint='Hips')
        dh_pt = tube(f'{gid_t}_dabber_hdl_{tag_d}',
                     [p_ball + np.array([0.0, 0.0, 0.030]), p_ball - np.array([0.0, 0.0, 0.005])],
                     0.009, dab_hdl_p, n=8, rigid_joint='Hips')
        db_pt.no_conform = True
        dh_pt.no_conform = True
        parts_t.extend([db_pt, dh_pt])
    entries.append(assemble_garment(
        gid_t, "Sprin-Zam Printer's Ink-Apron, Composing-Sticks & Dabbers", 'torso', 'historians', parts_t
    ))

    # 2.3 `order_{sex}_printer_cuffs` (`gloves`): Waxed-cloth forearm cuffs & fingerless palm wraps
    gid_g = f'order_{sex}_printer_cuffs'
    cuff_g_p = P('indigo', 0.04, [
        B('top', 0.0, 0.018, 'solid', 'leather'),
        B('bottom', 0.0, 0.024, 'longsong_glyph', 'cream', 'soot', 0.035),
    ], fabric='cloth.canvas.oiled')
    palm_g_p = P('soot', 0.05, [B('bottom', 0.0, 0.010, 'solid', 'leather')], fabric='leather.buckskin')
    e_g = assemble_garment(
        gid_g, "Sprin-Zam Printer's Waxed Ink-Guard Cuffs", 'gloves', 'historians',
        _build_cuff_palm_gloves(gid_g, cuff_g_p, palm_g_p)
    )
    e_g.pop('hide_parts', None)
    entries.append(e_g)

    # 2.4 `order_{sex}_printer_chase` (`back`): Scapula-clear locked iron/yakbrown type-chase frame & paper ream
    gid_b = f'order_{sex}_printer_chase'
    parts_b = []
    chase_p = P('iron', 0.03, [
        B('top', 0.0, 0.028, 'solid', 'yakbrown'),
        B('bottom', 0.0, 0.028, 'solid', 'yakbrown'),
    ], [
        PN(0.0, 0.12, 'solid', 'yakbrown', 'iron', 1.0),
        PN(0.88, 1.0, 'solid', 'yakbrown', 'iron', 1.0),
        PN(0.14, 0.86, 'longsong_glyph', 'silver', 'soot', 0.065),
    ], fabric='metal.iron')
    pad_b, anc_b = _order_dorsal_pad(gid_b, P('yakbrown', 0.05, fabric='leather.polished'),
                                     z_off=-0.02, pad_size=(0.24, 0.046, 0.27), clearance=0.045)
    parts_b.append(pad_b)
    chase_c = anc_b + d_bk * 0.012
    parts_b.append(blob(gid_b + '_type_chase', chase_c, (0.25, 0.068, 0.29), chase_p,
                        n=16, rows=7, out=d_bk, rigid_joint='Spine2'))
    for tag_r, dz_r in (('top', 0.130), ('bot', -0.130)):
        rc = chase_c + np.array([0.0, 0.022, dz_r])
        parts_b.append(tube(f'{gid_b}_chase_bar_{tag_r}',
                            [rc - np.array([0.125, 0.0, 0.0]), rc + np.array([0.125, 0.0, 0.0])],
                            0.012, P('iron', 0.03, fabric='metal.iron'), n=8, rigid_joint='Spine2'))
    ream_c = chase_c + np.array([0.0, 0.038, -0.030])
    ream_p = P('cream', 0.03, [
        B('top', 0.0, 0.016, 'solid', 'omaroon'),
        B('bottom', 0.0, 0.016, 'solid', 'omaroon'),
    ], [
        PN(0.24, 0.30, 'solid', 'omaroon', 'cream', 1.0),
        PN(0.70, 0.76, 'solid', 'omaroon', 'cream', 1.0),
        PN(0.32, 0.68, 'longsong_glyph', 'soot', 'cream', 0.07),
    ], fabric=COTTON)
    parts_b.append(blob(gid_b + '_paper_ream', ream_c, (0.20, 0.055, 0.18), ream_p,
                        n=14, rows=6, out=d_bk, rigid_joint='Spine2'))
    _lock_rigid_pack(parts_b)
    parts_b.extend(_build_back_straps(gid_b, P('leather', 0.04, fabric='leather.polished')))
    entries.append(assemble_garment(
        gid_b, 'Movable-Type Printing Chase Frame & Chalice-Paper Ream', 'back', 'historians', parts_b
    ))

    return entries


# ===========================================================================================================
# 3. OIDONG COURIER — `HM-01a` Oidong 9-Stage Relay Courier & `HM-06` Singing Gjar Watcher
# ===========================================================================================================
def _build_oidong_courier(sex, body_id):
    """HM-01a Oidong 9-Stage Relay Courier & HM-06 Singing Gjar Crystal Watcher (`order_m/f_courier_*`)."""
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown = _head_landmarks()
    d_bk = BACK_DIR
    entries = []

    # 3.1 `order_{sex}_courier_cap` (`head`, `covers_hair=True`, `covers_face=False`)
    gid_h = f'order_{sex}_courier_cap'
    parts_h = []
    cap_p = P('orderblue', 0.04, [
        B('bottom', 0.0, 0.025, 'solid', 'osaffron'),
        B('bottom', 0.025, 0.050, 'diamonds', 'osaffron', 'omaroon', 0.04),
        B('top', 0.0, 0.020, 'solid', 'omaroon'),
    ], fabric=WOOL)
    parts_h.append(head_rings(gid_h + '_cap', 0.54, 1.04, 0.018, cap_p, n=36, rows=9, apex=True))

    flap_p = P('orderblue', 0.04, [
        B('bottom', 0.0, 0.018, 'solid', 'osaffron'),
        B('top', 0.0, 0.014, 'solid', 'omaroon'),
    ], fabric=WOOL)
    fs_ef = np.linspace(max(0.08, f_nose - 0.16), 0.64, 8)
    angs_ef = np.linspace(-0.64 * math.pi, 0.64 * math.pi, 28)
    Ef_grid = []
    for k_e, f_v in enumerate(fs_ef):
        u_top = k_e / 7.0
        f_ray = max(f_v, 0.36)
        c_ray = a + (b - a) * f_ray
        c_cur = a + (b - a) * f_v
        ef_ease = 0.0155 + 0.0095 * ((1.0 - u_top) ** 1.15)
        Ef_grid.append([
            pt + (c_cur - c_ray)
            for pt in ring_points(c_ray, bk, left, angs_ef, ef_ease,
                                  rmin=0.05, rmax=0.18)
        ])
    parts_h.append(Part(gid_h + '_earflaps', np.array(Ef_grid), False, ['body'] * len(fs_ef),
                        flap_p, rigid_joint='Head'))

    c_fk = a + (b - a) * (f_brow + 0.24)
    c_fk = np.array([0.0, float(c_fk[1]), float(c_fk[2])], dtype=np.float64)
    d_fk = -bk.copy()
    d_fk[0] = 0.0
    d_fk /= np.linalg.norm(d_fk)
    h_fk = first_hit(c_fk, d_fk) or 0.100
    fk_base = c_fk + d_fk * (h_fk + 0.020)
    brass_p = P('brass', 0.02, fabric='metal.gold')
    quartz_p = P('godteal', 0.02, [B('bottom', 0.0, 0.008, 'solid', 'brass')],
                 fabric='glass.moonglass.leaded')
    parts_h.append(tube(gid_h + '_fork_stem', [fk_base - up * 0.008, fk_base + up * 0.004], 0.005, brass_p,
                        n=8, rigid_joint='Head'))
    parts_h.append(blob(gid_h + '_fork_yoke', fk_base + up * 0.006, (0.022, 0.010, 0.010),
                        brass_p, n=10, rows=4, out=d_fk, rigid_joint='Head'))
    for sd_p, tag_p in ((-1.0, 'R'), (1.0, 'L')):
        p_off = fk_base + left * (sd_p * 0.007) + up * 0.008
        parts_h.append(tube(f'{gid_h}_fork_prong_{tag_p}', [p_off, p_off + up * 0.032],
                            0.004, quartz_p, n=8, rigid_joint='Head'))
    entries.append(assemble_garment(
        gid_h, 'Oidong Relay Courier Wind-Cap & Resonance Fork', 'head', 'historians', parts_h,
        covers_hair=True, covers_face=False
    ))

    # 3.2 `order_{sex}_courier_jacket` (`torso`): Hip-length quilted relay jacket, stage-bell & crystal cylinder
    gid_t = f'order_{sex}_courier_jacket'
    parts_t = []
    jkt_p = P('orderblue', 0.04, [
        B('top', 0.0, 0.020, 'solid', 'omaroon'),
        B('bottom', 0.0, 0.024, 'solid', 'omaroon'),
        B('bottom', 0.024, 0.075, 'diamonds', 'osaffron', 'omaroon', 0.05),
    ], [
        PN(0.0, 1.0, 'diamond_quilt', 'indigo', 'orderblue', 0.12),
        PN(0.36, 0.46, 'steps', 'osaffron', 'omaroon', 0.07, down=0.34),
        PN(0.54, 0.64, 'steps', 'osaffron', 'omaroon', 0.07, down=0.34),
        PN(0.46, 0.54, 'solid', 'omaroon', 'orderblue', 1.0),
    ], fabric='cloth.quilted.diamond')
    jkt_body = torso_tube(gid_t, TOP, CROTCH + 0.02, 0.016, jkt_p,
                          n=46, rows=16, hang_from=WAIST - 0.02, flare=0.04,
                          group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    parts_t.append(jkt_body)
    parts_t.append(stand_collar(
        gid_t, P('omaroon', 0.04, [B('top', 0.0, 0.010, 'solid', 'osaffron')], fabric=WOOL),
        high=0.034
    ))
    sl_j = P('orderblue', 0.04, [
        B('bottom', 0.0, 0.028, 'solid', 'omaroon'),
        B('bottom', 0.028, 0.068, 'stripes', 'osaffron', 'orderblue', 0.018),
    ], [PN(0.0, 1.0, 'diamond_quilt', 'indigo', 'orderblue', 0.10)], fabric='cloth.quilted.diamond')
    parts_t.extend(sleeves(gid_t, 'wrist', 0.016, sl_j, ease_end=0.020, rows=9))

    bell_c = chest_front(CHEST + 0.005, 0.024, x=0.0)
    parts_t.append(blob(gid_t + '_stage_bell', bell_c, (0.038, 0.026, 0.044),
                        P('brass', 0.02, [B('bottom', 0.0, 0.010, 'solid', 'omaroon')], fabric='metal.gold'),
                        n=12, rows=5, out=FRONT, rigid_joint='Spine2'))
    parts_t.append(blob(gid_t + '_bell_knot', chest_front(CHEST + 0.032, 0.022, x=0.0),
                        (0.022, 0.014, 0.020), P('osaffron', 0.04, fabric=COTTON),
                        n=8, rows=4, out=FRONT, rigid_joint='Spine2'))

    sash_j = P('osaffron', 0.04, [
        B('top', 0.0, 0.010, 'solid', 'omaroon'),
        B('bottom', 0.0, 0.010, 'solid', 'omaroon'),
    ], fabric=WOOL)
    sash_pt = _proud_belt(gid_t + '_sash', WAIST - 0.034, WAIST + 0.036, sash_j,
                          [jkt_body], clearance=0.0088, n=56, rows=7, role='band')
    parts_t.append(sash_pt)

    d_cyl = np.array([-0.80, -0.60, 0.0])
    d_cyl /= np.linalg.norm(d_cyl)
    p_sash_c = _host_anchor(sash_pt, spine_at(WAIST - 0.005) + d_cyl * 0.18)
    p_cyl = p_sash_c + d_cyl * 0.014
    cb_pt = tube(gid_t + '_crystal_bracket', [p_sash_c, p_cyl + d_cyl * 0.005],
                 0.008, brass_p, n=8, rigid_joint='Hips')
    cyl_p = P('godteal', 0.02, [
        B('top', 0.0, 0.018, 'solid', 'brass'),
        B('bottom', 0.0, 0.018, 'solid', 'brass'),
    ], [PN(0.0, 1.0, 'longsong_glyph', 'brass', 'godteal', 0.05)], fabric='glass.moonglass.leaded')
    gc_pt = tube(gid_t + '_gjar_cylinder',
                 [p_cyl + np.array([0.0, 0.0, 0.048]), p_cyl - np.array([0.0, 0.0, 0.048])],
                 0.020, cyl_p, n=14, rigid_joint='Hips')
    cb_pt.no_conform = True
    gc_pt.no_conform = True
    parts_t.extend([cb_pt, gc_pt])
    entries.append(assemble_garment(
        gid_t, 'Oidong 9-Stage Quilted Relay Jacket & Crystal Cylinder', 'torso', 'historians', parts_t
    ))

    # 3.3 `order_{sex}_courier_tubes` (`back`): Scapula-clear triple wax-sealed lacquer dispatch-tube quiver
    gid_b = f'order_{sex}_courier_tubes'
    parts_b = []
    pad_p = P('saddle', 0.04, [B('top', 0.0, 0.020, 'solid', 'brass')], fabric='leather.polished')
    pad_b, anc_b = _order_dorsal_pad(gid_b, pad_p, z_off=-0.02, pad_size=(0.23, 0.048, 0.25), clearance=0.045)
    parts_b.append(pad_b)

    lac_p = P('omaroon', 0.02, [
        B('top', 0.0, 0.028, 'solid', 'gold'),
        B('bottom', 0.0, 0.028, 'solid', 'gold'),
    ], [
        PN(0.0, 1.0, 'longsong_glyph', 'gold', 'omaroon', 0.07),
    ], fabric='leather.polished')
    tilt_v = np.array([-0.32, 0.0, 0.947])
    perp_v = np.array([0.947, 0.0, 0.32])
    q_ctr = anc_b + d_bk * 0.024
    for idx_q, off_q in enumerate((-0.054, 0.0, 0.054)):
        tc = q_ctr + perp_v * off_q
        t_top = tc + tilt_v * 0.170
        t_bot = tc - tilt_v * 0.170
        parts_b.append(tube(f'{gid_b}_dispatch_tube_{idx_q}', [t_top, t_bot], 0.026, lac_p,
                            n=12, rigid_joint='Spine2'))
        parts_b.append(rosette(f'{gid_b}_seal_{idx_q}', t_top - tilt_v * 0.035 + d_bk * 0.025,
                               d_bk, perp_v, 0.016,
                               P('holyred', 0.02, fabric='leather.polished'),
                               n=10, thick=0.006, rigid_joint='Spine2'))
    for tag_bd, s_bd in (('hi', 0.075), ('lo', -0.075)):
        bc = q_ctr + tilt_v * s_bd
        parts_b.append(blob(f'{gid_b}_strap_band_{tag_bd}', bc, (0.180, 0.058, 0.032),
                            P('leather', 0.04, [B('top', 0.0, 0.008, 'solid', 'brass')], fabric='leather.polished'),
                            n=12, rows=4, out=d_bk, rigid_joint='Spine2'))
    _lock_rigid_pack(parts_b)
    parts_b.extend(_build_back_straps(gid_b, P('leather', 0.04, fabric='leather.polished')))
    entries.append(assemble_garment(
        gid_b, 'Oidong Relay Triple Lacquer Dispatch-Tube Quiver', 'back', 'historians', parts_b
    ))

    return entries


# ===========================================================================================================
# 4. RC-6 INQUISITOR — `HM-10` Keepwell `RC-6` Apex-Hazard Seizure & Containment Specialist
# ===========================================================================================================
def _build_rc6_inquisitor(sex, body_id):
    """HM-10 Keepwell RC-6 Apex-Hazard Seizure & Unmaking Room Containment Specialist (`order_m/f_rc6_*`)."""
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    KNEE = core.KNEE
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown = _head_landmarks()
    d_bk = BACK_DIR
    entries = []

    # 4.1 `order_{sex}_rc6_helm` (`head`, `covers_hair=True`, `covers_face=True`)
    gid_h = f'order_{sex}_rc6_helm'
    parts_h = []
    cran_p = P('slate', 0.03, [
        B('bottom', 0.0, 0.030, 'solid', 'bronze'),
        B('top', 0.0, 0.025, 'solid', 'bronze'),
    ], [PN(0.0, 1.0, 'lorica_lames', 'bronze', 'slate', 0.08)], fabric='cloth.lead.oiled')
    parts_h.append(sculpted_cranium(gid_h + '_cranium', cran_p, f_top=1.02, f_bot=-0.04,
                                    ease=0.015, rows=12, n=36))

    dome_p = P('slate', 0.03, [
        B('bottom', 0.0, 0.028, 'solid', 'bronze'),
        B('top', 0.0, 0.030, 'solid', 'bronze'),
    ], [
        PN(0.0, 1.0, 'procrastinator_wheel', 'bronze', 'slate', 0.10),
    ], fabric='metal.bronze')
    dome_pt = head_rings(gid_h + '_dome', 0.50, 1.04, 0.020, dome_p, n=36, rows=8, apex=True)
    dome_pt.rigid_joint = 'Head'
    parts_h.append(dome_pt)

    mask_p = P('slate', 0.03, [
        B('top', 0.0, 0.022, 'solid', 'bronze'),
        B('bottom', 0.0, 0.024, 'solid', 'bronze'),
    ], [
        PN(0.0, 1.0, 'keeper_visor', 'godteal', 'slate', 1.0),
    ], fabric='cloth.lead.oiled')
    parts_h.append(sculpted_faceplate(gid_h + '_mask', mask_p, f_top=0.78, f_bot=-0.05,
                                      ease=0.016, span=0.47, rows=16, cols=25))

    c_vis = a + (b - a) * f_eyes
    vis_pts = []
    for an_v in np.linspace(-0.32 * math.pi, 0.32 * math.pi, 11):
        d_v = -bk * math.cos(an_v) + left * math.sin(an_v)
        d_v /= np.linalg.norm(d_v)
        h_v = first_hit(c_vis, d_v) or 0.105
        vis_pts.append(c_vis + d_v * (h_v + 0.022))
    parts_h.append(horn(gid_h + '_stasis_visor', vis_pts, 0.011, 0.011,
                        P('godteal', 0.01, [B('top', 0.0, 0.004, 'solid', 'bronze'),
                                            B('bottom', 0.0, 0.004, 'solid', 'bronze')],
                          fabric='glass.moonglass.leaded'),
                        n=8, rows=11, rigid_joint='Head'))

    parts_h.append(crest(
        gid_h + '_tibetan_crest', 0.072,
        P('bronze', 0.02, [B('top', 0.0, 0.40, 'stripes', 'godteal', 'bronze', 0.016)], fabric='metal.bronze'),
        rows=6, cols=15, sweep=0.035, a0=-0.78, a1=1.08, host_part=dome_pt
    ))
    entries.append(assemble_garment(
        gid_h, 'Keepwell RC-6 Null-Field Containment Helmet', 'head', 'historians', parts_h,
        covers_hair=True, covers_face=True
    ))

    # 4.2 `order_{sex}_rc6_cuirass` (`torso`): Waist-Separated Lead Grounding Cuirass + Skirt + Proud Belt (`0 px` bleed!)
    gid_t = f'order_{sex}_rc6_cuirass'
    parts_t = []
    skirt_p = P('omaroon', 0.04, [
        B('bottom', 0.0, 0.032, 'solid', 'bronze'),
        B('bottom', 0.032, 0.088, 'lorica_lames', 'slate', 'omaroon', 0.06),
    ], [
        PN(0.0, 1.0, 'diamond_quilt', 'slate', 'omaroon', 0.12),
    ], fabric='cloth.quilted.diamond')
    skirt_pt = torso_tube(gid_t + '_skirt', WAIST + 0.010, KNEE - 0.10, 0.023, skirt_p,
                          n=48, rows=13, hang_from=WAIST - 0.025, flare=0.14,
                          group_below=CROTCH + 0.02, hull_from=WAIST)
    parts_t.append(skirt_pt)

    cuirass_p = P('slate', 0.03, [
        B('top', 0.0, 0.026, 'solid', 'bronze'),
        B('bottom', 0.0, 0.045, 'dentils', 'bronze', 'slate', 0.04),
    ], [
        PN(0.0, 1.0, 'lorica_lames', 'iron', 'slate', 0.09),
        PN(0.36, 0.64, 'procrastinator_wheel', 'bronze', 'slate', 0.18),
    ], fabric='cloth.lead.oiled')
    cuirass_pt = torso_tube(gid_t + '_cuirass', TOP + 0.005, WAIST - 0.030, 0.026, cuirass_p,
                            n=48, rows=14, hull_from=CHEST + 0.02)
    parts_t.append(cuirass_pt)

    gorget_p = P('bronze', 0.02, [
        B('bottom', 0.0, 0.020, 'solid', 'slate'),
        B('top', 0.0, 0.016, 'solid', 'omaroon'),
    ], [PN(0.0, 1.0, 'procrastinator_wheel', 'godteal', 'bronze', 0.08)], fabric='metal.bronze')
    parts_t.append(collar_disc(gid_t + '_gorget', 0.072, gorget_p,
                               drop=0.058, rows=6, n=42, scallop=0.04, ease=0.022))
    parts_t.append(pauldron(gid_t + '_pauldron_L', L, gorget_p, reach=0.35, ease=0.026, flare_end=0.98))
    parts_t.append(pauldron(gid_t + '_pauldron_R', R, gorget_p, reach=0.35, ease=0.026, flare_end=0.98))

    sl_rc = P('slate', 0.03, [
        B('bottom', 0.0, 0.032, 'solid', 'bronze'),
        B('top', 0.0, 0.025, 'solid', 'omaroon'),
    ], [PN(0.0, 1.0, 'diamond_quilt', 'omaroon', 'slate', 0.10)], fabric='cloth.lead.oiled')
    parts_t.extend(sleeves(gid_t, 'wrist', 0.018, sl_rc, ease_end=0.024, rows=9))

    whl_outer_p = P('bronze', 0.02, [
        B('top', 0.0, 0.50, 'procrastinator_wheel', 'godteal', 'bronze', 0.045),
    ], fabric='metal.bronze')
    whl_inner_p = P('godteal', 0.02, [
        B('top', 0.0, 0.50, 'procrastinator_wheel', 'bronze', 'slate', 0.040),
    ], fabric='glass.moonglass.leaded')
    for idx_w, (wx, wp_main) in enumerate(((-0.036, whl_outer_p), (0.036, whl_inner_p))):
        w_pos = chest_front(CHEST + 0.006, 0.030, x=wx)
        parts_t.append(rosette(f'{gid_t}_stasis_wheel_{idx_w}', w_pos, FRONT,
                               np.array([1.0, 0.0, 0.0]), 0.038, wp_main,
                               n=16, thick=0.012, rigid_joint='Spine2'))

    lead_chain_p = P('slate', 0.02, [B('top', 0.0, 0.005, 'solid', 'iron')], fabric='metal.iron')
    parts_t.extend(_build_chest_chain(f'{gid_t}_ground_chain', TOP - 0.018, 0.098, 0.165,
                                      0.026, lead_chain_p, n_links=33))

    belt_rc = P('slate', 0.03, [
        B('top', 0.0, 0.012, 'solid', 'bronze'),
        B('bottom', 0.0, 0.012, 'solid', 'bronze'),
    ], [PN(0.44, 0.56, 'procrastinator_wheel', 'godteal', 'bronze', 0.06)], fabric='metal.iron')
    parts_t.append(_proud_belt(gid_t + '_belt', WAIST - 0.048, WAIST + 0.026, belt_rc,
                               [skirt_pt, cuirass_pt], clearance=0.0088, n=52, rows=7, role='belt'))
    entries.append(assemble_garment(
        gid_t, 'Keepwell RC-6 Lead Grounding Cuirass & Dual Stasis Wheels', 'torso', 'historians', parts_t
    ))

    # 4.3 `order_{sex}_rc6_gauntlets` (`gloves`)
    gid_g = f'order_{sex}_rc6_gauntlets'
    cuff_rc_p = P('slate', 0.03, [
        B('top', 0.0, 0.020, 'solid', 'bronze'),
        B('bottom', 0.0, 0.022, 'procrastinator_wheel', 'godteal', 'bronze', 0.035),
    ], [PN(0.0, 1.0, 'fluted', 'bronze', 'slate', 0.05)], fabric='cloth.lead.oiled')
    palm_rc_p = P('slate', 0.03, [
        B('top', 0.0, 0.012, 'solid', 'bronze'),
        B('bottom', 0.0, 0.012, 'solid', 'bronze'),
    ], fabric='cloth.lead.oiled')
    entries.append(assemble_garment(
        gid_g, 'Keepwell RC-6 Lead-Splinted Containment Gauntlets', 'gloves', 'historians',
        _build_cuff_palm_gloves(gid_g, cuff_rc_p, palm_rc_p)
    ))

    # 4.4 `order_{sex}_rc6_nullpack` (`back`): Scapula-clear cylindrical field-stasis relic cask + bronze quench tongs
    gid_b = f'order_{sex}_rc6_nullpack'
    parts_b = []
    pad_b, anc_b = _order_dorsal_pad(gid_b, P('slate', 0.03, [B('top', 0.0, 0.02, 'solid', 'bronze')], fabric='cloth.lead.oiled'),
                                     z_off=-0.02, pad_size=(0.24, 0.048, 0.26), clearance=0.045)
    parts_b.append(pad_b)
    cask_c = anc_b + np.array([0.022, 0.048, 0.0])
    cask_p = P('slate', 0.03, [
        B('top', 0.0, 0.032, 'solid', 'bronze'),
        B('bottom', 0.0, 0.032, 'solid', 'bronze'),
    ], [
        PN(0.0, 1.0, 'procrastinator_wheel', 'bronze', 'slate', 0.09),
    ], fabric='cloth.lead.oiled')
    parts_b.append(tube(gid_b + '_relic_cask',
                        [cask_c + np.array([0.0, 0.0, 0.150]), cask_c - np.array([0.0, 0.0, 0.150])],
                        0.062, cask_p, n=18, rigid_joint='Spine2'))
    lid_rc_p = P('bronze', 0.02, [B('top', 0.0, 0.40, 'procrastinator_wheel', 'godteal', 'slate', 0.05)],
                 fabric='metal.bronze')
    parts_b.append(blob(gid_b + '_cask_lid_top', cask_c + np.array([0.0, 0.0, 0.152]),
                        (0.126, 0.024, 0.126), lid_rc_p, n=16, rows=5,
                        out=np.array([0.0, 0.0, 1.0]), rigid_joint='Spine2'))
    parts_b.append(blob(gid_b + '_cask_lid_bot', cask_c - np.array([0.0, 0.0, 0.152]),
                        (0.126, 0.024, 0.126), lid_rc_p, n=16, rows=5,
                        out=np.array([0.0, 0.0, -1.0]), rigid_joint='Spine2'))
    parts_b.append(rosette(
        gid_b + '_stasis_gauge', cask_c + d_bk * 0.062, d_bk, np.array([1.0, 0.0, 0.0]), 0.034,
        P('godteal', 0.02, [B('top', 0.0, 0.45, 'procrastinator_wheel', 'bronze', 'godteal', 0.04)],
          fabric='glass.moonglass.leaded'),
        n=14, thick=0.011, rigid_joint='Spine2'
    ))
    tong_c = anc_b + np.array([-0.082, 0.024, 0.0])
    tong_p = P('bronze', 0.02, [
        B('top', 0.0, 0.11, 'solid', 'slate'),
        B('bottom', 0.0, 0.04, 'solid', 'godteal'),
    ], fabric='metal.bronze')
    parts_b.append(tube(gid_b + '_tong_A',
                        [tong_c + np.array([-0.018, 0.0, 0.165]), tong_c + np.array([0.018, 0.0, -0.155])],
                        0.010, tong_p, n=8, rigid_joint='Spine2'))
    parts_b.append(tube(gid_b + '_tong_B',
                        [tong_c + np.array([0.018, 0.0, 0.165]), tong_c + np.array([-0.018, 0.0, -0.155])],
                        0.010, tong_p, n=8, rigid_joint='Spine2'))
    parts_b.append(blob(gid_b + '_tong_pivot', tong_c + np.array([0.0, 0.010, 0.005]),
                        (0.032, 0.022, 0.032), lid_rc_p, n=10, rows=4, out=d_bk, rigid_joint='Spine2'))
    _lock_rigid_pack(parts_b)
    parts_b.extend(_build_back_straps(gid_b, P('slate', 0.03, fabric='cloth.lead.oiled')))
    entries.append(assemble_garment(
        gid_b, 'Keepwell RC-6 Field-Stasis Relic Cask & Quench Tongs', 'back', 'historians', parts_b
    ))

    return entries


# ===========================================================================================================
# 5. PUNA EXCAVATOR — `HM-02` Tiguantin Viejo (`+4,616 m`) & `HM-05` White Gills Chronologist
# ===========================================================================================================
def _build_puna_excavator(sex, body_id):
    """HM-02 Tiguantin Viejo (+4,616 m) & HM-05 White Gills Breath-Pipe Chronologist (`order_m/f_puna_*`)."""
    set_body(body_id)
    TOP = core.TOP
    SHOULDER = core.SHOULDER
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    KNEE = core.KNEE
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown = _head_landmarks()
    d_bk = BACK_DIR
    entries = []

    # 5.1 `order_{sex}_puna_hood` (`head`, `covers_hair=True`, `covers_face=False`)
    gid_h = f'order_{sex}_puna_hood'
    parts_h = []
    hood_p = P('omaroon', 0.05, [
        B('top', 0.0, 0.032, 'solid', 'ash'),
        B('bottom', 0.0, 0.044, 'tiguantin_puna_weave', 'osaffron', 'ash', 0.11),
    ], [
        PN(0.0, 0.16, 'solid', 'cream', 'ash', 1.0),
        PN(0.84, 1.0, 'solid', 'cream', 'ash', 1.0),
        PN(0.36, 0.64, 'tiguantin_puna_weave', 'ash', 'omaroon', 0.16),
    ], fabric='fur.yak')
    parts_h.append(hood(gid_h + '_hood', hood_p, ease=0.020, ease_low=0.026,
                        open_front=0.90, low=-0.40, rows=15, n=34, peak=0.04, high=1.04))

    c_resp = a + (b - a) * (f_nose - 0.06)
    h_resp = first_hit(c_resp, -bk) or 0.115
    resp_pos = c_resp - bk * (h_resp + 0.008)
    resp_p = P('copper', 0.02, [
        B('top', 0.0, 0.012, 'solid', 'brass'),
        B('bottom', 0.0, 0.012, 'solid', 'leather'),
    ], [PN(0.18, 0.82, 'beads', 'soot', 'copper', 0.022)], fabric='metal.bronze')
    parts_h.append(blob(gid_h + '_respirator', resp_pos, (0.090, 0.048, 0.074),
                        resp_p, n=14, rows=6, out=-bk, rigid_joint='Head'))
    parts_h.append(rosette(gid_h + '_breath_valve', resp_pos - bk * 0.022, -bk, left, 0.020,
                           P('brass', 0.02, [B('top', 0.0, 0.40, 'stripes', 'soot', 'brass', 0.012)],
                             fabric='metal.bronze'),
                           n=12, thick=0.008, rigid_joint='Head'))

    c_gog = a + (b - a) * (f_brow + 0.12)
    gog_p = P('bone', 0.03, [
        B('top', 0.0, 0.007, 'solid', 'brass'),
        B('bottom', 0.0, 0.007, 'solid', 'brass'),
        B('top', 0.013, 0.019, 'solid', 'soot'),
    ], fabric='leather.polished')
    g_pts = []
    for sd_g, tag_g in ((-1.0, 'R'), (1.0, 'L')):
        p_sg = c_gog + left * (0.032 * sd_g)
        d_g = -bk + left * (0.16 * sd_g)
        d_g /= np.linalg.norm(d_g)
        h_g = (first_hit(p_sg, d_g) or 0.096) + 0.022
        p_g = p_sg + d_g * h_g
        g_pts.append(p_g)
        parts_h.append(blob(f'{gid_h}_snow_goggle_{tag_g}', p_g, (0.046, 0.024, 0.032),
                            gog_p, n=12, rows=5, out=d_g, rigid_joint='Head'))
    parts_h.append(horn(gid_h + '_goggle_bridge', g_pts, 0.005, 0.005,
                        P('brass', 0.02, fabric='metal.bronze'), n=6, rows=4, rigid_joint='Head'))
    entries.append(assemble_garment(
        gid_h, 'High-Puna Fleece Hood, Copper Respirator & Snow Goggles', 'head', 'historians', parts_h,
        covers_hair=True, covers_face=False
    ))

    # 5.2 `order_{sex}_puna_chuba` (`torso`): Bulky alpaca-fleece & oiled-lead chuba, brucite vials & saltcup canteen
    gid_t = f'order_{sex}_puna_chuba'
    parts_t = []
    chuba_p = P('yakbrown', 0.05, [
        B('top', 0.0, 0.028, 'solid', 'cream'),
        B('bottom', 0.0, 0.035, 'solid', 'cream'),
        B('bottom', 0.035, 0.125, 'tiguantin_puna_weave', 'osaffron', 'omaroon', 0.14),
    ], [
        PN(0.14, 0.36, 'diamond_quilt', 'slate', 'yakbrown', 0.14),
        PN(0.64, 0.86, 'diamond_quilt', 'slate', 'yakbrown', 0.14),
        PN(0.38, 0.42, 'solid', 'cream', 'yakbrown', 1.0, down=0.44),
        PN(0.42, 0.58, 'tiguantin_puna_weave', 'osaffron', 'omaroon', 0.18),
        PN(0.58, 0.62, 'solid', 'cream', 'yakbrown', 1.0),
    ], fabric='cloth.lead.oiled')
    chuba_body = torso_tube(gid_t, TOP, KNEE - 0.10, 0.020, chuba_p,
                            n=48, rows=20, hang_from=WAIST - 0.02, flare=0.14,
                            group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    fleece_col_p = P('cream', 0.07, [
        B('bottom', 0.0, 0.020, 'steps', 'omaroon', 'cream', 0.04),
    ], fabric='fur.yak')
    fleece_col = collar_disc(gid_t + '_fleece_collar', 0.080, fleece_col_p,
                             drop=0.065, rows=6, n=44, scallop=0.03, ease=0.021)
    sl_p = P('yakbrown', 0.05, [
        B('bottom', 0.0, 0.045, 'solid', 'cream'),
        B('bottom', 0.045, 0.085, 'steps', 'osaffron', 'omaroon', 0.05),
    ], fabric='fur.yak')
    slv_pts = sleeves(gid_t, 'wrist', 0.019, sl_p, ease_end=0.028, rows=9)
    parts_t.extend([chuba_body, fleece_col] + slv_pts)

    strap_p = P('leather', 0.05, [B('top', 0.0, 0.008, 'solid', 'copper')], fabric='leather.polished')
    band_pt = _proud_crossed_sash(gid_t + '_bandolier', strap_p, [chuba_body, fleece_col] + slv_pts,
                                  z_low=WAIST + 0.008, z_high=SHOULDER - 0.012,
                                  width=0.044, high=math.pi * 0.43, clearance=0.0090, rows=7, n=64)
    belt_p = P('omaroon', 0.04, [
        B('top', 0.0, 0.010, 'solid', 'osaffron'),
        B('bottom', 0.0, 0.010, 'solid', 'copper'),
    ], fabric=WOOL)
    belt_pt = _proud_belt(gid_t + '_belt', WAIST - 0.036, WAIST + 0.036, belt_p,
                          [chuba_body, band_pt], clearance=0.0088, n=56, rows=7, role='belt')
    parts_t.extend([band_pt, belt_pt])

    vial_p = P('white', 0.02, [
        B('top', 0.0, 0.016, 'solid', 'brass'),
        B('bottom', 0.0, 0.032, 'solid', 'godteal'),
    ], fabric='glass.moonglass.leaded')
    for idx_v, (z_off, x_off) in enumerate(((0.036, 0.048), (0.002, 0.010), (-0.032, -0.028))):
        v_pos = _host_anchor(band_pt, chest_front(CHEST + z_off, 0.032, x=x_off)) + FRONT * 0.008
        v_pt = tube(
            f'{gid_t}_brucite_vial_{idx_v}',
            [v_pos + np.array([0.008, 0.0, 0.036]), v_pos - np.array([0.008, 0.0, 0.036])],
            0.011, vial_p, n=10, rigid_joint='Spine2'
        )
        v_pt.no_conform = True
        parts_t.append(v_pt)

    c_w = spine_at(WAIST - 0.018)
    d_can = np.array([-0.76, -0.65, 0.0])
    d_can /= np.linalg.norm(d_can)
    p_sash_can = _host_anchor(belt_pt, c_w + d_can * 0.18)
    p_can = p_sash_can + d_can * 0.015
    cn_pt = tube(gid_t + '_canteen_neck',
                 [p_sash_can + np.array([0.0, 0.0, 0.022]), p_can - np.array([0.0, 0.0, 0.006])],
                 0.010, P('copper', 0.02, fabric='metal.bronze'), n=8, rigid_joint='Hips')
    can_p = P('copper', 0.03, [
        B('top', 0.0, 0.022, 'solid', 'saddle'),
        B('bottom', 0.0, 0.022, 'solid', 'saddle'),
    ], [PN(0.28, 0.72, 'steps', 'godteal', 'copper', 0.045)], fabric='metal.bronze')
    cb_pt = blob(gid_t + '_saltcup_canteen', p_can - np.array([0.0, 0.0, 0.024]),
                 (0.076, 0.040, 0.084), can_p, n=12, rows=5, out=d_can, rigid_joint='Hips')
    cn_pt.no_conform = True
    cb_pt.no_conform = True
    parts_t.extend([cn_pt, cb_pt])

    d_cal = np.array([0.76, -0.65, 0.0])
    d_cal /= np.linalg.norm(d_cal)
    p_cal = _host_anchor(belt_pt, c_w + d_cal * 0.18) + d_cal * 0.008
    cal_p = P('brass', 0.02, fabric='metal.gold')
    ch_pt = rosette(gid_t + '_caliper_hinge', p_cal + np.array([0.0, 0.0, 0.018]),
                    d_cal, FRONT, 0.018, cal_p, n=10, thick=0.008, rigid_joint='Hips')
    ch_pt.no_conform = True
    parts_t.append(ch_pt)
    for sd_c, tag_c in ((-1.0, 'A'), (1.0, 'B')):
        cl_pt = tube(
            f'{gid_t}_caliper_leg_{tag_c}',
            [p_cal + np.array([0.0, 0.0, 0.018]), p_cal + np.array([sd_c * 0.018, -0.010 * sd_c, -0.058])],
            0.006, cal_p, n=8, rigid_joint='Hips'
        )
        cl_pt.no_conform = True
        parts_t.append(cl_pt)
    entries.append(assemble_garment(
        gid_t, 'Tiguantin High-Puna Alpaca Chuba & Brucite Sample Belt', 'torso', 'historians', parts_t
    ))

    # 5.3 `order_{sex}_puna_pack` (`back`): Scapula-clear twin ignimbrite scroll casks + helical brass coring auger
    gid_b = f'order_{sex}_puna_pack'
    parts_b = []
    pad_b, anc_b = _order_dorsal_pad(gid_b, P('cream', 0.07, fabric='fur.yak'),
                                     z_off=-0.02, pad_size=(0.24, 0.048, 0.25), clearance=0.046)
    parts_b.append(pad_b)
    cask_p = P('ash', 0.05, [
        B('top', 0.0, 0.040, 'solid', 'cream'),
        B('bottom', 0.0, 0.040, 'solid', 'cream'),
        B('top', 0.040, 0.075, 'steps', 'omaroon', 'osaffron', 0.04),
    ], fabric='cloth.felt.boiled')
    for sd_k, tag_k in ((-1.0, 'R'), (1.0, 'L')):
        kc = anc_b + np.array([sd_k * 0.068, 0.034, 0.0])
        parts_b.append(tube(f'{gid_b}_ignimbrite_cask_{tag_k}',
                            [kc + np.array([0.0, 0.0, 0.145]), kc - np.array([0.0, 0.0, 0.145])],
                            0.042, cask_p, n=14, rigid_joint='Spine2'))
        parts_b.append(blob(f'{gid_b}_cask_cap_{tag_k}', kc + np.array([0.0, 0.0, 0.148]),
                            (0.086, 0.020, 0.086), P('copper', 0.02, fabric='metal.bronze'),
                            n=12, rows=4, out=np.array([0.0, 0.0, 1.0]), rigid_joint='Spine2'))

    aug_c = anc_b + np.array([0.0, 0.076, 0.0])
    aug_p = P('brass', 0.02, [
        B('top', 0.0, 0.04, 'solid', 'copper'),
        B('bottom', 0.0, 0.03, 'solid', 'steel'),
    ], [
        PN(0.0, 1.0, 'stripes', 'soot', 'brass', 0.028),
    ], fabric='metal.bronze')
    parts_b.append(tube(gid_b + '_coring_auger',
                        [aug_c + np.array([0.0, 0.0, 0.175]), aug_c - np.array([0.0, 0.0, 0.185])],
                        0.018, aug_p, n=12, rigid_joint='Spine2'))
    parts_b.append(tube(gid_b + '_auger_handle',
                        [aug_c + np.array([-0.075, 0.0, 0.178]), aug_c + np.array([0.075, 0.0, 0.178])],
                        0.011, P('yakbrown', 0.05, [B('top', 0.0, 0.02, 'solid', 'brass')], fabric='leather.polished'),
                        n=8, rigid_joint='Spine2'))
    _lock_rigid_pack(parts_b)
    parts_b.extend(_build_back_straps(gid_b, P('leather', 0.04, fabric='leather.polished')))
    entries.append(assemble_garment(
        gid_b, 'High-Puna Ignimbrite Scroll Casks & Helical Coring Auger', 'back', 'historians', parts_b
    ))

    # 5.4 `order_{sex}_puna_boots` (`feet`)
    gid_f = f'order_{sex}_puna_boots'
    sole_f = P('basalt', 0.08, [B('top', 0.0, 0.014, 'solid', 'copper')], fabric='leather.polished')
    upper_f = P('yakbrown', 0.05, [
        B('top', 0.0, 0.050, 'solid', 'cream'),
        B('bottom', 0.0, 0.035, 'solid', 'basalt'),
    ], [
        PN(0.36, 0.64, 'steps', 'osaffron', 'omaroon', 0.065),
    ], fabric='fur.yak')
    wrap_f = P('omaroon', 0.04, [B('top', 0.0, 0.008, 'solid', 'osaffron')], fabric=WOOL)
    entries.append(assemble_garment(
        gid_f, 'High-Puna Fleece-Lined Snow & Scree Boots', 'feet', 'historians',
        boots(gid_f, sole_f, upper_f, top=0.58, wraps=3, wrap_paint=wrap_f,
              cuff_paint=P('cream', 0.08, fabric='fur.yak'), ease_top=0.034)
    ))

    return entries


# ===========================================================================================================
# 6. VERGE CHRONICLER — `HM-09` Verge Scarp Dual-Zone Camel & East-Abyss Miasma Chronicler
# ===========================================================================================================
def _build_verge_chronicler(sex, body_id):
    """HM-09 Verge Scarp Dual-Zone Camel & East-Abyss Miasma Chronicler (`order_m/f_verge_*`)."""
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    ANKLE = core.ANKLE
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown = _head_landmarks()
    d_bk = BACK_DIR
    entries = []

    # 6.1 `order_{sex}_verge_litham` (`head`, `covers_hair=True`, Full-Occipital Litham Turban & Miasma Goggles)
    gid_h = f'order_{sex}_verge_litham'
    parts_h = []
    crown_p = P('orderblue', 0.04, [
        B('bottom', 0.0, 0.022, 'solid', 'osaffron'),
        B('top', 0.0, 0.024, 'stripes', 'dunesand', 'orderblue', 0.020),
    ], fabric=COTTON)
    crown_pt = _order_skullcap(gid_h + '_crown', crown_p, f_brow=0.60, f_low=0.14, high=1.12, ease=0.019, rows=13, n=38)
    parts_h.append(crown_pt)

    wrap_p = P('orderblue', 0.04, [
        B('top', 0.0, 0.012, 'solid', 'osaffron'),
        B('bottom', 0.0, 0.012, 'solid', 'dunesand'),
    ], [
        PN(0.0, 1.0, 'longsong_glyph', 'osaffron', 'indigo', 0.055),
    ], fabric=COTTON)
    parts_h.append(crown_band(gid_h + '_turban_wrap', wrap_p, f0=0.58, f1=0.86,
                              ease=0.024, flare=0.010, rows=7, n=38))

    # Nape sun-cloth guard overlapping cleanly inside/under `_crown` (`f_low = 0.14`)
    fs_np = np.linspace(max(0.02, f_nose - 0.28), 0.34, 6)
    angs_np = np.linspace(-0.56 * math.pi, 0.56 * math.pi, 24)
    Np_grid = []
    for k_n, f_v in enumerate(fs_np):
        f_ray = max(f_v, 0.32)
        c_ray = a + (b - a) * f_ray
        c_cur = a + (b - a) * f_v
        Np_grid.append([
            pt + (c_cur - c_ray)
            for pt in ring_points(c_ray, bk, left, angs_np, 0.018 + 0.010 * (1.0 - k_n / 5.0),
                                  rmin=0.05, rmax=0.18)
        ])
    parts_h.append(Part(gid_h + '_nape_veil', np.array(Np_grid), False, ['body'] * len(fs_np),
                        crown_p, rigid_joint='Head'))

    veil_p = P('indigo', 0.04, [
        B('top', 0.0, 0.014, 'solid', 'osaffron'),
        B('bottom', 0.0, 0.016, 'solid', 'orderblue'),
    ], [PN(0.32, 0.68, 'stripes', 'orderblue', 'indigo', 0.03)], fabric=COTTON)
    parts_h.append(sculpted_faceplate(
        gid_h + '_face_veil', veil_p,
        f_top=f_nose + 0.02, f_bot=max(0.02, f_nose - 0.30),
        ease=0.022, span=0.47, rows=12, cols=23,
        brow_relief=0.0, nose_relief=0.018, cheek_relief=0.010, chin_relief=0.012
    ))

    c_gog = a + (b - a) * (f_brow + 0.03)
    gog_p = P('amber', 0.02, [
        B('top', 0.0, 0.008, 'solid', 'brass'),
        B('bottom', 0.0, 0.008, 'solid', 'brass'),
    ], fabric='glass.moonglass.leaded')
    g_pts = []
    for sd_g, tag_g in ((-1.0, 'R'), (1.0, 'L')):
        p_sg = c_gog + left * (0.032 * sd_g)
        d_g = -bk + left * (0.16 * sd_g)
        d_g /= np.linalg.norm(d_g)
        h_g = (first_hit(p_sg, d_g) or 0.096) + 0.025
        p_g = p_sg + d_g * h_g
        g_pts.append(p_g)
        parts_h.append(blob(f'{gid_h}_miasma_goggle_{tag_g}', p_g, (0.044, 0.024, 0.036),
                            gog_p, n=14, rows=5, out=d_g, rigid_joint='Head'))
    parts_h.append(horn(gid_h + '_goggle_bridge', g_pts, 0.005, 0.005,
                        P('brass', 0.02, fabric='metal.bronze'), n=6, rows=4, rigid_joint='Head'))
    entries.append(assemble_garment(
        gid_h, 'Verge Scarp Desert Litham Turban-Veil & Miasma Goggles', 'head', 'historians', parts_h,
        covers_hair=True, covers_face=False
    ))

    # 6.2 `order_{sex}_verge_burnous` (`torso`): Dunesand robe, proud indigo burnous mantle & proud belt (`0 px` bleed!)
    gid_t = f'order_{sex}_verge_burnous'
    parts_t = []
    robe_p = P('dunesand', 0.04, [
        B('top', 0.0, 0.022, 'solid', 'orderblue'),
        B('bottom', 0.0, 0.030, 'solid', 'orderblue'),
        B('bottom', 0.030, 0.095, 'longsong_glyph', 'osaffron', 'omaroon', 0.07),
    ], [
        PN(0.41, 0.59, 'saffron_kesa', 'gold', 'osaffron', 0.16),
        PN(0.39, 0.41, 'solid', 'omaroon', 'dunesand', 1.0),
        PN(0.59, 0.61, 'solid', 'omaroon', 'dunesand', 1.0),
    ], fabric=COTTON)
    robe_body = torso_tube(gid_t, TOP, ANKLE + 0.05, 0.015, robe_p,
                           n=48, rows=22, hang_from=WAIST - 0.02, flare=0.18,
                           group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    sl_p = P('dunesand', 0.04, [
        B('bottom', 0.0, 0.028, 'solid', 'orderblue'),
        B('bottom', 0.028, 0.065, 'saffron_kesa', 'gold', 'osaffron', 0.05),
    ], fabric=COTTON)
    slv_pts = sleeves(gid_t, 'wrist', 0.017, sl_p, ease_end=0.034, rows=9)

    mantle_p = P('indigo', 0.04, [
        B('bottom', 0.0, 0.028, 'solid', 'osaffron'),
        B('bottom', 0.028, 0.068, 'longsong_glyph', 'gold', 'orderblue', 0.055),
        B('top', 0.0, 0.018, 'solid', 'orderblue'),
    ], fabric=WOOL)
    col_disc = collar_disc(gid_t + '_mantle_collar', 0.082, mantle_p,
                           drop=0.068, rows=8, n=46, scallop=0.04, ease=0.020)
    parts_t.extend([robe_body] + slv_pts + [col_disc])

    # High-density proud dorsal burnous mantle terminating cleanly inside the proud waist belt (`0 px` SASH_BLEED!)
    cape_pt = cape(gid_t + '_burnous_cape', WAIST + 0.020, mantle_p,
                   span=0.40, ease=0.028, flare=0.04, rows=16, n=46)
    _proud_open_panel(cape_pt, [robe_body, col_disc] + slv_pts, clearance=0.0092)
    parts_t.append(cape_pt)

    belt_p = P('omaroon', 0.04, [
        B('top', 0.0, 0.010, 'solid', 'osaffron'),
        B('bottom', 0.0, 0.010, 'solid', 'brass'),
    ], fabric=WOOL)
    belt_pt = _proud_belt(gid_t + '_belt', WAIST - 0.036, WAIST + 0.036, belt_p,
                          [robe_body, cape_pt], clearance=0.0088, n=56, rows=7, role='belt')
    parts_t.append(belt_pt)

    c_w = spine_at(WAIST - 0.012)
    d_gn = np.array([-0.78, -0.62, 0.0])
    d_gn /= np.linalg.norm(d_gn)
    p_sash_gn = _host_anchor(belt_pt, c_w + d_gn * 0.18)
    p_gn = p_sash_gn + d_gn * 0.012
    brass_p = P('brass', 0.02, [B('top', 0.0, 0.08, 'stripes', 'soot', 'brass', 0.012)], fabric='metal.gold')
    gb_pt = tube(gid_t + '_gnomon_bracket', [p_sash_gn, p_gn + d_gn * 0.004],
                 0.008, brass_p, n=8, rigid_joint='Hips')
    sg_pt = tube(gid_t + '_sun_gnomon',
                 [p_gn + np.array([0.0, 0.0, 0.055]), p_gn - np.array([0.0, 0.0, 0.055])],
                 0.010, brass_p, n=10, rigid_joint='Hips')
    gd_pt = rosette(gid_t + '_gnomon_dial', p_gn + np.array([0.0, 0.0, 0.015]),
                    d_gn, FRONT, 0.024,
                    P('brass', 0.02, [B('top', 0.0, 0.45, 'procrastinator_wheel', 'amber', 'brass', 0.035)],
                      fabric='metal.gold'),
                    n=12, thick=0.007, rigid_joint='Hips')
    for _pt in (gb_pt, sg_pt, gd_pt):
        _pt.no_conform = True
    parts_t.extend([gb_pt, sg_pt, gd_pt])

    phial_p = P('amber', 0.02, [
        B('top', 0.0, 0.012, 'solid', 'brass'),
        B('bottom', 0.0, 0.012, 'solid', 'verdigris'),
    ], fabric='glass.moonglass.leaded')
    for idx_ph, an_ph in enumerate((0.58, 0.78, 0.98)):
        d_ph = np.array([math.sin(an_ph), -math.cos(an_ph), 0.0])
        p_ph = _host_anchor(belt_pt, c_w + d_ph * 0.18) + d_ph * 0.010
        ph_pt = blob(f'{gid_t}_locus_phial_{idx_ph}', p_ph - np.array([0.0, 0.0, 0.008]),
                     (0.026, 0.022, 0.044), phial_p, n=10, rows=5, out=d_ph, rigid_joint='Hips')
        ph_pt.no_conform = True
        parts_t.append(ph_pt)
    entries.append(assemble_garment(
        gid_t, "Verge Scarp Chronicler's Burnous, Gnomon & Locus-Oil Phials", 'torso', 'historians', parts_t
    ))

    # 6.3 `order_{sex}_verge_pack` (`back`): Scapula-clear leather camel-saddle scroll panniers + coiled cliff-lift rope
    gid_b = f'order_{sex}_verge_pack'
    parts_b = []
    pad_b, anc_b = _order_dorsal_pad(gid_b, P('leather', 0.05, [B('top', 0.0, 0.018, 'solid', 'brass')], fabric='leather.polished'),
                                     z_off=-0.02, pad_size=(0.24, 0.048, 0.25), clearance=0.048)
    parts_b.append(pad_b)
    pan_p = P('saddle', 0.05, [
        B('top', 0.0, 0.036, 'longsong_glyph', 'osaffron', 'omaroon', 0.05),
        B('bottom', 0.0, 0.024, 'solid', 'leather'),
    ], [
        PN(0.42, 0.58, 'solid', 'leather', 'saddle', 1.0),
    ], fabric='leather.polished')
    for sd_p, tag_p in ((-1.0, 'R'), (1.0, 'L')):
        pc = anc_b + np.array([sd_p * 0.082, 0.018, -0.015])
        parts_b.append(blob(f'{gid_b}_pannier_{tag_p}', pc, (0.115, 0.095, 0.24),
                            pan_p, n=14, rows=6, out=d_bk, rigid_joint='Spine2'))

    rope_c = anc_b + np.array([0.0, 0.052, 0.015])
    rope_pts = []
    for k_r in range(25):
        th_r = 2.0 * math.pi * (k_r / 12.0)
        dy_r = 0.010 * (k_r / 24.0 - 0.5)
        rope_pts.append(rope_c + np.array([math.cos(th_r) * 0.068, dy_r, math.sin(th_r) * 0.078]))
    rope_p = P('sand', 0.07, [B('top', 0.0, 0.50, 'stripes', 'dunesand', 'sand', 0.015)],
               fabric='straw.reed.plaited')
    parts_b.append(horn(gid_b + '_cliff_rope_coil', rope_pts, 0.015, 0.015, rope_p,
                        n=8, rows=25, rigid_joint='Spine2'))
    _lock_rigid_pack(parts_b)
    parts_b.extend(_build_back_straps(gid_b, P('leather', 0.04, fabric='leather.polished')))
    entries.append(assemble_garment(
        gid_b, 'Verge Scarp Camel-Saddle Scroll Panniers & Cliff Rope', 'back', 'historians', parts_b
    ))

    # 6.4 `order_{sex}_verge_boots` (`feet`): Sand-gaitered desert-scarp boots
    gid_f = f'order_{sex}_verge_boots'
    sole_f = P('leather', 0.07, [B('top', 0.0, 0.012, 'solid', 'omaroon')], fabric='leather.polished')
    upper_f = P('dunesand', 0.05, [
        B('top', 0.0, 0.042, 'stripes', 'orderblue', 'osaffron', 0.016),
        B('bottom', 0.0, 0.045, 'solid', 'omaroon'),
    ], [
        PN(0.0, 1.0, 'fluted', 'sand', 'dunesand', 0.08),
    ], fabric='leather.buckskin')
    entries.append(assemble_garment(
        gid_f, 'Verge Scarp Sand-Gaitered Desert Boots', 'feet', 'historians',
        boots(gid_f, sole_f, upper_f, top=0.50, wraps=2,
              wrap_paint=P('omaroon', 0.04, fabric=COTTON), ease_top=0.030)
    ))

    return entries


# ===========================================================================================================
# ENTRY POINT
# ===========================================================================================================
def build_historians_core_high_kit():
    """Build all Order of Historians Core, Technical & High-Altitude pieces across male and female bodies."""
    entries = []
    for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
        b_ents = []
        b_ents.extend(_build_hygiene_upgrades(sex, body_id))
        b_ents.extend(_build_abbot_chronicler(sex, body_id))
        b_ents.extend(_build_printer_artisan(sex, body_id))
        b_ents.extend(_build_oidong_courier(sex, body_id))
        b_ents.extend(_build_rc6_inquisitor(sex, body_id))
        b_ents.extend(_build_puna_excavator(sex, body_id))
        b_ents.extend(_build_verge_chronicler(sex, body_id))
        for e in b_ents:
            e['_body'] = body_id
        entries.extend(b_ents)
    return entries
