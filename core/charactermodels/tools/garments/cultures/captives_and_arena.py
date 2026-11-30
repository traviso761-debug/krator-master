"""Cross-Cutting Captives, Slaves, Arena Gladiators & Manhunters Wardrobe Kit (`captives_and_arena`).

Builds all 10 M+F paired Captive, Thrall, Gladiator & Manhunter tiers (`60` `mpfb_male` `cap_m_*` &
`60` `mpfb_female` `cap_f_*` = `120` pieces) across Voth's `74,000` enslaved castes (`Blïtrit` blood-reed
cutters, `Nazar` quarry chain-gangs, Solstice sun-altar captives), maritime galley oar-thralls, `Span` &
`Drum` (*Cauldron*) & `Iziz` (*Arena Hill*) gladiators, coffle slave-catchers, and chartered warrant
bounty-hunters:

  1. `blitrit_plantation_thrall` (`0.18`) — Shim *Blïtrit* Blood-Reed Plantation Thrall
  2. `nazar_salvage_chaingang`   (`0.16`) — Nazar Ruin-Quarry Salvage Chain-Gang Convict
  3. `solstice_altar_captive`    (`0.08`) — Painted & Garlanded Solstice Sun-Altar Captive
  4. `galley_oar_thrall`         (`0.12`) — Ring Sea & Almua Chitin-Bireme Galley Oar-Thrall
  5. `span_bone_myrmillo`        (`0.09`) — Span Mound-Arena Megafauna-Bone & Copper Myrmillo
  6. `drum_cauldron_pitfighter`  (`0.09`) — Drum *Cauldron* Arcology Scrap-Iron Pitfighter
  7. `arena_retiarius_netter`    (`0.08`) — Arena Hill *Galerus* & Weighted-Net Retiarius
  8. `arena_champion`            (`0.05`) — Undefeated Gilded-Cassid & Laurel Arena Champion
  9. `slave_catcher`             (`0.08`) — Borderlands Coffle-Whip & Man-Catcher Tracker
 10. `licensed_bounty_hunter`    (`0.07`) — Chartered Seal-Warrant Bounty Hunter & Bailiff

Run standalone in manifest-only mode (does NOT touch shared data/*/kit.json or data/peoples.json):
    python -u tools/garments/cultures/captives_and_arena.py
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
    surface_out, chest_front, assemble_garment, frame,
)
from garments.paint import P, B, PN, C, COTTON
from garments.types.torso import (
    torso_tube, stand_collar, collar_disc, cape, band,
)
from garments.types.armor import (
    cuirass_plate, articulated_pauldron, sculpted_vambraces, sculpted_greaves,
)
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots, sandal
from garments.types.headgear import (
    head_landmarks_exact, head_rings, sculpted_faceplate, conical_hat, brim, crown_band, horn,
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

# Scoped Linear RGB Palette (`cap_*`)
CAP_COLORS = {
    'cap_blitrit':      (0.165, 0.018, 0.085),  # Shim purple-crimson blood-reed sap stain
    'cap_blitrit_hi':   (0.340, 0.042, 0.145),  # Fresh crushed Blïtrit sap
    'cap_hemp':         (0.560, 0.505, 0.395),  # Unbleached coarse slave sackcloth hemp
    'cap_slag_ash':     (0.335, 0.325, 0.310),  # Nazar quarry concrete-slag dust
    'cap_fetter_iron':  (0.105, 0.108, 0.116),  # Hammered black-iron shackle metal
    'cap_rust_chain':   (0.320, 0.125, 0.055),  # Salt-and-sweat corroded chain rust
    'cap_altar_chalk':  (0.885, 0.865, 0.815),  # Solstice sacrificial chalk-linen
    'cap_marigold':     (0.860, 0.420, 0.028),  # Sacrificial cempasúchil / marigold garland gold-orange
    'cap_sacred_red':   (0.580, 0.035, 0.035),  # Sacrificial heart-ochre crimson
    'cap_tar_canvas':   (0.155, 0.140, 0.120),  # Bilge-and-pitch stained galley canvas
    'cap_span_bone':    (0.815, 0.765, 0.635),  # Polished Span megafauna femur-plate
    'cap_span_copper':  (0.595, 0.275, 0.115),  # Repoussé Mound-Arena copper
    'cap_cauldron_pit': (0.185, 0.165, 0.150),  # Drum Cauldron oil-scorched scrap steel
    'cap_blood_leather':(0.245, 0.055, 0.045),  # Arena-cured oxblood leather
    'cap_champion_gold':(0.855, 0.635, 0.165),  # Gilded rudis-victor bronze-gold
    'cap_warrant_wax':  (0.540, 0.045, 0.055),  # Chartered bounty-warrant sealing wax
    'cap_duster_hide':  (0.215, 0.145, 0.095),  # Oiled road-warden duster leather
    'cap_visor_void':   (0.018, 0.018, 0.022),  # Deep dark eye-slit / grille shadow
}

CAPTIVES_TIER_SHARES = [
    ['blitrit_plantation_thrall', 0.18],
    ['nazar_salvage_chaingang', 0.16],
    ['solstice_altar_captive', 0.08],
    ['galley_oar_thrall', 0.12],
    ['span_bone_myrmillo', 0.09],
    ['drum_cauldron_pitfighter', 0.09],
    ['arena_retiarius_netter', 0.08],
    ['arena_champion', 0.05],
    ['slave_catcher', 0.08],
    ['licensed_bounty_hunter', 0.07],
]

CAPTIVES_TIER_LABELS = {
    'blitrit_plantation_thrall': 'Shim Blïtrit Blood-Reed Plantation Thrall',
    'nazar_salvage_chaingang': 'Nazar Ruin-Quarry Salvage Chain-Gang',
    'solstice_altar_captive': 'Solstice Sun-Altar Painted Captive',
    'galley_oar_thrall': 'Ring Sea Bireme Galley Oar-Thrall',
    'span_bone_myrmillo': 'Span Mound-Arena Bone & Copper Myrmillo',
    'drum_cauldron_pitfighter': 'Drum Cauldron Arcology Scrap-Pitfighter',
    'arena_retiarius_netter': 'Arena Hill Galerus & Net Retiarius',
    'arena_champion': 'Undefeated Laurel-Crowned Arena Champion',
    'slave_catcher': 'Frontier Coffle-Whip Slave-Catcher',
    'licensed_bounty_hunter': 'Chartered Seal-Warrant Bounty Hunter',
}

CAP_CUSTOM_MOTIFS = {
    'cap_blitrit_stain',
    'cap_chain_convict',
    'cap_sacred_hand',
    'cap_gladiator_grille',
    'cap_net_mesh',
    'cap_warrant_splint',
    'cap_duster_cuirass',
}


def _cap_motif(style, w, h, fg, bg, aspect=1.0):
    base = style.split(':')[0]
    H, W = max(int(h), 1), max(int(w), 1)
    img = np.empty((H, W, 3), dtype=np.float64)
    img[:] = bg
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / W
    v = (yy + 0.5) / H

    if base == 'cap_blitrit_stain':
        wick = np.clip((v - 0.32 + 0.10 * np.sin(u * 2.0 * math.pi * 7.0)) / 0.55, 0.0, 1.0)
        wick = wick * wick * (3.0 - 2.0 * wick)
        weave = 0.88 + 0.12 * np.sin(u * 2.0 * math.pi * 24.0) * np.cos(v * 2.0 * math.pi * 24.0)
        c_bg = np.asarray(bg)[None, None, :] * weave[:, :, None]
        c_fg = np.asarray(fg)[None, None, :]
        img[:] = c_bg * (1.0 - 0.86 * wick[:, :, None]) + c_fg * (0.86 * wick[:, :, None])
        crust = v > 0.88
        img[crust] = C['cap_blitrit']
        return np.clip(img, 0.0, 1.0)

    if base == 'cap_chain_convict':
        bar = ((u * 8.0) % 1.0 < 0.22) & (v > 0.15) & (v < 0.85)
        strike = (np.abs(v - 0.50) < 0.06) & (((u * 4.0) % 1.0) < 0.72)
        grime = 0.82 + 0.18 * np.sin(u * 19.0 + v * 13.0)
        img[:] = np.asarray(bg)[None, None, :] * grime[:, :, None]
        img[bar | strike] = fg
        return np.clip(img, 0.0, 1.0)

    if base == 'cap_sacred_hand':
        su = (u * 5.0) % 1.0 - 0.5
        sv = v - 0.52
        disc = np.hypot(su * 1.15, sv * 1.45) < 0.24
        rays = (np.hypot(su * 1.15, sv * 1.45) < 0.38) & (np.abs(np.sin(np.arctan2(sv, su) * 6.0)) > 0.65)
        hem = v > 0.84
        img[rays] = C['cap_marigold']
        img[disc | hem] = fg
        return np.clip(img, 0.0, 1.0)

    if base == 'cap_gladiator_grille':
        gu = (u * 12.0) % 1.0 - 0.5
        gv = (v * 8.0) % 1.0 - 0.5
        hole = np.hypot(gu, gv) < 0.28
        lame = ((v * 4.0) % 1.0) < 0.10
        img[lame] = fg
        img[hole] = C['cap_visor_void']
        return np.clip(img, 0.0, 1.0)

    if base == 'cap_net_mesh':
        d1 = np.abs(((u * 10.0 + v * 10.0) % 1.0) - 0.5) < 0.09
        d2 = np.abs(((u * 10.0 - v * 10.0) % 1.0) - 0.5) < 0.09
        knot = d1 & d2
        img[d1 | d2] = fg
        img[knot] = C['lead'] if 'lead' in C else C['iron']
        return np.clip(img, 0.0, 1.0)

    if base == 'cap_warrant_splint':
        su = (u * 10.0) % 1.0
        splint = (su > 0.18) & (su < 0.42) & (v > 0.08) & (v < 0.90)
        riv = (np.abs(su - 0.30) < 0.06) & (np.abs(((v * 9.0) % 1.0) - 0.5) < 0.14)
        img[splint] = C['iron']
        img[riv] = fg
        return np.clip(img, 0.0, 1.0)

    if base == 'cap_duster_cuirass':
        # Single-wall multi-panel armored bailiff duster: upper steel splint brigandine (`v < 0.42`)
        # transitioning seamlessly at waist into oiled leather splint-skirt (`v >= 0.42`).
        upper = v < 0.42
        steel_col = np.asarray(C['gunmetal'] if 'gunmetal' in C else C['iron'], dtype=np.float64)
        hide_col = np.asarray(bg, dtype=np.float64)
        brass_col = np.asarray(fg, dtype=np.float64)
        lame_sh = 0.86 + 0.14 * np.cos(v * 2.0 * math.pi * 11.0)
        img[:] = np.where(upper[..., None], steel_col[None, None, :] * lame_sh[:, :, None], hide_col[None, None, :])
        su = (u * 12.0) % 1.0
        splint = (~upper) & (su > 0.22) & (su < 0.44) & (v < 0.92)
        riv = (np.abs(su - 0.33) < 0.06) & (np.abs(((v * 14.0) % 1.0) - 0.5) < 0.13)
        waist_seam = np.abs(v - 0.42) < 0.018
        placket = (np.abs(u - 0.50) < 0.035) | (np.abs(u - 0.0) < 0.025) | (np.abs(u - 1.0) < 0.025)
        img[splint] = steel_col * 0.88
        img[waist_seam | (placket & (~upper))] = brass_col * 0.72
        img[riv] = brass_col
        return np.clip(img, 0.0, 1.0)

    return np.clip(img, 0.0, 1.0)


@contextmanager
def _cap_motif_ctx():
    orig = paint_mod.motif
    added = []
    for k, val in CAP_COLORS.items():
        if k not in C:
            C[k] = val
            added.append(k)

    def _patched(style, w, h, fg, bg, aspect=1.0):
        base = style.split(':')[0] if isinstance(style, str) else ''
        if base in CAP_CUSTOM_MOTIFS:
            return _cap_motif(style, w, h, fg, bg, aspect=aspect)
        return orig(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _patched
    try:
        yield
    finally:
        paint_mod.motif = orig
        for k in added:
            C.pop(k, None)


def _cap_assemble(gid, label, slot, parts, covers_hair=False, covers_face=False, open_torso=False, legged=False):
    """Compile a `captives_and_arena` garment with complete manifest metadata & nipple/face safety."""
    ent = assemble_garment(
        gid, label, slot, 'captives_and_arena', parts,
        covers_hair=covers_hair, covers_face=covers_face,
        open_torso=open_torso, legged=legged,
    )
    ent['made_by'] = 'garments'
    if slot == 'torso' and open_torso:
        ent['open_torso'] = True
        if 'hide_parts' in ent:
            hp = [x for x in ent['hide_parts'] if x != 'Human.nipple']
            if hp:
                ent['hide_parts'] = hp
            else:
                ent.pop('hide_parts', None)
    if slot == 'head' and covers_face:
        ent['covers_face'] = True
        ent['hide_parts'] = list(FULL_HEAD_HIDE_PARTS)
    return ent


# ===========================================================================================================
# SHARED LAYER-SAFE GEOMETRY HELPERS (ZERO HULA-HOOPS, ZERO SASH/VEST BLEED, ZERO SUNKEN DORSAL PACKS)
# ===========================================================================================================
def _nearest_pt(pts_flat, target):
    t = np.asarray(target, dtype=np.float64)
    idx = int(np.argmin(np.linalg.norm(pts_flat - t, axis=1)))
    return pts_flat[idx].copy()


def _snap_to_part(host_part, target_pt, push=0.0):
    """Snap to nearest vertex on `host_part` and shift `push` metres along outward radial normal."""
    if isinstance(host_part, (list, tuple)):
        P_flat = np.vstack([hp.P.reshape(-1, 3) for hp in host_part if hp is not None and getattr(hp, 'P', None) is not None])
    else:
        P_flat = host_part.P.reshape(-1, 3)
    p = _nearest_pt(P_flat, target_pt)
    c_ref = spine_at(min(max(float(p[2]), core.CROTCH), core.TOP)) if p[2] < core.NECK[2] + 0.02 else core.HEAD
    nrm = np.array([p[0] - c_ref[0], p[1] - c_ref[1], 0.0], dtype=np.float64)
    L_n = float(np.linalg.norm(nrm))
    nrm = (nrm / L_n) if L_n > 1e-5 else FRONT.copy()
    return p + nrm * float(push), nrm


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
    """Dense subdivided bare-body trunk & clavicle surface points (excluding arms) for `open_torso=True`."""
    CO = core.CO
    TRIS = core.BT
    v_mask = (~core.ARM) & (CO[:, 2] >= core.WAIST - 0.12) & (CO[:, 2] <= core.TOP + 0.06) & (np.abs(CO[:, 0]) <= 0.24)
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


def _snug_neck_shackle(name, paint):
    """Anatomically seated iron/bronze/marigold thrall neck-shackle (`9.5–12.0 mm` off actual neck/clavicle skin,
    `role='band'` for 1:1 clavicle/neck posture skinning, `.no_conform=True` — replaces giant floating hula-hoops)."""
    CO = core.CO
    TRIS = core.BT
    vm = (~core.ARM) & (CO[:, 2] >= core.SHOULDER - 0.045) & (CO[:, 2] <= core.HEAD[2] + 0.01) & (np.abs(CO[:, 0]) <= 0.14)
    tm = vm[TRIS].all(axis=1)
    sub_t = TRIS[tm]
    va, vb, vc = CO[sub_t[:, 0]], CO[sub_t[:, 1]], CO[sub_t[:, 2]]
    surf_n = np.vstack([CO[vm], (va + vb + vc) / 3.0, 0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va)])
    tree = cKDTree(surf_n)

    col = collar_disc(name, 0.024, paint, drop=0.014, rows=5, n=44, scallop=0.0, ease=0.010)
    R_c, C_c = col.P.shape[:2]
    for r_i in range(R_c):
        bolster = 0.0024 * math.sin(math.pi * r_i / max(R_c - 1, 1))
        clr = 0.0092 + bolster  # 9.2..11.6 mm snug off actual neck/clavicle skin
        for c_i in range(C_c):
            px, py, pz = float(col.P[r_i, c_i, 0]), float(col.P[r_i, c_i, 1]), float(col.P[r_i, c_i, 2])
            if abs(px) > 0.088:
                px = math.copysign(0.088, px)
            pz = min(pz, core.TOP + 0.018)
            q_pt = np.array([px, py, pz], dtype=np.float64)
            _, idx_n = tree.query(q_pt)
            p_sk = surf_n[int(idx_n)]
            c2 = spine_at(min(float(p_sk[2]), core.TOP))[:2]
            c_ref = np.array([c2[0], c2[1], min(float(p_sk[2]), core.TOP - 0.010)], dtype=np.float64)
            v_out = p_sk - c_ref
            L_out = float(np.linalg.norm(v_out))
            u_out = (v_out / L_out) if L_out > 1e-6 else np.array([0.0, -1.0, 0.0], dtype=np.float64)
            col.P[r_i, c_i] = p_sk + u_out * clr
    col.role = 'band'
    col.no_conform = True
    return col


def _female_strophium(gid_t, paint):
    """Clean `48`-col fitted linen/leather chest-bandeau/strophium covering the female bust from underbust
    to upper chest cleanly below the armpits (`ease=0.0155`, `432 < 510` verts)."""
    z_top = core.SHOULDER - 0.048
    z_bot = core.CHEST - 0.105
    st = torso_tube(f'{gid_t}_bandeau', z_top, z_bot, 0.0155, paint, n=48, rows=9)
    return st


def _proud_shawl(name, width, paint, host_parts, drop=0.088, clearance=0.0102, bare_trunk=False):
    """52-col proud shoulder gorget / bailiff capelet (`role='band'`, clamped medial to acromion, `.no_conform=True`)."""
    sh = collar_disc(name, min(float(width), 0.125), paint, drop=min(float(drop), 0.102),
                     rows=9, n=52, scallop=0.0, ease=0.022)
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

    chunks = []
    if host_parts:
        hp_pts = _dense_surface_pts(host_parts)
        if hp_pts is not None:
            chunks.append(hp_pts)
    if bare_trunk:
        chunks.append(_bare_trunk_surface_pts())
    surf = np.vstack(chunks) if chunks else None
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.042]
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


def _proud_crossed_sash(name, paint, host_parts, width=0.060, clearance=0.0108, bare_trunk=False):
    """64-col proud diagonal thrall chain / marigold garland / baldric / bandolier (`role='band'`,
    clamped medial to acromion, `+10.8 mm` proud over host trunk/bandeau/collar, `.no_conform=True`)."""
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.012, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    chunks = []
    if host_parts:
        hp_pts = _dense_surface_pts(host_parts)
        if hp_pts is not None:
            chunks.append(hp_pts)
    if bare_trunk:
        chunks.append(_bare_trunk_surface_pts())
    surf = np.vstack(chunks) if chunks else None
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.042]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        x_sh_lim = min(0.118, abs(float(J('LeftArm')[0])) - 0.026)
        for r_i in range(R_s):
            bolster = 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            clr = clearance + bolster
            for c_i in range(C_s):
                px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
                x_lim = (1.0 - u_sh) * 0.142 + u_sh * x_sh_lim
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
                if pz2 < core.SHOULDER - 0.012:
                    dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_xy = np.array([dx / rc, dy / rc])
                        z_m = np.abs(surf[:, 2] - pz2) <= 0.020
                        if z_m.any():
                            tv = surf[z_m]
                            tv_d = tv[:, :2] - c2[None, :]
                            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.28)
                            if sec.any():
                                r_req = float(tv_r[sec].max()) + clr
                                if rc < r_req:
                                    s.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                    s.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
        s.no_conform = True
    s.role = 'band'
    return s


def _proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0096, bare_trunk=False, extra_kilt_ease=0.0):
    """52-col proud waist belt / balteus / girdle (`role='band'`, `+9.6 mm` proud, `.no_conform=True`)."""
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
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


def _chest_medallion(name, host_parts, target_pt, radius, paint, thick=0.016, n=14):
    """Seat a chest tally/mirror/phalera/star directly onto `host_parts` front vertices (`<=3.5mm` vertex contact,
    passing both `core.py` `<=18mm` and `Gate 2` `is_chest_btn` `<=10.5mm`) while `thick=16mm` keeps the front face proud."""
    hps = list(host_parts) if isinstance(host_parts, (list, tuple)) else [host_parts]
    all_v = np.vstack([hp.P.reshape(-1, 3) for hp in hps if hp is not None])
    front_v = all_v[all_v[:, 1] < -0.02]
    use_v = front_v if len(front_v) else all_v
    p_anc = _nearest_pt(use_v, target_pt)
    c_ref = spine_at(min(max(float(p_anc[2]), core.CROTCH), core.TOP))
    nrm = np.array([float(p_anc[0] - c_ref[0]), float(p_anc[1] - c_ref[1]), 0.0], dtype=np.float64)
    nrm /= max(float(np.linalg.norm(nrm)), 1e-6)
    side = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    eff_th = max(float(thick), 0.016)
    # `rosette` spans `[-0.5*thick, +0.5*thick]` along `nrm` around `center`; place back face at `p_anc + 1.5mm`
    med = rosette(name, p_anc + nrm * (0.5 * eff_th + 0.0015), nrm, side, radius, paint,
                  n=n, thick=eff_th, rigid_joint='Spine2')
    v_tree = cKDTree(all_v)
    d_min = float(v_tree.query(med.P.reshape(-1, 3))[0].min())
    if d_min > 0.0040:
        med.P = med.P - nrm[None, None, :] * (d_min - 0.0020)
    med.no_conform = True
    return med


def _cap_sleeves(gid, paint, end='wrist', ease=0.016, ease_end=0.0075, rows=14, n=28, rmax=0.135):
    """28-col tapered sleeves (`ease=0.016 -> ease_end=0.0075`) terminating cleanly inside cuffs/vambraces."""
    out = []
    for s in (L, R):
        a_j, e_j, h_j = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
        if end == 'elbow':
            path = [a_j, a_j + (e_j - a_j) * 0.88]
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


def _push_arm_out(part, side, dr=0.009):
    """Push upper-arm pauldron Part radially outward from `Arm -> ForeArm` axis (`<17mm` off skin)."""
    a_j, e_j = J(side + 'Arm'), J(side + 'ForeArm')
    ax = e_j - a_j
    ax_u = ax / max(float(np.linalg.norm(ax)), 1e-6)
    x_lim = abs(float(a_j[0])) - 0.012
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


def _cap_pauldron_single(gid, side, plate_paint, trim_paint=None, lames=3, ease=0.012, dr=0.003):
    """Single-shoulder articulated gladiator/tracker pauldron (`haute_piece=False`, `<17mm` bare-arm safe)."""
    pts = articulated_pauldron(gid, side, plate_paint, trim_paint=trim_paint, lames=lames, haute_piece=False, ease=ease)
    return [_push_arm_out(pt, side, dr=dr) for pt in pts]


def _retiarius_galerus_parts(gid, gal_paint, host_parts):
    """Asymmetric left-shoulder bronze *galerus* guard:
    1. Medial clavicle/shoulder saddle-guard (`role='band'`, clamped medial to acromion, `.no_conform=True`).
    2. Lateral arm-weighted bronze lames (`articulated_pauldron` on `L`, `<17mm` bare-body float safe)."""
    sh = collar_disc(f'{gid}_galerus_yoke', 0.098, gal_paint, drop=0.068, rows=7, n=48, scallop=0.0, ease=0.018)
    # Sculpt asymmetric high left-shoulder guard (keep full ring thin collar on right, raised guard on left `x > 0`)
    x_acromion = abs(float(J('LeftArm')[0])) - 0.006
    R_s, C_s = sh.P.shape[:2]
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            if px < -0.015:
                # Taper right side close to base of neck as a narrow bronze retaining strap
                x_cap_r = 0.072 + 0.018 * u_r
                if abs(px) > x_cap_r:
                    sh.P[r_i, c_i, 0] = -x_cap_r
                sh.P[r_i, c_i, 2] = max(pz, core.SHOULDER - 0.018 - 0.018 * u_r)
            else:
                x_cap_l = 0.088 + (x_acromion - 0.088) * (u_r ** 0.72)
                if px > x_cap_l:
                    sh.P[r_i, c_i, 0] = x_cap_l
                # Slight upward flare on outer left galerus rim (within <=16mm of clavicle/neck)
                if px > 0.055:
                    sh.P[r_i, c_i, 2] += 0.008 * u_r
    chunks = [_bare_trunk_surface_pts()]
    if host_parts:
        hp = _dense_surface_pts(host_parts)
        if hp is not None:
            chunks.append(hp)
    surf = np.vstack(chunks)
    surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.035]
    tree = cKDTree(surf)
    for r_i in range(R_s):
        clr = 0.0095 + 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            c2 = spine_at(min(pz, core.TOP))[:2]
            c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.022)], dtype=np.float64)
            v_out = sh.P[r_i, c_i] - c_ref
            L_out = float(np.linalg.norm(v_out))
            if L_out > 1e-6:
                u_out = v_out / L_out
                d_nn, i_nn = tree.query(sh.P[r_i, c_i], k=min(40, len(surf)))
                nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.095]]
                if len(nb):
                    nb_v = nb - c_ref[None, :]
                    nb_L = np.linalg.norm(nb_v, axis=1)
                    ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.40)
                    if ok.any():
                        sh.P[r_i, c_i] = c_ref + u_out * (float((nb_v[ok] @ u_out).max()) + clr)
    sh.role = 'band'
    sh.no_conform = True
    arm_pld = _cap_pauldron_single(f'{gid}_galerus_arm_L', L, gal_paint, lames=3, ease=0.011, dr=0.002)
    return [sh] + arm_pld


def _wrist_wraps_28(gid, paint, f0=0.62, f1=0.95, ease=0.013):
    """28-col body-skinned wrist/forearm wraps & manacles."""
    out = []
    for s in (L, R):
        w = sleeve(f'{gid}_{s[0]}', s, paint, f0=f0, f1=f1, ease=ease, flare=0.002, rows=7, n=28)
        w.role = 'cuff'
        w.side = s[0]
        out.append(w)
    return out


def _sealed_vambrace_gauntlets(gid, cuff_paint, hand_paint, knuckle_paint=None, couter_paint=None, f0=0.46, ease=0.0155):
    """28-col matched-skinning forearm vambrace cuffs (`+7.5mm` proud over `7.5mm` tapered sleeves, `<17.5mm` off skin)
    with sealed distal wrist rim, 5-finger gauntlets, and optional body-skinned elbow couters (`0px` `SLEEVE_IN_GLOVE`)."""
    raw = list(full_gloves(gid, cuff_paint, hand_paint, f0=f0, ease=ease, knuckle_paint=knuckle_paint))
    pts = []
    for pt in raw:
        nm = getattr(pt, 'name', '')
        if '_cuff_' in nm:
            side = L if nm.endswith('_L') else R
            c28 = sleeve(nm, side, cuff_paint or hand_paint, f0=f0, f1=1.00, ease=ease, flare=0.0035, rows=9, n=28)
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
                    c28.P[r_i] = ctr + d * ((nrm + 0.0068) / np.maximum(nrm, 1e-6))
            pts.append(c28)
        elif '_palm_' in nm:
            for r_i in (0, 1, 2):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + 0.0038) / np.maximum(nrm, 1e-6))
            pts.append(pt)
        else:
            pts.append(pt)

    if couter_paint is not None:
        for s in (L, R):
            a_j, e_j, h_j = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
            x_ax, y_ax = frame(h_j - e_j)
            c_ang = math.atan2(float(np.dot(np.array([0.0, 1.0, 0.0]), y_ax)),
                               float(np.dot(np.array([0.0, 1.0, 0.0]), x_ax)))
            ct = limb_tube(
                f'{gid}_couter_{s[0]}', None, None, 0.020, couter_paint,
                n=20, rows=5, ease_end=0.019, start_back=0.0,
                path=[e_j - (e_j - a_j) * 0.12, e_j + (h_j - e_j) * 0.16],
                arc=(c_ang - 1.25, c_ang + 1.25),
                bvh=core.BVH_A, rmax=0.112, role='cuff', side=s[0],
            )
            pts.append(ct)
    return pts


def _captive_kilt(gid, paint_main, z_bot, flare=0.075):
    """Cloth-simulated sackcloth / solstice / galley / subligaculum / pteruges kilt reaching `WAIST + 0.022`
    with tapered top waistband tucked cleanly inside `WAIST - 0.062` cuirasses & proud waist belts."""
    WAIST, CROTCH = core.WAIST, core.CROTCH
    z_top = WAIST + 0.022
    kilt = torso_tube(
        f'{gid}_kilt', z_bot, z_top, ease=0.022, paint=paint_main,
        n=42, rows=17, hang_from=WAIST - 0.035, flare=max(float(flare), 0.065),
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
            shrink = 0.0090 * t_w
            scale = np.maximum(0.05, rad - shrink) / rad
            P_k[r_i, :, 0] = c_r[0] + dx * scale
            P_k[r_i, :, 1] = c_r[1] + dy * scale
        else:
            u_z = float(np.clip(((WAIST - 0.052) - z_r) / 0.032, 0.0, 1.0))
            w_z = u_z * u_z * (3.0 - 2.0 * u_z)
            front_w = np.clip(-dy / rad, 0.0, 1.0) ** 1.4
            P_k[r_i, :, 1] -= 0.011 * w_z * front_w
    return [kilt]


def _captive_trousers(gid, paint, cuff=None, ease=0.011, ease_end=0.0072, bag=0.0035):
    """Tailored convict / pit / tracker / bailiff breeches reaching `WAIST + 0.022` and tapered cleanly at ankle."""
    cuff_use = (core.ANKLE + 0.028) if cuff is None else cuff
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cuff_use, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.022)
    return pts


def _greave_boots(gid, sole_paint, boot_paint, plate_paint, trim_paint, poleyn=True):
    """Warboots + contoured shin greaves passing `Gate 7` (`<=0.0mm` calf poke) & `Gate 7B` (`<=22mm` flare)."""
    bt = list(boots(f'{gid}_ft', sole_paint, boot_paint, top=0.35, ease_top=0.010, cuff_paint=trim_paint))
    gr = list(sculpted_greaves(f'{gid}_grv', plate_paint, trim_paint=trim_paint, poleyn=poleyn, ease=0.015))
    for pt in gr:
        if '_poleyn_' in getattr(pt, 'name', ''):
            Qp = pt.P.copy()
            for r in range(Qp.shape[0]):
                u = math.sin((r / float(max(Qp.shape[0] - 1, 1))) * math.pi)
                Qp[r, :, 1] += 0.0040 * u
            pt.P = Qp
    return bt + gr


def _open_brow_cap(name, paint, f_brow=0.62, f_nape=-0.09, f_top=1.15, ease=0.019, peak=0.0, rows=15, n=40):
    """360-degree closed skullcap/helmet/hat bowl extending down rear occiput to `f_nape = -0.09`
    (`0 px` `REAR_SCALP_BALD`) while keeping front brow `>= max(f_eyes + 0.098, 0.62)` (`Gate 2E` clear)."""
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


def _weld_brim(name, host_bowl, f_level, width, paint, droop=0.020):
    """Brim whose inner ring (`row 0`) sinks `-2.5 mm` inside `host_bowl` so `0` gap/float exists."""
    br = brim(name, f_level, width, paint, ease=0.015, rows=5, n=40, droop=droop)
    bw_pts = host_bowl.P.reshape(-1, 3)
    c_ctr = br.P[0].mean(axis=0)
    for j in range(br.P.shape[1]):
        p_near = _nearest_pt(bw_pts, br.P[0, j])
        d_rad = p_near - np.array([c_ctr[0], c_ctr[1], p_near[2]])
        rn = max(float(np.linalg.norm(d_rad)), 1e-6)
        br.P[0, j] = p_near - (d_rad / rn) * 0.0025
    return br


def _gladiator_visor_helm(gid, bowl_paint, face_paint, bar_paint, fin_paint=None, brim_width=0.0):
    """Full-enclosure visored gladiator / bailiff helmet (`covers_hair=True`, `covers_face=True`):
    occiput-sealed bowl (`f_nape=-0.09`), sculpted faceplate, eye-slits, brow/nasal bars, welded brim & ridge fin."""
    a, b, up, bk, left, f_nose, f_eyes, f_brow, _fc, x_eye = head_landmarks_exact()
    fwd = -bk
    bowl = _open_brow_cap(f'{gid}_bowl', bowl_paint, f_brow=0.62, f_nape=-0.09, f_top=1.15, ease=0.019)
    face = sculpted_faceplate(f'{gid}_faceplate', face_paint, f_top=0.75, f_bot=-0.06, ease=0.016,
                              brow_relief=0.014, nose_relief=0.020, chin_relief=0.011)
    parts = [bowl, face]
    fp_flat = face.P.reshape(-1, 3)

    slit_p = P('cap_visor_void', 0.02, fabric='metal.iron')
    for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
        p_in = _nearest_pt(fp_flat, a + (b - a) * f_eyes + left * (sgn * (x_eye * 0.52)) + fwd * 0.11)
        p_out = _nearest_pt(fp_flat, a + (b - a) * f_eyes + left * (sgn * (x_eye * 1.48)) + fwd * 0.10)
        parts.append(tube(f'{gid}_eyeslit_{tag}', [p_in + fwd * 0.0035, p_out + fwd * 0.0035],
                          0.0052, slit_p, n=8, rigid_joint='Head'))

    b_l = _nearest_pt(fp_flat, a + (b - a) * f_brow + left * 0.058 + fwd * 0.10)
    b_m = _nearest_pt(fp_flat, a + (b - a) * (f_brow + 0.01) + fwd * 0.115)
    b_r = _nearest_pt(fp_flat, a + (b - a) * f_brow - left * 0.058 + fwd * 0.10)
    parts.append(tube(f'{gid}_brow_bar', [b_r + fwd * 0.0038, b_m + fwd * 0.0042, b_l + fwd * 0.0038],
                      0.0058, bar_paint, n=8, rigid_joint='Head'))

    n_top = _nearest_pt(fp_flat, a + (b - a) * f_brow + fwd * 0.115)
    n_mid = _nearest_pt(fp_flat, a + (b - a) * f_nose + fwd * 0.125)
    n_bot = _nearest_pt(fp_flat, a + (b - a) * 0.08 + fwd * 0.110)
    parts.append(tube(f'{gid}_nasal_bar', [n_top + fwd * 0.0038, n_mid + fwd * 0.0042, n_bot + fwd * 0.0038],
                      0.0055, bar_paint, n=8, rigid_joint='Head'))

    if brim_width > 0.005:
        parts.append(_weld_brim(f'{gid}_brim', bowl, 0.63, brim_width, bar_paint, droop=0.018))

    if fin_paint is not None:
        bw_flat = bowl.P.reshape(-1, 3)
        c_head = 0.5 * (a + b)
        spine_pts = []
        for f_s, lift in ((0.76, -0.003), (0.94, 0.016), (1.12, 0.036), (0.92, 0.016), (0.68, -0.003)):
            pass
        # Contour 5 sagittal spine points directly along the bowl dome so every slice seats <=0mm into bowl (`Gate 2F`)
        ang_pts = [
            a + (b - a) * 0.78 + fwd * 0.10,
            a + (b - a) * 1.00 + fwd * 0.055 + up * 0.02,
            a + (b - a) * 1.15 + up * 0.04,
            a + (b - a) * 0.98 - fwd * 0.060 + up * 0.02,
            a + (b - a) * 0.70 - fwd * 0.105,
        ]
        fin_curve = []
        for idx_p, tgt_p in enumerate(ang_pts):
            p_b = _nearest_pt(bw_flat, tgt_p)
            n_out = p_b - c_head
            n_out /= max(float(np.linalg.norm(n_out)), 1e-6)
            h_lift = (-0.003 if idx_p in (0, 4) else (0.014 if idx_p in (1, 3) else 0.026))
            fin_curve.append(p_b + n_out * h_lift)
        parts.append(horn(f'{gid}_ridge_fin', fin_curve, 0.016, 0.012, fin_paint, n=10, rows=9, rigid_joint='Head'))
    return parts


def _mark_rigid_dorsal(parts):
    """Lock all rigid Spine2 dorsal pack parts (`no_conform=True`, `role='drape'`) so `Rule D_back` is bypassed."""
    for pt in parts:
        if pt is not None:
            pt.no_conform = True
            pt.role = 'drape'
    return parts


def _two_surface_dorsal_pad(gid, pad_paint, host_torso=None, z_off=-0.010, pad_size=(0.19, 0.042, 0.22)):
    """Two-surface 3D contoured `Spine2` dorsal saddle cushion (Runbook §1.2):
    - Inner (anterior) face sits at `+12 mm` off bare back skin (`<= 18.0 mm` `core.py` standalone bare-body check!).
    - Outer (posterior) mounting plate sits at `>= +52 mm` off bare back skin AND `>= +12 mm` behind `host_torso`
      coats/capes/bandoliers (`0 px` `COAT_THROUGH_BACK`!), with cylindrical sidewalls so inner vertices are 100%
      occluded from rear views."""
    c_sp = spine_at(core.CHEST + z_off)
    p_bare = surface_out(c_sp, BACK_DIR, 0.012, bvh=core.BVH_T)
    xc, zc = float(p_bare[0]), float(p_bare[2])
    hw = 0.5 * float(pad_size[0])
    hh = 0.5 * float(pad_size[2])

    # Query bare dorsal back surface across pad footprint
    bare_pts = _bare_trunk_surface_pts()
    bm = (bare_pts[:, 1] > 0.02) & (np.abs(bare_pts[:, 0] - xc) <= hw + 0.03) & (np.abs(bare_pts[:, 2] - zc) <= hh + 0.03)
    bare_back = bare_pts[bm] if bm.any() else None

    y_coat_max = float(p_bare[1]) + 0.040  # >= +52 mm off bare back skin
    if bare_back is not None and len(bare_back):
        y_coat_max = max(y_coat_max, float(np.percentile(bare_back[:, 1], 95)) + 0.052)
    if host_torso is not None:
        t_surf = _dense_surface_pts(host_torso)
        if t_surf is not None and len(t_surf):
            tm = (t_surf[:, 1] > 0.02) & (np.abs(t_surf[:, 0] - xc) <= hw + 0.035) & (np.abs(t_surf[:, 2] - zc) <= hh + 0.035)
            if tm.any():
                y_coat_max = max(y_coat_max, float(np.percentile(t_surf[tm, 1], 98)) + 0.013)

    def _y_inner(qx, qz):
        if bare_back is not None and len(bare_back):
            nb = bare_back[(np.abs(bare_back[:, 0] - qx) <= 0.026) & (np.abs(bare_back[:, 2] - qz) <= 0.026)]
            if len(nb):
                return float(np.percentile(nb[:, 1], 90)) + 0.012
        return float(p_bare[1])

    rows_p, n_ring = 9, 20
    angs = np.linspace(0.0, 2.0 * math.pi, n_ring, endpoint=False)
    Q = np.zeros((rows_p, n_ring, 3), dtype=np.float64)
    for i in range(rows_p):
        u = 0.06 + 0.88 * (i / float(rows_p - 1))
        rz = zc + hh * math.cos(math.pi * u)
        rs = math.sin(math.pi * u)
        for j, an in enumerate(angs):
            px = xc + math.cos(an) * hw * rs
            s_a = math.sin(an)  # -1 = anterior inner face, +1 = posterior outer face
            y_in = _y_inner(px, rz)
            # Keep outer semicircle flat at `y_coat_max` so rear views never see inner rim
            if s_a >= 0.0:
                py = y_coat_max + 0.002 * s_a
            else:
                w_in = (-s_a) ** 1.35
                py = y_coat_max * (1.0 - w_in) + y_in * w_in
            Q[i, j] = [px, py, rz]

    pad = Part(f'{gid}_pad', Q, True, ['body'] * rows_p, pad_paint, rigid_joint='Spine2', role='drape')
    pad.no_conform = True
    p_out = np.array([xc, y_coat_max, zc], dtype=np.float64)
    return pad, p_out


def _seat_blob_on_pad(name, p_out, size, paint, dx=0.0, dz=0.0, sink=0.0025, n=14, rows=6):
    """Seat a rigid `blob(..., out=BACK_DIR)` `-2.5 mm` into `_two_surface_dorsal_pad`'s outer face (`y_out`).
    Note: `blob` with `out=BACK_DIR` spans `[center_y - 0.125*size[1], center_y + 0.875*size[1]]` in +Y!"""
    cy = float(p_out[1]) - float(sink) + 0.125 * float(size[1])
    ctr = np.array([float(p_out[0]) + float(dx), cy, float(p_out[2]) + float(dz)], dtype=np.float64)
    b_pt = blob(name, ctr, size, paint, n=n, rows=rows, out=BACK_DIR, rigid_joint='Spine2')
    b_pt.no_conform = True
    b_pt.role = 'drape'
    return b_pt


def _cap_dorsal_cape(name, paint, host_torso=None, z_bot=None):
    """Victory dorsal mantle contoured `+12..21 mm` behind paired `torso` upper back (`<36mm` Gate 5B)
    with monotonic posterior slope across lumbar hollow (`Gate 5D`) and `Hips`-parented cloth chains (`Gate 4/5F`)."""
    zb = (core.KNEE + 0.08) if z_bot is None else z_bot
    pt = cape(name, zb, paint, ease=0.022, flare=0.10, rows=28, n=38, stiff=0.88, back_push=0.0)
    R_p, C_p = pt.P.shape[:2]
    z_sh_lo = core.SHOULDER - 0.180
    z_cr = core.CROTCH

    if host_torso is not None:
        t_surf = _dense_surface_pts(host_torso)
        if t_surf is not None and len(t_surf):
            tb_pts = t_surf[(t_surf[:, 1] > 0.030) & (np.abs(t_surf[:, 0]) <= 0.180)]
            if len(tb_pts):
                for k in range(R_p):
                    z_r = float(pt.P[k, :, 2].mean())
                    w_top_keep = float(np.clip((core.SHOULDER - 0.012 - z_r) / 0.032, 0.0, 1.0))
                    if w_top_keep > 0.02 and z_r >= z_sh_lo - 0.015:
                        w_lo = 1.0 if z_r >= z_sh_lo else max(0.0, (z_r - (z_sh_lo - 0.015)) / 0.015)
                        w_u = w_top_keep * w_lo
                        y_row = pt.P[k, :, 1].copy()
                        for j in range(C_p):
                            px, py, pz = float(pt.P[k, j, 0]), float(pt.P[k, j, 1]), float(pt.P[k, j, 2])
                            near_tb = tb_pts[
                                (np.abs(tb_pts[:, 0] - px) <= 0.026)
                                & (np.abs(tb_pts[:, 2] - pz) <= 0.026)
                            ]
                            if len(near_tb):
                                y_tb_outer = float(np.percentile(near_tb[:, 1], 96))
                                y_tb_base = float(np.percentile(near_tb[:, 1], 90))
                                y_lo = y_tb_outer + 0.0090
                                y_hi = max(y_lo + 0.0010, y_tb_base + 0.016)
                                y_want = float(np.clip(py, y_lo, y_hi))
                                y_row[j] = (1.0 - w_u) * py + w_u * y_want
                        if C_p >= 6:
                            y_sm = y_row.copy()
                            y_sm[1:-1] = 0.50 * y_row[1:-1] + 0.25 * (y_row[:-2] + y_row[2:])
                            y_row = y_sm
                        pt.P[k, :, 1] = y_row

    glute_m = (np.abs(core.CO[:, 0]) <= 0.14) & (np.abs(core.CO[:, 2] - z_cr) <= 0.045) & (core.CO[:, 1] > 0.04)
    y_glute = float(core.CO[glute_m, 1].max()) if glute_m.any() else 0.140
    y_target_cr = y_glute + 0.078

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
            t_s = t_mid ** 1.12
            y_ramp = y_anchor + np.maximum(0.024, y_target_cr - y_anchor) * t_s
            pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], y_ramp)
        else:
            t_low = min(1.0, (z_cr - z_r) / 0.65)
            y_cr_row = np.maximum(pt.P[k - 1, :, 1], y_target_cr)
            pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], y_cr_row + 0.016 * t_low)

    for k in range(2, R_p):
        z_r = float(pt.P[k, :, 2].mean())
        if z_r <= core.SHOULDER - 0.045:
            dz_row = max(0.01, float(pt.P[k - 1, :, 2].mean() - z_r))
            max_step = 0.030 * (dz_row / 0.060)
            if z_r >= z_sh_lo:
                min_step = np.where(np.abs(pt.P[k, :, 0]) <= 0.085, -0.006 * (dz_row / 0.060), -0.034)
            else:
                min_step = np.full(C_p, 0.0008, dtype=np.float64)
            pt.P[k, :, 1] = np.clip(pt.P[k, :, 1], pt.P[k - 1, :, 1] + min_step, pt.P[k - 1, :, 1] + max_step)

    z_lim = float(core.J('Spine1')[2]) - 0.030
    r_spine = int(np.argmin(np.abs(pt.P[:, :, 2].mean(axis=1) - z_lim)))
    while r_spine < R_p - 3 and float(pt.P[r_spine, :, 2].max()) + 0.02 >= float(core.J('Spine1')[2]) - 1e-4:
        r_spine += 1
    pt.cloth = {'start': r_spine, 'stiff': 0.88, 'layer': 2}
    pt.no_conform = True
    return pt


# ===========================================================================================================
# 10 CAPTIVES, ARENA GLADIATORS & MANHUNTER TIERS (`cap_{s}_*`)
# ===========================================================================================================
def _build_captives_and_arena_tiers(sex):
    entries = []
    is_f = (sex == 'f')
    a, b, up, bk, left = head_frame()

    iron_p = P('cap_fetter_iron', 0.04, [B('top', 0.0, 0.02, 'solid', 'cap_rust_chain')], fabric='metal.iron')
    rust_p = P('cap_rust_chain', 0.05, fabric='metal.iron')
    hemp_p = P('cap_hemp', 0.07, fabric='cloth.weave.burlap')

    # -------------------------------------------------------------------------------------------------------
    # 1. blitrit_plantation_thrall — Shim *Blïtrit* Blood-Reed Plantation Thrall (`open_torso=True`)
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'cap_{sex}_blitrit_reed_hat'
    reed_p = P('oat', 0.06, [B('bottom', 0.0, 0.05, 'solid', 'cap_blitrit_hi')], fabric='straw.reed.plaited')
    rhat_cap = _open_brow_cap(f'{gid_h}_skullcap', reed_p, f_brow=0.63, f_nape=-0.09, f_top=1.15, ease=0.019)
    rhat_cone = conical_hat(f'{gid_h}_kasa', reed_p, f_base=0.65, f_top=1.22, r_base=0.28, rows=9, n=40)
    # Weld kasa inner apex/mid-ring cleanly onto occipital skullcap
    entries.append(_cap_assemble(gid_h, 'Woven Shim Reed-Cutter Sun Hat', 'head', [rhat_cap, rhat_cone], covers_hair=True))

    gid_t = f'cap_{sex}_blitrit_collar_harness'
    t_col = _snug_neck_shackle(f'{gid_t}_iron_collar', iron_p)
    host_1 = [_female_strophium(gid_t, hemp_p), t_col] if is_f else [t_col]
    t_cord = _proud_crossed_sash(
        f'{gid_t}_reed_strap',
        P('cap_hemp', 0.06, [B('bottom', 0.0, 0.02, 'solid', 'cap_blitrit')], fabric='cloth.weave.burlap'),
        host_1, width=0.056, clearance=0.0108, bare_trunk=True,
    )
    t_belt = _proud_belt(f'{gid_t}_rope_girdle', core.WAIST - 0.044, core.WAIST + 0.026, hemp_p,
                         host_1 + [t_cord], clearance=0.0096, bare_trunk=True, extra_kilt_ease=0.014)
    z_pec = 0.68 * core.CHEST + 0.32 * core.WAIST
    t_tag = _chest_medallion(f'{gid_t}_estate_tally', host_1 + [t_cord],
                             chest_front(z_pec, 0.022), 0.024,
                             P('bronze', 0.03, fabric='metal.bronze'), thick=0.016, n=12)
    t1_parts = host_1 + [t_cord, t_belt, t_tag]
    entries.append(_cap_assemble(gid_t, 'Shim Estate Tally-Collar & Sap-Stained Thrall Cord', 'torso', t1_parts, open_torso=True))

    gid_g = f'cap_{sex}_blitrit_wrist_binds'
    sap_wrap = P('cap_blitrit_hi', 0.06, [B('top', 0.0, 0.03, 'solid', 'cap_hemp')], fabric='cloth.weave.burlap')
    entries.append(_cap_assemble(gid_g, 'Blïtrit Sap-Stained Reed-Cutter Wristwraps', 'gloves',
                                 _wrist_wraps_28(gid_g, sap_wrap, f0=0.64, f1=0.95, ease=0.0125)))

    gid_l = f'cap_{sex}_blitrit_loin_kilt'
    bl_kilt_p = P('cap_hemp', 0.07, [
        B('bottom', 0.0, 0.07, 'solid', 'cap_blitrit'),
    ], [PN(0.0, 1.0, 'cap_blitrit_stain', 'cap_blitrit_hi', 'cap_hemp', 0.24)], fabric='cloth.weave.burlap')
    entries.append(_cap_assemble(gid_l, 'Purple Blood-Reed Stained Sackcloth Thrall Kilt', 'legs',
                                 _captive_kilt(gid_l, bl_kilt_p, core.KNEE + 0.05, flare=0.075), legged=False))

    gid_f = f'cap_{sex}_blitrit_marsh_sandals'
    entries.append(_cap_assemble(gid_f, 'Sap-Crusted Woven Rush Marsh Sandals', 'feet',
                                 sandal(gid_f, P('cap_blitrit', 0.07), P('oat', 0.06, fabric='straw.reed.plaited'), guard=False, laces=1)))

    gid_b = f'cap_{sex}_blitrit_reed_sheaf'
    pad1, p_out1 = _two_surface_dorsal_pad(gid_b, hemp_p, host_torso=t1_parts)
    sheaf = horn(
        f'{gid_b}_sheaf',
        [p_out1 - up * 0.13 + BACK_DIR * 0.022, p_out1 + up * 0.17 + BACK_DIR * 0.032],
        0.064, 0.078,
        P('oat', 0.06, [B('bottom', 0.0, 0.09, 'solid', 'cap_blitrit_hi'),
                        B('top', 0.0, 0.04, 'solid', 'cap_blitrit')], fabric='straw.reed.plaited'),
        n=14, rows=8, rigid_joint='Spine2',
    )
    entries.append(_cap_assemble(gid_b, 'Harvested Shim Blood-Reed Dorsal Sheaf', 'back',
                                 _mark_rigid_dorsal([pad1, sheaf])))

    # -------------------------------------------------------------------------------------------------------
    # 2. nazar_salvage_chaingang — Nazar Ruin-Quarry Salvage Chain-Gang (`open_torso=True`)
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'cap_{sex}_nazar_convict_band'
    cb = head_rings(f'{gid_h}_headband', 0.66, 0.73, 0.0038,
                    P('cap_slag_ash', 0.06, [B('bottom', 0.0, 0.03, 'solid', 'cap_rust_chain')], fabric=COTTON),
                    n=36, rows=5)
    entries.append(_cap_assemble(gid_h, 'Slag-Dusted Nazar Convict Sweatband', 'head', [cb], covers_hair=False))

    gid_t = f'cap_{sex}_nazar_shackle_yoke'
    nz_col = _snug_neck_shackle(f'{gid_t}_shackle_ring', iron_p)
    nz_ban_p = P('cap_slag_ash', 0.07, fabric='cloth.weave.burlap')
    host_2 = [_female_strophium(gid_t, nz_ban_p), nz_col] if is_f else [nz_col]
    nz_chains = _proud_crossed_sash(
        f'{gid_t}_chain_x',
        P('cap_fetter_iron', 0.04, [B('top', 0.0, 0.02, 'dentils', 'cap_rust_chain', 'cap_fetter_iron', 0.025)], fabric='metal.iron'),
        host_2, width=0.052, clearance=0.0108, bare_trunk=True,
    )
    nz_belt = _proud_belt(f'{gid_t}_iron_girdle', core.WAIST - 0.044, core.WAIST + 0.028, iron_p,
                          host_2 + [nz_chains], clearance=0.0096, bare_trunk=True, extra_kilt_ease=0.013)
    nz_lock = _chest_medallion(f'{gid_t}_padlock', host_2 + [nz_chains],
                               chest_front(z_pec, 0.022), 0.026, rust_p, thick=0.018, n=10)
    t2_parts = host_2 + [nz_chains, nz_belt, nz_lock]
    entries.append(_cap_assemble(gid_t, 'Riveted Nazar Neck-Shackle & Crossed Quarry Chains', 'torso', t2_parts, open_torso=True))

    gid_g = f'cap_{sex}_nazar_iron_manacles'
    entries.append(_cap_assemble(gid_g, 'Heavy Iron Quarry Wrist-Manacles', 'gloves',
                                 _wrist_wraps_28(gid_g, iron_p, f0=0.68, f1=0.94, ease=0.0135)))

    gid_l = f'cap_{sex}_nazar_convict_trousers'
    nz_tr_p = P('cap_slag_ash', 0.07, [
        B('bottom', 0.0, 0.05, 'solid', 'cap_fetter_iron'),
    ], [PN(0.0, 1.0, 'cap_chain_convict', 'cap_rust_chain', 'cap_slag_ash', 0.22)], fabric='cloth.weave.burlap')
    entries.append(_cap_assemble(gid_l, 'Tally-Stamped Nazar Quarry Convict Trousers', 'legs',
                                 _captive_trousers(gid_l, nz_tr_p, cuff=core.ANKLE + 0.075), legged=True))

    gid_f = f'cap_{sex}_nazar_fetter_sandals'
    entries.append(_cap_assemble(gid_f, 'Iron Ankle-Fetter Quarry Sandals', 'feet',
                                 sandal(gid_f, P('cap_fetter_iron', 0.06), P('leather', 0.06), guard=False, laces=2, strap_paint2=iron_p)))

    gid_b = f'cap_{sex}_nazar_slag_hod'
    pad2, p_out2 = _two_surface_dorsal_pad(gid_b, iron_p, host_torso=t2_parts)
    hod = _seat_blob_on_pad(
        f'{gid_b}_hod_box', p_out2, (0.20, 0.082, 0.23),
        P('cap_slag_ash', 0.06, [B('top', 0.0, 0.04, 'solid', 'cap_rust_chain')], fabric='armor.salvage.tread_plate'),
    )
    entries.append(_cap_assemble(gid_b, 'Riveted Scrap-Iron Concrete Slag Hod', 'back',
                                 _mark_rigid_dorsal([pad2, hod])))

    # -------------------------------------------------------------------------------------------------------
    # 3. solstice_altar_captive — Painted & Garlanded Solstice Sun-Altar Captive (`open_torso=True`)
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'cap_{sex}_solstice_garland_wreath'
    wr = head_rings(f'{gid_h}_headband', 0.66, 0.73, 0.0038,
                    P('cap_marigold', 0.05, [B('bottom', 0.0, 0.03, 'beads', 'gold', 'cap_sacred_red', 0.025)], fabric='cloth.silk.slub'),
                    n=36, rows=5)
    entries.append(_cap_assemble(gid_h, 'Marigold & Gilded Bronze Sacrificial Wreath', 'head', [wr], covers_hair=False))

    gid_t = f'cap_{sex}_solstice_sacred_pectoral'
    sc_ring = _snug_neck_shackle(f'{gid_t}_gilt_collar', P('gold', 0.02, fabric='metal.gold'))
    sc_ban_p = P('cap_altar_chalk', 0.04, fabric='cloth.cotton.muslin')
    host_3 = [_female_strophium(gid_t, sc_ban_p), sc_ring] if is_f else [sc_ring]
    sc_sash = _proud_crossed_sash(
        f'{gid_t}_garland_cord',
        P('cap_marigold', 0.05, [B('top', 0.0, 0.02, 'solid', 'cap_sacred_red')], fabric='cloth.silk.slub'),
        host_3, width=0.058, clearance=0.0108, bare_trunk=True,
    )
    sc_belt = _proud_belt(f'{gid_t}_crimson_girdle', core.WAIST - 0.044, core.WAIST + 0.026,
                          P('cap_sacred_red', 0.04, fabric='cloth.silk'),
                          host_3 + [sc_sash], clearance=0.0096, bare_trunk=True, extra_kilt_ease=0.014)
    sc_disc = _chest_medallion(
        f'{gid_t}_altar_mirror', host_3 + [sc_sash],
        chest_front(z_pec, 0.022), 0.036,
        P('gold', 0.02, [B('top', 0.0, 0.02, 'solid', 'cap_sacred_red')], fabric='metal.gold'),
        thick=0.016, n=14,
    )
    t3_parts = host_3 + [sc_sash, sc_belt, sc_disc]
    entries.append(_cap_assemble(gid_t, 'Gilded Solstice Sun-Mirror & Marigold Captive Cord', 'torso', t3_parts, open_torso=True))

    gid_g = f'cap_{sex}_solstice_gilt_cuffs'
    gilt_cuff_p = P('gold', 0.02, [B('bottom', 0.0, 0.03, 'solid', 'cap_sacred_red')], fabric='metal.gold')
    entries.append(_cap_assemble(gid_g, 'Gilded Bronze Solstice Altar Manacles', 'gloves',
                                 _wrist_wraps_28(gid_g, gilt_cuff_p, f0=0.66, f1=0.94, ease=0.013)))

    gid_l = f'cap_{sex}_solstice_altar_skirt'
    alt_sk_p = P('cap_altar_chalk', 0.04, [
        B('bottom', 0.0, 0.07, 'rays', 'cap_sacred_red', 'cap_marigold', 0.03),
    ], [PN(0.0, 1.0, 'cap_sacred_hand', 'cap_sacred_red', 'cap_altar_chalk', 0.24)], fabric='cloth.cotton.muslin')
    entries.append(_cap_assemble(gid_l, 'Pleated White-Chalk & Crimson Solstice Captive Kilt', 'legs',
                                 _captive_kilt(gid_l, alt_sk_p, core.KNEE + 0.03, flare=0.078), legged=False))

    gid_f = f'cap_{sex}_solstice_cord_sandals'
    entries.append(_cap_assemble(gid_f, 'Gilded Cord & Crimson-Leather Altar Sandals', 'feet',
                                 sandal(gid_f, P('cap_sacred_red', 0.05), P('gold', 0.03, fabric='metal.gold'), guard=False, laces=2)))

    gid_b = f'cap_{sex}_solstice_tablet_yoke'
    pad3, p_out3 = _two_surface_dorsal_pad(gid_b, P('cap_sacred_red', 0.04), host_torso=t3_parts)
    stele = _seat_blob_on_pad(
        f'{gid_b}_sun_tablet', p_out3, (0.18, 0.048, 0.24),
        P('cap_altar_chalk', 0.04, [B('top', 0.0, 0.04, 'solid', 'gold')],
          [PN(0.0, 1.0, 'cap_sacred_hand', 'cap_sacred_red', 'cap_altar_chalk', 0.22)]),
        dz=0.015,
    )
    entries.append(_cap_assemble(gid_b, 'Consecrated Stone Solstice Votive Tablet', 'back',
                                 _mark_rigid_dorsal([pad3, stele])))

    # -------------------------------------------------------------------------------------------------------
    # 4. galley_oar_thrall — Ring Sea & Almua Bireme Galley Oar-Thrall (`open_torso=True`)
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'cap_{sex}_galley_sweat_rag'
    rag_p = P('sealinen', 0.06, [B('bottom', 0.0, 0.04, 'stripes', 'deepsea', 'sealinen', 0.03)], fabric='cloth.linen.sea')
    gsr_cap = _open_brow_cap(f'{gid_h}_bandana', rag_p, f_brow=0.62, f_nape=-0.09, f_top=1.15, ease=0.019)
    gsr_fold = crown_band(f'{gid_h}_knotband', rag_p, f0=0.63, f1=0.75, ease=0.0195, flare=0.005, rows=5, n=38)
    entries.append(_cap_assemble(gid_h, 'Salt-Crusted Galley Rower Bandana Rag', 'head',
                                 [gsr_cap, gsr_fold], covers_hair=True))

    gid_t = f'cap_{sex}_galley_bench_harness'
    v_bronze = P('verdigris', 0.04, [B('top', 0.0, 0.02, 'solid', 'bronze')], fabric='metal.bronze.verdigris')
    gl_col = _snug_neck_shackle(f'{gid_t}_bronze_collar', v_bronze)
    gl_ban_p = P('sealinen', 0.06, fabric='cloth.linen.sea')
    host_4 = [_female_strophium(gid_t, gl_ban_p), gl_col] if is_f else [gl_col]
    gl_strap = _proud_crossed_sash(f'{gid_t}_oar_chafe', P('saddle', 0.06, fabric='leather.cuir_bouilli'),
                                   host_4, width=0.062, clearance=0.0108, bare_trunk=True)
    gl_belt = _proud_belt(f'{gid_t}_tar_belt', core.WAIST - 0.044, core.WAIST + 0.028,
                          P('cap_tar_canvas', 0.06, fabric='leather.cuir_bouilli'),
                          host_4 + [gl_strap], clearance=0.0096, bare_trunk=True, extra_kilt_ease=0.014)
    t4_parts = host_4 + [gl_strap, gl_belt]
    entries.append(_cap_assemble(gid_t, 'Verdigris Bench-Collar & Oar-Chafe Leather Strap', 'torso', t4_parts, open_torso=True))

    gid_g = f'cap_{sex}_galley_oar_wraps'
    oar_w_p = P('saddle', 0.06, [B('top', 0.0, 0.03, 'solid', 'cap_tar_canvas')], fabric='leather.buckskin')
    entries.append(_cap_assemble(gid_g, 'Pitch-Toughened Leather Oar-Grip Wraps', 'gloves',
                                 _wrist_wraps_28(gid_g, oar_w_p, f0=0.60, f1=0.95, ease=0.013)))

    gid_l = f'cap_{sex}_galley_breech_kilt'
    gal_k_p = P('cap_tar_canvas', 0.06, [
        B('bottom', 0.0, 0.06, 'stripes', 'sealinen', 'cap_tar_canvas', 0.04),
    ], fabric='cloth.slops.abaca_stripe')
    entries.append(_cap_assemble(gid_l, 'Pitch-Stained Sailcloth Galley Bench-Kilt', 'legs',
                                 _captive_kilt(gid_l, gal_k_p, core.KNEE + 0.05, flare=0.075), legged=False))

    gid_f = f'cap_{sex}_galley_deck_sandals'
    entries.append(_cap_assemble(gid_f, 'Verdigris-Shackled Coir Deck Sandals', 'feet',
                                 sandal(gid_f, P('cap_tar_canvas', 0.07), v_bronze, guard=False, laces=1)))

    gid_b = f'cap_{sex}_galley_chain_gourd'
    pad4, p_out4 = _two_surface_dorsal_pad(gid_b, P('cap_tar_canvas', 0.06), host_torso=t4_parts)
    coil = rosette(f'{gid_b}_chain_coil', p_out4 + BACK_DIR * 0.008, BACK_DIR, left, 0.092,
                   v_bronze, n=14, thick=0.022, rigid_joint='Spine2')
    gourd = _seat_blob_on_pad(f'{gid_b}_water_gourd', p_out4, (0.090, 0.068, 0.115),
                              P('ochre', 0.05, fabric='leather.cuir_bouilli'), dx=0.045, dz=-0.055, sink=0.001)
    entries.append(_cap_assemble(gid_b, 'Coiled Bronze Bench-Chain & Ration Gourd', 'back',
                                 _mark_rigid_dorsal([pad4, coil, gourd])))

    # -------------------------------------------------------------------------------------------------------
    # 5. span_bone_myrmillo — Span Mound-Arena Megafauna-Bone & Copper Myrmillo (`open_torso=True`, `covers_face=True`)
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'cap_{sex}_span_myrmillo_helm'
    bone_p = P('cap_span_bone', 0.04, [B('bottom', 0.0, 0.04, 'solid', 'cap_span_copper')], fabric='armor.lamellar.horn')
    cop_p = P('cap_span_copper', 0.03, [B('top', 0.0, 0.03, 'dentils', 'cap_span_bone', 'cap_span_copper', 0.025)],
              fabric='metal.bronze')
    m_helm = _gladiator_visor_helm(
        gid_h, bone_p,
        P('cap_span_copper', 0.03, panels=[PN(0.0, 1.0, 'cap_gladiator_grille', 'cap_span_bone', 'cap_span_copper', 0.14)],
          fabric='metal.bronze'),
        cop_p, fin_paint=bone_p, brim_width=0.045,
    )
    entries.append(_cap_assemble(gid_h, 'Span Megafauna-Bone & Grilled Copper Myrmillo Helm', 'head',
                                 m_helm, covers_hair=True, covers_face=True))

    gid_t = f'cap_{sex}_span_myrmillo_harness'
    ox_ban_p = P('cap_blood_leather', 0.05, fabric='leather.cuir_bouilli')
    host_5 = [_female_strophium(gid_t, ox_ban_p)] if is_f else []
    m_sash = _proud_crossed_sash(f'{gid_t}_baldric', cop_p, host_5, width=0.068, clearance=0.0108, bare_trunk=True)
    m_belt = _proud_belt(f'{gid_t}_balteus', core.WAIST - 0.046, core.WAIST + 0.030, cop_p,
                         host_5 + [m_sash], clearance=0.0096, bare_trunk=True, extra_kilt_ease=0.014)
    m_pR = _cap_pauldron_single(f'{gid_t}_manica_pauldron_R', R, cop_p, trim_paint=bone_p, lames=3, ease=0.011, dr=0.002)
    m_boss = _chest_medallion(f'{gid_t}_pectoral', host_5 + [m_sash],
                              chest_front(z_pec, 0.022), 0.038, cop_p, thick=0.016, n=14)
    t5_parts = host_5 + [m_sash, m_belt, m_boss] + m_pR
    entries.append(_cap_assemble(gid_t, 'Span Articulated Copper-Manica Shoulder Guard & Balteus', 'torso', t5_parts, open_torso=True))

    gid_g = f'cap_{sex}_span_bone_manica'
    entries.append(_cap_assemble(gid_g, 'Sculpted Copper & Bone Arena Vambraces & Couters', 'gloves',
                                 sculpted_vambraces(gid_g, cop_p, trim_paint=bone_p, couter=True, ease=0.014)))

    gid_l = f'cap_{sex}_span_subligaculum'
    sub_p = P('crimson', 0.05, [
        B('bottom', 0.0, 0.06, 'dentils', 'cap_span_bone', 'cap_span_copper', 0.03),
    ], [PN(0.0, 1.0, 'bone_lamellar', 'cap_span_bone', 'crimson', 0.18)], fabric='leather.pteruges.studded')
    entries.append(_cap_assemble(gid_l, 'Crimson & Carved-Bone Pteruges Subligaculum', 'legs',
                                 _captive_kilt(gid_l, sub_p, core.KNEE + 0.05, flare=0.078), legged=False))

    gid_f = f'cap_{sex}_span_greave_sandals'
    entries.append(_cap_assemble(
        gid_f, 'Sculpted Hammered Copper Ocrea-Greaves & Arena Sandals', 'feet',
        [sandal(gid_f, P('cap_blood_leather', 0.06), cop_p, guard=False, laces=2),
         sculpted_greaves(f'{gid_f}_grv', cop_p, trim_paint=bone_p, poleyn=True, ease=0.014)],
    ))

    gid_b = f'cap_{sex}_span_scutum_rack'
    pad5, p_out5 = _two_surface_dorsal_pad(gid_b, cop_p, host_torso=t5_parts)
    scutum = _seat_blob_on_pad(f'{gid_b}_bone_scutum', p_out5, (0.24, 0.048, 0.30), bone_p, dz=0.015, n=14, rows=7)
    entries.append(_cap_assemble(gid_b, 'Curved Megafauna-Bone & Copper Scutum Shield', 'back',
                                 _mark_rigid_dorsal([pad5, scutum])))

    # -------------------------------------------------------------------------------------------------------
    # 6. drum_cauldron_pitfighter — Drum *Cauldron* Arcology Scrap-Iron Pitfighter (`open_torso=True`, `covers_face=True`)
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'cap_{sex}_cauldron_cage_helm'
    pit_iron = P('cap_cauldron_pit', 0.05, [
        B('bottom', 0.0, 0.04, 'solid', 'cap_rust_chain'),
    ], [PN(0.0, 1.0, 'cap_gladiator_grille', 'cap_rust_chain', 'cap_cauldron_pit', 0.14)],
       fabric='armor.salvage.tread_plate')
    c_helm = _gladiator_visor_helm(gid_h, pit_iron, pit_iron, rust_p, fin_paint=rust_p)
    entries.append(_cap_assemble(gid_h, 'Drum Cauldron Riveted Tread-Plate Cage Helm', 'head',
                                 c_helm, covers_hair=True, covers_face=True))

    gid_t = f'cap_{sex}_cauldron_scrap_harness'
    pit_metal = P('cap_cauldron_pit', 0.04, [
        B('bottom', 0.0, 0.03, 'solid', 'cap_rust_chain'),
    ], [PN(0.0, 1.0, 'cap_gladiator_grille', 'cap_rust_chain', 'cap_cauldron_pit', 0.14)],
       fabric='metal.iron')
    host_6 = [_female_strophium(gid_t, ox_ban_p)] if is_f else []
    pit_gorg = _proud_shawl(f'{gid_t}_gorg', 0.088, pit_metal, host_6, drop=0.058, clearance=0.0100, bare_trunk=True)
    pit_sash = _proud_crossed_sash(f'{gid_t}_strap', ox_ban_p, host_6 + [pit_gorg],
                                   width=0.068, clearance=0.0108, bare_trunk=True)
    pit_belt = _proud_belt(f'{gid_t}_belt', core.WAIST - 0.046, core.WAIST + 0.030, pit_metal,
                           host_6 + [pit_sash], clearance=0.0096, bare_trunk=True, extra_kilt_ease=0.013)
    pit_pL = _cap_pauldron_single(f'{gid_t}_tread_pauldron_L', L, pit_metal, trim_paint=rust_p, lames=3, ease=0.011, dr=0.002)
    t6_parts = host_6 + [pit_gorg, pit_sash, pit_belt] + pit_pL
    entries.append(_cap_assemble(gid_t, 'Asymmetric Articulated Tread-Plate Pauldron, Gorget & Pit-Girdle', 'torso',
                                 t6_parts, open_torso=True))

    gid_g = f'cap_{sex}_cauldron_cestus_gauntlets'
    entries.append(_cap_assemble(
        gid_g, 'Sculpted Scrap-Iron Pit Vambraces & Cestus Gauntlets', 'gloves',
        _sealed_vambrace_gauntlets(gid_g, pit_metal, ox_ban_p, knuckle_paint=rust_p, couter_paint=pit_metal, f0=0.44, ease=0.015),
    ))

    gid_l = f'cap_{sex}_cauldron_pit_breeches'
    pit_br_p = P('cap_tar_canvas', 0.06, [
        B('bottom', 0.0, 0.05, 'solid', 'cap_blood_leather'),
    ], [PN(0.0, 1.0, 'quilt', 'cap_cauldron_pit', 'cap_tar_canvas', 0.16)], fabric='leather.cuir_bouilli')
    entries.append(_cap_assemble(gid_l, 'Oil-Scorched Quilted Leather Cauldron Pit-Breeches', 'legs',
                                 _captive_trousers(gid_l, pit_br_p), legged=True))

    gid_f = f'cap_{sex}_cauldron_iron_stompers'
    entries.append(_cap_assemble(
        gid_f, 'Sculpted Scrap-Iron Greaves & Drum Cauldron Pit-Boots', 'feet',
        _greave_boots(gid_f, P('soot', 0.08), pit_metal, pit_metal, rust_p, poleyn=True),
    ))

    gid_b = f'cap_{sex}_cauldron_saw_buckler'
    pad6, p_out6 = _two_surface_dorsal_pad(gid_b, pit_iron, host_torso=t6_parts)
    saw = rosette(
        f'{gid_b}_buzz_buckler', p_out6 + up * 0.015 + BACK_DIR * 0.008, BACK_DIR, left, 0.145,
        P('steel', 0.03, [B('top', 0.0, 0.04, 'dentils', 'cap_rust_chain', 'steel', 0.02)],
          fabric='armor.salvage.tread_plate'),
        n=18, thick=0.022, rigid_joint='Spine2',
    )
    entries.append(_cap_assemble(gid_b, 'Serrated Arcology Saw-Blade Pit Buckler', 'back',
                                 _mark_rigid_dorsal([pad6, saw])))

    # -------------------------------------------------------------------------------------------------------
    # 7. arena_retiarius_netter — Arena Hill *Galerus* & Weighted-Net Retiarius (`open_torso=True`)
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'cap_{sex}_retiarius_browband'
    ret_hb = head_rings(f'{gid_h}_headband', 0.66, 0.73, 0.0038,
                        P('bronze', 0.03, [B('bottom', 0.0, 0.03, 'solid', 'verdigris')], fabric='metal.bronze'),
                        n=36, rows=5)
    entries.append(_cap_assemble(gid_h, 'Braided Leather & Bronze Trident-Brow Circlet', 'head', [ret_hb], covers_hair=False))

    gid_t = f'cap_{sex}_retiarius_galerus'
    gal_p = P('bronze', 0.03, [
        B('top', 0.0, 0.03, 'solid', 'verdigris'),
        B('bottom', 0.0, 0.03, 'scales', 'gold', 'bronze', 0.03),
    ], fabric='metal.bronze')
    sea_ban_p = P('sealinen', 0.05, fabric='cloth.linen.sea')
    host_7 = [_female_strophium(gid_t, sea_ban_p)] if is_f else []
    gal_parts = _retiarius_galerus_parts(gid_t, gal_p, host_7)
    r_sash = _proud_crossed_sash(
        f'{gid_t}_net_cord',
        P('sealinen', 0.05, panels=[PN(0.0, 1.0, 'cap_net_mesh', 'bronze', 'sealinen', 0.12)], fabric='cloth.linen.sea'),
        host_7 + [gal_parts[0]], width=0.064, clearance=0.0108, bare_trunk=True,
    )
    r_belt = _proud_belt(
        f'{gid_t}_balteus', core.WAIST - 0.044, core.WAIST + 0.028,
        P('cap_blood_leather', 0.05, [B('top', 0.0, 0.02, 'solid', 'bronze')], fabric='leather.cuir_bouilli'),
        host_7 + [r_sash], clearance=0.0096, bare_trunk=True, extra_kilt_ease=0.014,
    )
    t7_parts = host_7 + gal_parts + [r_sash, r_belt]
    entries.append(_cap_assemble(gid_t, 'High Left-Shoulder Bronze Galerus & Net-Cord Baldric', 'torso',
                                 t7_parts, open_torso=True))

    gid_g = f'cap_{sex}_retiarius_manica_L'
    entries.append(_cap_assemble(gid_g, 'Sculpted Bronze Retiarius Vambraces & Net-Thrower Couters', 'gloves',
                                 sculpted_vambraces(gid_g, gal_p, couter=True, ease=0.014)))

    gid_l = f'cap_{sex}_retiarius_kilt'
    ret_k_p = P('sealinen', 0.05, [
        B('bottom', 0.0, 0.06, 'solid', 'verdigris'),
    ], [PN(0.0, 1.0, 'cap_net_mesh', 'bronze', 'sealinen', 0.16)], fabric='cloth.linen.sea')
    entries.append(_cap_assemble(gid_l, 'Pleated Sea-Linen & Lead-Sinker Retiarius Subligaculum', 'legs',
                                 _captive_kilt(gid_l, ret_k_p, core.KNEE + 0.05, flare=0.078), legged=False))

    gid_f = f'cap_{sex}_retiarius_sandals'
    entries.append(_cap_assemble(gid_f, 'High-Laced Arena Sand-Grip Sandals', 'feet',
                                 sandal(gid_f, P('saddle', 0.05), P('bronze', 0.03, fabric='metal.bronze'), guard=False, laces=3)))

    gid_b = f'cap_{sex}_retiarius_cast_net'
    pad7, p_out7 = _two_surface_dorsal_pad(gid_b, gal_p, host_torso=t7_parts)
    net_bundle = horn(
        f'{gid_b}_folded_net',
        [p_out7 - left * 0.055 - up * 0.12 + BACK_DIR * 0.020,
         p_out7 + left * 0.055 + up * 0.14 + BACK_DIR * 0.028],
        0.054, 0.048, ret_k_p, n=12, rows=7, rigid_joint='Spine2',
    )
    entries.append(_cap_assemble(gid_b, 'Folded Lead-Weighted Arena Casting Net', 'back',
                                 _mark_rigid_dorsal([pad7, net_bundle])))

    # -------------------------------------------------------------------------------------------------------
    # 8. arena_champion — Undefeated Laurel-Crowned Arena Champion (`covers_face=True`, single-wall cuirass)
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'cap_{sex}_champion_cassid_helm'
    ch_gold = P('cap_champion_gold', 0.02, [
        B('bottom', 0.0, 0.04, 'solid', 'crimson'),
    ], [PN(0.0, 1.0, 'scales', 'gold', 'cap_champion_gold', 0.14)], fabric='metal.gold')
    pure_gold = P('gold', 0.02, fabric='metal.gold')
    ch_helm = _gladiator_visor_helm(
        gid_h, ch_gold,
        P('cap_champion_gold', 0.02, panels=[PN(0.0, 1.0, 'cap_gladiator_grille', 'crimson', 'cap_champion_gold', 0.14)],
          fabric='metal.gold'),
        pure_gold,
        fin_paint=P('crimson', 0.04, [B('top', 0.0, 0.03, 'rays', 'gold', 'crimson', 0.02)], fabric='cloth.velvet.cut'),
        brim_width=0.050,
    )
    entries.append(_cap_assemble(gid_h, 'Gilded Laurel-Plumed Undefeated Cassid Helm', 'head',
                                 ch_helm, covers_hair=True, covers_face=True))

    gid_t = f'cap_{sex}_champion_phalera_harness'
    ch_cuir = list(cuirass_plate(f'{gid_t}_cuir', ch_gold, trim_paint=pure_gold,
                                 style='musculata', z_bot=core.WAIST - 0.062, faulds=0, ease=0.024))
    ch_trunk = ch_cuir[0]
    ch_col = stand_collar(gid_t, pure_gold, high=0.032)
    ch_slvs = _cap_sleeves(gid_t, P('crimson', 0.04, [B('bottom', 0.0, 0.06, 'solid', 'gold')], fabric='cloth.velvet.cut'),
                           end='elbow', ease=0.016, rows=9, n=26)
    _pre_expand_trunk_for_sleeves(ch_trunk, ch_slvs)
    ch_gorg = _proud_shawl(f'{gid_t}_gorg', 0.105, ch_gold, [ch_trunk], drop=0.075, clearance=0.0102)
    ch_sash = _proud_crossed_sash(
        f'{gid_t}_crimson_sash',
        P('crimson', 0.04, [B('top', 0.0, 0.02, 'solid', 'gold')], fabric='cloth.velvet.cut'),
        [ch_trunk, ch_gorg], width=0.070, clearance=0.0108,
    )
    ch_belt = _proud_belt(f'{gid_t}_champion_belt', core.WAIST - 0.056, core.WAIST + 0.026, ch_gold,
                          [ch_trunk, ch_sash], clearance=0.0098, extra_kilt_ease=0.015)
    ph_l = _chest_medallion(f'{gid_t}_phalera_L', [ch_trunk, ch_gorg, ch_sash],
                            chest_front(core.CHEST + 0.015, 0.032, x=0.052), 0.028, pure_gold, thick=0.012, n=12)
    ph_r = _chest_medallion(f'{gid_t}_phalera_R', [ch_trunk, ch_gorg, ch_sash],
                            chest_front(core.CHEST + 0.015, 0.032, x=-0.052), 0.028, pure_gold, thick=0.012, n=12)
    ch_pld = (_cap_pauldron_single(f'{gid_t}_pld_L', L, ch_gold, trim_paint=pure_gold, lames=3, ease=0.022, dr=0.010)
              + _cap_pauldron_single(f'{gid_t}_pld_R', R, ch_gold, trim_paint=pure_gold, lames=3, ease=0.022, dr=0.010))
    t8_parts = ch_cuir + [ch_col] + ch_slvs + [ch_gorg, ch_sash, ch_belt, ph_l, ph_r] + ch_pld
    entries.append(_cap_assemble(
        gid_t, 'Gilded Musculata Champion Cuirass, Articulated Pauldrons & Victory Phalerae', 'torso', t8_parts,
    ))

    gid_g = f'cap_{sex}_champion_scale_gauntlets'
    entries.append(_cap_assemble(
        gid_g, 'Sculpted Gilded Champion Vambraces & Gauntlets', 'gloves',
        _sealed_vambrace_gauntlets(gid_g, ch_gold, P('crimson', 0.04, fabric='leather.polished'),
                                   knuckle_paint=pure_gold, couter_paint=ch_gold, f0=0.46, ease=0.0155),
    ))

    gid_l = f'cap_{sex}_champion_pteruges'
    ch_pt_p = P('crimson', 0.04, [
        B('bottom', 0.0, 0.07, 'dentils', 'gold', 'crimson', 0.03),
    ], [PN(0.0, 1.0, 'lorica_lames', 'cap_champion_gold', 'crimson', 0.16)], fabric='leather.pteruges.studded')
    entries.append(_cap_assemble(gid_l, 'Royal Crimson & Gilded Pteruges Champion War-Kilt', 'legs',
                                 _captive_kilt(gid_l, ch_pt_p, core.KNEE + 0.03, flare=0.080), legged=False))

    gid_f = f'cap_{sex}_champion_greave_boots'
    entries.append(_cap_assemble(
        gid_f, 'Sculpted Gilded Ocrea-Greaves & Champion Warboots', 'feet',
        _greave_boots(gid_f, P('soot', 0.08), ch_gold, ch_gold, pure_gold, poleyn=True),
    ))

    gid_b = f'cap_{sex}_champion_victory_mantle'
    vmantle = _cap_dorsal_cape(
        f'{gid_b}_mantle',
        P('crimson', 0.04, [B('bottom', 0.0, 0.06, 'solid', 'cap_champion_gold')], fabric='cloth.velvet.cut'),
        host_torso=[ch_trunk, ch_gorg, ch_sash, ch_belt],
        z_bot=core.CROTCH - 0.10,
    )
    entries.append(_cap_assemble(gid_b, 'Gold-Bordered Crimson Arena Victor Mantle', 'back', [vmantle]))

    # -------------------------------------------------------------------------------------------------------
    # 9. slave_catcher — Borderlands Coffle-Whip & Man-Catcher Tracker (occiput-sealed hat & single-wall brigandine)
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'cap_{sex}_catcher_slouch_hat'
    sc_hide = P('cap_duster_hide', 0.05, [B('bottom', 0.0, 0.03, 'beads', 'brass', 'cap_duster_hide', 0.03)],
                fabric='leather.cuir_bouilli')
    sc_bowl = _open_brow_cap(f'{gid_h}_crown', sc_hide, f_brow=0.63, f_nape=-0.09, f_top=1.15, ease=0.019)
    sc_brim = _weld_brim(f'{gid_h}_brim', sc_bowl, 0.64, 0.085, sc_hide, droop=0.022)
    sc_hband = crown_band(f'{gid_h}_band', P('brass', 0.02, fabric='metal.bronze'), f0=0.64, f1=0.73, ease=0.0195, flare=0.004, rows=4, n=38)
    entries.append(_cap_assemble(gid_h, 'Brass-Studded Oiled Leather Coffle-Tracker Hat', 'head',
                                 [sc_bowl, sc_brim, sc_hband], covers_hair=True))

    gid_t = f'cap_{sex}_catcher_brigandine'
    brig_p = P('cap_duster_hide', 0.05, [
        B('bottom', 0.0, 0.05, 'beads', 'iron', 'cap_duster_hide', 0.03),
    ], [PN(0.0, 1.0, 'diamond_quilt', 'saddle', 'cap_duster_hide', 0.16)], fabric='leather.cuir_bouilli')
    sc_cuir = list(cuirass_plate(f'{gid_t}_jerkin', iron_p, trim_paint=rust_p,
                                 style='laminar', z_bot=core.WAIST - 0.062, faulds=0, ease=0.024))
    sc_trunk = sc_cuir[0]
    sc_col = stand_collar(gid_t, sc_hide, high=0.032)
    sc_slvs = _cap_sleeves(gid_t, brig_p, end='wrist', ease=0.016, ease_end=0.0075, rows=14, n=28)
    _pre_expand_trunk_for_sleeves(sc_trunk, sc_slvs)
    sc_gorg = _proud_shawl(f'{gid_t}_gorg', 0.102, iron_p, [sc_trunk], drop=0.078, clearance=0.0102)
    sc_band = _proud_crossed_sash(f'{gid_t}_manacle_bandolier', iron_p, [sc_trunk, sc_gorg],
                                  width=0.058, clearance=0.0108)
    sc_belt = _proud_belt(f'{gid_t}_belt', core.WAIST - 0.056, core.WAIST + 0.026, iron_p,
                          [sc_trunk, sc_band], clearance=0.0098, extra_kilt_ease=0.012)
    sc_pld = _cap_pauldron_single(f'{gid_t}_pld_L', L, iron_p, trim_paint=rust_p, lames=2, ease=0.022, dr=0.010)
    t9_parts = sc_cuir + [sc_col] + sc_slvs + [sc_gorg, sc_band, sc_belt] + sc_pld
    entries.append(_cap_assemble(gid_t, 'Laminar Iron Slave-Catcher Cuirass & Chain Bandolier', 'torso', t9_parts))

    gid_g = f'cap_{sex}_catcher_whip_gauntlets'
    entries.append(_cap_assemble(
        gid_g, 'Reinforced Rawhide Coffle-Whip Handler Gauntlets', 'gloves',
        _sealed_vambrace_gauntlets(gid_g, sc_hide, P('saddle', 0.05, fabric='leather.buckskin'),
                                   knuckle_paint=iron_p, f0=0.48, ease=0.0155),
    ))

    gid_l = f'cap_{sex}_catcher_trail_trousers'
    tr_c_p = P('drabd', 0.05, [B('bottom', 0.0, 0.04, 'solid', 'cap_duster_hide')], fabric='cloth.canvas.oiled')
    entries.append(_cap_assemble(gid_l, 'Thorn-Proof Oiled Canvas Tracker Breeches', 'legs',
                                 _captive_trousers(gid_l, tr_c_p), legged=True))

    gid_f = f'cap_{sex}_catcher_mud_boots'
    entries.append(_cap_assemble(
        gid_f, 'Hobnailed Marsh-Tracker Leather Boots', 'feet',
        boots(gid_f, P('soot', 0.08), sc_hide, top=0.38, ease_top=0.011, wraps=2, wrap_paint=P('saddle', 0.05)),
    ))

    gid_b = f'cap_{sex}_catcher_shackle_rack'
    pad9, p_out9 = _two_surface_dorsal_pad(gid_b, sc_hide, host_torso=[sc_trunk, sc_gorg, sc_band])
    fork_bar = horn(
        f'{gid_b}_mancatcher_shaft',
        [p_out9 - up * 0.13 + BACK_DIR * 0.012, p_out9 + up * 0.19 + BACK_DIR * 0.022],
        0.022, 0.018, iron_p, n=10, rows=7, rigid_joint='Spine2',
    )
    prong_ring = rosette(f'{gid_b}_collar_fork', p_out9 + up * 0.17 + BACK_DIR * 0.022, BACK_DIR, left, 0.082,
                         iron_p, n=14, thick=0.016, rigid_joint='Spine2')
    entries.append(_cap_assemble(gid_b, 'Forked Iron Man-Catcher Collar-Pole & Coffle Rack', 'back',
                                 _mark_rigid_dorsal([pad9, fork_bar, prong_ring])))

    # -------------------------------------------------------------------------------------------------------
    # 10. licensed_bounty_hunter — Chartered Seal-Warrant Bounty Hunter (single-wall armored duster, `long: True`)
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'cap_{sex}_bounty_sallet_helm'
    bh_steel = P('gunmetal' if 'gunmetal' in C else 'iron', 0.03, [
        B('bottom', 0.0, 0.03, 'solid', 'brass'),
    ], fabric='metal.steel.brushed')
    bh_brass = P('brass', 0.02, fabric='metal.bronze')
    bh_helm = _gladiator_visor_helm(gid_h, bh_steel, bh_steel, bh_brass, brim_width=0.060)
    entries.append(_cap_assemble(gid_h, 'Iron-Brimmed Warrant Bailiff Slit-Visor Kettle-Sallet', 'head',
                                 bh_helm, covers_hair=True, covers_face=True))

    gid_t = f'cap_{sex}_bounty_splint_duster'
    dust_coat_p = P('cap_duster_hide', 0.05, [
        B('bottom', 0.0, 0.06, 'solid', 'brass'),
        B('top', 0.0, 0.03, 'solid', 'brass'),
    ], [PN(0.0, 1.0, 'cap_duster_cuirass', 'brass', 'cap_duster_hide', 0.24)], fabric='cloth.oilskin.tarred_seams')
    # Single-wall multi-panel armored leather duster (`KNEE - 0.055 < LeftLeg_y` -> `long: True` + live `cloth` chains)
    bh_coat = torso_tube(
        f'{gid_t}_duster', core.KNEE - 0.055, core.TOP - 0.004, ease=0.025, paint=dust_coat_p,
        n=46, rows=24, hang_from=core.WAIST - 0.020, flare=0.115,
        group_below=core.CROTCH + 0.02, hull_from=core.WAIST - 0.015,
    )
    bh_col = stand_collar(gid_t, bh_steel, high=0.035)
    bh_slv_p = P('cap_duster_hide', 0.05, [
        B('bottom', 0.0, 0.05, 'solid', 'brass'),
    ], [PN(0.0, 1.0, 'cap_warrant_splint', 'brass', 'cap_duster_hide', 0.18)], fabric='cloth.oilskin.tarred_seams')
    bh_slvs = _cap_sleeves(gid_t, bh_slv_p, end='wrist', ease=0.016, ease_end=0.0075, rows=14, n=28)
    _pre_expand_trunk_for_sleeves(bh_coat, bh_slvs)
    bh_capelet = _proud_shawl(f'{gid_t}_capelet', 0.118, bh_steel, [bh_coat], drop=0.092, clearance=0.0102)
    bh_bandolier = _proud_crossed_sash(
        f'{gid_t}_warrant_bandolier',
        P('cap_warrant_wax', 0.04, [B('top', 0.0, 0.02, 'solid', 'brass')], fabric='leather.cuir_bouilli'),
        [bh_coat, bh_capelet], width=0.060, clearance=0.0108,
    )
    bh_belt = _proud_belt(f'{gid_t}_bailiff_belt', core.WAIST - 0.048, core.WAIST + 0.028, bh_brass,
                          [bh_coat, bh_bandolier], clearance=0.0098)
    bh_seal = _chest_medallion(
        f'{gid_t}_warrant_star', [bh_coat, bh_capelet, bh_bandolier],
        chest_front(core.CHEST + 0.020, 0.036, x=0.055), 0.026,
        P('brass', 0.02, [B('top', 0.0, 0.02, 'solid', 'cap_warrant_wax')], fabric='metal.gold'),
        thick=0.011, n=12,
    )
    bh_pld = (_cap_pauldron_single(f'{gid_t}_pld_L', L, bh_steel, trim_paint=bh_brass, lames=2, ease=0.022, dr=0.010)
              + _cap_pauldron_single(f'{gid_t}_pld_R', R, bh_steel, trim_paint=bh_brass, lames=2, ease=0.022, dr=0.010))
    t10_parts = [bh_coat, bh_col] + bh_slvs + [bh_capelet, bh_bandolier, bh_belt, bh_seal] + bh_pld
    entries.append(_cap_assemble(
        gid_t, 'Armored Steel-Splint Oilskin Warrant Duster, Shoulder Capelet & Charter Star', 'torso', t10_parts,
    ))

    gid_g = f'cap_{sex}_bounty_steel_gauntlets'
    entries.append(_cap_assemble(
        gid_g, 'Sculpted Steel Bailiff Vambraces & Gauntlets', 'gloves',
        _sealed_vambrace_gauntlets(gid_g, bh_steel, sc_hide, knuckle_paint=bh_brass, couter_paint=bh_steel, f0=0.46, ease=0.0155),
    ))

    gid_l = f'cap_{sex}_bounty_riding_breeches'
    bh_br_p = P('charcoal', 0.04, [
        B('bottom', 0.0, 0.04, 'solid', 'brass'),
    ], [PN(0.0, 1.0, 'cap_warrant_splint', 'brass', 'charcoal', 0.14)], fabric='cloth.wool.fulled')
    entries.append(_cap_assemble(gid_l, 'Charcoal Splint-Reinforced Bailiff Riding Breeches', 'legs',
                                 _captive_trousers(gid_l, bh_br_p), legged=True))

    gid_f = f'cap_{sex}_bounty_jackboots'
    entries.append(_cap_assemble(
        gid_f, 'Sculpted Steel Greaves & Bailiff Jackboots', 'feet',
        _greave_boots(gid_f, P('soot', 0.08), P('repblack', 0.04, fabric='leather.polished'), bh_steel, bh_brass, poleyn=True),
    ))

    gid_b = f'cap_{sex}_bounty_warrant_pack'
    pad10, p_out10 = _two_surface_dorsal_pad(gid_b, sc_hide, host_torso=[bh_coat, bh_capelet, bh_bandolier])
    bolster = _seat_blob_on_pad(f'{gid_b}_bolo_case', p_out10, (0.19, 0.072, 0.18), sc_hide, dz=-0.035)
    wtube = horn(
        f'{gid_b}_warrant_cylinder',
        [p_out10 - left * 0.088 + up * 0.065 + BACK_DIR * 0.022,
         p_out10 + left * 0.088 + up * 0.065 + BACK_DIR * 0.022],
        0.030, 0.030,
        P('brass', 0.02, [B('top', 0.0, 0.04, 'solid', 'cap_warrant_wax')], fabric='metal.bronze'),
        n=12, rows=6, rigid_joint='Spine2',
    )
    entries.append(_cap_assemble(gid_b, 'Wax-Sealed Brass Warrant Cylinder & Bolo Pack', 'back',
                                 _mark_rigid_dorsal([pad10, bolster, wtube])))

    return entries


def _outfits_for_sex(sex):
    return {
        'blitrit_plantation_thrall': {
            'head': f'cap_{sex}_blitrit_reed_hat',
            'torso': f'cap_{sex}_blitrit_collar_harness',
            'gloves': f'cap_{sex}_blitrit_wrist_binds',
            'legs': f'cap_{sex}_blitrit_loin_kilt',
            'feet': f'cap_{sex}_blitrit_marsh_sandals',
            'back': f'cap_{sex}_blitrit_reed_sheaf',
        },
        'nazar_salvage_chaingang': {
            'head': f'cap_{sex}_nazar_convict_band',
            'torso': f'cap_{sex}_nazar_shackle_yoke',
            'gloves': f'cap_{sex}_nazar_iron_manacles',
            'legs': f'cap_{sex}_nazar_convict_trousers',
            'feet': f'cap_{sex}_nazar_fetter_sandals',
            'back': f'cap_{sex}_nazar_slag_hod',
        },
        'solstice_altar_captive': {
            'head': f'cap_{sex}_solstice_garland_wreath',
            'torso': f'cap_{sex}_solstice_sacred_pectoral',
            'gloves': f'cap_{sex}_solstice_gilt_cuffs',
            'legs': f'cap_{sex}_solstice_altar_skirt',
            'feet': f'cap_{sex}_solstice_cord_sandals',
            'back': f'cap_{sex}_solstice_tablet_yoke',
        },
        'galley_oar_thrall': {
            'head': f'cap_{sex}_galley_sweat_rag',
            'torso': f'cap_{sex}_galley_bench_harness',
            'gloves': f'cap_{sex}_galley_oar_wraps',
            'legs': f'cap_{sex}_galley_breech_kilt',
            'feet': f'cap_{sex}_galley_deck_sandals',
            'back': f'cap_{sex}_galley_chain_gourd',
        },
        'span_bone_myrmillo': {
            'head': f'cap_{sex}_span_myrmillo_helm',
            'torso': f'cap_{sex}_span_myrmillo_harness',
            'gloves': f'cap_{sex}_span_bone_manica',
            'legs': f'cap_{sex}_span_subligaculum',
            'feet': f'cap_{sex}_span_greave_sandals',
            'back': f'cap_{sex}_span_scutum_rack',
            'beard': None,
            'hold': {
                'R': 'msh_izani_gladius',
                'L': 'msh_izani_legion_scutum',
            },
        },
        'drum_cauldron_pitfighter': {
            'head': f'cap_{sex}_cauldron_cage_helm',
            'torso': f'cap_{sex}_cauldron_scrap_harness',
            'gloves': f'cap_{sex}_cauldron_cestus_gauntlets',
            'legs': f'cap_{sex}_cauldron_pit_breeches',
            'feet': f'cap_{sex}_cauldron_iron_stompers',
            'back': f'cap_{sex}_cauldron_saw_buckler',
            'beard': None,
            'hold': {
                'R': 'msh_dalab_sica_dagger',
                'L': 'msh_voth_jaguar_fang_shield',
            },
        },
        'arena_retiarius_netter': {
            'head': f'cap_{sex}_retiarius_browband',
            'torso': f'cap_{sex}_retiarius_galerus',
            'gloves': f'cap_{sex}_retiarius_manica_L',
            'legs': f'cap_{sex}_retiarius_kilt',
            'feet': f'cap_{sex}_retiarius_sandals',
            'back': f'cap_{sex}_retiarius_cast_net',
            'hold': {
                'R': 'msh_izani_hasta',
            },
        },
        'arena_champion': {
            'head': f'cap_{sex}_champion_cassid_helm',
            'torso': f'cap_{sex}_champion_phalera_harness',
            'gloves': f'cap_{sex}_champion_scale_gauntlets',
            'legs': f'cap_{sex}_champion_pteruges',
            'feet': f'cap_{sex}_champion_greave_boots',
            'back': f'cap_{sex}_champion_victory_mantle',
            'beard': None,
            'hold': {
                'R': 'iziz_ornate_sword',
                'L': 'msh_centurion_shield',
            },
        },
        'slave_catcher': {
            'head': f'cap_{sex}_catcher_slouch_hat',
            'torso': f'cap_{sex}_catcher_brigandine',
            'gloves': f'cap_{sex}_catcher_whip_gauntlets',
            'legs': f'cap_{sex}_catcher_trail_trousers',
            'feet': f'cap_{sex}_catcher_mud_boots',
            'back': f'cap_{sex}_catcher_shackle_rack',
        },
        'licensed_bounty_hunter': {
            'head': f'cap_{sex}_bounty_sallet_helm',
            'torso': f'cap_{sex}_bounty_splint_duster',
            'gloves': f'cap_{sex}_bounty_steel_gauntlets',
            'legs': f'cap_{sex}_bounty_riding_breeches',
            'feet': f'cap_{sex}_bounty_jackboots',
            'back': f'cap_{sex}_bounty_warrant_pack',
            'beard': None,
            'hold': {
                'R': 'msh_coyoteman_trade_rifle',
            },
        },
    }


def build_captives_and_arena_peoples_entry():
    return {
        'id': 'captives_and_arena',
        'name': 'Captives, Gladiators & Manhunters',
        'note': (
            "Cross-cutting enslaved castes, arena fighters, and manhunters across the continent: Voth's 74,000 "
            "Shim Blïtrit blood-reed thralls, Nazar salvage chain-gangs, and solstice sun-altar captives; Ring Sea "
            "galley oar-thralls; Span megafauna-bone myrmillos, Drum Cauldron scrap-pitfighters, Arena Hill retiarii "
            "and laurelled champions; plus coffle slave-catchers and chartered Seal-warrant bounty hunters."
        ),
        'ancestry': {'african': [0.15, 0.45], 'asian': [0.20, 0.55], 'caucasian': [0.15, 0.45]},
        'skin': ['#d6aa84', '#b88662', '#8f6347', '#6a4936'],
        'hair': ['#14100d', '#241a14', '#3b281c', '#543a26'],
        'eyes': ['#2e1d12', '#4a301c', '#63472b', '#3a4a4e'],
        'grey': 0.55,
        'beard': 0.35,
        'styles': {
            'male': ['short02', 'cortu_short_messy_hair', 'Low_Fade', 'braid01', 'ponytail01', 'Dreads_with_Fade'],
            'female': ['braid01', 'ponytail01', 'short03', 'bob02', 'rehmanpolanski_hair_bun_brown', 'elvs_double_mh_braid'],
        },
        'tiers': CAPTIVES_TIER_SHARES,
        'tier_labels': CAPTIVES_TIER_LABELS,
        'outfits': {
            'male': _outfits_for_sex('m'),
            'female': _outfits_for_sex('f'),
        },
    }


def build_captives_and_arena_kit():
    entries = []
    with _cap_motif_ctx():
        for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
            set_body(body_id)
            entries.extend(_build_captives_and_arena_tiers(sex))
    return entries


def main():
    t0 = time.perf_counter()
    kit_entries = build_captives_and_arena_kit()
    peoples_entry = build_captives_and_arena_peoples_entry()
    manifest_path = CULTURES_DIR / 'captives_and_arena_manifest.json'
    manifest_path.write_text(json.dumps({
        'culture': 'captives_and_arena',
        'kit_entries': kit_entries,
        'peoples_entry': peoples_entry,
    }, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = sum(1 for e in kit_entries if e['_body'] == 'mpfb_male')
    n_f = sum(1 for e in kit_entries if e['_body'] == 'mpfb_female')
    print(f'Successfully built {len(kit_entries)} Captives & Arena pieces ({n_m} male, {n_f} female) across 10 tiers in {dt:.2f}s.')


if __name__ == '__main__':
    main()
