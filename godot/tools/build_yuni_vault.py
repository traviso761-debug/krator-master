#!/usr/bin/env python3
"""
godot/tools/build_yuni_vault.py -- the `yuni-vault` native building pack: the Grand Vault under Yuni's butte as a proper
underground structure (openworld/PLAN-YUNI-CITY.md section 2; LORE.md 6.11, 6.15 and the Grand Vault entry).

Levels (depths under the throat; godot/data/yuni/vault_layout.json stacks the pieces):
  V0  yv_gatehouse          the guard hall inside the 16 m door: gate guns, Stalker cradles, the Geomancers' checkpoint,
                            the Order's register
  V1  yv_antechamber        the round antechamber and its six doors: the plant door and the lift door opened, four
                            still sealed (round Ancient leaves nobody has moved)
  V2  yv_turbine_hall       three Ancient geothermal turbines (one stopped and stripped for parts), the crane, gauges
      yv_control_gallery    the Geomancers' control desk: dead Ancient screen banks with brass gauges bolted beside them
      yv_exchanger_hall     the heat exchangers and their pipe runs and valve wheels
      yv_cable_gallery      the cable gallery that carries the town's power up (straight, bend, junction room)
  V3  yv_bore_hall          the bore heads: well casings, manifolds, steam vents, the old pumps
      yv_archive            the Order's archive of the Vault: logs, the tally wall of the output
  V4  yv_sealed_floor       the descending hall to the Lowest Door, never opened: frost on one side, cracks from the
                            door, the monks' wards, Geomancer strain gauges, a brazier never let go out
  up  yv_lift_foot          the foot of the 420 m shaft: the dead Ancient lift car, the Yuni counterweight cage
      yv_shaft_landing      a shaft section with its landing (every 30 m)
      yv_ramp               a segment of the spiral service ramp, every third Ancient fitting still lit
      yv_ramp_cache         the Rangers' supply cache halfway up
      yv_summit_head        the head house under the Starfish's apron: winding drum, the blast door rusted half open

Run:  python godot/tools/build_yuni_vault.py [--dry]
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _yuni_city_common import (  # noqa: E402
    PI, Opening, chamber, cp, disc_z, io_rec, part_x, part_z, pipe_run, relief_text, ring_z, rot_x, rot_y, rot_z,
    round_vault_door, sconce, stencil_band, walls,
)

PACK = "yuni-vault"
SRC = "section 2 (the Vault); LORE.md 6.11 (six sealed doors), 6.15 (only the Order and the Geomancers enter)"
R_ALL = ("*",)


def vp(key, name, venue="civic", family="vault", types=("vault",), wealth=0.6, io=None):
    return cp(key, venue, name, family, types, wealth, SRC, io=io, roles=R_ALL)


# ----------------------------------------------------------------------------------------------------------------------
# shared furniture of the Vault
# ----------------------------------------------------------------------------------------------------------------------
def gate_gun(p, x, z, ry=0.0):
    """A salvaged Stalker pneumatic harpoon gun on a Yuni pedestal (LORE 6.11, the gate guns)."""
    y = p.y0
    with p.fitting("gate gun"):
        p.cyl("ashlar", x, y, z, 0.55, 1.0, r_top=0.45, n=12)
        p.cyl("iron", x, y + 1.0, z, 0.3, 0.25, n=12)
        R = rot_y(ry)
        for s in (-1, 1):
            c = (x + R[0, 0] * s * 0.22, y + 1.55, z + R[2, 0] * s * 0.22)
            p.mb.add_cylinder("awhite", 0.11, 0.09, 1.9, n_seg=12, center=c, rot=R @ rot_x(PI / 2))
        p.box("ametal", (x, y + 1.42, z), (0.6, 0.3, 0.7), ry=ry)
        p.box("brass", (x, y + 1.62, z), (0.18, 0.1, 0.5), ry=ry, collide=False)
        p.tube("cable", (x, y + 1.25, z), (x - 0.4, y + 0.1, z - 0.3), 0.03)


def stalker_cradle(p, x, z, ry=0.0):
    """The tame Stalkers' charging cradle: a back frame on Vault power with clamp arms and a contact plate."""
    y = p.y0
    with p.fitting("stalker cradle"):
        p.box("deck", (x, y + 0.06, z), (2.2, 0.12, 2.2), ry=ry)
        bx, bz = x - math.sin(ry) * 0.95, z - math.cos(ry) * 0.95
        p.box("painted", (bx, y + 1.6, bz), (1.8, 3.2, 0.25), ry=ry)
        for s in (-1, 1):
            ax, az = bx + math.cos(ry) * s * 0.7, bz - math.sin(ry) * s * 0.7
            p.box("dsteel", (ax + math.sin(ry) * 0.35, y + 2.1, az + math.cos(ry) * 0.35), (0.12, 0.12, 0.7), ry=ry,
                  collide=False)
        p.box("brass", (x, y + 0.13, z), (0.8, 0.02, 0.8), ry=ry, collide=False)
        p.box("hazard", (bx + math.sin(ry) * 0.14, y + 3.0, bz + math.cos(ry) * 0.14), (1.6, 0.2, 0.02), ry=ry,
              collide=False)
        p.tube("cable", (bx, y + 0.2, bz), (bx, y + 3.4, bz - math.cos(ry) * 0.2), 0.05)


def gauge_board(p, x, y, z, w=2.4, h=1.4, face="+z", n=6):
    """A Yuni brass gauge board: a mahogany backboard, round brass dials, a pressure-line manifold."""
    nx, nz = {"+z": (0, 1), "-z": (0, -1), "+x": (1, 0), "-x": (-1, 0)}[face]
    ry = math.atan2(nx, nz)
    with p.fitting("gauge board"):
        p.box("mahogany", (x + nx * 0.04, y, z + nz * 0.04), (w, h, 0.08), ry=ry, collide=False)
        for k in range(n):
            u = -w / 2 + (k + 0.5) * w / n
            gx, gz = x + math.cos(ry) * u + nx * 0.1, z - math.sin(ry) * u + nz * 0.1
            p.mb.add_cylinder("brass", 0.17, 0.17, 0.08, n_seg=16, center=(gx, y + 0.25, gz), rot=rot_y(ry) @ rot_x(PI / 2))
            p.mb.add_cylinder("ceramicw", 0.14, 0.14, 0.02, n_seg=16, center=(gx + nx * 0.045, y + 0.25, gz + nz * 0.045),
                              rot=rot_y(ry) @ rot_x(PI / 2))
            p.box("iron", (gx + nx * 0.06, y + 0.27, gz + nz * 0.06), (0.02, 0.11, 0.01), ry=ry, rot=None, collide=False)
            p.tube("copper", (gx + nx * 0.05, y + 0.08, gz + nz * 0.05), (gx + nx * 0.05, y - h / 2 + 0.1, gz + nz * 0.05), 0.012)
        p.box("brass", (x + nx * 0.09, y - h / 2 + 0.12, z + nz * 0.09), (w * 0.95, 0.06, 0.06), ry=ry, collide=False)


def screen_bank(p, x, z, w=3.0, ry=0.0, dead=True):
    """An Ancient console: a sloped white desk with a bank of dead dark screens over it."""
    y = p.y0
    with p.fitting("screen bank"):
        p.box("awhite", (x, y + 0.42, z), (w, 0.84, 0.8), ry=ry)
        p.box("dsteel", (x - math.sin(ry) * 0.05, y + 0.9, z - math.cos(ry) * 0.05), (w * 0.98, 0.12, 0.7),
              rot=rot_y(ry) @ rot_x(-0.25), collide=False)
        bx, bz = x - math.sin(ry) * 0.38, z - math.cos(ry) * 0.38
        p.box("awhite", (bx, y + 1.55, bz), (w, 1.3, 0.16), ry=ry)
        n = max(2, int(w / 0.9))
        for k in range(n):
            u = -w / 2 + (k + 0.5) * w / n
            sx, sz = bx + math.cos(ry) * u + math.sin(ry) * 0.09, bz - math.sin(ry) * u + math.cos(ry) * 0.09
            p.box("plastic", (sx, y + 1.6, sz), (w / n * 0.82, 0.8, 0.02), ry=ry, collide=False)


def ancient_turbine(p, x, z, L=12.0, r=2.4, stripped=False):
    """An Ancient turbine set along x: the casing (two flared halves), the generator drum, bearing plinths; stripped =
    the upper casing off and set down beside it, the rotor's blade rows bare, half its pipework gone."""
    y = p.y0
    with p.fitting("turbine"):
        p.box("concrete", (x, y + 0.6, z), (L + 1.0, 1.2, r * 2 + 0.8))
        cy = y + 1.2 + r
        prof = [(0.0, 0.0), (r * 0.55, 0.0), (r * 0.8, L * 0.12), (r, L * 0.35), (r, L * 0.55), (r * 0.9, L * 0.62),
                (r * 0.62, L * 0.66), (r * 0.62, L), (0.0, L)]
        if not stripped:
            p.mb.add_lathe("awhite", prof, n_seg=28, axis="y", smooth_radial=True, offset=(0, 0, 0),
                           rot=rot_z(-PI / 2), center=(x - L / 2, cy, z)) if False else None
            _lathe_x(p, "awhite", prof, x - L / 2, cy, z, n=28)
            for k in range(5):
                xx = x - L / 2 + L * (0.18 + k * 0.1)
                _lathe_x(p, "ametal", [(0.0, 0.0), (r * 1.02, 0.0), (r * 1.02, 0.12), (0.0, 0.12)], xx, cy, z, n=28)
            p.box("hazard", (x + L * 0.1, cy + r * 0.95, z), (L * 0.25, 0.04, 0.6), collide=False)
        else:
            _lathe_x(p, "ametal", [(0.0, 0.0), (r * 0.5, 0.0), (r * 0.5, L * 0.66), (0.0, L * 0.66)], x - L / 2, cy, z, n=20)
            for k in range(7):
                xx = x - L / 2 + L * (0.1 + k * 0.075)
                rr = r * (0.7 + 0.04 * k)
                for b in range(14):
                    a = b / 14 * 2 * PI
                    p.box("steel", (xx, cy + math.cos(a) * rr * 0.75, z + math.sin(a) * rr * 0.75), (0.05, rr * 0.5, 0.18),
                          rot=rot_x(a) @ rot_y(0.4), collide=False)
            # the lower casing half and the removed upper half set down on timber baulks
            _lathe_x(p, "awhite", prof, x - L / 2, cy, z, n=28, t0=PI * 0.5, t1=PI * 1.5)
            for s in (-1, 1):
                p.box("oak", (x + s * L * 0.25, y + 0.12, z + r * 2 + 1.6), (0.3, 0.24, r * 1.6))
            _lathe_x(p, "awhite", [(q[0] * 0.98, q[1]) for q in prof], x - L / 2, y + 0.24, z + r * 2 + 1.6, n=28,
                     t0=-PI * 0.5, t1=PI * 0.5)
        # the generator drum and the exciter
        p.mb.add_cylinder("painted", r * 0.75, r * 0.75, L * 0.34, n_seg=24, center=(x + L * 0.17 + 0.0, cy, z),
                          rot=rot_z(PI / 2))
        p.mb.add_cylinder("dsteel", r * 0.5, r * 0.5, 1.0, n_seg=20, center=(x + L * 0.38, cy, z), rot=rot_z(PI / 2))
        p._collide_box((x, cy, z), (L, r * 2, r * 2), None)
        # steam inlet risers through the floor
        for s in (-1, 1):
            pipe_run(p, "steel", [(x - L * 0.2, y, z + s * (r + 0.9)), (x - L * 0.2, cy - r * 0.3, z + s * (r + 0.9)),
                                  (x - L * 0.2, cy - r * 0.3, z + s * r * 0.8)], 0.32)


def _lathe_x(p, role, prof, x0, y, z, n=24, t0=0.0, t1=2 * PI):
    """A lathe whose axis runs along +x from x0 (the profile is (r, along))."""
    p.mb.add_lathe(role, list(prof), n_seg=n, axis="x", smooth_radial=True, theta0=t0, theta1=t1, offset=(x0, y, z))


def crane_bridge(p, x0, x1, z0, z1, y):
    """An overhead travelling crane: runway beams on corbels along both long walls, the bridge girder, the crab."""
    with p.fitting("crane"):
        for z in (z0, z1):
            p.box("painted", ((x0 + x1) / 2, y, z), (x1 - x0, 0.5, 0.4), collide=False)
            for k in range(int((x1 - x0) / 6) + 1):
                xx = x0 + k * (x1 - x0) / max(1, int((x1 - x0) / 6))
                p.box("concrete", (xx, y - 0.6, z), (0.5, 0.8, 0.6), collide=False)
        bx = x0 + (x1 - x0) * 0.62
        p.box("hazard", (bx, y + 0.55, (z0 + z1) / 2), (0.7, 0.6, z1 - z0), collide=False)
        p.box("dsteel", (bx, y + 1.0, (z0 + z1) / 2 + 1.0), (1.4, 0.7, 1.6), collide=False)
        p.tube("iron", (bx, y + 0.8, (z0 + z1) / 2 + 1.0), (bx, y - 4.5, (z0 + z1) / 2 + 1.0), 0.03)
        p.box("iron", (bx, y - 4.7, (z0 + z1) / 2 + 1.0), (0.3, 0.4, 0.3), collide=False)


def catwalk(p, x0, x1, z, y, w=1.2):
    with p.fitting("catwalk"):
        p.box("grate", ((x0 + x1) / 2, y, z), (x1 - x0, 0.06, w), collide=True)
        p.balustrade((x0, z + w / 2), (x1, z + w / 2), y + 0.03, role="steel", spacing=0.6)
        for k in range(int((x1 - x0) / 4) + 1):
            xx = x0 + k * (x1 - x0) / max(1, int((x1 - x0) / 4))
            p.box("steel", (xx, (y + p.y0) / 2, z - w / 2 + 0.1), (0.12, y - p.y0, 0.12))


def valve_wheel(p, x, y, z, r=0.35, axis="z"):
    R = rot_x(PI / 2) if axis == "z" else rot_z(PI / 2)
    p.mb.add_torus("iron", r, 0.03, n_maj=16, n_min=6, rot=R, offset=(x, y, z))
    for k in range(3):
        a = k / 3 * PI
        if axis == "z":
            p.box("iron", (x, y, z), (2 * r, 0.04, 0.04), rot=rot_z(a), collide=False)
        else:
            p.box("iron", (x, y, z), (0.04, 0.04, 2 * r), rot=rot_x(a), collide=False)


def frost(p, x, y, z, s=1.0, k=0):
    """A rime crust: flattened white lumps on a wall or floor."""
    for i in range(5):
        a = (k * 7 + i * 2.3)
        p.sphere("limewhite", (x + math.cos(a) * 0.5 * s, y + math.sin(a * 1.3) * 0.35 * s, z), 0.45 * s * (0.6 + 0.1 * i),
                 scale=(1.4, 0.8, 0.25), n=8)


# ----------------------------------------------------------------------------------------------------------------------
# V0 the gatehouse
# ----------------------------------------------------------------------------------------------------------------------
def yv_gatehouse():
    p = vp("yv_gatehouse", "The Vault: gatehouse inside the great door")
    W, D, H = 30.0, 22.0, 13.0
    ix0, iz0, ix1, iz1, top = chamber(p, -W / 2, -D / 2, W / 2, D / 2, H, wall="concrete", floor="deck", sides={
        "front": [Opening(0.0, kind="gate", w=6.0, h=8.0, arch="round", style="banded")],
        "back": [Opening(0.0, kind="door", w=3.2, h=4.2, style="banded")],
    })
    y0 = p.y0
    # the great door's inner frame: squircle swells round the gate (the throat's inside face)
    for k, (w, h) in enumerate(((9.0, 10.2), (11.0, 11.4))):
        for s in (-1, 1):
            p.box("awhite", (s * (w / 2 + 0.4), y0 + h / 2, iz1 - 0.3 - k * 0.15), (0.8, h, 0.6), collide=False)
        p.box("awhite", (0.0, y0 + h + 0.4, iz1 - 0.3 - k * 0.15), (w + 1.6, 0.8, 0.6), collide=False)
    # gate guns either side of the gate, Stalker cradles either side of the inner door
    gate_gun(p, -7.5, iz1 - 4.0, ry=0.0)
    gate_gun(p, 7.5, iz1 - 4.0, ry=0.0)
    stalker_cradle(p, -6.0, iz0 + 2.0, ry=0.0)
    stalker_cradle(p, 6.0, iz0 + 2.0, ry=0.0)
    # the Geomancers' checkpoint: a grilled counter booth on the left; the Order's register desk on the right
    part_x(p, -2.0, ix0, -9.0, 3.4, doors=[(-11.5, dict(kind="door", w=1.0, approach=1.4, inside=1.4))], role="painted")
    part_z(p, -9.0, -2.0, 4.5, 3.4, role="painted")
    p.counter(-9.2, 1.0, 4.0, 0.7, ry=PI / 2, grille=True)
    p.desk(-12.5, 1.5, 1.4, 0.7, ry=PI / 2)
    p.shelves(ix0 + 0.3, -0.5, 2.4, 0.4, 2.2, ry=PI / 2, goods="ledgers")
    p.roof_flat(ix0, -2.0, -9.0, 4.5, y0 + 3.4, t=0.15, parapet=0)
    p.desk(10.0, 2.0, 2.0, 0.8, ry=-PI / 2)
    p.shelves(ix1 - 0.3, 2.0, 3.0, 0.4, 2.2, ry=-PI / 2, goods="ledgers")
    p.bench(11.5, -4.0, 2.4, 0.45, ry=-PI / 2)
    p.bench(-11.5, -6.0, 2.4, 0.45, ry=PI / 2)
    # hazard bands and painted lane to the inner door
    stencil_band(p, -1.6, 1.6, y0 + 4.6, iz0, h=0.3)
    for k in range(10):
        p.box("hazard", (0.0, y0 + 0.005, iz0 + 1.5 + k * 1.8), (3.2, 0.01, 0.25), collide=False)
    relief_text(p, "awhite", "V-0", (-1.2, y0 + 5.4, iz0 + 0.01), ch=0.9, face="+z")
    for x in (-12.0, -4.0, 4.0, 12.0):
        sconce(p, x, y0 + 6.0, iz0, "+z")
        sconce(p, x, y0 + 6.0, iz1, "-z")
    p.room("gatehouse", ix0, iz0, ix1, iz1, y0, top - 0.02, fixtures=4)
    p.room("checkpoint", ix0, -2.0, -9.0, 4.5, y0, y0 + 3.3, fixtures=1)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# V1 the antechamber
# ----------------------------------------------------------------------------------------------------------------------
def yv_antechamber():
    p = vp("yv_antechamber", "The Vault: the round antechamber of six doors")
    R, H = 14.0, 13.0
    p.ground_slab(-R - 0.8, -R - 0.8, R + 0.8, R + 0.8, h=0.3, role="deck")
    y0 = p.y0
    # the tunnel arrives due north (+z); six doors at 30, 90, 150, 210, 270, 330 degrees (between them the tunnel)
    door_angles = [PI / 6 + k * PI / 3 for k in range(6)]
    opened = {1: "plant", 4: "lift"}       # the plant door (+x side, 90 deg) and the lift door (270 deg)
    gaps = [(0.0, 5.0, Opening(0.0, kind="arch", w=4.6, h=5.0, arch="round"))]
    for k, a in enumerate(door_angles):
        if k in opened:
            gaps.append((a, 4.2, Opening(0.0, kind="door", w=3.6, h=4.6, style="banded")))
    p.ring_wall(0.0, 0.0, R, H, t=1.0, gaps=gaps, n=48, role="lining", y0=y0)
    # the dome: ribbed, an oculus ring of light at its crown
    crown = p.roof_dome(0.0, 0.0, R + 0.5, y0 + H, rise=6.5, t=0.4, role="concrete", n=48, finial=False,
                        inner_role="awhite")
    for k in range(16):
        a = k / 16 * 2 * PI
        for j in range(5):
            t0 = j / 5
            rr = (R - 0.3) * math.cos(t0 * PI / 2 * 0.95)
            yy = y0 + H + 6.2 * math.sin(t0 * PI / 2 * 0.95) - 0.25
            p.box("ametal", (rr * math.sin(a), yy, rr * math.cos(a)), (0.3, 0.3, 2.6), ry=a, rot=rot_y(a) @ rot_x(-t0 * 1.3),
                  collide=False)
    # the oculus: a white ring and a frosted disc of light closing the crown
    p.cyl("awhite", 0.0, crown - 0.9, 0.0, 2.4, 0.5, n=32, collide=False)
    p.cyl("ceramicw", 0.0, crown - 1.0, 0.0, 2.0, 0.12, n=32, collide=False)
    p.fixture((0.0, crown - 1.5, 0.0), kind="ceiling", ceil_y=crown - 0.6, rng=22.0, amp=1.6, has_mesh=True)
    ring_z  # (kept for the frame rings below)
    # the four sealed doors: round leaves set in the drum wall, each in its frame, glyph studs round it
    for k, a in enumerate(door_angles):
        if k in opened:
            continue
        cx, cz = (R - 0.6) * math.sin(a), (R - 0.6) * math.cos(a)
        with p.fitting(f"sealed door {k}"):
            # build a door facing +z at the origin, then turn it to face the room's centre
            m0 = len(p.mb._raw) if hasattr(p.mb, "_raw") else None
            _sealed_leaf(p, cx, y0 + 4.0, cz, a + PI)
    # the floor rings: blue glaze, white, blue (the page's antechamber), a trencadis band
    for rr, role in ((4.2, "glaze"), (8.7, "hextile"), (12.0, "glaze")):
        p.lathe(role, [(rr - 0.3, 0.0), (rr + 0.3, 0.0), (rr + 0.3, 0.02), (rr - 0.3, 0.02)], 0.0, y0, 0.0, n=48)
    p.lathe("terrazzo", [(4.5, 0.0), (8.4, 0.0), (8.4, 0.012), (4.5, 0.012)], 0.0, y0, 0.0, n=48)
    # the Order's register lectern by the tunnel mouth and the monks' rope line before the sealed doors
    p.desk(-2.6, R - 3.0, 1.2, 0.6, ry=PI)
    for k, a in enumerate(door_angles):
        if k in opened:
            continue
        for s in (-1, 1):
            px, pz = (R - 4.2) * math.sin(a + s * 0.17), (R - 4.2) * math.cos(a + s * 0.17)
            p.post(px, pz, 1.1, s=0.1, role="brass")
        p.tube("rope", ((R - 4.2) * math.sin(a - 0.17), y0 + 1.0, (R - 4.2) * math.cos(a - 0.17)),
               ((R - 4.2) * math.sin(a + 0.17), y0 + 1.0, (R - 4.2) * math.cos(a + 0.17)), 0.025)
    # door names in raised capitals over the two opened doors
    for k, nm in opened.items():
        a = door_angles[k]
    for k in range(12):
        a = k / 12 * 2 * PI + PI / 12
        sconce(p, (R - 0.55) * math.sin(a), y0 + 7.0, (R - 0.55) * math.cos(a), "+z" if False else _face_in(a))
    p.room("antechamber", -R + 0.6, -R + 0.6, R - 0.6, R - 0.6, y0, y0 + H - 0.02, fixtures=2)
    return p


def _face_in(a):
    """The wall face (of +z/-z/+x/-x) nearest to looking at the centre from angle a."""
    nx, nz = -math.sin(a), -math.cos(a)
    if abs(nx) > abs(nz):
        return "+x" if nx > 0 else "-x"
    return "+z" if nz > 0 else "-z"


def _sealed_leaf(p, cx, cy, cz, yaw):
    """A sealed round door at (cx, cy, cz) whose front faces along yaw (0 = +z)."""
    R = rot_y(yaw)

    def at(lx, ly, lz):
        v = R @ [lx, ly, lz]
        return (cx + v[0], cy + v[1], cz + v[2])
    r = 3.0
    p.mb.add_cylinder("blast", r, r, 0.6, n_seg=36, center=at(0, 0, -0.3), rot=R @ rot_x(PI / 2))
    p.mb.add_cylinder("awhite", r + 0.8, r + 0.8, 0.3, n_seg=36, center=at(0, 0, -0.75), rot=R @ rot_x(PI / 2))
    for k in range(10):
        a = k / 10 * 2 * PI
        p.box("ametal", at(0.55 * r * math.cos(a), 0.55 * r * math.sin(a), 0.05), (0.8 * r, 0.16, 0.14),
              rot=R @ rot_z(a), collide=False)
    p.mb.add_cylinder("awhite", r * 0.22, r * 0.22, 0.3, n_seg=20, center=at(0, 0, 0.15), rot=R @ rot_x(PI / 2))
    for k in range(20):
        a = (k + 0.5) / 20 * 2 * PI
        p.box("dsteel", at((r + 0.4) * math.cos(a), (r + 0.4) * math.sin(a), -0.55), (0.14, 0.34 if k % 3 else 0.5, 0.1),
              rot=R @ rot_z(a), collide=False)


# ----------------------------------------------------------------------------------------------------------------------
# V2 the plant
# ----------------------------------------------------------------------------------------------------------------------
def yv_turbine_hall():
    p = vp("yv_turbine_hall", "The Vault: the turbine hall", venue="power_house", family="vault_plant",
           types=("power_house", "vault"),
           io=io_rec("Geomancer engineers and the Order's keepers", ["geothermal_steam"], ["vault_current"], "turbines"))
    W, D, H = 46.0, 26.0, 16.0
    ix0, iz0, ix1, iz1, top = chamber(p, -W / 2, -D / 2, W / 2, D / 2, H, wall="lining", floor="deck", sides={
        "front": [Opening(-16.0, kind="door", w=3.0, h=4.2, style="banded"),
                  Opening(8.0, kind="window", w=8.0, h=2.2, sill=6.4)],
        "back": [Opening(14.0, kind="door", w=3.0, h=4.2, style="banded")],
        "left": [Opening(0.0, kind="door", w=3.0, h=4.2, style="banded")],
    })
    y0 = p.y0
    ancient_turbine(p, -10.0, -1.0, L=13.0, r=2.6)
    ancient_turbine(p, 8.0, -1.0, L=13.0, r=2.6, stripped=True)
    # the third turbine at the far end (running): only its generator and casing show past the stripped one
    ancient_turbine(p, -10.0, -1.0 + 0.0, L=0.01, r=0.01) if False else None
    crane_bridge(p, ix0 + 0.6, ix1 - 0.6, iz0 + 0.5, iz1 - 0.5, y0 + 12.5)
    catwalk(p, ix0 + 2.0, ix1 - 2.0, iz1 - 1.2, y0 + 6.2, w=1.6)
    st = p.stairs(ix1 - 13.0, iz1 - 2.8, "+x", 1.2, y0, y0 + 6.2, role="grate", stringer_role="steel")
    p.box("grate", (ix1 - 1.9, y0 + 6.17, iz1 - 1.9), (2.6, 0.06, 3.0))
    gauge_board(p, -2.0, y0 + 2.0, iz0 + 0.1, w=3.2, face="+z", n=8)
    gauge_board(p, 18.0, y0 + 2.0, iz0 + 0.1, w=2.4, face="+z", n=5)
    # parts laid out from the stripped turbine: crates, blade rows on trestles, a tool cart
    p.crates(14.0, 8.0, n=6)
    for k in range(3):
        p.box("oak", (2.0 + k * 1.6, y0 + 0.4, 9.0), (0.2, 0.8, 1.4))
    p.box("steel", (3.6, y0 + 0.85, 9.0), (4.0, 0.1, 1.2), collide=False)
    p.rack(-20.0, 8.0, w=2.4, ry=PI / 2)
    for x in (-18.0, -6.0, 6.0, 18.0):
        sconce(p, x, y0 + 10.0, iz0, "+z")
        sconce(p, x, y0 + 10.0, iz1, "-z")
    stencil_band(p, ix0, ix1, y0 + 0.6, iz0, h=0.4)
    relief_text(p, "awhite", "V-2", (-20.5, y0 + 11.0, iz0 + 0.01), ch=1.1, face="+z")
    p.room("turbine_hall", ix0, iz0, ix1, iz1, y0, top - 0.02, fixtures=6)
    return p


def yv_control_gallery():
    p = vp("yv_control_gallery", "The Vault: the Geomancers' control gallery", venue="office", family="vault_plant",
           types=("office", "vault"))
    W, D, H = 18.0, 9.0, 4.2
    ix0, iz0, ix1, iz1, top = chamber(p, -W / 2, -D / 2, W / 2, D / 2, H, wall="concrete", floor="deck", sides={
        "front": [Opening(-6.5, kind="door", w=1.2, h=2.4, style="banded")],
        "back": [Opening(-4.0, kind="window", w=3.2, h=1.6, sill=1.0), Opening(0.0, kind="window", w=3.2, h=1.6, sill=1.0),
                 Opening(4.0, kind="window", w=3.2, h=1.6, sill=1.0)],
    })
    y0 = p.y0
    for x in (-4.0, 0.0, 4.0):
        screen_bank(p, x, iz0 + 1.4, w=3.4, ry=PI)
    # the Geomancers' own board beside the dead screens: brass dials bolted to a mahogany board
    gauge_board(p, ix1 - 0.1, y0 + 1.7, 0.0, w=4.0, face="-x", n=8)
    gauge_board(p, ix0 + 0.1, y0 + 1.7, -0.5, w=3.0, face="+x", n=6)
    p.desk(-2.0, 1.8, 1.6, 0.7)
    p.desk(2.0, 1.8, 1.6, 0.7)
    p.shelves(3.5, iz1 - 0.3, 3.0, 0.35, 2.0, ry=PI, goods="ledgers")
    p.strongbox(6.6, iz1 - 0.6, ry=PI)
    for x in (-6.0, 0.0, 6.0):
        sconce(p, x, y0 + 3.4, iz1, "-z")
    p.room("control_gallery", ix0, iz0, ix1, iz1, y0, top - 0.02, fixtures=3)
    return p


def yv_exchanger_hall():
    p = vp("yv_exchanger_hall", "The Vault: the heat-exchanger hall", venue="power_house", family="vault_plant",
           types=("power_house", "vault"),
           io=io_rec("Geomancer engineers", ["brine_loop"], ["clean_steam"], "exchangers"))
    W, D, H = 28.0, 18.0, 11.0
    ix0, iz0, ix1, iz1, top = chamber(p, -W / 2, -D / 2, W / 2, D / 2, H, wall="lining", floor="deck", sides={
        "front": [Opening(0.0, kind="door", w=3.0, h=4.0, style="banded")],
        "back": [Opening(-9.0, kind="door", w=2.4, h=3.6, style="banded")],
    })
    y0 = p.y0
    for k, z in enumerate((-4.5, 1.5)):
        for s in (-1, 1):
            x = s * 6.0
            with p.fitting("exchanger"):
                for xx in (x - 4.0, x + 4.0):
                    p.box("concrete", (xx, y0 + 0.7, z), (0.8, 1.4, 2.8))
                p.mb.add_cylinder("enamel", 1.3, 1.3, 9.0, n_seg=24, center=(x, y0 + 2.7, z), rot=rot_z(PI / 2))
                for xx in (x - 4.6, x + 4.6):
                    p.sphere("enamel", (xx, y0 + 2.7, z), 1.3, scale=(0.4, 1.0, 1.0), n=16)
                for j in range(6):
                    p.mb.add_cylinder("steel", 1.36, 1.36, 0.12, n_seg=24, center=(x - 3.5 + j * 1.4, y0 + 2.7, z),
                                      rot=rot_z(PI / 2))
                p._collide_box((x, y0 + 2.7, z), (9.2, 2.6, 2.6), None)
            pipe_run(p, "copper", [(x - 3.0, y0 + 4.0, z), (x - 3.0, y0 + 8.5, z), (x - 3.0, y0 + 8.5, iz0 + 0.6)], 0.22)
            pipe_run(p, "steel", [(x + 3.0, y0 + 4.0, z), (x + 3.0, y0 + 7.5, z), (ix1 - 0.6 if s > 0 else ix0 + 0.6, y0 + 7.5, z)],
                     0.26)
            valve_wheel(p, x + 3.0, y0 + 1.6, z + 1.45, r=0.4, axis="z")
    gauge_board(p, 9.0, y0 + 2.0, iz0 + 0.1, w=3.0, face="+z", n=6)
    for x in (-10.0, 0.0, 10.0):
        sconce(p, x, y0 + 8.0, iz1, "-z")
    p.room("exchanger_hall", ix0, iz0, ix1, iz1, y0, top - 0.02, fixtures=4)
    return p


def _cable_trays(p, x0, x1, z, y0, n=4):
    for k in range(n):
        y = y0 + 1.2 + k * 0.7
        p.box("steel", ((x0 + x1) / 2, y, z), (x1 - x0, 0.06, 0.6), collide=False)
        for j in range(3):
            p.tube("cable", (x0, y + 0.08, z - 0.18 + j * 0.18), (x1, y + 0.08, z - 0.18 + j * 0.18), 0.06, n=6)
        for xx in (x0 + 0.5, (x0 + x1) / 2, x1 - 0.5):
            p.box("steel", (xx, y - 0.1, z - 0.3), (0.06, 0.2, 0.06), collide=False)


def yv_cable_gallery(variant: int):
    names = {0: "straight run", 1: "bend", 2: "junction room"}
    p = vp("yv_cable_gallery", f"The Vault: the cable gallery ({names[variant]})", venue="passage", family="vault_tunnel",
           types=("passage", "vault"))
    p.v = variant
    y0 = 0.3
    if variant == 0:
        L, Wd, H = 16.0, 5.0, 4.6
        ix0, iz0, ix1, iz1, top = chamber(p, -Wd / 2, -L / 2, Wd / 2, L / 2, H, sides={
            "front": [Opening(0.0, kind="door", w=1.6, h=2.6, style="banded")],
            "back": [Opening(0.0, kind="arch", w=2.4, h=3.2, arch="round")]})
        y0 = p.y0
        for s in (-1, 1):
            x = s * (Wd / 2 - 0.9)
            for k in range(4):
                y = y0 + 1.0 + k * 0.7
                p.box("steel", (x, y, 0.0), (0.6, 0.06, L - 1.2), collide=False)
                for j in range(3):
                    p.tube("cable", (x - 0.18 + j * 0.18, y + 0.08, -L / 2 + 0.6), (x - 0.18 + j * 0.18, y + 0.08, L / 2 - 0.6),
                           0.06, n=6)
        for z in (-5.0, 0.0, 5.0):
            p.fixture((0.0, top - 0.5, z), kind="ceiling", ceil_y=top - 0.05, rng=6.0, amp=0.6 if z else 1.0)
            p.box("awhite", (0.0, top - 0.12, z), (0.5, 0.1, 1.6), collide=False)
        p.room("cable_gallery", ix0, iz0, ix1, iz1, y0, top - 0.02, fixtures=0)
    elif variant == 1:
        # an L: in at the front (+z), out at the left (-x)
        S, Wd, H = 12.0, 5.0, 4.6
        p.ground_slab(-S / 2, -S / 2, S / 2, S / 2, h=0.3, role="slab")
        y0 = p.y0
        t = 0.6
        p.wall((-S / 2 + t / 2, -S / 2 + t / 2), (S / 2 - t / 2, -S / 2 + t / 2), H, t=t, role="lining")
        p.wall((S / 2 - t / 2, -S / 2 + t / 2), (S / 2 - t / 2, S / 2 - t / 2), H, t=t, role="lining")
        p.wall((S / 2 - t / 2, S / 2 - t / 2), (S / 2 - t / 2 - Wd - 2 * t, S / 2 - t / 2), H, t=t, role="lining",
               openings=[Opening(0.0, kind="door", w=1.6, h=2.6, style="banded", out=-1)])
        p.wall((-S / 2 + t / 2, S / 2 - t / 2), (-S / 2 + t / 2, -S / 2 + t / 2), H, t=t, role="lining",
               openings=[Opening(-S / 2 + Wd / 2 + t + (S / 2 - t / 2) - S / 2, kind="arch", w=2.4, h=3.2, arch="round")])
        # the inner corner block (solid rock left by the bend)
        p.box("rock", (-S / 2 + (S - Wd - t) / 2, y0 + H / 2, S / 2 - (S - Wd - t) / 2), (S - Wd - 2 * t, H, S - Wd - 2 * t))
        p.roof_flat(-S / 2, -S / 2, S / 2, S / 2, y0 + H, t=0.4, parapet=0)
        _cable_trays(p, -S / 2 + 0.6, S / 2 - 0.6, -S / 2 + 1.0, y0, n=3)
        p.fixture((S / 2 - 3.0, y0 + H - 0.5, -S / 2 + 2.5), kind="ceiling", ceil_y=y0 + H - 0.05, rng=7.0, amp=0.8)
        p.box("awhite", (S / 2 - 3.0, y0 + H - 0.12, -S / 2 + 2.5), (1.6, 0.1, 0.5), collide=False)
        p.room("cable_bend", -S / 2 + t, -S / 2 + t, S / 2 - t, -S / 2 + t + Wd, y0, y0 + H - 0.02, fixtures=0)
        p.room("cable_bend_leg", S / 2 - t - Wd, -S / 2 + t + Wd, S / 2 - t, S / 2 - t, y0, y0 + H - 0.02, fixtures=0)
    else:
        W, D, H = 12.0, 10.0, 5.0
        ix0, iz0, ix1, iz1, top = chamber(p, -W / 2, -D / 2, W / 2, D / 2, H, sides={
            "front": [Opening(0.0, kind="door", w=1.6, h=2.6, style="banded")],
            "back": [Opening(0.0, kind="arch", w=2.4, h=3.2, arch="round")],
            "left": [Opening(0.0, kind="arch", w=2.4, h=3.2, arch="round")],
            "right": [Opening(0.0, kind="arch", w=2.4, h=3.2, arch="round")]})
        y0 = p.y0
        # Geomancer switch cabinets, cable drums, a work bench
        for k in range(4):
            x = -4.0 + k * 2.2
            with p.fitting("switch cabinet"):
                p.box("painted", (x, y0 + 1.1, iz0 + 0.5), (1.6, 2.2, 0.7))
                p.box("brass", (x - 0.4, y0 + 1.4, iz0 + 0.87), (0.1, 0.4, 0.06), collide=False)
                p.box("brass", (x + 0.4, y0 + 1.4, iz0 + 0.87), (0.1, 0.4, 0.06), collide=False)
                p.mb.add_cylinder("ceramicw", 0.1, 0.1, 0.03, n_seg=12, center=(x, y0 + 1.9, iz0 + 0.86), rot=rot_x(PI / 2))
        for k, (x, z) in enumerate(((3.6, 2.2), (-3.6, 2.6))):
            with p.fitting("cable drum"):
                p.mb.add_cylinder("oak", 0.9, 0.9, 0.12, n_seg=16, center=(x - 0.45, y0 + 0.9, z), rot=rot_z(PI / 2))
                p.mb.add_cylinder("oak", 0.9, 0.9, 0.12, n_seg=16, center=(x + 0.45, y0 + 0.9, z), rot=rot_z(PI / 2))
                p.mb.add_cylinder("cable", 0.6, 0.6, 0.8, n_seg=16, center=(x, y0 + 0.9, z), rot=rot_z(PI / 2))
                p._collide_box((x, y0 + 0.9, z), (1.0, 1.8, 1.8), None)
        p.table(0.0, -1.4, 2.0, 0.8)
        _cable_trays(p, ix0 + 0.4, -1.4, iz1 - 0.6, y0, n=2)
        _cable_trays(p, 1.4, ix1 - 0.4, iz1 - 0.6, y0, n=2)
        p.room("cable_junction", ix0, iz0, ix1, iz1, y0, top - 0.02, fixtures=2)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# V3 the deep works
# ----------------------------------------------------------------------------------------------------------------------
def yv_bore_hall():
    p = vp("yv_bore_hall", "The Vault: the bore heads (the deep works)", venue="power_house", family="vault_deep",
           types=("power_house", "vault"),
           io=io_rec("the Order's keepers", ["deep_heat"], ["geothermal_steam"], "bore_heads"))
    W, D, H = 32.0, 22.0, 12.0
    ix0, iz0, ix1, iz1, top = chamber(p, -W / 2, -D / 2, W / 2, D / 2, H, wall="spalled", floor="slab", sides={
        "front": [Opening(-10.0, kind="door", w=3.0, h=4.0, style="banded")],
        "right": [Opening(4.0, kind="door", w=2.0, h=3.0, style="banded")],
    })
    y0 = p.y0
    for k, (x, z) in enumerate(((-7.0, -4.0), (0.0, -4.0), (7.0, -4.0), (-3.5, 3.5))):
        with p.fitting("bore head"):
            p.cyl("concrete", x, y0, z, 1.8, 0.6, n=20)
            p.cyl("steel", x, y0 + 0.6, z, 0.75, 2.2, n=16)
            for j in range(3):
                p.cyl("ametal", x, y0 + 1.0 + j * 0.6, z, 0.9, 0.12, n=16, collide=False)
            p.cyl("dsteel", x, y0 + 2.8, z, 1.0, 0.5, n=16)
            # the manifold: a cross of valved arms
            for a in range(4):
                dx, dz = math.cos(a * PI / 2), math.sin(a * PI / 2)
                p.tube("steel", (x, y0 + 3.0, z), (x + dx * 1.6, y0 + 3.0, z + dz * 1.6), 0.18)
                valve_wheel(p, x + dx * 1.2, y0 + 3.45, z + dz * 1.2, r=0.28, axis="z" if dz else "x")
            pipe_run(p, "rust", [(x, y0 + 3.3, z), (x, y0 + 8.0, z), (x, y0 + 8.0, iz0 + 0.6)], 0.3)
            # the steam vent beside it: a short stack with a hood
            p.cyl("rust", x + 1.6, y0, z + 1.6, 0.22, 2.6, n=10)
            p.cyl("rust", x + 1.6, y0 + 2.6, z + 1.6, 0.4, 0.3, r_top=0.15, n=10, collide=False)
    # the old pumps: Ancient white pump bodies on plinths, Yuni belts and a hand-forged guard
    for k, z in enumerate((5.0, 8.0)):
        with p.fitting("pump"):
            p.box("concrete", (10.0, y0 + 0.3, z), (3.2, 0.6, 1.8))
            p.mb.add_cylinder("awhite", 0.7, 0.7, 2.0, n_seg=20, center=(9.6, y0 + 1.3, z), rot=rot_z(PI / 2))
            p.box("painted", (11.2, y0 + 1.1, z), (0.9, 1.0, 0.9))
            p.tube("leather", (10.6, y0 + 1.3, z + 0.3), (11.2, y0 + 1.6, z + 0.3), 0.04)
    catwalk(p, ix0 + 1.0, ix1 - 1.0, iz0 + 1.2, y0 + 5.0, w=1.4)
    p.stairs(ix0 + 1.6, iz0 + 3.2, "+x", 1.2, y0, y0 + 5.0, role="grate", stringer_role="steel")
    p.box("grate", (ix0 + 10.4, y0 + 4.97, iz0 + 2.2), (2.6, 0.06, 3.4))
    gauge_board(p, 4.0, y0 + 1.8, iz1 - 0.1, w=2.8, face="-z", n=6)
    for x in (-12.0, 0.0, 12.0):
        sconce(p, x, y0 + 7.5, iz1, "-z", kind="brass")
    relief_text(p, "awhite", "V-3", (-14.5, y0 + 9.0, iz0 + 0.01), ch=1.0, face="+z")
    p.room("bore_hall", ix0, iz0, ix1, iz1, y0, top - 0.02, fixtures=4)
    return p


def yv_archive():
    p = vp("yv_archive", "The Vault: the Order's archive and tally wall", venue="library", family="vault_deep",
           types=("library", "vault"))
    W, D, H = 16.0, 11.0, 5.0
    ix0, iz0, ix1, iz1, top = chamber(p, -W / 2, -D / 2, W / 2, D / 2, H, wall="concrete", floor="slab", sides={
        "front": [Opening(0.0, kind="door", w=1.4, h=2.5, style="banded")]})
    y0 = p.y0
    # the tally wall: a thousand years of the output, painted ticks in blocks of five, row on row on the back wall
    p.box("limewhite", (0.0, y0 + 2.4, iz0 + 0.04), (W - 2.0, 3.8, 0.04), collide=False)
    for r in range(11):
        for c in range(18):
            x = -6.4 + c * 0.75
            y = y0 + 0.8 + r * 0.25
            n = 5 if (r * 18 + c) < 170 else (3 if (r + c) % 3 else 4)
            for k in range(min(4, n)):
                p.box("iron", (x + k * 0.07, y, iz0 + 0.07), (0.018, 0.16, 0.01), collide=False)
            if n == 5:
                p.box("iron", (x + 0.1, y, iz0 + 0.075), (0.3, 0.018, 0.01), rot=rot_z(0.5), collide=False)
    # the falling years: the last rows short (the output faltering)
    for s, x in ((1, ix0 + 0.3), (-1, ix1 - 0.3)):
        for k in range(3):
            p.shelves(x, -3.0 + k * 2.4, 2.2, 0.45, 2.4, ry=s * PI / 2, goods="scrolls" if k % 2 else "ledgers")
    p.desk(0.0, 1.8, 1.8, 0.8, ry=PI)
    p.dais(0.0, 3.6, 1.0, 0.8, h=0.3)
    p.chest(-3.0, 3.8)
    p.chest(3.0, 3.8)
    p.room("archive", ix0, iz0, ix1, iz1, y0, top - 0.02, fixtures=2, lamps=True)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# V4 the Sealed Floor
# ----------------------------------------------------------------------------------------------------------------------
def yv_sealed_floor():
    p = vp("yv_sealed_floor", "The Vault: the Sealed Floor and the Lowest Door", family="vault_sealed",
           types=("vault", "shrine"))
    W, D = 32.0, 50.0
    H_far = 30.0
    p.ground_slab(-W / 2, -D / 2, W / 2, D / 2, h=0.3, role="slab")
    y0 = p.y0
    t = 1.2
    # three broad terraces stepping DOWN toward the door (back, -z): 0, -? the piece stays grounded: the entry terrace
    # is raised instead, the hall floor at y0 by the door and the entry 6 m up, so min y stays 0
    T = [(D / 2 - 12.0, D / 2, 6.0), (D / 2 - 26.0, D / 2 - 12.0, 3.0)]     # (z0, z1, height of the terrace top)
    for z0, z1, h in T:
        p.box("slab", (0.0, y0 + h / 2, (z0 + z1) / 2), (W - 2 * t, h, z1 - z0))
    # the flights between the terraces (centre, 8 m wide) and from the lower terrace to the floor
    p.stairs(0.0, D / 2 - 12.0, "-z", 8.0, y0 + 3.0, y0 + 6.0, role="slab", stringer_role=None) if False else None
    for zf, ya, yb in ((D / 2 - 12.0, 6.0, 3.0), (D / 2 - 26.0, 3.0, 0.0)):
        n = int(round((ya - yb) / 0.18))
        dh = (ya - yb) / n
        for k in range(n):
            top_k = ya - (k + 1) * dh
            if top_k > 0.01:
                p.box("cut", (0.0, y0 + top_k / 2, zf - k * 0.32 - 0.16), (8.0, top_k, 0.32))
    # walls: the side walls rise toward the door; built as two heights (front half 14 m over the entry, back 30 m)
    sides_h = [(D / 2, D / 2 - 20.0, 6.0 + 12.0), (D / 2 - 20.0, -D / 2, H_far)]
    for s in (-1, 1):
        x = s * (W / 2 - t / 2)
        for za, zb, h in sides_h:
            a, b = ((x, za), (x, zb)) if s > 0 else ((x, zb), (x, za))
            p.wall(a, b, h, t=t, role="spalled")
    p.wall((-W / 2 + t / 2, D / 2 - t / 2), (W / 2 - t / 2, D / 2 - t / 2), 18.0, t=t, role="spalled",
           openings=[Opening(0.0, kind="door", w=3.6, h=4.2, style="banded", sill=6.0)])
    p.wall((W / 2 - t / 2, -D / 2 + t / 2), (-W / 2 + t / 2, -D / 2 + t / 2), H_far, t=t, role="spalled")
    # the passage from the cable tunnel arrives at the entry terrace's height: its last metres (a stoop) are part of
    # the piece so the door stands on a floor on both sides
    p.box("slab", (0.0, y0 + 3.0, D / 2 + 1.8), (5.0, 6.0, 3.6))
    p.roof_flat(-W / 2, D / 2 - 20.0, W / 2, D / 2, y0 + 18.0, t=0.6, parapet=0)
    p.roof_flat(-W / 2, -D / 2, W / 2, D / 2 - 20.0, y0 + H_far, t=0.6, parapet=0)
    # the step in the ceiling between the two heights is closed by a header wall
    p.wall((-W / 2 + t, D / 2 - 20.0), (W / 2 - t, D / 2 - 20.0), H_far - 18.0, t=0.6, y0=y0 + 18.0, role="spalled",
           probe=False)
    # THE LOWEST DOOR: 24 m across, in a stepped frame of three rings, on the back wall
    dz = -D / 2 + t
    dc = (0.0, y0 + 15.0, dz + 1.2)
    with p.fitting("the Lowest Door"):
        for k, (ro, ri, dd) in enumerate(((14.6, 12.8, 1.6), (13.2, 12.2, 1.0))):
            ring_z(p, "dsteel" if k == 0 else "ametal", (0.0, dc[1], dz + dd), ro, ri, dd, n=56)
        disc_z(p, "blast", (0.0, dc[1], dz + 1.0), 12.2, 1.0, n=56)
        for k in range(16):
            a = k / 16 * 2 * PI
            p.box("dsteel", (6.4 * math.cos(a), dc[1] + 6.4 * math.sin(a), dz + 1.12), (10.0, 0.5, 0.3), rot=rot_z(a),
                  collide=False)
        disc_z(p, "awhite", (0.0, dc[1], dz + 1.5), 2.6, 0.5, n=32, collide=False)
        disc_z(p, "dsteel", (0.0, dc[1], dz + 1.7), 1.2, 0.2, n=24, collide=False)
        for k in range(48):
            a = (k + 0.5) / 48 * 2 * PI
            p.box("ametal", (13.6 * math.cos(a), dc[1] + 13.6 * math.sin(a), dz + 1.72), (0.3, 0.7 if k % 4 else 1.1, 0.12),
                  rot=rot_z(a), collide=False)
    # cracks radiating from the door across the floor's glaze (dark hairlines), and frost on the LEFT side only
    for k in range(9):
        a = -PI / 2 + (k - 4) * 0.22
        L = 8.0 + (k * 37 % 7)
        x0, z0 = 1.5 * math.cos(a + PI / 2) * 0.0 + (k - 4) * 1.2, dz + 2.0
        for j in range(4):
            xa = x0 + math.sin(a + 0.15 * (j % 2)) * j * L / 4
            za = z0 + math.cos(a * 0.0) * j * L / 4
            p.box("iron", (xa, y0 + 0.004, za + L / 8), (0.04, 0.008, L / 4), ry=0.18 * (k - 4) + 0.1 * (j % 2),
                  collide=False)
    for k in range(10):
        frost(p, -W / 2 + t + 0.02, y0 + 1.0 + k * 2.6, -D / 2 + 3.0 + (k * 13 % 17), s=1.2, k=k)
    for k in range(8):
        p.sphere("limewhite", (-W / 2 + 2.0 + (k % 4) * 1.1, y0 + 0.03, -D / 2 + 3.0 + k * 1.6), 0.9,
                 scale=(1.2, 0.04, 0.9), n=10)
    # the monks' wards: rope strings across the frame's foot hung with bone and glazed tokens, between brass posts
    for k in range(7):
        x = -9.0 + k * 3.0
        p.post(x, dz + 4.5, 1.4, s=0.12, role="brass")
        if k < 6:
            p.tube("rope", (x, y0 + 1.3, dz + 4.5), (x + 3.0, y0 + 1.3, dz + 4.5), 0.025)
            for j in range(3):
                p.box("bone" if j % 2 else "glaze", (x + 0.75 + j * 0.75, y0 + 1.05, dz + 4.5), (0.08, 0.3, 0.03),
                      collide=False)
    # the Geomancers' strain gauges bolted round the frame: brass boxes with dials, cables down to a logging desk
    for k in range(10):
        a = PI * (0.1 + k * 0.08)
        gx, gy = 15.0 * math.cos(a), dc[1] + 15.0 * math.sin(a) - 0.0
        if gy < y0 + 1.0:
            continue
        p.box("brass", (gx, gy, dz + 0.8), (0.5, 0.4, 0.3), collide=False)
        p.mb.add_cylinder("ceramicw", 0.12, 0.12, 0.03, n_seg=12, center=(gx, gy, dz + 0.97), rot=rot_x(PI / 2))
    for s in (-1, 1):
        p.tube("cable", (s * 14.6, dc[1], dz + 0.8), (s * 14.6, y0 + 0.2, dz + 0.8), 0.04)
        p.tube("cable", (s * 14.6, y0 + 0.2, dz + 0.8), (s * 6.0, y0 + 0.2, dz + 6.5), 0.04)
    p.desk(-6.0, dz + 7.0, 1.6, 0.7, ry=PI)
    p.desk(6.0, dz + 7.0, 1.6, 0.7, ry=PI)
    # the brazier never let go out, on a stone drum before the door, and the lamp it gives
    with p.fitting("brazier"):
        p.cyl("ashlar", 0.0, y0, dz + 8.0, 0.8, 0.9, n=12)
        p.lathe("bronze" if "bronze" in p.mats else "brass", [(0.0, 0.0), (0.4, 0.0), (0.8, 0.35), (0.85, 0.45), (0.0, 0.3)],
                0.0, y0 + 0.9, dz + 8.0, n=16)
        p.sphere("dirt", (0.0, y0 + 1.25, dz + 8.0), 0.55, scale=(1, 0.25, 1), n=10)
    p.fixture((0.0, y0 + 1.6, dz + 8.0), kind="brazier", floor_y=y0, ceil_y=y0 + H_far, rng=18.0, amp=1.4)
    # cold blue light from the left (the frost side) and the work lamps of the gauges' desks
    p.fixture((-12.0, y0 + 10.0, -D / 2 + 8.0), kind="ceiling", floor_y=y0, ceil_y=y0 + H_far - 0.2, rng=16.0, amp=0.7,
              has_mesh=True)
    p.box("awhite", (-12.0, y0 + H_far - 0.12, -D / 2 + 8.0), (1.6, 0.12, 0.5), collide=False)
    relief_text(p, "awhite", "V-4", (-15.0, y0 + 16.0, D / 2 - t - 0.01), ch=1.2, face="-z")
    p.room("sealed_floor", -W / 2 + t, -D / 2 + t, W / 2 - t, D / 2 - 20.0, y0, y0 + H_far - 0.02, fixtures=2)
    p.room("sealed_entry", -W / 2 + t, D / 2 - 20.0, W / 2 - t, D / 2 - t, y0 + 3.0, y0 + 17.98, fixtures=2)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# the way up: the shaft, the ramp, the summit head
# ----------------------------------------------------------------------------------------------------------------------
def _lift_car(p, x, z, y, dead=True):
    with p.fitting("lift car"):
        p.box("awhite", (x, y + 1.6, z), (3.0, 3.2, 3.0))
        p.box("dsteel", (x, y + 1.3, z + 1.52), (1.6, 2.4, 0.04), collide=False)
        p.box("ametal", (x - 0.42, y + 1.3, z + 1.54), (0.78, 2.3, 0.04), collide=False)
        p.box("ametal", (x + 0.7, y + 1.3, z + 1.54), (0.56, 2.3, 0.04), collide=False)    # one leaf jammed half open
        p.box("dsteel", (x, y + 3.3, z), (3.2, 0.2, 3.2), collide=False)
        p.box("rust", (x, y + 3.45, z), (0.6, 0.1, 0.6), collide=False)


def _cage(p, x, z, y):
    """The Yuni counterweight cage: an iron-strap cage with a plank floor and a gate, hung from a crosshead."""
    with p.fitting("counterweight cage"):
        p.box("boards", (x, y + 0.1, z), (2.6, 0.2, 2.6))
        for cx in (-1.25, 1.25):
            for cz in (-1.25, 1.25):
                p.box("iron", (x + cx, y + 1.4, z + cz), (0.08, 2.6, 0.08))
        for yy in (0.9, 1.8, 2.7):
            for (a, b) in (((-1.25, -1.25), (1.25, -1.25)), ((-1.25, -1.25), (-1.25, 1.25)), ((1.25, -1.25), (1.25, 1.25))):
                p.tube("iron", (x + a[0], y + yy, z + a[1]), (x + b[0], y + yy, z + b[1]), 0.025)
        p.box("iron", (x, y + 2.8, z), (2.8, 0.2, 0.3), collide=False)
        for s in (-1, 1):
            p.tube("iron", (x + s * 1.2, y + 2.8, z), (x, y + 3.8, z), 0.03)
        p.tube("rope", (x, y + 3.8, z), (x, y + 9.5, z), 0.04)


def yv_lift_foot():
    p = vp("yv_lift_foot", "The Vault: the foot of the Starfish shaft", venue="passage", family="vault_shaft",
           types=("passage", "lift", "vault"))
    W, D, H = 14.0, 12.0, 10.0
    ix0, iz0, ix1, iz1, top = chamber(p, -W / 2, -D / 2, W / 2, D / 2, H, wall="lining", floor="deck", sides={
        "front": [Opening(0.0, kind="door", w=3.2, h=4.2, style="banded")]})
    y0 = p.y0
    # the two bores at the back: dividing pier between them, the dead Ancient car in the left, the cage in the right
    p.box("concrete", (0.0, y0 + H / 2, iz0 + 2.0), (1.2, H, 4.0))
    for x in (-3.6, 3.6):
        p.box("hazard", (x, y0 + 0.01, iz0 + 4.4), (3.6, 0.02, 0.3), collide=False)
        for s in (-1, 1):
            p.box("dsteel", (x + s * 1.7, y0 + H / 2, iz0 + 0.3), (0.2, H, 0.3), collide=False)
    _lift_car(p, -3.6, iz0 + 2.0, y0)
    _cage(p, 3.6, iz0 + 2.0, y0)
    # the shaft goes up through the ceiling: an open well over each bore (the ceiling keeps the rest)
    for x in (-3.6, 3.6):
        p.box("lining", (x, top + 3.0, iz0 + 2.0 - 2.1), (3.8, 6.0, 0.4), collide=False)
    # the bell rope and the signal board (the Yuni way to call the cage), a bench, lamps
    p.tube("rope", (5.8, y0 + 1.2, iz0 + 0.6), (5.8, top, iz0 + 0.6), 0.02)
    p.box("mahogany", (ix1 - 0.1, y0 + 1.6, 0.0), (0.08, 1.0, 1.4), collide=False)
    p.bench(-5.0, 3.5, 2.4, 0.45)
    p.crates(4.5, 3.5, n=3)
    relief_text(p, "awhite", "LIFT", (-1.0, y0 + 6.0, iz1 - 0.01), ch=0.7, face="-z")
    for x in (-4.0, 4.0):
        sconce(p, x, y0 + 5.0, iz1, "-z")
    p.room("lift_foot", ix0, iz0 + 4.2, ix1, iz1, y0, top - 0.02, fixtures=2)
    return p


def yv_shaft_landing():
    p = vp("yv_shaft_landing", "The Vault: a landing of the Starfish shaft (every 30 m)", venue="passage",
           family="vault_shaft", types=("passage", "lift", "vault"))
    W, D, H = 14.0, 10.0, 30.0
    p.ground_slab(-W / 2, -D / 2, W / 2, D / 2, h=0.3, role="deck")
    y0 = p.y0
    t = 0.8
    p.rect_walls(-W / 2 + t / 2, -D / 2 + t / 2, W / 2 - t / 2, D / 2 - t / 2, H, t=t, role="lining", sides={
        "front": [Opening(0.0, kind="door", w=1.6, h=2.6, style="banded")]})
    # the two bores: open wells through the landing floor (a guard rail round each), a grated landing across the front
    for x in (-3.4, 3.4):
        for (a, b) in (((x - 1.9, -1.0), (x + 1.9, -1.0)),):
            p.balustrade(a, b, y0, role="steel", spacing=0.5)
        p.box("dsteel", (x, y0 + H / 2, -D / 2 + t + 0.15), (3.6, H, 0.1), collide=False)
    p.box("deck", (0.0, y0 - 0.05, -D / 2 + 2.4), (W - 2 * t, 0.02, 2.8), collide=False)
    # the iron ladder up the dividing pier, the cage's guide rails and the ropes running past
    p.box("concrete", (0.0, y0 + H / 2, -D / 2 + t + 1.6), (1.0, H, 3.0))
    p.ladder(0.0, -D / 2 + t + 3.2, y0, y0 + H - 0.5, w=0.5) if hasattr(p, "ladder") else None
    for s in (-1, 1):
        p.box("iron", (3.4 + s * 1.5, y0 + H / 2, -D / 2 + 2.0), (0.12, H, 0.12), collide=False)
    p.tube("rope", (3.4, y0 + 0.5, -D / 2 + 2.6), (3.4, y0 + H - 0.4, -D / 2 + 2.6), 0.04)
    p.roof_flat(-W / 2, -D / 2, W / 2, D / 2, y0 + H, t=0.5, parapet=0)
    for y in (3.0, 15.0, 27.0):
        sconce(p, -5.0, y0 + y, D / 2 - t, "-z")
    p.room("shaft_landing", -W / 2 + t, -D / 2 + t, W / 2 - t, D / 2 - t, y0, y0 + 4.0, fixtures=1)
    return p


def yv_ramp(variant: int):
    """A straight segment of the service ramp: 40 m long, rising 6 m (15%), 5 m wide; v1 has the Rangers' cache."""
    nm = "a segment of the spiral service ramp" if variant == 0 else "the Rangers' supply cache on the ramp"
    p = vp("yv_ramp", f"The Vault: {nm}", venue="passage" if variant == 0 else "store", family="vault_shaft",
           types=("passage", "vault") if variant == 0 else ("store", "vault"))
    p.v = variant
    L, Wd, H, rise = 40.0, 5.0, 4.6, 6.0
    xw = Wd + (8.0 if variant == 1 else 0.0)
    p.ground_slab(-Wd / 2, -L / 2, Wd / 2 + (8.0 if variant == 1 else 0.0), L / 2, h=0.3, role="slab")
    y0 = p.y0
    t = 0.6
    # the ramp: a sloped slab of steps-free concrete rising toward the back (-z); built as 40 shallow treads (15 cm)
    n = int(rise / 0.15)
    for k in range(n):
        z1 = L / 2 - 1.5 - k * (L - 3.0) / n
        p.box("slab", (0.0, y0 + (k + 1) * 0.15 / 2, z1 - (L - 3.0) / n / 2), (Wd - 2 * t, (k + 1) * 0.15, (L - 3.0) / n))
    p.box("slab", (0.0, y0 + rise / 2, -L / 2 + 0.75), (Wd - 2 * t, rise, 1.5))
    p.wall((-Wd / 2 + t / 2, L / 2 - t / 2), (-Wd / 2 + t / 2, -L / 2 + t / 2), H + rise, t=t, role="lining")
    if variant == 0:
        p.wall((Wd / 2 - t / 2, -L / 2 + t / 2), (Wd / 2 - t / 2, L / 2 - t / 2), H + rise, t=t, role="lining")
    else:
        p.wall((Wd / 2 - t / 2, -L / 2 + t / 2), (Wd / 2 - t / 2, -4.0), H + rise, t=t, role="lining")
        p.wall((Wd / 2 - t / 2, 4.0 + 6.0), (Wd / 2 - t / 2, L / 2 - t / 2), H + rise, t=t, role="lining")
    p.wall((Wd / 2 - t / 2, L / 2 - t / 2), (-Wd / 2 + t / 2, L / 2 - t / 2), H, t=t, role="lining",
           openings=[Opening(0.0, kind="door", w=1.6, h=2.6, style="banded", out=1)]) if False else None
    p.wall((-Wd / 2 + t / 2, L / 2 - t / 2), (Wd / 2 - t / 2, L / 2 - t / 2), H, t=t, role="lining",
           openings=[Opening(0.0, kind="door", w=1.6, h=2.6, style="banded")])
    p.wall((Wd / 2 - t / 2, -L / 2 + t / 2), (-Wd / 2 + t / 2, -L / 2 + t / 2), H + rise, t=t, role="lining",
           openings=[Opening(0.0, kind="hole", w=2.4, h=3.2, arch="round", sill=rise)])
    p.roof_flat(-Wd / 2, -L / 2, Wd / 2, L / 2, y0 + H + rise, t=0.4, parapet=0)
    # every third Ancient fitting still lit (the rest dark housings)
    for k in range(9):
        z = L / 2 - 3.0 - k * 4.2
        y = y0 + H + rise * (k * 4.2 / L) - 0.15
        p.box("awhite", (0.0, y0 + H + rise - 0.12, z), (0.5, 0.1, 1.4), collide=False)
        if k % 3 == 0:
            p.fixture((0.0, y0 + H + rise * (k * 4.2 / L) - 0.6, z), kind="ceiling", ceil_y=y0 + H + rise - 0.1, rng=7.0,
                      amp=0.6, has_mesh=True)
    # the hand-cart rails worn into the floor's edge, cable trays on the left wall
    for k in range(4):
        yy = y0 + 1.6 + k * 0.6
        p.tube("cable", (-Wd / 2 + t + 0.12, yy, L / 2 - 1.0), (-Wd / 2 + t + 0.12, yy + rise, -L / 2 + 1.0), 0.05)
    if variant == 1:
        # the cache: a vault cut into the right wall at mid ramp, with its own floor at the ramp's mid height
        cy = y0 + rise * 0.5
        p.box("slab", (Wd / 2 + 4.0, cy / 2 + 0.0, 7.0), (8.0, cy - 0.0, 6.0))
        p.wall((Wd / 2, 4.0), (Wd / 2 + 8.0 - t / 2, 4.0), H, t=t, y0=cy, role="lining")
        p.wall((Wd / 2 + 8.0 - t / 2, 4.0), (Wd / 2 + 8.0 - t / 2, 10.0), H, t=t, y0=cy, role="lining")
        p.wall((Wd / 2 + 8.0 - t / 2, 10.0), (Wd / 2, 10.0), H, t=t, y0=cy, role="lining")
        p.roof_flat(Wd / 2 - t, 4.0 - t / 2, Wd / 2 + 8.0, 10.0 + t / 2, cy + H, t=0.4, parapet=0)
        with p.level(cy):
            p.crates(Wd / 2 + 6.0, 5.5, n=6)
            p.sacks(Wd / 2 + 6.2, 8.6, n=5)
            p.barrel(Wd / 2 + 2.0, 9.2)
            p.barrel(Wd / 2 + 2.8, 9.3)
            p.rack(Wd / 2 + 7.3, 7.0, w=1.6, ry=-PI / 2)
            p.cot(Wd / 2 + 3.5, 5.0, ry=PI / 2) if hasattr(p, "cot") else None
        p.fixture((Wd / 2 + 4.0, cy + 2.6, 7.0), kind="lamp", floor_y=cy, ceil_y=cy + H, rng=6.0, amp=0.7)
        p.lathe("brass", [(0, 0), (0.12, 0.0), (0.14, 0.18), (0.08, 0.3), (0, 0.34)], Wd / 2 + 4.0, cy + 2.4, 7.0, n=10)
        p.room("ranger_cache", Wd / 2, 4.0, Wd / 2 + 8.0 - t, 10.0, cy, cy + H - 0.02, fixtures=0)
    p.room("ramp", -Wd / 2 + t, -L / 2 + t, Wd / 2 - t, L / 2 - t, y0, y0 + H - 0.02, fixtures=0)
    return p


def yv_summit_head():
    p = vp("yv_summit_head", "The Vault: the shaft's head house under the Starfish", venue="passage", family="vault_shaft",
           types=("passage", "lift", "vault"))
    R, H = 11.0, 7.0
    p.ground_slab(-R - 0.6, -R - 0.6, R + 0.6, R + 0.6, h=0.4, role="slab")
    y0 = p.y0
    # the blast door rusted half open faces the port's apron (+z); a door leaf jammed and a gap a person walks through
    p.ring_wall(0.0, 0.0, R, H, t=1.0, n=40, role="concrete_b", y0=y0, gaps=[
        (0.0, 4.4, Opening(0.0, kind="door", w=1.4, h=2.8, style="banded"))])
    with p.fitting("blast door"):
        p.box("rust", (1.6, y0 + 2.2, R + 0.65), (2.6, 4.4, 0.4))
        p.box("rust", (-2.1, y0 + 2.2, R + 0.9), (1.4, 4.4, 0.4), ry=0.5)
        p.box("blast", (0.0, y0 + 4.6, R + 0.6), (5.2, 0.5, 0.8))
        p.box("hazard", (0.0, y0 + 5.0, R + 1.01), (5.0, 0.3, 0.02), collide=False)
    crown = p.roof_dome(0.0, 0.0, R + 0.5, y0 + H, rise=5.0, t=0.4, role="concrete_b", n=40, finial=False,
                        inner_role="concrete")
    # the shaft collar at the centre (two bores) and the Yuni winding gear over the cage bore
    for x in (-3.4, 3.4):
        p.box("concrete", (x, y0 + 0.5, -2.2), (4.6, 1.0, 0.5))
        p.box("concrete", (x, y0 + 0.5, 2.2), (4.6, 1.0, 0.5))
        p.balustrade((x - 2.0, 2.5), (x + 2.0, 2.5), y0 + 1.0, role="iron", spacing=0.5)
    with p.fitting("winding gear"):
        for s in (-1, 1):
            p.box("oak", (3.4 + s * 2.0, y0 + 3.0, 0.0), (0.4, 6.0, 0.4))
        p.box("oak", (3.4, y0 + 6.0, 0.0), (4.4, 0.4, 0.5))
        p.mb.add_cylinder("iron", 1.2, 1.2, 0.2, n_seg=24, center=(3.4, y0 + 5.2, 0.0), rot=rot_x(PI / 2))
        p.mb.add_cylinder("iron", 0.3, 0.3, 1.0, n_seg=12, center=(3.4, y0 + 5.2, 0.0), rot=rot_x(PI / 2))
    with p.fitting("winding drum"):
        p.box("ashlar", (-5.0, y0 + 0.5, 6.0), (3.0, 1.0, 2.0))
        p.mb.add_cylinder("oak", 0.8, 0.8, 2.2, n_seg=20, center=(-5.0, y0 + 1.9, 6.0), rot=rot_z(PI / 2))
        p.mb.add_cylinder("iron", 0.9, 0.9, 0.12, n_seg=20, center=(-6.15, y0 + 1.9, 6.0), rot=rot_z(PI / 2))
        p.mb.add_cylinder("iron", 0.9, 0.9, 0.12, n_seg=20, center=(-3.85, y0 + 1.9, 6.0), rot=rot_z(PI / 2))
        p.tube("iron", (-6.5, y0 + 1.9, 6.0), (-7.4, y0 + 2.8, 6.4), 0.05)
        p.tube("rope", (-5.0, y0 + 2.7, 6.0), (3.4, y0 + 6.3, 0.0), 0.04)
    p.tube("rope", (4.6, y0 + 5.2, 0.0), (4.6, y0 + 1.0, 0.0), 0.04)
    p.bench(6.0, -6.0, 2.0, 0.45, ry=PI / 4)
    p.fixture((0.0, crown - 2.0, 0.0), kind="ceiling", ceil_y=crown - 0.6, rng=14.0, amp=0.8)
    p.room("summit_head", -R + 0.6, -R + 0.6, R - 0.6, R - 0.6, y0, y0 + H - 0.02, fixtures=1)
    return p


PIECES = [yv_gatehouse, yv_antechamber, yv_turbine_hall, yv_control_gallery, yv_exchanger_hall,
          lambda: yv_cable_gallery(0), lambda: yv_cable_gallery(1), lambda: yv_cable_gallery(2),
          yv_bore_hall, yv_archive, yv_sealed_floor, yv_lift_foot, yv_shaft_landing, lambda: yv_ramp(0), lambda: yv_ramp(1),
          yv_summit_head]

# where each piece sits in the Vault (godot/data/yuni/vault_layout.json): x, y (depth), z, ry, in the Vault's frame
# (the throat's door at the origin, the butte to -z; the summit head on the butte top, 400 m up)
LAYOUT = [
    ("yv_gatehouse", 0, 0.0, 0.0, 0.0, 0.0),
    ("yv_cable_gallery", 0, 0.0, -1.0, -19.0, 0.0),
    ("yv_antechamber", 0, 0.0, -20.0, -42.0, 0.0),
    ("yv_lift_foot", 0, -26.0, -20.0, -42.0, -PI / 2),
    ("yv_shaft_landing", 0, -40.0, 10.0, -42.0, -PI / 2),
    ("yv_ramp", 0, -50.0, -20.0, -70.0, 0.0),
    ("yv_ramp", 1, -50.0, 160.0, -70.0, 0.0),
    ("yv_summit_head", 0, -40.0, 400.0, -42.0, 0.0),
    ("yv_turbine_hall", 0, 40.0, -75.0, -42.0, PI / 2),
    ("yv_control_gallery", 0, 40.0, -68.0, -10.0, PI),
    ("yv_exchanger_hall", 0, 40.0, -75.0, -85.0, PI / 2),
    ("yv_cable_gallery", 2, 62.0, -75.0, -10.0, 0.0),
    ("yv_cable_gallery", 1, 62.0, -75.0, 6.0, 0.0),
    ("yv_bore_hall", 0, 40.0, -150.0, -50.0, PI / 2),
    ("yv_archive", 0, 66.0, -150.0, -32.0, 0.0),
    ("yv_sealed_floor", 0, 30.0, -226.0, -110.0, 0.0),
]


def main() -> None:
    dry = "--dry" in sys.argv
    pieces = [fn() for fn in PIECES]
    if dry:
        for p in pieces:
            d = p.compile()
            pr0 = d["prims"][0] if d["prims"] else {}
            ik = next((k for k in ("indices", "idx", "index") if k in pr0), None)
            tris = sum(len(pr[ik]) // 3 for pr in d["prims"]) if ik else -1
            m = d["meta"]
            print(f"  {p.key}#{p.v:<2} {tris:>7} tris  {p.name}  moved={len(m.get('laneMoved', []))} "
                  f"dropped={len(m.get('laneDropped', []))} undrawn={len(m.get('fixturesUndrawn', []))}")
        return
    K.write_pack(PACK, pieces, title="Yuni city: the Grand Vault (underground)", culture="yuni")
    out = K.REPO_ROOT / "godot" / "data" / "yuni"
    out.mkdir(parents=True, exist_ok=True)
    rows = [{"key": k, "v": v, "x": x, "y": y, "z": z, "ry": round(ry, 6)} for k, v, x, y, z, ry in LAYOUT]
    with open(out / "vault_layout.json", "w", encoding="utf-8", newline="\n") as f:
        json.dump({"pack": PACK, "plan": "openworld/PLAN-YUNI-CITY.md section 2", "frame": "the throat door at the origin, "
                   "+z toward the town, y = depth (m)", "pieces": rows}, f, indent=1)
        f.write("\n")


if __name__ == "__main__":
    main()
