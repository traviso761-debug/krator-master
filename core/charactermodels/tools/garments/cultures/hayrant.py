"""The Hayrant Highland Vassals of Western Outer Wall Circuit E6 (`hayrant` — 10 M+F Tiers).

Builds the complete standalone 10-tier procedural cultural wardrobe kit (`120` `.glb` +
`120` `.morph.bin` pieces across `mpfb_male` `hyr_m_*` and `mpfb_female` `hyr_f_*`) grounded
in `LORE.md` §6.25 (`The Utari-Kuran Complex`), `kits/hayrant/PLAN.md`, and
`utari_kuran_wardrobe_scope.md`:

Cultural Synthesis (`40% Jōmon / Ainu + 25% PNW Formline + 35% Eternian Cyber-Archaeotech`):
  - Samples real `core/materials/patterns/hayrant/` textures directly from disk:
      * `hayrant/ainu-silver-applique/albedo.jpg`
      * `hayrant/cyber-formline/albedo.jpg`
      * `hayrant/cyber-formline.b/albedo.jpg`
      * `hayrant/cyber-formline.c/albedo.jpg`
    blended with scoped `hyr_*` custom motifs (`hyr_bench_plaid`, `hyr_moreu_silver`,
    `hyr_cyber_ovoid`, `hyr_celadon_kaen`) strictly inside `hayrant_motif_scope()`.
  - Enforces Eternian Censorate Taboo Compliance at compile time:
      * ZERO bright sun-crimson / forbidden red palette keys (`NO RED`)
      * ZERO solar ray bursts (`NO SUN-RAYS`)
      * Censorate-mandated serene closed-eye or slit-veiled metallic Eternian ancestor faces
        stacked over sleeping PNW formline ovoids, Ainu *moreu* thorn-spirals, celadon-glazed
        *kaen-doki* crowns, and `Mirabilis` HV porcelain pin-insulators.

10 M+F Paired Tiers (`sum(weighted) = 1.00` + `1` `0.00` PC tier):
   1. `yaodong_terrace_farmer`      (`0.20`) — Loess-Bench Dustmillet & Wallhemp Farmer
   2. `kep_saltpeter_miner`         (`0.13`) — Kep-Kotan Saltpeter Cave & Ore Delver
   3. `sheritu_flume_logger`        (`0.12`) — Sheritu Fur-Larch Timber-Flume Driver
   4. `mirabilis_insulator_glazier` (`0.11`) — Mirabilis Celadon & HV Porcelain Insulator Kiln-Wright
   5. `kuran_horu_burgher`          (`0.12`) — Kuran-Horu Hybrid Town Factor & Plaid Weaver
   6. `cyber_totem_tuner`           (`0.08`) — Sutar-Pira Cyber-Totem & Seismic-Chime Ritualist
   7. `yeti_watch_soldier`          (`0.10`) — Outer-Wall Yeti-Watch & Veilpass Auxiliary
   8. `censorate_pass_picket`       (`0.08`) — Anti-Smuggling Censorate Veilpass Warden
   9. `kuran_legation_elder`        (`0.06`) — Kuran-Horu Clan Headman & Prefect's Assessor
  10. `pc_veilpass_fence`           (`0.00`) — Cousin-Network Veilpass Contraband Runner (PC)

Run standalone from `core/charactermodels` to compile all pieces & emit `hayrant_manifest.json`:
    python -u tools/garments/cultures/hayrant.py
"""
from contextlib import contextmanager
import json
import math
import os
import sys
import time
from pathlib import Path
import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
os.environ.setdefault('OMP_NUM_THREADS', '1')

CULTURES_DIR = Path(__file__).resolve().parent
ROOT = CULTURES_DIR.parents[2]        # core/charactermodels
REPO_ROOT = ROOT.parents[1]           # krator-garments
if str(ROOT / 'tools') not in sys.path:
    sys.path.insert(0, str(ROOT / 'tools'))

from garments import core
from garments import paint as paint_mod
from garments.core import (
    Part, J, L, R, set_body, spine_at, first_hit, head_frame,
    surface_out, assemble_garment, frame,
)
from garments.paint import P, B, PN, C, COTTON, WOOL, leathery
from garments.types.torso import torso_tube, stand_collar, collar_disc, band, cape
from garments.types.armor import cuirass_plate, articulated_pauldron, sculpted_greaves
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import (
    head_landmarks_exact, head_rings, sculpted_faceplate,
    brim, crown_band, crest,
)
from garments.types.accoutrements import blob, tube, rosette


BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# CANONICAL HAYRANT PALETTE (`hyr_*`), DISK PATTERN SAMPLERS & CENSORATE TABOO GUARDRAILS
# ===========================================================================================================
HYR_COLORS = {
    'hyr_loess':        (0.560, 0.420, 0.195),  # Golden-buff Circuit E6 loess ochre
    'hyr_birchtar':     (0.024, 0.025, 0.028),  # Cured highland birch-tar pitch black
    'hyr_attus_indigo': (0.038, 0.068, 0.145),  # Deep elm/wallhemp attus indigo
    'hyr_woad':         (0.115, 0.215, 0.340),  # Highland bench-plaid woad blue
    'hyr_broom':        (0.640, 0.490, 0.140),  # Highland broom-flower golden yellow
    'hyr_larch':        (0.275, 0.175, 0.095),  # Steamed Sheritu fur-larch timber brown
    'hyr_bark_wax':     (0.165, 0.110, 0.062),  # Pitch-waxed larch & needle-cypress bark
    'hyr_megabreccia':  (0.195, 0.210, 0.225),  # Polygonal Western Wall impact megabreccia grey
    'hyr_saltpeter':    (0.850, 0.855, 0.835),  # Crystallized Kep-Kotan cave saltpeter white
    'hyr_porcelain':    (0.895, 0.905, 0.895),  # Mirabilis ribbed HV porcelain pin-insulator white
    'hyr_celadon':      (0.365, 0.525, 0.445),  # Eternian Longquan celadon glaze
    'hyr_nephrite':     (0.075, 0.320, 0.205),  # Sawn Crookshore Ukor-Tera emerald-nephrite
    'hyr_kaen_clay':    (0.345, 0.285, 0.215),  # Soot-fired Jomon kaen-doki stoneware body
    'hyr_pewter':       (0.415, 0.435, 0.455),  # Highland tin-pewter & silver alloy
    'hyr_titanium':     (0.540, 0.575, 0.605),  # Salvaged Kanopi arcology titanium busbar
}

FORBIDDEN_CENSORATE_COLORS = {
    'repred', 'crimson', 'scarlet', 'holyred', 'maroon', 'omaroon',
    'pomegranate', 'madder', 'rustred', 'lacrose', 'oxblood', 'wine',
    'dragoncrimson', 'abysslac', 'terracotta',
}
FORBIDDEN_CENSORATE_MOTIFS = {
    'sun', 'sun_burst_ikat', 'sentinel_sun_cloak', 'xanadu_sun_wheel',
    'iziz_clavus_sun_orb', 'horned_sun_shield',
}

_PAT_DIR = REPO_ROOT / 'core' / 'materials' / 'patterns' / 'hayrant'
_HYR_TEX_PATHS = {
    'ainu_silver':      _PAT_DIR / 'ainu-silver-applique' / 'albedo.jpg',
    'cyber_formline':   _PAT_DIR / 'cyber-formline' / 'albedo.jpg',
    'cyber_formline_b': _PAT_DIR / 'cyber-formline.b' / 'albedo.jpg',
    'cyber_formline_c': _PAT_DIR / 'cyber-formline.c' / 'albedo.jpg',
}
_HYR_TEX_CACHE = {}

HYR_CUSTOM_MOTIFS = {
    'hyr_bench_plaid',
    'hyr_moreu_silver',
    'hyr_cyber_ovoid',
    'hyr_celadon_kaen',
}


def _load_hyr_tex(key, W, H, fg, bg, blend=0.30):
    """Sample real `core/materials/patterns/hayrant/*` textures from disk in linear RGB."""
    if key not in _HYR_TEX_CACHE:
        arr = None
        p = _HYR_TEX_PATHS.get(key)
        if p is not None:
            rp = paint_mod._resolve_lfs(p)
            if rp.exists() and rp.stat().st_size > 500:
                try:
                    px = np.asarray(Image.open(rp).convert('RGB'), dtype=np.float32) / 255.0
                    arr = np.power(np.clip(px, 0.0, 1.0), 2.2)
                except Exception:
                    arr = None
        _HYR_TEX_CACHE[key] = arr
    src = _HYR_TEX_CACHE[key]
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


def _hyr_custom_motif(style, w, h, fg, bg, aspect=1.0):
    parts = style.split(':') if isinstance(style, str) else ['']
    base = parts[0]
    variant = parts[1] if len(parts) > 1 else 'a'
    H, W = max(int(h), 1), max(int(w), 1)
    img = np.empty((H, W, 3), dtype=np.float64)
    fg_a = np.asarray(fg, dtype=np.float64)
    bg_a = np.asarray(bg, dtype=np.float64)
    img[:] = bg_a
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / W
    v = (yy + 0.5) / H

    if base == 'hyr_bench_plaid':
        # Highland Circuit E6 twill bench-plaid: woad-blue, broom-yellow, larch-brown, birch-tar (ZERO RED)
        nx = max(3.0, round(5.0 * max(aspect, 0.5)))
        ny = max(3.0, round(5.0 / max(aspect, 0.5)))
        gu = (u * nx) % 1.0
        gv = (v * ny) % 1.0
        twill = (((xx + yy) % 4) < 2)
        warp_woad = (gu > 0.16) & (gu < 0.44)
        weft_woad = (gv > 0.16) & (gv < 0.44)
        warp_tar = (gu > 0.68) & (gu < 0.84)
        weft_tar = (gv > 0.68) & (gv < 0.84)
        over_broom = (np.abs(gu - 0.30) < 0.032) | (np.abs(gv - 0.30) < 0.032)
        over_larch = (np.abs(gu - 0.56) < 0.028) | (np.abs(gv - 0.56) < 0.028)

        c_woad = np.asarray(C['hyr_woad'])
        c_tar = np.asarray(C['hyr_birchtar'])
        c_broom = np.asarray(C['hyr_broom'])
        c_larch = np.asarray(C['hyr_larch'])

        img[warp_woad & weft_woad] = c_woad
        img[warp_woad ^ weft_woad] = np.where(twill[warp_woad ^ weft_woad, None], c_woad, bg_a)
        img[warp_tar & weft_tar] = c_tar
        img[warp_tar ^ weft_tar] = np.where(twill[warp_tar ^ weft_tar, None], c_tar, img[warp_tar ^ weft_tar])
        img[over_larch] = c_larch
        img[over_broom] = 0.65 * c_broom + 0.35 * fg_a
        grain = 0.93 + 0.07 * np.sin((u * 42.0 + v * 42.0) * math.pi)
        img *= grain[:, :, None]

    elif base == 'hyr_moreu_silver':
        # Ainu moreu whorl-spirals & ayus thorn-brackets fused with disk `hayrant/ainu-silver-applique`
        tex = _load_hyr_tex('ainu_silver', W, H, fg_a, bg_a, blend=0.26)
        nx = max(2.0, round(3.6 * max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v - 0.5) * 2.0
        rail = (np.abs(gv) > 0.78) & (np.abs(gv) < 0.90)
        r1 = np.hypot(gu - 0.42, gv)
        r2 = np.hypot(gu + 0.42, gv)
        th1 = np.arctan2(gv, gu - 0.42)
        th2 = np.arctan2(gv, gu + 0.42)
        sp1 = (r1 < 0.54) & (np.abs((r1 * 4.4 + th1 / (2.0 * math.pi)) % 1.0 - 0.5) < 0.16)
        sp2 = (r2 < 0.54) & (np.abs((r2 * 4.4 - th2 / (2.0 * math.pi)) % 1.0 - 0.5) < 0.16)
        thorn = (np.abs(np.abs(gu) + np.abs(gv) * 0.82 - 0.56) < 0.095) | ((np.abs(gu) < 0.08) & (np.abs(gv) < 0.60))
        proc = np.empty_like(img)
        proc[:] = bg_a
        proc[rail | sp1 | sp2 | thorn] = fg_a
        proc[(r1 < 0.13) | (r2 < 0.13)] = C['hyr_celadon']
        img = 0.42 * proc + 0.58 * tex

    elif base == 'hyr_cyber_ovoid':
        # Syncretic sleeping PNW formline ovoids + cyan/gold PCB traces blended with `hayrant/cyber-formline(.b/.c)`
        tkey = {'b': 'cyber_formline_b', 'c': 'cyber_formline_c'}.get(variant, 'cyber_formline')
        tex = _load_hyr_tex(tkey, W, H, fg_a, bg_a, blend=0.24)
        nx = max(1.0, round(2.4 * max(aspect, 0.5)))
        ny = max(1.0, round(2.0 / max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = ((v * ny) % 1.0 - 0.5) * 2.0
        # Superellipse PNW ovoid with strictly CLOSED horizontal sleeping-eyelid bar (0 open eyes!)
        ov_d = (np.abs(gu / 0.74) ** 2.6 + np.abs((gv + 0.04 * (gu ** 2)) / 0.54) ** 2.6) ** (1.0 / 2.6)
        ovoid_ring = (ov_d >= 0.72) & (ov_d <= 0.98)
        inner_ov = ov_d <= 0.52
        closed_slit = (np.abs(gv) <= 0.065) & (np.abs(gu) <= 0.44)
        pcb_bus = ((np.abs(gv - 0.74) < 0.045) | (np.abs(gv + 0.74) < 0.045)) & (((np.floor(u * 12.0) % 2) == 0))
        pcb_via = np.hypot(np.abs(gu) - 0.80, np.abs(gv) - 0.74) < 0.09
        proc = np.empty_like(img)
        proc[:] = bg_a
        proc[ovoid_ring] = fg_a
        proc[inner_ov] = 0.55 * bg_a + 0.45 * np.asarray(C['hyr_celadon'])
        proc[closed_slit] = C['hyr_birchtar']
        proc[pcb_bus | pcb_via] = C['cybercyan'] if variant == 'c' else fg_a
        img = 0.38 * proc + 0.62 * tex

    elif base == 'hyr_celadon_kaen':
        # Longquan celadon craquelure + Jomon kaen-doki flame-rimmed cord-scroll pottery band
        w1 = np.sin(u * 23.0 + np.cos(v * 17.0) * 1.7)
        w2 = np.cos(v * 25.0 - np.sin(u * 19.0) * 1.5)
        craze = np.abs(w1 * w2) < 0.055
        img[craze] = bg_a * 0.64
        nx = max(2.0, round(4.0 * max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v - 0.5) * 2.0
        kaen_wave = np.abs(gv - 0.42 * np.sin(gu * math.pi)) < 0.11
        crest_hook = np.hypot(gu, gv + 0.36)
        kaen_ring = (crest_hook > 0.20) & (crest_hook < 0.33)
        rim = (v < 0.06) | (v > 0.94)
        img[kaen_wave | kaen_ring | rim] = fg_a

    return np.clip(img, 0.0, 1.0)


@contextmanager
def hayrant_motif_scope():
    """Temporarily register `hyr_*` colors & custom motifs inside `paint.py` without permanent global mutation."""
    orig_motif = paint_mod.motif
    added_colors = []
    for k, v in HYR_COLORS.items():
        if k not in C:
            C[k] = v
            added_colors.append(k)

    def _wrapped_motif(style, w, h, fg, bg, aspect=1.0):
        base = style.split(':')[0] if isinstance(style, str) else ''
        if base in HYR_CUSTOM_MOTIFS:
            return _hyr_custom_motif(style, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped_motif
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        for k in added_colors:
            C.pop(k, None)


def assert_hayrant_taboo_safe(gid, parts):
    """Hard build-time assertion: ZERO Censorate-taboo bright reds and ZERO sun-ray burst motifs."""
    flat = []
    for item in parts:
        if isinstance(item, (list, tuple)):
            flat.extend(x for x in item if x is not None)
        elif item is not None:
            flat.append(item)

    def _chk(val):
        if isinstance(val, str):
            base = val.split(':')[0]
            if base in FORBIDDEN_CENSORATE_COLORS:
                raise ValueError(f'Hayrant Censorate NO-RED violation on {gid}: forbidden color {val!r}')
            if base in FORBIDDEN_CENSORATE_MOTIFS:
                raise ValueError(f'Hayrant Censorate NO-SUN-RAY violation on {gid}: forbidden motif {val!r}')
        elif isinstance(val, dict):
            for v in val.values():
                _chk(v)
        elif isinstance(val, (list, tuple)):
            for v in val:
                _chk(v)

    for pt in flat:
        _chk(getattr(pt, 'paint', None))


def _hyr_assemble(gid, label, slot, parts, covers_hair=False, covers_face=False, open_torso=False, legged=False):
    assert_hayrant_taboo_safe(gid, parts)
    ent = assemble_garment(
        gid, label, slot, 'hayrant', parts,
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
# SHARED HAYRANT PAINTS
# ===========================================================================================================
def _p_plaid(base='hyr_loess', accent='hyr_broom', fabric=WOOL):
    return P(base, 0.05, [
        B('bottom', 0.0, 0.065, 'hyr_moreu_silver', 'silver', 'hyr_attus_indigo'),
        B('top', 0.0, 0.026, 'solid', 'hyr_woad'),
    ], [
        PN(0.0, 1.0, 'hyr_bench_plaid', accent, base, 0.18),
    ], fabric=fabric)


def _p_moreu_attus(base='hyr_attus_indigo', fg='silver', trim='hyr_celadon', fabric=COTTON):
    return P(base, 0.04, [
        B('bottom', 0.0, 0.080, 'hyr_moreu_silver', fg, base),
        B('top', 0.0, 0.032, 'solid', trim),
    ], [
        PN(0.0, 1.0, 'hyr_moreu_silver', fg, base, 0.22),
    ], fabric=fabric)


def _p_cyber_formline(base='hyr_birchtar', fg='gold', variant='a', trim='hyr_celadon', fabric='cloth.silk'):
    return P(base, 0.03, [
        B('bottom', 0.0, 0.075, f'hyr_cyber_ovoid:{variant}', fg, base),
        B('top', 0.0, 0.028, 'solid', trim),
    ], [
        PN(0.0, 1.0, f'hyr_cyber_ovoid:{variant}', fg, base, 0.20),
    ], fabric=fabric)


def _p_celadon_kaen(base='hyr_celadon', fg='gold', fabric='metal.chrome'):
    return P(base, 0.03, [
        B('bottom', 0.0, 0.030, 'solid', fg),
        B('top', 0.0, 0.024, 'solid', fg),
    ], [
        PN(0.0, 1.0, 'hyr_celadon_kaen', fg, base, 0.16),
    ], fabric=fabric)


def _p_quilt(base='hyr_birchtar', stitch='hyr_loess', trim='silver'):
    return P(base, 0.05, [
        B('bottom', 0.0, 0.055, 'hyr_moreu_silver', trim, 'hyr_attus_indigo'),
        B('top', 0.0, 0.024, 'solid', trim),
    ], [
        PN(0.0, 1.0, 'diamond_quilt', stitch, base, 0.14),
    ], fabric='cloth.quilted.diamond')


def _p_bark_leather(base='hyr_bark_wax', trim='hyr_loess'):
    return leathery(P(base, 0.06, [
        B('bottom', 0.0, 0.030, 'solid', trim),
        B('top', 0.0, 0.020, 'solid', trim),
    ], fabric='cloth.oilskin.tarred_seams'))


def _p_metal(col='bronze', trim='hyr_birchtar', fab='metal.bronze'):
    return P(col, 0.03, [
        B('top', 0.0, 0.018, 'solid', trim),
        B('bottom', 0.0, 0.018, 'solid', trim),
    ], fabric=fab)


def _p_porcelain(base='hyr_porcelain', ring='hyr_celadon'):
    return P(base, 0.02, [
        B('top', 0.0, 0.030, 'solid', ring),
        B('bottom', 0.0, 0.030, 'solid', ring),
    ], fabric='metal.chrome')


# ===========================================================================================================
# ZERO-BLEED GEOMETRY HELPERS (RUNBOOK §§1–3 COMPLIANT)
# ===========================================================================================================
def _dense_surface_pts(host_parts):
    """Subdivide host `Part` grids densely (<5 mm spacing) so proud overlays clear every triangle chord."""
    chunks = []
    plist = host_parts if isinstance(host_parts, (list, tuple)) else [host_parts]
    for hp in plist:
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


def _nearest_pt(pts_flat, target):
    idx = int(np.argmin(np.linalg.norm(pts_flat - np.asarray(target, dtype=np.float64), axis=1)))
    return pts_flat[idx].copy()


def _pre_expand_trunk_for_sleeves(trunk_pt, slv_parts):
    """Runbook §2.3: Pre-apply `assemble_garment`'s sleeve-root armscye expansion BEFORE conforming overlays."""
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


def _hyr_sleeves(gid, paint, end='wrist', ease=0.016, ease_end=0.0075, rows=14, n=28, rmax=0.135):
    """Runbook §2.4: 28-col tapered sleeves (`ease=0.016 -> ease_end=0.0075`) tucked cleanly inside cuffs/bracers."""
    out = []
    for s in (L, R):
        a, e, h = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
        if end == 'elbow':
            path = [a, a + (e - a) * 0.90]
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


def _proud_shawl(name, width, paint, host_parts, drop=0.092, scallop=0.0, clearance=0.0098):
    """Runbook §§2.1–2.2: 52-col (`468 < 510` verts) proud rain-shawl / Deco collar / gorget with
    `role='band'`, clamped strictly medial to `abs(J('LeftArm')[0]) - 0.006`, `.no_conform=True`."""
    sh = collar_disc(name, min(float(width), 0.124), paint, drop=min(float(drop), 0.104),
                     rows=9, n=52, scallop=scallop, ease=0.022)
    sh.P[0, :, 2] += 0.006
    sh.P[1, :, 2] += 0.003
    R_s, C_s = sh.P.shape[:2]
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
    """25-col sculpted glazier apron / cyber-formline pectoral panel seated +9.4 mm proud of `[trunk]`."""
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


def _proud_crossed_sash(name, paint, host_parts, width=0.056, clearance=0.0098):
    """64-col proud diagonal warden / smuggler bandolier (`+9.8 mm` proud, `role='band'`, `no_conform=True`)."""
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


def _proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0092):
    """52-col (`364 < 510` verts) proud waist belt/sash (`+9.2 mm` proud, `role='band'`, `no_conform=True`)."""
    z0, z1 = max(float(z_bot), float(z_top)), min(float(z_bot), float(z_top))
    b_pt = torso_tube(name, z0, z1, 0.035, paint, n=52, rows=7, hull_from=z0, role='band')
    surf = _dense_surface_pts(host_parts)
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


def _proud_pectoral_medallion(name, z_pos, radius, paint, host_parts):
    """Seated Crookshore sawn emerald-nephrite pectoral medallion (`role='band'`, `.no_conform=True`,
    `< 6 mm` off chest garment so `Gate 2` chest-button `<= 10.5 mm` and `0` bleed both pass cleanly)."""
    surf = _dense_surface_pts(host_parts)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    y_front = -0.145
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0]) <= radius + 0.018) & (np.abs(surf[:, 2] - z_pos) <= radius + 0.018) & (surf[:, 1] < -0.04)
        if m.any():
            y_front = float(surf[m, 1].min())
    p_ctr = np.array([float(c2[0]), y_front - 0.0048, float(z_pos)], dtype=np.float64)
    med = rosette(name, p_ctr, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]),
                  float(radius), paint, n=14, thick=0.009)
    med.role = 'band'
    med.no_conform = True
    return med


def _push_arm_out(part, side, dr=0.011):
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


def _hyr_pauldrons(gid, plate_paint, trim_paint=None, lames=3, ease=0.024, dr=0.011):
    out = []
    for s in (L, R):
        pts = articulated_pauldron(gid, s, plate_paint, trim_paint=trim_paint, lames=lames, haute_piece=False, ease=ease)
        for pt in pts:
            out.append(_push_arm_out(pt, s, dr=dr))
    return out


def _hyr_sealed_gloves(gid, cuff_paint, hand_paint, finger_paint=None, f0=0.48, ease=0.0155,
                       knuckle_paint=None, ring_paint=None):
    """Runbook §2.4: 28-col matched-skinning cuffs/mitts/bracers (`+7.2..8.2 mm` proud over 7.5 mm tapered sleeves,
    `< 17.5 mm` off bare wrist skin, sealed distal rim, `0` `SLEEVE_IN_GLOVE`)."""
    raw = list(full_gloves(gid, cuff_paint, hand_paint, finger_paint=finger_paint,
                           f0=f0, ease=ease, knuckle_paint=knuckle_paint, ring_paint=ring_paint))
    pts = []
    for pt in raw:
        nm = getattr(pt, 'name', '')
        if '_cuff_' in nm:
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
                    c28.P[r_i] = ctr + d * ((nrm + 0.0082) / np.maximum(nrm, 1e-6))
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
    return pts


def _hyr_trousers(gid, paint, ease=0.010, ease_end=0.0072, bag=0.003, cuff=None):
    """Runbook §3: Tailored highland leggings/breeches (`z_top >= WAIST + 0.020`, ankle `ease_end=0.0072`)."""
    cuff_use = (core.ANKLE + 0.024) if cuff is None else cuff
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cuff_use, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _hyr_boots(gid, sole_paint, shaft_paint, cuff_paint=None, top=0.33, greave_paint=None, trim_paint=None):
    """Runbook §3 (`Gate 7` & `Gate 7B`): Highland boots clearing trouser ankles (`ease_top=0.009`, `<= 22 mm` flare)."""
    bt = list(boots(f'{gid}_ft', sole_paint, shaft_paint, top=top, ease_top=0.009, cuff_paint=cuff_paint or trim_paint))
    if greave_paint is not None:
        gr = list(sculpted_greaves(f'{gid}_gr', greave_paint, trim_paint=trim_paint or sole_paint, poleyn=False, ease=0.014))
        bt.extend(gr)
    return bt


# ===========================================================================================================
# HEADGEAR PRIMITIVES (MATAMPUS HEADBAND, OCCIPITAL CAPS, CLOSED-EYE ETERNIAN ANCESTOR MASKS & KAEN CROWNS)
# ===========================================================================================================
def _skullcap_crown(name, paint, f_brow=0.63, f_low=-0.09, high=1.14, ease=0.019, rows=16, n=40, bulge=0.0, peak_back=0.0):
    """Runbook §3 (`Gate 2E`): Occipital-covering crown sweeping to `f_low = -0.09` (`0 px` `REAR_SCALP_BALD`)
    with front brow `>= max(f_eyes + 0.09, 0.62)` for clean eyeline clearance."""
    a, b, up, bk, left, f_nose, f_eyes, _, _, _ = head_landmarks_exact()
    H = float(np.linalg.norm(b - a))
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.095, 0.63)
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


def _closed_eye_ancestor_faceplate(gid, face_paint, detail_paint, slit_mode='closed_lids', ease=0.017):
    """Censorate-mandated serene closed-eye or slit-veiled metallic Eternian ancestor faceplate."""
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    fp = sculpted_faceplate(
        f'{gid}_face', face_paint, f_top=0.69, f_bot=-0.08, ease=ease,
        span=0.47, rows=15, cols=25,
        brow_relief=0.014, nose_relief=0.020, cheek_relief=0.010,
        chin_relief=0.013, jaw_narrow=0.18,
    )
    parts = [fp]
    Q = fp.P

    def _fp_pt(v_frac, u_frac, out_push=0.0036):
        ri = int(round(np.clip(v_frac, 0.0, 1.0) * (Q.shape[0] - 1)))
        ci = int(round(np.clip(0.5 + 0.5 * u_frac, 0.0, 1.0) * (Q.shape[1] - 1)))
        p = Q[ri, ci]
        d_out = p - np.array([a[0], a[1], p[2]])
        d_out /= max(np.linalg.norm(d_out), 1e-6)
        return p + d_out * out_push

    brow_pts = [_fp_pt(0.24, u, 0.0040) for u in np.linspace(-0.72, 0.72, 7)]
    parts.append(tube(f'{gid}_browbar', brow_pts, 0.0056, detail_paint, n=6, rigid_joint='Head'))
    nose_pts = [_fp_pt(v, 0.0, 0.0038) for v in np.linspace(0.24, 0.58, 4)]
    parts.append(tube(f'{gid}_nosekeel', nose_pts, 0.0046, detail_paint, n=6, rigid_joint='Head'))

    seam_p = P('cybercyan', 0.01) if slit_mode == 'cyber_slit' else P('hyr_birchtar', 0.02)
    if slit_mode in ('slit_veil', 'cyber_slit'):
        seam_pts = [_fp_pt(0.39, u, 0.0042) for u in np.linspace(-0.64, 0.64, 7)]
        parts.append(tube(f'{gid}_slitbar', seam_pts, 0.0046, seam_p, n=6, rigid_joint='Head'))
    else:
        for sgn, tag in ((-1.0, 'l'), (1.0, 'r')):
            lid_pts = [_fp_pt(0.39, sgn * u, 0.0040) for u in np.linspace(0.16, 0.56, 4)]
            parts.append(tube(f'{gid}_closedlid_{tag}', lid_pts, 0.0044, seam_p, n=6, rigid_joint='Head'))

    mouth_pts = [_fp_pt(0.72, u, 0.0035) for u in np.linspace(-0.25, 0.25, 4)]
    parts.append(tube(f'{gid}_mouthseam', mouth_pts, 0.0034, P('hyr_birchtar', 0.02), n=6, rigid_joint='Head'))
    return parts


# ===========================================================================================================
# TWO-SURFACE `_dorsal_pad` (`+12 mm` INNER / `+52 mm` OUTER) & MONOTONIC STATE MANTLE (`Gate 5B` & `5D`)
# ===========================================================================================================
def _mark_rigid_dorsal(parts):
    """Runbook §1.2: Lock all `slot='back'` parts (`no_conform=True`, `role='drape'`) so `Rule D_back` is bypassed."""
    for pt in parts:
        if pt is not None:
            pt.no_conform = True
            pt.role = 'drape'
    return parts


def _dorsal_pad(gid, pad_paint, z_off=-0.012, pad_size=(0.19, 0.040, 0.22), host_torso=None):
    """Runbook §1.2 Exact Two-Surface Saddle Cushion:
    - Inner (anterior) face sits at `+12.0 mm` off bare back skin (`<= 18.0 mm` standalone bare-body check!).
    - Outer (posterior) mounting face sits at `+52..56 mm` off bare back skin AND `>= +12.0 mm` proud behind
      the paired `host_torso` dorsal wall (`0 px` `COAT_THROUGH_BACK`).
    - Zero anterior `pack_straps`, `out=BACK_DIR`, `role='drape'`, `.no_conform=True`."""
    zc = core.CHEST + float(z_off)
    c_sp = spine_at(zc)
    p_bare_c = surface_out(c_sp, BACK_DIR, 0.012, bvh=core.BVH_T)
    xc = float(p_bare_c[0])
    hw = 0.5 * float(pad_size[0])
    hh = 0.5 * float(pad_size[2])

    bare_back = core.CO[
        (core.CO[:, 1] > 0.02)
        & (np.abs(core.CO[:, 0] - xc) <= hw + 0.035)
        & (np.abs(core.CO[:, 2] - zc) <= hh + 0.035)
    ]

    def _bare_y(qx, qz):
        if len(bare_back):
            nb = bare_back[(np.abs(bare_back[:, 0] - qx) <= 0.028) & (np.abs(bare_back[:, 2] - qz) <= 0.028)]
            if len(nb):
                return float(np.percentile(nb[:, 1], 92)) + 0.012
            return float(np.percentile(bare_back[:, 1], 80)) + 0.012
        return float(p_bare_c[1])

    max_bare_y = float(np.percentile(bare_back[:, 1], 95)) if len(bare_back) else (float(p_bare_c[1]) - 0.012)
    y_pad_out = max_bare_y + 0.052

    if host_torso is not None:
        t_surf = _dense_surface_pts(host_torso)
        if t_surf is not None and len(t_surf):
            tm = (
                (t_surf[:, 1] > 0.025)
                & (np.abs(t_surf[:, 0] - xc) <= hw + 0.045)
                & (t_surf[:, 2] >= zc - hh - 0.045)
                & (t_surf[:, 2] <= zc + hh + 0.055)
            )
            if tm.any():
                y_pad_out = max(y_pad_out, float(t_surf[tm, 1].max()) + 0.014)

    rows_p, n_ring = 9, 20
    angs = np.linspace(0.0, 2.0 * math.pi, n_ring, endpoint=False)
    z_levels = [zc + hh * math.cos(math.pi * (0.06 + 0.88 * i / (rows_p - 1))) for i in range(rows_p)]
    r_scales = [math.sin(math.pi * (0.06 + 0.88 * i / (rows_p - 1))) for i in range(rows_p)]

    Q = np.zeros((rows_p, n_ring, 3), dtype=np.float64)
    for i, (rz, rs) in enumerate(zip(z_levels, r_scales)):
        for j, an in enumerate(angs):
            px = xc + math.cos(an) * hw * rs
            s_a = math.sin(an)  # -1 = inner bare-back face, +1 = outer mounting face
            y_in = _bare_y(px, rz)
            y_span = max(0.016, y_pad_out - y_in)
            u_y = 0.5 * (s_a + 1.0)
            py = y_in + y_span * (u_y ** 0.85)
            Q[i, j] = [px, py, rz]

    pad = Part(f'{gid}_dorsal_pad', Q, True, ['body'] * rows_p, pad_paint, rigid_joint='Spine2', role='drape')
    pad.no_conform = True
    return pad, np.array([xc, y_pad_out, zc], dtype=np.float64)


def _seat_on_dorsal(y_surf, depth_y, z_val, x_val=0.0, sink=0.0025):
    """Seat a `blob(..., out=BACK_DIR)` `-2.5 mm` into `y_surf` (`blob` inner face sits at `c_y - 0.125 * depth_y`)."""
    return np.array([float(x_val), float(y_surf) - float(sink) + 0.125 * float(depth_y), float(z_val)], dtype=np.float64)


def _hv_pin_insulator_parts(prefix, base_pt, height=0.145, radius=0.032, n_sheds=3, porc_paint=None, pin_paint=None):
    """Sculpted `Mirabilis` ribbed white/celadon high-voltage porcelain pin-insulator (`3` petticoat sheds on bronze pin)."""
    pp = porc_paint or _p_porcelain('hyr_porcelain', 'hyr_celadon')
    mp = pin_paint or _p_metal('bronze', 'hyr_birchtar')
    p0 = np.asarray(base_pt, dtype=np.float64)
    p1 = p0 + np.array([0.0, 0.0, float(height)])
    pts = [tube(f'{prefix}_pin', [p0, 0.5 * (p0 + p1), p1], 0.0085, mp, n=8, rigid_joint='Spine2')]
    for k in range(n_sheds):
        frac = 0.28 + 0.60 * (k / float(max(n_sheds - 1, 1)))
        pk = p0 + np.array([0.0, 0.0, float(height) * frac])
        rk = float(radius) * (1.0 - 0.12 * k)
        sh = rosette(f'{prefix}_shed{k}', pk, np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]),
                     rk, pp, n=12, thick=0.018, rigid_joint='Spine2')
        pts.append(sh)
    cap = blob(f'{prefix}_cap', p1, (0.024, 0.024, 0.024), mp, n=10, rows=5, out=BACK_DIR, rigid_joint='Spine2')
    pts.append(cap)
    return pts


def _hyr_state_mantle(name, paint, host_torso=None, z_bot=None):
    """Runbook §2.5 (`Gate 5B` `< 36 mm` & `Gate 5D` monotonic lumbar):
    Silver-appliqué & celadon state mantle contoured `+10..18 mm` behind `host_torso` upper back (`< 36 mm` Gate 5B),
    with monotonic posterior slope down to `KNEE + 0.06` (`Gate 5D` clean, `layer=2` `Spine` cloth chains)."""
    zb = (core.KNEE + 0.06) if z_bot is None else z_bot
    pt = cape(name, zb, paint, ease=0.020, flare=0.095, rows=28, n=38, stiff=0.88, back_push=0.0)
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
                                y_hi = max(y_lo + 0.0010, y_tb_base + 0.015)
                                y_want = float(np.clip(py, y_lo, y_hi))
                                y_row[j] = (1.0 - w_u) * py + w_u * y_want
                        if C_p >= 6:
                            y_sm = y_row.copy()
                            y_sm[1:-1] = 0.50 * y_row[1:-1] + 0.25 * (y_row[:-2] + y_row[2:])
                            y_row = y_sm
                        pt.P[k, :, 1] = y_row

    glute_m = (np.abs(core.CO[:, 0]) <= 0.14) & (np.abs(core.CO[:, 2] - z_cr) <= 0.045) & (core.CO[:, 1] > 0.04)
    y_glute = float(core.CO[glute_m, 1].max()) if glute_m.any() else 0.140
    y_target_cr = y_glute + 0.106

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
            t_s = t_mid ** 1.05
            y_ramp = y_anchor + np.maximum(0.028, y_target_cr - y_anchor) * t_s
            pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], y_ramp)
        else:
            t_low = min(1.0, (z_cr - z_r) / 0.65)
            y_cr_row = np.maximum(pt.P[k - 1, :, 1], y_target_cr)
            pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], y_cr_row + 0.022 * t_low)

    for k in range(2, R_p):
        z_r = float(pt.P[k, :, 2].mean())
        if z_r <= core.SHOULDER - 0.045:
            dz_row = max(0.01, float(pt.P[k - 1, :, 2].mean() - z_r))
            max_step = 0.034 * (dz_row / 0.060)
            if z_r >= z_sh_lo:
                min_step = np.where(np.abs(pt.P[k, :, 0]) <= 0.085, -0.004 * (dz_row / 0.060), -0.030)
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
# SINGLE-WALL TORSO BUILDERS (SHORT BENCH TUNICS, KNEE-LENGTH COATS/VESTMENTS, LAMELLAR BRIGANDINE)
# ===========================================================================================================
def _short_tunic_parts(gid, trunk_paint, collar_paint, sleeve_paint, belt_paint,
                       shawl_paint=None, shawl_drop=0.092, sash_paint=None):
    """Runbook §§1.1 & 1.5: Single-wall short tunic (`TOP - 0.004 .. WAIST - 0.060`, `ease=0.024`, zero excess bottom flare)."""
    tunic = torso_tube(f'{gid}_tunic', core.WAIST - 0.060, core.TOP - 0.004,
                       ease=0.024, paint=trunk_paint, n=48, rows=16)
    slvs = _hyr_sleeves(gid, sleeve_paint, end='wrist')
    _pre_expand_trunk_for_sleeves(tunic, slvs)

    hosts = [tunic]
    extras = []
    if shawl_paint is not None:
        sh = _proud_shawl(f'{gid}_shawl', 0.120, shawl_paint, hosts, drop=shawl_drop, scallop=0.012)
        extras.append(sh)
        hosts.append(sh)
    if sash_paint is not None:
        cs = _proud_crossed_sash(f'{gid}_sash', sash_paint, hosts)
        extras.append(cs)
        hosts.append(cs)
    belt = _proud_belt(f'{gid}_belt', core.WAIST - 0.048, core.WAIST + 0.024, belt_paint, hosts)
    return [tunic, stand_collar(gid, collar_paint, high=0.028), *slvs, *extras, belt]


def _long_coat_parts(gid, coat_paint, collar_paint, sleeve_paint, belt_paint,
                     shawl_paint=None, bib_paint=None, sash_paint=None,
                     medallion_paint=None, z_bot_off=-0.050, ease=0.023, flare=0.065):
    """Runbook §3 (`long: True` & `Gate 4`): Single-wall knee-length coat/robe (`KNEE - 0.050`) with cloth skirt."""
    z_bot = core.KNEE + float(z_bot_off)
    coat = torso_tube(f'{gid}_coat', z_bot, core.TOP - 0.004, ease=ease, paint=coat_paint,
                      n=48, hang_from=core.WAIST - 0.02, flare=flare, rows=22)
    slvs = _hyr_sleeves(gid, sleeve_paint, end='wrist')
    _pre_expand_trunk_for_sleeves(coat, slvs)

    hosts = [coat]
    extras = []
    if shawl_paint is not None:
        sh = _proud_shawl(f'{gid}_shawl', 0.118, shawl_paint, hosts, drop=0.090)
        extras.append(sh)
        hosts.append(sh)
    if bib_paint is not None:
        bib = _proud_chest_bib(f'{gid}_bib', core.WAIST + 0.032, core.TOP - 0.082, 0.19, bib_paint, hosts)
        extras.append(bib)
        hosts.append(bib)
    if sash_paint is not None:
        cs = _proud_crossed_sash(f'{gid}_bandolier', sash_paint, hosts)
        extras.append(cs)
        hosts.append(cs)
    belt = _proud_belt(f'{gid}_belt', core.WAIST - 0.046, core.WAIST + 0.028, belt_paint, hosts)
    extras.append(belt)
    if medallion_paint is not None:
        z_med = 0.58 * core.TOP + 0.42 * core.WAIST
        extras.append(_proud_pectoral_medallion(f'{gid}_medallion', z_med, 0.034, medallion_paint, hosts))
    return [coat, stand_collar(gid, collar_paint, high=0.030), *slvs, *extras]


def _brigandine_cuirass_parts(gid, brig_paint, sleeve_paint, gorget_paint, pauldron_paint, belt_paint):
    """Runbook §1.1: Single-wall 48-col lamellar brigandine (`faulds=0`, `TOP - 0.004 .. WAIST - 0.058`)."""
    cuirass = cuirass_plate(
        gid, brig_paint, trim_paint=pauldron_paint, style='gothic',
        z_top=core.TOP - 0.004, z_bot=core.WAIST - 0.058,
        ease=0.012, keel=0.004, faulds=0, n=48, rows=20,
    )[0]
    slvs = _hyr_sleeves(gid, sleeve_paint, end='wrist', ease=0.015, ease_end=0.0075)
    _pre_expand_trunk_for_sleeves(cuirass, slvs)

    bt_pts = _bare_trunk_surface_pts()
    if len(bt_pts):
        bt_tree = cKDTree(bt_pts)
        R_c, C_c = cuirass.P.shape[:2]
        for r_i in range(R_c):
            c2 = spine_at(min(float(cuirass.P[r_i, :, 2].mean()), core.TOP))[:2]
            for c_i in range(C_c):
                pt_v = cuirass.P[r_i, c_i]
                d_b, idx_b = bt_tree.query(pt_v)
                if float(d_b) > 0.0160:
                    b_near = bt_pts[int(idx_b)]
                    v_b = pt_v - b_near
                    nv = float(np.linalg.norm(v_b))
                    if nv > 1e-6:
                        cuirass.P[r_i, c_i] = b_near + (v_b / nv) * 0.0160
                elif float(d_b) < 0.0095:
                    dxy = pt_v[:2] - c2
                    rn = math.hypot(float(dxy[0]), float(dxy[1]))
                    if rn > 1e-6:
                        cuirass.P[r_i, c_i, :2] = c2 + dxy * ((rn + (0.0095 - float(d_b))) / rn)

    gorget = _proud_shawl(f'{gid}_gorget', 0.114, gorget_paint, [cuirass], drop=0.082)
    pauldrons = _hyr_pauldrons(gid, pauldron_paint, trim_paint=gorget_paint, lames=3, ease=0.024, dr=0.011)
    belt = _proud_belt(f'{gid}_belt', core.WAIST - 0.048, core.WAIST + 0.026, belt_paint, [cuirass, gorget])
    return [cuirass, stand_collar(gid, gorget_paint, high=0.028), *slvs, gorget, *pauldrons, belt]


# ===========================================================================================================
# ALL 10 HAYRANT TIERS BUILDER (`mpfb_male` & `mpfb_female`)
# ===========================================================================================================
def build_hayrant_body(body):
    set_body(body)
    sex = 'm' if body == 'mpfb_male' else 'f'
    entries = []

    def add(gid, label, slot, parts, covers_hair=False, covers_face=False, open_torso=False, legged=False):
        ent = _hyr_assemble(
            gid, label, slot, parts,
            covers_hair=covers_hair, covers_face=covers_face,
            open_torso=open_torso, legged=legged,
        )
        ent['_body'] = body
        entries.append(ent)
        return ent

    a_h, b_h, up_h, bk_h, lf_h, f_ns, f_ey, f_br, f_cr, x_ey = head_landmarks_exact()
    fwd_h = -bk_h
    rgt_h = -lf_h

    # -------------------------------------------------------------------------------------------------------
    # 1. `yaodong_terrace_farmer` (0.20) — Loess-Bench Dustmillet & Wallhemp Farmer
    # -------------------------------------------------------------------------------------------------------
    t1_band = head_rings(f'hyr_{sex}_t1_mb', 0.67, 0.73, 0.0055,
                         _p_moreu_attus('hyr_attus_indigo', 'silver', 'hyr_broom'), n=40, rows=5)
    t1_band.rigid_joint = 'Head'
    p_mb_f = _nearest_pt(t1_band.P.reshape(-1, 3), a_h + (b_h - a_h) * 0.70 + fwd_h * 0.12)
    t1_knot = rosette(f'hyr_{sex}_t1_knot', p_mb_f + fwd_h * 0.0025, fwd_h, rgt_h, 0.016,
                      _p_metal('silver', 'hyr_attus_indigo', 'metal.iron'), n=10, thick=0.007, rigid_joint='Head')
    add(f'hyr_{sex}_farmer_matampus', 'Embroidered Ainu Matampus Headband', 'head',
        [t1_band, t1_knot], covers_hair=False, covers_face=False)

    t1_torso = _short_tunic_parts(
        f'hyr_{sex}_t1_tn',
        _p_plaid('hyr_loess', 'hyr_broom'),
        P('hyr_attus_indigo', 0.04, [B('top', 0.0, 0.03, 'solid', 'silver')], fabric=COTTON),
        P('hyr_loess', 0.05, [B('bottom', 0.0, 0.05, 'hyr_moreu_silver', 'silver', 'hyr_attus_indigo')], fabric=COTTON),
        P('hyr_woad', 0.05, [B('top', 0.0, 0.03, 'solid', 'hyr_broom'), B('bottom', 0.0, 0.03, 'solid', 'hyr_broom')], fabric=WOOL),
    )
    add(f'hyr_{sex}_farmer_attus', 'Highland Loess & Woad Plaid Attus Tunic', 'torso', t1_torso)
    add(f'hyr_{sex}_farmer_wraps', 'Wallhemp & Birch-Tar Harvest Wrist-Wraps', 'gloves',
        _hyr_sealed_gloves(f'hyr_{sex}_t1_gl', _p_moreu_attus('hyr_attus_indigo', 'silver', 'hyr_loess'),
                           _p_bark_leather('hyr_larch', 'hyr_loess')))
    add(f'hyr_{sex}_farmer_leggings', 'Quilted Loess & Birch-Tar Hos Leggings', 'legs',
        _hyr_trousers(f'hyr_{sex}_t1_lg', _p_quilt('hyr_birchtar', 'hyr_loess', 'silver')), legged=True)
    add(f'hyr_{sex}_farmer_shoes', 'Steamed-Larch & Rawhide Terrace Shoes', 'feet',
        _hyr_boots(f'hyr_{sex}_t1_ft', _p_bark_leather('hyr_birchtar', 'hyr_larch'),
                   _p_bark_leather('hyr_larch', 'hyr_loess'), top=0.28))

    t1_pad, t1_out = _dorsal_pad(f'hyr_{sex}_t1_bk', _p_bark_leather('hyr_larch', 'hyr_loess'), host_torso=t1_torso)
    hod_sz = (0.21, 0.088, 0.25)
    c_hod = _seat_on_dorsal(t1_out[1], hod_sz[1], t1_out[2], sink=0.003)
    grain_c = np.array([0.0, float(c_hod[1]) + 0.004, float(c_hod[2]) + 0.112])
    t1_back = _mark_rigid_dorsal([
        t1_pad,
        blob(f'hyr_{sex}_t1_hod', c_hod, hod_sz, P('hyr_larch', 0.06, [B('top', 0.0, 0.04, 'solid', 'hyr_birchtar')], fabric='straw.plaited'),
             n=18, rows=9, out=BACK_DIR, rigid_joint='Spine2'),
        blob(f'hyr_{sex}_t1_millet', grain_c, (0.17, 0.068, 0.056), P('hyr_broom', 0.07, fabric='straw.plaited'),
             n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2'),
    ])
    add(f'hyr_{sex}_farmer_hod', 'Steamed-Larch Dustmillet Dorsal Hod', 'back', t1_back)

    # -------------------------------------------------------------------------------------------------------
    # 2. `kep_saltpeter_miner` (0.13) — Kep-Kotan Saltpeter Cave & Ore Delver
    # -------------------------------------------------------------------------------------------------------
    t2_bowl = _skullcap_crown(f'hyr_{sex}_t2_bw', _p_bark_leather('hyr_birchtar', 'bronze'),
                              f_brow=0.63, f_low=-0.09, high=1.15, ease=0.019)
    t2_brim = brim(f'hyr_{sex}_t2_br', 0.63, 0.042, _p_metal('bronze', 'hyr_birchtar'),
                   ease=0.017, rows=4, n=40, droop=0.012)
    p_lamp = _nearest_pt(t2_bowl.P.reshape(-1, 3), a_h + (b_h - a_h) * 0.78 + fwd_h * 0.12)
    t2_boss = rosette(f'hyr_{sex}_t2_boss', p_lamp + fwd_h * 0.003, fwd_h, rgt_h, 0.026,
                      _p_celadon_kaen('hyr_celadon', 'bronze'), n=12, thick=0.014, rigid_joint='Head')
    t2_glow = rosette(f'hyr_{sex}_t2_lens', p_lamp + fwd_h * 0.010, fwd_h, rgt_h, 0.014,
                      P('amber', 0.02), n=10, thick=0.008, rigid_joint='Head')
    add(f'hyr_{sex}_miner_helm', 'Leather & Bronze Miner Helm with Celadon Lamp-Boss', 'head',
        [t2_bowl, t2_brim, t2_boss, t2_glow], covers_hair=True, covers_face=False)

    t2_torso = _short_tunic_parts(
        f'hyr_{sex}_t2_ct',
        _p_quilt('hyr_birchtar', 'hyr_larch', 'bronze'),
        _p_bark_leather('hyr_bark_wax', 'bronze'),
        _p_quilt('hyr_bark_wax', 'hyr_birchtar', 'bronze'),
        _p_bark_leather('hyr_birchtar', 'bronze'),
        shawl_paint=_p_bark_leather('hyr_larch', 'bronze'),
        shawl_drop=0.088,
    )
    add(f'hyr_{sex}_miner_coat', 'Quilted Birch-Tar & Larch-Bark Delver Coat', 'torso', t2_torso)
    add(f'hyr_{sex}_miner_mitts', 'Heavy Birch-Tar & Bronze-Knuckle Ore Mitts', 'gloves',
        _hyr_sealed_gloves(f'hyr_{sex}_t2_gl', _p_bark_leather('hyr_birchtar', 'bronze'),
                           _p_bark_leather('hyr_larch', 'hyr_birchtar'),
                           knuckle_paint=_p_metal('bronze', 'hyr_birchtar')))
    add(f'hyr_{sex}_miner_breeches', 'Saltpeter-Cured Tarred Adit Breeches', 'legs',
        _hyr_trousers(f'hyr_{sex}_t2_lg', _p_bark_leather('hyr_megabreccia', 'hyr_birchtar')), legged=True)
    add(f'hyr_{sex}_miner_boots', 'Iron-Shod Kep-Kotan Adit Boots', 'feet',
        _hyr_boots(f'hyr_{sex}_t2_ft', _p_metal('iron', 'hyr_birchtar', 'metal.iron'),
                   _p_bark_leather('hyr_birchtar', 'bronze'), top=0.34))

    t2_pad, t2_out = _dorsal_pad(f'hyr_{sex}_t2_bk', _p_bark_leather('hyr_birchtar', 'bronze'), host_torso=t2_torso)
    pan_sz = (0.21, 0.086, 0.24)
    c_pan = _seat_on_dorsal(t2_out[1], pan_sz[1], t2_out[2] - 0.006, sink=0.003)
    c_ore = np.array([-0.036, float(c_pan[1]) + 0.008, float(c_pan[2]) + 0.112])
    c_salt = np.array([0.042, float(c_pan[1]) + 0.010, float(c_pan[2]) + 0.114])
    t2_back = _mark_rigid_dorsal([
        t2_pad,
        blob(f'hyr_{sex}_t2_pan', c_pan, pan_sz, _p_bark_leather('hyr_larch', 'bronze'),
             n=18, rows=9, out=BACK_DIR, rigid_joint='Spine2'),
        blob(f'hyr_{sex}_t2_breccia', c_ore, (0.095, 0.062, 0.064), P('hyr_megabreccia', 0.06),
             n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2'),
        blob(f'hyr_{sex}_t2_niter', c_salt, (0.088, 0.060, 0.066), P('hyr_saltpeter', 0.03),
             n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2'),
        tube(f'hyr_{sex}_t2_pick', [
            np.array([-0.092, float(c_pan[1]) + 0.022, float(c_pan[2]) - 0.095]),
            np.array([0.092, float(c_pan[1]) + 0.022, float(c_pan[2]) + 0.085]),
        ], 0.012, _p_metal('bronze', 'hyr_birchtar'), n=8, rigid_joint='Spine2'),
    ])
    add(f'hyr_{sex}_miner_pannier', 'Megabreccia & Saltpeter Dorsal Pannier', 'back', t2_back)

    # -------------------------------------------------------------------------------------------------------
    # 3. `sheritu_flume_logger` (0.12) — Sheritu Fur-Larch Timber-Flume Driver
    # -------------------------------------------------------------------------------------------------------
    t3_cap = _skullcap_crown(f'hyr_{sex}_t3_cp', _p_bark_leather('hyr_larch', 'hyr_loess'),
                             f_brow=0.63, f_low=-0.09, high=1.15, ease=0.019, bulge=0.008)
    t3_fur = crown_band(f'hyr_{sex}_t3_fur', P('hyr_loess', 0.08, fabric=WOOL),
                        f0=0.62, f1=0.72, ease=0.022, flare=0.005, rows=5, n=40)
    add(f'hyr_{sex}_logger_cap', 'Fur-Trimmed Larch-Bark Occipital Cap', 'head',
        [t3_cap, t3_fur], covers_hair=True, covers_face=False)

    t3_torso = _short_tunic_parts(
        f'hyr_{sex}_t3_tn',
        _p_bark_leather('hyr_larch', 'hyr_broom'),
        _p_moreu_attus('hyr_attus_indigo', 'silver', 'hyr_loess'),
        _p_plaid('hyr_woad', 'hyr_broom'),
        _p_bark_leather('hyr_birchtar', 'silver'),
        shawl_paint=_p_moreu_attus('hyr_attus_indigo', 'silver', 'hyr_loess'),
        shawl_drop=0.100,
    )
    add(f'hyr_{sex}_logger_tunic', 'Waxed Larch-Bark Tunic & Moreu Rain-Shawl', 'torso', t3_torso)
    add(f'hyr_{sex}_logger_gauntlets', 'Pitch-Waxed Larch-Hide Flume Gauntlets', 'gloves',
        _hyr_sealed_gloves(f'hyr_{sex}_t3_gl', _p_bark_leather('hyr_bark_wax', 'silver'),
                           _p_bark_leather('hyr_birchtar', 'hyr_larch')))
    add(f'hyr_{sex}_logger_leggings', 'Oiled Highland Plaid & Bark Flume Trousers', 'legs',
        _hyr_trousers(f'hyr_{sex}_t3_lg', _p_plaid('hyr_larch', 'hyr_woad')), legged=True)
    add(f'hyr_{sex}_logger_crag_boots', 'Bronze-Spiked Sheritu Crag & Flume Boots', 'feet',
        _hyr_boots(f'hyr_{sex}_t3_ft', _p_metal('bronze', 'hyr_birchtar'),
                   _p_bark_leather('hyr_bark_wax', 'bronze'), top=0.35,
                   greave_paint=_p_bark_leather('hyr_birchtar', 'bronze'),
                   trim_paint=_p_metal('bronze', 'hyr_birchtar')))

    t3_pad, t3_out = _dorsal_pad(f'hyr_{sex}_t3_bk', _p_bark_leather('hyr_larch', 'bronze'), host_torso=t3_torso)
    rig_sz = (0.19, 0.056, 0.23)
    c_rig = _seat_on_dorsal(t3_out[1], rig_sz[1], t3_out[2], sink=0.003)
    y_rig_out = float(c_rig[1]) + 0.44 * rig_sz[1]
    coil_pts = [
        np.array([0.072 * math.sin(th), y_rig_out + 0.008, float(c_rig[2]) + 0.072 * math.cos(th)])
        for th in np.linspace(0.0, 2.0 * math.pi, 17)
    ]
    t3_back = _mark_rigid_dorsal([
        t3_pad,
        blob(f'hyr_{sex}_t3_frame', c_rig, rig_sz, _p_bark_leather('hyr_larch', 'hyr_birchtar'),
             n=16, rows=8, out=BACK_DIR, rigid_joint='Spine2'),
        tube(f'hyr_{sex}_t3_cable', coil_pts, 0.013, _p_metal('bronze', 'hyr_birchtar'), n=8, rigid_joint='Spine2'),
        tube(f'hyr_{sex}_t3_logdog', [
            np.array([-0.065, y_rig_out + 0.014, float(c_rig[2]) - 0.105]),
            np.array([0.0, y_rig_out + 0.018, float(c_rig[2]) + 0.115]),
            np.array([0.058, y_rig_out + 0.012, float(c_rig[2]) + 0.085]),
        ], 0.011, _p_metal('iron', 'hyr_birchtar', 'metal.iron'), n=8, rigid_joint='Spine2'),
    ])
    add(f'hyr_{sex}_logger_rig', 'Bronze Cable-Hook & Log-Dog Dorsal Rig', 'back', t3_back)

    # -------------------------------------------------------------------------------------------------------
    # 4. `mirabilis_insulator_glazier` (0.11) — Mirabilis Celadon & HV Porcelain Insulator Kiln-Wright
    # -------------------------------------------------------------------------------------------------------
    t4_cap = _skullcap_crown(f'hyr_{sex}_t4_cp', _p_moreu_attus('hyr_attus_indigo', 'silver', 'hyr_celadon'),
                             f_brow=0.63, f_low=-0.09, high=1.15, ease=0.019)
    t4_band = crown_band(f'hyr_{sex}_t4_bd', _p_celadon_kaen('hyr_celadon', 'silver'),
                         f0=0.62, f1=0.71, ease=0.021, flare=0.004, rows=5, n=40)
    add(f'hyr_{sex}_glazier_cap', 'Celadon-Trimmed Mirabilis Kiln Cap', 'head',
        [t4_cap, t4_band], covers_hair=True, covers_face=False)

    t4_torso = _long_coat_parts(
        f'hyr_{sex}_t4_ct',
        _p_moreu_attus('hyr_attus_indigo', 'silver', 'hyr_celadon'),
        _p_celadon_kaen('hyr_celadon', 'bronze'),
        P('hyr_attus_indigo', 0.04, [B('bottom', 0.0, 0.05, 'solid', 'hyr_celadon')], fabric=COTTON),
        _p_metal('bronze', 'hyr_celadon'),
        bib_paint=_p_celadon_kaen('hyr_porcelain', 'hyr_celadon'),
        z_bot_off=-0.050,
    )
    add(f'hyr_{sex}_glazier_apron_coat', 'Silver-Applique & Celadon Kiln-Wright Apron-Coat', 'torso', t4_torso)
    add(f'hyr_{sex}_glazier_mitts', 'Kaolin & Celadon Muffle Kiln Mitts', 'gloves',
        _hyr_sealed_gloves(f'hyr_{sex}_t4_gl', P('hyr_porcelain', 0.04, [B('top', 0.0, 0.03, 'solid', 'hyr_celadon')], fabric=COTTON),
                           _p_bark_leather('hyr_loess', 'hyr_celadon')))
    add(f'hyr_{sex}_glazier_trousers', 'Indigo Attus Kiln-Wright Trousers', 'legs',
        _hyr_trousers(f'hyr_{sex}_t4_lg', P('hyr_attus_indigo', 0.04, fabric=COTTON)), legged=True)
    add(f'hyr_{sex}_glazier_boots', 'Ash-Soled Mirabilis Kiln Boots', 'feet',
        _hyr_boots(f'hyr_{sex}_t4_ft', _p_bark_leather('hyr_birchtar', 'hyr_celadon'),
                   _p_bark_leather('hyr_megabreccia', 'hyr_celadon'), top=0.32))

    t4_pad, t4_out = _dorsal_pad(f'hyr_{sex}_t4_bk', _p_bark_leather('hyr_larch', 'bronze'), host_torso=t4_torso)
    rk_sz = (0.22, 0.052, 0.24)
    c_rk = _seat_on_dorsal(t4_out[1], rk_sz[1], t4_out[2] - 0.010, sink=0.003)
    y_rk_out = float(c_rk[1]) + 0.44 * rk_sz[1]
    t4_ins_parts = [
        t4_pad,
        blob(f'hyr_{sex}_t4_rack', c_rk, rk_sz, _p_bark_leather('hyr_larch', 'bronze'),
             n=16, rows=8, out=BACK_DIR, rigid_joint='Spine2'),
    ]
    for idx_i, xo in enumerate((-0.064, 0.0, 0.064)):
        p_ins = np.array([xo, y_rk_out + 0.012, float(c_rk[2]) - 0.055])
        porc_c = 'hyr_porcelain' if idx_i != 1 else 'hyr_celadon'
        ring_c = 'hyr_celadon' if idx_i != 1 else 'hyr_porcelain'
        t4_ins_parts.extend(_hv_pin_insulator_parts(
            f'hyr_{sex}_t4_ins{idx_i}', p_ins, height=0.155, radius=0.028, n_sheds=3,
            porc_paint=_p_porcelain(porc_c, ring_c),
        ))
    add(f'hyr_{sex}_glazier_insulator_rack', 'Mirabilis 3-Pin HV Porcelain Insulator Rack', 'back',
        _mark_rigid_dorsal(t4_ins_parts))

    # -------------------------------------------------------------------------------------------------------
    # 5. `kuran_horu_burgher` (0.12) — Kuran-Horu Hybrid Town Factor & Plaid Weaver
    # -------------------------------------------------------------------------------------------------------
    t5_cap = _skullcap_crown(f'hyr_{sex}_t5_cp', _p_moreu_attus('hyr_attus_indigo', 'silver', 'gold'),
                             f_brow=0.63, f_low=-0.09, high=1.16, ease=0.019, peak_back=-0.012)
    t5_band = crown_band(f'hyr_{sex}_t5_bd', _p_cyber_formline('hyr_birchtar', 'silver', 'a', 'hyr_celadon'),
                         f0=0.62, f1=0.72, ease=0.021, flare=0.004, rows=5, n=40)
    p_b5 = _nearest_pt(t5_band.P.reshape(-1, 3), a_h + (b_h - a_h) * 0.68 + fwd_h * 0.12)
    t5_seal = rosette(f'hyr_{sex}_t5_seal', p_b5 + fwd_h * 0.003, fwd_h, rgt_h, 0.018,
                      _p_metal('bronze', 'silver'), n=10, thick=0.008, rigid_joint='Head')
    add(f'hyr_{sex}_burgher_cap', 'Stepped Eternian-Ainu Town Factor Cap', 'head',
        [t5_cap, t5_band, t5_seal], covers_hair=True, covers_face=False)

    t5_torso = _long_coat_parts(
        f'hyr_{sex}_t5_ct',
        _p_moreu_attus('hyr_attus_indigo', 'silver', 'hyr_celadon', fabric='cloth.silk'),
        _p_cyber_formline('hyr_birchtar', 'silver', 'a', 'hyr_celadon'),
        _p_plaid('hyr_woad', 'hyr_broom'),
        _p_metal('silver', 'hyr_celadon', 'metal.iron'),
        shawl_paint=_p_cyber_formline('hyr_attus_indigo', 'silver', 'b', 'hyr_celadon'),
        medallion_paint=P('hyr_nephrite', 0.02, [B('top', 0.0, 0.03, 'solid', 'gold')], fabric='metal.chrome'),
        z_bot_off=-0.050,
    )
    add(f'hyr_{sex}_burgher_coat', 'Indigo Silver-Applique & Nephrite Medallion Coat', 'torso', t5_torso)
    add(f'hyr_{sex}_burgher_cuffs', 'Silver-Applique Indigo Town Cuffs', 'gloves',
        _hyr_sealed_gloves(f'hyr_{sex}_t5_gl', _p_moreu_attus('hyr_attus_indigo', 'silver', 'hyr_celadon'),
                           P('hyr_birchtar', 0.04, fabric='cloth.silk'),
                           ring_paint=_p_metal('silver', 'hyr_birchtar', 'metal.iron')))
    add(f'hyr_{sex}_burgher_trousers', 'Tailored Kuran-Horu Highland Plaid Trousers', 'legs',
        _hyr_trousers(f'hyr_{sex}_t5_lg', _p_plaid('hyr_woad', 'hyr_loess')), legged=True)
    add(f'hyr_{sex}_burgher_boots', 'Celadon-Piped Birch-Tar Town Boots', 'feet',
        _hyr_boots(f'hyr_{sex}_t5_ft', _p_bark_leather('hyr_birchtar', 'hyr_celadon'),
                   _p_bark_leather('hyr_birchtar', 'silver'), top=0.33))

    t5_pad, t5_out = _dorsal_pad(f'hyr_{sex}_t5_bk', _p_bark_leather('hyr_birchtar', 'silver'), host_torso=t5_torso)
    ch_sz = (0.21, 0.084, 0.24)
    c_ch = _seat_on_dorsal(t5_out[1], ch_sz[1], t5_out[2], sink=0.003)
    y_ch_out = float(c_ch[1]) + 0.44 * ch_sz[1]
    t5_back = _mark_rigid_dorsal([
        t5_pad,
        blob(f'hyr_{sex}_t5_chest', c_ch, ch_sz, _p_bark_leather('hyr_larch', 'silver'),
             n=18, rows=9, out=BACK_DIR, rigid_joint='Spine2'),
        rosette(f'hyr_{sex}_t5_jade', np.array([0.0, y_ch_out + 0.004, float(c_ch[2]) + 0.010]),
                BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.044,
                P('hyr_nephrite', 0.02, [B('top', 0.0, 0.03, 'solid', 'silver')], fabric='metal.chrome'),
                n=12, thick=0.012, rigid_joint='Spine2'),
        blob(f'hyr_{sex}_t5_bolt', np.array([0.0, float(c_ch[1]) + 0.010, float(c_ch[2]) + 0.118]),
             (0.18, 0.056, 0.054), _p_plaid('hyr_loess', 'hyr_broom'),
             n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2'),
    ])
    add(f'hyr_{sex}_burgher_chest', 'Nephrite-Inlaid Ledger & Plaid Sample Chest', 'back', t5_back)

    # -------------------------------------------------------------------------------------------------------
    # 6. `cyber_totem_tuner` (0.08) — Sutar-Pira Cyber-Totem & Seismic-Chime Ritualist (`covers_face=True`)
    # -------------------------------------------------------------------------------------------------------
    t6_dome = _skullcap_crown(f'hyr_{sex}_t6_dm', _p_cyber_formline('hyr_birchtar', 'gold', 'c', 'cybercyan'),
                              f_brow=0.63, f_low=-0.09, high=1.16, ease=0.020)
    t6_face = _closed_eye_ancestor_faceplate(
        f'hyr_{sex}_t6_mk', _p_metal('bronze', 'gold'), _p_metal('gold', 'cybercyan', 'metal.gold'),
        slit_mode='cyber_slit', ease=0.017,
    )
    t6_head_parts = [t6_dome, *t6_face]
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        p_jk = _nearest_pt(t6_dome.P.reshape(-1, 3), a_h + (b_h - a_h) * 0.56 + lf_h * (sgn * 0.10))
        t6_head_parts.append(rosette(f'hyr_{sex}_t6_jack_{tag}', p_jk + lf_h * (sgn * 0.003), lf_h * sgn, fwd_h,
                                     0.020, _p_porcelain('hyr_porcelain', 'cybercyan'), n=10, thick=0.012, rigid_joint='Head'))
    p_apex6 = _nearest_pt(t6_dome.P.reshape(-1, 3), b_h + up_h * 0.03)
    t6_head_parts.append(rosette(f'hyr_{sex}_t6_shed', p_apex6 + up_h * 0.008, up_h, rgt_h,
                                 0.032, _p_porcelain('hyr_porcelain', 'gold'), n=12, thick=0.016, rigid_joint='Head'))
    add(f'hyr_{sex}_tuner_mask_crown', 'Serene Closed-Eye Bronze Ancestor Cyber-Totem Mask-Crown', 'head',
        t6_head_parts, covers_hair=True, covers_face=True)

    t6_torso = _long_coat_parts(
        f'hyr_{sex}_t6_vt',
        _p_cyber_formline('hyr_birchtar', 'gold', 'a', 'cybercyan'),
        _p_metal('bronze', 'cybercyan'),
        _p_cyber_formline('hyr_attus_indigo', 'cybercyan', 'c', 'gold'),
        _p_metal('bronze', 'gold'),
        shawl_paint=_p_cyber_formline('hyr_birchtar', 'gold', 'b', 'hyr_celadon'),
        bib_paint=_p_cyber_formline('hyr_attus_indigo', 'cybercyan', 'c', 'gold'),
        z_bot_off=-0.050,
    )
    add(f'hyr_{sex}_tuner_vestment', 'Sutar-Pira Gold & Cyan Cyber-Formline Vestment', 'torso', t6_torso)
    add(f'hyr_{sex}_tuner_cuffs', 'Bronze & Cyan PCB-Trace Ritualist Cuffs', 'gloves',
        _hyr_sealed_gloves(f'hyr_{sex}_t6_gl', _p_cyber_formline('hyr_birchtar', 'cybercyan', 'c', 'gold'),
                           _p_metal('bronze', 'hyr_birchtar'),
                           ring_paint=_p_metal('gold', 'cybercyan', 'metal.gold')))
    add(f'hyr_{sex}_tuner_trousers', 'Birch-Tar & Indigo Busbar Ritualist Trousers', 'legs',
        _hyr_trousers(f'hyr_{sex}_t6_lg', P('hyr_birchtar', 0.04, fabric='cloth.silk')), legged=True)
    add(f'hyr_{sex}_tuner_boots', 'Porcelain-Studded Bronze Ritualist Boots', 'feet',
        _hyr_boots(f'hyr_{sex}_t6_ft', _p_metal('bronze', 'hyr_birchtar'),
                   _p_bark_leather('hyr_birchtar', 'gold'), top=0.34))

    t6_pad, t6_out = _dorsal_pad(f'hyr_{sex}_t6_bk', _p_metal('bronze', 'hyr_birchtar'), host_torso=t6_torso)
    bus_sz = (0.20, 0.062, 0.24)
    c_bus = _seat_on_dorsal(t6_out[1], bus_sz[1], t6_out[2], sink=0.003)
    y_bus_out = float(c_bus[1]) + 0.44 * bus_sz[1]
    t6_back_parts = [
        t6_pad,
        blob(f'hyr_{sex}_t6_bus', c_bus, bus_sz, _p_metal('hyr_titanium', 'bronze', 'metal.iron'),
             n=16, rows=8, out=BACK_DIR, rigid_joint='Spine2'),
        tube(f'hyr_{sex}_t6_xarm', [
            np.array([-0.115, y_bus_out + 0.012, float(c_bus[2]) + 0.105]),
            np.array([0.0, y_bus_out + 0.014, float(c_bus[2]) + 0.108]),
            np.array([0.115, y_bus_out + 0.012, float(c_bus[2]) + 0.105]),
        ], 0.011, _p_metal('bronze', 'gold'), n=8, rigid_joint='Spine2'),
    ]
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        t6_back_parts.extend(_hv_pin_insulator_parts(
            f'hyr_{sex}_t6_ins_{tag}',
            np.array([sgn * 0.095, y_bus_out + 0.012, float(c_bus[2]) + 0.105]),
            height=0.105, radius=0.024, n_sheds=2,
        ))
        # Suspended sawn emerald-nephrite seismic chime bar below crossarm
        p_ch0 = np.array([sgn * 0.052, y_bus_out + 0.014, float(c_bus[2]) + 0.098])
        p_ch1 = np.array([sgn * 0.052, y_bus_out + 0.014, float(c_bus[2]) - 0.075])
        t6_back_parts.append(tube(f'hyr_{sex}_t6_chime_{tag}', [p_ch0, 0.5 * (p_ch0 + p_ch1), p_ch1],
                                  0.013, P('hyr_nephrite', 0.02, fabric='metal.chrome'), n=8, rigid_joint='Spine2'))
    add(f'hyr_{sex}_tuner_chime_rig', 'Pneumatic Copper-Conduit & Nephrite Seismic-Chime Rig', 'back',
        _mark_rigid_dorsal(t6_back_parts))

    # -------------------------------------------------------------------------------------------------------
    # 7. `yeti_watch_soldier` (0.10) — Outer-Wall Yeti-Watch & Veilpass Auxiliary (`covers_face=True`)
    # -------------------------------------------------------------------------------------------------------
    t7_helm = _skullcap_crown(f'hyr_{sex}_t7_hm', _p_celadon_kaen('hyr_celadon', 'bronze'),
                              f_brow=0.63, f_low=-0.10, high=1.16, ease=0.020)
    t7_face = _closed_eye_ancestor_faceplate(
        f'hyr_{sex}_t7_vs', _p_metal('bronze', 'hyr_celadon'), _p_metal('silver', 'hyr_birchtar', 'metal.iron'),
        slit_mode='closed_lids', ease=0.017,
    )
    t7_trim = crown_band(f'hyr_{sex}_t7_tr', P('hyr_saltpeter', 0.07, fabric=WOOL),
                         f0=0.62, f1=0.71, ease=0.022, flare=0.005, rows=5, n=40)
    add(f'hyr_{sex}_soldier_helm', 'Closed-Eye Bronze-Visor Highland Yeti-Watch Helmet', 'head',
        [t7_helm, t7_trim, *t7_face], covers_hair=True, covers_face=True)

    t7_torso = _brigandine_cuirass_parts(
        f'hyr_{sex}_t7_br',
        _p_celadon_kaen('hyr_celadon', 'bronze'),
        _p_quilt('hyr_saltpeter', 'silver', 'hyr_attus_indigo'),
        _p_moreu_attus('hyr_attus_indigo', 'silver', 'bronze'),
        _p_metal('bronze', 'hyr_celadon'),
        _p_metal('bronze', 'silver'),
    )
    add(f'hyr_{sex}_soldier_brigandine', 'Quilted Moreu & Celadon-Lacquered Lamellar Brigandine', 'torso', t7_torso)
    add(f'hyr_{sex}_soldier_bracers', 'Sealed Celadon-Lacquered Lamellar Bracers', 'gloves',
        _hyr_sealed_gloves(f'hyr_{sex}_t7_gl', _p_celadon_kaen('hyr_celadon', 'bronze'),
                           _p_bark_leather('hyr_birchtar', 'bronze'),
                           knuckle_paint=_p_metal('bronze', 'hyr_celadon')))
    add(f'hyr_{sex}_soldier_trousers', 'Quilted Moreu-Hemmed Winter Watch Trousers', 'legs',
        _hyr_trousers(f'hyr_{sex}_t7_lg', _p_quilt('hyr_attus_indigo', 'silver', 'hyr_celadon')), legged=True)
    add(f'hyr_{sex}_soldier_boots', 'Celadon-Greaved Highland Yeti-Watch Boots', 'feet',
        _hyr_boots(f'hyr_{sex}_t7_ft', _p_bark_leather('hyr_birchtar', 'bronze'),
                   _p_bark_leather('hyr_larch', 'hyr_celadon'), top=0.35,
                   greave_paint=_p_celadon_kaen('hyr_celadon', 'bronze'),
                   trim_paint=_p_metal('bronze', 'hyr_birchtar')))

    t7_pad, t7_out = _dorsal_pad(f'hyr_{sex}_t7_bk', _p_bark_leather('hyr_birchtar', 'bronze'), host_torso=t7_torso)
    qb_sz = (0.17, 0.074, 0.25)
    c_qb = _seat_on_dorsal(t7_out[1], qb_sz[1], t7_out[2], sink=0.003)
    sh_sz = (0.078, 0.028, 0.24)
    t7_back = [
        t7_pad,
        blob(f'hyr_{sex}_t7_qbox', c_qb, qb_sz, _p_celadon_kaen('hyr_birchtar', 'hyr_celadon'),
             n=16, rows=8, out=BACK_DIR, rigid_joint='Spine2'),
    ]
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        t7_back.append(blob(f'hyr_{sex}_t7_snowshoe_{tag}',
                            _seat_on_dorsal(t7_out[1], sh_sz[1], t7_out[2] + 0.006, x_val=sgn * 0.074, sink=0.003),
                            sh_sz, _p_bark_leather('hyr_larch', 'silver'),
                            n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2'))
    for k_arr, xo_a in enumerate((-0.026, 0.0, 0.026)):
        t7_back.append(tube(f'hyr_{sex}_t7_arrow{k_arr}', [
            np.array([xo_a, float(c_qb[1]) + 0.010, float(c_qb[2]) + 0.085]),
            np.array([xo_a + 0.012, float(c_qb[1]) + 0.014, float(c_qb[2]) + 0.185]),
        ], 0.0065, P('hyr_saltpeter', 0.03), n=6, rigid_joint='Spine2'))
    add(f'hyr_{sex}_soldier_quiver_pack', 'Yumi Quiver & Bent-Larch Snowshoe Dorsal Pack', 'back',
        _mark_rigid_dorsal(t7_back))

    # -------------------------------------------------------------------------------------------------------
    # 8. `censorate_pass_picket` (0.08) — Anti-Smuggling Censorate Veilpass Warden (`covers_face=True`)
    # -------------------------------------------------------------------------------------------------------
    t8_helm = _skullcap_crown(f'hyr_{sex}_t8_hm', _p_cyber_formline('hyr_birchtar', 'silver', 'b', 'hyr_celadon'),
                              f_brow=0.63, f_low=-0.10, high=1.17, ease=0.020)
    t8_crest = crest(f'hyr_{sex}_t8_cr', 0.044, _p_metal('silver', 'hyr_celadon', 'metal.iron'),
                     rows=6, cols=18, sweep=0.045, a0=-0.85, a1=1.75, base_ease=0.016, thick=0.010, host_part=t8_helm)
    t8_face = _closed_eye_ancestor_faceplate(
        f'hyr_{sex}_t8_fp', _p_metal('silver', 'hyr_birchtar', 'metal.iron'),
        _p_metal('hyr_pewter', 'hyr_celadon', 'metal.iron'),
        slit_mode='slit_veil', ease=0.017,
    )
    add(f'hyr_{sex}_picket_helm', 'Slit-Veiled Silver Ancestor Faceplate & Peaked Censorate Helm', 'head',
        [t8_helm, t8_crest, *t8_face], covers_hair=True, covers_face=True)

    t8_torso = _long_coat_parts(
        f'hyr_{sex}_t8_ct',
        _p_cyber_formline('hyr_birchtar', 'hyr_celadon', 'b', 'silver'),
        _p_metal('silver', 'hyr_birchtar', 'metal.iron'),
        _p_cyber_formline('charcoal', 'silver', 'b', 'hyr_celadon'),
        _p_metal('silver', 'hyr_celadon', 'metal.iron'),
        shawl_paint=_p_cyber_formline('hyr_birchtar', 'silver', 'a', 'hyr_celadon'),
        sash_paint=_p_moreu_attus('hyr_birchtar', 'silver', 'hyr_celadon'),
        z_bot_off=-0.050,
    )
    add(f'hyr_{sex}_picket_greatcoat', 'Black & Celadon Cyber-Formline Censorate Greatcoat', 'torso', t8_torso)
    add(f'hyr_{sex}_picket_gauntlets', 'Silver-Trimmed Censorate Warden Gauntlets', 'gloves',
        _hyr_sealed_gloves(f'hyr_{sex}_t8_gl', _p_cyber_formline('hyr_birchtar', 'silver', 'b', 'hyr_celadon'),
                           _p_bark_leather('hyr_birchtar', 'silver'),
                           knuckle_paint=_p_metal('silver', 'hyr_birchtar', 'metal.iron')))
    add(f'hyr_{sex}_picket_breeches', 'Charcoal Censorate Veilpass Patrol Breeches', 'legs',
        _hyr_trousers(f'hyr_{sex}_t8_lg', P('charcoal', 0.04, fabric=WOOL)), legged=True)
    add(f'hyr_{sex}_picket_boots', 'Silver-Buckled Censorate March Boots', 'feet',
        _hyr_boots(f'hyr_{sex}_t8_ft', _p_metal('silver', 'hyr_birchtar', 'metal.iron'),
                   _p_bark_leather('hyr_birchtar', 'silver'), top=0.36))

    t8_pad, t8_out = _dorsal_pad(f'hyr_{sex}_t8_bk', _p_bark_leather('hyr_birchtar', 'silver'), host_torso=t8_torso)
    py_sz = (0.19, 0.068, 0.24)
    c_py = _seat_on_dorsal(t8_out[1], py_sz[1], t8_out[2] - 0.008, sink=0.003)
    y_py_out = float(c_py[1]) + 0.48 * py_sz[1]
    c_loop = np.array([0.0, y_py_out + 0.008, float(c_py[2]) + 0.160])
    loop_pts = [
        c_loop + np.array([0.066 * math.sin(th), 0.0, 0.066 * math.cos(th)])
        for th in np.linspace(0.0, 2.0 * math.pi, 17)
    ]
    t8_back = [
        t8_pad,
        blob(f'hyr_{sex}_t8_case', c_py, py_sz, _p_cyber_formline('hyr_birchtar', 'silver', 'b', 'hyr_celadon'),
             n=16, rows=8, out=BACK_DIR, rigid_joint='Spine2'),
        tube(f'hyr_{sex}_t8_mast', [
            np.array([0.0, y_py_out - 0.004, float(c_py[2]) + 0.045]),
            0.5 * (np.array([0.0, y_py_out - 0.004, float(c_py[2]) + 0.045]) + c_loop),
            c_loop,
        ], 0.010, _p_metal('silver', 'hyr_birchtar', 'metal.iron'), n=8, rigid_joint='Spine2'),
        tube(f'hyr_{sex}_t8_loop', loop_pts, 0.0085, _p_metal('silver', 'cybercyan', 'metal.iron'), n=8, rigid_joint='Spine2'),
        blob(f'hyr_{sex}_t8_arc', c_loop, (0.042, 0.036, 0.042), P('cybercyan', 0.01),
             n=10, rows=5, out=BACK_DIR, rigid_joint='Spine2'),
    ]
    t8_back.extend(_hv_pin_insulator_parts(
        f'hyr_{sex}_t8_ins', np.array([0.060, y_py_out - 0.003, float(c_py[2]) + 0.045]),
        height=0.115, radius=0.025, n_sheds=3,
    ))
    add(f'hyr_{sex}_picket_pylon', 'HV Porcelain Arc-Lantern & Telemetry Loop Pylon', 'back',
        _mark_rigid_dorsal(t8_back))

    # -------------------------------------------------------------------------------------------------------
    # 9. `kuran_legation_elder` (0.06) — Kuran-Horu Clan Headman & Prefect's Assessor
    # -------------------------------------------------------------------------------------------------------
    t9_cap = _skullcap_crown(f'hyr_{sex}_t9_cp', _p_celadon_kaen('hyr_celadon', 'gold'),
                             f_brow=0.63, f_low=-0.09, high=1.16, ease=0.019)
    t9_band = crown_band(f'hyr_{sex}_t9_bd', _p_metal('gold', 'hyr_celadon', 'metal.gold'),
                         f0=0.62, f1=0.73, ease=0.021, flare=0.005, rows=5, n=40)
    # Gilded serene closed-eye ancestor brow plaque + 5 celadon-glazed kaen-doki flame-spiral crown piers
    p_br9 = _nearest_pt(t9_band.P.reshape(-1, 3), a_h + (b_h - a_h) * 0.69 + fwd_h * 0.12)
    t9_head = [
        t9_cap, t9_band,
        rosette(f'hyr_{sex}_t9_anc', p_br9 + fwd_h * 0.004, fwd_h, rgt_h, 0.026,
                _p_metal('gold', 'hyr_birchtar', 'metal.gold'), n=12, thick=0.010, rigid_joint='Head'),
        tube(f'hyr_{sex}_t9_anc_slit', [
            p_br9 + fwd_h * 0.010 - rgt_h * 0.014,
            p_br9 + fwd_h * 0.010 + rgt_h * 0.014,
        ], 0.0028, P('hyr_birchtar', 0.02), n=6, rigid_joint='Head'),
    ]
    for i_k, ang_k in enumerate((-0.44, -0.22, 0.0, 0.22, 0.44)):
        d_k = fwd_h * math.cos(ang_k) + rgt_h * math.sin(ang_k)
        p_base_k = _nearest_pt(t9_band.P[-1], a_h + (b_h - a_h) * 0.73 + d_k * 0.12)
        h_k = 0.068 * (1.0 - 0.18 * abs(i_k - 2))
        p_mid_k = p_base_k + up_h * (0.5 * h_k) + d_k * 0.008
        p_top_k = p_base_k + up_h * h_k + d_k * 0.014
        t9_head.append(tube(f'hyr_{sex}_t9_kaen{i_k}', [p_base_k - up_h * 0.006, p_mid_k, p_top_k],
                            0.0082, _p_celadon_kaen('hyr_celadon', 'gold'), n=8, rigid_joint='Head'))
    add(f'hyr_{sex}_elder_crown', 'Gilded Closed-Eye Ancestor & Celadon Kaen-Doki Crown', 'head',
        t9_head, covers_hair=True, covers_face=False)

    # Keep `elder_robe` upper dorsal back sleek (`shawl_paint=None`, `ease=0.021`) so `elder_mantle` clears
    # dorsal robe by +9..15 mm while staying strictly < 36.0 mm off bare scapulae (`Gate 5B` + `Gate 5D`!)
    t9_torso = _long_coat_parts(
        f'hyr_{sex}_t9_rb',
        _p_cyber_formline('hyr_attus_indigo', 'gold', 'a', 'hyr_celadon', fabric='cloth.silk'),
        _p_metal('gold', 'hyr_celadon', 'metal.gold'),
        _p_moreu_attus('hyr_attus_indigo', 'silver', 'gold', fabric='cloth.silk'),
        _p_metal('gold', 'hyr_nephrite', 'metal.gold'),
        bib_paint=_p_cyber_formline('hyr_birchtar', 'gold', 'c', 'hyr_celadon'),
        medallion_paint=P('hyr_nephrite', 0.02, [B('top', 0.0, 0.03, 'solid', 'gold')], fabric='metal.chrome'),
        z_bot_off=-0.050, ease=0.021, flare=0.072,
    )
    add(f'hyr_{sex}_elder_robe', 'Cyber-Formline & Silver-Applique Legation State Robe', 'torso', t9_torso)
    add(f'hyr_{sex}_elder_cuffs', 'Gilded Silver-Applique Legation Cuffs', 'gloves',
        _hyr_sealed_gloves(f'hyr_{sex}_t9_gl', _p_moreu_attus('hyr_attus_indigo', 'gold', 'hyr_celadon'),
                           P('hyr_birchtar', 0.03, fabric='cloth.silk'),
                           ring_paint=_p_metal('gold', 'hyr_celadon', 'metal.gold')))
    add(f'hyr_{sex}_elder_trousers', 'Indigo Silk & Attus Assessor Court Trousers', 'legs',
        _hyr_trousers(f'hyr_{sex}_t9_lg', P('hyr_attus_indigo', 0.03, fabric='cloth.silk')), legged=True)
    add(f'hyr_{sex}_elder_boots', 'Gilded Celadon & Birch-Tar Court Boots', 'feet',
        _hyr_boots(f'hyr_{sex}_t9_ft', _p_metal('gold', 'hyr_birchtar', 'metal.gold'),
                   _p_celadon_kaen('hyr_birchtar', 'gold'), top=0.34))

    p_elder_mantle = P('hyr_celadon', 0.03, [
        B('bottom', 0.0, 0.095, 'hyr_moreu_silver', 'silver', 'hyr_attus_indigo'),
        B('top', 0.0, 0.035, 'solid', 'gold'),
    ], [
        PN(0.0, 1.0, 'hyr_moreu_silver', 'silver', 'hyr_celadon', 0.22),
    ], fabric='cloth.silk')
    add(f'hyr_{sex}_elder_mantle', 'Silver-Applique & Celadon Clan Headman State Mantle', 'back',
        [_hyr_state_mantle(f'hyr_{sex}_t9_mn', p_elder_mantle, host_torso=[t9_torso[0]])])

    # -------------------------------------------------------------------------------------------------------
    # 10. `pc_veilpass_fence` (0.00, PC) — Cousin-Network Veilpass Contraband Runner (PC)
    # -------------------------------------------------------------------------------------------------------
    t10_hood = _skullcap_crown(f'hyr_{sex}_t10_hd', _p_moreu_attus('hyr_attus_indigo', 'silver', 'hyr_celadon'),
                               f_brow=0.63, f_low=-0.10, high=1.17, ease=0.020, bulge=0.010, peak_back=0.022)
    # Open-brow pushed-up bronze ancestor visor seated strictly on upper forehead (`f = 0.66..0.88`, well above eyes!)
    t10_visor = crown_band(f'hyr_{sex}_t10_vs', _p_metal('bronze', 'silver'),
                           f0=0.65, f1=0.82, ease=0.023, flare=0.007, rows=6, n=40)
    p_vs_f = _nearest_pt(t10_visor.P.reshape(-1, 3), a_h + (b_h - a_h) * 0.74 + fwd_h * 0.13)
    t10_slit = tube(f'hyr_{sex}_t10_slit', [
        p_vs_f + fwd_h * 0.004 - rgt_h * 0.032,
        p_vs_f + fwd_h * 0.005,
        p_vs_f + fwd_h * 0.004 + rgt_h * 0.032,
    ], 0.0038, P('hyr_birchtar', 0.02), n=6, rigid_joint='Head')
    add(f'hyr_{sex}_pc_fence_hood', 'Pushed-Up Bronze Ancestor Visor & Matampus Runner Hood', 'head',
        [t10_hood, t10_visor, t10_slit], covers_hair=True, covers_face=False)

    t10_torso = _long_coat_parts(
        f'hyr_{sex}_t10_ct',
        _p_moreu_attus('hyr_attus_indigo', 'silver', 'hyr_loess'),
        _p_cyber_formline('hyr_birchtar', 'gold', 'c', 'cybercyan'),
        _p_cyber_formline('hyr_bark_wax', 'silver', 'a', 'hyr_loess'),
        _p_metal('bronze', 'hyr_nephrite'),
        shawl_paint=_p_cyber_formline('hyr_birchtar', 'gold', 'c', 'hyr_celadon'),
        sash_paint=_p_plaid('hyr_woad', 'hyr_broom'),
        medallion_paint=P('hyr_nephrite', 0.02, [B('top', 0.0, 0.03, 'solid', 'silver')], fabric='metal.chrome'),
        z_bot_off=-0.050,
    )
    add(f'hyr_{sex}_pc_fence_coat', 'Reversible Silver-Applique & Cyber-Formline Smuggler Coat', 'torso', t10_torso)
    add(f'hyr_{sex}_pc_fence_bracers', 'Silver-Applique & Bronze Makiri-Guard Bracers', 'gloves',
        _hyr_sealed_gloves(f'hyr_{sex}_t10_gl', _p_moreu_attus('hyr_attus_indigo', 'silver', 'bronze'),
                           _p_bark_leather('hyr_birchtar', 'silver'),
                           knuckle_paint=_p_metal('bronze', 'silver')))
    add(f'hyr_{sex}_pc_fence_breeches', 'Bench-Plaid & Tarred-Knee Veilpass Runner Breeches', 'legs',
        _hyr_trousers(f'hyr_{sex}_t10_lg', _p_plaid('hyr_birchtar', 'hyr_woad')), legged=True)
    add(f'hyr_{sex}_pc_fence_boots', 'Fur-Rimmed Veilpass Crag-Runner Boots', 'feet',
        _hyr_boots(f'hyr_{sex}_t10_ft', _p_bark_leather('hyr_birchtar', 'silver'),
                   _p_bark_leather('hyr_larch', 'hyr_birchtar'),
                   cuff_paint=P('hyr_loess', 0.07, fabric=WOOL), top=0.35))

    t10_pad, t10_out = _dorsal_pad(f'hyr_{sex}_t10_bk', _p_bark_leather('hyr_birchtar', 'bronze'), host_torso=t10_torso)
    pk_sz = (0.21, 0.086, 0.25)
    c_pk = _seat_on_dorsal(t10_out[1], pk_sz[1], t10_out[2], sink=0.003)
    y_pk_out = float(c_pk[1]) + 0.48 * pk_sz[1]
    sh_c = _seat_on_dorsal(y_pk_out, 0.026, t10_out[2] + 0.010, x_val=-0.024, sink=0.003)
    np_c = _seat_on_dorsal(y_pk_out, 0.036, t10_out[2] - 0.008, x_val=0.056, sink=0.003)
    t10_back = _mark_rigid_dorsal([
        t10_pad,
        blob(f'hyr_{sex}_t10_pack', c_pk, pk_sz, _p_bark_leather('hyr_bark_wax', 'silver'),
             n=18, rows=9, out=BACK_DIR, rigid_joint='Spine2'),
        blob(f'hyr_{sex}_t10_kanopi', sh_c, (0.084, 0.026, 0.165),
             _p_metal('hyr_titanium', 'cybercyan', 'metal.iron'),
             n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2'),
        rosette(f'hyr_{sex}_t10_oculus', np.array([-0.024, float(sh_c[1]) + 0.011, float(sh_c[2])]),
                BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.024, P('cybercyan', 0.01),
                n=10, thick=0.008, rigid_joint='Spine2'),
        blob(f'hyr_{sex}_t10_nephrite', np_c,
             (0.048, 0.036, 0.145), P('hyr_nephrite', 0.02, fabric='metal.chrome'),
             n=10, rows=6, out=BACK_DIR, rigid_joint='Spine2'),
    ])
    add(f'hyr_{sex}_pc_fence_pack', 'Concealed Kanopi Relic & Crookshore Nephrite Contraband Pack', 'back', t10_back)

    return entries


# ===========================================================================================================
# STANDALONE `peoples_entry` SCHEMA (`hayrant`)
# ===========================================================================================================
HAYRANT_TIER_LIST = [
    ['yaodong_terrace_farmer', 0.20],
    ['kep_saltpeter_miner', 0.13],
    ['sheritu_flume_logger', 0.12],
    ['mirabilis_insulator_glazier', 0.11],
    ['kuran_horu_burgher', 0.12],
    ['cyber_totem_tuner', 0.08],
    ['yeti_watch_soldier', 0.10],
    ['censorate_pass_picket', 0.08],
    ['kuran_legation_elder', 0.06],
    ['pc_veilpass_fence', 0.00],
]

HAYRANT_TIER_LABELS = {
    'yaodong_terrace_farmer': 'Loess-Bench Dustmillet & Wallhemp Farmer',
    'kep_saltpeter_miner': 'Kep-Kotan Saltpeter Cave & Ore Delver',
    'sheritu_flume_logger': 'Sheritu Fur-Larch Timber-Flume Driver',
    'mirabilis_insulator_glazier': 'Mirabilis Celadon & HV Porcelain Insulator Kiln-Wright',
    'kuran_horu_burgher': 'Kuran-Horu Hybrid Town Factor & Plaid Weaver',
    'cyber_totem_tuner': 'Sutar-Pira Cyber-Totem & Seismic-Chime Ritualist',
    'yeti_watch_soldier': 'Outer-Wall Yeti-Watch & Veilpass Auxiliary',
    'censorate_pass_picket': 'Anti-Smuggling Censorate Veilpass Warden',
    'kuran_legation_elder': "Kuran-Horu Clan Headman & Prefect's Assessor",
    'pc_veilpass_fence': 'Cousin-Network Veilpass Contraband Runner (PC)',
}


def _hayrant_outfits_for_sex(s):
    is_m = (s == 'm')
    closed_beard = {'beard': None} if is_m else {}
    return {
        'yaodong_terrace_farmer': {
            'head': f'hyr_{s}_farmer_matampus',
            'torso': f'hyr_{s}_farmer_attus',
            'gloves': f'hyr_{s}_farmer_wraps',
            'back': f'hyr_{s}_farmer_hod',
            'legs': f'hyr_{s}_farmer_leggings',
            'feet': f'hyr_{s}_farmer_shoes',
            'region': 'loess_benches',
        },
        'kep_saltpeter_miner': {
            'head': f'hyr_{s}_miner_helm',
            'torso': f'hyr_{s}_miner_coat',
            'gloves': f'hyr_{s}_miner_mitts',
            'back': f'hyr_{s}_miner_pannier',
            'legs': f'hyr_{s}_miner_breeches',
            'feet': f'hyr_{s}_miner_boots',
            'region': 'kep_kotan',
        },
        'sheritu_flume_logger': {
            'head': f'hyr_{s}_logger_cap',
            'torso': f'hyr_{s}_logger_tunic',
            'gloves': f'hyr_{s}_logger_gauntlets',
            'back': f'hyr_{s}_logger_rig',
            'legs': f'hyr_{s}_logger_leggings',
            'feet': f'hyr_{s}_logger_crag_boots',
            'region': 'sheritu',
        },
        'mirabilis_insulator_glazier': {
            'head': f'hyr_{s}_glazier_cap',
            'torso': f'hyr_{s}_glazier_apron_coat',
            'gloves': f'hyr_{s}_glazier_mitts',
            'back': f'hyr_{s}_glazier_insulator_rack',
            'legs': f'hyr_{s}_glazier_trousers',
            'feet': f'hyr_{s}_glazier_boots',
            'region': 'mirabilis',
        },
        'kuran_horu_burgher': {
            'head': f'hyr_{s}_burgher_cap',
            'torso': f'hyr_{s}_burgher_coat',
            'gloves': f'hyr_{s}_burgher_cuffs',
            'back': f'hyr_{s}_burgher_chest',
            'legs': f'hyr_{s}_burgher_trousers',
            'feet': f'hyr_{s}_burgher_boots',
            'region': 'kuran_horu',
        },
        'cyber_totem_tuner': {
            'head': f'hyr_{s}_tuner_mask_crown',
            'torso': f'hyr_{s}_tuner_vestment',
            'gloves': f'hyr_{s}_tuner_cuffs',
            'back': f'hyr_{s}_tuner_chime_rig',
            'legs': f'hyr_{s}_tuner_trousers',
            'feet': f'hyr_{s}_tuner_boots',
            'region': 'mirabilis',
            'hold': {'R': 'msh_hayrant_insulator_staff'},
            **closed_beard,
        },
        'yeti_watch_soldier': {
            'head': f'hyr_{s}_soldier_helm',
            'torso': f'hyr_{s}_soldier_brigandine',
            'gloves': f'hyr_{s}_soldier_bracers',
            'back': f'hyr_{s}_soldier_quiver_pack',
            'legs': f'hyr_{s}_soldier_trousers',
            'feet': f'hyr_{s}_soldier_boots',
            'region': 'veilpass',
            'hold': {'L': 'msh_eternian_yumi'},
            **closed_beard,
        },
        'censorate_pass_picket': {
            'head': f'hyr_{s}_picket_helm',
            'torso': f'hyr_{s}_picket_greatcoat',
            'gloves': f'hyr_{s}_picket_gauntlets',
            'back': f'hyr_{s}_picket_pylon',
            'legs': f'hyr_{s}_picket_breeches',
            'feet': f'hyr_{s}_picket_boots',
            'region': 'veilpass',
            'hold': {'R': 'msh_hayrant_makiri_sword', 'L': 'msh_hayrant_cyber_tate'},
            **closed_beard,
        },
        'kuran_legation_elder': {
            'head': f'hyr_{s}_elder_crown',
            'torso': f'hyr_{s}_elder_robe',
            'gloves': f'hyr_{s}_elder_cuffs',
            'back': f'hyr_{s}_elder_mantle',
            'legs': f'hyr_{s}_elder_trousers',
            'feet': f'hyr_{s}_elder_boots',
            'region': 'kuran_horu',
            'hold': {'R': 'msh_hayrant_insulator_staff'},
        },
        'pc_veilpass_fence': {
            'head': f'hyr_{s}_pc_fence_hood',
            'torso': f'hyr_{s}_pc_fence_coat',
            'gloves': f'hyr_{s}_pc_fence_bracers',
            'back': f'hyr_{s}_pc_fence_pack',
            'legs': f'hyr_{s}_pc_fence_breeches',
            'feet': f'hyr_{s}_pc_fence_boots',
            'region': 'veilpass',
            'type': 'pc',
            'label': 'Cousin-Network Veilpass Contraband Runner (PC)',
            'hold': {'R': 'msh_hayrant_makiri_sword', 'L': 'msh_hayrant_cyber_tate'},
        },
    }


def build_hayrant_peoples_entry():
    return {
        'id': 'hayrant',
        'name': 'Hayrant (Western Outer Wall Clans)',
        'note': (
            'Highland Utari-Kuran vassal clans of Eternal State Circuit E6 across the golden-loess and '
            'megabreccia benches of Kuran-Horu, Kep-Kotan, Mirabilis, Cink-Kotan, and Sheritu (37,000 souls; '
            'LORE.md S6.25, kits/hayrant/PLAN.md): 40% Jomon/Ainu attus & silver-applique moreu + 25% PNW '
            'formline + 35% syncretized Eternian cyber-archaeotech, HV porcelain pin-insulators, celadon '
            'kaen-doki crowns, and Censorate-mandated serene closed-eye ancestor visors (10 M+F tiers; '
            'tools/garments/cultures/hayrant.py).'
        ),
        'ancestry': {
            'african': [0.02, 0.12],
            'asian': [0.60, 0.88],
            'caucasian': [0.12, 0.35],
        },
        'skin': ['#e6ccb5', '#d5b192', '#bf9573', '#a87c5a'],
        'hair': ['#100d0b', '#1b1512', '#2b211b'],
        'eyes': ['#26180f', '#382315', '#4c3420'],
        'grey': 0.42,
        'beard': 0.55,
        'morph': {'muscle': [0.15, 0.60], 'weight': [0.05, 0.45]},
        'styles': {
            'male': ['long01', 'ponytail01', 'short02', 'punkduck_alpha7_long'],
            'female': ['long01', 'elvs_braid_bun', 'o4saken_chinesebob01', 'elvs_lady_hippy_hair'],
        },
        'tiers': HAYRANT_TIER_LIST,
        'tier_shares': {tid: share for tid, share in HAYRANT_TIER_LIST},
        'tier_labels': HAYRANT_TIER_LABELS,
        'outfits': {
            'male': _hayrant_outfits_for_sex('m'),
            'female': _hayrant_outfits_for_sex('f'),
        },
    }


def build_hayrant_kit():
    with hayrant_motif_scope():
        return build_hayrant_body(core.BODY_ID or 'mpfb_male')


def main():
    t0 = time.time()
    all_entries = []
    with hayrant_motif_scope():
        for body in ('mpfb_male', 'mpfb_female'):
            b_t0 = time.time()
            ents = build_hayrant_body(body)
            all_entries.extend(ents)
            print(f'[hayrant] Compiled {len(ents)} pieces for {body} in {time.time() - b_t0:.1f}s')

    manifest = {
        'culture': 'hayrant',
        'total_pieces': len(all_entries),
        'kit_entries': all_entries,
        'peoples_entry': build_hayrant_peoples_entry(),
    }
    manifest_path = CULTURES_DIR / 'hayrant_manifest.json'
    manifest_path.write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8', newline='\n')
    print(f'[hayrant] Wrote {manifest_path} ({len(all_entries)} total M+F pieces in {time.time() - t0:.1f}s)')


if __name__ == '__main__':
    main()
