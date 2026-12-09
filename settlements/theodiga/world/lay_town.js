/* node settlements/theodiga/world/lay_town.js [--search] [--out godot/data/theodiga/town-laid.json]
   [G data] THEODIGA TODAY'S TOWN ON THE REAL GROUND (the owner, 2026-12-08: option A+, the east bench and a terrace at crest
   level). The town is src/40-th-town.js unchanged: TH_TOWN.make lays it out on core/city in its own frame (the page's dam frame,
   the rim's plateau x 352..1240, z -326..326), and this bake sets that frame down on the east bench as a rigid placement (a
   centre and a turn), feeding make() the bench's real ground through it (godot/tools/theodiga_town_ground.gd samples the
   region's height_at in the world dam frame: town-ground.json/.bin). So the streets, the quarters, the census and the economy
   are the page's, and every lot stands on the ground Godot draws. The page's west edge (its rim, Gate Square and the Warden's
   House at the Stair of Descent's head) becomes the bench's lip over the gorge and the head of the descent; Gate Square proper,
   the Warden's House and the hostels go on the crest terrace (xs01's ground cut).
   --search tries placements (centre on a 20 m grid, turn -30..30 in 5 degree steps) and prints the best by buildable land
   inside the town's zone (slope under core/city's maxSlope 0.22, no water); without it the PLACE below is used.
   Writes the records in the world dam frame (x east from the axis, z downstream, y up from the dam's foot), world metres. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
global.window = global;
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), {filename: f});
['core/rand/08-core-rand.js', 'core/space/20-core-space.js'].forEach(load);
fs.readdirSync(path.join(ROOT, 'core', 'city')).filter(f => /^\d\d-city-.*\.js$/.test(f) && !/host/.test(f)).sort().forEach(f => load('core/city/' + f));
['kits/crops/src/10-crop-core.js', 'kits/crops/src/20-crop-records.js', 'kits/crops/src/40-crop-query.js', 'settlements/theodiga/src/40-th-town.js'].forEach(load);
const DIMS = {};
const QBF = fs.readdirSync(path.join(ROOT, 'kits', 'qiblai', 'src')).filter(f => /^89q.*\.js$/.test(f)).map(f => 'kits/qiblai/src/' + f);
for (const f of ['kits/xanadu/src/87u-xs-build.js', 'kits/xanadu/src/87v-xs-poor.js'].concat(QBF))
  for (const m of fs.readFileSync(path.join(ROOT, f), 'utf8').matchAll(/(?:XA|QB)\.def\(\{\s*key:'((?:xa_scrap|qb)_[a-z_]+)'.*?,w:([\d.]+),d:([\d.]+),h:([\d.]+)/g)) DIMS[m[1]] = {w: +m[2], d: +m[3], h: +m[4]};
const dims = (k, v) => DIMS[k] ? {key: k, v: v || 0, w: DIMS[k].w, d: DIMS[k].d, h: DIMS[k].h} : null;

/* the ground: the world dam frame's heightfield (decimetres over the foot), bilinear; NaN off the grid or where there is none */
const G = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'theodiga', 'town-ground.json'), 'utf8'));
const GB = fs.readFileSync(path.join(ROOT, 'godot', 'data', 'theodiga', 'town-ground.bin'));
const gAt = (ix, iz) => { const q = GB.readInt16LE((iz * G.nx + ix) * 2); return q === -32768 ? NaN : q / 10; };
function H(x, z) {
  const fx = (x - G.x0) / G.step, fz = (z - G.z0) / G.step, ix = Math.floor(fx), iz = Math.floor(fz);
  if (ix < 0 || iz < 0 || ix >= G.nx - 1 || iz >= G.nz - 1) return NaN;
  const tx = fx - ix, tz = fz - iz;
  return (gAt(ix, iz) * (1 - tx) + gAt(ix + 1, iz) * tx) * (1 - tz) + (gAt(ix, iz + 1) * (1 - tx) + gAt(ix + 1, iz + 1) * tx) * tz;
}

/* the placement: the town's frame (the page's dam frame) to the world dam frame, about the town's centre TH_TOWN.C */
const C = TH_TOWN.C;
const placer = P => { const a = P.ry, c = Math.cos(a), s = Math.sin(a);
  return {P, pt: (x, z) => { const dx = x - C[0], dz = z - C[1]; return [P.x + dx * c + dz * s, P.z - dx * s + dz * c]; }, ry: r => r + a}; };
/* the zone the town needs (its build zone and the farm corridor and fields: the page's site box less nothing) sampled on 10 m */
const Z = TH_TOWN.ZONE;
function score(T) {
  let ok = 0, n = 0, wet = 0;
  for (let x = Z.x0; x <= Z.x1; x += 10) for (let z = -Z.z1; z <= Z.z1; z += 10) {
    n++; const [wx, wz] = T.pt(x, z), h = H(wx, wz);
    if (!isFinite(h)) continue;
    if (h < G.lake + 3) { wet++; continue; }
    const hx = H(wx + 5, wz) - H(wx - 5, wz), hz = H(wx, wz + 5) - H(wx, wz - 5), sl = Math.hypot(hx, hz) / 10;
    if (sl <= 0.22) ok++;
  }
  return {ok, n, wet, frac: ok / n};
}
const args = process.argv.slice(2);
if (args.includes('--search')) {
  let best = [];
  for (let ry = -30; ry <= 30; ry += 5) for (let x = 500; x <= 1500; x += 20) for (let z = -700; z <= 700; z += 20) {
    const T = placer({x, z, ry: ry * Math.PI / 180}), s = score(T);
    best.push({x, z, ry, ...s}); if (best.length > 400) { best.sort((a, b) => b.ok - a.ok); best = best.slice(0, 20); }
  }
  best.sort((a, b) => b.ok - a.ok);
  for (const b of best.slice(0, 12)) console.log(JSON.stringify(b));
  process.exit(0);
}

/* THE PLACEMENT (2026-12-08, the town-ground bake of xs01's ground with the dam's cut). --search (land alone) found x 1060,
   z 0, turn -10 with 89% of the zone buildable, but a gully across the bench took 500 of the salvagers' 1,250 there.
   --search-census (the laid census against the page's quarters) chose x 1140, z 40, turn -30: 3,673 people, every quarter
   within test-th-town.js's 35% of the page's (the salvagers 915, the shortest: the gully). The bench holds about 9% fewer
   than the page's rim plateau (4,019). */
let PLACE = {x: 1260, z: -40, ry: -35 * Math.PI / 180};   /* --search-census on the 1:20 ground with the crest terrace cut (xs01 5b8eae4d6, 2026-12-09); (1260, 200, -60) on 1:30 with the foot at -720.9, (1140, 40, -30) before */
/* --search-census: lay the town at each placement near the land search's best and keep the one whose census is nearest the
   page's quarters (src/40-th-town.js's design: test-th-town.js WANT) */
if (args.includes('--search-census')) {
  const WANT = {square: 500, bazaar: 500, gate: 280, salvage: 1250, farmers: 950, poor: 550, farms: 130}, res = [];
  for (let ry = -60; ry <= -25; ry += 5) for (let x = 1020; x <= 1260; x += 40) for (let z = -80; z <= 200; z += 40) {
    const Tq = placer({x, z, ry: ry * Math.PI / 180});
    const g = (u, v) => { const [wx, wz] = Tq.pt(u, v), h = H(wx, wz); return isFinite(h) ? h : 0; };
    const Tn = TH_TOWN.make({dims, ground: g}), by = Tn.census.byQuarter;
    const err = Object.keys(WANT).reduce((s, q) => s + Math.abs((by[q] || 0) - WANT[q]) / WANT[q], 0);
    res.push({x, z, ry, people: Tn.census.people, err: +err.toFixed(3), by: JSON.stringify(by)});
  }
  res.sort((a, b) => a.err - b.err);
  for (const r of res.slice(0, 10)) console.log(JSON.stringify(r));
  process.exit(0);
}
const T = placer(PLACE);
const ground = (x, z) => { const [wx, wz] = T.pt(x, z), h = H(wx, wz); return isFinite(h) ? h : 0; };
const t0 = Date.now();
const TOWN = TH_TOWN.make({dims, ground});
const r3 = v => Math.round(v * 1000) / 1000, W2 = p => T.pt(p[0], p[1]).map(r3);
const lots = TOWN.lots.map(L => { const [x, z] = T.pt(L.x, L.z); return Object.assign({}, L, {x: r3(x), z: r3(z), y: r3(L.y), ry: r3(T.ry(L.ry)),
  /* the ground under its four corners: the Godot drawer seats the box on the lowest and fills a plinth to the highest */
  ground: (() => { const c = Math.cos(L.ry), s = Math.sin(L.ry), hw = L.w / 2, hd = L.d / 2, hs = [];
    for (const [a, b] of [[-1, -1], [1, -1], [1, 1], [-1, 1]]) hs.push(ground(L.x + a * hw * c + b * hd * s, L.z - a * hw * s + b * hd * c));
    return {lo: r3(Math.min(...hs)), hi: r3(Math.max(...hs))}; })()}); });
const ways = TOWN.ways.map(w => Object.assign({}, w, {pts: w.pts.map(p => { const q = W2(p); return [q[0], r3(ground(p[0], p[1])), q[1]]; })}));
const fields = TOWN.fields.map(f => Object.assign({}, f, {corners: f.corners.map(W2)}));
const landmarks = TOWN.landmarks.map(M => M.x0 != null
  ? Object.assign({}, M, {corners: [[M.x0, M.z0], [M.x1, M.z0], [M.x1, M.z1], [M.x0, M.z1]].map(W2), ry: r3(PLACE.ry), y: r3(M.y)})
  : Object.assign({}, M, {x: W2([M.x, M.z])[0], z: W2([M.x, M.z])[1], y: r3(M.y)}));
const steep = lots.filter(L => L.ground.hi - L.ground.lo > 4.5).length;
const doc = {format: 'krator-theodiga-town', version: 1, from: 'settlements/theodiga/world/lay_town.js',
  frame: 'the world dam frame: x east from the axis, z downstream, y up from the dam\'s foot; world metres',
  place: {x: PLACE.x, z: PLACE.z, ry: r3(PLACE.ry), centre_page: C, note: 'TH_TOWN\'s frame (the page\'s dam frame) set down on the east bench'},
  ground: {foot: G.foot, lake: r3(G.lake), from: 'godot/data/theodiga/town-ground.json'},
  lots, ways, fields, landmarks, census: TOWN.census, notes: TOWN.notes,
  counts: {lots: lots.length, ways: ways.length, fields: fields.length, people: TOWN.census.people, steep_lots: steep}};
const out = args.includes('--out') ? args[args.indexOf('--out') + 1] : path.join('godot', 'data', 'theodiga', 'town-laid.json');
fs.writeFileSync(path.join(ROOT, out), JSON.stringify(doc));
console.log('wrote ' + out.split(path.sep).join('/') + ': ' + JSON.stringify(doc.counts) + ' (' + (Date.now() - t0) + ' ms)');
module.exports = {doc, T, H, G, TOWN};
