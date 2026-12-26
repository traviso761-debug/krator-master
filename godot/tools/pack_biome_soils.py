#!/usr/bin/env python3
"""The soils of Greater Xanadu (godot/data/xanadu-sphere/terrain_rules.json "soils"), packed for the ground's shader
(shaders/lib/biome_soils.gdshaderinc, krator/biome_soils.gd): the material library's sets, each brought to one range of tone, so
the rules can lay any biome's colours on any of them, with the relief that decides which grain stands out where two soils meet.

  python3 godot/tools/pack_biome_soils.py            every soil the rules name, 512 px (the committed pack)
  python3 godot/tools/pack_biome_soils.py --size=1024   sharper, about 60 MB on disk and 104 MB of video memory: for a trial
  python3 godot/tools/pack_biome_soils.py --check    the pack against the rules, with its negatives
  python3 godot/tools/pack_biome_soils.py --relief [id ...]   what the pictures stand for in height, by the depth model (only for a new
                soil or a new picture: the results are committed). Needs tools/textures/depth.py's setup and its Python

Out: godot/data/ground_layers/biome-soils/
  tex/<id>_c.webp   rgb: the picture's hue times its tone (sRGB; the tone, linear, runs 0 to 1 with the same mean in every set, so a
                blend of dark and light by it keeps its mean through the mips), a: its relief, 0 to 1, by rank: every set's spread the
                same way about 0.5, so where two soils meet each shows on its own share of the ground (over())
  tex/<id>_n.webp   rg: the normal's lean toward +u and +v (v runs down the picture), b: roughness, a: occlusion
  soils.json    the order of the layers, each one's tile, mean hue and roughness; `wide`: the layers after the last, a rock wall, a meadow and a
                stony slope that tools/hero_ground/bake_wide.py makes (they are no soils; this keeps them as they are)
  relief/<id>.png   the height the depth model reads in a picture, white high (.gdignore: only this script reads them)
A row with "hero" in place of "lib" is a ground of the hero rim's (data/hero/ground/tex, tools/hero_ground/bake_tex.py), a scan with its own heights.
The library has no height maps. A scanned set's relief is its normals integrated (as the hero rim's, tools/hero_ground/bake_tex.py load).
Every other set's normals were made from the picture's brightness (tools/textures/process.py step 4), where a black cobble is a pit and a
pale one a plateau, both flat: lit, they are noise. Those take their shapes from the depth model (tools/textures/trials/npu-normals: on
scanned cobbles it agrees with the truth 0.63, brightness 0.12) and only their finest grain from brightness; their normals are made anew,
as steep as the soil stands (`near.rise`).
"""
import json
import os
import re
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
RELIEF = os.path.join(OUT, 'relief')           # and these
HERO = os.path.join(ROOT, 'godot', 'data', 'hero', 'ground', 'tex')
HERO_LIB = {'moss': 'core/materials, ground.turf.native', 'gneiss': 'core/materials, rock.gneiss.banded'}      # (its others are Poly Haven's)
GRAIN = 0.10                                   # how much of brightness's grain lies on the depth model's shapes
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


def blur(h, s):
    return ndimage.gaussian_filter(h, s, mode='wrap')


def scanned(row):
    """whether a set's normals are measured, not made from its picture"""
    if 'hero' in row:
        return True
    with open(os.path.join(LIB, row['lib'], 'meta.json'), encoding='utf-8') as f:
        return (json.load(f).get('processing') or {}).get('script') != 'tools/textures/process.py'


def even(x):
    return (x - x.mean()) / max(x.std(), 1e-9)


def shapes(d, L):
    """a relief as by_rank has it (0.2 a deviation about 0.5): the depth model's heights d (relief/<id>.png) with the picture's own bulge
    taken out, and brightness L's finest grain on them. The few deepest and highest spots are drawn in, none is cut flat"""
    s = d.shape[0]
    d = blur(2.2 * np.arctanh(np.clip(d * 2 - 1, -0.997, 0.997)), s / 512)
    g = L - blur(L, s / 24)
    h = even(even(d - blur(d, s / 14)) + GRAIN * even(g - blur(g, s / 340)))
    return 0.5 + 0.2 * 3.0 * np.tanh(h / 3.0)


def stand(row):
    """metres from a soil's lowest grain to its highest"""
    return row['near']['rise'] if 'near' in row else 0.022 * row['tile']


def normals(h, m, tile):
    """the lean of a relief h that stands m metres over a tile, as a normal map has it (0 to 1, +y up the picture)"""
    k = m * h.shape[0] / (2.0 * tile)
    gx, gy = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * k, (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * k
    w = np.sqrt(gx ** 2 + gy ** 2 + 1.0)
    return np.dstack([0.5 - 0.5 * gx / w, 0.5 + 0.5 * gy / w, 0.5 + 0.5 / w])


def over(s, ha, hb, px):
    """the shader's bs_over: how much of the second soil is drawn where its share is s and the two reliefs are ha and hb; px: the
    metres of ground in a pixel"""
    t = np.clip((px - 0.015) / 0.075, 0, 1)
    near = 1.0 - t * t * (3.0 - 2.0 * t)
    rough = 4.83 * near / (1.0 + 3.2 * px)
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


def as_open(ao):
    """a scan's measured openness on the footing of the soils', whose creases alone are dark: 0.63 of the sky by and large where they have 0.94, a trail in
    the shade was half as light as the turf beside it, and the stones on it shone. (Its roughness the same way: 0.65 among 0.9, it was a wet path)"""
    return np.clip(ao / np.median(ao), 0, 1) ** 0.55


def pictures(row):
    """a soil's colour (linear), normals (+y up the picture) and roughness, and a scan's measured height and how open it lies"""
    if 'hero' in row:                           # a ground of the hero rim's (tools/hero_ground/bake_tex.py), its heights scanned with it
        q = []
        for s in 'cn':
            p = os.path.join(HERO, '%s_%s.webp' % (row['hero'], s))
            if os.path.getsize(p) < 1024:
                sys.exit('pack_biome_soils: %s is a Git LFS pointer (git lfs pull --include="godot/data/hero/ground/tex/*")' % p)
            # (band by band: a resize of all four weighs the colours by the height)
            q.append(np.dstack([np.asarray(b.resize((SIZE, SIZE), Image.LANCZOS)) for b in Image.open(p).convert('RGBA').split()]) / 255.0)
        return lin(q[0][..., :3]), q[1][..., :2], np.clip(q[1][..., 2] + 0.20, 0, 1), q[0][..., 3], as_open(q[1][..., 3])
    d = os.path.join(LIB, row['lib'])

    def im(f, m):
        p = os.path.join(d, f)
        p = p if os.path.isfile(p) else p[:-4] + '.png'      # a few sets keep their normals lossless
        if os.path.getsize(p) < 1024:
            sys.exit('pack_biome_soils: %s is a Git LFS pointer (git lfs pull --include="core/materials/library/%s/*")' % (p, row['lib']))
        return np.asarray(Image.open(p).convert(m).resize((SIZE, SIZE), Image.LANCZOS)) / 255.0
    return lin(im('albedo.jpg', 'RGB')), im('normal.jpg', 'RGB'), im('roughness.png', 'L'), None, None


def pack(row):
    c, n, r, h, ao = pictures(row)
    L = np.maximum(c @ LUM, 1e-4)
    t = tone(L)
    hue = c / L[..., None]
    rgb = hue * t[..., None]
    over = rgb.max(-1)                          # a hue too strong for its tone is let go toward grey, the tone kept
    k = np.where(over > 1.0, (1.0 - t) / np.maximum(over - t, 1e-6), 1.0)
    rgb = t[..., None] + (rgb - t[..., None]) * k[..., None]
    f = os.path.join(RELIEF, row['id'] + '.png')
    if h is not None:
        pass
    elif scanned(row):
        h = relief(n)
        ao = np.clip(1 - 1.6 * np.maximum(0, blur(h, SIZE / 90) - h), 0, 1)
    else:
        h = shapes(np.asarray(Image.open(f).convert('L').resize((SIZE, SIZE), Image.LANCZOS)) / 255.0, L)
        n = normals(h, stand(row), row['tile'])
        ao = np.clip(1 - 1.1 * np.maximum(0, blur(h, SIZE / 90) - h) - 0.8 * np.maximum(0, blur(h, SIZE / 30) - h), 0, 1)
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
    return {'id': row['id'], 'lib': row.get('lib', 'data/hero/ground: tex/%s (%s)' % (row.get('hero'), HERO_LIB.get(row.get('hero'), 'Poly Haven, CC0'))), 'tile': row['tile'], 'rock': bool(row.get('rock', False)), 'hue': [round(float(v), 3) for v in mean],
            'rough': round(float(np.clip(r, 0.2, 1).mean()), 3), 'tone': round(float(t.mean()), 3),
            'relief': 'scan' if scanned(row) else 'depth model', 'bytes': size}


def read_relief(rows):
    """the depth model's reading of every picture whose normals are not measured, into relief/"""
    sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
    import depth
    os.makedirs(RELIEF, exist_ok=True)
    open(os.path.join(RELIEF, '.gdignore'), 'w').close()
    for row in rows:
        if scanned(row):
            continue
        a = np.asarray(Image.open(os.path.join(LIB, row['lib'], 'albedo.jpg')).convert('RGB').resize((1024, 1024), Image.LANCZOS)) / 255.0
        d, on = depth.height(a)
        d = d.reshape(512, 2, 512, 2).mean((1, 3))
        d = 0.5 + 0.5 * np.tanh(even(d - blur(d, 512 / 6)) / 2.2)       # (eight bits: finest where most of the ground lies; shapes undoes it)
        p = os.path.join(RELIEF, row['id'] + '.png')
        Image.fromarray(np.round(d * 255).astype(np.uint8), 'L').save(p + '.tmp', 'PNG', optimize=True)
        os.replace(p + '.tmp', p)
        print('%-12s %s, %d KB' % (row['id'], on, os.path.getsize(p) // 1024), flush=True)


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
    raw = [lin(np.asarray(Image.open(os.path.join(LIB, r['lib'], 'albedo.jpg')).convert('RGB').resize((128, 128)), float) / 255) @ LUM for r in rows if 'lib' in r]
    ok('  negative: the library pictures as they are do not', max(abs(q.mean() - TONE) for q in raw) > 0.2, '%.3f to %.3f' % (min(q.mean() for q in raw), max(q.mean() for q in raw)))
    ok('every set meets itself at its edges', max(seam) < 2.6, 'worst %.2f of the steps inside it, %s' % (max(seam), ids[int(np.argmax(seam))]))
    ok('  negative: a strip pasted from elsewhere shows', np.median(step) > 1.3 * np.median(seam), '%.2f against %.2f' % (np.median(step), np.median(seam)))
    # the wide pictures (tools/hero_ground/bake_wide.py), the layers after the last soil
    code = open(os.path.join(ROOT, 'godot', 'shaders', 'lib', 'biome_soils.gdshaderinc'), encoding='utf-8').read()
    held = [float(x) for x in re.search(r'uvec2 bs_face\(.*?- vec4\(0\.5, 0\.5, 0\.5, ([\d.]+)\)', code, re.S).groups()
            + re.search(r'vec4 bs_open\(.*?layer == 1 \? ([\d.]+) : ([\d.]+)\)', code, re.S).groups()]
    wide, tilt, torn, moved = [], [], [], []
    for s in doc.get('wide', []):
        a = np.asarray(Image.open(os.path.join(TEX, s['id'] + '_n.webp')).convert('RGBA'), float) / 255
        inner = 0.5 * (np.abs(np.diff(a, axis=1)).mean() + np.abs(np.diff(a, axis=0)).mean())
        torn.append(0.5 * (np.abs(a[:, 0] - a[:, -1]).mean() + np.abs(a[0] - a[-1]).mean()) / inner)
        tilt.append(np.abs(a[..., :2].mean((0, 1)) - 0.5).max())
        wide.append(a[..., 3].mean())
        moved.append(a.shape[0] == doc['size'])
    ok('the three wide pictures are there, a layer each', len(wide) == 3 and all(moved), '%d' % len(wide))
    ok('each meets itself at its edges and leans no way by and large', max(torn) < 1.6 and max(tilt) < 0.01, 'worst %.2f of the steps inside it, %.3f' % (max(torn), max(tilt)))
    ok('and is as open by and large as the shader takes it to be', max(abs(a - b) for a, b in zip(wide, held)) < 0.012, ', '.join('%.3f and %.3f' % q for q in zip(wide, held)))
    ok('  negative: taken for one another they are not', abs(wide[0] - held[2]) > 0.05)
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
    if '--relief' in sys.argv:
        only = [a for a in sys.argv[1:] if not a.startswith('--')]
        return read_relief([r for r in rows if not only or r['id'] in only])
    os.makedirs(TEX, exist_ok=True)
    with ProcessPoolExecutor(int(os.environ.get('SOILS_WORKERS', '3'))) as ex:
        got = list(ex.map(pack, rows))
    at = os.path.join(OUT, 'soils.json')
    wide = json.load(open(at, encoding='utf-8')).get('wide', []) if os.path.exists(at) else []      # (tools/hero_ground/bake_wide.py's)
    keep = {'%s_%s.webp' % (g['id'], s) for g in got + wide for s in 'cn'}
    for f in sorted(os.listdir(TEX)):
        if f.endswith('.webp') and f not in keep:
            os.remove(os.path.join(TEX, f))
    doc = {'format': 'krator-biome-soils', 'size': SIZE, 'tone': TONE, 'tool': 'godot/tools/pack_biome_soils.py',
           'source': 'core/materials/library (its licences: each set\'s meta.json)', 'soils': [{k: v for k, v in g.items() if k != 'bytes'} for g in got]}
    if wide:
        doc['wide'] = wide
    with open(os.path.join(OUT, 'soils.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(doc, f, indent=1, ensure_ascii=False)
        f.write('\n')
    print('%d soils at %d px, %.1f MB' % (len(got), SIZE, sum(g['bytes'] for g in got) / 1e6))


if __name__ == '__main__':
    main()
