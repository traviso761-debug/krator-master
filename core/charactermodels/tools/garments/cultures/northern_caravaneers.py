"""Northern Rim & Skywatch Regional Pass Caravaneers Wardrobe Kit (`northern_pass_caravaneers`).

Builds all 10 symmetric M+F `npc_{m|f}_*` regional pass-trade tiers (`120` `.glb` + `120` `.morph.bin`
pieces across all 6 slots: `head`, `torso`, `gloves`, `legs`, `feet`, `back`) for Skywatch (`+3,817 m`),
Karavan-Pet, the Raja's Royal Subsidy Lifeline, the Southern Precision Guild Highway, the Serai Soda-Pan
Route, and the Boatmurder / Leng / Silent-Moot Northern Frontier Trail:

  N1  `royal_subsidy_purser`   (`0.12`) — Raja's Crown Stipend & Palm-Folio Purser
  N2  `cempu_yak_teamster`     (`0.16`) — Cempu Highland Yak-Wagon & Draft Teamster
  N3  `roketstad_optics_factor`(`0.10`) — Roketstad Precision Lens & Clockwork Guild Factor
  N4  `ardent_silk_guard`      (`0.12`) — Ardent Free-Clan Brigandine Convoy Escort
  N5  `matok_salvage_drover`   (`0.11`) — Boatmurder (Matok) Dam-Breach Alloy Salvage Drover
  N6  `serai_soda_factor`      (`0.10`) — Serai Soda-Lake Silk & Evaporite Salt Factor
  N7  `leng_qiviut_outlander`  (`0.09`) — Leng Birch-Tar & Qiviut Whiteout Pass Outlander
  N8  `silent_moot_broker`     (`0.07`) — NW Silent-Moot Truce-Quartz & Salt-Slab Broker
  N9  `pioneer_line_courier`   (`0.07`) — Pioneer Beacon-Line & Dynamo Relay Courier
  N10 `cut_contraband_smuggler`(`0.06`) — Cut & Scree-Pass Night Contraband Smuggler

Run standalone from `core/charactermodels` to compile all 120 pieces & emit `northern_caravaneers_manifest.json`:
    python -u tools/garments/cultures/northern_caravaneers.py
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
    Part, J, L, R, set_body, spine_at, first_hit,
    assemble_garment,
)
from garments.paint import P, B, PN, C, COTTON, WOOL, leathery
from garments.types.torso import torso_tube, stand_collar, collar_disc, band
from garments.types.armor import articulated_pauldron
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import head_landmarks_exact, brim, horn
from garments.types.accoutrements import blob, tube, rosette, strap


BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# CANONICAL NORTHERN PASS CARAVANEER PALETTE (`npc_*`) & VERIFIED ON-DISK PATTERN TEXTURE BINDINGS
# ===========================================================================================================
NPC_COLORS = {
    'npc_subsidy_crimson': (0.410, 0.038, 0.032),
    'npc_skarn_brass':     (0.755, 0.465, 0.078),
    'npc_sunboll_cream':   (0.885, 0.850, 0.765),
    'npc_yak_umber':       (0.185, 0.125, 0.082),
    'npc_oiled_moss':      (0.165, 0.195, 0.125),
    'npc_roket_navy':      (0.055, 0.088, 0.165),
    'npc_roket_slate':     (0.215, 0.245, 0.285),
    'npc_chamois_buff':    (0.745, 0.615, 0.395),
    'npc_falu_red':        (0.385, 0.068, 0.048),
    'npc_frieze_teal':     (0.055, 0.245, 0.255),
    'npc_tin_bronze':      (0.665, 0.475, 0.195),
    'npc_primer_red':      (0.495, 0.115, 0.075),
    'npc_hull_iron':       (0.225, 0.240, 0.265),
    'npc_tar_polymer':     (0.085, 0.092, 0.102),
    'npc_serai_silk':      (0.095, 0.285, 0.415),
    'npc_alkali_chalk':    (0.865, 0.855, 0.815),
    'npc_turq_runner':     (0.085, 0.515, 0.495),
    'npc_birchtar':        (0.042, 0.038, 0.036),
    'npc_qiviut_ivory':    (0.835, 0.785, 0.675),
    'npc_antler_bone':     (0.855, 0.815, 0.715),
    'npc_moot_alabaster':  (0.895, 0.895, 0.885),
    'npc_truce_slate':     (0.275, 0.305, 0.335),
    'npc_halite_rose':     (0.795, 0.505, 0.545),
    'npc_lineman_ochre':   (0.565, 0.375, 0.125),
    'npc_insul_porcelain': (0.905, 0.915, 0.905),
    'npc_copper_wire':     (0.685, 0.345, 0.165),
    'npc_night_soot':      (0.052, 0.050, 0.056),
    'npc_scree_ash':       (0.235, 0.225, 0.210),
    'npc_salvage_yellow':  (0.765, 0.585, 0.115),
}

_PAT_ROOT = REPO_ROOT / 'core' / 'materials' / 'patterns'
NPC_PATTERN_RELPATHS = {
    'npc_palm_stole':         'jimjam/jamtokku-palm-stole',
    'npc_shaft_ogee':         'jimjam/shaft-ogee',
    'npc_shaft_chevron':      'jimjam/shaft-chevron',
    'npc_basket_coil':        'common/basket-coil',
    'npc_streltsy_braid':     'republic/streltsy-ryasy-braid',
    'npc_triskelion_wool':    'republic/sword-triskelion-wool',
    'npc_falu_check':         'free-clans/falu-fir-check',
    'npc_highland_frieze':    'highlands/frieze-teal-gold',
    'npc_shipbreaker_rivet':  'bandits/shipbreaker-riveted-patchwork',
    'npc_port_primer':        'port/primer',
    'npc_aegean_silk':        'dilihan/aegean-jimjam-silk',
    'npc_hum_contour':        'korona/hum-contour-pitcher',
    'npc_turq_weave':         'coyote/turquoise-runner-weave',
    'npc_amur_mosaic':        'khaayken/amur-scroll-fur-mosaic',
    'npc_engraved_antler':    'khaayken/engraved-antler',
    'npc_shaft_tracery':      'jimjam/shaft-tracery',
    'npc_bronze_etched':      'historians/procrastinator-bronze-etched',
    'npc_circuit_strata':     'geomancers/circuit-strata-trim',
    'npc_tombstone_bezel':    'pylon/tombstone-bezel-trim',
    'npc_mudcloth_bandolier': 'bandits/desert-bandolier-mudcloth',
    'npc_roadsign_plaid':     'fellgang/roadsign-plaid-salvage',
}
_NPC_TEX_CACHE = {}

NPC_TIERS = [
    ['royal_subsidy_purser',    0.12],
    ['cempu_yak_teamster',      0.16],
    ['roketstad_optics_factor', 0.10],
    ['ardent_silk_guard',       0.12],
    ['matok_salvage_drover',    0.11],
    ['serai_soda_factor',       0.10],
    ['leng_qiviut_outlander',   0.09],
    ['silent_moot_broker',      0.07],
    ['pioneer_line_courier',    0.07],
    ['cut_contraband_smuggler', 0.06],
]

NPC_TIER_LABELS = {
    'royal_subsidy_purser':    "Raja's Royal Subsidy & Palm-Folio Purser",
    'cempu_yak_teamster':      'Cempu Highland Yak-Wagon & Draft Teamster',
    'roketstad_optics_factor': 'Roketstad Precision Lens & Clockwork Guild Factor',
    'ardent_silk_guard':       'Ardent Free-Clan Brigandine Convoy Escort',
    'matok_salvage_drover':    'Boatmurder (Matok) Alloy & Hull-Rivet Salvage Drover',
    'serai_soda_factor':       'Serai Soda-Lake Silk & Evaporite Salt Factor',
    'leng_qiviut_outlander':   'Leng Birch-Tar & Qiviut Whiteout Pass Outlander',
    'silent_moot_broker':      'NW Silent-Moot Truce-Quartz & Salt-Slab Broker',
    'pioneer_line_courier':    'Pioneer Beacon-Line & Dynamo Relay Courier',
    'cut_contraband_smuggler': 'Cut & Scree-Pass Night Contraband Smuggler',
}


def verify_all_npc_patterns():
    """Verify every bound `core/materials/patterns/.../albedo.jpg` resolves on disk and exceeds 2048 bytes."""
    for key, rel in NPC_PATTERN_RELPATHS.items():
        raw_p = _PAT_ROOT / rel / 'albedo.jpg'
        rp = paint_mod._resolve_lfs(raw_p)
        if not rp.is_file() or rp.stat().st_size <= 2048:
            raise FileNotFoundError(f'Pattern {key} ({raw_p} -> {rp}) missing or <= 2048 bytes!')


def _sample_npc_pattern(key, w, h, fg, bg, aspect=1.0, blend=0.28):
    if key not in _NPC_TEX_CACHE:
        rp = paint_mod._resolve_lfs(_PAT_ROOT / NPC_PATTERN_RELPATHS[key] / 'albedo.jpg')
        if not rp.is_file() or rp.stat().st_size <= 2048:
            raise FileNotFoundError(f'Unresolved LFS pattern {rp}')
        px = np.asarray(Image.open(rp).convert('RGB'), dtype=np.float32) / 255.0
        _NPC_TEX_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _NPC_TEX_CACHE[key]
    H, W = max(int(h), 1), max(int(w), 1)
    sh, sw = src.shape[:2]
    rx = max(1.0, round(max(aspect, 0.5) * 1.4))
    ry = max(1.0, round(1.4 / max(aspect, 0.5)))
    yy = ((np.linspace(0.0, ry, H, endpoint=False) % 1.0) * sh).astype(int) % sh
    xx = ((np.linspace(0.0, rx, W, endpoint=False) % 1.0) * sw).astype(int) % sw
    samp = src[np.ix_(yy, xx)].astype(np.float64)
    lum = 0.299 * samp[..., 0] + 0.587 * samp[..., 1] + 0.114 * samp[..., 2]
    p10, p90 = float(np.percentile(lum, 10)), float(np.percentile(lum, 90))
    t = np.clip((lum - p10) / max(p90 - p10, 0.06), 0.0, 1.0)[..., None]
    pal = np.asarray(bg)[None, None, :] * (1.0 - t) + np.asarray(fg)[None, None, :] * t
    return np.clip((1.0 - blend) * samp + blend * pal, 0.0, 1.0)


@contextmanager
def northern_caravaneers_motif_scope():
    verify_all_npc_patterns()
    orig_motif = paint_mod.motif
    added = []
    for k, v in NPC_COLORS.items():
        if k not in C:
            C[k] = v
            added.append(k)

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(':')[0] if isinstance(style, str) else ''
        if base in NPC_PATTERN_RELPATHS:
            return _sample_npc_pattern(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        for k in added:
            C.pop(k, None)


def _npc_assemble(gid, label, slot, parts, covers_hair=False, covers_face=False, open_torso=False, legged=False):
    ent = assemble_garment(
        gid, label, slot, 'northern_pass_caravaneers', parts,
        covers_hair=covers_hair, covers_face=covers_face,
        open_torso=open_torso, legged=legged,
    )
    ent['made_by'] = 'garments'
    if open_torso:
        ent['open_torso'] = True
        if 'hide_parts' in ent:
            ent['hide_parts'] = [hp for hp in ent['hide_parts'] if hp != 'Human.nipple']
    return ent


# ===========================================================================================================
# ZERO-FAULT GEOMETRY HELPERS (RUNBOOK & SPHERICAL SKULL DOME COMPLIANT)
# ===========================================================================================================
def _dense_surface_pts(host_parts):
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
    """Runbook §2.3: Pre-expand trunk armscyes BEFORE conforming shawls, sashes, baldrics, or belts."""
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


def _npc_sleeves(gid, paint, ease=0.016, ease_end=0.0078, rows=14, n=28):
    """Runbook §2.4: Tapered 28-col sleeves (`ease_end = 0.0078`) tucked cleanly inside cuffs/gloves/mitts."""
    out = []
    for s in (L, R):
        a, e, h = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
        path = [a, e, e + (h - e) * 0.84]
        out.append(limb_tube(
            f'{gid}_slv_{s[0]}', None, None, ease, paint, n=n, rows=rows,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.135, role='sleeve', side=s[0],
        ))
    return out


def _proud_shawl(name, width, paint, host_parts, drop=0.090, scallop=0.0, clearance=0.0098):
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
                if abs(py - float(c2_cl[1])) <= 0.065 and pz >= core.SHOULDER - 0.035:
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
            clr = clearance + 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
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


def _proud_crossed_sash(name, paint, host_parts, width=0.056, clearance=0.0098):
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.040]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        for r_i in range(R_s):
            clr = clearance + 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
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


def _proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0094):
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


def _centerline_medallion_or_buckle(name, z_pos, radius, paint, host_parts):
    """Runbook §3: Snap `|x| ~ 0` medallion/buckle onto narrow midline (`<= 12 mm`) so female cleavage never floats."""
    surf = _dense_surface_pts(host_parts)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    y_front = -0.140
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0] - float(c2[0])) <= 0.012) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.018) & (surf[:, 1] < -0.04)
        if not m.any():
            m = (np.abs(surf[:, 0] - float(c2[0])) <= 0.024) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.024) & (surf[:, 1] < -0.04)
        if m.any():
            y_front = float(np.percentile(surf[m, 1], 8))
    p_ctr = np.array([float(c2[0]), y_front - 0.0038, float(z_pos)], dtype=np.float64)
    pt = rosette(name, p_ctr, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]),
                 float(radius), paint, n=12, thick=0.012)
    pt.role = 'band'
    pt.no_conform = True
    return pt


def _centerline_buttons(gid, z_top, z_bot, count, paint, host_parts, radius=0.011):
    return [
        _centerline_medallion_or_buckle(f'{gid}_btn_{k}', zv, radius, paint, host_parts)
        for k, zv in enumerate(np.linspace(float(z_top), float(z_bot), max(int(count), 1)))
    ]


def _npc_cuff_wraps(gid, paint, f0=0.52, f1=0.95):
    """Runbook §2.4: 28-col cuffs (`+7.2..8.0 mm` proud over `0.0078` tapered sleeves, `< 17.5 mm` off bare wrist)."""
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
                c28.P[r_i] = ctr + d * ((nrm + 0.0035) / np.maximum(nrm, 1e-6))
            elif r_i == 0:
                c28.P[r_i] = ctr + d * ((nrm + 0.0080) / np.maximum(nrm, 1e-6))
            else:
                c28.P[r_i] = ctr + d * ((nrm + 0.0073) / np.maximum(nrm, 1e-6))
        out.append(c28)
    return out


def _npc_sealed_gloves(gid, cuff_paint, hand_paint, finger_paint=None, f0=0.48, ease=0.0152,
                       knuckle_paint=None, ring_paint=None):
    """Runbook §2.4: 28-col matched-skinning full gloves/mitts (`+7.4..8.2 mm` proud over `0.0078` sleeves, `< 17.5 mm`)."""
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
                    c28.P[r_i] = ctr + d * ((nrm + 0.0073) / np.maximum(nrm, 1e-6))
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


def _npc_trousers(gid, paint, ease=0.011, ease_end=0.0078, bag=0.004, cuff=None):
    """Runbook §3 (`Gate 7`): Tapered breeches/trousers (`ease_end = 0.0078`, `legged=True`, `z_top >= WAIST + 0.020`)."""
    cuff_use = (core.ANKLE + 0.026) if cuff is None else cuff
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cuff_use, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _npc_boots(gid, sole_paint, shaft_paint, cuff_paint=None, top=0.33, ease_top=0.0085):
    """Runbook §3 (`Gate 7` & `Gate 7B`): Proud boots (`+6.5..8.5 mm` over trousers, `<= 22 mm` flare, `y_min >= -0.002 m`)."""
    bt = list(boots(f'{gid}_ft', sole_paint, shaft_paint, top=top, ease_top=ease_top, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, 'P', None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], -0.0015)
    return bt


def _spherical_skull_dome(name, paint, f_brow=0.65, f_low=-0.09, ease=0.0180, crown_lift=0.0185,
                          bulge=0.0, rows=16, n=40):
    """Spherical center-fixed skull dome raycast (`f_brow >= 0.64`, `f_low = -0.09`, `covers_hair=True`):
    - Casts true 3D spherical rays from fixed cranial center `c_sph = a + (b - a) * 0.54` across the upper cranium
      so crown vertices NEVER shoot `> 25 mm` above `skull_apex` on either `mpfb_male` or `mpfb_female`!
    - Wraps down to `f_low = -0.09` across the occiput/nape (`0 px` `REAR_SCALP_BALD`) and clears eyeline (`f_brow >= 0.64`)."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.10, 0.645)
    ease_use = max(float(ease), 0.0165)
    z_skull_apex = float(core.CO[:, 2].max())
    z_cap_max = z_skull_apex + min(float(crown_lift), 0.0215)  # strictly <= +21.5 mm (< 25 mm!) above skull apex

    c_sph = a + (b - a) * 0.54
    h_top = first_hit(c_sph, up)
    r_top = (float(h_top) if (h_top is not None and 0.05 < h_top < 0.18) else 0.112) + min(float(crown_lift), 0.0195)
    apex = c_sph + up * r_top
    if float(apex[2]) > z_cap_max:
        apex[2] = z_cap_max

    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]

    f_rim = np.full(n, float(f_low), dtype=np.float64)
    half_span = 0.54 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = float(f_low) + (f_brow_use - float(f_low)) * (w ** 0.78)

    # Precompute rim points (row 0) and equatorial spherical radii at `c_sph`
    rim_pts = np.zeros((n, 3), dtype=np.float64)
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        he = first_hit(c_sph, d)
        r_eq[j] = (float(he) if (he is not None and 0.045 < he < 0.155) else 0.096) + ease_use
        f0 = float(f_rim[j])
        c_ray0 = a + (b - a) * max(f0, 0.18)
        h0 = first_hit(c_ray0, d)
        r0 = (float(h0) if (h0 is not None and 0.040 < h0 < 0.155) else (r_eq[j] - ease_use)) + ease_use
        rim_pts[j] = (a + (b - a) * f0) + d * r0

    # Convert each rim point into polar angle from `c_sph` relative to `up`
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    Q[0] = rim_pts
    for j, d in enumerate(ds):
        v0 = rim_pts[j] - c_sph
        z0_rel = float(np.dot(v0, up))
        r0_hor = float(np.dot(v0, d))
        phi0 = math.atan2(z0_rel, max(r0_hor, 1e-4))  # elevation angle at rim (`< 0` at nape, `> 0` at brow)
        phi_top = 0.5 * math.pi - 0.035

        for i in range(1, rows):
            u = i / float(rows - 1)
            phi = phi0 + (phi_top - phi0) * u
            # Lateral turban/cap fold swell fades to zero toward `phi_top` so apex height never lifts!
            lat_swell = float(bulge) * (math.sin(math.pi * min(1.0, max(0.0, (u - 0.12) / 0.76))) ** 0.90) * math.cos(max(0.0, phi))
            if phi < 0.04:
                # Below cranial equator (occiput / nape): horizontal cylindrical skull raycast blended into `c_sph`
                z_cur = float(c_sph[2]) + math.tan(phi) * r_eq[j] if phi > -0.65 else (float(rim_pts[j, 2]) + (float(c_sph[2]) - float(rim_pts[j, 2])) * (u / 0.45))
                z_cur = max(float(rim_pts[j, 2]), min(float(c_sph[2]) + 0.008, z_cur))
                f_eqv = (z_cur - float(a[2])) / max(float(b[2] - a[2]), 0.16)
                c_ray = a + (b - a) * max(f_eqv, 0.18)
                hh = first_hit(c_ray, d)
                rr = (float(hh) if (hh is not None and 0.040 < hh < 0.155) else (r_eq[j] - ease_use)) + ease_use + lat_swell
                pt = np.array([float(c_sph[0]), float(c_sph[1]), z_cur]) + d * rr
            else:
                # True center-fixed spherical dome raycast from `c_sph`!
                u_sph = d * math.cos(phi) + up * math.sin(phi)
                u_sph /= max(float(np.linalg.norm(u_sph)), 1e-9)
                hs = first_hit(c_sph, u_sph)
                rs_base = (float(hs) if (hs is not None and 0.045 < hs < 0.165) else (r_eq[j] - ease_use))
                # Blend radial clearance smoothly from `ease_use` at equator to `crown_lift` at apex
                s_top = math.sin(phi) ** 2
                clr_s = (1.0 - s_top) * ease_use + s_top * min(float(crown_lift), 0.0195)
                pt = c_sph + u_sph * (rs_base + clr_s) + d * lat_swell
            if float(pt[2]) > z_cap_max:
                pt[2] = z_cap_max
            Q[i, j] = pt

    Q[-1] = apex + (Q[-1] - apex) * 0.05
    Q[-1, :, 2] = np.minimum(Q[-1, :, 2], z_cap_max)
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _dorsal_pad(gid, pad_paint, size=(0.19, 0.042, 0.23), z_center=None, host_torso=None):
    """Runbook §1.2 & §3 Exact Two-Surface `_dorsal_pad` + Flush `5x7` `closed=False` Lashing-Mat Patch:
    - Inner face sits at `+12.0 mm` off bare back skin (`<= 18.0 mm` standalone check).
    - Outer mounting face sits at `>= +54.0 mm` off bare back skin AND `>= +14 mm` behind `host_torso`.
    - Includes a flush `5x7` `closed=False` lashing-mat patch (`rigid_joint='Spine2'`, `no_conform=True`, `role='drape'`)."""
    zc = (core.CHEST - 0.012) if z_center is None else float(z_center)
    hw = 0.5 * float(size[0])
    hh = 0.5 * float(size[2])

    sc_m = (
        (core.CO[:, 1] > 0.03)
        & (np.abs(core.CO[:, 0]) <= hw + 0.025)
        & (core.CO[:, 2] >= zc - hh - 0.045)
        & (core.CO[:, 2] <= zc + hh + 0.055)
    )
    y_bare_p95 = float(np.percentile(core.CO[sc_m, 1], 95)) if sc_m.any() else 0.115
    y_mount = y_bare_p95 + 0.055
    if host_torso is not None:
        ts = _dense_surface_pts(host_torso)
        if ts is not None and len(ts):
            tm = (
                (ts[:, 1] > 0.03)
                & (np.abs(ts[:, 0]) <= hw + 0.035)
                & (ts[:, 2] >= zc - hh - 0.045)
                & (ts[:, 2] <= zc + hh + 0.055)
            )
            if tm.any():
                y_mount = max(y_mount, float(np.percentile(ts[tm, 1], 98)) + 0.014)

    rows_p, n_half = 9, 8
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
            Q[r_i, n_half + j] = [xx, min(y_skin + 0.012, y_mount - 0.016), zz]

    pad = Part(f'{gid}_dorsal_pad', Q, True, ['body'] * rows_p, pad_paint, rigid_joint='Spine2', role='drape')
    pad.no_conform = True

    rows_m, cols_m = 5, 7
    Q_m = np.zeros((rows_m, cols_m, 3), dtype=np.float64)
    for rm in range(rows_m):
        uz = (rm / float(rows_m - 1) - 0.5) * 2.0
        for cm in range(cols_m):
            ux = (cm / float(cols_m - 1) - 0.5) * 2.0
            Q_m[rm, cm] = [ux * hw * 0.84, y_mount + 0.001 - 0.0022 * (ux * ux + uz * uz), zc - uz * hh * 0.84]
    lashmat = Part(f'{gid}_lashmat', Q_m, False, ['body'] * rows_m, pad_paint, rigid_joint='Spine2', role='drape')
    lashmat.no_conform = True

    return [pad, lashmat], np.array([0.0, y_mount, zc], dtype=np.float64)


def _dorsal_box(name, p_mount, dz, dx, width, height, depth, paint, sink=0.0030):
    """Rounded-rectangular strongbox/crate/hod/cask seated `-3 mm` into `p_mount` (`rigid_joint='Spine2'`, `role='drape'`)."""
    cy = float(p_mount[1]) + 0.5 * float(depth) - float(sink)
    c = np.array([float(p_mount[0]) + float(dx), cy, float(p_mount[2]) + float(dz)], dtype=np.float64)
    n = 16
    ring = []
    for ang in np.linspace(0.0, 2.0 * math.pi, n, endpoint=False):
        ca, sa = math.cos(ang), math.sin(ang)
        k = 0.82 * (1.0 / max(abs(ca), abs(sa))) + 0.18 * (1.0 / math.hypot(ca, sa))
        ring.append([-ca * k * width * 0.5, sa * k * depth * 0.5, 0.0])
    ring = np.array(ring, dtype=np.float64)
    rows = []
    for z_off, sc in (
        (height * 0.5, 0.04), (height * 0.5, 1.0), (height * 0.25, 1.0),
        (0.0, 1.0), (-height * 0.25, 1.0), (-height * 0.5, 1.0), (-height * 0.5, 0.04),
    ):
        rows.append(c + np.array([0.0, 0.0, z_off]) + ring * sc)
    pt = Part(name, np.array(rows), True, ['body'] * len(rows), paint, rigid_joint='Spine2', role='drape')
    pt.no_conform = True
    return pt, c


def _mount_blob_on_pad(name, p_mount, dz, dx, size, paint, sink=0.0030):
    """Seat `blob(..., out=BACK_DIR)` `-3.0 mm` into `p_mount` (`blob` rear hemisphere sits at `-0.125 * size[1]`)."""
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
            pt.rigid_joint = 'Spine2'
    return parts


def _long_coat_kit(gid, coat_paint, collar_paint, sleeve_paint, belt_paint,
                   shawl_paint=None, sash_paint=None, buckle_paint=None,
                   buttons_paint=None, medallion_paint=None, flare=0.062):
    """Single-wall long pass coat (`KNEE - 0.038` -> `long=True` + cloth skirt chains) with pre-expanded armscyes."""
    z_bot = core.KNEE - 0.038
    coat = torso_tube(f'{gid}_coat', z_bot, core.TOP - 0.004, ease=0.024, paint=coat_paint,
                      n=48, hang_from=core.WAIST - 0.02, flare=flare, rows=22)
    slvs = _npc_sleeves(gid, sleeve_paint)
    _pre_expand_trunk_for_sleeves(coat, slvs)
    hosts = [coat]
    extras = []
    if shawl_paint is not None:
        sh = _proud_shawl(f'{gid}_shawl', 0.118, shawl_paint, hosts, drop=0.090, scallop=0.008)
        extras.append(sh)
        hosts.append(sh)
    if sash_paint is not None:
        cs = _proud_crossed_sash(f'{gid}_sash', sash_paint, hosts)
        extras.append(cs)
        hosts.append(cs)
    belt = _proud_belt(f'{gid}_belt', core.WAIST - 0.046, core.WAIST + 0.026, belt_paint, hosts)
    extras.append(belt)
    if buckle_paint is not None:
        extras.append(_centerline_medallion_or_buckle(f'{gid}_buckle', float(belt.P[:, :, 2].mean()), 0.020, buckle_paint, [belt]))
    if buttons_paint is not None:
        extras.extend(_centerline_buttons(gid, core.CHEST + 0.02, core.WAIST + 0.055, 4, buttons_paint, hosts))
    if medallion_paint is not None:
        z_med = 0.58 * core.TOP + 0.42 * core.WAIST
        extras.append(_centerline_medallion_or_buckle(f'{gid}_medallion', z_med, 0.028, medallion_paint, hosts))
    return [coat, stand_collar(gid, collar_paint, high=0.028), *slvs, *extras], hosts


def _short_jerkin_kit(gid, trunk_paint, collar_paint, sleeve_paint, belt_paint,
                      shawl_paint=None, sash_paint=None, pauldron_paint=None, buckle_paint=None):
    """Single-wall waist-length brigandine/jerkin (`TOP - 0.004 .. WAIST - 0.058`, `ease=0.024`)."""
    jerkin = torso_tube(f'{gid}_jerkin', core.WAIST - 0.058, core.TOP - 0.004,
                        ease=0.024, paint=trunk_paint, n=48, rows=16)
    slvs = _npc_sleeves(gid, sleeve_paint)
    _pre_expand_trunk_for_sleeves(jerkin, slvs)
    hosts = [jerkin]
    extras = []
    if shawl_paint is not None:
        sh = _proud_shawl(f'{gid}_gorget', 0.116, shawl_paint, hosts, drop=0.086)
        extras.append(sh)
        hosts.append(sh)
    if sash_paint is not None:
        cs = _proud_crossed_sash(f'{gid}_baldric', sash_paint, hosts)
        extras.append(cs)
        hosts.append(cs)
    belt = _proud_belt(f'{gid}_belt', core.WAIST - 0.048, core.WAIST + 0.024, belt_paint, hosts)
    extras.append(belt)
    if buckle_paint is not None:
        extras.append(_centerline_medallion_or_buckle(f'{gid}_buckle', float(belt.P[:, :, 2].mean()), 0.021, buckle_paint, [belt]))
    if pauldron_paint is not None:
        for s_side in (L, R):
            p_list = articulated_pauldron(gid, s_side, pauldron_paint, trim_paint=collar_paint, lames=3, haute_piece=False, ease=0.024)
            a_p, e_p = J(s_side + 'Arm'), J(s_side + 'ForeArm')
            ax_u = (e_p - a_p) / max(float(np.linalg.norm(e_p - a_p)), 1e-6)
            x_lim = abs(float(a_p[0])) - 0.012
            for pt in p_list:
                P_n = pt.P.copy()
                for r_i in range(P_n.shape[0]):
                    for c_i in range(P_n.shape[1]):
                        v = P_n[r_i, c_i] - a_p
                        rad_v = v - ax_u * float(np.dot(v, ax_u))
                        rn = float(np.linalg.norm(rad_v))
                        if rn > 1e-6:
                            P_n[r_i, c_i] += (rad_v / rn) * 0.011
                        if abs(float(P_n[r_i, c_i, 0])) < x_lim:
                            P_n[r_i, c_i, 0] = math.copysign(x_lim, float(a_p[0]))
                pt.P = P_n
                extras.append(pt)
    return [jerkin, stand_collar(gid, collar_paint, high=0.028), *slvs, *extras], hosts


def _head_cockade(dome_pt, offset_dir, radius, paint, name):
    a_h, b_h, up_h, _, _, _, _, _, _, _ = head_landmarks_exact()
    c_mid = a_h + (b_h - a_h) * 0.68
    p_near = _nearest_pt(dome_pt.P.reshape(-1, 3), c_mid + offset_dir * 0.11)
    n_out = p_near - c_mid
    n_out /= max(float(np.linalg.norm(n_out)), 1e-6)
    ck = rosette(name, p_near + n_out * 0.0025, n_out, up_h, float(radius), paint,
                 n=12, thick=0.010, rigid_joint='Head')
    return ck


def _full_brim(name, f, width, paint, lift=0.012, n=40):
    br = brim(name, f, width, paint, ease=0.016, rows=5, n=n, lift=lift)
    br.rigid_joint = 'Head'
    return br


def _front_visor(name, f, width, paint, lift=0.008, span_rad=0.40 * math.pi, n=21):
    a_h, b_h, up_h, bk_h, lf_h, _, _, _, _, _ = head_landmarks_exact()
    c_v = a_h + (b_h - a_h) * float(f)
    angs = np.linspace(math.pi - span_rad, math.pi + span_rad, n)
    Q = np.zeros((5, n, 3), dtype=np.float64)
    for j, an in enumerate(angs):
        d = bk_h * math.cos(an) + lf_h * math.sin(an)
        h = first_hit(c_v, d)
        r0 = (float(h) if (h is not None and 0.045 < h < 0.155) else 0.098) + 0.0155
        taper = math.cos(0.5 * math.pi * (an - math.pi) / max(span_rad, 1e-4)) ** 0.65
        for k in range(5):
            s = k / 4.0
            Q[k, j] = c_v + d * (r0 + s * float(width) * taper) + up_h * (float(lift) * (s ** 1.4))
    return Part(name, Q, False, ['body'] * 5, paint, rigid_joint='Head')


# ===========================================================================================================
# 10 SYMMETRIC M+F NORTHERN PASS CARAVANEER TIERS (`120` PIECES)
# ===========================================================================================================
def _build_northern_caravaneers_for_sex(sex):
    entries = []
    a_h, b_h, up_h, bk_h, lf_h, _, f_ey, _, _, x_ey = head_landmarks_exact()
    fwd_h = -bk_h
    rgt_h = -lf_h

    brass_p   = P('npc_skarn_brass', 0.02, fabric='metal.gold')
    bronze_p  = P('npc_tin_bronze', 0.03, fabric='metal.bronze')
    iron_p    = P('npc_hull_iron', 0.04, fabric='metal.iron')
    copper_p  = P('npc_copper_wire', 0.03, fabric='metal.bronze')
    leather_p = leathery(P('saddle', 0.05, fabric='leather.cuir_bouilli'))
    dark_lth  = leathery(P('npc_birchtar', 0.05, fabric='leather.polished'))
    qiviut_p  = P('npc_qiviut_ivory', 0.05, fabric='fur.muskox')

    # -------------------------------------------------------------------------------------------------------
    # N1: `royal_subsidy_purser` (0.12) — patterns: `jamtokku-palm-stole`, `shaft-ogee`
    # -------------------------------------------------------------------------------------------------------
    p_n1_pagri = P('npc_subsidy_crimson', 0.03, [
        B('bottom', 0.0, 0.36, 'npc_palm_stole', 'npc_skarn_brass', 'npc_subsidy_crimson', 0.16),
        B('top', 0.0, 0.10, 'solid', 'npc_skarn_brass'),
    ], [PN(0.36, 0.90, 'npc_shaft_ogee', 'npc_skarn_brass', 'npc_subsidy_crimson', 0.18)], fabric='cloth.silk.slub')
    dome_n1 = _spherical_skull_dome(f'npc_{sex}_subsidy_pagri_dome', p_n1_pagri, f_brow=0.65, f_low=-0.09, bulge=0.024)
    kalgi_n1 = _head_cockade(dome_n1, fwd_h * 0.85 + rgt_h * 0.45, 0.018, brass_p, f'npc_{sex}_subsidy_pagri_kalgi')
    entries.append(_npc_assemble(f'npc_{sex}_subsidy_pagri', "Raja's Subsidy Brocade & Brass-Kalgi Pagri", 'head',
                                 [dome_n1, kalgi_n1], covers_hair=True))

    p_n1_postin = P('npc_subsidy_crimson', 0.04, [
        B('bottom', 0.0, 0.11, 'npc_palm_stole', 'npc_skarn_brass', 'npc_subsidy_crimson', 0.15),
        B('top', 0.0, 0.05, 'solid', 'npc_qiviut_ivory'),
    ], [PN(0.11, 0.94, 'npc_shaft_ogee', 'npc_sunboll_cream', 'npc_subsidy_crimson', 0.20)], fabric='cloth.quilted.diamond')
    p_n1_stole = P('npc_sunboll_cream', 0.03, [
        B('bottom', 0.0, 0.30, 'npc_palm_stole', 'npc_subsidy_crimson', 'npc_skarn_brass', 0.16),
    ], [PN(0.0, 1.0, 'npc_palm_stole', 'npc_subsidy_crimson', 'npc_sunboll_cream', 0.22)], fabric='cloth.brocade.damask')
    t_parts_n1, t_hosts_n1 = _long_coat_kit(
        f'npc_{sex}_subsidy_postin', p_n1_postin, qiviut_p, p_n1_postin, p_n1_stole,
        shawl_paint=p_n1_stole, sash_paint=p_n1_stole, buckle_paint=brass_p, buttons_paint=brass_p,
    )
    entries.append(_npc_assemble(f'npc_{sex}_subsidy_postin', "Sheepskin-Lined Royal Subsidy Postin & Palm-Stole", 'torso', t_parts_n1))

    p_n1_cuff = P('npc_subsidy_crimson', 0.04, [
        B('top', 0.0, 0.20, 'solid', 'npc_skarn_brass'),
        B('bottom', 0.0, 0.20, 'solid', 'npc_skarn_brass'),
    ], [PN(0.20, 0.80, 'npc_shaft_ogee', 'npc_skarn_brass', 'npc_subsidy_crimson', 0.22)], fabric='leather.polished')
    entries.append(_npc_assemble(f'npc_{sex}_seal_cuffs', 'Embossed Crown-Seal & Ogee Purser Cuffs', 'gloves',
                                 _npc_cuff_wraps(f'npc_{sex}_seal_cuffs', p_n1_cuff)))

    p_n1_legs = P('npc_sunboll_cream', 0.04, [
        B('bottom', 0.0, 0.12, 'npc_shaft_ogee', 'npc_subsidy_crimson', 'npc_sunboll_cream', 0.16),
    ], fabric=WOOL)
    entries.append(_npc_assemble(f'npc_{sex}_pass_churidar', 'Warm Woollen Highland Pass Churidar', 'legs',
                                 _npc_trousers(f'npc_{sex}_pass_churidar', p_n1_legs), legged=True))

    entries.append(_npc_assemble(f'npc_{sex}_brass_mojri_boots', 'Skarn-Brass Tipped Highland Mojri Riding Boots', 'feet',
                                 _npc_boots(f'npc_{sex}_brass_mojri_boots', brass_p, leather_p, cuff_paint=p_n1_stole, top=0.32)))

    b_gid_n1 = f'npc_{sex}_folio_strongbox'
    pads_n1, mnt_n1 = _dorsal_pad(b_gid_n1, leather_p, host_torso=t_hosts_n1)
    box_n1, c_bx1 = _dorsal_box(f'{b_gid_n1}_coffer', mnt_n1, dz=-0.015, dx=0.0, width=0.25, height=0.24, depth=0.115, paint=p_n1_postin)
    band_t1, _ = _dorsal_box(f'{b_gid_n1}_brass_lid', mnt_n1, dz=0.088, dx=0.0, width=0.258, height=0.045, depth=0.120, paint=brass_p)
    scroll_cyl1 = horn(f'{b_gid_n1}_folio_tube',
                       [c_bx1 + np.array([-0.115, 0.025, 0.132]), c_bx1 + np.array([0.115, 0.025, 0.132])],
                       0.030, 0.030, p_n1_stole, n=14, rows=6, rigid_joint='Spine2')
    seal_b1 = rosette(f'{b_gid_n1}_seal', c_bx1 + BACK_DIR * 0.060, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                      0.028, brass_p, n=12, thick=0.012, rigid_joint='Spine2')
    entries.append(_npc_assemble(b_gid_n1, 'Brass-Bound Crown Bullion & Palm-Folio Strongbox', 'back',
                                 [*pads_n1, *_lock_dorsal([box_n1, band_t1, scroll_cyl1, seal_b1])]))

    # -------------------------------------------------------------------------------------------------------
    # N2: `cempu_yak_teamster` (0.16) — patterns: `jimjam/shaft-chevron`, `common/basket-coil`
    # -------------------------------------------------------------------------------------------------------
    p_n2_cap = P('npc_yak_umber', 0.05, [
        B('bottom', 0.0, 0.38, 'npc_shaft_chevron', 'npc_sunboll_cream', 'npc_falu_red', 0.15),
    ], fabric='cloth.felt.boiled')
    dome_n2 = _spherical_skull_dome(f'npc_{sex}_yakfelt_cap_dome', p_n2_cap, f_brow=0.65, f_low=-0.09, bulge=0.012)
    brim_n2 = _full_brim(f'npc_{sex}_yakfelt_cap_cuff', 0.65, 0.024,
                         P('npc_falu_red', 0.04, [], [PN(0.0, 1.0, 'npc_shaft_chevron', 'npc_sunboll_cream', 'npc_falu_red', 0.22)], fabric=WOOL),
                         lift=0.016, n=40)
    entries.append(_npc_assemble(f'npc_{sex}_yakfelt_cap', 'Rolled-Brim Cempu Yak-Felt Teamster Cap', 'head',
                                 [dome_n2, brim_n2], covers_hair=True))

    p_n2_choga = P('npc_oiled_moss', 0.05, [
        B('bottom', 0.0, 0.12, 'npc_shaft_chevron', 'npc_sunboll_cream', 'npc_yak_umber', 0.16),
    ], [PN(0.12, 0.94, 'npc_basket_coil', 'npc_sunboll_cream', 'npc_oiled_moss', 0.22)], fabric='cloth.wool.fulled')
    p_n2_trim = P('npc_yak_umber', 0.05, [], [
        PN(0.0, 1.0, 'npc_shaft_chevron', 'npc_skarn_brass', 'npc_yak_umber', 0.20),
    ], fabric='fur.yak')
    t_parts_n2, t_hosts_n2 = _long_coat_kit(
        f'npc_{sex}_oiled_choga', p_n2_choga, p_n2_trim, p_n2_choga, p_n2_trim,
        shawl_paint=p_n2_trim, buckle_paint=bronze_p,
    )
    entries.append(_npc_assemble(f'npc_{sex}_oiled_choga', 'Oiled Yak-Wool Cempu Drover Choga & Rain-Mantle', 'torso', t_parts_n2))

    entries.append(_npc_assemble(f'npc_{sex}_trace_mitts', 'Greased Rawhide & Coiled-Hemp Draft Trace Mitts', 'gloves',
                                 _npc_sealed_gloves(f'npc_{sex}_trace_mitts', p_n2_trim, leather_p)))

    p_n2_tr = P('npc_yak_umber', 0.05, [
        B('bottom', 0.0, 0.26, 'npc_basket_coil', 'npc_sunboll_cream', 'npc_yak_umber', 0.18),
    ], fabric=WOOL)
    entries.append(_npc_assemble(f'npc_{sex}_puttee_trousers', 'Puttee-Bound Homespun Yak-Wool Trousers', 'legs',
                                 _npc_trousers(f'npc_{sex}_puttee_trousers', p_n2_tr), legged=True))

    entries.append(_npc_assemble(f'npc_{sex}_hobnail_klompen', 'Iron-Hobnailed Alder & Oiled-Hide Teamster Klompen Boots', 'feet',
                                 _npc_boots(f'npc_{sex}_hobnail_klompen', iron_p, leather_p, cuff_paint=p_n2_trim, top=0.31)))

    b_gid_n2 = f'npc_{sex}_yoke_coil_pack'
    p_coil = P('npc_chamois_buff', 0.04, [], [PN(0.0, 1.0, 'npc_basket_coil', 'npc_yak_umber', 'npc_chamois_buff', 0.22)], fabric='straw.reed.plaited')
    pads_n2, mnt_n2 = _dorsal_pad(b_gid_n2, p_n2_trim, host_torso=t_hosts_n2)
    sack_n2, c_sk2 = _mount_blob_on_pad(f'{b_gid_n2}_fodder_sack', mnt_n2, dz=-0.022, dx=0.0,
                                        size=(0.23, 0.11, 0.22), paint=p_coil)
    yoke_n2 = horn(f'{b_gid_n2}_yak_yoke',
                   [mnt_n2 + np.array([-0.165, 0.036, 0.092]), mnt_n2 + np.array([0.0, 0.048, 0.106]), mnt_n2 + np.array([0.165, 0.036, 0.092])],
                   0.022, 0.018, leather_p, n=12, rows=7, rigid_joint='Spine2')
    rope_n2 = rosette(f'{b_gid_n2}_rope_coil', c_sk2 + BACK_DIR * 0.052, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                      0.072, p_coil, n=16, thick=0.026, rigid_joint='Spine2')
    entries.append(_npc_assemble(b_gid_n2, 'Carved Yak-Yoke, Hemp Trace-Coil & Fodder Pack', 'back',
                                 [*pads_n2, *_lock_dorsal([sack_n2, yoke_n2, rope_n2])]))

    # -------------------------------------------------------------------------------------------------------
    # N3: `roketstad_optics_factor` (0.10) — patterns: `republic/streltsy-ryasy-braid`, `republic/sword-triskelion-wool`
    # -------------------------------------------------------------------------------------------------------
    p_n3_hat = P('npc_roket_navy', 0.03, [
        B('bottom', 0.0, 0.28, 'npc_streltsy_braid', 'npc_skarn_brass', 'npc_roket_navy', 0.18),
    ], fabric='cloth.felt.boiled')
    dome_n3 = _spherical_skull_dome(f'npc_{sex}_optics_tricorne_dome', p_n3_hat, f_brow=0.65, f_low=-0.09, bulge=0.010)
    # 3-cocked upturned Republic guild tricorne brim (keeps front sightline wide open!)
    brim_n3 = _full_brim(f'npc_{sex}_optics_tricorne_brim', 0.65, 0.056, p_n3_hat, lift=0.018, n=42)
    for r_b in range(1, brim_n3.P.shape[0]):
        u_b = r_b / float(brim_n3.P.shape[0] - 1)
        for j_b in range(brim_n3.P.shape[1]):
            an_b = 2.0 * math.pi * j_b / brim_n3.P.shape[1]
            cock = 0.5 + 0.5 * math.cos(3.0 * (an_b - math.pi))
            brim_n3.P[r_b, j_b, 2] += 0.028 * u_b * cock
    cockade_n3 = _head_cockade(dome_n3, lf_h * 0.85 + fwd_h * 0.45, 0.017, brass_p, f'npc_{sex}_optics_tricorne_cockade')
    entries.append(_npc_assemble(f'npc_{sex}_optics_tricorne', 'Roketstad Brass-Braid Precision Guild Tricorne', 'head',
                                 [dome_n3, brim_n3, cockade_n3], covers_hair=True))

    p_n3_surtout = P('npc_roket_navy', 0.03, [
        B('bottom', 0.0, 0.10, 'npc_streltsy_braid', 'npc_skarn_brass', 'npc_falu_red', 0.18),
        B('top', 0.0, 0.05, 'solid', 'npc_falu_red'),
    ], [PN(0.10, 0.94, 'npc_triskelion_wool', 'npc_roket_slate', 'npc_roket_navy', 0.22)], fabric='cloth.wool.fulled')
    p_n3_braid = P('npc_falu_red', 0.03, [], [
        PN(0.0, 1.0, 'npc_streltsy_braid', 'npc_skarn_brass', 'npc_falu_red', 0.22),
    ], fabric='metal.brass.braid')
    t_parts_n3, t_hosts_n3 = _long_coat_kit(
        f'npc_{sex}_vardo_surtout', p_n3_surtout, p_n3_braid, p_n3_surtout, dark_lth,
        shawl_paint=p_n3_surtout, sash_paint=p_n3_braid, buckle_paint=brass_p, buttons_paint=brass_p,
    )
    entries.append(_npc_assemble(f'npc_{sex}_vardo_surtout', 'Roketstad Guild Braided Wool Vardo Surtout', 'torso', t_parts_n3))

    p_n3_glv = leathery(P('npc_chamois_buff', 0.03, [B('top', 0.0, 0.16, 'solid', 'npc_roket_navy')], fabric='leather.buckskin'))
    entries.append(_npc_assemble(f'npc_{sex}_chamois_gloves', 'Buff Chamois-Leather Optical Lens-Handler Gloves', 'gloves',
                                 _npc_sealed_gloves(f'npc_{sex}_chamois_gloves', p_n3_braid, p_n3_glv)))

    p_n3_br = P('npc_roket_slate', 0.04, [], [
        PN(0.0, 1.0, 'npc_triskelion_wool', 'npc_roket_navy', 'npc_roket_slate', 0.18),
    ], fabric=WOOL)
    entries.append(_npc_assemble(f'npc_{sex}_republic_breeches', 'Tailored Roketstad Triskelion-Wool Guild Breeches', 'legs',
                                 _npc_trousers(f'npc_{sex}_republic_breeches', p_n3_br), legged=True))

    entries.append(_npc_assemble(f'npc_{sex}_gaiter_boots', 'Brass-Buttoned Republic Factor Gaiter Boots', 'feet',
                                 _npc_boots(f'npc_{sex}_gaiter_boots', dark_lth, dark_lth, cuff_paint=brass_p, top=0.34)))

    b_gid_n3 = f'npc_{sex}_lens_spring_crate'
    pads_n3, mnt_n3 = _dorsal_pad(b_gid_n3, dark_lth, host_torso=t_hosts_n3)
    crate_n3, c_cr3 = _dorsal_box(f'{b_gid_n3}_crate', mnt_n3, dz=-0.010, dx=0.0, width=0.24, height=0.25, depth=0.115, paint=leather_p)
    frame_n3, _ = _dorsal_box(f'{b_gid_n3}_brass_frame', mnt_n3, dz=0.088, dx=0.0, width=0.248, height=0.042, depth=0.120, paint=brass_p)
    lens_cell = rosette(f'{b_gid_n3}_lens_port', c_cr3 + BACK_DIR * 0.058, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                        0.046, P('turq', 0.02, [B('top', 0.0, 0.25, 'solid', 'npc_skarn_brass')], fabric='glass.moonglass.leaded'),
                        n=16, thick=0.016, rigid_joint='Spine2')
    entries.append(_npc_assemble(b_gid_n3, 'Brass-Sprung Velvet-Lined Optical Lens & Gear Crate', 'back',
                                 [*pads_n3, *_lock_dorsal([crate_n3, frame_n3, lens_cell])]))

    # -------------------------------------------------------------------------------------------------------
    # N4: `ardent_silk_guard` (0.12) — patterns: `free-clans/falu-fir-check`, `highlands/frieze-teal-gold`
    # -------------------------------------------------------------------------------------------------------
    p_n4_helm = P('npc_tin_bronze', 0.03, [
        B('bottom', 0.0, 0.24, 'npc_highland_frieze', 'npc_skarn_brass', 'npc_frieze_teal', 0.18),
    ], fabric='metal.bronze')
    dome_n4 = _spherical_skull_dome(f'npc_{sex}_koshki_burgonet_bowl', p_n4_helm, f_brow=0.66, f_low=-0.09, ease=0.0185)
    peak_n4 = _front_visor(f'npc_{sex}_koshki_burgonet_peak', 0.66, 0.038, bronze_p, lift=0.010)
    # Hinged cheek-guards framing temples/jaw without crossing front sightline
    ch_l4 = strap(f'npc_{sex}_koshki_cheek_L', [
        a_h + (b_h - a_h) * 0.56 + lf_h * 0.082 + fwd_h * 0.018,
        a_h + (b_h - a_h) * 0.18 + lf_h * 0.072 + fwd_h * 0.042,
    ], 0.028, bronze_p, rigid_joint='Head')
    ch_r4 = strap(f'npc_{sex}_koshki_cheek_R', [
        a_h + (b_h - a_h) * 0.56 + rgt_h * 0.082 + fwd_h * 0.018,
        a_h + (b_h - a_h) * 0.18 + rgt_h * 0.072 + fwd_h * 0.042,
    ], 0.028, bronze_p, rigid_joint='Head')
    boss_n4 = _head_cockade(dome_n4, fwd_h, 0.016, brass_p, f'npc_{sex}_koshki_brow_boss')
    entries.append(_npc_assemble(f'npc_{sex}_koshki_burgonet', 'Ardent Tin-Bronze & Teal-Frieze Koshki Burgonet', 'head',
                                 [dome_n4, peak_n4, ch_l4, ch_r4, boss_n4], covers_hair=True))

    p_n4_brig = P('npc_falu_red', 0.04, [
        B('bottom', 0.0, 0.14, 'npc_highland_frieze', 'npc_skarn_brass', 'npc_frieze_teal', 0.18),
    ], [PN(0.14, 0.94, 'npc_falu_check', 'npc_tin_bronze', 'npc_falu_red', 0.20)], fabric='armor.lamellar.bronze')
    p_n4_frieze = P('npc_frieze_teal', 0.03, [], [
        PN(0.0, 1.0, 'npc_highland_frieze', 'npc_skarn_brass', 'npc_frieze_teal', 0.22),
    ], fabric=WOOL)
    t_parts_n4, t_hosts_n4 = _short_jerkin_kit(
        f'npc_{sex}_falu_brigandine', p_n4_brig, bronze_p, p_n4_frieze, leather_p,
        shawl_paint=bronze_p, sash_paint=p_n4_frieze, pauldron_paint=bronze_p, buckle_paint=bronze_p,
    )
    entries.append(_npc_assemble(f'npc_{sex}_falu_brigandine', 'Falu-Check Wool & Cast-Bronze Convoy Brigandine', 'torso', t_parts_n4))

    entries.append(_npc_assemble(f'npc_{sex}_bronze_vambraces', 'Embossed Cast-Bronze & Teal-Frieze Convoy Vambraces', 'gloves',
                                 _npc_sealed_gloves(f'npc_{sex}_bronze_vambraces', bronze_p, leather_p, knuckle_paint=bronze_p)))

    p_n4_trews = P('npc_falu_red', 0.04, [], [
        PN(0.0, 1.0, 'npc_falu_check', 'npc_frieze_teal', 'npc_falu_red', 0.18),
    ], fabric=WOOL)
    entries.append(_npc_assemble(f'npc_{sex}_ardent_trews', 'Bias-Cut Falu-Fir-Check Highland Trews', 'legs',
                                 _npc_trousers(f'npc_{sex}_ardent_trews', p_n4_trews), legged=True))

    entries.append(_npc_assemble(f'npc_{sex}_crampon_boots', 'Bronze-Buckled Ardent Pass Crampon Boots', 'feet',
                                 _npc_boots(f'npc_{sex}_crampon_boots', bronze_p, leather_p, cuff_paint=p_n4_frieze, top=0.34)))

    b_gid_n4 = f'npc_{sex}_targe_bedroll'
    pads_n4, mnt_n4 = _dorsal_pad(b_gid_n4, leather_p, host_torso=t_hosts_n4)
    targe_n4 = rosette(f'{b_gid_n4}_targe', mnt_n4 + BACK_DIR * 0.014, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                       0.155, p_n4_frieze, n=22, thick=0.032, rigid_joint='Spine2')
    umb_n4 = rosette(f'{b_gid_n4}_umbo', mnt_n4 + BACK_DIR * 0.032, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                     0.046, bronze_p, n=14, thick=0.024, rigid_joint='Spine2')
    roll_n4 = horn(f'{b_gid_n4}_bedroll',
                   [mnt_n4 + np.array([-0.145, 0.022, 0.132]), mnt_n4 + np.array([0.145, 0.022, 0.132])],
                   0.038, 0.038, p_n4_trews, n=14, rows=6, rigid_joint='Spine2')
    entries.append(_npc_assemble(b_gid_n4, 'Bossed Bronze Highland Targe & Falu-Plaid Bedroll', 'back',
                                 [*pads_n4, *_lock_dorsal([targe_n4, umb_n4, roll_n4])]))

    # -------------------------------------------------------------------------------------------------------
    # N5: `matok_salvage_drover` (0.11) — patterns: `bandits/shipbreaker-riveted-patchwork`, `port/primer`
    # -------------------------------------------------------------------------------------------------------
    p_n5_helm = P('npc_primer_red', 0.04, [
        B('bottom', 0.0, 0.30, 'npc_shipbreaker_rivet', 'npc_hull_iron', 'npc_primer_red', 0.20),
    ], [PN(0.30, 1.0, 'npc_port_primer', 'npc_hull_iron', 'npc_primer_red', 0.22)], fabric='armor.salvage.tread_plate')
    dome_n5 = _spherical_skull_dome(f'npc_{sex}_hull_bascinet_hat_bowl', p_n5_helm, f_brow=0.65, f_low=-0.09, ease=0.0185)
    brim_n5 = _full_brim(f'npc_{sex}_hull_bascinet_hat_brim', 0.65, 0.042, iron_p, lift=0.010, n=38)
    entries.append(_npc_assemble(f'npc_{sex}_hull_bascinet_hat', 'Boatmurder Red-Primer Riveted Hull-Plate Kettle Hat', 'head',
                                 [dome_n5, brim_n5], covers_hair=True))

    p_n5_duster = P('npc_tar_polymer', 0.04, [
        B('bottom', 0.0, 0.12, 'npc_port_primer', 'npc_primer_red', 'npc_hull_iron', 0.20),
    ], [PN(0.12, 0.94, 'npc_shipbreaker_rivet', 'npc_hull_iron', 'npc_tar_polymer', 0.22)], fabric='cloth.oilskin.tarred_seams')
    p_n5_primer = P('npc_primer_red', 0.04, [], [
        PN(0.0, 1.0, 'npc_port_primer', 'npc_hull_iron', 'npc_primer_red', 0.24),
    ], fabric='metal.tin.patchwork')
    t_parts_n5, t_hosts_n5 = _long_coat_kit(
        f'npc_{sex}_polymer_duster', p_n5_duster, p_n5_primer, p_n5_duster, leather_p,
        shawl_paint=p_n5_primer, sash_paint=leather_p, buckle_paint=iron_p, buttons_paint=iron_p,
    )
    entries.append(_npc_assemble(f'npc_{sex}_polymer_duster', 'Boatmurder Tarred Polymer & Riveted Hull-Patch Duster', 'torso', t_parts_n5))

    entries.append(_npc_assemble(f'npc_{sex}_riveter_gloves', 'Riveted Foundry-Pigskin & Iron Hull-Breaker Gauntlets', 'gloves',
                                 _npc_sealed_gloves(f'npc_{sex}_riveter_gloves', p_n5_primer, leather_p, knuckle_paint=iron_p)))

    p_n5_dung = P('npc_hull_iron', 0.05, [], [
        PN(0.0, 1.0, 'npc_shipbreaker_rivet', 'npc_primer_red', 'npc_hull_iron', 0.20),
    ], fabric='cloth.canvas.duck.army')
    entries.append(_npc_assemble(f'npc_{sex}_canvas_dungarees', 'Reinforced Rivet-Patch Duck-Canvas Dungarees', 'legs',
                                 _npc_trousers(f'npc_{sex}_canvas_dungarees', p_n5_dung), legged=True))

    entries.append(_npc_assemble(f'npc_{sex}_steelplate_boots', 'Red-Primer Steel-Capped Salvage Drover Boots', 'feet',
                                 _npc_boots(f'npc_{sex}_steelplate_boots', iron_p, dark_lth, cuff_paint=p_n5_primer, top=0.33)))

    b_gid_n5 = f'npc_{sex}_salvage_rig_pack'
    pads_n5, mnt_n5 = _dorsal_pad(b_gid_n5, dark_lth, host_torso=t_hosts_n5)
    rig_box5, c_rg5 = _dorsal_box(f'{b_gid_n5}_hull_rack', mnt_n5, dz=-0.012, dx=0.0, width=0.23, height=0.25, depth=0.105, paint=p_n5_primer)
    cyl_l5 = tube(f'{b_gid_n5}_conduit_L', [c_rg5 + np.array([-0.085, 0.042, -0.12]), c_rg5 + np.array([-0.085, 0.042, 0.14])],
                  0.032, iron_p, n=12, rigid_joint='Spine2')
    cyl_r5 = tube(f'{b_gid_n5}_conduit_R', [c_rg5 + np.array([0.085, 0.042, -0.12]), c_rg5 + np.array([0.085, 0.042, 0.14])],
                  0.032, iron_p, n=12, rigid_joint='Spine2')
    entries.append(_npc_assemble(b_gid_n5, 'Dam-Breach Alloy Conduit & Red-Primer Salvage Pack', 'back',
                                 [*pads_n5, *_lock_dorsal([rig_box5, cyl_l5, cyl_r5])]))

    # -------------------------------------------------------------------------------------------------------
    # N6: `serai_soda_factor` (0.10) — patterns: `dilihan/aegean-jimjam-silk`, `korona/hum-contour-pitcher`, `coyote/turquoise-runner-weave`
    # -------------------------------------------------------------------------------------------------------
    p_n6_turb = P('npc_alkali_chalk', 0.03, [
        B('bottom', 0.0, 0.34, 'npc_turq_weave', 'npc_turq_runner', 'npc_serai_silk', 0.18),
    ], [PN(0.34, 1.0, 'npc_aegean_silk', 'npc_skarn_brass', 'npc_alkali_chalk', 0.22)], fabric='cloth.silk.shot')
    dome_n6 = _spherical_skull_dome(f'npc_{sex}_alkali_turban_dome', p_n6_turb, f_brow=0.65, f_low=-0.09, bulge=0.025)
    gem_n6 = _head_cockade(dome_n6, fwd_h, 0.017, P('npc_turq_runner', 0.02, fabric='beads.glass'), f'npc_{sex}_alkali_turban_gem')
    entries.append(_npc_assemble(f'npc_{sex}_alkali_turban', 'Serai Alkali-White Silk & Turquoise-Weave Turban', 'head',
                                 [dome_n6, gem_n6], covers_hair=True))

    p_n6_kaftan = P('npc_serai_silk', 0.03, [
        B('bottom', 0.0, 0.12, 'npc_turq_weave', 'npc_turq_runner', 'npc_alkali_chalk', 0.18),
        B('top', 0.0, 0.05, 'solid', 'npc_skarn_brass'),
    ], [PN(0.12, 0.94, 'npc_aegean_silk', 'npc_alkali_chalk', 'npc_serai_silk', 0.24)], fabric='cloth.silk.shot')
    p_n6_hum = P('npc_turq_runner', 0.03, [], [
        PN(0.0, 1.0, 'npc_hum_contour', 'npc_alkali_chalk', 'npc_turq_runner', 0.22),
    ], fabric='cloth.silk')
    p_n6_runner = P('npc_turq_runner', 0.03, [], [
        PN(0.0, 1.0, 'npc_turq_weave', 'npc_skarn_brass', 'npc_serai_silk', 0.22),
    ], fabric=WOOL)
    t_parts_n6, t_hosts_n6 = _long_coat_kit(
        f'npc_{sex}_gossamer_kaftan', p_n6_kaftan, p_n6_runner, p_n6_hum, p_n6_runner,
        shawl_paint=p_n6_hum, buckle_paint=brass_p,
    )
    entries.append(_npc_assemble(f'npc_{sex}_gossamer_kaftan', 'Aegean-Jimjam Silk & Turquoise-Runner Soda Factor Kaftan', 'torso', t_parts_n6))

    entries.append(_npc_assemble(f'npc_{sex}_silk_wraps', 'Alkali-Waxed Silk & Turquoise-Weave Wrist Wraps', 'gloves',
                                 _npc_cuff_wraps(f'npc_{sex}_silk_wraps', p_n6_runner)))

    p_n6_shw = P('npc_alkali_chalk', 0.04, [
        B('bottom', 0.0, 0.16, 'npc_hum_contour', 'npc_serai_silk', 'npc_alkali_chalk', 0.18),
    ], fabric=COTTON)
    entries.append(_npc_assemble(f'npc_{sex}_steppe_shalwar', 'Soda-Pan Linen & Hum-Contour Riding Shalwar', 'legs',
                                 _npc_trousers(f'npc_{sex}_steppe_shalwar', p_n6_shw, bag=0.006), legged=True))

    entries.append(_npc_assemble(f'npc_{sex}_camel_riding_boots', 'Turquoise-Welt Oiled Camel-Hide Riding Boots', 'feet',
                                 _npc_boots(f'npc_{sex}_camel_riding_boots', leather_p, leather_p, cuff_paint=p_n6_runner, top=0.33)))

    b_gid_n6 = f'npc_{sex}_silk_bale_caddy'
    pads_n6, mnt_n6 = _dorsal_pad(b_gid_n6, p_n6_runner, host_torso=t_hosts_n6)
    bale_lo6, c_bl6 = _mount_blob_on_pad(f'{b_gid_n6}_bale_lower', mnt_n6, dz=-0.048, dx=0.0,
                                         size=(0.24, 0.11, 0.13), paint=p_n6_kaftan)
    bale_hi6, _ = _mount_blob_on_pad(f'{b_gid_n6}_bale_upper', mnt_n6, dz=0.062, dx=0.0,
                                     size=(0.22, 0.10, 0.12), paint=p_n6_runner)
    jar_n6 = tube(f'{b_gid_n6}_soda_jar', [c_bl6 + np.array([0.0, 0.052, -0.02]), c_bl6 + np.array([0.0, 0.052, 0.13])],
                  0.032, p_n6_hum, n=12, rigid_joint='Spine2')
    entries.append(_npc_assemble(b_gid_n6, 'Corded Aegean-Silk Bales & Soda-Assay Amphora Caddy', 'back',
                                 [*pads_n6, *_lock_dorsal([bale_lo6, bale_hi6, jar_n6])]))

    # -------------------------------------------------------------------------------------------------------
    # N7: `leng_qiviut_outlander` (0.09) — patterns: `khaayken/amur-scroll-fur-mosaic`, `khaayken/engraved-antler`
    # -------------------------------------------------------------------------------------------------------
    p_n7_hood = P('npc_birchtar', 0.04, [
        B('bottom', 0.0, 0.34, 'npc_amur_mosaic', 'npc_qiviut_ivory', 'npc_yak_umber', 0.20),
    ], [PN(0.34, 1.0, 'npc_amur_mosaic', 'npc_qiviut_ivory', 'npc_birchtar', 0.22)], fabric='fur.caribou')
    p_n7_antler = P('npc_antler_bone', 0.03, [], [
        PN(0.0, 1.0, 'npc_engraved_antler', 'npc_birchtar', 'npc_antler_bone', 0.22),
    ], fabric='leather.polished')
    dome_n7 = _spherical_skull_dome(f'npc_{sex}_slit_goggle_hood_dome', p_n7_hood, f_brow=0.65, f_low=-0.09, bulge=0.016)
    # Carved engraved-antler snow-slit goggles resting proudly on fore-brow (`f ~ 0.72`, zero eyeline block!)
    c_gog = a_h + (b_h - a_h) * 0.72
    gog_pts = []
    for sx_g in (-1.0, 1.0):
        p_g = _nearest_pt(dome_n7.P.reshape(-1, 3), c_gog + lf_h * (x_ey * sx_g) + fwd_h * 0.10)
        n_g = p_g - c_gog
        n_g /= max(float(np.linalg.norm(n_g)), 1e-6)
        tag = 'L' if sx_g > 0 else 'R'
        gog_pts.append(rosette(f'npc_{sex}_slit_goggle_{tag}', p_g + n_g * 0.004, n_g, lf_h,
                               0.023, p_n7_antler, n=12, thick=0.012, rigid_joint='Head'))
    p_br_g = _nearest_pt(dome_n7.P.reshape(-1, 3), c_gog + fwd_h * 0.11)
    gog_pts.append(rosette(f'npc_{sex}_slit_goggle_bridge', p_br_g + fwd_h * 0.003, fwd_h, lf_h,
                           0.012, leather_p, n=10, thick=0.010, rigid_joint='Head'))
    entries.append(_npc_assemble(f'npc_{sex}_slit_goggle_hood', 'Leng Fur-Mosaic Blizzard Hood & Engraved-Antler Snow Goggles', 'head',
                                 [dome_n7, *gog_pts], covers_hair=True))

    p_n7_parka = P('npc_birchtar', 0.04, [
        B('bottom', 0.0, 0.15, 'npc_amur_mosaic', 'npc_qiviut_ivory', 'npc_yak_umber', 0.22),
    ], [PN(0.15, 0.94, 'npc_amur_mosaic', 'npc_qiviut_ivory', 'npc_birchtar', 0.20)], fabric='cloth.oilskin.tarred_seams')
    t_parts_n7, t_hosts_n7 = _long_coat_kit(
        f'npc_{sex}_birchtar_parka', p_n7_parka, qiviut_p, p_n7_parka, p_n7_antler,
        shawl_paint=qiviut_p, buckle_paint=p_n7_antler, buttons_paint=p_n7_antler,
    )
    entries.append(_npc_assemble(f'npc_{sex}_birchtar_parka', 'Birch-Tar Proofed Amur-Mosaic & Qiviut-Ruff Parka', 'torso', t_parts_n7))

    entries.append(_npc_assemble(f'npc_{sex}_muskox_mitts', 'Plush Muskox-Qiviut & Smoked-Caribou Arctic Mitts', 'gloves',
                                 _npc_sealed_gloves(f'npc_{sex}_muskox_mitts', qiviut_p, leather_p)))

    p_n7_leg = P('npc_yak_umber', 0.05, [], [
        PN(0.0, 1.0, 'npc_amur_mosaic', 'npc_qiviut_ivory', 'npc_yak_umber', 0.20),
    ], fabric='fur.caribou')
    entries.append(_npc_assemble(f'npc_{sex}_fur_leggings', 'Pieced Caribou & Amur-Scroll Winter Leggings', 'legs',
                                 _npc_trousers(f'npc_{sex}_fur_leggings', p_n7_leg), legged=True))

    entries.append(_npc_assemble(f'npc_{sex}_crampon_mukluks', 'Engraved-Antler Crampon & Qiviut-Cuff Mukluks', 'feet',
                                 _npc_boots(f'npc_{sex}_crampon_mukluks', p_n7_antler, leather_p, cuff_paint=qiviut_p, top=0.35)))

    b_gid_n7 = f'npc_{sex}_tea_qiviut_frame'
    pads_n7, mnt_n7 = _dorsal_pad(b_gid_n7, qiviut_p, host_torso=t_hosts_n7)
    q_bale7, c_qb7 = _mount_blob_on_pad(f'{b_gid_n7}_qiviut_bale', mnt_n7, dz=0.032, dx=0.0,
                                        size=(0.25, 0.12, 0.16), paint=qiviut_p)
    tea_bx7, _ = _dorsal_box(f'{b_gid_n7}_brick_tea', mnt_n7, dz=-0.088, dx=0.0, width=0.22, height=0.10, depth=0.105, paint=p_n7_hood)
    ant_bar7 = horn(f'{b_gid_n7}_larch_bow',
                    [c_qb7 + np.array([-0.095, 0.022, 0.052]), c_qb7 + np.array([0.0, 0.032, 0.072]), c_qb7 + np.array([0.095, 0.022, 0.052])],
                    0.018, 0.018, p_n7_antler, n=10, rows=6, rigid_joint='Spine2')
    entries.append(_npc_assemble(b_gid_n7, 'Steamed-Larch Qiviut Bale & Brick-Tea Pack Frame', 'back',
                                 [*pads_n7, *_lock_dorsal([q_bale7, tea_bx7, ant_bar7])]))

    # -------------------------------------------------------------------------------------------------------
    # N8: `silent_moot_broker` (0.07) — patterns: `jimjam/shaft-tracery`, `historians/procrastinator-bronze-etched`
    # -------------------------------------------------------------------------------------------------------
    p_n8_hat = P('npc_moot_alabaster', 0.03, [
        B('bottom', 0.0, 0.30, 'npc_bronze_etched', 'npc_skarn_brass', 'npc_truce_slate', 0.20),
    ], fabric='cloth.felt.boiled')
    dome_n8 = _spherical_skull_dome(f'npc_{sex}_cairn_felt_hat_dome', p_n8_hat, f_brow=0.65, f_low=-0.09, bulge=0.012)
    brim_n8 = _full_brim(f'npc_{sex}_cairn_felt_hat_brim', 0.65, 0.054, p_n8_hat, lift=0.014, n=42)
    quartz_p = P('white', 0.01, fabric='ceramic.mask.porcelain')
    q_badge8 = _head_cockade(dome_n8, fwd_h, 0.018, quartz_p, f'npc_{sex}_cairn_quartz_badge')
    entries.append(_npc_assemble(f'npc_{sex}_cairn_felt_hat', 'Chalk-Felt & Truce-Quartz Silent-Moot Broker Hat', 'head',
                                 [dome_n8, brim_n8, q_badge8], covers_hair=True))

    p_n8_mantle = P('npc_moot_alabaster', 0.03, [
        B('bottom', 0.0, 0.12, 'npc_bronze_etched', 'npc_skarn_brass', 'npc_truce_slate', 0.20),
    ], [PN(0.12, 0.94, 'npc_shaft_tracery', 'npc_truce_slate', 'npc_moot_alabaster', 0.20)], fabric='cloth.wool.fulled')
    p_n8_etched = P('npc_tin_bronze', 0.03, [], [
        PN(0.0, 1.0, 'npc_bronze_etched', 'npc_skarn_brass', 'npc_truce_slate', 0.24),
    ], fabric='metal.bronze')
    t_parts_n8, t_hosts_n8 = _long_coat_kit(
        f'npc_{sex}_truce_mantle', p_n8_mantle, p_n8_etched, p_n8_mantle, p_n8_etched,
        shawl_paint=p_n8_etched, sash_paint=p_n8_etched, buckle_paint=brass_p, medallion_paint=quartz_p,
    )
    entries.append(_npc_assemble(f'npc_{sex}_truce_mantle', 'Silent-Moot Tracery Wool & Etched-Bronze Truce Mantle', 'torso', t_parts_n8))

    p_n8_cuff = P('npc_moot_alabaster', 0.03, [
        B('top', 0.0, 0.22, 'solid', 'npc_tin_bronze'),
        B('bottom', 0.0, 0.22, 'solid', 'npc_tin_bronze'),
    ], [PN(0.22, 0.78, 'npc_shaft_tracery', 'npc_truce_slate', 'npc_moot_alabaster', 0.20)], fabric='cloth.linen.sea')
    entries.append(_npc_assemble(f'npc_{sex}_linen_cuffs', 'Sunboll-Linen & Etched-Bronze Moot Tally Cuffs', 'gloves',
                                 _npc_cuff_wraps(f'npc_{sex}_linen_cuffs', p_n8_cuff)))

    p_n8_br = P('npc_truce_slate', 0.04, [
        B('bottom', 0.0, 0.14, 'npc_shaft_tracery', 'npc_moot_alabaster', 'npc_truce_slate', 0.18),
    ], fabric=WOOL)
    entries.append(_npc_assemble(f'npc_{sex}_alpine_breeches', 'Slate-Wool Silent-Moot Alpine Breeches', 'legs',
                                 _npc_trousers(f'npc_{sex}_alpine_breeches', p_n8_br), legged=True))

    entries.append(_npc_assemble(f'npc_{sex}_felt_snowboots', 'Boiled White-Felt & Bronze-Welt Valenki Snowboots', 'feet',
                                 _npc_boots(f'npc_{sex}_felt_snowboots', leather_p, p_n8_hat, cuff_paint=p_n8_etched, top=0.35)))

    b_gid_n8 = f'npc_{sex}_salt_slab_hod'
    pads_n8, mnt_n8 = _dorsal_pad(b_gid_n8, p_n8_etched, host_torso=t_hosts_n8)
    hod_n8, c_hd8 = _dorsal_box(f'{b_gid_n8}_cedar_hod', mnt_n8, dz=-0.020, dx=0.0, width=0.23, height=0.23, depth=0.105, paint=leather_p)
    slab1_8, _ = _dorsal_box(f'{b_gid_n8}_halite_slab_1', mnt_n8, dz=0.082, dx=-0.042, width=0.095, height=0.11, depth=0.075,
                             paint=P('npc_halite_rose', 0.03, fabric='stone.ammolite.opalshell'))
    slab2_8, _ = _dorsal_box(f'{b_gid_n8}_quartz_slab_2', mnt_n8, dz=0.086, dx=0.046, width=0.092, height=0.11, depth=0.075,
                             paint=quartz_p)
    seal_8 = rosette(f'{b_gid_n8}_moot_disc', c_hd8 + BACK_DIR * 0.055, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                     0.038, p_n8_etched, n=14, thick=0.014, rigid_joint='Spine2')
    entries.append(_npc_assemble(b_gid_n8, 'Cedar & Etched-Bronze Halite-Slab Barter Hod', 'back',
                                 [*pads_n8, *_lock_dorsal([hod_n8, slab1_8, slab2_8, seal_8])]))

    # -------------------------------------------------------------------------------------------------------
    # N9: `pioneer_line_courier` (0.07) — patterns: `geomancers/circuit-strata-trim`, `pylon/tombstone-bezel-trim`
    # -------------------------------------------------------------------------------------------------------
    p_n9_cap = P('npc_lineman_ochre', 0.04, [
        B('bottom', 0.0, 0.30, 'npc_tombstone_bezel', 'npc_copper_wire', 'npc_tar_polymer', 0.20),
    ], fabric='cloth.canvas.oiled')
    dome_n9 = _spherical_skull_dome(f'npc_{sex}_lineman_cap_dome', p_n9_cap, f_brow=0.65, f_low=-0.09, bulge=0.010)
    visor_n9 = _front_visor(f'npc_{sex}_lineman_cap_visor', 0.65, 0.036, copper_p, lift=0.009)
    porc_p = P('npc_insul_porcelain', 0.02, [B('top', 0.0, 0.22, 'solid', 'npc_copper_wire')], fabric='ceramic.mask.porcelain')
    lamp_n9 = _head_cockade(dome_n9, fwd_h, 0.017, porc_p, f'npc_{sex}_lineman_cap_insul')
    entries.append(_npc_assemble(f'npc_{sex}_lineman_cap', 'Oiled-Canvas & Copper-Visor Pioneer Lineman Cap', 'head',
                                 [dome_n9, visor_n9, lamp_n9], covers_hair=True))

    p_n9_jerkin = P('npc_lineman_ochre', 0.04, [
        B('bottom', 0.0, 0.14, 'npc_tombstone_bezel', 'npc_copper_wire', 'npc_tar_polymer', 0.20),
    ], [PN(0.14, 0.94, 'npc_circuit_strata', 'npc_copper_wire', 'npc_lineman_ochre', 0.22)], fabric='cloth.quilted.channel')
    p_n9_bezel = P('npc_tar_polymer', 0.03, [], [
        PN(0.0, 1.0, 'npc_tombstone_bezel', 'npc_copper_wire', 'npc_tar_polymer', 0.22),
    ], fabric='rubber.tyre')
    t_parts_n9, t_hosts_n9 = _short_jerkin_kit(
        f'npc_{sex}_insulated_jerkin', p_n9_jerkin, p_n9_bezel, p_n9_jerkin, p_n9_bezel,
        shawl_paint=p_n9_bezel, sash_paint=copper_p, buckle_paint=copper_p,
    )
    entries.append(_npc_assemble(f'npc_{sex}_insulated_jerkin', 'Rubberized Circuit-Strata Insulated Lineman Jerkin', 'torso', t_parts_n9))

    entries.append(_npc_assemble(f'npc_{sex}_insulator_gloves', 'Dielectric Rubber & Copper-Cuff Lineman Gauntlets', 'gloves',
                                 _npc_sealed_gloves(f'npc_{sex}_insulator_gloves', copper_p, p_n9_bezel)))

    p_n9_jodh = P('npc_tar_polymer', 0.04, [], [
        PN(0.0, 1.0, 'npc_circuit_strata', 'npc_lineman_ochre', 'npc_tar_polymer', 0.18),
    ], fabric='cloth.canvas.oiled')
    entries.append(_npc_assemble(f'npc_{sex}_courier_jodhpurs', 'Reinforced Circuit-Strata Line-Courier Jodhpurs', 'legs',
                                 _npc_trousers(f'npc_{sex}_courier_jodhpurs', p_n9_jodh, bag=0.006), legged=True))

    entries.append(_npc_assemble(f'npc_{sex}_climber_boots', 'Copper-Gaff Pioneer Pole-Climber Boots', 'feet',
                                 _npc_boots(f'npc_{sex}_climber_boots', copper_p, dark_lth, cuff_paint=p_n9_cap, top=0.34)))

    b_gid_n9 = f'npc_{sex}_wire_spool_dynamo'
    pads_n9, mnt_n9 = _dorsal_pad(b_gid_n9, p_n9_bezel, host_torso=t_hosts_n9)
    dyn_n9, c_dy9 = _dorsal_box(f'{b_gid_n9}_dynamo_case', mnt_n9, dz=-0.025, dx=0.0, width=0.22, height=0.21, depth=0.105, paint=p_n9_bezel)
    spool_n9 = rosette(f'{b_gid_n9}_copper_spool', c_dy9 + BACK_DIR * 0.056, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                       0.068, copper_p, n=18, thick=0.032, rigid_joint='Spine2')
    ins_l9 = tube(f'{b_gid_n9}_insul_L', [c_dy9 + np.array([-0.068, 0.015, 0.095]), c_dy9 + np.array([-0.068, 0.015, 0.175])],
                  0.022, porc_p, n=12, rigid_joint='Spine2')
    ins_r9 = tube(f'{b_gid_n9}_insul_R', [c_dy9 + np.array([0.068, 0.015, 0.095]), c_dy9 + np.array([0.068, 0.015, 0.175])],
                  0.022, porc_p, n=12, rigid_joint='Spine2')
    entries.append(_npc_assemble(b_gid_n9, 'Field Hand-Crank Dynamo, Copper Wire Spool & HV Insulators', 'back',
                                 [*pads_n9, *_lock_dorsal([dyn_n9, spool_n9, ins_l9, ins_r9])]))

    # -------------------------------------------------------------------------------------------------------
    # N10: `cut_contraband_smuggler` (0.06) — patterns: `bandits/desert-bandolier-mudcloth`, `fellgang/roadsign-plaid-salvage`
    # -------------------------------------------------------------------------------------------------------
    p_n10_cowl = P('npc_night_soot', 0.04, [
        B('bottom', 0.0, 0.32, 'npc_mudcloth_bandolier', 'npc_sunboll_cream', 'npc_night_soot', 0.20),
    ], fabric='cloth.tent.black')
    dome_n10 = _spherical_skull_dome(f'npc_{sex}_night_cowl_dome', p_n10_cowl, f_brow=0.645, f_low=-0.09, bulge=0.018)
    entries.append(_npc_assemble(f'npc_{sex}_night_cowl', 'Soot-Dyed Mudcloth Night-Pass Smuggler Cowl', 'head',
                                 [dome_n10], covers_hair=True))

    p_n10_coat = P('npc_night_soot', 0.04, [
        B('bottom', 0.0, 0.13, 'npc_roadsign_plaid', 'npc_salvage_yellow', 'npc_falu_red', 0.22),
    ], [PN(0.13, 0.94, 'npc_mudcloth_bandolier', 'npc_scree_ash', 'npc_night_soot', 0.20)], fabric='cloth.canvas.oiled')
    p_n10_plaid = P('npc_scree_ash', 0.04, [], [
        PN(0.0, 1.0, 'npc_roadsign_plaid', 'npc_salvage_yellow', 'npc_night_soot', 0.24),
    ], fabric=WOOL)
    t_parts_n10, t_hosts_n10 = _long_coat_kit(
        f'npc_{sex}_false_lining_coat', p_n10_coat, p_n10_cowl, p_n10_coat, dark_lth,
        shawl_paint=p_n10_cowl, sash_paint=p_n10_plaid, buckle_paint=iron_p,
    )
    entries.append(_npc_assemble(f'npc_{sex}_false_lining_coat', 'False-Lined Mudcloth & Roadsign-Plaid Smuggler Coat', 'torso', t_parts_n10))

    entries.append(_npc_assemble(f'npc_{sex}_grip_wraps', 'Pitch-Corded Mudcloth & Rawhide Cliff-Grip Wraps', 'gloves',
                                 _npc_cuff_wraps(f'npc_{sex}_grip_wraps', p_n10_cowl)))

    p_n10_tr = P('npc_scree_ash', 0.05, [
        B('bottom', 0.0, 0.18, 'npc_roadsign_plaid', 'npc_salvage_yellow', 'npc_night_soot', 0.20),
    ], fabric='cloth.cotton.coarse')
    entries.append(_npc_assemble(f'npc_{sex}_scree_trousers', 'Patched Basalt-Grey Scree-Runner Trousers', 'legs',
                                 _npc_trousers(f'npc_{sex}_scree_trousers', p_n10_tr), legged=True))

    entries.append(_npc_assemble(f'npc_{sex}_muffled_boots', 'Felt-Muffled Rawhide Night-Pass Smuggler Boots', 'feet',
                                 _npc_boots(f'npc_{sex}_muffled_boots', dark_lth, p_n10_cowl, cuff_paint=p_n10_plaid, top=0.33)))

    b_gid_n10 = f'npc_{sex}_false_grain_cask'
    pads_n10, mnt_n10 = _dorsal_pad(b_gid_n10, p_n10_cowl, host_torso=t_hosts_n10)
    cask_10, c_ck10 = _mount_blob_on_pad(f'{b_gid_n10}_cask', mnt_n10, dz=-0.015, dx=0.0,
                                         size=(0.21, 0.13, 0.25), paint=leather_p)
    hoop_hi10 = rosette(f'{b_gid_n10}_hoop_top', c_ck10 + np.array([0.0, 0.012, 0.082]), np.array([0.0, 0.0, 1.0]),
                        np.array([1.0, 0.0, 0.0]), 0.088, iron_p, n=16, thick=0.016, rigid_joint='Spine2')
    hoop_lo10 = rosette(f'{b_gid_n10}_hoop_bot', c_ck10 + np.array([0.0, 0.012, -0.082]), np.array([0.0, 0.0, 1.0]),
                        np.array([1.0, 0.0, 0.0]), 0.088, iron_p, n=16, thick=0.016, rigid_joint='Spine2')
    tarp_10 = horn(f'{b_gid_n10}_tarp_roll',
                   [mnt_n10 + np.array([-0.105, 0.020, 0.102]), mnt_n10 + np.array([0.105, 0.020, 0.102])],
                   0.032, 0.032, p_n10_plaid, n=12, rows=6, rigid_joint='Spine2')
    entries.append(_npc_assemble(b_gid_n10, 'Iron-Hooped False-Bottom Grain Cask & Smuggler Tarp', 'back',
                                 [*pads_n10, *_lock_dorsal([cask_10, hoop_hi10, hoop_lo10, tarp_10])]))

    return entries


def _northern_caravaneers_outfits_for_sex(s):
    return {
        'royal_subsidy_purser': {
            'head': f'npc_{s}_subsidy_pagri',
            'torso': f'npc_{s}_subsidy_postin',
            'gloves': f'npc_{s}_seal_cuffs',
            'legs': f'npc_{s}_pass_churidar',
            'feet': f'npc_{s}_brass_mojri_boots',
            'back': f'npc_{s}_folio_strongbox',
            'region': 'skywatch_pass',
            'hold': {'L': 'abacus_ledger', 'R': 'lantern'},
        },
        'cempu_yak_teamster': {
            'head': f'npc_{s}_yakfelt_cap',
            'torso': f'npc_{s}_oiled_choga',
            'gloves': f'npc_{s}_trace_mitts',
            'legs': f'npc_{s}_puttee_trousers',
            'feet': f'npc_{s}_hobnail_klompen',
            'back': f'npc_{s}_yoke_coil_pack',
            'region': 'cempu_upland',
            'hold': {'R': 'goad', 'L': 'feedbag'},
        },
        'roketstad_optics_factor': {
            'head': f'npc_{s}_optics_tricorne',
            'torso': f'npc_{s}_vardo_surtout',
            'gloves': f'npc_{s}_chamois_gloves',
            'legs': f'npc_{s}_republic_breeches',
            'feet': f'npc_{s}_gaiter_boots',
            'back': f'npc_{s}_lens_spring_crate',
            'region': 'southern_guild_highway',
            'hold': {'R': 'brass_spyglass', 'L': 'abacus_ledger'},
        },
        'ardent_silk_guard': {
            'head': f'npc_{s}_koshki_burgonet',
            'torso': f'npc_{s}_falu_brigandine',
            'gloves': f'npc_{s}_bronze_vambraces',
            'legs': f'npc_{s}_ardent_trews',
            'feet': f'npc_{s}_crampon_boots',
            'back': f'npc_{s}_targe_bedroll',
            'region': 'ardent_pass',
            'hold': {'R': 'msh_fell_lochaber_axe', 'L': 'ardent_bronze_horn'},
        },
        'matok_salvage_drover': {
            'head': f'npc_{s}_hull_bascinet_hat',
            'torso': f'npc_{s}_polymer_duster',
            'gloves': f'npc_{s}_riveter_gloves',
            'legs': f'npc_{s}_canvas_dungarees',
            'feet': f'npc_{s}_steelplate_boots',
            'back': f'npc_{s}_salvage_rig_pack',
            'region': 'boatmurder_trail',
            'hold': {'R': 'msh_bandit_hullcutter_boarding_axe', 'L': 'rivet_token_ring'},
        },
        'serai_soda_factor': {
            'head': f'npc_{s}_alkali_turban',
            'torso': f'npc_{s}_gossamer_kaftan',
            'gloves': f'npc_{s}_silk_wraps',
            'legs': f'npc_{s}_steppe_shalwar',
            'feet': f'npc_{s}_camel_riding_boots',
            'back': f'npc_{s}_silk_bale_caddy',
            'region': 'serai_soda_route',
            'hold': {'L': 'salt_assay_scale', 'R': 'goad'},
        },
        'leng_qiviut_outlander': {
            'head': f'npc_{s}_slit_goggle_hood',
            'torso': f'npc_{s}_birchtar_parka',
            'gloves': f'npc_{s}_muskox_mitts',
            'legs': f'npc_{s}_fur_leggings',
            'feet': f'npc_{s}_crampon_mukluks',
            'back': f'npc_{s}_tea_qiviut_frame',
            'region': 'leng_frontier',
            'hold': {'R': 'msh_khaayken_spear', 'L': 'lantern'},
        },
        'silent_moot_broker': {
            'head': f'npc_{s}_cairn_felt_hat',
            'torso': f'npc_{s}_truce_mantle',
            'gloves': f'npc_{s}_linen_cuffs',
            'legs': f'npc_{s}_alpine_breeches',
            'feet': f'npc_{s}_felt_snowboots',
            'back': f'npc_{s}_salt_slab_hod',
            'region': 'silent_moot',
            'hold': {'R': 'cairn_truce_clapper', 'L': 'salt_assay_scale'},
        },
        'pioneer_line_courier': {
            'head': f'npc_{s}_lineman_cap',
            'torso': f'npc_{s}_insulated_jerkin',
            'gloves': f'npc_{s}_insulator_gloves',
            'legs': f'npc_{s}_courier_jodhpurs',
            'feet': f'npc_{s}_climber_boots',
            'back': f'npc_{s}_wire_spool_dynamo',
            'region': 'pioneer_beacon_line',
            'hold': {'R': 'lantern', 'L': 'scroll'},
        },
        'cut_contraband_smuggler': {
            'head': f'npc_{s}_night_cowl',
            'torso': f'npc_{s}_false_lining_coat',
            'gloves': f'npc_{s}_grip_wraps',
            'legs': f'npc_{s}_scree_trousers',
            'feet': f'npc_{s}_muffled_boots',
            'back': f'npc_{s}_false_grain_cask',
            'region': 'cut_border_scree',
            'hold': {'R': 'goad', 'L': 'sack'},
        },
    }


def build_northern_caravaneers_peoples_entry():
    return {
        'id': 'northern_pass_caravaneers',
        'name': 'Northern Rim & Skywatch Caravaneers',
        'note': (
            "Polyglot high-pass caravaneer guilds, Crown subsidy pursers, Cempu yak-teamsters, Roketstad "
            "optics factors, Ardent Free-Clan silk escorts, Boatmurder (Matok) hull-rivet salvage drovers, "
            "Serai soda-lake factors, Leng qiviut outlanders, Silent-Moot truce brokers, Pioneer line couriers, "
            "and Cut scree smugglers converging on Skywatch (+3,817 m) and the Northern Rim passes "
            "(10 symmetric M+F tiers = 120 pieces; tools/garments/cultures/northern_caravaneers.py)."
        ),
        'ancestry': {
            'african': [0.10, 0.32],
            'asian': [0.35, 0.72],
            'caucasian': [0.20, 0.55],
        },
        'skin': ['#d9b698', '#c49a76', '#a87b58', '#8c6142', '#6e4a32'],
        'hair': ['#14100e', '#221a15', '#34261d', '#4a3525'],
        'eyes': ['#2e1f14', '#46301e', '#5c4228', '#3c4a4e'],
        'grey': 0.50,
        'beard': 0.45,
        'morph': {
            'muscle': [0.15, 0.65],
            'weight': [-0.10, 0.45],
            'height': [-0.15, 0.35],
        },
        'styles': {
            'male': ['short02', 'long01', 'ponytail01', 'braid01', 'Low_Fade'],
            'female': ['braid01', 'long01', 'ponytail01', 'elvs_braid_bun', 'fourstrandbraid'],
        },
        'tiers': NPC_TIERS,
        'tier_shares': {tid: share for tid, share in NPC_TIERS},
        'tier_labels': NPC_TIER_LABELS,
        'outfits': {
            'male': _northern_caravaneers_outfits_for_sex('m'),
            'female': _northern_caravaneers_outfits_for_sex('f'),
        },
    }


def build_northern_caravaneers_body(body_id):
    set_body(body_id)
    sex = 'f' if body_id == 'mpfb_female' else 'm'
    return _build_northern_caravaneers_for_sex(sex)


def build_northern_caravaneers_kit():
    with northern_caravaneers_motif_scope():
        return build_northern_caravaneers_body(core.BODY_ID or 'mpfb_male')


def main():
    t0 = time.time()
    all_entries = []
    with northern_caravaneers_motif_scope():
        for body in ('mpfb_male', 'mpfb_female'):
            b_t0 = time.time()
            ents = build_northern_caravaneers_body(body)
            assert len(ents) == 60, f'Expected 60 pieces for {body}, got {len(ents)}'
            all_entries.extend(ents)
            print(f'[northern_caravaneers] Compiled {len(ents)} pieces for {body} in {time.time() - b_t0:.1f}s')

    assert len(all_entries) == 120, f'Expected 120 total pieces, got {len(all_entries)}'
    manifest = {
        'culture': 'northern_pass_caravaneers',
        'total_pieces': len(all_entries),
        'kit_entries': all_entries,
        'peoples_entry': build_northern_caravaneers_peoples_entry(),
    }
    manifest_path = CULTURES_DIR / 'northern_caravaneers_manifest.json'
    manifest_path.write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8', newline='\n')
    print(f'[northern_caravaneers] Wrote {manifest_path} ({len(all_entries)} total M+F pieces in {time.time() - t0:.1f}s)')


if __name__ == '__main__':
    main()
