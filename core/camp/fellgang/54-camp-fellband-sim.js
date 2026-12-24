/* ==================== core/camp 54 (opt-in): the Fellgang raider bands in the sim (plain data, [G data]) ==================== */
/* kits/tungang/PLAN-FELLBANDS.md FB4 (the owner's defaults, 2026-12-14). Each band is its own faction: its own stance toward
   the player, its own targets by the house web, its own store at the fire. Raids themselves are KCAMP.raids ventures
   (66-camp-raid.js): this file gives a band's numbers to them and keeps the band's own state. Load after 53-camp-fellband.js.

     KCAMP.fellBandSim.targets(band, o)    the band's targets in season o.season ('winter' | 'summer'; none: all), each {id, kind,
                                           weight, ffiwd, mara}: a mara house never, an ffiwd house first (weight x ffiwd), a
                                           kin band raided for beasts and trophies, not stores (carry)
     .raidSpec(band, o)                    {targets: {id: {militia, walls, loot, carry}}, caps} for KCAMP.raids
     .state(band, o)                       the band's books: {id, stage, store {good: kg}, shared (the year of the last Share-out),
                                           term (a settlement's end day), out (the day it was put out)}
     .take(st, goods, day)                 spoils into the fire's store (they stay there)
     .shareOut(st, day)                    in autumn (TUNE.autumn, day of the year), once a year: the store moves to the pueblo's
                                           books by show of hands -> {moved {good: kg} | null, hands}
     .settle(st, o)                        {payer, silver, days, day}: a polity pays the band to stand down; the fire is banked
     .canRaid(st, day)                     false while settled (until the term ends: then out again) or put out
     .putOut(st, day), .relight(st, day)   a punitive expedition puts the fire out; a new Boast relights it (lit) after
                                           TUNE.relightDays
     .stance(band), .withToken(sd, token)  stance per band: hostile to start; the band's own token makes a pass holder
     .challenge(band)                      true when the bigun's failed Boasts outnumber those made good: a challenge at the fire
     .TUNE
   Day numbers are days since the world began; the day of the year is day mod 360 (the sim's year, guess). */
(function () {
  'use strict';
  if (typeof KCAMP === 'undefined' || typeof KCAMP.fellBand !== 'function') throw new Error('core/camp/fellgang/54: load 53-camp-fellband.js first');
  var TUNE = {
    year: 360, autumn: [255, 345],           /* the Share-out's window, days of the year (guess) */
    ffiwd: 3, house: 1.5, band: 1, road: 2, caravan: 2.5, camp: 1,   /* target weights (guess) */
    relightDays: 60,                         /* a put-out band's Boast after this many days (guess) */
    militia: {road: 0.02, caravan: 0.12, camp: 0.1, band: 0.12, house: 0.1},
    walls: {road: 1, caravan: 1, camp: 1, band: 1.6, house: 1.6}
  };
  var inSeason = function (t, s) { return !s || !t.season || t.season === 'all' || t.season === s; };

  var targets = function (b, o) {
    o = o || {};
    var mara = b.mara || [], ffiwd = b.ffiwd || [];
    return (b.targets || []).filter(function (t) { return mara.indexOf(t.id) < 0 && inSeason(t, o.season); }).map(function (t) {
      var f = ffiwd.indexOf(t.id) >= 0, w = (TUNE[t.kind] == null ? 1 : TUNE[t.kind]) * (f ? TUNE.ffiwd : 1);
      return {id: t.id, kind: t.kind, weight: w, ffiwd: f, mara: false, carry: t.kind !== 'band'};
    }).sort(function (a, z) { return (z.ffiwd - a.ffiwd) || (z.weight - a.weight) || (a.id < z.id ? -1 : 1); });
  };

  var raidSpec = function (b, o) {
    var T = {};
    targets(b, o).forEach(function (t) {
      T[t.id] = {militia: TUNE.militia[t.kind] == null ? 0.08 : TUNE.militia[t.kind], walls: TUNE.walls[t.kind] == null ? 1 : TUNE.walls[t.kind],
                 loot: t.carry ? ['salt', 'grain', 'silver', 'ice', 'cloth', 'metal'] : ['trophies'], carry: t.carry, weight: t.weight};
    });
    /* the Crag Drove says the sim's own rule aloud: never the last beasts of a kind (KCAMP.raidDrive keeps 2; it keeps 3) */
    var caps = {};
    if (b.code && b.code.sign && b.code.sign.id === 'never-take-the-last-beast') caps.keep = 3;
    return {targets: T, caps: caps};
  };

  var state = function (b, o) {
    return {id: b.id, band: b.id, stage: (o && o.stage) || b.stage || 'out', store: {}, shared: null, term: null, out: null, payer: null};
  };
  var take = function (st, goods, day) {
    Object.keys(goods || {}).sort().forEach(function (g) { st.store[g] = (st.store[g] || 0) + goods[g]; });
    st.last = day;
    return st;
  };
  var shareOut = function (st, day) {
    var y = Math.floor(day / TUNE.year), d = day - y * TUNE.year;
    if (d < TUNE.autumn[0] || d > TUNE.autumn[1] || st.shared === y) return {moved: null, hands: 0};
    var moved = {}, any = false;
    Object.keys(st.store).sort().forEach(function (g) { if (st.store[g] > 0) { moved[g] = st.store[g]; st.store[g] = 0; any = true; } });
    st.shared = y;
    return {moved: any ? moved : null, hands: any ? 1 : 0, year: y};
  };
  var settle = function (st, o) {
    if (!o || !o.payer || !(o.silver > 0) || !(o.days > 0)) return {ok: false, why: 'a settlement needs a payer, silver and a term'};
    if (st.stage === 'put out') return {ok: false, why: 'the fire is out'};
    st.stage = 'settled'; st.term = o.day + o.days; st.payer = o.payer;
    st.store.silver = (st.store.silver || 0) + o.silver;
    return {ok: true, until: st.term};
  };
  var canRaid = function (st, day) {
    if (st.stage === 'settled') {
      if (day < st.term) return false;
      st.stage = 'out'; st.term = null; st.payer = null;
    }
    return st.stage !== 'put out';
  };
  var putOut = function (st, day) { st.stage = 'put out'; st.out = day; st.term = null; return st; };
  var relight = function (st, day) {
    if (st.stage !== 'put out' || day - st.out < TUNE.relightDays) return false;
    st.stage = 'lit'; st.out = null; return true;
  };
  var stance = function (b) { return {band: b.id, start: 'hostile', token: b.token && b.token.id}; };
  var withToken = function (sd, token) { return token && token === sd.token ? 'pass_holder' : sd.start; };
  var challenge = function (b) {
    var d = b.bigun && b.bigun.deeds; if (!d) return false;
    return d[0] - d[1] > d[1];
  };

  KCAMP.fellBandSim = {targets: targets, raidSpec: raidSpec, state: state, take: take, shareOut: shareOut, settle: settle,
                       canRaid: canRaid, putOut: putOut, relight: relight, stance: stance, withToken: withToken, challenge: challenge, TUNE: TUNE};
})();
