/* settlements/torus/tests/test-torus-plan-pieces.js: N4 of tools/asbuilt/FIX-PLANS.md plan 3 (asbuilt-fix-briefs-2.md): the plan's
   pieces name laid rooms. Torus's stage-4 plans (TORUS.buildStage4Plans: the Forest Ring Arcology and the four floorplanned
   landmarks) key each furniture piece to a room; the as-built review found pieces planned for the tether decks and the
   flats, which were not slabs of the plan, so they stood on nothing drawn. On the records alone, in node (the plan is
   [G data]): every piece stands inside a slab's outline of its own plan, within TOL of that slab's height, and names a room;
   on the arcology, the room it names is laid there (the slab under it is that room's kind: ROOM_ON), but for NOT_LAID.
     node settlements/torus/tests/test-torus-plan-pieces.js */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.resolve(__dirname, '../../..');
const TOL = 0.1;   /* m: a piece's foot against the slab it stands on */

globalThis.window = globalThis;
const LOAD = ['core/rand/08-core-rand.js', 'core/space/20-core-space.js']
  .concat(['40-tr-records', '41-tr-path', '41b-tr-network', '42-tr-highway', '43-tr-rail', '43b-tr-subway', '44-tr-dress', '44b-tr-war', '44c-tr-quake']
    .map(f => 'kits/ancient-transit/src/' + f + '.js'))
  .concat(['30-torus-arcology', '31-torus-kits-data', '32-torus-city-plan', '32b-torus-hinterland', '33-torus-rules', '34-torus-stage4-arcology', '35-torus-stage4-landmarks']
    .map(f => 'settlements/torus/src/' + f + '.js'));
for (const f of LOAD) vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
const TORUS = globalThis.TORUS, SEED = 20261118;   /* src/45-torus-stage.js TORUS_SEED */
const S4 = TORUS.buildStage4Plans(TORUS.buildCityPlan(SEED));

function inPoly(Q, x, z) { let c = false; for (let i = 0, j = Q.length - 1; i < Q.length; j = i++) { const a = Q[i], b = Q[j];
  if ((a[1] > z) !== (b[1] > z) && x < (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) + a[0]) c = !c; } return c; }
/* the pieces of one plan ({slabs: [{pts: [[x, z, y], ...]}], furn: [{key, x, y, z, room}]}) that stand on no slab -> [text] */
function offSlab(B) {
  const sl = B.slabs.map(s => ({ Q: s.pts.map(p => [p[0], p[1]]), y: s.pts[0][2] })), out = [];
  for (const f of B.furn) {
    if (!f.room) { out.push(f.key + ' at (' + f.x + ', ' + f.z + ') names no room'); continue; }
    const d = sl.filter(s => inPoly(s.Q, f.x, f.z)).map(s => f.y - s.y).sort((a, b) => Math.abs(a) - Math.abs(b))[0];
    if (d == null || Math.abs(d) > TOL) out.push(f.key + ' in ' + f.room + ' at (' + f.x + ', ' + f.y + ', ' + f.z + '): ' + (d == null ? 'no slab of the plan under it' : 'the nearest slab under it ' + d.toFixed(2) + ' m off'));
  }
  return out;
}

/* the arcology's slabs carry a kind, its pieces a room: the room is laid when the slab under the piece is the kind the room is
   laid as (this table: the plan's own names for one place). A room not in the table, or on another kind, is not laid there. */
const ROOM_ON = {
  foot_arcade_vault: ['foot_vault_wedge'], cider_tube_cellar: ['wheel_cider_tube_cellar'],
  hoist_rigger_waystation: ['barrel_waystation'], pump_relay_waystation: ['barrel_waystation'],
  cask_lower_waystation: ['barrel_waystation'], climber_hostel_waystation: ['barrel_waystation'],
  crown_band0_terrace: ['crown_ring_0'], crown_mother_orchard: ['crown_ring_1'], sacred_wild_ring_shrine: ['crown_ring_2']
};
/* the pieces whose room the plan does not lay (the review of 2026-12-07): the tether decks' crates and barrels stand on the
   Wheel's main deck (the 44 tether-winch platforms the fragment promises are not slabs), the flats' tables and bunks in the
   Foot Arcade's vault wedges. Per room, a count that may only fall: the arcologies fix lays these rooms. */
const NOT_LAID = { inner_tether_deck: 21, outer_tether_deck: 21, foot_arcade_flats: 7 };
function notLaid(A) {
  const sl = A.slabs.map(s => ({ Q: s.pts.map(p => [p[0], p[1]]), y: s.pts[0][2], k: s.kind })), n = {};
  for (const f of A.furn) {
    const kinds = sl.filter(s => inPoly(s.Q, f.x, f.z) && Math.abs(f.y - s.y) <= TOL).map(s => s.k);
    if (!kinds.some(k => (ROOM_ON[f.room] || []).includes(k))) n[f.room] = (n[f.room] || 0) + 1;
  }
  return n;
}
const plans = [S4.arcology].concat(S4.landmarks);
{
  const n = notLaid(S4.arcology), over = Object.keys(n).filter(r => n[r] > (NOT_LAID[r] || 0));
  const fell = Object.keys(NOT_LAID).filter(r => (n[r] || 0) < NOT_LAID[r]);
  T.ok('the arcology: every piece\'s room is laid under it, but for the known ' + JSON.stringify(NOT_LAID), !over.length,
    over.map(r => r + ': ' + n[r] + ' pieces on no slab of their room').join('; '));
  if (fell.length) console.log('note: fewer pieces off their rooms than recorded (lower NOT_LAID): ' + fell.map(r => r + ' ' + (n[r] || 0)).join(', '));
  T.neg('a piece whose room is not laid under it is caught', A => !Object.keys(notLaid(A)).length,
    Object.assign({}, S4.arcology, { furn: S4.arcology.furn.filter(f => f.room === 'inner_tether_deck').slice(0, 1) }),
    Object.assign({}, S4.arcology, { furn: S4.arcology.furn.filter(f => f.room === 'cider_tube_cellar').slice(0, 1) }));
}
T.ok('the stage-4 plans load in node with pieces to check', plans.length === 5 && plans.every(B => B.furn.length && B.slabs.length),
  plans.map(B => (B.id || 'arcology') + ' ' + B.furn.length + '/' + B.slabs.length).join(', '));
for (const B of plans) {
  const bad = offSlab(B);
  T.ok((B.id || 'the arcology') + ': every one of its ' + B.furn.length + ' pieces stands on a slab of its plan and names a room', !bad.length, bad.slice(0, 5).join('; '));
}
/* the negative: a piece lifted 1 m off its deck (the tether decks' pieces at 300 m with no deck there), and one with no room */
{
  const A = S4.arcology, f0 = A.furn[0];
  const lifted = Object.assign({}, A, { furn: [Object.assign({}, f0, { y: f0.y + 1 })] });
  const fine = Object.assign({}, A, { furn: [f0] });
  T.neg('a piece 1 m over its slab is caught', B => offSlab(B).length === 0, lifted, fine);
  T.neg('a piece naming no room is caught', B => offSlab(B).length === 0,
    Object.assign({}, A, { furn: [Object.assign({}, f0, { room: '' })] }), fine);
}
T.done();
