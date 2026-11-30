"""Yuni Scout & Military Modular Wardrobe Kit (`culture: 'yuni'`, Tiers 9–13)
across BOTH `mpfb_male` (`_m_`) and `mpfb_female` (`_f_`):

1. 5 Headgear Pieces (`slot: 'head'`, `covers_hair=True`, full occipital skullcap `f_low = -0.08`):
   - `yuni_m/f_scout_slouch_hat`: Upturned-brim desert outback slouch hat withcomms ear-pod & boom-mic.
   - `yuni_m/f_scout_tassel_hat`: Wide flat-brimmed Yuni disc hat with 8 hanging golden bead-tassels.
   - `yuni_m/f_scout_comms_helm`: Tactical olive-and-sand composite combat helmet with brow dust-goggles & ear-pods.
   - `yuni_m/f_scout_turban_keffiyeh`: Wrapped sage-olive desert turban with occipital keffiyeh nape-drape.
   - `yuni_m/f_scout_hood_cowl`: Weathered slate-indigo & sage desert ranger hood with stitched brow visor.

2. 5 Single-Wall Armor & Coat Torso Rigs (`slot: 'torso'`, `long=True`, `0 px` concentric bleed):
   - `yuni_m/f_scout_patch_poncho`: Patchwork desert poncho-coat over tactical chest harness, beacon & walkie-talkie.
   - `yuni_m/f_scout_heavy_cuirass`: Ballistic steel-and-tan cuirass-gambeson coat with terracotta mantle & chest vial.
   - `yuni_m/f_scout_medic_coat`: Cream-and-saffron combat-medic split coat with red-cross satchels & diagnostic beacon.
   - `yuni_m/f_scout_sash_tunic`: Olive-and-sand ranger tunic with proud `+13.2 mm` 3D indigo-gold hanging sash panels.
   - `yuni_m/f_scout_greatcloak`: Single-wall border-striped desert greatcloak & dark multi-pouch brigandine robe.

3. 5 Dorsal Backpacks & Capes (`slot: 'back'`, `dorsal_pad` `54 mm` clearance / `+86 mm` glute-clearing capes):
   - `yuni_m/f_scout_radio_pack`: Boxed field transceiver radio backpack with glowing CRT screen, dial & whip antenna.
   - `yuni_m/f_scout_canister_pack`: Pressurized brass-and-olive backpack with glowing amber condenser & twin cylinders.
   - `yuni_m/f_scout_medic_pack`: Heavy canvas expedition rucksack with top bedroll, red-cross med-box & canteen.
   - `yuni_m/f_scout_tattered_cloak`: Patchwork olive-and-sand sniper cloak conformed cleanly over `scout_patch_poncho`.
   - `yuni_m/f_scout_ochre_mantle`: Saffron-ochre & terracotta desert cape conformed cleanly over `scout_heavy_cuirass`.

4. Shared Tactical Legs, Boots & Gloves (`slot: 'legs'`, `slot: 'feet'`, `slot: 'gloves'`):
   - `yuni_m/f_scout_cargo_pants`: Tapered tactical cargo trousers with snapped knee-pads & thigh satchels.
   - `yuni_m/f_scout_combat_boots`: Desert ranger suede & steel-toe boots (`footwear.boots`, full `foot_us` hide).
   - `yuni_m/f_scout_gloves`: Armored-wrist scout bracer-gauntlets (`+7.0 mm` cuff over tapered sleeves).
"""
import math
import sys
from pathlib import Path
import numpy as np

CULTURES_DIR = Path(__file__).resolve().parent
ROOT = CULTURES_DIR.parents[2]
if str(ROOT / 'tools') not in sys.path:
    sys.path.insert(0, str(ROOT / 'tools'))

import garments as bio  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import (  # noqa: E402
    Part, J, head_frame, set_body, spine_at, chest_front,
)
from garments.paint import C, P, B, PN  # noqa: E402
from garments.types.torso import torso_tube, stand_collar  # noqa: E402
from garments.types.limbs import trousers  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.accoutrements import blob, horn, tube, strap, tassel, rosette  # noqa: E402
from garments.cultures.yuni import (  # noqa: E402
    BACK_DIR,
    yuni_assemble,
    snap_on_part,
    pre_expand_trunk_for_sleeves,
    tapered_sleeves,
    proud_collar_capelet,
    proud_crossed_sash,
    proud_belt,
    proud_pouch_belt,
    proud_hanging_sash_panels,
    sealed_full_gloves,
    dorsal_pad,
    mark_rigid_dorsal,
    proud_rear_cape,
    yuni_occipital_crown,
    yuni_radial_brim,
)

# Ensure custom Yuni desert/scout palette colors exist in C
C.setdefault('dunesand', (0.66, 0.57, 0.43))
C.setdefault('khaki', (0.68, 0.62, 0.46))
C.setdefault('sage', (0.45, 0.51, 0.39))
C.setdefault('olivegrey', (0.38, 0.41, 0.34))
C.setdefault('loden', (0.24, 0.29, 0.20))
C.setdefault('slateblue', (0.28, 0.35, 0.48))
C.setdefault('terracotta', (0.68, 0.35, 0.21))
C.setdefault('saffron', (0.90, 0.64, 0.18))
C.setdefault('yuniyellow', (0.96, 0.78, 0.18))
C.setdefault('amber', (0.96, 0.60, 0.10))
C.setdefault('cybercyan', (0.24, 0.85, 0.92))
C.setdefault('charcoal', (0.15, 0.15, 0.16))
C.setdefault('steel', (0.52, 0.55, 0.58))
C.setdefault('holyred', (0.76, 0.11, 0.11))


def _install_yuni_military_motifs():
    """Idempotently register Yuni military procedural motifs onto `garments.paint.motif`."""
    if getattr(paint_mod.motif, '_yuni_military_installed', False):
        return
    orig_motif = paint_mod.motif

    def _yuni_motif(style, w, h, fg, bg, aspect=1.0):
        img = np.empty((h, w, 3), dtype=np.float64)
        img[:] = bg
        yy, xx = np.mgrid[0:h, 0:w]
        u, v = (xx + 0.5) / max(w, 1), (yy + 0.5) / max(h, 1)

        if style == 'yuni_patchwork':
            folds = 0.94 + 0.04 * np.sin(u * 14.0 * math.pi + np.sin(v * 5.0 * math.pi) * 0.5) + 0.02 * np.cos(v * 48.0 * math.pi)
            img[:] = np.asarray(bg)[None, None, :] * folds[:, :, None]
            gu = (u * 4.0) % 1.0
            gv = (v * 3.0 + 0.5 * np.floor(u * 4.0)) % 1.0
            in_patch = (gu > 0.16) & (gu < 0.84) & (gv > 0.20) & (gv < 0.80)
            patch_alt = ((np.floor(u * 4.0) + np.floor(v * 3.0)) % 2 == 0)
            p_col1 = 0.58 * np.asarray(fg) + 0.42 * np.asarray(bg)
            p_col2 = 0.82 * np.asarray(bg) + 0.18 * np.asarray(C['saddle'])
            img[in_patch & patch_alt] = p_col1 * folds[in_patch & patch_alt, None]
            img[in_patch & (~patch_alt)] = p_col2 * folds[in_patch & (~patch_alt), None]
            b_u = (np.abs(gu - 0.16) < 0.020) | (np.abs(gu - 0.84) < 0.020)
            b_v = (np.abs(gv - 0.20) < 0.020) | (np.abs(gv - 0.80) < 0.020)
            on_border = (b_u & (gv >= 0.18) & (gv <= 0.82)) | (b_v & (gu >= 0.14) & (gu <= 0.86))
            stitch_tick = ((np.floor(gu * 32.0) + np.floor(gv * 32.0)) % 2 == 0)
            img[on_border & stitch_tick] = C['yuniyellow']
            img[on_border & (~stitch_tick)] = C['saddle']
            mosaic_tex = paint_mod.sample_cultural_tex('tex.yuni_mosaic', w, h, fg, bg)
            if mosaic_tex is not None:
                m_mask = v > 0.88
                img[m_mask] = 0.65 * mosaic_tex[m_mask] + 0.35 * img[m_mask]
            return img

        if style == 'yuni_med_cross':
            su = (u - 0.5) * 2.0
            sv = (v - 0.5) * 2.0
            au, av = np.abs(su), np.abs(sv)
            badge = (au < 0.78) & (av < 0.78)
            rim = (au < 0.84) & (av < 0.84) & (~badge)
            img[rim] = C['leather']
            img[badge] = C['white']
            cross_h = (au < 0.46) & (av < 0.16)
            cross_v = (au < 0.16) & (av < 0.46)
            img[cross_h | cross_v] = fg
            return img

        if style == 'yuni_ballistic_plate':
            su = (u - 0.5) * 2.0
            au = np.abs(su)
            plate = (au < 0.76) & (v > 0.12) & (v < 0.88)
            bevel = (au < 0.82) & (v > 0.08) & (v < 0.92) & (~plate)
            img[bevel] = C['soot']
            img[plate] = bg
            trauma = (au < 0.54) & (v > 0.20) & (v < 0.56)
            trauma_rim = (au < 0.58) & (v > 0.17) & (v < 0.59) & (~trauma)
            img[trauma_rim] = C['soot']
            img[trauma] = fg
            molle_row = (v > 0.64) & (v < 0.84) & (au < 0.68) & (np.abs(((v * 16.0) % 1.0) - 0.5) < 0.22)
            molle_slot = molle_row & (np.abs(((u * 18.0) % 1.0) - 0.5) < 0.15)
            img[molle_row] = C['leather']
            img[molle_slot] = C['soot']
            for ru in (0.66, 0.46):
                for rv in (0.24, 0.52, 0.80):
                    riv = np.hypot(au - ru, v - rv) < 0.028
                    img[riv] = C['silver']
            return img

        if style == 'yuni_brigandine_vest':
            su = (u - 0.5) * 2.0
            au = np.abs(su)
            lame = np.abs(((v * 10.0) % 1.0) - 0.5) < 0.12
            center_zip = au < 0.045
            pouch_grid = (
                (au > 0.12) & (au < 0.74) & (v > 0.18) & (v < 0.82)
                & (np.abs(((u * 8.0) % 1.0) - 0.5) < 0.36)
                & (np.abs(((v * 5.0) % 1.0) - 0.5) < 0.36)
            )
            buckle = (np.abs(au - 0.28) < 0.035) & lame
            img[lame | center_zip] = C['soot']
            img[pouch_grid] = 0.55 * np.asarray(bg) + 0.45 * np.asarray(fg)
            img[buckle] = C['brass']
            return img

        if style == 'yuni_indigo_sash':
            mosaic_tex = paint_mod.sample_cultural_tex('tex.yuni_mosaic', w, h, fg, bg)
            stripe_u = (u * 12.0) % 1.0
            gold_bar = (np.abs(stripe_u - 0.20) < 0.07) | (np.abs(stripe_u - 0.80) < 0.07)
            red_core = (np.abs(stripe_u - 0.50) < 0.09)
            diamond = (np.abs(stripe_u - 0.50) + np.abs(((v * 16.0) % 1.0) - 0.5)) < 0.24
            if mosaic_tex is not None:
                img[red_core] = 0.70 * mosaic_tex[red_core] + 0.30 * np.asarray(C['terracotta'])
            else:
                img[red_core] = C['terracotta']
            img[gold_bar | diamond] = fg
            return img

        if style == 'yuni_radio_face':
            su = (u - 0.5) * 2.0
            screen = (su > -0.68) & (su < 0.18) & (v > 0.18) & (v < 0.56)
            bezel = (su > -0.74) & (su < 0.24) & (v > 0.14) & (v < 0.60) & (~screen)
            grid_line = screen & ((np.abs(((u * 24.0) % 1.0) - 0.5) < 0.08) | (np.abs(((v * 20.0) % 1.0) - 0.5) < 0.08))
            wave = screen & (np.abs(v - (0.37 + 0.08 * np.sin(u * 28.0))) < 0.025)
            img[bezel] = C['soot']
            img[screen] = (0.10, 0.32, 0.28)
            img[grid_line] = (0.18, 0.58, 0.50)
            img[wave] = C['cybercyan']
            for dv in (0.28, 0.48):
                dial = np.hypot(su - 0.48, v - dv) < 0.10
                knob = np.hypot(su - 0.48, v - dv) < 0.05
                img[dial] = C['brass']
                img[knob] = C['soot']
            return img

        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    _yuni_motif._yuni_military_installed = True
    paint_mod.motif = _yuni_motif
    bio.motif = _yuni_motif


_install_yuni_military_motifs()


# ===========================================================================================================
# 1. FIVE SCOUT / MILITARY HEADGEAR PIECES (`slot: 'head'`, `covers_hair=True`, `0 px` BALD OCCIPUT)
# ===========================================================================================================
def _build_yuni_headgear(sex, body_id):
    set_body(body_id)
    a, b, up, bk, left = head_frame()
    entries = []

    # 1A. yuni_m/f_scout_slouch_hat
    gid_h1 = f'yuni_{sex}_scout_slouch_hat'
    slouch_p = P('dunesand', 0.04, [
        B('bottom', 0.18, 0.30, 'solid', 'leather'),
        B('bottom', 0.30, 0.34, 'solid', 'brass'),
        B('bottom', 0.0, 0.18, 'solid', 'umber'),
    ], [
        PN(0.10, 0.90, 'yuni_patchwork', 'khaki', 'dunesand', 0.18),
    ], fabric='leather.buckskin')
    brim_p = P('dunesand', 0.04, [
        B('bottom', 0.0, 0.04, 'solid', 'umber'),
        B('top', 0.0, 0.04, 'solid', 'leather'),
    ], [
        PN(0.0, 1.0, 'yuni_patchwork', 'sand', 'dunesand', 0.16),
    ], fabric='leather.buckskin')
    crown1 = yuni_occipital_crown(gid_h1 + '_crown', slouch_p, f_brow=0.63, f_low=-0.08,
                                  high=1.11, ease=0.019, rows=16, n=40, pinch=0.70)
    brim1 = yuni_radial_brim(gid_h1 + '_brim', crown1, 0.63, 0.132, brim_p,
                             n=44, rows=6, droop_fb=0.016, side_curl=0.006, slouch_left=True)
    left_idx = int(round(0.25 * brim1.P.shape[1]))
    p_snap = brim1.P[-2, left_idx].copy()
    snap_badge = rosette(gid_h1 + '_brim_snap', p_snap + left * 0.004, left, -bk, 0.018,
                         P('brass', 0.02, fabric='metal.bronze'), n=10, thick=0.009, rigid_joint='Head')
    ear_r, _ = snap_on_part(crown1, a + (b - a) * 0.36 - left * 0.105 + bk * 0.005, out_push=0.005)
    comms_ear = rosette(gid_h1 + '_comms_ear', ear_r, -left, -bk, 0.024,
                        P('olive', 0.03, [B('top', 0.0, 0.2, 'solid', 'brass')], fabric='metal.iron'),
                        n=12, thick=0.013, rigid_joint='Head')
    mic_pts = [
        ear_r - bk * 0.008 - up * 0.006,
        a + (b - a) * 0.24 - left * 0.095 - bk * 0.072,
        a + (b - a) * 0.16 - left * 0.045 - bk * 0.128,
    ]
    boom_mic = tube(gid_h1 + '_boom_mic', mic_pts, 0.005,
                    P('soot', 0.02, [B('bottom', 0.0, 0.2, 'solid', 'brass')], fabric='metal.iron'),
                    n=8, rigid_joint='Head')
    entries.append(yuni_assemble(gid_h1, 'Yuni Outback Slouch Hat & Comms Mic', 'head', 'yuni',
                                 [crown1, brim1, snap_badge, comms_ear, boom_mic], covers_hair=True))

    # 1B. yuni_m/f_scout_tassel_hat
    gid_h2 = f'yuni_{sex}_scout_tassel_hat'
    disc_p = P('sand', 0.04, [
        B('bottom', 0.18, 0.32, 'fret', 'umber', 'gold', 0.035),
        B('bottom', 0.0, 0.18, 'solid', 'umber'),
        B('top', 0.0, 0.04, 'solid', 'leather'),
    ], [
        PN(0.15, 0.85, 'stripes', 'umber', 'sand', 0.025),
    ], fabric='straw.reed.plaited')
    crown2 = yuni_occipital_crown(gid_h2 + '_crown', disc_p, f_brow=0.63, f_low=-0.08,
                                  high=1.00, ease=0.019, rows=15, n=40, flat_top=True)
    brim2 = yuni_radial_brim(gid_h2 + '_flat_brim', crown2, 0.64, 0.132, disc_p,
                             n=44, rows=6, droop_fb=0.005, side_curl=0.0)
    parts_h2 = [crown2, brim2]
    tassel_p = P('yuniyellow', 0.02, [
        B('top', 0.0, 0.2, 'solid', 'umber'),
        B('bottom', 0.0, 0.25, 'solid', 'gold'),
    ], fabric='metal.gold')
    outer2 = brim2.P[-1]
    n_b2 = len(outer2)
    for k_t in range(8):
        idx_t = int(((k_t + 0.5) * n_b2) / 8) % n_b2
        t_top = outer2[idx_t].copy() + up * 0.002
        parts_h2.append(tassel(f'{gid_h2}_tassel_{k_t}', t_top, 0.056, 0.009, tassel_p, rigid_joint='Head'))
    entries.append(yuni_assemble(gid_h2, 'Yuni Tassel-Brimmed Scout Disc Hat', 'head', 'yuni', parts_h2, covers_hair=True))

    # 1C. yuni_m/f_scout_comms_helm
    gid_h3 = f'yuni_{sex}_scout_comms_helm'
    helm_p = P('olive', 0.03, [
        B('bottom', 0.16, 0.28, 'solid', 'dunesand'),
        B('bottom', 0.0, 0.16, 'solid', 'charcoal'),
        B('top', 0.0, 0.04, 'solid', 'drab'),
    ], [
        PN(0.18, 0.82, 'yuni_ballistic_plate', 'dunesand', 'olive', 0.16),
    ], fabric='metal.iron')
    shell3 = yuni_occipital_crown(gid_h3 + '_shell', helm_p, f_brow=0.63, f_low=-0.08,
                                  high=1.12, ease=0.0195, rows=16, n=40, bulge=0.008)
    lens_p = P('amber', 0.01, [B('top', 0.0, 0.2, 'solid', 'soot'), B('bottom', 0.0, 0.2, 'solid', 'brass')], fabric='beads.glass')
    pod_p = P('olive', 0.03, [B('top', 0.0, 0.2, 'solid', 'brass')], fabric='metal.iron')
    parts_h3 = [shell3]
    g_ctrs = []
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        gp, _ = snap_on_part(shell3, a + (b - a) * 0.74 + left * (sgn * 0.042) - bk * 0.115, out_push=0.005)
        g_ctrs.append(gp)
        parts_h3.append(rosette(f'{gid_h3}_goggle_{tag}', gp, -bk, left, 0.024, lens_p, n=12, thick=0.012, rigid_joint='Head'))
        ep, _ = snap_on_part(shell3, a + (b - a) * 0.38 + left * (sgn * 0.108) + bk * 0.004, out_push=0.005)
        parts_h3.append(rosette(f'{gid_h3}_earpod_{tag}', ep, left * sgn, -bk, 0.028, pod_p, n=12, thick=0.014, rigid_joint='Head'))
        if tag == 'L':
            parts_h3.append(horn(gid_h3 + '_helm_ant', [ep + up * 0.010, ep + up * 0.155], 0.0055, 0.0025,
                                 P('brass', 0.02, fabric='metal.bronze'), n=8, rows=5, rigid_joint='Head'))
    parts_h3.append(tube(gid_h3 + '_goggle_bridge', [g_ctrs[0], 0.5 * (g_ctrs[0] + g_ctrs[1]) - bk * 0.004, g_ctrs[1]],
                         0.0045, P('brass', 0.02, fabric='metal.bronze'), n=6, rigid_joint='Head'))
    entries.append(yuni_assemble(gid_h3, 'Yuni Tactical Comms Helmet & Dust Goggles', 'head', 'yuni', parts_h3, covers_hair=True))

    # 1D. yuni_m/f_scout_turban_keffiyeh
    gid_h4 = f'yuni_{sex}_scout_turban_keffiyeh'
    turb_p = P('sage', 0.04, [
        B('bottom', 0.0, 0.16, 'trencadis', 'yuniyellow', 'olive', 0.045),
        B('bottom', 0.16, 0.34, 'stripes', 'dunesand', 'sage', 0.025),
        B('top', 0.0, 0.06, 'solid', 'dunesand'),
    ], [
        PN(0.0, 1.0, 'yuni_patchwork', 'dunesand', 'sage', 0.16),
    ], fabric='cloth.cotton.coarse')
    turb_dome = yuni_occipital_crown(gid_h4 + '_turban', turb_p, f_brow=0.63, f_low=-0.10,
                                     high=1.14, ease=0.020, rows=16, n=40, bulge=0.032)
    p_knot, d_knot = snap_on_part(turb_dome, a + (b - a) * 0.72 - bk * 0.115, out_push=0.005)
    turb_brooch = rosette(gid_h4 + '_turban_clasp', p_knot, d_knot, left, 0.022,
                          P('brass', 0.02, [B('top', 0.0, 0.3, 'trencadis', 'yuniyellow', 'tileblue', 0.03)], fabric='metal.gold'),
                          n=12, thick=0.009, rigid_joint='Head')
    entries.append(yuni_assemble(gid_h4, 'Yuni Wrapped Desert Turban & Neck-Keffiyeh', 'head', 'yuni',
                                 [turb_dome, turb_brooch], covers_hair=True))

    # 1E. yuni_m/f_scout_hood_cowl
    gid_h5 = f'yuni_{sex}_scout_hood_cowl'
    hood_p = P('slateblue', 0.04, [
        B('bottom', 0.0, 0.16, 'trencadis', 'yuniyellow', 'dunesand', 0.045),
        B('top', 0.0, 0.05, 'solid', 'indigo'),
    ], [
        PN(0.0, 1.0, 'yuni_patchwork', 'sage', 'slateblue', 0.20),
    ], fabric='cloth.weave.burlap')
    hood_dome = yuni_occipital_crown(gid_h5 + '_hood', hood_p, f_brow=0.63, f_low=-0.10,
                                     high=1.13, ease=0.0205, rows=16, n=40, bulge=0.016)
    # Front stitched brow visor welded `-2.5 mm` into `hood_dome` at `f = 0.65`
    c_vis = a + (b - a) * 0.65
    v_angs = np.linspace(0.70 * math.pi, 1.30 * math.pi, 19)
    Q_vis = []
    for kr in range(4):
        s_v = kr / 3.0
        row_v = []
        for an in v_angs:
            d_v = bk * math.cos(an) + left * math.sin(an)
            p_in, _ = snap_on_part(hood_dome, c_vis + d_v * 0.11, out_push=-0.002)
            reach = 0.044 * s_v * math.cos((an - math.pi) * 1.45)
            row_v.append(p_in + d_v * max(0.0, reach) - up * (0.006 * s_v))
        Q_vis.append(row_v)
    visor_pt = Part(gid_h5 + '_visor', np.array(Q_vis), False, ['body'] * 4,
                    P('dunesand', 0.03, [B('bottom', 0.0, 0.03, 'solid', 'leather')], fabric='leather.buckskin'),
                    rigid_joint='Head')
    entries.append(yuni_assemble(gid_h5, 'Yuni Ranger Indigo-Olive Hood & Brow-Visor Cowl', 'head', 'yuni',
                                 [hood_dome, visor_pt], covers_hair=True))

    return entries


# ===========================================================================================================
# 2 & 3. FIVE SINGLE-WALL TORSO RIGS + FIVE DORSAL BACKPACKS/CAPES (Paired for Exact Cape Clearance)
# ===========================================================================================================
def _build_yuni_torsos_and_backs(sex, body_id):
    set_body(body_id)
    _, _, up, bk, left = head_frame()
    entries = []

    strap_p = P('leather', 0.03, [
        B('top', 0.0, 0.02, 'solid', 'brass'),
        B('bottom', 0.0, 0.02, 'solid', 'umber'),
    ], fabric='leather.polished')
    pouch_p = P('saddle', 0.03, [
        B('top', 0.0, 0.03, 'solid', 'brass'),
        B('bottom', 0.0, 0.025, 'solid', 'umber'),
    ], fabric='leather.polished')
    upper_h = core.TOP - core.WAIST + 0.015

    # -------------------------------------------------------------------------------------------------------
    # 2A. yuni_m/f_scout_patch_poncho (`09. yuni_outback_scout`)
    # -------------------------------------------------------------------------------------------------------
    gid_t1 = f'yuni_{sex}_scout_patch_poncho'
    coat1_p = P('drab', 0.04, [
        B('bottom', 0.0, 0.035, 'solid', 'leather'),
        B('bottom', 0.035, 0.085, 'trencadis', 'yuniyellow', 'saddle', 0.05),
        B('top', 0.0, 0.035, 'solid', 'khaki'),
    ], [
        PN(0.00, 1.00, 'yuni_patchwork', 'sand', 'dunesand', 0.22, down=upper_h),
        PN(0.35, 0.65, 'yuni_brigandine_vest', 'dunesand', 'drab', 0.16),
    ], fabric='cloth.cotton.coarse')
    poncho_p = P('dunesand', 0.04, [
        B('bottom', 0.0, 0.06, 'trencadis', 'yuniyellow', 'saddle', 0.045),
        B('top', 0.0, 0.03, 'solid', 'khaki'),
    ], [
        PN(0.0, 1.0, 'yuni_patchwork', 'sand', 'dunesand', 0.24),
    ], fabric='cloth.weave.burlap')

    trunk1 = torso_tube(gid_t1 + '_coat', core.TOP - 0.004, core.KNEE - 0.05, 0.023, coat1_p, n=46, rows=22,
                        hang_from=core.WAIST - 0.02, flare=0.076, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    slvs1 = tapered_sleeves(gid_t1, 'wrist', 0.017, coat1_p, ease_end=0.0088, rows=12, n=24)
    pre_expand_trunk_for_sleeves(trunk1, slvs1)
    col1 = stand_collar(gid_t1 + '_cowl', poncho_p, high=0.042)
    capelet1 = proud_collar_capelet(gid_t1 + '_poncho_mantle', 0.114, poncho_p, [trunk1], drop=0.076, scallop=0.02)
    sash1 = proud_crossed_sash(gid_t1 + '_harness', strap_p, [trunk1, capelet1], width=0.050, clearance=0.0118)
    belt1_parts = proud_pouch_belt(gid_t1, strap_p, pouch_p, [trunk1, sash1], clearance=0.0096)

    p_bcn1, d_bcn1 = snap_on_part([trunk1, capelet1, sash1], chest_front(core.CHEST + 0.015, 0.042), out_push=0.007)
    bcn1 = rosette(gid_t1 + '_chest_beacon', p_bcn1, d_bcn1, left, 0.028,
                   P('amber', 0.01, [B('top', 0.0, 0.2, 'solid', 'brass')], fabric='beads.glass'),
                   n=12, thick=0.012)
    bcn1.role = 'trinket'
    bcn1.no_conform = True

    p_wt, d_wt = snap_on_part([trunk1, capelet1, sash1], chest_front(core.CHEST + 0.05, 0.040, x=0.075), out_push=0.008)
    wt = blob(gid_t1 + '_walkie', p_wt, (0.024, 0.018, 0.042),
              P('olive', 0.02, [B('top', 0.0, 0.2, 'solid', 'brass')], fabric='metal.iron'),
              n=10, rows=5, out=d_wt, role='trinket')
    wt.no_conform = True
    wt_ant = horn(gid_t1 + '_walkie_ant', [p_wt + up * 0.016, p_wt + up * 0.125], 0.004, 0.002,
                  P('soot', 0.02, fabric='metal.iron'), n=6, rows=5)
    wt_ant.role = 'trinket'
    wt_ant.no_conform = True

    d_rope = np.array([-0.86, -0.50, 0.0], dtype=np.float64)
    d_rope /= np.linalg.norm(d_rope)
    p_rope, d_r_out = snap_on_part(belt1_parts[0], spine_at(core.WAIST - 0.015) + d_rope * 0.18, out_push=0.012)
    rope = rosette(gid_t1 + '_rope_coil', p_rope, d_r_out, -bk, 0.044,
                   P('oat', 0.04, [B('top', 0.0, 0.2, 'stripes', 'umber', 'oat', 0.02)], fabric='straw.reed.plaited'),
                   n=14, thick=0.018)
    rope.role = 'trinket'
    rope.no_conform = True

    parts_t1 = [trunk1, col1] + slvs1 + [capelet1, sash1] + belt1_parts + [bcn1, wt, wt_ant, rope]
    entries.append(yuni_assemble(gid_t1, 'Yuni Patchwork Poncho & Tactical Scout Rig', 'torso', 'yuni', parts_t1))

    # -------------------------------------------------------------------------------------------------------
    # 2B. yuni_m/f_scout_heavy_cuirass (`10. yuni_tassel_heavy`)
    # -------------------------------------------------------------------------------------------------------
    gid_t2 = f'yuni_{sex}_scout_heavy_cuirass'
    cuir_gamb_p = P('dunesand', 0.04, [
        B('bottom', 0.0, 0.035, 'solid', 'umber'),
        B('bottom', 0.035, 0.085, 'trencadis', 'yuniyellow', 'terracotta', 0.05),
        B('top', 0.0, 0.035, 'solid', 'brass'),
    ], [
        # Single-wall steel-and-tan ballistic plate across upper torso (`down=upper_h`) over quilted gambeson skirt
        PN(0.00, 1.00, 'yuni_ballistic_plate', 'dunesand', 'iron', 0.26, down=upper_h),
        PN(0.00, 1.00, 'yuni_patchwork', 'khaki', 'dunesand', 0.18),
    ], fabric='cloth.quilted.channel')
    mantle2_p = P('terracotta', 0.04, [
        B('bottom', 0.0, 0.055, 'trencadis', 'yuniyellow', 'ochre', 0.045),
        B('top', 0.0, 0.035, 'solid', 'rust'),
    ], [
        PN(0.0, 1.0, 'yuni_patchwork', 'ochre', 'terracotta', 0.24),
    ], fabric='cloth.weave.burlap')

    trunk2 = torso_tube(gid_t2 + '_cuirass_coat', core.TOP - 0.004, core.KNEE - 0.05, 0.023, cuir_gamb_p, n=46, rows=22,
                        hang_from=core.WAIST - 0.02, flare=0.076, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    slvs2 = tapered_sleeves(gid_t2, 'wrist', 0.017, P('dunesand', 0.04, [
        B('bottom', 0.0, 0.04, 'solid', 'umber'),
        B('top', 0.0, 0.04, 'solid', 'terracotta'),
    ], fabric='cloth.quilted.channel'), ease_end=0.0088, rows=12, n=24)
    pre_expand_trunk_for_sleeves(trunk2, slvs2)
    col2 = stand_collar(gid_t2 + '_gorget', mantle2_p, high=0.042)
    mantle2 = proud_collar_capelet(gid_t2 + '_mantle', 0.114, mantle2_p, [trunk2], drop=0.076, scallop=0.02)
    belt2_parts = proud_pouch_belt(gid_t2, strap_p, pouch_p, [trunk2], clearance=0.0096)

    p_trm, d_trm = snap_on_part([trunk2, mantle2], chest_front(core.CHEST + 0.005, 0.038), out_push=0.007)
    trauma = blob(gid_t2 + '_trauma_plate', p_trm, (0.088, 0.018, 0.076),
                  P('steel', 0.02, [B('top', 0.0, 0.2, 'solid', 'brass'), B('bottom', 0.0, 0.2, 'solid', 'leather')], fabric='metal.iron'),
                  n=14, rows=6, out=d_trm, role='trinket')
    trauma.no_conform = True
    p_vl2, _ = snap_on_part([trunk2, mantle2], chest_front(core.CHEST + 0.035, 0.038, x=-0.068), out_push=0.008)
    vial2 = horn(gid_t2 + '_chest_vial', [p_vl2 - up * 0.024, p_vl2 + up * 0.024], 0.013, 0.013,
                 P('cybercyan', 0.01, [B('top', 0.0, 0.2, 'solid', 'brass'), B('bottom', 0.0, 0.2, 'solid', 'brass')], fabric='beads.glass'),
                 n=10, rows=5)
    vial2.role = 'trinket'
    vial2.no_conform = True

    parts_t2 = [trunk2, col2] + slvs2 + [mantle2] + belt2_parts + [trauma, vial2]
    entries.append(yuni_assemble(gid_t2, 'Yuni Heavy Ballistic Cuirass & Terracotta Mantle', 'torso', 'yuni', parts_t2))

    # -------------------------------------------------------------------------------------------------------
    # 2C. yuni_m/f_scout_medic_coat (`11. yuni_field_medic`)
    # -------------------------------------------------------------------------------------------------------
    gid_t3 = f'yuni_{sex}_scout_medic_coat'
    med_coat_p = P('cream', 0.04, [
        B('bottom', 0.0, 0.03, 'solid', 'saffron'),
        B('bottom', 0.03, 0.09, 'trencadis', 'tileblue', 'yuniyellow', 0.05),
        B('top', 0.0, 0.04, 'solid', 'saffron'),
    ], [
        PN(0.00, 0.42, 'yuni_patchwork', 'sand', 'cream', 0.20),
        PN(0.58, 1.00, 'yuni_patchwork', 'sand', 'cream', 0.20),
        PN(0.42, 0.58, 'yuni_brigandine_vest', 'leather', 'drab', 0.18),
    ], fabric='cloth.cotton.coarse')
    saffron_p = P('saffron', 0.04, [
        B('bottom', 0.0, 0.05, 'trencadis', 'yuniyellow', 'ochre', 0.045),
        B('top', 0.0, 0.035, 'solid', 'cream'),
    ], [
        PN(0.0, 1.0, 'yuni_patchwork', 'ochre', 'saffron', 0.22),
    ], fabric='cloth.weave.burlap')
    med_bag_p = P('white', 0.02, [
        B('top', 0.0, 0.03, 'solid', 'leather'),
        B('bottom', 0.0, 0.03, 'solid', 'leather'),
    ], [
        PN(0.08, 0.92, 'yuni_med_cross', 'holyred', 'white', 0.32),
    ], fabric='cloth.cotton.coarse')

    trunk3 = torso_tube(gid_t3 + '_coat', core.TOP - 0.004, core.KNEE - 0.05, 0.023, med_coat_p, n=46, rows=22,
                        hang_from=core.WAIST - 0.02, flare=0.080, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    slvs3 = tapered_sleeves(gid_t3, 'wrist', 0.017, med_coat_p, ease_end=0.0088, rows=12, n=24)
    pre_expand_trunk_for_sleeves(trunk3, slvs3)
    col3 = stand_collar(gid_t3 + '_cowl', saffron_p, high=0.042)
    mantle3 = proud_collar_capelet(gid_t3 + '_mantle', 0.122, saffron_p, [trunk3], drop=0.098, scallop=0.02)
    sash3 = proud_crossed_sash(gid_t3 + '_med_strap', strap_p, [trunk3, mantle3], width=0.050, clearance=0.0118)
    belt3 = proud_belt(gid_t3 + '_belt', core.WAIST - 0.042, core.WAIST + 0.028, strap_p, [trunk3, sash3], clearance=0.0096)

    p_mb, d_mb = snap_on_part([trunk3, mantle3, sash3], chest_front(core.CHEST + 0.015, 0.042, x=-0.042), out_push=0.007)
    med_bcn = rosette(gid_t3 + '_med_beacon', p_mb, d_mb, left, 0.030,
                      P('cybercyan', 0.01, [B('top', 0.0, 0.2, 'solid', 'brass')], fabric='beads.glass'),
                      n=12, thick=0.012)
    med_bcn.role = 'trinket'
    med_bcn.no_conform = True
    med_bags = []
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        d_sat = np.array([sgn * 0.84, -0.54, 0.0], dtype=np.float64)
        d_sat /= np.linalg.norm(d_sat)
        ps, ds = snap_on_part(belt3, spine_at(core.WAIST - 0.015) + d_sat * 0.18, out_push=0.014)
        mbag = blob(f'{gid_t3}_med_satchel_{tag}', ps, (0.058, 0.032, 0.064), med_bag_p, n=12, rows=6, out=ds, role='trinket')
        mbag.no_conform = True
        med_bags.append(mbag)

    parts_t3 = [trunk3, col3] + slvs3 + [mantle3, sash3, belt3, med_bcn] + med_bags
    entries.append(yuni_assemble(gid_t3, 'Yuni Combat-Medic Split Coat & Red-Cross Satchels', 'torso', 'yuni', parts_t3))

    # -------------------------------------------------------------------------------------------------------
    # 2D. yuni_m/f_scout_sash_tunic (`12. yuni_comms_ranger`)
    # -------------------------------------------------------------------------------------------------------
    gid_t4 = f'yuni_{sex}_scout_sash_tunic'
    tunic4_p = P('dunesand', 0.04, [
        B('bottom', 0.0, 0.06, 'trencadis', 'yuniyellow', 'olive', 0.045),
        B('top', 0.0, 0.04, 'solid', 'sage'),
    ], [
        PN(0.0, 1.0, 'yuni_patchwork', 'sage', 'dunesand', 0.22),
    ], fabric='cloth.weave.burlap')
    sash_kilt_p = P('slateblue', 0.03, [
        B('bottom', 0.0, 0.05, 'fret', 'gold', 'indigo', 0.035),
        B('top', 0.0, 0.03, 'solid', 'gold'),
    ], [
        PN(0.0, 1.0, 'yuni_indigo_sash', 'gold', 'slateblue', 0.26),
    ], fabric='cloth.weave.twill')
    sage_yoke_p = P('sage', 0.04, [
        B('bottom', 0.0, 0.04, 'trencadis', 'yuniyellow', 'dunesand', 0.04),
        B('top', 0.0, 0.03, 'solid', 'dunesand'),
    ], fabric='cloth.weave.burlap')

    trunk4 = torso_tube(gid_t4 + '_tunic', core.TOP - 0.004, core.KNEE - 0.05, 0.023, tunic4_p, n=46, rows=22,
                        hang_from=core.WAIST - 0.02, flare=0.076, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    slvs4 = tapered_sleeves(gid_t4, 'wrist', 0.017, tunic4_p, ease_end=0.0088, rows=12, n=24)
    pre_expand_trunk_for_sleeves(trunk4, slvs4)
    col4 = stand_collar(gid_t4 + '_collar', sage_yoke_p, high=0.040)
    yoke4 = proud_collar_capelet(gid_t4 + '_yoke', 0.116, sage_yoke_p, [trunk4], drop=0.090)
    sash4 = proud_crossed_sash(gid_t4 + '_crossbelt', strap_p, [trunk4, yoke4], width=0.050, clearance=0.0118)
    # Closed 3D front & rear hanging sash panels (`+13.2 mm` proud outside `trunk4`, post-cloth barycentric weight lockstep!)
    obi_and_panels = proud_hanging_sash_panels(gid_t4, sash_kilt_p, sash_kilt_p, [trunk4, sash4],
                                               z_end=core.KNEE - 0.005, clearance=0.0132)

    p_vl4, _ = snap_on_part([trunk4, yoke4, sash4], chest_front(core.CHEST + 0.025, 0.040, x=-0.055), out_push=0.008)
    vial4 = horn(gid_t4 + '_vial', [p_vl4 - up * 0.024, p_vl4 + up * 0.024], 0.013, 0.013,
                 P('cybercyan', 0.01, [B('top', 0.0, 0.2, 'solid', 'brass'), B('bottom', 0.0, 0.2, 'solid', 'brass')], fabric='beads.glass'),
                 n=10, rows=5)
    vial4.role = 'trinket'
    vial4.no_conform = True

    d_lan = np.array([-0.86, -0.50, 0.0], dtype=np.float64)
    d_lan /= np.linalg.norm(d_lan)
    p_lan, _ = snap_on_part(obi_and_panels[0], spine_at(core.WAIST - 0.01) + d_lan * 0.18, out_push=0.015)
    lan4 = horn(gid_t4 + '_hip_lantern', [p_lan - up * 0.038, p_lan + up * 0.038], 0.022, 0.020,
                P('amber', 0.01, [B('top', 0.0, 0.2, 'solid', 'brass'), B('bottom', 0.0, 0.2, 'solid', 'brass')], fabric='beads.glass'),
                n=10, rows=6)
    lan4.role = 'trinket'
    lan4.no_conform = True

    parts_t4 = [trunk4, col4] + slvs4 + [yoke4, sash4] + obi_and_panels + [vial4, lan4]
    entries.append(yuni_assemble(gid_t4, 'Yuni Ranger Tunic & Indigo-Gold Striped Sash-Kilt', 'torso', 'yuni', parts_t4))

    # -------------------------------------------------------------------------------------------------------
    # 2E. yuni_m/f_scout_greatcloak (`13. yuni_desert_elder`)
    # -------------------------------------------------------------------------------------------------------
    gid_t5 = f'yuni_{sex}_scout_greatcloak'
    gcloak_robe_p = P('dunesand', 0.04, [
        B('bottom', 0.0, 0.085, 'trencadis', 'yuniyellow', 'slateblue', 0.05),
        B('top', 0.0, 0.04, 'solid', 'sage'),
    ], [
        # Single-wall open-front greatcloak revealing dark multi-pouch brigandine vest (`0.43..0.57`)
        # flanked by vertical slate-indigo & gold border lapels (`0.35..0.43`, `0.57..0.65`)
        PN(0.43, 0.57, 'yuni_brigandine_vest', 'leather', 'charcoal', 0.24),
        PN(0.35, 0.43, 'yuni_indigo_sash', 'gold', 'slateblue', 0.24),
        PN(0.57, 0.65, 'yuni_indigo_sash', 'gold', 'slateblue', 0.24),
        PN(0.00, 0.35, 'yuni_patchwork', 'sand', 'dunesand', 0.22),
        PN(0.65, 1.00, 'yuni_patchwork', 'sand', 'dunesand', 0.22),
    ], fabric='cloth.weave.burlap')
    cowl5_p = P('sage', 0.04, [
        B('bottom', 0.0, 0.045, 'trencadis', 'yuniyellow', 'slateblue', 0.045),
        B('top', 0.0, 0.03, 'solid', 'dunesand'),
    ], [
        PN(0.0, 1.0, 'yuni_patchwork', 'dunesand', 'sage', 0.18),
    ], fabric='cloth.weave.burlap')

    trunk5 = torso_tube(gid_t5 + '_greatcloak', core.TOP - 0.004, core.ANKLE + 0.05, 0.023, gcloak_robe_p, n=48, rows=26,
                        hang_from=core.WAIST - 0.02, hang_side=core.WAIST, flare=0.115,
                        group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    slvs5 = tapered_sleeves(gid_t5, 'wrist', 0.017, P('dunesand', 0.04, [
        B('bottom', 0.0, 0.06, 'trencadis', 'yuniyellow', 'slateblue', 0.045),
    ], fabric='cloth.weave.burlap'), ease_end=0.0088, rows=12, n=24)
    pre_expand_trunk_for_sleeves(trunk5, slvs5)
    col5 = stand_collar(gid_t5 + '_cowl', cowl5_p, high=0.042)
    yoke5 = proud_collar_capelet(gid_t5 + '_cloak_yoke', 0.122, cowl5_p, [trunk5], drop=0.098, scallop=0.025)
    belt5_parts = proud_pouch_belt(gid_t5, strap_p, pouch_p, [trunk5], clearance=0.0096)

    parts_t5 = [trunk5, col5] + slvs5 + [yoke5] + belt5_parts
    entries.append(yuni_assemble(gid_t5, 'Yuni Border-Striped Desert Greatcloak & Brigandine', 'torso', 'yuni', parts_t5))

    # =======================================================================================================
    # 3. FIVE DORSAL BACKPACKS & CAPES (`slot: 'back'`, ZERO ANTERIOR `pack_straps`)
    # =======================================================================================================
    angs_pk = np.linspace(0, 2 * math.pi, 24, endpoint=False)

    # 3A. yuni_m/f_scout_radio_pack (`13. yuni_desert_elder`)
    gid_b1 = f'yuni_{sex}_scout_radio_pack'
    radio_p = P('olive', 0.03, [
        B('top', 0.0, 0.05, 'solid', 'brass'),
        B('bottom', 0.0, 0.05, 'solid', 'iron'),
    ], [
        PN(0.18, 0.82, 'yuni_radio_face', 'cybercyan', 'olive', 0.28),
    ], fabric='metal.iron')
    bp1, dpad1 = dorsal_pad(gid_b1, strap_p, z_offset=-0.015, size=(0.21, 0.040, 0.25), clearance=0.055)
    pack_ctr1 = bp1 + bk * 0.062
    r_rows = []
    for z_f, sc_xy in ((0.140, 0.04), (0.135, 0.94), (0.065, 1.0), (-0.065, 1.0), (-0.125, 0.94), (-0.130, 0.04)):
        row_p = []
        for an in angs_pk:
            cs, sn = math.cos(an), math.sin(an)
            sq_x = np.sign(sn) * (abs(sn) ** 0.52) * 0.114 * sc_xy
            sq_y = np.sign(cs) * (abs(cs) ** 0.52) * 0.052 * sc_xy
            row_p.append(pack_ctr1 + left * sq_x + bk * sq_y + up * z_f)
        r_rows.append(row_p)
    box1 = Part(gid_b1 + '_transceiver_box', np.array(r_rows), True, ['body'] * len(r_rows), radio_p, rigid_joint='Spine2')
    scr1 = blob(gid_b1 + '_crt_screen', pack_ctr1 + bk * 0.052 + left * 0.024 + up * 0.040, (0.046, 0.015, 0.036),
                P('cybercyan', 0.01, [B('top', 0.0, 0.2, 'solid', 'brass'), B('bottom', 0.0, 0.2, 'solid', 'soot')], fabric='beads.glass'),
                n=12, rows=5, out=bk, rigid_joint='Spine2')
    dial1 = rosette(gid_b1 + '_tuning_dial', pack_ctr1 + bk * 0.052 - left * 0.052 + up * 0.040, bk, left, 0.020,
                    P('brass', 0.02, [B('top', 0.0, 0.2, 'solid', 'soot')], fabric='metal.bronze'),
                    n=10, thick=0.012, rigid_joint='Spine2')
    low1 = blob(gid_b1 + '_lower_pouch', pack_ctr1 + bk * 0.018 - up * 0.142, (0.100, 0.044, 0.044),
                P('dunesand', 0.04, [B('top', 0.0, 0.2, 'solid', 'leather')], fabric='cloth.cotton.coarse'),
                n=12, rows=6, out=bk, rigid_joint='Spine2')
    ant1_pts = [pack_ctr1 - left * 0.088 + up * (0.125 + 0.26 * t) for t in np.linspace(0, 1, 6)]
    ant1 = horn(gid_b1 + '_whip_antenna', ant1_pts, 0.0085, 0.0025,
                P('brass', 0.02, [B('bottom', 0.0, 0.2, 'solid', 'soot')], fabric='metal.bronze'),
                n=8, rows=6, rigid_joint='Spine2')
    entries.append(yuni_assemble(gid_b1, 'Yuni Field Transceiver Radio Backpack', 'back', 'yuni',
                                 mark_rigid_dorsal([dpad1, box1, scr1, dial1, low1, ant1])))

    # 3B. yuni_m/f_scout_canister_pack (`12. yuni_comms_ranger`)
    gid_b2 = f'yuni_{sex}_scout_canister_pack'
    frame_p = P('drab', 0.03, [
        B('top', 0.0, 0.05, 'solid', 'brass'),
        B('bottom', 0.0, 0.05, 'solid', 'leather'),
    ], [
        PN(0.15, 0.85, 'yuni_ballistic_plate', 'brass', 'drab', 0.20),
    ], fabric='metal.iron')
    bp2, dpad2 = dorsal_pad(gid_b2, strap_p, z_offset=-0.015, size=(0.20, 0.040, 0.25), clearance=0.055)
    pack_ctr2 = bp2 + bk * 0.060
    c_rows = []
    for z_f, sc_xy in ((0.145, 0.04), (0.140, 0.92), (0.068, 1.0), (-0.072, 1.0), (-0.140, 0.92), (-0.145, 0.04)):
        row_p = []
        for an in angs_pk:
            cs, sn = math.cos(an), math.sin(an)
            sq_x = np.sign(sn) * (abs(sn) ** 0.55) * 0.110 * sc_xy
            sq_y = np.sign(cs) * (abs(cs) ** 0.55) * 0.050 * sc_xy
            row_p.append(pack_ctr2 + left * sq_x + bk * sq_y + up * z_f)
        c_rows.append(row_p)
    box2 = Part(gid_b2 + '_frame_box', np.array(c_rows), True, ['body'] * len(c_rows), frame_p, rigid_joint='Spine2')
    can_ctr = pack_ctr2 + bk * 0.050 + up * 0.008
    can_pts = [can_ctr + up * z_c for z_c in np.linspace(-0.100, 0.100, 7)]
    can_p = P('amber', 0.01, [
        B('top', 0.0, 0.04, 'solid', 'brass'),
        B('bottom', 0.0, 0.04, 'solid', 'brass'),
    ], [
        PN(0.20, 0.80, 'stripes', 'yuniyellow', 'amber', 0.03),
    ], fabric='beads.glass')
    parts_b2 = [dpad2, box2, horn(gid_b2 + '_amber_condenser', can_pts, 0.042, 0.042, can_p, n=14, rows=7, rigid_joint='Spine2')]
    for z_cap, tag in ((0.104, 'top'), (-0.104, 'bot')):
        parts_b2.append(rosette(f'{gid_b2}_cap_{tag}', can_ctr + up * z_cap, up if z_cap > 0 else -up, left, 0.044,
                                P('brass', 0.02, fabric='metal.bronze'), n=14, thick=0.016, rigid_joint='Spine2'))
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        sc_pts = [pack_ctr2 + left * (sgn * 0.118) + bk * 0.010 + up * z_s for z_s in np.linspace(-0.105, 0.105, 6)]
        parts_b2.append(horn(f'{gid_b2}_side_cyl_{tag}', sc_pts, 0.026, 0.024,
                             P('olive', 0.02, [B('top', 0.0, 0.2, 'solid', 'brass'), B('bottom', 0.0, 0.2, 'solid', 'brass')], fabric='metal.iron'),
                             n=10, rows=6, rigid_joint='Spine2'))
    entries.append(yuni_assemble(gid_b2, 'Yuni Pressurized Amber-Condenser Backpack', 'back', 'yuni', mark_rigid_dorsal(parts_b2)))

    # 3C. yuni_m/f_scout_medic_pack (`11. yuni_field_medic`)
    gid_b3 = f'yuni_{sex}_scout_medic_pack'
    ruck_p = P('khaki', 0.04, [
        B('top', 0.0, 0.05, 'solid', 'leather'),
        B('bottom', 0.0, 0.05, 'solid', 'umber'),
    ], [
        PN(0.18, 0.30, 'stripes', 'brass', 'leather', 0.03),
        PN(0.70, 0.82, 'stripes', 'brass', 'leather', 0.03),
    ], fabric='cloth.cotton.coarse')
    bp3, dpad3 = dorsal_pad(gid_b3, strap_p, z_offset=-0.015, size=(0.21, 0.040, 0.25), clearance=0.055)
    pack_ctr3 = bp3 + bk * 0.062
    m_rows = []
    for z_f, sc_xy in ((0.140, 0.04), (0.135, 0.94), (0.068, 1.0), (-0.075, 1.0), (-0.140, 0.94), (-0.145, 0.04)):
        row_p = []
        for an in angs_pk:
            cs, sn = math.cos(an), math.sin(an)
            sq_x = np.sign(sn) * (abs(sn) ** 0.55) * 0.118 * sc_xy
            sq_y = np.sign(cs) * (abs(cs) ** 0.55) * 0.054 * sc_xy
            row_p.append(pack_ctr3 + left * sq_x + bk * sq_y + up * z_f)
        m_rows.append(row_p)
    ruck3 = Part(gid_b3 + '_rucksack', np.array(m_rows), True, ['body'] * len(m_rows), ruck_p, rigid_joint='Spine2')
    roll_pts = [pack_ctr3 + up * 0.158 + left * x_r for x_r in np.linspace(-0.125, 0.125, 7)]
    bedroll3 = horn(gid_b3 + '_top_bedroll', roll_pts, 0.038, 0.038,
                    P('olive', 0.04, [B('top', 0.0, 0.2, 'solid', 'leather'), B('bottom', 0.0, 0.2, 'solid', 'leather')], fabric='cloth.weave.burlap'),
                    n=12, rows=7, rigid_joint='Spine2')
    medbox3 = blob(gid_b3 + '_med_box', pack_ctr3 + bk * 0.054 - up * 0.012, (0.078, 0.030, 0.078),
                   med_bag_p, n=12, rows=6, out=bk, rigid_joint='Spine2')
    cant3_pts = [pack_ctr3 - left * 0.126 + up * z_c for z_c in np.linspace(-0.075, 0.075, 6)]
    cant3 = horn(gid_b3 + '_side_canteen', cant3_pts, 0.026, 0.024,
                 P('steel', 0.02, [B('top', 0.0, 0.2, 'solid', 'brass'), B('bottom', 0.0, 0.2, 'solid', 'leather')], fabric='metal.iron'),
                 n=10, rows=6, rigid_joint='Spine2')
    entries.append(yuni_assemble(gid_b3, 'Yuni Expedition Medic Rucksack & Bedroll', 'back', 'yuni',
                                 mark_rigid_dorsal([dpad3, ruck3, bedroll3, medbox3, cant3])))

    # 3D. yuni_m/f_scout_tattered_cloak (`09. yuni_outback_scout`, conformed directly over `scout_patch_poncho`!)
    gid_b4 = f'yuni_{sex}_scout_tattered_cloak'
    sniper_p = P('olivegrey', 0.04, [
        B('bottom', 0.0, 0.08, 'trencadis', 'dunesand', 'olive', 0.045),
        B('top', 0.0, 0.05, 'solid', 'sage'),
    ], [
        PN(0.0, 1.0, 'yuni_patchwork', 'dunesand', 'olivegrey', 0.26),
    ], fabric='cloth.weave.burlap')
    cloak4 = proud_rear_cape(gid_b4 + '_main_cloak', core.ANKLE + 0.08, sniper_p, [trunk1, capelet1, sash1, belt1_parts[0]])
    entries.append(yuni_assemble(gid_b4, 'Yuni Tattered Patchwork Sniper Cloak', 'back', 'yuni', [cloak4]))

    # 3E. yuni_m/f_scout_ochre_mantle (`10. yuni_tassel_heavy`, conformed directly over `scout_heavy_cuirass`!)
    gid_b5 = f'yuni_{sex}_scout_ochre_mantle'
    ochre_cape_p = P('saffron', 0.04, [
        B('bottom', 0.0, 0.08, 'trencadis', 'terracotta', 'yuniyellow', 0.045),
        B('top', 0.0, 0.05, 'solid', 'terracotta'),
    ], [
        PN(0.0, 1.0, 'yuni_patchwork', 'terracotta', 'saffron', 0.26),
    ], fabric='cloth.weave.burlap')
    cloak5 = proud_rear_cape(gid_b5 + '_ochre_cape', core.KNEE - 0.04, ochre_cape_p, [trunk2, mantle2, belt2_parts[0]])
    entries.append(yuni_assemble(gid_b5, 'Yuni Saffron-Ochre & Terracotta Desert Mantle', 'back', 'yuni', [cloak5]))

    return entries


# ===========================================================================================================
# 4. SHARED TACTICAL LEGS, BOOTS & GLOVES (`slot: 'legs'`, `slot: 'feet'`, `slot: 'gloves'`)
# ===========================================================================================================
def _build_yuni_shared_gear(sex, body_id):
    set_body(body_id)
    _, _, up, bk, left = head_frame()
    entries = []

    # 4A. yuni_m/f_scout_cargo_pants
    gid_l = f'yuni_{sex}_scout_cargo_pants'
    cargo_p = P('dunesand', 0.04, [
        B('bottom', 0.0, 0.06, 'solid', 'olive'),
        B('top', 0.0, 0.05, 'solid', 'leather'),
    ], [
        PN(0.15, 0.85, 'yuni_patchwork', 'khaki', 'dunesand', 0.18),
    ], fabric='cloth.cotton.coarse')
    parts_l = list(trousers(gid_l, cargo_p, ease=0.015, ease_end=0.010, cuff=core.ANKLE + 0.07))
    kneepad_p = P('khaki', 0.03, [
        B('top', 0.0, 0.2, 'solid', 'umber'),
        B('bottom', 0.0, 0.2, 'solid', 'umber'),
    ], fabric='leather.buckskin')
    satchel_p = P('saddle', 0.03, [
        B('top', 0.0, 0.25, 'solid', 'brass'),
        B('bottom', 0.0, 0.2, 'solid', 'umber'),
    ], fabric='leather.polished')
    for idx_s, (s, sgn) in enumerate((('Left', 1.0), ('Right', -1.0))):
        leg_pt = parts_l[1 + idx_s]
        hip_j, knee_j = J(s + 'UpLeg'), J(s + 'Leg')
        pk, _ = snap_on_part(leg_pt, knee_j - bk * 0.068 + up * 0.008, out_push=0.005)
        kp = rosette(f'{gid_l}_kneepad_{s}', pk, -bk, left, 0.038, kneepad_p, n=12, thick=0.014, rigid_joint=s + 'Leg')
        kp.no_conform = True
        parts_l.append(kp)
        thigh_tgt = 0.56 * hip_j + 0.44 * knee_j + left * (sgn * 0.095) - bk * 0.018
        ps, _ = snap_on_part(leg_pt, thigh_tgt, out_push=0.008)
        ts = blob(f'{gid_l}_thigh_satchel_{s}', ps, (0.028, 0.044, 0.062), satchel_p, n=10, rows=5,
                  out=left * sgn, rigid_joint=s + 'UpLeg')
        ts.no_conform = True
        parts_l.append(ts)
    entries.append(yuni_assemble(gid_l, 'Yuni Tactical Cargo Trousers & Knee-Pads', 'legs', 'yuni', parts_l, legged=True))

    # 4B. yuni_m/f_scout_combat_boots (`footwear.boots` -> full `foot_us` coverage + Gate 7/7B pass)
    gid_f = f'yuni_{sex}_scout_combat_boots'
    boot_p = P('umber', 0.03, [
        B('top', 0.0, 0.08, 'stripes', 'leather', 'dunesand', 0.03),
        B('bottom', 0.0, 0.05, 'solid', 'iron'),
    ], [
        PN(0.25, 0.75, 'stripes', 'brass', 'umber', 0.032),
    ], fabric='leather.buckskin')
    sole_p = P('soot', 0.03, [B('top', 0.0, 0.02, 'solid', 'umber')], fabric='leather.polished')
    parts_f = boots(gid_f, sole_p, boot_p, top=0.48, ease_top=0.024)
    entries.append(yuni_assemble(gid_f, 'Yuni Strapped Desert Ranger Combat Boots', 'feet', 'yuni', parts_f))

    # 4C. yuni_m/f_scout_gloves (`sealed_full_gloves` -> `+7.0 mm` cuff over tapered sleeves)
    gid_g = f'yuni_{sex}_scout_gloves'
    cuff_p = P('leather', 0.03, [
        B('top', 0.0, 0.04, 'solid', 'steel'),
        B('bottom', 0.0, 0.04, 'solid', 'brass'),
    ], [
        PN(0.20, 0.80, 'stripes', 'umber', 'leather', 0.03),
    ], fabric='leather.polished')
    hand_p = P('umber', 0.03, [
        B('top', 0.0, 0.03, 'solid', 'steel'),
        B('bottom', 0.0, 0.03, 'solid', 'leather'),
    ], fabric='leather.polished')
    finger_p = P('buck', 0.03, [
        B('top', 0.0, 0.45, 'solid', 'umber'),
    ], fabric='leather.buckskin')
    parts_g = sealed_full_gloves(gid_g, cuff_p, hand_p, finger_paint=finger_p, f0=0.54, ease=0.017)
    entries.append(yuni_assemble(gid_g, 'Yuni Scout Armored-Wrist Gloves', 'gloves', 'yuni', parts_g))

    return entries


def build_yuni_military_kit():
    """Build all 36 Yuni Scout/Military pieces (male & female) and reset body to `mpfb_male`."""
    kit_entries = []
    for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
        kit_entries.extend(_build_yuni_headgear(sex, body_id))
        kit_entries.extend(_build_yuni_torsos_and_backs(sex, body_id))
        kit_entries.extend(_build_yuni_shared_gear(sex, body_id))
    set_body('mpfb_male')
    return kit_entries


def main():
    from garments.cultures.yuni import build_yuni_manifest
    build_yuni_manifest()


if __name__ == '__main__':
    main()
