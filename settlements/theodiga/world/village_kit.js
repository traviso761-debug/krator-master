/* settlements/theodiga/world/village_kit.js: what a province's villages share, for a script that lays them on a baked ground
   (lay_villages.js, Theodiga's; settlements/viridian/world/lay_villages.js, Misṭ-Gārḍan's). [G data], node only.
     load(ROOT)            core/rand, core/space, core/city's strategies, the kits' modular records and core/hamlet, as globals
     packs(ROOT, kits)     every pack piece's box by key: {BOX, dims(key)} (godot/data/xanadu-lake/kits/<kit>.glb.json)
     rows(BOX)             the Xanadu row at the owner's 70/20/10 (Scrap Xanadu's modular houses 7, Qiblai's 2, the Atitlan stone
                           houses 1), and its variants: dock, hamlet, reed (the shallows' mat shed), mill (watermills)
     bake(dir, base)       a ground bake (int16 decimetres): {x0, z0, nx, nz, step, ..., inside(x, z), h(x, z)}
     layVillage(o)         one KHAMLET.village laid into o.out (lots, ways, villages), in the laid-town drawer's format; returns
                           {v, ends} (ends: its green and its lanes' far ends, for roads)
     Router(o)             the least-cost road on a grid: route(a, b, maxS), stampBox(box), nearestOf(p, list), dryCell(x, z)
   The village's lots stand on their footprint's lowest ground; a landing over the water at o.lake + 0.3 (fixed_y), slid along the
   shore to a stretch clear of the village's other buildings; every lane leaving the green runs on to its centre (the crossroads). */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');

function load(ROOT) {
  const ld = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), {filename: f});
  global.window = global;
  ld('core/rand/08-core-rand.js');
  ld('core/space/20-core-space.js');
  ld('core/city/33-city-strategies.js');
  ['core/modhouse/10-core-modhouse.js', 'kits/xanadu/extra/88s-xs-mod-record.js', 'kits/xanadu/extra/88p-xa-mod-record.js', 'kits/xanadu/extra/88ob-xat-record.js',
   'kits/qiblai/src/89q6a-qb-mod-record.js'].forEach(ld);
  fs.readdirSync(path.join(ROOT, 'core', 'hamlet')).filter(f => /^\d\d-hamlet-.*\.js$/.test(f)).sort().forEach(f => ld('core/hamlet/' + f));
}

function packs(ROOT, kits) {
  const BOX = {};
  for (const k of kits) {
    const P = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'xanadu-lake', 'kits', k + '.glb.json'), 'utf8')).prototypes;
    for (const p of Object.values(P)) if (!BOX[p.key]) BOX[p.key] = {kit: k, w: p.w, d: p.d, h: p.h};
  }
  return {BOX, dims: key => BOX[key] ? {w: BOX[key].w, d: BOX[key].d, h: BOX[key].h} : null};
}

function rows(BOX) {
  /* the owner's mix by weight (Theodiga 9a) */
  const mix = (w, hh) => [['xa_scrap_mod_' + w, hh, 7], ['qb_mod_' + w, hh, 2], ['xa_atl_' + w + '~free', hh, 1]];
  const ROW = JSON.parse(JSON.stringify(KHAMLET.xanaduRow()));
  ROW.houses = {poor: mix('poor', 1), middling: mix('middle', 2), head: [['xa_scrap_mod_rich', 1, 1]], middlingShare: ROW.houses.middlingShare};
  /* the farmhouse the row names is not in the packs: Scrap Xanadu's farm stands for it */
  for (const f of Object.keys(ROW.works)) for (const w of ROW.works[f]) if (w.key === 'xa_farmhouse') w.key = 'xa_scrap_farm';
  const cp = r => JSON.parse(JSON.stringify(r));
  /* a fishing village of some 140 keeps a wayside shrine for its temple and the harbour's quay hall for its civic house (the row's
     temple and farm guild hall, 34 m across, are a large village's) */
  const dock = Object.assign(cp(ROW), {religious: 'xa_wayside_shrine', civic: 'xa_harbour_quay'});
  /* a hamlet of about 100 keeps a wayside shrine and a teahouse for its temple and its hall */
  const hamlet = Object.assign(cp(ROW), {religious: 'xa_wayside_shrine', civic: 'xa_teahouse'});
  /* the shallows: the mat shed and its reed racks beside the boat sheds (the row's fishponds have no pack piece: left out) */
  const reed = (() => { const r = cp(hamlet), sh = KHAMLET.xanaduRow({shallows: true}).works.fishing.filter(w => BOX[w.key]);
    const t = sh.reduce((a, w) => a + w.share, 0); r.works.fishing = sh.map(w => Object.assign({}, w, {share: w.share / t})); return r; })();
  /* mills on a fall: the farming works' windmill a watermill */
  const mill = (() => { const r = cp(ROW); for (const w of r.works.farming) if (w.key === 'xa_windmill') { w.key = 'xa_watermill'; w.share = 0.15; } return r; })();
  return {ROW, dock, hamlet, reed, mill};
}

function bake(dir, base) {
  const M = JSON.parse(fs.readFileSync(path.join(dir, base + '.json'), 'utf8')), B = fs.readFileSync(path.join(dir, base + '.bin'));
  const at = (ix, iz) => { ix = Math.max(0, Math.min(M.nx - 1, ix)); iz = Math.max(0, Math.min(M.nz - 1, iz)); return B.readInt16LE((iz * M.nx + ix) * 2) / 10; };
  M.inside = (x, z) => x >= M.x0 && z >= M.z0 && x <= M.x0 + (M.nx - 2) * M.step && z <= M.z0 + (M.nz - 2) * M.step;
  M.h = (x, z) => { const fx = (x - M.x0) / M.step, fz = (z - M.z0) / M.step, ix = Math.floor(fx), iz = Math.floor(fz), tx = fx - ix, tz = fz - iz;
    return (at(ix, iz) * (1 - tx) + at(ix + 1, iz) * tx) * (1 - tz) + (at(ix, iz + 1) * (1 - tx) + at(ix + 1, iz + 1) * tx) * tz; };
  M.raw = at;
  return M;
}

/* one village: o = {V, world, row, ROW (the household size's row), BOX, dims, H, ok(x, z), out, lake (the landing's water level),
   under(x, z, w, d, ry) (a box's ground), extra(v) (what the flat ground could not hold: {recs, ways} or null; may clear v.error)} */
function layVillage(o) {
  const {V, world, BOX, H, out} = o;
  const T0 = Object.assign({}, KHAMLET.TUNE); Object.assign(KHAMLET.TUNE, V.tune || {});
  const v = KHAMLET.village({id: V.id, world, culture: o.row, focus: V.focus, popMax: V.popMax, site: V.site, link: V.link,
    siteReach: V.siteReach, resource: V.resource, landing: V.landing, dims: o.dims, ground: {ok: o.ok}});
  Object.assign(KHAMLET.TUNE, T0);
  const extra = o.extra ? o.extra(v) : null;
  if (v.error) throw new Error(V.id + ': ' + v.error);
  let n = 0;
  for (const r of v.records) {
    const b = BOX[r.key];
    if (!b) throw new Error(V.id + ': no pack holds ' + r.key);
    /* the footprint's corners: the lot stands on its lowest (es_town seats it there and draws the plinth up to it) */
    const c = Math.cos(r.ry || 0), s = Math.sin(r.ry || 0), hs = [];
    for (const [u, w] of [[-1, -1], [1, -1], [1, 1], [-1, 1], [0, 0]]) { const x = r.x + u * b.w / 2 * c + w * b.d / 2 * s, z = r.z - u * b.w / 2 * s + w * b.d / 2 * c; hs.push(H(x, z)); }
    const lo = Math.min(...hs), hi = Math.max(...hs);
    const wealth = /_rich/.test(r.key) ? 'rich' : /_middle/.test(r.key) ? 'middle' : 'poor';
    out.lots.push({id: V.id + '.' + (n++), village: V.id, key: r.key, kit: b.kit, v: KRAND.hash(world, KHAMLET.idHash(V.id), n) % 4,
      cls: r.role === 'house' ? wealth : 'civic', civic: r.role !== 'house', kind: r.role === 'house' ? 'house' : 'civic', role: r.role,
      x: +r.x.toFixed(3), z: +r.z.toFixed(3), y: +lo.toFixed(3), ry: +(r.ry || 0).toFixed(4), w: b.w, d: b.d, h: b.h,
      people: r.role === 'house' ? Math.round((r.households || 1) * o.ROW.household) : 0, ground: {lo: +lo.toFixed(2), hi: +hi.toFixed(2)},
      box: {x: +r.x.toFixed(3), z: +r.z.toFixed(3), w: b.w, d: b.d, ry: +(r.ry || 0).toFixed(4)}});
    /* the landing stands out over the water: its deck at the lake's level, not on the lake bed (the drawer keeps fixed_y); its inner
       edge against the shore (walked landward to the waterline, then back out by its half depth less a metre), slid along the
       shore to the nearest stretch where it clears the village's other buildings */
    if (r.role === 'landing') { const L = out.lots[out.lots.length - 1]; L.y = +(o.lake + 0.3).toFixed(3); L.fixed_y = true;
      const sw = v.landing && v.landing.seaward || [-1, 0], tg = [-sw[1], sw[0]];
      const others = v.records.filter(q => q && q !== r).map(q => { const ob = BOX[q.key]; return KHAMLET.rect(q.x, q.z, Math.cos(q.ry || 0), -Math.sin(q.ry || 0), ob.w, ob.d); });
      let best = null;
      for (let k = 0; k <= 30 && !best; k++) for (const sg of k ? [1, -1] : [1]) {
        const x0 = r.x + tg[0] * sg * k * 3, z0 = r.z + tg[1] * sg * k * 3; let t = 0;
        while (t < 80 && H(x0 - sw[0] * t, z0 - sw[1] * t) < o.lake) t += 0.5;
        const back = Math.max(0, t - (b.d / 2 - 1)), x = x0 - sw[0] * back, z = z0 - sw[1] * back;
        const R = KHAMLET.rect(x, z, Math.cos(L.ry), -Math.sin(L.ry), b.w, b.d);
        if (!others.some(q => KHAMLET.overlap(R, q, 0.3))) { best = [x, z]; break; } }
      if (!best) throw new Error(V.id + ': the landing found no clear stretch of shore');
      L.x = +best[0].toFixed(3); L.z = +best[1].toFixed(3);
      L.box.x = L.x; L.box.z = L.z;
      const g2 = o.under(L.x, L.z, b.w, b.d, L.ry); L.ground = {lo: +g2.lo.toFixed(2), hi: +g2.hi.toFixed(2)}; }
  }
  for (const r of (extra ? extra.recs : [])) {
    const b = BOX[r.key]; if (!b) throw new Error(V.id + ': no pack holds ' + r.key);
    const g = o.under(r.box.x, r.box.z, r.box.w, r.box.d, r.box.ry);
    out.lots.push({id: V.id + '.' + (n++), village: V.id, key: r.key, kit: r.kit, v: r.form === 'flat' ? 0 : KRAND.hash(world, KHAMLET.idHash(V.id), n) % 4,
      cls: r.wealth, civic: false, kind: 'house', role: 'house', x: +r.x.toFixed(3), z: +r.z.toFixed(3), y: +r.y.toFixed(3), ry: +r.ry.toFixed(4),
      w: +r.w.toFixed(3), d: +r.d.toFixed(3), h: 12, form: r.form, base: +r.base.toFixed(3), terrace: r.lane, people: Math.round(r.households * o.ROW.household),
      ground: {lo: +g.lo.toFixed(2), hi: +g.hi.toFixed(2)}, box: {x: +r.box.x.toFixed(3), z: +r.box.z.toFixed(3), w: +r.box.w.toFixed(3), d: +r.box.d.toFixed(3), ry: +r.box.ry.toFixed(4)}});
  }
  if (extra) out.ways.push(...extra.ways);
  for (const ln of v.lanes || []) {
    const pts = (ln.pts || [[ln.x0, ln.z0], [ln.x1, ln.z1]]).map(p => Array.isArray(p) ? p : [p.x, p.z]);
    /* core/hamlet starts each lane at the green's edge and leaves the green open: run every lane that leaves the green on to its
       centre, so the lanes meet in the village's crossroads (the owner, 2026-12-15: "bench village is missing its crossroads") */
    const gr = v.green;
    if (gr && Math.hypot(pts[0][0] - gr.x, pts[0][1] - gr.z) < Math.hypot(gr.w, gr.d) / 2 + 2) pts.unshift([gr.x, gr.z]);
    const dense = [];
    for (let i = 1; i < pts.length; i++) { const a = pts[i - 1], b2 = pts[i], m = Math.max(1, Math.ceil(Math.hypot(b2[0] - a[0], b2[1] - a[1]) / 8));
      for (let k = i === 1 ? 0 : 1; k <= m; k++) { const x = a[0] + (b2[0] - a[0]) * k / m, z = a[1] + (b2[1] - a[1]) * k / m; dense.push([+x.toFixed(2), +H(x, z).toFixed(3), +z.toFixed(2)]); } }
    if (dense.length > 1) out.ways.push({cls: 'side', w: ln.w || KHAMLET.TUNE.laneW, name: V.name + ' lane', village: V.id, pts: dense});
  }
  const lanes = out.ways.filter(w => w.village === V.id && / lane$/.test(w.name));
  const ends = [[v.green.x, v.green.z]].concat(lanes.map(w => [w.pts[w.pts.length - 1][0], w.pts[w.pts.length - 1][2]]));
  const C = v.census, houses = out.lots.filter(l => l.village === V.id && l.role === 'house');
  const by = k => houses.filter(l => l.kit === k).length;
  out.villages.push({id: V.id, name: V.name, focus: V.focus, site: v.site, pop: C.pop, households: C.households, workers: C.workers,
    green: v.green ? {x: +v.green.x.toFixed(2), z: +v.green.z.toFixed(2), w: v.green.w, d: v.green.d, ry: +v.green.ry.toFixed(4)} : null,
    buildings: v.records.length, houses: houses.length, mix: {scrap: by('xanadu-scrap'), qiblai: by('qiblai'), atitlan: by('xanadu-atitlan')},
    landing: v.landing || null, vacant: v.vacant || 0});
  console.log(V.id + ': ' + C.pop + ' people, ' + v.records.length + ' buildings (' + houses.length + ' houses: scrap ' + by('xanadu-scrap') +
    ', qiblai ' + by('qiblai') + ', atitlan ' + by('xanadu-atitlan') + '), ' + (v.lanes || []).length + ' lanes' + (v.landing ? ', landing ' + JSON.stringify(v.landing).slice(0, 80) : ''));
  return {v, ends};
}

/* the least-cost road on a grid G (a bake: x0, z0, nx, nz, step, h): 16 directions, its cost the length times (1 + K s^2) on the
   step's slope s, never a step over maxS, never through a blocked cell (o.blocked(x, z) at the start, stampBox later: a building
   and CLEAR round it); the cells round each end opened (an end may stand on a lane by a building). Thinned (Douglas-Peucker, 3 m),
   then laid every 8 m on H */
function Router(o) {
  const G = o.grid, H = o.H, RS = G.step, RNX = G.nx, RNZ = G.nz, K = o.K == null ? 30 : o.K, CLEAR = o.clear == null ? 3 : o.clear;
  const blocked = new Uint8Array(RNX * RNZ);
  if (o.blocked) for (let j = 0; j < RNZ; j++) for (let i = 0; i < RNX; i++) if (o.blocked(G.x0 + i * RS, G.z0 + j * RS)) blocked[j * RNX + i] = 1;
  const stampBox = B => { const c = Math.cos(B.ry || 0), s = Math.sin(B.ry || 0), hw = B.w / 2 + CLEAR, hd = B.d / 2 + CLEAR, R = Math.hypot(hw, hd);
    for (let j = Math.floor((B.z - R - G.z0) / RS); j <= Math.ceil((B.z + R - G.z0) / RS); j++) for (let i = Math.floor((B.x - R - G.x0) / RS); i <= Math.ceil((B.x + R - G.x0) / RS); i++) {
      if (i < 0 || j < 0 || i >= RNX || j >= RNZ) continue; const dx = G.x0 + i * RS - B.x, dz = G.z0 + j * RS - B.z, u = dx * c - dz * s, w = dx * s + dz * c;
      if (Math.abs(u) <= hw && Math.abs(w) <= hd) blocked[j * RNX + i] = 1; } };
  const MOVES = [[1, 0], [0, 1], [-1, 0], [0, -1], [1, 1], [1, -1], [-1, 1], [-1, -1], [2, 1], [1, 2], [-1, 2], [-2, 1], [-2, -1], [-1, -2], [1, -2], [2, -1]];
  const cellOf = (x, z) => [Math.round((x - G.x0) / RS), Math.round((z - G.z0) / RS)];
  function route(a, b, maxS) {
    const [ai, aj] = cellOf(a[0], a[1]), [bi, bj] = cellOf(b[0], b[1]), N = RNX * RNZ;
    const g = new Float64Array(N).fill(Infinity), from = new Int32Array(N).fill(-1), shut = new Uint8Array(N);
    const open = (i, j) => Math.hypot(i - ai, j - aj) <= 2 || Math.hypot(i - bi, j - bj) <= 2;
    const hc = (i, j) => Math.hypot(i - bi, j - bj) * RS;
    const heap = []; const push = (k, f) => { heap.push([f, k]); let c = heap.length - 1; while (c > 0) { const p = (c - 1) >> 1; if (heap[p][0] <= heap[c][0]) break; [heap[p], heap[c]] = [heap[c], heap[p]]; c = p; } };
    const pop = () => { const top = heap[0], last = heap.pop(); if (heap.length) { heap[0] = last; let c = 0; for (;;) { const l = 2 * c + 1, r = l + 1; let m = c;
      if (l < heap.length && heap[l][0] < heap[m][0]) m = l; if (r < heap.length && heap[r][0] < heap[m][0]) m = r; if (m === c) break; [heap[m], heap[c]] = [heap[c], heap[m]]; c = m; } } return top; };
    const s0 = aj * RNX + ai, t = bj * RNX + bi; g[s0] = 0; push(s0, hc(ai, aj));
    while (heap.length) { const [, k] = pop(); if (shut[k]) continue; shut[k] = 1; if (k === t) break;
      const i = k % RNX, j = (k - i) / RNX, h0 = G.h(G.x0 + i * RS, G.z0 + j * RS);
      for (const [di, dj] of MOVES) { const ni = i + di, nj = j + dj; if (ni < 0 || nj < 0 || ni >= RNX || nj >= RNZ) continue; const nk = nj * RNX + ni;
        if (shut[nk] || (blocked[nk] && !open(ni, nj))) continue;
        const L = Math.hypot(di, dj) * RS, sl = Math.abs(G.h(G.x0 + ni * RS, G.z0 + nj * RS) - h0) / L; if (sl > maxS) continue;
        const c = g[k] + L * (1 + K * sl * sl); if (c < g[nk]) { g[nk] = c; from[nk] = k; push(nk, c + hc(ni, nj)); } } }
    if (from[t] < 0) return null;
    const pts = []; for (let k = t; k >= 0; k = from[k]) { const i = k % RNX, j = (k - i) / RNX; pts.push([G.x0 + i * RS, G.z0 + j * RS]); if (k === s0) break; }
    pts.reverse(); pts[0] = [a[0], a[1]]; pts[pts.length - 1] = [b[0], b[1]];
    const dp = (P, e) => { if (P.length < 3) return P; let m = 0, im = 0; const [x0, z0] = P[0], [x1, z1] = P[P.length - 1], l = Math.hypot(x1 - x0, z1 - z0) || 1;
      for (let q = 1; q < P.length - 1; q++) { const d = Math.abs((P[q][0] - x0) * (z1 - z0) - (P[q][1] - z0) * (x1 - x0)) / l; if (d > m) { m = d; im = q; } }
      return m > e ? dp(P.slice(0, im + 1), e).slice(0, -1).concat(dp(P.slice(im), e)) : [P[0], P[P.length - 1]]; };
    const T = dp(pts, 3), dense = [];
    for (let q = 1; q < T.length; q++) { const p0 = T[q - 1], p1 = T[q], m = Math.max(1, Math.ceil(Math.hypot(p1[0] - p0[0], p1[1] - p0[1]) / 8));
      for (let k = q === 1 ? 0 : 1; k <= m; k++) { const x = p0[0] + (p1[0] - p0[0]) * k / m, z = p0[1] + (p1[1] - p0[1]) * k / m; dense.push([+x.toFixed(2), +H(x, z).toFixed(3), +z.toFixed(2)]); } }
    return {pts: dense, cost: g[t]};
  }
  const nearestOf = (p, list) => { let best = null, bd = Infinity; for (const q of list) { const d = Math.hypot(q[0] - p[0], q[1] - p[1]); if (d < bd) { bd = d; best = q; } } return best; };
  const dryCell = (x, z) => { const [i, j] = cellOf(x, z); return !blocked[j * RNX + i]; };
  /* a road of what (at most maxS; where the ground allows none, a stepped path up to 0.8): the way, and its record */
  function lay(village, name, from, to, maxS, rec) {
    let r = route(from, to, maxS), stair = false;
    if (!r) { r = route(from, to, 0.8); stair = !!r; }
    if (!r) return null;
    let L = 0; for (let q = 1; q < r.pts.length; q++) L += Math.hypot(r.pts[q][0] - r.pts[q - 1][0], r.pts[q][2] - r.pts[q - 1][2]);
    return {way: {cls: stair ? 'stair' : 'road', w: stair ? 2.6 : (o.W || 3.6), name, village, road: true, pts: r.pts},
      rec: Object.assign({village}, rec || {}, {stair, len: Math.round(L), from: from.map(v => +v.toFixed(1)), at: to.map(v => +v.toFixed(1))})};
  }
  return {route, stampBox, nearestOf, dryCell, lay, blocked};
}

module.exports = {load, packs, rows, bake, layVillage, Router};
