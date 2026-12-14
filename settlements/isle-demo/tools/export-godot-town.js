// node settlements/isle-demo/tools/export-godot-town.js <Town|all> [--out godot/data] — a town of the isle demo for the
// Godot-native scenes (godot/kautoa.gd and its kin), read straight from the city page's [G data] half
// (dist/isle-city.plan.js), with no browser: the same plan the page draws (ISLE.city on the owner's site file), the same
// sim declaration (ISLE.simDeclare) and the same ground (ISLE.siteGround: WORLD.H in the town's frame with the owner's edits
// and the plan's terraces). Writes, for each town, godot/data/<town>/:
//   laid.json    format krator-laid-town: the frame, every lot (the kit, key, variant, footprint, height, footing), the wall's pieces (wall_pieces, so es_town draws no Esper wall),
//                the ways (simplified to 0.25 m), greens, gate_marks, districts, the vessels and the trade landing
//   sim.json     the town's sim places (frame-local: kind, people, door, activities, store, the lot), its goods' books at the
//                start, the routes and the other settlements (Valapo abstract when Kautoa is live, and the reverse)
//   ground.json, near.bin, mid.bin, wide.bin   the Esper ground format (godot/esper/es_ground.gd, krator-esper-ground v2):
//                rings centred on the frame's origin, heights over the town's sea (0), the sea one still water at 0
// and once, godot/data/isle-region/ (meta.json, height.f32): the region's far land from WORLD.H at 1 km, every town's far ring.
// Frame: metres east (x) and south (z) of the town's settlement point (its frame in the site file); y metres above the sea.
// Deterministic: the same build writes the same bytes. Build first (python3 build.py).
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const HERE = path.join(__dirname, '..'), ROOT = path.join(HERE, '..', '..'), PLAN = path.join(HERE, 'dist', 'isle-city.plan.js');
const argv = process.argv.slice(2), oi = argv.indexOf('--out');
const OUT = path.resolve(oi >= 0 ? argv[oi + 1] : path.join(ROOT, 'godot', 'data'));
const WANT = (argv.find((a, i) => !a.startsWith('--') && argv[i - 1] !== '--out') || 'Kautoa');
if (!fs.existsSync(PLAN) || fs.readFileSync(PLAN, 'utf8').startsWith('version https://git-lfs')) { console.log('dist/isle-city.plan.js is missing (python3 build.py)'); process.exit(1); }
global.window = global;
vm.runInThisContext(fs.readFileSync(PLAN, 'utf8'), { filename: 'isle-city.plan.js' });
ISLE.initWorld();

const KIT = { isk: 'islanders', izv: 'iziz-vernacular', cat: 'beast-riders' };
/* the catalog's buildings (kit 'cat') come from more than one Godot pack: the Beast Riders' own, and Mav's Refuge's and
   Girder's port pieces (godot/data/kits/kits-manifest.json says which pack holds a key) */
const MANIFEST = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'kits', 'kits-manifest.json'), 'utf8')).kits;
const packOf = l => { if (l.kit !== 'cat') return KIT[l.kit] || l.kit;
  for (const k of ['beast-riders', 'mavs-refuge', 'girder']) if (MANIFEST[k] && MANIFEST[k].pieces && MANIFEST[k].pieces[l.key]) return k;
  return 'beast-riders'; };
const r2 = v => Math.round(v * 100) / 100, r3 = v => Math.round(v * 1000) / 1000;
const rp = p => [r2(p[0]), r2(p[1])];
/* Douglas-Peucker on a polyline [[x, z], ...] */
function simplify(pts, tol) {
  if (pts.length < 3) return pts.map(rp);
  const keep = new Uint8Array(pts.length); keep[0] = keep[pts.length - 1] = 1;
  const st = [[0, pts.length - 1]];
  while (st.length) {
    const [a, b] = st.pop(); let dm = 0, im = -1;
    const ax = pts[a][0], az = pts[a][1], dx = pts[b][0] - ax, dz = pts[b][1] - az, L = Math.hypot(dx, dz) || 1e-9;
    for (let i = a + 1; i < b; i++) { const d = Math.abs((pts[i][0] - ax) * dz - (pts[i][1] - az) * dx) / L; if (d > dm) { dm = d; im = i; } }
    if (dm > tol) { keep[im] = 1; st.push([a, im], [im, b]); }
  }
  return pts.filter((p, i) => keep[i]).map(rp);
}
function f32(file, a) { fs.writeFileSync(file, Buffer.from(new Float32Array(a).buffer)); }
function minmax(a) { let lo = Infinity, hi = -Infinity; for (const v of a) { if (v < lo) lo = v; if (v > hi) hi = v; } return [r2(lo), r2(hi)]; }

/* the plans: every town the site file draws, as the city page and export-sim.js plan them */
const TOWNS = ISLE.TOWNS.filter(t => SITE_INIT.towns[t]);
const plans = TOWNS.map(town => {
  const S0 = SITE_INIT.towns[town], G = ISLE.siteGround(S0, ISLE.PROG[town]);
  return { town, S0, G, R: ISLE.city(town, { site: S0, ground: G, tags: KTAGS.create({ build: 'isle-demo:' + town }), dims: k => ISLE_DIMS[k] || null, vdims: k => ISLE_VDIMS[k] || null }) };
});
ISLE.simDeclare(plans);
const ex = ISLE.simExport();

/* ---------------------------------------------------------------- the region's far land (once) */
function region() {
  const dir = path.join(OUT, 'isle-region'); fs.mkdirSync(dir, { recursive: true });
  const RJ = JSON.parse(fs.readFileSync(path.join(ROOT, 'openworld', 'isle-demo', 'data', 'region.json'), 'utf8'));
  const F = RJ.frame, bp = F.box_px, step = 2, w = (bp[2] - bp[0]) * step + 1, h = (bp[3] - bp[1]) * step + 1, H = new Float32Array(w * h);
  /* heights over the Ring Sea: the sea's level from the first town's frame (every town of the isles stands on the one sea) */
  const sea = plans[0].S0.frame.sea;
  for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) {
    const x = (bp[0] + i / step - F.origin_px[0]) * F.m_per_px, z = (bp[1] + j / step - F.origin_px[1]) * F.m_per_px;
    H[j * w + i] = WORLD.H(x, z) - sea;
  }
  f32(path.join(dir, 'height.f32'), H);
  const mm = minmax(H);
  const meta = { region: 'isle-region', from: 'settlements/isle-demo/tools/export-godot-town.js', map: RJ.source,
    note: "the isle demo's region (openworld/isle-demo) from WORLD.H at 1 km, heights over the Ring Sea (0 m): the far ring of the isles' towns (godot/data/kautoa, valapo)",
    box_px: [bp[0], bp[1], bp[2], bp[3]], origin_px: F.origin_px, step, m_per_sample: F.m_per_px / step, size: [w, h], km: [(w - 1) * F.m_per_px / step / 1000, (h - 1) * F.m_per_px / step / 1000],
    height: { lo: mm[0], hi: mm[1] }, sea_m: r2(sea),
    f32: { file: 'height.f32', dtype: 'float32le', note: 'row-major, sample (i, j) at px (box_px[0] + i / step, box_px[1] + j / step)' },
    settlements: RJ.settlements.map(s => ({ name: s.name, px: [s.px, s.py], x: s.x, z: s.z })) };
  fs.writeFileSync(path.join(dir, 'meta.json'), JSON.stringify(meta, null, 1));
  return meta;
}

/* ---------------------------------------------------------------- a town */
function town(p, RM) {
  const { town, S0, G, R } = p, F = S0.frame, id = town.toLowerCase(), dir = path.join(OUT, id);
  fs.mkdirSync(dir, { recursive: true });
  const loc = (X, Z) => [r2(X - F.x), r2(Z - F.z)];
  /* lots: the plan's, the spurs' and the wall's pieces, each with its pack */
  const lotRec = l => {
    const o = { id: l.id, kit: packOf(l), key: l.key, v: l.v | 0, cls: l.cls, x: r2(l.x), z: r2(l.z), y: r2(l.y), ry: r3(l.ry), w: r2(l.w), d: r2(l.d), h: r2(l.h) };
    if (l.role) o.role = l.role; if (l.name) o.name = l.name; if (l.district) o.district = String(l.district).trim();
    if (l.wealth != null) o.wealth = r2(l.wealth); if (l.drop != null) o.drop = r2(l.drop);
    if (l.terrace) o.terrace = { y: r2(l.terrace.y) }; if (l.shore) o.shore = true; if (l.harbour) o.harbour = String(l.harbour).trim();
    if (l.yard) o.yard = { c: rp(l.yard.c), u: [r3(l.yard.u[0]), r3(l.yard.u[1])], hw: r2(l.yard.hw), hd: r2(l.yard.hd) };
    if (l.tag) o.tag = l.tag;
    return o;
  };
  const lots = R.lots.filter(l => l.died == null).map(lotRec);
  (R.spurs || []).forEach(s => (s.lots || []).forEach(l => lots.push(Object.assign(lotRec(l), { spur: s.id }))));
  const wall = (R.wall || []).map(lotRec);
  const pl = R.plan || R;
  const ways = (pl.ways || []).filter(w => w.pts && w.pts.length > 1).map(w => ({ id: w.id, cls: w.cls, w: r2(w.w), tag: w.tag || null, closed: !!w.closed, pts: simplify(w.pts, 0.25) }));
  (R.spurs || []).forEach(s => { if (s.lane && s.lane.length > 1) ways.push({ id: s.id, cls: 'spur', w: 4, tag: s.root || null, closed: false, pts: simplify(s.lane, 0.25) }); });
  const greens = (pl.greens || []).map(g => ({ id: g.id, kind: g.kind, district: g.district || null, poly: g.poly.map(rp) }));
  const vessels = (R.vessels || []).map(v => ({ id: v.id, key: v.key, x: r2(v.x), z: r2(v.z), heading: r3(v.heading), L: v.L, B: v.B, H: v.H, use: v.use || null, harbour: v.harbour ? String(v.harbour).trim() : null }));
  const landings = (R.landings || []).map(L => ({ id: L.id, kind: L.kind, quay: L.quay, x: r2(L.x), z: r2(L.z), berths: (L.berths || []).map(b => ({ id: b.id, key: b.key, x: r2(b.x), z: r2(b.z), heading: r3(b.heading), L: b.L, B: b.B, H: b.H })) }));
  const wr = pl.wallRec || null;
  const laid = { format: 'krator-laid-town', version: 1, from: 'settlements/isle-demo/tools/export-godot-town.js (ISLE.city on site/isle-site.json)',
    town, frame: { x: F.x, z: F.z, sea: F.sea, note: "metres east (x) and south (z) of the town's settlement point; y metres above the Ring Sea (0)" },
    packs: [...new Set(lots.concat(wall).map(l => l.kit))].sort(),
    census: { lots: lots.length, wall: wall.length, byCls: lots.reduce((a, l) => (a[l.cls] = (a[l.cls] || 0) + 1, a), {}) },
    districts: (R.districts || []).map(d => ({ id: d.id, name: String(d.name || '').trim(), type: d.type, role: d.role, poly: (d.poly || []).map(rp) })),
    gate_marks: (pl.gates || []).map(g => ({ x: r2(g.p[0]), z: r2(g.p[1]), name: g.dir })),
    wall_line: wr ? { line: wr.line.map(rp), nodes: (wr.nodes || []).map(n => ({ kind: n.kind, name: n.name || null, x: r2(n.x), z: r2(n.z), ry: r3(n.ry || 0) })) } : null,
    lots, wall_pieces: wall, ways, greens, vessels, landings };
  fs.writeFileSync(path.join(dir, 'laid.json'), JSON.stringify(laid));

  /* the sim: this town's places, frame-local; the books at the start; routes; the other towns as they are declared */
  const places = ex.places.filter(q => q.settlement === id).map(q => {
    const [x, z] = loc(q.x, q.z), o = { id: q.id, name: q.name, kind: q.kind, x, z, y: r2(q.y - F.sea), ry: r3(q.ry || 0) };
    if (q.door) { const [dx, dz] = loc(q.door.x, q.door.z); o.door = { x: dx, z: dz, y: r2(q.door.y - F.sea) }; }
    ['activities', 'indoor', 'people', 'cls', 'rentBeds', 'store', 'layer', 'wander'].forEach(k => { if (q[k] != null) o[k] = q[k]; });
    if (q.tags) o.tags = q.tags;
    return o;
  });
  const S = ex.settlements.find(s => s.id === id);
  const sim = { format: 'krator-isle-town-sim', version: 1, from: 'ISLE.simDeclare + ISLE.simExport (settlements/isle-demo/src/50-isle-export.js)', town,
    settlement: S ? { id: S.id, people: S.people, workers: S.workers, level: S.level, warehouses: S.warehouses, sites: S.sites, carts: S.carts, goods: S.goods } : null,
    others: ex.settlements.filter(s => s.id !== id).map(s => ({ id: s.id, people: s.people, workers: s.workers, level: s.level, frame: s.frame, goods: s.goods })),
    routes: ex.routes, buyers: ex.buyers || [], roles: ex.roles, places };
  fs.writeFileSync(path.join(dir, 'sim.json'), JSON.stringify(sim));

  /* the ground: near (the plan's own grid, 4 m), mid (32 m), wide (160 m), centred on the frame's origin */
  const seaOf = (x, z) => WORLD.H(F.x + x, F.z + z) - F.sea;
  const inG = (x, z) => Math.abs(x) < G.half - G.cell && Math.abs(z) < G.half - G.cell;
  const ring = (n, cell, half, fine) => { const a = new Float32Array(n * n);
    for (let j = 0; j < n; j++) for (let i = 0; i < n; i++) { const x = -half + i * cell, z = -half + j * cell; a[j * n + i] = fine && inG(x, z) ? G.h(x, z) : seaOf(x, z); }
    return a; };
  const NR = { n: 1201, cell: 4, half: 2400 }, MR = { n: 601, cell: 32, half: 9600 }, WR = { n: 501, cell: 160, half: 40000 };
  /* the near ring must hold every lot: widen it (in whole cells) when the town reaches past 2,400 m */
  let reach = 0; lots.concat(wall).forEach(l => { reach = Math.max(reach, Math.abs(l.x) + l.w, Math.abs(l.z) + l.d); });
  if (reach > NR.half - 200) { NR.half = Math.ceil((reach + 200) / 400) * 400; NR.n = NR.half * 2 / NR.cell + 1; }
  const near = ring(NR.n, NR.cell, NR.half, true), mid = ring(MR.n, MR.cell, MR.half, true), wide = ring(WR.n, WR.cell, WR.half, false);
  f32(path.join(dir, 'near.bin'), near); f32(path.join(dir, 'mid.bin'), mid); f32(path.join(dir, 'wide.bin'), wide);
  /* the seam: the near ring against the plan's grid at every lot (0 by construction), and the mid against the near at its edge */
  let townErr = 0; lots.forEach(l => { const i = Math.round((l.x + NR.half) / NR.cell), j = Math.round((l.z + NR.half) / NR.cell);
    townErr = Math.max(townErr, Math.abs(near[j * NR.n + i] - G.h(-NR.half + i * NR.cell, -NR.half + j * NR.cell))); });
  const px = [r2(RM.origin_px[0] + F.x / 2000), r2(RM.origin_px[1] + F.z / 2000)];
  const ground = { format: 'krator-esper-ground', version: 2, site: id, from: 'settlements/isle-demo/tools/export-godot-town.js',
    px, m_per_px: 2000, datum_m: 0, frame: "metres east (x) and south (z) of " + town + "'s settlement point; y metres above the Ring Sea; Godot -Z is north",
    near: Object.assign({ file: 'near.bin', dtype: 'float32le', min: minmax(near)[0], max: minmax(near)[1] }, NR),
    mid: Object.assign({ file: 'mid.bin', dtype: 'float32le', min: minmax(mid)[0], max: minmax(mid)[1] }, MR),
    wide: Object.assign({ file: 'wide.bin', dtype: 'float32le', min: minmax(wide)[0], max: minmax(wide)[1] }, WR),
    region: 'res://data/isle-region/',
    ground: { kind: "the isle demo's ground: WORLD.H in the town's frame with the owner's edits and the plan's terraces (ISLE.siteGround) to " + G.half + ' m, WORLD.H beyond', grid_cell: G.cell, town_err_m: r3(townErr) },
    mesh: { diagonal: 'adaptive' },
    sea: { level: 0, note: 'the Ring Sea round the isles, one level' },
    lakes: [{ id: id + '.sea', kind: 'sea', level: 0, x: 0, z: 0, box: [-80000, -80000, 80000, 80000], note: 'the Ring Sea: one still water over the far ring; the ground above 0 m is the shore' }],
    /* the isle's own ground (the owner, 2026-12-13: grass in the town): lush grass on the gentle ground (the slot Esper's dune
       sand takes), turf on the rest, granite and scree on the steep; without it es_ground.gd falls back to the Sahara's set */
    layers: { dir: 'res://data/ground_layers/', slots: { grass_lush: 'tex_sand', turf_native: 'tex_base', rock_granite: 'tex_rock', gravel_scree: 'tex_scree' } } };
  fs.writeFileSync(path.join(dir, 'ground.json'), JSON.stringify(ground, null, 1));
  const kb = f => (fs.statSync(path.join(dir, f)).size / 1024 | 0) + ' KB';
  console.log(town + ': ' + lots.length + ' lots, ' + wall.length + ' wall pieces, ' + ways.length + ' ways, ' + vessels.length + ' vessels, ' + places.length + ' places; laid.json ' + kb('laid.json') +
    ', sim.json ' + kb('sim.json') + '; near ' + NR.n + ' x ' + NR.cell + ' m (half ' + NR.half + '), town_err ' + r3(townErr) + ' m');
}

const RM = region();
console.log('isle-region: ' + RM.size.join(' x ') + ' at ' + RM.m_per_sample + ' m, ' + RM.height.lo + '..' + RM.height.hi + ' m');
plans.filter(p => WANT === 'all' || p.town.toLowerCase() === WANT.toLowerCase()).forEach(p => town(p, RM));
