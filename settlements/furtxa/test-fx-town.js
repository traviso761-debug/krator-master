// node settlements/furtxa/test-fx-town.js: verify Furtxa Stage F2 village census, nuraghe,
// 4 wind-bloomeries, 2 forges, Tumak tomb cliff, 6 stores, 4 hamlets, 2 camps & 0 overlaps
'use strict';
const assert = require('assert');
const L = require('./fx-load.js');

const X = L.make();
const C = L.country(X);
const c = X.census;

console.log('Village Census:', JSON.stringify(c));
console.log('Country Census:', JSON.stringify(C.census));
assert(c.people >= 200 && c.people <= 450, 'Expected ~320 village people (200..450), got ' + c.people);
assert(X.fixed.some(f => f.id === 'fx.nuraghe.crest'), 'Missing crest nuraghe');
assert.strictEqual(X.fixed.filter(f => f.kind === 'forge').length, 2, 'Expected 2 stream-leat forges');
assert.strictEqual(X.bloomeries.length, 4, 'Expected 4 wind-bloomery batteries');
assert(X.tombs.length >= 1, 'Expected Tumak approach cliff tombs');
assert(X.stores.length >= 4, 'Expected >= 4 iron-tally/ore stores');
assert.strictEqual(C.roads.length, 3, 'Expected 3 drove roads out');
assert(C.roads.every(r => !r.error && Array.isArray(r.pts) && r.pts.length >= 5), 'Roads must route cleanly');
const okHamlets = C.hamlets.filter(h => !h.error);
assert.strictEqual(okHamlets.length, 4, 'Expected 4 hill_talei hamlets, got ' + okHamlets.length);
assert.strictEqual(C.camps.length, 2, 'Expected 2 charcoal/ore camps, got ' + C.camps.length);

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
    if (crosses(boxes[i].c, boxes[j].c)) { hits++; console.error('OVERLAP:', boxes[i].id, 'vs', boxes[j].id); }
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
assert.strictEqual(hits, 0, 'Expected zero overlaps');
console.log('PASS Furtxa town + country tests: ' + c.people + ' village, ' + C.census.people + ' rural (' + okHamlets.length + ' hamlets), ' + C.census.campPeople + ' camp (' + C.camps.length + ' camps), 0 overlaps.');
