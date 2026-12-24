#!/usr/bin/env python3
"""The guild halls and mercenary halls for Godot (core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md step H5; godot/guild_halls.tscn).

    python3 core/hall/tools/godot_halls.py            # write godot/data/halls/menu.json and halls.json
    python3 core/hall/tools/godot_halls.py --packs    # and export the three kit packs and the props pack the scene loads
    python3 core/hall/tools/godot_halls.py --check    # exit 1 when menu.json or halls.json is behind the records

A hall stands in Godot as it stands on its kit's halls page: its body solid (the kit's drawer, o.cut absent) and beside it the
same hall cut at a storey (o.cut 'ground' | 'upper': that storey's rooms opened, walls a metre high, every counted thing the
drawer stands in for drawn in them). The catalog pieces the layout names, the lamps, the forges' hearths and the gate's
lanterns are not in the kit packs: they are records here, placed and lit by the scene (KratorTempleLights: core/hall's lights
are in the temples' light shape, so one rig lights a temple and a hall).

HALLS below is the set: thirteen halls of the three kits that have a spec (Xanadu XHALL, the Iziz Vernacular IZHALL with the
Watch and the Reliquary fitted into their Ancient shells, the Iron Republic RHALL), every rank and every frame among them.
Each hall's seed is the page's (KMODHOUSE.seedFor(kit's base, v, 0)), so a record here is the record its page draws.

menu.json is tools/kit_pack.py's menu shape ({options: {<def key>: [{tag, kind, ..., cut, seed, v, n: 1}]}}): each entry one
proto '<key>~<tag>#0' in its kit's pack (the packs 'xanadu-halls', 'iziz-halls', 'republic-halls', menu_only).
halls.json, [G data], plain records:

    {format, version, keys: [catalog keys the cuts take], kits: [{id, name}], halls: [{
        id (the hall record's), kit (its pack), key (its def), name, label, owner, rank, frame, members, sleepers,
        bounds [x0, x1, z0, z1] (the frame's ranges, rooms and court, in the def's frame: x east, z south, the gate on +z), plinth,
        ranges: [{id, x0, x1, z0, z1, h, h0}] (a range's top and its first floor over the ground: the colliders), gate {x0, x1, z, h} (its way through),
        rooms: [{id, name, level, x0, x1, z0, z1, y, h}],
        views: [{cut (null: the body, 'ground' | 'upper'), proto '<key>~<tag>', level (the storey opened, or null),
                 pieces: [{key, x, y, z, ry, room}]      y the catalog's own mounting height (KratorFurniture.furnAnchorY)
                 lights: {hall: [...], flames: [[x, y, z, s]], outside: [...]}}]}]}   KHALL.lights, the opened storey's

The body's view carries the gate's lanterns (outside) and no room's lamp (its rooms are closed); a cut carries its storey's
lamps and hearths and the catalog pieces in its rooms. Run with --packs after a change to core/hall, a kit's hall record,
dress or drawer, or the catalog pieces a spec names; --check says when the records moved."""
import argparse
import json
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
OUT = os.path.join(ROOT, 'godot', 'data', 'halls')
sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
sys.path.insert(0, os.path.join(ROOT, 'tools'))

# the kits: pack id, the spec's file, the seed base its defs draw with (88zc, 87hs: KMODHOUSE.seedFor(base, v, 0)), the catalog
KITS = [
    {'id': 'xanadu-halls', 'name': 'Xanadu', 'spec': 'kits/xanadu/extra/88za-xh-hall-record.js', 'seed': 36301, 'catalog': 'xanadu'},
    {'id': 'iziz-halls', 'name': 'the Iziz Vernacular', 'spec': 'kits/iziz-vernacular/extra/87hr-iz-hall-record.js', 'seed': 37301, 'catalog': 'iziz'},
    {'id': 'republic-halls', 'name': 'the Iron Republic', 'spec': 'kits/highlands/extra/87hr-rep-hall-record.js', 'seed': 38301, 'catalog': 'republican'},
]


def _g(kit, key, label, cuts, v=1, **o):
    return {'kit': kit, 'key': key, 'label': label, 'cuts': cuts, 'v': v, 'o': o}


B3 = [None, 'ground', 'upper']
B2 = [None, 'ground']
# the set: as each kit's halls page has them (targets/halls/89z-rows.js), a guild at each rank, a company, a bourse, the reuse halls
HALLS = [
    _g('xanadu-halls', 'xa_hall_great', 'the Goldsmiths\' great hall', B3, kind='guild', trade='goldsmiths', rank='great'),
    _g('xanadu-halls', 'xa_hall_town', 'the Alchemists\' hall', B3, kind='guild', trade='alchemists', rank='hall'),
    _g('xanadu-halls', 'xa_hall_lodge', 'the Masons\' lodge', B2, kind='guild', trade='masons', rank='lodge'),
    _g('xanadu-halls', 'xa_hall_company', 'the rifle-banners\' company hall', B3, kind='company', tradition='MC-03', rank='hall'),
    _g('xanadu-halls', 'xa_hall_bourse', 'the Two Horns muster court', B3, v=0, kind='bourse', bourse='two-horns-courts'),
    _g('iziz-halls', 'vern_hall_town', 'the Forgemasters\' hall', B3, kind='guild', trade='forgemasters', rank='hall'),
    _g('iziz-halls', 'vern_hall_great', 'the Farmers\' great hall', B2, kind='guild', trade='farmers', rank='great'),
    _g('iziz-halls', 'vern_hall_watch', 'the Watch (the police station)', B3, v=0, kind='bourse', bourse='iziz-watch'),
    _g('iziz-halls', 'vern_hall_reliquary', 'the Reliquary (the laboratory)', B3, kind='guild', trade='salvagers', rank='hall'),
    _g('republic-halls', 'hl_rep_hall_town', 'the Smiths\' hall', B3, kind='guild', trade='smiths', rank='hall'),
    _g('republic-halls', 'hl_rep_hall_great', 'the Alchemists\' great hall', B2, kind='guild', trade='alchemists', rank='great'),
    _g('republic-halls', 'hl_rep_hall_company', 'the Frikompani\'s hall', B3, kind='company', tradition='MC-01', rank='hall'),
    _g('republic-halls', 'hl_rep_hall_bourse', 'the Roketstad kontor', B3, v=0, kind='bourse', bourse='roketstad-kontor'),
]

RUNNER = r'''
const fs = require('fs'), vm = require('vm'), path = require('path');
const [ROOT, threePath, furnPath, argPath] = process.argv.slice(2);
const A = JSON.parse(fs.readFileSync(argPath, 'utf8'));
require(path.join(ROOT, 'core', 'hall', 'index.js'));
const SPEC = {}; for (const k of A.kits) SPEC[k.id] = require(path.join(ROOT, k.spec));
/* the catalog, for each piece's mounting height */
const ctx = { console, Math, JSON, Object, Array, Number, String, Map, Set, WeakMap, Symbol, Promise, Date, RegExp, Error, parseInt, parseFloat, isNaN, isFinite,
  ArrayBuffer, DataView, Float32Array, Float64Array, Uint8Array, Uint8ClampedArray, Uint16Array, Uint32Array, Int8Array, Int16Array, Int32Array };
ctx.window = ctx; ctx.globalThis = ctx; ctx.self = ctx; ctx.navigator = { userAgent: 'node' };
ctx.document = { createElement() { return { getContext() { return null; }, style: {} }; } };
vm.createContext(ctx);
vm.runInContext(fs.readFileSync(threePath, 'utf8'), ctx);
vm.runInContext(fs.readFileSync(furnPath, 'utf8') + '\n;this._KF = KratorFurniture;', ctx);
const KF = ctx._KF, R = v => Math.round(v * 1000) / 1000, keys = {}, missing = {}, menu = {}, halls = [], faults = [];
const seedBase = {}; for (const k of A.kits) seedBase[k.id] = k.seed;
for (const e of A.halls) {
  const S = SPEC[e.kit], seed = KMODHOUSE.seedFor(seedBase[e.kit], e.v, 0);
  const H = S.hall(Object.assign({}, e.o, { seed })), F = H.frame, L = S.layout(H), Li = S.lights(H, L);
  const f = S.validate(H).concat(S.layoutFaults(H, L), S.lightFaults(H, Li, L));
  if (f.length) faults.push(H.id + ': ' + f.slice(0, 3).join('; '));
  const room = {}; for (const q of F.rooms) room[q.id] = q;
  const nLv = Math.max.apply(null, F.rooms.map(q => q.level)) + 1;
  let b = [1e9, -1e9, 1e9, -1e9];
  const add = g => { if (g && g.x0 != null && g.z0 != null) { b = [Math.min(b[0], g.x0), Math.max(b[1], g.x1), Math.min(b[2], g.z0), Math.max(b[3], g.z1)]; } };
  F.ranges.forEach(add); F.rooms.forEach(add); add(F.court);
  if (F.gate) b[3] = Math.max(b[3], F.gate.z + 1);
  const views = [];
  for (const cut of e.cuts) {
    const tag = [e.o.kind, e.o.trade || e.o.tradition || e.o.bourse, e.o.rank, 'v' + e.v, cut || 'solid'].filter(x => x).join('+');
    const opt = Object.assign({ tag }, e.o, { v: e.v, seed, n: 1 }); if (cut) opt.cut = cut;
    (menu[e.key] = menu[e.key] || []).push(opt);
    const lv = cut === 'ground' ? 0 : cut === 'upper' ? Math.min(1, nLv - 1) : null;
    const pieces = [], hall = [], flames = [];
    if (lv != null) {
      for (const i of L.items) if (i.kind === 'piece' && i.level === lv) {
        const Ac = KF.FURN_BY_KEY[i.key]; if (!Ac) { missing[i.key] = 1; continue; }
        const q = room[i.room]; keys[i.key] = 1;
        pieces.push({ key: i.key, room: i.room, x: i.x, y: R(KF.furnAnchorY(Ac, 0, { floorY: i.y, ceilingY: i.y + q.h })), z: i.z, ry: i.ry });
      }
      for (const l of Li.hall) { const q = room[l.room]; if (q && q.level === lv) { hall.push(l); if (l.from === 'hanglamp') flames.push([l.x, R(l.y + .1), l.z, .07]); } }
    }
    views.push({ cut: cut || null, proto: e.key + '~' + tag, level: lv, pieces, lights: { hall, flames, outside: lv == null ? Li.outside : [] } });
  }
  const P = F.prog, c = P.counts || {};
  halls.push({ id: H.id, kit: e.kit, key: e.key, label: e.label, name: P.name || null, owner: P.trade || P.tradition || P.bourse || P.id, kind: P.kind, rank: P.rank || null,
    frame: F.kind, reuse: F.shell ? F.shell.key || F.shell.id : null, members: c.members == null ? null : c.members, sleepers: c.sleepers == null ? (c.beds == null ? null : c.beds) : c.sleepers,
    bounds: b.map(v => R(v)), plinth: F.heights.plinth,
    ranges: F.ranges.map(g => ({ id: g.id, x0: R(g.x0), x1: R(g.x1), z0: R(g.z0), z1: R(g.z1), h: R(F.heights.plinth + g.levels.reduce((s, v) => s + v, 0)), h0: R(F.heights.plinth + g.levels[0]) })),
    gate: F.gate ? { x0: R(F.gate.x0), x1: R(F.gate.x1), z: R(F.gate.z), h: R(F.gate.h) } : null, rooms: F.rooms.map(q => ({ id: q.id, name: q.name, level: q.level, x0: q.x0, x1: q.x1, z0: q.z0, z1: q.z1, y: q.y, h: q.h })), views });
}
process.stdout.write(JSON.stringify({ menu: { n: 1, options: menu },
  doc: { format: 'krator-guild-halls', version: 1, keys: Object.keys(keys).sort(), kits: A.kits.map(k => ({ id: k.id, name: k.name })), halls },
  missing: Object.keys(missing).sort(), faults }));
'''


def records():
    import furniture_bundle
    import kit_pack
    with tempfile.TemporaryDirectory() as td:
        fp, rp, ap = os.path.join(td, 'furniture.js'), os.path.join(td, 'runner.js'), os.path.join(td, 'args.json')
        with open(fp, 'w', encoding='utf-8', newline='\n') as fh:
            fh.write(furniture_bundle.bundle(sorted(set(k['catalog'] for k in KITS))))
        with open(rp, 'w', encoding='utf-8', newline='\n') as fh:
            fh.write(RUNNER)
        with open(ap, 'w', encoding='utf-8', newline='\n') as fh:
            json.dump({'kits': KITS, 'halls': HALLS}, fh)
        res = subprocess.run([kit_pack.find_node(), rp, ROOT, kit_pack.find_three(), fp, ap], capture_output=True, text=True, encoding='utf-8')
    if res.returncode != 0:
        raise SystemExit('godot_halls: the records failed:\n' + (res.stderr or res.stdout)[-3000:])
    out = json.loads(res.stdout)
    if out['faults']:
        raise SystemExit('godot_halls: a hall breaks its rules:\n  ' + '\n  '.join(out['faults']))
    if out['missing']:
        raise SystemExit('godot_halls: the catalog lacks ' + ', '.join(out['missing']))
    return out['menu'], out['doc']


def text(doc):
    return json.dumps(doc, separators=(',', ':'), ensure_ascii=False, allow_nan=False) + '\n'


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--out', default=OUT)
    ap.add_argument('--packs', action='store_true', help='also export the three kit packs and the props pack')
    ap.add_argument('--check', action='store_true', help='compare with the files on disk and write nothing')
    a = ap.parse_args()
    menu, doc = records()
    files = {'menu.json': json.dumps(menu, indent=1, ensure_ascii=False, sort_keys=True) + '\n', 'halls.json': text(doc)}
    if a.check:
        bad = 0
        for f, t in files.items():
            p = os.path.join(a.out, f)
            if not os.path.isfile(p) or open(p, encoding='utf-8').read() != t:
                print('godot_halls: %s is behind the records: run python3 core/hall/tools/godot_halls.py --packs' % os.path.relpath(p, ROOT).replace(os.sep, '/'))
                bad = 1
        if not bad:
            print('godot_halls: menu.json and halls.json are current (%d halls)' % len(doc['halls']))
        return bad
    os.makedirs(a.out, exist_ok=True)
    for f, t in files.items():
        with open(os.path.join(a.out, f), 'w', encoding='utf-8', newline='\n') as fh:
            fh.write(t)
    views = [v for h in doc['halls'] for v in h['views']]
    print('wrote godot/data/halls: %d halls, %d protos, %d pieces of %d catalog keys, %d lights, %d flames' % (
        len(doc['halls']), len(views), sum(len(v['pieces']) for v in views), len(doc['keys']),
        sum(len(v['lights']['hall']) + len(v['lights']['outside']) for v in views), sum(len(v['lights']['flames']) for v in views)))
    if a.packs:
        py = sys.executable
        subprocess.check_call([py, os.path.join(ROOT, 'tools', 'kit_pack.py'), '--export-glb'] + [k['id'] for k in KITS] + ['--out', os.path.join(a.out, 'kits')], cwd=ROOT)
        subprocess.check_call([py, os.path.join(ROOT, 'tools', 'vehicles_pack.py'), '--export-glb', 'catalog-props', '--only', ','.join(doc['keys']),
                               '--out', os.path.join(a.out, 'props')], cwd=ROOT)
    return 0


if __name__ == '__main__':
    sys.exit(main())
