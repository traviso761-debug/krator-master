/* core/hamlet/rooms/bake_rooms.js: the village houses' rooms FURNISHED, once, for every host (the Longsong page, the
   open world's page, the Oidong valley and the open world in Godot).

     node core/hamlet/rooms/bake_rooms.js            # writes rooms.json here and godot/data/hamlet-rooms/rooms.json
     node core/hamlet/rooms/bake_rooms.js --check    # exit 1 when either file differs from a fresh bake
     node core/hamlet/rooms/bake_rooms.js --out F    # a trial bake: writes F alone (any other argument is refused)

   Each house kind's ground storey (kit-rooms.json: kit_rooms.py from the kit packs) is a ROOM() in the house's own frame
   (origin at its plot centre on the ground, +z its front), furnished by kits/interiors' placer (furnishRoom) over the catalog
   (kits/catalog's furniture bundle through the runtime adapter): LAYOUTS seeded layouts a kind, a house picking one by its
   own id. Only pieces Godot's catalog pack draws are offered (godot/data/vehicles/catalog-props.glb.json), so the two
   engines draw the same rooms. Each layout carries its WALK: the placer's own nav (IX.life: every usable piece's target,
   routed from the street door over the room's walk grid, smoothed), the routes as polylines in the house's frame.

   rooms.json: { version, kit (a hash of what decides it), rooms: { key: { kit, open, kind, culture, wealth, box, floor, ceil,
     door, outer, layouts: [ { seed, pieces: [{ key, variant, seed, x, y, z, ry, w, d, h, anchor, role }],
     routes: [{ to: piece key, pts: [[x, z], ...] }] (the door first), targets, unrouted, missing, fails } ] } } }
   Plain data: what a host does with it is core/hamlet/rooms/README.md. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm'), cp = require('child_process'), crypto = require('crypto');
const HERE = __dirname, ROOT = path.join(HERE, '..', '..', '..');
const ARGV = process.argv.slice(2), TRIAL = ARGV[0] === '--out' && ARGV.length === 2 ? path.resolve(ARGV[1]) : null;
if (ARGV.length && !TRIAL && !(ARGV.length === 1 && ARGV[0] === '--check')) {
  console.error('bake_rooms: only --check or --out FILE (nothing written): ' + ARGV.join(' ')); process.exit(2); }
const OUT = TRIAL ? [TRIAL] : [path.join(HERE, 'rooms.json'), path.join(ROOT, 'godot', 'data', 'hamlet-rooms', 'rooms.json')];
const LAYOUTS = 3;
/* the furniture cultures: the Longsong page's (settlements/longsong/build.py FURN_CULTURES) and the Qiblai kit's */
const CULTURES = ['xanadu', 'eastabyss', 'generic', 'generic-goods', 'qiblai'];
/* what each house kind's ground storey is (kits/interiors IX.PROGRAMS) and how well off; a kind not here is a cottage */
const KIND = {
  xa_smithy: 'smithy', qb_workshop: 'workshop', xa_workshop: 'workshop', qb_weaver: 'workshop', xa_loom_house: 'workshop',
  xa_reeling_house: 'workshop', xa_dye_works: 'workshop', xa_saffron_house: 'workshop', xa_tea_factory: 'workshop',
  xa_sorting_shed: 'workshop', xa_boatshed: 'workshop', xa_net_loft: 'workshop', qb_bakery: 'kitchen', xa_dairy: 'kitchen',
  qb_butcher: 'shop', xa_shops: 'shop', qb_brewhouse: 'tavern', xa_teahouse: 'tavern', qb_granary: 'store', xa_warehouse: 'store',
  xa_watch: 'barracks', xa_temple: 'shrine', qb_gate_temple: 'shrine', qb_wheel_house: 'shrine'
};
const WEALTH = k => /poor/.test(k) ? 0.2 : /rich|corner|temple/.test(k) ? 0.7 : /mid/.test(k) ? 0.5 : 0.4;

const py = (code, args) => {
  for (const exe of [process.env.PYTHON, 'python3', 'python'].filter(Boolean)) {
    try { return cp.execFileSync(exe, ['-c', code].concat(args), { encoding: 'utf8', maxBuffer: 256 << 20, stdio: ['ignore', 'pipe', 'inherit'], env: Object.assign({}, process.env, { PYTHONIOENCODING: 'utf-8' }) }); }
    catch (e) { /* the next name */ }
  }
  throw new Error('bake_rooms: no python to seal the bundles');
};
const FURN = py('import sys; sys.path.insert(0, sys.argv[1]); import furniture_bundle as f; sys.stdout.write(f.bundle(sys.argv[2].split(","), harvested=True))',
  [path.join(ROOT, 'kits', 'catalog'), CULTURES.join(',')]);
const IXB = py('import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle as k; sys.stdout.write(k.bundle(["xanadu"]))', [path.join(ROOT, 'kits', 'interiors')]);
const ROOMS = JSON.parse(fs.readFileSync(path.join(HERE, 'kit-rooms.json'), 'utf8')).rooms;
const PACK = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'vehicles', 'catalog-props.glb.json'), 'utf8')).prototypes;
const DRAWN = new Set(Object.keys(PACK).filter(k => k.endsWith('#0')).map(k => k.slice(0, -2)));

/* the page's world in a fresh context: three.js r128, a document that draws nothing */
const THREE = require(path.join(ROOT, 'kits', 'ancients', 'three.min.js'));
const el = () => ({ style: {}, getContext: () => null, appendChild() {}, addEventListener() {}, setAttribute() {} });
const ctx = { THREE, Math, JSON, console: { log() {}, warn() {}, error: console.error }, performance: { now: () => 0 },
  location: { search: '', hash: '' }, document: { getElementById: el, createElement: el, body: el() }, navigator: { userAgent: 'node' },
  Float32Array, Float64Array, Uint8Array, Uint8ClampedArray, Uint16Array, Uint32Array, Int32Array, Map, Set, WeakMap, Promise };
ctx.globalThis = ctx; ctx.window = ctx; ctx.self = ctx; ctx.addEventListener = () => {};
vm.createContext(ctx);
vm.runInContext(FURN, ctx, { filename: 'furniture_bundle.py' });
vm.runInContext(IXB, ctx, { filename: 'kit_bundle.py' });
const IX = vm.runInContext('KratorInteriors', ctx), KF = vm.runInContext('KratorFurniture', ctx);
const furnishRoom = vm.runInContext('furnishRoom', ctx), ROOM = vm.runInContext('ROOM', ctx);

/* the runtime adapter (kits/interiors/adapters/runtime-adapter.js), offering only what Godot's pack draws; lights stay out
   (the hosts light a room from the kit's own fixtures) */
const base = IX.runtimeAdapter(KF, KF.batch());
const AD = Object.assign({}, base, {
  list: (() => { let c = null; return () => c || (c = base.list().filter(d => DRAWN.has(d.key))); })(),
  lights: () => []
});
/* a home's hearth warms and cooks for a family: the placer takes any stove or brazier for it, so a home is not offered the
   ones that do neither (an incense censer, a smokehouse's trays) or belong to a trade (a bakery's oven, forge, kiln) */
const NOT_HOME = /censer|smoke_rack|bread_oven|forge|kiln|furnace|beacon|fire_basket/;
const HOME_AD = Object.assign({}, AD, { list: (() => { let c = null; return () => c || (c = AD.list().filter(d => !NOT_HOME.test(d.key))); })() });

const ALL_AD = AD;
const r3 = v => Math.round(v * 1000) / 1000;
function layout(key, R0, seed) {
  const AD = (KIND[key] || 'cottage') === 'cottage' ? HOME_AD : ALL_AD;
  IX.clearRooms();
  const [x0, z0, x1, z1] = R0.box, d = R0.door;
  const R = ROOM({ building: key, kind: KIND[key] || 'cottage', poly: [[x0, z0], [x1, z0], [x1, z1], [x0, z1]], y: R0.floor, h: R0.ceil - R0.floor,
    doors: [{ id: 'street', at: [d.x, d.z], w: d.w, to: 'street', swing: 'none' }], culture: R0.kit, wealth: WEALTH(key),
    id: key + '.' + seed, seed });
  /* the culture's family first; a room it cannot furnish (no counter in the Xanadu chain for a tavern or a shop) from any */
  let plan = furnishRoom(R, AD, { seed, fallback: 'family', cell: 0.1, agent: 0.25 });
  if ((plan.report.missing || []).length) plan = furnishRoom(R, AD, { seed, fallback: 'any', cell: 0.1, agent: 0.25 });
  const pieces = plan.placements.map(p => ({ key: p.key, variant: p.variant | 0, seed: p.seed, x: r3(p.x), y: r3(p.y), z: r3(p.z), ry: r3(p.ry),
    w: r3(p.w), d: r3(p.d), h: r3(p.h), anchor: p.anchor, role: p.role }));
  /* THE WALK: the life layer's nav over this room (its grid as the placer kept it), every target routed from the street door */
  const N = IX.life.nav({ rooms: [R], plans: [plan] }), T = IX.life.targets(N), routes = [], unrouted = [];
  for (const t of T) {
    const r = IX.life.route(N, { street: 'street' }, t);
    if (!r || !r.ok) { unrouted.push(t.key + ': ' + (r && r.why)); continue; }
    /* from the door to where the piece is used (a seat's last step onto it is the host's: `use` points are left out) */
    routes.push({ to: t.key, pts: r.pts.filter(p => p.kind === 'door' || p.kind === 'walk').map(p => [r3(p.x), r3(p.z)]) });
  }
  const audit = IX.audit(R, plan, AD);
  return { seed, pieces, routes, targets: T.length, unrouted, missing: (plan.report.missing || []).map(m => m.need || (m.types || []).join('/')),
    fails: (audit.fails || []).map(f => typeof f === 'string' ? f : (f.check || f.kind || JSON.stringify(f))) };
}

/* THE SET FORM (kit_rooms.py: the Singing Gjar's chapel and chapter house): the Xanadu interior set's item instantiated as
   the hollow packs cut it (seed 0, in the lot's frame), every room furnished by its own program (the set's room kinds), the
   nav over all of them with the set's stairs, every target routed from the street doors the kit draws (the main one first).
   A piece carries its room's id; a route's points are [x, y, z] (it climbs the stairs). */
function setLayout(key, R0, seed) {
  IX.clearRooms();
  const it = IX.sets.byName.xanadu.items.find(i => i.key === key);
  const inst = IX.sets.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' });
  const short = id => String(id).replace(/^local\./, '').split('.').slice(1).join('.');
  const plans = [], pieces = [], missing = [], fails = [];
  for (const R of inst.rooms) {
    let plan = furnishRoom(R, AD, { seed, fallback: 'family', cell: 0.1, agent: 0.25 });
    if ((plan.report.missing || []).length) plan = furnishRoom(R, AD, { seed, fallback: 'any', cell: 0.1, agent: 0.25 });
    plans.push(plan);
    for (const p of plan.placements) pieces.push({ key: p.key, variant: p.variant | 0, seed: p.seed, x: r3(p.x), y: r3(p.y), z: r3(p.z), ry: r3(p.ry),
      w: r3(p.w), d: r3(p.d), h: r3(p.h), anchor: p.anchor, role: p.role, room: short(R.id) });
    for (const m of (plan.report.missing || [])) missing.push(short(R.id) + ': ' + (m.need || (m.types || []).join('/')));
    const audit = IX.audit(R, plan, AD);
    for (const f of (audit.fails || [])) fails.push(short(R.id) + ': ' + (typeof f === 'string' ? f : (f.check || f.kind || JSON.stringify(f))));
  }
  /* the street doors the kit draws a door for (kit_rooms.py keeps them, the main room's first) */
  const kept = [];
  for (const Rm of R0.rooms) for (const d of Rm.doors) if (d.to === 'street') kept.push([Rm.id === R0.main ? 0 : 1, d.x, d.z]);
  kept.sort((a, b) => a[0] - b[0]);
  const SD = [];
  for (const k of kept) for (const R of inst.rooms) for (const d of (R.doors || [])) if (d.to === 'street' && Math.abs(d.at[0] - k[1]) < 0.01 && Math.abs(d.at[1] - k[2]) < 0.01 && !SD.includes(d.id)) SD.push(d.id);
  const N = IX.life.nav({ rooms: inst.rooms, plans, stairs: [].concat(...inst.buildings.map(B => B.stairs || [])) }), T = IX.life.targets(N), routes = [], unrouted = [];
  for (const t of T) {
    let r = null;
    for (const sd of SD) { r = IX.life.route(N, { street: sd }, t); if (r && r.ok) break; }
    if (!r || !r.ok) { unrouted.push(t.key + ': ' + (r && r.why)); continue; }
    routes.push({ to: t.key, room: short(t.room), pts: r.pts.filter(p => p.kind === 'door' || p.kind === 'walk' || p.kind === 'stair').map(p => [r3(p.x), r3(p.y), r3(p.z)]) });
  }
  return { seed, pieces, routes, targets: T.length, unrouted, missing, fails };
}

const out = { version: 1, kit: '', rooms: {} };
for (const key of Object.keys(ROOMS).sort()) {
  const R0 = ROOMS[key];
  const e = Object.assign({}, R0, { kind: R0.set ? 'set' : KIND[key] || 'cottage', culture: R0.kit, wealth: WEALTH(key), layouts: [] });
  for (let s = 1; s <= LAYOUTS; s++) e.layouts.push(R0.set ? setLayout(key, R0, s) : layout(key, R0, s));
  out.rooms[key] = e;
}
out.kit = crypto.createHash('sha1').update(FURN + IXB + JSON.stringify(ROOMS) + fs.readFileSync(__filename, 'utf8').replace(/\r\n/g, '\n')).digest('hex').slice(0, 12);
const text = JSON.stringify(out, null, 0).replace(/\],"/g, '],\n"') + '\n';
if (process.argv.includes('--check')) {
  const stale = OUT.filter(p => !fs.existsSync(p) || fs.readFileSync(p, 'utf8') !== text);
  console.log(stale.length ? 'STALE ' + stale.map(p => path.relative(ROOT, p)).join(', ') : 'rooms.json is current');
  process.exit(stale.length ? 1 : 0);
}
for (const p of OUT) { fs.mkdirSync(path.dirname(p), { recursive: true }); fs.writeFileSync(p, text); }
let n = 0, pcs = 0, rts = 0, miss = 0, fails = 0, unr = 0;
for (const k in out.rooms) for (const L of out.rooms[k].layouts) {
  n++; pcs += L.pieces.length; rts += L.routes.length; miss += L.missing.length; fails += L.fails.length; unr += L.unrouted.length;
  if (L.missing.length || L.fails.length || L.unrouted.length) console.log('  %s.%d: missing [%s] fails [%s] unrouted [%s]', k, L.seed, L.missing, L.fails, L.unrouted);
}
console.log('rooms.json: %d kinds, %d layouts, %d pieces, %d routes (%d unrouted); %d required pieces missing, %d audit fails (kit %s)',
  Object.keys(out.rooms).length, n, pcs, rts, unr, miss, fails, out.kit);
