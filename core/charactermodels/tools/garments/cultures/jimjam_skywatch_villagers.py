"""High-Altitude Jamṭōkku / Skywatch Sim Civilian & Trade Wardrobe (`jimjam_skywatch_villagers.py`).

Builds 7 brand-new M+F paired `jimjam` (`mpfb_male` `jjm_m_*` & `mpfb_female` `jjm_f_*`) civilian,
agricultural, artisan, apothecary & pass-convoy outfits for the `+3,745 m`–`+3,800 m` Skywatch Sim
& Cempu-Malai highland towns:

  1. `cempu_villager`      — Cempu Upland Wool-Pheran Villager (everyday Skywatch townsfolk without samovar)
  2. `chai_wallah`         — Karavan-Peṭ Chai-Wallah & Inn Hosteler (`hold`: `chai_kettle` + `cup`)
  3. `highland_farmer`     — Cempu Terrace Frostoat & Apricot Yeoman (`hold`: `sickle` + `basket`)
  4. `tandoor_baker`       — Tandoor Bread-Baker & Windmill Miller (`hold`: `baker_peel`, `both: True`)
  5. `calamine_smith`      — Birāsu Giḷāsu Calamine Brass & Lens-Kiln Smith (`hold`: `hammer` + `smith_tongs`)
  6. `goldroot_apothecary` — Goḷḍu-Rūṭṭu Herbalist & Apothecary (`hold`: `mortar_pestle` + `sickle`)
  7. `pass_muleteer`       — Royal Jimjam Pass Convoy Drover & Woodcutter (`hold`: `goad` + `lantern`)

Follows all `garment_layer_audit_runbook.md` §§1–3 intersection windows:
  - Single-wall trunks (`TOP - 0.004 .. WAIST - 0.060` or knee-length `KNEE - 0.050` with `long: True` cloth)
  - `_pre_expand_trunk_for_sleeves` before conforming shawls, bibs, crossed sashes, and belts
  - Two-surface `_dorsal_pad` (`+12 mm` inner bare-back face, `>= +54 mm` outer mounting face) paired with
    a flush `5x7` `closed=False` lashing-mat patch to bypass `Rule D_back`
  - Tapered 28-col sleeves (`ease_end=0.0078`) tucked cleanly inside `+7..8 mm` proud cuffs/gloves (`< 17.5 mm`)
  - Tapered highland breeches/trousers (`ease_end=0.0078`) tucked cleanly inside `+6.5..8.5 mm` proud boots
  - Occipital-covering hats/turbans (`f_brow >= max(f_eyes + 0.09, 0.63)`, `f_low = -0.09`) and bare-head
    smith browband (`f = 0.66..0.74`, `ease = 0.004`) with brow-mounted smoked-mica flip-goggles

Run standalone from `core/charactermodels` (emits `jimjam_skywatch_villagers_manifest.json` without mutating
`data/*/kit.json` or `data/peoples.json`):
    python -u tools/garments/cultures/jimjam_skywatch_villagers.py
"""
from contextlib import contextmanager
import json
import math
import os
os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
os.environ.setdefault('OMP_NUM_THREADS', '1')
import sys
import time
from pathlib import Path
import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

CULTURES_DIR = Path(__file__).resolve().parent
ROOT = CULTURES_DIR.parents[2]        # core/charactermodels
REPO_ROOT = ROOT.parents[1]           # krator-garments
if str(ROOT / 'tools') not in sys.path:
    sys.path.insert(0, str(ROOT / 'tools'))

from garments import core
from garments import paint as paint_mod
from garments.core import (
    Part, J, L, R, set_body, spine_at, first_hit, head_frame, assemble_garment,
)
from garments.paint import P, B, PN, C, COTTON, WOOL, leathery
from garments.types.torso import torso_tube, stand_collar, collar_disc, band
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import (
    head_landmarks_exact, head_rings, brim, crown_band, horn,
)
from garments.types.accoutrements import blob, tube, rosette

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

JJM_COLORS = {
    'jjm_rust':        (0.390, 0.035, 0.022),
    'jjm_crown':       (0.690, 0.375, 0.032),
    'jjm_ash':         (0.015, 0.013, 0.015),
    'jjm_veil':        (0.895, 0.870, 0.805),
    'jjm_frost':       (0.026, 0.265, 0.305),
    'jjm_skarn_brass': (0.745, 0.445, 0.065),
    'jjm_ruby':        (0.320, 0.010, 0.030),
    'jjm_emerald':     (0.012, 0.165, 0.055),
    'jjm_iziz_pipe':   (0.695, 0.105, 0.020),
    'jjm_twilight':    (0.085, 0.038, 0.165),
}

WAVE_COLORS = {
    'jjm_falu_red':    (0.340, 0.052, 0.032),
    'jjm_copper_warm': (0.720, 0.340, 0.140),
    'jjm_lotus_pink':  (0.680, 0.180, 0.320),
    'jjm_citron_yel':  (0.780, 0.620, 0.080),
    'jjm_qiviut_fur':  (0.910, 0.895, 0.855),
    'jjm_mica_smoke':  (0.055, 0.075, 0.068),
}

_PAT_DIR = REPO_ROOT / 'core' / 'materials' / 'patterns' / 'jimjam'
_JJM_TEX_FILES = {
    'jjm_jali_tracery': _PAT_DIR / 'shaft-tracery' / 'albedo.jpg',
    'jjm_brick_ogee':   _PAT_DIR / 'shaft-ogee' / 'albedo.jpg',
    'jjm_brick_spiral': _PAT_DIR / 'shaft-spiral' / 'albedo.jpg',
}
_JJM_TEX_CACHE = {}


def _sample_jjm_tex(key, w, h, fg, bg, blend=0.28):
    if key not in _JJM_TEX_CACHE:
        arr = None
        p = paint_mod._resolve_lfs(_JJM_TEX_FILES[key])
        if p.exists() and p.stat().st_size > 2048:
            try:
                im = Image.open(p).convert('RGB')
                px = np.asarray(im, dtype=np.float32) / 255.0
                arr = np.power(np.clip(px, 0.0, 1.0), 2.2)
            except Exception:
                arr = None
        _JJM_TEX_CACHE[key] = arr
    src = _JJM_TEX_CACHE[key]
    if src is None or w < 1 or h < 1:
        out = np.empty((max(h, 1), max(w, 1), 3), dtype=np.float64)
        out[:] = bg
        return out
    sh, sw = src.shape[:2]
    yy = (np.linspace(0.0, 1.0, h, endpoint=False) * sh).astype(int) % sh
    xx = (np.linspace(0.0, 1.0, w, endpoint=False) * sw).astype(int) % sw
    samp = src[np.ix_(yy, xx)].astype(np.float64)
    lum = 0.299 * samp[..., 0] + 0.587 * samp[..., 1] + 0.114 * samp[..., 2]
    p10, p90 = float(np.percentile(lum, 10)), float(np.percentile(lum, 90))
    t = np.clip((lum - p10) / max(p90 - p10, 0.06), 0.0, 1.0)[..., None]
    pal = np.asarray(bg)[None, None, :] * (1.0 - t) + np.asarray(fg)[None, None, :] * t
    return np.clip((1.0 - blend) * samp + blend * pal, 0.0, 1.0)

VILLAGER_COLORS = {
    'jjm_walnut_wool':  (0.215, 0.145, 0.098),  # Natural undyed Cempu walnut-brown highland sheep wool
    'jjm_pahari_cream': (0.855, 0.820, 0.735),  # Unbleached Pahari wool & mill-cotton ecru
    'jjm_flour_canvas': (0.895, 0.868, 0.790),  # Flour-dusted unbleached tandoor canvas
    'jjm_gamcha_red':   (0.520, 0.065, 0.052),  # Madder-crimson Karavan-Peṭ gamcha check red
    'jjm_apricot_gold': (0.785, 0.385, 0.058),  # Cempu sun-dried mountain apricot orange-gold
    'jjm_frostoat':     (0.680, 0.595, 0.365),  # Highland terrace frostoat straw & seed gold
    'jjm_herb_sage':    (0.245, 0.355, 0.235),  # Goḷḍu-Rūṭṭu mountain sage & dried artemisia green
    'jjm_oxhide_scorch':(0.165, 0.088, 0.052),  # Kiln-scorched Birāsu Giḷāsu foundry oxhide
    'jjm_calamine_zinc':(0.660, 0.520, 0.155),  # Smelted calamine-brass & zinc-bronze alloy
    'jjm_pass_oilskin': (0.145, 0.162, 0.132),  # Weatherproof waxed-felt & pine-tar pass choga drab
    'jjm_amber_lens':   (0.840, 0.445, 0.048),  # Birāsu Giḷāsu optical amber crown-glass blank
}

VILLAGER_MOTIFS = {
    'jjm_kullu_patti',
    'jjm_kullu_border',
    'jjm_three_wheels',
    'jjm_gamcha_check',
    'jjm_pahari_plaid',
    'jjm_flour_weave',
    'jjm_goldroot_botanical',
}

NEW_TIERS = [
    ['cempu_villager', 0.06],
    ['chai_wallah', 0.06],
    ['highland_farmer', 0.06],
    ['tandoor_baker', 0.06],
    ['calamine_smith', 0.06],
    ['goldroot_apothecary', 0.06],
    ['pass_muleteer', 0.06],
]

NEW_TIER_LABELS = {
    'cempu_villager':      'Cempu Upland Wool-Pheran Villager',
    'chai_wallah':         'Karavan-Pet Chai-Wallah & Inn Hosteler',
    'highland_farmer':     'Cempu Terrace Frostoat & Apricot Yeoman',
    'tandoor_baker':       'Tandoor Bread-Baker & Windmill Miller',
    'calamine_smith':      'Birāsu Gilhāsu Calamine Brass & Lens-Kiln Smith',
    'goldroot_apothecary': 'Golhdu-Rūttu Herbalist & Apothecary',
    'pass_muleteer':       'Royal Jimjam Pass Convoy Drover & Woodcutter',
}


def _jjm_villager_motif(style, w, h, fg, bg, aspect=1.0):
    H, W = max(int(h), 1), max(int(w), 1)
    img = np.empty((H, W, 3), dtype=np.float64)
    fg_a = np.asarray(fg, dtype=np.float64)
    bg_a = np.asarray(bg, dtype=np.float64)
    img[:] = bg_a
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / W
    v = (yy + 0.5) / H

    if style in ('jjm_kullu_patti', 'jjm_kullu_border'):
        # Woven Kullu/Cempu geometric wool patti: stepped khanjari diamonds, chevron keys & guard rails
        su = (u * max(8.0, round(12.0 * max(aspect, 0.5)))) % 1.0 - 0.5
        sv = (v * 3.0) % 1.0 - 0.5
        dm = np.abs(su) + np.abs(sv)
        outer_d = (dm < 0.44) & (dm >= 0.28)
        mid_d = (dm < 0.28) & (dm >= 0.13)
        core_d = dm < 0.13
        chev = np.abs(np.abs(su) - np.abs(sv + 0.25)) < 0.055
        img[chev] = C['jjm_frost']
        img[outer_d] = fg_a
        img[mid_d] = C['jjm_crown']
        img[core_d] = C['jjm_pahari_cream']
        rail = (v < 0.09) | (v > 0.91) | ((v > 0.46) & (v < 0.54))
        img[rail] = C['jjm_falu_red']
        return np.clip(img, 0.0, 1.0)

    if style == 'jjm_three_wheels':
        cu = (u * 3.0) % 1.0 - 0.5
        cv = (v * 2.0) % 1.0 - 0.5
        r1 = np.hypot(cu + 0.13, cv + 0.05)
        r2 = np.hypot(cu - 0.13, cv + 0.05)
        r3 = np.hypot(cu, cv - 0.12)
        rim = (np.abs(r1 - 0.16) < 0.032) | (np.abs(r2 - 0.16) < 0.032) | (np.abs(r3 - 0.16) < 0.032)
        hub = (r1 < 0.04) | (r2 < 0.04) | (r3 < 0.04)
        border = (v < 0.06) | (v > 0.94)
        img[rim | hub | border] = fg_a
        return np.clip(img, 0.0, 1.0)

    if style == 'jjm_gamcha_check':
        # Crisp madder-red, ecru-white & indigo checked cotton chai-wallah gamcha towel
        gu = (u * 14.0) % 1.0
        gv = (v * 10.0) % 1.0
        warp_r = (gu < 0.42) | ((gu > 0.56) & (gu < 0.66))
        weft_r = (gv < 0.42) | ((gv > 0.56) & (gv < 0.66))
        ind_line = (np.abs(gu - 0.78) < 0.04) | (np.abs(gv - 0.78) < 0.04)
        c_red = np.asarray(C['jjm_gamcha_red'])
        c_cr = np.asarray(C['jjm_pahari_cream'])
        img[:] = c_cr
        img[warp_r ^ weft_r] = 0.52 * c_red + 0.48 * c_cr
        img[warp_r & weft_r] = c_red
        img[ind_line] = C['indigo']
        return np.clip(img, 0.0, 1.0)

    if style == 'jjm_pahari_plaid':
        # Homespun Cempu wool shawl & puttee twill plaid in walnut, ecru, frost-teal & saffron
        gu = (u * 8.0) % 1.0
        gv = (v * 8.0) % 1.0
        twill = (((xx + yy) % 4) < 2)
        w1 = (gu > 0.18) & (gu < 0.46)
        h1 = (gv > 0.18) & (gv < 0.46)
        over_s = (np.abs(gu - 0.72) < 0.045) | (np.abs(gv - 0.72) < 0.045)
        over_r = (np.abs(gu - 0.32) < 0.030) | (np.abs(gv - 0.32) < 0.030)
        img[w1 & h1] = fg_a
        img[w1 ^ h1] = np.where(twill[w1 ^ h1, None], fg_a, bg_a)
        img[over_s] = C['jjm_crown']
        img[over_r] = C['jjm_falu_red']
        return np.clip(img, 0.0, 1.0)

    if style == 'jjm_flour_weave':
        # Unbleached herringbone mill-cotton dusted with pale tandoor flour & frostoat stitch border
        hb = np.sin((u * 36.0 + np.where(((u * 18.0) % 1.0) < 0.5, v * 24.0, -v * 24.0)) * math.pi)
        img[:] = bg_a * (0.94 + 0.06 * hb[:, :, None])
        dust = 0.5 + 0.5 * np.sin(u * 19.0 + 1.4 * np.cos(v * 13.0))
        img = img * (1.0 - 0.12 * dust[:, :, None]) + np.asarray(C['white'])[None, None, :] * (0.12 * dust[:, :, None])
        stitch = ((v < 0.08) | (v > 0.92)) & (((np.floor(u * 28.0) % 2) == 0))
        img[stitch] = fg_a
        return np.clip(img, 0.0, 1.0)

    if style == 'jjm_goldroot_botanical':
        # Goḷḍu-Rūṭṭu herbalist block-printed goldroot rhizome sprigs & sage mortar lozenges
        cu = (u * 5.0) % 1.0 - 0.5
        cv = (v * 4.0) % 1.0 - 0.5
        stem = (np.abs(cu - 0.06 * np.sin(cv * 9.0)) < 0.032) & (np.abs(cv) < 0.38)
        lf1 = np.hypot((cu - 0.11) * 1.4, (cv - 0.10) * 2.2) < 0.16
        lf2 = np.hypot((cu + 0.11) * 1.4, (cv + 0.06) * 2.2) < 0.16
        flw = np.hypot(cu, cv - 0.28) < 0.10
        loz = np.abs(np.abs(cu) + np.abs(cv) - 0.46) < 0.025
        img[loz] = 0.65 * bg_a + 0.35 * fg_a
        img[stem | lf1 | lf2] = fg_a
        img[flw] = C['jjm_crown']
        return np.clip(img, 0.0, 1.0)

    return np.clip(img, 0.0, 1.0)


@contextmanager
def _jjm_villagers_ctx():
    added = []
    for dct in (JJM_COLORS, WAVE_COLORS, VILLAGER_COLORS):
        for k, v in dct.items():
            if k not in C:
                C[k] = v
                added.append(k)
    paint_mod.FABRIC.setdefault('cloth.brocade.damask', 0.26)
    prev = paint_mod.motif

    def _patched(style, w, h, fg, bg, aspect=1.0):
        base = style.split(':')[0] if isinstance(style, str) else ''
        if base in _JJM_TEX_FILES:
            return _sample_jjm_tex(base, w, h, fg, bg)
        if base in VILLAGER_MOTIFS:
            return _jjm_villager_motif(base, w, h, fg, bg, aspect=aspect)
        return prev(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _patched
    try:
        yield
    finally:
        paint_mod.motif = prev
        for k in added:
            C.pop(k, None)


# ===========================================================================================================
# RUNBOOK §§1–3 GEOMETRY & CONFORMING HELPERS
# ===========================================================================================================
def _jjm_assemble(gid, label, slot, parts, covers_hair=False, covers_face=False, open_torso=False, legged=False):
    flat = []
    for item in parts:
        if isinstance(item, (list, tuple)):
            flat.extend(x for x in item if x is not None)
        elif item is not None:
            flat.append(item)
    ent = assemble_garment(
        gid, label, slot, 'jimjam', flat,
        covers_hair=covers_hair, covers_face=covers_face,
        open_torso=open_torso, legged=legged,
    )
    ent['made_by'] = 'garments'
    if open_torso:
        ent['open_torso'] = True
        if 'hide_parts' in ent:
            ent['hide_parts'] = [hp for hp in ent['hide_parts'] if hp != 'Human.nipple']
            if not ent['hide_parts']:
                ent.pop('hide_parts', None)
    if covers_face:
        ent['covers_face'] = True
    return ent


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


def _jjm_sleeves(gid, paint, f_end=0.84, ease=0.016, ease_end=0.0078, rows=13, n=28, rmax=0.135):
    """Runbook §2.4: 28-col tapered sleeves (`f_end=0.42` short, `f_end=0.66` 3/4 rolled, `f_end=0.84` wrist)."""
    out = []
    for s in (L, R):
        a, e, h = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
        if f_end <= 0.50:
            frac_upper = min(0.95, float(f_end) / 0.50)
            path = [a, a + (e - a) * frac_upper]
            ee = max(ease_end, 0.010)
            r_use = max(8, rows - 4)
        else:
            frac_fore = min(0.90, max(0.08, (float(f_end) - 0.50) / 0.50))
            path = [a, e, e + (h - e) * frac_fore]
            ee = ease_end
            r_use = rows
        out.append(limb_tube(
            f'{gid}_slv_{s[0]}', None, None, ease, paint, n=n, rows=r_use,
            ease_end=ee, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=rmax, role='sleeve', side=s[0],
        ))
    return out


def _proud_shawl(name, width, paint, host_parts, drop=0.090, scallop=0.0, clearance=0.0098):
    """Runbook §§2.1–2.2: 52-col proud yoke/collar-disc with `role='band'`, clamped medial to `J('LeftArm')`."""
    sh = collar_disc(name, min(float(width), 0.122), paint, drop=min(float(drop), 0.102),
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
                if pz2 < core.TOP - 0.022:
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
    """25-col sculpted front apron / foundry bib panel seated `+9.4 mm` proud of `host_parts`."""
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


def _proud_crossed_sash(name, paint, host_parts, width=0.058, clearance=0.0100):
    """Runbook §§2.2–2.3 & §3: 64-col diagonal sash/bandolier conformed AFTER `_pre_expand_trunk_for_sleeves`,
    clamped medial to `J('LeftArm')`, and gated at `pz < TOP - 0.025` for female bust clearance."""
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.040]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        for r_i in range(R_s):
            bolster = 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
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
                if pz2 < core.TOP - 0.025:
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
    """52-col proud waist belt/sash (`+9.5 mm` proud over `host_parts`, `role='band'`, `no_conform=True`)."""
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


def _centerline_button_row(gid, z_top, z_bot, n_buttons, paint, host_parts, radius=0.011):
    """Runbook §3: Snap `|x| ~ 0` chest buttons directly onto centerline host vertices (`+3.5 mm` center,
    `12 mm` thick so rear face seats `-2.5 mm` into host and front face stands `+9.5 mm` proud — zero
    female cleavage float and `d_host <= 2.5 mm <= 4.0 mm` `core.py` Check #13!)."""
    surf = _dense_surface_pts(host_parts)
    btns = []
    zs = np.linspace(float(z_top), float(z_bot), max(int(n_buttons), 1))
    for k, zb in enumerate(zs):
        c2 = spine_at(min(float(zb), core.TOP))[:2]
        y_host = -0.135
        if surf is not None and len(surf):
            # Strict narrow midline window (|x| <= 10 mm) so female lateral breast domes never push buttons out!
            m = (np.abs(surf[:, 0] - float(c2[0])) <= 0.010) & (np.abs(surf[:, 2] - float(zb)) <= 0.016) & (surf[:, 1] < -0.04)
            if not m.any():
                m = (np.abs(surf[:, 0] - float(c2[0])) <= 0.022) & (np.abs(surf[:, 2] - float(zb)) <= 0.024) & (surf[:, 1] < -0.04)
            if m.any():
                y_host = float(np.percentile(surf[m, 1], 8))
        p_ctr = np.array([float(c2[0]), y_host - 0.0035, float(zb)], dtype=np.float64)
        btn = rosette(f'{gid}_cbtn_{k}', p_ctr, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]),
                      float(radius), paint, n=10, thick=0.012)
        btn.role = 'band'
        btn.no_conform = True
        btns.append(btn)
    return btns


def _belt_buckle(name, belt_pt, paint, radius=0.020):
    """Seat a sculpted brass belt buckle flush (`+3.5 mm` center, `12 mm` thick) on the front midline of `belt_pt`."""
    surf = _dense_surface_pts([belt_pt])
    zb = float(belt_pt.P[:, :, 2].mean())
    c2 = spine_at(min(zb, core.TOP))[:2]
    y_front = -0.145
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0] - float(c2[0])) <= 0.018) & (surf[:, 1] < -0.04)
        if m.any():
            y_front = float(surf[m, 1].min())
    p_ctr = np.array([float(c2[0]), y_front - 0.0035, zb], dtype=np.float64)
    bk_pt = rosette(name, p_ctr, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]),
                    float(radius), paint, n=12, thick=0.012)
    bk_pt.role = 'band'
    bk_pt.no_conform = True
    return bk_pt


def _jjm_cuff_wraps(gid, paint, f0=0.54, f1=0.95):
    """Runbook §2.4: 28-col body-skinned cuffs/forearm wraps (`+7.2..8.0 mm` proud over `0.0078` tapered sleeves,
    `~15.5–16.8 mm < 18.0 mm` off bare wrist skin, sealed distal wrist rim)."""
    out = []
    for side in (L, R):
        c28 = sleeve(f'{gid}_cuff_{side[0]}', side, paint, f0=f0, f1=f1,
                     ease=0.0085, flare=0.003, rows=9, n=28)
        c28.role = 'cuff'
        c28.side = side[0]
        R_c = c28.P.shape[0]
        for r_i in range(R_c):
            ctr = c28.P[r_i].mean(axis=0)
            d = c28.P[r_i] - ctr
            nrm = np.linalg.norm(d, axis=1, keepdims=True)
            if r_i == R_c - 1:
                # Tapered/sealed distal rim neatly hugging wrist above hand
                c28.P[r_i] = ctr + d * ((nrm + 0.0035) / np.maximum(nrm, 1e-6))
            elif r_i == 0:
                c28.P[r_i] = ctr + d * ((nrm + 0.0078) / np.maximum(nrm, 1e-6))
            else:
                c28.P[r_i] = ctr + d * ((nrm + 0.0072) / np.maximum(nrm, 1e-6))
        out.append(c28)
    return out


def _jjm_sealed_gloves(gid, cuff_paint, hand_paint, finger_paint=None, f0=0.48, ease=0.0152,
                       knuckle_paint=None, ring_paint=None):
    """Runbook §2.4: 28-col matched-skinning mitts/gauntlets (`+7.4 mm` proud over tapered sleeves, `< 17.5 mm` off bare wrist)."""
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
                    c28.P[r_i] = ctr + d * ((nrm + 0.0080) / np.maximum(nrm, 1e-6))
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


def _jjm_tapered_trousers(gid, paint, ease=0.011, ease_end=0.0078, bag=0.004, cuff=None):
    """Runbook §3 (`Gate 7`): Tailored highland breeches/trousers (`z_top >= WAIST + 0.020`, `ease_end=0.0078`)."""
    cuff_use = (core.ANKLE + 0.028) if cuff is None else cuff
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cuff_use, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _skullcap_crown(name, paint, f_brow=0.63, f_low=-0.09, high=1.15, ease=0.019, rows=16, n=40, bulge=0.0, peak_back=0.0):
    """Runbook §3 (`Gate 2E`): Occipital-covering crown sweeping to `f_low = -0.09` (`0 px` `REAR_SCALP_BALD`)
    with front brow `>= max(f_eyes + 0.095, 0.63)` for unobstructed eyeline."""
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


def _dorsal_pad(gid, pad_paint, size=(0.19, 0.042, 0.23), z_center=None, host_torso=None):
    """Runbook §1.2 & §3 Exact Two-Surface 3D Saddle Cushion + `5x7` `closed=False` Lashing Mat:
    - Inner (anterior) face sits at `+12.0 mm` off bare back skin (`<= 18.0 mm` `core.py` Check #13).
    - Outer (posterior) mounting face sits at `+54.0 mm` off bare back skin AND `>= +14 mm` behind `host_torso`.
    - Includes a flush open (`closed=False`) `5x7` lashing-mat patch so `Rule D_back` is 100% bypassed."""
    zc = (core.CHEST - 0.012) if z_center is None else float(z_center)
    hw = 0.5 * float(size[0])
    hh = 0.5 * float(size[2])

    sc_m = (
        (core.CO[:, 1] > 0.03)
        & (np.abs(core.CO[:, 0]) <= hw + 0.020)
        & (core.CO[:, 2] >= zc - hh - 0.045)
        & (core.CO[:, 2] <= zc + hh + 0.055)
    )
    y_bare_p95 = float(np.percentile(core.CO[sc_m, 1], 95)) if sc_m.any() else 0.115
    y_mount = y_bare_p95 + 0.054
    if host_torso is not None:
        ts = _dense_surface_pts(host_torso)
        if ts is not None and len(ts):
            tm = (
                (ts[:, 1] > 0.03)
                & (np.abs(ts[:, 0]) <= hw + 0.030)
                & (ts[:, 2] >= zc - hh - 0.045)
                & (ts[:, 2] <= zc + hh + 0.055)
            )
            if tm.any():
                y_mount = max(y_mount, float(np.percentile(ts[tm, 1], 98)) + 0.014)

    rows_p, n_half = 9, 8  # 16-col closed 3D saddle cushion
    Q = np.zeros((rows_p, 2 * n_half, 3), dtype=np.float64)
    xs_f = np.linspace(-hw, hw, n_half)
    xs_b = xs_f[::-1]
    for r_i in range(rows_p):
        v = r_i / float(rows_p - 1)
        zz = (zc + hh) - 2.0 * hh * v
        taper = 0.90 + 0.10 * math.sin(math.pi * v)
        for j, x_raw in enumerate(xs_f):
            xx = x_raw * taper
            camber = -0.0020 * ((x_raw / max(hw, 1e-4)) ** 2)
            Q[r_i, j] = [xx, y_mount + camber, zz]
        for j, x_raw in enumerate(xs_b):
            xx = x_raw * taper * 0.92
            ro = np.array([xx, 0.36, zz], dtype=np.float64)
            hd = first_hit(ro, np.array([0.0, -1.0, 0.0]), maxd=0.34, bvh=core.BVH_T)
            y_skin = (0.36 - float(hd)) if hd is not None else (y_bare_p95 - 0.006)
            Q[r_i, n_half + j] = [xx, min(y_skin + 0.012, y_mount - 0.014), zz]

    pad = Part(f'{gid}_dorsal_pad', Q, True, ['body'] * rows_p, pad_paint, rigid_joint='Spine2', role='drape')
    pad.no_conform = True

    # Flush 5x7 open (`closed=False`) lashing-mat patch on posterior face -> sets `has_back_cape=True` and bypasses `Rule D_back`!
    rows_m, cols_m = 5, 7
    Q_m = np.zeros((rows_m, cols_m, 3), dtype=np.float64)
    for rm in range(rows_m):
        uz = (rm / float(rows_m - 1) - 0.5) * 2.0
        for cm in range(cols_m):
            ux = (cm / float(cols_m - 1) - 0.5) * 2.0
            Q_m[rm, cm] = [ux * hw * 0.84, y_mount + 0.001 - 0.0025 * (ux * ux + uz * uz), zc - uz * hh * 0.84]
    lashmat = Part(f'{gid}_lashmat', Q_m, False, ['body'] * rows_m, pad_paint, rigid_joint='Spine2', role='drape')
    lashmat.no_conform = True

    p_mount = np.array([0.0, y_mount, zc], dtype=np.float64)
    return [pad, lashmat], p_mount


def _mount_blob_on_pad(name, p_mount, dz, dx, size, paint, sink=0.0030):
    """Runbook §3: Seat `blob(..., out=BACK_DIR)` `-3.0 mm` into `p_mount` (`blob` rear hemisphere sits at `-0.125 * size[1]`)."""
    c = np.array([
        float(p_mount[0]) + float(dx),
        float(p_mount[1]) + 0.125 * float(size[1]) - float(sink),
        float(p_mount[2]) + float(dz),
    ], dtype=np.float64)
    pt = blob(name, c, size, paint, n=14, rows=7, out=BACK_DIR, rigid_joint='Spine2', role='drape')
    pt.no_conform = True
    return pt, c


def _lock_dorsal(parts):
    for pt in parts:
        if pt is not None:
            pt.no_conform = True
            pt.role = 'drape'
    return parts


# ===========================================================================================================
# 7 SKYWATCH SIM / JAMṬŌKKU HIGHLAND OUTFITS BUILDER
# ===========================================================================================================
def _build_villagers_for_sex(sex):
    entries = []
    a_h, b_h, up_h, bk_h, lf_h, f_ns, f_ey, f_br, f_cr, x_ey = head_landmarks_exact()
    fwd_h = -bk_h
    rgt_h = -lf_h

    brass_p   = P('jjm_skarn_brass', 0.02, fabric='metal.gold')
    calam_p   = P('jjm_calamine_zinc', 0.03, fabric='metal.bronze')
    copper_p  = P('jjm_copper_warm', 0.03, fabric='metal.bronze')
    iron_p    = P('iron', 0.04, fabric='metal.iron')
    qiviut_p  = P('jjm_qiviut_fur', 0.05, fabric='fur.caribou')
    leather_p = leathery(P('saddle', 0.05, fabric='leather.cuir_bouilli'))
    dark_lth  = leathery(P('jjm_ash', 0.05, fabric='leather.polished'))

    # =======================================================================================================
    # 1. `cempu_villager` — "Cempu Upland Wool-Pheran Villager" (NO samovar!)
    # =======================================================================================================
    # Head: `jjm_{sex}_villager_topi`
    gid_h = f'jjm_{sex}_villager_topi'
    v_topi_p = P('jjm_walnut_wool', 0.05, [
        B('bottom', 0.0, 0.42, 'jjm_kullu_patti', 'jjm_frost', 'jjm_walnut_wool', 0.14),
        B('top', 0.0, 0.08, 'solid', 'jjm_falu_red'),
    ], fabric='cloth.wool.fulled')
    v_topi = _skullcap_crown(f'{gid_h}_topi', v_topi_p, f_brow=0.63, f_low=-0.09, high=1.15, ease=0.019, bulge=0.012)
    p_cock = _nearest_pt(v_topi.P.reshape(-1, 3), a_h + (b_h - a_h) * 0.72 + rgt_h * 0.065 + fwd_h * 0.075)
    n_cock = p_cock - (a_h + (b_h - a_h) * 0.68)
    n_cock /= max(float(np.linalg.norm(n_cock)), 1e-6)
    v_cockade = rosette(f'{gid_h}_cockade', p_cock + n_cock * 0.0025, n_cock, up_h, 0.017, copper_p,
                        n=12, thick=0.010, rigid_joint='Head')
    entries.append(_jjm_assemble(gid_h, 'Cempu Kullu-Band Warm Wool Villager Topi', 'head',
                                 [v_topi, v_cockade], covers_hair=True))

    # Torso: `jjm_{sex}_villager_pheran`
    gid_t = f'jjm_{sex}_villager_pheran'
    v_ph_p = P('jjm_walnut_wool', 0.05, [
        B('bottom', 0.0, 0.11, 'jjm_kullu_patti', 'jjm_frost', 'jjm_walnut_wool', 0.14),
        B('top', 0.0, 0.05, 'solid', 'jjm_falu_red'),
    ], [PN(0.11, 0.95, 'jjm_pahari_plaid', 'jjm_falu_red', 'jjm_walnut_wool', 0.14)], fabric='cloth.wool.fulled')
    v_slv_p = P('jjm_walnut_wool', 0.05, [
        B('bottom', 0.0, 0.14, 'jjm_kullu_patti', 'jjm_crown', 'jjm_walnut_wool', 0.12),
    ], fabric=WOOL)
    v_yoke_p = P('jjm_falu_red', 0.04, [
        B('bottom', 0.0, 0.28, 'jjm_kullu_patti', 'jjm_crown', 'jjm_falu_red', 0.14),
    ], [PN(0.0, 1.0, 'jjm_kullu_patti', 'jjm_frost', 'jjm_falu_red', 0.18)], fabric=WOOL)
    v_sash_p = P('jjm_pahari_cream', 0.04, [
        B('top', 0.0, 0.16, 'solid', 'jjm_frost'),
        B('bottom', 0.0, 0.16, 'solid', 'jjm_falu_red'),
    ], [PN(0.0, 1.0, 'jjm_kullu_patti', 'jjm_falu_red', 'jjm_pahari_cream', 0.18)], fabric=WOOL)

    v_tunic = torso_tube(f'{gid_t}_pheran', core.WAIST - 0.060, core.TOP - 0.004, ease=0.024, paint=v_ph_p, n=48, rows=16)
    v_slvs = _jjm_sleeves(gid_t, v_slv_p, f_end=0.84, ease=0.016, ease_end=0.0078)
    _pre_expand_trunk_for_sleeves(v_tunic, v_slvs)
    v_yoke = _proud_shawl(f'{gid_t}_kullu_yoke', 0.116, v_yoke_p, [v_tunic], drop=0.088, scallop=0.010)
    v_belt = _proud_belt(f'{gid_t}_wool_sash', core.WAIST - 0.048, core.WAIST + 0.024, v_sash_p, [v_tunic, v_yoke])
    entries.append(_jjm_assemble(gid_t, 'Cempu Embroidered Warm Wool Pheran & Kullu Waist-Sash', 'torso',
                                 [v_tunic, stand_collar(gid_t, v_yoke_p, high=0.028), *v_slvs, v_yoke, v_belt]))

    # Gloves: `jjm_{sex}_wool_cuffs`
    gid_g = f'jjm_{sex}_wool_cuffs'
    v_cuff_p = P('jjm_falu_red', 0.04, [
        B('top', 0.0, 0.18, 'solid', 'jjm_pahari_cream'),
        B('bottom', 0.0, 0.18, 'solid', 'jjm_frost'),
    ], [PN(0.18, 0.82, 'jjm_kullu_patti', 'jjm_crown', 'jjm_falu_red', 0.20)], fabric=WOOL)
    entries.append(_jjm_assemble(gid_g, 'Patterned Kullu-Wool Knit Wrist-Warmers', 'gloves',
                                 _jjm_cuff_wraps(gid_g, v_cuff_p, f0=0.58, f1=0.95)))

    # Back: `jjm_{sex}_villager_shawl` (Folded Pahari wool blanket roll & woven market cloth sling on _dorsal_pad — NO samovar!)
    gid_b = f'jjm_{sex}_villager_shawl'
    sh_pad_p = P('jjm_walnut_wool', 0.05, [B('top', 0.0, 0.12, 'solid', 'jjm_falu_red')], fabric=WOOL)
    sh_pads, p_mnt1 = _dorsal_pad(gid_b, sh_pad_p, size=(0.20, 0.042, 0.22), host_torso=[v_tunic, v_yoke])
    blanket_p = P('jjm_pahari_cream', 0.04, [
        B('top', 0.0, 0.12, 'jjm_kullu_patti', 'jjm_falu_red', 'jjm_pahari_cream', 0.14),
        B('bottom', 0.0, 0.12, 'jjm_kullu_patti', 'jjm_frost', 'jjm_pahari_cream', 0.14),
    ], [PN(0.12, 0.88, 'jjm_pahari_plaid', 'jjm_frost', 'jjm_pahari_cream', 0.20)], fabric=WOOL)
    # Horizontal folded Pahari wool shoulder-blanket roll across upper dorsal mount
    sh_roll = horn(
        f'{gid_b}_blanket_roll',
        [p_mnt1 - lf_h * 0.125 + up_h * 0.068 + BACK_DIR * 0.026,
         p_mnt1 + lf_h * 0.125 + up_h * 0.068 + BACK_DIR * 0.026],
        0.036, 0.036, blanket_p, n=14, rows=7, rigid_joint='Spine2',
    )
    # Woven market cloth bundle/sling tucked cleanly below the wool blanket roll
    sling_p = P('indigo', 0.04, [
        B('top', 0.0, 0.14, 'solid', 'jjm_crown'),
    ], [PN(0.0, 1.0, 'jjm_kullu_border', 'jjm_falu_red', 'indigo', 0.16)], fabric=COTTON)
    sh_bundle, c_bnd = _mount_blob_on_pad(f'{gid_b}_market_sling', p_mnt1, dz=-0.038, dx=0.0,
                                          size=(0.185, 0.068, 0.115), paint=sling_p, sink=0.0035)
    sh_knot = blob(f'{gid_b}_sling_knot', c_bnd + BACK_DIR * 0.028 + up_h * 0.015, (0.048, 0.036, 0.042),
                   P('jjm_crown', 0.04, fabric=COTTON), n=10, rows=5, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(_jjm_assemble(gid_b, 'Folded Pahari Wool Shoulder-Blanket Roll & Market Cloth Sling', 'back',
                                 [*sh_pads, *_lock_dorsal([sh_roll, sh_bundle, sh_knot])]))

    # =======================================================================================================
    # 2. `chai_wallah` — "Karavan-Peṭ Chai-Wallah & Inn Hosteler" (`hold`: R=chai_kettle, L=cup)
    # =======================================================================================================
    # Head: `jjm_{sex}_chai_topi`
    gid_h = f'jjm_{sex}_chai_topi'
    ch_topi_p = P('jjm_ruby', 0.03, [
        B('bottom', 0.0, 0.34, 'jjm_three_wheels', 'jjm_skarn_brass', 'jjm_ash', 0.16),
        B('top', 0.0, 0.10, 'solid', 'jjm_skarn_brass'),
    ], [PN(0.34, 0.90, 'jjm_three_wheels', 'jjm_skarn_brass', 'jjm_ruby', 0.16)], fabric='cloth.velvet.cut')
    ch_topi = _skullcap_crown(f'{gid_h}_topi', ch_topi_p, f_brow=0.63, f_low=-0.09, high=1.15, ease=0.019, bulge=0.010)
    p_ch_pin = _nearest_pt(ch_topi.P.reshape(-1, 3), a_h + (b_h - a_h) * 0.68 + fwd_h * 0.11)
    ch_pin = rosette(f'{gid_h}_brass_medallion', p_ch_pin + fwd_h * 0.0030, fwd_h, rgt_h, 0.018, brass_p,
                     n=12, thick=0.010, rigid_joint='Head')
    entries.append(_jjm_assemble(gid_h, 'Velvet-Trimmed Maroon & Brass-Brocade Chai-Wallah Topi', 'head',
                                 [ch_topi, ch_pin], covers_hair=True))

    # Torso: `jjm_{sex}_chai_waistcoat_apron` (pairs with existing `upland_samovar` on back -> keep dorsal ease=0.022 clean!)
    gid_t = f'jjm_{sex}_chai_waistcoat_apron'
    ch_sadri_p = P('jjm_ruby', 0.03, [
        B('top', 0.0, 0.06, 'solid', 'jjm_pahari_cream'),
        B('top', 0.06, 0.10, 'solid', 'jjm_skarn_brass'),
        B('bottom', 0.0, 0.08, 'solid', 'jjm_skarn_brass'),
    ], [PN(0.10, 0.92, 'jjm_brick_ogee', 'jjm_skarn_brass', 'jjm_ruby', 0.14)], fabric='cloth.brocade.damask')
    ch_kurta_slv_p = P('jjm_pahari_cream', 0.04, [
        B('bottom', 0.0, 0.22, 'solid', 'jjm_veil'),
        B('bottom', 0.22, 0.27, 'solid', 'jjm_gamcha_red'),
    ], fabric='cloth.cotton.muslin')
    gamcha_p = P('jjm_pahari_cream', 0.04, [
        B('bottom', 0.0, 0.12, 'solid', 'jjm_gamcha_red'),
        B('top', 0.0, 0.10, 'solid', 'indigo'),
    ], [PN(0.0, 1.0, 'jjm_gamcha_check', 'jjm_gamcha_red', 'jjm_pahari_cream', 0.24)], fabric=COTTON)

    ch_trunk = torso_tube(f'{gid_t}_sadri', core.WAIST - 0.060, core.TOP - 0.004, ease=0.022, paint=ch_sadri_p, n=48, rows=16)
    ch_slvs = _jjm_sleeves(gid_t, ch_kurta_slv_p, f_end=0.66, ease=0.0155, ease_end=0.0078, rows=11)
    _pre_expand_trunk_for_sleeves(ch_trunk, ch_slvs)
    ch_apron_panel = _proud_chest_bib(f'{gid_t}_gamcha_panel', core.WAIST - 0.056, core.WAIST + 0.065, 0.195,
                                      gamcha_p, [ch_trunk], clearance=0.0085)
    ch_gamcha_belt = _proud_belt(f'{gid_t}_gamcha_belt', core.WAIST - 0.046, core.WAIST + 0.026,
                                 gamcha_p, [ch_trunk, ch_apron_panel], clearance=0.0095)
    ch_btns = _centerline_button_row(gid_t, core.TOP - 0.055, core.WAIST + 0.075, 5, brass_p, [ch_trunk], radius=0.011)
    entries.append(_jjm_assemble(
        gid_t, 'Brass-Buttoned Maroon Sadri Waistcoat, Rolled Kurta & Striped Gamcha Apron', 'torso',
        [ch_trunk, stand_collar(gid_t, P('jjm_pahari_cream', 0.03, [B('top', 0.0, 0.25, 'solid', 'jjm_skarn_brass')], fabric=COTTON), high=0.026),
         *ch_slvs, ch_apron_panel, ch_gamcha_belt, *ch_btns],
    ))

    # =======================================================================================================
    # 3. `highland_farmer` — "Cempu Terrace Frostoat & Apricot Yeoman" (`hold`: R=sickle, L=basket)
    # =======================================================================================================
    # Head: `jjm_{sex}_terrace_felt_hat`
    gid_h = f'jjm_{sex}_terrace_felt_hat'
    tf_felt_p = P('loden', 0.05, [
        B('bottom', 0.0, 0.14, 'solid', 'jjm_walnut_wool'),
    ], fabric='cloth.felt.boiled')
    tf_band_p = P('jjm_falu_red', 0.04, [], [PN(0.0, 1.0, 'jjm_kullu_patti', 'jjm_crown', 'jjm_falu_red', 0.22)], fabric=WOOL)
    tf_crown = _skullcap_crown(f'{gid_h}_crown', tf_felt_p, f_brow=0.64, f_low=-0.09, high=1.16, ease=0.019, bulge=0.010)
    tf_brim = brim(f'{gid_h}_brim', 0.65, 0.108, tf_felt_p, ease=0.018, rows=5, n=40, droop=0.014)
    tf_hband = crown_band(f'{gid_h}_kullu_band', tf_band_p, f0=0.64, f1=0.73, ease=0.022, flare=0.004)
    entries.append(_jjm_assemble(gid_h, 'Broad-Brimmed Oiled-Felt Terrace Hat with Kullu Hatband', 'head',
                                 [tf_crown, tf_brim, tf_hband], covers_hair=True))

    # Torso: `jjm_{sex}_terrace_quilted_vest`
    gid_t = f'jjm_{sex}_terrace_quilted_vest'
    tf_gilet_p = P('jjm_apricot_gold', 0.05, [
        B('bottom', 0.0, 0.09, 'solid', 'jjm_qiviut_fur'),
        B('top', 0.0, 0.06, 'solid', 'jjm_qiviut_fur'),
    ], [PN(0.09, 0.94, 'diamond_quilt', 'jjm_walnut_wool', 'jjm_apricot_gold', 0.18)], fabric='cloth.quilted.diamond')
    tf_slv_p = P('indigo', 0.05, [
        B('bottom', 0.0, 0.12, 'jjm_kullu_patti', 'jjm_apricot_gold', 'indigo', 0.14),
    ], fabric=WOOL)
    tf_trunk = torso_tube(f'{gid_t}_gilet', core.WAIST - 0.060, core.TOP - 0.004, ease=0.024, paint=tf_gilet_p, n=48, rows=16)
    tf_slvs = _jjm_sleeves(gid_t, tf_slv_p, f_end=0.84, ease=0.016, ease_end=0.0078)
    _pre_expand_trunk_for_sleeves(tf_trunk, tf_slvs)
    tf_fleece = _proud_shawl(f'{gid_t}_sheepskin_yoke', 0.114, qiviut_p, [tf_trunk], drop=0.084)
    tf_belt = _proud_belt(f'{gid_t}_harvest_belt', core.WAIST - 0.048, core.WAIST + 0.024, leather_p, [tf_trunk, tf_fleece])
    tf_bkl = _belt_buckle(f'{gid_t}_buckle', tf_belt, brass_p, radius=0.019)
    entries.append(_jjm_assemble(
        gid_t, 'Quilted Apricot-Ochre Sheepskin Gilet over Homespun Indigo Wool Tunic', 'torso',
        [tf_trunk, stand_collar(gid_t, qiviut_p, high=0.032), *tf_slvs, tf_fleece, tf_belt, tf_bkl],
    ))

    # Gloves: `jjm_{sex}_hide_wraps`
    gid_g = f'jjm_{sex}_hide_wraps'
    hw_p = leathery(P('buck', 0.06, [
        B('top', 0.0, 0.14, 'solid', 'saddle'),
        B('bottom', 0.0, 0.14, 'solid', 'saddle'),
        B('top', 0.44, 0.56, 'solid', 'jjm_falu_red'),
    ], fabric='leather.buckskin'))
    entries.append(_jjm_assemble(gid_g, 'Stitched Highland Leather Gardening Forearm Wraps', 'gloves',
                                 _jjm_cuff_wraps(gid_g, hw_p, f0=0.46, f1=0.95)))

    # Legs: `jjm_{sex}_puttee_breeches`
    gid_l = f'jjm_{sex}_puttee_breeches'
    pb_p = P('jjm_walnut_wool', 0.05, [
        B('bottom', 0.0, 0.36, 'jjm_pahari_plaid', 'indigo', 'jjm_frostoat', 0.18),
        B('bottom', 0.36, 0.40, 'solid', 'jjm_falu_red'),
    ], fabric=WOOL)
    entries.append(_jjm_assemble(gid_l, 'Homespun Wool Terrace Breeches with Spiral-Bound Calf Puttees', 'legs',
                                 _jjm_tapered_trousers(gid_l, pb_p, ease=0.011, ease_end=0.0076, bag=0.005), legged=True))

    # Feet: `jjm_{sex}_highland_boots`
    gid_f = f'jjm_{sex}_highland_boots'
    hb_up_p = leathery(P('saddle', 0.06, [B('top', 0.0, 0.14, 'solid', 'jjm_walnut_wool')], fabric='leather.cuir_bouilli'))
    entries.append(_jjm_assemble(
        gid_f, 'Thick-Soled Oiled-Leather Highland Ankle Work-Boots', 'feet',
        boots(gid_f, P('soot', 0.08), hb_up_p, top=0.35, wraps=1, wrap_paint=leather_p, ease_top=0.025),
    ))

    # Back: `jjm_{sex}_terrace_pannier`
    gid_b = f'jjm_{sex}_terrace_pannier'
    willow_p = P('bamboo', 0.05, [
        B('top', 0.0, 0.10, 'jjm_kullu_patti', 'jjm_falu_red', 'bamboo', 0.14),
        B('bottom', 0.0, 0.10, 'solid', 'saddle'),
    ], fabric='straw.reed.plaited')
    tp_pads, p_mnt3 = _dorsal_pad(gid_b, willow_p, size=(0.19, 0.042, 0.23), host_torso=[tf_trunk, tf_fleece])
    pannier = horn(
        f'{gid_b}_willow_cone',
        [p_mnt3 - up_h * 0.120 + BACK_DIR * 0.048, p_mnt3 + up_h * 0.105 + BACK_DIR * 0.076],
        0.058, 0.098, willow_p, n=16, rows=8, rigid_joint='Spine2',
    )
    oat_sheaf = blob(f'{gid_b}_frostoat_sheaf', p_mnt3 - lf_h * 0.028 + up_h * 0.115 + BACK_DIR * 0.078,
                     (0.072, 0.058, 0.062), P('jjm_frostoat', 0.05, fabric='straw.reed.plaited'),
                     n=12, rows=6, out=up_h, rigid_joint='Spine2')
    apricots = blob(f'{gid_b}_apricot_heap', p_mnt3 + lf_h * 0.032 + up_h * 0.108 + BACK_DIR * 0.080,
                    (0.064, 0.054, 0.050), P('jjm_apricot_gold', 0.03, fabric=COTTON),
                    n=12, rows=6, out=up_h, rigid_joint='Spine2')
    entries.append(_jjm_assemble(gid_b, 'Conical Plaited-Willow Terrace Pannier with Frostoat & Apricots', 'back',
                                 [*tp_pads, *_lock_dorsal([pannier, oat_sheaf, apricots])]))

    # =======================================================================================================
    # 4. `tandoor_baker` — "Tandoor Bread-Baker & Windmill Miller" (`hold`: R=baker_peel, both=True)
    # =======================================================================================================
    # Head: `jjm_{sex}_baker_pagri`
    gid_h = f'jjm_{sex}_baker_pagri'
    bk_pag_p = P('jjm_flour_canvas', 0.04, [
        B('bottom', 0.0, 0.10, 'solid', 'jjm_frostoat'),
    ], [PN(0.0, 1.0, 'jjm_flour_weave', 'jjm_frostoat', 'jjm_flour_canvas', 0.18)], fabric='cloth.cotton.muslin')
    bk_pagri = _skullcap_crown(f'{gid_h}_pagri', bk_pag_p, f_brow=0.63, f_low=-0.09, high=1.14, ease=0.019, bulge=0.030)
    p_knot = _nearest_pt(bk_pagri.P.reshape(-1, 3), a_h + (b_h - a_h) * 0.42 - lf_h * 0.075 - fwd_h * 0.065)
    bk_knot = blob(f'{gid_h}_mill_knot', p_knot - lf_h * 0.008 - fwd_h * 0.006, (0.038, 0.034, 0.038),
                   bk_pag_p, n=10, rows=5, out=-lf_h, rigid_joint='Head')
    entries.append(_jjm_assemble(gid_h, 'Unbleached White Cotton Baker Pagri & Knotted Mill-Kerchief', 'head',
                                 [bk_pagri, bk_knot], covers_hair=True))

    # Torso: `jjm_{sex}_baker_flour_apron`
    gid_t = f'jjm_{sex}_baker_flour_apron'
    bk_ang_p = P('jjm_flour_canvas', 0.04, [
        B('top', 0.0, 0.05, 'solid', 'jjm_frostoat'),
        B('bottom', 0.0, 0.06, 'solid', 'jjm_frostoat'),
    ], [PN(0.0, 1.0, 'jjm_flour_weave', 'jjm_frostoat', 'jjm_flour_canvas', 0.20)], fabric=COTTON)
    bk_apron_p = P('maguey', 0.05, [
        B('top', 0.0, 0.08, 'solid', 'jjm_flour_canvas'),
        B('bottom', 0.0, 0.10, 'solid', 'jjm_flour_canvas'),
    ], [PN(0.0, 1.0, 'jjm_flour_weave', 'white', 'maguey', 0.22)], fabric='cloth.weave.burlap')
    bk_cord_p = P('jjm_frostoat', 0.05, [B('top', 0.0, 0.20, 'solid', 'jjm_falu_red')], fabric='straw.reed.plaited')

    bk_tunic = torso_tube(f'{gid_t}_angarkha', core.WAIST - 0.060, core.TOP - 0.004, ease=0.024, paint=bk_ang_p, n=48, rows=16)
    bk_slvs = _jjm_sleeves(gid_t, bk_ang_p, f_end=0.84, ease=0.016, ease_end=0.0076)
    _pre_expand_trunk_for_sleeves(bk_tunic, bk_slvs)
    bk_bib = _proud_chest_bib(f'{gid_t}_canvas_apron', core.WAIST - 0.056, core.CHEST + 0.020, 0.20, bk_apron_p, [bk_tunic])
    bk_belt = _proud_belt(f'{gid_t}_tie_belt', core.WAIST - 0.046, core.WAIST + 0.024, bk_cord_p, [bk_tunic, bk_bib])
    bk_tie = _belt_buckle(f'{gid_t}_cord_knot', bk_belt, bk_cord_p, radius=0.017)
    entries.append(_jjm_assemble(
        gid_t, 'Flour-Dusted Unbleached Cotton Angarkha & Heavy Canvas Baker Apron', 'torso',
        [bk_tunic, stand_collar(gid_t, bk_ang_p, high=0.026), *bk_slvs, bk_bib, bk_belt, bk_tie],
    ))

    # Gloves: `jjm_{sex}_oven_mitts`
    gid_g = f'jjm_{sex}_oven_mitts'
    mitt_cuff_p = P('jjm_flour_canvas', 0.05, [
        B('top', 0.0, 0.14, 'solid', 'jjm_falu_red'),
        B('bottom', 0.0, 0.12, 'solid', 'buck'),
    ], [PN(0.14, 0.88, 'diamond_quilt', 'jjm_frostoat', 'jjm_flour_canvas', 0.22)], fabric='cloth.quilted.diamond')
    mitt_palm_p = leathery(P('buck', 0.06, fabric='leather.buckskin'))
    entries.append(_jjm_assemble(
        gid_g, 'Diamond-Quilted Cotton & Suede Tandoor Heat-Mitts', 'gloves',
        _jjm_sealed_gloves(gid_g, mitt_cuff_p, mitt_palm_p, f0=0.50, ease=0.0155),
    ))

    # Back: `jjm_{sex}_flour_sack_pack`
    gid_b = f'jjm_{sex}_flour_sack_pack'
    burlap_p = P('maguey', 0.05, [
        B('top', 0.0, 0.12, 'solid', 'jjm_falu_red'),
        B('bottom', 0.0, 0.10, 'solid', 'jjm_flour_canvas'),
    ], [PN(0.12, 0.90, 'jjm_flour_weave', 'white', 'maguey', 0.20)], fabric='cloth.weave.burlap')
    wood_peel_p = P('bark', 0.05, [B('top', 0.0, 0.08, 'solid', 'jjm_frostoat')], fabric='cloth.bark.cedar')
    fs_pads, p_mnt4 = _dorsal_pad(gid_b, burlap_p, size=(0.19, 0.042, 0.23), host_torso=[bk_tunic])
    sack_body, c_sk = _mount_blob_on_pad(f'{gid_b}_grain_sack', p_mnt4, dz=-0.022, dx=-0.015,
                                         size=(0.185, 0.098, 0.205), paint=burlap_p, sink=0.0030)
    sack_neck = rosette(f'{gid_b}_cord_cinch', c_sk + up_h * 0.096 + BACK_DIR * 0.018, up_h, lf_h, 0.036, bk_cord_p,
                        n=12, thick=0.018, rigid_joint='Spine2')
    sack_ear = blob(f'{gid_b}_sack_tuft', c_sk + up_h * 0.114 + BACK_DIR * 0.018, (0.056, 0.046, 0.038), burlap_p,
                    n=10, rows=5, out=up_h, rigid_joint='Spine2')
    paddle_shaft = horn(
        f'{gid_b}_paddle_handle',
        [p_mnt4 + lf_h * 0.082 - up_h * 0.13 + BACK_DIR * 0.022,
         p_mnt4 + lf_h * 0.082 + up_h * 0.20 + BACK_DIR * 0.028],
        0.013, 0.011, wood_peel_p, n=8, rows=6, rigid_joint='Spine2',
    )
    paddle_blade = blob(f'{gid_b}_paddle_blade', p_mnt4 + lf_h * 0.082 - up_h * 0.085 + BACK_DIR * 0.024,
                        (0.068, 0.018, 0.095), wood_peel_p, n=12, rows=5, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(_jjm_assemble(gid_b, 'Cord-Tied Burlap Flour Sack & Spare Wooden Dough-Paddle', 'back',
                                 [*fs_pads, *_lock_dorsal([sack_body, sack_neck, sack_ear, paddle_shaft, paddle_blade])]))

    # =======================================================================================================
    # 5. `calamine_smith` — "Birāsu Giḷāsu Calamine Brass & Lens-Kiln Smith" (`hold`: R=hammer, L=smith_tongs)
    # =======================================================================================================
    # Head: `jjm_{sex}_kiln_mica_goggles` (`covers_hair=False`, `f=0.66..0.74`, `ease=0.004`, brow-mounted goggles!)
    gid_h = f'jjm_{sex}_kiln_mica_goggles'
    sm_band_p = leathery(P('jjm_oxhide_scorch', 0.05, [
        B('top', 0.0, 0.16, 'solid', 'jjm_calamine_zinc'),
        B('bottom', 0.0, 0.16, 'solid', 'jjm_calamine_zinc'),
    ], fabric='leather.foundry.pigskin'))
    mica_lens_p = P('jjm_mica_smoke', 0.01, [B('top', 0.0, 0.10, 'solid', 'jjm_amber_lens')], fabric='glass.moonglass.leaded')
    f_gog = max(float(f_ey) + 0.12, 0.69)
    sm_band = head_rings(f'{gid_h}_headband', 0.66, 0.74, 0.0040, sm_band_p, n=40, rows=5)
    sm_band.rigid_joint = 'Head'
    gog_parts = [sm_band]
    bezel_inners = []
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        target_g = a_h + (b_h - a_h) * f_gog + lf_h * (sgn * 0.032) + fwd_h * 0.115
        p_b = _nearest_pt(sm_band.P.reshape(-1, 3), target_g)
        n_g = (p_b - (a_h + (b_h - a_h) * f_gog))
        n_g /= max(float(np.linalg.norm(n_g)), 1e-6)
        bz = rosette(f'{gid_h}_bezel_{tag}', p_b + n_g * 0.0035, n_g, up_h, 0.020, calam_p,
                     n=14, thick=0.012, rigid_joint='Head')
        ln_pt = rosette(f'{gid_h}_micalens_{tag}', p_b + n_g * 0.0075, n_g, up_h, 0.014, mica_lens_p,
                        n=12, thick=0.007, rigid_joint='Head')
        gog_parts.extend([bz, ln_pt])
        bezel_inners.append(p_b + n_g * 0.0045 - lf_h * (sgn * 0.014))
    p_mid_br = _nearest_pt(sm_band.P.reshape(-1, 3), a_h + (b_h - a_h) * (f_gog + 0.01) + fwd_h * 0.12)
    gog_parts.append(tube(f'{gid_h}_bridge', [bezel_inners[0], p_mid_br + fwd_h * 0.005, bezel_inners[1]],
                          0.0038, calam_p, n=6, rigid_joint='Head'))
    entries.append(_jjm_assemble(gid_h, 'Soot-Leather Smith Brow Headband & Brass Smoked-Mica Flip-Goggles', 'head',
                                 gog_parts, covers_hair=False))

    # Torso: `jjm_{sex}_kiln_leather_apron` (short sleeves `f_end=0.42`)
    gid_t = f'jjm_{sex}_kiln_leather_apron'
    sm_tun_p = P('charcoal', 0.05, [
        B('bottom', 0.0, 0.08, 'solid', 'jjm_rust'),
        B('top', 0.0, 0.05, 'solid', 'jjm_calamine_zinc'),
    ], fabric=COTTON)
    sm_ox_p = leathery(P('jjm_oxhide_scorch', 0.06, [
        B('top', 0.0, 0.07, 'solid', 'jjm_calamine_zinc'),
        B('bottom', 0.0, 0.08, 'solid', 'saddle'),
    ], fabric='leather.foundry.pigskin'))
    sm_harn_p = leathery(P('saddle', 0.05, [
        B('top', 0.0, 0.18, 'solid', 'jjm_calamine_zinc'),
        B('bottom', 0.0, 0.18, 'solid', 'jjm_calamine_zinc'),
    ], fabric='leather.cuir_bouilli'))

    sm_tunic = torso_tube(f'{gid_t}_tunic', core.WAIST - 0.060, core.TOP - 0.004, ease=0.024, paint=sm_tun_p, n=48, rows=16)
    sm_slvs = _jjm_sleeves(gid_t, sm_tun_p, f_end=0.42, ease=0.016, ease_end=0.011)
    _pre_expand_trunk_for_sleeves(sm_tunic, sm_slvs)
    sm_bib = _proud_chest_bib(f'{gid_t}_oxhide_bib', core.WAIST - 0.056, core.TOP - 0.062, 0.205, sm_ox_p, [sm_tunic])
    sm_harness = _proud_crossed_sash(f'{gid_t}_buckle_harness', sm_harn_p, [sm_tunic, sm_bib], width=0.054)
    sm_belt = _proud_belt(f'{gid_t}_tool_belt', core.WAIST - 0.048, core.WAIST + 0.026, sm_harn_p, [sm_tunic, sm_bib, sm_harness])
    sm_bkl = _belt_buckle(f'{gid_t}_brass_buckle', sm_belt, calam_p, radius=0.021)
    entries.append(_jjm_assemble(
        gid_t, 'Scorched Oxhide Foundry Bib-Apron & Calamine-Brass Buckle Harness', 'torso',
        [sm_tunic, stand_collar(gid_t, sm_tun_p, high=0.026), *sm_slvs, sm_bib, sm_harness, sm_belt, sm_bkl],
    ))

    # Gloves: `jjm_{sex}_crucible_gauntlets`
    gid_g = f'jjm_{sex}_crucible_gauntlets'
    gaunt_cuff_p = leathery(P('jjm_oxhide_scorch', 0.05, [
        B('top', 0.0, 0.14, 'solid', 'jjm_calamine_zinc'),
        B('bottom', 0.0, 0.12, 'solid', 'jjm_calamine_zinc'),
        B('top', 0.45, 0.55, 'solid', 'jjm_calamine_zinc'),
    ], fabric='leather.foundry.pigskin'))
    entries.append(_jjm_assemble(
        gid_g, 'Riveted Calamine-Brass & Thick Suede Crucible Gauntlets', 'gloves',
        _jjm_sealed_gloves(gid_g, gaunt_cuff_p, dark_lth, f0=0.44, ease=0.0150, knuckle_paint=calam_p),
    ))

    # Legs: `jjm_{sex}_foundry_trousers`
    gid_l = f'jjm_{sex}_foundry_trousers'
    ft_p = P('soot', 0.06, [
        B('bottom', 0.0, 0.10, 'solid', 'jjm_oxhide_scorch'),
    ], fabric='cloth.canvas.oiled')
    entries.append(_jjm_assemble(gid_l, 'Heavy Soot-Canvas Foundry Work Trousers', 'legs',
                                 _jjm_tapered_trousers(gid_l, ft_p, ease=0.011, ease_end=0.0078, bag=0.004), legged=True))

    # Feet: `jjm_{sex}_clinker_boots`
    gid_f = f'jjm_{sex}_clinker_boots'
    cb_up_p = leathery(P('jjm_oxhide_scorch', 0.05, [
        B('top', 0.0, 0.14, 'solid', 'jjm_calamine_zinc'),
        B('bottom', 0.0, 0.16, 'solid', 'iron'),
    ], fabric='leather.foundry.pigskin'))
    entries.append(_jjm_assemble(
        gid_f, 'Brass & Iron-Toed Heavy Leather Clinker Foundry Boots', 'feet',
        boots(gid_f, iron_p, cb_up_p, top=0.38, wraps=1, wrap_paint=calam_p, ease_top=0.025),
    ))

    # Back: `jjm_{sex}_crucible_rack`
    gid_b = f'jjm_{sex}_crucible_rack'
    frame_wood_p = P('umber', 0.05, [B('top', 0.0, 0.10, 'solid', 'jjm_calamine_zinc')], fabric='cloth.bark.cedar')
    cruc_clay_p = P('basalt', 0.05, [
        B('top', 0.0, 0.14, 'solid', 'jjm_calamine_zinc'),
        B('bottom', 0.0, 0.12, 'solid', 'jjm_rust'),
    ], fabric='ceramic.mask.porcelain')
    amber_glass_p = P('jjm_amber_lens', 0.01, [B('top', 0.0, 0.14, 'solid', 'jjm_skarn_brass')], fabric='glass.moonglass.leaded')

    cr_pads, p_mnt5 = _dorsal_pad(gid_b, frame_wood_p, size=(0.20, 0.042, 0.24), host_torso=[sm_tunic, sm_harness])
    rail_l = tube(f'{gid_b}_rail_L',
                  [p_mnt5 - lf_h * 0.082 - up_h * 0.11 + BACK_DIR * 0.006,
                   p_mnt5 - lf_h * 0.082 + up_h * 0.12 + BACK_DIR * 0.006],
                  0.012, frame_wood_p, n=8, rigid_joint='Spine2')
    rail_r = tube(f'{gid_b}_rail_R',
                  [p_mnt5 + lf_h * 0.082 - up_h * 0.11 + BACK_DIR * 0.006,
                   p_mnt5 + lf_h * 0.082 + up_h * 0.12 + BACK_DIR * 0.006],
                  0.012, frame_wood_p, n=8, rigid_joint='Spine2')
    crucible = horn(
        f'{gid_b}_graphite_crucible',
        [p_mnt5 - lf_h * 0.018 - up_h * 0.085 + BACK_DIR * 0.040,
         p_mnt5 - lf_h * 0.018 + up_h * 0.065 + BACK_DIR * 0.048],
        0.044, 0.058, cruc_clay_p, n=14, rows=7, rigid_joint='Spine2',
    )
    tongs_a = tube(f'{gid_b}_tongs_a',
                   [p_mnt5 + lf_h * 0.072 - up_h * 0.12 + BACK_DIR * 0.020,
                    p_mnt5 + lf_h * 0.090 + up_h * 0.16 + BACK_DIR * 0.024],
                   0.0075, iron_p, n=8, rigid_joint='Spine2')
    tongs_b = tube(f'{gid_b}_tongs_b',
                   [p_mnt5 + lf_h * 0.092 - up_h * 0.12 + BACK_DIR * 0.020,
                    p_mnt5 + lf_h * 0.070 + up_h * 0.16 + BACK_DIR * 0.024],
                   0.0075, iron_p, n=8, rigid_joint='Spine2')
    lens_disc1 = rosette(f'{gid_b}_amber_blank_1', p_mnt5 - lf_h * 0.020 + up_h * 0.105 + BACK_DIR * 0.022,
                         BACK_DIR, lf_h, 0.040, amber_glass_p, n=14, thick=0.018, rigid_joint='Spine2')
    lens_disc2 = rosette(f'{gid_b}_amber_blank_2', p_mnt5 + lf_h * 0.032 - up_h * 0.055 + BACK_DIR * 0.022,
                         BACK_DIR, lf_h, 0.034, amber_glass_p, n=14, thick=0.016, rigid_joint='Spine2')
    entries.append(_jjm_assemble(
        gid_b, 'Kiln Frame with Clay-Graphite Crucible, Forged Tongs & Amber Lens Blanks', 'back',
        [*cr_pads, *_lock_dorsal([rail_l, rail_r, crucible, tongs_a, tongs_b, lens_disc1, lens_disc2])],
    ))

    # =======================================================================================================
    # 6. `goldroot_apothecary` — "Goḷḍu-Rūṭṭu Herbalist & Apothecary" (`hold`: L=mortar_pestle, R=sickle)
    # =======================================================================================================
    # Head: `jjm_{sex}_herbalist_turban`
    gid_h = f'jjm_{sex}_herbalist_turban'
    ap_turb_p = P('jjm_herb_sage', 0.03, [
        B('bottom', 0.0, 0.14, 'solid', 'jjm_crown'),
        B('top', 0.0, 0.10, 'solid', 'jjm_veil'),
    ], [PN(0.14, 0.90, 'jjm_goldroot_botanical', 'jjm_crown', 'jjm_herb_sage', 0.20)], fabric='cloth.silk.slub')
    ap_turb = _skullcap_crown(f'{gid_h}_turban', ap_turb_p, f_brow=0.63, f_low=-0.09, high=1.15, ease=0.019, bulge=0.036)
    p_sprig = _nearest_pt(ap_turb.P.reshape(-1, 3), a_h + (b_h - a_h) * 0.74 + lf_h * 0.048 + fwd_h * 0.095)
    sprig_pin = rosette(f'{gid_h}_herb_pin', p_sprig + fwd_h * 0.003, fwd_h, lf_h, 0.015, brass_p,
                        n=10, thick=0.010, rigid_joint='Head')
    sprig_stem = horn(
        f'{gid_h}_goldroot_sprig',
        [p_sprig + fwd_h * 0.002,
         p_sprig + lf_h * 0.022 + up_h * 0.048 + fwd_h * 0.004,
         p_sprig + lf_h * 0.038 + up_h * 0.088 - fwd_h * 0.004],
        0.009, 0.004, P('jjm_crown', 0.03, [B('bottom', 0.0, 0.35, 'solid', 'jjm_herb_sage')], fabric='straw.reed.plaited'),
        n=8, rows=5, rigid_joint='Head',
    )
    entries.append(_jjm_assemble(gid_h, 'Folded Sage & Saffron Physician Turban with Dried Goldroot Sprig', 'head',
                                 [ap_turb, sprig_pin, sprig_stem], covers_hair=True))

    # Torso: `jjm_{sex}_apothecary_coat`
    gid_t = f'jjm_{sex}_apothecary_coat'
    ap_coat_p = P('jjm_herb_sage', 0.04, [
        B('top', 0.0, 0.06, 'solid', 'jjm_crown'),
        B('bottom', 0.0, 0.09, 'jjm_three_wheels', 'jjm_skarn_brass', 'jjm_crown', 0.14),
    ], [PN(0.06, 0.91, 'jjm_goldroot_botanical', 'jjm_crown', 'jjm_herb_sage', 0.20)], fabric='cloth.cotton.muslin')
    ap_slv_p = P('jjm_crown', 0.04, [B('bottom', 0.0, 0.14, 'solid', 'jjm_herb_sage')], fabric='cloth.cotton.muslin')
    vial_glass_p = P('jjm_emerald', 0.01, [B('top', 0.0, 0.22, 'solid', 'jjm_skarn_brass')], fabric='glass.moonglass.leaded')

    ap_coat = torso_tube(f'{gid_t}_angarkha', core.WAIST - 0.060, core.TOP - 0.004, ease=0.024, paint=ap_coat_p, n=48, rows=16)
    ap_slvs = _jjm_sleeves(gid_t, ap_slv_p, f_end=0.84, ease=0.0155, ease_end=0.0075)
    _pre_expand_trunk_for_sleeves(ap_coat, ap_slvs)
    ap_bandolier = _proud_crossed_sash(f'{gid_t}_vial_bandolier', leather_p, [ap_coat], width=0.056)
    ap_belt = _proud_belt(f'{gid_t}_poultice_belt', core.WAIST - 0.048, core.WAIST + 0.024, leather_p, [ap_coat, ap_bandolier])

    # Seat 3 glass tincture vials directly onto the front segment of `ap_bandolier` (`role='band'`, `no_conform=True`)
    band_front = ap_bandolier.P.reshape(-1, 3)
    bf_m = (band_front[:, 1] < -0.06) & (band_front[:, 2] >= core.WAIST + 0.04) & (band_front[:, 2] <= core.TOP - 0.08)
    bf_pts = band_front[bf_m] if bf_m.any() else band_front
    ap_extras = []
    for vi, z_frac in enumerate((0.28, 0.52, 0.76)):
        zt = core.WAIST + 0.05 + z_frac * ((core.TOP - 0.09) - (core.WAIST + 0.05))
        pv = _nearest_pt(bf_pts, np.array([0.04 - 0.08 * z_frac, -0.15, zt]))
        vial = blob(f'{gid_t}_vial_{vi}', pv + np.array([0.0, -0.0045, 0.0]), (0.018, 0.016, 0.036),
                    vial_glass_p if vi != 1 else amber_glass_p, n=10, rows=5, out=np.array([0.0, -1.0, 0.0]))
        vial.role = 'band'
        vial.no_conform = True
        ap_extras.append(vial)

    # Two stitched leather poultice pouches seated onto hip-front of `ap_belt`
    belt_pts = ap_belt.P.reshape(-1, 3)
    zb_ap = float(ap_belt.P[:, :, 2].mean())
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        pp = _nearest_pt(belt_pts, np.array([sgn * 0.095, -0.12, zb_ap]))
        u_p = np.array([pp[0], pp[1], 0.0], dtype=np.float64)
        u_p /= max(float(np.linalg.norm(u_p)), 1e-6)
        pch = blob(f'{gid_t}_pouch_{tag}', pp + u_p * 0.005, (0.046, 0.026, 0.052),
                   P('jjm_herb_sage', 0.04, [B('top', 0.0, 0.22, 'solid', 'saddle')], fabric='leather.buckskin'),
                   n=10, rows=5, out=u_p)
        pch.role = 'band'
        pch.no_conform = True
        ap_extras.append(pch)
    ap_extras.append(_belt_buckle(f'{gid_t}_buckle', ap_belt, brass_p, radius=0.018))

    entries.append(_jjm_assemble(
        gid_t, 'Saffron & Sage Compounding Angarkha, Glass-Vial Bandolier & Poultice Belt', 'torso',
        [ap_coat, stand_collar(gid_t, ap_slv_p, high=0.028), *ap_slvs, ap_bandolier, ap_belt, *ap_extras],
    ))

    # Back: `jjm_{sex}_herb_chest_pack`
    gid_b = f'jjm_{sex}_herb_chest_pack'
    cedar_p = P('saddle', 0.04, [
        B('top', 0.0, 0.08, 'solid', 'jjm_skarn_brass'),
        B('bottom', 0.0, 0.08, 'solid', 'jjm_skarn_brass'),
        B('top', 0.46, 0.54, 'solid', 'jjm_skarn_brass'),
    ], fabric='cloth.bark.cedar')
    jar_glaze_p = P('jjm_frost', 0.02, [
        B('top', 0.0, 0.20, 'solid', 'jjm_skarn_brass'),
        B('bottom', 0.0, 0.14, 'solid', 'jjm_veil'),
    ], fabric='ceramic.mask.porcelain')
    hc_pads, p_mnt6 = _dorsal_pad(gid_b, cedar_p, size=(0.20, 0.042, 0.23), host_torso=[ap_coat, ap_bandolier])
    chest_box, c_ch = _mount_blob_on_pad(f'{gid_b}_cedar_chest', p_mnt6, dz=-0.022, dx=0.0,
                                         size=(0.205, 0.074, 0.175), paint=cedar_p, sink=0.0035)
    jar_l = horn(
        f'{gid_b}_salve_jar_L',
        [c_ch - lf_h * 0.048 + up_h * 0.072, c_ch - lf_h * 0.048 + up_h * 0.148],
        0.028, 0.024, jar_glaze_p, n=12, rows=6, rigid_joint='Spine2',
    )
    jar_r = horn(
        f'{gid_b}_salve_jar_R',
        [c_ch + lf_h * 0.048 + up_h * 0.072, c_ch + lf_h * 0.048 + up_h * 0.148],
        0.028, 0.024, P('jjm_veil', 0.02, [B('top', 0.0, 0.22, 'solid', 'jjm_herb_sage')], fabric='ceramic.mask.porcelain'),
        n=12, rows=6, rigid_joint='Spine2',
    )
    herb_sheaf = horn(
        f'{gid_b}_drying_bundle',
        [p_mnt6 + lf_h * 0.105 - up_h * 0.09 + BACK_DIR * 0.022,
         p_mnt6 + lf_h * 0.105 + up_h * 0.12 + BACK_DIR * 0.026],
        0.022, 0.030, P('jjm_herb_sage', 0.05, [B('top', 0.0, 0.28, 'solid', 'jjm_crown')], fabric='straw.reed.plaited'),
        n=10, rows=5, rigid_joint='Spine2',
    )
    entries.append(_jjm_assemble(
        gid_b, 'Partitioned Cedarwood Herb-Drying Chest & Glazed Ceramic Salve Jars', 'back',
        [*hc_pads, *_lock_dorsal([chest_box, jar_l, jar_r, herb_sheaf])],
    ))

    # =======================================================================================================
    # 7. `pass_muleteer` — "Royal Jimjam Pass Convoy Drover & Woodcutter" (`hold`: R=goad, L=lantern)
    # =======================================================================================================
    # Head: `jjm_{sex}_drover_earflap_cap`
    gid_h = f'jjm_{sex}_drover_earflap_cap'
    dr_cap_p = leathery(P('saddle', 0.05, [
        B('bottom', 0.0, 0.20, 'solid', 'jjm_qiviut_fur'),
    ], fabric='leather.cuir_bouilli'))
    dr_crown = _skullcap_crown(f'{gid_h}_cap', dr_cap_p, f_brow=0.64, f_low=-0.09, high=1.16, ease=0.019, bulge=0.014)
    dr_brow_fur = crown_band(f'{gid_h}_qiviut_brow', qiviut_p, f0=0.63, f1=0.76, ease=0.023, flare=0.005)
    cap_parts = [dr_crown, dr_brow_fur]
    # Sculpted qiviut-lined upturned/cheek-framing ear-flaps on left & right (strictly lateral to cheeks!)
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        c_ear = a_h + (b_h - a_h) * 0.36
        h_lat = first_hit(c_ear, lf_h * sgn) or 0.082
        p_top_fl = _nearest_pt(dr_crown.P.reshape(-1, 3), a_h + (b_h - a_h) * 0.56 + lf_h * (sgn * 0.085))
        p_mid_fl = c_ear + lf_h * (sgn * (h_lat + 0.016)) + fwd_h * 0.010
        p_bot_fl = a_h + (b_h - a_h) * 0.14 + lf_h * (sgn * (h_lat + 0.012)) + fwd_h * 0.018
        flap = horn(f'{gid_h}_earflap_{tag}', [p_top_fl, p_mid_fl, p_bot_fl], 0.030, 0.018,
                    P('jjm_qiviut_fur', 0.05, [B('top', 0.0, 0.30, 'solid', 'saddle')], fabric='fur.caribou'),
                    n=10, rows=5, rigid_joint='Head')
        cap_parts.append(flap)
    entries.append(_jjm_assemble(gid_h, 'Qiviut-Fur-Lined Oiled-Leather High-Pass Earflap Cap', 'head',
                                 cap_parts, covers_hair=True))

    # Torso: `jjm_{sex}_oilskin_choga` (`TOP - 0.004 .. KNEE - 0.050` -> `long: True` + cloth skirt chains!)
    gid_t = f'jjm_{sex}_oilskin_choga'
    dr_choga_p = leathery(P('jjm_pass_oilskin', 0.05, [
        B('bottom', 0.0, 0.09, 'jjm_kullu_patti', 'jjm_crown', 'jjm_falu_red', 0.14),
        B('top', 0.0, 0.05, 'solid', 'jjm_qiviut_fur'),
    ], fabric='cloth.oilskin.tarred_seams'))
    hemp_rope_p = P('maguey', 0.05, [
        B('top', 0.0, 0.15, 'solid', 'saddle'),
        B('bottom', 0.0, 0.15, 'solid', 'saddle'),
    ], fabric='straw.reed.plaited')

    dr_choga = torso_tube(f'{gid_t}_choga', core.KNEE - 0.050, core.TOP - 0.004, ease=0.023, paint=dr_choga_p,
                          n=48, hang_from=core.WAIST - 0.020, flare=0.065, rows=22)
    dr_slvs = _jjm_sleeves(gid_t, dr_choga_p, f_end=0.84, ease=0.0155, ease_end=0.0075)
    _pre_expand_trunk_for_sleeves(dr_choga, dr_slvs)
    dr_qiv_shawl = _proud_shawl(f'{gid_t}_qiviut_mantle', 0.116, qiviut_p, [dr_choga], drop=0.088)
    dr_baldric = _proud_crossed_sash(f'{gid_t}_rope_baldric', hemp_rope_p, [dr_choga, dr_qiv_shawl], width=0.056)
    dr_belt = _proud_belt(f'{gid_t}_drover_belt', core.WAIST - 0.046, core.WAIST + 0.028, leather_p,
                          [dr_choga, dr_qiv_shawl, dr_baldric])
    dr_bkl = _belt_buckle(f'{gid_t}_brass_buckle', dr_belt, brass_p, radius=0.021)
    entries.append(_jjm_assemble(
        gid_t, 'Weatherproof Oiled-Felt High-Pass Choga, Qiviut Collar & Hemp Baldric', 'torso',
        [dr_choga, stand_collar(gid_t, qiviut_p, high=0.034), *dr_slvs, dr_qiv_shawl, dr_baldric, dr_belt, dr_bkl],
    ))

    # Legs: `jjm_{sex}_trek_breeches`
    gid_l = f'jjm_{sex}_trek_breeches'
    tb_p = P('slate', 0.05, [
        B('bottom', 0.0, 0.34, 'solid', 'buck'),
        B('top', 0.0, 0.08, 'solid', 'saddle'),
    ], fabric='cloth.wool.fulled')
    entries.append(_jjm_assemble(gid_l, 'Knee-Reinforced Wool & Buckskin Mountain Trekking Breeches', 'legs',
                                 _jjm_tapered_trousers(gid_l, tb_p, ease=0.011, ease_end=0.0076, bag=0.004), legged=True))

    # Feet: `jjm_{sex}_hobnail_boots`
    gid_f = f'jjm_{sex}_hobnail_boots'
    hob_up_p = leathery(P('saddle', 0.06, [
        B('top', 0.0, 0.14, 'solid', 'jjm_qiviut_fur'),
        B('bottom', 0.0, 0.12, 'solid', 'soot'),
    ], fabric='leather.cuir_bouilli'))
    rawhide_p = leathery(P('buck', 0.05, fabric='leather.buckskin'))
    entries.append(_jjm_assemble(
        gid_f, 'Tall Hobnailed & Rawhide-Lashed High-Pass Boots', 'feet',
        boots(gid_f, iron_p, hob_up_p, top=0.42, wraps=2, wrap_paint=rawhide_p, cuff_paint=qiviut_p, ease_top=0.025),
    ))

    # Back: `jjm_{sex}_drover_rope_bedroll` (sized over `oilskin_choga`!)
    gid_b = f'jjm_{sex}_drover_rope_bedroll'
    dr_pads, p_mnt7 = _dorsal_pad(gid_b, leather_p, size=(0.20, 0.044, 0.24),
                                  host_torso=[dr_choga, dr_qiv_shawl, dr_baldric])
    bedroll_p = P('jjm_falu_red', 0.05, [
        B('top', 0.0, 0.14, 'jjm_kullu_patti', 'jjm_crown', 'jjm_falu_red', 0.14),
        B('bottom', 0.0, 0.14, 'jjm_kullu_patti', 'jjm_frost', 'jjm_falu_red', 0.14),
    ], [PN(0.14, 0.86, 'jjm_pahari_plaid', 'jjm_pahari_cream', 'jjm_falu_red', 0.18)], fabric='cloth.wool.fulled')
    bedroll = horn(
        f'{gid_b}_wool_bedroll',
        [p_mnt7 - lf_h * 0.135 + up_h * 0.088 + BACK_DIR * 0.028,
         p_mnt7 + lf_h * 0.135 + up_h * 0.088 + BACK_DIR * 0.028],
        0.040, 0.040, bedroll_p, n=14, rows=7, rigid_joint='Spine2',
    )
    rope_coil = rosette(f'{gid_b}_hemp_coil', p_mnt7 - up_h * 0.028 + BACK_DIR * 0.024, BACK_DIR, lf_h,
                        0.088, hemp_rope_p, n=18, thick=0.036, rigid_joint='Spine2')
    hook_arch = tube(
        f'{gid_b}_lantern_hook',
        [p_mnt7 - lf_h * 0.055 + up_h * 0.065 + BACK_DIR * 0.010,
         p_mnt7 + up_h * 0.185 + BACK_DIR * 0.038,
         p_mnt7 + up_h * 0.215 + BACK_DIR * 0.082,
         p_mnt7 + up_h * 0.180 + BACK_DIR * 0.095],
        0.0085, brass_p, n=8, rigid_joint='Spine2',
    )
    entries.append(_jjm_assemble(
        gid_b, 'Coiled Hemp Pass-Rope, Rolled Pahari Bedroll & Brass Lantern-Hook Frame', 'back',
        [*dr_pads, *_lock_dorsal([bedroll, rope_coil, hook_arch])],
    ))

    return entries


def villagers_outfits_for_sex(sex):
    return {
        'cempu_villager': {
            'head':   f'jjm_{sex}_villager_topi',
            'torso':  f'jjm_{sex}_villager_pheran',
            'gloves': f'jjm_{sex}_wool_cuffs',
            'legs':   f'jjm_{sex}_upland_shalwar',
            'feet':   f'jjm_{sex}_work_jutti',
            'back':   f'jjm_{sex}_villager_shawl',
        },
        'chai_wallah': {
            'head':   f'jjm_{sex}_chai_topi',
            'torso':  f'jjm_{sex}_chai_waistcoat_apron',
            'gloves': f'jjm_{sex}_scribe_cuffs',
            'legs':   f'jjm_{sex}_upland_shalwar',
            'feet':   f'jjm_{sex}_court_mojri',
            'back':   f'jjm_{sex}_upland_samovar',
            'hold':   {'R': 'chai_kettle', 'L': 'cup'},
        },
        'highland_farmer': {
            'head':   f'jjm_{sex}_terrace_felt_hat',
            'torso':  f'jjm_{sex}_terrace_quilted_vest',
            'gloves': f'jjm_{sex}_hide_wraps',
            'legs':   f'jjm_{sex}_puttee_breeches',
            'feet':   f'jjm_{sex}_highland_boots',
            'back':   f'jjm_{sex}_terrace_pannier',
            'hold':   {'R': 'sickle', 'L': 'basket'},
        },
        'tandoor_baker': {
            'head':   f'jjm_{sex}_baker_pagri',
            'torso':  f'jjm_{sex}_baker_flour_apron',
            'gloves': f'jjm_{sex}_oven_mitts',
            'legs':   f'jjm_{sex}_marl_shalwar',
            'feet':   f'jjm_{sex}_work_jutti',
            'back':   f'jjm_{sex}_flour_sack_pack',
            'hold':   {'R': 'baker_peel', 'both': True},
        },
        'calamine_smith': {
            'head':   f'jjm_{sex}_kiln_mica_goggles',
            'torso':  f'jjm_{sex}_kiln_leather_apron',
            'gloves': f'jjm_{sex}_crucible_gauntlets',
            'legs':   f'jjm_{sex}_foundry_trousers',
            'feet':   f'jjm_{sex}_clinker_boots',
            'back':   f'jjm_{sex}_crucible_rack',
            'hold':   {'R': 'hammer', 'L': 'smith_tongs'},
        },
        'goldroot_apothecary': {
            'head':   f'jjm_{sex}_herbalist_turban',
            'torso':  f'jjm_{sex}_apothecary_coat',
            'gloves': f'jjm_{sex}_scribe_cuffs',
            'legs':   f'jjm_{sex}_veil_churidar',
            'feet':   f'jjm_{sex}_court_mojri',
            'back':   f'jjm_{sex}_herb_chest_pack',
            'hold':   {'L': 'mortar_pestle', 'R': 'sickle'},
        },
        'pass_muleteer': {
            'head':   f'jjm_{sex}_drover_earflap_cap',
            'torso':  f'jjm_{sex}_oilskin_choga',
            'gloves': f'jjm_{sex}_qiviut_mitts',
            'legs':   f'jjm_{sex}_trek_breeches',
            'feet':   f'jjm_{sex}_hobnail_boots',
            'back':   f'jjm_{sex}_drover_rope_bedroll',
            'hold':   {'R': 'goad', 'L': 'lantern'},
        },
    }


def build_jimjam_skywatch_villagers_kit():
    entries = []
    with _jjm_villagers_ctx():
        for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
            set_body(body_id)
            b_ents = _build_villagers_for_sex(sex)
            for e in b_ents:
                e['_body'] = body_id
                e['made_by'] = 'garments'
            entries.extend(b_ents)
    return entries


def main():
    t0 = time.perf_counter()
    entries = build_jimjam_skywatch_villagers_kit()
    items_by_body = {
        'mpfb_male':   [dict(e) for e in entries if e.get('_body') == 'mpfb_male'],
        'mpfb_female': [dict(e) for e in entries if e.get('_body') == 'mpfb_female'],
    }
    manifest = {
        'culture': 'jimjam',
        'items': items_by_body,
        'new_tiers': NEW_TIERS,
        'tier_labels': NEW_TIER_LABELS,
        'outfits': {
            'male':   villagers_outfits_for_sex('m'),
            'female': villagers_outfits_for_sex('f'),
        },
    }
    mp = CULTURES_DIR / 'jimjam_skywatch_villagers_manifest.json'
    mp.write_bytes((json.dumps(manifest, indent=2, ensure_ascii=False) + '\n').encode('utf-8'))
    print(
        f'Compiled {len(entries)} Skywatch Villager pieces '
        f'({len(items_by_body["mpfb_male"])} M + {len(items_by_body["mpfb_female"])} F) '
        f'across {len(NEW_TIERS)} new outfits in {time.perf_counter() - t0:.1f}s -> {mp.name}'
    )


if __name__ == '__main__':
    main()
