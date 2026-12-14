/* ==================== core/camp 57 (opt-in): the herd ledger, a mounted band's beasts as a standing herd (plain data, [G data]) ==================== */
/* kits/eastern-abyssal/PLAN-IFRILEN.md step IF1 (BF-14 the Ifrilen; the owner, 2026-12-14: mounts as a real feature). OPT-IN:
   it sits in core/camp/herd/ so no page changes bytes unless its build lists this file after core/camp 50-camp-beasts.js.
   Generic for any mounted band (lizards, horses, raptors): the band's riders and a beasts table give the herd it must keep
   standing, by class, to stay mounted year after year: the beasts ridden and their remounts, the pack train, the breeding
   stock, the young by year up to the age they are broken to the saddle, the yearly birth or hatch, and what is left over to
   sell; the feed a day (KCAMP.appetite, 50-camp-beasts.js) and the pen area each beast needs from its own footprint.

     KCAMP.herd(T, o) -> {kind, riders, classes {ridden, remounts, pack, breeding, young [y1 ... y(break-1)], great},
                          penned (every head in a pen: all but the yearly clutch in the hatchery), head (penned),
                          births (a year), clutches (a year), replace (mature beasts lost a year), surplus (broken beasts a
                          year over the replacement: sold or stolen back), feed {good: kg a day}, pen {area (m2), stalls
                          [{cls, kind, n, each (m2)}]}, hatchery {clutches, area (m2)} | null, faults []}
       T    a culture's beasts table, 50-camp-beasts.js's shape, each row with what the ledger reads:
            rows[kind] = {mass (kg), diet, pack, pace, mount?, foot {l, w} (m, the beast's length and width),
                          breed? {breakAge (years: broken to the saddle in this year), life (years), litter (young a
                          breeding female gives a year: a clutch of eggs, a foal), survive (share of the born alive at a
                          year), yearly (share of the young that live through each later year), eggs? (true: laid in a
                          hatchery, not born in the pens)}}
            appetite, eats, lowG as 50-camp-beasts.js; T.clear (m of space round a stall's beast, default 0.8)
       o    {riders, kind (the ridden row), remounts (a rider, default 0.5), pack {kind, per (riders a pack beast, default 6)},
             breeding (the breeding females kept; default the fewest that replace the herd's losses, times o.breedSpare),
             breedSpare (default 1.5), great {kind, n} (a few beasts of another row: a chief's), nest (m2 a clutch takes in
             the hatchery, default 2.5)}
   Rules (each fault a plain string on .faults, the first as .error):
     - the breeding stock gives at least the young that replace the ridden, remount and breeding beasts' losses (a herd
       short of breeding stock dwindles: 'breeding');
     - every penned beast has a stall of its footprint plus clearance (KCAMP.herd.check(rec, T) recomputes it).
   Every number is a pure function of the table and o: no draws, no state. */
(function () {
  'use strict';
  if (typeof KCAMP === 'undefined' || typeof KCAMP.appetite !== 'function') throw new Error('core/camp/herd/57: load core/camp 50-camp-beasts.js first');
  var num = function (x, d) { return x == null ? d : x; };
  var stallOf = function (T, kind, scale) {
    var R = T.rows[kind], f = (R && R.foot) || {l: 2, w: 1}, c = num(T.clear, 0.8), k = num(scale, 1);
    return (f.l * k + 2 * c) * (f.w * k + 2 * c);
  };
  var feedOf = function (T, kind, n, massShare) {
    var A = KCAMP.appetite(T, kind), out = {};
    Object.keys(A).forEach(function (g) { out[g] = A[g] * n * Math.pow(num(massShare, 1), 0.75); });
    return out;
  };
  var addTo = function (acc, add) { Object.keys(add).forEach(function (g) { acc[g] = (acc[g] || 0) + add[g]; }); };

  KCAMP.herd = function (T, o) {
    var kind = o.kind, R = T.rows[kind], faults = [];
    if (!R) return {kind: kind, faults: ['no beasts row ' + kind], error: 'no beasts row ' + kind};
    var B = R.breed || {}, riders = num(o.riders, 0), brk = num(B.breakAge, 1), life = num(B.life, 20);
    var ridden = riders, remounts = Math.round(riders * num(o.remounts, 0.5));
    var P = o.pack, pack = P && T.rows[P.kind] ? Math.ceil(riders / num(P.per, 6)) : 0;
    /* the losses a year: a broken beast works from breakAge to the end of its life */
    var work = Math.max(1, life - brk);
    var reach = num(B.survive, 0.5) * Math.pow(num(B.yearly, 0.9), Math.max(0, brk - 1));   /* born -> broken: a year to the first count, then brk - 1 years more */
    var litter = num(B.litter, 1);
    var needBreeding = function (adults) { return Math.ceil(adults / work / reach / litter); };
    var base = ridden + remounts;
    var minB = needBreeding(base), breeding = o.breeding != null ? o.breeding : Math.ceil(minB * num(o.breedSpare, 1.5));
    /* the breeding females are mature beasts too: they are replaced from the same young */
    for (var i = 0; i < 8 && needBreeding(base + breeding) > breeding && o.breeding == null; i++) breeding = Math.ceil(needBreeding(base + breeding) * num(o.breedSpare, 1.5));
    var births = breeding * litter, replace = (base + breeding) / work;
    var young = [], y = births * num(B.survive, 0.5);
    for (var a = 1; a < brk; a++) { young.push(Math.round(y)); y *= num(B.yearly, 0.9); }
    var broken = births * reach;                            /* broken to the saddle a year (unrounded: the year classes are rounded heads) */
    if (broken + 1e-9 < replace) faults.push('breeding: ' + breeding + ' breeding females bring ' + broken.toFixed(1) + ' to the saddle a year, the herd loses ' + replace.toFixed(1));
    var G = o.great && T.rows[o.great.kind] ? o.great : null, great = G ? G.n : 0;
    var stalls = [
      {cls: 'ridden', kind: kind, n: ridden, each: stallOf(T, kind)},
      {cls: 'remounts', kind: kind, n: remounts, each: stallOf(T, kind)},
      {cls: 'breeding', kind: kind, n: breeding, each: stallOf(T, kind)}
    ];
    young.forEach(function (n, k) { stalls.push({cls: 'young' + (k + 1), kind: kind, n: n, each: stallOf(T, kind, (k + 1) / brk)}); });
    if (pack) stalls.push({cls: 'pack', kind: P.kind, n: pack, each: stallOf(T, P.kind)});
    if (great) stalls.push({cls: 'great', kind: G.kind, n: great, each: stallOf(T, G.kind)});
    var area = 0, penned = 0, feed = {};
    stalls.forEach(function (s) {
      area += s.n * s.each; penned += s.n;
      var share = /^young/.test(s.cls) ? Math.pow(Number(s.cls.slice(5)) / brk, 3) : 1;   /* a young beast's mass: its length cubed */
      addTo(feed, feedOf(T, s.kind, s.n, share));
    });
    Object.keys(feed).forEach(function (g) { feed[g] = Math.round(feed[g] * 10) / 10; });
    var hatch = B.eggs ? {clutches: breeding, area: breeding * num(o.nest, 2.5)} : null;
    var rec = {kind: kind, riders: riders,
               classes: {ridden: ridden, remounts: remounts, pack: pack, breeding: breeding, young: young, great: great},
               penned: penned, head: penned, births: births, clutches: B.eggs ? breeding : 0, replace: Math.round(replace * 10) / 10,
               surplus: Math.max(0, Math.round((broken - replace) * 10) / 10), feed: feed,
               pen: {area: Math.round(area), stalls: stalls}, hatchery: hatch, faults: faults};
    if (faults.length) rec.error = faults[0];
    return rec;
  };
  /* the pens rule: every penned beast has a stall of its own footprint plus clearance */
  KCAMP.herd.check = function (rec, T) {
    var f = [], need = 0;
    (rec.pen.stalls || []).forEach(function (s) {
      var brk = (b => b == null ? 1 : b)((T.rows[rec.kind].breed || {}).breakAge), k = /^young/.test(s.cls) ? Number(s.cls.slice(5)) / brk : 1;
      need += s.n * stallOf(T, s.kind, k);
    });
    if (rec.pen.area + 0.5 < need) f.push('pens: ' + rec.pen.area + ' m2 for beasts whose stalls need ' + Math.round(need));
    return f.concat(rec.faults || []);
  };
  KCAMP.herd.stall = stallOf;
})();
