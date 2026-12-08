// node core/city/hex/test-city-hex.js [--write] — the hexagonal grid (38-city-hex.js) on Fulcrum's numbers
// (settlements/fulcrum/PLAN.md sections 3 and 4), each check with a negative that must fail on a fault: the records are
// plain and their ids unique; the measures (a 12 m lot, an 84 m comb, a 420 m ward; the waters at 5, 7 and 9 ward radii
// holding 25, 49 and 81 cells); the belt is 24 ward cells; no two lots overlap; no lot on a canal, a Way, a gate
// square or the core, and each in its own ward's part and sector; a comb is 37 lots or says why not; the canals are
// one graph of basins in threes and sixes; every belt ward has a landing within 300 m of every lot and a bridge off
// its island; the gate squares meet the Forbidden City's ramp feet; the queries agree with the records; the plan's
// hash is golden-hex.json's (--write rewrites it).
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
const T = require('../../../tools/ktest.js')(__filename);
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
global.window = global;
['core/space/20-core-space.js', 'core/city/hex/38-city-hex.js'].forEach(load);
const WRITE = process.argv.includes('--write');
const X = KCITY.hex, S3 = Math.sqrt(3);
const fnv = s => { let h = 2166136261; for (let i = 0; i < s.length; i++) h = Math.imul(h ^ s.charCodeAt(i), 16777619) >>> 0; return h.toString(16); };
const S = X.plan({ id: 'fu' });
const CELL = S3 / 2 * 420 * 420;
const dist = (p, a, b) => { const vx = b[0] - a[0], vz = b[1] - a[1], L = vx * vx + vz * vz; let t = L ? ((p[0] - a[0]) * vx + (p[1] - a[1]) * vz) / L : 0; t = Math.max(0, Math.min(1, t)); return Math.hypot(p[0] - a[0] - vx * t, p[1] - a[1] - vz * t); };
const inPoly = (p, x, z) => { let c = false; for (let i = 0, j = p.length - 1; i < p.length; j = i++) { const a = p[i], b = p[j]; if ((a[1] > z) !== (b[1] > z) && x < (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) + a[0]) c = !c; } return c; };
const corners = l => [0, 1, 2, 3, 4, 5].map(i => [l.x + Math.cos(i * Math.PI / 3) * 12 / S3, l.z + Math.sin(i * Math.PI / 3) * 12 / S3]);
const wardById = {}; S.wards.forEach(w => { wardById[w.id] = w; });

// ---------------------------------------------------------------- 1. the records
const plain = o => { if (o === null || typeof o === 'string' || typeof o === 'boolean') return true; if (typeof o === 'number') return isFinite(o);
  if (Array.isArray(o)) return o.every(plain); if (typeof o === 'object') return Object.keys(o).every(k => o[k] !== undefined && plain(o[k])); return false; };
const LISTS = ['gates', 'waters', 'closes', 'squares', 'ways', 'trunks', 'inlets', 'harbours', 'watergates', 'reaches', 'forks', 'wards', 'combs', 'strips', 'lots', 'streets', 'bridges', 'landings'];
const idsOf = P => [].concat.apply([], LISTS.filter(k => k !== 'gates').map(k => P[k])).map(r => r.id);
T.ok('the plan is plain records, and a plan read back from JSON answers the queries the same', plain(S) && X.norm(JSON.parse(JSON.stringify(S)), 300, 900) === X.norm(S, 300, 900),
  JSON.stringify(S).length + ' bytes');
T.neg('every id is unique and under the plan id', P => { const a = idsOf(P); return a.length === new Set(a).size && a.every(i => i.indexOf('fu:') === 0); },
  Object.assign({}, S, { combs: S.combs.concat([S.combs[0]]) }), S);
T.neg('a function or a NaN is not a plain record', plain, { x: NaN }, { x: 1 });

// ---------------------------------------------------------------- 2. the measures
T.ok('a 12 m lot, an 84 m comb, a 420 m ward', S.lot === 12 && S.comb === 84 && S.ward === 420 && Math.abs(S.R.ward - 242.487) < 1e-3, JSON.stringify(S.R));
T.ok('the waters stand 5, 7 and 9 ward radii out: 1050, 1470 and 1890 m on a gate axis, the third only decreed',
  S.waters.map(w => w.k + ':' + w.apothem + ':' + w.built).join() === '5:1050:true,7:1470:true,9:1890:false', S.waters.map(w => w.r).join());
T.neg('a water of k ward radii holds k x k ward cells', w => Math.abs(S3 * 1.5 * w.r * w.r / CELL - w.k * w.k) < 1e-3, { r: 1300, k: 5 }, S.waters[1]);
T.ok('the belt between the first two waters is 24 ward cells in 42 parts: 6 Way wards, 12 harbour halves, 24 quay halves',
  Math.abs(S.wards.filter(w => w.part === 'belt').reduce((s, w) => s + w.area, 0) / CELL - 24) < 1e-3 &&
  ['way', 'harbour', 'quay'].map(k => S.wards.filter(w => w.part === 'belt' && w.kind === k).length).join() === '6,12,24');
T.neg('an even water is refused (it would not hold whole cells)', o => { try { X.plan(o); return true; } catch (e) { return false; } },
  { lots: false, waters: [{ k: 4 }, { k: 7 }] }, { lots: false });
T.neg('a first water inside the core\'s ramp feet is refused', o => { try { X.plan(o); return true; } catch (e) { return false; } },
  { lots: false, waters: [{ k: 1 }, { k: 5 }] }, { lots: false, waters: [{ k: 5 }, { k: 7 }] });

// ---------------------------------------------------------------- 3. no two lots overlap
const overlaps = lots => { const I = KSPACE.create({ cell: 24 }); let bad = 0;
  lots.forEach(l => { if (I.some(l.x, l.z, 12, o => Math.hypot(o.x - l.x, o.z - l.z) < 12 - 0.005)) bad++; I.insert(l, l.x, l.z, 0); }); return bad; };
T.neg('no two lots stand nearer than a lot pitch (core/space)', lots => overlaps(lots) === 0,
  S.lots.concat([Object.assign({}, S.lots[100], { x: S.lots[100].x + 3 })]), S.lots);

// ---------------------------------------------------------------- 4. every lot clear and in its own ground
const ROW = { trunk: 20, ward: 14 };
const lotBad = l => {
  const pts = corners(l).concat([[l.x, l.z]]), w = wardById[l.ward];
  for (const p of pts) {
    const P = X.partOf(S, p[0], p[1]);
    if (P.part !== w.part || P.sector !== w.sector) return 'part';
    if (inPoly(S.core.poly, p[0], p[1])) return 'core';
    for (const r of S.reaches) if (dist(p, r.a, r.b) < ROW[r.gauge] / 2 - 1e-3) return 'canal';
    for (const y of S.ways) if (dist(p, y.pts[0], y.pts[1]) < y.w / 2 - 1e-3) return 'way';
    for (const q of S.squares) if (inPoly(q.poly, p[0], p[1])) return 'square';
    for (const h of S.harbours) if (dist(p, h.a, h.b) < h.w / 2 - 1e-3) return 'harbour';
  }
  if (!inPoly(w.poly, l.x, l.z)) return 'ward';
  return null;
};
{ const bad = {}; S.lots.forEach(l => { const b = lotBad(l); if (b) bad[b] = (bad[b] || 0) + 1; });
  T.ok('no lot on a canal, a harbour, a Way, a gate square or the core; each whole in its ward part and sector', Object.keys(bad).length === 0,
    S.lots.length + ' lots; ' + JSON.stringify(bad)); }
{ const l = S.lots.filter(x => wardById[x.ward].kind === 'quay')[0], r = S.reaches.filter(x => x.kind === 'ring')[0];
  T.neg('a lot moved onto a canal is caught', x => lotBad(x) === null, Object.assign({}, l, { x: (r.a[0] + r.b[0]) / 2, z: (r.a[1] + r.b[1]) / 2 }), l); }

// ---------------------------------------------------------------- 5. the combs
{ const byWard = k => S.wards.filter(w => w.part === 'belt' && w.kind === k).map(w => w.combs);
  const lotsOf = {}; S.lots.forEach(l => { lotsOf[l.comb] = (lotsOf[l.comb] || 0) + 1; });
  T.ok('a comb is 37 lots round a court lot, or at least 19 where a canal or a Way cut it; its count is its lots',
    S.combs.every(c => c.lots >= 19 && c.lots <= 37 && c.whole === (c.lots === 37) && lotsOf[c.id] === c.lots && (!c.whole || c.court)) &&
    S.strips.every(s => s.lots < 19) && S.count.lots === S.lots.length,
    S.combs.filter(c => c.whole).length + ' of ' + S.combs.length + ' combs whole, ' + S.strips.length + ' strips');
  T.ok('a quay ward and a harbour half hold 7 combs, a Way ward 16 (19 on the 6 m Way of the Ancestors)',
    byWard('quay').every(n => n === 7) && byWard('harbour').every(n => n === 7) && byWard('way').sort().join() === '16,16,16,16,16,19',
    'belt: ' + S.wards.filter(w => w.part === 'belt').reduce((s, w) => s + w.combs, 0) + ' combs, ' + S.wards.filter(w => w.part === 'belt').reduce((s, w) => s + w.lots, 0) + ' lots; close: ' +
    S.wards.filter(w => w.part === 'close').reduce((s, w) => s + w.combs, 0) + ' combs');
  T.neg('a comb below the least count is a strip, not a comb', P => P.combs.every(c => c.lots >= 19), X.plan({ id: 'fu', minLots: 5 }), S); }

// ---------------------------------------------------------------- 6. the canals: one graph
const graph = P => { const adj = {}; P.reaches.forEach(r => { r.nodes.forEach(n => { adj[n] = adj[n] || []; }); adj[r.nodes[0]].push(r.nodes[1]); adj[r.nodes[1]].push(r.nodes[0]); });
  const keys = Object.keys(adj), seen = {}, st = [keys[0]]; seen[keys[0]] = 1; let n = 0;
  while (st.length) { const k = st.pop(); n++; adj[k].forEach(m => { if (!seen[m]) { seen[m] = 1; st.push(m); } }); } return { nodes: keys.length, reached: n }; };
T.neg('every reach is on one water: a barge at any basin can reach any other', P => { const g = graph(P); return g.reached === g.nodes; },
  Object.assign({}, S, { reaches: S.reaches.filter(r => r.kind !== 'ring') }), S);
{ const len = k => S.reaches.filter(r => r.kind === k).reduce((s, r) => s + r.len, 0);
  T.ok('17.5 km of ring canal, 2.9 km of trunk, 1.5 km of inlet and 14.5 km of ward canal; basins where three canals meet, and six at the first water\'s corners',
    Math.abs(len('ring') - (S.waters[0].len + S.waters[1].len)) < 0.1 && Math.abs(len('trunk') - 6 * 2 * S.R.ward) < 0.1 && Math.abs(len('inlet') - 6 * S.R.ward) < 0.1 &&
    S.reaches.filter(r => r.kind === 'ward').length === 60 && S.forks.every(f => f.deg === 3 || f.deg === 6) && S.forks.filter(f => f.deg === 6).length === 6,
    S.reaches.length + ' reaches, ' + S.forks.length + ' forks, ward canals ' + Math.round(len('ward')) + ' m'); }
{ const clear = P => P.lots.every(l => P.forks.every(f => Math.hypot(l.x - f.x, l.z - f.z) >= f.r + 12 / S3 - 1e-6));
  T.neg('no lot stands in a basin', clear, Object.assign({}, S, { forks: [{ x: S.lots[0].x + 10, z: S.lots[0].z, r: 12 }] }), S); }

// ---------------------------------------------------------------- 7. landings and bridges
const reachOf = P => { let far = 0, none = 0; const by = {}; P.landings.forEach(l => { (by[l.ward] = by[l.ward] || []).push(l); });
  P.lots.forEach(l => { if (wardById[l.ward].part !== 'belt') return; const L = by[l.ward]; if (!L) { none++; return; }
    far = Math.max(far, Math.min.apply(null, L.map(g => Math.hypot(g.x - l.x, g.z - l.z)))); }); return { far, none }; };
T.neg('every belt lot is within 300 m of a landing of its own ward', P => { const r = reachOf(P); return r.none === 0 && r.far <= 300; },
  Object.assign({}, S, { landings: S.landings.slice(1) }), S);
T.ok('a landing stands on its ward\'s own ground, at the edge of a canal\'s right of way',
  S.landings.every(l => { const w = wardById[l.ward]; return inPoly(w.poly, l.x + Math.sin(l.ry) * -3, l.z + Math.cos(l.ry) * -3) &&
    Math.min.apply(null, S.reaches.concat(S.harbours).map(r => dist([l.x, l.z], r.a, r.b))) < 31; }),
  S.landings.length + ' landings, farthest lot ' + reachOf(S).far.toFixed(0) + ' m');
{ const kinds = k => S.bridges.filter(b => b.kind === k).length;
  const offIsland = P => P.wards.filter(w => w.part === 'belt').every(w => P.bridges.some(b => dist([b.x, b.z], w.poly[0], w.poly[1]) < 1e9 &&
    w.poly.some((a, i) => dist([b.x, b.z], a, w.poly[(i + 1) % w.poly.length]) < 12)));
  T.neg('every belt ward has a bridge on its own edge: no island is cut off', offIsland, Object.assign({}, S, { bridges: S.bridges.filter(b => b.kind === 'way') }), S);
  T.ok('a bridge at the middle of every ward canal, two on each Way, one at each quay ward and each harbour',
    kinds('ward') === 60 && kinds('way') === 12 && kinds('ring') === 24 && kinds('harbour') === 6, S.bridges.length + ' bridges'); }

// ---------------------------------------------------------------- 8. the join with the core
{ const feet = [90, 150, 210, 270, 330, 30].map(th => [Math.cos(th * Math.PI / 180) * 918, Math.sin(th * Math.PI / 180) * 918]);   /* FC.portals: dir [cos th, sin th] */
  const meets = sq => feet.some(f => dist(f, sq.poly[0], sq.poly[1]) < 0.5);
  T.neg('each gate square\'s inner edge is on a ramp foot of the Forbidden City (918 m out on a gate axis), within 0.5 m',
    P => P.squares.length === 6 && P.squares.every(meets), X.plan({ lots: false, core: { foot: 930 } }), S);
  T.ok('the Way of Petitions is 22 m, the Way of the Ancestors 6 m, the others 30 m; each runs from its ramp foot to the decreed water',
    S.ways.map(w => w.gate + w.w).join() === 's22,sw30,nw30,n6,ne30,se30' && S.ways.every(w => Math.abs(Math.hypot(w.pts[1][0], w.pts[1][1]) - 1890) < 1e-3));
  T.ok('six closes of 33.8 ha between the core and the first water, each with a basin on its water axis 970 m out',
    S.closes.length === 6 && S.closes.every(c => Math.abs(c.area / 1e4 - 33.8) < 0.1 && Math.abs(Math.hypot(c.basin[0], c.basin[1]) - 4 * S.R.ward) < 0.01)); }

// ---------------------------------------------------------------- 9. the queries
T.ok('cellOf, norm and partOf agree with the records',
  S.wards.every(w => { const c = X.cellOf(S, w.c[0], w.c[1]); return c[0] === w.q && c[1] === w.r && Math.abs(X.norm(S, w.c[0], w.c[1]) - w.n) < 1e-4; }) &&
  X.partOf(S, 0, 0).part === 'core' && X.partOf(S, 0, 1000).part === 'close' && X.partOf(S, 0, 1260).sector === 's' && X.partOf(S, 0, 1700).part === 'outer');
T.ok('a street is a comb\'s edge (48.5 m) and 7.8 m between lot points', S.streets.every(s => Math.abs(Math.hypot(s.a[0] - s.b[0], s.a[1] - s.b[1]) - S.R.comb) < 0.01 && Math.abs(s.w - 7.785) < 0.01), S.streets.length + ' streets');

// ---------------------------------------------------------------- 9b. the strips' lots (rows)
{ const corrBy = {}, stripBy = {};
  S.strips.forEach(s => { stripBy[s.id] = s; });
  const faces = (r, P) => { if (!r.on) { const st = P.strips.find(s => s.id === r.strip); const dx = r.x - st.c[0], dz = r.z - st.c[1];
      return Math.sin(r.ry) * dx + Math.cos(r.ry) * dz > 0; }
    return true; };
  T.ok('every lot of a strip has a row record, and only those', S.rows.length === S.strips.reduce((n, s) => n + s.lots, 0) && S.count.rows === S.rows.length &&
    S.rows.every(r => stripBy[r.strip] && stripBy[r.strip].ward === r.ward), S.rows.length + ' rows');
  T.ok('row ids are unique and none is a comb lot\'s', new Set(S.rows.map(r => r.id)).size === S.rows.length && S.rows.every(r => /:r\./.test(r.id)) &&
    !S.lots.some(l => S.rows.some(r => r.id === l.id)));
  T.ok('a row turns by sixths', S.rows.every(r => { const k = r.ry / (Math.PI / 3); return Math.abs(k - Math.round(k)) < 1e-3; }));
  T.ok('most rows face the water or the Way that cut their comb', S.rows.filter(r => r.on).length / S.rows.length > 0.9, S.rows.filter(r => r.on).length + ' of ' + S.rows.length);
  /* a row that names its corridor faces it: the corridor's nearest point lies in front of the row */
  const ways = {}; S.ways.forEach(w => { ways[w.id] = w; });
  const front = r => { const w = S.waters.find(x => x.id === r.on); if (!w) return null;
    let best = Infinity, pt = null; for (let i = 0; i < 6; i++) { const a = w.poly[i], b = w.poly[(i + 1) % 6], vx = b[0] - a[0], vz = b[1] - a[1], L = vx * vx + vz * vz;
      let t = ((r.x - a[0]) * vx + (r.z - a[1]) * vz) / L; t = Math.max(0, Math.min(1, t)); const q = [a[0] + vx * t, a[1] + vz * t], d = Math.hypot(q[0] - r.x, q[1] - r.z);
      if (d < best) { best = d; pt = q; } }
    const want = Math.atan2(pt[0] - r.x, pt[1] - r.z); return Math.abs(Math.atan2(Math.sin(want - r.ry), Math.cos(want - r.ry))); };
  const onWater = S.rows.filter(r => S.waters.some(w => w.id === r.on));
  T.neg('a row on a ring water faces it, within half a sixth', P => P.every(r => front(r) <= Math.PI / 6 + 1e-6), onWater.map(r => Object.assign({}, r, { ry: r.ry + Math.PI })), onWater);
  T.ok('a row with no corridor faces out from its comb', S.rows.filter(r => !r.on).every(r => faces(r, S)));
  T.ok('no row without lots: true', X.plan({ id: 'fu', lots: false }).rows.length === 0); }

// ---------------------------------------------------------------- 10. one plan, one hash
{ const h = fnv(JSON.stringify(S)), gf = path.join(__dirname, 'golden-hex.json');
  if (WRITE) fs.writeFileSync(gf, JSON.stringify({ hash: h, count: S.count }, null, 1) + '\n');
  const gold = fs.existsSync(gf) ? JSON.parse(fs.readFileSync(gf, 'utf8')) : {};
  T.neg('the plan\'s hash is golden-hex.json\'s, and a second plan is the same', hh => hh === gold.hash && fnv(JSON.stringify(X.plan({ id: 'fu' }))) === h, fnv(JSON.stringify(X.plan({ id: 'fu', lot: 12.5 }))), h); }
T.done();
