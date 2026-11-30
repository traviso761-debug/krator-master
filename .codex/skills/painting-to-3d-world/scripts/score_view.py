#!/usr/bin/env python3
"""Score a render of the sanity view against the reference painting (SKILL.md §2 step 5, references/scoring.md).

    python3 score_view.py REFERENCE RENDER [--out cmp.png] [--json] [--target 0.70]
                          [--history loop.json [--note "raised the east ridge"] [--reverted]]

REFERENCE  the painting / photo / sketch.  RENDER  a screenshot from the preset camera that matches it
           (`verify_heavy.py --cam "cx,cy,cz,tx,ty,tz"` at the reference's aspect ratio).

Deterministic and model-free: numpy + Pillow only. It answers "how close is the massing, the skyline, the
light and the palette, and what exactly is off", so a vision judgement is spent only on a render that has
already passed the gates.

HARD gates (a fail cannot be averaged away; fix these first):
  skyline     per column, the row where the sky ends (sky = the region flood-filled from the top edge by
              colour similarity). Mean |ref - render| as a fraction of frame height, gate 0.06.
  sky share   fraction of the frame that is sky, gate |diff| <= 0.08.
SOFT signals (each 0..1, weighted into `fidelity`):
  massing     correlation of the large-scale value pattern (luma blurred to a 16x10 grid)
  structure   windowed luma SSIM on a 128 px grid
  edges       Sobel edge overlap, with 2 px tolerance (a painting's edges are loose)
  tone        luma histogram parity
  palette     CIEDE2000 between the reference's 6 dominant colours and the render's nearest
  zones       CIEDE2000 of the mean colour in each cell of a 3x3 grid (gives the per-zone tags)
  haze        parity of contrast falloff toward the horizon (aerial perspective)

Verdict: reject (a hard gate failed), probe (soft signals disagree: spread > 0.35, look yourself), pass
(fidelity >= --target, no defect tags) or refine. Defect tags are concrete: "skyline-high-left",
"zone-lower-right-darker", "palette-missing-#5a3f7a", "haze-too-little"...

--history FILE appends this run and applies the stop policy (from img2threejs, Apache-2.0, jangtrinh):
success, the same defect surviving two fixes, oscillation, plateau (gain < 0.02) or the 6-iteration
ceiling. When it says stop, stop and report what still differs.
"""
import argparse, json, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

W = 256                      # working width; height follows the reference's aspect
SKYLINE_GATE = 0.06
SKYSHARE_GATE = 0.08
WEIGHTS = dict(massing=0.22, structure=0.12, edges=0.12, tone=0.12, palette=0.17, zones=0.17, haze=0.08)
ZONE_NAMES = [['upper-left', 'upper-centre', 'upper-right'], ['middle-left', 'centre', 'middle-right'],
              ['lower-left', 'lower-centre', 'lower-right']]


# ------------------------------------------------------------------ images
def load(path, size=None):
    im = Image.open(path).convert('RGB')
    if size:
        im = im.resize(size, Image.LANCZOS)
    return np.asarray(im, dtype=np.float64) / 255.0


def fit(ref_path, ren_path):
    """Both at W px wide. The render is centre-cropped to the reference's aspect (and the mismatch reported)."""
    ref = Image.open(ref_path).convert('RGB')
    ren = Image.open(ren_path).convert('RGB')
    ra, va = ref.width / ref.height, ren.width / ren.height
    if va > ra:      # render wider: crop sides
        nw = int(round(ren.height * ra)); x0 = (ren.width - nw) // 2
        ren = ren.crop((x0, 0, x0 + nw, ren.height))
    elif va < ra:
        nh = int(round(ren.width / ra)); y0 = (ren.height - nh) // 2
        ren = ren.crop((0, y0, ren.width, y0 + nh))
    H = max(16, int(round(W / ra)))
    a = np.asarray(ref.resize((W, H), Image.LANCZOS), dtype=np.float64) / 255.0
    b = np.asarray(ren.resize((W, H), Image.LANCZOS), dtype=np.float64) / 255.0
    return a, b, abs(va - ra) / ra


def luma(a):
    return a[..., 0] * 0.2126 + a[..., 1] * 0.7152 + a[..., 2] * 0.0722


def to_lab(a):
    c = np.where(a > 0.04045, ((a + 0.055) / 1.055) ** 2.4, a / 12.92)
    M = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])
    xyz = c @ M.T / np.array([0.95047, 1.0, 1.08883])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)


def de2000(l1, l2):
    """CIEDE2000 between Lab arrays of the same shape (..., 3)."""
    L1, a1, b1 = l1[..., 0], l1[..., 1], l1[..., 2]
    L2, a2, b2 = l2[..., 0], l2[..., 1], l2[..., 2]
    C1, C2 = np.hypot(a1, b1), np.hypot(a2, b2)
    Cb = (C1 + C2) / 2
    G = 0.5 * (1 - np.sqrt(Cb ** 7 / (Cb ** 7 + 25 ** 7)))
    a1p, a2p = (1 + G) * a1, (1 + G) * a2
    C1p, C2p = np.hypot(a1p, b1), np.hypot(a2p, b2)
    h1p = np.degrees(np.arctan2(b1, a1p)) % 360
    h2p = np.degrees(np.arctan2(b2, a2p)) % 360
    dLp, dCp = L2 - L1, C2p - C1p
    dh = h2p - h1p
    dh = np.where(dh > 180, dh - 360, np.where(dh < -180, dh + 360, dh))
    dh = np.where(C1p * C2p == 0, 0, dh)
    dHp = 2 * np.sqrt(C1p * C2p) * np.sin(np.radians(dh / 2))
    Lbp, Cbp = (L1 + L2) / 2, (C1p + C2p) / 2
    hs = h1p + h2p
    hbp = np.where(C1p * C2p == 0, hs, np.where(np.abs(h1p - h2p) > 180, np.where(hs < 360, hs + 360, hs - 360) / 2, hs / 2))
    T = (1 - 0.17 * np.cos(np.radians(hbp - 30)) + 0.24 * np.cos(np.radians(2 * hbp))
         + 0.32 * np.cos(np.radians(3 * hbp + 6)) - 0.20 * np.cos(np.radians(4 * hbp - 63)))
    dth = 30 * np.exp(-((hbp - 275) / 25) ** 2)
    Rc = 2 * np.sqrt(Cbp ** 7 / (Cbp ** 7 + 25 ** 7))
    Sl = 1 + 0.015 * (Lbp - 50) ** 2 / np.sqrt(20 + (Lbp - 50) ** 2)
    Sc, Sh = 1 + 0.045 * Cbp, 1 + 0.015 * Cbp * T
    Rt = -np.sin(np.radians(2 * dth)) * Rc
    return np.sqrt((dLp / Sl) ** 2 + (dCp / Sc) ** 2 + (dHp / Sh) ** 2 + Rt * (dCp / Sc) * (dHp / Sh))


def blur(x, n):
    """Box-average a 2D array down to an n-wide grid (aspect kept)."""
    h, w = x.shape
    m = max(1, int(round(n * h / w)))
    return np.asarray(Image.fromarray(x.astype(np.float32), 'F').resize((n, m), Image.BOX), dtype=np.float64)


# ------------------------------------------------------------------ sky and skyline
def texture(l, r=2):
    """Local luma standard deviation in a (2r+1)^2 window."""
    k = 2 * r + 1
    def box(x):
        p = np.pad(x, r, mode='edge'); c = p.cumsum(0).cumsum(1)
        c = np.pad(c, ((1, 0), (1, 0)))
        return (c[k:, k:] - c[:-k, k:] - c[k:, :-k] + c[:-k, :-k]) / (k * k)
    m = box(l)
    return np.sqrt(np.maximum(box(l * l) - m * m, 0))


def sky_mask(lab, l):
    """Sky = the smooth region connected to the top edge: grown from the smooth top-edge pixels through pixels
    that are smooth (local luma std < 0.035) and within CIEDE2000 30 of the seeds' mean colour. Foliage,
    branches and rooftops are textured, so a canopy or an interior with a busy top edge finds (almost) no sky,
    which is the right answer. Gradient and painted skies pass because the test is smoothness, not one colour."""
    h, w, _ = lab.shape
    t = texture(l)
    smooth = t < 0.035
    seed = np.zeros((h, w), bool)
    seed[0] = smooth[0]
    if seed[0].mean() < 0.15:
        return np.zeros((h, w), bool)
    mean = lab[0][seed[0]].mean(0)
    allowed = (t < 0.05) & (de2000(lab, np.broadcast_to(mean, lab.shape)) < 30)
    mask = seed & allowed
    while True:                     # 4-connected flood fill by repeated dilation
        grow = mask.copy()
        grow[1:] |= mask[:-1]; grow[:-1] |= mask[1:]; grow[:, 1:] |= mask[:, :-1]; grow[:, :-1] |= mask[:, 1:]
        grow &= allowed
        if (grow == mask).all():
            return mask
        mask = grow


def skyline(mask):
    """Per column, the row just below the lowest sky pixel (0 where the column has no sky). The lowest, not the
    first non-sky pixel: a UI bar, a sun disc or a bird at the top edge must not move the skyline."""
    h = mask.shape[0]
    last = h - 1 - mask[::-1].argmax(0)
    return np.where(mask.any(0), last + 1, 0).astype(np.float64)


# ------------------------------------------------------------------ soft signals
def corr(a, b):
    a, b = a.ravel() - a.mean(), b.ravel() - b.mean()
    d = np.sqrt((a * a).sum() * (b * b).sum())
    return float((a * b).sum() / d) if d > 1e-9 else 0.0


def ssim(a, b, win=8):
    h, w = a.shape
    h, w = h // win * win, w // win * win
    A = a[:h, :w].reshape(h // win, win, w // win, win).swapaxes(1, 2).reshape(-1, win * win)
    B = b[:h, :w].reshape(h // win, win, w // win, win).swapaxes(1, 2).reshape(-1, win * win)
    ma, mb = A.mean(1), B.mean(1)
    va, vb = A.var(1), B.var(1)
    cov = ((A - ma[:, None]) * (B - mb[:, None])).mean(1)
    c1, c2 = 0.01 ** 2, 0.03 ** 2
    s = ((2 * ma * mb + c1) * (2 * cov + c2)) / ((ma ** 2 + mb ** 2 + c1) * (va + vb + c2))
    return float(np.clip(s.mean(), 0, 1))


def edges(l):
    gx = np.zeros_like(l); gy = np.zeros_like(l)
    gx[1:-1, 1:-1] = (l[:-2, 2:] + 2 * l[1:-1, 2:] + l[2:, 2:]) - (l[:-2, :-2] + 2 * l[1:-1, :-2] + l[2:, :-2])
    gy[1:-1, 1:-1] = (l[2:, :-2] + 2 * l[2:, 1:-1] + l[2:, 2:]) - (l[:-2, :-2] + 2 * l[:-2, 1:-1] + l[:-2, 2:])
    g = np.hypot(gx, gy)
    return g > max(0.08, np.percentile(g, 85))    # the strongest 15 %: linework, not texture noise


def dilate(m, r):
    out = m.copy()
    for dy in range(-r, r + 1):
        for dx in range(-r, r + 1):
            out |= np.roll(np.roll(m, dy, 0), dx, 1)
    return out


def edge_overlap(ea, eb):
    """Symmetric: the share of each edge set lying within 2 px of the other, averaged."""
    da, db = dilate(ea, 2), dilate(eb, 2)
    pa = (ea & db).sum() / max(1, ea.sum())
    pb = (eb & da).sum() / max(1, eb.sum())
    return float((pa + pb) / 2)


def tone(a, b, bins=16):
    ha = np.histogram(a, bins, (0, 1))[0] / a.size
    hb = np.histogram(b, bins, (0, 1))[0] / b.size
    return float(max(0.0, 1 - np.abs(ha - hb).sum() / 2))


def kmeans_lab(lab, k=6, iters=12):
    """Deterministic k-means in Lab: seeds are luminance quantiles."""
    px = lab.reshape(-1, 3)
    order = np.argsort(px[:, 0])
    c = px[order[((np.arange(k) + 0.5) / k * len(px)).astype(int)]].copy()
    for _ in range(iters):
        d = ((px[:, None, :] - c[None]) ** 2).sum(-1)
        lab_i = d.argmin(1)
        for j in range(k):
            sel = px[lab_i == j]
            if len(sel):
                c[j] = sel.mean(0)
    w = np.bincount(lab_i, minlength=k) / len(px)
    return c, w


def lab_to_hex(l):
    L, a, b = l
    fy = (L + 16) / 116; fx = fy + a / 500; fz = fy - b / 200
    def inv(f): return f ** 3 if f ** 3 > 0.008856 else (f - 16 / 116) / 7.787
    xyz = np.array([inv(fx) * 0.95047, inv(fy), inv(fz) * 1.08883])
    M = np.array([[3.2406, -1.5372, -0.4986], [-0.9689, 1.8758, 0.0415], [0.0557, -0.2040, 1.0570]])
    c = M @ xyz
    c = np.where(c > 0.0031308, 1.055 * np.clip(c, 0, None) ** (1 / 2.4) - 0.055, 12.92 * c)
    return '#%02x%02x%02x' % tuple(int(round(v)) for v in np.clip(c, 0, 1) * 255)


def de_score(de, good=4.0, bad=25.0):
    return float(np.clip(1 - (de - good) / (bad - good), 0, 1))


def haze_profile(l, mask):
    """Contrast (luma std) of ground pixels in the band just under the skyline vs the bottom band."""
    h = l.shape[0]
    sl = skyline(mask)
    hz = int(np.clip(np.median(sl), 0, h - 4))
    if h - hz < 12:
        return None
    band = max(3, (h - hz) // 5)
    far = l[hz: hz + band][~mask[hz: hz + band]]
    near = l[h - band:][~mask[h - band:]]
    if far.size < 20 or near.size < 20:
        return None
    return float(far.std() / max(near.std(), 1e-3))


# ------------------------------------------------------------------ evaluate
def evaluate(ref_path, ren_path, target):
    a, b, aspect_err = fit(ref_path, ren_path)
    h = a.shape[0]
    la, lb = luma(a), luma(b)
    Lab_a, Lab_b = to_lab(a), to_lab(b)
    ma, mb = sky_mask(Lab_a, la), sky_mask(Lab_b, lb)
    sa, sb = skyline(ma), skyline(mb)
    tags, notes = [], []

    # hard gates (the skyline gate needs a sky in the reference; sky share always applies)
    has_sky = ma.mean() > 0.02
    sky_err = float(np.mean(np.abs(sa - sb)) / h) if has_sky else 0.0
    if not has_sky:
        notes.append('no sky found in the reference (busy top edge): skyline gate skipped')
    share_a, share_b = float(ma.mean()), float(mb.mean())
    thirds = np.array_split(np.arange(W), 3)
    for name, cols in zip(('left', 'centre', 'right'), thirds):
        d = float(np.mean(sb[cols] - sa[cols]) / h)           # + : render's ground starts lower = skyline low
        if has_sky and abs(d) > SKYLINE_GATE * 0.75:
            tags.append('skyline-%s-%s' % ('low' if d > 0 else 'high', name))
    gates = {
        'skyline': {'value': round(sky_err, 4), 'max': SKYLINE_GATE, 'pass': sky_err <= SKYLINE_GATE},
        'sky_share': {'value': round(share_b - share_a, 4), 'max': SKYSHARE_GATE, 'ref': round(share_a, 3),
                      'render': round(share_b, 3), 'pass': abs(share_b - share_a) <= SKYSHARE_GATE or not has_sky},
    }
    if not has_sky and share_b - share_a > SKYSHARE_GATE:
        notes.append('the render has a smooth top-connected region (%.0f%%) where the painting has none: sky showing, '
                     'or a hazy/flat surface reading as sky; a tag, not a gate' % (share_b * 100))
    if abs(share_b - share_a) > SKYSHARE_GATE:
        tags.append('sky-share-%s' % ('too-much' if share_b > share_a else 'too-little'))

    # soft signals
    s = {}
    s['massing'] = max(0.0, corr(blur(la, 16), blur(lb, 16)))
    s['structure'] = ssim(blur(la, 128), blur(lb, 128))
    s['edges'] = edge_overlap(edges(la), edges(lb))
    s['tone'] = tone(la, lb)
    pa, wa = kmeans_lab(Lab_a[::2, ::2])
    pb, _ = kmeans_lab(Lab_b[::2, ::2])
    pal_de = []
    for c, w in zip(pa, wa):
        d = de2000(np.broadcast_to(c, pb.shape), pb)
        pal_de.append(float(d.min()))
        if w > 0.06 and d.min() > 12:
            tags.append('palette-missing-%s' % lab_to_hex(c))
    s['palette'] = de_score(float(np.dot(pal_de, wa)))
    zones, zde = [], []
    for i, rows in enumerate(np.array_split(np.arange(h), 3)):
        for j, cols in enumerate(thirds):
            za = Lab_a[rows][:, cols].reshape(-1, 3).mean(0)
            zb = Lab_b[rows][:, cols].reshape(-1, 3).mean(0)
            de = float(de2000(za, zb))
            zde.append(de)
            dL, da_, db_ = zb - za
            z = {'zone': ZONE_NAMES[i][j], 'dE': round(de, 1), 'dL': round(float(dL), 1),
                 'da': round(float(da_), 1), 'db': round(float(db_), 1)}
            zones.append(z)
            if de > 10:
                why = []
                if abs(dL) > 6: why.append('lighter' if dL > 0 else 'darker')
                if abs(db_) > 6: why.append('warmer' if db_ > 0 else 'cooler')
                if abs(da_) > 6: why.append('more-magenta' if da_ > 0 else 'greener')
                tags.append('zone-%s-%s' % (ZONE_NAMES[i][j], '-'.join(why) or 'hue'))
    s['zones'] = de_score(float(np.mean(zde)), 3.0, 20.0)
    ha, hb = haze_profile(la, ma), haze_profile(lb, mb)
    if ha is None or hb is None:
        s['haze'] = None
        notes.append('haze: no usable horizon band in one image; signal skipped')
    else:
        s['haze'] = float(np.clip(1 - abs(np.log(max(hb, 1e-3) / max(ha, 1e-3))) / np.log(3), 0, 1))
        if s['haze'] < 0.6:
            tags.append('haze-too-%s' % ('little' if hb > ha else 'much'))
    if s['tone'] < 0.6:
        tags.append('tone-%s' % ('brighter' if lb.mean() > la.mean() else 'darker'))
    if s['massing'] < 0.5:
        tags.append('massing-off')

    used = {k: v for k, v in s.items() if v is not None}
    wsum = sum(WEIGHTS[k] for k in used)
    fid = sum(WEIGHTS[k] * v for k, v in used.items()) / wsum
    spread = max(used.values()) - min(used.values())
    if not all(g['pass'] for g in gates.values()):
        verdict = 'reject'
    elif spread > 0.35 and fid >= target - 0.1:
        verdict = 'probe'
    elif fid >= target and not tags:
        verdict = 'pass'
    else:
        verdict = 'refine'
    if aspect_err > 0.02:
        notes.append('render aspect differs from the reference by %.0f%%: centre-cropped; shoot at the reference aspect' % (aspect_err * 100))
    return dict(verdict=verdict, fidelity=round(fid, 3), target=target, gates=gates,
                signals={k: (round(v, 3) if v is not None else None) for k, v in s.items()},
                spread=round(spread, 3), defectTags=sorted(set(tags)), zones=zones,
                palette=[{'ref': lab_to_hex(c), 'weight': round(float(w), 3), 'nearest_dE': round(d, 1)} for c, w, d in zip(pa, wa, pal_de)],
                horizon={'ref_row': round(float(np.median(sa)) / h, 3), 'render_row': round(float(np.median(sb)) / h, 3)},
                notes=notes), (a, b, ma, mb, sa, sb, pa, wa, pb)


# ------------------------------------------------------------------ comparison sheet
def sheet(out, res, data):
    a, b, ma, mb, sa, sb, pa, wa, pb = data
    h = a.shape[0]
    S = 2
    def img(x): return Image.fromarray((np.clip(x, 0, 1) * 255).astype(np.uint8)).resize((W * S, h * S), Image.NEAREST)
    A, B = img(a), img(b)
    ov = img(a * 0.5 + b * 0.5)
    for im in (A, B, ov):
        d = ImageDraw.Draw(im)
        d.line([(x * S, sa[x] * S) for x in range(W)], fill=(255, 60, 60), width=2)
        d.line([(x * S, sb[x] * S) for x in range(W)], fill=(60, 220, 255), width=2)
    pad, top = 8, 22
    out_im = Image.new('RGB', (W * S * 3 + pad * 4, h * S + top + 110), (24, 22, 20))
    d = ImageDraw.Draw(out_im)
    for k, (im, t) in enumerate(((A, 'reference (red skyline)'), (B, 'render (cyan skyline)'), (ov, 'overlay'))):
        x0 = pad + k * (W * S + pad)
        out_im.paste(im, (x0, top)); d.text((x0, 5), t, fill=(240, 230, 210))
    # zone grid on the overlay
    x0 = pad + 2 * (W * S + pad)
    for z, (i, j) in zip(res['zones'], [(i, j) for i in range(3) for j in range(3)]):
        cx, cy = x0 + int((j + 0.5) * W * S / 3), top + int((i + 0.5) * h * S / 3)
        col = (120, 220, 120) if z['dE'] <= 6 else (240, 200, 80) if z['dE'] <= 10 else (250, 90, 70)
        d.text((cx - 14, cy - 6), 'dE%.0f' % z['dE'], fill=col)
    y = top + h * S + 8
    d.text((pad, y), 'palette (ref above, nearest render below)', fill=(240, 230, 210))
    for k, (c, w) in enumerate(zip(pa, wa)):
        nb = pb[int(np.argmin(de2000(np.broadcast_to(c, pb.shape), pb)))]
        d.rectangle([pad + k * 44, y + 16, pad + k * 44 + 40, y + 36], fill=lab_to_hex(c))
        d.rectangle([pad + k * 44, y + 38, pad + k * 44 + 40, y + 58], fill=lab_to_hex(nb))
    sig = '  '.join('%s %.2f' % (k, v) for k, v in res['signals'].items() if v is not None)
    d.text((pad + 290, y + 16), '%s   fidelity %.3f / %.2f   %s' % (res['verdict'].upper(), res['fidelity'], res['target'], sig), fill=(240, 230, 210))
    d.text((pad + 290, y + 34), 'gates: skyline %.3f (<= %.2f)  sky share %+.3f (<= %.2f)' % (
        res['gates']['skyline']['value'], SKYLINE_GATE, res['gates']['sky_share']['value'], SKYSHARE_GATE), fill=(240, 230, 210))
    d.text((pad + 290, y + 52), ('tags: ' + ', '.join(res['defectTags']))[:200], fill=(250, 170, 120))
    out_im.save(out)


# ------------------------------------------------------------------ the stop policy
def decide(history, target, max_iter=6, min_delta=0.02):
    """After img2threejs's correction_loop.decide (Apache-2.0): first match wins; the ceiling cannot be bypassed."""
    last = history[-1]
    prev = history[-2] if len(history) > 1 else None
    if last['verdict'] == 'pass':
        return 'stop', 'success: target met with no open defects'
    if last['verdict'] == 'probe':
        return 'stop', 'probe: the signals disagree; look at the sheet yourself before the next change'
    if prev:
        same = sorted(set(last['defectTags']) & set(prev['defectTags']))
        if same and last['fidelity'] - prev['fidelity'] < min_delta:
            return 'stop', 'the same defect survived two fixes (%s): rethink the approach or ask the user' % same[0]
    if sum(1 for x in history if x.get('reverted')) >= 2:
        return 'stop', 'two fixes made it worse and were reverted: oscillating'
    if len(history) >= 3:
        f0, f1, f2 = (x['fidelity'] for x in history[-3:])
        if (f1 - f0) * (f2 - f1) < 0 and min(abs(f1 - f0), abs(f2 - f1)) >= min_delta:
            return 'stop', 'oscillating: the score went up and down over the last three runs'
    if prev and last['fidelity'] - prev['fidelity'] < min_delta and last['fidelity'] < target:
        return 'stop', 'plateau: gain under %.2f below the target; show the user and ask' % min_delta
    if len(history) >= max_iter:
        return 'stop', 'ceiling: %d iterations; show the user what still differs' % max_iter
    return 'continue', 'still improving'


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('reference'); ap.add_argument('render')
    ap.add_argument('--out', help='comparison sheet (png)')
    ap.add_argument('--json', action='store_true', help='print the full result as JSON')
    ap.add_argument('--target', type=float, default=0.70,
                    help='fidelity to aim for; a painting is not a photo, so 0.70 is already close (calibrate per world)')
    ap.add_argument('--history', help='loop file: this run is appended and the stop policy applied')
    ap.add_argument('--note', default='', help='what changed since the last run (kept in the history)')
    ap.add_argument('--reverted', action='store_true', help='the change before this run was reverted')
    a = ap.parse_args()
    res, data = evaluate(a.reference, a.render, a.target)
    if a.out:
        sheet(a.out, res, data)
        res['sheet'] = a.out
    if a.history:
        hist = json.load(open(a.history)) if os.path.isfile(a.history) else []
        hist.append(dict(render=os.path.basename(a.render), fidelity=res['fidelity'], verdict=res['verdict'],
                         defectTags=res['defectTags'], reverted=a.reverted, note=a.note))
        json.dump(hist, open(a.history, 'w'), indent=1)
        res['loop'] = dict(zip(('action', 'reason'), decide(hist, a.target)), iteration=len(hist))
    if a.json:
        print(json.dumps(res, indent=1))
    else:
        print('%s  fidelity %.3f (target %.2f)  spread %.2f' % (res['verdict'].upper(), res['fidelity'], a.target, res['spread']))
        for k, g in res['gates'].items():
            print('  gate %-9s %+.3f  (max %.2f)  %s' % (k, g['value'], g['max'], 'ok' if g['pass'] else 'FAIL'))
        print('  ' + '  '.join('%s %.2f' % (k, v) for k, v in res['signals'].items() if v is not None))
        print('  horizon at %.0f%% of the frame in the reference, %.0f%% in the render' % (
            res['horizon']['ref_row'] * 100, res['horizon']['render_row'] * 100))
        for t in res['defectTags']:
            print('  - ' + t)
        for n in res['notes']:
            print('  note: ' + n)
        if 'loop' in res:
            print('  loop %d: %s (%s)' % (res['loop']['iteration'], res['loop']['action'].upper(), res['loop']['reason']))
        if a.out:
            print('  sheet: ' + a.out)
    sys.exit(1 if res['verdict'] == 'reject' else 0)


if __name__ == '__main__':
    main()
