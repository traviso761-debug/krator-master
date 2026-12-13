/* ==================== core/hamlet ext 28: the Archmen's rows (plain data, [G data]; opt-in) ==================== */
/* The Archmen (Ba-Aatzi) of the Arch peninsula's inland rainforest, river and lake country (kits/archmen/PLAN.md, step A4; the
   owner, 2026-12-13): several villages and one small town, each under 500 people, on one of three grounds, each ground its own
   row so its houses' boxes fit it:
     archmen_strand    river mouths and lake shores: cone houses (kits/archmen am-strand-*)
     archmen_laterite  the red plateau: compounds, tower houses, shell domes; the only ground whose villages keep herds
     archmen_lake      the rift lakes: na houses on platforms round a patio
   and each a `_seat` twin, the chief's village (the small town): the great house and its avenue as its civic building, the
   stepped platform shrine as its religious one. Keys are `am_<ground>_<standing>` for the houses (the kit's defs
   am-<ground>-<standing>, their lots the defs' w and d) and `amf_<piece>` for the shared buildings (AMFIX, the defs
   amf-<piece>). The biome pages do not carry the kit (the owner), so every key is a declared box (`pending`) and a page draws
   stand-ins; a page that reads the kit answers dims(key).

   KHAMLET.archmen(village, spec) -> the village, each house record given `archmen`: {standing, ground, seed, work, state},
   the options AMMOD.house takes (88p) to draw the same house on every build (the seed a KRAND hash of the world and the
   record's id, never a count of draws); each shared building {piece}; and the village its `palisade`: about one village in
   four (the owner, 2026-12-13) keeps a ring of split poles round its houses, {x, z, r, gate} with the gate turned toward the
   village's link, else null. Opt-in: the pages that pool core/hamlet's own fragments do not change. Listed after
   20-hamlet-cultures.js. node core/hamlet/ext/test-hamlet-archmen.js */
(function () {
  'use strict';
  /* the kit's lots (kits/archmen/src/88r-am-mod-houses.js amMakeDef, 88q AMFIX.PIECES) */
  var LOT = {
    strand: {commoner: [15.5, 16.5, 11.5], lineage: [16.5, 17.5, 12.5], chief: [18.5, 19.5, 14.5]},
    laterite: {commoner: [23.5, 24.5, 9.5], lineage: [24.5, 25.5, 11.5], chief: [25.5, 26.5, 11.5]},
    lake: {commoner: [17.0, 20.5, 10.0], lineage: [21.0, 23.5, 11.0], chief: [26.0, 25.5, 11.0]}
  };
  var FIX = {
    amf_great_house: [17, 40, 19, 'the chief\'s great house and its avenue of column pines'],
    amf_council_shade: [12, 9.5, 6.5, 'the council shade'],
    amf_granaries: [12.5, 12.5, 4.6, 'the granary group on stone stilts'],
    amf_platform_shrine: [12, 15, 9.5, 'the stepped platform shrine'],
    amf_flame_shrine: [9, 9, 4.6, 'the flame shrine at a hydrogen seep'],
    amf_canoe_shed: [14, 8, 6, 'the canoe shed'],
    amf_greenstone: [11, 10.5, 8.5, 'the greenstone workshop'],
    amf_refuge_mound: [22, 25, 10, 'the refuge mound']
  };
  var WHAT = {strand: 'a cone house', laterite: 'a compound, tower house or shell dome', lake: 'a platform house of na'};
  function row(ground, seat) {
    var k = function (s) { return 'am_' + ground + '_' + s; }, pending = {}, s;
    for (s in LOT[ground]) pending[k(s)] = {w: LOT[ground][s][0], d: LOT[ground][s][1], h: LOT[ground][s][2],
      what: WHAT[ground] + ' (' + s + '; kits/archmen am-' + ground + '-' + s + ')'};
    for (s in FIX) pending[s] = {w: FIX[s][0], d: FIX[s][1], h: FIX[s][2], what: FIX[s][3] + ' (kits/archmen ' + s.replace(/_/g, '-') + ')'};
    var wet = ground !== 'laterite';
    var R = {
      kit: 'archmen', household: 7, workShare: 0.55, slopeMax: ground === 'lake' ? 0.2 : 0.28,
      religious: seat || ground === 'lake' ? 'amf_platform_shrine' : 'amf_flame_shrine',
      civic: seat ? 'amf_great_house' : 'amf_council_shade',
      general: 'amf_greenstone', food: 'amf_granaries', warehouse: wet ? 'amf_canoe_shed' : 'amf_granaries',
      services: {religious: 3, civic: seat ? 2 : 4, general: 5, food: 4, warehouse: 4},
      houses: {
        poor: [[k('commoner'), 1, 1]],
        middling: [[k('lineage'), 1, 1]],
        head: [[k('chief'), 1, 1]],
        middlingShare: seat ? 0.35 : 0.25
      },
      works: {
        /* the gardens (yams, taro, bananas): the commoners' households and the granaries */
        farming: [{key: k('commoner'), jobs: 4, share: 0.7}, {key: 'amf_granaries', jobs: 6, share: 0.3}]
      },
      focusJobs: {farming: 80},
      reach: {farming: 500},
      pending: pending,
      archmen: {ground: ground, seat: !!seat}
    };
    if (wet) {
      R.works.fishing = [{key: 'amf_canoe_shed', jobs: 8, share: 0.5}, {key: k('commoner'), jobs: 3, share: 0.5}];
      R.focusJobs.fishing = 40; R.reach.fishing = 350;
    } else {
      /* herds only where the land bears them (the owner): the plateau's lineages keep the kraals */
      R.works.ranch = [{key: k('lineage'), jobs: 5, share: 0.8}, {key: k('commoner'), jobs: 3, share: 0.2}];
      R.focusJobs.ranch = 30; R.reach.ranch = 900;
    }
    /* the chief's village is the small town: two and a half times the village's gardens, fishers and herds, still under 500
       (the plateau's compounds and the lakes' platforms take wider lots, so their towns are about twice the size: the lanes hold no more) */
    if (seat) for (var f in R.focusJobs) R.focusJobs[f] = Math.round(R.focusJobs[f] * ({strand: 2.5, lake: 2.0, laterite: 1.8})[ground]);
    return R;
  }
  ['strand', 'laterite', 'lake'].forEach(function (g) {
    KHAMLET.CULTURES['archmen_' + g] = row(g, false);
    KHAMLET.CULTURES['archmen_' + g + '_seat'] = row(g, true);
  });

  var WORK = {farming: 'gardener', fishing: 'fisher', ranch: 'herder'};
  var PIECE = {amf_great_house: 'greatHouse', amf_council_shade: 'councilShade', amf_granaries: 'granaries', amf_platform_shrine: 'platformShrine',
    amf_flame_shrine: 'flameShrine', amf_canoe_shed: 'canoeShed', amf_greenstone: 'greenstone', amf_refuge_mound: 'refugeMound'};
  var PALISADE_SHARE = 0.25;
  function hashId(world, id, salt) {
    var s = String(id), h = KRAND.hash(world, salt, s.length);
    for (var i = 0; i < s.length; i += 4) h = KRAND.hash(h, s.charCodeAt(i), s.charCodeAt(i + 1) || 0, s.charCodeAt(i + 2) || 0, s.charCodeAt(i + 3) || 0);
    return h >>> 0;
  }
  /* does this village keep a palisade? keyed by the world and the village's id alone */
  function hasPalisade(world, id) { return KRAND.unit(hashId(world >>> 0, id, 0x9a1)) < PALISADE_SHARE; }
  /* the ring round the village's own records (the out-works at the resource stay outside it), its gate toward the link */
  function ring(village, spec) {
    var c = village.site || spec.site || {x: 0, z: 0}, r = 0, n = 0;
    village.records.forEach(function (q) {
      if (!q || q.role === 'works' || q.x == null) return;
      var d = Math.sqrt((q.x - c.x) * (q.x - c.x) + (q.z - c.z) * (q.z - c.z)) + Math.sqrt(q.w * q.w + q.d * q.d) / 2;
      if (d < 260) { r = Math.max(r, d); n++; }
    });
    if (!n) return null;
    var L = spec.link || {x: c.x, z: c.z + 1};
    return {x: c.x, z: c.z, r: Math.round((r + 4) * 10) / 10, gate: Math.atan2(L.x - c.x, L.z - c.z)};
  }
  KHAMLET.archmen = function (village, spec) {
    if (!village || !village.records) return village;
    var R = KHAMLET.CULTURES[spec.culture];
    if (!R || !R.archmen) return village;
    var world = (spec.world == null ? 0 : spec.world) >>> 0, ground = R.archmen.ground;
    var work = WORK[spec.focus] || 'gardener', state = spec.state == null ? 'thriving' : spec.state;
    village.records.forEach(function (q) {
      if (!q || !q.key) return;
      if (PIECE[q.key]) { q.archmen = {piece: PIECE[q.key]}; return; }
      var m = /^am_(strand|laterite|lake)_(commoner|lineage|chief)$/.exec(q.key);
      if (!m) return;
      q.archmen = {standing: m[2], ground: m[1], seed: hashId(world, q.id, 1), work: work, state: state};
    });
    village.palisade = hasPalisade(world, village.id == null ? spec.id : village.id) ? ring(village, spec) : null;
    return village;
  };
  KHAMLET.archmen.LOT = LOT;
  KHAMLET.archmen.FIX = FIX;
  KHAMLET.archmen.PIECE = PIECE;
  KHAMLET.archmen.PALISADE_SHARE = PALISADE_SHARE;
  KHAMLET.archmen.hasPalisade = hasPalisade;
  KHAMLET.archmen.defKey = function (key) { return key.replace(/_/g, '-'); };
})();
