"""The Eternal State (`eternian`) Complete Procedural Cultural Wardrobe Kit.

Implements all 25 canonical procedural tiers from `eternians_garment_plan.md` across
BOTH `mpfb_male` (`etn_m_*`) and `mpfb_female` (`etn_f_*`) bodies at 100% parity:

Pillar I — The Sanctum: True Heirs, Masked Proxies & Bodyguard Cohorts (7 tiers)
  1. `heir_warden_elder`    — Quarantine Warden Elder (True Heir, metallic skin/hair)
  2. `heir_restorer_lord`   — Restorer Expeditionary Lord (True Heir, Calling visor)
  3. `heir_withdrawn_scion` — Withdrawn Lineage Scion (True Heir, pierced-bronze veil)
  4. `withdrawn_proxy`      — Withdrawn Elder's Masked Human Proxy (white closed-eye mask)
  5. `heir_juggernaut`      — True Heir's Stepped-Pier Juggernaut (Sanctum heavy guard)
  6. `heir_sentinel`        — True Heir's Bronze-Tracery Sentinel (Deco-Gothic, zero sun-rays)
  7. `heir_stalker`         — Sanctum Gunmetal Veil-Stalker (Censorate operative, zero red)

Pillar II — The Six Ministries, Censorate & Paper Bureaucracy (6 tiers)
  8. `minister`             — Grand Chancellor / Arch-Minister (Rank 1-2 gold circuit-maze:9)
  9. `censor`               — Censorate Inspector-General (Rank 3-4 black/white-gold maze:7)
 10. `clock_auditor`        — Anker-Clock Time-Auditor (6-moon escapement dial, verdigris)
 11. `tube_runner`          — Pneumatic-Tube Dispatch Runner (capsule bandolier & manifold)
 12. `prefect`              — Examined Circuit Prefect (Rank 5 charcoal/teal/gold maze:5)
 13. `archivist`            — Block-Print & Census Grand Archivist (soot/mulberry/celadon, zero red)

Pillar III — Military, Valley Quarantine & Frontier Armies (5 tiers)
 14. `warden`               — Sanctum Porcelain-and-Bronze Cuirassier (9-fin fan mitre, celadon crackle)
 15. `valley_warden`        — Valley-Cordon Anti-Taint Warden (alabaster-lancet hazard plate)
 16. `hayrant_soldier`      — Outer-Wall Hayrant Yeti-Watch Soldier (quilted white & silver + Ainu fret)
 17. `farport_guard`        — Farport Factory-Quarter Customs Guard (oiled kelp & verdigris bronze)
 18. `canal_gendarme`       — Canal-Town Lock & Highway Gendarme (buffbrick/charcoal brigandine)

Pillar IV — Regional Commons, Kiln Guilds & Farside Coast (7 tiers)
 19. `canal_citizen`        — Canal-Town Bargeman & Lowland Citizen (cotton/buffbrick, pattern-block)
 20. `kiln_master`          — Celadon & Porcelain Kiln-Master (kaolin linen, muffle apron, vase rack)
 21. `wine_lacquer_factor`  — Tone Champagne Cellarman & Urushi Lacquer-Master (pine/urushi)
 22. `glazier_mason`        — Alabaster & Bronze-Tracery Master Glazier (alabaster/onyx pane rack)
 23. `farside_kelper`       — Farside Kelp-Forester & Lung-Octopus Fisher (oiled kelp & coral-lime)
 24. `hayrant_highlander`   — Hayrant Outer-Wall Alpine Highlander (attus bark-cloth & Ainu fret)
 25. `matok_broker`         — Matok Dam-Basin & Portage Toll-Broker (silt-buff duster & permits)

Strict Canon Invariants Enforced at Build Time:
- ZERO RED (`repred`, `crimson`, `scarlet`, `holyred`, `maroon`, `omaroon`, `pomegranate`,
  `madder`, `rustred`, `lacrose`, `oxblood`, `wine`, `terracotta`) — sole coastal exception
  is raw dark `etn_wineweed` (`#4a0a12`) cordage restricted exclusively to `farside_kelper`.
- ZERO SUN-RAYS (`sun`, `sun_burst_ikat`, `sentinel_sun_cloak`, `xanadu_sun_wheel`).
- ZERO Warhammer grime/skulls/rust; strictly Gothic + Art Deco + Soviet Monumental +
  closed-eyed faceted cubist ancestor heads + Qing paper-state bureaucracy.
- 100% `mpfb_male` & `mpfb_female` parity, full `legs` + `feet` coverage on every tier,
  and strict RGB layer separation (single-wall cuirasses/tunics, dorsal-only coat-clearing
  packs, 28-col matched sleeve-under-cuff taper, occipital-sealed headgear).

Run standalone to compile all `.glb` + `.morph.bin` pieces and emit `eternian_manifest.json`:
    python -u tools/garments/cultures/eternian.py
"""
from contextlib import contextmanager
import json
import math
import os
import sys
import time
from pathlib import Path
import numpy as np
from scipy.spatial import cKDTree

os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
os.environ.setdefault('OMP_NUM_THREADS', '1')

CULTURES_DIR = Path(__file__).resolve().parent
ROOT = CULTURES_DIR.parents[2]  # core/charactermodels
if str(ROOT / 'tools') not in sys.path:
    sys.path.insert(0, str(ROOT / 'tools'))

from garments import core
from garments import paint as paint_mod
from garments.core import (
    Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame,
    surface_out, chest_front, assemble_garment, frame, ring_points, smooth_push,
)
from garments.paint import P, B, PN, C, COTTON, WOOL, leathery, sample_cultural_tex
from garments.types.torso import (
    torso_tube, stand_collar, collar_disc, band,
)
from garments.types.armor import (
    cuirass_plate, articulated_pauldron, hinged_tassets, sculpted_greaves,
)
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots, sandal
from garments.types.headgear import (
    head_landmarks_exact, head_rings, sculpted_faceplate,
    brim, tower_hat, conical_hat, crown_band, fan, crest,
)
from garments.types.accoutrements import (
    blob, tube, rosette,
)


BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# CANONICAL ETERNIAN PALETTE (SCOPED `etn_*` KEYS) & ANTI-RED / ANTI-SUN GUARDRAILS
# ===========================================================================================================
ETN_COLORS = {
    'etn_etgreen':      (0.050, 0.250, 0.100),  # #3f8a5a State emblem green highlight
    'etn_bronzeorange': (0.680, 0.290, 0.060),  # #d87a38 True Heir court embroidery (orange-bronze, never red)
    'etn_gunmetal':     (0.070, 0.080, 0.100),  # #4a5058 True Heir rank metal & stalker armor
    'etn_alabaster':    (0.860, 0.800, 0.670),  # #efe7d6 Translucent veined alabaster infill
    'etn_buffbrick':    (0.690, 0.600, 0.450),  # #d9cdb4 Canal core pale buff brick tone
    'etn_kelp':         (0.032, 0.028, 0.014),  # #1a160a Farside oiled land-kelp leather
    'etn_corallime':    (0.880, 0.840, 0.760),  # #efe7d6 Calcined spray-coral lime
    'etn_kelpgoat':     (0.760, 0.730, 0.660),  # Shaggy salt-bleached kelp-goat fleece
    'etn_shutter':      (0.240, 0.340, 0.400),  # #7e98a4 Canal-town slate-blue barge cloth
    'etn_silt':         (0.460, 0.390, 0.280),  # #9a8a6e Matok semiarid dust-buff
    'etn_urushi':       (0.045, 0.065, 0.055),  # Cured black-green Tone urushi lacquer
    'etn_wineweed':     (0.110, 0.015, 0.022),  # #4a0a12 Sole canonical coastal exception (farside_kelper cord)
}

FORBIDDEN_ETERNIAN_COLORS = {
    'repred', 'crimson', 'scarlet', 'holyred', 'maroon', 'omaroon',
    'pomegranate', 'madder', 'rustred', 'lacrose', 'oxblood', 'wine',
    'dragoncrimson', 'abysslac', 'terracotta',
}
FORBIDDEN_ETERNIAN_MOTIFS = {
    'sun', 'sun_burst_ikat', 'sentinel_sun_cloak', 'xanadu_sun_wheel',
    'iziz_clavus_sun_orb', 'horned_sun_shield',
}

ETN_CUSTOM_MOTIFS = {
    'etn_circuit_maze',
    'etn_closed_eye_ancestors',
    'etn_celadon_crackle',
    'etn_hayrant_ainu_fret',
    'etn_pierced_tracery',
    'etn_pattern_block',
}


def _etn_custom_motif(style, w, h, fg, bg, aspect=1.0):
    base_style = style.split(':')[0]
    rank_n = 5
    if ':' in style:
        try:
            rank_n = int(style.split(':')[1])
        except ValueError:
            rank_n = 5
    rank_n = max(1, min(9, rank_n))

    H = max(int(h), 1)
    W = max(int(w), 1)
    img = np.empty((H, W, 3), dtype=np.float64)
    img[:] = bg
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / W
    v = (yy + 0.5) / H

    if base_style == 'etn_circuit_maze':
        # Qing bufu Mandarin rank square: orthogonal PCB trace-and-via labyrinth (1..9 turns)
        cells = rank_n + 2
        nx = max(2.0, round(cells * max(aspect, 0.5)))
        ny = max(2.0, round(cells / max(aspect, 0.5)))
        gu = (u * nx) % 1.0
        gv = (v * ny) % 1.0
        iu = np.floor(u * nx).astype(int)
        iv = np.floor(v * ny).astype(int)
        ring_d = np.maximum(np.abs(u - 0.5) * 2.0, np.abs(v - 0.5) * 2.0)
        trace_ring = ((np.floor(ring_d * (rank_n + 1)) % 2) == 0) & (
            (np.abs((ring_d * (rank_n + 1)) % 1.0 - 0.5) < 0.22)
        )
        h_bus = (np.abs(gv - 0.5) < 0.14) & (((iu + iv) % 2) == 0)
        v_bus = (np.abs(gu - 0.5) < 0.14) & (((iu * 3 + iv) % 2) == 1)
        via = np.hypot(gu - 0.5, gv - 0.5) < 0.22
        via_hole = np.hypot(gu - 0.5, gv - 0.5) < 0.10
        border = (u < 0.05) | (u > 0.95) | (v < 0.05) | (v > 0.95)
        inner_b = ((u > 0.08) & (u < 0.11)) | ((u > 0.89) & (u < 0.92)) | ((v > 0.08) & (v < 0.11)) | ((v > 0.89) & (v < 0.92))
        img[trace_ring | h_bus | v_bus | via | border | inner_b] = fg
        img[via_hole] = bg
        maze_tex = sample_cultural_tex('tex.eternian_circuit_maze', W, H, fg, bg, pal_blend=0.22)
        img = 0.52 * img + 0.48 * maze_tex

    elif base_style == 'etn_closed_eye_ancestors':
        # Faceted Deco-cubist closed-eyed ancestor faces (strictly closed horizontal slit-eyelids)
        nx = max(1.0, round(2.2 * max(aspect, 0.5)))
        ny = max(1.0, round(2.2 / max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = ((v * ny) % 1.0 - 0.5) * 2.0
        d_oct = np.maximum(np.maximum(np.abs(gu), np.abs(gv)), (np.abs(gu) + np.abs(gv)) * 0.72)
        in_face = (np.abs(gu) < 0.52) & (gv > -0.62) & (gv < 0.68) & ((np.abs(gu) + np.maximum(gv - 0.15, 0.0) * 0.75) < 0.62)
        rim = (d_oct > 0.76) & (d_oct < 0.88)
        brow = in_face & (gv > -0.34) & (gv < -0.22) & (np.abs(gu) < 0.42)
        closed_lids = in_face & (np.abs(gv + 0.10) < 0.045) & (np.abs(gu) > 0.10) & (np.abs(gu) < 0.38)
        nose_keel = in_face & (gv > -0.22) & (gv < 0.24) & (np.abs(gu) < 0.075 * (1.0 + (gv + 0.22)))
        mouth_slit = in_face & (np.abs(gv - 0.40) < 0.032) & (np.abs(gu) < 0.18)
        crown_steps = (gv < -0.58) & (gv > -0.82) & (np.abs(gu) < 0.48 - (np.abs(gv + 0.58) * 1.1))
        img[in_face | crown_steps] = fg
        img[rim] = C['etn_etgreen']
        img[brow | nose_keel] = np.clip(np.asarray(fg) * 1.15, 0.0, 1.0)
        img[closed_lids | mouth_slit] = bg
        anc_tex = sample_cultural_tex('tex.eternian_ancestor_damask', W, H, fg, bg, pal_blend=0.22)
        img = 0.54 * img + 0.46 * anc_tex

    elif base_style == 'etn_celadon_crackle':
        # Longquan celadon porcelain craquelure network with bronze mullion border
        img[:] = bg
        w1 = np.sin(u * 23.0 + np.cos(v * 17.0) * 1.8)
        w2 = np.cos(v * 27.0 - np.sin(u * 19.0) * 1.6)
        w3 = np.sin((u + v) * 19.0 + np.sin((u - v) * 13.0))
        craze = (np.abs(w1 * w2) < 0.055) | (np.abs(w2 * w3) < 0.045)
        dark_jade = np.asarray(bg) * 0.62
        img[craze] = dark_jade
        mullion = (u < 0.04) | (u > 0.96) | (v < 0.04) | (v > 0.96) | (np.abs(v - 0.5) < 0.025)
        img[mullion] = fg

    elif base_style == 'etn_hayrant_ainu_fret':
        # Authentic Ainu moreu (whorl-spiral) & ayus (thorn-bracket) appliqué tape — ZERO RED
        img[:] = bg
        nx = max(2.0, round(3.4 * max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v - 0.5) * 2.0
        rail = (np.abs(gv) > 0.78) & (np.abs(gv) < 0.90)
        r1 = np.hypot(gu - 0.42, gv)
        r2 = np.hypot(gu + 0.42, gv)
        th1 = np.arctan2(gv, gu - 0.42)
        th2 = np.arctan2(gv, gu + 0.42)
        spiral1 = (r1 < 0.52) & (np.abs((r1 * 4.5 + th1 / (2.0 * math.pi)) % 1.0 - 0.5) < 0.16)
        spiral2 = (r2 < 0.52) & (np.abs((r2 * 4.5 - th2 / (2.0 * math.pi)) % 1.0 - 0.5) < 0.16)
        ayus = (np.abs(np.abs(gu) + np.abs(gv) * 0.85 - 0.55) < 0.10) | ((np.abs(gu) < 0.09) & (np.abs(gv) < 0.62))
        img[rail | spiral1 | spiral2 | ayus] = fg
        eye_in = (r1 < 0.14) | (r2 < 0.14)
        img[eye_in] = C['slateblue']

    elif base_style == 'etn_pierced_tracery':
        # Deco-Gothic cast bronze mullion-and-transom lancet + oculus grid over alabaster/onyx
        nx = max(2.0, round(3.0 * max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v - 0.5) * 2.0
        mullion_v = (np.abs(gu) > 0.82) | (np.abs(gu) < 0.10)
        transom_h = (np.abs(gv) > 0.84) | (np.abs(gv + 0.25) < 0.07)
        lancet_arch = (gv < -0.25) & (np.abs(np.hypot(gu * 1.15, (gv + 0.25) * 0.85) - 0.72) < 0.10)
        r_oc = np.hypot(gu, gv - 0.22)
        oculus = (r_oc > 0.34) & (r_oc < 0.48)
        img[mullion_v | transom_h | lancet_arch | oculus] = fg
        scr_tex = sample_cultural_tex('tex.eternian_pierced_collar', W, H, fg, bg, pal_blend=0.22)
        img = 0.55 * img + 0.45 * scr_tex

    elif base_style == 'etn_pattern_block':
        # Frank Lloyd Wright geometric cast-block textile trim (strictly geometric, never glyphic)
        nx = max(3.0, round(4.5 * max(aspect, 0.5)))
        ny = max(2.0, round(2.5 / max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = ((v * ny) % 1.0 - 0.5) * 2.0
        outer_sq = (np.maximum(np.abs(gu), np.abs(gv)) > 0.72) & (np.maximum(np.abs(gu), np.abs(gv)) < 0.88)
        inner_sq = (np.maximum(np.abs(gu), np.abs(gv)) < 0.38) & (np.maximum(np.abs(gu), np.abs(gv)) > 0.22)
        cross_bar = (np.abs(gu) < 0.10) | (np.abs(gv) < 0.10)
        img[outer_sq | inner_sq | cross_bar] = fg

    return np.clip(img, 0.0, 1.0)


@contextmanager
def eternian_motif_scope():
    """Temporarily register `etn_*` palette colors and custom motifs into `paint.py` without permanent mutation."""
    orig_motif = paint_mod.motif
    added_colors = []
    for k, v in ETN_COLORS.items():
        if k not in C:
            C[k] = v
            added_colors.append(k)

    def _wrapped_motif(style, w, h, fg, bg, aspect=1.0):
        base = style.split(':')[0] if isinstance(style, str) else ''
        if base in ETN_CUSTOM_MOTIFS:
            return _etn_custom_motif(style, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped_motif
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        for k in added_colors:
            C.pop(k, None)


def assert_eternian_lore_safe(gid, parts):
    """Hard build-time assertion: ZERO forbidden red palette keys and ZERO sun-ray motifs
    (`etn_wineweed` allowed solely on `farside_kelper` pieces)."""
    flat = []
    for item in parts:
        if isinstance(item, (list, tuple)):
            flat.extend(x for x in item if x is not None)
        elif item is not None:
            flat.append(item)

    def _check_val(val):
        if isinstance(val, str):
            base = val.split(':')[0]
            if base in FORBIDDEN_ETERNIAN_COLORS:
                raise ValueError(f'Eternian NO-RED violation on {gid}: forbidden color {val!r}')
            if base == 'etn_wineweed' and 'kelper' not in gid:
                raise ValueError(f'Eternian NO-RED violation on {gid}: etn_wineweed restricted to farside_kelper')
            if base in FORBIDDEN_ETERNIAN_MOTIFS:
                raise ValueError(f'Eternian NO-SUN-RAY violation on {gid}: forbidden motif {val!r}')
        elif isinstance(val, dict):
            for v in val.values():
                _check_val(v)
        elif isinstance(val, (list, tuple)):
            for v in val:
                _check_val(v)

    for p in flat:
        _check_val(getattr(p, 'paint', None))


def _etn_assemble(gid, label, slot, parts, covers_hair=False, covers_face=False, open_torso=False, legged=False):
    assert_eternian_lore_safe(gid, parts)
    ent = assemble_garment(
        gid, label, slot, 'eternian', parts,
        covers_hair=covers_hair, covers_face=covers_face,
        open_torso=open_torso, legged=legged,
    )
    ent['made_by'] = 'garments'
    if open_torso:
        ent['open_torso'] = True
    if covers_face:
        ent['covers_face'] = True
    return ent


# ===========================================================================================================
# SHARED ETERNIAN PAINTS
# ===========================================================================================================
def _p_bufu(base='soot', maze_col='gold', rank=7, fabric='cloth.silk'):
    return P(base, 0.04, [
        B('bottom', 0.0, 0.050, f'etn_circuit_maze:{rank}', maze_col, base),
        B('top', 0.0, 0.025, 'solid', maze_col),
    ], [
        PN(0.0, 1.0, f'etn_circuit_maze:{rank}', maze_col, base, 0.14),
    ], fabric=fabric)


def _p_heir_silk(base='celadon', accent='etn_bronzeorange', rank=9):
    return P(base, 0.04, [
        B('bottom', 0.0, 0.065, f'etn_circuit_maze:{rank}', accent, 'teal'),
        B('top', 0.0, 0.028, 'solid', 'gold'),
    ], [
        PN(0.0, 1.0, 'eternian_icons', accent, base, 0.16),
    ], fabric='cloth.silk')


def _p_fish_scale(metal='gold', rim='soot'):
    return P(metal, 0.03, [
        B('bottom', 0.0, 0.025, 'solid', rim),
        B('top', 0.0, 0.020, 'solid', rim),
    ], [
        PN(0.0, 1.0, 'eternian_fish_scale', metal, rim, 0.14),
    ], fabric='metal.gold' if metal == 'gold' else ('metal.iron' if metal in ('silver', 'etn_gunmetal') else 'metal.bronze'))


def _p_celadon_porcelain(base='celadon', mullion='bronze'):
    return P(base, 0.03, [
        B('top', 0.0, 0.022, 'solid', mullion),
        B('bottom', 0.0, 0.024, 'solid', mullion),
    ], [
        PN(0.0, 1.0, 'etn_celadon_crackle', mullion, base, 0.14),
    ], fabric='metal.chrome')


def _p_tracery(pane='etn_alabaster', mullion='bronze'):
    return P(pane, 0.03, [
        B('top', 0.0, 0.020, 'solid', mullion),
        B('bottom', 0.0, 0.020, 'solid', mullion),
    ], [
        PN(0.0, 1.0, 'etn_pierced_tracery', mullion, pane, 0.14),
    ], fabric='metal.bronze')


def _p_ancestors(face_col='gold', bg='soot'):
    return P(bg, 0.03, [
        B('top', 0.0, 0.018, 'solid', 'etn_etgreen'),
        B('bottom', 0.0, 0.018, 'solid', 'etn_etgreen'),
    ], [
        PN(0.0, 1.0, 'etn_closed_eye_ancestors', face_col, bg, 0.15),
    ], fabric='cloth.silk')


def _p_hayrant_quilt(base='white', fret_fg='silver', fret_bg='soot'):
    return P(base, 0.04, [
        B('bottom', 0.0, 0.075, 'etn_hayrant_ainu_fret', fret_fg, fret_bg),
        B('top', 0.0, 0.035, 'etn_hayrant_ainu_fret', fret_fg, fret_bg),
    ], [
        PN(0.0, 1.0, 'diamond_quilt', 'silver', base, 0.14),
    ], fabric='cloth.quilted.diamond')


def _p_pattern_block(base='cotton', trim='etn_buffbrick', fg='celadon'):
    return P(base, 0.05, [
        B('bottom', 0.0, 0.060, 'etn_pattern_block', fg, trim),
        B('top', 0.0, 0.024, 'solid', fg),
    ], fabric=COTTON)


def _p_kelp_leather(base='etn_kelp', trim='etn_corallime'):
    return leathery(P(base, 0.05, [
        B('bottom', 0.0, 0.028, 'solid', trim),
        B('top', 0.0, 0.018, 'solid', trim),
    ], fabric='cloth.oilskin.tarred_seams'))


def _p_metal(col='bronze', trim='soot', fab='metal.bronze'):
    return P(col, 0.03, [
        B('top', 0.0, 0.018, 'solid', trim),
        B('bottom', 0.0, 0.018, 'solid', trim),
    ], fabric=fab)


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


def _etn_sleeves(gid, paint, end='wrist', ease=0.016, ease_end=0.0075, rows=14, n=28, rmax=0.135):
    """28-col tapered Eternian sleeves (`ease=0.016 -> ease_end=0.0075`) terminating cleanly inside cuffs/vambraces."""
    out = []
    for s in (L, R):
        a, e, h = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
        if end == 'elbow':
            path = [a, a + (e - a) * 0.92]
            ee = 0.011
        else:
            path = [a, e, e + (h - e) * 0.84]
            ee = ease_end
        out.append(limb_tube(
            f'{gid}_slv_{s[0]}', None, None, ease, paint, n=n, rows=rows,
            ease_end=ee, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=rmax, role='sleeve', side=s[0],
        ))
    return out


def _proud_shawl(name, width, paint, host_parts, drop=0.090, v_point=False, clearance=0.0098):
    """52-col proud shoulder shawl / cloud-collar / gorget clamped medial to acromion (`role='band'`, `no_conform=True`)."""
    sh = collar_disc(name, min(float(width), 0.125), paint, drop=min(float(drop), 0.105),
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
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.040]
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


def _proud_chest_bib(name, z_bot, z_top, width, paint, host_parts, clearance=0.0094):
    """High-density 25-col sculpted Qing *bufu* rank square / artisan chest-muffle bib seated +9.4mm proud of `[trunk]`,
    strictly above the waist belt (`WAIST + 0.028 .. TOP - 0.075`) so chords never slice into trunk or belt."""
    rows_b, cols_b = 11, 25
    zs = np.linspace(float(z_top), float(z_bot), rows_b)
    hw = 0.5 * min(float(width), 0.21)
    xs = np.linspace(-hw, hw, cols_b)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[(surf[:, 1] < 0.01) & (np.abs(surf[:, 0]) <= hw + 0.045)]

    Q = np.zeros((rows_b, cols_b, 3), dtype=np.float64)
    for r_i, pz in enumerate(zs):
        c2 = spine_at(min(pz, core.TOP))[:2]
        bolster = 0.0018 * math.sin(math.pi * r_i / max(rows_b - 1, 1))
        clr = clearance + bolster
        z_m = (np.abs(surf[:, 2] - pz) <= 0.022) if (surf is not None and len(surf)) else None
        tv = surf[z_m] if (z_m is not None and z_m.any()) else surf
        for c_i, px in enumerate(xs):
            d_raw = np.array([px - float(c2[0]), -0.14], dtype=np.float64)
            u_xy = d_raw / max(float(np.linalg.norm(d_raw)), 1e-6)
            r_req = 0.135
            if tv is not None and len(tv):
                tv_d = tv[:, :2] - c2[None, :]
                tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.24)
                if sec.any():
                    r_req = float(tv_r[sec].max()) + clr
            Q[r_i, c_i] = [float(c2[0]) + u_xy[0] * r_req, float(c2[1]) + u_xy[1] * r_req, pz]

    pt = Part(name, Q, False, ['body'] * rows_b, paint, role='band')
    pt.no_conform = True
    return pt


def _proud_crossed_sash(name, paint, host_parts, width=0.058, clearance=0.0098):
    """64-col proud diagonal courier capsule-bandolier / abacus-sash (`+9.8mm` proud, `role='band'`, `no_conform=True`)."""
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.040]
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
    """52-col proud waist belt/cummerbund (`+9.2mm` proud, `role='band'`, `no_conform=True`)."""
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


def _etn_pauldrons(gid, plate_paint, trim_paint=None, lames=3, ease=0.024, dr=0.011):
    """Articulated Deco-Gothic shoulder cops & lames pushed cleanly outside sleeves and lateral to gorget."""
    out = []
    for s in (L, R):
        pts = articulated_pauldron(gid, s, plate_paint, trim_paint=trim_paint, lames=lames, haute_piece=False, ease=ease)
        for pt in pts:
            out.append(_push_arm_out(pt, s, dr=dr))
    return out


def _etn_sealed_gloves(gid, cuff_paint, hand_paint, finger_paint=None, f0=0.48, ease=0.016,
                       knuckle_paint=None, ring_paint=None, couter_paint=None):
    """28-col matched-skinning forearm cuffs/vambraces (`+8..+9mm` proud of 7.5mm tapered sleeves, `<17.5mm` off skin)
    with sealed distal wrist rim, articulated 5-finger sheaths, and optional body-skinned elbow couters."""
    raw = list(full_gloves(gid, cuff_paint, hand_paint, finger_paint=finger_paint,
                           f0=f0, ease=ease, knuckle_paint=knuckle_paint, ring_paint=ring_paint))
    pts = []
    for pt in raw:
        nm = getattr(pt, 'name', '')
        if '_cuff_' in nm:
            # Replace 20-col cuff with 28-col matched-ring cuff skinned identically to underlying sleeve
            side = L if nm.endswith('_L') else R
            c28 = sleeve(nm, side, cuff_paint or hand_paint, f0=f0, f1=1.00,
                         ease=ease, flare=0.004, rows=9, n=28)
            c28.role = 'cuff'
            c28.side = side[0]
            R_c = c28.P.shape[0]
            for r_i in range(R_c):
                ctr = c28.P[r_i].mean(axis=0)
                d = c28.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                if r_i == R_c - 1:
                    c28.P[r_i] = ctr + d * 0.58
                elif r_i == R_c - 2:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0038) / np.maximum(nrm, 1e-6))
                elif r_i == 0:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0085) / np.maximum(nrm, 1e-6))
                else:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0072) / np.maximum(nrm, 1e-6))
            pts.append(c28)
        elif '_palm_' in nm:
            for r_i in (0, 1, 2):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + 0.0040) / np.maximum(nrm, 1e-6))
            pts.append(pt)
        else:
            pts.append(pt)

    if couter_paint is not None:
        for s in (L, R):
            a, e, h = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
            x_ax, y_ax = frame(h - e)
            c_ang = math.atan2(float(np.dot(np.array([0.0, 1.0, 0.0]), y_ax)),
                               float(np.dot(np.array([0.0, 1.0, 0.0]), x_ax)))
            ct = limb_tube(
                f'{gid}_couter_{s[0]}', None, None, 0.022, couter_paint,
                n=20, rows=5, ease_end=0.020, start_back=0.0,
                path=[e - (e - a) * 0.12, e + (h - e) * 0.16],
                arc=(c_ang - 1.25, c_ang + 1.25),
                bvh=core.BVH_A, rmax=0.115, role='cuff', side=s[0],
            )
            pts.append(ct)
    return pts


def _etn_trousers(gid, paint, ease=0.010, ease_end=0.0070, bag=0.003, cuff=None):
    """Tailored Eternian breeches/trousers tucked to `z_top = WAIST + 0.020` (`+4..+6mm` off skin) and tapered at ankle."""
    cuff_use = (core.ANKLE + 0.024) if cuff is None else cuff
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cuff_use, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _etn_greave_boots(gid, sole_paint, plate_paint, trim_paint, cuff_paint=None, poleyn=True):
    """Boots + contoured shin greaves & low-flare knee poleyns passing Gate 7 (`0` calf poke) & Gate 7B (`<=22mm` flare)."""
    bt = list(boots(f'{gid}_ft', sole_paint, plate_paint, top=0.36, ease_top=0.009, cuff_paint=cuff_paint or trim_paint))
    gr = list(sculpted_greaves(f'{gid}_gr', plate_paint, trim_paint=trim_paint, poleyn=poleyn, ease=0.015))
    for pt in gr:
        if '_poleyn_' in getattr(pt, 'name', ''):
            # Moderate forward patella dome so top knee ring stays <= 21mm (< 28mm Gate 7B) radially off leg
            Qp = pt.P.copy()
            for r in range(Qp.shape[0]):
                u = math.sin((r / float(max(Qp.shape[0] - 1, 1))) * math.pi)
                Qp[r, :, 1] += 0.0045 * u
            pt.P = Qp
    return bt + gr


# ===========================================================================================================
# HEADGEAR PRIMITIVES (OCCIPITAL SKULLCAPS, DECO DIADEMS, FACETED ANCESTOR MASKS)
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


def _etn_skullcap_crown(name, paint, f_brow=0.61, f_low=-0.10, high=1.14, ease=0.019, rows=16, n=40, bulge=0.0, peak_back=0.0):
    """Watertight occipital-covering cap/helm dome sweeping down to `f_low <= -0.10` on the rear skull/nape
    (`REAR_SCALP_BALD == 0 px`) while keeping the front brow >= `f_eyes + 0.09` (`~0.61`) for eyeline clearance."""
    a, b, up, bk, left, f_nose, f_eyes, _, _, _ = head_landmarks_exact()
    H = float(np.linalg.norm(b - a))
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.09, 0.61)
    high_use = max(float(high), 1.13)
    ease_use = max(float(ease), 0.018)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    f_rim = np.full(n, float(f_low), dtype=np.float64)
    half_span = 0.54 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = f_low + (f_brow_use - f_low) * (w ** 0.78)
    c_eq = a + (b - a) * 0.58
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        h_eq = first_hit(c_eq, d)
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.095) + ease_use
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u = i / float(max(rows - 1, 1))
        crown_swell = float(bulge) * (math.sin(math.pi * min(1.0, max(0.0, (u - 0.16) / 0.74))) ** 0.85)
        pk_shift = bk * (float(peak_back) * (u ** 1.6))
        for j, d in enumerate(ds):
            f_ij = float(f_rim[j]) + (high_use - float(f_rim[j])) * u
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
            Q[i, j] = c_pos + d * r_ij + pk_shift
    apex = b + up * max(0.028, (high_use - 1.0) * H + ease_use * 0.6) + bk * float(peak_back)
    Q[-1] = apex + (Q[-1] - apex) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _stepped_pier_crown(gid, ranks, band_paint, pier_paint, ease=0.0065, f0=0.63, f1=0.73,
                        pier_h=0.072, skull_paint=None, f_low=-0.10):
    """Art Deco stepped organ-pipe crown: either open diadem (`skull_paint=None`, `ease=0.0065 < 12mm` Gate 2D)
    or occipital-covered *guan* court cap (`skull_paint != None`, `covers_hair=True`, `0 px` `REAR_SCALP_BALD`)."""
    parts = []
    if skull_paint is not None:
        skull = _etn_skullcap_crown(f'{gid}_skull', skull_paint, f_brow=0.61, f_low=f_low, high=1.14, ease=0.019)
        parts.append(skull)
        band_ease = max(float(ease), 0.021)
        band_pt = crown_band(f'{gid}_band', band_paint, f0=0.61, f1=0.71, ease=band_ease, flare=0.005, rows=5, n=40)
    else:
        band_ease = float(ease)
        band_pt = head_rings(f'{gid}_band', f0, f1, band_ease, band_paint, n=38, rows=5)
        band_pt.rigid_joint = 'Head'
    parts.append(band_pt)

    hc, fwd, rgt, up, z_bot, z_top, rx, ry, a, b = _head_basis()
    ring_top = band_pt.P[-1] if skull_paint is None else band_pt.P[0]
    mid_idx = (ranks - 1) * 0.5
    for i in range(ranks):
        ang = (i - mid_idx) * (0.155 if ranks <= 5 else 0.120)
        d_dir = fwd * math.cos(ang) + rgt * math.sin(ang)
        p_t, out_t = _ring_pt_along(ring_top, d_dir)
        step_scale = 1.0 - 0.14 * abs(i - mid_idx)
        p_bot = p_t - up * 0.008 + out_t * 0.002
        p_top = p_bot + up * (pier_h * step_scale) + out_t * (0.010 if skull_paint is None else 0.005)
        parts.append(tube(
            f'{gid}_pier{i}', [p_bot, 0.5 * (p_bot + p_top), p_top],
            0.0088 * (0.85 + 0.15 * step_scale), pier_paint, n=6, rigid_joint='Head',
        ))
    return parts


def _closed_eye_mask(gid, face_paint, detail_paint, ease=0.016, open_lower=False, cyan_seam=False):
    """Contoured faceted closed-eyed ancestor faceplate (or upper Calling Visor when `open_lower=True`)."""
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    f_top = 0.69 if not open_lower else 0.67
    f_bot = -0.08 if not open_lower else max(f_nose + 0.02, f_eyes - 0.07)
    fp = sculpted_faceplate(
        gid + '_face', face_paint, f_top=f_top, f_bot=f_bot, ease=ease,
        span=0.47 if not open_lower else 0.43,
        rows=15 if not open_lower else 9, cols=25,
        brow_relief=0.014, nose_relief=0.020 if not open_lower else 0.013,
        cheek_relief=0.010, chin_relief=0.013 if not open_lower else 0.0,
        jaw_narrow=0.18 if not open_lower else 0.24,
    )
    parts = [fp]
    Q = fp.P

    def _fp_pt(v_frac, u_frac, out_push=0.0035):
        ri = int(round(np.clip(v_frac, 0.0, 1.0) * (Q.shape[0] - 1)))
        ci = int(round(np.clip(0.5 + 0.5 * u_frac, 0.0, 1.0) * (Q.shape[1] - 1)))
        p = Q[ri, ci]
        d_out = p - np.array([a[0], a[1], p[2]])
        d_out /= max(np.linalg.norm(d_out), 1e-6)
        return p + d_out * out_push

    brow_pts = [_fp_pt(0.25, u, 0.0040) for u in np.linspace(-0.72, 0.72, 7)]
    parts.append(tube(gid + '_browbar', brow_pts, 0.0058, detail_paint, n=6, rigid_joint='Head'))
    nose_pts = [_fp_pt(v, 0.0, 0.0038) for v in np.linspace(0.25, 0.58 if not open_lower else 0.85, 4)]
    parts.append(tube(gid + '_nosebar', nose_pts, 0.0046, detail_paint, n=6, rigid_joint='Head'))

    slit_p = P('cybercyan', 0.01) if cyan_seam else P('soot', 0.02)
    if cyan_seam:
        seam_pts = [_fp_pt(0.38, u, 0.0042) for u in np.linspace(-0.66, 0.66, 7)]
        parts.append(tube(gid + '_visorseam', seam_pts, 0.0048, slit_p, n=6, rigid_joint='Head'))
    else:
        for sgn, tag in ((-1.0, 'l'), (1.0, 'r')):
            pts = [_fp_pt(0.39, sgn * u, 0.0040) for u in np.linspace(0.16, 0.56, 4)]
            parts.append(tube(f'{gid}_lid_{tag}', pts, 0.0045, slit_p, n=6, rigid_joint='Head'))
    if not open_lower:
        mouth_pts = [_fp_pt(0.72, u, 0.0036) for u in np.linspace(-0.26, 0.26, 4)]
        parts.append(tube(gid + '_mouthseam', mouth_pts, 0.0034, slit_p, n=6, rigid_joint='Head'))
    return parts


# ===========================================================================================================
# STRICTLY DORSAL, COAT-CLEARING `slot='back'` RIGS (ZERO ANTERIOR `pack_straps`, BYPASSES `Rule D_back`)
# ===========================================================================================================
def _mark_rigid_dorsal(parts):
    """Lock all rigid Spine2 dorsal pack parts (`no_conform=True`, `role='drape'`) so `core.py` `D_back` never pulls them inward."""
    for pt in parts:
        if pt is not None:
            pt.no_conform = True
            pt.role = 'drape'
    return parts


def _etn_dorsal_pad(gid, pad_paint, z_off=-0.015, pad_size=(0.20, 0.036, 0.23), clearance=0.030, host_torso=None):
    """Torso-conformed 3D volumetric `Spine2` dorsal saddle-pad (`y >= +0.025`):
    - Inner face tracks the paired `host_torso` dorsal surface at `+7.0..+9.5mm` across `(x, z)` so
      `3mm <= p10 <= 12mm` and `max_gap <= 18mm` with ZERO coat/capelet/bandolier poke-through.
    - Outer face forms a flat structural mounting plate at `y_pad_out` for seamless pack/halo seating."""
    c_sp = spine_at(core.CHEST + z_off)
    p_bare = surface_out(c_sp, BACK_DIR, 0.017, bvh=core.BVH_T)
    xc, zc = float(p_bare[0]), float(p_bare[2])
    hw = 0.5 * float(pad_size[0])
    hh = 0.5 * float(pad_size[2])

    t_back = None
    if host_torso is not None:
        t_surf = _dense_surface_pts(host_torso)
        if t_surf is not None and len(t_surf):
            m_t = (
                (t_surf[:, 1] > 0.025)
                & (np.abs(t_surf[:, 0] - xc) <= hw + 0.035)
                & (np.abs(t_surf[:, 2] - zc) <= hh + 0.035)
            )
            if m_t.any():
                t_back = t_surf[m_t]

    def _query_y_in(qx, qz):
        y_req = float(p_bare[1])
        if t_back is not None and len(t_back):
            nb = t_back[(np.abs(t_back[:, 0] - qx) <= 0.026) & (np.abs(t_back[:, 2] - qz) <= 0.026)]
            if len(nb):
                y_req = max(y_req, float(np.percentile(nb[:, 1], 96)) + 0.0046)
            else:
                y_req = max(y_req, float(np.percentile(t_back[:, 1], 75)) + 0.0046)
        return y_req

    rows_p, n_ring = 9, 20
    angs = np.linspace(0.0, 2.0 * math.pi, n_ring, endpoint=False)
    # Sample inner surface grid first so outer mounting plate sits cleanly +22mm behind max inner point
    z_levels = [zc + hh * math.cos(math.pi * (0.06 + 0.88 * i / (rows_p - 1))) for i in range(rows_p)]
    r_scales = [math.sin(math.pi * (0.06 + 0.88 * i / (rows_p - 1))) for i in range(rows_p)]

    y_in_samples = []
    for rz, rs in zip(z_levels, r_scales):
        for sx in (-0.7, 0.0, 0.7):
            y_in_samples.append(_query_y_in(xc + sx * hw * rs, rz))
    y_pad_out = max(y_in_samples) + 0.020

    Q = np.zeros((rows_p, n_ring, 3), dtype=np.float64)
    for i, (rz, rs) in enumerate(zip(z_levels, r_scales)):
        for j, a in enumerate(angs):
            px = xc + math.cos(a) * hw * rs
            s_a = math.sin(a)  # -1 = inner face (toward back), +1 = outer face (away from back)
            y_in = _query_y_in(px, rz)
            y_span = max(0.014, y_pad_out - y_in)
            u_y = 0.5 * (s_a + 1.0)
            py = y_in + y_span * (u_y ** 0.85)
            Q[i, j] = [px, py, rz]

    pad = Part(f'{gid}_dpad', Q, True, ['body'] * rows_p, pad_paint, rigid_joint='Spine2', role='drape')
    pad.no_conform = True
    return pad, np.array([xc, y_pad_out, zc], dtype=np.float64)


def _seat_on_dorsal(y_surf, depth_y, z_val, x_val=0.0, sink=0.002):
    """Return `blob` center seated `sink` into `y_surf` (`inner = c_y - 0.125 * depth_y`)."""
    return np.array([float(x_val), float(y_surf) - float(sink) + 0.125 * float(depth_y), float(z_val)], dtype=np.float64)


def _lineage_halo_rig(gid, n_discs, ring_paint, disc_paints, mount_paint, double_ring=False, host_torso=None):
    """Strictly dorsal Spine2 Lineage-Disc Halo connected seamlessly via twin bronze pylons (zero chest straps, zero float)."""
    pad, p_out = _etn_dorsal_pad(gid, mount_paint, z_off=0.00, pad_size=(0.18, 0.042, 0.21),
                                 clearance=0.048, host_torso=host_torso)
    hub_sz = (0.14, 0.038, 0.16)
    hub = _seat_on_dorsal(p_out[1], hub_sz[1], p_out[2], sink=0.003)
    parts = [
        pad,
        blob(gid + '_mount', hub, hub_sz, ring_paint, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2'),
    ]
    y_hub_out = float(hub[1]) + 0.50 * hub_sz[1]
    z_halo = J('Neck')[2] + 0.095
    y_halo = y_hub_out + 0.008
    r_halo = 0.225 if n_discs >= 10 else 0.185
    c_halo = np.array([0.0, y_halo, z_halo], dtype=np.float64)

    for sgn, tag in ((-1.0, 'r'), (1.0, 'l')):
        p0 = np.array([sgn * 0.044, y_hub_out - 0.004, float(hub[2]) + 0.042])
        p1 = c_halo + np.array([sgn * r_halo * 0.42, 0.0, -r_halo * 0.89])
        parts.append(tube(f'{gid}_pylon_{tag}', [p0, 0.5 * (p0 + p1), p1], 0.011, ring_paint, n=8, rigid_joint='Spine2'))

    n_seg = 20
    ring_pts = [
        c_halo + np.array([r_halo * math.sin(th), 0.0, r_halo * math.cos(th)])
        for th in np.linspace(0.0, 2.0 * math.pi, n_seg + 1)
    ]
    parts.append(tube(gid + '_ring', ring_pts, 0.011, ring_paint, n=8, rigid_joint='Spine2'))

    if double_ring:
        r_in = r_halo * 0.68
        in_pts = [
            c_halo + np.array([r_in * math.sin(th), -0.002, r_in * math.cos(th)])
            for th in np.linspace(0.0, 2.0 * math.pi, n_seg + 1)
        ]
        parts.append(tube(gid + '_inring', in_pts, 0.0085, _p_metal('silver', 'soot', 'metal.iron'), n=8, rigid_joint='Spine2'))
        for k in range(4):
            th = k * 0.5 * math.pi + 0.25 * math.pi
            sp0 = c_halo + np.array([r_in * math.sin(th), -0.001, r_in * math.cos(th)])
            sp1 = c_halo + np.array([r_halo * math.sin(th), 0.0, r_halo * math.cos(th)])
            parts.append(tube(f'{gid}_spoke{k}', [sp0, sp1], 0.0065, ring_paint, n=6, rigid_joint='Spine2'))

    for k in range(n_discs):
        th = (k / float(n_discs)) * 2.0 * math.pi
        dp = c_halo + np.array([r_halo * math.sin(th), 0.003, r_halo * math.cos(th)])
        parts.append(rosette(
            f'{gid}_disc{k}', dp, BACK_DIR, np.array([1.0, 0.0, 0.0]),
            0.025, disc_paints[k % len(disc_paints)], n=10, thick=0.012, rigid_joint='Spine2',
        ))
    return _mark_rigid_dorsal(parts)


def _dorsal_pack(gid, body_paint, accent_paint, strap_paint, style='docket', host_torso=None):
    """Strictly dorsal Spine2 equipment pack on coat-clearing `_etn_dorsal_pad` (ZERO anterior `pack_straps`)."""
    pad, p_out = _etn_dorsal_pad(gid, strap_paint, z_off=-0.020, pad_size=(0.21, 0.042, 0.25),
                                 clearance=0.048, host_torso=host_torso)
    y0 = float(p_out[1])
    z0 = float(p_out[2])
    parts = [pad]

    if style == 'tubes':
        pl_sz = (0.21, 0.036, 0.24)
        c_pl = _seat_on_dorsal(y0, pl_sz[1], z0, sink=0.003)
        parts.append(blob(gid + '_plate', c_pl, pl_sz, strap_paint, n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2'))
        y_pl_out = float(c_pl[1]) + 0.50 * pl_sz[1]
        for idx, xo in enumerate((-0.064, 0.0, 0.064)):
            p0 = np.array([xo, y_pl_out + 0.018, z0 - 0.125])
            p1 = np.array([xo, y_pl_out + 0.018, z0 + 0.145])
            parts.append(tube(f'{gid}_cyl{idx}', [p0, 0.5 * (p0 + p1), p1], 0.026, body_paint, n=12, rigid_joint='Spine2'))
            parts.append(blob(f'{gid}_cap{idx}', p1 + np.array([0.0, 0.0, 0.002]),
                              (0.054, 0.054, 0.026), accent_paint, n=10, rows=5, out=BACK_DIR, rigid_joint='Spine2'))
    elif style == 'relik':
        cr_sz = (0.21, 0.086, 0.26)
        c_core = _seat_on_dorsal(y0, cr_sz[1], z0 + 0.008, sink=0.003)
        parts.append(blob(gid + '_core', c_core, cr_sz, body_paint, n=18, rows=9, out=BACK_DIR, rigid_joint='Spine2'))
        y_cr_out = float(c_core[1]) + 0.50 * cr_sz[1]
        cy_sz = (0.048, 0.022, 0.18)
        parts.append(blob(gid + '_cyan', _seat_on_dorsal(y_cr_out, cy_sz[1], z0 + 0.008, sink=0.003),
                          cy_sz, P('cybercyan', 0.01), n=10, rows=5, out=BACK_DIR, rigid_joint='Spine2'))
        for sgn, tag in ((-1.0, 'r'), (1.0, 'l')):
            p0 = np.array([sgn * 0.086, float(c_core[1]) + 0.018, z0 - 0.095])
            p1 = np.array([sgn * 0.086, float(c_core[1]) + 0.018, z0 + 0.115])
            parts.append(tube(f'{gid}_rail_{tag}', [p0, 0.5 * (p0 + p1), p1], 0.014, accent_paint, n=8, rigid_joint='Spine2'))
    elif style == 'reactor':
        ca_sz = (0.23, 0.090, 0.27)
        c_cara = _seat_on_dorsal(y0, ca_sz[1], z0 + 0.010, sink=0.003)
        parts.append(blob(gid + '_cara', c_cara, ca_sz, body_paint, n=18, rows=9, out=BACK_DIR, rigid_joint='Spine2'))
        for sgn, tag in ((-1.0, 'r'), (1.0, 'l')):
            p0 = np.array([sgn * 0.082, float(c_cara[1]) + 0.026, z0 - 0.095])
            p1 = np.array([sgn * 0.082, float(c_cara[1]) + 0.026, z0 + 0.130])
            parts.append(tube(f'{gid}_turb_{tag}', [p0, 0.5 * (p0 + p1), p1], 0.028, accent_paint, n=12, rigid_joint='Spine2'))
            parts.append(blob(f'{gid}_glow_{tag}', p1 + np.array([0.0, 0.0, 0.002]),
                              (0.044, 0.044, 0.028), P('amber', 0.02), n=10, rows=5, out=BACK_DIR, rigid_joint='Spine2'))
    elif style == 'chime':
        bx_sz = (0.20, 0.076, 0.23)
        c_box = _seat_on_dorsal(y0, bx_sz[1], z0 - 0.008, sink=0.003)
        parts.append(blob(gid + '_box', c_box, bx_sz, body_paint, n=18, rows=9, out=BACK_DIR, rigid_joint='Spine2'))
        y_bx_out = float(c_box[1]) + 0.50 * bx_sz[1]
        bell_c = np.array([0.0, float(c_box[1]) + 0.022, z0 + 0.125])
        parts.append(tube(gid + '_arm', [np.array([0.0, float(c_box[1]) + 0.016, z0 + 0.065]), bell_c],
                          0.012, accent_paint, n=8, rigid_joint='Spine2'))
        parts.append(rosette(gid + '_dial', np.array([0.0, y_bx_out + 0.002, z0 - 0.008]),
                             BACK_DIR, np.array([1.0, 0.0, 0.0]),
                             0.070, accent_paint, n=14, thick=0.016, rigid_joint='Spine2'))
        parts.append(blob(gid + '_bell', bell_c, (0.074, 0.074, 0.068), accent_paint, n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2'))
    elif style == 'jars':
        fr_sz = (0.22, 0.050, 0.25)
        c_fr = _seat_on_dorsal(y0, fr_sz[1], z0 - 0.006, sink=0.003)
        parts.append(blob(gid + '_frame', c_fr, fr_sz, accent_paint, n=16, rows=8, out=BACK_DIR, rigid_joint='Spine2'))
        y_fr_out = float(c_fr[1]) + 0.50 * fr_sz[1]
        jr_sz = (0.092, 0.088, 0.185)
        for sgn, tag in ((-1.0, 'r'), (1.0, 'l')):
            parts.append(blob(f'{gid}_jar_{tag}', _seat_on_dorsal(y_fr_out, jr_sz[1], z0 + 0.006, x_val=sgn * 0.056, sink=0.004),
                              jr_sz, body_paint, n=14, rows=7, out=BACK_DIR, rigid_joint='Spine2'))
    elif style == 'pane':
        rk_sz = (0.23, 0.048, 0.28)
        c_rk = _seat_on_dorsal(y0, rk_sz[1], z0 + 0.006, sink=0.003)
        parts.append(blob(gid + '_rack', c_rk, rk_sz, accent_paint, n=16, rows=8, out=BACK_DIR, rigid_joint='Spine2'))
        y_rk_out = float(c_rk[1]) + 0.50 * rk_sz[1]
        pn_sz = (0.20, 0.030, 0.25)
        parts.append(blob(gid + '_pane', _seat_on_dorsal(y_rk_out, pn_sz[1], z0 + 0.006, sink=0.003),
                          pn_sz, body_paint, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2'))
    elif style == 'quiver':
        qb_sz = (0.17, 0.076, 0.26)
        c_qb = _seat_on_dorsal(y0, qb_sz[1], z0, sink=0.003)
        parts.append(blob(gid + '_qbox', c_qb, qb_sz, body_paint, n=16, rows=8, out=BACK_DIR, rigid_joint='Spine2'))
        sh_sz = (0.078, 0.028, 0.24)
        for sgn, tag in ((-1.0, 'r'), (1.0, 'l')):
            parts.append(blob(f'{gid}_shoe_{tag}', _seat_on_dorsal(y0, sh_sz[1], z0 + 0.008, x_val=sgn * 0.072, sink=0.003),
                              sh_sz, accent_paint, n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2'))
    elif style == 'lantern':
        cs_sz = (0.16, 0.076, 0.23)
        c_cs = _seat_on_dorsal(y0, cs_sz[1], z0 - 0.008, x_val=-0.022, sink=0.003)
        parts.append(blob(gid + '_case', c_cs, cs_sz, body_paint, n=16, rows=8, out=BACK_DIR, rigid_joint='Spine2'))
        lp_sz = (0.082, 0.078, 0.14)
        c_lp = _seat_on_dorsal(y0, lp_sz[1], z0 + 0.018, x_val=0.056, sink=0.003)
        parts.append(blob(gid + '_lamp', c_lp, lp_sz, accent_paint, n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2'))
        y_lp_out = float(c_lp[1]) + 0.50 * lp_sz[1]
        cr_sz = (0.046, 0.032, 0.084)
        parts.append(blob(gid + '_core', _seat_on_dorsal(y_lp_out, cr_sz[1], z0 + 0.018, x_val=0.056, sink=0.003),
                          cr_sz, P('amber', 0.02), n=10, rows=5, out=BACK_DIR, rigid_joint='Spine2'))
    elif style == 'creel':
        cr_sz = (0.21, 0.096, 0.24)
        c_cr = _seat_on_dorsal(y0, cr_sz[1], z0 - 0.010, sink=0.003)
        parts.append(blob(gid + '_creel', c_cr, cr_sz, body_paint, n=18, rows=9, out=BACK_DIR, rigid_joint='Spine2'))
        parts.append(blob(gid + '_rope', np.array([0.0, float(c_cr[1]) + 0.016, float(c_cr[2]) + 0.105]),
                          (0.15, 0.062, 0.064), accent_paint, n=12, rows=5, out=BACK_DIR, rigid_joint='Spine2'))
    else:
        bx_sz = (0.21, 0.086, 0.25)
        c_bx = _seat_on_dorsal(y0, bx_sz[1], z0, sink=0.003)
        parts.append(blob(gid + '_box', c_bx, bx_sz, body_paint, n=18, rows=9, out=BACK_DIR, rigid_joint='Spine2'))
        y_bx_out = float(c_bx[1]) + 0.50 * bx_sz[1]
        cl_sz = (0.14, 0.026, 0.058)
        parts.append(blob(gid + '_clasp', _seat_on_dorsal(y_bx_out, cl_sz[1], z0 + 0.015, sink=0.003),
                          cl_sz, accent_paint, n=12, rows=5, out=BACK_DIR, rigid_joint='Spine2'))
    return _mark_rigid_dorsal(parts)


# ===========================================================================================================
# SINGLE-WALL LAYER-SAFE TORSO BUILDERS (QING BUFU ROBES, CUIRASSES, COATS & HIP TUNICS)
# ===========================================================================================================
def _bufu_robe_parts(gid, base_paint, bufu_paint, collar_paint, sleeve_paint, sash_paint,
                     z_bot_off=0.06, ease=0.023, flare=0.080, cape_paint=None):
    """Floor/calf-length single-wall Qing-Deco court robe with proud 52-col cloud-collar/capelet,
    proud 25-col chest *bufu* rank square above waist, and proud 52-col waist belt."""
    ANKLE = J('LeftFoot')[2]
    z_bot = ANKLE + z_bot_off
    robe = torso_tube(gid + '_robe', z_bot, core.TOP - 0.004, ease=ease, paint=base_paint,
                      n=48, hang_from=core.WAIST - 0.02, flare=flare, rows=24)
    slvs = _etn_sleeves(gid, sleeve_paint, end='wrist')
    _pre_expand_trunk_for_sleeves(robe, slvs)

    shawl_drop = 0.102 if cape_paint is not None else 0.082
    shawl_w = 0.122 if cape_paint is not None else 0.108
    shawl = _proud_shawl(gid + '_col', shawl_w, cape_paint or collar_paint, [robe],
                         drop=shawl_drop, clearance=0.0098)
    bufu_f = _proud_chest_bib(gid + '_bufu_f', core.WAIST + 0.030, core.TOP - 0.082, 0.19,
                              bufu_paint, [robe, shawl], clearance=0.0094)
    sash = _proud_belt(gid + '_sash', core.WAIST - 0.044, core.WAIST + 0.030,
                       sash_paint, [robe, shawl, bufu_f], clearance=0.0092)
    return [robe, stand_collar(gid, collar_paint, high=0.030), *slvs, shawl, bufu_f, sash]


def _armored_cuirass_parts(gid, cuirass_paint, sleeve_paint, skirt_paint, pauldron_paint,
                           belt_paint, style='gothic', lames=3):
    """Single-wall 48-col Deco-Gothic rigid cuirass (`faulds=0`, ZERO concentric inner shirt bleed,
    `p95_gap <= 18mm`) + tapered 28-col sleeves + proud 52-col gorget + outward-pushed pauldrons + proud 52-col belt."""
    cuirass = cuirass_plate(
        gid, cuirass_paint, trim_paint=pauldron_paint, style=style,
        z_top=core.TOP - 0.004, z_bot=core.WAIST - 0.055,
        ease=0.011, keel=0.004, faulds=0, n=48, rows=20,
    )[0]
    slvs = _etn_sleeves(gid, sleeve_paint, end='wrist', ease=0.014, ease_end=0.0075)
    _pre_expand_trunk_for_sleeves(cuirass, slvs)

    # Clamp excessive rib_dome/armscye float so cuirass sits cleanly at +9.5..+16.0mm (p95_gap <= 17.5mm <= 18mm)
    # and lock `cuirass.no_conform = True` after tucking sleeve roots inside `[cuirass]` so `Rule A` never re-inflates it!
    bt_pts = _bare_trunk_surface_pts()
    if len(bt_pts):
        bt_tree = cKDTree(bt_pts)
        R_c, C_c = cuirass.P.shape[:2]
        for r_i in range(R_c):
            c2 = spine_at(min(float(cuirass.P[r_i, :, 2].mean()), core.TOP))[:2]
            for c_i in range(C_c):
                pt_v = cuirass.P[r_i, c_i]
                d_b, idx_b = bt_tree.query(pt_v)
                if float(d_b) > 0.0158:
                    b_near = bt_pts[int(idx_b)]
                    v_b = pt_v - b_near
                    nv = float(np.linalg.norm(v_b))
                    if nv > 1e-6:
                        cuirass.P[r_i, c_i] = b_near + (v_b / nv) * 0.0158
                elif float(d_b) < 0.0092:
                    dxy = pt_v[:2] - c2
                    rn = math.hypot(float(dxy[0]), float(dxy[1]))
                    if rn > 1e-6:
                        cuirass.P[r_i, c_i, :2] = c2 + dxy * ((rn + (0.0092 - float(d_b))) / rn)
    # Re-tuck proximal sleeve ring strictly inside the clamped cuirass armhole so sleeve roots never poke out
    _pre_expand_trunk_for_sleeves(cuirass, [])  # no-op guard
    x_sh_piv = abs(float(J('LeftArm')[0]))
    c_surf = _dense_surface_pts([cuirass])
    if c_surf is not None and len(c_surf):
        for sp in slvs:
            for r_s in (0, 1):
                if r_s >= sp.P.shape[0]:
                    continue
                for c_i in range(sp.P.shape[1]):
                    px, py, pz = float(sp.P[r_s, c_i, 0]), float(sp.P[r_s, c_i, 1]), float(sp.P[r_s, c_i, 2])
                    if abs(px) < x_sh_piv + 0.006 and pz >= core.SHOULDER - 0.055:
                        c2 = spine_at(min(pz, core.TOP))[:2]
                        dx, dy = px - float(c2[0]), py - float(c2[1])
                        rc = math.hypot(dx, dy)
                        if rc > 1e-6:
                            u_xy = np.array([dx / rc, dy / rc])
                            zm = np.abs(c_surf[:, 2] - pz) <= 0.022
                            if zm.any():
                                tv = c_surf[zm]
                                tv_d = tv[:, :2] - c2[None, :]
                                tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                                sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.32)
                                if sec.any():
                                    r_max_in = float(tv_r[sec].min()) - 0.0045
                                    if rc > r_max_in > 0.04:
                                        sp.P[r_s, c_i, 0] = c2[0] + u_xy[0] * r_max_in
                                        sp.P[r_s, c_i, 1] = c2[1] + u_xy[1] * r_max_in
    cuirass.no_conform = True

    gorget = _proud_shawl(f'{gid}_gorget', 0.114, pauldron_paint, [cuirass],
                          drop=0.084, v_point=True, clearance=0.0096)
    paulds = _etn_pauldrons(gid, pauldron_paint, trim_paint=belt_paint, lames=lames, ease=0.022, dr=0.010)
    belt = _proud_belt(f'{gid}_belt', core.WAIST - 0.055, core.WAIST + 0.026,
                       belt_paint, [cuirass, gorget], clearance=0.0092, extra_kilt_ease=0.022)
    return [cuirass, stand_collar(gid, sleeve_paint, high=0.030), *slvs, gorget, *paulds, belt]


def _coat_or_tunic_parts(gid, coat_paint, sleeve_paint, sash_paint, short_hip=False, ease=0.023,
                         flare=0.075, collar_paint=None, apron_paint=None, tabard_paint=None,
                         capelet_paint=None, bandolier_paint=None):
    """Single-wall knee coat (`z_bot = KNEE - 0.045`, `long=True`) or waist-hip tunic (`z_bot = WAIST - 0.055`)
    with 28-col tapered sleeves, conformed upper-chest muffle/plastron bib, optional rain-capelet, and 52-col belt."""
    if short_hip:
        trunk = torso_tube(gid + '_body', core.WAIST - 0.055, core.TOP - 0.004, ease=0.024,
                           paint=coat_paint, n=48, rows=16)
    else:
        trunk = torso_tube(gid + '_body', core.KNEE - 0.045, core.TOP - 0.004, ease=ease,
                           paint=coat_paint, n=48, hang_from=core.WAIST - 0.02, flare=flare, rows=20)
    slvs = _etn_sleeves(gid, sleeve_paint, end='wrist')
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    overlays = []
    host_list = [trunk]

    if capelet_paint is not None:
        cp = _proud_shawl(gid + '_capelet', 0.122, capelet_paint, host_list, drop=0.102, clearance=0.0098)
        overlays.append(cp)
        host_list.append(cp)

    bib_p = apron_paint if apron_paint is not None else tabard_paint
    if bib_p is not None:
        bib = _proud_chest_bib(gid + '_bib', core.WAIST + 0.028, core.TOP - 0.080, 0.20,
                               bib_p, host_list, clearance=0.0094)
        overlays.append(bib)
        host_list.append(bib)

    if bandolier_paint is not None:
        bd = _proud_crossed_sash(gid + '_bandolier', bandolier_paint, host_list, width=0.056, clearance=0.0098)
        overlays.append(bd)
        host_list.append(bd)

    sash = _proud_belt(gid + '_sash', core.WAIST - 0.052 if short_hip else (core.WAIST - 0.044),
                       core.WAIST + 0.028, sash_paint, host_list,
                       clearance=0.0092, extra_kilt_ease=0.018 if short_hip else 0.0)
    col_p = collar_paint if collar_paint is not None else coat_paint
    return [trunk, stand_collar(gid, col_p, high=0.030), *slvs, *overlays, sash]


# ===========================================================================================================
# BODY BUILDER — ALL 25 CANONICAL TIERS FOR ONE BODY (`mpfb_male` OR `mpfb_female`)
# ===========================================================================================================
def _build_for_body(sex, body_id):
    set_body(body_id)
    entries = []

    def add(gid, label, slot, parts, covers_hair=False, covers_face=False, open_torso=False, legged=False):
        ent = _etn_assemble(gid, label, slot, parts,
                            covers_hair=covers_hair, covers_face=covers_face,
                            open_torso=open_torso, legged=legged)
        ent['_body'] = body_id
        entries.append(ent)

    # -------------------------------------------------------------------------------------------------------
    # SHARED LEGS & FOOTWEAR (ZERO FOREIGN BORROWS, 100% TAILORED CLEARANCE)
    # -------------------------------------------------------------------------------------------------------
    add(f'etn_{sex}_heir_undertrousers', 'True Heir Teal Silk Under-Trousers', 'legs',
        _etn_trousers(f'etn_{sex}_heir_ut', P('teal', 0.04, [B('bottom', 0.0, 0.035, 'solid', 'gold')], fabric='cloth.silk')),
        legged=True)
    add(f'etn_{sex}_heir_scale_boots', 'True Heir Gilt Fish-Scale Court Boots', 'feet',
        boots(f'etn_{sex}_heir_sb', P('soot', 0.08), _p_fish_scale('gold', 'teal'),
              top=0.50, ease_top=0.010, cuff_paint=_p_metal('gold', 'soot', 'metal.gold')))

    add(f'etn_{sex}_ministry_trousers', 'Six Ministries Charcoal Silk Trousers', 'legs',
        _etn_trousers(f'etn_{sex}_min_tr', P('charcoal', 0.04, [B('bottom', 0.0, 0.030, 'solid', 'celadon')], fabric='cloth.silk')),
        legged=True)
    add(f'etn_{sex}_ministry_boots', 'Six Ministries Upturned Bronze-Sole Boots', 'feet',
        boots(f'etn_{sex}_min_bt', _p_metal('bronze', 'soot'), leathery(P('soot', 0.05, [B('top', 0.0, 0.025, 'solid', 'gold')])),
              top=0.44, ease_top=0.010))

    add(f'etn_{sex}_garrison_breeches', 'Eternal State Garrison Charcoal Breeches', 'legs',
        _etn_trousers(f'etn_{sex}_gar_br', P('charcoal', 0.05, [B('bottom', 0.0, 0.035, 'solid', 'bronze')], fabric=WOOL)),
        legged=True)

    add(f'etn_{sex}_common_trousers', 'Provincial Charcoal Cotton Trousers', 'legs',
        _etn_trousers(f'etn_{sex}_com_tr', P('charcoal', 0.06, [B('bottom', 0.0, 0.025, 'solid', 'etn_buffbrick')], fabric=COTTON)),
        legged=True)
    add(f'etn_{sex}_artisan_boots', 'Square-Toed Buff-Leather Guild Boots', 'feet',
        boots(f'etn_{sex}_art_bt', P('soot', 0.08), leathery(P('etn_buffbrick', 0.06, [B('top', 0.0, 0.025, 'solid', 'bronze')])),
              top=0.45, ease_top=0.010))

    # =======================================================================================================
    # PILLAR I — THE SANCTUM: TRUE HEIRS, MASKED PROXIES & BODYGUARD COHORTS (7 TIERS)
    # =======================================================================================================

    # 1. `heir_warden_elder` — Quarantine Warden Elder (open living metallic face & open circlet diadem)
    add(f'etn_{sex}_warden_elder_crown', 'Warden Elder Stepped-Pier Deco Crown', 'head',
        _stepped_pier_crown(f'etn_{sex}_we_cr', 5, _p_metal('gold', 'celadon', 'metal.gold'),
                            _p_celadon_porcelain('celadon', 'gold'), ease=0.0070, f0=0.63, f1=0.73, pier_h=0.072),
        covers_hair=False, covers_face=False)
    we_torso = _bufu_robe_parts(
        f'etn_{sex}_we_rb', _p_heir_silk('celadon', 'etn_bronzeorange', 9),
        _p_ancestors('gold', 'teal'), _p_fish_scale('gold', 'teal'),
        _p_heir_silk('teal', 'etn_bronzeorange', 9), _p_metal('gold', 'teal', 'metal.gold'),
        z_bot_off=0.05, cape_paint=_p_fish_scale('gold', 'celadon'),
    )
    add(f'etn_{sex}_warden_elder_robe', 'Warden Elder Celadon & Fish-Scale Court Robe', 'torso', we_torso)
    add(f'etn_{sex}_warden_elder_cuffs', 'Warden Elder Pierced-Bronze Cuffs', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_we_gl', _p_tracery('etn_alabaster', 'bronze'),
                           P('celadon', 0.04, fabric='cloth.silk'),
                           ring_paint=_p_metal('gold', 'soot', 'metal.gold')))
    add(f'etn_{sex}_back_lineage_halo', '12-Disc Portable Lineage Halo', 'back',
        _lineage_halo_rig(f'etn_{sex}_lin_hl', 12, _p_metal('bronze', 'soot'),
                          [_p_ancestors('gold', 'soot'), _p_ancestors('silver', 'soot'),
                           _p_ancestors('bronze', 'soot'), _p_ancestors('etn_gunmetal', 'soot')],
                          _p_metal('bronze', 'teal'), host_torso=we_torso))

    # 2. `heir_restorer_lord` — Restorer Expeditionary Lord (Ancient Calling Casque & Upper Visor)
    add(f'etn_{sex}_head_calling_visor', 'Ancient Calling Visor & Stepped Crown', 'head',
        _stepped_pier_crown(f'etn_{sex}_rl_cr', 3, _p_metal('bronze', 'celadon'),
                            _p_metal('ancient', 'bronze', 'metal.iron'), pier_h=0.076,
                            skull_paint=_p_metal('ancient', 'bronze', 'metal.chrome'), f_low=-0.10)
        + _closed_eye_mask(f'etn_{sex}_rl_vs', _p_metal('ancient', 'bronze', 'metal.iron'),
                           _p_metal('bronze', 'soot'), ease=0.020, open_lower=True, cyan_seam=True),
        covers_hair=True, covers_face=False)
    rl_torso = _armored_cuirass_parts(
        f'etn_{sex}_rl_tr', _p_tracery('etn_alabaster', 'bronze'),
        _p_heir_silk('teal', 'etn_bronzeorange', 8),
        _p_heir_silk('celadon', 'etn_bronzeorange', 8),
        _p_metal('ancient', 'bronze', 'metal.chrome'),
        _p_metal('bronze', 'soot'),
        style='cyber_plate', lames=3,
    )
    add(f'etn_{sex}_restorer_panoply', 'Restorer Expeditionary Court Panoply', 'torso', rl_torso)
    add(f'etn_{sex}_restorer_gauntlets', 'Restorer Titanium & Bronze Gauntlets', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_rl_gl', _p_metal('ancient', 'bronze', 'metal.chrome'),
                           _p_metal('bronze', 'soot'), f0=0.38,
                           knuckle_paint=P('cybercyan', 0.02),
                           couter_paint=_p_metal('bronze', 'soot')))
    add(f'etn_{sex}_back_kept_relikpack', 'Kept Ancient White & Bronze Relay Pack', 'back',
        _dorsal_pack(f'etn_{sex}_rl_bk', _p_metal('ancient', 'bronze', 'metal.chrome'),
                     _p_metal('bronze', 'soot'), leathery(P('charcoal', 0.05)),
                     style='relik', host_torso=rl_torso))
    add(f'etn_{sex}_restorer_breeches', 'Restorer Charcoal & Teal Riding Breeches', 'legs',
        _etn_trousers(f'etn_{sex}_rl_lg', P('charcoal', 0.04, [B('bottom', 0.0, 0.040, 'solid', 'teal')], fabric=WOOL))
        + hinged_tassets(f'etn_{sex}_rl_ts', _p_metal('ancient', 'bronze', 'metal.chrome'),
                         trim_paint=_p_metal('bronze', 'soot'), lames=4, ease=0.022), legged=True)
    add(f'etn_{sex}_restorer_greaves', 'Restorer Celadon-Porcelain & Bronze Greaves', 'feet',
        _etn_greave_boots(f'etn_{sex}_rl', P('soot', 0.06),
                          _p_celadon_porcelain('celadon', 'bronze'), _p_metal('bronze', 'soot')))

    # 3. `heir_withdrawn_scion` — Withdrawn Lineage Scion (open stepped diadem + pierced-bronze lattice veil)
    add(f'etn_{sex}_withdrawn_veil_crown', 'Withdrawn Scion Pierced-Bronze Veil Crown', 'head',
        _stepped_pier_crown(f'etn_{sex}_ws_cr', 5, _p_metal('etn_gunmetal', 'silver', 'metal.iron'),
                            _p_metal('silver', 'etn_gunmetal', 'metal.iron'), ease=0.0070, f0=0.63, f1=0.73, pier_h=0.075)
        + [sculpted_faceplate(f'etn_{sex}_ws_veil', _p_tracery('etn_gunmetal', 'bronze'),
                              f_top=0.67, f_bot=-0.08, ease=0.017, span=0.47, rows=14, cols=23,
                              jaw_narrow=0.18, chin_relief=0.013)],
        covers_hair=False, covers_face=True)
    ws_torso = _bufu_robe_parts(
        f'etn_{sex}_ws_rb', _p_heir_silk('teal', 'etn_bronzeorange', 9),
        _p_ancestors('silver', 'teal'), _p_fish_scale('etn_gunmetal', 'silver'),
        _p_heir_silk('celadon', 'etn_bronzeorange', 9), _p_metal('silver', 'teal', 'metal.iron'),
        z_bot_off=0.04, cape_paint=_p_ancestors('silver', 'teal'),
    )
    add(f'etn_{sex}_withdrawn_vestment', 'Withdrawn Scion Sanctuary Vestment', 'torso', ws_torso)
    add(f'etn_{sex}_withdrawn_hands', 'Withdrawn Elongated Silver Finger-Sheaths', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_ws_gl', _p_metal('etn_gunmetal', 'silver', 'metal.iron'),
                           _p_metal('silver', 'etn_gunmetal', 'metal.iron')))
    add(f'etn_{sex}_withdrawn_double_halo', 'Withdrawn Twin Oculus Lineage Halo', 'back',
        _lineage_halo_rig(f'etn_{sex}_ws_hl', 8, _p_metal('bronze', 'soot'),
                          [_p_ancestors('silver', 'soot'), _p_ancestors('etn_gunmetal', 'soot')],
                          _p_metal('etn_gunmetal', 'silver', 'metal.iron'),
                          double_ring=True, host_torso=ws_torso))

    # 4. `withdrawn_proxy` — Withdrawn Elder's Masked Human Proxy
    add(f'etn_{sex}_proxy_elder_mask', 'Withdrawn Proxy Faceted Porcelain Mask', 'head',
        [_etn_skullcap_crown(f'etn_{sex}_px_cr', P('soot', 0.04, fabric='cloth.silk'), f_brow=0.61, f_low=-0.12, ease=0.018)]
        + _closed_eye_mask(f'etn_{sex}_px_mk', P('porcelain', 0.02, fabric='cloth.plain'),
                           _p_metal('bronze', 'soot'), ease=0.017),
        covers_hair=True, covers_face=True)
    px_torso = _bufu_robe_parts(
        f'etn_{sex}_px_rb', _p_bufu('soot', 'white', 9),
        _p_tracery('soot', 'bronze'), P('celadon', 0.04, fabric='cloth.silk'),
        _p_bufu('soot', 'white', 9), _p_metal('gold', 'soot', 'metal.gold'), z_bot_off=0.05,
    )
    add(f'etn_{sex}_proxy_robe', 'Withdrawn Proxy Soot & Onyx Speaker Cassock', 'torso', px_torso)
    add(f'etn_{sex}_proxy_gloves', 'Proxy White Silk & Bronze Seal Gloves', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_px_gl', P('soot', 0.04, fabric='cloth.silk'),
                           P('porcelain', 0.03, fabric='cloth.silk'),
                           ring_paint=_p_metal('bronze', 'soot')))
    add(f'etn_{sex}_proxy_edict_case', 'Proxy Lacquered Po-we Edict Cylinder', 'back',
        _dorsal_pack(f'etn_{sex}_px_bk', P('soot', 0.03, [B('top', 0.0, 0.03, 'solid', 'celadon')]),
                     _p_metal('gold', 'soot', 'metal.gold'), leathery(P('soot', 0.05)),
                     style='docket', host_torso=px_torso))

    # 5. `heir_juggernaut` — True Heir's Stepped-Pier Juggernaut (zero red/sun)
    jg_bowl = _etn_skullcap_crown(f'etn_{sex}_jg_cr', _p_metal('verdigris', 'bronze', 'metal.bronze.verdigris'),
                                  f_brow=0.61, f_low=-0.12, high=1.14, ease=0.019)
    add(f'etn_{sex}_heir_juggernaut_helm', 'Stepped-Pier Juggernaut Kettle-Helm', 'head',
        [jg_bowl,
         brim(f'etn_{sex}_jg_br', 0.61, 0.048, _p_metal('bronze', 'soot'), ease=0.019, droop=0.010),
         crest(f'etn_{sex}_jg_cs', 0.068, _p_metal('bronze', 'soot'), a0=-0.48, a1=0.78, base_ease=0.019, host_part=jg_bowl)]
        + _closed_eye_mask(f'etn_{sex}_jg_mk', _p_metal('bronze', 'soot'), P('amber', 0.02), ease=0.018),
        covers_hair=True, covers_face=True)
    jg_torso = _armored_cuirass_parts(
        f'etn_{sex}_jg_tr', _p_metal('verdigris', 'bronze', 'metal.bronze'),
        P('charcoal', 0.05, fabric='cloth.quilted.diamond'),
        _p_fish_scale('bronze', 'charcoal'),
        _p_metal('bronze', 'verdigris'),
        _p_metal('bronze', 'soot'),
        style='gothic', lames=3,
    )
    add(f'etn_{sex}_heir_juggernaut_cuirass', 'Stepped-Pier Juggernaut Fortress Cuirass', 'torso', jg_torso)
    add(f'etn_{sex}_heir_juggernaut_gauntlets', 'Juggernaut Verdigris-Bronze Gauntlets', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_jg_gl', _p_metal('verdigris', 'bronze', 'metal.bronze'),
                           _p_metal('bronze', 'soot'), f0=0.38,
                           couter_paint=_p_metal('bronze', 'soot')))
    add(f'etn_{sex}_heir_juggernaut_reactor', 'Juggernaut Bronze-Tracery Dynamo Carapace', 'back',
        _dorsal_pack(f'etn_{sex}_jg_bk', _p_metal('verdigris', 'bronze', 'metal.bronze'),
                     _p_metal('bronze', 'soot'), leathery(P('charcoal', 0.05)),
                     style='reactor', host_torso=jg_torso))
    add(f'etn_{sex}_heir_juggernaut_sabatons', 'Juggernaut Bronze Fortress Sabatons', 'feet',
        _etn_greave_boots(f'etn_{sex}_jg', P('soot', 0.06),
                          _p_metal('verdigris', 'bronze', 'metal.bronze'), _p_metal('bronze', 'soot')))

    # 6. `heir_sentinel` — True Heir's Bronze-Tracery Sentinel (zero sun-rings, tight single-wall chassis)
    add(f'etn_{sex}_heir_sentinel_helm', 'Bronze-Tracery Sentinel Pavilion-Brim Helm', 'head',
        [_etn_skullcap_crown(f'etn_{sex}_sn_cr', _p_metal('verdigris', 'bronze', 'metal.bronze'),
                             f_brow=0.61, f_low=-0.12, high=1.14, ease=0.019),
         conical_hat(f'etn_{sex}_sn_pav', _p_metal('verdigris', 'bronze', 'metal.bronze'),
                     f_base=0.62, f_top=1.20, r_base=0.195, r_top=0.022, rows=8, n=12)]
        + _closed_eye_mask(f'etn_{sex}_sn_mk', _p_metal('etn_gunmetal', 'bronze', 'metal.iron'),
                           P('amber', 0.02), ease=0.018),
        covers_hair=True, covers_face=True)
    add(f'etn_{sex}_heir_sentinel_chassis', 'Bronze-Tracery Sentinel Chassis & Celadon Mantle', 'torso',
        _armored_cuirass_parts(f'etn_{sex}_sn_tr', _p_metal('silver', 'bronze', 'metal.steel'),
                               _p_heir_silk('teal', 'etn_bronzeorange', 7),
                               _p_heir_silk('celadon', 'etn_bronzeorange', 7),
                               _p_metal('bronze', 'verdigris'),
                               _p_metal('bronze', 'soot'),
                               style='cyber_plate', lames=3))
    add(f'etn_{sex}_heir_sentinel_cyberhands', 'Sentinel Brushed-Silver & Bronze Gauntlets', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_sn_gl', _p_metal('silver', 'bronze', 'metal.steel'),
                           _p_metal('bronze', 'soot'), f0=0.38,
                           couter_paint=_p_metal('bronze', 'soot')))
    add(f'etn_{sex}_heir_sentinel_cyberlegs', 'Sentinel Silver-Alloy & Teal Breeches', 'legs',
        _etn_trousers(f'etn_{sex}_sn_lg', P('teal', 0.04, [B('bottom', 0.0, 0.045, 'solid', 'silver')], fabric=WOOL))
        + hinged_tassets(f'etn_{sex}_sn_ts', _p_metal('silver', 'bronze', 'metal.steel'),
                         trim_paint=_p_metal('bronze', 'soot'), lames=4, ease=0.022), legged=True)
    add(f'etn_{sex}_heir_sentinel_cyberboots', 'Sentinel Verdigris & Silver Greave-Boots', 'feet',
        _etn_greave_boots(f'etn_{sex}_sn', P('soot', 0.06),
                          _p_metal('silver', 'bronze', 'metal.steel'),
                          _p_metal('verdigris', 'bronze', 'metal.bronze')))

    # 7. `heir_stalker` — Sanctum Gunmetal Veil-Stalker (100% crimson/maroon purged!)
    add(f'etn_{sex}_heir_stalker_helm', 'Sanctum Gunmetal Veil-Stalker Casque', 'head',
        _stepped_pier_crown(f'etn_{sex}_sk_pr', 2, _p_metal('bronze', 'etn_gunmetal'),
                            _p_metal('etn_gunmetal', 'bronze', 'metal.iron'), pier_h=0.072,
                            skull_paint=_p_metal('etn_gunmetal', 'celadon', 'metal.iron'), f_low=-0.12)
        + _closed_eye_mask(f'etn_{sex}_sk_mk', _p_metal('silver', 'etn_gunmetal', 'metal.steel'),
                           _p_metal('bronze', 'soot'), ease=0.018, cyan_seam=True),
        covers_hair=True, covers_face=True)
    add(f'etn_{sex}_heir_stalker_armor', 'Sanctum Gunmetal & Celadon Stalker Brigandine', 'torso',
        _armored_cuirass_parts(f'etn_{sex}_sk_tr',
                               _p_metal('etn_gunmetal', 'celadon', 'metal.iron'),
                               P('charcoal', 0.04, [B('bottom', 0.0, 0.030, 'solid', 'celadon')], fabric='cloth.quilted.diamond'),
                               P('charcoal', 0.04, [B('bottom', 0.0, 0.045, 'etn_circuit_maze:6', 'celadon', 'soot')], fabric=WOOL),
                               _p_metal('etn_gunmetal', 'bronze', 'metal.iron'),
                               _p_metal('bronze', 'soot'),
                               style='cyber_plate', lames=2))
    add(f'etn_{sex}_heir_stalker_gauntlets', 'Veil-Stalker Charcoal & Celadon Gauntlets', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_sk_gl', _p_metal('etn_gunmetal', 'bronze', 'metal.iron'),
                           P('charcoal', 0.04, [B('top', 0.0, 0.025, 'solid', 'celadon')]), f0=0.38,
                           couter_paint=_p_metal('bronze', 'soot')))
    add(f'etn_{sex}_heir_stalker_breeches', 'Veil-Stalker Quilted Charcoal Breeches', 'legs',
        _etn_trousers(f'etn_{sex}_sk_lg', P('charcoal', 0.04, [B('bottom', 0.0, 0.035, 'solid', 'celadon')], fabric='cloth.quilted.diamond')),
        legged=True)
    add(f'etn_{sex}_heir_stalker_greaves', 'Veil-Stalker Gunmetal & Bronze Greaves', 'feet',
        _etn_greave_boots(f'etn_{sex}_sk', P('soot', 0.06),
                          _p_metal('etn_gunmetal', 'bronze', 'metal.iron'),
                          _p_metal('bronze', 'soot'), cuff_paint=P('cybercyan', 0.02)))

    # =======================================================================================================
    # PILLAR II — THE SIX MINISTRIES, CENSORATE & PAPER BUREAUCRACY (6 TIERS)
    # =======================================================================================================

    # 8. `minister` — Grand Chancellor / Arch-Minister (Rank 1-2 gold circuit-maze:9)
    add(f'etn_{sex}_minister_halo', 'Grand Chancellor Stepped Diadem & Oculus Ring', 'head',
        _stepped_pier_crown(f'etn_{sex}_mn_cr', 5, _p_metal('soot', 'gold'),
                            _p_metal('gold', 'soot', 'metal.gold'), pier_h=0.082,
                            skull_paint=P('soot', 0.04, fabric='cloth.silk'), f_low=-0.10),
        covers_hair=True, covers_face=False)
    mn_torso = _bufu_robe_parts(
        f'etn_{sex}_mn_rb', _p_bufu('soot', 'gold', 9),
        _p_ancestors('gold', 'soot'), _p_metal('bronze', 'gold'),
        _p_bufu('soot', 'gold', 9), _p_metal('gold', 'soot', 'metal.gold'), z_bot_off=0.05,
    )
    add(f'etn_{sex}_minister_robe', 'Grand Chancellor Soot & Gold Circuit-Maze:9 Robe', 'torso', mn_torso)
    add(f'etn_{sex}_minister_cuffs', 'Grand Chancellor Gold-Fret Silk Cuffs', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_mn_gl', _p_bufu('soot', 'gold', 9),
                           P('soot', 0.04, fabric='cloth.silk'),
                           ring_paint=_p_metal('gold', 'soot', 'metal.gold')))
    add(f'etn_{sex}_minister_seal_cape', 'Grand Chancellor Stiffened Seal-Stole', 'back',
        _dorsal_pack(f'etn_{sex}_mn_bk', _p_bufu('soot', 'celadon', 9),
                     _p_metal('gold', 'soot', 'metal.gold'), P('soot', 0.04, fabric='cloth.silk'),
                     style='docket', host_torso=mn_torso))

    # 9. `censor` — Censorate Inspector-General (open stepped diadem + dark examiner spectacles)
    a_c, b_c, up_c, bk_c, lf_c, f_ns, f_ey, f_br, f_cr, x_ey = head_landmarks_exact()
    fwd_c = -bk_c
    rgt_c = -lf_c
    z_eye_c = float(a_c[2]) + f_ey * (float(b_c[2]) - float(a_c[2]))
    hc_eye_c = a_c + up_c * (z_eye_c - float(a_c[2]))
    d_nose_c = first_hit(hc_eye_c, fwd_c, 0.25) or 0.095
    p_bridge_c = hc_eye_c + fwd_c * (float(d_nose_c) + 0.012)
    spec_parts = _stepped_pier_crown(f'etn_{sex}_cn_cr', 3, _p_metal('soot', 'gold'),
                                     _p_metal('gold', 'soot', 'metal.gold'), ease=0.0070, f0=0.63, f1=0.73, pier_h=0.068)
    ring_mid_c = spec_parts[0].P[len(spec_parts[0].P) // 2]
    for sgn, tag in ((-1.0, 'l'), (1.0, 'r')):
        p_lens_c = p_bridge_c + rgt_c * (sgn * x_ey * 0.94) - fwd_c * 0.002
        spec_parts.append(rosette(f'etn_{sex}_cn_lens_{tag}', p_lens_c, fwd_c, rgt_c, 0.015,
                                  P('soot', 0.02, [B('top', 0.0, 0.015, 'solid', 'gold')]),
                                  n=12, thick=0.005, rigid_joint='Head'))
        p_t_c, out_t_c = _ring_pt_along(ring_mid_c, rgt_c * (sgn * 0.92) + fwd_c * 0.35)
        p_outer_c = p_bridge_c + rgt_c * (sgn * (x_ey * 0.94 + 0.013)) - fwd_c * 0.002
        p_mid_c = 0.5 * (p_outer_c + p_t_c) + rgt_c * (sgn * 0.005) + up_c * 0.003
        spec_parts.append(tube(f'etn_{sex}_cn_arm_{tag}', [p_outer_c, p_mid_c, p_t_c + out_t_c * 0.001],
                               0.0026, _p_metal('gold', 'soot', 'metal.gold'), n=6, rigid_joint='Head'))
    spec_parts.append(tube(f'etn_{sex}_cn_bridge',
                           [p_bridge_c - rgt_c * 0.016, p_bridge_c, p_bridge_c + rgt_c * 0.016],
                           0.0028, _p_metal('gold', 'soot', 'metal.gold'), n=6, rigid_joint='Head'))
    add(f'etn_{sex}_censor_crown', 'Censorate Headband & Dark Examiner Spectacles', 'head',
        spec_parts, covers_hair=False, covers_face=False)
    cn_torso = _bufu_robe_parts(
        f'etn_{sex}_cn_rb', _p_bufu('soot', 'white', 7),
        _p_bufu('soot', 'gold', 7), _p_metal('soot', 'white'),
        _p_bufu('charcoal', 'white', 7), _p_metal('iron', 'gold', 'metal.iron'), z_bot_off=0.06,
    )
    add(f'etn_{sex}_censor_robe', 'Censorate Soot & White/Gold Circuit-Maze:7 Robe', 'torso', cn_torso)
    add(f'etn_{sex}_censor_gloves', 'Censorate Ink-Black Inspection Gloves', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_cn_gl', leathery(P('soot', 0.05)), leathery(P('soot', 0.04)),
                           ring_paint=_p_metal('gold', 'soot', 'metal.gold')))
    add(f'etn_{sex}_censor_ledger_case', 'Censorate Bronze-Bound Dossier Case', 'back',
        _dorsal_pack(f'etn_{sex}_cn_bk', P('soot', 0.04, [B('top', 0.0, 0.025, 'solid', 'gold')]),
                     _p_metal('bronze', 'soot'), leathery(P('soot', 0.05)),
                     style='docket', host_torso=cn_torso))

    # 10. `clock_auditor` — Anker-Clock Time-Auditor (verdigris copper, occipital skullcap + Deco biretta)
    add(f'etn_{sex}_clock_mitre', 'Anker-Clock Copper-Ribbed Deco Biretta', 'head',
        [_etn_skullcap_crown(f'etn_{sex}_ck_sk', P('charcoal', 0.04, fabric=WOOL), f_brow=0.61, f_low=-0.10, ease=0.018),
         crown_band(f'etn_{sex}_ck_bd', _p_metal('verdigris', 'bronze', 'metal.bronze.verdigris'), f0=0.61, f1=0.73, ease=0.021),
         tower_hat(f'etn_{sex}_ck_tw', 0.125,
                   lambda s: (1.0 - 0.14 * s) if s < 0.52 else (0.78 - 0.12 * (s - 0.52)),
                   _p_metal('charcoal', 'bronze'), f=0.72, ease=0.018, rows=8, n=12)],
        covers_hair=True, covers_face=False)
    ck_torso = _bufu_robe_parts(
        f'etn_{sex}_ck_rb',
        P('charcoal', 0.04, [B('bottom', 0.0, 0.050, 'etn_circuit_maze:6', 'white', 'charcoal'),
                             B('top', 0.0, 0.025, 'solid', 'verdigris')], fabric=WOOL),
        _p_tracery('etn_alabaster', 'bronze'),
        _p_metal('verdigris', 'bronze', 'metal.bronze.verdigris'),
        P('charcoal', 0.04, [B('bottom', 0.0, 0.030, 'solid', 'verdigris')], fabric=WOOL),
        _p_metal('bronze', 'soot'), z_bot_off=0.07,
    )
    add(f'etn_{sex}_clock_cassock', 'Anker-Clock Charcoal & Verdigris Official Cassock', 'torso', ck_torso)
    add(f'etn_{sex}_clock_cuffs', 'Anker-Clock Calibrated Vernier Bronze Cuffs', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_ck_gl', _p_metal('bronze', 'verdigris'), P('charcoal', 0.04, fabric=WOOL)))
    add(f'etn_{sex}_clock_chime_rig', 'Anker-Clock Automaton Escapement & Bell Rig', 'back',
        _dorsal_pack(f'etn_{sex}_ck_bk', _p_metal('verdigris', 'bronze', 'metal.bronze.verdigris'),
                     _p_metal('brass', 'soot'), leathery(P('charcoal', 0.05)),
                     style='chime', host_torso=ck_torso))

    # 11. `tube_runner` — Pneumatic-Tube Dispatch Runner (Rank 8-9)
    add(f'etn_{sex}_runner_cap', 'Pneumatic-Tube Deco Visor-Cap', 'head',
        [_etn_skullcap_crown(f'etn_{sex}_tr_cr',
                             P('charcoal', 0.04, [B('bottom', 0.0, 0.035, 'solid', 'celadon')], fabric=WOOL),
                             f_brow=0.61, f_low=-0.10, high=1.14, ease=0.019),
         brim(f'etn_{sex}_tr_br', 0.62, 0.046, _p_metal('bronze', 'charcoal'), ease=0.019, droop=0.008)],
        covers_hair=True, covers_face=False)
    tr_torso = _coat_or_tunic_parts(
        f'etn_{sex}_tr_tn',
        P('charcoal', 0.04, [B('bottom', 0.0, 0.045, 'etn_circuit_maze:2', 'white', 'charcoal'),
                             B('top', 0.0, 0.024, 'solid', 'celadon')], fabric=WOOL),
        P('charcoal', 0.04, [B('bottom', 0.0, 0.025, 'solid', 'celadon')], fabric=WOOL),
        leathery(P('soot', 0.05, [B('top', 0.0, 0.018, 'solid', 'bronze')])),
        short_hip=False, collar_paint=P('celadon', 0.04),
        bandolier_paint=_p_metal('bronze', 'charcoal'),
    )
    add(f'etn_{sex}_runner_tunic', 'Pneumatic-Tube Courier Tunic & Capsule Bandolier', 'torso', tr_torso)
    add(f'etn_{sex}_runner_gloves', 'Courier Padded Pipe-Valve Gloves', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_tr_gl', leathery(P('etn_buffbrick', 0.06)), leathery(P('charcoal', 0.05))))
    add(f'etn_{sex}_back_tube_manifold', 'Triple Bronze Pneumatic Dispatch Manifold', 'back',
        _dorsal_pack(f'etn_{sex}_tr_bk', _p_metal('bronze', 'soot'), P('celadon', 0.03),
                     leathery(P('charcoal', 0.05)), style='tubes', host_torso=tr_torso))
    add(f'etn_{sex}_runner_breeches', 'Courier Charcoal & Celadon-Puttee Breeches', 'legs',
        _etn_trousers(f'etn_{sex}_tr_lg', P('charcoal', 0.04, [B('bottom', 0.0, 0.075, 'solid', 'celadon')], fabric=WOOL)),
        legged=True)
    add(f'etn_{sex}_runner_boots', 'Courier Canal-Stair Boots', 'feet',
        boots(f'etn_{sex}_tr_ft', P('soot', 0.08),
              leathery(P('charcoal', 0.05, [B('top', 0.0, 0.025, 'solid', 'celadon')])),
              top=0.42, ease_top=0.010))

    # 12. `prefect` — Examined Circuit Prefect (occipital silk guan cap + Rank 5 maze robe)
    add(f'etn_{sex}_prefect_cap', 'Examined Circuit Prefect Guan Topknot Crown', 'head',
        _stepped_pier_crown(f'etn_{sex}_pf_cr', 3,
                            P('soot', 0.04, [B('top', 0.0, 0.020, 'solid', 'gold')], fabric='cloth.silk'),
                            _p_metal('gold', 'soot', 'metal.gold'), pier_h=0.075,
                            skull_paint=P('soot', 0.04, fabric='cloth.silk'), f_low=-0.10),
        covers_hair=True, covers_face=False)
    add(f'etn_{sex}_prefect_robe', 'Circuit Prefect Charcoal & Deepsea Maze:5 Robe', 'torso',
        _bufu_robe_parts(
            f'etn_{sex}_pf_rb',
            P('charcoal', 0.04, [B('bottom', 0.0, 0.055, 'etn_circuit_maze:5', 'gold', 'deepsea'),
                                 B('top', 0.0, 0.028, 'solid', 'celadon')],
              [PN(0.0, 1.0, 'eternian_icons', 'celadon', 'charcoal', 0.16)], fabric='cloth.silk'),
            _p_bufu('deepsea', 'gold', 5),
            P('deepsea', 0.04, [B('bottom', 0.0, 0.025, 'solid', 'gold')], fabric='cloth.silk'),
            P('deepsea', 0.04, [B('bottom', 0.0, 0.035, 'solid', 'gold')], fabric='cloth.silk'),
            _p_metal('gold', 'deepsea', 'metal.gold'), z_bot_off=0.06,
        ))
    add(f'etn_{sex}_prefect_cuffs', 'Circuit Prefect Teal & Gold Cuffs', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_pf_gl',
                           P('deepsea', 0.04, [B('top', 0.0, 0.022, 'solid', 'gold')], fabric='cloth.silk'),
                           P('charcoal', 0.04, fabric='cloth.silk')))

    # 13. `archivist` — Block-Print & Census Grand Archivist (soot/cream/celadon/gold, zero red)
    _, _, up_ar, _, _, _, _, _, _, b_ar = _head_basis()
    ar_skull = _etn_skullcap_crown(f'etn_{sex}_ar_cr', P('soot', 0.04, fabric='cloth.silk'),
                                   f_brow=0.61, f_low=-0.12, high=1.14, ease=0.018)
    top_ar = _host_anchor(ar_skull, b_ar + up_ar * 0.030)
    add(f'etn_{sex}_archivist_hat', 'Grand Archivist Soot Mortarboard & Porcelain Mask', 'head',
        [ar_skull,
         blob(f'etn_{sex}_ar_mb', top_ar + up_ar * 0.004, (0.24, 0.24, 0.026),
              _p_bufu('soot', 'gold', 4), n=8, rows=4, out=up_ar, rigid_joint='Head')]
        + _closed_eye_mask(f'etn_{sex}_ar_mk',
                           P('porcelain', 0.02, [], [PN(0.0, 1.0, 'eternian_icons', 'soot', 'porcelain', 0.14)]),
                           _p_metal('gold', 'soot', 'metal.gold'), ease=0.017),
        covers_hair=True, covers_face=True)
    ar_torso = _bufu_robe_parts(
        f'etn_{sex}_ar_rb',
        P('soot', 0.04, [B('bottom', 0.0, 0.060, 'etn_circuit_maze:4', 'gold', 'soot')],
          [PN(0.0, 1.0, 'eternian_icons', 'cream', 'soot', 0.16)], fabric='cloth.silk'),
        _p_bufu('soot', 'gold', 4),
        P('cream', 0.04, [B('bottom', 0.0, 0.025, 'solid', 'celadon')], fabric=COTTON),
        P('cream', 0.04, [B('bottom', 0.0, 0.035, 'solid', 'soot')], fabric=COTTON),
        P('celadon', 0.04, [B('top', 0.0, 0.020, 'solid', 'gold')], fabric='cloth.silk'), z_bot_off=0.05,
    )
    add(f'etn_{sex}_archivist_robe', 'Grand Archivist Soot & Mulberry-Paper Court Robe', 'torso', ar_torso)
    add(f'etn_{sex}_archivist_cuffs', 'Grand Archivist Charcoal Linen Cuffs', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_ar_gl', P('charcoal', 0.05, fabric=COTTON), P('cream', 0.05, fabric=COTTON)))
    add(f'etn_{sex}_archivist_docket_rack', 'Archivist Camphorwood Census Ledger Rack', 'back',
        _dorsal_pack(f'etn_{sex}_ar_bk',
                     P('cream', 0.05, [], [PN(0.0, 1.0, 'eternian_icons', 'soot', 'cream', 0.14)], fabric=COTTON),
                     _p_metal('bronze', 'soot'), leathery(P('soot', 0.05)),
                     style='docket', host_torso=ar_torso))

    # =======================================================================================================
    # PILLAR III — MILITARY, VALLEY QUARANTINE & FRONTIER ARMIES (5 TIERS)
    # =======================================================================================================

    # 14. `warden` — Sanctum Porcelain-and-Bronze Cuirassier (9-fin Deco fan-mitre, celadon crackle)
    _, fwd_wd, rgt_wd, up_wd, _, _, _, _, _, b_wd = _head_basis()
    wd_bowl = _etn_skullcap_crown(f'etn_{sex}_wd_cr', _p_celadon_porcelain('celadon', 'bronze'),
                                  f_brow=0.61, f_low=-0.12, high=1.14, ease=0.019)
    wd_crown = _host_anchor(wd_bowl, b_wd + up_wd * 0.030)
    add(f'etn_{sex}_head_porcelain_fan_helm', 'Sanctum 9-Fin Celadon Porcelain Fan-Helm', 'head',
        [wd_bowl,
         blob(f'etn_{sex}_wd_fbox', wd_crown + up_wd * 0.004, (0.050, 0.028, 0.022),
              _p_metal('bronze', 'gold'), out=fwd_wd, rigid_joint='Head'),
         fan(f'etn_{sex}_wd_fan', r0=0.010, r1=0.105, spread=2.25,
             paint=_p_celadon_porcelain('celadon', 'gold'),
             rows=7, cols=15, tilt=0.06, back=0.0, curl=0.02, stiff=0.85,
             center=wd_crown + up_wd * 0.008, up_vec=up_wd, side_vec=rgt_wd, rigid_joint='Head')]
        + _closed_eye_mask(f'etn_{sex}_wd_mk', P('porcelain', 0.02, fabric='cloth.plain'),
                           _p_metal('bronze', 'soot'), ease=0.018),
        covers_hair=True, covers_face=True)
    add(f'etn_{sex}_warden_cuirass', 'Sanctum Celadon-Crackle Porcelain & Bronze Cuirass', 'torso',
        _armored_cuirass_parts(f'etn_{sex}_wd_tr', _p_celadon_porcelain('celadon', 'bronze'),
                               P('charcoal', 0.04, [B('bottom', 0.0, 0.035, 'solid', 'celadon')], fabric=WOOL),
                               _p_celadon_porcelain('celadon', 'bronze'),
                               _p_celadon_porcelain('porcelain', 'bronze'),
                               _p_metal('bronze', 'gold'),
                               style='gothic', lames=3))
    add(f'etn_{sex}_warden_gauntlets', 'Sanctum Bronze & Porcelain Plate Gauntlets', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_wd_gl', _p_celadon_porcelain('celadon', 'bronze'),
                           _p_metal('bronze', 'soot'), f0=0.38,
                           couter_paint=_p_metal('bronze', 'gold')))
    add(f'etn_{sex}_warden_greaves', 'Sanctum Celadon-Crackle Porcelain Greaves', 'feet',
        _etn_greave_boots(f'etn_{sex}_wd', P('soot', 0.06),
                          _p_celadon_porcelain('celadon', 'bronze'), _p_metal('bronze', 'gold')))

    # 15. `valley_warden` — Valley-Cordon Anti-Taint Warden (alabaster lancet hazard plate)
    add(f'etn_{sex}_head_valley_lancet_helm', 'Valley-Cordon Alabaster-Lancet Hazard Helm', 'head',
        [_etn_skullcap_crown(f'etn_{sex}_vw_cr', _p_metal('bronze', 'slate'), f_brow=0.61, f_low=-0.12, ease=0.019),
         sculpted_faceplate(f'etn_{sex}_vw_fc', _p_tracery('etn_alabaster', 'bronze'),
                            f_top=0.72, f_bot=-0.08, ease=0.018, span=0.48, rows=15, cols=25,
                            jaw_narrow=0.18, chin_relief=0.013)],
        covers_hair=True, covers_face=True)
    vw_torso = _armored_cuirass_parts(
        f'etn_{sex}_vw_tr', _p_tracery('etn_alabaster', 'bronze'),
        P('slate', 0.05, [B('bottom', 0.0, 0.030, 'solid', 'bronze')], fabric='cloth.lead.oiled'),
        P('slate', 0.05, [B('bottom', 0.0, 0.045, 'solid', 'bronze')], fabric='cloth.lead.oiled'),
        _p_metal('bronze', 'verdigris'),
        _p_metal('iron', 'bronze', 'metal.iron'),
        style='laminar', lames=3,
    )
    add(f'etn_{sex}_valley_cuirass', 'Valley-Cordon Lead-Canvas & Alabaster Containment Cuirass', 'torso', vw_torso)
    add(f'etn_{sex}_valley_gauntlets', 'Valley-Cordon Lead-Lined Bronze Gauntlets', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_vw_gl', _p_metal('bronze', 'slate'),
                           P('slate', 0.05, fabric='cloth.lead.oiled'), f0=0.38,
                           couter_paint=_p_metal('iron', 'bronze', 'metal.iron')))
    add(f'etn_{sex}_valley_assay_pack', 'Valley-Cordon Taint Assay & Lead Strongbox', 'back',
        _dorsal_pack(f'etn_{sex}_vw_bk',
                     P('slate', 0.04, [B('top', 0.0, 0.030, 'solid', 'bronze')], fabric='cloth.lead.oiled'),
                     _p_metal('verdigris', 'bronze', 'metal.bronze'),
                     leathery(P('soot', 0.05)), style='docket', host_torso=vw_torso))
    add(f'etn_{sex}_valley_trousers', 'Valley-Cordon Oiled Lead-Canvas Trousers', 'legs',
        _etn_trousers(f'etn_{sex}_vw_lg', P('slate', 0.05, [B('bottom', 0.0, 0.040, 'solid', 'bronze')], fabric='cloth.lead.oiled')),
        legged=True)
    add(f'etn_{sex}_valley_boots', 'Valley-Cordon Bronze-Shod Mountain Boots', 'feet',
        _etn_greave_boots(f'etn_{sex}_vw', _p_metal('bronze', 'soot'),
                          _p_metal('bronze', 'soot'), _p_metal('iron', 'bronze', 'metal.iron')))

    # 16. `hayrant_soldier` — Outer-Wall Hayrant Yeti-Watch Soldier (quilted white + silver + Ainu fret)
    add(f'etn_{sex}_hayrant_helm', 'Hayrant Hexagonal-Cone Silver Mountain Sallet', 'head',
        [_etn_skullcap_crown(f'etn_{sex}_hs_cr', _p_metal('silver', 'soot', 'metal.iron'),
                             f_brow=0.61, f_low=-0.10, high=1.14, ease=0.019),
         conical_hat(f'etn_{sex}_hs_cn', _p_metal('silver', 'slateblue', 'metal.iron'),
                     f_base=0.62, f_top=1.20, r_base=0.146, r_top=0.018, rows=8, n=12)],
        covers_hair=True, covers_face=False)
    hs_torso = _coat_or_tunic_parts(
        f'etn_{sex}_hs_bg', _p_hayrant_quilt('white', 'silver', 'soot'),
        _p_hayrant_quilt('white', 'white', 'slateblue'),
        P('slateblue', 0.04, [B('top', 0.0, 0.025, 'etn_hayrant_ainu_fret', 'white', 'soot')], fabric=WOOL),
        short_hip=False, ease=0.024, flare=0.075,
        collar_paint=_p_metal('silver', 'soot', 'metal.iron'),
    )
    add(f'etn_{sex}_hayrant_brigandine', 'Hayrant Quilted White & Silver Yeti-Watch Brigandine', 'torso', hs_torso)
    add(f'etn_{sex}_hayrant_mitts', 'Hayrant Silver-Splinted Fleece Mitts', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_hs_gl', _p_metal('silver', 'slateblue', 'metal.iron'),
                           P('white', 0.05, fabric='fur.wolf')))
    add(f'etn_{sex}_hayrant_quiver_pack', 'Hayrant Repeating-Bolt Quiver & Snowshoes', 'back',
        _dorsal_pack(f'etn_{sex}_hs_bk',
                     P('soot', 0.04, [B('top', 0.0, 0.040, 'etn_hayrant_ainu_fret', 'silver', 'soot')]),
                     P('oat', 0.05, fabric=COTTON), leathery(P('soot', 0.05)),
                     style='quiver', host_torso=hs_torso))
    add(f'etn_{sex}_hayrant_trousers', 'Hayrant Quilted White & Slate-Indigo Trousers', 'legs',
        _etn_trousers(f'etn_{sex}_hs_lg',
                      P('white', 0.04, [B('bottom', 0.0, 0.055, 'etn_hayrant_ainu_fret', 'white', 'slateblue')],
                        fabric='cloth.quilted.diamond')),
        legged=True)
    add(f'etn_{sex}_hayrant_boots', 'Hayrant Silver-Cramponed Alpine Boots', 'feet',
        boots(f'etn_{sex}_hs_ft', _p_metal('silver', 'soot', 'metal.iron'),
              P('white', 0.05, [B('top', 0.0, 0.030, 'etn_hayrant_ainu_fret', 'white', 'soot')], fabric='cloth.felt.boiled'),
              top=0.52, ease_top=0.010))

    # 17. `farport_guard` — Farport Factory-Quarter Customs Guard (oiled kelp + steel/verdigris morion)
    fg_bowl = _etn_skullcap_crown(f'etn_{sex}_fg_cr', _p_metal('steel', 'verdigris', 'metal.steel'),
                                  f_brow=0.61, f_low=-0.10, high=1.14, ease=0.019)
    fg_brim = brim(f'etn_{sex}_fg_br', 0.62, 0.064, _p_metal('steel', 'gold', 'metal.steel'),
                   ease=0.019, lift=0.016, droop=0.0)
    _, _, fg_up, _, _ = head_frame()
    _br_rows, _br_n = fg_brim.P.shape[:2]
    _br_angs = np.linspace(0.0, 2.0 * math.pi, _br_n, endpoint=False)
    for _rk in range(_br_rows):
        _s = _rk / float(max(_br_rows - 1, 1))
        for _rj, _an in enumerate(_br_angs):
            _sweep = (0.024 * (math.cos(_an) ** 2) - 0.005 * (math.sin(_an) ** 2)) * (_s ** 1.35)
            fg_brim.P[_rk, _rj] += fg_up * _sweep
    fg_crest = crest(f'etn_{sex}_fg_cs', 0.066, _p_metal('bronze', 'steel', 'metal.bronze'),
                     a0=-0.48, a1=0.78, base_ease=0.019, host_part=fg_bowl)
    add(f'etn_{sex}_farport_morion', 'Farport Wide-Guttered Verdigris Morion', 'head',
        [fg_bowl, fg_brim, fg_crest],
        covers_hair=True, covers_face=False)
    fg_torso = _coat_or_tunic_parts(
        f'etn_{sex}_fg_bg', _p_kelp_leather('etn_kelp', 'verdigris'),
        _p_kelp_leather('etn_kelp', 'celadon'),
        P('celadon', 0.04, [B('top', 0.0, 0.022, 'solid', 'silver')], fabric='cloth.silk'),
        short_hip=False, ease=0.023, flare=0.075,
        collar_paint=_p_metal('verdigris', 'soot', 'metal.bronze.verdigris'),
        tabard_paint=_p_ancestors('gold', 'soot'),
    )
    add(f'etn_{sex}_farport_brigandine', 'Farport Oiled Kelp-Leather Customs Brigandine', 'torso', fg_torso)
    add(f'etn_{sex}_farport_bracers', 'Farport Verdigris-Bronze & Kelp Vambraces', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_fg_gl', _p_metal('verdigris', 'soot', 'metal.bronze'),
                           _p_kelp_leather('etn_kelp', 'bronze'), f0=0.40))
    add(f'etn_{sex}_farport_lantern_pack', 'Farport Shuttered Harbour Storm-Lantern Pack', 'back',
        _dorsal_pack(f'etn_{sex}_fg_bk', _p_kelp_leather('etn_kelp', 'etn_corallime'),
                     _p_metal('verdigris', 'bronze', 'metal.bronze.verdigris'),
                     _p_kelp_leather('etn_kelp', 'bronze'), style='lantern', host_torso=fg_torso))
    add(f'etn_{sex}_farport_breeches', 'Farport Waxed Charcoal Rain-Breeches', 'legs',
        _etn_trousers(f'etn_{sex}_fg_lg', _p_kelp_leather('charcoal', 'etn_kelp')), legged=True)
    add(f'etn_{sex}_farport_boots', 'Farport Oiled Kelp-Leather Cliff-Quay Boots', 'feet',
        boots(f'etn_{sex}_fg_ft', P('soot', 0.08), _p_kelp_leather('etn_kelp', 'verdigris'),
              top=0.54, ease_top=0.010))

    # 18. `canal_gendarme` — Canal-Town Lock & Highway Gendarme
    add(f'etn_{sex}_gendarme_cabasset', 'Canal Gendarme Fluted Bronze Cabasset', 'head',
        [_etn_skullcap_crown(f'etn_{sex}_cg_cr', _p_metal('bronze', 'charcoal'),
                             f_brow=0.61, f_low=-0.10, high=1.14, ease=0.019),
         brim(f'etn_{sex}_cg_br', 0.62, 0.046, _p_metal('charcoal', 'bronze'), ease=0.019, droop=0.010)],
        covers_hair=True, covers_face=False)
    cg_torso = _coat_or_tunic_parts(
        f'etn_{sex}_cg_ct',
        P('charcoal', 0.04, [B('bottom', 0.0, 0.050, 'etn_pattern_block', 'etn_buffbrick', 'charcoal')],
          [PN(0.0, 1.0, 'diamond_quilt', 'bronze', 'charcoal', 0.14)], fabric='cloth.quilted.diamond'),
        P('etn_buffbrick', 0.05, [B('bottom', 0.0, 0.030, 'solid', 'charcoal')], fabric=WOOL),
        leathery(P('soot', 0.05, [B('top', 0.0, 0.018, 'solid', 'bronze')])),
        short_hip=False, ease=0.023, flare=0.075,
        collar_paint=_p_metal('bronze', 'charcoal'),
        tabard_paint=P('etn_etgreen', 0.04, [B('bottom', 0.0, 0.035, 'solid', 'gold')], fabric=WOOL),
    )
    add(f'etn_{sex}_gendarme_coat', 'Canal Gendarme Buffbrick & Charcoal Brigandine Coat', 'torso', cg_torso)
    add(f'etn_{sex}_gendarme_vambraces', 'Canal Gendarme Buff-Leather & Bronze Vambraces', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_cg_gl', _p_metal('bronze', 'etn_buffbrick'),
                           leathery(P('etn_buffbrick', 0.06)), f0=0.40))
    add(f'etn_{sex}_gendarme_pavise_rig', 'Canal Gendarme Watch-Lantern & Docket Rig', 'back',
        _dorsal_pack(f'etn_{sex}_cg_bk', leathery(P('charcoal', 0.05)),
                     _p_metal('bronze', 'etn_etgreen'), leathery(P('etn_buffbrick', 0.06)),
                     style='lantern', host_torso=cg_torso))
    add(f'etn_{sex}_gendarme_boots', 'Canal Gendarme Hobnailed Towpath Boots', 'feet',
        boots(f'etn_{sex}_cg_ft', P('soot', 0.08),
              leathery(P('charcoal', 0.05, [B('top', 0.0, 0.035, 'solid', 'celadon')])),
              top=0.48, ease_top=0.013))

    # =======================================================================================================
    # PILLAR IV — REGIONAL COMMONS, KILN GUILDS & FARSIDE COAST (7 TIERS)
    # =======================================================================================================

    # 19. `canal_citizen` — Canal-Town Bargeman & Lowland Citizen (base crowd 30%)
    add(f'etn_{sex}_canal_hat', 'Canal-Town Hexagonal Woven-Reed Hat', 'head',
        [_etn_skullcap_crown(f'etn_{sex}_cc_sk', P('cotton', 0.05, fabric=COTTON),
                             f_brow=0.61, f_low=-0.10, high=1.13, ease=0.018),
         conical_hat(f'etn_{sex}_cc_ht',
                     P('etn_buffbrick', 0.05, [B('bottom', 0.0, 0.045, 'solid', 'celadon')], fabric='straw.reed.plaited'),
                     f_base=0.62, f_top=1.18, r_base=0.235, r_top=0.016, rows=8, n=12)],
        covers_hair=True, covers_face=False)
    cc_torso = _coat_or_tunic_parts(
        f'etn_{sex}_cc_tn', _p_pattern_block('cotton', 'etn_buffbrick', 'celadon'),
        P('cotton', 0.05, [B('bottom', 0.0, 0.025, 'solid', 'etn_buffbrick')], fabric=COTTON),
        P('celadon', 0.04, [B('top', 0.0, 0.018, 'solid', 'etn_buffbrick')], fabric=COTTON),
        short_hip=True, collar_paint=P('etn_buffbrick', 0.05, fabric=COTTON),
    )
    add(f'etn_{sex}_canal_tunic', 'Canal-Town Sunboll-Cotton & Pattern-Block Tunic', 'torso', cc_torso)
    add(f'etn_{sex}_canal_creel', 'Canal-Town Woven Reed Towpath Creel', 'back',
        _dorsal_pack(f'etn_{sex}_cc_bk', P('etn_buffbrick', 0.05, fabric='straw.reed.plaited'),
                     P('oat', 0.05, fabric=COTTON), P('celadon', 0.05, fabric=COTTON),
                     style='creel', host_torso=cc_torso))
    add(f'etn_{sex}_canal_trousers', 'Canal-Town Slate-Blue Barge Trousers', 'legs',
        _etn_trousers(f'etn_{sex}_cc_lg',
                      P('etn_shutter', 0.05, [B('bottom', 0.0, 0.030, 'solid', 'cotton')], fabric=COTTON),
                      cuff=core.ANKLE + 0.045),
        legged=True)
    add(f'etn_{sex}_canal_sandals', 'Canal-Town Plaited-Reed Quay Sandals', 'feet',
        sandal(f'etn_{sex}_cc_ft', P('etn_buffbrick', 0.06, fabric='straw.reed.plaited'),
               leathery(P('umber', 0.06)), laces=2))

    # 20. `kiln_master` — Celadon & Porcelain Kiln-Master (`Lux`)
    add(f'etn_{sex}_kiln_cap', 'Lux Kaolin-Linen Kiln Cap & Heat Visor', 'head',
        [_etn_skullcap_crown(f'etn_{sex}_km_cr',
                             P('porcelain', 0.04, [B('bottom', 0.0, 0.035, 'solid', 'celadon')], fabric=COTTON),
                             f_brow=0.61, f_low=-0.10, high=1.14, ease=0.019),
         brim(f'etn_{sex}_km_br', 0.62, 0.044, P('etn_alabaster', 0.04), ease=0.019, droop=0.008)],
        covers_hair=True, covers_face=False)
    km_torso = _coat_or_tunic_parts(
        f'etn_{sex}_km_ap',
        P('porcelain', 0.05, [B('bottom', 0.0, 0.045, 'etn_celadon_crackle', 'bronze', 'celadon')], fabric=COTTON),
        P('porcelain', 0.05, fabric=COTTON),
        leathery(P('umber', 0.06)),
        short_hip=False,
        apron_paint=leathery(P('etn_buffbrick', 0.06, [B('bottom', 0.0, 0.040, 'etn_celadon_crackle', 'bronze', 'celadon')])),
    )
    add(f'etn_{sex}_kiln_apron', 'Lux Kiln-Master Linen Shan & Muffle Apron', 'torso', km_torso)
    add(f'etn_{sex}_kiln_mitts', 'Kiln-Master Quilted Clay-Leather Mitts', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_km_gl', leathery(P('etn_buffbrick', 0.06)),
                           P('ash', 0.05, fabric='cloth.quilted.diamond')))
    add(f'etn_{sex}_kiln_jar_frame', 'Kiln-Master Celadon Crackle Vase Frame', 'back',
        _dorsal_pack(f'etn_{sex}_km_bk', _p_celadon_porcelain('celadon', 'porcelain'),
                     P('bamboo', 0.05, fabric='straw.reed.plaited'), leathery(P('etn_buffbrick', 0.06)),
                     style='jars', host_torso=km_torso))
    add(f'etn_{sex}_common_shoes', 'Kiln-Master Wooden-Soled Ash Clogs', 'feet',
        boots(f'etn_{sex}_km_ft', P('umber', 0.08), leathery(P('charcoal', 0.06)), top=0.34, ease_top=0.010))

    # 21. `wine_lacquer_factor` — Tone Champagne Cellarman & Urushi Lacquer-Master
    add(f'etn_{sex}_factor_hat', 'Tone Six-Sided Charcoal & Celadon Merchant Cap', 'head',
        [_etn_skullcap_crown(f'etn_{sex}_wl_cr',
                             P('charcoal', 0.04, [B('bottom', 0.0, 0.038, 'solid', 'celadon')], fabric='cloth.silk'),
                             f_brow=0.61, f_low=-0.10, high=1.15, ease=0.019),
         crown_band(f'etn_{sex}_wl_bd',
                    P('celadon', 0.04, [B('top', 0.0, 0.018, 'solid', 'gold')], fabric='cloth.silk'),
                    f0=0.61, f1=0.70, ease=0.021)],
        covers_hair=True, covers_face=False)
    wl_torso = _coat_or_tunic_parts(
        f'etn_{sex}_wl_ct',
        P('pine', 0.04, [B('bottom', 0.0, 0.050, 'etn_circuit_maze:1', 'celadon', 'pine')], fabric='cloth.silk'),
        P('pine', 0.04, [B('bottom', 0.0, 0.035, 'solid', 'celadon')], fabric='cloth.silk'),
        leathery(P('etn_urushi', 0.04, [B('top', 0.0, 0.018, 'solid', 'gold')])),
        short_hip=False,
        collar_paint=P('celadon', 0.04, fabric='cloth.silk'),
        apron_paint=leathery(P('etn_urushi', 0.04)),
    )
    add(f'etn_{sex}_factor_coat', 'Tone Pine-Green & Urushi Lacquer Factor Surcoat', 'torso', wl_torso)
    add(f'etn_{sex}_factor_gloves', 'Urushi Protective Oiled-Silk Gloves', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_wl_gl', P('etn_urushi', 0.04, fabric='cloth.silk'),
                           P('charcoal', 0.04, fabric='cloth.silk')))
    add(f'etn_{sex}_factor_case', 'Tone Glossy Urushi Lacquered Sample Chest', 'back',
        _dorsal_pack(f'etn_{sex}_wl_bk', P('etn_urushi', 0.03, [B('top', 0.0, 0.025, 'solid', 'gold')]),
                     P('celadon', 0.03), leathery(P('charcoal', 0.05)),
                     style='docket', host_torso=wl_torso))

    # 22. `glazier_mason` — Alabaster & Bronze-Tracery Master Glazier (`Corpus`)
    add(f'etn_{sex}_glazier_cap', 'Corpus Hexagonal Glazier Cap & Amber Loupes', 'head',
        [_etn_skullcap_crown(f'etn_{sex}_gm_cr',
                             P('charcoal', 0.04, [B('bottom', 0.0, 0.035, 'solid', 'bronze')], fabric=WOOL),
                             f_brow=0.61, f_low=-0.10, high=1.14, ease=0.019),
         brim(f'etn_{sex}_gm_br', 0.62, 0.040, _p_metal('bronze', 'charcoal'), ease=0.019, droop=0.006)],
        covers_hair=True, covers_face=False)
    gm_torso = _coat_or_tunic_parts(
        f'etn_{sex}_gm_jk',
        P('etn_buffbrick', 0.05, [B('bottom', 0.0, 0.045, 'etn_pattern_block', 'charcoal', 'etn_buffbrick')], fabric=WOOL),
        P('charcoal', 0.05, [B('bottom', 0.0, 0.028, 'solid', 'bronze')], fabric=WOOL),
        leathery(P('umber', 0.06, [B('top', 0.0, 0.018, 'solid', 'bronze')])),
        short_hip=True,
        collar_paint=P('charcoal', 0.05, fabric=WOOL),
        apron_paint=_p_tracery('etn_alabaster', 'bronze'),
    )
    add(f'etn_{sex}_glazier_jerkin', 'Corpus Buffbrick & Bronze-Tracery Glazier Coat', 'torso', gm_torso)
    add(f'etn_{sex}_glazier_cuffs', 'Glazier Cut-Resistant Suede Wrist-Cuffs', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_gm_gl', leathery(P('etn_buffbrick', 0.06)), leathery(P('charcoal', 0.05))))
    add(f'etn_{sex}_glazier_pane_rack', 'Glazier Veined Alabaster & Bronze Lancet Pane Rack', 'back',
        _dorsal_pack(f'etn_{sex}_gm_bk', _p_tracery('etn_alabaster', 'bronze'),
                     P('umber', 0.06), leathery(P('charcoal', 0.05)),
                     style='pane', host_torso=gm_torso))

    # 23. `farside_kelper` — Farside Kelp-Forester & Lung-Octopus Fisher (oiled kelp + coral-lime + raw wineweed cord)
    add(f'etn_{sex}_kelper_hood', 'Farside Oiled Land-Kelp Souwester Hood', 'head',
        [_etn_skullcap_crown(f'etn_{sex}_fk_hd', _p_kelp_leather('etn_kelp', 'etn_corallime'),
                             f_brow=0.61, f_low=-0.13, high=1.15, ease=0.020, bulge=0.008, peak_back=0.024),
         brim(f'etn_{sex}_fk_br', 0.62, 0.060, _p_kelp_leather('etn_kelp', 'etn_corallime'), ease=0.020, droop=0.018)],
        covers_hair=True, covers_face=False)
    fk_torso = _coat_or_tunic_parts(
        f'etn_{sex}_fk_vs',
        P('etn_kelpgoat', 0.06, [B('bottom', 0.0, 0.035, 'solid', 'etn_corallime')], fabric='fur.wolf'),
        _p_kelp_leather('etn_kelp', 'etn_corallime'),
        P('etn_wineweed', 0.05, [B('top', 0.0, 0.018, 'solid', 'etn_corallime')], fabric=COTTON),
        short_hip=True,
        capelet_paint=_p_kelp_leather('etn_kelp', 'etn_corallime'),
    )
    add(f'etn_{sex}_kelper_cape_vest', 'Farside Kelp-Goat Fleece & Oiled Kelp Rain-Cape', 'torso', fk_torso)
    add(f'etn_{sex}_kelper_wraps', 'Farside Tarred Eelgrass & Goat-Hide Wraps', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_fk_gl', _p_kelp_leather('etn_kelp', 'etn_corallime'),
                           P('etn_kelpgoat', 0.06, fabric='fur.wolf')))
    add(f'etn_{sex}_kelper_creel', 'Farside Coral-Lime Kelp-Stipe Creel', 'back',
        _dorsal_pack(f'etn_{sex}_fk_bk', P('etn_corallime', 0.05, fabric='straw.reed.plaited'),
                     _p_kelp_leather('etn_kelp', 'etn_corallime'),
                     P('etn_wineweed', 0.05, fabric=COTTON), style='creel', host_torso=fk_torso))
    add(f'etn_{sex}_kelper_waders', 'Farside Oiled Kelp-Leather Surf Waders', 'legs',
        _etn_trousers(f'etn_{sex}_fk_lg', _p_kelp_leather('etn_kelp', 'etn_corallime')), legged=True)
    add(f'etn_{sex}_kelper_boots', 'Farside Coral-Lime & Rawhide Strand Boots', 'feet',
        boots(f'etn_{sex}_fk_ft', P('etn_corallime', 0.06), _p_kelp_leather('etn_kelp', 'etn_corallime'),
              top=0.52, ease_top=0.010))

    # 24. `hayrant_highlander` — Hayrant Outer-Wall Alpine Highlander (Ainu attus & matampus head-wrap cap, zero red!)
    add(f'etn_{sex}_hayrant_matampus', 'Hayrant Woven Matampus Brow-Band', 'head',
        [_etn_skullcap_crown(f'etn_{sex}_hh_sk', P('slateblue', 0.04, fabric=WOOL),
                             f_brow=0.61, f_low=-0.10, high=1.13, ease=0.018),
         crown_band(f'etn_{sex}_hh_bd',
                    P('soot', 0.04, [B('top', 0.0, 0.080, 'etn_hayrant_ainu_fret', 'silver', 'soot')], fabric=WOOL),
                    f0=0.61, f1=0.71, ease=0.021, flare=0.004, rows=5, n=40)],
        covers_hair=True, covers_face=False)
    hh_torso = _coat_or_tunic_parts(
        f'etn_{sex}_hh_at',
        P('oat', 0.05, [B('bottom', 0.0, 0.075, 'etn_hayrant_ainu_fret', 'white', 'soot'),
                        B('top', 0.0, 0.040, 'etn_hayrant_ainu_fret', 'white', 'slateblue')],
          fabric='cloth.bark.tapa'),
        P('oat', 0.05, [B('bottom', 0.0, 0.045, 'etn_hayrant_ainu_fret', 'white', 'soot')], fabric='cloth.bark.tapa'),
        P('slateblue', 0.04, [B('top', 0.0, 0.020, 'solid', 'silver')], fabric=WOOL),
        short_hip=False, ease=0.024, flare=0.075,
        collar_paint=P('white', 0.05, fabric='fur.wolf'),
    )
    add(f'etn_{sex}_hayrant_attus', 'Hayrant Bark-Cloth & Wool Attus Mountain Coat', 'torso', hh_torso)
    add(f'etn_{sex}_hayrant_cuffs', 'Hayrant Embroidered Bark-Cloth Bracers', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_hh_gl',
                           P('slateblue', 0.04, [B('top', 0.0, 0.040, 'etn_hayrant_ainu_fret', 'white', 'soot')],
                             fabric='cloth.bark.tapa'),
                           P('oat', 0.05, fabric='cloth.bark.tapa')))
    add(f'etn_{sex}_hayrant_hod', 'Hayrant Larch-Frame Saltpeter Pannier', 'back',
        _dorsal_pack(f'etn_{sex}_hh_bk', P('oat', 0.05, fabric='cloth.bark.tapa'),
                     P('white', 0.05, fabric=WOOL), P('slateblue', 0.05, fabric=WOOL),
                     style='creel', host_torso=hh_torso))
    add(f'etn_{sex}_hayrant_leggings', 'Hayrant Hos Indigo & White Mountain Leggings', 'legs',
        _etn_trousers(f'etn_{sex}_hh_lg',
                      P('slateblue', 0.05, [B('bottom', 0.0, 0.060, 'etn_hayrant_ainu_fret', 'white', 'soot')], fabric=WOOL)),
        legged=True)
    add(f'etn_{sex}_hayrant_shoes', 'Hayrant Birch-Tarred Rawhide Alpine Boots', 'feet',
        boots(f'etn_{sex}_hh_ft', _p_metal('silver', 'soot', 'metal.iron'),
              leathery(P('umber', 0.06, [B('top', 0.0, 0.030, 'solid', 'white')])),
              top=0.48, ease_top=0.013))

    # 25. `matok_broker` — Matok Dam-Basin & Portage Toll-Broker (zero Jimjam red!)
    mb_cap = _etn_skullcap_crown(f'etn_{sex}_mb_sk', P('charcoal', 0.04, fabric=WOOL),
                                 f_brow=0.61, f_low=-0.10, high=1.15, ease=0.019, bulge=0.016)
    mb_wrap = crown_band(f'etn_{sex}_mb_wr',
                         P('etn_silt', 0.05, [B('bottom', 0.0, 0.025, 'solid', 'celadon')], fabric=COTTON),
                         f0=0.61, f1=0.80, ease=0.024, flare=0.010, rows=7, n=40)
    _, fwd_mb, rgt_mb, up_mb, _, _, _, _, _, _ = _head_basis()
    p_mb_f, out_mb_f = _ring_pt_along(mb_wrap.P[len(mb_wrap.P) // 2], fwd_mb)
    s_mb_f = np.cross(up_mb, out_mb_f)
    s_mb_f /= max(np.linalg.norm(s_mb_f), 1e-6)
    add(f'etn_{sex}_matok_turban_cap', 'Matok Dust-Wrapped Silt-Linen Toll-Cap', 'head',
        [mb_cap, mb_wrap,
         rosette(f'etn_{sex}_mb_jw', p_mb_f + out_mb_f * 0.003, out_mb_f, s_mb_f,
                 radius=0.016, paint=_p_metal('brass', 'soot'), n=12, thick=0.008, rigid_joint='Head')],
        covers_hair=True, covers_face=False)
    mb_torso = _coat_or_tunic_parts(
        f'etn_{sex}_mb_ct',
        P('etn_silt', 0.05, [B('bottom', 0.0, 0.050, 'eternian_icons', 'charcoal', 'etn_silt')],
          fabric='cloth.quilted.diamond'),
        P('etn_silt', 0.05, [B('bottom', 0.0, 0.030, 'solid', 'celadon')], fabric=COTTON),
        leathery(P('charcoal', 0.05, [B('top', 0.0, 0.020, 'solid', 'brass')])),
        short_hip=False, ease=0.024, flare=0.075,
        collar_paint=P('celadon', 0.04, fabric=COTTON),
        bandolier_paint=_p_metal('brass', 'charcoal'),
    )
    add(f'etn_{sex}_matok_coat', 'Matok Silt-Buff & Charcoal Portage Duster', 'torso', mb_torso)
    add(f'etn_{sex}_matok_gloves', 'Matok Dust-Tan Teamster Gauntlets', 'gloves',
        _etn_sealed_gloves(f'etn_{sex}_mb_gl', leathery(P('etn_silt', 0.06)), leathery(P('umber', 0.06))))
    add(f'etn_{sex}_matok_pack', 'Matok Riveted Strongbox & Water-Gourd Pack', 'back',
        _dorsal_pack(f'etn_{sex}_mb_bk', _p_metal('brass', 'charcoal'),
                     P('etn_alabaster', 0.04), leathery(P('etn_silt', 0.06)),
                     style='docket', host_torso=mb_torso))
    add(f'etn_{sex}_matok_breeches', 'Matok Reinforced Silt Riding Breeches', 'legs',
        _etn_trousers(f'etn_{sex}_mb_lg', P('etn_silt', 0.05, [B('bottom', 0.0, 0.035, 'solid', 'charcoal')], fabric=WOOL)),
        legged=True)
    add(f'etn_{sex}_matok_boots', 'Matok High Salt-Flat Caravan Boots', 'feet',
        boots(f'etn_{sex}_mb_ft', P('soot', 0.08),
              leathery(P('umber', 0.06, [B('top', 0.0, 0.028, 'solid', 'brass')])),
              top=0.52, ease_top=0.010))

    return entries


# ===========================================================================================================
# TIER SHARES, LABELS, OUTFITS & PEOPLES.JSON ENTRY
# ===========================================================================================================
ETERNIAN_TIER_SHARES = [
    # Pillar IV — Regional Commons, Kiln Guilds & Farside Coast (0.640)
    ['canal_citizen', 0.300],
    ['kiln_master', 0.080],
    ['wine_lacquer_factor', 0.070],
    ['glazier_mason', 0.050],
    ['farside_kelper', 0.050],
    ['hayrant_highlander', 0.050],
    ['matok_broker', 0.040],
    # Pillar III — Military, Valley Quarantine & Frontier Armies (0.200)
    ['canal_gendarme', 0.080],
    ['hayrant_soldier', 0.040],
    ['farport_guard', 0.030],
    ['valley_warden', 0.030],
    ['warden', 0.020],
    # Pillar II — Six Ministries, Censorate & Paper Bureaucracy (0.136)
    ['tube_runner', 0.040],
    ['prefect', 0.030],
    ['archivist', 0.025],
    ['censor', 0.016],
    ['clock_auditor', 0.015],
    ['minister', 0.010],
    # Pillar I — The Sanctum: True Heirs, Masked Proxies & Bodyguards (0.024)
    ['withdrawn_proxy', 0.005],
    ['heir_warden_elder', 0.004],
    ['heir_restorer_lord', 0.004],
    ['heir_juggernaut', 0.003],
    ['heir_sentinel', 0.003],
    ['heir_stalker', 0.003],
    ['heir_withdrawn_scion', 0.002],
]

ETERNIAN_TIER_LABELS = {
    'heir_warden_elder': 'Quarantine Warden Elder (True Heir)',
    'heir_restorer_lord': 'Restorer Expeditionary Lord (True Heir)',
    'heir_withdrawn_scion': 'Withdrawn Lineage Scion (True Heir)',
    'withdrawn_proxy': "Withdrawn Elder's Masked Human Proxy",
    'heir_juggernaut': "True Heir's Stepped-Pier Juggernaut",
    'heir_sentinel': "True Heir's Bronze-Tracery Sentinel",
    'heir_stalker': 'Sanctum Gunmetal Veil-Stalker',
    'minister': 'Grand Chancellor / Arch-Minister',
    'censor': 'Censorate Inspector-General',
    'clock_auditor': 'Anker-Clock Time-Auditor',
    'tube_runner': 'Pneumatic-Tube Dispatch Runner',
    'prefect': 'Examined Circuit Prefect',
    'archivist': 'Block-Print & Census Grand Archivist',
    'warden': 'Sanctum Porcelain-and-Bronze Cuirassier',
    'valley_warden': 'Valley-Cordon Anti-Taint Warden',
    'hayrant_soldier': 'Outer-Wall Hayrant Yeti-Watch Soldier',
    'farport_guard': 'Farport Factory-Quarter Customs Guard',
    'canal_gendarme': 'Canal-Town Lock & Highway Gendarme',
    'canal_citizen': 'Canal-Town Bargeman & Lowland Citizen',
    'kiln_master': 'Celadon & Porcelain Kiln-Master',
    'wine_lacquer_factor': 'Tone Champagne Cellarman & Urushi Lacquer-Master',
    'glazier_mason': 'Alabaster & Bronze-Tracery Master Glazier',
    'farside_kelper': 'Farside Kelp-Forester & Lung-Octopus Fisher',
    'hayrant_highlander': 'Hayrant Outer-Wall Alpine Highlander',
    'matok_broker': 'Matok Dam-Basin & Portage Toll-Broker',
}


def _outfits_for_sex(s):
    return {
        # Pillar I — Sanctum
        'heir_warden_elder': {
            'head': f'etn_{s}_warden_elder_crown',
            'torso': f'etn_{s}_warden_elder_robe',
            'gloves': f'etn_{s}_warden_elder_cuffs',
            'back': f'etn_{s}_back_lineage_halo',
            'legs': f'etn_{s}_heir_undertrousers',
            'feet': f'etn_{s}_heir_scale_boots',
            'region': 'sanctum', 'caste': 'true_heir',
        },
        'heir_restorer_lord': {
            'head': f'etn_{s}_head_calling_visor',
            'torso': f'etn_{s}_restorer_panoply',
            'gloves': f'etn_{s}_restorer_gauntlets',
            'back': f'etn_{s}_back_kept_relikpack',
            'legs': f'etn_{s}_restorer_breeches',
            'feet': f'etn_{s}_restorer_greaves',
            'region': 'sanctum', 'caste': 'true_heir',
        },
        'heir_withdrawn_scion': {
            'head': f'etn_{s}_withdrawn_veil_crown',
            'torso': f'etn_{s}_withdrawn_vestment',
            'gloves': f'etn_{s}_withdrawn_hands',
            'back': f'etn_{s}_withdrawn_double_halo',
            'legs': f'etn_{s}_heir_undertrousers',
            'feet': f'etn_{s}_heir_scale_boots',
            'region': 'sanctum', 'caste': 'true_heir',
        },
        'withdrawn_proxy': {
            'head': f'etn_{s}_proxy_elder_mask',
            'torso': f'etn_{s}_proxy_robe',
            'gloves': f'etn_{s}_proxy_gloves',
            'back': f'etn_{s}_proxy_edict_case',
            'legs': f'etn_{s}_ministry_trousers',
            'feet': f'etn_{s}_ministry_boots',
            'region': 'sanctum',
        },
        'heir_juggernaut': {
            'head': f'etn_{s}_heir_juggernaut_helm',
            'torso': f'etn_{s}_heir_juggernaut_cuirass',
            'gloves': f'etn_{s}_heir_juggernaut_gauntlets',
            'back': f'etn_{s}_heir_juggernaut_reactor',
            'legs': f'etn_{s}_garrison_breeches',
            'feet': f'etn_{s}_heir_juggernaut_sabatons',
            'region': 'sanctum', 'type': 'important_npc',
            'hold': {'R': 'msh_eternian_kanabo', 'L': 'msh_eternian_broad_standing_tate'},
        },
        'heir_sentinel': {
            'head': f'etn_{s}_heir_sentinel_helm',
            'torso': f'etn_{s}_heir_sentinel_chassis',
            'gloves': f'etn_{s}_heir_sentinel_cyberhands',
            'legs': f'etn_{s}_heir_sentinel_cyberlegs',
            'feet': f'etn_{s}_heir_sentinel_cyberboots',
            'region': 'sanctum', 'type': 'important_npc',
            'hold': {'R': 'msh_eternian_naginata', 'L': 'msh_eternian_crest_tate'},
        },
        'heir_stalker': {
            'head': f'etn_{s}_heir_stalker_helm',
            'torso': f'etn_{s}_heir_stalker_armor',
            'gloves': f'etn_{s}_heir_stalker_gauntlets',
            'legs': f'etn_{s}_heir_stalker_breeches',
            'feet': f'etn_{s}_heir_stalker_greaves',
            'region': 'sanctum', 'type': 'important_npc',
            'hold': {'R': 'msh_ninja_katana'},
        },
        # Pillar II — Ministries
        'minister': {
            'head': f'etn_{s}_minister_halo',
            'torso': f'etn_{s}_minister_robe',
            'gloves': f'etn_{s}_minister_cuffs',
            'back': f'etn_{s}_minister_seal_cape',
            'legs': f'etn_{s}_ministry_trousers',
            'feet': f'etn_{s}_ministry_boots',
            'region': 'ministries',
        },
        'censor': {
            'head': f'etn_{s}_censor_crown',
            'torso': f'etn_{s}_censor_robe',
            'gloves': f'etn_{s}_censor_gloves',
            'back': f'etn_{s}_censor_ledger_case',
            'legs': f'etn_{s}_ministry_trousers',
            'feet': f'etn_{s}_ministry_boots',
            'region': 'ministries',
        },
        'clock_auditor': {
            'head': f'etn_{s}_clock_mitre',
            'torso': f'etn_{s}_clock_cassock',
            'gloves': f'etn_{s}_clock_cuffs',
            'back': f'etn_{s}_clock_chime_rig',
            'legs': f'etn_{s}_ministry_trousers',
            'feet': f'etn_{s}_ministry_boots',
            'region': 'ministries',
        },
        'tube_runner': {
            'head': f'etn_{s}_runner_cap',
            'torso': f'etn_{s}_runner_tunic',
            'gloves': f'etn_{s}_runner_gloves',
            'back': f'etn_{s}_back_tube_manifold',
            'legs': f'etn_{s}_runner_breeches',
            'feet': f'etn_{s}_runner_boots',
            'region': 'ministries',
        },
        'prefect': {
            'head': f'etn_{s}_prefect_cap',
            'torso': f'etn_{s}_prefect_robe',
            'gloves': f'etn_{s}_prefect_cuffs',
            'legs': f'etn_{s}_ministry_trousers',
            'feet': f'etn_{s}_ministry_boots',
            'region': 'ministries',
        },
        'archivist': {
            'head': f'etn_{s}_archivist_hat',
            'torso': f'etn_{s}_archivist_robe',
            'gloves': f'etn_{s}_archivist_cuffs',
            'back': f'etn_{s}_archivist_docket_rack',
            'legs': f'etn_{s}_ministry_trousers',
            'feet': f'etn_{s}_ministry_boots',
            'region': 'ministries',
        },
        # Pillar III — Armies & Quarantine
        'warden': {
            'head': f'etn_{s}_head_porcelain_fan_helm',
            'torso': f'etn_{s}_warden_cuirass',
            'gloves': f'etn_{s}_warden_gauntlets',
            'legs': f'etn_{s}_garrison_breeches',
            'feet': f'etn_{s}_warden_greaves',
            'region': 'lux_kilns',
            'hold': {'R': 'msh_eternian_katana', 'L': 'msh_eternian_rectangular_tate'},
        },
        'valley_warden': {
            'head': f'etn_{s}_head_valley_lancet_helm',
            'torso': f'etn_{s}_valley_cuirass',
            'gloves': f'etn_{s}_valley_gauntlets',
            'back': f'etn_{s}_valley_assay_pack',
            'legs': f'etn_{s}_valley_trousers',
            'feet': f'etn_{s}_valley_boots',
            'region': 'valley_cordon',
            'hold': {'R': 'msh_eternian_yari', 'L': 'msh_eternian_rounded_top_tate'},
        },
        'hayrant_soldier': {
            'head': f'etn_{s}_hayrant_helm',
            'torso': f'etn_{s}_hayrant_brigandine',
            'gloves': f'etn_{s}_hayrant_mitts',
            'back': f'etn_{s}_hayrant_quiver_pack',
            'legs': f'etn_{s}_hayrant_trousers',
            'feet': f'etn_{s}_hayrant_boots',
            'region': 'hayrant',
            'hold': {'L': 'msh_eternian_yumi'},
        },
        'farport_guard': {
            'head': f'etn_{s}_farport_morion',
            'torso': f'etn_{s}_farport_brigandine',
            'gloves': f'etn_{s}_farport_bracers',
            'back': f'etn_{s}_farport_lantern_pack',
            'legs': f'etn_{s}_farport_breeches',
            'feet': f'etn_{s}_farport_boots',
            'region': 'farside',
            'hold': {'R': 'msh_eternian_yari', 'L': 'msh_eternian_hand_shield_tate'},
        },
        'canal_gendarme': {
            'head': f'etn_{s}_gendarme_cabasset',
            'torso': f'etn_{s}_gendarme_coat',
            'gloves': f'etn_{s}_gendarme_vambraces',
            'back': f'etn_{s}_gendarme_pavise_rig',
            'legs': f'etn_{s}_garrison_breeches',
            'feet': f'etn_{s}_gendarme_boots',
            'region': 'canal_core',
            'hold': {'R': 'msh_eternian_katana'},
        },
        # Pillar IV — Regional Commons & Guilds
        'canal_citizen': {
            'head': f'etn_{s}_canal_hat',
            'torso': f'etn_{s}_canal_tunic',
            'back': f'etn_{s}_canal_creel',
            'legs': f'etn_{s}_canal_trousers',
            'feet': f'etn_{s}_canal_sandals',
            'region': 'canal_core',
        },
        'kiln_master': {
            'head': f'etn_{s}_kiln_cap',
            'torso': f'etn_{s}_kiln_apron',
            'gloves': f'etn_{s}_kiln_mitts',
            'back': f'etn_{s}_kiln_jar_frame',
            'legs': f'etn_{s}_common_trousers',
            'feet': f'etn_{s}_common_shoes',
            'region': 'lux_kilns',
        },
        'wine_lacquer_factor': {
            'head': f'etn_{s}_factor_hat',
            'torso': f'etn_{s}_factor_coat',
            'gloves': f'etn_{s}_factor_gloves',
            'back': f'etn_{s}_factor_case',
            'legs': f'etn_{s}_ministry_trousers',
            'feet': f'etn_{s}_artisan_boots',
            'region': 'canal_core',
        },
        'glazier_mason': {
            'head': f'etn_{s}_glazier_cap',
            'torso': f'etn_{s}_glazier_jerkin',
            'gloves': f'etn_{s}_glazier_cuffs',
            'back': f'etn_{s}_glazier_pane_rack',
            'legs': f'etn_{s}_common_trousers',
            'feet': f'etn_{s}_artisan_boots',
            'region': 'corpus_matok',
        },
        'farside_kelper': {
            'head': f'etn_{s}_kelper_hood',
            'torso': f'etn_{s}_kelper_cape_vest',
            'gloves': f'etn_{s}_kelper_wraps',
            'back': f'etn_{s}_kelper_creel',
            'legs': f'etn_{s}_kelper_waders',
            'feet': f'etn_{s}_kelper_boots',
            'region': 'farside',
        },
        'hayrant_highlander': {
            'head': f'etn_{s}_hayrant_matampus',
            'torso': f'etn_{s}_hayrant_attus',
            'gloves': f'etn_{s}_hayrant_cuffs',
            'back': f'etn_{s}_hayrant_hod',
            'legs': f'etn_{s}_hayrant_leggings',
            'feet': f'etn_{s}_hayrant_shoes',
            'region': 'hayrant',
        },
        'matok_broker': {
            'head': f'etn_{s}_matok_turban_cap',
            'torso': f'etn_{s}_matok_coat',
            'gloves': f'etn_{s}_matok_gloves',
            'back': f'etn_{s}_matok_pack',
            'legs': f'etn_{s}_matok_breeches',
            'feet': f'etn_{s}_matok_boots',
            'region': 'corpus_matok',
        },
    }


def build_eternian_peoples_entry():
    return {
        'id': 'eternian',
        'name': 'The Eternal State',
        'note': (
            'Deco-Gothic + Qing bureaucratic paper state ruled from the Sanctum by metallic-skinned '
            'True Heirs over human ministries, porcelain cuirassiers, Valley Quarantine wardens, '
            'Hayrant Yeti-Watch soldiers, Farport customs guards, and Canal/Kiln/Farside guilds '
            '(25 canon tiers at 100% M/F parity; strict zero-red and zero-sun-ray law; '
            'tools/garments/cultures/eternian.py).'
        ),
        'ancestry': {
            'african': [0.05, 0.25],
            'asian': [0.55, 0.85],
            'caucasian': [0.10, 0.35],
        },
        'skin': ['#ebd3be', '#d8b496', '#c09674'],
        'hair': ['#120f0d', '#1c1714', '#2a221d'],
        'eyes': ['#2a1a10', '#3b2414', '#4a3520'],
        'grey': 0.45,
        'beard': 0.25,
        'styles': {
            'male': ['short02', 'long01', 'ponytail01'],
            'female': ['o4saken_chinesebob01', 'elvs_braid_bun', 'long01'],
        },
        'caste_presets': {
            'true_heir': {
                'skin': ['#d8b24a', '#c9ccd2', '#9c7a3c', '#5e9c86', '#4a5058'],
                'hair': ['#e2c062', '#d2d6dc', '#a88444', '#525860'],
                'eyes': ['#d8b24a', '#8fb8a0', '#c9ccd2', '#39d6e8'],
                'morph': {'height': [0.75, 1.0], 'muscle': [0.45, 0.70]},
                'grey': 1.1,
                'skin_metal': 0.55,
            },
        },
        'tiers': ETERNIAN_TIER_SHARES,
        'tier_labels': ETERNIAN_TIER_LABELS,
        'outfits': {
            'male': _outfits_for_sex('m'),
            'female': _outfits_for_sex('f'),
        },
    }


def build_eternian_kit():
    """Compile all 25 Eternian tiers across `mpfb_male` and `mpfb_female` inside `eternian_motif_scope()`."""
    with eternian_motif_scope():
        entries = []
        for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
            entries.extend(_build_for_body(sex, body_id))
    return entries


def _validate_manifest(kit_entries, peoples_entry):
    share_sum = sum(sh for tid, sh in peoples_entry['tiers'] if not tid.startswith('pc_'))
    assert abs(share_sum - 1.0) < 1e-9, f'Eternian tier shares sum to {share_sum}, expected 1.00'

    by_body_id = {}
    for ent in kit_entries:
        b_id = ent.get('_body')
        gid = ent.get('id')
        assert b_id in ('mpfb_male', 'mpfb_female'), f'Invalid _body on {gid}: {b_id}'
        assert ent.get('culture') == 'eternian', f'Unexpected culture on {gid}: {ent.get("culture")}'
        assert ent.get('made_by') == 'garments', f'Missing made_by on {gid}'
        key = (b_id, gid)
        assert key not in by_body_id, f'Duplicate kit entry for {key}'
        by_body_id[key] = ent
        glb_p = ROOT / ent['glb']
        morph_p = glb_p.with_suffix('.morph.bin')
        assert glb_p.exists() and glb_p.stat().st_size > 500, f'Missing or empty GLB: {glb_p}'
        assert morph_p.exists() and morph_p.stat().st_size > 100, f'Missing or empty morph.bin: {morph_p}'

    m_keys = set(peoples_entry['outfits']['male'].keys())
    f_keys = set(peoples_entry['outfits']['female'].keys())
    assert m_keys == f_keys, f'M/F tier parity mismatch: {m_keys ^ f_keys}'
    assert len(m_keys) == 25, f'Expected 25 tiers, got {len(m_keys)}'

    for sex_key, body_id in (('male', 'mpfb_male'), ('female', 'mpfb_female')):
        for tid, spec in peoples_entry['outfits'][sex_key].items():
            assert 'torso' in spec and 'legs' in spec and 'feet' in spec, (
                f'Outfit {sex_key}.{tid} missing required torso/legs/feet coverage'
            )
            for slot in ('head', 'torso', 'gloves', 'legs', 'feet', 'back'):
                if slot in spec:
                    pid = spec[slot]
                    assert (body_id, pid) in by_body_id, f'Outfit {sex_key}.{tid}.{slot} -> {pid} missing from {body_id}'
                    assert by_body_id[(body_id, pid)]['slot'] == slot, (
                        f'Slot mismatch on {pid}: expected {slot}, got {by_body_id[(body_id, pid)]["slot"]}'
                    )


def main():
    t0 = time.perf_counter()
    kit_entries = build_eternian_kit()
    peoples_entry = build_eternian_peoples_entry()
    _validate_manifest(kit_entries, peoples_entry)

    manifest_path = CULTURES_DIR / 'eternian_manifest.json'
    manifest_data = {
        'culture': 'eternian',
        'kit_entries': kit_entries,
        'peoples_entry': peoples_entry,
    }
    manifest_path.write_text(json.dumps(manifest_data, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = sum(1 for e in kit_entries if e['_body'] == 'mpfb_male')
    n_f = sum(1 for e in kit_entries if e['_body'] == 'mpfb_female')
    print(f'Successfully built {len(kit_entries)} Eternian pieces ({n_m} male, {n_f} female) across 25 tiers in {dt:.2f}s.')
    print(f'Saved manifest to {manifest_path}')


if __name__ == '__main__':
    main()
