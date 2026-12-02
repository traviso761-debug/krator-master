// node settlements/umapampa/test-um-town.js: verify Umapampa Stage U2 census, districts, sanctuary, maidan & zero overlaps
'use strict';
const assert = require('assert');
const L = require('./um-load.js');

const X = L.make();
const c = X.census;

console.log('Census:', JSON.stringify(c));
assert(c.people >= 4000 && c.people <= 5000, 'Expected 4-5k population, got ' + c.people);
assert((c.byDistrict['Guari Core'] || 0) >= 2400, 'Expected Guari Core >= 2400, got ' + c.byDistrict['Guari Core']);
assert((c.byDistrict['Umapampa-Pettai'] || 0) >= 1000, 'Expected Umapampa-Pettai >= 1000, got ' + c.byDistrict['Umapampa-Pettai']);

const mega = X.megaliths.find(m => m.id === 'um.megalith.lunar');
assert(mega && mega.formation === 'circle' && mega.count === 13 && mega.cycle === 'lunar', 'Missing 13-stone lunar circle');
assert(X.fixed.some(f => f.id === 'um.press'), 'Missing Almanac Press');
assert(X.fixed.some(f => f.id === 'um.hearth.eightyone' && f.heresy === true), 'Missing Eighty-One Second Hearth');
assert(X.fixed.some(f => f.id === 'um.vigil_hall'), 'Missing Vigil Hall');
assert(X.fixed.some(f => f.id === 'um.observatory'), 'Missing Observatory');
assert(X.fixed.some(f => f.id === 'um.mirror_basin'), 'Missing Mirror Basin');
assert(X.fixed.some(f => f.id === 'um.gate.pasture'), 'Missing Pasture Warden Gate');
assert(X.maidan.filter(m => m.kind === 'jj_maidan_pier').length === 12, 'Expected 12 maidan piers');
assert(X.stores.length >= 16, 'Expected >= 16 storehouses, got ' + X.stores.length);

// Pairwise OBB check across all lots + fixed + megaliths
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

const boxes = X.lots.concat(X.fixed, X.megaliths).map(r => ({ id: r.id, c: corners(r) }));
let hits = 0;
for (let i = 0; i < boxes.length; i++) {
  for (let j = i + 1; j < boxes.length; j++) {
    if (crosses(boxes[i].c, boxes[j].c)) {
      hits++;
      console.error('OVERLAP:', boxes[i].id, 'vs', boxes[j].id);
    }
  }
}
assert.strictEqual(hits, 0, 'Expected zero overlaps');
console.log('PASS Umapampa town tests: ' + c.people + ' people, 0 overlaps.');
