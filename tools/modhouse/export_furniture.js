#!/usr/bin/env node
/* tools/modhouse/export_furniture.js: the catalog's furniture a player may place or build in a house, as a compact table for
   the furniture placer (openworld/outposts/src/22-outposts-furniture.js, KOFURN; godot/krator/modhouse/kmod_furniture.gd).
   Reads the catalog pack's metadata (godot/data/vehicles/catalog-props.glb.json: every piece's size, anchor and surfaces) and
   writes, for the cultures asked (default: yuni and generic), each piece's footprint, anchor, and what building it in place
   takes: its raw materials (kg of trade goods) and its work hours at an ordinary hand.

   The materials are an ESTIMATE until the catalog's SPEC carries real masses: the piece's box volume times a fill by anchor
   (a table is mostly air; stone and metal pieces half that) times its main material's density, the main material being the
   non-metal family with most triangles (metal is fittings, 4 % of the mass, unless the piece is mostly metal). The
   work is 1.5 h plus 1 h per 12 kg plus 1 h per 3,000 triangles (detail is labour). A crafter's skill scales the hours
   (KOFURN.workRate).

     node tools/modhouse/export_furniture.js [--cultures yuni,generic] [--out godot/data/modhouse/furniture.json] */
'use strict';
const path = require('path'), fs = require('fs');
const ROOT = path.join(__dirname, '..', '..');
const arg = (k, d) => { const i = process.argv.indexOf('--' + k); return i > 0 ? process.argv[i + 1] : d; };
const cultures = arg('cultures', 'yuni,generic').split(',');
const out = path.join(ROOT, arg('out', 'godot/data/modhouse/furniture.json'));
const meta = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot/data/vehicles/catalog-props.glb.json'), 'utf8'));

/* catalog surface family -> [trade good, solid density kg/m3] (godot/krator/item_catalog.gd's goods) */
const FAM = { wood: ['timber', 600], mahogany: ['timber', 700], bark: ['timber', 500], lacquer: ['timber', 650], wicker: ['cordage', 300],
  reed: ['thatch', 250], plant: ['thatch', 250], rope: ['cordage', 500], ropeTwist: ['cordage', 500], cloth: ['cloth', 400],
  wool: ['wool', 350], hide: ['cloth', 900], metal: ['iron', 7800], rust: ['iron', 7800], bronze: ['bronze', 8700], brass: ['bronze', 8500],
  pewter: ['tin', 7300], gold: ['gold', 19300], stone: ['marble', 2600], ceramic: ['clay', 2000], terracotta: ['clay', 1900],
  plaster: ['clay', 1700], glass: ['glass', 2500], bone: ['ivory', 1900], ivory: ['ivory', 1900] };
const METAL = { metal: 1, rust: 1, bronze: 1, brass: 1, pewter: 1, gold: 1 };
const FILL = { floor: 0.12, wall: 0.10, surface: 0.25, ceiling: 0.06 };
const r2 = v => Math.round(v * 100) / 100;

const pieces = [];
for (const k of Object.keys(meta.prototypes).sort()) {
  const p = meta.prototypes[k], key = p.key, cul = key.split('_')[0];
  if (cultures.indexOf(cul) < 0 || p.v !== 0) continue;
  const tri = {}; for (const s of p.surfaces) tri[s.fam] = (tri[s.fam] || 0) + s.tris;
  /* metal is fittings (bands, hinges, studs carry many triangles and little mass) unless the piece is mostly metal */
  const fams = Object.keys(tri).filter(f => FAM[f]), all = fams.reduce((s2, f) => s2 + tri[f], 0);
  const soft = fams.filter(f => !METAL[f]), metalShare = fams.filter(f => METAL[f]).reduce((s2, f) => s2 + tri[f], 0) / Math.max(1, all);
  const pool = soft.length && metalShare < 0.8 ? soft : fams;
  const main = pool.sort((a, b) => tri[b] - tri[a] || (a < b ? -1 : 1))[0];
  if (!main) continue;   /* food, glow and the like: not furniture one builds */
  const b = p.bounds, vol = (b[3] - b[0]) * (b[4] - b[1]) * (b[5] - b[2]);
  /* a stone or metal piece is thin-walled: half the fill */
  const kg = Math.max(0.5, vol * (FILL[p.anchor] || 0.12) * (FAM[main][1] > 1500 ? 0.5 : 1) * FAM[main][1]);
  const bill = { [FAM[main][0]]: Math.round(kg) };
  /* a second soft material when it carries a third of the triangles (a bed's cloth on its timber): a quarter of the volume */
  const second = soft.filter(f => FAM[f][0] !== FAM[main][0] && tri[f] >= tri[main] / 3).sort((a, c) => tri[c] - tri[a])[0];
  if (second) bill[FAM[second][0]] = (bill[FAM[second][0]] || 0) + Math.max(1, Math.round(kg * 0.25 * FAM[second][1] / FAM[main][1]));
  /* fittings: metal at 4 % of the main mass */
  const fit = fams.filter(f => METAL[f] && f !== main).sort((a, c) => tri[c] - tri[a])[0];
  if (fit) bill[FAM[fit][0]] = (bill[FAM[fit][0]] || 0) + Math.max(1, Math.round(kg * 0.04));
  pieces.push({ key, culture: cul, anchor: p.anchor, w: r2(b[3] - b[0]), d: r2(b[5] - b[2]), h: r2(b[4] - b[1]), bounds: b.map(r2),
    mountY: p.mountY || 0, material: main, bill, work_h: r2(1.5 + kg / 12 + p.tris / 3000), tris: p.tris, seats: (p.seats || []).length });
}
fs.writeFileSync(out, JSON.stringify({ note: 'written by tools/modhouse/export_furniture.js from godot/data/vehicles/catalog-props.glb.json; do not edit',
  back: 'a wall piece stands with its local -z against the wall, facing +z into the room', cultures, pieces }) + '\n', 'utf8');
console.log('furniture: ' + pieces.length + ' pieces (' + cultures.join(', ') + ') -> ' + path.relative(ROOT, out).replace(/\\/g, '/'));
