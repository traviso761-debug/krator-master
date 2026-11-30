"""The Hueru-Kuran ("Whale-Clans") of Crookshore Wardrobe Kit (`hueru_kuran` — 10-Tier M+F Parity).

Grounded in `LORE.md` (§6.25 `The Utari-Kuran Complex`), `kits/hueru-kuran/PLAN.md`, and
`utari_kuran_wardrobe_scope.md`. Builds all 10 M+F paired maritime, lapidary, *nuraghe*,
and *Santa Cristina* chime-well tiers (`60` `mpfb_male` `hkr_m_*` + `60` `mpfb_female` `hkr_f_*`
= `120` pieces) across Crookshore's four drowned basalt ejecta craters (`Kōpa-Hueru`,
`Kāskēdi-Kuran`, `Ukor-Tera`):

  Cultural Mix:
    - 65% Prehistoric Jōmon (*kaen-doki* flame-ceramics) & Kuril/Hokkaidō Ainu (*attus* elm-bark, *moreu* wave-spirals, *matampus*)
    - 25% Maritime Pacific-Northwest / Aleut (*kamleika* gutskin, pelagic whalebone & baleen, *Hueru-Pira* nautical crests)
    - 10% Nuragic Sardinian Cyclopean Basalt (*Prou-Torre*, *Santa Cristina* keyhole step-wells) & Sawn Emerald-Nephrite

  Eye & Crest Doctrine:
    - Wide-open inlaid emerald-nephrite & iridescent nacre-shell eyes watching the horizon for Ghost Tsunamis;
      breaching filter-whales, killer whales, pouch-billed pelicans, fur-seals, giant octopi, and sculptural
      Jōmon *kaen-doki* flame-rimmed crowns.

  Societal, Pelagic, Lapidary, *Nuraghe* & Ritual Tiers (`sum = 1.00` + `1` `0.00` PC tier):
    1. `kelp_brine_gatherer`     (`0.18`) — Marine-Terrace Kelp & Brine-Pan Worker
    2. `kamleika_kayaker`        (`0.15`) — *Baidarka* Seal-Hunter & Ghost-Tsunami Lookout (`msh_hueru_toggle_harpoon`)
    3. `pelagic_harpooner`       (`0.13`) — Catamaran Leviathan-Whale Harpooner (`msh_hueru_toggle_harpoon`)
    4. `nephrite_wire_sawyer`    (`0.11`) — Pendulum Wire-Saw Jade Lapidary
    5. `blubber_tryworks_wright` (`0.10`) — Whale-Rib *Cise* & Ambergris Try-Works Wright
    6. `ukor_pass_trader`        (`0.10`) — `Ukor-Tera` Pass & `Farport` Treaty Factor
    7. `prou_torre_marine`       (`0.11`) — *Nuraghe Prou-Torre* Baleen-Nephrite Guard (`msh_hueru_whalebone_club`, `msh_hueru_nephrite_shield`)
    8. `chime_well_oracle`       (`0.06`) — *Santa Cristina* Keyhole Drawdown & Tsunami Seer
    9. `whale_clan_matron`       (`0.06`) — *Kōpa-Hueru* Long-Lodge Matron & Fleet Elder (`msh_hueru_whalebone_club`)
   10. `pc_whalebone_corsair`    (`0.00`) — Crookshore Leviathan Harpoon-Captain (`type: "pc"`, `msh_hueru_toggle_harpoon`, `msh_hueru_nephrite_shield`)

Run standalone in manifest-only mode (does NOT touch shared `kit.json` or `peoples.json`):
    python -u tools/garments/cultures/hueru_kuran.py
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
from garments.paint import P, B, PN, C
from garments.types.torso import (
    torso_tube, stand_collar, collar_disc, cape, band, pauldron,
)
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots, sandal
from garments.types.headgear import (
    head_landmarks_exact, brim, crown_band, crest, horn, sculpted_faceplate,
)
from garments.types.accoutrements import (
    blob, tube, rosette,
)

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# 1. CANONICAL HUERU-KURAN PALETTE (`hkr_*` linear RGB) & REAL ON-DISK `core/materials/patterns/` TEXTURES
# ===========================================================================================================
HKR_COLORS = {
    'hkr_basalt':        (0.022, 0.024, 0.028),  # Columnar Crookshore caldera basalt charcoal (#232528)
    'hkr_baleen_black':  (0.012, 0.014, 0.018),  # Glossy pelagic filter-whale baleen (#191b1f)
    'hkr_whalebone':     (0.790, 0.755, 0.665),  # Salt-bleached pelagic Leviathan whalebone (#e4dfd2)
    'hkr_whalebone_aged':(0.575, 0.515, 0.405),  # Smoked cise-vault rib ivory (#c8beab)
    'hkr_nephrite':      (0.026, 0.255, 0.135),  # Sawn translucent Crookshore emerald-nephrite (#2a8a63)
    'hkr_nephrite_hi':   (0.068, 0.445, 0.245),  # High-translucency bright horizon-eye jade (#48b082)
    'hkr_nacre':         (0.885, 0.875, 0.835),  # Iridescent abalone & pelagic nacre shell (#f1efe8)
    'hkr_abalone_teal':  (0.032, 0.285, 0.310),  # Abalone & sea-teal drawdown reflection (#309096)
    'hkr_kamleika':      (0.560, 0.285, 0.058),  # Oiled translucent amber seal/whale gutskin (#c68c42)
    'hkr_sealskin':      (0.115, 0.078, 0.048),  # Cured dark fur-seal & sea-lion hide (#5e4938)
    'hkr_tar_seal':      (0.036, 0.030, 0.026),  # Try-works pitched waterproof whale-hide (#2d2824)
    'hkr_attus_indigo':  (0.015, 0.036, 0.095),  # Deep indigo-dyed elm-bark attus weave (#203556)
    'hkr_attus_bark':    (0.495, 0.355, 0.195),  # Natural golden-tan Utari elm-bark bast (#b99a74)
    'hkr_moreu_white':   (0.865, 0.855, 0.815),  # Bold bleached-shell white Ainu moreu applique (#eeeae2)
    'hkr_kaen_ochre':    (0.455, 0.145, 0.058),  # Cord-marked Jomon kaen-doki terracotta-ochre (#b46842)
    'hkr_cypress_red':   (0.355, 0.125, 0.052),  # Salt-cured flumed red-cypress driftwood (#a15e3e)
    'hkr_seagrass':      (0.435, 0.385, 0.185),  # Sun-dried marine-terrace kelp & sea-grass (#af9f70)
    'hkr_bronze':        (0.485, 0.315, 0.130),  # Nuragic Prou-Torre tin-bronze (#b79160)
    'hkr_silver':        (0.745, 0.755, 0.770),  # Hammered Utari trade-silver applique (#dcdfe2)
}

_PAT_DIR = REPO_ROOT / 'core' / 'materials' / 'patterns'
_HKR_TEX_PATHS = {
    'moreu_orca':      _PAT_DIR / 'hueru-kuran' / 'moreu-orca-border' / 'albedo.jpg',
    'kamleika_seam':   _PAT_DIR / 'hueru-kuran' / 'kamleika-baleen-seam' / 'albedo.jpg',
    'baleen_lamellar': _PAT_DIR / 'hueru-kuran' / 'baleen-nephrite-lamellar' / 'albedo.jpg',
    'nautical_totem':  _PAT_DIR / 'hueru' / 'nautical-totem' / 'albedo.jpg',
    'nautical_totem_b':_PAT_DIR / 'hueru' / 'nautical-totem.b' / 'albedo.jpg',
}
_HKR_TEX_CACHE = {}

HKR_CUSTOM_MOTIFS = {
    'hkr_kaen_flame',
    'hkr_moreu_wave',
    'hkr_gutskin_seam',
    'hkr_baleen_jade',
    'hkr_nautical_totem',
}


def _load_hkr_tex(key, W, H, fg, bg, blend=0.28):
    """Sample real `core/materials/patterns/hueru*` textures from disk in linear RGB."""
    if key not in _HKR_TEX_CACHE:
        arr = None
        p = _HKR_TEX_PATHS.get(key)
        if p is not None:
            rp = paint_mod._resolve_lfs(p)
            if rp.exists() and rp.stat().st_size > 500:
                try:
                    px = np.asarray(Image.open(rp).convert('RGB'), dtype=np.float32) / 255.0
                    arr = np.power(np.clip(px, 0.0, 1.0), 2.2)
                except Exception:
                    arr = None
        _HKR_TEX_CACHE[key] = arr
    src = _HKR_TEX_CACHE[key]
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


def _hkr_custom_motif(style, w, h, fg, bg, aspect=1.0):
    base = style.split(':')[0]
    H, W = max(int(h), 1), max(int(w), 1)
    img = np.empty((H, W, 3), dtype=np.float64)
    img[:] = bg
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / W
    v = (yy + 0.5) / H
    fg_a = np.asarray(fg, dtype=np.float64)
    bg_a = np.asarray(bg, dtype=np.float64)

    if base == 'hkr_moreu_wave':
        # Ainu *moreu* thorn-spirals & breaching killer-whale wave border blended with real `moreu-orca-border`
        nx = max(3.0, round(6.0 * max(aspect, 0.5)))
        gu = (u * nx) % 1.0
        cu = (gu - 0.5) * 2.0
        cv = (v - 0.5) * 2.0
        wave = np.abs(cv - 0.34 * np.sin(gu * 2.0 * math.pi)) < 0.15
        thorn = (np.abs(cu) < 0.18) & (np.abs(cv) < 0.44)
        spiral = (np.hypot(cu, cv) > 0.26) & (np.hypot(cu, cv) < 0.48)
        guard = (v < 0.11) | (v > 0.89)
        img[wave | spiral] = fg_a
        img[thorn] = C['hkr_abalone_teal']
        img[guard] = fg_a
        tex = _load_hkr_tex('moreu_orca', W, H, fg_a, bg_a, blend=0.25)
        img = 0.42 * img + 0.58 * tex

    elif base == 'hkr_gutskin_seam':
        # Translucent amber oiled gutskin *kamleika* horizontal strips stitched with black baleen & white sinew
        ny = max(4.0, round(8.0 / max(aspect, 0.5)))
        rf = (v * ny) % 1.0
        sheen = 0.90 + 0.10 * np.sin(u * 2.0 * math.pi * 9.0 + 0.8 * np.cos(v * 14.0))
        img[:] = bg_a[None, None, :] * sheen[:, :, None]
        seam = rf < 0.11
        tick = (rf >= 0.11) & (rf < 0.20) & (((u * 36.0) % 1.0) < 0.32)
        img[seam] = C['hkr_baleen_black']
        img[tick] = fg_a
        tex = _load_hkr_tex('kamleika_seam', W, H, fg_a, bg_a, blend=0.26)
        img = 0.40 * img + 0.60 * tex

    elif base == 'hkr_baleen_jade':
        # Overlapping glossy black baleen & sawn emerald-nephrite lamellar plates (`baleen-nephrite-lamellar`)
        ny = max(5.0, round(10.0 / max(aspect, 0.5)))
        nx = max(6.0, round(14.0 * max(aspect, 0.5)))
        ri = np.floor(v * ny).astype(int)
        ci = np.floor(u * nx + 0.5 * (ri % 2)).astype(int)
        rf = (v * ny) % 1.0
        cf = (u * nx + 0.5 * (ri % 2)) % 1.0
        is_jade = ((ri + ci) % 3) == 0
        plate = np.where(is_jade[..., None], np.asarray(C['hkr_nephrite']), bg_a)
        rim = (cf < 0.10) | (rf < 0.13)
        cord = (rf > 0.14) & (rf < 0.28) & (np.abs(cf - 0.5) < 0.14)
        img[:] = plate * (0.84 + 0.22 * (1.0 - rf))[:, :, None]
        img[rim] = C['hkr_baleen_black']
        img[cord] = C['hkr_whalebone']
        tex = _load_hkr_tex('baleen_lamellar', W, H, fg_a, bg_a, blend=0.24)
        img = 0.42 * img + 0.58 * tex

    elif base == 'hkr_kaen_flame':
        # Jomon *kaen-doki* cord-marked flame-spirals & notched cockscomb ridges
        nx = max(3.0, round(5.0 * max(aspect, 0.5)))
        gu = (u * nx) % 1.0
        cu = (gu - 0.5) * 2.0
        cv = (v - 0.5) * 2.0
        cord_tex = 0.88 + 0.12 * np.sin((u * 26.0 + v * 18.0) * math.pi)
        img[:] = bg_a[None, None, :] * cord_tex[:, :, None]
        ridge = np.abs(cv - 0.38 * np.cos(cu * math.pi)) < 0.14
        spiral = (np.hypot(cu, cv + 0.08) > 0.20) & (np.hypot(cu, cv + 0.08) < 0.38)
        eye_gem = np.hypot(cu, cv + 0.08) < 0.13
        img[ridge | spiral] = fg_a
        img[eye_gem] = C['hkr_nephrite_hi']

    elif base == 'hkr_nautical_totem':
        # Maritime *Hueru-Pira* whale, pelican & octopus crest weave with wide-open nephrite horizon eyes
        tex_a = _load_hkr_tex('nautical_totem', W, H, fg_a, bg_a, blend=0.22)
        tex_b = _load_hkr_tex('nautical_totem_b', W, H, fg_a, bg_a, blend=0.22)
        mix = np.where((v < 0.5)[..., None], tex_a, tex_b)
        nx = max(2.0, round(3.0 * max(aspect, 0.5)))
        cu = (((u * nx) % 1.0) - 0.5) * 2.0
        cv = ((v * 2.0) % 1.0 - 0.5) * 2.0
        ovoid = ((cu / 0.46) ** 2 + (cv / 0.30) ** 2) < 1.0
        sclera = ((cu / 0.32) ** 2 + (cv / 0.19) ** 2) < 1.0
        iris = np.hypot(cu, cv) < 0.13
        img[:] = mix
        img[ovoid] = 0.45 * img[ovoid] + 0.55 * np.asarray(C['hkr_baleen_black'])
        img[sclera] = 0.35 * img[sclera] + 0.65 * np.asarray(C['hkr_nacre'])
        img[iris] = C['hkr_nephrite_hi']

    return np.clip(img, 0.0, 1.0)


@contextmanager
def hueru_motif_scope():
    orig_motif = paint_mod.motif
    added = []
    for k, val in HKR_COLORS.items():
        if k not in C:
            C[k] = val
            added.append(k)

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(':')[0] if isinstance(style, str) else ''
        if base in HKR_CUSTOM_MOTIFS:
            return _hkr_custom_motif(style, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        for k in added:
            C.pop(k, None)


def _hkr_assemble(gid, label, slot, parts, covers_hair=False, covers_face=False, open_torso=False, legged=False):
    entry = assemble_garment(
        gid, label, slot, 'hueru_kuran', parts,
        covers_hair=covers_hair, covers_face=covers_face,
        open_torso=open_torso, legged=legged,
    )
    entry['made_by'] = 'garments'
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
# 2. LAYER-AUDIT-CLEAN GEOMETRY PRIMITIVES (RUNBOOK RULES 1.1–3.0)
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
    """Dense subdivided vertex + edge + face-interior sample cloud across host `Part` grids."""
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
    CO = core.CO
    TRIS = core.BT
    v_mask = (CO[:, 2] >= core.WAIST - 0.10) & (CO[:, 2] <= core.TOP + 0.05) & (np.abs(CO[:, 0]) <= 0.25)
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
    """Pre-apply `assemble_garment`'s armscye sleeve expansion BEFORE conforming shawls/sashes/belts."""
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


def _hkr_sleeves(gid, paint, end='wrist', ease=0.016, ease_end=0.0075, rows=14, n=28, rmax=0.135):
    """28-col tapered sleeves (`ease=0.016 -> ease_end=0.0075`) terminating cleanly inside cuffs/vambraces."""
    out = []
    for s in (L, R):
        a_j, e_j, h_j = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
        if end == 'elbow':
            path = [a_j, a_j + (e_j - a_j) * 0.92]
            ee = 0.011
        else:
            path = [a_j, e_j, e_j + (h_j - e_j) * 0.84]
            ee = ease_end
        out.append(limb_tube(
            f'{gid}_slv_{s[0]}', None, None, ease, paint, n=n, rows=rows,
            ease_end=ee, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=rmax, role='sleeve', side=s[0],
        ))
    return out


def _push_arm_out(part, side, dr=0.011):
    a_j, e_j = J(side + 'Arm'), J(side + 'ForeArm')
    ax = e_j - a_j
    ax_u = ax / max(float(np.linalg.norm(ax)), 1e-6)
    x_lim = abs(float(a_j[0])) - 0.014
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


def _open_brow_cap(name, paint, f_brow=0.62, f_nape=-0.09, f_top=1.15, ease=0.019, peak=0.0, rows=15, n=40):
    """360-degree closed occipital-covering cap/helm bowl (`f_nape = -0.09`, `0 px` `REAR_SCALP_BALD`,
    front brow `>= max(f_eyes + 0.098, 0.62)` so `Gate 2E` eyeline is completely clear on M+F)."""
    a, b, up, bk, left, _fn, f_eyes, _fb, _fc, _xe = head_landmarks_exact()
    H = float(np.linalg.norm(b - a))
    f_brow_eff = max(float(f_brow), float(f_eyes) + 0.098, 0.62)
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


def _horizon_eyes(gid, host_part, z_frac=0.73, span_x=0.042, eye_r=0.015):
    """Wide-open inlaid emerald-nephrite & nacre-shell horizon-watching eyes seated flush on `host_part`."""
    a, b, up, bk, left = head_frame()
    p_sclera = P('hkr_nacre', 0.02, fabric='shell.nacre')
    p_iris = P('hkr_nephrite_hi', 0.02, fabric='beads.glass')
    p_rim = P('hkr_baleen_black', 0.04)
    out = []
    for sd, tag in ((-1.0, 'R'), (1.0, 'L')):
        tgt = a + (b - a) * float(z_frac) - bk * 0.125 + left * (sd * float(span_x))
        p_anc, _ = _snap_to_part(host_part, tgt, push=0.0015)
        n_fwd = -bk * 0.88 + left * (sd * 0.36) + up * 0.08
        n_fwd /= max(float(np.linalg.norm(n_fwd)), 1e-6)
        rim = rosette(f'{gid}_eyerim_{tag}', p_anc, n_fwd, left, eye_r * 1.18, p_rim, n=12, thick=0.004, rigid_joint='Head')
        scl = rosette(f'{gid}_eyescl_{tag}', p_anc + n_fwd * 0.0022, n_fwd, left, eye_r * 0.88, p_sclera, n=12, thick=0.004, rigid_joint='Head')
        iri = rosette(f'{gid}_eyeiris_{tag}', p_anc + n_fwd * 0.0042, n_fwd, left, eye_r * 0.52, p_iris, n=10, thick=0.004, rigid_joint='Head')
        out.extend([rim, scl, iri])
    return out


def _proud_shawl(name, width, paint, host_parts, drop=0.095, clearance=0.0102):
    """52-col proud pectoral collar / gorget (`role='band'`, clamped medial to `|J('LeftArm')[0]| - 0.006`,
    `+10.2 mm` proud, `.no_conform=True`, `0` clavicle-dive in `Idle`, `0` `Hips` bleed)."""
    sh = collar_disc(name, min(float(width), 0.125), paint, drop=min(float(drop), 0.105),
                     rows=9, n=52, scallop=0.018, ease=0.024)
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


def _proud_chest_bib(name, z_bot, z_top, width, paint, host_parts, clearance=0.0096):
    """25-col sculpted lapidary apron bib seated `+9.6 mm` proud of `[trunk]` above waist belt."""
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


def _proud_crossed_sash(name, paint, host_parts, width=0.062, clearance=0.0102):
    """64-col proud diagonal baleen/harpooner baldric (`+10.2 mm` proud, `role='band'`, medial to acromion)."""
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


def _proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0094):
    """52-col proud waist belt/sash (`+9.4 mm` proud, `role='band'`, `.no_conform=True`)."""
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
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


def _conform_front_ornament(part, host_parts, clearance=0.0098):
    """Seat chest medallion/pectoral `+9.8 mm` proud of host trunk/collar (`<= 14 mm` contact)."""
    surf = _dense_surface_pts(host_parts)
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


def _nephrite_pectoral(gid, host_parts, z_center, radius=0.044, whale_fluke=False):
    """Sawn emerald-nephrite & nacre pectoral medallion (`+10 mm` proud over chest/collar)."""
    r_use = min(float(radius), 0.050)
    tgt = chest_front(z_center, 0.024)
    p_anc, nrm = _snap_to_part(host_parts, tgt, push=0.004)
    side = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    p_jade = P('hkr_nephrite', 0.03, fabric='beads.glass')
    p_nacre = P('hkr_nacre', 0.02, fabric='shell.nacre')
    disc = rosette(f'{gid}_jade_disc', p_anc, nrm, side, r_use, p_jade, n=16, thick=0.006)
    _conform_front_ornament(disc, host_parts, clearance=0.0098)
    p_ctr = disc.P.reshape(-1, 3).mean(axis=0)
    eye = rosette(f'{gid}_jade_eye', p_ctr + nrm * 0.0032, nrm, side, r_use * 0.52, p_nacre, n=12, thick=0.005)
    eye.no_conform = True
    pupil = rosette(f'{gid}_jade_pupil', p_ctr + nrm * 0.0050, nrm, side, r_use * 0.28, P('hkr_nephrite_hi', 0.02), n=10, thick=0.004)
    pupil.no_conform = True
    out = [disc, eye, pupil]
    if whale_fluke:
        for sd, tag in ((-1.0, 'R'), (1.0, 'L')):
            x0 = max(0.042, r_use * 0.85)
            f0 = p_ctr + np.array([sd * x0, 0.0, -r_use * 0.18]) - nrm * 0.001
            f1 = p_ctr + np.array([sd * (x0 + 0.016), 0.0, r_use * 0.10]) + nrm * 0.001
            f2 = p_ctr + np.array([sd * (x0 + 0.026), 0.0, r_use * 0.34]) + nrm * 0.002
            fl = horn(f'{gid}_fluke_{tag}', [f0, f1, f2], 0.009, 0.003, P('hkr_whalebone', 0.04), n=8, rows=5)
            fl.no_conform = True
            out.append(fl)
    return out


def _hkr_kilt(gid, paint_main, z_bot, flare=0.074):
    """Cloth-simulated Ainu/maritime wading-kilt reaching `WAIST + 0.022` (`legged=False`)."""
    WAIST, CROTCH = core.WAIST, core.CROTCH
    z_top = WAIST + 0.022
    kilt = torso_tube(
        f'{gid}_wrap', z_bot, z_top, ease=0.022, paint=paint_main,
        n=44, rows=18, hang_from=WAIST - 0.035, flare=max(float(flare), 0.065),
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


def _hkr_trousers(gid, paint, ease=0.010, ease_end=0.0075, bag=0.004, cuff=None):
    """Tailored Utari-Kuran trousers tucked to `WAIST + 0.020` and tapered at ankle (`ease_end=0.0075`)."""
    cuff_use = (core.ANKLE + 0.024) if cuff is None else cuff
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cuff_use, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _hkr_vambraces(gid, paint_main, f0=0.38, f1=0.95, ease=0.014, boss_paint=None, over_sleeve=True):
    """28-col matched-skinning forearm cuffs/bracers (`+7.2 mm` proud over 7.5 mm tapered wrist sleeves, `<17.5 mm` off skin)."""
    pts = []
    extra_r = 0.0068 if over_sleeve else 0.0
    for s in (L, R):
        cuff = sleeve(f'{gid}_cuff_{s[0]}', s, paint_main, f0=f0, f1=f1, ease=ease, flare=0.003, rows=8, n=28)
        cuff.role = 'cuff'
        cuff.side = s[0]
        if extra_r > 0.0:
            R_c = cuff.P.shape[0]
            for r_i in range(R_c):
                ctr = cuff.P[r_i].mean(axis=0)
                d = cuff.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                if r_i == R_c - 1:
                    cuff.P[r_i] = ctr + d * ((nrm + 0.0035) / np.maximum(nrm, 1e-6))
                else:
                    cuff.P[r_i] = ctr + d * ((nrm + extra_r) / np.maximum(nrm, 1e-6))
        pts.append(cuff)
        if boss_paint is not None:
            e_j, h_j = J(s + 'ForeArm'), J(s + 'Hand')
            mid = e_j + (h_j - e_j) * 0.68 + np.array([0.0, 0.0, 0.032])
            p_b, n_b = _snap_to_part(cuff, mid, push=0.0012)
            b_pt = blob(f'{gid}_stud_{s[0]}', p_b, (0.024, 0.012, 0.028), boss_paint, n=10, rows=5, out=n_b, rigid_joint=s + 'ForeArm')
            b_pt.is_arm = True
            b_pt.no_conform = True
            pts.append(b_pt)
    return pts


def _hkr_sealed_gloves(gid, cuff_paint, hand_paint, f0=0.46, ease=0.016, knuckle_paint=None, ring_paint=None):
    """28-col matched-skinning kayak mitts / captain gauntlets (`+7.5 mm` proud over tapered sleeves, sealed distal rim)."""
    raw = list(full_gloves(gid, cuff_paint, hand_paint, f0=f0, ease=ease, knuckle_paint=knuckle_paint, ring_paint=ring_paint))
    pts = []
    for pt in raw:
        nm = getattr(pt, 'name', '')
        if '_cuff_' in nm:
            side = L if nm.endswith('_L') else R
            c28 = sleeve(nm, side, cuff_paint or hand_paint, f0=f0, f1=1.00, ease=ease, flare=0.004, rows=9, n=28)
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


# ===========================================================================================================
# 3. TWO-SURFACE SADDLE `_dorsal_pad` (`+12 mm` INNER / `+52 mm` OUTER) & MONOTONIC DORSAL CAPE (`Gate 5B`/`5D`)
# ===========================================================================================================
def _mark_rigid_dorsal(parts):
    """Ensure every `Part` in a rigid dorsal `back` assembly bypasses `Rule D_back` (`role='drape'`, `.no_conform=True`)."""
    out = []
    for pt in parts:
        if isinstance(pt, (list, tuple)):
            out.extend(_mark_rigid_dorsal(pt))
        elif pt is not None:
            pt.rigid_joint = 'Spine2'
            pt.role = 'drape'
            pt.no_conform = True
            out.append(pt)
    return out


def _dorsal_pad(gid, pad_paint, z_center=None, pad_size=(0.20, 0.040, 0.23), host_torso=None):
    """Exact Two-Surface Saddle Cushion (`garment_layer_audit_runbook.md` §1.2):
    - Inner (anterior) face sits at `+12 mm` off bare back skin (`<= 18.0 mm` bare-body anchor check guaranteed!).
    - Outer (posterior) mounting face sits at `+52 mm` off bare back skin AND `>= +12 mm` behind paired `host_torso`
      dorsal wall (`0 px` `COAT_THROUGH_BACK`).
    - Zero anterior `pack_straps` (`z_gl < -0.02` everywhere)."""
    zc = float(z_center) if z_center is not None else (core.CHEST - 0.010)
    c_sp = spine_at(zc)
    hw = 0.5 * float(pad_size[0])
    hh = 0.5 * float(pad_size[2])

    bare_back = core.CO[
        (~core.ARM)
        & (core.CO[:, 1] > 0.020)
        & (np.abs(core.CO[:, 0]) <= hw + 0.045)
        & (np.abs(core.CO[:, 2] - zc) <= hh + 0.045)
    ]
    t_back = None
    if host_torso is not None:
        t_surf = _dense_surface_pts(host_torso)
        if t_surf is not None and len(t_surf):
            m_t = (
                (t_surf[:, 1] > 0.025)
                & (np.abs(t_surf[:, 0]) <= hw + 0.045)
                & (np.abs(t_surf[:, 2] - zc) <= hh + 0.045)
            )
            if m_t.any():
                t_back = t_surf[m_t]

    def _y_bare_at(qx, qz):
        nb = bare_back[(np.abs(bare_back[:, 0] - qx) <= 0.028) & (np.abs(bare_back[:, 2] - qz) <= 0.028)]
        if len(nb):
            return float(np.percentile(nb[:, 1], 95))
        h_b = first_hit(spine_at(qz), BACK_DIR, bvh=core.BVH_T) or 0.105
        return float(spine_at(qz)[1]) + float(h_b)

    rows_p, n_ring = 11, 22
    angs = np.linspace(0.0, 2.0 * math.pi, n_ring, endpoint=False)
    z_levels = [zc + hh * math.cos(math.pi * (0.06 + 0.88 * i / (rows_p - 1))) for i in range(rows_p)]
    r_scales = [math.sin(math.pi * (0.06 + 0.88 * i / (rows_p - 1))) for i in range(rows_p)]

    y_bare_samples = []
    for rz, rs in zip(z_levels, r_scales):
        for sx in (-0.75, 0.0, 0.75):
            y_bare_samples.append(_y_bare_at(float(c_sp[0]) + sx * hw * rs, rz))
    y_out_req = max(y_bare_samples) + 0.052
    if t_back is not None and len(t_back):
        y_out_req = max(y_out_req, float(np.percentile(t_back[:, 1], 97)) + 0.012)

    Q = np.zeros((rows_p, n_ring, 3), dtype=np.float64)
    for i, (rz, rs) in enumerate(zip(z_levels, r_scales)):
        for j, an in enumerate(angs):
            px = float(c_sp[0]) + math.cos(an) * hw * rs
            s_a = math.sin(an)  # -1 = anterior face (+12 mm off bare back), +1 = posterior face (y_out_req)
            y_in = _y_bare_at(px, rz) + 0.012
            y_span = max(0.022, y_out_req - y_in)
            u_y = 0.5 * (s_a + 1.0)
            py = y_in + y_span * (u_y ** 0.88)
            Q[i, j] = [px, py, rz]

    pad = Part(f'{gid}_dorsal_pad', Q, True, ['body'] * rows_p, pad_paint, rigid_joint='Spine2', role='drape')
    pad.no_conform = True
    p_mount = np.array([float(c_sp[0]), y_out_req, zc], dtype=np.float64)
    return pad, p_mount


def _seat_blob_on_pad(p_mount, size, dx=0.0, dz=0.0, sink=0.0025):
    """Seat a `blob(..., out=BACK_DIR)` `-2.5 mm` into `_dorsal_pad`'s outer face (`blob` back face = `c_y - 0.125*size[1]`)."""
    cy = float(p_mount[1]) - float(sink) + 0.125 * float(size[1])
    return np.array([float(p_mount[0]) + float(dx), cy, float(p_mount[2]) + float(dz)], dtype=np.float64)


def _hkr_dorsal_cape(name, paint, host_torso=None, z_bot=None):
    """Pelagic whale-fluke state mantle (`slot='back'`) satisfying:
    - `Gate 5B`: upper-back rows `+10..20 mm` behind `host_torso` (`< 36.0 mm` scapular p75 & `> -4 mm` clip).
    - `Gate 5D`: monotonic posterior slope across lumbar (`y = 1.35..0.95 m`, `0` inward dip & `<= 36 mm` step).
    - Full-height radial skirt clearance over knee-length `matron_robe` (`0` dorsal skirt shredding).
    - Anchored cleanly below `Spine1` (`Hips` parented cloth chains, `0` Arm/Shoulder/UpLeg `bw` weights)."""
    zb = (core.KNEE - 0.085) if z_bot is None else z_bot
    pt = cape(name, zb, paint, ease=0.022, flare=0.105, rows=28, n=38, stiff=0.88, back_push=0.0)
    R_p, C_p = pt.P.shape[:2]
    z_sh_lo = core.SHOULDER - 0.180
    z_cr = core.CROTCH

    tb_pts = None
    if host_torso is not None:
        t_surf = _dense_surface_pts(host_torso)
        if t_surf is not None and len(t_surf):
            m_tb = (t_surf[:, 1] > 0.030) & (np.abs(t_surf[:, 0]) <= 0.220)
            if m_tb.any():
                tb_pts = t_surf[m_tb]

    if tb_pts is not None:
        for k in range(R_p):
            z_r = float(pt.P[k, :, 2].mean())
            w_top_keep = float(np.clip((core.SHOULDER - 0.012 - z_r) / 0.032, 0.0, 1.0))
            if w_top_keep > 0.02 and z_r >= z_sh_lo - 0.015:
                w_lo = 1.0 if z_r >= z_sh_lo else max(0.0, (z_r - (z_sh_lo - 0.015)) / 0.015)
                w_u = w_top_keep * w_lo
                y_row = pt.P[k, :, 1].copy()
                for j in range(C_p):
                    px, py, pz = float(pt.P[k, j, 0]), float(pt.P[k, j, 1]), float(pt.P[k, j, 2])
                    near_tb = tb_pts[(np.abs(tb_pts[:, 0] - px) <= 0.026) & (np.abs(tb_pts[:, 2] - pz) <= 0.026)]
                    if len(near_tb):
                        y_tb_outer = float(np.percentile(near_tb[:, 1], 96))
                        y_tb_base = float(np.percentile(near_tb[:, 1], 90))
                        y_lo = y_tb_outer + 0.0065
                        y_hi = max(y_lo + 0.0010, y_tb_base + 0.013)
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
    if tb_pts is not None:
        cr_tb = tb_pts[(np.abs(tb_pts[:, 0]) <= 0.14) & (np.abs(tb_pts[:, 2] - z_cr) <= 0.035)]
        if len(cr_tb):
            y_target_cr = max(y_target_cr, float(np.percentile(cr_tb[:, 1], 96)) + 0.016)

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
            y_ramp = y_anchor + np.maximum(0.028, y_target_cr - y_anchor) * (t_mid ** 1.05)
            pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], y_ramp)
        else:
            t_low = min(1.0, (z_cr - z_r) / 0.55)
            y_cr_row = np.maximum(pt.P[k - 1, :, 1], y_target_cr)
            pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], y_cr_row + 0.024 * t_low)
        if tb_pts is not None:
            for j in range(C_p):
                px, py, pz = float(pt.P[k, j, 0]), float(pt.P[k, j, 1]), float(pt.P[k, j, 2])
                near_sk = tb_pts[(np.abs(tb_pts[:, 0] - px) <= 0.028) & (np.abs(tb_pts[:, 2] - pz) <= 0.024)]
                if len(near_sk):
                    pt.P[k, j, 1] = max(py, float(near_sk[:, 1].max()) + 0.014)

    for k in range(2, R_p):
        z_r = float(pt.P[k, :, 2].mean())
        if z_r <= core.SHOULDER - 0.045:
            dz_row = max(0.01, float(pt.P[k - 1, :, 2].mean() - z_r))
            max_step = 0.034 * (dz_row / 0.060)
            if z_r >= z_sh_lo:
                min_step = np.where(np.abs(pt.P[k, :, 0]) <= 0.085, -0.0075 * (dz_row / 0.060), -0.034)
            else:
                min_step = np.full(C_p, 0.0010, dtype=np.float64)
            pt.P[k, :, 1] = np.clip(pt.P[k, :, 1], pt.P[k - 1, :, 1] + min_step, pt.P[k - 1, :, 1] + max_step)

    z_lim = float(core.J('Spine1')[2]) - 0.030
    r_spine = int(np.argmin(np.abs(pt.P[:, :, 2].mean(axis=1) - z_lim)))
    while r_spine < R_p - 3 and float(pt.P[r_spine, :, 2].max()) + 0.02 >= float(core.J('Spine1')[2]) - 1e-4:
        r_spine += 1
    pt.cloth = {'start': r_spine, 'stiff': 0.88, 'layer': 2}
    pt.no_conform = True
    return pt


# ===========================================================================================================
# 4. ALL 10 HUERU-KURAN TIERS (`mpfb_male` & `mpfb_female` 100% PARITY)
# ===========================================================================================================
def _build_all_tiers_for_sex(sex):
    entries = []
    a, b, up, bk, left = head_frame()
    a_e, b_e, _up_e, _bk_e, _left_e, f_nose, f_eyes, _fb, _fc, x_eye = head_landmarks_exact()

    # Shared canonical Hueru-Kuran material paints
    p_seagrass = P('hkr_seagrass', 0.09, [
        B('bottom', 0.0, 0.05, 'hkr_moreu_wave', 'hkr_baleen_black', 'hkr_seagrass', 0.06),
    ], fabric='straw.reed.plaited')
    p_attus_indigo = P('hkr_attus_indigo', 0.07, [
        B('bottom', 0.0, 0.14, 'hkr_moreu_wave', 'hkr_moreu_white', 'hkr_attus_indigo', 0.12),
        B('top', 0.0, 0.05, 'solid', 'hkr_moreu_white'),
    ], [
        PN(0.0, 1.0, 'hkr_moreu_wave', 'hkr_moreu_white', 'hkr_attus_indigo', 0.24),
    ], fabric='cloth.linen.coarse')
    p_attus_plain = P('hkr_attus_indigo', 0.07, [
        B('bottom', 0.0, 0.08, 'hkr_moreu_wave', 'hkr_moreu_white', 'hkr_attus_indigo', 0.10),
    ], fabric='cloth.linen.coarse')
    p_kamleika = P('hkr_kamleika', 0.04, [
        B('bottom', 0.0, 0.08, 'hkr_gutskin_seam', 'hkr_moreu_white', 'hkr_baleen_black', 0.08),
        B('top', 0.0, 0.04, 'solid', 'hkr_baleen_black'),
    ], [
        PN(0.0, 1.0, 'hkr_gutskin_seam', 'hkr_moreu_white', 'hkr_kamleika', 0.22),
    ], fabric='leather.oiled')
    p_sealskin = P('hkr_sealskin', 0.06, fabric='leather.oiled')
    p_tar_seal = P('hkr_tar_seal', 0.06, [
        B('bottom', 0.0, 0.06, 'hkr_gutskin_seam', 'hkr_whalebone_aged', 'hkr_tar_seal', 0.08),
    ], fabric='leather.oiled')
    p_whalebone = P('hkr_whalebone', 0.04, fabric='bone.ivory')
    p_whalebone_aged = P('hkr_whalebone_aged', 0.05, fabric='bone.ivory')
    p_baleen = P('hkr_baleen_black', 0.03, fabric='armor.lamellar.horn')
    p_lamellar = P('hkr_baleen_black', 0.04, [
        B('bottom', 0.0, 0.08, 'hkr_baleen_jade', 'hkr_whalebone', 'hkr_baleen_black', 0.08),
    ], [
        PN(0.0, 1.0, 'hkr_baleen_jade', 'hkr_nephrite', 'hkr_baleen_black', 0.20),
    ], fabric='armor.lamellar.horn')
    p_nephrite = P('hkr_nephrite', 0.03, fabric='beads.glass')
    p_nephrite_hi = P('hkr_nephrite_hi', 0.02, fabric='beads.glass')
    p_nacre = P('hkr_nacre', 0.02, fabric='shell.nacre')
    p_abalone = P('hkr_abalone_teal', 0.03, fabric='shell.nacre')
    p_kaen = P('hkr_kaen_ochre', 0.07, [
        B('bottom', 0.0, 0.08, 'hkr_kaen_flame', 'hkr_whalebone', 'hkr_kaen_ochre', 0.10),
    ], [
        PN(0.0, 1.0, 'hkr_kaen_flame', 'hkr_whalebone', 'hkr_kaen_ochre', 0.24),
    ])
    p_cypress = P('hkr_cypress_red', 0.07, fabric='cloth.bark.tapa')
    p_basalt = P('hkr_basalt', 0.07)
    p_bronze = P('hkr_bronze', 0.04, fabric='metal.bronze')
    p_silver = P('hkr_silver', 0.03, fabric='metal.paktong.brushed')

    # -------------------------------------------------------------------------------------------------------
    # Tier 1: `kelp_brine_gatherer` (`0.18`) — Marine-Terrace Kelp & Brine-Pan Worker
    # -------------------------------------------------------------------------------------------------------
    h1_liner = _open_brow_cap(f'hkr_{sex}_kelp_liner', p_seagrass, f_brow=0.63, f_nape=-0.09, f_top=1.16, ease=0.019, peak=0.045)
    h1_brim = brim(f'hkr_{sex}_kelp_brim', 0.64, 0.120, p_seagrass, ease=0.015, rows=5, n=40, droop=0.022)
    p_tog1, _ = _snap_to_part(h1_liner, a + (b - a) * 0.73 - bk * 0.12, push=0.002)
    h1_eye = rosette(f'hkr_{sex}_kelp_browjade', p_tog1, -bk, left, 0.020, p_nephrite_hi, n=12, thick=0.006, rigid_joint='Head')
    entries.append(_hkr_assemble(f'hkr_{sex}_kelp_sunhat', 'Woven Sea-Grass Conical Sun-Hat', 'head',
                                 [h1_liner, h1_brim, h1_eye], covers_hair=True, covers_face=False))

    t1_tun = torso_tube(f'hkr_{sex}_kelp_tun', core.TOP - 0.005, core.WAIST - 0.065, 0.024, p_attus_indigo, n=42, rows=16)
    t1_col = stand_collar(f'hkr_{sex}_kelp_tun', p_attus_plain, high=0.026)
    t1_slv = _hkr_sleeves(f'hkr_{sex}_kelp_tun', p_attus_plain, end='elbow')
    _pre_expand_trunk_for_sleeves(t1_tun, t1_slv)
    t1_belt = _proud_belt(f'hkr_{sex}_kelp_sash', core.WAIST - 0.046, core.WAIST + 0.028, p_seagrass, [t1_tun])
    entries.append(_hkr_assemble(f'hkr_{sex}_kelp_attus', 'Indigo Elm-Bark Attus & Moreu Wave Tunic', 'torso',
                                 [t1_tun, t1_col] + t1_slv + [t1_belt]))
    entries.append(_hkr_assemble(f'hkr_{sex}_kelp_wraps', 'Plaited Sea-Grass & Nacre Brine Wraps', 'gloves',
                                 _hkr_vambraces(f'hkr_{sex}_kelp_wraps', p_seagrass, f0=0.52, f1=0.93, ease=0.011, boss_paint=p_nacre, over_sleeve=False)))
    entries.append(_hkr_assemble(f'hkr_{sex}_kelp_kilt', 'Indigo Attus & White Moreu Terrace Wading-Kilt', 'legs',
                                 _hkr_kilt(f'hkr_{sex}_kelp_kilt', p_attus_indigo, core.KNEE + 0.04, flare=0.074)))
    entries.append(_hkr_assemble(f'hkr_{sex}_kelp_sandals', 'Strapped Sea-Grass Kelp-Farmer Sandals', 'feet',
                                 sandal(f'hkr_{sex}_kelp_sandals', p_seagrass, p_attus_plain, guard=False)))
    pad1, pm1 = _dorsal_pad(f'hkr_{sex}_kelp_basket', p_seagrass, z_center=core.CHEST - 0.01, host_torso=[t1_tun])
    bsk1_sz = (0.22, 0.14, 0.26)
    bsk1_c = _seat_blob_on_pad(pm1, bsk1_sz)
    bsk1 = blob(f'hkr_{sex}_kelp_creel', bsk1_c, bsk1_sz, p_seagrass, n=14, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    salt1 = blob(f'hkr_{sex}_kelp_saltpan', bsk1_c + np.array([0.0, 0.045, 0.06]), (0.14, 0.065, 0.10), p_nacre, n=10, rows=5, out=BACK_DIR, rigid_joint='Spine2')
    kelp1 = blob(f'hkr_{sex}_kelp_fronds', bsk1_c + np.array([0.0, 0.048, -0.07]), (0.15, 0.065, 0.12), p_abalone, n=10, rows=5, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(_hkr_assemble(f'hkr_{sex}_kelp_basket', 'Basalt-Salt & Wet-Kelp Dorsal Pannier', 'back',
                                 _mark_rigid_dorsal([pad1, bsk1, salt1, kelp1])))

    # -------------------------------------------------------------------------------------------------------
    # Tier 2: `kamleika_kayaker` (`0.15`, `hold: {"R": "msh_hueru_toggle_harpoon"}`) — Baidarka Seal-Hunter
    # -------------------------------------------------------------------------------------------------------
    h2_hood = _open_brow_cap(f'hkr_{sex}_kamleika_dome', p_kamleika, f_brow=0.63, f_nape=-0.10, f_top=1.15, ease=0.020)
    h2_face = sculpted_faceplate(
        f'hkr_{sex}_kamleika_face', p_kamleika, f_top=0.66, f_bot=-0.06, ease=0.015,
        span=0.46, rows=14, cols=23, brow_relief=0.012, nose_relief=0.018, cheek_relief=0.009,
        chin_relief=0.011, jaw_narrow=0.18,
    )
    # Carved whalebone spray-slit snow-goggles with emerald-nephrite horizon rims seated flush across orbital bridge
    c_eye_mid = a_e + (b_e - a_e) * float(f_eyes) - bk * 0.115
    p_gmid, _ = _snap_to_part(h2_face, c_eye_mid, push=0.003)
    gog_bar = blob(f'hkr_{sex}_kamleika_goggles', p_gmid, (0.135, 0.024, 0.044), p_whalebone, n=14, rows=6, out=-bk, rigid_joint='Head')
    h2_parts = [h2_hood, h2_face, gog_bar]
    for sd, tag in ((-1.0, 'R'), (1.0, 'L')):
        ps_in = p_gmid + left * (sd * 0.016) - bk * 0.011
        ps_out = p_gmid + left * (sd * 0.052) - bk * 0.008
        h2_parts.append(tube(f'hkr_{sex}_kamleika_slit_{tag}', [ps_in, ps_out], 0.0048, p_baleen, n=8, rigid_joint='Head'))
        h2_parts.append(rosette(f'hkr_{sex}_kamleika_jaderim_{tag}', p_gmid + left * (sd * 0.034) - bk * 0.010,
                                -bk, left, 0.014, p_nephrite_hi, n=10, thick=0.004, rigid_joint='Head'))
    entries.append(_hkr_assemble(f'hkr_{sex}_kamleika_hood', 'Oiled-Gutskin Hood & Whalebone Spray-Slit Goggles', 'head',
                                 h2_parts, covers_hair=True, covers_face=True))

    t2_pk = torso_tube(f'hkr_{sex}_kamleika_body', core.TOP - 0.004, core.WAIST - 0.062, 0.025, p_kamleika, n=44, rows=16)
    t2_col = stand_collar(f'hkr_{sex}_kamleika_body', p_baleen, high=0.028)
    t2_slv = _hkr_sleeves(f'hkr_{sex}_kamleika_body', p_kamleika, end='wrist')
    _pre_expand_trunk_for_sleeves(t2_pk, t2_slv)
    t2_yoke = _proud_shawl(f'hkr_{sex}_kamleika_yoke', 0.112, p_sealskin, [t2_pk], drop=0.082, clearance=0.0100)
    t2_belt = _proud_belt(f'hkr_{sex}_kamleika_drawcord', core.WAIST - 0.046, core.WAIST + 0.028, p_baleen, [t2_pk])
    t2_parts = [t2_pk, t2_col] + t2_slv + [t2_yoke, t2_belt] + _nephrite_pectoral(f'hkr_{sex}_kamleika', [t2_pk, t2_yoke], core.CHEST + 0.035, radius=0.038)
    entries.append(_hkr_assemble(f'hkr_{sex}_kamleika_parka', 'Waterproof Oiled-Gutskin Kamleika Sea-Parka', 'torso', t2_parts))
    entries.append(_hkr_assemble(f'hkr_{sex}_kamleika_mitts', 'Waterproof Sealskin & Baleen Kayak Mitts', 'gloves',
                                 _hkr_sealed_gloves(f'hkr_{sex}_kamleika_mitts', p_sealskin, p_kamleika, ring_paint=p_whalebone)))
    entries.append(_hkr_assemble(f'hkr_{sex}_kamleika_trousers', 'Oiled Sealskin Baidarka Sea-Trousers', 'legs',
                                 _hkr_trousers(f'hkr_{sex}_kamleika_trousers', p_sealskin), legged=True))
    entries.append(_hkr_assemble(f'hkr_{sex}_kamleika_boots', 'Waterproof Sealskin & Baleen Kayak Boots', 'feet',
                                 boots(f'hkr_{sex}_kamleika_boots', p_tar_seal, p_sealskin, top=0.40, cuff_paint=p_kamleika, ease_top=0.014)))
    pad2, pm2 = _dorsal_pad(f'hkr_{sex}_kamleika_float', p_sealskin, z_center=core.CHEST - 0.01, host_torso=[t2_pk, t2_yoke])
    fl2_sz = (0.18, 0.14, 0.27)
    fl2_c = _seat_blob_on_pad(pm2, fl2_sz)
    fl2 = blob(f'hkr_{sex}_seal_bladder', fl2_c, fl2_sz, p_kamleika, n=14, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    noz2 = horn(f'hkr_{sex}_bladder_plug', [fl2_c + np.array([0.0, 0.03, 0.11]), fl2_c + np.array([0.02, 0.05, 0.17])],
                0.016, 0.010, p_whalebone, n=8, rows=4, rigid_joint='Spine2')
    entries.append(_hkr_assemble(f'hkr_{sex}_kamleika_float', 'Inflated Seal-Bladder Harpoon Float', 'back',
                                 _mark_rigid_dorsal([pad2, fl2, noz2])))

    # -------------------------------------------------------------------------------------------------------
    # Tier 3: `pelagic_harpooner` (`0.13`, `hold: {"R": "msh_hueru_toggle_harpoon"}`) — Leviathan Harpooner
    # -------------------------------------------------------------------------------------------------------
    h3_bowl = _open_brow_cap(f'hkr_{sex}_whale_bowl', p_cypress, f_brow=0.62, f_nape=-0.09, f_top=1.15, ease=0.019)
    h3_comb = crest(f'hkr_{sex}_whale_dorsalfin', 0.078, p_baleen, rows=6, cols=15, a0=-0.80, a1=1.60, host_part=h3_bowl)
    h3_band = crown_band(f'hkr_{sex}_whale_jawband', p_whalebone, f0=0.62, f1=0.73, ease=0.020, flare=0.005, rows=5, n=40)
    h3_parts = [h3_bowl, h3_comb, h3_band] + _horizon_eyes(f'hkr_{sex}_whale_helm', h3_band, z_frac=0.70, span_x=0.044, eye_r=0.016)
    entries.append(_hkr_assemble(f'hkr_{sex}_whale_crest_helm', 'Breaching-Whale Nephrite-Eye Crest Helm', 'head',
                                 h3_parts, covers_hair=True, covers_face=False))

    p_rib_cuir = P('hkr_sealskin', 0.05, [
        B('bottom', 0.0, 0.08, 'hkr_baleen_jade', 'hkr_whalebone', 'hkr_sealskin', 0.08),
    ], [
        PN(0.0, 1.0, 'hkr_gutskin_seam', 'hkr_whalebone', 'hkr_sealskin', 0.24),
    ], fabric='leather.cuir_bouilli')
    t3_cuir = torso_tube(f'hkr_{sex}_harp_cuir', core.TOP - 0.004, core.WAIST - 0.064, 0.025, p_rib_cuir, n=44, rows=16)
    t3_col = stand_collar(f'hkr_{sex}_harp_cuir', p_whalebone, high=0.028)
    t3_slv = _hkr_sleeves(f'hkr_{sex}_harp_cuir', p_attus_plain, end='wrist')
    _pre_expand_trunk_for_sleeves(t3_cuir, t3_slv)
    t3_yoke = _proud_shawl(f'hkr_{sex}_harp_ribyoke', 0.118, p_whalebone, [t3_cuir], drop=0.088, clearance=0.0102)
    t3_belt = _proud_belt(f'hkr_{sex}_harp_belt', core.WAIST - 0.046, core.WAIST + 0.028, p_whalebone_aged, [t3_cuir])
    t3_parts = [t3_cuir, t3_col] + t3_slv + [t3_yoke, t3_belt] + _nephrite_pectoral(f'hkr_{sex}_harp', [t3_cuir, t3_yoke], core.CHEST + 0.032, radius=0.044, whale_fluke=True)
    entries.append(_hkr_assemble(f'hkr_{sex}_harpooner_cuirass', 'Sealskin & Bleached Whale-Rib Cuirass', 'torso', t3_parts))
    entries.append(_hkr_assemble(f'hkr_{sex}_harpooner_bracers', 'Whalebone-Splint Line-Guard Bracers', 'gloves',
                                 _hkr_vambraces(f'hkr_{sex}_harpooner_bracers', p_whalebone, f0=0.34, f1=0.95, boss_paint=p_nephrite)))
    entries.append(_hkr_assemble(f'hkr_{sex}_harpooner_breeches', 'Salt-Cured Sealskin & Moreu Catamaran Breeches', 'legs',
                                 _hkr_trousers(f'hkr_{sex}_harpooner_breeches', p_attus_plain), legged=True))
    entries.append(_hkr_assemble(f'hkr_{sex}_harpooner_boots', 'Laced Sealskin & Whalebone Deck Boots', 'feet',
                                 boots(f'hkr_{sex}_harpooner_boots', p_tar_seal, p_sealskin, top=0.38, cuff_paint=p_whalebone, ease_top=0.014)))
    pad3, pm3 = _dorsal_pad(f'hkr_{sex}_harpoon_tub', p_cypress, z_center=core.CHEST - 0.01, host_torso=[t3_cuir, t3_yoke])
    tub3_sz = (0.22, 0.13, 0.22)
    tub3_c = _seat_blob_on_pad(pm3, tub3_sz)
    tub3 = blob(f'hkr_{sex}_line_tub', tub3_c, tub3_sz, p_cypress, n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    coil3 = rosette(f'hkr_{sex}_line_coil', tub3_c + BACK_DIR * 0.058, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.088, p_seagrass, n=16, thick=0.018, rigid_joint='Spine2')
    entries.append(_hkr_assemble(f'hkr_{sex}_harpoon_tub', 'Coiled Whale-Line Driftwood Tub', 'back',
                                 _mark_rigid_dorsal([pad3, tub3, coil3])))

    # -------------------------------------------------------------------------------------------------------
    # Tier 4: `nephrite_wire_sawyer` (`0.11`) — Pendulum Wire-Saw Jade Lapidary
    # -------------------------------------------------------------------------------------------------------
    p_matampus = P('hkr_attus_indigo', 0.06, [
        B('bottom', 0.0, 0.04, 'hkr_moreu_wave', 'hkr_moreu_white', 'hkr_attus_indigo', 0.05),
    ], fabric='cloth.linen.coarse')
    h4_band = crown_band(f'hkr_{sex}_sawyer_hb', p_matampus, f0=0.67, f1=0.73, ease=0.004, flare=0.002, rows=5, n=38)
    p_j4, _ = _snap_to_part(h4_band, a + (b - a) * 0.70 - bk * 0.11, push=0.0018)
    h4_cab = rosette(f'hkr_{sex}_sawyer_cabochon', p_j4, -bk, left, 0.019, p_nephrite_hi, n=12, thick=0.005, rigid_joint='Head')
    entries.append(_hkr_assemble(f'hkr_{sex}_sawyer_matampus', 'Embroidered Ainu Matampus Jade-Sawyer Headband', 'head',
                                 [h4_band, h4_cab], covers_hair=False, covers_face=False))

    p_lapidary = P('hkr_sealskin', 0.07, [
        B('bottom', 0.0, 0.12, 'hkr_moreu_wave', 'hkr_moreu_white', 'hkr_attus_indigo', 0.12),
    ], fabric='leather.buckskin')
    t4_coat = torso_tube(
        f'hkr_{sex}_sawyer_coat', core.TOP - 0.004, core.KNEE - 0.055, 0.024, p_lapidary,
        n=44, hang_from=core.WAIST - 0.035, flare=0.075, group_below=core.CROTCH + 0.02,
    )
    t4_col = stand_collar(f'hkr_{sex}_sawyer_coat', p_attus_plain, high=0.026)
    t4_slv = _hkr_sleeves(f'hkr_{sex}_sawyer_coat', p_attus_plain, end='elbow')
    _pre_expand_trunk_for_sleeves(t4_coat, t4_slv)
    t4_bib = _proud_chest_bib(f'hkr_{sex}_sawyer_bib', core.WAIST + 0.030, core.CHEST + 0.055, 0.18, p_whalebone_aged, [t4_coat])
    t4_belt = _proud_belt(f'hkr_{sex}_sawyer_belt', core.WAIST - 0.044, core.WAIST + 0.028, p_baleen, [t4_coat])
    entries.append(_hkr_assemble(f'hkr_{sex}_sawyer_apron_coat', 'Quartz-Grit Leather & Moreu Lapidary Apron-Coat', 'torso',
                                 [t4_coat, t4_col] + t4_slv + [t4_bib, t4_belt]))
    entries.append(_hkr_assemble(f'hkr_{sex}_sawyer_cuffs', 'Quartz-Grit Leather & Baleen Wire-Guard Cuffs', 'gloves',
                                 _hkr_vambraces(f'hkr_{sex}_sawyer_cuffs', p_sealskin, f0=0.42, f1=0.94, boss_paint=p_nephrite, over_sleeve=False)))
    entries.append(_hkr_assemble(f'hkr_{sex}_sawyer_trousers', 'Indigo Attus Sawmill Work-Trousers', 'legs',
                                 _hkr_trousers(f'hkr_{sex}_sawyer_trousers', p_attus_plain), legged=True))
    entries.append(_hkr_assemble(f'hkr_{sex}_sawyer_boots', 'Basalt-Soled Oiled-Hide Sawmill Boots', 'feet',
                                 boots(f'hkr_{sex}_sawyer_boots', p_basalt, p_sealskin, top=0.36, ease_top=0.014)))
    pad4, pm4 = _dorsal_pad(f'hkr_{sex}_nephrite_frame', p_cypress, z_center=core.CHEST - 0.01, host_torso=[t4_coat])
    fr4_sz = (0.22, 0.055, 0.27)
    fr4_c = _seat_blob_on_pad(pm4, fr4_sz)
    fr4 = blob(f'hkr_{sex}_cypress_board', fr4_c, fr4_sz, p_cypress, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    jade4 = blob(f'hkr_{sex}_sawn_nephrite_slab', fr4_c + BACK_DIR * 0.032, (0.16, 0.042, 0.21), p_nephrite, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    wire4 = rosette(f'hkr_{sex}_wire_hank', fr4_c + np.array([0.0, 0.048, 0.05]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.055, p_bronze, n=14, thick=0.010, rigid_joint='Spine2')
    entries.append(_hkr_assemble(f'hkr_{sex}_nephrite_frame', 'Sawn Emerald-Nephrite Slab & Wire-Saw Frame', 'back',
                                 _mark_rigid_dorsal([pad4, fr4, jade4, wire4])))

    # -------------------------------------------------------------------------------------------------------
    # Tier 5: `blubber_tryworks_wright` (`0.10`) — Whale-Rib Cise & Ambergris Try-Works Wright
    # -------------------------------------------------------------------------------------------------------
    h5_cap = _open_brow_cap(f'hkr_{sex}_tryworks_dome', p_tar_seal, f_brow=0.63, f_nape=-0.09, f_top=1.15, ease=0.019)
    p_hk5, _ = _snap_to_part(h5_cap, a + (b - a) * 0.72 + left * 0.082, push=0.002)
    h5_pin = tube(f'hkr_{sex}_tryworks_bonepin', [p_hk5 - bk * 0.03, p_hk5 + bk * 0.04 + up * 0.032], 0.0055, p_whalebone, n=8, rigid_joint='Head')
    entries.append(_hkr_assemble(f'hkr_{sex}_tryworks_cap', 'Tarred Sealskin Cap & Whalebone Hook-Pin', 'head',
                                 [h5_cap, h5_pin], covers_hair=True, covers_face=False))

    t5_coat = torso_tube(f'hkr_{sex}_tryworks_body', core.TOP - 0.004, core.WAIST - 0.064, 0.025, p_tar_seal, n=44, rows=16)
    t5_col = stand_collar(f'hkr_{sex}_tryworks_body', p_whalebone_aged, high=0.028)
    t5_slv = _hkr_sleeves(f'hkr_{sex}_tryworks_body', p_tar_seal, end='wrist')
    _pre_expand_trunk_for_sleeves(t5_coat, t5_slv)
    t5_bal = _proud_crossed_sash(f'hkr_{sex}_tryworks_baldric', p_whalebone_aged, [t5_coat], width=0.060)
    t5_belt = _proud_belt(f'hkr_{sex}_tryworks_belt', core.WAIST - 0.046, core.WAIST + 0.028, p_baleen, [t5_coat, t5_bal])
    entries.append(_hkr_assemble(f'hkr_{sex}_tryworks_coat', 'Tarred Sealskin & Baleen-Stitched Try-Works Coat', 'torso',
                                 [t5_coat, t5_col] + t5_slv + [t5_bal, t5_belt]))
    entries.append(_hkr_assemble(f'hkr_{sex}_tryworks_cuffs', 'Whalebone-Splint Heat-Guard Try-Works Cuffs', 'gloves',
                                 _hkr_vambraces(f'hkr_{sex}_tryworks_cuffs', p_whalebone_aged, f0=0.36, f1=0.95, boss_paint=p_baleen)))
    entries.append(_hkr_assemble(f'hkr_{sex}_tryworks_trousers', 'Tarred Whale-Hide Rendering Trousers', 'legs',
                                 _hkr_trousers(f'hkr_{sex}_tryworks_trousers', p_tar_seal), legged=True))
    entries.append(_hkr_assemble(f'hkr_{sex}_tryworks_boots', 'Basalt-Soled Tarred Sealskin Try-Works Boots', 'feet',
                                 boots(f'hkr_{sex}_tryworks_boots', p_basalt, p_tar_seal, top=0.40, cuff_paint=p_whalebone_aged, ease_top=0.014)))
    pad5, pm5 = _dorsal_pad(f'hkr_{sex}_tryworks_rack', p_whalebone_aged, z_center=core.CHEST - 0.01, host_torso=[t5_coat, t5_bal])
    jar5_sz = (0.18, 0.13, 0.22)
    jar5_c = _seat_blob_on_pad(pm5, jar5_sz, dz=0.02)
    jar5 = blob(f'hkr_{sex}_ambergris_jar', jar5_c, jar5_sz, p_kaen, n=14, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    lamp5 = blob(f'hkr_{sex}_blubber_lamp', jar5_c + np.array([0.0, 0.022, -0.11]), (0.13, 0.075, 0.09), p_basalt, n=12, rows=5, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(_hkr_assemble(f'hkr_{sex}_tryworks_rack', 'Ambergris Jar & Basalt Blubber-Lamp Rack', 'back',
                                 _mark_rigid_dorsal([pad5, jar5, lamp5])))

    # -------------------------------------------------------------------------------------------------------
    # Tier 6: `ukor_pass_trader` (`0.10`) — Ukor-Tera Pass & Farport Treaty Factor
    # -------------------------------------------------------------------------------------------------------
    h6_cap = _open_brow_cap(f'hkr_{sex}_trader_dome', p_attus_indigo, f_brow=0.62, f_nape=-0.09, f_top=1.15, ease=0.019, peak=0.038)
    h6_rim = crown_band(f'hkr_{sex}_trader_rim', P('hkr_moreu_white', 0.05), f0=0.62, f1=0.72, ease=0.020, flare=0.005, rows=5, n=40)
    p_s6, _ = _snap_to_part(h6_rim, a + (b - a) * 0.69 - bk * 0.12, push=0.002)
    h6_seal = rosette(f'hkr_{sex}_trader_jadeseal', p_s6, -bk, left, 0.021, p_nephrite_hi, n=14, thick=0.006, rigid_joint='Head')
    entries.append(_hkr_assemble(f'hkr_{sex}_trader_cap', 'Indigo Moreu & Nephrite-Pin Treaty Factor Cap', 'head',
                                 [h6_cap, h6_rim, h6_seal], covers_hair=True, covers_face=False))

    t6_coat = torso_tube(
        f'hkr_{sex}_trader_haori', core.TOP - 0.004, core.KNEE - 0.055, 0.024, p_attus_indigo,
        n=44, hang_from=core.WAIST - 0.035, flare=0.076, group_below=core.CROTCH + 0.02,
    )
    t6_col = stand_collar(f'hkr_{sex}_trader_haori', p_silver, high=0.028)
    t6_slv = _hkr_sleeves(f'hkr_{sex}_trader_haori', p_attus_indigo, end='wrist')
    _pre_expand_trunk_for_sleeves(t6_coat, t6_slv)
    t6_pec_col = _proud_shawl(f'hkr_{sex}_trader_jade_collar', 0.118, p_nephrite, [t6_coat], drop=0.092, clearance=0.0102)
    t6_belt = _proud_belt(f'hkr_{sex}_trader_sash', core.WAIST - 0.044, core.WAIST + 0.028, p_silver, [t6_coat])
    t6_parts = [t6_coat, t6_col] + t6_slv + [t6_pec_col, t6_belt] + _nephrite_pectoral(f'hkr_{sex}_trader', [t6_coat, t6_pec_col], core.CHEST + 0.032, radius=0.046)
    entries.append(_hkr_assemble(f'hkr_{sex}_trader_coat', 'Fine Indigo Moreu-Orca Attus Coat & Nephrite Collar', 'torso', t6_parts))
    entries.append(_hkr_assemble(f'hkr_{sex}_trader_cuffs', 'Silver-Applique & Abalone Factor Cuffs', 'gloves',
                                 _hkr_vambraces(f'hkr_{sex}_trader_cuffs', p_attus_indigo, f0=0.48, f1=0.95, boss_paint=p_silver)))
    entries.append(_hkr_assemble(f'hkr_{sex}_trader_trousers', 'Indigo Attus Ukor-Tera Pass Trousers', 'legs',
                                 _hkr_trousers(f'hkr_{sex}_trader_trousers', p_attus_plain), legged=True))
    entries.append(_hkr_assemble(f'hkr_{sex}_trader_boots', 'Fur-Rimmed Sealskin & Moreu Pass Boots', 'feet',
                                 boots(f'hkr_{sex}_trader_boots', p_tar_seal, p_sealskin, top=0.42, cuff_paint=p_whalebone, ease_top=0.014)))
    pad6, pm6 = _dorsal_pad(f'hkr_{sex}_treaty_chest', p_sealskin, z_center=core.CHEST - 0.01, host_torso=[t6_coat, t6_pec_col])
    ch6_sz = (0.22, 0.13, 0.25)
    ch6_c = _seat_blob_on_pad(pm6, ch6_sz)
    ch6 = blob(f'hkr_{sex}_bentwood_chest', ch6_c, ch6_sz, p_cypress, n=14, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    strap6 = blob(f'hkr_{sex}_baleen_band', ch6_c + BACK_DIR * 0.048, (0.23, 0.035, 0.055), p_baleen, n=12, rows=5, out=BACK_DIR, rigid_joint='Spine2')
    lock6 = rosette(f'hkr_{sex}_chest_seal', ch6_c + BACK_DIR * 0.066, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.030, p_nephrite_hi, n=12, thick=0.008, rigid_joint='Spine2')
    entries.append(_hkr_assemble(f'hkr_{sex}_treaty_chest', 'Baleen-Bound Farport Treaty Chest', 'back',
                                 _mark_rigid_dorsal([pad6, ch6, strap6, lock6])))

    # -------------------------------------------------------------------------------------------------------
    # Tier 7: `prou_torre_marine` (`0.11`, `hold: club + shield`) — Nuraghe Prou-Torre Baleen-Nephrite Guard
    # -------------------------------------------------------------------------------------------------------
    h7_bowl = _open_brow_cap(f'hkr_{sex}_marine_bowl', p_bronze, f_brow=0.62, f_nape=-0.09, f_top=1.15, ease=0.019)
    h7_crest = crest(f'hkr_{sex}_marine_pelican_crest', 0.072, p_whalebone, rows=6, cols=15, a0=-0.82, a1=1.62, host_part=h7_bowl)
    h7_brow = crown_band(f'hkr_{sex}_marine_brow', p_baleen, f0=0.62, f1=0.72, ease=0.020, flare=0.005, rows=5, n=40)
    h7_parts = [h7_bowl, h7_crest, h7_brow] + _horizon_eyes(f'hkr_{sex}_marine', h7_brow, z_frac=0.69, span_x=0.043, eye_r=0.016)
    entries.append(_hkr_assemble(f'hkr_{sex}_marine_helm', 'Open-Eyed Pelican & Orca Bronze-Whalebone Helm', 'head',
                                 h7_parts, covers_hair=True, covers_face=False))

    t7_cuir = torso_tube(f'hkr_{sex}_marine_cuir', core.TOP - 0.004, core.WAIST - 0.066, 0.025, p_lamellar, n=44, rows=16)
    t7_col = stand_collar(f'hkr_{sex}_marine_cuir', p_bronze, high=0.028)
    t7_slv = _hkr_sleeves(f'hkr_{sex}_marine_cuir', p_attus_plain, end='wrist')
    _pre_expand_trunk_for_sleeves(t7_cuir, t7_slv)
    t7_pld = [_push_arm_out(pauldron(f'hkr_{sex}_marine_pld_{s[0]}', s, p_lamellar), s, dr=0.010) for s in (L, R)]
    t7_gorg = _proud_shawl(f'hkr_{sex}_marine_gorget', 0.118, p_bronze, [t7_cuir], drop=0.086, clearance=0.0102)
    t7_belt = _proud_belt(f'hkr_{sex}_marine_belt', core.WAIST - 0.046, core.WAIST + 0.028, p_bronze, [t7_cuir])
    t7_parts = [t7_cuir, t7_col] + t7_slv + t7_pld + [t7_gorg, t7_belt] + _nephrite_pectoral(f'hkr_{sex}_marine', [t7_cuir, t7_gorg], core.CHEST + 0.032, radius=0.046, whale_fluke=True)
    entries.append(_hkr_assemble(f'hkr_{sex}_marine_cuirass', 'Single-Wall Baleen & Emerald-Nephrite Lamellar Cuirass', 'torso', t7_parts))
    entries.append(_hkr_assemble(f'hkr_{sex}_marine_vambraces', 'Baleen & Nephrite Lamellar Vambraces', 'gloves',
                                 _hkr_vambraces(f'hkr_{sex}_marine_vambraces', p_lamellar, f0=0.28, f1=0.95, boss_paint=p_bronze)))
    entries.append(_hkr_assemble(f'hkr_{sex}_marine_kilt', 'Indigo Moreu & Baleen-Tassel Nuraghe Battle-Kilt', 'legs',
                                 _hkr_kilt(f'hkr_{sex}_marine_kilt', p_attus_indigo, core.KNEE + 0.03, flare=0.075)))
    entries.append(_hkr_assemble(f'hkr_{sex}_marine_boots', 'Bronze-Studded Sealskin Prou-Torre Greave-Boots', 'feet',
                                 boots(f'hkr_{sex}_marine_boots', p_basalt, p_sealskin, top=0.44, cuff_paint=p_bronze, ease_top=0.015)))
    pad7, pm7 = _dorsal_pad(f'hkr_{sex}_marine_buckler', p_sealskin, z_center=core.CHEST - 0.015, host_torso=[t7_cuir, t7_gorg])
    sh7 = rosette(f'hkr_{sex}_prow_buckler', pm7 + BACK_DIR * 0.008, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                  0.178, p_lamellar, n=20, thick=0.022, rigid_joint='Spine2')
    boss7 = rosette(f'hkr_{sex}_buckler_jadeboss', pm7 + BACK_DIR * 0.022, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                    0.056, p_nephrite_hi, n=14, thick=0.012, rigid_joint='Spine2')
    rim7 = rosette(f'hkr_{sex}_buckler_bone_eye', pm7 + BACK_DIR * 0.029, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                   0.026, p_whalebone, n=12, thick=0.008, rigid_joint='Spine2')
    entries.append(_hkr_assemble(f'hkr_{sex}_marine_buckler', 'Basalt-Prow & Whalebone Dorsal Buckler', 'back',
                                 _mark_rigid_dorsal([pad7, sh7, boss7, rim7])))

    # -------------------------------------------------------------------------------------------------------
    # Tier 8: `chime_well_oracle` (`0.06`) — Santa Cristina Keyhole Drawdown & Tsunami Seer
    # -------------------------------------------------------------------------------------------------------
    p_oracle_robe = P('hkr_moreu_white', 0.06, [
        B('bottom', 0.0, 0.14, 'hkr_moreu_wave', 'hkr_abalone_teal', 'hkr_moreu_white', 0.12),
        B('top', 0.0, 0.05, 'solid', 'hkr_abalone_teal'),
    ], [
        PN(0.0, 1.0, 'hkr_moreu_wave', 'hkr_abalone_teal', 'hkr_moreu_white', 0.22),
    ], fabric='cloth.linen.sea')
    h8_dome = _open_brow_cap(f'hkr_{sex}_oracle_dome', p_whalebone, f_brow=0.62, f_nape=-0.09, f_top=1.15, ease=0.019)
    h8_kaen = crown_band(f'hkr_{sex}_oracle_kaen_rim', p_kaen, f0=0.63, f1=0.78, ease=0.020, flare=0.010, rows=6, n=40)
    h8_parts = [h8_dome, h8_kaen] + _horizon_eyes(f'hkr_{sex}_oracle', h8_kaen, z_frac=0.70, span_x=0.042, eye_r=0.015)
    for k_fl, fl_an in enumerate((-0.72 * math.pi, -0.28 * math.pi, 0.28 * math.pi, 0.72 * math.pi)):
        d_fl = bk * math.cos(fl_an) + left * math.sin(fl_an)
        pf0, _ = _snap_to_part(h8_kaen, a + (b - a) * 0.77 + d_fl * 0.11, push=-0.002)
        pf1 = pf0 + up * 0.048 + d_fl * 0.018
        pf2 = pf0 + up * 0.092 + d_fl * 0.008
        h8_parts.append(horn(f'hkr_{sex}_kaen_finial_{k_fl}', [pf0, pf1, pf2], 0.015, 0.005, p_kaen, n=8, rows=5, rigid_joint='Head'))
    entries.append(_hkr_assemble(f'hkr_{sex}_oracle_crown', 'Jomon Kaen-Doki Flame-Rimmed Terracotta & Whalebone Crown', 'head',
                                 h8_parts, covers_hair=True, covers_face=False))

    t8_robe = torso_tube(
        f'hkr_{sex}_oracle_vest', core.TOP - 0.004, core.KNEE - 0.055, 0.024, p_oracle_robe,
        n=44, hang_from=core.WAIST - 0.035, flare=0.078, group_below=core.CROTCH + 0.02,
    )
    t8_col = stand_collar(f'hkr_{sex}_oracle_vest', p_abalone, high=0.028)
    t8_slv = _hkr_sleeves(f'hkr_{sex}_oracle_vest', p_oracle_robe, end='wrist')
    _pre_expand_trunk_for_sleeves(t8_robe, t8_slv)
    t8_shawl = _proud_shawl(f'hkr_{sex}_oracle_collar', 0.120, p_kaen, [t8_robe], drop=0.095, clearance=0.0102)
    t8_belt = _proud_belt(f'hkr_{sex}_oracle_sash', core.WAIST - 0.044, core.WAIST + 0.028, p_abalone, [t8_robe])
    t8_parts = [t8_robe, t8_col] + t8_slv + [t8_shawl, t8_belt] + _nephrite_pectoral(f'hkr_{sex}_oracle', [t8_robe, t8_shawl], core.CHEST + 0.032, radius=0.046)
    entries.append(_hkr_assemble(f'hkr_{sex}_oracle_robe', 'White & Sea-Teal Moreu Keyhole-Well Ceremonial Robe', 'torso', t8_parts))
    entries.append(_hkr_assemble(f'hkr_{sex}_oracle_cuffs', 'Iridescent Abalone & Whalebone Seer Cuffs', 'gloves',
                                 _hkr_vambraces(f'hkr_{sex}_oracle_cuffs', p_nacre, f0=0.46, f1=0.94, boss_paint=p_abalone)))
    entries.append(_hkr_assemble(f'hkr_{sex}_oracle_trousers', 'Chalk-White Attus Sanctuary Undertrousers', 'legs',
                                 _hkr_trousers(f'hkr_{sex}_oracle_trousers', P('hkr_moreu_white', 0.06, fabric='cloth.linen.sea')), legged=True))
    entries.append(_hkr_assemble(f'hkr_{sex}_oracle_sandals', 'Nacre & Sea-Teal Step-Well Ritual Sandals', 'feet',
                                 sandal(f'hkr_{sex}_oracle_sandals', p_whalebone, p_abalone, guard=False)))
    pad8, pm8 = _dorsal_pad(f'hkr_{sex}_chime_frame', p_whalebone, z_center=core.CHEST, pad_size=(0.22, 0.040, 0.24), host_torso=[t8_robe, t8_shawl])
    bar8 = tube(f'hkr_{sex}_whale_crossbar', [pm8 + np.array([-0.15, 0.006, 0.095]), pm8 + np.array([0.15, 0.006, 0.095])],
                0.014, p_whalebone, n=8, rigid_joint='Spine2')
    ch8_parts = [pad8, bar8]
    for idx_c, xc in enumerate((-0.110, -0.055, 0.0, 0.055, 0.110)):
        len_c = 0.19 - 0.022 * abs(idx_c - 2)
        p_top_c = pm8 + np.array([xc, 0.008, 0.092])
        ch8_parts.append(tube(f'hkr_{sex}_jade_chime_{idx_c}', [p_top_c, p_top_c + np.array([0.0, 0.002, -len_c])],
                              0.011, p_nephrite_hi if idx_c == 2 else p_nephrite, n=8, rigid_joint='Spine2'))
    entries.append(_hkr_assemble(f'hkr_{sex}_chime_frame', 'Tuned Emerald-Nephrite Seismic Tide-Chime Frame', 'back',
                                 _mark_rigid_dorsal(ch8_parts)))

    # -------------------------------------------------------------------------------------------------------
    # Tier 9: `whale_clan_matron` (`0.06`, `hold: {"R": "msh_hueru_whalebone_club"}`) — Kopa-Hueru Matron
    # -------------------------------------------------------------------------------------------------------
    p_matron_totem = P('hkr_attus_indigo', 0.05, [
        B('bottom', 0.0, 0.16, 'hkr_nautical_totem', 'hkr_silver', 'hkr_attus_indigo', 0.14),
        B('top', 0.0, 0.05, 'solid', 'hkr_silver'),
    ], [
        PN(0.0, 1.0, 'hkr_nautical_totem', 'hkr_moreu_white', 'hkr_attus_indigo', 0.24),
    ], fabric='cloth.linen.sea')
    h9_dome = _open_brow_cap(f'hkr_{sex}_matron_dome', p_attus_indigo, f_brow=0.62, f_nape=-0.09, f_top=1.15, ease=0.019)
    h9_tier1 = crown_band(f'hkr_{sex}_matron_tier1', p_whalebone, f0=0.62, f1=0.75, ease=0.020, flare=0.008, rows=5, n=40)
    h9_tier2 = crown_band(f'hkr_{sex}_matron_tier2', p_abalone, f0=0.73, f1=0.84, ease=0.022, flare=0.006, rows=5, n=38)
    p_fl9, _ = _snap_to_part(h9_tier2, a + (b - a) * 0.81 - bk * 0.105, push=-0.001)
    h9_fluke_l = horn(f'hkr_{sex}_matron_fluke_L', [p_fl9, p_fl9 + up * 0.055 + left * 0.048], 0.015, 0.005, p_whalebone, n=8, rows=5, rigid_joint='Head')
    h9_fluke_r = horn(f'hkr_{sex}_matron_fluke_R', [p_fl9, p_fl9 + up * 0.055 - left * 0.048], 0.015, 0.005, p_whalebone, n=8, rows=5, rigid_joint='Head')
    h9_parts = [h9_dome, h9_tier1, h9_tier2, h9_fluke_l, h9_fluke_r] + _horizon_eyes(f'hkr_{sex}_matron', h9_tier1, z_frac=0.69, span_x=0.042, eye_r=0.015)
    entries.append(_hkr_assemble(f'hkr_{sex}_matron_crown', 'Tiered Whalebone, Abalone & Nephrite Kaen State Crown', 'head',
                                 h9_parts, covers_hair=True, covers_face=False))

    t9_robe = torso_tube(
        f'hkr_{sex}_matron_body', core.TOP - 0.004, core.KNEE - 0.055, 0.024, p_matron_totem,
        n=44, hang_from=core.WAIST - 0.035, flare=0.068, group_below=core.CROTCH + 0.02,
    )
    t9_col = stand_collar(f'hkr_{sex}_matron_body', p_silver, high=0.028)
    t9_slv = _hkr_sleeves(f'hkr_{sex}_matron_body', p_matron_totem, end='wrist')
    _pre_expand_trunk_for_sleeves(t9_robe, t9_slv)
    t9_collar = _proud_shawl(f'hkr_{sex}_matron_collar', 0.122, p_silver, [t9_robe], drop=0.096, clearance=0.0102)
    t9_belt = _proud_belt(f'hkr_{sex}_matron_girdle', core.WAIST - 0.044, core.WAIST + 0.028, p_silver, [t9_robe])
    t9_parts = [t9_robe, t9_col] + t9_slv + [t9_collar, t9_belt] + _nephrite_pectoral(f'hkr_{sex}_matron', [t9_robe, t9_collar], core.CHEST + 0.032, radius=0.048, whale_fluke=True)
    entries.append(_hkr_assemble(f'hkr_{sex}_matron_robe', 'Nautical-Totem & Silver-Applique State Robe', 'torso', t9_parts))
    entries.append(_hkr_assemble(f'hkr_{sex}_matron_cuffs', 'Silver-Applique & Emerald-Nephrite State Cuffs', 'gloves',
                                 _hkr_vambraces(f'hkr_{sex}_matron_cuffs', p_silver, f0=0.44, f1=0.95, boss_paint=p_nephrite_hi)))
    entries.append(_hkr_assemble(f'hkr_{sex}_matron_trousers', 'Indigo & Silver Moreu State Undertrousers', 'legs',
                                 _hkr_trousers(f'hkr_{sex}_matron_trousers', p_attus_plain), legged=True))
    entries.append(_hkr_assemble(f'hkr_{sex}_matron_boots', 'Sealskin, Whalebone & Abalone Matron Boots', 'feet',
                                 boots(f'hkr_{sex}_matron_boots', p_tar_seal, p_sealskin, top=0.38, cuff_paint=p_silver, ease_top=0.014)))
    p_fluke_mantle = P('hkr_attus_indigo', 0.05, [
        B('bottom', 0.0, 0.16, 'hkr_moreu_wave', 'hkr_moreu_white', 'hkr_abalone_teal', 0.14),
    ], [
        PN(0.0, 1.0, 'hkr_nautical_totem', 'hkr_whalebone', 'hkr_attus_indigo', 0.22),
    ], fabric='cloth.linen.sea')
    entries.append(_hkr_assemble(f'hkr_{sex}_matron_mantle', 'Pelagic Whale-Fluke Ceremonial State Mantle', 'back',
                                 [_hkr_dorsal_cape(f'hkr_{sex}_matron_mantle', p_fluke_mantle, host_torso=[t9_robe, t9_collar, t9_belt])]))

    # -------------------------------------------------------------------------------------------------------
    # Tier 10: `pc_whalebone_corsair` (`0.00`, `type: "pc"`, `hold: harpoon + shield`) — Harpoon-Captain (PC)
    # -------------------------------------------------------------------------------------------------------
    h10_bowl = _open_brow_cap(f'hkr_{sex}_corsair_bowl', p_baleen, f_brow=0.62, f_nape=-0.09, f_top=1.15, ease=0.019)
    h10_fin = crest(f'hkr_{sex}_corsair_orcafin', 0.088, p_whalebone, rows=6, cols=15, a0=-0.82, a1=1.62, host_part=h10_bowl)
    h10_band = crown_band(f'hkr_{sex}_corsair_jaw', p_bronze, f0=0.62, f1=0.73, ease=0.020, flare=0.006, rows=5, n=40)
    h10_parts = [h10_bowl, h10_fin, h10_band] + _horizon_eyes(f'hkr_{sex}_corsair', h10_band, z_frac=0.69, span_x=0.044, eye_r=0.016)
    entries.append(_hkr_assemble(f'hkr_{sex}_corsair_helm', 'Breaching-Orca Emerald-Nephrite War-Helm', 'head',
                                 h10_parts, covers_hair=True, covers_face=False))

    p_capt_coat = P('hkr_baleen_black', 0.04, [
        B('bottom', 0.0, 0.14, 'hkr_moreu_wave', 'hkr_moreu_white', 'hkr_attus_indigo', 0.12),
    ], [
        PN(0.0, 1.0, 'hkr_baleen_jade', 'hkr_nephrite_hi', 'hkr_baleen_black', 0.20),
    ], fabric='armor.lamellar.horn')
    t10_coat = torso_tube(f'hkr_{sex}_corsair_body', core.TOP - 0.004, core.WAIST - 0.065, 0.025, p_capt_coat, n=44, rows=16)
    t10_col = stand_collar(f'hkr_{sex}_corsair_body', p_whalebone, high=0.028)
    t10_slv = _hkr_sleeves(f'hkr_{sex}_corsair_body', p_attus_indigo, end='wrist')
    _pre_expand_trunk_for_sleeves(t10_coat, t10_slv)
    t10_pld = [_push_arm_out(pauldron(f'hkr_{sex}_corsair_pld_{s[0]}', s, p_whalebone), s, dr=0.010) for s in (L, R)]
    t10_gorg = _proud_shawl(f'hkr_{sex}_corsair_gorget', 0.120, p_whalebone, [t10_coat], drop=0.088, clearance=0.0102)
    t10_bal = _proud_crossed_sash(f'hkr_{sex}_corsair_baldric', p_abalone, [t10_coat, t10_gorg], width=0.062)
    t10_belt = _proud_belt(f'hkr_{sex}_corsair_belt', core.WAIST - 0.046, core.WAIST + 0.028, p_bronze, [t10_coat, t10_bal])
    t10_parts = [t10_coat, t10_col] + t10_slv + t10_pld + [t10_gorg, t10_bal, t10_belt] + _nephrite_pectoral(f'hkr_{sex}_corsair', [t10_coat, t10_gorg, t10_bal], core.CHEST + 0.035, radius=0.048, whale_fluke=True)
    entries.append(_hkr_assemble(f'hkr_{sex}_corsair_coat', 'Baleen-Nephrite Lamellar & Moreu-Orca Captain Coat', 'torso', t10_parts))
    entries.append(_hkr_assemble(f'hkr_{sex}_corsair_vambraces', 'Articulated Whalebone & Nephrite Captain Gauntlets', 'gloves',
                                 _hkr_sealed_gloves(f'hkr_{sex}_corsair_vambraces', p_whalebone, p_sealskin, knuckle_paint=p_nephrite_hi, ring_paint=p_bronze)))
    entries.append(_hkr_assemble(f'hkr_{sex}_corsair_breeches', 'Indigo Moreu-Orca & Sealskin Captain Breeches', 'legs',
                                 _hkr_trousers(f'hkr_{sex}_corsair_breeches', p_attus_indigo), legged=True))
    entries.append(_hkr_assemble(f'hkr_{sex}_corsair_boots', 'Whalebone-Cuffed & Bronze Pelagic Sea-Boots', 'feet',
                                 boots(f'hkr_{sex}_corsair_boots', p_basalt, p_tar_seal, top=0.46, cuff_paint=p_whalebone, ease_top=0.015)))
    pad10, pm10 = _dorsal_pad(f'hkr_{sex}_corsair_rig', p_sealskin, z_center=core.CHEST - 0.01, host_torso=[t10_coat, t10_gorg, t10_bal])
    comp_sz = (0.17, 0.065, 0.17)
    comp_c = _seat_blob_on_pad(pm10, comp_sz)
    comp10 = blob(f'hkr_{sex}_compass_case', comp_c, comp_sz, p_bronze, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    dial10 = rosette(f'hkr_{sex}_nephrite_dial', comp_c + BACK_DIR * 0.036, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.052, p_nephrite_hi, n=14, thick=0.010, rigid_joint='Spine2')
    hp_l = tube(f'hkr_{sex}_harpoon_shaft_L', [comp_c + np.array([-0.08, 0.010, -0.14]), comp_c + np.array([0.09, 0.014, 0.22])], 0.010, p_whalebone, n=8, rigid_joint='Spine2')
    hp_r = tube(f'hkr_{sex}_harpoon_shaft_R', [comp_c + np.array([0.08, 0.010, -0.14]), comp_c + np.array([-0.09, 0.014, 0.22])], 0.010, p_whalebone, n=8, rigid_joint='Spine2')
    entries.append(_hkr_assemble(f'hkr_{sex}_corsair_rig', 'Twin Toggle-Harpoon & Nephrite Horizon-Compass Rig', 'back',
                                 _mark_rigid_dorsal([pad10, comp10, dial10, hp_l, hp_r])))

    return entries


# ===========================================================================================================
# 5. LOCAL BOOT-SHAFT CONFORMITY PASS (`Gate 7` & `Gate 7B` CLEAN WITHOUT TOUCHING SHARED `kit.json`)
# ===========================================================================================================
def _write_glb_pos(glb_path, j_obj, raw_b, pos_acc_idx, P_f32):
    acc_m = j_obj['accessors'][pos_acc_idx]
    acc_m['min'] = [float(x) for x in P_f32.min(axis=0)]
    acc_m['max'] = [float(x) for x in P_f32.max(axis=0)]
    bv = j_obj['bufferViews'][acc_m['bufferView']]
    b_pos = np.ascontiguousarray(P_f32).tobytes()
    raw_b[bv['byteOffset']:bv['byteOffset'] + len(b_pos)] = b_pos
    js = json.dumps(j_obj, separators=(',', ':')).encode()
    js += b' ' * ((-len(js)) % 4)
    with open(glb_path, 'wb') as f:
        f.write(struct.pack('<III', 0x46546C67, 2, 28 + len(js) + len(raw_b)))
        f.write(struct.pack('<II', len(js), 0x4E4F534A) + js + struct.pack('<II', len(raw_b), 0x004E4942) + bytes(raw_b))


def _conform_local_manifest_glbs(kit_entries, peoples_entry):
    """Ensure closed boot shafts clear paired legged trousers by `+5..+18 mm` (`Gate 7` & `Gate 7B` 0.0mm poke)."""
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
                                    r_req = float(rl[sec].max()) + 0.0050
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
# 6. COMPLETE 10-TIER `hueru_kuran` PEOPLES ENTRY & MANIFEST VALIDATOR
# ===========================================================================================================
HUERU_KURAN_TIERS = [
    ['kelp_brine_gatherer',     0.18],
    ['kamleika_kayaker',        0.15],
    ['pelagic_harpooner',       0.13],
    ['nephrite_wire_sawyer',    0.11],
    ['blubber_tryworks_wright', 0.10],
    ['ukor_pass_trader',        0.10],
    ['prou_torre_marine',       0.11],
    ['chime_well_oracle',       0.06],
    ['whale_clan_matron',       0.06],
    ['pc_whalebone_corsair',    0.00],
]

HUERU_KURAN_TIER_LABELS = {
    'kelp_brine_gatherer':     'Marine-Terrace Kelp & Brine-Pan Worker',
    'kamleika_kayaker':        'Baidarka Seal-Hunter & Ghost-Tsunami Lookout',
    'pelagic_harpooner':       'Catamaran Leviathan-Whale Harpooner',
    'nephrite_wire_sawyer':    'Pendulum Wire-Saw Emerald-Nephrite Lapidary',
    'blubber_tryworks_wright': 'Whale-Rib Cise & Ambergris Try-Works Wright',
    'ukor_pass_trader':        'Ukor-Tera Pass & Farport Treaty Factor',
    'prou_torre_marine':       'Nuraghe Prou-Torre Baleen-Nephrite Guard',
    'chime_well_oracle':       'Santa Cristina Keyhole Drawdown & Tsunami Seer',
    'whale_clan_matron':       'Kopa-Hueru Long-Lodge Matron & Fleet Elder',
    'pc_whalebone_corsair':    'Crookshore Leviathan Harpoon-Captain (PC)',
}

_TIER_HOLDS = {
    'kamleika_kayaker':     {'R': 'msh_hueru_toggle_harpoon'},
    'pelagic_harpooner':    {'R': 'msh_hueru_toggle_harpoon'},
    'prou_torre_marine':    {'R': 'msh_hueru_whalebone_club', 'L': 'msh_hueru_nephrite_shield'},
    'whale_clan_matron':    {'R': 'msh_hueru_whalebone_club'},
    'pc_whalebone_corsair': {'R': 'msh_hueru_toggle_harpoon', 'L': 'msh_hueru_nephrite_shield'},
}

_TIER_SPECS = [
    # (tier_id, head, torso, gloves, legs, feet, back, region, covers_face, char_type)
    ('kelp_brine_gatherer',     'kelp_sunhat',       'kelp_attus',         'kelp_wraps',         'kelp_kilt',          'kelp_sandals',      'kelp_basket',    'crookshore', False, None),
    ('kamleika_kayaker',        'kamleika_hood',     'kamleika_parka',     'kamleika_mitts',     'kamleika_trousers',  'kamleika_boots',    'kamleika_float', 'crookshore', True,  None),
    ('pelagic_harpooner',       'whale_crest_helm',  'harpooner_cuirass',  'harpooner_bracers',  'harpooner_breeches', 'harpooner_boots',   'harpoon_tub',    'crookshore', False, None),
    ('nephrite_wire_sawyer',    'sawyer_matampus',   'sawyer_apron_coat',  'sawyer_cuffs',       'sawyer_trousers',    'sawyer_boots',      'nephrite_frame', 'crookshore', False, None),
    ('blubber_tryworks_wright', 'tryworks_cap',      'tryworks_coat',      'tryworks_cuffs',     'tryworks_trousers',  'tryworks_boots',    'tryworks_rack',  'crookshore', False, None),
    ('ukor_pass_trader',        'trader_cap',        'trader_coat',        'trader_cuffs',       'trader_trousers',    'trader_boots',      'treaty_chest',   'ukor_tera',  False, None),
    ('prou_torre_marine',       'marine_helm',       'marine_cuirass',     'marine_vambraces',   'marine_kilt',        'marine_boots',      'marine_buckler', 'crookshore', False, None),
    ('chime_well_oracle',       'oracle_crown',      'oracle_robe',        'oracle_cuffs',       'oracle_trousers',    'oracle_sandals',    'chime_frame',    'crookshore', False, None),
    ('whale_clan_matron',       'matron_crown',      'matron_robe',        'matron_cuffs',       'matron_trousers',    'matron_boots',      'matron_mantle',  'kopa_hueru', False, None),
    ('pc_whalebone_corsair',    'corsair_helm',      'corsair_coat',       'corsair_vambraces',  'corsair_breeches',   'corsair_boots',     'corsair_rig',    'crookshore', False, 'pc'),
]


def _hueru_outfits_for_sex(sex):
    out = {}
    for tid, h_s, t_s, g_s, l_s, f_s, b_s, reg, cov_f, ctype in _TIER_SPECS:
        d = {
            'head': f'hkr_{sex}_{h_s}',
            'torso': f'hkr_{sex}_{t_s}',
            'gloves': f'hkr_{sex}_{g_s}',
            'legs': f'hkr_{sex}_{l_s}',
            'feet': f'hkr_{sex}_{f_s}',
            'back': f'hkr_{sex}_{b_s}',
            'region': reg,
        }
        if cov_f:
            d['beard'] = None
        if ctype:
            d['type'] = ctype
        if tid in _TIER_HOLDS:
            d['hold'] = dict(_TIER_HOLDS[tid])
        out[tid] = d
    return out


def build_hueru_kuran_peoples_entry():
    return {
        'id': 'hueru_kuran',
        'name': 'Hueru-Kuran (Crookshore Whale-Clans)',
        'note': (
            'Western maritime branch of the Utari-Kuran complex descended from the shattered Veiled-Mountain '
            'arcology Kanopi across Crookshore\'s four drowned basalt ejecta calderas (Kopa-Hueru, Kaskedi-Kuran, '
            'Ukor-Tera; 18,000 souls; LORE.md S6.25, kits/hueru-kuran/PLAN.md): 65% Jomon/Ainu + 25% Maritime PNW '
            '+ 10% Sardinian Cyclopean Basalt & Sawn Emerald-Nephrite. Oiled gutskin kamleika sea-parkas, indigo '
            'elm-bark attus with white moreu wave-and-orca borders, baleen-nephrite lamellar, Jomon kaen-doki '
            'flame-crowns, and wide-open emerald-nephrite & nacre eyes watching the horizon for Ghost Tsunamis '
            '(10 tiers at 100% M+F parity; tools/garments/cultures/hueru_kuran.py).'
        ),
        'ancestry': {
            'african': [0.02, 0.10],
            'asian': [0.55, 0.80],
            'caucasian': [0.15, 0.38],
        },
        'skin': ['#d6b395', '#c59d7c', '#b08664', '#986e4f'],
        'hair': ['#0e0c0b', '#1a1512', '#261e18', '#33271f'],
        'eyes': ['#2b1e14', '#3b2a1c', '#4a3824', '#2c4036'],
        'grey': 0.50,
        'beard': 0.45,
        'morph': {
            'weight': [0.05, 0.45],
            'muscle': [0.15, 0.60],
            'cheek-bones-decr-incr': [0.10, 0.55],
        },
        'styles': {
            'male': [
                'long01', 'ponytail01', 'braid01', 'culturalibre_hair_02',
                'punkduck_alpha7_long', 'fourstrandbraid',
            ],
            'female': [
                'long01', 'braid01', 'elvs_double_mh_braid', 'o4saken_long01',
                'fourstrandbraid', 'elvs_braid_bun',
            ],
        },
        'tiers': HUERU_KURAN_TIERS,
        'tier_shares': HUERU_KURAN_TIERS,
        'tier_labels': HUERU_KURAN_TIER_LABELS,
        'outfits': {
            'male': _hueru_outfits_for_sex('m'),
            'female': _hueru_outfits_for_sex('f'),
        },
    }


def build_hueru_kuran_kit():
    entries = []
    with hueru_motif_scope():
        for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
            set_body(body_id)
            entries.extend(_build_all_tiers_for_sex(sex))
    return entries


build_hueru_kuran_wardrobe = build_hueru_kuran_kit


def _validate_manifest(kit_entries, peoples_entry):
    share_sum = sum(sh for _, sh in peoples_entry['tiers'])
    assert abs(share_sum - 1.0) < 1e-9, f'Hueru-Kuran shares sum to {share_sum}, expected 1.000'
    assert len(kit_entries) == 120, f'Expected 120 pieces (60 M + 60 F), got {len(kit_entries)}'
    by_body_id = {}
    for ent in kit_entries:
        b_id, gid = ent.get('_body'), ent.get('id')
        assert b_id in ('mpfb_male', 'mpfb_female'), f'Invalid _body on {gid}: {b_id}'
        assert gid.startswith('hkr_'), f'Piece {gid} must start with hkr_'
        assert ent.get('culture') == 'hueru_kuran', f'Unexpected culture on {gid}'
        assert ent.get('made_by') == 'garments', f'Missing made_by=garments on {gid}'
        key = (b_id, gid)
        assert key not in by_body_id, f'Duplicate entry {key}'
        by_body_id[key] = ent
        glb_p = ROOT / ent['glb']
        morph_p = glb_p.with_suffix('.morph.bin')
        assert glb_p.exists() and glb_p.stat().st_size > 500, f'Missing GLB {glb_p}'
        assert morph_p.exists() and morph_p.stat().st_size > 64, f'Missing morph.bin {morph_p}'

    for sex_k, b_id in (('male', 'mpfb_male'), ('female', 'mpfb_female')):
        assert len(peoples_entry['outfits'][sex_k]) == 10
        for tid, of in peoples_entry['outfits'][sex_k].items():
            for sl in ('head', 'torso', 'gloves', 'legs', 'feet', 'back'):
                pid = of[sl]
                assert (b_id, pid) in by_body_id, f'Missing {b_id} piece {pid} in {tid}.{sl}'
                assert by_body_id[(b_id, pid)]['slot'] == sl


def main():
    t0 = time.perf_counter()
    kit_entries = build_hueru_kuran_kit()
    peoples_entry = build_hueru_kuran_peoples_entry()
    _conform_local_manifest_glbs(kit_entries, peoples_entry)
    _validate_manifest(kit_entries, peoples_entry)

    manifest_path = CULTURES_DIR / 'hueru_kuran_manifest.json'
    manifest_path.write_text(json.dumps({
        'culture': 'hueru_kuran',
        'total_pieces': len(kit_entries),
        'kit_entries': kit_entries,
        'peoples_entry': peoples_entry,
    }, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = sum(1 for e in kit_entries if e['_body'] == 'mpfb_male')
    n_f = sum(1 for e in kit_entries if e['_body'] == 'mpfb_female')
    print(f'Successfully built {len(kit_entries)} Hueru-Kuran pieces ({n_m} male, {n_f} female) across 10 tiers in {dt:.2f}s.')
    print(f'Saved manifest -> {manifest_path}')


if __name__ == '__main__':
    main()
