"""Companion Sasquatch Tarn-Clans Wardrobe Kit (`sasquatch` — High NW Outer-Wall Crags & Silent Moot).

Builds all 4 symmetric M+F `sq_{m|f}_*` tiers (`40` `.glb` + `40` `.morph.bin` pieces across 5 active
slots: `head`, `torso`, `gloves`, `legs`, `back`, with `feet: None`) for the `1.35x`-scale shaggy
umber-furred (`coat: "pelt"`) Sasquatch Tarn-Clans who barter spun winter `qiviut`, placer nuggets,
birch-tar pitch, and Silent-Moot truce-quartz above Leng and Skywatch:

  SQ1 `frost_jaw_forager` (`0.30`) — Open-chest hide harness, brow thong, wrist cordage, muskox kilt, birchtar-larch frame
  SQ2 `bone_larch_elder`  (`0.22`) — Amber-antler brow band, qiviut shoulder drape, bone tally cuffs, braided pelt wrap, quartz tally pack
  SQ3 `hoar_wind_packer`  (`0.30`) — Hoar-wind brow band, crossed wallhemp sling, hide bracers, tarn-hide breeches, giant qiviut bale frame
  SQ4 `scree_tooth_panner`(`0.18`) — Amber-bead brow cord, open leather vest, pitch wraps, caribou apron kilt, placer-pan creel

Run standalone from `core/charactermodels` to compile all 40 pieces & emit `sasquatch_manifest.json`:
    python -u tools/garments/cultures/sasquatch.py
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
    Part, J, L, R, set_body, spine_at, first_hit, assemble_garment,
)
from garments.paint import P, B, PN, C, WOOL, leathery
from garments.types.torso import torso_tube, collar_disc, band
from garments.types.limbs import sleeve, trousers
from garments.types.headgear import head_landmarks_exact, head_rings, horn
from garments.types.accoutrements import blob, tube, rosette


BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

SQ_COLORS = {
    'sq_muskox_dark':  (0.055, 0.038, 0.028),
    'sq_caribou_hide': (0.235, 0.155, 0.098),
    'sq_tarn_leather': (0.335, 0.215, 0.132),
    'sq_qiviut_cream': (0.845, 0.795, 0.685),
    'sq_birch_pitch':  (0.035, 0.032, 0.030),
    'sq_larch_wood':   (0.415, 0.265, 0.138),
    'sq_antler_ivory': (0.865, 0.825, 0.725),
    'sq_amber_resin':  (0.795, 0.425, 0.065),
    'sq_truce_quartz': (0.915, 0.925, 0.935),
    'sq_wallhemp':     (0.585, 0.505, 0.355),
    'sq_placer_copper':(0.645, 0.365, 0.185),
}

_PAT_ROOT = REPO_ROOT / 'core' / 'materials' / 'patterns'
SQ_PATTERN_RELPATHS = {
    'sq_amur_mosaic':     'khaayken/amur-scroll-fur-mosaic',
    'sq_engraved_antler': 'khaayken/engraved-antler',
    'sq_basket_coil':     'common/basket-coil',
}
_SQ_TEX_CACHE = {}

SASQUATCH_TIERS = [
    ['frost_jaw_forager',  0.30],
    ['bone_larch_elder',   0.22],
    ['hoar_wind_packer',   0.30],
    ['scree_tooth_panner', 0.18],
]

SASQUATCH_TIER_LABELS = {
    'frost_jaw_forager':  'Frost-Jaw Tarn Crag Forager & Pitch-Gatherer',
    'bone_larch_elder':   'Bone-Larch Truce-Quartz & Tally Clan-Elder',
    'hoar_wind_packer':   'Hoar-Wind High-Pass Qiviut Bale Packer',
    'scree_tooth_panner': 'Scree-Tooth Glacial Stream Placer-Panner',
}


def _sample_sq_pattern(key, w, h, fg, bg, aspect=1.0, blend=0.28):
    if key not in _SQ_TEX_CACHE:
        rp = paint_mod._resolve_lfs(_PAT_ROOT / SQ_PATTERN_RELPATHS[key] / 'albedo.jpg')
        if not rp.is_file() or rp.stat().st_size <= 2048:
            raise FileNotFoundError(f'Unresolved LFS pattern {rp}')
        px = np.asarray(Image.open(rp).convert('RGB'), dtype=np.float32) / 255.0
        _SQ_TEX_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _SQ_TEX_CACHE[key]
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
def sasquatch_motif_scope():
    orig_motif = paint_mod.motif
    added = []
    for k, v in SQ_COLORS.items():
        if k not in C:
            C[k] = v
            added.append(k)

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(':')[0] if isinstance(style, str) else ''
        if base in SQ_PATTERN_RELPATHS:
            return _sample_sq_pattern(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        for k in added:
            C.pop(k, None)


def _sq_assemble(gid, label, slot, parts, covers_hair=False, open_torso=False, legged=False):
    ent = assemble_garment(
        gid, label, slot, 'sasquatch', parts,
        covers_hair=covers_hair, covers_face=False,
        open_torso=open_torso, legged=legged,
    )
    ent['made_by'] = 'garments'
    if open_torso:
        ent['open_torso'] = True
        if 'hide_parts' in ent:
            ent['hide_parts'] = [hp for hp in ent['hide_parts'] if hp != 'Human.nipple']
    return ent


# ===========================================================================================================
# PELT-CLEAR GEOMETRY HELPERS (`open_torso=True`, `covers_hair=False`, `f = 0.66..0.74`)
# ===========================================================================================================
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


def _dense_surface_pts(host_parts):
    chunks = [_bare_trunk_surface_pts()]
    plist = host_parts if isinstance(host_parts, (list, tuple)) else [host_parts]
    for hp in plist:
        if hp is None or getattr(hp, 'P', None) is None or hp.P.ndim != 3:
            continue
        Pg = hp.P
        Pw = np.concatenate([Pg, Pg[:, :1]], axis=1) if getattr(hp, 'closed', False) else Pg
        chunks.append(Pg.reshape(-1, 3))
        if Pw.shape[1] >= 2:
            chunks.append((0.5 * (Pw[:, :-1] + Pw[:, 1:])).reshape(-1, 3))
        if Pw.shape[0] >= 2:
            Pr = 0.5 * (Pw[:-1] + Pw[1:])
            chunks.append(Pr[:, :-1].reshape(-1, 3) if getattr(hp, 'closed', False) else Pr.reshape(-1, 3))
    return np.vstack(chunks)


def _sq_brow_band(gid, band_paint, f0=0.67, f1=0.73, token_paint=None, side_antlers=False):
    """Runbook §3 (`Gate 2D`, `covers_hair=False`): Snug brow band (`f = 0.66..0.74`, `ease = 0.004`, `< 12.0 mm` off skull)."""
    hb = head_rings(f'{gid}_band', float(f0), float(f1), 0.004, band_paint, n=38, rows=5)
    parts = [hb]
    a_h, b_h, up_h, bk_h, lf_h, _, _, _, _, _ = head_landmarks_exact()
    fwd_h = -bk_h
    c_mid = a_h + (b_h - a_h) * (0.5 * (f0 + f1))
    hb_pts = hb.P.reshape(-1, 3)
    if token_paint is not None:
        idx = int(np.argmin(np.linalg.norm(hb_pts - (c_mid + fwd_h * 0.11), axis=1)))
        p_f = hb_pts[idx]
        n_f = p_f - c_mid
        n_f /= max(float(np.linalg.norm(n_f)), 1e-6)
        parts.append(rosette(f'{gid}_token', p_f + n_f * 0.0025, n_f, up_h, 0.014, token_paint,
                             n=10, thick=0.009, rigid_joint='Head'))
    if side_antlers:
        for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
            t_dir = fwd_h * 0.55 + lf_h * (0.83 * sgn)
            idx_s = int(np.argmin(np.linalg.norm(hb_pts - (c_mid + t_dir * 0.11), axis=1)))
            p_s = hb_pts[idx_s]
            parts.append(horn(
                f'{gid}_tine_{tag}',
                [p_s - t_dir * 0.002, p_s + t_dir * 0.022 + up_h * 0.028, p_s + t_dir * 0.030 + up_h * 0.058],
                0.009, 0.003, token_paint or band_paint, n=8, rows=5, rigid_joint='Head',
            ))
    return parts


def _sq_diagonal_strap(name, paint, host_parts, flip_side=False, width=0.058, clearance=0.0115):
    """64-col diagonal hide/wallhemp harness strap conformed proudly over bare chest & back (`open_torso=True`)."""
    s = band(name, core.WAIST - 0.022, core.SHOULDER + 0.012, width, 0.026, paint,
             high=math.pi * 0.45, rows=7, n=64)
    if flip_side:
        s.P[..., 0] *= -1.0
        s.P = s.P[:, ::-1, :]
    surf = _dense_surface_pts(host_parts)
    surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.035]
    tree = cKDTree(surf)
    R_s, C_s = s.P.shape[:2]
    for r_i in range(R_s):
        clr = clearance + 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
        for c_i in range(C_s):
            px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
            u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
            x_lim = (1.0 - u_sh) * 0.142 + u_sh * 0.102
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
                        s.P[r_i, c_i] = c_ref + u_out * (float((nb_v[ok] @ u_out).max()) + clr)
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


def _sq_waist_cinch(name, z_bot, z_top, paint, host_parts, clearance=0.0110):
    z0, z1 = max(float(z_bot), float(z_top)), min(float(z_bot), float(z_top))
    b_pt = torso_tube(name, z0, z1, 0.026, paint, n=52, rows=7, hull_from=z0, role='band')
    surf = _dense_surface_pts(host_parts)
    R_b, C_b = b_pt.P.shape[:2]
    for r_i in range(R_b):
        pz = float(np.median(b_pt.P[r_i, :, 2]))
        b_pt.P[r_i, :, 2] = pz
        bolster = 0.0020 * math.sin(math.pi * r_i / max(R_b - 1, 1))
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


def _sq_shoulder_drape(name, paint, host_parts, drop=0.096, clearance=0.0115):
    sh = collar_disc(name, 0.122, paint, drop=drop, rows=9, n=52, scallop=0.014, ease=0.022)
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
    surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.040]
    tree = cKDTree(surf)
    for r_i in range(R_s):
        clr = clearance + 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            c2 = spine_at(min(pz, core.TOP))[:2]
            c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.024)], dtype=np.float64)
            v_out = sh.P[r_i, c_i] - c_ref
            L_out = float(np.linalg.norm(v_out))
            if L_out > 1e-6:
                u_out = v_out / L_out
                d_nn, i_nn = tree.query(sh.P[r_i, c_i], k=min(48, len(surf)))
                nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.11]]
                if len(nb):
                    nb_v = nb - c_ref[None, :]
                    nb_L = np.linalg.norm(nb_v, axis=1)
                    ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.38)
                    if ok.any():
                        req_L = float((nb_v[ok] @ u_out).max()) + clr
                        if req_L > L_out:
                            sh.P[r_i, c_i] = c_ref + u_out * req_L
    sh.no_conform = True
    sh.role = 'band'
    return sh


def _sq_forearm_wraps(gid, paint, f0=0.56, f1=0.95):
    """28-col bare-hand forearm wraps/bracers (`< 17.5 mm` off forearm, leaving furred hands bare)."""
    out = []
    for side in (L, R):
        c28 = sleeve(f'{gid}_wrap_{side[0]}', side, paint, f0=f0, f1=f1,
                     ease=0.011, flare=0.003, rows=8, n=28)
        c28.role = 'cuff'
        c28.side = side[0]
        out.append(c28)
    return out


def _dorsal_pad(gid, pad_paint, size=(0.20, 0.044, 0.24), host_torso=None):
    """Two-surface `_dorsal_pad` (`+12 mm` inner, `>= +55 mm` outer) + flush `5x7` `closed=False` lashing-mat."""
    zc = core.CHEST - 0.012
    hw = 0.5 * float(size[0])
    hh = 0.5 * float(size[2])

    sc_m = (
        (core.CO[:, 1] > 0.03)
        & (np.abs(core.CO[:, 0]) <= hw + 0.025)
        & (core.CO[:, 2] >= zc - hh - 0.045)
        & (core.CO[:, 2] <= zc + hh + 0.055)
    )
    y_bare_p95 = float(np.percentile(core.CO[sc_m, 1], 95)) if sc_m.any() else 0.115
    y_mount = y_bare_p95 + 0.056
    if host_torso is not None:
        ts = _dense_surface_pts(host_torso)
        tm = (
            (ts[:, 1] > 0.03)
            & (np.abs(ts[:, 0]) <= hw + 0.035)
            & (ts[:, 2] >= zc - hh - 0.045)
            & (ts[:, 2] <= zc + hh + 0.055)
        )
        if tm.any():
            y_mount = max(y_mount, float(np.percentile(ts[tm, 1], 98)) + 0.015)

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
            Q[r_i, j] = [xx, y_mount - 0.0020 * ((x_raw / max(hw, 1e-4)) ** 2), zz]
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


def _mount_blob_on_pad(name, p_mount, dz, dx, size, paint, sink=0.0030):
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


# ===========================================================================================================
# 4 SYMMETRIC M+F SASQUATCH TARN-CLAN TIERS (`40` PIECES ACROSS 5 ACTIVE SLOTS, `feet: null`)
# ===========================================================================================================
def _build_sasquatch_for_sex(sex):
    entries = []

    p_hide    = leathery(P('sq_caribou_hide', 0.05, fabric='leather.buckskin'))
    p_muskox  = P('sq_muskox_dark', 0.05, [B('bottom', 0.0, 0.14, 'sq_amur_mosaic', 'sq_qiviut_cream', 'sq_caribou_hide', 0.18)], fabric='fur.muskox')
    p_qiviut  = P('sq_qiviut_cream', 0.04, [B('bottom', 0.0, 0.18, 'sq_engraved_antler', 'sq_caribou_hide', 'sq_qiviut_cream', 0.18)], fabric=WOOL)
    p_antler  = P('sq_antler_ivory', 0.03, [], [PN(0.0, 1.0, 'sq_engraved_antler', 'sq_birch_pitch', 'sq_antler_ivory', 0.22)], fabric='armor.lamellar.horn')
    p_hemp    = P('sq_wallhemp', 0.05, [], [PN(0.0, 1.0, 'sq_basket_coil', 'sq_caribou_hide', 'sq_wallhemp', 0.22)], fabric='straw.reed.plaited')
    p_pitch   = leathery(P('sq_birch_pitch', 0.05, [B('top', 0.0, 0.18, 'solid', 'sq_wallhemp')], fabric='cloth.oilskin.tarred_seams'))
    p_larch   = P('sq_larch_wood', 0.05, fabric='cloth.bark.cedar')
    p_amber   = P('sq_amber_resin', 0.02, fabric='beads.glass')
    p_quartz  = P('sq_truce_quartz', 0.02, fabric='ceramic.mask.porcelain')
    p_copper  = P('sq_placer_copper', 0.03, fabric='metal.bronze')

    # -------------------------------------------------------------------------------------------------------
    # SQ1: `frost_jaw_forager` (0.30) — `brow_thong`, `open_hide_harness`, `wrist_cordage`, `muskox_kilt`, `birchtar_larch_frame`
    # -------------------------------------------------------------------------------------------------------
    entries.append(_sq_assemble(f'sq_{sex}_brow_thong', 'Frost-Jaw Braided Rawhide & Pitch Brow Thong', 'head',
                                _sq_brow_band(f'sq_{sex}_brow_thong', p_hide, f0=0.67, f1=0.73, token_paint=p_antler),
                                covers_hair=False))

    s1_a = _sq_diagonal_strap(f'sq_{sex}_open_hide_harness_a', p_hide, [], flip_side=False, width=0.058, clearance=0.0115)
    s1_b = _sq_diagonal_strap(f'sq_{sex}_open_hide_harness_b', p_hide, [s1_a], flip_side=True, width=0.058, clearance=0.0135)
    b1_w = _sq_waist_cinch(f'sq_{sex}_open_hide_harness_belt', core.WAIST - 0.040, core.WAIST + 0.024, p_pitch, [s1_a, s1_b], clearance=0.0125)
    entries.append(_sq_assemble(f'sq_{sex}_open_hide_harness', 'Frost-Jaw Open-Chest Smoked-Hide Forager Harness', 'torso',
                                [s1_a, s1_b, b1_w], open_torso=True))

    entries.append(_sq_assemble(f'sq_{sex}_wrist_cordage', 'Braided Sinew & Birch-Pitch Wrist Cordage', 'gloves',
                                _sq_forearm_wraps(f'sq_{sex}_wrist_cordage', p_hemp, f0=0.62, f1=0.95)))

    kilt_sq1 = torso_tube(f'sq_{sex}_muskox_kilt_body', core.KNEE + 0.025, core.WAIST + 0.020, ease=0.024,
                          paint=p_muskox, n=44, rows=14, hang_from=core.WAIST - 0.02, flare=0.075)
    entries.append(_sq_assemble(f'sq_{sex}_muskox_kilt', 'Shaggy Dark-Muskox & Fur-Mosaic Crag Kilt', 'legs',
                                [kilt_sq1], legged=False))

    b_gid1 = f'sq_{sex}_birchtar_larch_frame'
    pads1, mnt1 = _dorsal_pad(b_gid1, p_larch, host_torso=[s1_a, s1_b])
    creel1, c_cr1 = _mount_blob_on_pad(f'{b_gid1}_creel', mnt1, dz=-0.015, dx=0.0, size=(0.24, 0.12, 0.25), paint=p_hemp)
    pole_l1 = tube(f'{b_gid1}_pole_L', [c_cr1 + np.array([-0.105, 0.025, -0.15]), c_cr1 + np.array([-0.095, 0.032, 0.17])],
                   0.016, p_larch, n=10, rigid_joint='Spine2')
    pole_r1 = tube(f'{b_gid1}_pole_R', [c_cr1 + np.array([0.105, 0.025, -0.15]), c_cr1 + np.array([0.095, 0.032, 0.17])],
                   0.016, p_larch, n=10, rigid_joint='Spine2')
    pitch_pot1 = blob(f'{b_gid1}_pitch_pot', c_cr1 + BACK_DIR * 0.056 + np.array([0.0, 0.0, -0.05]),
                      (0.11, 0.085, 0.11), p_pitch, n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(_sq_assemble(b_gid1, 'Steamed-Larch & Birch-Tar Pitch Forager Frame', 'back',
                                [*pads1, *_lock_dorsal([creel1, pole_l1, pole_r1, pitch_pot1])]))

    # -------------------------------------------------------------------------------------------------------
    # SQ2: `bone_larch_elder` (0.22) — `amber_antler_band`, `qiviut_shoulder_drape`, `bone_tally_cuffs`, `braided_pelt_wrap`, `quartz_tally_pack`
    # -------------------------------------------------------------------------------------------------------
    entries.append(_sq_assemble(f'sq_{sex}_amber_antler_band', 'Carved Antler-Tine & Fossil-Amber Elder Brow Band', 'head',
                                _sq_brow_band(f'sq_{sex}_amber_antler_band', p_antler, f0=0.66, f1=0.74,
                                              token_paint=p_amber, side_antlers=True),
                                covers_hair=False))

    drape2 = _sq_shoulder_drape(f'sq_{sex}_qiviut_drape_mantle', p_qiviut, [], drop=0.098, clearance=0.0120)
    sash2 = _sq_diagonal_strap(f'sq_{sex}_qiviut_drape_sash', p_antler, [drape2], flip_side=False, width=0.054, clearance=0.0120)
    belt2 = _sq_waist_cinch(f'sq_{sex}_qiviut_drape_belt', core.WAIST - 0.040, core.WAIST + 0.024, p_qiviut, [drape2, sash2], clearance=0.0120)
    entries.append(_sq_assemble(f'sq_{sex}_qiviut_shoulder_drape', 'Spun Cream-Qiviut & Antler-Tally Elder Shoulder Drape', 'torso',
                                [drape2, sash2, belt2], open_torso=True))

    entries.append(_sq_assemble(f'sq_{sex}_bone_tally_cuffs', 'Engraved-Antler & Notched Bone-Tally Elder Cuffs', 'gloves',
                                _sq_forearm_wraps(f'sq_{sex}_bone_tally_cuffs', p_antler, f0=0.55, f1=0.95)))

    wrap_sq2 = torso_tube(f'sq_{sex}_braided_pelt_wrap_body', core.KNEE + 0.015, core.WAIST + 0.020, ease=0.025,
                          paint=p_qiviut, n=44, rows=14, hang_from=core.WAIST - 0.02, flare=0.080)
    entries.append(_sq_assemble(f'sq_{sex}_braided_pelt_wrap', 'Braided Cream-Qiviut & Fur-Mosaic Elder Pelt Wrap', 'legs',
                                [wrap_sq2], legged=False))

    b_gid2 = f'sq_{sex}_quartz_tally_pack'
    pads2, mnt2 = _dorsal_pad(b_gid2, p_qiviut, host_torso=[drape2, sash2])
    satchel2, c_st2 = _mount_blob_on_pad(f'{b_gid2}_satchel', mnt2, dz=-0.022, dx=0.0, size=(0.23, 0.11, 0.22), paint=p_hide)
    q_cryst_l = horn(f'{b_gid2}_quartz_L', [c_st2 + np.array([-0.055, 0.028, 0.04]), c_st2 + np.array([-0.072, 0.048, 0.165])],
                     0.028, 0.008, p_quartz, n=6, rows=5, rigid_joint='Spine2')
    q_cryst_r = horn(f'{b_gid2}_quartz_R', [c_st2 + np.array([0.055, 0.028, 0.04]), c_st2 + np.array([0.072, 0.048, 0.165])],
                     0.028, 0.008, p_quartz, n=6, rows=5, rigid_joint='Spine2')
    amber_med2 = rosette(f'{b_gid2}_amber_disc', c_st2 + BACK_DIR * 0.052, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                         0.036, p_amber, n=12, thick=0.014, rigid_joint='Spine2')
    entries.append(_sq_assemble(b_gid2, 'Silent-Moot White Truce-Quartz & Bone-Tally Elder Pack', 'back',
                                [*pads2, *_lock_dorsal([satchel2, q_cryst_l, q_cryst_r, amber_med2])]))

    # -------------------------------------------------------------------------------------------------------
    # SQ3: `hoar_wind_packer` (0.30) — `hoar_wind_band`, `crossed_wallhemp_sling`, `hide_bracers`, `tarn_hide_breeches`, `giant_qiviut_bale_frame`
    # -------------------------------------------------------------------------------------------------------
    entries.append(_sq_assemble(f'sq_{sex}_hoar_wind_band', 'Woven Qiviut & Wallhemp Hoar-Wind Packer Headband', 'head',
                                _sq_brow_band(f'sq_{sex}_hoar_wind_band', p_qiviut, f0=0.66, f1=0.74),
                                covers_hair=False))

    s3_a = _sq_diagonal_strap(f'sq_{sex}_wallhemp_sling_a', p_hemp, [], flip_side=False, width=0.062, clearance=0.0115)
    s3_b = _sq_diagonal_strap(f'sq_{sex}_wallhemp_sling_b', p_hemp, [s3_a], flip_side=True, width=0.062, clearance=0.0135)
    b3_w = _sq_waist_cinch(f'sq_{sex}_wallhemp_girdle', core.WAIST - 0.042, core.WAIST + 0.026, p_hide, [s3_a, s3_b], clearance=0.0125)
    entries.append(_sq_assemble(f'sq_{sex}_crossed_wallhemp_sling', 'Crossed Braided-Wallhemp & Hide Load-Packer Sling', 'torso',
                                [s3_a, s3_b, b3_w], open_torso=True))

    entries.append(_sq_assemble(f'sq_{sex}_hide_bracers', 'Thick Smoked-Muskox Load-Packer Forearm Bracers', 'gloves',
                                _sq_forearm_wraps(f'sq_{sex}_hide_bracers', p_hide, f0=0.50, f1=0.95)))

    p_breech3 = leathery(P('sq_tarn_leather', 0.05, [
        B('bottom', 0.0, 0.16, 'sq_amur_mosaic', 'sq_qiviut_cream', 'sq_muskox_dark', 0.18),
    ], fabric='fur.caribou'))
    br3_pts = list(trousers(f'sq_{sex}_tarn_hide_breeches', p_breech3, cuff=core.KNEE - 0.04,
                            ease=0.014, ease_end=0.011, bag=0.006))
    if br3_pts and br3_pts[0].P.ndim == 3 and br3_pts[0].P.shape[0] >= 2:
        br3_pts[0].P[0, :, 2] = np.maximum(br3_pts[0].P[0, :, 2], core.WAIST + 0.020)
    entries.append(_sq_assemble(f'sq_{sex}_tarn_hide_breeches', 'Knee-Cropped Tarn-Hide & Muskox Packer Breeches', 'legs',
                                br3_pts, legged=True))

    b_gid3 = f'sq_{sex}_giant_qiviut_bale_frame'
    pads3, mnt3 = _dorsal_pad(b_gid3, p_hemp, size=(0.22, 0.046, 0.26), host_torso=[s3_a, s3_b])
    bale_bot3, c_bb3 = _mount_blob_on_pad(f'{b_gid3}_bale_bot', mnt3, dz=-0.055, dx=0.0, size=(0.28, 0.14, 0.16), paint=p_qiviut)
    bale_top3, c_bt3 = _mount_blob_on_pad(f'{b_gid3}_bale_top', mnt3, dz=0.075, dx=0.0, size=(0.27, 0.14, 0.16), paint=p_qiviut)
    arch3 = horn(f'{b_gid3}_larch_arch',
                 [c_bb3 + np.array([-0.125, 0.045, -0.06]), c_bt3 + np.array([0.0, 0.062, 0.085]), c_bb3 + np.array([0.125, 0.045, -0.06])],
                 0.018, 0.018, p_larch, n=10, rows=7, rigid_joint='Spine2')
    entries.append(_sq_assemble(b_gid3, 'Giant Corded Winter-Shed Qiviut Double-Bale Larch Frame', 'back',
                                [*pads3, *_lock_dorsal([bale_bot3, bale_top3, arch3])]))

    # -------------------------------------------------------------------------------------------------------
    # SQ4: `scree_tooth_panner` (0.18) — `amber_bead_cord`, `open_leather_vest`, `pitch_wraps`, `caribou_apron_kilt`, `placer_pan_creel`
    # -------------------------------------------------------------------------------------------------------
    entries.append(_sq_assemble(f'sq_{sex}_amber_bead_cord', 'Sinew & Placer-Amber Bead Brow Cord', 'head',
                                _sq_brow_band(f'sq_{sex}_amber_bead_cord', p_pitch, f0=0.67, f1=0.73, token_paint=p_amber),
                                covers_hair=False))

    p_vest4 = leathery(P('sq_tarn_leather', 0.05, [
        B('bottom', 0.0, 0.14, 'sq_basket_coil', 'sq_qiviut_cream', 'sq_birch_pitch', 0.18),
        B('top', 0.0, 0.08, 'solid', 'sq_qiviut_cream'),
    ], fabric='leather.cuir_bouilli'))
    # Open-front leather vest (`arc=(-0.64*pi, 0.64*pi)` leaves a wide 130-deg bare furred chest opening!)
    vest4 = torso_tube(f'sq_{sex}_open_leather_vest_flanks', core.WAIST - 0.044, core.TOP - 0.014,
                       ease=0.0165, paint=p_vest4, n=36, rows=13, arc=(-0.64 * math.pi, 0.64 * math.pi), role='band')
    belt4 = _sq_waist_cinch(f'sq_{sex}_open_leather_vest_cinch', core.WAIST - 0.044, core.WAIST + 0.022,
                            p_pitch, [vest4], clearance=0.0110)
    entries.append(_sq_assemble(f'sq_{sex}_open_leather_vest', 'Open-Chest Cured Tarn-Leather Panner Vest', 'torso',
                                [vest4, belt4], open_torso=True))

    entries.append(_sq_assemble(f'sq_{sex}_pitch_wraps', 'Waterproof Birch-Pitch & Wallhemp Panner Wraps', 'gloves',
                                _sq_forearm_wraps(f'sq_{sex}_pitch_wraps', p_pitch, f0=0.58, f1=0.95)))

    apron_sq4 = torso_tube(f'sq_{sex}_caribou_apron_kilt_body', core.KNEE + 0.030, core.WAIST + 0.020, ease=0.024,
                           paint=p_hide, n=44, rows=14, hang_from=core.WAIST - 0.02, flare=0.072)
    entries.append(_sq_assemble(f'sq_{sex}_caribou_apron_kilt', 'Pitch-Edged Caribou-Hide Stream-Panner Apron Kilt', 'legs',
                                [apron_sq4], legged=False))

    b_gid4 = f'sq_{sex}_placer_pan_creel'
    pads4, mnt4 = _dorsal_pad(b_gid4, p_pitch, host_torso=[vest4])
    creel4, c_cr4 = _mount_blob_on_pad(f'{b_gid4}_creel', mnt4, dz=-0.018, dx=0.0, size=(0.23, 0.11, 0.23), paint=p_hemp)
    pan4 = rosette(f'{b_gid4}_placer_pan', c_cr4 + BACK_DIR * 0.054, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                   0.115, p_copper, n=20, thick=0.028, rigid_joint='Spine2')
    nugget4 = rosette(f'{b_gid4}_amber_pouch', c_cr4 + BACK_DIR * 0.068, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                      0.032, p_amber, n=12, thick=0.016, rigid_joint='Spine2')
    entries.append(_sq_assemble(b_gid4, 'Woven Willow Scree-Creel & Hammered Copper Placer Pan', 'back',
                                [*pads4, *_lock_dorsal([creel4, pan4, nugget4])]))

    return entries


def _sasquatch_outfits_for_sex(s):
    return {
        'frost_jaw_forager': {
            'head': f'sq_{s}_brow_thong',
            'torso': f'sq_{s}_open_hide_harness',
            'gloves': f'sq_{s}_wrist_cordage',
            'legs': f'sq_{s}_muskox_kilt',
            'feet': None,
            'back': f'sq_{s}_birchtar_larch_frame',
            'region': 'nw_tarn_crags',
            'hold': {'R': 'msh_khaayken_spear'},
        },
        'bone_larch_elder': {
            'head': f'sq_{s}_amber_antler_band',
            'torso': f'sq_{s}_qiviut_shoulder_drape',
            'gloves': f'sq_{s}_bone_tally_cuffs',
            'legs': f'sq_{s}_braided_pelt_wrap',
            'feet': None,
            'back': f'sq_{s}_quartz_tally_pack',
            'region': 'silent_moot',
            'hold': {'R': 'cairn_truce_clapper'},
        },
        'hoar_wind_packer': {
            'head': f'sq_{s}_hoar_wind_band',
            'torso': f'sq_{s}_crossed_wallhemp_sling',
            'gloves': f'sq_{s}_hide_bracers',
            'legs': f'sq_{s}_tarn_hide_breeches',
            'feet': None,
            'back': f'sq_{s}_giant_qiviut_bale_frame',
            'region': 'frontier_pass',
            'hold': {'L': 'feedbag'},
        },
        'scree_tooth_panner': {
            'head': f'sq_{s}_amber_bead_cord',
            'torso': f'sq_{s}_open_leather_vest',
            'gloves': f'sq_{s}_pitch_wraps',
            'legs': f'sq_{s}_caribou_apron_kilt',
            'feet': None,
            'back': f'sq_{s}_placer_pan_creel',
            'region': 'glacial_tarn',
            'hold': {'R': 'sack'},
        },
    }


def build_sasquatch_peoples_entry():
    return {
        'id': 'sasquatch',
        'name': 'Sasquatch',
        'note': (
            "Isolationist giant-stature (scale: 1.35) furred hominids of the high NW Outer Wall tarn-crags "
            "above Leng and Skywatch (LORE.md S6.18; Ruling #61): shaggy dark-umber to chestnut 24-layer body "
            "pelt (coat: 'pelt'), bare snow-adapted plantigrade feet (feet: null), open-chest hide harnesses "
            "and qiviut shoulder drapes displaying their torso coat, and heavy larch-framed qiviut bales and "
            "white truce-quartz tallies brought to the NW Silent Moot (4 symmetric M+F tiers = 40 pieces; "
            "tools/garments/cultures/sasquatch.py)."
        ),
        'scale': 1.35,
        'coat': 'pelt',
        'ancestry': {
            'african': [0.25, 0.55],
            'asian': [0.25, 0.55],
            'caucasian': [0.10, 0.30],
        },
        'skin': ['#5a483e', '#463830', '#342924'],
        'hair': ['#4a3222', '#5c3d28', '#3b281c', '#6e4b32', '#2e221b'],
        'eyes': ['#6b4624', '#8a5c2e', '#4a321c'],
        'grey': 0.65,
        'beard': 0.0,
        'morph': {
            'height': [0.70, 1.00],
            'muscle': [0.50, 1.00],
            'weight': [0.30, 0.90],
        },
        'styles': {
            'male': ['long01', 'short02'],
            'female': ['long01', 'braid01'],
        },
        'style_share': 1,
        'tiers': SASQUATCH_TIERS,
        'tier_shares': {tid: share for tid, share in SASQUATCH_TIERS},
        'tier_labels': SASQUATCH_TIER_LABELS,
        'outfits': {
            'male': _sasquatch_outfits_for_sex('m'),
            'female': _sasquatch_outfits_for_sex('f'),
        },
    }


def build_sasquatch_body(body_id):
    set_body(body_id)
    sex = 'f' if body_id == 'mpfb_female' else 'm'
    return _build_sasquatch_for_sex(sex)


def build_sasquatch_kit():
    with sasquatch_motif_scope():
        return build_sasquatch_body(core.BODY_ID or 'mpfb_male')


def main():
    t0 = time.time()
    all_entries = []
    with sasquatch_motif_scope():
        for body in ('mpfb_male', 'mpfb_female'):
            b_t0 = time.time()
            ents = build_sasquatch_body(body)
            assert len(ents) == 20, f'Expected 20 pieces for {body}, got {len(ents)}'
            all_entries.extend(ents)
            print(f'[sasquatch] Compiled {len(ents)} pieces for {body} in {time.time() - b_t0:.1f}s')

    assert len(all_entries) == 40, f'Expected 40 total pieces, got {len(all_entries)}'
    manifest = {
        'culture': 'sasquatch',
        'total_pieces': len(all_entries),
        'kit_entries': all_entries,
        'peoples_entry': build_sasquatch_peoples_entry(),
    }
    manifest_path = CULTURES_DIR / 'sasquatch_manifest.json'
    manifest_path.write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8', newline='\n')
    print(f'[sasquatch] Wrote {manifest_path} ({len(all_entries)} total M+F pieces in {time.time() - t0:.1f}s)')


if __name__ == '__main__':
    main()
