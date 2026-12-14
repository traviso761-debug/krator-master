#!/usr/bin/env node
/* openworld/outposts/tests/test-outposts-furniture.js: the furniture placer (KOFURN, src/22-outposts-furniture.js; Travis,
   2026-12-13) on the settlements' op log, in a built Yuni house (KOHOUSE, draw-list packs godot/data/modhouse/yuni.json)
   with the catalog's pieces (godot/data/modhouse/furniture.json). A scripted save (a house built by a crew, then pieces
   placed from an inventory or a store, pieces built in place with goods and crafters' labour, moved, taken up) folds to
   the expected furniture, every refusal names its rule, and the script with its results is the fixture Godot's twin
   replays (godot/data/modhouse/furniture.expect.json; --write rewrites it, the plain run checks it is current).
     node openworld/outposts/tests/test-outposts-furniture.js [--write] */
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
require(path.join(ROOT, 'core/modhouse/70-modhouse-drawlist.js'));
globalThis.KOHOUSE = require(path.join(ROOT, 'openworld/outposts/src/20-outposts-houses.js'));
const KF = require(path.join(ROOT, 'openworld/outposts/src/22-outposts-furniture.js'));
const K = globalThis.KOUTPOST, KH = globalThis.KOHOUSE;
const PACK = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot/data/modhouse/yuni.json'), 'utf8'));
const BY = {}; PACK.houses.forEach(P => { BY[P.id] = P; });
const FURN = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot/data/modhouse/furniture.json'), 'utf8'));
const PIECE = {}; FURN.pieces.forEach(p => { PIECE[p.key] = p; });
/* the host's stores: a character's inventory and a storehouse, as the game keeps them */
const HOLD = { 'inventory:pc-ana': ['yuni_common_low_table', 'yuni_common_bowl'], 'store:st-shed': ['yuni_common_kilim', 'yuni_common_wall_shelves', 'yuni_court_arc_globe_chandelier', 'yuni_common_storage_chest'] };
const ctx = { pack: (kit, menu) => kit === 'yuni' ? BY[menu] || null : null, piece: k => PIECE[k] || null,
  has: (from, key) => (HOLD[from.kind + ':' + from.id] || []).indexOf(key) >= 0 };
const FIX = path.join(ROOT, 'godot/data/modhouse/furniture.expect.json');

/* a camp and a middle house built by a crew */
const reg = K.create({ player: 'player', seed: 20261214 });
const place = K.place(1200, 1500, '5.1', 60);
const f = K.found(reg, { name: 'Basin camp', kind: 'home', size: 'camp', place, day: 3 }, {});
const camp = f.id, menu = 'yu_mod_middle#2', P = BY[menu];
const at0 = { x: place.x, z: place.z, ry: 0 };
const h = KH.newId(reg, camp, at0, 4), hp = KH.newId(reg, camp, { x: place.x + 25, z: place.z, ry: 0 }, 4);
const pre = [
  { op: 'HOUSE_ADD', id: h, outpost: camp, kit: 'yuni', menu, at: at0, day: 4 },
  { op: 'HOUSE_ADD', id: hp, outpost: camp, kit: 'yuni', menu: 'yu_mod_poor#0', at: { x: place.x + 25, z: place.z, ry: 0 }, day: 4 },
  { op: 'HOUSE_DELIVER', id: h, goods: KH.bill(P, []), day: 5 },
  { op: 'HOUSE_WORK', id: h, crew: [{ by: 'pc-ana', skill: 45 }, { by: 'pc-bo', skill: 30 }, { by: 'pc-cy', skill: 70 }], hours: 2000, day: 5 },
  { op: 'HOUSE_FINISH', id: h, day: 60 }
];
const steps = [];
let preOk = f.ok;
for (const op of pre) { const r = KF.apply(reg, op, ctx); preOk = preOk && r.ok; steps.push({ op, ok: r.ok, why: r.ok ? '' : r.why }); }
T.ok('the house is built by its crew (goods, then labour, then finished)', preOk && KH.get(reg, h).stage === 'built', JSON.stringify(steps.filter(s => !s.ok)));

/* the rooms, read from the pack */
const room = id => P.ix.rooms.find(r => r.id === id);
const kit = room('kitchen'), liv = room('living'), bed = room('bedroom');
const mid = R => { const xs = R.poly.map(p => p[0]), zs = R.poly.map(p => p[1]);
  return { x: (Math.min(...xs) + Math.max(...xs)) / 2, z: (Math.min(...zs) + Math.max(...zs)) / 2, x0: Math.min(...xs), x1: Math.max(...xs), z0: Math.min(...zs), z1: Math.max(...zs) }; };
const K0 = mid(kit), L0 = mid(liv), B1 = mid(bed);
const sh = PIECE.yuni_common_wall_shelves;
const door = kit.doors[0];
/* a spot of the bedroom storey over no slab (the stairwell), found by sampling */
const slabs = P.ix.prims.filter(p => p.k === 'box' && Math.abs(p.p[1] + p.s[1] - bed.y) < 0.06);
const overSlab = (x, z) => slabs.some(p => Math.abs(x - p.p[0]) <= p.s[0] / 2 + 0.05 && Math.abs(z - p.p[2]) <= p.s[2] / 2 + 0.05 || (p.r && Math.abs(Math.abs(p.r) - Math.PI / 2) < 0.01 && Math.abs(x - p.p[0]) <= p.s[2] / 2 + 0.05 && Math.abs(z - p.p[2]) <= p.s[0] / 2 + 0.05));
let hole = null;
for (const R of P.ix.rooms.filter(r => r.level === 1)) { const M = mid(R);
  for (let x = M.x0 + 0.4; x < M.x1 - 0.4 && !hole; x += 0.1) for (let z = M.z0 + 0.4; z < M.z1 - 0.4 && !hole; z += 0.1) if (!overSlab(x, z)) hole = { x: Math.round(x * 100) / 100, z: Math.round(z * 100) / 100 }; }
const ids = {};
const nid = (k, at, day) => (ids[k] = KF.newId(reg, h, at, day));
const A = (x, z, ry) => ({ x: Math.round(x * 1000) / 1000, z: Math.round(z * 1000) / 1000, ry: ry || 0 });
/* the kitchen's stair climbs along its east wall north of z -1.2; the door to the living room is on its west wall */
const tAt = A(K0.x, K0.z0 + 1.0), bowlAt = A(K0.x + 0.1, K0.z0 + 1.0), shelfAt = A(K0.x1 - 0.001 + sh.bounds[2], K0.z0 + 0.95, -Math.PI / 2);
nid('table', tAt, 61); nid('bowl', bowlAt, 61); nid('shelf', shelfAt, 61); nid('bed', A(B1.x - 0.3, B1.z + 1.7, 0), 62); nid('lamp', A(L0.x, L0.z0 + 1.2), 62);
nid('chest', A(K0.x, K0.z - 2), 62);
/* a rug (flat) across the living room's doorway and under nothing: flats block no door */
const rugAt = A(L0.x, 0.06, Math.PI / 2); nid('rug', rugAt, 64);
const script = [
  { op: 'FURN_PLACE', id: ids.table, house: hp, piece: 'yuni_common_low_table', level: 0, at: A(0, 1), by: 'pc-ana', from: { kind: 'inventory', id: 'pc-ana' }, day: 61, expect: 'furnish only a built house' },
  { op: 'FURN_PLACE', id: ids.table, house: h, piece: 'yuni_common_low_table', level: 0, at: tAt, by: 'pc-bo', from: { kind: 'inventory', id: 'pc-ana' }, day: 61, expect: 'own inventory' },
  { op: 'FURN_PLACE', id: ids.table, house: h, piece: 'yuni_common_low_table', level: 0, at: tAt, by: 'pc-bo', from: { kind: 'store', id: 'st-empty' }, day: 61, expect: 'holds no' },
  { op: 'FURN_PLACE', id: ids.table, house: h, piece: 'yuni_common_low_table', level: 0, at: A(12, 0), by: 'pc-ana', from: { kind: 'inventory', id: 'pc-ana' }, day: 61, expect: 'not inside one room' },
  { op: 'FURN_PLACE', id: ids.table, house: h, piece: 'yuni_common_low_table', level: 0, at: tAt, by: 'pc-ana', from: { kind: 'inventory', id: 'pc-ana' }, day: 61, expect: true },
  { op: 'FURN_PLACE', id: ids.chest, house: h, piece: 'yuni_common_storage_chest', level: 0, at: A(tAt.x, tAt.z + 0.1), by: 'pc-bo', from: { kind: 'store', id: 'st-shed' }, day: 61, expect: 'runs into ' + ids.table },
  { op: 'FURN_PLACE', id: ids.chest, house: h, piece: 'yuni_common_storage_chest', level: 0, at: A(door.at[0] + 0.7, door.at[1], Math.PI / 2), by: 'pc-bo', from: { kind: 'store', id: 'st-shed' }, day: 61, expect: 'blocks the door' },
  { op: 'FURN_PLACE', id: ids.bowl, house: h, piece: 'yuni_common_bowl', level: 0, at: bowlAt, by: 'pc-ana', from: { kind: 'inventory', id: 'pc-ana' }, day: 61, expect: 'stands on another piece' },
  { op: 'FURN_PLACE', id: ids.bowl, house: h, piece: 'yuni_common_bowl', level: 0, at: bowlAt, on: ids.table, by: 'pc-ana', from: { kind: 'inventory', id: 'pc-ana' }, day: 61, expect: true },
  { op: 'FURN_PLACE', id: ids.shelf, house: h, piece: 'yuni_common_wall_shelves', level: 0, at: A(K0.x, K0.z0 + 1.2, -Math.PI / 2), by: 'pc-bo', from: { kind: 'store', id: 'st-shed' }, day: 61, expect: 'back on a wall' },
  { op: 'FURN_PLACE', id: ids.shelf, house: h, piece: 'yuni_common_wall_shelves', level: 0, at: shelfAt, by: 'pc-bo', from: { kind: 'store', id: 'st-shed' }, day: 61, expect: true },
  { op: 'FURN_PLACE', id: ids.lamp, house: h, piece: 'yuni_order_bookcase', level: 0, at: A(L0.x1 + sh.bounds[2] * 0 - 0.43, L0.z, -Math.PI / 2), by: 'pc-bo', from: { kind: 'store', id: 'st-shed' }, day: 62, expect: 'holds no' },
  { op: 'FURN_PLACE', id: ids.lamp, house: h, piece: 'yuni_court_arc_globe_chandelier', level: 0, at: A(L0.x, L0.z0 + 1.2), by: 'pc-bo', from: { kind: 'store', id: 'st-shed' }, day: 62, expect: true },
  { op: 'FURN_BUILD', id: ids.bed, house: h, piece: 'yuni_order_bookcase', level: 0, at: A(L0.x1 - 0.001 + PIECE.yuni_order_bookcase.bounds[2], L0.z0 + 1.9, -Math.PI / 2), by: 'pc-cy', day: 62, expect: 'm high, the room' },
  { op: 'FURN_BUILD', id: ids.bed, house: h, piece: 'yuni_sahelian_carved_stool', level: 0, at: A(3.35, 2.1), by: 'pc-cy', day: 62, expect: 'stair or a partition' },
  { op: 'FURN_BUILD', id: ids.bed, house: h, piece: 'yuni_sahelian_carved_stool', level: 1, at: A(hole ? hole.x : 0, hole ? hole.z : 0), by: 'pc-cy', day: 62, expect: 'stairwell' },
  { op: 'FURN_BUILD', id: ids.bed, house: h, piece: 'yuni_common_rope_bed', level: 1, at: A(B1.x - 0.3, B1.z + 1.7), by: 'pc-cy', day: 62, expect: true },
  { op: 'FURN_FINISH', id: ids.bed, day: 62, expect: 'still owed' },
  { op: 'FURN_WORK', id: ids.bed, crew: [{ by: 'pc-cy', skill: 40 }], hours: 2, day: 62, expect: 'no goods on site' },
  { op: 'FURN_DELIVER', id: ids.bed, goods: PIECE.yuni_common_rope_bed.bill, day: 62, expect: true },
  { op: 'FURN_WORK', id: ids.bed, crew: [{ by: 'pc-cy', skill: 40 }], hours: 2, day: 62, expect: true },
  { op: 'FURN_FINISH', id: ids.bed, day: 62, expect: 'work ' },
  { op: 'FURN_WORK', id: ids.bed, crew: [{ by: 'pc-cy', skill: 40 }, { by: 'pc-ana', skill: 80 }], hours: 10, day: 63, expect: true },
  { op: 'FURN_FINISH', id: ids.bed, day: 63, expect: true },
  { op: 'FURN_WORK', id: ids.bed, crew: [{ by: 'pc-cy', skill: 40 }], hours: 2, day: 63, expect: 'is built' },
  { op: 'FURN_TAKE', id: ids.table, by: 'pc-ana', to: { kind: 'inventory', id: 'pc-ana' }, day: 63, expect: ids.bowl + ' stands on' },
  { op: 'FURN_MOVE', id: ids.table, at: A(2.27, 1.8), by: 'pc-ana', day: 63, expect: ids.bowl + ' stands on' },
  { op: 'FURN_TAKE', id: ids.bowl, by: 'pc-ana', to: { kind: 'inventory', id: 'pc-bo' }, day: 63, expect: 'own inventory' },
  { op: 'FURN_TAKE', id: ids.bowl, by: 'pc-ana', to: { kind: 'inventory', id: 'pc-ana' }, day: 63, expect: true },
  { op: 'FURN_MOVE', id: ids.table, at: A(2.27, 1.8), by: 'pc-ana', day: 63, expect: true },
  { op: 'FURN_PLACE', id: ids.bowl, house: h, piece: 'yuni_common_bowl', level: 0, at: bowlAt, on: ids.table, by: 'pc-ana', from: { kind: 'inventory', id: 'pc-ana' }, day: 63, expect: 'never reused' },
  { op: 'FURN_PLACE', id: ids.rug, house: h, piece: 'yuni_common_kilim', level: 0, at: rugAt, by: 'pc-ana', from: { kind: 'store', id: 'st-shed' }, day: 64, expect: true },
  { op: 'HOUSE_REMOVE', id: h, day: 64, expect: 'take the furniture out' }
];
let allAsExpected = true, firstOff = '';
for (const s of script) {
  const op = Object.assign({}, s); delete op.expect;
  const r = KF.apply(reg, op, ctx);
  const as = s.expect === true ? r.ok : (!r.ok && r.why.indexOf(s.expect) >= 0);
  if (!as && !firstOff) firstOff = JSON.stringify(op).slice(0, 160) + ' -> ' + JSON.stringify(r);
  allAsExpected = allAsExpected && as;
  steps.push({ op, ok: r.ok, why: r.ok ? '' : r.why });
}
T.ok('every op of the script is taken or refused for its own rule (' + script.length + ' ops)', allAsExpected, firstOff);
T.ok('the stairwell spot was found in the bedroom storey', !!hole, JSON.stringify(hole));
const bedR = KF.get(reg, ids.bed);
T.ok('a piece built in place took its goods and its crafters\' hours', bedR && bedR.stage === 'built' && bedR.work >= PIECE.yuni_common_rope_bed.work_h - 1e-6 && Object.keys(KF.owed(reg, ids.bed, ctx)).length === 0, JSON.stringify(bedR));
T.ok('a placed piece records where it came from and is standing at once', KF.get(reg, ids.shelf).stage === 'placed' && KF.get(reg, ids.shelf).from.id === 'st-shed' && KF.get(reg, ids.shelf).room === 'kitchen');
T.neg('a wall piece must have its back on the wall', at => KF.fit(reg, { house: h, piece: 'yuni_common_wall_shelves', level: 0, at }, ctx, ids.shelf) === null,
  A(shelfAt.x - 0.3, shelfAt.z, shelfAt.ry), shelfAt);
T.neg('a flat piece blocks no door, a low one does', key => KF.fit(reg, { house: h, piece: key, level: 0, at: rugAt }, ctx, ids.rug) === null, 'yuni_common_storage_chest', 'yuni_common_kilim');
T.neg('a piece turned into its neighbour is refused, turned clear it fits', at => KF.fit(reg, { house: h, piece: 'yuni_common_storage_chest', level: 0, at }, ctx, null) === null,
  A(2.27, 2.0), A(2.25, K0.z0 + 1.0, Math.PI / 2));

/* the save folds back to the same furniture, without the host's stores */
const sv = K.save(reg), back = KF.fold(sv, ctx);
T.ok('the save (settlements, houses and furniture in one log) folds to the same furniture', !back.errors.length && JSON.stringify(KF.list(back.reg)) === JSON.stringify(KF.list(reg)), back.errors.join('; '));
T.neg('KOHOUSE.fold alone refuses a furniture op', s => !KH.fold(s, ctx).errors.length, sv, Object.assign({}, sv, { ops: sv.ops.filter(o => !/^FURN_/.test(o.op)) }));

const fixture = { note: 'written by openworld/outposts/tests/test-outposts-furniture.js --write; replayed by godot/tests/kmod_furniture_test.gd',
  found: f.op, hold: HOLD, steps, furniture: KF.list(reg), owed: { [ids.bed]: KF.owed(reg, ids.bed, ctx) } };
const text = JSON.stringify(fixture) + '\n';
if (process.argv.indexOf('--write') > 0) fs.writeFileSync(FIX, text, 'utf8');
T.ok('the Godot fixture is current (rewrite with --write)', fs.existsSync(FIX) && fs.readFileSync(FIX, 'utf8') === text);
T.done();
