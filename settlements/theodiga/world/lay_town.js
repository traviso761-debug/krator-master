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
/* THE HILL TOWN (PLAN-PROVINCE.md 9a, option b, 2026-12-14): the town above is the programme; hill_town.js re-sites all of it
   but the farms onto the rim strip and the terraces up the slope east of it (--bench keeps the old bench town) */
let OUT_LOTS = lots, OUT_WAYS = ways, OUT_MARKS = landmarks, HILL = null, WATER = null, BENCH_CUT = null;
if (!args.includes('--bench')) {
  ['core/modhouse/10-core-modhouse.js', 'kits/xanadu/extra/88s-xs-mod-record.js', 'kits/xanadu/extra/88p-xa-mod-record.js', 'kits/xanadu/extra/88ob-xat-record.js', 'kits/qiblai/src/89q6a-qb-mod-record.js'].forEach(load);
  const LF = JSON.parse(fs.readFileSync(path.join(ROOT, 'settlements', 'theodiga', 'world', 'landforms.json'), 'utf8'));
  /* the farms' ways: a way within 40 m of a farm or a field all along */
  const farmPts = lots.filter(L => L.quarter === 'farms').map(L => [L.x, L.z]).concat(fields.flatMap(f => f.corners));
  const farmWays = ways.filter(w => w.pts.every(p => farmPts.some(q => Math.hypot(q[0] - p[0], q[1] - p[2]) < 60)));
  HILL = require('./hill_town.js')({H, G, LF, prog: lots, farmWays, XSMOD, XATMOD, QMOD, KMH: KMODHOUSE});
  OUT_LOTS = HILL.lots.map(L => { const b = L.box || {x: L.x, z: L.z, w: L.w, d: L.d, ry: L.ry}, c = Math.cos(b.ry), s = Math.sin(b.ry), hs = [];
    for (const [a, e] of [[-1, -1], [1, -1], [1, 1], [-1, 1]]) hs.push(H(b.x + a * b.w / 2 * c + e * b.d / 2 * s, b.z - a * b.w / 2 * s + e * b.d / 2 * c));
    return Object.assign(L, {ground: {lo: r3(Math.min(...hs)), hi: r3(Math.max(...hs))}}); });
  OUT_WAYS = HILL.ways; OUT_MARKS = HILL.landmarks.concat(landmarks.filter(M => /head/.test(M.id)));
  /* the leat off the Āis Drāi and its head cistern (PLAN-PROVINCE.md 2b; leat.js) */
  WATER = require('./leat.js')({H, lots: OUT_LOTS, ways: OUT_WAYS});
}
const by = {}; let people = 0; for (const L of OUT_LOTS) { by[L.quarter] = (by[L.quarter] || 0) + L.people; people += L.people; }
const census = Object.assign({}, TOWN.census, {people, byQuarter: by});
const steep = OUT_LOTS.filter(L => L.ground.hi - L.ground.lo > 4.5 && !L.form && !L.podium).length;
const doc = {format: 'krator-theodiga-town', version: 2, from: 'settlements/theodiga/world/lay_town.js',
  frame: 'the world dam frame: x east from the axis, z downstream, y up from the dam\'s foot; world metres',
  place: {x: PLACE.x, z: PLACE.z, ry: r3(PLACE.ry), centre_page: C, note: HILL ? 'TH_TOWN\'s programme (the page\'s town laid on the east bench) re-sited on the shelf and its terraces (hill_town.js); the farms stay on the bench' : 'TH_TOWN\'s frame (the page\'s dam frame) set down on the east bench'},
  ground: {foot: G.foot, lake: r3(G.lake), from: 'godot/data/theodiga/town-ground.json'},
  lots: OUT_LOTS, ways: OUT_WAYS, fields, landmarks: OUT_MARKS, census, notes: TOWN.notes, hill: HILL ? HILL.report : null,
  benches: HILL ? HILL.benches : [], bench_cut: null,
  water: WATER ? {leat: WATER.leat, works: WATER.works, report: WATER.report} : null,
  counts: {lots: OUT_LOTS.length, ways: OUT_WAYS.length, fields: fields.length, people, steep_lots: steep}};
const out = args.includes('--out') ? args[args.indexOf('--out') + 1] : path.join('godot', 'data', 'theodiga', 'town-laid.json');
/* THE BENCHES' CUT GROUND (godot/data/theodiga/town-cut.bin, beside the records): the ground with every terrace street's bench cut
   into it, float32 little-endian on a square grid of CUT_CELL m about the benches (z rows of x), its nodes on the bake's: the bake's
   ground is bilinear on 4 m cells, so this grid read bilinearly is the bake's own ground exactly wherever no bench is. Godot draws
   the town on it (xa_theodiga_town.gd TownGround) and cuts the region's ground with it (xa_theodiga_mount.gd), so the two agree.
   A bench is cut from its street's downhill edge to past its uphill wall's foot (the wall's batter at its height, and 0.3 m) */
if (HILL && HILL.benches.length) {
  const CUT_CELL = 1, NEAR = 48, B = HILL.benches;   /* NEAR: the mount weights the cut in within 24 m of a bench, eased over one 20 m cell */
  let lo = [Infinity, Infinity], hi = [-Infinity, -Infinity];
  for (const b of B) for (const q of b.pts) { lo = [Math.min(lo[0], q[0]), Math.min(lo[1], q[1])]; hi = [Math.max(hi[0], q[0]), Math.max(hi[1], q[1])]; }
  const cx = Math.round((lo[0] + hi[0]) / 2), cz = Math.round((lo[1] + hi[1]) / 2), ghalf = Math.ceil(Math.max(hi[0] - lo[0], hi[1] - lo[1]) / 2 + NEAR);
  const n = 2 * ghalf / CUT_CELL + 1, gx0 = cx - ghalf, gz0 = cz - ghalf, deck = new Float64Array(n * n).fill(Infinity); const street = new Uint8Array(n * n);   /* a bench's street (the walk along a top never cuts one) */
  for (const b of B) { const P = b.pts, hw = b.w / 2;
    for (let i = 1; i < P.length; i++) { const qa = P[i - 1], qb = P[i], a = [qa[0], qa[1]], c = [qb[0], qb[1]], L = Math.hypot(c[0] - a[0], c[1] - a[1]); if (L < .01) continue;
      const tg = [(c[0] - a[0]) / L, (c[1] - a[1]) / L]; let nd = [qa[3] + qb[3], qa[4] + qb[4]]; const nl = Math.hypot(nd[0], nd[1]) || 1; nd = [nd[0] / nl, nd[1] / nl];
      const apA = qa[6] == null ? (b.apron || 0) : qa[6], apB = qb[6] == null ? (b.apron || 0) : qb[6];
      /* a stepped wall (hill_town.js STEP_MIN: [7] the ledge's level, [8] the upper course's foot): past the lower course's coping
         the ground is cut to the ledge, out to the upper course's back */
      const stepA = qa[8] > 0, stepB = qb[8] > 0;
      const back = q => q[8] > 0 ? q[8] + (q[5] - q[7]) * b.batter + b.wall_t : 0;
      const reach = Math.max(hw + Math.max(apA, apB) + b.wall_t + Math.max(qa[5] - qa[2], qb[5] - qb[2]) * b.batter, back(qa), back(qb)) + .3;
      const lowBack = q => hw + (q[6] == null ? (b.apron || 0) : q[6]) + b.wall_t + (q[5] - q[2]) * b.batter, backA = Math.max(lowBack(qa), back(qa)), backB = Math.max(lowBack(qb), back(qb));
      const coping = q => hw + (q[6] == null ? (b.apron || 0) : q[6]) + ((q[7] == null ? q[5] : q[7]) - q[2]) * b.batter + b.wall_t;
      const K = [[a[0] - tg[0] * .6 + nd[0] * hw, a[1] - tg[1] * .6 + nd[1] * hw], [c[0] + tg[0] * .6 + nd[0] * hw, c[1] + tg[1] * .6 + nd[1] * hw],
        [c[0] + tg[0] * .6 - nd[0] * reach, c[1] + tg[1] * .6 - nd[1] * reach], [a[0] - tg[0] * .6 - nd[0] * reach, a[1] - tg[1] * .6 - nd[1] * reach]];
      const i0 = Math.max(0, Math.floor((Math.min(...K.map(k => k[0])) - gx0) / CUT_CELL)), i1 = Math.min(n - 1, Math.ceil((Math.max(...K.map(k => k[0])) - gx0) / CUT_CELL));
      const j0 = Math.max(0, Math.floor((Math.min(...K.map(k => k[1])) - gz0) / CUT_CELL)), j1 = Math.min(n - 1, Math.ceil((Math.max(...K.map(k => k[1])) - gz0) / CUT_CELL));
      for (let j = j0; j <= j1; j++) for (let ii = i0; ii <= i1; ii++) { const px = gx0 + ii * CUT_CELL - a[0], pz = gz0 + j * CUT_CELL - a[1], t = px * tg[0] + pz * tg[1], d = px * nd[0] + pz * nd[1];
        if (t < -.6 || t > L + .6 || d > hw || d < -reach) continue;
        const u = Math.max(0, Math.min(1, t / L));
        /* (no deeper than the wall's own back here: cut to the segment's deeper end, a trench stood open behind the other) */
        if (-d > backA + (backB - backA) * u + .3) continue;
        let y = qa[2] + (qb[2] - qa[2]) * u;
        if ((stepA || stepB) && -d > coping(qa) + (coping(qb) - coping(qa)) * u) { const la = stepA ? qa[7] : qa[5], lb = stepB ? qb[7] : qb[5]; y = la + (lb - la) * u; }
        const k = j * n + ii; if (y < deck[k]) deck[k] = y; } } }
  /* THE WALK ALONG THE TOP (2026-12-22): over a flight's window (the points the bake held to the crossing's courses: its top) the
     ground behind the top course's coping is cut level at the top, TOP_WALK m wide, then rises back to the hill at TOP_BANK (a
     bank, 1:1). The flights' head is metres along the bench from the stair lane, and the hill past the coping climbed 1 to 5 m in
     the metre or two behind it: a walker off the top landing met a slope it could not climb. It walks back along this to the lane */
  /* (the streets fenced STREET_FENCE m past each edge: the open world reads this grid between its nodes, so a bank cell beside a
     street's front edge tilted the street) */
  const STREET_FENCE = 1.5; const streetY = new Float64Array(n * n).fill(Infinity);   /* (a fence cell's street deck: the walk fills it no higher) */
  for (const b of B) { const P = b.pts, hw = b.w / 2 + STREET_FENCE;
    for (let i = 1; i < P.length; i++) { const qa = P[i - 1], qb = P[i], a = [qa[0], qa[1]], L = Math.hypot(qb[0] - a[0], qb[1] - a[1]); if (L < .01) continue;
      const tg = [(qb[0] - a[0]) / L, (qb[1] - a[1]) / L]; let nd = [qa[3] + qb[3], qa[4] + qb[4]]; const nl = Math.hypot(nd[0], nd[1]) || 1; nd = [nd[0] / nl, nd[1] / nl];
      const xs = [a[0], qb[0]], zs = [a[1], qb[1]], ex = hw + 1;
      const i0 = Math.max(0, Math.floor((Math.min(...xs) - ex - gx0) / CUT_CELL)), i1 = Math.min(n - 1, Math.ceil((Math.max(...xs) + ex - gx0) / CUT_CELL));
      const j0 = Math.max(0, Math.floor((Math.min(...zs) - ex - gz0) / CUT_CELL)), j1 = Math.min(n - 1, Math.ceil((Math.max(...zs) + ex - gz0) / CUT_CELL));
      for (let j = j0; j <= j1; j++) for (let ii = i0; ii <= i1; ii++) { const px = gx0 + ii * CUT_CELL - a[0], pz = gz0 + j * CUT_CELL - a[1], t = px * tg[0] + pz * tg[1], d = px * nd[0] + pz * nd[1];
        if (t >= -.6 && t <= L + .6 && Math.abs(d) <= hw) { const k = j * n + ii, y = qa[2] + (qb[2] - qa[2]) * Math.max(0, Math.min(1, t / L));
          if (Math.abs(d) <= b.w / 2 + .3) street[k] = 2; else if (street[k] !== 2) { street[k] = 1; streetY[k] = Math.min(streetY[k], y); } } } } }
  const TOP_WALK = 1.8, TOP_BANK = 1.0, BANK_MAX = 10; let walk_cells = 0;
  /* (TOP_FILL m past the walk the hill is filled up to the top where it dips under it: the raised top stood over a trough
     between the walk and the next street, a step down and up again no walker climbs out of) */
  const WEDGE = .35, TOP_FILL = 4, fill = new Float64Array(n * n).fill(-Infinity);
  const force = new Float64Array(n * n).fill(NaN);   /* (the walk itself is set at the top, cut or filled: the top is raised to the next street, over a dip in the slope) */
  for (const b of B) { const P = b.pts, hw = b.w / 2;
    const cop = q => q[8] > 0 ? q[8] + (q[5] - q[7]) * b.batter + b.wall_t : hw + (q[6] == null ? (b.apron || 0) : q[6]) + (q[5] - q[2]) * b.batter + b.wall_t;
    for (const f of b.flights || []) { let lo = f.i, hi = f.i; const top = P[f.i][5];
      while (lo > 0 && Math.abs(P[lo - 1][5] - top) < 1e-6) lo--;
      while (hi < P.length - 1 && Math.abs(P[hi + 1][5] - top) < 1e-6) hi++;
      for (let i = lo + 1; i <= hi; i++) { const qa = P[i - 1], qb = P[i], a = [qa[0], qa[1]], c = [qb[0], qb[1]], L = Math.hypot(c[0] - a[0], c[1] - a[1]); if (L < .01) continue;
        const tg = [(c[0] - a[0]) / L, (c[1] - a[1]) / L]; let nd = [qa[3] + qb[3], qa[4] + qb[4]]; const nl = Math.hypot(nd[0], nd[1]) || 1; nd = [nd[0] / nl, nd[1] / nl];
        const by = (from, to) => { let m = -Infinity; for (let k = Math.max(lo, from); k <= Math.min(hi, to); k++) m = Math.max(m, cop(P[k])); return m; };
        const capA = by(i - 4, i - 1), capB = by(i, i + 3);
        const ca = cop(qa), cb = cop(qb), reach = Math.max(ca, cb) + TOP_WALK + BANK_MAX / TOP_BANK;
        /* (past an inner joint the segment reaches on by a share of d: where the bench turns, the rectangles left a wedge at the
           outer corner, a cell no walk set, a hole in the walk) */
        const xa = i > lo + 1 ? WEDGE : 0, xb = i < hi ? WEDGE : 0, ma = .6 + xa * reach, mb = .6 + xb * reach;
        const K = [[a[0] - tg[0] * .6, a[1] - tg[1] * .6], [c[0] + tg[0] * .6, c[1] + tg[1] * .6],
          [c[0] + tg[0] * mb - nd[0] * reach, c[1] + tg[1] * mb - nd[1] * reach], [a[0] - tg[0] * ma - nd[0] * reach, a[1] - tg[1] * ma - nd[1] * reach]];
        const i0 = Math.max(0, Math.floor((Math.min(...K.map(k => k[0])) - gx0) / CUT_CELL)), i1 = Math.min(n - 1, Math.ceil((Math.max(...K.map(k => k[0])) - gx0) / CUT_CELL));
        const j0 = Math.max(0, Math.floor((Math.min(...K.map(k => k[1])) - gz0) / CUT_CELL)), j1 = Math.min(n - 1, Math.ceil((Math.max(...K.map(k => k[1])) - gz0) / CUT_CELL));
        for (let j = j0; j <= j1; j++) for (let ii = i0; ii <= i1; ii++) { const px = gx0 + ii * CUT_CELL - a[0], pz = gz0 + j * CUT_CELL - a[1], t = px * tg[0] + pz * tg[1], d = -(px * nd[0] + pz * nd[1]);
          if (t < -.6 - xa * Math.max(0, d) || t > L + .6 + xb * Math.max(0, d)) continue;
          /* (past its ends no nearer than the wall stands there: a shallower verge's walk ran out over a deeper one's face) */
          const cp = t < -.6 ? capA : t > L + .6 ? capB : ca + (cb - ca) * Math.max(0, Math.min(1, t / L));
          if (d < cp - b.wall_t || d > reach) continue;
          const y = top + Math.max(0, d - cp - TOP_WALK) * TOP_BANK, k = j * n + ii;
          if (street[k] === 2) continue;
          if (street[k] === 1) { const v = Math.min(top, streetY[k]); if (d <= cp + TOP_WALK) { force[k] = isNaN(force[k]) ? v : Math.min(force[k], v); walk_cells++; } else if (d <= cp + TOP_WALK + TOP_FILL) fill[k] = Math.max(fill[k], v); continue; }
          if (d <= cp + TOP_WALK) { force[k] = top; walk_cells++; } else { if (d <= cp + TOP_WALK + TOP_FILL) fill[k] = Math.max(fill[k], top); if (y < deck[k]) deck[k] = y; } } } } }
  const buf = Buffer.alloc(n * n * 4); let cut = 0;
  for (let j = 0; j < n; j++) for (let ii = 0; ii < n; ii++) { const k = j * n + ii, h = H(gx0 + ii * CUT_CELL, gz0 + j * CUT_CELL), v = !isNaN(force[k]) ? force[k] : street[k] === 2 ? (isFinite(h) ? Math.min(h, deck[k]) : (isFinite(deck[k]) ? deck[k] : 0)) : Math.max(fill[k], isFinite(h) ? Math.min(h, deck[k]) : (isFinite(deck[k]) ? deck[k] : 0));
    if (isFinite(h) && deck[k] < h - .01) cut++; buf.writeFloatLE(v, k * 4); }
  const cutFile = path.join(path.dirname(path.resolve(ROOT, out)), 'town-cut.bin');
  fs.writeFileSync(cutFile, buf);
  /* THE WALKER'S GROUND AT THE WALLS (town-cut-col.bin; the owner, 2026-12-21: the stairs between the terraces "are unwalkable"):
     the open world's walker stands on 4 m cells (krator/eh_region_ground.gd COL_CELL), so the cell spanning a wall's foot and
     its top was a slope standing up to 4 m out over the street, over the flights' feet. The town carries its own ground body on
     this grid (xa_theodiga_town.gd build_ground_body) where it is the region's ground (COL_NEAR of a cut cell, well inside the
     mount's weight-1 zone: elsewhere sunk COL_SINK under it), and the 4 m cells are held under it there (xa_theodiga_mount.gd
     set_col_lows): `low`, the least of this ground over COL_LOW_R m about each node, less 0.3, defined (else 1e9) only where all
     of that square is the town's body. Two float32 arrays one after the other: the body's heights, then low */
  const COL_NEAR = 16, COL_LOW_R = 8, COL_SINK = 50, NOLOW = 1e9;
  const cutv = new Float32Array(buf.buffer, buf.byteOffset, n * n), isCut = new Uint8Array(n * n);
  for (let j = 0; j < n; j++) for (let ii = 0; ii < n; ii++) { const k = j * n + ii, h = H(gx0 + ii * CUT_CELL, gz0 + j * CUT_CELL); if (isFinite(h) && deck[k] < h - .01) isCut[k] = 1; }
  /* a square window's max (dilate) or min, separably */
  const win = (src, r, f, init) => { const t = new Float64Array(n * n), o = new Float64Array(n * n);
    for (let j = 0; j < n; j++) for (let ii = 0; ii < n; ii++) { let v = init; for (let d = Math.max(0, ii - r); d <= Math.min(n - 1, ii + r); d++) v = f(v, src[j * n + d]); t[j * n + ii] = v; }
    for (let j = 0; j < n; j++) for (let ii = 0; ii < n; ii++) { let v = init; for (let d = Math.max(0, j - r); d <= Math.min(n - 1, j + r); d++) v = f(v, t[d * n + ii]); o[j * n + ii] = v; }
    return o; };
  const R = Math.round(COL_NEAR / CUT_CELL), RL = Math.round(COL_LOW_R / CUT_CELL);
  const valid = win(isCut, R, Math.max, 0), allValid = win(valid, RL, Math.min, 1), mn = win(cutv, RL, Math.min, Infinity);
  const col = Buffer.alloc(n * n * 8); let nvalid = 0, nlow = 0;
  for (let k = 0; k < n * n; k++) { const ok = valid[k] > 0; if (ok) nvalid++;
    col.writeFloatLE(ok ? cutv[k] : cutv[k] - COL_SINK, k * 4);
    const lw = allValid[k] > 0 ? mn[k] - .3 : NOLOW; if (lw < NOLOW) nlow++; col.writeFloatLE(lw, (n * n + k) * 4); }
  fs.writeFileSync(path.join(path.dirname(cutFile), 'town-cut-col.bin'), col);
  BENCH_CUT = {file: 'town-cut.bin', cx, cz, ghalf, cell: CUT_CELL, n, cut_cells: cut, top_walk: {w: TOP_WALK, bank: TOP_BANK, cells: walk_cells}, format: 'float32 LE, z rows of x, the dam frame (y over the foot)',
    col: {file: 'town-cut-col.bin', near: COL_NEAR, low_r: COL_LOW_R, sink: COL_SINK, nolow: NOLOW, body_nodes: nvalid, low_nodes: nlow,
      format: 'two float32 LE arrays on the cut grid: the town ground body\'s heights, then the 4 m cells\' ceiling (nolow: none)'}};
}
doc.bench_cut = BENCH_CUT;
fs.writeFileSync(path.resolve(ROOT, out), JSON.stringify(doc));
console.log('wrote ' + out.split(path.sep).join('/') + ': ' + JSON.stringify(doc.counts) + ' (' + (Date.now() - t0) + ' ms)');
if (WATER) console.log('water: ' + JSON.stringify(WATER.report));
if (HILL) console.log('hill: ' + JSON.stringify(Object.assign({}, HILL.report, {why: HILL.report.why ? {clash: HILL.report.why.clash, bad: HILL.report.why.bad, gully: HILL.report.why.gully, wall: HILL.report.why.wall, row: HILL.report.why.row} : null, unplaced: HILL.report.unplaced.length + (HILL.report.unplaced.length ? ' (' + HILL.report.unplaced.slice(0, 6).join(', ') + ')' : '')})) + ' by quarter ' + JSON.stringify(by));
module.exports = {doc, T, H, G, TOWN};
