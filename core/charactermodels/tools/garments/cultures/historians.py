"""The Order of Historians (Longsong) Wardrobe Kit (`historians`).

Implements the complete Longsong / Order of Historians cultural wardrobe across male (`mpfb_male`)
and female (`mpfb_female`) bodies (complementing the base `novice`, `monk`, `elder`, and `agent`
sets in `tools/make_garments.py`):
1. `cartographer` (Grand Cartographer & Relic-Surveyor): Slate-blue & madder wool greatcoat with
   labyrinth tapestry panels, stiff standing collar, leather codex rucksack (`back` slot), embroidered
   labyrinth high boots, and cylindrical labyrinth kufi cap with round crimson-ruby spectacles.
2. `listener` (Listener of "The Ear" — Radio-Dish Astrologer-Monk): Brass-and-bakelite acoustic
   headset over an `orderblue` & `osaffron` full-occipital skullcap (`covers_hair=True`), sleeveless
   `omaroon` monastic chuba over a high-collared `osaffron` shirt, crossed by a leather chest-desk &
   wax-cylinder log-roll harness and the Parabolic Dish & Three Evidentials badge.
3. `keeper` (Keeper of the Vault & The Procrastinator — Eight Seals Containment Monk): Tall lead-lined
   `omaroon` & `slate` Vault containment cowl with a gilded-lead & glowing `godteal` blue-glass hazard
   visor and silenced acoustic grille; heavy lead-lined quilted containment robe hung with 7 cast-bronze
   Seal plaques + 1 blank 8th plaque and a hip-mounted Prayer-Wheel Stasis-Meter; dorsal Procrastinator
   Stasis-Capacitor & Relic Cask (`back` slot); and muffled lead-soled Vault boots.
4. `chronomonk` (Master of Arms / Procrastinator Chrono-Monk — Lightning Kung-Fu): Braided `osaffron`
   & `gold` brow-cord with a bronze & `godteal` Third-Eye Evidential medallion (`covers_hair=False`),
   high-mobility asymmetric martial *kesa* tunic cinched by a wide **Brass-and-Godteal Prayer-Wheel
   Kidney Belt** (6 counter-rotating temporal-capacitor cylinders), bronze-splinted `orderblue`
   forearm bracers, gathered martial breeches, and spiral shin-puttees over monastic martial sandals.
5. `warden` (Longsong Citadel Warden / Dob-dob Monastic Guard): Domed Tibetan eight-plate fluted
   iron-and-brass helmet with quilted `omaroon` neck-guards and saffron-crimson yak-hair crest;
   waist-separated `omaroon` & `orderblue` iron/brass lamellar brigandine cuirass over saffron monastic
   skirt with a polished bronze *melong* mirror-gorget; heavy wool guard trousers; and tall guard boots.
6. `cham` (Festival of the Register Cham Dancer — Shanag Black-Hat): Sculpted wrathful Dharmapala
   ritual mask crowned by the wide-brimmed **Shanag Black Hat** with skull-and-vajra finial spire
   and trailing silk streamers; resplendent brocade Cham dance vestment with wide triangular sleeves,
   bronze *melong* mirror, and carved ivory bone-bead apron (*rgyan drug*).
7. `servant` (Oidong Lay Servant, Artisan & Lay Scholar of the Lower Ward): Belted `yakbrown` &
   `orderblue` wool *chuba* with woven horizontal-striped *pangden* apron over an unbleached cotton
   shirt, brass ink-case & tea-pouch at the sash, and Oidong four-ear felt-and-fleece cap.

Run standalone in manifest-only mode:
    python -u tools/garments/cultures/historians.py
"""
import json
import math
import os
os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
os.environ.setdefault('OMP_NUM_THREADS', '1')
import sys
import time
from pathlib import Path
import numpy as np
from scipy.spatial import cKDTree

CULTURES_DIR = Path(__file__).resolve().parent
ROOT = CULTURES_DIR.parents[2]  # core/charactermodels
if str(ROOT / 'tools') not in sys.path:
    sys.path.insert(0, str(ROOT / 'tools'))

from garments import core
from garments.core import (
    Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame,
    surface_out, chest_front, ring_points, smooth_push, assemble_garment
)
from garments.paint import P, B, PN, C, COTTON, WOOL
from garments.types.torso import torso_tube, collar, stand_collar, collar_disc, cape, band, pauldron
from garments.types.limbs import limb_tube, sleeve, sleeves, trousers
from garments.types.footwear import boots, sandal
from garments.types.headgear import (
    head_rings, sculpted_faceplate, sculpted_cranium, hood, brim,
    tower_hat, crown_band, crest, horn
)
from garments.types.accoutrements import (
    flap, blob, pouch_belt, pack_straps, button_row, pendants, strap, tube, tassel, rosette
)

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)


# ===========================================================================================================
# SHARED ORDER GEOMETRY HELPERS (Full-Occipital Headgear, Zero-Bleed Sashes/Belts, Scapula-Clear Dorsal Pads)
# ===========================================================================================================
def _order_skullcap(name, paint, f_brow=0.60, f_low=0.14, high=1.12, ease=0.018, rows=13, n=38):
    """Single-mesh monastic skullcap/coif wrapping low down the occiput/nape (f_low=0.14) with open brow."""
    a, b, up, bk, left = head_frame()
    H = float(np.linalg.norm(b - a))
    high_use = max(float(high), 1.10)
    ease_use = max(float(ease), 0.017)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    f_rim = np.full(n, float(f_low), dtype=np.float64)
    half_span = 0.55 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = f_low + (f_brow - f_low) * (w ** 0.78)
    c_eq = a + (b - a) * 0.58
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        h_eq = first_hit(c_eq, d)
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.095) + ease_use
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u = i / float(max(rows - 1, 1))
        for j, d in enumerate(ds):
            f_ij = float(f_rim[j]) + (high_use - float(f_rim[j])) * u
            c_pos = a + (b - a) * f_ij
            if f_ij <= 0.72:
                c_ray = a + (b - a) * max(f_ij, 0.15)
                h_hit = first_hit(c_ray, d)
                r_ij = (float(h_hit) if (h_hit is not None and 0.045 < h_hit < 0.145) else (r_eq[j] - ease_use)) + ease_use
            else:
                u_top = min(1.0, (f_ij - 0.72) / max(0.08, high_use - 0.72))
                r_ij = r_eq[j] * max(0.04, math.sqrt(max(0.0, 1.0 - u_top ** 1.65)))
                if f_ij <= 0.96:
                    h_hit = first_hit(c_pos, d)
                    if h_hit is not None and 0.020 < h_hit < 0.145:
                        r_ij = max(r_ij, float(h_hit) + ease_use)
            Q[i, j] = c_pos + d * r_ij
    apex = b + up * max(0.024, (high_use - 1.0) * H + ease_use * 0.5)
    Q[-1] = apex + (Q[-1] - apex) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _order_mitre_cap(name, paint, extra_h=0.10, profile_fn=None, f_brow=0.60, f_low=0.14, ease=0.018, rows=14, n=40):
    """Cylindrical kufi / box-cap / biretta / star-mitre with full occipital/nape coverage (f_low=0.14)."""
    a, b, up, bk, left = head_frame()
    H = max(float(np.linalg.norm(b - a)), 0.18)
    high = 1.0 + float(extra_h) / H
    prof = profile_fn or (lambda s: 1.0 + 0.04 * s)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    f_rim = np.full(n, float(f_low), dtype=np.float64)
    half_span = 0.55 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = f_low + (f_brow - f_low) * (w ** 0.78)
    c_eq = a + (b - a) * 0.60
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        h_eq = first_hit(c_eq, d)
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.095) + ease
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows - 1):
        u = i / float(max(rows - 2, 1))
        for j, d in enumerate(ds):
            f_ij = float(f_rim[j]) + (high - float(f_rim[j])) * u
            c_pos = a + (b - a) * f_ij
            if f_ij <= 0.66:
                c_ray = a + (b - a) * max(f_ij, 0.15)
                h_hit = first_hit(c_ray, d)
                r_ij = (float(h_hit) if (h_hit is not None and 0.045 < h_hit < 0.145) else (r_eq[j] - ease)) + ease
            else:
                s = min(1.0, (f_ij - 0.66) / max(0.08, high - 0.66))
                r_ij = r_eq[j] * max(0.06, float(prof(s)))
                if f_ij <= 0.96:
                    h_hit = first_hit(c_pos, d)
                    if h_hit is not None and 0.020 < h_hit < 0.145:
                        r_ij = max(r_ij, float(h_hit) + ease)
            Q[i, j] = c_pos + d * r_ij
    # Closed flat/domed top cap ring
    apex = a + (b - a) * high + up * 0.004
    Q[-1] = apex + (Q[-2] - apex) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _dense_surface_pts(host_parts):
    """Densify host Part grids (vertices + subdivided edge/quad samples) so overlay straps clear all triangle chords."""
    chunks = []
    for hp in host_parts:
        if hp is None or getattr(hp, 'P', None) is None or hp.P.ndim != 3:
            continue
        Pg = hp.P
        Pw = np.concatenate([Pg, Pg[:, :1]], axis=1) if getattr(hp, 'closed', False) else Pg
        chunks.append(Pg.reshape(-1, 3))
        if Pw.shape[1] >= 2:
            chunks.append((0.5 * (Pw[:, :-1] + Pw[:, 1:])).reshape(-1, 3))
        if Pw.shape[0] >= 2:
            for ur in (0.25, 0.50, 0.75):
                Pr = (1.0 - ur) * Pw[:-1] + ur * Pw[1:]
                chunks.append(Pr[:, :-1].reshape(-1, 3) if getattr(hp, 'closed', False) else Pr.reshape(-1, 3))
                if Pr.shape[1] >= 2:
                    chunks.append((0.5 * (Pr[:, :-1] + Pr[:, 1:])).reshape(-1, 3))
    return np.vstack(chunks) if chunks else None


def _host_anchor(host_part, target_pt):
    pts = host_part.P.reshape(-1, 3)
    idx = int(np.argmin(np.linalg.norm(pts - np.asarray(target_pt, dtype=np.float64), axis=1)))
    return pts[idx].copy()


def _proud_crossed_sash(name, paint, host_parts, z_low=None, z_high=None, width=0.076,
                        high=math.pi * 0.46, clearance=0.0090, rows=7, n=64):
    """High-density 64-col diagonal sash/bandolier/harness seated +9.0mm proud of coat & sleeve triangles (<13mm Gate 5)."""
    zl = (core.WAIST - 0.012) if z_low is None else float(z_low)
    zh = (core.SHOULDER + 0.015) if z_high is None else float(z_high)
    s = band(name, zl, zh, width, 0.032, paint, high=high, rows=rows, n=n)
    s.role = 'band'
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        for r_i in range(R_s):
            bolster = 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            for c_i in range(C_s):
                px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
                x_lim = (1.0 - u_sh) * 0.144 + u_sh * 0.105
                if abs(px) > x_lim:
                    px = math.copysign(x_lim, px)
                    s.P[r_i, c_i, 0] = px
                c2 = spine_at(min(pz, core.TOP))[:2]
                c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.020)])
                v_out = s.P[r_i, c_i] - c_ref
                L_out = float(np.linalg.norm(v_out))
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = tree.query(s.P[r_i, c_i], k=min(24, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.060]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.40)
                        if ok.any():
                            proj = float((nb_v[ok] @ u_out).max())
                            s.P[r_i, c_i] = c_ref + u_out * (proj + clearance + bolster)
        s.no_conform = True
    return s


def _proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0088, n=56, rows=7, role='band'):
    """High-density 56-col waist belt/sash/corselet seated +8.8mm proud outside all underlying trunk & sash layers."""
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
    b_pt = torso_tube(name, z0, z1, 0.034, paint, n=n, rows=rows, hull_from=z0, role=role)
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
    return b_pt


def _proud_open_panel(pt, host_parts, clearance=0.0092, z_min_conform=None):
    """Conform an open overlay panel (apron, tabard, short mantle/capelet) +9.2mm proud of subdivided coat/sleeve triangles."""
    surf = _dense_surface_pts(host_parts)
    if surf is None or len(surf) < 16:
        return pt
    tree = cKDTree(surf)
    R_p, C_p = pt.P.shape[:2]
    for r_i in range(R_p):
        for c_i in range(C_p):
            pz = float(pt.P[r_i, c_i, 2])
            if z_min_conform is not None and pz < z_min_conform:
                continue
            c2 = spine_at(min(pz, core.TOP))[:2]
            c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.020)])
            v_out = pt.P[r_i, c_i] - c_ref
            L_out = float(np.linalg.norm(v_out))
            if L_out > 1e-6:
                u_out = v_out / L_out
                d_nn, i_nn = tree.query(pt.P[r_i, c_i], k=min(28, len(surf)))
                nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.065]]
                if len(nb):
                    nb_v = nb - c_ref[None, :]
                    nb_L = np.linalg.norm(nb_v, axis=1)
                    ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.38)
                    if ok.any():
                        proj = float((nb_v[ok] @ u_out).max())
                        if L_out < proj + clearance:
                            pt.P[r_i, c_i] = c_ref + u_out * (proj + clearance)
    pt.no_conform = True
    if getattr(pt, 'cloth', None) is None:
        pt.role = 'band'
    return pt


def _proud_pouch_belt(gid, paint, pouch_paint, host_parts, clearance=0.0088):
    """High-density 56-col proud belt with three utility pouches anchored directly onto the belt's outer face."""
    belt_pt = _proud_belt(gid + '_belt', core.WAIST - 0.046, core.WAIST + 0.024, paint,
                          host_parts, clearance=clearance, n=56, rows=7, role='belt')
    c = spine_at(core.WAIST - 0.012)
    parts = [belt_pt]
    for k, d in enumerate((np.array([-0.75, -0.66, 0.0]), np.array([0.80, 0.60, 0.0]), np.array([0.98, -0.20, 0.0]))):
        d_u = d / np.linalg.norm(d)
        p_anc = _host_anchor(belt_pt, c + d_u * 0.18)
        p_bl = blob(f'{gid}_pouch{k}', p_anc + d_u * 0.012, (0.072, 0.036, 0.082),
                    pouch_paint, out=d_u, rigid_joint='Hips', role='accessory')
        p_bl.no_conform = True
        parts.append(p_bl)
    return parts


def _proud_sash_with_tail(gid, paint, tail_paint, host_parts, clearance=0.0088, tail=0.32):
    """High-density 56-col proud cummerbund with hip-knot and double-sided volumetric sash ribbon clear of the coat skirt."""
    sash_band = _proud_belt(gid + '_sash', core.WAIST - 0.044, core.WAIST + 0.032, paint,
                            host_parts, clearance=clearance, n=56, rows=7, role='band')
    c_w = spine_at(core.WAIST - 0.012)
    d = np.array([0.85, -0.50, 0.0])
    d /= np.linalg.norm(d)
    side = np.cross(np.array([0.0, 0.0, 1.0]), d)
    side /= np.linalg.norm(side)

    p_hip = _host_anchor(sash_band, c_w + d * 0.18)
    knot_pt = blob(gid + '_sash_knot', p_hip + d * 0.010, (0.064, 0.034, 0.062),
                   paint, n=12, rows=6, out=d, rigid_joint='Hips', role='trinket')
    knot_pt.no_conform = True

    surf = _dense_surface_pts(host_parts + [sash_band])
    n_rows, n_half = 16, 7
    width = 0.086
    half_thk = 0.0052
    top_ctr = p_hip + d * 0.012
    u_vals = np.linspace(-0.5, 0.5, n_half)
    Q_tail = []
    for ri in range(n_rows):
        v = ri / float(n_rows - 1)
        w_cur = width * (1.0 + 0.08 * v) * (0.72 if ri == 0 else (0.92 if ri == n_rows - 1 else 1.0))
        thk_cur = half_thk * (0.65 if ri in (0, n_rows - 1) else 1.0)
        pz = float(top_ctr[2]) - tail * v
        p_row_c = np.array([float(top_ctr[0]), float(top_ctr[1]), pz]) + d * (0.030 * (v ** 1.10))
        if surf is not None and len(surf) >= 16:
            c2 = spine_at(min(pz, core.TOP))[:2]
            z_m = np.abs(surf[:, 2] - pz) <= 0.025
            tv = surf[z_m] if z_m.any() else surf
            tv_d = tv[:, :2] - c2[None, :]
            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
            sec = (tv_d @ d[:2]) / np.maximum(tv_r, 1e-6) >= math.cos(0.34)
            if sec.any():
                r_req = float(tv_r[sec].max()) + 0.012 + thk_cur
                r_cur = float(np.hypot(p_row_c[0] - c2[0], p_row_c[1] - c2[1]))
                if r_cur < r_req:
                    p_row_c[:2] = c2 + d[:2] * r_req
        ring_pts = []
        for u_c in u_vals:
            edge_round = math.sqrt(max(0.08, 1.0 - (2.0 * u_c) ** 2))
            ring_pts.append(p_row_c + side * (u_c * w_cur) + d * (thk_cur * edge_round))
        for u_c in reversed(u_vals):
            edge_round = math.sqrt(max(0.08, 1.0 - (2.0 * u_c) ** 2))
            ring_pts.append(p_row_c + side * (u_c * w_cur) - d * (thk_cur * edge_round))
        Q_tail.append(ring_pts)
    t_pt = Part(gid + '_sash_tail', np.array(Q_tail), True, ['body'] * n_rows, tail_paint, role='sash_tail')
    return [sash_band, knot_pt, t_pt]


def _order_dorsal_pad(gid, pad_paint, z_off=-0.02, pad_size=(0.24, 0.048, 0.26), clearance=0.045):
    """Scapula-calibrated dorsal pack frame pad seated >=44mm clear of back skin & coats with `.no_conform = True`."""
    c_sp = spine_at(core.CHEST + z_off)
    ys = []
    for dx in (-0.09, -0.06, -0.03, 0.0, 0.03, 0.06, 0.09):
        for dz in (-0.08, -0.03, 0.02):
            o = spine_at(core.CHEST + z_off + dz) + np.array([dx, 0.0, 0.0])
            h = first_hit(o, BACK_DIR, bvh=core.BVH_T)
            if h is not None:
                ys.append(float(o[1]) + float(h))
    y_scap = max(ys) if ys else (float(c_sp[1]) + 0.090)
    clr = max(float(clearance), 0.044)
    inward_half = 0.25 * float(pad_size[1]) * 0.5
    anc_center = np.array([0.0, y_scap + clr + inward_half, float(c_sp[2])], dtype=np.float64)
    pad = blob(f'{gid}_pad', anc_center, pad_size, pad_paint, n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    # Gentle lateral rib-hug at |x| > 0.085 so outer edges meet `pack_straps` (<20mm Gate 2) and keep `sh_clrs <= 0.038`
    u_lat = np.clip((np.abs(pad.P[:, :, 0]) - 0.085) / 0.038, 0.0, 1.0)
    pad.P[:, :, 1] -= max(0.011, clr - 0.034) * u_lat
    pad.no_conform = True
    y_outer = float(pad.P[:, np.abs(pad.P[0, :, 0]) < 0.05, 1].max()) - 0.004
    anc_outer = np.array([0.0, y_outer, float(c_sp[2])], dtype=np.float64)
    return pad, anc_outer


def _lock_rigid_pack(parts_b):
    """Ensure all rigid dorsal pack parts carry `.no_conform = True` so `core.py` never pulls them inward into coats."""
    for pt in parts_b:
        if pt is not None and getattr(pt, 'rigid_joint', None) is not None:
            pt.no_conform = True
    return parts_b


# ===========================================================================================================
# 1. GRAND CARTOGRAPHER & RELIC-SURVEYOR (`order_m/f_cartographer_*`)
# ===========================================================================================================
def _build_order_cartographer(sex, body_id):
    """Grand Cartographer / Relic-Surveyor (`order_m/f_cartographer_*`)."""
    set_body(body_id)
    entries = []

    # --- HEADPIECE: Flat-topped cylindrical labyrinth-embroidered kufi cap (full occipital coverage) & ruby spectacles ---
    gid_h = f'order_{sex}_cartographer_cap'
    a, b, up, bk, left = head_frame()
    parts_h = []

    cap_paint = P('cream', 0.05, [
        B('top', 0.0, 0.012, 'solid', 'madder'),
        B('bottom', 0.0, 0.012, 'solid', 'madder'),
    ], [
        PN(0.0, 1.0, 'labyrinth_panel', 'cream', 'rust', 0.095),
    ])
    parts_h.append(_order_mitre_cap(gid_h + '_kufi', cap_paint, extra_h=0.095,
                                    profile_fn=lambda s: 1.0 + 0.045 * s,
                                    f_brow=0.60, f_low=0.14, ease=0.018, rows=14, n=40))

    # Round crimson-ruby spectacles with bronze rims, nasal saddle-bridge & ear-temples seated directly on the nose
    lens_paint = P('holyred', 0.01, [B('top', 0.0, 0.010, 'solid', 'brass')], fabric='metal.bronze')
    frame_paint = P('brass', 0.02, fabric='metal.bronze')
    eye_f = 0.37
    c_eye_base = a + (b - a) * eye_f
    h_nose_br = first_hit(c_eye_base, -bk) or 0.110
    lens_inners = {}
    for sd in (-1, 1):
        p_ray_e = c_eye_base + left * (sd * 0.032)
        h_sock = first_hit(p_ray_e, -bk) or (h_nose_br - 0.016)
        d_lens = max(h_sock + 0.009, h_nose_br - 0.004)
        l_pos = p_ray_e - bk * d_lens
        lens_inners[sd] = l_pos - left * (sd * 0.015)
        parts_h.append(blob(f'{gid_h}_lens_{sd}', l_pos, (0.034, 0.010, 0.032), lens_paint, n=14, rows=5, out=-bk, rigid_joint='Head'))
        p_outer = l_pos + left * (sd * 0.017)
        c_ear_s = a + (b - a) * 0.34
        h_temp = first_hit(c_ear_s - bk * 0.02, left * sd) or 0.078
        mid_t = 0.5 * (p_outer + (c_ear_s + left * (sd * (h_temp + 0.003)) - bk * 0.025)) + left * (sd * 0.004)
        ear_p = c_ear_s + left * (sd * (h_temp + 0.002)) + bk * 0.005
        parts_h.append(horn(f'{gid_h}_temple_{sd}', [p_outer, mid_t, ear_p], 0.0032, 0.0028, frame_paint, n=6, rows=5, rigid_joint='Head'))

    br_m = c_eye_base + up * 0.003 - bk * (h_nose_br + 0.0025)
    parts_h.append(horn(gid_h + '_bridge', [lens_inners[-1], br_m, lens_inners[1]], 0.0035, 0.0035, frame_paint, n=6, rows=5, rigid_joint='Head'))

    entries.append(assemble_garment(gid_h, 'Cartographer Labyrinth Kufi & Ruby Spectacles', 'head', 'historians', parts_h,
                                    covers_hair=True, covers_face=False))

    # --- TORSO: Slate-blue wool greatcoat with stiff standing collar & labyrinth tapestry panels ---
    gid_t = f'order_{sex}_cartographer_coat'
    parts_t = []
    coat_paint = P('slate', 0.06, [
        B('bottom', 0.0, 0.24, 'labyrinth_panel', 'cream', 'madder', 0.22),
        B('bottom', 0.24, 0.26, 'solid', 'cream'),
        B('top', 0.0, 0.08, 'labyrinth_panel', 'cream', 'madder', 0.14),
    ], [
        PN(0.46, 0.54, 'labyrinth_panel', 'cream', 'madder', 0.16, down=0.58),
        PN(0.32, 0.45, 'labyrinth_panel', 'cream', 'slate', 0.26),
        PN(0.55, 0.68, 'labyrinth_panel', 'cream', 'slate', 0.26),
        PN(0.45, 0.47, 'solid', 'madder', 'cream', 0.10),
        PN(0.53, 0.55, 'solid', 'madder', 'cream', 0.10),
        PN(0.0, 0.08, 'labyrinth_panel', 'cream', 'madder', 0.24),
        PN(0.92, 1.0, 'labyrinth_panel', 'cream', 'madder', 0.24),
    ], fabric='cloth.wool')
    parts_t.append(torso_tube(gid_t + '_coat', core.TOP + 0.01, core.KNEE - 0.14, 0.022, coat_paint,
                              n=52, hang_from=core.WAIST - 0.02, flare=0.10, group_below=core.CROTCH + 0.02, hull_from=core.CHEST + 0.02))

    col_paint = P('madder', 0.05, [
        B('top', 0.0, 0.012, 'solid', 'cream'),
        B('bottom', 0.0, 0.012, 'solid', 'cream'),
        B('top', 0.012, 0.055, 'fret', 'cream', 'madder', 0.045),
    ])
    zs_col = np.linspace(core.TOP + 0.055, core.TOP - 0.008, 5)
    angs_col = np.linspace(-0.84 * math.pi, 0.84 * math.pi, 32)
    Col_pts = np.array([ring_points(spine_at(z), np.array([0, 1.0, 0]), np.array([1.0, 0, 0]), angs_col,
                                    0.018 + 0.008 * (1 - k / 4.0), rmin=0.05) for k, z in enumerate(zs_col)])
    parts_t.append(Part(gid_t + '_collar', Col_pts, False, ['body'] * 5, col_paint))

    sl_paint = P('slate', 0.06, [
        B('bottom', 0.0, 0.14, 'labyrinth_panel', 'cream', 'madder', 0.10),
        B('bottom', 0.14, 0.16, 'solid', 'cream'),
        B('top', 0.08, 0.20, 'labyrinth_panel', 'cream', 'madder', 0.12),
    ], fabric='cloth.wool')
    parts_t.extend(sleeves(gid_t, 'wrist', 0.020, sl_paint, ease_end=0.026, rows=10, n=20))

    yoke_paint = P('madder', 0.05, [B('bottom', 0.0, 0.02, 'solid', 'cream'), B('top', 0.0, 0.08, 'fret', 'cream', 'madder', 0.05)])
    parts_t.append(collar_disc(gid_t + '_shoulder_yoke', 0.11, yoke_paint, drop=0.042, rows=5, n=40, scallop=0.0, ease=0.026, z_off=0.002))
    parts_t.append(pauldron(gid_t + '_yokeL', L, yoke_paint, reach=0.34, ease=0.032, flare_end=0.9))
    parts_t.append(pauldron(gid_t + '_yokeR', R, yoke_paint, reach=0.34, ease=0.032, flare_end=0.9))
    entries.append(assemble_garment(gid_t, 'Cartographer Labyrinth Greatcoat & Waistcoat', 'torso', 'historians', parts_t))

    # --- BACK: Equippable structured saddle-leather field pack / codex rucksack ---
    gid_b = f'order_{sex}_cartographer_pack'
    parts_b = []
    pack_paint = P('clay', 0.05, [
        B('top', 0.0, 0.04, 'solid', 'leather'),
        B('bottom', 0.0, 0.03, 'solid', 'leather'),
    ], [
        PN(0.18, 0.24, 'solid', 'leather', 'clay', 0.10),
        PN(0.76, 0.82, 'solid', 'leather', 'clay', 0.10),
    ], fabric='leather.polished')
    pad_b, anc_b = _order_dorsal_pad(gid_b, P('leather', 0.05, fabric='leather.polished'),
                                     z_off=-0.03, pad_size=(0.24, 0.046, 0.28), clearance=0.045)
    parts_b.append(pad_b)
    back_c = anc_b + np.array([0.0, 0.012, 0.0])
    parts_b.append(blob(gid_b + '_backpack', back_c, (0.24, 0.11, 0.30), pack_paint,
                        n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2'))
    parts_b.append(blob(gid_b + '_pack_top', back_c + np.array([0.0, 0.004, 0.13]), (0.22, 0.11, 0.08),
                        P('leather', 0.05), n=12, rows=5, out=BACK_DIR, rigid_joint='Spine2'))
    for sd in (-1, 1):
        parts_b.append(blob(f'{gid_b}_pack_pocket_{sd}', back_c + np.array([sd * 0.115, 0.016, -0.03]), (0.06, 0.08, 0.16),
                            P('clay', 0.05, [B('top', 0.0, 0.02, 'solid', 'brass')]), n=10, rows=5,
                            out=np.array([sd * 1.0, 0, 0]), rigid_joint='Spine2'))
    _lock_rigid_pack(parts_b)
    parts_b.extend(pack_straps(gid_b, P('leather', 0.05, fabric='leather.polished')))
    entries.append(assemble_garment(gid_b, 'Cartographer Leather Codex Rucksack', 'back', 'historians', parts_b))

    # --- FEET: Ornate madder-and-cream labyrinth embroidered high boots ---
    gid_f = f'order_{sex}_cartographer_boots'
    boot_sole_paint = P('madder', 0.05, [B('top', 0.0, 0.01, 'solid', 'cream')], fabric='leather.polished')
    boot_upper_paint = P('madder', 0.05, [
        B('top', 0.0, 0.04, 'solid', 'holyred'),
        B('bottom', 0.0, 0.03, 'solid', 'leather'),
    ], [
        PN(0.0, 1.0, 'labyrinth_panel', 'cream', 'madder', 0.12),
        PN(0.22, 0.26, 'solid', 'brass', 'madder', 0.10),
        PN(0.74, 0.78, 'solid', 'brass', 'madder', 0.10),
    ], fabric='leather.polished')
    parts_f = boots(gid_f, boot_sole_paint, boot_upper_paint, top=0.68, ease_top=0.028)
    entries.append(assemble_garment(gid_f, 'Cartographer Embroidered Labyrinth High Boots', 'feet', 'historians', parts_f))
    return entries


# ===========================================================================================================
# 2. LISTENER OF "THE EAR" (`order_m/f_listener_*`)
# ===========================================================================================================
def _build_order_listener(sex, body_id):
    """Listener of 'The Ear' — Radio-Dish Astrologer-Monk (`order_m/f_listener_*`)."""
    set_body(body_id)
    entries = []

    # --- HEADPIECE: Brass-and-Bakelite Acoustic Headset over Full-Occipital Order-Blue & Saffron Skullcap ---
    gid_h = f'order_{sex}_listener_headset'
    a, b, up, bk, left = head_frame()
    parts_h = []

    # 1. Close-fitting saffron-piped Order-blue monastic skullcap wrapping down the occiput/nape (f_low=0.14)
    cap_p = P('orderblue', 0.04, [
        B('bottom', 0.0, 0.018, 'solid', 'osaffron'),
        B('bottom', 0.018, 0.032, 'solid', 'omaroon'),
        B('top', 0.0, 0.02, 'solid', 'gold'),
    ], fabric=WOOL)
    sk_cap = _order_skullcap(gid_h + '_skullcap', cap_p, f_brow=0.60, f_low=0.14, high=1.10, ease=0.018, rows=13, n=38)
    parts_h.append(sk_cap)

    # 2. Twin leather-cushioned bakelite & brass acoustic ear-cups seated flush on the skullcap over Left & Right ears
    ear_f = 0.28
    c_ear = a + (b - a) * ear_f
    cushion_p = P('soot', 0.04, [B('top', 0.0, 0.25, 'solid', 'leather')], fabric='leather.polished')
    brass_cup_p = P('brass', 0.02, [B('top', 0.0, 0.35, 'procrastinator_wheel', 'godteal', 'brass', 0.04)], fabric='metal.bronze')
    arch_pts = []
    for sd, tag in ((-1, 'R'), (1, 'L')):
        d_e = left * sd - bk * 0.06
        d_e /= np.linalg.norm(d_e)
        pos_c = _host_anchor(sk_cap, c_ear + d_e * 0.105) + d_e * 0.005
        parts_h.append(rosette(f'{gid_h}_cushion_{tag}', pos_c, d_e, bk, 0.038, cushion_p, n=14, thick=0.016, rigid_joint='Head'))
        parts_h.append(rosette(f'{gid_h}_cup_{tag}', pos_c + d_e * 0.012, d_e, bk, 0.028, brass_cup_p, n=14, thick=0.014, rigid_joint='Head'))
        if sd == -1:
            ant_a = pos_c + d_e * 0.016 + up * 0.02
            ant_b = ant_a + up * 0.12 + left * (sd * 0.015)
            parts_h.append(horn(gid_h + '_aerial', [ant_a, ant_b], 0.005, 0.002, P('copper', 0.02, fabric='metal.bronze'),
                                n=8, rows=5, rigid_joint='Head'))
        else:
            boom_a = pos_c + d_e * 0.010 - up * 0.010
            boom_b = c_ear + left * (sd * 0.088) - bk * 0.085 - up * 0.045
            boom_c = c_ear + left * (sd * 0.042) - bk * 0.128 - up * 0.062
            parts_h.append(horn(gid_h + '_boom', [boom_a, boom_b, boom_c], 0.006, 0.008,
                                P('brass', 0.02, [B('top', 0.0, 0.25, 'solid', 'soot')], fabric='metal.bronze'),
                                n=8, rows=6, rigid_joint='Head'))

    # 3. Over-the-head spring-steel & brass headband arch seated snugly along `sk_cap`
    for k in range(11):
        ang = -0.48 * math.pi + 0.96 * math.pi * (k / 10.0)
        d_arch = up * math.cos(ang) + left * math.sin(ang) - bk * 0.04
        d_arch /= np.linalg.norm(d_arch)
        c_k = a + (b - a) * (0.28 + 0.44 * math.cos(ang))
        p_cap_k = _host_anchor(sk_cap, c_k + d_arch * 0.12)
        arch_pts.append(p_cap_k + d_arch * 0.006)
    parts_h.append(horn(gid_h + '_headband', arch_pts, 0.009, 0.009,
                        P('brass', 0.02, [B('top', 0.0, 0.3, 'stripes', 'soot', 'brass', 0.02)], fabric='metal.bronze'),
                        n=8, rows=11, rigid_joint='Head'))

    entries.append(assemble_garment(gid_h, 'Listener of The Ear Acoustic Headset & Skullcap', 'head', 'historians', parts_h,
                                    covers_hair=True, covers_face=False))

    # --- TORSO: Sleeveless Maroon Chuba over Saffron Shirt + Proud Crossed Chest-Desk Harness & Dish Badge ---
    gid_t = f'order_{sex}_listener_coat'
    parts_t = []
    chuba_p = P('omaroon', 0.04, [
        B('bottom', 0.0, 0.03, 'solid', 'osaffron'),
        B('bottom', 0.03, 0.08, 'fret', 'gold', 'orderblue', 0.06),
        B('top', 0.0, 0.02, 'solid', 'osaffron'),
    ], [
        PN(0.46, 0.54, 'solid', 'osaffron', 'omaroon', 1.0, down=0.45),
        PN(0.43, 0.46, 'solid', 'orderblue', 'omaroon', 1.0, down=0.52),
        PN(0.54, 0.57, 'solid', 'orderblue', 'omaroon', 1.0, down=0.52),
    ], fabric=WOOL)
    sl_p = P('osaffron', 0.04, [
        B('bottom', 0.0, 0.06, 'solid', 'orderblue'),
        B('bottom', 0.06, 0.08, 'solid', 'gold'),
    ], fabric=COTTON)

    chuba_body = torso_tube(gid_t, core.TOP, core.KNEE - 0.08, 0.018, chuba_p, n=48,
                            hang_from=core.WAIST - 0.03, flare=0.14, group_below=core.CROTCH + 0.02, hull_from=core.CHEST + 0.02)
    chuba_col = stand_collar(gid_t, P('osaffron', 0.04, [B('top', 0.0, 0.012, 'solid', 'orderblue')]), high=0.042)
    chuba_slv = sleeves(gid_t, 'wrist', 0.018, sl_p, ease_end=0.030, rows=9)
    parts_t.extend([chuba_body, chuba_col] + chuba_slv)

    # High-density proud clavicle-draped leather harness straps + Order-blue proud waist sash
    strap_p = P('leather', 0.04, [B('top', 0.0, 0.007, 'solid', 'brass'), B('bottom', 0.0, 0.007, 'solid', 'brass')],
                fabric='leather.polished')
    har_L = _proud_crossed_sash(gid_t + '_harness_L', strap_p, [chuba_body] + chuba_slv,
                                z_low=core.WAIST + 0.005, z_high=core.TOP - 0.032, width=0.040,
                                high=math.pi * 0.46, clearance=0.0088, rows=7, n=64)
    har_R = _proud_crossed_sash(gid_t + '_harness_R', strap_p, [chuba_body, har_L] + chuba_slv,
                                z_low=core.WAIST + 0.005, z_high=core.TOP - 0.032, width=0.040,
                                high=-math.pi * 0.46, clearance=0.0088, rows=7, n=64)
    sash_p = P('orderblue', 0.04, [B('top', 0.0, 0.012, 'solid', 'gold'), B('bottom', 0.0, 0.012, 'solid', 'osaffron')], fabric=WOOL)
    sash_pt = _proud_belt(gid_t + '_sash', core.WAIST - 0.038, core.WAIST + 0.038, sash_p,
                          [chuba_body, har_L, har_R], clearance=0.0088, n=56, rows=7, role='band')
    parts_t.extend([har_L, har_R, sash_pt])

    # Brass-bound Slate & Slide-Rule Chest-Desk over the sternum + Parabolic Dish & Three Evidentials Medallion
    desk_c = _host_anchor(har_R, chest_front(core.CHEST - 0.025, 0.032)) + FRONT * 0.006
    desk_p = P('slate', 0.03, [
        B('top', 0.0, 0.02, 'solid', 'brass'),
        B('bottom', 0.0, 0.02, 'solid', 'brass'),
    ], [
        PN(0.12, 0.88, 'circuit_schematic', 'godteal', 'slate', 0.08),
    ], fabric='metal.iron')
    desk_pt = blob(gid_t + '_chest_desk', desk_c, (0.145, 0.020, 0.100), desk_p, n=14, rows=5, out=FRONT, rigid_joint='Spine2')
    desk_pt.no_conform = True
    parts_t.append(desk_pt)

    dish_c = _host_anchor(chuba_body, chest_front(core.CHEST + 0.058, 0.024)) + FRONT * 0.008
    dish_pt = rosette(gid_t + '_dish_badge', dish_c, FRONT, np.array([1.0, 0, 0]), 0.034,
                      P('brass', 0.02, [B('top', 0.0, 0.45, 'procrastinator_wheel', 'godteal', 'orderblue', 0.04)], fabric='metal.gold'),
                      n=14, thick=0.010, rigid_joint='Spine2')
    dish_pt.no_conform = True
    parts_t.append(dish_pt)

    # Twin cylindrical brass-capped wax-cylinder log cases anchored flush onto the proud waist sash
    cyl_p = P('saddle', 0.04, [B('top', 0.0, 0.03, 'solid', 'brass'), B('bottom', 0.0, 0.03, 'solid', 'brass')], fabric='leather.polished')
    for sd, tag in ((-1, 'R'), (1, 'L')):
        d_lr = np.array([sd * 0.72, -0.69, 0.0])
        d_lr /= np.linalg.norm(d_lr)
        c_pos = _host_anchor(sash_pt, spine_at(core.WAIST + 0.012) + d_lr * 0.18) + d_lr * 0.014
        lr_pt = tube(f'{gid_t}_logroll_{tag}', [c_pos + np.array([0, 0, 0.052]), c_pos - np.array([0, 0, 0.052])],
                     0.020, cyl_p, n=12, rigid_joint='Spine1')
        lr_pt.no_conform = True
        parts_t.append(lr_pt)

    entries.append(assemble_garment(gid_t, 'Listener of The Ear Chuba, Chest-Desk & Log-Rolls', 'torso', 'historians', parts_t))
    return entries


# ===========================================================================================================
# 3. KEEPER OF THE VAULT & THE PROCRASTINATOR (`order_m/f_keeper_*`)
# ===========================================================================================================
def _build_order_keeper(sex, body_id):
    """Keeper of the Vault & The Procrastinator — Eight Seals Containment Monk (`order_m/f_keeper_*`)."""
    set_body(body_id)
    entries = []

    # --- HEADPIECE: Lead-Lined Vault Containment Cowl & Blue-Glass Hazard Visor (for LS-006 The Second Sun) ---
    gid_h = f'order_{sex}_keeper_cowl'
    a, b, up, bk, left = head_frame()
    parts_h = []

    visor_p = P('slate', 0.03, [
        B('top', 0.0, 0.02, 'solid', 'brass'),
        B('bottom', 0.0, 0.02, 'solid', 'brass'),
    ], [
        PN(0.0, 1.0, 'keeper_visor', 'godteal', 'slate', 1.0),
    ], fabric='metal.iron')
    parts_h.append(sculpted_faceplate(gid_h + '_visor', visor_p, f_top=0.76, f_bot=-0.04, ease=0.016, span=0.46, rows=16, cols=25))

    cowl_p = P('omaroon', 0.04, [
        B('top', 0.0, 0.03, 'solid', 'brass'),
        B('bottom', 0.0, 0.04, 'solid', 'slate'),
    ], [
        PN(0.40, 0.60, 'quilt', 'slate', 'omaroon', 0.10),
    ], fabric='cloth.canvas.oiled')
    parts_h.append(hood(gid_h + '_hood', cowl_p, ease=0.036, ease_low=0.056, open_front=0.82, low=-0.56, rows=16, n=36, peak=0.05, high=1.06))

    c_brow = a + (b - a) * 0.78
    h_brow = first_hit(c_brow, -bk) or 0.102
    brow_c = c_brow - bk * (h_brow + 0.028)
    parts_h.append(rosette(gid_h + '_seal_wheel', brow_c, -bk, left, 0.036,
                           P('brass', 0.02, [B('top', 0.0, 0.5, 'procrastinator_wheel', 'godteal', 'brass', 0.04)], fabric='metal.gold'),
                           n=14, thick=0.014, rigid_joint='Head'))

    entries.append(assemble_garment(gid_h, 'Keeper of the Vault Lead-Lined Cowl & Blue-Glass Visor', 'head', 'historians', parts_h,
                                    covers_hair=True, covers_face=True))

    # --- TORSO: Lead-Lined Containment Robe, 7+1 Seal Plaques & Hip Stasis-Meter ---
    gid_t = f'order_{sex}_keeper_robe'
    parts_t = []
    robe_p = P('omaroon', 0.04, [
        B('bottom', 0.0, 0.04, 'solid', 'slate'),
        B('bottom', 0.04, 0.14, 'fret', 'brass', 'orderblue', 0.08),
        B('top', 0.0, 0.03, 'solid', 'brass'),
    ], [
        PN(0.37, 0.63, 'quilt', 'orderblue', 'slate', 0.14),
        PN(0.34, 0.37, 'solid', 'brass', 'omaroon', 1.0),
        PN(0.63, 0.66, 'solid', 'brass', 'omaroon', 1.0),
        PN(0.0, 0.10, 'quilt', 'orderblue', 'slate', 0.14),
        PN(0.90, 1.0, 'quilt', 'orderblue', 'slate', 0.14),
    ], fabric='cloth.lead.oiled')
    mantle_p = P('slate', 0.03, [
        B('bottom', 0.0, 0.03, 'solid', 'brass'),
        B('bottom', 0.03, 0.08, 'dentils', 'osaffron', 'omaroon', 0.04),
    ], fabric='cloth.lead.oiled')
    sl_p = P('orderblue', 0.04, [
        B('bottom', 0.0, 0.08, 'quilt', 'brass', 'slate', 0.08),
        B('bottom', 0.08, 0.10, 'solid', 'osaffron'),
    ], fabric='cloth.lead.oiled')

    robe_body = torso_tube(gid_t, core.TOP, core.ANKLE + 0.04, 0.018, robe_p, n=48,
                           hang_from=core.WAIST - 0.03, flare=0.18, group_below=core.CROTCH + 0.02, hull_from=core.CHEST + 0.02)
    parts_t.append(robe_body)
    parts_t.append(collar_disc(gid_t + '_lead_mantle', 0.092, mantle_p, drop=0.068, rows=6, n=42, scallop=0.04, ease=0.022))
    parts_t.extend(sleeves(gid_t, 'wrist', 0.020, sl_p, ease_end=0.028, rows=9))

    # Wide bronze-and-lead containment waist girdle
    belt_p = P('slate', 0.03, [
        B('top', 0.0, 0.015, 'solid', 'brass'),
        B('bottom', 0.0, 0.015, 'solid', 'brass'),
    ], [PN(0.45, 0.55, 'procrastinator_wheel', 'godteal', 'brass', 0.08)], fabric='metal.iron')
    belt_pt = _proud_belt(gid_t + '_belt', core.WAIST - 0.040, core.WAIST + 0.040, belt_p,
                          [robe_body], clearance=0.0088, n=54, rows=7, role='band')
    parts_t.append(belt_pt)

    plaque_bronze = P('brass', 0.02, [B('top', 0.0, 0.008, 'solid', 'osaffron'), B('bottom', 0.0, 0.008, 'solid', 'godteal')], fabric='metal.gold')
    plaque_blank = P('slate', 0.02, [B('top', 0.0, 0.006, 'solid', 'iron')], fabric='metal.iron')
    for idx_p in range(8):
        ang_p = -0.30 * math.pi + 0.60 * math.pi * (idx_p / 7.0)
        z_p = core.CHEST + 0.01 - 0.055 * math.cos(ang_p * 1.3)
        x_p = 0.115 * math.sin(ang_p)
        pos_p = chest_front(z_p, 0.025, x=x_p)
        p_mat = plaque_blank if idx_p == 7 else plaque_bronze
        parts_t.append(blob(f'{gid_t}_seal_plaque_{idx_p}', pos_p, (0.022, 0.010, 0.032), p_mat,
                            n=8, rows=5, out=FRONT, rigid_joint='Spine2'))

    c_hip = spine_at(core.WAIST - 0.03)
    d_meter = np.array([-0.82, -0.55, 0.0])
    d_meter /= np.linalg.norm(d_meter)
    pos_m = _host_anchor(belt_pt, c_hip + d_meter * 0.18) + d_meter * 0.018
    meter_p = P('brass', 0.02, [
        B('top', 0.0, 0.022, 'solid', 'slate'),
        B('bottom', 0.0, 0.022, 'solid', 'slate'),
    ], [PN(0.0, 1.0, 'procrastinator_wheel', 'godteal', 'orderblue', 0.06)], fabric='metal.gold')
    m_pt = tube(gid_t + '_stasis_meter', [pos_m + np.array([0, 0, 0.058]), pos_m - np.array([0, 0, 0.058])],
                0.026, meter_p, n=14, rigid_joint='Hips')
    m_pt.no_conform = True
    parts_t.append(m_pt)

    entries.append(assemble_garment(gid_t, 'Keeper Lead-Lined Containment Robe & Eight Seal Plaques', 'torso', 'historians', parts_t))

    # --- BACK: Dorsal Procrastinator Stasis-Capacitor & Relic-Containment Cask ---
    gid_b = f'order_{sex}_keeper_pack'
    parts_b = []
    pad_b, anc_b = _order_dorsal_pad(gid_b, P('slate', 0.03, [B('top', 0.0, 0.02, 'solid', 'brass')], fabric='cloth.lead.oiled'),
                                     z_off=-0.02, pad_size=(0.24, 0.046, 0.26), clearance=0.045)
    parts_b.append(pad_b)
    back_c = anc_b + np.array([0.0, 0.058, 0.0])

    drum_p = P('brass', 0.02, [
        B('top', 0.0, 0.035, 'solid', 'slate'),
        B('bottom', 0.0, 0.035, 'solid', 'slate'),
        B('top', 0.035, 0.050, 'solid', 'gold'),
        B('bottom', 0.035, 0.050, 'solid', 'gold'),
    ], [
        PN(0.0, 1.0, 'procrastinator_wheel', 'godteal', 'omaroon', 0.10),
    ], fabric='metal.gold')
    parts_b.append(tube(gid_b + '_stasis_drum', [back_c + np.array([0.0, 0.0, 0.16]), back_c + np.array([0.0, 0.0, -0.14])],
                        0.072, drum_p, n=18, rigid_joint='Spine2'))
    lid_p = P('brass', 0.02, [B('top', 0.0, 0.35, 'procrastinator_wheel', 'godteal', 'slate', 0.06)], fabric='metal.gold')
    parts_b.append(blob(gid_b + '_drum_lid_top', back_c + np.array([0.0, 0.0, 0.162]), (0.148, 0.028, 0.148), lid_p,
                        n=18, rows=5, out=np.array([0.0, 0.0, 1.0]), rigid_joint='Spine2'))
    parts_b.append(blob(gid_b + '_drum_lid_bot', back_c + np.array([0.0, 0.0, -0.142]), (0.148, 0.028, 0.148), lid_p,
                        n=18, rows=5, out=np.array([0.0, 0.0, -1.0]), rigid_joint='Spine2'))

    lead_tube_p = P('slate', 0.03, [
        B('top', 0.0, 0.035, 'solid', 'brass'),
        B('bottom', 0.0, 0.035, 'solid', 'brass'),
        B('top', 0.08, 0.16, 'solid', 'godteal'),
    ], fabric='metal.iron')
    for sd, tag in ((-1, 'R'), (1, 'L')):
        t_c = anc_b + np.array([sd * 0.098, 0.028, 0.0])
        parts_b.append(tube(f'{gid_b}_relic_tube_{tag}', [t_c + np.array([0, 0, 0.13]), t_c + np.array([0, 0, -0.11])],
                            0.032, lead_tube_p, n=12, rigid_joint='Spine2'))
        parts_b.append(blob(f'{gid_b}_relic_lid_top_{tag}', t_c + np.array([0, 0, 0.132]), (0.066, 0.018, 0.066), lid_p,
                            n=12, rows=4, out=np.array([0.0, 0.0, 1.0]), rigid_joint='Spine2'))
        parts_b.append(blob(f'{gid_b}_relic_lid_bot_{tag}', t_c + np.array([0, 0, -0.112]), (0.066, 0.018, 0.066), lid_p,
                            n=12, rows=4, out=np.array([0.0, 0.0, -1.0]), rigid_joint='Spine2'))
    _lock_rigid_pack(parts_b)
    parts_b.extend(pack_straps(gid_b, P('slate', 0.04, [B('top', 0.0, 0.008, 'solid', 'brass')], fabric='leather.polished')))

    entries.append(assemble_garment(gid_b, 'Keeper Procrastinator Stasis-Drum & Relic Cask', 'back', 'historians', parts_b))

    # --- FEET: Heavy Lead-Soled Muffled Vault Boots ---
    gid_f = f'order_{sex}_keeper_boots'
    parts_f = boots(gid_f, P('slate', 0.04, fabric='metal.iron'),
                    P('omaroon', 0.04, [B('top', 0.0, 0.04, 'solid', 'brass'), B('bottom', 0.0, 0.03, 'solid', 'slate')], fabric=WOOL),
                    top=0.52, ease_top=0.032)
    entries.append(assemble_garment(gid_f, 'Keeper Lead-Soled Vault Containment Boots', 'feet', 'historians', parts_f))
    return entries


# ===========================================================================================================
# 4. MASTER OF ARMS / PROCRASTINATOR CHRONO-MONK (`order_m/f_chronomonk_*`)
# ===========================================================================================================
def _build_order_chronomonk(sex, body_id):
    """Master of Arms / Procrastinator Chrono-Monk — Lightning Kung-Fu (`order_m/f_chronomonk_*`)."""
    set_body(body_id)
    entries = []

    # --- HEADPIECE: Braided Saffron Brow-Cord & Third-Eye Evidential Medallion (`covers_hair=False`) ---
    gid_h = f'order_{sex}_chronomonk_band'
    a, b, up, bk, left = head_frame()
    parts_h = []

    band_p = P('osaffron', 0.04, [
        B('top', 0.0, 0.006, 'solid', 'gold'),
        B('bottom', 0.0, 0.006, 'solid', 'omaroon'),
    ], fabric=COTTON)
    parts_h.append(crown_band(gid_h + '_browband', band_p, f0=0.56, f1=0.66, ease=0.004, flare=0.001, rows=6, n=44))

    c_brow = a + (b - a) * 0.61
    h_brow = first_hit(c_brow, -bk) or 0.102
    brow_c = c_brow - bk * (h_brow + 0.0065)
    parts_h.append(rosette(gid_h + '_third_eye', brow_c, -bk, left, 0.022,
                           P('brass', 0.02, [B('top', 0.0, 0.45, 'procrastinator_wheel', 'godteal', 'brass', 0.035)], fabric='metal.gold'),
                           n=12, thick=0.009, rigid_joint='Head'))

    c_occ = a + (b - a) * 0.58
    h_occ = first_hit(c_occ, bk) or 0.102
    knot_c = c_occ + bk * (h_occ + 0.008)
    parts_h.append(blob(gid_h + '_knot', knot_c, (0.036, 0.020, 0.030), band_p,
                        n=12, rows=5, out=bk, rigid_joint='Head'))
    for sd, tag in ((-1, 'R'), (1, 'L')):
        t0 = knot_c - bk * 0.005 + left * (sd * 0.012) - up * 0.006
        t1 = knot_c + bk * 0.038 - up * 0.088 + left * (sd * 0.036)
        t2 = t1 + bk * 0.028 - up * 0.105 + left * (sd * 0.018)
        parts_h.append(horn(f'{gid_h}_tail_{tag}', [t0, t1, t2], 0.015, 0.006, band_p, n=8, rows=6, rigid_joint='Head'))

    entries.append(assemble_garment(gid_h, 'Chrono-Monk Third-Eye Evidential Brow-Cord', 'head', 'historians', parts_h,
                                    covers_hair=False, covers_face=False))

    # --- TORSO: Martial Kesa Tunic, Proud Diagonal Kesa Sash, Kidney Belt & Forearm Bracers ---
    gid_t = f'order_{sex}_chronomonk_robe'
    parts_t = []
    tunic_p = P('osaffron', 0.04, [
        B('bottom', 0.0, 0.03, 'solid', 'omaroon'),
        B('bottom', 0.03, 0.07, 'fret', 'gold', 'orderblue', 0.06),
        B('top', 0.0, 0.02, 'solid', 'orderblue'),
    ], [
        PN(0.52, 0.78, 'quilt', 'indigo', 'orderblue', 0.10, down=core.TOP - core.WAIST + 0.02),
        PN(0.48, 0.52, 'solid', 'gold', 'omaroon', 1.0, down=core.TOP - core.WAIST + 0.02),
    ], fabric=COTTON)
    zen_p = P('omaroon', 0.04, [
        B('top', 0.0, 0.018, 'solid', 'gold'),
        B('bottom', 0.0, 0.018, 'solid', 'osaffron'),
    ], fabric=WOOL)

    hem = core.CROTCH - 0.12 if sex == 'm' else core.CROTCH - 0.15
    tunic_body = torso_tube(gid_t, core.TOP, hem, 0.016, tunic_p, n=48, rows=20,
                            hang_from=core.WAIST - 0.02, flare=0.11, group_below=core.CROTCH + 0.02, hull_from=core.CHEST + 0.02)
    slv_pts = sleeves(gid_t, 'wrist', 0.012, P('orderblue', 0.04, [B('bottom', 0.0, 0.025, 'solid', 'gold')], fabric=COTTON),
                      ease_end=0.012, rows=12, n=24)
    # High-density 64-col diagonal martial kesa sash seated +9.0mm proud over tunic & sleeves
    kesa_pt = _proud_crossed_sash(gid_t + '_kesa', zen_p, [tunic_body] + slv_pts,
                                  z_low=core.WAIST + 0.005, z_high=core.SHOULDER + 0.020,
                                  width=0.090, high=math.pi * 0.46, clearance=0.0090, rows=7, n=64)

    # Wide Brass-and-Godteal Prayer-Wheel Kidney Belt (+9.0mm proud over tunic + kesa)
    belt_p = P('omaroon', 0.03, [
        B('top', 0.0, 0.015, 'solid', 'brass'),
        B('bottom', 0.0, 0.015, 'solid', 'brass'),
    ], [PN(0.0, 1.0, 'quilt', 'gold', 'omaroon', 0.08)], fabric='leather.polished')
    belt_pt = _proud_belt(gid_t + '_belt', core.WAIST - 0.045, core.WAIST + 0.045, belt_p,
                          [tunic_body, kesa_pt], clearance=0.0090, n=56, rows=7, role='band')
    parts_t.extend([tunic_body] + slv_pts + [kesa_pt, belt_pt])

    wheel_p = P('brass', 0.02, [
        B('top', 0.0, 0.012, 'solid', 'gold'),
        B('bottom', 0.0, 0.012, 'solid', 'gold'),
    ], [PN(0.0, 1.0, 'procrastinator_wheel', 'godteal', 'orderblue', 0.05)], fabric='metal.gold')
    c_w = spine_at(core.WAIST)
    for wi in range(6):
        ang_w = math.pi + (wi - 2.5) * 0.36
        d_w = np.array([math.sin(ang_w), math.cos(ang_w), 0.0])
        pos_w = _host_anchor(belt_pt, c_w + d_w * 0.18) + d_w * 0.012
        pw_pt = tube(f'{gid_t}_pwheel_{wi}', [pos_w + np.array([0, 0, 0.036]), pos_w - np.array([0, 0, 0.036])],
                     0.018, wheel_p, n=12, rigid_joint='Hips')
        pw_pt.no_conform = True
        parts_t.append(pw_pt)

    # Bronze-splinted `orderblue` & `godteal` Forearm Lightning-Bracers
    bracer_p = P('orderblue', 0.03, [
        B('top', 0.0, 0.02, 'solid', 'brass'),
        B('bottom', 0.0, 0.02, 'solid', 'brass'),
    ], [
        PN(0.20, 0.80, 'procrastinator_wheel', 'godteal', 'brass', 0.07),
    ], fabric='metal.bronze')
    for s in (L, R):
        e_j, h_j = J(s + 'ForeArm'), J(s + 'Hand')
        vb = limb_tube(f'{gid_t}_bracer_{s[0]}', e_j + (h_j - e_j) * 0.14, e_j + (h_j - e_j) * 0.88,
                       0.022, bracer_p, n=16, rows=6, bvh=core.BVH_A, rmax=0.10, role='cuff', side=s[0])
        vb.rigid_joint = s + 'ForeArm'
        parts_t.append(vb)

    entries.append(assemble_garment(gid_t, 'Chrono-Monk Martial Kesa & Prayer-Wheel Kidney Belt', 'torso', 'historians', parts_t))

    # --- LEGS: Gathered Martial Breeches ---
    gid_l = f'order_{sex}_chronomonk_pants'
    pants_p = P('omaroon', 0.05, [
        B('bottom', 0.0, 0.035, 'solid', 'osaffron'),
        B('bottom', 0.035, 0.06, 'solid', 'orderblue'),
    ], fabric=COTTON)
    parts_l = trousers(gid_l, pants_p, ease=0.018, ease_end=0.014, cuff=core.ANKLE + 0.09)
    entries.append(assemble_garment(gid_l, 'Chrono-Monk Gathered Martial Breeches', 'legs', 'historians', parts_l, legged=True))

    # --- FEET: Spiral Shin-Puttees & Monastic Martial Sandals ---
    gid_f = f'order_{sex}_chronomonk_puttees'
    puttee_p = P('orderblue', 0.04, [
        B('top', 0.0, 0.03, 'solid', 'brass'),
        B('top', 0.03, 0.42, 'stripes', 'osaffron', 'orderblue', 0.022),
        B('bottom', 0.0, 0.03, 'solid', 'omaroon'),
    ], fabric=COTTON)
    parts_f = boots(gid_f, P('earth', 0.08), puttee_p, top=0.54, ease_top=0.024)
    entries.append(assemble_garment(gid_f, 'Chrono-Monk Spiral Puttees & Martial Tabi', 'feet', 'historians', parts_f))
    return entries


# ===========================================================================================================
# 5. LONGSONG CITADEL WARDEN / DOB-DOB MONASTIC GUARD (`order_m/f_warden_*`)
# ===========================================================================================================
def _build_order_warden(sex, body_id):
    """Longsong Citadel Warden / Dob-dob Monastic Guard (`order_m/f_warden_*`)."""
    set_body(body_id)
    entries = []

    # --- HEADPIECE: Tibetan 8-Plate Fluted Iron-and-Brass Helmet, Quilted Aventail & Saffron-Maroon Crest ---
    gid_h = f'order_{sex}_warden_helm'
    a, b, up, bk, left = head_frame()
    parts_h = []

    av_p = P('omaroon', 0.04, [
        B('bottom', 0.0, 0.025, 'solid', 'brass'),
        B('top', 0.0, 0.02, 'solid', 'osaffron'),
    ], [PN(0.0, 1.0, 'quilt', 'brass', 'omaroon', 0.07)], fabric=WOOL)
    fs_av = np.linspace(-0.24, 0.48, 7)
    angs_av = np.linspace(-0.62 * math.pi, 0.62 * math.pi, 26)
    Av_grid = []
    for k_a, f in enumerate(fs_av):
        f_ray = max(f, 0.38)
        c_ray = a + (b - a) * f_ray
        c = a + (b - a) * f
        Av_grid.append([p + (c - c_ray) + bk * (0.016 * (1.0 - k_a / 6.0))
                        for p in ring_points(c_ray, bk, left, angs_av, 0.022 + 0.018 * (1.0 - k_a / 6.0), rmin=0.05, rmax=0.20)])
    parts_h.append(Part(gid_h + '_aventail', np.array(Av_grid), False, ['body'] * len(fs_av), av_p, rigid_joint='Head'))

    helm_p = P('iron', 0.03, [
        B('bottom', 0.0, 0.035, 'solid', 'brass'),
        B('bottom', 0.035, 0.075, 'fret', 'osaffron', 'omaroon', 0.05),
        B('top', 0.0, 0.04, 'solid', 'brass'),
    ], [
        PN(0.0, 1.0, 'fluted', 'brass', 'iron', 0.09),
    ], fabric='metal.iron')
    dome_pt = tower_hat(gid_h + '_dome', 0.16, lambda s: 1.05 * (1.0 - 0.52 * (s ** 1.7)), helm_p,
                        f=0.48, ease=0.024, rows=10, n=36)
    parts_h.append(dome_pt)

    c_brow = a + (b - a) * 0.56
    h_brow = first_hit(c_brow, -bk) or 0.102
    brow_c = c_brow - bk * (h_brow + 0.032)
    parts_h.append(rosette(gid_h + '_brow_seal', brow_c, -bk, left, 0.032,
                           P('brass', 0.02, [B('top', 0.0, 0.45, 'procrastinator_wheel', 'osaffron', 'brass', 0.04)], fabric='metal.gold'),
                           n=12, thick=0.012, rigid_joint='Head'))
    crest_p = P('osaffron', 0.05, [
        B('top', 0.0, 0.05, 'stripes', 'omaroon', 'osaffron', 0.015),
        B('bottom', 0.0, 0.018, 'solid', 'brass'),
    ], fabric=WOOL)
    parts_h.append(crest(gid_h + '_plume', 0.085, crest_p, rows=6, cols=15, sweep=0.04, a0=-0.82, a1=1.12, host_part=dome_pt))

    entries.append(assemble_garment(gid_h, 'Citadel Warden Fluted Iron-Brass Helmet & Plume', 'head', 'historians', parts_h,
                                    covers_hair=True, covers_face=False))

    # --- TORSO: Waist-Separated Lamellar Brigandine Cuirass + Saffron Robe Skirt + Proud War-Belt ---
    gid_t = f'order_{sex}_warden_cuirass'
    parts_t = []
    # Lower saffron & maroon monastic robe skirt (`WAIST + 0.010 .. KNEE - 0.12`, cleanly separated from upper cuirass!)
    skirt_p = P('osaffron', 0.04, [
        B('bottom', 0.0, 0.03, 'solid', 'omaroon'),
        B('bottom', 0.03, 0.12, 'quilt', 'brass', 'orderblue', 0.10),
    ], fabric=WOOL)
    skirt_pt = torso_tube(gid_t + '_robe_skirt', core.WAIST + 0.010, core.KNEE - 0.12, 0.023, skirt_p,
                          n=48, rows=13, hang_from=core.WAIST - 0.025, flare=0.14,
                          group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    parts_t.append(skirt_pt)

    # Upper torso iron, brass & maroon lamellar brigandine cuirass (`TOP + 0.005 .. WAIST - 0.030`)
    cuirass_p = P('omaroon', 0.04, [
        B('top', 0.0, 0.025, 'solid', 'brass'),
        B('bottom', 0.0, 0.06, 'dentils', 'brass', 'iron', 0.04),
    ], [
        PN(0.0, 1.0, 'polos_mosaic', 'iron', 'omaroon', 0.09),
        PN(0.42, 0.58, 'polos_mosaic', 'brass', 'orderblue', 0.08),
    ], fabric='metal.iron')
    cuirass_pt = torso_tube(gid_t + '_cuirass', core.TOP + 0.005, core.WAIST - 0.030, 0.026, cuirass_p,
                            n=48, rows=14, hull_from=core.CHEST + 0.02)
    parts_t.append(cuirass_pt)

    # Polished round bronze Melong Mirror-Gorget on the sternum
    melong_c = chest_front(core.CHEST, 0.031)
    parts_t.append(rosette(gid_t + '_melong', melong_c, FRONT, np.array([1.0, 0, 0]), 0.062,
                           P('brass', 0.02, [B('top', 0.0, 0.45, 'procrastinator_wheel', 'godteal', 'brass', 0.05)], fabric='metal.gold'),
                           n=18, thick=0.014, rigid_joint='Spine2'))

    # Lamellar shoulder pauldrons + saffron sleeves + iron-and-brass vambraces
    sh_p = P('orderblue', 0.04, [
        B('bottom', 0.0, 0.03, 'solid', 'brass'),
        B('top', 0.0, 0.02, 'solid', 'osaffron'),
    ], [PN(0.0, 1.0, 'polos_mosaic', 'brass', 'orderblue', 0.08)], fabric='metal.bronze')
    parts_t.append(pauldron(gid_t + '_pauldron_L', L, sh_p, reach=0.48, ease=0.038, flare_end=1.15))
    parts_t.append(pauldron(gid_t + '_pauldron_R', R, sh_p, reach=0.48, ease=0.038, flare_end=1.15))
    parts_t.extend(sleeves(gid_t, 'wrist', 0.018, P('osaffron', 0.04, [B('bottom', 0.0, 0.03, 'solid', 'omaroon')], fabric=COTTON),
                           ease_end=0.028, rows=9))
    for s in (L, R):
        e_j, h_j = J(s + 'ForeArm'), J(s + 'Hand')
        vb = limb_tube(f'{gid_t}_vambrace_{s[0]}', e_j + (h_j - e_j) * 0.14, e_j + (h_j - e_j) * 0.86,
                       0.020, sh_p, n=16, rows=6, bvh=core.BVH_A, rmax=0.10)
        vb.rigid_joint = s + 'ForeArm'
        parts_t.append(vb)

    # Proud 52-col studded leather & brass war-belt sealing the cuirass-to-skirt waist seam (`0 px` bleed!)
    belt_p = P('leather', 0.04, [B('top', 0.0, 0.012, 'solid', 'brass'), B('bottom', 0.0, 0.012, 'solid', 'brass')],
               [PN(0.46, 0.54, 'solid', 'brass', 'leather', 1.0)])
    parts_t.append(_proud_belt(gid_t + '_war_belt', core.WAIST - 0.048, core.WAIST + 0.026, belt_p,
                               [skirt_pt, cuirass_pt], clearance=0.0088, n=52, rows=7, role='belt'))

    entries.append(assemble_garment(gid_t, 'Citadel Warden Lamellar Brigandine & Melong Mirror-Gorget', 'torso', 'historians', parts_t))

    # --- LEGS: Heavy Wool Citadel Guard Trousers ---
    gid_l = f'order_{sex}_warden_trousers'
    trou_p = P('yakbrown', 0.05, [B('bottom', 0.0, 0.03, 'solid', 'omaroon')], fabric=WOOL)
    parts_l = trousers(gid_l, trou_p, ease=0.014, ease_end=0.020, cuff=core.ANKLE + 0.06)
    entries.append(assemble_garment(gid_l, 'Citadel Warden Heavy Wool Trousers', 'legs', 'historians', parts_l, legged=True))

    # --- FEET: Tall Tibetan Felt-and-Leather Guard Boots ---
    gid_f = f'order_{sex}_warden_boots'
    boot_p = P('omaroon', 0.04, [
        B('top', 0.0, 0.04, 'solid', 'brass'),
        B('top', 0.04, 0.08, 'stripes', 'osaffron', 'orderblue', 0.018),
    ], fabric='leather.polished')
    parts_f = boots(gid_f, P('soot', 0.08), boot_p, top=0.56, ease_top=0.034)
    entries.append(assemble_garment(gid_f, 'Citadel Warden Felt-and-Leather Guard Boots', 'feet', 'historians', parts_f))
    return entries


# ===========================================================================================================
# 6. FESTIVAL OF THE REGISTER CHAM DANCER (`order_m/f_cham_*`)
# ===========================================================================================================
def _build_order_cham(sex, body_id):
    """Festival of the Register Cham Dancer — Shanag Black-Hat & Bone Apron (`order_m/f_cham_*`)."""
    set_body(body_id)
    entries = []

    gid_h = f'order_{sex}_cham_hat'
    a, b, up, bk, left = head_frame()
    parts_h = []

    mask_p = P('omaroon', 0.03, [
        B('top', 0.0, 0.02, 'solid', 'gold'),
        B('bottom', 0.0, 0.02, 'solid', 'gold'),
    ], [
        PN(0.0, 1.0, 'cham_mask', 'gold', 'holyred', 1.0),
    ], fabric='leather.polished')
    parts_h.append(sculpted_faceplate(gid_h + '_mask', mask_p, f_top=0.76, f_bot=-0.05, ease=0.016, span=0.47, rows=16, cols=25))
    parts_h.append(sculpted_cranium(gid_h + '_cranium', P('soot', 0.04, [B('bottom', 0.0, 0.04, 'solid', 'gold')], fabric='cloth.silk'),
                                    f_top=0.98, f_bot=0.05, ease=0.016, rows=10, n=32))

    brim_p = P('soot', 0.03, [
        B('bottom', 0.0, 0.02, 'solid', 'gold'),
        B('bottom', 0.02, 0.05, 'diamonds', 'osaffron', 'omaroon', 0.045),
        B('top', 0.0, 0.03, 'solid', 'orderblue'),
    ], fabric='cloth.silk')
    parts_h.append(brim(gid_h + '_shanag_brim', 0.66, 0.195, brim_p, ease=0.020, rows=7, n=44, lift=0.028, scallop=0.03))

    spire_p = P('soot', 0.03, [
        B('bottom', 0.0, 0.04, 'solid', 'gold'),
        B('top', 0.0, 0.05, 'rays', 'gold', 'orderblue', 0.03),
    ], [
        PN(0.0, 1.0, 'baroque_scroll', 'gold', 'soot', 0.10),
    ], fabric='cloth.silk')
    parts_h.append(tower_hat(gid_h + '_spire', 0.24, lambda s: 0.88 * ((1.0 - 0.65 * s) ** 1.15), spire_p,
                             f=0.66, ease=0.018, rows=12, n=36))

    c_skull = a + (b - a) * 0.66 + up * 0.15 - bk * 0.045
    parts_h.append(blob(gid_h + '_skull_ornament', c_skull, (0.028, 0.022, 0.034),
                        P('bone', 0.02, [B('bottom', 0.0, 0.25, 'solid', 'soot')]), n=10, rows=5, out=-bk, rigid_joint='Head'))
    c_vajra = a + (b - a) * 0.66 + up * 0.24
    parts_h.append(horn(gid_h + '_vajra_finial', [c_vajra, c_vajra + up * 0.095], 0.022, 0.004,
                        P('gold', 0.02, [B('top', 0.0, 0.3, 'solid', 'godteal')], fabric='metal.gold'),
                        n=10, rows=6, rigid_joint='Head'))

    for idx_s, col_s in enumerate(('osaffron', 'orderblue', 'omaroon', 'peacock')):
        ang_s = (-0.24 + 0.16 * idx_s) * math.pi
        s_top = a + (b - a) * 0.62 + bk * 0.115 + left * (0.09 * math.sin(ang_s))
        s_mid = s_top + bk * 0.04 - up * 0.14 + left * (0.03 * math.sin(ang_s))
        s_bot = s_mid + bk * 0.02 - up * 0.16
        parts_h.append(horn(f'{gid_h}_streamer_{idx_s}', [s_top, s_mid, s_bot], 0.020, 0.010,
                            P(col_s, 0.03, [B('bottom', 0.0, 0.15, 'solid', 'gold')], fabric='cloth.silk'),
                            n=8, rows=6, rigid_joint='Head'))

    entries.append(assemble_garment(gid_h, 'Festival of the Register Shanag Black-Hat & Cham Mask', 'head', 'historians', parts_h,
                                    covers_hair=True, covers_face=True))

    # --- TORSO: Brocade Cham Dance Vestment, Cloud-Poncho Yoke, Melong Mirror & Carved Bone Apron ---
    gid_t = f'order_{sex}_cham_robe'
    parts_t = []
    robe_p = P('omaroon', 0.03, [
        B('bottom', 0.0, 0.03, 'solid', 'gold'),
        B('bottom', 0.03, 0.14, 'baroque_scroll', 'gold', 'orderblue', 0.10),
        B('bottom', 0.14, 0.17, 'solid', 'osaffron'),
        B('top', 0.0, 0.025, 'solid', 'gold'),
    ], [
        PN(0.36, 0.64, 'bone_apron', 'bone', 'orderblue', 0.18),
        PN(0.33, 0.36, 'solid', 'gold', 'osaffron', 1.0),
        PN(0.64, 0.67, 'solid', 'gold', 'osaffron', 1.0),
    ], fabric='cloth.silk')
    yoke_p = P('orderblue', 0.03, [
        B('bottom', 0.0, 0.03, 'solid', 'gold'),
        B('bottom', 0.03, 0.10, 'diamonds', 'osaffron', 'omaroon', 0.05),
        B('top', 0.0, 0.025, 'solid', 'gold'),
    ], fabric='cloth.silk')
    sl_p = P('osaffron', 0.03, [
        B('bottom', 0.0, 0.04, 'solid', 'gold'),
        B('bottom', 0.04, 0.16, 'baroque_scroll', 'gold', 'orderblue', 0.09),
        B('top', 0.0, 0.06, 'solid', 'omaroon'),
    ], fabric='cloth.silk')

    robe_body = torso_tube(gid_t, core.TOP, core.ANKLE + 0.04, 0.016, robe_p, n=48,
                           hang_from=core.WAIST - 0.03, flare=0.22, group_below=core.CROTCH + 0.02, hull_from=core.CHEST + 0.02)
    parts_t.append(robe_body)
    parts_t.append(collar_disc(gid_t + '_cloud_yoke', 0.115, yoke_p, drop=0.088, rows=7, n=44, scallop=0.08, ease=0.022))
    parts_t.extend(sleeves(gid_t, 'wrist', 0.020, sl_p, ease_end=0.065, rows=10, wide=True))

    belt_p = P('bone', 0.02, [
        B('top', 0.0, 0.015, 'solid', 'gold'),
        B('bottom', 0.0, 0.015, 'solid', 'gold'),
    ], [PN(0.0, 1.0, 'beads', 'bone', 'omaroon', 0.04)])
    parts_t.append(_proud_belt(gid_t + '_bone_belt', core.WAIST - 0.040, core.WAIST + 0.040, belt_p,
                               [robe_body], clearance=0.0088, n=54, rows=7, role='band'))

    melong_c = chest_front(core.CHEST - 0.01, 0.025)
    parts_t.append(rosette(gid_t + '_melong', melong_c, FRONT, np.array([1.0, 0, 0]), 0.056,
                           P('gold', 0.02, [B('top', 0.0, 0.45, 'procrastinator_wheel', 'godteal', 'gold', 0.045)], fabric='metal.gold'),
                           n=16, thick=0.012, rigid_joint='Spine2'))

    entries.append(assemble_garment(gid_t, 'Festival of the Register Cham Robe & Bone Apron', 'torso', 'historians', parts_t))
    return entries


# ===========================================================================================================
# 7. OIDONG LAY SERVANT, ARTISAN & LAY SCHOLAR OF THE LOWER WARD (`order_m/f_servant_*`)
# ===========================================================================================================
def _build_order_servant(sex, body_id):
    """Oidong Lay Servant, Artisan & Lay Scholar of the Lower Ward (`order_m/f_servant_*`)."""
    set_body(body_id)
    entries = []

    # --- HEADPIECE: Oidong Four-Ear Felt-and-Fleece Cap (Tsering Koko) with Full Occipital Coverage ---
    gid_h = f'order_{sex}_servant_cap'
    parts_h = []

    cap_p = P('orderblue', 0.04, [
        B('top', 0.0, 0.02, 'solid', 'osaffron'),
        B('bottom', 0.0, 0.03, 'diamonds', 'gold', 'omaroon', 0.04),
    ], fabric=WOOL)
    fleece_p = P('yakbrown', 0.07, [
        B('top', 0.0, 0.02, 'solid', 'cream'),
    ], fabric='fur.yak')
    parts_h.append(_order_skullcap(gid_h + '_crown', cap_p, f_brow=0.60, f_low=0.14, high=1.11, ease=0.018, rows=13, n=38))
    # Upturned 4-lobed fleece brim band around the temples and brow
    parts_h.append(brim(gid_h + '_fleece_cuff', 0.60, 0.036, fleece_p, ease=0.019, rows=4, n=38, lift=0.032, scallop=0.14))

    entries.append(assemble_garment(gid_h, 'Oidong Lower-Ward Felt & Fleece Cap', 'head', 'historians', parts_h,
                                    covers_hair=True, covers_face=False))

    # --- TORSO: Belted Oidong Wool Chuba & Striped Pangden Apron ---
    gid_t = f'order_{sex}_servant_chuba'
    parts_t = []
    chuba_p = P('yakbrown', 0.05, [
        B('bottom', 0.0, 0.03, 'solid', 'orderblue'),
        B('bottom', 0.03, 0.06, 'solid', 'osaffron'),
        B('top', 0.0, 0.02, 'solid', 'cream'),
    ], [
        PN(0.38, 0.62, 'stripes', 'osaffron', 'orderblue', 0.045),
        PN(0.36, 0.38, 'solid', 'omaroon', 'yakbrown', 1.0),
        PN(0.62, 0.64, 'solid', 'omaroon', 'yakbrown', 1.0),
    ], fabric=WOOL)
    sl_p = P('cream', 0.04, [
        B('bottom', 0.0, 0.04, 'solid', 'orderblue'),
        B('bottom', 0.04, 0.06, 'solid', 'osaffron'),
    ], fabric=COTTON)

    hem = core.KNEE - 0.14 if sex == 'm' else core.ANKLE + 0.05
    chuba_body = torso_tube(gid_t, core.TOP, hem, 0.015, chuba_p, n=48,
                            hang_from=core.WAIST - 0.03, flare=0.16, group_below=core.CROTCH + 0.02, hull_from=core.CHEST + 0.02)
    parts_t.append(chuba_body)
    parts_t.append(stand_collar(gid_t, P('orderblue', 0.04, [B('top', 0.0, 0.01, 'solid', 'osaffron')]), high=0.042))
    parts_t.extend(sleeves(gid_t, 'wrist', 0.016, sl_p, ease_end=0.034, rows=9))

    # Proud belted sash with brass scholar's ink-case & wooden tea-bowl pouch
    sash_p = P('omaroon', 0.04, [B('top', 0.0, 0.012, 'solid', 'osaffron'), B('bottom', 0.0, 0.012, 'solid', 'osaffron')], fabric=WOOL)
    pouch_p = P('saddle', 0.05, [B('top', 0.0, 0.025, 'solid', 'brass')])
    parts_t.extend(_proud_pouch_belt(gid_t, sash_p, pouch_p, [chuba_body], clearance=0.0088))

    entries.append(assemble_garment(gid_t, 'Oidong Lower-Ward Chuba & Striped Pangden Apron', 'torso', 'historians', parts_t))
    return entries


# ===========================================================================================================
# ENTRY POINT & MANIFEST-ONLY COMPILER
# ===========================================================================================================
def build_historians_kit():
    """Build all Order of Historians (Longsong) cultural wardrobe pieces across male and female bodies."""
    if __package__:
        from .historians_core_high import build_historians_core_high_kit
        from .historians_outer_nodes import build_historians_outer_nodes_kit
    else:
        if str(CULTURES_DIR) not in sys.path:
            sys.path.insert(0, str(CULTURES_DIR))
        from historians_core_high import build_historians_core_high_kit
        from historians_outer_nodes import build_historians_outer_nodes_kit

    entries = []
    for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
        b_ents = []
        b_ents.extend(_build_order_cartographer(sex, body_id))
        b_ents.extend(_build_order_listener(sex, body_id))
        b_ents.extend(_build_order_keeper(sex, body_id))
        b_ents.extend(_build_order_chronomonk(sex, body_id))
        b_ents.extend(_build_order_warden(sex, body_id))
        b_ents.extend(_build_order_cham(sex, body_id))
        b_ents.extend(_build_order_servant(sex, body_id))
        for e in b_ents:
            e['_body'] = body_id
        entries.extend(b_ents)
    entries.extend(build_historians_core_high_kit())
    entries.extend(build_historians_outer_nodes_kit())
    return entries


def main():
    t0 = time.perf_counter()
    kit_entries = build_historians_kit()
    manifest_path = CULTURES_DIR / 'historians_manifest.json'
    manifest_path.write_text(json.dumps({
        'culture': 'historians',
        'kit_entries': kit_entries,
    }, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = sum(1 for e in kit_entries if e.get('_body') == 'mpfb_male')
    n_f = sum(1 for e in kit_entries if e.get('_body') == 'mpfb_female')
    print(f'Successfully built {len(kit_entries)} Order of Historians pieces ({n_m} male, {n_f} female) in {dt:.2f}s -> {manifest_path.name}')


if __name__ == '__main__':
    main()
