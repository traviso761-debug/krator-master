"""THE LAW THAT NOTHING IS RED, measured: how much of each picture is, and where.

    python3 godot/sanctum/tools/red.py <picture.png> [...] [--most=0.05]

A pixel counts as red when its hue lies within 14 degrees of red, on the side of the Eternian amber as on that of the pink, it is
coloured (saturation over 0.35) and one can see it (value over 0.10). Prints the share in per cent, the brightest patch of it, and FAIL
for a picture with more than --most per cent. Lit skin, wood and gilt come close: they lie between 18 and 45 degrees."""
import sys
import numpy as np
from PIL import Image

most = 0.05
files = []
for a in sys.argv[1:]:
    if a.startswith("--most="):
        most = float(a[7:])
    else:
        files.append(a)
bad = 0
total = 0.0
for f in files:
    c = np.asarray(Image.open(f).convert("RGB")).astype(np.float32) / 255.0
    hi, lo = c.max(2), c.min(2)
    d = hi - lo
    r, g, b = c[..., 0], c[..., 1], c[..., 2]
    hue = np.where(hi == r, 60.0 * (g - b) / np.maximum(d, 1e-6), 180.0)
    m = (np.abs(hue) < 14.0) & (d / np.maximum(hi, 1e-6) > 0.35) & (hi > 0.10)
    share = 100.0 * m.mean()
    total += share
    where = ""
    if m.any():
        v = np.where(m, hi, 0.0)
        y, x = np.unravel_index(int(v.argmax()), v.shape)
        where = "brightest at (%d,%d): %s, hue %.0f" % (x, y, "#%02x%02x%02x" % tuple(int(round(q * 255)) for q in c[y, x]), hue[y, x])
    if share > most:
        bad += 1
    print("%-46s %7.3f%%  %s%s" % (f.rsplit("/", 1)[-1], share, "FAIL  " if share > most else "", where))
print("%d pictures, %.4f%% red on the average, %d over %.2f%%" % (len(files), total / max(1, len(files)), bad, most))
sys.exit(1 if bad else 0)
