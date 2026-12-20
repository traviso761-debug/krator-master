#!/usr/bin/env node
/* settlements/viridian/world/lay_villages.js: Misṭ-Gārḍan's villages (PLAN.md section 11, "Food: the valley village", and V7;
   settlements/theodiga/PLAN-PROVINCE.md P6), at the estate's own site, its own mount, on the estate's baked ground
   (godot/data/viridian/estate-ground.*, the PIN'S frame: x east up the hollow, z south, metres from sviridian001, y over the datum)
   and its lakes, streams and trails (estate-ground-features.json, estate-ground-lakes.bin: godot/tools/viridian_ground.gd
   --features). The owner (2026-12-16): the estate and its environs about 1,200 people in all; the estate holds 440.
     - the valley village: a core/hamlet farming village (rice in paddy, grain) on the valley floor below the hollow, about 450;
     - the tea-road village: a hamlet of about 280 on the road down to Qiblai, its teahouse the caravans' halt;
     - the dry garden's grange (qb_vt_grange, the estate's own pack: the walled yard, the lodge for ten, the drying shed, the bed)
       on the rain-shadow spur south-west of the house: the flattest ground at least 700 m out nearest 110 m under the pin (the
       drawn slope has no flat ground there: it found a shelf about 230 m under, 2 km out), on its own pad and terrace.
   The villages keep the owner's 70/20/10 house mix (Theodiga 9a), by core/hamlet and the Theodiga row (village_kit.js), clear of
   the estate's lots, ways, pads and tea terraces; every village joined by road to the estate's road and the drawn world's trails.
   Writes godot/data/viridian/villages-laid.json (the town drawer's format, the pin's frame: xa_viridian_mount.gd draws it with
   xa_theodiga_town.gd) and godot/data/viridian/grange-laid.json (the estate drawer's format, the PLACED frame: lay_estate.js PLACE).
     node settlements/viridian/world/lay_villages.js */
'use strict';
const fs = require('fs'), path = require('path');
const ROOT = path.join(__dirname, '..', '..', '..');
const VK = require('../../theodiga/world/village_kit.js');
VK.load(ROOT);

const DATA = path.join(ROOT, 'godot', 'data', 'viridian');
const WORLD = 4021;
const POP_TARGET = 1200;      /* the owner, 2026-12-16: the estate and its environs */

/* ---------------------------------------------------------------- the ground, its water */
const G = VK.bake(DATA, 'estate-ground');
const FE = JSON.parse(fs.readFileSync(path.join(DATA, 'estate-ground-features.json'), 'utf8'));
const LK = fs.readFileSync(path.join(DATA, 'estate-ground-lakes.bin')), LV = FE.lakes.map(k => +k.split('@')[1]);
const H = (x, z) => G.h(x, z);
const lakeNear = (x, z) => { if (!G.inside(x, z)) return 0; const i = Math.round((x - G.x0) / G.step), j = Math.round((z - G.z0) / G.step), l = LK[j * G.nx + i]; return l ? LV[l - 1] : 0; };
const wet = (x, z) => { const lv = lakeNear(x, z); return (lv && H(x, z) < lv + 0.3) || underLake(x, z); };
/* a lake's drawn water runs past its cells: a small lake is one sheet flooded over every joined hollow under its level
   (xa_region_ground.gd _lake_sheet). So a building keeps off any ground under a lake's level within LAKE_REACH of its cells: the
   valley floor's hollows under the two upper ponds (-507, -510) flood in the drawn world */
const LAKE_REACH = 300;
const LBOX = LV.map(() => [Infinity, Infinity, -Infinity, -Infinity]);
for (let j = 0; j < G.nz; j++) for (let i = 0; i < G.nx; i++) { const l = LK[j * G.nx + i]; if (!l) continue; const b = LBOX[l - 1], x = G.x0 + i * G.step, z = G.z0 + j * G.step;
  b[0] = Math.min(b[0], x); b[1] = Math.min(b[1], z); b[2] = Math.max(b[2], x); b[3] = Math.max(b[3], z); }
const underLake = (x, z) => { const h = H(x, z); for (let k = 0; k < LV.length; k++) { const b = LBOX[k];
  if (h < LV[k] + 1 && x > b[0] - LAKE_REACH && x < b[2] + LAKE_REACH && z > b[1] - LAKE_REACH && z < b[3] + LAKE_REACH) return true; } return false; };
const slope = (x, z) => { const e = 4; return Math.hypot(H(x + e, z) - H(x - e, z), H(x, z + e) - H(x, z - e)) / (2 * e); };

/* ---------------------------------------------------------------- the estate (kept clear) */
const EST = JSON.parse(fs.readFileSync(path.join(DATA, 'estate-laid.json'), 'utf8'));
const P = EST.frame.place, PC = Math.cos(P.rot), PS = Math.sin(P.rot);
/* lay_estate.js toPin, and its inverse */
const toPin = (x, z) => [P.cx + x * PC + z * PS, P.cz - x * PS + z * PC];
const toPlaced = (x, z) => { const dx = x - P.cx, dz = z - P.cz; return [dx * PC - dz * PS, dx * PS + dz * PC]; };
const KEEP = 20;              /* m kept clear round the estate's lots, pads and ways */
const busy = KSPACE.create({cell: 40});
for (const L of EST.lots) { const [x, z] = toPin(L.x, L.z), r = Math.hypot(L.w, L.d) / 2 + KEEP; busy.insert({x, z, r}, x, z, r); }
for (const p of EST.pads) for (let u = p.x0; u <= p.x1; u += 12) for (let v = p.z0; v <= p.z1; v += 12) { const [x, z] = toPin(u, v), r = 6 + KEEP / 2; busy.insert({x, z, r}, x, z, r); }
for (const w of EST.ways) for (let i = 1; i < w.pts.length; i++) { const a = w.pts[i - 1], b = w.pts[i], n = Math.ceil(Math.hypot(b[0] - a[0], b[2] - a[2]) / 6);
  for (let k = 0; k <= n; k++) { const [x, z] = toPin(a[0] + (b[0] - a[0]) * k / n, a[2] + (b[2] - a[2]) * k / n), r = (w.w || 4) / 2 + 8; busy.insert({x, z, r}, x, z, r); } }
/* the tea's terraces: the gardens' zones (the placed frame), and a margin */
const inPoly = (poly, x, z) => { let c = false; for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) { const [xi, zi] = poly[i], [xj, zj] = poly[j];
  if ((zi > z) !== (zj > z) && x < (xj - xi) * (z - zi) / (zj - zi) + xi) c = !c; } return c; };
const grow = (poly, m) => { const cx = poly.reduce((a, p) => a + p[0], 0) / poly.length, cz = poly.reduce((a, p) => a + p[1], 0) / poly.length;
  return poly.map(([x, z]) => [x + Math.sign(x - cx) * m, z + Math.sign(z - cz) * m]); };
const GARDENS = (EST.terraces || []).map(t => grow(t.zone.poly, 30));
const inGarden = (x, z) => { const [u, v] = toPlaced(x, z); return GARDENS.some(g => inPoly(g, u, v)); };
const clear = (x, z) => !busy.some(x, z, 80, it => Math.hypot(x - it.x, z - it.z) < it.r) && !inGarden(x, z);
/* the drawn world's trails and rivers, and the region's streams: no building on a trail's tread or in a stream's bed */
const wild = KSPACE.create({cell: 40});
for (const t of FE.idx_trails || []) for (const p of t.pts) wild.insert({x: p[0], z: p[1], r: 6}, p[0], p[1], 6);
for (const r of (FE.idx_rivers || []).concat(FE.rivers || [])) for (let i = 1; i < r.pts.length; i++) { const a = r.pts[i - 1], b = r.pts[i], n = Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1]) / 6);
  for (let k = 0; k <= n; k++) { const x = a[0] + (b[0] - a[0]) * k / n, z = a[1] + (b[1] - a[1]) * k / n; wild.insert({x, z, r: 12}, x, z, 12); } }
const clearWild = (x, z) => !wild.some(x, z, 40, it => Math.hypot(x - it.x, z - it.z) < it.r);

/* ---------------------------------------------------------------- the packs and the row */
const {BOX, dims} = VK.packs(ROOT, ['xanadu-scrap', 'qiblai', 'xanadu-atitlan', 'xanadu']);
const R = VK.rows(BOX), ROWS = {hamlet: R.hamlet, ROW: R.ROW};
const under = (x, z, w, d, ry) => { const c = Math.cos(ry), s = Math.sin(ry); let lo = 1e9, hi = -1e9, bad = false;
  for (let i = 0; i <= 4; i++) for (let j = 0; j <= 4; j++) { const a = (-1 + i / 2) * w / 2, b = (-1 + j / 2) * d / 2, px = x + a * c + b * s, pz = z - a * s + b * c;
    if (!G.inside(px, pz) || wet(px, pz)) bad = true; const h = H(px, pz); lo = Math.min(lo, h); hi = Math.max(hi, h); }
  return {bad, lo, hi}; };

/* ---------------------------------------------------------------- the villages */
const SITES = require('./villages_sites.json');
const VILLAGES = [
  /* the valley village: the estate's food (PLAN.md section 11), rice in paddy and grain on the floor below the hollow */
  Object.assign({id: 'vt.village.valley', name: 'the valley village', focus: 'farming', popMax: 450, siteReach: 380, slopeMax: 0.18, tune: {laneMax: 280},
    roads: [{to: 'estate'}], fields: {paddy: true}}, SITES.valley),
  /* the tea-road village: the caravans' halt on the road down to Qiblai (its teahouse the hall, a wayside shrine) */
  Object.assign({id: 'vt.village.tearoad', name: 'the tea-road village', focus: 'farming', popMax: 280, row: 'hamlet', siteReach: 300, slopeMax: 0.18,
    roads: [{to: 'estate'}, {to: 'trail'}, {to: 'village', id: 'vt.village.valley'}]}, SITES.tearoad)
];

const out = {format: 'krator-viridian-villages', version: 1, from: 'settlements/viridian/world/lay_villages.js',
  frame: {name: 'the pin\'s (estate-ground.json): x east, z south, metres from ' + EST.frame.table_id + ', y over the datum', datum_m: EST.frame.datum_m},
  villages: [], lots: [], ways: [], counts: {}};
const ENDS = {};
for (const V of VILLAGES) {
  const ok = (x, z) => G.inside(x, z) && !wet(x, z) && (!lakeNear(x, z) || H(x, z) > lakeNear(x, z) + 1.2) && slope(x, z) <= V.slopeMax && clear(x, z) && clearWild(x, z);
  let laid;
  try { laid = VK.layVillage({V, world: WORLD, row: ROWS[V.row] || R.ROW, ROW: R.ROW, BOX, dims, H, ok, out, lake: 0, under}); }
  catch (e) { console.error(e.message); process.exit(1); }
  for (const L of out.lots.filter(l => l.village === V.id)) { const B = L.box, r = Math.hypot(B.w, B.d) / 2 + 6; busy.insert({x: B.x, z: B.z, r}, B.x, B.z, r); }
  ENDS[V.id] = {green: laid.v.green, ends: laid.ends, v: laid.v};
}

/* ---------------------------------------------------------------- the dry garden's grange */
/* one piece of the estate's pack on its own pad (the placed frame, axis-aligned: the estate drawer's pads are), on the spur: the
   searched site within the window SITES.grange gives, nearest its height, flat across its pad, dry and clear */
const GR = {key: 'qb_vt_grange', w: 31, d: 27, h: 7, pad: 4};
const gs = SITES.grange;
let best = null;
for (let x = gs.x0; x <= gs.x1; x += 8) for (let z = gs.z0; z <= gs.z1; z += 8) {
  const [u, v] = toPlaced(x, z), hw = GR.w / 2 + GR.pad, hd = GR.d / 2 + GR.pad, hs = [];
  let bad = false;
  for (let a = -hw; a <= hw + .01; a += hw / 3) for (let b = -hd; b <= hd + .01; b += hd / 3) { const [px, pz] = toPin(u + a, v + b);
    if (!G.inside(px, pz) || wet(px, pz) || !clear(px, pz) || !clearWild(px, pz)) bad = true; hs.push(H(px, pz)); }
  /* the outstation: at least gs.far from the house (the great monastery's court), out on the spur */
  if (bad || Math.hypot(x - P.cx, z - P.cz) < gs.far) continue;
  const lo = Math.min(...hs), hi = Math.max(...hs), mean = hs.reduce((a, q) => a + q, 0) / hs.length;
  const score = (hi - lo) * 4 + Math.abs(mean - gs.y);
  if (hi - lo <= gs.drop && (!best || score < best.score)) best = {x, z, u, v, lo, hi, y: mean, score};
}
if (!best) { console.error('the grange: no site in its window'); process.exit(1); }
const gy = +(Math.round(best.y * 2) / 2).toFixed(1);
const grange = {format: 'krator-viridian-grange-laid', version: 1, from: 'settlements/viridian/world/lay_villages.js',
  frame: EST.frame, lots: [{id: 'vt.grange', key: GR.key, v: 0, kit: 'viridian', x: +best.u.toFixed(3), z: +best.v.toFixed(3), y: gy, ry: 0, w: GR.w, d: GR.d, h: GR.h, kind: 'farm', people: 10}],
  pads: [{id: 'terrace:grange', x0: +(best.u - GR.w / 2 - GR.pad).toFixed(2), z0: +(best.v - GR.d / 2 - GR.pad).toFixed(2), x1: +(best.u + GR.w / 2 + GR.pad).toFixed(2), z1: +(best.v + GR.d / 2 + GR.pad).toFixed(2), y: gy, skirt: 8}],
  ways: [], hedges: [], counts: {}};
console.log('the grange: pin (' + best.x + ', ' + best.z + '), placed (' + best.u.toFixed(0) + ', ' + best.v.toFixed(0) + '), y ' + gy + ' over the datum, its pad\'s ground ' + best.lo.toFixed(1) + '..' + best.hi.toFixed(1));
busy.insert({x: best.x, z: best.z, r: 26}, best.x, best.z, 26);

/* ---------------------------------------------------------------- the roads */
const ROAD = {W: 3.6, MAX_S: 0.45, K: 30, CLEAR: 3};
const RT = VK.Router({grid: G, H, K: ROAD.K, clear: ROAD.CLEAR, W: ROAD.W, blocked: (x, z) => { const lv = lakeNear(x, z); return (lv && H(x, z) < lv + 0.8) || underLake(x, z); }});
for (const L of EST.lots) { const [x, z] = toPin(L.x, L.z); RT.stampBox({x, z, w: L.w, d: L.d, ry: (L.ry || 0) + P.rot}); }
for (const L of out.lots) RT.stampBox(L.box);
RT.stampBox({x: best.x, z: best.z, w: GR.w, d: GR.d, ry: P.rot});
/* the estate's road: its way points (the pin's frame), the road's foot first */
/* (not a point on a pad or at a building: the road now runs on to the caravanserai's gate, lay_estate.js) */
const onPad = q => EST.pads.some(p => q[0] > p.x0 - 6 && q[0] < p.x1 + 6 && q[2] > p.z0 - 6 && q[2] < p.z1 + 6) || EST.lots.some(L => Math.hypot(q[0] - L.x, q[2] - L.z) < Math.hypot(L.w, L.d) / 2 + 6);
const estPts = EST.ways.filter(w => w.cls === 'road' || w.cls === 'way').flatMap(w => w.pts.filter(q => !onPad(q)).map(q => toPin(q[0], q[2]))).filter(q => RT.dryCell(q[0], q[1]));
const trailPts = (FE.idx_trails || []).flatMap(t => t.pts.filter(q => G.inside(q[0], q[1]) && RT.dryCell(q[0], q[1])).map(q => [q[0], q[1]]));
out.roads = [];
const road = (V, Rd, ends) => {
  const c0 = ends[0];
  let to = null, what = '';
  if (Rd.to === 'trail') { if (!trailPts.length) { console.log('  ' + V.id + ': no trail in the window'); return; } to = RT.nearestOf(c0, trailPts); what = 'the drawn road'; }
  else if (Rd.to === 'estate') { to = RT.nearestOf(c0, estPts); what = 'the estate\'s road'; }
  else if (Rd.to === 'village') { to = RT.nearestOf(c0, ENDS[Rd.id].ends); what = Rd.id; }
  const from = RT.nearestOf(to, ends);
  const r = RT.lay(V.id, Rd.name || V.name + ' road to ' + what.replace(/^vt\.village\./, 'the ') + (Rd.to === 'village' ? ' village' : ''), from, to, ROAD.MAX_S, {to: Rd.to, what});
  if (!r) { console.error(V.id + ': no road to ' + what); process.exit(1); }
  if (Rd.cls) { r.way.cls = Rd.cls; r.way.w = Rd.w; }
  r.rec.to = Rd.to;
  out.roads.push(r.rec);
  console.log('  road ' + V.id + ' -> ' + what + ': ' + r.rec.len + ' m' + (r.rec.stair ? ' (stepped)' : ''));
  return r.way;
};
/* a road laid joins its village's ends: a later road to that village meets it where it comes nearer (the tea road's way to the
   valley village joins the valley's road up the slope, not a second road beside it) */
for (const V of VILLAGES) for (const Rd of V.roads) { const w = road(V, Rd, ENDS[V.id].ends); if (!w) continue; out.ways.push(w);
  if (Rd.to !== 'village') for (let q = 2; q < w.pts.length - 2; q += 3) ENDS[V.id].ends.push([w.pts[q][0], w.pts[q][2]]); }
/* the grange's path: from its gate (its +z side, the placed frame) to the estate's nearest way */
{ const gate = toPin(best.u, best.v + GR.d / 2 + 2.5);   /* 2.5 m off its face: the path ends at its door (tools/check_streets.py) */
  const w = road({id: 'vt.grange', name: 'the grange'}, {to: 'estate', name: 'the grange path', cls: 'path', w: 2.4}, [gate]);
  /* into the placed frame (the estate drawer's) */
  grange.ways.push({cls: 'path', w: 2.4, name: 'the grange path', pts: w.pts.map(q => { const [u, v] = toPlaced(q[0], q[2]); return [+u.toFixed(2), q[1], +v.toFixed(2)]; })}); }

/* ---------------------------------------------------------------- the farmland */
/* the villages' fields, farmhouses and farm tracks (theodiga/world/village_kit.js layFarmland), after the roads: the valley
   village's floor in rice paddies where it is near level (PLAN.md section 11), grain and pulses on the rest; the tea-road
   village's grain, pulses and roots. Dry, off the lakes' flooded hollows, the streams and trails, the estate and its gardens */
/* a farm track's ground (village_kit.js routeTracks): dry, off a lake's water and brim; a stream's bed within 8 m costs a detour */
const dryOk = (x, z) => G.inside(x, z) && !wet(x, z) && (!lakeNear(x, z) || H(x, z) > lakeNear(x, z) + 1.2);
const RIVERS = KSPACE.create({cell: 40});
for (const r of (FE.idx_rivers || []).concat(FE.rivers || [])) for (let i = 1; i < r.pts.length; i++) { const a = r.pts[i - 1], b = r.pts[i], n = Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1]) / 4);
  for (let k = 0; k <= n; k++) { const x = a[0] + (b[0] - a[0]) * k / n, z = a[1] + (b[1] - a[1]) * k / n; RIVERS.insert({x, z}, x, z, 8); } }
const riverNear = (x, z) => RIVERS.some(x, z, 10, it => Math.hypot(x - it.x, z - it.z) < 8);
out.fields = []; out.farmland = [];
for (const V of VILLAGES) {
  const E = ENDS[V.id];
  const groundOk = (x, z) => G.inside(x, z) && !wet(x, z) && (!lakeNear(x, z) || H(x, z) > lakeNear(x, z) + 1.2) && clear(x, z) && clearWild(x, z) &&
    Math.hypot(x - best.x, z - best.z) > 60;
  out.farmland.push(VK.layFarmland({V, v: E.v, world: WORLD, H, groundOk, BOX, out, ends: E.ends, under, dryOk, riverNear}));
}
/* every way over a stream (the villages' lanes, the roads, the farm tracks) bridged where it crosses (village_kit.js bridges), on the
   streams as the open world draws them (the bake's `rivers`: region_streams, joined and meandered, the line carve_rivers cuts
   its bed on; the index's lines, `idx_rivers`, run up to 20 m off them: the first bridges stood on dry ground beside the stream) */
{ const t = VK.tidyLanes(out, H); console.log('  lanes tidied: ' + JSON.stringify(t)); }
VK.bridges(out, FE.rivers || [], H);
console.log('  bridges: ' + out.bridges.length);

const people = out.villages.reduce((a, v) => a + v.pop, 0), estate = 440;
out.counts = {villages: out.villages.length, lots: out.lots.length, ways: out.ways.length, fields: out.fields.length, bridges: out.bridges.length, people, grange: 10, estate, total: estate + people + 10, target: POP_TARGET};
grange.counts = {lots: 1, pads: 1, ways: grange.ways.length, people: 10};
fs.writeFileSync(path.join(DATA, 'villages-laid.json'), JSON.stringify(out) + '\n');
fs.writeFileSync(path.join(DATA, 'grange-laid.json'), JSON.stringify(grange) + '\n');
console.log('wrote godot/data/viridian/villages-laid.json and grange-laid.json: ' + JSON.stringify(out.counts));
