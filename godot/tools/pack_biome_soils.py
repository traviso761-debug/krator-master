#!/usr/bin/env python3
"""The soils of Greater Xanadu (godot/data/xanadu-sphere/terrain_rules.json "soils"), packed for the ground's shader
(shaders/lib/biome_soils.gdshaderinc, krator/biome_soils.gd): the material library's sets, each brought to one range of tone, so
the rules can lay any biome's colours on any of them, with the relief that decides which grain stands out where two soils meet.

  python3 godot/tools/pack_biome_soils.py            every soil the rules name, 512 px (the committed pack)
  python3 godot/tools/pack_biome_soils.py --size=1024   sharper, about 60 MB on disk and 104 MB of video memory: for a trial
  python3 godot/tools/pack_biome_soils.py --check    the pack against the rules, with its negatives

Out: godot/data/ground_layers/biome-soils/
  tex/<id>_c.webp   rgb: the picture's hue times its tone (sRGB; the tone, linear, runs 0 to 1 with the same mean in every set, so a
                blend of dark and light by it keeps its mean through the mips), a: its relief, 0 to 1, by rank: every set's spread the
                same way about 0.5, so where two soils meet each shows on its own share of the ground (over())
  tex/<id>_n.webp   rg: the normal's lean toward +u and +v (v runs down the picture), b: roughness, a: occlusion
  soils.json    the order of the layers, each one's tile, mean hue and roughness
The library has no height maps, so the relief is the normals integrated (as the hero rim's, tools/hero_ground/bake_tex.py load).
"""
import json
import os
import sys
from concurrent.futures import ProcessPoolExecutor

import numpy as np
from PIL import Image
from scipy import ndimage
from scipy.special import ndtri

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
LIB = os.path.join(ROOT, 'core', 'materials', 'library')
RULES = os.path.join(ROOT, 'godot', 'data', 'xanadu-sphere', 'terrain_rules.json')
OUT = os.path.join(ROOT, 'godot', 'data', 'ground_layers', 'biome-soils')
TEX = os.path.join(OUT, 'tex')                 # in Git LFS (.gitattributes, godot/data/**/tex/*.webp)
SIZE = int(next((a[7:] for a in sys.argv[1:] if a.startswith('--size=')), '512'))
TONE = 0.42                                    # the mean of every set's tone, linear
LUM = np.array([0.2126, 0.7152, 0.0722])
Q_COLOUR, Q_NORMAL = 78, 84


def lin(c):
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def srgb(c):
    c = np.clip(c, 0, 1)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)


def relief(n):
    """the normals integrated (Frankot and Chellappa), the picture's own bulge taken out, 0 to 1"""
    s = n.shape[0]
    gx, gy = -(n[..., 0] * 2 - 1), (n[..., 1] * 2 - 1)
    fx, fy = np.meshgrid(np.fft.fftfreq(s), np.fft.fftfreq(s))
    den = fx ** 2 + fy ** 2
    den[0, 0] = 1
    h = np.real(np.fft.ifft2((-1j * fx * np.fft.fft2(gx) - 1j * fy * np.fft.fft2(gy)) / den))
    h = h - ndimage.gaussian_filter(h, s / 5, mode='wrap')
    lo, hi = np.percentile(h, (1, 99))
    return np.clip((h - lo) / max(hi - lo, 1e-6), 0, 1)


def by_rank(h):
    """the relief's order kept and its spread made every set's: a bell 0.2 wide about 0.5"""
    r = np.empty(h.size)
    r[np.argsort(h.ravel(), kind='stable')] = (np.arange(h.size) + 0.5) / h.size
    return np.clip(0.5 + 0.2 * ndtri(r), 0, 1).reshape(h.shape)


def over(s, ha, hb, px):
    """the shader's bs_over: how much of the second soil is drawn where its share is s and the two reliefs are ha and hb; px: the
    metres of ground in a pixel"""
    t = np.clip((px - 0.015) / 0.075, 0, 1)
    near = 1.0 - t * t * (3.0 - 2.0 * t)
    rough = 4.83 * near / (1.0 + 21.0 * px)
    return 1.0 / (1.0 + np.exp(-(np.log(s / (1.0 - s)) * np.sqrt(1.0 + rough ** 2) + 28.4 * near * (hb - ha))))


def tone(L):
    """the picture's light and dark from 0 to 1 with the mean at TONE: its slow drift out (it is what shows the tile's repeat)"""
    s = L.shape[0]
    L = np.maximum(L, 1e-4)
    slow = np.exp(ndimage.gaussian_filter(np.log(L), s / 9, mode='wrap'))
    z = L / slow ** 0.8
    lo, hi = np.percentile(z, (1.5, 98.5))
    u = np.clip((z - lo) / max(hi - lo, 1e-6), 0, 1)
    a, b = 0.2, 5.0
    for _ in range(40):                        # the power that brings the mean to TONE
        m = np.sqrt(a * b)
        if (u ** m).mean() > TONE:
            a = m
        else:
            b = m
    return u ** np.sqrt(a * b)


def pack(row):
    d = os.path.join(LIB, row['lib'])

    def im(f, m):
        p = os.path.join(d, f)
        p = p if os.path.isfile(p) else p[:-4] + '.png'      # a few sets keep their normals lossless
        if os.path.getsize(p) < 1024:
            sys.exit('pack_biome_soils: %s is a Git LFS pointer (git lfs pull --include="core/materials/library/%s/*")' % (p, row['lib']))
        return np.asarray(Image.open(p).convert(m).resize((SIZE, SIZE), Image.LANCZOS)) / 255.0
    c, n, r = lin(im('albedo.jpg', 'RGB')), im('normal.jpg', 'RGB'), im('roughness.png', 'L')
    L = np.maximum(c @ LUM, 1e-4)
    t = tone(L)
    hue = c / L[..., None]
    rgb = hue * t[..., None]
    over = rgb.max(-1)                          # a hue too strong for its tone is let go toward grey, the tone kept
    k = np.where(over > 1.0, (1.0 - t) / np.maximum(over - t, 1e-6), 1.0)
    rgb = t[..., None] + (rgb - t[..., None]) * k[..., None]
    h = relief(n)
    ao = np.clip(1 - 1.6 * np.maximum(0, ndimage.gaussian_filter(h, SIZE / 90, mode='wrap') - h), 0, 1)
    a = np.dstack([srgb(rgb), by_rank(h)])
    b = np.dstack([n[..., 0], 1.0 - n[..., 1], np.clip(r, 0.2, 1), ao])
    size = 0
    for q, s, ql in ((a, 'c', Q_COLOUR), (b, 'n', Q_NORMAL)):
        p = os.path.join(TEX, '%s_%s.webp' % (row['id'], s))
        Image.fromarray(np.round(np.clip(q, 0, 1) * 255).astype(np.uint8), 'RGBA').save(p + '.tmp', 'WEBP', quality=ql, method=6, exact=True,
                                                                                         alpha_quality=70)
        os.replace(p + '.tmp', p)               # never in place: the outputs can be links shared by worktrees
        size += os.path.getsize(p)
    mean = (rgb.reshape(-1, 3).mean(0) / t.mean())
    return {'id': row['id'], 'lib': row['lib'], 'tile': row['tile'], 'rock': bool(row.get('rock', False)), 'hue': [round(float(v), 3) for v in mean],
            'rough': round(float(np.clip(r, 0.2, 1).mean()), 3), 'tone': round(float(t.mean()), 3), 'bytes': size}


def check(rows):
    fails = []

    def ok(label, cond, detail=''):
        print('%s  %s%s' % ('PASS' if cond else 'FAIL', label, '  (%s)' % detail if detail else ''))
        if not cond:
            fails.append(label)
    doc = json.load(open(os.path.join(OUT, 'soils.json'), encoding='utf-8'))
    ids = [s['id'] for s in doc['soils']]
    ok('the pack holds the soils of the rules, in their order', ids == [r['id'] for r in rows], '%d soils' % len(ids))
    ok('  negative: with two of them swapped it does not', ids[1:2] + ids[:1] + ids[2:] != [r['id'] for r in rows])
    means, seam, step = [], [], []
    for s in doc['soils']:
        a = np.asarray(Image.open(os.path.join(TEX, s['id'] + '_c.webp')).convert('RGBA'), float) / 255
        L = lin(a[..., :3]) @ LUM
        means.append(L.mean())
        # a tile meets itself: the step over its edge against the steps inside it
        inner = 0.5 * (np.abs(np.diff(a, axis=1)).mean() + np.abs(np.diff(a, axis=0)).mean())
        edge = 0.5 * (np.abs(a[:, 0] - a[:, -1]).mean() + np.abs(a[0] - a[-1]).mean())
        seam.append(edge / inner)
        m = a.shape[1] // 2 + 9
        step.append(np.abs(a[:, m] - a[:, 8]).mean() / inner)
    ok('every set has the same mean tone', max(abs(m - TONE) for m in means) < 0.03, '%.3f to %.3f' % (min(means), max(means)))
    raw = [lin(np.asarray(Image.open(os.path.join(LIB, r['lib'], 'albedo.jpg')).convert('RGB').resize((128, 128)), float) / 255) @ LUM for r in rows]
    ok('  negative: the library pictures as they are do not', max(abs(q.mean() - TONE) for q in raw) > 0.2, '%.3f to %.3f' % (min(q.mean() for q in raw), max(q.mean() for q in raw)))
    ok('every set meets itself at its edges', max(seam) < 2.6, 'worst %.2f of the steps inside it, %s' % (max(seam), ids[int(np.argmax(seam))]))
    ok('  negative: a strip pasted from elsewhere shows', np.median(step) > 1.3 * np.median(seam), '%.2f against %.2f' % (np.median(step), np.median(seam)))
    # where two soils meet each is drawn on its share of the ground, near and far
    H = []
    for s in doc['soils']:
        if not s['rock']:
            m = [np.asarray(Image.open(os.path.join(TEX, s['id'] + '_c.webp')).convert('RGBA'), float)[..., 3] / 255]
            while m[-1].shape[0] > 1:
                q = m[-1]
                m.append(0.25 * (q[::2, ::2] + q[1::2, ::2] + q[::2, 1::2] + q[1::2, 1::2]))
            H.append(m)
    rng = np.random.default_rng(3)

    def drawn(f):
        worst = 0.0
        for lod in range(0, 10, 3):
            px = 1.9 * 2.0 ** lod / doc['size']
            for share in (0.1, 0.3, 0.5):
                v = []
                for a in range(len(H)):
                    p, q = H[a][lod], H[(a + 7) % len(H)][lod]
                    i, j, k, n = (rng.integers(0, p.shape[0], 4000) for _ in range(4))
                    v.append(f(share, p[i, j], q[k, n], px).mean())
                worst = max(worst, abs(np.mean(v) - share))
        return worst

    def once(s, ha, hb, px):                    # the first rule: the higher by share times relief, over a fixed gap
        a, b = (1.0 - s) * (0.25 + 1.5 * ha), s * (0.25 + 1.5 * hb)
        top = np.maximum(a, b)
        gap = 0.28 * top / np.maximum(top, 0.4)
        a, b = np.maximum(a - top + gap, 0), np.maximum(b - top + gap, 0)
        return b * b / np.maximum(a * a + b * b, 1e-6)
    now, was = drawn(over), drawn(once)
    ok('where two soils meet each is drawn on its share, at any distance', now < 0.06, '%.3f off at most' % now)
    ok('  negative: by the higher of share times relief the lesser is lost', was > 0.2, '%.2f off' % was)
    print('%d failed' % len(fails))
    return 1 if fails else 0


def main():
    rows = json.load(open(RULES, encoding='utf-8'))['soils']
    if '--check' in sys.argv:
        sys.exit(check(rows))
    os.makedirs(TEX, exist_ok=True)
    with ProcessPoolExecutor(int(os.environ.get('SOILS_WORKERS', '3'))) as ex:
        got = list(ex.map(pack, rows))
    keep = {'%s_%s.webp' % (g['id'], s) for g in got for s in 'cn'}
    for f in sorted(os.listdir(TEX)):
        if f.endswith('.webp') and f not in keep:
            os.remove(os.path.join(TEX, f))
    doc = {'format': 'krator-biome-soils', 'size': SIZE, 'tone': TONE, 'tool': 'godot/tools/pack_biome_soils.py',
           'source': 'core/materials/library (its licences: each set\'s meta.json)', 'soils': [{k: v for k, v in g.items() if k != 'bytes'} for g in got]}
    with open(os.path.join(OUT, 'soils.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(doc, f, indent=1, ensure_ascii=False)
        f.write('\n')
    print('%d soils at %d px, %.1f MB' % (len(got), SIZE, sum(g['bytes'] for g in got) / 1e6))


if __name__ == '__main__':
    main()
