"""The Timpar-Kuran ("Timber-Clans") of the Veiled Mountains Wardrobe Kit (`timpar_kuran`).

Grounded in `LORE.md` §6.25 (`The Utari-Kuran Complex`), `kits/timpar-kuran/PLAN.md`, and
`utari_kuran_wardrobe_scope.md`. Builds all 12 M+F paired tiers (`72` `mpfb_male` `tk_m_*` +
`72` `mpfb_female` `tk_f_*` = `144` pieces) in an untamed 65% Pacific-Northwest / Tlingit +
35% Rainforest Jomon / Ainu synthesis (zero Pictish tartan, woad, or torcs):

Weighted Societal, Hearth, Smuggler & Raider Tiers (`sum = 1.00`):
  1. `mist_forager`             (`0.14`) — Cloud-Fern & Salmonberry Gatherer
  2. `salmon_weir_fisher`       (`0.14`) — U-Valley Salmon-Weir & Cise Fisher
  3. `cypress_totem_carver`     (`0.11`) — Timpar-Cise Plank & Totem-Mouth Adze Carver
  4. `veil_elk_hunter`          (`0.13`) — Moss-Glade Veil-Elk & Bear-Track Archer
  5. `veilpass_mist_raider`     (`0.10`) — Veilpass Whiteout Caravan Ambusher
  6. `clack_slat_foot`          (`0.11`) — Chasi-Noow Red-Cypress Clack-Armour Heavy Foot
  7. `noow_slat_champion`       (`0.08`) — Chasi-Noow Snarling-Casque Heavy Slat Champion
  8. `contraband_factor`        (`0.07`) — Cousin-Fence Smuggler of Stolen Eternian Porcelain & Tea
  9. `iomante_kamuy_shaman`     (`0.06`) — Iomante Bear-Rite & Inau Spirit-Caller
 10. `plank_house_headman`      (`0.06`) — Timpar-Cise House-Frontal Crest Master

Flagship PC & Important NPC Tiers (`share = 0.00`):
 11. `pc_kanopi_reiver`         (`0.00`) — Oculus of Kanopi Mist-Stalker (`pc`)
 12. `hero_stormbird_warleader` (`0.00`) — Unconquered Chasi-Noow Warleader (`important_npc`)

Run standalone in manifest-only mode (does NOT touch shared kit.json or peoples.json):
    python -u tools/garments/cultures/timpar_kuran.py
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
    surface_out, chest_front, assemble_garment,
)
from garments.paint import P, B, PN, C, WOOL, leathery
from garments.types.torso import (
    torso_tube, stand_collar, collar_disc, cape, band, pauldron,
)
from garments.types.armor import cuirass_plate
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots, sandal
from garments.types.headgear import (
    head_landmarks_exact, head_rings, sculpted_faceplate, brim, conical_hat, horn,
)
from garments.types.accoutrements import (
    blob, tube, rosette,
)

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# 1. CANONICAL TIMPAR-KURAN PALETTE (`tk_*` linear RGB) & REAL `timpar/formline-crest` + `tk_*` MOTIFS
# ===========================================================================================================
TK_COLORS = {
    'tk_lignite':       (0.008, 0.009, 0.011),  # #141619 Veiled-Mountain lignite/charcoal primary formline
    'tk_cinnabar':      (0.465, 0.028, 0.015),  # #b63124 Cinnabar / falu red secondary formline
    'tk_verdigris':     (0.016, 0.165, 0.155),  # #1f6e6c Celadonite-verdigris tertiary fill
    'tk_verdigris_hi':  (0.032, 0.310, 0.255),  # #2e9488 Bright copper-verdigris highlight
    'tk_nephrite':      (0.024, 0.360, 0.195),  # Wide-open emerald-nephrite inlaid beast eye
    'tk_veilcedar':     (0.435, 0.185, 0.066),  # #b27a4c Split veilcedar red-cypress heartwood
    'tk_veilcedar_dk':  (0.150, 0.050, 0.018),  # #6e4226 Smoked & oiled dark red-cypress
    'tk_yellow_bark':   (0.620, 0.470, 0.235),  # Shredded yellow-cedar & Sitka-spruce-root basketry
    'tk_attus_hemp':    (0.540, 0.435, 0.300),  # Retted mountain-elm attus inner-bark cloth
    'tk_attus_indigo':  (0.022, 0.038, 0.088),  # Dark rainforest indigo attus weave
    'tk_goat_wool':     (0.885, 0.855, 0.770),  # Mountain-goat Chilkat wool cream-white
    'tk_weld_gold':     (0.660, 0.365, 0.045),  # Wolf-moss Chilkat yellow dye
    'tk_inau_white':    (0.910, 0.890, 0.835),  # Shaved valley-willow inau spirit-wand curls
    'tk_kaen_clay':     (0.485, 0.195, 0.095),  # Cord-marked Jomon kaen-doki terracotta
    'tk_copper':        (0.640, 0.295, 0.135),  # Cold-hammered native Veiled-Mountain tinaa copper
    'tk_kanopi_alloy':  (0.790, 0.815, 0.835),  # Salvaged Kanopi titanium-ceramic arcology plate
    'tk_loot_celadon':  (0.460, 0.640, 0.520),  # Hijacked Veilpass Eternian celadon silk/porcelain
    'tk_loot_bronze':   (0.550, 0.380, 0.165),  # Looted Eternian ancestor-mask bronze
    'tk_kamuy_fur':     (0.115, 0.075, 0.048),  # Dark Kim-un-kamuy mountain-bear pelt
    'tk_elk_cream':     (0.740, 0.615, 0.395),  # Smoked cream/buff elk-hide war-coat
    'tk_rawhide_yoke':  (0.815, 0.725, 0.515),  # Pale rawhide upper-chest slat suspension yoke
    'tk_otter_tooth':   (0.925, 0.905, 0.840),  # White sea-otter-tooth & opercula collar inlays
    'tk_bristle_dark':  (0.014, 0.012, 0.012),  # Dark bear-bristle & sea-lion whisker crown brush
}

_PAT_DIR = REPO_ROOT / 'core' / 'materials' / 'patterns' / 'timpar'
_TK_TEX_DIRS = {
    'formline_a': _PAT_DIR / 'formline-crest',
    'formline_b': _PAT_DIR / 'formline-crest.b',
}
_TK_TEX_CACHE = {}

TK_CUSTOM_MOTIFS = {
    'tk_formline_crest',
    'tk_formline_slats',
    'tk_chilkat_crest',
    'tk_moreu_spiral',
    'tk_cypress_bark',
    'tk_inau_curls',
    'tk_stolen_celadon',
    'tk_collar_teeth_formline',
    'tk_bared_teeth',
    'tk_vertical_slat_cuirass',
    'tk_elk_formline_hide',
}


def _load_tk_tex(key, W, H, fg, bg, blend=0.28):
    """Sample `core/materials/patterns/timpar/formline-crest{,.b}/albedo.{png,jpg,webp}` in linear RGB."""
    if key not in _TK_TEX_CACHE:
        arr = None
        d_path = _TK_TEX_DIRS.get(key)
        if d_path is not None:
            for ext in ('albedo.png', 'albedo.jpg', 'albedo.webp'):
                cand = d_path / ext
                if cand.exists():
                    rp = paint_mod._resolve_lfs(cand)
                    if rp.exists() and rp.stat().st_size > 500:
                        try:
                            px = np.asarray(Image.open(rp).convert('RGB'), dtype=np.float32) / 255.0
                            arr = np.power(np.clip(px, 0.0, 1.0), 2.2)
                            break
                        except Exception:
                            arr = None
        _TK_TEX_CACHE[key] = arr
    src = _TK_TEX_CACHE[key]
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


def _tk_custom_motif(style, w, h, fg, bg, aspect=1.0):
    base = style.split(':')[0]
    H, W = max(int(h), 1), max(int(w), 1)
    img = np.empty((H, W, 3), dtype=np.float64)
    img[:] = bg
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / W
    v = (yy + 0.5) / H
    fg_a = np.asarray(fg, dtype=np.float64)
    bg_a = np.asarray(bg, dtype=np.float64)

    if base == 'tk_formline_crest':
        # Salmon-egg-tempera primary black ovoids, cinnabar U-forms, verdigris split-Us & wide-open nephrite eyes
        nx = max(1.0, round(2.0 * max(aspect, 0.6)))
        cu = ((u * nx) % 1.0) - 0.5
        cv = v - 0.5
        ovoid_out = ((cu / 0.36) ** 2 + (cv / 0.28) ** 2) < 1.0
        ovoid_in = ((cu / 0.24) ** 2 + (cv / 0.17) ** 2) < 1.0
        iris_ring = (cu ** 2 + (cv * 1.15) ** 2) < (0.115 ** 2)
        pupil_open = (cu ** 2 + (cv * 1.15) ** 2) < (0.068 ** 2)
        split_u = (np.abs(cu) > 0.36) & (np.abs(cu) < 0.46) & (np.abs(cv) < 0.34)
        img[split_u] = C['tk_verdigris']
        img[ovoid_out] = C['tk_lignite']
        img[ovoid_in] = fg_a
        img[iris_ring] = C['tk_copper']
        img[pupil_open] = C['tk_nephrite']
        tex = _load_tk_tex('formline_a', W, H, fg_a, bg_a, blend=0.25)
        img = 0.42 * img + 0.58 * tex

    elif base == 'tk_formline_slats':
        # Twined red-cypress rod-and-slat clack armour painted with wide-eyed Bear/Storm-Bird crest
        tex = _load_tk_tex('formline_b', W, H, fg_a, bg_a, blend=0.24)
        ny = max(4.0, round(7.0 / max(aspect, 0.5)))
        nx = max(10.0, round(22.0 * max(aspect, 0.5)))
        slat_gap = ((u * nx) % 1.0) < 0.11
        twine_row = np.abs(((v * ny) % 1.0) - 0.5) < 0.08
        img[:] = tex
        img[slat_gap] = C['tk_lignite']
        img[twine_row] = C['tk_yellow_bark']

    elif base == 'tk_chilkat_crest':
        # Mountain-goat-wool & yellow-cedar Chilkat crest weave bordered with weld-gold & verdigris
        tex = _load_tk_tex('formline_a', W, H, fg_a, bg_a, blend=0.30)
        nx = max(2.0, round(3.0 * max(aspect, 0.6)))
        cu = ((u * nx) % 1.0) - 0.5
        cv = v - 0.5
        panel_box = (np.abs(cu) < 0.42) & (np.abs(cv) < 0.38)
        inner_ov = ((cu / 0.28) ** 2 + (cv / 0.20) ** 2) < 1.0
        eye_open = (cu ** 2 + cv ** 2) < (0.095 ** 2)
        border = (v < 0.09) | (v > 0.91) | (np.abs(cu) > 0.45)
        img[:] = bg_a
        img[panel_box] = C['tk_goat_wool']
        img[inner_ov] = C['tk_verdigris_hi']
        img[eye_open] = C['tk_weld_gold']
        img[border] = C['tk_lignite']
        img = 0.50 * img + 0.50 * tex

    elif base == 'tk_moreu_spiral':
        # Rainforest Ainu moreu (whorl-spiral) & ayus (thorn-bracket) applique border on attus bark-cloth
        nx = max(2.0, round(3.6 * max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v - 0.5) * 2.0
        rail = (np.abs(gv) > 0.76) & (np.abs(gv) < 0.90)
        r1 = np.hypot(gu - 0.42, gv)
        r2 = np.hypot(gu + 0.42, gv)
        th1 = np.arctan2(gv, gu - 0.42)
        th2 = np.arctan2(gv, gu + 0.42)
        sp1 = (r1 < 0.54) & (np.abs((r1 * 4.4 + th1 / (2.0 * math.pi)) % 1.0 - 0.5) < 0.17)
        sp2 = (r2 < 0.54) & (np.abs((r2 * 4.4 - th2 / (2.0 * math.pi)) % 1.0 - 0.5) < 0.17)
        ayus = (np.abs(np.abs(gu) + np.abs(gv) * 0.84 - 0.56) < 0.10) | ((np.abs(gu) < 0.09) & (np.abs(gv) < 0.62))
        img[rail | sp1 | sp2 | ayus] = fg_a
        thorn_eye = (r1 < 0.13) | (r2 < 0.13)
        img[thorn_eye] = C['tk_cinnabar']

    elif base == 'tk_cypress_bark':
        # Beaten vertical veilcedar & yellow-cedar bark strands twined horizontally with spruce-root cord
        fib = 0.83 + 0.17 * np.sin(u * 2.0 * math.pi * 30.0 + 0.55 * np.sin(v * 19.0))
        twine = ((v * 8.0) % 1.0) < 0.10
        img[:] = bg_a[None, None, :] * fib[:, :, None]
        img[twine] = fg_a

    elif base == 'tk_inau_curls':
        # Shaved white willow inau spirit-wand curls + cord-impressed Jomon kaen-doki flame spirals
        nx = max(3.0, round(5.0 * max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v - 0.5) * 2.0
        stem = (np.abs(gu) < 0.10) & (gv > -0.75) & (gv < 0.85)
        curl_l = np.abs(np.hypot(gu + 0.34, gv - 0.10) - 0.28) < 0.085
        curl_r = np.abs(np.hypot(gu - 0.34, gv + 0.16) - 0.28) < 0.085
        cord = 0.90 + 0.10 * np.sin((u + v) * 2.0 * math.pi * 18.0)
        img[:] = bg_a[None, None, :] * cord[:, :, None]
        img[stem | curl_l | curl_r] = C['tk_inau_white']
        flame_rim = (v < 0.12) & (np.cos(u * nx * 2.0 * math.pi) > 0.1)
        img[flame_rim] = fg_a

    elif base == 'tk_stolen_celadon':
        # Hijacked Veilpass Eternian celadon geometric brocade cross-slashed with cinnabar war-paint
        nx = max(3.0, round(5.0 * max(aspect, 0.5)))
        ny = max(2.0, round(3.0 / max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = ((v * ny) % 1.0 - 0.5) * 2.0
        fret = (np.maximum(np.abs(gu), np.abs(gv)) > 0.66) & (np.maximum(np.abs(gu), np.abs(gv)) < 0.84)
        crackle = np.abs(np.sin(u * 21.0 + np.cos(v * 17.0) * 1.6)) < 0.07
        war_slash = np.abs((u - 0.5) * 1.4 - (v - 0.5)) < 0.055
        img[:] = bg_a
        img[crackle] = bg_a * 0.72
        img[fret] = fg_a
        img[war_slash] = C['tk_cinnabar']

    elif base == 'tk_collar_teeth_formline':
        # Cylindrical bentwood battle-collar (Kaa X'eix'i): top & bottom white sea-otter-tooth dentate rims
        # framing bold black/cinnabar/verdigris/weld-gold formline ovoids on dark oiled hardwood
        tex = _load_tk_tex('formline_a', W, H, fg_a, bg_a, blend=0.30)
        img[:] = 0.55 * bg_a + 0.45 * tex
        nx_ov = max(2.0, round(3.0 * max(aspect, 0.6)))
        cu = ((u * nx_ov) % 1.0) - 0.5
        cv = (np.clip((v - 0.16) / 0.68, 0.0, 1.0) - 0.5) * 2.0
        in_mid = (v >= 0.16) & (v <= 0.84)
        ov_blk = in_mid & (((cu / 0.38) ** 2 + (cv / 0.68) ** 2) < 1.0)
        ov_red = in_mid & (((cu / 0.28) ** 2 + (cv / 0.48) ** 2) < 1.0)
        ov_wht = in_mid & (((cu / 0.17) ** 2 + (cv / 0.28) ** 2) < 1.0)
        ov_pup = in_mid & ((cu ** 2 + (cv * 0.65) ** 2) < (0.085 ** 2))
        img[ov_blk] = C['tk_lignite']
        img[ov_red] = C['tk_cinnabar']
        img[ov_wht] = C['tk_otter_tooth']
        img[ov_pup] = C['tk_lignite']
        guard_cinn = ((v >= 0.12) & (v < 0.16)) | ((v > 0.84) & (v <= 0.88))
        img[guard_cinn] = C['tk_cinnabar']
        tooth_band = (v < 0.12) | (v > 0.88)
        tooth_slot = ((u * 28.0) % 1.0) < 0.18
        img[tooth_band] = C['tk_otter_tooth']
        img[tooth_band & tooth_slot] = C['tk_lignite']

    elif base == 'tk_bared_teeth':
        # Arched snarling monster/bear war-casque jaws: cinnabar-orange lips & twin rows of gleaming white teeth
        lip_outer = (v < 0.18) | (v > 0.82) | (u < 0.06) | (u > 0.94)
        teeth_zone = (~lip_outer)
        cleft_h = np.abs(v - 0.50) < 0.075
        tooth_gap = ((u * 14.0) % 1.0) < 0.17
        img[:] = C['tk_lignite']
        img[teeth_zone] = C['tk_otter_tooth']
        img[teeth_zone & (cleft_h | tooth_gap)] = C['tk_lignite']
        img[lip_outer] = C['tk_cinnabar']

    elif base == 'tk_vertical_slat_cuirass':
        # Heavy vertical-slat hardwood cuirass: 32 vertical wooden rods, 3 dark spruce-root twining bands,
        # pale rawhide upper-chest suspension yoke, central painted formline crest & cinnabar V-apron hem
        tex = _load_tk_tex('formline_b', W, H, fg_a, bg_a, blend=0.35)
        n_slats = 32.0
        su = (u * n_slats) % 1.0
        slat_shade = 0.78 + 0.28 * np.sin(math.pi * su)
        slat_groove = (su < 0.11) | (su > 0.93)
        img[:] = bg_a[None, None, :] * slat_shade[:, :, None]
        # Front arc centered around u ~ 0.50 in torso_tube UV unwrap (an=pi -> u=0.5)
        du_front = np.abs(u - 0.50)
        yoke = (v < 0.17) & (du_front < 0.21)
        img[yoke] = np.asarray(C['tk_rawhide_yoke'])[None, :] * (0.90 + 0.10 * np.sin(u[yoke] * 40.0))[:, None]
        crest_box = (v >= 0.24) & (v <= 0.66) & (du_front < 0.15)
        img[crest_box] = tex[crest_box]
        cu_c = (u - 0.50) / 0.15
        cv_c = (v - 0.45) / 0.21
        ov_b = crest_box & ((cu_c ** 2 + cv_c ** 2) < 0.82)
        ov_r = crest_box & ((cu_c ** 2 + cv_c ** 2) < 0.48)
        ov_w = crest_box & ((cu_c ** 2 + cv_c ** 2) < 0.22)
        ov_p = crest_box & ((cu_c ** 2 + cv_c ** 2) < 0.07)
        img[ov_b] = C['tk_lignite']
        img[ov_r] = C['tk_cinnabar']
        img[ov_w] = C['tk_otter_tooth']
        img[ov_p] = C['tk_lignite']
        hem_orange = (v > 0.83)
        img[hem_orange] = np.asarray(C['tk_cinnabar'])[None, :] * slat_shade[hem_orange, None]
        img[slat_groove & (~yoke)] = C['tk_lignite']
        twine = (np.abs(v - 0.21) < 0.026) | (np.abs(v - 0.52) < 0.026) | (np.abs(v - 0.78) < 0.026)
        img[twine] = np.asarray(C['tk_veilcedar_dk']) * 0.45

    elif base == 'tk_elk_formline_hide':
        # Smoked cream/buff elk-hide war-coat painted with bold black/cinnabar/verdigris formline jaws & ovoids
        grain = 0.93 + 0.07 * np.sin(u * 31.0 + 1.4 * np.cos(v * 23.0))
        img[:] = bg_a[None, None, :] * grain[:, :, None]
        tex = _load_tk_tex('formline_a', W, H, fg_a, bg_a, blend=0.32)
        lower_art = v > 0.52
        nx_h = max(2.0, round(3.0 * max(aspect, 0.5)))
        cu = ((u * nx_h) % 1.0) - 0.5
        cv = (np.clip((v - 0.52) / 0.48, 0.0, 1.0) - 0.5) * 2.0
        jaw_out = lower_art & (((cu / 0.40) ** 2 + (cv / 0.70) ** 2) < 1.0)
        jaw_teal = lower_art & (((cu / 0.31) ** 2 + (cv / 0.52) ** 2) < 1.0)
        jaw_red = lower_art & (((cu / 0.22) ** 2 + (cv / 0.34) ** 2) < 1.0)
        jaw_teeth = lower_art & (np.abs(cu) < 0.16) & (np.abs(cv) < 0.18) & (((u * nx_h * 18.0) % 1.0) > 0.22)
        img[jaw_out] = C['tk_lignite']
        img[jaw_teal] = C['tk_verdigris_hi']
        img[jaw_red] = C['tk_cinnabar']
        img[jaw_teeth] = C['tk_otter_tooth']
        img[lower_art] = 0.68 * img[lower_art] + 0.32 * tex[lower_art]

    return np.clip(img, 0.0, 1.0)


@contextmanager
def timpar_motif_scope():
    """Temporarily register `tk_*` palette keys and custom motifs inside `garments.paint` (`Gate 1` clean)."""
    orig_motif = paint_mod.motif
    added = []
    for k, val in TK_COLORS.items():
        if k not in C:
            C[k] = val
            added.append(k)

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(':')[0] if isinstance(style, str) else ''
        if base in TK_CUSTOM_MOTIFS:
            return _tk_custom_motif(style, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        for k in added:
            C.pop(k, None)


def _tk_assemble(gid, label, slot, parts, covers_hair=False, covers_face=False, open_torso=False, legged=False):
    entry = assemble_garment(
        gid, label, slot, 'timpar_kuran', parts,
        covers_hair=covers_hair, covers_face=covers_face,
        open_torso=open_torso, legged=legged,
    )
    entry['made_by'] = 'garments'
    if covers_face:
        entry['covers_face'] = True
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
# 2. LAYER-AUDIT-CLEAN GEOMETRY PRIMITIVES (`garment_layer_audit_runbook.md` COMPLIANT)
# ===========================================================================================================
def _snap_to_part(host_part, target_pt, push=0.002):
    """Snap an ornament anchor to the exact nearest vertex on `host_part` (+push outward) for <=4mm contact."""
    if isinstance(host_part, (list, tuple)):
        P_flat = np.vstack([hp.P.reshape(-1, 3) for hp in host_part if hp is not None])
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


def _tk_sleeves(gid, paint, end='wrist', ease=0.0165, ease_end=0.0082, rows=12, n=28, rmax=0.135):
    """28-col matched tapered sleeves (`ease=0.0165 -> ease_end=0.0082` proximal to wrist; Runbook §2.4)."""
    out = []
    for s in (L, R):
        a_j, e_j, h_j = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
        if end == 'elbow':
            path = [a_j, a_j + (e_j - a_j) * 0.92]
        else:
            path = [a_j, e_j, h_j - (h_j - e_j) * 0.11]
        out.append(limb_tube(
            f'{gid}_sleeve_{s[0]}', None, None, ease, paint, n=n, rows=rows,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=rmax, role='sleeve', side=s[0],
        ))
    return out


def _push_arm_out(part, side, dr=0.011):
    """Push upper-arm pauldron Part radially outward from `Arm -> ForeArm` axis so sleeves never bleed through."""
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


def _proud_shawl(name, width, paint, host_parts, drop=0.098, clearance=0.0104):
    """52-col proud shredded-bark rain-capelet / shaman collar (`role='band'`, medial to acromion, `+10.4 mm` proud)."""
    sh = collar_disc(name, min(float(width), 0.125), paint, drop=min(float(drop), 0.105),
                     rows=9, n=52, scallop=0.024, ease=0.022)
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

    surf = _dense_surface_pts(host_parts) if host_parts else None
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


def _proud_crossed_sash(name, paint, host_parts, width=0.070, clearance=0.0108):
    """64-col proud diagonal trophy sash / quiver baldric (`role='band'`, medial to acromion, `+10.8 mm` proud)."""
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    surf = _dense_surface_pts(host_parts) if host_parts else None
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


def _proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0095):
    """52-col proud waist belt (`role='band'`, `+9.5 mm` proud over single-wall trunk, `.no_conform=True`)."""
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
    b_pt = torso_tube(name, z0, z1, 0.035, paint, n=52, rows=7, hull_from=z0, role='band')
    surf = _dense_surface_pts(host_parts) if host_parts else None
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


def _conform_front_ornament(part, host_parts, clearance=0.0098):
    """Seat chest/belt copper tinaa shield or inverted Eternian trophy mask `+9.8 mm` proud (`<=14 mm` off host)."""
    surf = _dense_surface_pts(host_parts) if host_parts else None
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


def _open_brow_cap(name, paint, f_brow=0.63, f_nape=-0.09, f_top=1.15, ease=0.019, peak=0.0, rows=15, n=40):
    """360-degree closed occipital skullcap/casque bowl (`f_nape = -0.09`, `0 px` `REAR_SCALP_BALD`,
    `f_brow >= max(f_eyes + 0.098, 0.63)` `Gate 2E` clear on M+F)."""
    a, b, up, bk, left, _fn, f_eyes, _fb, _fc, _xe = head_landmarks_exact()
    H = float(np.linalg.norm(b - a))
    f_brow_eff = max(float(f_brow), float(f_eyes) + 0.098, 0.63)
    f_low_eff = min(float(f_nape), -0.085)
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


def _wide_open_beast_eyes(gid, host_part, f_eye=0.73, span_x=0.046):
    """Fierce wide-open copper-rimmed & emerald-nephrite-inlaid beast eyes deliberately mocking Eternia's closed eyes."""
    a, b, up, bk, left = head_frame()
    fwd = -bk
    p_copper = P('tk_copper', 0.02, [B('bottom', 0.0, 0.25, 'solid', 'tk_lignite')], fabric='metal.bronze')
    p_iris = P('tk_nephrite', 0.02, [B('top', 0.0, 0.25, 'solid', 'tk_verdigris_hi')], fabric='shell.nacre')
    out = []
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        tgt = a + (b - a) * f_eye + fwd * 0.105 + left * (sgn * span_x)
        p_anc, _ = _snap_to_part(host_part, tgt, push=0.001)
        nrm = fwd * 0.82 + left * (sgn * 0.57)
        nrm /= np.linalg.norm(nrm)
        rim = rosette(f'{gid}_open_eye_rim_{tag}', p_anc, nrm, up, 0.021, p_copper, n=12, thick=0.006, rigid_joint='Head')
        rim.no_conform = True
        iris = rosette(f'{gid}_open_eye_iris_{tag}', p_anc + nrm * 0.003, nrm, up, 0.013, p_iris, n=12, thick=0.005, rigid_joint='Head')
        iris.no_conform = True
        out.extend([rim, iris])
    return out


def _slatted_battle_collar(gid, wood_paint):
    """Sculpted Tlingit slatted red-cypress battle-collar / visor covering jaws, nose & throat (`covers_face=True`)."""
    vis = sculpted_faceplate(
        f'{gid}_battle_collar', wood_paint,
        f_top=0.66, f_bot=-0.06, ease=0.017, span=0.46, rows=14, cols=25,
        brow_relief=0.014, nose_relief=0.020, cheek_relief=0.012, chin_relief=0.012, jaw_narrow=0.16,
    )
    return vis


def _cylindrical_battle_collar(gid, collar_paint):
    """Historical Tlingit tall cylindrical bentwood face-and-throat battle-collar (*Kaa X'eix'i*) rising from
    clavicle/neck base (`f=-0.14`) straight up to just below the eye line (`f = f_eyes - 0.032`) with sculpted
    top and bottom sea-otter-tooth dentate rims (`closed=True`, `480 > 360` verts, `rigid_joint='Head'`)."""
    a, b, up, bk, left, _fn, f_eyes, _fb, _fc, _xe = head_landmarks_exact()
    rows, n = 12, 40
    f_top = float(f_eyes) - 0.032
    f_bot = -0.14
    fs = np.linspace(f_top, f_bot, rows)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i, f_i in enumerate(fs):
        v = i / float(rows - 1)
        c_pos = a + (b - a) * f_i
        c_ray = a + (b - a) * max(f_i, -0.04)
        # Sculpted top & bottom sea-otter-tooth dentate rim step + slight lower clavicle flare
        rim_bump = 0.0035 if (i in (0, 1, rows - 2, rows - 1)) else 0.0
        bot_flare = 0.0065 * max(0.0, (v - 0.72) / 0.28)
        for j, (an, d) in enumerate(zip(angles, ds)):
            front_w = max(0.0, -math.cos(an))
            r_drum = 0.106 + 0.022 * front_w + rim_bump + bot_flare
            h_hit = first_hit(c_ray, d)
            if h_hit is not None and 0.035 < h_hit < 0.185:
                r_drum = max(r_drum, float(h_hit) + 0.015 + rim_bump)
            # Also sample nose-tip & chin peak across nearby facial slices so cylindrical drum never clips nose tip
            if front_w > 0.35:
                for df_n in (-0.04, 0.0, 0.04, 0.08):
                    hn = first_hit(a + (b - a) * min(max(f_i + df_n, -0.04), float(f_eyes) - 0.01), d)
                    if hn is not None and 0.035 < hn < 0.185:
                        r_drum = max(r_drum, float(hn) + 0.015 + rim_bump)
            Q[i, j] = c_pos + d * r_drum
    pt = Part(f'{gid}_cyl_collar', Q, True, ['body'] * rows, collar_paint, rigid_joint='Head')
    pt.no_conform = True
    return pt


def _recessed_shadow_eyeslit(gid):
    """Recessed matte soot-black inner visor cylinder (`f_eyes - 0.048 .. f_eyes + 0.095`) creating the menacing
    dark horizontal eye-peep gap between the cylindrical battle-collar and overhanging flared casque brim."""
    a, b, up, bk, left, _fn, f_eyes, _fb, _fc, _xe = head_landmarks_exact()
    rows, n = 6, 36
    fs = np.linspace(float(f_eyes) + 0.095, float(f_eyes) - 0.048, rows)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i, f_i in enumerate(fs):
        c_pos = a + (b - a) * f_i
        for j, (an, d) in enumerate(zip(angles, ds)):
            h_hit = first_hit(c_pos, d)
            r_base = (float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.185) else 0.098) + 0.0115
            Q[i, j] = c_pos + d * r_base
    p_shadow = P('tk_lignite', 0.02, fabric='cloth.felt.boiled')
    pt = Part(f'{gid}_shadow_eyeslit', Q, True, ['body'] * rows, p_shadow, rigid_joint='Head')
    pt.no_conform = True
    return pt


def _snarling_flared_casque(gid):
    """Heavy Tlingit flared-brim snarling Bear/Monster war-casque + tall cylindrical sea-otter-tooth battle-collar +
    recessed dark eye-slit + 3D bared white teeth + wide-open white/black eyes + upright flared bristle brush plume."""
    a, b, up, bk, left, _fn, f_eyes, _fb, _fc, _xe = head_landmarks_exact()
    H = float(np.linalg.norm(b - a))
    fwd = -bk

    p_collar = P('tk_veilcedar_dk', 0.04, [
        PN(0.0, 1.0, 'tk_collar_teeth_formline', 'tk_cinnabar', 'tk_veilcedar_dk', 0.24),
    ] if False else [], [
        PN(0.0, 1.0, 'tk_collar_teeth_formline', 'tk_cinnabar', 'tk_veilcedar_dk', 0.24),
    ], fabric='armor.lamellar.horn')
    collar_pt = _cylindrical_battle_collar(gid, p_collar)
    shadow_pt = _recessed_shadow_eyeslit(gid)

    # Upper heavy flared-brim carved hardwood war-casque (`rows=16, n=42` = `672` verts)
    rows, n = 16, 42
    f_low = -0.09
    f_brow_rim = max(float(f_eyes) + 0.068, 0.60)
    f_top = 1.20
    ease_use = 0.021
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    f_rim = np.full(n, f_low, dtype=np.float64)
    half_span = 0.62 * math.pi
    for j, an in enumerate(angles):
        ang_f = abs(an - math.pi)
        if ang_f < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * ang_f / half_span)
            f_rim[j] = f_low + (f_brow_rim - f_low) * (w ** 0.72)

    c_eq = a + (b - a) * 0.58
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        h_eq = first_hit(c_eq, d)
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.098) + ease_use

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u = i / float(rows - 1)
        # Pronounced flared lower bell-brim (`+23 mm` front/sides, `+12 mm` rear) overhanging the eye-slit
        brim_flare = max(0.0, (0.24 - u) / 0.24) ** 1.45
        brow_ridge = math.exp(-((u - 0.52) / 0.11) ** 2)
        for j, (an, d) in enumerate(zip(angles, ds)):
            front_w = max(0.0, -math.cos(an))
            f_ij = float(f_rim[j]) + (f_top - float(f_rim[j])) * u
            c_pos = a + (b - a) * f_ij
            if f_ij <= 0.76:
                c_ray = a + (b - a) * max(f_ij, 0.16)
                h_hit = first_hit(c_ray, d)
                r_ij = (float(h_hit) if (h_hit is not None and 0.045 < h_hit < 0.145) else (r_eq[j] - ease_use)) + ease_use
            else:
                u_top = min(1.0, (f_ij - 0.76) / max(0.08, f_top - 0.76))
                r_ij = r_eq[j] * max(0.05, math.sqrt(max(0.0, 1.0 - u_top ** 1.72)))
                if f_ij <= 0.96:
                    h_hit = first_hit(c_pos, d)
                    if h_hit is not None and 0.020 < h_hit < 0.145:
                        r_ij = max(r_ij, float(h_hit) + ease_use)
            r_ij += brim_flare * (0.012 + 0.012 * front_w) + 0.008 * brow_ridge * (front_w ** 2)
            Q[i, j] = c_pos + d * max(r_ij, 0.005)
    apex = b + up * max(0.034, (f_top - 1.0) * H + 0.012)
    Q[-1] = apex + (Q[-1] - apex) * 0.05

    p_casque = P('tk_veilcedar_dk', 0.04, [
        B('bottom', 0.0, 0.08, 'solid', 'tk_lignite'),
        B('top', 0.0, 0.06, 'solid', 'tk_verdigris_hi'),
    ], [
        PN(0.0, 1.0, 'tk_formline_crest', 'tk_verdigris_hi', 'tk_veilcedar_dk', 0.22),
    ], fabric='armor.lamellar.horn')
    dome_pt = Part(f'{gid}_casque_dome', Q, True, ['body'] * rows, p_casque, rigid_joint='Head')

    # 3D sculpted arched snarling mouth packed with gleaming white carved teeth right above the flared brim
    p_jaws = P('tk_cinnabar', 0.03, [], [
        PN(0.0, 1.0, 'tk_bared_teeth', 'tk_otter_tooth', 'tk_cinnabar', 0.18),
    ], fabric='armor.lamellar.horn')
    p_sn_anc, _ = _snap_to_part(dome_pt, a + (b - a) * (f_brow_rim + 0.15) + fwd * 0.125, push=-0.004)
    jaws_pt = blob(f'{gid}_snarling_jaws', p_sn_anc + fwd * 0.014, (0.098, 0.044, 0.050),
                   p_jaws, n=16, rows=7, out=fwd, rigid_joint='Head')
    # Arch lateral corners downward into the iconic Tlingit snarling grimace
    c_jaw = jaws_pt.P.reshape(-1, 3).mean(axis=0)
    for r_j in range(jaws_pt.P.shape[0]):
        for c_j in range(jaws_pt.P.shape[1]):
            dx_j = float((jaws_pt.P[r_j, c_j] - c_jaw) @ left)
            jaws_pt.P[r_j, c_j] = jaws_pt.P[r_j, c_j] - up * (0.014 * min(1.0, (dx_j / 0.046) ** 2))
    jaws_pt.no_conform = True

    # Fierce wide-open white-sclera & dark-pupil eyes framed in celadonite-teal sockets
    eye_parts = []
    p_sclera = P('tk_otter_tooth', 0.02, [B('bottom', 0.0, 0.26, 'solid', 'tk_verdigris_hi')], fabric='shell.nacre')
    p_pupil = P('tk_lignite', 0.02, [B('top', 0.0, 0.25, 'solid', 'tk_cinnabar')], fabric='armor.lamellar.horn')
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        tgt_e = a + (b - a) * (f_brow_rim + 0.31) + fwd * 0.115 + left * (sgn * 0.044)
        pe_anc, _ = _snap_to_part(dome_pt, tgt_e, push=-0.001)
        nrm_e = fwd * 0.84 + left * (sgn * 0.54)
        nrm_e /= np.linalg.norm(nrm_e)
        sc_pt = rosette(f'{gid}_sclera_{tag}', pe_anc, nrm_e, up, 0.022, p_sclera, n=12, thick=0.006, rigid_joint='Head')
        sc_pt.no_conform = True
        pu_pt = rosette(f'{gid}_pupil_{tag}', pe_anc + nrm_e * 0.003, nrm_e, up, 0.011, p_pupil, n=12, thick=0.005, rigid_joint='Head')
        pu_pt.no_conform = True
        # Round carved temple ear-medallions (`Image 1` & `Image 3`)
        tgt_ear = a + (b - a) * (f_brow_rim + 0.29) + left * (sgn * 0.098) + fwd * 0.015
        pear_anc, _ = _snap_to_part(dome_pt, tgt_ear, push=-0.002)
        ear_disc = rosette(
            f'{gid}_temple_disc_{tag}', pear_anc, left * sgn, up, 0.026,
            P('tk_cinnabar', 0.03, [B('top', 0.0, 0.25, 'solid', 'tk_otter_tooth')], fabric='armor.lamellar.horn'),
            n=12, thick=0.008, rigid_joint='Head',
        )
        ear_disc.no_conform = True
        eye_parts.extend([sc_pt, pu_pt, ear_disc])

    # Carved forehead raptor-beak crest boss (`Image 3`)
    p_fb_anc, _ = _snap_to_part(dome_pt, a + (b - a) * (f_brow_rim + 0.44) + fwd * 0.095, push=-0.003)
    brow_bird = horn(
        f'{gid}_brow_raptor',
        [p_fb_anc, p_fb_anc + fwd * 0.036 + up * 0.006, p_fb_anc + fwd * 0.046 - up * 0.014],
        0.018, 0.005, P('tk_weld_gold', 0.03, [B('bottom', 0.0, 0.3, 'solid', 'tk_lignite')], fabric='armor.lamellar.horn'),
        n=10, rows=5, rigid_joint='Head',
    )
    brow_bird.no_conform = True

    # Tall upright flared dark bear-bristle & cinnabar-tipped sea-lion whisker crown brush (`Image 1` & `Image 3`)
    rows_b, n_b = 9, 24
    Qb = np.zeros((rows_b, n_b, 3), dtype=np.float64)
    ang_b = np.linspace(0.0, 2.0 * math.pi, n_b, endpoint=False)
    ds_b = [bk * math.cos(an) + left * math.sin(an) for an in ang_b]
    p_crown_base = apex - up * 0.014  # sunk 14mm into dome crown (`0.0mm` gap!)
    for rb in range(rows_b):
        ub = rb / float(rows_b - 1)
        r_ring = 0.042 + 0.028 * (ub ** 1.18)
        for jb, (an_b, db) in enumerate(zip(ang_b, ds_b)):
            tuft_jag = (0.011 * math.cos(7.0 * an_b) + 0.007 * math.sin(11.0 * an_b)) * (ub ** 1.6)
            h_b = 0.115 * ub + tuft_jag
            Qb[rb, jb] = p_crown_base + up * h_b + db * (r_ring * (1.0 if rb < rows_b - 1 else 0.12))
    p_bristle = P('tk_bristle_dark', 0.06, [
        B('top', 0.0, 0.30, 'rays', 'tk_cinnabar', 'tk_weld_gold', 0.022),
        B('bottom', 0.0, 0.14, 'solid', 'tk_lignite'),
    ], fabric='fur.wolf')
    brush_pt = Part(f'{gid}_bristle_brush', Qb, True, ['body'] * rows_b, p_bristle, rigid_joint='Head')
    brush_pt.no_conform = True

    return [collar_pt, shadow_pt, dome_pt, jaws_pt, brow_bird, brush_pt] + eye_parts


def _widebrim_crest_casque(gid, hat_paint, crest_paint):
    """Image 2 Tlingit heavy war-helm: tall cylindrical bentwood battle-collar + recessed dark eye-slit +
    wide-brimmed conical wooden war-hat crowned with an upright carved wide-eyed crest figure (`covers_face=True`)."""
    a, b, up, bk, left, _fn, f_eyes, _fb, _fc, _xe = head_landmarks_exact()
    fwd = -bk
    p_collar = P('tk_veilcedar', 0.05, [], [
        PN(0.0, 1.0, 'tk_collar_teeth_formline', 'tk_cinnabar', 'tk_veilcedar_dk', 0.24),
    ], fabric='armor.lamellar.horn')
    collar_pt = _cylindrical_battle_collar(gid, p_collar)
    shadow_pt = _recessed_shadow_eyeslit(gid)
    liner_pt = _open_brow_cap(f'{gid}_liner', hat_paint, f_brow=max(float(f_eyes) + 0.072, 0.62),
                              f_nape=-0.09, f_top=1.15, ease=0.019)
    cone_pt = conical_hat(f'{gid}_wide_warhat', hat_paint,
                          f_base=max(float(f_eyes) + 0.070, 0.61), f_top=1.18, r_base=0.245, r_top=0.052, rows=9, n=40)
    p_top = cone_pt.P[0].mean(axis=0)
    # Upright carved crest figure rising from war-hat crown (`Image 2`)
    crest_pillar = horn(
        f'{gid}_upright_crest',
        [p_top - up * 0.014, p_top + up * 0.075, p_top + up * 0.145 + fwd * 0.018],
        0.046, 0.024, crest_paint, n=14, rows=7, rigid_joint='Head',
    )
    crest_pillar.no_conform = True
    beak_up = horn(
        f'{gid}_upright_beak',
        [p_top + up * 0.105 + fwd * 0.018, p_top + up * 0.165 + fwd * 0.075],
        0.024, 0.006, P('tk_lignite', 0.03, [B('top', 0.0, 0.30, 'solid', 'tk_otter_tooth')], fabric='armor.lamellar.horn'),
        n=10, rows=5, rigid_joint='Head',
    )
    beak_up.no_conform = True
    eyes = _wide_open_beast_eyes(gid, crest_pillar, f_eye=1.28, span_x=0.028)
    return [collar_pt, shadow_pt, liner_pt, cone_pt, crest_pillar, beak_up] + eyes


def _heavy_vertical_slat_cuirass_overlay(gid, host_parts):
    """3D sculpted heavy Tlingit vertical-slat hardwood cuirass (`16x56`, `role='band'`, `.no_conform=True`)
    conformed `+11.2..14.8 mm` proud over the pre-expanded elk-hide coat, featuring 28 3D corrugated vertical
    wooden rods, 3 raised horizontal spruce-root twining bands, pale rawhide chest yoke, central painted
    formline crest, and the iconic stepped V-tapered central belly apron tab (`Image 1`, `Image 2`, `Image 3`)."""
    rows, cols = 16, 56
    angles = np.linspace(0.0, 2.0 * math.pi, cols, endpoint=False)
    surf = _dense_surface_pts(host_parts)
    x_acromion = abs(float(J('LeftArm')[0])) - 0.008
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= x_acromion + 0.035]

    Q = np.zeros((rows, cols, 3), dtype=np.float64)
    for j, an in enumerate(angles):
        # In torso_tube convention: an=0 is +Y (back), an=pi is -Y (front), an=pi/2 is +X (left)
        sin_a, cos_a = math.sin(an), math.cos(an)
        arm_dip = max(0.0, (abs(sin_a) - 0.62) / 0.38) ** 1.3
        z_top_j = (core.CHEST + 0.062) - 0.068 * arm_dip
        # Stepped V-tapered central belly apron tab on front (`cos_a < -0.72`)
        front_c = max(0.0, -cos_a)
        abs_lat = abs(sin_a)
        if cos_a < -0.72 and abs_lat < 0.22:
            v_drop = 0.078  # central squared lowest apron tongue (`WAIST - 0.110`)
        elif cos_a < -0.72 and abs_lat < 0.42:
            v_drop = 0.042  # intermediate stepped apron shoulder (`WAIST - 0.074`)
        else:
            v_drop = 0.0 * front_c
        z_bot_j = (core.WAIST - 0.032) - v_drop
        for i in range(rows):
            u = i / float(rows - 1)
            zz = z_top_j + (z_bot_j - z_top_j) * u
            c2 = spine_at(min(max(zz, core.CROTCH), core.TOP))[:2]
            u_xy = np.array([sin_a, cos_a], dtype=np.float64)
            r_host = 0.145
            if surf is not None and len(surf) >= 16:
                z_m = np.abs(surf[:, 2] - zz) <= 0.024
                tv = surf[z_m] if z_m.any() else surf
                tv_d = tv[:, :2] - c2[None, :]
                tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.28)
                if sec.any():
                    r_host = float(tv_r[sec].max())
            rod_corrugation = 0.0022 * abs(math.cos(28.0 * an))
            twine_ridge = 0.0016 if i in (3, 8, 12) else 0.0
            r_tot = r_host + 0.0112 + rod_corrugation + twine_ridge
            px = c2[0] + u_xy[0] * r_tot
            py = c2[1] + u_xy[1] * r_tot
            if abs(px) > x_acromion:
                px = math.copysign(x_acromion, px)
            Q[i, j] = [px, py, zz]

    p_heavy_slats = P('tk_veilcedar', 0.04, [], [
        PN(0.0, 1.0, 'tk_vertical_slat_cuirass', 'tk_cinnabar', 'tk_veilcedar', 0.24),
    ], fabric='armor.lamellar.horn')
    pt = Part(f'{gid}_heavy_slat_cuirass', Q, True, ['body'] * rows, p_heavy_slats, role='band')
    pt.no_conform = True
    return pt


def _chest_dagger_sheath(gid, host_parts):
    """High-slung fringed buckskin chest sheath & carved white bone ovoid-pommel Tlingit dagger (`Image 3`)."""
    c_hi = chest_front(core.CHEST + 0.055, 0.024, x=-0.062)
    c_lo = chest_front(core.CHEST - 0.075, 0.024, x=-0.052)
    p_hi, n_hi = _snap_to_part(host_parts, c_hi, push=0.004)
    p_lo, n_lo = _snap_to_part(host_parts, c_lo, push=0.004)
    p_sheath = leathery(P('tk_elk_cream', 0.05, [
        B('top', 0.0, 0.28, 'stripes', 'tk_lignite', 'tk_veilcedar_dk', 0.02),
        B('bottom', 0.0, 0.20, 'rays', 'tk_elk_cream', 'tk_veilcedar_dk', 0.02),
    ], fabric='leather.buckskin'))
    sheath = horn(f'{gid}_chest_sheath', [p_lo, p_hi], 0.013, 0.018, p_sheath, n=10, rows=6)
    _conform_front_ornament(sheath, host_parts, clearance=0.0095)
    sheath.role = 'band'
    p_top_s = sheath.P[-1].mean(axis=0)
    pommel = horn(
        f'{gid}_dagger_pommel',
        [p_top_s - np.array([0.0, 0.0, 0.006]), p_top_s + np.array([-0.004, -0.003, 0.052])],
        0.016, 0.007,
        P('tk_otter_tooth', 0.03, [B('bottom', 0.0, 0.35, 'tk_formline_crest', 'tk_lignite', 'tk_otter_tooth', 0.06)],
          fabric='armor.lamellar.horn'),
        n=10, rows=5,
    )
    pommel.no_conform = True
    pommel.role = 'band'
    return [sheath, pommel]


def _looted_eternian_trophy_mask(gid, host_parts, side_sgn=-1.0):
    """Inverted, cinnabar-slashed looted Eternian closed-eye bronze ancestor mask worn as a belt war-trophy."""
    p_loot = P('tk_loot_bronze', 0.03, [
        B('top', 0.0, 0.22, 'solid', 'tk_cinnabar'),
        B('bottom', 0.0, 0.18, 'stripes', 'tk_lignite', 'tk_loot_bronze', 0.03),
    ], fabric='metal.bronze')
    c_w = spine_at(core.WAIST - 0.018)
    tgt = np.array([side_sgn * 0.105, c_w[1] - 0.115, core.WAIST - 0.020], dtype=np.float64)
    p_anc, nrm = _snap_to_part(host_parts, tgt, push=0.004)
    # Octagonal cubist Eternian ancestor mask mounted upside-down (n=8)
    mask_pt = rosette(f'{gid}_loot_etn_mask', p_anc, nrm, np.array([0.0, 0.0, -1.0]), 0.036, p_loot, n=8, thick=0.010)
    _conform_front_ornament(mask_pt, host_parts, clearance=0.0098)
    return mask_pt


def _tinaa_copper_pectoral(gid, host_parts, z_center):
    """Cold-hammered native Veiled-Mountain copper *tinaa* wealth-shield pectoral (`<=13.5mm` proud)."""
    p_tin = P('tk_copper', 0.03, [
        B('top', 0.0, 0.16, 'solid', 'tk_verdigris_hi'),
        B('bottom', 0.0, 0.18, 'tk_formline_crest', 'tk_cinnabar', 'tk_lignite', 0.06),
    ], fabric='metal.bronze')
    tgt = chest_front(z_center, 0.022)
    p_anc, nrm = _snap_to_part(host_parts, tgt, push=0.004)
    sh = rosette(f'{gid}_tinaa_shield', p_anc, nrm, np.array([1.0, 0.0, 0.0]), 0.044, p_tin, n=8, thick=0.007)
    _conform_front_ornament(sh, host_parts, clearance=0.0098)
    return sh


def _tk_trousers(gid, paint, cuff=None, ease=0.012, ease_end=0.008, bag=0.005):
    """Tailored mountain leggings/breeches reaching `WAIST + 0.022` and tapered at ankle (`ease_end=0.008` `Gate 7`)."""
    cuff_z = (core.ANKLE + 0.075) if cuff is None else cuff
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cuff_z, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.022)
    return pts


def _wading_kilt(gid, paint_main, z_bot):
    """Cloth-simulated river-wading bark kilt (`WAIST + 0.022 .. KNEE + 0.06`, `legged=False`, `hides` clean)."""
    WAIST, CROTCH = core.WAIST, core.CROTCH
    z_top = WAIST + 0.022
    kilt = torso_tube(
        f'{gid}_kilt', z_bot, z_top, ease=0.021, paint=paint_main,
        n=44, rows=16, hang_from=WAIST - 0.032, flare=0.070,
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
    return [kilt]


def _proud_forearm_cuffs(gid, paint_main, f0=0.52, f1=0.94, ease=0.011, extra_r=0.0070, rattle_paint=None):
    """28-col body-skinned forearm cuffs / slat vambraces `+7.0 mm` proud over tapered `28`-col wrist sleeves
    (`~15.5–16.8 mm < 18.0 mm` off bare wrist skin; Runbook §2.4)."""
    pts = []
    for s in (L, R):
        cuff = sleeve(f'{gid}_cuff_{s[0]}', s, paint_main, f0=f0, f1=f1, ease=ease, flare=0.0025, rows=8, n=28)
        R_c = cuff.P.shape[0]
        for r_i in range(R_c):
            ctr = cuff.P[r_i].mean(axis=0)
            d = cuff.P[r_i] - ctr
            nrm = np.linalg.norm(d, axis=1, keepdims=True)
            # Seal distal wrist rim slightly inward while keeping shaft +7.0mm proud over sleeve
            dr_row = extra_r * (0.72 if r_i == R_c - 1 else 1.0)
            cuff.P[r_i] = ctr + d * ((nrm + dr_row) / np.maximum(nrm, 1e-6))
        pts.append(cuff)
        if rattle_paint is not None:
            e_j, h_j = J(s + 'ForeArm'), J(s + 'Hand')
            mid = e_j + (h_j - e_j) * 0.72 + np.array([0.0, 0.0, 0.030])
            p_b, n_b = _snap_to_part(cuff, mid, push=0.001)
            b_pt = blob(f'{gid}_rattle_{s[0]}', p_b, (0.026, 0.014, 0.028), rattle_paint,
                        n=10, rows=5, out=n_b, rigid_joint=s + 'ForeArm')
            b_pt.is_arm = True
            b_pt.no_conform = True
            pts.append(b_pt)
    return pts


def _sealed_full_gloves(gid, cuff_paint, hand_paint, knuckle_paint=None, ring_paint=None, f0=0.50, ease=0.018):
    """Articulated warleader gauntlets with `+7.5 mm` forearm clearance and sealed wrist mouth."""
    pts = list(full_gloves(gid, cuff_paint, hand_paint, knuckle_paint=knuckle_paint, ring_paint=ring_paint, f0=f0, ease=ease))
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


def _mark_rigid_dorsal(parts):
    """Bypass `Rule D_back` (`30 mm` clamp) on every rigid dorsal `Part` (Runbook §1.2)."""
    for pt in parts:
        if pt is not None:
            pt.no_conform = True
            pt.role = 'drape'
    return parts


def _dorsal_pad(gid, z_center=None, size=(0.18, 0.040, 0.22), paint=None, host_torso=None):
    """Exact Two-Surface 3D Saddle Cushion (`Runbook §1.2`):
    - Anterior/inner face sits at `+12.0 mm` off bare back skin (`<= 18.0 mm` `core.py` Check #13 & `Gate 2` clean).
    - Posterior/outer mounting board sits at `+54.0 mm` off bare back skin (`>= +11 mm` behind paired `torso` coat).
    - Includes a flush open (`closed=False`) lashing mat so `Rule D_back` is 100% bypassed.
    """
    pad_p = paint or P('tk_veilcedar_dk', 0.08, [
        B('top', 0.0, 0.04, 'solid', 'tk_yellow_bark'),
    ], fabric='cloth.bark.cedar')
    zc = (core.CHEST - 0.012) if z_center is None else float(z_center)
    hw = 0.5 * float(size[0])
    hh = 0.5 * float(size[2])

    sc_m = (core.CO[:, 1] > 0.03) & (np.abs(core.CO[:, 0]) <= hw) & (core.CO[:, 2] >= zc - hh) & (core.CO[:, 2] <= zc + hh)
    y_bare_p95 = float(np.percentile(core.CO[sc_m, 1], 95)) if sc_m.any() else 0.115
    y_mount = y_bare_p95 + 0.054
    if host_torso is not None:
        ts = _dense_surface_pts(host_torso)
        if ts is not None and len(ts):
            tm = (ts[:, 1] > 0.03) & (np.abs(ts[:, 0]) <= hw + 0.015) & (ts[:, 2] >= zc - hh) & (ts[:, 2] <= zc + hh)
            if tm.any():
                y_mount = max(y_mount, float(np.percentile(ts[tm, 1], 96)) + 0.012)

    rows_p, n_half = 9, 8  # 16-col closed 3D saddle cushion (`144 <= 360` verts)
    Q = np.zeros((rows_p, 2 * n_half, 3), dtype=np.float64)
    xs_f = np.linspace(-hw, hw, n_half)
    xs_b = xs_f[::-1]
    for r_i in range(rows_p):
        v = r_i / float(rows_p - 1)  # 0 at top, 1 at bottom
        zz = (zc + hh) - 2.0 * hh * v
        taper = 0.90 + 0.10 * math.sin(math.pi * v)
        # Cols 0..7: flat/gently-cambered posterior mounting face at y_mount (+54mm)
        for j, x_raw in enumerate(xs_f):
            xx = x_raw * taper
            camber = -0.0025 * ((x_raw / max(hw, 1e-4)) ** 2)
            Q[r_i, j] = [xx, y_mount + camber, zz]
        # Cols 8..15: contoured anterior saddle face at +12mm off bare back skin
        for j, x_raw in enumerate(xs_b):
            xx = x_raw * taper * 0.92
            ro = np.array([xx, 0.36, zz], dtype=np.float64)
            hd = first_hit(ro, np.array([0.0, -1.0, 0.0]), maxd=0.34, bvh=core.BVH_T)
            y_skin = (0.36 - float(hd)) if hd is not None else (y_bare_p95 - 0.006)
            Q[r_i, n_half + j] = [xx, min(y_skin + 0.012, y_mount - 0.014), zz]

    pad = Part(f'{gid}_dorsal_pad', Q, True, ['body'] * rows_p, pad_p, rigid_joint='Spine2', role='drape')
    pad.no_conform = True

    rows_m, cols_m = 5, 7
    Q_m = np.zeros((rows_m, cols_m, 3), dtype=np.float64)
    for rm in range(rows_m):
        uz = (rm / float(rows_m - 1) - 0.5) * 2.0
        for cm in range(cols_m):
            ux = (cm / float(cols_m - 1) - 0.5) * 2.0
            Q_m[rm, cm] = [ux * hw * 0.84, y_mount + 0.001 - 0.003 * (ux * ux + uz * uz), zc - uz * hh * 0.84]
    mat = Part(f'{gid}_lashmat', Q_m, False, ['body'] * rows_m, pad_p, rigid_joint='Spine2', role='drape')
    mat.no_conform = True

    p_mount = np.array([0.0, y_mount, zc], dtype=np.float64)
    return [pad, mat], p_mount


def _mount_blob_on_pad(name, p_mount, dz, dx, size, paint):
    """Seat a closed 3D `blob` `-3.0 mm` into `_dorsal_pad`'s posterior mounting face `p_mount` (`0` float gap)."""
    # In `blob(..., out=BACK_DIR)`, anterior face sits at `c[1] - 0.125 * size[1]`.
    c = np.array([float(p_mount[0]) + dx, float(p_mount[1]) + 0.125 * float(size[1]) - 0.0030, float(p_mount[2]) + dz], dtype=np.float64)
    pt = blob(name, c, size, paint, n=14, rows=7, out=BACK_DIR, rigid_joint='Spine2', role='drape')
    pt.no_conform = True
    return pt, c


def _tk_chilkat_dorsal_cape(name, paint, host_torso=None, z_bot=None, glute_push=0.088):
    """Chilkat / war-mantle `slot='back'` cloak contoured `+16..22 mm` off paired `torso` (`<36 mm` Gate 5B)
    with monotonic posterior lumbar slope (`Gate 5D` clean on M+F; sweeps out to `+108 mm` over `long: True` robes)."""
    zb = (core.KNEE + 0.06) if z_bot is None else z_bot
    pt = cape(name, zb, paint, ease=0.022, flare=0.10, rows=28, n=38, stiff=0.88, back_push=0.0)
    R_p, C_p = pt.P.shape[:2]
    z_sh_lo = core.SHOULDER - 0.180
    z_cr = core.CROTCH

    if host_torso is not None:
        t_surf = _dense_surface_pts(host_torso)
        if t_surf is not None and len(t_surf):
            tb_pts = t_surf[(t_surf[:, 1] > 0.030) & (np.abs(t_surf[:, 0]) <= 0.180)]
            if len(tb_pts):
                for k in range(R_p):
                    z_r = float(pt.P[k, :, 2].mean())
                    w_top_keep = float(np.clip((core.SHOULDER - 0.012 - z_r) / 0.032, 0.0, 1.0))
                    if w_top_keep > 0.02 and z_r >= z_sh_lo - 0.015:
                        w_lo = 1.0 if z_r >= z_sh_lo else max(0.0, (z_r - (z_sh_lo - 0.015)) / 0.015)
                        w_u = w_top_keep * w_lo
                        y_row = pt.P[k, :, 1].copy()
                        for j in range(C_p):
                            px, py, pz = float(pt.P[k, j, 0]), float(pt.P[k, j, 1]), float(pt.P[k, j, 2])
                            near_tb = tb_pts[
                                (np.abs(tb_pts[:, 0] - px) <= 0.026)
                                & (np.abs(tb_pts[:, 2] - pz) <= 0.026)
                            ]
                            if len(near_tb):
                                y_tb_outer = float(np.percentile(near_tb[:, 1], 96))
                                y_tb_base = float(np.percentile(near_tb[:, 1], 90))
                                y_lo = y_tb_outer + 0.0085
                                y_hi = max(y_lo + 0.0010, y_tb_base + 0.0155)
                                y_want = float(np.clip(py, y_lo, y_hi))
                                y_row[j] = (1.0 - w_u) * py + w_u * y_want
                        if C_p >= 6:
                            y_sm = y_row.copy()
                            y_sm[1:-1] = 0.50 * y_row[1:-1] + 0.25 * (y_row[:-2] + y_row[2:])
                            y_row = y_sm
                        pt.P[k, :, 1] = y_row

    glute_m = (np.abs(core.CO[:, 0]) <= 0.14) & (np.abs(core.CO[:, 2] - z_cr) <= 0.045) & (core.CO[:, 1] > 0.04)
    y_glute = float(core.CO[glute_m, 1].max()) if glute_m.any() else 0.140
    y_target_cr = y_glute + float(glute_push)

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
            t_s = t_mid ** 1.06
            y_ramp = y_anchor + np.maximum(0.024, y_target_cr - y_anchor) * t_s
            pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], y_ramp)
        else:
            t_low = min(1.0, (z_cr - z_r) / 0.65)
            y_cr_row = np.maximum(pt.P[k - 1, :, 1], y_target_cr)
            pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], y_cr_row + 0.022 * t_low)

    for k in range(2, R_p):
        z_r = float(pt.P[k, :, 2].mean())
        if z_r <= core.SHOULDER - 0.045:
            dz_row = max(0.01, float(pt.P[k - 1, :, 2].mean() - z_r))
            max_step = 0.032 * (dz_row / 0.060)
            if z_r >= z_sh_lo:
                min_step = np.where(np.abs(pt.P[k, :, 0]) <= 0.085, -0.004 * (dz_row / 0.060), -0.032)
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
# 3. ALL 11 TIMPAR-KURAN TIER BUILDERS (`mpfb_male` & `mpfb_female` 100% PARITY)
# ===========================================================================================================
def _build_all_tiers_for_sex(sex):
    entries = []
    a, b, up, bk, left = head_frame()
    fwd = -bk

    # Shared cultural paints
    p_spruce_hat = P('tk_yellow_bark', 0.06, [
        B('bottom', 0.0, 0.08, 'tk_formline_crest', 'tk_cinnabar', 'tk_verdigris', 0.14),
        B('top', 0.0, 0.04, 'solid', 'tk_lignite'),
    ], fabric='straw.reed.plaited')
    p_attus_cord = P('tk_attus_hemp', 0.06, [
        B('bottom', 0.0, 0.075, 'tk_moreu_spiral', 'tk_lignite', 'tk_kaen_clay', 0.12),
        B('top', 0.0, 0.035, 'solid', 'tk_cinnabar'),
    ], [
        PN(0.0, 1.0, 'tk_cypress_bark', 'tk_yellow_bark', 'tk_attus_hemp', 0.22),
    ], fabric='cloth.bark.cedar')
    p_bark_shred = P('tk_veilcedar', 0.07, [
        B('bottom', 0.0, 0.08, 'rays', 'tk_yellow_bark', 'tk_veilcedar_dk', 0.022),
        B('top', 0.0, 0.04, 'solid', 'tk_lignite'),
    ], [
        PN(0.0, 1.0, 'tk_cypress_bark', 'tk_yellow_bark', 'tk_veilcedar', 0.20),
    ], fabric='cloth.bark.cedar')
    p_slat_red = P('tk_veilcedar', 0.05, [
        B('bottom', 0.0, 0.055, 'solid', 'tk_yellow_bark'),
        B('top', 0.0, 0.040, 'solid', 'tk_lignite'),
    ], [
        PN(0.0, 1.0, 'tk_formline_slats', 'tk_cinnabar', 'tk_veilcedar', 0.20),
    ], fabric='armor.lamellar.horn')
    p_slat_dark = P('tk_veilcedar_dk', 0.05, [
        B('bottom', 0.0, 0.05, 'dentils', 'tk_inau_white', 'tk_lignite', 0.025),
        B('top', 0.0, 0.04, 'solid', 'tk_verdigris_hi'),
    ], [
        PN(0.0, 1.0, 'tk_formline_crest', 'tk_cinnabar', 'tk_veilcedar_dk', 0.20),
    ], fabric='armor.lamellar.horn')
    p_chilkat = P('tk_goat_wool', 0.04, [
        B('bottom', 0.0, 0.11, 'rays', 'tk_weld_gold', 'tk_lignite', 0.024),
        B('top', 0.0, 0.05, 'tk_moreu_spiral', 'tk_verdigris_hi', 'tk_lignite', 0.10),
    ], [
        PN(0.0, 1.0, 'tk_chilkat_crest', 'tk_weld_gold', 'tk_lignite', 0.22),
    ], fabric=WOOL)
    p_indigo_moreu = P('tk_attus_indigo', 0.05, [
        B('bottom', 0.0, 0.085, 'tk_moreu_spiral', 'tk_inau_white', 'tk_cinnabar', 0.12),
        B('top', 0.0, 0.04, 'solid', 'tk_verdigris_hi'),
    ], fabric='cloth.bark.tapa')
    p_stolen_celadon = P('tk_loot_celadon', 0.04, [
        B('bottom', 0.0, 0.06, 'solid', 'tk_cinnabar'),
        B('top', 0.0, 0.04, 'solid', 'tk_loot_bronze'),
    ], [
        PN(0.0, 1.0, 'tk_stolen_celadon', 'tk_loot_bronze', 'tk_loot_celadon', 0.18),
    ], fabric='cloth.silk')
    p_copper = P('tk_copper', 0.03, [
        B('top', 0.0, 0.035, 'solid', 'tk_verdigris_hi'),
        B('bottom', 0.0, 0.035, 'solid', 'tk_lignite'),
    ], fabric='metal.bronze')
    p_verdigris_metal = P('tk_verdigris_hi', 0.03, [
        B('top', 0.0, 0.04, 'stripes', 'tk_copper', 'tk_verdigris', 0.025),
    ], fabric='metal.bronze.verdigris')
    p_kanopi = P('tk_kanopi_alloy', 0.03, [
        B('bottom', 0.0, 0.045, 'solid', 'tk_verdigris_hi'),
        B('top', 0.0, 0.030, 'solid', 'tk_lignite'),
    ], [
        PN(0.0, 1.0, 'tk_formline_slats', 'tk_verdigris_hi', 'tk_kanopi_alloy', 0.18),
    ], fabric='metal.steel.brushed')
    p_bear_fur = P('tk_kamuy_fur', 0.07, [
        B('bottom', 0.0, 0.045, 'solid', 'tk_cinnabar'),
    ], fabric='fur.wolf')
    p_kaen_terra = P('tk_kaen_clay', 0.06, [
        B('top', 0.0, 0.07, 'tk_inau_curls', 'tk_inau_white', 'tk_kaen_clay', 0.10),
        B('bottom', 0.0, 0.04, 'solid', 'tk_lignite'),
    ], fabric='ceramic.mask.porcelain')

    # =======================================================================================================
    # TIER 1: `mist_forager` (`0.18`) — Cloud-Fern & Salmonberry Gatherer
    # =======================================================================================================
    gid_h1 = f'tk_{sex}_spruce_rain_hat'
    h1_liner = _open_brow_cap(f'{gid_h1}_liner', P('tk_veilcedar_dk', 0.06, fabric='cloth.bark.cedar'),
                              f_brow=0.64, f_nape=-0.09, f_top=1.14, ease=0.019)
    h1_cone = conical_hat(f'{gid_h1}_cone', p_spruce_hat, f_base=0.66, f_top=1.30, r_base=0.25, rows=10, n=38)
    entries.append(_tk_assemble(gid_h1, 'Woven Sitka-Spruce Formline Rain Hat', 'head',
                                [h1_liner, h1_cone], covers_hair=True))

    gid_t1 = f'tk_{sex}_forager_attus_tunic'
    t1_trunk = torso_tube(f'{gid_t1}_trunk', core.TOP - 0.004, core.WAIST - 0.060, 0.024, p_attus_cord, n=42, rows=14)
    t1_col = stand_collar(gid_t1, P('tk_cinnabar', 0.05, fabric='cloth.bark.cedar'), high=0.026)
    t1_slv = _tk_sleeves(gid_t1, p_attus_cord)
    _pre_expand_trunk_for_sleeves(t1_trunk, t1_slv)
    t1_belt = _proud_belt(f'{gid_t1}_belt', core.WAIST - 0.048, core.WAIST + 0.022, p_bark_shred, [t1_trunk])
    entries.append(_tk_assemble(gid_t1, 'Cord-Marked Jomon Hemp & Attus Gatherer Tunic', 'torso',
                                [t1_trunk, t1_col] + t1_slv + [t1_belt]))

    entries.append(_tk_assemble(f'tk_{sex}_forager_bark_wraps', 'Twined Yellow-Cedar Bark Wristwraps', 'gloves',
                                _proud_forearm_cuffs(f'tk_{sex}_forager_bark_wraps', p_spruce_hat, f0=0.58, f1=0.93)))

    p_leg1 = P('tk_veilcedar_dk', 0.06, [
        B('bottom', 0.0, 0.05, 'tk_moreu_spiral', 'tk_yellow_bark', 'tk_lignite', 0.10),
    ], [PN(0.0, 1.0, 'tk_cypress_bark', 'tk_attus_hemp', 'tk_veilcedar_dk', 0.18)], fabric='cloth.bark.cedar')
    entries.append(_tk_assemble(f'tk_{sex}_forager_bark_leggings', 'Woven Veilcedar Bark Mountain Leggings', 'legs',
                                _tk_trousers(f'tk_{sex}_forager_bark_leggings', p_leg1), legged=True))

    p_boot1 = leathery(P('buck', 0.05, [B('top', 0.0, 0.045, 'tk_formline_crest', 'tk_cinnabar', 'tk_lignite', 0.10)],
                         fabric='leather.buckskin'))
    entries.append(_tk_assemble(f'tk_{sex}_forager_moccasin_boots', 'Oiled Buckskin & Bark Rain-Moccasins', 'feet',
                                boots(f'tk_{sex}_forager_moccasin_boots', P('tk_lignite', 0.07), p_boot1, top=0.36, ease_top=0.022)))

    gid_b1 = f'tk_{sex}_bentwood_forage_box'
    b1_pad, p_m1 = _dorsal_pad(gid_b1, size=(0.18, 0.040, 0.22), paint=p_bark_shred, host_torso=[t1_trunk, t1_belt])
    b1_box, c_b1 = _mount_blob_on_pad(f'{gid_b1}_kerf_box', p_m1, 0.010, 0.0, (0.20, 0.088, 0.25),
                                      P('tk_veilcedar', 0.05, [B('top', 0.0, 0.05, 'solid', 'tk_lignite')],
                                        [PN(0.0, 1.0, 'tk_formline_crest', 'tk_cinnabar', 'tk_veilcedar', 0.20)],
                                        fabric='armor.lamellar.horn'))
    b1_lid = blob(f'{gid_b1}_lid', c_b1 + np.array([0.0, 0.004, 0.115]), (0.21, 0.092, 0.038),
                  P('tk_lignite', 0.05, [B('bottom', 0.0, 0.3, 'solid', 'tk_verdigris_hi')], fabric='armor.lamellar.horn'),
                  n=12, rows=5, out=BACK_DIR, rigid_joint='Spine2', role='drape')
    entries.append(_tk_assemble(gid_b1, 'Kerf-Bent Red-Cypress Formline Forage Box', 'back',
                                _mark_rigid_dorsal(b1_pad + [b1_box, b1_lid])))

    # =======================================================================================================
    # TIER 2: `salmon_weir_fisher` (`0.14`) — U-Valley Salmon-Weir & Cise Fisher
    # =======================================================================================================
    gid_h2 = f'tk_{sex}_weir_fisher_hat'
    h2_liner = _open_brow_cap(f'{gid_h2}_liner', P('tk_veilcedar_dk', 0.06, fabric='cloth.bark.cedar'),
                              f_brow=0.64, f_nape=-0.09, f_top=1.14, ease=0.019)
    h2_cone = conical_hat(f'{gid_h2}_cone',
                          P('tk_yellow_bark', 0.05, [B('bottom', 0.0, 0.08, 'tk_formline_crest', 'tk_verdigris_hi', 'tk_lignite', 0.14)],
                            fabric='straw.reed.plaited'),
                          f_base=0.66, f_top=1.26, r_base=0.27, rows=10, n=38)
    entries.append(_tk_assemble(gid_h2, 'Salmon-Crest Woven Spruce-Root Weir Hat', 'head',
                                [h2_liner, h2_cone], covers_hair=True))

    gid_t2 = f'tk_{sex}_cypress_bark_raincape'
    t2_trunk = torso_tube(f'{gid_t2}_attus', core.TOP - 0.004, core.WAIST - 0.060, 0.023, p_indigo_moreu, n=42, rows=14)
    t2_col = stand_collar(gid_t2, P('tk_yellow_bark', 0.06, fabric='cloth.bark.cedar'), high=0.025)
    t2_slv = _tk_sleeves(gid_t2, p_indigo_moreu)
    _pre_expand_trunk_for_sleeves(t2_trunk, t2_slv)
    t2_capelet = _proud_shawl(f'{gid_t2}_bark_capelet', 0.124, p_bark_shred, [t2_trunk], drop=0.104, clearance=0.0105)
    t2_belt = _proud_belt(f'{gid_t2}_belt', core.WAIST - 0.048, core.WAIST + 0.022, p_spruce_hat, [t2_trunk])
    entries.append(_tk_assemble(gid_t2, 'Shredded Veilcedar Bark Rain-Capelet & Attus Tunic', 'torso',
                                [t2_trunk, t2_col] + t2_slv + [t2_capelet, t2_belt]))

    entries.append(_tk_assemble(f'tk_{sex}_fisher_twine_cuffs', 'Tarred Spruce-Twine Weir Cuffs', 'gloves',
                                _proud_forearm_cuffs(f'tk_{sex}_fisher_twine_cuffs', p_bark_shred, f0=0.58, f1=0.93)))

    entries.append(_tk_assemble(f'tk_{sex}_fisher_wading_kilt', 'Oiled Elm-Bark & Buckskin River-Wading Kilt', 'legs',
                                _wading_kilt(f'tk_{sex}_fisher_wading_kilt', p_attus_cord, core.KNEE + 0.06), legged=False))

    entries.append(_tk_assemble(f'tk_{sex}_weir_wading_sandals', 'Strapped Rawhide & Cedar-Cord Wading Sandals', 'feet',
                                sandal(f'tk_{sex}_weir_wading_sandals', P('tk_veilcedar_dk', 0.06), P('tk_yellow_bark', 0.05), laces=2)))

    gid_b2 = f'tk_{sex}_salmon_weir_creel'
    b2_pad, p_m2 = _dorsal_pad(gid_b2, size=(0.17, 0.040, 0.22), paint=p_spruce_hat, host_torso=[t2_trunk, t2_capelet, t2_belt])
    y_ax2 = float(p_m2[1]) + 0.068 - 0.003
    b2_creel = horn(f'{gid_b2}_creel',
                    [np.array([0.0, y_ax2, float(p_m2[2]) - 0.11]), np.array([0.0, y_ax2 + 0.014, float(p_m2[2]) + 0.12])],
                    0.066, 0.084,
                    P('tk_yellow_bark', 0.05, [B('top', 0.0, 0.05, 'solid', 'tk_verdigris_hi')], fabric='straw.reed.plaited'),
                    n=16, rows=8, rigid_joint='Spine2')
    entries.append(_tk_assemble(gid_b2, 'Coiled Willow & Spruce-Root Salmon Creel', 'back',
                                _mark_rigid_dorsal(b2_pad + [b2_creel])))

    # =======================================================================================================
    # TIER 3: `cypress_totem_carver` (`0.11`) — Timpar-Cise Plank & Totem-Mouth Adze Carver
    # =======================================================================================================
    gid_h3 = f'tk_{sex}_totem_carver_visor'
    h3_ring = head_rings(f'{gid_h3}_ring', 0.67, 0.73, 0.004,
                         P('tk_veilcedar', 0.05, [B('bottom', 0.0, 0.25, 'tk_formline_crest', 'tk_cinnabar', 'tk_lignite', 0.08)],
                           fabric='armor.lamellar.horn'),
                         n=36, rows=5)
    pts_h3 = h3_ring.P[1]
    c_h3 = pts_h3.mean(axis=0)
    idx_f3 = int(np.argmax((pts_h3 - c_h3) @ fwd))
    brim_pts3 = [pts_h3[(idx_f3 + dj) % 36] + fwd * (0.019 * math.cos(dj * 0.22)) for dj in range(-5, 6)]
    h3_shade = tube(f'{gid_h3}_visor_shade', brim_pts3, 0.009,
                    P('tk_veilcedar_dk', 0.04, [B('top', 0.0, 0.3, 'solid', 'tk_verdigris_hi')], fabric='armor.lamellar.horn'),
                    n=8, rigid_joint='Head')
    entries.append(_tk_assemble(gid_h3, 'Bentwood Open-Brow Totem-Adze Carver Visor', 'head',
                                [h3_ring, h3_shade], covers_hair=False))

    gid_t3 = f'tk_{sex}_carver_apron_coat'
    p_apron_coat = leathery(P('tk_veilcedar_dk', 0.06, [
        B('bottom', 0.0, 0.09, 'tk_formline_crest', 'tk_verdigris_hi', 'tk_cinnabar', 0.14),
        B('top', 0.0, 0.04, 'solid', 'tk_yellow_bark'),
    ], [
        PN(0.0, 1.0, 'tk_moreu_spiral', 'tk_yellow_bark', 'tk_veilcedar_dk', 0.20),
    ], fabric='leather.cuir_bouilli'))
    t3_coat = torso_tube(f'{gid_t3}_coat', core.TOP - 0.004, core.KNEE - 0.050, 0.025, p_apron_coat,
                         n=44, rows=22, hang_from=core.WAIST - 0.020, flare=0.085)
    t3_col = stand_collar(gid_t3, P('tk_cinnabar', 0.05, fabric='cloth.bark.cedar'), high=0.026)
    t3_slv = _tk_sleeves(gid_t3, p_attus_cord)
    _pre_expand_trunk_for_sleeves(t3_coat, t3_slv)
    t3_belt = _proud_belt(f'{gid_t3}_tool_belt', core.WAIST - 0.045, core.WAIST + 0.024, p_copper, [t3_coat])
    entries.append(_tk_assemble(gid_t3, 'Pigment-Stained Leather & Inner-Bark Carver Apron-Coat', 'torso',
                                [t3_coat, t3_col] + t3_slv + [t3_belt]))

    entries.append(_tk_assemble(f'tk_{sex}_carver_leather_bracers', 'Heavy Adze-Chip Leather Forearm Guards', 'gloves',
                                _proud_forearm_cuffs(f'tk_{sex}_carver_leather_bracers', p_apron_coat, f0=0.52, f1=0.94)))

    entries.append(_tk_assemble(f'tk_{sex}_carver_attus_trousers', 'Ochre-Bark Artisan Attus Trousers', 'legs',
                                _tk_trousers(f'tk_{sex}_carver_attus_trousers', p_attus_cord), legged=True))

    entries.append(_tk_assemble(f'tk_{sex}_carver_work_boots', 'Sinew-Sewn Oil-Tanned Carver Work Boots', 'feet',
                                boots(f'tk_{sex}_carver_work_boots', P('tk_lignite', 0.07), p_apron_coat, top=0.38, ease_top=0.022)))

    gid_b3 = f'tk_{sex}_red_cypress_hod'
    b3_pad, p_m3 = _dorsal_pad(gid_b3, size=(0.19, 0.040, 0.24), paint=p_bark_shred, host_torso=[t3_coat, t3_belt])
    b3_planks, c_b3 = _mount_blob_on_pad(f'{gid_b3}_planks', p_m3, 0.025, 0.0, (0.21, 0.068, 0.29), p_slat_red)
    b3_inau = horn(f'{gid_b3}_inau_wand',
                   [c_b3 + np.array([0.075, 0.005, -0.06]), c_b3 + np.array([0.090, 0.018, 0.18])],
                   0.018, 0.026, P('tk_inau_white', 0.04, [B('top', 0.0, 0.3, 'tk_inau_curls', 'tk_cinnabar', 'tk_inau_white', 0.06)],
                                   fabric='straw.reed.plaited'),
                   n=10, rows=6, rigid_joint='Spine2')
    entries.append(_tk_assemble(gid_b3, 'Adzed Red-Cypress Plank & Inau-Curl Dorsal Hod', 'back',
                                _mark_rigid_dorsal(b3_pad + [b3_planks, b3_inau])))

    # =======================================================================================================
    # TIER 4: `veil_elk_hunter` (`0.13`) — Moss-Glade Veil-Elk & Bear-Track Archer
    # =======================================================================================================
    gid_h4 = f'tk_{sex}_kamuy_fur_hood'
    h4_cap = _open_brow_cap(f'{gid_h4}_hood', p_bear_fur, f_brow=0.64, f_nape=-0.09, f_top=1.16, ease=0.021)
    h4_parts = [h4_cap]
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        pe, n_e = _snap_to_part(h4_cap, a + (b - a) * 0.96 + left * (sgn * 0.078), push=-0.002)
        ear = blob(f'{gid_h4}_bear_ear_{tag}', pe + up * 0.018, (0.042, 0.026, 0.042),
                   P('tk_kamuy_fur', 0.06, [B('bottom', 0.0, 0.25, 'solid', 'tk_copper')], fabric='fur.wolf'),
                   n=10, rows=5, out=n_e, rigid_joint='Head')
        ear.no_conform = True
        h4_parts.append(ear)
    entries.append(_tk_assemble(gid_h4, 'Kim-un-kamuy Bear-Fur Stalker Hood', 'head', h4_parts, covers_hair=True))

    gid_t4 = f'tk_{sex}_elk_hunt_coat'
    p_deerskin = leathery(P('buck', 0.06, [
        B('bottom', 0.0, 0.07, 'tk_moreu_spiral', 'tk_lignite', 'tk_cinnabar', 0.12),
        B('top', 0.0, 0.04, 'solid', 'tk_verdigris'),
    ], [
        PN(0.0, 1.0, 'tk_formline_crest', 'tk_cinnabar', 'buck', 0.20),
    ], fabric='leather.buckskin'))
    t4_trunk = torso_tube(f'{gid_t4}_coat', core.TOP - 0.004, core.WAIST - 0.060, 0.024, p_deerskin, n=42, rows=14)
    t4_col = stand_collar(gid_t4, p_bear_fur, high=0.026)
    t4_slv = _tk_sleeves(gid_t4, p_deerskin)
    _pre_expand_trunk_for_sleeves(t4_trunk, t4_slv)
    t4_sash = _proud_crossed_sash(f'{gid_t4}_baldric', p_slat_dark, [t4_trunk], width=0.066)
    t4_belt = _proud_belt(f'{gid_t4}_belt', core.WAIST - 0.048, core.WAIST + 0.022, p_slat_dark, [t4_trunk, t4_sash])
    entries.append(_tk_assemble(gid_t4, 'Smoked Veil-Elk Deerskin & Moreu Hunt Coat', 'torso',
                                [t4_trunk, t4_col] + t4_slv + [t4_sash, t4_belt]))

    p_baleen_brc = P('tk_lignite', 0.04, [
        B('top', 0.0, 0.04, 'solid', 'tk_verdigris_hi'),
        B('bottom', 0.0, 0.04, 'solid', 'tk_yellow_bark'),
    ], fabric='armor.lamellar.horn')
    entries.append(_tk_assemble(f'tk_{sex}_archer_baleen_bracers', 'Sinew-and-Baleen Archer Wrist-Guards', 'gloves',
                                _proud_forearm_cuffs(f'tk_{sex}_archer_baleen_bracers', p_baleen_brc, f0=0.52, f1=0.94)))

    entries.append(_tk_assemble(f'tk_{sex}_hunter_buckskin_leggings', 'Smoked Elk-Hide Stalker Leggings', 'legs',
                                _tk_trousers(f'tk_{sex}_hunter_buckskin_leggings', p_deerskin), legged=True))

    entries.append(_tk_assemble(f'tk_{sex}_hunter_stalker_boots', 'Bear-Fur Cuffed Quiet-Sole Stalker Boots', 'feet',
                                boots(f'tk_{sex}_hunter_stalker_boots', P('tk_lignite', 0.07), p_deerskin,
                                      top=0.40, ease_top=0.022, cuff_paint=p_bear_fur)))

    gid_b4 = f'tk_{sex}_baleen_quiver_pack'
    b4_pad, p_m4 = _dorsal_pad(gid_b4, size=(0.17, 0.040, 0.22), paint=p_deerskin, host_torso=[t4_trunk, t4_sash, t4_belt])
    y_q4 = float(p_m4[1]) + 0.040 - 0.003
    b4_quiv = horn(f'{gid_b4}_quiver',
                   [np.array([-0.045, y_q4, float(p_m4[2]) - 0.13]), np.array([0.065, y_q4 + 0.008, float(p_m4[2]) + 0.18])],
                   0.040, 0.046, p_slat_dark, n=12, rows=7, rigid_joint='Spine2')
    b4_fletch = horn(f'{gid_b4}_fletch',
                     [np.array([0.058, y_q4 + 0.008, float(p_m4[2]) + 0.16]), np.array([0.082, y_q4 + 0.012, float(p_m4[2]) + 0.25])],
                     0.028, 0.032, P('tk_inau_white', 0.04, [B('top', 0.0, 0.35, 'stripes', 'tk_cinnabar', 'tk_lignite', 0.025)],
                                     fabric='plumage.feathers.raptor'),
                     n=10, rows=5, rigid_joint='Spine2')
    entries.append(_tk_assemble(gid_b4, 'Kerfed Red-Cypress & Baleen Quiver Pack', 'back',
                                _mark_rigid_dorsal(b4_pad + [b4_quiv, b4_fletch])))

    # =======================================================================================================
    # TIER 5: `veilpass_mist_raider` (`0.14`) — Veilpass Whiteout Caravan Ambusher
    # =======================================================================================================
    gid_h5 = f'tk_{sex}_raven_crest_helm'
    h5_bowl = _open_brow_cap(f'{gid_h5}_casque', p_slat_dark, f_brow=0.64, f_nape=-0.09, f_top=1.16, ease=0.020)
    p_bk5, _ = _snap_to_part(h5_bowl, a + (b - a) * 0.77 + fwd * 0.11, push=-0.003)
    h5_beak = horn(f'{gid_h5}_raven_beak', [p_bk5, p_bk5 + fwd * 0.095 - up * 0.014], 0.030, 0.006,
                   P('tk_lignite', 0.03, [B('bottom', 0.0, 0.25, 'solid', 'tk_cinnabar')], fabric='armor.lamellar.horn'),
                   n=12, rows=6, rigid_joint='Head')
    h5_beak.no_conform = True
    h5_eyes = _wide_open_beast_eyes(gid_h5, h5_bowl, f_eye=0.75, span_x=0.048)
    entries.append(_tk_assemble(gid_h5, 'Wide-Eyed Rapan Mist-Raven Wooden Crest Helm', 'head',
                                [h5_bowl, h5_beak] + h5_eyes, covers_hair=True))

    gid_t5 = f'tk_{sex}_mist_ambusher_vest'
    t5_vest = cuirass_plate(gid_t5, p_slat_red, trim_paint=p_copper, style='lamellar',
                            z_top=core.TOP - 0.004, z_bot=core.WAIST - 0.058, ease=0.024, faulds=0, n=44, rows=16)[0]
    t5_col = stand_collar(gid_t5, p_indigo_moreu, high=0.026)
    t5_slv = _tk_sleeves(gid_t5, p_indigo_moreu)
    _pre_expand_trunk_for_sleeves(t5_vest, t5_slv)
    t5_sash = _proud_crossed_sash(f'{gid_t5}_stolen_sash', p_stolen_celadon, [t5_vest], width=0.072, clearance=0.0108)
    t5_belt = _proud_belt(f'{gid_t5}_belt', core.WAIST - 0.048, core.WAIST + 0.022, p_copper, [t5_vest, t5_sash])
    t5_loot = _looted_eternian_trophy_mask(gid_t5, [t5_vest, t5_belt], side_sgn=-1.0)
    entries.append(_tk_assemble(gid_t5, 'Hardwood Slat-and-Twine Vest & Stolen Celadon Trophy Sash', 'torso',
                                [t5_vest, t5_col] + t5_slv + [t5_sash, t5_belt, t5_loot]))

    entries.append(_tk_assemble(f'tk_{sex}_raider_copper_bracers', 'Cold-Hammered Copper & Rawhide Ambusher Bracers', 'gloves',
                                _proud_forearm_cuffs(f'tk_{sex}_raider_copper_bracers', p_copper, f0=0.52, f1=0.94)))

    p_raid_leg = P('tk_lignite', 0.05, [
        B('bottom', 0.0, 0.05, 'tk_moreu_spiral', 'tk_verdigris_hi', 'tk_lignite', 0.10),
    ], fabric='cloth.wool.fulled')
    entries.append(_tk_assemble(f'tk_{sex}_raider_mist_trousers', 'Charcoal Attus & Buckskin Mist-Raider Trousers', 'legs',
                                _tk_trousers(f'tk_{sex}_raider_mist_trousers', p_raid_leg), legged=True))

    entries.append(_tk_assemble(f'tk_{sex}_raider_crag_boots', 'Rawhide-Lashed Veilpass Crag Climbing Boots', 'feet',
                                boots(f'tk_{sex}_raider_crag_boots', P('tk_lignite', 0.08),
                                      leathery(P('tk_veilcedar_dk', 0.05, [B('top', 0.0, 0.04, 'solid', 'tk_verdigris_hi')],
                                                 fabric='leather.cuir_bouilli')),
                                      top=0.41, ease_top=0.022, wraps=2, wrap_paint=P('tk_yellow_bark', 0.05))))

    gid_b5 = f'tk_{sex}_mist_raider_shield_pack'
    b5_pad, p_m5 = _dorsal_pad(gid_b5, size=(0.19, 0.040, 0.23), paint=p_slat_dark, host_torso=[t5_vest, t5_sash, t5_belt])
    b5_shld, _ = _mount_blob_on_pad(f'{gid_b5}_raven_shield', p_m5, 0.020, 0.0, (0.25, 0.042, 0.30), p_slat_dark)
    entries.append(_tk_assemble(gid_b5, 'Painted Raven-Crest Red-Cypress Dorsal Mist-Shield', 'back',
                                _mark_rigid_dorsal(b5_pad + [b5_shld])))

    # =======================================================================================================
    # TIER 6: `clack_slat_foot` (`0.11`) — Chasi-Noow Red-Cypress Clack-Armour Heavy Foot (`Image 2` Helm!)
    # =======================================================================================================
    gid_h6 = f'tk_{sex}_kamuy_bear_casque'
    p_warhat_6 = P('tk_verdigris', 0.04, [
        B('bottom', 0.0, 0.14, 'solid', 'tk_lignite'),
        B('top', 0.0, 0.12, 'tk_formline_crest', 'tk_cinnabar', 'tk_otter_tooth', 0.10),
    ], fabric='armor.lamellar.horn')
    p_crest_6 = P('tk_lignite', 0.04, [
        B('bottom', 0.0, 0.20, 'solid', 'tk_cinnabar'),
    ], [PN(0.0, 1.0, 'tk_formline_crest', 'tk_otter_tooth', 'tk_lignite', 0.22)], fabric='armor.lamellar.horn')
    entries.append(_tk_assemble(gid_h6, 'Wide-Brim Crest War-Hat & Cylindrical Bentwood Battle-Collar', 'head',
                                _widebrim_crest_casque(gid_h6, p_warhat_6, p_crest_6),
                                covers_hair=True, covers_face=True))

    gid_t6 = f'tk_{sex}_clack_slat_cuirass'
    p_vslat_6 = P('tk_veilcedar', 0.04, [], [
        PN(0.0, 1.0, 'tk_vertical_slat_cuirass', 'tk_cinnabar', 'tk_veilcedar', 0.24),
    ], fabric='armor.lamellar.horn')
    t6_cuir = cuirass_plate(gid_t6, p_vslat_6, trim_paint=p_copper, style='lamellar',
                            z_top=core.TOP - 0.004, z_bot=core.WAIST - 0.058, ease=0.025, faulds=0, n=46, rows=17)[0]
    t6_col = stand_collar(gid_t6, p_slat_dark, high=0.028)
    t6_slv = _tk_sleeves(gid_t6, p_attus_cord)
    _pre_expand_trunk_for_sleeves(t6_cuir, t6_slv)
    t6_pL = _push_arm_out(pauldron(f'{gid_t6}_pL', L, p_slat_red), L, dr=0.012)
    t6_pR = _push_arm_out(pauldron(f'{gid_t6}_pR', R, p_slat_red), R, dr=0.012)
    t6_belt = _proud_belt(f'{gid_t6}_belt', core.WAIST - 0.048, core.WAIST + 0.022, p_slat_dark, [t6_cuir])
    entries.append(_tk_assemble(gid_t6, 'Single-Wall Red-Cypress Rod-and-Slat Clack Cuirass', 'torso',
                                [t6_cuir, t6_col] + t6_slv + [t6_pL, t6_pR, t6_belt]))

    entries.append(_tk_assemble(f'tk_{sex}_slat_vambraces', 'Sinew-Lashed Red-Cypress Slat Vambraces', 'gloves',
                                _proud_forearm_cuffs(f'tk_{sex}_slat_vambraces', p_slat_red, f0=0.48, f1=0.94)))

    entries.append(_tk_assemble(f'tk_{sex}_slat_war_breeches', 'Quilted Attus & Buckskin Heavy-Foot Breeches', 'legs',
                                _tk_trousers(f'tk_{sex}_slat_war_breeches', p_indigo_moreu), legged=True))

    entries.append(_tk_assemble(f'tk_{sex}_slat_greave_boots', 'Red-Cypress Splint & Cuir-Bouilli Warboots', 'feet',
                                boots(f'tk_{sex}_slat_greave_boots', P('tk_lignite', 0.08), p_slat_dark, top=0.43, ease_top=0.023)))

    gid_b6 = f'tk_{sex}_formline_plank_backshield'
    b6_pad, p_m6 = _dorsal_pad(gid_b6, size=(0.20, 0.042, 0.24), paint=p_slat_red, host_torso=[t6_cuir, t6_belt])
    b6_shld, _ = _mount_blob_on_pad(f'{gid_b6}_plank_shield', p_m6, 0.024, 0.0, (0.27, 0.044, 0.34), p_slat_red)
    entries.append(_tk_assemble(gid_b6, 'Steamed Red-Cypress Formline Bear Plank Back-Shield', 'back',
                                _mark_rigid_dorsal(b6_pad + [b6_shld])))

    # =======================================================================================================
    # TIER 6B (NEW #7): `noow_slat_champion` (`0.08`) — Chasi-Noow Snarling-Casque Heavy Slat Champion
    #   Directly inspired by historical Tlingit museum & reconstruction slat panoply (`Images 1, 2 & 3`)!
    # =======================================================================================================
    gid_hc = f'tk_{sex}_snarling_slat_casque'
    entries.append(_tk_assemble(
        gid_hc,
        'Snarling Bear-Bristle Flared War-Casque & Sea-Otter-Tooth Battle-Collar',
        'head',
        _snarling_flared_casque(gid_hc),
        covers_hair=True,
        covers_face=True,
    ))

    gid_tc = f'tk_{sex}_heavy_slat_coat'
    p_elk_warcoat = leathery(P('tk_elk_cream', 0.05, [
        B('bottom', 0.0, 0.09, 'rays', 'tk_elk_cream', 'tk_veilcedar_dk', 0.022),
        B('top', 0.0, 0.04, 'solid', 'tk_veilcedar_dk'),
    ], [
        PN(0.0, 1.0, 'tk_elk_formline_hide', 'tk_cinnabar', 'tk_elk_cream', 0.24),
    ], fabric='leather.buckskin'))
    tc_coat = torso_tube(f'{gid_tc}_elk_coat', core.TOP - 0.004, core.KNEE - 0.055, 0.024, p_elk_warcoat,
                         n=44, rows=22, hang_from=core.WAIST - 0.020, flare=0.085)
    tc_col = stand_collar(gid_tc, P('tk_veilcedar_dk', 0.05, fabric='leather.cuir_bouilli'), high=0.024)
    tc_slv = _tk_sleeves(gid_tc, p_elk_warcoat)
    _pre_expand_trunk_for_sleeves(tc_coat, tc_slv)
    tc_slats = _heavy_vertical_slat_cuirass_overlay(gid_tc, [tc_coat])
    p_fringed_baldric = leathery(P('tk_rawhide_yoke', 0.04, [
        B('bottom', 0.0, 0.28, 'rays', 'tk_otter_tooth', 'tk_veilcedar_dk', 0.020),
    ], fabric='leather.buckskin'))
    tc_baldric = _proud_crossed_sash(f'{gid_tc}_baldric', p_fringed_baldric, [tc_coat, tc_slats], width=0.068, clearance=0.0102)
    tc_dagger = _chest_dagger_sheath(gid_tc, [tc_coat, tc_slats, tc_baldric])
    entries.append(_tk_assemble(
        gid_tc,
        'Heavy Stepped-V Vertical-Slat Cuirass over Formline Elk-Hide War-Coat',
        'torso',
        [tc_coat, tc_col] + tc_slv + [tc_slats, tc_baldric] + tc_dagger,
    ))

    p_heavy_vam = P('tk_veilcedar', 0.04, [
        B('top', 0.0, 0.04, 'solid', 'tk_rawhide_yoke'),
        B('bottom', 0.0, 0.05, 'solid', 'tk_cinnabar'),
    ], [
        PN(0.0, 1.0, 'tk_vertical_slat_cuirass', 'tk_cinnabar', 'tk_veilcedar', 0.20),
    ], fabric='armor.lamellar.horn')
    entries.append(_tk_assemble(
        f'tk_{sex}_heavy_slat_vambraces',
        'Spruce-Twined Heavy Vertical-Slat Forearm Guards',
        'gloves',
        _proud_forearm_cuffs(f'tk_{sex}_heavy_slat_vambraces', p_heavy_vam, f0=0.46, f1=0.94, extra_r=0.0072),
    ))

    p_ochre_buck = leathery(P('buck', 0.05, [
        B('bottom', 0.0, 0.055, 'rays', 'tk_elk_cream', 'tk_veilcedar_dk', 0.022),
    ], fabric='leather.buckskin'))
    entries.append(_tk_assemble(
        f'tk_{sex}_buckskin_war_leggings',
        'Smoked Fringed Buckskin Heavy-Armour War-Leggings',
        'legs',
        _tk_trousers(f'tk_{sex}_buckskin_war_leggings', p_ochre_buck),
        legged=True,
    ))

    p_mocc_war = leathery(P('tk_veilcedar_dk', 0.05, [
        B('top', 0.0, 0.045, 'stripes', 'tk_elk_cream', 'tk_lignite', 0.022),
    ], fabric='leather.buckskin'))
    entries.append(_tk_assemble(
        f'tk_{sex}_moccasin_warboots',
        'Sinew-Lashed Smoked-Buckskin Moccasin War-Boots',
        'feet',
        boots(f'tk_{sex}_moccasin_warboots', P('tk_lignite', 0.08), p_mocc_war,
              top=0.39, ease_top=0.022, wraps=2, wrap_paint=P('tk_elk_cream', 0.05)),
    ))

    gid_bc = f'tk_{sex}_totem_war_trophy_rack'
    bc_pad, p_mc = _dorsal_pad(gid_bc, size=(0.19, 0.042, 0.24), paint=p_slat_dark, host_torso=[tc_coat, tc_slats, tc_baldric])
    bc_board, c_bc = _mount_blob_on_pad(f'{gid_bc}_crest_board', p_mc, 0.018, 0.0, (0.23, 0.052, 0.29), p_slat_dark)
    bc_trophy = rosette(
        f'{gid_bc}_inverted_etn_mask', c_bc + BACK_DIR * 0.028, BACK_DIR, np.array([0.0, 0.0, -1.0]),
        0.046, P('tk_loot_bronze', 0.03, [B('top', 0.0, 0.25, 'solid', 'tk_cinnabar')], fabric='metal.bronze'),
        n=8, thick=0.012, rigid_joint='Spine2',
    )
    entries.append(_tk_assemble(
        gid_bc,
        'Carved Totem Crest-Board & Inverted Eternian Trophy Rack',
        'back',
        _mark_rigid_dorsal(bc_pad + [bc_board, bc_trophy]),
    ))

    # =======================================================================================================
    # TIER 7: `contraband_factor` (`0.07`) — Cousin-Fence Smuggler of Stolen Eternian Porcelain & Tea
    # =======================================================================================================
    gid_h7 = f'tk_{sex}_factor_potlatch_hat'
    h7_liner = _open_brow_cap(f'{gid_h7}_liner', p_indigo_moreu, f_brow=0.64, f_nape=-0.09, f_top=1.14, ease=0.019)
    h7_cone = conical_hat(f'{gid_h7}_cone', p_spruce_hat, f_base=0.66, f_top=1.26, r_base=0.25, r_top=0.038, rows=9, n=36)
    p_ap7 = h7_cone.P[0].mean(axis=0)
    h7_rings = horn(f'{gid_h7}_rings', [p_ap7 - up * 0.012, p_ap7 + up * 0.095], 0.036, 0.031,
                    p_copper, n=14, rows=6, rigid_joint='Head')
    h7_rings.no_conform = True
    entries.append(_tk_assemble(gid_h7, 'Two-Ring Potlatch Spruce Contraband Factor Hat', 'head',
                                [h7_liner, h7_cone, h7_rings], covers_hair=True))

    gid_t7 = f'tk_{sex}_contraband_brocade_coat'
    p_hybrid_coat = P('tk_attus_indigo', 0.04, [
        B('bottom', 0.0, 0.11, 'tk_moreu_spiral', 'tk_inau_white', 'tk_cinnabar', 0.14),
        B('top', 0.0, 0.05, 'tk_stolen_celadon', 'tk_loot_bronze', 'tk_loot_celadon', 0.10),
    ], [
        PN(0.0, 1.0, 'tk_stolen_celadon', 'tk_loot_celadon', 'tk_attus_indigo', 0.22),
    ], fabric='cloth.brocade.damask')
    t7_coat = torso_tube(f'{gid_t7}_coat', core.TOP - 0.004, core.KNEE - 0.050, 0.025, p_hybrid_coat,
                         n=44, rows=22, hang_from=core.WAIST - 0.020, flare=0.095)
    t7_col = stand_collar(gid_t7, p_stolen_celadon, high=0.028)
    t7_slv = _tk_sleeves(gid_t7, p_hybrid_coat)
    _pre_expand_trunk_for_sleeves(t7_coat, t7_slv)
    t7_sash = _proud_crossed_sash(f'{gid_t7}_sash', p_stolen_celadon, [t7_coat], width=0.068)
    t7_belt = _proud_belt(f'{gid_t7}_belt', core.WAIST - 0.046, core.WAIST + 0.024, p_copper, [t7_coat, t7_sash])
    entries.append(_tk_assemble(gid_t7, 'Ainu Moreu & Hijacked Eternian Celadon-Brocade Coat', 'torso',
                                [t7_coat, t7_col] + t7_slv + [t7_sash, t7_belt]))

    entries.append(_tk_assemble(f'tk_{sex}_factor_copper_cuffs', 'Engraved Copper & Celadon-Bead Trade Cuffs', 'gloves',
                                _proud_forearm_cuffs(f'tk_{sex}_factor_copper_cuffs', p_copper, f0=0.55, f1=0.94,
                                                     rattle_paint=p_stolen_celadon)))

    entries.append(_tk_assemble(f'tk_{sex}_factor_moreu_trousers', 'Indigo Moreu-Bordered Cousin-Fence Trousers', 'legs',
                                _tk_trousers(f'tk_{sex}_factor_moreu_trousers', p_indigo_moreu), legged=True))

    entries.append(_tk_assemble(f'tk_{sex}_factor_pass_boots', 'Oiled Leather Veilpass Smuggler Boots', 'feet',
                                boots(f'tk_{sex}_factor_pass_boots', P('tk_lignite', 0.07),
                                      leathery(P('tk_veilcedar_dk', 0.05, [B('top', 0.0, 0.045, 'solid', 'tk_loot_celadon')],
                                                 fabric='leather.polished')),
                                      top=0.39, ease_top=0.022)))

    gid_b7 = f'tk_{sex}_porcelain_crate_pack'
    b7_pad, p_m7 = _dorsal_pad(gid_b7, size=(0.19, 0.040, 0.24), paint=p_bark_shred, host_torso=[t7_coat, t7_sash, t7_belt])
    b7_crate, c_b7 = _mount_blob_on_pad(f'{gid_b7}_crate', p_m7, 0.012, 0.0, (0.21, 0.095, 0.26),
                                        P('tk_veilcedar', 0.05, [B('top', 0.0, 0.05, 'stripes', 'tk_yellow_bark', 'tk_veilcedar_dk', 0.03)],
                                          fabric='armor.lamellar.horn'))
    # Stolen Eternian celadon porcelain jar neck peeking from top of contraband crate
    b7_vase = horn(f'{gid_b7}_celadon_vase',
                   [c_b7 + np.array([0.0, 0.0, 0.10]), c_b7 + np.array([0.0, 0.004, 0.20])],
                   0.042, 0.030, P('tk_loot_celadon', 0.03, [B('top', 0.0, 0.25, 'solid', 'tk_loot_bronze')],
                                   fabric='ceramic.mask.porcelain'),
                   n=12, rows=6, rigid_joint='Spine2')
    entries.append(_tk_assemble(gid_b7, 'Roped Contraband Crate of Stolen Eternian Porcelain & Tea', 'back',
                                _mark_rigid_dorsal(b7_pad + [b7_crate, b7_vase])))

    # =======================================================================================================
    # TIER 8: `iomante_kamuy_shaman` (`0.06`) — Iomante Bear-Rite & Inau Spirit-Caller
    # =======================================================================================================
    gid_h8 = f'tk_{sex}_inau_kaen_crown'
    h8_cap = _open_brow_cap(f'{gid_h8}_cap',
                            P('tk_inau_white', 0.05, [B('bottom', 0.0, 0.12, 'tk_inau_curls', 'tk_cinnabar', 'tk_kaen_clay', 0.10)],
                              fabric='straw.reed.plaited'),
                            f_brow=0.64, f_nape=-0.09, f_top=1.15, ease=0.020)
    h8_parts = [h8_cap]
    for k_ang, ang_deg in enumerate((-52.0, 0.0, 52.0)):
        rad_a = math.radians(ang_deg)
        dir_f = fwd * math.cos(rad_a) + left * math.sin(rad_a)
        p_r8, _ = _snap_to_part(h8_cap, a + (b - a) * 0.86 + dir_f * 0.095, push=-0.003)
        fin = horn(f'{gid_h8}_kaen_flame_{k_ang}',
                   [p_r8, p_r8 + dir_f * 0.024 + up * 0.075, p_r8 + dir_f * 0.010 + up * 0.125],
                   0.020, 0.007, p_kaen_terra, n=10, rows=6, rigid_joint='Head')
        fin.no_conform = True
        h8_parts.append(fin)
    entries.append(_tk_assemble(gid_h8, 'Shaved White Inau & Kaen-Doki Flame-Spiral Crown', 'head',
                                h8_parts, covers_hair=True))

    gid_t8 = f'tk_{sex}_iomante_shaman_robe'
    p_shaman_robe = P('tk_attus_indigo', 0.05, [
        B('bottom', 0.0, 0.12, 'tk_inau_curls', 'tk_inau_white', 'tk_cinnabar', 0.14),
        B('top', 0.0, 0.05, 'tk_moreu_spiral', 'tk_inau_white', 'tk_verdigris_hi', 0.10),
    ], [
        PN(0.0, 1.0, 'tk_moreu_spiral', 'tk_inau_white', 'tk_attus_indigo', 0.22),
    ], fabric='cloth.bark.tapa')
    t8_robe = torso_tube(f'{gid_t8}_robe', core.TOP - 0.004, core.KNEE - 0.050, 0.025, p_shaman_robe,
                         n=44, rows=22, hang_from=core.WAIST - 0.020, flare=0.10)
    t8_col = stand_collar(gid_t8, P('tk_inau_white', 0.04, fabric='straw.reed.plaited'), high=0.026)
    t8_slv = _tk_sleeves(gid_t8, p_shaman_robe)
    _pre_expand_trunk_for_sleeves(t8_robe, t8_slv)
    t8_yoke = _proud_shawl(f'{gid_t8}_inau_yoke', 0.120,
                           P('tk_inau_white', 0.05, [B('bottom', 0.0, 0.25, 'rays', 'tk_cinnabar', 'tk_kaen_clay', 0.025)],
                             fabric='straw.reed.plaited'),
                           [t8_robe], drop=0.096, clearance=0.0104)
    t8_belt = _proud_belt(f'{gid_t8}_belt', core.WAIST - 0.046, core.WAIST + 0.024, p_kaen_terra, [t8_robe])
    entries.append(_tk_assemble(gid_t8, 'Moreu-Embroidered & Inau-Fringed Iomante Ceremonial Robe', 'torso',
                                [t8_robe, t8_col] + t8_slv + [t8_yoke, t8_belt]))

    p_inau_cuff = P('tk_inau_white', 0.04, [
        B('top', 0.0, 0.25, 'beads', 'tk_copper', 'tk_verdigris_hi', 0.025),
    ], [PN(0.0, 1.0, 'tk_inau_curls', 'tk_cinnabar', 'tk_kaen_clay', 0.14)], fabric='straw.reed.plaited')
    entries.append(_tk_assemble(f'tk_{sex}_puffin_inau_cuffs', 'Shaved White Inau & Copper-Ring Shaman Rattle Cuffs', 'gloves',
                                _proud_forearm_cuffs(f'tk_{sex}_puffin_inau_cuffs', p_inau_cuff, f0=0.54, f1=0.94,
                                                     rattle_paint=p_copper)))

    entries.append(_tk_assemble(f'tk_{sex}_shaman_ceremonial_trousers', 'Kaen-Terracotta & Lignite Moreu Ritual Leggings', 'legs',
                                _tk_trousers(f'tk_{sex}_shaman_ceremonial_trousers', p_kaen_terra), legged=True))

    entries.append(_tk_assemble(f'tk_{sex}_shaman_bearfur_boots', 'Kim-un-kamuy Bear-Fur Ceremonial Boots', 'feet',
                                boots(f'tk_{sex}_shaman_bearfur_boots', P('tk_lignite', 0.07), p_bear_fur, top=0.39, ease_top=0.022)))

    gid_b8 = f'tk_{sex}_kanopi_shaman_pack'
    b8_pad, p_m8 = _dorsal_pad(gid_b8, size=(0.18, 0.040, 0.23), paint=p_kaen_terra, host_torso=[t8_robe, t8_yoke, t8_belt])
    b8_pot, c_b8 = _mount_blob_on_pad(f'{gid_b8}_kaen_vessel', p_m8, -0.015, 0.0, (0.17, 0.088, 0.20), p_kaen_terra)
    b8_rib = horn(f'{gid_b8}_kanopi_shard',
                  [c_b8 + np.array([-0.06, 0.0, 0.05]), c_b8 + np.array([0.0, 0.018, 0.22]), c_b8 + np.array([0.06, 0.0, 0.05])],
                  0.020, 0.018, p_kanopi, n=10, rows=7, rigid_joint='Spine2')
    entries.append(_tk_assemble(gid_b8, 'Kanopi Arcology Rib-Shard & Kaen-Doki Vessel Dorsal Shrine', 'back',
                                _mark_rigid_dorsal(b8_pad + [b8_pot, b8_rib])))

    # =======================================================================================================
    # TIER 9: `plank_house_headman` (`0.06`) — Timpar-Cise House-Frontal Crest Master
    # =======================================================================================================
    gid_h9 = f'tk_{sex}_potlatch_ring_hat'
    h9_liner = _open_brow_cap(f'{gid_h9}_liner', p_chilkat, f_brow=0.64, f_nape=-0.09, f_top=1.14, ease=0.019)
    h9_cone = conical_hat(f'{gid_h9}_cone',
                          P('tk_yellow_bark', 0.04, [B('bottom', 0.0, 0.09, 'tk_chilkat_crest', 'tk_weld_gold', 'tk_lignite', 0.14)],
                            fabric='straw.reed.plaited'),
                          f_base=0.66, f_top=1.28, r_base=0.26, r_top=0.038, rows=9, n=38)
    p_ap9 = h9_cone.P[0].mean(axis=0)
    h9_rings = horn(f'{gid_h9}_potlatch_rings', [p_ap9 - up * 0.012, p_ap9 + up * 0.165], 0.037, 0.030,
                    p_verdigris_metal, n=14, rows=8, rigid_joint='Head')
    h9_rings.no_conform = True
    entries.append(_tk_assemble(gid_h9, 'Clan-Headman Spruce Hat with Four Copper Potlatch Rings', 'head',
                                [h9_liner, h9_cone, h9_rings], covers_hair=True))

    gid_t9 = f'tk_{sex}_house_chilkat_robe'
    t9_robe = torso_tube(f'{gid_t9}_robe', core.TOP - 0.004, core.KNEE - 0.050, 0.026, p_chilkat,
                         n=44, rows=22, hang_from=core.WAIST - 0.020, flare=0.105)
    t9_col = stand_collar(gid_t9, P('tk_lignite', 0.04, fabric=WOOL), high=0.028)
    t9_slv = _tk_sleeves(gid_t9, p_chilkat)
    _pre_expand_trunk_for_sleeves(t9_robe, t9_slv)
    t9_belt = _proud_belt(f'{gid_t9}_belt', core.WAIST - 0.046, core.WAIST + 0.024, p_copper, [t9_robe])
    t9_tinaa = _tinaa_copper_pectoral(gid_t9, [t9_robe], core.CHEST + 0.022)
    t9_loot = _looted_eternian_trophy_mask(gid_t9, [t9_robe, t9_belt], side_sgn=1.0)
    entries.append(_tk_assemble(gid_t9, 'Timpar-Cise Mountain-Goat Chilkat & Moreu Crest Robe', 'torso',
                                [t9_robe, t9_col] + t9_slv + [t9_belt, t9_tinaa, t9_loot]))

    entries.append(_tk_assemble(f'tk_{sex}_headman_copper_cuffs', 'Repousse Native Copper Tinaa Clan Cuffs', 'gloves',
                                _proud_forearm_cuffs(f'tk_{sex}_headman_copper_cuffs', p_copper, f0=0.52, f1=0.94)))

    entries.append(_tk_assemble(f'tk_{sex}_headman_chilkat_leggings', 'Chilkat-Bordered Mountain-Goat Wool Leggings', 'legs',
                                _tk_trousers(f'tk_{sex}_headman_chilkat_leggings', p_chilkat), legged=True))

    entries.append(_tk_assemble(f'tk_{sex}_headman_potlatch_boots', 'Fur-Cuffed Formline Potlatch Clan Boots', 'feet',
                                boots(f'tk_{sex}_headman_potlatch_boots', P('tk_lignite', 0.07), p_slat_dark,
                                      top=0.40, ease_top=0.022, cuff_paint=p_bear_fur)))

    gid_b9 = f'tk_{sex}_house_chilkat_blanket'
    b9_cape = _tk_chilkat_dorsal_cape(
        f'{gid_b9}_blanket', p_chilkat, host_torso=[t9_robe, t9_belt], z_bot=core.KNEE + 0.06, glute_push=0.108,
    )
    entries.append(_tk_assemble(gid_b9, 'Mountain-Goat & Cedar Chilkat Clan Dancing Blanket', 'back', [b9_cape]))

    # =======================================================================================================
    # TIER 10: `pc_kanopi_reiver` (`0.00`, `pc`) — Oculus of Kanopi Mist-Stalker
    # =======================================================================================================
    gid_h10 = f'tk_{sex}_stormbird_visor_helm'
    h10_bowl = _open_brow_cap(f'{gid_h10}_helm', p_kanopi, f_brow=0.63, f_nape=-0.09, f_top=1.16, ease=0.020)
    h10_vis = _slatted_battle_collar(gid_h10, p_slat_dark)
    p_bk10, _ = _snap_to_part(h10_bowl, a + (b - a) * 0.76 + fwd * 0.11, push=-0.003)
    h10_beak = horn(f'{gid_h10}_stormbird_beak',
                    [p_bk10, p_bk10 + fwd * 0.068 + up * 0.008, p_bk10 + fwd * 0.086 - up * 0.028],
                    0.028, 0.006, p_copper, n=12, rows=6, rigid_joint='Head')
    h10_beak.no_conform = True
    h10_parts = [h10_bowl, h10_vis, h10_beak] + _wide_open_beast_eyes(gid_h10, h10_bowl, f_eye=0.75, span_x=0.048)
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        ph10, _ = _snap_to_part(h10_bowl, a + (b - a) * 0.88 + left * (sgn * 0.078), push=-0.003)
        wing10 = horn(f'{gid_h10}_wing_crest_{tag}',
                      [ph10, ph10 + left * (sgn * 0.048) + up * 0.095 - fwd * 0.022],
                      0.018, 0.006, p_verdigris_metal, n=10, rows=6, rigid_joint='Head')
        wing10.no_conform = True
        h10_parts.append(wing10)
    entries.append(_tk_assemble(gid_h10, 'Fierce Open-Eyed Storm-Bird Kanopi Visor Helm', 'head',
                                h10_parts, covers_hair=True, covers_face=True))

    gid_t10 = f'tk_{sex}_kanopi_hybrid_brigandine'
    t10_brig = cuirass_plate(gid_t10, p_kanopi, trim_paint=p_copper, style='lamellar',
                             z_top=core.TOP - 0.004, z_bot=core.WAIST - 0.058, ease=0.025, faulds=0, n=46, rows=17)[0]
    t10_col = stand_collar(gid_t10, p_slat_dark, high=0.028)
    t10_slv = _tk_sleeves(gid_t10, p_indigo_moreu)
    _pre_expand_trunk_for_sleeves(t10_brig, t10_slv)
    t10_pL = _push_arm_out(pauldron(f'{gid_t10}_pL', L, p_kanopi), L, dr=0.012)
    t10_pR = _push_arm_out(pauldron(f'{gid_t10}_pR', R, p_slat_red), R, dr=0.012)
    t10_sash = _proud_crossed_sash(f'{gid_t10}_sash', p_stolen_celadon, [t10_brig], width=0.066)
    t10_belt = _proud_belt(f'{gid_t10}_belt', core.WAIST - 0.048, core.WAIST + 0.022, p_copper, [t10_brig, t10_sash])
    t10_loot = _looted_eternian_trophy_mask(gid_t10, [t10_brig, t10_belt], side_sgn=-1.0)
    entries.append(_tk_assemble(gid_t10, 'Salvaged Kanopi Titanium & Red-Cypress Slat Brigandine', 'torso',
                                [t10_brig, t10_col] + t10_slv + [t10_pL, t10_pR, t10_sash, t10_belt, t10_loot]))

    entries.append(_tk_assemble(f'tk_{sex}_kanopi_slat_vambraces', 'Kanopi Alloy & Red-Cypress Slat Vambraces', 'gloves',
                                _proud_forearm_cuffs(f'tk_{sex}_kanopi_slat_vambraces', p_kanopi, f0=0.48, f1=0.94)))

    entries.append(_tk_assemble(f'tk_{sex}_reiver_stalker_breeches', 'Reinforced Moreu & Buckskin Mist-Stalker Breeches', 'legs',
                                _tk_trousers(f'tk_{sex}_reiver_stalker_breeches', p_raid_leg), legged=True))

    entries.append(_tk_assemble(f'tk_{sex}_reiver_kanopi_boots', 'Kanopi-Plated Crag-Stalker Warboots', 'feet',
                                boots(f'tk_{sex}_reiver_kanopi_boots', P('tk_lignite', 0.08), p_kanopi, top=0.42, ease_top=0.022)))

    gid_b10 = f'tk_{sex}_kanopi_reiver_rig'
    b10_pad, p_m10 = _dorsal_pad(gid_b10, size=(0.19, 0.040, 0.23), paint=p_kanopi, host_torso=[t10_brig, t10_sash, t10_belt])
    b10_pack, c_b10 = _mount_blob_on_pad(f'{gid_b10}_rig_case', p_m10, 0.012, 0.0, (0.20, 0.072, 0.24), p_slat_dark)
    # Inverted war-slashed Eternian trophy mask & Kanopi alloy grappling fluke mounted on dorsal rig
    b10_trophy = rosette(f'{gid_b10}_loot_mask', c_b10 + BACK_DIR * 0.036, BACK_DIR, np.array([0.0, 0.0, -1.0]),
                         0.045, P('tk_loot_bronze', 0.03, [B('top', 0.0, 0.24, 'solid', 'tk_cinnabar')], fabric='metal.bronze'),
                         n=8, thick=0.012, rigid_joint='Spine2')
    b10_grap = horn(f'{gid_b10}_grapnel',
                    [c_b10 + np.array([0.0, 0.0, 0.09]), c_b10 + np.array([0.0, 0.018, 0.19])],
                    0.022, 0.034, p_kanopi, n=10, rows=5, rigid_joint='Spine2')
    entries.append(_tk_assemble(gid_b10, 'Kanopi Grappling-Rig & Inverted Eternian Trophy Pack', 'back',
                                _mark_rigid_dorsal(b10_pad + [b10_pack, b10_trophy, b10_grap])))

    # =======================================================================================================
    # TIER 11: `hero_stormbird_warleader` (`0.00`, `important_npc`) — Unconquered Chasi-Noow Warleader
    # =======================================================================================================
    gid_h11 = f'tk_{sex}_noow_warchief_helm'
    p_wc_wood = P('tk_veilcedar_dk', 0.04, [
        B('bottom', 0.0, 0.05, 'solid', 'tk_copper'),
        B('top', 0.0, 0.04, 'solid', 'tk_verdigris_hi'),
    ], [
        PN(0.0, 1.0, 'tk_formline_crest', 'tk_cinnabar', 'tk_lignite', 0.22),
    ], fabric='armor.lamellar.horn')
    h11_bowl = _open_brow_cap(f'{gid_h11}_helm', p_wc_wood, f_brow=0.63, f_nape=-0.09, f_top=1.17, ease=0.021)
    h11_collar = _slatted_battle_collar(gid_h11, p_wc_wood)
    p_bk11, _ = _snap_to_part(h11_bowl, a + (b - a) * 0.77 + fwd * 0.11, push=-0.003)
    h11_beak = horn(f'{gid_h11}_stormbird_beak',
                    [p_bk11, p_bk11 + fwd * 0.078 + up * 0.010, p_bk11 + fwd * 0.098 - up * 0.030],
                    0.030, 0.007, P('tk_cinnabar', 0.03, [B('top', 0.0, 0.3, 'solid', 'tk_copper')], fabric='metal.bronze'),
                    n=12, rows=6, rigid_joint='Head')
    h11_beak.no_conform = True
    h11_parts = [h11_bowl, h11_collar, h11_beak] + _wide_open_beast_eyes(gid_h11, h11_bowl, f_eye=0.76, span_x=0.050)
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        ph11, _ = _snap_to_part(h11_bowl, a + (b - a) * 0.87 + left * (sgn * 0.082), push=-0.003)
        fin11 = horn(f'{gid_h11}_copper_fin_{tag}',
                     [ph11, ph11 + left * (sgn * 0.055) + up * 0.135 - fwd * 0.028],
                     0.022, 0.007, p_verdigris_metal, n=10, rows=6, rigid_joint='Head')
        fin11.no_conform = True
        h11_parts.append(fin11)
    entries.append(_tk_assemble(gid_h11, 'Chasi-Noow Storm-Bird & Bear Open-Eyed War-Helm', 'head',
                                h11_parts, covers_hair=True, covers_face=True))

    gid_t11 = f'tk_{sex}_warchief_war_panoply'
    p_wc_panoply = P('tk_copper', 0.03, [
        B('bottom', 0.0, 0.06, 'solid', 'tk_verdigris_hi'),
        B('top', 0.0, 0.04, 'solid', 'tk_lignite'),
    ], [
        PN(0.0, 1.0, 'tk_formline_slats', 'tk_cinnabar', 'tk_copper', 0.20),
    ], fabric='metal.bronze')
    t11_cuir = cuirass_plate(gid_t11, p_wc_panoply, trim_paint=p_verdigris_metal, style='lamellar',
                             z_top=core.TOP - 0.004, z_bot=core.WAIST - 0.058, ease=0.026, faulds=0, n=46, rows=18)[0]
    t11_col = stand_collar(gid_t11, p_wc_wood, high=0.030)
    t11_slv = _tk_sleeves(gid_t11, p_chilkat)
    _pre_expand_trunk_for_sleeves(t11_cuir, t11_slv)
    t11_pL = _push_arm_out(pauldron(f'{gid_t11}_pL', L, p_wc_wood), L, dr=0.013)
    t11_pR = _push_arm_out(pauldron(f'{gid_t11}_pR', R, p_wc_wood), R, dr=0.013)
    t11_belt = _proud_belt(f'{gid_t11}_belt', core.WAIST - 0.048, core.WAIST + 0.024, p_verdigris_metal, [t11_cuir])
    t11_tinaa = _tinaa_copper_pectoral(gid_t11, [t11_cuir], core.CHEST + 0.024)
    t11_loot = _looted_eternian_trophy_mask(gid_t11, [t11_cuir, t11_belt], side_sgn=1.0)
    entries.append(_tk_assemble(gid_t11, 'Gilded Native Copper & Red-Cypress Chasi-Noow War-Panoply', 'torso',
                                [t11_cuir, t11_col] + t11_slv + [t11_pL, t11_pR, t11_belt, t11_tinaa, t11_loot]))

    entries.append(_tk_assemble(f'tk_{sex}_warchief_copper_gauntlets', 'Repousse Copper & Red-Cypress Warleader Gauntlets', 'gloves',
                                _sealed_full_gloves(f'tk_{sex}_warchief_copper_gauntlets', p_wc_panoply,
                                                    leathery(P('tk_veilcedar_dk', 0.05, fabric='leather.cuir_bouilli')),
                                                    knuckle_paint=p_verdigris_metal, ring_paint=p_copper)))

    entries.append(_tk_assemble(f'tk_{sex}_warchief_chilkat_greaves', 'Chilkat-Panelled Chasi-Noow War-Breeches', 'legs',
                                _tk_trousers(f'tk_{sex}_warchief_chilkat_greaves', p_chilkat), legged=True))

    entries.append(_tk_assemble(f'tk_{sex}_warchief_noow_warboots', 'Bear-Fur & Copper-Splint Chasi-Noow Warboots', 'feet',
                                boots(f'tk_{sex}_warchief_noow_warboots', P('tk_lignite', 0.08), p_wc_wood,
                                      top=0.44, ease_top=0.023, cuff_paint=p_bear_fur)))

    gid_b11 = f'tk_{sex}_warchief_chilkat_mantle'
    p_war_mantle = P('tk_lignite', 0.04, [
        B('bottom', 0.0, 0.12, 'rays', 'tk_weld_gold', 'tk_cinnabar', 0.024),
        B('top', 0.0, 0.05, 'solid', 'tk_copper'),
    ], [
        PN(0.0, 1.0, 'tk_chilkat_crest', 'tk_cinnabar', 'tk_lignite', 0.24),
    ], fabric=WOOL)
    b11_cape = _tk_chilkat_dorsal_cape(f'{gid_b11}_mantle', p_war_mantle, host_torso=[t11_cuir, t11_belt], z_bot=core.KNEE + 0.05)
    entries.append(_tk_assemble(gid_b11, 'Storm-Bird & Bear Painted Chilkat War-Mantle', 'back', [b11_cape]))

    return entries


# ===========================================================================================================
# 4. LOCAL BOOT-OVER-TROUSER SHAFT CONFORMER (`Gate 7` & `Gate 7B` CLEAN)
# ===========================================================================================================
def _write_glb_pos(glb_path, j_obj, raw_b, acc_idx, P_new):
    ac = j_obj['accessors'][acc_idx]
    bv = j_obj['bufferViews'][ac['bufferView']]
    off = bv.get('byteOffset', 0) + ac.get('byteOffset', 0)
    arr = np.ascontiguousarray(P_new, dtype=np.float32)
    raw_b[off:off + arr.nbytes] = arr.tobytes()
    ac['min'] = [float(x) for x in arr.min(axis=0)]
    ac['max'] = [float(x) for x in arr.max(axis=0)]
    js = json.dumps(j_obj, separators=(',', ':')).encode()
    js += b' ' * ((-len(js)) % 4)
    with open(glb_path, 'wb') as f:
        f.write(struct.pack('<III', 0x46546C67, 2, 28 + len(js) + len(raw_b)))
        f.write(struct.pack('<II', len(js), 0x4E4F534A) + js + struct.pack('<II', len(raw_b), 0x004E4942) + bytes(raw_b))


def _conform_local_manifest_glbs(kit_entries, peoples_entry):
    """Ensure every closed boot shaft clears its paired legged trouser ankle by `+5..18 mm` (`Gate 7` & `7B` clean)."""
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
                nc_f, lbl_f = connected_components(
                    csr_matrix((np.ones(len(re_f), dtype=np.int8), (re_f, ce_f)), shape=(len(Pf), len(Pf))),
                    directed=False,
                )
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
                                    r_req = float(rl[sec].max()) + 0.0055
                                    r_cap = float(rl[sec].max()) + 0.0185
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
# 5. COMPLETE 12-TIER `timpar_kuran` PEOPLES ENTRY & MANIFEST VALIDATOR
# ===========================================================================================================
TIMPAR_KURAN_TIERS = [
    ['mist_forager',             0.14],
    ['salmon_weir_fisher',       0.14],
    ['cypress_totem_carver',     0.11],
    ['veil_elk_hunter',          0.13],
    ['veilpass_mist_raider',     0.10],
    ['clack_slat_foot',          0.11],
    ['noow_slat_champion',       0.08],
    ['contraband_factor',        0.07],
    ['iomante_kamuy_shaman',     0.06],
    ['plank_house_headman',      0.06],
    ['pc_kanopi_reiver',         0.00],
    ['hero_stormbird_warleader', 0.00],
]

TIMPAR_KURAN_TIER_LABELS = {
    'mist_forager':             'Cloud-Fern & Salmonberry Gatherer',
    'salmon_weir_fisher':       'U-Valley Salmon-Weir & Cise Fisher',
    'cypress_totem_carver':     'Timpar-Cise Plank & Totem-Mouth Adze Carver',
    'veil_elk_hunter':          'Moss-Glade Veil-Elk & Bear-Track Archer',
    'veilpass_mist_raider':     'Veilpass Whiteout Caravan Ambusher',
    'clack_slat_foot':          'Chasi-Noow Red-Cypress Clack-Armour Heavy Foot',
    'noow_slat_champion':       'Chasi-Noow Snarling-Casque Heavy Slat Champion',
    'contraband_factor':        'Cousin-Fence Smuggler of Stolen Eternian Porcelain & Tea',
    'iomante_kamuy_shaman':     'Iomante Bear-Rite & Inau Spirit-Caller',
    'plank_house_headman':      'Timpar-Cise House-Frontal Crest Master',
    'pc_kanopi_reiver':         'Oculus of Kanopi Mist-Stalker (PC)',
    'hero_stormbird_warleader': 'Unconquered Chasi-Noow Warleader',
}

_TIER_HOLDS = {
    'veil_elk_hunter':          {'L': 'msh_timpar_baleen_bow'},
    'veilpass_mist_raider':     {'R': 'msh_timpar_double_dagger'},
    'clack_slat_foot':          {'R': 'msh_timpar_totem_warclub', 'L': 'msh_timpar_formline_shield'},
    'noow_slat_champion':       {'R': 'msh_timpar_totem_warclub'},
    'plank_house_headman':      {'R': 'msh_timpar_totem_warclub'},
    'pc_kanopi_reiver':         {'R': 'msh_timpar_double_dagger', 'L': 'msh_timpar_formline_shield'},
    'hero_stormbird_warleader': {'R': 'msh_timpar_totem_warclub', 'L': 'msh_timpar_formline_shield'},
}

_TIER_SPECS = [
    # (tier_id, head, torso, gloves, legs, feet, back, covers_face, char_type)
    ('mist_forager',             'spruce_rain_hat',      'forager_attus_tunic',      'forager_bark_wraps',        'forager_bark_leggings',      'forager_moccasin_boots', 'bentwood_forage_box',       False, None),
    ('salmon_weir_fisher',       'weir_fisher_hat',      'cypress_bark_raincape',    'fisher_twine_cuffs',        'fisher_wading_kilt',         'weir_wading_sandals',    'salmon_weir_creel',         False, None),
    ('cypress_totem_carver',     'totem_carver_visor',   'carver_apron_coat',        'carver_leather_bracers',    'carver_attus_trousers',      'carver_work_boots',      'red_cypress_hod',           False, None),
    ('veil_elk_hunter',          'kamuy_fur_hood',       'elk_hunt_coat',            'archer_baleen_bracers',     'hunter_buckskin_leggings',   'hunter_stalker_boots',   'baleen_quiver_pack',        False, None),
    ('veilpass_mist_raider',     'raven_crest_helm',     'mist_ambusher_vest',       'raider_copper_bracers',     'raider_mist_trousers',       'raider_crag_boots',      'mist_raider_shield_pack',   False, None),
    ('clack_slat_foot',          'kamuy_bear_casque',    'clack_slat_cuirass',       'slat_vambraces',            'slat_war_breeches',          'slat_greave_boots',      'formline_plank_backshield', True,  None),
    ('noow_slat_champion',       'snarling_slat_casque', 'heavy_slat_coat',          'heavy_slat_vambraces',      'buckskin_war_leggings',      'moccasin_warboots',      'totem_war_trophy_rack',     True,  None),
    ('contraband_factor',        'factor_potlatch_hat',  'contraband_brocade_coat',  'factor_copper_cuffs',       'factor_moreu_trousers',      'factor_pass_boots',      'porcelain_crate_pack',      False, None),
    ('iomante_kamuy_shaman',     'inau_kaen_crown',      'iomante_shaman_robe',      'puffin_inau_cuffs',         'shaman_ceremonial_trousers', 'shaman_bearfur_boots',   'kanopi_shaman_pack',        False, None),
    ('plank_house_headman',      'potlatch_ring_hat',    'house_chilkat_robe',       'headman_copper_cuffs',      'headman_chilkat_leggings',   'headman_potlatch_boots', 'house_chilkat_blanket',     False, None),
    ('pc_kanopi_reiver',         'stormbird_visor_helm', 'kanopi_hybrid_brigandine', 'kanopi_slat_vambraces',     'reiver_stalker_breeches',    'reiver_kanopi_boots',    'kanopi_reiver_rig',         True,  'pc'),
    ('hero_stormbird_warleader', 'noow_warchief_helm',   'warchief_war_panoply',     'warchief_copper_gauntlets', 'warchief_chilkat_greaves',   'warchief_noow_warboots', 'warchief_chilkat_mantle',   True,  'important_npc'),
]


def _timpar_outfits_for_sex(sex):
    out = {}
    for tid, h_s, t_s, g_s, l_s, f_s, b_s, cov_f, ctype in _TIER_SPECS:
        d = {
            'head': f'tk_{sex}_{h_s}',
            'torso': f'tk_{sex}_{t_s}',
            'gloves': f'tk_{sex}_{g_s}',
            'legs': f'tk_{sex}_{l_s}',
            'feet': f'tk_{sex}_{f_s}',
            'back': f'tk_{sex}_{b_s}',
        }
        if cov_f:
            d['beard'] = None
        if ctype:
            d['type'] = ctype
        if tid in _TIER_HOLDS:
            d['hold'] = dict(_TIER_HOLDS[tid])
        out[tid] = d
    return out


def build_timpar_kuran_peoples_entry():
    return {
        'id': 'timpar_kuran',
        'name': 'Timpar-Kuran (Veiled Mountains)',
        'note': (
            'The unconquered, raiding "Timber-Clans" of the Veiled Mountains temperate-boreal mist U-valleys '
            'around the ruined Kanopi arcology (LORE.md S6.25; kits/timpar-kuran/PLAN.md): 65% Pacific-Northwest / '
            'Tlingit + 35% Rainforest Jomon / Ainu synthesis speaking Utari-Tuka, building split red-cypress '
            'Timpar-Cise plank-halls and Chasi-Noow log-crib ridge forts, weaving mountain-goat Chilkat blankets '
            'and elm-bark attus robes, fighting in red-cypress clack-armour and fierce wide-open copper/nephrite-eyed '
            'Bear, Storm-Bird & Raven war casques (deliberately mocking Eternia\'s closed eyes) while mounting '
            'inverted, war-painted Eternian bronze ancestor masks and fencing hijacked Veilpass caravan loot to '
            'their Hayrant cousins (11 tiers at 100% M+F parity; tools/garments/cultures/timpar_kuran.py).'
        ),
        'ancestry': {
            'african': [0.05, 0.20],
            'asian': [0.55, 0.85],
            'caucasian': [0.10, 0.35],
        },
        'skin': ['#e2c4a8', '#cfa888', '#b98e6d', '#9e7455'],
        'hair': ['#100d0b', '#1a1411', '#261d18'],
        'eyes': ['#26180f', '#382315', '#4c311d'],
        'grey': 0.50,
        'beard': 0.45,
        'morph': {
            'muscle': [0.10, 0.60],
            'weight': [0.0, 0.45],
        },
        'styles': {
            'male': [
                'long01', 'braid01', 'ponytail01', 'short02',
                'punkduck_alpha7_long', 'fourstrandbraid',
            ],
            'female': [
                'long01', 'braid01', 'ponytail01', 'fourstrandbraid',
                'hair_f1_03_twin_shoulder_braids', 'hair_f5_07_thick_twin_dutch_braids',
            ],
        },
        'tiers': TIMPAR_KURAN_TIERS,
        'tier_shares': dict(TIMPAR_KURAN_TIERS),
        'tier_labels': TIMPAR_KURAN_TIER_LABELS,
        'outfits': {
            'male': _timpar_outfits_for_sex('m'),
            'female': _timpar_outfits_for_sex('f'),
        },
    }


def build_timpar_kuran_kit():
    entries = []
    with timpar_motif_scope():
        for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
            set_body(body_id)
            entries.extend(_build_all_tiers_for_sex(sex))
    return entries


build_timpar_kuran_wardrobe = build_timpar_kuran_kit


def _validate_manifest(kit_entries, peoples_entry):
    share_sum = sum(sh for _, sh in peoples_entry['tiers'])
    assert abs(share_sum - 1.0) < 1e-9, f'Timpar-Kuran shares sum to {share_sum}, expected 1.000'
    assert len(kit_entries) == 144, f'Expected 144 pieces (72 M + 72 F), got {len(kit_entries)}'
    by_body_id = {}
    for ent in kit_entries:
        b_id, gid = ent.get('_body'), ent.get('id')
        assert b_id in ('mpfb_male', 'mpfb_female'), f'Invalid _body on {gid}: {b_id}'
        assert gid.startswith('tk_'), f'Piece {gid} must start with tk_'
        assert ent.get('culture') == 'timpar_kuran', f'Unexpected culture on {gid}'
        assert ent.get('made_by') == 'garments', f'Missing made_by=garments on {gid}'
        key = (b_id, gid)
        assert key not in by_body_id, f'Duplicate entry {key}'
        by_body_id[key] = ent
        glb_p = ROOT / ent['glb']
        morph_p = glb_p.with_suffix('.morph.bin')
        assert glb_p.exists() and glb_p.stat().st_size > 500, f'Missing GLB {glb_p}'
        assert morph_p.exists() and morph_p.stat().st_size > 64, f'Missing morph.bin {morph_p}'

    for sex_k, b_id in (('male', 'mpfb_male'), ('female', 'mpfb_female')):
        assert len(peoples_entry['outfits'][sex_k]) == 12
        for tid, of in peoples_entry['outfits'][sex_k].items():
            for sl in ('head', 'torso', 'gloves', 'legs', 'feet', 'back'):
                pid = of[sl]
                assert (b_id, pid) in by_body_id, f'Missing {b_id} piece {pid} in {tid}.{sl}'
                assert by_body_id[(b_id, pid)]['slot'] == sl


def main():
    t0 = time.perf_counter()
    kit_entries = build_timpar_kuran_kit()
    peoples_entry = build_timpar_kuran_peoples_entry()
    _conform_local_manifest_glbs(kit_entries, peoples_entry)
    _validate_manifest(kit_entries, peoples_entry)

    manifest_path = CULTURES_DIR / 'timpar_kuran_manifest.json'
    manifest_path.write_text(json.dumps({
        'culture': 'timpar_kuran',
        'total_pieces': len(kit_entries),
        'kit_entries': kit_entries,
        'peoples_entry': peoples_entry,
    }, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = sum(1 for e in kit_entries if e['_body'] == 'mpfb_male')
    n_f = sum(1 for e in kit_entries if e['_body'] == 'mpfb_female')
    print(f'Successfully built {len(kit_entries)} Timpar-Kuran pieces ({n_m} male, {n_f} female) across 12 tiers in {dt:.2f}s.')
    print(f'Saved manifest -> {manifest_path}')


if __name__ == '__main__':
    main()
