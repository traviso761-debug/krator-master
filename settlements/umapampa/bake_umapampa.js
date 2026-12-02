// node settlements/umapampa/bake_umapampa.js [--check]: Umapampa Stage U2+U3 layout baker -> godot/data/umapampa/umapampa-laid.json
'use strict';
const fs = require('fs');
const path = require('path');
const L = require('./um-load.js');

const OUT = path.join(L.ROOT, 'godot', 'data', 'umapampa', 'umapampa-laid.json');
const r2 = v => Math.round(v * 100) / 100;
const r4 = v => Math.round(v * 1e4) / 1e4;

const X = L.make();
const C = L.country(X);

const laid = {
  format: 'krator-laid-town',
  version: 1,
  from: 'settlements/umapampa/src/40-um-town.js + 42-um-country.js',
  frame: "metres east (x) and south (z) of Umapampa's seat (px " + L.META.px.join(',') + '); y metres above sea level',
  ground: 'godot/data/umapampa/ground.json',
  census: X.census,
  centre: X.centre,
  plaza: X.plaza,
  zone: X.zone.map(p => [r2(p[0]), r2(p[1])]),
  lots: X.lots.map(r => ({
    id: r.id, kind: r.kind, key: r.key, v: r.v, cls: r.cls, district: r.district,
    x: r2(r.x), z: r2(r.z), y: r2(r.y), ry: r4(r.ry), w: r2(r.w), d: r2(r.d), people: r.people,
    ...(r.plaque ? { plaque: r.plaque } : {}),
  })),
  fixed: X.fixed.map(f => Object.assign({}, f, { x: r2(f.x), z: r2(f.z), y: r2(f.y), yaw: r4(f.yaw) })),
  extras: X.extras.map(e => Object.assign({}, e, { x: r2(e.x), z: r2(e.z), y: r2(e.y), yaw: r4(e.yaw) })),
  megaliths: X.megaliths.map(m => Object.assign({}, m, { x: r2(m.x), z: r2(m.z), y: r2(m.y), yaw: r4(m.yaw) })),
  maidan: X.maidan.map(p => Object.assign({}, p, { x: r2(p.x), z: r2(p.z), y: r2(p.y), yaw: r4(p.yaw) })),
  canals: X.canals.map(c => Object.assign({}, c, { x: r2(c.x), z: r2(c.z), y: r2(c.y), yaw: r4(c.yaw), len: r2(c.len), level: r2(c.level) })),
  terraces: X.terraces.map(t => Object.assign({}, t, { x: r2(t.x), z: r2(t.z), y: r2(t.y), yaw: r4(t.yaw) })),
  stores: X.stores.map(q => Object.assign({}, q, { x: r2(q.x), z: r2(q.z), y: r2(q.y), yaw: r4(q.yaw) })),
  spring: X.spring ? {
    house: Object.assign({}, X.spring.house, { x: r2(X.spring.house.x), z: r2(X.spring.house.z), y: r2(X.spring.house.y), yaw: r4(X.spring.house.yaw), level: r2(X.spring.house.level) }),
    basin: Object.assign({}, X.spring.basin, { x: r2(X.spring.basin.x), z: r2(X.spring.basin.z), y: r2(X.spring.basin.y), level: r2(X.spring.basin.level) }),
  } : null,
  roads_out: C.roads.map(r => Object.assign({}, r, { pts: (r.pts || []).map(p => [r2(p[0]), r2(p[1]), r2(p[2])]) })),
  hamlets: C.hamlets.map(h => Object.assign({}, h, {
    site: h.site && { x: r2(h.site.x), z: r2(h.site.z) },
    link: h.link && { x: r2(h.link.x), z: r2(h.link.z) },
    records: (h.records || []).map(r => Object.assign({}, r, { x: r2(r.x), z: r2(r.z), y: r2(r.y), ry: r4(r.ry), w: r2(r.w), d: r2(r.d) })),
    lanes: (h.lanes || []).map(l => Object.assign({}, l, { pts: l.pts.map(q => [r2(q[0]), r2(q[1])]) })),
  })),
  cairns: C.cairns.map(cr => Object.assign({}, cr, { x: r2(cr.x), z: r2(cr.z), y: r2(cr.y), yaw: r4(cr.yaw) })),
  camps: C.camps.map(cp => Object.assign({}, cp, {
    site: { x: r2(cp.site.x), z: r2(cp.site.z), y: r2(cp.site.y) },
    hearth: { x: r2(cp.hearth.x), z: r2(cp.hearth.z), y: r2(cp.hearth.y) },
    records: cp.records.map(r => Object.assign({}, r, { x: r2(r.x), z: r2(r.z), y: r2(r.y), ry: r4(r.ry), w: r2(r.w), d: r2(r.d), h: r2(r.h) })),
  })),
  maidan_camps: (C.maidan_camps || []).map(cp => Object.assign({}, cp, {
    site: { x: r2(cp.site.x), z: r2(cp.site.z), y: r2(cp.site.y) },
    hearth: { x: r2(cp.hearth.x), z: r2(cp.hearth.z), y: r2(cp.hearth.y) },
    records: cp.records.map(r => Object.assign({}, r, { x: r2(r.x), z: r2(r.z), y: r2(r.y), ry: r4(r.ry), w: r2(r.w), d: r2(r.d), h: r2(r.h) })),
  })),
  country: C.census,
  dropped: X.dropped,
  ways: X.ways.map(w => ({ id: w.id, cls: w.cls, w: w.w, tag: w.tag, pts: w.pts.map(p => [r2(p[0]), r2(p[1])]) })),
  roads: X.roads.map(r => ({ id: r.id, name: r.name, x: r2(r.x), z: r2(r.z), y: r2(r.y), to: r.to })),
};

const js = JSON.stringify(laid, null, 0).replace(/\},\{"id"/g, '},\n{"id"') + '\n';
if (process.argv.includes('--check')) {
  const old = fs.existsSync(OUT) ? fs.readFileSync(OUT, 'utf8') : '';
  console.log((old === js ? 'fresh' : 'STALE') + ': godot/data/umapampa/umapampa-laid.json');
  process.exit(old === js ? 0 : 1);
}
fs.writeFileSync(OUT, js);
console.log(
  'wrote godot/data/umapampa/umapampa-laid.json: ' +
  laid.lots.length + ' compounds (' + X.dropped.length + ' dropped), ' +
  laid.fixed.length + ' fixed, ' + laid.megaliths.length + ' megaliths, ' +
  laid.maidan.length + ' maidan, ' + laid.stores.length + ' stores, ' +
  laid.roads_out.length + ' roads out, ' + laid.hamlets.filter(h => !h.error).length + ' hamlets (' + C.census.people + ' rural people), ' +
  laid.camps.length + ' camps (' + C.census.campPeople + ' camp people), ' + laid.cairns.length + ' cairns; ' +
  X.census.people + ' urban people; ' + (js.length >> 10) + ' KB'
);
