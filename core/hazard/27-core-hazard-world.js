// ================================================================= CORE — hazards of the ten Ancient sites: more made traps  [G data]
// openworld/PLAN-ANCIENT-SITES-10.md step A3 (the owner, 2026-12-21: "build the 10 proposed stations"). The traps of the Ward, the
// Cold Stacks, the Candles, the Pens, the Lockup, the Crib and the Long Rail, as presets on kinds core/tags already has (`trap`, `gas`,
// `heat`, `grab`, `drown`, `crush`): no vocabulary is edited, so KHAZ.make checks each like any record. OPT-IN BY INCLUSION: a page
// or a test that does not list this file is unchanged. Needs KHAZ (20-core-hazard.js) loaded first; the sites also take
// 25-core-hazard-ancient.js (sentry, blastDoor, discharge).
//
//   KHAZ.sedate(o)       triage that admits whoever enters: a `trap`, `near` trigger (o.reach m, 10), a cycle whose warn is a chime and
//                        a cyan cross lit on the floor; effects paralysis (sedation). o: {reach, period (8), warn (2), on (1), seed}
//   KHAZ.arrest(o)       a hold that keeps a person for a term: a `grab` (effect hold), `step` trigger; h.hold = {term (s)} is how long
//                        the house keeps them before it lets them go (the Lockup's 30 days, the Ward's gurney). o: {w, d, term, sign, seed}
//   KHAZ.inertFlood(o)   a fire guard: a `gas` (suffocate) that floods a hall when heat comes near a door: `near` trigger, a cycle
//                        with a 20 s warn (the amber strobe and the klaxon), on 120 s. o: {w, h, d, warn, on, seed}
//   KHAZ.flashFire(o)    vapour that catches: a `heat` with a radiant reach, `near` trigger (a flame or a spark), short and fierce.
//                        o: {r (6), reach (10), seed}
//   KHAZ.foamDrone(o)    fire-suppression or restraint foam: a `grab` that smothers (effects hold + suffocate), `near` trigger,
//                        a siren and a beacon its tell. o: {r (12), sign, seed}
//   KHAZ.tideGate(o)     a gallery the tide floods: a `drown` on the semidiurnal cycle (period 44,712 s), a 30 min warn (water in
//                        the gutters and the sluice siren), on 4 h. Two records with one seed flood together. o: {w, h, d, warn, on, offset, seed}
//   KHAZ.lineRestart(o)  an assembly line that starts when power reaches it: a `crush` on a cycle (the conveyor's stations closing),
//                        with h.makes = 'keeper' (what the line finishes: keeper-class bots, never a 9 m mech). o: {w, d, period (45), seed}
//   KHAZ.sledRun(o)      a mass driver's sled along its rail: a `crush` down a long box when a sector fires, warn the capacitors'
//                        whine. o: {len (m, 200), w (4), period (3600), warn (12), seed}
//
// Each returns a plain tags.hazard object; a page or a site record registers it on a core/tags record before it is drawn.
(function(root){
  'use strict';
  var K=root.KHAZ;if(!K)throw new Error('core/hazard/27-core-hazard-world.js: load core/hazard/20-core-hazard.js first');
  var d=function(x,v){return x==null?v:x;};
  var seedOf=function(o){return o.seed==null?null:o.seed;};
  K.sedate=function(o){o=o||{};
    return K.make({kind:'trap',danger:d(o.danger,.5),shape:{type:'cyl',r:d(o.reach,10),h:4},falloff:'none',trigger:{by:'near',reset:d(o.reset,30)},
      effects:[{effect:'paralysis',dose:d(o.dose,5)}],cycle:{period:d(o.period,8),warn:d(o.warn,2),on:d(o.on,1),offset:o.offset},
      tell:{colour:'#40e0ff',fx:'cross',sound:'chime',sign:'a chime, and a cyan cross lit on the floor ahead'},seed:seedOf(o)});};
  K.arrest=function(o){o=o||{};
    var h=K.make({kind:'grab',effect:'hold',danger:d(o.danger,.7),shape:{type:'box',w:d(o.w,3),h:3,d:d(o.d,3)},falloff:'none',
      trigger:{by:'step',reset:d(o.reset,60)},
      tell:{colour:'#40e0ff',fx:'grid',sound:'voice',sign:o.sign||'a voice reads out a charge; the floor lights in a grid'},seed:seedOf(o)});
    h.hold={term:d(o.term,86400)};return h;};
  K.inertFlood=function(o){o=o||{};
    return K.make({kind:'gas',danger:d(o.danger,.95),dose:d(o.dose,1),shape:{type:'box',w:d(o.w,16),h:d(o.h,5),d:d(o.d,16)},falloff:'none',
      trigger:{by:'near',reset:d(o.reset,900)},cycle:{period:d(o.period,600),warn:d(o.warn,20),on:d(o.on,120),offset:o.offset},
      tell:{colour:'#f0a020',fx:'strobe',sound:'klaxon',sign:'fire guard: an amber strobe and a klaxon, then the hall floods'},seed:seedOf(o)});};
  K.flashFire=function(o){o=o||{};
    return K.make({kind:'heat',danger:d(o.danger,.9),dose:d(o.dose,8),shape:{type:'cyl',r:d(o.r,6),h:3},falloff:'smooth',
      trigger:{by:'near',reset:d(o.reset,300)},radiant:{reach:d(o.reach,10),dose:2,danger:.5},
      tell:{colour:'#6080ff',fx:'flicker',sound:'whump',sign:'blue flames lick the vents on still nights; the air smells of lamp oil'},seed:seedOf(o)});};
  K.foamDrone=function(o){o=o||{};
    return K.make({kind:'grab',effect:'hold',danger:d(o.danger,.7),shape:{type:'cyl',r:d(o.r,12),h:6},falloff:'linear',
      trigger:{by:'near',reset:d(o.reset,60)},effects:[{effect:'hold',dose:1},{effect:'suffocate',dose:.4}],
      tell:{colour:'#f0e040',fx:'beacon',sound:'siren',sign:o.sign||'a two-tone siren and a yellow beacon before the foam comes'},seed:seedOf(o)});};
  K.TIDE_PERIOD=44712;
  K.tideGate=function(o){o=o||{};
    return K.make({kind:'drown',danger:d(o.danger,.9),dose:d(o.dose,.5),shape:{type:'box',w:d(o.w,20),h:d(o.h,4),d:d(o.d,6)},falloff:'none',
      cycle:{period:K.TIDE_PERIOD,warn:d(o.warn,1800),ramp:d(o.ramp,1800),on:d(o.on,14400),offset:o.offset},
      tell:{colour:'#3a7090',fx:'water',sound:'siren',sign:'water rising in the gutters and the sluice siren: the flood tide'},seed:seedOf(o)});};
  K.lineRestart=function(o){o=o||{};
    var h=K.make({kind:'crush',danger:d(o.danger,.9),shape:{type:'box',w:d(o.w,40),h:3,d:d(o.d,10)},falloff:'none',
      cycle:{period:d(o.period,45),warn:d(o.warn,4),on:d(o.on,3),offset:o.offset},
      tell:{colour:'#f0c020',fx:'strobe',sound:'horn',sign:'the line\'s horn and its amber lamps before the stations close'},seed:seedOf(o)});
    h.makes='keeper';return h;};
  K.sledRun=function(o){o=o||{};
    return K.make({kind:'crush',danger:1,shape:{type:'box',w:d(o.len,200),h:3,d:d(o.w,4)},falloff:'none',
      cycle:{period:d(o.period,3600),warn:d(o.warn,12),on:d(o.on,2),offset:o.offset},
      tell:{colour:'#80d0ff',fx:'arc',sound:'whine',sign:'the capacitors whine up the rail before a sled runs'},seed:seedOf(o)});};
})(typeof globalThis!=='undefined'?globalThis:this);
