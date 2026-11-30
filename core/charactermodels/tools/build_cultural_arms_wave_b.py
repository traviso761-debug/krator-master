#!/usr/bin/env python3
"""Build 15 bespoke procedural PBR-textured cultural weapons & shields (Wave B) across 8 cultures:
  1. Frogmen (`frogmen` / "Frogmen" / "Fen & Thunderdome Arms"):
     - msh_frog_trident_gig (R, spear, 1.94 m, with Tassel_0 -> Tassel_0_tip)
     - msh_frog_thunderdome_sawclub (R, mace, 0.86 m)
     - msh_frog_lilypad_shield (L, shield, 0.84 m x 0.80 m)
  2. Kimr (`kimr` / "Kimr" / "Labyrinth Canyon Arms"):
     - msh_kimr_aurochs_labrys (R, axe, 0.94 m)
     - msh_kimr_labyrinth_shield (L, shield, 0.94 m x 0.54 m)
  3. Fellgangs (`fellgangs` / "Fellgangs" / "Blakhed Rift Arms"):
     - msh_fell_lochaber_axe (R, spear, 1.96 m)
     - msh_fell_slate_targe (L, shield, 0.78 m x 0.78 m)
  4. Yusar & Shumar (`yusar` / "Yusar & Shumar" / "Carcosa & Shumari Arms"):
     - msh_yusar_shumar_notched_blade (R, sword, 1.00 m)
     - msh_yusar_carcosa_halberd (R, spear, 2.02 m, with Tassel_0 -> Tassel_0_tip)
     - msh_yusar_pallid_aegis (L, shield, 0.92 m x 0.50 m)
  5. Captives & Arena (`captives_and_arena` / "Captives & Arena" / "Gladiator Panoply"):
     - msh_arena_retiarius_trident (R, spear, 1.96 m, with Tassel_0 -> Tassel_0_tip)
     - msh_arena_span_bone_gladius (R, sword, 0.86 m)
  6. Ring Sea Mariners (`ring_sea_mariners` / "Ring Sea Mariners" / "Corsair Arms"):
     - msh_mariner_boarding_cutlass (R, scimitar, 0.88 m, curved inward toward +Z)
  7. Screamers & Valley Mutants ("Hexahedron & Ruin Cult Arms"):
     - msh_screamer_megaphone_maul (screamers, R, mace, 0.92 m)
     - msh_mutant_biogel_cleaver (valley_mutants, R, axe, 0.90 m)

Outputs ONLY:
  - pieces/props/<id>.glb (15 GLBs)
  - dist/thumbs/props/<id>.png (15 crisp 256x256 RGBA shaded renders)
  - tools/garments/cultures/cultural_arms_wave_b_manifest.json ({"props": [...]})
"""
import json
import math
import os
import sys
import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(HERE, 'tools'))

import build_cultural_arms_wave_a as wa
from build_cultural_arms_wave_a import (
    PbrAtlas512,
    SculptMesh,
    add_blade_loft,
    add_loft,
    add_sculpted_shield_board,
    add_shield_rear_grip,
    add_torus_ring,
    compute_smooth_normals,
    render_prop_thumb_256,
    rot_x,
    rot_y,
    rot_z,
    sweep_curve,
    write_bespoke_prop_glb,
)

OUT_PROPS = os.path.join(HERE, 'pieces', 'props')
OUT_THUMBS = os.path.join(HERE, 'dist', 'thumbs', 'props')
OUT_MANIFEST = os.path.join(HERE, 'tools', 'garments', 'cultures', 'cultural_arms_wave_b_manifest.json')


def add_sculpted_visage_disc(mesh, center_xyz, radius_y, radius_z, depth_x, uv_rect, face_dir=-1.0, grid_n=20):
    """Sculpt a serene 3D theatrical Pallid Mask / ancestor visage relief."""
    cx, cy, cz = center_xyz
    ny_g = nz_g = int(grid_n)
    P, UV = [], []
    u0, v0, u1, v1 = uv_rect
    ys = np.linspace(-1.0, 1.0, ny_g)
    zs = np.linspace(-1.0, 1.0, nz_g)
    for yn in ys:
        for zn in zs:
            r = math.sqrt(yn * yn + zn * zn)
            clamp_s = 1.0 / max(1.0, r)
            yc, zc = yn * clamp_s, zn * clamp_s
            dome = max(0.0, 1.0 - (yc * yc + zc * zc)) ** 0.65
            nose = 0.36 * math.exp(-((zc / 0.15) ** 2)) * math.exp(-(((yc - 0.04) / 0.34) ** 2))
            brow_y = 0.34 - 0.10 * (zc * zc)
            brow = 0.24 * math.exp(-(((yc - brow_y) / 0.10) ** 2)) * math.exp(-((zc / 0.72) ** 2))
            e_dist = min(
                ((zc - 0.35) / 0.19) ** 2 + ((yc - 0.17) / 0.10) ** 2,
                ((zc + 0.35) / 0.19) ** 2 + ((yc - 0.17) / 0.10) ** 2,
            )
            slit = math.exp(-(((yc - 0.17) / 0.030) ** 2)) * math.exp(-(((abs(zc) - 0.35) / 0.17) ** 2))
            eye = -0.18 * math.exp(-e_dist) + 0.10 * slit
            mouth = 0.16 * math.exp(-(((yc + 0.34) / 0.08) ** 2)) * math.exp(-((zc / 0.28) ** 2))
            mouth_line = -0.12 * math.exp(-(((yc + 0.34) / 0.025) ** 2)) * math.exp(-((zc / 0.24) ** 2))
            h = (0.56 * dome + nose + brow + eye + mouth + mouth_line) * max(0.0, 1.0 - 0.82 * (yc * yc + zc * zc))
            P.append([cx + face_dir * depth_x * h, cy + yc * radius_y, cz + zc * radius_z])
            UV.append([u0 + (zc * 0.5 + 0.5) * (u1 - u0), v1 - (yc * 0.5 + 0.5) * (v1 - v0)])
    P = np.array(P, dtype=float)
    UV = np.array(UV, dtype=np.float32)
    T = []
    for iy in range(ny_g - 1):
        for iz in range(nz_g - 1):
            a = iy * nz_g + iz
            b, c, d = a + 1, a + nz_g + 1, a + nz_g
            if np.linalg.norm(P[b] - P[a]) < 1e-5 or np.linalg.norm(P[d] - P[a]) < 1e-5:
                continue
            if face_dir < 0:
                T.append([a, b, c])
                T.append([a, c, d])
            else:
                T.append([a, c, b])
                T.append([a, d, c])
    T = np.array(T, dtype=np.int64)
    N = compute_smooth_normals(P, T)
    mesh.add_raw(P, N, UV, T)


# ==============================================================================
# 1. FROGMEN (`frogmen` / "Frogmen" / "Fen & Thunderdome Arms")
# ==============================================================================

# 1A. msh_frog_trident_gig (frogmen, R, spear, 1.94 m, WITH Tassel_0 -> Tassel_0_tip!)
def build_frog_trident_gig():
    atlas = PbrAtlas512()
    # Verdigris-patinated fen bronze trident prongs with bright honed bronze barbs & engraved frog-spawn ripples!
    atlas.set_hero_base('metal.bronze.leafscale', tint=(0.68, 1.02, 0.84), contrast=1.20, metallic=0.82,
                        rough_bias=-0.18, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 232)
    rgh_im = Image.new('L', (256, 512), 76)
    hd = ImageDraw.Draw(hero_im)
    bright_brz = (224, 182, 92, 235)
    verdigris = (54, 152, 126, 225)
    hd.rectangle([0, 0, 46, 512], fill=bright_brz)
    hd.rectangle([210, 0, 256, 512], fill=bright_brz)
    for yk in range(60, 460, 54):
        hd.ellipse([96, yk - 18, 160, yk + 18], outline=bright_brz, width=3)
        hd.ellipse([114, yk - 6, 142, yk + 6], fill=verdigris)
    atlas.overlay_hero_art(hero_im, bump_strength=2.8, met_pil=met_im, rough_pil=rgh_im)

    uv_bogoak = atlas.set_slot(0, 'wood.totem.adzed.b', tint=(0.34, 0.30, 0.24), contrast=1.22)
    uv_bronze = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(0.94, 0.86, 0.56), metallic=0.88, rough_bias=-0.24)
    uv_amber = atlas.set_slot(2, 'cloth.silk.beadcone', tint=(1.18, 0.84, 0.28), contrast=1.25, rough_bias=-0.28)
    uv_reed = atlas.set_slot(3, 'straw.reed.plaited', tint=(0.74, 0.80, 0.46), contrast=1.2)
    uv_shell = atlas.set_slot(4, 'plaster.ganch.carved', tint=(0.94, 0.90, 0.80), contrast=0.88, rough_bias=-0.22)
    uv_frogskin = atlas.set_slot(5, 'leather.reptile.scute', tint=(0.48, 0.84, 0.46), contrast=1.22)

    m = SculptMesh()
    # 1.94 m Fen Frog-Gig Barbed Bronze Trident: y = -0.68 (fen anchor ferrule) to y = +1.26 (central barbed gig point)!
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.68, -0.62, -0.56, -0.50)],
                [0.004, 0.020, 0.022, 0.017], [0.004, 0.020, 0.022, 0.017], uv_bronze, n_sides=12)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.50, 0.81, 18)], 0.0165, 0.0165, uv_bogoak, n_sides=12)
    # Frogskin grip (-0.08..+0.14) & glowing amber beadcone lashing collars!
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.08, 0.14, 7)], 0.0182, 0.0182, uv_frogskin, n_sides=14)
    for yb in (-0.10, 0.15, 0.44, 0.78):
        sweep_curve(m, [[0.0, yb - 0.020, 0.0], [0.0, yb + 0.020, 0.0]], 0.0215, 0.0215, uv_amber,
                    n_sides=14, flute_amp=0.10, flute_freq=10)

    # Sculpted arched verdigris-bronze trident yoke (y = +0.80 .. +0.88, spanning z = -0.112 .. +0.112)
    yoke_zs = np.linspace(-0.112, 0.112, 17)
    yoke_pts = [[0.0, 0.825 + 0.036 * (z / 0.112) ** 2, z] for z in yoke_zs]
    sweep_curve(m, yoke_pts, 0.015, 0.013, uv_bronze, n_sides=10)
    sweep_curve(m, [[0.0, 0.79, 0.0], [0.0, 0.85, 0.0]], [0.024, 0.020], [0.022, 0.018], uv_bronze, n_sides=12)

    # THREE barbed patinated-bronze frog-gig prongs: center (z=0 -> y=+1.26) + outer twin tines (z=+-0.108 -> y=+1.225)!
    for sgn_t, y_tip in ((0.0, 1.260), (-1.0, 1.225), (1.0, 1.225)):
        ys_t = np.linspace(0.845, y_tip, 18)
        sp_t, ed_t, th_t = [], [], []
        for y in ys_t:
            u = min(1.0, max(0.0, (y - 0.845) / (y_tip - 0.845)))
            zc = sgn_t * (0.106 + 0.010 * math.sin(math.pi * u))
            hw = 0.014 * ((1.0 - u) ** 0.65) + 0.0012
            sp_t.append((zc - hw, y))
            ed_t.append((zc + hw, y))
            th_t.append(0.011 * (1.0 - 0.75 * u) + 0.0014)
        add_blade_loft(m, sp_t, ed_t, th_t, PbrAtlas512.UV_HERO, fuller=0.14, diamond_sharp=0.45, uv_follow_station=True)
        # Sharp recurved frog-gig barbs jutting out from each prong!
        for y_barb, b_scale in ((y_tip - 0.065, 1.0), (y_tip - 0.145, 0.88)):
            zc_b = sgn_t * 0.112
            for b_sgn in ((-1.0, 1.0) if sgn_t == 0.0 else (sgn_t, -sgn_t * 0.65)):
                sweep_curve(m, [[0.0, y_barb + 0.024, zc_b], [0.0, y_barb - 0.022, zc_b + b_sgn * 0.028 * b_scale]],
                            [0.006, 0.0014], [0.005, 0.0012], uv_bronze, n_sides=8)

    # Dynamic 3-node Tassel_0 -> Tassel_0_tip: woven marsh-reed & shell float tassel hung from +Z yoke arm!
    l1, l2 = 0.132, 0.198
    m_t1 = SculptMesh()
    sweep_curve(m_t1, [[0.0, 0.0, z] for z in np.linspace(-0.004, l1 + 0.004, 9)], 0.0072, 0.0072, uv_reed, n_sides=10)
    for za in (0.045, l1 - 0.014):
        sweep_curve(m_t1, [[0.0, 0.0, za - 0.011], [0.0, 0.0, za + 0.011]], [0.014, 0.012], [0.014, 0.012], uv_amber, n_sides=12)

    m_t2 = SculptMesh()
    # Ribbed white marsh-snail shell float + splayed green-reed fringe tails (z = 0 .. l2=0.198)
    zs_fl = np.linspace(-0.003, 0.095, 12)
    r_fl = [0.008 + 0.026 * math.sin(math.pi * min(1.0, max(0.0, (z + 0.003) / 0.098))) for z in zs_fl]
    sweep_curve(m_t2, [[0.0, 0.0, z] for z in zs_fl], r_fl, r_fl, uv_shell, n_sides=14, flute_amp=0.10, flute_freq=8)
    for k in range(6):
        ang = 2.0 * math.pi * k / 6.0
        dx, dy = math.cos(ang), math.sin(ang)
        sweep_curve(m_t2, [[0.006 * dx, 0.006 * dy, 0.090], [0.020 * dx, 0.020 * dy, 0.150], [0.026 * dx, 0.026 * dy, l2]],
                    [0.006, 0.007, 0.002], [0.004, 0.005, 0.0015], uv_reed, n_sides=8)

    P, N, UV, T = m.finalize()
    tassel_spec = {
        'translation': [0.006, 0.818, 0.068],
        'l1': l1,
        'l2': l2,
        'seg1': m_t1.finalize(),
        'seg2': m_t2.finalize(),
    }
    entry = {
        'id': 'msh_frog_trident_gig',
        'label': 'Frogman Bronze Barbed Fen Trident-Gig',
        'hand': 'R',
        'kind': 'spear',
        'glb': 'pieces/props/msh_frog_trident_gig.glb',
        'grip': 'fist',
        'people': 'frogmen',
        'culture_label': 'Frogmen',
        'subset': 'Fen & Thunderdome Arms',
        'src': 'build_cultural_arms_wave_b.py',
        'support': [0.0, 0.25, 0.0, 0.0, 0.72, 0.0],
        'blade': [0.80, 1.26],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel_spec


# 1B. msh_frog_thunderdome_sawclub (frogmen, R, mace, 0.86 m)
def build_frog_thunderdome_sawclub():
    atlas = PbrAtlas512()
    # Post-apoc Thunderdome rusted/ground circular steel buzz-sawblade hero canvas!
    atlas.set_hero_base('metal.steel.hammered', tint=(0.76, 0.78, 0.82), contrast=1.25, metallic=0.88,
                        rough_bias=-0.18, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 228)
    rgh_im = Image.new('L', (256, 512), 88)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    rd = ImageDraw.Draw(rgh_im)

    rust = (146, 62, 28, 225)
    hazard = (232, 178, 34, 240)
    bright_steel = (232, 238, 246, 245)
    cx, cy = 128, 256
    # Circular sawblade concentric rust patina, yellow Thunderdome hazard stencil arc, cooling slots & shiny rim!
    hd.ellipse([cx - 118, cy - 236, cx + 118, cy + 236], outline=bright_steel, width=14)
    rd.ellipse([cx - 118, cy - 236, cx + 118, cy + 236], outline=42, width=14)
    hd.ellipse([cx - 76, cy - 152, cx + 76, cy + 152], fill=rust, outline=hazard, width=6)
    md.ellipse([cx - 76, cy - 152, cx + 76, cy + 152], fill=140)
    for k in range(6):
        a = 2.0 * math.pi * k / 6.0
        sx_h, sy_h = cx + int(86 * math.cos(a)), cy + int(172 * math.sin(a))
        hd.ellipse([sx_h - 8, sy_h - 14, sx_h + 8, sy_h + 14], fill=(22, 24, 28, 248))
    hd.ellipse([cx - 28, cy - 56, cx + 28, cy + 56], fill=(54, 58, 66, 252), outline=bright_steel, width=4)
    atlas.overlay_hero_art(hero_im, bump_strength=3.2, met_pil=met_im, rough_pil=rgh_im)

    uv_pipe = atlas.set_slot(0, 'armor.lamellar.iron', tint=(0.68, 0.64, 0.62), metallic=0.84, rough_bias=-0.10)
    uv_rubber = atlas.set_slot(1, 'armor.salvage.tread_plate', tint=(0.24, 0.25, 0.28), contrast=1.25, rough_bias=0.14)
    uv_wood = atlas.set_slot(2, 'wood.totem.adzed', tint=(0.56, 0.38, 0.24), contrast=1.2)
    uv_jawbone = atlas.set_slot(3, 'plaster.ganch.carved', tint=(0.94, 0.88, 0.74), contrast=0.92, rough_bias=-0.12)
    uv_scrap = atlas.set_slot(4, 'bandits/shipbreaker-riveted-patchwork', tint=(1.0, 0.96, 0.90), contrast=1.2, metallic=0.65)
    uv_steel = atlas.set_slot(5, 'metal.paktong.brushed', tint=(0.94, 0.96, 1.00), metallic=0.94, rough_bias=-0.34)

    m = SculptMesh()
    # 0.86 m Thunderdome Circular-Sawblade & Gar-Jawbone War-Club: y = -0.16 (pipe-nut pommel) to y = +0.70 (top saw-tooth)!
    # 1. Heavy hardwood & iron-pipe haft (-0.16 .. +0.58) wrapped in ribbed black tire-rubber at grip!
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.160, -0.125, -0.100)], [0.028, 0.030, 0.020], [0.028, 0.030, 0.020], uv_pipe, n_sides=6)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.10, 0.36, 10)], 0.0185, 0.0175, uv_wood, n_sides=12)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.085, 0.115, 11)], 0.0205, 0.0195, uv_rubber,
                n_sides=14, flute_amp=0.07, flute_freq=8)
    # Slotted iron pipe-sleeve clamping the sawblade & jawbone (y = +0.34 .. +0.62)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(0.34, 0.62, 8)], 0.023, 0.021, uv_scrap, n_sides=10)

    # 2. Heavy CIRCULAR STEEL BUZZ-SAWBLADE (centered at y = +0.545, z = +0.058, radius = 0.126 m -> top reaches y + r + tooth = +0.70)!
    cy_s, cz_s, r_saw = 0.545, 0.058, 0.126
    # Disc body lofted along X from -0.0045 to +0.0045 with Hero UV mapped cleanly in (Z, Y)
    n_sa = 36
    angs = np.linspace(0.0, 2.0 * math.pi, n_sa, endpoint=False)
    for sx_f, flip_f in ((-1.0, False), (1.0, True)):
        u0, v0, u1, v1 = PbrAtlas512.UV_HERO
        P_d = [[sx_f * 0.0045, cy_s, cz_s]]
        UV_d = [[0.5 * (u0 + u1), 0.5 * (v0 + v1)]]
        for a in angs:
            dz, dy = math.cos(a), math.sin(a)
            P_d.append([sx_f * 0.0030, cy_s + r_saw * dy, cz_s + r_saw * dz])
            UV_d.append([u0 + (0.5 + 0.48 * dz) * (u1 - u0), v1 - (0.5 + 0.48 * dy) * (v1 - v0)])
        P_d = np.array(P_d, dtype=float)
        UV_d = np.array(UV_d, dtype=np.float32)
        T_d = [[0, 1 + k, 1 + ((k + 1) % n_sa)] if not flip_f else [0, 1 + ((k + 1) % n_sa), 1 + k] for k in range(n_sa)]
        T_d = np.array(T_d, dtype=np.int64)
        mesh_n = compute_smooth_normals(P_d, T_d)
        m.add_raw(P_d, mesh_n, UV_d, T_d)
    # 20 individual 3D hooked carbide buzz-saw teeth around perimeter + heavy hex arbor-bolt clamping hub!
    for k in range(20):
        a = 2.0 * math.pi * k / 20.0
        a_hook = a + 0.10
        p_r = [0.0, cy_s + (r_saw - 0.006) * math.sin(a), cz_s + (r_saw - 0.006) * math.cos(a)]
        p_t = [0.0, cy_s + (r_saw + 0.028) * math.sin(a_hook), cz_s + (r_saw + 0.028) * math.cos(a_hook)]
        sweep_curve(m, [p_r, p_t], [0.013, 0.002], [0.0055, 0.002], uv_steel, n_sides=6)
    sweep_curve(m, [[-0.024, cy_s, cz_s], [0.024, cy_s, cz_s]], 0.032, 0.032, uv_pipe, n_sides=6)

    # 3. Bleached ALLIGATOR-GAR JAWBONE bolted along the rear -Z spine (y = +0.27 .. +0.65, z = -0.024 .. -0.068) with sharp gar teeth!
    jaw_ys = np.linspace(0.27, 0.65, 14)
    jaw_pts = [[0.0, y, -0.022 - 0.036 * math.sin(math.pi * (y - 0.27) / 0.38)] for y in jaw_ys]
    sweep_curve(m, jaw_pts, [0.014 + 0.008 * math.sin(math.pi * i / 13.0) for i in range(14)], 0.012, uv_jawbone, n_sides=10)
    for y_gt in np.linspace(0.31, 0.61, 9):
        zg = -0.022 - 0.036 * math.sin(math.pi * (y_gt - 0.27) / 0.38)
        sweep_curve(m, [[0.0, y_gt, zg - 0.008], [0.0, y_gt + 0.005, zg - 0.034]], [0.0055, 0.0010], [0.0045, 0.0010], uv_jawbone, n_sides=6)
    # Iron U-bolts clamping jawbone & sawblade bracket
    for yb in (0.37, 0.50):
        sweep_curve(m, [[0.0, yb, -0.048], [0.0, yb, +0.028]], 0.007, 0.024, uv_pipe, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_frog_thunderdome_sawclub',
        'label': 'Frogman Thunderdome Sawblade & Jawbone Club',
        'hand': 'R',
        'kind': 'mace',
        'glb': 'pieces/props/msh_frog_thunderdome_sawclub.glb',
        'grip': 'fist',
        'people': 'frogmen',
        'culture_label': 'Frogmen',
        'subset': 'Fen & Thunderdome Arms',
        'src': 'build_cultural_arms_wave_b.py',
        'support': [0.0, -0.10, 0.0, 0.0, 0.32, 0.0],
        'blade': [0.36, 0.70],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 1C. msh_frog_lilypad_shield (frogmen, L, shield, 0.84 m x 0.80 m)
def build_frog_lilypad_shield():
    atlas = PbrAtlas512()
    # Giant-snapping-turtle carapace & Victoria-lilypad-ribbed round shield with V-notch!
    atlas.set_hero_base('leather.reptile.scute', tint=(0.38, 0.76, 0.42), contrast=1.24, rough_bias=-0.08, repeat_y=2.4, repeat_x=1.4)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 10)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)

    bronze = (198, 162, 74, 246)
    vein_hi = (138, 214, 112, 225)
    dark_scute = (24, 52, 30, 220)
    cx, cy = 128, 256
    # Radiating Victoria-lilypad venation & hexagonal snapping-turtle carapace scute rings!
    for k in range(14):
        a = 2.0 * math.pi * k / 14.0
        if abs(a - 0.28 * math.pi) < 0.16:
            continue
        hd.line([(cx, cy), (cx + 114 * math.cos(a), cy + 228 * math.sin(a))], fill=vein_hi, width=5)
        hd.line([(cx, cy), (cx + 114 * math.cos(a), cy + 228 * math.sin(a))], fill=bronze, width=2)
    for r_sc in (42, 78):
        pts_hex = [(cx + r_sc * math.cos(k * math.pi / 3.0), cy + 2 * r_sc * math.sin(k * math.pi / 3.0)) for k in range(7)]
        hd.line(pts_hex, fill=dark_scute, width=6)
        hd.line(pts_hex, fill=bronze, width=2)
        md.line(pts_hex, fill=190, width=2)
    hd.ellipse([cx - 118, cy - 236, cx + 118, cy + 236], outline=bronze, width=9)
    md.ellipse([cx - 118, cy - 236, cx + 118, cy + 236], outline=230, width=9)
    atlas.overlay_hero_art(hero_im, rough_val=0.46, bump_strength=3.5, met_pil=met_im)

    uv_reed_back = atlas.set_slot(0, 'straw.reed.plaited', tint=(0.64, 0.70, 0.42), contrast=1.2)
    uv_bronze = atlas.set_slot(1, 'metal.bronze.leafscale', tint=(0.94, 0.96, 0.72), metallic=0.88, rough_bias=-0.24)
    uv_carapace = atlas.set_slot(2, 'armor.osteoderm.scute', tint=(0.42, 0.62, 0.38), contrast=1.22, rough_bias=-0.12)
    uv_amber = atlas.set_slot(3, 'cloth.silk.beadcone', tint=(1.18, 0.84, 0.28), contrast=1.2, rough_bias=-0.28)

    m = SculptMesh()
    notch_ang = 0.28 * math.pi  # Crisp lilypad V-notch in upper-right rim!

    def lilypad_outline(ang, hw, hh):
        # Smooth angular difference from notch_ang
        da = abs((ang - notch_ang + math.pi) % (2.0 * math.pi) - math.pi)
        v_cut = 1.0 - 0.38 * max(0.0, 1.0 - da / 0.22) ** 1.35
        lobe = 1.0 + 0.016 * math.cos(12.0 * ang)
        return hw * math.cos(ang) * v_cut * lobe, hh * math.sin(ang) * v_cut * lobe

    def carapace_boss_fn(z, y):
        r = math.sqrt((z / 0.40) ** 2 + (y / 0.42) ** 2)
        # Triple-keeled snapping-turtle carapace ridges + central spine boss!
        keels = 0.010 * (
            math.exp(-((z / 0.032) ** 2)) +
            0.65 * math.exp(-(((z - 0.14) / 0.028) ** 2)) +
            0.65 * math.exp(-(((z + 0.14) / 0.028) ** 2))
        ) * max(0.0, 1.0 - 0.75 * r * r)
        dome = 0.026 * max(0.0, 1.0 - r * r) ** 0.80
        return dome + keels

    bnd, eval_s = add_sculpted_shield_board(
        m, lilypad_outline, height=0.84, width=0.80, thickness=0.018,
        camber_z=0.034, camber_y=0.032, boss_fn=carapace_boss_fn,
        uv_front=PbrAtlas512.UV_HERO, uv_back=uv_reed_back, uv_rim=uv_bronze, n_ang=72, n_rad=7
    )
    add_shield_rear_grip(m, uv_bronze, uv_reed_back, grip_span=0.11)

    # Patinated bronze outer rim tube following the V-notched lilypad perimeter!
    rim_pts = []
    for k in range(73):
        zc, yc = bnd[k % 72] * 0.985
        rim_pts.append([0.5 * (eval_s(zc, yc, True) + eval_s(zc, yc, False)) - 0.002, yc, zc])
    sweep_curve(m, rim_pts, 0.011, 0.012, uv_bronze, n_sides=8, cap0=False, cap1=False)

    # 3D raised lilypad radial ribs & central snapping-turtle osteoderm umbo with amber frog-eye jewel!
    xf0 = eval_s(0.0, 0.0, True)
    sweep_curve(m, [[xf0 + 0.006, 0.0, 0.0], [xf0 - 0.016, 0.0, 0.0]], [0.088, 0.058], [0.076, 0.050], uv_carapace, n_sides=8)
    sweep_curve(m, [[xf0 - 0.012, 0.0, 0.0], [xf0 - 0.026, 0.0, 0.0]], [0.030, 0.016], [0.030, 0.016], uv_amber, n_sides=14)
    for k in range(10):
        a = 2.0 * math.pi * k / 10.0
        if abs((a - notch_ang + math.pi) % (2.0 * math.pi) - math.pi) < 0.28:
            continue
        dy, dz = math.sin(a), math.cos(a)
        r_pts = [[eval_s(r_f * 0.35 * dz, r_f * 0.37 * dy, True) - 0.004, r_f * 0.37 * dy, r_f * 0.35 * dz] for r_f in (0.20, 0.55, 0.88)]
        sweep_curve(m, r_pts, [0.009, 0.007, 0.004], [0.006, 0.005, 0.003], uv_bronze, n_sides=8)

    m.transform(rot_x(180))
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_frog_lilypad_shield',
        'label': 'Frogman Carapace & Lilypad Notched Shield',
        'hand': 'L',
        'kind': 'shield',
        'glb': 'pieces/props/msh_frog_lilypad_shield.glb',
        'grip': 'fist',
        'people': 'frogmen',
        'culture_label': 'Frogmen',
        'subset': 'Fen & Thunderdome Arms',
        'src': 'build_cultural_arms_wave_b.py',
        'low_turn': 90,
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 2. KIMR (`kimr` / "Kimr" / "Labyrinth Canyon Arms")
# ==============================================================================

def paint_labyrinth_meander(draw, x0, y0, x1, y1, kaolin=(242, 236, 222, 246), ochre=(188, 56, 32, 242),
                            charcoal=(26, 24, 24, 245), turq=(56, 196, 188, 245)):
    """Paint bold Southwestern/Minoan rectilinear Labyrinth meanders in kaolin, red ochre, charcoal & Ancient turquoise."""
    cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
    hw, hh = (x1 - x0) // 2, (y1 - y0) // 2
    for idx, frac in enumerate((0.95, 0.78, 0.61, 0.44, 0.27)):
        rx, ry = int(hw * frac), int(hh * frac)
        col = (kaolin, ochre, charcoal, turq, kaolin)[idx]
        draw.rectangle([cx - rx, cy - ry, cx + rx, cy + ry], outline=col, width=6)
        # Labyrinth entry gates alternating top/bottom/left/right + cross-walls
        if idx % 2 == 0:
            draw.line([(cx, cy - ry), (cx, cy - int(ry * 0.72))], fill=kaolin, width=5)
        else:
            draw.line([(cx - rx, cy), (cx - int(rx * 0.72), cy)], fill=ochre, width=5)


# 2A. msh_kimr_aurochs_labrys (kimr, R, axe, 0.94 m)
def build_kimr_aurochs_labrys():
    atlas = PbrAtlas512()
    # Burnished Boss's-copper/bronze double-axe hero canvas engraved with kaolin-and-ochre Labyrinth meanders!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.12, 0.82, 0.50), contrast=1.20, metallic=0.88,
                        rough_bias=-0.26, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 232)
    rgh_im = Image.new('L', (256, 512), 72)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    rd = ImageDraw.Draw(rgh_im)

    # Honed bright bronze cutting edges on left & right; inlaid kaolin/ochre/turquoise Labyrinth meanders in central cheek!
    hd.rectangle([0, 0, 42, 512], fill=(244, 206, 122, 220))
    hd.rectangle([214, 0, 256, 512], fill=(244, 206, 122, 220))
    paint_labyrinth_meander(hd, 54, 70, 202, 442)
    md.rectangle([54, 70, 202, 442], fill=45)
    rd.rectangle([54, 70, 202, 442], fill=145)
    atlas.overlay_hero_art(hero_im, bump_strength=3.2, met_pil=met_im, rough_pil=rgh_im)

    uv_haft = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.62, 0.42, 0.26), contrast=1.18)
    uv_ivory = atlas.set_slot(1, 'plaster.ganch.carved', tint=(0.96, 0.92, 0.82), contrast=0.85, rough_bias=-0.16)
    uv_horn = atlas.set_slot(2, 'armor.lamellar.horn', tint=(0.36, 0.30, 0.24), contrast=1.22, rough_bias=-0.20)
    uv_turq = atlas.set_slot(3, 'kimr/turquoise-spondylus-mosaic', tint=(0.85, 1.08, 1.05), contrast=1.2, rough_bias=-0.28)
    uv_weave = atlas.set_slot(4, 'kimr/madder-labyrinth-weave', tint=(1.05, 0.96, 0.90), contrast=1.2)
    uv_copper = atlas.set_slot(5, 'dalab/cahokia-copper-repousse', tint=(1.12, 0.80, 0.54), metallic=0.88, rough_bias=-0.24)

    m = SculptMesh()
    # 0.94 m Kimr Aurochs-Crowned Bronze Labrys War-Axe: y = -0.16 (tusker-ivory pommel) to y = +0.78 (Aurochs horn tips)!
    # 1. Ash & tusker-ivory haft (-0.16 .. +0.66) wrapped with madder-labyrinth weave & rawhide sinew!
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.16, -0.13, -0.095)], [0.012, 0.026, 0.019], [0.012, 0.024, 0.018], uv_ivory, n_sides=12)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.095, 0.65, 16)], 0.0175, 0.0155, uv_haft, n_sides=12)
    for y0, y1 in ((-0.07, 0.10), (0.28, 0.42)):
        sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(y0, y1, 6)], 0.0192, 0.0172, uv_weave, n_sides=14)

    # 2. Symmetrical Minoan/Anatolian DOUBLE-BITTED BRONZE LABRYS WINGS (y = +0.44 .. +0.69, flaring to z = +-0.158)!
    for sgn in (-1.0, 1.0):
        zs_w = np.linspace(0.014, 0.158, 16)
        sp_w, ed_w, th_w = [], [], []
        for z in zs_w:
            u = min(1.0, max(0.0, (z - 0.014) / 0.144))
            # Classic flared crescent labrys wing: narrow at bronze socket (0.044), flaring generously to 0.125 half-height at cutting arc!
            hy = 0.042 + 0.082 * (u ** 1.25)
            # Curved convex cutting edge bow at outer u > 0.82
            y_bow = 0.565
            sp_w.append((sgn * z, y_bow - hy))
            ed_w.append((sgn * z, y_bow + hy))
            th_w.append(0.024 * (1.0 - 0.84 * (u ** 1.15)) + 0.0016)
        add_blade_loft(m, sp_w, ed_w, th_w, PbrAtlas512.UV_HERO, fuller=0.16, diamond_sharp=0.35)

    # Central repousse copper-bronze socket sleeve & Ancient-turquoise First-Keeper brow medallion (y = +0.50 .. +0.66)
    sweep_curve(m, [[0.0, 0.50, 0.0], [0.0, 0.66, 0.0]], 0.026, 0.024, uv_copper, n_sides=12)
    for sx in (-1.0, 1.0):
        sweep_curve(m, [[sx * 0.020, 0.575, 0.0], [sx * 0.027, 0.575, 0.0]], [0.018, 0.012], [0.018, 0.012], uv_turq, n_sides=10)

    # 3. Sculpted frontal AUROCHS (*Awrog*) skull-crown & lyre-curved Aurochs horns crowning y = +0.65 .. +0.78!
    sweep_curve(m, [[0.0, 0.645, 0.0], [0.0, 0.685, 0.0], [0.0, 0.715, 0.0]],
                [0.028, 0.032, 0.016], [0.024, 0.026, 0.014], uv_ivory, n_sides=10)
    for sgn in (-1.0, 1.0):
        horn_pts = [
            [0.0, 0.688, sgn * 0.022],
            [0.0, 0.708, sgn * 0.064],
            [0.0, 0.746, sgn * 0.082],
            [0.0, 0.780, sgn * 0.062],
        ]
        sweep_curve(m, horn_pts, [0.015, 0.012, 0.008, 0.0022], [0.014, 0.011, 0.007, 0.0020], uv_horn, n_sides=10)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_kimr_aurochs_labrys',
        'label': 'Kimr Aurochs-Crowned Bronze Labrys Axe',
        'hand': 'R',
        'kind': 'axe',
        'glb': 'pieces/props/msh_kimr_aurochs_labrys.glb',
        'grip': 'fist',
        'people': 'kimr',
        'culture_label': 'Kimr',
        'subset': 'Labyrinth Canyon Arms',
        'src': 'build_cultural_arms_wave_b.py',
        'support': [0.0, -0.10, 0.0, 0.0, 0.40, 0.0],
        'blade': [0.44, 0.78],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 2B. msh_kimr_labyrinth_shield (kimr, L, shield, 0.94 m x 0.54 m)
def build_kimr_labyrinth_shield():
    atlas = PbrAtlas512()
    # Waisted oxhide & bronze shield painted in red ochre, kaolin white, charcoal black & Ancient-turquoise with Labyrinth!
    atlas.set_hero_base('armor.lamellar.rawhide', tint=(0.88, 0.72, 0.54), contrast=1.18, rough_bias=0.04, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)

    kaolin = (244, 238, 224, 248)
    ochre = (188, 54, 30, 244)
    charcoal = (24, 22, 22, 248)
    turq = (56, 202, 194, 248)
    # Stepped Hopi/Zuni/Kimr canyon fret borders top & bottom + bold central 5-circuit Labyrinth!
    hd.rounded_rectangle([14, 18, 242, 494], radius=54, outline=charcoal, width=10)
    hd.rounded_rectangle([24, 28, 232, 484], radius=46, outline=ochre, width=8)
    paint_labyrinth_meander(hd, 36, 126, 220, 386, kaolin=kaolin, ochre=ochre, charcoal=charcoal, turq=turq)
    # Ancient-turquoise & kaolin terrace steps at upper & lower lobes
    for yc_t, sgn_y in ((74, 1), (438, -1)):
        step_poly = [(68, yc_t + sgn_y * 28), (96, yc_t + sgn_y * 28), (96, yc_t + sgn_y * 8), (128, yc_t - sgn_y * 16),
                     (160, yc_t + sgn_y * 8), (160, yc_t + sgn_y * 28), (188, yc_t + sgn_y * 28)]
        hd.polygon(step_poly, fill=turq, outline=charcoal, width=4)
    atlas.overlay_hero_art(hero_im, met_val=0.02, rough_val=0.62, bump_strength=3.4)

    uv_hide_back = atlas.set_slot(0, 'leather.cuir_bouilli', tint=(0.72, 0.50, 0.34), contrast=1.2)
    uv_bronze = atlas.set_slot(1, 'dalab/cahokia-copper-repousse', tint=(1.12, 0.82, 0.54), metallic=0.88, rough_bias=-0.24)
    uv_skull = atlas.set_slot(2, 'plaster.ganch.carved', tint=(0.97, 0.94, 0.85), contrast=0.85, rough_bias=-0.16)
    uv_horn = atlas.set_slot(3, 'armor.lamellar.horn', tint=(0.28, 0.24, 0.20), contrast=1.25, rough_bias=-0.24)
    uv_turq = atlas.set_slot(4, 'kimr/turquoise-spondylus-mosaic', tint=(0.82, 1.12, 1.08), contrast=1.2, rough_bias=-0.30)
    uv_weave = atlas.set_slot(5, 'kimr/madder-labyrinth-weave', tint=(1.04, 0.96, 0.90), contrast=1.2)

    m = SculptMesh()

    # Minoan/Kimr waisted figure-of-eight oxhide & bronze war-shield (0.94 m x 0.54 m)
    def oxhide_waisted_outline(ang, hw, hh):
        ca, sa = math.cos(ang), math.sin(ang)
        # Superellipse lobes reaching full +-0.27 m (0.54 m width!) above & below a crisp 0.72x figure-8 waist at y=0!
        px = np.sign(ca) * (abs(ca) ** 0.68)
        waist = 0.72 + 0.36 * math.sin(math.pi * abs(sa)) - 0.14 * (abs(sa) ** 4)
        return hw * px * waist, hh * sa

    def labyrinth_boss_fn(z, y):
        spine = 0.010 * math.exp(-((z / 0.028) ** 2)) * (1.0 - 0.55 * (y / 0.47) ** 2)
        umbo = 0.016 * math.exp(-(((z / 0.12) ** 2 + (y / 0.14) ** 2)))
        return spine + umbo

    bnd, eval_s = add_sculpted_shield_board(
        m, oxhide_waisted_outline, height=0.94, width=0.54, thickness=0.019,
        camber_z=0.040, camber_y=0.016, boss_fn=labyrinth_boss_fn,
        uv_front=PbrAtlas512.UV_HERO, uv_back=uv_hide_back, uv_rim=uv_bronze, n_ang=64, n_rad=7
    )
    add_shield_rear_grip(m, uv_bronze, uv_weave, grip_span=0.115)

    # 3D SCULPTED FRONTAL AUROCHS HEAD (bucranium skull + bronze brow + Ancient-turquoise star) & RAISED LYRE HORNS!
    xf0 = eval_s(0.0, 0.0, True)
    # Elongated triangular Aurochs skull bridge (from forehead y=+0.085 down to muzzle y=-0.105)
    skull_pts = [
        [xf0 - 0.014, +0.085, 0.0],
        [xf0 - 0.028, +0.042, 0.0],
        [xf0 - 0.024, -0.025, 0.0],
        [xf0 - 0.016, -0.105, 0.0],
    ]
    sweep_curve(m, skull_pts, [0.056, 0.064, 0.038, 0.022], [0.018, 0.026, 0.020, 0.012], uv_skull, n_sides=10)
    # Ancient-turquoise diamond brow-stone of the First Keepers set between the Aurochs horns!
    sweep_curve(m, [[xf0 - 0.024, 0.046, 0.0], [xf0 - 0.038, 0.046, 0.0]], [0.024, 0.014], [0.024, 0.014], uv_turq, n_sides=8)
    # Sweeping 3D raised curved Aurochs horns (Hawrog kingship!) arching out & up across the upper shield!
    for sgn in (-1.0, 1.0):
        h_pts = [
            [xf0 - 0.022, +0.068, sgn * 0.042],
            [xf0 - 0.026, +0.088, sgn * 0.118],
            [xf0 - 0.032, +0.165, sgn * 0.158],
            [xf0 - 0.038, +0.255, sgn * 0.126],
            [xf0 - 0.042, +0.295, sgn * 0.088],
        ]
        sweep_curve(m, h_pts, [0.024, 0.020, 0.015, 0.010, 0.003], [0.020, 0.017, 0.013, 0.009, 0.003], uv_horn, n_sides=12)
        # Bronze horn-base ferrule collar
        sweep_curve(m, [h_pts[0], h_pts[1]], [0.026, 0.022], [0.022, 0.019], uv_bronze, n_sides=12)

    # 12 hammered copper-bronze oxhide perimeter studs
    for k_idx in range(0, 64, 6):
        zc, yc = bnd[k_idx] * 0.89
        xf = eval_s(zc, yc, True)
        sweep_curve(m, [[xf + 0.003, yc, zc], [xf - 0.009, yc, zc]], [0.012, 0.007], [0.012, 0.007], uv_bronze, n_sides=8)

    m.transform(rot_x(180))
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_kimr_labyrinth_shield',
        'label': 'Kimr Aurochs-Horn Labyrinth Oxhide Shield',
        'hand': 'L',
        'kind': 'shield',
        'glb': 'pieces/props/msh_kimr_labyrinth_shield.glb',
        'grip': 'fist',
        'people': 'kimr',
        'culture_label': 'Kimr',
        'subset': 'Labyrinth Canyon Arms',
        'src': 'build_cultural_arms_wave_b.py',
        'low_turn': 90,
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 3. FELLGANGS (`fellgangs` / "Fellgangs" / "Blakhed Rift Arms")
# ==============================================================================

# 3A. msh_fell_lochaber_axe (fellgangs, R, spear, 1.96 m)
def build_fell_lochaber_axe():
    atlas = PbrAtlas512()
    # Cold-forged copper-bronze & bog-iron Lochaber cleaver blade with dark hammer-scale flat & copper-riveted edge!
    atlas.set_hero_base('armor.lamellar.iron', tint=(0.66, 0.68, 0.74), contrast=1.25, metallic=0.86,
                        rough_bias=-0.16, repeat_y=2.4, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 232)
    rgh_im = Image.new('L', (256, 512), 78)
    hd = ImageDraw.Draw(hero_im)
    rd = ImageDraw.Draw(rgh_im)

    copper_brz = (206, 128, 72, 240)
    verdigris = (68, 158, 132, 210)
    bright_edge = (224, 232, 240, 230)
    # Forged copper-bronze spine reinforcement strip (left) + bright honed bog-iron cutting bevel (right)!
    hd.rectangle([0, 0, 74, 512], fill=copper_brz)
    hd.line([(74, 0), (74, 512)], fill=verdigris, width=5)
    hd.rectangle([188, 0, 256, 512], fill=bright_edge)
    rd.rectangle([188, 0, 256, 512], fill=48)
    for yk in range(44, 476, 48):
        hd.ellipse([30, yk - 7, 46, yk + 7], fill=(52, 48, 46, 250), outline=bright_edge, width=2)
    atlas.overlay_hero_art(hero_im, bump_strength=3.0, met_pil=met_im, rough_pil=rgh_im)

    uv_ash = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.54, 0.44, 0.34), contrast=1.2)
    uv_plaid = atlas.set_slot(1, 'fellgang/roadsign-plaid-salvage', tint=(1.02, 0.98, 0.94), contrast=1.2)
    uv_copper = atlas.set_slot(2, 'dalab/cahokia-copper-repousse', tint=(1.10, 0.76, 0.50), metallic=0.88, rough_bias=-0.22)
    uv_verdigris = atlas.set_slot(3, 'metal.bronze.leafscale', tint=(0.66, 1.00, 0.84), metallic=0.80, rough_bias=-0.14)
    uv_slate = atlas.set_slot(4, 'stone.obsidian.pancake_flaked', tint=(0.56, 0.60, 0.66), contrast=1.2, rough_bias=-0.05)

    m = SculptMesh()
    # 1.96 m Blakhed Stairman's Lochaber Pole-Axe: y = -0.68 (bog-iron crag spike) to y = +1.28 (upswept Lochaber cleaver point)!
    # 1. Bog-iron crag-spike ferrule (-0.68 .. -0.50) + slate-riveted ash pole (-0.50 .. +1.08) + Fellgang plaid grip!
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.68, -0.60, -0.54, -0.50)],
                [0.003, 0.016, 0.022, 0.018], [0.003, 0.016, 0.022, 0.018], uv_copper, n_sides=8)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.50, 1.08, 20)], 0.0170, 0.0165, uv_ash, n_sides=10)
    for y0, y1 in ((-0.09, 0.14), (0.34, 0.54)):
        sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(y0, y1, 6)], 0.0188, 0.0182, uv_plaid, n_sides=12)
    # Iron/slate cheek langets & copper rivet collars reinforcing upper shaft (y = 0.62 .. 1.08)
    sweep_curve(m, [[0.0, 0.62, 0.0], [0.0, 1.08, 0.0]], 0.0195, 0.0185, uv_slate, n_sides=8)

    # 2. Iconic Scottish/Blakhed LOCHABER POLE-AXE CLEAVER BLADE on +Z (y = +0.68 .. +1.28, sweeping forward to +Z = +0.132)!
    ys_l = np.linspace(0.68, 1.28, 28)
    sp_l, ed_l, th_l = [], [], []
    for y in ys_l:
        u = min(1.0, max(0.0, (y - 0.68) / 0.60))
        # Spine hugs just clear of shaft (+0.024) along lower 2/3, then sweeps into an upswept Lochaber horn-point at u->1!
        z_sp = 0.024 + 0.036 * max(0.0, (u - 0.62) / 0.38) ** 1.6
        # Broad convex Lochaber belly surging out to +Z = +0.132!
        belly = 0.088 + 0.044 * math.sin(math.pi * (u ** 0.78))
        if u > 0.84:
            kt = (u - 0.84) / 0.16
            belly *= max(0.03, (1.0 - kt ** 1.35))
        if u < 0.08:
            belly *= (0.35 + 0.65 * (u / 0.08))
        sp_l.append((z_sp, y))
        ed_l.append((z_sp + belly, y))
        th_l.append(0.013 * (1.0 - 0.55 * u) + 0.0018)
    add_blade_loft(m, sp_l, ed_l, th_l, PbrAtlas512.UV_HERO, fuller=0.22, diamond_sharp=0.08, uv_follow_station=True)

    # Twin heavy cold-forged copper-bronze socket-eyes welding the Lochaber blade to the shaft at y = 0.74 & y = 1.02!
    for ys_eye in (0.74, 1.02):
        sweep_curve(m, [[0.0, ys_eye, -0.016], [0.0, ys_eye, +0.048]], [0.026, 0.022], [0.023, 0.018], uv_copper, n_sides=10)

    # 3. Rear (-Z) Blakhed CRAG-CLIMBING & SHIELD-HOOKING FLUKE (curving out from y = 1.04 to z = -0.098 and hooking down to y = 0.945)!
    hk_pts = [
        [0.0, 1.040, -0.010],
        [0.0, 1.055, -0.056],
        [0.0, 1.025, -0.094],
        [0.0, 0.975, -0.098],
        [0.0, 0.942, -0.076],
    ]
    sweep_curve(m, hk_pts, [0.018, 0.015, 0.012, 0.008, 0.0025], [0.012, 0.010, 0.008, 0.006, 0.0020], uv_verdigris, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_fell_lochaber_axe',
        'label': 'Fellgang Copper-Bronze Lochaber Pole-Axe',
        'hand': 'R',
        'kind': 'spear',
        'glb': 'pieces/props/msh_fell_lochaber_axe.glb',
        'grip': 'fist',
        'people': 'fellgangs',
        'culture_label': 'Fellgangs',
        'subset': 'Blakhed Rift Arms',
        'src': 'build_cultural_arms_wave_b.py',
        'support': [0.0, 0.25, 0.0, 0.0, 0.64, 0.0],
        'blade': [0.68, 1.28],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 3B. msh_fell_slate_targe (fellgangs, L, shield, 0.78 m x 0.78 m)
def build_fell_slate_targe():
    atlas = PbrAtlas512()
    # Heavy riveted bog-oak & verdigris-copper highland targe studded with concentric brass bosses & central iron spike!
    atlas.set_hero_base('wood.totem.adzed.b', tint=(0.38, 0.34, 0.30), contrast=1.25, rough_bias=-0.04, repeat_y=2.2, repeat_x=1.2)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 16)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)

    verdigris = (74, 166, 138, 240)
    copper = (196, 118, 66, 245)
    brass = (232, 192, 82, 250)
    slate = (48, 54, 62, 230)
    cx, cy = 128, 256

    def uv_elli(r_px):
        return [cx - r_px, cy - 2 * r_px, cx + r_px, cy + 2 * r_px]

    # Radial Highland targe slate/verdigris-copper pie-plates & brass nail rings!
    hd.ellipse(uv_elli(120), outline=verdigris, width=12)
    md.ellipse(uv_elli(120), outline=215, width=12)
    hd.ellipse(uv_elli(88), outline=copper, width=7)
    md.ellipse(uv_elli(88), outline=230, width=7)
    hd.ellipse(uv_elli(52), outline=brass, width=6)
    md.ellipse(uv_elli(52), outline=240, width=6)
    for k in range(8):
        a = 2.0 * math.pi * k / 8.0
        p0 = (cx + 42 * math.cos(a), cy + 84 * math.sin(a))
        p1 = (cx + 116 * math.cos(a), cy + 232 * math.sin(a))
        hd.line([p0, p1], fill=verdigris if k % 2 == 0 else slate, width=7)
        md.line([p0, p1], fill=205, width=7)
    hd.ellipse(uv_elli(36), fill=brass, outline=copper, width=4)
    md.ellipse(uv_elli(36), fill=242)
    atlas.overlay_hero_art(hero_im, rough_val=0.44, bump_strength=3.6, met_pil=met_im)

    uv_bogoak = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.36, 0.30, 0.24), contrast=1.2)
    uv_verdigris = atlas.set_slot(1, 'metal.bronze.leafscale', tint=(0.68, 1.04, 0.86), metallic=0.82, rough_bias=-0.16)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.18, 0.94, 0.48), metallic=0.92, rough_bias=-0.28)
    uv_iron = atlas.set_slot(3, 'metal.steel.hammered', tint=(0.76, 0.80, 0.86), metallic=0.92, rough_bias=-0.26)
    uv_plaid = atlas.set_slot(4, 'fellgang/roadsign-plaid-salvage', tint=(1.0, 0.96, 0.92), contrast=1.2)

    m = SculptMesh()

    def round_targe_outline(ang, hw, hh):
        return hw * math.cos(ang), hh * math.sin(ang)

    def targe_boss_fn(z, y):
        r = math.sqrt(z * z + y * y) / 0.39
        dome = 0.018 * max(0.0, 1.0 - r * r) ** 0.85
        umbo = 0.022 * math.exp(-((r / 0.22) ** 2))
        return dome + umbo

    bnd, eval_s = add_sculpted_shield_board(
        m, round_targe_outline, height=0.78, width=0.78, thickness=0.020,
        camber_z=0.022, camber_y=0.022, boss_fn=targe_boss_fn,
        uv_front=PbrAtlas512.UV_HERO, uv_back=uv_bogoak, uv_rim=uv_verdigris, n_ang=64, n_rad=7
    )
    add_shield_rear_grip(m, uv_bogoak, uv_plaid, grip_span=0.115)

    # Riveted verdigris-copper rim bezel + TWO concentric rings of 3D domed brass bosses (8 inner + 12 outer)!
    add_torus_ring(m, [-0.032, 0.0, 0.0], 0.386, 0.012, 0.013, uv_verdigris, axis='x', n_seg=48)
    for n_b, rad_b, r_boss in ((8, 0.165, 0.024), (12, 0.295, 0.020)):
        for k in range(n_b):
            a = 2.0 * math.pi * (k + (0.5 if n_b == 12 else 0.0)) / n_b
            zc, yc = rad_b * math.cos(a), rad_b * math.sin(a)
            xf = eval_s(zc, yc, True)
            sweep_curve(m, [[xf + 0.004, yc, zc], [xf - 0.012, yc, zc], [xf - 0.018, yc, zc]],
                        [r_boss, r_boss * 0.72, r_boss * 0.22], [r_boss, r_boss * 0.72, r_boss * 0.22], uv_brass, n_sides=12)

    # Central domed brass umbo + LETHAL FORGED BOG-IRON CENTRAL TARGE SPIKE protruding 11 cm out (-X)!
    xf0 = eval_s(0.0, 0.0, True)
    sweep_curve(m, [[xf0 + 0.008, 0.0, 0.0], [xf0 - 0.018, 0.0, 0.0], [xf0 - 0.032, 0.0, 0.0]],
                [0.082, 0.056, 0.024], [0.082, 0.056, 0.024], uv_brass, n_sides=18)
    sweep_curve(m, [[xf0 - 0.026, 0.0, 0.0], [xf0 - 0.075, 0.0, 0.0], [xf0 - 0.138, 0.0, 0.0]],
                [0.020, 0.011, 0.002], [0.020, 0.011, 0.002], uv_iron, n_sides=8)

    m.transform(rot_x(180))
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_fell_slate_targe',
        'label': 'Fellgang Verdigris-Copper & Slate Spiked Targe',
        'hand': 'L',
        'kind': 'shield',
        'glb': 'pieces/props/msh_fell_slate_targe.glb',
        'grip': 'fist',
        'people': 'fellgangs',
        'culture_label': 'Fellgangs',
        'subset': 'Blakhed Rift Arms',
        'src': 'build_cultural_arms_wave_b.py',
        'low_turn': 90,
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 4. YUSAR & SHUMAR (`yusar` / "Yusar & Shumar" / "Carcosa & Shumari Arms")
# ==============================================================================

# 4A. msh_yusar_shumar_notched_blade (yusar, R, sword, 1.00 m — LORE.md §6.23 Šumaru-kattu!)
def build_yusar_shumar_notched_blade():
    atlas = PbrAtlas512()
    # Dark basalt-grey plateau steel blade with crimson-lacquer Sword-Caste (-šu) spine bars & gold Šumaru-kattu blade-and-hook glyphs!
    atlas.set_hero_base('metal.steel.hammered', tint=(0.36, 0.39, 0.44), contrast=1.24, metallic=0.88,
                        rough_bias=-0.24, rough_scale=0.62, repeat_y=2.4, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 232)
    rgh_im = Image.new('L', (256, 512), 68)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    rd = ImageDraw.Draw(rgh_im)

    crimson = (196, 26, 32, 250)
    gold = (238, 196, 84, 250)
    bright_edge = (224, 232, 242, 215)
    # Crimson-urushi caste-bar spine stripe (s=0 -> left) + keen silver cutting bevel (s=1 -> right)
    hd.rectangle([0, 32, 48, 496], fill=crimson)
    md.rectangle([0, 32, 48, 496], fill=35)
    rd.rectangle([0, 32, 48, 496], fill=42)
    hd.rectangle([194, 12, 256, 504], fill=bright_edge)
    # Invented Šumaru-kattu katakana/Daedric blade-stems & gold breath-thorns (ḫa-ṭōnu) down the fuller!
    for yk in range(64, 464, 48):
        hd.line([(92, yk), (144, yk), (118, yk + 30)], fill=gold, width=4)
        hd.line([(134, yk + 12), (158, yk + 4)], fill=gold, width=3)  # gold breath-thorn
        hd.line([(68, yk + 22), (96, yk + 22)], fill=crimson, width=4)  # crimson caste-bar
    atlas.overlay_hero_art(hero_im, bump_strength=2.8, met_pil=met_im, rough_pil=rgh_im)

    uv_crimson = atlas.set_slot(0, 'shumari/urushi-crimson-lamellar', tint=(1.08, 0.24, 0.24), contrast=1.18, rough_bias=-0.34)
    uv_bronze = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.14, 0.86, 0.46), metallic=0.92, rough_bias=-0.28)
    uv_tiraz = atlas.set_slot(2, 'shumari/sumaru-kattu-tiraz', tint=(1.04, 0.98, 0.92), contrast=1.2)
    uv_darksteel = atlas.set_slot(3, 'andaru/obsidian-tachylite-scale', tint=(0.62, 0.66, 0.72), metallic=0.86, rough_bias=-0.22)

    m = SculptMesh()
    # 1.00 m Shumari Sword-Caste Notched Blade (Šumaru-kattu): y = -0.16 (caste-seal pommel) to y = +0.84 (katakana-beveled kissaki)!
    # 1. Dark basalt-grey steel blade (+0.075 .. +0.840) with SIX ARCHITECTURAL STEPPED SWORD-CASTE SPINE NOTCHES along -Z!
    ys_b = []
    sp_yz, ed_yz, th_b = [], [], []
    # Build crisp dense stations so the 5 stepped sawtooth notches on the -Z spine read razor-sharp in silhouette!
    notch_ys = (0.17, 0.27, 0.37, 0.47, 0.57)
    y_samples = sorted(set(list(np.linspace(0.075, 0.840, 34)) +
                           [ny - 0.018 for ny in notch_ys] +
                           [ny - 0.002 for ny in notch_ys] +
                           [ny + 0.002 for ny in notch_ys] +
                           [ny + 0.022 for ny in notch_ys]))
    for y in y_samples:
        t = min(1.0, max(0.0, (y - 0.075) / 0.765))
        # Subtle predatory forward/katana poise
        z_ed = 0.024 * (1.0 - 0.12 * t)
        z_sp = -0.022 * (1.0 - 0.10 * t)
        # Stepped Sword-Caste sawtooth cutbacks on -Z spine!
        for ny in notch_ys:
            if ny - 0.016 <= y <= ny + 0.020:
                if y <= ny:
                    # Sharp horizontal step inward from z_sp (-0.021) to -0.006, or flaring outward to -0.034 hook!
                    # Flare OUTWARD to -0.036 at ny-0.002, then step sharply INWARD to -0.015 at ny+0.002!
                    frac = (y - (ny - 0.016)) / 0.016
                    z_sp -= 0.015 * frac
                else:
                    frac = 1.0 - (y - ny) / 0.020
                    z_sp += 0.006 * frac
        if t > 0.85:
            kt = (t - 0.85) / 0.15
            # Angular katakana/tanto geometric chisel kissaki point!
            z_ed = z_sp + (z_ed - z_sp) * max(0.03, (1.0 - kt ** 1.15))
        sp_yz.append((z_sp, y))
        ed_yz.append((z_ed, y))
        th_b.append(0.010 * (1.0 - 0.42 * t) + 0.0016)
    add_blade_loft(m, sp_yz, ed_yz, th_b, PbrAtlas512.UV_HERO, fuller=0.26, diamond_sharp=0.06, uv_follow_station=True)

    # 3D inlaid crimson-urushi Sword-Caste (-šu) lacquer bars nestled inside all 5 spine steps!
    for ny in notch_ys:
        sweep_curve(m, [[0.0, ny - 0.014, -0.024], [0.0, ny + 0.008, -0.018]],
                    [0.0075, 0.0055], [0.0062, 0.0052], uv_crimson, n_sides=8)

    # 2. Burnished-bronze *BREATH-THORN* (*ḫa-ṭōnu*) crossguard: asymmetrical hooked Daedric/katakana thorn quillons!
    # Main guard block + forked forward/upward bronze breath-thorns at +Z and -Z!
    sweep_curve(m, [[0.0, 0.052, -0.026], [0.0, 0.076, +0.028]], 0.018, 0.015, uv_bronze, n_sides=10)
    for sgn, y_end, z_end in ((1.0, 0.112, 0.088), (-1.0, 0.098, -0.084), (1.0, 0.038, 0.064)):
        thorn_pts = [[0.0, 0.062, sgn * 0.016], [0.0, 0.068, sgn * 0.052], [0.0, y_end, z_end]]
        sweep_curve(m, thorn_pts, [0.012, 0.0085, 0.0022], [0.009, 0.0065, 0.0018], uv_bronze, n_sides=8)

    # 3. Two-handed Mamluk/Japanese *Šumaru-kattu* tiraz & crimson-lacquer grip (-0.115 .. +0.052) + stepped bronze caste-seal pommel (-0.160)!
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.115, 0.052, 12)], 0.0172, 0.0132, uv_tiraz,
                n_sides=12, flute_amp=0.05, flute_freq=8)
    for yr in (-0.095, -0.035, 0.025):
        sweep_curve(m, [[0.0, yr - 0.006, 0.0], [0.0, yr + 0.006, 0.0]], 0.0188, 0.0145, uv_crimson, n_sides=12)
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.160, -0.142, -0.125, -0.112)],
                [0.008, 0.026, 0.024, 0.018], [0.006, 0.018, 0.017, 0.014], uv_bronze, n_sides=8)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_yusar_shumar_notched_blade',
        'label': 'Shumari Sword-Caste Crimson-Notched Blade',
        'hand': 'R',
        'kind': 'sword',
        'glb': 'pieces/props/msh_yusar_shumar_notched_blade.glb',
        'grip': 'fist',
        'people': 'yusar',
        'culture_label': 'Yusar & Shumar',
        'subset': 'Carcosa & Shumari Arms',
        'src': 'build_cultural_arms_wave_b.py',
        'support': [0.0, -0.10, 0.0, 0.0, -0.10, 0.0],
        'blade': [0.08, 0.84],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 4B. msh_yusar_carcosa_halberd (yusar, R, spear, 2.02 m, WITH Tassel_0 -> Tassel_0_tip!)
def build_yusar_carcosa_halberd():
    atlas = PbrAtlas512()
    # Carcosan mirror-black obsidian & pale-electrum-gold crescent glaive halberd engraved with the Yellow Sign!
    atlas.set_hero_base('stone.obsidian.pancake_flaked', tint=(0.26, 0.27, 0.32), contrast=1.22, metallic=0.25,
                        rough_bias=-0.42, rough_scale=0.42, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 35)
    rgh_im = Image.new('L', (256, 512), 38)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)

    pale_gold = (244, 224, 134, 252)
    sulfur = (236, 206, 58, 240)
    # Pale-gold cutting edge bevel (right s=1) + sinuous triskelion-like Carcosan Yellow Sign spiral inlaid in black obsidian!
    hd.rectangle([196, 0, 256, 512], fill=pale_gold)
    md.rectangle([196, 0, 256, 512], fill=245)
    cx, cy = 112, 256
    for arm in range(3):
        a0 = 2.0 * math.pi * arm / 3.0
        pts = [(cx + (6 + 18 * t) * math.cos(a0 + 2.2 * t), cy + (8 + 32 * t) * math.sin(a0 + 2.2 * t))
               for t in np.linspace(0.0, 1.8, 28)]
        hd.line(pts, fill=pale_gold, width=5)
        md.line(pts, fill=242, width=5)
    hd.ellipse([cx - 12, cy - 12, cx + 12, cy + 12], fill=sulfur)
    atlas.overlay_hero_art(hero_im, bump_strength=3.2, met_pil=met_im, rough_pil=rgh_im)

    uv_ebon = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.24, 0.24, 0.28), contrast=1.15, rough_bias=-0.36)
    uv_palegold = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.24, 1.14, 0.68), metallic=0.94, rough_bias=-0.34)
    uv_conduit = atlas.set_slot(2, 'yusar/cyber-shibuya-conduit', tint=(1.05, 1.02, 0.92), contrast=1.2, metallic=0.55)
    uv_yellow_silk = atlas.set_slot(3, 'cloth.silk.golden_cable', tint=(1.18, 1.04, 0.34), contrast=1.20, rough_bias=-0.10)
    uv_obsidian = atlas.set_slot(4, 'stone.obsidian.pancake_flaked', tint=(0.24, 0.25, 0.30), contrast=1.2, rough_bias=-0.40)

    m = SculptMesh()
    # 2.02 m Carcosan Pale-Gold & Obsidian Crescent-Moon Glaive Halberd: y = -0.70 to y = +1.32!
    # 1. Pale-gold butt spire (-0.70 .. -0.52) + fluted ebon-lacquer & Yusar conduit shaft (-0.52 .. +0.86)
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.70, -0.62, -0.56, -0.52)],
                [0.003, 0.018, 0.022, 0.017], [0.003, 0.018, 0.022, 0.017], uv_palegold, n_sides=8)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.52, 0.86, 18)], 0.0162, 0.0162, uv_ebon,
                n_sides=12, flute_amp=0.05, flute_freq=6)
    for y0, y1 in ((-0.08, 0.14), (0.52, 0.72)):
        sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(y0, y1, 6)], 0.0180, 0.0180, uv_conduit, n_sides=12)
    sweep_curve(m, [[0.0, 0.80, 0.0], [0.0, 0.88, 0.0]], [0.025, 0.021], [0.023, 0.019], uv_palegold, n_sides=12)

    # 2. Central tall mirror-black obsidian & pale-gold glaive spear-blade (y = +0.86 .. +1.32)!
    ys_sp = np.linspace(0.86, 1.32, 22)
    sp_g, ed_g, th_g = [], [], []
    for y in ys_sp:
        u = min(1.0, max(0.0, (y - 0.86) / 0.46))
        hw = 0.032 * ((1.0 - u) ** 0.78) + 0.0012
        sp_g.append((-hw * 0.85, y))
        ed_g.append((+hw * 1.15, y))
        th_g.append(0.013 * (1.0 - 0.75 * u) + 0.0014)
    add_blade_loft(m, sp_g, ed_g, th_g, PbrAtlas512.UV_HERO, fuller=0.22, diamond_sharp=0.40)

    # 3. Forward (+Z) PALE-GOLD & OBSIDIAN CRESCENT-MOON HALBERD AXE-BLADE (y = +0.78 .. +1.18, arching to +Z = +0.142)!
    cres_a = np.linspace(-0.48 * math.pi, 0.48 * math.pi, 22)
    sp_c, ed_c, th_c = [], [], []
    for a in cres_a:
        u = abs(a) / (0.48 * math.pi)
        yc = 0.98 + 0.195 * math.sin(a)
        # Concave inner crescent faces shaft, razor-sharp convex pale-gold moon belly faces +Z (+0.142) with twin horn tips!
        zc_in = 0.034 + 0.052 * math.cos(a)
        w_c = 0.056 * (1.0 - 0.82 * (u ** 1.6)) + 0.003
        sp_c.append((zc_in, yc))
        ed_c.append((zc_in + w_c, yc))
        th_c.append(0.011 * (1.0 - 0.55 * u) + 0.0015)
    add_blade_loft(m, sp_c, ed_c, th_c, PbrAtlas512.UV_HERO, fuller=0.20, diamond_sharp=0.22, uv_follow_station=True)
    # Pale-gold collar struts anchoring crescent moon to halberd socket
    for ys_st in (0.89, 1.07):
        sweep_curve(m, [[0.0, ys_st, 0.0], [0.0, ys_st, 0.072]], [0.014, 0.010], [0.011, 0.008], uv_palegold, n_sides=8)

    # 4. Rear (-Z) inverted pale-gold Carcosan twin-horn crescent fluke (y = +0.86 .. +1.10, horns sweeping to -Z = -0.102)!
    for sgn_h in (-1.0, 1.0):
        flk = [[0.0, 0.98, 0.0], [0.0, 0.98 + sgn_h * 0.042, -0.058], [0.0, 0.98 + sgn_h * 0.115, -0.102]]
        sweep_curve(m, flk, [0.016, 0.012, 0.0025], [0.010, 0.008, 0.0020], uv_palegold, n_sides=8)

    # 5. Dynamic 3-node Tassel_0 -> Tassel_0_tip: tattered yellow-silk King-in-Yellow swallowtail pennant tassel!
    l1, l2 = 0.130, 0.235
    m_t1 = SculptMesh()
    sweep_curve(m_t1, [[0.0, 0.0, z] for z in np.linspace(-0.004, l1 + 0.004, 8)], 0.0062, 0.0062, uv_palegold, n_sides=8)
    add_torus_ring(m_t1, [0.0, 0.0, l1 * 0.62], 0.020, 0.0045, 0.0045, uv_palegold, axis='x', n_seg=18)

    m_t2 = SculptMesh()
    # Tattered forked yellow-silk pennant banner + trailing ribbons along +Z (0 .. l2=0.235)!
    sweep_curve(m_t2, [[0.0, -0.026, 0.004], [0.0, +0.026, 0.004]], 0.006, 0.006, uv_palegold, n_sides=8)
    for sgn_tail, tail_len in ((-1.0, l2), (1.0, l2 * 0.88), (0.0, l2 * 0.68)):
        zs_p = np.linspace(0.004, tail_len, 12)
        sp_p, ed_p, th_p = [], [], []
        for z in zs_p:
            u = min(1.0, max(0.0, (z - 0.004) / (tail_len - 0.004)))
            yc_p = sgn_tail * (0.014 + 0.016 * u) + 0.005 * math.sin(2.5 * math.pi * u)
            hy_p = (0.013 if sgn_tail != 0.0 else 0.008) * ((1.0 - u) ** 0.65) + 0.0015
            sp_p.append((z, yc_p - hy_p))
            ed_p.append((z, yc_p + hy_p))
            th_p.append(0.004)
        add_blade_loft(m_t2, sp_p, ed_p, th_p, uv_yellow_silk, fuller=0.05, diamond_sharp=0.20)

    P, N, UV, T = m.finalize()
    tassel_spec = {
        'translation': [0.006, 0.815, 0.026],
        'l1': l1,
        'l2': l2,
        'seg1': m_t1.finalize(),
        'seg2': m_t2.finalize(),
    }
    entry = {
        'id': 'msh_yusar_carcosa_halberd',
        'label': 'Carcosan Pale-Gold & Obsidian Crescent Halberd',
        'hand': 'R',
        'kind': 'spear',
        'glb': 'pieces/props/msh_yusar_carcosa_halberd.glb',
        'grip': 'fist',
        'people': 'yusar',
        'culture_label': 'Yusar & Shumar',
        'subset': 'Carcosa & Shumari Arms',
        'src': 'build_cultural_arms_wave_b.py',
        'support': [0.0, 0.25, 0.0, 0.0, 0.72, 0.0],
        'blade': [0.78, 1.32],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel_spec


# 4C. msh_yusar_pallid_aegis (yusar, L, shield, 0.92 m x 0.50 m)
def build_yusar_pallid_aegis():
    atlas = PbrAtlas512()
    # Fluted obsidian-and-pale-gold Carcosan tower buckler bearing a serene sculpted ivory Pallid Mask & twin crescents!
    atlas.set_hero_base('stone.obsidian.pancake_flaked', tint=(0.22, 0.23, 0.28), contrast=1.20, metallic=0.18,
                        rough_bias=-0.44, rough_scale=0.40, repeat_y=2.4, repeat_x=1.2)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 24)
    rgh_im = Image.new('L', (256, 512), 36)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)

    pale_gold = (242, 222, 132, 250)
    ivory = (246, 242, 228, 252)
    # Fluted vertical pale-gold organ-ribs + gothic Carcosan cusped arch frame + twin crescents!
    for x_fl in range(36, 228, 26):
        hd.line([(x_fl, 42), (x_fl, 470)], fill=(168, 152, 86, 155), width=3)
        md.line([(x_fl, 42), (x_fl, 470)], fill=185, width=3)
    hd.rounded_rectangle([14, 18, 242, 494], radius=48, outline=pale_gold, width=9)
    md.rounded_rectangle([14, 18, 242, 494], radius=48, outline=242, width=9)
    # Twin opposing pale-gold crescents crowning & cradling the central Pallid Mask!
    for cy_c, start_a, end_a in ((118, 200, 340), (394, 20, 160)):
        hd.arc([58, cy_c - 44, 198, cy_c + 44], start=start_a, end=end_a, fill=pale_gold, width=10)
        md.arc([58, cy_c - 44, 198, cy_c + 44], start=start_a, end=end_a, fill=245, width=10)
    hd.ellipse([68, 182, 188, 330], fill=ivory, outline=pale_gold, width=5)
    md.ellipse([68, 182, 188, 330], outline=245, width=5)
    atlas.overlay_hero_art(hero_im, bump_strength=3.4, met_pil=met_im, rough_pil=rgh_im)

    uv_ebon_back = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.24, 0.24, 0.28), contrast=1.15, rough_bias=-0.34)
    uv_palegold = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.24, 1.14, 0.68), metallic=0.94, rough_bias=-0.34)
    uv_ivory = atlas.set_slot(2, 'ceramic.mask.porcelain', tint=(0.98, 0.96, 0.90), contrast=0.82, rough_bias=-0.42)
    uv_yellow = atlas.set_slot(3, 'cloth.silk.golden_cable', tint=(1.16, 1.02, 0.36), contrast=1.2)

    m = SculptMesh()

    # Cusped-arch Carcosan tower buckler (0.92 m x 0.50 m)
    def carcosa_tower_outline(ang, hw, hh):
        ca, sa = math.cos(ang), math.sin(ang)
        px = np.sign(ca) * (abs(ca) ** 0.66)
        py = np.sign(sa) * (abs(sa) ** 0.72)
        taper = 1.0 - 0.14 * (sa ** 4)
        return hw * px * taper, hh * py

    def pallid_boss_fn(z, y):
        flutes = 0.005 * (math.cos(math.pi * z / 0.038) ** 2) * (1.0 - 0.6 * (y / 0.46) ** 2)
        mask_pad = 0.016 * math.exp(-(((z / 0.11) ** 2 + (y / 0.14) ** 2)))
        return flutes + mask_pad

    bnd, eval_s = add_sculpted_shield_board(
        m, carcosa_tower_outline, height=0.92, width=0.50, thickness=0.019,
        camber_z=0.038, camber_y=0.010, boss_fn=pallid_boss_fn,
        uv_front=PbrAtlas512.UV_HERO, uv_back=uv_ebon_back, uv_rim=uv_palegold, n_ang=64, n_rad=7
    )
    add_shield_rear_grip(m, uv_palegold, uv_yellow, grip_span=0.115)

    # Pale-gold perimeter molding!
    rim_pts = [[0.5 * (eval_s(bnd[k % 64, 0] * 0.98, bnd[k % 64, 1] * 0.98, True) +
                       eval_s(bnd[k % 64, 0] * 0.98, bnd[k % 64, 1] * 0.98, False)) - 0.002,
                bnd[k % 64, 1] * 0.98, bnd[k % 64, 0] * 0.98] for k in range(65)]
    sweep_curve(m, rim_pts, 0.011, 0.013, uv_palegold, n_sides=8, cap0=False, cap1=False)

    # 3D SCULPTED SERENE IVORY PALLID MASK + TWIN PALE-GOLD CRESCENTS above & below on front (-X)!
    xf0 = eval_s(0.0, 0.0, True)
    sweep_curve(m, [[xf0 + 0.005, 0.0, 0.0], [xf0 - 0.010, 0.0, 0.0]], [0.125, 0.112], [0.096, 0.086], uv_palegold, n_sides=24)
    add_sculpted_visage_disc(m, [xf0 - 0.008, 0.0, 0.0], 0.108, 0.082, 0.032, uv_ivory, face_dir=-1.0, grid_n=20)
    # Upper & lower 3D pale-gold crescent horns cradling the Pallid Mask!
    for sy_c in (-1.0, 1.0):
        c_angs = np.linspace(-0.42 * math.pi, 0.42 * math.pi, 15)
        c_pts = []
        r_cz = []
        for a in c_angs:
            zc = 0.125 * math.sin(a)
            yc = sy_c * (0.245 - 0.068 * math.cos(a))
            c_pts.append([eval_s(zc, yc, True) - 0.010, yc, zc])
            r_cz.append(0.014 * (1.0 - 0.78 * (abs(a) / (0.42 * math.pi)) ** 1.4) + 0.002)
        sweep_curve(m, c_pts, r_cz, [r * 0.72 for r in r_cz], uv_palegold, n_sides=10)

    m.transform(rot_x(180))
    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_yusar_pallid_aegis',
        'label': 'Carcosan Obsidian & Pallid-Mask Tower Aegis',
        'hand': 'L',
        'kind': 'shield',
        'glb': 'pieces/props/msh_yusar_pallid_aegis.glb',
        'grip': 'fist',
        'people': 'yusar',
        'culture_label': 'Yusar & Shumar',
        'subset': 'Carcosa & Shumari Arms',
        'src': 'build_cultural_arms_wave_b.py',
        'low_turn': 90,
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 5. CAPTIVES & ARENA (`captives_and_arena` / "Captives & Arena" / "Gladiator Panoply")
# ==============================================================================

# 5A. msh_arena_retiarius_trident (captives_and_arena, R, spear, 1.96 m, WITH Tassel_0 -> Tassel_0_tip!)
def build_arena_retiarius_trident():
    atlas = PbrAtlas512()
    # Burnished Arena Hill bronze fuscina trident tines with blood-crimson victory bands & Roman/Izani laurel grooves!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.14, 0.86, 0.48), contrast=1.20, metallic=0.90,
                        rough_bias=-0.28, repeat_y=2.2, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 238)
    rgh_im = Image.new('L', (256, 512), 68)
    hd = ImageDraw.Draw(hero_im)
    hd.rectangle([0, 0, 44, 512], fill=(248, 218, 128, 225))
    hd.rectangle([212, 0, 256, 512], fill=(248, 218, 128, 225))
    hd.rectangle([96, 40, 160, 488], fill=(92, 62, 28, 205))
    atlas.overlay_hero_art(hero_im, bump_strength=2.6, met_pil=met_im, rough_pil=rgh_im)

    uv_bloodash = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.58, 0.20, 0.16), contrast=1.22, rough_bias=-0.06)
    uv_bronze = atlas.set_slot(1, 'dalab/cahokia-copper-repousse', tint=(1.12, 0.84, 0.50), metallic=0.90, rough_bias=-0.26)
    uv_rawhide = atlas.set_slot(2, 'leather.buckskin', tint=(0.64, 0.44, 0.28), contrast=1.18)
    uv_net = atlas.set_slot(3, 'fibre.rope', tint=(0.76, 0.66, 0.48), contrast=1.2)
    uv_lead = atlas.set_slot(4, 'cloth.lead.oiled', tint=(0.54, 0.56, 0.62), metallic=0.82, rough_bias=-0.04)
    uv_ribbon = atlas.set_slot(5, 'cloth.silk', tint=(0.88, 0.16, 0.16), contrast=1.18)

    m = SculptMesh()
    # 1.96 m Arena Hill Retiarius Gladiator Fuscina Trident: y = -0.68 (heavy bronze butt-spike) to y = +1.28!
    # 1. Heavy pyramid-faceted bronze gladiator butt-spike (-0.68 .. -0.48) + blood-ash shaft (-0.48 .. +0.84)
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.68, -0.58, -0.52, -0.48)],
                [0.003, 0.020, 0.025, 0.018], [0.003, 0.020, 0.025, 0.018], uv_bronze, n_sides=4)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.48, 0.84, 18)], 0.0170, 0.0170, uv_bloodash, n_sides=14)
    # Crisscrossed rawhide arena grip wraps & studded bronze hand-stop disc at y = +0.20!
    for y0, y1 in ((-0.09, 0.14), (0.28, 0.48)):
        sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(y0, y1, 7)], 0.0188, 0.0188, uv_rawhide,
                    n_sides=14, flute_amp=0.05, flute_freq=8)
    sweep_curve(m, [[0.0, 0.19, 0.0], [0.0, 0.21, 0.0], [0.0, 0.23, 0.0]],
                [0.020, 0.036, 0.020], [0.020, 0.036, 0.020], uv_bronze, n_sides=16)

    # 2. Squared Roman/Izani bronze FUSCINA crossbar yoke (y = +0.83 .. +0.89, z = -0.130 .. +0.130) + socket collar!
    sweep_curve(m, [[0.0, 0.78, 0.0], [0.0, 0.86, 0.0]], [0.025, 0.022], [0.024, 0.020], uv_bronze, n_sides=12)
    sweep_curve(m, [[0.0, 0.855, z] for z in np.linspace(-0.132, 0.132, 13)], 0.017, 0.015, uv_bronze, n_sides=8)

    # 3. THREE heavy diamond-section bronze gladiator tines (y = +0.85 .. +1.28) with wide net-snaring inward/outward barbs!
    for sgn_t, y_tip in ((0.0, 1.280), (-1.0, 1.255), (1.0, 1.255)):
        ys_t = np.linspace(0.855, y_tip, 18)
        sp_t, ed_t, th_t = [], [], []
        for y in ys_t:
            u = min(1.0, max(0.0, (y - 0.855) / (y_tip - 0.855)))
            zc = sgn_t * (0.122 + 0.008 * u)
            hw = 0.016 * ((1.0 - u) ** 0.68) + 0.0014
            sp_t.append((zc - hw, y))
            ed_t.append((zc + hw, y))
            th_t.append(0.013 * (1.0 - 0.76 * u) + 0.0016)
        add_blade_loft(m, sp_t, ed_t, th_t, PbrAtlas512.UV_HERO, fuller=0.16, diamond_sharp=0.45, uv_follow_station=True)
        # Heavy forged fuscina barbs near tip!
        yb = y_tip - 0.078
        zc_b = sgn_t * 0.128
        for b_sgn in (-1.0, 1.0):
            sweep_curve(m, [[0.0, yb + 0.028, zc_b], [0.0, yb - 0.026, zc_b + b_sgn * 0.028]],
                        [0.008, 0.0016], [0.006, 0.0014], uv_bronze, n_sides=8)

    # 4. Dynamic 3-node Tassel_0 -> Tassel_0_tip: braided net-cord with weighted lead-sinkers & crimson arena ribbons!
    l1, l2 = 0.135, 0.205
    m_t1 = SculptMesh()
    sweep_curve(m_t1, [[0.0, 0.0, z] for z in np.linspace(-0.004, l1 + 0.004, 8)], 0.0075, 0.0075, uv_net, n_sides=10)
    # Cast biconical grey-lead net-sinker bead on segment 1
    sweep_curve(m_t1, [[0.0, 0.0, 0.055], [0.0, 0.0, 0.080], [0.0, 0.0, 0.105]],
                [0.008, 0.018, 0.008], [0.008, 0.018, 0.008], uv_lead, n_sides=10)

    m_t2 = SculptMesh()
    # Heavy bell-shaped cast-lead Retiarius net-weight + fluttering crimson victory ribbons (z = 0 .. l2=0.205)!
    sweep_curve(m_t2, [[0.0, 0.0, -0.003], [0.0, 0.0, 0.035], [0.0, 0.0, 0.085], [0.0, 0.0, 0.105]],
                [0.010, 0.024, 0.028, 0.010], [0.010, 0.024, 0.028, 0.010], uv_lead, n_sides=12)
    for k in range(5):
        ang = 2.0 * math.pi * k / 5.0
        dx, dy = math.cos(ang), math.sin(ang)
        uv_r = uv_ribbon if k % 2 == 0 else uv_net
        sweep_curve(m_t2, [[0.008 * dx, 0.008 * dy, 0.098], [0.022 * dx, 0.022 * dy, 0.155], [0.028 * dx, 0.028 * dy, l2]],
                    [0.007, 0.008, 0.002], [0.004, 0.005, 0.0015], uv_r, n_sides=8)

    P, N, UV, T = m.finalize()
    tassel_spec = {
        'translation': [0.006, 0.840, 0.076],
        'l1': l1,
        'l2': l2,
        'seg1': m_t1.finalize(),
        'seg2': m_t2.finalize(),
    }
    entry = {
        'id': 'msh_arena_retiarius_trident',
        'label': 'Arena Hill Retiarius Bronze Fuscina Trident',
        'hand': 'R',
        'kind': 'spear',
        'glb': 'pieces/props/msh_arena_retiarius_trident.glb',
        'grip': 'fist',
        'people': 'captives_and_arena',
        'culture_label': 'Captives & Arena',
        'subset': 'Gladiator Panoply',
        'src': 'build_cultural_arms_wave_b.py',
        'support': [0.0, 0.25, 0.0, 0.0, 0.72, 0.0],
        'blade': [0.82, 1.28],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel_spec


# 5B. msh_arena_span_bone_gladius (captives_and_arena, R, sword, 0.86 m)
def build_arena_span_bone_gladius():
    atlas = PbrAtlas512()
    # Polished megafauna femur-bone gladius core edged with riveted repousse copper blades!
    atlas.set_hero_base('plaster.ganch.carved', tint=(0.96, 0.91, 0.78), contrast=0.92, rough_bias=-0.16, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 8)
    rgh_im = Image.new('L', (256, 512), 115)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    rd = ImageDraw.Draw(rgh_im)

    copper_hi = (224, 132, 74, 252)
    copper_dk = (146, 68, 36, 248)
    ochre_carve = (158, 48, 28, 225)
    # Wide riveted repousse copper side-blades along BOTH edges (x in 0..74 and x in 182..256) + solid copper point!
    hd.rectangle([0, 0, 72, 512], fill=copper_hi)
    hd.rectangle([184, 0, 256, 512], fill=copper_hi)
    hd.polygon([(0, 0), (256, 0), (256, 118), (128, 175), (0, 118)], fill=copper_hi)
    md.rectangle([0, 0, 72, 512], fill=238)
    md.rectangle([184, 0, 256, 512], fill=238)
    md.polygon([(0, 0), (256, 0), (256, 118), (128, 175), (0, 118)], fill=238)
    rd.rectangle([0, 0, 72, 512], fill=56)
    rd.rectangle([184, 0, 256, 512], fill=56)
    rd.polygon([(0, 0), (256, 0), (256, 118), (128, 175), (0, 118)], fill=56)
    # Scalloped copper-to-bone lap seam + copper rivets + carved Span Mound arena victory chevrons down the femur core!
    hd.line([(72, 148), (72, 508)], fill=copper_dk, width=4)
    hd.line([(184, 148), (184, 508)], fill=copper_dk, width=4)
    for yk in range(168, 492, 46):
        for rx_c in (56, 200):
            hd.ellipse([rx_c - 6, yk - 6, rx_c + 6, yk + 6], fill=copper_dk, outline=(250, 188, 132, 255), width=2)
        hd.polygon([(128, yk), (154, yk + 18), (128, yk + 36), (102, yk + 18)], outline=ochre_carve, width=3)
    atlas.overlay_hero_art(hero_im, bump_strength=3.4, met_pil=met_im, rough_pil=rgh_im)

    uv_bone = atlas.set_slot(0, 'plaster.ganch.carved', tint=(0.95, 0.90, 0.78), contrast=0.88, rough_bias=-0.16)
    uv_copper = atlas.set_slot(1, 'dalab/cahokia-copper-repousse', tint=(1.16, 0.78, 0.50), metallic=0.90, rough_bias=-0.26)
    uv_rawhide = atlas.set_slot(2, 'leather.cuir_bouilli', tint=(0.56, 0.30, 0.18), contrast=1.2)

    m = SculptMesh()
    # 0.86 m Span Mound-Arena Myrmillo Bone & Copper Gladius: y = -0.16 (bulbous bone pommel) to y = +0.70 (copper-capped point)!
    # 1. Waisted leaf-bladed gladius hispaniensis / myrmillo cleaver blade (y = +0.078 .. +0.700)
    ys_b = np.linspace(0.078, 0.700, 28)
    sp_g, ed_g, th_g = [], [], []
    for y in ys_b:
        u = min(1.0, max(0.0, (y - 0.078) / 0.622))
        # Classic gladius waisting at u ~ 0.32, swelling to a powerful chopping leaf at u ~ 0.68, then triangular point!
        waist = 1.0 - 0.16 * math.sin(math.pi * min(1.0, u / 0.62)) + 0.18 * math.exp(-(((u - 0.70) / 0.14) ** 2))
        hw = 0.042 * waist
        if u > 0.76:
            kt = (u - 0.76) / 0.24
            hw *= max(0.025, (1.0 - kt ** 1.15))
        sp_g.append((-hw, y))
        ed_g.append((+hw, y))
        th_g.append(0.016 * (1.0 - 0.42 * u) + 0.002)
    add_blade_loft(m, sp_g, ed_g, th_g, PbrAtlas512.UV_HERO, fuller=0.16, diamond_sharp=0.38)

    # 3D raised repousse copper rivets clamping the copper edge-plates onto both faces of the megafauna femur core!
    for yr in np.linspace(0.14, 0.52, 7):
        for sz in (-0.026, 0.026):
            sweep_curve(m, [[-0.009, yr, sz], [0.009, yr, sz]], 0.0055, 0.0055, uv_copper, n_sides=8)

    # 2. Classic oversized Roman gladius hemispherical carved femur-bone & copper-banded guard (y = +0.044 .. +0.084)
    sweep_curve(m, [[0.0, y, 0.0] for y in (0.044, 0.058, 0.074, 0.084)],
                [0.020, 0.052, 0.054, 0.044], [0.016, 0.030, 0.030, 0.022], uv_bone, n_sides=16)
    sweep_curve(m, [[0.0, 0.072, 0.0], [0.0, 0.084, 0.0]], 0.055, 0.031, uv_copper, n_sides=16)

    # 3. Four-finger-grooved rawhide & bone grip (-0.092 .. +0.046) + bulbous carved megafauna-condyle gladius pommel (-0.160 .. -0.090)!
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.092, 0.046, 17)],
                [0.0165 + 0.0030 * abs(math.sin(4.0 * math.pi * (y + 0.092) / 0.138)) for y in np.linspace(-0.092, 0.046, 17)],
                0.0145, uv_rawhide, n_sides=14)
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.160, -0.142, -0.118, -0.096, -0.088)],
                [0.008, 0.036, 0.040, 0.030, 0.018], [0.008, 0.028, 0.032, 0.024, 0.016], uv_bone, n_sides=16)
    sweep_curve(m, [[0.0, -0.126, 0.0], [0.0, -0.114, 0.0]], 0.041, 0.033, uv_copper, n_sides=16)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_arena_span_bone_gladius',
        'label': 'Span Arena Megafauna-Bone & Copper Gladius',
        'hand': 'R',
        'kind': 'sword',
        'glb': 'pieces/props/msh_arena_span_bone_gladius.glb',
        'grip': 'fist',
        'people': 'captives_and_arena',
        'culture_label': 'Captives & Arena',
        'subset': 'Gladiator Panoply',
        'src': 'build_cultural_arms_wave_b.py',
        'support': [0.0, -0.10, 0.0, 0.0, -0.10, 0.0],
        'blade': [0.08, 0.70],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 6. RING SEA MARINERS (`ring_sea_mariners` / "Ring Sea Mariners" / "Corsair Arms")
# ==============================================================================

# 6A. msh_mariner_boarding_cutlass (ring_sea_mariners, R, scimitar, 0.88 m — curved INWARD toward +Z!)
def build_mariner_boarding_cutlass():
    atlas = PbrAtlas512()
    # Heavy salt-darkened corsair steel cutlass blade with bright slashing bevel, wide fuller & brass compass/anchor stamp!
    atlas.set_hero_base('metal.steel.hammered', tint=(0.74, 0.80, 0.88), contrast=1.24, metallic=0.90,
                        rough_bias=-0.28, rough_scale=0.60, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 236)
    rgh_im = Image.new('L', (256, 512), 68)
    hd = ImageDraw.Draw(hero_im)

    brass = (234, 192, 82, 248)
    hd.rectangle([24, 48, 98, 496], fill=(44, 52, 64, 215))
    hd.rectangle([176, 12, 250, 502], fill=(232, 238, 246, 175))
    # Brass-inlaid Ring Sea 8-point mariner compass star & fouled-anchor mark at blade forte!
    cx_a, cy_a = 118, 424
    for k in range(8):
        a = 2.0 * math.pi * k / 8.0
        r_st = 34 if k % 2 == 0 else 18
        hd.line([(cx_a, cy_a), (cx_a + r_st * math.cos(a), cy_a + r_st * math.sin(a))], fill=brass, width=3)
    hd.ellipse([cx_a - 12, cy_a - 12, cx_a + 12, cy_a + 12], outline=brass, width=3)
    atlas.overlay_hero_art(hero_im, bump_strength=2.6, met_pil=met_im, rough_pil=rgh_im)

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.20, 0.98, 0.50), metallic=0.92, rough_bias=-0.30)
    # Bake dark circular perforations onto slot 1 for the perforated brass shell/basket guard!
    uv_perf_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.18, 0.96, 0.48), metallic=0.90, rough_bias=-0.28)
    x0_s, y0_s, w_s, h_s = PbrAtlas512.SLOTS[1]
    perf_im = Image.fromarray((atlas.alb[y0_s:y0_s + h_s, x0_s:x0_s + w_s] * 255).astype(np.uint8), 'RGB')
    pd = ImageDraw.Draw(perf_im)
    for py in range(18, 114, 22):
        for px in range(18, 114, 22):
            pd.ellipse([px - 6, py - 6, px + 6, py + 6], fill=(20, 22, 26), outline=(248, 214, 108), width=2)
    atlas.alb[y0_s:y0_s + h_s, x0_s:x0_s + w_s] = np.asarray(perf_im, dtype=np.float32) / 255.0

    uv_tarcord = atlas.set_slot(2, 'fibre.rope', tint=(0.24, 0.23, 0.22), contrast=1.25, rough_bias=0.08)

    m = SculptMesh()
    # 0.88 m Ring Sea Corsair Boarding Cutlass: y = -0.13 (brass capstan pommel) to y = +0.75 (broad clip-point tip)!
    # 1. Broad hefty boarding-cutlass blade arching INWARD toward +Z (convex cutting edge on +Z, matching msh_xanadu_shamshir!)
    ys_b = np.linspace(0.065, 0.750, 30)
    sp_yz, ed_yz, th_b = [], [], []
    for y in ys_b:
        t = min(1.0, max(0.0, (y - 0.065) / 0.685))
        z_ctr = 0.255 * t - 0.245 * (t ** 1.82)
        # Broad 5.0 cm naval slashing blade swelling toward the upper-third clip-point!
        w = 0.044 * (0.94 + 0.18 * math.sin(math.pi * (t ** 0.85)))
        if t > 0.82:
            kt = (t - 0.82) / 0.18
            # Sharp naval Bowie/cutlass clip-point!
            w *= max(0.04, (1.0 - kt ** 1.25))
        sp_yz.append((z_ctr - 0.44 * w, y))
        ed_yz.append((z_ctr + 0.56 * w, y))
        th_b.append(0.0095 * (1.0 - 0.44 * t) + 0.0016)
    add_blade_loft(m, sp_yz, ed_yz, th_b, PbrAtlas512.UV_HERO, fuller=0.26, diamond_sharp=0.06, uv_follow_station=True)

    # 2. Iconic 3D CUPPED & PERFORATED BRASS SHELL / BASKET KNUCKLE-GUARD wrapping the fist on +Z and +-X!
    # Loft a true 3D cupped naval half-basket shell from guard plate (y=+0.065) down around the knuckles (+Z=+0.072, +-X=+-0.042) to pommel (-0.095)!
    ys_bk = np.linspace(-0.095, 0.065, 14)
    n_kb = 13
    a_bk = np.linspace(-0.62 * math.pi, 0.62 * math.pi, n_kb)  # Wraps from -X around +Z to +X!
    # Build two-sided thick brass shell (outer + inner wall) as a closed ring at each Y station!
    rings_bk = np.zeros((len(ys_bk), 2 * n_kb, 3), dtype=float)
    for i, y in enumerate(ys_bk):
        u = (y - (-0.095)) / 0.160  # 0 at pommel, 1 at blade throat
        arch = math.sin(math.pi * min(1.0, 0.12 + 0.80 * u)) ** 0.68
        rz_b = 0.018 + 0.056 * arch
        rx_b = 0.014 + 0.032 * arch
        for k, a in enumerate(a_bk):
            zo = rz_b * math.cos(a)
            xo = rx_b * math.sin(a)
            rings_bk[i, k] = [xo, y, zo]
            rings_bk[i, 2 * n_kb - 1 - k] = [xo * 0.88, y, zo - 0.0055 * math.cos(a)]
    add_loft(m, rings_bk, uv_perf_brass, cap0=True, cap1=True)

    # Rolled brass guard-plate lip + rear -Z wave-scroll quillon curl at y = +0.064!
    sweep_curve(m, [[0.0, 0.064, -0.048], [0.0, 0.064, +0.068]], [0.008, 0.010], [0.022, 0.044], uv_brass, n_sides=12)
    sweep_curve(m, [[0.0, 0.064, -0.032], [0.0, 0.046, -0.058], [0.0, 0.028, -0.052]], [0.008, 0.006, 0.005], [0.012, 0.009, 0.007], uv_brass, n_sides=10)

    # 3. Tarred black marline cord-wrapped grip (-0.095 .. +0.058) + brass capstan pommel (-0.130 .. -0.092)!
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.095, 0.058, 12)], 0.0175, 0.0145, uv_tarcord,
                n_sides=14, flute_amp=0.06, flute_freq=9)
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.130, -0.114, -0.098, -0.090)],
                [0.010, 0.026, 0.025, 0.018], [0.010, 0.024, 0.023, 0.016], uv_brass, n_sides=12, flute_amp=0.07, flute_freq=8)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_mariner_boarding_cutlass',
        'label': 'Ring Sea Mariner Brass-Basket Boarding Cutlass',
        'hand': 'R',
        'kind': 'scimitar',
        'glb': 'pieces/props/msh_mariner_boarding_cutlass.glb',
        'grip': 'fist',
        'people': 'ring_sea_mariners',
        'culture_label': 'Ring Sea Mariners',
        'subset': 'Corsair Arms',
        'src': 'build_cultural_arms_wave_b.py',
        'support': [0.0, -0.10, 0.0, 0.0, -0.10, 0.0],
        'blade': [0.065, 0.75],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 7. SCREAMERS & VALLEY MUTANTS ("Hexahedron & Ruin Cult Arms")
# ==============================================================================

# 7A. msh_screamer_megaphone_maul (screamers, R, mace, 0.92 m)
def build_screamer_megaphone_maul():
    atlas = PbrAtlas512()
    # Flared-brass acoustic megaphone resonator war-maul painted with Hexahedron sonic-wave bands & hazard stripes!
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.22, 0.98, 0.46), contrast=1.22, metallic=0.92,
                        rough_bias=-0.28, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 235)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)

    blk = (22, 22, 26, 248)
    crimson = (206, 36, 30, 245)
    # Screamer sonic-shockwave chevrons & black/gold Hexahedron hazard bands around megaphone bell!
    for yk in (56, 128, 392):
        hd.rectangle([0, yk, 256, yk + 26], fill=blk)
        md.rectangle([0, yk, 256, yk + 26], fill=30)
        for xk in range(-40, 280, 32):
            hd.polygon([(xk, yk + 26), (xk + 16, yk), (xk + 30, yk), (xk + 14, yk + 26)], fill=(242, 196, 48, 250))
    for xk in range(24, 248, 48):
        hd.polygon([(xk, 210), (xk + 20, 256), (xk, 302)], outline=crimson, width=5)
    atlas.overlay_hero_art(hero_im, rough_val=0.32, bump_strength=3.0, met_pil=met_im)

    uv_haft = atlas.set_slot(0, 'screamers/dot-skull-hardwood', tint=(1.02, 0.96, 0.90), contrast=1.2)
    uv_hazard = atlas.set_slot(1, 'pylon/caution-legion-stencil', tint=(1.08, 1.02, 0.88), contrast=1.2)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.20, 0.98, 0.48), metallic=0.94, rough_bias=-0.32)
    uv_darkthroat = atlas.set_slot(3, 'wood.kundal.abysslac', tint=(0.14, 0.14, 0.18), contrast=1.1, rough_bias=0.10)
    uv_iron = atlas.set_slot(4, 'armor.lamellar.iron', tint=(0.62, 0.64, 0.68), metallic=0.88, rough_bias=-0.16)
    uv_hex = atlas.set_slot(5, 'metal.totem.cyber', tint=(1.04, 1.00, 0.92), metallic=0.86, rough_bias=-0.26)

    m = SculptMesh()
    # 0.92 m Screamer Hexahedron Megaphone Resonator War-Maul: y = -0.16 to y = +0.76 (sacred Hexahedron cube finial)!
    # 1. Dot-skull hardwood & rebar haft (-0.16 .. +0.66) + yellow/black hazard grip wraps!
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.160, -0.132, -0.105)], [0.012, 0.028, 0.020], [0.012, 0.028, 0.020], uv_iron, n_sides=8)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.105, 0.66, 16)], 0.0180, 0.0180, uv_haft, n_sides=12)
    for y0, y1 in ((-0.08, 0.11), (0.34, 0.46)):
        sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(y0, y1, 6)], 0.0198, 0.0198, uv_hazard, n_sides=14)

    # 2. TRANSVERSE EXPONENTIAL FLARED-BRASS MEGAPHONE HORN HEAD at y = +0.585 (z = -0.125 rear driver -> +Z = +0.162 wide acoustic bell)!
    yc_m = 0.585
    # Rear acoustic compression-driver chamber & iron strike-poll (z = -0.128 .. -0.015)
    sweep_curve(m, [[0.0, yc_m, z] for z in (-0.128, -0.108, -0.055, -0.010)],
                [0.036, 0.044, 0.042, 0.028], [0.036, 0.044, 0.042, 0.028], uv_iron, n_sides=12, flute_amp=0.08, flute_freq=6)
    # Exponential brass megaphone horn (outer wall from z = -0.015 to +0.162, flaring to r = 0.092 m, then rolling inward into dark throat!)
    zs_horn = [-0.015, 0.025, 0.068, 0.112, 0.148, 0.162, 0.156]
    rs_horn = [0.026, 0.034, 0.048, 0.068, 0.088, 0.094, 0.082]
    sweep_curve(m, [[0.0, yc_m, z] for z in zs_horn], rs_horn, rs_horn, PbrAtlas512.UV_HERO, n_sides=20)
    # Recessed dark acoustic throat cavity + protruding brass acoustic phase-plug cone inside the megaphone mouth!
    sweep_curve(m, [[0.0, yc_m, 0.095], [0.0, yc_m, 0.154]], [0.024, 0.078], [0.024, 0.078], uv_darkthroat, n_sides=18)
    sweep_curve(m, [[0.0, yc_m, 0.085], [0.0, yc_m, 0.135], [0.0, yc_m, 0.158]],
                [0.022, 0.026, 0.005], [0.022, 0.026, 0.005], uv_brass, n_sides=14)
    # 4 heavy iron strike-fins / acoustic ribs bolted around the outside of the megaphone bell!
    for a_fin in (0.0, 0.5 * math.pi, math.pi, 1.5 * math.pi):
        dy, dx = math.cos(a_fin), math.sin(a_fin)
        fin_pts = [[dx * (rs_horn[j] + 0.004), yc_m + dy * (rs_horn[j] + 0.004), zs_horn[j]] for j in range(1, 6)]
        sweep_curve(m, fin_pts, 0.008, 0.007, uv_iron, n_sides=6)

    # 3. Sacred Screamer HEXAHEDRON CUBE FINIAL mounted on an iron collar post atop the maul (y = +0.625 .. +0.760)!
    sweep_curve(m, [[0.0, 0.620, 0.0], [0.0, 0.692, 0.0]], [0.022, 0.015], [0.022, 0.015], uv_brass, n_sides=8)
    # Corner-balanced cube rotated 45 deg around X and Z -> clean 3D isometric Hexahedron relic!
    s_h = 0.029
    cube_v = np.array([[sx, sy, sz] for sx in (-s_h, s_h) for sy in (-s_h, s_h) for sz in (-s_h, s_h)], dtype=float)
    R_hex = rot_z(35.264) @ rot_x(45.0)
    cube_v = cube_v @ R_hex.T + np.array([0.0, 0.712, 0.0])
    faces = [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)]
    u0, v0, u1, v1 = uv_hex
    for f0, f1, f2, f3 in faces:
        Pf = cube_v[[f0, f1, f2, f3]]
        fn = np.cross(Pf[1] - Pf[0], Pf[2] - Pf[0])
        if np.dot(fn, Pf.mean(0) - np.array([0.0, 0.712, 0.0])) < 0:
            Pf = Pf[[0, 3, 2, 1]]
        Tf = np.array([[0, 1, 2], [0, 2, 3]], dtype=np.int64)
        Nf = compute_smooth_normals(Pf, Tf)
        UVf = np.array([[u0, v1], [u1, v1], [u1, v0], [u0, v0]], dtype=np.float32)
        m.add_raw(Pf, Nf, UVf, Tf)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_screamer_megaphone_maul',
        'label': 'Screamer Hexahedron Megaphone War-Maul',
        'hand': 'R',
        'kind': 'mace',
        'glb': 'pieces/props/msh_screamer_megaphone_maul.glb',
        'grip': 'fist',
        'people': 'screamers',
        'culture_label': 'Screamers',
        'subset': 'Hexahedron & Ruin Cult Arms',
        'src': 'build_cultural_arms_wave_b.py',
        'support': [0.0, -0.10, 0.0, 0.0, 0.42, 0.0],
        'blade': [0.48, 0.76],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# 7B. msh_mutant_biogel_cleaver (valley_mutants, R, axe, 0.90 m)
def build_mutant_biogel_cleaver():
    atlas = PbrAtlas512()
    # Ruptured Ancient bio-vat surgical cryo-steel cleaver etched with glowing lime-green biogel channels & biohazard ports!
    atlas.set_hero_base('metal.paktong.brushed', tint=(0.82, 0.86, 0.90), contrast=1.22, metallic=0.90,
                        rough_bias=-0.26, repeat_y=2.0, repeat_x=1.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 232)
    rgh_im = Image.new('L', (256, 512), 64)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    rd = ImageDraw.Draw(rgh_im)

    biogel_hi = (92, 255, 64, 252)
    biogel_dk = (28, 138, 36, 240)
    dark_port = (22, 28, 26, 248)
    # Honed surgical-steel chopping bevel on +Z (right s=1) + branching glowing lime-green biogel capillary grooves!
    hd.rectangle([188, 0, 256, 512], fill=(236, 244, 248, 215))
    rd.rectangle([188, 0, 256, 512], fill=38)
    # 3 circular surgical lightening / biogel ports + glowing green fluid veins!
    for cy_p in (132, 256, 380):
        hd.ellipse([76, cy_p - 28, 132, cy_p + 28], fill=dark_port, outline=biogel_hi, width=5)
        md.ellipse([76, cy_p - 28, 132, cy_p + 28], fill=18)
        hd.ellipse([90, cy_p - 14, 118, cy_p + 14], fill=biogel_dk)
    veins = [
        [(104, 132), (148, 178), (186, 162)],
        [(104, 256), (156, 256), (192, 286)],
        [(104, 380), (152, 344), (188, 368)],
        [(104, 132), (104, 380)],
    ]
    for v_pts in veins:
        hd.line(v_pts, fill=biogel_hi, width=6)
        md.line(v_pts, fill=12, width=6)
        rd.line(v_pts, fill=28, width=6)
    atlas.overlay_hero_art(hero_im, bump_strength=3.2, met_pil=met_im, rough_pil=rgh_im)

    uv_biogel = atlas.set_slot(0, 'armor.biogel.vat', tint=(0.48, 1.45, 0.36), contrast=1.25, rough_bias=-0.42)
    uv_osteoderm = atlas.set_slot(1, 'armor.osteoderm.scute', tint=(0.94, 0.88, 0.72), contrast=1.24, rough_bias=-0.06)
    uv_conduit = atlas.set_slot(2, 'armor.lamellar.iron', tint=(0.56, 0.60, 0.64), metallic=0.86, rough_bias=-0.16)
    uv_grip = atlas.set_slot(3, 'leather.cuir_bouilli', tint=(0.36, 0.28, 0.24), contrast=1.2)
    uv_brass = atlas.set_slot(4, 'armor.lamellar.bronze', tint=(1.12, 0.88, 0.46), metallic=0.88, rough_bias=-0.24)

    m = SculptMesh()
    # 0.90 m Valley Mutant Ancient Bio-Vat Surgical Cleaver: y = -0.16 (biogel ampoule pommel) to y = +0.74 (osteoderm crest)!
    # 1. Cryo-conduit steel haft (-0.10 .. +0.66) + pressurized glowing lime-green BIOGEL AMPOULE POMMEL (-0.160 .. -0.092)!
    sweep_curve(m, [[0.0, y, 0.0] for y in (-0.160, -0.145, -0.105, -0.090)],
                [0.012, 0.028, 0.028, 0.020], [0.012, 0.028, 0.028, 0.020], uv_biogel, n_sides=12)
    for yp in (-0.150, -0.100):
        sweep_curve(m, [[0.0, yp - 0.006, 0.0], [0.0, yp + 0.006, 0.0]], 0.030, 0.030, uv_brass, n_sides=12)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.090, 0.66, 16)], 0.0175, 0.0165, uv_conduit, n_sides=10)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.065, 0.115, 9)], 0.0195, 0.0185, uv_grip,
                n_sides=14, flute_amp=0.05, flute_freq=8)

    # 2. Massive asymmetric SURGICAL CRYO-STEEL BUTCHER CLEAVER BLADE (y = +0.34 .. +0.71, projecting forward to +Z = +0.168)!
    ys_c = np.linspace(0.34, 0.71, 24)
    sp_c, ed_c, th_c = [], [], []
    for y in ys_c:
        u = min(1.0, max(0.0, (y - 0.34) / 0.37))
        # Heavy squared butcher-cleaver profile widening toward top chopper corner!
        z_sp = 0.010
        z_ed = 0.142 + 0.028 * (u ** 0.85)
        if u < 0.08:
            z_ed = 0.024 + (z_ed - 0.024) * (u / 0.08)
        if u > 0.92:
            kt = (u - 0.92) / 0.08
            # Angled forward butcher-cleaver top bevel!
            z_ed = 0.035 + (z_ed - 0.035) * (1.0 - 0.55 * kt)
        sp_c.append((z_sp, y))
        ed_c.append((z_ed, y))
        th_c.append(0.015 * (1.0 - 0.25 * u) + 0.003)
    add_blade_loft(m, sp_c, ed_c, th_c, PbrAtlas512.UV_HERO, fuller=0.20, diamond_sharp=0.04, uv_follow_station=True)

    # 3. CALCIFIED MUTANT OSTEODERM BONE-SCUTE SPINE CRUST fused along -Z back & top crown (y = +0.33 .. +0.74)!
    ost_ys = np.linspace(0.33, 0.74, 15)
    ost_pts = [[0.0, y, -0.012 - 0.034 * math.sin(math.pi * (y - 0.33) / 0.41)] for y in ost_ys]
    r_ost = [0.018 + 0.018 * math.sin(math.pi * i / 14.0) for i in range(15)]
    sweep_curve(m, ost_pts, r_ost, [r * 0.85 for r in r_ost], uv_osteoderm, n_sides=8, flute_amp=0.18, flute_freq=5)
    # Jagged calcified dorsal bone spurs jutting off the osteoderm spine (-Z)!
    for ys_sp, z_sp_out in ((0.42, -0.068), (0.53, -0.082), (0.64, -0.072), (0.71, +0.048)):
        sweep_curve(m, [[0.0, ys_sp - 0.020, -0.022], [0.0, ys_sp + 0.022, z_sp_out]],
                    [0.018, 0.003], [0.014, 0.0025], uv_osteoderm, n_sides=6)

    # 4. 3D GLOWING LIME-GREEN PRESSURIZED BIOGEL FEED-TUBE snaking from haft reservoir (+0.18) into cleaver injector valve (+0.48)!
    for sx_t in (-1.0, 1.0):
        tube_pts = [
            [sx_t * 0.014, 0.19, 0.004],
            [sx_t * 0.024, 0.26, 0.038],
            [sx_t * 0.026, 0.35, 0.062],
            [sx_t * 0.018, 0.45, 0.056],
            [sx_t * 0.008, 0.49, 0.068],
        ]
        sweep_curve(m, tube_pts, 0.0075, 0.0075, uv_biogel, n_sides=10)
        # Brass injector nozzle manifold on cleaver cheek
        sweep_curve(m, [[sx_t * 0.006, 0.49, 0.068], [sx_t * 0.018, 0.49, 0.068]], 0.014, 0.014, uv_brass, n_sides=10)
    sweep_curve(m, [[0.0, 0.165, 0.0], [0.0, 0.215, 0.0]], 0.024, 0.024, uv_biogel, n_sides=12)

    P, N, UV, T = m.finalize()
    entry = {
        'id': 'msh_mutant_biogel_cleaver',
        'label': 'Valley Mutant Osteoderm & Biogel Vat-Cleaver',
        'hand': 'R',
        'kind': 'axe',
        'glb': 'pieces/props/msh_mutant_biogel_cleaver.glb',
        'grip': 'fist',
        'people': 'valley_mutants',
        'culture_label': 'Valley Mutants & Cults',
        'subset': 'Hexahedron & Ruin Cult Arms',
        'src': 'build_cultural_arms_wave_b.py',
        'support': [0.0, -0.10, 0.0, 0.0, 0.30, 0.0],
        'blade': [0.34, 0.74],
    }
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# Main Build Entrypoint
# ==============================================================================
BUILDERS = [
    build_frog_trident_gig,
    build_frog_thunderdome_sawclub,
    build_frog_lilypad_shield,
    build_kimr_aurochs_labrys,
    build_kimr_labyrinth_shield,
    build_fell_lochaber_axe,
    build_fell_slate_targe,
    build_yusar_shumar_notched_blade,
    build_yusar_carcosa_halberd,
    build_yusar_pallid_aegis,
    build_arena_retiarius_trident,
    build_arena_span_bone_gladius,
    build_mariner_boarding_cutlass,
    build_screamer_megaphone_maul,
    build_mutant_biogel_cleaver,
]


def main():
    os.makedirs(OUT_PROPS, exist_ok=True)
    os.makedirs(OUT_THUMBS, exist_ok=True)
    os.makedirs(os.path.dirname(OUT_MANIFEST), exist_ok=True)

    manifest_props = []
    print("=== Building 15 Bespoke Cultural PBR Weapons & Shields (Wave B) ===")
    for build_fn in BUILDERS:
        P, N, UV, T, blobs, entry, tassel_spec = build_fn()
        pid = entry['id']
        glb_path = os.path.join(OUT_PROPS, f"{pid}.glb")
        thumb_path = os.path.join(OUT_THUMBS, f"{pid}.png")

        write_bespoke_prop_glb(glb_path, pid, P, N, UV, T, blobs, tassel_spec=tassel_spec)
        render_prop_thumb_256(thumb_path, P, N, UV, T, blobs, kind=entry['kind'], tassel_spec=tassel_spec)
        manifest_props.append(entry)

        span = (P.max(0) - P.min(0)).round(3)
        extra = f" + Tassel_0({len(tassel_spec['seg1'][3])}+{len(tassel_spec['seg2'][3])} tris)" if tassel_spec else ""
        print(f"  {pid:32s} | {entry['hand']} | {entry['kind']:8s} | {len(T):4d} tris{extra} | span={span.tolist()} | {os.path.getsize(glb_path)//1024} KB")

    with open(OUT_MANIFEST, 'w', encoding='utf-8', newline='\n') as f:
        json.dump({'props': manifest_props}, f, indent=2)
    print(f"=== Wrote {len(manifest_props)} entries -> {OUT_MANIFEST} ===")


if __name__ == '__main__':
    main()
