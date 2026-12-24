#!/usr/bin/env python3
"""tools/pack/preview.py: pictures of a pack's GLBs without a GPU, to review what an export wrote.

  python tools/pack/preview.py <pack folder> --out <folder> [--only <regex>] [--cell 420] [--per 6]

A small software renderer on Pillow: each piece from the side, from above and from a front quarter, its triangles
painted far to near, each in its base-colour texture's colour at the triangle's middle, shaded by its facing. A skinned
mesh is drawn in its bind pose. Drawn over each piece, from the pack's manifest: its sockets (a cross and the name) and
its load beds (the box goods may fill). It judges shape, proportion, what a part is and where a bed sits; it does not
judge texture detail (tools/pack/sheet.py shows the images) or anything an engine does on import.
"""
import argparse
import io
import json
import math
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import glb  # noqa: E402

try:
    from PIL import Image, ImageDraw
except ImportError:
    Image = None

LIGHT = (0.35, 0.80, 0.48)
VIEWS = ('side', 'top', 'quarter')
BG = (236, 233, 226)


def _texture(js, binc, mat, cache):
    """(pixels, w, h) of a material's base-colour image, small; None when it has none."""
    pbr = mat.get('pbrMetallicRoughness', {})
    t = pbr.get('baseColorTexture')
    if t is None:
        return None
    src = js['textures'][t['index']].get('source')
    if src is None:
        return None
    if src not in cache:
        try:
            im = Image.open(io.BytesIO(glb.image_bytes(js, binc, src))).convert('RGB')
            im.thumbnail((256, 256))
            cache[src] = (im.load(), im.size[0], im.size[1])
        except Exception:
            cache[src] = None
    return cache[src]


def triangles(js, binc):
    """Every drawn triangle in the scene's space: (p0, p1, p2, (r, g, b))."""
    out = []
    nodes = js['nodes']
    wm = glb.world_matrices(js)
    cache = {}
    for i in glb.reached_nodes(js):
        n = nodes[i]
        if 'mesh' not in n:
            continue
        m = wm[i] if 'skin' not in n else None
        for p in js['meshes'][n['mesh']]['primitives']:
            pos = glb.read_accessor(js, binc, p['attributes']['POSITION'])
            uv = glb.read_accessor(js, binc, p['attributes']['TEXCOORD_0']) if 'TEXCOORD_0' in p['attributes'] else None
            idx = glb.read_accessor(js, binc, p['indices']) if 'indices' in p else list(range(len(pos) // 3))
            mat = js['materials'][p['material']] if 'material' in p else {}
            fac = mat.get('pbrMetallicRoughness', {}).get('baseColorFactor', [1, 1, 1, 1])
            tex = _texture(js, binc, mat, cache)
            vc = None
            if 'COLOR_0' in p['attributes']:
                acc = js['accessors'][p['attributes']['COLOR_0']]
                top = {5126: 1.0, 5121: 255.0, 5123: 65535.0}.get(acc['componentType'], 1.0)
                step = 4 if acc['type'] == 'VEC4' else 3
                raw = glb.read_accessor(js, binc, p['attributes']['COLOR_0'])
                # glTF vertex colours are linear: to sRGB for the picture
                vc = [tuple(255.0 * ((raw[k + d] / top) ** (1 / 2.2)) for d in range(3)) for k in range(0, len(raw), step)]
            if m is not None:
                pts = []
                for k in range(0, len(pos), 3):
                    x, y, z = pos[k], pos[k + 1], pos[k + 2]
                    pts.append((m[0] * x + m[1] * y + m[2] * z + m[3], m[4] * x + m[5] * y + m[6] * z + m[7],
                                m[8] * x + m[9] * y + m[10] * z + m[11]))
            else:
                pts = [(pos[k], pos[k + 1], pos[k + 2]) for k in range(0, len(pos), 3)]
            for t in range(0, len(idx) - 2, 3):
                a, b, c = idx[t], idx[t + 1], idx[t + 2]
                col = (200, 200, 200)
                if tex is not None and uv is not None:
                    u = (uv[a * 2] + uv[b * 2] + uv[c * 2]) / 3.0
                    v = (uv[a * 2 + 1] + uv[b * 2 + 1] + uv[c * 2 + 1]) / 3.0
                    px, w, h = tex
                    col = px[int((u % 1.0) * (w - 1)), int((v % 1.0) * (h - 1))]
                    if vc is not None:
                        # glTF: the image times the vertex colour (both in sRGB here, near enough for a preview)
                        col = tuple(col[d] * (vc[a][d] + vc[b][d] + vc[c][d]) / (3.0 * 255.0) for d in range(3))
                elif vc is not None:
                    col = tuple((vc[a][d] + vc[b][d] + vc[c][d]) / 3.0 for d in range(3))
                col = (col[0] * fac[0], col[1] * fac[1], col[2] * fac[2])
                out.append((pts[a], pts[b], pts[c], col))
    return out


def _project(view):
    if view == 'side':      # seen from +X: the front (+Z) to the right
        return lambda p: (p[2], p[1], p[0])
    if view == 'top':       # seen from above: the front (+Z) up
        return lambda p: (p[0], p[2], p[1])
    cy, sy = math.cos(math.radians(-38)), math.sin(math.radians(-38))
    cp, sp = math.cos(math.radians(24)), math.sin(math.radians(24))

    def quarter(p):
        x = cy * p[0] + sy * p[2]
        z = -sy * p[0] + cy * p[2]
        return (x, cp * p[1] - sp * z, sp * p[1] + cp * z)
    return quarter


def render(tris, view, size, marks=(), boxes=(), ss=2):
    """One view as an image. marks: (name, (x, y, z)); boxes: (lo, hi) corners in the scene's space."""
    proj = _project(view)
    pts2 = []
    for a, b, c, _ in tris:
        pts2 += [proj(a), proj(b), proj(c)]
    for lo, hi in boxes:
        pts2 += [proj(lo), proj(hi)]
    if not pts2:
        return Image.new('RGB', (size, size), BG)
    xs = [p[0] for p in pts2]
    ys = [p[1] for p in pts2]
    x0, x1, y0, y1 = min(xs), max(xs), min(ys), max(ys)
    span = max(x1 - x0, y1 - y0, 1e-6) * 1.12
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    w = size * ss
    scale = w / span

    def to_px(p):
        return (w / 2 + (p[0] - cx) * scale, w / 2 - (p[1] - cy) * scale)

    im = Image.new('RGB', (w, w), BG)
    dr = ImageDraw.Draw(im)
    order = []
    for k, (a, b, c, col) in enumerate(tris):
        pa, pb, pc = pts2[k * 3], pts2[k * 3 + 1], pts2[k * 3 + 2]
        ux, uy, uz = b[0] - a[0], b[1] - a[1], b[2] - a[2]
        vx, vy, vz = c[0] - a[0], c[1] - a[1], c[2] - a[2]
        nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
        ln = math.sqrt(nx * nx + ny * ny + nz * nz)
        if ln < 1e-12:
            continue
        d = abs(nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]) / ln
        sh = 0.42 + 0.58 * d
        order.append(((pa[2] + pb[2] + pc[2]) / 3.0, pa, pb, pc,
                      (int(min(255, col[0] * sh)), int(min(255, col[1] * sh)), int(min(255, col[2] * sh)))))
    order.sort(key=lambda o: o[0])
    for _, pa, pb, pc, col in order:
        dr.polygon([to_px(pa), to_px(pb), to_px(pc)], fill=col)
    for lo, hi in boxes:
        cs = [(x, y, z) for x in (lo[0], hi[0]) for y in (lo[1], hi[1]) for z in (lo[2], hi[2])]
        for a in range(8):
            for b in range(a + 1, 8):
                if sum(1 for k in range(3) if cs[a][k] != cs[b][k]) == 1:
                    dr.line([to_px(proj(cs[a])), to_px(proj(cs[b]))], fill=(214, 40, 40), width=2 * ss)
    im = im.resize((size, size), Image.LANCZOS)
    dr = ImageDraw.Draw(im)
    for name, p in marks:
        x, y = to_px(proj(p))
        x, y = x / ss, y / ss
        dr.line([(x - 5, y), (x + 5, y)], fill=(20, 60, 200), width=2)
        dr.line([(x, y - 5), (x, y + 5)], fill=(20, 60, 200), width=2)
        dr.text((x + 6, y - 5), name.replace('Socket_', ''), fill=(20, 40, 160))
    return im


def overlays(piece):
    marks = [(s['name'], s['position']) for s in piece.get('sockets', [])]
    boxes = []
    for b in (piece.get('load') or {}).get('beds', []):
        p = b['position']
        boxes.append(([p[0] - b['size'][0] / 2, p[1], p[2] - b['size'][1] / 2],
                      [p[0] + b['size'][0] / 2, p[1] + b['depth'], p[2] + b['size'][1] / 2]))
    return marks, boxes


def loaded(carrier, good, gtris):
    """The triangles of `good` laid on the carrier's beds by the loading rule (loads.py): (triangles, units, kg)."""
    import loads
    f = loads.fit(carrier, good)
    out = []
    for b, fb in zip(carrier['load']['beds'], f['beds']):
        lay = loads.layout(b['size'], b['depth'], good['size'])
        for u in range(fb['laid']):
            o = loads.place(lay, u)
            dx, dy, dz = b['position'][0] + o[0], b['position'][1] + o[1], b['position'][2] + o[2]
            for a, bb, c, col in gtris:
                if lay['turned']:
                    a, bb, c = (a[2], a[1], -a[0]), (bb[2], bb[1], -bb[0]), (c[2], c[1], -c[0])
                out.append(((a[0] + dx, a[1] + dy, a[2] + dz), (bb[0] + dx, bb[1] + dy, bb[2] + dz),
                            (c[0] + dx, c[1] + dy, c[2] + dz), col))
    return out, f['units'], f['kg']


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('pack')
    ap.add_argument('--out', required=True)
    ap.add_argument('--only')
    ap.add_argument('--load', help='<cargo pack folder>=<prop id>[,<prop id>...]: each carrier drawn once a prop, '
                                   'loaded with it by the loading rule')
    ap.add_argument('--cell', type=int, default=380)
    ap.add_argument('--per', type=int, default=6, help='pieces a sheet')
    ap.add_argument('--views', default=','.join(VIEWS), help='of side, top, quarter')
    ap.add_argument('--cols', type=int, default=1, help='pieces side by side')
    a = ap.parse_args()
    views = [v for v in a.views.split(',') if v in VIEWS]
    if Image is None:
        print('preview.py: Pillow is needed')
        return 2
    with open(os.path.join(a.pack, 'manifest.json'), encoding='utf-8') as fh:
        man = json.load(fh)
    pieces = []
    for pc in man['pieces']:
        pieces.append(pc)
        pieces += pc.get('variants', [])
    if a.only:
        pieces = [p for p in pieces if re.search(a.only, p['id'])]
    os.makedirs(a.out, exist_ok=True)
    cell = a.cell
    if a.load:
        cfolder, ids = a.load.split('=', 1)
        with open(os.path.join(cfolder, 'manifest.json'), encoding='utf-8') as fh:
            goods = {p['id']: p for p in json.load(fh)['pieces']}
        gtris = {}
        for gid in ids.split(','):
            js, binc = glb.load(os.path.join(cfolder, goods[gid]['file']))
            gtris[gid] = triangles(js, binc)
        carriers = [p for p in pieces if p.get('load')]
        wide = cell * len(gtris)
        sheet = Image.new('RGB', (wide, (cell + 18) * len(carriers)), BG)
        dr = ImageDraw.Draw(sheet)
        for r, pc in enumerate(carriers):
            js, binc = glb.load(os.path.join(a.pack, pc['file']))
            tris = triangles(js, binc)
            for c, gid in enumerate(gtris):
                extra, units, kg = loaded(pc, goods[gid], gtris[gid])
                sheet.paste(render(tris + extra, views[0], cell, (), overlays(pc)[1]), (c * cell, r * (cell + 18) + 18))
                dr.text((c * cell + 6, r * (cell + 18) + 3), '%s + %d %s, %g kg' % (pc['id'], units, gid, kg), fill=(20, 20, 20))
        name = os.path.join(a.out, 'loaded.jpg')
        sheet.save(name, quality=88)
        print(name)
        return 0
    for s in range(0, len(pieces), a.per):
        chunk = pieces[s:s + a.per]
        wide = cell * len(views)
        rows_n = (len(chunk) + a.cols - 1) // a.cols
        sheet = Image.new('RGB', (wide * a.cols, (cell + 18) * rows_n), BG)
        dr = ImageDraw.Draw(sheet)
        for k, pc in enumerate(chunk):
            r, col = k // a.cols, k % a.cols
            js, binc = glb.load(os.path.join(a.pack, pc['file']))
            tris = triangles(js, binc)
            marks, boxes = overlays(pc)
            for c, view in enumerate(views):
                sheet.paste(render(tris, view, cell, marks, boxes), (col * wide + c * cell, r * (cell + 18) + 18))
            sz = pc.get('size', [0, 0, 0])
            dr.text((col * wide + 6, r * (cell + 18) + 3), '%s   %.2f x %.2f x %.2f m   %d tris' % (
                pc['id'], sz[0], sz[1], sz[2], pc.get('tris', 0)), fill=(20, 20, 20))
        name = os.path.join(a.out, 'preview-%02d.jpg' % (s // a.per + 1))
        sheet.save(name, quality=88)
        print(name)
    return 0


if __name__ == '__main__':
    sys.exit(main())
