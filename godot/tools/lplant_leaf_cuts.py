#!/usr/bin/env python3
"""The grown trees' leaf cuts (godot/krator/lplant/leaf_cuts.json): how high a leaf picture's alpha is cut at each smaller size, so a crown keeps
as much leaf from afar as beside the eye.

A leaf is cut out of its card where the picture's alpha passes a preset's threshold (0.4; the blossom sheets 0.82 and 0.5, to lose a keyed halo).
The picture's smaller sizes are averages: a thin raceme's alpha falls under the threshold in them, and the crown thins to its twigs as one walks
away (Xanadu's wisteria lost three fifths of its blossom between 40 and 330 m, and its far card, the owner's "medium distance plants", then stood
in full bloom behind bare ones). Here each picture's cover, the share of its sheet that passes the cut, is measured at full size, and the threshold
that gives the same cover is found at the sizes the shader reads (realistic_tree.gdshader, KRATOR 15: at its cap, 4 texels to a sprig, and 1.4, 2.4
and 3.4 levels finer).

  python3 godot/tools/lplant_leaf_cuts.py            measure every picture the presets name, write the table
  python3 godot/tools/lplant_leaf_cuts.py --check    is the table the pictures' (by their sha256, so LFS pointers will do), and is none missing?

A picture that is an LFS pointer here keeps the line it has. Needs numpy and Pillow (not for --check)."""
import argparse
import glob
import hashlib
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TABLE = os.path.join(ROOT, 'godot', 'krator', 'lplant', 'leaf_cuts.json')
PRESETS = os.path.join(ROOT, 'godot', 'krator', 'lplant', '*.gd')
CUTS = {'card.blossom': [0.4, 0.5, 0.82]}        # a picture cut at another height than 0.4 by some preset
AT = [-3.4, -2.4, -1.4, 0.0]                     # levels from the shader's cap
# card.leaf.photonic's three rosettes (leaf_uv_mode 2): u, v, width, height
ROSETTES = [(0.185, 0.030, 0.620, 0.490), (0.015, 0.440, 0.473, 0.528), (0.496, 0.440, 0.486, 0.510)]


def named():
    """every leaf picture a preset names"""
    out = set()
    for f in glob.glob(PRESETS):
        with open(f, encoding='utf-8') as fh:
            text = fh.read()
        for m in re.finditer(r'"(?:card|leaf)":\s*"([^"]+)"', text):
            if m.group(1).startswith('card.') or '/' in m.group(1):
                out.add(m.group(1))
        # the boughs that stand in for a species' twig (lplant_xanadu.gd, BOUGH)
        for m in re.finditer(r'"(?:xa|oi)\.[a-z_]+":\s*"([a-z]+)"', text):
            out.add('godot/data/xanadu-trees/tex/bough_%s.webp' % m.group(1))
    return sorted(out)


def file_of(pic):
    if '/' in pic:
        return os.path.join(ROOT, *pic.split('/'))
    for e in ('albedo.jpg', 'albedo.png'):
        p = os.path.join(ROOT, 'core', 'materials', 'library', pic, e)
        if os.path.exists(p):
            return p
    return ''


def sha_of(p):
    """a file's sha256, or the one its LFS pointer names; and whether the picture itself is here"""
    if not p or not os.path.exists(p):
        return '', False
    with open(p, 'rb') as f:
        b = f.read()
    if len(b) < 1024 and b.startswith(b'version https://git-lfs'):
        m = re.search(rb'oid sha256:([0-9a-f]{64})', b)
        return (m.group(1).decode() if m else ''), False
    return hashlib.sha256(b).hexdigest(), True


def measure(p, cuts):
    import numpy as np
    from PIL import Image
    a = np.asarray(Image.open(p).convert('RGBA'))[:, :, 3].astype(np.float32) / 255.0
    size = min(a.shape)
    mips = [a]
    while min(mips[-1].shape) > 1:
        m = mips[-1]
        m = m[:m.shape[0] // 2 * 2, :m.shape[1] // 2 * 2]
        mips.append((m[0::2, 0::2] + m[1::2, 0::2] + m[0::2, 1::2] + m[1::2, 1::2]) * 0.25)

    def bilinear(m, u, v):
        h, w = m.shape
        x, y = np.clip(u * w - 0.5, 0, w - 1), np.clip(v * h - 0.5, 0, h - 1)
        x0, y0 = np.floor(x).astype(int), np.floor(y).astype(int)
        x1, y1 = np.minimum(x0 + 1, w - 1), np.minimum(y0 + 1, h - 1)
        fx, fy = x - x0, y - y0
        return (m[y0, x0] * (1 - fx) + m[y0, x1] * fx) * (1 - fy) + (m[y1, x0] * (1 - fx) + m[y1, x1] * fx) * fy

    def read(level, u, v):
        lo = int(np.floor(level))
        lo = min(lo, len(mips) - 1)
        hi = min(lo + 1, len(mips) - 1)
        f = min(level, len(mips) - 1) - lo
        return bilinear(mips[lo], u, v) * (1 - f) + bilinear(mips[hi], u, v) * f

    g = (np.arange(320) + 0.5) / 320
    uu, vv = np.meshgrid(g, g)
    out = {}
    for cells in (1, 2, 3):
        if cells == 2:
            u = np.concatenate([(r[0] + uu * r[2]).ravel() for r in ROSETTES])
            v = np.concatenate([(r[1] + vv * r[3]).ravel() for r in ROSETTES])
        else:
            u, v = uu.ravel(), vv.ravel()
        cap = max(0.0, float(np.log2(size / cells)) - 2.0)
        full = np.sort(read(0.0, u, v))
        rows = {}
        far = [np.sort(read(max(0.0, cap + d), u, v)) for d in AT]
        for c in cuts:
            cover = 1.0 - np.searchsorted(full, c, side='left') / full.size
            row = []
            for s in far:
                i = min(s.size - 1, int(round((1.0 - cover) * s.size)))
                row.append(round(float(np.clip(s[i], 0.02, 0.95)), 3))
            rows['%.2f' % c] = row
        out[str(cells)] = rows
    return {'px': size, 'cells': out}


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--check', action='store_true')
    ap.add_argument('--print', action='store_true', dest='say')
    a = ap.parse_args()
    old = {}
    if os.path.exists(TABLE):
        with open(TABLE, encoding='utf-8') as f:
            old = json.load(f).get('pictures', {})
    bad, new = [], {}
    for pic in named():
        sha, here = sha_of(file_of(pic))
        if a.check:
            if pic not in old:
                bad.append('%s has no cuts' % pic)
            elif sha and old[pic]['sha256'] != sha:
                bad.append('%s is not the picture its cuts were measured on' % pic)
            continue
        if not here:
            if pic in old:
                new[pic] = old[pic]
            print('%s is not here (%s): %s' % (pic, 'an LFS pointer' if sha else 'no file', 'its old line kept' if pic in old else 'left out'))
            continue
        if pic in old and old[pic]['sha256'] == sha and sorted(old[pic]['cells']['3']) == sorted('%.2f' % c for c in CUTS.get(pic, [0.4])):
            new[pic] = old[pic]
        else:
            new[pic] = {'sha256': sha, **measure(file_of(pic), CUTS.get(pic, [0.4]))}
        if a.say:
            print('%-46s %s' % (pic, new[pic]['cells']['3']))
    if a.check:
        for b in bad:
            print('FAIL ' + b)
        print('lplant_leaf_cuts: %s' % ('%d wrong' % len(bad) if bad else 'the table is the pictures\' (%d)' % len(old)))
        return 1 if bad else 0
    lines = ['  %s: %s' % (json.dumps(k), json.dumps(new[k], separators=(', ', ': '))) for k in sorted(new)]
    text = ('{\n "about": "godot/tools/lplant_leaf_cuts.py writes this: the height a leaf picture\'s alpha is cut at in its smaller sizes (3.4, 2.4 and 1.4 '
            'levels finer than the shader\'s cap, and the cap), by cells across the sheet and by the preset\'s own cut, so a crown keeps its leaf from afar",\n'
            ' "pictures": {\n' + ',\n'.join(lines) + '\n }\n}\n')
    tmp = TABLE + '.tmp'
    with open(tmp, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text)
    os.replace(tmp, TABLE)
    print('%s: %d pictures' % (os.path.relpath(TABLE, ROOT).replace(os.sep, '/'), len(new)))
    return 0


if __name__ == '__main__':
    sys.exit(main())
