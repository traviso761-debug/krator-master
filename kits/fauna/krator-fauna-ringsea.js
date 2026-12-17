/* ======================================================================
   Krator Fauna: the Ring Sea (kits/fauna/krator-fauna-ringsea.js)
   The creatures of the Ring Sea coast and its isles, drawn in the kit's procedural style. First: the giant sea lion
   (2026-10-12), a rookery animal that hauls out on the shingle and the geyser isles and hunts the shoals.
   Uses the faHj* tube helpers of krator-fauna-hyperjungle.js, so a bundle that takes `ringsea` must also take `hyperjungle`.
   ====================================================================== */
const FA_RS_SEALION = [{ coat: 0x8a5a2a, belly: 0xb88a52, mane: 0x6a3e1c }, { coat: 0xa88454, belly: 0xd0b078, mane: 0xa88454 }, { coat: 0x3a2a20, belly: 0x5a4434, mane: 0x2a1c14 }];
ANIMAL({
  key: 'giant-sea-lion', name: 'Giant sea lion', group: 'ringsea',
  tags: { biomes: ['ringsea'], koppen: ['Af', 'Am', 'Aw'], aridity: ['humid', 'subhumid'], climate: ['tropic', 'hypertropic'], riparian: 'riparian', abyssal: false,
    domestic: false, herdedBy: [], diet: 'carnivore', feeding: 'predator', activity: 'diurnal', temperament: 'defensive',
    habitat: ['water', 'shallows', 'rock'], locomotion: ['swims', 'walks'] },
  size: { length: 4.2, height: 1.85 },
  source: [{ build: 'kits/fauna', file: 'krator-fauna-ringsea.js', lines: '-', note: 'first drawn here (2026-10-12): the Ring Sea\'s eared seal, a bull the size of a boat; harems haul out on the shingle and the geyser isles, and the bulls roar and fight at the water\'s edge' }],
  traits: { edible: true, milkable: false, tameable: false, rideable: false, draught: false, eggs: false },
  yields: { meat: { amount: 600, note: 'dark and oily: eaten fresh by the islanders, the rest rendered' }, hide: { amount: 1, hideM2: 7, note: 'thick, supple: boats\' skins, boots, drum heads' },
    ivory: { amount: 0.4, note: 'the bull\'s canines' } },
  life: { maturity: 6, lifespan: 28, litter: 1, gestation: 350, note: 'one pup a year, born on the rookery; a bull holds a beach of twenty cows' },
  variants: 3, variantNames: ['bull, golden-brown, maned', 'cow, tan', 'old bull, dark'],
  w: 1.95, d: 4.2, h: 1.85,
  data: { mass: 1200, legs: 4, speed: { walk: 0.9, run: 3.5 }, gait: { type: 'quadruped', stance: 'plantigrade', pattern: 'amble', runPattern: 'amble', freq: 0.9, stride: 0.5 }, swim: { freq: 0.6, amp: 0.18, axis: 'x' }, grazePitch: 0.2,
    herd: 'a rookery: one bull and twenty cows on a beach, the young bulls in a bachelor raft off it', fleeDistance: 6, aggression: 0.5,
    idle: { headYaw: 0.35, headPitch: 0.1, tailYaw: 0.05 },
    schedule: ['REST', 'REST', 'REST', 'REST', 'REST', 'SWIM', 'HUNT', 'HUNT', 'HUNT', 'SWIM', 'SWIM', 'REST', 'REST', 'REST', 'REST', 'SWIM', 'HUNT', 'HUNT', 'SWIM', 'REST', 'REST', 'REST', 'REST', 'REST'], scheduleNote: 'HUNT: the shoals off the coast; REST: hauled out in the sun' },
  build: function (A) {
    const C = FA_RS_SEALION[A.variant] || FA_RS_SEALION[0], S = A.S, bull = A.variant !== 1, mix = faHiMix, R = rows => rows.map(r => r.map(x => x * S));
    const sleek = (t, a) => mix(C.coat, C.belly, faHjSm(0.1, -0.7, Math.cos(a)) * 0.9);
    /* the body: a thick torpedo, deepest at the shoulders, tapering to the hips; the neck a heavy column */
    faHjRows(A, 'sleek', R([[0, .46, -1.55, .05, .06], [0, .5, -1.2, .26, .3], [0, .62, -.5, .46, .44], [0, .72, .3, .54, .5], [0, .86, .85, .44, .48], [0, 1.12, 1.2, .32, .36], [0, 1.44, 1.42, .25, .28]]), 18, 20, null, { round: [0.05, 0], colf: sleek });
    if (bull) faHjRows(A, 'shag', R([[0, 1.0, 1.0, .38, .42], [0, 1.22, 1.22, .38, .42], [0, 1.42, 1.38, .32, .36]]), 8, 18, mix(C.mane, C.coat, 0.2), { shag: [0.18, 6], round: [0.15, 0.2] });   /* the bull's mane */
    A.part('head', [0, 1.45 * S, 1.4 * S], () => {
      faHjRows(A, 'sleek', R([[0, 1.5, 1.34, .24, .26], [0, 1.54, 1.62, .2, .2], [0, 1.49, 1.86, .13, .115], [0, 1.46, 2.0, .085, .076]]), 12, 16, null, { round: [0, 0.12], colf: sleek });
      A.ellip('skin', 0, 1.475 * S, 2.03 * S, .058 * S, .042 * S, .038 * S, 0x1a1210, { seg: 8 });                      /* the nose */
      A.part('jaw', [0, 1.41 * S, 1.64 * S], () => {
        faHjRows(A, 'sleek', R([[0, 1.41, 1.62, .135, .072], [0, 1.39, 1.82, .105, .058], [0, 1.385, 1.98, .068, .042]]), 6, 10, mix(C.coat, C.belly, 0.45), { round: [0.05, 0.2] });
        A.ellip('mouth', 0, 1.418 * S, 1.82 * S, .082 * S, .016 * S, .14 * S, 0x8e3a42, { seg: 7 });
        for (const s of [-1, 1]) A.cone('horn', [s * .045 * S, 1.40 * S, 1.92 * S], [s * .048 * S, 1.455 * S, 1.935 * S], .01 * S, .003 * S, 0xe8e0c0, 4);
      });
      for (const s of [-1, 1]) {
        A.ellip('mouth', s * .022 * S, 1.48 * S, 2.062 * S, .01 * S, .013 * S, .009 * S, 0x080606, { seg: 5 });
        A.ellip('sleek', s * .152 * S, 1.642 * S, 1.72 * S, .03 * S, .014 * S, .034 * S, C.coat, { seg: 6 });            /* upper lid */
        A.ellip('sleek', s * .154 * S, 1.598 * S, 1.72 * S, .028 * S, .011 * S, .032 * S, mix(C.coat, 0x1a1210, .35), { seg: 6 });
        A.ellip('eye', s * .16 * S, 1.62 * S, 1.72 * S, .027 * S, .028 * S, .028 * S, 0x22140c, { seg: 8 });
        A.ellip('eye', s * .18 * S, 1.622 * S, 1.728 * S, .01 * S, .014 * S, .014 * S, 0x060504, { seg: 5 });
        A.ellip('eye', s * .184 * S, 1.63 * S, 1.734 * S, .004 * S, .004 * S, .004 * S, 0xf6f2e8, { seg: 4 });
        A.part(s > 0 ? 'earL' : 'earR', [s * .155 * S, 1.63 * S, 1.48 * S], () => {
          A.ellip('skin', s * .185 * S, 1.67 * S, 1.47 * S, .032 * S, .058 * S, .03 * S, mix(C.coat, 0x1a1210, .32), { seg: 6, rz: -s * 0.38 }); /* rolled otariid pinnae */
        });
        for (let k = 0; k < 6; k++) { const z = 1.82 + k * 0.025, y = 1.45 - (k % 3) * 0.015; A.cone('hair', [s * .055 * S, y * S, z * S], [s * .29 * S, (y - 0.04 - k * 0.012) * S, (z + .08) * S], .004 * S, .001 * S, 0xe8e0c8, 3); }   /* the whiskers */
        A.cone('horn', [s * .052 * S, 1.43 * S, 1.91 * S], [s * .056 * S, 1.365 * S, 1.935 * S], .012 * S, .003 * S, 0xe8e0c0, 4);                  /* upper canine */
      }
    });
    A.part('tail', [0, .48 * S, -1.48 * S], () => A.cone('sleek', [0, .48 * S, -1.48 * S], [0, .44 * S, -1.69 * S], .055 * S, .02 * S, C.coat, 6));
    /* the fore-flippers: long plantigrade paddles socketed into the shoulder; the hind-flippers trail back on the ground with five toe lobes */
    for (let i = 0; i < 4; i++) {
      const s = (i & 1) ? -1 : 1, hind = i >> 1;
      const rows = hind ? [[s * .13, .38, -1.22, .14, .14], [s * .23, .18, -1.68, .12, .055], [s * .33, .024, -2.06, .19, .024]]
        : [[s * .38, .66, .92, .14, .16], [s * .66, .32, .88, .085, .16], [s * .8, .026, .78, .055, .2]];
      A.part('leg' + i, [rows[0][0] * S, rows[0][1] * S, rows[0][2] * S], () => {
        faHjRows(A, 'sleek', R(rows), 8, 10, null, { round: [0.05, 0.12], colf: (t, a) => mix(C.coat, 0x1a1210, 0.3 * t) });
        A.ellip('skin', (hind ? s * .33 : s * .79) * S, .012 * S, (hind ? -1.96 : .78) * S, (hind ? .17 : .06) * S, .012 * S, (hind ? .16 : .18) * S, 0x1e1614, { seg: 7 });
        if (!hind) {
          for (let k = -1; k <= 1; k++) A.cone('horn', [s * .77 * S, .038 * S, (.78 + k * .07) * S], [s * .815 * S, .022 * S, (.79 + k * .08) * S], .011 * S, .004 * S, 0x2a2018, 4);
        } else {
          for (let k = -2; k <= 2; k++) {
            const tx = (s * .33 + k * .032) * S;
            A.ellip('skin', tx, .016 * S, -2.1 * S, .019 * S, .014 * S, .048 * S, 0x1e1614, { seg: 5 });
            A.cone('horn', [tx, .028 * S, -2.02 * S], [tx, .02 * S, -2.065 * S], .008 * S, .003 * S, 0x2e241c, 4);
          }
        }
      });
    }
    A.anchor('lead', [0, 1.47 * S, 2.0 * S]); A.anchor('headRoot', [0, 1.45 * S, 1.4 * S]); A.anchor('tailRoot', [0, .48 * S, -1.48 * S]);
  }
});

/* ---- the Ring-Sea giant land crab: an armoured terrestrial coconut-crab monster of the Ring Sea shingle, palm groves and
   sea-cliffs, standing chest-high on eight arched bronze-and-crimson legs with twin serrated crushing chelipeds. Variant 1 is
   the Meshy 2K PBR model cut and rigged by rig/crab_rig.py (articulated pincerL / pincerR dactyl jaws).
   A mount since 2026-12-01 (the owner: "let's make a rideable crab"): the Land-Crab tribe of the Beast Riders, the Iziz-loyalist
   littoral crab-riders of LORE.md 6.6, ride it. Tameable and rideable like the other mounts (README.md, "The Beast Riders'
   mounts"); two breeds, the wild crab (a light scout's mount) and the tribe's riding crab, bred big in the mangrove crab-villages;
   a body profile and the anchors for tack (saddle: the rider's seat on the carapace's crown, behind the eye stalks; pack, bridle,
   chest), fitted to the model variant too (rig/fit_anchors.js). The tack stays with the tribe. Still wild in the kit's lands
   (not domestic), so fauna-lands keeps placing it on the Ring Sea's shores. */
const FA_RS_CRAB = { shell: 0xa6321c, bronze: 0x3a2820, belly: 0x6e3a28, claw: 0xc25428, tip: 0x8c1e14 };
ANIMAL({
  key: 'giant-land-crab', name: 'Giant land crab', group: 'ringsea',
  tags: { biomes: ['ringsea'], koppen: ['Af', 'Am', 'Aw'], aridity: ['humid', 'subhumid'], climate: ['tropic', 'hypertropic'], riparian: 'riparian', abyssal: false,
    domestic: false, herdedBy: ['beast-riders'], diet: 'omnivore', feeding: 'predator', activity: 'cathemeral', temperament: 'aggressive',
    habitat: ['ground', 'rock', 'shallows'], locomotion: ['walks', 'climbs'] },
  size: { length: 1.50, height: 1.45 },
  source: [{ build: 'kits/fauna', file: 'krator-fauna-ringsea.js', lines: '-', note: 'procedural fallback for the Ring-Sea giant land crab: eight arched walking legs, domed terracotta-bronze carapace, stalked eyes and twin raised pincers' },
    { build: 'kits/fauna', file: 'models/giant-land-crab.json', lines: '-', note: 'the Meshy 2K PBR model variant, cut and rigged by rig/crab_rig.py with 8 grounded legs and articulated pincerL/pincerR dactyl jaws' },
    { build: 'LORE.md', file: '6.6', note: 'the Land-Crab tribe (the Iziz-loyalist 13th tribe of the Beast Riders: amphibious littoral crab-riders in tidal mangrove crab-villages on the Port Tobin coast, coastal scouts and marine auxiliaries) rides it (the owner, 2026-12-01: "let\'s make a rideable crab")' }],
  traits: { edible: true, milkable: false, tameable: true, rideable: true, draught: false, eggs: false },
  yields: { meat: { amount: 45, note: 'dense white claw and leg meat, steamed in kelp by coastal islanders' },
    chitin: { amount: 14, note: 'thick calcified terracotta carapace and serrated pincer shells, worked into shields and greaves' } },
  life: { maturity: 5, lifespan: 60, litter: 2000, gestation: 35, note: 'releases larvae into the Ring Sea surf on spring tides, then lives ashore among the coastal groves and cliffs for decades' },
  variants: 2, variantNames: ['terracotta and bronze', 'terracotta and bronze (Meshy model)'],
  breeds: { wild: { scale: 1, mass: 180, role: 'the shore\'s wild crab, taken young and tamed: a light scout\'s mount' },
    riding: { scale: 1.35, mass: 440, role: 'the Land-Crab tribe\'s riding crab, bred big in the mangrove crab-villages\' pens: one rider and a lance, ashore and in the surf' } },
  w: 2.12, d: 1.54, h: 1.46,
  variantDims: [{ w: 2.12, d: 1.54, h: 1.46 }, { w: 1.90, d: 1.44, h: 1.45 }], models: { 1: 'giant-land-crab' }, modelData: { 1: { budget: 9000 } },
  data: { mass: 180, legs: 8, tribe: 'Land-Crab', speed: { walk: 0.9, run: 4.2 }, gait: { type: 'octopod', freq: 1.3, stride: 0.28 }, grazePitch: 0.1,
    herd: 'solitary ashore; half a dozen gather at a washed-up carcass or grove', fleeDistance: 2, aggression: 0.85,
    idle: { headYaw: 0.15, headPitch: 0.05, tailYaw: 0.04 },
    schedule: ['HUNT', 'HUNT', 'HUNT', 'REST', 'REST', 'REST', 'IDLE', 'HUNT', 'HUNT', 'IDLE', 'REST', 'REST', 'REST', 'REST', 'REST', 'IDLE', 'HUNT', 'HUNT', 'HUNT', 'HUNT', 'IDLE', 'HUNT', 'HUNT', 'HUNT'] },
  build: function (A) {
    const C = FA_RS_CRAB, S = A.S, mix = faHiMix;
    const e = (fam, x, y, z, rx, ry, rz, col, op) => A.ellip(fam, x * S, y * S, z * S, rx * S, ry * S, rz * S, col, op || { seg: 12 });
    const co = (a, b, r0, r1, col) => A.cone('chitin', [a[0] * S, a[1] * S, a[2] * S], [b[0] * S, b[1] * S, b[2] * S], r0 * S, r1 * S, col, 7);
    e('chitin', 0, 0.78, -0.04, 0.52, 0.34, 0.48, null, { seg: 18, colf: (x, y, z) => (y < -0.1 ? C.belly : (Math.abs(x) < 0.09 ? C.bronze : mix(C.shell, C.bronze, 0.25))) });
    A.part('tail', [0, 0.54 * S, -0.46 * S], () => e('chitin', 0, 0.50, -0.50, 0.22, 0.12, 0.12, C.bronze, { seg: 10 }));
    A.part('head', [0, 0.78 * S, 0.38 * S], () => {
      e('chitin', 0, 0.72, 0.42, 0.20, 0.10, 0.08, C.bronze, { seg: 10 });
      for (const s of [-1, 1]) {
        co([s * 0.14, 0.88, 0.38], [s * 0.18, 1.02, 0.44], 0.022, 0.016, C.shell);
        e('eye', s * 0.18, 1.03, 0.45, 0.028, 0.028, 0.028, 0x0a0806, { seg: 8 });
      }
    });
    for (const s of [-1, 1]) {
      co([s * 0.36, 0.84, 0.12], [s * 0.66, 1.02, 0.24], 0.085, 0.075, C.shell);
      co([s * 0.66, 1.02, 0.24], [s * 0.44, 1.18, 0.46], 0.08, 0.10, C.claw);
      co([s * 0.42, 1.14, 0.46], [s * 0.16, 1.16, 0.68], 0.055, 0.012, C.claw);
      co([s * 0.40, 1.24, 0.44], [s * 0.14, 1.20, 0.68], 0.05, 0.010, C.tip);
    }
    const ZP = [0.34, 0.12, -0.12, -0.36], XP = [0.68, 0.88, 0.96, 0.76];
    for (let i = 0; i < 8; i++) {
      const s = (i & 1) ? -1 : 1, p = i >> 1, z = ZP[p], xw = XP[p];
      A.part('leg' + i, [s * 0.40 * S, 0.64 * S, z * S], () => {
        const hip = [s * 0.40, 0.64, z], knee = [s * (xw * 0.82), 0.72, z * 1.05], foot = [s * xw, 0.01, z * 1.12];
        co(hip, knee, 0.055, 0.048, C.bronze);
        co(knee, foot, 0.046, 0.014, mix(C.bronze, C.tip, 0.45));
        e('chitin', knee[0], knee[1], knee[2], 0.052, 0.052, 0.052, C.shell, { seg: 8 });
      });
    }
    A.anchor('lead', [0, 0.80 * S, 0.44 * S]); A.anchor('headRoot', [0, 0.78 * S, 0.38 * S]); A.anchor('tailRoot', [0, 0.54 * S, -0.46 * S]);
    /* for the tack (the Land-Crab tribe's): the profile along the carapace, t from the abdomen's tip (0) to the mouth (1), and the
       anchors on the shell: the rider sits on the crown behind the eye stalks, the pack on the back slope, the reins at the eye stalks */
    A.profile(t => { const z = -0.62 + 1.12 * t, u = Math.min(1, Math.abs(z + 0.04) / 0.48), k = Math.sqrt(1 - u * u);
      return { z: z * S, y: 0.78 * S, hw: Math.max(0.1, 0.52 * k) * S, hh: Math.max(0.08, 0.34 * k) * S }; });
    A.anchor('saddle', [0, 1.12 * S, -0.08 * S]); A.anchor('pack', [0, 1.04 * S, -0.34 * S]); A.anchor('bridle', [0, 0.92 * S, 0.40 * S]); A.anchor('chest', [0, 0.66 * S, 0.42 * S]);
  }
});
