"""Cross-Cutting Dungeon Mutants, Feral Ghouls, Drowned Spawn & Anomaly Cultists (`valley_mutants`).

Builds all 8 M+F paired Biogel Mutant, Spore-Husk, Feral Ghoul, Drowned Spawn & Anomaly Cultist
tiers (`mpfb_male` `mut_m_*` & `mpfb_female` `mut_f_*` = 96 pieces):

  1. `biogel_vat_brute`      (`0.16`) — Ruptured Biogel Vat-Graft Brute (`Blade` / `Valley` Bio-Labs)
  2. `spore_husk_shambler`   (`0.15`) — Mycelial Shelf-Fungus Spore-Husk Shambler (`Mungo` / Karst)
  3. `valley_feral_ghoul`    (`0.16`) — Ancient's Valley Desiccated Radiation Feral Ghoul
  4. `tethis_drowned_spawn`  (`0.12`) — `Tethis` Barnacle-Crusted Abyssal Drowned Spawn
  5. `call_starlight_zealot` (`0.12`) — *The Call* (`RC-6`) Starlight-Antenna Zealot
  6. `stilled_ground_touched`(`0.10`) — Entropy-Bleached *Stilled-Ground* Calcified Husk
  7. `rogue_ai_techcultist`  (`0.10`) — Rogue Lab-AI Cyclopean Wire-Halo Tech-Cultist
  8. `ordinator_sun_heretic` (`0.09`) — Defaced Inverted-Plate Eclipse Sun-Heretic

Run standalone in manifest-only mode (does NOT modify shared kit.json or peoples.json):
    python -u tools/garments/cultures/valley_mutants.py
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
from scipy.spatial import cKDTree

CULTURES_DIR = Path(__file__).resolve().parent
ROOT = CULTURES_DIR.parents[2]  # core/charactermodels
if str(ROOT / 'tools') not in sys.path:
    sys.path.insert(0, str(ROOT / 'tools'))

from garments import core
from garments import paint as paint_mod
from garments.core import (
    Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame,
    chest_front, assemble_garment,
)
from garments.paint import P, B, PN, C, COTTON
from garments.types.torso import (
    torso_tube, collar, collar_disc, band, pauldron,
)
from garments.types.limbs import limb_tube, trousers, full_gloves
from garments.types.footwear import boots, sandal
from garments.types.headgear import (
    head_landmarks_exact, sculpted_faceplate, conical_hat, horn,
)
from garments.types.accoutrements import (
    blob, tube, rosette,
)

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

FULL_HEAD_HIDE_PARTS = [
    'Human.lips',
    'Human.ears',
    'Human.eyebrow001',
    'Human.eyebrow002',
    'Human.eyelashes01',
    'Human.eyelashes02',
    'Human.low-poly',
]

# Scoped Linear RGB Palette (`mut_*`)
MUT_COLORS = {
    'mut_biogel_lime':    (0.240, 0.940, 0.380),  # Luminous amniotic biogel green
    'mut_biogel_dark':    (0.055, 0.225, 0.115),  # Coagulated vat-sludge green
    'mut_graft_bone':     (0.760, 0.720, 0.610),  # Calcified vat-graft osteoderm
    'mut_spore_cap':      (0.460, 0.135, 0.285),  # Shelf-polypore fruiting cap magenta-plum
    'mut_spore_gill':     (0.160, 0.840, 0.760),  # Bioluminescent cave-fungus gill cyan-teal
    'mut_mycelium_rot':   (0.235, 0.255, 0.185),  # Cordyceps-rotted moss-canvas
    'mut_ghoul_ash':      (0.390, 0.345, 0.295),  # Desiccated rad-scorched bandage linen
    'mut_rad_lesion':     (0.950, 0.360, 0.060),  # Glowing isotope burn-lesion amber-orange
    'mut_drowned_kelp':   (0.065, 0.165, 0.145),  # Waterlogged abyssal kelp-green
    'mut_barnacle_grey':  (0.585, 0.595, 0.565),  # Razor-barnacle & bleached coral crust
    'mut_abyss_lure':     (0.180, 0.680, 0.960),  # Tethis deep-trench bioluminescent blue
    'mut_call_indigo':    (0.045, 0.055, 0.195),  # RC-6 Starlight-Call midnight robe
    'mut_call_star':      (0.780, 0.860, 1.000),  # Cold orbital signal starlight silver-blue
    'mut_stilled_chalk':  (0.855, 0.855, 0.865),  # Entropy-calcified monochrome Stilled white
    'mut_stilled_ash':    (0.465, 0.468, 0.478),  # Colourless Stilled-ground vitrified grey
    'mut_ai_crimson':     (0.880, 0.065, 0.085),  # Rogue Lab-AI ocular laser crimson
    'mut_ai_chassis':     (0.115, 0.120, 0.135),  # Server-crypt dark synth-gunmetal
    'mut_heretic_ash':    (0.165, 0.115, 0.175),  # Defaced soot-rubbed Vothic purple-ash
    'mut_heretic_emerald': (0.035, 0.155, 0.115), # Scorched tarnished Ordinator green
    'mut_void_slit':      (0.015, 0.015, 0.020),  # Hollow dark mask eye-aperture
}

VALLEY_MUTANTS_TIER_SHARES = [
    ['biogel_vat_brute', 0.16],
    ['spore_husk_shambler', 0.15],
    ['valley_feral_ghoul', 0.16],
    ['tethis_drowned_spawn', 0.12],
    ['call_starlight_zealot', 0.12],
    ['stilled_ground_touched', 0.10],
    ['rogue_ai_techcultist', 0.10],
    ['ordinator_sun_heretic', 0.09],
]

VALLEY_MUTANTS_TIER_LABELS = {
    'biogel_vat_brute': 'Ruptured Biogel Vat-Graft Brute',
    'spore_husk_shambler': 'Mycelial Shelf-Fungus Spore-Husk Shambler',
    'valley_feral_ghoul': 'Ancient\'s Valley Desiccated Feral Ghoul',
    'tethis_drowned_spawn': 'Tethis Barnacle-Crusted Drowned Spawn',
    'call_starlight_zealot': 'The Call (RC-6) Starlight-Antenna Zealot',
    'stilled_ground_touched': 'Entropy-Bleached Stilled-Ground Husk',
    'rogue_ai_techcultist': 'Rogue Lab-AI Wire-Halo Tech-Cultist',
    'ordinator_sun_heretic': 'Defaced Inverted-Plate Sun-Heretic',
}

MUT_CUSTOM_MOTIFS = {
    'mut_biogel_veins',
    'mut_mycelium_web',
    'mut_barnacle_encrust',
    'mut_call_signal',
    'mut_stilled_fracture',
    'mut_ai_bus_trace',
    'mut_eclipse_defaced',
}


def _mut_motif(style, w, h, fg, bg, aspect=1.0):
    base = style.split(':')[0] if isinstance(style, str) else ''
    H_i, W_i = max(int(h), 1), max(int(w), 1)
    img = np.empty((H_i, W_i, 3), dtype=np.float64)
    img[:] = bg
    yy, xx = np.mgrid[0:H_i, 0:W_i]
    u = (xx + 0.5) / W_i
    v = (yy + 0.5) / H_i

    if base == 'mut_biogel_veins':
        vein = np.abs(np.sin(u * 2.0 * math.pi * 5.0 + 1.4 * np.sin(v * 11.0))) < 0.12
        node = np.hypot(((u * 4.0) % 1.0) - 0.5, ((v * 4.0) % 1.0) - 0.5) < 0.16
        img[vein] = 0.55 * np.asarray(bg) + 0.45 * np.asarray(fg)
        img[node] = fg
        return np.clip(img, 0.0, 1.0)

    if base == 'mut_mycelium_web':
        su = (u * 4.0) % 1.0 - 0.5
        sv = (v * 4.0) % 1.0 - 0.5
        rad = np.hypot(su, sv)
        ring = (np.abs(rad - 0.34) < 0.05) | (np.abs(rad - 0.20) < 0.04)
        hypha = np.abs(np.cos(u * 21.0 - v * 15.0) * np.sin(u * 13.0 + v * 19.0)) < 0.08
        img[hypha] = C['mut_spore_cap']
        img[ring] = fg
        return np.clip(img, 0.0, 1.0)

    if base == 'mut_barnacle_encrust':
        bu = (u * 7.0) % 1.0 - 0.5
        bv = (v * 7.0) % 1.0 - 0.5
        r_b = np.hypot(bu, bv)
        shell = (r_b > 0.14) & (r_b < 0.34)
        pit = r_b <= 0.14
        img[shell] = fg
        img[pit] = C['mut_void_slit']
        return np.clip(img, 0.0, 1.0)

    if base == 'mut_call_signal':
        w1 = np.abs(v - (0.35 + 0.12 * np.sin(u * 2.0 * math.pi * 6.0))) < 0.025
        w2 = np.abs(v - (0.68 + 0.10 * np.cos(u * 2.0 * math.pi * 8.0))) < 0.022
        star = np.hypot(((u * 6.0) % 1.0) - 0.5, ((v * 4.0) % 1.0) - 0.5) < 0.10
        img[w1 | w2] = C['copper']
        img[star] = fg
        return np.clip(img, 0.0, 1.0)

    if base == 'mut_stilled_fracture':
        crk = np.abs(np.sin(u * 17.0 + 1.8 * np.cos(v * 13.0))) < 0.07
        grad = 0.86 + 0.14 * v
        img[:] = np.asarray(bg)[None, None, :] * grad[:, :, None]
        img[crk] = fg
        return np.clip(img, 0.0, 1.0)

    if base == 'mut_ai_bus_trace':
        tu = np.abs(((u * 12.0) % 1.0) - 0.5) < 0.06
        tv = (((v * 8.0) % 1.0) < 0.08) & (((u * 6.0) % 1.0) < 0.65)
        pad = np.hypot(((u * 12.0) % 1.0) - 0.5, ((v * 8.0) % 1.0) - 0.5) < 0.12
        img[tu | tv] = fg
        img[pad] = C['gold']
        return np.clip(img, 0.0, 1.0)

    if base == 'mut_eclipse_defaced':
        su = (u * 3.0) % 1.0 - 0.5
        sv = (v * 3.0) % 1.0 - 0.5
        r_e = np.hypot(su, sv)
        corona = (r_e >= 0.24) & (r_e <= 0.33)
        umb = r_e < 0.24
        slash = np.abs(su + sv * 0.85) < 0.045
        img[corona | slash] = fg
        img[umb] = C['mut_void_slit']
        return np.clip(img, 0.0, 1.0)

    return np.clip(img, 0.0, 1.0)


@contextmanager
def _mut_motif_ctx():
    orig = paint_mod.motif
    added = []
    for k, val in MUT_COLORS.items():
        if k not in C:
            C[k] = val
            added.append(k)

    def _patched(style, w, h, fg, bg, aspect=1.0):
        base = style.split(':')[0] if isinstance(style, str) else ''
        if base in MUT_CUSTOM_MOTIFS:
            return _mut_motif(style, w, h, fg, bg, aspect=aspect)
        return orig(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _patched
    try:
        yield
    finally:
        paint_mod.motif = orig
        for k in added:
            C.pop(k, None)


def _mut_assemble(
    gid, label, slot, parts,
    covers_hair=False, covers_face=False, open_torso=False, legged=False, gill_safe=False,
):
    """Unified Valley Mutants assembler enforcing `made_by='garments'`, `_body`, `open_torso`,
    zero `Human.nipple` cutout on bare chests, `covers_face` hide_parts, and `gill_safe`."""
    entry = assemble_garment(
        gid, label, slot, 'valley_mutants', parts,
        covers_hair=covers_hair, covers_face=covers_face,
        open_torso=open_torso, legged=legged,
    )
    entry['made_by'] = 'garments'
    entry['_body'] = core.BODY_ID
    if covers_face:
        entry['covers_face'] = True
        entry['hide_parts'] = list(FULL_HEAD_HIDE_PARTS)
    if slot == 'torso' and open_torso:
        entry['open_torso'] = True
        if 'hide_parts' in entry:
            hp = [x for x in entry['hide_parts'] if x != 'Human.nipple']
            if hp:
                entry['hide_parts'] = hp
            else:
                entry.pop('hide_parts', None)
    if gill_safe:
        entry['gill_safe'] = True
    return entry


# ===========================================================================================================
# SHARED LAYER-SAFE GEOMETRY HELPERS (ZERO BLEED / ZERO FLOATING / TWO-SURFACE DORSAL CUSHIONS)
# ===========================================================================================================
def _nearest_pt(pts_flat, target):
    t = np.asarray(target, dtype=np.float64)
    idx = int(np.argmin(np.linalg.norm(pts_flat - t[None, :], axis=1)))
    return pts_flat[idx].copy()


def _snap_to_part(host_part, target_pt, push=0.002):
    """Snap an ornament anchor to the exact nearest point on `host_part` (+push outward) for <=4mm contact."""
    if isinstance(host_part, (list, tuple)):
        P_flat = np.vstack([hp.P.reshape(-1, 3) for hp in host_part if hp is not None])
    else:
        P_flat = host_part.P.reshape(-1, 3)
    p = _nearest_pt(P_flat, target_pt)
    c_ref = spine_at(min(max(float(p[2]), core.CROTCH), core.TOP)) if p[2] < core.NECK[2] + 0.02 else core.HEAD
    nrm = np.array([p[0] - c_ref[0], p[1] - c_ref[1], 0.0], dtype=np.float64)
    L_n = float(np.linalg.norm(nrm))
    nrm = (nrm / L_n) if L_n > 1e-5 else FRONT.copy()
    return p + nrm * float(push), nrm


def _dense_surface_pts(host_parts):
    """Dense subdivided vertex + edge + interior sample cloud across host `Part` grids."""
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
    """Dense subdivided bare-body trunk & clavicle surface points for `open_torso=True` harnesses."""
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
        0.6 * va + 0.2 * vb + 0.2 * vc,
        0.2 * va + 0.6 * vb + 0.2 * vc,
        0.2 * va + 0.2 * vb + 0.6 * vc,
    ])


def _pre_expand_trunk_for_sleeves(trunk_pt, slv_parts):
    """Pre-apply `assemble_garment`'s Rule A sleeve-root tuck & armscye expansion on `trunk_pt` BEFORE
    conforming shawls, plastrons, sashes, or belts so `assemble_garment` never pushes trunk through overlays."""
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


def _stand_collar(gid, paint):
    """Crisp standing neck collar (`TOP + 0.016`) covering neckline above `TOP - 0.004` single-wall trunks
    so `0 px` female `TRUNK_SKIN_CHEST` occurs."""
    return collar(f'{gid}_collar', paint, height=0.016, flare=0.006, ease=0.022, rows=5, n=40)


def _mut_sleeves(gid, paint, ease=0.016, ease_end=0.008, rows=12, n=28):
    """28-col tapered long sleeves (`ease=0.016 -> ease_end=0.008`) tucked cleanly inside `+7.0mm` proud
    28-col glove cuffs (`0 px` `SLEEVE_IN_GLOVE`)."""
    out = []
    for s in (L, R):
        a_j, e_j, h_j = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
        path = [a_j, e_j, h_j - (h_j - e_j) * 0.12]
        out.append(limb_tube(
            f'{gid}_sleeve_{s[0]}', None, None, ease, paint, n=n, rows=rows,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.135, role='sleeve', side=s[0],
        ))
    return out


def _sealed_full_gloves(gid, cuff_paint, hand_paint, finger_paint=None, knuckle_paint=None, f0=0.52, ease=0.015):
    """Articulated 5-finger gauntlets/gloves with 28-col forearm cuffs seated `+7.0mm` proud over tapered
    `0.008` sleeves (`<17.5mm` off bare forearm skin) and sealed distal wrist rim (`0 px` `SLEEVE_IN_GLOVE`)."""
    pts = list(full_gloves(
        gid, cuff_paint, hand_paint, finger_paint=finger_paint,
        knuckle_paint=knuckle_paint, f0=f0, ease=ease,
    ))
    new_pts = []
    for side in (L, R):
        a_j, e_j, h_j = J(side + 'Arm'), J(side + 'ForeArm'), J(side + 'Hand')
        p_start = e_j + (h_j - e_j) * ((f0 - 0.5) / 0.5)
        cuff_28 = limb_tube(
            f'{gid}_cuff_{side[0]}', None, None, ease + 0.001, cuff_paint or hand_paint,
            n=28, rows=8, ease_end=ease + 0.003, start_back=0.0,
            path=[p_start, h_j], bvh=core.BVH_A, rmax=0.11, role='cuff', side=side[0],
        )
        R_c = cuff_28.P.shape[0]
        for r_i in range(R_c):
            ctr = cuff_28.P[r_i].mean(axis=0)
            d = cuff_28.P[r_i] - ctr
            nrm = np.linalg.norm(d, axis=1, keepdims=True)
            if r_i == R_c - 1:
                cuff_28.P[r_i] = ctr + d * 0.62
            elif r_i == R_c - 2:
                cuff_28.P[r_i] = ctr + d * ((nrm + 0.0030) / np.maximum(nrm, 1e-6))
            else:
                cuff_28.P[r_i] = ctr + d * ((nrm + 0.0055) / np.maximum(nrm, 1e-6))
        new_pts.append(cuff_28)

    for pt in pts:
        nm = getattr(pt, 'name', '')
        if '_cuff_' in nm:
            continue
        if '_palm_' in nm:
            for r_i in (0, 1, 2):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + 0.0035) / np.maximum(nrm, 1e-6))
        new_pts.append(pt)
    return new_pts


def _push_arm_out(part, side, dr=0.010):
    """Push upper-arm pauldron Part radially outward from `Arm -> ForeArm` axis so sleeves never clip through."""
    a_j, e_j = J(side + 'Arm'), J(side + 'ForeArm')
    ax = e_j - a_j
    ax_u = ax / max(float(np.linalg.norm(ax)), 1e-6)
    x_lim = abs(float(a_j[0])) - 0.010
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


def _snug_collar_band(name, paint, host_parts=None, clearance=0.0105, bare_trunk=True):
    """Snug conformed vat-collar / rad-collar / diver-corselet band (`rows=6, n=48`, `role='band'`,
    clamped strictly medial to `abs(J('LeftArm')[0]) - 0.008`, `9-13mm` off neck/clavicle or `+10.5mm`
    proud of host wraps/sashes, `.no_conform=True` — replaces floating hula-hoop `neck_ring`)."""
    sh = collar_disc(name, 0.068, paint, drop=0.064, rows=8, n=48, scallop=0.0, ease=0.014)
    sh.P = sh.P[:6].copy()
    sh.groups = ['body'] * 6
    x_acromion = abs(float(J('LeftArm')[0])) - 0.008
    R_s, C_s = sh.P.shape[:2]
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.082 + min(0.052, (x_acromion - 0.082)) * (u_r ** 0.80)
        for c_i in range(C_s):
            px = float(sh.P[r_i, c_i, 0])
            if abs(px) > x_cap:
                sh.P[r_i, c_i, 0] = math.copysign(x_cap, px)

    chunks = []
    if host_parts:
        hp_pts = _dense_surface_pts(host_parts)
        if hp_pts is not None:
            chunks.append(hp_pts)
    if bare_trunk:
        chunks.append(_bare_trunk_surface_pts())
    surf = np.vstack(chunks) if chunks else None
    if surf is not None and len(surf) >= 16:
        surf = surf[np.abs(surf[:, 0]) <= x_acromion + 0.008]
        tree = cKDTree(surf)
        for r_i in range(R_s):
            bolster = 0.0016 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            clr = clearance + bolster
            for c_i in range(C_s):
                px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
                c2 = spine_at(min(pz, core.TOP))[:2]
                c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.020)], dtype=np.float64)
                v_out = sh.P[r_i, c_i] - c_ref
                L_out = float(np.linalg.norm(v_out))
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = tree.query(sh.P[r_i, c_i], k=min(40, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.085]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.38)
                        if ok.any():
                            req_L = float((nb_v[ok] @ u_out).max()) + clr
                            sh.P[r_i, c_i] = c_ref + u_out * max(L_out, req_L)
                if abs(float(sh.P[r_i, c_i, 0])) > x_acromion:
                    sh.P[r_i, c_i, 0] = math.copysign(x_acromion, float(sh.P[r_i, c_i, 0]))
        sh.no_conform = True
    sh.role = 'band'
    return sh


def _proud_shawl(name, width, paint, host_parts, drop=0.100, scallop=0.04, clearance=0.0108):
    """52-col proud shoulder yoke / polypore ruff / copper coil / PCB bus-plastron / defaced gorget
    (`468 < 510` verts, `role='band'`, clamped strictly medial to `|J('LeftArm')[0]| - 0.006`,
    `+10.8mm` proud, `.no_conform=True`)."""
    sh = collar_disc(
        name, min(float(width), 0.125), paint, drop=min(float(drop), 0.125),
        rows=9, n=52, scallop=scallop, ease=0.022,
    )
    sh.P[0, :, 2] += 0.006
    sh.P[1, :, 2] += 0.003
    x_acromion = abs(float(J('LeftArm')[0])) - 0.006
    R_s, C_s = sh.P.shape[:2]
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.088 + (x_acromion - 0.088) * (u_r ** 0.75)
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

    surf = _dense_surface_pts(host_parts) if host_parts else None
    if surf is not None and len(surf) >= 16:
        surf = surf[np.abs(surf[:, 0]) <= x_acromion + 0.012]
        tree = cKDTree(surf)
        for r_i in range(R_s):
            bolster = 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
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
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.10]]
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
                if abs(float(sh.P[r_i, c_i, 0])) > x_acromion:
                    px_cl = math.copysign(x_acromion, float(sh.P[r_i, c_i, 0]))
                    sh.P[r_i, c_i, 0] = px_cl
                    py_cl, pz_cl = float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
                    dy_cl = py_cl - float(c2[1])
                    near_cl = surf[(np.abs(surf[:, 0] - px_cl) <= 0.018) & (np.abs(surf[:, 1] - py_cl) <= 0.024)]
                    if len(near_cl) and abs(dy_cl) <= 0.068:
                        sh.P[r_i, c_i, 2] = max(pz_cl, float(near_cl[:, 2].max()) + clr)
                    near_yz = surf[(np.abs(surf[:, 0] - px_cl) <= 0.018) & (np.abs(surf[:, 2] - sh.P[r_i, c_i, 2]) <= 0.020)]
                    if len(near_yz) and abs(dy_cl) > 0.025:
                        if dy_cl < 0:
                            sh.P[r_i, c_i, 1] = min(py_cl, float(near_yz[:, 1].min()) - clr)
                        else:
                            sh.P[r_i, c_i, 1] = max(py_cl, float(near_yz[:, 1].max()) + clr)
        sh.no_conform = True
    sh.role = 'band'
    return sh


def _proud_crossed_sash(name, paint, host_parts=None, width=0.066, clearance=0.0110, bare_trunk=True):
    """64-col proud diagonal vat-conduit / vault-cable / kelp-net baldric (`role='band'`, clamped medial
    to acromion, `+11.0mm` proud over female chest-wraps & bare trunk, `.no_conform=True`)."""
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.014, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    x_acromion = abs(float(J('LeftArm')[0])) - 0.006
    chunks = []
    if host_parts:
        hp_pts = _dense_surface_pts(host_parts)
        if hp_pts is not None:
            chunks.append(hp_pts)
    if bare_trunk:
        chunks.append(_bare_trunk_surface_pts())
    surf = np.vstack(chunks) if chunks else None
    if surf is not None and len(surf) >= 16:
        surf = surf[np.abs(surf[:, 0]) <= x_acromion + 0.035]
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        for r_i in range(R_s):
            bolster = 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            clr = clearance + bolster
            for c_i in range(C_s):
                px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                if pz >= core.TOP - 0.055:
                    u_sh = min(1.0, max(0.0, (pz - (core.TOP - 0.055)) / 0.055))
                    x_lim = (1.0 - u_sh) * x_acromion + u_sh * 0.106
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
                if pz2 < core.TOP - 0.025:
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
                                    s.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                    s.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
        s.no_conform = True
    s.role = 'band'
    return s


def _proud_belt(name, z_bot, z_top, paint, host_parts=None, clearance=0.0102, bare_trunk=False, extra_kilt_ease=0.0):
    """52-col proud waist restraint/girdle/bus-belt (`role='band'`, `+10.2mm` proud, `.no_conform=True`)."""
    z0, z1 = max(float(z_bot), float(z_top)), min(float(z_bot), float(z_top))
    b_pt = torso_tube(name, z0, z1, 0.035, paint, n=52, rows=7, hull_from=z0, role='band')
    chunks = []
    if host_parts:
        hp_pts = _dense_surface_pts(host_parts)
        if hp_pts is not None:
            chunks.append(hp_pts)
    if bare_trunk or extra_kilt_ease > 0.0:
        bt = _bare_trunk_surface_pts().copy()
        if extra_kilt_ease > 0.0:
            for k_i in range(len(bt)):
                c2_b = spine_at(min(float(bt[k_i, 2]), core.TOP))[:2]
                dxy = bt[k_i, :2] - c2_b
                rn = math.hypot(float(dxy[0]), float(dxy[1]))
                if rn > 1e-6:
                    bt[k_i, :2] = c2_b + dxy * ((rn + extra_kilt_ease) / rn)
        chunks.append(bt)
    surf = np.vstack(chunks) if chunks else None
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


def _conform_front_ornament(part, host_parts, clearance=0.0045, bare_trunk=False):
    """Seat chest valve/blister/astrolabe/core-node/eclipse medallion `+4.5mm` proud onto host surface
    (`<=8.5mm` distance so `Gate 2` `is_chest_btn <= 10.5mm` and `core.py <= 18.0mm` pass with zero float)."""
    chunks = []
    if host_parts:
        hp = _dense_surface_pts(host_parts)
        if hp is not None:
            chunks.append(hp)
    if bare_trunk:
        chunks.append(_bare_trunk_surface_pts())
    surf = np.vstack(chunks) if chunks else None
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
            near = surf[(np.abs(surf[:, 0] - v[0]) <= 0.022) & (np.abs(surf[:, 2] - v[2]) <= 0.022)]
            if len(near):
                v_proj = float((v[:2] - c2) @ u_dir)
                h_proj = float(((near[:, :2] - c2[None, :]) @ u_dir).max())
                min_gap = min(min_gap, v_proj - h_proj)
        if min_gap < 1e8:
            shift = clearance - min_gap
            part.P[..., 0] += u_dir[0] * shift
            part.P[..., 1] += u_dir[1] * shift
    part.no_conform = True
    part.role = 'band'
    return part


def _fitted_female_chest_wrap(gid_t, wrap_paint):
    """48-col fitted female bandage/kelp/biogel chest-wrap (`CHEST - 0.056 .. CHEST + 0.056`, `9x48=432v`)
    leaving abdomen and lower intercostal rib-gills open while giving clean `open_torso=True` bust coverage."""
    return torso_tube(
        f'{gid_t}_chest_wrap', core.CHEST + 0.056, core.CHEST - 0.056, 0.015,
        wrap_paint, n=48, rows=9,
    )


def _mut_kilt(gid, paint_main, z_bot, flare=0.075, jagged=0.045):
    """Cloth-simulated tattered mutant/ghoul/kelp kilt reaching `WAIST + 0.022` with tapered top waistband
    tucked cleanly inside `open_torso` waist belts."""
    WAIST, CROTCH = core.WAIST, core.CROTCH
    z_top = WAIST + 0.022
    kilt = torso_tube(
        f'{gid}_kilt', z_bot, z_top, ease=0.022, paint=paint_main,
        n=42, rows=16, hang_from=WAIST - 0.035, flare=max(float(flare), 0.065),
        group_below=CROTCH + 0.02, hull_from=WAIST - 0.020, jagged=jagged,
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
        if z_r >= WAIST - 0.050:
            t_w = float(np.clip((z_r - (WAIST - 0.050)) / 0.072, 0.0, 1.0))
            shrink = 0.0095 * t_w
            scale = np.maximum(0.05, rad - shrink) / rad
            P_k[r_i, :, 0] = c_r[0] + dx * scale
            P_k[r_i, :, 1] = c_r[1] + dy * scale
    return [kilt]


def _mut_trousers(gid, paint):
    """Tapered cultist/delver trousers reaching `WAIST + 0.022` (`>=8.5cm` overlap under closed tunics)
    and tapered to `ease_end=0.008` at the ankle so `+8mm` proud boots never calf-clip (`Gate 7` & `7B`)."""
    pts = list(trousers(gid, paint, ease=0.012, ease_end=0.008, cuff=core.ANKLE + 0.07, bag=0.004, rows=14, n=24))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.022)
    return pts


def _mut_sandal(gid, paint_sole, paint_strap, guard=False, laces=2, strap_paint2=None):
    """Open-foot mutant ankle-irons / ghoul foot-wraps / reef sandals (`hides <= 40`, `Gate 2B` & `2C` clean).
    Explicitly sets `role='band'` on all non-sole parts so GIDs containing `'_foot_'` (e.g. `ghoul_foot_rags`)
    NEVER trigger `core.py`'s `'foot_us'` boot-sole weld bug!"""
    pts = list(sandal(gid, paint_sole, paint_strap, guard=guard, laces=laces, strap_paint2=strap_paint2))
    for pt in pts:
        if getattr(pt, 'role', None) != 'sole':
            pt.role = 'band'
            nm = getattr(pt, 'name', '')
            if nm.endswith('_L'):
                pt.side = 'L'
            elif nm.endswith('_R'):
                pt.side = 'R'
    return pts


def _mark_rigid_dorsal(parts):
    """Lock all rigid Spine2 dorsal parts (`no_conform=True`, `role='drape'`) so `Rule D_back` never pulls them inward."""
    for pt in parts:
        if pt is not None:
            pt.no_conform = True
            pt.role = 'drape'
    return parts


def _dorsal_pad(gid, pad_paint, z_off=-0.01, size=(0.18, 0.22), host_torso=None):
    """Two-surface 3D contoured `Spine2` dorsal saddle cushion (`Runbook §1.2`):
      - Inner (anterior) face sits at `+12mm` off bare back skin (`<=18.0mm` bare-body check in `core.py`!).
      - Outer (posterior) mounting face sits at `+53mm` off bare back skin (`>= +11mm` proud behind paired
        `host_torso` robe & shoulder yoke -> `0 px` `COAT_THROUGH_BACK`!).
      - `out=BACK_DIR`, `role='drape'`, `.no_conform=True`, ZERO anterior `pack_straps`."""
    zc = core.CHEST + float(z_off)
    hw = 0.5 * float(size[0])
    hh = 0.5 * float(size[1])
    z_lo_p, z_hi_p = zc - hh - 0.02, zc + hh + 0.02
    back_v = core.CO[
        (core.CO[:, 1] > 0.02)
        & (np.abs(core.CO[:, 0]) <= hw + 0.03)
        & (core.CO[:, 2] >= z_lo_p)
        & (core.CO[:, 2] <= z_hi_p)
    ]
    y_skin_med = float(np.percentile(back_v[:, 1], 88)) if len(back_v) else 0.115
    y_skin_max = float(np.percentile(back_v[:, 1], 96)) if len(back_v) else 0.125

    y_mount = y_skin_max + 0.053
    if host_torso is not None:
        ts = _dense_surface_pts(host_torso)
        if ts is not None and len(ts):
            tm = (
                (ts[:, 1] > 0.03)
                & (np.abs(ts[:, 0]) <= hw + 0.025)
                & (ts[:, 2] >= z_lo_p)
                & (ts[:, 2] <= z_hi_p)
            )
            if tm.any():
                y_mount = max(y_mount, float(np.percentile(ts[tm, 1], 98)) + 0.012)

    def _local_skin_y(px, pz):
        if not len(back_v):
            return y_skin_med
        sub = back_v[(np.abs(back_v[:, 0] - px) <= 0.028) & (np.abs(back_v[:, 2] - pz) <= 0.028)]
        if len(sub) >= 3:
            return float(np.percentile(sub[:, 1], 92))
        return y_skin_med

    n_cols = 20
    angles = np.linspace(0.0, 2.0 * math.pi, n_cols, endpoint=False)
    rad_scales = (0.04, 0.55, 0.98, 1.02, 0.98, 0.52, 0.04)
    Q_p = np.zeros((len(rad_scales), n_cols, 3), dtype=np.float64)
    for r_i, sc in enumerate(rad_scales):
        for c_i, ang in enumerate(angles):
            px = math.cos(ang) * hw * sc
            pz = zc + math.sin(ang) * hh * sc
            y_in = _local_skin_y(px, pz) + 0.012
            if r_i <= 1:
                py = y_in
            elif r_i == 2:
                py = y_in + 0.002
            elif r_i == 3:
                py = 0.45 * y_in + 0.55 * y_mount
            elif r_i == 4:
                py = y_mount - 0.002
            else:
                py = y_mount
            Q_p[r_i, c_i] = [px, py, pz]

    pad = Part(f'{gid}_pad', Q_p, True, ['body'] * len(rad_scales), pad_paint, rigid_joint='Spine2', role='drape')
    pad.no_conform = True
    p_mount = np.array([0.0, y_mount, zc], dtype=np.float64)
    return pad, p_mount


def _open_brow_bowl(name, paint, f_low=-0.09, f_brow=0.63, high=1.15, ease=0.019, rows=15, n=40):
    """360-degree closed skullcap/cowl bowl extending down rear occiput to `f_low = -0.09` (`0 px` `REAR_SCALP_BALD`)
    while keeping front brow strictly `>= max(f_eyes + 0.098, 0.625)` (`Gate 2E` eyeline clear)."""
    a, b, up, bk, left, _fn, f_eyes, _fb, _fc, _xe = head_landmarks_exact()
    H = float(np.linalg.norm(b - a))
    f_brow_eff = max(float(f_brow), float(f_eyes) + 0.098, 0.625)
    f_low_eff = min(float(f_low), -0.085)
    high_eff = max(float(high), 1.14)
    ease_eff = max(float(ease), 0.0185)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    f_rim = np.full(n, f_low_eff, dtype=np.float64)
    half_span = 0.56 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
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
            f_ij = float(f_rim[j]) + (high_eff - float(f_rim[j])) * u
            c_pos = a + (b - a) * f_ij
            if f_ij <= 0.74:
                c_ray = a + (b - a) * max(f_ij, 0.16)
                h_hit = first_hit(c_ray, d)
                r_ij = (float(h_hit) if (h_hit is not None and 0.045 < h_hit < 0.145) else (r_eq[j] - ease_eff)) + ease_eff
            else:
                u_top = min(1.0, (f_ij - 0.74) / max(0.08, high_eff - 0.74))
                r_ij = r_eq[j] * max(0.04, math.sqrt(max(0.0, 1.0 - u_top ** 1.68)))
                if f_ij <= 0.96:
                    h_hit = first_hit(a + (b - a) * f_ij, d)
                    if h_hit is not None and 0.020 < h_hit < 0.145:
                        r_ij = max(r_ij, float(h_hit) + ease_eff)
            Q[i, j] = c_pos + d * max(r_ij, 0.004)
    apex = b + up * max(0.030, (high_eff - 1.0) * H + ease_eff * 0.55)
    Q[-1] = apex + (Q[-1] - apex) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _cultist_or_mutant_mask(gid, cowl_paint, face_paint, bar_paint, eye_paint, mode='slits'):
    """Full occipital hood/helm (`f_low = -0.09`) + sculpted faceplate + flush-seated visor bars, optics,
    intubation tubes, angler lures, tuning aerials, or broken heretic horns (`covers_face=True`, `0` float)."""
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    fwd = -bk
    bowl = _open_brow_bowl(f'{gid}_cowl', cowl_paint, f_low=-0.09, f_brow=0.63, high=1.15, ease=0.019)
    face = sculpted_faceplate(
        f'{gid}_faceplate', face_paint, f_top=0.76, f_bot=-0.05, ease=0.015,
        brow_relief=0.013, nose_relief=0.019, chin_relief=0.010,
    )
    parts = [bowl, face]
    fp_flat = face.P.reshape(-1, 3)
    bw_flat = bowl.P.reshape(-1, 3)

    if mode != 'ghoul_goggles':
        b_l = _nearest_pt(fp_flat, a + (b - a) * f_brow + left * 0.056 + fwd * 0.10)
        b_m = _nearest_pt(fp_flat, a + (b - a) * (f_brow + 0.01) + fwd * 0.115)
        b_r = _nearest_pt(fp_flat, a + (b - a) * f_brow - left * 0.056 + fwd * 0.10)
        parts.append(tube(
            f'{gid}_brow_bar', [b_r + fwd * 0.0035, b_m + fwd * 0.0040, b_l + fwd * 0.0035],
            0.0055, bar_paint, n=8, rigid_joint='Head',
        ))

        n_top = _nearest_pt(fp_flat, a + (b - a) * f_brow + fwd * 0.115)
        n_mid = _nearest_pt(fp_flat, a + (b - a) * f_nose + fwd * 0.125)
        n_bot = _nearest_pt(fp_flat, a + (b - a) * 0.08 + fwd * 0.110)
        parts.append(tube(
            f'{gid}_nasal_bar', [n_top + fwd * 0.0035, n_mid + fwd * 0.0040, n_bot + fwd * 0.0035],
            0.0052, bar_paint, n=8, rigid_joint='Head',
        ))

    if mode == 'cyclops':
        p_cyc = _nearest_pt(fp_flat, a + (b - a) * f_eyes + fwd * 0.12)
        bz = rosette(
            f'{gid}_bezel', p_cyc + fwd * 0.0035, fwd, left, 0.028,
            P('mut_void_slit', 0.02, fabric='metal.iron'), n=14, thick=0.010, rigid_joint='Head',
        )
        op = rosette(
            f'{gid}_optic', p_cyc + fwd * 0.0065, fwd, left, 0.016,
            eye_paint, n=12, thick=0.008, rigid_joint='Head',
        )
        parts.extend([bz, op])
    elif mode == 'ghoul_goggles':
        for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
            p_gg = _nearest_pt(fp_flat, a + (b - a) * f_eyes + left * (sgn * x_eye) + fwd * 0.11)
            gg = rosette(
                f'{gid}_cracked_goggle_{tag}', p_gg + fwd * 0.0035, fwd, left, 0.021,
                eye_paint, n=12, thick=0.009, rigid_joint='Head',
            )
            parts.append(gg)
    else:
        for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
            p_in = _nearest_pt(fp_flat, a + (b - a) * f_eyes + left * (sgn * (x_eye * 0.52)) + fwd * 0.11)
            p_out = _nearest_pt(fp_flat, a + (b - a) * f_eyes + left * (sgn * (x_eye * 1.48)) + fwd * 0.10)
            parts.append(tube(
                f'{gid}_eyeslit_{tag}', [p_in + fwd * 0.0035, p_out + fwd * 0.0035],
                0.0055, eye_paint, n=8, rigid_joint='Head',
            ))

    if mode == 'vat_intubation':
        p_mth = _nearest_pt(fp_flat, a + (b - a) * 0.12 + fwd * 0.115)
        parts.append(horn(
            f'{gid}_feed_tube', [p_mth - fwd * 0.003, p_mth + fwd * 0.044 - up * 0.034],
            0.022, 0.015, eye_paint, n=10, rows=6, rigid_joint='Head',
        ))
    elif mode == 'angler_lure':
        lure_pt = _nearest_pt(bw_flat, a + (b - a) * 0.94 + fwd * 0.065)
        parts.append(horn(
            f'{gid}_angler_illicium',
            [lure_pt - up * 0.004 - fwd * 0.002, lure_pt + up * 0.072 + fwd * 0.052, lure_pt + up * 0.044 + fwd * 0.092],
            0.013, 0.016, eye_paint, n=10, rows=6, rigid_joint='Head',
        ))
    elif mode == 'call_aerials':
        for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
            p_ant = _nearest_pt(bw_flat, a + (b - a) * 0.90 + left * (sgn * 0.072))
            parts.append(horn(
                f'{gid}_aerial_{tag}',
                [p_ant - up * 0.004, p_ant + up * 0.13 + left * (sgn * 0.030)],
                0.011, 0.004, bar_paint, n=8, rows=6, rigid_joint='Head',
            ))
    elif mode == 'broken_horns':
        p_hl = _nearest_pt(bw_flat, a + (b - a) * 0.88 + left * 0.072)
        p_hr = _nearest_pt(bw_flat, a + (b - a) * 0.88 - left * 0.072)
        parts.append(horn(
            f'{gid}_stump_L', [p_hl - up * 0.004, p_hl + up * 0.045 + left * 0.022],
            0.018, 0.014, bar_paint, n=8, rows=5, rigid_joint='Head',
        ))
        parts.append(horn(
            f'{gid}_stump_R', [p_hr - up * 0.004, p_hr + up * 0.085 - left * 0.030],
            0.018, 0.006, bar_paint, n=8, rows=5, rigid_joint='Head',
        ))
    return parts


# ===========================================================================================================
# 8 VALLEY MUTANTS, GHOULS, DROWNED SPAWN & CULTIST TIERS (`mut_{s}_*`)
# ===========================================================================================================
def _build_valley_mutants_tiers(sex):
    entries = []
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    void_p = P('mut_void_slit', 0.02, fabric='metal.iron')

    # -------------------------------------------------------------------------------------------------------
    # 1. biogel_vat_brute — Ruptured Biogel Vat-Graft Brute (`Blade` / `Valley` Bio-Labs)
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'mut_{sex}_vat_intubation_helm'
    graft_p = P('mut_graft_bone', 0.05, [
        B('bottom', 0.0, 0.04, 'solid', 'mut_biogel_dark'),
    ], [PN(0.0, 1.0, 'mut_biogel_veins', 'mut_biogel_lime', 'mut_graft_bone', 0.18)], fabric='armor.biogel.vat')
    gel_glow = P('mut_biogel_lime', 0.02, [B('top', 0.0, 0.02, 'solid', 'mut_biogel_dark')], fabric='armor.biogel.vat')
    iron_p = P('iron', 0.04, fabric='metal.iron')
    vb_head = _cultist_or_mutant_mask(gid_h, graft_p, graft_p, iron_p, gel_glow, mode='vat_intubation')
    entries.append(_mut_assemble(
        gid_h, 'Calcified Vat-Graft Skullcap & Biogel Intubation Mask', 'head',
        vb_head, covers_hair=True, covers_face=True,
    ))

    gid_t = f'mut_{sex}_vat_graft_carapace'
    vb_wrap_list = [_fitted_female_chest_wrap(gid_t, P('mut_biogel_dark', 0.05, fabric='hide.gut'))] if sex == 'f' else []
    vb_sash = _proud_crossed_sash(
        f'{gid_t}_biogel_conduit',
        P('mut_biogel_dark', 0.04, [B('top', 0.0, 0.02, 'solid', 'mut_biogel_lime')], fabric='armor.biogel.vat'),
        host_parts=vb_wrap_list, width=0.066, clearance=0.0110, bare_trunk=True,
    )
    vb_col = _snug_collar_band(
        f'{gid_t}_vat_collar', iron_p, host_parts=vb_wrap_list + [vb_sash], clearance=0.0105, bare_trunk=True,
    )
    vb_belt = _proud_belt(
        f'{gid_t}_restraint_clamp', core.WAIST - 0.024, core.WAIST + 0.026, iron_p,
        host_parts=vb_wrap_list + [vb_sash], clearance=0.0102, bare_trunk=True, extra_kilt_ease=0.014,
    )
    vb_pL = _push_arm_out(pauldron(f'{gid_t}_osteoderm_L', L, graft_p, ease=0.012), L, dr=0.004)
    p_anc_vb, nrm_vb = _snap_to_part(vb_wrap_list + [vb_sash], chest_front(core.CHEST + 0.02, 0.018), push=0.002)
    vb_port = rosette(f'{gid_t}_chest_valve', p_anc_vb, nrm_vb, left, 0.032, gel_glow, n=12, thick=0.010)
    _conform_front_ornament(vb_port, vb_wrap_list + [vb_sash], clearance=0.0045, bare_trunk=True)
    vb_torso_parts = vb_wrap_list + [vb_sash, vb_col, vb_belt, vb_pL, vb_port]
    entries.append(_mut_assemble(
        gid_t, 'Calcified Osteoderm Shoulder-Graft & Glowing Biogel Valve Harness', 'torso',
        vb_torso_parts, open_torso=True,
    ))

    gid_g = f'mut_{sex}_vat_bone_clamps'
    entries.append(_mut_assemble(
        gid_g, 'Hypertrophied Bone-Graft & Vat-Clamp Claws', 'gloves',
        _sealed_full_gloves(gid_g, iron_p, graft_p, knuckle_paint=gel_glow),
    ))

    gid_l = f'mut_{sex}_vat_shredded_kilt'
    vat_rag_p = P('mut_biogel_dark', 0.06, [
        B('bottom', 0.0, 0.06, 'rays', 'mut_biogel_lime', 'mut_biogel_dark', 0.03),
    ], [PN(0.0, 1.0, 'mut_biogel_veins', 'mut_biogel_lime', 'mut_biogel_dark', 0.20)], fabric='armor.biogel.vat')
    entries.append(_mut_assemble(
        gid_l, 'Ruptured Vat-Membrane & Restraint-Strap Kilt', 'legs',
        _mut_kilt(gid_l, vat_rag_p, core.KNEE + 0.04, flare=0.075, jagged=0.045),
        legged=False,
    ))

    gid_f = f'mut_{sex}_vat_ankle_irons'
    entries.append(_mut_assemble(
        gid_f, 'Snapped Vat-Stanchion Iron Ankle-Shackles', 'feet',
        _mut_sandal(gid_f, P('mut_biogel_dark', 0.06), iron_p, laces=2),
    ))

    gid_b = f'mut_{sex}_vat_spine_tank'
    pad, p_mnt = _dorsal_pad(gid_b, graft_p, host_torso=vb_torso_parts)
    vtank = horn(
        f'{gid_b}_biogel_cylinder',
        [p_mnt - up * 0.13 + BACK_DIR * 0.052, p_mnt + up * 0.15 + BACK_DIR * 0.056],
        0.056, 0.052, gel_glow, n=14, rows=7, rigid_joint='Spine2',
    )
    entries.append(_mut_assemble(
        gid_b, 'Ruptured Glowing Biogel Dorsal Spine-Cylinder', 'back',
        _mark_rigid_dorsal([pad, vtank]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 2. spore_husk_shambler — Mycelial Shelf-Fungus Spore-Husk Shambler (`Mungo` / Karst)
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'mut_{sex}_spore_polypore_crown'
    sp_cap_p = P('mut_spore_cap', 0.05, [
        B('bottom', 0.0, 0.06, 'rays', 'mut_spore_gill', 'mut_spore_cap', 0.025),
    ], [PN(0.0, 1.0, 'mut_mycelium_web', 'mut_spore_gill', 'mut_spore_cap', 0.18)], fabric='skin.amphibian.warty_toad')
    myc_p = P('mut_mycelium_rot', 0.06, [
        B('bottom', 0.0, 0.05, 'solid', 'mut_spore_cap'),
    ], [PN(0.0, 1.0, 'mut_mycelium_web', 'mut_spore_gill', 'mut_mycelium_rot', 0.20)], fabric='cloth.weave.burlap')
    sp_dome = _open_brow_bowl(f'{gid_h}_mycelial_dome', myc_p, f_low=-0.09, f_brow=0.64, high=1.15, ease=0.019)
    fcap = conical_hat(f'{gid_h}_fruiting_cap', sp_cap_p, f_base=0.70, f_top=1.24, r_base=0.27, rows=10, n=40)
    fc_flat = fcap.P.reshape(-1, 3)
    sh_l = blob(
        f'{gid_h}_shelf_L', _nearest_pt(fc_flat, a + (b - a) * 0.88 + left * 0.12) - left * 0.003,
        (0.090, 0.052, 0.034), P('mut_spore_gill', 0.04), n=10, rows=5, out=left, rigid_joint='Head',
    )
    sh_r = blob(
        f'{gid_h}_shelf_R', _nearest_pt(fc_flat, a + (b - a) * 0.94 - left * 0.11) + left * 0.003,
        (0.082, 0.048, 0.030), P('mut_spore_gill', 0.04), n=10, rows=5, out=-left, rigid_joint='Head',
    )
    entries.append(_mut_assemble(
        gid_h, 'Tiered Bioluminescent Polypore Fruiting-Cap Crown', 'head',
        [sp_dome, fcap, sh_l, sh_r], covers_hair=True,
    ))

    gid_t = f'mut_{sex}_spore_mycelium_tunic'
    sp_tun = torso_tube(f'{gid_t}_rotted_tunic', core.TOP - 0.004, core.WAIST - 0.068, 0.024, myc_p, n=44, rows=14)
    sp_ncol = _stand_collar(gid_t, myc_p)
    sp_slvs = _mut_sleeves(gid_t, myc_p)
    _pre_expand_trunk_for_sleeves(sp_tun, sp_slvs)
    sp_yoke = _proud_shawl(f'{gid_t}_fungal_ruff', 0.120, sp_cap_p, [sp_tun, sp_ncol], drop=0.100, scallop=0.05)
    sp_belt = _proud_belt(
        f'{gid_t}_rhizome_cord', core.WAIST - 0.024, core.WAIST + 0.022, sp_cap_p,
        host_parts=[sp_tun], clearance=0.0102,
    )
    sp_torso_parts = [sp_tun, sp_ncol] + sp_slvs + [sp_yoke, sp_belt]
    entries.append(_mut_assemble(
        gid_t, 'Cordyceps-Colonized Delver Tunic & Polypore Shelf-Ruff', 'torso', sp_torso_parts,
    ))

    gid_g = f'mut_{sex}_spore_hyphae_claws'
    entries.append(_mut_assemble(
        gid_g, 'Mycelial-Hyphae Encrusted Shambler Hands', 'gloves',
        _sealed_full_gloves(gid_g, sp_cap_p, myc_p, finger_paint=P('mut_spore_gill', 0.04)),
    ))

    gid_l = f'mut_{sex}_spore_rotted_trousers'
    entries.append(_mut_assemble(
        gid_l, 'Spore-Mottled Rotted Canvas Delver Trousers', 'legs',
        _mut_trousers(gid_l, myc_p), legged=True,
    ))

    gid_f = f'mut_{sex}_spore_root_boots'
    entries.append(_mut_assemble(
        gid_f, 'Rhizome-Bound Karst Bog Boots', 'feet',
        boots(gid_f, P('bark', 0.07), sp_cap_p, top=0.38, ease_top=0.024),
    ))

    gid_b = f'mut_{sex}_spore_pustule_cluster'
    pad, p_mnt = _dorsal_pad(gid_b, sp_cap_p, host_torso=sp_torso_parts)
    sac1 = blob(
        f'{gid_b}_spore_sac_main', p_mnt + up * 0.02 + BACK_DIR * 0.007, (0.18, 0.082, 0.20),
        P('mut_spore_gill', 0.03, [B('top', 0.0, 0.04, 'solid', 'mut_spore_cap')]),
        n=14, rows=6, out=BACK_DIR, rigid_joint='Spine2',
    )
    sac2 = blob(
        f'{gid_b}_spore_sac_low', p_mnt - up * 0.06 + left * 0.042 + BACK_DIR * 0.005, (0.11, 0.064, 0.11),
        sp_cap_p, n=10, rows=5, out=BACK_DIR, rigid_joint='Spine2',
    )
    entries.append(_mut_assemble(
        gid_b, 'Bloated Bioluminescent Dorsal Spore-Sac Cluster', 'back',
        _mark_rigid_dorsal([pad, sac1, sac2]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 3. valley_feral_ghoul — Ancient's Valley Desiccated Radiation Feral Ghoul
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'mut_{sex}_ghoul_bandage_goggles'
    gh_rag = P('mut_ghoul_ash', 0.07, [B('bottom', 0.0, 0.04, 'solid', 'soot')], fabric='cloth.weave.burlap')
    rust_c = P('rust', 0.06, [B('top', 0.0, 0.02, 'solid', 'soot')], fabric='metal.iron')
    rad_lens = P('mut_rad_lesion', 0.03, [B('top', 0.0, 0.02, 'solid', 'rust')], fabric='glass.moonglass.leaded')
    gh_head = _cultist_or_mutant_mask(gid_h, gh_rag, gh_rag, rust_c, rad_lens, mode='ghoul_goggles')
    entries.append(_mut_assemble(
        gid_h, 'Scorched Rad-Burn Head-Wraps & Cracked Salvage Goggles', 'head',
        gh_head, covers_hair=True, covers_face=True,
    ))

    gid_t = f'mut_{sex}_ghoul_rebar_harness'
    gh_wrap_list = [_fitted_female_chest_wrap(gid_t, gh_rag)] if sex == 'f' else []
    gh_sash = _proud_crossed_sash(
        f'{gid_t}_cable_strap', rust_c, host_parts=gh_wrap_list, width=0.058, clearance=0.0110, bare_trunk=True,
    )
    gh_col = _snug_collar_band(
        f'{gid_t}_rad_collar', rust_c, host_parts=gh_wrap_list + [gh_sash], clearance=0.0105, bare_trunk=True,
    )
    gh_belt = _proud_belt(
        f'{gid_t}_scrap_belt', core.WAIST - 0.024, core.WAIST + 0.026, rust_c,
        host_parts=gh_wrap_list + [gh_sash], clearance=0.0102, bare_trunk=True, extra_kilt_ease=0.014,
    )
    p_anc_gh, nrm_gh = _snap_to_part(gh_wrap_list + [gh_sash], chest_front(core.CHEST + 0.025, 0.016), push=0.002)
    gh_nod = rosette(
        f'{gid_t}_rad_blister', p_anc_gh, nrm_gh, left, 0.028,
        P('mut_rad_lesion', 0.03, fabric='glass.moonglass.leaded'), n=12, thick=0.010,
    )
    _conform_front_ornament(gh_nod, gh_wrap_list + [gh_sash], clearance=0.0045, bare_trunk=True)
    gh_torso_parts = gh_wrap_list + [gh_sash, gh_col, gh_belt, gh_nod]
    entries.append(_mut_assemble(
        gid_t, 'Corroded Vault-Cable Harness & Isotope Lesion Scar', 'torso',
        gh_torso_parts, open_torso=True,
    ))

    gid_g = f'mut_{sex}_ghoul_rag_talons'
    entries.append(_mut_assemble(
        gid_g, 'Scorched Rag-Wrapped Feral Ghoul Hands', 'gloves',
        _sealed_full_gloves(gid_g, gh_rag, P('soot', 0.06, fabric='leather.buckskin')),
    ))

    gid_l = f'mut_{sex}_ghoul_vault_tatters'
    gh_k_p = P('mut_ghoul_ash', 0.07, [
        B('bottom', 0.0, 0.06, 'solid', 'soot'),
        B('top', 0.0, 0.04, 'solid', 'mut_rad_lesion'),
    ], fabric='cloth.weave.burlap')
    entries.append(_mut_assemble(
        gid_l, 'Shredded Rad-Scorched Vault Jumpsuit Tatters', 'legs',
        _mut_kilt(gid_l, gh_k_p, core.KNEE + 0.04, flare=0.075, jagged=0.055),
        legged=False,
    ))

    gid_f = f'mut_{sex}_ghoul_foot_rags'
    entries.append(_mut_assemble(
        gid_f, 'Tattered Ash-Stained Foot-Wraps', 'feet',
        _mut_sandal(gid_f, P('soot', 0.07), gh_rag, guard=True, laces=2, strap_paint2=rust_c),
    ))

    gid_b = f'mut_{sex}_ghoul_vent_brace'
    pad, p_mnt = _dorsal_pad(gid_b, rust_c, host_torso=gh_torso_parts)
    grille = blob(
        f'{gid_b}_vent_louvre', p_mnt + BACK_DIR * 0.004, (0.16, 0.055, 0.21),
        P('rust', 0.06, [B('top', 0.0, 0.04, 'stripes', 'soot', 'mut_rad_lesion', 0.025)],
          fabric='armor.salvage.tread_plate'),
        n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2',
    )
    entries.append(_mut_assemble(
        gid_b, 'Rusted Vault-Ventilation Spine-Brace', 'back',
        _mark_rigid_dorsal([pad, grille]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 4. tethis_drowned_spawn — `Tethis` Barnacle-Crusted Abyssal Drowned Spawn (`gill_safe=True`)
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'mut_{sex}_drowned_barnacle_helm'
    barn_p = P('mut_drowned_kelp', 0.06, [
        B('bottom', 0.0, 0.04, 'solid', 'verdigris'),
    ], [PN(0.0, 1.0, 'mut_barnacle_encrust', 'mut_barnacle_grey', 'mut_drowned_kelp', 0.18)],
       fabric='armor.salvage.ark_barnacle')
    verd_p = P('verdigris', 0.05, fabric='metal.bronze.verdigris')
    lure_glow = P('mut_abyss_lure', 0.02, fabric='glass.moonglass.leaded')
    dr_head = _cultist_or_mutant_mask(gid_h, barn_p, barn_p, verd_p, lure_glow, mode='angler_lure')
    entries.append(_mut_assemble(
        gid_h, 'Barnacle-Encrusted Diver Collar & Bioluminescent Esca-Lure', 'head',
        dr_head, covers_hair=True, covers_face=True,
    ))

    gid_t = f'mut_{sex}_drowned_kelp_carapace'
    dr_wrap_list = [_fitted_female_chest_wrap(gid_t, P('mut_drowned_kelp', 0.06, fabric='cloth.seaweed'))] if sex == 'f' else []
    dr_sash = _proud_crossed_sash(
        f'{gid_t}_kelp_net', barn_p, host_parts=dr_wrap_list, width=0.068, clearance=0.0110, bare_trunk=True,
    )
    dr_col = _snug_collar_band(
        f'{gid_t}_corselet_ring', verd_p, host_parts=dr_wrap_list + [dr_sash], clearance=0.0105, bare_trunk=True,
    )
    dr_belt = _proud_belt(
        f'{gid_t}_lead_girdle', core.WAIST - 0.024, core.WAIST + 0.026, verd_p,
        host_parts=dr_wrap_list + [dr_sash], clearance=0.0102, bare_trunk=True, extra_kilt_ease=0.014,
    )
    dr_pR = _push_arm_out(pauldron(f'{gid_t}_barnacle_pauldron_R', R, barn_p, ease=0.012), R, dr=0.004)
    dr_torso_parts = dr_wrap_list + [dr_sash, dr_col, dr_belt, dr_pR]
    entries.append(_mut_assemble(
        gid_t, 'Razor-Barnacle Shoulder Crust & Sodden Kelp Rigging', 'torso',
        dr_torso_parts, open_torso=True, gill_safe=True,
    ))

    gid_g = f'mut_{sex}_drowned_coral_claws'
    entries.append(_mut_assemble(
        gid_g, 'Barnacle-Spined Abyssal Spawn Gauntlets', 'gloves',
        _sealed_full_gloves(
            gid_g, barn_p, P('mut_drowned_kelp', 0.06, fabric='cloth.seaweed'),
            knuckle_paint=P('mut_barnacle_grey', 0.05, fabric='armor.salvage.ark_barnacle'),
        ),
    ))

    gid_l = f'mut_{sex}_drowned_seaweed_kilt'
    kelp_k_p = P('mut_drowned_kelp', 0.06, [
        B('bottom', 0.0, 0.06, 'rays', 'mut_abyss_lure', 'mut_drowned_kelp', 0.03),
    ], [PN(0.0, 1.0, 'mut_barnacle_encrust', 'mut_barnacle_grey', 'mut_drowned_kelp', 0.20)],
       fabric='cloth.seaweed')
    entries.append(_mut_assemble(
        gid_l, 'Waterlogged Kelp-Frond & Rotted Sailcloth Kilt', 'legs',
        _mut_kilt(gid_l, kelp_k_p, core.KNEE + 0.03, flare=0.080, jagged=0.055),
        legged=False,
    ))

    gid_f = f'mut_{sex}_drowned_reef_sandals'
    entries.append(_mut_assemble(
        gid_f, 'Barnacle-Crusted Lead-Strap Reef Sandals', 'feet',
        _mut_sandal(gid_f, verd_p, P('mut_barnacle_grey', 0.05), laces=2),
    ))

    gid_b = f'mut_{sex}_drowned_ship_timber'
    pad, p_mnt = _dorsal_pad(gid_b, barn_p, host_torso=dr_torso_parts)
    capstan = horn(
        f'{gid_b}_wreck_post',
        [p_mnt - up * 0.13 + BACK_DIR * 0.044, p_mnt + up * 0.17 + BACK_DIR * 0.048],
        0.048, 0.042, barn_p, n=12, rows=7, rigid_joint='Spine2',
    )
    entries.append(_mut_assemble(
        gid_b, 'Encrusted Tethis Wreck-Timber & Coral Spine-Post', 'back',
        _mark_rigid_dorsal([pad, capstan]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 5. call_starlight_zealot — *The Call* (`RC-6`) Starlight-Antenna Zealot
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'mut_{sex}_call_aerial_mask'
    call_p = P('mut_call_indigo', 0.04, [
        B('bottom', 0.0, 0.05, 'solid', 'mut_call_star'),
    ], [PN(0.0, 1.0, 'mut_call_signal', 'mut_call_star', 'mut_call_indigo', 0.20)], fabric='cloth.silk.shot')
    cop_wire = P('copper', 0.03, fabric='metal.bronze')
    cz_head = _cultist_or_mutant_mask(
        gid_h, call_p, P('silver', 0.02, fabric='metal.steel.brushed'), cop_wire,
        P('mut_call_star', 0.02, fabric='glass.moonglass.leaded'), mode='call_aerials',
    )
    entries.append(_mut_assemble(
        gid_h, 'RC-6 Mirror-Dish Visor & Twin Copper Tuning-Fork Aerials', 'head',
        cz_head, covers_hair=True, covers_face=True,
    ))

    gid_t = f'mut_{sex}_call_harmonic_robe'
    cz_robe = torso_tube(
        f'{gid_t}_robe', core.TOP - 0.004, core.KNEE - 0.055, 0.025, call_p,
        n=46, rows=24, hang_from=core.WAIST - 0.02, flare=0.105, group_below=core.CROTCH + 0.02,
    )
    cz_ncol = _stand_collar(gid_t, cop_wire)
    cz_slvs = _mut_sleeves(gid_t, call_p)
    _pre_expand_trunk_for_sleeves(cz_robe, cz_slvs)
    cz_coil = _proud_shawl(f'{gid_t}_copper_coil_yoke', 0.120, cop_wire, [cz_robe, cz_ncol], drop=0.105, scallop=0.04)
    cz_belt = _proud_belt(
        f'{gid_t}_signal_girdle', core.WAIST - 0.022, core.WAIST + 0.022, cop_wire,
        host_parts=[cz_robe], clearance=0.0102,
    )
    p_anc_cz, nrm_cz = _snap_to_part([cz_robe, cz_coil], chest_front(core.CHEST + 0.02, 0.028), push=0.002)
    cz_star = rosette(
        f'{gid_t}_signal_astrolabe', p_anc_cz, nrm_cz, left, 0.032,
        P('mut_call_star', 0.02, [B('top', 0.0, 0.02, 'solid', 'copper')], fabric='armor.biogel.vat'),
        n=14, thick=0.010,
    )
    _conform_front_ornament(cz_star, [cz_robe, cz_coil], clearance=0.0045)
    cz_torso_parts = [cz_robe, cz_ncol] + cz_slvs + [cz_coil, cz_belt, cz_star]
    entries.append(_mut_assemble(
        gid_t, 'Starlight-Harmonic Midnight Robe & Copper Resonance Yoke', 'torso', cz_torso_parts,
    ))

    gid_g = f'mut_{sex}_call_wire_gloves'
    entries.append(_mut_assemble(
        gid_g, 'Copper-Coil Wound RC-6 Receiver Gloves', 'gloves',
        _sealed_full_gloves(gid_g, cop_wire, call_p),
    ))

    gid_l = f'mut_{sex}_call_indigo_trousers'
    entries.append(_mut_assemble(
        gid_l, 'Midnight-Indigo Signal-Cult Trousers', 'legs',
        _mut_trousers(gid_l, call_p), legged=True,
    ))

    gid_f = f'mut_{sex}_call_felt_boots'
    entries.append(_mut_assemble(
        gid_f, 'Muffled Felt Observatory-Zealot Boots', 'feet',
        boots(gid_f, P('soot', 0.07), P('mut_call_indigo', 0.05, fabric='cloth.felt.boiled'),
              top=0.38, ease_top=0.024, cuff_paint=cop_wire),
    ))

    gid_b = f'mut_{sex}_call_parabolic_dish'
    pad, p_mnt = _dorsal_pad(gid_b, call_p, host_torso=cz_torso_parts)
    dish = rosette(
        f'{gid_b}_receiver_dish', p_mnt + up * 0.03 + BACK_DIR * 0.008, BACK_DIR, left, 0.155,
        P('copper', 0.03, [B('top', 0.0, 0.04, 'solid', 'mut_call_star')], fabric='metal.bronze'),
        n=20, thick=0.022, rigid_joint='Spine2',
    )
    entries.append(_mut_assemble(
        gid_b, 'Parabolic Copper-Mesh Starlight Signal Dish', 'back',
        _mark_rigid_dorsal([pad, dish]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 6. stilled_ground_touched — Entropy-Bleached *Stilled-Ground* Calcified Husk
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'mut_{sex}_stilled_calcified_veil'
    stl_p = P('mut_stilled_chalk', 0.04, [
        B('bottom', 0.0, 0.05, 'solid', 'mut_stilled_ash'),
    ], [PN(0.0, 1.0, 'mut_stilled_fracture', 'mut_stilled_ash', 'mut_stilled_chalk', 0.20)],
       fabric='cloth.cotton.muslin')
    ash_bar = P('mut_stilled_ash', 0.04, fabric='glass.moonglass.leaded')
    st_head = _cultist_or_mutant_mask(gid_h, stl_p, stl_p, ash_bar, void_p, mode='slits')
    entries.append(_mut_assemble(
        gid_h, 'Vitrified Chalk-White Stilled-Ground Blind-Mask', 'head',
        st_head, covers_hair=True, covers_face=True,
    ))

    gid_t = f'mut_{sex}_stilled_shroud_tunic'
    st_shroud = torso_tube(
        f'{gid_t}_shroud', core.TOP - 0.004, core.KNEE - 0.055, 0.025, stl_p,
        n=46, rows=24, hang_from=core.WAIST - 0.02, flare=0.105, group_below=core.CROTCH + 0.02,
    )
    st_ncol = _stand_collar(gid_t, ash_bar)
    st_slvs = _mut_sleeves(gid_t, stl_p)
    _pre_expand_trunk_for_sleeves(st_shroud, st_slvs)
    st_col = _proud_shawl(f'{gid_t}_salt_crust_yoke', 0.120, ash_bar, [st_shroud, st_ncol], drop=0.105, scallop=0.05)
    st_belt = _proud_belt(
        f'{gid_t}_calcified_cincture', core.WAIST - 0.022, core.WAIST + 0.022, ash_bar,
        host_parts=[st_shroud], clearance=0.0102,
    )
    st_torso_parts = [st_shroud, st_ncol] + st_slvs + [st_col, st_belt]
    entries.append(_mut_assemble(
        gid_t, 'Entropy-Bleached Monochrome Calcified Shroud-Robe', 'torso', st_torso_parts,
    ))

    gid_g = f'mut_{sex}_stilled_chalk_hands'
    entries.append(_mut_assemble(
        gid_g, 'Petrified Salt-Ash Husk Hand-Sheaths', 'gloves',
        _sealed_full_gloves(gid_g, ash_bar, stl_p),
    ))

    gid_l = f'mut_{sex}_stilled_ash_leggings'
    entries.append(_mut_assemble(
        gid_l, 'Colourless Calcified Stilled-Zone Leggings', 'legs',
        _mut_trousers(gid_l, P('mut_stilled_ash', 0.05, fabric=COTTON)), legged=True,
    ))

    gid_f = f'mut_{sex}_stilled_salt_boots'
    entries.append(_mut_assemble(
        gid_f, 'Vitrified Salt-Crust Husk Boots', 'feet',
        boots(gid_f, P('mut_stilled_ash', 0.06), stl_p, top=0.38, ease_top=0.024),
    ))

    gid_b = f'mut_{sex}_stilled_shard_spire'
    pad, p_mnt = _dorsal_pad(gid_b, stl_p, host_torso=st_torso_parts)
    sh1 = horn(
        f'{gid_b}_salt_spire_C', [p_mnt - up * 0.06 + BACK_DIR * 0.036, p_mnt + up * 0.19 + BACK_DIR * 0.056],
        0.040, 0.008, ash_bar, n=8, rows=6, rigid_joint='Spine2',
    )
    sh2 = horn(
        f'{gid_b}_salt_spire_L',
        [p_mnt + left * 0.048 - up * 0.03 + BACK_DIR * 0.024, p_mnt + left * 0.092 + up * 0.14 + BACK_DIR * 0.046],
        0.028, 0.006, stl_p, n=8, rows=5, rigid_joint='Spine2',
    )
    sh3 = horn(
        f'{gid_b}_salt_spire_R',
        [p_mnt - left * 0.048 - up * 0.03 + BACK_DIR * 0.024, p_mnt - left * 0.092 + up * 0.14 + BACK_DIR * 0.046],
        0.028, 0.006, stl_p, n=8, rows=5, rigid_joint='Spine2',
    )
    entries.append(_mut_assemble(
        gid_b, 'Frozen Monochrome Salt-Glass Dorsal Spires', 'back',
        _mark_rigid_dorsal([pad, sh1, sh2, sh3]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 7. rogue_ai_techcultist — Rogue Lab-AI Cyclopean Wire-Halo Tech-Cultist
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'mut_{sex}_techcult_cyclops_cowl'
    ai_p = P('mut_ai_chassis', 0.04, [
        B('bottom', 0.0, 0.06, 'stripes', 'gold', 'mut_ai_crimson', 0.02),
    ], [PN(0.0, 1.0, 'mut_ai_bus_trace', 'mut_ai_crimson', 'mut_ai_chassis', 0.18)],
       fabric='armor.ancient.hex_weave')
    ai_red = P('mut_ai_crimson', 0.02, fabric='glass.moonglass.leaded')
    ai_gold = P('gold', 0.02, fabric='metal.gold')
    tc_head = _cultist_or_mutant_mask(
        gid_h, ai_p, P('mut_ai_chassis', 0.03, fabric='metal.steel.brushed'), ai_gold, ai_red, mode='cyclops',
    )
    entries.append(_mut_assemble(
        gid_h, 'Server-Crypt Cowl & Cyclopean Crimson AI-Optic Mask', 'head',
        tc_head, covers_hair=True, covers_face=True,
    ))

    gid_t = f'mut_{sex}_techcult_bus_vestment'
    tc_robe = torso_tube(
        f'{gid_t}_vestment', core.TOP - 0.004, core.KNEE - 0.055, 0.025, ai_p,
        n=46, rows=24, hang_from=core.WAIST - 0.02, flare=0.105, group_below=core.CROTCH + 0.02,
    )
    tc_ncol = _stand_collar(gid_t, ai_gold)
    tc_slvs = _mut_sleeves(gid_t, ai_p)
    _pre_expand_trunk_for_sleeves(tc_robe, tc_slvs)
    pcb_plastron_p = P('mut_ai_crimson', 0.03, [
        B('bottom', 0.0, 0.12, 'stripes', 'gold', 'mut_ai_chassis', 0.025),
    ], [PN(0.12, 1.0, 'mut_ai_bus_trace', 'gold', 'mut_ai_crimson', 0.22)], fabric='cloth.silk')
    tc_plastron = _proud_shawl(
        f'{gid_t}_pcb_bus_plastron', 0.122, pcb_plastron_p, [tc_robe, tc_ncol], drop=0.120, scallop=0.02,
    )
    tc_belt = _proud_belt(
        f'{gid_t}_ribbon_bus_girdle', core.WAIST - 0.022, core.WAIST + 0.024, pcb_plastron_p,
        host_parts=[tc_robe, tc_plastron], clearance=0.0104,
    )
    p_anc_tc, nrm_tc = _snap_to_part([tc_robe, tc_plastron], chest_front(core.CHEST + 0.025, 0.028), push=0.002)
    tc_eye = rosette(f'{gid_t}_core_node', p_anc_tc, nrm_tc, left, 0.032, ai_red, n=14, thick=0.010)
    _conform_front_ornament(tc_eye, [tc_robe, tc_plastron], clearance=0.0045)
    tc_torso_parts = [tc_robe, tc_ncol] + tc_slvs + [tc_plastron, tc_belt, tc_eye]
    entries.append(_mut_assemble(
        gid_t, 'Gold-Pin Ribbon-Cable Vestment & Rogue-AI Core Pectoral', 'torso', tc_torso_parts,
    ))

    gid_g = f'mut_{sex}_techcult_datagloves'
    entries.append(_mut_assemble(
        gid_g, 'Gold-Pin Neural-Jack Server Datagloves', 'gloves',
        _sealed_full_gloves(gid_g, ai_gold, ai_p, knuckle_paint=ai_red),
    ))

    gid_l = f'mut_{sex}_techcult_conduit_pants'
    entries.append(_mut_assemble(
        gid_l, 'Braided-Conduit Synth-Weave Crypt Trousers', 'legs',
        _mut_trousers(gid_l, ai_p), legged=True,
    ))

    gid_f = f'mut_{sex}_techcult_crypt_boots'
    entries.append(_mut_assemble(
        gid_f, 'Dielectric Rubber Server-Crypt Boots', 'feet',
        boots(gid_f, P('soot', 0.06, fabric='rubber.tyre'), ai_p, top=0.38, ease_top=0.024, cuff_paint=ai_gold),
    ))

    gid_b = f'mut_{sex}_techcult_wire_halo_pack'
    pad, p_mnt = _dorsal_pad(gid_b, ai_p, host_torso=tc_torso_parts)
    hsink = rosette(
        f'{gid_b}_server_fan_ring', p_mnt + up * 0.03 + BACK_DIR * 0.008, BACK_DIR, left, 0.150,
        P('mut_ai_chassis', 0.03, [B('top', 0.0, 0.04, 'dentils', 'gold', 'mut_ai_crimson', 0.025)],
          fabric='metal.steel.brushed'),
        n=18, thick=0.022, rigid_joint='Spine2',
    )
    entries.append(_mut_assemble(
        gid_b, 'Salvaged Server Heatsink & Fiber-Optic Ring-Rig', 'back',
        _mark_rigid_dorsal([pad, hsink]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 8. ordinator_sun_heretic — Defaced Inverted-Plate Eclipse Sun-Heretic
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'mut_{sex}_heretic_defaced_helm'
    her_p = P('mut_heretic_ash', 0.05, [
        B('bottom', 0.0, 0.05, 'solid', 'crimson'),
    ], [PN(0.0, 1.0, 'mut_eclipse_defaced', 'crimson', 'mut_heretic_ash', 0.22)],
       fabric='armor.lamellar.chitin')
    tarn_brz = P('mut_heretic_emerald', 0.04, [B('top', 0.0, 0.03, 'solid', 'bronze')], fabric='metal.bronze.verdigris')
    brz_p = P('bronze', 0.03, fabric='metal.bronze')
    crim_p = P('crimson', 0.03, fabric='metal.iron')
    hr_head = _cultist_or_mutant_mask(gid_h, her_p, tarn_brz, brz_p, crim_p, mode='broken_horns')
    entries.append(_mut_assemble(
        gid_h, 'Shattered-Horn Defaced Chitin Eclipse-Heretic Mask', 'head',
        hr_head, covers_hair=True, covers_face=True,
    ))

    gid_t = f'mut_{sex}_heretic_inverted_cuirass'
    hr_single_p = P('mut_heretic_ash', 0.05, [
        B('bottom', 0.0, 0.06, 'solid', 'crimson'),
        B('top', 0.0, 0.44, 'solid', 'mut_heretic_emerald'),
    ], [
        PN(0.06, 0.56, 'mut_eclipse_defaced', 'crimson', 'mut_heretic_ash', 0.22),
        PN(0.56, 1.00, 'mut_eclipse_defaced', 'bronze', 'mut_heretic_emerald', 0.24),
    ], fabric='armor.lamellar.chitin')
    hr_robe = torso_tube(
        f'{gid_t}_apostate_vestment', core.TOP - 0.004, core.KNEE - 0.055, 0.025, hr_single_p,
        n=46, rows=24, hang_from=core.WAIST - 0.02, flare=0.105, group_below=core.CROTCH + 0.02,
    )
    hr_ncol = _stand_collar(gid_t, tarn_brz)
    hr_slvs = _mut_sleeves(gid_t, her_p)
    _pre_expand_trunk_for_sleeves(hr_robe, hr_slvs)
    hr_gorget = _proud_shawl(
        f'{gid_t}_defaced_gorget', 0.120, tarn_brz, [hr_robe, hr_ncol], drop=0.105, scallop=0.03,
    )
    hr_belt = _proud_belt(
        f'{gid_t}_apostate_girdle', core.WAIST - 0.022, core.WAIST + 0.024, tarn_brz,
        host_parts=[hr_robe, hr_gorget], clearance=0.0104,
    )
    hr_pL = _push_arm_out(pauldron(f'{gid_t}_pL', L, tarn_brz, ease=0.012), L, dr=0.010)
    hr_pR = _push_arm_out(pauldron(f'{gid_t}_pR', R, tarn_brz, ease=0.012), R, dr=0.010)
    p_anc_hr, nrm_hr = _snap_to_part([hr_robe, hr_gorget], chest_front(core.CHEST + 0.02, 0.028), push=0.002)
    hr_ecl = rosette(
        f'{gid_t}_black_eclipse', p_anc_hr, nrm_hr, left, 0.036,
        P('mut_void_slit', 0.02, [B('top', 0.0, 0.02, 'solid', 'crimson')], fabric='metal.iron'),
        n=14, thick=0.010,
    )
    _conform_front_ornament(hr_ecl, [hr_robe, hr_gorget], clearance=0.0045)
    hr_torso_parts = [hr_robe, hr_ncol] + hr_slvs + [hr_gorget, hr_belt, hr_pL, hr_pR, hr_ecl]
    entries.append(_mut_assemble(
        gid_t, 'Inverted Tarnished Temple Plate & Bleeding-Eclipse Apostate Robe', 'torso', hr_torso_parts,
    ))

    gid_g = f'mut_{sex}_heretic_scorched_vambraces'
    entries.append(_mut_assemble(
        gid_g, 'Ash-Blackened Temple Vambrace Gauntlets', 'gloves',
        _sealed_full_gloves(
            gid_g, tarn_brz, P('soot', 0.05, fabric='leather.cuir_bouilli'),
            knuckle_paint=P('crimson', 0.03, fabric='metal.bronze'),
        ),
    ))

    gid_l = f'mut_{sex}_heretic_ash_trousers'
    entries.append(_mut_assemble(
        gid_l, 'Caldera-Soot Apostate Breeches', 'legs',
        _mut_trousers(gid_l, P('soot', 0.05, fabric='cloth.wool.fulled')), legged=True,
    ))

    gid_f = f'mut_{sex}_heretic_greave_boots'
    entries.append(_mut_assemble(
        gid_f, 'Defaced Bronze-Greave Apostate Boots', 'feet',
        boots(gid_f, P('soot', 0.08), tarn_brz, top=0.40, ease_top=0.024, cuff_paint=P('crimson', 0.04)),
    ))

    gid_b = f'mut_{sex}_heretic_eclipse_icon'
    pad, p_mnt = _dorsal_pad(gid_b, tarn_brz, host_torso=hr_torso_parts)
    icon_board = blob(
        f'{gid_b}_shrine_slab', p_mnt + up * 0.02 + BACK_DIR * 0.003, (0.19, 0.046, 0.25),
        her_p, n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2',
    )
    entries.append(_mut_assemble(
        gid_b, 'Slash-Defaced Inverted Sun-Shrine Dorsal Icon', 'back',
        _mark_rigid_dorsal([pad, icon_board]),
    ))

    return entries


def _outfits_for_sex(sex):
    return {
        'biogel_vat_brute': {
            'head': f'mut_{sex}_vat_intubation_helm',
            'torso': f'mut_{sex}_vat_graft_carapace',
            'gloves': f'mut_{sex}_vat_bone_clamps',
            'legs': f'mut_{sex}_vat_shredded_kilt',
            'feet': f'mut_{sex}_vat_ankle_irons',
            'back': f'mut_{sex}_vat_spine_tank',
        },
        'spore_husk_shambler': {
            'head': f'mut_{sex}_spore_polypore_crown',
            'torso': f'mut_{sex}_spore_mycelium_tunic',
            'gloves': f'mut_{sex}_spore_hyphae_claws',
            'legs': f'mut_{sex}_spore_rotted_trousers',
            'feet': f'mut_{sex}_spore_root_boots',
            'back': f'mut_{sex}_spore_pustule_cluster',
        },
        'valley_feral_ghoul': {
            'head': f'mut_{sex}_ghoul_bandage_goggles',
            'torso': f'mut_{sex}_ghoul_rebar_harness',
            'gloves': f'mut_{sex}_ghoul_rag_talons',
            'legs': f'mut_{sex}_ghoul_vault_tatters',
            'feet': f'mut_{sex}_ghoul_foot_rags',
            'back': f'mut_{sex}_ghoul_vent_brace',
        },
        'tethis_drowned_spawn': {
            'head': f'mut_{sex}_drowned_barnacle_helm',
            'torso': f'mut_{sex}_drowned_kelp_carapace',
            'gloves': f'mut_{sex}_drowned_coral_claws',
            'legs': f'mut_{sex}_drowned_seaweed_kilt',
            'feet': f'mut_{sex}_drowned_reef_sandals',
            'back': f'mut_{sex}_drowned_ship_timber',
        },
        'call_starlight_zealot': {
            'head': f'mut_{sex}_call_aerial_mask',
            'torso': f'mut_{sex}_call_harmonic_robe',
            'gloves': f'mut_{sex}_call_wire_gloves',
            'legs': f'mut_{sex}_call_indigo_trousers',
            'feet': f'mut_{sex}_call_felt_boots',
            'back': f'mut_{sex}_call_parabolic_dish',
        },
        'stilled_ground_touched': {
            'head': f'mut_{sex}_stilled_calcified_veil',
            'torso': f'mut_{sex}_stilled_shroud_tunic',
            'gloves': f'mut_{sex}_stilled_chalk_hands',
            'legs': f'mut_{sex}_stilled_ash_leggings',
            'feet': f'mut_{sex}_stilled_salt_boots',
            'back': f'mut_{sex}_stilled_shard_spire',
        },
        'rogue_ai_techcultist': {
            'head': f'mut_{sex}_techcult_cyclops_cowl',
            'torso': f'mut_{sex}_techcult_bus_vestment',
            'gloves': f'mut_{sex}_techcult_datagloves',
            'legs': f'mut_{sex}_techcult_conduit_pants',
            'feet': f'mut_{sex}_techcult_crypt_boots',
            'back': f'mut_{sex}_techcult_wire_halo_pack',
        },
        'ordinator_sun_heretic': {
            'head': f'mut_{sex}_heretic_defaced_helm',
            'torso': f'mut_{sex}_heretic_inverted_cuirass',
            'gloves': f'mut_{sex}_heretic_scorched_vambraces',
            'legs': f'mut_{sex}_heretic_ash_trousers',
            'feet': f'mut_{sex}_heretic_greave_boots',
            'back': f'mut_{sex}_heretic_eclipse_icon',
        },
    }


def build_valley_mutants_peoples_entry():
    return {
        'id': 'valley_mutants',
        'name': 'Ruin Mutants, Ghouls & Anomaly Cultists',
        'note': (
            "Dungeon aberrations, bio-vat escapees, and forbidden-signal cultists haunting Ancient ruins, "
            "karst caves, and dead-zones: ruptured biogel vat-brutes, polypore spore-husk shamblers, "
            "Ancient's Valley radiation ghouls, Tethis barnacle-drowned spawn, RC-6 Starlight-Call zealots, "
            "entropy-calcified Stilled-Ground husks, rogue Lab-AI wire-cultists, and defaced eclipse sun-heretics."
        ),
        'ancestry': {'african': [0.15, 0.40], 'asian': [0.25, 0.55], 'caucasian': [0.15, 0.45]},
        'skin': ['#9da39a', '#86827a', '#6e6a63', '#57534e'],
        'hair': ['#181615', '#2e2b28', '#524e4a', '#8c8a86'],
        'eyes': ['#8c2a1c', '#2a7a6e', '#7a8a94', '#3b2818'],
        'grey': 0.35,
        'beard': 0.25,
        'styles': {
            'male': ['cortu_short_messy_hair', 'long01', 'punkduck_alpha7_long', 'short02', 'spiky'],
            'female': ['long01', 'o4saken_long01', 'punkduck_alpha7_curly', 'short03', 'bob02'],
        },
        'tiers': VALLEY_MUTANTS_TIER_SHARES,
        'tier_labels': VALLEY_MUTANTS_TIER_LABELS,
        'outfits': {
            'male': _outfits_for_sex('m'),
            'female': _outfits_for_sex('f'),
        },
    }


def build_valley_mutants_kit():
    entries = []
    with _mut_motif_ctx():
        for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
            set_body(body_id)
            entries.extend(_build_valley_mutants_tiers(sex))
    return entries


def main():
    t0 = time.perf_counter()
    kit_entries = build_valley_mutants_kit()
    peoples_entry = build_valley_mutants_peoples_entry()
    manifest_path = CULTURES_DIR / 'valley_mutants_manifest.json'
    manifest_path.write_text(json.dumps({
        'culture': 'valley_mutants',
        'kit_entries': kit_entries,
        'peoples_entry': peoples_entry,
    }, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = sum(1 for e in kit_entries if e['_body'] == 'mpfb_male')
    n_f = sum(1 for e in kit_entries if e['_body'] == 'mpfb_female')
    print(
        f'Successfully built {len(kit_entries)} Valley Mutants & Cultists pieces '
        f'({n_m} male, {n_f} female) across 8 tiers in {dt:.2f}s.'
    )


if __name__ == '__main__':
    main()
