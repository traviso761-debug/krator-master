// node settlements/qoripata/test-qp-town.js: verify Qoripata Stages Q2+Q3 census, smelters, mine adits,
// tollhouse, 4 roads out (Guari reached), 6 hamlets, 4 seasonal camps & zero overlaps
'use strict';
const assert = require('assert');
const L = require('./qp-load.js');

const X = L.make();
const C = L.country(X);
const c = X.census;

console.log('Urban Census:', JSON.stringify(c));
console.log('Country Census:', JSON.stringify(C.census));
assert(c.people >= 1900 && c.people <= 2350, 'Expected ~2.1k (1900..2350) urban population, got ' + c.people);
assert(X.fixed.some(f => f.id === 'qp.huaca.silver'), 'Missing Silver Huaca');
assert(X.fixed.some(f => f.id === 'qp.hall.assay'), 'Missing Assay Hall');
assert(X.fixed.some(f => f.id === 'qp.guild.silversmiths'), 'Missing Silversmiths Guildhall');
assert(X.fixed.some(f => f.id === 'qp.tollhouse.izani'), 'Missing South Izani Tollhouse');
assert.strictEqual(X.fixed.filter(f => f.kind === 'qp_smelter_yard').length, 4, 'Expected 4 downwind smelter yards');
assert.strictEqual(X.fixed.filter(f => f.kind === 'qp_mine_adit').length, 2, 'Expected 2 rock-cut silver mine adits');
assert(X.stores.length >= 12, 'Expected >= 12 qollqa ore/grain storehouses, got ' + X.stores.length);

assert.strictEqual(C.roads.length, 4, 'Expected 4 graded roads out');
assert(C.roads.every(r => !r.error && Array.isArray(r.pts) && r.pts.length >= 5), 'Every road out must route cleanly');
assert(C.roads.some(r => r.to === 'Guari' && r.reaches === true), 'North highway must reach Guari inside 36 km bake');
const okHamlets = C.hamlets.filter(h => !h.error);
assert.strictEqual(okHamlets.length, 6, 'Expected 6 Guari puna hamlets, got ' + okHamlets.length);
assert.strictEqual(C.camps.length, 4, 'Expected 4 seasonal charcoal/prospector camps, got ' + C.camps.length);

const corners = r => {
  const ry = r.ry != null ? r.ry : (r.yaw || 0);
  const w = r.w != null ? r.w : 2 * (r.hx || 6);
  const d = r.d != null ? r.d : 2 * (r.hz || 6);
  const cs = Math.cos(ry), sn = Math.sin(ry), hw = w / 2, hd = d / 2;
  return [[-hw, -hd], [hw, -hd], [hw, hd], [-hw, hd]].map(([u, v]) => [r.x + u * cs + v * sn, r.z - u * sn + v * cs]);
};
const crosses = (A, B) => {
  const ax = P => [0, 1].map(i => {
    const dx = P[i + 1][0] - P[i][0], dz = P[i + 1][1] - P[i][1], l = Math.hypot(dx, dz) || 1;
    return [-dz / l, dx / l];
  });
  for (const a of ax(A).concat(ax(B))) {
    const pa = A.map(p => p[0] * a[0] + p[1] * a[1]), pb = B.map(p => p[0] * a[0] + p[1] * a[1]);
    if (Math.max(...pa) < Math.min(...pb) + 0.1 || Math.max(...pb) < Math.min(...pa) + 0.1) return false;
  }
  return true;
};

const boxes = X.lots.concat(X.fixed).map(r => ({ id: r.id, c: corners(r) }));
let hits = 0;
for (let i = 0; i < boxes.length; i++) {
  for (let j = i + 1; j < boxes.length; j++) {
    if (crosses(boxes[i].c, boxes[j].c)) {
      hits++;
      console.error('OVERLAP:', boxes[i].id, 'vs', boxes[j].id);
    }
  }
}
for (const h of okHamlets) {
  const hb = (h.records || []).map(r => ({ id: r.id, c: corners(r) }));
  for (let i = 0; i < hb.length; i++) {
    for (let j = i + 1; j < hb.length; j++) {
      if (crosses(hb[i].c, hb[j].c)) { hits++; console.error('HAMLET OVERLAP:', h.id, hb[i].id, hb[j].id); }
    }
  }
}
for (const cp of C.camps) {
  const cb = (cp.records || []).map(r => ({ id: r.id, c: corners(r) }));
  for (let i = 0; i < cb.length; i++) {
    for (let j = i + 1; j < cb.length; j++) {
      if (crosses(cb[i].c, cb[j].c)) { hits++; console.error('CAMP OVERLAP:', cp.id, cb[i].id, cb[j].id); }
    }
  }
}
assert.strictEqual(hits, 0, 'Expected zero overlaps across town, 6 hamlets & 4 camps');
console.log('PASS Qoripata town + country tests: ' + c.people + ' urban, ' + C.census.people + ' rural (' + okHamlets.length + ' hamlets), ' + C.census.campPeople + ' camp (' + C.camps.length + ' camps), 0 overlaps.');
