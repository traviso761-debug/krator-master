/* ==================== core/camp 53 (opt-in): the Fellgang raider bands, one to a pueblo (plain data, [G data]) ==================== */
/* kits/tungang/PLAN-FELLBANDS.md (the owner, 2026-12-14: "each pueblo is its own band"; the defaults agreed the same day);
   core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md BF-08. OPT-IN: sits in core/camp/fellgang/ beside 52-camp-fellgang.js, so no page
   changes bytes unless its build lists this file after 10-camp-cultures.js, 50-camp-outlaw.js, 52-camp-outlaw-hq.js and
   fellgang/52-camp-fellgang.js (the fellgang-band row each band's sub-camp row is derived from).

   A band is a pueblo's war society (the hands raised at a Boast), not the whole pueblo. It lives at home; its loot, its ransom
   captives and its fence are kept at its FELL-FIRE, the old picket brazier grown into a fastness on the fells, which is what
   KCAMP.outlawHQ builds. Its life is told in strike words (STAGES): lit, out, all out, settled, put out.

     KCAMP.FELLBANDS                 {id: record}: the written bands (Wildcat's Pack, the Hornbairns, the Crag Drove)
     KCAMP.fellBand(rec, o)          -> {band (the record with its drawn fields), hq (KCAMP.outlawHQ's record), row (the sub-camp
                                        KCAMP.CULTURES row id), faults, error?}; rec a record or a FELLBANDS id; o {world, stage
                                        (a band word), site (overrides the record's local site), census}
     KCAMP.fellBand.draw(rec, world) the record with its drawn fields filled (warShare, temper, refugees, the common rules,
                                     lieutenants when none are written): every draw KRAND.hash of KCAMP.seedOf(world, 'band:' + id)
     KCAMP.fellBand.census(band)     the fell-fire's census: the pueblo's people x warShare, held to 60-150
     KCAMP.fellBand.validate(band)   [fault...]: a signature rule, no house both mara and ffiwd, no mara house in the targets,
                                     a token, a fell-fire site, sub-camp legs each with a road
     KCAMP.fellBand.row(band)        the band's sub-camp KCAMP.CULTURES row (registered at load for every written band)
     KCAMP.fellBand.subCamp(rec, subId, o) -> KCAMP.outlawCamp's record for one sub-camp leg (culture the band's row, id
                                     '<band>:<sub>'), o as outlawCamp's (road, ground, box...); the token's post moved off the ring
                                     to the road, roadGap (6 m) short of its nearest point, facing it; subCamp.peace (the leg sells
                                     tokens only) and subCamp.season copied from the record
     KCAMP.fellBand.STAGES, CODE_POOL, TEMPERS, FILLS, KIT
   Numbers marked (guess) are first guesses. Names, people and rules are the owner's defaults of 2026-12-14 (proposed lore). */
(function () {
  'use strict';
  if (typeof KCAMP === 'undefined' || !KCAMP.CULTURES) throw new Error('core/camp/fellgang/53: load core/camp 10 first');
  if (typeof KCAMP.outlawHQ !== 'function') throw new Error('core/camp/fellgang/53: load core/camp/52-camp-outlaw-hq.js first');
  if (!KCAMP.CULTURES['fellgang-band']) throw new Error('core/camp/fellgang/53: load core/camp/fellgang/52-camp-fellgang.js first');

  /* the band's words for the contract's stages */
  var STAGES = {lit: 'foothold', out: 'established', 'all out': 'surge', settled: 'bought-back', 'put out': 'shattered'};
  /* the common rules every band's rulebook draws from; a band keeps 2 or 3 besides its signature rule. Heroic rules weigh
     more where the Kimr share is high, union rules where it is low */
  var CODE_POOL = [
    {id: 'no-skabs', say: 'no skabs', kind: 'union'},
    {id: 'share-by-hands', say: 'the spoils are shared by show of hands', kind: 'union'},
    {id: 'every-boast', say: 'every Boast goes in the Deeds', kind: 'union'},
    {id: 'token-honoured', say: 'the token is honoured', kind: 'union'},
    {id: 'nobody-uncounted', say: 'no hand goes out uncounted', kind: 'union'},
    {id: 'single-combat', say: 'what a meeting cannot settle, single combat does', kind: 'hero'},
    {id: 'horn-earned', say: 'the horn helmet is earned, never given', kind: 'hero'},
    {id: 'dead-to-hall', say: 'a dead hand is carried home', kind: 'hero'},
    {id: 'boast-alone', say: 'a hero no hands follow goes alone', kind: 'hero'}
  ];
  var TEMPERS = ['rowdy', 'grim', 'proud', 'canny'];
  /* ransom over the goods' value, by temper (guess): the rowdy drink with their prisoners, the canny haggle */
  var RANSOM = {rowdy: 1.0, grim: 1.4, proud: 1.2, canny: 1.6};

  /* the fell-fire's pieces (kits/tungang/opt/51r-fg-ff-pieces.js and the Fellgang set): the contract's required slots */
  var FILLS = {
    boss: {fill: 'piece', key: 'fg-mod-hero'},
    vault: {fill: 'piece', key: 'fg-ff-cellar'},
    store: {fill: 'piece', key: 'fg-ff-sledges'},
    cages: {fill: 'piece', key: 'fg-ff-pen'},
    fence: {fill: 'piece', key: 'fg-booth'},
    forge: {fill: 'piece', key: 'fg-smithy'},
    beds: {fill: 'piece', key: 'fg-hut'},
    mounts: {fill: 'piece', key: 'fg-pens'},
    lookouts: {fill: 'piece', key: 'fg-ff-cairnpost'},
    gate: {fill: 'piece', key: 'fg-ff-gate'},
    tribute: {fill: 'piece', key: 'fg-ff-featherpost'}
  };
  /* the kit's own slots: the fire (never let go out: fire, but a picket's fire burns among the beds, so its gap is small), the
     Boast's round room, the wrestling ring, the Deeds, the trophy poles */
  var KIT = [
    {kind: 'fgb_fire', need: {area: 120}, fill: {fill: 'piece', key: 'fg-ff-fire'}},
    {kind: 'fgb_boast', need: {area: 90}, fill: {fill: 'piece', key: 'fg-wc-round-room'}},
    {kind: 'fgb_ring', need: {area: 60}, fill: {fill: 'piece', key: 'fg-ff-ring'}},
    {kind: 'fgb_deeds', need: {area: 20}, fill: {fill: 'piece', key: 'fg-ff-deeds'}},
    {kind: 'fgb_trophies', need: {area: 16}, fill: {fill: 'piece', key: 'fg-ff-trophies'}}
  ];
  /* what the fell-fire's store holds, drawn as the sledge park's containers (guess): water as ice blocks (a 40 kg block, 0.044
     m3), grain and salt in sacks, the taken ice in its own blocks */
  var CONTAINERS = [
    {good: 'water', cap_kg: 40, cap_m3: 0.044, n: 600},
    {good: 'grain', cap_kg: 50, cap_m3: 0.07, n: 30},
    {good: 'salt', cap_kg: 50, cap_m3: 0.045, n: 20},
    {good: 'ice', cap_kg: 40, cap_m3: 0.044, n: 120}
  ];

  /* ---- the written bands. px on scale model 5.1 (probed 2026-12-14: tools/scale-model smodel.page.heights) */
  var FELLBANDS = {
    'fb-wildcat': {
      id: 'fb-wildcat', faction: 'BF-08', name: 'Wildcat\'s Pack', pueblo: {name: 'Wildcat', px: [427, 1453], m: 3427, pop: 1145},
      title: 't\'Wildcat',
      bigun: {name: 'Black Annis Twa-Horn', blood: 'half Kimr', deeds: [41, 38], note: 'the first war-queen at Wildcat in three generations; wears her own horn helmet and one taken in single combat from a hero of the Pack\'s enemy house'},
      lieutenants: [
        {name: 'Old Jud Inkfinger', role: 'bookman', note: 'keeps the Deeds; half blind; reads the code aloud at the fire'},
        {name: 'Big Dai Nogo', role: 'gate-breaker', giant: true, note: 'a Dalab giant who ran from Nulab\'s genepriests: nobody gets past him'},
        {name: 'Mags Feathermonger', role: 'fence', note: 'married in from the Travellers; sells the Feather at Blakhed\'s Fair'},
        {name: 'Ratchet Tam', role: 'drum', note: 'beats the Boast\'s count on a drum of Ancient plate'}],
      kimr: 0.5, warShare: 0.12,
      code: {sign: {id: 'never-cut-a-gorge-rope', say: 'never cut a gorge-rope'}},
      token: {id: 'wildcats-feather', name: 'Wildcat\'s Feather', what: 'a cliff flyer\'s tail feather dyed red-ochre, notched with the year\'s tally', v: 0},
      fellfire: {name: 'the Cat\'s Bowl', px: [432, 1428], m: 4240, form: 'open', site: {form: 'open', x: 0, z: 0, wind: [0.65, 0.76]},
                 note: 'a hanging hollow; rim 4,490 m N, 4,580 m E, 5,200 m W; the ice road crosses the fell 22 km east'},
      subs: [
        {id: 'sledge-road', road: 'wr.road.ice', px: [441, 1422], season: 'winter', does: 'stops the Ice-cutters\' sledges: a Feather or a share of the ice'},
        {id: 'chimes-stair', road: 'wr.road.chimes', px: [441, 1400], season: 'all', does: 'sells Feathers at the stair head; never robs at the stair', peace: true},
        {id: 'nulab-rim', road: 'dalab.road', px: [443, 1359], season: 'summer', does: 'hits Dalab\'s supply trains on the surface'}],
      targets: [
        {id: 'wr.road.ice', kind: 'road', season: 'winter'}, {id: 'dalab.road', kind: 'road', season: 'summer'},
        {id: 'great-caravan', kind: 'caravan', season: 'summer', where: 'the road east of the Fairfell, never in Blakhed'},
        {id: 'firebliss-camps', kind: 'camp', season: 'summer'}, {id: 'fb-kraghoul', kind: 'band'}, {id: 'tawn-shwfl', kind: 'house'}],
      mara: ['tawn-leig-geid', 'fb-skalphorn'], ffiwd: ['tawn-shwfl', 'fb-kraghoul'],
      beasts: {pack: 'pack beasts', sledge: 'sledge dogs'}, riders: false
    },
    'fb-skalphorn': {
      id: 'fb-skalphorn', faction: 'BF-08b', name: 'the Hornbairns', pueblo: {name: 'Skalphorn', px: [405, 1471], m: 3520, pop: 650, pinned: false, probed: 3390},
      title: 't\'Skalphorn',
      bigun: {name: 'Hwyl Bonesinger', blood: 'Kimr', deeds: [27, 24], note: 'a singer of the Tellings; the great houses pay the band in ivory to keep their dead\'s road'},
      kimr: 0.7, warShare: 0.12,
      code: {sign: {id: 'never-rob-the-dead', say: 'never rob the dead\'s road'}},
      token: {id: 'ivory-ring', name: 'the Ivory Ring', what: 'a ring cut from mammoth ivory, worn on a thong', v: 1},
      fellfire: {name: 'the Neck', px: [391, 1472], m: 2800, form: 'canyon', site: {form: 'canyon', x: 0, z: 0, axis: [1, 0], length: 260, width: 40, wind: [-1, 0]},
                 note: 'the gorge from the Hall of Heroes up to Skalphorn\'s shelf; every funeral party passes it. Probed on scale model 5.1 (2026-12-14): the floor climbs east from 1,110 m at the Hall (376,1472) to 3,390 m under Skalphorn (403,1472), walls 4,700-6,400 m north and 3,000-3,800 m south; the fell-fire at 2,800 m'},
      subs: [
        {id: 'hall-road', road: 'kimr.hall.road', px: [384, 1472], season: 'all', does: 'keeps the dead\'s road; kills grave robbers for the great houses\' ivory'},
        {id: 'kopa-rim', road: 'wr.rim.kopa', px: [410, 1466], season: 'summer', does: 'raids the rim\'s traders and the other bands\' hunters'}],
      targets: [{id: 'wr.rim.kopa', kind: 'road', season: 'summer'}, {id: 'grave-robbers', kind: 'band'}, {id: 'firebliss-camps', kind: 'camp', season: 'summer'}],
      mara: ['tawn-leig-geid', 'fb-wildcat'], ffiwd: ['grave-robbers'],
      beasts: {pack: 'pack beasts'}, riders: false
    },
    'fb-kraghoul': {
      id: 'fb-kraghoul', faction: 'BF-08c', name: 'the Crag Drove', pueblo: {name: 'Kraghoul', px: [372, 1514], m: 2023, pop: 500},
      title: 't\'Kraghoul',
      bigun: {name: 'Ninefingers Hob', blood: 'Dalab giant', giant: true, deeds: [33, 29], note: 'the first giant bigun of any band, the Deeds\' own count'},
      kimr: 0.6, warShare: 0.14,
      code: {sign: {id: 'never-take-the-last-beast', say: 'never take the last beast'}},
      token: {id: 'horn-tip', name: 'the Notched Horn', what: 'a horn tip notched for each beast the drove may pass', v: 2},
      fellfire: {name: 'the Notch', px: [376, 1515], m: 2000, form: 'canyon', site: {form: 'canyon', x: 0, z: 0, axis: [0, 1], length: 240, width: 44, wind: [0.2, 0.98]},
                 note: 'the saddle\'s notch behind the obsidian and carapace barricade. Probed on scale model 5.1 (2026-12-14): a floor of 1,970-2,030 m from 368 to 380 px along y 1514-1520, the east wall 4,000-4,800 m from 380 px'},
      subs: [
        {id: 'herd-trail', road: 'kimr.herd.k2', px: [340, 1514], season: 'winter', does: 'lifts Kimr herds on the winter trails toward Tawn Shwfl'},
        {id: 'sunstep-drove', road: 'wr.drove.sunstep', px: [470, 1474], season: 'winter', does: 'drives the herds to the Sunstep Bench for grain and melinbru'}],
      targets: [{id: 'kimr.herd.k2', kind: 'road', season: 'winter'}, {id: 'tawn-shwfl', kind: 'house'}, {id: 'fb-wildcat', kind: 'band'}],
      mara: ['sunstep-bench'], ffiwd: ['fb-wildcat', 'tawn-shwfl'],
      beasts: {pack: 'pack beasts', driven: 'Kimr herds'}, riders: false
    }
  };

  var num = function (x, d) { return x == null ? d : x; };
  var copy = function (x) { return JSON.parse(JSON.stringify(x)); };
  var uFor = function (world, id) {
    var seed = KCAMP.seedOf(world, 'band:' + id);
    return function () { return KRAND.unit(KRAND.hash.apply(null, [seed].concat([].slice.call(arguments)))); };
  };
  var LIEUT_ROLES = ['bookman', 'drum', 'gate-breaker', 'fence'];

  var draw = function (rec, world) {
    var b = copy(typeof rec === 'string' ? FELLBANDS[rec] : rec), u = uFor(world, b.id);
    if (b.warShare == null) b.warShare = +(0.10 + 0.06 * u(1)).toFixed(3);
    if (!b.temper) b.temper = TEMPERS[Math.floor(u(2) * TEMPERS.length)];
    b.ransom = RANSOM[b.temper];
    if (!b.refugees) { var r = 0.03 + 0.06 * u(3); b.refugees = {share: +r.toFixed(3), giant: u(4) < 0.4}; }
    if (!b.code.rules) {
      /* 2 or 3 common rules, weighted to the band's blood: heroic rules by its Kimr share, union rules by the rest */
      var k = num(b.kimr, 0.5), n = u(5) < 0.5 ? 2 : 3, pool = CODE_POOL.map(function (c, i) {
        var w = c.kind === 'hero' ? k : 1 - k;
        return {c: c, s: u(10 + i) * (0.25 + w)};
      }).sort(function (a, z) { return z.s - a.s || (a.c.id < z.c.id ? -1 : 1); });
      b.code.rules = pool.slice(0, n).map(function (p) { return p.c.id; }).sort();
    }
    if (!b.lieutenants) b.lieutenants = LIEUT_ROLES.slice(0, 2 + Math.floor(u(6) * 3)).map(function (role) { return {name: null, role: role}; });
    return b;
  };

  var census = function (b) {
    var n = Math.round(num(b.pueblo && b.pueblo.pop, 0) * num(b.warShare, 0.12));
    return Math.max(60, Math.min(150, n));
  };

  var validate = function (b) {
    var f = [];
    if (!b.code || !b.code.sign || !b.code.sign.id) f.push(b.id + ' has no signature rule');
    if (!b.token || !b.token.id) f.push(b.id + ' sells no token');
    if (!b.fellfire || !b.fellfire.site || !b.fellfire.px) f.push(b.id + ' has no fell-fire site');
    (b.mara || []).forEach(function (h) { if ((b.ffiwd || []).indexOf(h) >= 0) f.push(b.id + ': ' + h + ' is both mara and ffiwd'); });
    (b.targets || []).forEach(function (t) { if ((b.mara || []).indexOf(t.id) >= 0) f.push(b.id + ' targets its mara ' + t.id); });
    (b.subs || []).forEach(function (s) { if (!s.road || !s.px) f.push(b.id + ': sub-camp ' + s.id + ' has no road leg'); });
    if (b.bigun && b.bigun.deeds && b.bigun.deeds[1] > b.bigun.deeds[0]) f.push(b.id + ': the bigun made good more Boasts than they made');
    return f;
  };

  /* the band's sub-camp row: the fellgang-band row cut to the contract's 12-30, its token's post on the road leg */
  var rowId = function (b) { return b.id; };
  var row = function (b) {
    var F = KCAMP.CULTURES['fellgang-band'], R = {};
    Object.keys(F).forEach(function (k) { R[k] = F[k]; });
    R.kind = function (k) { return k === 'fg-ff-featherpost' ? 'trade' : F.kind(k); };
    R.band = [12, 30];
    R.idle = [['raider', 0.8], ['scout', 0.2]];
    R.program = {tents: [{key: 'fg-halt-chief', n: 1}, {key: 'fg-bender', n: 3}, {key: 'fg-halt', n: 2}, {key: 'fg-store', n: 1},
                         {key: 'fg-ff-featherpost', n: 1}], pens: [{key: 'fg-pens', n: 1}]};
    R.pending = Object.assign({'fg-ff-featherpost': {w: 2.4, d: 2.4, h: 3.2, what: b.token.name + ': the post where it is sold and the toll left'}}, F.pending);
    R.token = b.token.id;
    return R;
  };

  var fellBand = function (rec, o) {
    o = o || {};
    var b = draw(rec, o.world), stage = o.stage || b.stage || 'out', cs = STAGES[stage];
    if (!cs) return {band: b, error: 'unknown band stage ' + stage, faults: ['unknown band stage ' + stage]};
    b.stage = stage;
    var faults = validate(b);
    var site = Object.assign({}, b.fellfire.site, o.site || {});
    var id = b.id + ':fire', C = {}; C[id + ':store'] = CONTAINERS;
    var hq = KCAMP.outlawHQ(Object.assign({
      id: id, world: o.world, faction: b.faction, prefix: 'fg-ff-', stage: cs,
      census: cs === 'shattered' ? 0 : (o.census == null ? census(b) : o.census),
      site: site, fills: FILLS, kit: KIT, goods: {salt: 600, ice: 2400}, density: {ice: 917}, containers: C, mountsPer: 0.3
    }, o.hq || {}));
    faults = faults.concat(hq.faults || []);
    var out = {band: b, hq: hq, row: rowId(b), faults: faults};
    if (faults.length) out.error = faults[0];
    return out;
  };

  /* one sub-camp leg on its road: the band's row through KCAMP.outlawCamp, the token's post set by the road */
  var subCamp = function (rec, subId, o) {
    var bd = typeof rec === 'string' ? FELLBANDS[rec] : rec;
    if (!bd) return {error: 'no band ' + rec};
    var s = (bd.subs || []).filter(function (q) { return q.id === subId; })[0];
    if (!s) return {error: bd.id + ': no sub-camp ' + subId};
    var C = KCAMP.outlawCamp(Object.assign({}, o, {id: bd.id + ':' + s.id, culture: rowId(bd)}));
    C.sub = {id: s.id, road: s.road, season: s.season, peace: !!s.peace, does: s.does, token: bd.token.id};
    if (C.error || !C.camp) return C;
    var gap = o.roadGap == null ? 6 : o.roadGap, post = C.camp.records.filter(function (r) { return r.key === 'fg-ff-featherpost'; })[0];
    if (post && o.road && o.road.length > 1) {
      var best = null;
      for (var i = 0; i + 1 < o.road.length; i++) {
        var A = o.road[i], B = o.road[i + 1], ux = B[0] - A[0], uz = B[1] - A[1], L2 = Math.max(1e-9, ux * ux + uz * uz);
        var t = Math.max(0, Math.min(1, ((C.site.x - A[0]) * ux + (C.site.z - A[1]) * uz) / L2)), px = A[0] + ux * t, pz = A[1] + uz * t;
        var d = Math.hypot(px - C.site.x, pz - C.site.z);
        if (!best || d < best.d) best = {x: px, z: pz, d: d};
      }
      var dd = Math.max(1e-9, best.d), nx = (C.site.x - best.x) / dd, nz = (C.site.z - best.z) / dd;
      post.x = best.x + nx * gap; post.z = best.z + nz * gap; post.ry = Math.atan2(-nx, -nz); post.byRoad = true;
    }
    return C;
  };

  fellBand.draw = draw;
  fellBand.subCamp = subCamp;
  fellBand.census = census;
  fellBand.validate = validate;
  fellBand.row = row;
  fellBand.STAGES = STAGES;
  fellBand.CODE_POOL = CODE_POOL;
  fellBand.TEMPERS = TEMPERS;
  fellBand.FILLS = FILLS;
  fellBand.KIT = KIT;
  fellBand.CONTAINERS = CONTAINERS;
  KCAMP.FELLBANDS = FELLBANDS;
  KCAMP.fellBand = fellBand;
  Object.keys(FELLBANDS).sort().forEach(function (id) { KCAMP.CULTURES[rowId(FELLBANDS[id])] = row(FELLBANDS[id]); });
})();
