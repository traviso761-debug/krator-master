#!/usr/bin/env python3
"""Qiblai's eight grand chapels and the History Monks' two houses (extra/88we) for Godot (kits/qiblai/PLAN-GRAND-CHAPELS.md
sections 10 and 11; godot/grand_chapels.tscn).

    python3 kits/xanadu/tools/godot_chapels.py            # write godot/data/qiblai/chapels/chapels.json
    python3 kits/xanadu/tools/godot_chapels.py --packs    # and export the two packs the scene loads
    python3 kits/xanadu/tools/godot_chapels.py --check    # exit 1 when chapels.json is behind the records

chapels.json is plain records, one a chapel, from the kit's own data ([G data]: extra/88v XORDER, 88w XTEMPLE, 88wb the hall's
layout, 88wc the eight, 88wd the lights, 88wab the Library's books):

    {"hallFloor": 0.3, "keys": [catalog keys the halls take], "chapels": [{
        key (an Order's key, or a house's: 'library', 'gjar'), slot (its place in the row), order, spoke, colour, name, monks,
        venerates, wall, band, electric,
        chapel: {key 'xa_temple_grand' | 'xa_order_house', v, lot {w, d}, top, door [x, y, z]},
        hall:   {key 'xa_temple_grand_hall' | 'xa_order_house_hall', v, walks [[x0, x1, y, z0, z1]], stairs [[x0, x1, z0, z1, y1]], nave, sanctum, portal, door, seats, show, cols: [[x, z, r, h]],
                 pieces: [{key, x, y, z, ry, layer}],       y from the hall's floor, the catalog's own mounting height
                 shelves: [{id, room, book, title, ref, read [x, z], at [x, z]}]},
        lights: {hall: [...], flames: [[x, y, z, s]], outside: [...]}}]}      XTEMPLE.lights, unchanged

A piece's height is the catalog's (KratorFurniture.furnAnchorY: a banner hung from its rod, a chandelier from the ceiling), so
the catalog runs here in node, with three.js, in a bare context. The packs (--packs):

    tools/kit_pack.py --export-glb xanadu-temples --only xa_temple_grand,xa_temple_grand_hall,xa_order_house,xa_order_house_hall --variants 8
    tools/vehicles_pack.py --export-glb catalog-props --only <keys>

both into godot/data/qiblai/chapels (kits/, props/)."""
import argparse
import json
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
OUT = os.path.join(ROOT, 'godot', 'data', 'qiblai', 'chapels')
sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
sys.path.insert(0, os.path.join(ROOT, 'tools'))

RUNNER = r'''
const fs = require('fs'), vm = require('vm'), path = require('path');
const [ROOT, threePath, furnPath] = process.argv.slice(2);
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js')); global.KRAND = globalThis.KRAND;
const X = require(path.join(ROOT, 'kits', 'xanadu', 'extra', '88wd-xt-temple-lights.js'));
require(path.join(ROOT, 'kits', 'xanadu', 'extra', '88wc-xt-grand.js'));
const XO = require(path.join(ROOT, 'kits', 'xanadu', 'extra', '88v-xt-orders.js'));
const XH = require(path.join(ROOT, 'kits', 'xanadu', 'extra', '88we-xt-order-houses.js'));
/* the catalog, for each piece's mounting height */
const ctx = { console, Math, JSON, Object, Array, Number, String, Map, Set, WeakMap, Symbol, Promise, Date, RegExp, Error, parseInt, parseFloat, isNaN, isFinite,
  ArrayBuffer, DataView, Float32Array, Float64Array, Uint8Array, Uint8ClampedArray, Uint16Array, Uint32Array, Int8Array, Int16Array, Int32Array };
ctx.window = ctx; ctx.globalThis = ctx; ctx.self = ctx; ctx.navigator = { userAgent: 'node' };
ctx.document = { createElement() { return { getContext() { return null; }, style: {} }; } };
vm.createContext(ctx);
vm.runInContext(fs.readFileSync(threePath, 'utf8'), ctx);
vm.runInContext(fs.readFileSync(furnPath, 'utf8') + '\n;this._KF = KratorFurniture;', ctx);
const KF = ctx._KF, R = v => Math.round(v * 1000) / 1000, keys = {}, missing = {};
/* one building: a grand chapel of Qiblai (88wc) or a house of the Order (88we), by what builds its record and which pack pieces draw it */
const one = (O, T, e) => {
  const H = X.hall(T), L = X.lights(T, H), F = T.frame, Hh = X.heights(T);
  const faults = X.validate(T).concat(X.lightFaults(T, L, H));
  if (faults.length) throw new Error(T.id + ': ' + faults.slice(0, 3).join('; '));
  const pieces = [];
  for (const i of H.items) if (i.kind === 'piece') {
    const A = KF.FURN_BY_KEY[i.key]; if (!A) { missing[i.key] = 1; continue; }
    const B = i.room === 'sanctum' ? H.sanctum : H.nave, v = i.spoke == null ? 0 : i.spoke;
    keys[i.key] = 1;
    pieces.push({ key: i.key, x: i.x, y: R(KF.furnAnchorY(A, v, { floorY: i.y == null ? 0 : i.y, ceilingY: B.h })), z: i.z, ry: i.ry, layer: i.layer });
  }
  const shelves = (H.shelves || []).map(s => ({ id: s.id, room: s.room, book: s.book, title: s.title, ref: s.ref, read: [s.read.x, s.read.z], y: s.read.y == null ? 0 : s.read.y,
    at: [R(s.face * ((s.room === 'sanctum' ? H.sanctum : H.nave).x1 - .2)), R((s.z0 + s.z1) / 2)] }));
  /* a library's gallery: the walks (the door gallery with them) and the flights up, for a host's colliders */
  const walks = [], stairs = [], N = H.nave, sw = H.items.filter(i => i.kind === 'stackwalk');
  for (const i of sw) walks.push([R(i.face > 0 ? N.x1 - i.w : N.x0), R(i.face > 0 ? N.x1 : N.x0 + i.w), i.y, i.z0, i.z1]);
  if (sw.length) for (const g of H.items.filter(i => i.kind === 'gallery')) walks.push([R(-g.w / 2), R(g.w / 2), g.y, R(g.z - g.d / 2), R(g.z + g.d / 2)]);
  for (const i of H.items) if (i.kind === 'stackstair') stairs.push([R(i.face > 0 ? N.x1 - i.w : N.x0), R(i.face > 0 ? N.x1 : N.x0 + i.w), i.z0, i.z1, i.y1]);
  const V = X.venerated(T);
  return { key: e.key, order: O.key, slot: e.slot, spoke: O.spoke, colour: O.colour, name: e.name, monks: O.order, venerates: V ? V.name : null, wall: O.wall, band: O.band, electric: L.electric,
    chapel: { key: e.chapel, v: e.v, lot: T.lot, top: R(Hh.crownTip), door: [0, R(F.plinth + (F.entryY == null ? 0 : F.entryY)), R(F.entry == null ? F.front : F.entry)] },
    hall: { key: e.hall, v: e.v, walks, stairs, nave: H.nave, sanctum: H.sanctum, portal: H.portal, door: H.door, seats: H.seats, show: H.show, cols: H.cols.map(c => [c.x, c.z, c.r, c.h]), pieces, shelves },
    lights: { hall: L.hall, flames: L.flames, outside: L.outside, sums: L.sums } };
};
const chapels = XO.list.map(O => one(O, X.grand(O.key), { key: O.key, slot: O.spoke, name: O.grand, chapel: 'xa_temple_grand', hall: 'xa_temple_grand_hall', v: O.spoke }))
  .concat(Object.keys(XH).map((k, n) => one(XO.get('saffron'), X.orderHouse(k), { key: k, slot: XO.list.length + n, name: XH[k].name, chapel: 'xa_order_house', hall: 'xa_order_house_hall', v: n })));
process.stdout.write(JSON.stringify({ format: 'krator-grand-chapels', version: 1, hallFloor: X.HALL_FLOOR, keys: Object.keys(keys).sort(), missing: Object.keys(missing).sort(), chapels }));
'''


def records():
    import furniture_bundle
    import kit_pack
    with tempfile.TemporaryDirectory() as td:
        fp, rp = os.path.join(td, 'furniture.js'), os.path.join(td, 'runner.js')
        with open(fp, 'w', encoding='utf-8', newline='\n') as fh:
            fh.write(furniture_bundle.bundle(['xanadu', 'qiblai']))
        with open(rp, 'w', encoding='utf-8', newline='\n') as fh:
            fh.write(RUNNER)
        res = subprocess.run([kit_pack.find_node(), rp, ROOT, kit_pack.find_three(), fp], capture_output=True, text=True, encoding='utf-8')
    if res.returncode != 0:
        raise SystemExit('godot_chapels: the records failed:\n' + (res.stderr or res.stdout)[-3000:])
    doc = json.loads(res.stdout)
    if doc['missing']:
        raise SystemExit('godot_chapels: the catalog lacks ' + ', '.join(doc['missing']))
    del doc['missing']
    return doc


def text(doc):
    return json.dumps(doc, separators=(',', ':'), ensure_ascii=False, allow_nan=False) + '\n'


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--out', default=OUT)
    ap.add_argument('--packs', action='store_true', help='also export the kit pack and the props pack')
    ap.add_argument('--check', action='store_true', help='compare with the file on disk and write nothing')
    a = ap.parse_args()
    doc = records()
    path = os.path.join(a.out, 'chapels.json')
    if a.check:
        have = open(path, encoding='utf-8').read() if os.path.isfile(path) else ''
        if have != text(doc):
            print('godot_chapels: %s is behind the records: run python3 kits/xanadu/tools/godot_chapels.py' % os.path.relpath(path, ROOT).replace(os.sep, '/'))
            return 1
        print('godot_chapels: chapels.json is current (%d chapels)' % len(doc['chapels']))
        return 0
    os.makedirs(a.out, exist_ok=True)
    with open(path, 'w', encoding='utf-8', newline='\n') as fh:
        fh.write(text(doc))
    n = sum(len(c['lights']['hall']) + len(c['lights']['outside']) for c in doc['chapels'])
    print('wrote %s: %d chapels, %d pieces of %d catalog keys, %d lights, %d flames' % (
        os.path.relpath(path, ROOT).replace(os.sep, '/'), len(doc['chapels']), sum(len(c['hall']['pieces']) for c in doc['chapels']),
        len(doc['keys']), n, sum(len(c['lights']['flames']) for c in doc['chapels'])))
    if a.packs:
        py = sys.executable
        subprocess.check_call([py, os.path.join(ROOT, 'tools', 'kit_pack.py'), '--export-glb', 'xanadu-temples', '--only', 'xa_temple_grand,xa_temple_grand_hall,xa_order_house,xa_order_house_hall',
                               '--variants', '8', '--out', os.path.join(a.out, 'kits')], cwd=ROOT)
        subprocess.check_call([py, os.path.join(ROOT, 'tools', 'vehicles_pack.py'), '--export-glb', 'catalog-props', '--only', ','.join(doc['keys']),
                               '--out', os.path.join(a.out, 'props')], cwd=ROOT)
    return 0


if __name__ == '__main__':
    sys.exit(main())
