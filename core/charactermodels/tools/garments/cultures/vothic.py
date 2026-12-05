"""Vothic Kingdom (`chichani`) + Twin Arcologies & Crown Auxiliaries (`voth_arcologies`) Wardrobe Kit.

Implements the complete 23-tier Vothic realm wardrobe across BOTH `mpfb_male` and `mpfb_female`
at 100% M/F parity (`268` procedural pieces + `tzintzun_sovereign` Meshy integration):

A. `chichani` — Chichani · Vothic Kingdom (16 tiers, prefix `vth_{m,f}_*`):
   Pillar I — Old-Style Heartland (`Shim / Driyan / Azoth`, `region='heartland'`):
     1. `shim_reedcutter`       — Shim Blïtrit Dye-Vat & Chinampa Peasant
     2. `driyan_clan_elder`     — Driyan Kingsmoot Patrician & Shumari-Script Archivist
     3. `azoth_dres_overseer`   — Azoth (Dres-Style) Blïtrit Estate Master & Slave-Taker
     4. `azoth_march_warden`    — Azoth Shumar/Dalab Borderland Marcher-Warrior
     5. `heartland_fire_cantor` — Old Heartland Archaic Solstice Cantor & Sacrificer
     6. `heartland_sipahi`      — Shim / Driyan Old-Style Ichcahuipilli Retainer
   Pillar II — Inner Crater & Imperial Temple Core (`Voth / Almua / Zey'danin`, `region='inner_crater' | 'temple_core'`):
     7. `voth_canton_citizen`   — Voth Causeway Artisan & Canal Guildsman
     8. `almua_port_factor`     — Almua & Temora Arsenal & Spice-Port Purser
     9. `zeydanin_colonist`     — Zey'danin Throne-Gate Settler & Ranj Planter
    10. `voth_palace_pasha`     — Voth Palace-Canton Patrician / Pasha
    11. `caldera_scout`         — Inner Crater Ash-Waste Outrider & Secret-Police Hound
    12. `chosen_janissary`      — Chosen of Tzintzun Solar Janissary Guard
    13. `temple_ordinator`      — Temple Ordinator & Secret Police (Iconic Golden Ancestor War-Mask)
    14. `sun_high_priest`       — Temple Canton Crimson-and-Gold High Hierophant
    15. `grey_penitent`         — Temple Canton Ash-Smeared Grey Penitent Flagellant (LORE.md §6.12)
    16. `tzintzun_sovereign`    — Tzintzun, Undying Son of the Sun (cloth-sim regalia + dorsal sun-halo + Meshy mask/limbs)

B. `voth_arcologies` — Drum & Torus · Twin Arcologies & Crown Auxiliaries (7 tiers, prefix `arc_{m,f}_*`):
   Pillar III-A — Unassimilated Arcology Civilians (`Drum` Vinvolk & `Torus` Rinkvolk):
    17. `drum_fin_rigger`       — Drum (Vinvolk) Sky-Gate Hoistman & Concrete-Fin Rigger
    18. `torus_ring_terracer`   — Torus (Rinkvolk) Forest-Ring Orchardist & Granary Miller
    19. `arcology_client_chief` — Drïm / Tors Court-Hall Client Chief
   Pillar III-B — Scrap-Vothic Arcology Militias (Mad Max / Fallout Salvage × Crude Vothic Imitation):
    20. `scrap_vothic_militia`  — Drum / Torus Tyre-Rampart "Scrap-Ordinator" Watch
    21. `scrap_vothic_enforcer` — Drïm Chief's Sky-Gate Heavy Shock-Guard
   Pillar IV — Vothic Crown Auxiliaries (`Islander` & `Scyvoi` Levies):
    22. `aux_islander_marine`   — Hetānini / Almua Islander Bireme Marine & Port Guard
    23. `aux_scyvoi_outrider`   — Scyvoi Frontier Paid Nomad / Lizard-Rider Levy

Strict Canon & Geometry Invariants:
- Equal ⅓ Mesoamerican + ⅓ Classical Ottoman + ⅓ Morrowind Dunmer synthesis on `chichani`.
- STRICTLY ZERO House Redoran bulbous raw-chitin bug-carapaces (`dunmer_bonemold`, `crab_carapace`,
  `armor.lamellar.chitin` are banned): rigid Dunmer armor in Voth is smooth architectural molded
  ash-resin & calcined bone-paste inlaid with brass/gold geometric filigree over quilted cotton.
- Manifest-only standalone build (`tools/garments/cultures/vothic_manifest.json`) without mutating
  shared `kit.json` or `peoples.json`.
"""
from contextlib import contextmanager
import gc
import json
import math
import os
import struct
import sys
import time
from pathlib import Path

os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
os.environ.setdefault('MKL_NUM_THREADS', '1')
os.environ.setdefault('OMP_NUM_THREADS', '1')

import numpy as np
from scipy.sparse import csr_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree

CULTURES_DIR = Path(__file__).resolve().parent
ROOT = CULTURES_DIR.parents[2]  # core/charactermodels
if str(ROOT / 'tools') not in sys.path:
    sys.path.insert(0, str(ROOT / 'tools'))

import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import (  # noqa: E402
    Part, J, L, R, set_body, spine_at, first_hit, head_frame,
    surface_out, chest_front, assemble_garment,
)
from garments.paint import P, B, PN, C, COTTON, WOOL, leathery, sample_cultural_tex  # noqa: E402
from garments.types.torso import (  # noqa: E402
    torso_tube, collar, stand_collar, collar_disc, cape, tabard, crossed_sash, band, pauldron,
)
from garments.types.armor import (  # noqa: E402
    cuirass_plate, gorget_guard, articulated_pauldron, articulated_pauldrons,
    hinged_tassets, sculpted_vambraces, sculpted_greaves,
)
from garments.types.limbs import limb_tube, sleeve, sleeves, trousers, skirt, full_gloves  # noqa: E402
from garments.types.footwear import boots, sandal  # noqa: E402
from garments.types.headgear import (  # noqa: E402
    head_landmarks_exact, sculpted_faceplate, hood, brim,
    tower_hat, conical_hat, crown_band, fan, crest, horn, turban,
)
from garments.types.accoutrements import (  # noqa: E402
    blob, belt_sash, pouch_belt, sash_with_tail, button_row, pendants, tube, rosette, tassel,
)


# ===========================================================================================================
# SCOPED VOTHIC & ARCOLOGY PALETTE + ANTI-REDORAN CHITIN GUARDRAIL
# ===========================================================================================================
VTH_COLORS = {
    'vth_blitrit':      (0.210, 0.045, 0.270),  # Saturated Imperial Blïtrit blood-reed purple
    'vth_oldplum':      (0.165, 0.075, 0.145),  # Weathered Heartland soot-faded Blïtrit plum
    'vth_ashwhite':     (0.890, 0.870, 0.840),  # Vothic ash-white diamond blazon & tax-tally white
    'vth_tzungold':     (0.880, 0.660, 0.200),  # Gleaming Tzun solar gold
    'vth_oldbrass':     (0.560, 0.430, 0.190),  # Tarnished antique Heartland brass
    'vth_bonepaste':    (0.760, 0.650, 0.460),  # Smooth architectural calcined bone-paste (non-chitin!)
    'vth_ebonresin':    (0.088, 0.084, 0.095),  # Matte ebony molded caldera ash-resin
    'vth_indoverd':     (0.085, 0.380, 0.285),  # High-Indoril Ordinator temple emerald-verdigris
    'vth_porphyry':     (0.460, 0.052, 0.088),  # Temple Canton porphyry-crimson
    'vth_reedolive':    (0.310, 0.340, 0.200),  # Lake of Shim & Azoth marsh-reed olive
    'vth_ichca':        (0.800, 0.750, 0.630),  # Brine-hardened unbleached ichcahuipilli cotton ecru
    'vth_almuaindigo':  (0.070, 0.120, 0.260),  # Sea-waxed Almua & Temora maritime indigo
    'vth_ashochre':     (0.580, 0.420, 0.240),  # Zey'danin volcanic-ash ochre
    'vth_penitentgrey': (0.340, 0.330, 0.320),  # Ash-smeared Grey Penitent sackcloth grey
    'vth_dalabjade':    (0.110, 0.460, 0.320),  # Captured Dalabite frontier greenstone trophy jade
    'arc_canvas':       (0.440, 0.450, 0.420),  # Reclaimed Ancient polymer utility canvas grey
    'arc_alloy':        (0.720, 0.750, 0.770),  # Salvaged brushed Ancient arcology louver alloy
    'arc_tyre':         (0.105, 0.105, 0.115),  # Vulcanized truck-tyre & conveyor rubber
    'arc_rustplate':    (0.380, 0.195, 0.115),  # Rusted wasteland road-plate steel
    'arc_tapa':         (0.740, 0.630, 0.460),  # Hetānini Sikau bark-cloth tapa
}

FORBIDDEN_CHITIN_TOKENS = {
    'dunmer_bonemold',
    'crab_carapace',
    'iziz_chitin_scale',
    'armor.lamellar.chitin',
    'chitin.shroudant.bronze',
}

VTH_CUSTOM_MOTIFS = {
    'vth_blitrit_diamond',
    'vth_ash_resin_inlay',
    'vth_xicalcoliuhqui_fret',
    'vth_ott_kemha',
    'vth_ordinator_emerald',
    'vth_dres_kaunakes',
    'arc_scrap_diamond',
    'arc_tyre_ichca',
    'arc_tapa_diamond',
    'arc_scyvoi_khilat',
}


def _vth_custom_motif(style, w, h, fg, bg, aspect=1.0):
    base_style = style.split(':')[0]
    H = max(int(h), 1)
    W = max(int(w), 1)
    img = np.empty((H, W, 3), dtype=np.float64)
    img[:] = bg
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / W
    v = (yy + 0.5) / H

    if base_style == 'vth_blitrit_diamond':
        # Ash-white Vothic diamond blazon + Daedric-Georgian thorn border on deep Blïtrit purple
        nx = max(2.0, round(3.2 * max(aspect, 0.45)))
        ny = max(1.0, round(2.2 / max(aspect, 0.45)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = ((v * ny) % 1.0 - 0.5) * 2.0
        d = np.abs(gu) + np.abs(gv)
        outer_d = (d > 0.56) & (d < 0.76)
        inner_d = d < 0.26
        thorn = (np.abs(gu) < 0.08) & (np.abs(gv) < 0.88)
        rail = (v < 0.07) | (v > 0.93)
        img[outer_d | inner_d | thorn] = C['vth_ashwhite']
        img[rail] = fg
        broc = sample_cultural_tex('tex.voth_blitrit_brocade', W, H, fg, bg, pal_blend=0.25)
        img = 0.56 * img + 0.44 * broc

    elif base_style == 'vth_ash_resin_inlay':
        # Smooth architectural calcined bone-paste / ash-resin plates inlaid with geometric brass filigree
        # (STRICTLY non-chitin: crisp straight bevelled rectangular/chevron masonry courses + diamond rivets)
        ny = max(3.0, round(4.5 / max(aspect, 0.45)))
        nx = max(2.0, round(3.5 * max(aspect, 0.45)))
        gv = (v * ny) % 1.0
        row = np.floor(v * ny).astype(int)
        gu = ((u * nx + 0.5 * (row % 2)) % 1.0 - 0.5) * 2.0
        # Smooth matte plate highlight & crisp recessed mortar/bevel joint
        joint = (gv < 0.08) | (gv > 0.92) | (np.abs(gu) > 0.90)
        inlay_frame = ((gv >= 0.14) & (gv < 0.21)) | ((gv > 0.79) & (gv <= 0.86)) | (
            (np.abs(gu) > 0.76) & (np.abs(gu) <= 0.84) & (gv >= 0.14) & (gv <= 0.86)
        )
        d_ctr = np.abs(gu) + np.abs((gv - 0.5) * 2.0)
        diamond_boss = (d_ctr > 0.26) & (d_ctr < 0.40)
        img[:] = bg
        img[(gv >= 0.08) & (gv < 0.14)] = np.clip(np.asarray(bg) * 1.12, 0.0, 1.0)
        img[joint] = np.asarray(bg) * 0.52
        img[inlay_frame | diamond_boss] = fg

    elif base_style == 'vth_xicalcoliuhqui_fret':
        # Mesoamerican stepped xicalcoliuhqui spiral fret + Tzun solar border
        nx = max(2.0, round(4.0 * max(aspect, 0.45)))
        gu = (u * nx) % 1.0
        gv = v
        # Stepped diagonal terrace + hooked spiral block
        step_idx = np.floor(gu * 6.0)
        v_step = step_idx / 6.0
        step_band = (np.abs(gv - (0.18 + 0.64 * v_step)) < 0.13) | (
            (gu > 0.52) & (gu < 0.86) & (gv > 0.24) & (gv < 0.62) & ((np.abs(gu - 0.70) > 0.08) | (np.abs(gv - 0.43) > 0.08))
        )
        selv = (gv < 0.10) | (gv > 0.90)
        img[step_band | selv] = fg
        kilim = sample_cultural_tex('tex.voth_kilim', W, H, fg, bg, pal_blend=0.28)
        img = 0.58 * img + 0.42 * kilim

    elif base_style == 'vth_ott_kemha':
        # Classical Ottoman kemha / çatma ogival silk brocade with solar tulip medallions
        nx = max(2.0, round(3.0 * max(aspect, 0.45)))
        ny = max(2.0, round(3.0 / max(aspect, 0.45)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = ((v * ny) % 1.0 - 0.5) * 2.0
        ogive = np.abs(np.abs(gu) + (gv ** 2) * 0.85 - 0.78) < 0.10
        r_med = np.hypot(gu * 0.95, gv * 1.15)
        tulip = (r_med < 0.42) & ((r_med > 0.24) | (np.abs(gu) < 0.09))
        crown_pts = (gv < -0.15) & (gv > -0.52) & (np.abs(np.abs(gu) - 0.20) < 0.06)
        img[ogive | tulip | crown_pts] = fg
        img[r_med < 0.14] = C['vth_blitrit']
        fil = sample_cultural_tex('tex.voth_filigree', W, H, fg, bg, pal_blend=0.24)
        img = 0.50 * img + 0.50 * fil

    elif base_style == 'vth_ordinator_emerald':
        # High-Indoril × Aztec emerald-and-gold temple frieze with Dhelv diamond seals
        nx = max(2.0, round(3.4 * max(aspect, 0.45)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v - 0.5) * 2.0
        d = np.abs(gu) + np.abs(gv)
        frame_g = (np.abs(gv) > 0.80) | ((d > 0.62) & (d < 0.78))
        sun_rays = (d < 0.58) & ((np.abs(gu) < 0.08) | (np.abs(gv) < 0.08) | (np.abs(np.abs(gu) - np.abs(gv)) < 0.07))
        img[frame_g | sun_rays] = fg
        img[d < 0.22] = C['vth_ashwhite']
        frz = sample_cultural_tex('tex.voth_ordinator_frieze', W, H, fg, bg, pal_blend=0.22)
        img = 0.48 * img + 0.52 * frz

    elif base_style == 'vth_dres_kaunakes':
        # Azoth frontier Shumari-captured kaunakes stepped wool-tuft & bronze-lapis tiraz trim
        nx = max(4.0, round(8.0 * max(aspect, 0.5)))
        ny = max(2.0, round(3.0 / max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v * ny) % 1.0
        tuft = (np.abs(gu) < 0.72 - 0.35 * gv) & (gv > 0.12)
        top_bar = v < 0.16
        img[tuft] = fg
        img[top_bar] = C['cobalt']
        tiraz = sample_cultural_tex('tex.shumari_sumaru_tiraz', W, H, fg, bg, pal_blend=0.26)
        img = 0.55 * img + 0.45 * tiraz

    elif base_style == 'arc_scrap_diamond':
        # Mad Max / Fallout rusted road-plate stenciled with rough dripping ash-white Vothic diamond & splashed purple
        tread = sample_cultural_tex('tex.salvage_tread_plate', W, H, C['iron'], bg, pal_blend=0.35)
        img = tread.copy()
        cu = (u - 0.5) * 2.0
        cv = (v - 0.44) * 2.0
        # Splashed ragged Blïtrit purple backing blotch
        blotch = np.hypot(cu * 0.9, cv * 0.95) < (0.72 + 0.08 * np.sin(u * 19.0 + v * 13.0))
        img[blotch] = 0.30 * img[blotch] + 0.70 * np.asarray(C['vth_blitrit'])
        # Crude hand-brushed ash-white Vothic diamond + paint drips running down (+v)
        d = np.abs(cu) * 1.05 + np.abs(cv)
        brush_jit = 0.045 * np.sin(u * 31.0) * np.cos(v * 23.0)
        diam = ((d > 0.30 + brush_jit) & (d < 0.58 + brush_jit)) | (d < 0.13)
        drip1 = (np.abs(cu + 0.18) < 0.035) & (v > 0.58) & (v < 0.88)
        drip2 = (np.abs(cu - 0.06) < 0.030) & (v > 0.64) & (v < 0.94)
        drip3 = (np.abs(cu - 0.24) < 0.026) & (v > 0.55) & (v < 0.80)
        img[diam | drip1 | drip2 | drip3] = C['vth_ashwhite']

    elif base_style == 'arc_tyre_ichca':
        # Heavy vulcanized truck-tyre tread & wire-laced conveyor-belt ichcahuipilli brigandine
        nx = max(3.0, round(5.5 * max(aspect, 0.45)))
        ny = max(4.0, round(6.5 / max(aspect, 0.45)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v * ny) % 1.0
        lug = np.abs(gv - 0.5 - 0.28 * np.abs(gu)) < 0.20
        wire = (np.abs(gu) > 0.86) & (np.abs(gv - 0.5) < 0.16)
        img[:] = bg
        img[lug] = np.clip(np.asarray(bg) * 1.45 + 0.03, 0.0, 1.0)
        img[wire] = fg
        trd = sample_cultural_tex('tex.salvage_tread_plate', W, H, fg, bg, pal_blend=0.40)
        img = 0.62 * img + 0.38 * trd

    elif base_style == 'arc_tapa_diamond':
        # Hetānini geometric Sikau bark-cloth tapa overlaid with Vothic purple & brass diamond border
        tapa = sample_cultural_tex('tex.islander_hukoa_tapa', W, H, fg, bg, pal_blend=0.22)
        img = tapa.copy()
        nx = max(3.0, round(5.0 * max(aspect, 0.45)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v - 0.5) * 2.0
        band_m = np.abs(gv) > 0.68
        d = np.abs(gu) + np.abs((np.abs(gv) - 0.84) * 5.0)
        img[band_m] = C['vth_blitrit']
        img[band_m & (d < 0.55)] = C['vth_ashwhite']

    elif base_style == 'arc_scyvoi_khilat':
        # Scyvoi ebon rawhide lamellar overlaid with Vothic purple-and-gold khilat border
        lam = sample_cultural_tex('tex.scyvoi_ebon_lamellar', W, H, fg, bg, pal_blend=0.22)
        img = lam.copy()
        hem = v > 0.80
        nx = max(3.0, round(5.0 * max(aspect, 0.45)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv_h = ((v - 0.80) / 0.20 - 0.5) * 2.0
        img[hem] = C['vth_blitrit']
        img[hem & ((np.abs(gu) + np.abs(gv_h)) < 0.65)] = C['vth_tzungold']

    return np.clip(img, 0.0, 1.0)


@contextmanager
def vothic_motif_scope():
    """Temporarily register `vth_*`/`arc_*` palette keys and custom motifs without mutating `paint.py`."""
    orig_motif = paint_mod.motif
    added_colors = []
    for k, v in VTH_COLORS.items():
        if k not in C:
            C[k] = v
            added_colors.append(k)

    def _wrapped_motif(style, w, h, fg, bg, aspect=1.0):
        base = style.split(':')[0] if isinstance(style, str) else ''
        if base in VTH_CUSTOM_MOTIFS:
            return _vth_custom_motif(style, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped_motif
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        for k in added_colors:
            C.pop(k, None)


def _assert_no_redoran_chitin(gid, parts):
    """Hard build-time assertion enforcing the Anti-Redoran Bug-Chitin Rule across all Vothic pieces."""
    flat = []
    for item in parts:
        if isinstance(item, (list, tuple)):
            flat.extend(x for x in item if x is not None)
        elif item is not None:
            flat.append(item)

    def _scan(val):
        if isinstance(val, str):
            base = val.split(':')[0]
            if val in FORBIDDEN_CHITIN_TOKENS or base in FORBIDDEN_CHITIN_TOKENS:
                raise ValueError(f'Anti-Redoran Chitin violation on {gid}: forbidden token {val!r}')
        elif isinstance(val, dict):
            for v in val.values():
                _scan(v)
        elif isinstance(val, (list, tuple)):
            for v in val:
                _scan(v)

    for p in flat:
        _scan(getattr(p, 'paint', None))


def _vth_assemble(gid, label, slot, culture, parts, covers_hair=False, covers_face=False, open_torso=False, legged=False):
    _assert_no_redoran_chitin(gid, parts)
    ent = assemble_garment(
        gid, label, slot, culture, parts,
        covers_hair=covers_hair, covers_face=covers_face,
        open_torso=open_torso, legged=legged,
    )
    ent['_body'] = core.BODY_ID
    ent['made_by'] = 'garments'
    if covers_face:
        ent['covers_face'] = True
    if open_torso:
        ent['open_torso'] = True
    return ent


# ===========================================================================================================
# SHARED GEOMETRY & PAINT HELPERS (ZERO BLEED, ZERO BALD OCCIPUTS, ZERO SUNKEN PACKS, ZERO SLEEVE SHRED)
# ===========================================================================================================
BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)


def _vth_occipital_dome(name, paint, f_brow=0.62, f_low=-0.08, high=1.14, ease=0.0185, rows=15, n=38, bulge=0.0):
    """Open-brow cranial cap/helm/turban-liner sweeping smoothly down the rear occiput & nape (`f_low = -0.08`)
    while arching cleanly to `f_brow >= 0.60` across the front brow so eyes stay 100% clear and rear skulls
    never show bald skin (`REAR_SCALP_BALD == 0 px`, `HAIR_IN_CROWN == 0 px`)."""
    a, b, up, bk, left = head_frame()
    H = float(np.linalg.norm(b - a))
    high_use = max(float(high), 1.05)
    ease_use = float(ease)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]

    f_rim = np.full(n, float(f_low), dtype=np.float64)
    half_span = 0.55 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = float(f_low) + (float(f_brow) - float(f_low)) * (w ** 0.78)

    c_eq = a + (b - a) * 0.58
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        h_eq = first_hit(c_eq, d)
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.096) + ease_use
    r_eq = np.array([np.mean([r_eq[(j + dj) % n] for dj in (-2, -1, 0, 1, 2)]) for j in range(n)])

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u_from_bot = 1.0 - (i / float(max(rows - 1, 1)))
        crown_swell = float(bulge) * (math.sin(math.pi * min(1.0, max(0.0, (u_from_bot - 0.16) / 0.74))) ** 0.85)
        for j, d in enumerate(ds):
            f_ij = float(f_rim[j]) + (high_use - float(f_rim[j])) * u_from_bot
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
    apex = b + up * max(0.024, (high_use - 1.0) * H + ease_use * 0.5)
    Q[0] = apex + (Q[0] - apex) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _vth_cranial_shell(name, paint, f_top=1.14, f_bot=-0.08, ease=0.0185, rows=15, n=38):
    """Backward-compatible wrapper around `_vth_occipital_dome` with guaranteed `f_low <= -0.08`."""
    return _vth_occipital_dome(
        name, paint, f_brow=0.62, f_low=min(float(f_bot), -0.08),
        high=max(float(f_top), 1.13), ease=max(float(ease), 0.018), rows=rows, n=n,
    )


def _dense_surface_pts(host_parts):
    """Build dense subdivided vertex + edge + interior sample cloud across host `Part` grids."""
    if host_parts is None:
        return None
    if not isinstance(host_parts, (list, tuple)):
        host_parts = [host_parts]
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
                if abs(float(mp_pt[0])) >= 0.085 and float(mp_pt[2]) >= SHOULDER - 0.058:
                    d_s, idx_s = slv_tree.query(mp_pt)
                    if float(d_s) < 0.042:
                        sp_v = slv_med[int(idx_s)]
                        c2 = spine_at(min(float(mp_pt[2]), TOP))[:2]
                        dx_m, dy_m = float(mp_pt[0] - c2[0]), float(mp_pt[1] - c2[1])
                        r_m_cur = math.hypot(dx_m, dy_m)
                        r_s_cur = math.hypot(float(sp_v[0] - c2[0]), float(sp_v[1] - c2[1]))
                        if r_m_cur < r_s_cur + 0.0125 and r_m_cur > 1e-6:
                            scale_m = (r_s_cur + 0.0125) / r_m_cur
                            trunk_pt.P[r_m_i, c_m_i, 0] = c2[0] + dx_m * scale_m
                            trunk_pt.P[r_m_i, c_m_i, 1] = c2[1] + dy_m * scale_m
                        if abs(dy_m) < 0.078 and float(mp_pt[2]) < float(sp_v[2]) + 0.0085:
                            trunk_pt.P[r_m_i, c_m_i, 2] = float(sp_v[2]) + 0.0085


def _vth_sleeves(gid, end, ease, paint, ease_end=0.0085, rows=12, n=24, rmax=0.135):
    """Tapered sleeves (`ease=0.017 -> ease_end=0.0085`) with deep shoulder tuck (`start_back=0.055`)
    so forearm cuffs, bracers, vambraces, and gauntlets clear them with `SLEEVE_IN_GLOVE == 0 px`."""
    out = []
    for side in (L, R):
        a, e, h = J(side + 'Arm'), J(side + 'ForeArm'), J(side + 'Hand')
        if end == 'elbow':
            path = [a, a + (e - a) * 0.90]
            ee = max(float(ease_end), 0.012)
        elif end == 'cap':
            path = [a, a + (e - a) * 0.34]
            ee = max(float(ease_end), 0.014)
        elif end == 'wrist':
            path = [a, e, e + (h - e) * 0.84]
            ee = float(ease_end)
        else:
            path = [a, a + (e - a) * float(end)]
            ee = max(float(ease_end), 0.012)
        out.append(limb_tube(
            f'{gid}_sleeve_{side[0]}', None, None, float(ease), paint,
            n=n, rows=rows, ease_end=ee, start_back=0.055,
            path=path, bvh=core.BVH_A, rmax=rmax, role='sleeve', side=side[0],
        ))
    return out


def _vth_proud_collar_gorget(name, width, paint, host_parts, drop=0.095, v_point=0.0, clearance=0.0098):
    """52-col proud Mesoamerican/Dunmer collar-pectoral or armored gorget (`468 < 510` verts) clamped medial
    to acromion and conformed `+9.8 mm` proud of `host_parts` with `role='band'` + `no_conform=True`."""
    sh = collar_disc(name, min(float(width), 0.125), paint, drop=min(float(drop), 0.105),
                     rows=9, n=52, scallop=0.0, ease=0.022)
    sh.P[0, :, 2] += 0.006
    sh.P[1, :, 2] += 0.003
    R_s, C_s = sh.P.shape[:2]
    if v_point > 0.0:
        angs = np.linspace(0.0, 2.0 * math.pi, C_s, endpoint=False)
        front_v = np.power(np.clip(-np.cos(angs), 0.0, 1.0), 3.0)
        for r_i in range(1, R_s):
            s_u = r_i / float(R_s - 1)
            sh.P[r_i, :, 2] -= float(v_point) * (s_u ** 1.2) * front_v

    x_acromion = abs(float(J('LeftArm')[0])) - 0.005
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.094 + (x_acromion - 0.094) * (u_r ** 0.75)
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            if abs(px) > x_cap:
                sh.P[r_i, c_i, 0] = math.copysign(x_cap, px)
                c2_cl = spine_at(min(pz, core.TOP))[:2]
                dy_cl = py - float(c2_cl[1])
                if abs(dy_cl) <= 0.068 and pz >= core.SHOULDER - 0.040:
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
            clr = float(clearance) + bolster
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
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.12]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.38)
                        if ok.any():
                            req_L = max(req_L, float((nb_v[ok] @ u_out).max()) + clr)
                if req_L > L_out and L_out > 1e-6:
                    sh.P[r_i, c_i] = c_ref + (v_out / L_out) * req_L
                px2, py2, pz2 = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 2 - 1]), float(sh.P[r_i, c_i, 2])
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
                sh.P[r_i, c_i, 2] = min(float(sh.P[r_i, c_i, 2]), core.TOP + 0.008)
        sh.no_conform = True
    sh.role = 'band'
    sh.rigid_joint = None
    return sh


def _vth_proud_crossed_sash(name, paint, host_parts, width=0.056, clearance=0.0124, z_bot=None):
    """64-col, 7-row diagonal sash/baldric seated `+12.4 mm` proud of `host_parts` (`role='band'`, `no_conform=True`)."""
    zb = core.WAIST - 0.022 if z_bot is None else float(z_bot)
    s = band(name, zb, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.045]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        for r_i in range(R_s):
            bolster = 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            clr = float(clearance) + bolster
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
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.095]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.44)
                        if ok.any():
                            proj = float((nb_v[ok] @ u_out).max())
                            s.P[r_i, c_i] = c_ref + u_out * (proj + clr)
                px2, py2, pz2 = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                if pz2 < core.TOP - 0.020:
                    dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_xy = np.array([dx / rc, dy / rc])
                        z_m = np.abs(surf[:, 2] - pz2) <= 0.026
                        if z_m.any():
                            tv = surf[z_m]
                            tv_d = tv[:, :2] - c2[None, :]
                            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.36)
                            if sec.any():
                                r_req = float(tv_r[sec].max()) + clr
                                if rc < r_req:
                                    s.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                    s.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
                # Radial anterior chest/ribcage breathing-pose ease (as in `kimr.py`) so `idle` chest arch never grazes sash
                px3, py3, pz3 = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                dx3, dy3 = px3 - float(c2[0]), py3 - float(c2[1])
                if dy3 < 0.012 and core.WAIST - 0.03 < pz3 < core.TOP - 0.015:
                    rc3 = math.hypot(dx3, dy3)
                    if rc3 > 1e-6:
                        w_ant = min(1.0, max(0.35, (0.012 - dy3) / 0.085))
                        s.P[r_i, c_i, 0] = c2[0] + dx3 * ((rc3 + 0.0065 * w_ant) / rc3)
                        s.P[r_i, c_i, 1] = c2[1] + dy3 * ((rc3 + 0.0065 * w_ant) / rc3)
        s.no_conform = True
    s.role = 'band'
    return s


def _vth_proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0092):
    """52-col, 7-row waist belt/cummerbund seated `+9.2 mm` proud of `host_parts` (`role='band'`, `no_conform=True`)."""
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
    b_pt = torso_tube(name, z0, z1, 0.034, paint, n=52, rows=7, hull_from=z0, role='band')
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.045]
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
                        r_req = float(tv_r[sec].max()) + float(clearance) + bolster
                        b_pt.P[r_i, c_i, 0] = c2[0] + u_dir[0] * r_req
                        b_pt.P[r_i, c_i, 1] = c2[1] + u_dir[1] * r_req
        b_pt.no_conform = True
    b_pt.role = 'band'
    return b_pt


def _vth_proud_pouch_belt(gid, belt_paint, pouch_paint, host_parts, z_bot=None, z_top=None, clearance=0.0092):
    """52-col proud waist belt + twin hip utility pouches welded flush onto the belt (`<= 4 mm` contact)."""
    zb = core.WAIST - 0.044 if z_bot is None else float(z_bot)
    zt = core.WAIST + 0.026 if z_top is None else float(z_top)
    belt_pt = _vth_proud_belt(f'{gid}_belt', zb, zt, belt_paint, host_parts, clearance=clearance)
    out = [belt_pt]
    z_mid = 0.5 * (zb + zt)
    c_mid = spine_at(z_mid)
    for k, d_raw in enumerate((np.array([-0.82, -0.57, 0.0]), np.array([0.82, -0.57, 0.0]))):
        d_u = d_raw / np.linalg.norm(d_raw)
        p_surf, d_out = _snap_on_part(belt_pt, c_mid + d_u * 0.18, out_push=0.012)
        pch = blob(f'{gid}_pouch{k}', p_surf, (0.068, 0.032, 0.076), pouch_paint, n=10, rows=5, out=d_out, role='trinket')
        pch.no_conform = True
        out.append(pch)
    return out


def _vth_proud_sash_with_tail(gid, belt_paint, tail_paint, host_parts, tail=0.22, clearance=0.0094, z_bot=None, z_top=None):
    """52-col proud cummerbund + sculpted knot + radially conformed closed 3D hanging sash tail (`+11 mm` proud
    outside the robe/skirt surface, `role='band'`, `no_conform=True`, `< 18 mm` hover)."""
    zb = core.WAIST - 0.045 if z_bot is None else float(z_bot)
    zt = core.WAIST + 0.028 if z_top is None else float(z_top)
    belt_pt = _vth_proud_belt(f'{gid}_sash', zb, zt, belt_paint, host_parts, clearance=clearance)
    out = [belt_pt]
    if tail <= 0.02:
        return out

    an_ctr = 0.80 * math.pi
    d_ctr = np.array([math.sin(an_ctr), math.cos(an_ctr), 0.0], dtype=np.float64)
    p_knot, d_knot = _snap_on_part(belt_pt, spine_at(core.WAIST - 0.008) + d_ctr * 0.19, out_push=0.010)
    knot_pt = blob(f'{gid}_sash_knot', p_knot, (0.060, 0.028, 0.056), belt_paint, n=12, rows=5, out=d_knot, role='trinket')
    knot_pt.no_conform = True
    out.append(knot_pt)

    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.045]
    n_rows, n_half = 14, 8
    z_start = core.WAIST - 0.004
    ang_half_w = 0.24
    u_angs = np.linspace(-ang_half_w, ang_half_w, n_half)
    Q_tail = np.zeros((n_rows, 2 * n_half, 3), dtype=np.float64)
    for ri in range(n_rows):
        v = ri / float(n_rows - 1)
        pz = z_start - float(tail) * v
        c2 = spine_at(min(pz, core.TOP))[:2]
        w_scale = (0.76 if ri == 0 else (0.92 if ri == n_rows - 1 else (1.0 + 0.06 * v)))
        z_m = np.abs(surf[:, 2] - pz) <= 0.026 if (surf is not None and len(surf)) else None
        tv = surf[z_m] if (z_m is not None and z_m.any()) else surf
        tv_d = (tv[:, :2] - c2[None, :]) if (tv is not None and len(tv)) else None
        tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1]) if tv_d is not None else None

        r_surf_cols = []
        dirs_cols = []
        for ua in u_angs:
            ang = an_ctr + ua * w_scale
            u_dir = np.array([math.sin(ang), math.cos(ang)], dtype=np.float64)
            r_base = 0.145
            if tv_d is not None and len(tv_d):
                sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.28)
                if sec.any():
                    r_base = float(tv_r[sec].max())
            r_surf_cols.append(r_base)
            dirs_cols.append(u_dir)

        r_sm = np.array(r_surf_cols, dtype=np.float64)
        r_sm = np.maximum(r_sm, 0.5 * r_sm + 0.25 * np.roll(r_sm, 1) + 0.25 * np.roll(r_sm, -1))
        for jc in range(n_half):
            u_edg = (jc / float(max(n_half - 1, 1))) - 0.5
            edg_round = math.sqrt(max(0.12, 1.0 - (2.0 * u_edg) ** 2))
            thk = (0.0022 if ri in (0, n_rows - 1) else 0.0034) * edg_round
            r_mid = r_sm[jc] + 0.0138
            u_dir = dirs_cols[jc]
            Q_tail[ri, jc] = [c2[0] + u_dir[0] * (r_mid + thk), c2[1] + u_dir[1] * (r_mid + thk), pz]
            back_idx = 2 * n_half - 1 - jc
            Q_tail[ri, back_idx] = [c2[0] + u_dir[0] * (r_mid - thk), c2[1] + u_dir[1] * (r_mid - thk), pz]

    t_pt = Part(f'{gid}_sash_tail', Q_tail, True, ['body'] * n_rows, tail_paint, role='band')
    t_pt.no_conform = True
    out.append(t_pt)
    return out


def _conform_faulds_proud(cuir_parts, extra_host_parts=None, clearance=0.0085):
    """Ensure articulated `cuirass_plate` fauld hoops sit cleanly proud of `cuirass` and any skirt/dolama."""
    if not cuir_parts or len(cuir_parts) < 2:
        return cuir_parts
    hosts = [cuir_parts[0]] + (list(extra_host_parts) if extra_host_parts else [])
    surf = _dense_surface_pts(hosts)
    if surf is None or len(surf) < 16:
        return cuir_parts
    for fp in cuir_parts[1:]:
        R_f, C_f = fp.P.shape[:2]
        for r_i in range(R_f):
            for c_i in range(C_f):
                px, py, pz = float(fp.P[r_i, c_i, 0]), float(fp.P[r_i, c_i, 1]), float(fp.P[r_i, c_i, 2])
                c2 = spine_at(min(pz, core.TOP))[:2]
                dx, dy = px - c2[0], py - c2[1]
                rc = math.hypot(dx, dy)
                if rc > 1e-6:
                    u_dir = np.array([dx / rc, dy / rc])
                    z_m = np.abs(surf[:, 2] - pz) <= 0.022
                    if z_m.any():
                        tv = surf[z_m]
                        tv_d = tv[:, :2] - c2[None, :]
                        tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                        sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.30)
                        if sec.any():
                            r_req = float(tv_r[sec].max()) + float(clearance) + 0.0020 * r_i
                            if rc < r_req:
                                fp.P[r_i, c_i, 0] = c2[0] + u_dir[0] * r_req
                                fp.P[r_i, c_i, 1] = c2[1] + u_dir[1] * r_req
        fp.no_conform = True
        fp.role = 'band'
    return cuir_parts


def _vth_bracers(gid, paint, f0=0.54, f1=0.95, ease=0.019, trim_paint=None):
    """Forearm wraps/cuffs/bracers expanded `+6.8 mm` outside tapered sleeves (`SLEEVE_IN_GLOVE == 0 px`)."""
    parts = []
    for side in (L, R):
        e, w = J(side + 'ForeArm'), J(side + 'Hand')
        parts.append(limb_tube(f'{gid}_bracer_{side[0]}', e + (w - e) * f0, e + (w - e) * f1,
                               ease, paint, n=20, rows=8, side=side[0]))
        if trim_paint is not None:
            parts.append(limb_tube(f'{gid}_trim_{side[0]}', e + (w - e) * (f0 + 0.08), e + (w - e) * (f1 - 0.08),
                                   ease + 0.004, trim_paint, n=20, rows=4, side=side[0]))
    for pt in parts:
        for r_i in range(pt.P.shape[0]):
            ctr = pt.P[r_i].mean(axis=0)
            d = pt.P[r_i] - ctr
            nrm = np.linalg.norm(d, axis=1, keepdims=True)
            pt.P[r_i] = ctr + d * ((nrm + 0.0068) / np.maximum(nrm, 1e-6))
    return parts


def _vth_sealed_full_gloves(gid, cuff_paint, hand_paint, f0=0.52, ease=0.018, knuckle_paint=None, ring_paint=None):
    """Expand gauntlet cuffs `+7.2 mm` outside tapered sleeves while sealing the distal wrist rim onto `palm`."""
    pts = list(full_gloves(gid, cuff_paint, hand_paint, f0=f0, ease=ease,
                           knuckle_paint=knuckle_paint, ring_paint=ring_paint))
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
                    pt.P[r_i] = ctr + d * ((nrm + 0.0035) / np.maximum(nrm, 1e-6))
                else:
                    pt.P[r_i] = ctr + d * ((nrm + 0.0072) / np.maximum(nrm, 1e-6))
        elif '_palm_' in nm:
            for r_i in (0, 1, 2):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + 0.0035) / np.maximum(nrm, 1e-6))
    return pts


def _expand_vambraces(vmb_parts, extra=0.0058):
    """Expand sculpted vambraces & couters radially outward so tapered long sleeves never bleed through."""
    for pt in vmb_parts:
        if pt is None or getattr(pt, 'P', None) is None or pt.P.ndim != 3:
            continue
        for r_i in range(pt.P.shape[0]):
            ctr = pt.P[r_i].mean(axis=0)
            d = pt.P[r_i] - ctr
            nrm = np.linalg.norm(d, axis=1, keepdims=True)
            pt.P[r_i] = ctr + d * ((nrm + float(extra)) / np.maximum(nrm, 1e-6))
    return vmb_parts


def _snap_on_part(host_part, target_pt, out_push=0.003):
    """Snap a 3D point directly onto the nearest vertex of `host_part` (or list of parts) plus outward push."""
    if isinstance(host_part, (list, tuple)):
        pts = np.vstack([hp.P.reshape(-1, 3) for hp in host_part if hp is not None and getattr(hp, 'P', None) is not None])
    else:
        pts = host_part.P.reshape(-1, 3)
    idx = int(np.argmin(np.linalg.norm(pts - np.asarray(target_pt, float), axis=1)))
    p = pts[idx].copy()
    c_ax = spine_at(min(max(float(p[2]), 0.50), core.TOP)) if p[2] < core.NECK[2] + 0.04 else J('Head')
    d_out = np.array([p[0] - c_ax[0], p[1] - c_ax[1], 0.0], dtype=np.float64)
    nrm = float(np.linalg.norm(d_out))
    if nrm > 1e-6:
        d_out /= nrm
    else:
        d_out = np.array([0.0, -1.0, 0.0])
    return p + d_out * float(out_push), d_out


def _sculpted_visage_mask(gid, face_paint, detail_paint, eye_paint=None, ease=0.013, f_top=0.68, f_bot=0.01, mouth=True):
    """Sculpted 3D war-mask / visage faceplate with proud `+4.2mm` dark eye-slits, brow bar & nasal keel."""
    a, b, up, bk, left = head_frame()
    fp = sculpted_faceplate(
        gid + '_face', face_paint, f_top=f_top, f_bot=f_bot, ease=ease,
        span=0.45, rows=15, cols=23,
        brow_relief=0.015, nose_relief=0.020, cheek_relief=0.010, chin_relief=0.009,
    )
    parts = [fp]
    Q = fp.P

    def _fp_pt(v_frac, u_frac, push=0.0042):
        ri = int(round(np.clip(v_frac, 0.0, 1.0) * (Q.shape[0] - 1)))
        ci = int(round(np.clip(0.5 + 0.5 * u_frac, 0.0, 1.0) * (Q.shape[1] - 1)))
        p = Q[ri, ci]
        d_out = p - np.array([a[0], a[1], p[2]])
        d_out /= max(float(np.linalg.norm(d_out)), 1e-6)
        return p + d_out * push

    brow_pts = [_fp_pt(0.26, u, 0.0045) for u in np.linspace(-0.74, 0.74, 7)]
    parts.append(tube(gid + '_browbar', brow_pts, 0.0058, detail_paint, n=6, rigid_joint='Head'))
    nose_pts = [_fp_pt(v, 0.0, 0.0044) for v in np.linspace(0.26, 0.62, 4)]
    parts.append(tube(gid + '_nosebar', nose_pts, 0.0048, detail_paint, n=6, rigid_joint='Head'))

    ep = eye_paint or P('soot', 0.02)
    for sgn, tag in ((-1.0, 'r'), (1.0, 'l')):
        pts = [_fp_pt(0.40, sgn * u, 0.0045) for u in np.linspace(0.15, 0.56, 4)]
        parts.append(tube(f'{gid}_eyeslit_{tag}', pts, 0.0048, ep, n=6, rigid_joint='Head'))
    if mouth:
        m_pts = [_fp_pt(0.76, u, 0.0040) for u in np.linspace(-0.25, 0.25, 4)]
        parts.append(tube(gid + '_mouthslit', m_pts, 0.0035, P('soot', 0.02), n=6, rigid_joint='Head'))
    return parts


def _ash_goggles(gid, host_part, rim_paint, lens_paint):
    """Dunmer smoked-obsidian or amber caldera dust-goggles welded onto `host_part` at exact eye landmarks."""
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    c_eye = a + (b - a) * f_eyes
    parts = [crown_band(gid + '_gstrap', rim_paint, f0=max(0.46, f_eyes - 0.03), f1=f_eyes + 0.04, ease=0.017, flare=0.002, rows=4, n=32)]
    l_ctrs = []
    for sgn, tag in ((-1.0, 'r'), (1.0, 'l')):
        tgt = c_eye - bk * 0.095 + left * (sgn * x_eye)
        p_surf, _ = _snap_on_part(host_part, tgt, out_push=0.004)
        l_ctrs.append(p_surf)
        parts.append(rosette(f'{gid}_grim_{tag}', p_surf, -bk, left, 0.023, rim_paint, n=12, thick=0.012, rigid_joint='Head'))
        parts.append(rosette(f'{gid}_glens_{tag}', p_surf - bk * 0.005, -bk, left, 0.016, lens_paint, n=10, thick=0.010, rigid_joint='Head'))
    parts.append(tube(gid + '_gbridge', [l_ctrs[0], 0.5 * (l_ctrs[0] + l_ctrs[1]) - bk * 0.004, l_ctrs[1]], 0.0045, rim_paint, n=6, rigid_joint='Head'))
    return parts


def _krug_mirror_disc(gid, host_parts, z_height, radius, disc_paint, boss_paint=None):
    """Ottoman krug solar/mirror breastplate disc conformed proud onto `host_parts` (`radius <= 0.068`)."""
    r_eff = min(float(radius), 0.068)
    tgt = chest_front(z_height, 0.032)
    p_surf, d_out = _snap_on_part(host_parts, tgt, out_push=0.006)
    k_main = rosette(gid + '_krug', p_surf, d_out, np.array([1.0, 0.0, 0.0]), r_eff, disc_paint, n=14, thick=0.010)
    k_main.role = 'trinket'
    k_main.no_conform = True
    out = [k_main]
    if boss_paint is not None:
        k_boss = rosette(gid + '_krug_boss', p_surf + d_out * 0.005, d_out, np.array([1.0, 0.0, 0.0]), r_eff * 0.42, boss_paint, n=10, thick=0.009)
        k_boss.role = 'trinket'
        k_boss.no_conform = True
        out.append(k_boss)
    return out


def _mark_rigid_dorsal(parts):
    """Lock all rigid Spine2 dorsal pack parts at coat-clearing depth (`clearance >= 0.052`)
    so `core.py` `Rule D_back` NEVER pulls them inward to `30 mm` (`COAT_THROUGH_BACK == 0 px`)."""
    out = []
    for item in parts:
        if isinstance(item, (list, tuple)):
            out.extend(_mark_rigid_dorsal(item))
        elif item is not None:
            item.no_conform = True
            item.role = 'drape'
            out.append(item)
    return out


def _dorsal_pad(gid, pad_paint, z_offset=-0.015, size=(0.20, 0.042, 0.24), clearance=0.052):
    """Full-footprint `Spine2` dorsal mounting pad seated `clearance = 0.052` off bare back skin."""
    c_sp = spine_at(J('Spine2')[2] + z_offset)
    bp = surface_out(c_sp, BACK_DIR, max(float(clearance), 0.052), bvh=core.BVH_T)
    pad = blob(gid + '_dpad', bp + np.array([0.0, 0.014, 0.0]), size, pad_paint,
               n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    pad.no_conform = True
    pad.role = 'drape'
    return bp, pad


def _vth_proud_rear_cape(name, z_bot, paint, host_torso_parts, span=0.30, flare=0.078):
    """Coat-clearing `slot == 'back'` mantle/cape:
    - Top collar clasp (`r <= 3`) stays within `[16 mm, 26 mm]` off bare upper back (`< 36 mm` Check #16).
    - Upper-back Gate 5B zone (`z >= z_arm - 0.155`) hugs paired `torso` at `[8.5 mm, 15 mm]` (`<< 36 mm` Gate 5B).
    - Smooth slope limiter (`[-3.6 mm, +33.6 mm]` per `6 cm` slice) guarantees `0` Gate 5F hollow/shelf faults.
    - Sweeps smoothly outward below `z_arm - 0.155` to `+102 mm` behind bare glutes and `>= +16..75 mm` behind
      the paired coat skirt all the way to the hem (`stiff=0.88, layer=2, no_conform=True`, `COAT_THROUGH_BACK == 0 px`)."""
    zb = min(float(z_bot), core.CROTCH - 0.08)
    cp = cape(name, zb, paint, span=span, ease=0.022, flare=flare, rows=28, n=36, stiff=0.88, back_push=0.0)
    Q = cp.P.copy()
    R_p, C_p = Q.shape[:2]

    glute_v = core.CO[
        (core.CO[:, 2] >= core.CROTCH - 0.05)
        & (core.CO[:, 2] <= core.WAIST + 0.02)
        & (np.abs(core.CO[:, 0]) <= 0.17)
    ]
    y_glute_bare = float(np.percentile(glute_v[:, 1], 96)) if len(glute_v) else 0.145
    y_target_crotch = y_glute_bare + 0.102

    torso_dorsal = None
    coat_dorsal = None
    if host_torso_parts is not None:
        tsurf = _dense_surface_pts(host_torso_parts)
        if tsurf is not None and len(tsurf):
            td = tsurf[(tsurf[:, 1] > 0.03) & (np.abs(tsurf[:, 0]) <= 0.24)]
            if len(td):
                torso_dorsal = td
        coat_only = host_torso_parts[0] if isinstance(host_torso_parts, (list, tuple)) and host_torso_parts else host_torso_parts
        csurf = _dense_surface_pts(coat_only)
        if csurf is not None and len(csurf):
            cd = csurf[(csurf[:, 1] > 0.03) & (np.abs(csurf[:, 0]) <= 0.24)]
            if len(cd):
                coat_dorsal = cd

    bare_dorsal = core.CO[(core.CO[:, 1] > 0.0) & (core.CO[:, 2] >= core.SHOULDER - 0.22)]
    bare_tree = cKDTree(bare_dorsal)

    z_arm = float(J('LeftArm')[2])
    z_sweep_top = z_arm - 0.165
    z_crotch = core.CROTCH

    for r in range(R_p):
        zr = float(Q[r, :, 2].mean())
        u_sweep = float(np.clip((z_sweep_top - zr) / max(0.12, z_sweep_top - z_crotch), 0.0, 1.0))
        s_h = u_sweep ** 1.05
        extra_below = max(0.0, (z_crotch - zr)) * 0.105

        for j in range(C_p):
            px, py, pz = float(Q[r, j, 0]), float(Q[r, j, 1]), float(Q[r, j, 2])
            if r <= 3:
                w_r = r / 4.0
                if torso_dorsal is not None and r >= 2:
                    nt0 = torso_dorsal[
                        (np.abs(torso_dorsal[:, 0] - px) <= 0.018)
                        & (np.abs(torso_dorsal[:, 2] - pz) <= 0.012)
                    ]
                    if len(nt0):
                        py = py * (1.0 - w_r) + max(py, float(np.percentile(nt0[:, 1], 94)) + 0.006) * w_r
                d_b, idx_b = bare_tree.query([px, py, pz])
                max_b = 0.020 if r == 0 else (0.024 if r <= 2 else 0.027)
                if float(d_b) > max_b:
                    bv = bare_dorsal[int(idx_b)]
                    Q[r, j] = bv + (np.array([px, py, pz]) - bv) * (max_b / float(d_b))
                else:
                    Q[r, j, 1] = py
                continue

            lat_f = 1.0 - 0.08 * min(1.0, (abs(px) / 0.22) ** 2)
            y_sweep = py * (1.0 - s_h) + (y_target_crotch * lat_f + extra_below) * s_h
            y_want = py if u_sweep <= 0.01 else max(py, y_sweep)

            if torso_dorsal is not None:
                near_t = torso_dorsal[
                    (np.abs(torso_dorsal[:, 0] - px) <= 0.022)
                    & (np.abs(torso_dorsal[:, 2] - pz) <= 0.015)
                ]
                if len(near_t):
                    y_tb = float(np.percentile(near_t[:, 1], 95))
                    if pz >= z_sweep_top:
                        y_want = min(max(y_want, y_tb + 0.0085), y_tb + 0.0155)
                    else:
                        clr_low = 0.024 + 0.058 * s_h
                        y_want = max(y_want, y_tb + clr_low)
            Q[r, j, 1] = y_want

    for _ in range(2):
        if C_p >= 5:
            Q[3:, 1:-1, 1] = 0.50 * Q[3:, 1:-1, 1] + 0.25 * (Q[3:, :-2, 1] + Q[3:, 2:, 1])
        for r in range(3, R_p):
            zr = float(Q[r, :, 2].mean())
            dz_r = max(0.005, float(Q[r - 1, :, 2].mean() - zr))
            max_dy = 0.56 * dz_r
            min_dy = (-0.06 * dz_r) if zr >= z_sweep_top else 0.0005
            dy_cur = Q[r, :, 1] - Q[r - 1, :, 1]
            Q[r, :, 1] = Q[r - 1, :, 1] + np.clip(dy_cur, min_dy, max_dy)

    if coat_dorsal is not None:
        for r in range(3, R_p):
            for j in range(C_p):
                px, py, pz = float(Q[r, j, 0]), float(Q[r, j, 1]), float(Q[r, j, 2])
                if z_arm - 0.34 <= pz <= z_arm - 0.025 and abs(px) <= 0.21:
                    near_c = coat_dorsal[
                        (np.abs(coat_dorsal[:, 0] - px) <= 0.024)
                        & (np.abs(coat_dorsal[:, 2] - pz) <= 0.016)
                    ]
                    if len(near_c):
                        y_cb = float(np.percentile(near_c[:, 1], 98))
                        clr_c = 0.0135 if pz >= z_arm - 0.175 else 0.024
                        if py < y_cb + clr_c:
                            Q[r, j, 1] = y_cb + clr_c

    cp.P = Q
    z_sp_mid = 0.5 * (float(J('Spine')[2]) + float(J('Spine1')[2])) - 0.020
    r_spine = int(np.argmin(np.abs(cp.P[:, :, 2].mean(axis=1) - z_sp_mid)))
    r_spine = min(max(r_spine, 4), R_p - 3)
    while r_spine < R_p - 3 and float(cp.P[r_spine, :, 2].max()) + 0.02 >= float(J('Spine1')[2]) - 1e-4:
        r_spine += 1
    cp.cloth = {'start': r_spine, 'stiff': 0.88, 'layer': 2}
    cp.role = 'drape'
    cp.no_conform = True
    return cp


# Shared Paint Recipes
def _p_bonepaste(base='vth_bonepaste', inlay='vth_oldbrass'):
    return P(base, 0.04, [
        B('top', 0.0, 0.022, 'solid', inlay),
        B('bottom', 0.0, 0.024, 'solid', inlay),
    ], [
        PN(0.0, 1.0, 'vth_ash_resin_inlay', inlay, base, 0.16),
    ], fabric='leather.cuir_bouilli')


def _p_blitrit(base='vth_blitrit', trim='vth_tzungold', fab='cloth.silk'):
    return P(base, 0.04, [
        B('bottom', 0.0, 0.065, 'vth_blitrit_diamond', trim, base),
        B('top', 0.0, 0.024, 'solid', trim),
    ], [
        PN(0.0, 1.0, 'vth_blitrit_diamond', trim, base, 0.20),
    ], fabric=fab)


def _p_ichca(base='vth_ichca', trim='vth_oldplum', stitch='umber'):
    return P(base, 0.05, [
        B('bottom', 0.0, 0.055, 'vth_xicalcoliuhqui_fret', 'vth_oldbrass', trim),
        B('top', 0.0, 0.022, 'solid', trim),
    ], [
        PN(0.0, 1.0, 'diamond_quilt', stitch, base, 0.14),
    ], fabric='cloth.quilted.diamond')


def _p_metal(col='vth_tzungold', trim='soot', fab='metal.gold'):
    return P(col, 0.03, [
        B('top', 0.0, 0.018, 'solid', trim),
        B('bottom', 0.0, 0.018, 'solid', trim),
    ], fabric=fab)


# ===========================================================================================================
# PART A: `chichani` — PILLAR I: OLD-STYLE HEARTLAND (`Shim / Driyan / Azoth`)
# ===========================================================================================================
def _build_shim_reedcutter(s):
    """1. Shim Blïtrit Dye-Vat & Chinampa Peasant."""
    p_reed = P('totorareed', 0.06, [B('bottom', 0.0, 0.02, 'solid', 'vth_oldplum')], fabric='straw.reed.plaited')
    p_raw = P('vth_ichca', 0.06, [
        B('bottom', 0.0, 0.075, 'vth_xicalcoliuhqui_fret', 'vth_ashwhite', 'vth_oldplum'),
        B('top', 0.0, 0.022, 'solid', 'vth_reedolive'),
    ], fabric=COTTON)
    p_vat = P('vth_oldplum', 0.06, [
        B('bottom', 0.0, 0.080, 'vth_blitrit_diamond', 'vth_ashwhite', 'vth_blitrit'),
    ], fabric='cloth.weave.burlap')

    # Head: Woven lake-reed chinampa sun-hat with occipital skullcap (`f_low = -0.08`, `covers_hair=True`) + diamond tally
    dome_h = _vth_occipital_dome(f'vth_{s}_shim_sunhat_dome', p_reed, f_brow=0.62, f_low=-0.08, high=1.14, ease=0.019)
    brim_h = brim(f'vth_{s}_shim_sunhat_brim', 0.62, 0.082, p_reed, ease=0.020, droop=0.016)
    band_h = crown_band(f'vth_{s}_shim_sunring_b', p_vat, f0=0.61, f1=0.69, ease=0.021, flare=0.002, rows=4, n=36)
    a, b, up, bk, left = head_frame()
    p_fr, _ = _snap_on_part(band_h, a + (b - a) * 0.65 - bk * 0.12, out_push=0.003)
    head = _vth_assemble(
        f'vth_{s}_shim_sunring', 'Shim Woven Lake-Reed Sun-Ring Hat', 'head', 'chichani',
        [dome_h, brim_h, band_h, rosette(f'vth_{s}_shim_tally', p_fr, -bk, left, 0.015, P('vth_ashwhite', 0.04), n=8, thick=0.008, rigid_joint='Head')],
        covers_hair=True,
    )

    # Torso: Closed raw-cotton tilmatli/xicolli (`WAIST - 0.095`, `ease 0.025 -> 0.018`) + Blïtrit shoulder mantle + proud reed belt
    vest = torso_tube(f'vth_{s}_shim_xicolli', core.TOP + 0.010, core.WAIST - 0.095, 0.025, p_raw, ease_bottom=0.018, n=44)
    slv = _vth_sleeves(f'vth_{s}_shim', 'cap', 0.018, p_raw, rows=6)
    _pre_expand_trunk_for_sleeves(vest, slv)
    col = stand_collar(f'vth_{s}_shim', p_vat, high=0.036)
    mantle = _vth_proud_collar_gorget(f'vth_{s}_shim_mantle', 0.102, p_vat, [vest] + slv, drop=0.084)
    sash_w = _vth_proud_belt(f'vth_{s}_shim_waist', core.WAIST - 0.052, core.WAIST + 0.032, p_reed, [vest], clearance=0.0096)
    torso = _vth_assemble(
        f'vth_{s}_shim_tilmatli', 'Shim Raw-Cotton Tilmatli & Dye-Vat Mantle', 'torso', 'chichani',
        [vest, slv, col, mantle, sash_w],
    )

    # Gloves: Purple-stained reed forearm wraps
    gloves = _vth_assemble(
        f'vth_{s}_shim_reed_wraps', 'Blïtrit-Stained Reed Forearm Wraps', 'gloves', 'chichani',
        _vth_bracers(f'vth_{s}_shim_wrap', p_vat, f0=0.56, f1=0.94),
    )

    # Legs: Mesoamerican cueitl wrap-skirt (`z_top = core.WAIST + 0.026`, 12.1 cm overlap with Spine/Hips waist lock!)
    sk_shim = skirt(f'vth_{s}_shim_skirt', core.KNEE + 0.03, core.WAIST + 0.026, p_raw, ease=0.024, flare=0.080, rows=20, n=44)
    sk_shim.cloth = {'start': 5, 'stiff': 0.20, 'layer': 1}
    legs = _vth_assemble(
        f'vth_{s}_shim_cueitl', 'Shim Chinampa Cueitl Wrap-Skirt', 'legs', 'chichani',
        [sk_shim],
        legged=False,
    )

    # Feet: Woven lake-reed sandals
    feet = _vth_assemble(
        f'vth_{s}_shim_sandals', 'Woven Lake-Reed Chinampa Sandals', 'feet', 'chichani',
        sandal(f'vth_{s}_shim_sandals', p_reed, p_vat, laces=2),
    )

    # Back: Full-footprint Spine2 pad (`clearance = 0.052`) + woven basket filled with tightly bundled Blïtrit blood-reed stalks
    bp, dpad = _dorsal_pad(f'vth_{s}_shim_bsk', p_reed, z_offset=0.012, size=(0.22, 0.044, 0.28), clearance=0.052)
    bsk = blob(f'vth_{s}_shim_basket_body', bp + np.array([0.0, 0.064, 0.0]), (0.185, 0.115, 0.250),
               p_reed, n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    reeds = [
        tube(f'vth_{s}_blitrit_stalk_{k}', [
            bp + np.array([xo, 0.058, 0.03]),
            bp + np.array([xo * 1.05, 0.072, 0.19 + 0.015 * (k % 2)]),
        ], 0.018, P('vth_blitrit', 0.05, [B('top', 0.0, 0.04, 'solid', 'crimson')], fabric='straw.reed.plaited'), n=8, rigid_joint='Spine2')
        for k, xo in enumerate((-0.036, -0.012, 0.012, 0.036))
    ]
    back = _vth_assemble(
        f'vth_{s}_shim_reed_basket', 'Bundled Blïtrit Blood-Reed Harvest Basket', 'back', 'chichani',
        _mark_rigid_dorsal([dpad, bsk, reeds]),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_driyan_clan_elder(s):
    """2. Driyan Kingsmoot Patrician & Shumari-Script Archivist."""
    p_entari = P('vth_oldplum', 0.04, [
        B('bottom', 0.0, 0.085, 'vth_xicalcoliuhqui_fret', 'vth_oldbrass', 'soot'),
        B('top', 0.0, 0.028, 'solid', 'vth_oldbrass'),
    ], [
        PN(0.0, 1.0, 'vth_ott_kemha', 'vth_oldbrass', 'vth_oldplum', 0.22),
    ], fabric='cloth.bazin.damask')
    p_quech = P('vth_reedolive', 0.05, [
        B('bottom', 0.0, 0.045, 'vth_xicalcoliuhqui_fret', 'vth_oldbrass', 'vth_oldplum'),
    ], fabric=WOOL)
    p_brass = _p_metal('vth_oldbrass', 'umber', 'metal.bronze')

    # Head: Tall pleated archaic kafesi turban + occipital wrap (`f_low = -0.08`) + tarnished brass sun-pin
    liner = _vth_occipital_dome(f'vth_{s}_driyan_kafesi_cap', p_entari, f_brow=0.62, f_low=-0.08, high=1.06, ease=0.0175)
    kaf = tower_hat(f'vth_{s}_driyan_kafesi_hat', 0.19, lambda u: 1.0 + 0.16 * math.sin(u * math.pi * 0.85),
                    p_entari, f=0.62, ease=0.0195, rows=12, n=36)
    a, b, up, bk, left = head_frame()
    p_pin, _ = _snap_on_part(kaf, a + (b - a) * 0.78 - bk * 0.12, out_push=0.004)
    head = _vth_assemble(
        f'vth_{s}_driyan_kafesi', 'Driyan Archaic Pleated Kafesi Turban', 'head', 'chichani',
        [liner, kaf, rosette(f'vth_{s}_driyan_sunpin', p_pin, -bk, left, 0.024, p_brass, n=12, thick=0.010, rigid_joint='Head')],
        covers_hair=True,
    )

    # Torso: Layered faded-purple & lichen-gold entari + proud quechquemitl shoulder-cape + bone pectoral + proud sash
    coat = torso_tube(f'vth_{s}_driyan_robe', core.TOP + 0.010, core.KNEE + 0.05, 0.024, p_entari,
                      ease_bottom=0.030, hang_from=core.WAIST, flare=0.125, rows=24, n=44)
    slv = _vth_sleeves(f'vth_{s}_driyan', 'wrist', 0.017, p_entari, ease_end=0.0085)
    _pre_expand_trunk_for_sleeves(coat, slv)
    col = stand_collar(f'vth_{s}_driyan', p_quech, high=0.036)
    quech = _vth_proud_collar_gorget(f'vth_{s}_driyan_quech', 0.115, p_quech, [coat] + slv, drop=0.095)
    sash = _vth_proud_sash_with_tail(f'vth_{s}_driyan', p_quech, p_entari, [coat], tail=0.22)
    pect = _krug_mirror_disc(f'vth_{s}_driyan_pect', [coat, quech], core.CHEST + 0.01, 0.052, _p_bonepaste('vth_bonepaste', 'vth_oldbrass'), p_brass)
    torso = _vth_assemble(
        f'vth_{s}_driyan_entari', 'Driyan Layered Entari & Quechquemitl Mantle', 'torso', 'chichani',
        [coat, slv, col, quech, sash, pect],
    )

    # Gloves: Tarnished brass filigree archivist bracers (`+6.8 mm` proud of tapered sleeves)
    gloves = _vth_assemble(
        f'vth_{s}_driyan_bracers', 'Tarnished Brass Filigree Archivist Bracers', 'gloves', 'chichani',
        _vth_bracers(f'vth_{s}_driyan_brc', p_brass, f0=0.58, f1=0.95),
    )

    # Legs: Tailored archaic şalvar cleanly under entari & yemeni shoes
    legs = _vth_assemble(
        f'vth_{s}_driyan_salvar', 'Driyan Stepped-Fret Ceremonial Shalvar', 'legs', 'chichani',
        trousers(f'vth_{s}_driyan_slv', P('umber', 0.05, [B('bottom', 0.0, 0.05, 'vth_xicalcoliuhqui_fret', 'vth_oldbrass', 'vth_oldplum')], fabric=WOOL),
                 ease=0.011, ease_end=0.010, bag=0.004),
        legged=True,
    )

    # Feet: Weathered archaic leather yemeni shoes
    feet = _vth_assemble(
        f'vth_{s}_driyan_yemeni', 'Archaic Leather Yemeni Shoes', 'feet', 'chichani',
        boots(f'vth_{s}_driyan_yem', P('soot', 0.08), P('leather', 0.05, [B('top', 0.0, 0.02, 'solid', 'vth_oldbrass')]), top=0.28, ease_top=0.020),
    )

    # Back: Clay-tablet & ancestral bone-scroll twin case on full-footprint Spine2 pad (`clearance = 0.052`)
    bp, dpad = _dorsal_pad(f'vth_{s}_driyan_sc', P('leather', 0.06), size=(0.20, 0.042, 0.25), clearance=0.052)
    tubes_b = []
    for k, xo in enumerate((-0.046, 0.046)):
        p0 = bp + np.array([xo, 0.042, -0.13])
        p1 = bp + np.array([xo, 0.042, 0.16])
        tubes_b.append(tube(f'vth_{s}_driyan_case_{k}', [p0, p1], 0.032, _p_bonepaste('vth_bonepaste', 'vth_oldbrass'), n=10, rigid_joint='Spine2'))
        tubes_b.append(blob(f'vth_{s}_driyan_cap_{k}', p1 + np.array([0.0, 0.0, 0.008]), (0.068, 0.068, 0.024), p_brass, n=10, rows=4, rigid_joint='Spine2'))
    back = _vth_assemble(
        f'vth_{s}_driyan_scroll_case', 'Shumari Clay-Tablet & Ancestor-Bone Scroll Case', 'back', 'chichani',
        _mark_rigid_dorsal([dpad, tubes_b]),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_azoth_dres_overseer(s):
    """3. Azoth (House-Dres Style) Blïtrit Estate Master & Slave-Taker."""
    p_dark_lth = leathery(P('soot', 0.05, [B('bottom', 0.0, 0.025, 'solid', 'vth_oldbrass')], fabric='leather.cuir_bouilli'))
    p_splint = _p_bonepaste('umber', 'vth_oldbrass')
    p_reed = P('totorareed', 0.06, [B('bottom', 0.0, 0.035, 'solid', 'vth_oldplum')], fabric='straw.reed.plaited')
    p_kaun = P('vth_oldplum', 0.05, [
        B('bottom', 0.0, 0.060, 'vth_dres_kaunakes', 'vth_oldbrass', 'vth_oldplum'),
    ], [
        PN(0.0, 1.0, 'vth_dres_kaunakes', 'vth_ichca', 'vth_oldplum', 0.14),
    ], fabric=WOOL)
    p_iron = _p_metal('iron', 'soot', 'metal.iron')
    p_brass = _p_metal('vth_oldbrass', 'soot', 'metal.bronze')

    # Head: Wide woven marsh-reed Dres sun-cowl (`f_low = -0.08`) + sinister dark-leather & brass slave-taker mask
    cowl_shell = _vth_occipital_dome(f'vth_{s}_azoth_cowl_sh', p_dark_lth, f_brow=0.62, f_low=-0.08, high=1.14, ease=0.0185)
    sun_cone = conical_hat(f'vth_{s}_azoth_sunhat', p_reed, f_base=0.63, f_top=1.18, r_base=0.31, r_top=0.02, rows=10, n=36)
    mask_pts = _sculpted_visage_mask(f'vth_{s}_azoth_mask', p_dark_lth, p_brass, eye_paint=P('crimson', 0.02), ease=0.014, mouth=False)
    head = _vth_assemble(
        f'vth_{s}_azoth_dres_cowl', 'Azoth Dres Marsh-Reed Sun-Cowl & Slave-Taker Mask', 'head', 'chichani',
        [cowl_shell, sun_cone, mask_pts], covers_hair=True, covers_face=True,
    )

    # Torso: Lacquered leather & bone-splint plantation corselet-coat + proud baldric + Shumari kaunakes sash
    corselet = torso_tube(f'vth_{s}_azoth_corselet', core.TOP + 0.010, core.KNEE + 0.04, 0.024, p_splint,
                          ease_bottom=0.030, hang_from=core.WAIST, flare=0.125, rows=22, n=44)
    slv = _vth_sleeves(f'vth_{s}_azoth_ov', 'elbow', 0.017, P('vth_oldplum', 0.05, fabric=COTTON), rows=8)
    _pre_expand_trunk_for_sleeves(corselet, slv)
    col = stand_collar(f'vth_{s}_azoth', p_dark_lth, high=0.036)
    paul_l = pauldron(f'vth_{s}_azoth_paul_L', L, p_dark_lth, reach=0.32, ease=0.025)
    paul_r = pauldron(f'vth_{s}_azoth_paul_R', R, p_dark_lth, reach=0.32, ease=0.025)
    baldric = _vth_proud_crossed_sash(f'vth_{s}_azoth_baldric', p_dark_lth, [corselet] + slv, width=0.052)
    kaun_sash = _vth_proud_sash_with_tail(f'vth_{s}_azoth_kaun', p_kaun, p_kaun, [corselet, baldric], tail=0.20)
    torso = _vth_assemble(
        f'vth_{s}_azoth_overseer_corselet', 'Azoth Bone-Splint Corselet & Kaunakes Sash', 'torso', 'chichani',
        [corselet, slv, col, paul_l, paul_r, baldric, kaun_sash],
    )

    # Gloves: Heavy oiled rawhide & brass-knuckle whip-hand gauntlets
    gloves = _vth_assemble(
        f'vth_{s}_azoth_whip_gauntlets', 'Azoth Rawhide Whip-Hand Gauntlets', 'gloves', 'chichani',
        _vth_sealed_full_gloves(f'vth_{s}_azoth_wg', p_dark_lth, p_dark_lth, knuckle_paint=p_brass),
    )

    # Legs: Marsh-estate olive & plum şalvar cleanly under corselet-coat
    legs = _vth_assemble(
        f'vth_{s}_azoth_estate_salvar', 'Azoth Marsh-Estate Gathered Shalvar', 'legs', 'chichani',
        trousers(f'vth_{s}_azoth_slv', P('vth_reedolive', 0.05, [B('bottom', 0.0, 0.05, 'solid', 'vth_oldplum')], fabric=COTTON),
                 ease=0.011, ease_end=0.010, bag=0.004),
        legged=True,
    )

    # Feet: Thick-soled plantation stalker boots
    feet = _vth_assemble(
        f'vth_{s}_azoth_stalker_boots', 'Oiled Leather Plantation Stalker Boots', 'feet', 'chichani',
        boots(f'vth_{s}_azoth_bt', P('soot', 0.08), p_dark_lth, top=0.50, wraps=3, wrap_paint=P('leather', 0.05)),
    )

    # Back: Iron slave-collar manacle ring & plantation tally-rod rack on full-footprint Spine2 pad (`clearance = 0.052`)
    bp, dpad = _dorsal_pad(f'vth_{s}_azoth_mk', p_dark_lth, size=(0.22, 0.044, 0.25), clearance=0.052)
    crossbar = tube(f'vth_{s}_azoth_yoke', [bp + np.array([-0.10, 0.036, 0.07]), bp + np.array([0.10, 0.036, 0.07])], 0.013, p_iron, n=8, rigid_joint='Spine2')
    manacles = []
    for k, xo in enumerate((-0.068, 0.0, 0.068)):
        ctr = bp + np.array([xo, 0.044, 0.015])
        ring_pts = [ctr + np.array([0.034 * math.cos(th), 0.005 * math.sin(th), 0.034 * math.sin(th)]) for th in np.linspace(0, 2 * math.pi, 13)]
        manacles.append(tube(f'vth_{s}_manacle_{k}', ring_pts, 0.0075, p_iron, n=6, rigid_joint='Spine2'))
        manacles.append(tube(f'vth_{s}_tally_{k}', [bp + np.array([xo * 0.8, 0.034, -0.10]), bp + np.array([xo * 0.8, 0.034, 0.07])], 0.008, _p_bonepaste(), n=6, rigid_joint='Spine2'))
    back = _vth_assemble(
        f'vth_{s}_azoth_manacle_rack', 'Iron Slave-Collar Manacles & Plantation Tally Rack', 'back', 'chichani',
        _mark_rigid_dorsal([dpad, crossbar, manacles]),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_azoth_march_warden(s):
    """4. Azoth Shumar/Dalab Borderland Marcher-Warrior."""
    p_bone = _p_bonepaste('vth_bonepaste', 'iron')
    p_brass = _p_metal('vth_oldbrass', 'soot', 'metal.bronze')
    p_iron = _p_metal('iron', 'soot', 'metal.iron')
    p_jade = P('vth_dalabjade', 0.03, [B('top', 0.0, 0.02, 'solid', 'vth_oldbrass')], fabric='stone.ammolite.opalshell')

    # Head: Hooded House-Dres calcined bone-paste & iron nasal war-casque (`f_low = -0.08`, zero bug-chitin!)
    bowl = _vth_occipital_dome(f'vth_{s}_warden_bowl', p_bone, f_brow=0.62, f_low=-0.08, high=1.13, ease=0.0185)
    brow_b = crown_band(f'vth_{s}_warden_brow', p_iron, f0=0.60, f1=0.69, ease=0.020, flare=0.004, rows=4, n=36)
    a, b, up, bk, left, f_nose, *_ = head_landmarks_exact()
    p_nb_top, _ = _snap_on_part(brow_b, a + (b - a) * 0.62 - bk * 0.12, out_push=0.003)
    p_nb_bot = a + (b - a) * max(f_nose, 0.28) - bk * 0.118
    nasal = tube(f'vth_{s}_warden_nasal', [p_nb_top, p_nb_bot], 0.0065, p_iron, n=6, rigid_joint='Head')
    comb = crest(f'vth_{s}_warden_comb', 0.048, p_brass, rows=5, cols=15, base_ease=0.0185, thick=0.010, host_part=bowl)
    head = _vth_assemble(
        f'vth_{s}_azoth_warden_casque', 'Azoth Bone-Paste & Iron Nasal War-Casque', 'head', 'chichani',
        [bowl, brow_b, nasal, comb], covers_hair=True,
    )

    # Torso: Sculpted lamellar brass & iron borderland cuirass + proud soft-synced gorget + pauldrons + krug + jade trophies
    p_warden_plate = P('vth_oldbrass', 0.03, [
        B('top', 0.0, 0.022, 'solid', 'iron'),
        B('bottom', 0.0, 0.024, 'solid', 'iron'),
    ], [
        PN(0.0, 1.0, 'vth_ash_resin_inlay', 'iron', 'vth_oldbrass', 0.16),
    ], fabric='metal.bronze')
    cuir_parts = cuirass_plate(f'vth_{s}_warden_ichca_body', p_warden_plate, trim_paint=p_iron,
                               style='lamellar', faulds=3, ease=0.023)
    slv = _vth_sleeves(f'vth_{s}_warden', 'wrist', 0.017, P('vth_oldplum', 0.05, fabric=WOOL), ease_end=0.0085)
    _pre_expand_trunk_for_sleeves(cuir_parts[0], slv)
    _conform_faulds_proud(cuir_parts)
    col = stand_collar(f'vth_{s}_warden', p_iron, high=0.036)
    gorg = _vth_proud_collar_gorget(f'vth_{s}_warden_gorg', 0.112, p_iron, [cuir_parts[0]] + slv, drop=0.086, v_point=0.024)
    pauls = articulated_pauldrons(f'vth_{s}_warden_pld', p_warden_plate, trim_paint=p_iron,
                                  lames=3, haute_piece=True, ease=0.024)
    belt = _vth_proud_belt(f'vth_{s}_warden_belt', core.WAIST - 0.038, core.WAIST + 0.028, P('leather', 0.05), cuir_parts, clearance=0.0092)
    krug = _krug_mirror_disc(f'vth_{s}_warden', [cuir_parts[0], gorg], core.CHEST + 0.01, 0.064, p_brass, p_jade)
    trophies = []
    for k, an_t in enumerate((-2.35, -1.85, 1.85, 2.35)):
        d_t = np.array([math.sin(an_t), math.cos(an_t), 0.0])
        p_tr, d_out_tr = _snap_on_part(belt, spine_at(core.WAIST) + d_t * 0.18, out_push=0.006)
        tr_b = blob(f'vth_{s}_dalab_trophy_{k}', p_tr + np.array([0.0, 0.0, -0.012]), (0.026, 0.016, 0.034), p_jade, n=8, rows=5, out=d_out_tr, role='trinket')
        tr_b.no_conform = True
        trophies.append(tr_b)
    torso = _vth_assemble(
        f'vth_{s}_azoth_warden_ichca', 'Azoth Lamellar Cuirass, Krug Mirror-Plate & Frontier Trophies', 'torso', 'chichani',
        [cuir_parts, slv, col, gorg, pauls, belt, krug, trophies],
    )

    # Gloves: Sculpted fluted brass & iron marcher vambraces + gauntlets
    gloves = _vth_assemble(
        f'vth_{s}_azoth_warden_vambraces', 'Sculpted Brass & Iron Marcher Vambraces', 'gloves', 'chichani',
        [_expand_vambraces(sculpted_vambraces(f'vth_{s}_warden_vmb', p_warden_plate, trim_paint=p_iron, couter=True, ease=0.021)),
         _vth_sealed_full_gloves(f'vth_{s}_warden_gv', p_iron, P('leather', 0.05), f0=0.86, knuckle_paint=p_brass)],
    )

    # Legs: Tailored oiled-leather border-cavalry şalvar + hinged lamellar thigh tassets
    legs = _vth_assemble(
        f'vth_{s}_azoth_warden_breeches', 'Azoth Border-Lancer Breeches & Hinged Tassets', 'legs', 'chichani',
        [trousers(f'vth_{s}_warden_tr', P('vth_reedolive', 0.05, fabric='leather.buckskin'), ease=0.012, ease_end=0.010, bag=0.004),
         hinged_tassets(f'vth_{s}_warden_tas', p_warden_plate, trim_paint=p_iron, lames=3, ease=0.025)],
        legged=True,
    )

    # Feet: Sculpted shin greaves & knee poleyns over border-cavalry boots
    feet = _vth_assemble(
        f'vth_{s}_azoth_warden_boots', 'Sculpted-Greave Border-Cavalry Boots', 'feet', 'chichani',
        [boots(f'vth_{s}_warden_bt', P('soot', 0.08), P('leather', 0.05), top=0.26, ease_top=0.022),
         sculpted_greaves(f'vth_{s}_warden_grv', p_warden_plate, trim_paint=p_iron, poleyn=True, ease=0.025)],
    )

    # Back: Round chimalli target + twin feathered border-javelins on Spine2 mount (`clearance = 0.052`)
    bp, dpad = _dorsal_pad(f'vth_{s}_warden_bk', P('leather', 0.05), size=(0.22, 0.042, 0.24), clearance=0.052)
    sh_ctr = bp + np.array([0.0, 0.036, 0.02])
    chim = rosette(f'vth_{s}_warden_chimalli', sh_ctr, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                   0.195, P('vth_oldplum', 0.04, [B('bottom', 0.0, 0.05, 'vth_xicalcoliuhqui_fret', 'vth_oldbrass', 'crimson')]),
                   n=16, thick=0.016, rigid_joint='Spine2')
    boss = rosette(f'vth_{s}_warden_cboss', sh_ctr + np.array([0.0, 0.014, 0.0]), BACK_DIR,
                   np.array([1.0, 0.0, 0.0]), 0.062, p_brass, n=12, thick=0.014, rigid_joint='Spine2')
    javs = [
        tube(f'vth_{s}_warden_jav_{k}', [
            sh_ctr + np.array([-0.12 * sgn, -0.008, -0.22]),
            sh_ctr + np.array([0.14 * sgn, -0.008, 0.30]),
        ], 0.009, P('bark', 0.05), n=6, rigid_joint='Spine2')
        for k, sgn in enumerate((-1.0, 1.0))
    ]
    back = _vth_assemble(
        f'vth_{s}_azoth_javelin_chimalli', 'Border-Javelin Quiver & Feathered Chimalli Target', 'back', 'chichani',
        _mark_rigid_dorsal([dpad, chim, boss, javs]),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_heartland_fire_cantor(s):
    """5. Old Heartland Archaic Solstice Cantor & Sacrificer."""
    p_crim = P('vth_porphyry', 0.05, [
        B('bottom', 0.0, 0.075, 'vth_xicalcoliuhqui_fret', 'vth_ashwhite', 'soot'),
        B('top', 0.0, 0.025, 'solid', 'vth_oldbrass'),
    ], [
        PN(0.0, 1.0, 'vth_blitrit_diamond', 'vth_oldbrass', 'vth_porphyry', 0.22),
    ], fabric=WOOL)
    p_bone = _p_bonepaste('vth_ashwhite', 'soot')
    p_obs = P('soot', 0.02, [B('top', 0.0, 0.02, 'solid', 'vth_porphyry')], fabric='stone.obsidian.pancake_flaked')

    # Head: Soot-ash Velothi mitre + occipital skullcap (`f_low = -0.08`) + inscribed ancestor-skull visage mask
    liner = _vth_occipital_dome(f'vth_{s}_cantor_mitre_cap', p_crim, f_brow=0.62, f_low=-0.08, high=1.06, ease=0.0175)
    mitre = tower_hat(f'vth_{s}_cantor_mitre', 0.22, lambda u: (1.0 - 0.35 * (u ** 1.4)), p_crim, f=0.62, ease=0.0195, rows=12, n=36)
    skull_m = _sculpted_visage_mask(f'vth_{s}_cantor_skull', p_bone, p_obs, eye_paint=P('amber', 0.02), ease=0.013)
    head = _vth_assemble(
        f'vth_{s}_cantor_skull_mitre', 'Inscribed Ancestor-Visage & Soot-Ash Velothi Mitre', 'head', 'chichani',
        [liner, mitre, skull_m], covers_hair=True, covers_face=True,
    )

    # Torso: Closed sacrificial crimson xicolli-dalmatic (`WAIST - 0.058`) + bone pectoral yoke + obsidian tecpatl girdle
    dalm = torso_tube(f'vth_{s}_cantor_body', core.TOP + 0.010, core.WAIST - 0.058, 0.025, p_crim, n=44)
    slv = _vth_sleeves(f'vth_{s}_cantor', 'cap', 0.018, p_crim, rows=6)
    _pre_expand_trunk_for_sleeves(dalm, slv)
    col = stand_collar(f'vth_{s}_cantor', p_crim, high=0.036)
    yoke = _vth_proud_collar_gorget(f'vth_{s}_cantor_yoke', 0.105, p_bone, [dalm] + slv, drop=0.088)
    sash = _vth_proud_belt(f'vth_{s}_cantor_sash', core.WAIST - 0.045, core.WAIST + 0.028, p_obs, [dalm], clearance=0.0094)
    torso = _vth_assemble(
        f'vth_{s}_cantor_dalmatic', 'Sacrificial Crimson Xicolli-Dalmatic & Tecpatl Sash', 'torso', 'chichani',
        [dalm, slv, col, yoke, sash],
    )

    # Gloves: Ash-grey Dhelv scripture-wrapped forearms
    p_scr = P('vth_ashwhite', 0.06, [B('top', 0.0, 0.025, 'solid', 'vth_porphyry'), B('bottom', 0.0, 0.025, 'solid', 'soot')], fabric=COTTON)
    gloves = _vth_assemble(
        f'vth_{s}_cantor_scripture_wraps', 'Ash-Grey Scripture-Wrapped Forearms', 'gloves', 'chichani',
        _vth_bracers(f'vth_{s}_cantor_wr', p_scr, f0=0.52, f1=0.95),
    )

    # Legs: Layered ash-and-crimson ceremonial temple skirt (`z_top = core.WAIST + 0.018`, 7.6 cm overlap!)
    legs = _vth_assemble(
        f'vth_{s}_cantor_skirt', 'Layered Ash-and-Crimson Solstice Temple Skirt', 'legs', 'chichani',
        [skirt(f'vth_{s}_cantor_sk', core.ANKLE + 0.07, core.WAIST + 0.018,
               P('soot', 0.05, [B('bottom', 0.0, 0.09, 'vth_xicalcoliuhqui_fret', 'vth_porphyry', 'vth_ashwhite')], fabric=WOOL),
               ease=0.019, flare=0.095)],
        legged=False,
    )

    # Feet: Brass-anklet ritual sandals
    feet = _vth_assemble(
        f'vth_{s}_cantor_sandals', 'Brass-Anklet Solstice Ritual Sandals', 'feet', 'chichani',
        sandal(f'vth_{s}_cantor_snd', P('soot', 0.08), _p_metal('vth_oldbrass', 'soot', 'metal.bronze'), laces=3),
    )

    # Back: Portable solstice fire-brazier / bone-censer dorsal rack (`clearance = 0.052`)
    bp, dpad = _dorsal_pad(f'vth_{s}_cantor_brz', p_obs, size=(0.20, 0.042, 0.24), clearance=0.052)
    b_parts = [dpad]
    for sgn, tag in ((-1.0, 'r'), (1.0, 'l')):
        p0 = bp + np.array([sgn * 0.058, 0.024, 0.02])
        p1 = bp + np.array([sgn * 0.092, 0.042, 0.22])
        b_parts.append(tube(f'vth_{s}_cantor_arm_{tag}', [p0, p1], 0.011, p_bone, n=8, rigid_joint='Spine2'))
        b_parts.append(blob(f'vth_{s}_cantor_bowl_{tag}', p1, (0.068, 0.068, 0.044), _p_metal('vth_oldbrass', 'soot', 'metal.bronze'), n=10, rows=5, rigid_joint='Spine2'))
        b_parts.append(blob(f'vth_{s}_cantor_ember_{tag}', p1 + np.array([0.0, 0.0, 0.020]), (0.046, 0.046, 0.024), P('amber', 0.02), n=8, rows=4, rigid_joint='Spine2'))
    back = _vth_assemble(
        f'vth_{s}_cantor_brazier_rack', 'Portable Solstice Fire-Brazier & Bone-Censer Rack', 'back', 'chichani',
        _mark_rigid_dorsal(b_parts),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_heartland_sipahi(s):
    """6. Shim / Driyan Old-Style Ichcahuipilli Retainer."""
    p_bone = _p_bonepaste('vth_bonepaste', 'vth_oldbrass')
    p_ichca = _p_ichca('vth_ichca', 'vth_oldplum')
    p_brass = _p_metal('vth_oldbrass', 'umber', 'metal.bronze')
    p_quetz = P('quetzal', 0.04, [B('top', 0.0, 0.025, 'solid', 'vth_oldbrass')], fabric='cloth.silk')

    # Head: Molded ochre bone-paste kettle-casque (`f_low = -0.08`) + cliff-racer/quetzal plume crest
    bowl = _vth_occipital_dome(f'vth_{s}_sipahi_bowl', p_bone, f_brow=0.62, f_low=-0.08, high=1.13, ease=0.0185)
    kettle_brim = brim(f'vth_{s}_sipahi_brim', 0.62, 0.054, p_bone, ease=0.019, droop=0.016)
    plume = crest(f'vth_{s}_sipahi_plume', 0.072, p_quetz, rows=6, cols=15, sweep=0.06, base_ease=0.0185, thick=0.012, host_part=bowl)
    head = _vth_assemble(
        f'vth_{s}_sipahi_kettle_helm', 'Ochre Bone-Paste Kettle-Casque & Plume', 'head', 'chichani',
        [bowl, kettle_brim, plume], covers_hair=True,
    )

    # Torso: Sculpted laminar brass sipahi cuirass + proud gorget + articulated pauldrons + krug + pouch belt
    p_sip_plate = P('vth_oldbrass', 0.03, [
        B('top', 0.0, 0.022, 'solid', 'vth_oldplum'),
        B('bottom', 0.0, 0.022, 'solid', 'vth_oldplum'),
    ], [
        PN(0.0, 1.0, 'vth_ash_resin_inlay', 'vth_bonepaste', 'vth_oldbrass', 0.16),
    ], fabric='metal.bronze')
    cuir_parts = cuirass_plate(f'vth_{s}_sipahi_ichca', p_sip_plate, trim_paint=p_brass,
                               style='laminar', faulds=3, ease=0.023)
    slv = _vth_sleeves(f'vth_{s}_sipahi', 'elbow', 0.017, p_ichca, rows=8)
    _pre_expand_trunk_for_sleeves(cuir_parts[0], slv)
    _conform_faulds_proud(cuir_parts)
    col = stand_collar(f'vth_{s}_sipahi', p_brass, high=0.036)
    gorg = _vth_proud_collar_gorget(f'vth_{s}_sipahi_gorg', 0.110, p_brass, [cuir_parts[0]] + slv, drop=0.085, v_point=0.022)
    pauls = articulated_pauldrons(f'vth_{s}_sipahi_pld', p_sip_plate, trim_paint=p_brass,
                                  lames=3, haute_piece=False, ease=0.024)
    belt = _vth_proud_pouch_belt(f'vth_{s}_sipahi_pb', P('leather', 0.05), P('saddle', 0.05), cuir_parts,
                                 z_bot=core.WAIST - 0.038, z_top=core.WAIST + 0.028)
    krug = _krug_mirror_disc(f'vth_{s}_sipahi', [cuir_parts[0], gorg], core.CHEST + 0.01, 0.066, p_brass, P('vth_blitrit', 0.03, fabric='metal.bronze'))
    torso = _vth_assemble(
        f'vth_{s}_sipahi_ichcahuipilli', 'Heartland Laminar Sipahi Cuirass & Brass Krug Plate', 'torso', 'chichani',
        [cuir_parts, slv, col, gorg, pauls, belt, krug],
    )

    # Gloves: Sculpted fluted brass vambraces + elbow couters
    gloves = _vth_assemble(
        f'vth_{s}_sipahi_vambraces', 'Sculpted Brass & Bronze Sipahi Vambraces', 'gloves', 'chichani',
        _expand_vambraces(sculpted_vambraces(f'vth_{s}_sipahi_vmb', p_sip_plate, trim_paint=p_brass, couter=True, ease=0.020)),
    )

    # Legs: Quilted maxtlatl-breeches + hinged brass thigh-tassets
    legs = _vth_assemble(
        f'vth_{s}_sipahi_breeches', 'Heartland Maxtlatl-Breeches & Hinged Brass Tassets', 'legs', 'chichani',
        [trousers(f'vth_{s}_sipahi_tr', P('vth_oldplum', 0.05, [B('bottom', 0.0, 0.05, 'vth_xicalcoliuhqui_fret', 'vth_oldbrass', 'vth_ichca')], fabric=COTTON),
                  ease=0.012, ease_end=0.010, bag=0.004),
         hinged_tassets(f'vth_{s}_sipahi_tas', p_sip_plate, trim_paint=p_brass, lames=3, ease=0.025)],
        legged=True,
    )

    # Feet: Sculpted brass shin-greaves & poleyns over laced sandals
    feet = _vth_assemble(
        f'vth_{s}_sipahi_greave_sandals', 'Laced Sandals & Sculpted Brass Shin-Greaves', 'feet', 'chichani',
        [sandal(f'vth_{s}_sipahi_snd', P('leather', 0.06), p_brass, guard=False, laces=3),
         sculpted_greaves(f'vth_{s}_sipahi_grv', p_sip_plate, trim_paint=p_brass, poleyn=True, ease=0.025)],
    )

    # Back: Round feathered chimalli target-shield on Spine2 pad (`clearance = 0.052`)
    bp, dpad = _dorsal_pad(f'vth_{s}_sipahi_bk', P('leather', 0.05), size=(0.22, 0.042, 0.24), clearance=0.052)
    sh_c = bp + np.array([0.0, 0.036, 0.02])
    chim = rosette(f'vth_{s}_sipahi_chim', sh_c, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                   0.205, P('quetzal', 0.04, [B('bottom', 0.0, 0.06, 'vth_xicalcoliuhqui_fret', 'vth_oldbrass', 'vth_oldplum')]),
                   n=16, thick=0.016, rigid_joint='Spine2')
    boss = rosette(f'vth_{s}_sipahi_cboss', sh_c + np.array([0.0, 0.014, 0.0]), BACK_DIR,
                   np.array([1.0, 0.0, 0.0]), 0.068, p_brass, n=12, thick=0.014, rigid_joint='Spine2')
    back = _vth_assemble(
        f'vth_{s}_sipahi_chimalli', 'Feathered Heartland Chimalli Target-Shield', 'back', 'chichani',
        _mark_rigid_dorsal([dpad, chim, boss]),
    )
    return [head, torso, gloves, legs, feet, back]


# ===========================================================================================================
# PART A: `chichani` — PILLAR II: INNER CRATER & IMPERIAL CAPITAL (`Voth / Almua / Zey'danin / Temple`)
# ===========================================================================================================
def _build_voth_canton_citizen(s):
    """7. Voth Causeway Artisan & Canal Guildsman."""
    p_purp = _p_blitrit('vth_blitrit', 'vth_ashwhite', 'cloth.wool.fulled')
    p_wrap = P('vth_ashwhite', 0.04, [B('bottom', 0.0, 0.03, 'vth_blitrit_diamond', 'vth_blitrit', 'vth_ashwhite')], fabric=COTTON)
    p_gold = _p_metal('vth_tzungold', 'soot', 'metal.gold')

    # Head: Crisp purple-and-white diamond fez-kavuk wrap + occipital fez skullcap (`f_low = -0.08`)
    fez_cap = _vth_occipital_dome(f'vth_{s}_citizen_fez_cap', p_purp, f_brow=0.63, f_low=-0.08, high=1.05, ease=0.0155)
    head = _vth_assemble(
        f'vth_{s}_citizen_fez_kavuk', 'Crisp Blïtrit-and-White Diamond Fez-Kavuk', 'head', 'chichani',
        [fez_cap, turban(f'vth_{s}_citizen_kvk', p_purp, wrap_paint=p_wrap, size=0.52, ribbons=3)],
        covers_hair=True,
    )

    # Torso: Tailored short dolama coat w/ Blïtrit brocade collar & proud sash
    coat = torso_tube(f'vth_{s}_citizen_coat', core.TOP + 0.010, core.WAIST - 0.056, 0.023, p_purp, n=44)
    slv = _vth_sleeves(f'vth_{s}_citizen', 'wrist', 0.017, p_purp, ease_end=0.0085)
    _pre_expand_trunk_for_sleeves(coat, slv)
    col = stand_collar(f'vth_{s}_citizen', p_wrap, high=0.036)
    btns = button_row(f'vth_{s}_citizen', core.CHEST + 0.08, core.WAIST + 0.045, n_buttons=5, paint=p_gold, ease=0.025)
    sash = _vth_proud_belt(
        f'vth_{s}_citizen_sash', core.WAIST - 0.042, core.WAIST + 0.028,
        P('vth_porphyry', 0.04, [B('bottom', 0.0, 0.03, 'vth_xicalcoliuhqui_fret', 'vth_tzungold', 'vth_blitrit')]),
        [coat], clearance=0.0092,
    )
    torso = _vth_assemble(
        f'vth_{s}_citizen_dolama', 'Tailored Voth Canton Dolama Coat & Sash', 'torso', 'chichani',
        [coat, slv, col, btns, sash],
    )

    # Gloves: Dyed leather wrist cuffs (`+6.8 mm` proud of tapered sleeves)
    gloves = _vth_assemble(
        f'vth_{s}_citizen_cuffs', 'Tooled Leather Guild Wrist Cuffs', 'gloves', 'chichani',
        _vth_bracers(f'vth_{s}_cit_c', P('leather', 0.05, [B('top', 0.0, 0.02, 'solid', 'vth_tzungold')]), f0=0.62, f1=0.95),
    )

    # Legs: Full gathered şalvar trousers tapered cleanly at the ankle into yemeni shoes
    legs = _vth_assemble(
        f'vth_{s}_citizen_salvar', 'Gathered Voth Causeway Shalvar Trousers', 'legs', 'chichani',
        trousers(f'vth_{s}_cit_slv', P('slate', 0.05, [B('bottom', 0.0, 0.04, 'vth_blitrit_diamond', 'vth_ashwhite', 'vth_blitrit')], fabric=COTTON),
                 ease=0.016, ease_end=0.011, bag=0.018),
        legged=True,
    )

    # Feet: Upturned purple/tan yemeni shoes
    feet = _vth_assemble(
        f'vth_{s}_citizen_yemeni', 'Upturned Purple-and-Tan Yemeni Shoes', 'feet', 'chichani',
        boots(f'vth_{s}_cit_yem', P('leather', 0.06), P('vth_blitrit', 0.05, [B('top', 0.0, 0.02, 'solid', 'vth_tzungold')], fabric='leather.polished'), top=0.28, ease_top=0.020),
    )

    # Back: Tooled leather canton-guild ledger satchel (`clearance = 0.052`)
    bp, dpad = _dorsal_pad(f'vth_{s}_cit_sat', P('saddle', 0.05), size=(0.20, 0.042, 0.23), clearance=0.052)
    bag = blob(f'vth_{s}_cit_bag', bp + np.array([0.0, 0.044, -0.02]), (0.165, 0.068, 0.175),
               P('saddle', 0.05, [B('bottom', 0.0, 0.03, 'solid', 'vth_tzungold')]), n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    rule = tube(f'vth_{s}_cit_tube', [bp + np.array([-0.08, 0.054, 0.08]), bp + np.array([0.08, 0.054, 0.08])], 0.018, p_gold, n=8, rigid_joint='Spine2')
    back = _vth_assemble(
        f'vth_{s}_citizen_satchel', 'Tooled Leather Canton-Guild Ledger Satchel', 'back', 'chichani',
        _mark_rigid_dorsal([dpad, bag, rule]),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_almua_port_factor(s):
    """8. Almua & Temora Arsenal & Spice-Port Purser."""
    p_ind = P('vth_almuaindigo', 0.04, [
        B('bottom', 0.0, 0.070, 'vth_blitrit_diamond', 'vth_tzungold', 'vth_blitrit'),
        B('top', 0.0, 0.025, 'solid', 'vth_tzungold'),
    ], [
        PN(0.0, 1.0, 'vth_ott_kemha', 'vth_tzungold', 'vth_almuaindigo', 0.24),
    ], fabric='cloth.canvas.oiled')
    p_brass = _p_metal('brass', 'soot', 'metal.bronze')

    # Head: Sea-waxed indigo börk mariner cap + occipital wrap (`f_low = -0.08`) + brass compass-diamond pin
    liner = _vth_occipital_dome(f'vth_{s}_almua_bork_cap', p_ind, f_brow=0.62, f_low=-0.08, high=1.06, ease=0.0175)
    bork = tower_hat(f'vth_{s}_almua_bork_h', 0.17, lambda u: 1.0 - 0.12 * u, p_ind, f=0.62, ease=0.0195, rows=10, n=36)
    a, b, up, bk, left = head_frame()
    p_cp, _ = _snap_on_part(bork, a + (b - a) * 0.74 - bk * 0.12, out_push=0.004)
    head = _vth_assemble(
        f'vth_{s}_almua_mariner_bork', 'Sea-Waxed Indigo Mariner Börk & Compass-Pin', 'head', 'chichani',
        [liner, bork, rosette(f'vth_{s}_almua_pin', p_cp, -bk, left, 0.022, p_brass, n=10, thick=0.010, rigid_joint='Head')],
        covers_hair=True,
    )

    # Torso: Salt-proofed indigo & purple Ottoman mariner kaftan (`ease=0.024`) + standing collar + frogs + proud sash
    kaftan = torso_tube(f'vth_{s}_almua_kaf', core.TOP + 0.010, core.KNEE + 0.06, 0.024, p_ind,
                        ease_bottom=0.030, hang_from=core.WAIST, flare=0.125, rows=24, n=44)
    slv = _vth_sleeves(f'vth_{s}_almua', 'wrist', 0.017, p_ind, ease_end=0.0085)
    _pre_expand_trunk_for_sleeves(kaftan, slv)
    col = stand_collar(f'vth_{s}_almua', P('vth_blitrit', 0.04, fabric='cloth.silk'), high=0.038)
    frogs = button_row(f'vth_{s}_almua_frg', core.CHEST + 0.08, core.WAIST + 0.045, n_buttons=5, paint=p_brass, ease=0.026, double=True)
    sash = _vth_proud_belt(f'vth_{s}_almua_sash', core.WAIST - 0.042, core.WAIST + 0.028, _p_blitrit(), [kaftan], clearance=0.0094)
    torso = _vth_assemble(
        f'vth_{s}_almua_kaftan', 'Salt-Proofed Indigo & Blïtrit Mariner Kaftan', 'torso', 'chichani',
        [kaftan, slv, col, frogs, sash],
    )

    # Gloves: Tarred leather rigger cuffs (`+6.8 mm` proud of tapered sleeves)
    p_tar = leathery(P('soot', 0.05, [B('top', 0.0, 0.02, 'solid', 'brass')], fabric='cloth.oilskin.tarred_seams'))
    gloves = _vth_assemble(
        f'vth_{s}_almua_rigger_cuffs', 'Tarred Sea-Leather Rigger Cuffs', 'gloves', 'chichani',
        _vth_bracers(f'vth_{s}_alm_c', p_tar, f0=0.58, f1=0.95),
    )

    # Legs: Tailored striped maritime şalvar cleanly under kaftan & harbour boots
    legs = _vth_assemble(
        f'vth_{s}_almua_salvar', 'Striped Almua Maritime Shalvar', 'legs', 'chichani',
        trousers(f'vth_{s}_alm_slv', P('sealinen', 0.05, [B('bottom', 0.0, 0.05, 'solid', 'vth_almuaindigo')], fabric='cloth.slops.abaca_stripe'),
                 ease=0.011, ease_end=0.010, bag=0.004),
        legged=True,
    )

    # Feet: Calf-high oiled harbour boots
    feet = _vth_assemble(
        f'vth_{s}_almua_harbour_boots', 'Calf-High Oiled Harbour Boots', 'feet', 'chichani',
        boots(f'vth_{s}_alm_bt', P('soot', 0.08), p_tar, top=0.52, cuff_paint=p_brass),
    )

    # Back: Waterproofed spice-sample canisters & brass chart tube-case (`clearance = 0.052`)
    bp, dpad = _dorsal_pad(f'vth_{s}_alm_bk', p_tar, size=(0.22, 0.044, 0.24), clearance=0.052)
    chart = tube(f'vth_{s}_alm_chart', [bp + np.array([-0.10, 0.044, -0.09]), bp + np.array([0.10, 0.044, 0.13])], 0.030, p_brass, n=10, rigid_joint='Spine2')
    jars = [
        blob(f'vth_{s}_alm_jar_{k}', bp + np.array([xo, 0.048, -0.05]), (0.058, 0.048, 0.082),
             P('vth_porphyry', 0.04, [B('top', 0.0, 0.02, 'solid', 'brass')]), n=10, rows=5, rigid_joint='Spine2')
        for k, xo in enumerate((-0.05, 0.05))
    ]
    back = _vth_assemble(
        f'vth_{s}_almua_chart_case', 'Waterproofed Chart Cylinder & Temora Spice Case', 'back', 'chichani',
        _mark_rigid_dorsal([dpad, chart, jars]),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_zeydanin_colonist(s):
    """9. Zey'danin Throne-Gate Settler & Ranj Planter."""
    p_ochre = P('vth_ashochre', 0.05, [
        B('bottom', 0.0, 0.055, 'vth_blitrit_diamond', 'vth_ashwhite', 'vth_blitrit'),
        B('top', 0.0, 0.022, 'solid', 'vth_blitrit'),
    ], fabric=WOOL)
    p_linen = P('linen', 0.05, [B('bottom', 0.0, 0.045, 'vth_xicalcoliuhqui_fret', 'vth_blitrit', 'vth_ashochre')], fabric='cloth.cotton.muslin')
    p_brass = _p_metal('brass', 'soot', 'metal.bronze')

    # Head: Smoked-obsidian Dunmer ash-goggles over sand-and-purple litham-kavuk (`low = -0.18`)
    cowl = hood(f'vth_{s}_zey_hood', p_ochre, ease=0.022, ease_low=0.032, open_front=0.88, low=-0.18, high=1.08)
    veil = sculpted_faceplate(f'vth_{s}_zey_veil', P('vth_blitrit', 0.05, fabric=COTTON), f_top=0.42, f_bot=-0.04,
                              ease=0.013, span=0.44, rows=9, cols=21, brow_relief=0.0, nose_relief=0.015)
    gogs = _ash_goggles(f'vth_{s}_zey_gog', cowl, p_brass, P('soot', 0.01, fabric='stone.obsidian.pancake_flaked'))
    head = _vth_assemble(
        f'vth_{s}_zeydanin_goggle_kavuk', "Zey'danin Smoked-Obsidian Ash-Goggles & Litham-Kavuk", 'head', 'chichani',
        [cowl, veil, gogs], covers_hair=True, covers_face=True,
    )

    # Torso: Proud volcanic-ash Dunmer mantle over breathable colonial entari + proud pouch belt
    tunic = torso_tube(f'vth_{s}_zey_entari', core.TOP + 0.010, core.WAIST - 0.056, 0.023, p_linen, n=44)
    slv = _vth_sleeves(f'vth_{s}_zey', 'wrist', 0.017, p_linen, ease_end=0.0085)
    _pre_expand_trunk_for_sleeves(tunic, slv)
    col = stand_collar(f'vth_{s}_zey', p_ochre, high=0.038)
    mantle = _vth_proud_collar_gorget(f'vth_{s}_zey_mantle', 0.118, p_ochre, [tunic] + slv, drop=0.098)
    belt = _vth_proud_pouch_belt(f'vth_{s}_zey_pb', P('leather', 0.05), P('vth_blitrit', 0.05), [tunic],
                                 z_bot=core.WAIST - 0.044, z_top=core.WAIST + 0.026)
    torso = _vth_assemble(
        f'vth_{s}_zeydanin_mantle_entari', "Zey'danin High-Collared Volcanic-Ash Mantle & Entari", 'torso', 'chichani',
        [tunic, slv, col, mantle, belt],
    )

    # Gloves: Dust-sealed leather gauntlets
    gloves = _vth_assemble(
        f'vth_{s}_zeydanin_gauntlets', 'Dust-Sealed Colonial Leather Gauntlets', 'gloves', 'chichani',
        _vth_sealed_full_gloves(f'vth_{s}_zey_gv', P('saddle', 0.05), P('leather', 0.05)),
    )

    # Legs: Tailored frontier riding şalvar
    legs = _vth_assemble(
        f'vth_{s}_zeydanin_salvar', 'Frontier Volcanic-Ash Riding Shalvar', 'legs', 'chichani',
        trousers(f'vth_{s}_zey_slv', p_ochre, ease=0.014, ease_end=0.011, bag=0.012),
        legged=True,
    )

    # Feet: Ash-sealed buckled colonial boots
    feet = _vth_assemble(
        f'vth_{s}_zeydanin_boots', 'Ash-Sealed Buckled Colonial Boots', 'feet', 'chichani',
        boots(f'vth_{s}_zey_bt', P('soot', 0.08), P('saddle', 0.05), top=0.50, wraps=2, wrap_paint=p_brass),
    )

    # Back: Terracotta ranj-seedling pot & sealed caldera water-flask pack (`clearance = 0.052`)
    bp, dpad = _dorsal_pad(f'vth_{s}_zey_bk', P('leather', 0.05), size=(0.21, 0.044, 0.24), clearance=0.052)
    pot = blob(f'vth_{s}_zey_pot', bp + np.array([-0.042, 0.052, -0.01]), (0.095, 0.082, 0.135),
               P('terracotta', 0.06, [B('top', 0.0, 0.025, 'solid', 'vth_blitrit')]), n=12, rows=6, rigid_joint='Spine2')
    sprout = blob(f'vth_{s}_zey_leaf', bp + np.array([-0.042, 0.055, 0.085]), (0.065, 0.055, 0.065), P('jade', 0.05), n=8, rows=4, rigid_joint='Spine2')
    flask = tube(f'vth_{s}_zey_flask', [bp + np.array([0.055, 0.048, -0.09]), bp + np.array([0.055, 0.048, 0.09])], 0.032, p_brass, n=10, rigid_joint='Spine2')
    back = _vth_assemble(
        f'vth_{s}_zeydanin_ranj_pack', 'Terracotta Ranj-Seedling & Sealed Caldera Water Pack', 'back', 'chichani',
        _mark_rigid_dorsal([dpad, pot, sprout, flask]),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_voth_palace_pasha(s):
    """10. Voth Palace-Canton Patrician / Pasha."""
    p_kemha = P('vth_blitrit', 0.03, [
        B('bottom', 0.0, 0.095, 'vth_ott_kemha', 'vth_tzungold', 'vth_porphyry'),
        B('top', 0.0, 0.030, 'solid', 'vth_tzungold'),
    ], [
        PN(0.0, 1.0, 'vth_ott_kemha', 'vth_tzungold', 'vth_blitrit', 0.22),
    ], fabric='cloth.silk')
    p_crim_gold = P('vth_porphyry', 0.03, [
        B('bottom', 0.0, 0.075, 'vth_blitrit_diamond', 'vth_tzungold', 'vth_blitrit'),
    ], [
        PN(0.0, 1.0, 'tzintzun_tapestry', 'vth_tzungold', 'vth_porphyry', 0.24),
    ], fabric='cloth.velvet.cut')
    p_gold = _p_metal('vth_tzungold', 'vth_indoverd', 'metal.gold')

    # Head: Towering bulbous gold-brocaded Ottoman kavuk + silk occipital cap (`f_low = -0.08`)
    kav_cap = _vth_occipital_dome(f'vth_{s}_pasha_kvk_cap', p_kemha, f_brow=0.63, f_low=-0.08, high=1.05, ease=0.0155)
    head = _vth_assemble(
        f'vth_{s}_pasha_kavuk', 'Towering Gold-Brocaded Kavuk & Solar Aigrette', 'head', 'chichani',
        [kav_cap, turban(f'vth_{s}_pasha_kvk', P('vth_tzungold', 0.03, fabric='cloth.silk'), wrap_paint=p_kemha, jewel_paint=P('vth_indoverd', 0.02, fabric='metal.gold'), size=0.95, ribbons=5)],
        covers_hair=True,
    )

    # Torso: Floor-length crimson-and-purple kemha ceremonial kaftan + proud Tzun collar + proud sash
    kaftan = torso_tube(f'vth_{s}_pasha_kaftan', core.ANKLE + 0.08, core.TOP + 0.008, 0.023, p_kemha,
                        hang_from=core.WAIST - 0.02, flare=0.082, rows=24, n=44)
    slv = _vth_sleeves(f'vth_{s}_pasha', 'wrist', 0.017, p_crim_gold, ease_end=0.0085)
    _pre_expand_trunk_for_sleeves(kaftan, slv)
    col = stand_collar(f'vth_{s}_pasha', p_gold, high=0.034)
    yoke = _vth_proud_collar_gorget(f'vth_{s}_pasha_yoke', 0.110, p_gold, [kaftan] + slv, drop=0.078)
    sash = _vth_proud_sash_with_tail(f'vth_{s}_pasha_sash', p_gold, p_crim_gold, [kaftan], tail=0.24)
    torso = _vth_assemble(
        f'vth_{s}_pasha_kemha_kaftan', 'Floor-Length Crimson-and-Blïtrit Kemha Ceremonial Kaftan', 'torso', 'chichani',
        [kaftan, slv, col, yoke, sash],
    )

    # Gloves: Gold-and-jade signet ring court gauntlets (`+7.2 mm` proud over tapered sleeves)
    gloves = _vth_assemble(
        f'vth_{s}_pasha_ring_cuffs', 'Gold-Filigree & Jade Signet Court Gauntlets', 'gloves', 'chichani',
        _vth_sealed_full_gloves(f'vth_{s}_pasha_gv', p_gold, P('vth_blitrit', 0.03, fabric='cloth.silk'), ring_paint=P('jade', 0.02, fabric='metal.gold')),
    )

    # Legs: Silk brocade court şalvar cleanly under floor kaftan
    legs = _vth_assemble(
        f'vth_{s}_pasha_salvar', 'Silk Brocade Palace Court Shalvar', 'legs', 'chichani',
        trousers(f'vth_{s}_pasha_slv', p_crim_gold, ease=0.011, ease_end=0.010, bag=0.004),
        legged=True,
    )

    # Feet: Gilt-embroidered crimson court boots
    feet = _vth_assemble(
        f'vth_{s}_pasha_court_boots', 'Gilt-Embroidered Porphyry Court Boots', 'feet', 'chichani',
        boots(f'vth_{s}_pasha_bt', p_gold, p_crim_gold, top=0.44, cuff_paint=p_gold),
    )

    # Back: Proud draped gold-filigree silk mantle (`stiff=0.88, layer=2`, `+90 mm` at CROTCH, `no_conform=True`)
    back = _vth_assemble(
        f'vth_{s}_pasha_silk_mantle', 'Draped Gold-Filigree & Kemha Silk Mantle', 'back', 'chichani',
        [_vth_proud_rear_cape(f'vth_{s}_pasha_cape', core.KNEE + 0.04, p_crim_gold, [kaftan, col, yoke, sash])],
    )
    return [head, torso, gloves, legs, feet, back]


def _build_caldera_scout(s):
    """11. Inner Crater Ash-Waste Outrider & Secret-Police Hound."""
    p_ebon = _p_bonepaste('vth_ebonresin', 'brass')
    p_purp = _p_blitrit('vth_blitrit', 'vth_ashwhite', 'cloth.wool.fulled')
    p_ash = P('ashrobe', 0.05, [B('bottom', 0.0, 0.04, 'solid', 'vth_blitrit')], fabric=WOOL)

    # Head: Wrapped ash-cowl (`low = -0.18`) + amber volcanic slit-goggles
    cowl = hood(f'vth_{s}_scout_hood', p_ash, ease=0.022, ease_low=0.032, open_front=0.86, low=-0.18, high=1.08)
    mask = sculpted_faceplate(f'vth_{s}_scout_fmask', p_ebon, f_top=0.42, f_bot=-0.04, ease=0.013, span=0.44, rows=9, cols=21)
    gogs = _ash_goggles(f'vth_{s}_scout_gog', cowl, _p_metal('brass', 'soot', 'metal.bronze'), P('amber', 0.01))
    head = _vth_assemble(
        f'vth_{s}_scout_ash_cowl', 'Wrapped Caldera Ash-Cowl & Amber Slit-Goggles', 'head', 'chichani',
        [cowl, mask, gogs], covers_hair=True, covers_face=True,
    )

    # Torso: Sculpted blackened-iron ash-resin cuirass + proud gorget + asymmetric pauldron + proud sash & pouch belt
    p_ebon_metal = P('vth_ebonresin', 0.03, [
        B('top', 0.0, 0.020, 'solid', 'brass'),
        B('bottom', 0.0, 0.020, 'solid', 'brass'),
    ], [
        PN(0.0, 1.0, 'vth_ash_resin_inlay', 'brass', 'vth_ebonresin', 0.16),
    ], fabric='metal.iron')
    p_sc_brass = _p_metal('brass', 'soot', 'metal.bronze')
    cuir_parts = cuirass_plate(f'vth_{s}_scout_brig', p_ebon_metal, trim_paint=p_sc_brass,
                               style='lamellar', faulds=2, ease=0.021)
    slv = _vth_sleeves(f'vth_{s}_scout', 'wrist', 0.017, p_purp, ease_end=0.0085)
    _pre_expand_trunk_for_sleeves(cuir_parts[0], slv)
    _conform_faulds_proud(cuir_parts)
    col = stand_collar(f'vth_{s}_scout', p_ebon_metal, high=0.036)
    gorg = _vth_proud_collar_gorget(f'vth_{s}_scout_gorg', 0.114, p_ebon_metal, [cuir_parts[0]] + slv, drop=0.100, v_point=0.024)
    paul_l = articulated_pauldron(f'vth_{s}_scout_pL', L, p_ebon_metal, trim_paint=p_sc_brass,
                                  lames=3, haute_piece=True, ease=0.024)
    sash = _vth_proud_crossed_sash(f'vth_{s}_scout_band', p_purp, cuir_parts + [gorg, col] + slv, width=0.072, z_bot=core.WAIST - 0.042)
    belt_pt = _vth_proud_belt(f'vth_{s}_scout_pb_b', core.WAIST - 0.046, core.WAIST + 0.034, P('soot', 0.05), cuir_parts + [sash], clearance=0.0128)
    belt = [belt_pt]
    c_sc_w = spine_at(core.WAIST + 0.018)
    for k_p, d_p in enumerate((np.array([-0.82, -0.57, 0.0]), np.array([0.88, -0.47, 0.0]))):
        du_p = d_p / np.linalg.norm(d_p)
        ps_p, do_p = _snap_on_part([belt_pt, sash], c_sc_w + du_p * 0.18, out_push=0.012)
        pch_s = blob(f'vth_{s}_scout_pouch{k_p}', ps_p, (0.074, 0.032, 0.078), p_sc_brass, n=12, rows=5, out=do_p, role='trinket')
        pch_s.no_conform = True
        belt.append(pch_s)
    torso = _vth_assemble(
        f'vth_{s}_scout_brigandine', 'Sculpted Ebony Ash-Resin Plate & Dolama', 'torso', 'chichani',
        [cuir_parts, slv, col, gorg, paul_l, sash, belt],
    )

    # Gloves: Sculpted ebony-iron vambraces & scout gauntlets
    gloves = _vth_assemble(
        f'vth_{s}_scout_gloves', 'Articulated Ebony-Iron Scout Vambraces & Gloves', 'gloves', 'chichani',
        [_expand_vambraces(sculpted_vambraces(f'vth_{s}_scout_vmb', p_ebon_metal, trim_paint=p_sc_brass, couter=False, ease=0.021)),
         _vth_sealed_full_gloves(f'vth_{s}_scout_gv', p_ebon_metal, P('soot', 0.05), f0=0.86, knuckle_paint=p_sc_brass)],
    )

    # Legs: Tapered ash-cloth şalvar
    legs = _vth_assemble(
        f'vth_{s}_scout_salvar', 'Tapered Caldera Ash-Cloth Shalvar', 'legs', 'chichani',
        trousers(f'vth_{s}_scout_slv', p_ash, ease=0.014, ease_end=0.011, bag=0.012),
        legged=True,
    )

    # Feet: Wrapped desert-ash stalker boots
    feet = _vth_assemble(
        f'vth_{s}_scout_boots', 'Wrapped Caldera-Ash Stalker Boots', 'feet', 'chichani',
        boots(f'vth_{s}_scout_bt', P('soot', 0.08), p_ebon, top=0.52, wraps=3, wrap_paint=p_ash),
    )

    # Back: Repeating dart-quiver & ash-filter canteen on full-footprint Spine2 pad (`clearance = 0.052`)
    bp, dpad = _dorsal_pad(f'vth_{s}_scout_bk', p_ebon, size=(0.21, 0.044, 0.24), clearance=0.052)
    quiv = tube(f'vth_{s}_scout_quiv', [bp + np.array([-0.04, 0.044, -0.13]), bp + np.array([0.05, 0.046, 0.19])], 0.034, p_ebon, n=10, rigid_joint='Spine2')
    darts = [
        tube(f'vth_{s}_scout_dart_{k}', [bp + np.array([0.04 + 0.014 * (k - 1), 0.048, 0.14]), bp + np.array([0.05 + 0.016 * (k - 1), 0.052, 0.25])],
             0.006, _p_metal('brass', 'soot', 'metal.bronze'), n=6, rigid_joint='Spine2')
        for k in range(3)
    ]
    cant = blob(f'vth_{s}_scout_cant', bp + np.array([-0.055, 0.048, -0.04]), (0.068, 0.046, 0.092), _p_metal('brass', 'soot', 'metal.bronze'), n=10, rows=5, rigid_joint='Spine2')
    back = _vth_assemble(
        f'vth_{s}_scout_quiver_pack', 'Repeating Dart-Quiver & Ash-Filter Canteen', 'back', 'chichani',
        _mark_rigid_dorsal([dpad, quiv, darts, cant]),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_chosen_janissary(s):
    """12. Chosen of Tzintzun Solar Janissary Guard."""
    p_crim = P('vth_porphyry', 0.03, [
        B('bottom', 0.0, 0.075, 'vth_ott_kemha', 'vth_tzungold', 'vth_blitrit'),
        B('top', 0.0, 0.025, 'solid', 'vth_tzungold'),
    ], [
        PN(0.0, 1.0, 'chosen_tapestry', 'vth_tzungold', 'vth_porphyry', 0.22),
    ], fabric='cloth.wool.fulled')
    p_gold = _p_metal('vth_tzungold', 'vth_porphyry', 'metal.gold')

    # Head: Tall folded crimson-and-gold Janissary börk + occipital skullcap (`f_low = -0.08`) + kaşıklık plume
    liner = _vth_occipital_dome(f'vth_{s}_jan_bork_cap', p_crim, f_brow=0.62, f_low=-0.08, high=1.06, ease=0.0175)
    bork = tower_hat(f'vth_{s}_jan_bork_c', 0.21, lambda u: 1.0 + 0.06 * math.sin(u * math.pi), p_crim, f=0.62, ease=0.0195, rows=12, n=36)
    brow_g = crown_band(f'vth_{s}_jan_brow', p_gold, f0=0.60, f1=0.70, ease=0.021, flare=0.004, rows=4, n=36)
    a, b, up, bk, left = head_frame()
    p_bk_top, _ = _snap_on_part(bork, a + (b - a) * 1.15 + bk * 0.10, out_push=0.002)
    p_bk_bot = a + (b - a) * 0.14 + bk * 0.128
    yatirma = tube(f'vth_{s}_jan_yatirma', [p_bk_top, 0.5 * (p_bk_top + p_bk_bot) + bk * 0.015, p_bk_bot], 0.036, p_crim, n=10, rigid_joint='Head')
    p_fr, _ = _snap_on_part(brow_g, a + (b - a) * 0.66 - bk * 0.12, out_push=0.004)
    kasik = rosette(f'vth_{s}_jan_sunface', p_fr, -bk, left, 0.028, p_gold, n=12, thick=0.012, rigid_joint='Head')
    plume = horn(f'vth_{s}_jan_plume', [p_fr + up * 0.01, p_fr + up * 0.16 - bk * 0.01, p_fr + up * 0.26 + bk * 0.04],
                 0.015, 0.004, P('quetzal', 0.03, fabric='cloth.silk'), n=8, rows=8, rigid_joint='Head')
    head = _vth_assemble(
        f'vth_{s}_janissary_bork', 'Tall Folded Solar Janissary Börk & Kashıklık Plume', 'head', 'chichani',
        [liner, bork, brow_g, yatirma, kasik, plume], covers_hair=True,
    )

    # Torso: Solar-gold musculata cuirass (`TOP..WAIST-0.026`) + non-bleeding crimson dolama skirt (`WAIST+0.014..KNEE+0.06`)
    #        joined cleanly under a wide proud Blïtrit sash (`INNER_VEST_BLEED == 0 px`, `SASH_BLEED == 0 px`!)
    p_jan_plate = P('vth_tzungold', 0.02, [
        B('top', 0.0, 0.022, 'solid', 'vth_porphyry'),
        B('bottom', 0.0, 0.022, 'solid', 'vth_porphyry'),
    ], [
        PN(0.0, 1.0, 'vth_ash_resin_inlay', 'vth_porphyry', 'vth_tzungold', 0.16),
    ], fabric='metal.gold')
    cuir_parts = cuirass_plate(f'vth_{s}_jan_cuir', p_jan_plate, trim_paint=p_gold,
                               z_top=core.TOP + 0.008, z_bot=core.WAIST - 0.026,
                               style='musculata', faulds=0, ease=0.021)
    dolama = torso_tube(f'vth_{s}_jan_dolama', core.WAIST + 0.014, core.KNEE + 0.06, 0.020, p_crim,
                        ease_bottom=0.028, hang_from=core.WAIST, flare=0.125, rows=16, n=44)
    slv = _vth_sleeves(f'vth_{s}_jan', 'wrist', 0.017, _p_blitrit(), ease_end=0.0085)
    _pre_expand_trunk_for_sleeves(cuir_parts[0], slv)
    col = stand_collar(f'vth_{s}_jan', p_gold, high=0.036)
    gorg = _vth_proud_collar_gorget(f'vth_{s}_jan_gorg', 0.112, p_gold, [cuir_parts[0]] + slv, drop=0.086, v_point=0.024)
    pauls = articulated_pauldrons(f'vth_{s}_jan_pld', p_jan_plate, trim_paint=p_gold,
                                  lames=3, haute_piece=True, ease=0.025)
    sash = _vth_proud_sash_with_tail(f'vth_{s}_jan_sash', _p_blitrit(), p_gold, [cuir_parts[0], dolama], tail=0.22, clearance=0.0096)
    krug = _krug_mirror_disc(f'vth_{s}_jan', [cuir_parts[0], gorg], core.CHEST + 0.01, 0.066, p_gold, P('vth_indoverd', 0.02, fabric='metal.gold'))
    torso = _vth_assemble(
        f'vth_{s}_janissary_dolama', 'Solar Janissary Musculata Cuirass, Dolama & Articulated Pauldrons', 'torso', 'chichani',
        [dolama, cuir_parts, slv, col, gorg, pauls, sash, krug],
    )

    # Gloves: Sculpted solar-gold vambraces & gauntlets
    gloves = _vth_assemble(
        f'vth_{s}_janissary_vambraces', 'Sculpted Solar-Gold Janissary Vambraces & Gauntlets', 'gloves', 'chichani',
        [_expand_vambraces(sculpted_vambraces(f'vth_{s}_jan_vmb', p_jan_plate, trim_paint=p_gold, couter=True, ease=0.021)),
         _vth_sealed_full_gloves(f'vth_{s}_jan_gv', p_gold, P('vth_porphyry', 0.04), f0=0.86, knuckle_paint=p_gold)],
    )

    # Legs: Tailored armored şalvar cleanly under dolama
    legs = _vth_assemble(
        f'vth_{s}_janissary_salvar', 'Armored Solar Janissary Shalvar', 'legs', 'chichani',
        trousers(f'vth_{s}_jan_slv', _p_blitrit(), ease=0.011, ease_end=0.010, bag=0.004),
        legged=True,
    )

    # Feet: Sculpted solar-gold greaves & knee poleyns over Janissary boots
    feet = _vth_assemble(
        f'vth_{s}_janissary_boots', 'Sculpted Gilt-Greave Solar Janissary Boots', 'feet', 'chichani',
        [boots(f'vth_{s}_jan_bt', p_gold, P('vth_porphyry', 0.04), top=0.26, ease_top=0.022),
         sculpted_greaves(f'vth_{s}_jan_grv', p_jan_plate, trim_paint=p_gold, poleyn=True, ease=0.025)],
    )

    # Back: Ottoman-Aztec feathered solar tuğ back-pennon (`clearance = 0.052`)
    bp, dpad = _dorsal_pad(f'vth_{s}_jan_bk', p_gold, size=(0.19, 0.042, 0.23), clearance=0.052)
    mast_b = bp + np.array([0.0, 0.032, -0.06])
    mast_t = bp + np.array([0.0, 0.044, 0.34])
    mast = tube(f'vth_{s}_jan_mast', [mast_b, mast_t], 0.011, p_gold, n=8, rigid_joint='Spine2')
    finial = rosette(f'vth_{s}_jan_finial', mast_t, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                     0.052, p_gold, n=12, thick=0.014, rigid_joint='Spine2')
    tug_l = tassel(f'vth_{s}_jan_tugL', mast_t + np.array([-0.040, 0.0, -0.02]), 0.14, 0.018, p_crim, rigid_joint='Spine2')
    tug_r = tassel(f'vth_{s}_jan_tugR', mast_t + np.array([0.040, 0.0, -0.02]), 0.14, 0.018, p_crim, rigid_joint='Spine2')
    back = _vth_assemble(
        f'vth_{s}_janissary_tug_pennon', 'Solar Tugh Horsetail & Sun-Disc Back-Standard', 'back', 'chichani',
        _mark_rigid_dorsal([dpad, mast, finial, tug_l, tug_r]),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_temple_ordinator(s):
    """13. HERO / ICONIC: Temple Ordinator & Secret Police (Green-and-Gold + Golden Ancestor War-Mask)."""
    p_gold = _p_metal('vth_tzungold', 'vth_indoverd', 'metal.gold')
    p_frieze = P('vth_indoverd', 0.03, [
        B('bottom', 0.0, 0.070, 'vth_ordinator_emerald', 'vth_tzungold', 'vth_indoverd'),
        B('top', 0.0, 0.026, 'solid', 'vth_tzungold'),
    ], [
        PN(0.0, 1.0, 'ordinator_cuirass', 'vth_tzungold', 'vth_indoverd', 0.18),
    ], fabric='cloth.silk')
    p_bone = _p_bonepaste('vth_bonepaste', 'vth_tzungold')
    p_purp = _p_blitrit('vth_blitrit', 'vth_tzungold', 'cloth.silk')

    # Head: HERO Indoril-Aztec sculpted golden ancestor war-mask (`f_low = -0.08`, zero bug-chitin!)
    bowl = _vth_occipital_dome(f'vth_{s}_ord_bowl', p_bone, f_brow=0.62, f_low=-0.08, high=1.13, ease=0.0185)
    mask_pts = _sculpted_visage_mask(f'vth_{s}_ord_mask', p_gold, P('vth_indoverd', 0.02, fabric='metal.gold'),
                                     eye_paint=P('soot', 0.01), ease=0.014, f_top=0.70, f_bot=-0.02)
    comb = crest(f'vth_{s}_ord_crest', 0.092, p_gold, rows=7, cols=17, sweep=0.045, a0=-0.92, a1=1.42,
                 base_ease=0.0185, thick=0.012, host_part=bowl)
    head = _vth_assemble(
        f'vth_{s}_ordinator_war_mask', 'Ordinator Golden Ancestor War-Mask & Solar Crest', 'head', 'chichani',
        [bowl, mask_pts, comb], covers_hair=True, covers_face=True,
    )

    # Torso: HERO Sculpted Gothic Indoril Gold & Emerald-Frieze Plate Cuirass + proud gorget + pauldrons + belt
    p_ord_plate = P('vth_tzungold', 0.02, [
        B('bottom', 0.0, 0.032, 'vth_ordinator_emerald', 'vth_tzungold', 'vth_indoverd'),
        B('top', 0.0, 0.024, 'solid', 'vth_indoverd'),
    ], [
        PN(0.0, 1.0, 'ordinator_cuirass', 'vth_tzungold', 'vth_indoverd', 0.18),
    ], fabric='metal.gold')
    p_ord_emerald_metal = P('vth_indoverd', 0.03, [
        B('top', 0.0, 0.020, 'solid', 'vth_tzungold'),
        B('bottom', 0.0, 0.020, 'solid', 'vth_tzungold'),
    ], fabric='metal.bronze')
    cuir_parts = cuirass_plate(f'vth_{s}_ord_cuir', p_ord_plate, trim_paint=p_ord_emerald_metal,
                               style='gothic', keel=0.020, faulds=3, ease=0.024)
    slv = _vth_sleeves(f'vth_{s}_ord', 'wrist', 0.017, p_purp, ease_end=0.0085)
    _pre_expand_trunk_for_sleeves(cuir_parts[0], slv)
    _conform_faulds_proud(cuir_parts)
    col = stand_collar(f'vth_{s}_ord', p_gold, high=0.036)
    gorg = _vth_proud_collar_gorget(f'vth_{s}_ord_gorg', 0.112, p_gold, [cuir_parts[0]] + slv, drop=0.086, v_point=0.024)
    pauls = articulated_pauldrons(f'vth_{s}_ord_pld', p_ord_plate, trim_paint=p_ord_emerald_metal,
                                  lames=3, haute_piece=True, ease=0.024)
    belt = _vth_proud_belt(f'vth_{s}_ord_belt', core.WAIST - 0.038, core.WAIST + 0.028, p_ord_emerald_metal, cuir_parts, clearance=0.0092)
    krug = _krug_mirror_disc(f'vth_{s}_ord', [cuir_parts[0], gorg], core.CHEST + 0.01, 0.066, p_gold, P('vth_indoverd', 0.02, fabric='metal.gold'))
    torso = _vth_assemble(
        f'vth_{s}_ordinator_cuirass', 'Ordinator Sculpted Emerald-and-Gold Gothic Cuirass & Pauldrons', 'torso', 'chichani',
        [cuir_parts, slv, col, gorg, pauls, belt, krug],
    )

    # Gloves: Sculpted fluted gilt vambraces + winged couters + gauntlets
    gloves = _vth_assemble(
        f'vth_{s}_ordinator_gauntlets', 'Articulated Gilt-and-Emerald Ordinator Vambraces & Gauntlets', 'gloves', 'chichani',
        [_expand_vambraces(sculpted_vambraces(f'vth_{s}_ord_vmb', p_ord_plate, trim_paint=p_ord_emerald_metal, couter=True, ease=0.021)),
         _vth_sealed_full_gloves(f'vth_{s}_ord_gv', p_gold, p_frieze, f0=0.86, knuckle_paint=p_gold)],
    )

    # Legs: Plated Ordinator şalvar + 4-lame hinged golden thigh tassets
    legs = _vth_assemble(
        f'vth_{s}_ordinator_tassets', 'Ordinator Blïtrit Shalvar & Hinged Golden Plate Tassets', 'legs', 'chichani',
        [trousers(f'vth_{s}_ord_slv', p_purp, ease=0.012, ease_end=0.010, bag=0.004),
         hinged_tassets(f'vth_{s}_ord_tas', p_ord_plate, trim_paint=p_ord_emerald_metal, lames=4, ease=0.026)],
        legged=True,
    )

    # Feet: Sculpted emerald-and-gold shin greaves & winged knee poleyns
    feet = _vth_assemble(
        f'vth_{s}_ordinator_greaves', 'Emerald-and-Gold Sculpted Ordinator Greaves & Poleyns', 'feet', 'chichani',
        [boots(f'vth_{s}_ord_bt', p_gold, p_ord_emerald_metal, top=0.26, ease_top=0.022),
         sculpted_greaves(f'vth_{s}_ord_grv', p_ord_plate, trim_paint=p_ord_emerald_metal, poleyn=True, ease=0.025)],
    )

    # Back: Inscribed Dhelv scripture-seals & octagonal golden solar halo-standard on Spine2 mount (`clearance = 0.052`)
    bp, dpad = _dorsal_pad(f'vth_{s}_ord_bk', p_bone, size=(0.20, 0.042, 0.24), clearance=0.052)
    c_halo = np.array([0.0, bp[1] + 0.110, J('Neck')[2] + 0.110])
    r_h = 0.210
    pylons = [
        tube(f'vth_{s}_ord_pyl_{tag}', [bp + np.array([sgn * 0.046, 0.020, 0.04]), c_halo + np.array([sgn * r_h * 0.45, 0.0, -r_h * 0.86])],
             0.0095, p_gold, n=6, rigid_joint='Spine2')
        for sgn, tag in ((-1.0, 'r'), (1.0, 'l'))
    ]
    ring_pts = [c_halo + np.array([r_h * math.sin(th), 0.0, r_h * math.cos(th)]) for th in np.linspace(0, 2 * math.pi, 9)]
    hring = tube(f'vth_{s}_ord_hring', ring_pts, 0.011, p_gold, n=8, rigid_joint='Spine2')
    seals = [
        tassel(f'vth_{s}_ord_seal_{tag}', c_halo + np.array([sgn * 0.115, 0.0, -0.105]), 0.15, 0.016,
               P('vth_ashwhite', 0.04, [B('bottom', 0.0, 0.03, 'solid', 'vth_porphyry')]), rigid_joint='Spine2')
        for sgn, tag in ((-1.0, 'r'), (1.0, 'l'))
    ]
    back = _vth_assemble(
        f'vth_{s}_ordinator_halo_seal', 'Ordinator Solar Halo-Standard & Dhelv Scripture Seals', 'back', 'chichani',
        _mark_rigid_dorsal([dpad, pylons, hring, seals]),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_sun_high_priest(s):
    """14. Temple Canton Crimson-and-Gold High Hierophant."""
    p_vest = P('vth_porphyry', 0.03, [
        B('bottom', 0.0, 0.095, 'tzintzun_tapestry', 'vth_tzungold', 'vth_blitrit'),
        B('top', 0.0, 0.030, 'solid', 'vth_tzungold'),
    ], [
        PN(0.0, 1.0, 'tzintzun_tapestry', 'vth_tzungold', 'vth_porphyry', 0.22),
    ], fabric='cloth.silk')
    p_gold = _p_metal('vth_tzungold', 'vth_porphyry', 'metal.gold')
    p_jade = P('jade', 0.03, [B('bottom', 0.0, 0.035, 'vth_xicalcoliuhqui_fret', 'vth_tzungold', 'vth_porphyry')], fabric='cloth.silk')

    # Head: Tiered Aztec-Velothi solar mitre-crown + occipital skullcap (`f_low = -0.08`) + radiant golden rays
    liner = _vth_occipital_dome(f'vth_{s}_priest_mitre_cap', p_vest, f_brow=0.62, f_low=-0.08, high=1.06, ease=0.0175)
    mitre = tower_hat(f'vth_{s}_priest_mitre', 0.24, lambda u: 1.0 - 0.18 * u + 0.06 * math.cos(u * 4 * math.pi),
                      p_vest, f=0.62, ease=0.0195, rows=14, n=36)
    rays = fan(f'vth_{s}_priest_rays', 0.088, 0.215, 1.15, p_gold, rows=7, cols=15, tilt=0.12, back=0.015, curl=0.02, rigid_joint='Head')
    head = _vth_assemble(
        f'vth_{s}_priest_solar_mitre', 'Tiered Aztec-Velothi Crimson-and-Gold Solar Mitre', 'head', 'chichani',
        [liner, mitre, rays], covers_hair=True,
    )

    # Torso: Floor-length porphyry-crimson & gold liturgical vestment + proud jade/gold quechquemitl + proud sash
    robe = torso_tube(f'vth_{s}_priest_robe_b', core.TOP + 0.010, core.ANKLE + 0.08, 0.024, p_vest,
                      ease_bottom=0.032, hang_from=core.WAIST, flare=0.130, rows=26, n=44)
    slv = _vth_sleeves(f'vth_{s}_priest', 'wrist', 0.017, p_vest, ease_end=0.0085)
    _pre_expand_trunk_for_sleeves(robe, slv)
    col = stand_collar(f'vth_{s}_priest', p_gold, high=0.036)
    quech = _vth_proud_collar_gorget(f'vth_{s}_priest_quech', 0.120, p_jade, [robe] + slv, drop=0.098)
    sash = _vth_proud_sash_with_tail(f'vth_{s}_priest_sash', p_gold, p_jade, [robe], tail=0.24)
    pect = _krug_mirror_disc(f'vth_{s}_priest', [robe, quech], core.CHEST + 0.01, 0.066, p_gold, P('soot', 0.01, fabric='stone.obsidian.pancake_flaked'))
    torso = _vth_assemble(
        f'vth_{s}_priest_vestment', 'Crimson-and-Gold High Hierophant Vestment & Quechquemitl', 'torso', 'chichani',
        [robe, slv, col, quech, sash, pect],
    )

    # Gloves: Ritual gold-filigree cuffs (`+6.8 mm` proud of tapered sleeves)
    gloves = _vth_assemble(
        f'vth_{s}_priest_cuffs', 'Ritual Gold-Filigree & Jadeite Hierophant Cuffs', 'gloves', 'chichani',
        _vth_bracers(f'vth_{s}_pr_c', p_gold, f0=0.58, f1=0.95),
    )

    # Legs: Crimson-gold underrobe trousers cleanly under vestment
    legs = _vth_assemble(
        f'vth_{s}_priest_underrobe', 'Liturgical Crimson-and-Gold Under-Shalvar', 'legs', 'chichani',
        trousers(f'vth_{s}_pr_slv', p_vest, ease=0.011, ease_end=0.010, bag=0.004),
        legged=True,
    )

    # Feet: Gilded temple platform calcei
    feet = _vth_assemble(
        f'vth_{s}_priest_calcei', 'Gilded Temple Platform Calcei', 'feet', 'chichani',
        boots(f'vth_{s}_pr_bt', p_gold, p_vest, top=0.38, cuff_paint=p_gold),
    )

    # Back: Twin incense-burner & obsidian Tzun sun-mirror dorsal arch on full-footprint Spine2 pad (`clearance = 0.052`)
    bp, dpad = _dorsal_pad(f'vth_{s}_pr_bk', p_gold, z_offset=0.015, size=(0.22, 0.044, 0.27), clearance=0.052)
    m_ctr = bp + np.array([0.0, 0.044, 0.11])
    mirror_rim = rosette(f'vth_{s}_pr_mrim', m_ctr, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                         0.115, p_gold, n=16, thick=0.016, rigid_joint='Spine2')
    mirror_obs = rosette(f'vth_{s}_pr_mobs', m_ctr + np.array([0.0, 0.009, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                         0.082, P('soot', 0.01, fabric='stone.obsidian.pancake_flaked'), n=14, thick=0.012, rigid_joint='Spine2')
    arms = []
    for sgn, tag in ((-1.0, 'r'), (1.0, 'l')):
        p0 = bp + np.array([sgn * 0.048, 0.024, 0.0])
        p1 = m_ctr + np.array([sgn * 0.115, 0.0, 0.0])
        arms.append(tube(f'vth_{s}_pr_arm_{tag}', [p0, p1], 0.010, p_gold, n=8, rigid_joint='Spine2'))
        arms.append(tassel(f'vth_{s}_pr_censer_{tag}', p1, 0.11, 0.020, p_gold, rigid_joint='Spine2'))
    back = _vth_assemble(
        f'vth_{s}_priest_sun_arch', 'Obsidian Sun-Mirror & Twin Incense-Burner Dorsal Arch', 'back', 'chichani',
        _mark_rigid_dorsal([dpad, mirror_rim, mirror_obs, arms]),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_grey_penitent(s):
    """15. Temple Canton Ash-Smeared Grey Penitent Flagellant (LORE.md §6.12: 'grey-robed penitents in threes')."""
    p_grey = P('vth_penitentgrey', 0.07, [
        B('bottom', 0.0, 0.075, 'vth_blitrit_diamond', 'vth_ashwhite', 'soot'),
        B('top', 0.0, 0.024, 'solid', 'vth_ashwhite'),
    ], fabric='cloth.weave.burlap')
    p_iron = _p_metal('iron', 'soot', 'metal.iron')

    # Head: Ash-smeared sackcloth penitent hood (`low = -0.20`) + ash-veil faceplate w/ dark eye-slits
    cowl = hood(f'vth_{s}_pen_cowl', p_grey, ease=0.024, ease_low=0.036, open_front=0.80, low=-0.20, peak=0.07, high=1.08)
    veil = _sculpted_visage_mask(f'vth_{s}_pen_veil', P('vth_ashwhite', 0.06, fabric='cloth.weave.burlap'),
                                 p_iron, eye_paint=P('soot', 0.02), ease=0.013, mouth=False)
    head = _vth_assemble(
        f'vth_{s}_penitent_hood', 'Ash-Smeared Grey Penitent Hood & Branded Veil', 'head', 'chichani',
        [cowl, veil], covers_hair=True, covers_face=True,
    )

    # Torso: Ash-smeared grey burlap flagellant robe + proud crossed forged-iron penance chains + proud girdle
    robe = torso_tube(f'vth_{s}_pen_robe', core.TOP + 0.010, core.ANKLE + 0.09, 0.024, p_grey,
                      ease_bottom=0.032, hang_from=core.WAIST, flare=0.125, rows=24, n=44)
    slv = _vth_sleeves(f'vth_{s}_pen', 'wrist', 0.017, p_grey, ease_end=0.0085)
    _pre_expand_trunk_for_sleeves(robe, slv)
    col = stand_collar(f'vth_{s}_pen', p_grey, high=0.036)
    chain_x = _vth_proud_crossed_sash(f'vth_{s}_pen_chain', p_iron, [robe] + slv, width=0.046, clearance=0.0096)
    girdle = _vth_proud_belt(f'vth_{s}_pen_girdle', core.WAIST - 0.036, core.WAIST + 0.026, p_iron, [robe, chain_x], clearance=0.0094)
    torso = _vth_assemble(
        f'vth_{s}_penitent_sackcloth', 'Ash-Smeared Grey Penitent Sackcloth & Penance Chains', 'torso', 'chichani',
        [robe, slv, col, chain_x, girdle],
    )

    # Gloves: Ash-wrapped forearms & heavy iron shackle cuffs (`+6.8 mm` proud over tapered sleeves -> `SLEEVE_IN_GLOVE == 0 px`)
    gloves = _vth_assemble(
        f'vth_{s}_penitent_shackles', 'Ash-Wrapped Forearms & Iron Penance Shackles', 'gloves', 'chichani',
        _vth_bracers(f'vth_{s}_pen_sh', p_grey, f0=0.50, f1=0.95, ease=0.019, trim_paint=p_iron),
    )

    # Legs: Ragged ash-grey under-breeches cleanly under robe
    legs = _vth_assemble(
        f'vth_{s}_penitent_breeches', 'Ash-Grey Penitent Sackcloth Under-Breeches', 'legs', 'chichani',
        trousers(f'vth_{s}_pen_tr', p_grey, ease=0.011, ease_end=0.010, bag=0.004),
        legged=True,
    )

    # Feet: Barefoot-grip hemp penance sandals
    feet = _vth_assemble(
        f'vth_{s}_penitent_sandals', 'Rough Hemp-and-Ash Penance Sandals', 'feet', 'chichani',
        sandal(f'vth_{s}_pen_snd', P('bark', 0.07), p_grey, laces=2),
    )

    # Back: Forged-iron penance wheel & three-chain scourge on full-footprint Spine2 board (`clearance = 0.052`)
    bp, dpad = _dorsal_pad(f'vth_{s}_pen_bk', P('bark', 0.07), z_offset=-0.015, size=(0.24, 0.044, 0.30), clearance=0.052)
    w_ctr = bp + np.array([0.0, 0.042, 0.04])
    wheel_pts = [w_ctr + np.array([0.105 * math.cos(th), 0.0, 0.105 * math.sin(th)]) for th in np.linspace(0, 2 * math.pi, 13)]
    wheel = tube(f'vth_{s}_pen_wheel', wheel_pts, 0.012, p_iron, n=8, rigid_joint='Spine2')
    scourge = [
        tassel(f'vth_{s}_pen_scourge_{k}', w_ctr + np.array([xo, 0.0, -0.05]), 0.10, 0.013, p_iron, rigid_joint='Spine2')
        for k, xo in enumerate((-0.022, 0.0, 0.022))
    ]
    back = _vth_assemble(
        f'vth_{s}_penitent_chain_wheel', 'Forged-Iron Penance Wheel & Three-Chain Scourge', 'back', 'chichani',
        _mark_rigid_dorsal([dpad, wheel, scourge]),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_tzintzun_sovereign_new_pieces(s):
    """16. Tzintzun, Undying Son of the Sun — newly built cloth-sim Sovereign Robe + Radiant Dorsal Sun-Halo
    (paired with existing Meshy `voth_{s}_tzintzun_{mask,gloves,pants,boots}`)."""
    p_gold = _p_metal('vth_tzungold', 'soot', 'metal.gold')
    p_reg = P('soot', 0.03, [
        B('bottom', 0.0, 0.095, 'tzintzun_tapestry', 'vth_tzungold', 'vth_blitrit'),
        B('top', 0.0, 0.032, 'solid', 'vth_tzungold'),
    ], [
        PN(0.0, 1.0, 'vth_ott_kemha', 'vth_tzungold', 'vth_blitrit', 0.22),
    ], fabric='cloth.silk')
    p_em = P('vth_indoverd', 0.03, [B('bottom', 0.0, 0.045, 'tzintzun_emerald_stole', 'vth_tzungold', 'vth_indoverd')], fabric='cloth.silk')

    # Cloth-simulated Sovereign Regalia (`ease=0.024`, half-sleeves clearing `voth_{s}_tzintzun_gloves` on both M & F)
    robe = torso_tube(f'vth_{s}_tzin_robe_b', core.TOP + 0.010, core.KNEE + 0.04, 0.024, p_reg,
                      ease_bottom=0.032, hang_from=core.WAIST, flare=0.130, rows=24, n=44)
    slv = _vth_sleeves(f'vth_{s}_tzin', 0.65, 0.017, p_reg, ease_end=0.012, rows=8)
    _pre_expand_trunk_for_sleeves(robe, slv)
    col = stand_collar(f'vth_{s}_tzin', p_gold, high=0.036)
    yoke = _vth_proud_collar_gorget(f'vth_{s}_tzin_yoke', 0.120, p_gold, [robe] + slv, drop=0.098)
    paul_l = pauldron(f'vth_{s}_tzin_pL', L, p_gold, reach=0.36, ease=0.026)
    paul_r = pauldron(f'vth_{s}_tzin_pR', R, p_gold, reach=0.36, ease=0.026)
    sash = _vth_proud_sash_with_tail(f'vth_{s}_tzin_sash', p_em, p_gold, [robe], tail=0.24)
    pect = _krug_mirror_disc(f'vth_{s}_tzin', [robe, yoke], core.CHEST + 0.01, 0.068, p_gold, p_em)
    torso = _vth_assemble(
        f'vth_{s}_tzintzun_sovereign_robe', "Tzintzun's Cloth-Simulated Solar Sovereign Regalia", 'torso', 'chichani',
        [robe, slv, col, yoke, paul_l, paul_r, sash, pect],
    )

    # Radiant Golden Tzun Sun-Burst Halo on full-footprint Spine2 mount (`clearance = 0.054`)
    bp, dpad = _dorsal_pad(f'vth_{s}_tzin_bk', p_gold, z_offset=0.035, size=(0.24, 0.046, 0.32), clearance=0.054)
    c_sun = np.array([0.0, bp[1] + 0.088, J('Neck')[2] + 0.115])
    r_out = 0.225
    r_in = 0.145
    pylons = [
        tube(f'vth_{s}_tzin_pyl_{tag}', [bp + np.array([sgn * 0.052, 0.024, 0.02]), c_sun + np.array([sgn * r_in * 0.55, 0.0, -r_in * 0.82])],
             0.014, p_gold, n=8, rigid_joint='Spine2')
        for sgn, tag in ((-1.0, 'r'), (1.0, 'l'))
    ]
    pylons.append(tube(
        f'vth_{s}_tzin_pyl_c', [bp + np.array([0.0, 0.032, 0.01]), c_sun + np.array([0.0, -0.002, -r_in + 0.006])],
        0.038, p_gold, n=10, rigid_joint='Spine2',
    ))
    out_pts = [c_sun + np.array([r_out * math.sin(th), 0.0, r_out * math.cos(th)]) for th in np.linspace(0, 2 * math.pi, 17)]
    in_pts = [c_sun + np.array([r_in * math.sin(th), -0.003, r_in * math.cos(th)]) for th in np.linspace(0, 2 * math.pi, 17)]
    ring_o = tube(f'vth_{s}_tzin_ring_o', out_pts, 0.012, p_gold, n=8, rigid_joint='Spine2')
    ring_i = tube(f'vth_{s}_tzin_ring_i', in_pts, 0.009, p_em, n=8, rigid_joint='Spine2')
    rays = []
    for k in range(12):
        th = (k / 12.0) * 2.0 * math.pi
        dr = np.array([math.sin(th), 0.0, math.cos(th)])
        rays.append(horn(f'vth_{s}_tzin_ray_{k}', [c_sun + dr * (r_in - 0.005), c_sun + dr * (r_out + 0.075)],
                         0.013, 0.0025, p_gold, n=6, rows=6, rigid_joint='Spine2'))
    back = _vth_assemble(
        f'vth_{s}_tzintzun_sun_halo', "Tzintzun's Radiant Golden Sun-Burst Dorsal Halo", 'back', 'chichani',
        _mark_rigid_dorsal([dpad, pylons, ring_o, ring_i, rays]),
    )
    return [torso, back]


# ===========================================================================================================
# PART B: `voth_arcologies` — PILLAR III & IV: TWIN ARCOLOGIES (`Drum` & `Torus`) + CROWN AUXILIARIES
# ===========================================================================================================
def _build_drum_fin_rigger(s):
    """17. Drum (Vinvolk) Sky-Gate Hoistman & Concrete-Fin Rigger (barely Voth-influenced + tiny white-diamond tally)."""
    p_canv = P('arc_canvas', 0.06, [B('bottom', 0.0, 0.03, 'solid', 'leather')], fabric='cloth.canvas.duck.army')
    p_lth = leathery(P('saddle', 0.05, [B('top', 0.0, 0.02, 'solid', 'iron')], fabric='leather.foundry.pigskin'))
    p_iron = _p_metal('iron', 'soot', 'metal.steel.brushed')

    # Head: Reclaimed Ancient polymer bump-cap + short visor peak (full occipital wrap down to -0.08)
    cap = _vth_occipital_dome(
        f'arc_{s}_rig_cap', P('arc_alloy', 0.04, fabric='armor.ancient.hex_weave'),
        f_brow=0.62, f_low=-0.08, high=1.16, ease=0.020,
    )
    peak = brim(f'arc_{s}_rig_brim', 0.62, 0.038, p_lth, ease=0.0205, droop=0.010)
    head = _vth_assemble(
        f'arc_{s}_rigger_bumpcap', 'Reclaimed Ancient Polymer Bump-Cap', 'head', 'voth_arcologies',
        [cap, peak], covers_hair=True,
    )

    # Torso: Grey canvas utility jerkin + heavy leather hoist-pulley harness + TINY mandatory ash-white diamond tax-tally
    jerk = torso_tube(f'arc_{s}_rig_jerk', core.TOP + 0.010, core.WAIST - 0.056, 0.023, p_canv, rows=16, n=44)
    slv = _vth_sleeves(f'arc_{s}_rig', 'elbow', 0.017, p_canv, rows=8)
    _pre_expand_trunk_for_sleeves(jerk, slv)
    collar = stand_collar(f'arc_{s}_rig_col', p_lth, high=0.036)
    harn = _vth_proud_crossed_sash(f'arc_{s}_rig_harn', p_lth, [jerk] + slv, width=0.054)
    belt = _vth_proud_pouch_belt(
        f'arc_{s}_rig_pb', p_lth, p_canv, [jerk, harn],
        z_bot=core.WAIST - 0.044, z_top=core.WAIST + 0.026,
    )
    p_tag, d_tag = _snap_on_part([jerk, harn], chest_front(core.CHEST + 0.05, 0.022, x=0.055), out_push=0.004)
    tally = rosette(
        f'arc_{s}_rig_tax_tag', p_tag, d_tag, np.array([1.0, 0.0, 0.0]), 0.018,
        P('vth_ashwhite', 0.03, [B('bottom', 0.0, 0.03, 'solid', 'vth_blitrit')]), n=4, thick=0.008,
    )
    tally.role = 'trinket'
    tally.no_conform = True
    torso = _vth_assemble(
        f'arc_{s}_rigger_jerkin', 'Vinvolk Canvas Jerkin, Hoist Harness & Tax-Tally Tag', 'torso', 'voth_arcologies',
        [jerk, slv, collar, harn, belt, tally],
    )

    # Gloves: Heavy riveted cable-hauling mitts
    gloves = _vth_assemble(
        f'arc_{s}_rigger_mitts', 'Riveted Leather Cable-Hauling Gauntlets', 'gloves', 'voth_arcologies',
        _vth_sealed_full_gloves(f'arc_{s}_rig_gv', p_lth, p_lth, knuckle_paint=p_iron),
    )

    # Legs: Patched polymer-canvas work trousers
    legs = _vth_assemble(
        f'arc_{s}_rigger_trousers', 'Patched Polymer-Canvas Fin-Rigger Trousers', 'legs', 'voth_arcologies',
        trousers(f'arc_{s}_rig_tr', P('repgreyd', 0.06, [B('bottom', 0.0, 0.05, 'solid', 'saddle')], fabric='cloth.canvas.duck.army'),
                 ease=0.014, ease_end=0.011, bag=0.012),
        legged=True,
    )

    # Feet: Steel-toe salvaged deck boots
    feet = _vth_assemble(
        f'arc_{s}_rigger_boots', 'Steel-Toe Salvaged Sky-Gate Deck Boots', 'feet', 'voth_arcologies',
        boots(f'arc_{s}_rig_bt', p_iron, p_lth, top=0.42, cuff_paint=p_iron),
    )

    # Back: Coiled steel hoist-cable & iron pry-bar rig on full-footprint Spine2 pad
    bp, dpad = _dorsal_pad(f'arc_{s}_rig_bk', p_lth, size=(0.25, 0.044, 0.30), clearance=0.052)
    coil_c = bp + np.array([0.0, 0.046, 0.0])
    coil_pts = [coil_c + np.array([0.102 * math.cos(th), 0.005 * math.sin(2 * th), 0.102 * math.sin(th)]) for th in np.linspace(0, 2 * math.pi, 15)]
    coil = tube(f'arc_{s}_rig_coil', coil_pts, 0.018, p_iron, n=8, rigid_joint='Spine2')
    pry = tube(f'arc_{s}_rig_pry', [bp + np.array([-0.065, 0.052, -0.11]), bp + np.array([0.065, 0.052, 0.12])], 0.012, p_iron, n=6, rigid_joint='Spine2')
    back = _vth_assemble(
        f'arc_{s}_rigger_cable_rig', 'Coiled Steel Hoist-Cable & Iron Pry-Bar Rig', 'back', 'voth_arcologies',
        _mark_rigid_dorsal([dpad, coil, pry]),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_torus_ring_terracer(s):
    """18. Torus (Rinkvolk) Forest-Ring Orchardist & Granary Miller (narrow purple tithe-cord only)."""
    p_straw = P('oat', 0.06, [B('bottom', 0.0, 0.025, 'solid', 'bark')], fabric='straw.plaited')
    p_hemp = P('linen', 0.06, [B('bottom', 0.0, 0.035, 'solid', 'moss')], fabric=COTTON)
    p_apron = P('khaki', 0.06, [B('bottom', 0.0, 0.04, 'solid', 'saddle')], fabric='cloth.canvas.duck.army')
    p_tithe = P('vth_blitrit', 0.04, [B('bottom', 0.0, 0.02, 'vth_blitrit_diamond', 'vth_ashwhite', 'vth_blitrit')], fabric=COTTON)

    # Head: Broad woven straw/canvas Forest-Ring terrace sun-hat over occipital skullcap liner
    liner = _vth_occipital_dome(f'arc_{s}_ter_liner', p_straw, f_brow=0.62, f_low=-0.08, high=1.13, ease=0.0185)
    hat = conical_hat(f'arc_{s}_ter_hat', p_straw, f_base=0.63, f_top=1.15, r_base=0.30, r_top=0.03, rows=10, n=36)
    head = _vth_assemble(
        f'arc_{s}_terracer_sunhat', 'Woven Forest-Ring Terrace Sun-Hat', 'head', 'voth_arcologies',
        [liner, hat], covers_hair=True,
    )

    # Torso: Unbleached linen tunic + orchard harvest apron-flap + mandatory purple granary tithe-cord
    tunic = torso_tube(f'arc_{s}_ter_tun', core.TOP + 0.010, core.WAIST - 0.056, 0.023, p_hemp, rows=16, n=44)
    slv = _vth_sleeves(f'arc_{s}_ter', 'elbow', 0.017, p_hemp, rows=8)
    _pre_expand_trunk_for_sleeves(tunic, slv)
    collar = stand_collar(f'arc_{s}_ter_col', p_apron, high=0.036)
    cord = _vth_proud_sash_with_tail(
        f'arc_{s}_ter_tithe_cord', p_tithe, p_apron, [tunic],
        z_bot=core.WAIST - 0.044, z_top=core.WAIST + 0.026, tail=0.17,
    )
    torso = _vth_assemble(
        f'arc_{s}_terracer_tunic', 'Rinkvolk Linen Tunic, Orchard Apron & Purple Tithe-Cord', 'torso', 'voth_arcologies',
        [tunic, slv, collar, cord],
    )

    # Gloves: Canvas forearm wraps
    gloves = _vth_assemble(
        f'arc_{s}_terracer_wraps', 'Canvas Orchardist Forearm Wraps', 'gloves', 'voth_arcologies',
        _vth_bracers(f'arc_{s}_ter_w', p_apron, f0=0.54, f1=0.94),
    )

    # Legs: Rolled-cuff terrace work breeches (`ankle_f=0.74`)
    legs = _vth_assemble(
        f'arc_{s}_terracer_breeches', 'Rolled-Cuff Hemp Terrace Work Breeches', 'legs', 'voth_arcologies',
        trousers(f'arc_{s}_ter_tr', P('drab', 0.06, fabric=COTTON), ankle_f=0.74, ease=0.015, ease_end=0.012, bag=0.014),
        legged=True,
    )

    # Feet: Stout leather granary clogs (`ease_top=0.016` for snug ankle fit below rolled cuff)
    feet = _vth_assemble(
        f'arc_{s}_terracer_clogs', 'Stout Leather & Wood-Sole Granary Clogs', 'feet', 'voth_arcologies',
        boots(f'arc_{s}_ter_clg', P('bark', 0.08), P('leather', 0.06), top=0.28, ease_top=0.016),
    )

    # Back: Woven terraced fruit/grain ring-basket on Spine2 pad
    bp, dpad = _dorsal_pad(f'arc_{s}_ter_bk', p_straw, size=(0.20, 0.042, 0.24), clearance=0.052)
    bsk = blob(f'arc_{s}_ter_bsk', bp + np.array([0.0, 0.068, 0.0]), (0.185, 0.110, 0.215),
               p_straw, n=12, rows=6, out=np.array([0.0, 1.0, 0.0]), rigid_joint='Spine2')
    fruit = blob(f'arc_{s}_ter_harvest', bp + np.array([0.0, 0.068, 0.105]), (0.145, 0.092, 0.068),
                 P('sunorange', 0.05, [B('bottom', 0.0, 0.02, 'solid', 'weld')]), n=10, rows=4, rigid_joint='Spine2')
    back = _vth_assemble(
        f'arc_{s}_terracer_basket', 'Forest-Ring Woven Orchard & Grain Harvest Basket', 'back', 'voth_arcologies',
        _mark_rigid_dorsal([dpad, bsk, fruit]),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_arcology_client_chief(s):
    """19. Drïm / Tors Court-Hall Client Chief (Ancient ceramic/alloy coat + reluctant Vothic purple sash)."""
    p_anc = P('ancient', 0.03, [
        B('bottom', 0.0, 0.065, 'ancient_hex', 'arc_alloy', 'charcoal'),
        B('top', 0.0, 0.025, 'solid', 'arc_alloy'),
    ], [
        PN(0.0, 1.0, 'ancient_hex', 'arc_alloy', 'ancient', 0.20),
    ], fabric='armor.ancient.hex_weave')
    p_alloy = _p_metal('arc_alloy', 'charcoal', 'metal.steel.brushed')
    p_fur = P('fur', 0.06, fabric='fur.wolf')
    p_sash = _p_blitrit('vth_blitrit', 'vth_ashwhite', 'cloth.silk')

    # Head: Salvaged Ancient brushed-alloy circlet (`ease=0.004`, `covers_hair=False`, passes Gate 2D!)
    head = _vth_assemble(
        f'arc_{s}_chief_circlet', 'Salvaged Ancient Brushed-Alloy Chieftain Circlet', 'head', 'voth_arcologies',
        [crown_band(f'arc_{s}_chief_circ', p_alloy, f0=0.58, f1=0.71, ease=0.004, flare=0.003, rows=5, n=36)],
        covers_hair=False,
    )

    # Torso: Reclaimed Ancient white-ceramic & wolf-fur chieftain coat + reluctant Vothic purple diplomatic sash
    coat = torso_tube(
        f'arc_{s}_chief_coat_b', core.KNEE + 0.06, core.TOP + 0.008, 0.023, p_anc,
        hang_from=core.WAIST - 0.02, flare=0.085, rows=22, n=44,
    )
    slv = _vth_sleeves(f'arc_{s}_chief', 'wrist', 0.017, P('charcoal', 0.05, fabric=WOOL), ease_end=0.0085)
    _pre_expand_trunk_for_sleeves(coat, slv)
    collar = stand_collar(f'arc_{s}_chief_col', p_alloy, high=0.034)
    yoke = _vth_proud_collar_gorget(f'arc_{s}_chief_yoke', 0.110, p_fur, [coat] + slv, drop=0.078)
    paul_l = pauldron(f'arc_{s}_chief_fL', L, p_fur, reach=0.35, ease=0.025)
    paul_r = pauldron(f'arc_{s}_chief_fR', R, p_fur, reach=0.35, ease=0.025)
    dip_sash = _vth_proud_crossed_sash(f'arc_{s}_chief_vothsash', p_sash, [coat, yoke] + slv, width=0.060)
    belt = _vth_proud_belt(
        f'arc_{s}_chief_belt', core.WAIST - 0.042, core.WAIST + 0.032,
        p_alloy, [coat, dip_sash], clearance=0.0102,
    )
    torso = _vth_assemble(
        f'arc_{s}_chief_coat', 'Reclaimed Ancient Ceramic-Fur Coat & Reluctant Vothic Sash', 'torso', 'voth_arcologies',
        [coat, slv, collar, yoke, paul_l, paul_r, dip_sash, belt],
    )

    # Gloves: Riveted alloy & leather bracers
    gloves = _vth_assemble(
        f'arc_{s}_chief_bracers', 'Riveted Ancient Alloy & Leather Bracers', 'gloves', 'voth_arcologies',
        _vth_sealed_full_gloves(f'arc_{s}_chief_gv', p_alloy, P('charcoal', 0.05), knuckle_paint=p_alloy),
    )

    # Legs: Tailored dark salvage breeches (`ease=0.011, bag=0.004` under coat)
    legs = _vth_assemble(
        f'arc_{s}_chief_breeches', 'Tailored Dark Arcology Salvage Breeches', 'legs', 'voth_arcologies',
        trousers(f'arc_{s}_chief_tr', P('charcoal', 0.05, fabric=WOOL), ease=0.011, ease_end=0.010, bag=0.004),
        legged=True,
    )

    # Feet: Strapped arcology chieftain boots
    feet = _vth_assemble(
        f'arc_{s}_chief_boots', 'Strapped Arcology Chieftain Boots', 'feet', 'voth_arcologies',
        boots(f'arc_{s}_chief_bt', P('soot', 0.08), P('charcoal', 0.05, fabric='leather.polished'), top=0.52, wraps=2, wrap_paint=p_alloy),
    )

    # Back: Salvaged Ancient alloy louver-crest mantle (zero-bleed outward sweep outside coat)
    back = _vth_assemble(
        f'arc_{s}_chief_louver_mantle', 'Ancient Brushed-Alloy Louver Mantle', 'back', 'voth_arcologies',
        [_vth_proud_rear_cape(
            f'arc_{s}_chief_cape', core.KNEE + 0.04,
            P('charcoal', 0.04, [B('bottom', 0.0, 0.07, 'ancient_hex', 'arc_alloy', 'vth_blitrit')], fabric=WOOL),
            [coat, collar, yoke, dip_sash, belt],
        )],
    )
    return [head, torso, gloves, legs, feet, back]


def _build_scrap_vothic_militia(s):
    """20. Drum / Torus Tyre-Rampart 'Scrap-Ordinator' Watch (Mad Max / Fallout Salvage × Crude Vothic Paint)."""
    p_rust = P('arc_rustplate', 0.06, [
        B('bottom', 0.0, 0.04, 'solid', 'iron'),
    ], [
        PN(0.0, 1.0, 'arc_scrap_diamond', 'vth_ashwhite', 'arc_rustplate', 0.24),
    ], fabric='armor.salvage.tread_plate')
    p_tyre = P('arc_tyre', 0.06, [
        B('bottom', 0.0, 0.045, 'solid', 'vth_oldplum'),
    ], [
        PN(0.0, 1.0, 'arc_tyre_ichca', 'iron', 'arc_tyre', 0.16),
    ], fabric='rubber.tyre')
    p_rag = P('vth_oldplum', 0.07, [B('bottom', 0.0, 0.05, 'arc_scrap_diamond', 'vth_ashwhite', 'vth_blitrit')], fabric='cloth.weave.burlap')
    p_iron = _p_metal('iron', 'arc_rustplate', 'metal.iron')

    # Head: Welded rusted-steel "Scrap-Ordinator" faceplate helm w/ punched eye-slits & rebar/lawnmower-blade crest
    bowl = _vth_occipital_dome(f'arc_{s}_scord_bowl', p_iron, f_brow=0.62, f_low=-0.08, high=1.13, ease=0.0185)
    fmask = _sculpted_visage_mask(f'arc_{s}_scord_mask', p_rust, p_iron, eye_paint=P('soot', 0.02), ease=0.016)
    blade_crest = crest(f'arc_{s}_scord_crest', 0.082, p_rust, rows=6, cols=13, sweep=0.04,
                        base_ease=0.0185, thick=0.010, host_part=bowl)
    head = _vth_assemble(
        f'arc_{s}_scrap_ordinator_helm', 'Welded Rusted-Steel "Scrap-Ordinator" Faceplate Helm', 'head', 'voth_arcologies',
        [bowl, fmask, blade_crest], covers_hair=True, covers_face=True,
    )

    # Torso: Sculpted laminar rusted road-plate cuirass + gorget + asymmetric articulated scrap pauldrons + splash-painted krug
    p_rust_metal = P('arc_rustplate', 0.05, [
        B('bottom', 0.0, 0.03, 'solid', 'iron'),
    ], [
        PN(0.0, 1.0, 'arc_scrap_diamond', 'vth_ashwhite', 'arc_rustplate', 0.24),
    ], fabric='metal.iron')
    cuir_parts = cuirass_plate(f'arc_{s}_scord_vest', p_rust_metal, trim_paint=p_iron,
                               style='laminar', faulds=2, ease=0.023)
    slv = _vth_sleeves(f'arc_{s}_scord', 'elbow', 0.017, p_rag, rows=8)
    _pre_expand_trunk_for_sleeves(cuir_parts[0], slv)
    _conform_faulds_proud(cuir_parts)
    collar = stand_collar(f'arc_{s}_scord_col', p_iron, high=0.036)
    gorg = _vth_proud_collar_gorget(
        f'arc_{s}_scord_gorg', 0.110, p_iron, [cuir_parts[0]] + slv,
        drop=0.085, v_point=0.022,
    )
    paul_l = articulated_pauldron(f'arc_{s}_scord_pL', L, p_iron, trim_paint=p_rust_metal, lames=3, haute_piece=True, ease=0.025)
    paul_r = articulated_pauldron(f'arc_{s}_scord_pR', R, p_rust_metal, trim_paint=p_iron, lames=2, haute_piece=False, ease=0.025)
    belt = _vth_proud_pouch_belt(
        f'arc_{s}_scord_pb', p_tyre, p_rag, cuir_parts,
        z_bot=core.WAIST - 0.038, z_top=core.WAIST + 0.028,
    )
    krug = _krug_mirror_disc(f'arc_{s}_scord', [cuir_parts[0], gorg], core.CHEST + 0.01, 0.068, p_rust_metal)
    torso = _vth_assemble(
        f'arc_{s}_scrap_ichca_vest', 'Sculpted Road-Plate Laminar Cuirass & Splash-Painted Scrap-Krug', 'torso', 'voth_arcologies',
        [cuir_parts, slv, collar, gorg, paul_l, paul_r, belt, krug],
    )

    # Gloves: Sculpted scrap-iron & rebar wasteland vambraces + couters
    gloves = _vth_assemble(
        f'arc_{s}_scrap_bracers', 'Sculpted Scrap-Iron & Rebar Wasteland Vambraces', 'gloves', 'voth_arcologies',
        _expand_vambraces(sculpted_vambraces(f'arc_{s}_sc_vmb', p_rust_metal, trim_paint=p_iron, couter=True, ease=0.020)),
    )

    # Legs: Patched Fallout-style road-leathers w/ tin-patchwork knee trim
    legs = _vth_assemble(
        f'arc_{s}_scrap_leathers', 'Patched Road-Leathers & Tin Knee-Cops', 'legs', 'voth_arcologies',
        trousers(f'arc_{s}_sc_tr', P('leather', 0.06, [B('bottom', 0.0, 0.06, 'tin_patchwork', 'iron', 'arc_rustplate')], fabric='leather.foundry.pigskin'),
                 ease=0.012, ease_end=0.010, bag=0.004),
        legged=True,
    )

    # Feet: Sculpted scrap-iron greaves & poleyns over combat boots
    feet = _vth_assemble(
        f'arc_{s}_scrap_boots', 'Sculpted Road-Plate Greaves & Tyre-Sole Combat Boots', 'feet', 'voth_arcologies',
        [boots(f'arc_{s}_sc_bt', p_tyre, P('saddle', 0.06), top=0.26, ease_top=0.022),
         sculpted_greaves(f'arc_{s}_sc_grv', p_rust_metal, trim_paint=p_iron, poleyn=True, ease=0.025)],
    )

    # Back: Octagonal scrap-metal & tyre-rim shield (scrap-chimalli) painted w/ dripping ash-white Vothic diamond
    bp, dpad = _dorsal_pad(f'arc_{s}_sc_bk', p_tyre, size=(0.22, 0.042, 0.24), clearance=0.052)
    sh_c = bp + np.array([0.0, 0.044, 0.02])
    oct_sh = rosette(f'arc_{s}_scrap_chim', sh_c, np.array([0.0, 1.0, 0.0]), np.array([1.0, 0.0, 0.0]),
                     0.205, p_rust, n=8, thick=0.016, rigid_joint='Spine2')
    rim_pts = [sh_c + np.array([0.205 * math.cos(th), 0.004, 0.205 * math.sin(th)]) for th in np.linspace(0, 2 * math.pi, 9)]
    tyre_rim = tube(f'arc_{s}_scrap_rim', rim_pts, 0.015, p_tyre, n=8, rigid_joint='Spine2')
    back = _vth_assemble(
        f'arc_{s}_scrap_chimalli', 'Octagonal Road-Plate & Tyre-Rim "Scrap-Chimalli" Shield', 'back', 'voth_arcologies',
        _mark_rigid_dorsal([dpad, oct_sh, tyre_rim]),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_scrap_vothic_enforcer(s):
    """21. Drïm Chief's Sky-Gate Heavy Shock-Guard ('Scrap-Börk' pot-helm & Ancient louver pauldron)."""
    p_pot = P('iron', 0.06, [
        B('bottom', 0.0, 0.04, 'solid', 'arc_rustplate'),
    ], [
        PN(0.0, 1.0, 'arc_scrap_diamond', 'vth_ashwhite', 'iron', 0.22),
    ], fabric='armor.salvage.tread_plate')
    p_rag = P('vth_blitrit', 0.07, [B('bottom', 0.0, 0.05, 'arc_scrap_diamond', 'vth_ashwhite', 'vth_oldplum')], fabric='cloth.weave.burlap')
    p_alloy = _p_metal('arc_alloy', 'arc_rustplate', 'metal.steel.brushed')
    p_tyre = P('arc_tyre', 0.06, [], [PN(0.0, 1.0, 'arc_tyre_ichca', 'iron', 'arc_tyre', 0.16)], fabric='rubber.tyre')

    # Head: Cut freon-tank "Scrap-Börk" pot-helm over occipital iron liner + ragged purple sleeve-tail + wire visor
    liner = _vth_occipital_dome(f'arc_{s}_enf_liner', p_pot, f_brow=0.62, f_low=-0.08, high=1.06, ease=0.0175)
    pot = tower_hat(f'arc_{s}_enf_pot', 0.19, lambda u: 1.0 - 0.06 * u, p_pot, f=0.62, ease=0.0195, rows=10, n=32)
    visor = _sculpted_visage_mask(f'arc_{s}_enf_visor', P('arc_rustplate', 0.06, fabric='metal.iron'), p_alloy,
                                  eye_paint=P('soot', 0.02), ease=0.016, mouth=False)
    a, b, up, bk, left = head_frame()
    p_bk_top, _ = _snap_on_part(pot, a + (b - a) * 1.05 + bk * 0.10, out_push=0.002)
    p_bk_bot = a + (b - a) * 0.14 + bk * 0.128
    rag_tail = tube(f'arc_{s}_enf_ragtail', [p_bk_top, 0.5 * (p_bk_top + p_bk_bot) + bk * 0.015, p_bk_bot], 0.035, p_rag, n=8, rigid_joint='Head')
    head = _vth_assemble(
        f'arc_{s}_scrap_bork_helm', 'Cut Freon-Tank "Scrap-Börk" Pot-Helm & Wire Visor', 'head', 'voth_arcologies',
        [liner, pot, visor, rag_tail], covers_hair=True, covers_face=True,
    )

    # Torso: Sculpted angular alloy/steel shock-cuirass + gorget + articulated arcology-louver pauldrons + purple rag sash
    p_pot_metal = P('iron', 0.04, [
        B('bottom', 0.0, 0.03, 'solid', 'arc_rustplate'),
    ], [
        PN(0.0, 1.0, 'arc_scrap_diamond', 'vth_ashwhite', 'iron', 0.22),
    ], fabric='metal.steel')
    cuir_parts = cuirass_plate(f'arc_{s}_enf_body', p_pot_metal, trim_paint=p_alloy,
                               style='cyber_plate', faulds=3, ease=0.021)
    slv = _vth_sleeves(f'arc_{s}_enf', 'elbow', 0.017, p_tyre, rows=8)
    _pre_expand_trunk_for_sleeves(cuir_parts[0], slv)
    _conform_faulds_proud(cuir_parts)
    collar = stand_collar(f'arc_{s}_enf_col', p_alloy, high=0.036)
    gorg = _vth_proud_collar_gorget(
        f'arc_{s}_enf_gorg', 0.112, p_alloy, [cuir_parts[0]] + slv,
        drop=0.086, v_point=0.024,
    )
    pauls = articulated_pauldrons(f'arc_{s}_enf_pld', p_alloy, trim_paint=p_pot_metal,
                                  lames=3, haute_piece=True, ease=0.026)
    sash = _vth_proud_belt(
        f'arc_{s}_enf_sash', core.WAIST - 0.040, core.WAIST + 0.028,
        p_rag, cuir_parts, clearance=0.0094,
    )
    torso = _vth_assemble(
        f'arc_{s}_scrap_enforcer_harness', 'Arcology-Louver Articulated Pauldrons & Bolted Steel Shock-Cuirass', 'torso', 'voth_arcologies',
        [cuir_parts, slv, collar, gorg, pauls, sash],
    )

    # Gloves: Sculpted scrap-steel vambraces + couters + pigskin gauntlets
    gloves = _vth_assemble(
        f'arc_{s}_scrap_gauntlets', 'Bolted Steel Shock-Vambraces & Pigskin Gauntlets', 'gloves', 'voth_arcologies',
        [_expand_vambraces(sculpted_vambraces(f'arc_{s}_enf_vmb', p_pot_metal, trim_paint=p_alloy, couter=True, ease=0.021)),
         _vth_sealed_full_gloves(f'arc_{s}_enf_gv', p_alloy, P('saddle', 0.06, fabric='leather.foundry.pigskin'), f0=0.86, knuckle_paint=p_alloy)],
    )

    # Legs: Tyre-tread breeches + 4-lame hinged bolted-steel thigh tassets
    legs = _vth_assemble(
        f'arc_{s}_scrap_tasset_breeches', 'Chain-Lashed Tyre Breeches & Bolted Steel Tassets', 'legs', 'voth_arcologies',
        [trousers(f'arc_{s}_enf_tr', p_tyre, ease=0.012, ease_end=0.010, bag=0.004),
         hinged_tassets(f'arc_{s}_enf_tas', p_pot_metal, trim_paint=p_alloy, lames=4, ease=0.026)],
        legged=True,
    )

    # Feet: Sculpted bolted steel shin greaves & poleyns over wasteland boots
    feet = _vth_assemble(
        f'arc_{s}_scrap_shin_boots', 'Heavy Bolted Steel-Greave Wasteland Boots', 'feet', 'voth_arcologies',
        [boots(f'arc_{s}_enf_bt', p_tyre, p_pot_metal, top=0.26, ease_top=0.022),
         sculpted_greaves(f'arc_{s}_enf_grv', p_pot_metal, trim_paint=p_alloy, poleyn=True, ease=0.025)],
    )

    # Back: Salvaged hydraulic ram & ragged Vothic diamond scrap-banner rack
    bp, dpad = _dorsal_pad(f'arc_{s}_enf_bk', p_pot, z_offset=0.015, size=(0.22, 0.044, 0.28), clearance=0.052)
    ram = tube(f'arc_{s}_enf_ram', [bp + np.array([-0.038, 0.048, -0.11]), bp + np.array([-0.038, 0.048, 0.15])], 0.030, p_alloy, n=10, rigid_joint='Spine2')
    pole = tube(f'arc_{s}_enf_pole', [bp + np.array([0.036, 0.042, -0.08]), bp + np.array([0.036, 0.046, 0.27])], 0.012, p_pot, n=6, rigid_joint='Spine2')
    pennon = blob(f'arc_{s}_enf_flag', bp + np.array([0.036, 0.082, 0.16]), (0.032, 0.115, 0.185), p_rag, n=8, rows=5, rigid_joint='Spine2')
    back = _vth_assemble(
        f'arc_{s}_scrap_banner_rig', 'Salvaged Hydraulic Ram & Ragged Scrap-Vothic Banner', 'back', 'voth_arcologies',
        _mark_rigid_dorsal([dpad, ram, pole, pennon]),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_aux_islander_marine(s):
    """22. Islander Auxiliary (Hetānini / Almua Bireme Marine & Port Guard)."""
    p_rattan = P('totorareed', 0.06, [B('bottom', 0.0, 0.03, 'solid', 'bark')], fabric='straw.reed.plaited')
    p_tapa = P('arc_tapa', 0.05, [
        B('bottom', 0.0, 0.080, 'arc_tapa_diamond', 'vth_ashwhite', 'vth_blitrit'),
        B('top', 0.0, 0.025, 'solid', 'vth_blitrit'),
    ], [
        PN(0.0, 1.0, 'islander_hukoa_tapa', 'soot', 'arc_tapa', 0.22),
    ], fabric='cloth.bark.tapa')
    p_ikat = P('arc_tapa', 0.05, [
        B('bottom', 0.0, 0.085, 'arc_tapa_diamond', 'vth_tzungold', 'vth_blitrit'),
    ], [
        PN(0.0, 1.0, 'islander_kautoa_ikat', 'vth_blitrit', 'arc_tapa', 0.22),
    ], fabric='cloth.bark.tapa')
    p_brass = _p_metal('brass', 'vth_blitrit', 'metal.bronze')
    p_purp = _p_blitrit('vth_blitrit', 'vth_ashwhite', 'cloth.cotton.coarse')

    # Head: Horned-ridge woven rattan & boar-tusk war-casque w/ Blïtrit-purple Vothic headband
    bowl = _vth_occipital_dome(f'arc_{s}_isl_bowl', p_rattan, f_brow=0.62, f_low=-0.08, high=1.13, ease=0.0185)
    hband = crown_band(f'arc_{s}_isl_band', p_purp, f0=0.58, f1=0.69, ease=0.020, flare=0.003, rows=4, n=36)
    ridge = crest(f'arc_{s}_isl_ridge', 0.058, p_rattan, rows=5, cols=13, base_ease=0.0185, thick=0.012, host_part=bowl)
    a, b, up, bk, left = head_frame()
    tusks = []
    for sgn, tag in ((-1.0, 'r'), (1.0, 'l')):
        p_t0, _ = _snap_on_part(hband, a + (b - a) * 0.63 + left * (sgn * 0.085) - bk * 0.04, out_push=0.002)
        tusks.append(horn(f'arc_{s}_isl_tusk_{tag}', [
            p_t0,
            p_t0 + left * (sgn * 0.036) - bk * 0.032 + up * 0.022,
            p_t0 + left * (sgn * 0.018) - bk * 0.052 + up * 0.058,
        ], 0.010, 0.0025, P('ivory', 0.03), n=8, rows=7, rigid_joint='Head'))
    head = _vth_assemble(
        f'arc_{s}_islander_casque', 'Hetānini Woven Rattan & Boar-Tusk Casque w/ Vothic Band', 'head', 'voth_arcologies',
        [bowl, hband, ridge, tusks], covers_hair=True,
    )

    # Torso: Sikau tapa & coconut-coir corslet + stamped brass Vothic diamond gorget & purple waist-sash (12.1cm overlap!)
    cors = torso_tube(f'arc_{s}_isl_cors', core.TOP + 0.010, core.WAIST - 0.095, 0.025, p_tapa, ease_bottom=0.018, rows=16, n=44)
    slv = _vth_sleeves(f'arc_{s}_isl', 'cap', 0.018, p_tapa, rows=6)
    _pre_expand_trunk_for_sleeves(cors, slv)
    collar = stand_collar(f'arc_{s}_isl_col', p_purp, high=0.036)
    gorget = _vth_proud_collar_gorget(f'arc_{s}_isl_gorget', 0.102, p_brass, [cors] + slv, drop=0.084)
    sash = _vth_proud_belt(
        f'arc_{s}_isl_sash', core.WAIST - 0.052, core.WAIST + 0.032,
        p_purp, [cors], clearance=0.0096,
    )
    krug_d = _krug_mirror_disc(f'arc_{s}_isl_diam', [cors, gorget], core.CHEST + 0.01, 0.055, p_purp, p_brass)
    torso = _vth_assemble(
        f'arc_{s}_islander_corslet', 'Sikau Tapa & Coir Corslet w/ Brass Vothic Diamond Gorget', 'torso', 'voth_arcologies',
        [cors, slv, collar, gorget, sash, krug_d],
    )

    # Gloves: Shark-tooth & braided coir wrist-guards
    gloves = _vth_assemble(
        f'arc_{s}_islander_wristguards', 'Shark-Tooth & Braided Coir Marine Wrist-Guards', 'gloves', 'voth_arcologies',
        _vth_bracers(
            f'arc_{s}_isl_w',
            P('totorareed', 0.06, [B('top', 0.0, 0.025, 'solid', 'ivory')], fabric='straw.reed.plaited'),
            f0=0.58, f1=0.95,
        ),
    )

    # Legs: Patterned Islander tapa mariner kilt (malo / lava-lava) raised to WAIST + 0.026 with Spine/Hips waist lock!
    sk_isl = skirt(f'arc_{s}_isl_kilt', core.KNEE + 0.04, core.WAIST + 0.026, p_ikat, ease=0.024, flare=0.080, rows=20, n=44)
    sk_isl.cloth = {'start': 5, 'stiff': 0.20, 'layer': 1}
    legs = _vth_assemble(
        f'arc_{s}_islander_malo_kilt', 'Hetānini Tapa & Vothic-Bordered Mariner Lava-Lava Kilt', 'legs', 'voth_arcologies',
        [sk_isl],
        legged=False,
    )

    # Feet: Barefoot-grip braided coir deck-sandals
    feet = _vth_assemble(
        f'arc_{s}_islander_sandals', 'Braided Coconut-Coir Bireme Deck Sandals', 'feet', 'voth_arcologies',
        sandal(f'arc_{s}_isl_snd', p_rattan, p_purp, laces=2),
    )

    # Back: Carved outrigger boarding-hook & woven tapa quiver on Spine2 pad
    bp, dpad = _dorsal_pad(f'arc_{s}_isl_bk', p_rattan, z_offset=0.012, size=(0.22, 0.044, 0.28), clearance=0.052)
    quiv = tube(f'arc_{s}_isl_quiv', [bp + np.array([-0.032, 0.046, -0.10]), bp + np.array([-0.018, 0.050, 0.16])], 0.034, p_tapa, n=10, rigid_joint='Spine2')
    shaft = tube(f'arc_{s}_isl_pole', [bp + np.array([0.032, 0.042, -0.10]), bp + np.array([0.032, 0.046, 0.24])], 0.013, P('bark', 0.06), n=8, rigid_joint='Spine2')
    hk = horn(f'arc_{s}_isl_hook', [
        bp + np.array([0.032, 0.046, 0.23]),
        bp + np.array([0.082, 0.050, 0.26]),
        bp + np.array([0.092, 0.050, 0.19]),
    ], 0.011, 0.003, P('ivory', 0.03), n=8, rows=6, rigid_joint='Spine2')
    back = _vth_assemble(
        f'arc_{s}_islander_hook_quiver', 'Outrigger Boarding-Hook & Woven Tapa Quiver', 'back', 'voth_arcologies',
        _mark_rigid_dorsal([dpad, quiv, shaft, hk]),
    )
    return [head, torso, gloves, legs, feet, back]


def _build_aux_scyvoi_outrider(s):
    """23. Scyvoi Auxiliary (Drum Frontier Paid Nomad / Lizard-Rider Levy)."""
    p_lam = P('soot', 0.04, [
        B('bottom', 0.0, 0.075, 'arc_scyvoi_khilat', 'vth_tzungold', 'soot'),
        B('top', 0.0, 0.025, 'solid', 'vth_oldbrass'),
    ], [
        PN(0.0, 1.0, 'scyvoi_ebon_lamellar', 'vth_oldbrass', 'soot', 0.20),
    ], fabric='armor.lamellar.rawhide')
    p_tamga = P('saddle', 0.05, [
        B('bottom', 0.0, 0.055, 'scyvoi_borunsa_tamga', 'cream', 'saddle'),
    ], [
        PN(0.0, 1.0, 'scyvoi_borunsa_tamga', 'soot', 'saddle', 0.22),
    ], fabric='cloth.felt.boiled')
    p_fur = P('darkfur', 0.06, fabric='fur.wolf')
    p_khilat = P('vth_blitrit', 0.03, [
        B('bottom', 0.0, 0.045, 'vth_ott_kemha', 'vth_tzungold', 'vth_blitrit'),
    ], [
        PN(0.0, 1.0, 'vth_blitrit_diamond', 'vth_tzungold', 'vth_blitrit', 0.18),
    ], fabric='cloth.silk')
    p_brass = _p_metal('vth_tzungold', 'vth_blitrit', 'metal.gold')

    # Head: Pointed Scyvoi malakhai fur-and-leather riding cap + brass Vothic diamond cockade
    nape = _vth_occipital_dome(f'arc_{s}_scy_nape', p_fur, f_brow=0.62, f_low=-0.08, high=1.06, ease=0.0175)
    cone = tower_hat(f'arc_{s}_scy_cone', 0.20, lambda u: max(0.08, 1.0 - 0.85 * (u ** 1.15)), p_tamga, f=0.62, ease=0.0195, rows=12, n=36)
    fur_brim = crown_band(f'arc_{s}_scy_fbrim', p_fur, f0=0.59, f1=0.71, ease=0.021, flare=0.006, rows=5, n=36)
    a, b, up, bk, left = head_frame()
    p_ck, _ = _snap_on_part(fur_brim, a + (b - a) * 0.65 - bk * 0.12, out_push=0.003)
    cockade = rosette(f'arc_{s}_scy_cockade', p_ck, -bk, left, 0.024, p_brass, n=4, thick=0.010, rigid_joint='Head')
    head = _vth_assemble(
        f'arc_{s}_scyvoi_malakhai', 'Scyvoi Fur Malakhai Cap w/ Brass Vothic Diamond Cockade', 'head', 'voth_arcologies',
        [nape, cone, fur_brim, cockade], covers_hair=True,
    )

    # Torso: Sculpted ebon-iron Scyvoi lamellar cuirass + gorget + articulated left pauldron + purple-and-gold khilat
    p_lam_metal = P('soot', 0.04, [
        B('bottom', 0.0, 0.040, 'arc_scyvoi_khilat', 'vth_tzungold', 'soot'),
        B('top', 0.0, 0.022, 'solid', 'vth_oldbrass'),
    ], [
        PN(0.0, 1.0, 'scyvoi_ebon_lamellar', 'vth_oldbrass', 'soot', 0.20),
    ], fabric='metal.iron')
    cuir_parts = cuirass_plate(f'arc_{s}_scy_coat', p_lam_metal, trim_paint=p_brass,
                               style='lamellar', faulds=3, ease=0.021)
    slv = _vth_sleeves(f'arc_{s}_scy', 'wrist', 0.017, p_tamga, ease_end=0.0085)
    _pre_expand_trunk_for_sleeves(cuir_parts[0], slv)
    _conform_faulds_proud(cuir_parts)
    collar = stand_collar(f'arc_{s}_scy_col', p_lam_metal, high=0.036)
    gorg = _vth_proud_collar_gorget(
        f'arc_{s}_scy_gorg', 0.114, p_lam_metal, [cuir_parts[0]] + slv,
        drop=0.100, v_point=0.024,
    )
    paul_l = articulated_pauldron(f'arc_{s}_scy_pL', L, p_lam_metal, trim_paint=p_brass,
                                  lames=3, haute_piece=False, ease=0.025)
    khilat = _vth_proud_crossed_sash(f'arc_{s}_scyvoi_khilat_s', p_khilat, cuir_parts + [gorg, collar] + slv, width=0.072, z_bot=core.WAIST - 0.042)
    belt_pt = _vth_proud_belt(
        f'arc_{s}_scy_belt', core.WAIST - 0.048, core.WAIST + 0.034,
        p_khilat, cuir_parts + [khilat], clearance=0.0128,
    )
    ps_bkl, do_bkl = _snap_on_part([belt_pt, khilat], spine_at(core.WAIST + 0.018) + np.array([-0.82, -0.57, 0.0]) * 0.18, out_push=0.010)
    scy_bkl = blob(f'arc_{s}_scy_buckle', ps_bkl, (0.072, 0.028, 0.074), p_brass, n=12, rows=5, out=do_bkl, role='trinket')
    scy_bkl.no_conform = True
    belt = [belt_pt, scy_bkl]
    torso = _vth_assemble(
        f'arc_{s}_scyvoi_lamellar', 'Scyvoi Sculpted Ebon-Lamellar Cuirass & Vothic Khilat Shawl', 'torso', 'voth_arcologies',
        [cuir_parts, slv, collar, gorg, paul_l, khilat, belt],
    )

    # Gloves: Horsehide & horn steppe archer bracers
    gloves = _vth_assemble(
        f'arc_{s}_scyvoi_bracers', 'Horsehide & Horn Scyvoi Archer Bracers', 'gloves', 'voth_arcologies',
        _vth_sealed_full_gloves(f'arc_{s}_scy_gv', p_lam, P('leather', 0.05), knuckle_paint=p_brass),
    )

    # Legs: Steppe horsehide riding trousers (`ease=0.012, bag=0.004` under lamellar coat)
    legs = _vth_assemble(
        f'arc_{s}_scyvoi_trousers', 'Scyvoi Steppe Horsehide Riding Trousers', 'legs', 'voth_arcologies',
        trousers(f'arc_{s}_scy_tr', p_tamga, ease=0.012, ease_end=0.010, bag=0.004),
        legged=True,
    )

    # Feet: Upturned Scyvoi felt-and-leather riding boots
    feet = _vth_assemble(
        f'arc_{s}_scyvoi_boots', 'Upturned Scyvoi Felt-and-Leather Riding Boots', 'feet', 'voth_arcologies',
        boots(f'arc_{s}_scy_bt', P('soot', 0.08), p_tamga, top=0.52, cuff_paint=p_fur),
    )

    # Back: Curved Scyvoi bowcase (gorytos) & bronze-tipped lizard-goad quiver on Spine2 mount
    bp, dpad = _dorsal_pad(f'arc_{s}_scy_bk', p_tamga, size=(0.20, 0.042, 0.24), clearance=0.052)
    gorytos = blob(f'arc_{s}_scy_gorytos', bp + np.array([-0.035, 0.052, 0.0]), (0.115, 0.058, 0.245),
                   p_tamga, n=10, rows=6, out=np.array([0.0, 1.0, 0.0]), rigid_joint='Spine2')
    bow_tip = horn(f'arc_{s}_scy_bowtip', [
        bp + np.array([-0.035, 0.052, 0.10]),
        bp + np.array([-0.065, 0.055, 0.21]),
        bp + np.array([-0.025, 0.058, 0.28]),
    ], 0.013, 0.004, _p_bonepaste('ivory', 'vth_oldbrass'), n=8, rows=7, rigid_joint='Spine2')
    goad = tube(f'arc_{s}_scy_goad', [bp + np.array([0.052, 0.044, -0.14]), bp + np.array([0.068, 0.048, 0.24])], 0.010, p_brass, n=6, rigid_joint='Spine2')
    back = _vth_assemble(
        f'arc_{s}_scyvoi_gorytos', 'Scyvoi Borunsa Bowcase (Gorytos) & Lizard-Goad Quiver', 'back', 'voth_arcologies',
        _mark_rigid_dorsal([dpad, gorytos, bow_tip, goad]),
    )
    return [head, torso, gloves, legs, feet, back]


# ===========================================================================================================
# ROSTER ENTRIES (`chichani` & `voth_arcologies`), MANIFEST BUILDER & SELF-VERIFICATION
# ===========================================================================================================
CHICHANI_TIER_SHARES = [
    ['shim_reedcutter', 0.14],
    ['driyan_clan_elder', 0.06],
    ['azoth_dres_overseer', 0.06],
    ['azoth_march_warden', 0.07],
    ['heartland_fire_cantor', 0.05],
    ['heartland_sipahi', 0.07],
    ['voth_canton_citizen', 0.14],
    ['almua_port_factor', 0.07],
    ['zeydanin_colonist', 0.06],
    ['voth_palace_pasha', 0.05],
    ['caldera_scout', 0.07],
    ['chosen_janissary', 0.06],
    ['temple_ordinator', 0.05],
    ['sun_high_priest', 0.03],
    ['grey_penitent', 0.02],
    ['tzintzun_sovereign', 0.0],
]

CHICHANI_TIER_LABELS = {
    'shim_reedcutter': 'Shim Blïtrit Dye-Vat & Chinampa Peasant',
    'driyan_clan_elder': 'Driyan Kingsmoot Patrician & Shumari-Script Archivist',
    'azoth_dres_overseer': 'Azoth (Dres-Style) Blïtrit Estate Master & Slave-Taker',
    'azoth_march_warden': 'Azoth Shumar/Dalab Borderland Marcher-Warrior',
    'heartland_fire_cantor': 'Old Heartland Archaic Solstice Cantor & Sacrificer',
    'heartland_sipahi': 'Shim / Driyan Old-Style Ichcahuipilli Retainer',
    'voth_canton_citizen': 'Voth Causeway Artisan & Canal Guildsman',
    'almua_port_factor': 'Almua & Temora Arsenal & Spice-Port Purser',
    'zeydanin_colonist': "Zey'danin Throne-Gate Settler & Ranj Planter",
    'voth_palace_pasha': 'Voth Palace-Canton Patrician / Pasha',
    'caldera_scout': 'Inner Crater Ash-Waste Outrider & Secret-Police Hound',
    'chosen_janissary': 'Chosen of Tzintzun Solar Janissary Guard',
    'temple_ordinator': 'Temple Ordinator & Secret Police (Golden Ancestor War-Mask)',
    'sun_high_priest': 'Temple Canton Crimson-and-Gold High Hierophant',
    'grey_penitent': 'Temple Canton Ash-Smeared Grey Penitent Flagellant',
    'tzintzun_sovereign': 'Tzintzun, Undying Son of the Sun (Sovereign Regalia)',
}

ARC_TIER_SHARES = [
    ['drum_fin_rigger', 0.22],
    ['torus_ring_terracer', 0.24],
    ['arcology_client_chief', 0.06],
    ['scrap_vothic_militia', 0.18],
    ['scrap_vothic_enforcer', 0.10],
    ['aux_islander_marine', 0.10],
    ['aux_scyvoi_outrider', 0.10],
]

ARC_TIER_LABELS = {
    'drum_fin_rigger': 'Drum (Vinvolk) Sky-Gate Hoistman & Concrete-Fin Rigger',
    'torus_ring_terracer': 'Torus (Rinkvolk) Forest-Ring Orchardist & Granary Miller',
    'arcology_client_chief': 'Drïm / Tors Court-Hall Client Chief',
    'scrap_vothic_militia': 'Drum / Torus Tyre-Rampart "Scrap-Ordinator" Watch',
    'scrap_vothic_enforcer': "Drïm Chief's Sky-Gate Heavy Shock-Guard",
    'aux_islander_marine': 'Islander Auxiliary (Hetānini / Almua Bireme Marine)',
    'aux_scyvoi_outrider': 'Scyvoi Auxiliary (Drum Frontier Paid Nomad Levy)',
}


def _chichani_outfits_for_sex(s):
    return {
        # Pillar I — Old-Style Heartland (Shim / Driyan / Azoth)
        'shim_reedcutter': {
            'head': f'vth_{s}_shim_sunring',
            'torso': f'vth_{s}_shim_tilmatli',
            'gloves': f'vth_{s}_shim_reed_wraps',
            'legs': f'vth_{s}_shim_cueitl',
            'feet': f'vth_{s}_shim_sandals',
            'back': f'vth_{s}_shim_reed_basket',
            'region': 'heartland',
        },
        'driyan_clan_elder': {
            'head': f'vth_{s}_driyan_kafesi',
            'torso': f'vth_{s}_driyan_entari',
            'gloves': f'vth_{s}_driyan_bracers',
            'legs': f'vth_{s}_driyan_salvar',
            'feet': f'vth_{s}_driyan_yemeni',
            'back': f'vth_{s}_driyan_scroll_case',
            'region': 'heartland',
        },
        'azoth_dres_overseer': {
            'head': f'vth_{s}_azoth_dres_cowl',
            'torso': f'vth_{s}_azoth_overseer_corselet',
            'gloves': f'vth_{s}_azoth_whip_gauntlets',
            'legs': f'vth_{s}_azoth_estate_salvar',
            'feet': f'vth_{s}_azoth_stalker_boots',
            'back': f'vth_{s}_azoth_manacle_rack',
            'beard': None,
            'region': 'heartland',
        },
        'azoth_march_warden': {
            'head': f'vth_{s}_azoth_warden_casque',
            'torso': f'vth_{s}_azoth_warden_ichca',
            'gloves': f'vth_{s}_azoth_warden_vambraces',
            'legs': f'vth_{s}_azoth_warden_breeches',
            'feet': f'vth_{s}_azoth_warden_boots',
            'back': f'vth_{s}_azoth_javelin_chimalli',
            'region': 'heartland',
        },
        'heartland_fire_cantor': {
            'head': f'vth_{s}_cantor_skull_mitre',
            'torso': f'vth_{s}_cantor_dalmatic',
            'gloves': f'vth_{s}_cantor_scripture_wraps',
            'legs': f'vth_{s}_cantor_skirt',
            'feet': f'vth_{s}_cantor_sandals',
            'back': f'vth_{s}_cantor_brazier_rack',
            'beard': None,
            'region': 'heartland',
        },
        'heartland_sipahi': {
            'head': f'vth_{s}_sipahi_kettle_helm',
            'torso': f'vth_{s}_sipahi_ichcahuipilli',
            'gloves': f'vth_{s}_sipahi_vambraces',
            'legs': f'vth_{s}_sipahi_breeches',
            'feet': f'vth_{s}_sipahi_greave_sandals',
            'back': f'vth_{s}_sipahi_chimalli',
            'region': 'heartland',
        },
        # Pillar II — Inner Crater & Imperial Capital (Voth / Almua / Zey'danin / Temple)
        'voth_canton_citizen': {
            'head': f'vth_{s}_citizen_fez_kavuk',
            'torso': f'vth_{s}_citizen_dolama',
            'gloves': f'vth_{s}_citizen_cuffs',
            'legs': f'vth_{s}_citizen_salvar',
            'feet': f'vth_{s}_citizen_yemeni',
            'back': f'vth_{s}_citizen_satchel',
            'region': 'inner_crater',
        },
        'almua_port_factor': {
            'head': f'vth_{s}_almua_mariner_bork',
            'torso': f'vth_{s}_almua_kaftan',
            'gloves': f'vth_{s}_almua_rigger_cuffs',
            'legs': f'vth_{s}_almua_salvar',
            'feet': f'vth_{s}_almua_harbour_boots',
            'back': f'vth_{s}_almua_chart_case',
            'region': 'inner_crater',
        },
        'zeydanin_colonist': {
            'head': f'vth_{s}_zeydanin_goggle_kavuk',
            'torso': f'vth_{s}_zeydanin_mantle_entari',
            'gloves': f'vth_{s}_zeydanin_gauntlets',
            'legs': f'vth_{s}_zeydanin_salvar',
            'feet': f'vth_{s}_zeydanin_boots',
            'back': f'vth_{s}_zeydanin_ranj_pack',
            'beard': None,
            'region': 'inner_crater',
        },
        'voth_palace_pasha': {
            'head': f'vth_{s}_pasha_kavuk',
            'torso': f'vth_{s}_pasha_kemha_kaftan',
            'gloves': f'vth_{s}_pasha_ring_cuffs',
            'legs': f'vth_{s}_pasha_salvar',
            'feet': f'vth_{s}_pasha_court_boots',
            'back': f'vth_{s}_pasha_silk_mantle',
            'region': 'inner_crater',
        },
        'caldera_scout': {
            'head': f'vth_{s}_scout_ash_cowl',
            'torso': f'vth_{s}_scout_brigandine',
            'gloves': f'vth_{s}_scout_gloves',
            'legs': f'vth_{s}_scout_salvar',
            'feet': f'vth_{s}_scout_boots',
            'back': f'vth_{s}_scout_quiver_pack',
            'beard': None,
            'region': 'inner_crater',
        },
        'chosen_janissary': {
            'head': f'vth_{s}_janissary_bork',
            'torso': f'vth_{s}_janissary_dolama',
            'gloves': f'vth_{s}_janissary_vambraces',
            'legs': f'vth_{s}_janissary_salvar',
            'feet': f'vth_{s}_janissary_boots',
            'back': f'vth_{s}_janissary_tug_pennon',
            'region': 'temple_core',
        },
        'temple_ordinator': {
            'head': f'vth_{s}_ordinator_war_mask',
            'torso': f'vth_{s}_ordinator_cuirass',
            'gloves': f'vth_{s}_ordinator_gauntlets',
            'legs': f'vth_{s}_ordinator_tassets',
            'feet': f'vth_{s}_ordinator_greaves',
            'back': f'vth_{s}_ordinator_halo_seal',
            'beard': None,
            'region': 'temple_core',
        },
        'sun_high_priest': {
            'head': f'vth_{s}_priest_solar_mitre',
            'torso': f'vth_{s}_priest_vestment',
            'gloves': f'vth_{s}_priest_cuffs',
            'legs': f'vth_{s}_priest_underrobe',
            'feet': f'vth_{s}_priest_calcei',
            'back': f'vth_{s}_priest_sun_arch',
            'region': 'temple_core',
        },
        'grey_penitent': {
            'head': f'vth_{s}_penitent_hood',
            'torso': f'vth_{s}_penitent_sackcloth',
            'gloves': f'vth_{s}_penitent_shackles',
            'legs': f'vth_{s}_penitent_breeches',
            'feet': f'vth_{s}_penitent_sandals',
            'back': f'vth_{s}_penitent_chain_wheel',
            'beard': None,
            'region': 'temple_core',
        },
        'tzintzun_sovereign': {
            'head': f'voth_{s}_tzintzun_mask',
            'torso': f'vth_{s}_tzintzun_sovereign_robe',
            'gloves': f'voth_{s}_tzintzun_gloves',
            'legs': f'voth_{s}_tzintzun_pants',
            'feet': f'voth_{s}_tzintzun_boots',
            'back': f'vth_{s}_tzintzun_sun_halo',
            'hair': None,
            'beard': None,
            'type': 'important_npc',
            'region': 'temple_core',
        },
    }


def _arc_outfits_for_sex(s):
    return {
        'drum_fin_rigger': {
            'head': f'arc_{s}_rigger_bumpcap',
            'torso': f'arc_{s}_rigger_jerkin',
            'gloves': f'arc_{s}_rigger_mitts',
            'legs': f'arc_{s}_rigger_trousers',
            'feet': f'arc_{s}_rigger_boots',
            'back': f'arc_{s}_rigger_cable_rig',
            'region': 'arcology_civilian',
        },
        'torus_ring_terracer': {
            'head': f'arc_{s}_terracer_sunhat',
            'torso': f'arc_{s}_terracer_tunic',
            'gloves': f'arc_{s}_terracer_wraps',
            'legs': f'arc_{s}_terracer_breeches',
            'feet': f'arc_{s}_terracer_clogs',
            'back': f'arc_{s}_terracer_basket',
            'region': 'arcology_civilian',
        },
        'arcology_client_chief': {
            'head': f'arc_{s}_chief_circlet',
            'torso': f'arc_{s}_chief_coat',
            'gloves': f'arc_{s}_chief_bracers',
            'legs': f'arc_{s}_chief_breeches',
            'feet': f'arc_{s}_chief_boots',
            'back': f'arc_{s}_chief_louver_mantle',
            'region': 'arcology_civilian',
        },
        'scrap_vothic_militia': {
            'head': f'arc_{s}_scrap_ordinator_helm',
            'torso': f'arc_{s}_scrap_ichca_vest',
            'gloves': f'arc_{s}_scrap_bracers',
            'legs': f'arc_{s}_scrap_leathers',
            'feet': f'arc_{s}_scrap_boots',
            'back': f'arc_{s}_scrap_chimalli',
            'beard': None,
            'region': 'scrap_vothic',
        },
        'scrap_vothic_enforcer': {
            'head': f'arc_{s}_scrap_bork_helm',
            'torso': f'arc_{s}_scrap_enforcer_harness',
            'gloves': f'arc_{s}_scrap_gauntlets',
            'legs': f'arc_{s}_scrap_tasset_breeches',
            'feet': f'arc_{s}_scrap_shin_boots',
            'back': f'arc_{s}_scrap_banner_rig',
            'beard': None,
            'region': 'scrap_vothic',
        },
        'aux_islander_marine': {
            'head': f'arc_{s}_islander_casque',
            'torso': f'arc_{s}_islander_corslet',
            'gloves': f'arc_{s}_islander_wristguards',
            'legs': f'arc_{s}_islander_malo_kilt',
            'feet': f'arc_{s}_islander_sandals',
            'back': f'arc_{s}_islander_hook_quiver',
            'region': 'crown_auxiliary',
        },
        'aux_scyvoi_outrider': {
            'head': f'arc_{s}_scyvoi_malakhai',
            'torso': f'arc_{s}_scyvoi_lamellar',
            'gloves': f'arc_{s}_scyvoi_bracers',
            'legs': f'arc_{s}_scyvoi_trousers',
            'feet': f'arc_{s}_scyvoi_boots',
            'back': f'arc_{s}_scyvoi_gorytos',
            'region': 'crown_auxiliary',
        },
    }


def build_chichani_peoples_entry():
    return {
        'id': 'chichani',
        'name': 'Chichani · Vothic Kingdom',
        'note': (
            "Voth's ruling people (Tzintzuntzan — LORE.md §6.12): ashen-brown to ashen-grey skin, "
            "dark hair, amber-crimson eyes; equal ⅓ Mesoamerican + ⅓ Classical Ottoman + ⅓ Morrowind "
            "Dunmer synthesis (strictly non-chitin architectural ash-resin & calcined bone-paste armor). "
            "Spans Old-Style Heartland Shim/Driyan/Azoth (including Azoth's House-Dres Blïtrit slave-estates "
            "& Shumar/Dalab marcher-wardens) and New Inner-Crater Voth/Almua/Zey'danin/Temple Canton "
            "(Ordinators, Solar Janissaries, High Priests, Grey Penitents, and Sovereign Tzintzun; "
            "16 tiers at 100% M/F parity; tools/garments/cultures/vothic.py)."
        ),
        'ancestry': {
            'african': [0.15, 0.35],
            'asian': [0.35, 0.60],
            'caucasian': [0.15, 0.35],
        },
        'skin': ['#9a8c82', '#857669', '#6e6158', '#5a4f49'],
        'hair': ['#16120f', '#221a15', '#2c221b', '#3a2d24'],
        'eyes': ['#8a3a1c', '#a0521c', '#6b2a18', '#3b2414'],
        'grey': 0.55,
        'beard': 0.15,
        'morph': {
            'cheek-bones-decr-incr': [0.1, 0.6],
            'eye-eyefold-angle-down-up': [0.0, 0.5],
            'nose-hump-decr-incr': [0.0, 0.6],
        },
        'styles': {
            'male': [
                'short02', 'long01', 'ponytail01', 'braid01',
                'culturalibre_hair_02', 'punkduck_alpha7_long',
                'fourstrandbraid', 'Low_Fade',
            ],
            'female': [
                'braid01', 'long01', 'ponytail01', 'elvs_double_mh_braid',
                'o4saken_long01', 'rehmanpolanski_hair_bun_brown',
                'brunhilde', 'fourstrandbraid', 'elvs_braid_bun',
            ],
        },
        'tiers': CHICHANI_TIER_SHARES,
        'tier_labels': CHICHANI_TIER_LABELS,
        'outfits': {
            'male': _chichani_outfits_for_sex('m'),
            'female': _chichani_outfits_for_sex('f'),
        },
    }


def build_voth_arcologies_peoples_entry():
    return {
        'id': 'voth_arcologies',
        'name': 'Drum & Torus · Twin Arcologies & Auxiliaries',
        'note': (
            'Subject arcology chiefdoms of Drum (Vinvolk) & Torus (Rinkvolk) plus Vothic Crown Auxiliaries '
            '(settlements/drum/PLAN.md, settlements/torus/PLAN.md, LORE.md §6.12): unassimilated reclaimed-Ancient '
            'canvas riggers, Forest-Ring orchard terracers, and collaborating client chiefs bearing reluctant '
            'tax-tallies; Mad Max / Fallout "Scrap-Vothic" tyre-tread & welded road-plate militias painted with '
            'dripping ash-white Vothic diamonds; and Hetānini Islander bireme marines + Scyvoi frontier outriders '
            'in Vothic purple service sashes (7 tiers at 100% M/F parity; tools/garments/cultures/vothic.py).'
        ),
        'ancestry': {
            'african': [0.15, 0.40],
            'asian': [0.20, 0.50],
            'caucasian': [0.25, 0.60],
        },
        'skin': ['#d6b08c', '#ba8f69', '#9a714f', '#7d593d'],
        'hair': ['#14100d', '#241b15', '#3b2b1e', '#59402b'],
        'eyes': ['#2a1a10', '#3b2414', '#5a3a22', '#4e6a80'],
        'grey': 0.48,
        'beard': 0.40,
        'morph': {
            'muscle': [0.05, 0.55],
            'weight': [-0.15, 0.30],
        },
        'styles': {
            'male': [
                'short02', 'long01', 'ponytail01', 'braid01',
                'Short_Hair_B', 'Low_Fade', 'fourstrandbraid',
            ],
            'female': [
                'braid01', 'long01', 'ponytail01', 'elvs_double_mh_braid',
                'elvs_braid_bun', 'fourstrandbraid', 'bob02',
            ],
        },
        'tiers': ARC_TIER_SHARES,
        'tier_labels': ARC_TIER_LABELS,
        'outfits': {
            'male': _arc_outfits_for_sex('m'),
            'female': _arc_outfits_for_sex('f'),
        },
    }


def build_vothic_kit():
    """Compile all 268 procedural pieces across `mpfb_male` and `mpfb_female` inside `vothic_motif_scope()`."""
    builders = [
        # Pillar I — Heartland Chichani
        _build_shim_reedcutter,
        _build_driyan_clan_elder,
        _build_azoth_dres_overseer,
        _build_azoth_march_warden,
        _build_heartland_fire_cantor,
        _build_heartland_sipahi,
        # Pillar II — Inner Crater & Temple Core Chichani
        _build_voth_canton_citizen,
        _build_almua_port_factor,
        _build_zeydanin_colonist,
        _build_voth_palace_pasha,
        _build_caldera_scout,
        _build_chosen_janissary,
        _build_temple_ordinator,
        _build_sun_high_priest,
        _build_grey_penitent,
        _build_tzintzun_sovereign_new_pieces,
        # Pillar III & IV — Twin Arcologies & Crown Auxiliaries
        _build_drum_fin_rigger,
        _build_torus_ring_terracer,
        _build_arcology_client_chief,
        _build_scrap_vothic_militia,
        _build_scrap_vothic_enforcer,
        _build_aux_islander_marine,
        _build_aux_scyvoi_outrider,
    ]
    entries = []
    with vothic_motif_scope():
        for body_id, sex in (('mpfb_male', 'm'), ('mpfb_female', 'f')):
            set_body(body_id)
            for fn in builders:
                entries.extend(fn(sex))
                paint_mod.GRAIN.clear()
                paint_mod.CULTURAL_TEX_CACHE.clear()
                gc.collect()
    return entries


def _read_glb_pos_tris(glb_path: Path):
    d = glb_path.read_bytes()
    ln = struct.unpack('<I', d[12:16])[0]
    j = json.loads(d[20:20 + ln])
    off = 20 + ln
    bl = struct.unpack('<I', d[off:off + 4])[0]
    b = d[off + 8:off + 8 + bl]
    nd = next(n for n in j['nodes'] if 'mesh' in n)
    pr = j['meshes'][nd['mesh']]['primitives'][0]
    P_arr = glbio.accessor(j, b, pr['attributes']['POSITION']).astype(np.float64)
    T_arr = glbio.accessor(j, b, pr['indices']).reshape(-1, 3)
    return j, b, nd, pr, P_arr, T_arr


def _mesh_components(n_verts, tris):
    re_i = np.concatenate([tris[:, 0], tris[:, 1], tris[:, 2]])
    ce_i = np.concatenate([tris[:, 1], tris[:, 2], tris[:, 0]])
    adj = csr_matrix((np.ones(len(re_i), dtype=np.int8), (re_i, ce_i)), shape=(n_verts, n_verts))
    n_comp, labels = connected_components(adj, directed=False)
    order = np.argsort(labels, kind='mergesort')
    counts = np.bincount(labels, minlength=n_comp)
    splits = np.cumsum(counts)[:-1]
    return [grp for grp in np.split(order, splits) if len(grp) > 1]


def _dense_samples(P_arr, T_arr):
    if not len(T_arr):
        return P_arr
    va, vb, vc = P_arr[T_arr[:, 0]], P_arr[T_arr[:, 1]], P_arr[T_arr[:, 2]]
    return np.vstack([
        P_arr,
        (va + vb + vc) / 3.0,
        0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va),
        0.6 * va + 0.2 * vb + 0.2 * vc,
        0.2 * va + 0.6 * vb + 0.2 * vc,
        0.2 * va + 0.2 * vb + 0.6 * vc,
    ])


def _self_verify(kit_entries, cultures_dict):
    """Comprehensive self-verification check across all 268 pieces and 23 tiers."""
    # 1. Verify peoples.json schema & exact 1.00 tier shares
    for cid, p_ent in cultures_dict.items():
        assert p_ent['id'] == cid
        for k in ('skin', 'hair', 'eyes'):
            vals = p_ent.get(k)
            assert isinstance(vals, list) and vals and all(isinstance(x, str) and x.startswith('#') for x in vals), (
                f'{cid}.{k} must be non-empty flat hex list!'
            )
        assert 'ancestry' in p_ent and set(p_ent['ancestry'].keys()) == {'african', 'asian', 'caucasian'}
        assert 'styles' in p_ent and 'male' in p_ent['styles'] and 'female' in p_ent['styles']
        sh_sum = sum(sh for tid, sh in p_ent['tiers'] if sh > 0.0)
        assert abs(sh_sum - 1.0) < 1e-9, f'{cid} tier shares sum to {sh_sum}, expected 1.00'
        m_keys = set(p_ent['outfits']['male'].keys())
        f_keys = set(p_ent['outfits']['female'].keys())
        assert m_keys == f_keys, f'{cid} M/F outfit parity mismatch: {m_keys ^ f_keys}'

    assert len(cultures_dict['chichani']['outfits']['male']) == 16
    assert len(cultures_dict['voth_arcologies']['outfits']['male']) == 7

    # 2. Index compiled kit_entries + existing Meshy tzintzun pieces
    by_body_id = {}
    for ent in kit_entries:
        b_id = ent.get('_body')
        gid = ent.get('id')
        assert b_id in ('mpfb_male', 'mpfb_female'), f'Invalid _body on {gid}'
        assert ent.get('culture') in ('chichani', 'voth_arcologies'), f'Invalid culture on {gid}: {ent.get("culture")}'
        key = (b_id, gid)
        assert key not in by_body_id, f'Duplicate kit entry: {key}'
        by_body_id[key] = ent

    existing_kits = {
        b_id: {it['id']: it for it in json.loads((ROOT / 'data' / b_id / 'kit.json').read_text(encoding='utf-8'))['items']}
        for b_id in ('mpfb_male', 'mpfb_female')
    }

    # Verify every outfit slot resolves to a valid GLB + .morph.bin
    for cid, p_ent in cultures_dict.items():
        for sex_key, body_id in (('male', 'mpfb_male'), ('female', 'mpfb_female')):
            for tid, spec in p_ent['outfits'][sex_key].items():
                for req in ('head', 'torso', 'gloves', 'legs', 'feet', 'back'):
                    assert req in spec, f'{cid}.{sex_key}.{tid} missing {req}'
                    pid = spec[req]
                    if (body_id, pid) in by_body_id:
                        ent = by_body_id[(body_id, pid)]
                    else:
                        assert pid in existing_kits[body_id], f'Reused piece {pid} missing from {body_id}/kit.json!'
                        ent = existing_kits[body_id][pid]
                    assert ent['slot'] == req, f'Slot mismatch on {pid}: {ent["slot"]} != {req}'
                    glb_p = ROOT / ent['glb']
                    morph_p = glb_p.with_suffix('.morph.bin')
                    assert glb_p.exists() and glb_p.stat().st_size > 500, f'Missing/empty GLB: {glb_p}'
                    assert morph_p.exists() and morph_p.stat().st_size > 100, f'Missing/empty morph: {morph_p}'

    # 3. Geometry & Physics Audit on all 268 newly compiled GLBs (rigid skirts, <= 18mm islands, sandal hides, headband hover)
    max_island_mm = 0.0
    for body_id in ('mpfb_male', 'mpfb_female'):
        set_body(body_id)
        y_crotch = float(core.RIG.jpos[core.RIG.J['LeftUpLeg']][1])
        y_head = float(core.RIG.jpos[core.RIG.J['Head']][1])
        _, _, _, _, BP, BT = _read_glb_pos_tris(ROOT / 'pieces' / body_id / 'base.glb')
        body_dense = _dense_samples(BP, BT)
        body_tree = cKDTree(body_dense)
        skull_tree = cKDTree(body_dense[body_dense[:, 1] >= y_head - 0.04])

        for (b_id, gid), ent in by_body_id.items():
            if b_id != body_id:
                continue
            j, b, nd, pr, P_arr, T_arr = _read_glb_pos_tris(ROOT / ent['glb'])
            slot = ent['slot']

            # Rigid skirt check
            if slot == 'torso':
                min_y = float(P_arr[:, 1].min())
                assert not (min_y < y_crotch - 0.065 and 'cloth' not in ent), (
                    f'{body_id}/{gid} hangs below crotch without cloth!'
                )

            # Open sandal check
            if slot == 'feet' and 'sandal' in gid:
                assert ent.get('hides', 0) <= 40, f'{body_id}/{gid} sandal hides {ent.get("hides")} > 40 tris!'

            # Bare-head headband skull clearance (< 12mm)
            if slot == 'head' and not ent.get('covers_hair', False):
                d_sk, _ = skull_tree.query(P_arr)
                med_mm = float(np.median(d_sk)) * 1000.0
                assert med_mm <= 12.0, f'{body_id}/{gid} bare-head band hovers {med_mm:.1f}mm (>12.0mm)!'

            # Disconnected island check (<= 18.0mm)
            comps = _mesh_components(len(P_arr), T_arr)
            if len(comps) >= 2:
                has_cloth_v = np.zeros(len(P_arr), dtype=bool)
                if 'skin' in nd and 'JOINTS_0' in pr['attributes']:
                    sk = j['skins'][nd['skin']]
                    rnames = [j['nodes'][k].get('name', '') for k in sk['joints']]
                    cj = [idx for idx, nm in enumerate(rnames) if nm.startswith(('c_', 'cloth:'))]
                    if cj:
                        JJ = glbio.accessor(j, b, pr['attributes']['JOINTS_0'])
                        WW = glbio.accessor(j, b, pr['attributes']['WEIGHTS_0'])
                        has_cloth_v = (np.isin(JJ, cj) & (WW > 0.02)).any(axis=1)
                max_len = max(len(c) for c in comps)
                for comp in comps:
                    if len(comp) == max_len or len(comp) > 280 or has_cloth_v[comp].any():
                        continue
                    cp_chk = P_arr[comp]
                    d_body = float(body_tree.query(cp_chk)[0].min())
                    other_v = np.ones(len(P_arr), dtype=bool)
                    other_v[comp] = False
                    other_t = other_v[T_arr].all(axis=1)
                    ref_dense = _dense_samples(P_arr[other_v], np.zeros((0, 3), dtype=int))
                    if other_t.any():
                        ref_dense = np.vstack([P_arr[other_v], _dense_samples(P_arr, T_arr[other_t])])
                    d_garm = float(cKDTree(ref_dense).query(cp_chk)[0].min())
                    d_min_mm = min(d_body, d_garm) * 1000.0
                    max_island_mm = max(max_island_mm, d_min_mm)
                    assert d_min_mm <= 18.0, (
                        f'{body_id}/{gid} disconnected component ({len(comp)}v) floats {d_min_mm:.2f}mm (>18.0mm)!'
                    )

    print(f'[SELF-VERIFY PASS] All {len(kit_entries)} pieces & 23 M/F tiers verified (max island gap: {max_island_mm:.2f}mm <= 18.0mm).')


def main():
    t0 = time.perf_counter()
    kit_entries = build_vothic_kit()
    cultures_dict = {
        'chichani': build_chichani_peoples_entry(),
        'voth_arcologies': build_voth_arcologies_peoples_entry(),
    }
    _self_verify(kit_entries, cultures_dict)

    manifest_path = CULTURES_DIR / 'vothic_manifest.json'
    manifest_data = {
        'cultures': cultures_dict,
        'kit_entries': kit_entries,
    }
    manifest_path.write_text(json.dumps(manifest_data, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = sum(1 for e in kit_entries if e['_body'] == 'mpfb_male')
    n_f = sum(1 for e in kit_entries if e['_body'] == 'mpfb_female')
    print(f'Successfully built {len(kit_entries)} Vothic & Arcology pieces ({n_m} male, {n_f} female) in {dt:.2f}s.')
    print(f'Saved manifest to {manifest_path}')


if __name__ == '__main__':
    main()
