#!/usr/bin/env node
/* settlements/theodiga/world/lay_villages.js: Theodiga's villages (PLAN-PROVINCE.md sections 4, 5 and 9a; P5), laid by core/hamlet
   (KHAMLET.village, the full Xanadu row) on the town's baked ground (godot/data/theodiga/town-ground.*, the dam frame: x east
   from the axis, z downstream, y up from the dam's foot), clear of the town's lots, ways and fields.
     - the dock village at the Ais Drai's mouth: fishing, about 120-150 people, its quay and works on the quay bench (+193, 2 m
       over Lake Theodiga), its landing at the shore wall, its main lane toward the trail up to the city's water quarter;
     - the bench village (A): farming, about 200-300 people, on the east bench south of the town, its lane toward the stairs'
       heads, its works toward the town's fields.
   The houses keep the owner's mix (9a: 70 % Scrap Xanadu, 20 % Qiblai, 10 % classic Xanadu, the Atitlan stone houses as
   the hill town draws it), drawn by weight from a Theodiga row; every key is a pack's (godot/data/xanadu-lake/kits).
   Writes godot/data/theodiga/villages-laid.json, the town drawer's lot and way format (xa_theodiga_town.gd merges it).
     node settlements/theodiga/world/lay_villages.js */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), {filename: f});
global.window = global;
load('core/rand/08-core-rand.js');
load('core/space/20-core-space.js');
load('core/city/33-city-strategies.js');
/* the kits' modular records (the slope forms the dock village's wall houses take, as lay_town.js loads them) */
['core/modhouse/10-core-modhouse.js', 'kits/xanadu/extra/88s-xs-mod-record.js', 'kits/xanadu/extra/88p-xa-mod-record.js', 'kits/xanadu/extra/88ob-xat-record.js',
 'kits/qiblai/src/89q6a-qb-mod-record.js'].forEach(load);
fs.readdirSync(path.join(ROOT, 'core', 'hamlet')).filter(f => /^\d\d-hamlet-.*\.js$/.test(f)).sort().forEach(f => load('core/hamlet/' + f));

const DATA = path.join(ROOT, 'godot', 'data', 'theodiga');
const LAKE = 190.9;           /* Lake Theodiga: THEO_LEVEL -530 over the foot -720.9 (xa_region_ground.gd) */
const WORLD = 4021;

/* ---------------------------------------------------------------- the ground */
const G = JSON.parse(fs.readFileSync(path.join(DATA, 'town-ground.json'), 'utf8'));
const GB = fs.readFileSync(path.join(DATA, 'town-ground.bin'));
const gAt = (ix, iz) => { ix = Math.max(0, Math.min(G.nx - 1, ix)); iz = Math.max(0, Math.min(G.nz - 1, iz)); return GB.readInt16LE((iz * G.nx + ix) * 2) / 10; };
const inBake = (x, z) => x >= G.x0 && z >= G.z0 && x <= G.x0 + (G.nx - 2) * G.step && z <= G.z0 + (G.nz - 2) * G.step;
const H = (x, z) => {
  const fx = (x - G.x0) / G.step, fz = (z - G.z0) / G.step, ix = Math.floor(fx), iz = Math.floor(fz), tx = fx - ix, tz = fz - iz;
  return (gAt(ix, iz) * (1 - tx) + gAt(ix + 1, iz) * tx) * (1 - tz) + (gAt(ix, iz + 1) * (1 - tx) + gAt(ix + 1, iz + 1) * tx) * tz;
};
const slope = (x, z) => { const e = 4; return Math.hypot(H(x + e, z) - H(x - e, z), H(x, z + e) - H(x, z - e)) / (2 * e); };

/* ---------------------------------------------------------------- what the town holds (kept clear) */
const TOWN = JSON.parse(fs.readFileSync(path.join(DATA, 'town-laid.json'), 'utf8'));
const KEEP = 14;              /* m kept clear round the town's lots and ways */
const busy = KSPACE.create({cell: 40});
for (const L of TOWN.lots) { const B = L.box || L, r = Math.hypot(B.w, B.d) / 2 + KEEP; busy.insert({x: B.x, z: B.z, r}, B.x, B.z, r); }
for (const w of TOWN.ways) for (const p of w.pts) { const r = (w.w || 4) / 2 + KEEP * 0.6; busy.insert({x: p[0], z: p[2], r}, p[0], p[2], r); }
for (const f of TOWN.fields) { const c = f.corners, cx = c.reduce((a, p) => a + p[0], 0) / c.length, cz = c.reduce((a, p) => a + p[1], 0) / c.length,
  r = Math.max(...c.map(p => Math.hypot(p[0] - cx, p[1] - cz))) + 4; busy.insert({x: cx, z: cz, r}, cx, cz, r); }
const clear = (x, z) => !busy.some(x, z, 80, it => Math.hypot(x - it.x, z - it.z) < it.r);

/* ---------------------------------------------------------------- the packs' boxes, and the Theodiga row */
const KITS = ['xanadu-scrap', 'qiblai', 'xanadu-atitlan', 'xanadu'];
const BOX = {};
for (const k of KITS) {
  const P = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'xanadu-lake', 'kits', k + '.glb.json'), 'utf8')).prototypes;
  for (const p of Object.values(P)) if (!BOX[p.key]) BOX[p.key] = {kit: k, w: p.w, d: p.d, h: p.h};
}
const dims = key => BOX[key] ? {w: BOX[key].w, d: BOX[key].d, h: BOX[key].h} : null;
/* the owner's mix by weight (9a): Scrap Xanadu's modular houses 7, Qiblai's 2, the Atitlan stone houses 1 */
const mix = (w, hh) => [['xa_scrap_mod_' + w, hh, 7], ['qb_mod_' + w, hh, 2], ['xa_atl_' + w + '~free', hh, 1]];
const ROW = (() => {
  const r = JSON.parse(JSON.stringify(KHAMLET.xanaduRow()));
  r.houses = {poor: mix('poor', 1), middling: mix('middle', 2), head: [['xa_scrap_mod_rich', 1, 1]], middlingShare: r.houses.middlingShare};
  /* the farmhouse the row names is not in the packs: Scrap Xanadu's farm stands for it */
  for (const f of Object.keys(r.works)) for (const w of r.works[f]) if (w.key === 'xa_farmhouse') w.key = 'xa_scrap_farm';
  return r;
})();

/* the dock village's own row: a fishing village of some 140 keeps a wayside shrine for its temple and the harbour's quay hall
   for its civic house (the row's temple and farm guild hall, 34 m across, are a large village's) */
const DOCK_ROW = Object.assign(JSON.parse(JSON.stringify(ROW)), {religious: 'xa_wayside_shrine', civic: 'xa_harbour_quay'});

/* ---------------------------------------------------------------- the wall quarter: houses up a slope on contour lanes */
/* What a village's flat ground cannot hold (the dock village's quay bench is 90 m across under the shore wall) steps up the
   slope as the hill town's terraces do (hill_town.js): contour lanes every DY of height, each lane's houses on its downhill
   side, front and door on the lane, back stepping down in the kits' undercrofts, the form the deepest that fits the drop
   under it (the kits' takes(), BASE_MAX of stone base below). A lighter copy of hill_town's house placer: that one is bound to
   the town's programme, quarters and terraces (its closures over the town's grid), so it cannot lay another slope; the forms,
   their seeds and their pack entries are the same, so the drawer draws these as it draws the town's. */
const WALL = {DY: 12, LANE_W: 3.2, GAP: 0.4, BASE_MAX: 2.4, SLOPE: [0.12, 1.3]};
const WI = ['poor', 'middle', 'rich'];
const XS_FORMS = ['flat', 'cellar', 'one', 'one-tall', 'two', 'two-tall'];
const pickForm = (T, drop) => { let f = null; for (const k of XS_FORMS) if (T[k] && drop >= T[k].drop - .05 && drop < T[k].take[1] + WALL.BASE_MAX) f = k; return f; };
const xsHouse = (w, form, v) => XSMOD.house({wealth: w, seed: KMODHOUSE.seedFor(33221, WI.indexOf(w), v), frame: w === 'rich' ? undefined : 'row', drop: form === 'flat' ? undefined : form});
const xsFoot = Hh => { const B = Hh.frame.boxes, T = Hh.frame.tanks || [];
  return {x0: Math.min(...B.map(b => b.cx - b.W / 2), ...T.map(t => t.cx - (t.r || 2))), x1: Math.max(...B.map(b => b.cx + b.W / 2), ...T.map(t => t.cx + (t.r || 2))),
    z0: Math.min(...B.map(b => b.cz - b.D / 2), ...T.map(t => t.cz - (t.r || 2))), z1: Math.max(...B.map(b => b.cz + b.D / 2 + 1.2), ...T.map(t => t.cz + (t.r || 2)))}; };
const qbHouse = (w, form, v) => QMOD.house({wealth: w, seed: KMODHOUSE.seedFor(33201, WI.indexOf(w), v), drop: form === 'flat' ? undefined : form});
const qbFoot = Hh => { const F = Hh.frame; return {x0: -Hh.lot.w / 2, x1: Hh.lot.w / 2, z0: F.cz - F.D / 2 - (F.nd > 0 ? QMOD.UNDER_BACK : 0), z1: F.cz + F.D / 2 + Math.max(.45, Hh.need.front)}; };
/* the ground under an oriented box (centre x, z; w along u, d along v; ry): lo, hi, the front edge's highest, the back edge's lowest */
function under(x, z, w, d, ry) {
  const c = Math.cos(ry), s = Math.sin(ry); let lo = 1e9, hi = -1e9, fMax = -1e9, bMin = 1e9, bad = false;
  for (let i = 0; i <= 4; i++) for (let j = 0; j <= 4; j++) {
    const a = (-1 + i / 2) * w / 2, b = (-1 + j / 2) * d / 2, px = x + a * c + b * s, pz = z - a * s + b * c;
    if (!inBake(px, pz)) { bad = true; continue; }
    const h = H(px, pz); if (h < LAKE + 1.5) bad = true;
    lo = Math.min(lo, h); hi = Math.max(hi, h); if (j === 4) fMax = Math.max(fMax, h); if (j === 0) bMin = Math.min(bMin, h); }
  return {bad, lo, hi, fMax, bMin};
}
function wallQuarter(V, need, taken) {
  /* the lanes: the contour at each DY over the quay, found walking east from the shore along z */
  const lanes = [], recs = [], ways = [];
  for (let k = 1; k <= V.wall.rows; k++) {
    const y = V.wall.y0 + k * WALL.DY, seg = [];
    for (let z = V.wall.z0; z <= V.wall.z1; z += 2) {
      let x = NaN; for (let u = V.wall.x0; u <= V.wall.x0 + 400; u += 1) if (H(u, z) >= y) { x = u; break; }
      const sl = isFinite(x) ? slope(x, z) : NaN;
      /* a jump in the contour (a spur's end, the dam's flank) ends the lane: smoothed across it the lane would zig-zag */
      const jump = seg.length && isFinite(x) && Math.abs(x - seg[seg.length - 1][0]) > 24;
      if (jump) { if (seg.length > 6) lanes.push({k, y, pts: seg.splice(0)}); else seg.length = 0; }
      if (!isFinite(x) || sl < WALL.SLOPE[0] || sl > WALL.SLOPE[1] || !clear(x, z)) { if (seg.length > 6) lanes.push({k, y, pts: seg.splice(0)}); else seg.length = 0; continue; }
      seg.push([x, z]); }
    if (seg.length > 6) lanes.push({k, y, pts: seg});
  }
  for (const L of lanes) { for (let p = 0; p < 3; p++) for (let i = 1; i < L.pts.length - 1; i++) L.pts[i][0] = (L.pts[i - 1][0] + 2 * L.pts[i][0] + L.pts[i + 1][0]) / 4;
    L.id = V.id + '.lane' + L.k + '.' + lanes.filter(q => q.k === L.k).indexOf(L);
    L.way = {cls: 'side', w: WALL.LANE_W, name: V.name + ' wall lane ' + L.k, village: V.id, row: L.id, pts: L.pts.map(([x, z]) => [+x.toFixed(2), +H(x, z).toFixed(3), +z.toFixed(2)])};
    ways.push(L.way); }
  /* a lane's point, tangent and downhill normal at arc length s */
  const along = (pts, s) => { let acc = 0; for (let i = 1; i < pts.length; i++) { const a = pts[i - 1], b = pts[i], l = Math.hypot(b[0] - a[0], b[1] - a[1]);
    if (acc + l >= s) { const t = (s - acc) / (l || 1), p = [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t], tg = [(b[0] - a[0]) / (l || 1), (b[1] - a[1]) / (l || 1)];
      let n = [tg[1], -tg[0]]; if (H(p[0] + n[0] * 4, p[1] + n[1] * 4) > H(p[0] - n[0] * 4, p[1] - n[1] * 4)) n = [-n[0], -n[1]]; return {p, n}; } acc += l; } return null; };
  const lenOf = pts => pts.reduce((a, p, i) => i ? a + Math.hypot(p[0] - pts[i - 1][0], p[1] - pts[i - 1][1]) : 0, 0);
  /* every lane's strip is kept clear of the houses (a deep house must not stand on the lane below) */
  const laneHit = R => ways.some(w => w.pts.some(p => KHAMLET.overlap(R, KHAMLET.rect(p[0], p[2], 1, 0, WALL.LANE_W, WALL.LANE_W), 0.1)));
  const hitTaken = R => taken.some(T => KHAMLET.overlap(R, T, 1.0));
  let nth = 0;
  const queue = need.slice();
  for (const L of lanes.sort((a, b) => a.k - b.k || (a.id < b.id ? -1 : 1))) {
    const len = lenOf(L.pts); let s = 3;
    while (s < len - 6 && queue.length) {
      const q = queue[0], wealth = q.wealth, v = (nth % 4), kind = nth % 10 === 2 || nth % 10 === 7 ? 'qb' : 'xs';
      const mk = form => kind === 'qb' ? qbFoot(qbHouse(wealth, form, v)) : xsFoot(xsHouse(wealth, form, v));
      const place = form => { const f = mk(form), w = f.x1 - f.x0, A = along(L.pts, s + w / 2); if (!A) return null;
        const o = [A.p[0] + A.n[0] * (WALL.LANE_W / 2 + WALL.GAP + f.z1), A.p[1] + A.n[1] * (WALL.LANE_W / 2 + WALL.GAP + f.z1)], ry = Math.atan2(-A.n[0], -A.n[1]);
        const cx = (f.x0 + f.x1) / 2, cz = (f.z0 + f.z1) / 2, bx = o[0] + cx * Math.cos(ry) + cz * Math.sin(ry), bz = o[1] - cx * Math.sin(ry) + cz * Math.cos(ry);
        return {f, w, o, ry, bx, bz, d: f.z1 - f.z0, g: under(bx, bz, w, f.z1 - f.z0, ry)}; };
      const P0 = place('one'); if (!P0 || P0.g.bad) { s += 3; continue; }
      const T = kind === 'qb' ? QMOD.takes(wealth) : XSMOD.takes(wealth), form = pickForm(T, P0.g.fMax - P0.g.bMin);
      const P = form && place(form);
      if (!P || P.g.bad || pickForm(T, P.g.fMax - P.g.bMin) !== form) { s += 3; continue; }
      const R = KHAMLET.rect(P.bx, P.bz, Math.cos(P.ry), -Math.sin(P.ry), P.w, P.d);
      if (laneHit(R) || hitTaken(R)) { s += 3; continue; }
      const Hf = kind === 'qb' ? qbHouse(wealth, form, v) : xsHouse(wealth, form, v), y = P.g.fMax;
      const frame = kind === 'xs' && wealth !== 'rich' ? 'row' : null, tag = [frame, form === 'flat' ? null : form].filter(Boolean).join('+');
      const key = (kind === 'qb' ? 'qb_mod_' : 'xa_scrap_mod_') + wealth + (tag ? '~' + tag : '');
      recs.push({role: 'house', key, kit: kind === 'qb' ? 'qiblai' : 'xanadu-scrap', wealth, households: q.households, x: P.o[0], z: P.o[1], y, ry: P.ry,
        w: P.w, d: P.d, form, base: y + (kind === 'qb' ? Hf.frame.yU : Hf.frame.yU), lane: L.id, box: {x: P.bx, z: P.bz, w: P.w, d: P.d, ry: P.ry}});
      taken.push(R); queue.shift(); nth++; s += P.w + 1.2; }
  }
  /* only the lanes with houses are kept (an empty lane is a scar up the wall); a stair up the fall line at the houses' middle,
     from the quay to the highest lane kept */
  const used = new Set(recs.map(r => r.lane)), kept = ways.filter(w => used.has(w.row));
  const out = kept.slice();
  if (recs.length) {
    const zm = recs.reduce((a, r) => a + r.z, 0) / recs.length, top = Math.max(...lanes.filter(L => used.has(L.id)).map(L => L.y)), st = [];
    for (let x = V.wall.x0; x < V.wall.x0 + 400; x += 2) { const h = H(x, zm); if (h > top + 0.5) break; if (h > LAKE + 1) st.push([x, +h.toFixed(3), +zm.toFixed(2)]); }
    if (st.length > 4) out.push({cls: 'stair', w: 2.6, name: V.name + ' stair', village: V.id, pts: st});
  }
  return {recs, ways: out, lanes: kept.length, left: queue.length};
}

/* ---------------------------------------------------------------- the villages */
const VILLAGES = [
  {id: 'th.village.dock', name: 'the dock village', focus: 'fishing', popMax: 120, site: {x: 330, z: -790}, link: {x: 320, z: -420},
   siteReach: 120, slopeMax: 0.22, row: 'dock', wall: {x0: 300, z0: -900, z1: -640, y0: 193, rows: 8}, tune: {siteR: 20, green: [16, 12], laneMax: 150, gap: [2, 5], setback: 1.5, pad: 1.0}, landing: {x: 286, z: -800, ux: -1, uz: 0}, resource: {x: 250, z: -800}},
  {id: 'th.village.bench', name: 'the bench village', focus: 'farming', popMax: 280, site: {x: 1180, z: -280}, link: {x: 1150, z: 20},
   siteReach: 400, slopeMax: 0.18, resource: {x: 1500, z: 20}}
];

const out = {format: 'krator-theodiga-villages', version: 1, from: 'settlements/theodiga/world/lay_villages.js',
  frame: TOWN.frame, lake: LAKE, villages: [], lots: [], ways: [], counts: {}};
for (const V of VILLAGES) {
  /* the quay bench is 90 m across: the dock village takes a smaller site, green and lanes (KHAMLET.TUNE, restored after) */
  const T0 = Object.assign({}, KHAMLET.TUNE); Object.assign(KHAMLET.TUNE, V.tune || {});
  const ok = (x, z) => inBake(x, z) && H(x, z) > LAKE + 1.2 && slope(x, z) <= V.slopeMax && clear(x, z);
  const v = KHAMLET.village({id: V.id, world: WORLD, culture: V.row === 'dock' ? DOCK_ROW : ROW, focus: V.focus, popMax: V.popMax, site: V.site, link: V.link,
    siteReach: V.siteReach, resource: V.resource, landing: V.landing, dims, ground: {ok}});
  Object.assign(KHAMLET.TUNE, T0);
  /* what the flat ground could not hold: the houses go up the wall (V.wall); anything else is an error */
  let wall = null;
  if (v.error && V.wall && /^could not place: /.test(v.error)) {
    const miss = v.error.replace(/^could not place: /, '').split(', ').filter(x => !/^\d+ houses$/.test(x));
    if (miss.length) { console.error(V.id + ': could not place ' + miss.join(', ')); process.exit(1); }
    const roofed = v.records.filter(r => r && r.role === 'house').reduce((a, r) => a + (r.households || 1), 0);
    let left = v.census.households - roofed; const need = [], st = KRAND.stream(KRAND.hash(WORLD, KHAMLET.idHash(V.id), 77));
    while (left > 0) { const mid = st.next() < ROW.houses.middlingShare; need.push({wealth: mid ? 'middle' : 'poor', households: mid ? 2 : 1}); left -= mid ? 2 : 1; }
    const taken = v.records.filter(Boolean).map(r => { const b = BOX[r.key]; return KHAMLET.rect(r.x, r.z, Math.cos(r.ry || 0), -Math.sin(r.ry || 0), b.w, b.d); });
    wall = wallQuarter(V, need, taken);
    if (wall.left) { console.error(V.id + ': ' + wall.left + ' houses found no place on the wall (' + wall.lanes + ' lanes)'); process.exit(1); }
    v.error = null;
  }
  if (v.error) { console.error(V.id + ': ' + v.error); process.exit(1); }
  let n = 0;
  for (const r of v.records) {
    const b = BOX[r.key];
    if (!b) { console.error(V.id + ': no pack holds ' + r.key); process.exit(1); }
    /* the footprint's corners: the lot stands on its lowest (es_town seats it there and draws the plinth up to it) */
    const c = Math.cos(r.ry || 0), s = Math.sin(r.ry || 0), hs = [];
    for (const [u, w] of [[-1, -1], [1, -1], [1, 1], [-1, 1], [0, 0]]) { const x = r.x + u * b.w / 2 * c + w * b.d / 2 * s, z = r.z - u * b.w / 2 * s + w * b.d / 2 * c; hs.push(H(x, z)); }
    const lo = Math.min(...hs), hi = Math.max(...hs);
    const wealth = /_rich/.test(r.key) ? 'rich' : /_middle/.test(r.key) ? 'middle' : 'poor';
    out.lots.push({id: V.id + '.' + (n++), village: V.id, key: r.key, kit: b.kit, v: KRAND.hash(WORLD, KHAMLET.idHash(V.id), n) % 4,
      cls: r.role === 'house' ? wealth : 'civic', civic: r.role !== 'house', kind: r.role === 'house' ? 'house' : 'civic', role: r.role,
      x: +r.x.toFixed(3), z: +r.z.toFixed(3), y: +lo.toFixed(3), ry: +(r.ry || 0).toFixed(4), w: b.w, d: b.d, h: b.h,
      people: r.role === 'house' ? Math.round((r.households || 1) * ROW.household) : 0, ground: {lo: +lo.toFixed(2), hi: +hi.toFixed(2)},
      box: {x: +r.x.toFixed(3), z: +r.z.toFixed(3), w: b.w, d: b.d, ry: +(r.ry || 0).toFixed(4)}});
    /* the landing stands out over the water: its deck at the lake's level, not on the lake bed (the drawer keeps fixed_y) */
    if (r.role === 'landing') { const L = out.lots[out.lots.length - 1]; L.y = +(LAKE + 0.3).toFixed(3); L.fixed_y = true;
      /* its inner edge against the shore wall: walked landward from its centre to the waterline, then back out by its half
         depth less a metre (core/hamlet sets it by the landing point, 17 m off the steep wall here) */
      /* slid along the shore (its tangent) to the nearest stretch where it clears the village's other buildings */
      const sw = v.landing && v.landing.seaward || [-1, 0], tg = [-sw[1], sw[0]];
      const others = v.records.filter(o => o && o !== r).map(o => { const ob = BOX[o.key]; return KHAMLET.rect(o.x, o.z, Math.cos(o.ry || 0), -Math.sin(o.ry || 0), ob.w, ob.d); });
      let best = null;
      for (let k = 0; k <= 30 && !best; k++) for (const sg of k ? [1, -1] : [1]) {
        const x0 = r.x + tg[0] * sg * k * 3, z0 = r.z + tg[1] * sg * k * 3; let t = 0;
        while (t < 80 && H(x0 - sw[0] * t, z0 - sw[1] * t) < LAKE) t += 0.5;
        const back = Math.max(0, t - (b.d / 2 - 1)), x = x0 - sw[0] * back, z = z0 - sw[1] * back;
        const R = KHAMLET.rect(x, z, Math.cos(L.ry), -Math.sin(L.ry), b.w, b.d);
        if (!others.some(o => KHAMLET.overlap(R, o, 0.3))) { best = [x, z]; break; } }
      if (!best) { console.error(V.id + ': the landing found no clear stretch of shore'); process.exit(1); }
      L.x = +best[0].toFixed(3); L.z = +best[1].toFixed(3);
      L.box.x = L.x; L.box.z = L.z;
      const g2 = under(L.x, L.z, b.w, b.d, L.ry); L.ground = {lo: +g2.lo.toFixed(2), hi: +g2.hi.toFixed(2)}; }
  }
  for (const r of (wall ? wall.recs : [])) {
    const b = BOX[r.key]; if (!b) { console.error(V.id + ': no pack holds ' + r.key); process.exit(1); }
    const g = under(r.box.x, r.box.z, r.box.w, r.box.d, r.box.ry);
    out.lots.push({id: V.id + '.' + (n++), village: V.id, key: r.key, kit: r.kit, v: r.form === 'flat' ? 0 : KRAND.hash(WORLD, KHAMLET.idHash(V.id), n) % 4,
      cls: r.wealth, civic: false, kind: 'house', role: 'house', x: +r.x.toFixed(3), z: +r.z.toFixed(3), y: +r.y.toFixed(3), ry: +r.ry.toFixed(4),
      w: +r.w.toFixed(3), d: +r.d.toFixed(3), h: 12, form: r.form, base: +r.base.toFixed(3), terrace: r.lane, people: Math.round(r.households * ROW.household),
      ground: {lo: +g.lo.toFixed(2), hi: +g.hi.toFixed(2)}, box: {x: +r.box.x.toFixed(3), z: +r.box.z.toFixed(3), w: +r.box.w.toFixed(3), d: +r.box.d.toFixed(3), ry: +r.box.ry.toFixed(4)}});
  }
  if (wall) out.ways.push(...wall.ways);
  for (const ln of v.lanes || []) {
    const pts = (ln.pts || [[ln.x0, ln.z0], [ln.x1, ln.z1]]).map(p => Array.isArray(p) ? p : [p.x, p.z]);
    const dense = [];
    for (let i = 1; i < pts.length; i++) { const a = pts[i - 1], b2 = pts[i], m = Math.max(1, Math.ceil(Math.hypot(b2[0] - a[0], b2[1] - a[1]) / 8));
      for (let k = i === 1 ? 0 : 1; k <= m; k++) { const x = a[0] + (b2[0] - a[0]) * k / m, z = a[1] + (b2[1] - a[1]) * k / m; dense.push([+x.toFixed(2), +H(x, z).toFixed(3), +z.toFixed(2)]); } }
    if (dense.length > 1) out.ways.push({cls: 'side', w: ln.w || KHAMLET.TUNE.laneW, name: V.name + ' lane', village: V.id, pts: dense});
  }
  const C = v.census, houses = out.lots.filter(l => l.village === V.id && l.role === 'house');
  const by = k => houses.filter(l => l.kit === k).length;
  out.villages.push({id: V.id, name: V.name, focus: V.focus, site: v.site, pop: C.pop, households: C.households, workers: C.workers,
    buildings: v.records.length, houses: houses.length, mix: {scrap: by('xanadu-scrap'), qiblai: by('qiblai'), atitlan: by('xanadu-atitlan')},
    landing: v.landing || null, vacant: v.vacant || 0});
  console.log(V.id + ': ' + C.pop + ' people, ' + v.records.length + ' buildings (' + houses.length + ' houses: scrap ' + by('xanadu-scrap') +
    ', qiblai ' + by('qiblai') + ', atitlan ' + by('xanadu-atitlan') + '), ' + (v.lanes || []).length + ' lanes' + (v.landing ? ', landing ' + JSON.stringify(v.landing).slice(0, 80) : ''));
}
out.counts = {villages: out.villages.length, lots: out.lots.length, ways: out.ways.length, people: out.villages.reduce((a, v) => a + v.pop, 0)};
fs.writeFileSync(path.join(DATA, 'villages-laid.json'), JSON.stringify(out) + '\n');
console.log('wrote godot/data/theodiga/villages-laid.json: ' + JSON.stringify(out.counts));
