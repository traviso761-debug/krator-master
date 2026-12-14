#!/usr/bin/env node
/* tools/modhouse/export_drawlists.js: a kit's modular houses as draw-list packs for Godot (core/modhouse/70-modhouse-drawlist.js;
   PROPOSALS.md P7). Writes, for the kit's menu of seeds (the same seeds its sheet draws: yu_mod_<wealth>#<v>), each house's
   pack: its primitives, its walls as runs, its doors, its planned rooms, its bill of goods and every edit the rules allow, so
   godot/krator/modhouse/kmod_draw.gd draws any of them, edited, with no JS. And an expect file: apply()'s output for a few edit
   lists, which godot/tests/kmod_draw_test.gd checks its GDScript twin against.

     node tools/modhouse/export_drawlists.js --kit yuni [--per 8] [--out godot/data/modhouse]

   Committed output: godot/data/modhouse/<kit>.json and <kit>.expect.json (plain JSON, deterministic). */
'use strict';
const path = require('path'), fs = require('fs');
const ROOT = path.join(__dirname, '..', '..');
const arg = (k, d) => { const i = process.argv.indexOf('--' + k); return i > 0 ? process.argv[i + 1] : d; };
const kit = arg('kit', 'yuni'), per = +arg('per', 8), outDir = path.join(ROOT, arg('out', 'godot/data/modhouse'));
const A = require('./adapters/' + kit + '.js');
if (A.useInteriors) A.useInteriors();
const DL = A.DL, E = A.E, KMH = globalThis.KMODHOUSE;
const BASE = A.seedBase || { poor: 590101, middle: 590201, rich: 590301 };

const houses = [], expect = [];
for (const wealth of A.wealths) for (let v = 0; v < per; v++) {
  const seed = KMH.seedFor(BASE[wealth], v, 0), id = (A.defPrefix || 'yu_mod_') + wealth + '#' + v;
  const H = E.house({ wealth, seed, id }), P = DL.pack(E, H, A);
  if (Object.keys(P.unsupported).length) throw new Error(id + ': the drawer used shapes the frame cannot keep: ' + JSON.stringify(P.unsupported));
  houses.push(P);
  if (v < 2) {   /* the GDScript twin's fixtures: one edit, two edits, a group and a style, and a refused one */
    const ids = Object.keys(P.alts), one = id => P.groups[id] ? { group: id, part: Object.keys(P.alts[id])[0] } : { slot: id, part: Object.keys(P.alts[id])[0] };
    const lists = [];
    if (ids.length) lists.push([one(ids[0])]);
    if (ids.length > 2) lists.push([one(ids[1]), one(ids[ids.length - 1])]);
    const ax = Object.keys(P.styleAlts).find(k => Object.values(P.styleAlts[k]).some(x => !x.whole));
    if (ax && ids.length) lists.push([one(ids[ids.length > 3 ? 3 : 0]), { style: ax, value: Object.keys(P.styleAlts[ax]).find(x => !P.styleAlts[ax][x].whole) }]);
    lists.push([{ slot: 'F.roof', part: 'no-such-part' }]);
    for (const edits of lists) { const G = DL.apply(P, edits); expect.push({ house: id, edits, stale: G.stale.length, prims: G.prims, runs: G.runs, rooms: G.ix ? G.ix.rooms.length : 0, slots: G.slots }); }
  }
}
const pack = { kit, version: DL.version, frame: 'the lot centre on the ground, +z the front, metres', count: houses.length,
  note: 'made by tools/modhouse/export_drawlists.js from core/modhouse/70-modhouse-drawlist.js and tools/modhouse/adapters/' + kit + '.js; do not edit',
  houses };
fs.mkdirSync(outDir, { recursive: true });
const w = (f, o) => { const t = JSON.stringify(o); fs.writeFileSync(path.join(outDir, f), t + '\n', { encoding: 'utf8' }); return t.length; };
const n1 = w(kit + '.json', pack), n2 = w(kit + '.expect.json', { kit, cases: expect });
console.log(kit + ': ' + houses.length + ' houses, ' + Math.round(n1 / 1024) + ' KB; ' + expect.length + ' fixtures, ' + Math.round(n2 / 1024) + ' KB');
