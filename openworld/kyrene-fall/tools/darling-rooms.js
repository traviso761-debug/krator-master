#!/usr/bin/env node
/* Darling's rooms (openworld/kyrene-fall/PLAN-DARLING.md): writes godot/kyrene_fall/darling-rooms.json, the ground room of every kind of piece
   the town lives and works in, furnished by kits/interiors' placer over the catalog as core/hamlet/rooms/bake_rooms.js does for the villages,
   and in that module's record shape, so krator/hamlet_rooms.gd draws the furniture. It is a file of its own because the villages' rooms.json is
   inlined in built pages.
     node openworld/kyrene-fall/tools/darling-rooms.js [--check]
   Frame: a piece's own (origin on the ground at its centre, +z its front). The sizes are the kit's (kits/abyss-salvage/src/65s, 65y): a wall
   moved there is moved here; godot/tests/kyrene_rooms_test.gd measures every doorway and every place a person stands against the drawn pieces.
   A room: { box, poly, floor, ceil, door: {x, z (the room's edge), w, h, out: [x, z] the leaf, stair: [x, z at the foot of its steps, z at their head], way: from there round a yard wall to the street}, cuts: boxes [x0,y0,z0,x1,y1,z1] taken out of the
   piece's mesh (kf_rooms.gd: the doorway through its wall, and what the kit filled the room with), slab: the floor laid where the kit has none,
   leaves: how many, layouts: [{pieces, routes}] }. A route ends where a person can be: {to: the piece, act: sleep, sit or use, at: [x, y, z, ry, w, h, d] the piece as it
   stands, pts: the walk from the door}. Every layout of a room has the same routes in the same order, so a resident's spot is a number (darling-people.js). */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm'), cp = require('child_process');
const ROOT = path.join(__dirname, '..', '..', '..'), OUT = path.join(ROOT, 'godot/kyrene_fall/darling-rooms.json');
const LAYOUTS = 4;

const oct = (x, z, r) => [...Array(8)].map((_, i) => { const a = (i + 0.5) * Math.PI / 4; return [x + r * Math.cos(a), z + r * Math.sin(a)]; });
const rect = (x0, z0, x1, z1) => [[x0, z0], [x1, z0], [x1, z1], [x0, z1]];
/* one kind of piece: its room's shape, floor, height; the leaf (x, z, w, h, foot) as the kit draws it; how far the wall is cut in from the room's edge */
const S = {
  ysc_egg_hut: { poly: oct(0, 0, 2.5), floor: 0.55, high: 2.6, leaf: [0, 3.0, 1.08, 2.06, 0.55] },
  ysc_egg_cluster: { poly: oct(-2.6, -1.7, 2.35), floor: 0.45, high: 2.6, leaf: [-2.6, 1.28, 1.05, 2.05, 0.45], way: [[-2.6, 3.2], [0.9, 3.2], [1.9, 4.6], [1.9, 6.4]] },
  'ysc_egg_cluster~1': { poly: oct(2.6, -1.7, 2.35), floor: 0.45, high: 2.6, leaf: [2.6, 1.28, 1.05, 2.05, 0.45], way: [[2.6, 3.2], [-0.9, 3.2], [-1.9, 4.6], [-1.9, 6.4]] },
  ysc_plate_house: { poly: rect(-3.5, -3.4, 3.5, 2.6), floor: 0.12, high: 3.6, leaf: [0, 3.3, 1.15, 2.24, 0], slab: [-3.95, -3.9, 3.95, 3.0], clear: true },
  'ysc_plate_house~1': { poly: rect(-3.5, -3.4, 3.5, 2.6), floor: 0.12, high: 3.6, leaf: [-1.6, 3.3, 1.15, 2.24, 0], slab: [-3.95, -3.9, 3.95, 3.0], clear: true },
  ysc_drum_house: { poly: rect(0.55, -4.0, 6.1, 3.2), floor: 0.12, high: 3.6, leaf: [2.4, 3.91, 1.37, 2.58, 0], slab: [0.4, -4.5, 6.6, 3.7], clear: true },
  ysc_arcade_shop: { poly: rect(-4.0, -4.15, 4.0, 1.5), floor: 0.12, high: 3.0, leaf: [0, 1.84, 1.66, 2.44, 0], slab: [-5.1, -4.3, 5.1, 1.72] },
  ysc_barracks: { poly: rect(-3.3, -10.5, 3.3, 10.4), floor: 0.12, high: 3.0, leaf: [0, 10.84, 2.02, 2.63, 0], slab: [-4.2, -10.8, 4.2, 10.75] },
  ysc_vault_hall: { poly: rect(-7.2, -11.5, 7.2, 10.3), floor: 0.12, high: 4.5, leaf: [0, 10.84, 4.6, 5.08, 0], slab: [-8.4, -11.8, 8.4, 10.75] },
  ysc_waypost: { poly: oct(0, 0, 5.8), floor: 1.2, high: 4.0, leaf: [0, 6.9, 2.6, 3.7, 1.2], stair: [0, 9.93] },
  ysc_rangers_hall: { poly: rect(-6.1, -5.7, 6.1, 3.9), floor: 0.12, high: 4.5, leaf: [0, 5.4, 3.0, 4.0, 0], slab: [-7.2, -6.2, 7.2, 4.3], clear: true },
  swamp_dome_hall: { poly: oct(0, 0, 5.6), floor: 3.22, high: 2.8, leaf: [0, 7.14, 1.7, 2.2, 3.1], stair: [0, 11.3] },
  swamp_tavern_dome: { poly: oct(0, 0, 4.9), floor: 3.12, high: 2.6, leaf: [0, 6.34, 1.6, 2.2, 3.0], stair: [0, 10.3], out: [[-4.35, 3.13, 2.3, -2.75, 4.6, 3.95]] },
  swamp_pod_hut: { poly: oct(0, 0, 2.45), floor: 2.72, high: 2.2, leaf: [0, 3.66, 1.1, 2.15, 2.6], stair: [0, 7.1] },
  swamp_vault_pod: { poly: rect(-2.0, -4.1, 2.0, 3.6), floor: 2.47, high: 2.4, leaf: [0, 5.24, 1.05, 2.12, 2.45], stair: [0, 8.72] },
  swamp_shack_a: { poly: rect(-3.5, -3.0, 3.5, 2.15), floor: 2.32, high: 2.3, leaf: [0.6, 2.45, 1.05, 2.12, 2.3], stair: [0, 6.65] },
  swamp_shack_b: { poly: rect(-4.1, -3.05, 1.0, 2.3), floor: 2.42, high: 2.5, leaf: [-1.15, 2.6, 1.1, 2.12, 2.4], stair: [0, 6.96] },
  swamp_workshop: { poly: rect(-4.8, -3.3, 4.8, 2.45), floor: 2.52, high: 2.6, leaf: [2.4, 2.75, 1.35, 2.05, 2.5], stair: [0, 7.2] },
  swamp_storehouse: { poly: rect(-4.0, -3.6, 4.0, 3.2), floor: 0.92, high: 4.0, leaf: [0, 4.0, 1.35, 2.1, 0.9], stair: [0, 5.24] },
  swamp_patchwork_outpost: { poly: rect(-4.5, -3.5, 3.3, 1.0), floor: 2.57, high: 2.4, leaf: [-1.8, 1.52, 1.15, 2.05, 2.55], stair: [-2.2, 7.93] },
  swamp_ribbed_rotunda: { poly: oct(0, 0, 6.6), floor: 1.7, high: 3.0, leaf: [0, 8.48, 1.75, 2.35, 1.65], stair: [0, 10.85], out: [[-6.5, 3.2, -3.5, 6.5, 3.7, 3.5], [-3.5, 3.2, -6.5, 3.5, 3.7, 6.5], [-0.9, 3.2, 6.4, 0.9, 4.0, 8.2]] }
};
/* what a use is furnished as: [kits/interiors programme, furniture culture] */
const USE = { home: ['scrap_home', 'yuni-poor'], shop: ['shop', 'yuni-common'], 'tube market': ['shop', 'yuni-common'], store: ['store', 'scrap'], works: ['workshop', 'scrap'], tavern: ['big_tavern', 'yuni-common'],
  'town hall': ['town_hall', 'yuni-common'], 'caravan hall': ['caravan_hall', 'yuni-common'], "breakers' lodge": ['breakers_lodge', 'scrap'], waypost: ['geo_assay', 'geomancer'] };
const POST = { ysc_rangers_hall: ['ranger_hall', 'yuni-common'], ysc_barracks: ['ranger_barracks', 'yuni-common'], swamp_workshop: ['workshop', 'scrap'], swamp_storehouse: ['store', 'scrap'] };
const WEALTH = { ysc_drum_house: 0.8, ysc_plate_house: 0.45, ysc_egg_cluster: 0.3, ysc_egg_hut: 0.25, ysc_waypost: 0.8, ysc_rangers_hall: 0.6, ysc_vault_hall: 0.55, swamp_dome_hall: 0.6, ysc_arcade_shop: 0.4 };
const BEDS = { ysc_egg_hut: 2, ysc_egg_cluster: 2, ysc_plate_house: 3, ysc_drum_house: 3, swamp_pod_hut: 1, swamp_shack_a: 2, swamp_shack_b: 2, swamp_vault_pod: 2, swamp_patchwork_outpost: 3 };

/* a piece's room: its key, `~1` for a variant whose door is elsewhere, and its use. null: no room (a wall, a tower, an open shed) */
const shape = p => S[p.key + '~' + p.v] ? p.key + '~' + p.v : S[p.key] ? p.key : null;
const kindOf = p => p.use === 'ranger post' ? POST[p.key] : USE[p.use];
const roomKey = p => shape(p) && kindOf(p) ? shape(p) + ':' + kindOf(p)[0] : null;

function frame(k) {
  const s = S[k], [x, z, w, h, foot] = s.leaf, xs = s.poly.map(q => q[0]), zs = s.poly.map(q => q[1]), box = [Math.min(...xs), Math.min(...zs), Math.max(...xs), Math.max(...zs)];
  const cuts = [[x - w / 2, Math.max(foot, s.slab ? -0.05 : s.floor + 0.01), box[3] - 0.12, x + w / 2, foot + h, z + 0.34]];
  if (foot < s.floor - 0.05) cuts.push([x - w / 2, foot + 0.02, z - 0.3, x + w / 2, foot + h, z + 0.34]);                /* the leaf stands lower than the room's floor */
  if (s.clear) cuts.push([box[0] - 0.1, s.floor, box[1] - 0.1, box[2] + 0.1, s.floor + 4.6, box[3] + 0.1]);              /* the mud's top, which closed the room at head height */
  if (s.out) cuts.push(...s.out);
  return { box, poly: s.poly, floor: s.floor, ceil: s.floor + s.high, open: true, door: { x, z: box[3], w, h, side: '+z', out: [x, z], foot, stair: s.stair ? [s.stair[0], s.stair[1], s.stair[1] - foot * 1.15 - 0.3] : [x, z + 0.9, z + 0.9], way: s.way || [] }, outer: box, cuts, slab: s.slab || null, leaves: w > 2 ? 2 : 1 };
}

function placer() {
  const py = (code, args) => cp.execFileSync('python3', ['-c', code].concat(args), { encoding: 'utf8', maxBuffer: 256 << 20, stdio: ['ignore', 'pipe', 'inherit'], env: Object.assign({}, process.env, { PYTHONIOENCODING: 'utf-8' }) });
  const FURN = py('import sys; sys.path.insert(0, sys.argv[1]); import furniture_bundle as f; sys.stdout.write(f.bundle(sys.argv[2].split(","), harvested=True))', [path.join(ROOT, 'kits/catalog'), 'yuni,scrap,geomancer,nomad,eastabyss,generic,generic-goods']);
  const IXB = py('import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle as k; sys.stdout.write(k.bundle(["abyss"]))', [path.join(ROOT, 'kits/interiors')]);
  const PACK = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot/data/vehicles/catalog-props.glb.json'), 'utf8')).prototypes;
  const drawn = new Set(Object.keys(PACK).filter(k => k.endsWith('#0')).map(k => k.slice(0, -2)));
  const el = () => ({ style: {}, getContext: () => null, appendChild() {}, addEventListener() {}, setAttribute() {} });
  const ctx = { THREE: require(path.join(ROOT, 'kits/ancients/three.min.js')), Math, JSON, console: { log() {}, warn() {}, error: console.error }, performance: { now: () => 0 }, location: { search: '', hash: '' },
    document: { getElementById: el, createElement: el, body: el() }, navigator: { userAgent: 'node' }, Float32Array, Float64Array, Uint8Array, Uint8ClampedArray, Uint16Array, Uint32Array, Int32Array, Map, Set, WeakMap, Promise };
  ctx.globalThis = ctx.window = ctx.self = ctx; ctx.addEventListener = () => {}; vm.createContext(ctx);
  vm.runInContext(FURN, ctx); vm.runInContext(IXB, ctx);
  const IX = vm.runInContext('KratorInteriors', ctx), KF = vm.runInContext('KratorFurniture', ctx), base = IX.runtimeAdapter(KF, KF.batch());
  let list = null; const AD = Object.assign({}, base, { list: () => list || (list = base.list().filter(d => drawn.has(d.key))), lights: () => [] });
  return { IX, AD, PACK, furnishRoom: vm.runInContext('furnishRoom', ctx), ROOM: vm.runInContext('ROOM', ctx) };
}
module.exports = { S, shape, roomKey, frame, OUT };
if (require.main !== module) return;

const { IX, AD, PACK, furnishRoom, ROOM } = placer(), r3 = v => Math.round(v * 1000) / 1000;
/* a home here sleeps a household in its one room; the big rooms hold what their use needs, not one table */
const grow = (name, from, n, alias, extra) => { const P = IX.PROGRAMS[from]; IX.PROGRAMS[name] = Object.assign({}, P, { require: P.require.map(q => n[q.need] ? Object.assign({}, q, { n: n[q.need] }) : q), extra }); IX.KIND_ALIAS[name] = [from].concat(IX.KIND_ALIAS[from] || [], alias || []); };
grow('ranger_barracks', 'barracks', { beds: 12, rack: 2 }, [], 6); grow('caravan_hall', 'tavern', { table: 5, seats: 14 }, [], 14); grow('town_hall', 'hall', { table: 2, seats: 8 }, [], 7);
grow('breakers_lodge', 'dormitory', { beds: 10, chest: 3 }, [], 8); grow('big_tavern', 'tavern', { table: 3, seats: 8 }, [], 7); grow('ranger_hall', 'hall', { table: 2, seats: 6 }, ['guard'], 8);
for (const n of [1, 2, 3]) grow('scrap_home' + n, 'cottage', { bed: n }, ['living', 'dormitory'], 3);

function layout(key, sh, kind, culture, seed) {
  IX.clearRooms();
  const F = frame(sh), k0 = sh.split('~')[0], prog = kind === 'scrap_home' ? kind + BEDS[k0] : kind, D = F.door;
  const R = ROOM({ building: key, kind: prog, poly: F.poly, y: F.floor, h: F.ceil - F.floor, doors: [{ id: 'street', at: [D.x, D.z], w: D.w, to: 'street', swing: 'none' }],
    culture, wealth: WEALTH[k0] == null ? 0.2 : WEALTH[k0], id: key + '.' + seed, seed });
  let plan = null; for (const fallback of ['family', 'any']) { plan = furnishRoom(R, AD, { seed, fallback, cell: 0.1, agent: 0.25 }); if (!(plan.report.missing || []).length) break; }
  const pieces = plan.placements.map(p => ({ key: p.key, variant: p.variant | 0, x: r3(p.x), y: r3(p.y), z: r3(p.z), ry: r3(p.ry), w: r3(p.w), d: r3(p.d), h: r3(p.h), anchor: p.anchor, role: p.role }));
  const N = IX.life.nav({ rooms: [R], plans: [plan] }), routes = [], unrouted = [];
  for (const t of IX.life.targets(N)) { const r = IX.life.route(N, { street: 'street' }, t); if (!r || !r.ok) { unrouted.push(t.key + ': ' + (r && r.why)); continue; }
    const q = plan.placements.find(p => p.id === t.placement);
    routes.push({ to: t.key, act: t.type === 'bed' ? 'sleep' : t.final ? 'sit' : 'use', at: [q.x, q.y, q.z, q.ry, q.w, q.h, q.d].map(r3), pts: r.pts.filter(p => p.kind === 'door' || p.kind === 'walk').map(p => [r3(p.x), r3(p.z)]) }); }
  const audit = IX.audit(R, plan, AD);
  return { seed, pieces, routes, unrouted, missing: (plan.report.missing || []).map(m => m.need || (m.types || []).join('/')), fails: (audit.fails || []).map(f => typeof f === 'string' ? f : f.check || f.kind || JSON.stringify(f)) };
}
const plan = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot/kyrene_fall/darling.json'), 'utf8')), jobs = {};
for (const p of plan.pieces) { const k = roomKey(p); if (k && !jobs[k]) jobs[k] = [shape(p)].concat(kindOf(p)); }
const keys = Object.keys(jobs).sort(), arg = process.argv.find(a => a.startsWith('--part='));
if (arg) { const [i, n] = arg.slice(7).split('/').map(Number), out = {}; keys.forEach((k, q) => { if (q % n === i) { const [sh, kind, culture] = jobs[k]; out[k] = Object.assign({ kit: 'abyss-salvage', kind, culture }, frame(sh), { layouts: [] });
  for (let s = 1; s <= LAYOUTS; s++) out[k].layouts.push(layout(k, sh, kind, culture, s)); } }); process.stdout.write(JSON.stringify(out)); return; }
const N = Math.min(3, require('os').cpus().length), run = i => new Promise((ok, no) => cp.execFile(process.execPath, [__filename, '--part=' + i + '/' + N], { maxBuffer: 256 << 20 }, (e, o) => e ? no(e) : ok(JSON.parse(o))));
Promise.all([...Array(N)].map((_, i) => run(i))).then(parts => {
  const got = Object.assign({}, ...parts), rooms = {}; keys.forEach(k => { rooms[k] = got[k]; });
  let bad = 0, n = 0; for (const k in rooms) for (const L of rooms[k].layouts) { n += L.pieces.length; if (process.argv.includes('-v') && L.seed === 1) console.log(k, L.pieces.map(p => p.key).join(' '));
    if (L.missing.length || L.fails.length || L.unrouted.length) { bad++; console.log('  ' + k + '.' + L.seed, 'missing', L.missing.join(), 'fails', L.fails.join(), 'unrouted', L.unrouted.join()); } }
  const of = {}; plan.pieces.forEach(p => { const k = roomKey(p); if (k) of[p.key + '#' + p.v + '|' + p.use] = k; });
  const text = JSON.stringify({ version: 1, of, rooms }).replace(/\],"/g, '],\n"') + '\n';
  if (process.argv.includes('--check')) { const ok = fs.existsSync(OUT) && fs.readFileSync(OUT, 'utf8') === text; console.log(ok ? 'darling-rooms.json is current' : 'STALE darling-rooms.json'); process.exit(ok ? 0 : 1); }
  fs.writeFileSync(OUT, text); console.log(keys.length + ' rooms, ' + n + ' pieces of furniture in ' + LAYOUTS + ' layouts each; ' + bad + ' layouts short of something');
});
