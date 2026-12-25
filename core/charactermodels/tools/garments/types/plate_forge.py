"""High-Craft Forged Plate, Segmentata, Musculata, Pteruges & Sabaton Primitives (`plate_forge.py`).

Designed for museum-grade 3D plate & laminar armor across both `mpfb_male` and `mpfb_female`:
1. `solidify_plate_grid`: Converts any `(R, C, 3)` open curved plate sheet into a watertight
   double-sided `closed=True` solid forged plate (`~4.2 mm` wall thickness) with rolled/roped
   bevel rims so zero armor parts ever read as paper-thin 2D sheets.
2. `forged_cuirass`: Monobloc forged steel/bronze/hex-ceramic breastplate & backplate that
   **bridges smoothly across the female sternum cleavage valley** (eliminating cloth-like
   "spandex boob-plate" cave-in), with roped collar & armscye turnovers, optional overlapping
   2-piece Gothic/Byzantine **plackart** with 3D rivet bosses, or true 3D stepped
   **lorica segmentata** girth hoops + hinged lobate clavicle shoulder-guards & brass buckles,
   or faceted **uruk_slab** / **ancient_hex** / **musculata** relief.
3. `forged_gorget`: Beveled articulated steel throat & clavicle gorget (`role='band'`, clamped
   medial to acromion, conformed `+9.8 mm` proud over pre-expanded cuirass) — zero `Idle`
   clavicle-dive or `Spine2` shear.
4. `forged_pauldrons`: Solid-thickness multi-lame cascading shoulder cops + solid double-sided
   neck-deflecting *haute-piece* passguards + optional armpit *besagew* rondels, or 6-lame
   Roman *manica* shoulder-to-elbow lames.
5. `forged_vambraces` & `forged_gauntlets`: Tapered sleeve-clearing enclosed forearm cannons
   (`~16.0 mm` off wrist skin, `< 18 mm` gate), solid double-sided heart-shaped winged elbow
   *couters*, and articulated metacarpal plate gauntlets with knuckle gadlings.
6. `forged_pteruges_skirt` & `forged_tassets`: Sculpted 3D overlapping scalloped *pteruges*
   straps (`5.5 mm` relief channels + embossed stud ridges + *cingulum* groin *baltea* apron)
   paired with solid double-sided `UpLeg`-weighted multi-lame fluted thigh *tassets*.
7. `forged_greaves_and_sabatons`: Sharp anterior-keel anatomical shin *ocreae* / greaves,
   solid double-sided winged knee *poleyns*, and laminated articulated steel *sabatons* (`Gate 7`
   & `Gate 7B` compliant).
8. `forged_imperial_galea` & `forged_visored_helm`: Full-occiput (`f_low=-0.09..-0.10`) Roman,
   Attic-Byzantine, Morion, Kettle-Sallet, Brutalist Siege, and Barbute/Armet helmets with
   solid double-sided hinged *bucculae* cheek-plates, solid articulated lobster-tail neck
   flanges, scrolled brow peaks, and nose-safe (`0.035 < h_hit < 0.185`, `+15 mm` nose clearance)
   sculpted visors / Sol Invictus masks.
"""
import math
import numpy as np
from scipy.spatial import cKDTree

from .. import core
from ..core import (
    Part, J, L, R, spine_at, first_hit, frame, head_frame, ring_points, surface_out,
)
from .torso import torso_tube, collar_disc, stand_collar
from .limbs import limb_tube, trousers, full_gloves
from .footwear import boots
from .headgear import crown_band, brim, crest, fan
from .accoutrements import blob, rosette, tube


def ensure_armor_metal(paint, fallback='metal.steel'):
    """Ensure armor paint carries a metallic/armor fabric tag so PBR metallicRoughness + normal maps emit."""
    if not isinstance(paint, dict):
        return paint
    p = dict(paint)
    fab = (p.get('fabric') or '').lower()
    if not fab.startswith(('metal.', 'armor.', 'shell.nacre', 'glass.')):
        p['fabric'] = fallback
    return p


def _dense_pts(parts_list):
    chunks = []
    for pt in (parts_list or []):
        if pt is None or getattr(pt, 'P', None) is None or pt.P.ndim != 3:
            continue
        P0 = pt.P
        P_w = np.concatenate([P0, P0[:, :1]], axis=1) if pt.closed else P0
        chunks.append(P0.reshape(-1, 3))
        if P_w.shape[1] >= 2:
            chunks.append((0.5 * (P_w[:, :-1] + P_w[:, 1:])).reshape(-1, 3))
        if P_w.shape[0] >= 2:
            for ur in (0.33, 0.67):
                Pr = (1.0 - ur) * P_w[:-1] + ur * P_w[1:]
                chunks.append(Pr[:, :-1].reshape(-1, 3) if pt.closed else Pr.reshape(-1, 3))
    return np.vstack(chunks) if chunks else None


def is_ring_grid(Q):
    """True for a grid whose columns go once round without the first being repeated at the end, as
    `np.linspace(0, TAU, n, endpoint=False)` makes them: where the rows are widest, the last column stands no
    farther from the first than the columns stand from one another. Fewer than eight columns say nothing (a
    short, strongly curved plate has its two edges a step or two apart as well)."""
    Q = np.asarray(Q, dtype=np.float64)
    if Q.ndim != 3 or Q.shape[1] < 8:
        return False
    steps = np.linalg.norm(np.diff(Q, axis=1), axis=2)
    r = int(np.argmax(steps.sum(axis=1)))
    step = float(np.median(steps[r]))
    return 0.25 * step < float(np.linalg.norm(Q[r, 0] - Q[r, -1])) <= 1.5 * step


def solidify_plate_grid(name, Q_outer, paint, ref_origin=None, thick=0.0042, rim_lip=0.0018,
                        rigid_joint=None, role=None, side=None, no_conform=False, ring=None):
    """Turn an open `(R, C, 3)` curved plate grid into a closed `(R, 2*C, 3)` solid forged metal plate
    with outward rolled rim turnovers and rounded selvedge edges.

    A grid that goes all the way round (a hat's cone, a brim, a crown: `is_ring_grid`; `ring` says it outright) is
    closed on itself: as a plate it had two edges a column apart, and every straw hat a slice missing (the owner,
    2026-12-25). Its first column is repeated at the end, so its solid is `(R, 2*(C+1), 3)`, laid out as a plate's
    is (the outer face, then the inner one back), and the two columns at the join share their normals (`col_weld`,
    garments/core.py). Its faces meet along the hem and the top, with no open rim between them."""
    Q = np.asarray(Q_outer, dtype=np.float64)
    if ring is None:
        ring = is_ring_grid(Q)
    if ring:
        Q = np.concatenate([Q, Q[:, :1]], axis=1)
    R_cnt, C_cnt = Q.shape[:2]
    if C_cnt < 2 or R_cnt < 2:
        pt = Part(name, Q, False, ['body'] * R_cnt, paint, rigid_joint=rigid_joint, role=role, side=side)
        pt.no_conform = no_conform
        return pt

    ref = np.asarray(ref_origin, dtype=np.float64) if ref_origin is not None else Q.mean(axis=(0, 1))
    # Compute smooth per-vertex outward unit normals oriented away from `ref`
    N = np.zeros_like(Q)
    for r in range(R_cnt):
        r0 = max(0, r - 1)
        r1 = min(R_cnt - 1, r + 1)
        dr_v = Q[r1] - Q[r0]
        for c in range(C_cnt):
            if ring:      # (the last column is the first again)
                c0, c1 = (c - 1) % (C_cnt - 1), (c + 1) % (C_cnt - 1)
            else:
                c0 = max(0, c - 1)
                c1 = min(C_cnt - 1, c + 1)
            dc_v = Q[r, c1] - Q[r, c0]
            nrm = np.cross(dc_v, dr_v[c])
            nl = float(np.linalg.norm(nrm))
            out_fb = Q[r, c] - ref
            ol = float(np.linalg.norm(out_fb))
            out_fb = out_fb / max(ol, 1e-6) if ol > 1e-6 else np.array([0.0, -1.0, 0.0])
            if nl < 1e-8:
                nrm = out_fb
            else:
                nrm = nrm / nl
                if float(np.dot(nrm, out_fb)) < 0.0:
                    nrm = -nrm
            N[r, c] = nrm

    Q_solid = np.zeros((R_cnt, 2 * C_cnt, 3), dtype=np.float64)
    for r in range(R_cnt):
        is_r_rim = (r == 0 or r == R_cnt - 1)
        r_pinch = 0.72 if is_r_rim else 1.0
        for c in range(C_cnt):
            u_c = 0.0 if ring else (c / float(max(C_cnt - 1, 1))) - 0.5
            is_c_rim = not ring and (c == 0 or c == C_cnt - 1)
            lip = rim_lip if (is_r_rim or is_c_rim) else 0.0
            edge_round = math.sqrt(max(0.10, 1.0 - (1.92 * u_c) ** 2))
            p_base = Q[r, c]
            n_v = N[r, c]
            # Outer forged face (+lip at rolled borders)
            Q_solid[r, c] = p_base + n_v * (lip + 0.0006 * edge_round)
            # Inner backing face (-thick, tapering slightly at borders for crisp beveled rim)
            Q_solid[r, 2 * C_cnt - 1 - c] = p_base - n_v * (thick * r_pinch * (0.45 + 0.55 * edge_round))
            if ring and is_r_rim:
                Q_solid[r, 2 * C_cnt - 1 - c] = Q_solid[r, c]

    pt = Part(name, Q_solid, True, ['body'] * R_cnt, ensure_armor_metal(paint),
              rigid_joint=rigid_joint, role=role, side=side)
    pt.no_conform = no_conform
    if ring:
        pt.col_weld = {C_cnt - 1: 0, C_cnt: 2 * C_cnt - 1}
    return pt


def cone_hat_grid(bowl, y0, z_rim, r_hat, cols=36, rows=7, power=0.92, stretch=1.03, thick=0.0042, air=0.002, z_tip=None):
    """The grid of a conical hat (kasa, pandan hat) worn over a cowl, for `solidify_plate_grid`: a ring grid, closed at the tip.

    Its tip stands as low as it can with the whole cone clear of the cowl. A tip a finger over the skull's zenith was not enough: the skull is
    round there and the cone straight, and the cowl came through it as a patch beside the tip (2026-12-25). `z_tip` asks for a higher one."""
    tip = 0.0008      # (a ring of 6 mm left a hole one could see through)
    P = np.asarray(bowl.P, dtype=np.float64).reshape(-1, 3)
    v = np.clip((np.hypot(P[:, 0], (P[:, 1] - y0) / stretch) - tip) / r_hat, 0.0, 1.0) ** (1.0 / power)
    k = v < 0.85
    wall = thick * math.hypot(1.0, max(0.0, float(P[:, 2].max()) - z_rim) / r_hat)
    z0 = float(((P[k, 2] + wall + air - z_rim * v[k]) / (1.0 - v[k])).max())
    if z_tip is not None:
        z0 = max(z0, float(z_tip))
    vf = np.linspace(0.0, 1.0, rows)[:, None]
    an = np.linspace(0.0, 2.0 * math.pi, cols, endpoint=False)[None, :]
    rad = tip + r_hat * vf ** power
    return np.stack([rad * np.cos(an), y0 + rad * np.sin(an) * stretch, np.broadcast_to(z0 * (1.0 - vf) + z_rim * vf, (rows, cols))], axis=-1)


def forged_cuirass(gid, plate_paint, trim_paint=None, style='musculata',
                   z_top=None, z_bot=None, ease=0.023, keel=0.017,
                   plackart=False, rivets=True, n=52, rows=24):
    """Monobloc forged breastplate & backplate (`faulds=0` single-wall trunk for zero `Rule A` bleed)
    with female sternum-cleavage bridging, roped collar/waist turnovers, and optional 3D overlapping
    Gothic/Imperial plackart or stepped *lorica segmentata* hoops & buckles.

    Returns `(cuirass_trunk_part, extra_overlay_parts_fn)` where `extra_overlay_parts_fn(expanded_cuirass)`
    builds conformed plackart / segmentata chest-buckles / rivets *after* `_pre_expand_trunk_for_sleeves`!
    """
    p_mat = ensure_armor_metal(plate_paint, 'metal.steel')
    t_mat = ensure_armor_metal(trim_paint if trim_paint is not None else plate_paint, 'metal.bronze')
    zt = float(z_top) if z_top is not None else (core.TOP - 0.004)
    zb = float(z_bot) if z_bot is not None else (core.WAIST - 0.048)

    cuirass = torso_tube(f'{gid}_cuirass', zt, zb, ease, p_mat, n=n, rows=rows, iters=2)
    P_grid = cuirass.P.copy()
    R_cnt, C_cnt = P_grid.shape[:2]
    angles = np.linspace(0.0, 2.0 * math.pi, C_cnt, endpoint=False)
    # In torso_tube: an=0 is +Y (back), an=pi is -Y (front), an=pi/2 is +X (left), an=3pi/2 is -X (right)
    cos_a = np.cos(angles)
    sin_a = np.sin(angles)
    front_w = np.clip(-cos_a, 0.0, 1.0)
    back_w = np.clip(cos_a, 0.0, 1.0)

    z_rows = np.array([float(P_grid[r, :, 2].mean()) for r in range(R_cnt)])
    z_span = max(0.08, zt - zb)

    for r in range(R_cnt):
        u = float(np.clip((zt - z_rows[r]) / z_span, 0.0, 1.0))  # 0 at collar, 1 at waist
        c2 = spine_at(z_rows[r])[:2]
        d_xy = P_grid[r, :, :2] - c2
        rad = np.linalg.norm(d_xy, axis=1)
        u_dir = d_xy / np.maximum(rad[:, None], 1e-6)

        # A. Bridge across midline sternum valley (crucial on mpfb_female so metal never caves between breasts!)
        # Find peak anterior (-Y) projection across lateral pectoral columns (|sin_a| in 0.18..0.52, cos_a < -0.65)
        pec_mask = (cos_a < -0.68) & (np.abs(sin_a) >= 0.16) & (np.abs(sin_a) <= 0.54)
        if pec_mask.any() and 0.08 <= u <= 0.68:
            y_front_pec = float(np.percentile(P_grid[r, pec_mask, 1], 15))  # most anterior (-Y)
            stern_mask = cos_a < -0.80
            for ci in np.nonzero(stern_mask)[0]:
                # Smooth monobloc dome bridging across sternum with slight medial keel forward of bust plane
                bridge_w = ((float(-cos_a[ci]) - 0.80) / 0.20) ** 1.35
                y_target = y_front_pec - 0.004 * bridge_w
                if P_grid[r, ci, 1] > y_target:
                    P_grid[r, ci, 1] = (1.0 - 0.88 * bridge_w) * P_grid[r, ci, 1] + (0.88 * bridge_w) * y_target
            d_xy = P_grid[r, :, :2] - c2
            rad = np.linalg.norm(d_xy, axis=1)
            u_dir = d_xy / np.maximum(rad[:, None], 1e-6)

        # B. Forged anatomical cuirass silhouette: globose chest dome, wasp-waist pinch, flared lower flange
        rib_dome = math.sin(min(1.0, u / 0.70) * math.pi) if u < 0.70 else 0.0
        waist_pinch = math.exp(-((u - 0.84) / 0.12) ** 2)
        hip_flare = max(0.0, (u - 0.85) / 0.15) ** 1.35
        dr = (0.011 * rib_dome - 0.0035 * waist_pinch + 0.0085 * hip_flare) * np.ones(C_cnt)

        front_keel = np.power(front_w, 4.2)
        back_keel = np.power(back_w, 4.5)
        keel_env = math.sin(min(1.0, max(0.0, (u - 0.05) / 0.86)) * math.pi)

        if style == 'segmentata':
            # 7 crisp downward-cascading Roman steel girth hoops (`lorica segmentata`) with beveled step ledges
            hoop_f = (u * 7.0)
            hoop_phase = hoop_f % 1.0
            step = 0.0082 * (hoop_phase ** 0.75) - (0.0025 if hoop_phase < 0.12 else 0.0)
            dr += step + 0.006 * keel_env * front_keel + 0.005 * keel_env * back_keel
        elif style == 'musculata':
            # Classical sculpted pectoral shelves, costal rib-arch ridge, and 3-tier linea alba relief
            pec_u = math.exp(-((u - 0.33) / 0.12) ** 2)
            pec_under = -0.0045 * math.exp(-((u - 0.45) / 0.035) ** 2) * np.clip(-cos_a - 0.35, 0.0, 1.0)
            pec_lat = np.exp(-((np.abs(sin_a) - 0.38) / 0.22) ** 2) * front_w
            linea_alba = -0.0032 * np.exp(-((sin_a) / 0.065) ** 2) * front_w * (1.0 if 0.20 < u < 0.82 else 0.0)
            ab_u = math.exp(-((u - 0.66) / 0.16) ** 2)
            ab_pads = (0.5 + 0.5 * math.cos((u - 0.50) * 28.0)) * np.exp(-((np.abs(sin_a) - 0.20) / 0.14) ** 2) * front_w
            dr += 0.014 * pec_u * pec_lat + pec_under + linea_alba + 0.0065 * ab_u * ab_pads + 0.006 * keel_env * back_keel
        elif style == 'talia_plate':
            # High-status Talia Gothic/Byzantine globose peascod breastplate with radiating flutes & sharp medial keel
            peascod = math.sin(min(1.0, max(0.0, (u - 0.12) / 0.78)) * math.pi) ** 0.85
            flutes = 0.0032 * keel_env * (front_w ** 1.3) * np.cos(12.0 * (angles - math.pi))
            back_flutes = 0.0024 * keel_env * (back_w ** 1.3) * np.cos(10.0 * angles)
            dr += float(keel) * 1.12 * peascod * front_keel + flutes + back_flutes + 0.007 * keel_env * back_keel
        elif style == 'ancient_hex':
            # Faceted polygonal Relic-Guard carapace planes with crisp beveled pectoral & dorsal plates
            facet_f = np.round(angles / (math.pi / 6.0)) * (math.pi / 6.0)
            facet_boost = 0.0035 * np.cos(6.0 * (angles - facet_f))
            chest_shelf = (0.010 if 0.16 <= u <= 0.54 else 0.003) * (front_w ** 1.5)
            seam_groove = -0.0040 if abs(u - 0.54) < 0.035 else 0.0
            dr += float(keel) * 0.90 * keel_env * front_keel + chest_shelf + facet_boost + seam_groove + 0.008 * keel_env * back_keel
        elif style == 'uruk_slab':
            # Brutalist angular slab-iron foundry armor: flat octagonal chest planes, sharp lap step at u=0.50
            oct_step = 0.0042 * np.abs(np.cos(4.0 * angles))
            lap_step = 0.0065 if u >= 0.48 else 0.0
            dr += float(keel) * 0.85 * keel_env * (front_w ** 2.2) + oct_step + lap_step + 0.007 * keel_env * (back_w ** 2.2)
        elif style == 'lamellar':
            # Crisp 9-row imbricated lamellar scale steps + laced ridge relief
            row_p = (u * 9.0) % 1.0
            col_p = 0.0028 * np.abs(np.cos(angles * 16.0))
            dr += 0.0068 * row_p + col_p + 0.007 * keel_env * front_keel
        else:
            dr += float(keel) * keel_env * front_keel + 0.006 * keel_env * back_keel

        # C. Forged roped turnover rims at throat (r=0,1) and waist flange (r=R-2,R-1)
        if r == 0:
            dr += 0.0062
        elif r == 1:
            dr += 0.0032
        elif r == R_cnt - 2:
            dr += 0.0035
        elif r == R_cnt - 1:
            dr += 0.0068

        P_grid[r, :, :2] = c2 + u_dir * (rad + dr)[:, None]

    cuirass.P = P_grid
    cuirass.role = 'trunk'

    def _build_overlays(expanded_trunk):
        ov = []
        surf = _dense_pts([expanded_trunk])
        if surf is None or len(surf) < 16:
            return ov

        if plackart:
            # Sculpted lower-chest Gothic/Byzantine overlapping plackart plate (`+9.8mm` proud, cusped V-top)
            R_pl, C_pl = 8, 23
            Q_pl = np.zeros((R_pl, C_pl, 3), dtype=np.float64)
            z_pl_base = zb + 0.012
            z_pl_peak = zb + 0.56 * (zt - zb)
            ang_span = np.linspace(math.pi - 0.44 * math.pi, math.pi + 0.44 * math.pi, C_pl)
            for cj, aj in enumerate(ang_span):
                u_c = abs((cj / float(C_pl - 1)) - 0.5) * 2.0
                # Cusped Gothic point at sternum center, scalloped down toward flanks
                cusp = (1.0 - u_c ** 1.35) + 0.08 * math.cos(u_c * 3.0 * math.pi)
                z_col_top = z_pl_base + (z_pl_peak - z_pl_base) * max(0.28, cusp)
                for ri in range(R_pl):
                    v_r = ri / float(R_pl - 1)
                    pz = z_col_top * (1.0 - v_r) + (zb + 0.006) * v_r
                    c2 = spine_at(min(pz, core.TOP))[:2]
                    u_xy = np.array([math.sin(aj), math.cos(aj)])
                    zm = np.abs(surf[:, 2] - pz) <= 0.022
                    tv = surf[zm] if zm.any() else surf
                    tv_d = tv[:, :2] - c2[None, :]
                    tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                    sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.28)
                    r_host = float(tv_r[sec].max()) if sec.any() else 0.15
                    lip = 0.0022 if ri in (0, R_pl - 1) else 0.0
                    Q_pl[ri, cj] = np.array([c2[0] + u_xy[0] * (r_host + 0.0096 + lip),
                                             c2[1] + u_xy[1] * (r_host + 0.0096 + lip), pz])
            pl_pt = solidify_plate_grid(f'{gid}_plackart', Q_pl, t_mat if style == 'ancient_hex' else p_mat,
                                        ref_origin=spine_at(0.5 * (zt + zb)), thick=0.0040, rim_lip=0.0018,
                                        role='band', no_conform=True)
            ov.append(pl_pt)

        if style == 'segmentata' and rivets:
            # 3 brass hinged lobate chest-hasps along the midline sternum of lorica segmentata (`-2mm` seated)
            for k_b, u_h in enumerate((0.28, 0.50, 0.72)):
                zb_h = zt - u_h * (zt - zb)
                c2 = spine_at(zb_h)[:2]
                zm = (np.abs(surf[:, 2] - zb_h) <= 0.018) & (np.abs(surf[:, 0] - c2[0]) <= 0.026) & (surf[:, 1] < c2[1])
                if zm.any():
                    y_f = float(surf[zm, 1].min())
                    p_hasp = np.array([c2[0], y_f - 0.0035, zb_h])
                    hasp = rosette(f'{gid}_seg_buckle_{k_b}', p_hasp, np.array([0.0, -1.0, 0.0]),
                                   np.array([1.0, 0.0, 0.0]), radius=0.015, paint=t_mat, n=8, thick=0.007)
                    hasp.role = 'band'
                    hasp.no_conform = True
                    ov.append(hasp)

        elif rivets and style in ('uruk_slab', 'talia_plate', 'ancient_hex'):
            # Paired lateral pectoral rivet/phylactery bosses seated cleanly onto the upper chest plate
            zb_r = zt - 0.30 * (zt - zb)
            c2 = spine_at(zb_r)[:2]
            for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
                ang_r = math.pi + sgn * 0.24 * math.pi
                u_xy = np.array([math.sin(ang_r), math.cos(ang_r)])
                zm = np.abs(surf[:, 2] - zb_r) <= 0.020
                tv = surf[zm] if zm.any() else surf
                tv_d = tv[:, :2] - c2[None, :]
                tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.24)
                if sec.any():
                    r_h = float(tv_r[sec].max())
                    p_rv = np.array([c2[0] + u_xy[0] * (r_h + 0.0035), c2[1] + u_xy[1] * (r_h + 0.0035), zb_r])
                    out_v = np.array([u_xy[0], u_xy[1], 0.0])
                    side_v = np.cross(np.array([0.0, 0.0, 1.0]), out_v)
                    rv = rosette(f'{gid}_rivet_{tag}', p_rv, out_v, side_v,
                                 radius=0.014 if style != 'uruk_slab' else 0.016,
                                 paint=t_mat, n=6 if style == 'uruk_slab' else 10, thick=0.008)
                    rv.role = 'band'
                    rv.no_conform = True
                    ov.append(rv)
        return ov

    return cuirass, _build_overlays


def forged_gorget(name, plate_paint, trim_paint, host_parts, width=0.116, drop=0.088, v_point=True, clearance=0.0100):
    """Beveled steel/bronze articulated throat & clavicle gorget (`role='band'`, medial to acromion)
    with rolled outer stop-rib and central sternum point — zero `Idle` clavicle dive!"""
    p_mat = ensure_armor_metal(plate_paint, 'metal.steel')
    t_mat = ensure_armor_metal(trim_paint if trim_paint is not None else plate_paint, 'metal.bronze')

    sh = collar_disc(name, min(float(width), 0.122), p_mat, drop=min(float(drop), 0.096),
                     rows=10, n=54, scallop=0.0, ease=0.023)
    sh.P[0, :, 2] += 0.008
    sh.P[1, :, 2] += 0.004
    R_s, C_s = sh.P.shape[:2]
    angs = np.linspace(0.0, 2.0 * math.pi, C_s, endpoint=False)
    if v_point:
        front_v = np.power(np.clip(-np.cos(angs), 0.0, 1.0), 2.8)
        back_v = np.power(np.clip(np.cos(angs), 0.0, 1.0), 3.2)
        for r_i in range(1, R_s):
            s_u = r_i / float(R_s - 1)
            sh.P[r_i, :, 2] -= (0.026 * front_v + 0.012 * back_v) * (s_u ** 1.15)

    x_acromion = abs(float(J('LeftArm')[0])) - 0.007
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
                        sh.P[r_i, c_i, 2] = (core.TOP + 0.12 - float(hd)) + 0.023

    surf = _dense_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.042]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        for r_i in range(R_s):
            # Forged rolled throat lip (r=0) and lower stop-rib bevel (r=R-1)
            rim_boost = 0.0032 if r_i in (0, R_s - 1) else (0.0018 * math.sin(math.pi * r_i / max(R_s - 1, 1)))
            clr = clearance + rim_boost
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
    return [stand_collar(f'{name}_neck', t_mat, high=0.032), sh]


def _push_arm_plate(Q, side, dr=0.011):
    a, e = J(side + 'Arm'), J(side + 'ForeArm')
    ax = e - a
    ax_u = ax / max(float(np.linalg.norm(ax)), 1e-6)
    x_lim = abs(float(a[0])) - 0.014
    P_new = Q.copy()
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
    return P_new


def forged_pauldrons(gid, plate_paint, trim_paint=None, sides=(L, R), lames=4,
                     haute_piece=True, besagew=False, ease=0.024, dr=0.0115):
    """Solid double-sided (`~4.2 mm` forged steel wall) articulated shoulder cops + telescoping
    upper-arm lames + solid *haute-piece* neck-deflecting passguards + optional armpit *besagews*."""
    p_mat = ensure_armor_metal(plate_paint, 'metal.steel')
    t_mat = ensure_armor_metal(trim_paint if trim_paint is not None else plate_paint, 'metal.bronze')
    out = []

    for s in sides:
        a, e = J(s + 'Arm'), J(s + 'ForeArm')
        x_ax, y_ax = frame(e - a)
        c_ang = math.atan2(y_ax[2], x_ax[2])

        # 1. Domed forged shoulder cop (`closed=True` solid plate via solidify_plate_grid)
        cop_raw = limb_tube(
            f'{gid}_copraw_{s[0]}', None, None, ease + 0.005, p_mat,
            n=16, rows=6, ease_end=ease + 0.008, start_back=0.045,
            path=[a - (e - a) * 0.06, a + (e - a) * 0.22],
            arc=(c_ang - 1.56, c_ang + 1.56),
            bvh=core.BVH_A, rmax=0.148, role='pauldron', side=s[0],
        )
        Qc = _push_arm_plate(cop_raw.P, s, dr=dr)
        for r in range(Qc.shape[0]):
            u = r / float(max(Qc.shape[0] - 1, 1))
            dome = 0.010 * math.sin(u * math.pi)
            d_o = Qc[r] - a
            d_o /= np.maximum(np.linalg.norm(d_o, axis=1, keepdims=True), 1e-6)
            # Central longitudinal flute ridge along top of shoulder cop
            angs_c = np.linspace(-1.0, 1.0, Qc.shape[1])
            keel_c = 0.0045 * np.exp(-((angs_c / 0.28) ** 2))
            Qc[r] += d_o * (dome + keel_c)[:, None]
        cop_solid = solidify_plate_grid(
            f'{gid}_cop_{s[0]}', Qc, p_mat, ref_origin=a, thick=0.0044, rim_lip=0.0020,
            role='pauldron', side=s[0],
        )
        out.append(cop_solid)

        # 2. Solid double-sided haute-piece blade guard rising from shoulder cop medial ridge
        if haute_piece:
            c_s = Qc.shape[1] // 4
            c_e = max(c_s + 4, (3 * Qc.shape[1]) // 4)
            base_line = Qc[1, c_s:c_e].copy()
            n_hp = len(base_line)
            hp_q = np.zeros((4, n_hp, 3), dtype=np.float64)
            s_in = -1.0 if s == L else 1.0
            for j in range(n_hp):
                u_j = math.sin((j / float(max(n_hp - 1, 1))) * math.pi)
                h_j = 0.032 * (0.30 + 0.70 * u_j)
                for ri, frac in enumerate((0.0, 0.35, 0.72, 1.0)):
                    hp_q[ri, j] = base_line[j] + np.array([s_in * 0.005 * frac, 0.0, (h_j * frac) - 0.002])
            hp_solid = solidify_plate_grid(
                f'{gid}_hautepiece_{s[0]}', hp_q, t_mat, ref_origin=a, thick=0.0038, rim_lip=0.0014,
                rigid_joint=s + 'Shoulder', role='pauldron', side=s[0],
            )
            out.append(hp_solid)

        # 3. Cascading solid overlapping upper-arm lames (roof-shingle stepped)
        n_l = max(1, int(lames))
        for k in range(n_l):
            f0 = 0.17 + k * 0.115
            f1 = f0 + 0.145
            e0 = max(0.015, ease - 0.001 + k * 0.0028)
            e1 = e0 + 0.0068
            span_k = max(1.12, 1.48 - k * 0.09)
            lm_raw = limb_tube(
                f'{gid}_lmraw{k}_{s[0]}', None, None, e0,
                t_mat if (k == n_l - 1) else p_mat,
                n=14, rows=4, ease_end=e1, start_back=0.0,
                path=[a + (e - a) * f0, a + (e - a) * f1],
                arc=(c_ang - span_k, c_ang + span_k),
                bvh=core.BVH_A, rmax=0.145, role='pauldron', side=s[0],
            )
            Ql = _push_arm_plate(lm_raw.P, s, dr=dr + k * 0.0012)
            lm_solid = solidify_plate_grid(
                f'{gid}_lame{k}_{s[0]}', Ql, t_mat if (k == n_l - 1) else p_mat,
                ref_origin=a + (e - a) * (0.5 * (f0 + f1)),
                thick=0.0038, rim_lip=0.0016, role='pauldron', side=s[0],
            )
            out.append(lm_solid)

        # 4. Optional besagew rondel guarding anterior deltoid-pectoral junction (welded `-2mm` into cop)
        if besagew:
            p_bes = Qc[2, int(round(0.26 * (Qc.shape[1] - 1) if s == L else 0.74 * (Qc.shape[1] - 1)))].copy()
            out_b = np.array([0.28 * (1.0 if s == L else -1.0), -0.94, 0.12])
            out_b /= np.linalg.norm(out_b)
            side_b = np.cross(np.array([0.0, 0.0, 1.0]), out_b)
            side_b /= np.linalg.norm(side_b)
            bes = rosette(f'{gid}_besagew_{s[0]}', p_bes + out_b * 0.003, out_b, side_b,
                          radius=0.036, paint=t_mat, n=14, thick=0.009, rigid_joint=s + 'Arm')
            bes.role = 'pauldron'
            bes.side = s[0]
            out.append(bes)

    return out


def forged_vambraces(gid, plate_paint, trim_paint=None, couter=True, laminated_manica=False):
    """Enclosed hinged steel/bronze forearm cannons (`+7mm` outside tapered sleeves, `<=16.5mm` off
    bare wrist skin) + solid double-sided heart-winged elbow *couters* (or 6-hoop Roman *manica*)."""
    p_mat = ensure_armor_metal(plate_paint, 'metal.steel')
    t_mat = ensure_armor_metal(trim_paint if trim_paint is not None else plate_paint, 'metal.bronze')
    parts = []
    for s in (L, R):
        a, e, h = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
        vamb = limb_tube(
            f'{gid}_vambrace_{s[0]}', None, None, 0.0155, p_mat,
            n=22, rows=12, ease_end=0.0145, start_back=0.0,
            path=[e + (h - e) * 0.11, h - (h - e) * 0.045],
            bvh=core.BVH_A, rmax=0.11, role='sleeve', side=s[0],
        )
        Q = vamb.P.copy()
        R_v = Q.shape[0]
        for r in range(R_v):
            u = r / float(max(R_v - 1, 1))
            c_r = Q[r].mean(axis=0)
            d_r = Q[r] - c_r
            rad = np.linalg.norm(d_r, axis=1)
            u_d = d_r / np.maximum(rad[:, None], 1e-6)
            if laminated_manica:
                step = 0.0032 * ((u * 5.0) % 1.0)
            else:
                # Dorsal/extensor longitudinal keel + subtle gothic fluting
                flute = 0.0020 * np.cos(6.0 * np.arctan2(u_d[:, 1], u_d[:, 0]))
                step = flute
            lip = 0.0038 if (r == 0 or r == R_v - 1) else 0.0012
            Q[r] = c_r + u_d * (rad + step + lip)[:, None]
        vamb.P = Q
        vamb.rigid_joint = s + 'ForeArm'
        parts.append(vamb)

        if couter:
            x_ax, y_ax = frame(h - e)
            # Olecranon points posteriorly (+Y in A-pose)
            c_ang = math.atan2(float(np.dot(np.array([0.0, 1.0, 0.0]), y_ax)),
                               float(np.dot(np.array([0.0, 1.0, 0.0]), x_ax)))
            ct_raw = limb_tube(
                f'{gid}_ctraw_{s[0]}', None, None, 0.021, t_mat,
                n=14, rows=5, ease_end=0.018, start_back=0.0,
                path=[e - (e - a) * 0.13, e + (h - e) * 0.17],
                arc=(c_ang - 1.38, c_ang + 1.38),
                bvh=core.BVH_A, rmax=0.115, role='pauldron', side=s[0],
            )
            Qc = ct_raw.P.copy()
            for r in range(Qc.shape[0]):
                u_m = math.sin((r / float(max(Qc.shape[0] - 1, 1))) * math.pi)
                # Wing flare at lateral edges of couter fan
                for cj in range(Qc.shape[1]):
                    u_fan = abs((cj / float(Qc.shape[1] - 1)) - 0.5) * 2.0
                    d_e = Qc[r, cj] - e
                    d_e /= max(float(np.linalg.norm(d_e)), 1e-6)
                    Qc[r, cj] += d_e * (0.005 * u_m + 0.004 * u_m * (u_fan ** 2))
            ct_solid = solidify_plate_grid(
                f'{gid}_couter_{s[0]}', Qc, t_mat, ref_origin=e, thick=0.0036, rim_lip=0.0015,
                rigid_joint=s + 'ForeArm', role='pauldron', side=s[0],
            )
            parts.append(ct_solid)
    return parts


def forged_plate_gauntlets(gid, cuff_paint, hand_paint, finger_paint=None, couter=True, f0=0.42):
    """Articulated hourglass-cuff plate gauntlets with wrist-sealed cuff (`+7.5 mm` over tapered
    sleeves), embossed metacarpal knuckle ridge, and optional solid winged elbow couters."""
    c_mat = ensure_armor_metal(cuff_paint, 'metal.steel')
    h_mat = ensure_armor_metal(hand_paint, 'metal.bronze')
    pts = list(full_gloves(gid, c_mat, h_mat, finger_paint=finger_paint, f0=f0, ease=0.0185))
    for pt in pts:
        nm = getattr(pt, 'name', '')
        if '_cuff_' in nm:
            R_c = pt.P.shape[0]
            for r_i in range(R_c):
                u_r = r_i / float(max(R_c - 1, 1))
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                # Flared gothic hourglass gauntlet bell tapering snugly into wrist joint
                bell = 0.0095 * ((1.0 - u_r) ** 1.3) + (0.0030 if r_i == 0 else 0.0)
                if r_i == R_c - 1:
                    pt.P[r_i] = ctr + d * 0.58
                elif r_i == R_c - 2:
                    pt.P[r_i] = ctr + d * ((nrm + 0.0038) / np.maximum(nrm, 1e-6))
                else:
                    pt.P[r_i] = ctr + d * ((nrm + 0.0060 + bell) / np.maximum(nrm, 1e-6))
        elif '_palm_' in nm:
            for r_i in range(pt.P.shape[0]):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                # Raised knuckle gadling ridge across dorsal hand
                gad = 0.0042 if r_i in (2, 3) else (0.0035 if r_i in (0, 1) else 0.0015)
                pt.P[r_i] = ctr + d * ((nrm + gad) / np.maximum(nrm, 1e-6))

    if couter:
        for s in (L, R):
            a, e, h = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
            x_ax, y_ax = frame(h - e)
            c_ang = math.atan2(float(np.dot(np.array([0.0, 1.0, 0.0]), y_ax)),
                               float(np.dot(np.array([0.0, 1.0, 0.0]), x_ax)))
            ct_raw = limb_tube(
                f'{gid}_ctraw_{s[0]}', None, None, 0.020, h_mat,
                n=14, rows=5, ease_end=0.017, start_back=0.0,
                path=[e - (e - a) * 0.12, e + (h - e) * 0.16],
                arc=(c_ang - 1.32, c_ang + 1.32),
                bvh=core.BVH_A, rmax=0.112, role='pauldron', side=s[0],
            )
            pts.append(solidify_plate_grid(
                f'{gid}_couter_{s[0]}', ct_raw.P, h_mat, ref_origin=e,
                thick=0.0036, rim_lip=0.0015, rigid_joint=s + 'ForeArm', role='pauldron', side=s[0],
            ))
    return pts


def forged_tassets(gid, plate_paint, trim_paint=None, lames=4, ease=0.025):
    """Solid double-sided `UpLeg`-weighted articulated steel thigh-guard *tassets* (`4.0 mm` forged
    wall, central longitudinal flute ridge, rolled lower borders, wide groin arch)."""
    p_mat = ensure_armor_metal(plate_paint, 'metal.steel')
    t_mat = ensure_armor_metal(trim_paint if trim_paint is not None else plate_paint, 'metal.bronze')
    parts = []
    n_l = max(2, int(lames))
    for s in (L, R):
        hip, knee = J(s + 'UpLeg'), J(s + 'Leg')
        x_ax, y_ax = frame(knee - hip)
        s_x = 1.0 if s == L else -1.0
        target_dir = np.array([0.46 * s_x, -0.88, 0.0])
        c_ang = math.atan2(float(np.dot(target_dir, y_ax)), float(np.dot(target_dir, x_ax)))
        for k in range(n_l):
            f0 = -0.03 + k * 0.115
            f1 = f0 + 0.138
            e0 = ease + k * 0.0028
            e1 = e0 + 0.0068
            span_k = max(0.76, 1.10 - k * 0.075)
            raw = limb_tube(
                f'{gid}_tasraw{k}_{s[0]}', None, None, e0,
                t_mat if (k == n_l - 1) else p_mat,
                n=13, rows=4, ease_end=e1, start_back=0.0,
                path=[hip + (knee - hip) * f0, hip + (knee - hip) * f1],
                arc=(c_ang - span_k, c_ang + span_k),
                bvh=core.BVH, rmax=0.19, role='trunk', side=s[0],
            )
            Qt = raw.P.copy()
            # Central deflecting tasset ridge
            mid_c = Qt.shape[1] // 2
            for ri in range(Qt.shape[0]):
                for cj in range(Qt.shape[1]):
                    keel_w = math.exp(-(((cj - mid_c) / 2.2) ** 2))
                    d_o = Qt[ri, cj] - (hip + (knee - hip) * (0.5 * (f0 + f1)))
                    d_o[2] = 0.0
                    d_o /= max(float(np.linalg.norm(d_o)), 1e-6)
                    Qt[ri, cj] += d_o * (0.0055 * keel_w)
            solid_t = solidify_plate_grid(
                f'{gid}_tasset{k}_{s[0]}', Qt, t_mat if (k == n_l - 1) else p_mat,
                ref_origin=hip + (knee - hip) * (0.5 * (f0 + f1)),
                thick=0.0038, rim_lip=0.0016, rigid_joint=s + 'UpLeg', role='trunk', side=s[0],
            )
            parts.append(solid_t)
    return parts


def forged_pteruges_skirt(gid, kilt_paint, under_paint, metal_trim_paint=None,
                          z_bot=None, n_straps=16, with_tassets=False, tasset_paint=None):
    """Sculpted 3D Roman/Byzantine *pteruges* war-kilt over tailored *feminalia* knee/calf breeches:
    carves `n_straps` deep 3D overlapping leather/brocade strap channels (`6.5 mm` relief) with
    scalloped terminal points, plus optional `UpLeg`-weighted articulated steel thigh *tassets*!"""
    if z_bot is None:
        z_bot = core.KNEE + 0.055
    z_top = core.WAIST + 0.020

    # Tailored feminalia breeches cleanly tapered under the skirt so UpLeg stride/idle never pokes through pteruges
    sub = list(trousers(f'{gid}_sub', under_paint, ease=0.0055, ease_end=0.0080, bag=0.0,
                        ankle_f=0.58 if not with_tassets else None,
                        cuff=(core.ANKLE + 0.022) if with_tassets else None))
    for s_pt in sub:
        if getattr(s_pt, 'P', None) is not None and s_pt.P.ndim == 3 and s_pt.P.shape[0] >= 2:
            if s_pt is sub[0]:
                # Keep pelvic seat tucked inside the pteruges hip cone; prevent core.py Check #5
                # from treating short `sub[0]` (z0 >= CROTCH - 0.04) as an overskirt outside `kilt`!
                s_pt.paint = kilt_paint
                s_pt.no_conform = True
                s_pt.P[0, :, 2] = np.maximum(s_pt.P[0, :, 2], z_top - 0.004)
            for ri in range(s_pt.P.shape[0]):
                z_mean = float(s_pt.P[ri, :, 2].mean())
                if s_pt is sub[0] or z_mean > z_bot + 0.022:
                    t_in = 1.0 if s_pt is sub[0] else min(1.0, (z_mean - (z_bot + 0.022)) / 0.055)
                    inward = 0.0050 if s_pt is sub[0] else (0.0030 * t_in)
                    ctr = s_pt.P[ri].mean(axis=0)
                    d_v = s_pt.P[ri] - ctr
                    rn = np.linalg.norm(d_v, axis=1, keepdims=True)
                    s_pt.P[ri] = ctr + d_v * (np.maximum(rn - inward, 0.015) / np.maximum(rn, 1e-6))

    # High-resolution 64-col sculpted 3D pteruges skirt with physical strap channels & scalloped hem
    C_k = max(48, int(n_straps) * 4)
    R_k = 16
    kilt = torso_tube(
        f'{gid}_pteruges', z_bot, z_top, 0.026, kilt_paint,
        n=C_k, rows=R_k, hang_from=core.WAIST - 0.022, flare=0.070,
    )
    Qk = kilt.P.copy()
    angs = np.linspace(0.0, 2.0 * math.pi, C_k, endpoint=False)
    # Periodic strap wave: 0..1 across each of `n_straps` pteruges tongues
    strap_phase = (angs / (2.0 * math.pi) * float(n_straps)) % 1.0
    # Smooth flat-topped strap profile (+5.5mm proud) with deep recessed dark gap groove (-2.0mm)
    in_strap = np.sin(strap_phase * math.pi) ** 0.55
    stud_bump = np.exp(-(((strap_phase - 0.5) / 0.14) ** 2))

    for r in range(2, R_k):
        v = (r - 1) / float(R_k - 2)  # 0 below waist band -> 1 at scalloped terminal tips
        c2 = spine_at(float(Qk[r, :, 2].mean()))[:2]
        d_xy = Qk[r, :, :2] - c2
        rad = np.linalg.norm(d_xy, axis=1)
        u_d = d_xy / np.maximum(rad[:, None], 1e-6)
        # Double-layer upper lappet step at v ~ 0.42 + embossed stud bosses along strap midlines
        upper_lappet = 0.0040 if v <= 0.44 else 0.0
        stud_row = 0.0028 * stud_bump * (0.5 + 0.5 * math.cos(v * 5.0 * math.pi))
        relief = (0.0062 * in_strap - 0.0018 * (1.0 - in_strap) + upper_lappet * in_strap + stud_row) * min(1.0, v * 2.5)
        Qk[r, :, :2] = c2 + u_d * (rad + relief)[:, None]
        if r >= R_k - 3:
            # Scalloped pointed/rounded pteruges strap tips
            scallop_z = -0.014 * ((r - (R_k - 4)) / 3.0) * (in_strap ** 1.4)
            Qk[r, :, 2] += scallop_z
    kilt.P = Qk

    parts = sub + [kilt]
    if with_tassets:
        tp = tasset_paint if tasset_paint is not None else (metal_trim_paint or kilt_paint)
        # Push tassets slightly proud (+10mm) outside the pteruges upper hip cone
        parts.extend(forged_tassets(gid, tp, trim_paint=metal_trim_paint, lames=3, ease=0.040))
    return parts


def forged_greaves_and_sabatons(gid, greave_paint, trim_paint=None, boot_leather_paint=None,
                                poleyn=True, sabatons=True):
    """Anatomically contoured anterior-keel shin *ocreae*/greaves + solid double-sided winged knee
    *poleyns* + laminated articulated steel *sabatons* (`Gate 7` & `Gate 7B` clean)."""
    g_mat = ensure_armor_metal(greave_paint, 'metal.steel')
    t_mat = ensure_armor_metal(trim_paint if trim_paint is not None else greave_paint, 'metal.bronze')
    vamp_p = g_mat if sabatons else (boot_leather_paint if boot_leather_paint is not None else g_mat)
    shaft_p = boot_leather_paint if boot_leather_paint is not None else g_mat

    # Base closed footwear (`ease_top=0.009` passes Gate 7 trouser clearance AND Gate 7B <=22mm flare!)
    bt_parts = list(boots(gid, vamp_p, shaft_p, top=0.38, cuff_paint=t_mat, ease_top=0.009))

    if sabatons:
        # Sculpt overlapping articulated Gothic/Byzantine dorsal foot lames & central keel onto boot vamp
        for pt in bt_parts:
            nm = getattr(pt, 'name', '')
            if '_foot_' in nm or nm.endswith(('_L', '_R')):
                Qb = pt.P.copy()
                if Qb.ndim == 3 and Qb.shape[0] >= 5:
                    for ri in range(1, Qb.shape[0] - 1):
                        u_f = ri / float(Qb.shape[0] - 1)
                        # Dorsal foot faces -Y and +Z: add stepped articulated sabaton lame ridges
                        lame_step = 0.0032 * ((u_f * 4.0) % 1.0)
                        c_r = Qb[ri].mean(axis=0)
                        d_r = Qb[ri] - c_r
                        top_mask = np.clip(-d_r[:, 1] * 8.0 + d_r[:, 2] * 8.0, 0.0, 1.0)
                        rn = np.linalg.norm(d_r, axis=1, keepdims=True)
                        Qb[ri] = c_r + d_r * ((rn + (lame_step * top_mask)[:, None]) / np.maximum(rn, 1e-6))
                    pt.P = Qb
                    pt.paint = g_mat

    # Sculpted shin greave (`ocrea`) + solid double-sided winged knee poleyn
    for s in (L, R):
        hip, knee, foot = J(s + 'UpLeg'), J(s + 'Leg'), J(s + 'Foot')
        grv = limb_tube(
            f'{gid}_greave_{s[0]}', None, None, 0.0165, g_mat,
            n=22, rows=12, ease_end=0.0175, start_back=0.0,
            path=[knee + (foot - knee) * 0.09, foot + np.array([0.0, 0.0, 0.052])],
            bvh=core.BVH, rmax=0.142, role='shaft', side=s[0],
        )
        Qg = grv.P.copy()
        R_g = Qg.shape[0]
        for r in range(R_g):
            u = r / float(max(R_g - 1, 1))
            c_r = Qg[r].mean(axis=0)
            d_r = Qg[r] - c_r
            rad = np.linalg.norm(d_r, axis=1)
            u_d = d_r / np.maximum(rad[:, None], 1e-6)
            # Crisp forged anterior tibia keel (-Y) + gastrocnemius calf swell + rolled rims
            front_k = np.power(np.clip(-u_d[:, 1], 0.0, 1.0), 4.5)
            calf_swell = 0.0040 * math.sin(min(1.0, u / 0.65) * math.pi) * np.clip(u_d[:, 1], 0.0, 1.0) if u < 0.65 else 0.0
            lip = 0.0042 if (r == 0 or r == R_g - 1) else 0.0
            Qg[r] = c_r + u_d * (rad + 0.0095 * front_k + calf_swell + lip)[:, None]
        grv.P = Qg
        grv.rigid_joint = s + 'Leg'
        bt_parts.append(grv)

        if poleyn:
            x_ax, y_ax = frame(foot - knee)
            c_ang = math.atan2(float(np.dot(np.array([0.0, -1.0, 0.0]), y_ax)),
                               float(np.dot(np.array([0.0, -1.0, 0.0]), x_ax)))
            pol_raw = limb_tube(
                f'{gid}_polraw_{s[0]}', None, None, 0.023, t_mat,
                n=15, rows=5, ease_end=0.019, start_back=0.0,
                path=[knee - (knee - hip) * 0.13, knee + (foot - knee) * 0.14],
                arc=(c_ang - 1.48, c_ang + 1.48),
                bvh=core.BVH, rmax=0.148, role='shaft', side=s[0],
            )
            Qp = pol_raw.P.copy()
            mid_c = Qp.shape[1] // 2
            for r in range(Qp.shape[0]):
                u = math.sin((r / float(max(Qp.shape[0] - 1, 1))) * math.pi)
                Qp[r, :, 1] -= 0.011 * u
                # Lateral heart-shaped fan wings on outer side of knee
                for cj in range(Qp.shape[1]):
                    wing_u = abs((cj - mid_c) / float(max(mid_c, 1)))
                    if wing_u > 0.62:
                        d_k = Qp[r, cj] - knee
                        d_k[2] = 0.0
                        d_k /= max(float(np.linalg.norm(d_k)), 1e-6)
                        Qp[r, cj] += d_k * (0.0065 * u * ((wing_u - 0.62) / 0.38))
            pol_solid = solidify_plate_grid(
                f'{gid}_poleyn_{s[0]}', Qp, t_mat, ref_origin=knee,
                thick=0.0040, rim_lip=0.0018, rigid_joint=s + 'Leg', role='shaft', side=s[0],
            )
            bt_parts.append(pol_solid)

    return bt_parts


def _skull_basis():
    a, b, up, bk, left = head_frame()
    fwd = -bk
    rgt = -left
    span = float(np.linalg.norm(b - a))
    hc = a + up * (0.52 * span)
    z_bot = float(a[2])
    z_top = float(b[2])
    return hc, fwd, rgt, up, z_bot, z_top, a, b


def forged_skull_bowl(name, paint, f_brow=0.62, f_low=-0.09, high=1.15, ease=0.0175,
                      rows=18, n=42, medial_comb=0.0032):
    """Forged hemispherical helmet skull-bowl (`~18-20 mm` above bare skull crown, zero apex bulb/spire)
    with full occipital coverage (`f_low=-0.09`), clean sightline (`f_brow >= 0.62`), rolled rim bevel,
    and subtle low-profile forged sagittal comb ridge."""
    hc, fwd, rgt, up, z_bot, z_top, a, b = _skull_basis()
    h_span = max(0.16, z_top - z_bot)
    angs = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    # an=0 -> +rgt, an=pi/2 -> +fwd, an=3pi/2 -> -fwd (occiput)
    front_m = np.clip(np.sin(angs), 0.0, 1.0)
    back_m = np.clip(-np.sin(angs), 0.0, 1.0)
    f_rim = f_brow * (front_m ** 1.25) + 0.36 * (1.0 - front_m) * (1.0 - back_m) + f_low * (back_m ** 1.15)

    # Fixed mid-cranium spherical center so upper hemisphere rays sweep 0 -> pi/2 without climbing above skull
    c_dome = a + up * (max(float(f_brow), 0.58) * h_span)
    comb_amp = min(float(medial_comb), 0.0040)

    # Reference equatorial skull radii at c_dome (100% hit rate around full cranium)
    r_dome_eq = np.zeros(n, dtype=np.float64)
    for cj, aj in enumerate(angs):
        d_h = math.cos(aj) * rgt + math.sin(aj) * fwd
        t_eq = first_hit(c_dome + d_h * 0.24, -d_h, maxd=0.24, bvh=core.BVH)
        r_eq = (0.24 - float(t_eq)) if t_eq is not None else None
        r_dome_eq[cj] = float(r_eq) if (r_eq is not None and 0.035 < r_eq < 0.185) else 0.088

    R_raw = np.zeros((rows, n), dtype=np.float64)
    valid_m = np.zeros((rows, n), dtype=bool)
    C_orig = np.zeros((rows, n, 3), dtype=np.float64)
    D_dir = np.zeros((rows, n, 3), dtype=np.float64)

    for ri in range(rows):
        v = ri / float(rows - 1)  # 0 at lower rim -> 1 at crown zenith
        for cj, aj in enumerate(angs):
            d_h = math.cos(aj) * rgt + math.sin(aj) * fwd
            if v <= 0.28:
                u_low = v / 0.28
                c_rim = a + up * (float(f_rim[cj]) * h_span)
                c_row = (1.0 - u_low) * c_rim + u_low * c_dome
                ray_d = d_h
            else:
                c_row = c_dome
                elev = ((v - 0.28) / 0.72) * (0.5 * math.pi)
                ray_d = math.cos(elev) * d_h + math.sin(elev) * up
            ray_d = ray_d / max(float(np.linalg.norm(ray_d)), 1e-9)
            t_in = first_hit(c_row + ray_d * 0.24, -ray_d, maxd=0.24, bvh=core.BVH)
            r_hit = (0.24 - float(t_in)) if t_in is not None else None
            if r_hit is not None and 0.025 < r_hit < 0.190:
                R_raw[ri, cj] = float(r_hit)
                valid_m[ri, cj] = True
            else:
                R_raw[ri, cj] = r_dome_eq[cj] * (0.92 if v <= 0.28 else 0.85)
            C_orig[ri, cj] = c_row
            D_dir[ri, cj] = ray_d

        # Interpolate any grazed temple/cheek ray on lower skirt smoothly from valid circular neighbors
        if not valid_m[ri].all() and valid_m[ri].any():
            v_idx = np.nonzero(valid_m[ri])[0]
            v_ang = angs[v_idx]
            v_val = R_raw[ri, v_idx]
            ang_ext = np.concatenate([v_ang - 2.0 * math.pi, v_ang, v_ang + 2.0 * math.pi])
            val_ext = np.tile(v_val, 3)
            R_raw[ri] = np.interp(angs, ang_ext, val_ext)

    # Gently smooth R_grid across rows & columns while never dipping below bare-skull R_raw
    R_grid = R_raw.copy()
    for _ in range(3):
        R_sm = 0.50 * R_grid + 0.25 * (np.roll(R_grid, 1, axis=1) + np.roll(R_grid, -1, axis=1))
        R_sm[1:-1, :] = 0.50 * R_sm[1:-1, :] + 0.25 * (R_sm[:-2, :] + R_sm[2:, :])
        R_grid = np.maximum(R_raw, R_sm)

    t_zen = first_hit(c_dome + up * 0.24, -up, maxd=0.24, bvh=core.BVH)
    r_zenith = float(0.24 - t_zen) if (t_zen is not None and 0.03 < (0.24 - t_zen) < 0.16) else float(R_grid[-1].mean())
    r_zenith = max(r_zenith, float(R_grid[-1].mean()))

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for ri in range(rows):
        v = ri / float(rows - 1)
        lip = 0.0030 if ri == 0 else (0.0014 if ri == 1 else 0.0)
        for cj, aj in enumerate(angs):
            d_h = math.cos(aj) * rgt + math.sin(aj) * fwd
            if ri == rows - 1:
                Q[ri, cj] = c_dome + up * (r_zenith + ease) + d_h * 0.0020
            else:
                comb = comb_amp * math.sin(v * math.pi) * (abs(math.sin(aj)) ** 5.0) * (1.0 - 0.35 * v)
                Q[ri, cj] = C_orig[ri, cj] + D_dir[ri, cj] * (R_grid[ri, cj] + ease + comb + lip)

    return Part(name, Q, True, ['body'] * rows, ensure_armor_metal(paint), rigid_joint='Head')


def forged_galea(gid, bowl_paint, trim_paint, crest_paint=None, transverse=False,
                 visor_style=None, visor_paint=None, cheek_guards=True, squared_cheeks=False,
                 neck_guard=True, brow_peak=True, brow_f=0.62, f_low=-0.09,
                 brim_w=0.0, cocked=False, fur_band_paint=None, goggles_lens_paint=None):
    """High-craft Roman / Byzantine / Talia / Shell / Pylon / Marr *galea*, *barbute*, or *morion*:
    - Solid double-sided hinged *bucculae* cheek-plates (`4.0 mm` forged thickness, embossed border)
    - Solid double-sided articulated lobster-tail occipital neck-flange
    - Scrolled Imperial Gallic brow-deflector visor peak (`reinforce` bar)
    - Optional nose-safe (`0.035 < h_hit < 0.185`, `+15 mm` clear of nose tip!) sculpted visor/mask:
      `visor_style='praetorian_mask' | 'barbute_t' | 'knight_bellows' | 'siege_slit'`."""
    bp_m = ensure_armor_metal(bowl_paint, 'metal.steel')
    tp_m = ensure_armor_metal(trim_paint, 'metal.bronze')
    bf = max(float(brow_f), 0.62)
    hc, fwd, rgt, up, z_bot, z_top, a, b = _skull_basis()
    h_span = max(0.16, z_top - z_bot)

    bowl = forged_skull_bowl(f'{gid}_bowl', bp_m, f_brow=bf, f_low=f_low, high=1.15,
                             ease=0.0175, rows=18, n=42, medial_comb=0.0036 if brim_w > 0 else 0.0028)
    brow_rib = crown_band(f'{gid}_brow_rib', tp_m, bf, bf + 0.072, ease=0.0215,
                          flare=0.011 if squared_cheeks else 0.0065, rows=4, n=42)
    parts = [bowl, brow_rib]

    # 1. Forged Imperial Gallic / Attic forward brow-peak deflector flange (solid double-sided)
    if brow_peak and brim_w <= 0.0 and visor_style is None:
        rib_mid = brow_rib.P[1]
        C_n = rib_mid.shape[0]
        angs = np.linspace(0.0, 2.0 * math.pi, C_n, endpoint=False)
        # crown_band col 0 is +Y (back), col C/2 is -Y (front)
        d_fr = np.abs(((angs - math.pi + math.pi) % (2.0 * math.pi)) - math.pi)
        cols_fr = np.nonzero(d_fr <= 0.30 * math.pi)[0]
        if len(cols_fr) >= 5:
            cols_fr = cols_fr[np.argsort(((angs[cols_fr] - math.pi + math.pi) % (2.0 * math.pi)) - math.pi)]
            base_fr = rib_mid[cols_fr].copy()
            Q_pk = np.zeros((4, len(cols_fr), 3), dtype=np.float64)
            for ri, frac in enumerate((0.0, 0.38, 0.75, 1.0)):
                for ji in range(len(cols_fr)):
                    u_m = math.sin((ji / float(max(len(cols_fr) - 1, 1))) * math.pi)
                    Q_pk[ri, ji] = (base_fr[ji]
                                    + fwd * (0.022 * frac * (0.45 + 0.55 * u_m))
                                    + up * (0.006 * math.sin(frac * math.pi) * u_m))
            parts.append(solidify_plate_grid(f'{gid}_brow_peak', Q_pk, tp_m, ref_origin=hc,
                                             thick=0.0036, rim_lip=0.0014, rigid_joint='Head'))

    if brim_w > 0.0:
        br = brim(f'{gid}_brim', bf + 0.015, brim_w, tp_m, ease=0.020, rows=5, n=42,
                  droop=0.008 if not cocked else -0.008)
        if cocked:
            Qb = br.P.copy()
            angs_b = np.linspace(0.0, 2.0 * math.pi, Qb.shape[1], endpoint=False)
            for ri in range(1, Qb.shape[0]):
                s_b = ri / float(Qb.shape[0] - 1)
                Qb[ri, :, 2] += 0.042 * (s_b ** 1.3) * np.maximum(0.0, np.cos(3.0 * angs_b))
            br.P = Qb
        parts.append(br)

    if fur_band_paint is not None:
        parts.append(crown_band(f'{gid}_furband', fur_band_paint, bf, bf + 0.085, ease=0.025, flare=0.005, rows=4, n=42))

    # 2. Nose-safe (`0.035 < h_hit < 0.185`, `r >= h_hit + 0.015`) enclosed forged visor / Sol Invictus mask
    if visor_style is not None:
        vp_m = ensure_armor_metal(visor_paint if visor_paint is not None else tp_m, 'metal.bronze')
        R_v, C_v = 14, 25
        Q_vis = np.zeros((R_v, C_v, 3), dtype=np.float64)
        f_v_top = bf + 0.045
        f_v_bot = -0.06
        az_vals = np.linspace(-0.46 * math.pi, 0.46 * math.pi, C_v)
        for ri in range(R_v):
            v_f = ri / float(R_v - 1)
            f_cur = f_v_top * (1.0 - v_f) + f_v_bot * v_f
            z_q = z_bot + f_cur * h_span
            c_ax = a + up * (z_q - z_bot)
            for cj, az in enumerate(az_vals):
                d_r = math.cos(az) * fwd + math.sin(az) * rgt
                # CRITICAL: Use OUTSIDE-IN raycast so MakeHuman's internal oral/pharyngeal cavity wall
                # (`r ~ 0.0435 m`) is NEVER hit before the outer nose tip (`r ~ 0.152 m`)!
                t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
                h_hit = (0.30 - float(t_in)) if t_in is not None else None
                r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.195) else 0.118
                r_req = r_skin + 0.019
                u_mid = math.cos(az) ** 2.2
                if visor_style == 'knight_bellows':
                    # Peaked Talia / Cataphract houndskull-armet bellows visor with horizontal breath ridges
                    beak = 0.024 * math.sin(min(1.0, max(0.0, (v_f - 0.18) / 0.62)) * math.pi) * (math.cos(az) ** 3.2)
                    bellows = 0.0030 * math.cos(v_f * 18.0) * u_mid if 0.35 < v_f < 0.85 else 0.0
                    r_req += beak + bellows
                elif visor_style == 'praetorian_mask':
                    # Sculpted Classical Sol-Invictus bronze/gold face-mask with crisp brow, nose ridge & chin bevel
                    brow_m = 0.007 * math.exp(-(((v_f - 0.18) / 0.08) ** 2)) * u_mid
                    nose_m = 0.010 * math.exp(-(((v_f - 0.46) / 0.16) ** 2)) * (math.cos(az) ** 5.0)
                    Q_vis[ri, cj] = c_ax + d_r * (r_req + brow_m + nose_m)
                    continue
                elif visor_style == 'siege_slit':
                    # Angular flat-planed brutalist siege faceplate with reinforced ocular bar
                    oct_v = 0.006 * (abs(math.cos(2.0 * az)))
                    r_req += oct_v + (0.005 if v_f < 0.28 else 0.0)
                Q_vis[ri, cj] = c_ax + d_r * r_req

        parts.append(solidify_plate_grid(f'{gid}_visor', Q_vis, vp_m, ref_origin=hc,
                                         thick=0.0042, rim_lip=0.0018, rigid_joint='Head'))
        # Dark recessed ocular sight-slit bars seated cleanly on the outer visor face
        from ..paint import P as _P
        p_slit = _P('soot', 0.02)
        r_eye = 3
        for sgn, tag in ((-1, 'L'), (1, 'R')):
            c_idx = [int(round((0.5 + sgn * u) * (C_v - 1))) for u in (0.10, 0.24, 0.38)]
            e_pts = [Q_vis[r_eye, ci] + fwd * 0.0052 for ci in c_idx]
            parts.append(tube(f'{gid}_eyeslit_{tag}', e_pts, 0.0042, p_slit, n=6, rigid_joint='Head'))

    # 3. Solid double-sided sculpted *bucculae* cheek-guards (`4.0 mm` forged plate framing jawline)
    elif cheek_guards:
        rib_bot = brow_rib.P[-1]
        C_n = rib_bot.shape[0]
        angs = np.linspace(0.0, 2.0 * math.pi, C_n, endpoint=False)
        for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
            a_center = (0.64 * math.pi) if sgn < 0 else (1.36 * math.pi)
            d_ang = np.abs(((angs - a_center + math.pi) % (2.0 * math.pi)) - math.pi)
            cols = np.nonzero(d_ang <= 0.20 * math.pi)[0]
            if len(cols) >= 4:
                cols = cols[np.argsort(((angs[cols] - a_center + math.pi) % (2.0 * math.pi)) - math.pi)]
                base_arc = rib_bot[cols].copy()
                Q_ch = np.zeros((6, len(cols), 3), dtype=np.float64)
                for ri, frac in enumerate(np.linspace(0.0, 1.0, 6)):
                    taper_in = (0.005 if squared_cheeks else 0.011) * (frac ** 1.35)
                    fwd_shift = (0.013 if squared_cheeks else 0.018) * (frac ** 1.15)
                    drop_z = (0.086 if squared_cheeks else 0.082) * frac
                    for j_i in range(len(cols)):
                        u_edge = 1.0 if squared_cheeks else math.sin((j_i / float(max(len(cols) - 1, 1))) * math.pi)
                        # Scalloped Roman anterior jawline cutout at mid-height (`frac ~ 0.5`)
                        jaw_curve = 0.004 * math.sin(frac * math.pi) * (1.0 if j_i > len(cols) // 2 else 0.0)
                        p_pt = (
                            base_arc[j_i]
                            - up * (drop_z * (0.74 + 0.26 * u_edge))
                            + fwd * (fwd_shift + jaw_curve)
                            - rgt * (sgn * taper_in)
                        )
                        # Ensure >= +14mm lateral cheek clearance against skull/jaw BVH
                        c_jaw = a + up * (p_pt[2] - z_bot)
                        v_j = p_pt - c_jaw
                        vj_l = float(np.linalg.norm(v_j))
                        if vj_l > 1e-6:
                            u_j = v_j / vj_l
                            tj = first_hit(c_jaw + u_j * 0.25, -u_j, maxd=0.25, bvh=core.BVH)
                            hj = (0.25 - float(tj)) if tj is not None else None
                            if hj is not None and 0.03 < hj < 0.175 and vj_l < float(hj) + 0.016:
                                p_pt = c_jaw + u_j * (float(hj) + 0.016)
                        Q_ch[ri, j_i] = p_pt
                parts.append(solidify_plate_grid(
                    f'{gid}_cheek_{tag}', Q_ch, tp_m, ref_origin=hc,
                    thick=0.0038, rim_lip=0.0016, rigid_joint='Head',
                ))

    # 4. Solid double-sided stepped lobster-tail occipital neck-guard (stays cleanly above dorsal capes)
    if neck_guard:
        bowl_bot = bowl.P[0]
        C_n = bowl_bot.shape[0]
        angs = np.linspace(0.0, 2.0 * math.pi, C_n, endpoint=False)
        # In forged_skull_bowl, aj=3pi/2 (-sin=1) is posterior occiput!
        d_bk = ((angs - 1.5 * math.pi + math.pi) % (2.0 * math.pi)) - math.pi
        cols_bk = np.nonzero(np.abs(d_bk) <= 0.36 * math.pi)[0]
        if len(cols_bk) >= 5:
            cols_bk = cols_bk[np.argsort(d_bk[cols_bk])]
            base_bk = bowl_bot[cols_bk].copy()
            Q_ng = np.zeros((5, len(cols_bk), 3), dtype=np.float64)
            c_xy = np.array([hc[0], hc[1], 0.0])
            for ri, frac in enumerate(np.linspace(0.0, 1.0, 5)):
                drop_z = 0.020 * frac
                # 3 stepped lobster-tail lames flaring smoothly rearward
                lame_step = 0.0025 * ((frac * 3.0) % 1.0)
                flare_out = 0.020 * (frac ** 1.35) + lame_step
                for j_i in range(len(cols_bk)):
                    u_mid = math.sin((j_i / float(max(len(cols_bk) - 1, 1))) * math.pi)
                    p0 = base_bk[j_i]
                    rad_v = np.array([p0[0] - c_xy[0], p0[1] - c_xy[1], 0.0])
                    rad_v /= max(float(np.linalg.norm(rad_v)), 1e-6)
                    Q_ng[ri, j_i] = p0 - up * (drop_z * (0.65 + 0.35 * u_mid)) + rad_v * (flare_out * (0.55 + 0.45 * u_mid))
            parts.append(solidify_plate_grid(
                f'{gid}_neckguard', Q_ng, tp_m, ref_origin=hc,
                thick=0.0038, rim_lip=0.0015, rigid_joint='Head',
            ))

    if goggles_lens_paint is not None:
        brow_ring = brow_rib.P[len(brow_rib.P) // 2]
        for sgn, tag in ((-1.0, 'L'), (1.0, 'R')):
            best_i = int(np.argmax((brow_ring - hc) @ (fwd * 0.90 + rgt * (sgn * 0.42))))
            p_g = brow_ring[best_i]
            out_g = p_g - hc
            out_g[2] *= 0.25
            out_g /= max(float(np.linalg.norm(out_g)), 1e-6)
            s_g = np.cross(up, out_g)
            s_g /= max(float(np.linalg.norm(s_g)), 1e-6)
            parts.append(rosette(f'{gid}_gog_rim_{tag}', p_g + out_g * 0.004, out_g, s_g, radius=0.018, paint=tp_m, n=12, thick=0.008, rigid_joint='Head'))
            parts.append(rosette(f'{gid}_gog_lens_{tag}', p_g + out_g * 0.008, out_g, s_g, radius=0.013, paint=goggles_lens_paint, n=12, thick=0.006, rigid_joint='Head'))

    # 5. Seated sagittal or transverse centurion/legatus crest (`Gate 2F` seated `-2.0mm` into bowl)
    if crest_paint is not None:
        if transverse:
            hp = bowl.P
            Rh, Ch = hp.shape[:2]
            htris = []
            hverts = hp.reshape(-1, 3)
            for i_r in range(Rh - 1):
                for j_c in range(Ch):
                    j0, j1 = j_c, (j_c + 1) % Ch
                    v00, v10 = i_r * Ch + j0, (i_r + 1) * Ch + j0
                    v11, v01 = (i_r + 1) * Ch + j1, i_r * Ch + j1
                    htris.extend([(v00, v10, v11), (v00, v11, v01)])
            bowl_bvh = core.FastBVH(hverts, np.array(htris, dtype=np.int32))
            c_cr = a + up * (max(bf, 0.58) * h_span)
            r_zen_bowl = float(np.max((hp[-1] - c_cr) @ up))

            def _trans_arc(part_name, cols_t, n_arch_t, phi_root_max, phi_tip_max, h_max, half_th, p_mat):
                mid_t = n_arch_t // 2
                roots = []
                for j in range(cols_t):
                    u_j = (j / float(max(cols_t - 1, 1))) * 2.0 - 1.0
                    phi_r = u_j * phi_root_max
                    d_r = up * math.cos(phi_r) + rgt * math.sin(phi_r)
                    d_r /= max(float(np.linalg.norm(d_r)), 1e-9)
                    # Offset ray origin 3.5mm forward of exact zenith ring hole (`r_cap = 2mm`) so center column hits cleanly
                    t_b = bowl_bvh.ray_cast(c_cr + fwd * 0.0035 + d_r * 0.30, -d_r, maxd=0.28)
                    r_b = (0.30 - float(t_b) - 0.0020) if t_b is not None else (r_zen_bowl - 0.0020)
                    roots.append(c_cr + d_r * r_b)
                Q_t = np.zeros((n_arch_t, cols_t, 3), dtype=np.float64)
                for i_a in range(n_arch_t):
                    if i_a <= mid_t:
                        sgn_fb = 1.0
                        v_a = i_a / float(max(mid_t, 1))
                    else:
                        sgn_fb = -1.0
                        v_a = (n_arch_t - 1 - i_a) / float(max(mid_t, 1))
                    fb_off = sgn_fb * half_th * ((1.0 - 0.82 * (v_a ** 1.4)) if i_a != mid_t else 0.0)
                    for j in range(cols_t):
                        u_j = (j / float(max(cols_t - 1, 1))) * 2.0 - 1.0
                        phi_tip = u_j * phi_tip_max
                        d_tip = up * math.cos(phi_tip) + rgt * math.sin(phi_tip)
                        d_tip /= max(float(np.linalg.norm(d_tip)), 1e-9)
                        h_j = h_max * (0.76 + 0.24 * math.cos(u_j * 0.5 * math.pi))
                        Q_t[i_a, j] = roots[j] + d_tip * (h_j * v_a) + fwd * fb_off
                return Part(part_name, Q_t, False, ['body'] * n_arch_t, p_mat, rigid_joint='Head')

            parts.append(_trans_arc(f'{gid}_crista_rail', 19, 7, 0.44, 0.48, 0.012, 0.0080, tp_m))
            parts.append(_trans_arc(f'{gid}_tcrest', 23, 13, 0.46, 0.94, 0.060, 0.0065, crest_paint))
        else:
            cr_fab = (crest_paint.get('fabric') or '').lower() if isinstance(crest_paint, dict) else ''
            if cr_fab.startswith(('metal.', 'armor.')):
                parts.append(crest(
                    f'{gid}_crest', height=0.042, paint=crest_paint,
                    rows=7, cols=20, sweep=0.012, a0=-0.34, a1=0.92,
                    base_ease=0.017, thick=0.010, host_part=bowl,
                ))
            else:
                parts.append(crest(
                    f'{gid}_crista_rail', height=0.013, paint=tp_m,
                    rows=4, cols=18, sweep=0.006, a0=-0.33, a1=0.93,
                    base_ease=0.017, thick=0.015, host_part=bowl,
                ))
                parts.append(crest(
                    f'{gid}_crest', height=0.060, paint=crest_paint,
                    rows=8, cols=22, sweep=0.020, a0=-0.35, a1=0.95,
                    base_ease=0.018, thick=0.012, host_part=bowl,
                ))

    return parts
