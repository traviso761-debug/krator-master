#!/usr/bin/env python3
"""tools/pack/sheet.py: contact sheets of a pack's base colour images, for the scrub review.

  python tools/pack/sheet.py <pack folder> --out <folder> [--cell 190] [--cols 8] [--rows 8]

One cell a prop (its first material's base colour image, read out of the GLB), its id under it, in the manifest's
order. It is the texture a reviewer reads for a stamped glyph or sigil, not a render of the prop. Needs Pillow.
"""
import argparse
import io
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import glb  # noqa: E402


def main():
    from PIL import Image, ImageDraw
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('pack')
    ap.add_argument('--out', required=True)
    ap.add_argument('--cell', type=int, default=190)
    ap.add_argument('--cols', type=int, default=8)
    ap.add_argument('--rows', type=int, default=8)
    ap.add_argument('--all-materials', action='store_true', help='a cell for every material, not the first only')
    a = ap.parse_args()
    with open(os.path.join(a.pack, 'manifest.json'), encoding='utf-8') as f:
        man = json.load(f)
    cells = []
    for pc in man['pieces']:
        js, binc = glb.load(os.path.join(a.pack, pc['file']))
        mats = js.get('materials', [])
        for mi, m in enumerate(mats if a.all_materials else mats[:1]):
            t = m.get('pbrMetallicRoughness', {}).get('baseColorTexture')
            if not t:
                continue
            data = glb.image_bytes(js, binc, js['textures'][t['index']]['source'])
            label = pc['id'] if not a.all_materials else m['name']
            cells.append((label, data))
    os.makedirs(a.out, exist_ok=True)
    per = a.cols * a.rows
    c = a.cell
    n = 0
    for start in range(0, len(cells), per):
        page = cells[start:start + per]
        rows = (len(page) + a.cols - 1) // a.cols
        sheet = Image.new('RGB', (a.cols * c, rows * (c + 14)), (28, 28, 28))
        draw = ImageDraw.Draw(sheet)
        for i, (label, data) in enumerate(page):
            im = Image.open(io.BytesIO(data)).convert('RGB')
            im.thumbnail((c - 2, c - 2))
            x, y = (i % a.cols) * c, (i // a.cols) * (c + 14)
            sheet.paste(im, (x + 1, y + 1))
            draw.text((x + 3, y + c + 1), label[:30], fill=(235, 235, 235))
        n += 1
        sheet.save(os.path.join(a.out, 'albedo-%02d.jpg' % n), quality=88)
    print('sheet.py: %d cells on %d sheets in %s' % (len(cells), n, a.out))
    return 0


if __name__ == '__main__':
    sys.exit(main())
