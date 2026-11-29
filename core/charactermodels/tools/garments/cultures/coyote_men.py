"""The Coyote Men Wardrobe Kit (`coyote_men` — Complete 12-Tier M+F Outlands Therian Wardrobe).

Grounded in `LORE.md` (§6.18, §10), `PROPOSAL-COYOTE-OUTLANDS.md` (§2.1), `biomes/outlands/PLAN.md` (§6),
and `kits/coyote/PLAN.md` (§1, §8, §12). Builds 144 procedural garments (`72` `mpfb_male` `coy_m_*` +
`72` `mpfb_female` `coy_f_*`) across all 12 canonical tiers of the Five *Hum*-Speaking Nations
(*Ham-Hau*, *Tong-Hau*, *Si-Hau*, *Kam-Hau*, *Lok-Hau*), Tierhound Gate-Wardens, *Hum* Contour-Singers,
and the Five-Fires Council Warleader (Coyote King):

  1. `ham_valley_kilim_weaver`      (`0.13`) — Ham-Hau Valley Nation kilim poncho, split kilt, loom batten
  2. `tong_sunrise_antelope_runner` (`0.12`) — Tong-Hau Sunrise Nation pronghorn harness (`open_torso`), ostrich bustle
  3. `si_sunset_canyon_tracker`     (`0.11`) — Si-Hau Sunset Nation canyon serape (`open_torso`), tracker split-kilt, clay gourd
  4. `kam_peak_bronze_delver`       (`0.10`) — Kam-Hau Peak Nation bronze-plate miner jerkin, ore hod
  5. `turquoise_mosaic_trader`      (`0.09`) — Outlands turquoise-and-jasper mosaic gorget & kilim coat
  6. `mesa_potter_mason`            (`0.08`) — cyContour bone-plaque wrap (`open_torso`), netted painted olla
  7. `prairie_lance_skirmisher`     (`0.10`) — Brine-quilted agave ichcahuipilli & twin ostrich standards
  8. `impactite_glass_duelist`      (`0.07`) — Black crater-impactite & red-jasper studded war-brigandine
  9. `lok_tierhound_gate_warden`    (`0.08`) — Lok-Hau Tierhound ear-notched bronze casquetel & scale cuirass
 10. `outlands_rifle_scout`         (`0.05`) — Si-Hau cartridge-bandolier serape, fringed canyon kilt, powder horn
 11. `hum_contour_singer_priest`    (`0.04`) — Sacred Hum cantor (SOLE tier permitted barred roadrunner feathers!)
 12. `five_fires_council_warleader` (`0.03`) — Coyote King / Five-Fires Warleader (bronze/turquoise crown & great ostrich crest)

Strict Therian & Cultural Taboo Invariants Enforced:
  - Every `slot == 'head'` entry sets `entry['fits_beast'] = True`, `covers_face = False`, `covers_hair = True`,
    raycast outside BOTH `base.glb` and `mod_head_coyote.glb` with open snout/muzzle and deep lateral ear cutouts.
  - Every bare-chested `torso` harness (`02, 03, 06`) emits `entry['open_torso'] = True` and omits `'Human.nipple'`
    from `hide_parts` (zero see-through nipple holes).
  - Zero gold / brass / yellow feathers anywhere (`no-golden-feathers` taboo): warriors wear black-and-white
    ostrich plumes; barred brown-and-white roadrunner feathers appear ONLY on `hum_contour_singer_priest`.
  - Diné / Mesoamerican full front-and-hip split kilts (`arc = (0.26*pi, 1.74*pi)`, `cols = 56`, `z_top = WAIST + 0.018`)
    + proud central breechclout aprons + sacral-arched belts leaving a ~95° open rear sacral port for `mod_tail_coyote`.
  - Digitigrade `mod_legs_coyote` safety: all `legs` kilts are `loose: True` (`legged=False`) and all `feet` items
    keep `hides == 4 <= 40` without enclosing digitigrade paws.

Run standalone in manifest-only mode (does NOT edit shared kit.json or peoples.json):
    py -3 -u tools/garments/cultures/coyote_men.py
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
ROOT = CULTURES_DIR.parents[2]  # core/charactermodels
REPO_ROOT = ROOT.parent.parent
if str(ROOT / 'tools') not in sys.path:
    sys.path.insert(0, str(ROOT / 'tools'))

import arms2
import glbio
from garments import core
from garments import paint as paint_mod
from garments.core import (
    Part, J, L, R, FRONT, FastBVH, set_body, spine_at, first_hit, head_frame,
    chest_front, assemble_garment,
)
from garments.paint import P, B, PN, C
from garments.types.torso import (
    torso_tube, stand_collar, collar_disc, cape, band, pauldron,
)
from garments.types.limbs import sleeve, limb_tube
from garments.types.headgear import crest, fan, horn
from garments.types.accoutrements import blob, tube, rosette

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# 1. CANONICAL OUTLANDS COYOTE PALETTE (`coy_*` linear RGB — STRICTLY ZERO GOLD!) & MOTIFS
# ===========================================================================================================
COY_COLORS = {
    'coy_turq':        (0.023, 0.349, 0.293),  # Outlands turquoise (#2E9E92)
    'coy_jasper':      (0.349, 0.029, 0.013),  # Cabochon red jasper (#9E3324)
    'coy_impactite':   (0.010, 0.011, 0.015),  # Vitreous black crater-impactite glass (#1C1E22)
    'coy_agave':       (0.587, 0.524, 0.349),  # Spun agave & desert cotton (#C8BE9E)
    'coy_cotton_wht':  (0.865, 0.840, 0.775),  # Bleached sanctuary desert cotton
    'coy_cochineal':   (0.276, 0.007, 0.021),  # Prickly-pear cochineal crimson (#8E1B2C)
    'coy_indigo':      (0.018, 0.036, 0.115),  # Deep canyon indigo
    'coy_bronze':      (0.485, 0.235, 0.095),  # Reddish cast Outlands Cu-Sn bronze (zero yellow gold!)
    'coy_verdigris':   (0.115, 0.385, 0.285),  # Malachite & verdigris bronze patina
    'coy_silver':      (0.740, 0.755, 0.780),  # Cupelled silver
    'coy_buckskin':    (0.520, 0.355, 0.195),  # Smoke-tanned pronghorn buckskin
    'coy_rawhide':     (0.365, 0.225, 0.120),  # Brine-hardened buffalo rawhide
    'coy_soot_hide':   (0.080, 0.062, 0.050),  # Soot-darkened Kam-Hau miner buffalo hide
    'coy_ochre_red':   (0.440, 0.115, 0.048),  # Si-Hau Sunset canyon red-ochre
    'coy_bone':        (0.855, 0.820, 0.735),  # Incised cyContour bone & chalk-white ostrich plume
    'coy_ostrich_blk': (0.020, 0.020, 0.024),  # Glossy black ostrich plume
    'coy_runner_umb':  (0.195, 0.125, 0.078),  # Priest-only barred roadrunner umber
    'coy_mesquite':    (0.245, 0.135, 0.075),  # Fire-hardened mesquite wood
}

_PAT_DIR = REPO_ROOT / 'core' / 'materials' / 'patterns'
_COY_TEX_PATHS = {
    'kilim':           _PAT_DIR / 'coyote' / 'kilim' / 'albedo.jpg',
    'frieze':          _PAT_DIR / 'coyote' / 'frieze' / 'albedo.jpg',
    'turq_mosaic':     _PAT_DIR / 'coyote' / 'turquoise-mosaic' / 'albedo.jpg',
    'runner_weave':    _PAT_DIR / 'coyote' / 'turquoise-runner-weave' / 'albedo.jpg',
    'jasper_brig':     _PAT_DIR / 'coyote' / 'impactite-jasper-brigandine' / 'albedo.jpg',
    'roadrunner_band': _PAT_DIR / 'coyote' / 'runner-feather-band' / 'albedo.jpg',
    'hum_carving':     _PAT_DIR / 'korona' / 'hum-carving' / 'albedo.jpg',
    'hum_pitcher':     _PAT_DIR / 'korona' / 'hum-contour-pitcher' / 'albedo.jpg',
}
_COY_TEX_CACHE = {}
_COY_HEAD_BVH_CACHE = {}
_COY_LEGS_PTS_CACHE = {}

COY_CUSTOM_MOTIFS = {
    'coy_step_kilim',
    'coy_lightning_step',
    'coy_turq_mosaic',
    'coy_bronze_frieze',
    'coy_hum_contour',
    'coy_jasper_brigandine',
    'coy_bronze_scale',
    'coy_ostrich_plume',
    'coy_priest_roadrunner',
}


def _load_coy_tex(key, W, H, fg, bg, blend=0.30):
    if key not in _COY_TEX_CACHE:
        arr = None
        p = _COY_TEX_PATHS.get(key)
        if p is not None:
            rp = paint_mod._resolve_lfs(p)
            if rp.exists() and rp.stat().st_size > 500:
                try:
                    px = np.asarray(Image.open(rp).convert('RGB'), dtype=np.float32) / 255.0
                    arr = np.power(np.clip(px, 0.0, 1.0), 2.2)
                except Exception:
                    arr = None
        _COY_TEX_CACHE[key] = arr
    src = _COY_TEX_CACHE[key]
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


def _coy_custom_motif(style, w, h, fg, bg, aspect=1.0):
    base = style.split(':')[0]
    H, W = max(int(h), 1), max(int(w), 1)
    img = np.empty((H, W, 3), dtype=np.float64)
    img[:] = bg
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / W
    v = (yy + 0.5) / H
    fg_a = np.asarray(fg, dtype=np.float64)
    bg_a = np.asarray(bg, dtype=np.float64)

    if base == 'coy_step_kilim':
        # Ancestral Puebloan / Ham-Hau 4-step mesa terrace kilim (cochineal, turquoise, indigo, agave — zero gold)
        nx = max(3.0, round(6.0 * max(aspect, 0.5)))
        gu = np.abs(((u * nx) % 1.0 - 0.5) * 2.0)
        gv = np.abs(((v * 2.0) % 1.0 - 0.5) * 2.0)
        step = np.floor(gu * 4.0) / 4.0
        terrace = gv < (0.85 - 0.65 * step)
        inner = gv < (0.52 - 0.55 * step)
        img[terrace] = fg_a
        img[inner] = C['coy_turq']
        tex = _load_coy_tex('kilim', W, H, fg_a, bg_a, blend=0.30)
        img = 0.45 * img + 0.55 * tex

    elif base == 'coy_lightning_step':
        # Tong-Hau Sunrise forked canyon-lightning & stepped mesa terrace
        nx = max(4.0, round(8.0 * max(aspect, 0.5)))
        zig = np.abs(((u * nx + 0.55 * v * 3.0) % 1.0 - 0.5) * 2.0)
        bolt = zig < 0.24
        turq_edge = (zig >= 0.24) & (zig < 0.36)
        img[bolt] = fg_a
        img[turq_edge] = C['coy_turq']
        tex = _load_coy_tex('runner_weave', W, H, fg_a, bg_a, blend=0.34)
        img = 0.52 * img + 0.48 * tex

    elif base == 'coy_turq_mosaic':
        tex = _load_coy_tex('turq_mosaic', W, H, fg_a, bg_a, blend=0.25)
        nx = max(6.0, round(12.0 * max(aspect, 0.5)))
        ny = max(4.0, round(8.0 / max(aspect, 0.5)))
        gu = ((u * nx) % 1.0)
        gv = ((v * ny) % 1.0)
        grout = (gu < 0.10) | (gv < 0.12)
        jasper_cell = ((np.floor(u * nx).astype(int) + np.floor(v * ny).astype(int)) % 5) == 0
        img[:] = tex
        img[jasper_cell & (~grout)] = C['coy_jasper']
        img[grout] = C['coy_impactite']

    elif base == 'coy_bronze_frieze':
        img[:] = _load_coy_tex('frieze', W, H, fg_a, bg_a, blend=0.32)
        rim = (v < 0.10) | (v > 0.90)
        img[rim] = C['coy_verdigris']

    elif base == 'coy_hum_contour':
        # Carved cyContour wave-lines (tongues-of-krator Hum contour script)
        tex = _load_coy_tex('hum_carving', W, H, fg_a, bg_a, blend=0.34)
        wave1 = np.abs(((v * 4.0 + 0.22 * np.sin(u * 2.0 * math.pi * 5.0)) % 1.0) - 0.5) < 0.12
        img[:] = tex
        img[wave1] = fg_a

    elif base == 'coy_jasper_brigandine':
        tex = _load_coy_tex('jasper_brig', W, H, fg_a, bg_a, blend=0.26)
        nx = max(5.0, round(10.0 * max(aspect, 0.5)))
        ny = max(5.0, round(10.0 / max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = ((v * ny) % 1.0 - 0.5) * 2.0
        disc = np.hypot(gu, gv) < 0.52
        jasp = np.hypot(gu, gv) < 0.20
        img[:] = tex
        img[disc] = C['coy_impactite']
        img[jasp] = C['coy_jasper']

    elif base == 'coy_bronze_scale':
        # Cast Outlands reddish bronze & green verdigris overlapping scales (zero gold)
        nx = max(6.0, round(12.0 * max(aspect, 0.5)))
        ny = max(5.0, round(10.0 / max(aspect, 0.5)))
        ri = np.floor(v * ny).astype(int)
        ci = np.floor(u * nx + 0.5 * (ri % 2)).astype(int)
        gu = ((u * nx + 0.5 * (ri % 2)) % 1.0 - 0.5) * 2.0
        gv = (v * ny) % 1.0
        arc = np.hypot(gu * 0.92, (gv - 0.35) * 1.25)
        is_verd = ((ri + ci) % 4) == 0
        base_c = np.where(is_verd[..., None], np.asarray(C['coy_verdigris']), bg_a)
        rim = (arc > 0.68) & (arc < 0.86) & (gv > 0.24)
        img[:] = base_c * (0.80 + 0.24 * (1.0 - np.abs(gu)))[:, :, None]
        img[rim] = C['coy_soot_hide']

    elif base == 'coy_ostrich_plume':
        # Taboo-safe black-and-white warrior ostrich plumage (ZERO yellow/gold!)
        barb = 0.85 + 0.15 * np.sin((v * 28.0 - np.abs(u - 0.5) * 14.0) * math.pi)
        tip_blk = v < 0.42
        shaft = np.abs(u - 0.5) < 0.045
        c_pl = np.where(tip_blk[..., None], np.asarray(C['coy_ostrich_blk']), np.asarray(C['coy_bone']))
        img[:] = c_pl * barb[:, :, None]
        img[shaft] = C['coy_bone']

    elif base == 'coy_priest_roadrunner':
        # SOLE priest motif (`hum_contour_singer_priest`): barred dark-umber & chalk-white roadrunner feathers
        tex = _load_coy_tex('roadrunner_band', W, H, C['coy_bone'], C['coy_runner_umb'], blend=0.22)
        bars = (((v * 9.0) % 1.0) < 0.45)
        proc = np.where(bars[..., None], np.asarray(C['coy_bone']), np.asarray(C['coy_runner_umb']))
        img[:] = 0.35 * proc + 0.65 * tex

    return np.clip(img, 0.0, 1.0)


@contextmanager
def coyote_motif_scope():
    orig_motif = paint_mod.motif
    added = []
    for k, val in COY_COLORS.items():
        if k not in C:
            C[k] = val
            added.append(k)

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(':')[0] if isinstance(style, str) else ''
        if base in COY_CUSTOM_MOTIFS:
            return _coy_custom_motif(style, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        for k in added:
            C.pop(k, None)


def _coy_assemble(gid, label, slot, parts, open_torso=False, legged=False):
    """Compile a Coyote Men piece and enforce `fits_beast=True` on `head` and `open_torso=True` on bare-chested torsos."""
    is_head = (slot == 'head')
    ent = assemble_garment(
        gid, label, slot, 'coyote_men', parts,
        covers_hair=is_head,
        covers_face=False,
        open_torso=open_torso,
        legged=legged,
    )
    if is_head:
        ent['fits_beast'] = True
    if slot == 'torso' and open_torso:
        ent['open_torso'] = True
        if 'hide_parts' in ent:
            ent['hide_parts'] = [hp for hp in ent['hide_parts'] if hp != 'Human.nipple']
            if not ent['hide_parts']:
                ent.pop('hide_parts', None)
    return ent


# ===========================================================================================================
# 2. THERIAN MOD BVH CACHES & LAYER-SAFE GEOMETRY PRIMITIVES (`mod_head_coyote`, `mod_tail_coyote`, `mod_legs_coyote`)
# ===========================================================================================================
def _get_coyote_head_bvh(body_id: str) -> FastBVH:
    """Load `mod_head_coyote.glb` cranium (`Mod.coyote_head`, excluding upright ears & eyes) as a FastBVH."""
    if body_id in _COY_HEAD_BVH_CACHE:
        return _COY_HEAD_BVH_CACHE[body_id]
    glb_p = ROOT / 'pieces' / body_id / 'mod_head_coyote.glb'
    j, buf = glbio.read_glb(glb_p.read_bytes())
    pts, tris = [], []
    voff = 0
    for m in j['meshes']:
        for pr in m['primitives']:
            if 'POSITION' not in pr['attributes'] or 'indices' not in pr:
                continue
            mat_nm = (j['materials'][pr['material']].get('name', '') if 'material' in pr else '').lower()
            if any(skip in mat_nm for skip in ('ears', 'eyes', 'lids', 'nose')):
                continue
            P_bl = arms2.from_gl(glbio.accessor(j, buf, pr['attributes']['POSITION']))
            T_arr = glbio.accessor(j, buf, pr['indices']).reshape(-1, 3)
            pts.append(P_bl)
            tris.append(T_arr + voff)
            voff += len(P_bl)
    bvh = FastBVH(np.vstack(pts), np.vstack(tris))
    _COY_HEAD_BVH_CACHE[body_id] = bvh
    return bvh


def _get_coyote_thigh_pts(body_id: str) -> np.ndarray:
    """Load `mod_legs_coyote.glb` upper/mid-thigh vertices (`z >= KNEE + 0.04`) in Blender coordinates."""
    if body_id in _COY_LEGS_PTS_CACHE:
        return _COY_LEGS_PTS_CACHE[body_id]
    glb_p = ROOT / 'pieces' / body_id / 'mod_legs_coyote.glb'
    j, buf = glbio.read_glb(glb_p.read_bytes())
    chunks = []
    for m in j['meshes']:
        for pr in m['primitives']:
            if 'POSITION' not in pr['attributes']:
                continue
            mat_nm = (j['materials'][pr['material']].get('name', '') if 'material' in pr else '').lower()
            if 'claws' in mat_nm:
                continue
            P_bl = arms2.from_gl(glbio.accessor(j, buf, pr['attributes']['POSITION']))
            chunks.append(P_bl[P_bl[:, 2] >= core.KNEE + 0.04])
    arr = np.vstack(chunks) if chunks else np.zeros((0, 3), dtype=np.float64)
    _COY_LEGS_PTS_CACHE[body_id] = arr
    return arr


def _anchor_on_part(host_part, target_pt, sink=0.002):
    """Snap to the nearest vertex on `host_part` and sink `sink` metres inward along outward radial normal."""
    if isinstance(host_part, (list, tuple)):
        P_flat = np.vstack([hp.P.reshape(-1, 3) for hp in host_part if hp is not None and getattr(hp, 'P', None) is not None])
    else:
        P_flat = host_part.P.reshape(-1, 3)
    tgt = np.asarray(target_pt, dtype=np.float64)
    idx = int(np.argmin(np.linalg.norm(P_flat - tgt[None, :], axis=1)))
    p = P_flat[idx].copy()
    c_ref = spine_at(min(max(float(p[2]), core.CROTCH), core.TOP)) if p[2] < core.NECK[2] + 0.02 else core.HEAD
    nrm = np.array([p[0] - c_ref[0], p[1] - c_ref[1], 0.0], dtype=np.float64)
    L_n = float(np.linalg.norm(nrm))
    nrm = (nrm / L_n) if L_n > 1e-5 else FRONT.copy()
    return p - nrm * float(sink), nrm


def _dense_surface_pts(host_parts):
    """Subdivided vertex + edge + face-interior point cloud across host `Part` grids."""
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
    """Dense subdivided bare-body trunk surface points for waist/chest clearance checks."""
    CO = core.CO
    TRIS = core.BT
    v_mask = (~core.ARM) & (CO[:, 2] >= core.WAIST - 0.12) & (CO[:, 2] <= core.TOP + 0.05) & (np.abs(CO[:, 0]) <= 0.24)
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


def _coyote_brow_circlet(name, paint, f0=0.64, f1=0.73, ease=0.007, flare=0.003):
    """Beast-fitted brow fillet/crown ring conformed outside BOTH `base.glb` and `mod_head_coyote.glb`:
    - Open front brow `f >= 0.64` (clears canine muzzle & eyeline sightline `Gate 2E`).
    - Dips smoothly below lateral coyote ear bases (`an` near +-125 deg) so upright ears stand 100% free!
    - Sweeps around rear occiput (`f_bot = 0.34`) for secure occipital seating."""
    a, b, up, bk, left = head_frame()
    coy_bvh = _get_coyote_head_bvh(core.BODY_ID)
    is_f_b = (core.BODY_ID == 'mpfb_female')
    rows, n = 7, 40
    angs = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angs]
    e_coy = max(float(ease), 0.006)
    f_ear_cap = 0.60 if is_f_b else 0.69

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for j, (an, d) in enumerate(zip(angs, ds)):
        # Coyote ears sit around an = +-2.18 rad (+-125 deg); front is pi, back is 0
        ear_l = math.exp(-((math.atan2(math.sin(an - 2.18), math.cos(an - 2.18)) / 0.52) ** 2))
        ear_r = math.exp(-((math.atan2(math.sin(an + 2.18), math.cos(an + 2.18)) / 0.52) ** 2))
        ear_w = min(1.0, ear_l + ear_r)
        back_w = max(0.0, math.cos(an)) ** 1.6

        fb_j = float(f0) - 0.24 * back_w - (0.06 if is_f_b else 0.03) * ear_w
        ft_j = float(f1) - 0.04 * back_w
        ft_j = (1.0 - ear_w) * ft_j + ear_w * min(ft_j, f_ear_cap)
        fb_j = min(fb_j, ft_j - 0.065)

        for i in range(rows):
            u = i / float(rows - 1)  # 0 at top, 1 at bottom
            f_ij = ft_j + (fb_j - ft_j) * u
            c_ij = a + (b - a) * f_ij
            c_ray = a + (b - a) * min(max(f_ij, 0.36), 0.86)
            h_hum = first_hit(c_ray, d) or 0.092
            h_coy = coy_bvh.ray_cast(c_ray, d, maxd=0.26)
            r_base = max(float(h_hum) + 0.008, (float(h_coy) + e_coy) if h_coy is not None else 0.0)
            r_ij = min(r_base, float(h_hum) + 0.023) + float(flare) * (1.0 - u)
            Q[i, j] = c_ij + d * r_ij
    for _ in range(2):
        Q = 0.54 * Q + 0.23 * (np.roll(Q, 1, axis=1) + np.roll(Q, -1, axis=1))
    return Part(name, Q, True, ['top'] + ['body'] * (rows - 2) + ['bottom'], paint, rigid_joint='Head')


def _coyote_sun_brim(name, host_band, width, paint, droop=0.014):
    """Ear-notched sun-brim anchored directly onto `host_band`'s lower rim (`0.0 mm` float gap, 100% ear-clear)."""
    a, b, up, bk, left = head_frame()
    base_ring = host_band.P[-2].copy()
    n = base_ring.shape[0]
    rows = 5
    angs = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for j, an in enumerate(angs):
        d = bk * math.cos(an) + left * math.sin(an)
        # Taper brim width smoothly around lateral coyote ears (`an ~ +-2.18 rad`) so ears never touch brim
        ear_l = math.exp(-((math.atan2(math.sin(an - 2.18), math.cos(an - 2.18)) / 0.48) ** 2))
        ear_r = math.exp(-((math.atan2(math.sin(an + 2.18), math.cos(an + 2.18)) / 0.48) ** 2))
        w_eff = float(width) * (1.0 - 0.62 * min(1.0, ear_l + ear_r))
        p_in = base_ring[j] - d * 0.002
        for i in range(rows):
            u = i / float(rows - 1)
            Q[i, j] = p_in + d * (w_eff * u) - up * (float(droop) * (u ** 1.4))
    return Part(name, Q, True, ['body'] * (rows - 1) + ['bottom'], paint, rigid_joint='Head')


def _coyote_ear_notched_casque(name, paint, ease=0.008, rows=11, n=44):
    """Sculpted Outlands bronze/impactite war-casquetel for `mod_head_coyote`:
    - Open front brow at `f >= 0.64` (100% open snout & eyeline sightline).
    - Deep lateral ear-arch cutouts (`an ~ +-125 deg`) so both Male & Female coyote ears stand completely free!
    - Central sagittal ridge (`f_top = 0.96` between ears) + occipital neck-guard (`f_bot = 0.28` at nape)."""
    a, b, up, bk, left = head_frame()
    coy_bvh = _get_coyote_head_bvh(core.BODY_ID)
    is_f_b = (core.BODY_ID == 'mpfb_female')
    angs = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angs]
    e_coy = max(float(ease), 0.007)
    f_ear_notch = 0.56 if is_f_b else 0.68
    ear_sig = 0.58 if is_f_b else 0.50

    f_bot = np.zeros(n, dtype=np.float64)
    f_top = np.zeros(n, dtype=np.float64)
    for j, an in enumerate(angs):
        front_w = 0.5 + 0.5 * math.cos(an - math.pi)
        ear_l = math.exp(-((math.atan2(math.sin(an - 2.18), math.cos(an - 2.18)) / ear_sig) ** 2))
        ear_r = math.exp(-((math.atan2(math.sin(an + 2.18), math.cos(an + 2.18)) / ear_sig) ** 2))
        ear_w = min(1.0, ear_l + ear_r)
        f_top[j] = (1.0 - ear_w) * 0.95 + ear_w * f_ear_notch
        fb_raw = 0.30 + 0.35 * (front_w ** 0.85) - (0.07 if is_f_b else 0.02) * ear_w
        f_bot[j] = min(fb_raw, f_top[j] - 0.060)

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u = i / float(rows - 1)  # 0 at top ridge, 1 at bottom rim
        for j, d in enumerate(ds):
            f_ij = f_top[j] + (f_bot[j] - f_top[j]) * u
            c_ij = a + (b - a) * f_ij
            c_ray = a + (b - a) * min(max(f_ij, 0.34), 0.88)
            h_hum = first_hit(c_ray, d) or 0.094
            h_coy = coy_bvh.ray_cast(c_ray, d, maxd=0.26)
            r_base = max(float(h_hum) + 0.009, (float(h_coy) + e_coy) if h_coy is not None else 0.0)
            r_ij = min(r_base, float(h_hum) + 0.024)
            Q[i, j] = c_ij + d * r_ij
    return Part(name, Q, True, ['top'] + ['body'] * (rows - 2) + ['bottom'], paint, rigid_joint='Head')


def _sagittal_plume(gid, host_head, paint_plume, height=0.14, tilt_bk=0.05):
    """Rear/midline plume mounted at `x=0` between & behind the upright coyote ears (sunk 3mm into `host_head`)."""
    a, b, up, bk, _ = head_frame()
    p0, _ = _anchor_on_part(host_head, a + (b - a) * 0.70 + bk * 0.11, sink=0.003)
    p1 = p0 + up * (height * 0.55) + bk * (tilt_bk * 0.5)
    p2 = p0 + up * height + bk * tilt_bk
    return horn(f'{gid}_plume', [p0, p1, p2], 0.018, 0.005, paint_plume, n=10, rows=7, rigid_joint='Head')


def _coyote_tunic(gid, paint, collar_paint=None, ease=0.024):
    """Single-wall closed Outlands tunic/cuirass/jerkin:
    - Extends down to `WAIST - 0.056` across the front & lateral hips (`7.4 cm` vertical overlap with `legs` kilt!).
    - Smooth rear sacral arch (`WAIST - 0.003` at `an = 0`) so `mod_tail_coyote` exits cleanly without touching the hem!
    - Paired `stand_collar` (`TOP + 0.014`) for clean neck/clavicle coverage."""
    trunk = torso_tube(f'{gid}_trunk', core.TOP - 0.004, core.WAIST - 0.056, ease, paint, n=48, rows=16)
    R_t, C_t = trunk.P.shape[:2]
    angs = np.linspace(0.0, 2.0 * math.pi, C_t, endpoint=False)
    for r_i in range(R_t):
        for c_i, an in enumerate(angs):
            pz = float(trunk.P[r_i, c_i, 2])
            if pz < core.WAIST - 0.003:
                # an = 0 is posterior +Y sacrum; smoothly compress lower rear rows above `mod_tail_coyote` root
                sac_w = max(0.0, math.cos(an)) ** 3.6
                if sac_w > 1e-4:
                    trunk.P[r_i, c_i, 2] = pz + ((core.WAIST - 0.003) - pz) * sac_w
    col = stand_collar(gid, collar_paint or paint, high=0.016)
    return trunk, col


def _coyote_sleeves(gid, paint, end='elbow', ease=0.015, ease_end=0.009):
    """Tapered 24-col sleeves stopping cleanly above forearm bracers (`0` sleeve-in-bracer bleed)."""
    out = []
    for s in (L, R):
        a_j, e_j, h_j = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
        if end == 'elbow':
            path = [a_j, a_j + (e_j - a_j) * 0.84]
        elif end == 'wrist':
            path = [a_j, e_j, e_j + (h_j - e_j) * 0.86]
        else:
            path = [a_j, a_j + (e_j - a_j) * float(end)]
        out.append(limb_tube(
            f'{gid}_sleeve_{s[0]}', None, None, ease, paint, n=24, rows=10,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.130, role='sleeve', side=s[0],
        ))
    return out


def _proud_coyote_collar(name, width, paint, host_parts, drop=0.098, clearance=0.0102):
    """54-col proud turquoise-mosaic / kilim collar-shawl (`role='band'`, `.no_conform=True`):
    - Uses `role='band'` (1:1 clavicle/shoulder skinning, NEVER `Neck`-diving `role='collar'`!).
    - Clamped strictly medial to glenohumeral joint (`|x| <= |J('LeftArm')[0]| - 0.006`).
    - Steps +10.2..+12.2 mm proud of `host_parts` & female bust across all rows/columns."""
    sh = collar_disc(name, min(float(width), 0.125), paint, drop=min(float(drop), 0.102),
                     rows=10, n=54, scallop=0.03, ease=0.023)
    sh.P[0, :, 2] += 0.006
    sh.P[1, :, 2] += 0.003
    R_s, C_s = sh.P.shape[:2]
    x_acromion = abs(float(J('LeftArm')[0])) - 0.006

    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.090 + (x_acromion - 0.090) * (u_r ** 0.75)
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            if abs(px) > x_cap:
                sh.P[r_i, c_i, 0] = math.copysign(x_cap, px)
                c2_cl = spine_at(min(pz, core.TOP))[:2]
                if abs(py - float(c2_cl[1])) <= 0.065 and pz >= core.SHOULDER - 0.035:
                    ro = np.array([sh.P[r_i, c_i, 0], py, core.TOP + 0.12])
                    hd = first_hit(ro, np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                    if hd is not None:
                        sh.P[r_i, c_i, 2] = max(pz, (core.TOP + 0.12 - float(hd)) + 0.023)

    chunks = [_bare_trunk_surface_pts()]
    hp_pts = _dense_surface_pts(host_parts)
    if hp_pts is not None and len(hp_pts):
        chunks.append(hp_pts[np.abs(hp_pts[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.035])
    surf = np.vstack(chunks)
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
            if pz2 < core.TOP - 0.016:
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
    sh.role = 'band'
    sh.no_conform = True
    return sh


def _proud_coyote_sash(name, paint, host_parts=None, width=0.072, high=math.pi * 0.45, clearance=0.0098, skin_clearance=0.0195):
    """68-col proud diagonal sash / bandolier (`role='band'`, `.no_conform=True`):
    - >= +19.5 mm radial clearance off bare chest/clavicle/oblique waist skin.
    - >= +9.8 mm proud of any underlying `torso` tunic or female bandeau wrap.
    - Clamped medial to shoulder pivot so clavicle rows inherit `LeftShoulder`/`RightShoulder` weights (never `Neck`)."""
    s = band(name, core.WAIST - 0.018, core.SHOULDER + 0.015, width, 0.030, paint, high=high, rows=9, n=68)
    body_pts = _bare_trunk_surface_pts()
    body_tree = cKDTree(body_pts)
    hp_pts = _dense_surface_pts(host_parts) if host_parts else None
    if hp_pts is not None and len(hp_pts):
        hp_pts = hp_pts[np.abs(hp_pts[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.035]
    hp_tree = cKDTree(hp_pts) if (hp_pts is not None and len(hp_pts) >= 16) else None

    x_sh_lim = min(0.104, abs(float(J('LeftArm')[0])) - 0.042)
    x_wa_lim = min(0.142, abs(float(J('LeftArm')[0])) - 0.008)
    R_s, C_s = s.P.shape[:2]
    for r_i in range(R_s):
        bolster = 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
        for c_i in range(C_s):
            px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
            u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
            x_lim = (1.0 - u_sh) * x_wa_lim + u_sh * x_sh_lim
            if abs(px) > x_lim:
                px = math.copysign(x_lim, px)
                s.P[r_i, c_i, 0] = px
            if pz >= core.SHOULDER - 0.040 and abs(px) >= 0.048:
                hd_sh = first_hit(np.array([px, py, core.TOP + 0.14]), np.array([0.0, 0.0, -1.0]), maxd=0.34, bvh=core.BVH_T)
                if hd_sh is not None:
                    pz = max(pz, (core.TOP + 0.14 - float(hd_sh)) + skin_clearance + bolster)
                    s.P[r_i, c_i, 2] = pz
            c2 = spine_at(min(pz, core.TOP))[:2]
            c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.020)], dtype=np.float64)
            v_out = s.P[r_i, c_i] - c_ref
            L_out = float(np.linalg.norm(v_out))
            if L_out > 1e-6:
                u_out = v_out / L_out
                h_ray = first_hit(c_ref, u_out, bvh=core.BVH_T)
                proj_sk = float(h_ray) if (h_ray is not None and h_ray < 0.26) else 0.0
                d_b, i_b = body_tree.query(s.P[r_i, c_i], k=min(40, len(body_pts)))
                nb_b = body_pts[np.atleast_1d(i_b)[np.atleast_1d(d_b) <= 0.085]]
                if len(nb_b):
                    nb_v = nb_b - c_ref[None, :]
                    nb_L = np.linalg.norm(nb_v, axis=1)
                    ok_b = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.38)
                    if ok_b.any():
                        proj_sk = max(proj_sk, float((nb_v[ok_b] @ u_out).max()))
                req_L = (proj_sk + skin_clearance + bolster) if proj_sk > 0.02 else L_out
                if hp_tree is not None:
                    d_h, i_h = hp_tree.query(s.P[r_i, c_i], k=min(48, len(hp_pts)))
                    nb_h = hp_pts[np.atleast_1d(i_h)[np.atleast_1d(d_h) <= 0.085]]
                    if len(nb_h):
                        nh_v = nb_h - c_ref[None, :]
                        nh_L = np.linalg.norm(nh_v, axis=1)
                        ok_h = ((nh_v @ u_out) / np.maximum(nh_L, 1e-6)) >= math.cos(0.40)
                        if ok_h.any():
                            req_L = max(req_L, float((nh_v[ok_h] @ u_out).max()) + clearance + bolster)
                if req_L > 0.02:
                    s.P[r_i, c_i] = c_ref + u_out * req_L
            px2, py2, pz2 = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
            if hp_pts is not None and pz2 < core.SHOULDER - 0.015:
                dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                rc = math.hypot(dx, dy)
                if rc > 1e-6:
                    u_xy = np.array([dx / rc, dy / rc])
                    z_m = np.abs(hp_pts[:, 2] - pz2) <= 0.022
                    if z_m.any():
                        tv = hp_pts[z_m]
                        tv_d = tv[:, :2] - c2[None, :]
                        tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                        sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.30)
                        if sec.any():
                            r_req = float(tv_r[sec].max()) + clearance + bolster
                            if rc < r_req:
                                s.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                s.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
    s.role = 'band'
    s.no_conform = True
    return s


def _proud_coyote_belt(name, z_bot, z_top, paint, host_parts=None, clearance=0.0092, min_skin_ease=0.019, sacral_arch=0.026):
    """56-col proud waist belt/girdle (`role='band'`, `.no_conform=True`) with posterior sacral arch over `mod_tail_coyote`."""
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
    b_pt = torso_tube(name, z0, z1, 0.032, paint, n=56, rows=7, hull_from=z0, role='band')
    surf = _dense_surface_pts(host_parts) if host_parts else None
    bare = _bare_trunk_surface_pts()
    R_b, C_b = b_pt.P.shape[:2]
    angs_b = np.linspace(0.0, 2.0 * math.pi, C_b, endpoint=False)
    for r_i in range(R_b):
        v_r = r_i / float(max(R_b - 1, 1))
        pz_base = z0 + (z1 - z0) * v_r
        bolster = 0.0022 * math.sin(math.pi * v_r)
        for c_i, an in enumerate(angs_b):
            back_arch = float(sacral_arch) * (v_r ** 1.3) * (max(0.0, math.cos(an)) ** 3.2)
            pz = pz_base + back_arch
            b_pt.P[r_i, c_i, 2] = pz
            c_sp = spine_at(min(pz, core.TOP))
            c2 = c_sp[:2]
            dx = float(b_pt.P[r_i, c_i, 0] - c2[0])
            dy = float(b_pt.P[r_i, c_i, 1] - c2[1])
            rc = math.hypot(dx, dy)
            if rc <= 1e-6:
                continue
            u_dir = np.array([dx / rc, dy / rc])
            h_sk = first_hit(c_sp, np.array([u_dir[0], u_dir[1], 0.0]), bvh=core.BVH_T) or 0.125
            r_skin_max = float(h_sk)
            bm = np.abs(bare[:, 2] - pz) <= 0.020
            if bm.any():
                bv = bare[bm][:, :2] - c2[None, :]
                br = np.hypot(bv[:, 0], bv[:, 1])
                bsec = (bv @ u_dir) / np.maximum(br, 1e-6) >= math.cos(0.28)
                if bsec.any():
                    r_skin_max = max(r_skin_max, float(br[bsec].max()))
            r_req = r_skin_max + float(min_skin_ease) + bolster
            if surf is not None and len(surf) >= 16:
                z_m = np.abs(surf[:, 2] - pz) <= 0.024
                if z_m.any():
                    tv = surf[z_m]
                    tv_d = tv[:, :2] - c2[None, :]
                    tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                    sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.30)
                    if sec.any():
                        r_req = max(r_req, float(tv_r[sec].max()) + float(clearance) + bolster)
            b_pt.P[r_i, c_i, 0] = c2[0] + u_dir[0] * r_req
            b_pt.P[r_i, c_i, 1] = c2[1] + u_dir[1] * r_req
    b_pt.role = 'band'
    b_pt.no_conform = True
    return b_pt


def _dine_breech_kilt(gid, paint_band, paint_wrap, paint_apron=None, z_apron_bot=None, flare=0.082, jagged=0.0, front_boss_paint=None):
    """Diné / Mesoamerican Full Front-and-Hip Wrap + Central Breechclout Apron (`legged=False` / `loose=True`):
    - Continuous 56-column wrap (`arc = (0.26*pi, 1.74*pi)`, `z_top = WAIST + 0.018`) covering 100% of front groin,
      pelvis, and lateral hips while leaving a ~94-degree rear sacral tail port (`-0.26*pi .. +0.26*pi` around `an=0`
      posterior `+Y`) completely open for `mod_tail_coyote`!
    - Expanded cleanly outside `mod_legs_coyote` digitigrade upper/mid thighs so facets never clip in `Idle`.
    - Contoured 19-column central breechclout apron stepped +8.5 mm proud of `wrap` with matched cloth chains.
    - Tucked under a proud 56-column sacral-arched waist girdle."""
    z_top = core.WAIST + 0.018
    z_bot_default = core.CROTCH - (0.145 if core.BODY_ID == 'mpfb_male' else 0.120)
    z_wrap_bot = z_apron_bot if z_apron_bot is not None else z_bot_default
    # Keep skirt hem safely above the sharp forward digitigrade knee bend (`KNEE + 0.075`)
    z_wrap_bot = max(float(z_wrap_bot), core.KNEE + 0.075)
    ap_paint = paint_apron or paint_wrap

    wrap = torso_tube(
        f'{gid}_wrap', z_top, z_wrap_bot, 0.022, paint_wrap,
        n=56, rows=18, arc=(0.26 * math.pi, 1.74 * math.pi),
        hang_from=core.WAIST - 0.018, flare=flare, jagged=jagged,
        group_below=core.CROTCH + 0.02, hull_from=z_top, stiff=0.16,
    )

    # Expand wrap smoothly outside `mod_legs_coyote` furred upper/mid-thighs (`+13 mm` radial clearance)
    coy_th = _get_coyote_thigh_pts(core.BODY_ID)
    if len(coy_th):
        R_w, C_w = wrap.P.shape[:2]
        for r_i in range(R_w):
            pz = float(np.median(wrap.P[r_i, :, 2]))
            if pz > core.CROTCH + 0.06:
                continue
            sub_th = coy_th[np.abs(coy_th[:, 2] - pz) <= 0.024]
            if not len(sub_th):
                continue
            c2 = spine_at(pz)[:2]
            th_d = sub_th[:, :2] - c2[None, :]
            th_r = np.hypot(th_d[:, 0], th_d[:, 1])
            for c_i in range(C_w):
                dx = float(wrap.P[r_i, c_i, 0] - c2[0])
                dy = float(wrap.P[r_i, c_i, 1] - c2[1])
                rc = math.hypot(dx, dy)
                if rc <= 1e-6:
                    continue
                u_xy = np.array([dx / rc, dy / rc])
                sec = (th_d @ u_xy) / np.maximum(th_r, 1e-6) >= math.cos(0.24)
                if sec.any():
                    r_req = float(th_r[sec].max()) + 0.013
                    if rc < r_req:
                        wrap.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                        wrap.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
        # Enforce monotonic downward flare after thigh push so skirt never pinches inward
        for r_i in range(1, R_w):
            c2_prev = spine_at(float(np.median(wrap.P[r_i - 1, :, 2])))[:2]
            c2_cur = spine_at(float(np.median(wrap.P[r_i, :, 2])))[:2]
            r_prev = np.hypot(wrap.P[r_i - 1, :, 0] - c2_prev[0], wrap.P[r_i - 1, :, 1] - c2_prev[1])
            dx_c = wrap.P[r_i, :, 0] - c2_cur[0]
            dy_c = wrap.P[r_i, :, 1] - c2_cur[1]
            r_cur = np.hypot(dx_c, dy_c)
            need = (r_cur < r_prev) & (r_cur > 1e-6)
            if need.any():
                scale_r = r_prev[need] / r_cur[need]
                wrap.P[r_i, need, 0] = c2_cur[0] + dx_c[need] * scale_r
                wrap.P[r_i, need, 1] = c2_cur[1] + dy_c[need] * scale_r

    # Central Diné / Mesoamerican breechclout apron interpolated directly from `wrap`'s front columns (`0.83*pi .. 1.17*pi`)
    R_w, C_w = wrap.P.shape[:2]
    angs_w = np.linspace(0.26 * math.pi, 1.74 * math.pi, C_w)
    C_ap = 19
    angs_ap = np.linspace(0.83 * math.pi, 1.17 * math.pi, C_ap)
    Q_ap = np.zeros((R_w, C_ap, 3), dtype=np.float64)
    for r_i in range(R_w):
        u_r = r_i / float(max(R_w - 1, 1))
        # Taper top rows cleanly under girdle (+3mm -> +8.8mm proud of wrap), extending 2.6 cm lower at central hem
        proud_r = 0.0030 + 0.0058 * min(1.0, r_i / 2.5)
        for j_a, an_a in enumerate(angs_ap):
            px_i = float(np.interp(an_a, angs_w, wrap.P[r_i, :, 0]))
            py_i = float(np.interp(an_a, angs_w, wrap.P[r_i, :, 1]))
            pz_i = float(np.interp(an_a, angs_w, wrap.P[r_i, :, 2])) - 0.024 * (u_r ** 1.3)
            c2 = spine_at(max(pz_i, core.CROTCH))[:2]
            dx, dy = px_i - float(c2[0]), py_i - float(c2[1])
            rc = math.hypot(dx, dy)
            u_xy = np.array([dx / rc, dy / rc]) if rc > 1e-6 else np.array([0.0, -1.0])
            Q_ap[r_i, j_a] = [c2[0] + u_xy[0] * (rc + proud_r), c2[1] + u_xy[1] * (rc + proud_r), pz_i]
    grp_ap = ['helper-skirt' if float(Q_ap[k, :, 2].mean()) < core.CROTCH + 0.02 else 'body' for k in range(R_w)]
    apron = Part(f'{gid}_breech_apron', Q_ap, False, grp_ap, ap_paint, role='drape')
    start_ap = int(np.argmin(np.abs(Q_ap[:, :, 2].mean(axis=1) - (core.WAIST - 0.018))))
    apron.cloth = {'start': start_ap, 'stiff': 0.16, 'layer': 2}
    apron.no_conform = True

    girdle = _proud_coyote_belt(
        f'{gid}_girdle', core.WAIST - 0.020, core.WAIST + 0.024, paint_band,
        [wrap, apron], clearance=0.0068, min_skin_ease=0.028, sacral_arch=0.024,
    )
    out = [girdle, wrap, apron]
    if front_boss_paint is not None:
        anch, out_n = _anchor_on_part(girdle, chest_front(core.WAIST + 0.004, 0.032), sink=0.002)
        b_pt = blob(f'{gid}_buckle', anch, (0.058, 0.020, 0.052), front_boss_paint, n=14, rows=6, out=out_n, role='trinket')
        b_pt.no_conform = True
        out.append(b_pt)
    return out


def _paw_open_greaves(gid, paint_main, paint_trim=None, f_bot=0.08, f_top=0.56, ease=0.010):
    """Digitigrade-safe toe-less, heel-open ankle-stirrups / shin-wraps / hock-greaves (`hides == 4 <= 40`
    because zero `foot_us` upper is emitted — furred paws & claws stay 100% unhidden!)."""
    pts = []
    for s in (L, R):
        foot_j, knee_j = J(s + 'Foot'), J(s + 'Leg')
        p0 = foot_j + (knee_j - foot_j) * float(f_bot)
        p1 = foot_j + (knee_j - foot_j) * float(f_top)
        sh = limb_tube(f'{gid}_shin_{s[0]}', p0, p1, ease, paint_main, n=20, rows=8,
                       ease_end=ease + 0.002, rmax=0.125, role='band', side=s[0])
        sh.P[:, :, 2] = np.maximum(sh.P[:, :, 2], 0.022)
        pts.append(sh)
        if paint_trim is not None:
            c_top = p1 - (p1 - p0) * 0.14
            tr = limb_tube(f'{gid}_cuff_{s[0]}', c_top, p1, ease + 0.004, paint_trim, n=20, rows=3, rmax=0.13, role='band', side=s[0])
            tr.P[:, :, 2] = np.maximum(tr.P[:, :, 2], 0.025)
            pts.append(tr)
    return pts


def _wrist_bracers(gid, paint_main, f0=0.34, f1=0.92, ease=0.014, boss_paint=None):
    """24-col forearm bracers/vambraces stepped +14 mm proud of forearm (`+8 mm` proud of sleeves, `< 18 mm` float cap)."""
    pts = []
    for s in (L, R):
        br = sleeve(f'{gid}_bracer_{s[0]}', s, paint_main, f0=f0, f1=f1, ease=ease, flare=0.002, rows=9, n=24)
        pts.append(br)
        if boss_paint is not None:
            mid_r = br.P[br.P.shape[0] // 2]
            idx_top = int(np.argmax(mid_r[:, 2]))
            anch = mid_r[idx_top].copy()
            c_row = mid_r.mean(axis=0)
            out_v = anch - c_row
            out_v /= max(float(np.linalg.norm(out_v)), 1e-6)
            b_pt = blob(f'{gid}_gem_{s[0]}', anch - out_v * 0.002, (0.026, 0.014, 0.032),
                        boss_paint, n=12, rows=5, out=out_v, rigid_joint=s + 'ForeArm')
            b_pt.is_arm = True
            pts.append(b_pt)
    return pts


def _dorsal_pack_pad(gid, torso_ent, paint=None, w_pad=0.16, h_pad=0.18, z_center=None, gap=0.0046, thick=0.026):
    """Contoured Spine2 dorsal cushion (`12 x 20` closed grid, `role='drape'`, `.no_conform=True`):
    - Reads the compiled `torso_ent` posterior (`+Y`) surface + bare dorsal back so the pad's anterior face sits
      at `gap = 4.6 mm` behind local max (`p10 ~ 9..10.5 mm`, strictly inside `3 mm <= p10 <= 12 mm`, `max_gap <= 15 mm`!).
    - Zero anterior chest straps (`z_gl < -0.04`)."""
    zc = float(z_center) if z_center is not None else (core.CHEST + 0.015)
    c_sp = spine_at(zc)
    hw, hh = 0.5 * float(w_pad), 0.5 * float(h_pad)

    ref_chunks = [core.CO[(~core.ARM) & (core.CO[:, 1] > 0.01) & (np.abs(core.CO[:, 0]) <= hw + 0.04) & (np.abs(core.CO[:, 2] - zc) <= hh + 0.04)]]
    if torso_ent is not None and 'glb' in torso_ent:
        tglb = ROOT / torso_ent['glb']
        if tglb.exists():
            tj, tb = glbio.read_glb(tglb.read_bytes())
            pr_t = tj['meshes'][0]['primitives'][0]
            Pt = arms2.from_gl(glbio.accessor(tj, tb, pr_t['attributes']['POSITION']).astype(np.float64))
            Tt = glbio.accessor(tj, tb, pr_t['indices']).reshape(-1, 3)
            va, vb, vc = Pt[Tt[:, 0]], Pt[Tt[:, 1]], Pt[Tt[:, 2]]
            T_sub = np.vstack([Pt, (va + vb + vc) / 3.0, 0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va)])
            T_bk = T_sub[(T_sub[:, 1] > 0.01) & (np.abs(T_sub[:, 0]) <= hw + 0.04) & (np.abs(T_sub[:, 2] - zc) <= hh + 0.04)]
            if len(T_bk):
                ref_chunks.append(T_bk)
    ref_pts = np.vstack(ref_chunks)

    def _y_back_at(qx, qz):
        near = ref_pts[(np.abs(ref_pts[:, 0] - qx) <= 0.026) & (np.abs(ref_pts[:, 2] - qz) <= 0.026)]
        if len(near):
            return float(near[:, 1].max())
        near2 = ref_pts[(np.abs(ref_pts[:, 0] - qx) <= 0.048) & (np.abs(ref_pts[:, 2] - qz) <= 0.048)]
        if len(near2):
            return float(near2[:, 1].max())
        h_b = first_hit(spine_at(qz), BACK_DIR, bvh=core.BVH_T) or 0.11
        return float(spine_at(qz)[1]) + float(h_b) + 0.024

    rows_p, cols_p = 12, 20
    angs = np.linspace(0.0, 2.0 * math.pi, cols_p, endpoint=False)
    Q = np.zeros((rows_p, cols_p, 3), dtype=np.float64)
    for i in range(rows_p):
        v = i / float(rows_p - 1)
        z_i = (zc + hh) - 2.0 * hh * v
        taper = 0.24 if i in (0, rows_p - 1) else (0.78 if i in (1, rows_p - 2) else 1.0)
        for j, an in enumerate(angs):
            px = float(c_sp[0]) + math.cos(an) * hw * taper
            yb = _y_back_at(px, z_i)
            # sin(an) in [-1, +1]: -1 is anterior face (+gap behind coat), +1 is posterior face (+gap + thick)
            u_depth = 0.5 * (1.0 + math.sin(an))
            py = yb + float(gap) + float(thick) * taper * u_depth
            Q[i, j] = [px, py, z_i]

    pad_p = paint or P('coy_buckskin', 0.08, fabric='leather.buckskin')
    pad = Part(f'{gid}_dorsal_pad', Q, True, ['body'] * rows_p, pad_p, rigid_joint='Spine2', role='drape')
    pad.no_conform = True
    y_post = float(Q[rows_p // 2, :, 1].max())
    p_back_ctr = np.array([float(c_sp[0]), y_post, zc], dtype=np.float64)
    return pad, p_back_ctr


def _mark_dorsal_parts(parts):
    """Ensure every `Part` in a rigid dorsal `back` assembly bypasses `Rule D_back` (`role='drape'`, `.no_conform=True`)."""
    out = []
    for pt in parts:
        if isinstance(pt, (list, tuple)):
            out.extend(_mark_dorsal_parts(pt))
        elif pt is not None:
            pt.rigid_joint = 'Spine2'
            pt.role = 'drape'
            pt.no_conform = True
            out.append(pt)
    return out


# ===========================================================================================================
# 3. ALL 12 COYOTE MEN TIER BUILDERS (`mpfb_male` & `mpfb_female` PARITY)
# ===========================================================================================================
def _build_all_coyote_tiers(sex):
    entries = []
    is_f = (sex == 'f')
    a, b, up, bk, left = head_frame()

    p_turq = P('coy_turq', 0.03, [B('bottom', 0.0, 0.05, 'coy_turq_mosaic', 'coy_jasper', 'coy_turq', 0.04)], fabric='beads.glass')
    p_jasper = P('coy_jasper', 0.04, fabric='leather.polished')
    p_bronze = P('coy_bronze', 0.04, [B('bottom', 0.0, 0.04, 'coy_bronze_frieze', 'coy_verdigris', 'coy_bronze', 0.06)], fabric='metal.bronze')
    p_verd = P('coy_verdigris', 0.05, fabric='metal.bronze.verdigris')
    p_silver = P('coy_silver', 0.03, fabric='metal.paktong.brushed')
    p_buck = P('coy_buckskin', 0.08, fabric='leather.buckskin')
    p_raw = P('coy_rawhide', 0.08, fabric='leather.cuir_bouilli')
    p_agave = P('coy_agave', 0.09, [B('bottom', 0.0, 0.07, 'coy_step_kilim', 'coy_cochineal', 'coy_agave', 0.09)], fabric='cloth.weave.burlap')
    p_kilim_red = P('coy_cochineal', 0.07, [
        B('bottom', 0.0, 0.12, 'coy_step_kilim', 'coy_turq', 'coy_indigo', 0.12),
    ], [PN(0.0, 1.0, 'coy_step_kilim', 'coy_agave', 'coy_cochineal', 0.24)], fabric='cloth.wool')
    p_ostrich = P('coy_bone', 0.04, [], [PN(0.0, 1.0, 'coy_ostrich_plume', 'coy_ostrich_blk', 'coy_bone', 0.14)])

    # -------------------------------------------------------------------------------------------------------
    # C-1: `ham_valley_kilim_weaver` — Ham-Hau Valley Nation Kilim Weaver
    # -------------------------------------------------------------------------------------------------------
    h1_band = _coyote_brow_circlet(f'coy_{sex}_valley_hb', p_turq, f0=0.64, f1=0.73)
    h1_brim = _coyote_sun_brim(f'coy_{sex}_valley_brim', h1_band, 0.092, p_agave, droop=0.016)
    entries.append(_coy_assemble(f'coy_{sex}_valley_sunbrim', 'Ham-Hau Yucca & Turquoise Ear-Clear Sun-Brim', 'head', [h1_band, h1_brim]))

    t1_poncho, t1_stcol = _coyote_tunic(f'coy_{sex}_valley_poncho', p_kilim_red, collar_paint=p_turq, ease=0.024)
    t1_col = _proud_coyote_collar(f'coy_{sex}_valley_col', 0.115, p_turq, [t1_poncho], drop=0.088, clearance=0.0102)
    t1_belt = _proud_coyote_belt(f'coy_{sex}_valley_belt', core.WAIST - 0.032, core.WAIST + 0.028, p_agave, [t1_poncho], clearance=0.0092, min_skin_ease=0.038, sacral_arch=0.030)
    t1_ent = _coy_assemble(f'coy_{sex}_valley_poncho', 'Waist-Cropped Stepped-Mesa Kilim Poncho', 'torso', [t1_poncho, t1_stcol, t1_col, t1_belt])
    entries.append(t1_ent)
    entries.append(_coy_assemble(f'coy_{sex}_valley_wraps', 'Woven Agave & Turquoise Weaver Wraps', 'gloves',
                                 _wrist_bracers(f'coy_{sex}_valley_wraps', p_agave, f0=0.46, f1=0.92, boss_paint=p_turq)))
    entries.append(_coy_assemble(f'coy_{sex}_split_kilt', 'Tail-Cleared Ham-Hau Kilim Split-Kilt', 'legs',
                                 _dine_breech_kilt(f'coy_{sex}_split_kilt', p_turq, p_agave, p_kilim_red, front_boss_paint=p_turq)))
    entries.append(_coy_assemble(f'coy_{sex}_turquoise_anklets', 'Toe-Less Turquoise & Buckskin Stirrup-Anklets', 'feet',
                                 _paw_open_greaves(f'coy_{sex}_turquoise_anklets', p_agave, p_turq, f_bot=0.08, f_top=0.38)))
    pad1, p_pad1 = _dorsal_pack_pad(f'coy_{sex}_loom_batten_sling', t1_ent, p_buck, w_pad=0.16, h_pad=0.18)
    bat1 = tube(f'coy_{sex}_loom_batten', [p_pad1 + np.array([-0.095, 0.014, -0.10]), p_pad1 + np.array([0.095, 0.016, 0.12])], 0.017, P('coy_mesquite', 0.06), n=12, rigid_joint='Spine2')
    skein1 = blob(f'coy_{sex}_loom_skein', p_pad1 + BACK_DIR * 0.005, (0.13, 0.068, 0.16), p_kilim_red, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(_coy_assemble(f'coy_{sex}_loom_batten_sling', 'Mesquite Backstrap-Loom Batten & Yarn Skein', 'back',
                                 _mark_dorsal_parts([pad1, bat1, skein1])))

    # -------------------------------------------------------------------------------------------------------
    # C-2: `tong_sunrise_antelope_runner` — Tong-Hau Sunrise Pronghorn Runner (`open_torso: True`)
    # -------------------------------------------------------------------------------------------------------
    p_sunrise = P('coy_buckskin', 0.07, [B('bottom', 0.0, 0.07, 'coy_lightning_step', 'coy_cochineal', 'coy_buckskin', 0.08)], fabric='leather.buckskin')
    h2_fil = _coyote_brow_circlet(f'coy_{sex}_sunrise_fb', p_sunrise, f0=0.64, f1=0.73)
    h2_pl = _sagittal_plume(f'coy_{sex}_sunrise', h2_fil, p_ostrich, height=0.135, tilt_bk=0.055)
    entries.append(_coy_assemble(f'coy_{sex}_sunrise_fillet', 'Pronghorn Brow-Fillet & Ostrich Plume', 'head', [h2_fil, h2_pl]))

    t2_hosts = []
    t2_parts = []
    if is_f:
        crop2 = torso_tube(f'coy_{sex}_sunrise_bandeau', core.CHEST + 0.064, core.CHEST - 0.064, 0.020, p_sunrise, n=48, rows=10)
        t2_hosts.append(crop2)
        t2_parts.append(crop2)
    t2_sash = _proud_coyote_sash(f'coy_{sex}_sunrise_sashL', p_sunrise, host_parts=t2_hosts, width=0.066, clearance=0.0098)
    t2_belt = _proud_coyote_belt(f'coy_{sex}_sunrise_belt', core.WAIST - 0.024, core.WAIST + 0.028, p_turq, [t2_sash], clearance=0.0088, min_skin_ease=0.037, sacral_arch=0.026)
    ps2, ns2 = _anchor_on_part(t2_sash, chest_front(core.CHEST + 0.015, 0.026), sink=0.002)
    t2_boss = rosette(f'coy_{sex}_sunrise_boss', ps2 + ns2 * 0.004, ns2, np.array([1.0, 0.0, 0.0]), 0.040, p_turq, n=14, thick=0.008)
    t2_boss.role = 'trinket'
    t2_boss.no_conform = True
    t2_parts.extend([t2_sash, t2_belt, t2_boss])
    t2_ent = _coy_assemble(f'coy_{sex}_sunrise_harness', 'Pronghorn Chest-Harness & Turquoise Boss', 'torso', t2_parts, open_torso=True)
    entries.append(t2_ent)
    entries.append(_coy_assemble(f'coy_{sex}_sinew_wristguards', 'Braided Sinew & Bone Archer Wrist-Guards', 'gloves',
                                 _wrist_bracers(f'coy_{sex}_sinew_wristguards', p_buck, f0=0.44, f1=0.92, boss_paint=P('coy_bone', 0.04))))
    entries.append(_coy_assemble(f'coy_{sex}_buckskin_breechclout', 'Tail-Clear Pronghorn Buckskin Breechclout', 'legs',
                                 _dine_breech_kilt(f'coy_{sex}_buckskin_breechclout', p_sunrise, p_buck, p_sunrise, z_apron_bot=core.CROTCH - 0.13, front_boss_paint=p_turq)))
    entries.append(_coy_assemble(f'coy_{sex}_prairie_shin_wraps', 'Open-Paw Buckskin Prairie Shin-Wraps', 'feet',
                                 _paw_open_greaves(f'coy_{sex}_prairie_shin_wraps', p_buck, p_turq, f_bot=0.08, f_top=0.50)))
    pad2, p_pad2 = _dorsal_pack_pad(f'coy_{sex}_ostrich_bustle_quiver', t2_ent, p_buck, w_pad=0.16, h_pad=0.18)
    qv2 = tube(f'coy_{sex}_runner_qv', [p_pad2 + np.array([-0.04, 0.022, -0.11]), p_pad2 + np.array([0.06, 0.026, 0.15])], 0.036, p_sunrise, n=12, rigid_joint='Spine2')
    bus2 = fan(f'coy_{sex}_ostrich_bustle', 0.012, 0.17, 0.85, p_ostrich, rows=7, cols=13,
               center=p_pad2 - BACK_DIR * 0.004, up_vec=np.array([0.0, 0.26, 0.96]), side_vec=np.array([1.0, 0.0, 0.0]), rigid_joint='Spine2')
    entries.append(_coy_assemble(f'coy_{sex}_ostrich_bustle_quiver', 'Black-and-White Ostrich Bustle & Quiver', 'back',
                                 _mark_dorsal_parts([pad2, qv2, bus2])))

    # -------------------------------------------------------------------------------------------------------
    # C-3: `si_sunset_canyon_tracker` — Si-Hau Sunset Canyon Tracker (`open_torso: True`)
    # -------------------------------------------------------------------------------------------------------
    p_canyon = P('coy_ochre_red', 0.08, [B('bottom', 0.0, 0.08, 'coy_step_kilim', 'coy_indigo', 'coy_ochre_red', 0.09)], fabric='cloth.wool')
    h3_band = _coyote_brow_circlet(f'coy_{sex}_canyon_vis', p_canyon, f0=0.64, f1=0.74)
    pn3, _ = _anchor_on_part(h3_band, a + (b - a) * 0.42 + bk * 0.11, sink=0.003)
    h3_nape = horn(f'coy_{sex}_canyon_nape', [pn3, pn3 + bk * 0.028 - up * 0.085], 0.040, 0.022, p_canyon, n=10, rows=5, rigid_joint='Head')
    entries.append(_coy_assemble(f'coy_{sex}_canyon_shade_cowl', 'Red-Ochre Canyon Brow-Shade & Nape Tail', 'head', [h3_band, h3_nape]))

    t3_hosts = []
    t3_parts = []
    if is_f:
        vest3 = torso_tube(f'coy_{sex}_canyon_bandeau', core.CHEST + 0.064, core.CHEST - 0.064, 0.020, p_buck, n=48, rows=10)
        t3_hosts.append(vest3)
        t3_parts.append(vest3)
    t3_serape = _proud_coyote_sash(f'coy_{sex}_canyon_serape_s', p_canyon, host_parts=t3_hosts, width=0.092, clearance=0.0100)
    t3_pld = pauldron(f'coy_{sex}_canyon_sh_L', L, p_canyon)
    t3_belt = _proud_coyote_belt(f'coy_{sex}_canyon_belt', core.WAIST - 0.024, core.WAIST + 0.028, p_raw, [t3_serape], clearance=0.0088, min_skin_ease=0.037, sacral_arch=0.026)
    t3_parts.extend([t3_serape, t3_pld, t3_belt])
    t3_ent = _coy_assemble(f'coy_{sex}_canyon_serape', 'Asymmetrical Red-Ochre Canyon Shoulder-Serape', 'torso', t3_parts, open_torso=True)
    entries.append(t3_ent)
    entries.append(_coy_assemble(f'coy_{sex}_rawhide_bracers', 'Smoke-Tanned Rawhide Canyon Bracers', 'gloves',
                                 _wrist_bracers(f'coy_{sex}_rawhide_bracers', p_raw, f0=0.35, f1=0.92)))
    entries.append(_coy_assemble(f'coy_{sex}_tracker_chaps', 'Open-Seat Buckskin Canyon Tracker Chaps', 'legs',
                                 _dine_breech_kilt(f'coy_{sex}_tracker_chaps', p_raw, p_buck, p_canyon, z_apron_bot=core.CROTCH - 0.15, jagged=0.045, front_boss_paint=p_raw)))
    entries.append(_coy_assemble(f'coy_{sex}_silent_hock_wraps', 'Silent Yucca-Corded Hock Wraps', 'feet',
                                 _paw_open_greaves(f'coy_{sex}_silent_hock_wraps', p_agave, p_canyon, f_bot=0.08, f_top=0.48)))
    pad3, p_pad3 = _dorsal_pack_pad(f'coy_{sex}_gourd_camouflage_pack', t3_ent, p_canyon, w_pad=0.16, h_pad=0.18)
    grd3 = blob(f'coy_{sex}_canyon_gourd', p_pad3 + BACK_DIR * 0.005, (0.15, 0.095, 0.20), P('coy_ochre_red', 0.05), n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(_coy_assemble(f'coy_{sex}_gourd_camouflage_pack', 'Red-Clay Canyon Water Gourd & Brush Pack', 'back',
                                 _mark_dorsal_parts([pad3, grd3])))

    # -------------------------------------------------------------------------------------------------------
    # C-4: `kam_peak_bronze_delver` — Kam-Hau Peak Nation Bronze Delver
    # -------------------------------------------------------------------------------------------------------
    h4_brow = _coyote_brow_circlet(f'coy_{sex}_delver_hb', p_bronze, f0=0.64, f1=0.74)
    pl4, out4 = _anchor_on_part(h4_brow, a + (b - a) * 0.69 - bk * 0.12, sink=0.002)
    h4_dish = rosette(f'coy_{sex}_delver_dish', pl4 + out4 * 0.003, -bk, left, 0.025, p_verd, n=14, thick=0.009, rigid_joint='Head')
    entries.append(_coy_assemble(f'coy_{sex}_delver_brow_lamp', 'Outlands Bronze Miner Brow-Guard & Reflector', 'head', [h4_brow, h4_dish]))

    p_soot = P('coy_soot_hide', 0.08, [B('bottom', 0.0, 0.06, 'coy_bronze_frieze', 'coy_bronze', 'coy_soot_hide', 0.07)], fabric='leather.foundry.pigskin')
    t4_jrk, t4_col = _coyote_tunic(f'coy_{sex}_miner_jrk', p_soot, collar_paint=p_bronze, ease=0.024)
    t4_pld = [pauldron(f'coy_{sex}_miner_pld_{s[0]}', s, p_bronze) for s in (L, R)]
    t4_belt = _proud_coyote_belt(f'coy_{sex}_miner_belt', core.WAIST - 0.032, core.WAIST + 0.028, p_bronze, [t4_jrk], clearance=0.0092, min_skin_ease=0.038, sacral_arch=0.030)
    t4_ent = _coy_assemble(f'coy_{sex}_miner_jerkin', 'Soot-Hide Vest & Cast Bronze Shoulder-Plates', 'torso', [t4_jrk, t4_col] + t4_pld + [t4_belt])
    entries.append(t4_ent)
    entries.append(_coy_assemble(f'coy_{sex}_bronze_knuckle_wraps', 'Bronze-Splint Ore-Knapping Wraps', 'gloves',
                                 _wrist_bracers(f'coy_{sex}_bronze_knuckle_wraps', p_soot, f0=0.38, f1=0.92, boss_paint=p_bronze)))
    entries.append(_coy_assemble(f'coy_{sex}_canvas_kilt_apron', 'Heavy Ore-Leather Tail-Clear Apron', 'legs',
                                 _dine_breech_kilt(f'coy_{sex}_canvas_kilt_apron', p_bronze, p_raw, p_soot, front_boss_paint=p_verd)))
    entries.append(_coy_assemble(f'coy_{sex}_bronze_shin_splints', 'Outlands Bronze & Leather Hock-Splints', 'feet',
                                 _paw_open_greaves(f'coy_{sex}_bronze_shin_splints', p_bronze, p_verd, f_bot=0.10, f_top=0.56)))
    pad4, p_pad4 = _dorsal_pack_pad(f'coy_{sex}_ore_hod_pack', t4_ent, p_soot, w_pad=0.17, h_pad=0.20)
    hod4 = blob(f'coy_{sex}_ore_hod', p_pad4 + BACK_DIR * 0.006, (0.19, 0.11, 0.22), p_raw, n=14, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    ore4_anc, _ = _anchor_on_part(hod4, p_pad4 + BACK_DIR * 0.035 + np.array([0.0, 0.0, 0.075]), sink=0.008)
    ore4 = blob(f'coy_{sex}_ore_malachite', ore4_anc, (0.11, 0.068, 0.075), p_turq, n=12, rows=5, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(_coy_assemble(f'coy_{sex}_ore_hod_pack', 'Turquoise & Malachite Ore Hod Basket', 'back',
                                 _mark_dorsal_parts([pad4, hod4, ore4])))

    # -------------------------------------------------------------------------------------------------------
    # C-5: `turquoise_mosaic_trader` — Outlands Turquoise-Mosaic Caravan Factor
    # -------------------------------------------------------------------------------------------------------
    h5_ring = _coyote_brow_circlet(f'coy_{sex}_trader_tr', P('coy_indigo', 0.06), f0=0.64, f1=0.75, flare=0.006)
    pm5, out5 = _anchor_on_part(h5_ring, a + (b - a) * 0.70 - bk * 0.12, sink=0.002)
    h5_brooch = rosette(f'coy_{sex}_trader_brooch', pm5 + out5 * 0.003, -bk, left, 0.025, p_turq, n=14, thick=0.008, rigid_joint='Head')
    entries.append(_coy_assemble(f'coy_{sex}_trader_turban_ring', 'Indigo Crown-Ring & Turquoise-Jasper Brooch', 'head', [h5_ring, h5_brooch]))

    p_mosaic_disc = P('coy_turq', 0.03, [B('bottom', 0.0, 0.06, 'coy_turq_mosaic', 'coy_jasper', 'coy_turq', 0.05)],
                      [PN(0.0, 1.0, 'coy_turq_mosaic', 'coy_jasper', 'coy_turq', 0.16)], fabric='beads.glass')
    t5_coat, t5_stcol = _coyote_tunic(f'coy_{sex}_mosaic_coat', p_kilim_red, collar_paint=p_silver, ease=0.024)
    t5_disc = _proud_coyote_collar(f'coy_{sex}_mosaic_gorget', 0.125, p_mosaic_disc, [t5_coat], drop=0.098, clearance=0.0102)
    t5_belt = _proud_coyote_belt(f'coy_{sex}_mosaic_belt', core.WAIST - 0.032, core.WAIST + 0.028, p_silver, [t5_coat], clearance=0.0092, min_skin_ease=0.038, sacral_arch=0.030)
    t5_ent = _coy_assemble(f'coy_{sex}_mosaic_mantle_tunic', 'Cochineal Kilim Coat & Turquoise-Mosaic Collar', 'torso', [t5_coat, t5_stcol, t5_disc, t5_belt])
    entries.append(t5_ent)
    entries.append(_coy_assemble(f'coy_{sex}_silver_cuffs', 'Cupelled-Silver & Turquoise Inlay Cuffs', 'gloves',
                                 _wrist_bracers(f'coy_{sex}_silver_cuffs', p_silver, f0=0.48, f1=0.92, boss_paint=p_turq)))
    entries.append(_coy_assemble(f'coy_{sex}_pleated_breech_skirt', 'Tail-Notched Pleated Kilim Skirt', 'legs',
                                 _dine_breech_kilt(f'coy_{sex}_pleated_breech_skirt', p_silver, P('coy_indigo', 0.07), p_kilim_red, front_boss_paint=p_turq)))
    entries.append(_coy_assemble(f'coy_{sex}_beaded_stirrups', 'Turquoise-Beaded Buckskin Stirrups', 'feet',
                                 _paw_open_greaves(f'coy_{sex}_beaded_stirrups', p_turq, p_silver, f_bot=0.08, f_top=0.42)))
    pad5, p_pad5 = _dorsal_pack_pad(f'coy_{sex}_trade_bundle_frame', t5_ent, P('coy_mesquite', 0.06), w_pad=0.17, h_pad=0.20, z_center=core.CHEST + 0.005)
    box5 = blob(f'coy_{sex}_trade_ingots', p_pad5 + BACK_DIR * 0.005 + np.array([0.0, 0.0, -0.025]), (0.18, 0.095, 0.15), p_bronze, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    roll5 = tube(f'coy_{sex}_trade_roll', [p_pad5 + np.array([-0.12, 0.020, 0.065]), p_pad5 + np.array([0.12, 0.020, 0.065])], 0.044, p_kilim_red, n=14, rigid_joint='Spine2')
    entries.append(_coy_assemble(f'coy_{sex}_trade_bundle_frame', 'Mesquite Tally-Cord & Kilim Trade Frame', 'back',
                                 _mark_dorsal_parts([pad5, box5, roll5])))

    # -------------------------------------------------------------------------------------------------------
    # C-6: `mesa_potter_mason` — Ham / Kam Contour Artisan & Mesa Potter (`open_torso: True`)
    # -------------------------------------------------------------------------------------------------------
    p_contour = P('coy_bone', 0.05, [B('bottom', 0.0, 0.06, 'coy_hum_contour', 'coy_impactite', 'coy_bone', 0.07)],
                  [PN(0.0, 1.0, 'coy_hum_contour', 'coy_impactite', 'coy_bone', 0.18)])
    h6_fil = _coyote_brow_circlet(f'coy_{sex}_mason_fb', p_contour, f0=0.64, f1=0.73)
    entries.append(_coy_assemble(f'coy_{sex}_mason_bone_fillet', 'Incised cyContour Bone-Plaque Brow-Fillet', 'head', [h6_fil]))

    t6_hosts = []
    t6_parts = []
    if is_f:
        huipil = torso_tube(f'coy_{sex}_mason_bandeau', core.CHEST + 0.064, core.CHEST - 0.064, 0.020, p_agave, n=48, rows=10)
        t6_hosts.append(huipil)
        t6_parts.append(huipil)
    t6_sash = _proud_coyote_sash(f'coy_{sex}_mason_sash', p_agave, host_parts=t6_hosts, width=0.076, clearance=0.0098)
    t6_belt = _proud_coyote_belt(f'coy_{sex}_mason_belt', core.WAIST - 0.024, core.WAIST + 0.028, p_contour, [t6_sash], clearance=0.0088, min_skin_ease=0.037, sacral_arch=0.026)
    ps6, ns6 = _anchor_on_part(t6_sash, chest_front(core.CHEST + 0.01, 0.026), sink=0.002)
    t6_plq = blob(f'coy_{sex}_mason_plaque', ps6 + ns6 * 0.004, (0.054, 0.018, 0.054), p_contour, n=14, rows=6, out=ns6, role='trinket')
    t6_plq.no_conform = True
    t6_parts.extend([t6_sash, t6_belt, t6_plq])
    t6_ent = _coy_assemble(f'coy_{sex}_mason_wrap', 'cyContour Bone-Plaque Belt & Agave Sash', 'torso', t6_parts, open_torso=True)
    entries.append(t6_ent)
    entries.append(_coy_assemble(f'coy_{sex}_clay_forearm_guards', 'Kaolin-Slipped Potter Forearm Wraps', 'gloves',
                                 _wrist_bracers(f'coy_{sex}_clay_forearm_guards', p_contour, f0=0.42, f1=0.92)))
    entries.append(_coy_assemble(f'coy_{sex}_adobe_work_kilt', 'Tail-Clear Agave & Buckskin Work-Kilt', 'legs',
                                 _dine_breech_kilt(f'coy_{sex}_adobe_work_kilt', p_contour, p_buck, p_agave, front_boss_paint=p_contour)))
    entries.append(_coy_assemble(f'coy_{sex}_yucca_anklets', 'Plaited Yucca-Fiber Ankle Wraps', 'feet',
                                 _paw_open_greaves(f'coy_{sex}_yucca_anklets', p_agave, None, f_bot=0.08, f_top=0.36)))
    pad6, p_pad6 = _dorsal_pack_pad(f'coy_{sex}_painted_olla_sling', t6_ent, p_agave, w_pad=0.16, h_pad=0.18)
    olla6 = blob(f'coy_{sex}_olla_jar', p_pad6 + BACK_DIR * 0.006, (0.18, 0.12, 0.20), p_contour, n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(_coy_assemble(f'coy_{sex}_painted_olla_sling', 'Netted Black-on-Cream Geometric Olla Jar', 'back',
                                 _mark_dorsal_parts([pad6, olla6])))

    # -------------------------------------------------------------------------------------------------------
    # C-7: `prairie_lance_skirmisher` — Tong-Hau Prairie Lancer
    # -------------------------------------------------------------------------------------------------------
    p_ichca = P('coy_agave', 0.08, [
        B('bottom', 0.0, 0.09, 'coy_lightning_step', 'coy_cochineal', 'coy_agave', 0.09),
    ], [PN(0.0, 1.0, 'coy_lightning_step', 'coy_cochineal', 'coy_agave', 0.22)], fabric='cloth.quilted.diamond')
    h7_brow = _coyote_brow_circlet(f'coy_{sex}_lancer_brow', p_raw, f0=0.64, f1=0.74)
    pb7, out7 = _anchor_on_part(h7_brow, a + (b - a) * 0.69 - bk * 0.12, sink=0.002)
    h7_turq = rosette(f'coy_{sex}_lancer_turq', pb7 + out7 * 0.003, -bk, left, 0.022, p_turq, n=12, thick=0.007, rigid_joint='Head')
    entries.append(_coy_assemble(f'coy_{sex}_rawhide_ear_brow', 'Painted Rawhide Ear-Clear War-Browband', 'head', [h7_brow, h7_turq]))

    t7_cors, t7_col = _coyote_tunic(f'coy_{sex}_ichca_body', p_ichca, collar_paint=p_raw, ease=0.025)
    t7_belt = _proud_coyote_belt(f'coy_{sex}_ichca_belt', core.WAIST - 0.032, core.WAIST + 0.028, p_raw, [t7_cors], clearance=0.0092, min_skin_ease=0.038, sacral_arch=0.030)
    t7_ent = _coy_assemble(f'coy_{sex}_ichcahuipilli', 'Brine-Quilted Agave Ichcahuipilli Corselet', 'torso', [t7_cors, t7_col, t7_belt])
    entries.append(t7_ent)
    entries.append(_coy_assemble(f'coy_{sex}_hide_vambraces', 'Thick Buffalo-Rawhide Lance Vambraces', 'gloves',
                                 _wrist_bracers(f'coy_{sex}_hide_vambraces', p_raw, f0=0.30, f1=0.92, ease=0.014, boss_paint=p_turq)))
    entries.append(_coy_assemble(f'coy_{sex}_tasset_breechclout', 'Quilted Cotton & Rawhide Hip-Tassets', 'legs',
                                 _dine_breech_kilt(f'coy_{sex}_tasset_breechclout', p_raw, p_raw, p_ichca, front_boss_paint=p_turq)))
    entries.append(_coy_assemble(f'coy_{sex}_rawhide_greaves', 'Hardened Rawhide & Turquoise Shin-Greaves', 'feet',
                                 _paw_open_greaves(f'coy_{sex}_rawhide_greaves', p_raw, p_turq, f_bot=0.10, f_top=0.58)))
    pad7, p_pad7 = _dorsal_pack_pad(f'coy_{sex}_twin_ostrich_standards', t7_ent, p_raw, w_pad=0.16, h_pad=0.18)
    st7 = [pad7]
    for sd, tag in ((-1.0, 'R'), (1.0, 'L')):
        p_b0 = p_pad7 + np.array([sd * 0.052, 0.008, -0.05])
        p_b1 = p_pad7 + np.array([sd * 0.078, 0.024, 0.28])
        st7.append(tube(f'coy_{sex}_pole_{tag}', [p_b0, p_b1], 0.009, P('coy_mesquite', 0.05), n=8, rigid_joint='Spine2'))
        st7.append(horn(f'coy_{sex}_plume_{tag}', [p_b1 - np.array([0.0, 0.0, 0.03]), p_b1 + np.array([sd * 0.018, 0.016, 0.13])],
                        0.026, 0.008, p_ostrich, n=10, rows=6, rigid_joint='Spine2'))
    entries.append(_coy_assemble(f'coy_{sex}_twin_ostrich_standards', 'Twin Dorsal Reed & Ostrich-Plume Standards', 'back',
                                 _mark_dorsal_parts(st7)))

    # -------------------------------------------------------------------------------------------------------
    # C-8: `impactite_glass_duelist` — Si / Kam Crater-Glass Champion
    # -------------------------------------------------------------------------------------------------------
    p_imp_brig = P('coy_buckskin', 0.06, [
        B('bottom', 0.0, 0.08, 'coy_jasper_brigandine', 'coy_jasper', 'coy_impactite', 0.08),
    ], [PN(0.0, 1.0, 'coy_jasper_brigandine', 'coy_jasper', 'coy_buckskin', 0.20)], fabric='leather.pteruges.studded')
    h8_bowl = _coyote_ear_notched_casque(f'coy_{sex}_imp_casque', P('coy_impactite', 0.03))
    h8_fin = crest(
        f'coy_{sex}_imp_crest', 0.085,
        P('coy_impactite', 0.02, [B('top', 0.0, 0.03, 'solid', 'coy_jasper')]),
        rows=5, cols=17, sweep=0.055, a0=-0.55, a1=1.45, thick=0.010, host_part=h8_bowl,
    )
    entries.append(_coy_assemble(f'coy_{sex}_impactite_crest_helm', 'Knapped Crater-Glass Sagittal War-Crest', 'head', [h8_bowl, h8_fin]))

    t8_vest, t8_col = _coyote_tunic(f'coy_{sex}_imp_vest', p_imp_brig, collar_paint=P('coy_impactite', 0.04), ease=0.024)
    t8_sash = _proud_coyote_sash(f'coy_{sex}_imp_straps', P('coy_impactite', 0.04), host_parts=[t8_vest], width=0.068, clearance=0.0100)
    t8_belt = _proud_coyote_belt(f'coy_{sex}_imp_belt', core.WAIST - 0.032, core.WAIST + 0.028, p_jasper, [t8_vest, t8_sash], clearance=0.0090, min_skin_ease=0.039, sacral_arch=0.030)
    p_j8, n_j8 = _anchor_on_part(t8_sash, chest_front(core.CHEST + 0.015, 0.030), sink=0.002)
    t8_boss = rosette(f'coy_{sex}_imp_jasperboss', p_j8 + n_j8 * 0.004, n_j8, np.array([1.0, 0.0, 0.0]), 0.038, p_jasper, n=14, thick=0.009)
    t8_boss.role = 'trinket'
    t8_boss.no_conform = True
    t8_ent = _coy_assemble(f'coy_{sex}_impactite_brigandine', 'Crater-Impactite & Red-Jasper War-Brigandine', 'torso', [t8_vest, t8_col, t8_sash, t8_belt, t8_boss])
    entries.append(t8_ent)
    entries.append(_coy_assemble(f'coy_{sex}_bronze_vambraces', 'Outlands Bronze & Red-Jasper Duelist Vambraces', 'gloves',
                                 _wrist_bracers(f'coy_{sex}_bronze_vambraces', p_bronze, f0=0.28, f1=0.92, ease=0.014, boss_paint=p_jasper)))
    entries.append(_coy_assemble(f'coy_{sex}_jasper_war_kilt', 'Tail-Split Jasper & Impactite Pteruges', 'legs',
                                 _dine_breech_kilt(f'coy_{sex}_jasper_war_kilt', p_jasper, p_raw, p_imp_brig, jagged=0.04, front_boss_paint=p_jasper)))
    entries.append(_coy_assemble(f'coy_{sex}_hock_guards', 'Impactite-Studded Buckskin Hock-Guards', 'feet',
                                 _paw_open_greaves(f'coy_{sex}_hock_guards', p_imp_brig, p_jasper, f_bot=0.09, f_top=0.58)))
    pad8, p_pad8 = _dorsal_pack_pad(f'coy_{sex}_macuahuitl_scabbard', t8_ent, p_raw, w_pad=0.16, h_pad=0.19)
    scab8 = tube(f'coy_{sex}_imp_scab', [p_pad8 + np.array([-0.065, 0.012, -0.12]), p_pad8 + np.array([0.075, 0.016, 0.14])], 0.034, P('coy_mesquite', 0.05), n=12, rigid_joint='Spine2')
    entries.append(_coy_assemble(f'coy_{sex}_macuahuitl_scabbard', 'Open-Cage Mesquite Impactite-Club Scabbard', 'back',
                                 _mark_dorsal_parts([pad8, scab8])))

    # -------------------------------------------------------------------------------------------------------
    # C-9: `lok_tierhound_gate_warden` — Lok-Hau Tierhound Pack-Master & Korona Gate-Warden
    # -------------------------------------------------------------------------------------------------------
    p_scale = P('coy_bronze', 0.04, [
        B('bottom', 0.0, 0.08, 'coy_bronze_scale', 'coy_verdigris', 'coy_bronze', 0.07),
    ], [PN(0.0, 1.0, 'coy_bronze_scale', 'coy_verdigris', 'coy_bronze', 0.18)], fabric='armor.lamellar.bronze')
    h9_casque = _coyote_ear_notched_casque(f'coy_{sex}_tierhound_bowl', p_bronze)
    h9_pl = _sagittal_plume(f'coy_{sex}_tierhound', h9_casque, p_verd, height=0.085, tilt_bk=0.04)
    entries.append(_coy_assemble(f'coy_{sex}_tierhound_bronze_helm', 'Ear-Notched Outlands Bronze Tierhound Casquetel', 'head', [h9_casque, h9_pl]))

    t9_cuir, t9_col = _coyote_tunic(f'coy_{sex}_warden_cuir', p_scale, collar_paint=p_verd, ease=0.025)
    t9_slv = _coyote_sleeves(f'coy_{sex}_warden_cuir', p_kilim_red, end='elbow', ease=0.015, ease_end=0.008)
    _pre_expand_trunk_for_sleeves(t9_cuir, t9_slv)
    t9_pld = [pauldron(f'coy_{sex}_warden_pld_{s[0]}', s, p_bronze) for s in (L, R)]
    t9_belt = _proud_coyote_belt(f'coy_{sex}_warden_belt', core.WAIST - 0.032, core.WAIST + 0.030, p_verd, [t9_cuir], clearance=0.0092, min_skin_ease=0.039, sacral_arch=0.030)
    pg9, ng9 = _anchor_on_part(t9_cuir, chest_front(core.CHEST + 0.025, 0.026), sink=0.002)
    t9_gorg = rosette(f'coy_{sex}_warden_boss', pg9 + ng9 * 0.004, ng9, np.array([1.0, 0.0, 0.0]), 0.050, p_verd, n=16, thick=0.009)
    t9_gorg.role = 'trinket'
    t9_gorg.no_conform = True
    t9_ent = _coy_assemble(f'coy_{sex}_bronze_scale_cuirass', 'Tierhound Cast-Bronze & Verdigris Scale Cuirass', 'torso',
                           [t9_cuir, t9_col] + t9_slv + t9_pld + [t9_belt, t9_gorg])
    entries.append(t9_ent)
    entries.append(_coy_assemble(f'coy_{sex}_bronze_splint_bracers', 'Articulated Bronze & Verdigris Splint Bracers', 'gloves',
                                 _wrist_bracers(f'coy_{sex}_bronze_splint_bracers', p_scale, f0=0.26, f1=0.92, ease=0.0145, boss_paint=p_verd)))
    entries.append(_coy_assemble(f'coy_{sex}_bronze_pteruges', 'Tail-Cleared Bronze Scale Hip-Pteruges', 'legs',
                                 _dine_breech_kilt(f'coy_{sex}_bronze_pteruges', p_verd, p_scale, p_kilim_red, jagged=0.04, front_boss_paint=p_bronze)))
    entries.append(_coy_assemble(f'coy_{sex}_bronze_hock_greaves', 'Fluted Outlands Bronze & Verdigris Hock-Greaves', 'feet',
                                 _paw_open_greaves(f'coy_{sex}_bronze_hock_greaves', p_bronze, p_verd, f_bot=0.09, f_top=0.60, ease=0.011)))
    cp9 = cape(f'coy_{sex}_gate_warden_capelet', core.WAIST + 0.09, p_kilim_red, stiff=0.36, back_push=0.022)
    entries.append(_coy_assemble(f'coy_{sex}_gate_warden_capelet', 'Tail-Clear Cochineal & Verdigris Shoulder-Capelet', 'back', [cp9]))

    # -------------------------------------------------------------------------------------------------------
    # C-10: `outlands_rifle_scout` — Si-Hau Trade-Rifle Scout
    # -------------------------------------------------------------------------------------------------------
    h10_band = _coyote_brow_circlet(f'coy_{sex}_scout_hb', p_turq, f0=0.64, f1=0.73)
    h10_brim = _coyote_sun_brim(f'coy_{sex}_scout_brim', h10_band, 0.104, P('coy_soot_hide', 0.07, fabric='cloth.felt.boiled'), droop=0.012)
    entries.append(_coy_assemble(f'coy_{sex}_scout_brimmed_hat', 'Ear-Clear Canyon Felt Sun-Brim & Turquoise Band', 'head', [h10_band, h10_brim]))

    t10_pon, t10_col = _coyote_tunic(f'coy_{sex}_scout_serape', p_canyon, collar_paint=p_turq, ease=0.024)
    t10_bal = _proud_coyote_sash(f'coy_{sex}_scout_bandolier', p_raw, host_parts=[t10_pon], width=0.070, clearance=0.0100)
    t10_belt = _proud_coyote_belt(f'coy_{sex}_scout_belt', core.WAIST - 0.032, core.WAIST + 0.028, p_turq, [t10_pon, t10_bal], clearance=0.0090, min_skin_ease=0.039, sacral_arch=0.030)
    t10_parts = [t10_pon, t10_col, t10_bal, t10_belt]
    for ic_s, z_s in enumerate(np.linspace(core.CHEST + 0.045, core.WAIST + 0.055, 4)):
        ps_c, ns_c = _anchor_on_part(t10_bal, chest_front(z_s, 0.032, x=-0.035 + 0.024 * ic_s), sink=0.002)
        cart_pt = blob(f'coy_{sex}_scout_cart_{ic_s}', ps_c + ns_c * 0.004, (0.015, 0.013, 0.032), p_bronze, n=8, rows=4, out=ns_c, role='trinket')
        cart_pt.no_conform = True
        t10_parts.append(cart_pt)
    t10_ent = _coy_assemble(f'coy_{sex}_bandolier_serape', 'Si-Hau Blanket Serape & Copper-Cartridge Bandolier', 'torso', t10_parts)
    entries.append(t10_ent)
    entries.append(_coy_assemble(f'coy_{sex}_shooter_wraps', 'Buckskin Rifleman Wrist-Wraps', 'gloves',
                                 _wrist_bracers(f'coy_{sex}_shooter_wraps', p_buck, f0=0.44, f1=0.92, boss_paint=p_turq)))
    entries.append(_coy_assemble(f'coy_{sex}_fringed_hip_leggings', 'Fringed Open-Seat Canyon Hip-Leggings', 'legs',
                                 _dine_breech_kilt(f'coy_{sex}_fringed_hip_leggings', p_turq, p_canyon, p_buck, z_apron_bot=core.CROTCH - 0.15, jagged=0.050, front_boss_paint=p_turq)))
    entries.append(_coy_assemble(f'coy_{sex}_canyon_stirrups', 'Strapped Rawhide Canyon Stirrup-Gaiters', 'feet',
                                 _paw_open_greaves(f'coy_{sex}_canyon_stirrups', p_raw, p_canyon, f_bot=0.08, f_top=0.50)))
    pad10, p_pad10 = _dorsal_pack_pad(f'coy_{sex}_powder_horn_pack', t10_ent, p_raw, w_pad=0.16, h_pad=0.18)
    ph10 = horn(f'coy_{sex}_powder_horn', [p_pad10 + np.array([-0.075, 0.010, 0.04]), p_pad10 + np.array([0.015, 0.018, -0.03]), p_pad10 + np.array([0.085, 0.008, 0.03])],
                0.034, 0.010, P('coy_bone', 0.04), n=12, rows=7, rigid_joint='Spine2')
    entries.append(_coy_assemble(f'coy_{sex}_powder_horn_pack', 'Carved Pronghorn Powder-Flask & Shot Pack', 'back',
                                 _mark_dorsal_parts([pad10, ph10])))

    # -------------------------------------------------------------------------------------------------------
    # C-11: `hum_contour_singer_priest` — Sacred Hum Contour-Singer Priest (SOLE ROADRUNNER FEATHER TIER!)
    # -------------------------------------------------------------------------------------------------------
    p_roadrunner = P('coy_runner_umb', 0.04, [
        B('bottom', 0.0, 0.08, 'coy_priest_roadrunner', 'coy_bone', 'coy_runner_umb', 0.08),
    ], [PN(0.0, 1.0, 'coy_priest_roadrunner', 'coy_bone', 'coy_runner_umb', 0.16)])
    p_sanctuary = P('coy_cotton_wht', 0.06, [
        B('bottom', 0.0, 0.09, 'coy_hum_contour', 'coy_turq', 'coy_cotton_wht', 0.09),
    ], [PN(0.18, 0.82, 'coy_hum_contour', 'coy_indigo', 'coy_cotton_wht', 0.22)], fabric='cloth.cotton.coarse')

    h11_circ = _coyote_brow_circlet(f'coy_{sex}_priest_circ', p_turq, f0=0.64, f1=0.74)
    h11_pl = _sagittal_plume(f'coy_{sex}_priest_rr', h11_circ, p_roadrunner, height=0.155, tilt_bk=0.04)
    entries.append(_coy_assemble(f'coy_{sex}_runner_feather_crown', 'Sacred Barred Roadrunner-Feather & Turquoise Crown', 'head', [h11_circ, h11_pl]))

    t11_tun, t11_stcol = _coyote_tunic(f'coy_{sex}_hum_tun', p_sanctuary, collar_paint=p_turq, ease=0.024)
    t11_slv = _coyote_sleeves(f'coy_{sex}_hum_tun', p_sanctuary, end='elbow', ease=0.015, ease_end=0.008)
    _pre_expand_trunk_for_sleeves(t11_tun, t11_slv)
    t11_disc = _proud_coyote_collar(f'coy_{sex}_hum_pec', 0.125, p_mosaic_disc, [t11_tun], drop=0.098, clearance=0.0102)
    t11_belt = _proud_coyote_belt(f'coy_{sex}_hum_sash', core.WAIST - 0.032, core.WAIST + 0.028, p_turq, [t11_tun], clearance=0.0092, min_skin_ease=0.038, sacral_arch=0.030)
    t11_ent = _coy_assemble(f'coy_{sex}_hum_stole_vestment', 'Sanctuary Cotton Tunic & Hum Contour-Wave Stole', 'torso',
                            [t11_tun, t11_stcol] + t11_slv + [t11_disc, t11_belt])
    entries.append(t11_ent)
    entries.append(_coy_assemble(f'coy_{sex}_jade_turquoise_cuffs', 'Turquoise & White-Shell Cantor Cuffs', 'gloves',
                                 _wrist_bracers(f'coy_{sex}_jade_turquoise_cuffs', p_turq, f0=0.46, f1=0.92, boss_paint=P('coy_cotton_wht', 0.03))))
    entries.append(_coy_assemble(f'coy_{sex}_sanctuary_split_skirt', 'Tail-Arched Sanctuary Cotton Split-Skirt', 'legs',
                                 _dine_breech_kilt(f'coy_{sex}_sanctuary_split_skirt', p_turq, p_sanctuary, p_mosaic_disc,
                                                   z_apron_bot=core.KNEE + 0.085, flare=0.095, front_boss_paint=p_turq)))
    entries.append(_coy_assemble(f'coy_{sex}_white_buck_anklets', 'White Buckskin & Shell-Rattle Ritual Anklets', 'feet',
                                 _paw_open_greaves(f'coy_{sex}_white_buck_anklets', p_sanctuary, p_turq, f_bot=0.08, f_top=0.44)))
    pad11, p_pad11 = _dorsal_pack_pad(f'coy_{sex}_runner_fan_halo', t11_ent, p_turq, w_pad=0.16, h_pad=0.17, z_center=core.CHEST + 0.015)
    halo11 = fan(f'coy_{sex}_runner_fan', 0.012, 0.23, 1.02, p_roadrunner, rows=8, cols=17,
                 center=p_pad11 + BACK_DIR * 0.004, up_vec=np.array([0.0, 0.30, 0.954]), side_vec=np.array([1.0, 0.0, 0.0]), rigid_joint='Spine2')
    entries.append(_coy_assemble(f'coy_{sex}_runner_fan_halo', 'Sacred Barred Roadrunner-Feather Dorsal Halo', 'back',
                                 _mark_dorsal_parts([pad11, halo11])))

    # -------------------------------------------------------------------------------------------------------
    # C-12: `five_fires_council_warleader` — Coyote King & Five-Fires Council Warleader
    # -------------------------------------------------------------------------------------------------------
    h12_casque = _coyote_ear_notched_casque(f'coy_{sex}_king_casque', p_mosaic_disc)
    h12_parts = [h12_casque, _sagittal_plume(f'coy_{sex}_king_crest', h12_casque, p_ostrich, height=0.165, tilt_bk=0.045)]
    for idx_f, ang_off in enumerate((-0.38, -0.19, 0.0, 0.19, 0.38)):
        d_f = -bk * math.cos(ang_off) + left * math.sin(ang_off)
        pf0, _ = _anchor_on_part(h12_casque, a + (b - a) * 0.70 + d_f * 0.11, sink=0.003)
        p_col = p_jasper if (idx_f % 2 == 1) else p_turq
        h12_parts.append(horn(f'coy_{sex}_king_fire_{idx_f}', [pf0, pf0 + up * (0.050 if idx_f == 2 else 0.036) + d_f * 0.008],
                              0.010, 0.003, p_col, n=8, rows=4, rigid_joint='Head'))
    entries.append(_coy_assemble(f'coy_{sex}_council_diadem', 'Five-Fires Turquoise & Bronze Ear-Framed War-Crown', 'head', h12_parts))

    t12_tun, t12_stcol = _coyote_tunic(f'coy_{sex}_king_tun', p_kilim_red, collar_paint=p_bronze, ease=0.025)
    t12_slv = _coyote_sleeves(f'coy_{sex}_king_tun', p_kilim_red, end='elbow', ease=0.015, ease_end=0.008)
    _pre_expand_trunk_for_sleeves(t12_tun, t12_slv)
    t12_pld = [pauldron(f'coy_{sex}_king_pld_{s[0]}', s, p_verd) for s in (L, R)]
    t12_col = _proud_coyote_collar(f'coy_{sex}_king_collar', 0.125, p_mosaic_disc, [t12_tun], drop=0.100, clearance=0.0104)
    t12_belt = _proud_coyote_belt(f'coy_{sex}_king_girdle', core.WAIST - 0.032, core.WAIST + 0.030, p_bronze, [t12_tun], clearance=0.0092, min_skin_ease=0.039, sacral_arch=0.030)
    pm12, nm12 = _anchor_on_part(t12_col, chest_front(core.CHEST + 0.045, 0.034), sink=0.002)
    t12_mir = rosette(f'coy_{sex}_king_mirror', pm12 + nm12 * 0.004, nm12, np.array([1.0, 0.0, 0.0]), 0.052, p_bronze, n=18, thick=0.009)
    t12_mir.role = 'trinket'
    t12_mir.no_conform = True
    t12_ent = _coy_assemble(f'coy_{sex}_chieftain_cuirass', 'Burnished Bronze Mirror-Pectoral & Cochineal War-Cuirass', 'torso',
                            [t12_tun, t12_stcol] + t12_slv + t12_pld + [t12_col, t12_belt, t12_mir])
    entries.append(t12_ent)
    entries.append(_coy_assemble(f'coy_{sex}_giltless_bronze_bracers', 'Turquoise-Inlaid Outlands Bronze Royal Vambraces', 'gloves',
                                 _wrist_bracers(f'coy_{sex}_giltless_bronze_bracers', p_bronze, f0=0.25, f1=0.92, ease=0.0145, boss_paint=p_turq)))
    entries.append(_coy_assemble(f'coy_{sex}_council_war_kilt', 'Tail-Clear Cochineal Kilim & Bronze Royal War-Kilt', 'legs',
                                 _dine_breech_kilt(f'coy_{sex}_council_war_kilt', p_bronze, p_scale, p_kilim_red, front_boss_paint=p_turq)))
    entries.append(_coy_assemble(f'coy_{sex}_turquoise_bronze_greaves', 'Turquoise-Inlaid Cast Bronze Royal Hock-Greaves', 'feet',
                                 _paw_open_greaves(f'coy_{sex}_turquoise_bronze_greaves', p_bronze, p_turq, f_bot=0.09, f_top=0.62, ease=0.011)))
    pad12, p_pad12 = _dorsal_pack_pad(f'coy_{sex}_great_ostrich_crest', t12_ent, p_bronze, w_pad=0.18, h_pad=0.19, z_center=core.CHEST + 0.015)
    fan12 = fan(f'coy_{sex}_king_ostrich_fan', 0.012, 0.26, 1.12, p_ostrich, rows=9, cols=19,
                center=p_pad12 + BACK_DIR * 0.004, up_vec=np.array([0.0, 0.28, 0.960]), side_vec=np.array([1.0, 0.0, 0.0]), rigid_joint='Spine2')
    entries.append(_coy_assemble(f'coy_{sex}_great_ostrich_crest', 'Towering Five-Fires Black-and-White Ostrich War-Crest', 'back',
                                 _mark_dorsal_parts([pad12, fan12])))

    return entries


# ===========================================================================================================
# 4. COMPLETE 12-TIER `coyote_men` PEOPLES ENTRY & MANIFEST VALIDATOR
# ===========================================================================================================
COYOTE_MEN_TIERS = [
    ['ham_valley_kilim_weaver',      0.13],
    ['tong_sunrise_antelope_runner', 0.12],
    ['si_sunset_canyon_tracker',     0.11],
    ['kam_peak_bronze_delver',       0.10],
    ['turquoise_mosaic_trader',      0.09],
    ['mesa_potter_mason',            0.08],
    ['prairie_lance_skirmisher',     0.10],
    ['impactite_glass_duelist',      0.07],
    ['lok_tierhound_gate_warden',    0.08],
    ['outlands_rifle_scout',         0.05],
    ['hum_contour_singer_priest',    0.04],
    ['five_fires_council_warleader', 0.03],
]

COYOTE_MEN_TIER_LABELS = {
    'ham_valley_kilim_weaver':      'Ham-Hau Valley Kilim Weaver',
    'tong_sunrise_antelope_runner': 'Tong-Hau Sunrise Pronghorn Runner',
    'si_sunset_canyon_tracker':     'Si-Hau Sunset Canyon Tracker',
    'kam_peak_bronze_delver':       'Kam-Hau Peak Bronze & Malachite Delver',
    'turquoise_mosaic_trader':      'Outlands Turquoise-Mosaic Caravan Factor',
    'mesa_potter_mason':            'Mesa Potter & cyContour Bone-Carver',
    'prairie_lance_skirmisher':     'Tong-Hau Prairie Lance Skirmisher',
    'impactite_glass_duelist':      'Crater-Impactite & Red-Jasper Duelist',
    'lok_tierhound_gate_warden':    'Lok-Hau Tierhound Pack-Master & Gate-Warden',
    'outlands_rifle_scout':         'Si-Hau Trade-Rifle Canyon Outrider',
    'hum_contour_singer_priest':    'Sacred Hum Contour-Singer Priest',
    'five_fires_council_warleader': 'Coyote King & Five-Fires Council Warleader',
}

_COYOTE_SPECS = [
    ('ham_valley_kilim_weaver',      'valley_sunbrim',        'valley_poncho',        'valley_wraps',           'split_kilt',            'turquoise_anklets',       'loom_batten_sling',     'ham_hau'),
    ('tong_sunrise_antelope_runner', 'sunrise_fillet',        'sunrise_harness',      'sinew_wristguards',      'buckskin_breechclout',  'prairie_shin_wraps',      'ostrich_bustle_quiver', 'tong_hau'),
    ('si_sunset_canyon_tracker',     'canyon_shade_cowl',     'canyon_serape',        'rawhide_bracers',        'tracker_chaps',         'silent_hock_wraps',       'gourd_camouflage_pack', 'si_hau'),
    ('kam_peak_bronze_delver',       'delver_brow_lamp',      'miner_jerkin',         'bronze_knuckle_wraps',   'canvas_kilt_apron',     'bronze_shin_splints',     'ore_hod_pack',          'kam_hau'),
    ('turquoise_mosaic_trader',      'trader_turban_ring',    'mosaic_mantle_tunic',  'silver_cuffs',           'pleated_breech_skirt',  'beaded_stirrups',         'trade_bundle_frame',    'ham_hau'),
    ('mesa_potter_mason',            'mason_bone_fillet',     'mason_wrap',           'clay_forearm_guards',    'adobe_work_kilt',       'yucca_anklets',           'painted_olla_sling',    'kam_hau'),
    ('prairie_lance_skirmisher',     'rawhide_ear_brow',      'ichcahuipilli',        'hide_vambraces',         'tasset_breechclout',    'rawhide_greaves',         'twin_ostrich_standards','tong_hau'),
    ('impactite_glass_duelist',      'impactite_crest_helm',  'impactite_brigandine', 'bronze_vambraces',       'jasper_war_kilt',       'hock_guards',             'macuahuitl_scabbard',   'si_hau'),
    ('lok_tierhound_gate_warden',    'tierhound_bronze_helm', 'bronze_scale_cuirass', 'bronze_splint_bracers',  'bronze_pteruges',       'bronze_hock_greaves',     'gate_warden_capelet',   'lok_hau'),
    ('outlands_rifle_scout',         'scout_brimmed_hat',     'bandolier_serape',     'shooter_wraps',          'fringed_hip_leggings',  'canyon_stirrups',         'powder_horn_pack',      'si_hau'),
    ('hum_contour_singer_priest',    'runner_feather_crown',  'hum_stole_vestment',   'jade_turquoise_cuffs',   'sanctuary_split_skirt', 'white_buck_anklets',      'runner_fan_halo',       'five_fires'),
    ('five_fires_council_warleader', 'council_diadem',        'chieftain_cuirass',    'giltless_bronze_bracers','council_war_kilt',      'turquoise_bronze_greaves','great_ostrich_crest',   'five_fires'),
]


def _coyote_outfits_for_sex(sex):
    out = {}
    for tid, h_s, t_s, g_s, l_s, f_s, b_s, reg in _COYOTE_SPECS:
        out[tid] = {
            'head': f'coy_{sex}_{h_s}',
            'torso': f'coy_{sex}_{t_s}',
            'gloves': f'coy_{sex}_{g_s}',
            'legs': f'coy_{sex}_{l_s}',
            'feet': f'coy_{sex}_{f_s}',
            'back': f'coy_{sex}_{b_s}',
            'region': reg,
        }
    return out


def build_coyote_men_peoples_entry():
    return {
        'id': 'coyote_men',
        'name': 'Coyote Men',
        'note': (
            'The Five Hum-Speaking Therian Nations of the SW Outer Rim Outlands (Ham-Hau, Tong-Hau, Si-Hau, '
            'Kam-Hau, Lok-Hau; LORE.md S6.18, S10; biomes/outlands/PLAN.md S6; kits/coyote/PLAN.md): '
            'canid-headed, brush-furred, digitigrade tailed therians (`coat: "coyote"`, `mods: ["mod_head_coyote", '
            '"mod_tail_coyote", "mod_legs_coyote"]`) wearing ear-clear `fits_beast` crowns, Diné/Mesoamerican '
            'tail-cleared split-kilts, paw-open stirrups/greaves, cast Outlands bronze, black crater-impactite '
            'glass, turquoise mosaic, warrior ostrich plumes, and priest-only roadrunner feathers (strictly zero gold; '
            '12 tiers at 100% M+F parity; tools/garments/cultures/coyote_men.py).'
        ),
        'coat': 'coyote',
        'mods': ['mod_head_coyote', 'mod_tail_coyote', 'mod_legs_coyote'],
        'ancestry': {
            'african': [0.20, 0.50],
            'asian': [0.20, 0.50],
            'caucasian': [0.10, 0.40],
        },
        'skin': ['#8a7262', '#6e5a4c', '#54463c'],
        'hair': ['#b08a5a', '#9a7a52', '#a08866', '#8a7058', '#7a6a5a', '#c2a27a'],
        'eyes': ['#c08a2a', '#a87020', '#8a6a2a', '#d0a040'],
        'grey': 0.60,
        'beard': 0.0,
        'morph': {
            'weight': [-0.80, -0.20],
            'muscle': [0.00, 0.60],
        },
        'styles': {
            'male': ['short02', 'spiky'],
            'female': ['short03', 'ponytail01'],
        },
        'style_share': 1,
        'tiers': COYOTE_MEN_TIERS,
        'tier_labels': COYOTE_MEN_TIER_LABELS,
        'outfits': {
            'male': _coyote_outfits_for_sex('m'),
            'female': _coyote_outfits_for_sex('f'),
        },
    }


def build_coyote_men_kit():
    entries = []
    with coyote_motif_scope():
        for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
            set_body(body_id)
            entries.extend(_build_all_coyote_tiers(sex))
    return entries


build_coyote_men_wardrobe = build_coyote_men_kit


def _validate_manifest(kit_entries, peoples_entry):
    share_sum = sum(sh for _, sh in peoples_entry['tiers'])
    assert abs(share_sum - 1.0) < 1e-9, f'Coyote Men shares sum to {share_sum}, expected 1.000'
    assert len(kit_entries) == 144, f'Expected 144 pieces (72 M + 72 F), got {len(kit_entries)}'
    assert peoples_entry['coat'] == 'coyote'
    assert peoples_entry['mods'] == ['mod_head_coyote', 'mod_tail_coyote', 'mod_legs_coyote']

    by_body_id = {}
    for ent in kit_entries:
        b_id, gid = ent.get('_body'), ent.get('id')
        assert b_id in ('mpfb_male', 'mpfb_female'), f'Invalid _body on {gid}'
        assert gid.startswith('coy_'), f'Piece {gid} must start with coy_'
        assert ent.get('culture') == 'coyote_men'
        if ent['slot'] == 'head':
            assert ent.get('fits_beast') is True, f'Headpiece {gid} missing fits_beast=True!'
            assert 'Human.lips' not in (ent.get('hide_parts') or []), f'Headpiece {gid} must have covers_face=False!'
        if ent['slot'] == 'torso' and any(k in gid for k in ('sunrise_harness', 'canyon_serape', 'mason_wrap')):
            assert ent.get('open_torso') is True, f'Bare-chested torso {gid} missing open_torso=True!'
            assert 'Human.nipple' not in (ent.get('hide_parts') or []), f'Bare-chested torso {gid} must not hide Human.nipple!'
        if ent['slot'] == 'legs':
            assert ent.get('loose') is True and not ent.get('legged'), f'Digitigrade legs kilt {gid} must be loose=True (legged=False)!'
        if ent['slot'] == 'feet':
            assert ent.get('hides', 0) <= 40, f'Paw-open feet {gid} hides {ent.get("hides")} tris (>40)!'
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
    kit_entries = build_coyote_men_kit()
    peoples_entry = build_coyote_men_peoples_entry()
    # Reuse local dorsal-cape conformity for gate_warden_capelet without touching shared files
    from garments.cultures.islanders import _conform_local_manifest_glbs
    _conform_local_manifest_glbs(kit_entries, peoples_entry)
    _validate_manifest(kit_entries, peoples_entry)

    manifest_path = CULTURES_DIR / 'coyote_men_manifest.json'
    manifest_path.write_text(json.dumps({
        'culture': 'coyote_men',
        'total_pieces': len(kit_entries),
        'kit_entries': kit_entries,
        'peoples_entry': peoples_entry,
    }, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = sum(1 for e in kit_entries if e['_body'] == 'mpfb_male')
    n_f = sum(1 for e in kit_entries if e['_body'] == 'mpfb_female')
    print(f'Successfully built {len(kit_entries)} Coyote Men pieces ({n_m} male, {n_f} female) across 12 tiers in {dt:.2f}s.')
    print(f'Saved manifest -> {manifest_path}')


if __name__ == '__main__':
    main()
