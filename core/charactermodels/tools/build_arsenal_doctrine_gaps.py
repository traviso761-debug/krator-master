#!/usr/bin/env python3
"""Build all 39 bespoke procedural 512x512 PBR-textured "+1 Military-Doctrine Gap" weapons
(Phase 3 of the Complete Krator Arsenal).

Outputs ONLY:
  - pieces/props/<id>.glb (39 GLBs, including 3-node Tassel_0 -> Tassel_0_tip Verlet hierarchies)
  - dist/thumbs/props/<id>.png (39 crisp 256x256 RGBA shaded renders)
  - tools/garments/cultures/arsenal_doctrine_manifest.json ({"props": [...]})
"""
import io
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
    add_torus_ring,
    compute_smooth_normals,
    height_to_normal,
    render_prop_thumb_256,
    rot_x,
    rot_y,
    rot_z,
    sweep_curve,
    write_bespoke_prop_glb,
)

OUT_PROPS = os.path.join(HERE, 'pieces', 'props')
OUT_THUMBS = os.path.join(HERE, 'dist', 'thumbs', 'props')
OUT_MANIFEST = os.path.join(HERE, 'tools', 'garments', 'cultures', 'arsenal_doctrine_manifest.json')
SRC_TAG = 'build_arsenal_doctrine_gaps.py'


# ==============================================================================
# Git LFS Stub Guard Wrapper (synthesizes procedural PBR if any folder is stubbed)
# ==============================================================================
_ORIG_LOAD_PBR = wa.load_pbr_source


def _safe_load_pbr_source(folder, size=256):
    try:
        return _ORIG_LOAD_PBR(folder, size=size)
    except Exception:
        yy, xx = np.mgrid[0:size, 0:size].astype(np.float32) / float(size)
        grain = 0.5 + 0.25 * np.sin(xx * 28.0 + 2.5 * np.sin(yy * 12.0)) + 0.15 * np.cos(yy * 44.0)
        grain = np.clip(grain, 0.1, 0.95)
        alb = np.dstack([grain * 0.72, grain * 0.66, grain * 0.58]).astype(np.float32)
        rgh = np.clip(0.68 - 0.18 * grain, 0.15, 0.92).astype(np.float32)
        nrm = height_to_normal(grain, strength=2.2).astype(np.float32)
        return alb, rgh, nrm


wa.load_pbr_source = _safe_load_pbr_source


# ==============================================================================
# Reusable High-Craft Weapon & Tassel Sculpting Primitives
# ==============================================================================
def add_haft(mesh, y0, y1, r_base, r_top, uv_shaft, uv_grip=None, uv_band=None,
             grip_span=(-0.11, 0.11), bands=(), n_sides=14, flute_amp=0.0, flute_freq=8,
             bamboo_step=0.0):
    """Sculpt a tapered polearm/mace/sword haft with wrapped grip around [0,0,0] and ferrule bands."""
    M = 28 if bamboo_step > 0.0 else 18
    ys = np.linspace(y0, y1, M)
    rz, rx = [], []
    for y in ys:
        u = (y - y0) / max(1e-5, y1 - y0)
        r = r_base * (1.0 - u) + r_top * u
        if bamboo_step > 0.0:
            phase = ((y - y0) / bamboo_step) % 1.0
            d_node = min(phase, 1.0 - phase) * bamboo_step
            r += 0.0028 * math.exp(-((d_node / 0.014) ** 2))
        rz.append(r)
        rx.append(r * 0.92)
    sweep_curve(mesh, [[0.0, y, 0.0] for y in ys], rz, rx, uv_shaft,
                n_sides=n_sides, flute_amp=flute_amp, flute_freq=flute_freq)

    if uv_grip is not None and grip_span is not None:
        g0, g1 = grip_span
        yg = np.linspace(g0, g1, 14)
        rgz, rgx = [], []
        for y in yg:
            u = (y - y0) / max(1e-5, y1 - y0)
            r = r_base * (1.0 - u) + r_top * u + 0.0024
            swell = 0.0016 * math.sin(math.pi * (y - g0) / max(1e-5, g1 - g0))
            rgz.append(r + swell)
            rgx.append((r + swell) * 0.92)
        sweep_curve(mesh, [[0.0, y, 0.0] for y in yg], rgz, rgx, uv_grip,
                    n_sides=n_sides, flute_amp=0.045, flute_freq=9)
        if uv_band is not None:
            for yb in (g0, g1):
                u = (yb - y0) / max(1e-5, y1 - y0)
                rb = r_base * (1.0 - u) + r_top * u + 0.0042
                sweep_curve(mesh, [[0.0, yb - 0.012, 0.0], [0.0, yb + 0.012, 0.0]],
                            rb, rb * 0.94, uv_band, n_sides=n_sides)

    if uv_band is not None:
        for yb in bands:
            u = min(1.0, max(0.0, (yb - y0) / max(1e-5, y1 - y0)))
            rb = r_base * (1.0 - u) + r_top * u + 0.0040
            sweep_curve(mesh, [[0.0, yb - 0.014, 0.0], [0.0, yb + 0.014, 0.0]],
                        [rb * 0.94, rb * 1.02], [rb * 0.88, rb * 0.96], uv_band, n_sides=n_sides)


def add_axe_bit(mesh, y_mid, z_root, z_edge, h_root, h_edge, th_root, th_edge, uv_rect,
                beard_drop=0.0, horn_lift=0.0, edge_bulge=0.022, sgn=1.0):
    """Sculpt a beveled crescent/bearded axe blade projecting toward sgn * +Z."""
    M = 18
    sp_yz, ed_yz, th = [], [], []
    for i in range(M):
        v = -1.0 + 2.0 * i / (M - 1)  # -1 bottom .. +1 top
        yr = y_mid + v * h_root * 0.5
        ye = y_mid + v * h_edge * 0.5
        if v < 0.0:
            ye -= beard_drop * ((-v) ** 1.4)
        else:
            ye += horn_lift * (v ** 1.4)
        zr = sgn * z_root
        ze = sgn * (z_edge + edge_bulge * (1.0 - v * v))
        if sgn > 0:
            sp_yz.append((zr, yr))
            ed_yz.append((ze, ye))
        else:
            sp_yz.append((ze, ye))
            ed_yz.append((zr, yr))
        th.append(th_root * (0.82 + 0.18 * (1.0 - abs(v))))
    add_blade_loft(mesh, sp_yz, ed_yz, th, uv_rect, fuller=0.18,
                   diamond_sharp=0.04 if sgn > 0 else 0.45, uv_follow_station=True)


def add_poly_head(mesh, center_xyz, r_eq, r_y, uv_body, uv_rib=None, n_lat=7, n_lon=8, facet_twist=True):
    """Sculpt a heavy faceted polyhedral / dodecahedral / studded war-head."""
    cx, cy, cz = center_xyz
    rings = []
    vs = np.linspace(-0.96, 0.96, n_lat)
    angs = np.linspace(0.0, 2.0 * math.pi, n_lon, endpoint=False)
    for idx, v in enumerate(vs):
        rr = r_eq * math.sqrt(max(0.04, 1.0 - v * v * 0.92))
        tw = (math.pi / n_lon) * (idx % 2) if facet_twist else 0.0
        ring = [[cx + rr * math.sin(a + tw), cy + v * r_y, cz + rr * math.cos(a + tw)] for a in angs]
        rings.append(ring)
    add_loft(mesh, rings, uv_body, cap0=True, cap1=True)
    if uv_rib is not None:
        add_torus_ring(mesh, center_xyz, r_eq * 0.99, 0.0045, 0.0045, uv_rib, axis='y', n_seg=n_lon)
        add_torus_ring(mesh, center_xyz, 0.5 * (r_eq + r_y) * 0.97, 0.0042, 0.0042, uv_rib, axis='x', n_seg=16)


def make_ribbon_or_plume_tassel(translation, l1, l2, uv_cord, uv_bead, uv_fringe,
                                n_strands=6, splay=0.032, ribbon_flat=False):
    """Build a 3-node Tassel_0 -> Tassel_0_tip decorative tassel, fur tail, or feather plume along local +Z."""
    m1 = SculptMesh()
    zs1 = np.linspace(-0.004, l1 + 0.004, 9)
    sweep_curve(m1, [[0.0018 * math.sin(3.0 * math.pi * z / max(0.02, l1)), 0.0, z] for z in zs1],
                0.0068, 0.0068, uv_cord, n_sides=10)
    sweep_curve(m1, [[0.0, 0.0, l1 - 0.020], [0.0, 0.0, l1 + 0.004]],
                [0.011, 0.015], [0.011, 0.015], uv_bead, n_sides=12)

    m2 = SculptMesh()
    sweep_curve(m2, [[0.0, 0.0, -0.004], [0.0, 0.0, 0.026], [0.0, 0.0, 0.044]],
                [0.014, 0.021, 0.016], [0.014, 0.021, 0.016], uv_bead, n_sides=12)
    for k in range(n_strands):
        ang = 2.0 * math.pi * k / float(n_strands)
        dx, dy = math.cos(ang), math.sin(ang)
        pts = [
            [0.007 * dx, 0.007 * dy, 0.036],
            [0.62 * splay * dx, 0.62 * splay * dy, 0.036 + 0.52 * (l2 - 0.036)],
            [splay * dx, splay * dy, l2],
        ]
        if ribbon_flat:
            sweep_curve(m2, pts, [0.010, 0.013, 0.004], [0.0028, 0.0030, 0.0015], uv_fringe, n_sides=8)
        else:
            sweep_curve(m2, pts, [0.0065, 0.0095, 0.0022], [0.0060, 0.0085, 0.0020], uv_fringe, n_sides=8)

    return {
        'translation': [float(x) for x in translation],
        'l1': float(l1),
        'l2': float(l2),
        'seg1': m1.finalize(),
        'seg2': m2.finalize(),
    }


def make_chain_tassel(translation, l1, l2, uv_chain, tip_builder_fn, z_chain_end_2=0.055,
                      link_r=0.013, wire_r=0.0042, n_links_1=5, n_links_2=2):
    """Build an articulated 3-node iron/brass chain along local +Z + custom war-head or censer tip!"""
    m1 = SculptMesh()
    # Swivel ring at z=0 + interlocked 90-degree chain links from 0..l1
    zs_link = np.linspace(0.014, l1 - 0.012, n_links_1)
    for idx, zc in enumerate(zs_link):
        ax = 'x' if idx % 2 == 0 else 'y'
        add_torus_ring(m1, [0.0, 0.0, zc], link_r, wire_r, wire_r, uv_chain, axis=ax, n_seg=14, n_sides=8)
    # Thin core tie rod inside links so zero visual gaps at grazing angles
    sweep_curve(m1, [[0.0, 0.0, 0.0], [0.0, 0.0, l1]], wire_r * 0.72, wire_r * 0.72, uv_chain, n_sides=8)

    m2 = SculptMesh()
    if n_links_2 > 0 and z_chain_end_2 > 0.015:
        zs2 = np.linspace(0.010, z_chain_end_2, n_links_2)
        for idx, zc in enumerate(zs2):
            ax = 'y' if idx % 2 == 0 else 'x'
            add_torus_ring(m2, [0.0, 0.0, zc], link_r, wire_r, wire_r, uv_chain, axis=ax, n_seg=14, n_sides=8)
        sweep_curve(m2, [[0.0, 0.0, 0.0], [0.0, 0.0, z_chain_end_2]], wire_r * 0.72, wire_r * 0.72, uv_chain, n_sides=8)
    tip_builder_fn(m2, z_chain_end_2, l2)

    return {
        'translation': [float(x) for x in translation],
        'l1': float(l1),
        'l2': float(l2),
        'seg1': m1.finalize(),
        'seg2': m2.finalize(),
    }


def make_entry(pid, label, kind, people, culture_label, subset, blade, support=None):
    e = {
        'id': pid,
        'label': label,
        'hand': 'R',
        'kind': kind,
        'glb': f'pieces/props/{pid}.glb',
        'grip': 'fist',
        'people': people,
        'culture_label': culture_label,
        'subset': subset,
        'src': SRC_TAG,
    }
    if support is not None:
        e['support'] = [round(float(x), 4) for x in support]
    if blade is not None:
        e['blade'] = [round(float(x), 4) for x in blade]
    return e


def finalize_exact_span(mesh, target_span, y_grip_keep=True):
    """Ensure exact Y bounding-box span while keeping [0,0,0] inside the grip."""
    P, N, UV, T = mesh.finalize()
    y_min, y_max = float(P[:, 1].min()), float(P[:, 1].max())
    cur = y_max - y_min
    if abs(cur - target_span) > 1e-4 and cur > 1e-4:
        s = target_span / cur
        P[:, 1] *= s
    return P, N, UV, T


# ==============================================================================
# 1. msh_rep_foundry_spontoon_halberd (iron_republic, spear, 2.08m)
# ==============================================================================
def build_01_rep_foundry_spontoon_halberd():
    atlas = PbrAtlas512()
    atlas.set_hero_base('armor.republic.cuirass_steel', tint=(0.94, 0.96, 1.00), contrast=1.18,
                        metallic=0.90, rough_bias=-0.26, repeat_y=2.2)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 235)
    rgh_im = Image.new('L', (256, 512), 68)
    hd = ImageDraw.Draw(hero_im)
    brass = (224, 184, 78, 245)
    dark_steel = (44, 48, 56, 220)
    hd.rectangle([108, 32, 148, 484], fill=dark_steel)
    # Republic foundry gear-roundel & NCO chevron cipher on axe/blade face
    cx, cy = 128, 290
    hd.ellipse([cx - 46, cy - 46, cx + 46, cy + 46], outline=brass, width=5)
    for k in range(12):
        a = 2.0 * math.pi * k / 12.0
        hd.line([(cx + 42 * math.cos(a), cy + 42 * math.sin(a)),
                 (cx + 56 * math.cos(a), cy + 56 * math.sin(a))], fill=brass, width=5)
    hd.polygon([(cx, cy - 28), (cx + 24, cy + 16), (cx - 24, cy + 16)], outline=brass, width=4)
    atlas.overlay_hero_art(hero_im, bump_strength=3.0, met_pil=met_im, rough_pil=rgh_im)

    uv_walnut = atlas.set_slot(0, 'wood.beam', tint=(0.52, 0.34, 0.22), contrast=1.20, rough_bias=-0.06)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.18, 0.98, 0.52), metallic=0.92, rough_bias=-0.28)
    uv_grip = atlas.set_slot(2, 'leather.foundry.pigskin', tint=(0.56, 0.32, 0.20), contrast=1.18)
    uv_steel = atlas.set_slot(3, 'metal.steel.hammered', tint=(0.90, 0.93, 0.98), metallic=0.90, rough_bias=-0.24)
    uv_trim = atlas.set_slot(4, 'republic/streltsy-ryasy-braid', tint=(1.05, 0.95, 0.85), contrast=1.2)

    m = SculptMesh()
    # Span: y = -0.72 .. +1.36 (2.08m)
    add_haft(m, -0.68, 0.90, 0.0175, 0.0155, uv_walnut, uv_grip=uv_grip, uv_band=uv_brass,
             grip_span=(-0.12, 0.12), bands=(-0.42, 0.48, 0.76, 0.88))
    # Brass conical butt shoe (-0.72 .. -0.65)
    sweep_curve(m, [[0.0, -0.72, 0.0], [0.0, -0.68, 0.0], [0.0, -0.64, 0.0]],
                [0.005, 0.019, 0.020], [0.005, 0.019, 0.020], uv_brass, n_sides=14)
    # Steel langet straps down shaft (+0.68 .. +0.92)
    for sx in (-1.0, 1.0):
        sweep_curve(m, [[sx * 0.015, 0.68, 0.0], [sx * 0.015, 0.91, 0.0]], 0.0045, 0.0065, uv_steel, n_sides=8)
    # Turned brass NCO spontoon crossbar with acorn finials (y = +0.905, z = -0.145 .. +0.145)
    zs_cb = np.linspace(-0.145, 0.145, 17)
    rcb = [0.010 + 0.006 * (abs(z) / 0.145) ** 2.2 if abs(z) < 0.132 else 0.004 for z in zs_cb]
    sweep_curve(m, [[0.0, 0.905, z] for z in zs_cb], rcb, rcb, uv_brass, n_sides=12)
    sweep_curve(m, [[0.0, 0.875, 0.0], [0.0, 0.935, 0.0]], [0.021, 0.019], [0.019, 0.017], uv_trim, n_sides=14)

    # Crescent foundry axe-bit facing +Z (y = +0.76 .. +0.99, z = +0.016 .. +0.168)
    add_axe_bit(m, y_mid=0.875, z_root=0.014, z_edge=0.152, h_root=0.11, h_edge=0.23,
                th_root=0.012, th_edge=0.002, uv_rect=PbrAtlas512.UV_HERO,
                beard_drop=0.025, horn_lift=0.025, edge_bulge=0.022, sgn=1.0)
    # Rear downward-curving armor-piercing fluke hook on -Z (y = +0.89 -> +0.78, z = -0.015 .. -0.142)
    hk_pts = [
        [0.0, 0.895, -0.012],
        [0.0, 0.880, -0.068],
        [0.0, 0.842, -0.116],
        [0.0, 0.785, -0.142],
    ]
    sweep_curve(m, hk_pts, [0.016, 0.013, 0.0085, 0.0020], [0.009, 0.0075, 0.0055, 0.0018], uv_steel, n_sides=10)

    # Ribbed leaf spontoon spearhead (+0.93 .. +1.36)
    ys_s = np.linspace(0.93, 1.36, 22)
    sp_s, ed_s, th_s = [], [], []
    for y in ys_s:
        u = (y - 0.93) / 0.43
        hw = 0.044 * math.sin(math.pi * (0.14 + 0.86 * u)) if u < 0.36 else 0.044 * ((max(0.0, 1.0 - (u - 0.36) / 0.64)) ** 0.82)
        hw = max(0.0012, hw)
        sp_s.append((-hw, y))
        ed_s.append((+hw, y))
        th_s.append(0.015 * (1.0 - 0.76 * u) + 0.0016)
    add_blade_loft(m, sp_s, ed_s, th_s, PbrAtlas512.UV_HERO, fuller=0.16, diamond_sharp=0.45)

    P, N, UV, T = finalize_exact_span(m, 2.08)
    entry = make_entry('msh_rep_foundry_spontoon_halberd', 'Republic Foundry NCO Spontoon-Halberd',
                       'spear', 'iron_republic', 'Iron Republic', 'Republic Arms',
                       blade=[0.76, 1.36], support=[0.0, 0.25, 0.0, 0.0, 0.58, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 2. msh_clan_ardent_lochaber_claymore (rustic_clansmen, sword, 1.48m)
# ==============================================================================
def build_02_clan_ardent_lochaber_claymore():
    atlas = PbrAtlas512()
    atlas.set_hero_base('metal.steel.hammered', tint=(0.90, 0.92, 0.96), contrast=1.22,
                        metallic=0.90, rough_bias=-0.26, repeat_y=2.8)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 232)
    rgh_im = Image.new('L', (256, 512), 66)
    hd = ImageDraw.Draw(hero_im)
    # Deep central highland fuller + falu/brass knotwork ricasso stamp
    hd.rectangle([104, 96, 152, 502], fill=(38, 42, 50, 218))
    hd.rectangle([82, 340, 96, 502], fill=(46, 50, 58, 190))
    hd.rectangle([160, 340, 174, 502], fill=(46, 50, 58, 190))
    for yk in range(380, 492, 26):
        hd.polygon([(128, yk), (144, yk + 12), (128, yk + 24), (112, yk + 12)],
                   outline=(212, 168, 72, 235), width=3)
    atlas.overlay_hero_art(hero_im, bump_strength=2.8, met_pil=met_im, rough_pil=rgh_im)

    uv_iron = atlas.set_slot(0, 'armor.lamellar.iron', tint=(0.72, 0.75, 0.80), metallic=0.86, rough_bias=-0.16)
    uv_falu = atlas.set_slot(1, 'leather.cuir_bouilli', tint=(0.78, 0.24, 0.18), contrast=1.22, rough_bias=-0.06)
    uv_tartan = atlas.set_slot(2, 'free-clans/falu-fir-check', tint=(1.05, 0.96, 0.92), contrast=1.2)
    uv_brass = atlas.set_slot(3, 'armor.lamellar.bronze', tint=(1.15, 0.94, 0.48), metallic=0.90, rough_bias=-0.26)

    m = SculptMesh()
    # Span: y = -0.34 .. +1.14 (1.48m Highland two-handed Claymore!)
    # Falu-red spirally ribbed leather two-handed grip (-0.27 .. +0.055)
    ys_g = np.linspace(-0.27, 0.055, 20)
    rgz = [0.0165 + 0.0035 * math.exp(-(((y + 0.09) / 0.05) ** 2)) + 0.0012 * math.sin(10 * math.pi * (y + 0.27) / 0.325) for y in ys_g]
    rgx = [r * 0.80 for r in rgz]
    sweep_curve(m, [[0.0, y, 0.0] for y in ys_g], rgz, rgx, uv_falu, n_sides=14)
    sweep_curve(m, [[0.0, -0.115, 0.0], [0.0, -0.075, 0.0]], 0.021, 0.017, uv_tartan, n_sides=14)

    # Forged iron wheel pommel (-0.34 .. -0.27) with raised brass central boss
    add_torus_ring(m, [0.0, -0.302, 0.0], 0.024, 0.009, 0.010, uv_iron, axis='x', n_seg=22, n_sides=10)
    sweep_curve(m, [[-0.016, -0.302, 0.0], [0.016, -0.302, 0.0]], 0.016, 0.016, uv_brass, n_sides=14)
    sweep_curve(m, [[0.0, -0.340, 0.0], [0.0, -0.322, 0.0]], [0.004, 0.011], [0.004, 0.011], uv_brass, n_sides=10)

    # Iconic forward-sloping Highland Claymore crossguard (+0.055 -> +0.165, z = +-0.195) + 4-ring QUATREFOIL terminals!
    sweep_curve(m, [[0.0, 0.046, 0.0], [0.0, 0.078, 0.0]], [0.024, 0.022], [0.017, 0.016], uv_iron, n_sides=12)
    # Central blade langets (+0.068 .. +0.175)
    for sx in (-1.0, 1.0):
        sweep_curve(m, [[sx * 0.008, 0.068, 0.0], [sx * 0.005, 0.175, 0.0]], [0.013, 0.004], [0.006, 0.003], uv_iron, n_sides=8)
    for sgn in (-1.0, 1.0):
        q_pts = [[0.0, 0.060, 0.0], [0.0, 0.112, sgn * 0.098], [0.0, 0.162, sgn * 0.192]]
        sweep_curve(m, q_pts, [0.013, 0.0095, 0.0075], [0.010, 0.0080, 0.0065], uv_iron, n_sides=10)
        # Quatrefoil 4-lobed open terminal cluster at each quillon tip!
        cy_q, cz_q = 0.174, sgn * 0.212
        for dy_l, dz_l in ((0.013, 0.0), (-0.013, 0.0), (0.0, 0.013 * sgn), (0.0, -0.013 * sgn)):
            add_torus_ring(m, [0.0, cy_q + dy_l, cz_q + dz_l], 0.0095, 0.0032, 0.0035, uv_iron, axis='x', n_seg=14, n_sides=8)
        sweep_curve(m, [[-0.006, cy_q, cz_q], [0.006, cy_q, cz_q]], 0.007, 0.007, uv_brass, n_sides=10)

    # Broad fullered greatsword blade (+0.062 .. +1.140)
    ys_b = np.linspace(0.062, 1.140, 34)
    sp_b, ed_b, th_b = [], [], []
    for y in ys_b:
        u = (y - 0.062) / 1.078
        hw = 0.034 * (1.0 - 0.24 * u)
        if u > 0.86:
            kt = (u - 0.86) / 0.14
            hw *= max(0.035, max(0.0, math.cos(0.5 * math.pi * min(1.0, kt))) ** 0.85)
        sp_b.append((-hw, y))
        ed_b.append((+hw, y))
        th_b.append(0.0095 * (1.0 - 0.50 * u) + 0.0015)
    add_blade_loft(m, sp_b, ed_b, th_b, PbrAtlas512.UV_HERO, fuller=0.28, diamond_sharp=0.28)

    P, N, UV, T = finalize_exact_span(m, 1.48)
    entry = make_entry('msh_clan_ardent_lochaber_claymore', 'Free-Clan Ardent Quatrefoil Claymore',
                       'sword', 'rustic_clansmen', 'Free Clans', 'Free Clan Arms',
                       blade=[0.07, 1.14], support=[0.0, -0.16, 0.0, 0.0, -0.16, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 3. msh_izani_crab_boarding_corvus_pike (izani, spear, 2.05m + crimson Tassel_0)
# ==============================================================================
def build_03_izani_crab_boarding_corvus_pike():
    atlas = PbrAtlas512()
    atlas.set_hero_base('metal.steel.hammered', tint=(0.86, 0.90, 0.96), contrast=1.22,
                        metallic=0.90, rough_bias=-0.26, repeat_y=2.4)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 230)
    rgh_im = Image.new('L', (256, 512), 70)
    hd = ImageDraw.Draw(hero_im)
    bronze_c = (216, 164, 72, 245)
    vermilion = (196, 44, 34, 238)
    hd.rectangle([112, 24, 144, 492], fill=(42, 46, 56, 210))
    hd.ellipse([78, 286, 178, 386], fill=vermilion, outline=bronze_c, width=5)
    hd.ellipse([102, 310, 154, 362], fill=bronze_c)
    atlas.overlay_hero_art(hero_im, bump_strength=3.0, met_pil=met_im, rough_pil=rgh_im)

    uv_ash = atlas.set_slot(0, 'wood.beam', tint=(0.62, 0.46, 0.30), contrast=1.18)
    uv_bronze = atlas.set_slot(1, 'metal.bronze.leafscale', tint=(1.12, 0.88, 0.48), metallic=0.88, rough_bias=-0.24)
    uv_crab = atlas.set_slot(2, 'beast-riders/crab-carapace-lacquer', tint=(1.10, 0.72, 0.46), contrast=1.2, metallic=0.45, rough_bias=-0.22)
    uv_leather = atlas.set_slot(3, 'leather.pteruges.studded', tint=(0.68, 0.36, 0.22), contrast=1.18)
    uv_crimson = atlas.set_slot(4, 'cloth.silk', tint=(0.92, 0.16, 0.16), contrast=1.2)

    m = SculptMesh()
    # Span: y = -0.72 .. +1.33 (2.05m)
    add_haft(m, -0.66, 0.84, 0.0175, 0.0155, uv_ash, uv_grip=uv_leather, uv_band=uv_bronze,
             grip_span=(-0.12, 0.12), bands=(-0.38, 0.44, 0.76))
    sweep_curve(m, [[0.0, -0.72, 0.0], [0.0, -0.65, 0.0]], [0.004, 0.019], [0.004, 0.019], uv_bronze, n_sides=12)

    # Sculpted cast-bronze Land-Crab claw socket (+0.82 .. +0.96, twin curved pincer jaws!)
    sweep_curve(m, [[0.0, 0.81, 0.0], [0.0, 0.86, 0.0], [0.0, 0.92, 0.0]],
                [0.019, 0.028, 0.022], [0.018, 0.025, 0.020], uv_crab, n_sides=14, flute_amp=0.10, flute_freq=6)
    for sgn in (-1.0, 1.0):
        claw = [
            [0.0, 0.845, sgn * 0.018],
            [0.0, 0.895, sgn * 0.048],
            [0.0, 0.955, sgn * 0.036],
            [0.0, 0.985, sgn * 0.016],
        ]
        sweep_curve(m, claw, [0.015, 0.018, 0.012, 0.005], [0.012, 0.014, 0.010, 0.004], uv_bronze, n_sides=10)

    # Heavy downward marine boarding CORVUS BEAK on +Z (+0.96 -> +0.79 out to z = +0.195!)
    beak_sp = [(0.014, 0.985), (0.075, 0.968), (0.138, 0.922), (0.182, 0.856), (0.196, 0.792)]
    beak_ed = [(0.014, 0.915), (0.062, 0.905), (0.112, 0.875), (0.156, 0.830), (0.192, 0.788)]
    add_blade_loft(m, beak_sp, beak_ed, [0.018, 0.016, 0.013, 0.009, 0.0025], PbrAtlas512.UV_HERO,
                   fuller=0.14, diamond_sharp=0.40, uv_follow_station=True)
    # Rear rigging/shield catch spur on -Z
    sweep_curve(m, [[0.0, 0.94, -0.014], [0.0, 0.96, -0.068], [0.0, 0.995, -0.095]],
                [0.014, 0.010, 0.0025], [0.010, 0.008, 0.0020], uv_bronze, n_sides=10)

    # Long armor-piercing 4-ribbed diamond boarding spike (+0.92 .. +1.33)
    ys_p = np.linspace(0.92, 1.33, 20)
    sp_p = [(-max(0.0012, 0.028 * (max(0.0, 1.0 - (y - 0.92) / 0.41)) ** 0.86), y) for y in ys_p]
    ed_p = [(+max(0.0012, 0.028 * (max(0.0, 1.0 - (y - 0.92) / 0.41)) ** 0.86), y) for y in ys_p]
    th_p = [0.024 * (1.0 - 0.84 * (y - 0.92) / 0.41) + 0.0015 for y in ys_p]
    add_blade_loft(m, sp_p, ed_p, th_p, PbrAtlas512.UV_HERO, fuller=0.05, diamond_sharp=0.52)

    tassel = make_ribbon_or_plume_tassel([0.0, 0.815, 0.022], 0.125, 0.195, uv_bronze, uv_bronze, uv_crimson, n_strands=7)
    P, N, UV, T = finalize_exact_span(m, 2.05)
    entry = make_entry('msh_izani_crab_boarding_corvus_pike', 'Izani Land-Crab Boarding Corvus Pike',
                       'spear', 'izani', 'Izani (Iziz)', 'Iziz Ornate',
                       blade=[0.79, 1.33], support=[0.0, 0.25, 0.0, 0.0, 0.56, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel


# ==============================================================================
# 4. msh_voth_azoth_macahuitl_greatsword (chichani, sword, 1.32m)
# ==============================================================================
def build_04_voth_azoth_macahuitl_greatsword():
    atlas = PbrAtlas512()
    atlas.set_hero_base('wood.totem.adzed', tint=(0.36, 0.20, 0.34), contrast=1.22, rough_bias=-0.10, repeat_y=2.4)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 45)
    rgh_im = Image.new('L', (256, 512), 110)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    rd = ImageDraw.Draw(rgh_im)
    purple = (88, 34, 118, 244)
    gold = (238, 192, 68, 250)
    obsidian_trim = (20, 20, 26, 240)
    # Purple-and-gold Azoth sun-diamond lacquer panels along hardwood core!
    hd.rectangle([34, 20, 222, 494], fill=purple, outline=gold, width=6)
    md.rectangle([34, 20, 222, 494], fill=60)
    for cy_d in (100, 210, 320, 430):
        pts_d = [(128, cy_d - 44), (184, cy_d), (128, cy_d + 44), (72, cy_d)]
        hd.polygon(pts_d, fill=obsidian_trim, outline=gold, width=4)
        md.polygon(pts_d, fill=190)
        rd.polygon(pts_d, fill=48)
        hd.ellipse([112, cy_d - 16, 144, cy_d + 16], fill=gold)
        md.ellipse([112, cy_d - 16, 144, cy_d + 16], fill=240)
    atlas.overlay_hero_art(hero_im, bump_strength=3.4, met_pil=met_im, rough_pil=rgh_im)

    uv_obs = atlas.set_slot(0, 'andaru/obsidian-tachylite-scale', tint=(0.48, 0.52, 0.64), contrast=1.35, metallic=0.45, rough_bias=-0.52)
    uv_gold = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.22, 0.98, 0.44), metallic=0.92, rough_bias=-0.30)
    uv_broc = atlas.set_slot(2, 'voth/blitrit-diamond-brocade', tint=(1.05, 0.92, 1.08), contrast=1.22)
    uv_wood = atlas.set_slot(3, 'wood.totem.adzed.b', tint=(0.40, 0.24, 0.22), contrast=1.2)

    m = SculptMesh()
    # Span: y = -0.28 .. +1.04 (1.32m Two-Handed Vothic Shock-Paddle Macahuitl!)
    add_haft(m, -0.24, 0.06, 0.0175, 0.0185, uv_wood, uv_grip=uv_broc, uv_band=uv_gold,
             grip_span=(-0.21, 0.04), bands=())
    # Stepped Mesoamerican sun-loop pommel (-0.28 .. -0.22) & stepped golden shoulder guard (+0.05 .. +0.09)
    add_torus_ring(m, [0.0, -0.256, 0.0], 0.023, 0.007, 0.008, uv_gold, axis='x', n_seg=16)
    sweep_curve(m, [[0.0, 0.058, -0.068], [0.0, 0.068, 0.0], [0.0, 0.058, +0.068]],
                [0.012, 0.020, 0.012], [0.012, 0.018, 0.012], uv_gold, n_sides=12)

    # Broad purple-and-gold sun-diamond hardwood paddle core (+0.075 .. +1.040)
    ys_p = np.linspace(0.075, 1.040, 28)
    sp_p, ed_p, th_p = [], [], []
    for y in ys_p:
        u = (y - 0.075) / 0.965
        hw = 0.044 + 0.018 * (u ** 0.72) if u < 0.88 else (0.044 + 0.018 * (0.88 ** 0.72)) * max(0.22, math.cos(0.5 * math.pi * (u - 0.88) / 0.12))
        sp_p.append((-hw, y))
        ed_p.append((+hw, y))
        th_p.append(0.022 * (1.0 - 0.20 * u))
    add_blade_loft(m, sp_p, ed_p, th_p, PbrAtlas512.UV_HERO, fuller=0.04, diamond_sharp=0.42)

    # 12 Prismatic black-obsidian shark-teeth (6 along +Z, 6 along -Z) seated in side mortises!
    y_teeth = np.linspace(0.165, 0.935, 6)
    for yt in y_teeth:
        u = (yt - 0.075) / 0.965
        hw = 0.044 + 0.018 * (min(0.88, u) ** 0.72)
        for sgn in (-1.0, 1.0):
            # Trapezoidal/shark-fin prismatic obsidian bladelet with razor bevel!
            sp_t, ed_t = [], []
            for dy in (-0.052, -0.036, 0.0, +0.036, +0.052):
                frac = 1.0 - (abs(dy) / 0.056) ** 2.2
                z_in = sgn * (hw - 0.006)
                z_out = sgn * (hw + 0.030 * max(0.18, frac))
                y_cur = yt + dy + (0.008 * frac)  # subtle aggressive forward shark-tooth rake!
                if sgn > 0:
                    sp_t.append((z_in, y_cur))
                    ed_t.append((z_out, y_cur))
                else:
                    sp_t.append((z_out, y_cur))
                    ed_t.append((z_in, y_cur))
            add_blade_loft(m, sp_t, ed_t, [0.006, 0.009, 0.010, 0.009, 0.006], uv_obs,
                           fuller=0.10, diamond_sharp=0.03 if sgn > 0 else 0.55)
            # Gold resin rivet clamping each obsidian tooth
            sweep_curve(m, [[-0.012, yt, sgn * (hw - 0.008)], [0.012, yt, sgn * (hw - 0.008)]],
                        0.005, 0.005, uv_gold, n_sides=8)

    P, N, UV, T = finalize_exact_span(m, 1.32)
    entry = make_entry('msh_voth_azoth_macahuitl_greatsword', 'Vothic Azoth Obsidian Macahuitl Greatsword',
                       'sword', 'chichani', 'Chichani (Voth)', 'Vothic Court Panoply',
                       blade=[0.08, 1.04], support=[0.0, -0.15, 0.0, 0.0, -0.15, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 5. msh_voth_drum_rivet_flail_maul (voth_arcologies, mace, 1.06m + Tassel_0 gear-ball!)
# ==============================================================================
def build_05_voth_drum_rivet_flail_maul():
    atlas = PbrAtlas512()
    atlas.set_hero_base('armor.salvage.tread_plate', tint=(0.68, 0.66, 0.64), contrast=1.25,
                        metallic=0.86, rough_bias=-0.12, repeat_y=2.5)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Yellow/black Drum hazard stripes & hot-rivet stencil on reinforced pipe collar
    for y_st in range(40, 220, 28):
        hd.polygon([(16, y_st), (240, y_st - 24), (240, y_st - 10), (16, y_st + 14)], fill=(218, 158, 32, 235))
    atlas.overlay_hero_art(hero_im, met_val=0.35, rough_val=0.52, bump_strength=2.8)

    uv_pipe = atlas.set_slot(0, 'metal.steel.hammered', tint=(0.58, 0.60, 0.64), metallic=0.88, rough_bias=-0.14)
    uv_rust = atlas.set_slot(1, 'bandits/shipbreaker-riveted-patchwork', tint=(0.88, 0.76, 0.68), metallic=0.72, rough_bias=-0.04)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.10, 0.86, 0.46), metallic=0.88, rough_bias=-0.22)
    uv_wrap = atlas.set_slot(3, 'cloth.cryo.elastomer', tint=(0.30, 0.28, 0.28), contrast=1.2)
    uv_gear = atlas.set_slot(4, 'armor.republic.cuirass_steel', tint=(0.76, 0.78, 0.84), metallic=0.92, rough_bias=-0.24)

    m = SculptMesh()
    # Reinforced steel-pipe haft spanning y = -0.32 .. +0.74 (1.06m Shaft!) so hand clearance is 100% safe!
    add_haft(m, -0.30, 0.68, 0.0185, 0.0205, uv_pipe, uv_grip=uv_wrap, uv_band=uv_brass,
             grip_span=(-0.16, 0.12), bands=(-0.22, 0.28, 0.48))
    # Heavy hexagonal pipe-cap pommel (-0.32 .. -0.27) & bolted steam-flange collars at +0.56 and +0.66
    sweep_curve(m, [[0.0, -0.32, 0.0], [0.0, -0.28, 0.0]], [0.024, 0.027], [0.024, 0.027], uv_brass, n_sides=6)
    sweep_curve(m, [[0.0, 0.50, 0.0], [0.0, 0.68, 0.0]], 0.024, 0.024, PbrAtlas512.UV_HERO, n_sides=14)
    for yf in (0.54, 0.65):
        add_torus_ring(m, [0.0, yf, 0.0], 0.032, 0.008, 0.009, uv_rust, axis='y', n_seg=12, tooth_amp=0.12, tooth_freq=6)
    # Forged top hoist-shackle eye (+0.68 .. +0.74)
    add_torus_ring(m, [0.0, 0.712, 0.006], 0.024, 0.0068, 0.0068, uv_gear, axis='x', n_seg=18, n_sides=10)

    # Dynamic 3-node Tassel_0 -> Tassel_0_tip: heavy iron hoist-chain + toothed steel gear-ball maul!
    def build_gear_ball(m2, z0, l2):
        zc = 0.5 * (z0 + l2)
        r_b = 0.056
        # Heavy riveted steel sphere core
        add_poly_head(m2, [0.0, 0.0, zc], r_b, r_b, uv_rust, uv_rib=uv_brass, n_lat=9, n_lon=12, facet_twist=False)
        # 3 orthogonal heavy toothed industrial transmission gear rings!
        add_torus_ring(m2, [0.0, 0.0, zc], r_b * 1.08, 0.015, 0.010, uv_gear, axis='z', n_seg=24, tooth_amp=0.22, tooth_freq=10)
        add_torus_ring(m2, [0.0, 0.0, zc], r_b * 1.05, 0.013, 0.009, uv_gear, axis='x', n_seg=24, tooth_amp=0.20, tooth_freq=10)
        # Terminal rivet spike at z = l2
        sweep_curve(m2, [[0.0, 0.0, zc + r_b * 0.85], [0.0, 0.0, l2 + 0.012]], [0.016, 0.003], [0.016, 0.003], uv_brass, n_sides=8)

    tassel = make_chain_tassel([0.0, 0.712, 0.026], l1=0.165, l2=0.215, uv_chain=uv_gear,
                               tip_builder_fn=build_gear_ball, z_chain_end_2=0.052, link_r=0.015, wire_r=0.0050, n_links_1=5, n_links_2=2)
    P, N, UV, T = finalize_exact_span(m, 1.06)
    entry = make_entry('msh_voth_drum_rivet_flail_maul', 'Drum Hoist-Chain Rivet & Gear Flail-Maul',
                       'mace', 'voth_arcologies', 'Drum & Torus Arcologies', 'Drum Scrap-Vothic Arms',
                       blade=[0.52, 0.74], support=[0.0, -0.15, 0.0, 0.0, 0.26, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel


# ==============================================================================
# 6. msh_xanadu_prism_zulfiqar_glaive (xanadu, spear, 1.96m + forked tip + silk Tassel_0)
# ==============================================================================
def build_06_xanadu_prism_zulfiqar_glaive():
    atlas = PbrAtlas512()
    atlas.set_hero_base('shumari/shamshir-watered-steel', tint=(0.92, 0.94, 1.00), contrast=1.25,
                        metallic=0.92, rough_bias=-0.30, repeat_y=2.4)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 240)
    rgh_im = Image.new('L', (256, 512), 54)
    hd = ImageDraw.Draw(hero_im)
    gold = (244, 204, 84, 252)
    opal = (128, 224, 232, 235)
    hd.rectangle([38, 48, 92, 496], fill=(38, 44, 58, 210))
    # Gilt Prismarchy 8-spoke wheel & arabesque vine along blade spine!
    for cy_w in (220, 340, 450):
        hd.ellipse([44, cy_w - 22, 88, cy_w + 22], outline=gold, width=3)
        hd.ellipse([58, cy_w - 8, 74, cy_w + 8], fill=opal)
    hd.line([(104, 80), (104, 492)], fill=gold, width=4)
    atlas.overlay_hero_art(hero_im, bump_strength=2.8, met_pil=met_im, rough_pil=rgh_im)

    uv_shaft = atlas.set_slot(0, 'xanadu/chahar-aina-damascened', tint=(1.04, 0.98, 0.88), metallic=0.84, rough_bias=-0.22)
    uv_gold = atlas.set_slot(1, 'xanadu/prismarchy-eight-spoke', tint=(1.16, 1.00, 0.62), metallic=0.90, rough_bias=-0.28)
    uv_broc = atlas.set_slot(2, 'xanadu/khalat-wheel-brocade', tint=(1.08, 0.98, 1.04), contrast=1.2)
    uv_opal = atlas.set_slot(3, 'xanadu/moonglass-opal', tint=(0.95, 1.05, 1.10), metallic=0.35, rough_bias=-0.42)
    uv_silk = atlas.set_slot(4, 'cloth.silk.shot', tint=(0.95, 0.32, 0.68), contrast=1.22)

    m = SculptMesh()
    # Span: y = -0.68 .. +1.28 (1.96m)
    add_haft(m, -0.63, 0.58, 0.017, 0.0155, uv_shaft, uv_grip=uv_broc, uv_band=uv_gold,
             grip_span=(-0.12, 0.14), bands=(-0.36, 0.36, 0.54))
    sweep_curve(m, [[0.0, -0.68, 0.0], [0.0, -0.62, 0.0]], [0.004, 0.020], [0.004, 0.020], uv_gold, n_sides=14)

    # Sculpted gilded lotus-petal guard cup (+0.57 .. +0.64)
    sweep_curve(m, [[0.0, 0.565, 0.0], [0.0, 0.600, 0.0], [0.0, 0.632, 0.0]],
                [0.018, 0.044, 0.032], [0.018, 0.036, 0.026], uv_gold, n_sides=16, flute_amp=0.16, flute_freq=8)
    add_torus_ring(m, [0.0, 0.595, 0.0], 0.028, 0.005, 0.005, uv_opal, axis='y', n_seg=18)

    # Curved pole-sabre body (+0.62 .. +1.08, +Z convex cutting edge!)
    ys_b = np.linspace(0.62, 1.08, 22)
    sp_b, ed_b, th_b = [], [], []
    for y in ys_b:
        u = (y - 0.62) / 0.46
        z_sp = -0.018 + 0.036 * (u ** 1.7)
        w = 0.044 + 0.014 * u
        sp_b.append((z_sp, y))
        ed_b.append((z_sp + w, y))
        th_b.append(0.011 * (1.0 - 0.25 * u))
    add_blade_loft(m, sp_b, ed_b, th_b, PbrAtlas512.UV_HERO, fuller=0.26, diamond_sharp=0.05, uv_follow_station=True)

    # Iconic FORKED TWIN-POINT ZULFIQAR TIP (+1.06 .. +1.28, crisp V-cleft splitting into two curved sabre points!)
    # Rear/upper tine (curves up to [z=+0.022, y=+1.28])
    ys_t = np.linspace(1.065, 1.280, 14)
    sp_1, ed_1, th_1 = [], [], []
    sp_2, ed_2, th_2 = [], [], []
    for y in ys_t:
        u = (y - 1.065) / 0.215
        w_t = max(0.0012, 0.024 * ((max(0.0, 1.0 - (u)) ** 0.80)))
        # Tine 1 (spine side -> upper twin point curving slightly toward -Z for a crisp dramatic Zulfiqar V-cleft!)
        z1_sp = 0.014 - 0.018 * (u ** 1.35)
        sp_1.append((z1_sp, y))
        ed_1.append((z1_sp + w_t, y))
        th_1.append(0.0082 * (1.0 - 0.72 * u) + 0.0012)
        # Tine 2 (+Z cutting edge side -> forward-swept twin point, separated by bold ~62mm V-gap!)
        z2_ed = 0.076 + 0.062 * (u ** 1.30)
        sp_2.append((z2_ed - w_t, y - 0.010 * u))
        ed_2.append((z2_ed, y - 0.010 * u))
        th_2.append(0.0082 * (1.0 - 0.72 * u) + 0.0012)
    add_blade_loft(m, sp_1, ed_1, th_1, PbrAtlas512.UV_HERO, fuller=0.16, diamond_sharp=0.20, uv_follow_station=True)
    add_blade_loft(m, sp_2, ed_2, th_2, PbrAtlas512.UV_HERO, fuller=0.16, diamond_sharp=0.06, uv_follow_station=True)

    tassel = make_ribbon_or_plume_tassel([0.0, 0.555, 0.022], 0.130, 0.205, uv_gold, uv_opal, uv_silk, n_strands=8)
    P, N, UV, T = finalize_exact_span(m, 1.96)
    entry = make_entry('msh_xanadu_prism_zulfiqar_glaive', 'Xanadu Prismarchy Zulfiqar Forked Glaive',
                       'spear', 'xanadu', 'Xanadu', 'Xanadu Arms',
                       blade=[0.62, 1.28], support=[0.0, 0.24, 0.0, 0.0, 0.48, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel


# ==============================================================================
# 7. msh_eternian_porcelain_monk_spade (eternian, spear, 1.98m)
# ==============================================================================
def build_07_eternian_porcelain_monk_spade():
    atlas = PbrAtlas512()
    atlas.set_hero_base('historians/procrastinator-bronze-etched', tint=(1.10, 0.94, 0.56), contrast=1.22,
                        metallic=0.88, rough_bias=-0.24, repeat_y=1.8)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 80)
    rgh_im = Image.new('L', (256, 512), 55)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    celadon = (148, 204, 188, 245)
    gold = (238, 198, 86, 250)
    # Celadon porcelain Censorate ward medallion inset on bronze spade shovel blade!
    hd.ellipse([64, 176, 192, 336], fill=celadon, outline=gold, width=6)
    md.ellipse([64, 176, 192, 336], fill=24)
    # Closed-Eye Ancestor seal inside celadon boss
    hd.arc([88, 236, 168, 276], start=10, end=170, fill=(28, 44, 42, 245), width=5)
    atlas.overlay_hero_art(hero_im, bump_strength=3.2, met_pil=met_im, rough_pil=rgh_im)

    uv_urushi = atlas.set_slot(0, 'armor.lamellar.urushi', tint=(0.24, 0.18, 0.20), contrast=1.18, rough_bias=-0.38)
    uv_celadon = atlas.set_slot(1, 'roof.tile.zsolnay.teal', tint=(0.82, 1.06, 0.96), contrast=1.08, rough_bias=-0.42)
    uv_bronze = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.16, 0.94, 0.50), metallic=0.90, rough_bias=-0.28)
    uv_damask = atlas.set_slot(3, 'eternian/closed-eye-ancestor-damask', tint=(1.04, 0.96, 0.92), contrast=1.2)

    m = SculptMesh()
    # Span: y = -0.76 .. +1.22 (1.98m Yueya-Chan Quarantine Monk's Spade!)
    add_haft(m, -0.58, 0.92, 0.0175, 0.0175, uv_urushi, uv_grip=uv_damask, uv_band=uv_celadon,
             grip_span=(-0.12, 0.14), bands=(-0.44, -0.26, 0.34, 0.56, 0.78))
    # Turned bronze & celadon lotus collars at both ends
    for yc in (-0.58, 0.92):
        sweep_curve(m, [[0.0, yc - 0.026, 0.0], [0.0, yc, 0.0], [0.0, yc + 0.026, 0.0]],
                    [0.019, 0.027, 0.019], [0.019, 0.027, 0.019], uv_bronze, n_sides=16)

    # +Y TOP: Broad flat bronze crescent-shovel spade head (+0.94 .. +1.22, z = -0.132 .. +0.132 with concave crescent rim!)
    ys_sp = np.linspace(0.94, 1.22, 20)
    sp_yz, ed_yz, th_sp = [], [], []
    for y in ys_sp:
        u = (y - 0.94) / 0.28
        # Neck flares smoothly into broad crescent shovel, flaring widest at top tips!
        hw = 0.024 + 0.112 * (u ** 0.58)
        sp_yz.append((-hw, y))
        ed_yz.append((+hw, y))
        th_sp.append(0.014 * (1.0 - 0.68 * u) + 0.0018)
    add_blade_loft(m, sp_yz, ed_yz, th_sp, PbrAtlas512.UV_HERO, fuller=0.12, diamond_sharp=0.10)
    # Sculpted upward-horned bronze shovel tips on +-Z up to y = +1.22 (accentuating concave yueya shovel lip!)
    for sgn in (-1.0, 1.0):
        sweep_curve(m, [[0.0, 1.15, sgn * 0.105], [0.0, 1.19, sgn * 0.128], [0.0, 1.225, sgn * 0.140]],
                    [0.012, 0.008, 0.002], [0.006, 0.004, 0.0015], uv_bronze, n_sides=8)

    # -Y BUTT: Downward/outward crescent-moon mutant-pinning fork (-0.59 .. -0.76, z = +-0.108)!
    for sgn in (-1.0, 1.0):
        pts_c = [
            [0.0, -0.595, 0.0],
            [0.0, -0.625, sgn * 0.056],
            [0.0, -0.685, sgn * 0.098],
            [0.0, -0.760, sgn * 0.108],
        ]
        sweep_curve(m, pts_c, [0.018, 0.015, 0.011, 0.0025], [0.011, 0.009, 0.007, 0.0020], uv_bronze, n_sides=10)

    P, N, UV, T = finalize_exact_span(m, 1.98)
    entry = make_entry('msh_eternian_porcelain_monk_spade', 'Eternian Celadon & Bronze Quarantine Monk-Spade',
                       'spear', 'eternian', 'Eternians', 'Eternian Arms',
                       blade=[0.94, 1.22], support=[0.0, 0.24, 0.0, 0.0, 0.56, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 8. msh_hayrant_yeti_boar_spear (hayrant, spear, 2.02m + fur Tassel_0)
# ==============================================================================
def build_08_hayrant_yeti_boar_spear():
    atlas = PbrAtlas512()
    atlas.set_hero_base('metal.bronze.leafscale', tint=(1.08, 0.86, 0.48), contrast=1.22,
                        metallic=0.88, rough_bias=-0.24, repeat_y=2.2)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 235)
    rgh_im = Image.new('L', (256, 512), 62)
    hd = ImageDraw.Draw(hero_im)
    silver = (232, 238, 245, 248)
    # Hayrant Ainu-inspired silver moreu whirlwind ribs down central mid-rib!
    hd.rectangle([110, 28, 146, 492], fill=(82, 58, 26, 220))
    for yc_s in (160, 270, 380):
        hd.ellipse([96, yc_s - 28, 160, yc_s + 28], outline=silver, width=4)
        hd.ellipse([114, yc_s - 10, 142, yc_s + 10], fill=silver)
    atlas.overlay_hero_art(hero_im, bump_strength=3.0, met_pil=met_im, rough_pil=rgh_im)

    uv_larch = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.42, 0.30, 0.22), contrast=1.22)
    uv_silver = atlas.set_slot(1, 'hayrant/ainu-silver-applique', tint=(1.06, 1.06, 1.10), metallic=0.78, rough_bias=-0.20)
    uv_bronze = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.12, 0.88, 0.46), metallic=0.90, rough_bias=-0.26)
    uv_fur = atlas.set_slot(3, 'fur.wolf', tint=(0.88, 0.82, 0.76), contrast=1.22)
    uv_hide = atlas.set_slot(4, 'leather.buckskin', tint=(0.58, 0.42, 0.30), contrast=1.18)

    m = SculptMesh()
    # Span: y = -0.70 .. +1.32 (2.02m)
    add_haft(m, -0.64, 0.86, 0.0185, 0.0165, uv_larch, uv_grip=uv_silver, uv_band=uv_bronze,
             grip_span=(-0.12, 0.13), bands=(-0.38, 0.42, 0.78), n_sides=8)
    sweep_curve(m, [[0.0, -0.70, 0.0], [0.0, -0.63, 0.0]], [0.004, 0.020], [0.004, 0.020], uv_bronze, n_sides=10)

    # Wide twin upturned Yeti/bear-stopping cross-lugs (+-Z out to +-0.148 at y = +0.86..+0.935)!
    sweep_curve(m, [[0.0, 0.835, 0.0], [0.0, 0.900, 0.0]], [0.022, 0.024], [0.020, 0.022], uv_bronze, n_sides=12)
    for sgn in (-1.0, 1.0):
        lug = [[0.0, 0.868, 0.0], [0.0, 0.882, sgn * 0.078], [0.0, 0.932, sgn * 0.146]]
        sweep_curve(m, lug, [0.016, 0.013, 0.004], [0.011, 0.009, 0.003], uv_bronze, n_sides=10)

    # Broad heavy mid-ribbed bronze leaf spearhead (+0.89 .. +1.32)
    ys_b = np.linspace(0.89, 1.32, 22)
    sp_b, ed_b, th_b = [], [], []
    for y in ys_b:
        u = (y - 0.89) / 0.43
        hw = 0.056 * math.sin(math.pi * (0.15 + 0.85 * u)) if u < 0.34 else 0.056 * ((max(0.0, 1.0 - (u - 0.34) / 0.66)) ** 0.80)
        hw = max(0.0014, hw)
        sp_b.append((-hw, y))
        ed_b.append((+hw, y))
        th_b.append(0.018 * (1.0 - 0.76 * u) + 0.0018)
    add_blade_loft(m, sp_b, ed_b, th_b, PbrAtlas512.UV_HERO, fuller=0.14, diamond_sharp=0.48)

    tassel = make_ribbon_or_plume_tassel([0.0, 0.835, 0.023], 0.120, 0.210, uv_hide, uv_bronze, uv_fur, n_strands=8, splay=0.038)
    P, N, UV, T = finalize_exact_span(m, 2.02)
    entry = make_entry('msh_hayrant_yeti_boar_spear', 'Hayrant Winged Bronze Yeti-Stopping Boar-Spear',
                       'spear', 'hayrant', 'Hayrant', 'Hayrant Arms',
                       blade=[0.87, 1.32], support=[0.0, 0.25, 0.0, 0.0, 0.56, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel


# ==============================================================================
# 9. msh_timpar_copper_war_spear (timpar_kuran, spear, 2.00m + cedar-bark Tassel_0)
# ==============================================================================
def build_09_timpar_copper_war_spear():
    atlas = PbrAtlas512()
    # Cold-hammered native salmon-orange copper with hammered verdigris mid-channel & formline crest!
    atlas.set_hero_base('dalab/cahokia-copper-repousse', tint=(1.18, 0.68, 0.46), contrast=1.25,
                        metallic=0.88, rough_bias=-0.24, repeat_y=2.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 215)
    rgh_im = Image.new('L', (256, 512), 78)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    verdigris = (64, 146, 122, 185)
    cinnabar = (198, 42, 32, 242)
    soot = (24, 22, 24, 245)
    hd.rectangle([106, 48, 150, 488], fill=verdigris)
    md.rectangle([106, 48, 150, 488], fill=95)
    # Timpar Northwest-Coast ovoid eye motif at broad base of native copper leaf blade!
    hd.rounded_rectangle([74, 336, 182, 432], radius=28, fill=cinnabar, outline=soot, width=6)
    hd.ellipse([98, 360, 158, 408], fill=soot)
    hd.ellipse([116, 372, 140, 396], fill=(228, 142, 96, 250))
    atlas.overlay_hero_art(hero_im, bump_strength=3.2, met_pil=met_im, rough_pil=rgh_im)

    uv_cedar = atlas.set_slot(0, 'wood.totem.adzed.b', tint=(0.58, 0.42, 0.30), contrast=1.22)
    uv_rawhide = atlas.set_slot(1, 'fibre.rope', tint=(0.88, 0.72, 0.42), contrast=1.24)
    uv_cinnabar = atlas.set_slot(2, 'shumari/urushi-crimson-lamellar', tint=(1.08, 0.34, 0.26), contrast=1.18, rough_bias=-0.22)
    uv_bark = atlas.set_slot(3, 'cloth.bark.cedar', tint=(0.94, 0.74, 0.44), contrast=1.22)
    uv_form = atlas.set_slot(4, 'timpar/formline-crest', tint=(1.04, 0.98, 0.94), contrast=1.2)

    m = SculptMesh()
    # Span: y = -0.70 .. +1.30 (2.00m Reference Photo 2 natural veilcedar pole + rawhide-lashed native copper leaf head!)
    ys_s = np.linspace(-0.70, 0.88, 26)
    pts_s = [[0.0022 * math.sin(2.2 * math.pi * (y + 0.70) / 1.58), y, 0.0025 * math.cos(1.7 * math.pi * (y + 0.70) / 1.58)] for y in ys_s]
    rs_s = [0.0145 + 0.0038 * math.sin(math.pi * (y + 0.70) / 1.58) for y in ys_s]
    sweep_curve(m, pts_s, rs_s, [r * 0.95 for r in rs_s], uv_cedar, n_sides=12)
    # Formline grip wrap around [0,0,0]
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(-0.11, 0.11, 10)], 0.0195, 0.0185, uv_form, n_sides=12)
    # Cinnabar collar (+0.76..+0.81) + thick criss-crossed yellow-cedar rawhide neck lashing (+0.80..+0.90)
    sweep_curve(m, [[0.0, 0.76, 0.0], [0.0, 0.81, 0.0]], 0.0205, 0.0205, uv_cinnabar, n_sides=14)
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(0.805, 0.900, 10)], 0.0225, 0.0210, uv_rawhide,
                n_sides=14, flute_amp=0.08, flute_freq=7)

    # Broad leaf-shaped cold-hammered native copper spearhead with twin basal barbs (+0.88 .. +1.30)
    ys_c = np.linspace(0.885, 1.300, 24)
    sp_c, ed_c, th_c = [], [], []
    for y in ys_c:
        u = (y - 0.885) / 0.415
        if u < 0.16:
            hw = 0.016 + 0.040 * (u / 0.16) ** 0.7
        elif u < 0.42:
            hw = 0.056 * (0.94 + 0.06 * math.sin(math.pi * (u - 0.16) / 0.26))
        else:
            hw = 0.056 * ((max(0.0, 1.0 - (u - 0.42) / 0.58)) ** 0.84)
        hw = max(0.0012, hw)
        sp_c.append((-hw, y))
        ed_c.append((+hw, y))
        th_c.append(0.0135 * (1.0 - 0.74 * u) + 0.0014)
    add_blade_loft(m, sp_c, ed_c, th_c, PbrAtlas512.UV_HERO, fuller=0.12, diamond_sharp=0.38)
    # Twin basal copper barbs sweeping slightly downward at y = +0.93 -> +0.895
    for sgn in (-1.0, 1.0):
        sweep_curve(m, [[0.0, 0.945, sgn * 0.038], [0.0, 0.895, sgn * 0.058]], [0.009, 0.002], [0.005, 0.0015],
                    PbrAtlas512.UV_HERO, n_sides=8)

    # Dynamic Tassel_0 shredded yellow-cedar & cinnabar bark ribbons hanging below rawhide neck!
    tassel = make_ribbon_or_plume_tassel([0.0, 0.815, 0.022], 0.125, 0.215, uv_rawhide, uv_cinnabar, uv_bark,
                                         n_strands=6, splay=0.036, ribbon_flat=True)
    P, N, UV, T = finalize_exact_span(m, 2.00)
    entry = make_entry('msh_timpar_copper_war_spear', 'Timpar-Kuran Veilcedar & Native-Copper War Spear',
                       'spear', 'timpar_kuran', 'Timpar-Kuran', 'Timpar-Kuran Arms',
                       blade=[0.88, 1.30], support=[0.0, 0.25, 0.0, 0.0, 0.56, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel


# ==============================================================================
# 10. msh_hueru_flensing_pole_cleaver (hueru_kuran, spear, 1.92m)
# ==============================================================================
def build_10_hueru_flensing_pole_cleaver():
    atlas = PbrAtlas512()
    atlas.set_hero_base('hueru-kuran/baleen-nephrite-lamellar', tint=(0.46, 1.12, 0.72), contrast=1.22,
                        metallic=0.16, rough_bias=-0.42, repeat_y=2.2)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 35)
    rgh_im = Image.new('L', (256, 512), 48)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    bronze = (208, 162, 74, 248)
    pale_jade = (168, 236, 192, 185)
    # Cast-bronze spine clamp along x=0..68 & gleaming translucent emerald-nephrite bevel along x=175..255!
    hd.rectangle([0, 0, 68, 512], fill=bronze)
    md.rectangle([0, 0, 68, 512], fill=232)
    hd.rectangle([176, 0, 255, 512], fill=pale_jade)
    for yk in range(60, 460, 76):
        hd.ellipse([18, yk - 18, 54, yk + 18], fill=(34, 88, 62, 240), outline=(242, 214, 128, 250), width=3)
    atlas.overlay_hero_art(hero_im, bump_strength=3.0, met_pil=met_im, rough_pil=rgh_im)

    uv_wood = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.44, 0.32, 0.24), contrast=1.2)
    uv_whalebone = atlas.set_slot(1, 'khaayken/ivory-bog-iron-lamellar', tint=(1.12, 1.08, 0.96), contrast=0.88, rough_bias=-0.24)
    uv_baleen = atlas.set_slot(2, 'hueru-kuran/moreu-orca-border', tint=(1.04, 1.00, 0.98), contrast=1.2)
    uv_bronze = atlas.set_slot(3, 'metal.bronze.leafscale', tint=(1.12, 0.88, 0.48), metallic=0.88, rough_bias=-0.26)

    m = SculptMesh()
    # Span: y = -0.66 .. +1.26 (1.92m Whale-Flensing Naginata Cleaver!)
    add_haft(m, -0.60, 0.66, 0.0175, 0.0165, uv_wood, uv_grip=uv_baleen, uv_band=uv_whalebone,
             grip_span=(-0.12, 0.14), bands=(-0.38, 0.34, 0.56))
    # Carved whalebone butt fluke (-0.66 .. -0.59) & bronze/whalebone guard bolster (+0.65 .. +0.70)
    sweep_curve(m, [[0.0, -0.66, 0.0], [0.0, -0.60, 0.0]], [0.006, 0.021], [0.006, 0.019], uv_whalebone, n_sides=12)
    sweep_curve(m, [[0.0, 0.665, -0.048], [0.0, 0.675, 0.0], [0.0, 0.665, +0.056]],
                [0.011, 0.022, 0.012], [0.011, 0.019, 0.011], uv_bronze, n_sides=12)

    # Sweeping single-edged emerald-nephrite & cast-bronze cleaver blade (+0.68 .. +1.26, +Z cutting edge!)
    ys_n = np.linspace(0.68, 1.26, 28)
    sp_n, ed_n, th_n = [], [], []
    for y in ys_n:
        u = (y - 0.68) / 0.58
        z_sp = -0.018 + 0.042 * (u ** 2.1)
        w = 0.048 + 0.026 * math.sin(math.pi * min(1.0, 0.15 + 0.78 * u))
        if u > 0.84:
            kt = (u - 0.84) / 0.16
            w *= max(0.05, (1.0 - kt ** 1.35))
        sp_n.append((z_sp, y))
        ed_n.append((z_sp + w, y))
        th_n.append(0.014 * (1.0 - 0.42 * u) + 0.002)
    add_blade_loft(m, sp_n, ed_n, th_n, PbrAtlas512.UV_HERO, fuller=0.14, diamond_sharp=0.04, uv_follow_station=True)
    # Cast-bronze reinforcing spine bar along -Z back of nephrite blade!
    sp_bar = [[0.0, y, -0.018 + 0.042 * (((y - 0.68) / 0.58) ** 2.1) + 0.005] for y in np.linspace(0.68, 1.18, 16)]
    sweep_curve(m, sp_bar, [0.009 * (1.0 - 0.45 * i / 15.0) for i in range(16)],
                [0.0095 * (1.0 - 0.45 * i / 15.0) for i in range(16)], uv_bronze, n_sides=10)

    P, N, UV, T = finalize_exact_span(m, 1.92)
    entry = make_entry('msh_hueru_flensing_pole_cleaver', 'Hueru-Kuran Nephrite & Bronze Whale-Flensing Naginata',
                       'spear', 'hueru_kuran', 'Hueru-Kuran', 'Hueru-Kuran Arms',
                       blade=[0.68, 1.26], support=[0.0, 0.24, 0.0, 0.0, 0.52, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 11. msh_painted_bullroarer_lance (painted_men, spear, 2.04m + bullroarer Tassel_0!)
# ==============================================================================
def build_11_painted_bullroarer_lance():
    atlas = PbrAtlas512()
    atlas.set_hero_base('painted/rarrk-bark', tint=(1.06, 0.96, 0.88), contrast=1.26, repeat_y=2.2)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    ochre_red = (188, 54, 28, 242)
    pipeclay = (244, 238, 224, 250)
    yellow_ochre = (224, 168, 48, 240)
    charcoal = (26, 22, 20, 245)
    # Sacred concentric ancestor waterhole circles & cross-hatched rarrk lines for bullroarer slat & lance head!
    for cy_c in (140, 256, 372):
        hd.ellipse([68, cy_c - 48, 188, cy_c + 48], fill=ochre_red, outline=pipeclay, width=5)
        hd.ellipse([88, cy_c - 28, 168, cy_c + 28], outline=yellow_ochre, width=4)
        hd.ellipse([108, cy_c - 12, 148, cy_c + 12], fill=charcoal, outline=pipeclay, width=3)
    for y_d in range(36, 486, 22):
        hd.ellipse([22, y_d - 4, 30, y_d + 4], fill=pipeclay)
        hd.ellipse([226, y_d - 4, 234, y_d + 4], fill=pipeclay)
    atlas.overlay_hero_art(hero_im, met_val=0.02, rough_val=0.62, bump_strength=3.2)

    uv_mulga = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.42, 0.22, 0.14), contrast=1.25)
    uv_resin = atlas.set_slot(1, 'stone.obsidian.pancake_flaked', tint=(0.26, 0.22, 0.18), contrast=1.1, rough_bias=-0.15)
    uv_quartz = atlas.set_slot(2, 'plaster.ganch.carved', tint=(0.98, 0.98, 1.00), contrast=0.85, rough_bias=-0.40)
    uv_cord = atlas.set_slot(3, 'fibre.rope', tint=(0.42, 0.30, 0.24), contrast=1.2)

    m = SculptMesh()
    # Span: y = -0.72 .. +1.32 (2.04m)
    add_haft(m, -0.72, 0.86, 0.0155, 0.0145, uv_mulga, uv_grip=PbrAtlas512.UV_HERO, uv_band=uv_cord,
             grip_span=(-0.12, 0.12), bands=(-0.38, 0.42, 0.78))
    # Black spinifex-resin mastic bulge at socket (+0.82 .. +0.94)
    sweep_curve(m, [[0.0, 0.82, 0.0], [0.0, 0.87, 0.0], [0.0, 0.93, 0.0]],
                [0.016, 0.024, 0.018], [0.016, 0.022, 0.016], uv_resin, n_sides=12)

    # Fire-hardened mulga thrusting point (+0.88 .. +1.32) with 5 pairs of carved wooden barbs & white quartz microlith flakes!
    sweep_curve(m, [[0.0, y, 0.0] for y in np.linspace(0.88, 1.32, 16)],
                [max(0.002, 0.019 * (max(0.0, 1.0 - (i / 15.0)) ** 0.82)) for i in range(16)],
                [max(0.002, 0.014 * (max(0.0, 1.0 - (i / 15.0)) ** 0.82)) for i in range(16)], uv_mulga, n_sides=10)
    for yb in (0.95, 1.03, 1.11, 1.18, 1.24):
        u = (yb - 0.88) / 0.44
        span_z = 0.038 * (1.0 - 0.42 * u)
        for sgn in (-1.0, 1.0):
            # Swept-back mulga barb + gleaming white quartz flake inset!
            sweep_curve(m, [[0.0, yb + 0.024, sgn * 0.006], [0.0, yb - 0.018, sgn * span_z]],
                        [0.0075, 0.0016], [0.0050, 0.0014], uv_mulga, n_sides=8)
            sweep_curve(m, [[0.0, yb + 0.008, sgn * 0.012], [0.0, yb + 0.028, sgn * (span_z * 0.78)]],
                        [0.009, 0.0014], [0.0032, 0.0010], uv_quartz, n_sides=6)

    # Dynamic Tassel_0: twisted hair-string (l1=0.125) + flat lenticular carved rarrk-painted BULLROARER SLAT (l2=0.225)!
    m1 = SculptMesh()
    sweep_curve(m1, [[0.0, 0.0, z] for z in np.linspace(0.0, 0.125, 8)], 0.0042, 0.0042, uv_cord, n_sides=8)
    m2 = SculptMesh()
    # Flat lenticular bullroarer slat along +Z (z = 0.0 .. 0.225, wide in Y, thin in X — so add_loft or sweep_curve!)
    zs_br = np.linspace(0.0, 0.225, 16)
    ry_br = [max(0.002, 0.028 * math.sin(math.pi * (0.06 + 0.90 * z / 0.225))) for z in zs_br]
    rx_br = [0.0055 * math.sin(math.pi * (0.10 + 0.85 * z / 0.225)) + 0.0012 for z in zs_br]
    sweep_curve(m2, [[0.0, 0.0, z] for z in zs_br], ry_br, rx_br, PbrAtlas512.UV_HERO, n_sides=12)
    tassel = {
        'translation': [0.0, 0.835, 0.022],
        'l1': 0.125,
        'l2': 0.225,
        'seg1': m1.finalize(),
        'seg2': m2.finalize(),
    }

    P, N, UV, T = finalize_exact_span(m, 2.04)
    entry = make_entry('msh_painted_bullroarer_lance', 'Payntja-Mana Quartz-Barbed Bullroarer Lance',
                       'spear', 'painted_men', 'Painted Men', 'Payntja-Mana Arms',
                       blade=[0.88, 1.32], support=[0.0, 0.25, 0.0, 0.0, 0.56, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel


# ==============================================================================
# 12. msh_dasri_camel_lance (dasri, spear, 2.16m + sadu & ostrich-plume Tassel_0!)
# ==============================================================================
def build_12_dasri_camel_lance():
    atlas = PbrAtlas512()
    atlas.set_hero_base('shumari/shamshir-watered-steel', tint=(0.94, 0.96, 1.00), contrast=1.22,
                        metallic=0.92, rough_bias=-0.30, repeat_y=2.2)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 238)
    rgh_im = Image.new('L', (256, 512), 58)
    hd = ImageDraw.Draw(hero_im)
    hd.rectangle([104, 36, 152, 492], fill=(44, 48, 58, 200))
    for yk in range(360, 484, 32):
        hd.polygon([(128, yk), (156, yk + 14), (128, yk + 28), (100, yk + 14)],
                   outline=(232, 188, 76, 248), width=3)
    atlas.overlay_hero_art(hero_im, bump_strength=2.6, met_pil=met_im, rough_pil=rgh_im)

    uv_bamboo = atlas.set_slot(0, 'wood.beam', tint=(0.82, 0.66, 0.38), contrast=1.18, rough_bias=-0.12)
    uv_sadu = atlas.set_slot(1, 'dasri/sadu-desert-horn', tint=(1.08, 0.94, 0.90), contrast=1.24)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.18, 0.96, 0.48), metallic=0.92, rough_bias=-0.28)
    uv_plume = atlas.set_slot(3, 'plumage.feathers.raptor', tint=(1.15, 1.12, 1.08), contrast=0.95)
    uv_crimson = atlas.set_slot(4, 'cloth.wool', tint=(0.88, 0.16, 0.16), contrast=1.2)

    m = SculptMesh()
    # Span: y = -0.78 .. +1.38 (2.16m Bamboo-Nodule Desert Outrider Cavalry Lance!)
    add_haft(m, -0.60, 1.02, 0.0170, 0.0145, uv_bamboo, uv_grip=uv_sadu, uv_band=uv_brass,
             grip_span=(-0.14, 0.16), bands=(-0.34, 0.48, 0.96), bamboo_step=0.22)
    # Turned brass balance bulb & long counter-butt spike (-0.78 .. -0.58)
    sweep_curve(m, [[0.0, -0.78, 0.0], [0.0, -0.66, 0.0], [0.0, -0.61, 0.0], [0.0, -0.58, 0.0]],
                [0.0025, 0.012, 0.026, 0.018], [0.0025, 0.012, 0.026, 0.018], uv_brass, n_sides=14)
    # Sadu-woven wool pennant sleeve below socket (+0.92 .. +1.02)
    sweep_curve(m, [[0.0, 0.92, 0.0], [0.0, 1.02, 0.0]], 0.020, 0.020, uv_sadu, n_sides=14)

    # Hollow-ground 4-faced steel diamond cavalry head (+1.02 .. +1.38)
    ys_h = np.linspace(1.02, 1.38, 20)
    sp_h, ed_h, th_h = [], [], []
    for y in ys_h:
        u = (y - 1.02) / 0.36
        hw = 0.032 * math.sin(math.pi * (0.18 + 0.82 * u)) if u < 0.28 else 0.032 * ((max(0.0, 1.0 - (u - 0.28) / 0.72)) ** 0.84)
        hw = max(0.0012, hw)
        sp_h.append((-hw, y))
        ed_h.append((+hw, y))
        th_h.append(0.024 * (1.0 - 0.82 * u) + 0.0014)
    add_blade_loft(m, sp_h, ed_h, th_h, PbrAtlas512.UV_HERO, fuller=0.28, diamond_sharp=0.52)

    # Crimson/black sadu cord + billowing ostrich-plume Tassel_0!
    tassel = make_ribbon_or_plume_tassel([0.0, 0.965, 0.021], 0.125, 0.220, uv_crimson, uv_sadu, uv_plume,
                                         n_strands=9, splay=0.044)
    P, N, UV, T = finalize_exact_span(m, 2.16)
    entry = make_entry('msh_dasri_camel_lance', 'Dasri Bamboo-Nodule & Ostrich-Plume Camel Lance',
                       'spear', 'dasri', 'Dasri Confederacy', 'Dasri Arms',
                       blade=[1.02, 1.38], support=[0.0, 0.26, 0.0, 0.0, 0.62, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel


# ==============================================================================
# 13. msh_tabisti_champi_halberd (tabisti, spear, 1.94m + dyed reed Tassel_0!)
# ==============================================================================
def build_13_tabisti_champi_halberd():
    atlas = PbrAtlas512()
    atlas.set_hero_base('metal.bronze.leafscale', tint=(1.14, 0.88, 0.44), contrast=1.22,
                        metallic=0.90, rough_bias=-0.26, repeat_y=2.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 180)
    rgh_im = Image.new('L', (256, 512), 64)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    turq = (42, 196, 188, 248)
    gold = (242, 202, 82, 250)
    # Stepped Inka-Amazigh chakana turquoise inlay on cast-bronze crescent axe blade!
    cx, cy = 136, 256
    for w_s, h_s in ((64, 24), (42, 46), (24, 64)):
        hd.rectangle([cx - w_s, cy - h_s, cx + w_s, cy + h_s], fill=turq, outline=gold, width=3)
        md.rectangle([cx - w_s, cy - h_s, cx + w_s, cy + h_s], fill=32)
    hd.ellipse([cx - 14, cy - 14, cx + 14, cy + 14], fill=gold)
    atlas.overlay_hero_art(hero_im, bump_strength=3.2, met_pil=met_im, rough_pil=rgh_im)

    uv_wood = atlas.set_slot(0, 'wood.beam', tint=(0.56, 0.36, 0.22), contrast=1.2)
    uv_turq = atlas.set_slot(1, 'kimr/turquoise-spondylus-mosaic', tint=(0.82, 1.12, 1.08), contrast=1.2, rough_bias=-0.28)
    uv_uncu = atlas.set_slot(2, 'tabisti/chakana-tocapu-uncu', tint=(1.06, 0.96, 0.92), contrast=1.22)
    uv_bronze = atlas.set_slot(3, 'armor.lamellar.bronze', tint=(1.16, 0.92, 0.46), metallic=0.90, rough_bias=-0.26)
    uv_reed = atlas.set_slot(4, 'straw.reed.plaited', tint=(0.98, 0.36, 0.28), contrast=1.22)

    m = SculptMesh()
    # Span: y = -0.68 .. +1.26 (1.94m)
    add_haft(m, -0.62, 0.90, 0.0175, 0.0160, uv_wood, uv_grip=uv_uncu, uv_band=uv_turq,
             grip_span=(-0.12, 0.13), bands=(-0.38, 0.28, 0.56, 0.80))
    sweep_curve(m, [[0.0, -0.68, 0.0], [0.0, -0.61, 0.0]], [0.005, 0.020], [0.005, 0.020], uv_bronze, n_sides=12)

    # Iconic 6-pointed cast-bronze CHAMPI morning-star ring (+0.90 .. +1.02) fused with +Z crescent axe blade!
    sweep_curve(m, [[0.0, 0.88, 0.0], [0.0, 0.96, 0.0], [0.0, 1.04, 0.0]],
                [0.022, 0.044, 0.022], [0.022, 0.044, 0.022], uv_bronze, n_sides=16)
    # 5 heavy conical bronze star-points around -Z and +-X (leaving +Z sector fused into the crescent axe bit!)
    for k in range(6):
        ang = 2.0 * math.pi * k / 6.0  # k=0 is +Z (axe bit!)
        if k == 0:
            continue
        dx, dz = math.sin(ang), math.cos(ang)
        sweep_curve(m, [[0.028 * dx, 0.96, 0.028 * dz], [0.092 * dx, 0.96, 0.092 * dz]],
                    [0.022, 0.003], [0.022, 0.003], uv_bronze, n_sides=8)
    # Fused +Z crescent bronze axe blade (+0.85 .. +1.07, z = +0.028 .. +0.168)
    add_axe_bit(m, y_mid=0.96, z_root=0.026, z_edge=0.154, h_root=0.095, h_edge=0.22,
                th_root=0.014, th_edge=0.002, uv_rect=PbrAtlas512.UV_HERO,
                beard_drop=0.020, horn_lift=0.020, edge_bulge=0.024, sgn=1.0)
    # Top bronze leaf spearhead (+1.03 .. +1.26)
    ys_t = np.linspace(1.03, 1.26, 16)
    sp_t = [(-max(0.0012, 0.028 * (max(0.0, 1.0 - (y - 1.03) / 0.23)) ** 0.82), y) for y in ys_t]
    ed_t = [(+max(0.0012, 0.028 * (max(0.0, 1.0 - (y - 1.03) / 0.23)) ** 0.82), y) for y in ys_t]
    th_t = [0.015 * (1.0 - 0.78 * (y - 1.03) / 0.23) + 0.0015 for y in ys_t]
    add_blade_loft(m, sp_t, ed_t, th_t, PbrAtlas512.UV_HERO, fuller=0.12, diamond_sharp=0.45)

    tassel = make_ribbon_or_plume_tassel([0.0, 0.845, 0.022], 0.125, 0.205, uv_turq, uv_bronze, uv_reed, n_strands=7)
    P, N, UV, T = finalize_exact_span(m, 1.94)
    entry = make_entry('msh_tabisti_champi_halberd', 'Tabisti Turquoise-Inlaid Bronze Champi Halberd',
                       'spear', 'tabisti', 'Tabisti', 'Tabisti Arms',
                       blade=[0.85, 1.26], support=[0.0, 0.24, 0.0, 0.0, 0.56, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel


# ==============================================================================
# 14. msh_jimjam_pata_gauntlet_sword (jimjam, sword, 1.18m — transverse grip [0,0,0], forearm hood -0.32m, blade +0.86m)
# ==============================================================================
def build_14_jimjam_pata_gauntlet_sword():
    atlas = PbrAtlas512()
    atlas.set_hero_base('shumari/shamshir-watered-steel', tint=(0.92, 0.95, 1.00), contrast=1.25,
                        metallic=0.92, rough_bias=-0.32, repeat_y=2.6)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 238)
    rgh_im = Image.new('L', (256, 512), 56)
    hd = ImageDraw.Draw(hero_im)
    gold = (242, 198, 76, 252)
    teal = (38, 178, 168, 245)
    # Twin central rapier fullers + gold koftgari Three-Wheels & yali scrollwork at blade forte
    hd.rectangle([98, 72, 118, 502], fill=(40, 46, 58, 215))
    hd.rectangle([138, 72, 158, 502], fill=(40, 46, 58, 215))
    for cy_g in (360, 420, 476):
        hd.ellipse([106, cy_g - 18, 150, cy_g + 18], outline=gold, width=4)
        hd.ellipse([120, cy_g - 6, 136, cy_g + 6], fill=teal)
    atlas.overlay_hero_art(hero_im, bump_strength=2.8, met_pil=met_im, rough_pil=rgh_im)

    uv_brass = atlas.set_slot(0, 'jimjam/three-wheels-zari', tint=(1.16, 0.98, 0.56), contrast=1.24, metallic=0.90, rough_bias=-0.28)
    uv_koft = atlas.set_slot(1, 'xanadu/chahar-aina-damascened', tint=(1.10, 1.00, 0.84), metallic=0.88, rough_bias=-0.26)
    uv_teal = atlas.set_slot(2, 'roof.tile.zsolnay.teal', tint=(0.74, 1.10, 1.06), contrast=1.18, rough_bias=-0.38)
    uv_velvet = atlas.set_slot(3, 'cloth.velvet', tint=(0.78, 0.14, 0.18), contrast=1.2)
    uv_gold = atlas.set_slot(4, 'armor.lamellar.bronze', tint=(1.22, 1.00, 0.48), metallic=0.94, rough_bias=-0.32)

    m = SculptMesh()
    # 1. TRANSVERSE GRIP BAR at [0, 0, 0] (spanning z = -0.046 .. +0.046 inside the gauntlet shell!) + wrist stabilization bar at y = -0.22
    zs_g = np.linspace(-0.046, 0.046, 13)
    rg = [0.0095 + 0.0050 * math.cos(math.pi * z / 0.046) ** 2 for z in zs_g]
    sweep_curve(m, [[0.0, 0.0, z] for z in zs_g], rg, rg, uv_teal, n_sides=12)
    add_torus_ring(m, [0.0, 0.0, 0.0], 0.016, 0.0045, 0.0055, uv_gold, axis='z', n_seg=16, tooth_amp=0.14, tooth_freq=8)

    # 2. ORNATE GILDED-BRASS & KOFTGARI LION-VISAGE (YALI) FOREARM HOOD extending rearward to y = -0.32m!
    # Open semi-tubular/arched vambrace cuff enveloping the right wrist & forearm (y = -0.320 .. +0.095),
    # leaving a subtle palmar vent on -X while wrapping fully around +X (dorsal) and +-Z!
    ys_cuff = np.linspace(-0.320, 0.088, 24)
    n_arc = 18
    arc_angs = np.linspace(-0.76 * math.pi, +0.76 * math.pi, n_arc)  # centered on +X dorsal hood, open slot on -X palmar!
    rings_outer = np.zeros((len(ys_cuff), n_arc, 3), dtype=float)
    for i, y in enumerate(ys_cuff):
        u = (y - (-0.320)) / 0.408  # 0 at elbow cuff (-0.32), 1 at lion-jaw blade throat (+0.088)
        # Flared scallop cuff at -0.32, waisted wrist at -0.10, domed roaring yali/lion skull over knuckles (-0.02..+0.06), tapering to jaws (+0.088)
        flare_rear = 0.010 * max(0.0, (0.18 - u) / 0.18) ** 1.5
        dome_knuckle = 0.016 * math.exp(-(((u - 0.78) / 0.16) ** 2))
        taper_jaw = max(0.32, 1.0 - max(0.0, (u - 0.84) / 0.16) * 0.68)
        rz_c = (0.052 + flare_rear + 0.6 * dome_knuckle) * taper_jaw
        rx_c = (0.044 + flare_rear + dome_knuckle) * taper_jaw
        for k, a in enumerate(arc_angs):
            # Dorsal median ridge & roaring lion brow sculpt along a ~ 0 (+X)
            ridge = 1.0 + 0.12 * (math.cos(a) ** 4) * math.sin(math.pi * u)
            x = rx_c * ridge * math.cos(a)
            z = rz_c * math.sin(a)
            rings_outer[i, k] = [x, y, z]
    # Give the gauntlet hood real 4.5mm metallic wall thickness by lofting a closed cross-section at each y station!
    rings_closed = np.zeros((len(ys_cuff), 2 * n_arc, 3), dtype=float)
    for i in range(len(ys_cuff)):
        outer_i = rings_outer[i]
        ctr_i = np.array([0.0, ys_cuff[i], 0.0])
        dirs = outer_i - ctr_i
        norms = np.maximum(np.linalg.norm(dirs[:, [0, 2]], axis=1, keepdims=True), 1e-5)
        inner_i = outer_i.copy()
        inner_i[:, 0] -= (dirs[:, 0:1] / norms)[:, 0] * 0.0050
        inner_i[:, 2] -= (dirs[:, 2:3] / norms)[:, 0] * 0.0050
        rings_closed[i, :n_arc] = outer_i
        rings_closed[i, n_arc:] = inner_i[::-1]
    add_loft(m, rings_closed, uv_brass, cap0=True, cap1=True)

    # Sculpted Yali / Maratha Lion-Visage features on the dorsal knuckle hood (+X face, y = -0.04 .. +0.10):
    # Flared gilt cuff moldings, roaring lion brow, twin teal-jewel eyes, curled ear horns, and upper jaw clamping blade!
    for yc_m, rm_z, rm_x in ((-0.312, 0.062, 0.052), (-0.185, 0.054, 0.046), (-0.065, 0.056, 0.048)):
        pts_m = [[rm_x * math.cos(a), yc_m, rm_z * math.sin(a)] for a in np.linspace(-0.74 * math.pi, 0.74 * math.pi, 15)]
        sweep_curve(m, pts_m, 0.0055, 0.0055, uv_gold, n_sides=8)
    # Roaring lion snout & twin teal-enamel eyes on +X hood
    sweep_curve(m, [[0.054, -0.025, 0.0], [0.062, 0.025, 0.0], [0.036, 0.095, 0.0]],
                [0.024, 0.028, 0.016], [0.012, 0.016, 0.010], uv_gold, n_sides=12, flute_amp=0.14, flute_freq=6)
    for sgn in (-1.0, 1.0):
        # Gleaming teal-gem lion eyes + swept-back gilt ear scrolls
        sweep_curve(m, [[0.048, 0.016, sgn * 0.024], [0.058, 0.024, sgn * 0.026]], 0.0085, 0.0085, uv_teal, n_sides=10)
        sweep_curve(m, [[0.034, 0.005, sgn * 0.044], [0.040, -0.042, sgn * 0.058], [0.032, -0.075, sgn * 0.052]],
                    [0.009, 0.007, 0.003], [0.007, 0.006, 0.003], uv_gold, n_sides=8)
    # Long gilded koftgari blade-clamping langet tongues extending onto rapier forte (+0.075 .. +0.220)
    for sx in (-1.0, 1.0):
        sweep_curve(m, [[sx * 0.011, 0.075, 0.0], [sx * 0.005, 0.225, 0.0]], [0.020, 0.004], [0.007, 0.003], uv_koft, n_sides=8)

    # 3. LONG DOUBLE-EDGED STEEL RAPIER BLADE extending forward to y = +0.86m!
    ys_b = np.linspace(0.065, 0.860, 32)
    sp_b, ed_b, th_b = [], [], []
    for y in ys_b:
        u = (y - 0.065) / 0.795
        hw = 0.026 * (1.0 - 0.42 * u)
        if u > 0.84:
            kt = (u - 0.84) / 0.16
            hw *= max(0.04, max(0.0, math.cos(0.5 * math.pi * min(1.0, kt))) ** 0.85)
        sp_b.append((-hw, y))
        ed_b.append((+hw, y))
        th_b.append(0.0088 * (1.0 - 0.52 * u) + 0.0014)
    add_blade_loft(m, sp_b, ed_b, th_b, PbrAtlas512.UV_HERO, fuller=0.26, diamond_sharp=0.38)

    P, N, UV, T = finalize_exact_span(m, 1.18)
    entry = make_entry('msh_jimjam_pata_gauntlet_sword', 'Jimjam Koftgari Lion-Hood Pata Gauntlet-Sword',
                       'sword', 'jimjam', 'Jimjam', 'Jimjam Concordance Arms',
                       blade=[0.08, 0.86], support=None)
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 15. msh_hykkousoi_boarding_drepane (hykkousoi, spear, 1.88m)
# ==============================================================================
def build_15_hykkousoi_boarding_drepane():
    atlas = PbrAtlas512()
    atlas.set_hero_base('metal.bronze.leafscale', tint=(1.14, 0.90, 0.46), contrast=1.22,
                        metallic=0.90, rough_bias=-0.28, repeat_y=2.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 232)
    rgh_im = Image.new('L', (256, 512), 58)
    hd = ImageDraw.Draw(hero_im)
    verdigris = (52, 138, 124, 210)
    nacre = (232, 246, 244, 248)
    # Aegean wave-spiral & nacre eye-of-prow along bronze naval sickle-bill!
    hd.rectangle([28, 36, 82, 488], fill=verdigris)
    for yc_w in range(90, 440, 68):
        hd.ellipse([36, yc_w - 20, 76, yc_w + 20], outline=nacre, width=3)
    atlas.overlay_hero_art(hero_im, bump_strength=2.8, met_pil=met_im, rough_pil=rgh_im)

    uv_ash = atlas.set_slot(0, 'wood.beam', tint=(0.64, 0.48, 0.34), contrast=1.18)
    uv_nacre = atlas.set_slot(1, 'hykkousoi/nacre-meander-inlay', tint=(1.02, 1.06, 1.06), metallic=0.25, rough_bias=-0.34)
    uv_bronze = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.15, 0.90, 0.46), metallic=0.90, rough_bias=-0.26)
    uv_scale = atlas.set_slot(3, 'hykkousoi/nacre-bronze-scale', tint=(1.04, 1.00, 0.92), metallic=0.65, rough_bias=-0.22)

    m = SculptMesh()
    # Span: y = -0.68 .. +1.20 (1.88m Naval Sickle-Bill Drepane!)
    add_haft(m, -0.62, 0.82, 0.0170, 0.0155, uv_ash, uv_grip=uv_nacre, uv_band=uv_bronze,
             grip_span=(-0.12, 0.14), bands=(-0.36, 0.36, 0.68))
    sweep_curve(m, [[0.0, -0.68, 0.0], [0.0, -0.61, 0.0]], [0.004, 0.019], [0.004, 0.019], uv_bronze, n_sides=12)
    sweep_curve(m, [[0.0, 0.79, 0.0], [0.0, 0.89, 0.0]], [0.020, 0.022], [0.019, 0.020], uv_scale, n_sides=14)

    # Top upright bronze armor-piercing trireme spike (+0.88 .. +1.20)
    ys_s = np.linspace(0.88, 1.20, 18)
    sp_s = [(-max(0.0012, 0.024 * (max(0.0, 1.0 - (y - 0.88) / 0.32)) ** 0.85), y) for y in ys_s]
    ed_s = [(+max(0.0012, 0.024 * (max(0.0, 1.0 - (y - 0.88) / 0.32)) ** 0.85), y) for y in ys_s]
    th_s = [0.018 * (1.0 - 0.80 * (y - 0.88) / 0.32) + 0.0015 for y in ys_s]
    add_blade_loft(m, sp_s, ed_s, th_s, PbrAtlas512.UV_HERO, fuller=0.10, diamond_sharp=0.50)

    # Forward-hooked inner-edged bronze rigging/shield-hooking SCYTHE BLADE (+Z concave hook!)
    # Sweeps out from socket (y=+0.84, z=+0.015) up and around a C-curve whose CONCAVE SHARPENED BELLY faces +Z / downward!
    # Specifically: arch sweeps out to -Z? NO: runbook 4.4 says:
    # "Outward/forward-curving blades (falx, kukri, kopis, sickle-bills): concave inner belly faces +Z."
    # So the spine bows back toward -Z (or rises from z=0 -> z=+0.04 -> hooks forward so tip reaches z=+0.195 at y=+1.04,
    # creating a deep CONCAVE HOOK OPENING TOWARD +Z that catches rigging & shields in front of the wielder!).
    n_dr = 24
    sp_d, ed_d, th_d = [], [], []
    for i in range(n_dr):
        u = i / float(n_dr - 1)
        # Arc from (z=0.012, y=0.84) arching slightly back/up to (z=0.035, y=0.98) then hooking sharply FORWARD to (z=0.195, y=0.95 -> 0.89)!
        ang = -0.25 * math.pi + 1.18 * math.pi * u
        zc = 0.095 - 0.092 * math.cos(ang)
        yc = 0.915 + 0.115 * math.sin(ang)
        # Radial outward is spine, radial inward (facing the +Z hook mouth) is razor cutting edge!
        w = 0.036 * (1.0 - 0.58 * (u ** 1.6)) + 0.002
        dz_in = (0.115 - zc)
        dy_in = (0.895 - yc)
        ln = max(1e-5, math.hypot(dz_in, dy_in))
        dz_in, dy_in = dz_in / ln, dy_in / ln
        sp_d.append((zc - dz_in * w * 0.45, yc - dy_in * w * 0.45))
        ed_d.append((zc + dz_in * w * 0.55, yc + dy_in * w * 0.55))
        th_d.append(0.012 * (1.0 - 0.68 * u) + 0.0016)
    add_blade_loft(m, sp_d, ed_d, th_d, PbrAtlas512.UV_HERO, fuller=0.18, diamond_sharp=0.05, uv_follow_station=True)

    P, N, UV, T = finalize_exact_span(m, 1.88)
    entry = make_entry('msh_hykkousoi_boarding_drepane', 'Hykkousoi Bronze & Nacre Boarding Drepane',
                       'spear', 'hykkousoi', 'Hykkousoi', 'Hykkousoi Panoply',
                       blade=[0.84, 1.20], support=[0.0, 0.24, 0.0, 0.0, 0.54, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 16. msh_isl_shark_knuckle_trident (islanders, spear, 1.96m)
# ==============================================================================
def build_16_isl_shark_knuckle_trident():
    atlas = PbrAtlas512()
    atlas.set_hero_base('wood.totem.adzed.b', tint=(0.34, 0.20, 0.14), contrast=1.24, repeat_y=2.6)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    red_coir = (188, 46, 32, 242)
    nacre_w = (242, 246, 242, 250)
    for yk in range(40, 480, 36):
        hd.polygon([(128, yk), (152, yk + 16), (128, yk + 32), (104, yk + 16)], fill=nacre_w, outline=red_coir, width=3)
    atlas.overlay_hero_art(hero_im, met_val=0.15, rough_val=0.38, bump_strength=3.0)

    uv_palm = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.32, 0.19, 0.13), contrast=1.22)
    uv_tooth = atlas.set_slot(1, 'plaster.ganch.carved', tint=(0.98, 0.96, 0.90), contrast=0.75, rough_bias=-0.34)
    uv_red_coir = atlas.set_slot(2, 'fibre.rope', tint=(0.92, 0.28, 0.20), contrast=1.24)
    uv_nacre = atlas.set_slot(3, 'stone.ammolite.opalshell', tint=(0.92, 1.00, 0.98), metallic=0.30, rough_bias=-0.40)
    uv_ikat = atlas.set_slot(4, 'islander/kautoa-hinggi-ikat', tint=(1.05, 0.96, 0.92), contrast=1.2)

    m = SculptMesh()
    # Span: y = -0.70 .. +1.26 (1.96m Three-Pronged Shark-Tooth Outrigger Boarding Trident!)
    add_haft(m, -0.70, 0.80, 0.0175, 0.0165, uv_palm, uv_grip=uv_ikat, uv_band=uv_red_coir,
             grip_span=(-0.12, 0.14), bands=(-0.40, 0.38, 0.72))

    # Red coir sennit cross-shoulder (+0.78 .. +0.86) + gleaming pearl-shell (nacre) boss on +-X faces!
    sweep_curve(m, [[0.0, 0.82, z] for z in np.linspace(-0.108, 0.108, 13)], 0.018, 0.015, uv_red_coir, n_sides=12)
    sweep_curve(m, [[-0.022, 0.82, 0.0], [0.022, 0.82, 0.0]], 0.032, 0.032, uv_nacre, n_sides=16)

    # Three flared black-palm prongs (center y=+0.82..+1.26, outer prongs flaring to z = +-0.118)
    for p_idx, sgn in enumerate((-1.0, 0.0, 1.0)):
        y_top = 1.26 if sgn == 0.0 else 1.22
        ys_pr = np.linspace(0.82, y_top, 18)
        pts_pr, rz_pr, rx_pr = [], [], []
        for y in ys_pr:
            u = (y - 0.82) / (y_top - 0.82)
            zf = sgn * (0.088 + 0.032 * math.sin(0.65 * math.pi * u)) if sgn != 0.0 else 0.0
            pts_pr.append([0.0, y, zf])
            rz_pr.append(max(0.002, 0.015 * (1.0 - 0.75 * (u ** 1.3))))
            rx_pr.append(max(0.002, 0.011 * (1.0 - 0.75 * (u ** 1.3))))
        sweep_curve(m, pts_pr, rz_pr, rx_pr, PbrAtlas512.UV_HERO, n_sides=10)

        # Line edges of all 3 prongs with white triangular tiger-shark teeth bound in red coir sennit!
        for yt in np.linspace(0.88, y_top - 0.06, 6):
            u = (yt - 0.82) / (y_top - 0.82)
            zf = sgn * (0.088 + 0.032 * math.sin(0.65 * math.pi * u)) if sgn != 0.0 else 0.0
            sides = (-1.0, 1.0) if sgn == 0.0 else (sgn,)
            for ts in sides:
                sweep_curve(m, [[0.0, yt, zf + ts * 0.008], [0.0, yt + 0.006, zf + ts * 0.026]],
                            [0.010, 0.0012], [0.0035, 0.0010], uv_tooth, n_sides=6)
            sweep_curve(m, [[0.0, yt - 0.006, zf], [0.0, yt + 0.006, zf]], 0.015, 0.013, uv_red_coir, n_sides=8)

    P, N, UV, T = finalize_exact_span(m, 1.96)
    entry = make_entry('msh_isl_shark_knuckle_trident', 'Islander Shark-Tooth & Pearl Boarding Trident',
                       'spear', 'islanders', 'Ring Sea Islanders', 'Islander Arms',
                       blade=[0.82, 1.26], support=[0.0, 0.24, 0.0, 0.0, 0.56, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 17. msh_yuni_thermal_breach_lance (yuni, spear, 1.90m)
# ==============================================================================
def build_17_yuni_thermal_breach_lance():
    atlas = PbrAtlas512()
    atlas.set_hero_base('metal.totem.cyber', tint=(0.68, 0.72, 0.78), contrast=1.22,
                        metallic=0.88, rough_bias=-0.24, repeat_y=2.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 220)
    rgh_im = Image.new('L', (256, 512), 45)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    rd = ImageDraw.Draw(rgh_im)
    # Glowing orange-amber tungsten plasma-slit cutting edge along +Z (right side of hero UV: x=170..255)!
    hd.rectangle([156, 12, 255, 500], fill=(238, 108, 22, 245))
    hd.rectangle([196, 16, 255, 496], fill=(255, 186, 48, 252))
    hd.rectangle([226, 20, 255, 492], fill=(255, 244, 178, 255))
    md.rectangle([168, 12, 255, 500], fill=30)
    rd.rectangle([168, 12, 255, 500], fill=20)
    # Vent slits along tungsten housing
    for yv in range(70, 460, 46):
        hd.rounded_rectangle([72, yv, 136, yv + 16], radius=5, fill=(255, 164, 38, 248))
        md.rounded_rectangle([72, yv, 136, yv + 16], radius=5, fill=20)
    atlas.overlay_hero_art(hero_im, bump_strength=2.8, met_pil=met_im, rough_pil=rgh_im)

    uv_ti = atlas.set_slot(0, 'metal.paktong.brushed', tint=(0.86, 0.90, 0.96), metallic=0.92, rough_bias=-0.30)
    uv_cer = atlas.set_slot(1, 'ceramic.mask.porcelain', tint=(0.98, 0.98, 1.00), contrast=0.80, rough_bias=-0.38)
    uv_grip = atlas.set_slot(2, 'armor.ancient.hex_weave', tint=(0.46, 0.50, 0.56), contrast=1.22)
    uv_glow = atlas.set_slot(3, 'cloth.silk', tint=(1.35, 0.72, 0.14), contrast=1.1, rough_bias=-0.45)
    uv_cop = atlas.set_slot(4, 'dalab/cahokia-copper-repousse', tint=(1.18, 0.74, 0.44), metallic=0.90, rough_bias=-0.28)

    m = SculptMesh()
    # Span: y = -0.66 .. +1.24 (1.90m Salvaged Qiblai/Butte Ceramic-Insulated Arc-Cutter Halberd!)
    add_haft(m, -0.60, 0.74, 0.0165, 0.0160, uv_ti, uv_grip=uv_grip, uv_band=uv_cop,
             grip_span=(-0.14, 0.14), bands=(-0.38, 0.36, 0.62))
    # Titanium battery counter-cap at butt (-0.66 .. -0.59)
    sweep_curve(m, [[0.0, -0.66, 0.0], [0.0, -0.59, 0.0]], [0.018, 0.023], [0.018, 0.023], uv_ti, n_sides=8)

    # White alumina-ceramic HV insulator collar with 4 shed discs (+0.73 .. +0.86)
    sweep_curve(m, [[0.0, 0.73, 0.0], [0.0, 0.86, 0.0]], 0.021, 0.021, uv_cer, n_sides=16)
    for yi in (0.755, 0.785, 0.815, 0.845):
        add_torus_ring(m, [0.0, yi, 0.0], 0.030, 0.0065, 0.0055, uv_cer, axis='y', n_seg=20)
    # Copper bus-coil feed along -Z back of arc head (+0.85 .. +1.08)
    sweep_curve(m, [[0.0, 0.84, -0.018], [0.0, 0.90, -0.044], [0.0, 1.04, -0.042], [0.0, 1.09, -0.016]],
                0.0085, 0.0085, uv_cop, n_sides=10)

    # Angular tungsten-carbide & glowing orange-amber plasma-slit halberd blade (+0.86 .. +1.24, +Z cutting edge!)
    ys_b = np.linspace(0.86, 1.24, 22)
    sp_b, ed_b, th_b = [], [], []
    for y in ys_b:
        u = (y - 0.86) / 0.38
        z_sp = -0.022 + 0.012 * u
        if u < 0.18:
            z_ed = 0.024 + 0.092 * (u / 0.18)
        elif u < 0.72:
            z_ed = 0.116 - 0.018 * ((u - 0.18) / 0.54)
        else:
            z_ed = 0.098 * (1.0 - (u - 0.72) / 0.28) - 0.008 * ((u - 0.72) / 0.28)
        sp_b.append((z_sp, y))
        ed_b.append((max(z_sp + 0.003, z_ed), y))
        th_b.append(0.016 * (1.0 - 0.65 * u) + 0.002)
    add_blade_loft(m, sp_b, ed_b, th_b, PbrAtlas512.UV_HERO, fuller=0.22, diamond_sharp=0.04, uv_follow_station=True)

    P, N, UV, T = finalize_exact_span(m, 1.90)
    entry = make_entry('msh_yuni_thermal_breach_lance', 'Yuni Ceramic-Insulated Thermal Breach Lance',
                       'spear', 'yuni', 'Yuni & Relics', 'Relic Firearms',
                       blade=[0.86, 1.24], support=[0.0, 0.24, 0.0, 0.0, 0.56, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 18. msh_yusar_surgical_bone_saw_whip (yusar, sword, 1.04m + power-cable Tassel_0!)
# ==============================================================================
def build_18_yusar_surgical_bone_saw_whip():
    atlas = PbrAtlas512()
    atlas.set_hero_base('metal.paktong.brushed', tint=(0.94, 0.96, 1.00), contrast=1.20,
                        metallic=0.92, rough_bias=-0.32, repeat_y=2.6)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 235)
    rgh_im = Image.new('L', (256, 512), 52)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    amber = (255, 184, 36, 252)
    brass = (218, 178, 72, 248)
    # Glowing amber Carcosa bio-conduit down spine + brass articulated surgical vertebra hinges!
    hd.rectangle([38, 18, 66, 496], fill=amber)
    md.rectangle([38, 18, 66, 496], fill=28)
    for yh in range(44, 484, 44):
        hd.line([(20, yh), (220, yh)], fill=(36, 40, 48, 235), width=5)
        hd.ellipse([76, yh - 10, 98, yh + 10], fill=brass, outline=(36, 40, 48, 240), width=2)
    atlas.overlay_hero_art(hero_im, bump_strength=3.2, met_pil=met_im, rough_pil=rgh_im)

    uv_brass = atlas.set_slot(0, 'armor.lamellar.bronze', tint=(1.18, 0.98, 0.52), metallic=0.92, rough_bias=-0.30)
    uv_ivory = atlas.set_slot(1, 'ceramic.mask.porcelain', tint=(0.96, 0.94, 0.88), contrast=0.85, rough_bias=-0.32)
    uv_cable = atlas.set_slot(2, 'yusar/cyber-shibuya-conduit', tint=(1.08, 0.98, 0.86), contrast=1.24)
    uv_amber = atlas.set_slot(3, 'cloth.silk', tint=(1.32, 0.86, 0.18), contrast=1.1, rough_bias=-0.42)
    uv_steel = atlas.set_slot(4, 'armor.republic.cuirass_steel', tint=(0.96, 0.98, 1.00), metallic=0.94, rough_bias=-0.34)

    m = SculptMesh()
    # Span: y = -0.18 .. +0.86 (1.04m Carcosa Cyber-Surgeon Cranial Chain-Scalpel Sword!)
    add_haft(m, -0.15, 0.055, 0.0155, 0.0165, uv_ivory, uv_grip=uv_cable, uv_band=uv_brass,
             grip_span=(-0.12, 0.04), bands=())
    # Brass pommel umbilical socket (-0.18 .. -0.145) + circular cranial-trepan handguard & D-knuckle bow (+0.055)
    sweep_curve(m, [[0.0, -0.180, 0.0], [0.0, -0.145, 0.0]], [0.014, 0.021], [0.014, 0.021], uv_brass, n_sides=12)
    add_torus_ring(m, [0.0, 0.060, 0.008], 0.044, 0.006, 0.008, uv_brass, axis='y', n_seg=22, tooth_amp=0.12, tooth_freq=14)
    sweep_curve(m, [[0.0, 0.060, 0.048], [0.0, 0.0, 0.056], [0.0, -0.148, 0.022]], 0.0055, 0.0055, uv_brass, n_sides=10)

    # Segmented stainless-and-brass surgical saw-blade (+0.068 .. +0.860, serrated +Z edge & glowing amber spine conduit!)
    ys_s = np.linspace(0.068, 0.860, 46)
    sp_s, ed_s, th_s = [], [], []
    for idx, y in enumerate(ys_s):
        u = (y - 0.068) / 0.792
        z_sp = -0.016 + 0.024 * (u ** 1.6)
        w_base = 0.038 * (1.0 - 0.34 * u)
        # Crisp surgical saw-tooth serrations along +Z cutting edge!
        tooth = 0.009 * (1.0 - 0.45 * u) * (1.0 if idx % 2 == 1 and 0.04 < u < 0.94 else 0.0)
        if u > 0.90:
            w_base *= max(0.06, (1.0 - (u - 0.90) / 0.10))
        sp_s.append((z_sp, y))
        ed_s.append((z_sp + w_base + tooth, y))
        th_s.append(0.0095 * (1.0 - 0.45 * u) + 0.0014)
    add_blade_loft(m, sp_s, ed_s, th_s, PbrAtlas512.UV_HERO, fuller=0.20, diamond_sharp=0.05, uv_follow_station=True)
    # Raised glowing amber bio-conduit tube running up blade spine!
    sweep_curve(m, [[0.0, y, -0.014 + 0.024 * (((y - 0.068) / 0.792) ** 1.6)] for y in np.linspace(0.07, 0.78, 16)],
                0.0048, 0.0062, uv_amber, n_sides=8)

    # Flexible braided Carcosa power-cable Tassel_0 at pommel!
    m1 = SculptMesh()
    sweep_curve(m1, [[0.0, 0.0, z] for z in np.linspace(0.0, 0.145, 10)], 0.0068, 0.0068, uv_cable, n_sides=10, flute_amp=0.08, flute_freq=6)
    m2 = SculptMesh()
    sweep_curve(m2, [[0.0, 0.0, z] for z in np.linspace(0.0, 0.165, 10)], 0.0062, 0.0062, uv_cable, n_sides=10)
    # Brass Leyden coupling plug + amber indicator tip at z = 0.165..0.205
    sweep_curve(m2, [[0.0, 0.0, 0.160], [0.0, 0.0, 0.190], [0.0, 0.0, 0.205]],
                [0.012, 0.014, 0.007], [0.012, 0.014, 0.007], uv_brass, n_sides=10)
    sweep_curve(m2, [[0.0, 0.0, 0.172], [0.0, 0.0, 0.184]], 0.015, 0.015, uv_amber, n_sides=10)
    tassel = {'translation': [0.0, -0.176, 0.014], 'l1': 0.145, 'l2': 0.205, 'seg1': m1.finalize(), 'seg2': m2.finalize()}

    P, N, UV, T = finalize_exact_span(m, 1.04)
    entry = make_entry('msh_yusar_surgical_bone_saw_whip', 'Carcosa Cyber-Surgeon Cranial Bone-Saw Sword',
                       'sword', 'yusar', 'Yusar & Shumar', 'Carcosa & Shumari Arms',
                       blade=[0.07, 0.86], support=[0.0, -0.10, 0.0, 0.0, -0.10, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel


# ==============================================================================
# 19. msh_hist_scripture_iron_scroll_mace (historians, mace, 1.12m + silk Tassel_0!)
# ==============================================================================
def build_19_hist_scripture_iron_scroll_mace():
    atlas = PbrAtlas512()
    atlas.set_hero_base('armor.lamellar.iron', tint=(0.44, 0.46, 0.52), contrast=1.22,
                        metallic=0.86, rough_bias=-0.16, repeat_y=2.4)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 245)
    rgh_im = Image.new('L', (256, 512), 48)
    hd = ImageDraw.Draw(hero_im)
    gold = (244, 202, 78, 252)
    # 4 vertical columns of raised gold Longsong chronicle scripture characters on dark octagonal iron!
    for xc in (36, 96, 158, 218):
        hd.line([(xc - 18, 24), (xc - 18, 488)], fill=gold, width=2)
        for yc in range(42, 476, 30):
            hd.rectangle([xc - 10, yc, xc + 10, yc + 4], fill=gold)
            hd.line([(xc, yc), (xc, yc + 20)], fill=gold, width=3)
            hd.rectangle([xc - 8, yc + 10, xc + 8, yc + 18], outline=gold, width=2)
    atlas.overlay_hero_art(hero_im, bump_strength=3.6, met_pil=met_im, rough_pil=rgh_im)

    uv_bronze = atlas.set_slot(0, 'historians/procrastinator-bronze-etched', tint=(1.14, 0.96, 0.54), metallic=0.90, rough_bias=-0.28)
    uv_kesa = atlas.set_slot(1, 'historians/saffron-kesa-patchwork', tint=(1.08, 0.96, 0.84), contrast=1.22)
    uv_broc = atlas.set_slot(2, 'historians/longsong-mandala-brocade', tint=(1.06, 0.98, 0.92), contrast=1.2)
    uv_wood = atlas.set_slot(3, 'wood.kundal.abysslac', tint=(0.46, 0.24, 0.18), contrast=1.18, rough_bias=-0.26)
    uv_silk = atlas.set_slot(4, 'cloth.silk', tint=(0.96, 0.62, 0.14), contrast=1.2)

    m = SculptMesh()
    # Span: y = -0.26 .. +0.86 (1.12m Octagonal Scripture-Engraved Iron Prayer-Cylinder Tetsubo!)
    add_haft(m, -0.22, 0.22, 0.0175, 0.0185, uv_wood, uv_grip=uv_kesa, uv_band=uv_bronze,
             grip_span=(-0.16, 0.14), bands=())
    # Bronze pommel ring (-0.26 .. -0.21) + lotus handguard disc (+0.21 .. +0.25)
    add_torus_ring(m, [0.0, -0.242, 0.0], 0.020, 0.006, 0.006, uv_bronze, axis='x', n_seg=18)
    sweep_curve(m, [[0.0, 0.21, 0.0], [0.0, 0.23, 0.0], [0.0, 0.25, 0.0]],
                [0.022, 0.044, 0.032], [0.022, 0.044, 0.032], uv_bronze, n_sides=16, flute_amp=0.10, flute_freq=8)

    # Heavy octagonal iron prayer-cylinder tetsubo body (+0.25 .. +0.80) engraved with gold scripture!
    ys_t = np.linspace(0.25, 0.80, 16)
    rt = [0.032 + 0.012 * (y - 0.25) / 0.55 for y in ys_t]
    sweep_curve(m, [[0.0, y, 0.0] for y in ys_t], rt, rt, PbrAtlas512.UV_HERO, n_sides=8)
    # Turned bronze scroll-roller end-caps & pagoda finial (+0.79 .. +0.86) + 3 rows of 8 bronze thunder-studs!
    sweep_curve(m, [[0.0, 0.79, 0.0], [0.0, 0.825, 0.0], [0.0, 0.86, 0.0]],
                [0.048, 0.034, 0.006], [0.048, 0.034, 0.006], uv_bronze, n_sides=16)
    for ys_st in (0.34, 0.52, 0.70):
        r_cur = 0.032 + 0.012 * (ys_st - 0.25) / 0.55
        for k in range(8):
            a = 2.0 * math.pi * k / 8.0
            dx, dz = math.sin(a), math.cos(a)
            sweep_curve(m, [[dx * (r_cur - 0.004), ys_st, dz * (r_cur - 0.004)],
                            [dx * (r_cur + 0.013), ys_st, dz * (r_cur + 0.013)]],
                        [0.010, 0.004], [0.010, 0.004], uv_bronze, n_sides=8)

    tassel = make_ribbon_or_plume_tassel([0.0, -0.242, 0.020], 0.115, 0.185, uv_broc, uv_bronze, uv_silk, n_strands=8)
    P, N, UV, T = finalize_exact_span(m, 1.12)
    entry = make_entry('msh_hist_scripture_iron_scroll_mace', 'Longsong Gold-Scripture Iron Scroll-Mace',
                       'mace', 'historians', 'Order of Historians', 'Longsong Monastic Arms',
                       blade=[0.25, 0.86], support=[0.0, -0.14, 0.0, 0.0, 0.12, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel


# ==============================================================================
# 20. msh_khaayken_glacier_maul (khaayken, mace, 1.34m)
# ==============================================================================
def build_20_khaayken_glacier_maul():
    atlas = PbrAtlas512()
    atlas.set_hero_base('khaayken/ivory-bog-iron-lamellar', tint=(1.04, 1.00, 0.94), contrast=1.24,
                        metallic=0.45, rough_bias=-0.16, repeat_y=2.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    scrimshaw = (38, 32, 28, 235)
    ochre = (186, 84, 42, 225)
    # Khaayken Amur-scroll scrimshaw spirals carved into mammoth ivory cheeks!
    for cy_s in (150, 256, 362):
        hd.ellipse([64, cy_s - 42, 192, cy_s + 42], outline=scrimshaw, width=5)
        hd.ellipse([86, cy_s - 22, 170, cy_s + 22], outline=ochre, width=4)
    atlas.overlay_hero_art(hero_im, met_val=0.08, rough_val=0.42, bump_strength=3.4)

    uv_ivory = atlas.set_slot(0, 'plaster.ganch.carved', tint=(0.98, 0.94, 0.84), contrast=0.88, rough_bias=-0.24)
    uv_meteor = atlas.set_slot(1, 'armor.uruk.slab_iron', tint=(0.52, 0.54, 0.60), contrast=1.28, metallic=0.88, rough_bias=-0.12)
    uv_walrus = atlas.set_slot(2, 'hide.sealslick.oiled', tint=(0.48, 0.34, 0.26), contrast=1.22)
    uv_fur = atlas.set_slot(3, 'khaayken/amur-scroll-fur-mosaic', tint=(1.04, 0.98, 0.92), contrast=1.2)
    uv_copper = atlas.set_slot(4, 'dalab/cahokia-copper-repousse', tint=(1.12, 0.72, 0.46), metallic=0.88, rough_bias=-0.22)

    m = SculptMesh()
    # Span: y = -0.34 .. +1.00 (1.34m Massive Two-Handed Khaayken Mammoth-Ivory & Meteoric-Iron Maul!)
    add_haft(m, -0.30, 0.78, 0.021, 0.023, uv_ivory, uv_grip=uv_walrus, uv_band=uv_copper,
             grip_span=(-0.22, 0.16), bands=(-0.26, 0.38, 0.68))
    # Carved ivory bear-paw pommel (-0.34 .. -0.29) & fur collar below head (+0.70 .. +0.77)
    sweep_curve(m, [[0.0, -0.34, 0.0], [0.0, -0.29, 0.0]], [0.016, 0.030], [0.016, 0.026], uv_ivory, n_sides=12)
    sweep_curve(m, [[0.0, 0.70, 0.0], [0.0, 0.77, 0.0]], 0.030, 0.028, uv_fur, n_sides=14)

    # Massive carved mammoth-ivory saddle block (+0.76 .. +0.93) straddling meteoric-iron crag head!
    sweep_curve(m, [[0.0, 0.76, 0.0], [0.0, 0.845, 0.0], [0.0, 0.93, 0.0]],
                [0.042, 0.056, 0.040], [0.038, 0.048, 0.036], PbrAtlas512.UV_HERO, n_sides=12)
    # +Z HAMMER FACE: Heavy faceted meteoric-iron crag block (z = +0.02 .. +0.168, y = +0.845)
    sweep_curve(m, [[0.0, 0.845, 0.015], [0.0, 0.845, 0.125], [0.0, 0.845, 0.168]],
                [0.046, 0.058, 0.054], [0.040, 0.050, 0.048], uv_meteor, n_sides=8)
    # -Z ICE-BEAK: Curved meteoric-iron & mammoth-tusk glacier-splitting beak (z = -0.02 .. -0.188)!
    sweep_curve(m, [[0.0, 0.865, -0.018], [0.0, 0.855, -0.098], [0.0, 0.805, -0.188]],
                [0.040, 0.026, 0.004], [0.032, 0.020, 0.004], uv_meteor, n_sides=8)
    # Cross-lashed rawhide & copper straps + top meteoric crag-spike (+0.92 .. +1.00)
    add_torus_ring(m, [0.0, 0.845, 0.0], 0.054, 0.008, 0.008, uv_copper, axis='z', n_seg=16)
    sweep_curve(m, [[0.0, 0.92, 0.0], [0.0, 1.00, 0.0]], [0.026, 0.004], [0.024, 0.004], uv_meteor, n_sides=8)

    P, N, UV, T = finalize_exact_span(m, 1.34)
    entry = make_entry('msh_khaayken_glacier_maul', 'Khaayken Mammoth-Ivory & Meteoric-Iron Glacier Maul',
                       'mace', 'khaayken', 'Khaayken', 'Khaayken Shields',
                       blade=[0.76, 1.00], support=[0.0, -0.18, 0.0, 0.0, 0.42, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 21. msh_coyoteman_impactite_macana (coyote_men, mace, 0.94m + coyote-tail Tassel_0!)
# ==============================================================================
def build_21_coyoteman_impactite_macana():
    atlas = PbrAtlas512()
    atlas.set_hero_base('wood.totem.adzed', tint=(0.56, 0.34, 0.20), contrast=1.22, repeat_y=2.2)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 20)
    rgh_im = Image.new('L', (256, 512), 85)
    hd = ImageDraw.Draw(hero_im)
    rd = ImageDraw.Draw(rgh_im)
    turq = (44, 206, 198, 252)
    silver_bz = (212, 218, 224, 245)
    ochre = (218, 142, 46, 235)
    # Desert runner geometric zigzags + raised oval turquoise cabochons down mesquite paddle!
    hd.rectangle([86, 28, 170, 488], outline=ochre, width=4)
    for cy_t in (110, 208, 306, 404):
        hd.ellipse([104, cy_t - 22, 152, cy_t + 22], fill=turq, outline=silver_bz, width=4)
        rd.ellipse([104, cy_t - 22, 152, cy_t + 22], fill=28)
    atlas.overlay_hero_art(hero_im, bump_strength=3.4, met_pil=met_im, rough_pil=rgh_im)

    uv_imp = atlas.set_slot(0, 'glass.moonglass.leaded', tint=(0.58, 0.88, 0.36), contrast=1.25, metallic=0.14, rough_bias=-0.48)
    uv_turq = atlas.set_slot(1, 'coyote/turquoise-runner-weave', tint=(1.04, 1.04, 1.02), contrast=1.22)
    uv_mesq = atlas.set_slot(2, 'wood.totem.adzed.b', tint=(0.52, 0.30, 0.18), contrast=1.2)
    uv_buck = atlas.set_slot(3, 'leather.buckskin', tint=(0.82, 0.62, 0.38), contrast=1.18)
    uv_fur = atlas.set_slot(4, 'fur.wolf', tint=(0.96, 0.78, 0.56), contrast=1.24)

    m = SculptMesh()
    # Span: y = -0.20 .. +0.74 (0.94m Mesquite, Impactite Crater-Glass & Turquoise Macana!)
    add_haft(m, -0.18, 0.12, 0.0165, 0.0180, uv_mesq, uv_grip=uv_turq, uv_band=uv_buck,
             grip_span=(-0.13, 0.08), bands=())
    sweep_curve(m, [[0.0, -0.20, 0.0], [0.0, -0.16, 0.0]], [0.012, 0.022], [0.012, 0.019], uv_mesq, n_sides=12)

    # Broad mesquite hardwood diamond-leaf paddle (+0.11 .. +0.74)
    ys_p = np.linspace(0.11, 0.74, 24)
    sp_p, ed_p, th_p = [], [], []
    for y in ys_p:
        u = (y - 0.11) / 0.63
        hw = 0.024 + 0.036 * math.sin(math.pi * (0.08 + 0.84 * u))
        sp_p.append((-hw, y))
        ed_p.append((+hw, y))
        th_p.append(0.024 * (1.0 - 0.22 * u))
    add_blade_loft(m, sp_p, ed_p, th_p, PbrAtlas512.UV_HERO, fuller=0.04, diamond_sharp=0.45)

    # 8 Translucent olive-green shock-melted crater IMPACTITE glass blades (4 per +-Z edge)!
    for yt in np.linspace(0.21, 0.64, 4):
        u = (yt - 0.11) / 0.63
        hw = 0.024 + 0.036 * math.sin(math.pi * (0.08 + 0.84 * u))
        for sgn in (-1.0, 1.0):
            sp_i, ed_i = [], []
            for dy in (-0.044, -0.028, 0.0, +0.028, +0.044):
                f = 1.0 - (abs(dy) / 0.048) ** 2.0
                zi = sgn * (hw - 0.006)
                zo = sgn * (hw + 0.026 * max(0.15, f))
                if sgn > 0:
                    sp_i.append((zi, yt + dy))
                    ed_i.append((zo, yt + dy))
                else:
                    sp_i.append((zo, yt + dy))
                    ed_i.append((zi, yt + dy))
            add_blade_loft(m, sp_i, ed_i, [0.005, 0.008, 0.009, 0.008, 0.005], uv_imp,
                           fuller=0.10, diamond_sharp=0.04 if sgn > 0 else 0.55)

    # Fluffy desert coyote-tail Tassel_0 hanging from pommel rawhide thong!
    m1 = SculptMesh()
    sweep_curve(m1, [[0.0, 0.0, z] for z in np.linspace(0.0, 0.110, 8)],
                [0.006, 0.012, 0.018, 0.021, 0.022, 0.022, 0.021, 0.020],
                [0.006, 0.012, 0.018, 0.021, 0.022, 0.022, 0.021, 0.020], uv_fur, n_sides=12)
    m2 = SculptMesh()
    sweep_curve(m2, [[0.0, 0.0, z] for z in np.linspace(0.0, 0.185, 10)],
                [0.021, 0.024, 0.025, 0.024, 0.022, 0.019, 0.015, 0.011, 0.007, 0.0025],
                [0.021, 0.024, 0.025, 0.024, 0.022, 0.019, 0.015, 0.011, 0.007, 0.0025], uv_fur, n_sides=12)
    tassel = {'translation': [0.0, -0.192, 0.014], 'l1': 0.110, 'l2': 0.185, 'seg1': m1.finalize(), 'seg2': m2.finalize()}

    P, N, UV, T = finalize_exact_span(m, 0.94)
    entry = make_entry('msh_coyoteman_impactite_macana', 'Coyote-Man Impactite-Glass & Turquoise Macana',
                       'mace', 'coyote_men', 'Coyote Men', 'Coyote Ornate',
                       blade=[0.14, 0.74], support=[0.0, -0.10, 0.0, 0.0, -0.10, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel


# ==============================================================================
# 22. msh_geo_tectonic_plumb_flail (geomancers, mace, 1.02m + Tassel_0 dodecahedral meteor!)
# ==============================================================================
def build_22_geo_tectonic_plumb_flail():
    atlas = PbrAtlas512()
    atlas.set_hero_base('andaru/obsidian-tachylite-scale', tint=(0.48, 0.50, 0.56), contrast=1.28,
                        metallic=0.22, rough_bias=-0.18, repeat_y=2.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 240)
    rgh_im = Image.new('L', (256, 512), 52)
    hd = ImageDraw.Draw(hero_im)
    gold = (242, 198, 76, 250)
    # Gold tectonic pentagon/geodetic meridian veins across dark faceted basalt!
    for y_g in range(48, 476, 84):
        hd.polygon([(128, y_g - 36), (192, y_g - 8), (168, y_g + 38), (88, y_g + 38), (64, y_g - 8)],
                   outline=gold, width=4)
    atlas.overlay_hero_art(hero_im, bump_strength=3.0, met_pil=met_im, rough_pil=rgh_im)

    uv_brass = atlas.set_slot(0, 'historians/procrastinator-bronze-etched', tint=(1.18, 0.98, 0.52), metallic=0.92, rough_bias=-0.30)
    uv_trim = atlas.set_slot(1, 'geomancers/circuit-strata-trim', tint=(1.06, 1.00, 0.90), contrast=1.22)
    uv_wood = atlas.set_slot(2, 'wood.kundal.abysslac', tint=(0.36, 0.28, 0.22), contrast=1.2)
    uv_vial = atlas.set_slot(3, 'glass.moonglass.leaded', tint=(0.55, 1.28, 0.68), rough_bias=-0.48)
    uv_gold = atlas.set_slot(4, 'armor.lamellar.bronze', tint=(1.24, 1.02, 0.46), metallic=0.94, rough_bias=-0.32)

    m = SculptMesh()
    # Brass-surveyed level haft spanning y = -0.30 .. +0.72 (1.02m rigid span!)
    add_haft(m, -0.26, 0.64, 0.0175, 0.0185, uv_brass, uv_grip=uv_trim, uv_band=uv_gold,
             grip_span=(-0.15, 0.13), bands=(-0.20, 0.24, 0.48), n_sides=8)
    # Conical brass surveyor plumb-butt (-0.30 .. -0.25)
    sweep_curve(m, [[0.0, -0.30, 0.0], [0.0, -0.25, 0.0]], [0.004, 0.022], [0.004, 0.022], uv_gold, n_sides=12)
    # Inset green spirit-level bubble vial housing (+0.32 .. +0.44)
    sweep_curve(m, [[0.0, 0.32, 0.0], [0.0, 0.44, 0.0]], 0.022, 0.022, uv_vial, n_sides=12)
    for sx in (-1.0, 1.0):
        sweep_curve(m, [[sx * 0.021, 0.31, 0.0], [sx * 0.021, 0.45, 0.0]], 0.005, 0.008, uv_gold, n_sides=8)
    # Geodetic gimbal ring & swivel crown at top (+0.64 .. +0.72)
    add_torus_ring(m, [0.0, 0.680, 0.0], 0.036, 0.0065, 0.0065, uv_gold, axis='x', n_seg=22, tooth_amp=0.10, tooth_freq=12)

    # Dynamic 3-node Tassel_0 -> Tassel_0_tip: brass chain + heavy faceted basalt/gold dodecahedral plumb-bob meteor!
    def build_plumb_meteor(m2, z0, l2):
        zc = z0 + 0.072
        # Faceted 5-fold pentagonal/dodecahedral basalt & gold-veined meteor core!
        add_poly_head(m2, [0.0, 0.0, zc], r_eq=0.058, r_y=0.058, uv_body=PbrAtlas512.UV_HERO,
                      uv_rib=uv_gold, n_lat=6, n_lon=5, facet_twist=True)
        # Sharp tapered brass geodetic plumb-bob point terminating at z = l2!
        sweep_curve(m2, [[0.0, 0.0, zc + 0.048], [0.0, 0.0, l2 + 0.010]], [0.026, 0.0025], [0.026, 0.0025], uv_gold, n_sides=10)

    tassel = make_chain_tassel([0.0, 0.690, 0.026], l1=0.160, l2=0.220, uv_chain=uv_gold,
                               tip_builder_fn=build_plumb_meteor, z_chain_end_2=0.046, link_r=0.013, wire_r=0.0044, n_links_1=5, n_links_2=2)
    P, N, UV, T = finalize_exact_span(m, 1.02)
    entry = make_entry('msh_geo_tectonic_plumb_flail', 'Lithomancer Surveyed Basalt Plumb-Bob Flail',
                       'mace', 'geomancers', 'Geomancers', 'Lithomancer Guild Arms',
                       blade=[0.56, 0.72], support=[0.0, -0.14, 0.0, 0.0, 0.24, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel


# ==============================================================================
# 23. msh_tungang_third_rail_wrench_pike (tungang, spear, 1.86m)
# ==============================================================================
def build_23_tungang_third_rail_wrench_pike():
    atlas = PbrAtlas512()
    atlas.set_hero_base('metal.bronze.leafscale', tint=(1.14, 0.86, 0.42), contrast=1.24,
                        metallic=0.90, rough_bias=-0.24, repeat_y=2.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Cast-bronze third-rail voltage lightning warning relief & bolt hex bosses
    hd.polygon([(138, 140), (96, 250), (132, 250), (104, 360), (168, 236), (130, 236)],
               fill=(248, 198, 64, 245), outline=(48, 34, 16, 240))
    atlas.overlay_hero_art(hero_im, met_val=0.85, rough_val=0.35, bump_strength=3.2)

    uv_rubber = atlas.set_slot(0, 'cloth.cryo.elastomer', tint=(0.24, 0.24, 0.26), contrast=1.22, rough_bias=0.08)
    uv_steel = atlas.set_slot(1, 'metal.steel.hammered', tint=(0.68, 0.70, 0.76), metallic=0.88, rough_bias=-0.18)
    uv_hivis = atlas.set_slot(2, 'tungang/highvis-bead-stencil', tint=(1.10, 1.00, 0.88), contrast=1.24)
    uv_amber = atlas.set_slot(3, 'cloth.silk', tint=(1.38, 0.88, 0.16), contrast=1.05, rough_bias=-0.48)
    uv_bronze = atlas.set_slot(4, 'armor.lamellar.bronze', tint=(1.14, 0.88, 0.46), metallic=0.90, rough_bias=-0.26)

    m = SculptMesh()
    # Span: y = -0.66 .. +1.20 (1.86m Tunnel-Defense Rubber-Insulated Rail-Spanner Pike!)
    add_haft(m, -0.62, 0.82, 0.0185, 0.0175, uv_rubber, uv_grip=uv_hivis, uv_band=uv_bronze,
             grip_span=(-0.14, 0.16), bands=(-0.38, 0.42, 0.72), flute_amp=0.05, flute_freq=10)
    # Insulated rubber bumper boot (-0.66 .. -0.60)
    sweep_curve(m, [[0.0, -0.66, 0.0], [0.0, -0.60, 0.0]], [0.022, 0.025], [0.022, 0.025], uv_rubber, n_sides=12)

    # Glowing amber miner's brass cage-lamp bracketed at neck (y = +0.73 .. +0.86, z = -0.058)!
    sweep_curve(m, [[0.0, 0.84, 0.0], [0.0, 0.855, -0.058]], 0.007, 0.007, uv_bronze, n_sides=8)
    sweep_curve(m, [[0.0, 0.735, -0.058], [0.0, 0.760, -0.058]], [0.016, 0.024], [0.016, 0.024], uv_bronze, n_sides=12)
    sweep_curve(m, [[0.0, 0.760, -0.058], [0.0, 0.835, -0.058]], 0.020, 0.020, uv_amber, n_sides=12)
    sweep_curve(m, [[0.0, 0.835, -0.058], [0.0, 0.860, -0.058]], [0.024, 0.010], [0.024, 0.010], uv_bronze, n_sides=12)
    for k in range(4):
        a = 2.0 * math.pi * k / 4.0
        sweep_curve(m, [[0.023 * math.sin(a), 0.755, -0.058 + 0.023 * math.cos(a)],
                        [0.023 * math.sin(a), 0.840, -0.058 + 0.023 * math.cos(a)]], 0.0032, 0.0032, uv_bronze, n_sides=6)

    # Heavy cast-bronze C-JAWED RAIL-COUPLING SPANNER HOOK opening toward +Z (+0.84 .. +1.12, z = -0.02..+0.138) + top chisel spike (+1.20)!
    c_jaw = [
        [0.0, 0.835, 0.0],
        [0.0, 0.875, 0.088],
        [0.0, 0.920, 0.128],
        [0.0, 0.900, 0.045],
        [0.0, 0.975, -0.024],
        [0.0, 1.065, 0.038],
        [0.0, 1.095, 0.136],
    ]
    # Build clean lower wrench jaw + curved C-back + upper wrench hook + top pry spike!
    sweep_curve(m, [[0.0, 0.83, 0.0], [0.0, 0.95, -0.022], [0.0, 1.08, -0.012]],
                [0.024, 0.028, 0.024], [0.016, 0.018, 0.016], PbrAtlas512.UV_HERO, n_sides=10)
    # Lower wrench jaw (+Z)
    sweep_curve(m, [[0.0, 0.875, -0.010], [0.0, 0.885, 0.075], [0.0, 0.915, 0.126]],
                [0.022, 0.018, 0.010], [0.015, 0.013, 0.010], PbrAtlas512.UV_HERO, n_sides=8)
    # Upper curved coupling-spanner hook (+Z)
    sweep_curve(m, [[0.0, 1.055, -0.010], [0.0, 1.085, 0.075], [0.0, 1.040, 0.138]],
                [0.024, 0.020, 0.010], [0.016, 0.014, 0.010], PbrAtlas512.UV_HERO, n_sides=8)
    # Top third-rail pry-chisel spike (+1.06 .. +1.20)
    add_blade_loft(m, [(-0.022, 1.06), (-0.016, 1.16), (-0.010, 1.20)],
                   [(+0.022, 1.06), (+0.016, 1.16), (+0.010, 1.20)],
                   [0.016, 0.010, 0.002], uv_steel, fuller=0.10, diamond_sharp=0.45)

    P, N, UV, T = finalize_exact_span(m, 1.86)
    entry = make_entry('msh_tungang_third_rail_wrench_pike', 'Tungang Insulated Lamp & Third-Rail Wrench Pike',
                       'spear', 'tungang', 'Tungangs', 'Line Tunnel Arms',
                       blade=[0.84, 1.20], support=[0.0, 0.24, 0.0, 0.0, 0.56, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 24. msh_caravan_packhook_partisane (catch_twins_caravaneers, spear, 1.96m + wool Tassel_0)
# ==============================================================================
def build_24_caravan_packhook_partisane():
    atlas = PbrAtlas512()
    atlas.set_hero_base('metal.steel.hammered', tint=(0.90, 0.92, 0.96), contrast=1.22,
                        metallic=0.90, rough_bias=-0.26, repeat_y=2.2)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 232)
    rgh_im = Image.new('L', (256, 512), 62)
    hd = ImageDraw.Draw(hero_im)
    brass = (232, 192, 78, 248)
    hd.rectangle([108, 36, 148, 488], fill=(44, 48, 56, 210))
    # Twin caravan compass stars etched in brass
    for yc_s in (280, 390):
        hd.polygon([(128, yc_s - 28), (138, yc_s - 8), (158, yc_s), (138, yc_s + 8),
                    (128, yc_s + 28), (118, yc_s + 8), (98, yc_s), (118, yc_s - 8)], fill=brass)
    atlas.overlay_hero_art(hero_im, bump_strength=2.8, met_pil=met_im, rough_pil=rgh_im)

    uv_acacia = atlas.set_slot(0, 'wood.beam', tint=(0.64, 0.42, 0.24), contrast=1.20)
    uv_kilim = atlas.set_slot(1, 'yonni/sister-cup-kilim', tint=(1.06, 0.96, 0.88), contrast=1.22)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.18, 0.96, 0.50), metallic=0.92, rough_bias=-0.28)
    uv_wool = atlas.set_slot(3, 'cloth.rug.wool', tint=(0.96, 0.34, 0.20), contrast=1.2)

    m = SculptMesh()
    # Span: y = -0.70 .. +1.26 (1.96m Baggage-Train Winged Packhook Partisane!)
    add_haft(m, -0.64, 0.82, 0.0175, 0.0160, uv_acacia, uv_grip=uv_kilim, uv_band=uv_brass,
             grip_span=(-0.12, 0.14), bands=(-0.42, -0.24, 0.36, 0.58, 0.76))
    sweep_curve(m, [[0.0, -0.70, 0.0], [0.0, -0.63, 0.0]], [0.005, 0.020], [0.005, 0.020], uv_brass, n_sides=12)

    # Asymmetrical Partisane Wings at +0.84 .. +0.96:
    #   +Z: Heavy downward-curved BALE-HOOK lug (for hauling cargo & unhorsing raiders!)
    sweep_curve(m, [[0.0, 0.87, 0.010], [0.0, 0.89, 0.088], [0.0, 0.84, 0.136], [0.0, 0.795, 0.118]],
                [0.018, 0.014, 0.010, 0.003], [0.011, 0.009, 0.007, 0.0025], PbrAtlas512.UV_HERO, n_sides=10)
    #   -Z: Upturned parrying crescent lug
    sweep_curve(m, [[0.0, 0.86, -0.010], [0.0, 0.89, -0.078], [0.0, 0.965, -0.128]],
                [0.018, 0.014, 0.0035], [0.011, 0.009, 0.0025], PbrAtlas512.UV_HERO, n_sides=10)

    # Broad central Partisane spear blade (+0.83 .. +1.26)
    ys_p = np.linspace(0.83, 1.26, 22)
    sp_p, ed_p, th_p = [], [], []
    for y in ys_p:
        u = (y - 0.83) / 0.43
        hw = 0.048 * ((max(0.0, 1.0 - (u)) ** 0.78)) + 0.0012
        sp_p.append((-hw, y))
        ed_p.append((+hw, y))
        th_p.append(0.015 * (1.0 - 0.75 * u) + 0.0016)
    add_blade_loft(m, sp_p, ed_p, th_p, PbrAtlas512.UV_HERO, fuller=0.22, diamond_sharp=0.42)

    tassel = make_ribbon_or_plume_tassel([0.0, 0.785, 0.022], 0.120, 0.195, uv_kilim, uv_brass, uv_wool, n_strands=7)
    P, N, UV, T = finalize_exact_span(m, 1.96)
    entry = make_entry('msh_caravan_packhook_partisane', 'Caravaneer Brass-Studded Packhook Partisane',
                       'spear', 'catch_twins_caravaneers', 'Catch & Twins Caravaneers', 'Caravaneer Arms',
                       blade=[0.80, 1.26], support=[0.0, 0.24, 0.0, 0.0, 0.56, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel


# ==============================================================================
# 25. msh_kimr_bronze_horned_cestus_spear (kimr, spear, 1.98m)
# ==============================================================================
def build_25_kimr_bronze_horned_cestus_spear():
    atlas = PbrAtlas512()
    atlas.set_hero_base('metal.bronze.leafscale', tint=(1.14, 0.88, 0.44), contrast=1.22,
                        metallic=0.90, rough_bias=-0.26, repeat_y=2.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 210)
    rgh_im = Image.new('L', (256, 512), 56)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    turq = (44, 198, 192, 248)
    spond = (214, 68, 48, 245)
    # Minoan/Kimr Labyrinth meander & spondylus/turquoise double-axe motif on bronze mid-rib!
    hd.rectangle([106, 24, 150, 492], fill=(78, 54, 22, 220))
    for yc_m in (260, 370):
        hd.polygon([(84, yc_m - 26), (128, yc_m - 8), (172, yc_m - 26),
                    (172, yc_m + 26), (128, yc_m + 8), (84, yc_m + 26)], fill=spond, outline=turq, width=3)
        md.polygon([(84, yc_m - 26), (128, yc_m - 8), (172, yc_m - 26),
                    (172, yc_m + 26), (128, yc_m + 8), (84, yc_m + 26)], fill=40)
    atlas.overlay_hero_art(hero_im, bump_strength=3.2, met_pil=met_im, rough_pil=rgh_im)

    uv_wood = atlas.set_slot(0, 'wood.beam', tint=(0.56, 0.36, 0.24), contrast=1.2)
    uv_madder = atlas.set_slot(1, 'kimr/madder-labyrinth-weave', tint=(1.06, 0.94, 0.90), contrast=1.24)
    uv_horn = atlas.set_slot(2, 'armor.lamellar.horn', tint=(0.94, 0.80, 0.56), contrast=1.25, rough_bias=-0.26)
    uv_bronze = atlas.set_slot(3, 'armor.lamellar.bronze', tint=(1.14, 0.90, 0.46), metallic=0.90, rough_bias=-0.26)
    uv_mosaic = atlas.set_slot(4, 'kimr/turquoise-spondylus-mosaic', tint=(1.02, 1.02, 1.02), contrast=1.2)

    m = SculptMesh()
    # Span: y = -0.72 .. +1.26 (1.98m Labyrinth Corridor Horned-Guard Heavy Thrusting Dory!)
    add_haft(m, -0.52, 0.84, 0.0180, 0.0165, uv_wood, uv_grip=uv_madder, uv_band=uv_mosaic,
             grip_span=(-0.12, 0.13), bands=(-0.28, 0.44, 0.76))

    # Bronze SAUROTER lizard-spike butt-ferrule (-0.72 .. -0.51, heavy 4-flanged pyramidal counter-spike!)
    sweep_curve(m, [[0.0, -0.72, 0.0], [0.0, -0.56, 0.0], [0.0, -0.51, 0.0]],
                [0.003, 0.024, 0.020], [0.003, 0.024, 0.020], uv_bronze, n_sides=4)

    # Twin curved banded AUROCHS-HORN hand-stop guards just ahead of grip (y = +0.14 .. +0.24, sweeping to z = +-0.128!)
    sweep_curve(m, [[0.0, 0.135, 0.0], [0.0, 0.178, 0.0]], 0.025, 0.023, uv_bronze, n_sides=12)
    for sgn in (-1.0, 1.0):
        horn_pts = [
            [0.0, 0.158, sgn * 0.014],
            [0.0, 0.192, sgn * 0.082],
            [0.0, 0.145, sgn * 0.126],
            [0.0, 0.075, sgn * 0.112],
        ]
        sweep_curve(m, horn_pts, [0.018, 0.015, 0.010, 0.0035], [0.016, 0.013, 0.009, 0.0035], uv_horn, n_sides=10)

    # Wide mid-ribbed Minoan bronze leaf spearhead (+0.83 .. +1.26)
    ys_d = np.linspace(0.83, 1.26, 24)
    sp_d, ed_d, th_d = [], [], []
    for y in ys_d:
        u = (y - 0.83) / 0.43
        hw = 0.054 * math.sin(math.pi * (0.14 + 0.86 * u)) if u < 0.34 else 0.054 * ((max(0.0, 1.0 - (u - 0.34) / 0.66)) ** 0.80)
        hw = max(0.0014, hw)
        sp_d.append((-hw, y))
        ed_d.append((+hw, y))
        th_d.append(0.019 * (1.0 - 0.76 * u) + 0.0018)
    add_blade_loft(m, sp_d, ed_d, th_d, PbrAtlas512.UV_HERO, fuller=0.12, diamond_sharp=0.50)

    P, N, UV, T = finalize_exact_span(m, 1.98)
    entry = make_entry('msh_kimr_bronze_horned_cestus_spear', 'Kimr Aurochs-Horned Bronze Labyrinth Dory',
                       'spear', 'kimr', 'Kimr', 'Labyrinth Canyon Arms',
                       blade=[0.83, 1.26], support=[0.0, 0.25, 0.0, 0.0, 0.56, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 26. msh_fell_icecutter_war_pick (fellgangs, axe, 1.04m)
# ==============================================================================
def build_26_fell_icecutter_war_pick():
    atlas = PbrAtlas512()
    atlas.set_hero_base('armor.uruk.slab_iron', tint=(0.56, 0.58, 0.64), contrast=1.26,
                        metallic=0.88, rough_bias=-0.16, repeat_y=2.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    copper = (218, 128, 74, 248)
    for yr in range(70, 450, 56):
        hd.ellipse([112, yr - 10, 144, yr + 10], fill=copper)
    atlas.overlay_hero_art(hero_im, met_val=0.90, rough_val=0.28, bump_strength=3.0)

    uv_tar_ash = atlas.set_slot(0, 'wood.totem.adzed.b', tint=(0.30, 0.24, 0.20), contrast=1.22, rough_bias=-0.12)
    uv_plaid = atlas.set_slot(1, 'fellgang/roadsign-plaid-salvage', tint=(1.04, 0.98, 0.92), contrast=1.2)
    uv_copper = atlas.set_slot(2, 'dalab/cahokia-copper-repousse', tint=(1.16, 0.72, 0.44), metallic=0.90, rough_bias=-0.24)
    uv_iron = atlas.set_slot(3, 'metal.steel.hammered', tint=(0.68, 0.72, 0.78), metallic=0.88, rough_bias=-0.20)

    m = SculptMesh()
    # Span: y = -0.28 .. +0.76 (1.04m Blakhed Cliff & Glacier Bec-de-Corbin War-Pick!)
    add_haft(m, -0.24, 0.62, 0.0175, 0.0185, uv_tar_ash, uv_grip=uv_plaid, uv_band=uv_copper,
             grip_span=(-0.16, 0.14), bands=(-0.20, 0.34))
    # Iron ice-crampon butt spike (-0.28 .. -0.23) + copper-riveted side langets (+0.38 .. +0.63)
    sweep_curve(m, [[0.0, -0.28, 0.0], [0.0, -0.23, 0.0]], [0.004, 0.020], [0.004, 0.020], uv_iron, n_sides=8)
    for sx in (-1.0, 1.0):
        sweep_curve(m, [[sx * 0.017, 0.38, 0.0], [sx * 0.018, 0.63, 0.0]], 0.005, 0.007, uv_copper, n_sides=8)

    # Heavy copper-riveted socket (+0.56 .. +0.65)
    sweep_curve(m, [[0.0, 0.56, 0.0], [0.0, 0.605, 0.0], [0.0, 0.65, 0.0]],
                [0.022, 0.028, 0.022], [0.020, 0.025, 0.020], PbrAtlas512.UV_HERO, n_sides=10)
    # +Z BEC-DE-CORBIN ARMOR & ICE SPIKE: long downward-curved bog-iron pick (z = +0.015 .. +0.215)!
    pick_pts = [
        [0.0, 0.618, 0.014],
        [0.0, 0.612, 0.088],
        [0.0, 0.585, 0.158],
        [0.0, 0.535, 0.215],
    ]
    sweep_curve(m, pick_pts, [0.024, 0.018, 0.011, 0.0025], [0.015, 0.012, 0.008, 0.0020], PbrAtlas512.UV_HERO, n_sides=8)

    # -Z COPPER-RIVETED 4-CLAW HAMMER POLL (z = -0.015 .. -0.095)
    sweep_curve(m, [[0.0, 0.605, -0.014], [0.0, 0.605, -0.078]], [0.022, 0.026], [0.018, 0.022], uv_copper, n_sides=8)
    for dy_c in (-0.012, 0.012):
        for dx_c in (-0.010, 0.010):
            sweep_curve(m, [[dx_c, 0.605 + dy_c, -0.075], [dx_c, 0.605 + dy_c, -0.098]],
                        [0.008, 0.002], [0.008, 0.002], uv_iron, n_sides=6)

    # Top glacier-thrusting diamond spike (+0.64 .. +0.76)
    add_blade_loft(m, [(-0.018, 0.64), (-0.011, 0.71), (-0.0015, 0.76)],
                   [(+0.018, 0.64), (+0.011, 0.71), (+0.0015, 0.76)],
                   [0.016, 0.010, 0.002], uv_iron, fuller=0.08, diamond_sharp=0.52)

    P, N, UV, T = finalize_exact_span(m, 1.04)
    entry = make_entry('msh_fell_icecutter_war_pick', 'Fellgang Bog-Iron & Copper Icecutter War-Pick',
                       'axe', 'fellgangs', 'Fellgangs', 'Blakhed Rift Arms',
                       blade=[0.53, 0.76], support=[0.0, -0.15, 0.0, 0.0, 0.34, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 27. msh_lizardman_fang_macuahuitl (lizardmen, sword, 1.28m)
# ==============================================================================
def build_27_lizardman_fang_macuahuitl():
    atlas = PbrAtlas512()
    atlas.set_hero_base('lizardmen/shang-leiwen-lamellar', tint=(0.68, 1.08, 0.84), contrast=1.26,
                        metallic=0.78, rough_bias=-0.20, repeat_y=2.4)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 210)
    rgh_im = Image.new('L', (256, 512), 68)
    hd = ImageDraw.Draw(hero_im)
    bronze_gold = (224, 184, 76, 248)
    verdigris = (46, 152, 118, 235)
    # Shang-Mesoamerican archaic bronze taotie thunder-scrolls down central spine!
    hd.rectangle([74, 20, 182, 492], fill=verdigris, outline=bronze_gold, width=5)
    for yc_t in (110, 220, 330, 440):
        hd.rounded_rectangle([90, yc_t - 32, 166, yc_t + 32], radius=10, outline=bronze_gold, width=4)
        hd.ellipse([98, yc_t - 10, 118, yc_t + 10], fill=bronze_gold)
        hd.ellipse([138, yc_t - 10, 158, yc_t + 10], fill=bronze_gold)
    atlas.overlay_hero_art(hero_im, bump_strength=3.4, met_pil=met_im, rough_pil=rgh_im)

    uv_obs = atlas.set_slot(0, 'andaru/obsidian-tachylite-scale', tint=(0.46, 0.52, 0.62), contrast=1.35, metallic=0.44, rough_bias=-0.52)
    uv_jade = atlas.set_slot(1, 'hueru-kuran/baleen-nephrite-lamellar', tint=(0.48, 1.16, 0.72), contrast=1.18, rough_bias=-0.42)
    uv_bronze = atlas.set_slot(2, 'metal.bronze.leafscale', tint=(0.88, 1.04, 0.68), metallic=0.88, rough_bias=-0.24)
    uv_scute = atlas.set_slot(3, 'leather.reptile.scute', tint=(0.44, 0.62, 0.42), contrast=1.22)

    m = SculptMesh()
    # Span: y = -0.28 .. +1.00 (1.28m Shang-Mesoamerican Taotie Bronze & Obsidian-Fang Greatsword!)
    add_haft(m, -0.22, 0.055, 0.0175, 0.0185, uv_bronze, uv_grip=uv_scute, uv_band=uv_jade,
             grip_span=(-0.19, 0.03), bands=())
    # Carved green nephrite jade Bi-disc pommel (-0.28 .. -0.22)
    add_torus_ring(m, [0.0, -0.252, 0.0], 0.025, 0.0085, 0.0095, uv_jade, axis='x', n_seg=20)
    # Sculpted bronze Taotie serpent-jaw crossguard (+0.055 .. +0.115, z = +-0.095)
    sweep_curve(m, [[0.0, 0.088, -0.095], [0.0, 0.068, -0.045], [0.0, 0.075, 0.0],
                    [0.0, 0.068, +0.045], [0.0, 0.088, +0.095]],
                [0.008, 0.018, 0.026, 0.018, 0.008], [0.008, 0.015, 0.020, 0.015, 0.008], uv_bronze, n_sides=12)

    # Archaic Shang patinated bronze spine core (+0.08 .. +1.00)
    ys_c = np.linspace(0.08, 1.00, 26)
    sp_c, ed_c, th_c = [], [], []
    for y in ys_c:
        u = (y - 0.08) / 0.92
        hw = 0.036 * (1.0 - 0.28 * (u ** 1.4)) if u < 0.88 else 0.026 * max(0.06, 1.0 - (u - 0.88) / 0.12)
        sp_c.append((-hw, y))
        ed_c.append((+hw, y))
        th_c.append(0.018 * (1.0 - 0.35 * u) + 0.002)
    add_blade_loft(m, sp_c, ed_c, th_c, PbrAtlas512.UV_HERO, fuller=0.12, diamond_sharp=0.45)

    # 14 Curved razor black-obsidian SERPENT FANGS (7 along +Z, 7 along -Z)!
    for yt in np.linspace(0.16, 0.89, 7):
        u = (yt - 0.08) / 0.92
        hw = 0.036 * (1.0 - 0.28 * (u ** 1.4))
        for sgn in (-1.0, 1.0):
            fang_pts = [
                [0.0, yt - 0.018, sgn * (hw - 0.006)],
                [0.0, yt + 0.004, sgn * (hw + 0.022)],
                [0.0, yt + 0.028, sgn * (hw + 0.036)],
            ]
            sweep_curve(m, fang_pts, [0.016, 0.010, 0.0015], [0.0065, 0.0045, 0.0012], uv_obs, n_sides=8)

    P, N, UV, T = finalize_exact_span(m, 1.28)
    entry = make_entry('msh_lizardman_fang_macuahuitl', 'Lizardman Shang-Bronze & Obsidian-Fang Macuahuitl',
                       'sword', 'lizardmen', 'Lizardmen', 'Lizardmen Meshy',
                       blade=[0.09, 1.00], support=[0.0, -0.15, 0.0, 0.0, -0.15, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 28. msh_frog_tongue_grapnel_whip (frogmen, mace, 0.98m + Tassel_0 3-barbed tongue-grapnel!)
# ==============================================================================
def build_28_frog_tongue_grapnel_whip():
    atlas = PbrAtlas512()
    atlas.set_hero_base('beast-riders/hairpipe-bone-breastplate', tint=(0.88, 0.84, 0.72), contrast=1.22, repeat_y=2.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    bog_green = (54, 108, 58, 225)
    amber_eye = (244, 188, 38, 250)
    # Carved bog-totem chevrons & golden amphibian eye spots on carved bone frog-head!
    for yg in range(60, 460, 56):
        hd.line([(36, yg), (128, yg - 24), (220, yg)], fill=bog_green, width=8)
    hd.ellipse([76, 120, 180, 210], fill=amber_eye, outline=(24, 28, 18, 245), width=5)
    hd.rectangle([92, 158, 164, 172], fill=(18, 18, 18, 250))  # horizontal goat/frog pupil!
    atlas.overlay_hero_art(hero_im, met_val=0.06, rough_val=0.44, bump_strength=3.2)

    uv_toad = atlas.set_slot(0, 'skin.amphibian.warty_toad', tint=(0.76, 0.92, 0.62), contrast=1.24)
    uv_bone = atlas.set_slot(1, 'plaster.ganch.carved', tint=(0.90, 0.86, 0.74), contrast=0.92, rough_bias=-0.16)
    uv_gut = atlas.set_slot(2, 'fibre.rope', tint=(0.72, 0.36, 0.28), contrast=1.25, rough_bias=-0.18)
    uv_bronze = atlas.set_slot(3, 'metal.bronze.leafscale', tint=(1.08, 0.88, 0.44), metallic=0.90, rough_bias=-0.26)
    uv_eye = atlas.set_slot(4, 'cloth.silk', tint=(1.28, 0.94, 0.18), rough_bias=-0.42)

    m = SculptMesh()
    # Carved bog-bone & toadskin frog-totem handle spanning y = -0.26 .. +0.72 (0.98m rigid span!)
    add_haft(m, -0.22, 0.56, 0.0175, 0.0205, uv_bone, uv_grip=uv_toad, uv_band=uv_bronze,
             grip_span=(-0.15, 0.14), bands=(-0.18, 0.32, 0.50))
    sweep_curve(m, [[0.0, -0.26, 0.0], [0.0, -0.21, 0.0]], [0.012, 0.023], [0.012, 0.023], uv_bronze, n_sides=10)

    # Sculpted open-mouthed BULLFROG TOTEM HEAD at top (+0.55 .. +0.72):
    # Lower jaw jutting toward +Z, upper skull/snout arching to +0.72, twin bulging golden frog eyes on +-X!
    sweep_curve(m, [[0.0, 0.55, 0.0], [0.0, 0.63, -0.008], [0.0, 0.72, 0.018]],
                [0.026, 0.038, 0.016], [0.028, 0.042, 0.022], PbrAtlas512.UV_HERO, n_sides=12)
    sweep_curve(m, [[0.0, 0.56, 0.008], [0.0, 0.61, 0.052], [0.0, 0.65, 0.068]],
                [0.020, 0.016, 0.008], [0.028, 0.024, 0.014], uv_bone, n_sides=10)
    for sx in (-1.0, 1.0):
        sweep_curve(m, [[sx * 0.028, 0.645, -0.004], [sx * 0.048, 0.655, 0.004]], [0.015, 0.013], [0.015, 0.013], uv_eye, n_sides=10)

    # Dynamic 3-node Tassel_0 -> Tassel_0_tip: braided swamp-gut lash + 3-barbed bronze tongue-grapnel!
    m1 = SculptMesh()
    zs1 = np.linspace(0.0, 0.170, 12)
    sweep_curve(m1, [[0.003 * math.sin(4 * math.pi * z / 0.17), 0.0, z] for z in zs1],
                0.0085, 0.0085, uv_gut, n_sides=10, flute_amp=0.12, flute_freq=6)
    m2 = SculptMesh()
    sweep_curve(m2, [[0.0, 0.0, z] for z in np.linspace(0.0, 0.145, 9)], 0.0080, 0.0080, uv_gut, n_sides=10, flute_amp=0.12, flute_freq=6)
    # Central bronze grapnel shank (0.135 .. 0.220) + 3 recurved harpoon barbs at 120 degrees!
    sweep_curve(m2, [[0.0, 0.0, 0.135], [0.0, 0.0, 0.195], [0.0, 0.0, 0.225]],
                [0.015, 0.018, 0.003], [0.015, 0.018, 0.003], uv_bronze, n_sides=10)
    for k in range(3):
        a = 2.0 * math.pi * k / 3.0
        dx, dy = math.cos(a), math.sin(a)
        fluke = [
            [0.006 * dx, 0.006 * dy, 0.205],
            [0.038 * dx, 0.038 * dy, 0.185],
            [0.056 * dx, 0.056 * dy, 0.145],
        ]
        sweep_curve(m2, fluke, [0.011, 0.008, 0.002], [0.008, 0.006, 0.002], uv_bronze, n_sides=8)

    tassel = {'translation': [0.0, 0.640, 0.032], 'l1': 0.170, 'l2': 0.220, 'seg1': m1.finalize(), 'seg2': m2.finalize()}
    P, N, UV, T = finalize_exact_span(m, 0.98)
    entry = make_entry('msh_frog_tongue_grapnel_whip', 'Frogman Bone-Totem & Bronze Tongue-Grapnel Whip',
                       'mace', 'frogmen', 'Frogmen', 'Fen & Thunderdome Arms',
                       blade=[0.56, 0.72], support=[0.0, -0.14, 0.0, 0.0, 0.22, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel


# ==============================================================================
# 29. msh_bandit_hullcutter_boarding_axe (bandits, axe, 1.16m)
# ==============================================================================
def build_29_bandit_hullcutter_boarding_axe():
    atlas = PbrAtlas512()
    atlas.set_hero_base('bandits/shipbreaker-riveted-patchwork', tint=(0.86, 0.82, 0.78), contrast=1.25,
                        metallic=0.84, rough_bias=-0.14, repeat_y=2.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 238)
    rgh_im = Image.new('L', (256, 512), 54)
    hd = ImageDraw.Draw(hero_im)
    # Bright freshly ground steel bevel along +Z cutting edge (x=185..255) + rusted hull-plate rivet seam!
    hd.rectangle([186, 10, 255, 502], fill=(218, 224, 232, 225))
    hd.line([(92, 16), (92, 496)], fill=(38, 32, 28, 230), width=5)
    for yr in range(44, 480, 48):
        hd.ellipse([66, yr - 8, 82, yr + 8], fill=(168, 128, 88, 245))
    atlas.overlay_hero_art(hero_im, bump_strength=3.0, met_pil=met_im, rough_pil=rgh_im)

    uv_timber = atlas.set_slot(0, 'wood.totem.adzed.b', tint=(0.46, 0.34, 0.24), contrast=1.22)
    uv_mud = atlas.set_slot(1, 'bandits/desert-bandolier-mudcloth', tint=(1.04, 0.96, 0.88), contrast=1.2)
    uv_rebar = atlas.set_slot(2, 'armor.uruk.slab_iron', tint=(0.58, 0.54, 0.50), metallic=0.86, rough_bias=-0.10)
    uv_steel = atlas.set_slot(3, 'metal.steel.hammered', tint=(0.82, 0.85, 0.90), metallic=0.90, rough_bias=-0.24)

    m = SculptMesh()
    # Span: y = -0.32 .. +0.84 (1.16m Aral Ship-Wrecker Two-Handed Hullcutter Boarding Axe!)
    add_haft(m, -0.28, 0.76, 0.0185, 0.0200, uv_timber, uv_grip=uv_mud, uv_band=uv_rebar,
             grip_span=(-0.18, 0.15), bands=(-0.24, 0.32, 0.48))
    # Welded rebar pry-nut pommel (-0.32 .. -0.27) + chain-wrapped throat (+0.44 .. +0.56)
    sweep_curve(m, [[0.0, -0.32, 0.0], [0.0, -0.27, 0.0]], [0.012, 0.024], [0.012, 0.024], uv_rebar, n_sides=6)
    for yc_ch in (0.46, 0.50, 0.54):
        add_torus_ring(m, [0.0, yc_ch, 0.0], 0.024, 0.0055, 0.0055, uv_rebar, axis='y', n_seg=14)

    # +Z SALVAGED STEEL HULL-PLATE BEARDED AXE BLADE (+0.48 .. +0.81, z = +0.016 .. +0.205, deep wrecker's beard!)
    add_axe_bit(m, y_mid=0.675, z_root=0.016, z_edge=0.185, h_root=0.16, h_edge=0.28,
                th_root=0.016, th_edge=0.002, uv_rect=PbrAtlas512.UV_HERO,
                beard_drop=0.075, horn_lift=0.015, edge_bulge=0.024, sgn=1.0)
    # -Z RIVET-BUSTER PRY-HOOK POLL (z = -0.016 .. -0.138) + top hull-punch spike (+0.75 .. +0.84)
    sweep_curve(m, [[0.0, 0.70, -0.015], [0.0, 0.71, -0.088], [0.0, 0.65, -0.138]],
                [0.022, 0.016, 0.004], [0.015, 0.012, 0.004], uv_rebar, n_sides=8)
    sweep_curve(m, [[0.0, 0.75, 0.0], [0.0, 0.84, 0.0]], [0.020, 0.003], [0.018, 0.003], uv_steel, n_sides=8)

    P, N, UV, T = finalize_exact_span(m, 1.16)
    entry = make_entry('msh_bandit_hullcutter_boarding_axe', 'Aral Shipbreaker Rivet-Buster Boarding Axe',
                       'axe', 'bandits', 'Bandits & Outlaws', 'Aral & Desert Outlaw Arms',
                       blade=[0.48, 0.84], support=[0.0, -0.16, 0.0, 0.0, 0.36, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 30. msh_mariner_grapnel_boarding_pike (ring_sea_mariners, spear, 1.98m)
# ==============================================================================
def build_30_mariner_grapnel_boarding_pike():
    atlas = PbrAtlas512()
    atlas.set_hero_base('metal.steel.hammered', tint=(0.90, 0.94, 0.98), contrast=1.22,
                        metallic=0.92, rough_bias=-0.28, repeat_y=2.2)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    brass = (232, 192, 78, 248)
    hd.rectangle([108, 30, 148, 492], fill=(42, 48, 58, 210))
    # Anchor & compass-rose etching at base of boarding spike
    hd.line([(128, 350), (128, 440)], fill=brass, width=5)
    hd.arc([98, 390, 158, 448], start=0, end=180, fill=brass, width=5)
    atlas.overlay_hero_art(hero_im, met_val=0.90, rough_val=0.25, bump_strength=2.8)

    uv_teak = atlas.set_slot(0, 'wood.beam', tint=(0.54, 0.36, 0.22), contrast=1.20)
    uv_tar_rope = atlas.set_slot(1, 'fibre.rope', tint=(0.36, 0.30, 0.24), contrast=1.25)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.18, 0.96, 0.50), metallic=0.92, rough_bias=-0.28)
    uv_jack = atlas.set_slot(3, 'pirates/hooked-sun-jack', tint=(1.04, 0.96, 0.92), contrast=1.2)

    m = SculptMesh()
    # Span: y = -0.70 .. +1.28 (1.98m Three-Fluked Corsair Rigging-Grapnel Boarding Pike!)
    add_haft(m, -0.64, 0.86, 0.0175, 0.0160, uv_teak, uv_grip=uv_jack, uv_band=uv_brass,
             grip_span=(-0.12, 0.14), bands=(-0.40, 0.54))
    sweep_curve(m, [[0.0, -0.70, 0.0], [0.0, -0.63, 0.0]], [0.005, 0.020], [0.005, 0.020], uv_brass, n_sides=12)
    # Sculpted tarred-rope TURK'S-HEAD KNOTS along shaft!
    for y_tk in (-0.13, 0.15, 0.44, 0.78):
        add_torus_ring(m, [0.0, y_tk, 0.0], 0.0185, 0.0065, 0.0095, uv_tar_rope, axis='y', n_seg=18, tooth_amp=0.10, tooth_freq=9)

    # Brass grapnel crown (+0.85 .. +0.94) + THREE recurved brass rigging-grapnel flukes at 120 degrees!
    sweep_curve(m, [[0.0, 0.84, 0.0], [0.0, 0.90, 0.0], [0.0, 0.95, 0.0]],
                [0.020, 0.026, 0.020], [0.020, 0.026, 0.020], uv_brass, n_sides=14)
    for k in range(3):
        ang = 2.0 * math.pi * k / 3.0  # k=0 at +Z, k=1,2 at +-120 deg!
        dx, dz = math.sin(ang), math.cos(ang)
        fluke = [
            [0.012 * dx, 0.915, 0.012 * dz],
            [0.068 * dx, 0.895, 0.068 * dz],
            [0.118 * dx, 0.935, 0.118 * dz],
            [0.128 * dx, 0.995, 0.128 * dz],
        ]
        sweep_curve(m, fluke, [0.015, 0.012, 0.009, 0.003], [0.012, 0.010, 0.008, 0.003], uv_brass, n_sides=10)

    # Central 4-ribbed steel boarding spike (+0.93 .. +1.28)
    ys_s = np.linspace(0.93, 1.28, 20)
    sp_s = [(-max(0.0012, 0.028 * (max(0.0, 1.0 - (y - 0.93) / 0.35)) ** 0.85), y) for y in ys_s]
    ed_s = [(+max(0.0012, 0.028 * (max(0.0, 1.0 - (y - 0.93) / 0.35)) ** 0.85), y) for y in ys_s]
    th_s = [0.022 * (1.0 - 0.82 * (y - 0.93) / 0.35) + 0.0015 for y in ys_s]
    add_blade_loft(m, sp_s, ed_s, th_s, PbrAtlas512.UV_HERO, fuller=0.10, diamond_sharp=0.52)

    P, N, UV, T = finalize_exact_span(m, 1.98)
    entry = make_entry('msh_mariner_grapnel_boarding_pike', 'Ring-Sea Corsair Three-Fluke Grapnel Boarding Pike',
                       'spear', 'ring_sea_mariners', 'Ring Sea Mariners', 'Corsair Arms',
                       blade=[0.88, 1.28], support=[0.0, 0.25, 0.0, 0.0, 0.58, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 31. msh_screamer_tuning_fork_man_catcher (screamers, spear, 1.94m)
# ==============================================================================
def build_31_screamer_tuning_fork_man_catcher():
    atlas = PbrAtlas512()
    atlas.set_hero_base('historians/procrastinator-bronze-etched', tint=(1.18, 0.96, 0.48), contrast=1.24,
                        metallic=0.90, rough_bias=-0.26, repeat_y=2.2)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # Perforated Hexahedron acoustic resonator holes & frequency wave etchings!
    for yh in range(44, 476, 38):
        for xh in (68, 128, 188):
            hd.ellipse([xh - 11, yh - 11, xh + 11, yh + 11], fill=(22, 20, 18, 245), outline=(248, 212, 92, 245), width=2)
    atlas.overlay_hero_art(hero_im, met_val=0.85, rough_val=0.35, bump_strength=3.4)

    uv_wood = atlas.set_slot(0, 'screamers/dot-skull-hardwood', tint=(1.02, 0.96, 0.90), contrast=1.22)
    uv_salv = atlas.set_slot(1, 'screamers/plastic-rust-mosaic', tint=(1.04, 0.98, 0.92), contrast=1.2)
    uv_brass = atlas.set_slot(2, 'armor.lamellar.bronze', tint=(1.20, 0.98, 0.50), metallic=0.92, rough_bias=-0.28)
    uv_steel = atlas.set_slot(3, 'metal.paktong.brushed', tint=(0.90, 0.94, 0.98), metallic=0.92, rough_bias=-0.28)

    m = SculptMesh()
    # Span: y = -0.70 .. +1.24 (1.94m Hexahedron Acoustic Tuning-Fork Man-Catcher!)
    add_haft(m, -0.64, 0.78, 0.0175, 0.0165, uv_wood, uv_grip=uv_salv, uv_band=uv_brass,
             grip_span=(-0.12, 0.14), bands=(-0.38, 0.38, 0.68))
    sweep_curve(m, [[0.0, -0.70, 0.0], [0.0, -0.63, 0.0]], [0.005, 0.020], [0.005, 0.020], uv_brass, n_sides=12)

    # Perforated cylindrical brass Hexahedron acoustic resonator drum at fork base (+0.77 .. +0.88)
    sweep_curve(m, [[0.0, 0.77, 0.0], [0.0, 0.825, 0.0], [0.0, 0.88, 0.0]],
                [0.022, 0.036, 0.026], [0.022, 0.036, 0.026], PbrAtlas512.UV_HERO, n_sides=16)

    # Twin wide U-shaped serrated brass TUNING-FORK PRONGS (+0.87 .. +1.24, z = +-0.132) + inward spring-barbs!
    for sgn in (-1.0, 1.0):
        u_prong = [
            [0.0, 0.875, sgn * 0.012],
            [0.0, 0.900, sgn * 0.105],
            [0.0, 0.960, sgn * 0.136],
            [0.0, 1.090, sgn * 0.136],
            [0.0, 1.190, sgn * 0.122],
            [0.0, 1.240, sgn * 0.092],
        ]
        sweep_curve(m, u_prong, [0.018, 0.016, 0.015, 0.014, 0.012, 0.008],
                    [0.011, 0.010, 0.009, 0.009, 0.008, 0.006], PbrAtlas512.UV_HERO, n_sides=10)
        # Inward-angled spring-steel barbs to pin necks/limbs without lethal severing!
        for yb in (0.98, 1.05, 1.12, 1.19):
            z_base = sgn * (0.134 if yb < 1.15 else 0.122)
            sweep_curve(m, [[0.0, yb + 0.012, z_base], [0.0, yb - 0.026, z_base - sgn * 0.048]],
                        [0.007, 0.002], [0.005, 0.002], uv_steel, n_sides=6)

    P, N, UV, T = finalize_exact_span(m, 1.94)
    entry = make_entry('msh_screamer_tuning_fork_man_catcher', 'Hexahedron Acoustic Tuning-Fork Man-Catcher',
                       'spear', 'screamers', 'Screamers', 'Hexahedron & Ruin Cult Arms',
                       blade=[0.87, 1.24], support=[0.0, 0.24, 0.0, 0.0, 0.56, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 32. msh_slave_catcher_man_catcher (captives_and_arena, spear, 1.96m + chain Tassel_0!)
# ==============================================================================
def build_32_slave_catcher_man_catcher():
    atlas = PbrAtlas512()
    atlas.set_hero_base('armor.lamellar.iron', tint=(0.52, 0.54, 0.60), contrast=1.25,
                        metallic=0.88, rough_bias=-0.18, repeat_y=2.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    for yr in range(50, 470, 52):
        hd.ellipse([108, yr - 10, 148, yr + 10], fill=(192, 152, 68, 240))
    atlas.overlay_hero_art(hero_im, met_val=0.88, rough_val=0.32, bump_strength=2.8)

    uv_wood = atlas.set_slot(0, 'wood.totem.adzed.b', tint=(0.42, 0.28, 0.20), contrast=1.2)
    uv_leather = atlas.set_slot(1, 'leather.pteruges.studded', tint=(0.56, 0.32, 0.20), contrast=1.2)
    uv_iron = atlas.set_slot(2, 'metal.steel.hammered', tint=(0.64, 0.66, 0.72), metallic=0.88, rough_bias=-0.20)
    uv_brass = atlas.set_slot(3, 'armor.lamellar.bronze', tint=(1.12, 0.88, 0.44), metallic=0.88, rough_bias=-0.24)

    m = SculptMesh()
    # Span: y = -0.70 .. +1.26 (1.96m Manhunter Iron Sasumata Collar-Fork Polearm!)
    add_haft(m, -0.64, 0.86, 0.0175, 0.0165, uv_wood, uv_grip=uv_leather, uv_band=uv_iron,
             grip_span=(-0.12, 0.14), bands=(-0.38, 0.44, 0.62, 0.80))
    sweep_curve(m, [[0.0, -0.70, 0.0], [0.0, -0.63, 0.0]], [0.005, 0.020], [0.005, 0.020], uv_iron, n_sides=10)
    # Anti-grab iron studs along upper shaft (+0.60 .. +0.82) so captives cannot pull the pole!
    for ys_sp in (0.64, 0.71, 0.78):
        for k in range(4):
            a = 2.0 * math.pi * k / 4.0 + 0.4 * ys_sp
            sweep_curve(m, [[0.012 * math.sin(a), ys_sp, 0.012 * math.cos(a)],
                            [0.032 * math.sin(a), ys_sp, 0.032 * math.cos(a)]], [0.006, 0.0018], [0.006, 0.0018], uv_iron, n_sides=6)

    # Wide sprung iron SASUMATA crescent neck-clamp (+0.86 .. +1.26, z = +-0.148) with inward ratcheting teeth!
    sweep_curve(m, [[0.0, 0.84, 0.0], [0.0, 0.91, 0.0]], [0.022, 0.026], [0.022, 0.026], uv_brass, n_sides=12)
    for sgn in (-1.0, 1.0):
        # Curved crescent jaw opening at top between z = -0.072 and +0.072
        angs = np.linspace(-0.46 * math.pi, 0.34 * math.pi, 16)
        jaw_pts = [[0.0, 1.08 + 0.175 * math.sin(a), sgn * (0.018 + 0.132 * math.cos(a))] for a in angs]
        sweep_curve(m, jaw_pts, 0.015, 0.010, PbrAtlas512.UV_HERO, n_sides=10)
        # Outward scroll horn at tip (y = +1.26)
        sweep_curve(m, [[0.0, 1.23, sgn * 0.082], [0.0, 1.26, sgn * 0.118]], [0.012, 0.004], [0.009, 0.004], PbrAtlas512.UV_HERO, n_sides=8)
        # Inward ratcheting spring teeth!
        for a_t in (-0.18 * math.pi, 0.04 * math.pi, 0.22 * math.pi):
            yt = 1.08 + 0.175 * math.sin(a_t)
            zt = sgn * (0.018 + 0.132 * math.cos(a_t))
            sweep_curve(m, [[0.0, yt, zt], [0.0, yt - 0.022, zt - sgn * 0.042]], [0.008, 0.002], [0.006, 0.002], uv_iron, n_sides=6)

    # Dynamic Tassel_0 iron manacle chain & shackle ring!
    def build_shackle_ring(m2, z0, l2):
        add_torus_ring(m2, [0.0, 0.0, l2 - 0.030], 0.028, 0.006, 0.006, uv_iron, axis='x', n_seg=18)

    tassel = make_chain_tassel([0.0, 0.835, 0.022], l1=0.140, l2=0.175, uv_chain=uv_iron,
                               tip_builder_fn=build_shackle_ring, z_chain_end_2=0.115, link_r=0.012, wire_r=0.0040, n_links_1=5, n_links_2=4)
    P, N, UV, T = finalize_exact_span(m, 1.96)
    entry = make_entry('msh_slave_catcher_man_catcher', 'Manhunter Sprung-Iron Sasumata Collar-Catcher',
                       'spear', 'captives_and_arena', 'Captives & Arena', 'Gladiator Panoply',
                       blade=[0.88, 1.26], support=[0.0, 0.24, 0.0, 0.0, 0.56, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel


# ==============================================================================
# 33. msh_hazmat_cauterizing_fumarole_lance (hazmat_and_trades, spear, 1.88m)
# ==============================================================================
def build_33_hazmat_cauterizing_fumarole_lance():
    atlas = PbrAtlas512()
    atlas.set_hero_base('armor.lamellar.bronze', tint=(1.18, 0.94, 0.46), contrast=1.22,
                        metallic=0.90, rough_bias=-0.26, repeat_y=2.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 230)
    rgh_im = Image.new('L', (256, 512), 55)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    # Perforated brass burner shroud glowing hot orange-white inside every vent hole!
    for yv in range(52, 468, 46):
        for xv in (42, 98, 158, 214):
            hd.ellipse([xv - 14, yv - 14, xv + 14, yv + 14], fill=(255, 138, 24, 250), outline=(48, 32, 14, 245), width=3)
            hd.ellipse([xv - 6, yv - 6, xv + 6, yv + 6], fill=(255, 232, 128, 255))
            md.ellipse([xv - 14, yv - 14, xv + 14, yv + 14], fill=20)
    atlas.overlay_hero_art(hero_im, bump_strength=3.2, met_pil=met_im, rough_pil=rgh_im)

    uv_copper = atlas.set_slot(0, 'dalab/cahokia-copper-repousse', tint=(1.20, 0.72, 0.44), metallic=0.90, rough_bias=-0.28)
    uv_lead = atlas.set_slot(1, 'cloth.lead.oiled', tint=(0.48, 0.50, 0.48), contrast=1.2)
    uv_caution = atlas.set_slot(2, 'pylon/caution-legion-stencil', tint=(1.06, 0.98, 0.86), contrast=1.24)
    uv_flame = atlas.set_slot(3, 'cloth.silk', tint=(1.40, 0.76, 0.14), rough_bias=-0.48)
    uv_steel = atlas.set_slot(4, 'metal.paktong.brushed', tint=(0.86, 0.90, 0.94), metallic=0.92, rough_bias=-0.28)

    m = SculptMesh()
    # Span: y = -0.66 .. +1.22 (1.88m Plague-Doctor & Rad-Delver Cauterizing Fumarole Purge Lance!)
    add_haft(m, -0.60, 0.82, 0.0175, 0.0170, uv_lead, uv_grip=uv_caution, uv_band=uv_copper,
             grip_span=(-0.14, 0.16), bands=(-0.38, 0.42, 0.78))
    # Brass valve handwheel butt (-0.66 .. -0.59)
    add_torus_ring(m, [0.0, -0.635, 0.0], 0.028, 0.006, 0.006, uv_copper, axis='x', n_seg=18)

    # Pressurized side carbolic copper canister strapped along -Z (+0.52 .. +0.76, z = -0.046)!
    sweep_curve(m, [[0.0, 0.52, -0.046], [0.0, 0.55, -0.046], [0.0, 0.73, -0.046], [0.0, 0.76, -0.046]],
                [0.012, 0.024, 0.024, 0.012], [0.012, 0.024, 0.024, 0.012], uv_copper, n_sides=14)
    for yb_s in (0.58, 0.70):
        sweep_curve(m, [[0.0, yb_s, 0.016], [0.0, yb_s, -0.068]], 0.022, 0.006, uv_steel, n_sides=10)
    # Helical copper feed tube from canister into burner neck (+0.75 .. +0.86)
    hel = [[0.024 * math.sin(3 * math.pi * u), 0.75 + 0.11 * u, -0.020 * (1.0 - u) + 0.024 * math.cos(3 * math.pi * u)]
           for u in np.linspace(0.0, 1.0, 14)]
    sweep_curve(m, hel, 0.0048, 0.0048, uv_copper, n_sides=8)

    # Perforated cylindrical brass burner shroud (+0.83 .. +1.05) + copper pressure-jacketed nozzle spearhead (+1.03 .. +1.22)!
    sweep_curve(m, [[0.0, 0.83, 0.0], [0.0, 1.05, 0.0]], 0.028, 0.028, PbrAtlas512.UV_HERO, n_sides=16)
    ys_n = np.linspace(1.04, 1.22, 14)
    sp_n = [(-max(0.002, 0.024 * (max(0.0, 1.0 - (y - 1.04) / 0.18)) ** 0.85), y) for y in ys_n]
    ed_n = [(+max(0.002, 0.024 * (max(0.0, 1.0 - (y - 1.04) / 0.18)) ** 0.85), y) for y in ys_n]
    add_blade_loft(m, sp_n, ed_n, [0.020 * (1.0 - 0.80 * (y - 1.04) / 0.18) + 0.002 for y in ys_n],
                   uv_steel, fuller=0.10, diamond_sharp=0.52)

    # Side glowing orange pilot-tip igniter wand along +Z (+0.96 .. +1.14, z = +0.048)!
    sweep_curve(m, [[0.0, 0.96, 0.024], [0.0, 1.02, 0.048], [0.0, 1.10, 0.046]], 0.0055, 0.0055, uv_copper, n_sides=8)
    sweep_curve(m, [[0.0, 1.095, 0.046], [0.0, 1.125, 0.044], [0.0, 1.150, 0.038]],
                [0.009, 0.012, 0.002], [0.009, 0.012, 0.002], uv_flame, n_sides=10)

    P, N, UV, T = finalize_exact_span(m, 1.88)
    entry = make_entry('msh_hazmat_cauterizing_fumarole_lance', 'Quarantine Cauterizing Fumarole Purge Lance',
                       'spear', 'hazmat_and_trades', 'Hazmat & Civic Trades', 'Quarantine & Delver Arms',
                       blade=[0.84, 1.22], support=[0.0, 0.22, 0.0, 0.0, 0.48, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 34. msh_mutant_rc6_starlight_censer_staff (valley_mutants, spear, 1.92m + Cherenkov Tassel_0!)
# ==============================================================================
def build_34_mutant_rc6_starlight_censer_staff():
    atlas = PbrAtlas512()
    atlas.set_hero_base('cloth.mylar.foil', tint=(1.18, 0.96, 0.42), contrast=1.24,
                        metallic=0.92, rough_bias=-0.32, repeat_y=2.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    # RC-6 orbital telemetry grid & glowing Cherenkov starlight sigil on gold-foil dish!
    cyan = (48, 224, 255, 245)
    for r_c in (40, 76, 108):
        hd.ellipse([128 - r_c, 256 - r_c, 128 + r_c, 256 + r_c], outline=cyan, width=3)
    hd.line([(20, 256), (236, 256)], fill=cyan, width=3)
    hd.line([(128, 120), (128, 392)], fill=cyan, width=3)
    atlas.overlay_hero_art(hero_im, met_val=0.85, rough_val=0.25, bump_strength=2.6)

    uv_pipe = atlas.set_slot(0, 'metal.totem.cyber.b', tint=(0.68, 0.72, 0.76), metallic=0.86, rough_bias=-0.18)
    uv_biogel = atlas.set_slot(1, 'armor.biogel.vat', tint=(0.88, 1.05, 0.98), contrast=1.22)
    uv_gold = atlas.set_slot(2, 'cloth.mylar.foil', tint=(1.22, 1.00, 0.44), metallic=0.94, rough_bias=-0.34)
    uv_cherenkov = atlas.set_slot(3, 'cloth.silk', tint=(0.18, 1.18, 1.48), contrast=1.05, rough_bias=-0.52)
    uv_lead = atlas.set_slot(4, 'armor.uruk.slab_iron', tint=(0.46, 0.48, 0.54), metallic=0.86, rough_bias=-0.14)

    m = SculptMesh()
    # Span: y = -0.68 .. +1.24 (1.92m RC-6 Starlight Satellite-Dish & Cherenkov Censer Staff!)
    add_haft(m, -0.62, 0.90, 0.0170, 0.0160, uv_pipe, uv_grip=uv_biogel, uv_band=uv_gold,
             grip_span=(-0.14, 0.16), bands=(-0.38, 0.42, 0.78))
    sweep_curve(m, [[0.0, -0.68, 0.0], [0.0, -0.61, 0.0]], [0.005, 0.021], [0.005, 0.021], uv_lead, n_sides=8)

    # Salvaged parabolic GOLD-FOIL SATELLITE DISH-HORN at +0.88 .. +1.08 (facing +X / tilted slightly +Z) + feed needle!
    dish_zs = np.linspace(0.0, 0.056, 8)
    rings_dish = []
    angs_d = np.linspace(0.0, 2.0 * math.pi, 20, endpoint=False)
    for zd in dish_zs:
        u = zd / 0.056
        rad = 0.016 + 0.118 * math.sqrt(u)
        ring = [[0.022 + zd, 0.98 + rad * math.sin(a), rad * math.cos(a)] for a in angs_d]
        rings_dish.append(ring)
    add_loft(m, rings_dish, PbrAtlas512.UV_HERO, cap0=True, cap1=False)
    # Central telemetry feed-horn spike jutting from dish center + crossed dipole antenna crown (+1.06 .. +1.24)!
    sweep_curve(m, [[0.020, 0.98, 0.0], [0.135, 0.98, 0.0]], [0.014, 0.003], [0.014, 0.003], uv_gold, n_sides=10)
    sweep_curve(m, [[0.0, 0.88, 0.0], [0.0, 1.24, 0.0]], [0.015, 0.003], [0.015, 0.003], uv_pipe, n_sides=10)
    for yd, span_z in ((1.13, 0.135), (1.19, 0.092)):
        sweep_curve(m, [[0.0, yd, -span_z], [0.0, yd, +span_z]], 0.0045, 0.0045, uv_gold, n_sides=8)
        for sgn in (-1.0, 1.0):
            sweep_curve(m, [[0.0, yd, sgn * (span_z - 0.006)], [0.0, yd, sgn * (span_z + 0.008)]],
                        0.009, 0.009, uv_cherenkov, n_sides=8)
    # Censer gantry bracket on +Z (+0.88, z = 0..+0.068)
    sweep_curve(m, [[0.0, 0.88, 0.0], [0.0, 0.90, 0.068]], 0.010, 0.008, uv_lead, n_sides=8)

    # Dynamic Tassel_0 chain swinging a glowing CHERENKOV-BLUE ISOTOPE CENSER!
    def build_isotope_censer(m2, z0, l2):
        zc = 0.5 * (z0 + l2)
        # Glowing Cherenkov-blue isotope core sphere caged inside lead-and-gold radiation ribs!
        add_poly_head(m2, [0.0, 0.0, zc], r_eq=0.042, r_y=0.042, uv_body=uv_cherenkov, uv_rib=uv_gold,
                      n_lat=8, n_lon=10, facet_twist=False)
        add_torus_ring(m2, [0.0, 0.0, zc], 0.050, 0.007, 0.007, uv_lead, axis='z', n_seg=18, tooth_amp=0.14, tooth_freq=6)
        sweep_curve(m2, [[0.0, 0.0, zc + 0.040], [0.0, 0.0, l2 + 0.008]], [0.018, 0.003], [0.018, 0.003], uv_gold, n_sides=8)

    tassel = make_chain_tassel([0.0, 0.895, 0.068], l1=0.145, l2=0.195, uv_chain=uv_lead,
                               tip_builder_fn=build_isotope_censer, z_chain_end_2=0.045, link_r=0.012, wire_r=0.0038, n_links_1=5, n_links_2=2)
    P, N, UV, T = finalize_exact_span(m, 1.92)
    entry = make_entry('msh_mutant_rc6_starlight_censer_staff', 'RC-6 Dish-Horn & Cherenkov Censer Zealot Staff',
                       'spear', 'valley_mutants', 'Valley Mutants & Cults', 'Hexahedron & Ruin Cult Arms',
                       blade=[0.88, 1.24], support=[0.0, 0.24, 0.0, 0.0, 0.56, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel


# ==============================================================================
# 35. msh_lich_voltaic_phylactery_crozier (cyber_liches, spear, 1.96m)
# ==============================================================================
def build_35_lich_voltaic_phylactery_crozier():
    atlas = PbrAtlas512()
    atlas.set_hero_base('dalab/cahokia-copper-repousse', tint=(1.22, 0.78, 0.44), contrast=1.25,
                        metallic=0.92, rough_bias=-0.30, repeat_y=2.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    cyan = (52, 238, 255, 250)
    gold = (248, 212, 86, 250)
    # High-voltage circuit busbar traces on gilded copper crozier volute!
    for xt in (48, 96, 160, 208):
        hd.line([(xt, 24), (xt, 488)], fill=gold, width=4)
    for yt in range(68, 460, 68):
        hd.ellipse([112, yt - 16, 144, yt + 16], fill=cyan, outline=gold, width=3)
    atlas.overlay_hero_art(hero_im, met_val=0.88, rough_val=0.24, bump_strength=3.0)

    uv_cyber = atlas.set_slot(0, 'metal.totem.cyber', tint=(0.48, 0.52, 0.58), metallic=0.88, rough_bias=-0.22)
    uv_skull = atlas.set_slot(1, 'plaster.ganch.carved', tint=(0.94, 0.90, 0.80), contrast=0.95, rough_bias=-0.20)
    uv_porc = atlas.set_slot(2, 'ceramic.mask.porcelain', tint=(0.98, 0.98, 1.00), rough_bias=-0.38)
    uv_arc = atlas.set_slot(3, 'cloth.silk', tint=(0.24, 1.24, 1.48), rough_bias=-0.50)
    uv_trim = atlas.set_slot(4, 'pylon/tombstone-bezel-trim', tint=(1.08, 0.98, 0.86), contrast=1.22)

    m = SculptMesh()
    # Span: y = -0.70 .. +1.26 (1.96m Cranial-Reliquary & High-Voltage Copper Busbar Hierophant War-Crozier!)
    add_haft(m, -0.64, 0.86, 0.0170, 0.0160, uv_cyber, uv_grip=uv_trim, uv_band=uv_porc,
             grip_span=(-0.14, 0.16), bands=(-0.40, 0.34, 0.62, 0.82))
    sweep_curve(m, [[0.0, -0.70, 0.0], [0.0, -0.63, 0.0]], [0.005, 0.022], [0.005, 0.022], PbrAtlas512.UV_HERO, n_sides=8)
    # Twin parallel high-voltage copper busbar rails flanked on +-Z of upper shaft (+0.34 .. +0.86)
    for sgn in (-1.0, 1.0):
        sweep_curve(m, [[0.0, 0.34, sgn * 0.026], [0.0, 0.86, sgn * 0.026]], 0.0045, 0.0075, PbrAtlas512.UV_HERO, n_sides=8)

    # Grand sweeping high-voltage copper CROZIER VOLUTE (+0.86 .. +1.26, z = -0.115 .. +0.135)!
    angs_v = np.linspace(-0.50 * math.pi, 1.42 * math.pi, 32)
    vol_pts, rz_v, rx_v = [], [], []
    for i, a in enumerate(angs_v):
        u = i / 31.0
        r_sp = 0.135 * (1.0 - 0.56 * u)
        yc = 1.075 + r_sp * math.sin(a)
        zc = 0.012 - r_sp * math.cos(a)
        vol_pts.append([0.0, yc, zc])
        rz_v.append(0.022 * (1.0 - 0.58 * u) + 0.003)
        rx_v.append(0.015 * (1.0 - 0.55 * u) + 0.003)
    sweep_curve(m, vol_pts, rz_v, rx_v, PbrAtlas512.UV_HERO, n_sides=10)
    # Porcelain HV insulator sheds & voltaic crown spikes along outer rim of crozier!
    for a_sp in (0.15 * math.pi, 0.50 * math.pi, 0.85 * math.pi):
        yc_s = 1.075 + 0.125 * math.sin(a_sp)
        zc_s = 0.012 - 0.125 * math.cos(a_sp)
        sweep_curve(m, [[0.0, yc_s, zc_s], [0.0, yc_s + 0.052 * math.sin(a_sp), zc_s - 0.052 * math.cos(a_sp)]],
                    [0.011, 0.002], [0.009, 0.002], PbrAtlas512.UV_HERO, n_sides=8)

    # Enshrined ancestral CRANIAL-RELIQUARY SKULL suspended inside the crozier loop (y = +1.00 .. +1.12, z = +0.020)!
    # Cranium dome + maxilla/jaw + glowing cyan-voltaic optic sockets!
    sweep_curve(m, [[0.0, 1.00, 0.024], [0.0, 1.035, 0.028], [0.0, 1.085, 0.018], [0.0, 1.115, 0.012]],
                [0.020, 0.032, 0.042, 0.024], [0.018, 0.028, 0.036, 0.022], uv_skull, n_sides=14)
    for sx in (-1.0, 1.0):
        # Glowing voltaic eye lenses looking out from +-X / +Z of skull!
        sweep_curve(m, [[sx * 0.020, 1.055, 0.044], [sx * 0.024, 1.058, 0.054]], 0.0095, 0.0095, uv_arc, n_sides=10)
    # Gold neural halo ring around cranium
    add_torus_ring(m, [0.0, 1.065, 0.018], 0.052, 0.004, 0.004, PbrAtlas512.UV_HERO, axis='x', n_seg=18)

    P, N, UV, T = finalize_exact_span(m, 1.96)
    entry = make_entry('msh_lich_voltaic_phylactery_crozier', 'Cyber-Lich Cranial-Phylactery Busbar Crozier',
                       'spear', 'cyber_liches', 'Ancients & Cyber-Liches', 'Cyber-Lich Hierophant Arms',
                       blade=[0.86, 1.26], support=[0.0, 0.24, 0.0, 0.0, 0.56, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 36. msh_extraplanar_eclipse_corona_glaive (extraplanar, spear, 2.04m)
# ==============================================================================
def build_36_extraplanar_eclipse_corona_glaive():
    atlas = PbrAtlas512()
    atlas.set_hero_base('stone.obsidian.pancake_flaked', tint=(0.16, 0.14, 0.22), contrast=1.35,
                        metallic=0.25, rough_bias=-0.50, repeat_y=2.0)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 200)
    rgh_im = Image.new('L', (256, 512), 32)
    hd = ImageDraw.Draw(hero_im)
    md = ImageDraw.Draw(met_im)
    # Molten solar-prominence corona blazing along +Z crescent edge (x=148..255) around pitch-black umbral void!
    hd.rectangle([144, 0, 255, 512], fill=(228, 86, 18, 240))
    hd.rectangle([184, 0, 255, 512], fill=(255, 184, 38, 252))
    hd.rectangle([222, 0, 255, 512], fill=(255, 248, 192, 255))
    md.rectangle([160, 0, 255, 512], fill=245)
    for yf in range(36, 486, 48):
        hd.polygon([(148, yf - 18), (92, yf), (148, yf + 18)], fill=(255, 162, 32, 235))
    atlas.overlay_hero_art(hero_im, bump_strength=2.8, met_pil=met_im, rough_pil=rgh_im)

    uv_nebula = atlas.set_slot(0, 'extraplanar/nebula-rift', tint=(1.05, 0.95, 1.15), contrast=1.25, rough_bias=-0.30)
    uv_obs = atlas.set_slot(1, 'stone.obsidian.pancake_flaked', tint=(0.14, 0.14, 0.20), contrast=1.35, metallic=0.22, rough_bias=-0.52)
    uv_corona = atlas.set_slot(2, 'cloth.mylar.foil', tint=(1.35, 0.92, 0.26), metallic=0.92, rough_bias=-0.42)

    m = SculptMesh()
    # Span: y = -0.72 .. +1.32 (2.04m Void-Black Obsidian & Molten Solar-Prominence Eclipse Pole-Scythe!)
    add_haft(m, -0.66, 0.82, 0.0165, 0.0155, uv_obs, uv_grip=uv_nebula, uv_band=uv_corona,
             grip_span=(-0.14, 0.16), bands=(-0.40, 0.38, 0.72), n_sides=6)
    sweep_curve(m, [[0.0, -0.72, 0.0], [0.0, -0.65, 0.0]], [0.003, 0.022], [0.003, 0.022], uv_corona, n_sides=6)

    # Umbral Void-Black Obsidian ECLIPSE DISC (+0.96 .. +1.12) ringed by a blazing golden solar corona halo!
    sweep_curve(m, [[-0.012, 1.04, -0.015], [0.012, 1.04, -0.015]], 0.068, 0.068, uv_obs, n_sides=24)
    add_torus_ring(m, [0.0, 1.04, -0.015], 0.074, 0.0065, 0.0055, uv_corona, axis='x', n_seg=28, tooth_amp=0.16, tooth_freq=14)

    # Sweeping crescent MOLTEN SOLAR-PROMINENCE ECLIPSE SCYTHE BLADE (+0.82 .. +1.32, +Z cutting edge!)
    ys_e = np.linspace(0.82, 1.32, 28)
    sp_e, ed_e, th_e = [], [], []
    for y in ys_e:
        u = (y - 0.82) / 0.50
        # Sweeps around the +Z limb of the eclipse disc and tapers to a blazing prominence point at y=+1.32!
        arch = math.sin(math.pi * u)
        z_sp = -0.005 + 0.058 * arch + 0.035 * (u ** 1.8)
        w = 0.022 + 0.072 * (max(0.0, arch) ** 0.85)
        if u > 0.86:
            w *= max(0.05, 1.0 - (u - 0.86) / 0.14)
        sp_e.append((z_sp, y))
        ed_e.append((z_sp + w, y))
        th_e.append(0.013 * (1.0 - 0.58 * u) + 0.0016)
    add_blade_loft(m, sp_e, ed_e, th_e, PbrAtlas512.UV_HERO, fuller=0.20, diamond_sharp=0.04, uv_follow_station=True)

    P, N, UV, T = finalize_exact_span(m, 2.04)
    entry = make_entry('msh_extraplanar_eclipse_corona_glaive', 'Extraplanar Void-Obsidian Eclipse Corona Glaive',
                       'spear', 'extraplanar', 'Extraplanar Entities', 'Extraplanar Arms',
                       blade=[0.82, 1.32], support=[0.0, 0.25, 0.0, 0.0, 0.58, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 37. msh_beast_goad_hook_lance (beast_riders, spear, 2.06m + scarlet feather Tassel_0!)
# ==============================================================================
def build_37_beast_goad_hook_lance():
    atlas = PbrAtlas512()
    atlas.set_hero_base('beast-riders/hairpipe-bone-breastplate', tint=(0.98, 0.94, 0.84), contrast=1.22,
                        rough_bias=-0.22, repeat_y=2.2)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hero_im)
    chitin_g = (32, 138, 96, 235)
    scarlet = (218, 38, 32, 245)
    # Hyperjungle saurian-crest chevrons along carved bone lance head!
    hd.rectangle([106, 28, 150, 492], fill=chitin_g)
    for yc_q in range(280, 468, 42):
        hd.polygon([(128, yc_q), (166, yc_q + 20), (128, yc_q + 36), (90, yc_q + 20)], fill=scarlet)
    atlas.overlay_hero_art(hero_im, met_val=0.22, rough_val=0.36, bump_strength=3.0)

    uv_wood = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.56, 0.38, 0.24), contrast=1.2)
    uv_quill = atlas.set_slot(1, 'beast-riders/lakota-quillwork-yoke', tint=(1.06, 0.98, 0.92), contrast=1.22)
    uv_chitin = atlas.set_slot(2, 'chitin.shroudant.bronze', tint=(0.68, 1.12, 0.78), metallic=0.68, rough_bias=-0.30)
    uv_bone = atlas.set_slot(3, 'plaster.ganch.carved', tint=(0.96, 0.92, 0.82), contrast=0.88, rough_bias=-0.24)
    uv_scarlet = atlas.set_slot(4, 'plumage.feathers.raptor', tint=(1.35, 0.22, 0.18), contrast=1.25)

    m = SculptMesh()
    # Span: y = -0.72 .. +1.34 (2.06m Hyperjungle Chitin & Bone Megafauna-Steering Goad-Hook Lance!)
    add_haft(m, -0.66, 0.88, 0.0175, 0.0160, uv_wood, uv_grip=uv_quill, uv_band=uv_chitin,
             grip_span=(-0.14, 0.16), bands=(-0.40, 0.42, 0.78))
    sweep_curve(m, [[0.0, -0.72, 0.0], [0.0, -0.65, 0.0]], [0.005, 0.020], [0.005, 0.020], uv_bone, n_sides=12)

    # Iridescent beetle-chitin socket (+0.85 .. +0.96) + +Z MEGAFAUNA-STEERING ANKUS GOAD HOOK & -Z cue knob!
    sweep_curve(m, [[0.0, 0.85, 0.0], [0.0, 0.91, 0.0], [0.0, 0.96, 0.0]],
                [0.020, 0.026, 0.020], [0.020, 0.026, 0.020], uv_chitin, n_sides=14)
    goad_hk = [
        [0.0, 0.945, 0.014],
        [0.0, 0.960, 0.088],
        [0.0, 0.910, 0.148],
        [0.0, 0.835, 0.132],
        [0.0, 0.815, 0.092],
    ]
    sweep_curve(m, goad_hk, [0.017, 0.014, 0.011, 0.007, 0.0025],
                [0.013, 0.011, 0.009, 0.006, 0.0025], uv_chitin, n_sides=10)
    # Blunt bone training prod knob on -Z
    sweep_curve(m, [[0.0, 0.91, -0.016], [0.0, 0.91, -0.068]], [0.014, 0.018], [0.014, 0.018], uv_bone, n_sides=10)

    # Carved saurian-bone & chitin-edged lance blade (+0.94 .. +1.34)
    ys_l = np.linspace(0.94, 1.34, 20)
    sp_l = [(-max(0.0014, 0.036 * (max(0.0, 1.0 - (y - 0.94) / 0.40)) ** 0.82), y) for y in ys_l]
    ed_l = [(+max(0.0014, 0.036 * (max(0.0, 1.0 - (y - 0.94) / 0.40)) ** 0.82), y) for y in ys_l]
    th_l = [0.018 * (1.0 - 0.78 * (y - 0.94) / 0.40) + 0.0016 for y in ys_l]
    add_blade_loft(m, sp_l, ed_l, th_l, PbrAtlas512.UV_HERO, fuller=0.14, diamond_sharp=0.46)

    tassel = make_ribbon_or_plume_tassel([0.0, 0.845, 0.022], 0.125, 0.215, uv_quill, uv_bone, uv_scarlet,
                                         n_strands=8, splay=0.042, ribbon_flat=True)
    P, N, UV, T = finalize_exact_span(m, 2.06)
    entry = make_entry('msh_beast_goad_hook_lance', 'Beast-Rider Chitin & Bone Megafauna Goad-Lance',
                       'spear', 'beast_riders', 'Beast Riders', 'Hyperjungle Beast Arms',
                       blade=[0.83, 1.34], support=[0.0, 0.25, 0.0, 0.0, 0.58, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, tassel


# ==============================================================================
# 38. msh_dalab_rhomphaia_breaker (dalabites, sword, 1.38m — +Z inner cutting belly!)
# ==============================================================================
def build_38_dalab_rhomphaia_breaker():
    atlas = PbrAtlas512()
    atlas.set_hero_base('metal.steel.hammered', tint=(0.82, 0.85, 0.90), contrast=1.26,
                        metallic=0.90, rough_bias=-0.22, repeat_y=2.6)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    met_im = Image.new('L', (256, 512), 236)
    rgh_im = Image.new('L', (256, 512), 58)
    hd = ImageDraw.Draw(hero_im)
    copper = (224, 138, 72, 248)
    # Dark forged fuller along -Z spine (x=28..78) & bright sharpened +Z inner cutting belly (x=176..255)!
    hd.rectangle([28, 36, 78, 496], fill=(38, 42, 48, 220))
    hd.rectangle([182, 12, 255, 500], fill=(228, 234, 242, 180))
    for yc_d in (350, 410, 468):
        hd.polygon([(54, yc_d - 18), (74, yc_d), (54, yc_d + 18), (34, yc_d)], fill=copper)
    atlas.overlay_hero_art(hero_im, bump_strength=2.8, met_pil=met_im, rough_pil=rgh_im)

    uv_wood = atlas.set_slot(0, 'wood.totem.adzed', tint=(0.48, 0.32, 0.20), contrast=1.2)
    uv_tiw = atlas.set_slot(1, 'dalab/god-eye-tiwanaku', tint=(1.06, 0.98, 0.90), contrast=1.22)
    uv_copper = atlas.set_slot(2, 'dalab/cahokia-copper-repousse', tint=(1.18, 0.74, 0.44), metallic=0.90, rough_bias=-0.26)
    uv_leather = atlas.set_slot(3, 'leather.cuir_bouilli', tint=(0.54, 0.34, 0.22), contrast=1.2)

    m = SculptMesh()
    # Span: y = -0.36 .. +1.02 (1.38m Giant-Hills Forward-Curved Iron Rhomphaia Shield-Splitter!)
    add_haft(m, -0.31, 0.08, 0.0175, 0.0190, uv_wood, uv_grip=uv_tiw, uv_band=uv_copper,
             grip_span=(-0.26, 0.04), bands=(-0.12,))
    # Heavy Thracian/Dalabite bronze ring-pommel (-0.36 .. -0.30) & forward-stepped copper bolster (+0.07 .. +0.11)
    add_torus_ring(m, [0.0, -0.334, 0.0], 0.024, 0.0075, 0.0085, uv_copper, axis='x', n_seg=18)
    sweep_curve(m, [[0.0, 0.082, -0.044], [0.0, 0.090, 0.0], [0.0, 0.082, +0.056]],
                [0.014, 0.024, 0.015], [0.014, 0.020, 0.014], uv_copper, n_sides=12)

    # FORWARD-CURVED IRON RHOMPHAIA / FALX BLADE (+0.09 .. +1.02):
    # Curves progressively FORWARD toward +Z (z_tip ~ +0.175) so the CONCAVE INNER CUTTING BELLY faces +Z!
    ys_r = np.linspace(0.09, 1.02, 34)
    sp_r, ed_r, th_r = [], [], []
    for y in ys_r:
        u = (y - 0.09) / 0.93
        # Spine (-Z back) curves gently forward along +Z as u -> 1, creating a wicked forward-hooked shield-splitter!
        z_sp = -0.024 + 0.185 * (u ** 2.15)
        w = 0.046 * (1.0 - 0.18 * u)
        if u > 0.86:
            kt = (u - 0.86) / 0.14
            w *= max(0.05, 1.0 - kt ** 1.3)
        # Concave sharpened inner belly at z_sp + w (facing +Z!), thick spine at z_sp!
        sp_r.append((z_sp, y))
        ed_r.append((z_sp + w, y - 0.018 * (u ** 2.0)))
        th_r.append(0.0115 * (1.0 - 0.48 * u) + 0.0016)
    add_blade_loft(m, sp_r, ed_r, th_r, PbrAtlas512.UV_HERO, fuller=0.22, diamond_sharp=0.04, uv_follow_station=True)

    P, N, UV, T = finalize_exact_span(m, 1.38)
    entry = make_entry('msh_dalab_rhomphaia_breaker', 'Dalabite Forward-Curved Iron Rhomphaia Breaker',
                       'sword', 'dalabites', 'Dalabites', 'Dalab Arms',
                       blade=[0.09, 1.02], support=[0.0, -0.18, 0.0, 0.0, -0.18, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# 39. msh_glazier_blowpipe_punt_lance (glaziers, spear, 1.94m)
# ==============================================================================
def build_39_glazier_blowpipe_punt_lance():
    atlas = PbrAtlas512()
    atlas.set_hero_base('glass.moonglass.leaded', tint=(1.42, 0.72, 0.16), contrast=1.18,
                        metallic=0.12, rough_bias=-0.52, repeat_y=1.6)
    hero_im = Image.new('RGBA', (256, 512), (0, 0, 0, 0))
    rgh_im = Image.new('L', (256, 512), 20)
    hd = ImageDraw.Draw(hero_im)
    # Swirling incandescent molten-amber / white-yellow glass gather veins!
    hd.ellipse([24, 96, 232, 416], fill=(255, 152, 24, 240))
    hd.ellipse([58, 148, 198, 364], fill=(255, 218, 78, 248))
    for k in range(6):
        yk = 70 + k * 68
        hd.arc([18, yk, 238, yk + 90], start=15, end=195, fill=(255, 246, 176, 235), width=7)
    atlas.overlay_hero_art(hero_im, met_val=0.05, rough_pil=rgh_im, bump_strength=2.2)

    uv_iron = atlas.set_slot(0, 'metal.steel.hammered', tint=(0.56, 0.58, 0.64), metallic=0.88, rough_bias=-0.20)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.20, 0.98, 0.50), metallic=0.92, rough_bias=-0.30)
    uv_wood = atlas.set_slot(2, 'wood.kundal.abysslac', tint=(0.52, 0.30, 0.18), contrast=1.18)
    uv_glazier = atlas.set_slot(3, 'glazier/vein-register', tint=(1.08, 1.00, 0.90), contrast=1.22)
    uv_amber_glass = atlas.set_slot(4, 'glass.moonglass.leaded', tint=(1.28, 0.84, 0.24), rough_bias=-0.50)

    m = SculptMesh()
    # Span: y = -0.68 .. +1.26 (1.94m Hollow Iron Glassblower's Gathering-Pike & Molten-Amber Gather!)
    # Hollow wrought-iron blowpipe tube (-0.62 .. +0.96) + insulated wooden marver sleeve (-0.18 .. +0.26)
    add_haft(m, -0.62, 0.96, 0.0145, 0.0145, uv_iron, uv_grip=uv_glazier, uv_band=uv_brass,
             grip_span=(-0.18, 0.24), bands=(-0.40, 0.52, 0.78))
    # Turned brass glassblower's MOUTHPIECE BELL at butt (-0.68 .. -0.61)
    sweep_curve(m, [[0.0, -0.68, 0.0], [0.0, -0.65, 0.0], [0.0, -0.61, 0.0]],
                [0.022, 0.014, 0.017], [0.022, 0.014, 0.017], uv_brass, n_sides=16)
    # Heat-baffle glory-hole radiation shield disc at +0.86!
    add_torus_ring(m, [0.0, 0.86, 0.0], 0.046, 0.0045, 0.012, uv_brass, axis='y', n_seg=22)

    # Glowing molten-amber teardrop GLASS GATHER (+0.95 .. +1.15) swirled onto the flared iron nose!
    ys_g = np.linspace(0.95, 1.15, 18)
    rg_arr = []
    for y in ys_g:
        u = (y - 0.95) / 0.20
        # Classic asymmetrical viscous glass-gather bulb!
        r = 0.016 + 0.044 * (max(0.0, math.sin(math.pi * (max(0.0, min(1.0, u)) ** 0.78))) ** 1.15)
        rg_arr.append(r)
    sweep_curve(m, [[0.0, y, 0.004 * math.sin(math.pi * (y - 0.95) / 0.20)] for y in ys_g],
                rg_arr, rg_arr, PbrAtlas512.UV_HERO, n_sides=18, twist_deg=np.linspace(0, 140, 18), flute_amp=0.06, flute_freq=5)

    # Razor-drawn vitrified amber-glass & iron PUNT SPEAR-POINT (+1.12 .. +1.26)!
    ys_p = np.linspace(1.12, 1.26, 14)
    sp_p = [(-max(0.0014, 0.026 * (max(0.0, 1.0 - (y - 1.12) / 0.14)) ** 0.80), y) for y in ys_p]
    ed_p = [(+max(0.0014, 0.026 * (max(0.0, 1.0 - (y - 1.12) / 0.14)) ** 0.80), y) for y in ys_p]
    add_blade_loft(m, sp_p, ed_p, [0.022 * (1.0 - 0.84 * (y - 1.12) / 0.14) + 0.0016 for y in ys_p],
                   uv_amber_glass, fuller=0.08, diamond_sharp=0.52)

    P, N, UV, T = finalize_exact_span(m, 1.94)
    entry = make_entry('msh_glazier_blowpipe_punt_lance', 'Laitwal Glazier Molten-Gather Blowpipe Punt-Lance',
                       'spear', 'glaziers', 'Laitwal Glaziers', 'Mara Glassguild Arms',
                       blade=[0.95, 1.26], support=[0.0, 0.22, 0.0, 0.0, 0.56, 0.0])
    return P, N, UV, T, atlas.encode_blobs(), entry, None


# ==============================================================================
# Master Builder Registry (All 39 Doctrinal Gap-Filler Weapons)
# ==============================================================================
BUILDERS = [
    build_01_rep_foundry_spontoon_halberd,
    build_02_clan_ardent_lochaber_claymore,
    build_03_izani_crab_boarding_corvus_pike,
    build_04_voth_azoth_macahuitl_greatsword,
    build_05_voth_drum_rivet_flail_maul,
    build_06_xanadu_prism_zulfiqar_glaive,
    build_07_eternian_porcelain_monk_spade,
    build_08_hayrant_yeti_boar_spear,
    build_09_timpar_copper_war_spear,
    build_10_hueru_flensing_pole_cleaver,
    build_11_painted_bullroarer_lance,
    build_12_dasri_camel_lance,
    build_13_tabisti_champi_halberd,
    build_14_jimjam_pata_gauntlet_sword,
    build_15_hykkousoi_boarding_drepane,
    build_16_isl_shark_knuckle_trident,
    build_17_yuni_thermal_breach_lance,
    build_18_yusar_surgical_bone_saw_whip,
    build_19_hist_scripture_iron_scroll_mace,
    build_20_khaayken_glacier_maul,
    build_21_coyoteman_impactite_macana,
    build_22_geo_tectonic_plumb_flail,
    build_23_tungang_third_rail_wrench_pike,
    build_24_caravan_packhook_partisane,
    build_25_kimr_bronze_horned_cestus_spear,
    build_26_fell_icecutter_war_pick,
    build_27_lizardman_fang_macuahuitl,
    build_28_frog_tongue_grapnel_whip,
    build_29_bandit_hullcutter_boarding_axe,
    build_30_mariner_grapnel_boarding_pike,
    build_31_screamer_tuning_fork_man_catcher,
    build_32_slave_catcher_man_catcher,
    build_33_hazmat_cauterizing_fumarole_lance,
    build_34_mutant_rc6_starlight_censer_staff,
    build_35_lich_voltaic_phylactery_crozier,
    build_36_extraplanar_eclipse_corona_glaive,
    build_37_beast_goad_hook_lance,
    build_38_dalab_rhomphaia_breaker,
    build_39_glazier_blowpipe_punt_lance,
]


def main():
    os.makedirs(OUT_PROPS, exist_ok=True)
    os.makedirs(OUT_THUMBS, exist_ok=True)
    os.makedirs(os.path.dirname(OUT_MANIFEST), exist_ok=True)

    manifest_props = []
    print(f"=== Building {len(BUILDERS)} Bespoke Doctrinal Gap-Filler PBR Weapons (Phase 3) ===")
    for idx, build_fn in enumerate(BUILDERS, start=1):
        P, N, UV, T, blobs, entry, tassel_spec = build_fn()
        pid = entry['id']
        glb_path = os.path.join(OUT_PROPS, f"{pid}.glb")
        thumb_path = os.path.join(OUT_THUMBS, f"{pid}.png")

        write_bespoke_prop_glb(glb_path, pid, P, N, UV, T, blobs, tassel_spec=tassel_spec)
        render_prop_thumb_256(thumb_path, P, N, UV, T, blobs, kind=entry['kind'], tassel_spec=tassel_spec)
        manifest_props.append(entry)

        span = (P.max(0) - P.min(0)).round(3)
        extra = f" + Tassel_0({len(tassel_spec['seg1'][3])}+{len(tassel_spec['seg2'][3])} tris)" if tassel_spec else ""
        print(f"  [{idx:02d}/39] {pid:38s} | {entry['people']:23s} | {entry['kind']:6s} | {len(T):4d} tris{extra} | span={span.tolist()} | {os.path.getsize(glb_path)//1024} KB")

    with open(OUT_MANIFEST, 'w', encoding='utf-8', newline='\n') as f:
        json.dump({'props': manifest_props}, f, indent=2)
    print(f"=== Wrote {len(manifest_props)} entries -> {OUT_MANIFEST} ===")


if __name__ == '__main__':
    main()
