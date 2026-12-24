#!/usr/bin/env python3
"""
godot/tools/_ruin_props_more.py
The rest of the Ancient ruins' pieces for `build_ancient_ruins_props.py`, beyond the Gun Prow: the Sighing Stack's vent
station (fan, pumps, manifold), the Kennels' raided caravan, the Begging Bowl's tracking room and the Historians'
cordon, Nowt's clean rooms (air shower, gowning, grow tanks, cutting benches, prisms), the Tethered Storm's rocket and
capacitor halls, the Long Minute's clock racks and winch; the delvers' camp kit (brazier, bedroll, shelter); the
remains crushed and scorched. Same contract: SPEC.md frame, the dress records' footprints, codes not words on Ancient
plates, the Order's plates carry its seal glyphs only.
"""

from __future__ import annotations

import math
from typing import Dict, List

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from _trailside_pbr import TAU, MultiMatMeshBuilder, PBRMatSpec, SceneNodeSpec, rot_x, rot_y, rot_z
from _ruin_props_kit import (
    _rng,
    bolt_heads,
    bounds,
    cable,
    canvas_painter,
    circle_pts,
    cyl_along,
    d_handle,
    draw_text,
    ground,
    lathe_along,
    lib,
    louvre,
    mark,
    panel_decal,
    plate,
    profile_x,
    profile_z,
    rbox,
    rbox_solid,
    ribbon,
    xform_since,
)

PI = math.pi


# ==============================================================================
# Painters
# ==============================================================================
def paint_gauge(seed: int = 3, needle: float = 0.25):
    """A pressure gauge's face: a white dial, a red sector, graduated ticks and codes, the needle where it stopped."""
    def draw(im, dc, dh, hm, W, H):
        dc.rectangle([0, 0, W, H], fill=(30, 30, 30))
        cx, cy, R = W / 2, H / 2, W * 0.46
        dc.ellipse([cx - R, cy - R, cx + R, cy + R], fill=(232, 230, 220))
        dc.pieslice([cx - R * 0.9, cy - R * 0.9, cx + R * 0.9, cy + R * 0.9], 330, 405, fill=(200, 50, 40))
        dc.ellipse([cx - R * 0.78, cy - R * 0.78, cx + R * 0.78, cy + R * 0.78], fill=(232, 230, 220))
        for k in range(41):
            a = math.radians(135 + 270 * k / 40)
            r0 = R * (0.70 if k % 5 == 0 else 0.78)
            dc.line([(cx + r0 * math.cos(a), cy + r0 * math.sin(a)), (cx + R * 0.88 * math.cos(a), cy + R * 0.88 * math.sin(a))],
                    fill=(20, 20, 20), width=4 if k % 5 == 0 else 2)
            if k % 10 == 0:
                draw_text(dc, str(k // 10 * 4), cx + R * 0.56 * math.cos(a), cy + R * 0.56 * math.sin(a) - H * 0.03, H * 0.06, (20, 20, 20), anchor="c")
        a = math.radians(135 + 270 * needle)
        dc.line([(cx - R * 0.12 * math.cos(a), cy - R * 0.12 * math.sin(a)), (cx + R * 0.8 * math.cos(a), cy + R * 0.8 * math.sin(a))], fill=(20, 20, 20), width=7)
        dc.ellipse([cx - 14, cy - 14, cx + 14, cy + 14], fill=(30, 30, 30))
        draw_text(dc, "KPA", cx, cy + R * 0.32, H * 0.06, (60, 60, 60), anchor="c")
    return canvas_painter(draw, aspect=1.0, rough=0.15, metal=0.0, h_gain=0.2)


def paint_ephemeris(seed: int = 4, lit: bool = True):
    """The Begging Bowl's tracking screen: the Station's pass plotted as a ground track over a grid, the next window marked."""
    def draw(im, dc, dh, hm, W, H):
        r = _rng(seed)
        dc.rectangle([0, 0, W, H], fill=(6, 8, 14))
        g = Image.new("RGB", (W, H), (0, 0, 0))
        gd = ImageDraw.Draw(g)
        c1, c2, c3 = (60, 110, 200), (140, 200, 255), (255, 190, 90)
        for i in range(13):
            gd.line([(W * i / 12, 0), (W * i / 12, H)], fill=(20, 36, 70), width=1)
        for j in range(7):
            gd.line([(0, H * j / 6), (W, H * j / 6)], fill=(20, 36, 70), width=1)
        for k in range(3):
            ph = k * 0.9
            pts = [(x, H * 0.5 + H * 0.33 * math.sin(x / W * TAU * 1.0 + ph)) for x in range(0, W, 6)]
            gd.line(pts, fill=c1 if k else c2, width=3 if k == 0 else 2)
        x0 = W * 0.62
        y0 = H * 0.5 + H * 0.33 * math.sin(x0 / W * TAU)
        gd.ellipse([x0 - 10, y0 - 10, x0 + 10, y0 + 10], outline=c3, width=3)
        gd.line([(x0, 0), (x0, H)], fill=c3, width=1)
        draw_text(gd, "W-7", x0 + 14, y0 - 40, H * 0.05, c3)
        draw_text(gd, "0412", W * 0.04, H * 0.05, H * 0.05, c2)
        for k in range(6):
            draw_text(gd, "%02d" % int(r.integers(0, 60)), W * (0.04 + 0.08 * k), H * 0.90, H * 0.04, c1)
        if lit:
            im.paste(Image.blend(g.filter(ImageFilter.GaussianBlur(2)), g, 0.6), (0, 0))
        else:
            dark = Image.blend(Image.new("RGB", (W, H), (10, 12, 14)), g, 0.08)
            im.paste(dark, (0, 0))
    return canvas_painter(draw, aspect=1.6, rough=0.10, metal=0.0, h_gain=0.0)


def paint_clock_readout(seed: int = 5):
    """The caesium clock's readout: segment digits of the time it still keeps, a lock lamp row."""
    def draw(im, dc, dh, hm, W, H):
        dc.rectangle([0, 0, W, H], fill=(8, 10, 8))
        g = Image.new("RGB", (W, H), (0, 0, 0))
        gd = ImageDraw.Draw(g)
        draw_text(gd, "04 17 32", W * 0.5, H * 0.22, H * 0.36, (255, 120, 60), width=int(H * 0.055), anchor="c")
        draw_text(gd, "LK 9", W * 0.08, H * 0.74, H * 0.14, (120, 255, 140))
        for k in range(5):
            x = W * (0.55 + 0.08 * k)
            gd.ellipse([x - 8, H * 0.80 - 8, x + 8, H * 0.80 + 8], fill=(120, 255, 140) if k < 4 else (60, 30, 20))
        im.paste(Image.blend(g.filter(ImageFilter.GaussianBlur(2)), g, 0.6), (0, 0))
    return canvas_painter(draw, aspect=3.0, rough=0.1, metal=0.0, h_gain=0.0)


def paint_ledger(seed: int = 6):
    """An open log of the Order: two pages of the Historians' hand, three-dot margin marks (seen, said, inferred), no Latin
    letters; a saffron ribbon."""
    def draw(im, dc, dh, hm, W, H):
        r = _rng(seed)
        dc.rectangle([0, 0, W, H], fill=(226, 214, 186))
        dc.line([(W / 2, 0), (W / 2, H)], fill=(160, 140, 110), width=6)
        ink = (52, 40, 30)
        for page in (0, 1):
            x0 = W * (0.06 + 0.5 * page)
            for row in range(16):
                y = H * (0.08 + row * 0.055)
                x = x0 + W * 0.05
                while x < x0 + W * 0.40:
                    n = int(r.integers(2, 5))
                    for k in range(n):
                        h = H * r.uniform(0.012, 0.03)
                        dc.line([(x, y), (x + W * 0.004, y - h)], fill=ink, width=2)
                        if r.random() < 0.4:
                            dc.ellipse([x - 2, y - h - 4, x + 2, y - h], fill=ink)
                        x += W * 0.009
                    x += W * 0.012
                dots = int(r.integers(1, 4))
                for k in range(dots):
                    dc.ellipse([x0 + k * 7, y - 6, x0 + k * 7 + 5, y - 1], fill=(170, 90, 20))
        dc.rectangle([W * 0.49, 0, W * 0.51, H * 0.95], fill=(216, 132, 28))
    return canvas_painter(draw, aspect=1.5, rough=0.6, metal=0.0, h_gain=0.3)


def paint_order_seal(seed: int = 7):
    """The Order of Historians' containment seal: saffron field, lead ring, the three-dot glyph and the nested
    geometric seal; no words."""
    def draw(im, dc, dh, hm, W, H):
        dc.rectangle([0, 0, W, H], fill=(214, 128, 26))
        cx, cy = W / 2, H / 2
        for rr, col, wd in ((0.46, (88, 94, 102), 22), (0.36, (200, 155, 60), 10), (0.22, (60, 40, 20), 6)):
            dc.ellipse([cx - W * rr, cy - H * rr, cx + W * rr, cy + H * rr], outline=col, width=wd)
            dh.ellipse([cx - W * rr, cy - H * rr, cx + W * rr, cy + H * rr], outline=210, width=wd)
        tri = [(cx + W * 0.3 * math.cos(a), cy + H * 0.3 * math.sin(a)) for a in (-PI / 2, PI / 6, 5 * PI / 6)]
        dc.polygon(tri, outline=(60, 40, 20))
        dh.polygon(tri, outline=200)
        for a in (-PI / 2, PI / 6, 5 * PI / 6):
            x, y = cx + W * 0.12 * math.cos(a), cy + H * 0.12 * math.sin(a)
            dc.ellipse([x - 14, y - 14, x + 14, y + 14], fill=(60, 40, 20))
            dh.ellipse([x - 14, y - 14, x + 14, y + 14], fill=230)
    return canvas_painter(draw, aspect=1.0, rough=0.35, metal=0.1, h_gain=0.8)


def more_materials() -> Dict[str, PBRMatSpec]:
    m: Dict[str, PBRMatSpec] = {}
    for spec in (
        lib("tyvek", "cloth.weave.canvas", (0.92, 0.92, 0.90), keep=0.12, rough=0.05, tile=0.35),
        lib("saffron_cloth", "cloth.canvas.tent", (0.86, 0.54, 0.13), keep=0.30, rough=0.04, tile=0.6),
        lib("saffron_lacquer", "wood.lacquer", (0.82, 0.48, 0.10), keep=0.30, rough=-0.15, metal=0.02, tile=0.6),
        lib("lead", "metal.lead.sheet", (0.36, 0.38, 0.41), keep=0.50, rough=0.04, metal=0.80, tile=0.6),
        lib("terracotta", "ceramic.terracotta", (0.62, 0.36, 0.24), keep=0.55, rough=0.04, tile=0.5),
        lib("granite", "stone.basalt.polished", (0.22, 0.22, 0.24), keep=0.55, rough=-0.1, metal=0.0, tile=0.8),
        lib("char", "bark.char", (0.10, 0.09, 0.08), keep=0.60, rough=0.08, tile=0.4),
        lib("ash", "ground.ash", (0.42, 0.40, 0.38), keep=0.60, rough=0.06, tile=0.6),
        lib("bone_burnt", "organic.bone", (0.20, 0.18, 0.16), keep=0.25, rough=0.2, tile=0.3),
        lib("wax", "wax.candle", (0.80, 0.50, 0.12), keep=0.35, rough=-0.1, tile=0.3),
        lib("ember", "ground.ash.gravel", (1.0, 0.45, 0.12), keep=0.35, rough=0.1, tile=0.3, emissive_factor=[2.2, 0.75, 0.15]),
        lib("opal", "glass.moonglass", (0.80, 0.86, 0.96), keep=0.45, rough=-0.3, metal=0.0, tile=0.15, emissive_factor=[0.22, 0.30, 0.42]),
        lib("opal_dull", "glass.moonglass", (0.55, 0.58, 0.62), keep=0.45, rough=0.0, tile=0.15),
        PBRMatSpec("tank_glass", "glass.clear", tint=(0.72, 0.84, 0.86), keep=0.3, rough_bias=-0.4, metallic=0.0, tile_m=0.8,
                   out_res=1024, alpha_blend=True, base_alpha=0.22),
        PBRMatSpec("tank_fluid", "glass.clear", tint=(0.36, 0.62, 0.70), keep=0.2, rough_bias=-0.4, metallic=0.0, tile_m=0.8,
                   out_res=1024, alpha_blend=True, base_alpha=0.30),
        lib("laser_red", "glass.moonglass", (1.0, 0.2, 0.15), keep=0.2, rough=-0.2, tile=0.3, emissive_factor=[3.0, 0.4, 0.3]),
        plate("gauge_a", "plastic.moulded", paint_gauge(3, 0.22)),
        plate("gauge_b", "plastic.moulded", paint_gauge(4, 0.64)),
        plate("scr_ephem", "glass.clear", paint_ephemeris(4, True), emissive=[1.4, 1.4, 1.4]),
        plate("scr_ephem_dead", "glass.clear", paint_ephemeris(4, False)),
        plate("clock_readout", "glass.clear", paint_clock_readout(), emissive=[1.5, 1.5, 1.5]),
        plate("ledger", "paper.parchment", paint_ledger()),
        plate("order_seal", "wood.lacquer", paint_order_seal(), metal=0.1),
        plate("st_pump", "metal.ancient.white", _stencil("P-2", "VS-1")),
        plate("st_rocket", "metal.ancient.white", _stencil("RKT 6", "", aspect=3.0)),
        plate("st_cap", "metal.ancient.white", _stencil("CAP 3", "HV-4", stripe=True)),
        plate("st_clock", "metal.ancient.white", _stencil("CS-2", "", aspect=2.4)),
        plate("st_shower", "metal.ancient.white", _stencil("AS-1", "", aspect=2.4)),
        plate("st_fan", "metal.ancient.white", _stencil("VNT 5", "", aspect=2.6)),
    ):
        m[spec.name] = spec
    return m


def _stencil(text, sub="", aspect=2.4, stripe=False):
    from _ruin_props_kit import paint_stencil_plate
    return paint_stencil_plate(text, sub, aspect=aspect, stripe=stripe)


def _lamp(mb, p, d, r, lit, off="lens_red"):
    lathe_along(mb, "steel", [(0.0, 0.0), (r * 1.45, 0.0), (r * 1.45, 0.006), (r * 1.1, 0.009), (r * 1.1, 0.004), (0, 0.004)], p, d, n=14)
    dv = np.asarray(d, np.float32) / np.linalg.norm(d)
    lathe_along(mb, lit or off, [(0.0, 0.0), (r, 0.0), (r * 0.9, r * 0.5), (r * 0.5, r * 0.85), (0.0, r * 0.95)], tuple(np.asarray(p) + dv * 0.004), d, n=14)


def _flange(mb, reg, p, d, r_pipe, r_fl, t=0.025, bolts=8):
    dv = np.asarray(d, np.float32) / np.linalg.norm(d)
    lathe_along(mb, reg, [(0.0, 0.0), (r_fl, 0.0), (r_fl, t), (0.0, t)], p, d, n=20, smooth=False)
    # bolt heads round the flange's face
    side = np.cross(dv, np.array([0, 1, 0], np.float32))
    if np.linalg.norm(side) < 1e-3:
        side = np.array([1, 0, 0], np.float32)
    side /= np.linalg.norm(side)
    up = np.cross(side, dv)
    pts = []
    for k in range(bolts):
        a = TAU * k / bolts
        pts.append(tuple(np.asarray(p) + dv * t + (side * math.cos(a) + up * math.sin(a)) * (r_pipe + (r_fl - r_pipe) * 0.55)))
    bolt_heads(mb, "steel", pts, tuple(dv), r=min(0.012, (r_fl - r_pipe) * 0.25), h=0.008)


def _handwheel(mb, reg, c, axis_d, R=0.12, spokes=4):
    dv = np.asarray(axis_d, np.float32) / np.linalg.norm(axis_d)
    side = np.cross(dv, np.array([0, 1, 0], np.float32))
    if np.linalg.norm(side) < 1e-3:
        side = np.array([1, 0, 0], np.float32)
    side /= np.linalg.norm(side)
    up = np.cross(side, dv)
    ring = [tuple(np.asarray(c) + (side * math.cos(TAU * k / 24) + up * math.sin(TAU * k / 24)) * R) for k in range(25)]
    for i in range(24):
        mb.add_tube_between(reg, ring[i], ring[i + 1], 0.011, 0.011, n_seg=8, caps=False)
    for k in range(spokes):
        a = TAU * k / spokes
        mb.add_tube_between(reg, tuple(c), tuple(np.asarray(c) + (side * math.cos(a) + up * math.sin(a)) * R), 0.007, 0.007, n_seg=6)
    lathe_along(mb, reg, [(0.0, -0.02), (0.025, -0.02), (0.025, 0.02), (0.0, 0.02)], tuple(c), tuple(dv), n=12)


# ==============================================================================
# The Sighing Stack: the vent station
# ==============================================================================
def b_fan_panel(mats, v):
    """A vent station's axial fan on the wall: a square housing with a deep bell-mouth, seven twisted blades on the hub,
    a ring-and-spoke guard, the motor and its cable, louvred bypass panels above."""
    mb = MultiMatMeshBuilder("anr_fan_panel", mats)
    W, D, H = 1.5, 0.6, 2.2
    zb = -D / 2
    cy, R = 0.92, 0.58
    # housing: a plate with a round hole, deep enough for the bell-mouth
    hole = circle_pts(0.0, 0.0, R + 0.02, 40)
    profile_z(mb, "panel_grey", [(-0.72, -0.82), (0.72, -0.82), (0.72, 0.72), (-0.72, 0.72)], zb, zb + 0.06, round_r=0.03, holes=[hole], offset=(0, cy, 0))
    mb.add_lathe("alloy_white", [(R + 0.05, 0.0), (R + 0.02, 0.06), (R + 0.02, 0.38), (R + 0.09, 0.44), (R + 0.09, 0.46), (R, 0.46), (R, 0.0)],
                 n_seg=40, axis="z", offset=(0, cy, zb))
    mb.add_box("plastic_dark", (2 * R, 2 * R, 0.01), (0, cy, zb + 0.012))
    # motor and hub
    lathe_along(mb, "dark_steel", [(0.0, 0.0), (0.16, 0.0), (0.17, 0.05), (0.17, 0.22), (0.12, 0.26), (0.0, 0.26)], (0, cy, zb + 0.03), (0, 0, 1), n=24)
    for k in range(4):
        a = TAU * k / 4 + PI / 4
        mb.add_box("dark_steel", (0.05, R - 0.12, 0.03), (math.cos(a) * (R + 0.12) / 2, cy + math.sin(a) * (R + 0.12) / 2, zb + 0.14), rot=rot_z(a - PI / 2))
    lathe_along(mb, "alloy_white", [(0.0, 0.0), (0.11, 0.0), (0.12, 0.05), (0.09, 0.10), (0.0, 0.12)], (0, cy, zb + 0.29), (0, 0, 1), n=20)
    # blades: twisted plates made of three tilted slices
    for k in range(7):
        a = TAU * k / 7 + (0.3 if v == 0 else 0.0)
        for s in range(3):
            r0 = 0.15 + s * 0.13
            pitch = 0.55 - s * 0.12
            c = (math.cos(a) * (r0 + 0.065), cy + math.sin(a) * (r0 + 0.065), zb + 0.33)
            mb.add_box("alloy_white" if s < 2 else "panel_grey", (0.14, 0.012, 0.15 - s * 0.02), c, rot=rot_z(a) @ rot_x(pitch))
    # guard: concentric rings and spokes on the front lip
    zg = zb + 0.47
    for rr in (0.16, 0.30, 0.44, R + 0.02):
        mb.add_torus("steel", rr, 0.006, n_maj=40, n_min=5, axis="z", offset=(0, cy, zg))
    for k in range(12):
        a = TAU * k / 12
        mb.add_tube_between("steel", (math.cos(a) * 0.16, cy + math.sin(a) * 0.16, zg), (math.cos(a) * (R + 0.02), cy + math.sin(a) * (R + 0.02), zg), 0.005, 0.005, n_seg=5)
    # bypass louvres above and the plate
    louvre(mb, "dark_steel", "panel_grey", 1.2, 0.40, (0, 1.92, zb + 0.03), n=8, depth=0.05)
    mb.add_box("panel_grey", (1.36, 0.52, 0.04), (0, 1.92, zb + 0.008))
    panel_decal(mb, "st_fan", 0.32, 0.12, (0.5, 0.22, zb + 0.062))
    cable(mb, "rubber", [(0.62, 0.40, zb + 0.06), (0.66, 0.20, zb + 0.10), (0.66, 0.02, zb + 0.10), (0.60, 0.02, zb + 0.20)], 0.018)
    return mb, [], []


def b_pump_set(mats, v):
    """A sump pump set on its skid: the volute and its suction bell, a coupling guard to the finned motor, flanged
    suction and discharge pipes with a gate valve, a pressure gauge, a drain cock and the starter box."""
    mb = MultiMatMeshBuilder("anr_pump_set", mats)
    # skid
    for z in (-0.42, 0.42):
        profile_x(mb, "olive_paint", [(z - 0.06, 0.0), (z + 0.06, 0.0), (z + 0.06, 0.12), (z + 0.04, 0.12), (z + 0.04, 0.02), (z - 0.04, 0.02), (z - 0.04, 0.12), (z - 0.06, 0.12)], -1.12, 1.12)
    mb.add_box("dark_steel", (2.2, 0.02, 0.92), (0, 0.13, 0))
    bolt_heads(mb, "steel", [(x, 0.14, z) for x in (-1.0, -0.3, 0.4, 1.0) for z in (-0.38, 0.38)], (0, 1, 0), r=0.014)
    # volute (axis along x): a snail of tori growing, the casing, the suction bell
    vx, vy = -0.45, 0.52
    for k in range(10):
        rr = 0.22 + 0.012 * k
        mb.add_torus("olive_paint", rr, 0.11 + 0.006 * k, n_maj=24, n_min=10, axis="x", arc0=TAU * k / 10, arc1=TAU * (k + 1) / 10 + 0.05,
                     offset=(vx, vy, 0.0))
    mb.add_cylinder("olive_paint", 0.25, 0.25, 0.20, n_seg=28, axis="x", center=(vx, vy, 0.0))
    lathe_along(mb, "olive_paint", [(0.0, 0.0), (0.12, 0.0), (0.14, 0.10), (0.20, 0.22), (0.20, 0.24), (0.0, 0.24)], (vx - 0.10, vy, 0.0), (-1, 0, 0), n=24)
    _flange(mb, "olive_paint", (vx - 0.34, vy, 0.0), (-1, 0, 0), 0.12, 0.22)
    mb.add_box("olive_paint", (0.5, 0.36, 0.3), (vx, 0.31, 0.0))
    # suction pipe down into the floor sump and out the end of the skid
    cable(mb, "steel", [(vx - 0.37, vy, 0.0), (-0.95, vy, 0.0), (-1.05, 0.40, 0.0), (-1.05, 0.13, 0.0)], 0.11, sub=4, n=18)
    _flange(mb, "steel", (-1.05, 0.13, 0.0), (0, 1, 0), 0.11, 0.20)
    # discharge: up from the volute's top, a gate valve with its handwheel, off toward the wall
    dx = vx + 0.0
    mb.add_cylinder("steel", 0.09, 0.09, 0.40, n_seg=18, center=(dx, vy + 0.48, -0.25))
    lathe_along(mb, "olive_paint", [(0.0, 0.0), (0.10, 0.0), (0.10, 0.10), (0.0, 0.10)], (dx, vy + 0.18, -0.25), (0, 1, 0), n=18)
    rbox(mb, "dark_steel", (0.22, 0.24, 0.26), 0.03, center=(dx, vy + 0.78, -0.25))
    mb.add_cylinder("steel", 0.02, 0.02, 0.22, n_seg=10, center=(dx, vy + 1.0, -0.25))
    _handwheel(mb, "lens_red", (dx, vy + 1.08, -0.25), (0, 1, 0), R=0.13)
    cable(mb, "steel", [(dx, vy + 0.92, -0.25), (dx, 1.48, -0.30), (dx + 0.30, 1.50, -0.40), (dx + 1.0, 1.50, -0.44)], 0.09, sub=4, n=18)
    _flange(mb, "steel", (dx + 1.0, 1.50, -0.44), (1, 0, 0), 0.09, 0.17)
    # gauge on a siphon loop
    mb.add_tube_between("brass", (dx + 0.09, vy + 0.62, -0.25), (dx + 0.25, vy + 0.62, -0.25), 0.008, 0.008, n_seg=6)
    lathe_along(mb, "steel", [(0.0, 0.0), (0.07, 0.0), (0.07, 0.04), (0.0, 0.04)], (dx + 0.25, vy + 0.70, -0.25 + 0.0), (0, 0, 1), n=24)
    panel_decal(mb, "gauge_a" if v == 0 else "gauge_b", 0.12, 0.12, (dx + 0.25, vy + 0.70, -0.25 + 0.04))
    # coupling guard and motor
    mb.add_box("hazard", (0.30, 0.26, 0.30), (0.05, vy, 0.0))
    fins = [(0.0, 0.0), (0.20, 0.0)]
    for i in range(14):
        fins += [(0.20, 0.03 + i * 0.04), (0.225, 0.035 + i * 0.04), (0.225, 0.05 + i * 0.04), (0.20, 0.055 + i * 0.04)]
    fins += [(0.20, 0.62), (0.16, 0.66), (0.0, 0.66)]
    lathe_along(mb, "olive_paint", fins, (0.22, vy, 0.0), (1, 0, 0), n=28)
    mb.add_box("olive_paint", (0.5, 0.30, 0.34), (0.55, 0.28, 0.0))
    lathe_along(mb, "dark_steel", [(0.0, 0.0), (0.12, 0.0), (0.12, 0.05), (0.0, 0.08)], (0.88, vy, 0.0), (1, 0, 0), n=18)
    # starter box on a stand
    mb.add_box("dark_steel", (0.05, 1.1, 0.05), (1.0, 0.68, 0.38))
    rbox(mb, "panel_grey", (0.28, 0.36, 0.16), 0.015, center=(1.0, 1.10, 0.33))
    _lamp(mb, (0.94, 1.20, 0.41), (0, 0, 1), 0.012, None, off="lens_green")
    _lamp(mb, (1.06, 1.20, 0.41), (0, 0, 1), 0.012, None, off="lens_red")
    mb.add_cylinder("plastic_dark", 0.03, 0.03, 0.03, n_seg=12, axis="z", center=(1.0, 1.06, 0.42))
    panel_decal(mb, "st_pump", 0.18, 0.075, (1.0, 0.98, 0.411))
    cable(mb, "rubber", [(1.0, 0.92, 0.33), (0.9, 0.6, 0.3), (0.75, 0.45, 0.15)], 0.014)
    return mb, [], []


def b_valve_manifold(mats, v):
    """A wall manifold: a flanged header on brackets, four drops each with a gate valve and handwheel, gauges on two,
    a drain line to the floor gully, code tags on chains."""
    mb = MultiMatMeshBuilder("anr_valve_manifold", mats)
    W, D, H = 2.0, 0.45, 2.0
    zb = -D / 2
    hy, hz = 1.62, zb + 0.20
    mb.add_cylinder("steel", 0.10, 0.10, 1.84, n_seg=22, axis="x", center=(0, hy, hz))
    for x in (-0.92, 0.92):
        _flange(mb, "steel", (x, hy, hz), (1 if x > 0 else -1, 0, 0), 0.10, 0.17)
    for x in (-0.7, 0.0, 0.7):
        profile_x(mb, "dark_steel", [(zb, hy - 0.14), (zb + 0.12, hy - 0.14), (zb + 0.12, hy - 0.11), (zb + 0.03, hy - 0.11), (zb + 0.03, hy + 0.14), (zb, hy + 0.14)], x - 0.03, x + 0.03)
        mb.add_torus("steel", 0.105, 0.01, n_maj=24, n_min=5, axis="x", offset=(x, hy, hz))
    for i, x in enumerate((-0.66, -0.22, 0.22, 0.66)):
        mb.add_cylinder("steel", 0.055, 0.055, 0.40, n_seg=16, center=(x, hy - 0.30, hz))
        rbox(mb, "olive_paint", (0.16, 0.20, 0.18), 0.02, center=(x, hy - 0.58, hz))
        mb.add_cylinder("steel", 0.016, 0.016, 0.14, n_seg=8, axis="z", center=(x, hy - 0.58, hz + 0.15))
        _handwheel(mb, ["lens_red", "lens_red", "olive_paint", "lens_red"][i], (x, hy - 0.58, hz + 0.23), (0, 0, 1), R=0.09)
        mb.add_cylinder("steel", 0.055, 0.055, 0.70, n_seg=16, center=(x, hy - 1.03, hz))
        cable(mb, "steel", [(x, hy - 1.38, hz), (x, 0.10, hz), (x + 0.0, 0.06, hz - 0.12), (x, 0.06, zb + 0.02)], 0.055, sub=3, n=14)
        if i in (1, 3):
            mb.add_tube_between("brass", (x + 0.055, hy - 0.84, hz), (x + 0.14, hy - 0.84, hz), 0.007, 0.007, n_seg=6)
            lathe_along(mb, "steel", [(0.0, 0.0), (0.06, 0.0), (0.06, 0.035), (0.0, 0.035)], (x + 0.14, hy - 0.84, hz - 0.017), (0, 0, 1), n=20)
            panel_decal(mb, "gauge_a" if i == 1 else "gauge_b", 0.10, 0.10, (x + 0.14, hy - 0.84, hz + 0.018))
        # brass tag on a chain
        mb.add_box("brass", (0.06, 0.04, 0.003), (x + 0.10, hy - 0.68, hz + 0.08))
        cable(mb, "steel", [(x + 0.03, hy - 0.58, hz + 0.08), (x + 0.10, hy - 0.66, hz + 0.08)], 0.002, sub=2, n=4)
    return mb, [], []


# ==============================================================================
# The Kennels: the raided caravan
# ==============================================================================
def _wheel(mb, c, axis_d, R=0.55, spokes=10, broken=0):
    dv = np.asarray(axis_d, np.float32) / np.linalg.norm(axis_d)
    lathe_along(mb, "wood", [(R - 0.06, -0.05), (R, -0.05), (R, 0.05), (R - 0.06, 0.05), (R - 0.06, -0.05)], tuple(np.asarray(c) - dv * 0.0), tuple(dv), n=36)
    lathe_along(mb, "iron_pitted", [(R, -0.04), (R + 0.015, -0.04), (R + 0.015, 0.04), (R, 0.04)], tuple(c), tuple(dv), n=36)
    lathe_along(mb, "wood", [(0.0, -0.11), (0.09, -0.11), (0.11, -0.05), (0.11, 0.05), (0.09, 0.11), (0.0, 0.11)], tuple(c), tuple(dv), n=18)
    side = np.cross(dv, np.array([0, 1, 0], np.float32))
    if np.linalg.norm(side) < 1e-3:
        side = np.array([1, 0, 0], np.float32)
    side /= np.linalg.norm(side)
    up = np.cross(side, dv)
    for k in range(spokes):
        if k < broken:
            continue
        a = TAU * k / spokes
        e = np.asarray(c) + (side * math.cos(a) + up * math.sin(a)) * (R - 0.05)
        mb.add_tube_between("wood", tuple(np.asarray(c) + (side * math.cos(a) + up * math.sin(a)) * 0.1), tuple(e), 0.022, 0.018, n_seg=7)


def b_wreck_cart(mats, v):
    """The caravan's cart the Stalkers stopped: the bed box tipped on a smashed wheel, the other wheel standing, the
    shafts snapped, bales split and jars broken spilling from the tail."""
    mb = MultiMatMeshBuilder("dv_wreck_cart", mats)
    mk = mark(mb)
    # the bed: planked sides on a frame, built level then tipped
    L, Wb, Hb = 2.4, 1.3, 0.45
    mb.add_box("wood", (L, 0.05, Wb), (0, 0.0, 0))
    for z in (-Wb / 2, Wb / 2):
        for k in range(3):
            mb.add_box("wood", (L, 0.13, 0.04), (0, 0.09 + k * 0.14, z))
        for x in (-1.1, -0.4, 0.4, 1.1):
            mb.add_box("wood", (0.07, 0.46, 0.06), (x, 0.21, z * 1.02))
    for k in range(3):
        mb.add_box("wood", (0.04, 0.13, Wb), (-L / 2, 0.09 + k * 0.14, 0))
    for x in (-0.9, 0.0, 0.9):
        mb.add_box("iron_pitted", (0.05, 0.012, Wb + 0.08), (x, -0.03, 0))
    # bales and jars still in the bed
    for i, (x, z) in enumerate(((-0.7, -0.3), (-0.7, 0.3), (0.0, -0.3))):
        rbox(mb, "canvas", (0.55, 0.38, 0.5), 0.1, center=(x, 0.22, z))
        for dx in (-0.15, 0.15):
            mb.add_box("rope", (0.025, 0.40, 0.52), (x + dx, 0.22, z))
    xform_since(mb, mk, rot_z(0.26) @ rot_x(0.18), (0, 0.58, 0))
    # wheels: one standing on its axle at the high side, the other smashed and flat under the low corner
    _wheel(mb, (0.15, 0.56, 0.78), (0, 0, 1), R=0.55)
    _wheel(mb, (0.15, 0.06, -0.92), (0.15, 1, 0.1), R=0.55, broken=4)
    mb.add_cylinder("iron_pitted", 0.04, 0.04, 1.6, n_seg=10, axis="z", center=(0.15, 0.45, 0.0), rot=rot_x(0.2))
    # shafts snapped off the front
    mb.add_tube_between("wood", (-1.2, 0.30, -0.35), (-1.65, 0.05, -0.45), 0.04, 0.035, n_seg=8)
    mb.add_tube_between("wood", (-1.2, 0.36, 0.35), (-1.62, 0.06, 0.75), 0.04, 0.035, n_seg=8)
    # spilled from the tail: a split bale, a broken jar, a whole one on its side
    rbox(mb, "canvas", (0.55, 0.30, 0.45), 0.1, center=(1.30, 0.15, 0.55), rot=rot_y(0.5))
    for k in range(5):
        a = k * 1.3
        mb.add_rock_boulder("canvas_faded", (0.12, 0.05, 0.09), 0.0, cx=1.25 + 0.12 * math.cos(a), cz=0.10 + 0.1 * math.sin(a), seed=k + 3, n_seg=8, n_rings=4)
    jar = [(0.0, 0.0), (0.09, 0.0), (0.16, 0.10), (0.17, 0.22), (0.12, 0.34), (0.07, 0.38), (0.08, 0.42), (0.0, 0.42)]
    lathe_along(mb, "terracotta", jar, (1.10, 0.17, -0.60), (1, 0, 0.3), n=18)
    for k in range(7):
        a = k * 0.9
        mb.add_box("terracotta", (0.10, 0.015, 0.07), (0.95 + 0.25 * math.cos(a) * 0.7, 0.008, -0.15 + 0.2 * math.sin(a)), rot=rot_y(a) @ rot_x(0.12 * (k % 3)))
    lathe_along(mb, "terracotta", [(0.0, 0.0), (0.09, 0.0), (0.16, 0.10), (0.17, 0.20), (0.15, 0.24), (0.0, 0.24)], (0.70, 0.0, -0.95), (0, 1, 0), n=18)
    ground(mb)
    lo, hi = bounds(mb)
    xform_since(mb, {}, None, (-(lo[0] + hi[0]) / 2, 0.0, -(lo[2] + hi[2]) / 2))
    return mb, [], []


def b_beast_bones(mats, v):
    """What the drovers' draught beast left: a hexapod's long spine and its three girdles, the ribs fallen in, six legs'
    long bones splayed, the horned skull a little apart, a leather breast-strap with its brass rings still on the neck."""
    mb = MultiMatMeshBuilder("dv_beast_bones", mats)
    sp = [(-0.95 + k * 0.10, 0.12 + 0.04 * math.sin(k * 0.3), 0.04 * math.sin(k * 0.35)) for k in range(19)]
    for p in sp:
        mb.add_cylinder("bone", 0.035, 0.032, 0.07, n_seg=12, axis="x", center=p)
        mb.add_box("bone", (0.025, 0.07, 0.02), (p[0], p[1] + 0.05, p[2]))
        mb.add_box("bone", (0.02, 0.02, 0.12), (p[0], p[1], p[2]))
    for k in range(12):
        x = -0.55 + k * 0.09
        for sz in (-1, 1):
            if (k + (sz > 0)) % 5 == 2:
                continue
            arc = []
            for i in range(7):
                t = i / 6
                arc.append((x + 0.03 * t, 0.14 + 0.20 * math.sin(t * PI * 0.62) - 0.15 * t * t, sz * (0.04 + 0.34 * math.sin(t * PI * 0.5))))
            arc = [(a, max(b, 0.012), c) for a, b, c in arc]
            cable(mb, "bone", arc, 0.012, sub=2, n=6)
    for gx in (-0.75, -0.05, 0.6):
        for sz in (-1, 1):
            mb.add_sphere("bone", 0.10, center=(gx, 0.10, sz * 0.12), scale_xyz=(0.7, 0.5, 1.0), n_seg=12, n_rings=6)
            a = 0.5 + 0.3 * sz + gx
            knee = (gx + 0.35 * math.cos(a) * 0.5, 0.05, sz * (0.30 + 0.25 * abs(math.sin(a))))
            foot = (knee[0] + 0.25 * math.cos(a + 0.6), 0.04, knee[2] + sz * 0.22)
            mb.add_tube_between("bone", (gx, 0.08, sz * 0.18), knee, 0.035, 0.028, n_seg=10)
            mb.add_sphere("bone", 0.045, center=knee, n_seg=10, n_rings=5)
            mb.add_tube_between("bone", knee, foot, 0.028, 0.022, n_seg=10)
    # skull: long-faced, a pair of swept horns, the jaw dropped beside it
    sk = np.array([-1.18, 0.15, 0.20], np.float32)
    mb.add_sphere("bone", 0.14, center=tuple(sk), scale_xyz=(1.0, 0.8, 0.85), n_seg=16, n_rings=8)
    lathe_along(mb, "bone", [(0.0, 0.0), (0.10, 0.0), (0.09, 0.14), (0.06, 0.24), (0.03, 0.28), (0.0, 0.29)], tuple(sk + np.array([-0.05, -0.03, 0])), (-1, -0.15, 0.1), n=12)
    for sz in (-1, 1):
        mb.add_sphere("plastic_dark", 0.03, center=tuple(sk + np.array([-0.08, 0.03, sz * 0.09])), n_seg=8, n_rings=4)
        horn = [tuple(sk + np.array([0.02, 0.08, sz * 0.08])), tuple(sk + np.array([0.15, 0.20, sz * 0.18])), tuple(sk + np.array([0.32, 0.22, sz * 0.22])),
                tuple(sk + np.array([0.42, 0.14, sz * 0.18]))]
        hs = []
        for i in range(len(horn) - 1):
            mb.add_tube_between("bone", horn[i], horn[i + 1], 0.04 - i * 0.011, 0.04 - (i + 1) * 0.011 + 0.004, n_seg=10)
    cable(mb, "bone", [(-1.32, 0.03, 0.42), (-1.12, 0.03, 0.50), (-0.98, 0.03, 0.44)], 0.022, sub=3)
    # the breast strap with brass rings on the neck
    pts = [(-0.98, 0.012, -0.30), (-0.96, 0.18, -0.12), (-0.94, 0.24, 0.05), (-0.96, 0.18, 0.20), (-0.99, 0.012, 0.34)]
    ribbon(mb, "leather", pts, [0.06] * 5, side=(1, 0, 0), thick=0.008)
    for p in (pts[1], pts[3]):
        mb.add_torus("brass", 0.035, 0.007, n_maj=14, n_min=5, axis="z", offset=p)
    ground(mb)
    lo, hi = bounds(mb)
    xform_since(mb, {}, None, (-(lo[0] + hi[0]) / 2, 0.0, -(lo[2] + hi[2]) / 2))
    return mb, [], []


# ==============================================================================
# The Begging Bowl: the tracking room and the Historians' cordon
# ==============================================================================
def b_tracking_desk(mats, v):
    """The uplink's tracking desk: a curved desk on a plinth, a big tilted plot screen showing the Station's ground track,
    a row of slate slots (the ephemeris slate in the first, v0) and two handsets on hooks."""
    mb = MultiMatMeshBuilder("anr_tracking_desk", mats)
    R0, R1 = 0.55, 1.25
    a0, a1 = -0.95, 0.95
    import manifold3d as m3d
    ring = m3d.CrossSection([[(R0 * math.sin(a), R0 * math.cos(a)) for a in np.linspace(a0, a1, 24)] +
                             [(R1 * math.sin(a), R1 * math.cos(a)) for a in np.linspace(a1, a0, 24)]])
    # plinth and desk top as extrusions of the arc band (section in x,z), placed with y up
    Rup = np.array([[1, 0, 0], [0, 0, 1], [0, 1, 0]], np.float32)
    mb.add_manifold("panel_grey", ring.offset(-0.06, m3d.JoinType.Round).extrude(0.70), rot=Rup, offset=(0, 0.0, -0.75))
    mb.add_manifold("alloy_white", ring.offset(0.0, m3d.JoinType.Round).extrude(0.05), rot=Rup, offset=(0, 0.70, -0.75))
    mb.add_manifold("rubber", ring.offset(-0.08, m3d.JoinType.Round).extrude(0.04), rot=Rup, offset=(0, 0.01, -0.75))
    # front edge rail
    pts = [(R1 * math.sin(a), 0.74, -0.75 + R1 * math.cos(a)) for a in np.linspace(a0, a1, 18)]
    cable(mb, "rubber", pts, 0.028, sub=2, n=10)
    # the screen on a yoke at the back, tilted
    sc = (0.0, 1.05, -0.62)
    mb.add_box("dark_steel", (0.08, 0.36, 0.08), (0.0, 0.88, -0.70))
    rbox(mb, "alloy_white", (1.30, 0.80, 0.10), 0.03, center=sc, rot=rot_x(-0.25))
    n = np.array([0, math.sin(0.25), math.cos(0.25)], np.float32)
    mb.add_quad_panel("scr_ephem" if v == 0 else "scr_ephem_dead", 1.16, 0.70, tuple(np.asarray(sc) + n * 0.052), rot=rot_x(-0.25))
    # slate slots in the desk top, right side
    for k in range(4):
        a = 0.35 + k * 0.12
        x, z = 0.92 * math.sin(a), -0.75 + 0.92 * math.cos(a)
        mb.add_box("dark_steel", (0.10, 0.012, 0.03), (x, 0.756, z), rot=rot_y(a))
        if k == 0 and v == 0:
            mb.add_box("plastic_dark", (0.09, 0.14, 0.012), (x, 0.82, z), rot=rot_y(a) @ rot_x(0.2))
            mb.add_box("glow_cyan", (0.07, 0.10, 0.002), (x + 0.0, 0.83, z + 0.008), rot=rot_y(a) @ rot_x(0.2))
    # handsets
    for sx in (-1, 1):
        a = sx * 0.75
        x, z = 1.05 * math.sin(a), -0.75 + 1.05 * math.cos(a)
        rbox(mb, "plastic_dark", (0.05, 0.05, 0.20), 0.02, center=(x, 0.78, z), rot=rot_y(a))
        cable(mb, "rubber", [(x, 0.76, z), (x * 1.05, 0.5, z + 0.05), (x * 0.95, 0.70, z - 0.05)], 0.005, sub=4)
    # a keyboard on the desk
    rbox(mb, "plastic_dark", (0.50, 0.03, 0.18), 0.01, center=(0.0, 0.765, 0.05))
    for i in range(10):
        for j in range(3):
            mb.add_box("ceramic_white", (0.035, 0.012, 0.035), (-0.20 + i * 0.045, 0.785, 0.0 + j * 0.045))
    return mb, [], ([{"pos": [0.0, 1.05, -0.3], "color": [0.55, 0.75, 1.0], "energy": 0.35, "range": 2.4}] if v == 0 else [])


def b_ceiling_fall(mats, v):
    """A ceiling come down: slabs of the deck's concrete with their rebar bent out, two white panels and a light fitting
    on top, a heap of grit and fines round it."""
    mb = MultiMatMeshBuilder("anr_ceiling_fall", mats)
    rng = np.random.default_rng(91)
    for k, (cx, cz, rx, rz) in enumerate(((-0.3, 0.0, 0.70, 0.45), (0.45, -0.15, 0.55, 0.40), (0.1, 0.40, 0.50, 0.32))):
        mb.add_rock_boulder("ash", (rx, 0.06, rz), 0.0, cx=cx, cz=cz, seed=5 + k, n_seg=14, n_rings=5)
    for i, (x, z, ry, rx, rz) in enumerate(((-0.55, -0.2, 0.3, 0.25, -0.15), (0.45, 0.15, -0.5, -0.2, 0.3), (0.0, 0.45, 1.2, 0.1, 0.05))):
        sz = (0.9 - 0.15 * i, 0.12, 0.7 - 0.1 * i)
        mb.add_box("concrete", sz, (x, 0.16 + 0.06 * i, z), rot=rot_y(ry) @ rot_x(rx) @ rot_z(rz))
        for k in range(3):
            p0 = np.array([x + 0.3 * math.cos(ry + k), 0.20 + 0.06 * i, z + 0.3 * math.sin(ry + k)], np.float32)
            p1 = p0 + np.array([0.12 * math.cos(ry + k), 0.22, 0.12 * math.sin(ry + k)], np.float32)
            p2 = p1 + np.array([0.15, 0.05, -0.05], np.float32)
            cable(mb, "rust", [tuple(p0), tuple(p1), tuple(p2)], 0.007, sub=2, n=5)
    mb.add_box("alloy_white", (0.9, 0.02, 0.6), (-0.4, 0.42, 0.15), rot=rot_y(0.7) @ rot_x(0.35))
    mb.add_box("alloy_white", (0.6, 0.02, 0.6), (0.55, 0.33, -0.35), rot=rot_y(-0.3) @ rot_z(-0.4))
    # the light fitting, its tube broken
    rbox(mb, "dark_steel", (1.2, 0.06, 0.14), 0.01, center=(0.1, 0.50, -0.05), rot=rot_y(0.2) @ rot_z(0.18))
    mb.add_cylinder("glass_dark", 0.02, 0.02, 0.6, n_seg=10, axis="x", center=(-0.15, 0.53, -0.02), rot=rot_y(0.2) @ rot_z(0.18))
    for k in range(10):
        mb.add_box("glass_dark", (0.03, 0.004, 0.02), (rng.uniform(0.3, 0.9), 0.06, rng.uniform(-0.5, 0.3)), rot=rot_y(rng.uniform(0, PI)))
    for k in range(14):
        r = rng.uniform(0.04, 0.10)
        a = rng.uniform(0, TAU)
        d = rng.uniform(0.6, 1.0)
        mb.add_rock_boulder("concrete", (r, r * 0.6, r * 0.8), 0.0, cx=d * 1.05 * math.cos(a), cz=d * 0.75 * math.sin(a), seed=int(rng.integers(1000)), n_seg=7, n_rings=4)
    cable(mb, "cable_bundle", [(-1.0, 0.03, 0.6), (-0.6, 0.25, 0.4), (-0.2, 0.45, 0.2), (0.3, 0.58, 0.1)], 0.02)
    ground(mb)
    return mb, [], []


def b_cordon_seal(mats, v):
    """A Historians' cordon post: a saffron-lacquered post on a dressed stone, lead cap and brass bands, the Order's seal
    plate on its face and a hasp for the rope."""
    mb = MultiMatMeshBuilder("dv_cordon_seal", mats)
    mb.add_rock_boulder("concrete", (0.26, 0.10, 0.24), 0.0, seed=4, n_seg=8, n_rings=4)
    lathe_along(mb, "saffron_lacquer", [(0.0, 0.08), (0.075, 0.08), (0.07, 1.30), (0.0, 1.30)], (0, 0, 0), (0, 1, 0), n=8, smooth=False)
    for y in (0.30, 1.0, 1.24):
        lathe_along(mb, "brass", [(0.0, 0.0), (0.082, 0.0), (0.082, 0.03), (0.0, 0.03)], (0, y, 0), (0, 1, 0), n=8, smooth=False)
    lathe_along(mb, "lead", [(0.0, 0.0), (0.10, 0.0), (0.10, 0.03), (0.06, 0.11), (0.0, 0.13)], (0, 1.30, 0), (0, 1, 0), n=8, smooth=False)
    mb.add_box("lead", (0.16, 0.16, 0.012), (0, 1.12, 0.078))
    panel_decal(mb, "order_seal", 0.14, 0.14, (0, 1.12, 0.084))
    for sx in (-1, 1):
        mb.add_torus("steel", 0.03, 0.007, n_maj=12, n_min=5, axis="z", offset=(sx * 0.09, 0.92, 0.0), rot=rot_y(PI / 2))
    # a wax seal dribbled on the cap's seam
    mb.add_sphere("wax", 0.03, center=(0.0, 1.30, 0.07), scale_xyz=(1.0, 0.6, 0.5), n_seg=10, n_rings=5)
    return mb, [], []


def b_cordon_rope(mats, v):
    """The cordon's rope between two posts (posts not included): a sagging hemp rope from hasp to hasp at 0.92 m, saffron
    tags tied along it, a lead seal tag hanging at its middle."""
    mb = MultiMatMeshBuilder("dv_cordon_rope", mats)
    p0, p1 = (-1.95, 0.92, 0.0), (1.95, 0.92, 0.0)
    pts = []
    for i in range(17):
        t = i / 16
        x = p0[0] + (p1[0] - p0[0]) * t
        y = 0.92 - 0.30 * (1 - (2 * t - 1) ** 2)
        pts.append((x, y, 0.0))
    cable(mb, "rope", pts, 0.012, sub=2, n=8)
    for k, t in enumerate((0.18, 0.34, 0.66, 0.82)):
        i = int(t * 16)
        p = pts[i]
        tail = [(p[0], p[1] - 0.01, 0.0), (p[0] + 0.02, p[1] - 0.12, 0.01), (p[0] + 0.03, p[1] - 0.24, 0.02)]
        ribbon(mb, "saffron_cloth", tail, [0.05, 0.045, 0.04], side=(1, 0, 0.2), thick=0.002)
    mid = pts[8]
    cable(mb, "rope", [mid, (mid[0], mid[1] - 0.10, 0.0)], 0.004, sub=2, n=5)
    mb.add_cylinder("lead", 0.045, 0.045, 0.012, n_seg=16, axis="z", center=(mid[0], mid[1] - 0.15, 0.0))
    panel_decal(mb, "order_seal", 0.07, 0.07, (mid[0], mid[1] - 0.15, 0.006))
    ground(mb)
    return mb, [], []


def b_lectern(mats, v):
    """The cordon's log lectern: a saffron-draped slope on a turned post and tripod, the open ledger weighted with a lead
    bar, an inkpot in its well, a pen on the ledge."""
    mb = MultiMatMeshBuilder("dv_lectern", mats)
    for k in range(3):
        a = TAU * k / 3
        mb.add_tube_between("wood", (0.0, 0.40, 0.0), (0.28 * math.sin(a), 0.0, 0.28 * math.cos(a)), 0.022, 0.018, n_seg=8)
    lathe_along(mb, "wood", [(0.0, 0.0), (0.04, 0.0), (0.035, 0.1), (0.045, 0.2), (0.03, 0.4), (0.035, 0.7), (0.0, 0.7)], (0, 0.35, 0), (0, 1, 0), n=12)
    a = 0.35
    top_c = (0.0, 1.12, 0.0)
    rbox(mb, "wood", (0.62, 0.035, 0.46), 0.008, center=top_c, rot=rot_x(a))
    # the saffron cloth falling over the back edge
    S = np.array([0, math.sin(a), -math.cos(a)], np.float32)
    N = np.array([0, math.cos(a), math.sin(a)], np.float32)
    back = np.asarray(top_c) + S * 0.23 + N * 0.02
    for x in np.linspace(-0.24, 0.24, 5):
        ribbon(mb, "saffron_cloth", [tuple(back + np.array([x, 0, 0]) - S * 0.10), tuple(back + np.array([x, 0.005, 0])), tuple(back + np.array([x, -0.06, -0.04])),
                                     tuple(back + np.array([x, -0.22, -0.05]))], [0.12] * 4, side=(1, 0, 0), thick=0.002)
    # ledge, ledger, weight, pot, pen
    mb.add_box("wood", (0.62, 0.04, 0.03), tuple(np.asarray(top_c) - S * 0.235 + N * 0.02), rot=rot_x(a))
    led = np.asarray(top_c) + N * 0.03
    rbox(mb, "leather", (0.50, 0.025, 0.36), 0.006, center=tuple(led), rot=rot_x(a))
    mb.add_quad_panel("ledger", 0.48, 0.32, tuple(led + N * 0.0135), rot=rot_x(a) @ rot_x(-PI / 2))
    mb.add_box("lead", (0.30, 0.02, 0.03), tuple(led + N * 0.03 + S * 0.12), rot=rot_x(a))
    lathe_along(mb, "plastic_dark", [(0.0, 0.0), (0.03, 0.0), (0.032, 0.04), (0.012, 0.055), (0.012, 0.065), (0.0, 0.065)], tuple(led + S * -0.21 + np.array([0.26, 0.02, 0.02])), (0, 1, 0), n=12)
    mb.add_tube_between("wood", tuple(led + np.array([-0.18, 0.02, 0.0]) - S * 0.22), tuple(led + np.array([0.02, 0.02, 0.0]) - S * 0.22), 0.004, 0.002, n_seg=5)
    ground(mb)
    return mb, [], []


def b_brazier(mats, v):
    """A camp brazier: a riveted iron bowl on three splayed legs, a grate of bars, coals; lit (v0, embers glowing, a lamp)
    or cold (v1, grey ash and charred ends)."""
    mb = MultiMatMeshBuilder("dv_brazier", mats)
    for k in range(3):
        a = TAU * k / 3
        cable(mb, "iron_pitted", [(0.30 * math.sin(a), 0.0, 0.30 * math.cos(a)), (0.24 * math.sin(a), 0.35, 0.24 * math.cos(a)), (0.20 * math.sin(a), 0.72, 0.20 * math.cos(a))], 0.018, sub=3)
        mb.add_sphere("iron_pitted", 0.03, center=(0.30 * math.sin(a), 0.03, 0.30 * math.cos(a)), scale_xyz=(1, 0.6, 1), n_seg=8, n_rings=4)
    mb.add_torus("iron_pitted", 0.21, 0.012, n_maj=20, n_min=5, axis="y", offset=(0, 0.35, 0))
    bowl = [(0.0, 0.70), (0.12, 0.70), (0.26, 0.78), (0.34, 0.92), (0.36, 1.02), (0.345, 1.02), (0.325, 0.93), (0.25, 0.80), (0.12, 0.73), (0.0, 0.73)]
    mb.add_lathe("iron_pitted", bowl, n_seg=24)
    for k in range(12):
        a = TAU * k / 12
        mb.add_sphere("iron_pitted", 0.008, center=(0.352 * math.cos(a), 0.985, 0.352 * math.sin(a)), n_seg=6, n_rings=3)
    for k in range(5):
        x = -0.24 + k * 0.12
        mb.add_box("iron_pitted", (0.018, 0.018, 0.56 - abs(x) * 0.6), (x, 0.90, 0.0))
    rng = np.random.default_rng(13 + v)
    mb.add_rock_boulder("ash", (0.27, 0.04, 0.27), 0.86, seed=2, n_seg=14, n_rings=4)
    for k in range(14):
        r = rng.uniform(0.03, 0.06)
        a = rng.uniform(0, TAU)
        d = rng.uniform(0.0, 0.20)
        mb.add_rock_boulder("ember" if (v == 0 and k % 2 == 0) else "char", (r, r * 0.7, r * 0.9), 0.90 + rng.uniform(0, 0.03), cx=d * math.cos(a), cz=d * math.sin(a), seed=int(rng.integers(999)), n_seg=7, n_rings=4)
    for k in range(3):
        a = k * 2.1
        p0 = (0.05 * math.cos(a), 0.95, 0.05 * math.sin(a))
        p1 = (0.40 * math.cos(a + 0.2), 1.0 + 0.04 * k, 0.40 * math.sin(a + 0.2))
        mb.add_tube_between("char", p0, p1, 0.025, 0.02, n_seg=8)
        mb.add_tube_between("wood", p1, (0.40 * math.cos(a + 0.2) * 1.05, 1.0 + 0.04 * k, 0.40 * math.sin(a + 0.2) * 1.05), 0.02, 0.02, n_seg=8)
    lights = [{"pos": [0.0, 1.15, 0.0], "color": [1.0, 0.55, 0.22], "energy": 1.4, "range": 4.5}] if v == 0 else []
    return mb, [], lights


def b_bedroll(mats, v):
    """A bedroll rolled and strapped: blanket wound over a hide groundsheet, the spiral end showing, two straps."""
    mb = MultiMatMeshBuilder("dv_bedroll", mats)
    mb.add_cylinder("canvas_faded", 0.14, 0.14, 0.78, n_seg=24, axis="x", center=(0, 0.14, 0))
    for sx in (-1, 1):
        for k in range(4):
            mb.add_torus("canvas" if k % 2 else "leather", 0.035 + k * 0.03, 0.014, n_maj=20, n_min=6, axis="x", offset=(sx * 0.39, 0.14, 0.0))
    for x in (-0.22, 0.22):
        mb.add_torus("leather", 0.145, 0.01, n_maj=24, n_min=5, axis="x", offset=(x, 0.14, 0.0))
        mb.add_box("brass", (0.03, 0.03, 0.01), (x, 0.23, 0.11))
    ribbon(mb, "canvas_faded", [(0.0, 0.25, 0.10), (0.0, 0.15, 0.15), (0.0, 0.02, 0.18), (0.0, 0.003, 0.24)], [0.70, 0.70, 0.72, 0.72], side=(1, 0, 0), thick=0.006)
    ground(mb)
    return mb, [], []


def b_watch_shelter(mats, v):
    """The cordon's watch shelter: a saffron canvas lean-to on two poles and a ridge bar, guyed to pegs, a groundsheet, a
    stool, a water jar and a lamp hook."""
    mb = MultiMatMeshBuilder("dv_watch_shelter", mats)
    W, D, H = 2.6, 2.0, 2.4
    for x in (-1.15, 1.15):
        mb.add_tube_between("wood", (x, 0.0, 0.55), (x, 2.25, 0.55), 0.035, 0.03, n_seg=8)
    mb.add_tube_between("wood", (-1.22, 2.22, 0.55), (1.22, 2.22, 0.55), 0.03, 0.03, n_seg=8)
    # the sheet: a sagging surface from the ridge down to the ground at the back
    for x in np.linspace(-1.20, 1.20, 9)[:-1]:
        pts = [(x + 0.15, 2.22 - 2.1 * t - 0.12 * math.sin(PI * t), 0.55 - 1.45 * t) for t in np.linspace(0, 1, 9)]
        pts = [(a, max(b, 0.004), c) for a, b, c in pts]
        ribbon(mb, "saffron_cloth", pts, [0.31] * 9, side=(1, 0, 0), thick=0.003)
    # front valance
    for x in np.linspace(-1.1, 1.1, 6):
        ribbon(mb, "saffron_cloth", [(x, 2.22, 0.57), (x, 2.05, 0.58), (x, 1.95, 0.60)], [0.40, 0.40, 0.40], side=(1, 0, 0), thick=0.002)
    # guys and pegs
    for x in (-1.15, 1.15):
        cable(mb, "rope", [(x, 2.2, 0.55), (x * 1.08, 0.04, 0.98)], 0.006, sub=1, n=5)
        mb.add_tube_between("wood", (x * 1.08, 0.12, 0.98), (x * 1.08, 0.0, 0.96), 0.015, 0.01, n_seg=6)
    # groundsheet, stool, jar, lamp hook
    mb.add_box("leather", (1.8, 0.008, 0.9), (0.0, 0.004, 0.0))
    for k in range(3):
        a = TAU * k / 3
        mb.add_tube_between("wood", (0.5, 0.42, 0.25), (0.5 + 0.14 * math.sin(a), 0.0, 0.25 + 0.14 * math.cos(a)), 0.014, 0.012, n_seg=6)
    mb.add_cylinder("wood", 0.17, 0.17, 0.04, n_seg=16, center=(0.5, 0.44, 0.25))
    lathe_along(mb, "terracotta", [(0.0, 0.0), (0.09, 0.0), (0.16, 0.12), (0.17, 0.26), (0.11, 0.38), (0.06, 0.42), (0.07, 0.46), (0.0, 0.46)], (-0.7, 0.008, 0.10), (0, 1, 0), n=18)
    mb.add_box("steel", (0.012, 0.12, 0.012), (0.9, 2.10, 0.58))
    ground(mb)
    return mb, [], []


# ==============================================================================
# Nowt: the Glaziers' clean rooms
# ==============================================================================
def b_air_shower(mats, v):
    """A walk-through air shower: two nozzle walls, a fan roof with its filter, a perforated floor grate, glazed sliding
    doors parked open at both ends, a status lamp. The way through stays clear (it is a passage)."""
    mb = MultiMatMeshBuilder("anr_air_shower", mats)
    W, D, H = 1.8, 1.0, 2.5   # passage runs along x
    win = [(-0.36, 1.05), (0.36, 1.05), (0.36, 1.85), (-0.36, 1.85)]
    for sz in (-1, 1):
        z = sz * 0.45
        # each wall has a window to see the nozzles through, glazed and framed
        profile_z(mb, "ceramic_white", [(-0.9, 0.0), (0.9, 0.0), (0.9, 2.25), (-0.9, 2.25)], z - 0.05, z + 0.05, holes=[win])
        mb.add_box("tank_glass", (0.72, 0.80, 0.01), (0.0, 1.45, z))
        for (fx, fy, fw, fh) in ((0.0, 1.04, 0.80, 0.04), (0.0, 1.86, 0.80, 0.04), (-0.38, 1.45, 0.04, 0.86), (0.38, 1.45, 0.04, 0.86)):
            mb.add_box("dark_steel", (fw, fh, 0.12), (fx, fy, z))
        for i in range(5):
            for j in range(6):
                if abs(-0.6 + i * 0.3) < 0.45 and 0.95 < 0.55 + j * 0.28 < 1.95:
                    continue
                p = (-0.6 + i * 0.3, 0.55 + j * 0.28, z - sz * 0.052)
                lathe_along(mb, "steel", [(0.0, 0.0), (0.022, 0.0), (0.018, 0.012), (0.009, 0.018), (0.0, 0.018)], p, (0, 0, -sz), n=10)
    rbox(mb, "ceramic_white", (1.8, 0.25, 1.0), 0.03, center=(0, 2.375, 0))
    mb.add_box("plastic_dark", (1.2, 0.02, 0.6), (0, 2.245, 0))
    for k in range(9):
        mb.add_box("steel", (1.2, 0.012, 0.012), (0, 2.24, -0.26 + k * 0.065))
    # floor grate
    mb.add_box("dark_steel", (1.8, 0.03, 0.80), (0, 0.015, 0))
    for k in range(14):
        mb.add_box("steel", (0.02, 0.012, 0.78), (-0.84 + k * 0.13, 0.036, 0))
    # door tracks and doors parked open against the walls' outside? (parked inside the wall line, at both ends)
    for sx in (-1, 1):
        x = sx * 0.88
        mb.add_box("steel", (0.06, 0.04, 1.0), (x, 2.22, 0))
        for sz in (-1,):
            rbox(mb, "steel", (0.05, 2.05, 0.42), 0.01, center=(x, 1.11, sz * 0.18 - 0.08), rot=None)
            mb.add_box("tank_glass", (0.012, 1.6, 0.32), (x, 1.15, sz * 0.18 - 0.08))
    _lamp(mb, (0.0, 2.38, 0.5), (0, 0, 1), 0.02, "glow_green" if v == 0 else None, off="lens_green")
    panel_decal(mb, "st_shower", 0.30, 0.12, (-0.5, 2.38, 0.501))
    return mb, [], []


def b_gowning_bench(mats, v):
    """The gowning wall: a slatted step-over bench, a rail of hooks with clean-room suits and hoods hung, boot covers and
    goggles on the shelf above, a glove dispenser."""
    mb = MultiMatMeshBuilder("anr_gowning_bench", mats)
    W, D, H = 2.2, 0.7, 2.1
    zb = -D / 2
    for x in (-0.95, 0.0, 0.95):
        mb.add_box("steel", (0.05, 0.45, 0.40), (x, 0.225, zb + 0.45))
    for k in range(5):
        mb.add_box("ceramic_white", (2.1, 0.03, 0.06), (0, 0.46, zb + 0.29 + k * 0.08))
    mb.add_box("steel", (2.1, 0.03, 0.03), (0, 1.62, zb + 0.06))
    mb.add_box("ceramic_white", (2.1, 0.03, 0.28), (0, 1.95, zb + 0.14))
    for x in (-0.95, 0.95):
        profile_x(mb, "steel", [(zb, 1.80), (zb + 0.03, 1.80), (zb + 0.28, 1.935), (zb, 1.935)], x - 0.006, x + 0.006)
    # suits: hung shells made of rounded slabs, sleeves as tubes, hoods on top
    for i, x in enumerate((-0.75, -0.25, 0.25, 0.75)):
        if v == 1 and i == 2:
            continue
        mb.add_box("steel", (0.012, 0.08, 0.06), (x, 1.62, zb + 0.09))
        rbox(mb, "tyvek", (0.42, 0.75, 0.10), 0.05, center=(x, 1.20, zb + 0.13))
        rbox(mb, "tyvek", (0.36, 0.45, 0.09), 0.05, center=(x, 0.74, zb + 0.13))
        for sx in (-1, 1):
            cable(mb, "tyvek", [(x + sx * 0.18, 1.50, zb + 0.13), (x + sx * 0.23, 1.20, zb + 0.15), (x + sx * 0.22, 0.95, zb + 0.16)], 0.045, sub=3)
        mb.add_sphere("tyvek", 0.11, center=(x, 1.58, zb + 0.14), scale_xyz=(1.0, 0.9, 0.7), n_seg=14, n_rings=7)
        mb.add_box("steel", (0.01, 0.6, 0.004), (x, 1.15, zb + 0.181))
    # on the shelf: goggles and boot covers
    for k in range(4):
        x = -0.8 + k * 0.5
        mb.add_torus("plastic_dark", 0.05, 0.012, n_maj=14, n_min=5, axis="z", offset=(x - 0.05, 2.0, zb + 0.16))
        mb.add_torus("plastic_dark", 0.05, 0.012, n_maj=14, n_min=5, axis="z", offset=(x + 0.05, 2.0, zb + 0.16))
        rbox(mb, "tyvek", (0.18, 0.06, 0.12), 0.025, center=(x + 0.2, 2.0, zb + 0.15))
    rbox(mb, "alloy_white", (0.26, 0.34, 0.12), 0.02, center=(1.0, 1.15, zb + 0.06))
    mb.add_box("plastic_dark", (0.18, 0.02, 0.06), (1.0, 1.0, zb + 0.11))
    return mb, [], []


def b_grow_tank(mats, v):
    """A photonic-opal grow tank: a steel base with its pump and lamp ring, a tall glass cylinder of growth fluid round a
    seeded rack of opal crystals, a lid of feed lines. v0 growing (fluid, crystals glowing faintly); v1 cracked (the glass
    broken out at the front, the fluid gone, the crystals dull, shards on the floor)."""
    mb = MultiMatMeshBuilder("anr_grow_tank", mats)
    R = 0.45
    lathe_along(mb, "alloy_white", [(0.0, 0.0), (0.56, 0.0), (0.58, 0.05), (0.56, 0.40), (0.50, 0.46), (0.0, 0.46)], (0, 0, 0), (0, 1, 0), n=32)
    mb.add_torus("dark_steel", R + 0.02, 0.025, n_maj=32, n_min=6, axis="y", offset=(0, 0.48, 0))
    louvre(mb, "dark_steel", "panel_grey", 0.30, 0.16, (0.0, 0.22, 0.56), n=5)
    # glass
    if v == 0:
        mb.add_lathe("tank_glass", [(R, 0.48), (R, 2.12)], n_seg=40)
        mb.add_lathe("tank_glass", [(R - 0.01, 2.12), (R - 0.01, 0.48)], n_seg=40)
        mb.add_lathe("tank_fluid", [(0.0, 0.50), (R - 0.015, 0.50), (R - 0.015, 1.96), (0.0, 1.96)], n_seg=40)
    else:
        # the front broken out (theta 0 faces +z): a jagged stub left at the foot and a tongue hanging from the lid
        mb.add_lathe("tank_glass", [(R, 0.48), (R, 2.12)], n_seg=34, theta0=1.3, theta1=TAU - 0.5)
        for k in range(6):
            t0 = -0.5 + k * 0.3
            mb.add_lathe("tank_glass", [(R, 0.48), (R, 0.62 + 0.09 * ((k * 7) % 3))], n_seg=2, theta0=t0, theta1=t0 + 0.3)
            mb.add_lathe("tank_glass", [(R, 2.12 - 0.08 - 0.12 * ((k * 5) % 3)), (R, 2.12)], n_seg=2, theta0=t0, theta1=t0 + 0.3)
        rng = np.random.default_rng(3)
        for k in range(18):
            a = rng.uniform(-0.4, 1.2)
            d = rng.uniform(0.50, 0.57)
            mb.add_box("tank_glass", (0.08, 0.006, 0.05), (d * math.sin(a), 0.004, d * math.cos(a)), rot=rot_y(rng.uniform(0, PI)))
    # rack and crystals
    mb.add_cylinder("steel", 0.02, 0.02, 1.5, n_seg=10, center=(0, 1.23, 0))
    for k in range(4):
        y = 0.75 + k * 0.32
        mb.add_torus("steel", 0.25, 0.01, n_maj=20, n_min=5, axis="y", offset=(0, y, 0))
        for j in range(6):
            a = TAU * j / 6 + k * 0.4
            p = (0.25 * math.cos(a), y, 0.25 * math.sin(a))
            mb.add_crystal_prism("opal" if v == 0 else "opal_dull", p, (math.cos(a) * 0.3, 1.0, math.sin(a) * 0.3), 0.035, 0.12 + 0.03 * ((j + k) % 3), n_sides=6)
    # lid with feed lines
    lathe_along(mb, "alloy_white", [(0.0, 0.0), (0.50, 0.0), (0.50, 0.06), (0.30, 0.12), (0.0, 0.14)], (0, 2.12, 0), (0, 1, 0), n=32)
    for k in range(3):
        a = TAU * k / 3
        cable(mb, "rubber", [(0.15 * math.cos(a), 2.26, 0.15 * math.sin(a)), (0.30 * math.cos(a), 2.36, 0.30 * math.sin(a)), (0.50 * math.cos(a), 2.30, 0.50 * math.sin(a)),
                             (0.54 * math.cos(a), 2.0, 0.54 * math.sin(a))], 0.014)
    lights = [{"pos": [0.0, 1.3, 0.0], "color": [0.7, 0.8, 1.0], "energy": 0.25, "range": 1.8}] if v == 0 else []
    return mb, [], lights


def b_cutting_bench(mats, v):
    """A lens-cutting bench: a granite bed on a steel frame, ways and a gantry carrying the cutting head, the lens jig
    (a lens clamped in it, v0), a fume hood with its duct, a control pad."""
    mb = MultiMatMeshBuilder("anr_cutting_bench", mats)
    W, D, H = 1.8, 0.9, 1.6
    zb = -D / 2
    for x in (-0.8, 0.8):
        for z in (zb + 0.08, zb + 0.78):
            mb.add_box("dark_steel", (0.06, 0.78, 0.06), (x, 0.39, z))
    mb.add_box("dark_steel", (1.66, 0.05, 0.05), (0, 0.15, zb + 0.43))
    rbox(mb, "granite", (1.7, 0.14, 0.80), 0.01, center=(0, 0.85, zb + 0.43))
    for z in (zb + 0.18, zb + 0.68):
        mb.add_box("steel", (1.5, 0.03, 0.04), (0, 0.935, z))
    gx = 0.15
    for z in (zb + 0.18, zb + 0.68):
        mb.add_box("alloy_white", (0.12, 0.35, 0.06), (gx, 1.12, z))
    mb.add_box("alloy_white", (0.12, 0.08, 0.60), (gx, 1.32, zb + 0.43))
    rbox(mb, "dark_steel", (0.10, 0.20, 0.10), 0.01, center=(gx, 1.20, zb + 0.43))
    lathe_along(mb, "steel", [(0.0, 0.0), (0.03, 0.0), (0.02, 0.05), (0.008, 0.07), (0.0, 0.075)], (gx, 1.10, zb + 0.43), (0, -1, 0), n=12)
    # jig
    jx = gx
    mb.add_cylinder("steel", 0.10, 0.10, 0.04, n_seg=24, center=(jx, 0.94, zb + 0.43))
    for k in range(3):
        a = TAU * k / 3
        mb.add_box("dark_steel", (0.03, 0.03, 0.05), (jx + 0.085 * math.cos(a), 0.975, zb + 0.43 + 0.085 * math.sin(a)), rot=rot_y(-a))
    if v == 0:
        lathe_along(mb, "opal", [(0.0, 0.0), (0.07, 0.0), (0.075, 0.008), (0.06, 0.02), (0.0, 0.026)], (jx, 0.96, zb + 0.43), (0, 1, 0), n=24)
    # hood and duct
    import manifold3d as m3d
    hood = rbox_solid(1.3, 0.24, 0.45, 0.03, 6) - m3d.Manifold.cube([1.24, 0.24, 0.39], True).translate([0, -0.03, 0])
    mb.add_manifold("alloy_white", hood, offset=(0, 1.48, zb + 0.25))
    for x in (-0.55, 0.55):
        profile_x(mb, "dark_steel", [(zb, 1.30), (zb + 0.03, 1.30), (zb + 0.40, 1.355), (zb + 0.40, 1.37), (zb, 1.37)], x - 0.012, x + 0.012)
    cable(mb, "steel", [(0.35, 1.56, zb + 0.22), (0.38, 1.58, zb + 0.14), (0.40, 1.60, zb + 0.07)], 0.045, sub=3, n=14)
    # control pad on the right leg
    rbox(mb, "alloy_white", (0.18, 0.24, 0.06), 0.01, center=(0.78, 1.05, zb + 0.84))
    for k in range(3):
        _lamp(mb, (0.74 + k * 0.04, 1.12, zb + 0.87), (0, 0, 1), 0.008, None, off=["lens_green", "lens_amber", "lens_red"][k])
    mb.add_cylinder("lens_red", 0.025, 0.025, 0.02, n_seg=14, axis="z", center=(0.78, 1.0, zb + 0.875))
    return mb, [], []


def b_prism_stand(mats, v):
    """A beam trap's prism stand: a weighted base, a column, a gimbal of two rings holding a triangular prism, a sight
    tube aimed down the hall."""
    mb = MultiMatMeshBuilder("anr_prism_stand", mats)
    lathe_along(mb, "dark_steel", [(0.0, 0.0), (0.26, 0.0), (0.26, 0.05), (0.18, 0.09), (0.06, 0.12), (0.0, 0.12)], (0, 0, 0), (0, 1, 0), n=28)
    lathe_along(mb, "alloy_white", [(0.0, 0.0), (0.045, 0.0), (0.04, 0.6), (0.055, 0.66), (0.0, 0.66)], (0, 0.12, 0), (0, 1, 0), n=16)
    c = (0.0, 1.0, 0.0)
    mb.add_torus("alloy_white", 0.20, 0.014, n_maj=30, n_min=6, axis="z", offset=c)
    mb.add_torus("steel", 0.16, 0.011, n_maj=28, n_min=6, axis="x", offset=c)
    for sx in (-1, 1):
        mb.add_cylinder("steel", 0.016, 0.016, 0.05, n_seg=8, axis="x", center=(sx * 0.18, 1.0, 0.0))
    mb.add_box("alloy_white", (0.04, 0.22, 0.04), (0.0, 0.85, 0.0))
    mb.add_lathe("opal", [(0.0, 0.92), (0.11, 0.92), (0.11, 1.08), (0.0, 1.08)], n_seg=3, smooth_radial=False, theta0=0.3, theta1=0.3 + TAU)
    for y in (0.915, 1.085):
        mb.add_lathe("steel", [(0.0, y - 0.006), (0.125, y - 0.006), (0.125, y + 0.006), (0.0, y + 0.006)], n_seg=3, smooth_radial=False, theta0=0.3, theta1=0.3 + TAU)
    # the sight tube on a side arm, level with the prism, aimed down the hall (+z)
    mb.add_box("alloy_white", (0.16, 0.025, 0.03), (0.0, 1.235, 0.0))
    mb.add_box("alloy_white", (0.025, 0.06, 0.03), (0.0, 1.21, 0.0))
    lathe_along(mb, "dark_steel", [(0.0, 0.0), (0.028, 0.0), (0.028, 0.20), (0.034, 0.21), (0.034, 0.24), (0.0, 0.24)], (0.0, 1.27, -0.12), (0, 0, 1), n=14)
    mb.add_cylinder("lens_red", 0.022, 0.022, 0.004, n_seg=14, axis="z", center=(0.0, 1.27, 0.121))
    return mb, [], []


# ==============================================================================
# The Tethered Storm and the Long Minute
# ==============================================================================
def _rocket(mb, p, d, L=0.62):
    dv = np.asarray(d, np.float32) / np.linalg.norm(d)
    lathe_along(mb, "olive_paint", [(0.0, 0.0), (0.045, 0.0), (0.045, L * 0.70)], p, d, n=16)
    q = np.asarray(p) + dv * L * 0.70
    lathe_along(mb, "hazard", [(0.045, 0.0), (0.045, 0.05)], tuple(q), d, n=16)
    lathe_along(mb, "alloy_white", [(0.045, 0.05), (0.04, 0.12), (0.022, 0.20), (0.0, L * 0.30 + 0.0)], tuple(q), d, n=16)
    side = np.cross(dv, np.array([0, 1, 0], np.float32))
    if np.linalg.norm(side) < 1e-3:
        side = np.array([1, 0, 0], np.float32)
    side /= np.linalg.norm(side)
    up = np.cross(side, dv)
    for k in range(4):
        a = TAU * k / 4 + PI / 4
        o = (side * math.cos(a) + up * math.sin(a))
        c = np.asarray(p) + dv * 0.06 + o * 0.075
        R = np.column_stack([o, dv, np.cross(o, dv)]).astype(np.float32)
        mb.add_box("dark_steel", (0.06, 0.11, 0.004), tuple(c), rot=R)
    lathe_along(mb, "dark_steel", [(0.0, 0.0), (0.035, 0.0), (0.03, -0.03), (0.0, -0.03)], p, d, n=12)


def b_rocket_rack(mats, v):
    """The lightning hall's rocket rack: a frame of three tiers of cradles, wire-trailing rockets laid in them nose out
    (v0 eight; v1 five left), a reel of trailing wire, the code plate."""
    mb = MultiMatMeshBuilder("anr_rocket_rack", mats)
    W, D, H = 2.0, 0.6, 2.1
    zb = -D / 2
    for x in (-0.95, 0.95):
        for z in (zb + 0.04, zb + 0.56):
            mb.add_box("olive_paint", (0.05, H - 0.04, 0.05), (x, (H - 0.04) / 2, z))
    full = [(t, k) for t in range(3) for k in range(4)][:8] if v == 0 else [(0, 0), (0, 1), (1, 0), (1, 3), (2, 2)]
    for t in range(3):
        y = 0.45 + t * 0.55
        for z in (zb + 0.14, zb + 0.46):
            mb.add_box("olive_paint", (1.92, 0.04, 0.04), (0, y - 0.07, z))
        for k in range(4):
            x = -0.66 + k * 0.44
            for z in (zb + 0.14, zb + 0.46):
                profile_x(mb, "rubber", [(z - 0.05, y - 0.05), (z + 0.05, y - 0.05), (z + 0.05, y), (z + 0.03, y - 0.03), (z - 0.03, y - 0.03), (z - 0.05, y)], x - 0.04, x + 0.04)
            if (t, k) in full and t * 4 + k < 12:
                _rocket(mb, (x, y + 0.02, zb + 0.0 + 0.03), (0, 0, 1), L=0.56)
    # wire reels
    for k, x in enumerate((-0.5, 0.5)):
        mb.add_cylinder("copper", 0.10, 0.10, 0.12, n_seg=24, axis="z", center=(x, 0.12, zb + 0.30))
        for zz in (zb + 0.24, zb + 0.36):
            mb.add_cylinder("dark_steel", 0.13, 0.13, 0.01, n_seg=24, axis="z", center=(x, 0.13, zz))
    mb.add_box("olive_paint", (1.92, 0.04, 0.52), (0, 0.02, zb + 0.30))
    mb.add_box("olive_paint", (1.0, 0.14, 0.012), (0, 2.0, zb + 0.565))
    panel_decal(mb, "st_rocket", 0.36, 0.12, (0, 2.0, zb + 0.572))
    return mb, [], []


def b_capacitor_bank(mats, v):
    """The capacitor vault's bank: six tall cells in a caged frame on ceramic insulators, copper bus bars across their
    terminals, a charge meter (lit on v0), the HV plate; v1 one cell out, lying across the foot of the frame."""
    mb = MultiMatMeshBuilder("anr_capacitor_bank", mats)
    W, D, H = 1.6, 0.9, 2.4
    zb = -D / 2
    mb.add_box("dark_steel", (1.56, 0.08, 0.80), (0, 0.04, zb + 0.42))
    for x in (-0.76, 0.76):
        for z in (zb + 0.04, zb + 0.80):
            mb.add_box("dark_steel", (0.05, 2.2, 0.05), (x, 1.1, z))
    mb.add_box("dark_steel", (1.56, 0.06, 0.80), (0, 2.18, zb + 0.42))
    for i in range(3):
        for j in range(2):
            if v == 1 and (i, j) == (1, 1):
                continue
            x, z = -0.48 + i * 0.48, zb + 0.24 + j * 0.36
            for k in range(3):
                mb.add_cylinder("ceramic_white", 0.07 - k * 0.012, 0.07 - k * 0.012, 0.04, n_seg=16, center=(x, 0.10 + k * 0.045, z))
            lathe_along(mb, "olive_paint", [(0.0, 0.0), (0.16, 0.0), (0.165, 0.02), (0.165, 1.48), (0.15, 1.52), (0.0, 1.52)], (x, 0.22, z), (0, 1, 0), n=28)
            lathe_along(mb, "ceramic_white", [(0.0, 0.0), (0.05, 0.0), (0.04, 0.05), (0.05, 0.07), (0.035, 0.12), (0.0, 0.12)], (x, 1.74, z), (0, 1, 0), n=14)
            mb.add_cylinder("copper", 0.02, 0.02, 0.06, n_seg=10, center=(x, 1.89, z))
    for j in range(2):
        z = zb + 0.24 + j * 0.36
        mb.add_box("copper", (1.14, 0.03, 0.06), (0, 1.93, z))
    mb.add_box("copper", (0.06, 0.03, 0.42), (0.62, 1.93, zb + 0.42))
    cable(mb, "cable_bundle", [(0.62, 1.95, zb + 0.42), (0.70, 2.10, zb + 0.20), (0.70, 2.30, zb + 0.06)], 0.04)
    # cage mesh on the front: bars
    for k in range(13):
        x = -0.72 + k * 0.12
        mb.add_tube_between("steel", (x, 0.2, zb + 0.83), (x, 2.12, zb + 0.83), 0.005, 0.005, n_seg=5)
    for y in (0.2, 1.16, 2.12):
        mb.add_box("dark_steel", (1.5, 0.03, 0.03), (0, y, zb + 0.83))
    # meter
    rbox(mb, "alloy_white", (0.40, 0.20, 0.06), 0.01, center=(-0.40, 2.30, zb + 0.06))
    for k in range(8):
        lit = v == 0 and k < 7
        mb.add_box("glow_cyan" if lit else "glass_dark", (0.03, 0.08, 0.01), (-0.55 + k * 0.042, 2.30, zb + 0.092))
    mb.add_box("dark_steel", (0.06, 0.20, 0.06), (-0.40, 2.16, zb + 0.06))
    panel_decal(mb, "st_cap", 0.32, 0.13, (0.40, 2.30, zb + 0.032))
    mb.add_box("alloy_white", (0.34, 0.15, 0.03), (0.40, 2.30, zb + 0.015))
    if v == 1:
        # the dead cell's slot: its insulator stack cracked, the bus bar cut and hanging, scorch on the base
        x, z = 0.0, zb + 0.60
        mb.add_cylinder("ceramic_white", 0.07, 0.07, 0.04, n_seg=16, center=(x, 0.10, z))
        mb.add_box("ceramic_white", (0.05, 0.03, 0.04), (x + 0.05, 0.095, z + 0.06), rot=rot_y(0.6) @ rot_z(0.3))
        mb.add_box("copper", (0.03, 0.42, 0.06), (x + 0.16, 1.72, z), rot=rot_z(0.25))
        mb.add_rock_boulder("char", (0.22, 0.008, 0.18), 0.08, cx=x, cz=z, seed=12, n_seg=12, n_rings=3)
    lights = [{"pos": [-0.4, 2.2, zb + 0.4], "color": [0.5, 0.9, 1.0], "energy": 0.25, "range": 1.6}] if v == 0 else []
    return mb, [], lights


def b_clock_rack(mats, v):
    """The clock room's rack: a caesium beam tube in its magnetic shields on a cradle (v0) or the cradle empty (v1), the
    readout still counting, coax runs, the bay lined in lead."""
    mb = MultiMatMeshBuilder("anr_clock_rack", mats)
    W, D, H = 1.2, 0.8, 2.0
    zb = -D / 2
    import manifold3d as m3d
    body = rbox_solid(1.16, 1.96, 0.72, 0.03, 8) - m3d.Manifold.cube([1.04, 0.76, 0.70], True).translate([0.0, 0.02, 0.06])
    mb.add_manifold("alloy_white", body, sharp_angle=40.0, offset=(0, 0.98, zb + 0.36))
    mb.add_box("plastic_dark", (1.0, 0.70, 0.01), (0, 1.0, zb + 0.06))
    # the bay's lining in front of the dark back
    for y in (0.64, 1.36):
        mb.add_box("lead", (1.02, 0.03, 0.66), (0, y, zb + 0.40))
    for sx in (-1, 1):
        mb.add_box("lead", (0.03, 0.75, 0.66), (sx * 0.51, 1.0, zb + 0.40))
    # cradle
    for x in (-0.30, 0.30):
        profile_x(mb, "dark_steel", [(zb + 0.25, 0.66), (zb + 0.55, 0.66), (zb + 0.55, 0.82), (zb + 0.50, 0.82), (zb + 0.45, 0.76), (zb + 0.35, 0.76), (zb + 0.30, 0.82), (zb + 0.25, 0.82)], x - 0.02, x + 0.02)
    if v == 0:
        mb.add_cylinder("tank_glass", 0.09, 0.09, 0.82, n_seg=24, axis="x", center=(0, 0.88, zb + 0.40))
        for x in (-0.28, -0.10, 0.10, 0.28):
            mb.add_cylinder("steel", 0.10, 0.10, 0.08, n_seg=24, axis="x", center=(x, 0.88, zb + 0.40))
        mb.add_cylinder("copper", 0.03, 0.03, 0.6, n_seg=10, axis="x", center=(0, 0.88, zb + 0.40))
        for sx in (-1, 1):
            lathe_along(mb, "steel", [(0.0, 0.0), (0.06, 0.0), (0.06, 0.05), (0.03, 0.07), (0.0, 0.07)], (sx * 0.41, 0.88, zb + 0.40), (sx, 0, 0), n=16)
            cable(mb, "rubber", [(sx * 0.48, 0.88, zb + 0.40), (sx * 0.47, 1.05, zb + 0.30), (sx * 0.45, 1.30, zb + 0.12)], 0.010)
    # readout above and the door
    mb.add_box("dark_steel", (0.80, 0.22, 0.02), (0, 1.62, zb + 0.73))
    panel_decal(mb, "clock_readout", 0.74, 0.18, (0, 1.62, zb + 0.741))
    panel_decal(mb, "st_clock", 0.26, 0.10, (0, 1.85, zb + 0.721))
    return mb, [], []


def b_hand_winch(mats, v):
    """The Order's hand winch at the leat: a timber frame on sill beams, an iron drum on its shaft with the rope wound
    and paid out, a ratchet wheel and pawl, two crank handles; brass-capped bearings."""
    mb = MultiMatMeshBuilder("anr_hand_winch", mats)
    for z in (-0.7, 0.7):
        mb.add_box("wood", (2.1, 0.16, 0.18), (0, 0.08, z))
    for x in (-0.9, 0.9):
        mb.add_box("wood", (0.18, 0.16, 1.6), (x, 0.24, 0))
    for z in (-0.55, 0.55):
        for x in (-0.25, 0.25):
            mb.add_tube_between("wood", (x * 2.6, 0.32, z), (0.0, 0.95, z), 0.07, 0.065, n_seg=8)
        mb.add_bearing_pillow_block("brass", bore_r=0.05, width=0.18, center_h=0.08, thickness=0.08, axis="z", center=(0.0, 0.90, z))
    mb.add_cylinder("iron_pitted", 0.05, 0.05, 1.5, n_seg=14, axis="z", center=(0.0, 0.98, 0))
    mb.add_cylinder("iron_pitted", 0.22, 0.22, 0.80, n_seg=28, axis="z", center=(0.0, 0.98, 0))
    for zz in (-0.42, 0.42):
        mb.add_cylinder("iron_pitted", 0.32, 0.32, 0.04, n_seg=28, axis="z", center=(0.0, 0.98, zz))
    for layer in range(2):
        for k in range(15):
            z = -0.37 + k * 0.053
            mb.add_torus("rope", 0.245 + layer * 0.05, 0.025, n_maj=28, n_min=6, axis="z", offset=(0.0, 0.98, z))
    cable(mb, "rope", [(0.0, 1.27, 0.2), (0.45, 1.05, 0.25), (0.85, 0.4, 0.30), (1.05, 0.05, 0.35)], 0.025)
    mb.add_ratchet_wheel("iron_pitted", n_teeth=16, outer_r=0.26, inner_r=0.21, thickness=0.04, bore_r=0.05, axis="z", center=(0.0, 0.98, -0.62))
    mb.add_box("iron_pitted", (0.04, 0.24, 0.03), (0.22, 1.20, -0.62), rot=rot_z(0.6))
    for z, s in ((-0.75, -1), (0.75, 1)):
        cable(mb, "iron_pitted", [(0.0, 0.98, z), (0.0, 0.98 - 0.0, z + s * 0.02), (0.0, 0.62, z + s * 0.02), (0.0, 0.62, z + s * 0.12)], 0.02, sub=2)
        lathe_along(mb, "wood", [(0.0, 0.0), (0.025, 0.0), (0.028, 0.06), (0.025, 0.14), (0.0, 0.14)], (0.0, 0.62, z + s * 0.10), (0, 0, s), n=10)
    return mb, [], []


# ==============================================================================
# The remains, crushed and scorched (extending dv_remains)
# ==============================================================================
def remains_variant(mb, v):
    """Turn the built remains (v0 geometry) into v1 crushed (a slab across the chest, the ribs flattened under it) or v2
    scorched (everything blackened by the strike, a fused buckle)."""
    if v == 1:
        mb.add_box("concrete", (0.9, 0.14, 0.7), (-0.18, 0.07, 0.02), rot=rot_y(0.35) @ rot_z(0.08))
        mb.add_rock_boulder("concrete", (0.12, 0.06, 0.10), 0.0, cx=0.35, cz=-0.32, seed=9, n_seg=8, n_rings=4)
        mb.add_rock_boulder("concrete", (0.09, 0.05, 0.08), 0.0, cx=-0.75, cz=0.30, seed=10, n_seg=8, n_rings=4)
        mb.add_box("rust", (0.012, 0.012, 0.40), (0.15, 0.15, 0.10), rot=rot_x(0.3))
    elif v == 2:
        retag(mb, {"bone": "bone_burnt", "canvas_faded": "char", "leather": "char", "wood": "char", "rag_white": "char", "rag_red": "char"})
        mb.add_rock_boulder("ash", (0.55, 0.012, 0.32), 0.0, cx=0.0, cz=0.0, seed=21, n_seg=14, n_rings=4)


def retag(mb, mapping):
    """Move every chunk drawn in one material to another (a strike's scorch over the whole piece), keeping indices."""
    for old, new in mapping.items():
        ko, kn = "mat_" + old, "mat_" + new
        if ko not in mb._pos:
            continue
        run = 0
        for P, N, U, I in zip(mb._pos[ko], mb._nrm[ko], mb._uv[ko], mb._idx[ko]):
            base = mb._vcount.get(kn, 0)
            mb._pos.setdefault(kn, []).append(P)
            mb._nrm.setdefault(kn, []).append(N)
            mb._uv.setdefault(kn, []).append(U)
            mb._idx.setdefault(kn, []).append(I - run + base)
            mb._vcount[kn] = base + len(P)
            run += len(P)
        for d in (mb._pos, mb._nrm, mb._uv, mb._idx, mb._vcount):
            del d[ko]

# key: (builder, variants, dims, anchor)
MORE_PIECES = {
    "anr_fan_panel": (b_fan_panel, 1, (1.5, 0.6, 2.2), "wall"),
    "anr_pump_set": (b_pump_set, 1, (2.4, 1.2, 1.6), "floor"),
    "anr_valve_manifold": (b_valve_manifold, 1, (2.0, 0.45, 2.0), "wall"),
    "dv_wreck_cart": (b_wreck_cart, 1, (3.4, 2.4, 1.5), "floor"),
    "dv_beast_bones": (b_beast_bones, 1, (2.6, 1.4, 0.7), "floor"),
    "anr_tracking_desk": (b_tracking_desk, 2, (2.6, 1.6, 1.4), "floor"),
    "anr_ceiling_fall": (b_ceiling_fall, 1, (2.4, 1.8, 0.7), "floor"),
    "dv_cordon_seal": (b_cordon_seal, 1, (0.6, 0.6, 1.5), "floor"),
    "dv_cordon_rope": (b_cordon_rope, 1, (4.0, 0.2, 1.0), "floor"),
    "dv_lectern": (b_lectern, 1, (0.7, 0.6, 1.25), "floor"),
    "dv_brazier": (b_brazier, 2, (0.8, 0.8, 1.1), "floor"),
    "dv_bedroll": (b_bedroll, 1, (0.9, 0.4, 0.32), "floor"),
    "dv_watch_shelter": (b_watch_shelter, 1, (2.6, 2.0, 2.4), "floor"),
    "anr_air_shower": (b_air_shower, 2, (1.8, 1.0, 2.5), "floor"),
    "anr_gowning_bench": (b_gowning_bench, 2, (2.2, 0.7, 2.1), "wall"),
    "anr_grow_tank": (b_grow_tank, 2, (1.2, 1.2, 2.4), "floor"),
    "anr_cutting_bench": (b_cutting_bench, 2, (1.8, 0.9, 1.6), "wall"),
    "anr_prism_stand": (b_prism_stand, 1, (0.6, 0.6, 1.3), "floor"),
    "anr_rocket_rack": (b_rocket_rack, 2, (2.0, 0.6, 2.1), "wall"),
    "anr_capacitor_bank": (b_capacitor_bank, 2, (1.6, 0.9, 2.4), "wall"),
    "anr_clock_rack": (b_clock_rack, 2, (1.2, 0.8, 2.0), "wall"),
    "anr_hand_winch": (b_hand_winch, 1, (2.2, 2.2, 1.3), "floor"),
}
