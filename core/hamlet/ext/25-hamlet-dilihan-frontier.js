/* ==================== core/hamlet ext 25: the Dilihan frontier row (plain data, [G data]; opt-in) ==================== */
/* The north basin's frontier villages round Jimjam: the dam beds, their strandlines and lakes, the steppe and the benches
   (kits/dilihan/PLAN-FRONTIER.md, step D4). Keys are the Dilihan frontier's defs: dil_fr_poor, dil_fr_middle, dil_fr_rich
   (the homesteads, each a DLFMOD house: kits/dilihan/extra/88s) and dil_fr_civic (the fire house, the muster hall, the
   granary yard, the hulk hall: DLFMOD.civic). A box is the def's footprint, the largest lot its wealth draws.
   Foci: the shared farming, ranch and fishing, and the row's own `breaking` (boat-breakers on a strandline, cutting up the
   stranded hulks) and `brick` (brick-burners where clay and dung fuel meet).
   KHAMLET.DLF.dims(key)             the boxes, for a host to pass as spec.dims (then nothing is pending)
   KHAMLET.DLF.house(rec, spec)      the DLFMOD options a placed record draws: {wealth | civic, seed, occupant, site, nearBed}.
                                     The seed is a hash of the world, the village and the record's index, so a lot draws the
                                     same house build after build; the occupant and the site follow the focus (and the head of
                                     a village is a veteran's family one time in three).
   KHAMLET.DLF.pick(DLFMOD, rec, spec)  the house itself: the first seed from house()'s whose lot fits the record's box.
   Opt-in (an ext/ fragment): the pages that pool core/hamlet's own fragments do not change. Listed after 20-hamlet-cultures.js.
   node core/hamlet/ext/test-hamlet-dilihan-frontier.js */
KHAMLET.CULTURES.dilihan_frontier = {
  kit: 'dilihan', household: 6, workShare: 0.45, slopeMax: 0.15,
  religious: 'dil_fr_civic', civic: 'dil_fr_civic', general: 'dil_fr_civic', food: 'dil_fr_civic', warehouse: 'dil_fr_civic',
  services: {religious: 2, civic: 3, general: 3, food: 4, warehouse: 3},
  houses: {
    poor: [['dil_fr_poor', 1, 1]],
    middling: [['dil_fr_middle', 1, 1]],
    head: [['dil_fr_rich', 1, 1]],
    middlingShare: 0.3
  },
  works: {
    farming: [{key: 'dil_fr_middle', jobs: 8, share: 0.7}, {key: 'dil_fr_civic', jobs: 6, share: 0.3}],
    ranch: [{key: 'dil_fr_poor', jobs: 6, share: 1}],
    fishing: [{key: 'dil_fr_poor', jobs: 5, share: 1}],
    breaking: [{key: 'dil_fr_poor', jobs: 8, share: 0.75}, {key: 'dil_fr_civic', jobs: 12, share: 0.25}],
    brick: [{key: 'dil_fr_poor', jobs: 6, share: 1}]
  },
  focusJobs: {farming: 90, ranch: 40, fishing: 50, breaking: 80, brick: 48},
  reach: {farming: 450, ranch: 520, fishing: 300, breaking: 600, brick: 300},
  pending: {
    dil_fr_poor: {w: 27, d: 12, h: 6}, dil_fr_middle: {w: 32, d: 14, h: 9}, dil_fr_rich: {w: 32, d: 16, h: 11}, dil_fr_civic: {w: 24, d: 13, h: 11}
  }
};
KHAMLET.DLF = (function () {
  var row = KHAMLET.CULTURES.dilihan_frontier;
  var OCC = {farming: 'farmer', ranch: 'herder', fishing: 'fisher', breaking: 'breaker', brick: 'burner'};
  var SITE = {farming: 'bed', ranch: 'steppe', fishing: 'lake', breaking: 'strand', brick: 'bed'};
  /* a service's civic building: the fire house for the shrine, the muster hall for the watch, the hulk hall for the market
     (the granary yard where the village has no hulk: off the bed), the granary yard for the stores */
  var CIVIC = {religious: 'fireHouse', civic: 'musterHall', general: 'hulkHall', food: 'fireHouse', warehouse: 'granaryYard'};
  var WEALTH = {dil_fr_poor: 'poor', dil_fr_middle: 'middle', dil_fr_rich: 'rich'};
  function idx(rec) { var a = String(rec.id).split(':'); var n = +a[a.length - 1]; return n === n ? n : 0; }
  function strHash(s) { var h = 2166136261; s = String(s); for (var i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 16777619) >>> 0; } return h >>> 0; }
  function dims(key) { var b = row.pending[key]; return b ? {w: b.w, d: b.d, h: b.h} : null; }
  function house(rec, spec) {
    var seed = KRAND.hash(spec.world == null ? 0 : spec.world, strHash(spec.id), idx(rec), 2505);
    var focus = spec.focus, site = SITE[focus] || 'bed';
    if (rec.key === 'dil_fr_civic') {
      var kind = CIVIC[rec.role] || (focus === 'breaking' ? 'hulkHall' : 'granaryYard');
      if (kind === 'hulkHall' && site !== 'strand' && site !== 'bed') kind = 'granaryYard';
      return {civic: kind, seed: seed};
    }
    var occ = OCC[focus] || 'farmer';
    if (rec.head && KRAND.unit(KRAND.hash(seed, 31)) < 1 / 3) occ = 'veteran';
    return {wealth: WEALTH[rec.key] || 'poor', seed: seed, occupant: occ, site: site, nearBed: site !== 'steppe'};
  }
  /* the house a record draws: the first of the record's seeds whose lot fits its box (a lot never grows past its box) */
  function pick(D, rec, spec) {
    var o = house(rec, spec);
    if (o.civic) return D.civic(o.civic, o.seed);
    for (var k = 0; k < 64; k++) {
      var s = k ? KRAND.hash(o.seed, k) : o.seed;
      var H = D.house({wealth: o.wealth, seed: s, occupant: o.occupant, site: o.site, nearBed: o.nearBed});
      if (H.lot.w <= rec.w + 1e-6 && H.lot.d <= rec.d + 1e-6) return H;
    }
    throw new Error('KHAMLET.DLF.pick: no ' + o.wealth + ' house fits ' + rec.w + ' x ' + rec.d + ' for ' + rec.id);
  }
  return {dims: dims, house: house, pick: pick, OCC: OCC, SITE: SITE, CIVIC: CIVIC};
})();
