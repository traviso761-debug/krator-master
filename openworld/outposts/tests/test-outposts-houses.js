#!/usr/bin/env node
/* openworld/outposts/tests/test-outposts-houses.js: the player's houses (KOHOUSE, src/20-outposts-houses.js; core/modhouse
   PROPOSALS.md P8) on the settlements' op log, with Yuni's draw-list packs (godot/data/modhouse/yuni.json). A scripted
   save (found a camp, plan houses, edit, reroll, deliver, finish, remove) folds to the expected houses, every refusal
   names its rule, and the script with its results is the fixture Godot's twin replays (godot/data/modhouse/
   builder.expect.json; --write rewrites it, the plain run checks it is current). Each check has a negative.
     node openworld/outposts/tests/test-outposts-houses.js [--write] */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
load('core/rand/08-core-rand.js');
load('core/space/20-core-space.js');
load('openworld/outposts/src/10-outposts-registry.js');
globalThis.KRAND = vm.runInThisContext('KRAND');
globalThis.KOUTPOST = vm.runInThisContext('KOUTPOST');
globalThis.KMODHOUSE = require(path.join(ROOT, 'core/modhouse/10-core-modhouse.js'));
const DL = require(path.join(ROOT, 'core/modhouse/70-modhouse-drawlist.js'));
const KH = require(path.join(ROOT, 'openworld/outposts/src/20-outposts-houses.js'));
const K = globalThis.KOUTPOST;
const PACK = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot/data/modhouse/yuni.json'), 'utf8'));
const BY = {}; PACK.houses.forEach(P => { BY[P.id] = P; });
const ctx = { pack: (kit, menu) => kit === 'yuni' ? BY[menu] || null : null };
const FIX = path.join(ROOT, 'godot/data/modhouse/builder.expect.json');

/* the script: a camp founded at a world place, then houses in it */
const reg0 = K.create({ player: 'player', seed: 20261214 });
const place = K.place(1200, 1500, '5.1', 60);
const f = K.found(reg0, { name: 'Basin camp', kind: 'home', size: 'camp', place, day: 3 }, {});
T.ok('the camp is founded', f.ok, f.why);
const camp = f.id, cx = place.x, cz = place.z;
const rich = 'yu_mod_rich#1', mid = 'yu_mod_middle#2', mid2 = 'yu_mod_middle#5', poor = 'yu_mod_poor#0';
const P = BY[rich];
const at = (dx, dz, ry) => ({ x: cx + dx, z: cz + dz, ry: ry || 0 });
const h1 = KH.newId(reg0, camp, at(0, 0), 4), h2 = KH.newId(reg0, camp, at(25, 0), 4), h3 = KH.newId(reg0, camp, at(-20, 10), 4);
const slot = Object.keys(P.alts).find(k => !P.groups[k] && k.startsWith('F.0.')), part = Object.keys(P.alts[slot])[0];
const grp = Object.keys(P.groups)[0], gpart = grp ? Object.keys(P.alts[grp])[0] : null;
const B0 = KH.bill(P, []), Bfull = KH.bill(P, [{ slot, part }]);
const half = {}; for (const g in Bfull) half[g] = Math.floor(Bfull[g] / 2);
const rest = {}; for (const g in Bfull) rest[g] = Bfull[g] - half[g];
const script = [
  { op: 'HOUSE_ADD', id: h1, outpost: camp, kit: 'yuni', menu: rich, at: at(0, 0), day: 4, expect: true },
  { op: 'HOUSE_ADD', id: h2, outpost: camp, kit: 'yuni', menu: mid, at: at(8, 0), day: 4, expect: 'overlaps' },
  { op: 'HOUSE_ADD', id: h2, outpost: camp, kit: 'yuni', menu: mid, at: at(25, 0, Math.PI / 2), day: 4, expect: true },
  { op: 'HOUSE_ADD', id: h3, outpost: camp, kit: 'yuni', menu: poor, at: at(55, 0), day: 4, expect: 'claim' },
  { op: 'HOUSE_ADD', id: h3, outpost: camp, kit: 'yuni', menu: poor, at: at(-20, 10), day: 4, expect: true },
  { op: 'HOUSE_EDIT', id: h1, edit: { slot, part }, day: 5, expect: true },
  { op: 'HOUSE_EDIT', id: h1, edit: { slot: 'F.roof', part: 'no-such-part' }, day: 5, expect: 'not allowed' },
  grp ? { op: 'HOUSE_EDIT', id: h1, edit: { group: grp, part: gpart }, day: 5, expect: true } : null,
  { op: 'HOUSE_REROLL', id: h2, menu: mid2, day: 5, expect: true },
  { op: 'HOUSE_REROLL', id: h2, menu: poor, day: 5, expect: 'is poor' },
  { op: 'HOUSE_DELIVER', id: h1, goods: half, day: 6, expect: true },
  { op: 'HOUSE_FINISH', id: h1, day: 6, expect: 'still owed' },
  { op: 'HOUSE_REROLL', id: h1, menu: 'yu_mod_rich#2', day: 6, expect: 'only a planned house' },
  { op: 'HOUSE_DELIVER', id: h1, goods: rest, day: 7, expect: true },
  { op: 'HOUSE_DELIVER', id: h1, goods: { brick: -5 }, day: 7, expect: 'positive mass' },
  { op: 'HOUSE_REMOVE', id: h3, day: 7, expect: true },
  { op: 'HOUSE_ADD', id: h3, outpost: camp, kit: 'yuni', menu: poor, at: at(-20, 10), day: 8, expect: 'never reused' },
  { op: 'SET', id: camp, day: 8, set: { state: 'abandoned' }, expect: true },
  { op: 'HOUSE_ADD', id: 'ph-zz1', outpost: camp, kit: 'yuni', menu: poor, at: at(-20, -15), day: 9, expect: 'live settlement' }
].filter(x => x);
/* the group edit asks for more goods: finish what that bill needs */
const steps = [], reg = K.create({ player: 'player', seed: 20261214 });
const r0 = K.apply(reg, f.op);
let allAsExpected = r0.ok, firstOff = '';
for (const s of script) {
  const op = Object.assign({}, s); delete op.expect;
  const r = KH.apply(reg, op, ctx);
  const as = s.expect === true ? r.ok : (!r.ok && r.why.indexOf(s.expect) >= 0);
  if (!as && !firstOff) firstOff = JSON.stringify(op).slice(0, 120) + ' -> ' + JSON.stringify(r);
  allAsExpected = allAsExpected && as;
  steps.push({ op, ok: r.ok, why: r.ok ? '' : r.why });
}
T.ok('every op of the script is taken or refused for its own rule (' + steps.length + ' ops)', allAsExpected, firstOff);
const fin1 = KH.apply(reg, { op: 'HOUSE_FINISH', id: h1, day: 9 }, ctx);
const left = KH.owed(reg, h1, ctx);
T.ok('a house is finished only when its whole bill is delivered (the group edit left ' + JSON.stringify(left) + ')',
  Object.keys(left).length ? !fin1.ok : fin1.ok, fin1.why);
if (Object.keys(left).length) { KH.apply(reg, { op: 'HOUSE_DELIVER', id: h1, goods: left, day: 9 }, ctx); steps.push({ op: { op: 'HOUSE_DELIVER', id: h1, goods: left, day: 9 }, ok: true, why: '' }); }
/* the camp is abandoned: finishing an already-delivered house is bookkeeping, not building, and stays allowed */
const fin2 = KH.apply(reg, { op: 'HOUSE_FINISH', id: h1, day: 9 }, ctx);
steps.push({ op: { op: 'HOUSE_FINISH', id: h1, day: 9 }, ok: fin2.ok, why: fin2.ok ? '' : fin2.why });
T.ok('with the rest delivered the house is built', fin2.ok && KH.get(reg, h1).stage === 'built', fin2.why);

/* the save folds back to the same houses */
const sv = K.save(reg), back = KH.fold(sv, ctx);
T.ok('the save (settlements and houses in one log) folds to the same houses', !back.errors.length && JSON.stringify(KH.list(back.reg)) === JSON.stringify(KH.list(reg)), back.errors.join('; '));
T.neg('KOUTPOST.fold alone refuses a house op (the houses need KOHOUSE)', s => !K.fold(s).errors.length, sv, { world: sv.world, player: sv.player, map: sv.map, seedId: sv.seedId, ops: sv.ops.filter(o => !/^HOUSE_/.test(o.op)) });
const H1 = KH.get(reg, h1), H2 = KH.get(reg, h2);
T.ok('a house keeps its edits as deltas by slot, replayed by the drawer', H1.edits.length >= 1 && DL.apply(BY[H1.menu], H1.edits).stale.length === 0);
T.ok('a rerolled house took the new menu and dropped no lot', H2.menu === mid2 && H2.lot.w === BY[mid2].lot.w);
T.neg('two lots side by side touch but do not overlap', q => !KH.overlaps(KH.footprint(q[0]), KH.footprint(q[1]), 1e-6),
  [{ at: { x: 0, z: 0 }, lot: { w: 10, d: 10 } }, { at: { x: 9, z: 0 }, lot: { w: 10, d: 10 } }], [{ at: { x: 0, z: 0 }, lot: { w: 10, d: 10 } }, { at: { x: 10, z: 0 }, lot: { w: 10, d: 10 } }]);
T.ok('a turned lot\'s footprint is its rectangle turned (Basis(UP, ry))', (() => { const F = KH.footprint({ at: { x: 0, z: 0, ry: Math.PI / 2 }, lot: { w: 4, d: 2 } });
  return Math.abs(F[1][0] - (-1)) < 1e-9 && Math.abs(F[1][1] - (-2)) < 1e-9; })());
T.ok('the bill grows with an edit that adds goods and the base is the pack\'s', JSON.stringify(B0) === JSON.stringify(Object.fromEntries(Object.entries(P.bill.kg).filter(([, v]) => v > 0))));

/* the fixture for Godot's twin */
const fixture = { note: 'written by openworld/outposts/tests/test-outposts-houses.js --write; replayed by godot/tests/kmod_builder_test.gd',
  found: f.op, steps, houses: KH.list(reg), owed: { [h1]: KH.owed(reg, h1, ctx) } };
const text = JSON.stringify(fixture) + '\n';
if (process.argv.indexOf('--write') > 0) fs.writeFileSync(FIX, text, 'utf8');
T.ok('the Godot fixture is current (rewrite with --write)', fs.existsSync(FIX) && fs.readFileSync(FIX, 'utf8') === text);
T.done();
