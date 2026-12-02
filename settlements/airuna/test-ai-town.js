// node settlements/airuna/test-ai-town.js: Airuna Stages A2+A3 layout and upland country assertions
'use strict';
const assert = require('assert');
const fs = require('fs');
const path = require('path');
const L = require('./ai-load.js');

const LAID_PATH = path.join(L.ROOT, 'godot', 'data', 'airuna', 'airuna-laid.json');
let pass = 0, fail = 0;
function check(name, cond, detail) {
  if (cond) { pass++; console.log('PASS ', name, detail ? ' (' + detail + ')' : ''); }
  else { fail++; console.error('FAIL ', name, detail ? ' (' + detail + ')' : ''); }
}

const corners = r => {
  const c = Math.cos(r.ry), s = Math.sin(r.ry), hw = r.w / 2, hd = r.d / 2;
  return [[-hw, -hd], [hw, -hd], [hw, hd], [-hw, hd]].map(([u, v]) => [r.x + u * c + v * s, r.z - u * s + v * c]);
};
const crosses = (A, B) => {
  const ax = P => [0, 1].map(i => { const dx = P[i + 1][0] - P[i][0], dz = P[i + 1][1] - P[i][1], l = Math.hypot(dx, dz) || 1; return [-dz / l, dx / l]; });
  for (const a of ax(A).concat(ax(B))) {
    const pa = A.map(p => p[0] * a[0] + p[1] * a[1]), pb = B.map(p => p[0] * a[0] + p[1] * a[1]);
    if (Math.max(...pa) < Math.min(...pb) + 0.25 || Math.max(...pb) < Math.min(...pa) + 0.25) return false;
  }
  return true;
};

check('airuna-laid.json exists', fs.existsSync(LAID_PATH));
const laid = JSON.parse(fs.readFileSync(LAID_PATH, 'utf8'));

const X = L.make();
const X2 = L.make();
const C = L.country(X);

check('deterministic town generation', JSON.stringify(X.lots) === JSON.stringify(X2.lots));
check('census population inside 6000..9000', X.census.people >= 6000 && X.census.people <= 9000, 'people=' + X.census.people);
check('all three baserri tiers placed',
  (X.census.byKey.ht_baserri_small || 0) > 20 &&
  (X.census.byKey.ht_baserri || 0) > 10 &&
  (X.census.byKey.ht_baserri_lord || 0) > 5,
  JSON.stringify(X.census.byKey));

let overlaps = 0;
const boxes = X.lots.map(corners);
for (let i = 0; i < boxes.length; i++) {
  for (let j = i + 1; j < boxes.length; j++) {
    if (Math.hypot(X.lots[i].x - X.lots[j].x, X.lots[i].z - X.lots[j].z) < 60 && crosses(boxes[i], boxes[j])) overlaps++;
  }
}
check('zero lot-lot OBB overlaps', overlaps === 0, 'overlaps=' + overlaps);

let fixedOverlaps = 0;
const fBoxes = X.fixed.map(f => corners({ x: f.x, z: f.z, ry: f.yaw, w: 2 * f.hx, d: 2 * f.hz }));
for (let i = 0; i < boxes.length; i++) {
  for (let j = 0; j < fBoxes.length; j++) {
    if (Math.hypot(X.lots[i].x - X.fixed[j].x, X.lots[i].z - X.fixed[j].z) < 60 && crosses(boxes[i], fBoxes[j])) fixedOverlaps++;
  }
}
check('zero lot-fixed OBB overlaps', fixedOverlaps === 0, 'overlaps=' + fixedOverlaps);

const fKinds = new Set(X.fixed.map(f => f.kind));
check('fixed landmarks include sanctuary, council, circle, nuraghe, shrine, stele',
  ['sanctuary', 'council', 'circle', 'nuraghe', 'shrine', 'stele'].every(k => fKinds.has(k)),
  Array.from(fKinds).join(','));

check('outside works: forges, stores, folds, tombs, nuraghi',
  X.forges.length >= 4 && X.stores.length >= 8 && X.folds.length >= 4 && X.tombs.length >= 2 && X.nuraghi.length >= 2,
  `forges=${X.forges.length}, stores=${X.stores.length}, folds=${X.folds.length}, tombs=${X.tombs.length}, nuraghi=${X.nuraghi.length}`);

check('four upland drove roads routed without error and grade <= 0.14',
  C.roads.length === 4 && C.roads.every(r => !r.error && r.maxGrade <= 0.14),
  C.roads.map(r => `${r.to}:${r.error || (r.maxGrade * 100).toFixed(1) + '%'}`).join(', '));

const goodHamlets = C.hamlets.filter(h => !h.error);
check('country hamlets placed along drove roads',
  goodHamlets.length >= 6 && C.census.people >= 1000,
  `good=${goodHamlets.length}/${C.hamlets.length}, people=${C.census.people}`);

check('drove-road circles and stelae placed',
  C.circles.length >= 4 && C.stelae.length >= 4,
  `circles=${C.circles.length}, stelae=${C.stelae.length}`);

const revMegas = X.megaliths.filter(m => m.revered);
const cRuined = C.megaliths.filter(m => m.state === 'ruined').length;
const allMegas = X.megaliths.concat(C.megaliths);
const glowing = allMegas.filter(m => m.glow && m.glow !== 'none').length;
const seeds = new Set(allMegas.map(m => m.design_seed));
const forms = new Set(allMegas.map(m => m.formation));
const circlesN = allMegas.filter(m => m.formation === 'circle').length;
check('revered capital Megaliths & broken/inert countryside Megaliths populated',
  revMegas.length >= 4 && C.megaliths.length >= 18 && cRuined * 2 >= C.megaliths.length &&
  C.megaliths.every(m => !m.revered) && glowing >= 2 && glowing * 3 < allMegas.length,
  `capital=${revMegas.length}, country=${C.megaliths.length} (ruined=${cRuined}), glowing=${glowing}/${allMegas.length}`);
check('unique procedural design_seeds and solo/twins/triplets/rare circle formations',
  seeds.size === allMegas.length && ['solo', 'twins', 'triplets', 'circle'].every(f => forms.has(f)) && circlesN === 1,
  `uniqueSeeds=${seeds.size}/${allMegas.length}, formations=${Array.from(forms).join(',')}, circles=${circlesN}`);

check('baked JSON matches generator totals',
  laid.lots.length === X.lots.length && laid.census.people === X.census.people &&
  laid.country.people === C.census.people && laid.megaliths.length === allMegas.length);

console.log(`Airuna Town & Country: ${pass} passed, ${fail} failed`);
process.exit(fail > 0 ? 1 : 0);
