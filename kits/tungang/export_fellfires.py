#!/usr/bin/env python3
"""The bands' fell-fires and sub-camps for Godot (kits/tungang/PLAN-FELLBANDS.md, FB6).

    python3 kits/tungang/export_fellfires.py [dist/tungang.html] [--out godot/data/fellgangs/fellfires.json]

Opens the built Tungang sheet, reads window._ffExport() (opt/91f-ff-sheet.js): every fell-fire and sub-camp as it is drawn there,
its lots (the kit's key, the drawn variant, the floor's x y z, ry) and its ground on a 2.5 m grid, and writes it as JSON. Godot's
res://fell_fires.tscn draws the same camps from the Tungang pack (tools/kit_pack.py --export-glb tungang). Deterministic: the page
is, and the JSON is written with sorted keys.
"""
import argparse, asyncio, json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
import harness  # noqa: E402


async def run(a):
    async with harness.verify_page(a.html, here=HERE, query='?t=4', settle_ms=0) as V:
        pg = V.page
        if not V.ready:
            raise SystemExit('the sheet never got ready')
        data = await pg.evaluate("window._ffExport?window._ffExport():null")
    if not data or not data.get('camps'):
        raise SystemExit('the page has no fell-fires to export (opt/91f-ff-sheet.js)')
    os.makedirs(os.path.dirname(a.out), exist_ok=True)
    with open(a.out, 'w', encoding='utf-8', newline='\n') as fh:
        json.dump(data, fh, sort_keys=True, separators=(',', ':'))
        fh.write('\n')
    n = sum(len(c['lots']) for c in data['camps'])
    print('wrote %s: %d camps, %d lots, keys %s' % (os.path.relpath(a.out, ROOT).replace(os.sep, '/'), len(data['camps']), n,
          ', '.join(sorted({l['key'] for c in data['camps'] for l in c['lots']}))))


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('html', nargs='?', default=os.path.join(HERE, 'dist', 'tungang.html'))
    ap.add_argument('--out', default=os.path.join(ROOT, 'godot', 'data', 'fellgangs', 'fellfires.json'))
    a = ap.parse_args()
    asyncio.run(run(a))


if __name__ == '__main__':
    main()
