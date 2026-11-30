/* core/region 40-region-sim: lifted from settlements/isle-demo/src/40-isle-sim.js (S0, 2026-11-11). RH is the region's host (KREGION.use:
   the isle demo's ISLE, Longsong's LSR); the body is the isle demo's, ISLE. read as RH. */
KREGION.part('40-region-sim', function (RH) {
/* the culture's own keys and names (RH.TUNE.sim.culture, S0 step B): the isle's when the tune names none */
var CU = function (k, d) { var C = RH.TUNE && RH.TUNE.sim && RH.TUNE.sim.culture; return C && C[k] != null ? C[k] : d; };
var CK = function (k, d) { var K = CU('keys', null); return K && K[k] != null ? K[k] : d; };
/* ============================== 7. THE TOWNS ON core/simulation: THE BINDING, THE SETTLEMENT, THE PLACES (P7b) ============================== */
/* [G data] The isle host (PLAN.md section 9): each town declared into core/simulation (SCHEMA.md, "How a world is
   declared" and "Settlements and their economies"), in the order Dhelv's 74-dhelv-sim.js gives, one town at a time:
     RH.simInit(clock)        the host binding (SIM.init: the clock's hour, day and motion seconds), the activities,
                                the faction, the items (43); once a page
     RH.simDeclare(plans, clock, opts)   plans: [{R, G}] from RH.plan / RH.city. Each town's nav (41) joins one 'pedestrian'
                                layer; then, town by town, its settlement record, its places (below), its people (42),
                                its households and shops (43) and its own economy (44); SIM.check last. opts.hamlets: the
                                village specs a page will declare after (47h: the open world's ISLE_HAMLETS.SPECS), so a
                                town whose farming hamlets are coming drops its own farms stand-in and counts their crops
                                as its own (PLAN.md section 11); RH.hamletSpecs(focus, town) reads them
       - every farm parcel (R.fields) by its kind, its crop kept for the economy (none since 2026-11-09: the countryside
         grows the food); a town's farm ring (Kautoa's: the programme's world record beyond the wall) as holdings, the
         owner's stand-in kept as it is, and Valapo's farms the same on a page without its hamlets (15 `ring`, `farms`);
     RH.simPlaces(TS, R, G, nav)  the places, from the plan's records alone:
       - every lot whose key RH.TUNE.sim.kinds names, as [kind, {ACTIVITY: slots}] (Dhelv's table), its slots from its
         footprint (no interiors yet: Verge's rule), a dwelling's from its households (34: RH.households);
       - the door on the street nearest the lot (41: a split of the way), so a walk starts and ends on its street; a
         parcel or holding far from every way gets a track (the farm ring's from the highways out of the gates).
     Places are in WORLD metres (the town's frame added), keyed to their settlement; each carries tags {key, lot, trade
     (the census trade its key carries: kits/islanders IS_TRADES, as ISLE_TRADES), cls, district, role, crop}.
     The houses are registered in a hashed order (core/rand), so the roles dealt first (42) do not all live in the
     first-built streets. RH.SIM is the report verify.py reads. */
RH.SIM = null;
RH.simInit = function (clock) {
  if (RH.SIM) return RH.SIM;
  var T = RH.TUNE.sim, m0 = T.clock.start, C = clock || { m: m0, day: Math.floor(m0 / 1440), hour: (m0 % 1440 + 0.5) / 60, t: 0 };
  var S = RH.SIM = { clock: C, towns: {}, order: [], problems: [], nav: null, ms: {} };
  SIM.init({ seed: T.seed, hour: function () { return C.hour; }, day: function () { return C.day; }, t: function () { return C.t; }, err: function (m) { S.problems.push(m); } });
  SIM.STEP_MAX = T.clock.stepMax; SIM.LAG = T.clock.lag; SIM.REACH = T.clock.reach;
  T.activities.forEach(function (a) { if (!SIM.R.activity[a]) SIM.activity({ id: a, indoor: T.indoor.indexOf(a) >= 0 }); });
  var FID = CU('faction', 'islanders'); if (!SIM.R.faction[FID]) SIM.faction({ id: FID, name: CU('factionName', 'The Ring Sea Islanders') });
  RH.simItemsInit();
  var NE = T.needs;   /* needs, happiness, efficiency, loyalty (42 deals each person's trait and meters) */
  if (NE && SIM.needs && !SIM.NEED) SIM.needs({ list: NE.list, rate: NE.rate, fill: NE.fill, work: NE.work, weight: NE.weight, traits: NE.traits, free: NE.free, dwell: NE.dwell,
    jitter: NE.jitter, keep: NE.keep, done: NE.done, bands: NE.bands, loyalty: NE.loyalty, pain: NE.pain, vital: NE.vital, secPerMinute: T.clock.secPerMinute });
  return S;
};
/* the village specs the page will declare (opts.hamlets of RH.simDeclare), by focus and parent town: [] on a page without */
RH.hamletSpecs = function (focus, town) {
  return ((RH.SIM && RH.SIM.hamletSpecs) || []).filter(function (sp) { return (!focus || sp.focus === focus) && (!town || sp.parent === town); });
};
/* a farming village's crop rows (15 hamlets.farming.crops[town][list]: the spec names the list, or carries its own rows) */
RH.hamletCrops = function (townId, sp) {
  var F = RH.TUNE.sim.hamlets && RH.TUNE.sim.hamlets.farming, L = sp && sp.crops;
  if (L && typeof L !== 'string') return L;
  return (F && F.crops[townId] && F.crops[townId][L || 'staples']) || [];
};
/* the census trade a key carries (the first IS_TRADES row naming it), or null */
RH.tradeOf = function (key) {
  if (!RH._trade) { RH._trade = {}; (typeof ISLE_TRADES !== 'undefined' ? ISLE_TRADES : []).forEach(function (r) { (r.east || []).concat(r.west || []).forEach(function (k) { if (!RH._trade[k]) RH._trade[k] = r.trade; }); }); }
  return RH._trade[key] || (RH.COLONY_AS && RH.COLONY_AS[key] ? RH.tradeOf(RH.COLONY_AS[key]) : null);   /* a colony's stand-in: its Islander counterpart's trade (47k) */
};
/* a kit key's box and role from the isle's ISLE_DIMS, or null on a host that has none (S2-C15: the region parts run on other hosts) */
RH.dimsOf = function (key) { return typeof ISLE_DIMS !== 'undefined' && ISLE_DIMS && ISLE_DIMS[key] || null; };
RH.simPlaces = function (TS, R, G, nav) {
  var T = RH.TUNE.sim, F = G.frame, s = TS.id, out = { places: [], homes: 0, beds: 0, rentBeds: 0, posts: 0, byKind: {}, unmapped: {}, far: 0 };
  var world = function (x, z) { return { x: +(x + F.x).toFixed(2), y: +(G.h(x, z) + F.sea).toFixed(2), z: +(z + F.z).toFixed(2) }; };
  var sSalt = s ? s.charCodeAt(0) : 0;
  var put = function (id, name, K, x, z, ry, area, beds, tags, how, lotSalt) {
    var o = K[2] || {}, acts = {}, w = world(x, z), dn = nav.door(x, z, 3000, how), door = dn >= 0 ? nav.at(dn) : { x: w.x, y: w.y, z: w.z };
    if (dn < 0) out.far++;
    if (beds) T.home.acts.forEach(function (a) { acts[a] = beds; });
    for (var a in K[1]) acts[a] = o.posts === 'beds' && a === 'WORK' ? beds : Math.max(1, Math.round(area / 100 * K[1][a]));
    var rBeds = o.rentBeds != null ? (o.rentBeds | 0) : 0;
    if (o.rentBeds == null) {
      if (K[0] === 'inn' || K[0] === 'caravanserai' || K[0] === 'hostel') rBeds = Math.max(4, Math.round(area / 32));
      else if (K[0] === 'tavern' && KRAND.unit(KRAND.hash(T.seed, 79, sSalt, lotSalt == null ? out.places.length : lotSalt)) < 0.55) rBeds = Math.max(2, Math.round(area / 60));
    }
    var pSpec = { id: id, name: name, kind: K[0], x: w.x, y: w.y, z: w.z, ry: ry || 0, door: door, activities: acts, open: o.open, indoor: o.out ? {} : true,
      wander: o.wander || 0, settlement: s, tags: tags };
    if (rBeds > 0) pSpec.rentBeds = rBeds;
    var P = SIM.place(pSpec);
    if (o.mess) P.mess = true;
    if (o.cls) P.cls = o.cls;
    if (o.shop) P.shopAs = o.shop;
    out.places.push(P); out.byKind[K[0]] = (out.byKind[K[0]] || 0) + 1; out.beds += beds; out.rentBeds += rBeds; out.posts += acts.WORK || 0; if (beds) out.homes++;
    return P;
  };
  var homes = [];
  R.lots.forEach(function (L, i) {
    var K = T.kinds[L.key]; if (!K) { out.unmapped[L.key] = (out.unmapped[L.key] || 0) + 1; return; }
    var hh = RH.households(L.key), beds = hh * T.home.per;
    var tags = { key: L.key, lot: L.id, tag: L.tag, trade: RH.tradeOf(L.key), cls: L.cls, district: L.district, role: L.role };
    if (L.vacant && T.build) {   /* an empty lot (32, 47b): its builders' posts, out of doors, until its house is built */
      tags.vacant = true; tags.hh = hh; (RH.SIM.lotRecs || (RH.SIM.lotRecs = {}))[s + '.' + L.lot] = L;   /* the plan's record: the drawing follows its project (47b) */
      var crew = (T.build.crew || {})[s] || 0, nl = out.lots = (out.lots || 0) + 1;   /* the town's builders: a post on each of its first `crew` lots (47b moves them to the projects) */
      var Pl = put(s + '.' + L.lot, 'an empty lot', ['lot', { WORK: 100 / Math.max(1, L.w * L.d) }, { out: true, wander: 4 }], L.x, L.z, L.ry, L.w * L.d, 0, tags, null, i);
      if (nl > crew) { delete Pl.activities.WORK; out.posts -= 1; }
      return; }
    var DM = RH.dimsOf(L.key);   /* the kit's role name; a host without the isle's ISLE_DIMS names the place by its key (S2-C15) */
    var rec = [s + '.' + L.lot, L.name || DM && DM.role || L.key, K, L.x, L.z, L.ry, L.w * L.d, beds, tags, null, i];
    if (K[0] === 'home') homes.push({ h: KRAND.hash(T.seed, 71, i), rec: rec }); else put.apply(null, rec);
  });
  (R.fields || []).forEach(function (Fr) {
    var K = T.field[Fr.kind]; if (!K) return;
    put(s + '.' + Fr.id.split('.').pop(), Fr.kind + ' of ' + Fr.crop, K, Fr.x, Fr.z, 0, Fr.size * Fr.size, 0,
      { key: 'field:' + Fr.crop, lot: Fr.id, tag: Fr.tag, trade: RH.tradeOf(Fr.kind === 'orchard' ? CK('orchard', 'ie-farm-poor') : CK('farm', 'ie-farm')), cls: Fr.kind, district: 'farmland', role: null, crop: Fr.crop },
      { track: T.track });
  });
  /* the farm ring beyond the square (a world record's sites: Kautoa's), each site a holding with one crop by a hash; and
     Valapo's farms the same way, unless the page declares its farming hamlets (then its food comes by road: 47h) */
  [T.ring, T.farms].forEach(function (Rg) {
    if (!Rg || !(R.world || []).some(function (W) { return W.kind === Rg.kind && W.sites; })) return;
    if (Rg.unlessHamlets && RH.hamletSpecs('farming', TS.name).length) { (RH.SIM.standinOff || (RH.SIM.standinOff = {}))[s] = Rg.kind; return; }
    var wt = Rg.crops.reduce(function (n, c) { return n + c.w; }, 0);
  (R.world || []).filter(function (W) { return W.kind === Rg.kind && W.sites; }).forEach(function (W) {
    W.sites.forEach(function (q, i) {
      var r = KRAND.unit(KRAND.hash(T.seed, 73, TS.prefix.charCodeAt(0), i)) * wt, c = Rg.crops[Rg.crops.length - 1];
      for (var k = 0; k < Rg.crops.length; k++) { r -= Rg.crops[k].w; if (r <= 0) { c = Rg.crops[k]; break; } }
      var A = Rg.size * Rg.size, F0 = T.field[c.kind], K = [F0[0], { WORK: Rg.posts[c.kind] * 100 / A }, F0[2]];
      put(s + '.r' + i, c.kind + ' of ' + c.crop + ' (the farm ring)', K, q[0], q[1], 0, A, 0,
        { key: 'field:' + c.crop, lot: W.id + '.' + i, trade: RH.tradeOf(c.kind === 'orchard' ? CK('orchard', 'ie-farm-poor') : CK('farm', 'ie-farm')), cls: c.kind, district: Rg.kind, role: null, crop: c.crop },
        { track: T.track, prefer: 'highway' });
    });
  });
  });
  /* the places to be in company: the plan's pocket parks and plazas, and its park and beach districts (each at its
     middle), SOCIALIZE by their ground, open */
  var areaOf = function (P) { var a = 0; for (var i = 0, n = P.length; i < n; i++) { var p = P[i], q = P[(i + 1) % n]; a += p[0] * q[1] - q[0] * p[1]; } return Math.abs(a) / 2; };
  var mid = function (P) { var x = 0, z = 0; P.forEach(function (p) { x += p[0]; z += p[1]; }); return [x / P.length, z / P.length]; };
  var Gr = T.greens, Pk = T.parks;
  (R.plan.greens || []).forEach(function (g) {
    if (!g.poly || g.poly.length < 3) return; var A = areaOf(g.poly), c = mid(g.poly), n = Math.min(Gr.cap, Math.round(A / 100 * Gr.per)); if (n < 2) return;
    put(s + '.g' + g.id, 'a ' + g.kind, [g.kind === 'plaza' ? 'plaza' : 'green', { SOCIALIZE: n * 100 / A }, { out: true, wander: Math.min(12, Math.sqrt(A) / 3), open: Gr.open }], c[0], c[1], 0, A, 0,
      { key: 'green:' + g.kind, lot: null, trade: null, cls: 'green', district: g.district, role: g.kind }, { track: T.track });
  });
  (R.districts || []).forEach(function (d, i) {
    if (Pk.types.indexOf(d.type) < 0 || d.role === 'zone' || !d.poly) return; var A = areaOf(d.poly), c = mid(d.poly), n = Math.min(Pk.cap, Math.round(A / 100 * Pk.per)); if (n < 2) return;
    put(s + '.p' + i, d.name, ['park', { SOCIALIZE: n * 100 / A }, { out: true, wander: 15, open: Pk.open }], c[0], c[1], 0, A, 0,
      { key: 'park:' + d.role, lot: null, trade: null, cls: 'park', district: d.name, role: d.role }, { track: T.track });
  });
  /* the canoe stop at each trade landing (32: its berths; 47: its store and the line) */
  (R.landings || []).forEach(function (Ld, i) {
    put(s + '.stop' + (i ? i : ''), 'the canoe stop of ' + TS.name, T.stop, Ld.x, Ld.z, 0, T.stop[3], 0,
      { key: 'canoe stop', lot: Ld.id, trade: RH.tradeOf(CK('quay', 'ie-quay')), cls: 'canoe stop', district: 'harbour', role: 'canoe stop', berths: (Ld.berths || []).map(function (B) { return Object.assign({}, B); }) });
  });
  homes.sort(function (a, b) { return a.h - b.h || (a.rec[0] < b.rec[0] ? -1 : 1); }).forEach(function (H) { put.apply(null, H.rec); });
  /* every town or city guarantees >= 1 rentable bed: if no inn was built and no tavern rolled rooms, give rooms to the first tavern, hall or residence */
  if (out.rentBeds === 0 && out.places.length) {
    var fbLodg = out.places.filter(function (P) { return P.kind === 'tavern'; })[0] ||
      out.places.filter(function (P) { return P.kind === 'hall' || P.kind === 'residence'; })[0] ||
      out.places.filter(function (P) { return P.kind === 'home'; })[0];
    if (fbLodg) { fbLodg.rentBeds = fbLodg.kind === 'tavern' ? 3 : 2; fbLodg.rentOcc = 0; fbLodg.rentWho = {}; out.rentBeds += fbLodg.rentBeds; }
  }
  /* the doors of what opens later (2026-11-04): the refugee camp (47r) and the streets outside the gates (33, 47b) get their
     doors on the walking graph now, while it is still being made, so their people can walk home */
  var doorOf = function (x, z) { var dn = nav.door(x, z, 3000, { skip: 'track' }), w = world(x, z); return dn >= 0 ? nav.at(dn) : { x: w.x, y: w.y, z: w.z }; };   /* on a street, never a holding's track (41) */
  if (R.camp) R.camp.door = doorOf(R.camp.x, R.camp.z);
  (R.spurs || []).forEach(function (Sp) { Sp.lots.forEach(function (L) { L.door = doorOf(L.x, L.z); }); });
  return out;
};
/* the towns declared: plans [{R, G}], in RH.TOWNS order whatever the order given (so every page deals the same) */
RH.simDeclare = function (plans, clock, opts) {
  var S = RH.simInit(clock), T = RH.TUNE.sim, t0 = Date.now();
  if (opts && opts.hamlets) S.hamletSpecs = opts.hamlets.slice();
  var rank = function (p) { var i = RH.TOWNS.indexOf(p.R.town); return i < 0 ? 1e3 : i; };   /* the towns first; a drawn colony (47k) after them */
  plans = plans.slice().sort(function (a, b) { return rank(a) - rank(b) || (a.R.town < b.R.town ? -1 : a.R.town > b.R.town ? 1 : 0); });
  if (opts && opts.colonies) plans = plans.concat(opts.colonies);   /* the colonies' plans (47k: Nephtos), after the towns, in the order given */
  var navs = plans.map(function (p) { var TS = T.towns[p.R.town]; return RH.navOf(p.R, p.G, TS.prefix + 'n'); });
  plans.forEach(function (p, i) {
    var TS = T.towns[p.R.town], t1 = Date.now(); if (S.towns[TS.id]) return;
    if (!SIM.R.faction[TS.faction]) SIM.faction({ id: TS.faction, name: TS.factionName || TS.faction });   /* a colony's (47k) */
    SIM.settlement({ id: TS.id, faction: TS.faction, name: TS.name });
    if (!SIM.R.org[TS.id + '.folk']) SIM.org({ id: TS.id + '.folk', faction: TS.faction, name: 'The people of ' + TS.name });
    var PL = RH.simPlaces(TS, p.R, p.G, navs[i]);
    S.towns[TS.id] = { town: p.R.town, id: TS.id, frame: p.G.frame, places: PL, nav: navs[i].stats };
    (S.plans || (S.plans = {}))[TS.id] = { R: p.R, G: p.G, nav: navs[i] };   /* a street outside the gate opened later (47b) needs its plan, ground and doors */
    S.order.push(TS.id);
    S.towns[TS.id].ms = { places: Date.now() - t1 };
  });
  /* the one walking layer: every town's graph (their doors split in), in world metres */
  var nodes = [], edges = [];
  navs.forEach(function (n) { var W = n.world(); nodes = nodes.concat(W.nodes); edges = edges.concat(W.edges); });
  SIM.nav.layer('pedestrian', { nodes: nodes, edges: edges, cost: { alley: 1.1, join: 1.2 } });
  S.nav = { nodes: nodes.length, edges: edges.length, bodies: navs.map(function (n) { return n.bodies(); }) };
  plans.forEach(function (p) {
    var TS = T.towns[p.R.town], X = S.towns[TS.id]; if (X.pop) return; var t1 = Date.now();
    X.pop = RH.simPeople(TS, X.places.places);
    X.econ = RH.simEconomy(TS, X.places.places);
    X.items = RH.simHouseholds(TS, X.places.places, X.econ.foods);
    X.ms.people = Date.now() - t1;
  });
  S.trade = RH.simTrade ? RH.simTrade() : null;   /* the isle's canoe line (its 47); a host without one has none (S2-C15) */
  S.build = RH.simBuild();   /* the empty lots and upkeep (47b), before the money opens the lots' accounts */
  S.crime = RH.simCrime();   /* crime and punishment (47c), after everyone is placed */
  S.yards = RH.expYards ? RH.expYards() : null;   /* the canoe sheds' canoes of the islands' goods (47x), before the money prices them and opens their accounts */
  S.money = RH.simMoney();   /* the accounts (47m: money's M0), after the crime's guild */
  S.unrest = RH.simUnrest();   /* unrest from the happiness pool (47u: PLAN-MONEY.md M6) */
  S.refugees = RH.simRefugees ? RH.simRefugees() : null;   /* the camps and the weekly ship (47r), after the money's accounts */
  S.founding = RH.simFound ? RH.simFound() : null;   /* the farming camps the towns' refugees found, and the hamlets they become (47f) */
  S.expeditions = RH.simExpeditions ? RH.simExpeditions() : null;   /* the camps by boat to the other isles (47x) */
  S.problems = S.problems.concat(SIM.check());
  S.ms.declare = Date.now() - t0;
  return S;
};
/* the world run a minute at a time, as the clock would: its day, hour and motion seconds (never twice for a minute) */
RH.simRun = function (minutes, each) {
  var C = RH.SIM.clock, spm = RH.TUNE.sim.clock.secPerMinute;
  for (var i = 0; i < minutes; i++) { C.m++; C.day = Math.floor(C.m / 1440); C.hour = (C.m % 1440 + 0.5) / 60; C.t += spm; SIM.step(); if (each) each(C.m); }
  return C.m;
};
/* a world day from the clock's start (verify.py's): run up to start + 1440 minutes, once */
RH.simDay = function () { var C = RH.SIM.clock, end = RH.TUNE.sim.clock.start + 1440; return C.m < end ? RH.simRun(end - C.m) : C.m; };
});
