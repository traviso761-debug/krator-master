#!/usr/bin/env python3
"""WHAT ONE WOULD SEE THROUGH TWO DOORS. Only the zone one stands in, those it `sees` (cd_plan.gd) and what has no roof are drawn. A door that leads into a zone of another
name shows nothing unless that zone is on the list or something stands for it, and so does the next door behind it, if one can look through both at once. (Out of doors whatever
is near is drawn.) A door with a leaf to it is shut, and when it opens the zone behind it is drawn (cd_doors.gd `through`): only those that stand open by day, and arches, are looked
through here. This walks the plan (tools/dump_plan.gd writes it) and says where that happens:
  python3 sight.py <plan.json> [--open (as if no door had a leaf)]
Exit 1 when a place is not on the list and nothing hangs in the door."""
import json, math, re, sys, os

HERE = os.path.dirname(os.path.abspath(__file__))
HIGH = {"hoist", "spiral"}      # (nobody looks through these from room to room)
STAIRS = {"stair", "ramp"}      # (whoever is near one of these has both its zones drawn: citadel.gd `_on_a_stair`)


def stands():
    """the zones that something stands for while they are put away: a wall of the right colour, an arcade (cd_z_shells.gd `_stand_ins`)"""
    s = open(os.path.join(HERE, "..", "cd_z_shells.gd"), encoding="utf-8").read()
    return set(re.findall(r'stand_in\("(\w+)"\)', s))


STANDS = stands()


def sees():
    s = open(os.path.join(HERE, "..", "cd_plan.gd"), encoding="utf-8").read()
    out = {}
    for m in re.finditer(r'^\t"(\w+)": \{"at":.*$', s, re.M):
        l = m.group(0)
        q = re.search(r'"sees": \[([^\]]*)\]', l)
        out[m.group(1)] = {"sees": re.findall(r'"(\w+)"', q.group(1)) if q else [], "out": '"out": true' in l}
    return out


def ajar():
    """the doors that stand open by day, or that whoever drew their rooms has given leaves of his own (cd_doors.gd STAY, OWN)"""
    s = open(os.path.join(HERE, "..", "cd_doors.gd"), encoding="utf-8").read()
    out = set()
    for nm in ("STAY", "OWN"):
        for a, b in re.findall(r'"([\w.]+)>([\w.]+)"', re.search(r"const %s := \[(.*?)\]" % nm, s, re.S).group(1)):
            out |= {(a, b), (b, a)}
    return out


def cross(a, b, c):
    return (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])


def meet(p, q, a, b):
    """does the way p-q go through the gap a-b"""
    return cross(p, q, a) * cross(p, q, b) < 0 and cross(a, b, p) * cross(a, b, q) < 0


def gap(l, rooms):
    """a door as a line: its two ends, square to the way through it"""
    c = (float(l[2]), float(l[3]))
    w = float(l[4]) * 0.5 if isinstance(l[4], (int, float)) else 0.6
    def near(poly):
        best = None
        for i in range(len(poly)):
            a, b = poly[i], poly[(i + 1) % len(poly)]
            d = (b[0] - a[0], b[1] - a[1])
            n = d[0] ** 2 + d[1] ** 2
            t = 0 if n == 0 else max(0, min(1, ((c[0] - a[0]) * d[0] + (c[1] - a[1]) * d[1]) / n))
            p = (a[0] + d[0] * t, a[1] + d[1] * t)
            e = math.dist(p, c)
            if best is None or e < best[0]:
                best = (e, d, p)
        return best
    r = near(rooms[l[0]]["poly"])
    d = r[1]
    n = math.hypot(*d) or 1
    t = (d[0] / n, d[1] / n)
    return c, ((c[0] - t[0] * w, c[1] - t[1] * w), (c[0] + t[0] * w, c[1] + t[1] * w))


def inside(p, poly):
    c = False
    for i in range(len(poly)):
        a, b = poly[i], poly[(i + 1) % len(poly)]
        if (a[1] > p[1]) != (b[1] > p[1]) and p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]:
            c = not c
    return c


def main():
    plan = json.load(open(sys.argv[1], encoding="utf-8"))
    rooms = {r["id"]: r for r in plan["rooms"]}
    links = [l for l in plan["links"] if l[0] in rooms and l[1] in rooms and str(l[6] if len(l) > 6 else "") not in HIGH]
    if "--open" not in sys.argv:
        stay = ajar()
        links = [l for l in links if str(l[6] if len(l) > 6 else "") not in ("door", "secret") or (l[0], l[1]) in stay]
    z = sees()
    by = {}
    for l in links:
        c, g = gap(l, rooms)
        for a, b in ((l[0], l[1]), (l[1], l[0])):
            by.setdefault(a, []).append((b, c, g, str(l[6]) if len(l) > 6 else ""))
    bad = 0
    for rid, r in rooms.items():
        me = r["zone"]
        seen = z.get(me, {"sees": []})["sees"]
        ok = lambda q: q == me or q in seen or z.get(q, {}).get("out") or q in STANDS or z.get(me, {}).get("out")
        poly = r["poly"]
        xs, ys = [p[0] for p in poly], [p[1] for p in poly]
        pts = [(min(xs) + (i + 0.5) / 14 * (max(xs) - min(xs)), min(ys) + (j + 0.5) / 14 * (max(ys) - min(ys))) for i in range(14) for j in range(14)]
        pts = [p for p in pts if inside(p, poly)]
        for b, c, g, kind in by.get(rid, []):
            zb = rooms[b]["zone"]
            if not ok(zb) and kind in STAIRS:
                continue
            if not ok(zb):
                bad += 1
                print("%-22s -> %-22s (%s)  is not drawn" % (rid, b, kind))
                continue
            for b2, c2, g2, kind2 in by.get(b, []):
                if b2 == rid or ok(rooms[b2]["zone"]):
                    continue
                ends = [tuple(g2[0][k] + (g2[1][k] - g2[0][k]) * t for k in (0, 1)) for t in (0.1, 0.3, 0.5, 0.7, 0.9)]
                n = sum(any(meet(p, e, *g) for e in ends) for p in pts)
                if n:
                    bad += 1
                    print("%-22s -> %-22s -> %-22s (%s, %s) from %d of %d places, %.0f m off" % (rid, b, b2, kind, kind2, n, len(pts), min(math.dist(p, c2) for p in pts)))
    print("sight: %d places where nothing is drawn behind a door" % bad)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
