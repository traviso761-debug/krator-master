#!/usr/bin/env python3
"""The Black Ninth's drawings, made from the building and not beside it: every room cut open by the scene's own camera (sanctum.gd, "cut"), and
the pieces laid together at one scale: the tower from the pit under it to the morning on top of it, the way in, the nine floors, the courts, the stair in the walls,
the hollow; and, out of the plan alone, the whole way of a guest unrolled.

    G="godot --headless --path godot"                                  # every Godot run through tools/harness.py lock, see CLAUDE.md
    $G --script res://black_ninth/tools/audit_plan.gd -- --dump=/tmp/plan.json
    python3 godot/black_ninth/tools/draw_house.py cuts /tmp/plan.json /tmp/cuts [tower,floors,way,yards]     # /tmp/cuts/<zones>.json
    godot --path godot --resolution 1920x1080 res://black_ninth.tscn -- --zones=<zones> --shot-batch=/tmp/cuts/<zones>.json
    $G --script res://sanctum/tools/dump_tris.gd ...                                                         # the triangles, for the stone (see dump_tris.gd)
    python3 godot/black_ninth/tools/draw_house.py sheets /tmp/plan.json /tmp/cuts /tmp/sheets [/tmp/triangles]

North is to the right on every sheet but the one of the stair: one walks from the left to the right. What a wall is made of is black in the pictures, because nothing is
drawn there; with a dump of the house's triangles it is laid in grey, with an edge (sanctum/tools/solid.py finds what of a cut is stone), and the hill has its height lines.
Needs Pillow and numpy."""
import json
import math
import os
import sys

import numpy as np

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "sanctum", "tools"))
from draw_plan import BLACK, CREAM, DIM, GOLD, font, scale_bar  # noqa: E402  (one hand for both houses' sheets)
import solid  # noqa: E402

TRIS = None        # the folder with the house's triangles, if there is one
ROOMS = None       # and the plan's rooms: what is neither a room nor open to the sky is drawn as fill
ALL = ["shell", "court", "gorge", "temple", "kora", "mouth", "under", "deep", "quarters", "dojo", "course", "s2", "s3", "s4", "s5", "s6", "s7", "s8", "s9"]
STONE, EDGE = (56, 54, 57), (142, 134, 120)

# A CUT: zone, "long" (seen from the east) or "plan" (from above), world z from .. to (south to north), then the heights (long) or west .. east (plan), where it
# is cut (x, or y), how deep it looks, how bright, and what else the scene is to be told; a later one lies over an earlier one. "cross" is seen from the south: x from .. to,
# the heights, and the z where it is cut
T = 26.0        # pixels to a metre on the tower's sheet
TOWER = [
    ["shell", "long", 42.0, -46.0, -3.0, 82.0, 0.05, 30, 2.4],
    ["deep", "long", 17.6, -17.6, -42.6, -17.6, 0.05, 24, 2.2],
    ["under", "long", 22.3, -12.3, -12.7, -1.3, 2.45, 22, 3.0],
    ["temple", "long", 38.4, -15.4, -0.25, 14.0, 0.05, 24, 2.2],
    ["kora", "long", -15.4, -24.4, -0.25, 7.7, 0.05, 24, 2.2],
    ["mouth", "long", -24.4, -46.6, -0.9, 16.2, 0.05, 24, 2.0],
    ["s2", "long", 12.6, -12.6, 14.8, 20.6, 0.05, 16, 1.9],
    ["s3", "long", 12.0, -12.0, 20.75, 26.1, 0.05, 16, 1.9],
    ["s4", "long", 15.3, -11.6, 26.25, 33.1, 0.05, 16, 1.9],
    ["s5", "long", 11.1, -11.1, 33.25, 38.6, 0.05, 16, 1.7],
    ["s6", "long", 10.6, -10.6, 38.75, 45.2, 0.05, 16, 3.2],
    ["s7", "long", 10.1, -10.1, 45.25, 52.6, 0.05, 16, 1.7],
    ["s8", "long", 9.6, -9.6, 52.75, 58.2, 0.05, 16, 1.0],
    ["s9", "long", 11.0, -8.8, 58.25, 71.3, 3.3, 16, 2.4],          # (through the cell, where the ladder is)
    ["deep", "long", 25.6, 20.4, -33.3, -12.2, -37.5, 4, 2.6],      # (the ninth vat: it stands thirty-seven metres behind the picture)
]
FLOORS = [      # (sheet's place, name, cuts: the last number is how much brighter)
    ["The Hall of the Turned Wheel, and the walk round it", [["temple", "plan", 38.6, -15.6, -15.6, 15.6, 2.3, 6, 2.4], ["kora", "plan", 36.8, -24.6, -24.6, 24.6, 2.2, 6, 2.4], ["mouth", "plan", -24.6, -46.8, -12.6, 12.6, 3.2, 6, 1.8]]],
    ["II  Saffron", [["s2", "plan", 14.0, -14.0, -14.0, 14.0, 16.5, 4, 1.7]]],
    ["III  Gold", [["s3", "plan", 13.4, -13.4, -13.4, 13.4, 22.5, 4, 1.7]]],
    ["IV  Green", [["s4", "plan", 15.4, -12.9, -12.9, 12.9, 28.0, 4, 1.7]]],
    ["V  Turquoise", [["s5", "plan", 12.4, -12.4, -12.4, 12.4, 35.0, 4, 1.5]]],
    ["VI  Blue", [["s6", "plan", 11.9, -11.9, -11.9, 11.9, 40.4, 4, 3.0]]],
    ["VII  Violet", [["s7", "plan", 11.4, -11.4, -11.4, 11.4, 47.0, 4, 1.6]]],
    ["VIII  White", [["s8", "plan", 10.9, -10.9, -10.9, 10.9, 54.5, 4, 1.0]]],
    ["IX  Black", [["s9", "plan", 10.1, -10.1, -10.1, 10.1, 60.1, 4, 2.0]]],
]
WAY = [
    ["shell", "long", 262.0, -46.0, -40.0, 40.0, 0.05, 60, 2.4],
    ["gorge", "long", 262.0, 130.0, -37.0, 24.0, 1.2, 40, 2.0],
    ["court", "long", 130.4, 38.2, -13.0, 14.0, 0.05, 60, 2.0],
    ["temple", "long", 38.4, -15.4, -0.25, 14.0, 0.05, 24, 2.2],
    ["kora", "long", -15.4, -24.4, -0.25, 7.7, 0.05, 24, 2.2],
    ["mouth", "long", -24.4, -46.6, -0.9, 16.2, 0.05, 24, 2.0],
    ["under", "long", 22.3, -12.3, -12.7, -1.3, 2.45, 22, 3.0],
]
YARDS = [
    ["under", "plan", 83.0, -13.0, -48.5, 29.0, -10.3, 5, 3.0],
    ["court", "plan", 130.4, 38.0, -53.0, 53.0, -3.2, 14, 2.0],
    ["quarters", "plan", 83.0, 33.4, -60.0, -29.0, -3.2, 5, 3.0],
    ["dojo", "plan", 81.0, 45.0, 30.0, 56.0, -2.9, 5, 2.2],
    ["course", "plan", 44.8, -25.0, 24.6, 47.0, 1.9, 14, 2.4],
    ["temple", "plan", 38.6, -15.6, -15.6, 15.6, 2.3, 6, 2.4],
    ["kora", "plan", 36.8, -24.6, -24.6, 24.6, 2.2, 6, 2.4],
    ["mouth", "plan", -24.6, -46.8, -12.6, 12.6, 3.2, 6, 1.8],
]
# the house's own stair, storey by storey: [storey, its lane cut along the middle, whether it climbs to the left in the drawing]
LANES = [
    [2, ["s2", "long", 11.9, -13.6, 14.8, 21.4, -12.1, 2, 3.4], True],
    [3, ["s3", "cross", -13.1, 11.4, 20.8, 27.0, 11.6, 2, 3.4], False],
    [4, ["s4", "long", 12.6, -10.9, 26.3, 34.0, 11.1, 2, 3.4], False],
    [5, ["s5", "cross", -10.4, 12.1, 33.3, 39.5, -10.6, 2, 3.4], True],
    [6, ["s6", "long", 9.9, -11.6, 38.8, 46.0, -10.1, 2, 4.4], True],
    [7, ["s7", "cross", -11.1, 9.4, 45.3, 53.5, 9.6, 2, 3.4], False],
    [8, ["s8", "long", 10.6, -8.5, 52.8, 61.4, 8.95, 2, 2.4], False],
]
PILLAR = [["kora", "long", -7.5, -12.3, -12.3, 18.4, -9.9, 3, 3.4]]
# from above, by daylight: the hollow in four pieces, plus the two open courts that belong to zone court
HOLLOW = [["shell", "plan", a, b, c, d, 96.0, 165, 1.0, {"hour": 13.4}] for a, b in ((262.0, 43.0), (43.0, -176.0)) for c, d in ((-186.0, 0.0), (0.0, 186.0))] + [
    ["court", "plan", 117.4, 84.6, -40.0, 40.0, 20.0, 36, 1.0, {"hour": 13.4}],
    ["court", "plan", 84.6, 48.0, -28.0, 28.0, 20.0, 30, 1.0, {"hour": 13.4}],
]
SHEETS = {"tower": TOWER, "way": WAY, "yards": YARDS, "floors": [c for _n, q in FLOORS for c in q], "stair": [q[1] for q in LANES] + PILLAR, "hollow": HOLLOW}

# WHAT CLIMBS: the zone in whose drawings it is seen, and its way from the foot up (world x, z); one point alone is a ladder, a rope or a balance. Gold is how a guest goes,
# red is how the house does
UP = [
    ["court", [[0, 97.2], [0, 85.4]]], ["court", [[0, 48], [0, 39.2]]], ["course", [[34.7, 37.5], [34.7, 41.9], [33.6, 41.9], [33.6, 37.8]]], ["course", [[38, -12.2], [38, -14.6]]],
    ["mouth", [[-1.6, -45.4], [-12.4, -45.4], [-12.4, -25.9]]], ["under", [[-46.25, 17.8], [-46.25, 31.4]]], ["under", [[10.2, 16.4], [10.2, 18.7]]],
    ["s2", [[9.15, 6.2], [9.15, -5.7]]], ["s3", [[9.15, -3.1]]], ["s4", [[-7.8, 13.66], [4.7, 13.66]]], ["s5", [[7.6, 3.75], [7.6, -6.1]]], ["s6", [[5.6, 6.2]]],
    ["s7", [[-7.6, -5.75], [-7.6, -7.6], [0, -7.6], [0, -2.9]]], ["s8", [[-8.9, -4.0], [-8.9, 4.9]]], ["s9", [[2.92, -2.92]]],
]
OWN = [["kora", [[-9.9, -9.9]]], ["under", [[-9.9, -9.9]]], ["s2", [[-12.1, -1.0], [-11.85, 10.0]]], ["s3", [[-0.7, 11.6], [9.5, 11.35]]], ["s4", [[11.1, 3.8], [10.85, -9.0]]], ["s5", [[1.5, -10.6], [-8.5, -10.35]]],
       ["s6", [[-10.1, -3.6], [-9.85, 8.0]]], ["s7", [[-7.2, 9.6], [7.5, 9.35]]], ["s8", [[9.2, 8.7], [8.6, -0.9]]]]
RED = (214, 74, 58)
# THE WAY OF A GUEST, unrolled: a room, how many metres one walks in it, where its floor ends if it climbs (None: level), how one leaves it ("" on foot), the hour,
# and what good manners cost there: [the trap's number, what one did]
ROUTE = [
    ["gor.road", 60, -34.0, "", 17.7, None], ["gor.stair", 74, -12.0, "", 0, None], ["gor.fore", 12, None, "", 0, None], ["gat.way", 12, None, "", 0, ["1", "turns the wheel the right way"]],
    ["cou.low", 21, None, "", 18.2, None], ["cou.low", 12, -5.0, "", 0, None], ["cou.up", 36, None, "", 0, None], ["cou.steps", 10, 0.0, "", 0, None], ["tem.porch", 6, None, "", 0, None],
    ["tem.hall", 43, None, "", 19.0, ["2", "kneels on the cushion"]], ["kor.west", 43, None, "", 19.3, ["3", "gives to the bowl"]], ["kor.north", 45, None, "", 0, None], ["kor.east", 43, None, "", 0, None],
    ["mou.cave", 17, None, "", 19.6, ["4", "treads where others have trodden"]], ["mou.throat", 15, None, "", 0, None], ["mou.gullet", 20, 15.0, "", 0, None], ["mou.bridge", 11, None, "", 0, None],
    ["s2.room", 26, None, "stair", 22.0, ["5", "takes the stair"]], ["s3.room", 20, None, "lift", 22.8, ["6", "keeps what was found"]], ["s4.room", 19, None, "", 23.6, ["7", "drinks what is poured"]],
    ["s4.eave", 26, 33.5, "", 0, None], ["s5.room", 18, None, "", 0.6, ["8", "straightens a hat"]], ["s5.glass", 12, 39.0, "", 0, None], ["s6.room", 17, None, "lift", 2.0, ["9", "walks softly"]],
    ["s7.room", 17, None, "stair", 3.4, ["10", "takes the door of honour"]], ["s8.room", 15, None, "", 4.6, ["11", "bows to the master"]], ["s8.behind", 11, 58.5, "", 0, None], ["s9.table", 16, None, "", 5.6, ["12", "shuts the lid again"]],
    ["s9.cell", 5, None, "lift", 0, None], ["s9.crown", 6, None, "", 6.6, None], ["s9.stage", 8, None, "", 0, None],
]
HUE = {"gorge": (78, 84, 108), "court": (92, 40, 44), "temple": (140, 29, 24), "kora": (112, 34, 26), "mouth": (168, 26, 20), "s2": (186, 116, 26), "s3": (190, 150, 58), "s4": (52, 102, 64), "s5": (38, 128, 124),
       "s6": (42, 72, 134), "s7": (92, 56, 134), "s8": (214, 210, 200), "s9": (30, 28, 31), "under": (70, 62, 54), "deep": (36, 32, 44)}
EIGHT = [(142, 22, 32), (216, 137, 26), (201, 161, 54), (47, 107, 60), (31, 143, 140), (34, 64, 127), (85, 48, 127), (232, 228, 218)]
GROUPS = [["temple", "kora", "mouth"], ["under", "deep"], ["shell", "court", "gorge"], ["s2", "s3", "s4"], ["s5", "s6", "s7"], ["s8", "s9"], ["quarters"], ["dojo", "course"]]


def name(c):
    return "%s_%s_%d_%d_%d_%d" % (c[0], c[1], round(c[2] * 10), round(c[3] * 10), round(c[4] * 10), round(c[6] * 100))


def size(c):
    return max(abs(c[2] - c[3]) * 9 / 16, c[5] - c[4]) * 1.02


def cuts(plan, out, which):
    os.makedirs(out, exist_ok=True)
    seen, by = set(), {}
    for w in which:
        for c in SHEETS[w]:
            if name(c) in seen:
                continue
            seen.add(name(c))
            o = plan["frames"][c[0]][0]
            z, m = (c[2] + c[3]) / 2, (c[4] + c[5]) / 2
            at = {"long": [c[6], m, z], "plan": [m, c[6], z], "cross": [z, m, c[6]]}[c[1]]
            j = {"zone": c[0], "cut": c[1], "c": [round(at[i] - o[i], 3) for i in range(3)], "size": round(size(c), 3), "deep": c[7], "bright": c[8], "eye": at, "at": [at[0], at[1], at[2] - 1], "wait": 20, "hide_ui": True,
                 "out": "%s/%s.png" % (out, name(c))}
            j.update(c[9] if len(c) > 9 else {})
            g = next(",".join(g) for g in GROUPS if c[0] in g)
            by.setdefault(g, []).append(j)
    for g, js in by.items():
        with open("%s/%s.json" % (out, g.replace(",", "-")), "w", encoding="utf-8", newline="\n") as f:
            json.dump(js, f, indent=1)
        print("%s/%s.json  --zones=%s  %d drawings" % (out, g.replace(",", "-"), g, len(js)))


def piece(shots, c, s):
    """that cut's own rectangle of the house, `s` pixels to a metre (or nothing, if it has not been drawn)"""
    from PIL import Image
    p = "%s/%s.png" % (shots, name(c))
    if not os.path.exists(p):
        return None
    im = Image.open(p).convert("RGB")
    k = im.height / size(c)
    w, h = abs(c[2] - c[3]) * k, (c[5] - c[4]) * k
    im = im.crop((int(im.width / 2 - w / 2), int(im.height / 2 - h / 2), int(im.width / 2 + w / 2), int(im.height / 2 + h / 2)))
    return im.resize((max(1, round(abs(c[2] - c[3]) * s)), max(1, round((c[5] - c[4]) * s))), Image.LANCZOS)


def stone(im, cs, s, z0, z1, lo, hi, up):
    """what is cut through, in grey with an edge, fading out into the hill: each drawing's own piece of it, at the place where that one was cut"""
    from PIL import Image, ImageFilter
    if TRIS is None:
        return im
    how = cs[0][1]
    all_ = [z for z in ALL if os.path.exists("%s/%s.json" % (TRIS, z))]
    m = None
    done = {}
    for c in cs:
        if c[6] not in done:
            done[c[6]] = solid.solid(TRIS, all_, how, c[6], z0, z1, lo, hi, s, rooms=ROOMS)
        q = done[c[6]]
        if m is None:
            m = np.zeros_like(q) if not up else q.copy()
        x0, x1 = round((z0 - c[2]) * s), round((z0 - c[3]) * s)
        y0, y1 = (round((hi - c[5]) * s), round((hi - c[4]) * s)) if up else (round((c[4] - lo) * s), round((c[5] - lo) * s))
        if up and c is cs[0]:
            continue
        r = 0 if up else round(3.2 * s)      # (a plan: the walls round its own rooms as well)
        x0, y0 = max(0, x0 - r), max(0, y0 - r)
        new = q[y0:y1 + r, x0:x1 + r]
        old = m[y0:y1 + r, x0:x1 + r]
        m[y0:y1 + r, x0:x1 + r] = new if up else np.where(old == 128, 128, np.where(new == 0, old, new))
    a = np.asarray(im).astype(float)
    m = m[:a.shape[0], :a.shape[1]]
    full = np.zeros(a.shape[:2], np.uint8)
    full[:m.shape[0], :m.shape[1]] = m
    air = Image.fromarray(((full == 128) * 255).astype(np.uint8))
    hard = Image.fromarray(((full == 255) * 255).astype(np.uint8))
    r = max(1, round(0.07 * s)) * 2 + 1      # (what is thinner than a hand is not a wall)
    big = hard.filter(ImageFilter.MinFilter(r)).filter(ImageFilter.MaxFilter(r))
    near = np.asarray(air.filter(ImageFilter.GaussianBlur(1.9 * s))).astype(float) / 255
    k = np.clip(near * 3.4, 0, 1)[:, :, None] * (np.asarray(big)[:, :, None] > 0)
    a = np.maximum(a, k * np.array(STONE, float))
    e = (np.asarray(big.filter(ImageFilter.MinFilter(3 if s < 14 else 5))) == 0) & (np.asarray(big) > 0)
    e = e[:, :, None] * np.clip(near * 5, 0, 1)[:, :, None]
    a = a * (1 - 0.8 * e) + 0.8 * e * np.maximum(a, np.array(EDGE, float))
    return Image.fromarray(a.clip(0, 255).astype(np.uint8))


def arrows(im, zones, s, a0, lo, x=0, y=0):
    """what climbs, on a plan whose left end is z = a0 and whose upper edge is x = lo; the arrow's head is at the top of the stair"""
    from PIL import ImageDraw
    d = ImageDraw.Draw(im)
    for table, col in ((OWN, RED), (UP, GOLD)):
        for zone, pts in table:
            if zone not in zones:
                continue
            p = [(x + (a0 - q[1]) * s, y + (q[0] - lo) * s) for q in pts]
            if len(p) == 1:
                r = 0.62 * s
                d.ellipse([p[0][0] - r, p[0][1] - r, p[0][0] + r, p[0][1] + r], outline=col, width=2)
                d.ellipse([p[0][0] - 2, p[0][1] - 2, p[0][0] + 2, p[0][1] + 2], fill=col)
                continue
            d.line(p, fill=col, width=2, joint="curve")
            a, b = np.array(p[-2]), np.array(p[-1])
            u = (b - a) / max(np.hypot(*(b - a)), 1e-6)
            v = np.array([-u[1], u[0]])
            k = max(5.0, 0.55 * s)
            d.polygon([tuple(b + u * 2), tuple(b - u * k + v * k * 0.55), tuple(b - u * k - v * k * 0.55)], fill=col)
            d.ellipse([p[0][0] - 3, p[0][1] - 3, p[0][0] + 3, p[0][1] + 3], fill=col)


def heights(im, y, step=2.0, only=None, col=(104, 94, 76), bold=(150, 134, 104), named=True):
    """the ground's height lines on a plan (y: solid.land), every fifth one heavier and with its height beside it; `only`: where they may be drawn"""
    from PIL import Image, ImageDraw
    a = np.asarray(im).astype(float)
    q = np.floor(np.where(np.isnan(y), -1e4, y) / step)
    e = np.zeros(y.shape, bool)
    e[:, 1:] |= q[:, 1:] != q[:, :-1]
    e[1:, :] |= q[1:, :] != q[:-1, :]
    n = np.isnan(y)
    for ax, k in ((0, 1), (0, -1), (1, 1), (1, -1)):
        e &= ~np.roll(n, k, ax)
    e &= ~n
    if only is not None:
        e &= only
    top = np.maximum(q, np.maximum(np.roll(q, 1, 0), np.roll(q, 1, 1)))
    five = e & (top % 5 == 0)
    for m, c in ((e & ~five, col), (five, bold)):
        a[m] = np.maximum(a[m] * 0.4, np.array(c, float))
    im = Image.fromarray(a.clip(0, 255).astype(np.uint8))
    if named:
        d = ImageDraw.Draw(im)
        said = []
        for r, c in zip(*np.nonzero(five)):
            if (r * 7 + c * 13) % 97 or r < 14 or c < 20 or r > y.shape[0] - 14 or c > y.shape[1] - 20:
                continue
            if any(abs(r - r1) + abs(c - c1) < (330 if t1 == top[r, c] else 90) for r1, c1, t1 in said):
                continue
            said.append((r, c, top[r, c]))
            t = "%d" % round(top[r, c] * step)
            b = d.textbbox((c, r), t, font=font(13), anchor="mm")
            d.rectangle([b[0] - 2, b[1] - 1, b[2] + 2, b[3] + 1], fill=tuple(int(v) for v in np.asarray(im)[max(r - 9, 0), c]))
            d.text((c, r), t, font=font(13), fill=bold, anchor="mm")
    return im


def rows(d, names, y, colour=CREAM):
    """names under a drawing, each at its own place, in as many lines as it takes for none to lie over another"""
    ends = []
    for X, nm in names:
        w = d.textlength(nm, font=font(16))
        k = next((i for i, e in enumerate(ends) if e < X - w / 2 - 8), len(ends))
        if k == len(ends):
            ends.append(0)
        ends[k] = X + w / 2
        d.line([(X, y), (X, y + 10 + 20 * k)], fill=GOLD, width=2)
        d.text((X, y + 12 + 20 * k), nm, font=font(16), fill=colour, anchor="ma")


def lay(shots, cs, s, z0, z1, lo, hi, up):
    """cuts laid together: from world z0 (left) to z1, from lo to hi (heights upward, or west to east downward)"""
    from PIL import Image
    im = Image.new("RGB", (round((z0 - z1) * s), round((hi - lo) * s)), BLACK)
    n = 0
    for c in cs:
        q = piece(shots, c, s)
        if q is None:
            continue
        n += 1
        x = round((z0 - c[2]) * s)
        y = round((hi - c[5]) * s) if up else round((c[4] - lo) * s)
        # (what is black in a later drawing is stone, not a hole into an earlier one; but the outside lies behind them all, where a room's own rectangle is empty)
        a = np.asarray(q).astype(int).max(axis=2)
        m = Image.fromarray(((a > 7) * 255).astype("u1")) if c[0] != cs[0][0] and cs[0][0] == "shell" else None
        im.paste(q, (x, y), m)
    return stone(im, cs, s, z0, z1, lo, hi, up), n


def head(d, w, title, sub):
    d.text((48, 30), title, font=font(38), fill=CREAM)
    d.text((48, 78), sub, font=font(20, italic=True), fill=DIM)
    d.text((w - 48, 40), "THE BLACK NINTH · THE DRY HOLLOW", font=font(17), fill=DIM, anchor="ra")


def route(plan, out):
    """what one walks, unrolled: metres walked along the sheet, metres above the temple's floor up it, every room at its own height, in the colour of its stuff"""
    from PIL import Image, ImageDraw
    k = 2                                               # (drawn at twice the size)
    s = 4.6 * k
    lo, hi = -46.0, 76.0
    rooms = {r["id"]: r for r in plan["rooms"]}
    at, x = [], 0.0
    for rid, long, to, by, hour, trap in ROUTE:
        r = rooms[rid]
        y = r["y"]
        at.append([r, x, long, y, to if to is not None else y, by, hour, trap])
        x += long + (7.0 if by else 0.0)
    W, H = round((x + 14) * s) + 150 * k, round((hi - lo) * s) + 372 * k
    im = Image.new("RGB", (W, H), BLACK)
    d = ImageDraw.Draw(im)
    X = lambda v: 100 * k + v * s                       # noqa: E731
    Y = lambda v: 262 * k + (hi - v) * s                # noqa: E731
    f = lambda n, **o: font(n * k, **o)                 # noqa: E731
    for m in range(-40, 71, 10):
        d.line([(X(0), Y(m)), (X(x + 4), Y(m))], fill=(36, 33, 29) if m else (74, 66, 50), width=k)
        d.text((X(0) - 10 * k, Y(m)), "%+d m" % m if m else "0", font=f(14), fill=DIM, anchor="rm")
    line = []
    for i, (r, a, ln, y0, y1, by, hour, trap) in enumerate(at):
        z = r["zone"]
        col = HUE[z]
        h = min(r["h"], 14.0) if r["open"] else r["h"]
        q = [(X(a), Y(y0)), (X(a + ln), Y(y1)), (X(a + ln), Y(y1 + h)), (X(a), Y(y0 + h))]
        if r["open"]:                                   # (out of doors: no ceiling, the colour thins out into the night)
            for j in range(28):
                u = j / 28.0
                c = tuple(round(b + (v - b) * (1 - u) ** 1.4) for v, b in zip(col, BLACK))
                d.polygon([(X(a), Y(y0 + h * u)), (X(a + ln), Y(y1 + h * u)), (X(a + ln), Y(y1 + h * (u + 1 / 28.0))), (X(a), Y(y0 + h * (u + 1 / 28.0)))], fill=c)
        elif r["id"] == "s9.crown":                     # (the one room with all of them in it)
            for j, c in enumerate(EIGHT[::-1]):         # (crimson is the uppermost; over it there is something that is not seen)
                d.rectangle([X(a), Y(y0 + h * (0.12 + 0.085 * (j + 1))), X(a + ln), Y(y0 + h * (0.12 + 0.085 * j))], fill=c)
            d.rectangle([X(a), Y(y0 + h), X(a + ln), Y(y0)], outline=DIM, width=k)
        else:
            d.polygon(q, fill=col)
            if z == "s9":
                d.line([q[3], q[2]], fill=GOLD, width=k)
        line += [(X(a), Y(y0)), (X(a + ln), Y(y1))]
        if by:                                          # (a stair, a balance, a rope: straight up between two rooms)
            y2 = at[i + 1][3]
            u = X(a + ln + 3.5)
            line += [(u, Y(y1)), (u, Y(y2))]
    d.line(line, fill=GOLD, width=3 * k, joint="curve")
    # the names, over all the rooms, and the hour at which one is there
    seen = set()
    for r, a, ln, y0, y1, by, hour, trap in at:
        h = min(r["h"], 14.0) if r["open"] else r["h"]
        if r["id"] not in seen and r["id"] not in ("cou.steps", "mou.throat", "s9.cell", "gat.way", "gor.fore"):
            seen.add(r["id"])
            t = Image.new("L", (560 * k, 26 * k), 0)
            ImageDraw.Draw(t).text((0, 0), r["name"], font=f(17), fill=255)
            t = t.crop(t.getbbox()).rotate(52, expand=True, resample=Image.BICUBIC)
            im.paste(Image.new("RGB", t.size, CREAM), (round(X(a + ln / 2) - 6 * k), round(Y(max(y0, y1) + h) - t.height - 8 * k)), t)
        if hour:
            d.line([(X(a + 1), Y(lo + 3.0)), (X(a + 1), Y(lo + 1.0))], fill=GOLD, width=k)
            d.text((X(a + 1), Y(lo + 0.6)), "%d:%02d" % (int(hour), round((hour % 1) * 60)), font=f(16), fill=GOLD, anchor="ma")
        if trap:                                        # (what good manners cost: a small tooth in the floor, its number, and what one did)
            u, v = X(a + ln * 0.5), Y(y0)
            d.polygon([(u - 7 * k, v + 5 * k), (u + 7 * k, v + 5 * k), (u, v + 19 * k)], fill=RED)
            d.text((u + 13 * k, v + 5 * k), trap[0], font=f(15, bold=True), fill=(236, 140, 116))
            d.text((u + (28 if len(trap[0]) < 2 else 36) * k, v + 5 * k), trap[1], font=f(15, italic=True), fill=(222, 120, 100))
    # and down again, as those go who live here: in the wall to the black water; or by the ninth vat to what the house stands on, and out behind the ninth niche
    e = at[-1]
    u = X(e[1] + e[2] + 5)
    fore = next(q for q in at if q[0]["id"] == "gor.fore")
    back = [(X(e[1] + e[2]), Y(65.0)), (u, Y(65.0)), (u, Y(-12.0)), (X(520), Y(-12.0)), (X(520), Y(-42.0)), (X(330), Y(-42.0)), (X(330), Y(-24.0)), (X(fore[1] + 5), Y(-24.0)), (X(fore[1] + 5), Y(-12.0))]
    for (x0, y0), (x1, y1) in zip(back, back[1:]):
        n = max(1, round(np.hypot(x1 - x0, y1 - y0) / (11 * k)))
        for j in range(n):
            d.line([(x0 + (x1 - x0) * j / n, y0 + (y1 - y0) * j / n), (x0 + (x1 - x0) * (j + 0.55) / n, y0 + (y1 - y0) * (j + 0.55) / n)], fill=RED, width=2 * k)
    for rid, a, ln in (("und.water", 566, 34), ("und.vats", 528, 22), ("dee.quiet", 486, 27), ("dee.bed", 444, 34)):
        r = rooms[rid]
        d.rectangle([X(a), Y(r["y"] + r["h"]), X(a + ln), Y(r["y"])], fill=HUE[r["zone"]], outline=DIM, width=k)
        d.text((X(a + ln / 2), Y(r["y"] + r["h"]) - 6 * k), r["name"], font=f(16), fill=CREAM, anchor="ms")
    d.text((u - 10 * k, Y(30.0)), "and down again,\nas those go who live here:\nin the wall", font=f(16, italic=True), fill=(222, 120, 100), anchor="ra", align="right")
    d.text((X(330) - 14 * k, Y(-24.0) + 8 * k), "a crawl, to the ninth niche: where one stood on the first evening", font=f(16, italic=True), fill=(222, 120, 100), anchor="ra")
    d.text((W - 48 * k, H - 30 * k), "every room at its own length and height, in the colour of its stuff; along the foot the hour; a tooth is a trap, and what one did to spring it", font=f(17, italic=True), fill=DIM, anchor="ra")
    im = im.resize((W // k, H // k), Image.LANCZOS)
    scale_bar(ImageDraw.Draw(im), 100, im.height - 38, s / k, 50)
    head(ImageDraw.Draw(im), im.width, "The way through, unrolled", "from the last bend of the road to the end of the planks: about %d metres, and a hundred up" % (round(x / 10.0) * 10))
    im.save("%s/00_route.jpg" % out, quality=90)
    print("00_route.jpg: %d metres" % round(x))


def tower(plan, shots, out):
    from PIL import Image, ImageDraw
    z0, z1, lo, hi = 42.0, -47.0, -44.0, 82.0
    im0, n = lay(shots, TOWER, T, z0, z1, lo, hi, True)
    if not n:
        return
    im = Image.new("RGB", (im0.width + 620, im0.height + 190), BLACK)
    im.paste(im0, (40, 130))
    d = ImageDraw.Draw(im)
    what = [(72.5, "", "the spire"), (65.0, "", "The Morning"), (58.5, "IX", "The Shadow Abbot's Chambers"), (53.0, "VIII", "The Room Without a Shadow"), (45.5, "VII", "The Veil"), (39.0, "VI", "The Sleepers"), (33.5, "V", "The Wardrobe of Other People"),
            (26.5, "IV", "The Garden of Bad Herbs"), (21.0, "III", "The Counting House"), (15.0, "II", "The Library of Errors"), (0.0, "I", "The Hall of the Turned Wheel"), (-12.0, "", "The Black Water"), (-42.0, "", "The Guest")]
    for z, m in ((plan.get("zones", {}), None),):
        for y, num, nm in what:
            Y = 130 + (hi - y) * T
            X = 40 + im0.width
            d.line([(X + 6, Y), (X + 56, Y)], fill=GOLD, width=2)
            d.text((X + 70, Y), num, font=font(22, bold=True), fill=GOLD, anchor="lm")
            d.text((X + 130, Y), nm, font=font(23), fill=CREAM, anchor="lm")
            d.text((X + 130, Y + 24), "%+.1f m" % y, font=font(16), fill=DIM, anchor="lm")
    # what stands behind the picture: the ninth vat with the stair in it (projected from 37.5 m west), and the passage from its foot to the cavern
    px = lambda z, y: (40 + (42.0 - z) * T, 130 + (hi - y) * T)      # noqa: E731
    vx0, vy0 = px(25.6, -12.2)
    vx1, vy1 = px(20.4, -33.3)
    for e0, e1 in (((vx0, vy0), (vx1, vy0)), ((vx1, vy0), (vx1, vy1)), ((vx1, vy1), (vx0, vy1)), ((vx0, vy1), (vx0, vy0))):
        segs = max(4, int(math.hypot(e1[0] - e0[0], e1[1] - e0[1]) / 12))
        for k in range(segs):
            u, v = k / segs, (k + 0.55) / segs
            d.line([(e0[0] + (e1[0] - e0[0]) * u, e0[1] + (e1[1] - e0[1]) * u), (e0[0] + (e1[0] - e0[0]) * v, e0[1] + (e1[1] - e0[1]) * v)], fill=GOLD, width=2)
    a, b = px(20.6, -32.2), px(17.4, -41.0)
    for k in range(9):
        u, v = k / 9, (k + 0.55) / 9
        d.line([(a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u), (a[0] + (b[0] - a[0]) * v, a[1] + (b[1] - a[1]) * v)], fill=GOLD, width=2)
    d.text(px(25.9, -22.0), "the ninth vat,\nand the stair in it\n(projected from 37.5 m west)", font=font(18, italic=True), fill=CREAM, anchor="rm", align="right")
    d.text((a[0] - 14, a[1] + 60), "the Quiet", font=font(18, italic=True), fill=CREAM, anchor="rm")
    scale_bar(d, 48, im.height - 44, T, 20)
    d.text((im.width - 48, im.height - 40), "cut from south to north through the axis, the ninth storey through the old man's cell; seen from the east", font=font(17, italic=True), fill=DIM, anchor="ra")
    head(d, im.width, "The tower, from the Guest to the morning", "what the hall stands on, what stands on the hall, and the stone between them")
    im.save("%s/01_tower.jpg" % out, quality=90)
    print("01_tower.jpg: %d of %d cuts" % (n, len(TOWER)))


def way(plan, shots, out):
    from PIL import Image, ImageDraw
    s = 8.0
    im0, n = lay(shots, WAY, s, 262.0, -47.0, -42.0, 40.0, True)
    if not n:
        return
    im = Image.new("RGB", (im0.width + 96, im0.height + 216), BLACK)
    im.paste(im0, (48, 130))
    d = ImageDraw.Draw(im)
    rows(d, [(48 + (262.0 - z) * s, nm) for z, nm in ((256, "the bar"), (215, "the first of the eight"), (150, "the eighth"), (136, "the ninth plinth"), (124, "the Gate of Left Hands"), (101, "the lower court"), (66, "the upper court"), (43, "the steps"), (12, "the hall"), (-19, "the walk"), (-36, "the Mouth"))], 130 + im0.height + 4)
    scale_bar(d, 48, im.height - 34, s, 50)
    head(d, im.width, "The way in", "from the last bend of the road to the giant that is sitting at the back of the house")
    im.save("%s/02_way_in.jpg" % out, quality=90)
    print("02_way_in.jpg: %d of %d cuts" % (n, len(WAY)))


def floors(_plan, shots, out):
    from PIL import Image, ImageDraw
    s, big = 15.0, 15.0
    cell = int(29.5 * s)
    W, H = 96 + int(85.6 * big) , 0
    n = 0
    g, k = lay(shots, FLOORS[0][1], big, 38.7, -46.9, -24.8, 24.8, False)
    n += k
    H = 140 + g.height + 60 + 2 * (cell + 46) + 60
    W = max(W, 96 + 4 * (cell + 18))
    im = Image.new("RGB", (W, H), BLACK)
    d = ImageDraw.Draw(im)
    im.paste(g, ((W - g.width) // 2, 140))
    arrows(im, ["kora", "mouth"], big, 38.7, -24.8, (W - g.width) // 2, 140)
    d.text((W // 2, 140 + g.height + 10), "I  " + FLOORS[0][0], font=font(22), fill=CREAM, anchor="ma")
    for i, (nm, cs) in enumerate(FLOORS[1:]):
        c = cs[0]
        q, k = lay(shots, cs, s, c[2], c[3], c[4], c[5], False)
        n += k
        x = 48 + (i % 4) * (cell + 18) + (cell - q.width) // 2
        y = 140 + g.height + 60 + (i // 4) * (cell + 46)
        im.paste(q, (x, y + (cell - q.height) // 2))
        arrows(im, [c[0]], s, c[2], c[4], x, y + (cell - q.height) // 2)
        d.text((48 + (i % 4) * (cell + 18) + cell // 2, y + cell + 6), nm, font=font(22), fill=CREAM, anchor="ma")
    scale_bar(d, 48, H - 42, s, 10)
    d.text((W - 48, H - 38), "north is to the right; each floor cut at the height of one's eyes. An arrow climbs, a ring is a ladder, a rope or a balance: gold for guests, red for the house", font=font(17, italic=True), fill=DIM, anchor="ra")
    head(d, W, "Nine floors", "each a little smaller than the one it stands on")
    im.save("%s/03_floors.jpg" % out, quality=90)
    print("03_floors.jpg: %d cuts" % n)


def yards(_plan, shots, out):
    from PIL import Image, ImageDraw
    s = 9.0
    Z0, Z1, X0, X1 = 146.0, -62.0, -76.0, 70.0
    a, n = lay(shots, YARDS[1:], s, Z0, Z1, X0, X1, False)
    b, m = lay(shots, YARDS[:1], s, Z0, Z1, -50.0, 31.0, False)
    if not n + m:
        return
    if TRIS:
        a = heights(a, solid.land(TRIS, "shell", Z0, Z1, X0, X1, s), only=np.asarray(a).max(2) < 40)
    im = Image.new("RGB", (a.width + 96, a.height + b.height + 260), BLACK)
    d = ImageDraw.Draw(im)
    im.paste(a, (48, 130))
    im.paste(b, (48, 130 + a.height + 50))
    arrows(im, ["court", "course", "mouth", "kora"], s, Z0, X0, 48, 130)
    arrows(im, ["under"], s, Z0, -50.0, 48, 130 + a.height + 50)
    d.text((52, 130 + a.height + 20), "and under it all, twelve metres down", font=font(20, italic=True), fill=DIM)
    scale_bar(d, 48, im.height - 42, s, 20)
    d.text((im.width - 48, im.height - 38), "north is to the right; height lines every two metres, counted from the temple's floor", font=font(17, italic=True), fill=DIM, anchor="ra")
    head(d, im.width, "The house on its hill", "the gate, the two courts, the dojo and the course on one's right, the sleepers on one's left, the hall with the walk round it, and the Mouth")
    im.save("%s/04_yards.jpg" % out, quality=90)
    print("04_yards.jpg: %d cuts" % (n + m))


def stair(plan, shots, out):
    """the stair in the walls, unrolled: the four sides of the tower one after another, and what a guest has to do meanwhile"""
    from PIL import Image, ImageDraw
    s = 14.0
    lo, hi = -12.6, 66.0
    X = 7.4                      # (metres from the left)
    got = []
    for n, c, left in LANES:
        q = piece(shots, c, s)
        if q is None:
            continue
        q = stone(q, [c], s, c[2], c[3], c[4], c[5], True)
        got.append([n, c, q.transpose(Image.FLIP_LEFT_RIGHT) if left else q, X])
        X += abs(c[2] - c[3]) - 1.3
    if not got:
        return
    im = Image.new("RGB", (round((X + 3.0) * s) + 96, round((hi - lo) * s) + 210), BLACK)
    d = ImageDraw.Draw(im)
    for c in PILLAR:
        q = piece(shots, c, s)
        if q is not None:
            im.paste(stone(q, [c], s, c[2], c[3], c[4], c[5], True), (48 + round(0.6 * s), 130 + round((hi - c[5]) * s)))
    names = {2: "II   the Library of Errors", 3: "III   the Counting House", 4: "IV   the Garden of Bad Herbs", 5: "V   the Wardrobe", 6: "VI   the Sleepers", 7: "VII   the Veil", 8: "VIII   the White Room"}
    for n, c, q, x in got:
        im.paste(q, (48 + round(x * s), 130 + round((hi - c[5]) * s)))
        d.text((48 + (x + 1.6) * s, 130 + (hi - c[4]) * s + 8), names[n], font=font(18), fill=CREAM)
        d.text((48 + (x + 1.6) * s, 130 + (hi - c[4]) * s + 31), "%s wall" % {"W": "west", "S": "south", "E": "east", "N": "north"}["WSENWSE"[n - 2]], font=font(15, italic=True), fill=DIM)
    d.text((48 + 3.0 * s, 130 + (hi + 12.3) * s + 8), "the hollow pillar", font=font(18), fill=CREAM, anchor="ma")
    d.text((48 + 3.0 * s, 130 + (hi + 12.3) * s + 31), "from the black water", font=font(15, italic=True), fill=DIM, anchor="ma")
    # and the other way up
    y = 130 + 34.0 * s
    x = 48 + (X - 58.0) * s
    d.text((x, y), "Meanwhile, a guest", font=font(24), fill=CREAM)
    for i, (a, b) in enumerate((("to the second storey", "walks up a tongue, and down a throat that climbs"), ("to the third", "takes a stair of paper, which folds"), ("to the fourth", "is weighed"),
                                ("to the fifth", "goes outside, in the snow"), ("to the sixth", "straightens a hat before the wrong glass"), ("to the seventh", "climbs the sleepers' rope"),
                                ("to the eighth", "has taken the door of honour, or the stair beside it"), ("to the ninth", "finds that one of the nine turns round"), ("to the morning", "goes through an old man's cell"))):
        d.text((x, y + 44 + i * 29), a, font=font(18), fill=GOLD)
        d.text((x + 13.5 * s, y + 44 + i * 29), b, font=font(18, italic=True), fill=CREAM)
    scale_bar(d, 280, im.height - 40, s, 10)
    d.text((im.width - 48, im.height - 36), "the tower's four walls laid out one after another; every storey has a panel that nobody has been told of", font=font(17, italic=True), fill=DIM, anchor="ra")
    head(d, im.width, "Nobody who lives here uses the stairs", "a metre and a third of the wall is a stair of its own, from the cistern to the back of the lord's chair")
    im.save("%s/05_the_stair_in_the_wall.jpg" % out, quality=90)
    print("05_the_stair_in_the_wall.jpg: %d of %d cuts" % (len(got), len(LANES)))


def hollow(_plan, shots, out):
    """the Dry Hollow from above"""
    from PIL import Image, ImageDraw
    s = 4.5
    Z0, Z1, X0, X1 = 262.0, -176.0, -186.0, 186.0
    im0, n = lay(shots, HOLLOW, s, Z0, Z1, X0, X1, False) if all(piece(shots, c, s) for c in HOLLOW) else (None, 0)
    if TRIS is None and not n:
        return
    y = solid.land(TRIS, "shell", Z0, Z1, X0, X1, s) if TRIS else None
    if not n:
        # (no picture yet: the ground alone, lit from the notch in the east)
        g = np.where(np.isnan(y), np.nanmin(y), y)
        gx, gy = np.gradient(g, axis=1) * s, np.gradient(g, axis=0) * s
        l = (0.62 * gy + 0.35 * gx + 0.6) / np.sqrt(1 + gx * gx + gy * gy)
        im0 = Image.fromarray((np.clip(l, 0.05, 1)[:, :, None] * np.array([118, 104, 88])).astype(np.uint8))
    if y is not None:
        im0 = heights(im0, y, col=(176, 156, 120), bold=(226, 204, 158))
    im = Image.new("RGB", (im0.width + 96, im0.height + 210), BLACK)
    im.paste(im0, (48, 130))
    d = ImageDraw.Draw(im)
    for x, z, nm, a in ((34, 252, "the last bend", "ls"), (-26, 178, "the eight who lean", "ms"), (-22, 134, "the ninth plinth", "ms"), (0, 101, "the lower court", "mm"), (44, 62, "the dojo", "ls"), (50, 10, "the Eight Kindnesses", "ls"),
                        (-66, 62, "the kitchen's yard", "rs"), (-62, 40, "the sleepers", "rs"), (0, -52, "the Mouth, in its crag", "ls")):
        d.text((48 + (Z0 - z) * s, 130 + (x - X0) * s), nm, font=font(18, italic=True), fill=CREAM, anchor=a, stroke_width=2, stroke_fill=BLACK)
    # what hangs over it, and where the sun comes from
    c = np.array([48 + (Z0 + 128) * s, 130 + (150 - X0) * s])
    for az, nm, col in ((0.0, "north", DIM), (32.6, "the planet, always", GOLD), (83.5, "the sun, half an hour a day", GOLD)):
        u = np.array([np.cos(np.radians(az)), np.sin(np.radians(az))])
        e = c + u * 74
        d.line([tuple(c), tuple(e)], fill=col, width=2)
        v = np.array([-u[1], u[0]])
        d.polygon([tuple(e + u * 9), tuple(e + v * 5), tuple(e - v * 5)], fill=col)
        d.text(tuple(e + u * 14 + np.array([4, 0])), nm, font=font(16), fill=col, anchor="lm" if az < 60 else "la", stroke_width=2, stroke_fill=BLACK)
    scale_bar(d, 48, im.height - 42, s, 50)
    d.text((im.width - 48, im.height - 38), "north is to the right; height lines every two metres, counted from the temple's floor", font=font(17, italic=True), fill=DIM, anchor="ra")
    head(d, im.width, "The Dry Hollow", "one road in; a hill in the middle, with a house on it that the sun finds for half an hour a day")
    im.save("%s/06_the_hollow.jpg" % out, quality=90)
    print("06_the_hollow.jpg: %d of %d cuts" % (n, len(HOLLOW)))


if __name__ == "__main__":
    if len(sys.argv) > 5 and sys.argv[1] == "sheets":
        TRIS = sys.argv[5]
    if len(sys.argv) < 4 or sys.argv[1] not in ("cuts", "sheets"):
        sys.exit(__doc__)
    with open(sys.argv[2], encoding="utf-8") as fh:
        P = json.load(fh)
    ROOMS = P["rooms"]
    if sys.argv[1] == "cuts":
        cuts(P, sys.argv[3], sys.argv[4].split(",") if len(sys.argv) > 4 else list(SHEETS))
    else:
        os.makedirs(sys.argv[4], exist_ok=True)
        route(P, sys.argv[4])
        tower(P, sys.argv[3], sys.argv[4])
        way(P, sys.argv[3], sys.argv[4])
        floors(P, sys.argv[3], sys.argv[4])
        yards(P, sys.argv[3], sys.argv[4])
        stair(P, sys.argv[3], sys.argv[4])
        hollow(P, sys.argv[3], sys.argv[4])
