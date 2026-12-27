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
  /* kits/crops: what a field grows (layFarmland) */
  ['10-crop-core.js', '20-crop-records.js', '21-crop-termites.js', '22-crop-material.js', '24-crop-vale-wild.js', '40-crop-query.js'].forEach(f => ld('kits/crops/src/' + f));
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
    siteReach: V.siteReach, resource: V.resource, landing: V.landing, dims: o.dims, ground: {ok: o.ok},
    /* a farming village's farmhouses stand on their holdings in its farmland (layFarmland), not in the village */
    worksOut: V.focus === 'farming' && V.fields !== false ? ['xa_scrap_farm'] : undefined});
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
    if (r.role === 'landing') { const L = out.lots[out.lots.length - 1]; L.y = +(o.lake + (r.key === 'xa_quay' ? 0 : 0.3)).toFixed(3); L.fixed_y = true;   /* xa_quay's origin is its waterline (godot/xanadu/xa_shore.gd) */
      L.water = true;   /* a deck over the water a lane runs out onto (tools/check_streets.py counts no water lot on a way) */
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

/* THE FARMLAND round a farming village (core/hamlet 14, KHAMLET.farmland; PLAN-PROVINCE.md "Fields"): the land its people need in
   crop (KHAMLET.farmNeed: 0.075 ha a person, permanent fields in rotation, no fallow year: the town's fields are the same), in
   parcels on the world's grid out from its fields' centre (V.fields.centre, else V.resource, else its green) over ground o.groundOk
   takes and no building, lane, road or other village's field touches; core/hamlet's held-out farmhouses (`outWorks`: the row's
   farmhouse, Scrap Xanadu's farm) on a yard parcel each, every other parcel the nearest farmhouse's, a farm track from the
   village's nearest lane end through the holdings. A block of FARM.block parcels a side grows one crop: grain, pulse or a root
   (the rotation's buckets, as the town's), a paddy village's floor rice in paddy where it is near level (V.fields.paddy: the
   lake zone's rice), each named by kits/crops (CROPS.pick on the Xanadu vale's rain-fed crops, seeded by the block).
   o = {V, v (KHAMLET.village's), world, H, groundOk(x, z), BOX, out, ends ([[x, z]]: the green and the lanes' far ends),
        under(x, z, w, d, ry)}. Writes out.fields ({id, village, farm (its farmhouse's lot id), crop, bucket, cropName, kind ('field'
   | 'paddy'), corners [[x, z] x 4]}), the farmhouses into out.lots and the tracks into out.ways; returns the farmland's report */
const FIELD = {parcel: 40, block: 2, margin: 1.0, clear: 2.5, trackW: 3.0, paddySlope: 0.10, yardRelief: 8.0};
let VALE = null, LAKE_CROPS = null;
function cropFor(bucket, world, salt) {
  if (!VALE) { const R = CROPS.forBiome('xanadu'); VALE = R.filter(r => r.zone === 'vale' && (r.how === 'rain' || r.how === 'irrigated')); LAKE_CROPS = R.filter(r => r.zone === 'lake'); }
  if (bucket === 'rice') { const r = LAKE_CROPS.find(q => q.crop.id === 'rice'); return {crop: 'rice', bucket: 'grain', cropName: r ? r.crop.name : 'rice'}; }
  const r = CROPS.pick(VALE, bucket, {seed: world, salt});
  return r ? {crop: r.crop.id, bucket, cropName: r.crop.name} : {crop: bucket, bucket, cropName: bucket};
}
function layFarmland(o) {
  const {V, v, world, H, BOX, out} = o, F = V.fields || {}, P = FIELD.parcel;
  const fw = (v.outWorks || []).find(w => w.key === 'xa_scrap_farm' || w.key === 'xa_farmhouse');
  const fkey = 'xa_scrap_farm', fb = BOX[fkey];
  if (!fb) throw new Error(V.id + ': no pack holds ' + fkey);
  /* what the parcels keep off: every lot (a circle round its box), every way's points, every field laid so far */
  const keep = KSPACE.create({cell: 40});
  for (const L of out.lots) { const B = L.box || L, r = Math.hypot(B.w, B.d) / 2 + FIELD.clear; keep.insert({x: B.x, z: B.z, r}, B.x, B.z, r); }
  for (const w of out.ways) for (const p of w.pts) { const r = (w.w || 4) / 2 + FIELD.clear; keep.insert({x: p[0], z: p[2], r}, p[0], p[2], r); }
  for (const f of out.fields || []) { const c = f.corners, x = (c[0][0] + c[2][0]) / 2, z = (c[0][1] + c[2][1]) / 2, r = Math.hypot(c[2][0] - c[0][0], c[2][1] - c[0][1]) / 2; keep.insert({x, z, r}, x, z, r); }
  /* a square parcel touches an item when the item's circle reaches into the square (its half side h) */
  const avoid = (x, z) => keep.some(x, z, P, it => Math.max(0, Math.abs(it.x - x) - P / 2) ** 2 + Math.max(0, Math.abs(it.z - z) - P / 2) ** 2 < it.r * it.r);
  const slope = (x, z) => { const e = 4; return Math.max(Math.abs(H(x + e, z) - H(x - e, z)), Math.abs(H(x, z + e) - H(x, z - e))) / (2 * e); };
  /* a parcel's ground: its middle and corners taken, its slope the steepest of the five (a paddy's floor is near level) */
  const crops = F.paddy ? [{crop: 'rice', kind: 'paddy', w: 3, maxSlope: FIELD.paddySlope}, {crop: 'grain', kind: 'field', w: 1}, {crop: 'pulse', kind: 'field', w: 1}]
    : [{crop: 'grain', kind: 'field', w: 1}, {crop: 'pulse', kind: 'field', w: 1}, {crop: 'tuber', kind: 'field', w: 1}];
  const centre = F.centre || V.resource || {x: v.green.x, z: v.green.z};
  const ends = o.ends || [[v.green.x, v.green.z]];
  let from = ends[0], bd = Infinity; for (const e of ends) { const d = Math.hypot(e[0] - centre.x, e[1] - centre.z); if (d < bd) { bd = d; from = e; } }
  const need = KHAMLET.farmNeed(v.census.pop, {fallow: 0});
  const Fm = KHAMLET.farmland({id: V.id + ':farmland', world, centre: {x: centre.x, z: centre.z}, hands: need.hands, crops, parcel: P, block: FIELD.block, fallow: 0,
    rMax: F.rMax == null ? 1400 : F.rMax, ground: {ok: o.groundOk, h: H, slope}, avoid, farms: fw ? {key: fkey, n: fw.n, box: {w: fb.w, d: fb.d, h: fb.h}} : undefined, from: {x: from[0], z: from[1]}});
  out.fields = out.fields || [];
  const lotId = {};
  let n = out.lots.filter(l => l.village === V.id).length;
  /* a farmhouse squared to the parcel grid, facing the edge of its yard nearest the way it was turned to (the tracks run on the
     grid's lines: TRACKS below) */
  for (const r of Fm.records) r.ry = Math.round(r.ry / (Math.PI / 2)) * (Math.PI / 2);
  /* a yard over a drop (core/hamlet reads a parcel's slope at its middle: the falls village's farmhouse stood on 23 m of relief, its
     yard half over a scarp) moves to the nearest parcel (its holding's or, a yard set apart with none, a neighbour's) whose ground under the farmhouse falls no more than
     FIELD.yardRelief; the parcel it leaves is not sown */
  for (const r of Fm.records) {
    const g = o.under(r.x, r.z, fb.w, fb.d, r.ry); if (g.hi - g.lo <= FIELD.yardRelief) continue;
    const own = Fm.parcels.filter(p => p.state !== 'yard' && p.state !== 'scarp').sort((a, b) => Math.hypot(a.x - r.x, a.z - r.z) - Math.hypot(b.x - r.x, b.z - r.z));
    const to = own.find(p => { const q = o.under(p.x, p.z, fb.w, fb.d, r.ry); return !q.bad && q.hi - q.lo <= FIELD.yardRelief; });
    if (!to) { console.log('  ' + V.id + ': farm ' + r.farm + ' over a drop (' + (g.hi - g.lo).toFixed(1) + ' m), no level parcel'); continue; }
    const old = Fm.parcels.find(p => p.state === 'yard' && Math.abs(p.x - r.x) < 1e-6 && Math.abs(p.z - r.z) < 1e-6); if (old) old.state = 'scarp';
    to.state = 'yard'; to.farm = r.farm; r.x = to.x; r.z = to.z;
  }
  const T = routeTracks(o, Fm, P, fb);
  for (const r of Fm.records) {
    const g = o.under(r.x, r.z, fb.w, fb.d, r.ry);
    const id = V.id + '.' + (n++); lotId[r.farm] = id;
    out.lots.push({id, village: V.id, key: fkey, kit: fb.kit, v: KRAND.hash(world, KHAMLET.idHash(V.id), n) % 4, cls: 'civic', civic: true, kind: 'civic', role: 'works', farm: r.farm,
      x: +r.x.toFixed(3), z: +r.z.toFixed(3), y: +g.lo.toFixed(3), ry: +r.ry.toFixed(4), w: fb.w, d: fb.d, h: fb.h, people: 0, ground: {lo: +g.lo.toFixed(2), hi: +g.hi.toFixed(2)},
      box: {x: +r.x.toFixed(3), z: +r.z.toFixed(3), w: fb.w, d: fb.d, ry: +r.ry.toFixed(4)}});
  }
  const ins = FIELD.trackW / 2 + 0.6, crossed = T.crossed;
  for (const p of Fm.parcels) {
    if (p.state === 'yard' || p.state === 'scarp') continue;
    /* a side with a track on its line stands back from the track's tread, the others FIELD.margin from the parcel's edge */
    const a0 = Math.round((p.x - P / 2 - T.gx0) / T.S), b0 = Math.round((p.z - P / 2 - T.gz0) / T.S);
    /* a side's line within the parcel, or a track at either of its corners (along the line past it, or across), sets it back */
    const side = (...E) => E.some(e => T.used.has(e)) ? ins : FIELD.margin;
    const V2 = (a, b) => 'v:' + a + ',' + b, H2 = (a, b) => 'h:' + a + ',' + b;
    const xw = p.x - P / 2 + side(V2(a0, b0 - 1), V2(a0, b0), V2(a0, b0 + 1), V2(a0, b0 + 2), H2(a0 - 1, b0), H2(a0 - 1, b0 + 2));
    const xe = p.x + P / 2 - side(V2(a0 + 2, b0 - 1), V2(a0 + 2, b0), V2(a0 + 2, b0 + 1), V2(a0 + 2, b0 + 2), H2(a0 + 2, b0), H2(a0 + 2, b0 + 2));
    const zs = p.z - P / 2 + side(H2(a0 - 1, b0), H2(a0, b0), H2(a0 + 1, b0), H2(a0 + 2, b0), V2(a0, b0 - 1), V2(a0 + 2, b0 - 1));
    const zn = p.z + P / 2 - side(H2(a0 - 1, b0 + 2), H2(a0, b0 + 2), H2(a0 + 1, b0 + 2), H2(a0 + 2, b0 + 2), V2(a0, b0 + 2), V2(a0 + 2, b0 + 2));
    /* a track's leg off the grid (from the village's lane end to the grid) takes the parcels it crosses */
    if (crossed(xw, xe, zs, zn)) continue;
    const c = cropFor(p.crop, world, p.block[0] * 7919 + p.block[1]);
    out.fields.push(Object.assign({id: p.id, village: V.id, farm: lotId[p.farm] || null}, c, {kind: p.kind, state: p.state,
      corners: [[+xw.toFixed(2), +zs.toFixed(2)], [+xe.toFixed(2), +zs.toFixed(2)], [+xe.toFixed(2), +zn.toFixed(2)], [+xw.toFixed(2), +zn.toFixed(2)]]}));
  }
  for (const t of T.tracks) {
    const pts = [];
    for (let i = 1; i < t.pts.length; i++) { const a = t.pts[i - 1], b = t.pts[i], m = Math.max(1, Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1]) / 8));
      for (let k = i === 1 ? 0 : 1; k <= m; k++) { const x = a[0] + (b[0] - a[0]) * k / m, z = a[1] + (b[1] - a[1]) * k / m; pts.push([+x.toFixed(2), +H(x, z).toFixed(3), +z.toFixed(2)]); } }
    out.ways.push({cls: 'track', w: FIELD.trackW, name: V.name + ' farm track', village: V.id, farm: t.farm == null ? null : lotId[t.farm], pts});
  }
  const fields = out.fields.filter(f => f.village === V.id), ha = (P - 2 * FIELD.margin) ** 2 / 1e4;
  const rep = {village: V.id, need: need.inCrop, inCropHa: Fm.inCropHa, capped: Fm.capped, parcels: fields.length, paddies: fields.filter(f => f.kind === 'paddy').length,
    farms: Fm.records.length, tracks: T.tracks.length, offGrid: T.straight, sownHa: +(fields.length * ha).toFixed(1)};
  console.log('  farmland ' + V.id + ': ' + rep.parcels + ' parcels (' + rep.paddies + ' paddies), ' + Fm.inCropHa + ' of ' + need.inCrop + ' ha' + (Fm.capped ? ' (capped)' : '') + ', ' + rep.farms + ' farms');
  return rep;
}

/* TRACKS (the owner, 2026-12-16: "here the road runs thru an orchard and over a stream with no bridge"; "here the road gets
   covered by a field"): core/hamlet joins each farmhouse to the network with a straight line, which ran across the fields, through
   the farmhouses it left from and over the streams. Here a farm track runs on the parcel grid's lines, between the fields: the
   lattice of the lines at half a parcel's step, a track the cheapest way from the network so far to the middle of its yard's
   front edge (its length times the slope's cost, never within the track's half tread and 1 m of a building, never on a lake's
   water (o.dryOk), a stream crossed only where no detour of RIVER_COST metres is (o.riverNear): a crossing gets a bridge,
   bridges() below), then a short leg to the farmhouse's door. The village's lane end joins the lattice's nearest open node with a
   straight leg, which takes the parcels it crosses. Returns {tracks [{farm, pts [[x, z]]}], used (the lattice's edges, 'h:a,b' |
   'v:a,b'), gx0, gz0, S (the lattice's step), crossed(x0, x1, z0, z1), straight (tracks left straight: no way on the grid)} */
const RIVER_COST = 300, TRACK_MAX_S = 0.35;
function routeTracks(o, Fm, P, fb) {
  const H = o.H, S = P / 2, half = FIELD.trackW / 2 + 1.0;
  const p0 = Fm.parcels[0], gx0 = p0.x - P / 2, gz0 = p0.z - P / 2;
  /* the lattice's extent: the parcels, the village's end and a margin */
  let ax = Infinity, az = Infinity, bx = -Infinity, bz = -Infinity;
  const grow = (x, z) => { ax = Math.min(ax, x); az = Math.min(az, z); bx = Math.max(bx, x); bz = Math.max(bz, z); };
  for (const p of Fm.parcels) grow(p.x, p.z);
  const root = Fm.tracks.length ? Fm.tracks[0].pts[0] : [Fm.centre.x, Fm.centre.z]; grow(root[0], root[1]);
  const A0 = Math.floor((ax - 2 * P - gx0) / (2 * S)) * 2, B0 = Math.floor((az - 2 * P - gz0) / (2 * S)) * 2;
  const NA = Math.ceil((bx + 2 * P - gx0) / S) - A0 + 1, NB = Math.ceil((bz + 2 * P - gz0) / S) - B0 + 1;
  const X = a => gx0 + a * S, Z = b => gz0 + b * S, id = (a, b) => (b - B0) * NA + (a - A0);
  /* the buildings: every lot's box, turned */
  const boxes = KSPACE.create({cell: 40});
  for (const L of o.out.lots) { const B = L.box || L, r = Math.hypot(B.w, B.d) / 2 + half; boxes.insert(B, B.x, B.z, r); }
  for (const r of Fm.records) { const B = {x: r.x, z: r.z, w: fb.w, d: fb.d, ry: r.ry}; boxes.insert(B, B.x, B.z, Math.hypot(B.w, B.d) / 2 + half); }
  const inBox = (x, z) => boxes.some(x, z, 40, B => { const c = Math.cos(B.ry || 0), s = Math.sin(B.ry || 0), dx = x - B.x, dz = z - B.z, u = dx * c - dz * s, w = dx * s + dz * c;
    return Math.abs(u) <= B.w / 2 + half && Math.abs(w) <= B.d / 2 + half; });
  const dry = o.dryOk || (() => true), wet = o.riverNear || (() => false);
  /* an edge's cost (Infinity: shut) */
  const ecost = (x0, z0, x1, z1) => {
    let river = false;
    for (let k = 0; k <= 5; k++) { const x = x0 + (x1 - x0) * k / 5, z = z0 + (z1 - z0) * k / 5; if (inBox(x, z) || !dry(x, z)) return Infinity; if (wet(x, z)) river = true; }
    const s = Math.abs(H(x1, z1) - H(x0, z0)) / S; if (s > TRACK_MAX_S) return Infinity;
    return S * (1 + 30 * s * s) + (river ? RIVER_COST : 0); };
  const N = NA * NB, cost = new Float64Array(N).fill(Infinity), prev = new Int32Array(N).fill(-1), net = new Uint8Array(N), used = new Set();
  const onLine = (a, b) => (a % 2 === 0) || (b % 2 === 0);
  const nb = (a, b) => { const r = []; if (b % 2 === 0) { r.push([a + 1, b, 'h:' + a + ',' + b]); r.push([a - 1, b, 'h:' + (a - 1) + ',' + b]); }
    if (a % 2 === 0) { r.push([a, b + 1, 'v:' + a + ',' + b]); r.push([a, b - 1, 'v:' + a + ',' + (b - 1)]); } return r; };
  const ec = new Map();
  const edge = (a, b, a2, b2, key) => { if (!ec.has(key)) ec.set(key, ecost(X(a), Z(b), X(a2), Z(b2))); return ec.get(key); };
  /* the nearest open lattice node to a point (a node on a line, not in a building, on dry ground) */
  const nearNode = (x, z) => { let best = null, bd = Infinity; const a1 = Math.round((x - gx0) / S), b1 = Math.round((z - gz0) / S);
    for (let b = b1 - 3; b <= b1 + 3; b++) for (let a = a1 - 3; a <= a1 + 3; a++) { if (!onLine(a, b) || a < A0 || b < B0 || a >= A0 + NA || b >= B0 + NB) continue;
      if (inBox(X(a), Z(b)) || !dry(X(a), Z(b))) continue; const d = Math.hypot(X(a) - x, Z(b) - z); if (d < bd) { bd = d; best = [a, b]; } } return best; };
  const g0 = nearNode(root[0], root[1]);
  const tracks = [], legs = []; let straight = 0;
  if (g0) { net[id(g0[0], g0[1])] = 1; tracks.push({farm: null, pts: [[root[0], root[1]], [X(g0[0]), Z(g0[1])]]}); legs.push(tracks[0].pts); }
  /* a small binary heap on [cost, node] */
  const heap = []; const push = (c, n) => { heap.push([c, n]); let i = heap.length - 1; while (i > 0) { const p = (i - 1) >> 1; if (heap[p][0] <= heap[i][0]) break; [heap[p], heap[i]] = [heap[i], heap[p]]; i = p; } };
  const pop = () => { const t = heap[0], l = heap.pop(); if (heap.length) { heap[0] = l; let i = 0; for (;;) { const a = 2 * i + 1, b = a + 1; let m = i;
    if (a < heap.length && heap[a][0] < heap[m][0]) m = a; if (b < heap.length && heap[b][0] < heap[m][0]) m = b; if (m === i) break; [heap[m], heap[i]] = [heap[i], heap[m]]; i = m; } } return t; };
  for (const t of Fm.tracks) {
    const r = Fm.records.find(q => q.farm === t.farm);
    /* the yard's front edge's middle (on a line of the lattice: the yard parcel's centre is the farmhouse's), the face it was
       turned to first, then the other three (the farmhouse turned to the face its track reaches) */
    let path = null, door = null;
    for (let turn = 0; turn < 4 && !path; turn++) {
    const ry = r.ry + [0, Math.PI / 2, -Math.PI / 2, Math.PI][turn], fx = Math.round(Math.sin(ry)), fz = Math.round(Math.cos(ry));
    door = [r.x + fx * (fb.d / 2 + 3), r.z + fz * (fb.d / 2 + 3)];
    const ga = Math.round((r.x + fx * P / 2 - gx0) / S), gb = Math.round((r.z + fz * P / 2 - gz0) / S), goal = id(ga, gb);
    if (g0 && ga >= A0 && gb >= B0 && ga < A0 + NA && gb < B0 + NB && onLine(ga, gb)) {
      cost.fill(Infinity); prev.fill(-1); heap.length = 0;
      for (let n = 0; n < N; n++) if (net[n]) { cost[n] = 0; push(0, n); }
      while (heap.length) { const [c, n] = pop(); if (c > cost[n]) continue; if (n === goal) break;
        const a = A0 + n % NA, b = B0 + Math.floor(n / NA);
        for (const [a2, b2, key] of nb(a, b)) { if (a2 < A0 || b2 < B0 || a2 >= A0 + NA || b2 >= B0 + NB) continue;
          const n2 = id(a2, b2), c2 = c + edge(a, b, a2, b2, key); if (c2 < cost[n2]) { cost[n2] = c2; prev[n2] = n; push(c2, n2); } } }
      if (cost[goal] < Infinity) { path = []; for (let n = goal; n >= 0; n = net[n] ? -1 : prev[n]) { path.push(n); if (net[n]) break; } path.reverse();
        r.ry = Math.atan2(fx, fz); }
    }
    }
    if (!path) { door = [r.x + Math.sin(r.ry) * (fb.d / 2 + 3), r.z + Math.cos(r.ry) * (fb.d / 2 + 3)]; straight++; tracks.push({farm: t.farm, pts: [t.pts[0], door]}); legs.push([t.pts[0], door]); continue; }
    const pts = path.map(n => [X(A0 + n % NA), Z(B0 + Math.floor(n / NA))]);
    for (let i = 1; i < path.length; i++) { const a = A0 + path[i - 1] % NA, b = B0 + Math.floor(path[i - 1] / NA), a2 = A0 + path[i] % NA, b2 = B0 + Math.floor(path[i] / NA);
      used.add(b === b2 ? 'h:' + Math.min(a, a2) + ',' + b : 'v:' + a + ',' + Math.min(b, b2)); }
    for (const n of path) net[n] = 1;
    /* thinned to its turns, then the leg to the door */
    const thin = [pts[0]]; for (let i = 1; i < pts.length - 1; i++) { const p = thin[thin.length - 1], q = pts[i + 1]; if (!((p[0] === pts[i][0] && pts[i][0] === q[0]) || (p[1] === pts[i][1] && pts[i][1] === q[1]))) thin.push(pts[i]); }
    if (pts.length > 1) thin.push(pts[pts.length - 1]);
    thin.push(door);
    tracks.push({farm: t.farm, pts: thin});
  }
  /* a parcel crossed by a leg off the grid (the village's leg, a track left straight), its square [x0, x1] x [z0, z1] */
  const crossed = (x0, x1, z0, z1) => legs.some(L => { const a = L[0], b = L[L.length - 1], m = Math.max(1, Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1])));
    for (let k = 0; k <= m; k++) { const x = a[0] + (b[0] - a[0]) * k / m, z = a[1] + (b[1] - a[1]) * k / m;
      if (x > x0 - FIELD.trackW / 2 - 0.4 && x < x1 + FIELD.trackW / 2 + 0.4 && z > z0 - FIELD.trackW / 2 - 0.4 && z < z1 + FIELD.trackW / 2 + 0.4) return true; } return false; });
  return {tracks, used, gx0, gz0, S, crossed, straight};
}

/* BRIDGES: every way that crosses a stream (the province's rivers: [{id, name, w?, pts [[x, z, ...]]}]) gets a timber bridge where
   it crosses, its span the stream's width and BRIDGE.bank each side; the way keeps its points and is told where its bridges stand
   (way.bridges [{x, z, half}]: the drawer leaves its strip out under the deck). Crossings of one way closer than a span are one
   bridge. Appends out.bridges [{id, village, way (its name), river, name, x, z, ry (along the way), half, w, y0, y1 (the ground at
   the deck's two ends)}] and returns the count */
/* keep: the open world keeps its own carved bed and lower bank within 10 m of a stream's line (krator/xa_region_ground.gd
   RIV_BED_KEEP), where a way's strip (on the drawer's bake) met a bank standing over it: a deck reaches past it (2026-12-16, the
   owner: "weird kinks in the road by the bridge") */
const BRIDGE = {bank: 5.0, wider: 1.2, river: 6.0, keep: 11.5};
/* (a way running beside a stream inside that bank, off its deck: the mounts draw its strip on the open world's own height there,
   xa_bridges.gd bank_heights; decks walked along the way until it cleared the bank ran 56 m, over two junctions) */
function bridges(out, rivers, H) {
  out.bridges = out.bridges || [];
  const X = (a, b, c, d) => { const r = (b[0] - a[0]) * (d[1] - c[1]) - (b[1] - a[1]) * (d[0] - c[0]); if (Math.abs(r) < 1e-9) return null;
    const t = ((c[0] - a[0]) * (d[1] - c[1]) - (c[1] - a[1]) * (d[0] - c[0])) / r, u = ((c[0] - a[0]) * (b[1] - a[1]) - (c[1] - a[1]) * (b[0] - a[0])) / r;
    return t >= 0 && t <= 1 && u >= 0 && u <= 1 ? [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t] : null; };
  let n = 0;
  for (const w of out.ways) {
    if (!w.village) continue;
    const P2 = w.pts.map(p => [p[0], p[2]]);
    for (const r of rivers) {
      const R = r.pts.map(p => [p[0], p[1]]), half = Math.max((r.w == null ? BRIDGE.river : +r.w) / 2 + BRIDGE.bank, BRIDGE.keep);
      for (let i = 1; i < P2.length; i++) for (let j = 1; j < R.length; j++) {
        const q = X(P2[i - 1], P2[i], R[j - 1], R[j]); if (!q) continue;
        if ((w.bridges || []).some(b => Math.hypot(b.x - q[0], b.z - q[1]) < b.half + half)) continue;
        const dx = P2[i][0] - P2[i - 1][0], dz = P2[i][1] - P2[i - 1][1], L = Math.hypot(dx, dz) || 1, ux = dx / L, uz = dz / L;
        const b = {id: w.village + ':bridge' + (n++), village: w.village, way: w.name, river: r.id, name: r.name, x: +q[0].toFixed(2), z: +q[1].toFixed(2),
          ry: +Math.atan2(ux, uz).toFixed(4), half, w: +((w.w || 4) + BRIDGE.wider).toFixed(2),
          y0: +H(q[0] - ux * half, q[1] - uz * half).toFixed(3), y1: +H(q[0] + ux * half, q[1] + uz * half).toFixed(3)};
        (w.bridges = w.bridges || []).push({x: b.x, z: b.z, half});
        out.bridges.push(b);
      }
    }
  }
  return out.bridges.length;
}

/* the least-cost road on a grid G (a bake: x0, z0, nx, nz, step, h): 16 directions, its cost the length times (1 + K s^2) on the
   step's slope s, never a step over maxS, never through a blocked cell (o.blocked(x, z) at the start, stampBox later: a building
   and CLEAR round it); the cells round each end opened (an end may stand on a lane by a building). Thinned (Douglas-Peucker, 3 m),
   then laid every 8 m on H */
function Router(o) {
  const G = o.grid, H = o.H, RS = G.step, RNX = G.nx, RNZ = G.nz, K = o.K == null ? 30 : o.K, CLEAR = o.clear == null ? 3 : o.clear;
  const blocked = new Uint8Array(RNX * RNZ), solid = new Uint8Array(RNX * RNZ);
  if (o.blocked) for (let j = 0; j < RNZ; j++) for (let i = 0; i < RNX; i++) if (o.blocked(G.x0 + i * RS, G.z0 + j * RS)) blocked[j * RNX + i] = 1;
  const stampBox = B => { const c = Math.cos(B.ry || 0), s = Math.sin(B.ry || 0), hw = B.w / 2 + CLEAR, hd = B.d / 2 + CLEAR, R = Math.hypot(hw, hd);
    for (let j = Math.floor((B.z - R - G.z0) / RS); j <= Math.ceil((B.z + R - G.z0) / RS); j++) for (let i = Math.floor((B.x - R - G.x0) / RS); i <= Math.ceil((B.x + R - G.x0) / RS); i++) {
      if (i < 0 || j < 0 || i >= RNX || j >= RNZ) continue; const dx = G.x0 + i * RS - B.x, dz = G.z0 + j * RS - B.z, u = dx * c - dz * s, w = dx * s + dz * c;
      if (Math.abs(u) <= hw && Math.abs(w) <= hd) blocked[j * RNX + i] = 1;
      if (Math.abs(u) <= B.w / 2 && Math.abs(w) <= B.d / 2) solid[j * RNX + i] = 1; } };
  const MOVES = [[1, 0], [0, 1], [-1, 0], [0, -1], [1, 1], [1, -1], [-1, 1], [-1, -1], [2, 1], [1, 2], [-1, 2], [-2, 1], [-2, -1], [-1, -2], [1, -2], [2, -1]];
  const cellOf = (x, z) => [Math.round((x - G.x0) / RS), Math.round((z - G.z0) / RS)];
  function route(a, b, maxS) {
    const [ai, aj] = cellOf(a[0], a[1]), [bi, bj] = cellOf(b[0], b[1]), N = RNX * RNZ;
    const g = new Float64Array(N).fill(Infinity), from = new Int32Array(N).fill(-1), shut = new Uint8Array(N);
    /* the cells round each end opened, but never a building's own footprint (only its CLEAR): 2026-12-16, the falls village's road
       to the province's road ran through its granary, 17 m from the road's end */
    const open = (i, j) => (i === ai && j === aj) || (i === bi && j === bj) ||
      (!solid[j * RNX + i] && (Math.hypot(i - ai, j - aj) <= 2 || Math.hypot(i - bi, j - bj) <= 2));
    const hc = (i, j) => Math.hypot(i - bi, j - bj) * RS;
    const heap = []; const push = (k, f) => { heap.push([f, k]); let c = heap.length - 1; while (c > 0) { const p = (c - 1) >> 1; if (heap[p][0] <= heap[c][0]) break; [heap[p], heap[c]] = [heap[c], heap[p]]; c = p; } };
    const pop = () => { const top = heap[0], last = heap.pop(); if (heap.length) { heap[0] = last; let c = 0; for (;;) { const l = 2 * c + 1, r = l + 1; let m = c;
      if (l < heap.length && heap[l][0] < heap[m][0]) m = l; if (r < heap.length && heap[r][0] < heap[m][0]) m = r; if (m === c) break; [heap[m], heap[c]] = [heap[c], heap[m]]; c = m; } } return top; };
    const s0 = aj * RNX + ai, t = bj * RNX + bi; g[s0] = 0; push(s0, hc(ai, aj));
    while (heap.length) { const [, k] = pop(); if (shut[k]) continue; shut[k] = 1; if (k === t) break;
      const i = k % RNX, j = (k - i) / RNX, h0 = G.h(G.x0 + i * RS, G.z0 + j * RS);
      for (const [di, dj] of MOVES) { const ni = i + di, nj = j + dj; if (ni < 0 || nj < 0 || ni >= RNX || nj >= RNZ) continue; const nk = nj * RNX + ni;
        if (shut[nk] || (blocked[nk] && !open(ni, nj))) continue;
        /* a diagonal or knight's step crosses the cells beside it: none of them a building's (its footprint, or its CLEAR away from the ends) */
        if (Math.abs(di) + Math.abs(dj) > 1) { let x = false; for (const f of [0.25, 0.5, 0.75]) { const ci = Math.round(i + di * f), cj = Math.round(j + dj * f), ck = cj * RNX + ci;
          if ((blocked[ck] && !open(ci, cj)) || (solid[ck] && !(ci === ai && cj === aj) && !(ci === bi && cj === bj))) { x = true; break; } } if (x) continue; }
        const L = Math.hypot(di, dj) * RS, sl = Math.abs(G.h(G.x0 + ni * RS, G.z0 + nj * RS) - h0) / L; if (sl > maxS) continue;
        const c = g[k] + L * (1 + K * sl * sl); if (c < g[nk]) { g[nk] = c; from[nk] = k; push(nk, c + hc(ni, nj)); } } }
    if (from[t] < 0) return null;
    const pts = []; for (let k = t; k >= 0; k = from[k]) { const i = k % RNX, j = (k - i) / RNX; pts.push([G.x0 + i * RS, G.z0 + j * RS]); if (k === s0) break; }
    pts.reverse(); pts[0] = [a[0], a[1]]; pts[pts.length - 1] = [b[0], b[1]];
    const dp = (P, e) => { if (P.length < 3) return P; let m = 0, im = 0; const [x0, z0] = P[0], [x1, z1] = P[P.length - 1], l = Math.hypot(x1 - x0, z1 - z0) || 1;
      for (let q = 1; q < P.length - 1; q++) { const d = Math.abs((P[q][0] - x0) * (z1 - z0) - (P[q][1] - z0) * (x1 - x0)) / l; if (d > m) { m = d; im = q; } }
      /* a corner is kept where the straightened line would cross a building's footprint (the path went round it) */
      const cuts = () => { const n = Math.ceil(l / 2); for (let q = 1; q < n; q++) { const [ci, cj] = cellOf(x0 + (x1 - x0) * q / n, z0 + (z1 - z0) * q / n);
        if (ci >= 0 && cj >= 0 && ci < RNX && cj < RNZ && solid[cj * RNX + ci] && !open(ci, cj)) return true; } return false; };
      return (m > e || cuts()) && im > 0 ? dp(P.slice(0, im + 1), e).slice(0, -1).concat(dp(P.slice(im), e)) : [P[0], P[P.length - 1]]; };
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

/* ---------------------------------------------------------------- the lanes tidied, after the roads and tracks (tools/check_streets.py's
   two rules, both meant to reach zero): a lane that runs through a building (core/hamlet's works are placed by their resource, a
   watermill on its fall) steps round it, its points 2 m apart near it pushed out of the footprint by the lane's half width and
   0.4 m; and a lane's end that meets no other way is cut back to its last door (the last point within its half width and 3.5 m of a
   footprint, then on to 2.5 m short of it), so it ends at a house, not in the grass; a lane with no door anywhere along it (a stub
   off the green) is dropped. A cut that would drop a bridge is not made. A landing (water) is walked onto.
   H(x, z) the ground; returns {stepped, cut} */
function tidyLanes(out, H) {
  const boxOf = L => { const b = L.box || L; return {x: b.x, z: b.z, hw: b.w / 2, hd: b.d / 2, u: [Math.cos(b.ry || 0), -Math.sin(b.ry || 0)], v: [Math.sin(b.ry || 0), Math.cos(b.ry || 0)]}; };
  const boxes = out.lots.filter(L => !L.water).map(boxOf), doors = out.lots.map(boxOf);   /* (a landing is a door: its deck) */
  const loc = (B, p) => { const dx = p[0] - B.x, dz = p[1] - B.z; return [dx * B.u[0] + dz * B.u[1], dx * B.v[0] + dz * B.v[1]]; };
  const dist = (B, p) => { const l = loc(B, p); return Math.hypot(Math.max(0, Math.abs(l[0]) - B.hw), Math.max(0, Math.abs(l[1]) - B.hd)); };
  const segD = (p, a, b) => { const dx = b[0] - a[0], dz = b[1] - a[1], l = dx * dx + dz * dz || 1, t = Math.max(0, Math.min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / l)); return Math.hypot(p[0] - a[0] - t * dx, p[1] - a[1] - t * dz); };
  const near = (p, r, D) => (D || boxes).filter(B => Math.abs(p[0] - B.x) < r + B.hw + B.hd && Math.abs(p[1] - B.z) < r + B.hw + B.hd);
  const xz = q => [q[0], q[q.length - 1]];
  let stepped = 0, cut = 0, nDrop = 0;
  for (const w of out.ways) {
    if (w.cls !== 'side') continue;
    const hw = (w.w || 4) / 2;
    /* through a building: resample to 2 m and push the points out */
    const hits = (P) => { for (let i = 0; i < P.length; i++) { const p = xz(P[i]); for (const B of near(p, hw + 6)) if (dist(B, p) < hw + 0.3) return true;
      if (i) { const a = xz(P[i - 1]); for (const B of near(p, hw + 6)) { const m = [(a[0] + p[0]) / 2, (a[1] + p[1]) / 2]; if (dist(B, m) < hw + 0.3) return true; } } } return false; };
    if (!w.row && hits(w.pts)) {   /* (a wall lane's houses are kept off it as they are placed) */
      const R = [];
      for (let i = 1; i < w.pts.length; i++) { const a = xz(w.pts[i - 1]), b = xz(w.pts[i]), m = Math.max(1, Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1]) / 2));
        for (let k = i === 1 ? 0 : 1; k <= m; k++) R.push([a[0] + (b[0] - a[0]) * k / m, a[1] + (b[1] - a[1]) * k / m]); }
      /* each building it crosses: the lane's points within it (grown by the lane's half width) moved out to one side, across the
         lane's run (the side that meets fewer other buildings), so it bends round the building in one detour */
      const E = hw + 0.45, hitB = new Set();
      for (const p of R) for (const B of near(p, hw + 6)) if (dist(B, p) < hw + 0.4) hitB.add(B);
      for (const B of hitB) {
        const Lc = R.map(p => loc(B, p)), ins = [];
        for (let i = 1; i < R.length - 1; i++) if (Math.abs(Lc[i][0]) < B.hw + E && Math.abs(Lc[i][1]) < B.hd + E) ins.push(i);
        if (!ins.length) continue;
        const a0 = Lc[Math.max(0, ins[0] - 1)], a1 = Lc[Math.min(R.length - 1, ins[ins.length - 1] + 1)], ax = Math.abs(a1[0] - a0[0]) > Math.abs(a1[1] - a0[1]) ? 1 : 0;
        const half = ax ? B.hd : B.hw, mean = ins.reduce((t, i) => t + Lc[i][ax], 0) / ins.length;
        const at = sg => ins.map(i => { const l = Lc[i].slice(); l[ax] = sg * (half + E); return [B.x + l[0] * B.u[0] + l[1] * B.v[0], B.z + l[0] * B.u[1] + l[1] * B.v[1]]; });
        const cost = P2 => P2.reduce((t, p) => t + near(p, hw + 6).filter(O => O !== B && dist(O, p) < hw + 0.4).length, 0);
        const s1 = Math.sign(mean) || 1, A1 = at(s1), A2 = at(-s1), pick = cost(A2) < cost(A1) ? A2 : A1;
        ins.forEach((i, k) => { R[i] = pick[k]; }); }
      w.pts = R.map(p => [+p[0].toFixed(2), +H(p[0], p[1]).toFixed(3), +p[1].toFixed(2)]); stepped++; }
    /* the ends: cut back to the last door */
    for (const end of [1, 0]) {
      const P = w.pts, e = xz(end ? P[P.length - 1] : P[0]);
      const touch = out.ways.some(o => o !== w && o.pts.some((q, i) => i && segD(e, xz(o.pts[i - 1]), xz(q)) < Math.max(3, (o.w || 4) / 2)));
      if (touch || near(e, 4, doors).some(B => dist(B, e) < 4)) continue;
      const order = end ? P.map((q, i) => P.length - 1 - i) : P.map((q, i) => i);
      let keep = -1; for (const i of order) { const p = xz(P[i]); if (near(p, hw + 3.5, doors).some(B => dist(B, p) < hw + 3.5)) { keep = i; break; } }
      if (keep < 0) {   /* no door all along it: a stub off the green, cut back to the last way that leaves it, or dropped */
        if ((w.bridges || []).length) break;
        const ends2 = out.ways.filter(o => o !== w && !o._drop).flatMap(o => [xz(o.pts[0]), xz(o.pts[o.pts.length - 1])]);
        let j = -1; for (const i of order) { const p = xz(P[i]); if (ends2.some(q => Math.hypot(q[0] - p[0], q[1] - p[1]) < 3)) { j = i; break; } }
        const far = end ? P.length - 1 : 0;
        if (j < 0 || j === (end ? 0 : P.length - 1)) { w._drop = true; nDrop++; break; }
        if (j !== far) { w.pts = end ? P.slice(0, j + 1) : P.slice(j); cut++; }
        continue; }
      const lo = end ? 0 : keep, hi = end ? keep : P.length - 1;
      if (hi - lo < 1 && keep === (end ? P.length - 1 : 0)) continue;
      /* the door: the kept point moved along the lane to within 3.5 m of the footprint is its end already (within hw + 3.5 of it) */
      const dropped = P.filter((q, i) => i < lo || i > hi);
      if ((w.bridges || []).some(br => dropped.some(q => Math.hypot(q[0] - br.x, q[q.length - 1] - br.z) < 12))) continue;
      const K = P.slice(lo, hi + 1), kp = xz(P[keep]);
      /* and on to the door: 2.5 m short of the nearest footprint's edge (its carriageway reaches no more than half a metre in) */
      const B = near(kp, hw + 3.5, doors).sort((a, b) => dist(a, kp) - dist(b, kp))[0], l = loc(B, kp);
      const ins = Math.abs(l[0]) <= B.hw + 2.5 && Math.abs(l[1]) <= B.hd + 2.5;   /* already that near: the kept point is the end */
      const lx = Math.max(-B.hw - 2.5, Math.min(B.hw + 2.5, l[0])), lz = Math.max(-B.hd - 2.5, Math.min(B.hd + 2.5, l[1]));
      const dp = [B.x + lx * B.u[0] + lz * B.v[0], B.z + lx * B.u[1] + lz * B.v[1]], dq = [+dp[0].toFixed(2), +H(dp[0], dp[1]).toFixed(3), +dp[1].toFixed(2)];
      if (!ins) { if (end) K.push(dq); else K.unshift(dq); }
      if (K.length < 2) continue;
      w.pts = K; cut++; }
  }
  for (let i = out.ways.length - 1; i >= 0; i--) if (out.ways[i]._drop) out.ways.splice(i, 1);
  return {stepped, cut, dropped: nDrop};
}

module.exports = {load, packs, rows, bake, layVillage, layFarmland, routeTracks, bridges, tidyLanes, FIELD, BRIDGE, Router};
