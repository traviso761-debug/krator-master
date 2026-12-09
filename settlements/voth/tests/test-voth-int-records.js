/* settlements/voth/tests/test-voth-int-records.js: N5 of tools/asbuilt/FIX-PLANS.md plan 3 (asbuilt-fix-briefs-2.md): K2's record
   checks run on Voth's city plan, not only kits/interiors. The cantons' interiors (targets/voth-city/40-vc-interiors.js
   VC.intPlanAll, with the Palace from its blueprint, 40c-40e) are [G data]: they run here in node from the build's own
   sources (nothing copied: the VOTH closure is build.py's voth_city_fragment(), the rest read in the page's order), in about
   two seconds, and every canton's rooms, halls and tunnels are checked as records:
     1. DOORLESS: a room with no door (the review: 53 doorless rooms in the Ancestry);
     2. DOOR OFF ITS OUTLINE: a room's door more than DOOR_TOL from its room's rectangle;
     3. DOOR ONTO NOTHING: the point 0.6 m out of a door (along its normal) in no room, hall or tunnel of that storey, and not
        outside the canton's tier (a door must open into something the plan lays);
     4. OVERLAP: a room and a hall of one storey sharing more than OVERLAP_MIN m2 of plan (the review: the Palace blueprint's
        rooms over its halls, 88,579 m2).
   The counts found when the test was written are EXPECTED (per canton and check, m2 for overlaps): a count may only fall,
   anything over fails; a fix lowers them. Run: node settlements/voth/tests/test-voth-int-records.js [--list] */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.resolve(__dirname, '../../..'), VOTH_DIR = path.join(ROOT, 'settlements/voth'), LIST = process.argv.includes('--list');
const DOOR_TOL = 0.35, OUT = 0.6, OVERLAP_MIN = 0.5;

/* ---------------------------------------------------------------- the plan, in node */
let vothFrag = null;
for (const py of ['python3', 'python']) {
  try {
    vothFrag = cp.execFileSync(py, ['-c', 'import sys; sys.path.insert(0, "."); import build; sys.stdout.buffer.write(build.voth_city_fragment().encode("utf-8"))'],
      { cwd: VOTH_DIR, encoding: 'utf8', maxBuffer: 64 << 20, env: Object.assign({}, process.env, { KRATOR_ALLOW_PLAIN_BUILD: '1' }), stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) { /* the next name */ }
}
if (!vothFrag) { console.log('FAIL no python to lift the VOTH closure (settlements/voth/build.py voth_city_fragment)'); process.exit(1); }
globalThis.window = globalThis; globalThis.self = globalThis; globalThis.innerWidth = 1280; globalThis.innerHeight = 720;
const CITY = 'core/city/', VC_ = f => 'settlements/voth/targets/voth-city/' + f + '.js';
const LOAD = ['kits/ancients/three.min.js', 'core/rand/08-core-rand.js', 'core/tags/50-core-tags.js', 'core/tags/52-core-tags-vocab.js', 'core/clock/20-core-clock.js',
  'core/space/20-core-space.js', CITY + '10-city-core.js', CITY + '12-city-index.js', CITY + '15-city-ground.js', VC_('15-vc-tune'),
  CITY + '20-city-plan.js', CITY + '25-city-site.js', CITY + '31-city-steps-b.js', CITY + '32-city-steps-c.js', CITY + '33-city-strategies.js', CITY + '34-city-radial.js', CITY + '40-city-kcity.js',
  'core/groundcover/10-gcover-core.js', 'core/groundcover/20-gcover-city.js', 'core/kits/10-core-kits.js', CITY + '42-city-multikit.js',
  'core/catalog/krator-furniture-core.js', 'core/catalog/krator-asset-engine.js', 'settlements/voth/catalog/lod.js', 'kits/catalog/krator-master-buildings-voth.js',
  'settlements/voth/catalog/registry/voth-city-captured.data.js', 'settlements/voth/catalog/registry/voth-city-captured.js',
  null, 'settlements/voth/targets/voth-site/10-site-model.js', 'settlements/voth/targets/voth-site/20-site-cantons.js'].concat(
  ['30-vc-site', '31-vc-voth', '31b-vc-chinampa', '32-vc-city', '33-vc-country', '34-vc-transit', '35-vc-steps', '36-vc-census', '37-vc-light', '37b-vc-canopies',
   '38-vc-flora', '39-vc-furnish', '40-vc-interiors', '40b-vc-suites', '40c-vc-palace-plan', '40d-vc-blueprint', '40e-vc-palace-doors', '41-vc-building-interiors'].map(VC_));
/* the catalog's asset engine is browser code: it defines ASSET (which the captured registry needs) and then stops at its
   renderer (no document in node); that stop is expected, any other load error fails */
const BROWSER_TAIL = new Set(['core/catalog/krator-asset-engine.js']);
for (const f of LOAD) {
  if (f === null) { vm.runInThisContext(vothFrag, { filename: 'VOTH (build.py voth_city_fragment)' }); continue; }
  try { vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f }); }
  catch (e) { if (!BROWSER_TAIL.has(f) || typeof globalThis.ASSET === 'undefined') throw e; }
}
const t0 = Date.now();
globalThis.CANT.planA();
globalThis.VC.intPlanAll();
const C = globalThis.VC.INT.cantons;
T.ok('Voth\'s canton interiors plan in node', Object.keys(C).length >= 10 && C.Palace && C.Palace.rooms.length > 1000,
  Object.keys(C).map(k => k + ' ' + C[k].rooms.length).join(', ') + ' in ' + (Date.now() - t0) + ' ms');

/* ---------------------------------------------------------------- the checks on one canton's records */
const inBox = (b, x, z) => x > b.x0 && x < b.x1 && z > b.z0 && z < b.z1;
const boxDist = (b, x, z) => { const dx = Math.max(b.x0 - x, 0, x - b.x1), dz = Math.max(b.z0 - z, 0, z - b.z1);
  const inside = dx === 0 && dz === 0; return inside ? Math.min(x - b.x0, b.x1 - x, z - b.z0, b.z1 - z) : Math.hypot(dx, dz); };
const sameStorey = (a, b) => Math.abs(a.y - b.y) < 0.5;
function check(P) {
  const F = { doorless: [], offOutline: [], ontoNothing: [], overlap: 0, overlapAt: [] };
  const rooms = P.rooms || [], halls = (P.halls || []).concat(P.tunnels || []), all = rooms.concat(halls);
  const outerR = (P.tiers || []).reduce((m, t) => Math.max(m, t.R || 0), 0);
  for (const r of rooms) {
    if (r.x0 == null) continue;
    const d = r.door;
    if (!d) { if (!r.gallery && !r.open) F.doorless.push(r.id || r.name); continue; }
    const off = boxDist(r, d.x, d.z);
    if (off > DOOR_TOL) F.offOutline.push((r.id || r.name) + ' ' + off.toFixed(2) + ' m');
    const n = d.n || [0, 0], ox = d.x + n[0] * OUT, oz = d.z + n[1] * OUT;
    const into = all.some(q => q !== r && q.x0 != null && sameStorey(q, r) && inBox(q, ox, oz));
    const outside = P.M && outerR && Math.hypot(ox - P.M.x, oz - P.M.z) > outerR;
    if (!into && !outside) F.ontoNothing.push((r.id || r.name) + ' at (' + d.x.toFixed(1) + ', ' + d.z.toFixed(1) + ')');
  }
  /* an open room (a great hall, an atrium) is a hall-like space, and the plan keeps it twice, as a room and as a hall of the
     same box: neither is an overlap */
  const mirror = (r, h) => Math.abs(r.x0 - h.x0) < .05 && Math.abs(r.x1 - h.x1) < .05 && Math.abs(r.z0 - h.z0) < .05 && Math.abs(r.z1 - h.z1) < .05;
  for (const r of rooms) for (const h of P.halls || []) {
    if (r.x0 == null || h.x0 == null || r.open || !sameStorey(r, h) || mirror(r, h)) continue;
    const w = Math.min(r.x1, h.x1) - Math.max(r.x0, h.x0), l = Math.min(r.z1, h.z1) - Math.max(r.z0, h.z0);
    if (w > 0.05 && l > 0.05 && w * l > OVERLAP_MIN) { F.overlap += w * l; if (F.overlapAt.length < 3) F.overlapAt.push((r.id || r.name) + ' over ' + (h.name || h.zone) + ' ' + (w * l).toFixed(1) + ' m2'); }
  }
  F.overlap = Math.round(F.overlap);
  return F;
}

/* the counts when the test was written (2026-12-08, origin/main e28e98461): per canton, doorless, offOutline, ontoNothing,
   overlap (m2). A count may only fall. */
const EXPECTED = require('./voth-int-records-expected.json').cantons;
const counts = {};
for (const cn of Object.keys(C).sort()) {
  const F = check(C[cn]), got = { doorless: F.doorless.length, offOutline: F.offOutline.length, ontoNothing: F.ontoNothing.length, overlap: F.overlap }, lim = EXPECTED[cn] || {};
  counts[cn] = got;
  const over = Object.keys(got).filter(k => got[k] > (lim[k] || 0));
  T.ok(cn + ': no new record fault (' + JSON.stringify(got) + ')', !over.length,
    over.map(k => k + ' ' + got[k] + ' over ' + (lim[k] || 0) + ': ' + (k === 'overlap' ? F.overlapAt : F[k]).slice(0, 3).join('; ')).join(' | '));
  const fell = Object.keys(lim).filter(k => got[k] < lim[k]);
  if (fell.length) console.log('note: ' + cn + ' fell (lower voth-int-records-expected.json): ' + fell.map(k => k + ' ' + got[k] + ' < ' + lim[k]).join(', '));
  if (LIST) for (const k of ['doorless', 'offOutline', 'ontoNothing', 'overlapAt']) F[k].forEach(s => console.log('  ' + cn + ' ' + k + ': ' + s));
}
if (process.argv.includes('--counts')) console.log(JSON.stringify(counts, null, 1));

/* ---------------------------------------------------------------- negatives: each check catches its fault */
{
  const R = { id: 'neg.r', x0: 0, x1: 4, z0: 0, z1: 4, y: 0, h: 3, door: { x: 4, z: 2, w: 1, n: [1, 0] } };
  const H = { name: 'neg.hall', x0: 4, x1: 7, z0: -2, z1: 6, y: 0, h: 3, kind: 'hall' };
  const plan = rooms => ({ rooms, halls: [H], tunnels: [], tiers: [{ R: 50 }], M: { x: 0, z: 0 } });
  const clean = P => { const F = check(P); return !F.doorless.length && !F.offOutline.length && !F.ontoNothing.length && !F.overlap; };
  T.neg('a room with no door is caught', clean, plan([Object.assign({}, R, { door: null })]), plan([R]));
  T.neg('a door 1 m off its room is caught', clean, plan([Object.assign({}, R, { door: Object.assign({}, R.door, { x: 5 }) })]), plan([R]));
  T.neg('a door onto nothing is caught', clean, plan([Object.assign({}, R, { door: { x: 0, z: 2, w: 1, n: [-1, 0] } })]), plan([R]));
  T.neg('a room over a hall is caught', clean, plan([Object.assign({}, R, { x1: 6, door: Object.assign({}, R.door, { x: 6 }) })]), plan([R]));
}
T.done();
