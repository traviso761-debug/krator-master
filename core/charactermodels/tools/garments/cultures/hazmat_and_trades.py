"""Cross-Cutting Environmental Hazmat, Salvage Divers, Cryo-Sleepers & Civic Trades Kit (`hazmat_and_trades`).

Builds all 14 M+F paired Hazmat, Cryo-Vault & Universal `44`-Trade Civic Worker tiers
(`mpfb_male` `hzm_m_*` & `mpfb_female` `hzm_f_*`, 168 total pieces):

Environmental, Barometric, Ruin-Anomaly, Diving & Cryo Tiers (`0.42` subtotal):
  1. `hypobaric_pass_rebreather` (`0.06`) — High-Pass Hypobaric Bellows-Rebreather Suit (`0.48–0.65 atm`)
  2. `valley_rad_delver`         (`0.07`) — Ancient's Valley Faraday & Leaded-Glass Anomaly Delver
  3. `fumarole_acid_suit`        (`0.06`) — Boiling-Bay / Throne `pH 2.5` Acid-Fumarole Oilskin Suit
  4. `blade_plague_doctor`       (`0.06`) — `Blade` Biogel-Quarantine Beaked Plague-Physician
  5. `copper_hardhat_diver`      (`0.06`) — `Tethis` / `Dorado` 12-Bolt Copper Hard-Hat Salvage Diver
  6. `cryo_vault_sleeper`        (`0.05`) — Newly Thawed Ancient Cryo-Vault Stasis Sleeper
  7. `tattered_stasis_survivor`  (`0.06`) — Breached-Pod Foil-Wrapped Stasis Survivor

Universal `44`-Trade Civic Worker Overlay Tiers (`0.58` subtotal, `total = 1.00`):
  8. `town_blacksmith`           (`0.10`) — Scorched Foundry-Pigskin Forge Blacksmith & Farrier
  9. `butcher_tanner`            (`0.08`) — Slaughterhouse Butcher & Alum-Lime Hide Tanner
 10. `guild_baker_brewer`        (`0.09`) — Flour-Dusted Guild Oven-Baker & Malt-Kettle Brewer
 11. `tavern_innkeeper`          (`0.09`) — Caravanserai Publican & Taproom Innkeeper
 12. `harbour_stevedore`         (`0.09`) — Quayside Bale-Hook Stevedore & Warehouse Porter
 13. `town_chirurgeon`           (`0.07`) — Civic Barber-Chirurgeon & Apothecary Healer
 14. `ossuary_undertaker`        (`0.06`) — Catacomb Ossuary Undertaker & Lime-Sexton

Layer-Segmentation & Geometry Invariants Enforced:
- Single-wall knee-length apron-coats & hazmat smocks (`TOP - 0.004 .. KNEE - 0.045` `< J('LeftLeg')[1]`,
  live `cloth` chains -> `long: True`, `0 px` `LEGS_THROUGH_COAT`, `0 px` `INNER_VEST_BLEED`, zero twisted
  `tabard()` aprons over `legged=True` trousers) painted via multi-panel UV front-apron + work-shirt zones.
- Pressurized/cryo/docker short tops end cleanly at `WAIST - 0.062` over `WAIST + 0.022` trousers (`>= 8 cm`
  waist overlap, `0 px` `TRUNK_SKIN_WAIST_GAP`), paired with `stand_collar` (`TOP + 0.014`, `0 px` female
  `TRUNK_SKIN_CHEST`).
- Pre-expanded armscyes (`_pre_expand_trunk_for_sleeves`) BEFORE conforming `52`-col `role='band'` collars/yokes,
  `64`-col `role='band'` crossed bandoliers/foil-sashes (`+10.6 mm` proud, medial to acromion), `+10.0 mm` proud
  upper-chest bibs/halters (`z >= WAIST + 0.028`), and `52`-col `+9.5 mm` tool belts (`0 px` `SASH_BLEED`).
- Occipital-sealed trade caps/toques/bandanas/coifs/mourning-hoods (`f_low = -0.09`, `f_brow >= 0.62`,
  `0 px` `REAR_SCALP_BALD`, `0 px` `HAIR_IN_CROWN`) and enclosed hazmat/diving/plague helmets (`covers_hair=True`,
  `covers_face=True`, `'Human.lips'` in `hide_parts`, `'beard': None` on male enclosed tiers).
- Strictly dorsal `slot='back'` tanks/bellows/casks/chests seated `-3 mm` into a two-surface 3D `_dorsal_pad`
  saddle (`+12 mm` inner face off bare back `<= 18.0 mm`, `+53 mm` outer mounting face proud behind coats,
  `out=BACK_DIR`, `role='drape'`, `.no_conform=True` on EVERY `Part`, zero anterior `pack_straps`).
- `28`-col tapered long sleeves (`ease=0.016 -> ease_end=0.0075`) inside `+7.5 mm` proud `28`-col sealed
  gloves/cuffs (`< 17.5 mm` off forearm skin, `0 px` `SLEEVE_IN_GLOVE`), and ankle-tapered `WAIST + 0.022`
  trousers (`ease_end=0.0075`) inside `+7 mm` proud heavy boots (`Gate 7` & `7B` clean).

Run standalone in manifest-only mode:
    python -u tools/garments/cultures/hazmat_and_trades.py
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
    surface_out, chest_front, assemble_garment,
)
from garments.paint import P, B, PN, C, WOOL, COTTON, leathery
from garments.types.torso import (
    torso_tube, stand_collar, collar_disc, band,
)
from garments.types.armor import articulated_pauldron
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots, sandal
from garments.types.headgear import (
    head_landmarks_exact, head_rings, sculpted_faceplate, brim, crown_band, horn,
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

# Scoped Linear RGB Palette (`hzm_*`)
HZM_COLORS = {
    'hzm_pass_ochre':    (0.560, 0.385, 0.165),  # Waxed high-altitude pass canvas
    'hzm_bellows_brass': (0.735, 0.545, 0.195),  # Barometric rebreather brass
    'hzm_lead_slate':    (0.205, 0.225, 0.245),  # Oiled lead-lined Faraday weave
    'hzm_rad_amber':     (0.920, 0.520, 0.060),  # Leaded amber radiation-glass
    'hzm_dosimeter':     (0.180, 0.860, 0.720),  # Glowing Cherenkov/dosimeter teal
    'hzm_acid_sulphur':  (0.760, 0.640, 0.095),  # Vulcanized sulfur-proof yellow oilskin
    'hzm_tar_pitch':     (0.075, 0.072, 0.070),  # Acid-neutralizing coal-tar seam pitch
    'hzm_plague_wax':    (0.085, 0.080, 0.088),  # Carbolic-waxed Blade quarantine coat
    'hzm_plague_bone':   (0.840, 0.810, 0.735),  # Bleached herb-stuffed beak leather
    'hzm_quarantine_red':(0.580, 0.055, 0.065),  # Biogel quarantine cordon crimson
    'hzm_diver_copper':  (0.520, 0.195, 0.065),  # Hammered Tethis 12-bolt diving copper-bronze
    'hzm_diver_canvas':  (0.245, 0.315, 0.265),  # Heavy sea-olive waterproofed salvage-diver dress
    'hzm_cryo_white':    (0.895, 0.915, 0.935),  # Clean Ancient stasis-pod white elastomer
    'hzm_cryo_cyan':     (0.210, 0.790, 0.920),  # Cryo-biomonitor telemetry cyan
    'hzm_mylar_gold':    (0.865, 0.655, 0.145),  # Crinkled emergency stasis thermal foil
    'hzm_forge_pigskin': (0.285, 0.145, 0.080),  # Scorched foundry pigskin leather
    'hzm_ember_soot':    (0.125, 0.110, 0.105),  # Coal-forge clinker soot
    'hzm_butcher_ox':    (0.420, 0.065, 0.060),  # Slaughterhouse blood-and-alum stain
    'hzm_tanner_lime':   (0.790, 0.780, 0.715),  # Slaked hide-pit lime crust
    'hzm_flour_cream':   (0.925, 0.900, 0.835),  # Sieved wheat/barley flour-dusted linen
    'hzm_malt_amber':    (0.540, 0.310, 0.115),  # Roasted brewer's malt-kettle brown
    'hzm_tavern_wine':   (0.365, 0.065, 0.110),  # Publican burgundy waistcoat wool
    'hzm_chirurgeon_grn':(0.145, 0.335, 0.255),  # Boiled apothecary-chirurgeon clinical green
    'hzm_ossuary_ash':   (0.135, 0.130, 0.145),  # Catacomb sexton mourning wool
    'hzm_lens_void':     (0.016, 0.018, 0.024),  # Deep dark goggle/porthole ocular cavity
}

HAZMAT_TRADES_TIER_SHARES = [
    ['hypobaric_pass_rebreather', 0.06],
    ['valley_rad_delver', 0.07],
    ['fumarole_acid_suit', 0.06],
    ['blade_plague_doctor', 0.06],
    ['copper_hardhat_diver', 0.06],
    ['cryo_vault_sleeper', 0.05],
    ['tattered_stasis_survivor', 0.06],
    ['town_blacksmith', 0.10],
    ['butcher_tanner', 0.08],
    ['guild_baker_brewer', 0.09],
    ['tavern_innkeeper', 0.09],
    ['harbour_stevedore', 0.09],
    ['town_chirurgeon', 0.07],
    ['ossuary_undertaker', 0.06],
]

HAZMAT_TRADES_TIER_LABELS = {
    'hypobaric_pass_rebreather': 'High-Pass Hypobaric Bellows-Rebreather Suit',
    'valley_rad_delver': 'Valley Faraday & Lead-Glass Anomaly Delver',
    'fumarole_acid_suit': 'Fumarole pH 2.5 Acid-Rain Oilskin Suit',
    'blade_plague_doctor': 'Blade Biogel-Quarantine Plague Physician',
    'copper_hardhat_diver': 'Tethis 12-Bolt Copper Hard-Hat Salvage Diver',
    'cryo_vault_sleeper': 'Newly Thawed Cryo-Vault Stasis Sleeper',
    'tattered_stasis_survivor': 'Foil-Wrapped Tattered Stasis Survivor',
    'town_blacksmith': 'Scorched-Apron Town Blacksmith & Farrier',
    'butcher_tanner': 'Slaughterhouse Butcher & Lime-Pit Tanner',
    'guild_baker_brewer': 'Flour-Dusted Guild Baker & Malt Brewer',
    'tavern_innkeeper': 'Caravanserai Publican & Tavern Innkeeper',
    'harbour_stevedore': 'Quayside Bale-Hook Harbour Stevedore',
    'town_chirurgeon': 'Civic Barber-Chirurgeon & Apothecary',
    'ossuary_undertaker': 'Catacomb Ossuary Undertaker & Sexton',
}

HZM_CUSTOM_MOTIFS = {
    'hzm_faraday_grid',
    'hzm_acid_tar_seam',
    'hzm_cryo_rib',
    'hzm_mylar_crinkle',
    'hzm_butcher_splatter',
    'hzm_tapster_stripe',
    'hzm_forge_apron',
    'hzm_flour_apron',
    'hzm_chirurgeon_apron',
    'hzm_sexton_stole',
}


def _hzm_motif(style, w, h, fg, bg, aspect=1.0):
    H = max(int(h), 1)
    W = max(int(w), 1)
    img = np.empty((H, W, 3), dtype=np.float64)
    img[:] = bg
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / W
    v = (yy + 0.5) / H

    if style == 'hzm_faraday_grid':
        gu = np.abs(((u * 16.0) % 1.0) - 0.5) < 0.08
        gv = np.abs(((v * 16.0) % 1.0) - 0.5) < 0.08
        warn = (v > 0.82) & (v < 0.92) & (((u * 10.0 + v * 6.0) % 1.0) < 0.5)
        img[gu | gv] = fg
        img[warn] = C['hzm_rad_amber']
        return np.clip(img, 0.0, 1.0)

    if style == 'hzm_acid_tar_seam':
        seam_u = (np.abs(u - 0.25) < 0.022) | (np.abs(u - 0.50) < 0.022) | (np.abs(u - 0.75) < 0.022)
        seam_v = np.abs(v - 0.55) < 0.020
        sheen = 0.88 + 0.14 * np.cos(u * 2.0 * math.pi * 6.0)
        img[:] = np.asarray(bg)[None, None, :] * sheen[:, :, None]
        img[seam_u | seam_v] = fg
        return np.clip(img, 0.0, 1.0)

    if style == 'hzm_cryo_rib':
        rib = np.abs(((v * 18.0) % 1.0) - 0.5) < 0.14
        pipe = (np.abs(u - 0.18) < 0.016) | (np.abs(u - 0.82) < 0.016)
        img[rib] = 0.82 * np.asarray(bg) + 0.18 * np.asarray(C['slate'])
        img[pipe] = fg
        return np.clip(img, 0.0, 1.0)

    if style == 'hzm_mylar_crinkle':
        f1 = np.sin(u * 31.0 + v * 19.0) * np.cos(u * 17.0 - v * 27.0)
        spec = f1 > 0.38
        fold = np.abs(f1) < 0.07
        img[:] = np.asarray(bg)[None, None, :]
        img[spec] = fg
        img[fold] = 0.65 * np.asarray(bg)
        return np.clip(img, 0.0, 1.0)

    if style == 'hzm_forge_apron':
        # Heavy scorched foundry pigskin leather front apron with brass rivets & clinker-soot lower hem
        scorch = np.clip((v - 0.45) / 0.55, 0.0, 1.0)
        img[:] = (1.0 - 0.55 * scorch[:, :, None]) * np.asarray(fg)[None, None, :] + (0.55 * scorch[:, :, None]) * np.asarray(C['hzm_ember_soot'])[None, None, :]
        edge = (u < 0.045) | (u > 0.955) | (v > 0.93)
        rivet = ((u < 0.08) | (u > 0.92)) & (np.abs(((v * 12.0) % 1.0) - 0.5) < 0.14)
        pocket = (v > 0.42) & (v < 0.64) & (u > 0.24) & (u < 0.76) & ((np.abs(v - 0.42) < 0.025) | (np.abs(u - 0.24) < 0.03) | (np.abs(u - 0.76) < 0.03))
        img[edge | pocket] = C['hzm_ember_soot']
        img[rivet] = C['hzm_bellows_brass']
        return np.clip(img, 0.0, 1.0)

    if style == 'hzm_butcher_splatter':
        # Heavy oiled leather apron with oxblood work-stains & slaked hide-pit lime hem
        img[:] = np.asarray(bg)[None, None, :]
        blot = (np.sin(u * 13.0 + v * 9.0) + 0.6 * np.cos(u * 23.0 - v * 15.0)) > 0.38
        lime = (v > 0.72) & ((np.cos(u * 19.0 + v * 11.0)) > 0.10)
        edge = (u < 0.04) | (u > 0.96)
        img[blot] = fg
        img[lime] = C['hzm_tanner_lime']
        img[edge] = C['hzm_butcher_ox']
        return np.clip(img, 0.0, 1.0)

    if style == 'hzm_flour_apron':
        # Sieved wheat-flour dusted white baker's wrap apron with malt-brown hem & flour hand-wipe
        dust = 0.90 + 0.10 * np.cos(u * 17.0 + v * 13.0)
        img[:] = np.asarray(fg)[None, None, :] * dust[:, :, None]
        trim = (u < 0.035) | (u > 0.965) | ((v > 0.88) & (v < 0.93))
        img[trim] = bg
        return np.clip(img, 0.0, 1.0)

    if style == 'hzm_tapster_stripe':
        # Crisp vertical woven caravanserai tapster ticking stripes over cream linen apron
        img[:] = np.asarray(bg)[None, None, :]
        tick = ((u * 18.0) % 1.0) < 0.24
        hem = (v > 0.88) | (u < 0.035) | (u > 0.965)
        img[tick | hem] = fg
        return np.clip(img, 0.0, 1.0)

    if style == 'hzm_chirurgeon_apron':
        # Boiled ivory surgical linen apron with clinical green border & carbolic cordon stripe
        img[:] = np.asarray(fg)[None, None, :]
        border = (u < 0.045) | (u > 0.955)
        cordon = (v > 0.86) & (v < 0.91)
        cross_v = (v > 0.20) & (v < 0.34) & (np.abs(u - 0.5) < 0.045)
        cross_h = (np.abs(v - 0.27) < 0.025) & (np.abs(u - 0.5) < 0.11)
        img[border] = bg
        img[cordon | cross_v | cross_h] = C['hzm_quarantine_red']
        return np.clip(img, 0.0, 1.0)

    if style == 'hzm_sexton_stole':
        # Solemn liturgical violet & bone-piped ossuary sexton stole panel down cassock front
        img[:] = np.asarray(bg)[None, None, :]
        stole_l = (u > 0.18) & (u < 0.36)
        stole_r = (u > 0.64) & (u < 0.82)
        piping = (np.abs(u - 0.18) < 0.022) | (np.abs(u - 0.36) < 0.022) | (np.abs(u - 0.64) < 0.022) | (np.abs(u - 0.82) < 0.022)
        fringe = (stole_l | stole_r) & (v > 0.90) & (((u * 36.0) % 1.0) < 0.5)
        img[stole_l | stole_r] = fg
        img[piping | fringe] = C['bone']
        return np.clip(img, 0.0, 1.0)

    return np.clip(img, 0.0, 1.0)


@contextmanager
def _hzm_motif_ctx():
    orig = paint_mod.motif
    added = []
    for k, val in HZM_COLORS.items():
        if k not in C:
            C[k] = val
            added.append(k)

    def _patched(style, w, h, fg, bg, aspect=1.0):
        base = style.split(':')[0] if isinstance(style, str) else ''
        if base in HZM_CUSTOM_MOTIFS:
            return _hzm_motif(base, w, h, fg, bg, aspect=aspect)
        return orig(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _patched
    try:
        yield
    finally:
        paint_mod.motif = orig
        for k in added:
            C.pop(k, None)


def _hzm_assemble(gid, label, slot, parts, covers_hair=False, covers_face=False,
                  open_torso=False, legged=False, full_head_hide=False):
    ent = assemble_garment(
        gid, label, slot, 'hazmat_and_trades', parts,
        covers_hair=covers_hair, covers_face=covers_face,
        open_torso=open_torso, legged=legged,
    )
    ent['made_by'] = 'garments'
    if covers_face:
        ent['covers_face'] = True
        if full_head_hide:
            ent['hide_parts'] = list(FULL_HEAD_HIDE_PARTS)
    if slot == 'torso' and open_torso:
        ent['open_torso'] = True
        if 'hide_parts' in ent:
            hp = [x for x in ent['hide_parts'] if x != 'Human.nipple']
            if hp:
                ent['hide_parts'] = hp
            else:
                ent.pop('hide_parts', None)
    return ent


# ===========================================================================================================
# LAYER-SAFE GEOMETRY PRIMITIVES (ZERO BLEED, ZERO BALD OCCIPUTS, ZERO SUNKEN PACKS)
# ===========================================================================================================
def _nearest_pt(pts_flat, target):
    t = np.asarray(target, dtype=np.float64)
    idx = int(np.argmin(np.linalg.norm(pts_flat - t, axis=1)))
    return pts_flat[idx].copy()


def _snap_to_part(host_part, target_pt, push=0.003):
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
    return p + nrm * float(push), nrm


def _dense_surface_pts(host_parts):
    """Build dense subdivided vertex + edge + interior sample cloud across host `Part` grids."""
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
    """Dense subdivided bare-body trunk surface points for waist/trouser clearance."""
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


def _hzm_sleeves(gid, paint, end='wrist', ease=0.016, ease_end=0.0075, rows=14, n=28, rmax=0.135):
    """28-col tapered sleeves (`ease=0.016 -> ease_end=0.0075`) terminating cleanly inside gloves/cuffs."""
    out = []
    for s in (L, R):
        a, e, h = J(s + 'Arm'), J(s + 'ForeArm'), J(s + 'Hand')
        if end == 'cap':
            path = [a, a + (e - a) * 0.36]
            ee = 0.013
            r_use = 7
        elif end == 'elbow':
            path = [a, a + (e - a) * 0.88]
            ee = 0.011
            r_use = 10
        elif end == 'asymmetric_survivor':
            if s == L:
                path = [a, e, e + (h - e) * 0.84]
                ee = ease_end
                r_use = rows
            else:
                path = [a, a + (e - a) * 0.72]
                ee = 0.011
                r_use = 9
        else:
            path = [a, e, e + (h - e) * 0.84]
            ee = ease_end
            r_use = rows
        out.append(limb_tube(
            f'{gid}_slv_{s[0]}', None, None, ease, paint, n=n, rows=r_use,
            ease_end=ee, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=rmax, role='sleeve', side=s[0],
        ))
    return out


def _proud_shawl(name, width, paint, host_parts, drop=0.095, clearance=0.0102):
    """52-col proud diving corselet / storm-flap / quarantine pelerine / porter yoke (`468 < 510` verts,
    `role='band'`, clamped medial to `abs(J('LeftArm')[0]) - 0.006`, `+10.2 mm` proud, `.no_conform=True`)."""
    sh = collar_disc(name, min(float(width), 0.125), paint, drop=min(float(drop), 0.105),
                     rows=9, n=52, scallop=0.015, ease=0.022)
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


def _proud_chest_bib(name, z_bot, z_top, width, paint, host_parts, clearance=0.0100):
    """25-col sculpted upper-chest trade bib / waistcoat plastron / liturgical stole bib seated `+10.0 mm` proud
    of `host_parts` strictly above the waist belt (`z_bot >= WAIST + 0.028`, `role='band'`, `.no_conform=True`)."""
    rows_b, cols_b = 11, 25
    zs = np.linspace(float(z_top), float(z_bot), rows_b)
    hw = 0.5 * min(float(width), 0.20)
    xs = np.linspace(-hw, hw, cols_b)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[(surf[:, 1] < 0.01) & (np.abs(surf[:, 0]) <= hw + 0.045)]

    Q = np.zeros((rows_b, cols_b, 3), dtype=np.float64)
    for r_i, pz in enumerate(zs):
        c2 = spine_at(min(pz, core.TOP))[:2]
        bolster = 0.0020 * math.sin(math.pi * r_i / max(rows_b - 1, 1))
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


def _proud_crossed_sash(name, paint, host_parts, width=0.062, clearance=0.0108):
    """64-col proud diagonal rebreather hose / antitoxin bandolier / thermal-foil sash (`role='band'`,
    clamped medial to acromion, `+10.8 mm` proud, `.no_conform=True`)."""
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J('LeftArm')[0])) + 0.042]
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


def _proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0095, extra_kilt_ease=0.018):
    """52-col proud tool/weight belt (`+9.5 mm` proud over trunk & tucked trousers, `role='band'`, `.no_conform=True`)."""
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
    b_pt = torso_tube(name, z0, z1, 0.035, paint, n=52, rows=7, hull_from=z0, role='band')
    chunks = []
    if host_parts:
        hp_pts = _dense_surface_pts(host_parts)
        if hp_pts is not None:
            chunks.append(hp_pts)
    if extra_kilt_ease > 0.0:
        bt = _bare_trunk_surface_pts().copy()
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


def _conform_front_ornament(part, host_parts, clearance=0.0030):
    """Seat chest gauge/dosimeter/lead-weight flush-proud (`+3..5 mm` min 3D gap, `<= 10.5 mm` Gate 2 & `<= 18 mm` core.py)
    while keeping its outer face cleanly proud of `host_parts`."""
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
        rx = max(0.016, 0.5 * float(P_fl[:, 0].max() - P_fl[:, 0].min()))
        rz = max(0.016, 0.5 * float(P_fl[:, 2].max() - P_fl[:, 2].min()))
        near = surf[(np.abs(surf[:, 0] - xc) <= rx + 0.008) & (np.abs(surf[:, 2] - zc) <= rz + 0.008) & (surf[:, 1] < 0.02)]
        if len(near):
            v_back = float(((P_fl[:, :2] - c2[None, :]) @ u_dir).min())
            h_front = float(((near[:, :2] - c2[None, :]) @ u_dir).max())
            shift = (h_front + clearance) - v_back
            part.P[..., 0] += u_dir[0] * shift
            part.P[..., 1] += u_dir[1] * shift
        d_min = float(cKDTree(surf).query(part.P.reshape(-1, 3))[0].min())
        if d_min > 0.0065:
            pull = d_min - 0.0045
            part.P[..., 0] -= u_dir[0] * pull
            part.P[..., 1] -= u_dir[1] * pull
    part.no_conform = True
    return part


def _push_arm_out(part, side, dr=0.011):
    """Push diving shoulder cops radially outward from `Arm -> ForeArm` axis so sleeves never bleed through."""
    a, e = J(side + 'Arm'), J(side + 'ForeArm')
    ax = e - a
    ax_u = ax / max(float(np.linalg.norm(ax)), 1e-6)
    x_lim = abs(float(a[0])) - 0.014
    P_new = part.P.copy()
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
    part.P = P_new
    return part


def _hzm_sealed_gloves(gid, cuff_paint, hand_paint, finger_paint=None, f0=0.48, ease=0.0155, knuckle_paint=None):
    """28-col matched-skinning sealed hazmat/forge gauntlets (`+7.2..8.5 mm` proud over 7.5 mm tapered sleeves,
    `< 17.5 mm` off bare forearm skin, `0 px` `SLEEVE_IN_GLOVE`)."""
    raw = list(full_gloves(gid, cuff_paint, hand_paint, finger_paint=finger_paint,
                           f0=f0, ease=ease, knuckle_paint=knuckle_paint))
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
                    c28.P[r_i] = ctr + d * ((nrm + 0.0070) / np.maximum(nrm, 1e-6))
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


def _hzm_forearm_cuffs(gid, paint, f0=0.56, f1=0.97, ease=0.0152):
    """28-col matched-skinning forearm bracers / wrist-seals / publican sleeve-garters (`+7.2 mm` proud over
    tapered wrist sleeves, `< 17.5 mm` off bare skin, sealed distal rim so inner sleeves never poke out)."""
    pts = []
    for side, tag in ((L, 'L'), (R, 'R')):
        c28 = sleeve(f'{gid}_{tag}', side, paint, f0=f0, f1=f1, ease=ease, flare=0.003, rows=8, n=28)
        c28.role = 'cuff'
        c28.side = side[0]
        R_c = c28.P.shape[0]
        for r_i in range(R_c):
            ctr = c28.P[r_i].mean(axis=0)
            d = c28.P[r_i] - ctr
            nrm = np.linalg.norm(d, axis=1, keepdims=True)
            if r_i == R_c - 1:
                c28.P[r_i] = ctr + d * 0.64
            elif r_i == 0:
                c28.P[r_i] = ctr + d * ((nrm + 0.0072) / np.maximum(nrm, 1e-6))
            else:
                c28.P[r_i] = ctr + d * ((nrm + 0.0066) / np.maximum(nrm, 1e-6))
        pts.append(c28)
    return pts


def _hzm_trousers(gid, paint, ease=0.011, ease_end=0.0075, bag=0.004, cuff=None):
    """Tailored hazmat/trade trousers reaching `z_top = WAIST + 0.022` and tapered at ankle (`ease_end=0.0075`)."""
    cuff_use = (core.ANKLE + 0.028) if cuff is None else cuff
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cuff_use, bag=bag, rows=15, n=24))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.022)
    return pts


# ===========================================================================================================
# HEADGEAR PRIMITIVES (OCCIPITAL SKULLCAPS `f_low = -0.09` & ENCLOSED HAZMAT/DIVING/PLAGUE HELMS)
# ===========================================================================================================
def _skullcap_crown(name, paint, f_brow=0.62, f_low=-0.09, high=1.14, ease=0.019,
                    rows=15, n=38, bulge=0.0, peak_back=0.0):
    """Watertight occipital-covering cap/helm/coif dome sweeping down to `f_low <= -0.09` on the rear skull
    (`0 px` `REAR_SCALP_BALD`) while keeping front brow `>= max(f_eyes + 0.095, 0.62)` (`Gate 2E` clean)."""
    a, b, up, bk, left, f_nose, f_eyes, _, _, _ = head_landmarks_exact()
    H = float(np.linalg.norm(b - a))
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.095, 0.62)
    high_use = max(float(high), 1.13)
    ease_use = max(float(ease), 0.018)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    f_rim = np.full(n, float(f_low), dtype=np.float64)
    half_span = 0.54 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = f_low + (f_brow_use - f_low) * (w ** 0.78)
    c_eq = a + (b - a) * 0.58
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        h_eq = first_hit(c_eq, d)
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.095) + ease_use
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u = i / float(max(rows - 1, 1))
        crown_swell = float(bulge) * (math.sin(math.pi * min(1.0, max(0.0, (u - 0.16) / 0.74))) ** 0.85)
        pk_shift = bk * (float(peak_back) * (u ** 1.6))
        for j, d in enumerate(ds):
            f_ij = float(f_rim[j]) + (high_use - float(f_rim[j])) * u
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
            Q[i, j] = c_pos + d * r_ij + pk_shift
    apex = b + up * max(0.028, (high_use - 1.0) * H + ease_use * 0.6) + bk * float(peak_back)
    Q[-1] = apex + (Q[-1] - apex) * 0.04
    return Part(name, Q, True, ['body'] * rows, paint, rigid_joint='Head')


def _sealed_hazmat_head(gid, dome_paint, face_paint, rim_paint, mode='rebreather'):
    """Full-enclosure hazmat/plague/diving helmet (`f_low = -0.10`, `covers_hair=True`, `covers_face=True`)."""
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    fwd = -bk
    ease_d = 0.022 if mode == 'diver' else 0.019
    high_d = 1.15 if mode == 'diver' else 1.13
    bowl = _skullcap_crown(f'{gid}_cowl', dome_paint, f_brow=0.62, f_low=-0.10, high=high_d, ease=ease_d)
    face = sculpted_faceplate(f'{gid}_mask', face_paint, f_top=0.74, f_bot=-0.09, ease=ease_d - 0.002,
                              brow_relief=0.012, nose_relief=0.018, chin_relief=0.011)
    parts = [bowl, face]
    fp_flat = face.P.reshape(-1, 3)
    bw_flat = bowl.P.reshape(-1, 3)
    void_p = P('hzm_lens_void', 0.02, [B('top', 0.0, 0.02, 'solid', 'brass')], fabric='metal.iron')

    b_l = _nearest_pt(fp_flat, a + (b - a) * f_brow + left * 0.058 + fwd * 0.10)
    b_m = _nearest_pt(fp_flat, a + (b - a) * (f_brow + 0.01) + fwd * 0.115)
    b_r = _nearest_pt(fp_flat, a + (b - a) * f_brow - left * 0.058 + fwd * 0.10)
    parts.append(tube(f'{gid}_brow_bar', [b_r + fwd * 0.0040, b_m + fwd * 0.0045, b_l + fwd * 0.0040],
                      0.0055, rim_paint, n=8, rigid_joint='Head'))

    n_top = _nearest_pt(fp_flat, a + (b - a) * f_brow + fwd * 0.115)
    n_mid = _nearest_pt(fp_flat, a + (b - a) * f_nose + fwd * 0.125)
    parts.append(tube(f'{gid}_nasal_bar', [n_top + fwd * 0.0040, n_mid + fwd * 0.0045],
                      0.0052, rim_paint, n=8, rigid_joint='Head'))

    if mode == 'diver':
        p_vp = _nearest_pt(fp_flat, a + (b - a) * f_eyes + fwd * 0.12)
        parts.append(rosette(f'{gid}_front_porthole', p_vp + fwd * 0.0045, fwd, left, 0.044,
                             void_p, n=14, thick=0.012, rigid_joint='Head'))
        for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
            p_sp = _nearest_pt(bw_flat, a + (b - a) * f_eyes + left * (sgn * 0.095))
            parts.append(rosette(f'{gid}_side_port_{tag}', p_sp + left * (sgn * 0.0038), left * sgn, fwd, 0.030,
                                 rim_paint, n=12, thick=0.010, rigid_joint='Head'))
    else:
        for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
            p_eye = _nearest_pt(fp_flat, a + (b - a) * f_eyes + left * (sgn * x_eye) + fwd * 0.11)
            parts.append(rosette(f'{gid}_goggle_{tag}', p_eye + fwd * 0.0042, fwd, left, 0.022,
                                 void_p, n=12, thick=0.010, rigid_joint='Head'))

    p_snout = _nearest_pt(fp_flat, a + (b - a) * (f_nose - 0.10) + fwd * 0.12)
    if mode == 'plague':
        parts.append(brim(f'{gid}_wax_brim', 0.65, 0.090, dome_paint, ease=ease_d - 0.003, rows=5, n=40, droop=0.014))
        parts.append(horn(f'{gid}_herb_beak',
                          [p_snout - fwd * 0.004,
                           p_snout + fwd * 0.060 - up * 0.014,
                           p_snout + fwd * 0.106 - up * 0.040],
                          0.028, 0.006, face_paint, n=12, rows=7, rigid_joint='Head'))
    elif mode == 'rebreather':
        parts.append(horn(f'{gid}_bellows_snout', [p_snout - fwd * 0.004, p_snout + fwd * 0.048 - up * 0.020],
                          0.024, 0.018, rim_paint, n=12, rows=6, rigid_joint='Head'))
    elif mode == 'rad':
        for sgn, tag in ((-1.0, 'R'), (1.0, 'L')):
            p_chk = _nearest_pt(fp_flat, a + (b - a) * 0.18 + left * (sgn * 0.048) + fwd * 0.09)
            parts.append(horn(f'{gid}_filter_{tag}',
                              [p_chk - fwd * 0.003, p_chk + fwd * 0.032 + left * (sgn * 0.020) - up * 0.015],
                              0.020, 0.022, rim_paint, n=10, rows=5, rigid_joint='Head'))
    elif mode == 'acid':
        parts.append(horn(f'{gid}_lime_scrubber', [p_snout - fwd * 0.004, p_snout + fwd * 0.050 - up * 0.024],
                          0.026, 0.024, rim_paint, n=12, rows=6, rigid_joint='Head'))
    return parts


# ===========================================================================================================
# TWO-SURFACE 3D `_dorsal_pad` SADDLE (`+12 mm` INNER BARE-SKIN ANCHOR, `+53 mm` PROUD OUTER MOUNT)
# ===========================================================================================================
def _mark_rigid_dorsal(parts):
    """Lock all `slot='back'` parts (`no_conform=True`, `role='drape'`) so `Rule D_back` never pulls them inward."""
    for pt in parts:
        if pt is not None:
            pt.no_conform = True
            pt.role = 'drape'
    return parts


def _dorsal_pad(gid, pad_paint, z_off=-0.012, pad_size=(0.19, 0.040, 0.22), host_torso=None):
    """Two-surface 3D contoured `Spine2` dorsal saddle cushion (`Runbook §1.2`):
    - Inner (anterior) face sits at `+12.0 mm` off bare back skin (`<= 18.0 mm` standalone bare-body check!).
    - Outer (posterior) mounting face sits at `>= +53.0 mm` off bare back AND `>= +12.0 mm` proud behind
      the paired `host_torso` dorsal wall (`0 px` `COAT_THROUGH_BACK`).
    - Zero anterior `pack_straps`, `out=BACK_DIR`, `role='drape'`, `.no_conform=True`."""
    zc = core.CHEST + float(z_off)
    c_sp = spine_at(zc)
    p_bare_c = surface_out(c_sp, BACK_DIR, 0.012, bvh=core.BVH_T)
    xc = float(p_bare_c[0])
    hw = 0.5 * float(pad_size[0])
    hh = 0.5 * float(pad_size[2])

    bare_back = core.CO[
        (core.CO[:, 1] > 0.02)
        & (np.abs(core.CO[:, 0] - xc) <= hw + 0.035)
        & (np.abs(core.CO[:, 2] - zc) <= hh + 0.035)
    ]

    def _bare_y(qx, qz):
        if len(bare_back):
            nb = bare_back[(np.abs(bare_back[:, 0] - qx) <= 0.028) & (np.abs(bare_back[:, 2] - qz) <= 0.028)]
            if len(nb):
                return float(np.percentile(nb[:, 1], 92)) + 0.012
            return float(np.percentile(bare_back[:, 1], 80)) + 0.012
        return float(p_bare_c[1])

    max_bare_y = float(np.percentile(bare_back[:, 1], 95)) if len(bare_back) else (float(p_bare_c[1]) - 0.012)
    y_pad_out = max_bare_y + 0.055

    if host_torso is not None:
        t_surf = _dense_surface_pts(host_torso)
        if t_surf is not None and len(t_surf):
            tm = (
                (t_surf[:, 1] > 0.025)
                & (np.abs(t_surf[:, 0] - xc) <= hw + 0.045)
                & (t_surf[:, 2] >= zc - hh - 0.045)
                & (t_surf[:, 2] <= zc + hh + 0.055)
            )
            if tm.any():
                y_pad_out = max(y_pad_out, float(t_surf[tm, 1].max()) + 0.016)

    rows_p, n_ring = 9, 20
    angs = np.linspace(0.0, 2.0 * math.pi, n_ring, endpoint=False)
    z_levels = [zc + hh * math.cos(math.pi * (0.06 + 0.88 * i / (rows_p - 1))) for i in range(rows_p)]
    r_scales = [math.sin(math.pi * (0.06 + 0.88 * i / (rows_p - 1))) for i in range(rows_p)]

    Q = np.zeros((rows_p, n_ring, 3), dtype=np.float64)
    for i, (rz, rs) in enumerate(zip(z_levels, r_scales)):
        for j, an in enumerate(angs):
            px = xc + math.cos(an) * hw * rs
            s_a = math.sin(an)  # -1 = inner bare-back anchor face, +1 = outer pack-mounting face
            y_in = _bare_y(px, rz)
            y_span = max(0.022, y_pad_out - y_in)
            if s_a >= 0.20:
                py = y_pad_out - 0.0025 * (1.0 - s_a)
            else:
                u_y = (s_a + 1.0) / 1.20
                py = y_in + (y_pad_out - 0.0020 - y_in) * (u_y ** 0.85)
            Q[i, j] = [px, py, rz]

    pad = Part(f'{gid}_dpad', Q, True, ['body'] * rows_p, pad_paint, rigid_joint='Spine2', role='drape')
    pad.no_conform = True
    return pad, np.array([xc, y_pad_out, zc], dtype=np.float64)


def _seat_blob_on_pad(y_surf, depth_y, z_val, x_val=0.0, sink=0.003):
    """Return `blob(..., out=BACK_DIR)` center seated `sink` into `y_surf` (`inner = c_y - 0.125 * depth_y`)."""
    return np.array([float(x_val), float(y_surf) - float(sink) + 0.125 * float(depth_y), float(z_val)], dtype=np.float64)


def _seat_cyl_on_pad(y_surf, radius, p0_xz, p1_xz, sink=0.003):
    """Return `[p0, p1]` axis for a vertical/horizontal `horn()` cylinder seated `sink` into `y_surf`."""
    cy = float(y_surf) - float(sink) + float(radius)
    return [
        np.array([float(p0_xz[0]), cy, float(p0_xz[1])], dtype=np.float64),
        np.array([float(p1_xz[0]), cy, float(p1_xz[1])], dtype=np.float64),
    ]


# ===========================================================================================================
# SINGLE-WALL APRON-COAT, HAZMAT SMOCK & PRESSURIZED SUIT TORSO BUILDERS
# ===========================================================================================================
def _build_single_wall_torso(gid, trunk_paint, sleeve_paint, belt_paint, collar_paint=None,
                             long_coat=True, slv_end='wrist', ease=0.024, flare=0.085,
                             shawl_paint=None, shawl_w=0.120, shawl_drop=0.098,
                             bib_paint=None, bib_w=0.19,
                             sash_paint=None, sash_w=0.060,
                             pauldron_paint=None):
    """Unified layer-safe single-wall `slot='torso'` builder:
    - `long_coat=True`: `TOP - 0.004 .. KNEE - 0.045` (`< J('LeftLeg')[1]`) with live `cloth` chains so
      `core.py` sets `long: True` automatically (`0 px` `LEGS_THROUGH_COAT`, `0 px` `INNER_VEST_BLEED`).
    - `long_coat=False`: `TOP - 0.004 .. WAIST - 0.062` (`>= 8.4 cm` overlap over `WAIST + 0.022` trousers,
      `0 px` `TRUNK_SKIN_WAIST_GAP`)."""
    if long_coat:
        trunk = torso_tube(
            f'{gid}_coat', core.KNEE - 0.045, core.TOP - 0.004, ease=ease,
            paint=trunk_paint, n=48, hang_from=core.WAIST - 0.020, flare=flare, rows=21,
        )
    else:
        trunk = torso_tube(
            f'{gid}_suit', core.WAIST - 0.062, core.TOP - 0.004, ease=ease,
            paint=trunk_paint, n=46, rows=15,
        )

    slvs = _hzm_sleeves(gid, sleeve_paint, end=slv_end)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    parts = [trunk, stand_collar(f'{gid}_col', collar_paint or trunk_paint, high=0.032), *slvs]
    host_stack = [trunk]

    if shawl_paint is not None:
        sh = _proud_shawl(f'{gid}_yoke', shawl_w, shawl_paint, host_stack, drop=shawl_drop, clearance=0.0102)
        parts.append(sh)
        host_stack.append(sh)

    if bib_paint is not None:
        bib = _proud_chest_bib(f'{gid}_bib', core.WAIST + 0.028, core.TOP - 0.078, bib_w,
                               bib_paint, host_stack, clearance=0.0100)
        parts.append(bib)
        host_stack.append(bib)

    if sash_paint is not None:
        cs = _proud_crossed_sash(f'{gid}_bandolier', sash_paint, host_stack, width=sash_w, clearance=0.0108)
        parts.append(cs)
        host_stack.append(cs)

    if pauldron_paint is not None:
        for s_arm in (L, R):
            for pp in articulated_pauldron(gid, s_arm, pauldron_paint, trim_paint=belt_paint,
                                           lames=2, haute_piece=False, ease=0.022):
                parts.append(_push_arm_out(pp, s_arm, dr=0.011))

    if belt_paint is not None:
        blt = _proud_belt(f'{gid}_belt', core.WAIST - 0.048, core.WAIST + 0.026,
                          belt_paint, host_stack, clearance=0.0095,
                          extra_kilt_ease=(0.0 if long_coat else 0.018))
        parts.append(blt)

    return parts, trunk, host_stack


# ===========================================================================================================
# 14 HAZMAT, DIVER, CRYO & CIVIC TRADE TIERS (`hzm_{s}_*`)
# ===========================================================================================================
def _build_hazmat_and_trades_tiers(sex):
    entries = []
    a, b, up, bk, left = head_frame()
    fwd = -bk

    brass_p = P('hzm_bellows_brass', 0.03, fabric='metal.bronze')
    iron_p = P('iron', 0.04, fabric='metal.iron')

    # -------------------------------------------------------------------------------------------------------
    # 1. hypobaric_pass_rebreather — High-Pass Hypobaric Bellows-Rebreather Suit (`0.48–0.65 atm`)
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'hzm_{sex}_hypobaric_rebreather_helm'
    fur_cowl_p = P('saddle', 0.05, [B('bottom', 0.0, 0.04, 'solid', 'fur')], fabric='fur.caribou')
    rb_parts = _sealed_hazmat_head(gid_h, fur_cowl_p, P('leather', 0.05, fabric='leather.cuir_bouilli'),
                                   brass_p, mode='rebreather')
    entries.append(_hzm_assemble(
        gid_h, 'Fur-Lined Brass Bellows Hypobaric Rebreather Cowl', 'head',
        rb_parts, covers_hair=True, covers_face=True, full_head_hide=True,
    ))

    gid_t = f'hzm_{sex}_hypobaric_parka'
    pk_p = P('hzm_pass_ochre', 0.05, [
        B('bottom', 0.0, 0.05, 'solid', 'fur'),
    ], [PN(0.0, 1.0, 'diamond_quilt', 'saddle', 'hzm_pass_ochre', 0.16)], fabric='cloth.quilted.diamond')
    pk_parts, pk_trunk, pk_hosts = _build_single_wall_torso(
        gid_t, pk_p, pk_p, brass_p,
        collar_paint=P('fur', 0.06, fabric='fur.wolf'),
        long_coat=False, slv_end='wrist', ease=0.024,
        sash_paint=P('saddle', 0.05, [B('top', 0.0, 0.02, 'solid', 'hzm_bellows_brass')], fabric='leather.cuir_bouilli'),
        sash_w=0.052,
    )
    p_dial, n_dial = _snap_to_part(pk_trunk, chest_front(core.CHEST + 0.035, 0.024, x=-0.048), push=0.004)
    pk_gauge = rosette(f'{gid_t}_barometer_dial', p_dial, n_dial, left, 0.024, brass_p, n=12, thick=0.008)
    _conform_front_ornament(pk_gauge, pk_hosts, clearance=0.0098)
    pk_parts.append(pk_gauge)
    entries.append(_hzm_assemble(
        gid_t, 'Quilted High-Pass Parka & Aneroid Barometer Chest-Gauge', 'torso', pk_parts,
    ))

    gid_g = f'hzm_{sex}_hypobaric_gauntlets'
    entries.append(_hzm_assemble(
        gid_g, 'Fur-Cuffed Barometric Mountaineer Gauntlets', 'gloves',
        _hzm_sealed_gloves(gid_g, P('fur', 0.06, fabric='fur.wolf'),
                           P('saddle', 0.05, fabric='leather.buckskin'), knuckle_paint=brass_p),
    ))

    gid_l = f'hzm_{sex}_hypobaric_trousers'
    entries.append(_hzm_assemble(
        gid_l, 'Quilted Goose-Down High-Pass Thermal Breeches', 'legs',
        _hzm_trousers(gid_l, pk_p), legged=True,
    ))

    gid_f = f'hzm_{sex}_hypobaric_crampon_boots'
    entries.append(_hzm_assemble(
        gid_f, 'Brass-Crampon Insulated Pass Mukluks', 'feet',
        boots(gid_f, iron_p, P('saddle', 0.05, fabric='leather.cuir_bouilli'),
              top=0.42, ease_top=0.016, cuff_paint=P('fur', 0.06, fabric='fur.wolf')),
    ))

    gid_b = f'hzm_{sex}_hypobaric_bellows_pack'
    pad, p_out = _dorsal_pad(gid_b, pk_p, host_torso=pk_parts)
    cyl_l = horn(f'{gid_b}_o2_cyl_L',
                 _seat_cyl_on_pad(p_out[1], 0.035, (p_out[0] + 0.055, p_out[2] - 0.10), (p_out[0] + 0.055, p_out[2] + 0.11)),
                 0.036, 0.034, brass_p, n=12, rows=6, rigid_joint='Spine2')
    cyl_r = horn(f'{gid_b}_o2_cyl_R',
                 _seat_cyl_on_pad(p_out[1], 0.035, (p_out[0] - 0.055, p_out[2] - 0.10), (p_out[0] - 0.055, p_out[2] + 0.11)),
                 0.036, 0.034, brass_p, n=12, rows=6, rigid_joint='Spine2')
    entries.append(_hzm_assemble(
        gid_b, 'Twin Brass Chlorate-Candle & Bellows Rebreather Pack', 'back',
        _mark_rigid_dorsal([pad, cyl_l, cyl_r]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 2. valley_rad_delver — Ancient's Valley Faraday & Leaded-Glass Anomaly Delver
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'hzm_{sex}_rad_delver_hood'
    lead_p = P('hzm_lead_slate', 0.05, [
        B('bottom', 0.0, 0.05, 'solid', 'copper'),
    ], [PN(0.0, 1.0, 'hzm_faraday_grid', 'copper', 'hzm_lead_slate', 0.18)], fabric='cloth.lead.oiled')
    amber_p = P('hzm_rad_amber', 0.03, fabric='glass.moonglass.leaded')
    cop_p = P('copper', 0.03, fabric='metal.bronze')
    rd_parts = _sealed_hazmat_head(gid_h, lead_p, amber_p, cop_p, mode='rad')
    entries.append(_hzm_assemble(
        gid_h, 'Lead-Lined Faraday Hood & Leaded Moonglass Respirator', 'head',
        rd_parts, covers_hair=True, covers_face=True, full_head_hide=True,
    ))

    gid_t = f'hzm_{sex}_rad_faraday_smock'
    rd_t_parts, rd_trunk, rd_hosts = _build_single_wall_torso(
        gid_t, lead_p, lead_p, cop_p,
        collar_paint=cop_p,
        long_coat=True, slv_end='wrist', ease=0.025, flare=0.088,
        shawl_paint=cop_p, shawl_w=0.120, shawl_drop=0.092,
    )
    p_dos, _ = _snap_to_part(rd_hosts, chest_front(core.CHEST + 0.03, 0.026, x=0.050), push=0.004)
    rd_dos = blob(f'{gid_t}_dosimeter', p_dos, (0.034, 0.016, 0.048),
                  P('hzm_dosimeter', 0.02, [B('top', 0.0, 0.02, 'solid', 'copper')], fabric='glass.moonglass.leaded'),
                  n=10, rows=5, out=FRONT)
    _conform_front_ornament(rd_dos, rd_hosts, clearance=0.0098)
    rd_t_parts.append(rd_dos)
    entries.append(_hzm_assemble(
        gid_t, 'Lead-Weave & Copper-Mesh Faraday Vault Delver Smock', 'torso', rd_t_parts,
    ))

    gid_g = f'hzm_{sex}_rad_lead_gloves'
    entries.append(_hzm_assemble(
        gid_g, 'Leaded Rubber & Copper-Mesh Vault Gauntlets', 'gloves',
        _hzm_sealed_gloves(gid_g, cop_p, P('hzm_lead_slate', 0.05, fabric='rubber.tyre')),
    ))

    gid_l = f'hzm_{sex}_rad_lead_trousers'
    entries.append(_hzm_assemble(
        gid_l, 'Oiled Lead-Cloth Anomaly Delver Trousers', 'legs',
        _hzm_trousers(gid_l, lead_p), legged=True,
    ))

    gid_f = f'hzm_{sex}_rad_vault_boots'
    entries.append(_hzm_assemble(
        gid_f, 'Copper-Grounded Vulcanized Lead Vault Boots', 'feet',
        boots(gid_f, P('hzm_tar_pitch', 0.06, fabric='rubber.tyre'),
              P('hzm_lead_slate', 0.05, [B('top', 0.0, 0.04, 'solid', 'hzm_rad_amber')], fabric='rubber.tyre'),
              top=0.42, ease_top=0.016),
    ))

    gid_b = f'hzm_{sex}_rad_geiger_pack'
    pad, p_out = _dorsal_pad(gid_b, lead_p, host_torso=rd_t_parts)
    gb_sz = (0.19, 0.070, 0.23)
    gbox = blob(f'{gid_b}_scrubber_case', _seat_blob_on_pad(p_out[1], gb_sz[1], p_out[2]), gb_sz,
                P('copper', 0.03, [B('top', 0.0, 0.04, 'solid', 'hzm_dosimeter')], fabric='metal.bronze'),
                n=14, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(_hzm_assemble(
        gid_b, 'Faraday Grounding-Coil & Phosphor Dosimeter Pack', 'back',
        _mark_rigid_dorsal([pad, gbox]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 3. fumarole_acid_suit — Boiling-Bay / Throne `pH 2.5` Acid-Fumarole Oilskin Suit
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'hzm_{sex}_acid_fumarole_hood'
    acid_p = P('hzm_acid_sulphur', 0.05, [
        B('bottom', 0.0, 0.06, 'solid', 'hzm_tar_pitch'),
    ], [PN(0.0, 1.0, 'hzm_acid_tar_seam', 'hzm_tar_pitch', 'hzm_acid_sulphur', 0.22)],
       fabric='cloth.oilskin.tarred_seams')
    pitch_p = P('hzm_tar_pitch', 0.05, fabric='rubber.tyre')
    ac_parts = _sealed_hazmat_head(gid_h, acid_p, acid_p, pitch_p, mode='acid')
    entries.append(_hzm_assemble(
        gid_h, 'Tar-Seamed Sulfur Oilskin Acid-Fumarole Respirator Hood', 'head',
        ac_parts, covers_hair=True, covers_face=True, full_head_hide=True,
    ))

    gid_t = f'hzm_{sex}_acid_oilskin_coat'
    ac_storm_p = P('hzm_acid_sulphur', 0.05, [B('bottom', 0.0, 0.04, 'solid', 'hzm_tar_pitch')],
                   fabric='cloth.oilskin.tarred_seams')
    ac_t_parts, _, _ = _build_single_wall_torso(
        gid_t, acid_p, acid_p, pitch_p,
        collar_paint=pitch_p,
        long_coat=True, slv_end='wrist', ease=0.025, flare=0.090,
        shawl_paint=ac_storm_p, shawl_w=0.124, shawl_drop=0.100,
    )
    entries.append(_hzm_assemble(
        gid_t, 'Vulcanized pH-2.5 Acid-Proof Tarred-Seam Oilskin Coat', 'torso', ac_t_parts,
    ))

    gid_g = f'hzm_{sex}_acid_rubber_gloves'
    entries.append(_hzm_assemble(
        gid_g, 'Vulcanized Coal-Tar Acid-Handling Gauntlets', 'gloves',
        _hzm_sealed_gloves(gid_g, acid_p, pitch_p),
    ))

    gid_l = f'hzm_{sex}_acid_oilskin_waders'
    entries.append(_hzm_assemble(
        gid_l, 'Tar-Pitched Acid-Marsh Oilskin Wader Trousers', 'legs',
        _hzm_trousers(gid_l, acid_p), legged=True,
    ))

    gid_f = f'hzm_{sex}_acid_wader_boots'
    entries.append(_hzm_assemble(
        gid_f, 'Pitch-Sealed Sulfur-Vent Rubber Wader Boots', 'feet',
        boots(gid_f, pitch_p, pitch_p, top=0.44, ease_top=0.016, cuff_paint=acid_p),
    ))

    gid_b = f'hzm_{sex}_acid_lime_scrubber'
    pad, p_out = _dorsal_pad(gid_b, pitch_p, host_torso=ac_t_parts)
    vat = horn(f'{gid_b}_lime_tank',
               _seat_cyl_on_pad(p_out[1], 0.058, (p_out[0], p_out[2] - 0.11), (p_out[0], p_out[2] + 0.12)),
               0.060, 0.056,
               P('hzm_tanner_lime', 0.05, [B('top', 0.0, 0.04, 'solid', 'hzm_tar_pitch'),
                                           B('bottom', 0.0, 0.04, 'solid', 'hzm_acid_sulphur')],
                 fabric='metal.tin.patchwork'),
               n=14, rows=7, rigid_joint='Spine2')
    entries.append(_hzm_assemble(
        gid_b, 'Slaked-Lime Alkaline Mist-Neutralizer Tank', 'back',
        _mark_rigid_dorsal([pad, vat]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 4. blade_plague_doctor — `Blade` Biogel-Quarantine Beaked Plague-Physician
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'hzm_{sex}_plague_beak_hat'
    plg_wax = P('hzm_plague_wax', 0.04, [B('bottom', 0.0, 0.04, 'solid', 'hzm_quarantine_red')],
                fabric='leather.polished')
    plg_beak = P('hzm_plague_bone', 0.04, [B('top', 0.0, 0.03, 'solid', 'brass')], fabric='leather.cuir_bouilli')
    pl_parts = _sealed_hazmat_head(gid_h, plg_wax, plg_beak, brass_p, mode='plague')
    entries.append(_hzm_assemble(
        gid_h, 'Blade Quarantine Waxed Hat & Herb-Stuffed Plague Beak', 'head',
        pl_parts, covers_hair=True, covers_face=True, full_head_hide=True,
    ))

    gid_t = f'hzm_{sex}_plague_waxed_greatcoat'
    pl_sash_p = P('hzm_quarantine_red', 0.04, [
        B('top', 0.0, 0.02, 'beads', 'brass', 'hzm_quarantine_red', 0.03),
    ], fabric='leather.polished')
    pl_t_parts, _, _ = _build_single_wall_torso(
        gid_t, plg_wax, plg_wax, brass_p,
        collar_paint=plg_wax,
        long_coat=True, slv_end='wrist', ease=0.025, flare=0.092,
        shawl_paint=plg_wax, shawl_w=0.122, shawl_drop=0.098,
        sash_paint=pl_sash_p, sash_w=0.058,
    )
    entries.append(_hzm_assemble(
        gid_t, 'Carbolic-Waxed Quarantine Greatcoat & Antitoxin Bandolier', 'torso', pl_t_parts,
    ))

    gid_g = f'hzm_{sex}_plague_wax_gauntlets'
    entries.append(_hzm_assemble(
        gid_g, 'Carbolic-Sealed Waxed Leather Quarantine Gauntlets', 'gloves',
        _hzm_sealed_gloves(gid_g, P('hzm_quarantine_red', 0.04, fabric='leather.polished'), plg_wax),
    ))

    gid_l = f'hzm_{sex}_plague_wax_breeches'
    entries.append(_hzm_assemble(
        gid_l, 'Waxed Sable Quarantine Breeches', 'legs',
        _hzm_trousers(gid_l, plg_wax), legged=True,
    ))

    gid_f = f'hzm_{sex}_plague_buckle_boots'
    entries.append(_hzm_assemble(
        gid_f, 'Brass-Buckled Quarantine Ward Boots', 'feet',
        boots(gid_f, P('soot', 0.08), plg_wax, top=0.42, ease_top=0.016, wraps=2, wrap_paint=brass_p),
    ))

    gid_b = f'hzm_{sex}_plague_censer_rig'
    pad, p_out = _dorsal_pad(gid_b, plg_wax, host_torso=pl_t_parts)
    censer = horn(f'{gid_b}_fumigator',
                  _seat_cyl_on_pad(p_out[1], 0.050, (p_out[0], p_out[2] - 0.11), (p_out[0], p_out[2] + 0.12)),
                  0.054, 0.048,
                  P('hzm_bellows_brass', 0.03, [B('top', 0.0, 0.04, 'solid', 'hzm_quarantine_red')], fabric='metal.bronze'),
                  n=14, rows=7, rigid_joint='Spine2')
    entries.append(_hzm_assemble(
        gid_b, 'Perforated Brass Fumigation Censer & Carbolic Tank', 'back',
        _mark_rigid_dorsal([pad, censer]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 5. copper_hardhat_diver — `Tethis` / `Dorado` 12-Bolt Copper Hard-Hat Salvage Diver
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'hzm_{sex}_copper_diver_helmet'
    cop_div = P('hzm_diver_copper', 0.03, [
        B('bottom', 0.0, 0.06, 'beads', 'brass', 'verdigris', 0.035),
        B('top', 0.0, 0.04, 'solid', 'brass'),
    ], [PN(0.0, 1.0, 'hzm_faraday_grid', 'brass', 'hzm_diver_copper', 0.14)], fabric='metal.bronze')
    dv_parts = _sealed_hazmat_head(gid_h, cop_div, cop_div, brass_p, mode='diver')
    entries.append(_hzm_assemble(
        gid_h, 'Tethis 12-Bolt Domed Copper & Brass Salvage Diving Helmet', 'head',
        dv_parts, covers_hair=True, covers_face=True, full_head_hide=True,
    ))

    gid_t = f'hzm_{sex}_copper_diver_dress'
    dv_canv = P('hzm_diver_canvas', 0.05, [
        B('bottom', 0.0, 0.05, 'solid', 'brass'),
        B('top', 0.0, 0.04, 'solid', 'verdigris'),
    ], [PN(0.0, 1.0, 'hzm_acid_tar_seam', 'hzm_tar_pitch', 'hzm_diver_canvas', 0.24)], fabric='cloth.canvas.oiled')
    dv_lead_p = P('hzm_lead_slate', 0.05, [B('top', 0.0, 0.03, 'solid', 'brass')], fabric='metal.iron')
    dv_t_parts, _, dv_hosts = _build_single_wall_torso(
        gid_t, dv_canv, dv_canv, dv_lead_p,
        collar_paint=brass_p,
        long_coat=False, slv_end='wrist', ease=0.024,
        shawl_paint=cop_div, shawl_w=0.125, shawl_drop=0.102,
        pauldron_paint=cop_div,
    )
    p_lw, _ = _snap_to_part(dv_hosts, chest_front(core.CHEST - 0.012, 0.026), push=0.004)
    dv_lead = blob(f'{gid_t}_lead_weight', p_lw, (0.088, 0.022, 0.096), dv_lead_p, n=12, rows=6, out=FRONT)
    _conform_front_ornament(dv_lead, dv_hosts, clearance=0.0098)
    dv_t_parts.append(dv_lead)
    entries.append(_hzm_assemble(
        gid_t, 'Waterproofed Salvage-Diver Dress, 12-Bolt Corselet & Lead Chest-Weight', 'torso', dv_t_parts,
    ))

    gid_g = f'hzm_{sex}_copper_diver_gloves'
    entries.append(_hzm_assemble(
        gid_g, 'Brass-Clamped Waterproof Rubber Diver Gauntlets', 'gloves',
        _hzm_sealed_gloves(gid_g, brass_p, P('hzm_tar_pitch', 0.05, fabric='rubber.tyre')),
    ))

    gid_l = f'hzm_{sex}_copper_diver_trousers'
    entries.append(_hzm_assemble(
        gid_l, 'Weighted Canvas Deep-Sump Diving Trousers', 'legs',
        _hzm_trousers(gid_l, dv_canv), legged=True,
    ))

    gid_f = f'hzm_{sex}_copper_diver_leadboots'
    entries.append(_hzm_assemble(
        gid_f, 'Lead-Soled & Brass-Capped Deep Salvage Boots', 'feet',
        boots(gid_f, P('hzm_lead_slate', 0.06, fabric='metal.iron'), cop_div,
              top=0.40, ease_top=0.016, cuff_paint=brass_p),
    ))

    gid_b = f'hzm_{sex}_copper_diver_airtanks'
    pad, p_out = _dorsal_pad(gid_b, cop_div, host_torso=dv_t_parts)
    t_l = horn(f'{gid_b}_air_L',
               _seat_cyl_on_pad(p_out[1], 0.036, (p_out[0] + 0.058, p_out[2] - 0.11), (p_out[0] + 0.058, p_out[2] + 0.12)),
               0.038, 0.036, cop_div, n=12, rows=6, rigid_joint='Spine2')
    t_r = horn(f'{gid_b}_air_R',
               _seat_cyl_on_pad(p_out[1], 0.036, (p_out[0] - 0.058, p_out[2] - 0.11), (p_out[0] - 0.058, p_out[2] + 0.12)),
               0.038, 0.036, P('verdigris', 0.04, fabric='metal.bronze.verdigris'), n=12, rows=6, rigid_joint='Spine2')
    entries.append(_hzm_assemble(
        gid_b, 'Twin Copper & Verdigris Air-Reservoir Manifold', 'back',
        _mark_rigid_dorsal([pad, t_l, t_r]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 6. cryo_vault_sleeper — Newly Thawed Ancient Cryo-Vault Stasis Sleeper
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'hzm_{sex}_cryo_telemetry_band'
    cr_hb = head_rings(f'{gid_h}_headband', 0.66, 0.73, 0.004,
                       P('hzm_cryo_white', 0.03, [B('bottom', 0.0, 0.02, 'solid', 'hzm_cryo_cyan')],
                         fabric='armor.ancient.hex_weave'),
                       n=38, rows=5)
    cr_hb.rigid_joint = 'Head'
    p_tem = cr_hb.P[2, 19].copy()
    cr_node = rosette(f'{gid_h}_neural_node', p_tem + fwd * 0.003, fwd, left, 0.015,
                      P('hzm_cryo_cyan', 0.02, fabric='glass.moonglass.leaded'), n=10, thick=0.006, rigid_joint='Head')
    entries.append(_hzm_assemble(
        gid_h, 'Ancient Cryo-Pod Neural Telemetry Browband', 'head',
        [cr_hb, cr_node], covers_hair=False,
    ))

    gid_t = f'hzm_{sex}_cryo_stasis_top'
    cryo_p = P('hzm_cryo_white', 0.03, [
        B('bottom', 0.0, 0.04, 'solid', 'hzm_cryo_cyan'),
        B('top', 0.0, 0.03, 'stencil:07', 'slate', 'hzm_cryo_white', 0.18),
    ], [PN(0.0, 1.0, 'hzm_cryo_rib', 'hzm_cryo_cyan', 'hzm_cryo_white', 0.18)], fabric='cloth.cryo.elastomer')
    cryo_belt_p = P('slate', 0.03, [B('top', 0.0, 0.02, 'solid', 'hzm_cryo_cyan')], fabric='armor.ancient.hex_weave')
    cr_t_parts, cr_trunk, cr_hosts = _build_single_wall_torso(
        gid_t, cryo_p, cryo_p, cryo_belt_p,
        collar_paint=cryo_p, long_coat=False, slv_end='wrist', ease=0.023,
    )
    p_bio, n_bio = _snap_to_part(cr_trunk, chest_front(core.CHEST + 0.03, 0.022), push=0.004)
    cr_puck = rosette(f'{gid_t}_biomonitor', p_bio, n_bio, left, 0.028,
                      P('hzm_cryo_cyan', 0.02, [B('top', 0.0, 0.02, 'solid', 'hzm_cryo_white')],
                        fabric='glass.moonglass.leaded'),
                      n=14, thick=0.008)
    _conform_front_ornament(cr_puck, cr_hosts, clearance=0.0095)
    cr_t_parts.append(cr_puck)
    entries.append(_hzm_assemble(
        gid_t, 'Ribbed White Cryo-Stasis Jumpsuit & Cyan Biomonitor', 'torso', cr_t_parts,
    ))

    gid_g = f'hzm_{sex}_cryo_biometric_cuffs'
    entries.append(_hzm_assemble(
        gid_g, 'Cryo-Pod Biometric IV Wrist-Seals', 'gloves',
        _hzm_forearm_cuffs(gid_g, cryo_p, f0=0.58, f1=0.97, ease=0.0152),
    ))

    gid_l = f'hzm_{sex}_cryo_stasis_leggings'
    entries.append(_hzm_assemble(
        gid_l, 'Form-Fitted Cryo-Stasis Thermal Leggings', 'legs',
        _hzm_trousers(gid_l, cryo_p, ease=0.010, ease_end=0.0072, bag=0.003), legged=True,
    ))

    gid_f = f'hzm_{sex}_cryo_pod_slippers'
    entries.append(_hzm_assemble(
        gid_f, 'Soft-Soled White Stasis-Pod Thermal Boots', 'feet',
        boots(gid_f, P('slate', 0.04), cryo_p, top=0.36, ease_top=0.015),
    ))

    gid_b = f'hzm_{sex}_cryo_umbilical_port'
    pad, p_out = _dorsal_pad(gid_b, cryo_p, pad_size=(0.17, 0.038, 0.20), host_torso=cr_t_parts)
    port = rosette(f'{gid_b}_cryo_socket', p_out + BACK_DIR * 0.005, BACK_DIR, left, 0.060,
                   P('hzm_cryo_cyan', 0.02, [B('top', 0.0, 0.02, 'solid', 'silver')], fabric='metal.steel.brushed'),
                   n=14, thick=0.016, rigid_joint='Spine2')
    entries.append(_hzm_assemble(
        gid_b, 'Frost-Rimed Dorsal Cryo-Umbilical Socket', 'back',
        _mark_rigid_dorsal([pad, port]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 7. tattered_stasis_survivor — Breached-Pod Foil-Wrapped Stasis Survivor
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'hzm_{sex}_survivor_bandage_band'
    sv_hb = head_rings(f'{gid_h}_headband', 0.66, 0.73, 0.004,
                       P('linen', 0.06, [B('bottom', 0.0, 0.03, 'solid', 'hzm_mylar_gold')], fabric=COTTON),
                       n=38, rows=5)
    sv_hb.rigid_joint = 'Head'
    entries.append(_hzm_assemble(
        gid_h, 'Vault-Gauze & Foil Glare-Strip Browband', 'head',
        [sv_hb], covers_hair=False,
    ))

    gid_t = f'hzm_{sex}_survivor_mylar_wrap'
    worn_cryo = P('ash', 0.06, [B('bottom', 0.0, 0.05, 'solid', 'slate')], fabric='cloth.cryo.elastomer')
    mylar_p = P('hzm_mylar_gold', 0.03, [
        B('bottom', 0.0, 0.04, 'solid', 'silver'),
    ], [PN(0.0, 1.0, 'hzm_mylar_crinkle', 'gold', 'hzm_mylar_gold', 0.18)], fabric='cloth.mylar.foil')
    sv_t_parts, _, _ = _build_single_wall_torso(
        gid_t, worn_cryo, worn_cryo, mylar_p,
        collar_paint=worn_cryo, long_coat=False, slv_end='asymmetric_survivor', ease=0.024,
        sash_paint=mylar_p, sash_w=0.072,
    )
    entries.append(_hzm_assemble(
        gid_t, 'Tattered Stasis Undershirt & Gold Emergency Thermal-Foil Wrap', 'torso', sv_t_parts,
    ))

    gid_g = f'hzm_{sex}_survivor_tape_wraps'
    tape_p = P('silver', 0.04, [B('top', 0.0, 0.03, 'solid', 'hzm_mylar_gold')], fabric='cloth.mylar.foil')
    entries.append(_hzm_assemble(
        gid_g, 'Duct-Tape & Thermal-Foil Forearm Binds', 'gloves',
        _hzm_forearm_cuffs(gid_g, tape_p, f0=0.56, f1=0.97, ease=0.0154),
    ))

    gid_l = f'hzm_{sex}_survivor_patched_pants'
    pat_p = P('slate', 0.06, [B('bottom', 0.0, 0.05, 'solid', 'hzm_mylar_gold')], fabric='cloth.canvas.oiled')
    entries.append(_hzm_assemble(
        gid_l, 'Foil-Patched Breached-Pod Stasis Trousers', 'legs',
        _hzm_trousers(gid_l, pat_p), legged=True,
    ))

    gid_f = f'hzm_{sex}_survivor_lashed_boots'
    entries.append(_hzm_assemble(
        gid_f, 'Cord-Lashed Salvaged Stasis Boots', 'feet',
        boots(gid_f, P('soot', 0.08), worn_cryo, top=0.38, ease_top=0.016, wraps=2, wrap_paint=mylar_p),
    ))

    gid_b = f'hzm_{sex}_survivor_ration_roll'
    pad, p_out = _dorsal_pad(gid_b, worn_cryo, host_torso=sv_t_parts)
    rc_sz = (0.17, 0.058, 0.16)
    can = blob(f'{gid_b}_ration_case', _seat_blob_on_pad(p_out[1], rc_sz[1], p_out[2] - 0.035), rc_sz,
               P('hzm_cryo_white', 0.04, [B('top', 0.0, 0.03, 'solid', 'hzm_cryo_cyan')]),
               n=12, rows=6, out=BACK_DIR, rigid_joint='Spine2')
    roll = horn(f'{gid_b}_foil_bedroll',
                _seat_cyl_on_pad(p_out[1], 0.040, (p_out[0] - 0.095, p_out[2] + 0.065), (p_out[0] + 0.095, p_out[2] + 0.065)),
                0.042, 0.042, mylar_p, n=12, rows=6, rigid_joint='Spine2')
    entries.append(_hzm_assemble(
        gid_b, 'Scavenged Vault Ration-Case & Thermal Foil Roll', 'back',
        _mark_rigid_dorsal([pad, can, roll]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 8. town_blacksmith — Scorched Foundry-Pigskin Forge Blacksmith & Farrier
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'hzm_{sex}_smith_spark_goggles'
    sm_cap_p = P('hzm_ember_soot', 0.05, [B('bottom', 0.0, 0.03, 'solid', 'hzm_forge_pigskin')],
                 fabric='leather.foundry.pigskin')
    sm_cap = _skullcap_crown(f'{gid_h}_skullcap', sm_cap_p, f_brow=0.62, f_low=-0.09, high=1.14, ease=0.019)
    sm_band = crown_band(f'{gid_h}_strap',
                         P('hzm_forge_pigskin', 0.05, [B('bottom', 0.0, 0.02, 'solid', 'brass')],
                           fabric='leather.foundry.pigskin'),
                         f0=0.63, f1=0.72, ease=0.022, flare=0.003, rows=5, n=38)
    sm_flat = sm_band.P.reshape(-1, 3)
    g_l = rosette(f'{gid_h}_mica_L', _nearest_pt(sm_flat, a + (b - a) * 0.67 + left * 0.034 + fwd * 0.11) + fwd * 0.0035,
                  fwd, left, 0.018, brass_p, n=10, thick=0.008, rigid_joint='Head')
    g_r = rosette(f'{gid_h}_mica_R', _nearest_pt(sm_flat, a + (b - a) * 0.67 - left * 0.034 + fwd * 0.11) + fwd * 0.0035,
                  fwd, left, 0.018, brass_p, n=10, thick=0.008, rigid_joint='Head')
    entries.append(_hzm_assemble(
        gid_h, 'Soot-Leather Welder Skullcap & Smoked-Mica Forge Goggles', 'head',
        [sm_cap, sm_band, g_l, g_r], covers_hair=True,
    ))

    gid_t = f'hzm_{sex}_smith_pigskin_apron'
    pig_bib_p = P('hzm_forge_pigskin', 0.06, [
        B('bottom', 0.0, 0.05, 'solid', 'hzm_ember_soot'),
        B('top', 0.0, 0.03, 'beads', 'brass', 'hzm_forge_pigskin', 0.03),
    ], fabric='leather.foundry.pigskin')
    sm_coat_p = P('oat', 0.06, [
        B('bottom', 0.0, 0.06, 'solid', 'hzm_ember_soot'),
    ], [PN(0.28, 0.72, 'hzm_forge_apron', 'hzm_forge_pigskin', 'oat', 0.30)], fabric='leather.foundry.pigskin')
    sm_shirt_p = P('oat', 0.06, fabric=COTTON)
    sm_belt_p = leathery(P('hzm_ember_soot', 0.05, [B('top', 0.0, 0.02, 'solid', 'brass')]))
    sm_t_parts, _, _ = _build_single_wall_torso(
        gid_t, sm_coat_p, sm_shirt_p, sm_belt_p,
        collar_paint=sm_shirt_p, long_coat=True, slv_end='elbow', ease=0.024, flare=0.082,
        bib_paint=pig_bib_p, bib_w=0.19,
    )
    entries.append(_hzm_assemble(
        gid_t, 'Scorched Foundry-Pigskin Forge Apron & Rolled-Sleeve Shirt', 'torso', sm_t_parts,
    ))

    gid_g = f'hzm_{sex}_smith_forge_gauntlets'
    entries.append(_hzm_assemble(
        gid_g, 'Heat-Charred Welted Pigskin Forge Gauntlets', 'gloves',
        _hzm_sealed_gloves(gid_g, pig_bib_p, P('hzm_ember_soot', 0.06, fabric='leather.foundry.pigskin')),
    ))

    gid_l = f'hzm_{sex}_smith_soot_trousers'
    entries.append(_hzm_assemble(
        gid_l, 'Clinker-Dusted Heavy Duck Forge Trousers', 'legs',
        _hzm_trousers(gid_l, P('hzm_ember_soot', 0.06, fabric='cloth.canvas.duck.army')), legged=True,
    ))

    gid_f = f'hzm_{sex}_smith_iron_boots'
    entries.append(_hzm_assemble(
        gid_f, 'Iron-Capped Foundry Safety Boots', 'feet',
        boots(gid_f, iron_p, pig_bib_p, top=0.38, ease_top=0.016),
    ))

    gid_b = f'hzm_{sex}_smith_bellows_rack'
    pad, p_out = _dorsal_pad(gid_b, pig_bib_p, host_torso=sm_t_parts)
    bw_sz = (0.20, 0.068, 0.24)
    bellows = blob(f'{gid_b}_forge_bellows', _seat_blob_on_pad(p_out[1], bw_sz[1], p_out[2]), bw_sz,
                   P('saddle', 0.05, [B('top', 0.0, 0.04, 'solid', 'iron')], fabric='leather.cuir_bouilli'),
                   n=14, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(_hzm_assemble(
        gid_b, 'Portable Hand-Bellows & Iron Tongs Rack', 'back',
        _mark_rigid_dorsal([pad, bellows]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 9. butcher_tanner — Slaughterhouse Butcher & Alum-Lime Hide Tanner
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'hzm_{sex}_butcher_linen_cap'
    bt_cap = _skullcap_crown(
        f'{gid_h}_cap',
        P('hzm_tanner_lime', 0.06, [B('bottom', 0.0, 0.03, 'solid', 'hzm_butcher_ox')], fabric=COTTON),
        f_brow=0.62, f_low=-0.09, high=1.15, ease=0.019, bulge=0.014,
    )
    entries.append(_hzm_assemble(
        gid_h, 'Lime-Washed Slaughterhouse Linen Cap', 'head', [bt_cap], covers_hair=True,
    ))

    gid_t = f'hzm_{sex}_butcher_lime_apron'
    bt_bib_p = P('saddle', 0.06, [
        B('bottom', 0.0, 0.06, 'solid', 'hzm_tanner_lime'),
    ], [PN(0.0, 1.0, 'hzm_butcher_splatter', 'hzm_butcher_ox', 'saddle', 0.22)], fabric='leather.cuir_bouilli')
    bt_coat_p = P('shroudtaupe', 0.06, [
        B('bottom', 0.0, 0.06, 'solid', 'hzm_tanner_lime'),
    ], [PN(0.28, 0.72, 'hzm_butcher_splatter', 'hzm_butcher_ox', 'saddle', 0.26)], fabric='leather.cuir_bouilli')
    bt_shirt_p = P('shroudtaupe', 0.06, fabric=COTTON)
    bt_belt_p = leathery(P('hzm_butcher_ox', 0.05, [B('top', 0.0, 0.02, 'solid', 'iron')]))
    bt_t_parts, _, _ = _build_single_wall_torso(
        gid_t, bt_coat_p, bt_shirt_p, bt_belt_p,
        collar_paint=bt_shirt_p, long_coat=True, slv_end='elbow', ease=0.024, flare=0.082,
        bib_paint=bt_bib_p, bib_w=0.19,
    )
    entries.append(_hzm_assemble(
        gid_t, 'Blood & Slaked-Lime Stained Butcher-Tanner Leather Apron', 'torso', bt_t_parts,
    ))

    gid_g = f'hzm_{sex}_butcher_alum_bracers'
    entries.append(_hzm_assemble(
        gid_g, 'Alum-Cured Rawhide Scraping Cuff-Guards', 'gloves',
        _hzm_forearm_cuffs(gid_g, bt_bib_p, f0=0.58, f1=0.96, ease=0.0152),
    ))

    gid_l = f'hzm_{sex}_butcher_oiled_trousers'
    entries.append(_hzm_assemble(
        gid_l, 'Lime-Pit Oiled Canvas Tanner Trousers', 'legs',
        _hzm_trousers(gid_l, P('duneumber', 0.06, [B('bottom', 0.0, 0.05, 'solid', 'hzm_tanner_lime')],
                               fabric='cloth.oiled.alkali')),
        legged=True,
    ))

    gid_f = f'hzm_{sex}_butcher_pit_clogs'
    entries.append(_hzm_assemble(
        gid_f, 'Thick Alder-Soled Tanning-Pit Boots', 'feet',
        boots(gid_f, P('oat', 0.06), P('hzm_butcher_ox', 0.05, fabric='leather.cuir_bouilli'),
              top=0.38, ease_top=0.016),
    ))

    gid_b = f'hzm_{sex}_butcher_hide_frame'
    pad, p_out = _dorsal_pad(gid_b, bt_bib_p, host_torso=bt_t_parts)
    pelt_roll = horn(f'{gid_b}_cured_hides',
                     _seat_cyl_on_pad(p_out[1], 0.058, (p_out[0], p_out[2] - 0.11), (p_out[0], p_out[2] + 0.13)),
                     0.060, 0.056,
                     P('hide', 0.06, [B('top', 0.0, 0.04, 'solid', 'hzm_tanner_lime')], fabric='hide.panels.sewn'),
                     n=14, rows=7, rigid_joint='Spine2')
    entries.append(_hzm_assemble(
        gid_b, 'Bundled Alum-Cured Hides & Fleshing-Knife Rack', 'back',
        _mark_rigid_dorsal([pad, pelt_roll]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 10. guild_baker_brewer — Flour-Dusted Guild Oven-Baker & Malt-Kettle Brewer
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'hzm_{sex}_baker_linen_toque'
    fl_p = P('hzm_flour_cream', 0.04, [B('bottom', 0.0, 0.03, 'solid', 'hzm_malt_amber')], fabric='cloth.cotton.muslin')
    toque_base = _skullcap_crown(f'{gid_h}_skull', fl_p, f_brow=0.62, f_low=-0.09,
                                 high=1.24, ease=0.019, bulge=0.030, peak_back=0.010)
    toque_band = crown_band(f'{gid_h}_band',
                            P('hzm_flour_cream', 0.04, [B('bottom', 0.0, 0.02, 'solid', 'hzm_malt_amber')],
                              fabric='cloth.cotton.muslin'),
                            f0=0.62, f1=0.73, ease=0.022, flare=0.006, rows=5, n=38)
    entries.append(_hzm_assemble(
        gid_h, 'Puffed White-Linen Guild Baker Toque', 'head',
        [toque_base, toque_band], covers_hair=True,
    ))

    gid_t = f'hzm_{sex}_baker_flour_smock'
    malt_p = P('hzm_malt_amber', 0.05, fabric=COTTON)
    bk_coat_p = P('hzm_malt_amber', 0.05, [
        B('bottom', 0.0, 0.06, 'solid', 'hzm_flour_cream'),
    ], [PN(0.24, 0.76, 'hzm_flour_apron', 'hzm_flour_cream', 'hzm_malt_amber', 0.28)], fabric='cloth.cotton.muslin')
    bk_belt_p = P('hzm_flour_cream', 0.04, [B('top', 0.0, 0.02, 'solid', 'copper')], fabric=COTTON)
    bk_t_parts, _, _ = _build_single_wall_torso(
        gid_t, bk_coat_p, malt_p, bk_belt_p,
        collar_paint=malt_p, long_coat=True, slv_end='elbow', ease=0.024, flare=0.086,
        bib_paint=fl_p, bib_w=0.19,
    )
    entries.append(_hzm_assemble(
        gid_t, 'Malt-Brown Brewer Tunic & Flour-Dusted Wrap-Around Baker Apron', 'torso', bk_t_parts,
    ))

    gid_g = f'hzm_{sex}_baker_oven_mitts'
    mitt_p = P('hzm_flour_cream', 0.06, [B('top', 0.0, 0.03, 'solid', 'hzm_malt_amber')], fabric='cloth.quilted')
    entries.append(_hzm_assemble(
        gid_g, 'Quilted Canvas Peel-Handler Oven Gauntlets', 'gloves',
        _hzm_sealed_gloves(gid_g, mitt_p, mitt_p),
    ))

    gid_l = f'hzm_{sex}_baker_oat_trousers'
    entries.append(_hzm_assemble(
        gid_l, 'Flour-Dusted Oat-Twill Bakehouse Trousers', 'legs',
        _hzm_trousers(gid_l, P('oat', 0.05, fabric='cloth.weave.twill')), legged=True,
    ))

    gid_f = f'hzm_{sex}_baker_work_shoes'
    entries.append(_hzm_assemble(
        gid_f, 'Flour-Dusted Leather Bakehouse Shoes', 'feet',
        boots(gid_f, P('earth', 0.06), P('hzm_malt_amber', 0.05, fabric='leather.buckskin'),
              top=0.35, ease_top=0.016),
    ))

    gid_b = f'hzm_{sex}_baker_grain_keg'
    pad, p_out = _dorsal_pad(gid_b, malt_p, host_torso=bk_t_parts)
    keg = horn(f'{gid_b}_yeast_tun',
               _seat_cyl_on_pad(p_out[1], 0.064, (p_out[0], p_out[2] - 0.11), (p_out[0], p_out[2] + 0.11)),
               0.066, 0.066,
               P('hzm_malt_amber', 0.05, [B('top', 0.0, 0.03, 'solid', 'copper'),
                                          B('bottom', 0.0, 0.03, 'solid', 'copper')], fabric='leather.cuir_bouilli'),
               n=16, rows=7, rigid_joint='Spine2')
    entries.append(_hzm_assemble(
        gid_b, 'Copper-Hooped Brewer Yeast-Keg & Grain Sack', 'back',
        _mark_rigid_dorsal([pad, keg]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 11. tavern_innkeeper — Caravanserai Publican & Taproom Innkeeper
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'hzm_{sex}_innkeeper_felt_cap'
    inn_cap = _skullcap_crown(
        f'{gid_h}_cap',
        P('hzm_tavern_wine', 0.04, [B('bottom', 0.0, 0.03, 'solid', 'brass')], fabric='cloth.felt.boiled'),
        f_brow=0.62, f_low=-0.09, high=1.15, ease=0.019, bulge=0.016,
    )
    entries.append(_hzm_assemble(
        gid_h, 'Boiled-Felt Caravanserai Publican Cap', 'head', [inn_cap], covers_hair=True,
    ))

    gid_t = f'hzm_{sex}_innkeeper_vest_apron'
    vest_p = P('hzm_tavern_wine', 0.04, [
        B('bottom', 0.0, 0.04, 'solid', 'gold'),
        B('top', 0.0, 0.03, 'beads', 'brass', 'hzm_tavern_wine', 0.03),
    ], fabric='cloth.velvet.cut')
    in_coat_p = P('hzm_tavern_wine', 0.04, [
        B('bottom', 0.0, 0.05, 'solid', 'gold'),
    ], [PN(0.27, 0.73, 'hzm_tapster_stripe', 'hzm_tavern_wine', 'cream', 0.22)], fabric=COTTON)
    cream_slv_p = P('cream', 0.04, fabric='cloth.cotton.muslin')
    in_belt_p = leathery(P('saddle', 0.04, [B('top', 0.0, 0.02, 'solid', 'brass')]))
    in_t_parts, _, _ = _build_single_wall_torso(
        gid_t, in_coat_p, cream_slv_p, in_belt_p,
        collar_paint=cream_slv_p, long_coat=True, slv_end='wrist', ease=0.024, flare=0.084,
        bib_paint=vest_p, bib_w=0.19,
    )
    entries.append(_hzm_assemble(
        gid_t, 'Burgundy Publican Waistcoat, Linen Sleeves & Striped Tapster Apron', 'torso', in_t_parts,
    ))

    gid_g = f'hzm_{sex}_innkeeper_cuff_garters'
    entries.append(_hzm_assemble(
        gid_g, 'Brass-Buckled Publican Sleeve-Garters & Cuffs', 'gloves',
        _hzm_forearm_cuffs(gid_g, vest_p, f0=0.58, f1=0.96, ease=0.0152),
    ))

    gid_l = f'hzm_{sex}_innkeeper_breeches'
    entries.append(_hzm_assemble(
        gid_l, 'Tailored Umber Wool Taproom Breeches', 'legs',
        _hzm_trousers(gid_l, P('umber', 0.05, fabric=WOOL)), legged=True,
    ))

    gid_f = f'hzm_{sex}_innkeeper_buckle_shoes'
    entries.append(_hzm_assemble(
        gid_f, 'Polished Brass-Buckle Innkeeper Boots', 'feet',
        boots(gid_f, P('soot', 0.08), P('leather', 0.04, fabric='leather.polished'),
              top=0.36, ease_top=0.016, cuff_paint=brass_p),
    ))

    gid_b = f'hzm_{sex}_innkeeper_tap_cask'
    pad, p_out = _dorsal_pad(gid_b, vest_p, host_torso=in_t_parts)
    cask = horn(f'{gid_b}_brandy_cask',
                _seat_cyl_on_pad(p_out[1], 0.060, (p_out[0] - 0.09, p_out[2]), (p_out[0] + 0.09, p_out[2])),
                0.062, 0.062,
                P('saddle', 0.05, [B('top', 0.0, 0.03, 'solid', 'brass'),
                                   B('bottom', 0.0, 0.03, 'solid', 'brass')], fabric='leather.cuir_bouilli'),
                n=16, rows=6, rigid_joint='Spine2')
    entries.append(_hzm_assemble(
        gid_b, 'Brass-Spigoted Cordial Cask & Cellar Rack', 'back',
        _mark_rigid_dorsal([pad, cask]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 12. harbour_stevedore — Quayside Bale-Hook Stevedore & Warehouse Porter
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'hzm_{sex}_stevedore_bandana'
    stv_cap = _skullcap_crown(
        f'{gid_h}_bandana',
        P('tileblue', 0.05, [B('bottom', 0.0, 0.03, 'stripes', 'cream', 'tileblue', 0.03)],
          fabric='cloth.slops.abaca_stripe'),
        f_brow=0.62, f_low=-0.09, high=1.14, ease=0.019,
    )
    entries.append(_hzm_assemble(
        gid_h, 'Knotted Striped Abaca Quayside Bandana', 'head', [stv_cap], covers_hair=True,
    ))

    gid_t = f'hzm_{sex}_stevedore_yoke_vest'
    stv_vest_p = P('sealinen', 0.06, fabric='cloth.gansey.sea_knit')
    stv_yoke_p = P('saddle', 0.06, fabric='leather.cuir_bouilli')
    stv_belt_p = leathery(P('saddle', 0.06, [B('top', 0.0, 0.02, 'solid', 'iron')]))
    stv_t_parts, _, _ = _build_single_wall_torso(
        gid_t, stv_vest_p, stv_vest_p, stv_belt_p,
        collar_paint=stv_vest_p, long_coat=False, slv_end='cap', ease=0.024,
        shawl_paint=stv_yoke_p, shawl_w=0.125, shawl_drop=0.102,
    )
    entries.append(_hzm_assemble(
        gid_t, 'Padded Leather Porter Shoulder-Yoke & Sea-Knit Gansey Vest', 'torso', stv_t_parts,
    ))

    gid_g = f'hzm_{sex}_stevedore_cord_wraps'
    cord_p = P('oat', 0.06, [B('top', 0.0, 0.03, 'solid', 'tileblue')], fabric='cloth.weave.burlap')
    entries.append(_hzm_assemble(
        gid_g, 'Tarred Hemp Bale-Hauler Wristwraps', 'gloves',
        _hzm_forearm_cuffs(gid_g, cord_p, f0=0.58, f1=0.96, ease=0.0150),
    ))

    gid_l = f'hzm_{sex}_stevedore_abaca_slops'
    slop_p = P('sealinen', 0.06, [
        B('bottom', 0.0, 0.05, 'stripes', 'tileblue', 'sealinen', 0.035),
    ], fabric='cloth.slops.abaca_stripe')
    entries.append(_hzm_assemble(
        gid_l, 'Rolled Striped Abaca Quayside Docker Slops', 'legs',
        _hzm_trousers(gid_l, slop_p, cuff=core.ANKLE + 0.10), legged=True,
    ))

    gid_f = f'hzm_{sex}_stevedore_rope_sandals'
    entries.append(_hzm_assemble(
        gid_f, 'Braided Coir & Tar-Leather Dock Sandals', 'feet',
        sandal(gid_f, P('saddle', 0.06), P('oat', 0.06), guard=False, laces=2),
    ))

    gid_b = f'hzm_{sex}_stevedore_crate_frame'
    pad, p_out = _dorsal_pad(gid_b, stv_yoke_p, host_torso=stv_t_parts)
    cr_sz = (0.22, 0.080, 0.25)
    crate = blob(f'{gid_b}_bale_crate', _seat_blob_on_pad(p_out[1], cr_sz[1], p_out[2] + 0.010), cr_sz,
                 P('oat', 0.06, [B('top', 0.0, 0.04, 'stencil:44', 'soot', 'oat', 0.18)],
                   fabric='cloth.weave.burlap'),
                 n=14, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(_hzm_assemble(
        gid_b, 'Cord-Lashed Stencilled Wharf Cargo Bale', 'back',
        _mark_rigid_dorsal([pad, crate]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 13. town_chirurgeon — Civic Barber-Chirurgeon & Apothecary Healer
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'hzm_{sex}_chirurgeon_mirror_coif'
    coif_p = P('ivory', 0.04, [B('bottom', 0.0, 0.03, 'solid', 'hzm_chirurgeon_grn')], fabric='cloth.cotton.muslin')
    ch_coif = _skullcap_crown(f'{gid_h}_coif', coif_p, f_brow=0.62, f_low=-0.09, high=1.14, ease=0.019)
    p_mir = _nearest_pt(ch_coif.P.reshape(-1, 3), a + (b - a) * 0.74 + fwd * 0.11)
    mir = rosette(f'{gid_h}_reflector_disc', p_mir + fwd * 0.0035, fwd, left, 0.025,
                  P('silver', 0.02, [B('top', 0.0, 0.02, 'solid', 'brass')], fabric='metal.steel.brushed'),
                  n=14, thick=0.008, rigid_joint='Head')
    entries.append(_hzm_assemble(
        gid_h, 'Boiled-Linen Chirurgeon Coif & Forehead Reflector', 'head',
        [ch_coif, mir], covers_hair=True,
    ))

    gid_t = f'hzm_{sex}_chirurgeon_clinical_smock'
    clin_p = P('hzm_chirurgeon_grn', 0.04, fabric='cloth.cotton.muslin')
    ch_coat_p = P('hzm_chirurgeon_grn', 0.04, [
        B('bottom', 0.0, 0.05, 'solid', 'ivory'),
    ], [PN(0.28, 0.72, 'hzm_chirurgeon_apron', 'ivory', 'hzm_chirurgeon_grn', 0.28)], fabric='cloth.cotton.muslin')
    ch_bib_p = P('ivory', 0.04, [B('bottom', 0.0, 0.04, 'solid', 'hzm_quarantine_red')], fabric='cloth.cotton.muslin')
    ch_belt_p = leathery(P('saddle', 0.04, [B('top', 0.0, 0.02, 'solid', 'brass')]))
    ch_t_parts, _, _ = _build_single_wall_torso(
        gid_t, ch_coat_p, clin_p, ch_belt_p,
        collar_paint=coif_p, long_coat=True, slv_end='wrist', ease=0.024, flare=0.085,
        bib_paint=ch_bib_p, bib_w=0.19,
    )
    entries.append(_hzm_assemble(
        gid_t, 'Apothecary-Green Chirurgeon Smock & Boiled-Linen Surgical Apron', 'torso', ch_t_parts,
    ))

    gid_g = f'hzm_{sex}_chirurgeon_lancet_gloves'
    entries.append(_hzm_assemble(
        gid_g, 'Carbolic-Dipped Fine Gutskin Surgical Gloves', 'gloves',
        _hzm_sealed_gloves(gid_g, P('ivory', 0.03), P('buck', 0.03, fabric='hide.gut')),
    ))

    gid_l = f'hzm_{sex}_chirurgeon_slate_trousers'
    entries.append(_hzm_assemble(
        gid_l, 'Clean Slate-Linen Apothecary Trousers', 'legs',
        _hzm_trousers(gid_l, P('slate', 0.04, fabric='cloth.plain')), legged=True,
    ))

    gid_f = f'hzm_{sex}_chirurgeon_ward_boots'
    entries.append(_hzm_assemble(
        gid_f, 'Quiet-Soled Calfskin Ward Boots', 'feet',
        boots(gid_f, P('soot', 0.08), P('leather', 0.04, fabric='leather.polished'),
              top=0.38, ease_top=0.016),
    ))

    gid_b = f'hzm_{sex}_chirurgeon_apothecary_chest'
    pad, p_out = _dorsal_pad(gid_b, clin_p, host_torso=ch_t_parts)
    mc_sz = (0.19, 0.068, 0.22)
    mchest = blob(f'{gid_b}_medicine_box', _seat_blob_on_pad(p_out[1], mc_sz[1], p_out[2]), mc_sz,
                  P('saddle', 0.04, [B('top', 0.0, 0.03, 'solid', 'brass'),
                                     B('bottom', 0.0, 0.03, 'solid', 'ivory')], fabric='leather.polished'),
                  n=14, rows=7, out=BACK_DIR, rigid_joint='Spine2')
    entries.append(_hzm_assemble(
        gid_b, 'Brass-Bound Mahogany Apothecary Phial-Chest', 'back',
        _mark_rigid_dorsal([pad, mchest]),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 14. ossuary_undertaker — Catacomb Ossuary Undertaker & Lime-Sexton
    # -------------------------------------------------------------------------------------------------------
    gid_h = f'hzm_{sex}_undertaker_mourning_hood'
    oss_p = P('hzm_ossuary_ash', 0.05, [
        B('bottom', 0.0, 0.05, 'solid', 'violet'),
    ], fabric='cloth.wool.fulled')
    u_cowl = _skullcap_crown(f'{gid_h}_cowl', oss_p, f_brow=0.62, f_low=-0.10,
                             high=1.16, ease=0.020, bulge=0.016, peak_back=0.024)
    u_brim = brim(f'{gid_h}_brim', 0.65, 0.068, oss_p, ease=0.017, rows=5, n=38, droop=0.012)
    entries.append(_hzm_assemble(
        gid_h, 'Deep-Cowled Ash-Wool Ossuary Sexton Hood', 'head',
        [u_cowl, u_brim], covers_hair=True,
    ))

    gid_t = f'hzm_{sex}_undertaker_cassock'
    u_cass_p = P('hzm_ossuary_ash', 0.05, [
        B('bottom', 0.0, 0.06, 'solid', 'violet'),
    ], [PN(0.28, 0.72, 'hzm_sexton_stole', 'violet', 'hzm_ossuary_ash', 0.28)], fabric='cloth.wool.fulled')
    u_stole_bib_p = P('violet', 0.04, [
        B('bottom', 0.0, 0.05, 'rays', 'bone', 'violet', 0.025),
    ], fabric='cloth.velvet.cut')
    u_belt_p = P('hzm_ossuary_ash', 0.04, [B('top', 0.0, 0.02, 'solid', 'bone')], fabric='leather.cuir_bouilli')
    u_t_parts, _, _ = _build_single_wall_torso(
        gid_t, u_cass_p, oss_p, u_belt_p,
        collar_paint=oss_p, long_coat=True, slv_end='wrist', ease=0.024, flare=0.088,
        shawl_paint=oss_p, shawl_w=0.118, shawl_drop=0.092,
        bib_paint=u_stole_bib_p, bib_w=0.18,
    )
    entries.append(_hzm_assemble(
        gid_t, 'Solemn Ash-Black Sexton Cassock & Bone-Fringed Violet Stole', 'torso', u_t_parts,
    ))

    gid_g = f'hzm_{sex}_undertaker_lime_gloves'
    entries.append(_hzm_assemble(
        gid_g, 'Quicklime-Dusted Dark Leather Sexton Gloves', 'gloves',
        _hzm_sealed_gloves(gid_g, P('bone', 0.04), P('hzm_ossuary_ash', 0.05, fabric='leather.cuir_bouilli')),
    ))

    gid_l = f'hzm_{sex}_undertaker_wool_trousers'
    entries.append(_hzm_assemble(
        gid_l, 'Fulled Charcoal Catacomb Sexton Trousers', 'legs',
        _hzm_trousers(gid_l, oss_p), legged=True,
    ))

    gid_f = f'hzm_{sex}_undertaker_grave_boots'
    entries.append(_hzm_assemble(
        gid_f, 'Lime-Caked Iron-Heeled Graveyard Boots', 'feet',
        boots(gid_f, P('hzm_tanner_lime', 0.06), P('soot', 0.05, fabric='leather.cuir_bouilli'),
              top=0.42, ease_top=0.016),
    ))

    gid_b = f'hzm_{sex}_undertaker_lantern_rig'
    pad, p_out = _dorsal_pad(gid_b, oss_p, host_torso=u_t_parts)
    lant = horn(f'{gid_b}_ossuary_lantern',
                _seat_cyl_on_pad(p_out[1], 0.048, (p_out[0], p_out[2] - 0.11), (p_out[0], p_out[2] + 0.13)),
                0.052, 0.046,
                P('iron', 0.04, [B('top', 0.0, 0.04, 'solid', 'violet'),
                                 B('bottom', 0.0, 0.04, 'solid', 'bone')], fabric='metal.iron'),
                n=12, rows=7, rigid_joint='Spine2')
    entries.append(_hzm_assemble(
        gid_b, 'Wrought-Iron Catacomb Dead-Lantern & Spade Frame', 'back',
        _mark_rigid_dorsal([pad, lant]),
    ))

    return entries


def _outfits_for_sex(sex):
    enclosed_beard = {'beard': None} if sex == 'm' else {}
    return {
        'hypobaric_pass_rebreather': {
            'head': f'hzm_{sex}_hypobaric_rebreather_helm',
            'torso': f'hzm_{sex}_hypobaric_parka',
            'gloves': f'hzm_{sex}_hypobaric_gauntlets',
            'legs': f'hzm_{sex}_hypobaric_trousers',
            'feet': f'hzm_{sex}_hypobaric_crampon_boots',
            'back': f'hzm_{sex}_hypobaric_bellows_pack',
            **enclosed_beard,
        },
        'valley_rad_delver': {
            'head': f'hzm_{sex}_rad_delver_hood',
            'torso': f'hzm_{sex}_rad_faraday_smock',
            'gloves': f'hzm_{sex}_rad_lead_gloves',
            'legs': f'hzm_{sex}_rad_lead_trousers',
            'feet': f'hzm_{sex}_rad_vault_boots',
            'back': f'hzm_{sex}_rad_geiger_pack',
            **enclosed_beard,
        },
        'fumarole_acid_suit': {
            'head': f'hzm_{sex}_acid_fumarole_hood',
            'torso': f'hzm_{sex}_acid_oilskin_coat',
            'gloves': f'hzm_{sex}_acid_rubber_gloves',
            'legs': f'hzm_{sex}_acid_oilskin_waders',
            'feet': f'hzm_{sex}_acid_wader_boots',
            'back': f'hzm_{sex}_acid_lime_scrubber',
            **enclosed_beard,
        },
        'blade_plague_doctor': {
            'head': f'hzm_{sex}_plague_beak_hat',
            'torso': f'hzm_{sex}_plague_waxed_greatcoat',
            'gloves': f'hzm_{sex}_plague_wax_gauntlets',
            'legs': f'hzm_{sex}_plague_wax_breeches',
            'feet': f'hzm_{sex}_plague_buckle_boots',
            'back': f'hzm_{sex}_plague_censer_rig',
            **enclosed_beard,
        },
        'copper_hardhat_diver': {
            'head': f'hzm_{sex}_copper_diver_helmet',
            'torso': f'hzm_{sex}_copper_diver_dress',
            'gloves': f'hzm_{sex}_copper_diver_gloves',
            'legs': f'hzm_{sex}_copper_diver_trousers',
            'feet': f'hzm_{sex}_copper_diver_leadboots',
            'back': f'hzm_{sex}_copper_diver_airtanks',
            **enclosed_beard,
        },
        'cryo_vault_sleeper': {
            'head': f'hzm_{sex}_cryo_telemetry_band',
            'torso': f'hzm_{sex}_cryo_stasis_top',
            'gloves': f'hzm_{sex}_cryo_biometric_cuffs',
            'legs': f'hzm_{sex}_cryo_stasis_leggings',
            'feet': f'hzm_{sex}_cryo_pod_slippers',
            'back': f'hzm_{sex}_cryo_umbilical_port',
        },
        'tattered_stasis_survivor': {
            'head': f'hzm_{sex}_survivor_bandage_band',
            'torso': f'hzm_{sex}_survivor_mylar_wrap',
            'gloves': f'hzm_{sex}_survivor_tape_wraps',
            'legs': f'hzm_{sex}_survivor_patched_pants',
            'feet': f'hzm_{sex}_survivor_lashed_boots',
            'back': f'hzm_{sex}_survivor_ration_roll',
        },
        'town_blacksmith': {
            'head': f'hzm_{sex}_smith_spark_goggles',
            'torso': f'hzm_{sex}_smith_pigskin_apron',
            'gloves': f'hzm_{sex}_smith_forge_gauntlets',
            'legs': f'hzm_{sex}_smith_soot_trousers',
            'feet': f'hzm_{sex}_smith_iron_boots',
            'back': f'hzm_{sex}_smith_bellows_rack',
        },
        'butcher_tanner': {
            'head': f'hzm_{sex}_butcher_linen_cap',
            'torso': f'hzm_{sex}_butcher_lime_apron',
            'gloves': f'hzm_{sex}_butcher_alum_bracers',
            'legs': f'hzm_{sex}_butcher_oiled_trousers',
            'feet': f'hzm_{sex}_butcher_pit_clogs',
            'back': f'hzm_{sex}_butcher_hide_frame',
        },
        'guild_baker_brewer': {
            'head': f'hzm_{sex}_baker_linen_toque',
            'torso': f'hzm_{sex}_baker_flour_smock',
            'gloves': f'hzm_{sex}_baker_oven_mitts',
            'legs': f'hzm_{sex}_baker_oat_trousers',
            'feet': f'hzm_{sex}_baker_work_shoes',
            'back': f'hzm_{sex}_baker_grain_keg',
        },
        'tavern_innkeeper': {
            'head': f'hzm_{sex}_innkeeper_felt_cap',
            'torso': f'hzm_{sex}_innkeeper_vest_apron',
            'gloves': f'hzm_{sex}_innkeeper_cuff_garters',
            'legs': f'hzm_{sex}_innkeeper_breeches',
            'feet': f'hzm_{sex}_innkeeper_buckle_shoes',
            'back': f'hzm_{sex}_innkeeper_tap_cask',
        },
        'harbour_stevedore': {
            'head': f'hzm_{sex}_stevedore_bandana',
            'torso': f'hzm_{sex}_stevedore_yoke_vest',
            'gloves': f'hzm_{sex}_stevedore_cord_wraps',
            'legs': f'hzm_{sex}_stevedore_abaca_slops',
            'feet': f'hzm_{sex}_stevedore_rope_sandals',
            'back': f'hzm_{sex}_stevedore_crate_frame',
        },
        'town_chirurgeon': {
            'head': f'hzm_{sex}_chirurgeon_mirror_coif',
            'torso': f'hzm_{sex}_chirurgeon_clinical_smock',
            'gloves': f'hzm_{sex}_chirurgeon_lancet_gloves',
            'legs': f'hzm_{sex}_chirurgeon_slate_trousers',
            'feet': f'hzm_{sex}_chirurgeon_ward_boots',
            'back': f'hzm_{sex}_chirurgeon_apothecary_chest',
        },
        'ossuary_undertaker': {
            'head': f'hzm_{sex}_undertaker_mourning_hood',
            'torso': f'hzm_{sex}_undertaker_cassock',
            'gloves': f'hzm_{sex}_undertaker_lime_gloves',
            'legs': f'hzm_{sex}_undertaker_wool_trousers',
            'feet': f'hzm_{sex}_undertaker_grave_boots',
            'back': f'hzm_{sex}_undertaker_lantern_rig',
        },
    }


def build_hazmat_and_trades_peoples_entry():
    return {
        'id': 'hazmat_and_trades',
        'name': 'Hazmat Delvers, Cryo-Sleepers & Civic Trades',
        'note': (
            "Cross-cutting environmental survival gear, vault sleepers, and universal settlement trades: "
            "0.48-atm hypobaric pass rebreathers, Valley Faraday/lead-glass delvers, pH-2.5 fumarole acid suits, "
            "Blade biogel-quarantine plague physicians, Tethis 12-bolt copper hard-hat divers, thawed cryo-vault "
            "sleepers, and seven universal civic trade overlays (blacksmith, butcher-tanner, baker-brewer, "
            "innkeeper, stevedore, chirurgeon, and ossuary undertaker)."
        ),
        'ancestry': {'african': [0.15, 0.45], 'asian': [0.20, 0.55], 'caucasian': [0.15, 0.45]},
        'skin': ['#dfb795', '#c2926e', '#986b4d', '#6d4b37'],
        'hair': ['#16120e', '#2b1e16', '#4a3322', '#6e4e32'],
        'eyes': ['#322015', '#523822', '#44585c', '#5a6342'],
        'grey': 0.50,
        'beard': 0.40,
        'styles': {
            'male': ['short02', 'short01', 'cortu_short_messy_hair', 'Low_Fade', 'Short_Hair_B', 'ponytail01'],
            'female': ['bob02', 'rehmanpolanski_hair_bun_brown', 'ponytail01', 'braid01', 'short03', 'toigo_blunt_bob_with_bangs'],
        },
        'tiers': HAZMAT_TRADES_TIER_SHARES,
        'tier_labels': HAZMAT_TRADES_TIER_LABELS,
        'outfits': {
            'male': _outfits_for_sex('m'),
            'female': _outfits_for_sex('f'),
        },
    }


def build_hazmat_and_trades_kit():
    entries = []
    with _hzm_motif_ctx():
        for sex, body_id in (('m', 'mpfb_male'), ('f', 'mpfb_female')):
            set_body(body_id)
            entries.extend(_build_hazmat_and_trades_tiers(sex))
    return entries


def main():
    t0 = time.perf_counter()
    kit_entries = build_hazmat_and_trades_kit()
    peoples_entry = build_hazmat_and_trades_peoples_entry()
    manifest_path = CULTURES_DIR / 'hazmat_and_trades_manifest.json'
    manifest_path.write_text(json.dumps({
        'culture': 'hazmat_and_trades',
        'kit_entries': kit_entries,
        'peoples_entry': peoples_entry,
    }, indent=2) + '\n', encoding='utf-8')
    dt = time.perf_counter() - t0
    n_m = sum(1 for e in kit_entries if e['_body'] == 'mpfb_male')
    n_f = sum(1 for e in kit_entries if e['_body'] == 'mpfb_female')
    print(f'Successfully built {len(kit_entries)} Hazmat & Trades pieces ({n_m} male, {n_f} female) across 14 tiers in {dt:.2f}s.')


if __name__ == '__main__':
    main()
