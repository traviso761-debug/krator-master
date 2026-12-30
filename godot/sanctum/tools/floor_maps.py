#!/usr/bin/env python3
"""The map in the corner of the screen: a small plan of every storey, cut out of the building as it stands (sn_map.gd shows it).

    G="godot --headless --path godot"                                  # every Godot run through tools/harness.py lock, see CLAUDE.md
    $G --script res://sanctum/tools/dump_tris.gd -- --out=/tmp/tris
    $G --script res://sanctum/tools/dump_plan.gd -- --out=/tmp/plan.json
    python3 godot/sanctum/tools/floor_maps.py /tmp/tris /tmp/plan.json godot/sanctum/maps [a sheet's name ...]

A storey is cut at breast height over its own floor. What the cut goes through is a wall, a pier, a leaf; what lies under it is seen from above. Which
side of a wall is a room and which its inside, triangles do not say: the open floor is the largest free piece in each room of the plan, and what can
be got to in the cut from where the residents walk and from both sides of the doors (dump_tris.gd's ways.json) without going through a line. All
the rest is stone. The Throat has no storeys: it is cut along its stair, half a turn to each side of a landing.
maps.json says what ground a sheet shows and between which heights one is on it. Needs numpy and Pillow; under a minute for all."""
import json
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

BREAST = 1.35                # the cut, over the floor
DEEP = 6.0                   # what lies deeper than this under the floor is a drop, and drawn as one
FINE = 2                     # drawn this many times as large, and brought down
PAD = 4.0                    # metres of nothing round a sheet
STONE = 1.1                  # how much of a wall's thickness is drawn, from the room's side (a pier, or a wall between two rooms, is drawn whole)
REACH = 6.0                  # what is open farther than this from every room of the sheet is not the storey's any more
HOLES = ("well.shaft", "thr.shaft", "roof.garden")
SLOPE = {"und.cut": (56.4, -2.5, 18.8, 0.5)}      # a room whose floor climbs: from this z and height to that
LEAVE = ("Folk", "P_far", "Blind_")
AIR = ("sn_beam", "sn_column", "sn_leaf", "sn_scan", "sn_sunleaf", "sn_tint", "sn_mist", "sn_cloudsea", "sn_overcast", "sn_drape", "sn_robe", "sn_cloth",
       "sn_view")            # light, leaves, cloth: not what one walks round
INK = {"floor": (88, 80, 64), "high": (138, 122, 90), "low": (56, 53, 46), "drop": (27, 34, 41), "stone": (226, 211, 174), "water": (46, 100, 112),
       "door": (240, 176, 62), "edge": (40, 36, 28)}

# name: the zones and the floor each has on it, what it is called while one is in none of its rooms, the heights it holds for, dots a metre
WELL = {"farms": (75.0, [], "The Hanging Farms"), "refuge": (105.0, ["refuge"], "The Refuge"), "forum": (135.0, ["roll"], "The Forum"),
        "balconies": (150.0, [], "The Balconies"), "houses": (255.0, ["house", "suite_kept", "suite_held"], "The Gold Houses"),
        "ancestors": (285.0, ["gallery", "lastlight"], "The Ancestors"), "quiet": (315.0, ["quiet"], "The Long Quiet")}


def sheets():
    out = {"ground": {"zones": {"gate": 0.5, "petitions": 0.5, "register": 0.5, "undercroft": -2.5, "throat": 0.5}, "name": "The Podium", "lo": -8.0, "hi": 60.0, "dpm": 6}}
    tops = sorted(v[0] for v in WELL.values()) + [345.0]
    for k, (y, more, name) in WELL.items():
        out[k] = {"zones": {z: y for z in ["well"] + more}, "name": name, "lo": y - 1.5, "hi": tops[tops.index(y) + 1] - 1.5, "dpm": 8}
    out["farms"]["lo"] = 40.0
    # ("also": floors that lie higher than their storey's cut and are no rooms by themselves: here the terrace of the mirrors' back row)
    out["lantern"] = {"zones": {"roof": 345.0, "well": 345.0}, "name": "The Lantern", "lo": 343.5, "hi": 420.0, "dpm": 8, "reach": 1.0, "also": [347.4]}
    return out


def climb(f):
    """the stair's height by its angle, as sn_z_throat.gd counts it (plan.json has it when dump_plan.gd wrote it)"""
    a, y = [], []
    for q in f:
        a += [q["a0"], q["a1"], q["a2"]]
        y += [q["y0"], q["y1"], q["y1"]]
    return np.array(a[::-1]), np.array(y[::-1])      # (it winds to falling angles; np.interp wants them rising)


def level(y):
    return lambda x, z: np.full(np.shape(x), y)


def slope(z0, y0, z1, y1):
    return lambda x, z: y0 + (y1 - y0) * np.clip((z - z0) / (z1 - z0), 0.0, 1.0)


def stair(a0, ang, high, off):
    def f(x, z):
        a = np.arctan2(z, x)
        return np.interp(a0 + (a - a0 + math.pi) % (2 * math.pi) - math.pi, ang, high) + off
    return f


def load(d, zone, frame):
    """the zone's triangles in the world, and which of them are water"""
    rows = json.load(open(os.path.join(d, zone + ".json"), encoding="utf-8"))
    raw = open(os.path.join(d, zone + ".bin"), "rb").read()
    m = np.array(frame, np.float64).reshape(4, 3)
    tris, wet = [], []
    for r in rows:
        if r["name"].startswith(LEAVE) or any(q in r["sh"] for q in AIR):
            continue
        o = r["off"]
        v = np.frombuffer(raw, np.float32, r["nv"] * 3, o).reshape(-1, 3).astype(np.float64)
        o += r["nv"] * 20
        ix = np.frombuffer(raw, np.int32, r["ni"], o) if r["ni"] else np.arange(r["nv"])
        o += r["ni"] * 4
        tf = np.frombuffer(raw, np.float32, r["nt"] * 12, o).reshape(-1, 4, 3).astype(np.float64)
        t = v[ix[: len(ix) // 3 * 3]].reshape(-1, 3, 3)
        if len(t) == 0:
            continue
        for x in tf:
            tris.append((t @ x[:3] + x[3]) @ m[:3] + m[3])
            wet.append(np.full(len(t), "sn_water" in r["sh"]))
    return np.concatenate(tris), np.concatenate(wet)


def pieces(free):
    """a number for each joined piece of `free` (0: none): each run of free cells in a row is one piece, and pieces that touch in the next row are one"""
    start = free.copy()
    start[:, 1:] &= ~free[:, :-1]
    name = np.cumsum(start.ravel(), dtype=np.int64).reshape(free.shape)
    both = free[:-1] & free[1:] & (start[:-1] | start[1:])      # (where two runs begin to lie over each other, one of them begins)
    a, b = name[:-1][both], name[1:][both]
    of = np.arange(int(name.max()) + 1)
    while True:
        pa, pb = of[a], of[b]
        lo = np.minimum(pa, pb)
        new = of.copy()
        np.minimum.at(new, pa, lo)
        np.minimum.at(new, pb, lo)
        while (new[new] != new).any():
            new = new[new]
        if (new == of).all():
            break
        of = new
    return np.where(free, of[name], 0)


def runs(free, seed):
    """the cells of `free` joined to a cell of `seed`"""
    p = pieces(free)
    hit = np.zeros(int(p.max()) + 1, bool)
    hit[p[seed & free]] = True
    hit[0] = False
    return hit[p]


def grow(a, r):
    """`a` and all within `r` cells of it"""
    out = a.copy()
    for i in range(r):
        b = out.copy()
        b[1:] |= out[:-1]
        b[:-1] |= out[1:]
        if i % 2:            # (every other step goes cornerwise too: an eight-sided ring, near enough a round one)
            c = b.copy()
            c[:, 1:] |= b[:, :-1]
            c[:, :-1] |= b[:, 1:]
            b = c
        else:
            b[:, 1:] |= out[:, :-1]
            b[:, :-1] |= out[:, 1:]
        out = b
    return out


class Sheet:
    def __init__(self, box, dpm):
        self.x0, self.x1, self.z0, self.z1 = box
        self.s = dpm * FINE
        self.w = int(round((self.x1 - self.x0) * dpm)) * FINE
        self.h = int(round((self.z1 - self.z0) * dpm)) * FINE
        self.cut = Image.new("L", (self.w, self.h), 0)
        self.top = Image.new("F", (self.w, self.h), -1e6)
        self.wet = Image.new("L", (self.w, self.h), 0)

    def px(self, p):
        return np.stack([(p[..., 0] - self.x0) * self.s, (p[..., 2] - self.z0) * self.s], -1)

    def mask(self, polys, more=0.0):
        """the ground of the rooms, and `more` metres round it"""
        m = Image.new("1", (self.w, self.h), 0)
        d, k = ImageDraw.Draw(m), more * self.s
        for r in polys:
            q = [tuple(p) for p in self.px(np.array([[u, 0, v] for u, v in r])).tolist()]
            d.polygon(q, fill=1)
            if k > 0.0:
                d.line(q + q[:1], fill=1, width=int(2 * k))
                for x, y in q:
                    d.ellipse((x - k, y - k, x + k, y + k), fill=1)
        return np.array(m)

    def risen(self, tris, lo, y):
        """the floor at the height y, with the steps that go up to it from the height lo"""
        n = np.cross(tris[:, 1] - tris[:, 0], tris[:, 2] - tris[:, 0])
        h = tris[..., 1]
        flat = (np.abs(n[:, 1]) > 0.95 * np.linalg.norm(n, axis=1)) & (h.min(1) > lo) & (h.max(1) < y + 0.03) & (np.abs(n[:, 1]) > 0.02)
        a, b = Image.new("1", (self.w, self.h), 0), Image.new("1", (self.w, self.h), 0)
        for t, top in zip(self.px(tris[flat]).reshape(-1, 6).tolist(), (h[flat].min(1) > y - 0.03).tolist()):
            ImageDraw.Draw(a).polygon(t, fill=1)
            if top:
                ImageDraw.Draw(b).polygon(t, fill=1)
        return runs(grow(np.array(a), int(0.3 * self.s)), np.array(b))

    def lay(self, tris, wet, floor):
        """what is under the cut seen from above, and the lines of the cut; `floor`: the floor's height at a point"""
        lo, hi = tris.min(1), tris.max(1)
        near = (hi[:, 0] > self.x0) & (lo[:, 0] < self.x1) & (hi[:, 2] > self.z0) & (lo[:, 2] < self.z1)
        tris, wet = tris[near], wet[near]
        d = tris[..., 1] - floor(tris[..., 0], tris[..., 2])
        q = self.px(tris)
        area = np.abs((q[:, 1, 0] - q[:, 0, 0]) * (q[:, 2, 1] - q[:, 0, 1]) - (q[:, 1, 1] - q[:, 0, 1]) * (q[:, 2, 0] - q[:, 0, 0])) * 0.5
        flat = (d.max(1) <= BREAST) & (d.max(1) > -DEEP) & (area > 0.15)
        top, wt = ImageDraw.Draw(self.top), ImageDraw.Draw(self.wet)
        o = np.argsort(d[flat].mean(1), kind="stable")
        for t, y, w in zip(q[flat][o].reshape(-1, 6).tolist(), d[flat].mean(1)[o].tolist(), wet[flat][o].tolist()):
            top.polygon(t, fill=y)
            wt.polygon(t, fill=255 if w else 0)
        r = d - BREAST
        c = (r.min(1) < 0) & (r.max(1) > 0)
        r, q = r[c], q[c]
        # (of a triangle the cut goes through one corner is on one side by itself)
        up = r > 0
        one = np.where(up.sum(1) == 1, up.argmax(1), (~up).argmax(1))
        k = np.arange(len(r))
        a, ra = q[k, one], r[k, one]
        ends = []
        for j in (1, 2):
            b, rb = q[k, (one + j) % 3], r[k, (one + j) % 3]
            ends.append(a + (b - a) * (ra / (ra - rb))[:, None])
        ln = ImageDraw.Draw(self.cut)
        for e in np.concatenate(ends, 1).tolist():
            ln.line(e, fill=255, width=2)


def main():
    d, planfile, out = sys.argv[1:4]
    only = sys.argv[4:]
    P = json.load(open(planfile, encoding="utf-8"))
    F = json.load(open(os.path.join(d, "frames.json"), encoding="utf-8"))
    W = json.load(open(os.path.join(d, "ways.json"), encoding="utf-8"))
    nodes = list(W["nodes"])
    for q in W["doors"]:          # (a room nobody serves has a door: a step to each side of it is open floor too)
        a, b = np.array(q[2:4]), np.array(q[4:6])
        n = np.array([a[1] - b[1], b[0] - a[0]]) / np.hypot(*(b - a))
        for k in (-1.0, -0.6, 0.6, 1.0):
            p = (a + b) * 0.5 + n * k
            nodes.append([p[0], q[6], p[1]])
    nodes = np.array(nodes)
    S = sheets()
    ang, high = climb(P["climb"])
    off = P["frames"]["throat"][0][1]
    os.makedirs(out, exist_ok=True)
    have = {}

    def zone(z):
        if z not in have:
            have[z] = load(d, z, F[z])
        return have[z]

    # the Throat, a turn at a time: half a turn to each side of the middle of a landing, or of a flight
    mids = [("throat_%d" % round(q["y1"]), (q["a1"] + q["a2"]) * 0.5, q["y1"] + off, q["name"]) for i, q in enumerate(P["climb"]) if q["name"] or i == 2]
    for i, (k, a, y, _n) in enumerate(mids):
        lo = 0.5 * (y + (mids[i - 1][2] if i else off))
        hi = 0.5 * (y + mids[i + 1][2]) if i + 1 < len(mids) else 90.0
        S[k] = {"zones": {"throat": y}, "turn": a, "name": "The Throat", "lo": lo, "hi": hi, "dpm": 8, "only": "throat"}
    index = []
    for name, sh in S.items():
        rooms = [r for r in P["rooms"] if r["zone"] in sh["zones"] and (("turn" in sh) or abs(r["y"] - sh["zones"][r["zone"]]) < 4.0 or r["id"] == "well.shaft")]
        pts = np.array([q for r in rooms for q in r["poly"]])
        dpm = sh["dpm"]
        box = [math.floor(pts[:, 0].min() - PAD), math.ceil(pts[:, 0].max() + PAD), math.floor(pts[:, 1].min() - PAD), math.ceil(pts[:, 1].max() + PAD)]
        base = max(sh["zones"].values(), key=lambda y: (sum(1 for z in sh["zones"].values() if abs(z - y) < 0.01), y))
        row = {"id": name, "name": sh["name"], "frame": box, "y": round(base, 2), "lo": round(sh["lo"], 2), "hi": round(sh["hi"], 2), "zones": list(sh["zones"])}
        if "turn" in sh:
            row["turn"] = round(sh["turn"], 4)
        index.append(row)
        if only and name not in only:
            continue
        # each height of floor is cut by itself, over the ground that has it: first the storey's own, then what differs from it
        layers = [(level(base), None)]
        if "turn" in sh:
            layers = [(stair(sh["turn"], ang, high, off), None)]
        else:
            for y in sorted({round(r["y"], 2) for r in rooms if r["id"] != "well.shaft"} - {round(base, 2)}):
                layers.append((level(y), [r["poly"] for r in rooms if abs(r["y"] - y) < 0.01 and r["id"] != "well.shaft"]))
            layers += [(slope(*SLOPE[r["id"]]), [r["poly"]]) for r in rooms if r["id"] in SLOPE]
            layers += [(level(y), y) for y in sh.get("also", [])]
        one = None
        for floor, ground in layers:
            s = Sheet(box, dpm)
            for z in sh["zones"]:
                t, w = zone(z)
                if "turn" in sh:      # (of what is under it only the stair, and not the water at the shaft's foot, which is wider than any angle)
                    a = np.arctan2(t[..., 2], t[..., 0])
                    a = a - a[:, :1]
                    ok = np.abs((a + math.pi) % (2 * math.pi) - math.pi).max(1) < 0.7
                    t, w = t[ok & ~w], w[ok & ~w]
                s.lay(t, w, floor)
            free = np.array(s.cut) == 0
            seed = np.zeros((s.h, s.w), bool)
            if isinstance(ground, float):
                here = s.risen(np.concatenate([zone(z)[0] for z in sh["zones"]]), base + BREAST - 0.15, ground)
                got = runs(free, here)
            else:
                here = s.mask(ground) if ground else None
                q = s.px(nodes[np.abs(nodes[:, 1] - floor(nodes[:, 0], nodes[:, 2])) < 0.6]).astype(int)
                q = q[(q[:, 0] >= 0) & (q[:, 1] >= 0) & (q[:, 0] < s.w) & (q[:, 1] < s.h)]
                seed[q[:, 1], q[:, 0]] = True
                part = pieces(free)
                hit = np.zeros(int(part.max()) + 1, bool)
                hit[part[grow(seed, 2)]] = True
                for r in rooms:      # (and of every room the largest piece that lies in it)
                    mid = np.array(r["poly"]).mean(0)
                    if r["id"] in SLOPE or "turn" in sh or abs(r["y"] - floor(mid[:1], mid[1:])[0]) < 0.1:
                        n = np.bincount(part[s.mask([r["poly"]])], minlength=len(hit))
                        n[0] = 0
                        hit[n.argmax()] = True
                hit[0] = False
                got = hit[part]
            got = {"open": got, "top": np.array(s.top), "wet": np.array(s.wet) > 0}
            if one is None:
                one = got
            else:
                for k in one:
                    one[k] = np.where(here, got[k], one[k])
        # (what is open and has no floor is a drop where the plan has one, and elsewhere the air round the building)
        far = sh.get("reach", 0.3 if "turn" in sh else REACH)
        one["open"] &= s.mask([r["poly"] for r in rooms], far) & ((one["top"] > -DEEP) | s.mask([r["poly"] for r in rooms if r["id"] in HOLES], 0.3))
        floor = layers[0][0]
        img = paint(one, s, [q for q in W["doors"] if q[0] in sh["zones"]], sh, floor if "turn" in sh else None)
        img.save(os.path.join(out, name + ".png"), optimize=True)
        print("%-12s %4d x %4d  %6.1f kB  open %5.0f m2" % (name, img.width, img.height, os.path.getsize(os.path.join(out, name + ".png")) / 1e3, one["open"].sum() / s.s ** 2))
    with open(os.path.join(out, "maps.json"), "w", encoding="utf-8", newline="\n") as f:
        f.write("[\n" + ",\n".join(json.dumps(r, ensure_ascii=False) for r in index) + "\n]\n")


def paint(o, s, doors, sh, turn):
    open_, top, wet = o["open"], o["top"], o["wet"]
    c = {k: np.array(v, np.float64) for k, v in INK.items()}
    rgb = np.zeros(open_.shape + (3,))
    t = np.clip(top, -DEEP, BREAST)
    up = np.clip((t - 0.2) / 0.9, 0, 1)[..., None]
    dn = np.clip((-t - 0.15) / 2.5, 0, 1)[..., None]
    rgb[:] = c["floor"]
    rgb = np.where(t[..., None] > 0.2, c["floor"] + (c["high"] - c["floor"]) * (0.45 + 0.55 * up), rgb)
    rgb = np.where(t[..., None] < -0.15, c["floor"] + (c["low"] - c["floor"]) * (0.3 + 0.7 * dn), rgb)
    rgb[wet] = c["water"]
    rgb[top < -DEEP] = c["drop"]
    # an edge: a step's nose, a table's rim
    e = np.zeros(open_.shape)
    for ax in (0, 1):
        g = np.abs(np.diff(t, axis=ax))
        g = np.where(g > 0.3, 0.75, np.where(g > 0.07, 0.4, 0.0))
        pad = [(0, 0), (0, 0)]
        pad[ax] = (0, 1)
        e = np.maximum(e, np.pad(g, pad))
    rgb = rgb + (c["edge"] - rgb) * e[..., None]
    # the stone: what the open ground stops at, as deep as it is drawn, and whole where there is floor all round it (what hangs over a drop is none)
    firm = open_ & (top > -DEEP) if turn is None else open_
    edge = np.zeros(open_.shape, bool)
    edge[0] = edge[-1] = edge[:, 0] = edge[:, -1] = True
    held = ~open_ & ~runs(~open_, edge)
    stone = (grow(firm, int(STONE * s.s)) & ~open_) | runs(held, held & grow(firm, 2))
    open_ = open_ | (held & ~stone)
    rgb[stone] = c["stone"]
    a = (open_ | stone).astype(np.float64)
    im = Image.fromarray(np.dstack([rgb.clip(0, 255), a * 255]).astype(np.uint8), "RGBA")
    dr = ImageDraw.Draw(im)
    for q in doors:
        y = sh["zones"][q[0]] if turn is None else float(turn(np.array(0.5 * (q[2] + q[4])), np.array(0.5 * (q[3] + q[5]))))
        if abs(q[6] - y) < 1.0:
            p = s.px(np.array([[q[2], 0, q[3]], [q[4], 0, q[5]]]))
            dr.line([tuple(v) for v in p.tolist()], fill=INK["door"] + (255,), width=int(0.42 * s.s))
    im = im.resize((s.w // FINE, s.h // FINE), Image.BOX)
    return im.quantize(96, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE)


if __name__ == "__main__":
    main()
