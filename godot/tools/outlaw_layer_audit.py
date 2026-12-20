#!/usr/bin/env python3
"""Read the RGB layer audit pictures of godot/tests/character/outlaw_layer_audit.gd (one flat colour per slot,
KCharFigure.SLOT_DEBUG_HEX, on black) and report what shows through what.

Each pixel is classed by its colour with the brightness taken out (the debug view shades half-Lambert): skin, legs,
feet, torso, gloves, back, head, hair, implant, or background. An island (4-connected pixels of one class) is a
POKE when it is a lower layer than what surrounds it and nearly all of its rim (--closed of it) is a higher layer:
skin under any garment, the legs under the boots, the legs or feet under the torso, gloves, back or head, the torso
or gloves under the back or head; and one garment must frame --single of the rim (the gap between an arm and the body,
framed by the sleeve and the coat together, is not a poke).
Skin framed by the head slot is not counted (a face in a hood or behind a veil is meant to show); nor is an island
that touches the background anywhere (it comes out from under a hem or a cuff). Islands under --min px are noise;
over --max px are a garment's own opening, not a poke.

  python godot/tools/outlaw_layer_audit.py <folder> [--min 10] [--max 2500] [--closed 0.85] [--sheet worst.png]
      [--fail 0]   # exit 1 when a tier's worst picture pokes more pixels than --fail (0: never fail)

Writes <folder>/layer-audit.md (per tier: pictures, pokes, poke pixels, the worst picture) and .json.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
from collections import defaultdict

import numpy as np
from PIL import Image

SLOT_HEX = {
    "skin": "#FF00FF", "legs": "#00D4FF", "feet": "#FFAA00", "torso": "#22EE55", "gloves": "#FFEE00",
    "back": "#9944FF", "head": "#FF4422", "implant": "#44FFCC", "hair": "#FF88AA",
}
NAMES = list(SLOT_HEX)
RANK = {"skin": 0, "legs": 1, "feet": 1.5, "torso": 2, "gloves": 2, "back": 3, "head": 3, "implant": -1, "hair": -1}
BG = len(NAMES)


def _rgb(h: str) -> np.ndarray:
    return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], dtype=np.float64) / 255.0


def classify(img: np.ndarray) -> np.ndarray:
    a = img.astype(np.float32) / 255.0
    mx = a.max(axis=2)
    norm = a / np.maximum(mx, 1e-6)[..., None]
    refs = np.stack([_rgb(SLOT_HEX[n]) for n in NAMES]).astype(np.float32)
    d = ((norm[:, :, None, :] - refs[None, None, :, :]) ** 2).sum(axis=3)
    cls = d.argmin(axis=2)
    cls[mx < 0.06] = BG
    return cls


def islands(mask: np.ndarray):
    """4-connected components of a boolean mask: (label image, count)"""
    try:
        from scipy import ndimage
        lab, n = ndimage.label(mask)
        return lab, n
    except ImportError:
        pass
    h, w = mask.shape
    lab = np.zeros((h, w), np.int32)
    n = 0
    ys, xs = np.nonzero(mask)
    for y0, x0 in zip(ys, xs):
        if lab[y0, x0]:
            continue
        n += 1
        st = [(y0, x0)]
        lab[y0, x0] = n
        while st:
            y, x = st.pop()
            for yy, xx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                if 0 <= yy < h and 0 <= xx < w and mask[yy, xx] and not lab[yy, xx]:
                    lab[yy, xx] = n
                    st.append((yy, xx))
    return lab, n


def audit_picture(path: str, opt) -> dict:
    img = np.asarray(Image.open(path).convert("RGB"))
    cls = classify(img)
    h, w = cls.shape
    pokes = []
    poke_mask = np.zeros((h, w), bool)
    for ci, name in enumerate(NAMES):
        r = RANK[name]
        if r < 0 or r >= 3:
            continue
        lab, n = islands(cls == ci)
        if n == 0:
            continue
        sizes = np.bincount(lab.ravel())
        for k in range(1, n + 1):
            sz = int(sizes[k])
            if sz < opt.min or sz > opt.max:
                continue
            ys, xs = np.nonzero(lab == k)
            y0, y1, x0, x1 = max(ys.min() - 1, 0), min(ys.max() + 2, h), max(xs.min() - 1, 0), min(xs.max() + 2, w)
            sub = lab[y0:y1, x0:x1] == k
            ring = np.zeros_like(sub)
            ring[1:, :] |= sub[:-1, :]
            ring[:-1, :] |= sub[1:, :]
            ring[:, 1:] |= sub[:, :-1]
            ring[:, :-1] |= sub[:, 1:]
            ring &= ~sub
            rim = cls[y0:y1, x0:x1][ring]
            if rim.size == 0 or (rim == BG).any():
                continue
            rim_rank = np.array([RANK[NAMES[c]] if c < BG else -9 for c in rim])
            higher = rim_rank > r
            if higher.mean() < opt.closed:
                continue
            cnt = np.bincount(rim[higher], minlength=BG)
            framing = int(cnt.argmax())
            if cnt[framing] < opt.single * rim.size:
                continue                    # framed by two garments (the gap between an arm and the body), not inside one
            if name == "skin" and NAMES[framing] in ("head", "hair"):
                continue
            pokes.append({"slot": name, "under": NAMES[framing], "px": sz, "at": [int(xs.mean()), int(ys.mean())]})
            poke_mask[lab == k] = True
    return {"pokes": pokes, "px": int(poke_mask.sum()), "mask": poke_mask}


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("folder")
    ap.add_argument("--min", type=int, default=10)
    ap.add_argument("--max", type=int, default=2500)
    ap.add_argument("--closed", type=float, default=0.85)
    ap.add_argument("--single", type=float, default=0.7, help="share of the rim one garment must frame")
    ap.add_argument("--sheet", default="")
    ap.add_argument("--fail", type=int, default=0)
    opt = ap.parse_args(argv)
    pics = sorted(f for f in os.listdir(opt.folder) if f.endswith(".png") and "__" in f)
    by_tier = defaultdict(list)
    worst = []
    for f in pics:
        m = re.match(r"(.+?)__(mpfb_\w+?)__h(-?\d+)__(.+)\.png$", f)
        if not m:
            continue
        r = audit_picture(os.path.join(opt.folder, f), opt)
        tier, body = m.group(1), m.group(2)
        by_tier[tier].append((f, body, r))
        worst.append((r["px"], f, r))
    rows = []
    for tier in sorted(by_tier):
        lst = by_tier[tier]
        n_p = sum(len(r["pokes"]) for _, _, r in lst)
        px = sum(r["px"] for _, _, r in lst)
        wf, _, wr = max(lst, key=lambda t: t[2]["px"])
        kinds = defaultdict(int)
        for _, _, r in lst:
            for p in r["pokes"]:
                kinds["%s under %s" % (p["slot"], p["under"])] += p["px"]
        rows.append({"tier": tier, "pictures": len(lst), "pokes": n_p, "poke_px": px, "worst": wf, "worst_px": wr["px"],
                     "kinds": dict(sorted(kinds.items(), key=lambda kv: -kv[1]))})
    md = ["# RGB layer audit: %s" % opt.folder, "",
          "%d pictures, %d tiers; a poke is a lower layer framed by a higher one (min %d px, max %d px, closed %.2f)" % (
              len(pics), len(rows), opt.min, opt.max, opt.closed), "",
          "| tier | pictures | pokes | poke px | worst picture (px) | what |", "|---|---|---|---|---|---|"]
    for r in rows:
        md.append("| %s | %d | %d | %d | %s (%d) | %s |" % (r["tier"], r["pictures"], r["pokes"], r["poke_px"], r["worst"], r["worst_px"],
                                                       ", ".join("%s %d" % kv for kv in list(r["kinds"].items())[:3])))
    with open(os.path.join(opt.folder, "layer-audit.md"), "w", encoding="utf-8", newline="\n") as fh:
        fh.write("\n".join(md) + "\n")
    with open(os.path.join(opt.folder, "layer-audit.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump({"rows": rows}, fh, indent=1)
    if opt.sheet:
        worst.sort(key=lambda t: -t[0])
        tiles = []
        for px, f, r in worst[:8]:
            im = np.asarray(Image.open(os.path.join(opt.folder, f)).convert("RGB")).copy()
            im[r["mask"]] = (255, 255, 255)
            tiles.append(Image.fromarray(im).resize((im.shape[1] // 2, im.shape[0] // 2)))
        if tiles:
            W, H = tiles[0].size
            sheet = Image.new("RGB", (W * 2, H * ((len(tiles) + 1) // 2)))
            for i, t in enumerate(tiles):
                sheet.paste(t, ((i % 2) * W, (i // 2) * H))
            sheet.save(opt.sheet)
    for r in rows:
        print("%-44s %3d pics %4d pokes %7d px  worst %s" % (r["tier"], r["pictures"], r["pokes"], r["poke_px"], r["worst"]))
    bad = [r for r in rows if opt.fail and r["worst_px"] > opt.fail]
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
