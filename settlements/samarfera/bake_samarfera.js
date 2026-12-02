// node settlements/samarfera/bake_samarfera.js [--check]: Samarfera Stage S2 baker -> godot/data/samarfera/samarfera-laid.json
'use strict';
const fs = require('fs');
const path = require('path');
const L = require('./sf-load.js');

const OUT = path.join(L.ROOT, 'godot', 'data', 'samarfera', 'samarfera-laid.json');
const r2 = v => Math.round(v * 100) / 100;
const r4 = v => Math.round(v * 1e4) / 1e4;

const X = L.make();
const C = L.country(X);

const mapCamp = cp => Object.assign({}, cp, {
  site: { x: r2(cp.site.x), z: r2(cp.site.z), y: r2(cp.site.y) },
  hearth: { x: r2(cp.hearth.x), z: r2(cp.hearth.z), y: r2(cp.hearth.y) },
  records: cp.records.map(r => Object.assign({}, r, { x: r2(r.x), z: r2(r.z), y: r2(r.y), ry: r4(r.ry), w: r2(r.w), d: r2(r.d), h: r2(r.h) })),
});

const laid = {
  format: 'krator-laid-town',
  version: 1,
  name: 'samarfera',
  from: 'settlements/samarfera/src/40-sf-town.js + 42-sf-country.js',
  frame: "metres east (x) and south (z) of Samarfera's summer fairground (px " + L.META.px.join(',') + '); y metres above sea level',
  ground: 'godot/data/samarfera/ground.json',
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
  stores: X.stores.map(s => Object.assign({}, s, { x: r2(s.x), z: r2(s.z), y: r2(s.y), yaw: r4(s.yaw) })),
  folds: X.folds.map(f => Object.assign({}, f, { x: r2(f.x), z: r2(f.z), y: r2(f.y), yaw: r4(f.yaw) })),
  tombs: X.tombs.map(t => Object.assign({}, t, { x: r2(t.x), z: r2(t.z), y: r2(t.y), yaw: r4(t.yaw) })),
  circles: X.circles.map(c => Object.assign({}, c, { x: r2(c.x), z: r2(c.z), y: r2(c.y), yaw: r4(c.yaw) })),
  stelae: X.stelae.map(s => Object.assign({}, s, { x: r2(s.x), z: r2(s.z), y: r2(s.y), yaw: r4(s.yaw) })),
  megaliths: X.megaliths.map(m => Object.assign({}, m, { x: r2(m.x), z: r2(m.z), y: r2(m.y), yaw: r4(m.yaw) })),
  roads_out: C.roads.map(r => Object.assign({}, r, { pts: (r.pts || []).map(p => [r2(p[0]), r2(p[1]), r2(p[2])]) })),
  hamlets: C.hamlets.map(h => Object.assign({}, h, {
    site: h.site && { x: r2(h.site.x), z: r2(h.site.z) },
    link: h.link && { x: r2(h.link.x), z: r2(h.link.z) },
    records: (h.records || []).map(r => Object.assign({}, r, { x: r2(r.x), z: r2(r.z), y: r2(r.y), ry: r4(r.ry), w: r2(r.w), d: r2(r.d) })),
    lanes: (h.lanes || []).map(l => Object.assign({}, l, { pts: l.pts.map(q => [r2(q[0]), r2(q[1])]) })),
  })),
  camps: C.camps.map(mapCamp),
  fair_camps: C.fair_camps.map(mapCamp),
  country: C.census,
  dropped: X.dropped,
  ways: X.ways.map(w => ({ id: w.id, cls: w.cls, w: w.w, tag: w.tag, pts: w.pts.map(p => [r2(p[0]), r2(p[1])]) })),
  roads: X.roads.map(r => ({ id: r.id, name: r.name, x: r2(r.x), z: r2(r.z), y: r2(r.y), to: r.to })),
};

const js = JSON.stringify(laid, null, 0).replace(/\},\{"id"/g, '},\n{"id"') + '\n';
if (process.argv.includes('--check')) {
  const old = fs.existsSync(OUT) ? fs.readFileSync(OUT, 'utf8') : '';
  console.log((old === js ? 'fresh' : 'STALE') + ': godot/data/samarfera/samarfera-laid.json');
  process.exit(old === js ? 0 : 1);
}
fs.writeFileSync(OUT, js);
console.log(
  'wrote godot/data/samarfera/samarfera-laid.json: ' +
  laid.lots.length + ' baserri (' + X.dropped.length + ' dropped), ' +
  laid.fixed.length + ' fixed, ' + laid.folds.length + ' folds, ' +
  laid.stores.length + ' stores, ' + laid.roads_out.length + ' roads out, ' +
  laid.hamlets.filter(h => !h.error).length + ' hamlets (' + C.census.people + ' rural), ' +
  laid.camps.length + ' camps (' + C.census.campPeople + ' camp), ' +
  laid.fair_camps.length + ' fair_camps (' + C.census.fairCampPeople + ' fair); ' +
  X.census.people + ' village people; ' + (js.length >> 10) + ' KB'
);
