/* ==================== core/camp 54 (opt-in): the Red-Chalk Reivers (BF-04), their lie-up row (plain data, [G data]) ==================== */
/* kits/highlands/PLAN-REIVERS.md R3 and section 8; core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md BF-04. OPT-IN: sits in
   core/camp/outlaws/ (as the Glass-Eaters' 53 and core/camp/fellgang/) so no page changes bytes unless its build lists this
   file after 10-camp-cultures.js and 50-camp-outlaw.js (the Reivers page, kits/highlands build.py --reivers, does).
   Registers at load:
     KCAMP.CULTURES.reivers   a lie-up of 12 to 30: an unpaid Free-Clan company's detachment on a road leg, camped like the
                              army it was (a corporal's tent, the company's tents in the brokn dress, the mess fire, a picket
                              line) with the yield cairn on the road, where a traveller who yields is spared. The keys are
                              drawn by kits/highlands 88s (RVCODE: KCAMP.reivers.PIECES gives the kind of each key); the
                              pending boxes are those pieces' lots. For KCAMP.outlawCamp (lookouts, a hidden site)
     KCAMP.reivers.PIECES     key -> RVCODE kind and its options
   The HQ is KCAMP.outlawHQ filled by kits/highlands 88u (RVHOLD.hold), which needs nothing here. */
(function () {
  'use strict';
  if (typeof KCAMP === 'undefined' || !KCAMP.CULTURES) throw new Error('core/camp/outlaws/54: load core/camp 10 first');

  KCAMP.CULTURES.reivers = {
    kind: function (k) {
      if (k === 'rv_tent_corporal') return 'chief';
      if (k === 'rv_tent') return 'sleep';
      if (k === 'rv_kitchen') return 'council';         /* the mess fire: the corporal's and the company's, as in the field */
      if (k === 'rv_yield') return 'trade';             /* the yield cairn on the road: the toll is taken there */
      if (k === 'rv_picket') return 'pen';
      return null;
    },
    households: {rv_tent_corporal: 1},
    household: [1, 1], chiefHousehold: [1, 2], sleepers: [5, 7],   /* a company tent sleeps a file of five to seven (guess) */
    work: {rv_kitchen: {role: 'cook', n: 1}, rv_picket: {role: 'horseboy', n: 1}, rv_yield: {role: 'tollman', n: 1}},
    elderShare: 0, mountsPer: 0.4, wind: [0.7071, 0.7071], formation: 'horseshoe',   /* open toward the road leg; no families (PLAN-REIVERS.md question 9) */
    band: [12, 30], idle: [['raider', 0.7], ['scout', 0.3]],
    program: {tents: [{key: 'rv_tent_corporal', n: 1}, {key: 'rv_tent', n: 4}, {key: 'rv_kitchen', n: 1}, {key: 'rv_yield', n: 1}],
              pens: [{key: 'rv_picket', n: 1}]},
    pending: {
      rv_tent_corporal: {w: 7.4, d: 4.4, h: 3, what: 'the corporal\'s tent (brokn dress, the company\'s fir reversed on its pennant)'},
      rv_tent: {w: 5.6, d: 4.4, h: 2.6, what: 'a company tent in the brokn dress: greased wool, the clan sett cut off'},
      rv_kitchen: {w: 3.2, d: 4.4, h: 1.8, what: 'the mess fire: a turf-banked hearth, the kettle on its crane'},
      rv_yield: {w: 5.4, d: 2.4, h: 2.2, what: 'the yield cairn on the road, chalked'},
      rv_picket: {w: 11, d: 3, h: 1.4, what: 'a picket line for the mounts'}
    }
  };
  KCAMP.reivers = {
    PIECES: {rv_tent_corporal: {kind: 'tent', o: {len: 6}}, rv_tent: {kind: 'tent', o: {len: 4.2}}, rv_kitchen: {kind: 'kitchen', o: {}},
             rv_yield: {kind: 'yield', o: {}}, rv_picket: {kind: 'picket', o: {len: 10}}}
  };
})();
if (typeof module !== 'undefined') module.exports = KCAMP.CULTURES.reivers;
