/* node settlements/viridian/world/lay_estate.js [--stand-in] [--out godot/data/viridian/estate-laid.json]
   [G data] MIṢṬ-GĀRḌAN ON THE OPEN WORLD'S GROUND (settlements/theodiga/PLAN-PROVINCE.md P6; settlements/viridian/PLAN.md V8):
   the estate's page site, run unchanged (targets/estate 89z-rows, 89zva-vt-ground, 89zvb-vt-site and src/40-vt-estate.js: the
   bench, the buyers' court, the works, the lay lines, the gardens above, the terraces and their hedge rows), on the ground Godot
   draws round the pin (godot/tools/viridian_ground.gd: estate-ground.json/.bin, the region's height_at in the estate's frame,
   x east up the hollow, z south, y over the pin's ground). The page's few host globals are shimmed: WORLD.H reads the bake,
   VERN.defs gives each kit piece its footprint from the Godot packs (the pieces the page draws), reseed is core/rand's seed.
   --stand-in lays it on the plan's stand-in ground (tests/test-vt-estate.js's) instead, for a test without the bake.
   Writes the records in the estate's frame, metres, y absolute over the datum (the pin's ground, the bake's datum_m). */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const HERE = path.join(__dirname, '..'), ROOT = path.join(HERE, '..', '..');
const args = process.argv.slice(2), argv = k => { const i = args.indexOf(k); return i >= 0 ? args[i + 1] : null; };
const OUT = argv('--out') || 'godot/data/viridian/estate-laid.json';
const STAND_IN = args.includes('--stand-in');
global.window = global;
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), {filename: f});
load('core/rand/08-core-rand.js');
load('core/terrain/38-core-relief.js');
load('core/terrain/38c-core-landforms.js');
['10-crop-core.js', '20-crop-records.js', '22-crop-material.js', '24-crop-vale-wild.js', '40-crop-query.js'].forEach(f => load('kits/crops/src/' + f));
load('settlements/viridian/src/40-vt-estate.js');

/* ---------------------------------------------------------------- the ground: the bake's, or the stand-in */
let G = null, GB = null, DATUM = 0;
if (!STAND_IN) {
  G = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'viridian', 'estate-ground.json'), 'utf8'));
  GB = fs.readFileSync(path.join(ROOT, 'godot', 'data', 'viridian', 'estate-ground.bin'));
}
const gAt = (ix, iz) => { ix = Math.max(0, Math.min(G.nx - 1, ix)); iz = Math.max(0, Math.min(G.nz - 1, iz)); const q = GB.readInt16LE((iz * G.nx + ix) * 2); return q === -32768 ? NaN : q / 10; };
/* the bake's ground in the pin's frame */
const HW = (x, z) => { const fx = (x - G.x0) / G.step, fz = (z - G.z0) / G.step, ix = Math.floor(fx), iz = Math.floor(fz), tx = fx - ix, tz = fz - iz;
  return (gAt(ix, iz) * (1 - tx) + gAt(ix + 1, iz) * tx) * (1 - tz) + (gAt(ix, iz + 1) * (1 - tx) + gAt(ix + 1, iz + 1) * tx) * tz; };
/* THE PLACEMENT (2026-12-15). The drawn world shrinks distance about 20 times and height far less, so the pin's own ground is the
   scarp's face (74 % east of it), where the page's 208 m bench cannot stand; the estate's core (the bench, the court, the works,
   the lay lines: every pad within 1 km of the house) is set down as a rigid placement, a centre (cx, cz) in the pin's frame and a
   turn (Godot's Basis(UP, rot): page x to (cos, -sin)), on the ground that takes its pads with the least cut and fill. --search
   tries centres on a 40 m grid within 1.6 km and turns -60..60 in 10 degree steps and prints the best; without it PLACE is used */
const PLACE = {cx: -480, cz: 680, rot: -10 * Math.PI / 180};
const toPin = (P, x, z) => { const c = Math.cos(P.rot), s = Math.sin(P.rot); return [P.cx + x * c + z * s, P.cz - x * s + z * c]; };
const Hat = P => (x, z) => { const q = toPin(P, x, z); return HW(q[0], q[1]); };
const H = STAND_IN ? (x, z) => (x > 0 ? 0.165 * x : 0.12 * x) + 6e-5 * z * z : Hat(PLACE);

/* the placed ground: the bake resampled in the estate's placed frame (godot/data/viridian/estate-placed.json/.bin, the same
   datum and int16 decimetres; outside the bake -32768), the ground the Godot drawer and its mount read */
function writePlaced() {
  const step = 8, x0 = -2400, z0 = -1800, nx = 851, nz = 451, h = Hat(PLACE), buf = Buffer.alloc(nx * nz * 2);
  let lo = Infinity, hi = -Infinity;
  for (let j = 0; j < nz; j++) for (let i = 0; i < nx; i++) {
    const q = toPin(PLACE, x0 + i * step, z0 + j * step), inb = q[0] >= G.x0 && q[1] >= G.z0 && q[0] <= G.x0 + (G.nx - 1) * G.step && q[1] <= G.z0 + (G.nz - 1) * G.step;
    const y = inb ? h(x0 + i * step, z0 + j * step) : NaN, v = isFinite(y) ? Math.round(y * 10) : -32768;
    if (isFinite(y)) { lo = Math.min(lo, y); hi = Math.max(hi, y); }
    buf.writeInt16LE(v, (j * nx + i) * 2); }
  const meta = Object.assign({}, G, {format: 'krator-viridian-estate-ground', from: 'settlements/viridian/world/lay_estate.js (the bake, placed)', place: PLACE,
    x0, z0, nx, nz, step, lo, hi, rot_rad: PLACE.rot});
  fs.writeFileSync(path.join(ROOT, 'godot', 'data', 'viridian', 'estate-placed.json'), JSON.stringify(meta, null, 1) + '\n');
  fs.writeFileSync(path.join(ROOT, 'godot', 'data', 'viridian', 'estate-placed.bin'), buf);
  console.log('placed ground ' + nx + ' x ' + nz + ' at ' + step + ' m, y ' + lo.toFixed(1) + '..' + hi.toFixed(1));
}
if (!STAND_IN) writePlaced();
/* the search: the core pads' boxes as the page lays them (89zvb: the bench, the court, the lines; each place's own pad its
   footprint turned plus 3 m), scored by the cut and fill to level each at its mean ground, m^3 */
if (args.includes('--search')) {
  const CORE = [[-40, -108, 168, 108], [-470, -80, -400, 80], [-628, -293, -562, -277], [-628, 277, -562, 293], [-405, 115, -335, 165], [-405, 205, -335, 260],
    [-315, 125, -245, 175], [-315, 215, -245, 270], [-335, -155, -265, -105], [-335, -220, -265, -170], [-110, -20, -46, 20], [-530, -30, -470, 30],
    [300, -40, 360, 20], [470, -100, 530, -40], [470, 30, 530, 90]];
  const score = P => { const h = Hat(P); let t = 0;
    for (const [x0, z0, x1, z1] of CORE) { const v = []; for (let i = 0; i <= 4; i++) for (let j = 0; j <= 4; j++) { const y = h(x0 + (x1 - x0) * i / 4, z0 + (z1 - z0) * j / 4); if (!isFinite(y)) return Infinity; v.push(y); }
      const m = v.reduce((a, b) => a + b, 0) / v.length; t += v.reduce((a, b) => a + Math.abs(b - m), 0) / v.length * (x1 - x0) * (z1 - z0); }
    return t; };
  const best = []; const t0 = Date.now();
  for (let r = -60; r <= 60; r += 10) for (let cx = -1600; cx <= 1600; cx += 40) for (let cz = -1600; cz <= 1600; cz += 40) {
    const P = {cx, cz, rot: r * Math.PI / 180}, v = score(P); if (!isFinite(v)) continue;
    best.push([v, cx, cz, r]); if (best.length > 400) { best.sort((a, b) => a[0] - b[0]); best.length = 40; } }
  best.sort((a, b) => a[0] - b[0]);
  console.log('placement search (' + (Date.now() - t0) + ' ms): cut and fill m^3, cx, cz, turn deg; at the pin ' + Math.round(score({cx: 0, cz: 0, rot: 0})));
  best.slice(0, 12).forEach(b => console.log('  ' + Math.round(b[0]) + '  ' + b.slice(1).join(', ')));
  process.exit(0);
}
/* ---------------------------------------------------------------- the page's host globals, shimmed */
global.XA = {};
global.WORLD_DATA = {meta: {frame: {origin_px: [962, 1562]}}};
global.WORLD = {init() {}, H: (x, z) => H(x, z)};
global.WORLD_R = null;
if (typeof global.reseed !== 'function') global.reseed = () => {};
/* each piece's footprint from the packs Godot draws (w, d, h of its #0) */
const PACKS = [['viridian', 'godot/data/kits/viridian.glb.json'], ['qiblai', 'godot/data/xanadu-lake/kits/qiblai.glb.json'], ['qiblai', 'godot/data/kits/qiblai.glb.json']];
const KIT = {}, DEFS = {};
for (const [kit, f] of PACKS) {
  const p = path.join(ROOT, f); if (!fs.existsSync(p)) continue;
  const P = JSON.parse(fs.readFileSync(p, 'utf8')).prototypes;
  for (const [k, r] of Object.entries(P)) { const key = r.key || k.split('#')[0]; if (DEFS[key]) continue; DEFS[key] = {w: r.w, d: r.d, h: r.h}; KIT[key] = kit; }
}
global.VERN = {defs: DEFS};
['settlements/viridian/targets/estate/89z-rows.js', 'settlements/viridian/targets/estate/89zva-vt-ground.js',
  'settlements/viridian/targets/estate/89zvb-vt-site.js'].forEach(load);

/* ---------------------------------------------------------------- the records */
const r3 = v => Math.round(v * 1000) / 1000, r2 = v => Math.round(v * 100) / 100;
const lots = VT_PLACE.map(q => ({id: 'vt.' + q.id, key: q.key, v: q.o.v || 0, kit: KIT[q.key] || 'qiblai', x: r3(q.x), z: r3(q.z), y: r3(q.o.y),
  ry: r3(q.ry), w: r3(q.w), d: r3(q.d), h: r3(q.h), kind: q.kind, sp: q.o.sp == null ? undefined : q.o.sp}));
const pads = VT_PADS.map(p => ({id: p.id, x0: r3(p.x0), z0: r3(p.z0), x1: r3(p.x1), z1: r3(p.z1), y: r3(p.y), skirt: p.skirt}));
/* the ways met to what they serve (tools/check_streets.py: no way ends in nothing, none runs through a building), here and not in
   the page's VT_WAYS (the HTML's site stays as it was): the road on to the caravanserai's west gate, the way from its east gate
   (each end 2.5 m short of its face); the first path from the axis court's edge (VT_PAVED: the check reads no courts, so its end
   there stays counted, by design), stopped 2.5 m short of the physic garden's west wall and away again 2.5 m past its east wall;
   the path stepping round the spring house and the pluckers' shelter on their north side, past their doors, not through them */
const face = (id, side) => { const q = VT_PLACE.find(o => o.id === id), hx = Math.abs(Math.sin(q.ry)) > .5 ? q.d / 2 : q.w / 2; return q.x + side * (hx + 2.5); };
const beside = id => { const q = VT_PLACE.find(o => o.id === id), hz = Math.abs(Math.sin(q.ry)) > .5 ? q.w / 2 : q.d / 2; return q.z + hz + 2.6; };
const WAYS = VT_WAYS.map(([cls, w, P]) => [cls, w, P.map(p => p.slice())]);
WAYS[0][2].push([face('caravanserai', -1), 0]);
WAYS[1][2][0][0] = face('caravanserai', 1);
WAYS[2][2][0][0] = VT_PAVED[1][2];
WAYS[2][2][WAYS[2][2].length - 1][0] = face('physic-garden', -1);
WAYS[3][2][0][0] = face('physic-garden', 1);
{ const P = WAYS[3][2], i = P.findIndex(p => p[0] === 900 && p[1] === 0), zs = beside('spring-house'), sx = VT_PLACE.find(o => o.id === 'spring-house').x;
  if (i > 0) P.splice(i, 1, [sx - 12, zs], [sx + 12, zs]); }
{ const zs = beside('pluckers-shelter'); WAYS[3][2][WAYS[3][2].length - 1][1] = zs; WAYS[4][2][0][1] = zs; }
const ways = WAYS.map(([cls, w, P]) => ({cls, w, pts: P.map(([x, z]) => [r3(x), r3(terrainH(x, z)), r3(z)])}));
/* (the hedges kept off the ways as met here too: VT_HEDGES cleared the page's) */
const offWays = h => !WAYS.some(([k, w, P]) => P.some((a, i) => i + 1 < P.length && vtSegD(h.x, h.z, a, P[i + 1]) < w / 2 + 1.2));
const hedges = VT_HEDGES.fine.map(L => L.filter(offWays).map(h => [r2(h.x), r2(h.z), r2(terrainH(h.x, h.z)), r3(h.a)]));
const doc = {format: 'krator-viridian-estate-laid', version: 1, from: 'settlements/viridian/world/lay_estate.js',
  frame: STAND_IN ? {stand_in: true} : {place: PLACE, table_id: G.table_id, origin_sphere: G.origin_sphere, origin_scene: G.origin_scene, drawn: G.drawn, rot_rad: G.rot_rad, datum_m: G.datum_m, x0: G.x0, z0: G.z0},
  ground: STAND_IN ? 'stand-in' : 'godot/data/viridian/estate-ground.json', bands: VT_BANDS,
  lots, pads, paved: VT_PAVED, ways, terraces: VT_TERR, hedges,
  counts: {lots: lots.length, pads: pads.length, hedges: hedges.reduce((s, L) => s + L.length, 0), paint: VT_HEDGES.paint.reduce((s, L) => s + L.length, 0)}};
if (require.main === module) {
  const out = path.resolve(ROOT, OUT); fs.mkdirSync(path.dirname(out), {recursive: true});
  fs.writeFileSync(out, JSON.stringify(doc) + '\n');
  console.log('wrote ' + OUT + ': ' + JSON.stringify(doc.counts) + ' bands ' + JSON.stringify(VT_BANDS));
}
module.exports = doc;
