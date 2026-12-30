#!/usr/bin/env python3
"""THE LONG SECTION over the ground floor, and THE ROOFS AND GARDENS from above: two sheets drawn by the scene's own camera (citadel.gd `_set_cut`), with the household in them at the
hour one asks for. The section is the citadel cut open on its axis and seen square on, looking west, from the lake's stairs on the right to the water tower on the left; what a wall is made
of comes out black, because nothing is drawn there.

    python3 godot/citadel/tools/draw_section.py cuts <folder> [--day=0] [--hour=10.9] [--fine]     writes <folder>/<run>.json and <folder>/runs.txt (a run's name and its zones)
    python3 godot/citadel/tools/draw_section.py roofs <folder> [--day=1] [--hour=14]               the same for the view from above (five or six zones at once: draw its
                                                                                                   runs with CD_TEX=4 in the environment and --no-people --no-gi, or 16 GB are not enough)
    (for every run)  godot --path godot --resolution 1920x1080 res://citadel.tscn -- --zones=<zones> --shot-batch=<folder>/<run>.json       (in a lane, one at a time)
    python3 godot/citadel/tools/draw_section.py sheet <folder> <out.jpg> [--bare]                  puts the section together
    python3 godot/citadel/tools/draw_section.py above <folder> <out.jpg> [--bare]                  puts the view from above together
    python3 godot/citadel/tools/draw_section.py map <folder> godot/citadel/data/art/map_above.webp   the same, with the town, small: the map one carries (cd_guide.gd)

The whole is more than a machine holds at once: the section is drawn in stretches of 117 m, and each stretch twice, the house as it stands in the sun and its rooms by their own light (a room
is some four times darker than a yard; an eye that walks in gets used to it, a sheet of paper does not), and `sheet` puts the rooms into the house (ROOMS). Needs Pillow."""
import json
import os
import sys

SIZE = 66.0                               # a picture's height in metres
WIDE = SIZE * 16.0 / 9.0
Z0 = -62.0                                # the first stretch begins here (north), and there are three to the south
TOP, LOW = 45.0, -21.0                    # what the upper row shows; the lower one goes on from there, under the gate alone, and one more picture over it, for the golden dome
SKY = 58.0                                # and the sheet begins here
# run: (zones, the tiles it draws [column, row], how bright)
RUNS = {
    "lake": ("land,walls,gate", [[-0.5114, 1]], [1.0]),
    "a": ("walls,shells,gate,court,sea", [[0, 0]], [1.0, 2.4]),
    "b": ("walls,shells,court,talar", [[1, 0]], [1.0]),
    "bi": ("talar,decree,spine,sea,under,way", [[1, 0]], [1.5, 3.0]),
    "c": ("walls,shells,upper", [[2, 0]], [1.0]),
    "ci": ("spine,wheel,sultan,tower,under", [[2, 0]], [1.5, 3.0]),
    "top": ("walls,shells", [[1, -1]], [1.0]),
}
# the plan under it, at the same scale: run -> (tile, how high it is cut, how bright)
PLANS = {
    "a": [(0, 0.4, [1.0, 2.4])],
    "b": [(1, 0.4, [1.0]), (1, 6.4, [1.0])],
    "bi": [(1, 6.4, [1.5, 3.0])],
    "c": [(2, 6.4, [1.0])],
    "ci": [(2, 6.4, [1.5, 3.0]), (2, 3.1, [1.5, 3.0])],
}
OUT = {"a": 2.4}                          # the brightness the house itself is shown in, where it is not the first
# what is taken from the pictures of the rooms: z from, z to, y from, y to, which run, which brightness; "over": laid over the house instead of in its place (a dome in a dome)
ROOMS = [
    ("gate.passage", 13.6, -10.4, -1.6, 9.4, "a", 2.4),
    ("sea.water", 82.0, 18.0, -21.0, -1.9, "a", 2.4),
    ("sea.water", 82.0, 55.2, -21.0, -1.9, "bi", 3.0),
    ("court.lung", 95.4, 91.2, -1.6, 1.5, "bi", 3.0),
    ("way", 163.6, 105.6, -5.8, -2.0, "bi", 3.0),
    ("under", 172.8, 137.6, -2.8, 4.3, "bi", 3.0),
    ("decree.hall", 155.2, 109.2, 4.2, 31.4, "bi", 1.5),
    ("decree.dock", 162.6, 155.2, 4.2, 9.4, "bi", 3.0),
    ("spine.mid", 168.4, 162.8, 4.2, 10.8, "bi", 1.5),
    ("", 217.0, 169.8, -2.8, 17.6, "", 0),
    ("under", 184.0, 170.4, -2.8, 4.3, "ci", 3.0),
    ("under", 216.6, 201.7, -2.8, 4.3, "ci", 3.0),
    ("wheel.gold", 184.4, 169.8, 4.2, 11.3, "ci", 1.5),
    ("wheel.blue", 217.0, 201.4, 4.2, 11.3, "ci", 1.5),
    ("sultan.ante", 184.4, 169.8, 11.3, 17.8, "ci", 1.5),
    ("sultan.bed", 217.0, 201.4, 11.3, 17.8, "ci", 1.5),
    ("sultan.bed over", 217.0, 201.4, 17.8, 23.0, "ci", 1.5),
    ("wheel.hub", 201.9, 183.9, -21.0, 24.4, "ci", 1.5),
    ("wheel.hub over", 201.9, 183.9, 24.4, 36.0, "ci", 1.5),
    ("tower.gate", 247.0, 230.6, 0.8, 9.6, "ci", 1.5),
    ("tower.organ", 244.8, 231.2, 10.6, 18.4, "ci", 1.5),
    ("tower.basin over", 244.8, 231.2, 19.4, 31.0, "ci", 1.5),
]
FADE = (201.9, 183.9, 4.4, -21.0)         # what one sees in the still water goes out in the dark further down
SPOILT = [("ci", [(245.4, 30.6), (238.4, 30.6), (244.9, 26.0)]), ("a", [(55.4, 17.0), (53.6, 17.0), (53.6, 11.0), (55.4, 11.0)])]      # (z, y: a corner of the tower's picture that came out in specks; the edge of a dome that the next stretch has whole)
CREAM, GOLD, DIM = (232, 222, 200), (212, 170, 96), (150, 142, 126)
BLACK = (0, 0, 0)


def arg(name, d):
    for a in sys.argv:
        if a.startswith("--" + name + "="):
            return a.split("=", 1)[1]
    return d


def tile(col, row):
    """a tile's middle: z, y"""
    return Z0 + WIDE * (col + 0.5), (TOP + LOW) * 0.5 - SIZE * row


def cuts(out):
    os.makedirs(out, exist_ok=True)
    day, hour, n = int(arg("day", "0")), float(arg("hour", "10.9")), 2 if "--fine" in sys.argv else 1
    with open(os.path.join(out, "runs.txt"), "w", encoding="utf-8", newline="\n") as f:
        for r, (zones, tiles, ks) in RUNS.items():
            jobs = []
            for i, (c, w) in enumerate(tiles):
                z, y = tile(c, w)
                for u in range(n):
                    for v in range(n):
                        zz, yy = z - WIDE * 0.5 + WIDE / n * (u + 0.5), y + SIZE * 0.5 - SIZE / n * (v + 0.5)
                        for k in ks:
                            jobs.append({"zone": zones.split(",")[-1], "cut": "long", "c": [0.0, yy, zz], "size": SIZE / n, "deep": 90.0, "bright": k, "hour": hour, "day": day, "wait": 30, "hide_ui": True,
                                         "eye": [0.0, yy, zz], "at": [-1.0, yy, zz], "out": os.path.join(os.path.abspath(out), "%s_%d_%d%d_%02d.png" % (r, i, u, v, round(k * 10))).replace(os.sep, "/")})
            for i, (c, y, kk) in enumerate(PLANS.get(r, [])):
                z = tile(c, 0)[0]
                for k in kk:
                    jobs.append({"zone": zones.split(",")[-1], "cut": "floor", "c": [0.0, y, z], "size": SIZE, "deep": 9.0, "bright": k, "hour": hour, "day": day, "wait": 30, "hide_ui": True,
                                 "eye": [0.0, y, z], "at": [-1.0, y, z], "out": os.path.join(os.path.abspath(out), "%s_plan%d_%02d.png" % (r, i, round(k * 10))).replace(os.sep, "/")})
            for i, j in enumerate(jobs):      # (the first waits for the light to have gone round the rooms; the same view in another brightness has nothing to wait for)
                j["wait"] = 30 if i == 0 else 5 if j["c"] == jobs[i - 1]["c"] and j["cut"] == jobs[i - 1]["cut"] else 12
            json.dump(jobs, open(os.path.join(out, r + ".json"), "w", encoding="utf-8"))
            f.write("%s %s\n" % (r, zones))
            print(r, zones, len(jobs))


# what the plan is put together from: z from, z to, x from, x to, which run, which of its plans, which brightness, how much lighter still (the upper garden lies in the palace's shade)
FLOORS = [
    (55.4, -15.6, -33.0, 33.0, "a", 0, 1.0, 1.2),
    (13.6, -10.4, -4.6, 4.6, "a", 0, 2.4, 1.0),
    (96.6, 55.2, -33.0, 33.0, "b", 0, 1.0, 1.2),
    (172.8, 81.6, -33.0, 33.0, "b", 1, 1.0, 1.2),
    (155.2, 109.2, -16.8, 16.8, "bi", 0, 1.5, 1.0),
    (162.7, 155.2, -16.8, 16.8, "bi", 0, 3.0, 1.0),
    (168.4, 162.8, -33.0, 33.0, "bi", 0, 1.5, 1.0),
    (217.4, 172.6, -33.0, 33.0, "c", 0, 1.0, 1.0),
    (290.0, 217.4, -33.0, 33.0, "c", 0, 1.0, 1.9),
    (216.0, 170.4, -22.6, 22.6, "ci", 0, 1.5, 1.0),
    (247.0, 230.4, -9.2, 12.8, "ci", 1, 1.5, 1.0),
]
GAP = 9.0                                 # metres of black between the two drawings, for the names of what is on the axis
AXIS = [(2.0, "the Throat"), (52.0, "the Court of the Thousand"), (101.5, "the Talar"), (132.0, "the Hall of the Decree"), (161.9, "the passage"), (177.2, "Gifts"), (193.0, "the Still Water"), (208.8, "Dreams"),
        (223.4, "the Upper\nGarden"), (239.0, "the Gate of\nGoing Out")]
# names beside what is not on the ground floor: z, y, words, where the words lie from there (l: they begin, r: they end, m: their middle)
SPOTS = [(50.0, -22.4, "the Sunless Sea, the cistern under the court", "m"), (-17.4, 10.6, "the Balcony of the Lake", "l"), (-26.4, -28.4, "the fore porch", "r"), (-84.0, -47.0, "the Golden Way, down to the harbour", "l"),
         (2.0, 41.3, "the Gate", "m"), (150.0, -7.2, "the lamp room and the Under-Way, further west", "m"), (249.5, 25.6, "the basin of the Ālph", "r"), (253.6, 14.4, "the organ that water plays", "r"),
         (208.8, 27.6, "the Sultan's bed", "m"), (105.4, 50.0, "the Dome in Air, a rib for every reign so far", "l")]


def sheet(src, out):
    from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFont
    n = 2 if os.path.exists(os.path.join(src, "a_0_11_10.png")) else 1
    one = Image.open(os.path.join(src, "a_0_00_10.png"))
    px = one.size[1] * n / SIZE           # pixels a metre
    south, north = Z0 + WIDE * 3, -122.0
    W, H = int((south - north) * px), int((SKY - LOW + GAP + SIZE) * px)
    im = Image.new("RGB", (W, H), BLACK)
    X = lambda z: (south - z) * px        # (looking west the north is on the right)
    Y = lambda y: (SKY - y) * px

    def whole(run, i, k):
        big = Image.new("RGB", (one.size[0] * n, one.size[1] * n), BLACK)
        for u in range(n):
            for v in range(n):
                p = os.path.join(src, "%s_%d_%d%d_%02d.png" % (run, i, u, v, round(k * 10)))
                if os.path.exists(p):
                    big.paste(Image.open(p).convert("RGB"), ((n - 1 - u) * one.size[0], v * one.size[1]))
                else:
                    print("missing", p)
        return big

    def put(b, x0, y0, box, over=False, lift=1.0):
        """the part `box` (in the sheet's pixels) of the picture b, whose corner lies at x0, y0"""
        box = [max(box[0], x0), max(box[1], y0), min(box[2], x0 + b.size[0]), min(box[3], y0 + b.size[1])]
        if box[2] > box[0] and box[3] > box[1]:
            q = b.crop((box[0] - x0, box[1] - y0, box[2] - x0, box[3] - y0))
            if lift != 1.0:
                q = ImageEnhance.Brightness(q).enhance(lift)
            if over:
                q = ImageChops.lighter(q, im.crop(box))
            im.paste(q, (box[0], box[1]))

    at = {}
    for run, (zones, tiles, ks) in RUNS.items():
        for i, (c, w) in enumerate(tiles):
            z, y = tile(c, w)
            for k in ks:
                b, x0, y0 = whole(run, i, k), int(round(X(z + WIDE * 0.5))), int(round(Y(y + SIZE * 0.5)))
                for r, pts in SPOILT:
                    if r == run:
                        ImageDraw.Draw(b).polygon([(X(q[0]) - x0, Y(q[1]) - y0) for q in pts], fill=BLACK)
                at[(run, k)] = (b, x0, y0)
            if run in ("lake", "a", "b", "c", "top"):
                b, x0, y0 = at[(run, OUT.get(run, ks[0]))]
                im.paste(b, (x0, y0))
    for nm, za, zb, ya, yb, run, k in ROOMS:
        if not run:                       # (the inside of a house: what stands behind it must not be seen through its walls)
            ImageDraw.Draw(im).rectangle((int(X(za)), int(Y(yb)), int(X(zb)), int(Y(ya))), fill=BLACK)
            continue
        b, x0, y0 = at[(run, k)]
        put(b, x0, y0, [int(X(za)), int(Y(yb)), int(X(zb)), int(Y(ya))], nm.endswith("over"))
    za, zb, ya, yb = FADE
    box = (int(X(za)), int(Y(ya)), int(X(zb)), int(Y(yb)))
    ramp = Image.linear_gradient("L").rotate(180).resize((box[2] - box[0], box[3] - box[1])).point(lambda v: int(min(255, v * 1.12) * 0.86))
    im.paste(Image.composite(im.crop(box), Image.new("RGB", ramp.size, BLACK), ramp), box[:2])
    mid = Y(LOW) + (GAP + SIZE * 0.5) * px      # the axis in the plan
    for za, zb, xa, xb, run, i, k, lift in FLOORS:
        p = os.path.join(src, "%s_plan%d_%02d.png" % (run, i, round(k * 10)))
        if not os.path.exists(p):
            print("missing", p)
            continue
        b = Image.open(p).convert("RGB")
        if n > 1:
            b = b.resize((b.size[0] * n, b.size[1] * n), Image.LANCZOS)
        c = PLANS[run][i][0]
        put(b, int(round(X(tile(c, 0)[0] + WIDE * 0.5))), int(round(mid - SIZE * 0.5 * px)), [int(X(za)), int(mid + xa * px), int(X(zb)), int(mid + xb * px)], False, lift)
    if "--bare" not in sys.argv:
        label(im, ImageDraw.Draw(im), ImageFont, X, Y, px)
    im.save(out, quality=92)
    print(out, im.size)


def _font(F, size, weight="Regular"):
    win = {"Regular": "georgia.ttf", "Bold": "georgiab.ttf", "Italic": "georgiai.ttf"}
    win2 = {"Regular": "times.ttf", "Bold": "timesbd.ttf", "Italic": "timesi.ttf"}
    cands = [
        "/usr/share/fonts/truetype/liberation/LiberationSerif-%s.ttf" % weight,
        os.path.join(os.environ.get("WINDIR", r"C:\Windows"), "Fonts", win.get(weight, "georgia.ttf")),
        os.path.join(os.environ.get("WINDIR", r"C:\Windows"), "Fonts", win2.get(weight, "times.ttf")),
    ]
    for p in cands:
        if os.path.exists(p):
            return F.truetype(p, int(size))
    return F.load_default()


def label(im, d, F, X, Y, px):
    s = px / 16.364
    f = lambda k, w="Regular": _font(F, k * s, w)
    d.text((60 * s, 40 * s), "THE CITADEL OF EREHWON", font=f(74, "Bold"), fill=CREAM)
    d.text((62 * s, 134 * s), "Cut open on its axis and seen looking west, with the ground floor under it at the same scale. Monday, eleven in the morning.", font=f(34, "Italic"), fill=DIM)
    x0 = im.size[0] - 70 * s - 50 * px    # a scale, in the air
    y0 = 110 * s
    for j in range(5):
        d.rectangle((x0 + 10 * px * j, y0, x0 + 10 * px * (j + 1), y0 + 11 * s), fill=CREAM if j % 2 == 0 else BLACK, outline=CREAM)
    for m in (0, 10, 50):
        d.text((x0 + m * px, y0 - 10 * s), "%d m" % m if m == 50 else str(m), font=f(30), fill=CREAM, anchor="ms")
    y = Y(LOW) + GAP * 0.5 * px
    for z, t in AXIS:
        d.text((X(z), y), t, font=f(34, "Italic"), fill=CREAM, anchor="mm", align="center")
    for z, yy, t, side in SPOTS:
        d.text((X(z), Y(yy)), t, font=f(30, "Italic"), fill=GOLD, anchor=side + "m")


# THE ROOFS AND GARDENS: six pictures of 222 x 125 m from above, north at the top. run: (zones, middle x, middle z)
HIGH = 125.0
OVER = {
    "r1w": ("walls,shells,gate,court,night,harem", -111.0, 10.0),
    "r1e": ("walls,shells,gate,court,bowl,street", 111.0, 10.0),
    "r2w": ("walls,shells,court,talar,night,rills,harem", -111.0, 101.5),
    "r2e": ("walls,shells,court,talar,street,chasm", 111.0, 101.5),
    "r3w": ("walls,shells,upper,forest,guard", -111.0, 190.0),
    "r3e": ("walls,shells,upper,chasm,yard,vizier,cups", 111.0, 190.0),
}
# which picture shows what: x from, x to, z from, z to
SEEN = [("r1w", -222, 0, -52.4, 72.0), ("r1e", 0, 222, -52.4, 72.0), ("r2w", -222, 0, 72.0, 163.6), ("r2e", 0, 143, 72.0, 150.0), ("r2e", 143, 222, 72.0, 129.0), ("r3w", -222, 0, 163.6, 252.4),
        ("r3e", 0, 143, 150.0, 252.4), ("r3e", 143, 222, 129.0, 252.4)]


# and for the map two pictures more, each of 631 x 355 m: the land with the town, and the land about the house. run: (zones, middle x, middle z, how deep one sees under y 60)
FAR = 355.0
LAND = {"t1": ("walls,land", 0.0, -245.0, 240.0), "t2": ("walls,land,shells", 0.0, 110.0, 200.0)}
MAP_PX = 2.4                              # the map's points a metre


def roofs(out):
    os.makedirs(out, exist_ok=True)
    day, hour = int(arg("day", "1")), float(arg("hour", "14.0"))
    with open(os.path.join(out, "runs.txt"), "w", encoding="utf-8", newline="\n") as f:
        for r, (zones, x, z, size, deep) in list((r, (*v, HIGH, 130.0)) for r, v in OVER.items()) + list((r, (*v[:3], FAR, v[3])) for r, v in LAND.items()):
            job = {"zone": "walls", "cut": "plan", "c": [x, 60.0, z], "size": size, "deep": deep, "bright": 1.0, "hour": hour, "day": day, "rest": 4, "wait": 6, "coarse": 90.0 if r in LAND else 80.0, "hide_ui": True, "eye": [x, 60.0, z],
                   "at": [x, 59.0, z], "out": os.path.join(os.path.abspath(out), r + ".png").replace(os.sep, "/")}
            json.dump([job], open(os.path.join(out, r + ".json"), "w", encoding="utf-8"))
            f.write("%s %s\n" % (r, zones))
            print(r, zones)


# the names on it: x, z, words, how large
NAMES = [(0, -18, "the North Gate", 44), (0, 35, "the Court of the Thousand", 50), (0, 102, "the Talar", 40), (0, 145, "the Hall of the Decree,\nand over it the Dome in Air", 40),
         (-41, 137, "the Waiting", 40), (41, 131, "the Hall of\nthe Two Horns", 40), (0, 207, "the Wheel House,\nand over it the Sultan's Rooms", 38), (-43, 194, "the Divan\nand the Library", 38),
         (43, 206, "the Court of Cups", 38), (-32, 225, "the Upper Garden", 40), (2, 240, "the Water Tower", 36), (-126, 70, "the Pleasure Dome", 48), (-112, 21, "the Night Garden", 46),
         (-106, 152, "the Garden of the Rills", 46), (-92, 183, "the Old Forest", 46), (-125, 214, "the Temple\nof the Turning", 40), (-174, 64, "the Household\nof the Dome", 40),
         (-181, 138, "the Envoys' House", 40), (-184, 198, "the Guard\nand the Stable", 40), (94, 40, "the Treasury", 40), (117, 122, "the Chancellery\nof Seals", 40),
         (118, 195, "the Grand\nVizier's House", 40), (172, 113, "the Grand Bath", 44), (173, 190, "the Yard", 44), (168, 43, "the Bowl of Climates", 44), (124, 76, "Counting Street", 40),
         (81, 166, "the Chasm", 40)]


def above(src, out):
    from PIL import Image, ImageDraw, ImageFilter, ImageFont
    px = 1080.0 / HIGH
    W, H = int(444 * px), int((252.4 + 52.4) * px)
    im = Image.new("RGB", (W, H), BLACK)
    X, Y = lambda x: (x + 222.0) * px, lambda z: (z + 52.4) * px
    for run, xa, xb, za, zb in SEEN:
        p = os.path.join(src, run + ".png")
        if not os.path.exists(p):
            print("missing", p)
            continue
        b = Image.open(p).convert("RGB")
        x0, y0 = int(round(X(OVER[run][1] - HIGH * 8.0 / 9.0))), int(round(Y(OVER[run][2] - HIGH * 0.5)))
        box = [max(int(X(xa)), x0), max(int(Y(za)), y0), min(int(X(xb)), x0 + b.size[0]), min(int(Y(zb)), y0 + b.size[1])]
        im.paste(b.crop((box[0] - x0, box[1] - y0, box[2] - x0, box[3] - y0)), box[:2])
    if "--bare" not in sys.argv:
        halo = Image.new("L", im.size, 0)
        dh, words = ImageDraw.Draw(halo), []
        for x, z, t, k in NAMES:
            f = _font(ImageFont, k, "Italic")
            words.append((X(x), Y(z), t, f))
            dh.multiline_text((X(x), Y(z)), t, font=f, fill=255, anchor="mm", align="center", stroke_width=5)
        im.paste(BLACK, (0, 0), halo.filter(ImageFilter.GaussianBlur(6)).point(lambda v: int(min(255, v * 1.5) * 0.72)))
        d = ImageDraw.Draw(im)
        for x, y, t, f in words:
            d.multiline_text((x, y), t, font=f, fill=CREAM, anchor="mm", align="center")
    im.save(out, quality=92)
    print(out, im.size)


# the map: x from -315.5 to 315.5, z from -422.5 to 287.5 (cd_guide.gd PICTURE)
def small(src, out):
    from PIL import Image, ImageChops, ImageDraw, ImageFilter
    x0, z0, x1, z1 = -FAR * 8.0 / 9.0, LAND["t1"][2] - FAR * 0.5, FAR * 8.0 / 9.0, LAND["t2"][2] + FAR * 0.5
    im = Image.new("RGB", (int(round((x1 - x0) * MAP_PX)), int(round((z1 - z0) * MAP_PX))), BLACK)
    house = Image.new("RGB", im.size, (0, 0, 0))
    parts = [(r, x0, x1, LAND[r][2] - FAR * 0.5, LAND[r][2] + FAR * 0.5, LAND[r][1], LAND[r][2], FAR) for r in LAND]
    parts += [(r, xa, xb, za, zb, OVER[r][1], OVER[r][2], HIGH) for r, xa, xb, za, zb in SEEN]
    for run, xa, xb, za, zb, cx, cz, high in parts:
        p = os.path.join(src, run + ".png")
        if not os.path.exists(p):
            print("missing", p)
            continue
        b = Image.open(p).convert("RGB")
        k = b.size[1] / high
        xa, xb, za, zb = max(xa, cx - high * 8.0 / 9.0), min(xb, cx + high * 8.0 / 9.0), max(za, cz - high * 0.5), min(zb, cz + high * 0.5)
        box = ((xa - cx) * k + b.size[0] * 0.5, (za - cz) * k + b.size[1] * 0.5, (xb - cx) * k + b.size[0] * 0.5, (zb - cz) * k + b.size[1] * 0.5)
        to = [int(round((xa - x0) * MAP_PX)), int(round((za - z0) * MAP_PX)), int(round((xb - x0) * MAP_PX)), int(round((zb - z0) * MAP_PX))]
        (im if run in LAND else house).paste(b.resize((to[2] - to[0], to[3] - to[1]), Image.LANCZOS, box=box), to[:2])
    # the house was drawn without the land it stands on: what is black round it, up to its walls, is the town's (what is black inside, a pool or a shaft, is its own)
    there = ImageChops.lighter(ImageChops.lighter(*house.split()[:2]), house.split()[2]).point(lambda v: 255 if v > 7 else 0)
    ImageDraw.floodfill(there, (0, 0), 128)
    im.paste(house, (0, 0), there.point(lambda v: 0 if v == 128 else 255).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.6)))
    im.save(out, quality=80, method=6)
    print(out, im.size, os.path.getsize(out))


if __name__ == "__main__":
    if len(sys.argv) > 2 and sys.argv[1] == "cuts":
        cuts(sys.argv[2])
    elif len(sys.argv) > 2 and sys.argv[1] == "roofs":
        roofs(sys.argv[2])
    elif len(sys.argv) > 3 and sys.argv[1] == "sheet":
        sheet(sys.argv[2], sys.argv[3])
    elif len(sys.argv) > 3 and sys.argv[1] == "above":
        above(sys.argv[2], sys.argv[3])
    elif len(sys.argv) > 3 and sys.argv[1] == "map":
        small(sys.argv[2], sys.argv[3])
    else:
        print(__doc__)
