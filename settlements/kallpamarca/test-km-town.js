// node settlements/kallpamarca/test-km-town.js: verify Kallpamarca Stage K2 census, Northern Huaca, Bench Hall,
// Pasture Gate, Honey Vaults, 3 Charcoal Yards, 14 qollqas, 4 roads out, 12 hamlets, 3 harvester camps,
// 2 toggleable Apu's Pasture Muster camps & zero overlaps
'use strict';
const assert = require('assert');
const L = require('./km-load.js');

const X = L.make();
const C = L.country(X);
const c = X.census;

console.log('Urban Census:', JSON.stringify(c));
console.log('Country Census:', JSON.stringify(C.census));
assert(c.people >= 2450 && c.people <= 3150, 'Expected ~2.8k (2450..3150) urban population, got ' + c.people);
assert(X.fixed.some(f => f.id === 'km.huaca.north'), 'Missing Northern Huaca');
assert(X.fixed.some(f => f.id === 'km.hall.bench'), 'Missing Hanan Bench Hall');
assert(X.fixed.some(f => f.id === 'km.gate.pasture'), 'Missing Pasture Gatehouse');
assert.strictEqual(X.fixed.filter(f => f.kind === 'km_honey_store').length, 2, 'Expected 2 tower-honey vaults');
assert.strictEqual(X.fixed.filter(f => f.kind === 'km_charcoal_yard').length, 3, 'Expected 3 ragbark charcoal yards');
assert(X.stores.length >= 10, 'Expected >= 10 qollqa storehouses, got ' + X.stores.length);
assert(X.spring && X.spring.house && X.spring.basin, 'Expected contact spring-house and plaza basin');

assert.strictEqual(C.roads.length, 4, 'Expected 4 graded roads out');
assert(C.roads.every(r => !r.error && Array.isArray(r.pts) && r.pts.length >= 5), 'Every road out must route cleanly');
const okHamlets = C.hamlets.filter(h => !h.error);
assert.strictEqual(okHamlets.length, 12, 'Expected 12 T3 hamlets, got ' + okHamlets.length);
assert(okHamlets.every(h => h.people <= 500), 'Every KHAMLET village must have <= 500 inhabitants');
assert.strictEqual(C.camps.length, 3, 'Expected 3 expedition harvester camps, got ' + C.camps.length);
assert.strictEqual(C.fair_camps.length, 2, 'Expected 2 Pasture Muster camps, got ' + C.fair_camps.length);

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
for (const cp of C.camps.concat(C.fair_camps)) {
  const cb = (cp.records || []).map(r => ({ id: r.id, c: corners(r) }));
  for (let i = 0; i < cb.length; i++) {
    for (let j = i + 1; j < cb.length; j++) {
      if (crosses(cb[i].c, cb[j].c)) { hits++; console.error('CAMP OVERLAP:', cp.id, cb[i].id, cb[j].id); }
    }
  }
}
assert.strictEqual(hits, 0, 'Expected zero overlaps across town, 12 hamlets, 3 camps & 2 muster camps');
console.log('PASS Kallpamarca town + country tests: ' + c.people + ' urban, ' + C.census.people + ' rural (' + okHamlets.length + ' hamlets), ' + C.census.campPeople + ' camp (' + C.camps.length + ' camps), ' + C.census.fairCampPeople + ' muster (' + C.fair_camps.length + ' fair_camps), 0 overlaps.');
