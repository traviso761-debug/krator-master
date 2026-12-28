/* ==================== core/camp 59b (opt-in): BF-17 the Halved, their HQ in Monomer's tunnel gallery (plain data, [G data]) ==================== */
/* core/camp/outlaws/PLAN-DAM-BASIN-EXILES.md section 3 (X0); core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md BF-17; kits/yonni/PLAN.md 1.
   OPT-IN: it sits in core/camp/outlaws/ so no page changes bytes unless its build lists this file after 10-camp-cultures.js,
   20-camp-census.js, 30-camp-pitch.js, 50-camp-outlaw.js and 52-camp-outlaw-hq.js. The Halved (Khālvtæ): Yonni Spear-Queens
   whose twin died or who broke the Dyad, refused the smudge-myrtle and driven from the Shroudhills by the Shroud-Ants, sent
   down the old tunnel from Dimer to Monomer with one spear. Their boss is Ashkara, the One-Queen (Vōn-Kandē). They swear
   halved women into chosen-sister pairs (Kōsn-Sisītæ) and make black powder from the dam bed's nitre. Registers at load:
     KCAMP.CULTURES.halved_flats      a nitre camp of 12 to 30 on the west arm's strandlines: a pair-captain's shade drum,
                                      paired sleeping shelters, the scraping beds and a leaching vat under a shade, a pack
                                      line. The keys are the kit's (kits/yonni/extra, khv_), boxed here at the kit's sizes
     KCAMP.halved.GALLERY             the HQ's shell as plain data: Monomer's lowest gallery where the tunnel from Dimer comes
                                      out, its chambers (each a bay, at its place: x along the gallery from the rim gate, z
                                      across it), what each holds
     KCAMP.halved.bays(rec)           the chambers as o.shell bays for KCAMP.outlawHQ, each allotted what its slots need
     KCAMP.halved.hq(o)               KCAMP.outlawHQ with the band's programme: faction BF-17, prefix khv_, shell form, the
                                      band's stages (end states 'anointed', the myrtle sent and the band gone home, and
                                      'queened', Ashkara crowned alone at Monomer), an even census (the band counts in pairs),
                                      the nitre works and the powder magazine as hazard kit slots outside the gallery, the
                                      pairing ring and the barred tunnel mouth inside it, every good in its drawn containers
     KCAMP.halved.pairs(rec) -> {fighters, pairs, women, men, unpaired, queen}: the band's lances. Every fighter is in a pair
                                      but the One-Queen (a throne held by one) and an odd newcomer still to be chosen
     KCAMP.halved.works(rec, days?) -> {workers, nitre, powder, sulfur, charcoal} kg a day (and over days): the nitre works'
                                      output and what it burns (powder 75 nitre : 15 charcoal : 10 sulfur)
     KCAMP.halved.sub(o)              a nitre camp pitched on flat ground (a kit's sheet)
     KCAMP.halved.FILLS, KIT, STAGES, GOODS, DENSITY, CONTAINERS, SITE, TUNE
   Numbers marked (guess) are first guesses, to be measured when the HQ is drawn on its ground. */
(function () {
  'use strict';
  if (typeof KCAMP === 'undefined' || !KCAMP.CULTURES || !KCAMP.outlawHQ || typeof KCAMP.pitch !== 'function') {
    throw new Error('core/camp/outlaws/59b: load core/camp 10, 20, 30, 50-camp-outlaw and 52 first');
  }

  KCAMP.CULTURES.halved_flats = {
    kind: function (k) {
      if (k === 'khv_captain_drum') return 'chief';
      if (k === 'khv_pair_shelter') return 'sleep';
      if (k === 'khv_scrape_bed') return 'trade';           /* the scraping beds and the leaching vat: the camp's work */
      if (k === 'khv_pack_line') return 'pen';
      return null;
    },
    households: {'khv_captain_drum': 1},
    household: [2, 2], chiefHousehold: [2, 2], sleepers: [2, 4],
    work: {'khv_scrape_bed': {role: 'nitre-scraper', n: 4}, 'khv_pack_line': {role: 'drover', n: 1}},
    elderShare: 0, mountsPer: 0.15, wind: [0.7071, -0.7071], formation: 'ring',
    band: [12, 30], idle: [['raider', 0.8], ['scout', 0.2]],
    program: {tents: [{key: 'khv_captain_drum', n: 1}, {key: 'khv_pair_shelter', n: 6}, {key: 'khv_scrape_bed', n: 2}],
              pens: [{key: 'khv_pack_line', n: 1}]},
    pending: {
      'khv_captain_drum': {w: 6, d: 6, h: 3.6, what: 'the pair-captains\' shade drum: a low cobble ring under a shade canopy, one-spear finial'},
      'khv_pair_shelter': {w: 4, d: 3.2, h: 2.4, what: 'a paired sleeping shelter: two alcoves under one shade sail'},
      'khv_scrape_bed': {w: 10, d: 6, h: 2.2, what: 'nitre scraping bed and a leaching vat under a shade'},
      'khv_pack_line': {w: 10, d: 4, h: 1.4, what: 'a pack line for four mules'}
    }
  };

  /* ---- the band's stages (established 60 to 80: the plan's 70, 35 pairs). 'anointed': the myrtle came, the band went home,
     the gallery stands empty; 'queened': Ashkara crowned alone at Monomer, the band grown into a polity's war-band */
  var STAGES = {foothold: [40, 56], established: [60, 80], surge: [90, 120], queened: [100, 140], anointed: [0, 0], shattered: [0, 0]};
  var TUNE = {
    menShare: 0.2,            /* of the raiders, men who took up the spear: the men's lance (guess) */
    nitrePerWorker: 1.5,      /* kg of refined saltpeter a worker a day from the strandline crusts (guess) */
    powder: {nitre: 0.75, charcoal: 0.15, sulfur: 0.1},
    magazineDays: 60          /* the magazine holds this many days of the works' powder before it is sold (guess) */
  };

  /* ---- the gallery: Monomer's lowest deck, a straight Ancient gallery 18 m wide running in from the rim gate (x = 0) to
     the tunnel's barred mouth (x = 90), chambers off both sides (z < 0 south, z > 0 north). at = the chamber's centre (m)
     (guess, to be fitted when the arcology's ruin is drawn) */
  var GALLERY = {
    w: 18, len: 96,
    chambers: {
      rimgate: {at: [3, 0], slots: ['gate'], h: 6},
      cistern: {at: [30, -14], slots: ['store'], h: 5},
      pit: {at: [44, 14], slots: ['cages'], h: 4},
      alcoves: {at: [32, 16], slots: ['beds'], h: 4.5},
      forge: {at: [6, -20], slots: ['forge'], h: 5},
      hall: {at: [60, 0], slots: ['boss'], h: 9},
      ring: {at: [64, 14], slots: ['khv_pairing_ring'], h: 9},
      sealed: {at: [80, -12], slots: ['vault'], h: 4, ancient: true},
      mouth: {at: [90, 0], slots: ['khv_tunnel_mouth'], h: 6}
    }
  };
  /* layShell puts each slot, biggest first (ties by id), into the smallest bay that holds it, ties by the bay's id: two slots
     of the same need would swap rooms. Each slot's room gets a slack of a thousandth of a square metre by its place in that
     order, so the earlier slot's room is the smaller and every slot lands in its own room */
  var rankOf = function (rec) {
    var R = {};
    rec.slots.filter(function (s) { return s.kind !== 'lookouts' && s.kind !== 'fence' && s.kind !== 'tribute'; })
      .sort(function (a, b) { return (b.required - a.required) || (b.need.area - a.need.area) || (a.id < b.id ? -1 : 1); })
      .forEach(function (s, i) { R[s.kind] = (i + 1) * 0.001; });
    return R;
  };
  var bays = function (rec) {
    var need = {}, R = rankOf(rec); rec.slots.forEach(function (s) { need[s.kind] = s.need.area; });
    return Object.keys(GALLERY.chambers).map(function (k) {
      var c = GALLERY.chambers[k], area = c.slots.reduce(function (s, q) { return s + (need[q] || 0) + (R[q] || 0); }, 0);
      return {id: k, area: area, h: c.h, openings: 1, at: {x: c.at[0], z: c.at[1]}, ancient: !!c.ancient};
    });
  };

  var FILLS = {
    boss: {fill: 'piece', key: 'khv_queen_drum'},          /* Ashkara's drum, raised in the gallery's hall */
    vault: {fill: 'piece', key: 'khv_sealed_chamber'},     /* the tunnel's first chamber, sealed again behind them */
    store: {fill: 'piece', key: 'khv_cistern_gallery'},
    cages: {fill: 'piece', key: 'khv_pit_cell'},
    fence: {fill: 'piece', key: 'khv_powder_stall'},       /* the powder sold at the rim to Khanate and Boatmurder buyers */
    forge: {fill: 'piece', key: 'khv_forge'},
    beds: {fill: 'piece', key: 'khv_pair_alcoves'},        /* one pair to a niche, as Yonni houses have */
    mounts: {fill: 'piece', key: 'khv_pack_pen'},
    lookouts: {fill: 'piece', key: 'khv_watch'},
    gate: {fill: 'piece', key: 'khv_rim_gate'},
    tribute: {fill: 'piece', key: 'khv_tribute_stone'}
  };

  /* the chambers' floors, at least (o.areas): each is at least this big whatever the census needs, and no two are the same
     size, so layShell (the smallest bay that holds a slot) can never put two slots in each other's chambers. The pack pen is
     a walled yard with its fodder, bigger than any free chamber, so it stays outside on the rim */
  var AREAS = {mounts: 64, boss: 56, vault: 18, store: 40, cages: 30, gate: 10};
  var DENSITY = {saltpeter: 1100, sulfur: 1100, charcoal: 250, powder: 900};
  var works = function (rec, days) {
    var r = rec.census.roles, workers = r.smiths + Math.ceil(r.followers / 2), d = days == null ? 1 : days;
    var nitre = workers * TUNE.nitrePerWorker * d, powder = nitre / TUNE.powder.nitre;
    return {workers: workers, nitre: nitre, powder: powder, sulfur: powder * TUNE.powder.sulfur, charcoal: powder * TUNE.powder.charcoal};
  };

  /* the kit's slots: inside, the pairing ring (where chosen sisters swear) and the barred tunnel mouth; outside on the rim,
     downwind of the alcoves, the nitre works (boiling pans: fire and fumes) and the powder magazine */
  var KIT = function (W) {
    var kegs = Math.ceil(W.powder * TUNE.magazineDays / 25);
    return [
      {kind: 'khv_pairing_ring', need: {area: 50}, fill: {fill: 'piece', key: 'khv_pairing_ring'}},
      {kind: 'khv_tunnel_mouth', need: {area: 46}, fill: {fill: 'piece', key: 'khv_tunnel_mouth'}},
      {kind: 'khv_nitre_works', need: {area: 80 + W.workers * 6, workers: W.workers, nitre: W.nitre}, hazard: {kind: 'fire and fumes', gap: 40},
       fill: {fill: 'piece', key: 'khv_nitre_works'}},
      {kind: 'khv_magazine', need: {area: 12 + Math.ceil(kegs * 0.035 / 1.2 * 1.5), kegs: kegs, powder: Math.round(W.powder * TUNE.magazineDays)},
       hazard: {kind: 'powder', gap: 60}, fill: {fill: 'piece', key: 'khv_magazine'}}
    ];
  };

  /* the store keeps the works' sulfur and charcoal and the stock of refined nitre (two weeks each) beside water and grain */
  var goodsOf = function (W, days) {
    return {saltpeter: Math.round(W.nitre * days), sulfur: Math.round(W.sulfur * days), charcoal: Math.round(W.charcoal * days)};
  };
  /* the store's containers (godot/krator/CARGO.md): Monomer's Ancient cistern (a tank 20 m x 8 m x 4 m, guess), grain in
     baskets (40 kg, 0.06 m3), saltpeter in sacks (40 kg, 0.04 m3), sulfur in sacks (40 kg, 0.04 m3), charcoal in baskets
     (15 kg, 0.06 m3); the vault's chests (60 kg, 0.03 m3) of silver and amber. Sized for a queened band of 140 (the test holds it) */
  var cisternM3 = 20 * 8 * 4;
  var CONTAINERS = {
    store: [{good: 'water', cap_kg: cisternM3 * 1000, cap_m3: cisternM3, n: 1}, {good: 'grain', cap_kg: 40, cap_m3: 0.06, n: 32},
            {good: 'saltpeter', cap_kg: 40, cap_m3: 0.04, n: 30}, {good: 'sulfur', cap_kg: 40, cap_m3: 0.04, n: 5},
            {good: 'charcoal', cap_kg: 15, cap_m3: 0.06, n: 18}],
    vault: [{good: 'silver', cap_kg: 60, cap_m3: 0.03, n: 4}]
  };
  var containers = function (id) { var C = {}; C[id + ':store'] = CONTAINERS.store; C[id + ':vault'] = CONTAINERS.vault; return C; };
  /* Monomer (scale model 5.1 pin 548, 460, about 1,260 m: an arcology ruin joined by the old tunnels to Dimer, where the
     Spear-Queens come from); the gallery's rim gate faces east over Torque's basin (the gallery's -x), and the old tunnel
     breathes out through it, so the works and the magazine stand outside the gate, downwind of the alcoves. The yard of what the
     gallery does not hold (the powder stall, the pack pen, the tribute stone) is laid round a point 40 m before the rim gate,
     so nothing lands inside the gallery (x 0 to 94); the works go out on the flats beyond it */
  var SITE = {px: [548, 460], ground: 1260, form: 'shell', wind: [-1, 0]};   /* the tunnel's draught blows out the rim gate (guess) */

  var pairs = function (rec) {
    var r = rec.census.roles;
    var queen = r.boss > 0 ? 1 : 0;                                   /* the One-Queen stands alone */
    var fighters = r.lieutenants + r.raiders + r.scouts;
    var men = Math.round(r.raiders * TUNE.menShare);
    var menPairs = Math.floor(men / 2), womenPairs = Math.floor((fighters - menPairs * 2) / 2);
    return {fighters: fighters, pairs: menPairs + womenPairs, women: womenPairs, men: menPairs,
            unpaired: fighters - (menPairs + womenPairs) * 2, queen: queen};
  };

  var hq = function (o) {
    o = o || {};
    var id = o.id == null ? 'khv-hq' : o.id;
    var site = Object.assign({form: 'shell', x: -40, z: 0, wind: SITE.wind}, o.site || {});
    var p = Object.assign({faction: 'BF-17', prefix: 'khv_', stage: 'established', stages: STAGES, fills: FILLS, density: DENSITY,
                           mountsPer: 0.15, areas: AREAS, containers: containers(id)}, o, {id: id, site: site});
    var first = KCAMP.outlawHQ(Object.assign({}, p, {site: Object.assign({}, site, {form: 'open'}), containers: null}));
    /* the band counts in pairs: an odd census takes one more raider */
    var roles = Object.assign({}, first.census.roles), total = first.census.total;
    if (total % 2) { roles.raiders += 1; total += 1; }
    p.census = {total: total, roles: roles};
    var W = works({census: p.census});
    p.goods = Object.assign(goodsOf(W, p.storeDays == null ? 14 : p.storeDays), o.goods || {});
    p.kit = KIT(W).concat(o.kit || []);
    var second = KCAMP.outlawHQ(Object.assign({}, p, {site: Object.assign({}, site, {form: 'open'}), containers: null}));
    p.shell = bays(second);
    var rec = KCAMP.outlawHQ(p);
    rec.gallery = GALLERY;
    rec.bays = p.shell;
    rec.works = W;
    rec.pairs = pairs(rec);
    return rec;
  };

  var sub = function (o) {
    o = o || {};
    var culture = o.culture || 'halved_flats', C = KCAMP.CULTURES[culture];
    var census = KCAMP.census({id: o.id, world: o.world, culture: culture, program: C.program});
    var camp = KCAMP.pitch({id: o.id, world: o.world, culture: culture, program: {tents: C.program.tents, pens: C.program.pens || []},
                            site: {x: o.x || 0, z: o.z || 0}, dims: KCAMP.dimsOf(culture, o.dims), ground: {ok: function () { return true; }},
                            way: o.way || [0, 1]});
    var empty = {}; (census.empty || []).forEach(function (q) { empty[q] = true; });
    camp.records = camp.records.filter(function (r) { return !empty[r.id]; });
    return {id: o.id, culture: culture, census: census, camp: camp};
  };

  /* the band's tents (kits/tents dress 'halved'): registered on KCAMP.TENTS when the page has core/camp 50-camp-tents; pairs
     sleep two to a wedge, the One-Queen in a round-end, no marquee */
  if (KCAMP.TENTS && KCAMP.TENTS.CULTURES && !KCAMP.TENTS.CULTURES.halved)
    KCAMP.TENTS.CULTURES.halved = {dress: 'halved', roles: {family: 'wedge-m', sleeping: 'wedge-m', chief: 'roundend-m',
      council: 'roundend-m', workshop: 'fly-m', supply: 'ridge-m', trade: 'fly-m', guard: 'wedge-s', mess: 'fly-l',
      stable: 'fly-m', latrine: 'screen-s'}, trades: {seer: 'bell-s'}};
  KCAMP.halved = {hq: hq, sub: sub, bays: bays, pairs: pairs, works: works, GALLERY: GALLERY, FILLS: FILLS, KIT: KIT, STAGES: STAGES,
                  DENSITY: DENSITY, CONTAINERS: CONTAINERS, containers: containers, SITE: SITE, TUNE: TUNE, AREAS: AREAS};
})();
