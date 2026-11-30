#!/usr/bin/env python3
"""Build 26 bespoke procedural 512x512 PBR-textured Gunpowder Firearms & Mechanical Crossbows (Phase 2 Arsenal):
  1.  msh_rep_roketstad_rifled_musket        (iron_republic, rifle, 1.42 m)
  2.  msh_clan_salpetervik_bronze_arquebus   (rustic_clansmen, rifle, 1.22 m)
  3.  msh_izani_aidol_voltigeur_musket       (izani, rifle, 1.28 m)
  4.  msh_izani_legion_manuballista          (izani, crossbow, 0.90 m)
  5.  msh_voth_janissary_solar_tufek         (chichani, rifle, 1.36 m)
  6.  msh_voth_drum_boiler_blunderbuss       (voth_arcologies, rifle, 1.02 m)
  7.  msh_voth_torus_leafspring_arbalest     (voth_arcologies, crossbow, 0.88 m)
  8.  msh_xanadu_concession_toradar          (xanadu, rifle, 1.38 m)
  9.  msh_eternian_sanctum_tanegashima       (eternian, rifle, 1.26 m)
  10. msh_hayrant_kep_saltpeter_musket       (hayrant, rifle, 1.30 m)
  11. msh_tabisti_verge_arquebus             (tabisti, rifle, 1.34 m)
  12. msh_jimjam_horological_wheellock       (jimjam, rifle, 1.20 m)
  13. msh_yuni_butte_compound_arbalest       (yuni, crossbow, 0.86 m)
  14. msh_yusar_voltaic_ley_rifle            (yusar, rifle, 1.18 m)
  15. msh_hist_longsong_repeating_crossbow   (historians, crossbow, 0.88 m)
  16. msh_tungang_pneumatic_bolt_driver      (tungang, rifle, 1.06 m)
  17. msh_caravan_brass_blunderbuss          (catch_twins_caravaneers, rifle, 0.96 m)
  18. msh_fell_blakhed_cliff_crossbow        (fellgangs, crossbow, 0.86 m)
  19. msh_bandit_camel_jezail                (bandits, rifle, 1.38 m)
  20. msh_bandit_salvage_arbalest            (bandits, crossbow, 0.86 m)
  21. msh_mariner_dragon_lantaka             (ring_sea_mariners, rifle, 1.14 m)
  22. msh_mariner_flintlock_sea_pistol       (ring_sea_mariners, pistol, 0.42 m)
  23. msh_bounty_revolving_pepperbox_carbine (captives_and_arena, rifle, 1.04 m)
  24. msh_hazmat_quarantine_flare_pistol     (hazmat_and_trades, pistol, 0.38 m)
  25. msh_mutant_biogel_spine_lobber         (valley_mutants, rifle, 1.08 m)
  26. msh_ancient_pneumatic_harpoon_rifle    (cyber_liches, rifle, 1.24 m)

Grip Frame Conventions (ALL 26 use `"hand": "R"`, `"grip": "trigger"`):
  - [0, 0, 0]: Trigger-hand wrist grip origin
  - +Z: Barrel / muzzle / bolt-track direction
  - -Z: Buttstock / pistol-heel direction
  - +Y: Top sights / lock / optical scope / bolt-magazine
  - -Y: Trigger guard & underslung reservoirs
"""
import json
import math
import os
import sys
import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(HERE, 'tools'))

from build_cultural_arms_wave_a import (
    PbrAtlas512,
    SculptMesh,
    add_blade_loft,
    add_loft,
    add_torus_ring,
    compute_smooth_normals,
    rot_x,
    rot_y,
    rot_z,
    sweep_curve,
    write_bespoke_prop_glb,
)

OUT_PROPS = os.path.join(HERE, 'pieces', 'props')
OUT_THUMBS = os.path.join(HERE, 'dist', 'thumbs', 'props')
OUT_MANIFEST = os.path.join(HERE, 'tools', 'garments', 'cultures', 'arsenal_gunpowder_manifest.json')


# ==============================================================================
# Enhanced 256x256 Renderer (with tilted 3/4 Crossbow Camera so +/-X prod shines!)
# ==============================================================================
def render_ranged_thumb_256(out_png, P, N, UV, T, tex_blobs, kind='rifle'):
    W = H = 448
    P_v = P.copy()
    N_v = N.copy()
    if kind == 'crossbow':
        # Show BOTH full Z tiller AND wide +/-X horizontal prod, cams, bowstring & seated quarrel!
        R = rot_z(24) @ rot_x(34) @ rot_y(-60)
    elif kind == 'pistol':
        R = rot_z(24) @ rot_x(14) @ rot_y(-74)
    else:
        R = rot_z(28) @ rot_x(14) @ rot_y(-75)
    P_v = P_v @ R.T
    N_v = N_v @ R.T

    lo, hi = P_v.min(0), P_v.max(0)
    P_v -= 0.5 * (lo + hi)
    span = max(1e-4, max(hi[0] - lo[0], hi[1] - lo[1]))
    scale = (W * 0.87) / span
    sx = P_v[:, 0] * scale + W * 0.5
    sy = -P_v[:, 1] * scale + H * 0.5
    sz = P_v[:, 2] * scale

    tex_arr = np.asarray(tex_blobs['base_pil'].convert('RGB'), dtype=np.float32)
    mr_arr = np.asarray(tex_blobs['mr_pil'].convert('RGB'), dtype=np.float32) / 255.0
    th, tw = tex_arr.shape[:2]

    l_key = np.array([0.38, 0.52, 0.76], dtype=np.float32)
    l_key /= np.linalg.norm(l_key)
    l_fill = np.array([-0.55, -0.22, 0.52], dtype=np.float32)
    l_fill /= np.linalg.norm(l_fill)
    v_dir = np.array([0.0, 0.0, 1.0], dtype=np.float32)
    h_vec = l_key + v_dir
    h_vec /= np.linalg.norm(h_vec)

    t0, t1, t2 = T[:, 0], T[:, 1], T[:, 2]
    z_avg = (sz[t0] + sz[t1] + sz[t2]) / 3.0
    order = np.argsort(z_avg)

    img_buf = np.zeros((H, W, 4), dtype=np.uint8)
    z_buf = np.full((H, W), -1e9, dtype=np.float32)

    for idx in order:
        i0, i1, i2 = t0[idx], t1[idx], t2[idx]
        x0, y0, z0 = sx[i0], sy[i0], sz[i0]
        x1, y1, z1 = sx[i1], sy[i1], sz[i1]
        x2, y2, z2 = sx[i2], sy[i2], sz[i2]
        ix0 = max(0, int(min(x0, x1, x2)))
        ix1 = min(W - 1, int(max(x0, x1, x2)) + 1)
        iy0 = max(0, int(min(y0, y1, y2)))
        iy1 = min(H - 1, int(max(y0, y1, y2)) + 1)
        if ix0 > ix1 or iy0 > iy1:
            continue
        denom = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2)
        if abs(denom) < 1e-5:
            continue
        inv_d = 1.0 / denom
        py, px = np.mgrid[iy0:iy1 + 1, ix0:ix1 + 1]
        px = px + 0.5
        py = py + 0.5
        w0 = ((y1 - y2) * (px - x2) + (x2 - x1) * (py - y2)) * inv_d
        w1 = ((y2 - y0) * (px - x2) + (x0 - x2) * (py - y2)) * inv_d
        w2 = 1.0 - w0 - w1
        inside = (w0 >= -1e-4) & (w1 >= -1e-4) & (w2 >= -1e-4)
        if not inside.any():
            continue
        pz = w0 * z0 + w1 * z1 + w2 * z2
        z_slice = z_buf[iy0:iy1 + 1, ix0:ix1 + 1]
        hit = inside & (pz >= z_slice)
        if not hit.any():
            continue
        z_slice[hit] = pz[hit]

        wh0, wh1, wh2 = w0[hit], w1[hit], w2[hit]
        nx = wh0 * N_v[i0, 0] + wh1 * N_v[i1, 0] + wh2 * N_v[i2, 0]
        ny = wh0 * N_v[i0, 1] + wh1 * N_v[i1, 1] + wh2 * N_v[i2, 1]
        nz = wh0 * N_v[i0, 2] + wh1 * N_v[i1, 2] + wh2 * N_v[i2, 2]
        nlen = np.maximum(np.sqrt(nx * nx + ny * ny + nz * nz), 1e-6)
        nx, ny, nz = nx / nlen, ny / nlen, nz / nlen
        flip_m = nz < 0
        nx = np.where(flip_m, -nx, nx)
        ny = np.where(flip_m, -ny, ny)
        nz = np.where(flip_m, -nz, nz)

        pu = np.clip(wh0 * UV[i0, 0] + wh1 * UV[i1, 0] + wh2 * UV[i2, 0], 0.0, 1.0)
        pv = np.clip(wh0 * UV[i0, 1] + wh1 * UV[i1, 1] + wh2 * UV[i2, 1], 0.0, 1.0)
        tx = np.clip((pu * (tw - 1)).astype(int), 0, tw - 1)
        ty = np.clip((pv * (th - 1)).astype(int), 0, th - 1)

        base_c = tex_arr[ty, tx]
        mr_c = mr_arr[ty, tx]
        ao = mr_c[:, 0:1]
        rgh = mr_c[:, 1:2]
        met = mr_c[:, 2:3]

        ndotl1 = np.clip(nx * l_key[0] + ny * l_key[1] + nz * l_key[2], 0.0, 1.0)[:, None]
        ndotl2 = np.clip(nx * l_fill[0] + ny * l_fill[1] + nz * l_fill[2], 0.0, 1.0)[:, None]
        ndoth = np.clip(nx * h_vec[0] + ny * h_vec[1] + nz * h_vec[2], 0.0, 1.0)[:, None]

        diff = (0.36 + 0.58 * ndotl1 + 0.22 * ndotl2) * ao
        shininess = np.clip(4.0 + 48.0 * ((1.0 - rgh) ** 2), 4.0, 56.0)
        spec_str = (0.12 + 0.65 * met) * (1.0 - 0.65 * rgh)
        spec = (ndoth ** shininess) * spec_str * 255.0
        spec_col = spec * (1.0 - 0.6 * met + 0.6 * met * (base_c / 255.0))

        rgb = np.clip(base_c * diff + spec_col, 0.0, 255.0).astype(np.uint8)
        c_slice = img_buf[iy0:iy1 + 1, ix0:ix1 + 1]
        c_slice[hit, :3] = rgb
        c_slice[hit, 3] = 255

    im = Image.fromarray(img_buf, 'RGBA').resize((256, 256), Image.LANCZOS)
    im.save(out_png, 'PNG', optimize=True)


# ==============================================================================
# Reusable Sculptural Firearm & Crossbow Sub-Assembly Builders (Zero Flat Boxes!)
# ==============================================================================
def add_sculpted_gunstock(mesh, z_butt, z_fore, style='musket', uv_stock=PbrAtlas512.UV_HERO, uv_butt=None,
                          n_z=30, n_k=16, cheek_swell=0.005):
    """Sculpt an ergonomic 3D contoured rifle/musket/arquebus stock + wrist + forestock trough.
      - Trigger wrist passes cleanly through [0, 0.018, 0.0] so trigger guard sits around [0, -0.02, 0.0]!
      - Hero UV maps seamlessly across the broad side cheeks of the buttstock & forestock!
    """
    zs = np.linspace(z_butt, z_fore, n_z)
    angs = np.linspace(0.0, 2.0 * math.pi, n_k, endpoint=False)
    rings = np.zeros((n_z, n_k, 3), dtype=float)

    for i, z in enumerate(zs):
        if z <= 0.04:
            u = min(1.0, max(0.0, (z - z_butt) / max(1e-4, 0.04 - z_butt)))  # 0 at buttplate, 1 at lock receiver
            if style == 'jezail':
                yc = -0.062 * ((1.0 - u) ** 1.35) + 0.032 * (u ** 2.0) + 0.014 * math.sin(math.pi * u)
                hy = 0.058 * ((1.0 - u) ** 1.65) + 0.020
                hx = 0.018 * (1.0 - 0.16 * u)
            elif style == 'pentagonal':  # Ottoman/Vothic Janissary tufek pentagonal stock
                yc = -0.042 * ((1.0 - u) ** 1.2) + 0.030 * (u ** 1.8)
                hy = 0.062 * ((1.0 - u) ** 1.25) + 0.021
                hx = 0.021 * (1.0 - 0.22 * u)
            elif style == 'tanegashima':  # Japanese pistol-cheek arquebus stock (short steep cheek stock!)
                yc = -0.034 * ((1.0 - u) ** 1.4) + 0.034 * (u ** 1.5)
                hy = 0.040 * ((1.0 - u) ** 1.15) + 0.020
                hx = 0.017 * (1.0 - 0.15 * u)
            elif style == 'skeleton':  # Sleek modern/alloy skeleton stock
                yc = -0.022 * (1.0 - u) + 0.034 * u
                hy = 0.048 * ((1.0 - u) ** 1.4) + 0.018
                hx = 0.015
            else:  # Classic European/Republic/Voltigeur/Cheek-stock musket
                comb = 0.014 * math.exp(-(((u - 0.36) / 0.22) ** 2))
                yc = -0.038 * ((1.0 - u) ** 1.25) + 0.034 * (u ** 1.85) + comb
                hy = 0.056 * ((1.0 - u) ** 1.30) + 0.020
                hx = 0.020 * (1.0 - 0.20 * u) + cheek_swell * math.exp(-(((u - 0.38) / 0.20) ** 2))
        else:
            # Forestock cradling underside of barrel along +Z
            uf = min(1.0, max(0.0, (z - 0.04) / max(1e-4, z_fore - 0.04)))
            yc = 0.046 + 0.008 * uf
            hy = 0.022 * (1.0 - 0.34 * uf)
            hx = 0.018 * (1.0 - 0.30 * uf)

        for k, a in enumerate(angs):
            ca, sa = math.cos(a), math.sin(a)
            dy = hy * ca
            dx = hx * sa
            if style == 'pentagonal' and z < -0.05:
                # Crisp pentagonal faceted Ottoman tufek comb & flats!
                dy = hy * np.sign(ca) * (abs(ca) ** 0.78)
                dx = hx * np.sign(sa) * (abs(sa) ** 0.78)
            if z > 0.05 and ca > 0.35:
                # Concave barrel-bed channel along top (+Y) of forestock!
                dy *= 0.58
            rings[i, k] = [dx, yc + dy, z]

    add_loft(mesh, rings, uv_stock, cap0=True, cap1=True)

    if uv_butt is not None:
        # Sculpted metallic/bone buttplate cap at z_butt!
        r_b0 = rings[0]
        r_b1 = rings[1].copy()
        r_b0_out = r_b0.copy()
        r_b0_out[:, 2] -= 0.010
        add_loft(mesh, np.stack([r_b0_out * [0.88, 0.92, 1.0], r_b0 * [1.03, 1.03, 1.0], r_b1 * [1.02, 1.02, 1.0]], axis=0),
                 uv_butt, cap0=True, cap1=False)


def add_trigger_and_guard(mesh, uv_metal, z_shift=0.0, ornate_scroll=True):
    """Sculpt trigger guard bow, tang, and curved trigger blade right at [0, 0, 0] (`grip: trigger`)."""
    # Ergonomic wrist pistol-swell right around [0, 0, 0]
    tg_pts = [
        [0.0, 0.018, -0.056 + z_shift],
        [0.0, -0.028, -0.026 + z_shift],
        [0.0, -0.036, 0.008 + z_shift],
        [0.0, -0.024, 0.038 + z_shift],
        [0.0, 0.026, 0.054 + z_shift],
    ]
    sweep_curve(mesh, tg_pts, 0.0055, 0.0075, uv_metal, n_sides=10)
    if ornate_scroll:
        # Rear spur scroll under pistol wrist
        sweep_curve(mesh, [[0.0, -0.024, -0.030 + z_shift], [0.0, -0.044, -0.052 + z_shift], [0.0, -0.034, -0.068 + z_shift]],
                    [0.005, 0.0045, 0.003], [0.007, 0.006, 0.004], uv_metal, n_sides=8)
    # Curved finger trigger inside guard at [0, 0, 0]
    sweep_curve(mesh, [[0.0, 0.024, 0.012 + z_shift], [0.0, -0.004, 0.006 + z_shift], [0.0, -0.020, -0.006 + z_shift]],
                [0.0045, 0.0035, 0.0022], [0.0032, 0.0028, 0.0020], uv_metal, n_sides=8)


def add_flintlock_assembly(mesh, uv_plate, uv_brass, y_lock=0.056, z_lock=0.020):
    """Sculpt detailed +X side lockplate, flash-pan, frizzen spring, and swan-neck flint cock."""
    sweep_curve(mesh, [[0.019, y_lock, z_lock - 0.052], [0.021, y_lock + 0.002, z_lock + 0.058]],
                [0.015, 0.012], [0.005, 0.005], uv_plate, n_sides=10)
    # Swan-neck cock + flint jaws
    cock = [
        [0.024, y_lock - 0.002, z_lock - 0.012],
        [0.026, y_lock + 0.024, z_lock - 0.024],
        [0.026, y_lock + 0.050, z_lock - 0.004],
        [0.024, y_lock + 0.044, z_lock + 0.020],
    ]
    sweep_curve(mesh, cock, [0.008, 0.006, 0.007, 0.010], [0.005, 0.004, 0.004, 0.006], uv_brass, n_sides=8)
    # Priming pan & curved steel frizzen
    sweep_curve(mesh, [[0.024, y_lock + 0.006, z_lock + 0.024], [0.025, y_lock + 0.044, z_lock + 0.036]],
                [0.009, 0.006], [0.006, 0.004], uv_plate, n_sides=8)


def add_matchlock_serpentine(mesh, uv_plate, uv_brass, uv_cord, y_lock=0.056, z_lock=0.025):
    """Sculpt brass matchlock lockplate, covered priming pan, S-curved serpentine match-arm & glowing slow-match cord."""
    sweep_curve(mesh, [[0.019, y_lock, z_lock - 0.050], [0.020, y_lock, z_lock + 0.055]],
                [0.014, 0.012], [0.005, 0.005], uv_plate, n_sides=10)
    serp = [
        [0.024, y_lock - 0.006, z_lock - 0.020],
        [0.025, y_lock + 0.034, z_lock - 0.032],
        [0.025, y_lock + 0.056, z_lock + 0.002],
        [0.023, y_lock + 0.036, z_lock + 0.028],
    ]
    sweep_curve(mesh, serp, [0.007, 0.006, 0.006, 0.008], [0.005, 0.004, 0.004, 0.005], uv_brass, n_sides=8)
    # Braided slow-match cord coiled from serpentine jaws down along wrist
    cord = [[0.024, y_lock + 0.038, z_lock + 0.030], [0.028, y_lock + 0.012, z_lock - 0.010], [0.022, y_lock - 0.022, z_lock - 0.045]]
    sweep_curve(mesh, cord, 0.0038, 0.0038, uv_cord, n_sides=8)


def add_barrel_and_bands(mesh, z_breech, z_muzzle, y_bar=0.070, r_breech=0.0165, r_mid=0.0125, muzzle_flare=0.004,
                         n_sides_bar=12, band_zs=(), uv_barrel=PbrAtlas512.UV_HERO, uv_band=None, ramrod_uv=None):
    """Sculpt tapered octagonal/round barrel with optional bell/tulip muzzle, barrel bands, sights, and ramrod."""
    zs = np.linspace(z_breech, z_muzzle, 24)
    rs = []
    for z in zs:
        u = min(1.0, max(0.0, (z - z_breech) / max(1e-4, z_muzzle - z_breech)))
        base_r = r_breech * (1.0 - u) + r_mid * u
        bell = muzzle_flare * (max(0.0, (u - 0.84) / 0.16) ** 1.55)
        rs.append(base_r + bell)
    sweep_curve(mesh, [[0.0, y_bar, z] for z in zs], rs, rs, uv_barrel, n_sides=n_sides_bar)
    # Recessed dark bore lip ring at muzzle tip!
    r_end = rs[-1]
    sweep_curve(mesh, [[0.0, y_bar, z_muzzle - 0.004], [0.0, y_bar, z_muzzle + 0.003]],
                [r_end * 0.92, r_end * 0.72], [r_end * 0.92, r_end * 0.72], uv_band if uv_band else uv_barrel, n_sides=max(12, n_sides_bar))

    if uv_band is not None:
        for zb in band_zs:
            u = min(1.0, max(0.0, (zb - z_breech) / max(1e-4, z_muzzle - z_breech)))
            rb = r_breech * (1.0 - u) + r_mid * u
            sweep_curve(mesh, [[0.0, y_bar - 0.010, zb - 0.011], [0.0, y_bar - 0.010, zb + 0.011]],
                        rb + 0.011, rb + 0.0055, uv_band, n_sides=14)
        # Rear notch sight & front blade sight on +Y!
        sweep_curve(mesh, [[0.0, y_bar + r_breech, z_breech + 0.055], [0.0, y_bar + r_breech, z_breech + 0.085]],
                    0.006, 0.006, uv_band, n_sides=8)
        sweep_curve(mesh, [[0.0, y_bar + rs[-2], z_muzzle - 0.032], [0.0, y_bar + rs[-2] + 0.010, z_muzzle - 0.018]],
                    [0.005, 0.002], [0.003, 0.0015], uv_band, n_sides=6)

    if ramrod_uv is not None:
        z_rod_end = z_muzzle - 0.025
        sweep_curve(mesh, [[0.0, y_bar - 0.024, 0.08], [0.0, y_bar - 0.021, z_rod_end - 0.02], [0.0, y_bar - 0.021, z_rod_end]],
                    [0.0042, 0.0042, 0.0065], [0.0042, 0.0042, 0.0065], ramrod_uv, n_sides=8)


def add_crossbow_base(mesh, z_butt=-0.34, z_nose=0.46, prod_span=0.68, prod_z=0.38, prod_sweep=0.14,
                      uv_tiller=PbrAtlas512.UV_HERO, uv_prod=None, uv_metal=None, uv_string=None, uv_fletch=None,
                      prod_n_sides=10, stirrup=True, seated_bolt=True):
    """Sculpt a complete 3D contoured crossbow tiller, pistol-trigger grip, prod, cocked bowstring, stirrup & bolt."""
    uv_prod = uv_tiller if uv_prod is None else uv_prod
    uv_metal = uv_tiller if uv_metal is None else uv_metal
    uv_string = uv_metal if uv_string is None else uv_string
    uv_fletch = uv_metal if uv_fletch is None else uv_fletch

    # 1. Sculpted cheek-stock & grooved bolt-track tiller along Z (z_butt .. z_nose)
    zs = np.linspace(z_butt, z_nose, 26)
    n_k = 14
    angs = np.linspace(0.0, 2.0 * math.pi, n_k, endpoint=False)
    rings = np.zeros((len(zs), n_k, 3), dtype=float)
    for i, z in enumerate(zs):
        if z < 0.02:
            u = min(1.0, max(0.0, (z - z_butt) / max(1e-4, 0.02 - z_butt)))
            yc = 0.015 * (1.0 - u) + 0.056 * u
            hy = 0.048 * ((1.0 - u) ** 1.25) + 0.022
            hx = 0.019 * (1.0 - 0.15 * u)
        else:
            uf = (z - 0.02) / max(1e-4, z_nose - 0.02)
            yc = 0.058 + 0.006 * uf
            hy = 0.022 * (1.0 - 0.22 * uf)
            hx = 0.020 * (1.0 - 0.18 * uf)
        for k, a in enumerate(angs):
            ca, sa = math.cos(a), math.sin(a)
            dy = hy * ca
            if z > -0.02 and ca > 0.55:
                # Flight groove channel along +Y top of tiller!
                dy *= 0.72
            rings[i, k] = [hx * sa, yc + dy, z]
    add_loft(mesh, rings, uv_tiller, cap0=True, cap1=True)

    # Ergonomic vertical/raked pistol-trigger grip from [0, -0.058, -0.012] through [0, 0, 0] into tiller [0, +0.052, +0.018]
    grip_pts = [[0.0, -0.058, -0.014], [0.0, -0.022, -0.005], [0.0, 0.016, 0.006], [0.0, 0.052, 0.018]]
    sweep_curve(mesh, grip_pts, [0.018, 0.016, 0.016, 0.019], [0.014, 0.013, 0.013, 0.015], uv_tiller, n_sides=12)
    add_trigger_and_guard(mesh, uv_metal, z_shift=0.012, ornate_scroll=False)

    # Revolving bronze nut / cocking latch at z = +0.045, y = +0.078
    sweep_curve(mesh, [[-0.016, 0.076, 0.045], [0.016, 0.076, 0.045]], 0.014, 0.014, uv_metal, n_sides=12, flute_amp=0.12, flute_freq=6)

    # 2. Horizontal bow prod spanning +/-X across [-prod_span/2 .. +prod_span/2] at y = +0.068!
    hx_max = prod_span * 0.5
    xs = np.linspace(-hx_max, hx_max, 25)
    prod_pts, rz_p, rx_p = [], [], []
    for x in xs:
        ux = abs(x) / hx_max
        zp = prod_z - prod_sweep * (ux ** 1.85)
        yp = 0.068 + 0.006 * (ux ** 2)
        prod_pts.append([x, yp, zp])
        rz_p.append(0.018 * (1.0 - 0.52 * ux) + 0.004)
        rx_p.append(0.011 * (1.0 - 0.48 * ux) + 0.003)
    sweep_curve(mesh, prod_pts, rz_p, rx_p, uv_prod, n_sides=prod_n_sides)
    # Prod binding irons / bridal clamp at nose
    sweep_curve(mesh, [[0.0, 0.066, prod_z - 0.028], [0.0, 0.066, prod_z + 0.024]], 0.028, 0.026, uv_metal, n_sides=10)

    # 3. Taut V-drawn bowstring from left nock -> cocked nut (z=+0.045) -> right nock!
    z_nock = prod_z - prod_sweep
    y_nock = 0.074
    for sgn in (-1.0, 1.0):
        sweep_curve(mesh, [[sgn * hx_max * 0.97, y_nock, z_nock], [0.0, 0.080, 0.046]], 0.0035, 0.0035, uv_string, n_sides=6)

    # 4. Foot-stirrup loop projecting forward along +Z beyond nose!
    if stirrup:
        st_angs = np.linspace(-0.5 * math.pi, 0.5 * math.pi, 15)
        st_pts = [[0.068 * math.sin(a), 0.062 - 0.018 * math.cos(a), z_nose - 0.010 + 0.095 * math.cos(a)] for a in st_angs]
        sweep_curve(mesh, st_pts, 0.0065, 0.0065, uv_metal, n_sides=8)

    # 5. Seated quarrel / armor-piercing bolt in flight track (+Z)!
    if seated_bolt:
        z_b0, z_b1 = 0.048, z_nose + 0.085
        sweep_curve(mesh, [[0.0, 0.083, z_b0], [0.0, 0.083, z_b1 - 0.055]], 0.0050, 0.0050, uv_prod, n_sides=8)
        # Diamond bodkin bolt head at +Z tip
        sweep_curve(mesh, [[0.0, 0.083, z_b1 - 0.058], [0.0, 0.083, z_b1 - 0.032], [0.0, 0.083, z_b1]],
                    [0.007, 0.012, 0.0015], [0.007, 0.012, 0.0015], uv_metal, n_sides=4)
        # Twin fletching vanes
        for sx_v in (-1.0, 1.0):
            sweep_curve(mesh, [[sx_v * 0.004, 0.086, z_b0 + 0.015], [sx_v * 0.016, 0.092, z_b0 + 0.055], [sx_v * 0.005, 0.085, z_b0 + 0.095]],
                        [0.002, 0.006, 0.002], [0.0015, 0.002, 0.0015], uv_fletch, n_sides=6)


def make_rifle_entry(pid, label, people, culture_label, subset):
    return {
        'id': pid,
        'label': label,
        'hand': 'R',
        'kind': 'rifle',
        'glb': f"pieces/props/{pid}.glb",
        'grip': 'trigger',
        'people': people,
        'culture_label': culture_label,
        'subset': subset,
        'src': 'build_arsenal_gunpowder_ranged.py',
        'support': [0.0, 0.06, 0.16, 0.0, 0.06, 0.44],
        'stock': [0.0, 0.0, -0.08, 0.0, 0.0, -0.39, 0.045, 0.02, 0.06],
    }


def make_crossbow_entry(pid, label, people, culture_label, subset):
    return {
        'id': pid,
        'label': label,
        'hand': 'R',
        'kind': 'crossbow',
        'glb': f"pieces/props/{pid}.glb",
        'grip': 'trigger',
        'people': people,
        'culture_label': culture_label,
        'subset': subset,
        'src': 'build_arsenal_gunpowder_ranged.py',
        'support': [0.0, 0.055, 0.10, 0.0, 0.055, 0.28],
        'stock': [0.0, 0.035, -0.11, 0.0, 0.035, -0.33, 0.035, 0.0175, 0.045],
    }


def make_pistol_entry(pid, label, people, culture_label, subset):
    return {
        'id': pid,
        'label': label,
        'hand': 'R',
        'kind': 'pistol',
        'glb': f"pieces/props/{pid}.glb",
        'grip': 'trigger',
        'people': people,
        'culture_label': culture_label,
        'subset': subset,
        'src': 'build_arsenal_gunpowder_ranged.py',
    }


# ==============================================================================
# 26 BESPOKE GUNPOWDER FIREARMS & MECHANICAL CROSSBOWS
# ==============================================================================

# 1. msh_rep_roketstad_rifled_musket (iron_republic, rifle, 1.42 m — with socketed triangular steel bayonet!)
def build_rep_roketstad_rifled_musket():
    atlas = PbrAtlas512()
    atlas.set_hero_base('wood.totem.adzed', tint=(0.54, 0.30, 0.18), contrast=1.18, rough_bias=-0.14, repeat_y=2.5, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 14)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    brass = (234, 192, 78, 248)
    # Roketstad Arsenal brass cartouche medallion & crisp checkered grip diamond panel!
    hd.ellipse([78, 300, 178, 412], fill=(214, 172, 64, 245), outline=brass, width=5)
    md.ellipse([78, 300, 178, 412], fill=238)
    for k in range(8):
        a = 2.0 * math.pi * k / 8.0
        hd.line([(128, 356), (128 + 38 * math.cos(a), 356 + 44 * math.sin(a))], fill=(52, 38, 18, 225), width=3)
    for yk in range(130, 250, 14):
        hd.line([(36, yk), (220, yk + 26)], fill=(46, 26, 16, 195), width=2)
        hd.line([(220, yk), (36, yk + 26)], fill=(46, 26, 16, 195), width=2)
    atlas.overlay_hero_art(hero_im, rough_val=0.40, bump_strength=2.8, met_pil=met_im)

    uv_steel = atlas.set_slot(0, 'armor.republic.cuirass_steel', tint=(0.94, 0.96, 1.00), contrast=1.2, metallic=0.92, rough_bias=-0.30)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.20, 0.98, 0.50), metallic=0.92, rough_bias=-0.30)
    uv_bayo = atlas.set_slot(2, 'metal.paktong.brushed', tint=(0.96, 0.98, 1.02), metallic=0.95, rough_bias=-0.36)
    uv_sling = atlas.set_slot(3, 'leather.buckskin', tint=(0.52, 0.34, 0.20), contrast=1.18)

    m = SculptMesh()
    # 1.42 m total Z span: z = -0.38 (brass buttplate) -> +0.76 (rifled musket muzzle) -> +1.04 (socketed triangular steel bayonet!)
    add_sculpted_gunstock(m, -0.38, 0.68, style='musket', uv_stock=PbrAtlas512.UV_HERO, uv_butt=uv_brass)
    add_trigger_and_guard(m, uv_brass)
    add_flintlock_assembly(m, uv_steel, uv_brass, y_lock=0.056, z_lock=0.020)
    add_barrel_and_bands(m, -0.01, 0.76, y_bar=0.070, r_breech=0.0165, r_mid=0.0125, muzzle_flare=0.002,
                         n_sides_bar=12, band_zs=(0.18, 0.42, 0.64), uv_barrel=uv_steel, uv_band=uv_brass, ramrod_uv=uv_steel)
    # Socketed Roketstad triangular hollow-ground steel bayonet (+0.72 .. +1.04 along +Z)!
    sweep_curve(m, [[0.0, 0.070, 0.715], [0.0, 0.070, 0.765]], 0.0155, 0.0155, uv_steel, n_sides=12)
    elbow = [[0.0, 0.070, 0.755], [0.0, 0.045, 0.775], [0.0, 0.036, 0.805]]
    sweep_curve(m, elbow, [0.009, 0.008, 0.009], [0.009, 0.008, 0.009], uv_steel, n_sides=8)
    bayo_zs = np.linspace(0.795, 1.040, 14)
    r_by = [0.0125 * ((1.0 - (z - 0.795) / 0.245) ** 0.75) + 0.0012 for z in bayo_zs]
    sweep_curve(m, [[0.0, 0.036, z] for z in bayo_zs], r_by, r_by, uv_bayo, n_sides=3, flute_amp=0.14, flute_freq=3)
    # Leather parade sling hanging cleanly beneath forestock/butt
    sling = [[0.0, -0.035, -0.22], [0.0, -0.072, 0.08], [0.0, -0.052, 0.32], [0.0, 0.034, 0.42]]
    sweep_curve(m, sling, 0.004, 0.011, uv_sling, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_rep_roketstad_rifled_musket', 'Roketstad Rifled Bayonet Musket',
                             'iron_republic', 'Iron Republic', 'Republic Firearms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 2. msh_clan_salpetervik_bronze_arquebus (rustic_clansmen, rifle, 1.22 m)
def build_clan_salpetervik_bronze_arquebus():
    atlas = PbrAtlas512()
    atlas.set_hero_base('free-clans/falu-fir-check', tint=(1.04, 0.62, 0.52), contrast=1.18, rough_bias=-0.04, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    bronze = (212, 162, 74, 248)
    cream = (242, 232, 206, 238)
    # Carved Free Clans stag-antler & falu-red rune band inlays along cheek-stock!
    hd.rounded_rectangle([18, 22, 238, 490], radius=28, outline=bronze, width=7)
    for yk in (120, 260, 390):
        hd.polygon([(128, yk - 34), (186, yk), (128, yk + 34), (70, yk)], fill=(148, 38, 28, 235), outline=cream, width=4)
    atlas.overlay_hero_art(hero_im, met_val=0.12, rough_val=0.52, bump_strength=3.0)

    uv_bronze = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.15, 0.86, 0.46), metallic=0.90, rough_bias=-0.26)
    uv_bone = atlas.set_slot(1, 'plaster.ganch.carved', tint=(0.96, 0.92, 0.82), contrast=0.88, rough_bias=-0.16)
    uv_iron = atlas.set_slot(2, 'armor.lamellar.iron', tint=(0.68, 0.70, 0.74), metallic=0.86, rough_bias=-0.18)
    uv_cord = atlas.set_slot(3, 'fibre.rope', tint=(0.86, 0.64, 0.36), contrast=1.2)

    m = SculptMesh()
    # 1.22 m Salpetervik Cast-Bronze Matchlock Arquebus: z = -0.37 (antler-inlaid falu birch cheek-stock) to z = +0.85 (bell muzzle)!
    add_sculpted_gunstock(m, -0.37, 0.72, style='musket', uv_stock=PbrAtlas512.UV_HERO, uv_butt=uv_bone, cheek_swell=0.009)
    add_trigger_and_guard(m, uv_bronze)
    add_matchlock_serpentine(m, uv_iron, uv_bronze, uv_cord)
    # Octagonal-to-round cast bronze barrel flaring into a bold Salpetervik cannon-bell muzzle!
    add_barrel_and_bands(m, -0.01, 0.85, y_bar=0.070, r_breech=0.0185, r_mid=0.0140, muzzle_flare=0.014,
                         n_sides_bar=8, band_zs=(0.16, 0.38, 0.60), uv_barrel=uv_bronze, uv_band=uv_iron, ramrod_uv=uv_bone)
    # Cast bronze reinforcing rings along barrel breech
    for zr in (0.04, 0.11, 0.81):
        sweep_curve(m, [[0.0, 0.070, zr - 0.008], [0.0, 0.070, zr + 0.008]], 0.022, 0.022, uv_bronze, n_sides=12)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_clan_salpetervik_bronze_arquebus', 'Salpetervik Cast-Bronze Matchlock Arquebus',
                             'rustic_clansmen', 'Free Clans', 'Free Clans Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 3. msh_izani_aidol_voltigeur_musket (izani, rifle, 1.28 m)
def build_izani_aidol_voltigeur_musket():
    atlas = PbrAtlas512()
    atlas.set_hero_base('wood.totem.adzed.b', tint=(0.56, 0.34, 0.20), contrast=1.20, rough_bias=-0.16, repeat_y=2.4, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 16)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    gold = (242, 202, 84, 252)
    # Fluted walnut stock grooves + gilded Imperial Izani sun-orb & spread-wing eagle crest on stock!
    for x_f in range(36, 224, 22):
        hd.line([(x_f, 40), (x_f, 240)], fill=(42, 22, 12, 185), width=4)
    # Imperial Eagle & Sun-Orb medallion
    hd.ellipse([86, 326, 170, 410], fill=gold, outline=(146, 98, 28, 250), width=4)
    hd.polygon([(38, 344), (128, 368), (218, 344), (192, 392), (128, 384), (64, 392)], fill=gold)
    md.ellipse([86, 326, 170, 410], fill=245)
    md.polygon([(38, 344), (128, 368), (218, 344), (192, 392), (128, 384), (64, 392)], fill=245)
    atlas.overlay_hero_art(hero_im, rough_val=0.36, bump_strength=3.0, met_pil=met_im)

    uv_steel = atlas.set_slot(0, 'metal.paktong.brushed', tint=(0.92, 0.95, 1.00), metallic=0.92, rough_bias=-0.32)
    uv_gilt = atlas.set_slot(1, 'iziz/clavus-sun-orb', tint=(1.12, 1.00, 0.62), contrast=1.2, metallic=0.88, rough_bias=-0.28)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.52), metallic=0.94, rough_bias=-0.32)
    uv_leather = atlas.set_slot(3, 'leather.polished', tint=(0.68, 0.18, 0.16), contrast=1.18)

    m = SculptMesh()
    # 1.28 m Dilihan / Aidol Voltigeur Rifled Flintlock: z = -0.38 to +0.90!
    add_sculpted_gunstock(m, -0.38, 0.78, style='musket', uv_stock=PbrAtlas512.UV_HERO, uv_butt=uv_brass, cheek_swell=0.007)
    add_trigger_and_guard(m, uv_brass)
    add_flintlock_assembly(m, uv_brass, uv_brass, y_lock=0.058, z_lock=0.022)
    add_barrel_and_bands(m, -0.01, 0.90, y_bar=0.070, r_breech=0.016, r_mid=0.012, muzzle_flare=0.003,
                         n_sides_bar=14, band_zs=(0.20, 0.48, 0.74), uv_barrel=uv_steel, uv_band=uv_brass, ramrod_uv=uv_brass)
    # Brass sling swivels + Imperial crimson leather voltigeur sling!
    for zs_sw, ys_sw in ((-0.24, -0.038), (0.48, 0.038)):
        add_torus_ring(m, [0.0, ys_sw, zs_sw], 0.014, 0.0035, 0.0035, uv_brass, axis='x', n_seg=14)
    sweep_curve(m, [[0.0, -0.045, -0.24], [0.0, -0.088, 0.12], [0.0, 0.032, 0.48]], 0.004, 0.012, uv_leather, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_izani_aidol_voltigeur_musket', 'Aidol Voltigeur Brass-Lock Rifle',
                             'izani', 'Izani', 'Imperial & March Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 4. msh_izani_legion_manuballista (izani, crossbow, 0.90 m)
def build_izani_legion_manuballista():
    atlas = PbrAtlas512()
    atlas.set_hero_base('iziz/lamellar-ancient-watch', tint=(1.04, 0.96, 0.82), contrast=1.20, metallic=0.65, rough_bias=-0.18, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    gold = (238, 198, 82, 248)
    crimson = (176, 30, 32, 240)
    hd.rectangle([16, 18, 240, 494], outline=gold, width=8)
    hd.rectangle([48, 60, 208, 452], fill=crimson, outline=gold, width=4)
    # Roman-Izani fulmen lightning-bolts on tiller cheeks
    hd.polygon([(128, 110), (168, 240), (138, 240), (172, 402), (88, 260), (118, 260)], fill=gold)
    atlas.overlay_hero_art(hero_im, met_val=0.72, rough_val=0.34, bump_strength=3.0)

    uv_bronze = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.18, 0.94, 0.48), metallic=0.92, rough_bias=-0.28)
    uv_steel = atlas.set_slot(1, 'armor.republic.cuirass_steel', tint=(0.90, 0.93, 0.98), metallic=0.92, rough_bias=-0.30)
    uv_sinew = atlas.set_slot(2, 'fibre.rope', tint=(0.78, 0.64, 0.42), contrast=1.2)
    uv_crimson = atlas.set_slot(3, 'cloth.silk', tint=(0.88, 0.16, 0.16), contrast=1.18)

    m = SculptMesh()
    # 0.90 m Roman-Izani Torsion-Cylinder Manuballista: z = -0.35 to +0.55!
    add_crossbow_base(m, z_butt=-0.35, z_nose=0.45, prod_span=0.66, prod_z=0.38, prod_sweep=0.15,
                      uv_tiller=PbrAtlas512.UV_HERO, uv_prod=uv_steel, uv_metal=uv_bronze, uv_string=uv_sinew, uv_fletch=uv_crimson)
    # Roman/Byzantine TWIN VERTICAL BRONZE TORSION-SPRING CYLINDERS (*modioli*) & kambestrion frame at x = +-0.105, z = +0.36!
    for sx_t in (-1.0, 1.0):
        sweep_curve(m, [[sx_t * 0.105, y, 0.365] for y in (0.015, 0.030, 0.110, 0.125)],
                    [0.032, 0.028, 0.028, 0.032], [0.032, 0.028, 0.028, 0.032], uv_bronze, n_sides=14, flute_amp=0.06, flute_freq=8)
        # Sinew torsion bundle inside cylinder caps
        sweep_curve(m, [[sx_t * 0.105, 0.008, 0.365], [sx_t * 0.105, 0.132, 0.365]], 0.018, 0.018, uv_sinew, n_sides=10)
    # Upper & lower bronze kambestrion cross-bridges + arched sighting bridge!
    for yb in (0.022, 0.118):
        sweep_curve(m, [[-0.130, yb, 0.365], [+0.130, yb, 0.365]], 0.012, 0.014, uv_bronze, n_sides=8)
    # Rear ratchet windlass crank handle on +X buttstock
    sweep_curve(m, [[0.018, 0.055, -0.18], [0.052, 0.055, -0.18], [0.052, 0.095, -0.22]], 0.007, 0.007, uv_steel, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = make_crossbow_entry('msh_izani_legion_manuballista', 'Izani Legion Torsion Manuballista',
                                'izani', 'Izani', 'Imperial & March Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 5. msh_voth_janissary_solar_tufek (chichani, rifle, 1.36 m)
def build_voth_janissary_solar_tufek():
    atlas = PbrAtlas512()
    atlas.set_hero_base('voth/blitrit-diamond-brocade', tint=(0.76, 0.42, 0.92), contrast=1.22, rough_bias=-0.22, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 18)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    gold = (244, 204, 82, 252)
    purple = (72, 24, 98, 235)
    # Imperial Vothic purple lacquer with gilded Sun-Diamond & radiant solar rays!
    hd.rectangle([12, 16, 244, 496], fill=purple, outline=gold, width=8)
    md.rectangle([12, 16, 244, 496], outline=242, width=8)
    cx, cy = 128, 330
    for k in range(12):
        a = 2.0 * math.pi * k / 12.0
        hd.line([(cx, cy), (cx + 76 * math.cos(a), cy + 110 * math.sin(a))], fill=gold, width=4)
        md.line([(cx, cy), (cx + 76 * math.cos(a), cy + 110 * math.sin(a))], fill=240, width=4)
    hd.polygon([(cx, cy - 58), (cx + 46, cy), (cx, cy + 58), (cx - 46, cy)], fill=gold, outline=(120, 40, 140, 255), width=4)
    md.polygon([(cx, cy - 58), (cx + 46, cy), (cx, cy + 58), (cx - 46, cy)], fill=248)
    atlas.overlay_hero_art(hero_im, rough_val=0.28, bump_strength=3.2, met_pil=met_im)

    uv_damascus = atlas.set_slot(0, 'shumari/shamshir-watered-steel', tint=(0.84, 0.88, 0.94), contrast=1.25, metallic=0.90, rough_bias=-0.28)
    uv_gilt = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.24, 1.02, 0.48), metallic=0.94, rough_bias=-0.32)
    uv_ivory = atlas.set_slot(2, 'plaster.ganch.carved', tint=(0.97, 0.94, 0.86), contrast=0.85, rough_bias=-0.20)
    uv_cord = atlas.set_slot(3, 'cloth.silk.golden_cable', tint=(1.12, 0.88, 0.36), contrast=1.2)

    m = SculptMesh()
    # 1.36 m Heavy Vothic Chosen Janissary Solar Tufek: z = -0.38 (pentagonal purple-lacquered buttstock) to +0.98!
    add_sculpted_gunstock(m, -0.38, 0.84, style='pentagonal', uv_stock=PbrAtlas512.UV_HERO, uv_butt=uv_ivory)
    add_trigger_and_guard(m, uv_gilt)
    add_matchlock_serpentine(m, uv_gilt, uv_gilt, uv_cord)
    # Heavy octagonal trench-musket barrel with gilded Vothic Sun-Diamond collar & polygonal tulip muzzle!
    add_barrel_and_bands(m, -0.01, 0.98, y_bar=0.072, r_breech=0.0185, r_mid=0.0145, muzzle_flare=0.008,
                         n_sides_bar=8, band_zs=(0.14, 0.34, 0.54, 0.74), uv_barrel=uv_damascus, uv_band=uv_gilt, ramrod_uv=uv_gilt)
    # Sculpted 3D gilded Vothic Sun-Diamond flange collar near breech (z = +0.09)
    sweep_curve(m, [[0.0, 0.072, 0.065], [0.0, 0.072, 0.095], [0.0, 0.072, 0.125]],
                [0.020, 0.032, 0.020], [0.020, 0.032, 0.020], uv_gilt, n_sides=8, flute_amp=0.14, flute_freq=8)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_voth_janissary_solar_tufek', 'Vothic Janissary Gilded Solar Tufek',
                             'chichani', 'Chichani (Voth)', 'Vothic Firearms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 6. msh_voth_drum_boiler_blunderbuss (voth_arcologies, rifle, 1.02 m)
def build_voth_drum_boiler_blunderbuss():
    atlas = PbrAtlas512()
    atlas.set_hero_base('bandits/shipbreaker-riveted-patchwork', tint=(0.94, 0.86, 0.78), contrast=1.22, metallic=0.68, rough_bias=-0.12, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Drum Arcology stencil stripes & boiler rivet plates
    hd.rectangle([0, 180, 256, 232], fill=(224, 168, 42, 235))
    for xk in range(-30, 270, 36):
        hd.polygon([(xk, 232), (xk + 18, 180), (xk + 34, 180), (xk + 16, 232)], fill=(28, 26, 26, 240))
    atlas.overlay_hero_art(hero_im, met_val=0.45, rough_val=0.50, bump_strength=3.0)

    uv_wood = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.48, 0.34, 0.24), contrast=1.2)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.18, 0.92, 0.46), metallic=0.92, rough_bias=-0.28)
    uv_pipe = atlas.set_slot(2, 'armor.lamellar.iron', tint=(0.58, 0.60, 0.64), metallic=0.88, rough_bias=-0.16)
    uv_copper = atlas.set_slot(3, 'dalab/cahokia-copper-repousse', tint=(1.16, 0.76, 0.48), metallic=0.90, rough_bias=-0.24)
    uv_dial = atlas.set_slot(4, 'ceramic.mask.porcelain', tint=(0.98, 0.96, 0.88), contrast=0.85, rough_bias=-0.38)

    m = SculptMesh()
    # 1.02 m Drum Vinvolk Scrap-Boiler Blunderbuss: z = -0.37 to +0.65 (massive wide brass bell-mouth)!
    add_sculpted_gunstock(m, -0.37, 0.46, style='musket', uv_stock=uv_wood, uv_butt=uv_pipe)
    add_trigger_and_guard(m, uv_pipe)
    # Wire-lashed high-pressure steam pipe barrel flaring into a HUGE brass blunderbuss bell-mouth (r_muzzle = 0.048 m)!
    add_barrel_and_bands(m, -0.02, 0.65, y_bar=0.072, r_breech=0.021, r_mid=0.018, muzzle_flare=0.032,
                         n_sides_bar=16, band_zs=(0.12, 0.28, 0.42), uv_barrel=PbrAtlas512.UV_HERO, uv_band=uv_copper)
    # Flared brass trumpet rim collar at z = 0.54 .. 0.65
    sweep_curve(m, [[0.0, 0.072, z] for z in (0.52, 0.59, 0.65, 0.642)],
                [0.021, 0.034, 0.052, 0.042], [0.021, 0.034, 0.052, 0.042], uv_brass, n_sides=18)
    # Side-mounted brass & porcelain boiler PRESSURE-GAUGE DIAL + copper steam-bypass pipe on +X!
    sweep_curve(m, [[0.020, 0.068, 0.035], [0.038, 0.068, 0.035]], 0.022, 0.022, uv_brass, n_sides=14)
    sweep_curve(m, [[0.036, 0.068, 0.035], [0.041, 0.068, 0.035]], 0.017, 0.017, uv_dial, n_sides=14)
    sweep_curve(m, [[0.022, 0.068, 0.035], [0.028, 0.052, 0.14], [0.018, 0.068, 0.26]], 0.006, 0.006, uv_copper, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_voth_drum_boiler_blunderbuss', 'Drum Boiler-Pipe Bell Blunderbuss',
                             'voth_arcologies', 'Drum & Torus Arcologies', 'Arcology Salvage Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 7. msh_voth_torus_leafspring_arbalest (voth_arcologies, crossbow, 0.88 m)
def build_voth_torus_leafspring_arbalest():
    atlas = PbrAtlas512()
    atlas.set_hero_base('wood.beam', tint=(0.56, 0.42, 0.28), contrast=1.22, rough_bias=-0.04, repeat_y=2.4, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Bolted steel gusset plates & Torus Rinkvolk stencil marks on timber tiller!
    hd.rectangle([16, 160, 240, 340], fill=(64, 70, 78, 235), outline=(188, 196, 206, 245), width=4)
    for px in (38, 218):
        for py in (184, 250, 316):
            hd.ellipse([px - 8, py - 8, px + 8, py + 8], fill=(196, 152, 68, 250))
    atlas.overlay_hero_art(hero_im, met_val=0.65, rough_val=0.46, bump_strength=3.0)

    uv_spring = atlas.set_slot(0, 'armor.salvage.tread_plate', tint=(0.62, 0.66, 0.72), contrast=1.25, metallic=0.88, rough_bias=-0.20)
    uv_iron = atlas.set_slot(1, 'armor.lamellar.iron', tint=(0.70, 0.72, 0.78), metallic=0.88, rough_bias=-0.20)
    uv_cable = atlas.set_slot(2, 'metal.paktong.brushed', tint=(0.82, 0.86, 0.90), metallic=0.92, rough_bias=-0.28)
    uv_brass = atlas.set_slot(3, 'armor.lamellar.bronze', tint=(1.12, 0.88, 0.46), metallic=0.88, rough_bias=-0.24)

    m = SculptMesh()
    # 0.88 m Torus Rinkvolk Salvaged Truck Leaf-Spring Arbalest: z = -0.34 to +0.54!
    add_crossbow_base(m, z_butt=-0.34, z_nose=0.44, prod_span=0.70, prod_z=0.38, prod_sweep=0.14,
                      uv_tiller=PbrAtlas512.UV_HERO, uv_prod=uv_spring, uv_metal=uv_iron, uv_string=uv_cable, uv_fletch=uv_brass,
                      prod_n_sides=8)
    # Multi-leaf stacked Ancient TRUCK LEAF-SPRING PACK (3 graduated spring leaves clamped by heavy iron U-bolts!)
    for span_sc, z_off, y_off in ((0.72, 0.012, 0.002), (0.48, 0.022, 0.004)):
        hx_s = 0.35 * span_sc
        xs_l = np.linspace(-hx_s, hx_s, 15)
        l_pts = [[x, 0.068 + y_off, 0.38 + z_off - 0.14 * ((abs(x) / 0.35) ** 1.85)] for x in xs_l]
        sweep_curve(m, l_pts, 0.013, 0.007, uv_spring, n_sides=8)
    for x_ub in (-0.12, -0.04, 0.04, 0.12):
        sweep_curve(m, [[x_ub, 0.048, 0.375], [x_ub, 0.090, 0.375]], 0.009, 0.024, uv_brass, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = make_crossbow_entry('msh_voth_torus_leafspring_arbalest', 'Torus Truck Leaf-Spring Arbalest',
                                'voth_arcologies', 'Drum & Torus Arcologies', 'Arcology Salvage Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 8. msh_xanadu_concession_toradar (xanadu, rifle, 1.38 m)
def build_xanadu_concession_toradar():
    atlas = PbrAtlas512()
    atlas.set_hero_base('xanadu/khalat-wheel-brocade', tint=(1.06, 0.94, 0.78), contrast=1.20, rough_bias=-0.16, repeat_y=2.4, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 20)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    gold = (246, 208, 86, 252)
    pearl = (244, 250, 248, 252)
    teal = (46, 198, 186, 246)
    # Andean-Tibetan cholet polychrome bands + mother-of-pearl lotus & gilt-brass Pleasure Dome wheel inlays!
    hd.rectangle([10, 14, 246, 498], outline=gold, width=8)
    md.rectangle([10, 14, 246, 498], outline=245, width=8)
    for cy_l in (130, 260, 390):
        hd.ellipse([76, cy_l - 42, 180, cy_l + 42], fill=teal, outline=gold, width=5)
        md.ellipse([76, cy_l - 42, 180, cy_l + 42], outline=245, width=5)
        for k in range(8):
            a = 2.0 * math.pi * k / 8.0
            hd.polygon([(128, cy_l), (128 + 38 * math.cos(a - 0.2), cy_l + 38 * math.sin(a - 0.2)),
                        (128 + 46 * math.cos(a), cy_l + 46 * math.sin(a)),
                        (128 + 38 * math.cos(a + 0.2), cy_l + 38 * math.sin(a + 0.2))], fill=pearl)
    atlas.overlay_hero_art(hero_im, rough_val=0.30, bump_strength=3.2, met_pil=met_im)

    uv_damasc = atlas.set_slot(0, 'xanadu/chahar-aina-damascened', tint=(1.06, 1.02, 0.90), metallic=0.90, rough_bias=-0.28)
    uv_gold = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.50), metallic=0.95, rough_bias=-0.34)
    uv_pearl = atlas.set_slot(2, 'stone.ammolite.opalshell', tint=(0.90, 1.02, 0.98), metallic=0.22, rough_bias=-0.42)
    uv_silk = atlas.set_slot(3, 'cloth.silk.golden_cable', tint=(1.15, 0.90, 0.36), contrast=1.2)

    m = SculptMesh()
    # 1.38 m Indo-Persian/Tibetan Concession Toradar Matchlock: z = -0.38 (slender pentagonal/curved toradar butt) to +1.00 (gilt lotus muzzle)!
    add_sculpted_gunstock(m, -0.38, 0.88, style='pentagonal', uv_stock=PbrAtlas512.UV_HERO, uv_butt=uv_pearl)
    add_trigger_and_guard(m, uv_gold)
    add_matchlock_serpentine(m, uv_gold, uv_gold, uv_silk)
    add_barrel_and_bands(m, -0.01, 1.00, y_bar=0.068, r_breech=0.0155, r_mid=0.0115, muzzle_flare=0.010,
                         n_sides_bar=12, band_zs=(0.14, 0.32, 0.50, 0.68, 0.84), uv_barrel=uv_damasc, uv_band=uv_gold, ramrod_uv=uv_gold)
    # Sculpted 8-petal gilt-brass LOTUS-BUD MUZZLE at z = +0.94 .. +1.00!
    sweep_curve(m, [[0.0, 0.068, z] for z in (0.935, 0.968, 0.992, 1.002)],
                [0.014, 0.024, 0.022, 0.015], [0.014, 0.024, 0.022, 0.015], uv_gold, n_sides=16, flute_amp=0.14, flute_freq=8)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_xanadu_concession_toradar', 'Xanadu Lotus-Muzzle Concession Toradar',
                             'xanadu', 'Xanadu', 'Xanadu Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 9. msh_eternian_sanctum_tanegashima (eternian, rifle, 1.26 m)
def build_eternian_sanctum_tanegashima():
    atlas = PbrAtlas512()
    # Mirror-gloss black urushi lacquer stock inlaid with gold Censorate circuit-mon crests & celadon roundels!
    atlas.set_hero_base('wood.kundal.abysslac', tint=(0.18, 0.19, 0.24), contrast=1.14, rough_bias=-0.50, rough_scale=0.32, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 16)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    gold = (242, 202, 84, 252)
    celadon = (168, 214, 192, 246)
    hd.rectangle([14, 18, 242, 494], outline=gold, width=6)
    md.rectangle([14, 18, 242, 494], outline=242, width=6)
    for cy_m in (150, 320):
        hd.ellipse([78, cy_m - 48, 178, cy_m + 48], outline=gold, width=6)
        md.ellipse([78, cy_m - 48, 178, cy_m + 48], outline=245, width=6)
        hd.ellipse([98, cy_m - 28, 158, cy_m + 28], fill=celadon, outline=gold, width=3)
        # Serene closed-eye Censorate arc inside mon!
        hd.arc([106, cy_m - 8, 150, cy_m + 14], start=15, end=165, fill=(24, 26, 30, 252), width=4)
    atlas.overlay_hero_art(hero_im, rough_val=0.22, bump_strength=3.0, met_pil=met_im)

    uv_blued = atlas.set_slot(0, 'metal.steel.hammered', tint=(0.30, 0.34, 0.42), metallic=0.92, rough_bias=-0.32)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.50), metallic=0.94, rough_bias=-0.32)
    uv_celadon = atlas.set_slot(2, 'ceramic.mask.porcelain', tint=(0.82, 0.98, 0.90), contrast=0.85, rough_bias=-0.42)
    uv_circuit = atlas.set_slot(3, 'eternian/circuit-maze-rank', tint=(1.06, 1.02, 0.90), metallic=0.65, rough_bias=-0.22)

    m = SculptMesh()
    # 1.26 m Eternal State Censorate Tanegashima Arquebus: z = -0.32 (Japanese pistol-cheek urushi stock) to +0.94!
    add_sculpted_gunstock(m, -0.32, 0.84, style='tanegashima', uv_stock=PbrAtlas512.UV_HERO, uv_butt=uv_brass)
    add_trigger_and_guard(m, uv_brass)
    add_matchlock_serpentine(m, uv_brass, uv_brass, uv_circuit)
    # Octagonal blued-steel barrel with HEXAGONAL CELADON-PORCELAIN BARREL INLAY SLEEVES & heavy octagonal cannon-muzzle!
    add_barrel_and_bands(m, -0.01, 0.94, y_bar=0.068, r_breech=0.0165, r_mid=0.0130, muzzle_flare=0.006,
                         n_sides_bar=8, band_zs=(0.18, 0.46, 0.72), uv_barrel=uv_blued, uv_band=uv_brass, ramrod_uv=uv_brass)
    for zc in (0.09, 0.32, 0.59):
        sweep_curve(m, [[0.0, 0.068, zc - 0.022], [0.0, 0.068, zc + 0.022]], 0.0178, 0.0178, uv_celadon, n_sides=6)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_eternian_sanctum_tanegashima', 'Eternian Urushi & Celadon Tanegashima',
                             'eternian', 'Eternians', 'Eternian Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 10. msh_hayrant_kep_saltpeter_musket (hayrant, rifle, 1.30 m)
def build_hayrant_kep_saltpeter_musket():
    atlas = PbrAtlas512()
    atlas.set_hero_base('wood.totem.adzed', tint=(0.48, 0.34, 0.22), contrast=1.20, rough_bias=-0.08, repeat_y=2.4, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 18)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    silver = (232, 238, 246, 250)
    cyan = (68, 218, 224, 242)
    # Smoked larch stock inlaid with Ainu moreu silver scroll plates & cyber-formline traces!
    for cy_s in (140, 280, 410):
        hd.rounded_rectangle([34, cy_s - 44, 222, cy_s + 44], radius=18, outline=silver, width=5)
        md.rounded_rectangle([34, cy_s - 44, 222, cy_s + 44], radius=18, outline=242, width=5)
        pts = [(128 + (4 + 2.8 * t) * math.cos(t), cy_s + (4 + 2.8 * t) * math.sin(t)) for t in np.linspace(0, 3.2 * math.pi, 40)]
        hd.line(pts, fill=silver, width=4)
        md.line(pts, fill=242, width=4)
        hd.ellipse([120, cy_s - 8, 136, cy_s + 8], fill=cyan)
    atlas.overlay_hero_art(hero_im, rough_val=0.36, bump_strength=3.2, met_pil=met_im)

    uv_bronze = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.08, 0.84, 0.48), metallic=0.90, rough_bias=-0.28)
    uv_silver = atlas.set_slot(1, 'metal.paktong.brushed', tint=(0.96, 0.98, 1.02), metallic=0.94, rough_bias=-0.34)
    uv_porcelain = atlas.set_slot(2, 'ceramic.mask.porcelain', tint=(0.97, 0.99, 0.96), contrast=0.82, rough_bias=-0.44)
    uv_applique = atlas.set_slot(3, 'hayrant/ainu-silver-applique', tint=(1.04, 1.04, 1.08), contrast=1.2)

    m = SculptMesh()
    # 1.30 m Kep-Kotan Outer-Wall Saltpeter Wall-Gun: z = -0.38 to +0.92!
    add_sculpted_gunstock(m, -0.38, 0.78, style='musket', uv_stock=PbrAtlas512.UV_HERO, uv_butt=uv_silver)
    add_trigger_and_guard(m, uv_silver)
    # Ribbed heavy highland bronze wall-gun barrel + folding wall-parapet rest pintle under forestock!
    add_barrel_and_bands(m, -0.01, 0.92, y_bar=0.071, r_breech=0.0175, r_mid=0.0135, muzzle_flare=0.005,
                         n_sides_bar=10, band_zs=(0.18, 0.44, 0.68), uv_barrel=uv_bronze, uv_band=uv_silver, ramrod_uv=uv_silver)
    # WHITE HV-PORCELAIN MIRABILIS INSULATOR SPARK-LOCK on +X receiver (2 ribbed porcelain sheds + bronze spark-arc striker!)
    sweep_curve(m, [[0.020, 0.058, -0.02], [0.021, 0.058, 0.065]], [0.015, 0.013], [0.006, 0.006], uv_silver, n_sides=10)
    sweep_curve(m, [[0.026, y, 0.018] for y in (0.055, 0.072, 0.088, 0.105, 0.118)],
                [0.012, 0.020, 0.013, 0.018, 0.008], [0.012, 0.020, 0.013, 0.018, 0.008], uv_porcelain, n_sides=14)
    # Folding bronze wall-gun parapet hook under forestock at z = +0.34
    sweep_curve(m, [[0.0, 0.036, 0.34], [0.0, -0.018, 0.36], [0.0, -0.032, 0.33]], [0.009, 0.008, 0.005], [0.009, 0.008, 0.005], uv_bronze, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_hayrant_kep_saltpeter_musket', 'Kep-Kotan Porcelain-Spark Wall Musket',
                             'hayrant', 'Hayrant', 'Hayrant Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 11. msh_tabisti_verge_arquebus (tabisti, rifle, 1.34 m)
def build_tabisti_verge_arquebus():
    atlas = PbrAtlas512()
    atlas.set_hero_base('tabisti/chakana-tocapu-uncu', tint=(0.96, 0.88, 0.82), contrast=1.18, rough_bias=-0.10, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 16)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    bone = (244, 238, 220, 252)
    turq = (48, 198, 192, 250)
    bronze = (224, 178, 76, 250)
    # Maghrebi moukahla / Andean chakana bone & turquoise zellige geometric buttstock mosaic!
    hd.rectangle([0, 380, 256, 512], fill=bone)
    for cy_z in (135, 275, 445):
        # Stepped Andean chakana + 8-point zellige turquoise star!
        for r_st, col in ((48, bone), (34, turq), (18, bronze)):
            pts = [(128 + r_st * math.cos(k * math.pi / 4.0), cy_z + r_st * math.sin(k * math.pi / 4.0)) for k in range(8)]
            hd.polygon(pts, fill=col, outline=bronze)
        md.ellipse([110, cy_z - 18, 146, cy_z + 18], fill=240)
    atlas.overlay_hero_art(hero_im, rough_val=0.34, bump_strength=3.2, met_pil=met_im)

    uv_steel = atlas.set_slot(0, 'talia/damascene-niello', tint=(1.02, 1.04, 1.08), metallic=0.90, rough_bias=-0.28)
    uv_bronze = atlas.set_slot(1, 'dalab/cahokia-copper-repousse', tint=(1.16, 0.90, 0.50), metallic=0.92, rough_bias=-0.28)
    uv_bone = atlas.set_slot(2, 'plaster.ganch.carved', tint=(0.97, 0.94, 0.84), contrast=0.85, rough_bias=-0.20)
    uv_turq = atlas.set_slot(3, 'tile.kashi.teal_relief', tint=(0.56, 1.14, 1.10), contrast=1.18, rough_bias=-0.32)

    m = SculptMesh()
    # 1.34 m Maghrebi Moukahla / Tabisti Cliff-Verge Long Arquebus: z = -0.38 (wide flared moukahla triangular bone butt) to +0.96!
    add_sculpted_gunstock(m, -0.38, 0.84, style='pentagonal', uv_stock=PbrAtlas512.UV_HERO, uv_butt=uv_bone)
    add_trigger_and_guard(m, uv_bronze)
    # Snaphaunce / miquelet external battery lock + 5 wide chased bronze barrel bands + flared tulip muzzle!
    add_flintlock_assembly(m, uv_bronze, uv_steel, y_lock=0.058, z_lock=0.022)
    add_barrel_and_bands(m, -0.01, 0.96, y_bar=0.069, r_breech=0.016, r_mid=0.012, muzzle_flare=0.009,
                         n_sides_bar=12, band_zs=(0.14, 0.30, 0.46, 0.62, 0.78), uv_barrel=uv_steel, uv_band=uv_bronze, ramrod_uv=uv_bronze)
    for sx in (-1.0, 1.0):
        sweep_curve(m, [[sx * 0.016, -0.015, -0.26], [sx * 0.022, -0.015, -0.26]], [0.018, 0.012], [0.018, 0.012], uv_turq, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_tabisti_verge_arquebus', 'Tabisti Zellige-Inlaid Verge Arquebus',
                             'tabisti', 'Tabisti', 'Tabisti Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 12. msh_jimjam_horological_wheellock (jimjam, rifle, 1.20 m)
def build_jimjam_horological_wheellock():
    atlas = PbrAtlas512()
    atlas.set_hero_base('wood.totem.adzed.b', tint=(0.48, 0.28, 0.18), contrast=1.20, rough_bias=-0.20, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 18)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    gold = (244, 204, 86, 252)
    teal = (42, 184, 178, 246)
    # Walnut scroll stock inlaid with Jimjam Three-Wheels horological brass gear trains & peacock vines!
    for cy_g, r_g in ((160, 42), (250, 34), (345, 48)):
        hd.ellipse([128 - r_g, cy_g - r_g, 128 + r_g, cy_g + r_g], outline=gold, width=5)
        md.ellipse([128 - r_g, cy_g - r_g, 128 + r_g, cy_g + r_g], outline=245, width=5)
        hd.ellipse([114, cy_g - 14, 142, cy_g + 14], fill=teal, outline=gold, width=3)
        for k in range(12):
            a = 2.0 * math.pi * k / 12.0
            hd.line([(128 + r_g * math.cos(a), cy_g + r_g * math.sin(a)),
                     (128 + (r_g + 9) * math.cos(a), cy_g + (r_g + 9) * math.sin(a))], fill=gold, width=4)
            md.line([(128 + r_g * math.cos(a), cy_g + r_g * math.sin(a)),
                     (128 + (r_g + 9) * math.cos(a), cy_g + (r_g + 9) * math.sin(a))], fill=245, width=4)
    atlas.overlay_hero_art(hero_im, rough_val=0.30, bump_strength=3.2, met_pil=met_im)

    uv_wootz = atlas.set_slot(0, 'shumari/shamshir-watered-steel', tint=(0.88, 0.92, 0.98), metallic=0.92, rough_bias=-0.30)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.24, 1.02, 0.50), metallic=0.95, rough_bias=-0.34)
    uv_lens = atlas.set_slot(2, 'glass.moonglass.leaded', tint=(0.76, 0.98, 1.08), metallic=0.20, rough_bias=-0.46)
    uv_teal = atlas.set_slot(3, 'roof.tile.zsolnay.teal', tint=(0.72, 1.10, 1.06), rough_bias=-0.36)

    m = SculptMesh()
    # 1.20 m Jimjam Horological Wheellock Rifle with Brass Optical Scope: z = -0.37 to +0.83!
    add_sculpted_gunstock(m, -0.37, 0.70, style='musket', uv_stock=PbrAtlas512.UV_HERO, uv_butt=uv_brass, cheek_swell=0.008)
    add_trigger_and_guard(m, uv_brass)
    add_barrel_and_bands(m, -0.01, 0.83, y_bar=0.070, r_breech=0.0165, r_mid=0.0130, muzzle_flare=0.003,
                         n_sides_bar=8, band_zs=(0.20, 0.45, 0.66), uv_barrel=uv_wootz, uv_band=uv_brass, ramrod_uv=uv_brass)
    # EXPOSED GEARED PYRITE WHEELLOCK MECHANISM on +X receiver (serrated steel wheel + brass escapement gear + dog-head pyrite arm)!
    sweep_curve(m, [[0.019, 0.058, -0.04], [0.020, 0.058, 0.075]], [0.017, 0.015], [0.005, 0.005], uv_teal, n_sides=10)
    sweep_curve(m, [[0.019, 0.058, 0.022], [0.029, 0.058, 0.022]], 0.024, 0.024, uv_brass, n_sides=18, flute_amp=0.12, flute_freq=14)
    sweep_curve(m, [[0.026, 0.062, 0.068], [0.028, 0.088, 0.052], [0.026, 0.076, 0.024]], [0.008, 0.006, 0.009], [0.005, 0.004, 0.006], uv_wootz, n_sides=8)
    # BRASS TELESCOPIC OPTICAL SIGHT TUBE mounted on twin ring-risers above barrel (+Y = +0.112, z = -0.06 .. +0.38)!
    for zr_s in (0.02, 0.28):
        sweep_curve(m, [[0.0, 0.082, zr_s], [0.0, 0.112, zr_s]], 0.009, 0.007, uv_brass, n_sides=8)
        add_torus_ring(m, [0.0, 0.112, zr_s], 0.015, 0.004, 0.006, uv_brass, axis='z', n_seg=16)
    zs_sc = [-0.06, -0.02, 0.02, 0.30, 0.35, 0.39]
    rs_sc = [0.016, 0.013, 0.012, 0.012, 0.018, 0.019]
    sweep_curve(m, [[0.0, 0.112, z] for z in zs_sc], rs_sc, rs_sc, uv_brass, n_sides=14)
    for zl in (-0.061, 0.391):
        sweep_curve(m, [[0.0, 0.112, zl - 0.002], [0.0, 0.112, zl + 0.002]], 0.015, 0.015, uv_lens, n_sides=14)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_jimjam_horological_wheellock', 'Jimjam Scoped Horological Wheellock Rifle',
                             'jimjam', 'Jimjam', 'Jimjam Concordance Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 13. msh_yuni_butte_compound_arbalest (yuni, crossbow, 0.86 m)
def build_yuni_butte_compound_arbalest():
    atlas = PbrAtlas512()
    atlas.set_hero_base('stone.obsidian.pancake_flaked', tint=(0.34, 0.38, 0.44), contrast=1.18, metallic=0.35, rough_bias=-0.22, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Carbon-slate skeletonized cutouts & Yuni Butte trencadis academic accent stripes!
    for yk in (110, 220, 330):
        hd.rounded_rectangle([48, yk, 208, yk + 62], radius=16, fill=(18, 20, 24, 245), outline=(218, 182, 86, 245), width=4)
    hd.line([(28, 30), (28, 482)], fill=(64, 198, 192, 235), width=5)
    atlas.overlay_hero_art(hero_im, met_val=0.45, rough_val=0.32, bump_strength=2.8)

    uv_titanium = atlas.set_slot(0, 'metal.paktong.brushed', tint=(0.88, 0.92, 0.98), metallic=0.94, rough_bias=-0.34)
    uv_bronze = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.18, 0.96, 0.50), metallic=0.92, rough_bias=-0.30)
    uv_mosaic = atlas.set_slot(2, 'yuni/trencadis-academic-mosaic', tint=(1.02, 1.00, 0.96), contrast=1.18)
    uv_cable = atlas.set_slot(3, 'cloth.silk.golden_cable', tint=(0.95, 0.95, 0.95), metallic=0.85)

    m = SculptMesh()
    # 0.86 m Yuni Butte Silent Alloy Compound Arbalest: z = -0.34 to +0.52!
    add_crossbow_base(m, z_butt=-0.34, z_nose=0.43, prod_span=0.58, prod_z=0.38, prod_sweep=0.12,
                      uv_tiller=PbrAtlas512.UV_HERO, uv_prod=uv_titanium, uv_metal=uv_bronze, uv_string=uv_cable, uv_fletch=uv_mosaic,
                      prod_n_sides=8)
    # TWIN CNC-MACHINED ECCENTRIC BRONZE/TITANIUM PULLEY CAMS at limb tips (x = +-0.295, z = +0.26) + cross-cables!
    for sx_c in (-1.0, 1.0):
        xc, yc, zc = sx_c * 0.292, 0.074, 0.258
        sweep_curve(m, [[xc, yc - 0.008, zc], [xc, yc + 0.008, zc]], 0.044, 0.036, uv_bronze, n_sides=18, flute_amp=0.10, flute_freq=6)
        sweep_curve(m, [[xc, yc - 0.011, zc], [xc, yc + 0.011, zc]], 0.016, 0.016, uv_titanium, n_sides=12)
        # Secondary compound helper cable crossing under flight rail!
        sweep_curve(m, [[xc, yc - 0.005, zc + 0.025], [-sx_c * 0.04, 0.056, 0.34]], 0.0028, 0.0028, uv_cable, n_sides=6)
    # Low-profile reflex sight rail on +Y receiver
    sweep_curve(m, [[0.0, 0.092, -0.05], [0.0, 0.092, 0.14]], 0.008, 0.011, uv_titanium, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = make_crossbow_entry('msh_yuni_butte_compound_arbalest', 'Yuni Butte Eccentric-Cam Compound Arbalest',
                                'yuni', 'Yuni', 'Yuni Butte Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 14. msh_yusar_voltaic_ley_rifle (yusar, rifle, 1.18 m)
def build_yusar_voltaic_ley_rifle():
    atlas = PbrAtlas512()
    atlas.set_hero_base('yusar/cyber-shibuya-conduit', tint=(1.02, 1.00, 0.94), contrast=1.22, metallic=0.55, rough_bias=-0.22, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    cyan = (68, 244, 248, 248)
    amber = (250, 198, 62, 248)
    for yk in range(60, 460, 56):
        hd.line([(24, yk), (112, yk), (144, yk + 26), (232, yk + 26)], fill=cyan if (yk // 56) % 2 == 0 else amber, width=4)
    atlas.overlay_hero_art(hero_im, met_val=0.40, rough_val=0.26, bump_strength=2.8)

    uv_ebon = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.22, 0.23, 0.28), rough_bias=-0.36)
    uv_copper = atlas.set_slot(1, 'dalab/cahokia-copper-repousse', tint=(1.22, 0.74, 0.44), metallic=0.94, rough_bias=-0.34)
    uv_glass = atlas.set_slot(2, 'glass.moonglass.leaded', tint=(0.48, 1.18, 1.24), contrast=1.2, metallic=0.18, rough_bias=-0.46)
    uv_palegold = atlas.set_slot(3, 'armor.lamellar.bronze', tint=(1.24, 1.12, 0.64), metallic=0.94, rough_bias=-0.34)
    uv_arc = atlas.set_slot(4, 'stone.ammolite.opalshell', tint=(0.65, 1.25, 1.28), rough_bias=-0.46)

    m = SculptMesh()
    # 1.18 m Carcosa Electropriest Voltaic Ley-Rifle: z = -0.36 to +0.82 (glowing cyan-amber arc prongs)!
    add_sculpted_gunstock(m, -0.36, 0.56, style='skeleton', uv_stock=PbrAtlas512.UV_HERO, uv_butt=uv_palegold)
    add_trigger_and_guard(m, uv_palegold)
    # Core insulated dielectric barrel (+0.0 .. +0.74) wrapped in a 3D HELICAL COPPER SOLENOID COIL SHROUD!
    sweep_curve(m, [[0.0, 0.072, z] for z in np.linspace(-0.02, 0.74, 12)], 0.015, 0.015, uv_ebon, n_sides=12)
    ts_c = np.linspace(0.06, 0.70, 56)
    helix = [[0.024 * math.cos(14.0 * math.pi * (z - 0.06) / 0.64),
              0.072 + 0.024 * math.sin(14.0 * math.pi * (z - 0.06) / 0.64), z] for z in ts_c]
    sweep_curve(m, helix, 0.0052, 0.0052, uv_copper, n_sides=8)

    # TWIN GLASS-AND-COPPER LEYDEN CAPACITOR JARS suspended vertically under receiver (z = +0.10 and +0.21, y = +0.045 down to -0.055)!
    for z_jar in (0.105, 0.215):
        sweep_curve(m, [[0.0, y, z_jar] for y in (-0.055, -0.042, 0.025, 0.045)],
                    [0.020, 0.026, 0.026, 0.018], [0.020, 0.026, 0.026, 0.018], uv_glass, n_sides=14)
        for y_cap in (-0.050, 0.032):
            sweep_curve(m, [[0.0, y_cap - 0.007, z_jar], [0.0, y_cap + 0.007, z_jar]], 0.0275, 0.0275, uv_copper, n_sides=14)

    # Twin forward discharge ARC PRONGS at +Z (+0.72 .. +0.82) cradling a glowing cyan-amber plasma spark-node!
    for sy_p in (-1.0, 1.0):
        prong = [[0.0, 0.072 + sy_p * 0.014, 0.72], [0.0, 0.072 + sy_p * 0.028, 0.77], [0.0, 0.072 + sy_p * 0.020, 0.82]]
        sweep_curve(m, prong, [0.008, 0.006, 0.0025], [0.007, 0.005, 0.0025], uv_palegold, n_sides=8)
    sweep_curve(m, [[0.0, 0.072, 0.75], [0.0, 0.072, 0.79]], [0.011, 0.008], [0.011, 0.008], uv_arc, n_sides=10)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_yusar_voltaic_ley_rifle', 'Carcosa Leyden-Jar Voltaic Discharge Rifle',
                             'yusar', 'Yusar & Shumar', 'Carcosa & Shumari Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 15. msh_hist_longsong_repeating_crossbow (historians, crossbow, 0.88 m)
def build_hist_longsong_repeating_crossbow():
    atlas = PbrAtlas512()
    atlas.set_hero_base('shumari/urushi-crimson-lamellar', tint=(0.88, 0.24, 0.24), contrast=1.18, rough_bias=-0.26, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 14)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    gold = (242, 204, 86, 252)
    # Brass chronicle seal plaques & Dharma-gear medallions along the crimson-lacquered Cho-Ko-Nu magazine box!
    hd.rectangle([12, 16, 244, 496], outline=gold, width=9)
    md.rectangle([12, 16, 244, 496], outline=242, width=9)
    for cy_p in (135, 256, 377):
        hd.rounded_rectangle([54, cy_p - 42, 202, cy_p + 42], radius=12, fill=(196, 152, 56, 242), outline=gold, width=4)
        md.rounded_rectangle([54, cy_p - 42, 202, cy_p + 42], radius=12, fill=238)
        for y_ln in range(cy_p - 24, cy_p + 28, 12):
            hd.line([(72, y_ln), (184, y_ln)], fill=(58, 22, 18, 230), width=3)
    atlas.overlay_hero_art(hero_im, rough_val=0.30, bump_strength=3.2, met_pil=met_im)

    uv_ebony = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.28, 0.22, 0.20), rough_bias=-0.24)
    uv_gilt = atlas.set_slot(1, 'historians/procrastinator-bronze-etched', tint=(1.18, 0.98, 0.56), metallic=0.92, rough_bias=-0.30)
    uv_bamboo = atlas.set_slot(2, 'wood.beam', tint=(0.82, 0.66, 0.38), contrast=1.18)
    uv_silk = atlas.set_slot(3, 'historians/saffron-kesa-patchwork', tint=(1.12, 0.92, 0.42), contrast=1.18)

    m = SculptMesh()
    # 0.88 m Longsong Monastic Cho-Ko-Nu Repeating Crossbow: z = -0.34 to +0.54!
    add_crossbow_base(m, z_butt=-0.34, z_nose=0.44, prod_span=0.62, prod_z=0.38, prod_sweep=0.11,
                      uv_tiller=uv_ebony, uv_prod=uv_bamboo, uv_metal=uv_gilt, uv_string=uv_silk, uv_fletch=uv_silk)
    # ICONIC TOP GRAVITY BOLT-MAGAZINE BOX (*Cho-Ko-Nu*) riding on +Y (`y = +0.082 .. +0.168`, `z = +0.02 .. +0.36`)!
    zs_mag = np.linspace(0.02, 0.36, 12)
    angs_m = np.linspace(0.0, 2.0 * math.pi, 12, endpoint=False)
    rings_mag = np.zeros((12, 12, 3), dtype=float)
    for i, z in enumerate(zs_mag):
        for k, a in enumerate(angs_m):
            ca, sa = math.cos(a), math.sin(a)
            # Crisp beveled rectangular magazine chest!
            dy = 0.044 * np.sign(ca) * (abs(ca) ** 0.42)
            dx = 0.022 * np.sign(sa) * (abs(sa) ** 0.42)
            rings_mag[i, k] = [dx, 0.126 + dy, z]
    add_loft(m, rings_mag, PbrAtlas512.UV_HERO, cap0=True, cap1=True)
    # Hinged gilt-brass rocking cocking-lever linking rear handle (-0.22) up into the magazine pivot (+0.16)!
    for sx_lv in (-1.0, 1.0):
        sweep_curve(m, [[sx_lv * 0.024, 0.055, 0.18], [sx_lv * 0.026, 0.135, 0.04], [sx_lv * 0.020, 0.115, -0.18]],
                    0.0065, 0.0055, uv_gilt, n_sides=8)
    sweep_curve(m, [[-0.024, 0.115, -0.18], [+0.024, 0.115, -0.18]], 0.009, 0.009, uv_gilt, n_sides=10)

    P, N, UV, T = m.finalize()
    entry = make_crossbow_entry('msh_hist_longsong_repeating_crossbow', 'Longsong Monastic Repeating Crossbow',
                                'historians', 'Order of Historians', 'Longsong Monastic Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 16. msh_tungang_pneumatic_bolt_driver (tungang, rifle, 1.06 m)
def build_tungang_pneumatic_bolt_driver():
    atlas = PbrAtlas512()
    atlas.set_hero_base('dalab/cahokia-copper-repousse', tint=(1.18, 0.78, 0.48), contrast=1.20, metallic=0.90, rough_bias=-0.24, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Riveted copper air-tank seams & Tungang high-vis tunnel stencil bands!
    for yk in range(64, 460, 88):
        hd.line([(0, yk), (256, yk)], fill=(86, 48, 24, 235), width=6)
        for xk in range(18, 250, 28):
            hd.ellipse([xk - 5, yk - 12, xk + 5, yk - 2], fill=(248, 204, 134, 250))
    hd.rectangle([0, 210, 256, 268], fill=(238, 174, 34, 240))
    atlas.overlay_hero_art(hero_im, met_val=0.72, rough_val=0.34, bump_strength=3.0)

    uv_steel = atlas.set_slot(0, 'armor.lamellar.iron', tint=(0.68, 0.72, 0.78), metallic=0.90, rough_bias=-0.22)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.20, 0.96, 0.48), metallic=0.92, rough_bias=-0.28)
    uv_wood = atlas.set_slot(2, 'wood.beam', tint=(0.48, 0.36, 0.26), contrast=1.2)
    uv_stencil = atlas.set_slot(3, 'tungang/highvis-bead-stencil', tint=(1.04, 1.00, 0.92), contrast=1.2)
    uv_spike = atlas.set_slot(4, 'metal.paktong.brushed', tint=(0.94, 0.96, 1.00), metallic=0.95, rough_bias=-0.36)

    m = SculptMesh()
    # 1.06 m Tungang Silent Pneumatic Rail-Spike Driver: z = -0.36 to +0.70 (heavy steel rail-spike protruding at +Z)!
    add_sculpted_gunstock(m, -0.36, 0.42, style='skeleton', uv_stock=uv_wood, uv_butt=uv_steel)
    add_trigger_and_guard(m, uv_brass)
    # Heavy slotted pneumatic piston barrel (+0.0 .. +0.58) + PROTRUDING FLANGED STEEL RAIL-SPIKE (+0.56 .. +0.70)!
    add_barrel_and_bands(m, -0.02, 0.58, y_bar=0.074, r_breech=0.020, r_mid=0.018, muzzle_flare=0.004,
                         n_sides_bar=10, band_zs=(0.14, 0.38), uv_barrel=uv_steel, uv_band=uv_brass)
    sweep_curve(m, [[0.0, 0.074, z] for z in (0.56, 0.62, 0.70)], [0.012, 0.010, 0.002], [0.012, 0.010, 0.002], uv_spike, n_sides=4)
    # UNDERSLUNG RIVETED COPPER COMPRESSED-AIR RESERVOIR CYLINDER (z = +0.08 .. +0.52 at y = +0.024) + brass valve wheel!
    sweep_curve(m, [[0.0, 0.024, z] for z in (0.07, 0.11, 0.48, 0.52)],
                [0.010, 0.026, 0.026, 0.010], [0.010, 0.026, 0.026, 0.010], PbrAtlas512.UV_HERO, n_sides=16)
    # Red/brass pressure-regulator handwheel on +X
    add_torus_ring(m, [0.028, 0.052, 0.09], 0.018, 0.004, 0.004, uv_brass, axis='x', n_seg=16)
    sweep_curve(m, [[0.0, 0.024, 0.09], [0.028, 0.052, 0.09]], 0.007, 0.007, uv_brass, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_tungang_pneumatic_bolt_driver', 'Tungang Pneumatic Rail-Spike Driver',
                             'tungang', 'Tungangs', 'Line Tunnel Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 17. msh_caravan_brass_blunderbuss (catch_twins_caravaneers, rifle, 0.96 m)
def build_caravan_brass_blunderbuss():
    atlas = PbrAtlas512()
    atlas.set_hero_base('wood.totem.adzed', tint=(0.68, 0.44, 0.24), contrast=1.18, rough_bias=-0.10, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Oiled desert acacia stock wrapped with crimson/turquoise Sadu wool sling-band!
    hd.rectangle([0, 180, 256, 310], fill=(178, 38, 34, 242))
    for xk in range(16, 248, 32):
        hd.polygon([(xk, 210), (xk + 14, 245), (xk, 280), (xk - 14, 245)], fill=(242, 234, 210, 248), outline=(44, 168, 162, 245))
    atlas.overlay_hero_art(hero_im, rough_val=0.56, bump_strength=3.0)

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.24, 1.00, 0.48), metallic=0.94, rough_bias=-0.32)
    uv_steel = atlas.set_slot(1, 'metal.steel.hammered', tint=(0.86, 0.90, 0.95), metallic=0.90, rough_bias=-0.28)
    uv_sadu = atlas.set_slot(2, 'coyote/turquoise-runner-weave', tint=(1.08, 0.82, 0.74), contrast=1.2)

    m = SculptMesh()
    # 0.96 m Catch & Twins Caravan Coach Brass Blunderbuss: z = -0.36 to +0.60 (wide elliptical/trumpet brass bell)!
    add_sculpted_gunstock(m, -0.36, 0.42, style='musket', uv_stock=PbrAtlas512.UV_HERO, uv_butt=uv_brass)
    add_trigger_and_guard(m, uv_brass)
    add_flintlock_assembly(m, uv_steel, uv_brass)
    # Polished all-brass coach blunderbuss barrel flaring into a wide trumpet mouth (+0.60)!
    add_barrel_and_bands(m, -0.01, 0.60, y_bar=0.070, r_breech=0.019, r_mid=0.015, muzzle_flare=0.030,
                         n_sides_bar=16, band_zs=(0.16, 0.34), uv_barrel=uv_brass, uv_band=uv_steel, ramrod_uv=uv_brass)
    # Sadu woven wool sling-wrap band around buttstock & forestock!
    sweep_curve(m, [[0.0, -0.012, -0.18], [0.0, 0.002, -0.11]], 0.044, 0.022, uv_sadu, n_sides=14)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_caravan_brass_blunderbuss', 'Caravan Brass Trumpet-Muzzle Blunderbuss',
                             'catch_twins_caravaneers', 'Catch & Twins Caravaneers', 'Caravan Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 18. msh_fell_blakhed_cliff_crossbow (fellgangs, crossbow, 0.86 m)
def build_fell_blakhed_cliff_crossbow():
    atlas = PbrAtlas512()
    atlas.set_hero_base('wood.totem.adzed.b', tint=(0.36, 0.34, 0.32), contrast=1.22, rough_bias=-0.06, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    bone = (240, 234, 216, 248)
    copper = (204, 124, 68, 245)
    # Tarred drift-ash tiller inlaid with carved whalebone cheek-plates & copper rivets!
    hd.rounded_rectangle([24, 250, 232, 476], radius=24, fill=bone, outline=copper, width=5)
    for yk in range(280, 456, 38):
        hd.line([(46, yk), (210, yk + 16)], fill=(48, 56, 66, 215), width=3)
    atlas.overlay_hero_art(hero_im, rough_val=0.42, bump_strength=3.0)

    uv_iron = atlas.set_slot(0, 'armor.lamellar.iron', tint=(0.64, 0.68, 0.74), metallic=0.88, rough_bias=-0.20)
    uv_copper = atlas.set_slot(1, 'dalab/cahokia-copper-repousse', tint=(1.14, 0.78, 0.50), metallic=0.90, rough_bias=-0.24)
    uv_bone = atlas.set_slot(2, 'plaster.ganch.carved', tint=(0.96, 0.92, 0.82), contrast=0.88, rough_bias=-0.16)
    uv_plaid = atlas.set_slot(3, 'fellgang/roadsign-plaid-salvage', tint=(1.02, 0.98, 0.92), contrast=1.2)
    uv_rope = atlas.set_slot(4, 'fibre.rope', tint=(0.68, 0.56, 0.40), contrast=1.2)

    m = SculptMesh()
    # 0.86 m Blakhed Sea-Crag Fowler's Heavy Crossbow: z = -0.34 to +0.52!
    add_crossbow_base(m, z_butt=-0.34, z_nose=0.42, prod_span=0.68, prod_z=0.37, prod_sweep=0.14,
                      uv_tiller=PbrAtlas512.UV_HERO, uv_prod=uv_iron, uv_metal=uv_copper, uv_string=uv_rope, uv_fletch=uv_plaid)
    # Raised carved WHALEBONE CHEEK-REST comb on top of buttstock + copper-riveted prod reinforcements!
    sweep_curve(m, [[0.0, 0.056, -0.30], [0.0, 0.068, -0.20], [0.0, 0.062, -0.10]],
                [0.016, 0.022, 0.014], [0.022, 0.024, 0.018], uv_bone, n_sides=12)
    for x_rv in (-0.22, -0.12, 0.12, 0.22):
        zr = 0.37 - 0.14 * ((abs(x_rv) / 0.34) ** 1.85)
        sweep_curve(m, [[x_rv - 0.012, 0.070, zr], [x_rv + 0.012, 0.070, zr]], 0.019, 0.014, uv_copper, n_sides=10)

    P, N, UV, T = m.finalize()
    entry = make_crossbow_entry('msh_fell_blakhed_cliff_crossbow', 'Blakhed Whalebone & Copper Cliff Crossbow',
                                'fellgangs', 'Fellgangs', 'Blakhed Rift Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 19. msh_bandit_camel_jezail (bandits, rifle, 1.38 m)
def build_bandit_camel_jezail():
    atlas = PbrAtlas512()
    atlas.set_hero_base('bandits/desert-bandolier-mudcloth', tint=(0.94, 0.82, 0.68), contrast=1.22, rough_bias=0.02, repeat_y=2.4, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 14)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    coin_gold = (232, 188, 72, 250)
    rawhide = (128, 76, 42, 235)
    # Rawhide stitching straps & tacked looted Xanadui/Izani brass coins along the crescent jezail stock!
    for yk in (120, 260, 400):
        hd.rectangle([0, yk - 18, 256, yk + 18], fill=rawhide)
    for cx_c, cy_c in ((84, 185), (172, 185), (128, 330), (76, 455), (180, 455)):
        hd.ellipse([cx_c - 18, cy_c - 18, cx_c + 18, cy_c + 18], fill=coin_gold, outline=(112, 78, 22, 250), width=3)
        md.ellipse([cx_c - 18, cy_c - 18, cx_c + 18, cy_c + 18], fill=242)
    atlas.overlay_hero_art(hero_im, rough_val=0.48, bump_strength=3.2, met_pil=met_im)

    uv_iron = atlas.set_slot(0, 'armor.lamellar.iron', tint=(0.66, 0.68, 0.72), metallic=0.88, rough_bias=-0.18)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.18, 0.92, 0.46), metallic=0.90, rough_bias=-0.26)
    uv_rawhide = atlas.set_slot(2, 'leather.buckskin', tint=(0.66, 0.44, 0.26), contrast=1.2)

    m = SculptMesh()
    # 1.38 m Outlaw Confederacy Wire-Bound Camel Jezail: z = -0.39 (deep crescent buttstock) to +0.99!
    add_sculpted_gunstock(m, -0.39, 0.86, style='jezail', uv_stock=PbrAtlas512.UV_HERO, uv_butt=uv_iron)
    add_trigger_and_guard(m, uv_iron)
    add_flintlock_assembly(m, uv_iron, uv_brass)
    # Extra-long forged iron barrel bound with 8 twisted brass wire & rawhide repair bands!
    add_barrel_and_bands(m, -0.01, 0.99, y_bar=0.068, r_breech=0.016, r_mid=0.0118, muzzle_flare=0.005,
                         n_sides_bar=8, band_zs=(0.12, 0.24, 0.36, 0.48, 0.60, 0.72, 0.82),
                         uv_barrel=uv_iron, uv_band=uv_brass, ramrod_uv=uv_iron)
    for zw in (-0.28, -0.14, 0.18, 0.54):
        yc_w = -0.025 if zw < 0 else 0.058
        sweep_curve(m, [[0.0, yc_w, zw - 0.016], [0.0, yc_w, zw + 0.016]], 0.026, 0.020, uv_rawhide, n_sides=12)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_bandit_camel_jezail', 'Outlaw Coin-Studded Camel Jezail',
                             'bandits', 'Bandits & Outlaws', 'Outlaw Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 20. msh_bandit_salvage_arbalest (bandits, crossbow, 0.86 m)
def build_bandit_salvage_arbalest():
    atlas = PbrAtlas512()
    atlas.set_hero_base('bandits/shipbreaker-riveted-patchwork', tint=(0.98, 0.88, 0.78), contrast=1.22, metallic=0.62, rough_bias=-0.08, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Aral freighter hull-number stencil & rusted rivet straps
    hd.rectangle([20, 180, 236, 300], fill=(164, 58, 32, 225), outline=(232, 222, 198, 235), width=4)
    atlas.overlay_hero_art(hero_im, met_val=0.45, rough_val=0.58, bump_strength=3.0)

    uv_drift = atlas.set_slot(0, 'wood.totem.adzed.b', tint=(0.56, 0.50, 0.44), contrast=1.2)
    uv_rust = atlas.set_slot(1, 'screamers/plastic-rust-mosaic', tint=(1.02, 0.86, 0.74), contrast=1.2, metallic=0.65)
    uv_rebar = atlas.set_slot(2, 'armor.lamellar.iron', tint=(0.58, 0.52, 0.48), metallic=0.84, rough_bias=-0.10)
    uv_rope = atlas.set_slot(3, 'fibre.rope', tint=(0.62, 0.50, 0.36), contrast=1.2)

    m = SculptMesh()
    # 0.86 m Aral Ship-Breaker Hull-Plate Salvage Crossbow: z = -0.34 to +0.52!
    add_crossbow_base(m, z_butt=-0.34, z_nose=0.42, prod_span=0.68, prod_z=0.37, prod_sweep=0.13,
                      uv_tiller=uv_drift, uv_prod=PbrAtlas512.UV_HERO, uv_metal=uv_rebar, uv_string=uv_rope, uv_fletch=uv_rust,
                      prod_n_sides=8)
    # Bolted salvage hull-plate cheek brackets & ribbed rebar stirrup reinforcement!
    for z_pl in (-0.22, 0.08, 0.28):
        sweep_curve(m, [[0.0, 0.056, z_pl - 0.025], [0.0, 0.056, z_pl + 0.025]], 0.026, 0.023, PbrAtlas512.UV_HERO, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = make_crossbow_entry('msh_bandit_salvage_arbalest', 'Shipbreaker Hull-Plate Salvage Arbalest',
                                'bandits', 'Bandits & Outlaws', 'Outlaw Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 21. msh_mariner_dragon_lantaka (ring_sea_mariners, rifle, 1.14 m)
def build_mariner_dragon_lantaka():
    atlas = PbrAtlas512()
    # Cast verdigris-patinated & burnished-gold octagonal bronze Ring Sea lantaka hand-culverin!
    atlas.set_hero_base('metal.bronze.leafscale', tint=(0.82, 1.04, 0.80), contrast=1.22, metallic=0.86, rough_bias=-0.22, repeat_y=2.4, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 235)
    hd = ImageDraw.Draw(hero_im)
    gold = (242, 202, 84, 250)
    # Raised cast-bronze Nusantara/Moro *okir* sea-wave & naga-scale relief bands along barrel!
    for yk in range(48, 476, 68):
        hd.rectangle([0, yk, 256, yk + 22], fill=gold)
        pts = [(x, yk + 42 + 12 * math.sin(x * 2 * math.pi / 64.0)) for x in range(0, 260, 8)]
        hd.line(pts, fill=gold, width=4)
    atlas.overlay_hero_art(hero_im, rough_val=0.30, bump_strength=3.4, met_pil=met_im)

    uv_teak = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.52, 0.32, 0.18), contrast=1.2, rough_bias=-0.12)
    uv_goldbrz = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.22, 0.98, 0.48), metallic=0.94, rough_bias=-0.32)
    uv_verdigris = atlas.set_slot(2, 'metal.bronze.leafscale', tint=(0.64, 1.06, 0.86), metallic=0.82, rough_bias=-0.16)
    uv_rope = atlas.set_slot(3, 'fibre.rope', tint=(0.28, 0.25, 0.22), contrast=1.2)

    m = SculptMesh()
    # 1.14 m Ring Sea Corsair Bronze Dragon Lantaka Hand-Culverin: z = -0.37 (teak tiller stock) to +0.77 (open-jawed sea-dragon muzzle)!
    add_sculpted_gunstock(m, -0.37, 0.28, style='musket', uv_stock=uv_teak, uv_butt=uv_goldbrz)
    add_trigger_and_guard(m, uv_goldbrz)
    # Heavy octagonal cast-bronze lantaka cannon barrel with cascading reinforcing astragal rings & touch-hole pan!
    add_barrel_and_bands(m, -0.02, 0.68, y_bar=0.074, r_breech=0.024, r_mid=0.019, muzzle_flare=0.004,
                         n_sides_bar=8, band_zs=(0.08, 0.22, 0.42, 0.56), uv_barrel=PbrAtlas512.UV_HERO, uv_band=uv_goldbrz)
    # CAST OPEN-JAWED SEA-DRAGON (*NAGA*) MUZZLE HEAD at z = +0.64 .. +0.77 (upper snout + swept horns + gaping lower jaw + fangs)!
    upper_jaw = [[0.0, 0.080, 0.64], [0.0, 0.098, 0.71], [0.0, 0.092, 0.77]]
    lower_jaw = [[0.0, 0.066, 0.64], [0.0, 0.048, 0.70], [0.0, 0.052, 0.755]]
    sweep_curve(m, upper_jaw, [0.022, 0.020, 0.010], [0.024, 0.022, 0.012], uv_goldbrz, n_sides=10)
    sweep_curve(m, lower_jaw, [0.018, 0.015, 0.008], [0.020, 0.018, 0.010], uv_goldbrz, n_sides=10)
    for sx_h in (-1.0, 1.0):
        # Swept bronze sea-dragon crest horns & fangs!
        sweep_curve(m, [[sx_h * 0.016, 0.094, 0.67], [sx_h * 0.028, 0.118, 0.62], [sx_h * 0.032, 0.128, 0.58]],
                    [0.009, 0.006, 0.002], [0.007, 0.005, 0.002], uv_goldbrz, n_sides=8)
        sweep_curve(m, [[sx_h * 0.012, 0.088, 0.745], [sx_h * 0.010, 0.072, 0.748]], [0.004, 0.0012], [0.004, 0.0012], uv_goldbrz, n_sides=6)
    # Classic lantaka U-shaped rail SWIVEL-YOKE PINTLE LUG under barrel balance point (z = +0.34, y = +0.055 .. -0.028)!
    for sx_y in (-1.0, 1.0):
        sweep_curve(m, [[sx_y * 0.022, 0.074, 0.34], [sx_y * 0.024, 0.025, 0.34], [0.0, 0.008, 0.34]], 0.0065, 0.0065, uv_verdigris, n_sides=8)
    sweep_curve(m, [[0.0, 0.010, 0.34], [0.0, -0.034, 0.34]], [0.009, 0.007], [0.009, 0.007], uv_verdigris, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_mariner_dragon_lantaka', 'Corsair Sea-Dragon Bronze Lantaka',
                             'ring_sea_mariners', 'Ring Sea Mariners', 'Corsair Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 22. msh_mariner_flintlock_sea_pistol (ring_sea_mariners, pistol, 0.42 m — one-handed, NO support!)
def build_mariner_flintlock_sea_pistol():
    atlas = PbrAtlas512()
    atlas.set_hero_base('wood.totem.adzed.b', tint=(0.48, 0.28, 0.16), contrast=1.20, rough_bias=-0.16, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 16)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    brass = (238, 196, 82, 250)
    # Brass filigree sea-scroll inlay & diamond grip checkering on walnut pistol stock!
    for yk in range(220, 440, 16):
        hd.line([(28, yk), (228, yk + 32)], fill=(36, 18, 10, 210), width=2)
        hd.line([(228, yk), (28, yk + 32)], fill=(36, 18, 10, 210), width=2)
    hd.rounded_rectangle([24, 210, 232, 460], radius=22, outline=brass, width=6)
    md.rounded_rectangle([24, 210, 232, 460], radius=22, outline=242, width=6)
    atlas.overlay_hero_art(hero_im, rough_val=0.34, bump_strength=3.0, met_pil=met_im)

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.50), metallic=0.94, rough_bias=-0.32)
    uv_steel = atlas.set_slot(1, 'metal.paktong.brushed', tint=(0.90, 0.94, 0.99), metallic=0.92, rough_bias=-0.32)

    m = SculptMesh()
    # 0.42 m Boarding Flintlock Sea-Pistol: z = -0.095 (heavy brass skull-crusher butt-cap) to +0.325 (cannon-turned muzzle)!
    # 1. Swept bird's-head / naval pistol grip curving from [-0.088, -0.085] up through [0, 0, 0] into forestock (+0.26)
    p_pts = [
        [0.0, -0.088, -0.082],
        [0.0, -0.052, -0.048],
        [0.0, -0.008, -0.012],
        [0.0, +0.038, +0.022],
        [0.0, +0.048, +0.120],
        [0.0, +0.048, +0.255],
    ]
    rz_p = [0.022, 0.021, 0.019, 0.020, 0.018, 0.015]
    rx_p = [0.018, 0.017, 0.016, 0.017, 0.016, 0.013]
    sweep_curve(m, p_pts, rz_p, rx_p, PbrAtlas512.UV_HERO, n_sides=16)

    # Heavy embossed brass SKULL-CRUSHER POMMEL BUTT-CAP, lanyard ring, & captive swivel-ramrod stirrup!
    sweep_curve(m, [[0.0, -0.068, -0.062], [0.0, -0.092, -0.086], [0.0, -0.106, -0.095]],
                [0.024, 0.026, 0.010], [0.020, 0.022, 0.009], uv_brass, n_sides=18, flute_amp=0.08, flute_freq=8)
    add_torus_ring(m, [0.0, -0.108, -0.096], 0.012, 0.0035, 0.0035, uv_brass, axis='x', n_seg=16)
    add_trigger_and_guard(m, uv_brass, z_shift=0.016)
    add_flintlock_assembly(m, uv_brass, uv_steel, y_lock=0.052, z_lock=0.045)
    # Ornate S-scroll brass counter-lock sideplate & boarding sash BELT-HOOK on -X side!
    sweep_curve(m, [[-0.018, 0.048, 0.01], [-0.020, 0.058, 0.045], [-0.018, 0.048, 0.085]], 0.009, 0.004, uv_brass, n_sides=10)
    # Heavy brass-mounted boarding barrel (+0.01 .. +0.325) + hinged captive swivel-ramrod link at muzzle!
    add_barrel_and_bands(m, 0.01, 0.325, y_bar=0.064, r_breech=0.0155, r_mid=0.0135, muzzle_flare=0.005,
                         n_sides_bar=16, band_zs=(0.12, 0.22), uv_barrel=uv_brass, uv_band=uv_steel, ramrod_uv=uv_brass)
    sweep_curve(m, [[0.0, 0.064, 0.305], [0.0, 0.043, 0.305]], 0.005, 0.007, uv_steel, n_sides=10)
    sweep_curve(m, [[-0.018, 0.054, 0.08], [-0.026, 0.054, 0.06], [-0.024, 0.048, -0.03]],
                [0.006, 0.005, 0.003], [0.004, 0.004, 0.003], uv_steel, n_sides=10)

    P, N, UV, T = m.finalize()
    entry = make_pistol_entry('msh_mariner_flintlock_sea_pistol', 'Corsair Brass-Mounted Flintlock Sea-Pistol',
                              'ring_sea_mariners', 'Ring Sea Mariners', 'Corsair Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 23. msh_bounty_revolving_pepperbox_carbine (captives_and_arena, rifle, 1.04 m)
def build_bounty_revolving_pepperbox_carbine():
    atlas = PbrAtlas512()
    atlas.set_hero_base('wood.totem.adzed', tint=(0.44, 0.26, 0.16), contrast=1.22, rough_bias=-0.16, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 18)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    brass = (234, 192, 78, 250)
    # Manhunter warrant-badge star & brass patchbox inlaid into dark walnut carbine stock!
    cx, cy = 128, 340
    pts_st = [(cx + (52 if k % 2 == 0 else 24) * math.cos(k * math.pi / 6.0),
               cy + (52 if k % 2 == 0 else 24) * math.sin(k * math.pi / 6.0)) for k in range(12)]
    hd.polygon(pts_st, fill=brass, outline=(96, 64, 18, 250))
    md.polygon(pts_st, fill=245)
    atlas.overlay_hero_art(hero_im, rough_val=0.34, bump_strength=3.0, met_pil=met_im)

    uv_blued = atlas.set_slot(0, 'metal.steel.hammered', tint=(0.32, 0.38, 0.48), metallic=0.92, rough_bias=-0.30)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.22, 0.98, 0.50), metallic=0.94, rough_bias=-0.32)
    uv_nipple = atlas.set_slot(2, 'dalab/cahokia-copper-repousse', tint=(1.18, 0.74, 0.44), metallic=0.90, rough_bias=-0.26)

    m = SculptMesh()
    # 1.04 m Manhunter 6-Barrelled Revolving Pepperbox Percussion Carbine: z = -0.37 to +0.67!
    add_sculpted_gunstock(m, -0.37, 0.12, style='musket', uv_stock=PbrAtlas512.UV_HERO, uv_butt=uv_brass)
    add_trigger_and_guard(m, uv_brass)
    # Brass receiver frame & percussion bar-hammer on +Y (z = -0.02 .. +0.11) + copper percussion cap shield!
    sweep_curve(m, [[0.0, 0.068, -0.02], [0.0, 0.072, 0.11]], 0.032, 0.028, uv_brass, n_sides=16)
    sweep_curve(m, [[0.0, 0.098, -0.01], [0.0, 0.116, 0.03], [0.0, 0.102, 0.08]], [0.008, 0.007, 0.009], [0.006, 0.005, 0.007], uv_blued, n_sides=8)

    # ICONIC 6-BARRELLED REVOLVING CLUSTER (6 individual blued-steel barrels arranged around central brass arbor rod from z = +0.10 to +0.67)!
    sweep_curve(m, [[0.0, 0.072, 0.10], [0.0, 0.072, 0.67]], 0.008, 0.008, uv_brass, n_sides=10)
    r_ring = 0.020
    for k in range(6):
        a = 2.0 * math.pi * k / 6.0
        bx, by = r_ring * math.cos(a), 0.072 + r_ring * math.sin(a)
        sweep_curve(m, [[bx, by, 0.10], [bx, by, 0.67]], 0.0092, 0.0092, uv_blued, n_sides=10)
        # Copper percussion nipple at breech of each barrel
        sweep_curve(m, [[bx * 0.85, by, 0.085], [bx * 0.85, by, 0.105]], 0.004, 0.004, uv_nipple, n_sides=6)
    # Two fluted brass spider-spacer rings binding all 6 barrels at z = +0.34 and z = +0.63!
    for z_sp in (0.13, 0.38, 0.635):
        sweep_curve(m, [[0.0, 0.072, z_sp - 0.012], [0.0, 0.072, z_sp + 0.012]], 0.0305, 0.0305,
                    uv_brass, n_sides=18, flute_amp=0.08, flute_freq=6)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_bounty_revolving_pepperbox_carbine', 'Manhunter Six-Barrel Pepperbox Carbine',
                             'captives_and_arena', 'Captives & Arena', 'Manhunter & Arena Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 24. msh_hazmat_quarantine_flare_pistol (hazmat_and_trades, pistol, 0.38 m — one-handed, NO support!)
def build_hazmat_quarantine_flare_pistol():
    atlas = PbrAtlas512()
    # Heavy cast-brass wide-bore Blade-cordon chemical signal flare pistol with yellow/black quarantine hazard stripes!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.22, 0.96, 0.44), contrast=1.20, metallic=0.90, rough_bias=-0.26, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 232)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    # Quarantine yellow/black diagonal hazard chevrons & crimson chemical-flare ring near muzzle!
    hd.rectangle([0, 90, 256, 175], fill=(242, 192, 34, 248))
    md.rectangle([0, 90, 256, 175], fill=25)
    for xk in range(-40, 280, 36):
        hd.polygon([(xk, 175), (xk + 18, 90), (xk + 34, 90), (xk + 16, 175)], fill=(24, 24, 28, 248))
    hd.rectangle([0, 24, 256, 56], fill=(208, 38, 32, 245))
    md.rectangle([0, 24, 256, 56], fill=30)
    atlas.overlay_hero_art(hero_im, rough_val=0.38, bump_strength=3.0, met_pil=met_im)

    uv_bakelite = atlas.set_slot(0, 'leather.cuir_bouilli', tint=(0.38, 0.18, 0.14), contrast=1.2, rough_bias=-0.16)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.20, 0.98, 0.48), metallic=0.94, rough_bias=-0.30)
    uv_steel = atlas.set_slot(2, 'armor.lamellar.iron', tint=(0.68, 0.72, 0.78), metallic=0.88, rough_bias=-0.22)
    uv_cord = atlas.set_slot(3, 'tungang/highvis-bead-stencil', tint=(1.06, 1.00, 0.88), contrast=1.2)

    m = SculptMesh()
    # 0.38 m Blade-Cordon Heavy Cast-Brass Quarantine Signal Flare & Grapnel-Line Pistol: z = -0.085 to +0.295!
    # 1. Ribbed dark bakelite/leather grip (-0.085 .. +0.025) + brass lanyard butt-ring
    g_pts = [[0.0, -0.086, -0.068], [0.0, -0.042, -0.036], [0.0, 0.008, 0.0], [0.0, 0.046, 0.022]]
    sweep_curve(m, g_pts, [0.021, 0.019, 0.018, 0.022], [0.016, 0.015, 0.015, 0.018], uv_bakelite,
                n_sides=14, flute_amp=0.06, flute_freq=8)
    add_torus_ring(m, [0.0, -0.098, -0.074], 0.014, 0.0038, 0.0038, uv_brass, axis='x', n_seg=14)
    add_trigger_and_guard(m, uv_brass, z_shift=0.014, ornate_scroll=False)

    # 2. Heavy break-action brass standing breech, top-break latch, spur hammer, & WIDE-BORE 37mm BELL FLARE BARREL (+0.01 .. +0.295)!
    sweep_curve(m, [[0.0, 0.058, -0.025], [0.0, 0.064, 0.055]], 0.026, 0.020, uv_brass, n_sides=14)
    sweep_curve(m, [[0.0, 0.082, -0.020], [0.0, 0.106, -0.036]], [0.008, 0.006], [0.006, 0.005], uv_steel, n_sides=10)
    zs_fl = np.linspace(0.045, 0.295, 16)
    rs_fl = [0.024 + 0.012 * (max(0.0, (z - 0.215) / 0.080) ** 1.4) for z in zs_fl]
    sweep_curve(m, [[0.0, 0.068, z] for z in zs_fl], rs_fl, rs_fl, PbrAtlas512.UV_HERO, n_sides=18)
    # Recessed dark 37mm flare-bore mouth + 4 brass heat-dissipation barrel ribs!
    sweep_curve(m, [[0.0, 0.068, 0.290], [0.0, 0.068, 0.296]], [0.033, 0.025], [0.033, 0.025], uv_steel, n_sides=16)
    for z_rib in (0.075, 0.110, 0.145, 0.180):
        sweep_curve(m, [[0.0, 0.068, z_rib - 0.006], [0.0, 0.068, z_rib + 0.006]], 0.0275, 0.0275, uv_brass, n_sides=16)
    # Side-saddle twin spare brass flare-cartridge loops on +X receiver + underslung grapnel-line spool & 3-fluke grapnel hook!
    for y_sh in (0.054, 0.078):
        sweep_curve(m, [[0.024, y_sh, 0.015], [0.024, y_sh, 0.068]], 0.0085, 0.0085, uv_brass, n_sides=12)
    sweep_curve(m, [[0.0, 0.028, z] for z in (0.085, 0.100, 0.185, 0.200)],
                [0.020, 0.015, 0.015, 0.020], [0.020, 0.015, 0.015, 0.020], uv_cord, n_sides=14)
    for k_fl in range(3):
        a_f = 2.0 * math.pi * k_fl / 3.0
        sweep_curve(m, [[0.0, 0.028, 0.235], [0.018 * math.cos(a_f), 0.028 + 0.018 * math.sin(a_f), 0.212]],
                    [0.005, 0.002], [0.005, 0.002], uv_steel, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = make_pistol_entry('msh_hazmat_quarantine_flare_pistol', 'Quarantine Cast-Brass Signal Flare Pistol',
                              'hazmat_and_trades', 'Hazmat & Trades', 'Quarantine & Delver Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 25. msh_mutant_biogel_spine_lobber (valley_mutants, rifle, 1.08 m)
def build_mutant_biogel_spine_lobber():
    atlas = PbrAtlas512()
    # Ruptured cryo-canister & ribbed bio-vat pneumatic spine-launcher glowing with toxic green/cyan canister ports!
    atlas.set_hero_base('armor.lamellar.iron', tint=(0.50, 0.56, 0.58), contrast=1.22, metallic=0.84, rough_bias=-0.16, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 215)
    rgh_im = Image.new('L', (256, 512), 82)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    rd = ImageDraw.Draw(rgh_im)

    lime = (92, 255, 76, 252)
    cyan = (58, 242, 226, 248)
    for yk in range(72, 456, 86):
        hd.rounded_rectangle([58, yk, 198, yk + 48], radius=16, fill=lime, outline=cyan, width=5)
        md.rounded_rectangle([58, yk, 198, yk + 48], radius=16, fill=10)
        rd.rounded_rectangle([58, yk, 198, yk + 48], radius=16, fill=24)
    atlas.overlay_hero_art(hero_im, bump_strength=3.2, met_pil=met_im, rough_pil=rgh_im)

    uv_biogel = atlas.set_slot(0, 'armor.biogel.vat', tint=(0.45, 1.48, 0.42), contrast=1.25, rough_bias=-0.44)
    uv_osteo = atlas.set_slot(1, 'armor.osteoderm.scute', tint=(0.94, 0.88, 0.72), contrast=1.22, rough_bias=-0.08)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.12, 0.88, 0.46), metallic=0.88, rough_bias=-0.24)
    uv_cyan = atlas.set_slot(3, 'stone.ammolite.opalshell', tint=(0.42, 1.25, 1.18), rough_bias=-0.44)

    m = SculptMesh()
    # 1.08 m Valley Mutant Bio-Vat Pneumatic Spine-Lobber: z = -0.37 (ruptured cryo-stock) to +0.71 (calcified bone-spine muzzle)!
    add_sculpted_gunstock(m, -0.37, 0.36, style='skeleton', uv_stock=uv_osteo, uv_butt=uv_brass)
    add_trigger_and_guard(m, uv_brass)
    # Ribbed peristaltic bio-vat launcher barrel (+0.0 .. +0.62) with glowing bioluminescent ports + protruding bone spine (+0.71)!
    zs_v = np.linspace(-0.02, 0.62, 22)
    r_v = [0.024 + 0.005 * math.sin(9.0 * math.pi * (z + 0.02) / 0.64) for z in zs_v]
    sweep_curve(m, [[0.0, 0.074, z] for z in zs_v], r_v, r_v, PbrAtlas512.UV_HERO, n_sides=16)
    # Calcified osteoderm bone-jaw muzzle shroud + barbed bone projectile tip at z = +0.60 .. +0.71!
    for sy_j in (-1.0, 1.0):
        sweep_curve(m, [[0.0, 0.074 + sy_j * 0.022, 0.58], [0.0, 0.074 + sy_j * 0.028, 0.66]],
                    [0.014, 0.004], [0.018, 0.006], uv_osteo, n_sides=8)
    sweep_curve(m, [[0.0, 0.074, 0.60], [0.0, 0.074, 0.71]], [0.012, 0.002], [0.012, 0.002], uv_osteo, n_sides=6)

    # Glowing side-slung pressurized BIOGEL CRYO-CANISTER & snaking green peristaltic feed hoses!
    sweep_curve(m, [[0.032, 0.038, z] for z in (0.05, 0.08, 0.34, 0.37)],
                [0.010, 0.024, 0.024, 0.010], [0.010, 0.024, 0.024, 0.010], uv_biogel, n_sides=14)
    sweep_curve(m, [[0.032, 0.038, 0.05], [0.028, 0.058, -0.06], [0.016, 0.074, 0.02]], 0.007, 0.007, uv_cyan, n_sides=8)
    sweep_curve(m, [[0.032, 0.038, 0.37], [0.026, 0.064, 0.45], [0.016, 0.074, 0.50]], 0.007, 0.007, uv_biogel, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_mutant_biogel_spine_lobber', 'Mutant Bio-Vat Pneumatic Spine-Lobber',
                             'valley_mutants', 'Valley Mutants & Cults', 'Hexahedron & Ruin Cult Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# 26. msh_ancient_pneumatic_harpoon_rifle (cyber_liches, rifle, 1.24 m — LORE.md §4!)
def build_ancient_pneumatic_harpoon_rifle():
    atlas = PbrAtlas512()
    # Canonical LORE.md §4 Ancient brushed-titanium & gold-anodized aerospace chassis!
    atlas.set_hero_base('metal.paktong.brushed', tint=(0.94, 0.97, 1.02), contrast=1.18, metallic=0.94, rough_bias=-0.34, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 245)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    gold_anod = (242, 198, 76, 252)
    cyan_led = (64, 236, 248, 248)
    # Gold-anodized aerospace trim bevels & Ancient telemetry status chevrons!
    hd.rectangle([16, 20, 240, 492], outline=gold_anod, width=8)
    hd.rectangle([88, 60, 168, 452], fill=(54, 60, 70, 225), outline=gold_anod, width=3)
    for yk in range(110, 410, 64):
        hd.rectangle([104, yk, 152, yk + 18], fill=cyan_led)
        md.rectangle([104, yk, 152, yk + 18], fill=20)
    atlas.overlay_hero_art(hero_im, rough_val=0.22, bump_strength=2.8, met_pil=met_im)

    uv_gold = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.26, 1.04, 0.50), metallic=0.96, rough_bias=-0.36)
    uv_hex = atlas.set_slot(1, 'armor.ancient.hex_weave', tint=(0.36, 0.40, 0.46), contrast=1.22, rough_bias=-0.12)
    uv_titanium = atlas.set_slot(2, 'armor.republic.cuirass_steel', tint=(0.95, 0.98, 1.02), metallic=0.95, rough_bias=-0.36)
    uv_cyan = atlas.set_slot(3, 'stone.ammolite.opalshell', tint=(0.48, 1.22, 1.28), rough_bias=-0.46)

    m = SculptMesh()
    # 1.24 m Ancient Brushed-Titanium & Gold-Anodized Pneumatic Harpoon Rifle: z = -0.37 to +0.87 (barbed alloy harpoon point)!
    add_sculpted_gunstock(m, -0.37, 0.48, style='skeleton', uv_stock=PbrAtlas512.UV_HERO, uv_butt=uv_gold)
    add_trigger_and_guard(m, uv_gold, ornate_scroll=False)
    # Sleek octagonal brushed-titanium launch barrel (+0.0 .. +0.68) + elevated aerospace optic rail on +Y!
    add_barrel_and_bands(m, -0.02, 0.68, y_bar=0.074, r_breech=0.018, r_mid=0.015, muzzle_flare=0.003,
                         n_sides_bar=8, band_zs=(0.18, 0.44, 0.64), uv_barrel=PbrAtlas512.UV_HERO, uv_band=uv_gold)
    sweep_curve(m, [[0.0, 0.098, -0.04], [0.0, 0.098, 0.36]], 0.008, 0.012, uv_hex, n_sides=8)

    # TWIN GOLD-ANODIZED HIGH-PRESSURE GAS CYLINDERS flanking underside of forestock (x = +-0.022, y = +0.042, z = +0.10 .. +0.56)!
    for sx_g in (-1.0, 1.0):
        sweep_curve(m, [[sx_g * 0.021, 0.042, z] for z in (0.09, 0.13, 0.52, 0.56)],
                    [0.007, 0.016, 0.016, 0.007], [0.007, 0.016, 0.016, 0.007], uv_gold, n_sides=14)
        sweep_curve(m, [[sx_g * 0.021, 0.042, 0.30], [sx_g * 0.021, 0.042, 0.34]], 0.017, 0.017, uv_cyan, n_sides=12)

    # SEATED BARBED TITANIUM-ALLOY HARPOON SHAFT & TWIN-BARB HEAD protruding at +Z (+0.66 .. +0.87)!
    sweep_curve(m, [[0.0, 0.074, 0.66], [0.0, 0.074, 0.80]], 0.0065, 0.0065, uv_titanium, n_sides=10)
    sp_h = [(-0.010, 0.78), (-0.026, 0.80), (-0.014, 0.835), (0.0, 0.870)]
    ed_h = [(+0.010, 0.78), (+0.026, 0.80), (+0.014, 0.835), (0.0, 0.870)]
    # Build harpoon head in (X, Z) around y = 0.074!
    m_head = SculptMesh()
    add_blade_loft(m_head, sp_h, ed_h, [0.011, 0.010, 0.006, 0.0014], uv_titanium, fuller=0.16, diamond_sharp=0.45)
    # Rotate m_head so its +Y blade axis aligns to +Z at y = 0.074!
    m_head.transform(rot_x(90), t=(0.0, 0.074, 0.0))
    Ph, Nh, UVh, Th = m_head.finalize()
    m.add_raw(Ph, Nh, UVh, Th)
    for sx_b in (-1.0, 1.0):
        sweep_curve(m, [[sx_b * 0.010, 0.074, 0.805], [sx_b * 0.030, 0.074, 0.768]], [0.005, 0.0014], [0.004, 0.0014], uv_gold, n_sides=6)

    P, N, UV, T = m.finalize()
    entry = make_rifle_entry('msh_ancient_pneumatic_harpoon_rifle', 'Ancient Titanium Pneumatic Harpoon Rifle',
                             'cyber_liches', 'Ancients & Cyber-Liches', 'Ancient Relic Arms')
    return P, N, UV, T, atlas.encode_blobs(), entry


# ==============================================================================
# Main Build Entrypoint
# ==============================================================================
BUILDERS = [
    build_rep_roketstad_rifled_musket,
    build_clan_salpetervik_bronze_arquebus,
    build_izani_aidol_voltigeur_musket,
    build_izani_legion_manuballista,
    build_voth_janissary_solar_tufek,
    build_voth_drum_boiler_blunderbuss,
    build_voth_torus_leafspring_arbalest,
    build_xanadu_concession_toradar,
    build_eternian_sanctum_tanegashima,
    build_hayrant_kep_saltpeter_musket,
    build_tabisti_verge_arquebus,
    build_jimjam_horological_wheellock,
    build_yuni_butte_compound_arbalest,
    build_yusar_voltaic_ley_rifle,
    build_hist_longsong_repeating_crossbow,
    build_tungang_pneumatic_bolt_driver,
    build_caravan_brass_blunderbuss,
    build_fell_blakhed_cliff_crossbow,
    build_bandit_camel_jezail,
    build_bandit_salvage_arbalest,
    build_mariner_dragon_lantaka,
    build_mariner_flintlock_sea_pistol,
    build_bounty_revolving_pepperbox_carbine,
    build_hazmat_quarantine_flare_pistol,
    build_mutant_biogel_spine_lobber,
    build_ancient_pneumatic_harpoon_rifle,
]


def main():
    os.makedirs(OUT_PROPS, exist_ok=True)
    os.makedirs(OUT_THUMBS, exist_ok=True)
    os.makedirs(os.path.dirname(OUT_MANIFEST), exist_ok=True)

    manifest_props = []
    print("=== Building 26 Bespoke Gunpowder Firearms & Mechanical Crossbows (Phase 2) ===")
    for build_fn in BUILDERS:
        P, N, UV, T, blobs, entry = build_fn()
        pid = entry['id']
        glb_path = os.path.join(OUT_PROPS, f"{pid}.glb")
        thumb_path = os.path.join(OUT_THUMBS, f"{pid}.png")

        write_bespoke_prop_glb(glb_path, pid, P, N, UV, T, blobs, tassel_spec=None)
        render_ranged_thumb_256(thumb_path, P, N, UV, T, blobs, kind=entry['kind'])
        manifest_props.append(entry)

        span = (P.max(0) - P.min(0)).round(3)
        print(f"  {pid:40s} | {entry['hand']} | {entry['kind']:8s} | {len(T):4d} tris | span={span.tolist()} | {os.path.getsize(glb_path)//1024} KB")

    with open(OUT_MANIFEST, 'w', encoding='utf-8', newline='\n') as f:
        json.dump({'props': manifest_props}, f, indent=2)
    print(f"=== Wrote {len(manifest_props)} entries -> {OUT_MANIFEST} ===")


if __name__ == '__main__':
    main()
