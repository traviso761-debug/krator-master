"""The Tabisti (`tabisti` / *Ibisen* & Reed-Lake — Maghrebi Amazigh + Andean) — Part 1 (Tiers 1–8).

Implements Categories I–III (Terrace & Reed Folk, Artisans & Dredgers, and Terrace/Palisade Martial Units)
across both `mpfb_male` (`m`) and `mpfb_female` (`f`) at 100% procedural Male & Female slot parity:
  1. `peasant`             — Sub-Rim Cataract Terrace & Salt-Rice Cultivator (`5 x 2 = 10` pieces)
  2. `scarp_porter`        — Verge & Furrow Cliff-Switchback Q'epi Porter (`6 x 2 = 12` pieces)
  3. `reed_weaver`         — Reed Lake Totora Boatman & Chakana Weaver (`5 x 2 = 10` pieces)
  4. `trade`               — Mungo & Liikofi Shore-Market Factor (`5 x 2 = 10` pieces)
  5. `dredger`             — Abyssal Brine-Pan & Relic-Container Dredger (`6 x 2 = 12` pieces)
  6. `tin_smith`           — Ibisen Tin-Mirror & Silver Tizerzai Artisan (`6 x 2 = 12` pieces)
  7. `scarp_slinger`       — Cataract-Terrace Warak'a Slinger (`6 x 2 = 12` pieces)
  8. `palisade_halberdier` — Tabisti Palisade & Lower-Verge Toll Halberdier (`6 x 2 = 12` pieces)

Also provides the shared Maghrebi Amazigh × Andean / Reed-Lake 3D sculptural & zero-bleed layer-conforming
helpers imported by `tabisti_abyss_altar.py`.
"""
import math
import numpy as np
from scipy.spatial import cKDTree

from .. import core
from ..core import (
    Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame,
    surface_out, chest_front, assemble_garment,
)
from ..paint import P, B, PN, COTTON, WOOL
from ..types.torso import (
    torso_tube, collar, stand_collar, collar_disc, band, pauldron,
)
from ..types.limbs import limb_tube, trousers, skirt, full_gloves
from ..types.footwear import boots, sandal
from ..types.headgear import (
    head_landmarks_exact, brim, tower_hat, crest, horn, turban,
)
from ..types.accoutrements import (
    blob, tube, tassel, rosette,
)


BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)


# ===========================================================================================================
# SHARED ZERO-BLEED GEOMETRY, CONFORMING & SCULPTURAL HELPERS
# ===========================================================================================================
def _tab_assemble(gid, label, slot, culture, parts, covers_hair=False, covers_face=False, open_torso=False, legged=False):
    """Compile a Tabisti garment piece while preserving `_body`, `made_by`, and face/torso flags."""
    ent = assemble_garment(
        gid, label, slot, culture, parts,
        covers_hair=covers_hair, covers_face=covers_face,
        open_torso=open_torso, legged=legged,
    )
    ent['_body'] = core.BODY_ID
    ent['made_by'] = 'garments'
    if covers_face:
        ent['covers_face'] = True
    if open_torso:
        ent['open_torso'] = True
    return ent


def _head_landmarks():
    """Return `(a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown)` calibrated to `base.glb` eye/brow meshes."""
    return head_landmarks_exact()[:9]


def _tab_occipital_dome(name, paint, f_brow=0.63, f_low=-0.08, high=1.12, ease=0.018, rows=15, n=38, bulge=0.0):
    """Open-brow cranial cap / chullo / turban-liner / helmet bowl wrapping down the rear occiput & nape
    to `f_low = -0.08` while arching above `max(f_eyes + 0.095, 0.62)` across the front brow (`Gate 2E` safe,
    `REAR_SCALP_BALD == 0 px`, `HAIR_IN_CROWN == 0 px`, and safely above `Neck - 2.5 cm` for `Gate 5E`)."""
    a, b, up, bk, left, _fn, f_eyes, _fb, _fc = _head_landmarks()
    H = float(np.linalg.norm(b - a))
    high_use = max(float(high), 1.05)
    ease_use = float(ease)
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.095, 0.62)
    f_low_use = min(float(f_low), -0.08)

    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]

    f_rim = np.full(n, f_low_use, dtype=np.float64)
    half_span = 0.55 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = f_low_use + (f_brow_use - f_low_use) * (w ** 0.78)

    c_eq = a + (b - a) * 0.58
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        h_eq = first_hit(c_eq, d)
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.096) + ease_use
    r_eq = np.array([np.mean([r_eq[(j + dj) % n] for dj in (-2, -1, 0, 1, 2)]) for j in range(n)])

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u_from_bot = 1.0 - (i / float(max(rows - 1, 1)))
        crown_swell = float(bulge) * (math.sin(math.pi * min(1.0, max(0.0, (u_from_bot - 0.16) / 0.74))) ** 0.85)
        for j, d in enumerate(ds):
            f_ij = float(f_rim[j]) + (high_use - float(f_rim[j])) * u_from_bot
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
            Q[i, j] = c_pos + d * r_ij
    apex = b + up * max(0.024, (high_use - 1.0) * H + ease_use * 0.5)
    Q[0] = apex + (Q[0] - apex) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _tab_asym_band(name, paint, f_front0=0.63, f_front1=0.80, f_back0=0.40, f_back1=0.66,
                   ease=0.021, flare=0.008, rows=6, n=38):
    """Headband / turban-coil / tumpline / warak'a sling contoured above the eyeline (`f_front0 >= f_eyes + 0.095`)
    in front while wrapping lower across the rear occiput."""
    a, b, _up, bk, left, _fn, f_eyes, _fb, _fc = _head_landmarks()
    ff0 = max(float(f_front0), float(f_eyes) + 0.095, 0.62)
    ff1 = max(float(f_front1), ff0 + 0.11)
    fb0 = float(f_back0)
    fb1 = max(float(f_back1), fb0 + 0.14)
    angs = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angs]
    w_front = np.array([0.5 - 0.5 * math.cos(an) for an in angs], dtype=np.float64)

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u_top = 1.0 - i / float(max(rows - 1, 1))
        e_cur = max(float(ease), 0.004) + float(flare) * u_top
        for j, d in enumerate(ds):
            wf = float(w_front[j])
            f0_j = fb0 * (1.0 - wf) + ff0 * wf
            f1_j = fb1 * (1.0 - wf) + ff1 * wf
            f_ij = f0_j + (f1_j - f0_j) * u_top
            c = a + (b - a) * f_ij
            c_ray = a + (b - a) * min(max(f_ij, 0.30), 0.90)
            r_hit = first_hit(c_ray, d) or 0.096
            Q[i, j] = c + d * (float(r_hit) + e_cur)
        Q[i] = 0.50 * Q[i] + 0.25 * np.roll(Q[i], 1, axis=0) + 0.25 * np.roll(Q[i], -1, axis=0)
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _dense_surface_pts(host_parts):
    """Build dense subdivided vertex + edge + interior sample cloud across host `Part` grids."""
    if host_parts is None:
        return None
    if not isinstance(host_parts, (list, tuple)):
        host_parts = [host_parts]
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


def _snap_on_part(host_part, target_pt, out_dir=None, offset=0.003):
    """Return the point on dense `host_part` surface closest to `target_pt`, nudged outward by `offset`."""
    surf = _dense_surface_pts(host_part)
    if surf is None or not len(surf):
        surf = host_part.P.reshape(-1, 3)
    tgt = np.asarray(target_pt, dtype=np.float64)
    idx = int(np.argmin(np.linalg.norm(surf - tgt[None, :], axis=1)))
    p = surf[idx].copy()
    if out_dir is None:
        c_ax = spine_at(min(max(float(p[2]), 0.50), core.TOP)) if p[2] < core.NECK[2] + 0.04 else J('Head')
        u = np.array([p[0] - c_ax[0], p[1] - c_ax[1], 0.0], dtype=np.float64)
    else:
        u = np.asarray(out_dir, dtype=np.float64)
    nrm = float(np.linalg.norm(u))
    u = (u / nrm) if nrm > 1e-9 else np.array([0.0, -1.0, 0.0], dtype=np.float64)
    return p + u * float(offset)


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
                if abs(float(mp_pt[0])) >= 0.085 and float(mp_pt[2]) >= SHOULDER - 0.058:
                    d_s, idx_s = slv_tree.query(mp_pt)
                    if float(d_s) < 0.042:
                        sp_v = slv_med[int(idx_s)]
                        c2 = spine_at(min(float(mp_pt[2]), TOP))[:2]
                        dx_m, dy_m = float(mp_pt[0] - c2[0]), float(mp_pt[1] - c2[1])
                        r_m_cur = math.hypot(dx_m, dy_m)
                        r_s_cur = math.hypot(float(sp_v[0] - c2[0]), float(sp_v[1] - c2[1]))
                        if r_m_cur < r_s_cur + 0.0125 and r_m_cur > 1e-6:
                            scale_m = (r_s_cur + 0.0125) / r_m_cur
                            trunk_pt.P[r_m_i, c_m_i, 0] = c2[0] + dx_m * scale_m
                            trunk_pt.P[r_m_i, c_m_i, 1] = c2[1] + dy_m * scale_m
                        if abs(dy_m) < 0.078 and float(mp_pt[2]) < float(sp_v[2]) + 0.0085:
                            trunk_pt.P[r_m_i, c_m_i, 2] = float(sp_v[2]) + 0.0085


def _tab_sleeves(gid, end, ease, paint, ease_end=0.0085, rows=11, n=24, rmax=0.135):
    """Tapered sleeves (`ease=0.017 -> ease_end=0.0085` at wrist) with deep shoulder tuck (`start_back=0.055`)
    so forearm cuffs, bracers, and gauntlets clear them cleanly (`SLEEVE_IN_GLOVE == 0 px`)."""
    out = []
    for side in (L, R):
        a, e, h = J(side + 'Arm'), J(side + 'ForeArm'), J(side + 'Hand')
        if end == 'elbow':
            path = [a, a + (e - a) * 0.90]
            ee = max(float(ease_end), 0.013)
        elif end == 'wrist':
            path = [a, e, e + (h - e) * 0.84]
            ee = min(float(ease_end), 0.009)
        else:
            path = [a, a + (e - a) * float(end)]
            ee = max(float(ease_end), 0.012)
        out.append(limb_tube(
            f'{gid}_sleeve_{side[0]}', None, None, float(ease), paint,
            n=n, rows=rows, ease_end=ee, start_back=0.055,
            path=path, bvh=core.BVH_A, rmax=rmax, role='sleeve', side=side[0],
        ))
    return out


def _cuff_palm_gloves(gid, cuff_p, palm_p, f0=0.56):
    """Paired forearm bracers/cuffs (`+6.8 mm` expansion) or full 5-finger gauntlets/gloves (`+7.2 mm` cuff
    expansion + sealed wrist rim) clearing tapered `0.0085` sleeves with `SLEEVE_IN_GLOVE == 0 px`."""
    if gid.endswith(('_gloves', '_gauntlets')):
        pts = list(full_gloves(gid, cuff_p, palm_p, f0=min(float(f0), 0.56), ease=0.018))
        for pt in pts:
            nm = getattr(pt, 'name', '')
            if '_cuff_' in nm:
                R_c = pt.P.shape[0]
                for r_i in range(R_c):
                    ctr = pt.P[r_i].mean(axis=0)
                    d = pt.P[r_i] - ctr
                    nrm = np.linalg.norm(d, axis=1, keepdims=True)
                    if r_i == R_c - 1:
                        pt.P[r_i] = ctr + d * 0.58
                    elif r_i == R_c - 2:
                        pt.P[r_i] = ctr + d * ((nrm + 0.0035) / np.maximum(nrm, 1e-6))
                    else:
                        pt.P[r_i] = ctr + d * ((nrm + 0.0072) / np.maximum(nrm, 1e-6))
            elif '_palm_' in nm:
                for r_i in (0, 1, 2):
                    ctr = pt.P[r_i].mean(axis=0)
                    d = pt.P[r_i] - ctr
                    nrm = np.linalg.norm(d, axis=1, keepdims=True)
                    pt.P[r_i] = ctr + d * ((nrm + 0.0035) / np.maximum(nrm, 1e-6))
        return pts

    parts = []
    f_start = min(float(f0), 0.56)
    for side in (L, R):
        e, w = J(side + 'ForeArm'), J(side + 'Hand')
        br = limb_tube(f'{gid}_bracer_{side[0]}', e + (w - e) * f_start, e + (w - e) * 0.95,
                       0.0185, cuff_p, n=20, rows=8, side=side[0])
        for r_i in range(br.P.shape[0]):
            ctr = br.P[r_i].mean(axis=0)
            d = br.P[r_i] - ctr
            nrm = np.linalg.norm(d, axis=1, keepdims=True)
            br.P[r_i] = ctr + d * ((nrm + 0.0068) / np.maximum(nrm, 1e-6))
        parts.append(br)
    return parts


def _tab_proud_shawl(name, width, paint, host_parts, drop=0.092, clearance=0.0098):
    """52-col (`468 < 510` verts) proud Andean *lliclla* / Maghrebi *burnous* shoulder-mantle clamped medial
    to acromion (`|x| <= abs(J('LeftArm')[0]) - 0.005`) and conformed `+9.8 mm` proud of `host_parts`
    with `role='band'` + `no_conform=True` (immune to `Idle` neck-pitch clavicle dive & `Hips` bleed)."""
    sh = collar_disc(name, min(float(width), 0.122), paint, drop=min(float(drop), 0.102),
                     rows=9, n=52, scallop=0.0, ease=0.022)
    sh.P[0, :, 2] += 0.006
    sh.P[1, :, 2] += 0.003
    R_s, C_s = sh.P.shape[:2]

    x_acromion = abs(float(J('LeftArm')[0])) - 0.005
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.094 + (x_acromion - 0.094) * (u_r ** 0.75)
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            if abs(px) > x_cap:
                sh.P[r_i, c_i, 0] = math.copysign(x_cap, px)
                c2_cl = spine_at(min(pz, core.TOP))[:2]
                dy_cl = py - float(c2_cl[1])
                if abs(dy_cl) <= 0.068 and pz >= core.SHOULDER - 0.040:
                    ro = np.array([sh.P[r_i, c_i, 0], py, core.TOP + 0.12])
                    hd = first_hit(ro, np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                    if hd is not None:
                        sh.P[r_i, c_i, 2] = (core.TOP + 0.12 - float(hd)) + 0.022

    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.045]
    if surf is not None and len(surf) >= 16:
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
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.12]]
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
                sh.P[r_i, c_i, 2] = min(float(sh.P[r_i, c_i, 2]), core.TOP + 0.008)
        sh.no_conform = True
    sh.cloth = None
    sh.role = 'band'
    sh.rigid_joint = None
    return sh


def _tab_proud_crossed_sash(name, paint, host_parts, width=0.054, clearance=0.0112):
    """64-col, 7-row (`448 < 510` verts) diagonal sling/baldric seated `+11.2 mm` proud of `host_parts`
    with `role='band'` + `no_conform=True` (`SASH_BLEED == 0 px`)."""
    s = band(name, core.WAIST - 0.020, core.SHOULDER + 0.015, width, 0.030, paint, high=math.pi * 0.45, rows=7, n=64)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.045]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        for r_i in range(R_s):
            bolster = 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            clr = float(clearance) + bolster
            for c_i in range(C_s):
                px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
                x_lim = (1.0 - u_sh) * 0.144 + u_sh * 0.106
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
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.095]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.44)
                        if ok.any():
                            proj = float((nb_v[ok] @ u_out).max())
                            s.P[r_i, c_i] = c_ref + u_out * (proj + clr)
                px2, py2, pz2 = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                if pz2 < core.TOP - 0.020:
                    dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_xy = np.array([dx / rc, dy / rc])
                        z_m = np.abs(surf[:, 2] - pz2) <= 0.026
                        if z_m.any():
                            tv = surf[z_m]
                            tv_d = tv[:, :2] - c2[None, :]
                            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.36)
                            if sec.any():
                                r_req = float(tv_r[sec].max()) + clr
                                if rc < r_req:
                                    s.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                    s.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
        s.no_conform = True
    s.role = 'band'
    return s


def _tab_proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0092):
    """52-col, 7-row (`364 < 510` verts) Andean *chumpi* / waist sash seated `+9.2 mm` proud of `host_parts`
    with `role='band'` + `no_conform=True` (`SASH_BLEED == 0 px`)."""
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
    b_pt = torso_tube(name, z0, z1, 0.034, paint, n=52, rows=7, hull_from=z0, role='band')
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.045]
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
                        r_req = float(tv_r[sec].max()) + float(clearance) + bolster
                        b_pt.P[r_i, c_i, 0] = c2[0] + u_dir[0] * r_req
                        b_pt.P[r_i, c_i, 1] = c2[1] + u_dir[1] * r_req
        b_pt.no_conform = True
    b_pt.cloth = None
    b_pt.role = 'band'
    return b_pt


def _tab_proud_front_apron(name, paint, host_parts, length=0.19, ang_half_w=0.28, clearance=0.0118):
    """Closed thin 3D hanging front artisan/dredger apron (`14 x 16 = 224 < 510` verts) conformed `+10.5..12 mm`
    proud outside `host_parts` (`< 15.5 mm` outer face), ending above `CROTCH - 0.01` so it tracks `Spine/Hips`
    cleanly with `role='band'` + `no_conform=True` (`SASH_BLEED == 0 px`)."""
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.045]
    n_rows, n_half = 14, 8
    z_start = core.WAIST - 0.006
    an_ctr = math.pi
    u_angs = np.linspace(-float(ang_half_w), float(ang_half_w), n_half)
    Q_ap = np.zeros((n_rows, 2 * n_half, 3), dtype=np.float64)
    for ri in range(n_rows):
        v = ri / float(n_rows - 1)
        pz = z_start - float(length) * v
        c2 = spine_at(min(pz, core.TOP))[:2]
        w_scale = 0.88 if ri == 0 else (0.96 if ri == n_rows - 1 else (1.0 + 0.05 * v))
        z_m = np.abs(surf[:, 2] - pz) <= 0.026 if (surf is not None and len(surf)) else None
        tv = surf[z_m] if (z_m is not None and z_m.any()) else surf
        tv_d = (tv[:, :2] - c2[None, :]) if (tv is not None and len(tv)) else None
        tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1]) if tv_d is not None else None

        r_surf_cols = []
        dirs_cols = []
        for ua in u_angs:
            ang = an_ctr + ua * w_scale
            u_dir = np.array([math.sin(ang), math.cos(ang)], dtype=np.float64)
            r_base = 0.148
            if tv_d is not None and len(tv_d):
                sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.28)
                if sec.any():
                    r_base = float(tv_r[sec].max())
            r_surf_cols.append(r_base)
            dirs_cols.append(u_dir)

        r_sm = np.array(r_surf_cols, dtype=np.float64)
        r_sm = np.maximum(r_sm, 0.5 * r_sm + 0.25 * np.roll(r_sm, 1) + 0.25 * np.roll(r_sm, -1))
        for jc in range(n_half):
            u_edg = (jc / float(max(n_half - 1, 1))) - 0.5
            edg_round = math.sqrt(max(0.14, 1.0 - (2.0 * u_edg) ** 2))
            thk = (0.0020 if ri in (0, n_rows - 1) else 0.0030) * edg_round
            r_mid = r_sm[jc] + float(clearance)
            u_dir = dirs_cols[jc]
            Q_ap[ri, jc] = [c2[0] + u_dir[0] * (r_mid + thk), c2[1] + u_dir[1] * (r_mid + thk), pz]
            back_idx = 2 * n_half - 1 - jc
            Q_ap[ri, back_idx] = [c2[0] + u_dir[0] * (r_mid - thk), c2[1] + u_dir[1] * (r_mid - thk), pz]

    ap_pt = Part(name, Q_ap, True, ['body'] * n_rows, paint, role='band')
    ap_pt.no_conform = True
    return ap_pt


def _tab_proud_pauldron(name, side, paint, host_parts, reach=0.33, ease=0.025):
    """Pauldron seated `+6.5 mm` proud outside `[trunk, shawl, *slvs]` so inner shoulders never poke through."""
    p = pauldron(name, side, paint, reach=reach, ease=ease, rows=6, n=14)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_p, C_p = p.P.shape[:2]
        p_sh = J(side + 'Arm')
        for ri in range(R_p):
            for ci in range(C_p):
                pt_v = p.P[ri, ci]
                v_out = pt_v - np.array([p_sh[0] * 0.72, p_sh[1], p_sh[2] - 0.028])
                L_o = float(np.linalg.norm(v_out))
                if L_o > 1e-6:
                    u_o = v_out / L_o
                    d_nn, i_nn = tree.query(pt_v, k=min(32, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.065]]
                    if len(nb):
                        nb_v = nb - np.array([p_sh[0] * 0.72, p_sh[1], p_sh[2] - 0.028])[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_o) / np.maximum(nb_L, 1e-6)) >= math.cos(0.42)
                        if ok.any():
                            req = float((nb_v[ok] @ u_o).max()) + 0.0068
                            if L_o < req:
                                p.P[ri, ci] = np.array([p_sh[0] * 0.72, p_sh[1], p_sh[2] - 0.028]) + u_o * req
        p.no_conform = True
    return p


def _mark_rigid_dorsal(parts):
    """Bypass `Rule D_back` (`30 mm` clamp) on all `slot='back'` parts (`no_conform=True`, `role='drape'`)."""
    out = []
    for item in parts:
        if isinstance(item, (list, tuple)):
            out.extend(_mark_rigid_dorsal(item))
        elif item is not None:
            item.no_conform = True
            item.role = 'drape'
            out.append(item)
    return out


def _dorsal_pad(gid, pad_paint, z_offset=-0.015, size=(0.20, 0.042, 0.24), clearance=0.053):
    """Full-footprint `Spine2` dorsal mounting pad seated `clearance = 0.053..0.055` off bare back skin
    with `out = BACK_DIR` (`[0, 1, 0]`) so packs/racks/bucklers/banners never clip coats (`COAT_THROUGH_BACK == 0 px`)."""
    c_sp = spine_at(J('Spine2')[2] + z_offset)
    bp = surface_out(c_sp, BACK_DIR, max(float(clearance), 0.052), bvh=core.BVH_T)
    pad = blob(gid + '_dpad', bp + np.array([0.0, 0.014, 0.0]), size, pad_paint,
               n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    pad.no_conform = True
    pad.role = 'drape'
    return bp, pad


def _mark_trinket_parts(parts):
    for pt in parts:
        pt.no_conform = True
        pt.role = 'trinket'
    return parts


def _tizerzai_fibula(prefix, center, out_vec, side_vec, up_vec, scale, silver_p, gem_p, rigid_joint='Spine2'):
    """Sculpted Amazigh triangular silver *tizerzai* brooch/fibula seated flush against the host cloth."""
    c = np.asarray(center, float)
    out = np.asarray(out_vec, float) / max(np.linalg.norm(out_vec), 1e-9)
    sd = np.asarray(side_vec, float) / max(np.linalg.norm(side_vec), 1e-9)
    up = np.asarray(up_vec, float) / max(np.linalg.norm(up_vec), 1e-9)
    parts = [
        blob(f'{prefix}_plate', c, (0.048 * scale, 0.011 * scale, 0.054 * scale),
             silver_p, n=9, rows=5, out=out, rigid_joint=rigid_joint, role='trinket'),
    ]
    ring_pts = [
        c + out * (0.002 * scale) + sd * (math.cos(th) * 0.024 * scale) + up * (-0.008 * scale + math.sin(th) * 0.024 * scale)
        for th in np.linspace(-0.82 * math.pi, 0.82 * math.pi, 11)
    ]
    parts.append(horn(f'{prefix}_ring', ring_pts, 0.0040 * scale, 0.0040 * scale,
                      silver_p, n=8, rows=11, rigid_joint=rigid_joint, role='trinket'))
    p0 = c + sd * (-0.016 * scale) + up * (-0.028 * scale) + out * (0.002 * scale)
    p1 = c + sd * (0.018 * scale) + up * (0.032 * scale) + out * (0.003 * scale)
    parts.append(horn(f'{prefix}_pin', [p0, c + out * (0.005 * scale), p1],
                      0.0042 * scale, 0.0018 * scale, silver_p, n=7, rows=7,
                      rigid_joint=rigid_joint, role='trinket'))
    parts.append(blob(f'{prefix}_gem', c + out * (0.004 * scale),
                      (0.018 * scale, 0.009 * scale, 0.018 * scale),
                      gem_p, n=8, rows=4, out=out, rigid_joint=rigid_joint, role='trinket'))
    return _mark_trinket_parts(parts)


def _yaz_emblem(prefix, center, out_vec, side_vec, up_vec, radius, paint, rigid_joint='Spine2'):
    """Sculpted 3D Amazigh Tifinagh `ⵣ` (*yaz*) emblem: twin curved side-bars + central horizontal crossbar."""
    c = np.asarray(center, float)
    out = np.asarray(out_vec, float) / max(np.linalg.norm(out_vec), 1e-9)
    sd = np.asarray(side_vec, float) / max(np.linalg.norm(side_vec), 1e-9)
    up = np.asarray(up_vec, float) / max(np.linalg.norm(up_vec), 1e-9)
    r_bar = max(0.0038, radius * 0.11)
    parts = []
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        pts_v = [
            c + out * 0.002 + sd * (sgn * radius * (0.72 + 0.22 * abs(u))) + up * (u * radius * 0.92)
            for u in (-1.0, -0.5, 0.0, 0.5, 1.0)
        ]
        parts.append(horn(f'{prefix}_yaz_{tag}', pts_v, r_bar, r_bar, paint,
                          n=8, rows=7, rigid_joint=rigid_joint, role='trinket'))
    pts_h = [
        c + out * 0.003 + sd * (-radius * 0.76),
        c + out * 0.004,
        c + out * 0.003 + sd * (radius * 0.76),
    ]
    parts.append(horn(f'{prefix}_yaz_bar', pts_h, r_bar, r_bar, paint,
                      n=8, rows=5, rigid_joint=rigid_joint, role='trinket'))
    return _mark_trinket_parts(parts)


def _eight_star_boss(prefix, center, out_vec, side_vec, up_vec, radius, tin_p, gem_p, rigid_joint='Spine2'):
    """Maghrebi 8-pointed *zellige* tin-mirror star medallion with 8 crisp points & central crystal boss."""
    c = np.asarray(center, float)
    out = np.asarray(out_vec, float) / max(np.linalg.norm(out_vec), 1e-9)
    sd = np.asarray(side_vec, float) / max(np.linalg.norm(side_vec), 1e-9)
    up = np.asarray(up_vec, float) / max(np.linalg.norm(up_vec), 1e-9)
    parts = [
        rosette(f'{prefix}_disc', c, out, sd, radius * 0.78, tin_p, n=16, thick=0.009, rigid_joint=rigid_joint),
    ]
    for k in range(8):
        ang = k * (math.pi / 4.0)
        ray_dir = sd * math.cos(ang) + up * math.sin(ang)
        parts.append(horn(
            f'{prefix}_pt{k}',
            [c + out * 0.002 + ray_dir * (radius * 0.22), c + out * 0.003 + ray_dir * radius],
            radius * 0.20, radius * 0.04, tin_p, n=6, rows=4, rigid_joint=rigid_joint, role='trinket',
        ))
    parts.append(blob(f'{prefix}_gem', c + out * 0.006, (radius * 0.52, 0.012, radius * 0.52),
                      gem_p, n=10, rows=4, out=out, rigid_joint=rigid_joint, role='trinket'))
    return _mark_trinket_parts(parts)


def _swoop_horn_pair(prefix, host_part, up_vec, bk_vec, left_vec, f_anchor, span, rise, horn_p, tip_p):
    """Twin sacred Tabisti gilded swoop-and-horn finials rooted directly on `host_part` (`d_host ~ 2 mm`)."""
    a, b, _, _, _ = head_frame()
    c_base = a + (b - a) * f_anchor
    parts = []
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        lat = left_vec * sgn
        d_out = lat * 0.88 - bk_vec * 0.28
        d_out /= np.linalg.norm(d_out)
        root = _snap_on_part(host_part, c_base + d_out * 0.10, d_out, offset=0.001)
        p1 = root + lat * (span * 0.48) + up_vec * (rise * 0.28) - bk_vec * 0.008
        p2 = root + lat * (span * 0.82) + up_vec * (rise * 0.68) - bk_vec * 0.014
        p3 = root + lat * (span * 0.68) + up_vec * rise - bk_vec * 0.018
        parts.append(horn(f'{prefix}_horn_{tag}', [root, p1, p2], 0.013, 0.007,
                          horn_p, n=10, rows=8, rigid_joint='Head'))
        parts.append(horn(f'{prefix}_horntip_{tag}', [p2, p3], 0.0075, 0.0022,
                          tip_p, n=8, rows=5, rigid_joint='Head'))
    return parts


def _chullo_earflaps(gid, ear_p, cord_p):
    """Paired knitted Andean *chullo* ear-flaps contouring down over the temples & ears with yarn tassels."""
    a, b, _up, bk, left = head_frame()
    parts = []
    fs = np.linspace(0.56, 0.04, 7)
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        c_ctr = math.pi + sgn * (0.50 * math.pi)
        Q = []
        for i, fv in enumerate(fs):
            v = i / 6.0
            half_w = 0.24 * (1.0 - 0.72 * (v ** 1.3))
            angs = np.linspace(c_ctr - half_w, c_ctr + half_w, 7)
            c_ray = a + (b - a) * max(fv, 0.34)
            c_cur = a + (b - a) * fv
            row = []
            for an in angs:
                d = bk * math.cos(an) + left * math.sin(an)
                h = first_hit(c_ray, d) or 0.088
                row.append(c_cur + d * (h + 0.019 + 0.004 * v))
            Q.append(row)
        ef = Part(f'{gid}_earflap_{tag}', np.array(Q), False, ['body'] * len(fs), ear_p, rigid_joint='Head')
        parts.append(ef)
        tip_pt = np.mean(ef.P[-1], axis=0)
        parts.append(tassel(f'{gid}_eartassel_{tag}', tip_pt, 0.055, 0.007, cord_p, rigid_joint='Head'))
    return parts


def _koummya_hip(prefix, host_belt, waist_z, sheath_p, hilt_p, side_sgn=-1.0):
    """Curved Maghrebi *koummya* / *tumi*-hilted dagger snapped flush onto `host_belt` (`rigid_joint='Hips'`)."""
    ang0 = math.pi + side_sgn * 0.52
    pts = []
    for dz, da, dr in (
        (0.022, -0.08, 0.004),
        (-0.005, 0.00, 0.005),
        (-0.032, 0.10, 0.006),
        (-0.052, 0.22, 0.007),
        (-0.042, 0.34, 0.008),
    ):
        an = ang0 + side_sgn * da
        d = np.array([math.sin(an), math.cos(an), 0.0])
        tgt = spine_at(waist_z + dz) + d * 0.18
        pts.append(_snap_on_part(host_belt, tgt, d, offset=dr))
    d_h = np.array([math.sin(ang0 - side_sgn * 0.12), math.cos(ang0 - side_sgn * 0.12), 0.0])
    p_hilt = _snap_on_part(host_belt, spine_at(waist_z + 0.030) + d_h * 0.18, d_h, offset=0.005)
    return _mark_trinket_parts([
        horn(f'{prefix}_koummya_sheath', pts, 0.015, 0.005, sheath_p, n=8, rows=9, rigid_joint='Hips', role='trinket'),
        blob(f'{prefix}_koummya_tumi_hilt', p_hilt, (0.034, 0.016, 0.026), hilt_p,
             n=8, rows=4, out=d_h, rigid_joint='Hips', role='trinket'),
    ])


def _chuspa_pouch(prefix, host_belt, waist_z, ang, bag_p):
    """Woven Andean *chuspa* coca/lung-herb pouch snapped flush onto `host_belt` (`rigid_joint='Hips'`)."""
    d = np.array([math.sin(ang), math.cos(ang), 0.0])
    d /= np.linalg.norm(d)
    p_bag = _snap_on_part(host_belt, spine_at(waist_z - 0.014) + d * 0.18, d, offset=0.009)
    pch = blob(f'{prefix}_chuspa', p_bag, (0.070, 0.032, 0.078), bag_p,
               n=10, rows=5, out=d, rigid_joint='Hips', role='trinket')
    pch.no_conform = True
    return pch


# ===========================================================================================================
# TIER 1: `peasant` — Sub-Rim Cataract Terrace & Salt-Rice Cultivator (`5 x 2 = 10` pieces)
# ===========================================================================================================
def _build_peasant(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
    )
    entries = []

    # 1.1 Head: Knitted ear-flap Andean chullo bound by twisted Maghrebi turban strip (`f_low = -0.08`)
    gid_h = f'tab_{sex}_peasant_chullo'
    chullo_p = P('abysslac', 0.05, [
        B('bottom', 0.0, 0.024, 'awayo_stripe', 'saffron', 'liikofiteal', 0.045),
        B('top', 0.0, 0.028, 'steps', 'saltlime', 'abysslac', 0.035),
    ], fabric=WOOL)
    strip_p = P('saltlime', 0.05, [
        B('top', 0.0, 0.008, 'solid', 'atlasindigo'),
        B('bottom', 0.0, 0.008, 'solid', 'peatumber'),
    ], [PN(0.0, 1.0, 'stripes', 'atlasindigo', 'saltlime', 0.028)], fabric=COTTON)
    dome = _tab_occipital_dome(gid_h + '_dome', chullo_p, f_brow=0.63, f_low=-0.08, high=1.10, ease=0.018)
    parts_h = [
        dome,
        _tab_asym_band(gid_h + '_turban_strip', strip_p, f_front0=0.63, f_front1=0.79, f_back0=0.42, f_back1=0.66, ease=0.022),
    ]
    parts_h.extend(_chullo_earflaps(gid_h, chullo_p, P('saffron', 0.05, fabric=WOOL)))
    entries.append(_tab_assemble(
        gid_h, 'Terrace Knitted Chullo & Maghrebi Head-Strip', 'head', 'tabisti', parts_h,
        covers_hair=True, covers_face=False,
    ))

    # 1.2 Torso: Knee-length woven uncu (M, `long: True`) / short anacu + proud lliclla shawl (F) + proud chumpi
    tin_p = P('tinmirror', 0.03, fabric='metal.tin.patchwork')
    lac_gem = P('abysslac', 0.02, fabric='beads.glass')
    chumpi_p = P('abysslac', 0.04, [
        B('top', 0.0, 0.010, 'solid', 'saffron'),
        B('bottom', 0.0, 0.010, 'solid', 'liikofiteal'),
    ], [PN(0.0, 1.0, 'awayo_stripe', 'saffron', 'abysslac', 0.06)], fabric=WOOL)

    if sex == 'm':
        gid_t = 'tab_m_peasant_uncu'
        label_t = 'Salt-Rice Cultivator Woven Uncu & Chumpi Sash'
        uncu_p = P('peatumber', 0.06, [
            B('top', 0.0, 0.020, 'solid', 'abysslac'),
            B('bottom', 0.0, 0.030, 'solid', 'saltlime'),
            B('bottom', 0.030, 0.080, 'awayo_stripe', 'saffron', 'abysslac', 0.06),
        ], [
            PN(0.43, 0.57, 'chakana_tocapu', 'saffron', 'abysslac', 0.14, down=0.38),
            PN(0.41, 0.43, 'solid', 'saltlime', 'peatumber', 1.0, down=0.38),
            PN(0.57, 0.59, 'solid', 'saltlime', 'peatumber', 1.0, down=0.38),
        ], fabric=WOOL)
        trunk = torso_tube(gid_t + '_uncu', TOP - 0.004, KNEE - 0.045, 0.018, uncu_p,
                           n=46, rows=20, hang_from=WAIST - 0.02, flare=0.09,
                           group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
        slvs = _tab_sleeves(gid_t, 'elbow', 0.017,
                            P('saltlime', 0.05, [B('bottom', 0.0, 0.024, 'awayo_stripe', 'abysslac', 'saffron', 0.04)], fabric=COTTON),
                            ease_end=0.014, rows=8)
        _pre_expand_trunk_for_sleeves(trunk, slvs)
        belt_pt = _tab_proud_belt(gid_t + '_chumpi', WAIST - 0.036, WAIST + 0.032, chumpi_p, [trunk])
        pin_c = _snap_on_part(trunk, chest_front(CHEST + 0.055, 0.022, x=0.0), FRONT, offset=0.003)
        parts_t = [
            trunk,
            collar(gid_t + '_collar', P('saltlime', 0.05, [B('top', 0.0, 0.008, 'solid', 'abysslac')], fabric=COTTON),
                   height=0.024, flare=0.006, ease=0.021),
            *slvs,
            belt_pt,
            *_tizerzai_fibula(gid_t + '_pin', pin_c, FRONT, np.array([1.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0]), 0.82, tin_p, lac_gem),
        ]
    else:
        gid_t = 'tab_f_peasant_anacu'
        label_t = 'Terrace Anacu Dress-Tunic, Lliclla Shawl & Twin Tizerzai'
        anacu_p = P('peatumber', 0.05, [
            B('top', 0.0, 0.018, 'solid', 'saltlime'),
            B('bottom', 0.0, 0.030, 'awayo_stripe', 'saffron', 'abysslac', 0.05),
        ], [
            PN(0.42, 0.58, 'chakana_tocapu', 'saffron', 'abysslac', 0.14),
        ], fabric=WOOL)
        lliclla_p = P('saltlime', 0.05, [
            B('bottom', 0.0, 0.032, 'awayo_stripe', 'abysslac', 'liikofiteal', 0.05),
            B('top', 0.0, 0.016, 'solid', 'abysslac'),
        ], fabric=WOOL)
        trunk = torso_tube(gid_t + '_anacu', TOP - 0.004, WAIST - 0.056, 0.022, anacu_p,
                           n=46, rows=15, hull_from=CHEST + 0.02)
        trunk.cloth = None
        slvs = _tab_sleeves(gid_t, 'elbow', 0.017,
                            P('saltlime', 0.05, [B('bottom', 0.0, 0.024, 'solid', 'abysslac')], fabric=COTTON),
                            ease_end=0.014, rows=8)
        _pre_expand_trunk_for_sleeves(trunk, slvs)
        shawl = _tab_proud_shawl(gid_t + '_lliclla_yoke', 0.116, lliclla_p, [trunk], drop=0.096)
        belt_pt = _tab_proud_belt(gid_t + '_chumpi', WAIST - 0.036, WAIST + 0.032, chumpi_p, [trunk])
        parts_t = [trunk, shawl, *slvs, belt_pt]
        for sx_f, tag_f in ((-0.056, 'R'), (0.056, 'L')):
            fc = _snap_on_part([trunk, shawl], chest_front(CHEST + 0.052, 0.028, x=sx_f), FRONT, offset=0.003)
            parts_t.extend(_tizerzai_fibula(
                f'{gid_t}_tizerzai_{tag_f}', fc,
                FRONT, np.array([1.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0]), 0.86, tin_p, lac_gem,
            ))

    parts_t.append(_chuspa_pouch(gid_t, belt_pt, WAIST, 0.72 * math.pi, chumpi_p))
    parts_t.extend(_koummya_hip(gid_t, belt_pt, WAIST, P('brass', 0.03, fabric='metal.bronze'), tin_p, side_sgn=-1.0))
    entries.append(_tab_assemble(gid_t, label_t, 'torso', 'tabisti', parts_t))

    # 1.3 Legs: Wara breeches (M) / Pleated Pollera over terrace breeches (F) (`legged=True`)
    if sex == 'm':
        gid_l = 'tab_m_peasant_wara'
        wara_p = P('saltlime', 0.06, [
            B('bottom', 0.0, 0.024, 'solid', 'peatumber'),
            B('bottom', 0.024, 0.055, 'awayo_stripe', 'abysslac', 'saffron', 0.045),
        ], fabric=COTTON)
        parts_l = trousers(gid_l, wara_p, ease=0.016, ease_end=0.015, cuff=ANKLE + 0.14)
        entries.append(_tab_assemble(gid_l, 'Terrace Cultivator Salt-Lime Wara Breeches', 'legs', 'tabisti', parts_l, legged=True))
    else:
        gid_l = 'tab_f_peasant_pollera'
        under_p = P('saltlime', 0.05, [B('bottom', 0.0, 0.022, 'solid', 'abysslac')], fabric=COTTON)
        pollera_p = P('abysslac', 0.05, [
            B('bottom', 0.0, 0.032, 'solid', 'liikofiteal'),
            B('bottom', 0.032, 0.085, 'awayo_stripe', 'saffron', 'saltlime', 0.055),
            B('top', 0.0, 0.022, 'solid', 'saffron'),
        ], [PN(0.0, 1.0, 'pleated_kilt', 'saffron', 'abysslac', 0.08)], fabric=WOOL)
        parts_l = trousers(gid_l, under_p, ease=0.015, ease_end=0.015, cuff=ANKLE + 0.14)
        parts_l.append(skirt(gid_l + '_pollera', KNEE - 0.03, WAIST + 0.015, pollera_p, ease=0.028, flare=0.11, rows=14, n=42))
        entries.append(_tab_assemble(gid_l, 'Pleated Awayo-Trimmed Pollera & Terrace Breeches', 'legs', 'tabisti', parts_l, legged=True))

    # 1.4 Feet: Vulcanized rubber.tyre ojota terrace sandals
    gid_f = f'tab_{sex}_peasant_ojota'
    sole_f = P('peatumber', 0.05, fabric='rubber.tyre')
    strap_f = P('abysslac', 0.04, [B('top', 0.0, 0.008, 'awayo_stripe', 'saffron', 'abysslac', 0.03)], fabric='leather.buckskin')
    entries.append(_tab_assemble(
        gid_f, 'Vulcanized Rubber Ojota Terrace Sandals', 'feet', 'tabisti',
        sandal(gid_f, sole_f, strap_f, guard=True, laces=1, strap_paint2=P('saltlime', 0.05, fabric=WOOL)),
    ))

    # 1.5 Back: Knotted awayo/q'epi carrying bundle w/ tin-mirror charm on `_dorsal_pad` (zero `pack_straps`)
    gid_b = f'tab_{sex}_peasant_qepi'
    qepi_p = P('abysslac', 0.05, [
        B('top', 0.0, 0.045, 'awayo_stripe', 'saffron', 'liikofiteal', 0.05),
        B('bottom', 0.0, 0.045, 'awayo_stripe', 'saltlime', 'atlasindigo', 0.05),
    ], [
        PN(0.22, 0.78, 'awayo_stripe', 'saffron', 'abysslac', 0.09),
    ], fabric=WOOL)
    bp, dpad = _dorsal_pad(gid_b, qepi_p, z_offset=-0.015, size=(0.20, 0.042, 0.24), clearance=0.053)
    bundle = blob(gid_b + '_bundle', bp + np.array([0.0, 0.045, -0.008]), (0.25, 0.13, 0.28),
                  qepi_p, n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    knot_c = _snap_on_part(bundle, bp + np.array([0.035, 0.070, 0.135]), BACK_DIR, offset=0.004)
    charm_c = _snap_on_part(bundle, bp + np.array([0.0, 0.125, 0.010]), BACK_DIR, offset=0.003)
    parts_b = _mark_rigid_dorsal([
        dpad,
        bundle,
        blob(gid_b + '_top_knot', knot_c, (0.082, 0.050, 0.062),
             P('saffron', 0.05, fabric=WOOL), n=10, rows=5, out=BACK_DIR, rigid_joint='Spine2'),
        rosette(gid_b + '_tin_charm', charm_c, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                0.028, tin_p, n=12, thick=0.008, rigid_joint='Spine2'),
    ])
    entries.append(_tab_assemble(
        gid_b, "Knotted Awayo Q'epi Terrace Carrying Bundle", 'back', 'tabisti', parts_b,
    ))
    return entries


# ===========================================================================================================
# TIER 2: `scarp_porter` — Verge & Furrow Cliff-Switchback Q'epi Porter (`6 x 2 = 12` pieces)
# ===========================================================================================================
def _build_scarp_porter(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
    )
    entries = []

    # 2.1 Head: Chullo (`f_low = -0.08`) + leather forehead tumpline headband (`Gate 2E` safe)
    gid_h = f'tab_{sex}_porter_chullo'
    chullo_p = P('saffron', 0.05, [
        B('bottom', 0.0, 0.024, 'awayo_stripe', 'abysslac', 'liikofiteal', 0.045),
        B('top', 0.0, 0.024, 'chevrons', 'abysslac', 'saffron', 0.035),
    ], fabric=WOOL)
    tump_p = P('leather', 0.04, [
        B('top', 0.0, 0.007, 'solid', 'brass'),
        B('bottom', 0.0, 0.007, 'solid', 'brass'),
    ], fabric='leather.polished')
    parts_h = [
        _tab_occipital_dome(gid_h + '_chullo', chullo_p, f_brow=0.63, f_low=-0.08, high=1.10, ease=0.018),
        _tab_asym_band(gid_h + '_tumpline', tump_p, f_front0=0.63, f_front1=0.77, f_back0=0.40, f_back1=0.62, ease=0.022),
    ]
    parts_h.extend(_chullo_earflaps(gid_h, chullo_p, P('abysslac', 0.05, fabric=WOOL)))
    entries.append(_tab_assemble(
        gid_h, 'Cliff-Porter Knitted Chullo & Leather Tumpline', 'head', 'tabisti', parts_h,
        covers_hair=True, covers_face=False,
    ))

    # 2.2 Torso: Knee-length uncu (M, `long: True`) / hip-tucked uncu (F) + proud burnous shoulder cowl + belt
    gid_t = f'tab_{sex}_porter_uncu'
    uncu_p = P('saffron', 0.05, [
        B('top', 0.0, 0.020, 'solid', 'liikofiteal'),
        B('bottom', 0.0, 0.034, 'awayo_stripe', 'abysslac', 'liikofiteal', 0.05),
    ], [
        PN(0.42, 0.58, 'steps', 'abysslac', 'liikofiteal', 0.11, down=0.40),
    ], fabric='cloth.weave.twill')
    burnous_p = P('liikofiteal', 0.05, [
        B('bottom', 0.0, 0.026, 'solid', 'saffron'),
        B('top', 0.0, 0.016, 'solid', 'saltlime'),
    ], fabric=WOOL)
    belt_p = P('leather', 0.04, [B('top', 0.0, 0.010, 'awayo_stripe', 'saffron', 'abysslac', 0.04)], fabric='leather.polished')

    if sex == 'm':
        trunk = torso_tube(gid_t + '_uncu', TOP - 0.004, KNEE - 0.045, 0.018, uncu_p,
                           n=46, rows=20, hang_from=WAIST - 0.02, flare=0.09,
                           group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    else:
        trunk = torso_tube(gid_t + '_uncu', TOP - 0.004, WAIST - 0.056, 0.022, uncu_p,
                           n=46, rows=15, hull_from=CHEST + 0.02)
        trunk.cloth = None

    slvs = _tab_sleeves(gid_t, 'wrist', 0.017,
                        P('liikofiteal', 0.05, [B('bottom', 0.0, 0.028, 'solid', 'saffron')], fabric='cloth.weave.twill'),
                        ease_end=0.0085, rows=11)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    shawl = _tab_proud_shawl(gid_t + '_burnous_collar', 0.108, burnous_p, [trunk], drop=0.090)
    belt_pt = _tab_proud_belt(gid_t + '_belt', WAIST - 0.036, WAIST + 0.032, belt_p, [trunk])
    parts_t = [trunk, shawl, *slvs, belt_pt]
    if sex == 'f':
        for sx_p, tg_p in ((-0.052, 'R'), (0.052, 'L')):
            fc = _snap_on_part([trunk, shawl], chest_front(CHEST + 0.052, 0.028, x=sx_p), FRONT, offset=0.003)
            parts_t.extend(_tizerzai_fibula(
                f'{gid_t}_fibula_{tg_p}', fc,
                FRONT, np.array([1.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0]), 0.80,
                P('tinmirror', 0.03, fabric='metal.tin.patchwork'), P('abysslac', 0.02, fabric='beads.glass'),
            ))
    parts_t.append(_chuspa_pouch(gid_t, belt_pt, WAIST, 0.68 * math.pi,
                                 P('abysslac', 0.04, [B('bottom', 0.0, 0.02, 'awayo_stripe', 'saffron', 'liikofiteal', 0.04)], fabric=WOOL)))
    d_bell = np.array([-0.82, -0.57, 0.0])
    d_bell /= np.linalg.norm(d_bell)
    p_bell = _snap_on_part(belt_pt, spine_at(WAIST - 0.018) + d_bell * 0.18, d_bell, offset=0.008)
    bell_pt = blob(gid_t + '_mule_bell', p_bell, (0.036, 0.034, 0.046), P('brass', 0.02, fabric='metal.gold'),
                   n=10, rows=5, out=d_bell, rigid_joint='Hips', role='trinket')
    bell_pt.no_conform = True
    parts_t.append(bell_pt)
    entries.append(_tab_assemble(
        gid_t, 'Verge Switchback Uncu & Thrown-Back Burnous Cowl', 'torso', 'tabisti', parts_t,
    ))

    # 2.3 Gloves: Cableway grip-gloves (`+7.2 mm` cuff over tapered sleeve)
    gid_g = f'tab_{sex}_porter_gloves'
    cuff_g = P('liikofiteal', 0.05, [B('top', 0.0, 0.016, 'awayo_stripe', 'saffron', 'abysslac', 0.035)], fabric=WOOL)
    palm_g = P('peatumber', 0.05, fabric='rubber.tyre')
    entries.append(_tab_assemble(
        gid_g, 'Barrel-Cableway Rubberized Grip-Gloves', 'gloves', 'tabisti',
        _cuff_palm_gloves(gid_g, cuff_g, palm_g),
    ))

    # 2.4 Legs: Rugged breeches tapered cleanly at calf (`Gate 7` safe)
    gid_l = f'tab_{sex}_porter_trousers'
    tr_p = P('peatumber', 0.05, [
        B('bottom', 0.0, 0.095, 'awayo_stripe', 'saffron', 'abysslac', 0.045),
        B('top', 0.0, 0.024, 'solid', 'liikofiteal'),
    ], fabric='cloth.weave.twill')
    parts_l = trousers(gid_l, tr_p, ease=0.017, ease_end=0.011, cuff=ANKLE + 0.06)
    if sex == 'f':
        parts_l.append(skirt(gid_l + '_hipwrap', CROTCH - 0.06, WAIST + 0.015,
                             P('abysslac', 0.05, [B('bottom', 0.0, 0.028, 'awayo_stripe', 'saffron', 'liikofiteal', 0.045)], fabric=WOOL),
                             ease=0.026, flare=0.06, rows=10, n=40))
    entries.append(_tab_assemble(
        gid_l, 'Cliff-Switchback Twill Breeches & Wool Calf-Warmers', 'legs', 'tabisti', parts_l, legged=True,
    ))

    # 2.5 Feet: Rubber-soled cliff boots w/ striped wool wraps (`Gate 7B` snug collar)
    gid_f = f'tab_{sex}_porter_boots'
    sole_f = P('soot', 0.05, fabric='rubber.tyre')
    up_f = P('leather', 0.05, [
        B('top', 0.0, 0.042, 'awayo_stripe', 'saffron', 'abysslac', 0.04),
        B('bottom', 0.0, 0.030, 'solid', 'peatumber'),
    ], fabric='leather.buckskin')
    entries.append(_tab_assemble(
        gid_f, 'Rubber-Lugged Cliff Boots & Knitted Calf-Wraps', 'feet', 'tabisti',
        boots(gid_f, sole_f, up_f, top=0.50, wraps=3, wrap_paint=P('abysslac', 0.04, fabric=WOOL), ease_top=0.024),
    ))

    # 2.6 Back: Slatted reed-and-awayo cliff-freight rack on `_dorsal_pad` (zero `pack_straps`)
    gid_b = f'tab_{sex}_porter_rack'
    reed_p = P('totorareed', 0.06, [B('top', 0.0, 0.04, 'stripes', 'abysslac', 'totorareed', 0.02)], fabric='straw.reed.plaited')
    bale_p = P('abysslac', 0.05, [
        B('top', 0.0, 0.04, 'awayo_stripe', 'saffron', 'liikofiteal', 0.05),
        B('bottom', 0.0, 0.04, 'awayo_stripe', 'saltlime', 'abysslac', 0.05),
    ], [PN(0.15, 0.85, 'awayo_stripe', 'saffron', 'liikofiteal', 0.08)], fabric=WOOL)
    amph_p = P('terracotta', 0.04, [
        B('top', 0.0, 0.035, 'solid', 'abysslac'),
        B('bottom', 0.0, 0.030, 'steps', 'saltlime', 'abysslac', 0.035),
    ], fabric='leather.polished')
    bp, dpad = _dorsal_pad(gid_b, reed_p, z_offset=-0.015, size=(0.22, 0.042, 0.28), clearance=0.054)
    bale = blob(gid_b + '_awayo_bale', bp + np.array([0.0, 0.045, 0.015]), (0.24, 0.13, 0.33),
                bale_p, n=16, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    raw_b = [dpad, bale]
    for sd_r, tg_r in ((-1.0, 'R'), (1.0, 'L')):
        rx = sd_r * 0.105
        raw_b.append(tube(f'{gid_b}_rail_{tg_r}',
                          [bp + np.array([rx, 0.034, 0.25]), bp + np.array([rx, 0.034, -0.16])],
                          0.015, reed_p, n=10, rigid_joint='Spine2'))
        ac = _snap_on_part(bale, bp + np.array([sd_r * 0.060, 0.095, 0.145]), BACK_DIR, offset=0.008)
        raw_b.append(blob(f'{gid_b}_amphora_{tg_r}', ac, (0.090, 0.082, 0.165),
                          amph_p, n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2'))
    for idx_s, zs_r in enumerate((-0.12, 0.04, 0.22)):
        raw_b.append(tube(f'{gid_b}_slat_{idx_s}',
                          [bp + np.array([-0.112, 0.036, zs_r]), bp + np.array([0.112, 0.036, zs_r])],
                          0.012, reed_p, n=8, rigid_joint='Spine2'))
    rope_c = _snap_on_part(bale, bp + np.array([0.0, 0.115, -0.055]), BACK_DIR, offset=0.006)
    rope_pts = [
        rope_c + np.array([math.cos(2.0 * math.pi * k / 12.0) * 0.058, 0.005 * (k / 24.0 - 0.5),
                           math.sin(2.0 * math.pi * k / 12.0) * 0.062])
        for k in range(25)
    ]
    raw_b.append(horn(gid_b + '_rope_coil', rope_pts, 0.012, 0.012,
                      P('sand', 0.06, fabric='straw.reed.plaited'), n=8, rows=25, rigid_joint='Spine2'))
    yaz_c = _snap_on_part(bale, bp + np.array([0.0, 0.135, 0.055]), BACK_DIR, offset=0.005)
    tin_p = P('tinmirror', 0.02, fabric='metal.tin.patchwork')
    raw_b.append(rosette(gid_b + '_charm_disc', yaz_c, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                         0.036, P('abysslac', 0.04, fabric='leather.polished'), n=14, thick=0.008, rigid_joint='Spine2'))
    raw_b.extend(_yaz_emblem(gid_b, yaz_c + BACK_DIR * 0.006, BACK_DIR, np.array([1.0, 0.0, 0.0]),
                             np.array([0.0, 0.0, 1.0]), 0.028, tin_p, rigid_joint='Spine2'))
    entries.append(_tab_assemble(
        gid_b, 'Towering Totora-Reed & Awayo Cliff-Freight Rack', 'back', 'tabisti', _mark_rigid_dorsal(raw_b),
    ))
    return entries


# ===========================================================================================================
# TIER 3: `reed_weaver` — Reed Lake Totora Boatman & Chakana Weaver (`5 x 2 = 10` pieces)
# ===========================================================================================================
def _build_reed_weaver(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
    )
    a, b, up, bk, left, _fn, f_eyes, *_ = _head_landmarks()
    entries = []

    # 3.1 Head: Flat-brimmed woven totora-reed & wool pom-pom montera-Jbala hat (`covers_hair=True`, `f_low = -0.08`)
    gid_h = f'tab_{sex}_weaver_montera'
    reed_p = P('totorareed', 0.06, [
        B('bottom', 0.0, 0.024, 'chakana_red', 'abysslac', 'saltlime', 0.045),
        B('top', 0.0, 0.018, 'solid', 'liikofiteal'),
    ], fabric='straw.reed.plaited')
    f_brim_safe = max(0.64, float(f_eyes) + 0.105)
    hat_dome = _tab_occipital_dome(gid_h + '_crown', reed_p, f_brow=f_brim_safe - 0.01, f_low=-0.08, high=1.10, ease=0.018)
    hat_brim = brim(gid_h + '_brim', f_brim_safe, 0.132, reed_p, ease=0.018, rows=6, n=40, droop=0.0, lift=0.016)
    hat_brim.rigid_joint = 'Head'
    parts_h = [
        hat_dome,
        hat_brim,
        _tab_asym_band(gid_h + '_band', P('abysslac', 0.04, [B('top', 0.0, 0.008, 'solid', 'saffron')], fabric=WOOL),
                       f_front0=f_brim_safe, f_front1=f_brim_safe + 0.14, f_back0=0.56, f_back1=0.74, ease=0.021),
    ]
    outer_ring = hat_brim.P[-1]
    for k_pm in range(8):
        idx_pm = (k_pm * len(outer_ring)) // 8
        pom_col = 'abysslac' if (k_pm % 2 == 0) else 'liikofiteal'
        parts_h.append(blob(f'{gid_h}_pom_{k_pm}', outer_ring[idx_pm],
                            (0.024, 0.024, 0.022), P(pom_col, 0.06, fabric=WOOL),
                            n=8, rows=4, out=up, rigid_joint='Head'))
    entries.append(_tab_assemble(
        gid_h, 'Reed Lake Totora-Reed & Pom-Pom Montera Hat', 'head', 'tabisti', parts_h,
        covers_hair=True, covers_face=False,
    ))

    # 3.2 Torso: Central chakana-panel tunic (`KNEE - 0.045` on M, hip-tucked on F) + proud sash
    gid_t = f'tab_{sex}_weaver_tunic'
    tun_p = P('abysslac', 0.05, [
        B('top', 0.0, 0.022, 'solid', 'totorareed'),
        B('bottom', 0.0, 0.034, 'awayo_stripe', 'totorareed', 'liikofiteal', 0.05),
    ], [
        PN(0.39, 0.61, 'chakana_red', 'saltlime', 'abysslac', 0.14),
        PN(0.36, 0.39, 'solid', 'liikofiteal', 'abysslac', 1.0),
        PN(0.61, 0.64, 'solid', 'liikofiteal', 'abysslac', 1.0),
    ], fabric=WOOL)
    sash_p = P('liikofiteal', 0.04, [
        B('top', 0.0, 0.010, 'solid', 'totorareed'),
        B('bottom', 0.0, 0.010, 'solid', 'saltlime'),
    ], [PN(0.0, 1.0, 'fret', 'saltlime', 'liikofiteal', 0.05)], fabric=WOOL)

    if sex == 'm':
        trunk = torso_tube(gid_t + '_tunic', TOP - 0.004, KNEE - 0.045, 0.019, tun_p,
                           n=46, rows=20, hang_from=WAIST - 0.02, flare=0.10,
                           group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    else:
        trunk = torso_tube(gid_t + '_tunic', TOP - 0.004, WAIST - 0.056, 0.022, tun_p,
                           n=46, rows=15, hull_from=CHEST + 0.02)
        trunk.cloth = None

    slvs = _tab_sleeves(gid_t, 'elbow', 0.017,
                        P('liikofiteal', 0.05, [
                            B('top', 0.0, 0.068, 'solid', 'abysslac'),
                            B('bottom', 0.0, 0.028, 'chakana_red', 'saltlime', 'abysslac', 0.045),
                        ], fabric=COTTON),
                        ease_end=0.014, rows=8)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    belt_pt = _tab_proud_belt(gid_t + '_sash', WAIST - 0.036, WAIST + 0.032, sash_p, [trunk])
    parts_t = [
        trunk,
        collar(gid_t + '_reed_collar', P('totorareed', 0.05, fabric='straw.reed.plaited'),
               height=0.024, flare=0.008, ease=0.021),
        *slvs,
        belt_pt,
    ]
    shawl_hosts = [trunk]
    if sex == 'f':
        shawl_p = P('liikofiteal', 0.05, [B('bottom', 0.0, 0.030, 'chakana_terra', 'totorareed', 'abysslac', 0.05)], fabric=WOOL)
        shawl = _tab_proud_shawl(gid_t + '_shawl', 0.092, shawl_p, [trunk], drop=0.082)
        parts_t.append(shawl)
        shawl_hosts.append(shawl)
    tin_p = P('tinmirror', 0.02, fabric='metal.tin.patchwork')
    fish_c = _snap_on_part(shawl_hosts, chest_front(CHEST + 0.048, 0.026, x=0.0), FRONT, offset=0.003)
    fish_pt = blob(gid_t + '_fish_sign', fish_c, (0.050, 0.011, 0.024),
                   tin_p, n=10, rows=4, out=FRONT, rigid_joint='Spine2', role='trinket')
    fish_pt.no_conform = True
    parts_t.append(fish_pt)
    d_sh = np.array([0.78, -0.62, 0.0])
    d_sh /= np.linalg.norm(d_sh)
    p_sh = _snap_on_part(belt_pt, spine_at(WAIST - 0.010) + d_sh * 0.18, d_sh, offset=0.006)
    shuttle = tube(gid_t + '_loom_shuttle',
                   [p_sh + np.array([0.0, 0.0, 0.062]), p_sh - np.array([0.0, 0.0, 0.062])],
                   0.010, P('bone', 0.03, [B('top', 0.0, 0.02, 'solid', 'abysslac')], fabric='leather.polished'),
                   n=8, rigid_joint='Hips')
    shuttle.no_conform = True
    shuttle.role = 'trinket'
    parts_t.append(shuttle)
    entries.append(_tab_assemble(
        gid_t, 'Reed Lake Chakana-Panel Tunic & Fish-Sign Pin', 'torso', 'tabisti', parts_t,
    ))

    # 3.3 Legs: Rolled marsh-wading breeches (M) / Chakana marsh-skirt over wading breeches (F)
    gid_l = f'tab_{sex}_weaver_breeches'
    br_p = P('liikofiteal', 0.05, [
        B('bottom', 0.0, 0.032, 'solid', 'totorareed'),
        B('bottom', 0.032, 0.065, 'chakana_red', 'saltlime', 'abysslac', 0.045),
    ], fabric=COTTON)
    parts_l = trousers(gid_l, br_p, ease=0.013, ease_end=0.015, bag=0.0, cuff=ANKLE + 0.16)
    if sex == 'f':
        sk_p = P('abysslac', 0.05, [
            B('bottom', 0.0, 0.050, 'chakana_red', 'saltlime', 'liikofiteal', 0.055),
            B('top', 0.0, 0.020, 'solid', 'totorareed'),
        ], fabric=WOOL)
        parts_l.append(skirt(gid_l + '_marsh_skirt', KNEE - 0.01, WAIST + 0.015, sk_p, ease=0.027, flare=0.09, rows=12, n=40))
    entries.append(_tab_assemble(
        gid_l, 'Reed Lake Rolled Marsh-Wading Breeches', 'legs', 'tabisti', parts_l, legged=True,
    ))

    # 3.4 Feet: Braided totora/rubber marsh sandals
    gid_f = f'tab_{sex}_weaver_sandals'
    entries.append(_tab_assemble(
        gid_f, 'Braided Totora-Reed & Rubber Boatman Sandals', 'feet', 'tabisti',
        sandal(gid_f, P('peatumber', 0.05, fabric='rubber.tyre'),
               P('totorareed', 0.05, fabric='straw.reed.plaited'),
               guard=True, laces=2, strap_paint2=P('abysslac', 0.04, fabric=WOOL)),
    ))

    # 3.5 Back: Wicker fish-creel basket & rolled mat-reed paper scrolls on `_dorsal_pad` (zero `pack_straps`)
    gid_b = f'tab_{sex}_weaver_creel'
    creel_p = P('totorareed', 0.06, [
        B('top', 0.0, 0.038, 'solid', 'liikofiteal'),
        B('bottom', 0.0, 0.032, 'chakana_terra', 'abysslac', 'totorareed', 0.045),
    ], [PN(0.0, 1.0, 'net_mesh', 'peatumber', 'totorareed', 0.05)], fabric='straw.reed.plaited')
    scroll_p = P('saltlime', 0.04, [
        B('top', 0.0, 0.025, 'solid', 'abysslac'),
        B('bottom', 0.0, 0.025, 'solid', 'liikofiteal'),
    ], fabric='cloth.plain')
    bp, dpad = _dorsal_pad(gid_b, creel_p, z_offset=-0.015, size=(0.20, 0.042, 0.24), clearance=0.053)
    creel = blob(gid_b + '_creel', bp + np.array([-0.015, 0.044, -0.015]), (0.21, 0.12, 0.26),
                 creel_p, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    lid_c = _snap_on_part(creel, bp + np.array([-0.015, 0.048, 0.120]), np.array([0.0, 0.0, 1.0]), offset=0.003)
    raw_b = [
        dpad,
        creel,
        blob(gid_b + '_creel_lid', lid_c, (0.16, 0.095, 0.042),
             P('liikofiteal', 0.05, fabric='straw.reed.plaited'), n=12, rows=4,
             out=np.array([0.0, 0.0, 1.0]), rigid_joint='Spine2'),
    ]
    for idx_sc, dx_sc in enumerate((-0.045, 0.015, 0.075)):
        sc_c = _snap_on_part(creel, bp + np.array([dx_sc, 0.105, 0.040]), BACK_DIR, offset=0.010)
        raw_b.append(tube(f'{gid_b}_reed_scroll_{idx_sc}',
                          [sc_c + np.array([0.015, 0.0, 0.125]), sc_c - np.array([0.015, 0.0, 0.125])],
                          0.019, scroll_p, n=10, rigid_joint='Spine2'))
    entries.append(_tab_assemble(
        gid_b, 'Wicker Fish-Creel & Rolled Mat-Reed Paper Scrolls', 'back', 'tabisti', _mark_rigid_dorsal(raw_b),
    ))
    return entries


# ===========================================================================================================
# TIER 4: `trade` — Mungo & Liikofi Shore-Market Factor (`5 x 2 = 10` pieces)
# ===========================================================================================================
def _build_trade(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
    )
    a, b, up, bk, left, _fn, _fe, f_brow, _fc = _head_landmarks()
    entries = []
    silver_p = P('silver', 0.02, fabric='metal.iron')
    cerul_p = P('altarcerulean', 0.02, fabric='glass.moonglass.leaded')

    # 4.1 Head: Indigo tagelmust turban over crimson occipital skullcap (`f_low = -0.08`) w/ silver tizerzai brooch
    gid_h = f'tab_{sex}_trade_tagelmust'
    chullo_cap = P('abysslac', 0.04, [B('bottom', 0.0, 0.020, 'solid', 'saffron')], fabric=WOOL)
    tag_base = P('atlasindigo', 0.04, [
        B('top', 0.0, 0.020, 'stripes', 'saffron', 'atlasindigo', 0.025),
        B('bottom', 0.0, 0.018, 'solid', 'liikofiteal'),
    ], fabric=COTTON)
    tag_wrap = P('atlasindigo', 0.04, [
        B('top', 0.0, 0.008, 'solid', 'saffron'),
        B('bottom', 0.0, 0.008, 'solid', 'abysslac'),
    ], fabric=COTTON)
    under_cap = _tab_occipital_dome(gid_h + '_under_chullo', chullo_cap, f_brow=0.63, f_low=-0.08, high=1.06, ease=0.017)
    t_parts = turban(gid_h + '_tagelmust', tag_base, wrap_paint=tag_wrap, size=0.65, ribbons=3)
    for tp in t_parts:
        tp.rigid_joint = 'Head'
    parts_h = [under_cap, *t_parts]
    brow_pt = _snap_on_part(t_parts[0], a + (b - a) * (f_brow + 0.14) - bk * 0.12, -bk, offset=0.003)
    parts_h.extend(_tizerzai_fibula(gid_h + '_brooch', brow_pt, -bk, left, up, 0.78, silver_p, cerul_p, rigid_joint='Head'))
    entries.append(_tab_assemble(
        gid_h, 'Shore-Factor Indigo Tagelmust & Silver Tizerzai', 'head', 'tabisti', parts_h,
        covers_hair=True, covers_face=False,
    ))

    # 4.2 Torso: Single-wall open-front Maghrebi jellaba framing verdigris-gold tocapu waistcoat + proud selham yoke & belt
    gid_t = f'tab_{sex}_trade_jellaba'
    jellaba_p = P('atlasindigo', 0.04, [
        B('top', 0.0, 0.020, 'solid', 'saffron'),
        B('bottom', 0.0, 0.032, 'solid', 'saffron'),
        B('bottom', 0.032, 0.088, 'zellij_star', 'liikofiteal', 'abysslac', 0.075),
    ], [
        PN(0.39, 0.61, 'zellij_star', 'gold', 'liikofiteal', 0.12),
        PN(0.36, 0.39, 'solid', 'saffron', 'atlasindigo', 1.0),
        PN(0.61, 0.64, 'solid', 'saffron', 'atlasindigo', 1.0),
    ], fabric=WOOL)
    selham_p = P('atlasindigo', 0.04, [
        B('bottom', 0.0, 0.028, 'awayo_stripe', 'saffron', 'abysslac', 0.05),
        B('top', 0.0, 0.016, 'solid', 'gold'),
    ], fabric=WOOL)
    sash_p = P('abysslac', 0.04, [
        B('top', 0.0, 0.010, 'solid', 'gold'),
        B('bottom', 0.0, 0.010, 'solid', 'liikofiteal'),
    ], [PN(0.0, 1.0, 'chakana_red', 'gold', 'abysslac', 0.06)], fabric='cloth.silk')
    hem_z = (KNEE - 0.06) if sex == 'm' else (KNEE - 0.08)

    trunk = torso_tube(gid_t + '_jellaba', TOP - 0.004, hem_z, 0.018, jellaba_p,
                       n=48, rows=21, hang_from=WAIST - 0.02, flare=0.12,
                       group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    slvs = _tab_sleeves(gid_t, 'wrist', 0.017,
                        P('atlasindigo', 0.04, [
                            B('bottom', 0.0, 0.026, 'solid', 'saffron'),
                            B('bottom', 0.026, 0.062, 'zellij_star', 'gold', 'liikofiteal', 0.05),
                        ], fabric=WOOL),
                        ease_end=0.009, rows=11)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    shawl = _tab_proud_shawl(gid_t + '_selham_yoke', 0.092, selham_p, [trunk], drop=0.082)
    belt_pt = _tab_proud_belt(gid_t + '_sash', WAIST - 0.036, WAIST + 0.032, sash_p, [trunk])
    parts_t = [
        trunk,
        collar(gid_t + '_collar', P('liikofiteal', 0.04, [B('top', 0.0, 0.008, 'solid', 'gold')], fabric='cloth.silk'),
               height=0.028, flare=0.008, ease=0.021),
        shawl,
        *slvs,
        belt_pt,
    ]
    copal_p = P('amber', 0.02, fabric='beads.glass')
    for k_b in range(13):
        u_b = k_b / 12.0
        ang_b = (u_b - 0.5) * 0.85 * math.pi
        bx = math.sin(ang_b) * 0.076
        bz = (TOP - 0.024) - math.cos(ang_b) * 0.082
        p_bd = _snap_on_part([trunk, shawl], chest_front(bz, 0.028, x=bx), FRONT, offset=0.003)
        bd = blob(f'{gid_t}_copal_{k_b}', p_bd, (0.014, 0.011, 0.014), copal_p,
                  n=8, rows=4, out=FRONT, rigid_joint='Spine2', role='trinket')
        bd.no_conform = True
        parts_t.append(bd)
    if sex == 'f':
        for sx_f, tg_f in ((-0.056, 'R'), (0.056, 'L')):
            fc = _snap_on_part([trunk, shawl], chest_front(CHEST + 0.055, 0.028, x=sx_f), FRONT, offset=0.003)
            parts_t.extend(_tizerzai_fibula(
                f'{gid_t}_tizerzai_{tg_f}', fc,
                FRONT, np.array([1.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0]), 0.84, silver_p, cerul_p,
            ))
    d_sc = np.array([0.80, -0.60, 0.0])
    d_sc /= np.linalg.norm(d_sc)
    p_sc = _snap_on_part(belt_pt, spine_at(WAIST - 0.012) + d_sc * 0.18, d_sc, offset=0.006)
    brass_p = P('brass', 0.02, fabric='metal.gold')
    parts_t.extend(_mark_trinket_parts([
        tube(gid_t + '_scale_beam',
             [p_sc + np.array([0.0, 0.0, 0.046]), p_sc - np.array([0.0, 0.0, 0.046])],
             0.008, brass_p, n=8, rigid_joint='Hips'),
        rosette(gid_t + '_scale_pan', p_sc - np.array([0.0, 0.0, 0.034]),
                d_sc, FRONT, 0.024, brass_p, n=12, thick=0.007, rigid_joint='Hips'),
    ]))
    parts_t.extend(_koummya_hip(gid_t, belt_pt, WAIST, silver_p, brass_p, side_sgn=-1.0))
    entries.append(_tab_assemble(
        gid_t, 'Mungo Factor Open Jellaba, Tocapu Waistcoat & Scales', 'torso', 'tabisti', parts_t,
    ))

    # 4.3 Legs: Indigo serouel trousers tapered at ankle for babouche boots (`Gate 7` safe)
    gid_l = f'tab_{sex}_trade_serouel'
    ser_p = P('atlasindigo', 0.04, [
        B('bottom', 0.0, 0.026, 'solid', 'saffron'),
        B('bottom', 0.026, 0.068, 'chakana_red', 'saffron', 'abysslac', 0.05),
    ], fabric=COTTON)
    entries.append(_tab_assemble(
        gid_l, 'Mungo Market Indigo Serouel Trousers', 'legs', 'tabisti',
        trousers(gid_l, ser_p, ease=0.020, ease_end=0.012, bag=0.024, cuff=ANKLE + 0.06),
        legged=True,
    ))

    # 4.4 Feet: Saffron & crimson babouche-toe market boots
    gid_f = f'tab_{sex}_trade_babouche'
    sole_f = P('leather', 0.05, [B('top', 0.0, 0.010, 'solid', 'gold')], fabric='leather.polished')
    up_f = P('saffron', 0.04, [
        B('top', 0.0, 0.035, 'solid', 'abysslac'),
        B('bottom', 0.0, 0.028, 'zellij_star', 'liikofiteal', 'abysslac', 0.035),
    ], fabric='leather.polished')
    entries.append(_tab_assemble(
        gid_f, 'Saffron & Lac-Crimson Babouche Market Boots', 'feet', 'tabisti',
        boots(gid_f, sole_f, up_f, top=0.38, ease_top=0.023),
    ))

    # 4.5 Back: Zellige-tooled ledger satchel & rolled awayo cloth bolts on `_dorsal_pad` (zero `pack_straps`)
    gid_b = f'tab_{sex}_trade_satchel'
    case_p = P('saddle', 0.04, [
        B('top', 0.0, 0.032, 'solid', 'brass'),
        B('bottom', 0.0, 0.028, 'solid', 'abysslac'),
    ], [PN(0.14, 0.86, 'zellij_star', 'gold', 'atlasindigo', 0.09)], fabric='leather.polished')
    bolt_a = P('abysslac', 0.04, [B('top', 0.0, 0.04, 'awayo_stripe', 'saffron', 'liikofiteal', 0.05)],
               [PN(0.0, 1.0, 'awayo_stripe', 'saffron', 'abysslac', 0.07)], fabric=WOOL)
    bolt_b = P('liikofiteal', 0.04, [B('top', 0.0, 0.04, 'chakana_red', 'saltlime', 'abysslac', 0.05)],
               [PN(0.0, 1.0, 'chakana_red', 'saltlime', 'liikofiteal', 0.07)], fabric=WOOL)
    bp, dpad = _dorsal_pad(gid_b, case_p, z_offset=-0.018, size=(0.21, 0.042, 0.24), clearance=0.054)
    satchel = blob(gid_b + '_zellige_satchel', bp + np.array([0.0, 0.043, -0.020]), (0.24, 0.10, 0.24),
                   case_p, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    raw_b = [
        dpad,
        satchel,
        tube(gid_b + '_awayo_bolt_top',
             [bp + np.array([-0.135, 0.052, 0.110]), bp + np.array([0.135, 0.052, 0.110])],
             0.034, bolt_a, n=12, rigid_joint='Spine2'),
        tube(gid_b + '_chakana_bolt_bot',
             [bp + np.array([-0.125, 0.050, -0.138]), bp + np.array([0.125, 0.050, -0.138])],
             0.030, bolt_b, n=12, rigid_joint='Spine2'),
    ]
    entries.append(_tab_assemble(
        gid_b, 'Zellige-Tooled Ledger Satchel & Awayo Cloth Bolts', 'back', 'tabisti', _mark_rigid_dorsal(raw_b),
    ))
    return entries


# ===========================================================================================================
# TIER 5: `dredger` — Abyssal Brine-Pan & Relic-Container Dredger (`6 x 2 = 12` pieces)
# ===========================================================================================================
def _build_dredger(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
    )
    a, b, up, bk, left, _fn, _fe, f_brow, _fc = _head_landmarks()
    entries = []
    tin_p = P('tinmirror', 0.03, [B('top', 0.0, 0.04, 'tin_patchwork', 'tinmirror', 'iron', 0.06)], fabric='metal.tin.patchwork')
    rub_p = P('soot', 0.05, [B('bottom', 0.0, 0.025, 'solid', 'liikofiteal')], fabric='rubber.tyre')

    # 5.1 Head: Salt-crusted verdigris headwrap (`f_low = -0.08`) + bottle-bottom brine goggles on brow
    gid_h = f'tab_{sex}_dredger_wrap'
    wrap_p = P('liikofiteal', 0.06, [
        B('bottom', 0.0, 0.024, 'solid', 'saltlime'),
        B('top', 0.0, 0.028, 'stripes', 'saltlime', 'liikofiteal', 0.024),
    ], [PN(0.35, 0.65, 'tifinagh_lime', 'saltlime', 'liikofiteal', 0.06)], fabric=COTTON)
    dome_h = _tab_occipital_dome(gid_h + '_crown', wrap_p, f_brow=0.63, f_low=-0.08, high=1.10, ease=0.018)
    band_h = _tab_asym_band(gid_h + '_brow_wrap', wrap_p, f_front0=0.63, f_front1=0.82, f_back0=0.38, f_back1=0.66, ease=0.021)
    parts_h = [dome_h, band_h]

    gog_p = P('altarcerulean', 0.02, [
        B('top', 0.0, 0.010, 'solid', 'tinmirror'),
        B('bottom', 0.0, 0.010, 'solid', 'copper'),
    ], fabric='glass.moonglass.leaded')
    c_gog = a + (b - a) * (f_brow + 0.07)
    g_pts = []
    for sd_g, tg_g in ((-1.0, 'R'), (1.0, 'L')):
        d_g = -bk + left * (0.22 * sd_g)
        d_g /= np.linalg.norm(d_g)
        p_g = _snap_on_part(band_h, c_gog + d_g * 0.11, d_g, offset=0.003)
        g_pts.append(p_g)
        parts_h.append(blob(f'{gid_h}_bottle_goggle_{tg_g}', p_g, (0.044, 0.022, 0.040),
                            gog_p, n=14, rows=5, out=d_g, rigid_joint='Head'))
    parts_h.append(horn(gid_h + '_goggle_bridge', g_pts, 0.006, 0.006, tin_p, n=6, rows=4, rigid_joint='Head'))
    entries.append(_tab_assemble(
        gid_h, 'Salt-Crusted Verdigris Wrap & Bottle-Bottom Brine Goggles', 'head', 'tabisti', parts_h,
        covers_hair=True, covers_face=False,
    ))

    # 5.2 Torso: Knee-length vulcanized rubber & riveted tin-patchwork tunic (`long: True`) + proud front salvage apron & belt
    gid_t = f'tab_{sex}_dredger_tunic'
    dredge_tun_p = P('soot', 0.05, [
        B('top', 0.0, 0.024, 'solid', 'saltlime'),
        B('bottom', 0.0, 0.048, 'tin_patchwork', 'tinmirror', 'liikofiteal', 0.06),
    ], [
        PN(0.32, 0.68, 'tin_patchwork', 'tinmirror', 'liikofiteal', 0.11),
        PN(0.38, 0.62, 'stencil:28', 'saltlime', 'liikofiteal', 0.16, down=0.38),
    ], fabric='rubber.tyre')
    apron_p = P('liikofiteal', 0.05, [
        B('top', 0.0, 0.022, 'solid', 'saltlime'),
        B('bottom', 0.0, 0.036, 'tin_patchwork', 'tinmirror', 'iron', 0.055),
    ], [PN(0.0, 1.0, 'tin_patchwork', 'tinmirror', 'liikofiteal', 0.10)], fabric='cloth.canvas.oiled')
    belt_d = P('peatumber', 0.04, [B('top', 0.0, 0.012, 'solid', 'tinmirror')], fabric='rubber.tyre')

    trunk = torso_tube(gid_t + '_rubber_tunic', TOP - 0.004, KNEE - 0.045, 0.018, dredge_tun_p,
                       n=46, rows=20, hang_from=WAIST - 0.02, flare=0.08,
                       group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    slvs = _tab_sleeves(gid_t, 'wrist', 0.017, rub_p, ease_end=0.0085, rows=11)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    shawl = _tab_proud_shawl(gid_t + '_tin_bib', 0.090, apron_p, [trunk], drop=0.084)
    apron = _tab_proud_front_apron(gid_t + '_tin_apron', apron_p, [trunk], length=0.185, ang_half_w=0.28, clearance=0.0115)
    belt_pt = _tab_proud_belt(gid_t + '_belt', WAIST - 0.036, WAIST + 0.032, belt_d, [trunk, apron], clearance=0.0094)
    parts_t = [
        trunk,
        collar(gid_t + '_seal_collar', P('peatumber', 0.04, [B('top', 0.0, 0.008, 'solid', 'tinmirror')], fabric='rubber.tyre'),
               height=0.028, flare=0.006, ease=0.021),
        shawl,
        apron,
        *slvs,
        belt_pt,
    ]
    for sd_s in (L, R):
        parts_t.append(_tab_proud_pauldron(f'{gid_t}_tin_sh_{sd_s[0]}', sd_s, tin_p, [trunk, shawl, *slvs], reach=0.30, ease=0.024))
    d_pg = np.array([-0.74, -0.67, 0.0])
    d_pg /= np.linalg.norm(d_pg)
    p_pg = _snap_on_part(belt_pt, spine_at(WAIST - 0.008) + d_pg * 0.18, d_pg, offset=0.006)
    gauge = rosette(gid_t + '_pressure_gauge', p_pg, d_pg, FRONT, 0.030,
                    P('brass', 0.02, [B('top', 0.0, 0.45, 'rays', 'saltlime', 'brass', 0.035)], fabric='metal.gold'),
                    n=14, thick=0.011, rigid_joint='Hips')
    gauge.no_conform = True
    gauge.role = 'trinket'
    parts_t.append(gauge)
    entries.append(_tab_assemble(
        gid_t, 'Vulcanized Rubber & Tin-Patchwork Brine-Dredger Tunic', 'torso', 'tabisti', parts_t,
    ))

    # 5.3 Gloves: Rubber-and-tin salvage gauntlets (`+7.2 mm` cuff over tapered sleeve)
    gid_g = f'tab_{sex}_dredger_gauntlets'
    entries.append(_tab_assemble(
        gid_g, 'Rubber & Riveted Tin-Patchwork Salvage Gauntlets', 'gloves', 'tabisti',
        _cuff_palm_gloves(gid_g, tin_p, rub_p, f0=0.55),
    ))

    # 5.4 Legs: Brine-proof rubber & verdigris canvas leggings tapered cleanly into wader boots
    gid_l = f'tab_{sex}_dredger_leggings'
    leg_p = P('liikofiteal', 0.05, [
        B('bottom', 0.0, 0.095, 'solid', 'soot'),
        B('top', 0.0, 0.035, 'tin_patchwork', 'tinmirror', 'liikofiteal', 0.05),
    ], [PN(0.32, 0.68, 'tin_patchwork', 'tinmirror', 'soot', 0.14)], fabric='rubber.tyre')
    entries.append(_tab_assemble(
        gid_l, 'Brine-Pan Rubber & Tin-Reinforced Salvage Leggings', 'legs', 'tabisti',
        trousers(gid_l, leg_p, ease=0.017, ease_end=0.011, cuff=ANKLE + 0.06),
        legged=True,
    ))

    # 5.5 Feet: Heavy rubber & tin-cap salvage boots (`Gate 7B` snug collar)
    gid_f = f'tab_{sex}_dredger_boots'
    entries.append(_tab_assemble(
        gid_f, 'Heavy Vulcanized Brine-Salvage Wader Boots', 'feet', 'tabisti',
        boots(gid_f, P('soot', 0.05, fabric='rubber.tyre'),
              P('peatumber', 0.05, [B('top', 0.0, 0.042, 'tin_patchwork', 'tinmirror', 'liikofiteal', 0.045)], fabric='rubber.tyre'),
              top=0.54, wraps=2, wrap_paint=tin_p, ease_top=0.024),
    ))

    # 5.6 Back: Container-tin dredge-hod & glowing altar-cerulean crystal lantern on `_dorsal_pad` (zero `pack_straps`)
    gid_b = f'tab_{sex}_dredger_hod'
    hod_p = P('tinmirror', 0.04, [
        B('top', 0.0, 0.032, 'solid', 'liikofiteal'),
        B('bottom', 0.0, 0.032, 'solid', 'peatumber'),
    ], [
        PN(0.0, 1.0, 'tin_patchwork', 'tinmirror', 'liikofiteal', 0.09),
        PN(0.30, 0.70, 'stencil:09', 'saltlime', 'liikofiteal', 0.14),
    ], fabric='metal.tin.patchwork')
    lant_p = P('altarcerulean', 0.02, [
        B('top', 0.0, 0.022, 'solid', 'brass'),
        B('bottom', 0.0, 0.022, 'solid', 'brass'),
    ], fabric='glass.moonglass.leaded')
    bp, dpad = _dorsal_pad(gid_b, rub_p, z_offset=-0.018, size=(0.21, 0.042, 0.26), clearance=0.054)
    hod = blob(gid_b + '_tin_hod', bp + np.array([-0.010, 0.044, 0.008]), (0.24, 0.12, 0.30),
               hod_p, n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    lc = _snap_on_part(hod, bp + np.array([0.088, 0.095, 0.080]), BACK_DIR, offset=0.014)
    bar_c = _snap_on_part(hod, bp + np.array([-0.095, 0.092, 0.020]), BACK_DIR, offset=0.008)
    raw_b = [
        dpad,
        hod,
        tube(gid_b + '_salvage_bar',
             [bar_c + np.array([0.0, 0.0, 0.19]), bar_c - np.array([0.0, 0.0, 0.17])],
             0.013, P('iron', 0.03, fabric='metal.iron'), n=8, rigid_joint='Spine2'),
        tube(gid_b + '_crystal_lantern',
             [lc + np.array([0.0, 0.0, 0.062]), lc - np.array([0.0, 0.0, 0.062])],
             0.030, lant_p, n=12, rigid_joint='Spine2'),
    ]
    entries.append(_tab_assemble(
        gid_b, 'Salvage Container-Tin Dredge-Hod & Altar-Crystal Lantern', 'back', 'tabisti', _mark_rigid_dorsal(raw_b),
    ))
    return entries


# ===========================================================================================================
# TIER 6: `tin_smith` — Ibisen Tin-Mirror & Silver Tizerzai Artisan (`6 x 2 = 12` pieces)
# ===========================================================================================================
def _build_tin_smith(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
    )
    a, b, up, bk, left, _fn, _fe, f_brow, _fc = _head_landmarks()
    entries = []
    tin_p = P('tinmirror', 0.02, [B('top', 0.0, 0.03, 'tin_patchwork', 'tinmirror', 'silver', 0.05)], fabric='metal.tin.patchwork')
    brass_p = P('brass', 0.02, fabric='metal.gold')

    # 6.1 Head: Studded leather & kilim pillbox over occipital skullcap (`f_low = -0.08`) w/ flip-up jeweller's loupe
    gid_h = f'tab_{sex}_smith_pillbox'
    pill_p = P('abysslac', 0.04, [
        B('bottom', 0.0, 0.026, 'diamonds', 'saffron', 'atlasindigo', 0.038),
        B('top', 0.0, 0.016, 'solid', 'tinmirror'),
    ], fabric='leather.polished')
    liner_h = _tab_occipital_dome(gid_h + '_skullcap', P('atlasindigo', 0.05, fabric=COTTON),
                                  f_brow=0.63, f_low=-0.08, high=1.04, ease=0.0165)
    pill_hat = tower_hat(gid_h + '_pillbox', 0.095, lambda s: 1.0 - 0.06 * s, pill_p, f=0.63, ease=0.018, rows=7, n=36)
    band_h = _tab_asym_band(gid_h + '_stud_band',
                            P('leather', 0.04, [B('top', 0.0, 0.012, 'beads', 'tinmirror', 'leather', 0.03)], fabric='leather.polished'),
                            f_front0=0.63, f_front1=0.75, f_back0=0.52, f_back1=0.68, ease=0.020)
    d_lp = -bk - left * 0.28
    d_lp /= np.linalg.norm(d_lp)
    p_lp = _snap_on_part(band_h, a + (b - a) * (f_brow + 0.08) + d_lp * 0.11, d_lp, offset=0.003)
    parts_h = [
        liner_h,
        pill_hat,
        band_h,
        blob(gid_h + '_jeweller_loupe', p_lp, (0.036, 0.026, 0.036),
             P('altarcerulean', 0.02, [B('top', 0.0, 0.010, 'solid', 'brass')], fabric='glass.moonglass.leaded'),
             n=12, rows=5, out=d_lp, rigid_joint='Head'),
        horn(gid_h + '_loupe_arm', [p_lp, _snap_on_part(band_h, p_lp - left * 0.036 + up * 0.012, -left, 0.002)],
             0.005, 0.005, brass_p, n=6, rows=4, rigid_joint='Head'),
    ]
    entries.append(_tab_assemble(
        gid_h, "Studded Kilim Pillbox & Flip-Up Jeweller's Loupe", 'head', 'tabisti', parts_h,
        covers_hair=True, covers_face=False,
    ))

    # 6.2 Torso: Single-wall indigo tunic w/ Moroccan leather & tin-mirror front apron panel (`KNEE - 0.045`) + proud 3D apron & belt
    gid_t = f'tab_{sex}_smith_tabard'
    tun_p = P('atlasindigo', 0.05, [
        B('top', 0.0, 0.020, 'solid', 'saffron'),
        B('bottom', 0.0, 0.036, 'awayo_stripe', 'abysslac', 'saffron', 0.045),
    ], [
        PN(0.35, 0.65, 'tin_mirror_tizerzai', 'tinmirror', 'abysslac', 0.13),
        PN(0.32, 0.35, 'solid', 'saffron', 'atlasindigo', 1.0),
        PN(0.65, 0.68, 'solid', 'saffron', 'atlasindigo', 1.0),
    ], fabric=COTTON)
    apron_p = P('abysslac', 0.04, [
        B('top', 0.0, 0.026, 'solid', 'tinmirror'),
        B('bottom', 0.0, 0.044, 'tin_patchwork', 'tinmirror', 'abysslac', 0.055),
    ], [
        PN(0.12, 0.88, 'tin_mirror_tizerzai', 'tinmirror', 'atlasindigo', 0.14),
    ], fabric='leather.polished')
    belt_s = P('saddle', 0.04, [B('top', 0.0, 0.010, 'beads', 'brass', 'saddle', 0.03)], fabric='leather.polished')

    trunk = torso_tube(gid_t + '_tunic', TOP - 0.004, KNEE - 0.045, 0.018, tun_p,
                       n=46, rows=20, hang_from=WAIST - 0.02, flare=0.08,
                       group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    slvs = _tab_sleeves(gid_t, 'elbow', 0.017,
                        P('atlasindigo', 0.05, [B('bottom', 0.0, 0.024, 'solid', 'abysslac')], fabric=COTTON),
                        ease_end=0.014, rows=8)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    shawl = _tab_proud_shawl(gid_t + '_smith_yoke', 0.094, apron_p, [trunk], drop=0.086)
    apron = _tab_proud_front_apron(gid_t + '_smith_apron', apron_p, [trunk], length=0.195, ang_half_w=0.29, clearance=0.0115)
    belt_pt = _tab_proud_belt(gid_t + '_belt', WAIST - 0.036, WAIST + 0.032, belt_s, [trunk, apron], clearance=0.0094)
    clasp_c = _snap_on_part([trunk, shawl], chest_front(CHEST + 0.052, 0.028, x=0.0), FRONT, offset=0.003)
    parts_t = [
        trunk,
        collar(gid_t + '_collar', P('abysslac', 0.04, fabric='leather.polished'), height=0.024, flare=0.006, ease=0.021),
        shawl,
        apron,
        *slvs,
        belt_pt,
        *_tizerzai_fibula(gid_t + '_clasp', clasp_c, FRONT, np.array([1.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0]),
                          0.90, tin_p, P('altarcerulean', 0.02, fabric='beads.glass')),
    ]
    for sgn_tl, nm_tl, col_tl in ((-1.0, 'chasing_hammer', 'iron'), (1.0, 'tin_shears', 'tinmirror')):
        d_tl = np.array([sgn_tl * 0.84, -0.54, 0.0])
        d_tl /= np.linalg.norm(d_tl)
        p_tl = _snap_on_part(belt_pt, spine_at(WAIST - 0.012) + d_tl * 0.18, d_tl, offset=0.006)
        tl_pt = tube(f'{gid_t}_{nm_tl}',
                     [p_tl + np.array([0.0, 0.0, 0.072]), p_tl - np.array([0.0, 0.0, 0.082])],
                     0.011, P(col_tl, 0.03, [B('bottom', 0.0, 0.04, 'solid', 'leather')], fabric='metal.iron'),
                     n=8, rigid_joint='Hips')
        tl_pt.no_conform = True
        tl_pt.role = 'trinket'
        parts_t.append(tl_pt)
    entries.append(_tab_assemble(
        gid_t, 'Moroccan Leather & Tin-Mirror Scale Smithing Tabard', 'torso', 'tabisti', parts_t,
    ))

    # 6.3 Gloves: Copper-and-leather artisan cuffs (`+6.8 mm` expansion)
    gid_g = f'tab_{sex}_smith_cuffs'
    cuff_g = P('copper', 0.03, [B('top', 0.0, 0.018, 'solid', 'tinmirror')], fabric='metal.bronze')
    palm_g = P('abysslac', 0.05, fabric='leather.buckskin')
    entries.append(_tab_assemble(
        gid_g, 'Hammered Copper & Leather Tinsmith Cuffs', 'gloves', 'tabisti',
        _cuff_palm_gloves(gid_g, cuff_g, palm_g, f0=0.56),
    ))

    # 6.4 Legs: Kilim-knee indigo artisan trousers tapered into smith boots
    gid_l = f'tab_{sex}_smith_trousers'
    tr_p = P('atlasindigo', 0.05, [
        B('bottom', 0.0, 0.045, 'diamonds', 'saffron', 'abysslac', 0.04),
    ], [PN(0.30, 0.70, 'awayo_stripe', 'saffron', 'abysslac', 0.16)], fabric='cloth.weave.twill')
    entries.append(_tab_assemble(
        gid_l, 'Kilim-Knee Indigo Artisan Trousers', 'legs', 'tabisti',
        trousers(gid_l, tr_p, ease=0.017, ease_end=0.011, cuff=ANKLE + 0.06),
        legged=True,
    ))

    # 6.5 Feet: Burnished abyss-lac workshop half-boots
    gid_f = f'tab_{sex}_smith_boots'
    entries.append(_tab_assemble(
        gid_f, 'Burnished Lac-Leather & Brass-Welt Smith Boots', 'feet', 'tabisti',
        boots(gid_f, P('peatumber', 0.05, [B('top', 0.0, 0.010, 'solid', 'brass')], fabric='leather.polished'),
              P('abysslac', 0.04, [B('top', 0.0, 0.035, 'diamonds', 'tinmirror', 'atlasindigo', 0.038)], fabric='leather.polished'),
              top=0.44, ease_top=0.024),
    ))

    # 6.6 Back: Tinker's back-rack hung w/ tin-mirror discs & silver tizerzai on `_dorsal_pad` (zero `pack_straps`)
    gid_b = f'tab_{sex}_smith_rack'
    frame_p = P('saddle', 0.05, [B('top', 0.0, 0.03, 'solid', 'brass')], fabric='leather.polished')
    bp, dpad = _dorsal_pad(gid_b, frame_p, z_offset=-0.018, size=(0.22, 0.042, 0.24), clearance=0.054)
    chest_b = blob(gid_b + '_tool_chest', bp + np.array([0.0, 0.043, -0.025]), (0.23, 0.10, 0.23),
                   P('atlasindigo', 0.04, [B('top', 0.0, 0.03, 'tin_patchwork', 'tinmirror', 'abysslac', 0.045)], fabric=WOOL),
                   n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    raw_b = [
        dpad,
        chest_b,
        tube(gid_b + '_crossbar_hi',
             [bp + np.array([-0.135, 0.048, 0.130]), bp + np.array([0.135, 0.048, 0.130])],
             0.014, frame_p, n=10, rigid_joint='Spine2'),
    ]
    for sd_r, tg_r in ((-1.0, 'R'), (1.0, 'L')):
        raw_b.append(tube(f'{gid_b}_post_{tg_r}',
                          [bp + np.array([sd_r * 0.108, 0.044, 0.138]), bp + np.array([sd_r * 0.108, 0.044, -0.130])],
                          0.013, frame_p, n=10, rigid_joint='Spine2'))
    for k_m, (mx, mz, mr, mp_col) in enumerate((
        (-0.072, 0.085, 0.038, tin_p),
        (0.0, 0.095, 0.046, tin_p),
        (0.072, 0.085, 0.038, tin_p),
        (-0.055, -0.020, 0.032, brass_p),
        (0.055, -0.020, 0.032, brass_p),
    )):
        mc = _snap_on_part(chest_b, bp + np.array([mx, 0.095, mz]), BACK_DIR, offset=0.005)
        raw_b.append(rosette(f'{gid_b}_mirror_disc_{k_m}', mc,
                             BACK_DIR, np.array([1.0, 0.0, 0.0]), mr, mp_col, n=14, thick=0.008, rigid_joint='Spine2'))
    tz_c = _snap_on_part(chest_b, bp + np.array([0.0, 0.096, -0.035]), BACK_DIR, offset=0.004)
    raw_b.extend(_tizerzai_fibula(
        gid_b + '_display_tizerzai', tz_c,
        BACK_DIR, np.array([1.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0]), 0.92, tin_p,
        P('abysslac', 0.02, fabric='beads.glass'), rigid_joint='Spine2',
    ))
    entries.append(_tab_assemble(
        gid_b, "Ibisen Tinker's Tin-Mirror & Silver Tizerzai Display Rack", 'back', 'tabisti', _mark_rigid_dorsal(raw_b),
    ))
    return entries


# ===========================================================================================================
# TIER 7: `scarp_slinger` — Cataract-Terrace Warak'a Slinger (`6 x 2 = 12` pieces)
# ===========================================================================================================
def _build_scarp_slinger(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
    )
    a, b, _up, _bk, left, _fn, _fe, f_brow, _fc = _head_landmarks()
    entries = []
    tin_p = P('tinmirror', 0.02, fabric='metal.tin.patchwork')

    # 7.1 Head: Chullo (`f_low = -0.08`) bound w/ braided woollen Andean warak'a brow-sling
    gid_h = f'tab_{sex}_slinger_chullo'
    chullo_p = P('atlasindigo', 0.05, [
        B('bottom', 0.0, 0.022, 'solid', 'abysslac'),
        B('top', 0.0, 0.028, 'steps', 'saltlime', 'abysslac', 0.035),
    ], fabric=WOOL)
    sling_p = P('saltlime', 0.05, [
        B('top', 0.0, 0.008, 'solid', 'abysslac'),
        B('bottom', 0.0, 0.008, 'solid', 'saffron'),
    ], [PN(0.0, 1.0, 'chevrons', 'abysslac', 'saltlime', 0.032)], fabric=WOOL)
    dome_h = _tab_occipital_dome(gid_h + '_chullo', chullo_p, f_brow=0.63, f_low=-0.08, high=1.10, ease=0.018)
    sling_band = _tab_asym_band(gid_h + '_waraka_sling', sling_p, f_front0=0.63, f_front1=0.79, f_back0=0.42, f_back1=0.66, ease=0.021)
    knot_pt = _snap_on_part(sling_band, a + (b - a) * (f_brow + 0.07) + left * 0.11, left, offset=0.003)
    parts_h = [
        dome_h,
        sling_band,
        blob(gid_h + '_sling_cradle', knot_pt, (0.030, 0.042, 0.034),
             P('abysslac', 0.05, [B('top', 0.0, 0.012, 'solid', 'saffron')], fabric='leather.buckskin'),
             n=10, rows=5, out=left, rigid_joint='Head'),
    ]
    parts_h.extend(_chullo_earflaps(gid_h, chullo_p, sling_p))
    entries.append(_tab_assemble(
        gid_h, "Knitted Chullo & Braided Andean Warak'a Brow-Sling", 'head', 'tabisti', parts_h,
        covers_hair=True, covers_face=False,
    ))

    # 7.2 Torso: Knee-length quilted checkerboard tocapu armor-uncu (`long: True`) + proud burnous shawl, 64-col baldric & belt
    gid_t = f'tab_{sex}_slinger_vest'
    vest_p = P('saltlime', 0.04, [
        B('top', 0.0, 0.022, 'solid', 'abysslac'),
        B('bottom', 0.0, 0.036, 'awayo_stripe', 'abysslac', 'atlasindigo', 0.05),
    ], [
        PN(0.28, 0.72, 'chakana_tocapu', 'abysslac', 'saltlime', 0.11),
        PN(0.0, 0.28, 'diamond_quilt', 'saltlime', 'atlasindigo', 0.09),
        PN(0.72, 1.0, 'diamond_quilt', 'saltlime', 'atlasindigo', 0.09),
    ], fabric='cloth.quilted.channel')
    cape_p = P('atlasindigo', 0.04, [
        B('bottom', 0.0, 0.030, 'awayo_stripe', 'saltlime', 'abysslac', 0.05),
        B('top', 0.0, 0.016, 'solid', 'saffron'),
    ], fabric=WOOL)
    belt_w = P('abysslac', 0.04, [B('top', 0.0, 0.012, 'chevrons', 'saltlime', 'saffron', 0.035)], fabric=WOOL)

    trunk = torso_tube(gid_t + '_quilted_vest', TOP - 0.004, KNEE - 0.045, 0.019, vest_p,
                       n=46, rows=20, hang_from=WAIST - 0.02, flare=0.09,
                       group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    slvs = _tab_sleeves(gid_t, 'elbow', 0.017,
                        P('atlasindigo', 0.05, [B('bottom', 0.0, 0.024, 'solid', 'saltlime')], fabric=WOOL),
                        ease_end=0.014, rows=8)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    shawl = _tab_proud_shawl(gid_t + '_burnous_shawl', 0.094, cape_p, [trunk], drop=0.086)
    baldric = _tab_proud_crossed_sash(gid_t + '_sling_baldric', cape_p, [trunk, shawl], width=0.052, clearance=0.0115)
    belt_pt = _tab_proud_belt(gid_t + '_belt', WAIST - 0.036, WAIST + 0.032, belt_w, [trunk, baldric], clearance=0.0095)
    pauld_l = _tab_proud_pauldron(gid_t + '_burnous_guard_L', L, cape_p, [trunk, shawl, *slvs], reach=0.35, ease=0.025)
    parts_t = [
        trunk,
        collar(gid_t + '_collar', P('atlasindigo', 0.04, [B('top', 0.0, 0.008, 'solid', 'saltlime')], fabric='cloth.quilted.channel'),
               height=0.026, flare=0.006, ease=0.021),
        shawl,
        baldric,
        pauld_l,
        *slvs,
        belt_pt,
    ]
    pouch_s = P('leather', 0.05, [B('top', 0.0, 0.016, 'solid', 'tinmirror')], fabric='leather.buckskin')
    for idx_sp, an_sp in enumerate((0.68 * math.pi, 0.86 * math.pi)):
        parts_t.append(_chuspa_pouch(f'{gid_t}_stonepouch_{idx_sp}', belt_pt, WAIST, an_sp, pouch_s))
    parts_t.extend(_koummya_hip(gid_t, belt_pt, WAIST, P('brass', 0.02, fabric='metal.bronze'), tin_p, side_sgn=-1.0))
    entries.append(_tab_assemble(
        gid_t, 'Quilted Tocapu Armor-Vest & Left-Arm Burnous Cape', 'torso', 'tabisti', parts_t,
    ))

    # 7.3 Gloves: Slinger leather & wool wrist-guards (`+6.8 mm` expansion)
    gid_g = f'tab_{sex}_slinger_bracers'
    entries.append(_tab_assemble(
        gid_g, 'Braided Wool & Studded Leather Slinger Wrist-Guards', 'gloves', 'tabisti',
        _cuff_palm_gloves(gid_g,
                          P('leather', 0.04, [B('top', 0.0, 0.018, 'chevrons', 'saltlime', 'abysslac', 0.03)], fabric='leather.polished'),
                          P('peatumber', 0.05, fabric='leather.buckskin'), f0=0.56),
    ))

    # 7.4 Legs: Skirmisher breeches tapered into cliff boots
    gid_l = f'tab_{sex}_slinger_breeches'
    br_p = P('atlasindigo', 0.05, [
        B('bottom', 0.0, 0.055, 'awayo_stripe', 'saltlime', 'abysslac', 0.045),
    ], fabric=WOOL)
    entries.append(_tab_assemble(
        gid_l, 'Terrace Skirmisher Indigo & Salt-Lime Breeches', 'legs', 'tabisti',
        trousers(gid_l, br_p, ease=0.017, ease_end=0.011, cuff=ANKLE + 0.07),
        legged=True,
    ))

    # 7.5 Feet: Rubber-hide cliff boots
    gid_f = f'tab_{sex}_slinger_boots'
    entries.append(_tab_assemble(
        gid_f, 'Rubber-Hide Terrace Skirmisher Cliff Boots', 'feet', 'tabisti',
        boots(gid_f, P('soot', 0.05, fabric='rubber.tyre'),
              P('leather', 0.05, [B('top', 0.0, 0.038, 'chevrons', 'saltlime', 'abysslac', 0.035)], fabric='leather.buckskin'),
              top=0.48, wraps=2, wrap_paint=P('saltlime', 0.05, fabric=WOOL), ease_top=0.024),
    ))

    # 7.6 Back: Studded tin-boss buckler & slung river-cobble sack on `_dorsal_pad` (zero `pack_straps`)
    gid_b = f'tab_{sex}_slinger_buckler'
    buck_p = P('abysslac', 0.04, [
        B('top', 0.0, 0.028, 'solid', 'tinmirror'),
        B('bottom', 0.0, 0.028, 'steps', 'saltlime', 'atlasindigo', 0.04),
    ], fabric='leather.polished')
    bp, dpad = _dorsal_pad(gid_b, P('leather', 0.04, fabric='leather.polished'), z_offset=-0.015, size=(0.20, 0.042, 0.24), clearance=0.053)
    bc = bp + np.array([0.015, 0.038, 0.020])
    buck = rosette(gid_b + '_buckler', bc, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.175, buck_p, n=20, thick=0.018, rigid_joint='Spine2')
    sack_c = _snap_on_part(dpad, bp + np.array([-0.070, 0.038, -0.115]), BACK_DIR, offset=0.008)
    raw_b = [
        dpad,
        buck,
        blob(gid_b + '_tin_umbo', bc + BACK_DIR * 0.016, (0.082, 0.030, 0.082), tin_p, n=12, rows=5, out=BACK_DIR, rigid_joint='Spine2'),
        blob(gid_b + '_cobble_sack', sack_c, (0.12, 0.085, 0.14),
             P('saltlime', 0.05, [B('top', 0.0, 0.03, 'awayo_stripe', 'abysslac', 'saffron', 0.04)], fabric=WOOL),
             n=12, rows=5, out=BACK_DIR, rigid_joint='Spine2'),
    ]
    for k_st in range(8):
        ang_st = k_st * (math.pi / 4.0)
        raw_b.append(blob(f'{gid_b}_stud_{k_st}',
                          bc + np.array([math.cos(ang_st) * 0.132, 0.014, math.sin(ang_st) * 0.132]),
                          (0.018, 0.013, 0.018), tin_p, n=8, rows=4, out=BACK_DIR, rigid_joint='Spine2'))
    entries.append(_tab_assemble(
        gid_b, 'Studded Tin-Boss Buckler & River-Cobble Sling Sack', 'back', 'tabisti', _mark_rigid_dorsal(raw_b),
    ))
    return entries


# ===========================================================================================================
# TIER 8: `palisade_halberdier` — Tabisti Palisade & Lower-Verge Toll Halberdier (`6 x 2 = 12` pieces)
# ===========================================================================================================
def _build_palisade_halberdier(sex, body_id):
    set_body(body_id)
    TOP, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
    )
    a, b, up, bk, left, _fn, f_eyes, *_ = _head_landmarks()
    entries = []
    tin_p = P('tinmirror', 0.02, [B('top', 0.0, 0.03, 'tin_patchwork', 'tinmirror', 'steel', 0.05)], fabric='metal.tin.patchwork')
    gilt_p = P('gold', 0.02, fabric='metal.gold')

    # 8.1 Head: Ridged steel-and-brass crested cabasset w/ occipital bowl (`f_low = -0.08`) & gilded swoop-horns
    gid_h = f'tab_{sex}_halberdier_cabasset'
    helm_p = P('steel', 0.03, [
        B('bottom', 0.0, 0.024, 'lamellar_scale', 'tinmirror', 'abysslac', 0.045),
        B('top', 0.0, 0.024, 'solid', 'gold'),
    ], [PN(0.0, 1.0, 'fluted', 'tinmirror', 'steel', 0.05)], fabric='metal.iron')
    f_brim_safe = max(0.64, float(f_eyes) + 0.105)
    cab_dome = _tab_occipital_dome(gid_h + '_dome', helm_p, f_brow=f_brim_safe - 0.01, f_low=-0.08, high=1.10, ease=0.0175)
    cab_brim = brim(gid_h + '_brim', f_brim_safe, 0.048,
                    P('brass', 0.02, [B('bottom', 0.0, 0.015, 'solid', 'abysslac')], fabric='metal.bronze'),
                    ease=0.018, rows=4, n=38, droop=0.0, lift=0.020)
    cab_brim.rigid_joint = 'Head'
    parts_h = [
        cab_dome,
        cab_brim,
        crest(gid_h + '_crest', 0.050, P('abysslac', 0.03, [B('top', 0.0, 0.014, 'solid', 'gold')], fabric='metal.gold'),
              rows=5, cols=15, sweep=0.018, a0=-0.70, a1=0.78, host_part=cab_dome),
    ]
    parts_h.extend(_swoop_horn_pair(gid_h, cab_dome, up, bk, left, 0.68, 0.082, 0.105,
                                    P('brass', 0.02, fabric='metal.bronze'), gilt_p))
    entries.append(_tab_assemble(
        gid_h, 'Crested Cabasset Helmet & Gilded Swoop-Horn Finials', 'head', 'tabisti', parts_h,
        covers_hair=True, covers_face=False,
    ))

    # 8.2 Torso: Single-wall sculpted lamellar cuirass-surcoat (`KNEE - 0.045`, `INNER_VEST_BLEED == 0 px`) + proud gorget & belt
    gid_t = f'tab_{sex}_halberdier_cuirass'
    cuirass_p = P('abysslac', 0.03, [
        B('top', 0.0, 0.024, 'solid', 'gold'),
        B('bottom', 0.0, 0.030, 'solid', 'liikofiteal'),
    ], [
        PN(0.0, 1.0, 'lamellar_scale', 'tinmirror', 'abysslac', 0.085),
    ], fabric='metal.tin.patchwork')
    armored_uncu_p = P('atlasindigo', 0.04, [
        B('top', 0.0, 0.44, 'lamellar_scale', 'tinmirror', 'abysslac', 0.08),
        B('top', 0.44, 0.47, 'solid', 'gold'),
        B('bottom', 0.0, 0.055, 'chakana_red', 'saltlime', 'abysslac', 0.055),
    ], [
        PN(0.14, 0.34, 'lamellar_scale', 'tinmirror', 'liikofiteal', 0.08, down=0.45),
        PN(0.66, 0.86, 'lamellar_scale', 'tinmirror', 'liikofiteal', 0.08, down=0.45),
    ], fabric=WOOL)
    belt_h = P('leather', 0.03, [B('top', 0.0, 0.012, 'solid', 'gold')], fabric='leather.polished')

    trunk = torso_tube(gid_t + '_surcoat', TOP - 0.004, KNEE - 0.045, 0.019, armored_uncu_p,
                       n=46, rows=20, hang_from=WAIST - 0.02, flare=0.09,
                       group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    slvs = _tab_sleeves(gid_t, 'wrist', 0.017,
                        P('atlasindigo', 0.04, [B('bottom', 0.0, 0.032, 'lamellar_scale', 'tinmirror', 'abysslac', 0.045)], fabric=WOOL),
                        ease_end=0.0085, rows=11)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    gorget = _tab_proud_shawl(gid_t + '_lamellar_gorget', 0.092, cuirass_p, [trunk], drop=0.084)
    belt_pt = _tab_proud_belt(gid_t + '_belt', WAIST - 0.038, WAIST + 0.032, belt_h, [trunk], clearance=0.0094)
    parts_t = [
        trunk,
        stand_collar(gid_t, P('liikofiteal', 0.03, [B('top', 0.0, 0.008, 'solid', 'gold')], fabric='metal.iron'), high=0.032),
        gorget,
        *slvs,
        belt_pt,
    ]
    for sd_p in (L, R):
        parts_t.append(_tab_proud_pauldron(f'{gid_t}_pauldron_{sd_p[0]}', sd_p, cuirass_p, [trunk, gorget, *slvs], reach=0.33, ease=0.025))
    pec_c = _snap_on_part([trunk, gorget], chest_front(CHEST + 0.032, 0.028, x=0.0), FRONT, offset=0.003)
    parts_t.extend(_eight_star_boss(
        gid_t + '_pectoral', pec_c,
        FRONT, np.array([1.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0]), 0.046, tin_p, gilt_p,
    ))
    horn_pts = [
        _snap_on_part(belt_pt, spine_at(WAIST - 0.005 + dz) + np.array([math.sin(an), math.cos(an), 0.0]) * 0.18,
                      np.array([math.sin(an), math.cos(an), 0.0]), offset=0.008)
        for dz, an in ((0.015, 0.62 * math.pi), (-0.015, 0.72 * math.pi), (-0.036, 0.84 * math.pi), (-0.020, 0.94 * math.pi))
    ]
    th_pt = horn(gid_t + '_toll_horn', horn_pts, 0.019, 0.007, gilt_p, n=10, rows=9, rigid_joint='Hips', role='trinket')
    th_pt.no_conform = True
    parts_t.append(th_pt)
    entries.append(_tab_assemble(
        gid_t, 'Lac-Red & Tin-Mirror Lamellar Cuirass & Selham Cape', 'torso', 'tabisti', parts_t,
    ))

    # 8.3 Gloves: Lacquered iron & tin-mirror splint gauntlets (`+7.2 mm` cuff over tapered `0.0085` sleeve)
    gid_g = f'tab_{sex}_halberdier_gauntlets'
    entries.append(_tab_assemble(
        gid_g, 'Lacquered Splint & Tin-Mirror Garrison Gauntlets', 'gloves', 'tabisti',
        _cuff_palm_gloves(gid_g, cuirass_p, P('leather', 0.04, fabric='leather.polished'), f0=0.55),
    ))

    # 8.4 Legs: Garrison indigo trousers tapered into garrison boots
    gid_l = f'tab_{sex}_halberdier_trousers'
    entries.append(_tab_assemble(
        gid_l, 'Lower-Verge Garrison Indigo & Chakana Trousers', 'legs', 'tabisti',
        trousers(gid_l, P('atlasindigo', 0.04, [B('bottom', 0.0, 0.055, 'chakana_red', 'gold', 'abysslac', 0.045)], fabric=WOOL),
                 ease=0.017, ease_end=0.011, cuff=ANKLE + 0.06),
        legged=True,
    ))

    # 8.5 Feet: Greave-reinforced garrison boots (`Gate 7B` snug collar)
    gid_f = f'tab_{sex}_halberdier_boots'
    entries.append(_tab_assemble(
        gid_f, 'Lac-Red & Tin-Greaved Palisade Garrison Boots', 'feet', 'tabisti',
        boots(gid_f, P('soot', 0.05, fabric='rubber.tyre'),
              P('abysslac', 0.03, [B('top', 0.0, 0.045, 'lamellar_scale', 'tinmirror', 'liikofiteal', 0.04)], fabric='leather.polished'),
              top=0.53, wraps=2, wrap_paint=gilt_p, ease_top=0.024),
    ))

    # 8.6 Back: Dorsal garrison targe emblazoned w/ Yaz (ⵣ) & 8-Pointed Star badge on `_dorsal_pad` (zero `pack_straps`)
    gid_b = f'tab_{sex}_halberdier_badge'
    sh_p = P('atlasindigo', 0.03, [
        B('top', 0.0, 0.032, 'solid', 'gold'),
        B('bottom', 0.0, 0.032, 'chakana_red', 'saltlime', 'abysslac', 0.045),
    ], fabric='metal.iron')
    bp, dpad = _dorsal_pad(gid_b, P('leather', 0.04, fabric='leather.polished'), z_offset=-0.015, size=(0.20, 0.042, 0.24), clearance=0.054)
    sc_b = bp + np.array([0.0, 0.038, 0.015])
    raw_b = [
        dpad,
        rosette(gid_b + '_garrison_targe', sc_b, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.185, sh_p, n=20, thick=0.016, rigid_joint='Spine2'),
    ]
    raw_b.extend(_eight_star_boss(
        gid_b + '_star', sc_b + BACK_DIR * 0.014, BACK_DIR, np.array([1.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0]),
        0.095, tin_p, P('abysslac', 0.02, fabric='beads.glass'), rigid_joint='Spine2',
    ))
    raw_b.extend(_yaz_emblem(
        gid_b, sc_b + BACK_DIR * 0.022, BACK_DIR, np.array([1.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0]),
        0.052, gilt_p, rigid_joint='Spine2',
    ))
    entries.append(_tab_assemble(
        gid_b, 'Palisade Yaz & Eight-Pointed Star Garrison Targe', 'back', 'tabisti', _mark_rigid_dorsal(raw_b),
    ))
    return entries


def build_tabisti_terraces_reed_for_sex(sex, body_id):
    """Build Tiers 1–8 (`90` pieces across M+F) for `sex` (`'m'` or `'f'`)."""
    out = []
    out.extend(_build_peasant(sex, body_id))
    out.extend(_build_scarp_porter(sex, body_id))
    out.extend(_build_reed_weaver(sex, body_id))
    out.extend(_build_trade(sex, body_id))
    out.extend(_build_dredger(sex, body_id))
    out.extend(_build_tin_smith(sex, body_id))
    out.extend(_build_scarp_slinger(sex, body_id))
    out.extend(_build_palisade_halberdier(sex, body_id))
    return out
