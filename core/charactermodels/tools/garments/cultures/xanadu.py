"""The Sultanate of Xanadu Wardrobe Kit (`xanadu`).

Implements the complete cultural wardrobe of the Sultanate of Xanadu (Erewhon, Pearl of Xanadu)
across male (`mpfb_male`) and female (`mpfb_female`) bodies:
1. `town` (`xan_m/f_town_tunic`, `xan_f_town_cap`): High-resolution contoured Townsman's embroidered
   *kurta* with `cholet_pangden` placket, Mandarin collar, and 3D sash with tail; Townswoman's
   Tibetan *chuba* over a silk blouse collar with a 3D contoured `cholet_pangden` striped *pangden*
   apron and sash; plus the embroidered Tibetan/Palopó felt pillbox cap (`xan_f_town_cap`).
2. `rich` (`xan_m/f_rich_jama`): High-waisted pleated Persian-Mughal silk *jama* coat in royal violet
   and spun gold woven with `xanadu_sun_wheel` (`khalat-wheel-brocade`), crossover *angarkha* lapel
   with 3D gold buttons, shoulder-draped jewelled collar, and 3D `kesar`-and-gold sash with hanging tail.
3. `guild` (Goldsmith, Spicer & Alchemist Guildmaster / Palopó Bazaar Factor): Lapis-and-turquoise
   Persian/Turkish *qaba* coat with `xanadu_mosaic` star-tile front panels, Andean *cholet* stepped
   trim, maroon *penbey* sash with flush Gold Sun-and-Moon seal, and brass Assay & Spice-Scale bandolier;
   dorsal Gilded Assay Strongbox, Copper Alchemical Retort & Spice-Ledger pack (`back` slot);
   Palopó-cuffed *shalwar* trousers; upturned bazaar boots; and Astrakhan *kulah* hat.
4. `magnate` (Grand Karavan-Bashi & Master of Mines — Sable Pelisse Magnate): Floor-length plush
   sable-fur pelisse coat over a deep-green silk tunic and crimson-gold brocade skirt, shoulder-draped
   sable fur mantle, dual continuous interlocking 3D gold chains suspending a scalloped solid-gold
   pectoral medallion flush on the chest; gilded crimson Morocco-leather riding boots; and
   gold-embroidered crimson silk *kufi* skullcap with flush finial pom-pom.
5. `priest` (Temple Grammarian & Kora Wheel-Priest — Ortaköy & Grand Temple Clergy): Layered
   Tibetan-Persian sanctum vestment in maroon (`omaroon`/`holyred`) and saffron (`saffron`/`kesar`)
   with a maroon *penbey* chest band studded with 3 flush 3D Gold Dharma Wheels, a central apron printed
   with the **Prismarchy Eight-Spoke Wheel & Tocharian Sound-Grid Syllabary** (`tocharian_wheel`),
   contoured gilded shoulder mantles, and a belt-mounted **3D Gilded Prayer Wheel (*Mani Khorlo*)** at
   the right hip; sanctum felt boots; and a **Gilded Five-Leaf Kora Crown & Turquoise Dome Mitre**.
6. `pleasure` (Pleasure-Dome Courtesan, Musician & Valide's Courtier — Topkapı Harem & Hall of
   Feasts): Opulent Ottoman-Persian *entari* / feast caftan in iridescent peacock-turquoise,
   royal violet, and spun gold with a Persian mosaic center panel (`xanadu_mosaic`), jewelled
   harem-lattice girdle with hanging gold coins, shoulder-draped collar disc, and draped silk sleeves;
   voluminous silk harem *şalvar* trousers; and a **Pleasure-Dome Gilded Hotoz / Feasting Taj**.
7. `vizier` (Grand Vizier, Divan Chancellor & Sultan's Court Sovereign): Monumental floor-length
   Safavid/Ottoman imperial *khalat* state caftan in spun gold, royal lapis, and maroon woven with
   the **Sun-and-Moon Roundel & Eight-Spoked Wheel** (`xanadu_sun_wheel`), contoured gilt shoulder
   epaulettes, a continuous double-strand 3D Chancellor's Gold Chain of State Seals, and a belt-mounted
   Jade-and-Gold Divan Ledger case; curled lapis-and-gold court shoes; and the towering **Imperial
   *Kallavi* / *Taj-i-Xanadu* Turban-Crown**.
8. `askari` (Dzong Citadel Guard & Askari Mirror-Infantry): Crimson-and-lapis diamond-quilted
   *alkhalig* gambeson overlaid with 3D steel-and-gold **Four-Mirror (*Chahar-Aina*)** armor plates
   (`chahar_aina`), flush gold wheel boss, gilded laminar *bazuband* bracers, and contoured dzong
   pauldrons; lapis military breeches; gilded steel & crimson felt greaves; and a **Gold-Damascened
   *Kulah-Khud* Spired Helm**.
9. `icewarden` (Warden of the Caves of Ice & High-Pass Stalker-Hunter): High-altitude Himalayan
   yak-fur and frost-turquoise coat armored with gold-laced Tibetan lamellar (*byang bu*), shoulder-draped
   yak-fur mantle, and a flush **3D Blue Ice-Crystal / Salvaged Stalker-Core Talisman**; dorsal
   **Gilded *Dhal* Buckler, Quiver & Ice-Axe Pack** (`back` slot); quilted mountain trousers;
   cramponed yak-fur boots; and a **Himalayan Fur-Eared Helm with Glacier-Gem Brow**.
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

CULTURES_DIR = Path(__file__).resolve().parent
ROOT = CULTURES_DIR.parents[2]
if str(ROOT / 'tools') not in sys.path:
    sys.path.insert(0, str(ROOT / 'tools'))

from garments import core
from garments.core import (
    Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame,
    surface_out, chest_front, ring_points, smooth_push, assemble_garment
)
from garments.paint import P, B, PN, C, COTTON, WOOL
from garments.types.torso import (
    torso_tube, collar, stand_collar, collar_disc, cape, tabard, band, crossed_sash, pauldron
)
from garments.types.limbs import limb_tube, sleeve, sleeves, trousers
from garments.types.footwear import boots, sandal
from garments.types.headgear import (
    head_rings, sculpted_faceplate, sculpted_cranium, hood, brim,
    tower_hat, crown_band, crest, horn
)
from garments.types.accoutrements import (
    flap, blob, pouch_belt, sash_with_tail, button_row, pendants, strap, tube, tassel, rosette
)
from scipy.spatial import cKDTree


def _sample_part_surface(parts):
    """Densify Part grids (vertices + quad centers + edge midpoints) for accurate clearance queries."""
    pts_list = []
    for pt in parts:
        Q = pt.P
        pts_list.append(Q.reshape(-1, 3))
        if Q.shape[0] >= 2 and Q.shape[1] >= 2:
            mid_r = 0.5 * (Q[:-1, :, :] + Q[1:, :, :])
            pts_list.append(mid_r.reshape(-1, 3))
            if pt.closed:
                Q_next = np.roll(Q, -1, axis=1)
                mid_c = 0.5 * (Q + Q_next)
                mid_q = 0.25 * (Q[:-1] + Q[1:] + Q_next[:-1] + Q_next[1:])
            else:
                mid_c = 0.5 * (Q[:, :-1, :] + Q[:, 1:, :])
                mid_q = 0.25 * (Q[:-1, :-1] + Q[1:, :-1] + Q[:-1, 1:] + Q[1:, 1:])
            pts_list.append(mid_c.reshape(-1, 3))
            pts_list.append(mid_q.reshape(-1, 3))
    return np.concatenate(pts_list, axis=0)


def _push_outside_parts(outer_part, inner_parts, margin=0.007, z_lift=0.007, smooth_iters=2,
                        axis_mode='spine', arm_side=None):
    """Push outer_part vertices cleanly outside inner_parts with guaranteed radial and shoulder-top clearance."""
    inner_pts = _sample_part_surface(inner_parts)
    tree = cKDTree(inner_pts)
    Q = outer_part.P.copy()
    rows, cols = Q.shape[:2]

    if axis_mode == 'arm' and arm_side is not None:
        a_j = J(arm_side + 'Arm')
        e_j = J(arm_side + 'ForeArm')
        arm_vec = e_j - a_j
        arm_len2 = max(float(np.dot(arm_vec, arm_vec)), 1e-8)

    def _push_once(G):
        for r in range(rows):
            for c_i in range(cols):
                p = G[r, c_i]
                idxs = tree.query_ball_point(p, 0.036)
                if not idxs:
                    continue
                near = inner_pts[idxs]
                if axis_mode == 'arm' and arm_side is not None:
                    t_a = float(np.clip(np.dot(p - a_j, arm_vec) / arm_len2, -0.35, 1.0))
                    ctr = a_j + arm_vec * t_a
                    v_cur = p - ctr
                    r_cur = float(np.linalg.norm(v_cur))
                    if r_cur < 1e-5:
                        continue
                    u_out = v_cur / r_cur
                    v_near = near - ctr
                    r_near = np.linalg.norm(v_near, axis=1)
                    dots = (v_near @ u_out) / np.maximum(r_near, 1e-6)
                    sec = dots >= 0.88
                    if sec.any():
                        r_req = float(r_near[sec].max()) + margin
                        if r_cur < r_req:
                            G[r, c_i] = ctr + u_out * r_req
                else:
                    ctr = spine_at(min(float(p[2]), core.TOP))
                    d_xy = p[:2] - ctr[:2]
                    r_cur = float(np.linalg.norm(d_xy))
                    if r_cur > 1e-5:
                        u_xy = d_xy / r_cur
                        near_z = near[np.abs(near[:, 2] - p[2]) <= 0.024]
                        if len(near_z):
                            v_xy = near_z[:, :2] - ctr[:2]
                            r_near = np.linalg.norm(v_xy, axis=1)
                            dots = (v_xy @ u_xy) / np.maximum(r_near, 1e-6)
                            sec = dots >= 0.975
                            if sec.any():
                                r_req = float(r_near[sec].max()) + margin
                                if r_cur < r_req:
                                    G[r, c_i, 0] = ctr[0] + u_xy[0] * r_req
                                    G[r, c_i, 1] = ctr[1] + u_xy[1] * r_req
                    # Shoulder-top vertical clearance (clavicle/trapezius roof)
                    if z_lift > 0.0 and p[2] >= core.SHOULDER - 0.040 and abs(p[0]) >= 0.055:
                        d_horiz = np.hypot(near[:, 0] - G[r, c_i, 0], near[:, 1] - G[r, c_i, 1])
                        above_ok = d_horiz <= 0.022
                        if above_ok.any():
                            z_req = float(near[above_ok, 2].max()) + z_lift
                            if G[r, c_i, 2] < z_req:
                                G[r, c_i, 2] = z_req

    _push_once(Q)
    for _ in range(smooth_iters):
        Q_s = Q.copy()
        if outer_part.closed:
            Q_c = 0.50 * Q + 0.25 * np.roll(Q, 1, axis=1) + 0.25 * np.roll(Q, -1, axis=1)
        else:
            Q_c = Q.copy()
            if cols >= 3:
                Q_c[:, 1:-1] = 0.50 * Q[:, 1:-1] + 0.25 * (Q[:, :-2] + Q[:, 2:])
        if rows >= 3:
            Q_s[1:-1] = 0.65 * Q_c[1:-1] + 0.175 * (Q_c[:-2] + Q_c[2:])
            Q_s[0] = Q_c[0]
            Q_s[-1] = Q_c[-1]
        else:
            Q_s = Q_c
        Q = Q_s
        _push_once(Q)
    outer_part.P = Q
    return outer_part


def _conform_to_surface(outer_part, inner_parts, target_gap=0.006, max_gap=0.011,
                        z_min=None, z_max=None, front_only=False, smooth_iters=2):
    """Pull floating front straps/tabards flush onto inner_parts within [target_gap, max_gap]."""
    inner_pts = _sample_part_surface(inner_parts)
    tree = cKDTree(inner_pts)
    Q = outer_part.P.copy()
    rows, cols = Q.shape[:2]

    def _clamp_once(G):
        for r in range(rows):
            for c_i in range(cols):
                p = G[r, c_i]
                if z_min is not None and p[2] < z_min:
                    continue
                if z_max is not None and p[2] > z_max:
                    continue
                if front_only and p[1] > -0.02:
                    continue
                ctr = spine_at(min(float(p[2]), core.TOP))
                d_xy = p[:2] - ctr[:2]
                r_cur = float(np.linalg.norm(d_xy))
                if r_cur < 1e-5:
                    continue
                u_xy = d_xy / r_cur
                # Find inner points in matching Z slice and angular sector
                idxs = tree.query_ball_point(p, 0.095)
                if not idxs:
                    continue
                near = inner_pts[idxs]
                near_z = near[np.abs(near[:, 2] - p[2]) <= 0.024]
                if not len(near_z):
                    continue
                v_xy = near_z[:, :2] - ctr[:2]
                r_near = np.linalg.norm(v_xy, axis=1)
                dots = (v_xy @ u_xy) / np.maximum(r_near, 1e-6)
                sec = dots >= 0.985
                if not sec.any():
                    continue
                r_in = float(r_near[sec].max())
                r_new = min(max(r_cur, r_in + target_gap), r_in + max_gap)
                G[r, c_i, 0] = ctr[0] + u_xy[0] * r_new
                G[r, c_i, 1] = ctr[1] + u_xy[1] * r_new

    _clamp_once(Q)
    for _ in range(smooth_iters):
        Q_s = Q.copy()
        if outer_part.closed:
            Q_c = 0.50 * Q + 0.25 * np.roll(Q, 1, axis=1) + 0.25 * np.roll(Q, -1, axis=1)
        else:
            Q_c = Q.copy()
            if cols >= 3:
                Q_c[:, 1:-1] = 0.50 * Q[:, 1:-1] + 0.25 * (Q[:, :-2] + Q[:, 2:])
        if rows >= 3:
            Q_s[1:-1] = 0.65 * Q_c[1:-1] + 0.175 * (Q_c[:-2] + Q_c[2:])
            Q_s[0] = Q_c[0]
            Q_s[-1] = Q_c[-1]
        else:
            Q_s = Q_c
        Q = Q_s
        _clamp_once(Q)
    outer_part.P = Q
    return outer_part


def _fix_town_boot_heel(boot_parts):
    """Close and round the rear heel cup of town boots so shaft, vamp, and sole seal solidly with zero empty gap."""
    for s_tag, s_name in (('L', L), ('R', R)):
        sole = next((pt for pt in boot_parts if pt.name.endswith(f'_sole_{s_tag}')), None)
        shaft = next((pt for pt in boot_parts if pt.name.endswith(f'_shaft_{s_tag}')), None)
        foot_p = next((pt for pt in boot_parts if pt.name.endswith(f'_foot_{s_tag}')), None)
        if sole is None or shaft is None or foot_p is None:
            continue
        sgn = 1.0 if s_name == L else -1.0
        foot_j = J(s_name + 'Foot')
        fv = core.CO[(core.CO[:, 0] * sgn > 0.01) & (core.CO[:, 2] < foot_j[2] + 0.03)]
        y_heel_skin = float(fv[:, 1].max())
        ease_foot = 0.013
        y_heel = y_heel_skin + ease_foot
        y_ank_front = float(foot_j[1]) - 0.046
        y_mid = 0.5 * (y_heel + y_ank_front)

        # 1. Widen rear heel rows of the sole so it provides a solid rounded heel bed with full welt support
        Q_s = sole.P.copy()
        n_s = Q_s.shape[1]
        angles_s = np.linspace(0.0, 2.0 * math.pi, n_s, endpoint=False)
        for k, new_taper in ((0, 0.78), (1, 0.96)):
            ys = float(Q_s[k, :, 1].mean())
            sub = fv[np.abs(fv[:, 1] - ys) < 0.028]
            if len(sub) < 4:
                sub = fv[np.argsort(np.abs(fv[:, 1] - ys))[:16]]
            xc_s = 0.5 * (float(sub[:, 0].min()) + float(sub[:, 0].max()))
            hw_s = 0.5 * (float(sub[:, 0].max()) - float(sub[:, 0].min())) + ease_foot
            w_s = (hw_s + 0.003) * new_taper
            for j, a_s in enumerate(angles_s):
                dy_cap = (0.003 * abs(math.cos(a_s))) if k == 0 else 0.0
                Q_s[k, j] = [xc_s + math.cos(a_s) * w_s, ys + dy_cap, 0.008 + 0.008 * math.sin(a_s)]
        sole.P = Q_s

        # 2. Curve shaft rear-heel transition (rows 6..8) and welded vamp row[0] along a true rounded heel arc
        Q_sh = shaft.P.copy()
        Q_u = foot_p.P.copy()
        n = Q_sh.shape[1]
        thetas = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
        cos_t = np.cos(thetas)
        sin_t = np.sin(thetas)

        # Compute rounded heel contour at bottom ankle ring (row -1 of shaft == row 0 of vamp)
        R_new = Q_sh[-1].copy()
        for j in range(n):
            if cos_t[j] < 0.0:
                u_back = (-cos_t[j]) ** 0.82
                yj = y_mid + (y_heel - y_mid) * u_back
                sub = fv[np.abs(fv[:, 1] - yj) < 0.028]
                if len(sub) < 4:
                    sub = fv[np.argsort(np.abs(fv[:, 1] - yj))[:16]]
                xc_j = 0.5 * (float(sub[:, 0].min()) + float(sub[:, 0].max()))
                hw_j = 0.5 * (float(sub[:, 0].max()) - float(sub[:, 0].min())) + ease_foot
                # Elliptical heel taper so back of heel sits strictly INSIDE the sole welt (zero overhang!)
                heel_taper = 1.0 - 0.14 * (u_back ** 1.5)
                R_new[j] = [xc_j + sin_t[j] * hw_j * heel_taper, yj, 0.0075]
            else:
                R_new[j, 2] = max(0.0075, R_new[j, 2])
        Q_sh[-1] = R_new
        # Re-interpolate shaft rows 6..7 smoothly between row 5 (above ankle) and rounded R_new
        rows_sh = Q_sh.shape[0]
        for r in range(6, rows_sh - 1):
            w = (r - 5) / float(rows_sh - 1 - 5)
            for j in range(n):
                if cos_t[j] < 0.0:
                    Q_sh[r, j] = Q_sh[5, j] * (1.0 - w) + R_new[j] * w
                    Q_sh[r, j, 2] = max(0.0075, Q_sh[r, j, 2])
        shaft.P = Q_sh

        # Weld vamp row[0] identically to shaft[-1] and smoothly re-blend rows 1..2
        Q_u[0] = Q_sh[-1].copy()
        y_toe = float(Q_u[-1, :, 1].mean())
        rows_u = Q_u.shape[0]
        for k in range(1, min(4, rows_u - 1)):
            v = k / float(rows_u - 1)
            for j in range(n):
                if cos_t[j] < 0.0:
                    yj = Q_u[0, j, 1] * (1.0 - v) + y_toe * v
                    Q_u[k, j, 1] = yj
                    Q_u[k, j, 0] = Q_u[0, j, 0] * (1.0 - 0.35 * v) + Q_u[k, j, 0] * (0.35 * v)
                    Q_u[k, j, 2] = 0.0075
        foot_p.P = Q_u
    return boot_parts


def _smooth_sleeve_shoulders(torso_part, sleeve_parts):
    """Eliminate lumpy shoulder creases by smoothly blending sleeve cap rows 0..3 over the torso armhole."""
    torso_pts = _sample_part_surface([torso_part])
    tree = cKDTree(torso_pts)
    for sl in sleeve_parts:
        Q = sl.P.copy()
        rows, cols = Q.shape[:2]
        # Smooth rows 0..4 tangentially so shoulder cap transitions cleanly without bumps
        for _ in range(3):
            Q_c = 0.50 * Q + 0.25 * np.roll(Q, 1, axis=1) + 0.25 * np.roll(Q, -1, axis=1)
            for r in range(min(5, rows)):
                if 0 < r < rows - 1:
                    Q[r] = 0.55 * Q_c[r] + 0.225 * (Q_c[r - 1] + Q_c[r + 1])
                else:
                    Q[r] = Q_c[r]
        # Tuck row 0 gently inside torso (-3mm) and ensure rows 2..3 sit cleanly outside (+3mm)
        for r, want_dr in ((0, -0.003), (2, 0.003), (3, 0.004)):
            if r >= rows:
                continue
            for c_i in range(cols):
                p = Q[r, c_i]
                ctr = spine_at(min(float(p[2]), core.TOP))
                d_xy = p[:2] - ctr[:2]
                r_cur = float(np.linalg.norm(d_xy))
                if r_cur < 1e-5:
                    continue
                u_xy = d_xy / r_cur
                idxs = tree.query_ball_point(p, 0.032)
                if not idxs:
                    continue
                near = torso_pts[idxs]
                near_z = near[np.abs(near[:, 2] - p[2]) <= 0.022]
                if not len(near_z):
                    continue
                v_xy = near_z[:, :2] - ctr[:2]
                r_near = np.linalg.norm(v_xy, axis=1)
                dots = (v_xy @ u_xy) / np.maximum(r_near, 1e-6)
                sec = dots >= 0.90
                if not sec.any():
                    continue
                r_in = float(r_near[sec].max())
                if want_dr < 0.0 and r_cur > r_in + want_dr:
                    r_new = r_in + want_dr
                    Q[r, c_i, 0] = ctr[0] + u_xy[0] * r_new
                    Q[r, c_i, 1] = ctr[1] + u_xy[1] * r_new
                elif want_dr > 0.0 and r_cur < r_in + want_dr:
                    r_new = r_in + want_dr
                    Q[r, c_i, 0] = ctr[0] + u_xy[0] * r_new
                    Q[r, c_i, 1] = ctr[1] + u_xy[1] * r_new
        # Blend row 1 smoothly between tucked row 0 and emerged row 2
        if rows >= 3:
            Q[1] = 0.50 * Q[0] + 0.50 * Q[2]
        sl.P = Q
    return sleeve_parts


def _open_brow_kulah(name, paint, f_brow=0.60, f_low=0.14, high=1.14, ease=0.018, rows=13, n=38):
    """Single-mesh skullcap/helm wrapping down the occiput/nape (f_low=0.14) while keeping the brow open at f_brow."""
    a, b, up, bk, left = head_frame()
    H = float(np.linalg.norm(b - a))
    high_use = max(float(high), 1.12)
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
    apex = b + up * max(0.028, (high_use - 1.0) * H + ease_use * 0.6)
    Q[-1] = apex + (Q[-1] - apex) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _low_nape_turban(name, paint, bulge=0.038, high=1.14, ease=0.018, f_brow=0.60, f_low=0.14, rows=14, n=38):
    """Single-mesh Xanadui turban wrapping low down the occiput/nape (f_low=0.14) with folded crown bulge."""
    a, b, up, bk, left = head_frame()
    H = float(np.linalg.norm(b - a))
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
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.095) + ease
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u = i / float(max(rows - 1, 1))
        wrap_swell = bulge * (math.sin(math.pi * min(1.0, max(0.0, (u - 0.18) / 0.74))) ** 0.85)
        for j, d in enumerate(ds):
            f_ij = float(f_rim[j]) + (high - float(f_rim[j])) * u
            c_pos = a + (b - a) * f_ij
            if f_ij <= 0.74:
                c_ray = a + (b - a) * max(f_ij, 0.15)
                h_hit = first_hit(c_ray, d)
                base_r = (float(h_hit) if (h_hit is not None and 0.045 < h_hit < 0.145) else (r_eq[j] - ease)) + ease
                sw_w = min(1.0, max(0.0, (f_ij - 0.50) / 0.22))
                r_ij = base_r + wrap_swell * sw_w
            else:
                u_top = min(1.0, (f_ij - 0.74) / max(0.08, high - 0.74))
                r_ij = (r_eq[j] + wrap_swell) * max(0.04, math.sqrt(max(0.0, 1.0 - u_top ** 1.70)))
                if f_ij <= 0.96:
                    h_hit = first_hit(c_pos, d)
                    if h_hit is not None and 0.020 < h_hit < 0.145:
                        r_ij = max(r_ij, float(h_hit) + ease)
            Q[i, j] = c_pos + d * r_ij
    apex = b + up * max(0.030, (high - 1.0) * H + ease * 0.6)
    Q[-1] = apex + (Q[-1] - apex) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _mukut_kulah(name, paint, extra_h=0.16, taper=0.46, ease=0.020, f_brow=0.60, f_low=0.14, rows=15, n=38, profile_fn=None):
    """Single-mesh tall kulah/kavuk/mitre/taj crown with full occipital/nape skullcap (f_low=0.14) so rear cranium is never bald."""
    a, b, up, bk, left = head_frame()
    H = float(np.linalg.norm(b - a))
    high = 1.0 + extra_h / max(H, 0.18)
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
    for i in range(rows):
        u = i / float(max(rows - 1, 1))
        for j, d in enumerate(ds):
            f_ij = float(f_rim[j]) + (high - float(f_rim[j])) * u
            c_pos = a + (b - a) * f_ij
            if f_ij <= 0.66:
                c_ray = a + (b - a) * max(f_ij, 0.15)
                h_hit = first_hit(c_ray, d)
                r_ij = (float(h_hit) if (h_hit is not None and 0.045 < h_hit < 0.145) else (r_eq[j] - ease)) + ease
            else:
                s = min(1.0, (f_ij - 0.66) / max(0.08, high - 0.66))
                if profile_fn is not None:
                    p_val = float(profile_fn(min(s / 0.92, 1.0)))
                    scale = p_val if s < 0.92 else max(0.04, p_val * (1.0 - (s - 0.92) / 0.08))
                    r_ij = r_eq[j] * max(0.04, scale)
                else:
                    tier_step = 0.004 * math.sin(s * 3.0 * math.pi) * (1.0 - s)
                    scale = (1.05 - taper * (s ** 1.15)) if s < 0.92 else max(0.04, (1.05 - taper) * (1.0 - (s - 0.92) / 0.08))
                    r_ij = r_eq[j] * max(0.04, scale) + tier_step
                if f_ij <= 0.96:
                    h_hit = first_hit(c_pos, d)
                    if h_hit is not None and 0.020 < h_hit < 0.145:
                        r_ij = max(r_ij, float(h_hit) + ease)
            Q[i, j] = c_pos + d * r_ij
    apex = b + up * extra_h
    Q[-1] = apex + (Q[-1] - apex) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _host_anchor(host_part, target_pt):
    pts = host_part.P.reshape(-1, 3)
    idx = int(np.argmin(np.linalg.norm(pts - np.asarray(target_pt, dtype=np.float64), axis=1)))
    return pts[idx].copy()


def _dense_surface_pts(host_parts):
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


def _pre_tuck_and_expand_coat(main_pt, slv_parts):
    """Pre-apply sleeve-cap smoothing and core.py's scye expansion so main_pt never expands past proud overlays later."""
    if not slv_parts:
        return main_pt
    _smooth_sleeve_shoulders(main_pt, slv_parts)
    x_sh_piv = abs(float(J('LeftArm')[0]))
    surf_m = _dense_surface_pts([main_pt])
    tree_m = cKDTree(surf_m)
    for sp in slv_parts:
        if sp.P.shape[0] < 1:
            continue
        for c_i in range(sp.P.shape[1]):
            px, py, pz = float(sp.P[0, c_i, 0]), float(sp.P[0, c_i, 1]), float(sp.P[0, c_i, 2])
            if abs(px) < x_sh_piv + 0.008 and pz >= core.SHOULDER - 0.045:
                c2 = spine_at(min(pz, core.TOP))[:2]
                dx, dy = px - c2[0], py - c2[1]
                rc = math.hypot(dx, dy)
                if rc > 1e-6:
                    idxs = tree_m.query_ball_point(sp.P[0, c_i], 0.035)
                    if idxs:
                        nb = surf_m[idxs]
                        nb_z = nb[np.abs(nb[:, 2] - pz) <= 0.020]
                        if len(nb_z):
                            vd = nb_z[:, :2] - c2[None, :]
                            vr = np.hypot(vd[:, 0], vd[:, 1])
                            u_d = np.array([dx / rc, dy / rc])
                            sec = (vd @ u_d) / np.maximum(vr, 1e-6) >= math.cos(0.32)
                            if sec.any():
                                r_lim = float(vr[sec].max()) - 0.006
                                if rc > r_lim > 0.04:
                                    sp.P[0, c_i, 1] = c2[1] + dy * (r_lim / rc)
    slv_caps = []
    for sp in slv_parts:
        if sp.P.shape[0] >= 2:
            P_top = sp.P[:min(5, sp.P.shape[0])]
            Pw = np.concatenate([P_top, P_top[:, :1]], axis=1)
            slv_caps.append(P_top.reshape(-1, 3))
            slv_caps.append((0.5 * (Pw[:, :-1] + Pw[:, 1:])).reshape(-1, 3))
            for ur_s in (0.25, 0.50, 0.75):
                Pr_s = (1.0 - ur_s) * Pw[:-1] + ur_s * Pw[1:]
                slv_caps.append(Pr_s[:, :-1].reshape(-1, 3))
                slv_caps.append((0.5 * (Pr_s[:, :-1] + Pr_s[:, 1:])).reshape(-1, 3))
    if slv_caps:
        slv_pts = np.vstack(slv_caps)
        slv_med = slv_pts[(np.abs(slv_pts[:, 0]) <= 0.295) & (slv_pts[:, 2] >= core.SHOULDER - 0.095)]
        if len(slv_med):
            slv_tree = cKDTree(slv_med)
            for r_i in range(main_pt.P.shape[0]):
                for c_i in range(main_pt.P.shape[1]):
                    mp_pt = main_pt.P[r_i, c_i]
                    if abs(float(mp_pt[0])) >= 0.085 and float(mp_pt[2]) >= core.SHOULDER - 0.090:
                        d_s, idx_s = slv_tree.query(mp_pt)
                        if float(d_s) < 0.042:
                            sp_v = slv_med[int(idx_s)]
                            c2 = spine_at(min(float(mp_pt[2]), core.TOP))[:2]
                            dx_m, dy_m = float(mp_pt[0] - c2[0]), float(mp_pt[1] - c2[1])
                            r_m_cur = math.hypot(dx_m, dy_m)
                            r_s_cur = math.hypot(float(sp_v[0] - c2[0]), float(sp_v[1] - c2[1]))
                            if r_m_cur < r_s_cur + 0.0130 and r_m_cur > 1e-6:
                                sc = (r_s_cur + 0.0130) / r_m_cur
                                main_pt.P[r_i, c_i, 0] = c2[0] + dx_m * sc
                                main_pt.P[r_i, c_i, 1] = c2[1] + dy_m * sc
                            if abs(dy_m) < 0.078 and float(mp_pt[2]) < float(sp_v[2]) + 0.0090:
                                main_pt.P[r_i, c_i, 2] = float(sp_v[2]) + 0.0090
    return main_pt


def _proud_tabard(name, z_bot, z_top, paint, host_parts, width=0.22, clearance=0.0130, front=True, back=False, rows=28, cols=33):
    """High-density 33-col contoured tabard/apron/stole seated cleanly outside dense coat triangles with zero bust/hip chord bleed."""
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
    half_ang = max(0.18, min(0.58, width * 1.42))
    zs = np.linspace(z0, z1, rows)
    z_anchor_min = core.CROTCH + 0.04
    z_hull = min(z0, core.CHEST + 0.02) if (z0 >= core.WAIST + 0.04 and z1 < core.WAIST) else None
    surf = _dense_surface_pts(host_parts)
    tree = cKDTree(surf) if (surf is not None and len(surf) >= 16) else None

    def _make_panel(pname, c_ang):
        angs = np.linspace(c_ang - half_ang, c_ang + half_ang, cols)
        r_hull_ref = None
        if z_hull is not None:
            c_hl = spine_at(max(z_hull, z_anchor_min))
            r_hull_ref = []
            for an in angs:
                d = np.array([math.sin(an), math.cos(an), 0.0])
                hh = first_hit(c_hl, d, bvh=core.BVH_T)
                r_hull_ref.append((hh if (hh is not None and hh > 0.06) else 0.125) + 0.026)
        Q = np.zeros((rows, cols, 3), dtype=np.float64)
        for i, z in enumerate(zs):
            z_ray = max(z, z_anchor_min)
            c = spine_at(z_ray)
            dz = max(0.0, core.WAIST - z)
            for j_a, an in enumerate(angs):
                d = np.array([math.sin(an), math.cos(an), 0.0])
                h = first_hit(c, d, bvh=core.BVH_T)
                if h is None or h <= 0.05:
                    loc_n, _ = core.nearest(c + d * 0.09, bvh=core.BVH_T)
                    h = max(0.055, float(np.hypot(loc_n[0] - c[0], loc_n[1] - c[1])))
                r = h + 0.026 + 0.145 * dz
                if r_hull_ref is not None and z < z_hull:
                    r = max(r, r_hull_ref[j_a] + 0.145 * dz)
                px_r, py_r, pz_r = c[0] + d[0] * r, c[1] + d[1] * r, z
                if z >= core.SHOULDER - 0.030 and abs(px_r) >= 0.055:
                    hd_s = first_hit(np.array([px_r, py_r, core.TOP + 0.12]), np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                    if hd_s is not None:
                        pz_r = min(pz_r, (core.TOP + 0.12 - float(hd_s)) + 0.022)
                Q[i, j_a] = [px_r, py_r, pz_r]

        def _project_proud(G):
            if surf is None:
                return
            for i in range(rows):
                for j_a in range(cols):
                    px, py, pz = float(G[i, j_a, 0]), float(G[i, j_a, 1]), float(G[i, j_a, 2])
                    c2 = spine_at(min(pz, core.TOP))[:2]
                    dx, dy = px - c2[0], py - c2[1]
                    rc = math.hypot(dx, dy)
                    if pz >= core.SHOULDER - 0.025 and tree is not None:
                        c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.024)])
                        v_out = G[i, j_a] - c_ref
                        L_out = float(np.linalg.norm(v_out))
                        if L_out > 1e-6:
                            u_out = v_out / L_out
                            d_nn, i_nn = tree.query(G[i, j_a], k=min(36, len(surf)))
                            nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.14]]
                            if len(nb):
                                nb_v = nb - c_ref[None, :]
                                nb_L = np.linalg.norm(nb_v, axis=1)
                                ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.40)
                                if ok.any():
                                    proj_s = float((nb_v[ok] @ u_out).max())
                                    G[i, j_a] = c_ref + u_out * (proj_s + 0.0092)
                        continue
                    if rc > 1e-6:
                        u_dir = np.array([dx / rc, dy / rc])
                        zm = np.abs(surf[:, 2] - pz) <= 0.020
                        if zm.any():
                            tv = surf[zm]
                            tv_d = tv[:, :2] - c2[None, :]
                            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                            sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.24)
                            if sec.any():
                                r_req = float(tv_r[sec].max()) + clearance
                                if rc < r_req:
                                    G[i, j_a, 0] = c2[0] + u_dir[0] * r_req
                                    G[i, j_a, 1] = c2[1] + u_dir[1] * r_req

        _project_proud(Q)
        for _ in range(2):
            Q_new = Q.copy()
            Q_new[1:-1, 1:-1, :2] = 0.50 * Q[1:-1, 1:-1, :2] + 0.125 * (
                Q[:-2, 1:-1, :2] + Q[2:, 1:-1, :2] + Q[1:-1, :-2, :2] + Q[1:-1, 2:, :2]
            )
            Q = Q_new
            _project_proud(Q)
        grp = ['helper-skirt' if z < core.CROTCH + 0.02 else 'body' for z in zs]
        pt = Part(pname, Q, False, grp, paint, role='drape')
        if z0 - z1 >= 0.16:
            start_r = int(np.argmin(np.abs(zs - min(z0 - 0.02, core.WAIST))))
            pt.cloth = {'start': start_r, 'stiff': 0.12, 'layer': 2}
        return pt

    out = []
    if front:
        out.append(_make_panel(f'{name}_front', math.pi))
    if back:
        out.append(_make_panel(f'{name}_back', 0.0))
    return out


def _proud_crossed_sash(name, paint, host_parts, width=0.052, clearance=0.0095):
    """High-density 64-col diagonal sash/bandolier seated +9.5mm proud (<13mm hover) outside coat, overlays & sleeves."""
    s = band(name, core.WAIST - 0.015, core.SHOULDER + 0.015, width, 0.035, paint, high=math.pi * 0.45, rows=7, n=64)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        for r_i in range(R_s):
            bolster = 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            for c_i in range(C_s):
                px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
                x_lim = (1.0 - u_sh) * 0.144 + u_sh * 0.106
                if abs(px) > x_lim:
                    px = math.copysign(x_lim, px)
                    s.P[r_i, c_i, 0] = px
                c2 = spine_at(min(pz, core.TOP))[:2]
                c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.020)])
                v_out = s.P[r_i, c_i] - c_ref
                L_out = float(np.linalg.norm(v_out))
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = tree.query(s.P[r_i, c_i], k=min(28, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.065]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.38)
                        if ok.any():
                            proj = float((nb_v[ok] @ u_out).max())
                            s.P[r_i, c_i] = c_ref + u_out * (proj + clearance + bolster)
        s.no_conform = True
    return s


def _proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0090):
    """High-density 56-col waist belt/sash (role='band') seated +9.0mm proud outside all trunk, tabard & sash layers."""
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
    b_pt = torso_tube(name, z0, z1, 0.036, paint, n=56, rows=7, hull_from=z0, role='band')
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        R_b, C_b = b_pt.P.shape[:2]
        for r_i in range(R_b):
            pz = float(np.median(b_pt.P[r_i, :, 2]))
            b_pt.P[r_i, :, 2] = pz
            bolster = 0.0022 * math.sin(math.pi * r_i / max(R_b - 1, 1))
            c2 = spine_at(min(pz, core.TOP))[:2]
            z_m = np.abs(surf[:, 2] - pz) <= 0.022
            tv = surf[z_m] if z_m.any() else surf
            tv_d = tv[:, :2] - c2[None, :]
            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
            for c_i in range(C_b):
                dx = float(b_pt.P[r_i, c_i, 0] - c2[0])
                dy = float(b_pt.P[r_i, c_i, 1] - c2[1])
                rc = math.hypot(dx, dy)
                if rc > 1e-6:
                    u_dir = np.array([dx / rc, dy / rc])
                    sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.30)
                    if sec.any():
                        r_req = float(tv_r[sec].max()) + clearance + bolster
                        b_pt.P[r_i, c_i, 0] = c2[0] + u_dir[0] * r_req
                        b_pt.P[r_i, c_i, 1] = c2[1] + u_dir[1] * r_req
        b_pt.no_conform = True
    return b_pt


def _proud_sash_with_tail(gid, paint, tail_paint, host_parts, tail=0.28, clearance=0.0090):
    """56-col proud cummerbund sash with seated hip knot and 3D double-sided hanging tail."""
    _, knot_pt, t_pt = sash_with_tail(gid, paint, tail_paint, ease=0.020, tail=tail)
    sash_band = _proud_belt(gid + '_sash', core.WAIST - 0.044, core.WAIST + 0.034, paint, host_parts, clearance=clearance)
    d_kn = np.array([0.85, -0.50, 0.0])
    d_kn /= np.linalg.norm(d_kn)
    p_anch = _host_anchor(sash_band, knot_pt.P.mean(axis=(0, 1)))
    knot_pt = blob(gid + '_sash_knot', p_anch + d_kn * 0.006, (0.064, 0.032, 0.062), paint, n=12, rows=6, out=d_kn, role='trinket')
    knot_pt.no_conform = True
    return [sash_band, knot_pt, t_pt]


def _court_mantle(name, z_bot, paint, flare=0.18):
    """Dorsal mantle keeping upper-back clasp <24mm off coat while sweeping +78mm clear by lumbar/seat even on ankle-length capes."""
    pt = cape(name, z_bot, paint, ease=0.028, flare=flare, rows=28, n=38, stiff=0.88, back_push=0.0)
    R_p = pt.P.shape[0]
    for k in range(R_p):
        u = k / float(max(R_p - 1, 1))
        seat_u = min(1.0, max(0.0, (u - 0.14) / 0.40))
        extra_low = 0.068 * (seat_u ** 1.12) + 0.022 * max(0.0, u - 0.54)
        pt.P[k, :, 1] += 0.014 + 0.008 * u + extra_low
    return pt


def _expand_cuffs(parts_or_part, extra=0.0065):
    """Expand forearm cuffs/bracers radially outward so coat sleeves never bleed through."""
    plist = parts_or_part if isinstance(parts_or_part, (list, tuple)) else [parts_or_part]
    for pt in plist:
        if pt is None or getattr(pt, 'P', None) is None or pt.P.ndim != 3:
            continue
        nm = getattr(pt, 'name', '')
        if any(tok in nm for tok in ('cuff', 'brc', 'bazuband')):
            for r_i in range(pt.P.shape[0]):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + extra) / np.maximum(nrm, 1e-6))
    return parts_or_part


def _mark_pack_no_conform(parts_b):
    for pt in parts_b:
        if pt is not None and getattr(pt, 'cloth', None) is None:
            pt.no_conform = True
    return parts_b


def _dorsal_pad(gid, pad_paint, z_off=-0.01, pad_size=(0.18, 0.042, 0.22), clearance=0.045):
    """Flush Spine2-weighted dorsal mounting pad seated at 45mm back clearance with no_conform=True."""
    c_sp = spine_at(core.CHEST + z_off)
    anc = surface_out(c_sp, np.array([0.0, 1.0, 0.0]), max(float(clearance), 0.044), bvh=core.BVH_T)
    pad = blob(f'{gid}_dorsal_pad', anc, pad_size, pad_paint, n=14, rows=6,
               out=np.array([0.0, 1.0, 0.0]), rigid_joint='Spine2')
    pad.no_conform = True
    return [pad]


def _build_chest_gold_chain(gid_prefix, z_neck, w_loop, drop_z, coat_ease, paint, n_links=33):
    """Build a continuous 3D gold chain loop with closely interlocking links resting flush on the chest."""
    parts = []
    curve_pts = []
    n_curve = 25
    for k in range(n_curve):
        u = k / float(n_curve - 1)
        ang = (u - 0.5) * 0.94 * math.pi
        bx = math.sin(ang) * w_loop
        bz = z_neck - math.cos(ang) * drop_z
        curve_pts.append(chest_front(bz, coat_ease + 0.0035, x=bx))
    parts.append(horn(f'{gid_prefix}_cord', curve_pts, 0.0065, 0.0065, paint, n=8, rows=n_curve,
                      rigid_joint='Spine2', role='trinket'))
    for k in range(n_links):
        u = k / float(n_links - 1)
        ang = (u - 0.5) * 0.94 * math.pi
        bx = math.sin(ang) * w_loop
        bz = z_neck - math.cos(ang) * drop_z
        b_pos = chest_front(bz, coat_ease + 0.0040, x=bx)
        sx = 0.015 if (k % 2 == 0) else 0.012
        sz = 0.012 if (k % 2 == 0) else 0.015
        parts.append(blob(f'{gid_prefix}_link_{k}', b_pos, (sx, 0.010, sz), paint,
                          n=8, rows=4, out=FRONT, rigid_joint='Spine2', role='trinket'))
    return parts


# ===============================================================================================================
# 1. TOWN & RICH BASE SETS: Upgraded High-Resolution Xanadui Kurta / Chuba & Pangden + Silk Jama & Great Turban
# ===============================================================================================================
def _build_town_caps():
    """Embroidered Xanadui felt pillbox caps for BOTH Male (`xan_m_town_cap`) and Female (`xan_f_town_cap`) with low nape skullcap."""
    entries = []
    for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
        set_body(body_id)
        gid = f'xan_{sex}_town_cap'
        parts = []
        if sex == 'm':
            cap_paint = P('peacock', 0.04, [
                B('bottom', 0.0, 0.016, 'solid', 'gold'),
                B('bottom', 0.016, 0.046, 'diamonds', 'gold', 'peacock', 0.04),
                B('top', 0.0, 0.018, 'stripes', 'gold', 'kesar', 0.02),
            ], fabric=WOOL)
            cuff_paint = P('kesar', 0.04, [
                B('top', 0.0, 0.008, 'solid', 'gold'),
                B('bottom', 0.0, 0.008, 'solid', 'gold'),
            ], [
                PN(0.30, 0.70, 'cholet_pangden', 'peacock', 'kesar', 0.04),
            ], fabric='cloth.silk')
            label = 'Xanadui Embroidered Round Cap'
        else:
            cap_paint = P('lacrose', 0.04, [
                B('bottom', 0.0, 0.015, 'solid', 'gold'),
                B('bottom', 0.015, 0.042, 'cholet_pangden', 'kesar', 'peacock', 0.04),
                B('top', 0.0, 0.015, 'stripes', 'gold', 'peacock', 0.02),
            ], fabric=WOOL)
            cuff_paint = P('peacock', 0.04, [
                B('top', 0.0, 0.008, 'solid', 'gold'),
                B('bottom', 0.0, 0.008, 'solid', 'gold'),
            ], [
                PN(0.35, 0.65, 'diamonds', 'gold', 'kesar', 0.035),
            ], fabric='cloth.silk')
            label = 'Townsfolk Embroidered Pillbox Cap'
        parts.append(_open_brow_kulah(gid + '_crown', cap_paint, f_brow=0.60, f_low=0.14, high=1.12, ease=0.017))
        parts.append(crown_band(gid + '_cuff', cuff_paint, f0=0.58, f1=0.73, ease=0.021, flare=0.006, n=36))
        entries.append(assemble_garment(gid, label, 'head', 'xanadu', parts,
                                        covers_hair=True, covers_face=False))
    return entries


def _build_town_and_rich_for_sex(sex, body_id):
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    KNEE = core.KNEE
    ANKLE = core.ANKLE
    a, b, up, bk, left = head_frame()
    entries = []

    # --- 1. TOWN TORSO (`xan_m/f_town_tunic`): Contoured Kurta (Male) / Tibetan Chuba & 3D Pangden Apron (Female) ---
    gid_tt = f'xan_{sex}_town_tunic'
    parts_tt = []
    if sex == 'm':
        kurta_paint = P('kesar', 0.04, [
            B('top', 0.0, 0.020, 'solid', 'peacock'),
            B('bottom', 0.0, 0.022, 'solid', 'peacock'),
            B('bottom', 0.022, 0.085, 'cholet_pangden', 'peacock', 'kesar', 0.06),
        ], [
            PN(0.45, 0.55, 'cholet_pangden', 'peacock', 'gold', 0.08, down=0.36),
            PN(0.43, 0.45, 'solid', 'gold', 'peacock', 1.0, down=0.36),
            PN(0.55, 0.57, 'solid', 'gold', 'peacock', 1.0, down=0.36),
        ], fabric=COTTON)
        kurta_pt = torso_tube(gid_tt + '_kurta', TOP, KNEE + 0.05, 0.015, kurta_paint,
                              n=48, rows=22, hang_from=WAIST - 0.02, flare=0.12,
                              group_below=CROTCH + 0.02, hull_from=CHEST + 0.02, iters=6)
        sl_p = P('kesar', 0.04, [
            B('bottom', 0.0, 0.020, 'solid', 'gold'),
            B('bottom', 0.020, 0.065, 'cholet_pangden', 'peacock', 'kesar', 0.045),
        ], fabric=COTTON)
        sl_tt = sleeves(gid_tt, 'wrist', 0.017, sl_p, ease_end=0.022, rows=14, n=24, rmax=0.112)
        _pre_tuck_and_expand_coat(kurta_pt, sl_tt)
        parts_tt.append(kurta_pt)
        parts_tt.append(stand_collar(gid_tt,
                                     P('peacock', 0.03, [B('top', 0.0, 0.010, 'solid', 'gold'),
                                                         B('bottom', 0.0, 0.010, 'solid', 'kesar')], fabric='cloth.silk'),
                                     high=0.034))
        parts_tt.extend(button_row(gid_tt, TOP - 0.02, CHEST - 0.04, n_buttons=4,
                                   paint=P('gold', 0.02, fabric='metal.gold'), ease=0.018))
        sash_p = P('peacock', 0.04, [
            B('top', 0.0, 0.010, 'solid', 'gold'),
            B('bottom', 0.0, 0.010, 'solid', 'gold'),
        ], [PN(0.0, 1.0, 'cholet_pangden', 'kesar', 'peacock', 0.05)], fabric=WOOL)
        parts_tt.extend(_proud_sash_with_tail(gid_tt, sash_p, sash_p, [kurta_pt], tail=0.26))
        parts_tt.extend(sl_tt)
        entries.append(assemble_garment(gid_tt, 'Xanadui kurta', 'torso', 'xanadu', parts_tt))
    else:
        chuba_paint = P('yakbrown', 0.05, [
            B('top', 0.0, 0.022, 'solid', 'lacrose'),
            B('bottom', 0.0, 0.028, 'solid', 'lacrose'),
            B('bottom', 0.028, 0.085, 'cholet_pangden', 'lacrose', 'peacock', 0.06),
        ], [
            PN(0.42, 0.58, 'solid', 'cream', 'lacrose', 1.0, down=0.22),
            PN(0.39, 0.42, 'stripes', 'gold', 'lacrose', 0.03, down=0.38),
            PN(0.58, 0.61, 'stripes', 'gold', 'peacock', 0.03, down=0.38),
        ], fabric=WOOL)
        chuba_pt = torso_tube(gid_tt + '_chuba', TOP, ANKLE + 0.05, 0.015, chuba_paint,
                              n=48, rows=24, hang_from=WAIST - 0.02, flare=0.15,
                              group_below=CROTCH + 0.02, hull_from=CHEST + 0.02, iters=6)
        sl_p = P('yakbrown', 0.05, [
            B('bottom', 0.0, 0.022, 'solid', 'gold'),
            B('bottom', 0.022, 0.072, 'cholet_pangden', 'lacrose', 'peacock', 0.045),
            B('bottom', 0.072, 0.145, 'solid', 'cream'),
            B('bottom', 0.145, 0.158, 'solid', 'lacrose'),
        ], fabric=WOOL)
        sl_tt = sleeves(gid_tt, 'wrist', 0.017, sl_p, ease_end=0.023, rows=14, n=24, rmax=0.112)
        _pre_tuck_and_expand_coat(chuba_pt, sl_tt)
        parts_tt.append(chuba_pt)
        parts_tt.append(stand_collar(gid_tt,
                                     P('cream', 0.03, [B('top', 0.0, 0.010, 'solid', 'peacock'),
                                                       B('bottom', 0.0, 0.010, 'solid', 'lacrose')], fabric='cloth.silk'),
                                     high=0.032))
        pangden_paint = P('lacrose', 0.05, [
            B('top', 0.0, 0.018, 'solid', 'gold'),
            B('bottom', 0.0, 0.022, 'solid', 'peacock'),
        ], [
            PN(0.0, 1.0, 'cholet_pangden', 'kesar', 'peacock', 0.14),
        ], fabric=WOOL)
        pangden_parts = _proud_tabard(gid_tt + '_pangden', KNEE - 0.04, WAIST + 0.01, pangden_paint,
                                      [chuba_pt], width=0.22, clearance=0.0130, front=True, back=True)
        parts_tt.extend(pangden_parts)
        sash_p = P('lacrose', 0.04, [
            B('top', 0.0, 0.010, 'solid', 'gold'),
            B('bottom', 0.0, 0.010, 'solid', 'peacock'),
        ], fabric=WOOL)
        parts_tt.append(_proud_belt(gid_tt + '_sash', WAIST - 0.035, WAIST + 0.035, sash_p, [chuba_pt] + pangden_parts))
        parts_tt.extend(sl_tt)
        entries.append(assemble_garment(gid_tt, 'Xanadui chuba and apron', 'torso', 'xanadu', parts_tt))

    # --- 1B. TOWN BOOTS (`xan_m/f_town_boots`): Closed-Heel Contoured Xanadui Felt Boots ---
    gid_tb = f'xan_{sex}_town_boots'
    tb_sole = P('earth', 0.10, fabric='leather.buckskin')
    tb_upper = P('pomegranate', 0.05, [
        B('top', 0.0, 0.05, 'stripes', 'peacock', 'kesar', 0.012),
    ], fabric='cloth.felt.boiled')
    tb_parts = _fix_town_boot_heel(boots(gid_tb, tb_sole, tb_upper, top=0.52, ease_top=0.022))
    entries.append(assemble_garment(gid_tb, 'Xanadui felt boots', 'feet', 'xanadu', tb_parts))

    # --- 1C. RICH SLIPPERS (`xan_m/f_rich_slippers`): Closed-Heel Silk & Gold Court Slippers ---
    gid_rs = f'xan_{sex}_rich_slippers'
    rs_sole = P('earth', 0.08, fabric='leather.polished')
    rs_upper = P('violet', 0.04, [
        B('top', 0.0, 0.025, 'solid', 'gold'),
    ], fabric='cloth.silk')
    entries.append(assemble_garment(gid_rs, 'Xanadui silk slippers', 'feet', 'xanadu',
                                    boots(gid_rs, rs_sole, rs_upper, top=0.28, ease_top=0.016)))

    # --- 1D. RICH GREAT TURBAN (`xan_m/f_rich_turban`): Low-Nape Silk Pagri & Jeweled Sarpech ---
    gid_rt = f'xan_{sex}_rich_turban'
    rt_accent = 'violet' if sex == 'm' else 'mongolblue'
    rt_paint = P('kesar', 0.04, [
        B('bottom', 0.0, 0.045, 'stripes', 'saffron', rt_accent, 0.025),
        B('top', 0.0, 0.030, 'solid', 'gold'),
    ], [
        PN(0.0, 1.0, 'stripes', 'saffron', 'kesar', 0.028),
    ], fabric='cloth.silk')
    rt_turb = _low_nape_turban(gid_rt + '_pagri', rt_paint, bulge=0.042 if sex == 'm' else 0.036,
                               high=1.15 if sex == 'm' else 1.13, ease=0.018, f_brow=0.60, f_low=0.14)
    rt_band = crown_band(gid_rt + '_band',
                         P(rt_accent, 0.03, [B('top', 0.0, 0.008, 'solid', 'gold'),
                                             B('bottom', 0.0, 0.008, 'solid', 'gold')], fabric='cloth.silk'),
                         f0=0.58, f1=0.76, ease=0.024, flare=0.010, rows=6, n=38)
    p_sarp = _host_anchor(rt_turb, a + (b - a) * 0.72 - bk * 0.105)
    rt_brooch = rosette(gid_rt + '_sarpech', p_sarp - bk * 0.006, -bk, up, 0.028,
                        P('silver', 0.02, [B('bottom', 0.0, 0.008, 'solid', 'gold')], fabric='metal.gold'),
                        n=12, thick=0.010, rigid_joint='Head')
    entries.append(assemble_garment(gid_rt, 'Xanadui great turban', 'head', 'xanadu',
                                    [rt_turb, rt_band, rt_brooch], covers_hair=True, covers_face=False))

    # --- 2. RICH TORSO (`xan_m/f_rich_jama`): High-Resolution Pleated Persian-Mughal Silk Jama & Sash ---
    gid_rj = f'xan_{sex}_rich_jama'
    parts_rj = []
    jama_paint = P('violet', 0.03, [
        B('top', 0.0, 0.022, 'solid', 'gold'),
        B('bottom', 0.0, 0.025, 'solid', 'gold'),
        B('bottom', 0.025, 0.105, 'xanadu_sun_wheel', 'gold', 'violet', 0.08),
        B('bottom', 0.105, 0.120, 'solid', 'gold'),
    ], [
        PN(0.12, 0.38, 'brocade_skirt', 'gold', 'violet', 0.22),
        PN(0.62, 0.88, 'brocade_skirt', 'gold', 'violet', 0.22),
        PN(0.38, 0.41, 'solid', 'gold', 'gold', 1.0),
        PN(0.59, 0.62, 'solid', 'gold', 'gold', 1.0),
        PN(0.41, 0.59, 'xanadu_sun_wheel', 'gold', 'pomegranate', 0.18, down=0.44),
    ], fabric='cloth.silk')
    jama_pt = torso_tube(gid_rj + '_jama', TOP, ANKLE + 0.06, 0.016, jama_paint,
                         n=52, rows=24, hang_from=WAIST + 0.01, flare=0.18,
                         group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    sl_rj_p = P('violet', 0.03, [
        B('bottom', 0.0, 0.025, 'solid', 'gold'),
        B('bottom', 0.025, 0.080, 'xanadu_sun_wheel', 'gold', 'pomegranate', 0.045),
    ], fabric='cloth.silk')
    sl_rj = sleeves(gid_rj, 'wrist', 0.016, sl_rj_p, ease_end=0.026, rows=10)
    _pre_tuck_and_expand_coat(jama_pt, sl_rj)
    parts_rj.append(jama_pt)
    parts_rj.append(collar_disc(gid_rj + '_collar', 0.068,
                                P('gold', 0.02, [B('top', 0.0, 0.024, 'beads', 'pomegranate', 'gold', 0.022)], fabric='metal.gold'),
                                drop=0.064, scallop=0.06, ease=0.018, rows=8))
    parts_rj.append(stand_collar(gid_rj + '_neck',
                                 P('pomegranate', 0.03, [B('top', 0.0, 0.010, 'solid', 'gold')], fabric='cloth.silk'),
                                 high=0.032))
    p_brooch = chest_front(CHEST + 0.01, 0.021, x=0.0)
    parts_rj.append(rosette(gid_rj + '_brooch', p_brooch, FRONT, np.array([1.0, 0.0, 0.0]), 0.028,
                            P('gold', 0.02, [B('bottom', 0.0, 0.008, 'solid', 'pomegranate')], fabric='metal.gold'),
                            n=12, thick=0.010, rigid_joint='Spine2'))
    rich_sash_p = P('kesar', 0.03, [
        B('top', 0.0, 0.012, 'solid', 'gold'),
        B('bottom', 0.0, 0.012, 'solid', 'gold'),
    ], [PN(0.0, 1.0, 'diamonds', 'gold', 'kesar', 0.04)], fabric='cloth.silk')
    parts_rj.extend(_proud_sash_with_tail(gid_rj, rich_sash_p, rich_sash_p, [jama_pt], tail=0.32))
    parts_rj.extend(sl_rj)
    entries.append(assemble_garment(gid_rj, 'Silk jama and sash', 'torso', 'xanadu', parts_rj))
    return entries


# ===============================================================================================================
# 2. GUILD: Six Great Guilds & Palopó Bazaar Factor (Goldsmith, Spicer, Alchemist, Miner, Mason & Farmer)
# ===============================================================================================================
def _build_guild_for_sex(sex, body_id):
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    KNEE = core.KNEE
    a, b, up, bk, left = head_frame()
    entries = []

    # --- 1. HEAD: Guildmaster's Astrakhan Kulah & Mosaic Band (`xan_m/f_guild_hat`) ---
    gid_h = f'xan_{sex}_guild_hat'
    parts_h = []
    kulah_paint = P('darkfur', 0.09, [
        B('top', 0.0, 0.022, 'stripes', 'gold', 'kesar', 0.03),
    ], fabric='fur.astrakhan')
    kulah_pt = _mukut_kulah(gid_h + '_kulah', kulah_paint, extra_h=0.155, ease=0.021, f_brow=0.60, f_low=0.14,
                            profile_fn=lambda s: 0.96 + 0.14 * math.sin(s * math.pi * 0.82))
    parts_h.append(kulah_pt)
    mband_paint = P('mongolblue', 0.03, [
        B('top', 0.0, 0.008, 'solid', 'gold'),
        B('bottom', 0.0, 0.008, 'solid', 'gold'),
    ], [
        PN(0.0, 1.0, 'xanadu_mosaic', 'turq', 'mongolblue', 0.10),
    ], fabric='cloth.silk')
    mband_pt = crown_band(gid_h + '_mosaic_band', mband_paint, f0=0.58, f1=0.76, ease=0.025, flare=0.008, rows=6, n=38)
    parts_h.append(mband_pt)

    badge_c = _host_anchor(mband_pt, a + (b - a) * 0.66 - bk * 0.12) - bk * 0.006
    parts_h.append(rosette(gid_h + '_badge', badge_c, -bk, up, 0.028,
                           P('gold', 0.02, [B('bottom', 0.0, 0.008, 'solid', 'turq')], fabric='metal.gold'),
                           n=12, thick=0.010, rigid_joint='Head'))
    entries.append(assemble_garment(gid_h, 'Guildmaster Astrakhan Kulah & Mosaic Band', 'head', 'xanadu', parts_h,
                                    covers_hair=True, covers_face=False))

    # --- 2. TORSO: Goldsmith, Spicer & Alchemist Qaba Coat & Assay Bandolier (`xan_m/f_guild_coat`) ---
    gid_t = f'xan_{sex}_guild_coat'
    parts_t = []
    qaba_paint = P('mongolblue', 0.04, [
        B('top', 0.0, 0.022, 'solid', 'gold'),
        B('bottom', 0.0, 0.025, 'solid', 'gold'),
        B('bottom', 0.025, 0.085, 'cholet_pangden', 'kesar', 'turq', 0.05),
        B('bottom', 0.085, 0.120, 'diamonds', 'gold', 'lacrose', 0.045),
    ], [
        PN(0.39, 0.42, 'stripes', 'gold', 'kesar', 0.025),
        PN(0.58, 0.61, 'stripes', 'gold', 'kesar', 0.025),
        PN(0.42, 0.58, 'xanadu_mosaic', 'turq', 'mongolblue', 0.18),
    ], fabric='cloth.silk')
    qaba_pt = torso_tube(gid_t + '_qaba', TOP, KNEE + 0.04, 0.016, qaba_paint,
                         n=48, rows=22, hang_from=WAIST - 0.02, flare=0.14,
                         group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    sl_paint = P('mongolblue', 0.04, [
        B('bottom', 0.0, 0.025, 'solid', 'gold'),
        B('bottom', 0.025, 0.085, 'xanadu_mosaic', 'turq', 'mongolblue', 0.04),
    ], fabric='cloth.silk')
    sl_guild = sleeves(gid_t, 'wrist', 0.016, sl_paint, ease_end=0.026, rows=10)
    _pre_tuck_and_expand_coat(qaba_pt, sl_guild)
    parts_t.append(qaba_pt)

    parts_t.append(stand_collar(gid_t,
                                P('turq', 0.03, [B('top', 0.0, 0.012, 'solid', 'gold'),
                                                 B('bottom', 0.0, 0.012, 'solid', 'kesar')], fabric='cloth.silk'),
                                high=0.038))

    # Maroon Penbey waist sash + Diagonal Leather & Brass Assay/Alchemist Bandolier
    sash_paint = P('maroon', 0.05, [
        B('top', 0.0, 0.012, 'solid', 'gold'),
        B('bottom', 0.0, 0.012, 'solid', 'gold'),
    ], [
        PN(0.0, 1.0, 'diamonds', 'gold', 'maroon', 0.04),
    ], fabric='cloth.silk')
    sash_pt = _proud_belt(gid_t + '_sash', WAIST - 0.040, WAIST + 0.044, sash_paint, [qaba_pt])
    parts_t.append(sash_pt)

    p_seal = _host_anchor(sash_pt, chest_front(WAIST + 0.005, 0.030, x=0.0)) + FRONT * 0.006
    seal_pt = rosette(gid_t + '_seal', p_seal, FRONT, np.array([1.0, 0.0, 0.0]), 0.034,
                      P('gold', 0.02, [B('bottom', 0.0, 0.01, 'solid', 'turq')], fabric='metal.gold'),
                      n=12, thick=0.010, rigid_joint='Spine1')
    seal_pt.no_conform = True
    parts_t.append(seal_pt)

    band_guild = _proud_crossed_sash(gid_t + '_bandolier',
                                     P('leather', 0.06, [B('top', 0.0, 0.008, 'solid', 'gold'),
                                                         B('bottom', 0.0, 0.008, 'solid', 'gold')], fabric='leather.polished'),
                                     [qaba_pt, sash_pt] + sl_guild, width=0.050, clearance=0.0095)
    parts_t.append(band_guild)
    for idx, (z_f, x_off, col_phial) in enumerate([
        (CHEST + 0.03,  0.065, 'turq'),
        (CHEST - 0.01,  0.020, 'saffron'),
        (CHEST - 0.05, -0.025, 'lacrose'),
        (WAIST + 0.06, -0.068, 'gold'),
    ]):
        p_ph = _host_anchor(band_guild, chest_front(z_f, 0.034, x=x_off)) + FRONT * 0.008
        ph_pt = tube(f'{gid_t}_phial_{idx}',
                     [p_ph - np.array([0.0, 0.0, 0.024]), p_ph + np.array([0.0, 0.0, 0.024])],
                     0.011,
                     P(col_phial, 0.02, [B('top', 0.0, 0.012, 'solid', 'gold'),
                                         B('bottom', 0.0, 0.010, 'solid', 'gold')], fabric='metal.gold'),
                     n=10, rigid_joint='Spine2')
        ph_pt.no_conform = True
        parts_t.append(ph_pt)

    parts_t += sl_guild
    entries.append(assemble_garment(gid_t, 'Guildmaster Mosaic Qaba Coat & Assay Bandolier', 'torso', 'xanadu', parts_t))

    # --- 3. BACK: Gilded Assay Strongbox, Copper Alchemical Retort & Spice-Ledger Satchel (`xan_m/f_guild_pack`) ---
    gid_b = f'xan_{sex}_guild_pack'
    parts_b = []
    d_bk = np.array([0.0, 1.0, 0.0])
    p_bk = surface_out(spine_at(CHEST - 0.01), d_bk, 0.048, bvh=core.BVH_T)
    box_c = p_bk + np.array([0.0, 0.058, 0.0])
    box_paint = P('yakbrown', 0.06, [
        B('top', 0.0, 0.025, 'solid', 'gold'),
        B('bottom', 0.0, 0.025, 'solid', 'gold'),
    ], [
        PN(0.15, 0.85, 'xanadu_sun_wheel', 'gold', 'maroon', 0.20),
    ], fabric='leather.polished')
    parts_b.append(blob(gid_b + '_strongbox', box_c, (0.25, 0.13, 0.30), box_paint,
                        n=18, rows=8, out=d_bk, rigid_joint='Spine2'))
    retort_c = box_c + np.array([-0.045, 0.010, 0.165])
    parts_b.append(blob(gid_b + '_retort_bulb', retort_c, (0.09, 0.09, 0.10),
                        P('copper', 0.03, [B('bottom', 0.0, 0.015, 'solid', 'turq')], fabric='metal.bronze'),
                        n=14, rows=6, out=np.array([0.0, 0.0, 1.0]), rigid_joint='Spine2'))
    parts_b.append(tube(gid_b + '_retort_neck',
                        [retort_c + np.array([0.0, 0.0, 0.040]), retort_c + np.array([0.095, 0.0, 0.010])],
                        0.014, P('copper', 0.03, fabric='metal.bronze'), n=10, rigid_joint='Spine2'))
    roll_y = box_c[1] + 0.010
    roll_z = box_c[2] - 0.155
    parts_b.append(tube(gid_b + '_ledger_roll',
                        [np.array([-0.14, roll_y, roll_z]), np.array([0.14, roll_y, roll_z])],
                        0.036,
                        P('kesar', 0.04, [B('top', 0.0, 0.03, 'solid', 'gold'),
                                          B('bottom', 0.0, 0.03, 'solid', 'gold')], fabric='cloth.silk'),
                        n=14, rigid_joint='Spine2'))
    parts_b.extend(_dorsal_pad(gid_b, P('leather', 0.05, [B('top', 0.0, 0.008, 'solid', 'gold'),
                                                          B('bottom', 0.0, 0.008, 'solid', 'gold')], fabric='leather.polished'),
                               clearance=0.045))
    _mark_pack_no_conform(parts_b)
    entries.append(assemble_garment(gid_b, 'Guildmaster Assay Strongbox, Copper Retort & Ledger Pack', 'back', 'xanadu', parts_b))

    # --- 4. LEGS: Palopó-Cuffed Bazaar Shalwar (`xan_m/f_guild_trousers`) ---
    gid_l = f'xan_{sex}_guild_trousers'
    trou_paint = P('lacrose', 0.04, [
        B('bottom', 0.0, 0.025, 'solid', 'gold'),
        B('bottom', 0.025, 0.075, 'cholet_pangden', 'turq', 'kesar', 0.04),
    ], fabric='cloth.silk')
    entries.append(assemble_garment(gid_l, 'Guildmaster Palopo-Cuffed Shalwar', 'legs', 'xanadu',
                                    trousers(gid_l, trou_paint, ease=0.014, ease_end=0.016), legged=True))

    # --- 5. FEET: Upturned Bazaar Boots (`xan_m/f_guild_boots`) ---
    gid_f = f'xan_{sex}_guild_boots'
    sole_p = P('earth', 0.08, [B('bottom', 0.0, 0.015, 'solid', 'gold')])
    cuff_p = P('turq', 0.04, [
        B('top', 0.0, 0.035, 'stripes', 'gold', 'kesar', 0.015),
        B('bottom', 0.0, 0.025, 'solid', 'gold'),
    ], fabric='leather.polished')
    entries.append(assemble_garment(gid_f, 'Guildmaster Turquoise & Gold Bazaar Boots', 'feet', 'xanadu',
                                    boots(gid_f, sole_p, cuff_p, top=0.45, ease_top=0.030)))
    return entries


# ===============================================================================================================
# 3. MAGNATE: Grand Karavan-Bashi & Master of Mines (Sable Pelisse Magnate)
# ===============================================================================================================
def _build_magnate_for_sex(sex, body_id):
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    ANKLE = core.ANKLE
    a, b, up, bk, left = head_frame()
    entries = []

    # --- 1. HEAD: Gold-Embroidered Crimson Kufi & Flush Opal-Gilt Pom-Pom (`xan_m/f_magnate_kufi`) ---
    gid_h = f'xan_{sex}_magnate_kufi'
    parts_h = []
    kufi_paint = P('holyred', 0.05, [
        B('bottom', 0.0, 0.018, 'solid', 'gold'),
        B('bottom', 0.018, 0.055, 'fret', 'gold', 'holyred', 0.05),
        B('bottom', 0.055, 0.090, 'diamonds', 'gold', 'crimson', 0.045),
        B('top', 0.0, 0.025, 'beads', 'gold', 'holyred', 0.035),
    ], fabric='cloth.silk')
    kufi_cap = _mukut_kulah(gid_h + '_cap', kufi_paint, extra_h=0.115, ease=0.021, f_brow=0.60, f_low=0.14,
                            profile_fn=lambda s: 1.04 * (1.0 - 0.52 * (s ** 2.4)))
    parts_h.append(kufi_cap)
    pom_c = kufi_cap.P[-1].mean(axis=0)
    parts_h.append(rosette(gid_h + '_finial_mount', pom_c - up * 0.004, up, -bk, 0.032,
                           P('gold', 0.02, fabric='metal.gold'), n=12, thick=0.008, rigid_joint='Head'))
    parts_h.append(blob(gid_h + '_pompom', pom_c + up * 0.012, (0.062, 0.062, 0.052), P('holyred', 0.08, fabric=WOOL),
                        n=12, rows=5, out=up, rigid_joint='Head'))
    entries.append(assemble_garment(gid_h, 'Karavan-Bashi Gold-Embroidered Crimson Kufi & Pom-Pom', 'head', 'xanadu', parts_h,
                                    covers_hair=True, covers_face=False))

    # --- 2. TORSO: Floor-Length Sable Fur Pelisse, Interlocking Gold Chains & Medallion (`xan_m/f_magnate_pelisse`) ---
    gid_t = f'xan_{sex}_magnate_pelisse'
    parts_t = []
    pelisse_paint = P('sable', 0.10, [
        B('bottom', 0.0, 0.035, 'fret', 'gold', 'soot', 0.045),
        B('top', 0.0, 0.04, 'solid', 'darkfur'),
    ], [
        PN(0.0, 0.38, 'fluted', 'darkfur', 'sable', 0.14),
        PN(0.62, 1.0, 'fluted', 'darkfur', 'sable', 0.14),
        PN(0.38, 0.41, 'solid', 'darkfur', 'sable', 1.0),
        PN(0.59, 0.62, 'solid', 'darkfur', 'sable', 1.0),
        PN(0.41, 0.59, 'xanadu_sun_wheel', 'gold', 'holyred', 0.24),
        PN(0.41, 0.59, 'solid', 'deepgreen', 'deepgreen', 1.0, down=0.58),
        PN(0.45, 0.55, 'diamonds', 'gold', 'soot', 0.08, down=0.22),
    ], fabric='fur.sable.sheared')
    parts_t.append(torso_tube(gid_t + '_pelisse', TOP + 0.01, ANKLE + 0.04, 0.022, pelisse_paint,
                              n=52, hang_from=WAIST - 0.02, flare=0.10,
                              group_below=CROTCH + 0.02, hull_from=WAIST, over_arms=False))

    fur_paint = P('sable', 0.11, [
        B('bottom', 0.0, 0.025, 'solid', 'soot'),
        B('top', 0.0, 0.025, 'solid', 'darkfur'),
    ], [
        PN(0.0, 1.0, 'fluted', 'darkfur', 'sable', 0.14),
    ], fabric='fur.sable.sheared')
    parts_t.append(collar_disc(gid_t + '_fur_collar', 0.088, fur_paint, drop=0.068, scallop=0.04, ease=0.022, rows=6))
    parts_t.append(pauldron(gid_t + '_fur_sh_L', L, fur_paint, reach=0.33, ease=0.025, flare_end=0.96))
    parts_t.append(pauldron(gid_t + '_fur_sh_R', R, fur_paint, reach=0.33, ease=0.025, flare_end=0.96))

    gold_paint = P('gold', 0.02, [B('top', 0.0, 0.006, 'solid', 'ochre')], fabric='metal.gold')
    parts_t.extend(_build_chest_gold_chain(f'{gid_t}_chain_inner', TOP - 0.015, 0.068, 0.115, 0.023, gold_paint, n_links=29))
    parts_t.extend(_build_chest_gold_chain(f'{gid_t}_chain_outer', TOP - 0.015, 0.088, 0.175, 0.024, gold_paint, n_links=37))

    med_c = chest_front(TOP - 0.015 - 0.175, 0.025, x=0.0)
    parts_t.append(blob(gid_t + '_medallion', med_c, (0.088, 0.018, 0.094),
                        P('gold', 0.02, [B('top', 0.0, 0.02, 'dentils', 'ochre', 'gold', 0.02)], fabric='metal.gold'),
                        n=16, rows=6, out=FRONT, rigid_joint='Spine2', role='trinket'))

    sl_paint = P('sable', 0.10, [
        B('bottom', 0.0, 0.16, 'fret', 'gold', 'holyred', 0.045),
        B('bottom', 0.16, 0.18, 'solid', 'gold'),
    ], fabric='fur.sable.sheared')
    parts_t += sleeves(gid_t, 'wrist', 0.022, sl_paint, ease_end=0.028, rows=10, n=20)
    entries.append(assemble_garment(gid_t, 'Karavan-Bashi Sable Fur Pelisse, Gold Medallion & Crimson Brocade', 'torso', 'xanadu', parts_t))

    # --- 3. FEET: Gilded Crimson Morocco-Leather Riding Boots (`xan_m/f_magnate_boots`) ---
    gid_f = f'xan_{sex}_magnate_boots'
    sole_p = P('soot', 0.08, [B('bottom', 0.0, 0.015, 'solid', 'gold')])
    cuff_p = P('holyred', 0.04, [
        B('top', 0.0, 0.035, 'fret', 'gold', 'holyred', 0.03),
        B('bottom', 0.0, 0.020, 'solid', 'gold'),
    ], fabric='leather.polished')
    entries.append(assemble_garment(gid_f, 'Magnate Gilded Morocco-Leather Riding Boots', 'feet', 'xanadu',
                                    boots(gid_f, sole_p, cuff_p, top=0.58, ease_top=0.036)))
    return entries


# ===============================================================================================================
# 4. PRIEST: Temple Grammarian & Kora Wheel-Priest (Ortaköy & Grand Temple Clergy)
# ===============================================================================================================
def _build_priest_for_sex(sex, body_id):
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    ANKLE = core.ANKLE
    a, b, up, bk, left = head_frame()
    entries = []

    # --- 1. HEAD: Gilded Five-Leaf Kora Crown & Turquoise Dome Mitre (`xan_m/f_priest_crown`) ---
    gid_h = f'xan_{sex}_priest_crown'
    parts_h = []
    dome_paint = P('turq', 0.03, [
        B('bottom', 0.0, 0.018, 'solid', 'gold'),
        B('top', 0.0, 0.025, 'solid', 'gold'),
    ], [
        PN(0.0, 1.0, 'xanadu_mosaic', 'turq', 'mongolblue', 0.14),
    ], fabric='cloth.silk')
    dome_pt = _mukut_kulah(gid_h + '_dome', dome_paint, extra_h=0.160, ease=0.020, f_brow=0.60, f_low=0.14,
                           profile_fn=lambda s: 0.98 * (1.0 - 0.58 * (s ** 2.0)))
    parts_h.append(dome_pt)

    diadem_paint = P('gold', 0.02, [
        B('bottom', 0.0, 0.012, 'beads', 'holyred', 'gold', 0.02),
        B('top', 0.0, 0.010, 'dentils', 'saffron', 'gold', 0.035),
    ], [
        PN(0.38, 0.62, 'xanadu_sun_wheel', 'gold', 'maroon', 0.08),
    ], fabric='metal.gold')
    diadem_pt = crown_band(gid_h + '_diadem', diadem_paint, f0=0.58, f1=0.82, ease=0.024, flare=0.012, rows=7, n=40)
    parts_h.append(diadem_pt)

    c_crown = a + (b - a) * 0.72
    for idx, ang_leaf in enumerate((-0.42 * math.pi, -0.21 * math.pi, 0.0, 0.21 * math.pi, 0.42 * math.pi)):
        d_leaf = -bk * math.cos(ang_leaf) + left * math.sin(ang_leaf)
        d_leaf /= np.linalg.norm(d_leaf)
        p_leaf = _host_anchor(diadem_pt, c_crown + d_leaf * 0.13) + d_leaf * 0.006
        parts_h.append(blob(f'{gid_h}_leaf_{idx}', p_leaf, (0.042, 0.015, 0.066),
                            P('gold', 0.02, [B('bottom', 0.0, 0.015, 'solid', 'turq')], fabric='metal.gold'),
                            n=12, rows=5, out=d_leaf, rigid_joint='Head'))

    c_apex = dome_pt.P[-1].mean(axis=0)
    parts_h.append(tube(gid_h + '_wheel_drum',
                        [c_apex - up * 0.010, c_apex + up * 0.040],
                        0.024,
                        P('maroon', 0.03, [B('top', 0.0, 0.010, 'solid', 'gold'),
                                           B('bottom', 0.0, 0.010, 'solid', 'gold')], fabric='metal.gold'),
                        n=16, rigid_joint='Head'))
    parts_h.append(blob(gid_h + '_wheel_spire', c_apex + up * 0.050, (0.032, 0.032, 0.048),
                        P('gold', 0.02, fabric='metal.gold'), n=12, rows=5, out=up, rigid_joint='Head'))
    entries.append(assemble_garment(gid_h, 'Kora Wheel-Priest Five-Leaf Crown & Turquoise Mitre', 'head', 'xanadu', parts_h,
                                    covers_hair=True, covers_face=False))

    # --- 2. TORSO: Sanctum Robe of the Eight-Spoked Wheel & Tocharian Syllabary (`xan_m/f_priest_robe`) ---
    gid_t = f'xan_{sex}_priest_robe'
    parts_t = []
    robe_paint = P('holyred', 0.04, [
        B('top', 0.0, 0.025, 'solid', 'gold'),
        B('bottom', 0.0, 0.030, 'solid', 'gold'),
        B('bottom', 0.030, 0.105, 'tocharian_wheel', 'gold', 'omaroon', 0.08),
        B('bottom', 0.105, 0.135, 'solid', 'saffron'),
    ], [
        PN(0.18, 0.36, 'fluted', 'saffron', 'kesar', 0.06),
        PN(0.64, 0.82, 'fluted', 'saffron', 'kesar', 0.06),
        PN(0.36, 0.40, 'solid', 'gold', 'gold', 1.0),
        PN(0.60, 0.64, 'solid', 'gold', 'gold', 1.0),
        PN(0.40, 0.60, 'tocharian_wheel', 'gold', 'omaroon', 0.24),
    ], fabric='cloth.silk')
    robe_pt = torso_tube(gid_t + '_robe', TOP, ANKLE + 0.04, 0.015, robe_paint,
                         n=48, rows=22, hang_from=WAIST - 0.02, flare=0.18,
                         group_below=CROTCH + 0.02, hull_from=CHEST + 0.02, iters=5)

    sl_paint = P('saffron', 0.04, [
        B('bottom', 0.0, 0.025, 'solid', 'gold'),
        B('bottom', 0.025, 0.085, 'tocharian_wheel', 'gold', 'holyred', 0.055),
    ], fabric='cloth.silk')
    sl_priest = sleeves(gid_t, 'wrist', 0.016, sl_paint, ease_end=0.026, rows=12, n=22)
    _pre_tuck_and_expand_coat(robe_pt, sl_priest)
    parts_t.append(robe_pt)

    frieze_paint = P('omaroon', 0.05, [
        B('top', 0.0, 0.010, 'solid', 'gold'),
        B('bottom', 0.0, 0.010, 'solid', 'gold'),
    ], fabric=WOOL)
    penbey_pt = _proud_belt(gid_t + '_penbey_band', CHEST - 0.055, CHEST + 0.012, frieze_paint, [robe_pt], clearance=0.0090)
    parts_t.append(penbey_pt)

    for idx, x_off in enumerate((-0.072, 0.0, 0.072)):
        p_rnd = _host_anchor(penbey_pt, chest_front(CHEST - 0.022, 0.032, x=x_off)) + FRONT * 0.006
        r_wheel = 0.032 if idx == 1 else 0.024
        rnd_pt = rosette(f'{gid_t}_wheel_roundel_{idx}', p_rnd, FRONT, np.array([1.0, 0.0, 0.0]),
                         r_wheel,
                         P('gold', 0.02, [B('bottom', 0.0, 0.008, 'solid', 'turq')], fabric='metal.gold'),
                         n=8, thick=0.009, rigid_joint='Spine2')
        rnd_pt.no_conform = True
        parts_t.append(rnd_pt)

    gilt_sh_paint = P('gold', 0.02, [
        B('bottom', 0.0, 0.020, 'dentils', 'holyred', 'gold', 0.025),
        B('top', 0.0, 0.015, 'solid', 'omaroon'),
    ], fabric='metal.gold')
    collar_pt = collar_disc(gid_t + '_collar', 0.060, gilt_sh_paint, drop=0.052, scallop=0.06, ease=0.022, rows=8)
    _push_outside_parts(collar_pt, [robe_pt] + sl_priest, margin=0.007, z_lift=0.007, smooth_iters=2)
    parts_t.append(collar_pt)
    pl_L = pauldron(gid_t + '_gilt_sh_L', L, gilt_sh_paint, reach=0.34, ease=0.026, flare_end=0.98)
    pl_R = pauldron(gid_t + '_gilt_sh_R', R, gilt_sh_paint, reach=0.34, ease=0.026, flare_end=0.98)
    _push_outside_parts(pl_L, [sl_priest[0], collar_pt, robe_pt], margin=0.007, z_lift=0.006, smooth_iters=2, axis_mode='arm', arm_side=L)
    _push_outside_parts(pl_R, [sl_priest[1], collar_pt, robe_pt], margin=0.007, z_lift=0.006, smooth_iters=2, axis_mode='arm', arm_side=R)
    parts_t.append(pl_L)
    parts_t.append(pl_R)

    parts_t.append(_proud_belt(gid_t + '_sash', WAIST - 0.035, WAIST + 0.040,
                               P('saffron', 0.03, [B('top', 0.0, 0.010, 'solid', 'gold'),
                                                   B('bottom', 0.0, 0.010, 'solid', 'gold')], fabric='cloth.silk'),
                               [robe_pt]))

    d_hip = np.array([0.78, -0.62, 0.0])
    d_hip /= np.linalg.norm(d_hip)
    p_sash_attach = surface_out(spine_at(WAIST + 0.005), d_hip, 0.018)
    p_hip = surface_out(spine_at(WAIST + 0.005), d_hip, 0.030)
    parts_t.append(tube(gid_t + '_mani_bracket',
                        [p_sash_attach, p_hip],
                        0.010, P('gold', 0.02, fabric='metal.gold'), n=8, rigid_joint='Hips'))
    parts_t.append(tube(gid_t + '_mani_drum',
                        [p_hip - np.array([0.0, 0.0, 0.042]), p_hip + np.array([0.0, 0.0, 0.042])],
                        0.026,
                        P('omaroon', 0.03, [
                            B('top', 0.0, 0.014, 'solid', 'gold'),
                            B('bottom', 0.0, 0.014, 'solid', 'gold'),
                        ], [
                            PN(0.0, 1.0, 'tocharian_wheel', 'gold', 'omaroon', 0.06),
                        ], fabric='metal.gold'),
                        n=18, rigid_joint='Hips'))
    parts_t.append(tube(gid_t + '_mani_handle',
                        [p_hip - np.array([0.0, 0.0, 0.105]), p_hip - np.array([0.0, 0.0, 0.042])],
                        0.010, P('yakbrown', 0.05, [B('bottom', 0.0, 0.015, 'solid', 'gold')]),
                        n=10, rigid_joint='Hips'))
    parts_t.append(blob(gid_t + '_mani_spire', p_hip + np.array([0.0, 0.0, 0.050]), (0.032, 0.032, 0.038),
                        P('gold', 0.02, fabric='metal.gold'), n=10, rows=4, out=np.array([0.0, 0.0, 1.0]), rigid_joint='Hips'))

    parts_t += sl_priest
    entries.append(assemble_garment(gid_t, 'Sanctum Robe of the Eight-Spoked Wheel & Tocharian Syllabary', 'torso', 'xanadu', parts_t))

    # --- 3. FEET: Sanctum Wheel-Priest Boots (`xan_m/f_priest_boots`) ---
    gid_f = f'xan_{sex}_priest_boots'
    sole_p = P('gold', 0.03, fabric='metal.gold')
    cuff_p = P('omaroon', 0.04, [
        B('top', 0.0, 0.045, 'stripes', 'gold', 'saffron', 0.015),
        B('bottom', 0.0, 0.020, 'solid', 'gold'),
    ], fabric=WOOL)
    entries.append(assemble_garment(gid_f, 'Sanctum Wheel-Priest Saffron & Maroon Boots', 'feet', 'xanadu',
                                    boots(gid_f, sole_p, cuff_p, top=0.50, ease_top=0.032)))
    return entries


# ===============================================================================================================
# 5. PLEASURE: Pleasure-Dome Courtesan, Musician & Valide's Courtier (Topkapı Harem & Hall of Feasts)
# ===============================================================================================================
def _build_pleasure_for_sex(sex, body_id):
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    KNEE = core.KNEE
    a, b, up, bk, left = head_frame()
    entries = []

    # --- 1. HEAD: Pleasure-Dome Gilded Hotoz / Feasting Taj & Pearl-Lattice Chains (`xan_m/f_pleasure_headdress`) ---
    gid_h = f'xan_{sex}_pleasure_headdress'
    parts_h = []
    taj_paint = P('peacock', 0.03, [
        B('bottom', 0.0, 0.018, 'beads', 'gold', 'pomegranate', 0.022),
        B('bottom', 0.018, 0.058, 'xanadu_mosaic', 'turq', 'violet', 0.045),
        B('top', 0.0, 0.024, 'solid', 'gold'),
    ], fabric='cloth.silk')
    hotoz_pt = _mukut_kulah(gid_h + '_hotoz', taj_paint, extra_h=0.140, ease=0.020, f_brow=0.60, f_low=0.14,
                            profile_fn=lambda s: 0.94 + 0.18 * math.sin(s * math.pi * 0.75))
    parts_h.append(hotoz_pt)

    aig_c = _host_anchor(hotoz_pt, a + (b - a) * 0.68 - bk * 0.12) - bk * 0.006
    parts_h.append(rosette(gid_h + '_aigrette', aig_c, -bk, up, 0.030,
                           P('gold', 0.02, [B('bottom', 0.0, 0.008, 'solid', 'pomegranate')], fabric='metal.gold'),
                           n=10, thick=0.010, rigid_joint='Head'))
    parts_h.append(horn(gid_h + '_plume',
                        [aig_c + up * 0.012, aig_c + up * 0.082 - bk * 0.016, aig_c + up * 0.140 + bk * 0.010],
                        0.024, 0.006,
                        P('turq', 0.03, [B('top', 0.0, 0.025, 'solid', 'gold'),
                                         B('bottom', 0.0, 0.020, 'solid', 'pomegranate')], fabric='cloth.silk'),
                        n=10, rows=7, rigid_joint='Head'))

    for s_tag, s_sign in (('L', 1.0), ('R', -1.0)):
        p_t0 = _host_anchor(hotoz_pt, a + (b - a) * 0.50 + left * (s_sign * 0.095) - bk * 0.035)
        for k_b in range(4):
            p_bead = p_t0 - up * (0.018 * k_b) + left * (s_sign * 0.004)
            col_b = 'gold' if k_b % 2 == 0 else 'nacre'
            parts_h.append(blob(f'{gid_h}_temple_{s_tag}_{k_b}', p_bead, (0.020, 0.020, 0.024),
                                P(col_b, 0.02, fabric='metal.gold' if col_b == 'gold' else 'shell.nacre'),
                                n=8, rows=4, out=left * s_sign, rigid_joint='Head'))

    entries.append(assemble_garment(gid_h, 'Pleasure-Dome Gilded Hotoz, Sorguc Plume & Pearl Chains', 'head', 'xanadu', parts_h,
                                    covers_hair=True, covers_face=False))

    # --- 2. TORSO: Pleasure-Dome Gilded Mosaic Entari / Feast Caftan (`xan_m/f_pleasure_caftan`) ---
    gid_t = f'xan_{sex}_pleasure_caftan'
    parts_t = []
    entari_paint = P('peacock', 0.03, [
        B('top', 0.0, 0.022, 'beads', 'gold', 'pomegranate', 0.025),
        B('bottom', 0.0, 0.028, 'solid', 'gold'),
        B('bottom', 0.028, 0.095, 'xanadu_mosaic', 'turq', 'violet', 0.055),
    ], [
        PN(0.12, 0.38, 'xanadu_sun_wheel', 'gold', 'violet', 0.22),
        PN(0.62, 0.88, 'xanadu_sun_wheel', 'gold', 'violet', 0.22),
        PN(0.38, 0.41, 'solid', 'gold', 'gold', 1.0),
        PN(0.59, 0.62, 'solid', 'gold', 'gold', 1.0),
        PN(0.41, 0.59, 'moonglass_opal', 'turq', 'pomegranate', 0.16),
    ], fabric='cloth.silk')
    entari_pt = torso_tube(gid_t + '_entari', TOP, KNEE - 0.02, 0.015, entari_paint,
                           n=48, rows=20, hang_from=WAIST, flare=0.22,
                           group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    sl_paint = P('violet', 0.03, [
        B('bottom', 0.0, 0.028, 'solid', 'gold'),
        B('bottom', 0.028, 0.085, 'stripes', 'turq', 'gold', 0.025),
    ], fabric='cloth.silk')
    sl_pleas = sleeves(gid_t, 'wrist', 0.016, sl_paint, ease_end=0.028, rows=9)
    _pre_tuck_and_expand_coat(entari_pt, sl_pleas)
    parts_t.append(entari_pt)

    girdle_paint = P('gold', 0.02, [
        B('top', 0.0, 0.012, 'beads', 'pomegranate', 'gold', 0.022),
        B('bottom', 0.0, 0.012, 'beads', 'turq', 'gold', 0.022),
    ], [
        PN(0.0, 1.0, 'diamonds', 'pomegranate', 'gold', 0.035),
    ], fabric='metal.gold')
    parts_t.append(_proud_belt(gid_t + '_girdle', WAIST - 0.038, WAIST + 0.038, girdle_paint, [entari_pt]))
    coin_angs = np.linspace(0, 2 * math.pi, 16, endpoint=False)
    parts_t += pendants(gid_t + '_coins', WAIST - 0.035, coin_angs, (0.024, 0.010, 0.030),
                        P('gold', 0.02, [B('bottom', 0.0, 0.010, 'solid', 'pomegranate')], fabric='metal.gold'),
                        ease=0.020)

    parts_t.append(collar_disc(gid_t + '_collar', 0.078,
                               P('gold', 0.02, [
                                   B('top', 0.0, 0.022, 'beads', 'turq', 'gold', 0.022),
                                   B('bottom', 0.0, 0.016, 'dentils', 'pomegranate', 'gold', 0.024),
                               ], fabric='metal.gold'),
                               drop=0.072, scallop=0.06, ease=0.018, rows=9, z_off=-0.002))
    parts_t.append(stand_collar(gid_t + '_neck',
                                P('pomegranate', 0.03, [B('top', 0.0, 0.010, 'solid', 'gold')], fabric='cloth.silk'),
                                high=0.028))

    parts_t += sl_pleas
    entries.append(assemble_garment(gid_t, 'Pleasure-Dome Gilded Mosaic Entari & Coin-Girdle', 'torso', 'xanadu', parts_t))

    # --- 3. LEGS: Voluminous Silk Harem Şalvar (`xan_m/f_pleasure_shalwar`) ---
    gid_l = f'xan_{sex}_pleasure_shalwar'
    shalwar_paint = P('turq', 0.03, [
        B('bottom', 0.0, 0.030, 'solid', 'gold'),
        B('bottom', 0.030, 0.085, 'diamonds', 'gold', 'pomegranate', 0.04),
    ], fabric='cloth.silk')
    entries.append(assemble_garment(gid_l, 'Pleasure-Dome Silk Harem Salvar', 'legs', 'xanadu',
                                    trousers(gid_l, shalwar_paint, ease=0.020, ease_end=0.014), legged=True))
    return entries


# ===============================================================================================================
# 6. VIZIER: Grand Vizier, Divan Chancellor & Sultan's Court Sovereign
# ===============================================================================================================
def _build_vizier_for_sex(sex, body_id):
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    ANKLE = core.ANKLE
    a, b, up, bk, left = head_frame()
    entries = []

    # --- 1. HEAD: Imperial Kallavi / Taj-i-Xanadu Turban-Crown (`xan_m/f_vizier_kavuk`) ---
    gid_h = f'xan_{sex}_vizier_kavuk'
    parts_h = []
    kavuk_paint = P('cream', 0.03, [
        B('bottom', 0.0, 0.020, 'solid', 'gold'),
        B('bottom', 0.020, 0.065, 'stripes', 'gold', 'mongolblue', 0.025),
        B('top', 0.0, 0.038, 'fluted', 'gold', 'omaroon', 0.03),
    ], [
        PN(0.0, 1.0, 'chevrons', 'gold', 'cream', 0.055),
        PN(0.40, 0.60, 'xanadu_sun_wheel', 'gold', 'maroon', 0.09),
    ], fabric='cloth.silk')
    kallavi_pt = _mukut_kulah(gid_h + '_kallavi', kavuk_paint, extra_h=0.200, ease=0.023, f_brow=0.60, f_low=0.14, rows=16, n=40,
                              profile_fn=lambda s: 0.96 + 0.22 * math.sin(s * math.pi * 0.68) - 0.18 * (s ** 2.2))
    parts_h.append(kallavi_pt)

    sun_c = _host_anchor(kallavi_pt, a + (b - a) * 0.68 - bk * 0.13) - bk * 0.006
    parts_h.append(rosette(gid_h + '_sun_jewel', sun_c, -bk, up, 0.034,
                           P('gold', 0.02, [B('bottom', 0.0, 0.010, 'solid', 'holyred')], fabric='metal.gold'),
                           n=12, thick=0.010, rigid_joint='Head'))
    entries.append(assemble_garment(gid_h, 'Imperial Kallavi & Sun-and-Moon Turban-Crown', 'head', 'xanadu', parts_h,
                                    covers_hair=True, covers_face=False))

    # --- 2. TORSO: Imperial Khalat of the Divan & Sun-and-Moon Sovereign Regalia (`xan_m/f_vizier_robe`) ---
    gid_t = f'xan_{sex}_vizier_robe'
    parts_t = []
    khalat_paint = P('mongolblue', 0.03, [
        B('top', 0.0, 0.028, 'solid', 'gold'),
        B('bottom', 0.0, 0.032, 'solid', 'gold'),
        B('bottom', 0.032, 0.115, 'xanadu_mosaic', 'turq', 'mongolblue', 0.065),
        B('bottom', 0.115, 0.145, 'fret', 'gold', 'omaroon', 0.045),
    ], [
        PN(0.10, 0.36, 'xanadu_sun_wheel', 'gold', 'mongolblue', 0.24),
        PN(0.64, 0.90, 'xanadu_sun_wheel', 'gold', 'mongolblue', 0.24),
        PN(0.36, 0.40, 'solid', 'gold', 'gold', 1.0),
        PN(0.60, 0.64, 'solid', 'gold', 'gold', 1.0),
        PN(0.40, 0.60, 'xanadu_sun_wheel', 'gold', 'omaroon', 0.22),
    ], fabric='cloth.silk')
    khalat_pt = torso_tube(gid_t + '_khalat', TOP, ANKLE + 0.04, 0.016, khalat_paint,
                           n=50, rows=22, hang_from=WAIST - 0.01, flare=0.22,
                           group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    sl_paint = P('mongolblue', 0.03, [
        B('bottom', 0.0, 0.032, 'solid', 'gold'),
        B('bottom', 0.032, 0.110, 'xanadu_sun_wheel', 'gold', 'omaroon', 0.05),
    ], fabric='cloth.silk')
    sl_viz = sleeves(gid_t, 'wrist', 0.018, sl_paint, ease_end=0.028, rows=10)
    _pre_tuck_and_expand_coat(khalat_pt, sl_viz)
    parts_t.append(khalat_pt)

    ep_paint = P('gold', 0.02, [
        B('bottom', 0.0, 0.022, 'fret', 'omaroon', 'gold', 0.03),
        B('top', 0.0, 0.014, 'solid', 'turq'),
    ], fabric='metal.gold')
    parts_t.append(collar_disc(gid_t + '_collar', 0.072,
                               P('gold', 0.02, [B('top', 0.0, 0.028, 'beads', 'holyred', 'gold', 0.025)], fabric='metal.gold'),
                               drop=0.058, scallop=0.06, ease=0.019, rows=6))
    parts_t.append(pauldron(gid_t + '_ep_L', L, ep_paint, reach=0.35, ease=0.024, flare_end=0.98))
    parts_t.append(pauldron(gid_t + '_ep_R', R, ep_paint, reach=0.35, ease=0.024, flare_end=0.98))

    gold_chain_p = P('gold', 0.02, [B('top', 0.0, 0.006, 'solid', 'ochre')], fabric='metal.gold')
    parts_t.extend(_build_chest_gold_chain(f'{gid_t}_seal_chain', TOP - 0.020, 0.088, 0.145, 0.020, gold_chain_p, n_links=33))
    for k in range(9):
        u_s = k / 8.0
        ang_s = (u_s - 0.5) * 0.94 * math.pi
        x_s = math.sin(ang_s) * 0.088
        z_s = TOP - 0.020 - math.cos(ang_s) * 0.145
        p_s = chest_front(z_s, 0.025, x=x_s)
        r_s = 0.028 if k == 4 else 0.017
        parts_t.append(rosette(f'{gid_t}_state_seal_{k}', p_s, FRONT, np.array([1.0, 0.0, 0.0]),
                               r_s,
                               P('gold', 0.02, [B('bottom', 0.0, 0.006, 'solid', 'jade' if k == 4 else 'holyred')], fabric='metal.gold'),
                               n=10, thick=0.009, rigid_joint='Spine2'))

    parts_t.append(_proud_belt(gid_t + '_sash', WAIST - 0.040, WAIST + 0.044,
                               P('gold', 0.02, [B('top', 0.0, 0.014, 'solid', 'omaroon'),
                                                B('bottom', 0.0, 0.014, 'solid', 'omaroon')], fabric='metal.gold'),
                               [khalat_pt]))
    d_scroll = np.array([-0.78, -0.62, 0.0])
    d_scroll /= np.linalg.norm(d_scroll)
    p_sash_l = surface_out(spine_at(WAIST + 0.005), d_scroll, 0.019)
    p_scroll = surface_out(spine_at(WAIST + 0.005), d_scroll, 0.028)
    parts_t.append(tube(gid_t + '_ledger_loop',
                        [p_sash_l, p_scroll],
                        0.010, P('gold', 0.02, fabric='metal.gold'), n=8, rigid_joint='Hips'))
    parts_t.append(tube(gid_t + '_jade_ledger',
                        [p_scroll - np.array([0.0, 0.015, 0.070]), p_scroll + np.array([0.0, -0.015, 0.070])],
                        0.022,
                        P('jade', 0.03, [B('top', 0.0, 0.022, 'solid', 'gold'),
                                         B('bottom', 0.0, 0.022, 'solid', 'gold')], fabric='metal.gold'),
                        n=14, rigid_joint='Hips'))

    parts_t += sl_viz
    entries.append(assemble_garment(gid_t, 'Imperial Khalat of the Divan & State Seals', 'torso', 'xanadu', parts_t))

    # --- 3. FEET: Imperial Lapis & Gold Court Slippers (`xan_m/f_vizier_slippers`) ---
    gid_f = f'xan_{sex}_vizier_slippers'
    sole_p = P('gold', 0.02, fabric='metal.gold')
    cuff_p = P('mongolblue', 0.03, [
        B('top', 0.0, 0.035, 'diamonds', 'gold', 'holyred', 0.025),
        B('bottom', 0.0, 0.018, 'solid', 'gold'),
    ], fabric='cloth.silk')
    entries.append(assemble_garment(gid_f, 'Imperial Lapis & Gold Court Slippers', 'feet', 'xanadu',
                                    boots(gid_f, sole_p, cuff_p, top=0.22, ease_top=0.024)))
    return entries


# ===============================================================================================================
# 7. ASKARI: Dzong Citadel Guard & Askari Mirror-Infantry (`xan_m/f_askari_*`)
# ===============================================================================================================
def _build_askari_for_sex(sex, body_id):
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    KNEE = core.KNEE
    a, b, up, bk, left = head_frame()
    entries = []

    # --- 1. HEAD: Gold-Damascened Kulah-Khud Spired Helm & Nasal Bar (`xan_m/f_askari_helm`) ---
    gid_h = f'xan_{sex}_askari_helm'
    parts_h = []
    bowl_paint = P('steel', 0.03, [
        B('bottom', 0.0, 0.018, 'fret', 'gold', 'steel', 0.035),
        B('top', 0.0, 0.024, 'solid', 'gold'),
    ], [
        PN(0.0, 1.0, 'chahar_aina', 'gold', 'steel', 0.08),
    ], fabric='metal.iron')
    parts_h.append(head_rings(gid_h + '_bowl', 0.56, 1.0, 0.016, bowl_paint, n=36, rows=7, apex=True))

    rim_paint = P('gold', 0.02, [
        B('top', 0.0, 0.008, 'solid', 'holyred'),
        B('bottom', 0.0, 0.008, 'solid', 'steel'),
    ], fabric='metal.gold')
    parts_h.append(crown_band(gid_h + '_rim', rim_paint, f0=0.52, f1=0.66, ease=0.019, flare=0.004, n=36))

    c_brow = a + (b - a) * 0.58
    h_brow = first_hit(c_brow, -bk) or 0.102
    nasal_br = c_brow - bk * (h_brow + 0.018)
    nasal_top = c_brow - bk * (h_brow + 0.024) + up * 0.028
    nasal_bot = c_brow - bk * (h_brow + 0.026) - up * 0.046
    parts_h.append(blob(gid_h + '_nasal_clamp', nasal_br + up * 0.004, (0.028, 0.016, 0.020),
                        P('gold', 0.02, fabric='metal.gold'), n=10, rows=4, out=-bk, rigid_joint='Head'))
    parts_h.append(tube(gid_h + '_nasal_bar', [nasal_top, nasal_bot], 0.008,
                        P('gold', 0.02, [B('top', 0.0, 0.018, 'solid', 'holyred')], fabric='metal.gold'),
                        n=10, rigid_joint='Head'))

    c_apex_ray = a + (b - a) * 0.85
    h_apex = first_hit(c_apex_ray, up)
    apex_surf = (c_apex_ray + up * (h_apex + 0.015)) if h_apex is not None else (a + (b - a) * 1.0 + up * 0.012)
    parts_h.append(rosette(gid_h + '_spike_base', apex_surf, up, -bk, 0.028,
                           P('gold', 0.02, fabric='metal.gold'), n=12, thick=0.010, rigid_joint='Head'))
    parts_h.append(horn(gid_h + '_spike',
                        [apex_surf - up * 0.010, apex_surf + up * 0.100],
                        0.020, 0.003,
                        P('gold', 0.02, [B('bottom', 0.0, 0.025, 'solid', 'holyred')], fabric='metal.gold'),
                        n=12, rows=6, rigid_joint='Head'))
    c_sock = a + (b - a) * 0.68
    for s_tag, s_sign, col_plume in (('L', 1.0, 'saffron'), ('R', -1.0, 'holyred')):
        d_sock = -bk * 0.82 + left * (s_sign * 0.50) + up * 0.26
        d_sock /= np.linalg.norm(d_sock)
        h_sock = first_hit(c_sock, d_sock) or 0.096
        p_bowl = c_sock + d_sock * (h_sock + 0.015)
        parts_h.append(rosette(f'{gid_h}_plume_socket_{s_tag}', p_bowl, d_sock, up, 0.020,
                               P('gold', 0.02, fabric='metal.gold'), n=10, thick=0.010, rigid_joint='Head'))
        d_pl = up * 0.84 + left * (s_sign * 0.34) + bk * 0.18
        d_pl /= np.linalg.norm(d_pl)
        p_pl0 = p_bowl - d_sock * 0.008
        p_pl1 = p_bowl + d_pl * 0.048 + d_sock * 0.010
        p_pl2 = p_bowl + d_pl * 0.098 + bk * 0.018
        parts_h.append(horn(f'{gid_h}_plume_{s_tag}',
                            [p_pl0, p_pl1, p_pl2],
                            0.016, 0.005,
                            P(col_plume, 0.03, [B('bottom', 0.0, 0.022, 'solid', 'gold')], fabric='cloth.silk'),
                            n=10, rows=6, rigid_joint='Head'))

    av_paint = P('steel', 0.04, [
        B('bottom', 0.0, 0.018, 'solid', 'holyred'),
    ], [
        PN(0.0, 1.0, 'chahar_aina', 'gold', 'steel', 0.055),
    ], fabric='metal.iron')
    angs_av = np.linspace(-0.62 * math.pi, 0.62 * math.pi, 26)
    Av_rows = []
    for k, f_z in enumerate(np.linspace(0.50, 0.05, 6)):
        c_row = a + (b - a) * f_z
        flare_r = 0.016 + 0.024 * (k / 5.0)
        Av_rows.append(ring_points(c_row, bk, left, angs_av, flare_r, rmin=0.055))
    parts_h.append(Part(gid_h + '_aventail', np.array(Av_rows), False, ['body'] * len(Av_rows), av_paint, rigid_joint='Head'))
    entries.append(assemble_garment(gid_h, 'Askari Gold-Damascened Kulah-Khud Helm & Aventail', 'head', 'xanadu', parts_h,
                                    covers_hair=True, covers_face=False))

    # --- 2. TORSO: Single-Wall Collar-Yoked Chahar-Aina Cuirass over Crimson Alkhalig Skirt (`xan_m/f_askari_cuirass`) ---
    gid_t = f'xan_{sex}_askari_cuirass'
    parts_t = []
    cuirass_yoke_paint = P('steel', 0.03, [
        B('top', 0.0, 0.024, 'solid', 'gold'),
        B('top', 0.024, 0.088, 'diamond_quilt', 'holyred', 'omaroon', 0.12),
        B('top', 0.088, 0.102, 'solid', 'gold'),
        B('bottom', 0.0, 0.016, 'solid', 'gold'),
    ], [
        PN(0.0, 1.0, 'chahar_aina', 'gold', 'steel', 0.18),
    ], fabric='metal.iron')
    cuirass_vest = torso_tube(gid_t + '_cuirass_vest', TOP, WAIST - 0.012, 0.024, cuirass_yoke_paint,
                              n=44, rows=14, hull_from=CHEST + 0.02)

    alkhalig_paint = P('holyred', 0.05, [
        B('bottom', 0.0, 0.028, 'solid', 'gold'),
        B('bottom', 0.028, 0.085, 'fret', 'gold', 'mongolblue', 0.045),
    ], [
        PN(0.0, 1.0, 'diamond_quilt', 'holyred', 'omaroon', 0.16),
    ], fabric='cloth.quilted.diamond')
    alkhalig_skirt = torso_tube(gid_t + '_alkhalig_skirt', WAIST + 0.022, KNEE + 0.02, 0.017, alkhalig_paint,
                                n=44, rows=15, hang_from=WAIST - 0.02, flare=0.14,
                                group_below=CROTCH + 0.02, hull_from=WAIST + 0.02)

    sl_paint = P('holyred', 0.05, [
        B('bottom', 0.0, 0.15, 'chahar_aina', 'gold', 'steel', 0.045),
        B('bottom', 0.15, 0.17, 'solid', 'gold'),
    ], fabric='cloth.quilted.diamond')
    sl_askari = sleeves(gid_t, 'wrist', 0.017, sl_paint, ease_end=0.025, rows=10)
    _pre_tuck_and_expand_coat(cuirass_vest, sl_askari)

    parts_t.append(cuirass_vest)
    parts_t.append(alkhalig_skirt)
    parts_t.append(stand_collar(gid_t, P('holyred', 0.04, [B('top', 0.0, 0.012, 'solid', 'gold')], fabric='cloth.quilted.diamond'), high=0.032))

    p_boss = _host_anchor(cuirass_vest, chest_front(CHEST - 0.040, 0.032, x=0.0)) + FRONT * 0.006
    boss_pt = rosette(gid_t + '_wheel_boss', p_boss, FRONT, np.array([1.0, 0.0, 0.0]), 0.040,
                      P('gold', 0.02, [B('bottom', 0.0, 0.010, 'solid', 'holyred')], fabric='metal.gold'),
                      n=8, thick=0.011, rigid_joint='Spine2')
    boss_pt.no_conform = True
    parts_t.append(boss_pt)

    pauld_paint = P('steel', 0.03, [
        B('bottom', 0.0, 0.022, 'dentils', 'gold', 'holyred', 0.03),
        B('top', 0.0, 0.015, 'solid', 'gold'),
    ], [
        PN(0.0, 1.0, 'chahar_aina', 'gold', 'steel', 0.065),
    ], fabric='metal.iron')
    parts_t.append(pauldron(gid_t + '_pauld_L', L, pauld_paint, reach=0.36, ease=0.025, flare_end=0.98))
    parts_t.append(pauldron(gid_t + '_pauld_R', R, pauld_paint, reach=0.36, ease=0.025, flare_end=0.98))

    parts_t.append(_proud_belt(gid_t + '_sash', WAIST - 0.042, WAIST + 0.042,
                               P('saffron', 0.04, [B('top', 0.0, 0.010, 'solid', 'mongolblue'),
                                                   B('bottom', 0.0, 0.010, 'solid', 'mongolblue')], fabric=WOOL),
                               [cuirass_vest, alkhalig_skirt]))

    parts_t += sl_askari
    entries.append(assemble_garment(gid_t, 'Askari Gold-Damascened Chahar-Aina Cuirass & Crimson Alkhalig', 'torso', 'xanadu', parts_t))

    # --- 3. LEGS: Lapis Military Shalwar Breeches (`xan_m/f_askari_trousers`) ---
    gid_l = f'xan_{sex}_askari_trousers'
    trou_paint = P('mongolblue', 0.05, [
        B('bottom', 0.0, 0.03, 'solid', 'gold'),
    ], fabric=WOOL)
    entries.append(assemble_garment(gid_l, 'Askari Lapis Military Breeches', 'legs', 'xanadu',
                                    trousers(gid_l, trou_paint, ease=0.013, ease_end=0.015), legged=True))

    # --- 4. FEET: Gilded Steel & Crimson Felt Dzong Greaves (`xan_m/f_askari_greaves`) ---
    gid_f = f'xan_{sex}_askari_greaves'
    sole_p = P('soot', 0.08, [B('bottom', 0.0, 0.015, 'solid', 'gold')])
    cuff_p = P('steel', 0.03, [
        B('top', 0.0, 0.045, 'stripes', 'gold', 'holyred', 0.018),
        B('bottom', 0.0, 0.030, 'solid', 'holyred'),
    ], [
        PN(0.25, 0.75, 'chahar_aina', 'gold', 'steel', 0.05),
    ], fabric='metal.iron')
    entries.append(assemble_garment(gid_f, 'Askari Gilded Steel & Crimson Felt Greaves', 'feet', 'xanadu',
                                    boots(gid_f, sole_p, cuff_p, top=0.65, ease_top=0.034)))
    return entries


# ===============================================================================================================
# 8. ICEWARDEN: Warden of the Caves of Ice & High-Pass Stalker-Hunter (`xan_m/f_icewarden_*`)
# ===============================================================================================================
def _build_icewarden_for_sex(sex, body_id):
    set_body(body_id)
    TOP = core.TOP
    CHEST = core.CHEST
    WAIST = core.WAIST
    CROTCH = core.CROTCH
    KNEE = core.KNEE
    a, b, up, bk, left = head_frame()
    entries = []

    # --- 1. HEAD: Himalayan Fur-Eared Helm & Glacier-Gem Brow (`xan_m/f_icewarden_hat`) ---
    gid_h = f'xan_{sex}_icewarden_hat'
    parts_h = []
    helm_paint = P('darkfur', 0.09, [
        B('bottom', 0.0, 0.022, 'solid', 'fur'),
        B('top', 0.0, 0.035, 'diamonds', 'gold', 'turq', 0.035),
    ], fabric='fur.yak')
    dome_pt = _open_brow_kulah(gid_h + '_dome', helm_paint, f_brow=0.59, f_low=0.14, high=1.12, ease=0.019)
    parts_h.append(dome_pt)

    flap_paint = P('fur', 0.09, [
        B('top', 0.0, 0.010, 'solid', 'gold'),
        B('bottom', 0.0, 0.012, 'solid', 'turq'),
    ], fabric='fur.yak')
    flaps_pt = crown_band(gid_h + '_fur_flaps', flap_paint, f0=0.57, f1=0.78, ease=0.024, flare=0.010, rows=6, n=38)
    parts_h.append(flaps_pt)

    visor_c = _host_anchor(flaps_pt, a + (b - a) * 0.63 - bk * 0.12) - bk * 0.006
    parts_h.append(rosette(gid_h + '_ice_gem', visor_c, -bk, up, 0.024,
                           P('godteal', 0.02, [B('bottom', 0.0, 0.008, 'solid', 'gold')], fabric='metal.gold'),
                           n=8, thick=0.010, rigid_joint='Head'))
    entries.append(assemble_garment(gid_h, 'Caves-of-Ice Fur-Eared Helm & Glacier-Gem Brow', 'head', 'xanadu', parts_h,
                                    covers_hair=True, covers_face=False))

    # --- 2. TORSO: Caves-of-Ice Fur-Lined Lamellar Coat & Glacier-Crystal Harness (`xan_m/f_icewarden_coat`) ---
    gid_t = f'xan_{sex}_icewarden_coat'
    parts_t = []
    coat_paint = P('turq', 0.05, [
        B('top', 0.0, 0.035, 'solid', 'darkfur'),
        B('bottom', 0.0, 0.040, 'solid', 'darkfur'),
        B('bottom', 0.040, 0.095, 'cholet_pangden', 'gold', 'cream', 0.05),
    ], [
        PN(0.0, 0.36, 'diamond_quilt', 'cream', 'turq', 0.18),
        PN(0.64, 1.0, 'diamond_quilt', 'cream', 'turq', 0.18),
        PN(0.36, 0.64, 'stripes', 'turq', 'cream', 0.05),
        PN(0.36, 0.64, 'bone_lamellar', 'gold', 'omaroon', 0.16, down=0.52),
    ], fabric=WOOL)
    coat_pt = torso_tube(gid_t + '_coat', TOP, KNEE + 0.03, 0.018, coat_paint,
                         n=46, rows=20, hang_from=WAIST - 0.02, flare=0.14,
                         group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    sl_paint = P('turq', 0.05, [
        B('bottom', 0.0, 0.055, 'solid', 'darkfur'),
        B('bottom', 0.055, 0.080, 'solid', 'gold'),
    ], fabric=WOOL)
    sl_ice = sleeves(gid_t, 'wrist', 0.018, sl_paint, ease_end=0.028, rows=9)
    _pre_tuck_and_expand_coat(coat_pt, sl_ice)
    parts_t.append(coat_pt)

    yak_paint = P('darkfur', 0.10, [
        B('bottom', 0.0, 0.020, 'solid', 'fur'),
    ], [
        PN(0.0, 1.0, 'fluted', 'darkfur', 'fur', 0.12),
    ], fabric='fur.yak')
    parts_t.append(collar_disc(gid_t + '_fur_mantle', 0.082, yak_paint, drop=0.064, scallop=0.05, ease=0.020, rows=6))
    parts_t.append(pauldron(gid_t + '_fur_sh_L', L, yak_paint, reach=0.35, ease=0.024, flare_end=0.96))
    parts_t.append(pauldron(gid_t + '_fur_sh_R', R, yak_paint, reach=0.35, ease=0.024, flare_end=0.96))

    p_crys = chest_front(CHEST - 0.01, 0.024, x=0.0)
    parts_t.append(rosette(gid_t + '_stalker_bezel', p_crys, FRONT, np.array([1.0, 0.0, 0.0]), 0.036,
                           P('gold', 0.02, [B('bottom', 0.0, 0.010, 'solid', 'steel')], fabric='metal.gold'),
                           n=8, thick=0.009, rigid_joint='Spine2'))
    parts_t.append(blob(gid_t + '_ice_crystal', p_crys + FRONT * 0.009, (0.038, 0.022, 0.052),
                        P('cybercyan', 0.02, [B('top', 0.0, 0.008, 'solid', 'white')]),
                        n=10, rows=5, out=FRONT, rigid_joint='Spine2'))

    pb_parts = pouch_belt(gid_t + '_belt',
                          P('leather', 0.06, [B('top', 0.0, 0.008, 'solid', 'gold'),
                                              B('bottom', 0.0, 0.008, 'solid', 'gold')]),
                          P('yakbrown', 0.06, [B('top', 0.0, 0.015, 'solid', 'turq')]),
                          ease=0.022)
    pb_parts[0] = _proud_belt(gid_t + '_belt', WAIST - 0.045, WAIST + 0.025,
                              P('leather', 0.06, [B('top', 0.0, 0.008, 'solid', 'gold'),
                                                  B('bottom', 0.0, 0.008, 'solid', 'gold')]),
                              [coat_pt])
    parts_t += pb_parts

    parts_t += sl_ice
    entries.append(assemble_garment(gid_t, 'Caves-of-Ice Fur-Lined Lamellar Coat & Glacier-Crystal Talisman', 'torso', 'xanadu', parts_t))

    # --- 3. BACK: High-Pass Gilded Dhal Buckler, Quiver & Ice-Axe Pack (`xan_m/f_icewarden_pack`) ---
    gid_b = f'xan_{sex}_icewarden_pack'
    parts_b = []
    d_bk = np.array([0.0, 1.0, 0.0])
    p_bk = surface_out(spine_at(CHEST + 0.01), d_bk, 0.052, bvh=core.BVH_T)
    sh_c = p_bk + np.array([0.0, 0.016, 0.0])
    dhal_paint = P('omaroon', 0.03, [
        B('bottom', 0.0, 0.022, 'solid', 'gold'),
    ], [
        PN(0.0, 1.0, 'xanadu_sun_wheel', 'gold', 'omaroon', 0.18),
    ], fabric='metal.gold')
    parts_b.append(rosette(gid_b + '_dhal_shield', sh_c, d_bk, np.array([1.0, 0.0, 0.0]),
                           0.185, dhal_paint, n=24, thick=0.020, rigid_joint='Spine2'))
    parts_b.append(tube(gid_b + '_quiver',
                        [sh_c + np.array([-0.08, 0.020, -0.14]), sh_c + np.array([0.11, 0.020, 0.18])],
                        0.030,
                        P('leather', 0.06, [B('top', 0.0, 0.025, 'solid', 'gold'),
                                            B('bottom', 0.0, 0.025, 'solid', 'turq')]),
                        n=12, rigid_joint='Spine2'))
    parts_b.extend(_dorsal_pad(gid_b, P('leather', 0.05, [B('top', 0.0, 0.008, 'solid', 'gold')], fabric='leather.polished'),
                               clearance=0.045))
    _mark_pack_no_conform(parts_b)
    entries.append(assemble_garment(gid_b, 'High-Pass Gilded Dhal Shield & Quiver Pack', 'back', 'xanadu', parts_b))

    # --- 4. LEGS: Quilted Yak-Wool Mountain Trousers (`xan_m/f_icewarden_trousers`) ---
    gid_l = f'xan_{sex}_icewarden_trousers'
    trou_paint = P('yakbrown', 0.06, [
        B('bottom', 0.0, 0.035, 'cholet_pangden', 'turq', 'gold', 0.025),
    ], fabric=WOOL)
    entries.append(assemble_garment(gid_l, 'Caves-of-Ice Quilted Mountain Trousers', 'legs', 'xanadu',
                                    trousers(gid_l, trou_paint, ease=0.015, ease_end=0.018), legged=True))

    # --- 5. FEET: Yak-Fur & Brass-Cramponed Mountain Boots (`xan_m/f_icewarden_boots`) ---
    gid_f = f'xan_{sex}_icewarden_boots'
    sole_p = P('gold', 0.04, [B('bottom', 0.0, 0.018, 'solid', 'steel')], fabric='metal.gold')
    cuff_p = P('pomegranate', 0.05, [
        B('top', 0.0, 0.055, 'solid', 'darkfur'),
        B('bottom', 0.0, 0.025, 'diamonds', 'gold', 'turq', 0.025),
    ], fabric=WOOL)
    entries.append(assemble_garment(gid_f, 'Caves-of-Ice Yak-Fur & Cramponed Boots', 'feet', 'xanadu',
                                    boots(gid_f, sole_p, cuff_p, top=0.58, ease_top=0.038)))
    return entries


# ===============================================================================================================
# PUBLIC ENTRY POINT & STANDALONE MANIFEST COMPILER
# ===============================================================================================================
def build_xanadu_kit():
    from garments.cultures.xanadu_prismarchy import build_xanadu_prismarchy_kit
    from garments.cultures.xanadu_society import build_xanadu_society_kit
    entries = []
    entries.extend(_build_town_caps())
    for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
        entries.extend(_build_town_and_rich_for_sex(sex, body_id))
        entries.extend(_build_guild_for_sex(sex, body_id))
        entries.extend(_build_magnate_for_sex(sex, body_id))
        entries.extend(_build_priest_for_sex(sex, body_id))
        entries.extend(_build_pleasure_for_sex(sex, body_id))
        entries.extend(_build_vizier_for_sex(sex, body_id))
        entries.extend(_build_askari_for_sex(sex, body_id))
        entries.extend(_build_icewarden_for_sex(sex, body_id))
    entries.extend(build_xanadu_prismarchy_kit())
    entries.extend(build_xanadu_society_kit())
    return entries


def main():
    t0 = time.perf_counter()
    kit_entries = build_xanadu_kit()
    manifest_path = CULTURES_DIR / 'xanadu_manifest.json'
    manifest_path.write_text(json.dumps({
        'culture': 'xanadu',
        'kit_entries': kit_entries,
    }, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = sum(1 for e in kit_entries if e.get('_body') == 'mpfb_male')
    n_f = sum(1 for e in kit_entries if e.get('_body') == 'mpfb_female')
    print(f'Successfully built {len(kit_entries)} Xanadu pieces ({n_m} male, {n_f} female) across 26 tiers in {dt:.2f}s.')


if __name__ == '__main__':
    main()
