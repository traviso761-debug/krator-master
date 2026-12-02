// node settlements/tiguantin-viejo/bake_viejo.js [--check]: Tiguantin Viejo's V2 terraced town & country layout for Godot.
'use strict';
const fs = require('fs'), path = require('path');
const L = require('./tv-load.js');
const OUT = path.join(L.ROOT, 'godot', 'data', 'tiguantin-viejo', 'viejo-laid.json');
const r2 = v => Math.round(v * 100) / 100, r4 = v => Math.round(v * 1e4) / 1e4;
const X = L.make(), C = L.country(X);

const laid = {
  format: 'krator-laid-town', version: 1,
  from: 'settlements/tiguantin-viejo/src/40-tv-town.js',
  frame: "metres east (x) and south (z) of Tiguantin Viejo's pin (px " + L.META.px.join(',') + '); y metres above sea level',
  ground: 'godot/data/tiguantin-viejo/ground.json',
  census: X.census, centre: X.centre, plaza: X.plaza,
  zone: X.zone.map(p => [r2(p[0]), r2(p[1])]),
  lots: X.lots.map(r => ({
    id: r.id, kind: r.kind, key: r.key, v: r.v, cls: r.cls, bench: r.bench,
    x: r2(r.x), z: r2(r.z), y: r2(r.y), ry: r4(r.ry), w: r2(r.w), d: r2(r.d), people: r.people
  })),
  fixed: X.fixed.map(f => Object.assign({}, f, { x: r2(f.x), z: r2(f.z), y: r2(f.y), yaw: r4(f.yaw) })),
  extras: [],
  canals: X.canals.map(c => Object.assign({}, c, { x: r2(c.x), z: r2(c.z), y: r2(c.y), yaw: r4(c.yaw), len: r2(c.len), level: r2(c.level) })),
  terraces: X.terraces.map(t => Object.assign({}, t, { x: r2(t.x), z: r2(t.z), y: r2(t.y), yaw: r4(t.yaw) })),
  stores: X.stores.map(q => Object.assign({}, q, { x: r2(q.x), z: r2(q.z), y: r2(q.y), yaw: r4(q.yaw) })),
  spring: null,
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
  console.log((old === js ? 'fresh' : 'STALE') + ': godot/data/tiguantin-viejo/viejo-laid.json');
  process.exit(old === js ? 0 : 1);
}
fs.writeFileSync(OUT, js);
console.log(
  'wrote godot/data/tiguantin-viejo/viejo-laid.json: ' +
  laid.lots.length + ' compounds (' + X.dropped.length + ' dropped), ' +
  laid.fixed.length + ' fixed, ' + laid.ways.length + ' contour ways, ' +
  laid.canals.length + ' canal segs, ' + laid.terraces.length + ' terrace flights, ' +
  laid.stores.length + ' storehouses, ' + laid.roads_out.length + ' roads out, ' +
  laid.hamlets.filter(h => !h.error).length + ' hamlets (' + C.census.people + ' country people); ' +
  X.census.people + ' town people; ' + (js.length >> 10) + ' KB'
);
