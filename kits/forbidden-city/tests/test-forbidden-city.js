#!/usr/bin/env node
/* kits/forbidden-city/tests/test-forbidden-city.js: the [G data] fragments (42, 42b, 43) in a VM with no THREE and no
   DOM, on the Star Arcology's geometry and the Sanctum's plan read in place: determinism, the audit and its negatives
   (each a fault and a fix), the edits overlay, the sizing, the access graph, the strata and the midway style. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);

const HERE = path.join(__dirname, '..');
const ROOT = path.join(HERE, '..', '..');
const ctx = vm.createContext({ Math, Object, Array, String, Number, JSON, Set, Map, Float64Array, Uint32Array, Infinity });
ctx.globalThis = ctx;
[
  path.join(ROOT, 'core', 'rand', '08-core-rand.js'),
  path.join(ROOT, 'core', 'space', '20-core-space.js'),
  path.join(ROOT, 'kits', 'star-arcology', 'src', '40-sa-geom.js'),
  path.join(ROOT, 'kits', 'star-arcology', 'src', '41-sa-plan.js'),
  path.join(ROOT, 'kits', 'ancients', 'targets', 'sanctum', '8ar0-sanctum-plan.js'),
  path.join(HERE, 'src', '42-fc-style.js'),
  path.join(HERE, 'src', '42b-fc-plan.js'),
  path.join(HERE, 'src', '42c-fc-rooms.js'),
  path.join(HERE, 'src', '43-fc-audit.js')
].forEach(f => vm.runInContext(fs.readFileSync(f, 'utf8'), ctx, { filename: f }));
const FC = vm.runInContext('FC', ctx), SANCTUM = vm.runInContext('SANCTUM', ctx), SA = vm.runInContext('SA', ctx);
const audit = p => FC.audit(p).ok;
const plan = edits => FC.plan({ seed: 1206, edits: edits });

const p1 = plan(), p2 = plan();
T.ok('the plan is deterministic and runs without THREE or DOM', JSON.stringify(p1) === JSON.stringify(p2));
const A = FC.audit(p1);
T.ok('the plan passes its audit', A.ok, A.fails.slice(0, 4).join('; '));

/* ---- the geometry: a hexagram on the Sanctum's own axes ---- */
T.ok('six points, each on a Sanctum gate axis, each valley under a ministry',
  p1.points.length === 6 && p1.points.every((pt, k) => Math.abs(pt.th - SANCTUM.FACE_P(k)) < 1e-9) && p1.outline.length === 18,
  p1.outline.length + ' outline points');
T.ok('each point holds one hexagonal court and two bureau yards; twelve yards, two per ministry',
  p1.points.every(pt => pt.court.pts.length === 6 && pt.yards.length === 2) &&
  [0, 1, 2, 3, 4, 5].every(m => p1.points.reduce((n, pt) => n + pt.yards.filter(y => y.ministry === m).length, 0) === 2));
T.ok('six islands stand in the Mirror Moat, and the water knows it',
  p1.islands.length === 6 && p1.islands.every(i => !FC.wet(i.c[0], i.c[1])) && FC.wet(0, 390) && !FC.wet(0, 600) && FC.waterH(0, 600) < -1000);
T.ok('the terrain is level under the precinct (its platform is a drawn floor) and rolls beyond 1.5 km',
  FC.groundH(0, 600) === 0 && FC.groundH(0, 1400) === 0 && FC.groundH(2600, 900) !== 0 &&
  p1.floors.filter(f => f.kind === 'court').every(f => f.y === FC.DIM.Y.plat), FC.groundH(2600, 900).toFixed(2));

/* ---- the programme: functions of the State and of the Heirs ---- */
const H = FC.housed(p1), FN = FC.FUNCTIONS.state.concat(FC.FUNCTIONS.heirs);
T.ok('every function of the State and of the Heirs is housed exactly once',
  FN.length === 43 && FN.every(f => (H[f] || []).length === 1), FN.filter(f => (H[f] || []).length !== 1).join(', '));
T.ok('three courts are the State\'s and three the Heirs\'',
  p1.points.filter(pt => pt.side === 'state').length === 3 && p1.points.filter(pt => pt.side === 'heirs').length === 3);
const dAll = FC.reach(p1, 'all'), dHeirs = FC.reach(p1, 'heirs');
T.ok('no subject reaches an island; an Heir reaches all six',
  p1.islands.every(i => dAll[i.id] == null && dHeirs[i.id] != null));
T.ok('six portals, and the north gate lets no one in',
  FC.portals(p1).length === 6 && FC.portals(p1).filter(q => q.traffic === 'out').length === 1, JSON.stringify(FC.portals(p1).map(q => [q.id, q.traffic])));

/* ---- the strata and the midway style ---- */
const Z = FC.sizing(p1);
T.ok('five strata stand, the kept Ancient floor under 15%, the average midway',
  FC.ERAS.every(e => Z.share[e.id] > 0) && Z.share.e0 <= 0.15 && Z.meanT >= 0.40 && Z.meanT <= 0.60, JSON.stringify(Z.share) + ' t ' + Z.meanT);
T.ok('the house palette is the midpoint of the Star Arcology and the Sanctum, role by role', FC.midway(FC.STYLE.house, FC.STYLE.tol).ok);
T.ok('each stratum sits further toward the Sanctum than the one before it',
  FC.ERAS.every((e, i) => i === 0 || e.t > FC.ERAS[i - 1].t), FC.ERAS.map(e => e.t).join(' '));
T.ok('the precinct holds a court city: 5,000 to 15,000 people, a fifth of them living in',
  Z.people >= 5000 && Z.people <= 15000 && Z.residents > 1000 && Z.residents < Z.people, Z.people + ' people, ' + Z.residents + ' resident, ' + Z.floor + ' m2');
T.ok('every head has closed eyes and a rank\'s metal; some are veiled',
  p1.heads.every(h => h.eyes === 'closed') && p1.heads.some(h => h.veiled), p1.heads.length + ' heads');
T.ok('four keepers stand in every court: cast statues with closed eyes, the outward pair in the pose of the court\'s office',
  p1.statues.length === 24 && p1.points.every((pt, k) => p1.statues.filter(t => t.point === k).length === 4 &&
    p1.statues.filter(t => t.point === k && /\.out\./.test(t.id)).every(t => t.pose === FC.STATUE_POSE[pt.fn])) &&
    p1.statues.every(t => t.eyes === 'closed'), p1.statues.length + ' statues');
const rooms = FC.rooms(p1), RA = FC.auditRooms(p1, rooms);
T.ok('every storey of every star and range is rooms inside its tier, doors and windows on their walls, none overlapping',
  RA.ok && RA.rooms >= 2600 && RA.levels >= 4, RA.ok ? RA.rooms + ' rooms on ' + RA.levels + ' storeys in ' + RA.buildings + ' buildings, ' + RA.floor + ' m2' : RA.fails.slice(0, 3).join('; '));
T.ok('every room is reached from a way out by doors and stairs, and a roof space lies over every tier and pitched range',
  RA.ok && RA.exits >= 900 && RA.stairs >= 80 && RA.lofts >= 100 && rooms.filter(R => R.roof).every(R => R.furnish === false && !R.doors.length),
  RA.exits + ' rooms with a way out, ' + RA.stairs + ' stairs, ' + RA.lofts + ' roof spaces');
{
  // the rooms fill a storey: on the ground floor of the Hall of Supreme Accord, nine tenths of the tier inside its outer walls
  const st = p1.stars.find(q => q.id === 'fc.s.hall'), g = rooms.filter(R => R.building === st.id && R.level === 0 && !R.roof);
  const a = g.reduce((s, R) => s + Math.abs(SA.polyArea(R.poly)), 0), whole = Math.abs(SA.polyArea(SA.outline(st, 0, false)));
  T.ok('the rooms of a storey fill it: what is left is the depth of its walls', a / whole > 0.8 && a / whole < 1, Math.round(a) + ' of ' + Math.round(whole) + ' m2 (' + Math.round(100 * a / whole) + '%)');
  const D = FC.openings(p1, rooms), n = Object.keys(D).reduce((s, k) => s + D[k].length, 0);
  T.ok('every way out is a doorway on the wall line of its building', n >= RA.exits && Object.keys(D).every(k => D[k].every(o => {
    const s2 = p1.stars.find(q => q.id === k), r2 = p1.ranges.find(q => q.id === k), P = s2 ? SA.outline(s2, 0, false) : r2.rect;
    return P.some((a2, i) => { const b = P[(i + 1) % P.length], ex = b[0] - a2[0], ez = b[1] - a2[1], l = Math.hypot(ex, ez); return Math.abs((o.x - a2[0]) * -ez / l + (o.z - a2[1]) * ex / l) < 0.05; });
  })), n + ' doorways');
}
T.ok('the rooms are the same on a second run', JSON.stringify(FC.rooms(plan())) === JSON.stringify(rooms));
T.ok('the audience halls, archives, shrines and offices take the precinct\'s own programmes',
  ['fc_audience', 'fc_archive', 'fc_shrine', 'fc_office'].every(k => FC.PROGRAMS[k] && RA.kinds[k] > 0), JSON.stringify(RA.kinds));
const GH = rooms.filter(R => R.fixtures.some(f => f.kind === 'column'));
{
  const cells = rooms.filter(R => /_cell$/.test(R.kind)), big = rooms.filter(R => !R.roof && R.furnish !== false && !R.tall && Math.abs(SA.polyArea(R.poly)) > 800);
  T.ok('a cell is a cell (36 m2 at most), and no room but a court\'s great hall is over 800 m2', cells.length >= 150 && cells.every(R => Math.abs(SA.polyArea(R.poly)) <= 36) && big.length === 0,
    cells.length + ' cells; ' + big.map(R => R.id + ' ' + Math.round(Math.abs(SA.polyArea(R.poly)))).slice(0, 4).join(', '));
}
T.ok('each court\'s great hall has two rows of columns, and an audience hall a dais dressed with the Heir\'s screen and seat',
  GH.length === 6 && GH.every(R => R.fixtures.filter(f => f.kind === 'column').length === 10) &&
    GH.filter(R => R.dress).length === GH.filter(R => R.kind === 'fc_audience').length && GH.some(R => R.dress) && GH.filter(R => R.dress).every(R => R.kind === 'fc_audience' && R.dress.some(p => p.key === 'et_court_censorate_chair')),
  GH.length + ' great halls, ' + RA.fixtures + ' fixtures, ' + RA.dress + ' dressed pieces');
T.ok('the Sanctum at the centre is the star: three tiers, points over the gates',
  SANCTUM.plan({}).tiers.length === 3 && SANCTUM.outline(0).length === 24, SANCTUM.outline(0).length + ' outline points');

/* ---- negatives: the check fails on the fault and passes on the fix ---- */
T.neg('a striding statue fails the audit',
  pose => { const p = plan(); p.statues[0].pose = pose; return audit(p); },
  'stride', p1.statues[0].pose);
T.neg('a statue with open eyes fails the audit',
  eyes => { const p = plan(); p.statues[2].eyes = eyes; return audit(p); },
  'open', 'closed');
T.neg('a room moved out of its building fails the rooms audit',
  dx => { const p = plan(), L = FC.rooms(p); L[5].poly = L[5].poly.map(q => [q[0] + dx, q[1]]); return FC.auditRooms(p, L).ok; },
  400, 0);
T.neg('a column in a doorway fails the rooms audit',
  on => { const p = plan(), L = FC.rooms(p), R = L.find(q => q.fixtures.some(f => f.kind === 'column')); if (on) { R.fixtures[0].x = R.doors[0].at[0]; R.fixtures[0].z = R.doors[0].at[1]; } return FC.auditRooms(p, L).ok; },
  true, false);
T.neg('an upper storey with its stairs taken away fails the rooms audit',
  cut => { const p = plan(), L = FC.rooms(p); if (cut) L.forEach(q => { if (q.level === 1) q.links = []; }); return FC.auditRooms(p, L).ok; },
  true, false);
T.neg('a door only one of its two rooms has fails the rooms audit',
  cut => { const p = plan(), L = FC.rooms(p), A = L.find(q => q.doors.some(d => d.to !== 'street')), d = A.doors.find(q => q.to !== 'street'), B = L.find(q => q.id === d.to);
    if (cut) B.doors = B.doors.filter(q => q.to !== A.id); return FC.auditRooms(p, L).ok; },
  true, false);
T.neg('a stair standing outside its room fails the rooms audit',
  dx => { const p = plan(), L = FC.rooms(p), R = L.find(q => q.fixtures.some(f => f.kind === 'stair')), f = R.fixtures.find(q => q.kind === 'stair'); f.x += dx; return FC.auditRooms(p, L).ok; },
  300, 0);
T.neg('a door off its room\'s walls fails the rooms audit',
  d => { const p = plan(), L = FC.rooms(p); L[9].doors[0].at = [L[9].doors[0].at[0] + d, L[9].doors[0].at[1] + d]; return FC.auditRooms(p, L).ok; },
  3, 0);
T.neg('a bridge from the ring avenue to an island fails the audit',
  who => { const p = plan(); p.links.push({ id: 'x', a: 'ring', b: p.islands[0].id, way: 'x', who: who, dir: 'both' }); return audit(p); },
  'all', 'heirs');
T.neg('a hall moved into its ranges fails the audit',
  cz => audit(plan({ set: { 'fc.s.hall': { cz: cz } } })),
  700, p1.stars.find(s => s.id === 'fc.s.hall').cz);
T.neg('a head with open eyes fails the audit',
  eyes => { const p = plan(); p.heads[3].eyes = eyes; return audit(p); },
  'open', 'closed');
T.neg('a head of no rank\'s metal fails the audit',
  m => { const p = plan(); p.heads[0].metal = m; return audit(p); },
  'copper', 'gold');
T.neg('a function housed twice fails the audit',
  fn => { const p = plan(); const r = p.ranges.find(q => q.fn == null); r.fn = fn; return audit(p); },
  FN[0], null);
T.neg('a hall that is not a bureau tiled in celadon fails the audit',
  st => { const p = plan(); p.stars.find(s => s.id === 'fc.s.hall').style = st; return audit(p); },
  'celadon', 'gilt');
T.neg('a later building in the Ancients\' cyan fails the audit',
  st => { const p = plan(); const s = p.stars.find(q => q.era === 'e3' && q.kind === 'house'); s.style = st; return audit(p); },
  'anc', 'paper');
T.neg('an entry through the Gate of the Ancestors fails the audit',
  dir => { const p = plan(); p.links.filter(l => l.way === 'fc.n.gate').forEach(l => { l.dir = dir; }); return audit(p); },
  'both', 'out');
T.neg('a palette that is not midway fails the check',
  t => FC.midway(FC.palette(t), FC.STYLE.tol).ok,
  0.8, 0.5);
T.neg('a top tier wider than the one under it fails the audit',
  k => { const p = plan(); const s = p.stars.find(q => q.id === 'fc.s.hall'); s.tiers[s.tiers.length - 1].R *= k; return audit(p); },
  3, 1);

const e = plan({ set: { 'fc.no.such.star': { cx: 3 }, 'fc.s.hall': { spire: 7 } } });
T.ok('an edit for an unknown id is skipped, a known one applied', e.edits.skipped === 1 && e.edits.applied === 1, JSON.stringify(e.edits));
T.done();
