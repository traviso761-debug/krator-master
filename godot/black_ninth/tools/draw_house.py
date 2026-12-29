#!/usr/bin/env python3
"""The Black Ninth's drawings, made from the building and not beside it: every room cut open by the scene's own camera (sanctum.gd, "cut"), and
the pieces laid together at one scale: the tower from the pit under it to the morning on top of it, the way in, the nine floors, the courts.

    G="godot --headless --path godot"                                  # every Godot run through tools/harness.py lock, see CLAUDE.md
    $G --script res://black_ninth/tools/audit_plan.gd -- --dump=/tmp/plan.json
    python3 godot/black_ninth/tools/draw_house.py cuts /tmp/plan.json /tmp/cuts [tower,floors,way,yards]     # /tmp/cuts/<zones>.json
    godot --path godot --resolution 1920x1080 res://black_ninth.tscn -- --zones=<zones> --shot-batch=/tmp/cuts/<zones>.json
    $G --script res://sanctum/tools/dump_tris.gd ...                                                         # the triangles, for the stone (see dump_tris.gd)
    python3 godot/black_ninth/tools/draw_house.py sheets /tmp/plan.json /tmp/cuts /tmp/sheets [/tmp/triangles]

North is to the right on every sheet: one walks from the left to the right. What a wall is made of is black in the pictures, because nothing is drawn there; with a dump of
the house's triangles it is laid in grey, with an edge (sanctum/tools/solid.py finds what of a cut is stone), and the hill has its height lines. Needs Pillow and numpy."""
import json
import os
import sys

import numpy as np

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "sanctum", "tools"))
from draw_plan import BLACK, CREAM, DIM, GOLD, font, scale_bar  # noqa: E402  (one hand for both houses' sheets)
import solid  # noqa: E402

TRIS = None        # the folder with the house's triangles, if there is one
ALL = ["shell", "court", "gorge", "temple", "kora", "mouth", "under", "deep", "quarters", "dojo", "course", "s2", "s3", "s4", "s5", "s6", "s7", "s8", "s9"]
STONE, EDGE = (56, 54, 57), (142, 134, 120)

# A CUT: zone, "long" (seen from the east) or "plan" (from above), world z from .. to (south to north), then the heights (long) or west .. east (plan), where it
# is cut (x, or y), how deep it looks, how bright; a later one lies over an earlier one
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
    ["s9", "long", 8.8, -8.8, 58.25, 71.3, 0.05, 16, 2.2],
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
SHEETS = {"tower": TOWER, "way": WAY, "yards": YARDS, "floors": [c for _n, q in FLOORS for c in q]}
GROUPS = [["temple", "kora", "mouth"], ["under", "deep"], ["shell", "court", "gorge"], ["s2", "s3", "s4"], ["s5", "s6", "s7"], ["s8", "s9"], ["quarters"], ["dojo", "course"]]


def name(c):
    return "%s_%s_%d_%d_%d_%d" % (c[0], c[1], round(c[2] * 10), round(c[3] * 10), round(c[4] * 10), round(c[6] * 100))


def size(c):
    return max((c[2] - c[3]) * 9 / 16, c[5] - c[4]) * 1.02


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
            at = [c[6], m, z] if c[1] == "long" else [m, c[6], z]
            j = {"zone": c[0], "cut": c[1], "c": [round(at[i] - o[i], 3) for i in range(3)], "size": round(size(c), 3), "deep": c[7], "bright": c[8], "eye": at, "at": [at[0], at[1], at[2] - 1], "wait": 20, "hide_ui": True,
                 "out": "%s/%s.png" % (out, name(c))}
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
    w, h = (c[2] - c[3]) * k, (c[5] - c[4]) * k
    im = im.crop((int(im.width / 2 - w / 2), int(im.height / 2 - h / 2), int(im.width / 2 + w / 2), int(im.height / 2 + h / 2)))
    return im.resize((max(1, round((c[2] - c[3]) * s)), max(1, round((c[5] - c[4]) * s))), Image.LANCZOS)


def stone(im, cs, s, z0, z1, lo, hi, up):
    """what is cut through, in grey with an edge, fading out into the hill: each drawing's own piece of it, at the place where that one was cut"""
    from PIL import Image, ImageFilter
    if TRIS is None:
        return im
    how = "long" if up else "plan"
    all_ = [z for z in ALL if os.path.exists("%s/%s.json" % (TRIS, z))]
    m = None
    done = {}
    for c in cs:
        if c[6] not in done:
            done[c[6]] = solid.solid(TRIS, all_, how, c[6], z0, z1, lo, hi, s)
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
    scale_bar(d, 48, im.height - 44, T, 20)
    d.text((im.width - 48, im.height - 40), "cut from south to north through the axis; seen from the east", font=font(17, italic=True), fill=DIM, anchor="ra")
    head(d, im.width, "The tower, from the Guest to the morning", "what the hall stands on, what stands on the hall, and the stone between them")
    im.save("%s/01_tower.jpg" % out, quality=90)
    print("01_tower.jpg: %d of %d cuts" % (n, len(TOWER)))


def way(plan, shots, out):
    from PIL import Image, ImageDraw
    s = 8.0
    im0, n = lay(shots, WAY, s, 262.0, -47.0, -42.0, 40.0, True)
    if not n:
        return
    im = Image.new("RGB", (im0.width + 96, im0.height + 200), BLACK)
    im.paste(im0, (48, 130))
    d = ImageDraw.Draw(im)
    for z, nm in ((256, "the bar"), (215, "the first of the eight"), (150, "the eighth"), (136, "the ninth plinth"), (124, "the Gate of Left Hands"), (101, "the lower court"), (66, "the upper court"), (43, "the steps"), (12, "the hall"), (-19, "the walk"), (-36, "the Mouth")):
        X = 48 + (262.0 - z) * s
        d.line([(X, 130 + im0.height + 4), (X, 130 + im0.height + 14)], fill=GOLD, width=2)
        d.text((X, 130 + im0.height + 18), nm, font=font(16), fill=CREAM, anchor="ma")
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
    d.text((W // 2, 140 + g.height + 10), "I  " + FLOORS[0][0], font=font(22), fill=CREAM, anchor="ma")
    for i, (nm, cs) in enumerate(FLOORS[1:]):
        c = cs[0]
        q, k = lay(shots, cs, s, c[2], c[3], c[4], c[5], False)
        n += k
        x = 48 + (i % 4) * (cell + 18) + (cell - q.width) // 2
        y = 140 + g.height + 60 + (i // 4) * (cell + 46)
        im.paste(q, (x, y + (cell - q.height) // 2))
        d.text((48 + (i % 4) * (cell + 18) + cell // 2, y + cell + 6), nm, font=font(22), fill=CREAM, anchor="ma")
    scale_bar(d, 48, H - 42, s, 10)
    d.text((W - 48, H - 38), "north is to the right; each floor cut at the height of one's eyes", font=font(17, italic=True), fill=DIM, anchor="ra")
    head(d, W, "Nine floors", "each a little smaller than the one it stands on")
    im.save("%s/03_floors.jpg" % out, quality=90)
    print("03_floors.jpg: %d cuts" % n)


def yards(_plan, shots, out):
    from PIL import Image, ImageDraw
    s = 9.0
    a, n = lay(shots, YARDS[1:], s, 131.0, -47.0, -61.0, 57.0, False)
    b, m = lay(shots, YARDS[:1], s, 131.0, -47.0, -50.0, 31.0, False)
    im = Image.new("RGB", (a.width + 96, a.height + b.height + 260), BLACK)
    d = ImageDraw.Draw(im)
    im.paste(a, (48, 130))
    im.paste(b, (48, 130 + a.height + 50))
    d.text((52, 130 + a.height + 20), "and under it all, twelve metres down", font=font(20, italic=True), fill=DIM)
    scale_bar(d, 48, im.height - 42, s, 20)
    head(d, im.width, "The house on its hill", "the gate, the two courts, the dojo and the course on one's right, the sleepers on one's left, the hall with the walk round it, and the Mouth")
    im.save("%s/04_yards.jpg" % out, quality=90)
    print("04_yards.jpg: %d cuts" % (n + m))


if __name__ == "__main__":
    if len(sys.argv) > 5 and sys.argv[1] == "sheets":
        TRIS = sys.argv[5]
    if len(sys.argv) < 4 or sys.argv[1] not in ("cuts", "sheets"):
        sys.exit(__doc__)
    with open(sys.argv[2], encoding="utf-8") as fh:
        P = json.load(fh)
    if sys.argv[1] == "cuts":
        cuts(P, sys.argv[3], sys.argv[4].split(",") if len(sys.argv) > 4 else list(SHEETS))
    else:
        os.makedirs(sys.argv[4], exist_ok=True)
        tower(P, sys.argv[3], sys.argv[4])
        way(P, sys.argv[3], sys.argv[4])
        floors(P, sys.argv[3], sys.argv[4])
        yards(P, sys.argv[3], sys.argv[4])
