#!/usr/bin/env python3
"""The Sanctum's drawings, made from the building and not beside it: every room cut open by the scene's own camera (sanctum.gd,
"cut") and laid out as an architect would, section over plan at one scale, with the names and measures of the plan's data.

    G="godot --headless --path godot"                                  # every Godot run through tools/harness.py lock, see CLAUDE.md
    $G --script res://sanctum/tools/dump_plan.gd -- --out=/tmp/plan.json
    python3 godot/sanctum/tools/draw_plan.py cuts /tmp/plan.json /tmp/cuts          # writes /tmp/cuts/wide.json and tall.json
    godot --path godot --resolution 1920x1080 res://sanctum.tscn -- --shot-batch=/tmp/cuts/wide.json
    godot --path godot --resolution 1080x1920 res://sanctum.tscn -- --shot-batch=/tmp/cuts/tall.json
    python3 godot/sanctum/tools/draw_plan.py sheets /tmp/plan.json /tmp/cuts /tmp/sheets
    python3 godot/sanctum/tools/draw_plan.py rooms /tmp/plan.json godot/sanctum/PLAN.md      # the table of rooms between its two marks

What a wall is made of is black because nothing is drawn there: the poche costs nothing. Needs Pillow."""
import json
import math
import os
import sys

# zone: (z where the sheet begins, z where it ends), the heights shown, half the width shown, the height the plan is cut at, how much
# brighter than one sees it (plan, section), how deep the plan looks; "x": the section beside the axis, where what stands on it is to be
# seen and not cut open; "to": how much of the plan is shown on the right hand of the way, if less than "w"; "back": how far behind the cut
# a section looks; "then": from this z on the drawing is made again, exposed for darker rooms (plan, section); "marks": where a room's number
# goes when its middle is taken; "show": the heights the sheet shows, if fewer than were drawn; "hide": (z, z, y, y), a corner of the section
# left black (the neighbour's stand-in walls under the roof)
CUTS = {
    "gate": {"z": (124, -36), "y": (-4, 64), "w": 64, "cut": 2.4, "k": (1.0, 1.0), "deep": 6, "x": 7.0},
    "petitions": {"z": (4, -70), "y": (-2, 28), "w": 25, "cut": 3.8, "k": (2.6, 1.4), "deep": 8, "x": 2.4},
    "register": {"z": (2, -54), "y": (-1.5, 15), "w": 17, "cut": 3.4, "k": (1.2, 1.3), "deep": 6, "x": 1.8},
    "undercroft": {"z": (2, -133), "y": (-3, 58), "w": 47, "cut": 4.6, "k": (3.6, 5.0), "deep": 8, "x": 6.4},
    "roll": {"z": (5, -62), "y": (-1.5, 13), "w": 9, "cut": 2.6, "k": (3.0, 1.8), "deep": 6},
    "refuge": {"z": (2, -35), "y": (-1.5, 13.5), "w": 17, "cut": 2.4, "k": (1.5, 2.6), "deep": 6},
    "house": {"z": (3, -26), "y": (-1.5, 30), "w": 14.8, "cut": 2.4, "k": (1.0, 1.0), "deep": 6, "show": (-1.5, 28.6)},
    "suite_kept": {"z": (2, -61), "y": (-1.5, 15.5), "w": 18, "to": 7.6, "cut": 2.2, "k": (1.6, 1.2), "deep": 6, "back": 10, "x": 0.9},
    "gallery": {"z": (3, -82), "y": (-1.5, 15), "w": 7, "cut": 2.4, "k": (5.4, 1.7), "deep": 6, "x": 1.4},
    "lastlight": {"z": (14, -54), "y": (-1.5, 30), "w": 13, "cut": 2.2, "k": (1.7, 1.2), "deep": 6, "then": (-12.7, 5.5, 2.6)},
    "quiet": {"z": (20, -30), "y": (-1.5, 8), "w": 40, "cut": 2.2, "k": (2.6, 2.8), "deep": 6},
    "well": {"z": (43, -43), "y": (130, 178), "w": 43, "cut": 137.4, "k": (1.0, 1.0), "deep": 8,
             "marks": {"well.forum": (0, -19), "well.arcade": (0, -30.4), "well.works": (-8.5, 0)}},
    "roof": {"z": (70, -56), "y": (-6, 64), "w": 80, "cut": 3.2, "k": (0.8, 1.4), "deep": 12, "show": (-6, 48), "hide": (90, 33, -40, -1)},
}
TALL = {"well": {"y": (70, 352), "w": 42, "k": 1.2}, "throat": {"y": (-2, 92), "w": 21, "k": 2.4}}
PLANS = {"throat": {"z": (21, -21), "w": 21, "cut": 31.0, "k": 2.8, "deep": 14}}

ROUTE = ["gate.fore", "gate.passage", "gate.atrium", "pet.portal", "pet.hall", "pet.near", "reg.hall", "reg.gate", "und.hall", "und.cut", "thr.shaft", "roll.lobby", "roll.hall",
         "well.arcade", "hou.solar", "suite_kept.ante", "suite_kept.aud", "suite_kept.heads", "suite_kept.visor", "suite_kept.lib", "gal.run", "gal.round", "gal.far", "fun.last", "fun.t1", "fun.unrobe", "fun.t2",
         "fun.carve", "fun.t3", "fun.withdraw", "qui.car", "qui.bed", "qui.mask", "qui.way", "roof.garden", "roof.way"]
NUM = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII", "XIV", "XV"]
ORDER = ["gate", "petitions", "register", "undercroft", "throat", "roll", "well", "refuge", "house", "suite_kept", "gallery", "lastlight", "quiet", "roof"]
CREAM, GOLD, DIM = (232, 222, 200), (212, 170, 96), (150, 142, 126)
BLACK = (3, 4, 5)      # (what a cut leaves black comes out of the renderer as this: a page of pure black shows a rectangle round every drawing)


def cuts(plan, out):
    os.makedirs(out, exist_ok=True)
    wide, tall = [], []
    base = {"wait": 20, "hide_ui": True}
    for z, c in CUTS.items():
        z0, z1 = c["z"]
        size = max((z0 - z1) * 9 / 16, 2 * c["w"] if z != "quiet" else 0, c["y"][1] - c["y"][0]) * 1.02
        mid = (z0 + z1) / 2
        eye = world(plan, z, 0, c["cut"], mid)
        for kind, cc, deep, k in (("plan", [0, c["cut"], mid], c["deep"], c["k"][0]), ("long", [c.get("x", 0), (c["y"][0] + c["y"][1]) / 2, mid], c.get("back", c["w"] + 30), c["k"][1])):
            if z == "quiet":          # (its two rooms stand on one axis and the way out on another: seen whole)
                cc = [-17, cc[1], mid]
                size = 48
                if kind == "long":
                    cc = [0, cc[1], mid]
            wide.append(dict(base, zone=z, cut=kind, c=cc, size=round(size, 3), deep=deep, bright=k, eye=eye, at=[eye[0], eye[1], eye[2] - 1], out=f"{out}/{z}_{kind}.png"))
            if "then" in c:           # (the dark rooms behind a bright one: the same drawing again, exposed for them)
                wide.append(dict(wide[-1], bright=c["then"][1 if kind == "plan" else 2], out=f"{out}/{z}_{kind}2.png"))
    for z, c in PLANS.items():
        eye = world(plan, z, 0, c["cut"], 0)
        wide.append(dict(base, zone=z, cut="plan", c=[0, c["cut"], 0], size=2 * c["w"], deep=c["deep"], bright=c["k"], eye=eye, at=[eye[0], eye[1], eye[2] - 1], out=f"{out}/{z}_plan.png"))
    for z, c in TALL.items():
        y0, y1 = c["y"]
        eye = world(plan, z, 0, (y0 + y1) / 2, 0)
        tall.append(dict(base, zone=z, cut="long", c=[0, (y0 + y1) / 2, 0], size=y1 - y0, deep=60, bright=c["k"], eye=eye, at=[eye[0], eye[1], eye[2] - 1], out=f"{out}/{z}_tall.png"))
    for n, j in (("wide", wide), ("tall", tall)):
        with open(f"{out}/{n}.json", "w", encoding="utf-8", newline="\n") as f:
            json.dump(j, f, indent=1)
    print(f"{len(wide)} wide, {len(tall)} tall drawings asked for in {out}")


def world(plan, zone, x, y, z):
    o, b = plan["frames"][zone]
    return [round(o[0] + x * b[0] + z * b[2], 3), round(o[1] + y, 3), round(o[2] + x * b[1] + z * b[3], 3)]


def local(plan, zone, X, Z):
    o, b = plan["frames"][zone]
    dx, dz = X - o[0], Z - o[2]
    return dx * b[0] + dz * b[1], dx * b[2] + dz * b[3]


# ------------------------------------------------------------------ the sheets
def font(size, bold=False, italic=False):
    from PIL import ImageFont
    names = [("georgiab.ttf" if bold else "georgiai.ttf" if italic else "georgia.ttf"),
             "LiberationSerif-%s.ttf" % ("Bold" if bold else "Italic" if italic else "Regular"),
             "/usr/share/fonts/truetype/liberation/LiberationSerif-%s.ttf" % ("Bold" if bold else "Italic" if italic else "Regular"),
             "/usr/share/fonts/truetype/dejavu/DejaVuSerif%s.ttf" % ("-Bold" if bold else "")]
    for n in names:
        try:
            return ImageFont.truetype(n, size)
        except OSError:
            continue
    return ImageFont.load_default()


def scale_bar(d, x, y, ppm, metres):
    n = 5
    for i in range(n):
        a = x + ppm * metres * i / n
        b = x + ppm * metres * (i + 1) / n
        d.rectangle([a, y, b, y + 6], fill=CREAM if i % 2 == 0 else None, outline=CREAM)
    f = font(15)
    d.text((x, y + 10), "0", font=f, fill=DIM)
    d.text((x + ppm * metres, y + 10), f"{metres} m", font=f, fill=DIM, anchor="ma")


def head(d, w, num, title, sub):
    d.text((48, 34), num, font=font(30), fill=GOLD)
    x = 48 + d.textlength(num, font=font(30)) + 22
    d.text((x, 30), title, font=font(38), fill=CREAM)
    d.text((x, 78), sub, font=font(20, italic=True), fill=DIM)
    d.text((w - 48, 40), "THE SANCTUM · FULCRUM", font=font(17), fill=DIM, anchor="ra")


def mark(d, x, y, n):
    f = font(17, bold=True)
    d.ellipse([x - 13, y - 13, x + 13, y + 13], fill=(18, 16, 13), outline=GOLD, width=2)
    d.text((x, y), str(n), font=f, fill=CREAM, anchor="mm")


# each room's outline as the plan's data has it, a hairline over what was built: it reads where the light does not
def outlines(plan, im, zone, rooms, mid, cx, k):
    from PIL import Image, ImageChops, ImageDraw
    n = 3
    m = Image.new("L", (im.width * n, im.height * n), 0)
    d = ImageDraw.Draw(m)
    for r in rooms:
        if r["id"] in ("gate.fore", "roof.garden", "well.shaft"):
            continue
        P = [local(plan, zone, *q) for q in r["poly"]]
        P = [((im.width / 2 + (mid - z) * k) * n, (im.height / 2 + (x - cx) * k) * n) for x, z in P]
        d.line(P + [P[0], P[1]], fill=255, width=4, joint="curve")
    m = m.resize(im.size, Image.LANCZOS)
    im.paste(ImageChops.lighter(im, Image.merge("RGB", [m.point(lambda v, c=c: v * c // 255) for c in (118, 98, 62)])))


def zone_sheet(plan, shots, out, zone):
    from PIL import Image, ImageDraw
    a, b = f"{shots}/{zone}_long.png", f"{shots}/{zone}_plan.png"
    if zone == "throat":
        a = f"{shots}/{zone}_tall.png"
    if not (os.path.exists(a) and os.path.exists(b)):
        return False
    meta = plan["zones"][zone]
    rooms = [r for r in plan["rooms"] if r["zone"] == zone]
    long_, plan_ = Image.open(a).convert("RGB"), Image.open(b).convert("RGB")
    W = 1600
    num = NUM[ORDER.index(zone)]
    if zone == "throat":
        t, p = TALL[zone], PLANS[zone]
        H = 1240
        im = Image.new("RGB", (W, H), BLACK)
        d = ImageDraw.Draw(im)
        s = 1000 / (t["y"][1] - t["y"][0])
        k = long_.height / (t["y"][1] - t["y"][0])
        cw = int(2 * t["w"] * k)
        long_ = long_.crop(((long_.width - cw) // 2, 0, (long_.width + cw) // 2, long_.height)).resize((int(2 * t["w"] * s), 1000), Image.LANCZOS)
        im.paste(long_, (120, 150))
        k = plan_.height / (2 * p["w"])
        cw = int(2 * p["w"] * k)
        side = 800
        plan_ = plan_.crop(((plan_.width - cw) // 2, 0, (plan_.width + cw) // 2, plan_.height)).resize((side, side), Image.LANCZOS)
        im.paste(plan_, (720, 200))
        d.text((720, 170), f"plan at {p['cut']:.0f} m, looking down", font=font(18, italic=True), fill=DIM)
        scale_bar(d, 720, 1040, side / (2 * p["w"]), 10)
        scale_bar(d, 120, 1180, s, 10)
        head(d, W, num, meta["title"], meta["sub"])
        im.save(f"{out}/{ORDER.index(zone) + 1:02d}_{zone}.jpg", quality=90)
        return True
    c = CUTS[zone]
    z0, z1 = c["z"]
    size = max((z0 - z1) * 9 / 16, 2 * c["w"] if zone != "quiet" else 0, c["y"][1] - c["y"][0]) * 1.02
    if zone == "quiet":
        size = 48.0
    k = long_.height / size
    L = z0 - z1
    s = (W - 96) / L                                   # one scale for both, the whole width of the sheet
    mid = (z0 + z1) / 2
    hs = c["y"][1] - c["y"][0]
    if "then" in c:
        for im_, kind in ((long_, "long"), (plan_, "plan")):
            if os.path.exists(f"{shots}/{zone}_{kind}2.png"):
                x = int(im_.width / 2 + (mid - c["then"][0]) * k)
                im_.paste(Image.open(f"{shots}/{zone}_{kind}2.png").convert("RGB").crop((x, 0, im_.width, im_.height)), (x, 0))
    ym = (c["y"][0] + c["y"][1]) / 2
    if "hide" in c:
        h = c["hide"]
        ImageDraw.Draw(long_).rectangle([long_.width / 2 + (mid - h[0]) * k, long_.height / 2 + (ym - h[3]) * k, long_.width / 2 + (mid - h[1]) * k, long_.height / 2 + (ym - h[2]) * k], fill=BLACK)
    ya, yb = c.get("show", c["y"])
    hs = yb - ya
    cx = -17 if zone == "quiet" else 0
    top, foot = (c["w"], c.get("to", c["w"])) if zone != "quiet" else (21, 23.8)      # (how much of the plan is shown to the left of the way, and to its right)
    outlines(plan, plan_, zone, rooms, mid, cx, k)
    cw = min(L * k, long_.width)
    sec = long_.crop((int(long_.width / 2 - cw / 2), int(long_.height / 2 + (ym - yb) * k), int(long_.width / 2 + cw / 2), int(long_.height / 2 + (ym - ya) * k)))
    hp = top + foot
    pln = plan_.crop((int(plan_.width / 2 - cw / 2), int(plan_.height / 2 - top * k), int(plan_.width / 2 + cw / 2), int(plan_.height / 2 + foot * k)))
    s = min(s, 1500 / (hs + hp))
    sw = int(cw / k * s)
    x0 = (W - sw) // 2
    sec = sec.resize((sw, int(hs * s)), Image.LANCZOS)
    pln = pln.resize((sw, int(hp * s)), Image.LANCZOS)
    y0 = 140
    y1 = y0 + sec.height + 46
    key_h = 34 + 26 * math.ceil(len(rooms) / 3)
    H = y1 + pln.height + key_h + 70
    im = Image.new("RGB", (W, H), BLACK)
    im.paste(sec, (x0, y0))
    im.paste(pln, (x0, y1))
    d = ImageDraw.Draw(im)
    d.line([(x0, y1 - 24), (x0 + sw, y1 - 24)], fill=(52, 47, 38), width=1)
    for i, r in enumerate(rooms):
        P = [local(plan, zone, *q) for q in r["poly"]]
        X, Z = c.get("marks", {}).get(r["id"], (sum(q[0] for q in P) / len(P), sum(q[1] for q in P) / len(P)))
        sx = x0 + sw / 2 + (mid - Z) * s
        sy = y1 + (top + X - cx) * s
        mark(d, sx, sy, i + 1)
        d.text((60 + (i % 3) * 500, H - key_h - 34 + 26 * (i // 3)), f"{i + 1}  {r['name']}", font=font(19), fill=CREAM)
        tw = d.textlength(f"{i + 1}  {r['name']}", font=font(19))
        d.text((60 + (i % 3) * 500 + tw + 10, H - key_h - 32 + 26 * (i // 3)), f"{r['area']:,.0f} m², {r['h']:g} m high", font=font(16), fill=DIM)
    m = 20 if L > 100 else 10 if L > 45 else 5
    scale_bar(d, 60, H - 44, s, m)
    d.text((W - 60, H - 40), f"section over plan (cut at {c['cut'] - (135 if zone == 'well' else 0):.1f} m); one walks to the right", font=font(16, italic=True), fill=DIM, anchor="ra")
    head(d, W, num, meta["title"], meta["sub"])
    im.save(f"{out}/{ORDER.index(zone) + 1:02d}_{zone}.jpg", quality=90)
    return True


def lux_col(lux):
    t = max(0.0, min(1.0, math.log10(max(lux, 1)) / 4.0))
    a, b, c = (44, 34, 30), (176, 118, 54), (240, 232, 212)
    u, v, q = (a, b, t * 2) if t < 0.5 else (b, c, t * 2 - 1)
    return tuple(int(u[i] + (v[i] - u[i]) * q) for i in range(3))


def route(plan, out):
    """what one walks, unrolled: metres walked along the sheet, metres above the court up it, every room at its own height"""
    from PIL import Image, ImageDraw
    S = 2                                               # drawn at twice the size
    ppm = 2.25 * S
    rooms = {r["id"]: r for r in plan["rooms"]}
    x = 0.0
    boxes = []
    last = None
    aside = []                                          # rooms off the way: (what it is, where it starts, where the way to it leaves)
    for rid in ROUTE:
        r = rooms[rid]
        P = [local(plan, r["zone"], *q) for q in r["poly"]]
        ln = max(q[1] for q in P) - min(q[1] for q in P)
        if rid == "qui.way":
            ln = 40.0
        if rid == "gate.fore":
            ln = 60.0
        lift = last is not None and abs(r["y"] - last["y"]) > 8 and rid != "thr.shaft"
        if lift:
            x += 9.0
        boxes.append((r, x, ln, lift))
        x += ln
        last = r
        if rid == "well.arcade":
            u = x + 9.0
            for q in ("ref.lock", "ref.theatre"):
                P = [local(plan, "refuge", *p) for p in rooms[q]["poly"]]
                aside.append((rooms[q], u, max(p[1] for p in P) - min(p[1] for p in P)))
                u += aside[-1][2]
    W, H = int((x + 40) * ppm + 60 * S), int(430 * ppm / 1.0 + 170 * S)
    im = Image.new("RGB", (W, H), BLACK)
    d = ImageDraw.Draw(im)
    X = lambda v: 44 * S + v * ppm
    Y = lambda v: H - 74 * S - v * ppm
    for m in range(0, 401, 50):
        d.line([(X(0), Y(m)), (X(x), Y(m))], fill=(34, 31, 26), width=S)
        d.text((X(0) - 8 * S, Y(m)), f"{m}", font=font(12 * S), fill=DIM, anchor="rm")
    pts = []
    for i, (r, a, ln, lift) in enumerate(boxes):
        z = plan["zones"][r["zone"]]
        col = lux_col(float(z.get("lux", 40)))
        y, h = r["y"], min(r["h"], 90)
        if lift:      # (from the Throat's highest landing the Trunk's own car)
            d.line([(X(a - 4.5), Y(75.0 if boxes[i - 1][0]["id"] == "thr.shaft" else pts[-1][1])), (X(a - 4.5), Y(y + 0.0))], fill=GOLD, width=2 * S)
        if r["id"] == "thr.shaft":
            d.rectangle([X(a), Y(y + h), X(a + ln), Y(y)], fill=(30, 25, 22), outline=DIM)
            n = 7
            q = [(a + ln * (0.5 + 0.42 * math.sin(j / 16.0 * math.pi * 2 * n / 7.0)), y + 74.5 * j / (16 * n / 1.0)) for j in range(16 * n + 1)]
            d.line([(X(u), Y(v)) for u, v in q], fill=GOLD, width=2 * S)
        else:
            d.rectangle([X(a), Y(y + h), X(a + ln), Y(y)], fill=col, outline=(0, 0, 0))
        if r["id"] == "well.arcade":      # the shaft it is a floor of
            d.rectangle([X(a + 10), Y(345), X(a + ln - 10), Y(75)], outline=(96, 88, 70), width=S)
            d.rectangle([X(a), Y(y + h), X(a + ln), Y(y)], fill=col, outline=(0, 0, 0))
        pts.append((a + ln, y))
    if aside:
        y1, a = aside[0][0]["y"], aside[0][1]
        d.line([(X(a - 4.5), Y(135.0)), (X(a - 4.5), Y(y1)), (X(a), Y(y1))], fill=(140, 112, 66), width=2 * S)
        for r, a, ln in aside:
            d.rectangle([X(a), Y(r["y"] + r["h"]), X(a + ln), Y(r["y"])], fill=lux_col(float(plan["zones"][r["zone"]].get("lux", 40))), outline=(0, 0, 0))
    for r, a, ln, lift in boxes + [(*q, False) for q in aside]:      # (the names over all the rooms: one drawn with its own room went under the next)
        y, h = r["y"], min(r["h"], 90)
        if ln > 14 or r["id"] in ("fun.unrobe", "fun.carve", "gal.round"):
            t = Image.new("L", (520 * S, 20 * S), 0)
            ImageDraw.Draw(t).text((0, 0), r["name"], font=font(13 * S), fill=255)
            t = t.crop(t.getbbox() or (0, 0, 1, 1)).rotate(52, expand=True)
            im.paste(Image.new("RGB", t.size, CREAM), (int(X(a + ln / 2) - 6 * S), int(Y(y + h) - t.height - 5 * S)), t)
    d.line([(X(0), Y(0)), (X(x), Y(0))], fill=DIM, width=S)
    d.text((44 * S, 24 * S), "The way through, unrolled", font=font(30 * S), fill=CREAM)
    d.text((44 * S, 62 * S), "every room at its own length and height, coloured by how much light it is kept in; gold is a climb or a lift, dull gold the way aside to the Refuge", font=font(16 * S, italic=True), fill=DIM)
    scale_bar(d, 44 * S, H - 42 * S, ppm, 50)
    im.resize((W // S, H // S), Image.LANCZOS).save(f"{out}/00_route.jpg", quality=92)


def levels(plan, out):
    """where in the star each of it lies: four floors of it"""
    from PIL import Image, ImageDraw
    S = 3
    side = 760
    im = Image.new("RGB", (2 * side * S, (2 * side + 90) * S), BLACK)
    d = ImageDraw.Draw(im)
    PAN = [("0 m: the podium, and the way in", -5, 60, None), ("75 to 135 m: the Throat's head, the Roll, the Forum, the Refuge", 74, 170, 0), ("255 and 285 m: a gold house, the galleries of the dead", 250, 300, 1), ("315 and 345 m: the Quiet, the roof", 310, 400, 2)]
    pal = {}
    cols = [(222, 176, 92), (120, 168, 140), (210, 206, 190), (150, 128, 188), (196, 120, 72), (116, 150, 186), (232, 214, 160), (140, 180, 96)]
    for i, (t, y0, y1, tier) in enumerate(PAN):
        cx, cy = (i % 2 + 0.5) * side * S, ((i // 2 + 0.5) * side + 90) * S
        k = side * S / (2 * (425 if tier is None else 285))
        q = lambda p: (cx + p[0] * k, cy + p[1] * k)
        if tier is None:
            r = plan["podium_r"] * k
            d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=(80, 72, 58), width=S)
            r = plan["stalk_r"] * k
            d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(44, 40, 34), outline=(110, 100, 80), width=S)
        else:
            d.polygon([q(p) for p in plan["tiers"][tier]["poly"]], fill=(34, 31, 27), outline=(140, 128, 100))
            for w in plan["wells"]:
                d.polygon([q((w[0] + plan["well_r"] * math.cos(math.pi / 3 * j), w[1] + plan["well_r"] * math.sin(math.pi / 3 * j))) for j in range(6)], fill=(12, 12, 14), outline=(90, 84, 70))
        for r in sorted(plan["rooms"], key=lambda r: -r["area"]):
            if y0 <= r["y"] < y1:
                c = pal.setdefault(r["zone"], cols[len(pal) % len(cols)])
                d.polygon([q(p) for p in r["poly"]], fill=c, outline=(0, 0, 0))
        d.text((cx - side * S / 2 + 24 * S, cy + side * S / 2 - 40 * S), t, font=font(19 * S, italic=True), fill=CREAM)
    d.text((28 * S, 24 * S), "Where it lies in the star", font=font(34 * S), fill=CREAM)
    scale_bar(d, 420 * S, 48 * S, side * S / (2 * 285), 100)
    im.resize((im.width // S, im.height // S), Image.LANCZOS).save(f"{out}/00_levels.jpg", quality=92)


def well_tall(plan, shots, out):
    from PIL import Image, ImageDraw
    a = f"{shots}/well_tall.png"
    if not os.path.exists(a):
        return
    t = TALL["well"]
    im0 = Image.open(a).convert("RGB")
    k = im0.height / (t["y"][1] - t["y"][0])
    cw = min(int(2 * t["w"] * k), im0.width)
    H = 1500
    s = H / (t["y"][1] - t["y"][0])
    im0 = im0.crop(((im0.width - cw) // 2, 0, (im0.width + cw) // 2, im0.height)).resize((int(cw / k * s), H), Image.LANCZOS)
    im = Image.new("RGB", (1000, H + 170), BLACK)
    im.paste(im0, (90, 130))
    d = ImageDraw.Draw(im)
    for y, n in ((345, "the Lantern"), (315, "the Long Quiet"), (285, "the Ancestors' Gallery"), (255, "the Gold Houses"), (150, "the Balconies"), (135, "the Forum"), (105, "the Refuge"), (75, "the Hanging Farms")):
        Y = 130 + (t["y"][1] - y) * s
        d.line([(90 + im0.width + 10, Y), (90 + im0.width + 50, Y)], fill=GOLD, width=2)
        d.text((90 + im0.width + 60, Y), f"{y} m   {n}", font=font(20), fill=CREAM, anchor="lm")
    head(d, 1000, NUM[ORDER.index("well")], "The Well", "eight stops of the lift")
    im.save(f"{out}/07_well_section.jpg", quality=90)


def sheets(plan, shots, out):
    os.makedirs(out, exist_ok=True)
    route(plan, out)
    levels(plan, out)
    well_tall(plan, shots, out)
    done = [z for z in ORDER if zone_sheet(plan, shots, out, z)]
    print("sheets:", ", ".join(done), "; missing:", ", ".join(z for z in ORDER if z not in done) or "none")


def rooms(plan, path):
    rows = ["| Room | Zone | Floor | Area | Height | State |", "|---|---|---|---|---|---|"]
    n = {z: NUM[i] for i, z in enumerate(ORDER)}
    n["suite_held"] = n["suite_kept"]
    at = {z: i for i, z in enumerate(ORDER)}
    at["suite_held"] = at["suite_kept"] + 0.5
    tot = 0.0
    for r in sorted(plan["rooms"], key=lambda q: at[q["zone"]]):
        inside = r["id"] not in ("gate.fore", "roof.garden", "well.shaft")
        tot += r["area"] if inside else 0.0
        rows.append(f"| {r['name']} | {n[r['zone']]} {plan['zones'][r['zone']]['title']} | {r['y']:.1f} m | {r['area']:,.0f} m2 | {r['h']:g} m | {r['state']} |")
    rows += ["", f"{len(plan['rooms'])} rooms; {tot:,.0f} m2 of floor under a roof (the forecourt, the garden and the well's own shaft left out)."]
    with open(path, encoding="utf-8", newline="") as f:
        s = f.read()
    a, b = s.index("<!-- rooms -->") + len("<!-- rooms -->"), s.index("<!-- /rooms -->")
    with open(path, "w", encoding="utf-8", newline="") as f:
        f.write(s[:a] + "\n" + "\n".join(rows) + "\n" + s[b:])
    print(f"{len(plan['rooms'])} rooms written into {path}")


if __name__ == "__main__":
    if len(sys.argv) < 4 or sys.argv[1] not in ("cuts", "sheets", "rooms"):
        sys.exit(__doc__)
    with open(sys.argv[2], encoding="utf-8") as fh:
        P = json.load(fh)
    if sys.argv[1] == "cuts":
        cuts(P, sys.argv[3])
    elif sys.argv[1] == "rooms":
        rooms(P, sys.argv[3])
    else:
        sheets(P, sys.argv[3], sys.argv[4])
