/* ==================== core/camp 59 (opt-in): the Ifrilen ride: night pace, the lake, stolen clutches, the stages (plain data, [G data]) ==================== */
/* kits/eastern-abyssal/PLAN-IFRILEN.md IF5; core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md BF-14. OPT-IN beside 58: it loads after
   core/camp 55-camp-raid.js and core/camp/outlaws/58-camp-ifrilen.js and changes no other band's numbers. Pure functions of their
   arguments: no draws, no three.js, no DOM. A host (the region host's raid loop, core/region/52-region-raid.js's shape) calls them
   round KCAMP.raidChase and KCAMP.raidCarry:
     KCAMP.ifrilenRide.NIGHT          the riding night {dusk, dawn} (minutes of the day; 19:00 to 05:00: guess): the Ifrilen ride
                                      only in it and lie up by day in wet shade (a lizard overheats on the floor at noon)
     KCAMP.ifrilenRide.ride(km, at, o)  a ride of km that moves only by night at the column's pace: {arrive (minute), nights, legs
                                      [[from, to, km]]}. o.kind (the slowest beast ridden or driven, 'riding-lizard'), o.kmh
                                      (else the beast's pace km a night / the night's hours)
     KCAMP.ifrilenRide.paceDay(driven) the column's km a day: one night's ride of its slowest kind (the riding lizard 45 km; a
                                      driven pack lizard 25); what KCAMP.raidChase takes as r.paceDay
     KCAMP.ifrilenRide.chase(r, o)    KCAMP.raidChase at the night pace, with the lake rule: o.lake {km: how far along the
                                      column's road home the salt lake's shore is} ends the chase at the shore unless the chasers
                                      swim (o.swims: Geomancer lizard patrols do; horse and ghaunt-ox do not): the riding lizard
                                      swims, so a column that reaches the shore first is away. o.lingerH defaults to 1 (raidChase's 6 is a herd being
                                      rounded up). The column's pace is one night's ride a day, spread over the day (raidChase's
                                      model): the first night's lead is understated, a known simplification. Returns raidChase's record and
                                      {escaped: 'lake' | 'home' | null, shoreKm}; null where raidChase gives null
     KCAMP.ifrilenRide.EGG            the egg and its basket (an egg 0.5 kg; a basket of 12 in warm sand, 9 kg, 0.025 m3: guess),
                                      the good 'lizard-eggs' and its bulk density for the CARGO rule
     KCAMP.ifrilenRide.clutchTake(yard, o)  what a raid on a stable yard's hatchery takes: whole clutches (never a clutch split),
                                      at most o.share (0.5) of them and never the last o.keep (1): {clutches, eggs, baskets, kg,
                                      unitKg} (unitKg for KCAMP.raidCarry: an egg with its share of basket and sand)
     KCAMP.ifrilenRide.eggsAlive(eggs, nights, o)  the eggs that live a ride home: o.warmNights (2) in the sand basket lose none,
                                      each night after kills o.loss (0.25) of what is left (guess)
     KCAMP.ifrilenRide.hatch(eggs, o) the hatchlings the eggs give at the Clutch (the beast's breed.survive, 0.5): the herd's
                                      first young class grows by them
     KCAMP.ifrilenRide.STAGES         the band's stages for KCAMP.outlawHQ (o.stages): foothold, established, surge, shattered,
                                      and 'commissioned' [80, 120]: the band taken on as Tabisti lancers
     KCAMP.ifrilenRide.next(stage, ev) the stage after an event: 'won' steps up (foothold, established, surge), 'broken' is
                                      'shattered', 'commission' is 'commissioned' only from established or surge and only when
                                      ev.unmasked (the Ostler named: the lords will not sign with a band whose boss is hidden);
                                      shattered and commissioned are ends. Unknown events leave the stage
     KCAMP.ifrilenRide.hq(o)          KCAMP.ifrilen.hq with the stages; a commissioned HQ keeps every slot but the toll (the
                                      tribute slot is absent: the lords pay the lancers, the Frill Toll is lifted)
   Numbers marked (guess) are first guesses, to be tuned when the band is laid on its ground (IF7). */
(function () {
  'use strict';
  if (typeof KCAMP === 'undefined' || typeof KCAMP.raidChase !== 'function' || !KCAMP.ifrilen) {
    throw new Error('core/camp/outlaws/59: load core/camp 55-camp-raid.js and core/camp/outlaws/58-camp-ifrilen.js first');
  }
  var D = function (x, d) { return x == null ? d : x; };
  var I = KCAMP.ifrilen, DAY = 1440;

  var NIGHT = {dusk: 19 * 60, dawn: 5 * 60};
  var nightMin = function () { return (NIGHT.dawn - NIGHT.dusk + DAY) % DAY; };
  var dark = function (m) { var t = ((m % DAY) + DAY) % DAY; return t >= NIGHT.dusk || t < NIGHT.dawn; };
  /* the next minute at or after m when the night begins (m itself when it is dark) */
  var nextDark = function (m) {
    if (dark(m)) return m;
    var t = ((m % DAY) + DAY) % DAY;
    return m + (NIGHT.dusk - t);
  };
  var nightEnd = function (m) {   /* the dawn that ends the night m is in */
    var t = ((m % DAY) + DAY) % DAY;
    return t >= NIGHT.dusk ? m + (DAY - t) + NIGHT.dawn : m + (NIGHT.dawn - t);
  };
  var paceOf = function (kind) { var B = I.BEASTS.rows[kind]; return B ? B.pace : I.BEASTS.rows['riding-lizard'].pace; };

  var paceDay = function (driven) {
    var p = paceOf('riding-lizard');
    Object.keys(driven || {}).forEach(function (k) { if (D(driven[k], 0) > 0 && I.BEASTS.rows[k]) p = Math.min(p, paceOf(k)); });
    return p;
  };

  var ride = function (km, at, o) {
    o = o || {};
    var kmh = D(o.kmh, paceOf(D(o.kind, 'riding-lizard')) / (nightMin() / 60));
    var left = Math.max(0, km), m = D(at, 0), legs = [], nights = 0, guard = 0;
    while (left > 1e-9 && guard++ < 10000) {
      m = nextDark(m);
      var end = nightEnd(m), can = (end - m) / 60 * kmh, go = Math.min(left, can);
      var to = m + go / kmh * 60;
      legs.push([Math.round(m), Math.round(to), +go.toFixed(2)]);
      nights++; left -= go; m = left > 1e-9 ? end : to;
    }
    return {arrive: Math.round(m), nights: nights, legs: legs};
  };

  var chase = function (r, o) {
    o = Object.assign({lingerH: 1}, o || {});   /* they strike and ride the same night: no six hours rounding up a herd */
    var rr = Object.assign({}, r, {paceDay: D(r.paceDay, paceDay(r.driven))});
    var full = KCAMP.raidChase(rr, o);
    if (!full) return null;
    var lake = o.lake && o.lake.km != null && !o.swims ? Math.max(0, o.lake.km) : null;
    if (lake == null || lake >= full.homeKm) { full.escaped = full.catch ? null : 'home'; full.shoreKm = lake; return full; }
    /* the chase ends at the shore: run it again with the shore as the column's home */
    var short = KCAMP.raidChase(Object.assign({}, rr, {homeKm: lake}), o);
    short.homeKm = full.homeKm; short.home = full.home;
    short.escaped = short.catch ? null : 'lake'; short.shoreKm = lake;
    return short;
  };

  var EGG = {good: 'lizard-eggs', kg: 0.5, basket: {eggs: 12, kg: 9, m3: 0.025}, litter: I.BEASTS.rows['riding-lizard'].breed.litter};
  EGG.density = +(EGG.basket.kg / EGG.basket.m3).toFixed(1);   /* 360 kg/m3: eggs packed in warm sand */
  EGG.unitKg = +(EGG.basket.kg / EGG.basket.eggs).toFixed(3);  /* 0.75 kg an egg, with its share of basket and sand */

  var clutchTake = function (yard, o) {
    o = o || {};
    var have = Math.max(0, Math.floor(D(yard && yard.clutches, 0))), per = D(yard && yard.eggsPer, EGG.litter);
    var n = Math.max(0, Math.min(Math.floor(have * D(o.share, 0.5)), have - D(o.keep, 1)));
    if (n === 0 && have > D(o.keep, 1)) n = 1;
    var eggs = n * per, baskets = Math.ceil(eggs / EGG.basket.eggs);
    return {clutches: n, eggs: eggs, baskets: baskets, kg: +(eggs * EGG.unitKg).toFixed(2), unitKg: EGG.unitKg, good: EGG.good};
  };

  var eggsAlive = function (eggs, nights, o) {
    o = o || {};
    var e = Math.max(0, eggs), over = Math.max(0, Math.ceil(D(nights, 0)) - D(o.warmNights, 2));
    for (var i = 0; i < over; i++) e = Math.floor(e * (1 - D(o.loss, 0.25)));
    return e;
  };

  var hatch = function (eggs, o) {
    var B = I.BEASTS.rows[D(o && o.kind, 'riding-lizard')].breed;
    return Math.floor(Math.max(0, eggs) * D(B.survive, 0.5));
  };

  var STAGES = {foothold: [60, 80], established: [80, 120], surge: [120, 150], shattered: [0, 0], commissioned: [80, 120]};
  var UP = {foothold: 'established', established: 'surge', surge: 'surge'};
  var next = function (stage, ev) {
    var e = typeof ev === 'string' ? {kind: ev} : (ev || {});
    if (stage === 'shattered' || stage === 'commissioned') return stage;
    if (e.kind === 'broken') return 'shattered';
    if (e.kind === 'won') return UP[stage] || stage;
    if (e.kind === 'commission') return (stage === 'established' || stage === 'surge') && e.unmasked ? 'commissioned' : stage;
    return stage;
  };

  var hq = function (o) {
    o = o || {};
    var p = Object.assign({}, o, {stages: Object.assign({}, STAGES, o.stages || {})});
    if (o.stage === 'commissioned') {
      p.absent = Object.assign({}, I.ABSENT, o.absent || {}, {tribute: 'commissioned: the Frill Toll is lifted, the Tabisti lords pay the lancers'});
    }
    return I.hq(p);
  };

  KCAMP.ifrilenRide = {NIGHT: NIGHT, dark: dark, ride: ride, paceDay: paceDay, chase: chase, EGG: EGG, clutchTake: clutchTake,
                       eggsAlive: eggsAlive, hatch: hatch, STAGES: STAGES, next: next, hq: hq};
})();
