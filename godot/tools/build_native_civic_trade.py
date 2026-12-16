#!/usr/bin/env python3
"""
godot/tools/build_native_civic_trade.py -- the `civic-trade` native building pack: border trade, customs, smuggling,
hiring and colonisation venues owed by the dropped all-settlements rebuild (Godot-native, 1K PBR, enterable).

Pieces (key, culture, venue; the source each is drawn from):
  et_quarantine_fondaco    eternian         fondaco            KIT-RIDE-ALONG-BUILDINGS 3.5; Rulings #76/#109/#111
      a closed-interior border fondaco (Farport / Palewharf / Bastion): the Censorate gatehouse with its RF/rad assay
      arch, the bonded warehouse with the foreign factors' lodging over it (a gallery on the court), the Amber-Seal
      escrow room and the consul's audience room, the quarantine ward and the lime fumigation room, round a walled court
  pk_quarantine_lock       port             quarantine_lock    KIT-RIDE-ALONG Wave 3 no. 5; Ruling #76
      harbour quarantine lock: fumigation and inspection shed (lime pits, sulphur furnace), quarantine ward, dispensary,
      the lock-keeper's control room upstairs, the quay apron with the lock-gate capstans and a quarantine mast
  et_canal_lock_house      eternian         customs_lock_house ALL-BUILDS-REBUILD-PLAN Queue 3 row 1; Rulings #105/#109/#113
      KCANAL lock-keeper pavilion for Shuang-Zha's 4-pound bronze miter lock: toll office, a covered assay passage
      through the house with the Censorate RF/rad arch, the seizure room with its cage and Faraday coffers, the quay
      apron behind with the chain boom (boom piers, chain, capstan; the KCONS sabotage hook) and the gate windlass
  vern_customs_lock_house  iziz-vernacular  customs_lock_house the same programme for the Queue 3 Iziz towns (Fosa Imperial);
      the assay passage carries a steelyard weigh-beam gantry instead of the Eternian RF arch
  ra_black_tally_cellar    ria              black_tally_den    KIT-RIDE-ALONG 3.5; Ruling #108 (CONTRABAND-LAW-PENAL-SCOPE
      s1.2 BT-01..12): a Ria quay house whose ground storey is the smuggling undercroft (water gate, false-bottom casks)
      and the hidden forged-tally press room behind a chandler's front shop; the fixers' safe house and tea loft above
  xa_hall_bourse           xanadu           bourse             commit f1ee9a956 (XHALL bourse.two-horns-courts, core/hall
      PLANS-SAMPLE); MERCENARIES-SCOPE s3 no. 6: the Two Horns Muster Court: hiring floor with four booths for two bands
      (MC-02, MC-03) and the notice board, the notary's and bonder's desk, the bond vault (four strongboxes), the gate
      passage (3.6 m gate), the muster court (bell, standard socket), common room (24 seats), armoury, officers' lodging
  hyk_apoikia_crier_hall   hykkousoi        crier_hall         Ruling #96 track A (Polity Colonia: the League of Ys Apoikia
      colony fleet; ALL-BUILDS Ys "Apoikia Prytaneion & Maritime Colonization Crier"): portico with the crier's bema,
      enrolment hall with the prytaneion hearth and the chart table, passage office, strongroom
  yuni_boomtown_crier_hall yuni             crier_hall         Ruling #96 track B (Guild / Geomancer boomtowns: the Yuni
      Geomancer Technate's concession registry): crier's platform, hiring hall with claim register and map table,
      advances office, kit store (prefab fireclay, iron tools, timber) with a loading door
  pk_lokator_crier_hall    port             crier_hall         Ruling #96 track C (sovereign Lokator criers at the free-port
      bourses, Port Mira first): canopy and crier's platform, waiting hall with the passage-contract counter and berth
      board, homestead-advance pay office, strongroom
  vern_clearinghouse       iziz-vernacular  clearinghouse      KIT-RIDE-ALONG 3.5; Rulings #68 (hawala / feiqian clearing,
      +-15% bullion bands) and #96 (Colonia bureau): clearing floor with the grilled counter, bullion vault, Colonia
      settler-passage bureau; the merchant houses' partners' room and ledger archive upstairs

Run:  python godot/tools/build_native_civic_trade.py          (writes godot/data/buildings/civic-trade.glb + .glb.json and
                                                               merges the kits-manifest.json entry)
      python godot/tools/build_native_civic_trade.py --dry    (compile only: sizes, tris, doors, lane moves)
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _native_building_kit import Opening, Piece, style  # noqa: E402

PI = math.pi
KRA = "KIT-RIDE-ALONG-BUILDINGS.md"
CS = "core/region/CONTINENTAL-SCOPE.md"


# ----------------------------------------------------------------------------------------------------------------------
# helpers (builder-local; the kernel is not edited)
# ----------------------------------------------------------------------------------------------------------------------
def walls(p: Piece, ox0, oz0, ox1, oz1, h, sides=None, skip=(), y0=None, t=None, probe=True, batter=None):
    """rect_walls on the OUTER rectangle; returns the inner faces (ix0, iz0, ix1, iz1). Opening u per side, from the
    centre (cx, cz) of the rectangle: front u = x - cx, back u = cx - x, right u = cz - z, left u = z - cz."""
    t = p.style.wall_t if t is None else t
    p.rect_walls(ox0 + t / 2, oz0 + t / 2, ox1 - t / 2, oz1 - t / 2, h, t=t, sides=sides or {}, skip=skip, y0=y0,
                 probe=probe, batter=batter)
    return ox0 + t, oz0 + t, ox1 - t, oz1 - t


def part_x(p: Piece, z, xa, xb, h, doors=(), y0=None, t=0.2):
    """Partition along +x at z from xa to xb. doors: [(x, dict(Opening kwargs))]; its n (the `out` side) is +z."""
    mid = (xa + xb) / 2
    p.wall((xa, z), (xb, z), h, t=t, y0=y0, openings=[Opening(x - mid, **kw) for x, kw in doors], role="wall_in",
           probe=False)


def part_z(p: Piece, x, za, zb, h, doors=(), y0=None, t=0.2):
    """Partition along +z at x from za to zb. doors: [(z, dict(Opening kwargs))]; its n (the `out` side) is -x."""
    mid = (za + zb) / 2
    p.wall((x, za), (x, zb), h, t=t, y0=y0, openings=[Opening(z - mid, **kw) for z, kw in doors], role="wall_in",
           probe=False)


def door_steps(p: Piece, i0: int, t: float, margin: float = 0.2) -> None:
    """A half-height step outside every door portal made since portal index i0 whose sill stands on a plinth higher
    than the walker's 0.42 m step (eternian and ria plinths are 0.45 m): from the slab edge out 0.42 m."""
    y0 = p.y0
    if y0 <= 0.36:
        return
    for pd in p.portals[i0:]:
        if pd.get("kind") != "door" or abs(pd["pos"][1] - y0) > 0.02:
            continue
        ox, oz = math.sin(pd["yaw"]), math.cos(pd["yaw"])
        dist = t / 2 + margin + 0.21
        cx, cz = pd["pos"][0] + ox * dist, pd["pos"][2] + oz * dist
        w = pd["w"] + 0.7
        size = (w, y0 / 2, 0.42) if abs(oz) > 0.5 else (0.42, y0 / 2, w)
        p.box("plinth", (cx, y0 / 4, cz), size)


def loc(x, z, ry, lx, lz):
    """local (lx, lz) of a fitting at (x, z) turned by ry -> world (x, z) (rot_y convention of the kernel)."""
    c, s = math.cos(ry), math.sin(ry)
    return x + lx * c + lz * s, z - lx * s + lz * c


def paving(p: Piece, x0, z0, x1, z1) -> None:
    p.box("paving", ((x0 + x1) / 2, 0.03, (z0 + z1) / 2), (x1 - x0, 0.06, z1 - z0), collide=False)


def rf_arch(p: Piece, x: float, z: float, half: float, h: float = 2.75, axis: str = "x", y=None) -> None:
    """The Censorate RF / radiation assay arch (Ruling #109; ESPIONAGE-DIPLOMACY s4 'residual RF/radiation arches'):
    two iron pillars wound with bronze induction coils, a lintel with the pickup grid and three glazed insulator stacks.
    `half` is half the clear width; the walk lane passes between the pillars (not a fitting: it is fixed)."""
    y = p.y0 if y is None else y
    L = 2 * half + 0.6
    for s in (-1, 1):
        px, pz = (x + s * (half + 0.15), z) if axis == "x" else (x, z + s * (half + 0.15))
        p.box("metal", (px, y + h / 2, pz), (0.3, h, 0.4) if axis == "x" else (0.4, h, 0.3))
        for k in range(6):
            p.cyl("bronze", px, y + 0.45 + k * 0.33, pz, 0.27, 0.13, n=12, collide=False)
        p.box("metal", (px, y + 0.06, pz), (0.5, 0.12, 0.6) if axis == "x" else (0.6, 0.12, 0.5), collide=False)
    p.box("metal", (x, y + h + 0.15, z), (L, 0.3, 0.45) if axis == "x" else (0.45, 0.3, L))
    for k in range(-2, 3):            # the pickup grid under the lintel
        gx, gz = (x + k * half * 0.38, z) if axis == "x" else (x, z + k * half * 0.38)
        p.box("bronze", (gx, y + h - 0.12, gz), (0.04, 0.24, 0.36) if axis == "x" else (0.36, 0.24, 0.04), collide=False)
    for k in (-1, 0, 1):              # insulator stacks on the lintel
        ix, iz = (x + k * half * 0.7, z) if axis == "x" else (x, z + k * half * 0.7)
        p.lathe("glaze", [(0.0, 0.0), (0.11, 0.0), (0.11, 0.05), (0.07, 0.08), (0.12, 0.14), (0.07, 0.2), (0.12, 0.26),
                          (0.07, 0.32), (0.05, 0.4), (0.0, 0.42)], ix, y + h + 0.3, iz, n=10)
    # the cable down to the reading desk side
    p.tube("bronze", (x - (half + 0.3 if axis == "x" else 0.0), y + h + 0.1, z - (0.0 if axis == "x" else half + 0.3)),
           (x - (half + 0.55 if axis == "x" else 0.0), y + 1.1, z - (0.0 if axis == "x" else half + 0.55)), 0.025, n=5)


def steelyard_gantry(p: Piece, x: float, z: float, half: float, h: float = 2.8, y=None) -> None:
    """A timber weigh gantry across the passage (axis x): two posts, a head beam, a bronze steelyard beam hanging from
    it with its hook and the sliding poise, the scale pan chained to the hook (above the lane: head > 2.2 m)."""
    y = p.y0 if y is None else y
    for s in (-1, 1):
        p.box("timber", (x + s * (half + 0.12), y + h / 2, z), (0.24, h, 0.24))
        p.box("timber", (x + s * (half + 0.12), y + h - 0.35, z), (0.5, 0.12, 0.24), collide=False)
    p.box("timber", (x, y + h + 0.13, z), (2 * half + 0.6, 0.26, 0.3))
    p.tube("metal", (x - 0.3, y + h, z), (x - 0.3, y + 2.55, z), 0.02, n=4)
    p.box("bronze", (x - 0.1, y + 2.5, z), (1.8, 0.06, 0.06), collide=False)
    p.cyl("bronze", x + 0.55, y + 2.28, z, 0.07, 0.2, n=8, collide=False)
    p.tube("metal", (x - 0.75, y + 2.5, z), (x - 0.75, y + 2.25, z), 0.015, n=4)
    p.cyl("bronze", x - 0.75, y + 2.22, z, 0.26, 0.04, n=12, collide=False)


def chain(p: Piece, pts, link: float = 0.13, r: float = 0.025) -> None:
    """A chain of links along a polyline (each link a short bar, every other one turned)."""
    for (a, b) in zip(pts[:-1], pts[1:]):
        L = math.dist(a, b)
        n = max(1, int(L / link))
        for i in range(n):
            f0, f1 = i / n, (i + 0.85) / n
            pa = tuple(a[k] + (b[k] - a[k]) * f0 for k in range(3))
            pb = tuple(a[k] + (b[k] - a[k]) * f1 for k in range(3))
            p.tube("metal", pa, pb, r if i % 2 == 0 else r * 1.4, n=4 if i % 2 == 0 else 5)


def capstan(p: Piece, x: float, z: float, y=None, role: str = "bronze", r: float = 0.34) -> None:
    """A capstan / windlass drum on an iron base with four bars."""
    y = p.y0 if y is None else y
    with p.fitting("capstan"):
        p.cyl("metal", x, y, z, r + 0.16, 0.18, n=12)
        p.lathe(role, [(0.0, 0.0), (r, 0.0), (r * 0.8, 0.35), (r * 0.8, 0.7), (r, 0.95), (0.0, 0.95)], x, y + 0.18, z, n=14)
        for k in range(4):
            a = k * PI / 2 + 0.4
            p.tube("timber", (x, y + 1.0, z), (x + math.sin(a) * 1.0, y + 1.0, z + math.cos(a) * 1.0), 0.035, n=5)


def banner(p: Piece, x: float, z: float, ry: float, w: float = 1.2, h: float = 1.6, y=None, role: str = "fabric",
           pole_h: float = 2.9) -> None:
    """A band's standard on two poles (flat against local -z)."""
    y = p.y0 if y is None else y
    with p.fitting("banner"):
        for s in (-1, 1):
            px, pz = loc(x, z, ry, s * (w / 2 + 0.05), 0.0)
            p.cyl("timber", px, y, pz, 0.04, pole_h, n=6)
        a = loc(x, z, ry, -w / 2, 0.03)
        b = loc(x, z, ry, w / 2, 0.03)
        yt = y + pole_h - 0.15
        p.quad(role, [(a[0], yt, a[1]), (b[0], yt, b[1]), (b[0], yt - h, b[1]), (a[0], yt - h, a[1])])
        p.tube("timber", (a[0], yt + 0.02, a[1]), (b[0], yt + 0.02, b[1]), 0.03, n=5)


def notice_board(p: Piece, x: float, z: float, w: float, ry: float, y=None, n: int = 10, role: str = "cloth") -> None:
    """A plank board of pinned notices against a wall (its back at local -z)."""
    y = p.y0 if y is None else y
    with p.fitting("notice board"):
        c = loc(x, z, ry, 0.0, 0.03)
        p.box("plank", (c[0], y + 1.65, c[1]), (w, 1.3, 0.05), ry=ry)
        for k in range(n):
            lx = -w / 2 + 0.25 + (w - 0.5) * ((k * 7) % n) / max(1, n - 1)
            ly = 1.2 + 0.85 * ((k * 3) % 4) / 3.0
            q = loc(x, z, ry, lx, 0.065)
            p.box(role, (q[0], y + ly, q[1]), (0.24, 0.32, 0.012), ry=ry + 0.04 * ((k % 3) - 1), collide=False)


def bell_frame(p: Piece, x: float, z: float, y=None) -> None:
    """The muster bell in a timber frame (axis x)."""
    y = p.y0 if y is None else y
    with p.fitting("muster bell"):
        for s in (-1, 1):
            p.box("timber", (x + s * 0.8, y + 1.6, z), (0.2, 3.2, 0.2))
            p.box("timber", (x + s * 0.8, y + 0.1, z), (0.3, 0.2, 0.9), collide=False)
        p.box("timber", (x, y + 3.25, z), (1.9, 0.22, 0.24))
        p.lathe("bronze", [(0.0, 0.0), (0.34, 0.0), (0.33, 0.06), (0.26, 0.3), (0.2, 0.55), (0.12, 0.62), (0.0, 0.64)],
                x, y + 2.45, z, n=16)
        p.tube("metal", (x, y + 3.14, z), (x, y + 3.05, z), 0.03, n=4)


def standard_post(p: Piece, x: float, z: float, y=None, h: float = 6.0, role: str = "fabric") -> None:
    """The standard's socket in the court: a stone socket block, the pole, the crossbar and the hanging standard."""
    y = p.y0 if y is None else y
    with p.fitting("standard"):
        p.box("trim", (x, y + 0.25, z), (0.7, 0.5, 0.7))
        p.cyl("timber", x, y + 0.5, z, 0.07, h - 0.5, n=8)
        p.tube("timber", (x - 0.75, y + h - 0.3, z), (x + 0.75, y + h - 0.3, z), 0.035, n=5)
        p.quad(role, [(x - 0.7, y + h - 0.32, z + 0.02), (x + 0.7, y + h - 0.32, z + 0.02), (x + 0.7, y + h - 2.1, z + 0.02),
                      (x - 0.7, y + h - 2.1, z + 0.02)])
        p.sphere("bronze", (x, y + h + 0.08, z), 0.12, n=8)


def booth(p: Piece, x: float, z: float, ry: float, role: str) -> None:
    """A band's hiring booth: a counter facing local +z, the band's standard behind it on two poles."""
    p.counter(x, z, 1.8, 0.6, 1.0, ry=ry)
    bx, bz = loc(x, z, ry, 0.0, -1.35)
    banner(p, bx, bz, ry, w=1.3, h=1.5, role=role)
    sx, sz = loc(x, z, ry, 0.0, -0.75)
    p.bench(sx, sz, 1.2, 0.36, 0.45, ry=ry)


def tally_press(p: Piece, x: float, z: float, y=None) -> None:
    """The forged-tally intaglio press (BT-02 'carves forged_tally amber seals'): a screw press on a block bench."""
    y = p.y0 if y is None else y
    with p.fitting("tally press"):
        p.box("plank", (x, y + 0.45, z), (1.2, 0.9, 0.8))
        for s in (-1, 1):
            p.box("timber", (x + s * 0.5, y + 0.9 + 0.55, z), (0.14, 1.1, 0.2))
        p.box("timber", (x, y + 2.05, z), (1.3, 0.2, 0.3))
        p.cyl("bronze", x, y + 1.3, z, 0.06, 0.75, n=10, collide=False)
        p.box("metal", (x, y + 1.25, z), (0.7, 0.08, 0.5), collide=False)
        p.tube("bronze", (x - 0.6, y + 1.8, z), (x + 0.6, y + 1.8, z), 0.03, n=6)
        for k in range(5):            # amber tally blanks on the bed
            p.box("band", (x - 0.4 + k * 0.2, y + 0.93, z + 0.25), (0.12, 0.04, 0.18), collide=False)


def veranda_posts(p: Piece, xs, zs, h: float, role: str = "timber", s: float = 0.22) -> None:
    """Lacquered posts under an eave (with a bracket block at the head)."""
    for x in xs:
        for z in zs:
            p.box(role, (x, h / 2, z), (s, h, s))
            p.box(role, (x, h - 0.12, z), (s * 2.2, 0.16, s * 1.2), collide=False)


def well(p: Piece, x: float, z: float, role: str = "trim") -> None:
    with p.fitting("well"):
        p.lathe(role, [(0.6, 0.0), (0.75, 0.0), (0.75, 0.8), (0.6, 0.8), (0.6, 0.0)], x, 0.0, z, n=16)
        p._collide_box((x, 0.4, z), (1.5, 0.8, 1.5), None)
        p.cyl("liquid", x, 0.0, z, 0.6, 0.5, n=16, collide=False)
        for s in (-1, 1):
            p.box("timber", (x + s * 0.78, 1.0, z), (0.12, 2.0, 0.12), collide=False)
        p.box("timber", (x, 2.0, z), (1.8, 0.12, 0.14), collide=False)
        p.cyl("plank", x - 0.3, 1.2, z, 0.14, 0.3, n=8, collide=False)


# ----------------------------------------------------------------------------------------------------------------------
# 1. Eternian quarantine fondaco
# ----------------------------------------------------------------------------------------------------------------------
def et_quarantine_fondaco() -> Piece:
    st = style("eternian")
    src = (f"{KRA} s3.5 (et_quarantine_fondaco); {CS} Rulings #76 (quarantine gates), #109 (Censorate RF/rad arches, "
           "customs search), #111 (closed-interior fondacos: Farport / Palewharf / Bastion); "
           "core/region/ESPIONAGE-DIPLOMACY-SCOPE.md s1.1 Tier B")
    p = Piece("et_quarantine_fondaco", st, "fondaco", src, name="Censorate quarantine fondaco", family="fondaco",
              types=["fondaco", "quarantine_gate", "customs_house", "bonded_warehouse"], wealth=0.7)
    p.io = {"ruling": "Rulings #76, #109, #111 (CONTINENTAL-SCOPE)",
            "inputs": ["foreign_goods", "foreign_factors", "travellers", "diplomatic_pouch", "lime", "soap", "medicine",
                       "spirits"],
            "outputs": ["cleared_goods", "bonded_goods", "quarantine_releases", "seized_contraband", "customs_receipts",
                        "escrow_receipts"],
            "station": "rf_rad_arch"}
    p.meta["seats"] = ["Farport (248,585)", "Palewharf (565,604)", "Bastion (536,627)"]
    t = st.wall_t
    pl = 0.2
    # plinths: gatehouse G, side ranges L and R, back range B
    p.ground_slab(-5 - pl, 7 - pl, 5 + pl, 13 + pl)
    p.ground_slab(-15 - pl, -13 - pl, -8 + pl, 13 + pl)
    p.ground_slab(8 - pl, -13 - pl, 15 + pl, 13 + pl)
    y0 = p.ground_slab(-5.5 - pl, -13 - pl, 5.5 + pl, -7 + pl)
    # court paving (court and the four pockets beside the gatehouse and the back range)
    paving(p, -7.8, -6.8, 7.8, 6.8)
    for s in (-1, 1):
        paving(p, min(s * 7.8, s * 5.2), 6.8, max(s * 7.8, s * 5.2), 12.76)
        paving(p, min(s * 7.8, s * 5.7), -12.76, max(s * 7.8, s * 5.7), -6.8)

    # ---- G: the Censorate gatehouse and inspection hall (the only way in) ----
    hg = 4.6
    i0 = len(p.portals)
    walls(p, -5, 7, 5, 13, hg, sides={
        "front": [Opening(0.0, kind="door", w=2.4, h=3.0, pair=True, style="banded", approach=2.6, inside=1.6),
                  Opening(-3.3, kind="window", grille=True), Opening(3.3, kind="window", grille=True)],
        "back": [Opening(0.0, kind="door", w=2.4, h=3.0, pair=True, style="banded", approach=2.4, inside=1.6)],
        "left": [Opening(0.0, kind="window", grille=True)], "right": [Opening(0.0, kind="window", grille=True)]})
    door_steps(p, i0, t, pl)
    rf_arch(p, 0.0, 9.9, 1.3, h=2.8)
    p.counter(-3.3, 10.0, 3.0, 0.65, 1.05, ry=PI / 2, grille=True)        # the inspection counter (clients at +x)
    p.desk(-4.15, 8.3, 1.0, 0.6, ry=PI / 2)
    p.tube("bronze", (-4.45, y0 + 1.0, 11.6), (-4.45, y0 + hg - 0.05, 11.6), 0.07, n=8)   # pneumatic dossier tube
    p.table(3.3, 10.6, 1.6, 0.8, ry=PI / 2)                               # assay bench with its balance
    p.lathe("bronze", [(0.0, 0.0), (0.1, 0.0), (0.03, 0.05), (0.03, 0.45), (0.0, 0.47)], 3.3, y0 + 0.76, 10.6, n=8)
    p.box("bronze", (3.3, y0 + 1.22, 10.6), (0.04, 0.03, 0.6), collide=False)
    p.strongbox(4.1, 8.0, s=0.7)                                          # Faraday coffers (lead and copper lined)
    p.strongbox(3.1, 7.95, s=0.6)
    for (bx, bz) in ((4.1, 8.0), (3.1, 7.95)):
        p.box("bronze", (bx, y0 + 0.2, bz), (0.74, 0.04, 0.5), collide=False)
    p.bench(-2.4, 7.75, 2.0, 0.42, 0.45, ry=0.0, back=True)
    p.room("censorate_inspection_hall", -4.7, 7.3, 4.7, 12.7, y0, y0 + hg - 0.05, fixtures=2)
    p.roof_hip(-5, 7, 5, 13, y0 + hg)

    # ---- L: bonded warehouse (ground), foreign factors' lodging (upper), gallery on the court ----
    h1, h2 = 3.6, 3.2
    fy = y0 + h1
    i0 = len(p.portals)
    ix0, iz0, ix1, iz1 = walls(p, -15, -13, -8, 13, h1, sides={
        "right": [Opening(4.0, kind="door", w=2.2, pair=True, style="banded"), Opening(-9.5, kind="door"),
                  Opening(-2.0, kind="window"), Opening(10.0, kind="window")],
        "left": [Opening(z, kind="window", grille=True, sill=1.8, h=0.8) for z in (-10.0, -5.0, 0.0)],
        "front": [Opening(0.0, kind="window", grille=True)], "back": [Opening(0.0, kind="window", grille=True)]},
        batter=0.0)
    door_steps(p, i0, t, pl)
    part_x(p, 4.0, ix0, ix1, h1, doors=[(-11.5, dict(kind="door", approach=1.6, inside=1.6))])
    sr = p.stairs(-14.0, 12.2, "-z", 1.0, y0, fy)
    hole = sr["hole"]
    p.floor(ix0, iz0, ix1, iz1, fy, holes=[hole])
    p.balustrade((hole[2], hole[1]), (hole[2], hole[3]), fy)
    p.balustrade((hole[0] + 0.05, hole[3]), (hole[2], hole[3]), fy)
    walls(p, -15, -13, -8, 13, h2, y0=fy, probe=False, batter=0.0, sides={
        "right": [Opening(0.0, kind="door", approach=0.75, inside=1.6), Opening(-6.0, kind="window"),
                  Opening(6.0, kind="window"), Opening(-10.0, kind="window")],
        "left": [Opening(z, kind="window", shutters=True) for z in (-9.0, -3.0, 3.0, 9.0)],
        "front": [Opening(0.0, kind="window")], "back": [Opening(0.0, kind="window")]})
    p.gallery((-8.0, 6.2), (-8.0, -6.2), fy, depth=1.15)
    # warehouse: bonded goods in rows, the Amber-Seal bond chest; aisle on the cargo door
    for z in (-11.8, -9.6, -7.4):
        p.crates(-14.0, z, n=4)
        p.crates(-10.0, z, n=3)
    p.sacks(-13.9, -1.6, n=6)
    for z in (0.6, 1.5, 2.4):
        p.barrel(-9.0, z)
    p.strongbox(-13.6, 3.2, s=0.7)
    p.room("bonded_warehouse", ix0, iz0, ix1, 3.9, y0, fy - 0.2, fixtures=3)
    # factors' hall (stair up)
    p.desk(-11.0, 11.8, 1.4, 0.7, ry=PI)
    p.shelves(-8.5, 7.0, 1.8, 0.4, 2.0, ry=-PI / 2, goods="ledgers")
    p.bench(-13.4, 4.45, 1.6, 0.42, 0.45, back=True)
    p.room("factors_hall", ix0, 4.1, ix1, iz1, y0, fy - 0.2, fixtures=1)
    # lodging upstairs: beds along the street wall, chests, a table
    for z in (-11.5, -8.8, -6.1, -3.4, -0.7, 2.0):
        p.bed(-13.6, z, ry=PI / 2, y=fy)
        p.chest(-11.9, z, ry=PI / 2, y=fy)
    p.table(-10.0, 4.5, 1.6, 0.8, ry=PI / 2, y=fy)
    p.room("factors_lodging", ix0, iz0, ix1, iz1, fy, fy + h2 - 0.05, fixtures=3)
    p.roof_hip(-15, -13, -8, 13, fy + h2)

    # ---- R: Amber-Seal escrow room (front) and the consul's audience room (back) ----
    hr = 4.2
    i0 = len(p.portals)
    ix0, iz0, ix1, iz1 = walls(p, 8, -13, 15, 13, hr, sides={
        "left": [Opening(5.0, kind="door"), Opening(-5.0, kind="door", w=1.8, pair=True),
                 Opening(-10.0, kind="window"), Opening(0.0, kind="window"), Opening(10.0, kind="window")],
        "right": [Opening(9.0, kind="door", style="iron"), Opening(3.0, kind="window", grille=True),
                  Opening(-8.0, kind="window", grille=True)],
        "front": [Opening(0.0, kind="window", grille=True)], "back": [Opening(0.0, kind="window")]})
    door_steps(p, i0, t, pl)
    part_x(p, 3.0, ix0, ix1, hr, doors=[(13.2, dict(kind="door", approach=1.6, inside=1.6))])
    p.counter(11.4, 7.6, 4.0, 0.65, 1.05, ry=PI, grille=True)
    p.strongbox(13.9, 11.9, s=0.7)
    p.strongbox(12.9, 12.0, s=0.6)
    p.shelves(10.0, 12.45, 2.4, 0.4, 2.1, ry=PI, goods="ledgers")
    p.desk(10.3, 10.0, 1.4, 0.7, ry=PI)
    p.room("amber_seal_escrow", ix0, 3.1, ix1, iz1, y0, y0 + hr - 0.05, fixtures=1)
    p.dais(11.5, -11.2, 4.0, 2.2, h=0.45)
    p.bench(11.5, -11.6, 2.2, 0.5, 0.48, y=y0 + 0.45, back=True)
    p.table(12.2, -6.0, 2.4, 1.0)
    p.bench(12.2, -6.85, 2.2, back=True, ry=PI)
    p.bench(12.2, -5.15, 2.2, back=True)
    p.bench(8.75, -9.6, 2.0, ry=PI / 2, back=True)
    p.bench(8.75, -1.5, 2.0, ry=PI / 2, back=True)
    p.rug(11.5, -8.8, 3.0, 2.0)
    p.room("consul_audience", ix0, iz0, ix1, 2.9, y0, y0 + hr - 0.05, fixtures=2)
    p.roof_hip(8, -13, 15, 13, y0 + hr)
    veranda_posts(p, [7.25], [-6.5, -2.0, 2.0, 6.5], y0 + hr - 0.75 * math.tan(math.radians(st.pitch_deg)) - 0.03)

    # ---- B: quarantine ward and the lime fumigation room ----
    hb = 3.4
    i0 = len(p.portals)
    ix0, iz0, ix1, iz1 = walls(p, -5.5, -13, 5.5, -7, hb, sides={
        "front": [Opening(-2.0, kind="door"), Opening(3.2, kind="door"), Opening(-4.3, kind="window")],
        "back": [Opening(2.5, kind="window", grille=True), Opening(-2.5, kind="window", grille=True)],
        "left": [Opening(0.0, kind="window", grille=True)], "right": [Opening(0.0, kind="window", grille=True)]})
    door_steps(p, i0, t, pl)
    part_z(p, 1.15, iz0, iz1, hb, doors=[(-8.3, dict(kind="door", approach=1.6, inside=1.6))])
    for x in (-4.5, -3.2, -1.9, -0.6):
        p.bed(x, -11.6, w=0.85)
    p.shelves(-0.4, -7.55, 1.4, 0.35, 1.8, ry=PI, goods="jars")
    p.room("quarantine_ward", ix0, iz0, 1.05, iz1, y0, y0 + hb - 0.05, fixtures=2)
    p.pit(3.3, -11.9, 1.6, 1.0, 0.6)                                          # the lime pit
    p.furnace(4.35, -9.4, 1.3, 1.1, 1.6, ry=-PI / 2)                          # the sulphur fumigation stove
    p.sacks(1.6, -10.8, n=4)
    p.room("fumigation_room", 1.25, iz0, ix1, iz1, y0, y0 + hb - 0.05, fixtures=1)
    p.roof_hip(-5.5, -13, 5.5, -7, y0 + hb)
    veranda_posts(p, [-4.0, 0.0, 4.0], [-6.25], y0 + hb - 0.75 * math.tan(math.radians(st.pitch_deg)) - 0.03)

    # ---- compound walls closing the pockets, court furniture ----
    for (a, b) in (((-8.0, 12.88), (-5.0, 12.88)), ((5.0, 12.88), (8.0, 12.88)),
                   ((-5.5, -12.88), (-8.0, -12.88)), ((8.0, -12.88), (5.5, -12.88))):
        p.wall(a, b, 3.2, t=0.24, y0=0.0)
        p.box("trim", ((a[0] + b[0]) / 2, 3.26, a[1]), (abs(b[0] - a[0]), 0.12, 0.34), collide=False)
    well(p, 0.0, 0.5)
    p.trough(-6.2, 11.6, 1.4, ry=PI / 2)
    p.room("court", -7.8, -6.8, 7.8, 6.8, 0.0, 3.0, enclosed=False, fixtures=0)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 2. Port quarantine lock
# ----------------------------------------------------------------------------------------------------------------------
def pk_quarantine_lock() -> Piece:
    st = style("port")
    src = (f"{KRA} s5 Wave 3 no. 5 (port: pk_quarantine_lock); {CS} Ruling #76 (quarantine gates and blight shocks); "
           "core/region/CONTRABAND-LAW-PENAL-SCOPE.md (customs places: quarantine_lock)")
    p = Piece("pk_quarantine_lock", st, "quarantine_lock", src, name="Harbour quarantine lock", family="quarantine_lock",
              types=["quarantine_lock", "customs_lock_house"], wealth=0.45)
    p.io = {"ruling": "Ruling #76 (CONTINENTAL-SCOPE)",
            "inputs": ["ships_in_quarantine", "crews", "suspect_cargo", "lime", "soap", "medicine", "spirits", "sulphur"],
            "outputs": ["cleared_cargo", "quarantine_releases", "burned_blight_goods", "lock_tolls"],
            "station": "fumigation_shed"}
    t = st.wall_t
    y0 = p.ground_slab(-10.2, -6.2, 10.2, 10.2)          # shed, ward and the quay apron (front)
    # ---- the fumigation and inspection shed ----
    hs = 5.2
    ix0, iz0, ix1, iz1 = walls(p, -10, -6, 2, 6, hs, skip=("right",), sides={
        "front": [Opening(0.0, kind="door", w=3.0, h=3.4, pair=True, style="banded"),
                  Opening(-4.3, kind="window", grille=True), Opening(4.2, kind="window", grille=True)],
        "back": [Opening(3.0, kind="door"), Opening(-2.0, kind="window", grille=True)],
        "left": [Opening(-3.0, kind="window", grille=True, sill=1.8), Opening(3.0, kind="window", grille=True, sill=1.8)]})
    p.pit(-8.5, -3.6, 1.6, 1.2, 0.7)
    p.pit(-5.5, -3.6, 1.6, 1.2, 0.7)
    p.furnace(-9.0, 2.6, 1.6, 1.4, 1.9, ry=PI / 2)
    p.table(-2.0, -2.6, 2.0, 1.0)
    p.crates(-2.6, -2.9, n=2, y=y0 + 0.76, s=0.5)
    p.table(-1.4, 2.2, 2.0, 1.0)
    p.counter(-6.4, 2.4, 1.8, 0.6, 1.0, ry=0.0)
    p.lathe("bronze", [(0.0, 0.0), (0.12, 0.0), (0.03, 0.05), (0.03, 0.5), (0.0, 0.52)], -6.4, y0 + 1.0, 2.4, n=8)
    p.rack(-9.4, -0.6, 1.6, 1.8, ry=PI / 2, hangs="cloth")
    p.sacks(-4.2, -5.2, n=4)
    p.room("fumigation_shed", ix0, iz0, 2.0, iz1, y0, y0 + hs - 0.05, fixtures=3)
    # canopy over the cargo door
    p.box("trim", (-4.0, y0 + 4.05, 7.1), (4.4, 0.1, 2.2), rot=K.rot_x(0.12))
    for x in (-5.9, -2.1):
        p.box("metal", (x, y0 + 3.85, 6.4), (0.08, 0.08, 0.8), rot=K.rot_x(-0.7), collide=False)
    # ---- the ward block: quarantine ward + dispensary (ground), lock-keeper's control room (upper) ----
    h1, h2 = 3.4, 3.0
    fy = y0 + h1
    ix0, iz0, ix1, iz1 = walls(p, 2, -6, 10, 6, h1, batter=0.0, sides={
        "front": [Opening(0.0, kind="door"), Opening(2.4, kind="window", grille=True),
                  Opening(-2.4, kind="window", grille=True)],
        "left": [Opening(-3.5, kind="door", approach=2.4, inside=1.8)],
        "right": [Opening(-3.0, kind="window", grille=True), Opening(3.0, kind="window", grille=True)],
        "back": [Opening(-2.0, kind="window", grille=True), Opening(2.0, kind="window", grille=True)]})
    part_x(p, 1.5, ix0, ix1, h1, doors=[(8.9, dict(kind="door", approach=1.6, inside=1.6))])
    sr = p.stairs(3.2, 2.1, "+x", 1.0, y0, fy)
    hole = sr["hole"]
    p.floor(ix0, iz0, ix1, iz1, fy, holes=[hole])
    p.balustrade((hole[0], hole[3]), (hole[2], hole[3]), fy)
    p.balustrade((hole[0], hole[1] + 0.05), (hole[0], hole[3]), fy)
    for x in (5.5, 7.0, 8.5):
        p.bunk(x, -4.6)
    p.shelves(4.0, -5.5, 1.4, 0.35, 1.8, goods="jars")
    p.table(5.6, -1.0, 1.6, 0.8)
    p.room("quarantine_ward", ix0, iz0, ix1, 1.4, y0, fy - 0.2, fixtures=2)
    p.shelves(9.5, 4.3, 2.0, 0.4, 2.0, ry=-PI / 2, goods="jars")
    p.crates(2.9, 4.9, n=3, s=0.5)
    p.barrel(3.0, 3.6)
    p.room("dispensary", ix0, 1.6, ix1, iz1, y0, fy - 0.2, fixtures=1)
    walls(p, 2, -6, 10, 6, h2, y0=fy, probe=False, batter=0.0, sides={
        "front": [Opening(u, kind="window") for u in (-2.6, 0.0, 2.6)],
        "back": [Opening(u, kind="window") for u in (-2.0, 2.0)],
        "right": [Opening(u, kind="window") for u in (-3.0, 0.0, 3.0)]})
    p.desk(6.0, 5.0, 2.0, 0.8, ry=PI, y=fy)                        # the gate-control desk under the quay windows
    for k in range(4):
        p.box("metal", (5.3 + k * 0.45, fy + 1.0, 5.25), (0.05, 0.5, 0.05), rot=K.rot_x(0.3), collide=False)
    p.bunk(8.9, -4.5, y=fy)
    p.table(5.0, -2.0, 1.6, 0.9, y=fy)
    p.lathe("bronze", [(0.0, 0.0), (0.22, 0.0), (0.2, 0.05), (0.15, 0.25), (0.06, 0.34), (0.0, 0.35)], 9.4, fy + 1.6, 0.0, n=12)
    p.room("lock_control_room", ix0, iz0, ix1, iz1, fy, fy + h2 - 0.05, fixtures=2)
    # roofs: the shed's against the taller ward block
    p.roof_flat(-10, -6, 2, 6, y0 + hs, parapet_sides=("front", "back", "left"))
    p.roof_flat(2, -6, 10, 6, fy + h2)
    # ---- quay apron: lock-gate capstans, bollards, a container, the quarantine mast ----
    p.box("trim", (-7.5, y0 + 1.3, 8.6), (4.6, 2.6, 2.4))                  # a sealed container awaiting release
    capstan(p, 2.5, 9.0, role="metal")
    capstan(p, 8.5, 9.0, role="metal")
    for x in (-1.5, 5.5):
        p.cyl("metal", x, y0, 9.8, 0.18, 0.6, n=10)
        p.cyl("metal", x, y0 + 0.6, 9.8, 0.24, 0.08, n=10, collide=False)
    p.cyl("timber", 9.6, y0, 7.0, 0.09, 7.5, n=8)
    p.tube("timber", (9.6, y0 + 6.8, 7.0), (8.4, y0 + 6.8, 7.0), 0.04, n=5)
    p.quad("cloth", [(9.5, y0 + 6.75, 7.0), (8.45, y0 + 6.75, 7.0), (8.45, y0 + 5.95, 7.0), (9.5, y0 + 5.95, 7.0)])
    p.non_structural.add("cloth")
    p.room("quay_apron", -10.0, 6.3, 10.0, 10.0, y0, y0 + 3.0, enclosed=False, fixtures=0)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 3/4. Customs lock-houses (KCANAL lock-keeper pavilion + assay arch + chain boom)
# ----------------------------------------------------------------------------------------------------------------------
def lock_house(key: str, culture: str, name: str, rf: bool, roof: str, src: str, seats) -> Piece:
    st = style(culture)
    p = Piece(key, st, "customs_lock_house", src, name=name, family="customs_lock_house",
              types=["customs_lock_house", "canal_lock", "toll_house"], wealth=0.55)
    p.io = {"ruling": "Rulings #105, #109, #113 (CONTINENTAL-SCOPE); ALL-BUILDS-REBUILD-PLAN Queue 3 row 1",
            "inputs": ["barges", "convoy_cargo", "lock_tolls", "tonnage_dues"],
            "outputs": ["cleared_barges", "toll_receipts", "seized_contraband", "kcons_repair_bill"],
            "station": "assay_arch" if rf else "weigh_gantry",
            "hooks": ["KCANAL queue/toll", "KCONS sabotage (chain boom, gate windlass)"]}
    p.meta["seats"] = list(seats)
    t = st.wall_t
    pl = 0.2
    y0 = p.ground_slab(-7 - pl, -7.6, 7 + pl, 5 + pl)              # the house and the quay apron behind it (canal side)
    h = 4.3
    i0 = len(p.portals)
    ix0, iz0, ix1, iz1 = walls(p, -7, -3, 7, 5, h, sides={
        "front": [Opening(-4.4, kind="door", style="banded"), Opening(0.0, kind="arch", w=2.8, h=3.0, inside=1.4),
                  Opening(4.4, kind="window", grille=True)],
        "back": [Opening(0.0, kind="arch", w=2.8, h=3.0, inside=1.4), Opening(-3.0, kind="door"),
                 Opening(4.4, kind="window", grille=True)],
        "left": [Opening(0.0, kind="window", grille=True)], "right": [Opening(0.0, kind="window", grille=True)]})
    door_steps(p, i0, t, pl)
    part_z(p, -1.9, iz0, iz1, h, doors=[(-0.5, dict(kind="door", out=-1, approach=1.4, inside=1.6))])
    # (part_z's n, the `out` side, is -x: the office door walks out=-1 from the passage; the seizure room's out=1)
    part_z(p, 1.9, iz0, iz1, h, doors=[(2.6, dict(kind="door", out=1, approach=1.4, inside=1.6))])
    # ---- toll office ----
    p.counter(-4.6, 1.0, 3.2, 0.6, 1.05, ry=0.0, grille=True)
    p.strongbox(-6.0, -2.0, s=0.7)
    p.shelves(-6.45, -0.9, 1.8, 0.4, 2.0, ry=PI / 2, goods="ledgers")
    p.desk(-5.0, -1.4, 1.2, 0.6, ry=PI)
    p.bench(-6.0, 4.4, 1.2, ry=PI)
    p.room("toll_office", ix0, iz0, -2.0, iz1, y0, y0 + h - 0.05, fixtures=1)
    # ---- assay passage ----
    if rf:
        rf_arch(p, 0.0, 1.0, 1.25, h=2.75)
    else:
        steelyard_gantry(p, 0.0, 1.0, 1.35, h=2.8)
    p.room("assay_passage", -1.8, iz0, 1.8, iz1, y0, y0 + h - 0.05, fixtures=1)
    # ---- seizure room: cage, Faraday coffers, assay table ----
    p.cell_front((3.9, -0.6), (ix1, -0.6), 2.4, gate_u=0.5, gate_w=0.9, cell="seized_goods")
    p.cell_front((3.9, iz0), (3.9, -0.6), 2.4, gate_u=0.0, gate_w=0.8, cell="seized_goods_side")
    p.crates(5.2, -2.0, n=3, s=0.55)
    p.barrel(6.3, -1.3)
    p.table(5.0, 1.0, 1.6, 0.8, ry=PI / 2)
    p.strongbox(6.2, 3.8, s=0.7)
    p.strongbox(5.3, 4.2, s=0.6)
    for (bx, bz) in ((6.2, 3.8), (5.3, 4.2)):
        p.box("bronze", (bx, y0 + 0.2, bz), (0.74, 0.04, 0.5), collide=False)
    p.room("seizure_room", 2.0, iz0, ix1, iz1, y0, y0 + h - 0.05, fixtures=1)
    if roof == "hip":
        p.roof_hip(-7, -3, 7, 5, y0 + h)
    else:
        p.roof_gable(-7, -3, 7, 5, y0 + h, axis="x")
        p.band(-7, -3, 7, 5, y0 + h - 0.42, 0.24)
    # ---- quay apron: chain boom (piers, chain, capstan), gate windlass, bollards, kerb ----
    p.box("trim", (0.0, y0 + 0.1, -7.45), (14.4, 0.2, 0.3))
    for s in (-1, 1):
        x = s * 6.3
        p.box("trim", (x, y0 + 1.3, -6.8), (0.9, 2.6, 0.9))
        p.box("trim", (x, y0 + 2.68, -6.8), (1.1, 0.16, 1.1), collide=False)
        p.cyl("metal", x, y0 + 2.76, -6.8, 0.16, 0.3, n=10, collide=False)
    capstan(p, -3.6, -5.6, role="bronze")
    # the boom chain: capstan drum -> over the left pier's sheave -> down the pier's canal face to the water
    chain(p, [(-3.6, y0 + 0.75, -5.6), (-5.0, y0 + 1.9, -6.3), (-6.3, y0 + 2.95, -6.8), (-6.3, y0 + 2.9, -7.72),
              (-6.3, 0.06, -7.72)])
    chain(p, [(6.3, y0 + 2.95, -6.8), (6.3, y0 + 2.9, -7.72), (6.3, 0.06, -7.72)])
    capstan(p, 4.6, -6.2, role="bronze", r=0.28)                     # the miter-gate windlass
    for x in (-1.6, 1.8):
        p.cyl("metal", x, y0 + 0.2, -7.45, 0.14, 0.5, n=10)
    p.room("quay_apron", -7.0, -7.5, 7.0, -3.0, y0, y0 + 3.0, enclosed=False, fixtures=0)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 5. Ria black-tally cellar
# ----------------------------------------------------------------------------------------------------------------------
def ra_black_tally_cellar() -> Piece:
    st = style("ria")
    src = (f"{KRA} s3.5 (ra_black_tally_cellar); {CS} Ruling #108 (Black-Tally / Weeping-Lotus syndicate); "
           "core/region/CONTRABAND-LAW-PENAL-SCOPE.md s1.2 BT-01..12 (BT-02 Ria Sound floodable cellar, forged_tally); "
           "settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3 row 7")
    p = Piece("ra_black_tally_cellar", st, "black_tally_den", src, name="Black-Tally cellar and tally press",
              family="black_tally_den", types=["black_tally_den", "smuggler_cellar", "safe_house"], wealth=0.55)
    p.io = {"ruling": "Ruling #108 (CONTINENTAL-SCOPE); CONTRABAND-LAW-PENAL-SCOPE s1.1-1.2 (BT-01..12)",
            "inputs": ["ria_amber_blanks", "nephrite_jade", "weeping_sap", "shroud_venom", "narcotics", "superconductors",
                       "bribes"],
            "outputs": ["forged_tally", "fenced_contraband", "safe_house_beds", "smuggled_cargo"],
            "station": "tally_press"}
    t = st.wall_t
    pl = 0.2
    y0 = p.ground_slab(-8 - pl, -6.5 - pl, 8 + pl, 6.5 + pl)
    h1, h2 = 3.4, 3.2
    fy = y0 + h1
    i0 = len(p.portals)
    ix0, iz0, ix1, iz1 = walls(p, -8, -6.5, 8, 6.5, h1, batter=0.0, sides={
        "front": [Opening(-4.6, kind="door", style="banded"), Opening(-2.6, kind="window", shutters=True),
                  Opening(2.0, kind="window", grille=True, sill=2.1, h=0.7), Opening(5.5, kind="window", grille=True,
                                                                                   sill=2.1, h=0.7)],
        "back": [Opening(-2.5, kind="door", w=2.2, h=2.6, pair=True, style="banded"),
                 Opening(4.0, kind="window", grille=True, sill=2.1, h=0.7)],
        "left": [Opening(-2.0, kind="window", grille=True, sill=2.1, h=0.7)],
        "right": [Opening(2.0, kind="window", grille=True, sill=2.1, h=0.7)]})
    door_steps(p, i0, t, pl)
    part_x(p, 1.5, ix0, ix1, h1, doors=[(-4.6, dict(kind="door", approach=1.6, inside=1.6)),
                                        (4.5, dict(kind="door", out=-1, approach=1.6, inside=1.6, style="iron"))])
    part_z(p, -1.5, 1.6, iz1, h1)
    sr = p.stairs(-7.0, -5.6, "+z", 1.0, y0, fy)
    hole = sr["hole"]
    p.floor(ix0, iz0, ix1, iz1, fy, holes=[hole])
    p.balustrade((hole[2], hole[1]), (hole[2], hole[3]), fy)
    p.balustrade((hole[0] + 0.05, hole[1]), (hole[2], hole[1]), fy)
    # ---- the undercroft (smuggling cellar), water gate on the back ----
    for x in (-2.0, 5.5):
        p.pillar(x, -2.3, h1, r=0.25, square=True)
    # the beam over the pillars, stopped at the stair well (it crossed the flight at head height)
    p.box("timber", ((hole[2] + ix1) / 2, fy - 0.3, -2.3), (ix1 - hole[2], 0.26, 0.3), collide=False)
    if hole[0] - ix0 > 0.1:
        p.box("timber", ((ix0 + hole[0]) / 2, fy - 0.3, -2.3), (hole[0] - ix0, 0.26, 0.3), collide=False)
    for (bx, bz) in ((6.6, -5.4), (5.8, -5.4), (6.6, -4.6), (7.0, -3.6)):
        p.barrel(bx, bz, r=0.36, h=1.0)                                   # false-bottom casks
    p.crates(-4.6, -5.4, n=4)
    p.sacks(0.4, -5.5, n=4)
    p.shelves(7.45, -1.0, 1.6, 0.35, 1.8, ry=-PI / 2, goods="jars")      # weeping-sap phials
    p.chest(-1.0, -0.4, ry=0.0)
    p.room("undercroft", ix0, iz0, ix1, 1.4, y0, fy - 0.2, fixtures=2)
    # ---- the chandler's front shop (the cover) ----
    p.counter(-2.45, 3.8, 2.4, 0.6, 1.0, ry=-PI / 2)
    p.shelves(-7.45, 4.0, 2.6, 0.4, 2.0, ry=PI / 2, goods="jars")
    p.barrel(-7.0, 2.2)
    p.rack(-6.4, 5.7, 1.2, 1.6, ry=PI, hangs="cloth")
    p.room("chandlers_shop", ix0, 1.6, -1.6, iz1, y0, fy - 0.2, fixtures=1)
    # ---- the hidden tally press room ----
    tally_press(p, 2.6, 4.8)
    p.table(6.3, 4.4, 1.6, 0.8, ry=PI / 2)
    for k in range(4):
        p.box("band", (6.2, y0 + 0.8, 3.8 + k * 0.35), (0.1, 0.05, 0.16), collide=False)
    p.pigeonholes(-1.15, 3.6, 1.6, 1.2, ry=PI / 2)
    p.strongbox(0.2, 5.6, s=0.6)
    p.room("tally_press_room", -1.4, 1.6, ix1, iz1, y0, fy - 0.2, fixtures=1)
    # ---- upper storey: the fixers' safe house (back), the tea loft lookout (front) ----
    walls(p, -8, -6.5, 8, 6.5, h2, y0=fy, probe=False, batter=0.0, sides={
        "front": [Opening(u, kind="window", shutters=True) for u in (-5.0, -1.7, 1.7, 5.0)],
        "back": [Opening(u, kind="window", shutters=True) for u in (-3.0, 3.0)],
        "left": [Opening(0.0, kind="window")], "right": [Opening(-3.0, kind="window"), Opening(3.0, kind="window")]})
    part_x(p, 1.5, ix0, ix1, h2, y0=fy, doors=[(0.0, dict(kind="door", approach=1.6, inside=1.6))])
    for x in (-3.4, 0.0, 3.4, 6.4):
        p.bed(x, -5.3, ry=PI / 2, y=fy)
    p.table(3.0, -2.6, 1.6, 0.8, y=fy)
    p.chest(-4.8, -3.3, ry=PI / 2, y=fy)
    p.room("safe_house", ix0, iz0, ix1, 1.4, fy, fy + h2 - 0.05, fixtures=2)
    p.table(-3.5, 4.5, 2.0, 0.9, y=fy)
    p.bench(-3.5, 3.6, 1.8, y=fy)
    p.table(3.5, 4.5, 2.0, 0.9, y=fy)
    p.bench(3.5, 3.6, 1.8, y=fy)
    p.rug(0.0, 3.5, 2.2, 1.4, y=fy)
    p.room("tea_loft", ix0, 1.6, ix1, iz1, fy, fy + h2 - 0.05, fixtures=1)
    top = fy + h2
    p.band(-8, -6.5, 8, 6.5, fy - 0.16, 0.3)
    p.cornice(-8, -6.5, 8, 6.5, top - 0.3)
    yr = p.roof_hip(-8, -6.5, 8, 6.5, top)
    for s in (-1, 1):            # gilt swan finials on the ridge ends
        x = s * (16.0 - 13.0) / 2
        p.lathe("band", [(0.0, 0.0), (0.12, 0.0), (0.08, 0.2), (0.14, 0.34), (0.06, 0.52), (0.0, 0.6)], x, yr + 0.12, 0.0, n=10)
        p.sphere("band", (x + s * 0.05, yr + 0.78, 0.0), 0.09, n=8)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 6. Xanadu hiring bourse: the Two Horns Muster Court
# ----------------------------------------------------------------------------------------------------------------------
def xa_hall_bourse() -> Piece:
    st = style("xanadu")
    src = ("commit f1ee9a956 'Xanadu guild halls and mercenary halls: the spec, the layout' (kits/xanadu/extra/88za-88zc, "
           "xa_hall_bourse; core/hall/PLANS-SAMPLE.md bourse.two-horns-courts); core/region/MERCENARIES-SCOPE.md s3 no. 6 "
           "(Strongbow and Qiblai: Two Horns Muster Courts)")
    p = Piece("xa_hall_bourse", st, "bourse", src, name="Two Horns muster court (hiring bourse)", family="bourse",
              types=["bourse", "mercenary_hall", "caravanserai"], wealth=0.7)
    p.io = {"ruling": "MERCENARIES-SCOPE s3 no. 6 and s4 (contract economics); core/hall KHALL bourse two-horns-courts",
            "inputs": ["contract_bids", "bond_coin", "band_rosters", "notices"],
            "outputs": ["hire_contracts", "bond_receipts", "mustered_bands"],
            "station": "hiring_floor", "bands": ["MC-02", "MC-03"], "booths": 4}
    p.meta["programme"] = {"hiring_floor": "76 m2, 4 booths, 2 bands", "notary_bonder": "16 m2, 2 desks",
                           "bond_vault": "8.8 m2, 4 strongboxes", "officers_lodging": "48 m2, 4 beds",
                           "common_room": "46 m2, 24 seats", "muster_court": "160 m2, gate 3.6 m"}
    p.ground_slab(-11.15, 4.35, 11.15, 12.15)
    y0 = p.ground_slab(-11.15, -12.15, 11.15, -4.35)
    # ---- the front range: hiring floor | gate passage | notary + bond vault ----
    hf = 4.4
    ix0, iz0, ix1, iz1 = walls(p, -11, 4.5, 11, 12, hf, sides={
        "front": [Opening(-5.0, kind="door", w=1.8, pair=True, style="banded"),
                  Opening(3.0, kind="gate", w=3.6, h=3.0, pair=True, style="banded", inside=1.8),
                  Opening(-9.0, kind="window", grille=True), Opening(-1.5, kind="window", grille=True),
                  Opening(8.2, kind="window", grille=True)],
        "back": [Opening(5.0, kind="door", w=1.8, pair=True, style="banded"),
                 Opening(-3.0, kind="gate", w=3.6, h=3.0, pair=True, style="banded", inside=1.8),
                 Opening(1.5, kind="window"), Opening(9.0, kind="window")],
        "right": [Opening(-1.75, kind="window", grille=True)]})
    part_z(p, 0.9, iz0, iz1, hf)
    part_z(p, 5.1, iz0, iz1, hf, doors=[(10.0, dict(kind="door", approach=1.5, inside=1.5))])
    # (part_z's n is -x, the passage: out=1 walks from the passage into the notary's room)
    part_x(p, 8.4, 5.25, ix1, hf, doors=[(8.0, dict(kind="door", approach=1.3, inside=1.5, style="iron"))])
    # hiring floor: four booths along an aisle (street door -> court door at x = -5), the notice board
    booth(p, -7.6, 6.9, PI / 2, "fabric")
    booth(p, -7.6, 9.7, PI / 2, "fabric")
    booth(p, -2.4, 6.9, -PI / 2, "cloth")
    booth(p, -2.4, 9.7, -PI / 2, "cloth")
    notice_board(p, -10.6, 8.3, 2.4, PI / 2, n=16)
    p.room("hiring_floor", ix0, iz0, 0.8, iz1, y0, y0 + hf - 0.05, fixtures=3)
    p.room("gate_passage", 1.0, iz0, 5.0, iz1, y0, y0 + hf - 0.05, fixtures=1)
    p.desk(7.3, 11.0, 1.3, 0.65, ry=PI)
    p.desk(9.7, 11.0, 1.3, 0.65, ry=PI)
    p.pigeonholes(10.4, 9.6, 1.2, 1.0, ry=-PI / 2)
    p.room("notary_bonder_desk", 5.2, 8.5, ix1, iz1, y0, y0 + hf - 0.05, fixtures=1)
    for x in (6.1, 7.0, 9.0, 9.9):
        p.strongbox(x, 5.35, s=0.62)
    p.shelves(10.4, 7.0, 1.6, 0.35, 1.8, ry=-PI / 2, goods="ledgers")
    p.room("bond_vault", 5.2, iz0, ix1, 8.3, y0, y0 + hf - 0.05, fixtures=1)
    topf = y0 + hf
    p.roof_flat(-11, 4.5, 11, 12, topf)
    p.cornice(-11, 4.5, 11, 12, topf - 0.25)
    p.band(-11, 4.5, 11, 12, topf - 0.75, 0.32)
    p.roof_dome(-5.0, 8.25, 2.6, topf + 0.25, drum_h=0.6)
    # the pishtaq over the gate
    p.box("wall", (3.0, topf + 1.0, 11.85), (5.0, 2.0, 0.5))
    p.box("band", (3.0, topf + 1.6, 12.12), (4.4, 0.32, 0.04), collide=False)
    p.box("trim", (3.0, topf + 2.05, 11.85), (5.2, 0.1, 0.6), collide=False)
    # ---- the muster court ----
    for (a, b) in (((-10.84, -4.5), (-10.84, 4.5)), ((10.84, 4.5), (10.84, -4.5))):
        p.wall(a, b, 3.6, t=0.32, y0=0.0)
        p.box("trim", (a[0], 3.66, 0.0), (0.42, 0.12, 9.0), collide=False)
    paving(p, -10.68, -4.35, 10.68, 4.35)
    bell_frame(p, -7.5, 0.0, y=0.06)
    standard_post(p, 7.5, 0.6, y=0.06)
    standard_post(p, 7.5, -1.4, y=0.06, role="cloth")
    p.trough(9.5, -3.0, 1.4)
    p.room("muster_court", -10.68, -4.35, 10.68, 4.35, 0.0, 3.0, enclosed=False, fixtures=0)
    # ---- the back range: common room + armoury (ground), officers' lodging + captains' room (upper) ----
    h1, h2 = 3.6, 3.3
    fy = y0 + h1
    ix0, iz0, ix1, iz1 = walls(p, -11, -12, 11, -4.5, h1, batter=0.0, sides={
        "front": [Opening(-6.0, kind="door"), Opening(5.0, kind="door", w=1.8, pair=True, style="banded"),
                  Opening(-1.5, kind="window"), Opening(-9.5, kind="window"), Opening(8.5, kind="window")],
        "back": [Opening(u, kind="window", grille=True) for u in (8.0, 3.0, -2.0, -7.0)],
        "left": [Opening(0.0, kind="window")], "right": [Opening(0.0, kind="window")]})
    part_z(p, -2.45, iz0, iz1, h1)
    sr = p.stairs(-10.0, -11.0, "+x", 1.0, y0, fy)
    hole = sr["hole"]
    p.floor(ix0, iz0, ix1, iz1, fy, holes=[hole])
    p.balustrade((hole[0], hole[3]), (hole[2] - 0.05, hole[3]), fy)
    p.balustrade((hole[0], hole[1] + 0.05), (hole[0], hole[3]), fy)
    for (tx, tz) in ((-8.6, -7.0), (-4.0, -7.0), (-8.6, -9.0)):
        w = 2.2
        p.table(tx, tz, w, 0.8)
        if tz > -8.0:
            p.bench(tx, tz + 0.65, w)
        p.bench(tx, tz - 0.65, w, ry=PI)
    p.hearth(-10.2, -5.5, 1.2, 0.7, ry=PI / 2, hood=False)
    p.room("common_room", ix0, iz0, -2.55, iz1, y0, fy - 0.2, fixtures=2)
    for x in (-1.0, 0.9, 2.8):
        p.rack(x, -11.35, 1.6, 1.9, hangs=None, n=4)
    for x in (8.0, 9.3):
        p.chest(x, -11.1)
    p.crates(9.2, -6.6, n=4)
    p.table(1.0, -7.4, 1.8, 0.9)
    p.room("armoury", -2.35, iz0, ix1, iz1, y0, fy - 0.2, fixtures=2)
    walls(p, -11, -12, 11, -4.5, h2, y0=fy, probe=False, batter=0.0, sides={
        "front": [Opening(u, kind="window") for u in (-8.5, -4.5, 0.5, 4.5, 8.5)],
        "back": [Opening(u, kind="window", grille=True) for u in (8.0, 3.0, -2.0, -7.0)],
        "left": [Opening(0.0, kind="window")], "right": [Opening(0.0, kind="window")]})
    part_z(p, -2.45, iz0, iz1, h2, y0=fy, doors=[(-8.25, dict(kind="door", approach=1.6, inside=1.6))])
    for x in (-9.3, -7.0, -4.7):
        p.bed(x, -5.9, ry=PI / 2, y=fy)
    p.bed(-9.6, -8.4, ry=PI / 2, y=fy)
    p.chest(-6.6, -8.6, y=fy)
    p.room("officers_lodging", ix0, iz0, -2.55, iz1, fy, fy + h2 - 0.05, fixtures=2)
    p.table(3.0, -8.3, 2.4, 1.0, y=fy)
    p.bench(3.0, -9.0, 2.2, y=fy, ry=PI)
    p.chest(9.6, -11.0, y=fy)
    p.strongbox(8.6, -11.1, y=fy)
    p.room("captains_room", -2.35, iz0, ix1, iz1, fy, fy + h2 - 0.05, fixtures=2)
    topb = fy + h2
    p.roof_flat(-11, -12, 11, -4.5, topb)
    p.cornice(-11, -12, 11, -4.5, topb - 0.25)
    p.band(-11, -12, 11, -4.5, topb - 0.75, 0.32)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 7-9. Colonisation crier halls (Ruling #96: three tracks)
# ----------------------------------------------------------------------------------------------------------------------
CRIER_SRC = (f"{CS} Ruling #96 (three sponsored colonization tracks); core/region/SETTLEMENT-MIGRATION-SCOPE.md s2 "
             "(SIM.colonize, track {track}); settlements/ALL-BUILDS-REBUILD-PLAN.md ({plan})")


def crier_io(track: str, sponsor: str, inputs, outputs, station: str) -> dict:
    return {"ruling": "Ruling #96 (CONTINENTAL-SCOPE); SETTLEMENT-MIGRATION-SCOPE s2", "track": track, "sponsor": sponsor,
            "inputs": inputs, "outputs": outputs, "station": station, "wave": "100-600 settlers"}


def hyk_apoikia_crier_hall() -> Piece:
    st = style("hykkousoi")
    p = Piece("hyk_apoikia_crier_hall", st, "crier_hall",
              CRIER_SRC.format(track="A Polity Colonia: League of Ys Apoikia colony fleet",
                               plan="Ys: League Apoikia Prytaneion & Maritime Colonization Crier"),
              name="Apoikia crier hall (League of Ys)", family="crier_hall", types=["crier_hall", "colonia_bureau"],
              wealth=0.6)
    p.io = crier_io("A", "League of Ys (Apoikia colony fleet)",
                    ["settler_households", "colony_charter", "passage_fares", "food_60_days", "tools", "livestock"],
                    ["settler_wave", "colony_roll", "chartered_convoy"], "crier_bema")
    t = st.wall_t
    y0 = p.ground_slab(-8.2, -6.2, 8.2, 8.9)
    h = 4.6
    ix0, iz0, ix1, iz1 = walls(p, -8, -6, 8, 5, h, sides={
        "front": [Opening(-2.3, kind="door", w=2.0, pair=True, style="banded"), Opening(5.4, kind="door"),
                  Opening(-6.0, kind="window")],
        "back": [Opening(0.5, kind="window"), Opening(4.0, kind="window")],
        "left": [Opening(-2.0, kind="window"), Opening(3.0, kind="window")],
        "right": [Opening(-3.0, kind="window", grille=True)]})
    part_z(p, 3.1, iz0, iz1, h, doors=[(2.0, dict(kind="door", approach=1.6, inside=1.6))])
    part_x(p, -0.1, 3.2, ix1, h, doors=[(5.4, dict(kind="door", approach=1.5, inside=1.5, style="iron"))])
    # enrolment hall: the prytaneion hearth (the colony's fire from the mother city's), enrolment tables, chart table
    with p.fitting("prytaneion hearth"):
        p.cyl("trim", -2.3, y0, -3.8, 0.7, 0.85, n=16)
        p.cyl("earth", -2.3, y0 + 0.85, -3.8, 0.55, 0.06, n=16, collide=False)
        p.cyl("bronze", -2.3, y0 + 0.91, -3.8, 0.3, 0.12, r_top=0.4, n=12, collide=False)
    for z in (1.0, -2.6):
        p.table(-5.4, z, 2.4, 0.8, ry=PI / 2)
        p.bench(-6.15, z, 2.2, ry=-PI / 2)
        p.bench(-4.65, z, 2.2, ry=PI / 2)
    p.table(0.6, -1.6, 2.0, 1.4)
    p.box("cloth", (0.6, y0 + 0.795, -1.6), (1.7, 0.01, 1.1), collide=False)
    p.pigeonholes(-6.4, -5.45, 1.8, 1.3)
    p.room("enrolment_hall", ix0, iz0, 3.0, iz1, y0, y0 + h - 0.05, fixtures=3)
    p.counter(6.6, 2.0, 1.9, 0.6, 1.05, ry=-PI / 2, grille=True)
    p.room("passage_office", 3.2, 0.0, ix1, iz1, y0, y0 + h - 0.05, fixtures=1)
    for x in (4.0, 6.8):
        p.strongbox(x, -5.2, s=0.7)
    p.shelves(7.45, -3.0, 1.6, 0.35, 1.8, ry=-PI / 2, goods="ledgers")
    p.room("strongroom", 3.2, iz0, ix1, -0.2, y0, y0 + h - 0.05, fixtures=1)
    top = y0 + h
    p.roof_flat(-8, -6, 8, 5, top)
    p.cornice(-8, -6, 8, 5, top - 0.25)
    p.band(-8, -6, 8, 5, top - 0.75, 0.32)
    p.roof_dome(-2.3, -0.5, 3.2, top + 0.25, drum_h=0.6)
    # the portico (stoa front) with the crier's bema
    ch = 3.95
    p.colonnade([(x, 8.25) for x in (-7.4, -4.44, -1.48, 1.48, 4.44, 7.4)], ch, r=0.22, beam_role=None)
    p.box("trim", (0.0, y0 + ch + 0.175, 8.25), (15.4, 0.35, 0.6))           # one architrave (no overlapping beams)
    p.roof_flat(-8.0, 5.0, 8.0, 8.85, y0 + ch + 0.35, t=0.22, parapet=0.45, parapet_sides=("front", "left", "right"))
    p.dais(-6.0, 6.9, 2.0, 1.4, h=0.6)
    p.cyl("bronze", -6.4, y0 + 0.6, 6.7, 0.035, 2.0, n=6)                   # the herald's staff
    p.stele(6.4, 6.9, h=1.8)
    p.room("crier_portico", -7.8, 5.0, 7.8, 8.6, y0, y0 + ch, enclosed=False, fixtures=1)
    return p


def yuni_boomtown_crier_hall() -> Piece:
    st = style("yuni")
    p = Piece("yuni_boomtown_crier_hall", st, "crier_hall",
              CRIER_SRC.format(track="B Guild / Geomancer boomtowns: the Geomancer Technate (Locus, Yuni)",
                               plan="Yuni: Emirate Oasis-Waqf Colonization & Qanat-Charter Diwan; "
                                    "core/region/GEOMANCER-SCOPE.md s1"),
              name="Technate boomtown registry and crier hall", family="crier_hall",
              types=["crier_hall", "concession_registry"], wealth=0.55)
    p.io = crier_io("B", "Geomancer Technate (WC-01..12 wildcat and delta boomtowns)",
                    ["concession_charter", "prefab_fireclay", "iron_tools", "timber", "guard_contracts"],
                    ["settler_wave", "concession_claim", "export_cut"], "claim_register")
    t = st.wall_t
    y0 = p.ground_slab(-8.2, -5.7, 8.2, 9.0)
    h = 4.0
    ix0, iz0, ix1, iz1 = walls(p, -8, -5.5, 8, 5.5, h, sides={
        "front": [Opening(-3.0, kind="door", w=1.8, pair=True, style="banded"), Opening(-6.5, kind="window"),
                  Opening(0.0, kind="window"), Opening(5.0, kind="window", grille=True)],
        "back": [Opening(-5.0, kind="door", w=1.8, pair=True, style="banded"), Opening(3.0, kind="window")],
        "left": [Opening(-2.5, kind="window"), Opening(2.5, kind="window")],
        "right": [Opening(-2.5, kind="window", grille=True)]})
    part_z(p, 2.1, iz0, iz1, h, doors=[(2.6, dict(kind="door", approach=1.6, inside=1.6)),
                                       (-2.6, dict(kind="door", approach=1.6, inside=1.6))])
    part_x(p, 0.1, 2.2, ix1, h)
    # hiring hall: contract desks, the claim register, the claim map board and table
    p.desk(-6.4, 3.0, 1.4, 0.7, ry=PI / 2)
    p.desk(-6.4, -1.0, 1.4, 0.7, ry=PI / 2)
    notice_board(p, ix0, 1.0, 2.2, PI / 2, n=6)
    p.table(-3.0, -2.6, 2.4, 1.4)
    p.box("cloth", (-3.0, y0 + 0.795, -2.6), (2.1, 0.01, 1.1), collide=False)
    p.counter(-0.6, 0.0, 2.4, 0.6, 1.0, ry=-PI / 2)
    p.room("hiring_hall", ix0, iz0, 2.0, iz1, y0, y0 + h - 0.05, fixtures=3)
    p.counter(5.0, 2.4, 2.4, 0.6, 1.05, ry=-PI / 2, grille=True)
    p.strongbox(6.9, 1.2, s=0.6)
    p.strongbox(6.9, 2.1, s=0.6)
    p.room("advances_office", 2.2, 0.2, ix1, iz1, y0, y0 + h - 0.05, fixtures=1)
    p.crates(3.0, -0.9, n=3, s=0.55)
    p.sacks(6.6, -4.4, n=4)
    for z in (-0.8, -1.8):
        p.cyl("earth", 6.9, y0, z, 0.38, 1.1, r_top=0.3, n=12)            # prefab fireclay retort sections
    p.rack(2.9, -4.6, 1.2, 1.6, hangs=None, n=3)
    p.room("kit_store", 2.2, iz0, ix1, 0.0, y0, y0 + h - 0.05, fixtures=1)
    top = y0 + h
    p.roof_flat(-8, -5.5, 8, 5.5, top)
    # toron stubs (palm-wood beam ends) on all four faces, battered face followed
    yb = top - 0.55
    inset = st.batter * (yb - 0.0)
    for x in [-7.0 + 1.0 * k for k in range(15)]:
        for z, s in ((5.5, 1), (-5.5, -1)):
            p.box("timber", (x, yb, z - s * inset + s * 0.15), (0.12, 0.12, 0.6), collide=False)
    for z in [-4.5 + 1.0 * k for k in range(10)]:
        for x, s in ((8.0, 1), (-8.0, -1)):
            p.box("timber", (x - s * inset + s * 0.15, yb, z), (0.6, 0.12, 0.12), collide=False)
    # buttress pinnacles: corners and either side of the main door
    for (x, z) in ((-7.75, 5.25), (7.75, 5.25), (-7.75, -5.25), (7.75, -5.25)):
        p.box("wall", (x, (top + 1.0) / 2, z), (0.7, top + 1.0, 0.7))
        p.cyl("wall", x, top + 1.0, z, 0.34, 0.7, r_top=0.08, n=6, collide=False)
    for x in (-4.5, -1.5):
        p.box("wall", (x, (top + 0.8) / 2, 5.55), (0.6, top + 0.8, 0.5))
        p.cyl("wall", x, top + 0.8, 5.55, 0.28, 0.6, r_top=0.06, n=6, collide=False)
    # the crier's platform under an awning
    p.dais(4.0, 7.1, 2.4, 1.6, h=0.7)
    p.awning(2.4, 5.7, 5.6, 8.4, y0 + 2.6, y0 + 3.3)
    p.room("crier_platform", 2.4, 5.7, 5.6, 8.4, y0, y0 + 2.6, enclosed=False, fixtures=0)
    return p


def pk_lokator_crier_hall() -> Piece:
    st = style("port")
    p = Piece("pk_lokator_crier_hall", st, "crier_hall",
              CRIER_SRC.format(track="C Independent Lokator / free-charter drives: recruiting criers and passage "
                                     "contracts at the bourses (Port Mira first)",
                               plan="MERCENARIES-SCOPE s3 no. 3 Port Mira Neutral Free-Port Exchange"),
              name="Lokator crier hall (free-port passage office)", family="crier_hall",
              types=["crier_hall", "passage_office"], wealth=0.5)
    p.io = crier_io("C", "the sovereign player's purse (Talents)",
                    ["talents", "passage_contracts", "homestead_advance_15_40_talents"],
                    ["settler_wave", "passage_contracts", "homestead_advances"], "passage_counter")
    y0 = p.ground_slab(-8.2, -5.2, 8.2, 8.0)
    h = 4.2
    ix0, iz0, ix1, iz1 = walls(p, -8, -5, 8, 5, h, sides={
        "front": [Opening(-3.0, kind="door", w=2.0, pair=True, style="banded"), Opening(5.0, kind="door"),
                  Opening(-6.3, kind="window"), Opening(0.6, kind="window")],
        "back": [Opening(5.0, kind="window"), Opening(1.0, kind="window")],
        "left": [Opening(0.0, kind="window")], "right": [Opening(2.5, kind="window", grille=True)]})
    part_z(p, 2.5, iz0, iz1, h, doors=[(2.4, dict(kind="door", approach=1.6, inside=1.6))])
    part_x(p, 0.0, 2.6, ix1, h, doors=[(5.0, dict(kind="door", approach=1.5, inside=1.5, style="iron"))])
    # waiting hall: the passage-contract counter across the back, rows of benches, the berth board
    p.counter(-2.8, -3.4, 7.0, 0.6, 1.05, ry=0.0, grille=True)
    for x in (-6.0, -0.2):
        p.desk(x, -4.35, 1.2, 0.55)
    for z in (-1.8, -0.4, 1.0):
        p.bench(-5.6, z, 2.6, back=True)
        p.bench(0.0, z, 2.6, back=True)
    notice_board(p, ix0, 2.6, 2.4, PI / 2, n=12)
    p.room("waiting_hall", ix0, iz0, 2.4, iz1, y0, y0 + h - 0.05, fixtures=3)
    p.counter(6.6, 2.4, 2.4, 0.6, 1.05, ry=-PI / 2, grille=True)
    p.room("pay_office", 2.6, 0.1, ix1, iz1, y0, y0 + h - 0.05, fixtures=1)
    for x in (3.5, 6.6):
        p.strongbox(x, -4.2, s=0.7)
    p.shelves(7.45, -2.0, 1.4, 0.35, 1.8, ry=-PI / 2, goods="ledgers")
    p.room("strongroom", 2.6, iz0, ix1, -0.1, y0, y0 + h - 0.05, fixtures=1)
    top = y0 + h
    p.roof_flat(-8, -5, 8, 5, top)
    p.band(-8, -5, 8, 5, top - 0.6, 0.3)
    # the canopy over the street front and the crier's platform
    for x in (-7.8, -0.6):
        p.box("metal", (x, (y0 + 3.2) / 2, 7.6), (0.16, y0 + 3.2, 0.16))
    p.box("metal", (-4.2, y0 + 3.25, 7.6), (7.6, 0.14, 0.16), collide=False)
    p.box("roof", (-4.2, y0 + 3.45, 6.3), (7.9, 0.08, 2.8), rot=K.rot_x(0.12))
    p.dais(-6.2, 6.4, 1.8, 1.4, h=0.55)
    p.lathe("bronze", [(0.0, 0.0), (0.2, 0.0), (0.18, 0.05), (0.13, 0.22), (0.05, 0.3), (0.0, 0.31)], -7.7, y0 + 2.6, 7.6, n=12)
    p.room("crier_canopy", -8.0, 5.0, -0.4, 8.0, y0, y0 + 3.2, enclosed=False, fixtures=1)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 10. Iziz merchant clearinghouse and Colonia bureau
# ----------------------------------------------------------------------------------------------------------------------
def vern_clearinghouse() -> Piece:
    st = style("iziz-vernacular")
    src = (f"{KRA} s3.5 (vern_clearinghouse: Merchant Houses & Colonia bureau); {CS} Rulings #68 (currency bands, "
           "bullion drain, hawala / feiqian clearinghouses) and #96 (Polity Colonia track); "
           "core/region/SETTLEMENT-MIGRATION-SCOPE.md s2 (Imperial Veterans' Bureau)")
    p = Piece("vern_clearinghouse", st, "clearinghouse", src, name="Merchant clearinghouse and Colonia bureau",
              family="clearinghouse", types=["clearinghouse", "colonia_bureau", "bank"], wealth=0.75)
    p.io = {"ruling": "Rulings #68 and #96 (CONTINENTAL-SCOPE)",
            "inputs": ["qud", "talents", "eternian_scrip", "republican_notes", "vothic_silver", "bills_of_exchange",
                       "bullion", "settler_petitions"],
            "outputs": ["cleared_bills", "bullion_settlements", "exchange_rates_15pct_band", "colonia_charters",
                        "settler_passage"],
            "station": "clearing_counter"}
    y0 = p.ground_slab(-8.2, -6.2, 8.2, 6.2)
    h1, h2 = 3.6, 3.2
    fy = y0 + h1
    ix0, iz0, ix1, iz1 = walls(p, -8, -6, 8, 6, h1, sides={
        "front": [Opening(-3.0, kind="door", w=1.8, pair=True, style="banded"), Opening(5.3, kind="door"),
                  Opening(-6.3, kind="window"), Opening(0.6, kind="window")],
        "back": [Opening(5.5, kind="window"), Opening(1.0, kind="window")],
        "left": [Opening(-2.5, kind="window"), Opening(2.5, kind="window")],
        "right": [Opening(-3.0, kind="window")]})
    part_z(p, 2.8, iz0, iz1, h1, doors=[(-3.0, dict(kind="door", approach=1.6, inside=1.6, style="iron"))])
    part_x(p, 0.0, 2.9, ix1, h1)
    sr = p.stairs(-7.2, -5.0, "+x", 1.0, y0, fy)
    hole = sr["hole"]
    p.floor(ix0, iz0, ix1, iz1, fy, holes=[hole])
    p.balustrade((hole[0], hole[3]), (hole[2] - 0.05, hole[3]), fy)
    p.balustrade((hole[0] + 0.05, hole[1]), (hole[0] + 0.05, hole[3]), fy)
    # clearing floor: the grilled counter, the bullion steelyard, the clerks' desk, merchants' benches, assay table
    p.counter(-3.6, -1.4, 6.0, 0.65, 1.05, ry=0.0, grille=True)
    p.desk(-4.0, -3.2, 1.6, 0.7, ry=PI)
    with p.fitting("bullion steelyard"):
        p.box("timber", (-0.9, y0 + 1.1, -3.4), (0.16, 2.2, 0.16))
        p.box("timber", (-0.9, y0 + 0.08, -3.4), (0.6, 0.16, 0.6))
        p.box("bronze", (-0.9, y0 + 2.0, -3.4), (1.4, 0.06, 0.06), collide=False)
        p.cyl("bronze", -1.5, y0 + 1.45, -3.4, 0.22, 0.05, n=12, collide=False)
        p.tube("metal", (-1.5, y0 + 2.0, -3.4), (-1.5, y0 + 1.5, -3.4), 0.012, n=4)
    p.bench(-7.3, 2.2, 2.4, ry=PI / 2, back=True)
    p.bench(2.3, 2.6, 2.4, ry=-PI / 2, back=True)
    p.table(0.0, 1.0, 1.4, 0.8)
    p.room("clearing_floor", ix0, iz0, 2.7, iz1, y0, fy - 0.2, fixtures=3)
    for (x, z) in ((5.6, -5.2), (6.6, -5.2), (7.1, -4.0), (7.1, -2.9)):
        p.strongbox(x, z, s=0.6)
    with p.fitting("ingot stack"):
        for k in range(3):
            for j in range(4 - k):
                p.box("bronze", (5.6 + j * 0.24 + k * 0.12, y0 + 0.06 + k * 0.1, -1.0), (0.2, 0.09, 0.42), chamfer=True,
                      collide=False)
        p._collide_box((5.95, y0 + 0.15, -1.0), (1.0, 0.3, 0.45), None)
    p.room("bullion_vault", 3.0, iz0, ix1, -0.1, y0, fy - 0.2, fixtures=1)
    p.desk(4.2, 1.3, 1.4, 0.7)
    p.pigeonholes(6.4, 0.35, 2.0, 1.2)
    p.bench(3.4, 4.4, 1.6, ry=PI / 2, back=True)
    p.room("colonia_bureau", 3.0, 0.1, ix1, iz1, y0, fy - 0.2, fixtures=1)
    walls(p, -8, -6, 8, 6, h2, y0=fy, probe=False, sides={
        "front": [Opening(u, kind="window", shutters=True) for u in (-6.0, -3.0, 0.0, 3.0, 6.0)],
        "back": [Opening(u, kind="window", shutters=True) for u in (-5.0, 0.0, 5.0)],
        "left": [Opening(0.0, kind="window")], "right": [Opening(-2.5, kind="window"), Opening(2.5, kind="window")]})
    part_z(p, 1.0, iz0, iz1, h2, y0=fy, doors=[(0.0, dict(kind="door", approach=1.6, inside=1.6))])
    p.table(-3.5, 1.6, 3.0, 1.2, y=fy)
    p.bench(-3.5, 0.75, 2.8, y=fy, ry=PI, back=True)
    p.bench(-3.5, 2.45, 2.8, y=fy, back=True)
    p.rug(-3.5, 1.6, 4.0, 2.6, y=fy)
    p.room("partners_room", ix0, iz0, 0.9, iz1, fy, fy + h2 - 0.05, fixtures=2)
    p.shelves(4.6, -5.5, 3.6, 0.4, 2.2, goods="ledgers", y=fy)
    p.shelves(4.6, 5.5, 3.6, 0.4, 2.2, ry=PI, goods="ledgers", y=fy)
    p.shelves(5.6, 2.4, 3.0, 0.4, 2.0, goods="ledgers", y=fy)
    p.desk(3.0, -2.5, 1.2, 0.6, y=fy, ry=PI / 2)
    p.room("ledger_archive", 1.1, iz0, ix1, iz1, fy, fy + h2 - 0.05, fixtures=2)
    top = fy + h2
    p.band(-8, -6, 8, 6, fy - 0.15, 0.24)
    p.cornice(-8, -6, 8, 6, top - 0.3)
    p.roof_gable(-8, -6, 8, 6, top, axis="x")
    p.awning(-4.2, 6.1, -1.8, 7.3, y0 + st.door_h + 0.35, y0 + st.door_h + 0.75)
    return p


# ----------------------------------------------------------------------------------------------------------------------
def build() -> list:
    eh = lock_house("et_canal_lock_house", "eternian", "Shuang-Zha customs lock-house", rf=True, roof="hip",
                    src=("settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3 row 1 (customs_lock_house: KCANAL lock-keeper "
                         "pavilion + RF/rad assay arch + chain boom) and Shuang-Zha (4-pound stepped bronze miter-lock "
                         f"customs lock-house); {CS} Rulings #105, #109, #113"),
                    seats=["Shuang-Zha (450.5, 782)"])
    vh = lock_house("vern_customs_lock_house", "iziz-vernacular", "Iziz customs lock-house", rf=False, roof="gable",
                    src=("settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3 row 1 (customs_lock_house) for the Iziz-built "
                         "towns: Iziz (Fosa Imperial); also stands in Almua (Almua-Kowld) and Shim (Shim-Sethas) until a "
                         f"Voth piece exists; {CS} Rulings #105, #109, #113"),
                    seats=["Iziz (Fosa Imperial)", "Almua (Almua-Kowld, 2-lock)", "Shim (Shim-Sethas, 4-lock)"])
    return [et_quarantine_fondaco(), pk_quarantine_lock(), eh, vh, ra_black_tally_cellar(), xa_hall_bourse(),
            hyk_apoikia_crier_hall(), yuni_boomtown_crier_hall(), pk_lokator_crier_hall(), vern_clearinghouse()]


NEED_ROOMS = {
    "et_quarantine_fondaco": ("censorate_inspection_hall", "bonded_warehouse", "factors_lodging", "amber_seal_escrow",
                              "consul_audience", "quarantine_ward", "fumigation_room", "court"),
    "pk_quarantine_lock": ("fumigation_shed", "quarantine_ward", "dispensary", "lock_control_room", "quay_apron"),
    "et_canal_lock_house": ("toll_office", "assay_passage", "seizure_room", "quay_apron"),
    "vern_customs_lock_house": ("toll_office", "assay_passage", "seizure_room", "quay_apron"),
    "ra_black_tally_cellar": ("undercroft", "chandlers_shop", "tally_press_room", "safe_house", "tea_loft"),
    "xa_hall_bourse": ("hiring_floor", "gate_passage", "notary_bonder_desk", "bond_vault", "muster_court", "common_room",
                       "armoury", "officers_lodging"),
    "hyk_apoikia_crier_hall": ("enrolment_hall", "passage_office", "strongroom", "crier_portico"),
    "yuni_boomtown_crier_hall": ("hiring_hall", "advances_office", "kit_store", "crier_platform"),
    "pk_lokator_crier_hall": ("waiting_hall", "pay_office", "strongroom", "crier_canopy"),
    "vern_clearinghouse": ("clearing_floor", "bullion_vault", "colonia_bureau", "partners_room", "ledger_archive"),
}


def check(pieces, meta_path: Path) -> None:
    doc = json.loads(meta_path.read_text(encoding="utf-8"))
    for p in pieces:
        pm = doc["prototypes"][f"{p.key}#0"]
        doors = [x for x in pm["lighting"]["portals"] if x["kind"] == "door"]
        assert len(doors) >= 2, f"{p.key}: {len(doors)} doors"
        for d_ in doors:
            assert d_["h"] >= 2.2 - 1e-3, f"{p.key}: door {d_['id']} only {d_['h']} m"
            assert d_["w"] >= 0.9, f"{p.key}: door {d_['id']} only {d_['w']} m wide"
        assert pm["tris"] <= 40000, f"{p.key}: {pm['tris']} tris"
        assert abs(pm["lighting"]["bounds"][1]) < 0.005
        names = {r["name"] for r in pm["rooms"]}
        for need in NEED_ROOMS[p.key]:
            assert need in names, f"{p.key}: no {need} room"
        assert pm["native"] and pm["venue"] == p.venue and pm.get("io", {}).get("inputs"), p.key
        assert not pm.get("laneDropped"), f"{p.key}: fittings dropped from door lanes {pm.get('laneDropped')}"
        print(f"  ok {p.key} ({pm['culture']}, {pm['venue']}): {pm['w']}x{pm['d']}x{pm['h']} m, {pm['tris']} tris, "
              f"{len(doors)} doors, {len(names)} rooms, lane moves {len(pm.get('laneMoved', []))}")


if __name__ == "__main__":
    ps = build()
    if "--dry" in sys.argv:
        for p in ps:
            c = p.compile()
            m = c["meta"]
            print(f"  {p.key}: {m['w']}x{m['d']}x{m['h']} m, {sum(len(x['idx']) // 3 for x in c['prims'])} tris, "
                  f"{len([q for q in p.portals if q['kind'] == 'door'])} doors, {len(p.rooms)} rooms, "
                  f"moved {m.get('laneMoved', [])} dropped {m.get('laneDropped', [])}")
        sys.exit(0)
    glb, meta = K.write_pack("civic-trade", ps, title="Civic trade: fondacos, customs locks, black-tally cellar, "
                                                      "bourse, crier halls, clearinghouse", culture="mixed")
    check(ps, meta)
    print("civic-trade OK")
