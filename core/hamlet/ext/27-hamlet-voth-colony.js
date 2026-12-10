/* ==================== core/hamlet ext 26: the Throne colonies' row (plain data, [G data]; opt-in) ==================== */
/* The Voth colonies on the Throne (settlements/voth/catalog/PLAN-COLONY.md, step VC4; the owner, 2026-12-10): plantations, clearing
   claims, stilt and stone-and-timber houses, labour lines, blockhouses and the four civic buildings, drawn from VCMOD records
   (settlements/voth/catalog/mod/voth-colony-mod-record.js). A key is `vc_<what>`; KHAMLET.vothColony.optsOf(key) says the record's
   wealth and options, and .house(key, rec, o) makes the house for a placed record: its seed a hash of (world, record id), never a
   count of draws, so a lot draws the same house build after build. The caller's options (zone, ground, blend, state, crop, labour)
   go on top: the frontier station or Zey'danin lays out its plantations by zone. Every key is a declared box (the lot the record
   fills, yard and annexes included), so a page without the Voth catalog places footprints and draws stand-ins; a page with VCMOD
   answers dims(key) from the record. Opt-in: the pages that pool core/hamlet's own fragments do not change. Listed after
   20-hamlet-cultures.js. node core/hamlet/ext/test-hamlet-voth-colony.js */
KHAMLET.CULTURES.voth_colony = {
  kit: 'voth-colony', household: 6, workShare: 0.55, slopeMax: 0.25,
  religious: 'vc_chapel', civic: 'vc_garrison', general: 'vc_middle_trader', food: 'vc_waystation', warehouse: 'vc_resinHouse',
  services: {religious: 2, civic: 3, general: 3, food: 4, warehouse: 3},
  houses: {
    poor: [['vc_poor_colonist', 1, 3], ['vc_poor_fisher', 1, 1], ['vc_poor_convert', 1, 2]],
    middling: [['vc_middle_colonist', 1, 3], ['vc_middle_trader', 1, 1]],
    head: [['vc_rich_planter', 1, 1]],
    middlingShare: 0.3
  },
  works: {
    /* a plantation: the labour lines and the planter's own works (its resin shed, drying floor or boiling house is an annex of the house) */
    farming: [{key: 'vc_lines', jobs: 12, share: 0.7}, {key: 'vc_rich_planter', jobs: 6, share: 0.2}, {key: 'vc_blockhouse', jobs: 4, share: 0.1}],
    fishing: [{key: 'vc_poor_fisher', jobs: 4, share: 1}]
  },
  focusJobs: {farming: 80, fishing: 30},
  reach: {farming: 500, fishing: 350},
  pending: {
    'vc_poor_colonist': {w: 27, d: 19, h: 9, what: 'a colonist\'s clearing claim or stilt house (VCMOD poor)'},
    'vc_poor_fisher': {w: 27, d: 19, h: 9, what: 'a fisher\'s stilt house with its boat shed (VCMOD poor)'},
    'vc_poor_convert': {w: 27, d: 19, h: 9, what: 'a convert household\'s stilt house, Sun niche and ancestor post (VCMOD poor)'},
    'vc_lines': {w: 38, d: 19, h: 9, what: 'labour lines, 4 to 8 bays under one roof (VCMOD poor, labourer)'},
    'vc_middle_colonist': {w: 35, d: 24, h: 12, what: 'a stone-and-timber house, the horned saddle (VCMOD middle)'},
    'vc_middle_trader': {w: 35, d: 24, h: 12, what: 'a trader\'s house and shop (VCMOD middle)'},
    'vc_rich_planter': {w: 40, d: 32, h: 12, what: 'a planter\'s house over its groves, the crop\'s works and the servants\' range (VCMOD rich)'},
    'vc_blockhouse': {w: 35, d: 24, h: 17, what: 'a blockhouse at the forest edge (VCMOD middle, overseer)'},
    'vc_chapel': {w: 40, d: 32, h: 11, what: 'the Sun chapel (VCMOD civic)'},
    'vc_garrison': {w: 46, d: 40, h: 15, what: 'the garrison post in its stockade (VCMOD civic)'},
    'vc_resinHouse': {w: 40, d: 32, h: 10, what: 'the resin house where the crown weighs the Ranj (VCMOD civic)'},
    'vc_waystation': {w: 40, d: 32, h: 11, what: 'the waystation on the cart road (VCMOD civic)'}
  }
};
KHAMLET.vothColony = (function () {
  'use strict';
  var KEYS = {
    vc_poor_colonist: ['poor', {occupant: 'colonist'}], vc_poor_fisher: ['poor', {occupant: 'fisher'}], vc_poor_convert: ['poor', {occupant: 'convert'}],
    vc_lines: ['poor', {occupant: 'labourer'}], vc_middle_colonist: ['middle', {occupant: 'colonist'}], vc_middle_trader: ['middle', {occupant: 'trader'}],
    vc_rich_planter: ['rich', {occupant: 'planter'}], vc_blockhouse: ['middle', {occupant: 'overseer'}],
    vc_chapel: ['rich', {civic: 'chapel'}], vc_garrison: ['rich', {civic: 'garrison'}], vc_resinHouse: ['rich', {civic: 'resinHouse'}],
    vc_waystation: ['rich', {civic: 'waystation'}]
  };
  var PASS = ['zone', 'ground', 'blend', 'state', 'crop', 'labour', 'bays', 'harbour'];
  /* the record's wealth and options for a key, the caller's options on top (only the ones the record reads) */
  function optsOf(key, o) {
    var e = KEYS[key];
    if (!e) return null;
    var out = {wealth: e[0]}, k;
    for (k in e[1]) out[k] = e[1][k];
    if (o) for (var i = 0; i < PASS.length; i++) if (o[PASS[i]] != null) out[PASS[i]] = o[PASS[i]];
    return out;
  }
  /* the seed of a placed record: a hash of (world, the record's id, a salt), so a lot keeps its house whatever else the village draws */
  function seedOf(world, id) {
    var R = globalThis.KRAND, h = 2166136261 >>> 0, s = String(id);
    for (var i = 0; i < s.length; i++) h = Math.imul(h ^ s.charCodeAt(i), 16777619) >>> 0;
    return R && R.hash ? R.hash(world | 0, h, 0x7c0) >>> 0 : (h ^ ((world | 0) * 2654435761)) >>> 0;
  }
  /* VCMOD is a top-level const on the page (a global binding, not a property of globalThis), or a property where a bundle sets one */
  function vcmod() { return typeof VCMOD !== 'undefined' ? VCMOD : globalThis.VCMOD; }
  /* the house for a placed record (rec: {id, key}; o: the village's options and its world). Needs VCMOD on the page; null without */
  function house(rec, o) {
    var V = vcmod(), op = optsOf(rec.key, o);
    if (!V || !op) return null;
    var w = op.wealth, q = {id: rec.id, wealth: w, seed: seedOf(o && o.world, rec.id)};
    for (var k in op) if (k !== 'wealth') q[k] = op[k];
    return V.house(q);
  }
  /* a host with VCMOD answers dims(key) from the record: the lot it fills */
  function dims(key) {
    var V = vcmod(), op = optsOf(key);
    if (!V || !op) return null;
    var p = KHAMLET.CULTURES.voth_colony.pending[key];
    return p ? {w: p.w, d: p.d, h: p.h} : null;
  }
  return {KEYS: KEYS, optsOf: optsOf, seedOf: seedOf, house: house, dims: dims};
})();
