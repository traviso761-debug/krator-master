/* ==================== core/hamlet ext 29v: the scoped desert villages W1-W8 (plain data, [G data]; opt-in) ==================== */
/* lore/PLAN-DASRI-SPLIT.md section 4, steps V1 and V2: the unnamed pins of openworld/TRADE-SCOPE.md section 13 (Esper, W7, is
   built) given names, people and a make-up. Needs ext/24 (dasri), ext/25-iziz-desert (iziz_desert_oasis) and ext/29 (dasri_free)
   loaded first.

   KHAMLET.CULTURES.izani_dasri   the Izani-Dasri of the Ford road (Riceford, Wagonhold, Mulberry): the Dasri kit's houses and
                                  stores, with four foci the Bowl's villages lack: `rice` (paddies), `silk` (a mulberry grove and
                                  a rearing shed), `stud` (the garrisons' horse stud) and `road` (a wagon stage: a serai, a toll
                                  gate, escort yards). The paddies, the grove, the rearing shed, the stud and the toll gate are
                                  no kit's piece yet: their boxes are `pending`, named for what they are (izd_*).
   KHAMLET.CULTURES.dasri_scrap   Hullfall's row (W9): focus `salvage`, the kits/hullfall pieces pending.
   KHAMLET.DSV.VILLAGES           W1-W6, W8, W9: pin (px on the 5.1 model), names (English, the people's own, the map's), people,
                                  and quarters. A village past what one hamlet's lanes hold (KHAMLET.POP_MAX is 500, and a row
                                  of big houses fills its lanes sooner) is laid as quarters, each a hamlet of one row and focus
                                  (Riceford: the Izani post and two Dasri rice quarters), side by side across the road; their
                                  people add to the village's. Horsewell is two camps on its spring line.
   KHAMLET.DSV.lay(id, o)         -> {id, pop, quarters: [village], records, walled}. o: {world, site {x, z}, link {x, z}, dims,
                                  ground, gap}. Each quarter's people are met by setting its workers (resource.workers) so the
                                  census lands on the quarter's number; the quarters are laid along the line across the road,
                                  each clear of the last by `gap` (default 40 m) beyond their footprints.
   node core/hamlet/ext/test-hamlet-desert-villages.js */
(function () {
  var C = KHAMLET.CULTURES, base = C.dasri;
  if (!base) throw new Error('core/hamlet ext 29v: load ext/24 (dasri) first');
  var row = JSON.parse(JSON.stringify(base));
  row.services = {religious: 2, civic: 3, general: 3, food: 3, warehouse: 2};
  row.works = {
    rice: [{key: 'izd_paddy', jobs: 10, share: 0.7}, {key: 'ds_vil_granary', jobs: 5, share: 0.15}, {key: 'ds_vil_saqiya_well', jobs: 3, share: 0.15}],
    silk: [{key: 'izd_mulberry', jobs: 10, share: 0.45}, {key: 'izd_silk_shed', jobs: 12, share: 0.45}, {key: 'ds_vil_compound', jobs: 6, share: 0.1}],
    stud: [{key: 'izd_stud', jobs: 12, share: 0.8}, {key: 'ds_vil_saqiya_well', jobs: 3, share: 0.2}],
    road: [{key: 'ds_jabal_caravanserai', jobs: 14, share: 0.5}, {key: 'izd_toll', jobs: 8, share: 0.2}, {key: 'ds_vil_compound', jobs: 6, share: 0.3}],
    farming: base.works.farming, ranch: base.works.ranch
  };
  row.focusJobs = {rice: 140, silk: 120, stud: 100, road: 110, farming: 90, ranch: 40};
  row.reach = {rice: 500, silk: 400, stud: 700, road: 300, farming: 450, ranch: 520};
  row.boxes.ds_jabal_caravanserai = {w: 22, d: 22, h: 18.5};
  row.pending = {
    izd_paddy: {w: 40, d: 30, h: 0.6, what: 'a rice paddy: a levelled basin behind mud bunds, fed from the saqiya channel'},
    izd_mulberry: {w: 30, d: 24, h: 6, what: 'a mulberry grove: pollarded trees in rows behind a mud wall, the leaf-pickers\' ladders'},
    izd_silk_shed: {w: 16, d: 9, h: 6, what: 'a silk rearing shed: mudbrick, tiered trays of worms on cane racks, lattice vents and shutters'},
    izd_stud: {w: 34, d: 26, h: 5, what: 'the stud: stables round a yard, a lunging ring, the foaling boxes (the garrisons\' horses)'},
    izd_toll: {w: 18, d: 14, h: 8, what: 'the toll gate: a gate tower across the road, the tally room, the wagon scale'}
  };
  C.izani_dasri = row;

  /* the Hullfall row (W9, the Station crater; kits/hullfall): Bowl Dasri smiths and Free Dasri haulers living off the Tooth's plate.
     Its focus `salvage` staffs the cutting grounds and the forges; the houses are the kit's (hlf-*: pending here at HLFIX.PIECES'
     footprints until the kit is captured). The village is not laid in lanes: kits/hullfall's HLFIX.village sets the homes and
     forges under the overhangs, so DSV.lay gives W9's census and names its layer. */
  var scrap = JSON.parse(JSON.stringify(base));
  scrap.household = 5.5; scrap.workShare = 0.5;
  scrap.general = 'hlf-buyers';
  scrap.houses = {poor: [['hlf-hauler', 1, 1]], middling: [['hlf-smith', 1, 1]], head: [['hlf-smith', 1, 1]], middlingShare: 0.55};
  scrap.works = {salvage: [{key: 'hlf-cutting', jobs: 10, share: 0.6}, {key: 'hlf-forge', jobs: 6, share: 0.3}, {key: 'hlf-yard', jobs: 8, share: 0.1}]};
  scrap.focusJobs = {salvage: 160}; scrap.reach = {salvage: 900};
  scrap.pending = {
    'hlf-smith': {w: 14, d: 12, h: 5.2, what: 'a smith family\'s house, mudbrick round a court, plate roofed (kits/hullfall)'},
    'hlf-hauler': {w: 7, d: 7, h: 3.4, what: 'a hauler\'s dome sheathed in offcut plate (kits/hullfall)'},
    'hlf-buyers': {w: 13, d: 10, h: 5.6, what: 'the Izani buyers\' house (kits/hullfall)'},
    'hlf-cutting': {w: 18, d: 12, h: 3.2, what: 'a cutting ground (kits/hullfall)'},
    'hlf-forge': {w: 12, d: 9, h: 6, what: 'a cutting forge (kits/hullfall)'},
    'hlf-yard': {w: 20, d: 14, h: 3.6, what: 'the loading yard (kits/hullfall)'}
  };
  C.dasri_scrap = scrap;

  var V = {
    W1: {id: 'starfall', name: 'Starfall', own: 'Staarfawł', map: 'Qaṣr al-Kawkab', px: [1270, 745], people: 'free', pop: 450,
         quarters: [{culture: 'dasri_free', focus: 'saltpeter', pop: 450}]},
    W2: {id: 'horsewell', name: 'Horsewell', own: 'Hurswał', map: 'Biʾr al-Ṣafā', px: [1190, 671], people: 'free', pop: 450,
         quarters: [{culture: 'dasri_free', focus: 'ranch', pop: 250, what: 'the upper spring camp'},
                    {culture: 'dasri_free', focus: 'ranch', pop: 200, what: 'the lower spring camp'}]},
    W3: {id: 'saltcross', name: 'Saltcross', own: 'Sawłtk\'raas', map: 'Biʾr al-Malāḥa', px: [1243, 844], people: 'free', pop: 480,
         quarters: [{culture: 'dasri_free', focus: 'salt', pop: 480}]},
    W4: {id: 'riceford', name: 'Riceford', own: 'Rraisforda', px: [1184, 935], people: 'izani-dasri', pop: 950,
         quarters: [{culture: 'iziz_desert_oasis', focus: 'farming', pop: 300, what: 'the Izani wagon post'},
                    {culture: 'izani_dasri', focus: 'rice', pop: 325, what: 'the upper paddies'},
                    {culture: 'izani_dasri', focus: 'rice', pop: 325, what: 'the lower paddies'}]},
    W5: {id: 'windrock', name: 'Windrock', own: 'Windruq', px: [1172, 1042], people: 'bowl', pop: 450, walled: true,
         quarters: [{culture: 'dasri', focus: 'ranch', pop: 450}]},
    W6: {id: 'wagonhold', name: 'Wagonhold', own: 'Guagonolda', px: [1240, 960], people: 'izani-dasri', pop: 1100,
         quarters: [{culture: 'izani_dasri', focus: 'road', pop: 400, what: 'the wagon stage: the serais and the toll gate'},
                    {culture: 'iziz_desert_oasis', focus: 'farming', pop: 300}, {culture: 'izani_dasri', focus: 'ranch', pop: 400}]},
    W9: {id: 'hullfall', name: 'Hullfall', own: 'Ḥalfawl', free: 'Hałfawł', px: [1204, 901], people: 'mixed', pop: 700,
         laidBy: 'kits/hullfall: HLFIX.village (homes and forges under the overhangs)',
         quarters: [{culture: 'dasri_scrap', focus: 'salvage', pop: 400, what: 'the smiths\' and haulers\' wall'},
                    {culture: 'dasri_scrap', focus: 'salvage', pop: 300, what: 'the far wall'}]},
    W8: {id: 'mulberry', name: 'Mulberry', own: 'Malberi', px: [1172, 974], people: 'izani-dasri', pop: 1800,
         quarters: [{culture: 'izani_dasri', focus: 'silk', pop: 450}, {culture: 'izani_dasri', focus: 'rice', pop: 450},
                    {culture: 'izani_dasri', focus: 'stud', pop: 450, what: 'the horse fair and the stud'},
                    {culture: 'iziz_desert_oasis', focus: 'farming', pop: 300, what: 'the garrisons\' granary town'},
                    {culture: 'izani_dasri', focus: 'farming', pop: 150, what: 'the emmer and flax fields'}]}
  };

  /* a quarter's workers so the census lands on its people (three corrections: the services step with the warehouses) */
  function workersFor(q, r) {
    var w = Math.round(q.pop * r.workShare) - 12;
    for (var i = 0; i < 6; i++) {
      var c = KHAMLET.census({focus: q.focus, resource: {workers: w}}, r);
      if (c.pop === q.pop) break;
      w += Math.round((q.pop - c.pop) * r.workShare) || (q.pop > c.pop ? 1 : -1);
    }
    return w;
  }
  function extent(v) {
    var m = 0;
    v.records.forEach(function (r) { KHAMLET.corners(KHAMLET.rect(r.x, r.z, Math.cos(r.ry), -Math.sin(r.ry), r.w, r.d)).forEach(function (p) {
      m = Math.max(m, Math.hypot(p[0] - v.site.x, p[1] - v.site.z)); }); });
    return m;
  }
  function lay(id, o) {
    o = o || {};
    var key = V[id] ? id : Object.keys(V).filter(function (k) { return V[k].id === id; })[0], D = V[key];
    if (!D) return {id: id, error: 'no desert village ' + id, quarters: [], records: []};
    if (D.laidBy) {   /* a village another layer lays: its census only */
      var CQ = D.quarters.map(function (q) { var r = C[q.culture]; var c = KHAMLET.census({focus: q.focus, resource: {workers: workersFor(q, r)}}, r);
        return {id: D.id + '-' + D.quarters.indexOf(q), census: c, quarter: {culture: q.culture, focus: q.focus, pop: q.pop, what: q.what || null}, records: []}; });
      return {id: D.id, name: D.name, pin: D.px, pop: CQ.reduce(function (a, v) { return a + v.census.pop; }, 0), walled: !!D.walled,
              laidBy: D.laidBy, quarters: CQ, records: []};
    }
    var site = o.site || {x: 0, z: 0}, link = o.link || {x: site.x + 400, z: site.z};
    var lx = link.x - site.x, lz = link.z - site.z, L = Math.hypot(lx, lz) || 1, ax = -lz / L, az = lx / L;
    var gap = o.gap == null ? 40 : o.gap, world = o.world == null ? 0 : o.world;
    var spec = function (q, i, at) {
      var r = C[q.culture];
      return {id: D.id + '-' + i, world: world, culture: q.culture, focus: q.focus, site: at, link: {x: at.x + lx, z: at.z + lz},
              resource: {x: at.x - 0.4 * lx, z: at.z - 0.4 * lz, workers: workersFor(q, r)}, dims: o.dims, ground: o.ground};
    };
    /* lay each quarter at the pin to learn its reach, then set them side by side across the road, centred on the pin */
    var R = D.quarters.map(function (q, i) { return extent(KHAMLET.village(spec(q, i, site))); });
    var span = R.reduce(function (a, b) { return a + 2 * b; }, 0) + gap * (R.length - 1), s = -span / 2, Q = [];
    D.quarters.forEach(function (q, i) {
      var t = s + R[i]; s += 2 * R[i] + gap;
      var v = KHAMLET.village(spec(q, i, {x: site.x + ax * t, z: site.z + az * t}));
      v.quarter = {culture: q.culture, focus: q.focus, pop: q.pop, what: q.what || null, reach: R[i]};
      Q.push(v);
    });
    var err = Q.filter(function (v) { return v.error; }).map(function (v) { return v.id + ': ' + v.error; });
    return {id: D.id, name: D.name, pin: D.px, pop: Q.reduce(function (a, v) { return a + (v.census ? v.census.pop : 0); }, 0),
            walled: !!D.walled, quarters: Q, records: [].concat.apply([], Q.map(function (v) { return v.records; })),
            error: err.length ? err.join('; ') : undefined};
  }
  KHAMLET.DSV = {VILLAGES: V, lay: lay, workersFor: workersFor};
})();
