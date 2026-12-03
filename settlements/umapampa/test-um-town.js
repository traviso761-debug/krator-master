// node settlements/umapampa/test-um-town.js: verify Umapampa Stages U2+U3 census, districts, sanctuary, maidan, 18 hamlets, 12 camps, 6 cairns & zero overlaps
'use strict';
const assert = require('assert');
const L = require('./um-load.js');

const X = L.make();
const C = L.country(X);
const c = X.census;

console.log('Urban Census:', JSON.stringify(c));
console.log('Country Census:', JSON.stringify(C.census));
assert(c.people >= 4000 && c.people <= 5000, 'Expected 4-5k urban population, got ' + c.people);
assert((c.byDistrict['Guari Core'] || 0) >= 2400, 'Expected Guari Core >= 2400, got ' + c.byDistrict['Guari Core']);
assert((c.byDistrict['Umapampa-Pettai'] || 0) >= 1000, 'Expected Umapampa-Pettai >= 1000, got ' + c.byDistrict['Umapampa-Pettai']);

const mega = X.megaliths.find(m => m.id === 'um.megalith.lunar');
assert(mega && mega.formation === 'circle' && mega.count === 13 && mega.cycle === 'lunar', 'Missing 13-stone lunar circle');
assert(X.fixed.some(f => f.id === 'um.press'), 'Missing Almanac Press');
assert(X.fixed.some(f => f.id === 'um.hearth.eightyone' && f.heresy === true), 'Missing Eighty-One Second Hearth');
assert(X.fixed.some(f => f.id === 'um.vigil_hall'), 'Missing Vigil Hall');
assert(X.fixed.some(f => f.id === 'um.observatory'), 'Missing Observatory');
assert(X.fixed.some(f => f.id === 'um.historians_cell'), 'Missing Historians Watch-Cell');
assert(X.fixed.some(f => f.id === 'um.sightline.ring_ne'), 'Missing Ring Sightline Pylon');
assert(X.fixed.some(f => f.id === 'um.sightline.veil_s'), 'Missing Veil Sightline Pylon');
assert(X.fixed.some(f => f.id === 'um.mirror_basin'), 'Missing Mirror Basin');
assert(X.fixed.some(f => f.id === 'um.gate.pasture'), 'Missing Pasture Warden Gate');
assert(X.maidan.filter(m => m.kind === 'jj_maidan_pier').length === 12, 'Expected 12 maidan piers');
assert(X.stores.length >= 16, 'Expected >= 16 storehouses, got ' + X.stores.length);

// Stage U3 assertions
assert.strictEqual(C.roads.length, 4, 'Expected 4 graded roads out');
assert(C.roads.every(r => !r.error && Array.isArray(r.pts) && r.pts.length >= 5), 'Every road out must route cleanly');
const okHamlets = C.hamlets.filter(h => !h.error);
assert.strictEqual(okHamlets.length, 18, 'Expected 18 highland hamlets, got ' + okHamlets.length + ' (' + C.hamlets.filter(h => h.error).map(h => h.id + ':' + h.error).join(', ') + ')');
assert.strictEqual(C.cairns.length, 6, 'Expected 6 Apu\'s Pasture cairns, got ' + C.cairns.length);
assert.strictEqual(C.camps.length, 12, 'Expected 12 seasonal camps, got ' + C.camps.length);
assert.strictEqual((C.maidan_camps || []).length, 2, 'Expected 2 SE Maidan festival pilgrim camps, got ' + (C.maidan_camps || []).length);

// Pairwise OBB check across town + hamlets + camps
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
for (const h of okHamlets) {
  const hb = (h.records || []).map(r => ({ id: r.id, c: corners(r) }));
  for (let i = 0; i < hb.length; i++) {
    for (let j = i + 1; j < hb.length; j++) {
      if (crosses(hb[i].c, hb[j].c)) {
        hits++;
        console.error('HAMLET OVERLAP:', h.id, hb[i].id, 'vs', hb[j].id);
      }
    }
  }
}
for (const cp of C.camps) {
  const cb = (cp.records || []).map(r => ({ id: r.id, c: corners(r) }));
  for (let i = 0; i < cb.length; i++) {
    for (let j = i + 1; j < cb.length; j++) {
      if (crosses(cb[i].c, cb[j].c)) {
        hits++;
        console.error('CAMP OVERLAP:', cp.id, cb[i].id, 'vs', cb[j].id);
      }
    }
  }
}
const maidanCampBoxes = (C.maidan_camps || []).flatMap(cp => (cp.records || []).map(r => ({ id: r.id, c: corners(r) })));
const maidanPierBoxes = X.maidan.map(m => ({ id: m.id, c: corners({ x: m.x, z: m.z, yaw: m.yaw || 0, hx: 5, hz: 4 }) }));
for (let i = 0; i < maidanCampBoxes.length; i++) {
  for (let j = i + 1; j < maidanCampBoxes.length; j++) {
    if (crosses(maidanCampBoxes[i].c, maidanCampBoxes[j].c)) {
      hits++;
      console.error('MAIDAN CAMP OVERLAP:', maidanCampBoxes[i].id, 'vs', maidanCampBoxes[j].id);
    }
  }
  for (const tb of boxes.concat(maidanPierBoxes)) {
    if (crosses(maidanCampBoxes[i].c, tb.c)) {
      hits++;
      console.error('MAIDAN CAMP VS TOWN/PIER:', maidanCampBoxes[i].id, 'vs', tb.id);
    }
  }
}
assert.strictEqual(hits, 0, 'Expected zero overlaps across town, 18 hamlets, 12 camps & 2 Maidan festival camps');
console.log('PASS Umapampa town + country tests: ' + c.people + ' urban, ' + C.census.people + ' rural (' + okHamlets.length + ' hamlets), ' + C.census.campPeople + ' camp (' + C.camps.length + ' camps), ' + C.census.maidanCampPeople + ' maidan camp (' + C.maidan_camps.length + ' pitches), ' + C.cairns.length + ' cairns, 0 overlaps.');
