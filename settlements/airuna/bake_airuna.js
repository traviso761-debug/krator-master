// node settlements/airuna/bake_airuna.js [--check]: Airuna Stage A2+A3 layout baker -> godot/data/airuna/airuna-laid.json
'use strict';
const fs = require('fs');
const path = require('path');
const L = require('./ai-load.js');

const OUT = path.join(L.ROOT, 'godot', 'data', 'airuna', 'airuna-laid.json');
const r2 = v => Math.round(v * 100) / 100;
const r4 = v => Math.round(v * 1e4) / 1e4;

const X = L.make();
const C = L.country(X);

const laid = {
  format: 'krator-laid-town',
  version: 1,
  from: 'settlements/airuna/src/40-ai-town.js',
  frame: "metres east (x) and south (z) of Airuna's seat (px " + L.META.px.join(',') + '); y metres above sea level',
  ground: 'godot/data/airuna/ground.json',
  census: X.census,
  centre: X.centre,
  plaza: X.plaza,
  zone: X.zone.map(p => [r2(p[0]), r2(p[1])]),
  lots: X.lots.map(r => ({
    id: r.id, kind: r.kind, key: r.key, v: r.v, cls: r.cls, quarter: r.quarter, name: r.name,
    x: r2(r.x), z: r2(r.z), y: r2(r.y), ry: r4(r.ry), w: r2(r.w), d: r2(r.d), people: r.people,
  })),
  fixed: X.fixed.map(f => Object.assign({}, f, { x: r2(f.x), z: r2(f.z), y: r2(f.y), yaw: r4(f.yaw) })),
  extras: X.extras.map(e => Object.assign({}, e, { x: r2(e.x), z: r2(e.z), y: r2(e.y), yaw: r4(e.yaw) })),
  forges: X.forges.map(f => Object.assign({}, f, { x: r2(f.x), z: r2(f.z), y: r2(f.y), yaw: r4(f.yaw) })),
  stores: X.stores.map(s => Object.assign({}, s, { x: r2(s.x), z: r2(s.z), y: r2(s.y), yaw: r4(s.yaw) })),
  folds: X.folds.map(f => Object.assign({}, f, { x: r2(f.x), z: r2(f.z), y: r2(f.y), yaw: r4(f.yaw) })),
  tombs: X.tombs.map(t => Object.assign({}, t, { x: r2(t.x), z: r2(t.z), y: r2(t.y), yaw: r4(t.yaw) })),
  nuraghi: X.nuraghi.map(n => Object.assign({}, n, { x: r2(n.x), z: r2(n.z), y: r2(n.y), yaw: r4(n.yaw) })),
  megaliths: X.megaliths.concat(C.megaliths).map(m => Object.assign({}, m, { x: r2(m.x), z: r2(m.z), y: r2(m.y), yaw: r4(m.yaw) })),
  circles: C.circles.map(c => Object.assign({}, c, { x: r2(c.x), z: r2(c.z), y: r2(c.y), yaw: r4(c.yaw) })),
  stelae: C.stelae.map(s => Object.assign({}, s, { x: r2(s.x), z: r2(s.z), y: r2(s.y), yaw: r4(s.yaw) })),
  roads_out: C.roads.map(r => Object.assign({}, r, { pts: (r.pts || []).map(p => [r2(p[0]), r2(p[1]), r2(p[2])]) })),
  hamlets: C.hamlets.map(h => Object.assign({}, h, {
    site: h.site && { x: r2(h.site.x), z: r2(h.site.z) },
    link: h.link && { x: r2(h.link.x), z: r2(h.link.z) },
    records: (h.records || []).map(r => Object.assign({}, r, { x: r2(r.x), z: r2(r.z), y: r2(r.y), ry: r4(r.ry), w: r2(r.w), d: r2(r.d) })),
    lanes: (h.lanes || []).map(l => Object.assign({}, l, { pts: l.pts.map(q => [r2(q[0]), r2(q[1])]) })),
  })),
  country: C.census,
  dropped: X.dropped,
  ways: X.ways.map(w => ({ id: w.id, cls: w.cls, w: w.w, tag: w.tag, pts: w.pts.map(p => [r2(p[0]), r2(p[1])]) })),
  roads: X.roads.map(r => ({ id: r.id, name: r.name, x: r2(r.x), z: r2(r.z), y: r2(r.y), to: r.to })),
};

const js = JSON.stringify(laid, null, 0).replace(/\},\{"id"/g, '},\n{"id"') + '\n';
if (process.argv.includes('--check')) {
  const old = fs.existsSync(OUT) ? fs.readFileSync(OUT, 'utf8') : '';
  console.log((old === js ? 'fresh' : 'STALE') + ': godot/data/airuna/airuna-laid.json');
  process.exit(old === js ? 0 : 1);
}
fs.writeFileSync(OUT, js);
console.log(
  'wrote godot/data/airuna/airuna-laid.json: ' +
  laid.lots.length + ' baserri (' + X.dropped.length + ' dropped), ' +
  laid.fixed.length + ' fixed, ' + laid.forges.length + ' forges, ' +
  laid.stores.length + ' stores, ' + laid.folds.length + ' folds, ' +
  laid.tombs.length + ' tombs, ' + laid.nuraghi.length + ' nuraghi, ' +
  laid.megaliths.length + ' megaliths, ' +
  laid.circles.length + ' circles, ' + laid.stelae.length + ' stelae, ' +
  laid.roads_out.length + ' roads out, ' +
  laid.hamlets.filter(h => !h.error).length + ' hamlets (' + C.census.people + ' country people); ' +
  X.census.people + ' town people; ' + (js.length >> 10) + ' KB'
);
