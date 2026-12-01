// node core/world/test-world-sites-grade.js: a kept link's hops joined at the ruling grade (48s-world-sites.js holdGrade).
// Each hop of a kept link (keptRoute) pins its ends to the land; the next hop starts a few metres on, so on a steep slope the
// join was a step at the land's grade (the Iziz cluster's Mav's Refuge-Girder link, 2026-11-30: 1.79 m over 5.7 m, 31.4 %).
// Each check is paired with its negative (tools/ktest.js).
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..');
global.window = global;
vm.runInThisContext(fs.readFileSync(path.join(ROOT, 'core/world/48s-world-sites.js'), 'utf8'), { filename: '48s-world-sites.js' });

const RG = 0.08;
/* the steepest step of a line [[x, z, e]] */
const steepest = P => { let g = 0; for (let i = 1; i < P.length; i++) { const d = Math.hypot(P[i][0] - P[i - 1][0], P[i][1] - P[i - 1][1]); if (d > 0) g = Math.max(g, Math.abs(P[i][2] - P[i - 1][2]) / d); } return g; };
const holds = P => steepest(P) <= RG + 0.005;

/* two hops on a slope falling 31 % across the line: each held to 8 % within itself, the second starting 5.7 m past the
   first's end, both ends pinned to the land there (the case the Iziz cluster's link baked) */
const joined = () => {
  const A = [], B = [];
  for (let i = 0; i <= 10; i++) A.push([-37000, -50805.7 + i * 20, -1489.3 - i * 0.2]);   /* ends at -50605.7, -1491.3 */
  for (let i = 0; i <= 10; i++) B.push([-37000, -50600 + i * 20, -1489.51 + i * 0.1]);    /* starts 5.7 m on, 1.79 m higher */
  return A.concat(B).map(p => p.slice());
};

const raw = joined();
T.ok('the joined hops step at the land\'s grade before the hold (the 2026-11-30 case)', steepest(raw) > 0.3, 'steepest ' + steepest(raw).toFixed(3));
T.neg('a kept link\'s joined line holds its ruling grade', holds, joined(), KSITES.holdGrade(joined(), RG));

const held = KSITES.holdGrade(joined(), RG);
T.ok('the hold never lowers a point (no road pushed toward the water a causeway rides over)', held.every((p, i) => p[2] >= raw[i][2] - 1e-9),
  'lowered: ' + held.filter((p, i) => p[2] < raw[i][2] - 1e-9).length);
T.ok('the ends stay where the router pinned them', held[0][2] === raw[0][2] && held[held.length - 1][2] === raw[raw.length - 1][2]);
const moved = held.filter((p, i) => Math.abs(p[2] - raw[i][2]) > 1e-9).length;
T.ok('only the points round the join move (a fill of at most the step)', moved > 0 && moved < 6 && Math.max(...held.map((p, i) => p[2] - raw[i][2])) <= 1.79 + 1e-9, moved + ' moved');

/* a line already within its grade comes back as it was */
const flat = [[0, 0, 10], [20, 0, 10.5], [40, 0, 11], [60, 0, 11.2]];
T.ok('a line within its grade is unchanged', JSON.stringify(KSITES.holdGrade(flat.map(p => p.slice()), RG)) === JSON.stringify(flat));
T.done();
