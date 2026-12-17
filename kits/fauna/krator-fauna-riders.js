/* ======================================================================
   Krator Fauna: the riders (kits/fauna/krator-fauna-riders.js)
   The mounts of the Beast Rider tribes that had none in the kit (LORE.md 6.6, the known tribes; README.md, "The Beast
   Riders' mounts", holds the whole audit): the riding tiger (Tiger), the riding raptor ([Veloci-] Raptor), the threehorn
   (Threehorn [triceratops]), the hardshell (Hardshell [glyptodont]) and the jungle mammoth (Mammoth). First drawn here
   2026-10-19. Ground beasts of the hyperjungle floor, ranched round Pinnacle Rock's mesa and the Refuge's gateway trees
   (settlements/pinnacle-rock/PLAN.md, section 1: the ranches of the ground tribes), each grown large by the ~2 atm lowland
   air and each big enough to carry a rider in a saddle (or a howdah: the threehorn, the hardshell, the mammoth).
   Procedural, on the hyperjungle file's tube helpers (faHjRows, faHjTube, faHjCR, faHjSm, faHiMix), so a bundle that takes
   `riders` must also take `hyperjungle`. Every mount publishes a body profile (t from the tail tip, 0, to the snout, 1:
   centre line and half sizes) and the anchors a culture fits tack to (saddle, bridle, chest, pack; howdah, harness and
   trace on the big three), the way the salamander and the riding lizard do; the tack stays with the Beast Riders.
   Sizes are metres at breed scale 1; the declared boxes are the measured boxes of the builds (verify.py --assert).
   ====================================================================== */
const FA_RD_SRC = { build: 'kits/fauna', file: 'krator-fauna-riders.js', lines: '-' };
/* the hyperjungle floor, from the Refuge's lee shore to the thinning margin under Pinnacle Rock (3,000 mm of rain) */
const FA_RD_BIOME = { biomes: ['hyperjungle'], koppen: ['Af', 'Am'], aridity: ['humid'], climate: ['hypertropic', 'tropic'], riparian: 'non', abyssal: false };
/* a working beast's day (the ranch's: out to graze at dawn, worked in the cool hours, penned at dusk) and a hunter's */
const FA_RD_SCH = {
  work: ['REST', 'REST', 'REST', 'REST', 'REST', 'GRAZE', 'GRAZE', 'WORK', 'WORK', 'WORK', 'WORK', 'REST', 'REST', 'REST', 'WORK', 'WORK', 'WORK', 'GRAZE', 'GRAZE', 'IDLE', 'REST', 'REST', 'REST', 'REST'],
  hunt: ['REST', 'REST', 'REST', 'REST', 'HUNT', 'HUNT', 'WORK', 'WORK', 'WORK', 'REST', 'REST', 'REST', 'REST', 'REST', 'IDLE', 'WORK', 'WORK', 'HUNT', 'HUNT', 'IDLE', 'REST', 'REST', 'REST', 'REST']
};
/* an entry with the riders' common fields: d.tribe (LORE.md 6.6), d.lore (the lore line), d.note (what it is modelled on) */
function faRdAnimal(d) {
  return ANIMAL(Object.assign({
    group: 'riders',
    size: { length: d.d, height: d.h },
    source: [Object.assign({}, FA_RD_SRC, { note: 'first drawn here (2026-10-19), the mount of the ' + d.tribe + ' tribe of the Beast Riders (LORE.md 6.6: "' + d.lore + '"): ' + d.note })]
  }, d, { data: Object.assign({ tribe: d.tribe, sizeRange: [0.85, 1.15] }, d.data) }));
}
/* the drawing helpers at the build's scale S: rows [x, y, z, half-width, half-height], points, ellipsoids, cones */
function faRdKit(A) {
  const S = A.S, P = p => [p[0] * S, p[1] * S, p[2] * S];
  return {
    S: S, P: P,
    rows: (fam, rows, nt, ns, col, o) => faHjRows(A, fam, rows.map(r => r.map(x => x * S)), nt, ns, col, o),
    el: (fam, x, y, z, rx, ry, rz, col, o) => A.ellip(fam, x * S, y * S, z * S, rx * S, ry * S, rz * S, col, o || { seg: 10 }),
    co: (fam, a, b, r0, r1, col, seg) => A.cone(fam, P(a), P(b), r0 * S, r1 * S, col, seg || 6),
    /* a trunk from [z, top, bottom, half-width] stations (rump to chest): the centre line halfway, the half-height half the depth */
    trunk: st => st.map(q => [0, (q[1] + q[2]) / 2, q[0], q[3], (q[1] - q[2]) / 2]),
    /* a leg of joints [x, y, z, hw, hh] given for the left side (+x): part leg<i> turning about its first joint, mirrored for
       the right (odd i); fn(rows) draws it */
    leg: (i, joints, fn) => { const s = (i & 1) ? -1 : 1, J = joints.map(q => [s * q[0], q[1], q[2], q[3], q[4]]);
      A.part('leg' + i, P(J[0]), () => fn(J, s)); },
    /* the body profile a host fits tack to: rows [z, y, hw, hh] from the tail tip to the snout (t 0..1) */
    profile: rows => { const f = faHjCR(rows); A.profile(t => { const q = f(t); return { z: q[0] * S, y: q[1] * S, hw: q[2] * S, hh: q[3] * S }; }); }
  };
}
/* a point turned about x by `a` (radians) round a centre: the frill's rim */
function faRdRotX(p, a, c) { const y = p[1], z = p[2], ca = Math.cos(a), sa = Math.sin(a); return [c[0] + p[0], c[1] + y * ca - z * sa, c[2] + y * sa + z * ca]; }

/* ====================================================================== the riding tiger (Tiger) */
const FA_RD_TIGER = [
  { a: 0xd06c28, b: 0xf2e8d6, s: 0x1a120c, d: 0x8a4416 },     /* jungle orange, black stripes */
  { a: 0x4e4036, b: 0xa09080, s: 0x0e0a08, d: 0x2a201a },     /* smoke: the dark tiger of the deep floor, its stripes faint */
  { a: 0xd8a862, b: 0xf4ecdc, s: 0x5a3a20, d: 0xa87a40 }      /* pale gold, brown stripes */
];
const FA_RD_TIGER_T = [[-1.38, 1.46, 1.12, 0.16], [-1.1, 1.56, 0.98, 0.32], [-0.55, 1.51, 1.08, 0.31], [0.1, 1.55, 0.96, 0.35], [0.65, 1.62, 0.86, 0.37], [1.06, 1.53, 0.92, 0.30], [1.18, 1.46, 0.98, 0.22]];
faRdAnimal({
  key: 'riding-tiger', name: 'Riding tiger', tribe: 'Tiger', lore: 'Tiger',
  note: 'a tiger grown to the size of a horse on the hyperjungle floor (about 1.5 times a real tiger in every length, three and a half times its mass), broken to the saddle; the lore names only the tribe, so the beast is chosen: a striped great cat, ridden fast and low through the understorey and on the hunt (the arena tiger of Voth, kits/fauna voth group, is its wild cousin of the bay, not a mount)',
  tags: Object.assign({}, FA_RD_BIOME, { riparian: 'both', domestic: true, herdedBy: ['beast-riders'], diet: 'carnivore', feeding: 'predator', activity: 'crepuscular', temperament: 'aggressive',
    habitat: ['ground', 'pen'], locomotion: ['walks', 'runs', 'leaps', 'swims', 'climbs'] }),
  traits: { edible: false, milkable: false, tameable: true, rideable: true, draught: false, eggs: false },
  yields: { hide: { amount: 1, hideM2: 7, note: 'the striped pelt of a beast that dies: a chief\'s cloak; the tribe does not eat its tigers' } },
  life: { maturity: 4, lifespan: 22, litter: 2, gestation: 110, note: 'cubs are hand-reared in the tribe\'s kennels from weaning, and first take a saddle at three' },
  variants: 3, variantNames: ['jungle orange', 'smoke (the dark tiger)', 'pale gold'],
  breeds: { hunter: { scale: 1, mass: 780, role: 'riding mount and hunter: carries one rider and a kill' }, war: { scale: 1.12, mass: 1100, role: 'war mount of the Tiger tribe\'s Wing' } },
  d: 5.4, h: 1.85, w: 0.95,
  data: { mass: 780, legs: 4, speed: { walk: 1.6, run: 17 }, gait: { type: 'quadruped', stance: 'digitigrade', pattern: 'stalk', runPattern: 'gallop', freq: 0.9, stride: 1.2 }, grazePitch: 0.45,
    idle: { headYaw: 0.35, headPitch: 0.05, tailYaw: 0.2 },
    herd: 'one to a rider, kept in the tribe\'s kennels and runs by the ranches; fed on the ranch\'s stock and what it hunts', fleeDistance: 0, aggression: 0.7, schedule: FA_RD_SCH.hunt },
  build: function (A) {
    const C = FA_RD_TIGER[A.variant] || FA_RD_TIGER[0], K = faRdKit(A), S = K.S, mix = faHiMix, F = 'sleek';
    const pelt = (x, y, z, up, side) => {   /* stripes round the body, the belly and the inner legs white, the back darker */
      const band = Math.sin(z * 8.5 + 2.2 * faNoise(z * 1.4, y * 2.2, Math.abs(x) * 2.5) + side * 1.5);
      let c = mix(C.a, C.d, 0.35 * faHjSm(0.3, 1, up));
      if (up < -0.25) c = mix(c, C.b, faHjSm(-0.25, -0.6, up));
      return band > 0.8 && up > -0.55 ? mix(c, C.s, 0.92) : c;
    };
    /* Capped anterior brisket + pectoral collar cushion so neck yaw/graze never reveals a hollow gap */
    K.rows(F, K.trunk(FA_RD_TIGER_T), 18, 16, null, { round: [0.12, 0.12], colf: (t, a, q) => pelt(q[0] / S, q[1] / S, q[2] / S, Math.cos(a), 0) });
    K.el(F, 0, 1.23, 1.04, 0.29, 0.31, 0.25, null, { seg: 10, colf: (x, y, z) => pelt(x / S, y / S, z / S, (y / S - 1.23) / 0.31, 0) });
    /* the head and neck: broad zygomatic pantherine skull, cheek ruffs, crisp felid stop, mystacial pads, carved eye sockets & golden slit eyes */
    A.part('head', K.P([0, 1.28, 1.0]), () => {
      K.rows(F, [
        [0, 1.24, 0.76, 0.30, 0.34],
        [0, 1.33, 1.14, 0.27, 0.30],
        [0, 1.42, 1.42, 0.28, 0.28],
        [0, 1.44, 1.56, 0.27, 0.25]
      ], 10, 14, null, { round: [0.10, 0.08], colf: (t, a, q) => pelt(q[0] / S, q[1] / S, q[2] / S, Math.cos(a), 1) });
      A.sculptSkull(F, {
        S: S, nt: 15, ns: 18, nTop: 2.28, lipFrac: 0.24, rictusT: 0.34, round: [0.10, 0.14],
        stations: [
          [1.40, 0.255, 1.67, 1.16],
          [1.59, 0.308, 1.71, 1.18],
          [1.76, 0.285, 1.67, 1.21],
          [1.90, 0.205, 1.50, 1.23],
          [2.08, 0.170, 1.43, 1.225],
          [2.215, 0.116, 1.365, 1.24]
        ],
        cheek: [0.225, 1.33, 1.64, 0.095, 0.11, 0.14, 0.26],
        eye: [0.158, 1.525, 1.79, 0.045], gaze: [0.38, 0.04, 0.92], eyeTilt: 0.18,
        brow: 0.38, jugal: 0.22, liner: 0.62,
        nostril: [0.040, 1.335, 2.18, 0.025],
        colf: (t, a, q, info) => {
          const x = q[0] / S, y = q[1] / S, z = q[2] / S, up = Math.cos(a), ax = Math.abs(x);
          if (info && info.inMouth > 0.15 && up < -0.56) return mix(C.s, 0x1a100e, 0.5);
          if (info && info.brow > 0.38 && z > 1.74 && z < 1.88) return C.b;
          if (z > 1.98 && up < 0.34) return ax > 0.06 && Math.sin(z * 68 + y * 36) > 0.72 ? mix(C.b, C.s, 0.65) : C.b;
          if (z > 1.54 && z < 1.92 && up < -0.05) return Math.sin(z * 28 + y * 14) > 0.74 ? mix(C.b, C.s, 0.85) : C.b;
          if (z > 1.48 && z < 1.92 && up > 0.28 && Math.sin(ax * 26 + z * 11) > 0.76) return mix(C.a, C.s, 0.9);
          return pelt(x, y, z, up, 1);
        }
      });
      A.sculptEyes(F, {
        S: S, eye: [0.158, 1.525, 1.79, 0.045], gaze: [0.38, 0.04, 0.92], eyeTilt: 0.18,
        iris: 0xe2a824, sclera: 0x1a130e, pupil: 'slit',
        lidTop: C.s, lidBot: mix(C.b, C.s, 0.35)
      });
      /* Sculpted pantherine terracotta-pink rhinarium pad with dark rim, comma nostrils, philtrum & ivory canines */
      K.el('skin', 0, 1.328, 2.218, 0.056, 0.038, 0.028, 0x1e1412, { seg: 6 });
      K.el('skin', 0, 1.331, 2.224, 0.045, 0.030, 0.024, 0x9c524c, { seg: 6 });
      K.el('skin', 0, 1.284, 2.212, 0.009, 0.032, 0.016, 0x18100e, { seg: 4 });
      K.el('mouth', 0, 1.242, 2.00, 0.082, 0.020, 0.13, 0x5c1c20, { seg: 6 });
      for (const s of [-1, 1]) {
        K.el('skin', s * 0.028, 1.324, 2.234, 0.015, 0.011, 0.013, 0x100808, { seg: 5, rz: -s * 0.28 });
        K.co('horn', [s * 0.078, 1.245, 2.12], [s * 0.080, 1.162, 2.13], 0.018, 0.003, 0xf4ecda, 5);
        K.co('horn', [s * 0.088, 1.242, 2.04], [s * 0.088, 1.198, 2.045], 0.013, 0.003, 0xeee4ce, 4);
      }
    });
    /* Narrower tucked white-chinned felid mandible (closes flush beneath upper flews — zero dangling rectangular box!) */
    A.part('jaw', K.P([0, 1.255, 1.76]), () => {
      K.rows(F, [
        [0, 1.255, 1.70, 0.162, 0.072],
        [0, 1.232, 1.95, 0.114, 0.056],
        [0, 1.234, 2.145, 0.080, 0.044]
      ], 6, 9, null, { round: [0.12, 0.22], colf: (t, a) => (Math.cos(a) > 0.45 && t > 0.2 ? mix(C.b, C.s, 0.65) : C.b) });
      K.el('mouth', 0, 1.252, 1.97, 0.068, 0.020, 0.12, 0xc8585e, { seg: 5 });
      for (const s of [-1, 1]) K.co('horn', [s * 0.066, 1.242, 2.10], [s * 0.068, 1.288, 2.11], 0.013, 0.0025, 0xf4ecda, 4);
    });
    /* Cupped round black-backed tiger ears with vivid white dorsal ocelli spots & cream inner concha */
    for (const s of [-1, 1]) A.part(s > 0 ? 'earL' : 'earR', K.P([s * 0.18, 1.64, 1.56]), () => {
      K.rows(F, [
        [s * 0.155, 1.60, 1.56, 0.068, 0.048],
        [s * 0.20, 1.71, 1.555, 0.076, 0.034],
        [s * 0.215, 1.785, 1.55, 0.050, 0.022]
      ], 6, 8, null, { round: [0.12, 0.26], colf: (t, a) => (Math.sin(a) * s < -0.1 || Math.cos(a) > 0.25 ? mix(C.b, C.a, 0.25) : C.s) });
      K.el(F, s * 0.198, 1.72, 1.530, 0.036, 0.034, 0.015, C.b, { seg: 6 });
      K.el('skin', s * 0.192, 1.70, 1.576, 0.038, 0.042, 0.014, mix(C.b, 0xd8a8a0, 0.25), { seg: 5, rz: -s * 0.28 });
    });
    /* the tail: ringed, the tip black, overlapped deep into croup */
    A.part('tail', K.P([0, 1.42, -1.32]), () => K.rows(F, [[0, 1.42, -1.24, 0.11, 0.11], [0, 1.36, -1.75, 0.08, 0.08], [0, 1.1, -2.25, 0.07, 0.07], [0, 0.85, -2.6, 0.065, 0.065], [0, 0.72, -2.85, 0.06, 0.06], [0, 0.74, -3.0, 0.05, 0.05]], 16, 9, null,
      { round: [0.08, 0.15], colf: t => (t > 0.9 || Math.sin(t * 34) > 0.55 ? C.s : mix(C.a, C.b, 0.15)) }));
    /* Digitigrade Felid Limbs: buried dorsal scapular/iliac root -> lateral shoulder/hip haunch -> elbow/stifle -> carpus/hock -> welded ankle-to-dorsal-paw + 'skin' pads + 4 clawed toes */
    const FRONT = [[0.09, 1.38, 0.65, 0.12, 0.17], [0.225, 1.15, 0.69, 0.195, 0.26], [0.25, 0.80, 0.54, 0.15, 0.17], [0.245, 0.38, 0.62, 0.115, 0.12], [0.24, 0.125, 0.73, 0.108, 0.095], [0.24, 0.076, 0.79, 0.130, 0.062], [0.24, 0.056, 0.885, 0.136, 0.046]];
    const HIND = [[0.09, 1.44, -1.04, 0.13, 0.19], [0.23, 1.19, -0.96, 0.205, 0.31], [0.255, 0.84, -0.68, 0.155, 0.19], [0.25, 0.44, -1.16, 0.108, 0.12], [0.24, 0.125, -0.99, 0.104, 0.092], [0.24, 0.076, -0.93, 0.128, 0.062], [0.24, 0.056, -0.835, 0.134, 0.046]];
    for (let i = 0; i < 4; i++) K.leg(i, i < 2 ? FRONT : HIND, (J, s) => {
      K.rows(F, J, 18, 10, null, { footUp: true, round: [0.12, 0.12], colf: (t, a, q) => { const y = q[1] / S, inner = s * q[0] / S < 0.19; return inner ? mix(C.a, C.b, 0.7) : (y < 0.32 ? mix(C.a, C.b, 0.32) : (Math.sin(y * 11 + q[2] / S * 3) > 0.8 ? mix(C.a, C.s, 0.9) : C.a)); } });
      const f = J[4], fz = f[2] + 0.06, front = i < 2;
      /* Trilobed felid metacarpal/metatarsal leather pad (central lobe + paired posterolateral lobes) */
      K.el('skin', f[0], 0.015, fz - 0.005, 0.088, 0.015, 0.098, 0x1e1513, { seg: 5 });
      for (const dl of [-1, 1]) K.el('skin', f[0] + dl * 0.056, 0.014, fz - 0.036, 0.052, 0.014, 0.064, 0x1c1311, { seg: 4 });
      if (front) {
        /* Forelimb posterior carpal stopper pad + medial Digit-I dewclaw with 1-piece curved hook-claw */
        K.el('skin', J[3][0], J[3][1] - 0.03, J[3][2] - 0.095, 0.032, 0.028, 0.026, 0x1e1513, { seg: 4 });
        const dx = f[0] - s * 0.102, dy = 0.155, dz = f[2] - 0.012;
        K.el(F, dx + s * 0.022, dy + 0.012, dz, 0.034, 0.032, 0.038, mix(C.a, C.b, 0.42), { seg: 4 });
        K.rows('horn', [
          [dx + s * 0.004, dy + 0.004, dz + 0.010, 0.012, 0.014],
          [dx - s * 0.012, dy - 0.022, dz + 0.036, 0.0085, 0.010],
          [dx - s * 0.008, dy - 0.052, dz + 0.044, 0.0025, 0.003]
        ], 5, 5, 0xe2d8c4, { round: [0.06, 0.16] });
      }
      for (let ti = 0; ti < 4; ti++) {
        const u = (ti - 1.5) / 1.5, tx = f[0] + u * 0.088, tz = fz + 0.142 - 0.026 * u * u;
        K.el(F, tx, 0.046, tz, 0.040, 0.043, 0.060, mix(C.a, C.b, 0.38), { seg: 5 });
        /* Dorsal furred ungual claw-sheath hood + ventral oval digital pad + 1-piece curved hooked keratin claw */
        K.el(F, tx, 0.054, tz + 0.032, 0.022, 0.026, 0.032, mix(C.a, C.b, 0.52), { seg: 4, rx: 0.25 });
        K.el('skin', tx, 0.012, tz + 0.006, 0.030, 0.012, 0.042, 0x1c1311, { seg: 4 });
        K.rows('horn', [
          [tx, 0.045, tz + 0.026, 0.0125, 0.015],
          [tx + u * 0.005, 0.036, tz + 0.058, 0.009, 0.011],
          [tx + u * 0.008, 0.018, tz + 0.078, 0.005, 0.006],
          [tx + u * 0.010, 0.007, tz + 0.088, 0.0022, 0.0026]
        ], 6, 5, 0xe4dac6, { round: [0.05, 0.16] });
      }
    });
    /* for the tack: the profile and the anchors (the rider sits behind the withers) */
    K.profile([[-3.0, 0.74, 0.05, 0.05], [-2.6, 0.85, 0.065, 0.065], [-1.8, 1.36, 0.08, 0.08], [-1.38, 1.29, 0.16, 0.17], [-1.1, 1.27, 0.32, 0.29], [-0.55, 1.3, 0.31, 0.22], [0.1, 1.26, 0.35, 0.3],
      [0.65, 1.24, 0.37, 0.38], [1.1, 1.24, 0.28, 0.29], [1.22, 1.38, 0.25, 0.27], [1.5, 1.46, 0.29, 0.27], [1.96, 1.38, 0.22, 0.19], [2.22, 1.27, 0.11, 0.09]]);
    A.anchor('saddle', K.P([0, 1.6, 0.3])); A.anchor('pack', K.P([0, 1.55, -0.6])); A.anchor('bridle', K.P([0, 1.36, 2.04])); A.anchor('chest', K.P([0, 1.05, 1.05]));
    A.anchor('lead', K.P([0, 1.3, 2.24])); A.anchor('headRoot', K.P([0, 1.28, 1.0])); A.anchor('tailRoot', K.P([0, 1.42, -1.32]));
  }
});

/* ====================================================================== the riding raptor (Raptor) */
const FA_RD_RAPTOR = [
  { a: 0x4a6a34, b: 0xd8d0a0, m: 0xc8a030, d: 0x1e2a14, k: 0x5a5a3a },     /* jungle green, barred, an amber crest */
  { a: 0x8a3a1a, b: 0xe0c8a0, m: 0x1a1410, d: 0x2a140c, k: 0x6a4a30 },     /* rust, the crest black */
  { a: 0x4a5a6a, b: 0xd8d8d0, m: 0xe8e8e0, d: 0x1a2028, k: 0x4a4a48 }      /* slate blue, the crest white */
];
faRdAnimal({
  key: 'riding-raptor', name: 'Riding raptor', tribe: 'Raptor', lore: '[Veloci-] Raptor',
  note: 'a feathered dromaeosaur on the scale of Utahraptor and past it (6 m from snout to tail, the hip at 1.9 m, 600 kg), its arms folded wings of quills, the sickle claw raised on the second toe; the lore names a velociraptor, which is a turkey-sized animal, so the beast is a giant of the kind: the fastest of the ground tribes\' mounts, ridden in packs, a saddle over the hips',
  tags: Object.assign({}, FA_RD_BIOME, { domestic: true, herdedBy: ['beast-riders'], diet: 'carnivore', feeding: 'predator', activity: 'diurnal', temperament: 'aggressive',
    habitat: ['ground', 'pen'], locomotion: ['walks', 'runs', 'leaps'] }),
  traits: { edible: false, milkable: false, tameable: true, rideable: true, draught: false, eggs: true },
  yields: { eggs: { amount: 14, note: 'two clutches of seven a year; the tribe hatches the best and eats the rest' },
    feathers: { amount: 3, note: 'the moulted quills: the Raptor tribe\'s crests, fletching and the lance pennons' } },
  life: { maturity: 4, lifespan: 30, litter: 7, gestation: 70, note: 'eggs brooded in the kennel\'s nest mounds; gestation: the incubation. The chicks imprint on their keeper' },
  variants: 3, variantNames: ['jungle green, barred', 'rust, black crest', 'slate blue, white crest'],
  breeds: { courser: { scale: 1, mass: 600, role: 'riding mount: the pack\'s runners' }, war: { scale: 1.15, mass: 900, role: 'war mount: a heavier bird for the Wing' } },
  d: 5.8, h: 3.05, w: 1.05,
  data: { mass: 600, legs: 2, speed: { walk: 1.8, run: 16 }, gait: { type: 'biped', stance: 'digitigrade', pattern: 'biped', runPattern: 'biped', freq: 1.1, stride: 1.6 }, grazePitch: 0.5,
    idle: { headYaw: 0.45, headPitch: 0.08, tailYaw: 0.08 },
    herd: 'packs of six to a dozen, a rider to each, kennelled together; they hunt as a pack under their riders', fleeDistance: 0, aggression: 0.75, schedule: FA_RD_SCH.hunt },
  build: function (A) {
    const C = FA_RD_RAPTOR[A.variant] || FA_RD_RAPTOR[0], K = faRdKit(A), S = K.S, mix = faHiMix;
    const plume = (z, up) => { let c = mix(C.a, C.b, faHjSm(-0.1, -0.6, up)); if (up > -0.2 && Math.sin(z * 11) > 0.55) c = mix(c, C.d, 0.75); return c; };
    K.rows('feather', [[0, 2.02, -0.82, 0.22, 0.25], [0, 2.02, -0.35, 0.33, 0.4], [0, 1.96, 0.2, 0.35, 0.46], [0, 1.98, 0.62, 0.3, 0.38], [0, 2.1, 0.96, 0.22, 0.26]], 18, 16, null,
      { round: [0.06, 0.1], colf: (t, a, q) => plume(q[2] / S, Math.cos(a)) });
    /* the tail: stiff and long, a fan of quills along its last half */
    A.part('tail', K.P([0, 2.02, -0.78]), () => {
      K.rows('feather', [[0, 2.02, -0.70, 0.23, 0.25], [0, 2.06, -1.4, 0.15, 0.16], [0, 2.06, -2.1, 0.09, 0.09], [0, 2.02, -2.8, 0.05, 0.055], [0, 1.98, -3.4, 0.025, 0.03]], 16, 10, null,
        { round: [0.08, 0.1], colf: (t, a, q) => plume(q[2] / S, Math.cos(a)) });
      A.sheet('feather', (u, v) => { const z = -1.9 - 1.6 * u, w = (0.05 + 0.3 * Math.sqrt(u) * (u < 0.9 ? 1 : (1 - u) / 0.1 * 0.6 + 0.4)) * (2 * v - 1); return K.P([w, 2.04 - 0.05 * u, z]); }, 10, 4, null,
        { colf: (u, v) => (Math.abs(2 * v - 1) > 0.75 || u > 0.85 ? C.d : (Math.sin(u * 22) > 0.4 ? mix(C.a, C.d, 0.5) : C.a)) });
    });
    /* the neck and archosaurian dromaeosaur head (modeled after charactermodels/tools/reptile.py: flat-topped superellipse skull, canthus rostralis, carved orbital sockets & golden slit eyes) */
    A.part('head', K.P([0, 2.12, 0.94]), () => {
      K.rows('feather', [[0, 2.1, 0.84, 0.23, 0.27], [0, 2.32, 1.18, 0.16, 0.17], [0, 2.52, 1.36, 0.13, 0.14], [0, 2.64, 1.56, 0.135, 0.145], [0, 2.66, 1.66, 0.135, 0.142]], 14, 12, null,
        { round: [0.08, 0.06], colf: (t, a) => mix(C.a, C.b, faHjSm(-0.1, -0.6, Math.cos(a))) });
      A.sculptSkull('scale', {
        S: S, nt: 15, ns: 16, nTop: 2.68, lipFrac: 0.22, rictusT: 0.22, round: [0.10, 0.14],
        stations: [
          [1.52, 0.132, 2.79, 2.52],
          [1.70, 0.154, 2.82, 2.51],
          [1.86, 0.138, 2.785, 2.52],
          [2.04, 0.098, 2.705, 2.525],
          [2.20, 0.072, 2.65, 2.522],
          [2.31, 0.046, 2.60, 2.532]
        ],
        cheek: [0.125, 2.59, 1.68, 0.048, 0.06, 0.10, 0.22],
        eye: [0.108, 2.695, 1.84, 0.038], gaze: [0.68, 0.04, 0.73], eyeTilt: 0.14,
        brow: 0.52, jugal: 0.24, liner: 0.56,
        nostril: [0.036, 2.60, 2.21, 0.018],
        colf: (t, a, q) => {
          const z = q[2] / S, up = Math.cos(a);
          if (up < -0.35) return mix(C.k, C.b, 0.52);
          if (Math.abs(Math.sin(a)) > 0.68 && z > 1.70 && z < 2.06) return mix(C.k, C.d, 0.62);
          return mix(C.k, C.a, 0.18 * Math.max(0, up));
        }
      });
      A.sculptEyes('scale', {
        S: S, eye: [0.108, 2.695, 1.84, 0.038], gaze: [0.68, 0.04, 0.73], eyeTilt: 0.14,
        iris: 0xe8b41e, sclera: 0x18120c, pupil: 'slit',
        lidTop: C.d, lidBot: C.k
      });
      K.el('mouth', 0, 2.535, 2.02, 0.062, 0.018, 0.21, 0x621c20, { seg: 7 });
      for (const s of [-1, 1]) {
        K.el('skin', s * 0.038, 2.595, 2.22, 0.014, 0.009, 0.022, 0x120c0a, { seg: 5, ry: s * 0.26 });
        /* Recessed oval archosaurian ear tympanum behind orbit */
        K.el('skin', s * 0.142, 2.63, 1.65, 0.008, 0.028, 0.018, mix(C.d, 0x140e0c, 0.5), { seg: 5, ry: s * 0.16 });
        for (let k = 0; k < 5; k++) K.co('horn', [s * (0.048 + 0.008 * k), 2.54, 2.22 - k * 0.075], [s * (0.046 + 0.008 * k), 2.492, 2.225 - k * 0.075], 0.010, 0.002, 0xf0e8d0, 4);
      }
      const qu = [], cc = mix(C.m, C.a, 0.1);
      for (let k = 0; k < 6; k++) qu.push({ at: K.P([(k - 2.5) * 0.03, 2.81, 1.66 - 0.02 * Math.abs(k - 2.5)]), dir: [(k - 2.5) * 0.08, 0.9, -0.6], len: (0.34 - 0.025 * Math.abs(k - 2.5)) * S, w: 0.06 * S, col: cc, curl: 0.2 });
      for (let k = 0; k < 5; k++) qu.push({ at: K.P([0, 2.72 - k * 0.1, 1.5 - k * 0.12]), dir: [0, 0.5, -1], len: 0.22 * S, w: 0.08 * S, col: k & 1 ? C.d : cc, curl: 0.25 });
      A.locks('feather', qu);
    });
    A.part('jaw', K.P([0, 2.53, 1.72]), () => {
      K.rows('scale', [[0, 2.53, 1.66, 0.102, 0.050], [0, 2.505, 1.97, 0.074, 0.040], [0, 2.502, 2.24, 0.036, 0.026]], 6, 8, mix(C.k, C.b, 0.38), { round: [0.10, 0.20] });
      K.el('mouth', 0, 2.526, 1.98, 0.050, 0.016, 0.19, 0x9c3438, { seg: 6 });
      for (const s of [-1, 1]) for (let k = 0; k < 4; k++) K.co('horn', [s * (0.042 + 0.007 * k), 2.515, 2.18 - k * 0.075], [s * (0.042 + 0.007 * k), 2.55, 2.18 - k * 0.075], 0.0085, 0.002, 0xf0e8d0, 4);
    });
    /* the arms, folded compactly against the pectoral ribcage well clear of the knees: a fan of quills along each forearm, three claws */
    for (const s of [-1, 1]) {
      const sh = [s * 0.19, 2.00, 0.74], el = [s * 0.29, 1.79, 0.58], wr = [s * 0.28, 1.73, 0.94];
      K.rows('feather', [sh.concat([0.11, 0.13]), el.concat([0.075, 0.075]), wr.concat([0.054, 0.054]), [wr[0], wr[1] - 0.012, wr[2] + 0.042, 0.042, 0.036]], 11, 8, null, { round: [0.1, 0.12], colf: (t, a) => t > 0.78 ? C.k : mix(C.a, C.b, faHjSm(0, -0.7, Math.cos(a))) });
      for (let k = -1; k <= 1; k++) {
        const fL = k === 0 ? 1.18 : (k === -1 ? 0.78 : 0.96);
        const fKn = [s * (0.28 + 0.018 * k), 1.675, 0.94 + 0.11 * fL];
        const fMid = [s * (0.28 + 0.022 * k), 1.625, 0.94 + 0.16 * fL];
        K.rows('scale', [[wr[0] + s * 0.01 * k, wr[1] - 0.01, wr[2] + 0.02, 0.021, 0.021], [fKn[0], fKn[1], fKn[2], 0.016, 0.016]], 4, 5, C.k, { round: [0.06, 0.10] });
        K.rows('horn', [
          [fKn[0], fKn[1], fKn[2] - 0.006, 0.014, 0.016],
          [fMid[0], fMid[1], fMid[2], 0.009, 0.011],
          [fMid[0] - s * 0.008, 1.56, fMid[2] + 0.025, 0.0028, 0.0032]
        ], 5, 5, 0x1c1510, { round: [0.05, 0.16] });
      }
      A.sheet('feather', (u, v) => { const p = [el[0] + (wr[0] - el[0]) * u, el[1] + (wr[1] - el[1]) * u, el[2] + (wr[2] - el[2]) * u]; return K.P([p[0] + s * 0.02 * v, p[1] - (0.24 - 0.07 * u) * v, p[2] - (0.18 - 0.05 * u) * v]); }, 6, 3, null,
        { colf: (u, v) => (v > 0.7 ? C.d : (Math.sin(u * 20) > 0.3 ? mix(C.a, C.d, 0.45) : C.a)) });
    }
    /* Digitigrade Theropod Legs: continuous feathered pelvic haunch & thigh -> scaled crus -> elevated backward hock -> welded tarsometatarsus-to-foot -> Digits III & IV + inner-medial Digit-II sickle claw */
    for (let i = 0; i < 2; i++) {
      const s = i ? -1 : 1, x = 0.29 * s;
      A.part('leg' + i, K.P([0.25 * s, 1.95, -0.2]), () => {
        K.rows('feather', [[0.17 * s, 2.12, -0.22, 0.18, 0.28], [0.245 * s, 1.92, -0.18, 0.215, 0.35], [0.285 * s, 1.55, 0.05, 0.175, 0.22], [0.305 * s, 1.22, 0.26, 0.122, 0.135]], 12, 12, null, { up: [0, 0, 1], round: [0.12, 0.08], colf: (t, a, q) => plume(q[2] / S + q[1] / S, Math.cos(a) * 0.3) });
        K.rows('scale', [[0.305 * s, 1.32, 0.22, 0.12, 0.132], [0.305 * s, 0.92, 0.05, 0.098, 0.10], [0.298 * s, 0.58, -0.24, 0.084, 0.092], [0.295 * s, 0.30, -0.13, 0.066, 0.068], [x, 0.098, -0.015, 0.068, 0.064], [x, 0.062, 0.048, 0.086, 0.052], [x, 0.048, 0.148, 0.092, 0.042]], 19, 10, C.k, { footUp: true, round: [0.06, 0.12] });
        K.el('skin', x + s * 0.015, 0.015, 0.15, 0.084, 0.015, 0.175, 0x201915, { seg: 8 });
        /* Functional weight-bearing Digits III (central, longer) and IV (outer lateral) with smooth phalangeal taper, pads, and 1-piece curved talons */
        for (const td of [[0.005 * s, 0.45, 0.052], [0.074 * s, 0.39, 0.045]]) {
          const ox = td[0], tLen = td[1], r0 = td[2];
          const kn1 = [x + ox * 0.58, 0.052, 0.055 + tLen * 0.46], tip = [x + ox, 0.036, 0.055 + tLen];
          K.rows('scale', [[x + ox * 0.22, 0.058, 0.045, r0 * 1.02, r0 * 0.88], [kn1[0], kn1[1] + 0.003, kn1[2], r0 * 0.92, r0 * 0.86], [tip[0], tip[1], tip[2], r0 * 0.68, r0 * 0.66]], 7, 7, C.k, { round: [0.06, 0.06] });
          K.el('skin', x + ox * 0.65, 0.012, 0.055 + tLen * 0.56, r0 * 0.72, 0.012, tLen * 0.36, 0x1c1512, { seg: 6 });
          K.rows('horn', [
            [tip[0] - ox * 0.03, tip[1] + 0.002, tip[2] - 0.028, r0 * 0.56, r0 * 0.60],
            [tip[0] + ox * 0.07, 0.029, tip[2] + 0.058, r0 * 0.38, r0 * 0.46],
            [tip[0] + ox * 0.12, 0.015, tip[2] + 0.098, r0 * 0.21, r0 * 0.25],
            [tip[0] + ox * 0.14, 0.006, tip[2] + 0.125, 0.0035, 0.0042]
          ], 7, 6, 0x1d1611, { round: [0.0, 0.16] });
        }
        /* Hyper-extended INNER MEDIAL Digit II (-s): welded ginglymus toe sheath + deeply socketed 1-piece recurved razor sickle talon */
        const d2a = [x - s * 0.072, 0.175, 0.155], d2b = [x - s * 0.078, 0.285, 0.245], d2c = [x - s * 0.078, 0.248, 0.345];
        K.rows('scale', [
          [x - s * 0.038, 0.076, 0.025, 0.046, 0.044],
          [0.45 * (x - s * 0.038) + 0.55 * d2a[0], 0.125, 0.092, 0.041, 0.041],
          [d2a[0], d2a[1], d2a[2], 0.039, 0.041]
        ], 6, 6, C.k, { round: [0.06, 0.04] });
        K.rows('horn', [
          [0.22 * (x - s * 0.038) + 0.78 * d2a[0], d2a[1] - 0.024, d2a[2] - 0.030, 0.030, 0.034],
          [d2a[0] - s * 0.002, d2a[1] + 0.018, d2a[2] + 0.016, 0.026, 0.033],
          [d2b[0], d2b[1], d2b[2], 0.019, 0.027],
          [d2c[0], d2c[1], d2c[2], 0.011, 0.017],
          [d2c[0], 0.135, d2c[2] + 0.055, 0.0028, 0.0036]
        ], 10, 6, 0x19130f, { round: [0.0, 0.16] });
        /* Posteromedial Hallux (Digit I) + socketed 1-piece curved talon */
        const hx1 = [x - s * 0.028, 0.056, -0.135];
        K.rows('scale', [[x - s * 0.015, 0.086, -0.035, 0.028, 0.028], [hx1[0], hx1[1], hx1[2], 0.018, 0.018]], 4, 5, C.k, { round: [0.06, 0.05] });
        K.rows('horn', [
          [hx1[0], hx1[1] + 0.004, hx1[2] + 0.018, 0.015, 0.016],
          [hx1[0], 0.040, -0.162, 0.009, 0.011],
          [hx1[0], 0.024, -0.185, 0.0028, 0.0032]
        ], 5, 5, 0x18120e, { round: [0.0, 0.16] });
      });
    }
    K.profile([[-3.4, 1.98, 0.025, 0.03], [-2.8, 2.02, 0.05, 0.055], [-2.1, 2.06, 0.09, 0.09], [-1.4, 2.06, 0.15, 0.16], [-0.8, 2.02, 0.22, 0.25], [-0.35, 2.02, 0.33, 0.4], [0.2, 1.96, 0.35, 0.46],
      [0.62, 1.98, 0.3, 0.38], [0.95, 2.1, 0.22, 0.26], [1.18, 2.32, 0.16, 0.17], [1.36, 2.52, 0.13, 0.14], [1.66, 2.67, 0.15, 0.16], [1.95, 2.62, 0.12, 0.125], [2.3, 2.53, 0.05, 0.05]]);
    A.anchor('saddle', K.P([0, 2.43, -0.05])); A.anchor('pack', K.P([0, 2.3, -0.7])); A.anchor('bridle', K.P([0, 2.6, 2.05])); A.anchor('chest', K.P([0, 1.9, 0.95]));
    A.anchor('lead', K.P([0, 2.53, 2.3])); A.anchor('headRoot', K.P([0, 2.12, 0.94])); A.anchor('tailRoot', K.P([0, 2.02, -0.78]));
  }
});

/* ====================================================================== the threehorn (Threehorn) */
const FA_RD_THREE = [
  { a: 0x6a6a42, b: 0xa8a078, d: 0x3a3a22, f: 0xb8402a, r: 0xe8c890, h: 0xe0d4b0, k: 0x2a2420 },     /* olive, a red frill */
  { a: 0x5a6068, b: 0x9aa0a0, d: 0x2a2e34, f: 0xd8a030, r: 0x2a2420, h: 0xe0d8c0, k: 0x1e1e20 },     /* slate, a gold frill */
  { a: 0x7a4a2a, b: 0xb89068, d: 0x3a2414, f: 0x2a6a8a, r: 0xe8e0c0, h: 0xe8dcc0, k: 0x241a14 }      /* rust-brown, a blue frill */
];
const FA_RD_THREE_T = [[-2.6, 2.72, 2.12, 0.34], [-1.8, 3.05, 1.38, 0.95], [-0.6, 3.02, 0.98, 1.25], [0.6, 2.78, 1.02, 1.2], [1.6, 2.42, 1.15, 0.95], [2.3, 2.05, 1.32, 0.6]];
faRdAnimal({
  key: 'threehorn', name: 'Threehorn', tribe: 'Threehorn', lore: 'Threehorn [triceratops]',
  note: 'a triceratops at its real size (9 m, the hips at 3 m, 9 t; the hyperjungle grows it no larger, it is already the largest of its kind): the brow horns, the short nose horn, the parrot beak and the great frill; the Threehorn tribe\'s draught beast and war mount, a rider in a saddle on the shoulders behind the frill, a howdah on the back. Not the Dalab tricorn (wild group), a smaller wild cousin of the south-west',
  tags: Object.assign({}, FA_RD_BIOME, { riparian: 'both', domestic: true, herdedBy: ['beast-riders'], diet: 'herbivore', feeding: 'browser', activity: 'diurnal', temperament: 'defensive',
    habitat: ['ground', 'marsh', 'pen'], locomotion: ['walks', 'runs', 'wades'] }),
  traits: { edible: true, milkable: false, tameable: true, rideable: true, draught: true, eggs: true },
  yields: { meat: { amount: 3600, note: 'an old or lamed beast culled: a feast for the whole ranch' }, eggs: { amount: 18, note: 'a clutch a year in a mound; most are hatched' },
    hide: { amount: 1, hideM2: 40, note: 'thick and pebbled: shields, boots, the howdah\'s covers' }, horn: { amount: 90, note: 'the brow horns and the frill\'s rim: lance butts, bows\' horn, cups' } },
  life: { maturity: 10, lifespan: 60, litter: 12, gestation: 120, note: 'eggs in a mound of rotting leaf; gestation: the incubation. A calf is herded with the ranch\'s stock for its first ten years before it is worked' },
  variants: 3, variantNames: ['olive, red frill', 'slate, gold frill', 'rust-brown, blue frill'],
  breeds: { draught: { scale: 1, mass: 9000, role: 'draught: the plough, the timber sledge, the beast lift\'s capstan; brow horns short' }, war: { scale: 1.08, mass: 11000, role: 'war mount and howdah beast: long brow horns' } },
  d: 9.1, h: 3.6, w: 2.85,
  data: { mass: 9000, legs: 4, speed: { walk: 1.3, run: 7 }, gait: { type: 'quadruped', stance: 'graviportal', pattern: 'amble', runPattern: 'amble', freq: 0.6, stride: 1.6 }, grazePitch: 0.35,
    idle: { headYaw: 0.2, headPitch: 0.04, tailYaw: 0.08 }, budget: 11000,
    herd: 'the ranch\'s herd of a dozen to forty, a bull kept apart; each worked beast has its own driver', fleeDistance: 0, aggression: 0.45, schedule: FA_RD_SCH.work },
  build: function (A) {
    const C = FA_RD_THREE[A.variant] || FA_RD_THREE[0], K = faRdKit(A), S = K.S, mix = faHiMix, F = 'scale', war = A.breed === 'war';
    const hide = (x, y, z, up) => { let c = mix(C.a, C.b, faHjSm(-0.2, -0.7, up)); const n = faNoise(x * 3, y * 3, z * 3);
      if (up > -0.2 && Math.sin(z * 2.2 + n * 2) > 0.7) c = mix(c, C.d, 0.55); return mix(c, C.d, 0.25 * n); };
    K.rows(F, K.trunk(FA_RD_THREE_T), 22, 20, null, { round: [0.08, 0.12], colf: (t, a, q) => hide(q[0] / S, q[1] / S, q[2] / S, Math.cos(a)) });
    for (const s of [-1, 1]) {
      K.el(F, s * 0.74, 1.88, 1.56, 0.36, 0.44, 0.46, C.a, { seg: 9 });
      K.el(F, s * 0.74, 2.38, -1.56, 0.44, 0.54, 0.56, C.a, { seg: 9 });
    }
    A.part('head', K.P([0, 1.75, 2.3]), () => {
      A.sculptSkull(F, {
        S: S, nt: 16, ns: 18, nTop: 2.55, lipFrac: 0.28, rictusT: 0.42, round: [0.08, 0.14],
        stations: [
          [2.04, 0.60, 2.28, 1.18],
          [2.70, 0.61, 2.36, 1.14],
          [3.28, 0.51, 2.18, 1.06],
          [3.84, 0.34, 1.82, 0.98],
          [4.26, 0.21, 1.42, 0.92],
          [4.44, 0.11, 1.18, 0.90]
        ],
        cheek: [0.46, 1.48, 3.05, 0.18, 0.22, 0.32, 0.20],
        eye: [0.45, 1.91, 3.16, 0.064], gaze: [0.84, 0.04, 0.54], eyeTilt: 0.10,
        brow: 0.48, jugal: 0.22, liner: 0.52,
        nostril: [0.14, 1.18, 4.18, 0.058],
        colf: (t, a, q) => hide(q[0] / S, q[1] / S, q[2] / S, Math.cos(a))
      });
      A.sculptEyes(F, {
        S: S, eye: [0.45, 1.91, 3.16, 0.064], gaze: [0.84, 0.04, 0.54], eyeTilt: 0.10,
        iris: 0xd49a28, sclera: 0x18120c, pupil: 'round',
        lidTop: C.d, lidBot: mix(C.a, C.d, 0.36)
      });
      K.co('horn', [0, 1.06, 4.32], [0, 0.86, 4.64], 0.13, 0.02, C.k, 7);
      K.el('mouth', 0, 1.02, 4.02, 0.15, 0.04, 0.24, 0x581e22, { seg: 6 });
      /* Socketed nasal horn boss + horn (zero air gap) */
      K.el(F, 0, 1.38, 3.98, 0.15, 0.14, 0.16, C.d, { seg: 7 });
      K.co('horn', [0, 1.36, 3.98], [0, 1.86, 4.26], 0.12, 0.02, C.h, 7);
      const bl = war ? 1.35 : 0.9;
      for (const s of [-1, 1]) {
        K.el(F, s * 0.29, 2.02, 2.98, 0.18, 0.17, 0.18, C.d, { seg: 7 });
        K.co('horn', [s * 0.28, 2.00, 2.96], [s * (0.3 + 0.15 * bl), 2.04 + 0.5 * bl, 3.0 + 1.05 * bl], 0.155, 0.02, C.h, 8);
        K.el('skin', s * 0.145, 1.18, 4.19, 0.042, 0.036, 0.060, 0x140e0c, { seg: 5, ry: s * 0.22 });
      }
      /* the frill: epoccipital hornlets rooted inside the 0.94 rim so none float off the polygon facets */
      const FC = [0, 2.5, 2.25], FT = -0.85;
      K.el(F, FC[0], FC[1], FC[2], 1.3, 1.0, 0.10, null, { seg: 20, rx: FT, colf: (x, y, z) => { const yl = (y * Math.cos(FT) + z * Math.sin(FT)) / S, r = Math.hypot(x / (1.3 * S), yl / 1.0), sp = Math.hypot(Math.abs(x / S) - 0.55, yl - 0.15);
        return r > 0.86 ? C.r : (sp < 0.2 ? (sp < 0.1 ? C.k : C.r) : mix(C.f, C.d, 0.3 * faNoise(x * 4, y * 4, 1))); } });
      for (let k = 0; k <= 12; k++) { const ph = -0.25 + (Math.PI + 0.5) * k / 12, rim = [1.21 * Math.cos(ph), 0.93 * Math.sin(ph), 0], out = [1.47 * Math.cos(ph), 1.15 * Math.sin(ph), 0];
        K.co('horn', faRdRotX(rim, FT, FC), faRdRotX(out, FT, FC), 0.095, 0.015, C.h, 5); }
    });
    A.part('jaw', K.P([0, 1.14, 3.56]), () => {
      K.rows(F, [[0, 1.14, 3.50, 0.24, 0.14], [0, 1.01, 3.95, 0.175, 0.11], [0, 0.94, 4.28, 0.10, 0.08]], 6, 8, mix(C.b, C.d, 0.2), { round: [0.1, 0.16] });
      K.co('horn', [0, 0.92, 4.24], [0, 0.81, 4.48], 0.09, 0.02, C.k, 6);
      K.el('mouth', 0, 1.03, 3.94, 0.12, 0.032, 0.21, 0x7c2a2e, { seg: 6 });
    });
    A.part('tail', K.P([0, 2.4, -2.50]), () => K.rows(F, [[0, 2.42, -2.38, 0.36, 0.32], [0, 2.12, -3.3, 0.22, 0.21], [0, 1.68, -3.95, 0.12, 0.12], [0, 1.28, -4.4, 0.05, 0.05]], 16, 12, null,
      { round: [0.08, 0.15], colf: (t, a, q) => hide(q[0] / S, q[1] / S, q[2] / S, Math.cos(a)) }));
    /* Graviportal Subunguligrade Columns: flared flush into cushioned pads + 4 front / 3 hind 'hoof' nails */
    const HIND = [[0.80, 2.38, -1.6, 0.5, 0.6], [0.9, 1.35, -1.24, 0.34, 0.36], [0.9, 0.55, -1.60, 0.25, 0.25], [0.9, 0.10, -1.49, 0.285, 0.31]];
    const FRONT = [[0.82, 1.88, 1.6, 0.4, 0.46], [1.10, 1.15, 1.38, 0.28, 0.28], [1.1, 0.5, 1.56, 0.21, 0.21], [1.1, 0.10, 1.65, 0.255, 0.28]];
    for (let i = 0; i < 4; i++) K.leg(i, i < 2 ? FRONT : HIND, (J) => {
      K.rows(F, J, 14, 12, null, { round: [0.1, 0.0], colf: (t, a, q) => hide(q[0] / S, q[1] / S, q[2] / S, 0.2 - t) });
      const f = J[J.length - 1], front = i < 2;
      K.el('skin', f[0], 0.10, f[2] + 0.02, front ? 0.27 : 0.30, 0.10, front ? 0.30 : 0.34, mix(C.a, C.d, 0.35), { seg: 12 });
      for (let k = 0; k < (front ? 4 : 3); k++) { const ang = (k - (front ? 1.5 : 1)) * 0.44; K.el('hoof', f[0] + Math.sin(ang) * 0.23, 0.06, f[2] + 0.02 + Math.cos(ang) * 0.26, 0.075, 0.06, 0.075, C.k, { seg: 6 }); }
    });
    K.profile([[-4.4, 1.28, 0.05, 0.05], [-3.95, 1.68, 0.12, 0.12], [-3.3, 2.12, 0.22, 0.21], [-2.6, 2.42, 0.34, 0.3], [-1.8, 2.22, 0.95, 0.84], [-0.6, 2.0, 1.25, 1.02], [0.6, 1.9, 1.2, 0.88],
      [1.6, 1.79, 0.95, 0.64], [2.3, 1.72, 0.6, 0.5], [2.7, 1.75, 0.6, 0.62], [3.3, 1.62, 0.5, 0.56], [3.85, 1.4, 0.34, 0.42], [4.28, 1.12, 0.2, 0.26], [4.45, 0.98, 0.09, 0.12]]);
    A.anchor('saddle', K.P([0, 2.8, 1.0])); A.anchor('howdah', K.P([0, 3.03, -0.7])); A.anchor('pack', K.P([0, 2.95, -1.6])); A.anchor('bridle', K.P([0, 1.1, 4.35]));
    A.anchor('chest', K.P([0, 1.6, 2.25])); A.anchor('harness', K.P([0, 2.42, 1.75])); A.anchor('trace', K.P([0, 1.6, -2.6]));
    A.anchor('lead', K.P([0, 0.95, 4.5])); A.anchor('headRoot', K.P([0, 1.75, 2.3])); A.anchor('tailRoot', K.P([0, 2.4, -2.50]));
  }
});

/* ====================================================================== the hardshell (Hardshell) */
const FA_RD_SHELL = [
  { a: 0xa8885a, g: 0x5a4430, c: 0xc8a878, k: 0x6a6258 },     /* ochre shell, grey hide */
  { a: 0x4a3e30, g: 0x241c14, c: 0xb8a078, k: 0x5a544c },     /* dark shell, pale rosettes */
  { a: 0x7a7a50, g: 0x3a3a24, c: 0x9aa070, k: 0x5e5a4a }      /* moss-streaked */
];
faRdAnimal({
  key: 'hardshell', name: 'Hardshell', tribe: 'Hardshell', lore: 'Hardshell [glyptodont]',
  note: 'a glyptodont grown large (5.3 m with the tail, the dome 2.1 m high, 3.5 t: Glyptodon is 3.3 m and 2 t): the high dome of fused rosette plates, a small armoured head under its front notch, short pillar legs, a ringed tail; the war breed carries Doedicurus\'s spiked tail club. Slow, steady and nearly unkillable: the Hardshell tribe\'s draught beast and a moving fort, a saddle frame or a howdah strapped on the dome',
  tags: Object.assign({}, FA_RD_BIOME, { riparian: 'both', domestic: true, herdedBy: ['beast-riders'], diet: 'herbivore', feeding: 'grazer', activity: 'diurnal', temperament: 'docile',
    habitat: ['ground', 'marsh', 'pen'], locomotion: ['walks', 'wades'] }),
  traits: { edible: true, milkable: false, tameable: true, rideable: true, draught: true, eggs: false },
  yields: { meat: { amount: 900, note: 'dark and fat, from a culled beast' }, hide: { amount: 1, hideM2: 6, note: 'the soft hide of the legs and belly' },
    horn: { amount: 450, note: 'the carapace of a beast that dies: a hut\'s roof, a cistern, a boat; its plates shields and bowls' } },
  life: { maturity: 6, lifespan: 50, litter: 1, gestation: 300, note: 'one calf, its shell soft for the first year' },
  variants: 3, variantNames: ['ochre shell', 'dark shell, pale rosettes', 'moss-streaked'],
  breeds: { draught: { scale: 1, mass: 3500, role: 'draught and pack: the plough, the ranch\'s carts' }, war: { scale: 1.06, mass: 4200, role: 'war beast: the spiked tail club, a howdah of archers' } },
  d: 5.25, h: 2.15, w: 2.6,
  data: { mass: 3500, legs: 4, speed: { walk: 0.9, run: 3 }, gait: { type: 'quadruped', stance: 'graviportal', pattern: 'amble', runPattern: 'amble', freq: 0.7, stride: 0.6 }, grazePitch: 0.5,
    idle: { headYaw: 0.25, headPitch: 0.05, tailYaw: 0.12 }, budget: 10000,
    herd: 'the ranch\'s herd of ten to thirty, grazing the cleared ground round the fields; drawn into a ring round the calves when threatened', fleeDistance: 0, aggression: 0.15, schedule: FA_RD_SCH.work },
  build: function (A) {
    const C = FA_RD_SHELL[A.variant] || FA_RD_SHELL[0], K = faRdKit(A), S = K.S, mix = faHiMix, war = A.breed === 'war';
    const Z0 = -0.05, RX = 1.18, RZ = 1.62, TOP = 2.12;
    const rimY = (dz) => 0.5 + 0.38 * Math.pow(Math.max(0, dz), 2) + 0.1 * Math.pow(Math.max(0, -dz), 2);
    const dome = (u, v) => { const th = -TAU * u, dx = Math.cos(th), dz = Math.sin(th), hr = Math.pow(Math.sin(v * Math.PI / 2), 0.7) * (1 + 0.05 * Math.pow(v, 6)), ry = rimY(dz);
      return [RX * hr * dx, ry + (TOP - ry) * Math.pow(Math.cos(v * Math.PI / 2), 0.9), Z0 + RZ * hr * dz]; };
    const rosette = (u, v) => {
      if (v > 0.93) return C.g;
      const cu = u * 30 + ((Math.floor(v * 8) & 1) ? 0.5 : 0), cv = v * 8, du = cu - Math.floor(cu) - 0.5, dv = cv - Math.floor(cv) - 0.5, d = Math.hypot(du, dv * 1.1);
      const base = mix(C.a, C.g, 0.25 * faNoise(u * 20, v * 8, 2));
      return d > 0.43 ? C.g : (d < 0.17 ? C.c : base); };
    A.sheet('scale', (u, v) => K.P(dome(u, v)), 48, 14, null, { colf: rosette });
    { const rim = t => K.P(dome(t, 1)); faHjTube(A, 'scale', rim, () => [0.07 * S, 0.06 * S], 48, 6, C.g); }
    K.el('skin', 0, 1.0, -0.05, 1.05, 0.55, 1.62, C.k, { seg: 14 });
    A.part('head', K.P([0, 0.95, 1.45]), () => {
      A.sculptSkull('skin', {
        S: S, nt: 13, ns: 16, nTop: 2.50, lipFrac: 0.28, rictusT: 0.36, round: [0.08, 0.18],
        stations: [
          [1.24, 0.36, 1.32, 0.62],
          [1.62, 0.32, 1.24, 0.60],
          [1.90, 0.27, 1.13, 0.59],
          [2.12, 0.195, 0.96, 0.58],
          [2.26, 0.125, 0.79, 0.58]
        ],
        cheek: [0.24, 0.74, 1.76, 0.10, 0.12, 0.18, 0.20],
        eye: [0.225, 0.92, 1.94, 0.040], gaze: [0.80, 0.06, 0.60], eyeTilt: 0.10,
        brow: 0.42, jugal: 0.20, liner: 0.50,
        nostril: [0.042, 0.67, 2.24, 0.026],
        colf: (t, a) => mix(C.k, C.g, 0.18 * Math.max(0, -Math.cos(a)))
      });
      A.sculptEyes('skin', {
        S: S, eye: [0.225, 0.92, 1.94, 0.040], gaze: [0.80, 0.06, 0.60], eyeTilt: 0.10,
        iris: 0x8c5c28, sclera: 0x16100c, pupil: 'round',
        lidTop: C.g, lidBot: C.k
      });
      /* Tessellated dorsal cephalic shield casquette (seated cleanly above the lateral orbital sockets) */
      K.el('scale', 0, 1.07, 1.84, 0.22, 0.10, 0.25, null, { seg: 12, rx: 0.14, colf: (x, y, z) => (Math.sin(x / S * 30) * Math.sin(z / S * 30) > 0.3 ? C.g : C.a) });
      K.el('skin', 0, 0.67, 2.245, 0.078, 0.048, 0.036, 0x26201c, { seg: 7 });
      K.el('mouth', 0, 0.61, 2.08, 0.088, 0.024, 0.14, 0x561e20, { seg: 6 });
      for (const s of [-1, 1]) {
        K.el('skin', s * 0.040, 0.665, 2.265, 0.020, 0.016, 0.018, 0x120c0a, { seg: 5 });
        K.el('skin', s * 0.225, 1.08, 1.66, 0.062, 0.062, 0.030, C.k, { seg: 6 });
      }
    });
    A.part('jaw', K.P([0, 0.61, 1.86]), () => {
      K.rows('skin', [[0, 0.61, 1.82, 0.148, 0.072], [0, 0.575, 2.04, 0.116, 0.062], [0, 0.568, 2.195, 0.076, 0.044]], 5, 8, mix(C.k, C.g, 0.2), { round: [0.1, 0.2] });
      K.el('mouth', 0, 0.595, 2.04, 0.074, 0.020, 0.12, 0x7c2a2e, { seg: 5 });
    });
    A.part('tail', K.P([0, 0.9, -1.56]), () => {
      const ring = t => (Math.sin(t * 30) > 0.2 ? C.a : C.g);
      if (!war) K.rows('horn', [[0, 0.92, -1.48, 0.33, 0.31], [0, 0.8, -2.05, 0.24, 0.23], [0, 0.66, -2.5, 0.16, 0.16], [0, 0.55, -2.85, 0.09, 0.09]], 18, 12, null, { round: [0.08, 0.15], colf: ring });
      else { K.rows('horn', [[0, 0.92, -1.48, 0.33, 0.31], [0, 0.82, -1.95, 0.22, 0.22], [0, 0.76, -2.3, 0.2, 0.2]], 12, 12, null, { round: [0.08, 0.06], colf: ring });
        K.el('horn', 0, 0.76, -2.58, 0.34, 0.3, 0.42, C.a, { seg: 12 });
        for (let k = 0; k < 8; k++) { const a = k / 8 * TAU, dx = Math.cos(a), dy = Math.sin(a), b = [dx * 0.26, 0.76 + dy * 0.22, -2.62];
          K.co('horn', b, [dx * 0.55, 0.76 + dy * 0.48, -2.72], 0.075, 0.01, C.c, 5); }
        K.co('horn', [0, 0.76, -2.90], [0, 0.76, -3.15], 0.085, 0.01, C.c, 5); }
    });
    const FRONT = [[0.62, 1.1, 1.0, 0.25, 0.27], [0.68, 0.5, 1.06, 0.24, 0.24], [0.7, 0.07, 1.12, 0.26, 0.28]], HIND = [[0.62, 1.12, -0.95, 0.27, 0.31], [0.7, 0.52, -0.84, 0.27, 0.27], [0.72, 0.07, -0.90, 0.27, 0.29]];
    for (let i = 0; i < 4; i++) K.leg(i, i < 2 ? FRONT : HIND, (J) => {
      K.rows('skin', J, 10, 12, C.k, { round: [0.1, 0.0] });
      const f = J[J.length - 1];
      K.el('skin', f[0], 0.075, f[2] + 0.02, 0.27, 0.075, 0.30, mix(C.k, C.g, 0.22), { seg: 10 });
      for (let k = -1.5; k <= 1.5; k += 1) K.el('hoof', f[0] + k * 0.095, 0.045, f[2] + 0.25 - 0.018 * k * k, 0.055, 0.045, 0.068, 0x1e1a14, { seg: 6 });
    });
    K.profile([[-2.9, 0.55, 0.09, 0.09], [-2.5, 0.66, 0.16, 0.16], [-2.05, 0.8, 0.24, 0.23], [-1.55, 1.1, 0.7, 0.6], [-0.9, 1.3, 1.08, 0.8], [-0.05, 1.31, 1.18, 0.81], [0.8, 1.3, 1.08, 0.75],
      [1.4, 1.1, 0.6, 0.45], [1.62, 0.92, 0.32, 0.33], [1.9, 0.86, 0.27, 0.3], [2.12, 0.74, 0.2, 0.24], [2.26, 0.62, 0.13, 0.16]]);
    A.anchor('saddle', K.P([0, 2.12, 0.15])); A.anchor('howdah', K.P([0, 2.1, -0.15])); A.anchor('pack', K.P([0, 1.9, -0.95])); A.anchor('bridle', K.P([0, 0.75, 2.15]));
    A.anchor('chest', K.P([0, 0.85, 1.42])); A.anchor('harness', K.P([0, 1.2, 1.45])); A.anchor('trace', K.P([0, 0.9, -1.6]));
    A.anchor('lead', K.P([0, 0.62, 2.3])); A.anchor('headRoot', K.P([0, 0.95, 1.45])); A.anchor('tailRoot', K.P([0, 0.9, -1.56]));
  }
});

/* ====================================================================== the jungle mammoth (Mammoth) */
const FA_RD_MAMMOTH = [
  { a: 0x7a4a2a, k: 0x4a3a30, d: 0x2a1c12, i: 0xe8dcc0, hairy: 1 },     /* russet: the hair on the head, the hump and the flanks */
  { a: 0x6a6660, k: 0x6a6660, d: 0x3a3834, i: 0xe0d4b8, hairy: 0 },     /* grey, near bare */
  { a: 0x3a2a20, k: 0x3a3028, d: 0x1a120c, i: 0xd8c8a8, hairy: 1 }      /* dark brown */
];
const FA_RD_MAMMOTH_T = [[-2.05, 2.9, 1.95, 0.5], [-1.5, 3.2, 1.5, 0.98], [-0.4, 3.55, 1.32, 1.18], [0.7, 3.98, 1.42, 1.14], [1.45, 3.85, 1.65, 0.92], [1.9, 3.5, 2.0, 0.7]];
faRdAnimal({
  key: 'jungle-mammoth', name: 'Jungle mammoth', tribe: 'Mammoth', lore: 'Mammoth',
  note: 'the lore names only the tribe, and a woolly mammoth would cook in the hyperjungle, so the beast is chosen: a mammoth of the hot lowland on the Columbian mammoth\'s frame (4 m at the shoulder, 9 t), the domed head and the sloping back, the long spiralled tusks, its hair thin and russet on the head, the hump and the flanks (one variant near bare); the Mammoth tribe\'s war beast and heavy draught, a mahout on the neck and a howdah on the back',
  tags: Object.assign({}, FA_RD_BIOME, { riparian: 'both', domestic: true, herdedBy: ['beast-riders'], diet: 'herbivore', feeding: 'browser', activity: 'diurnal', temperament: 'defensive',
    habitat: ['ground', 'marsh', 'shallows', 'pen'], locomotion: ['walks', 'runs', 'wades', 'swims'] }),
  traits: { edible: true, milkable: false, tameable: true, rideable: true, draught: true, eggs: false },
  yields: { meat: { amount: 3000, note: 'only from a beast that dies or is culled lame' }, ivory: { amount: 160, note: 'the pair of tusks: the Beast Riders\' carving, a chief\'s gifts' },
    hair: { amount: 6, note: 'the moulted hair, spun for rope and felt' }, hide: { amount: 1, hideM2: 45, note: 'thick: shields, the howdah\'s armour' } },
  life: { maturity: 12, lifespan: 65, litter: 1, gestation: 640, note: 'a calf every five years; the tribe keeps cow herds and works the bulls' },
  variants: 3, variantNames: ['russet-haired', 'grey, near bare', 'dark brown'],
  breeds: { riding: { scale: 1, mass: 9000, role: 'riding and draught: a mahout on the neck, a howdah or a load on the back' }, war: { scale: 1.08, mass: 11500, role: 'war beast: the longest tusks, a fighting howdah' } },
  d: 7.7, h: 4.35, w: 2.65,
  data: { mass: 9000, legs: 4, speed: { walk: 1.5, run: 6 }, gait: { type: 'quadruped', stance: 'graviportal', pattern: 'amble', runPattern: 'amble', freq: 0.55, stride: 1.4 }, grazePitch: 0.22,
    idle: { headYaw: 0.15, headPitch: 0.04, tailYaw: 0.15 }, budget: 10000,
    herd: 'cow herds of eight to twenty with their calves under a matriarch; the worked bulls kept singly, each with its mahout', fleeDistance: 0, aggression: 0.35, schedule: FA_RD_SCH.work },
  build: function (A) {
    const C = FA_RD_MAMMOTH[A.variant] || FA_RD_MAMMOTH[0], K = faRdKit(A), S = K.S, mix = faHiMix, war = A.breed === 'war';
    const F = C.hairy ? 'shag' : 'skin', coat = (up, n) => mix(C.hairy ? C.a : C.k, C.d, 0.25 * n + 0.2 * faHjSm(-0.2, -0.8, up));
    const T = K.trunk(FA_RD_MAMMOTH_T);
    K.rows(F, T, 18, 16, null, Object.assign({ round: [0.10, 0.12], colf: (t, a, q) => coat(Math.cos(a), faNoise(q[0] / S * 2, q[1] / S * 2, q[2] / S * 2)) }, C.hairy ? { shag: [0.035, 2.2] } : {}));
    if (C.hairy) { const L = [], tr = faHjCR(T);
      for (let k = 0; k < 17; k++) for (const s of [-1, 1]) for (const a0 of [0.95, 1.35, 1.75]) { const j = faHash(k, s, a0), q = tr(0.1 + 0.8 * (k + 0.6 * j) / 17), a = a0 + 0.18 * (faHash(a0, k, s) - 0.5);
        L.push({ at: K.P([s * q[3] * Math.sin(a) * 0.96, q[1] + q[4] * Math.cos(a) * 0.96, q[2]]), dir: [s * (0.15 + 0.2 * j), -1, 0.15 * (j - 0.5)], len: (0.6 + 0.45 * faHash(s, a0, k)) * S, w: (0.16 + 0.08 * j) * S, col: mix(C.a, C.d, 0.45 * faHash(k, a0, s)), curl: 0.08, side: [0.3 * s, 0, 1] }); }
      A.locks('hair', L); }
    A.part('head', K.P([0, 3.05, 1.75]), () => {
      A.sculptSkull(F, {
        S: S, nt: 14, ns: 16, nTop: 2.15, lipFrac: 0.34, rictusT: 0.48, round: [0.08, 0.02],
        stations: [
          [1.52, 0.84, 3.94, 2.08],
          [1.98, 0.78, 4.22, 2.26],
          [2.32, 0.66, 4.10, 2.38],
          [2.58, 0.48, 3.52, 2.38],
          [2.76, 0.35, 3.04, 2.34]
        ],
        cheek: [0.54, 2.76, 2.18, 0.22, 0.28, 0.26, 0.18],
        eye: [0.56, 3.24, 2.36, 0.054], gaze: [0.82, 0.02, 0.57], eyeTilt: 0.08,
        brow: 0.46, jugal: 0.22, liner: 0.52,
        colf: (t, a, q) => coat(Math.cos(a), 0.25 + 0.2 * faNoise(q[0] / S * 3, q[1] / S * 3, q[2] / S * 3))
      });
      A.sculptEyes('skin', {
        S: S, eye: [0.56, 3.24, 2.36, 0.054], gaze: [0.82, 0.02, 0.57], eyeTilt: 0.08,
        iris: 0x8e5a26, sclera: 0x16100c, pupil: 'round',
        lidTop: C.d, lidBot: C.k
      });
      K.el('mouth', 0, 2.46, 2.54, 0.15, 0.042, 0.18, 0x581e22, { seg: 5 });
      /* Socketed maxillary tusk alveoli + spiralled ivory tusks */
      const tk = war ? 1.18 : 1;
      for (const s of [-1, 1]) {
        K.rows(F, [[s * 0.34, 2.74, 2.48, 0.21, 0.22], [s * 0.38, 2.48, 2.74, 0.18, 0.18]], 4, 7, mix(C.k, C.d, 0.2), { round: [0.1, 0.1] });
        const R = [[0.36, 2.6, 2.62, 0.15], [0.46, 2.0, 3.15, 0.14], [0.72, 1.55, 3.8, 0.12], [1.0, 1.6, 4.45, 0.095], [1.05, 2.0, 4.9, 0.07], [0.85, 2.4, 5.05, 0.04]]
          .map((q, k) => k ? [s * (0.36 + (q[0] - 0.36) * tk), 2.6 + (q[1] - 2.6) * tk, 2.62 + (q[2] - 2.62) * tk, q[3], q[3]] : [s * q[0], q[1], q[2], q[3], q[3]]);
        K.rows('horn', R, 16, 9, C.i, { round: [0, 0.1] });
      }
      if (!C.hairy) A.locks('hair', [0, 1, 2, 3, 4].map(k => ({ at: K.P([(k - 2) * 0.12, 4.18, 2.0 - 0.05 * Math.abs(k - 2)]), dir: [(k - 2) * 0.3, 0.4, -1], len: 0.45 * S, w: 0.18 * S, col: C.d, curl: 0.3 })));
      else A.locks('hair', [0, 1, 2, 3, 4, 5, 6].map(k => ({ at: K.P([(k - 3) * 0.13, 4.18 - 0.02 * Math.abs(k - 3), 2.05 - 0.06 * Math.abs(k - 3)]), dir: [(k - 3) * 0.35, 0.3, -1], len: 0.6 * S, w: 0.22 * S, col: C.a, curl: 0.3 })));
    });
    /* Hinged triangular proboscidean lower lip ('jaw') + monotonically tapered 2-stage muscular trunk ('prob' -> 'probTip') */
    A.part('jaw', K.P([0, 2.44, 2.34]), () => {
      K.rows('skin', [[0, 2.44, 2.30, 0.22, 0.12], [0, 2.34, 2.54, 0.16, 0.09], [0, 2.31, 2.71, 0.09, 0.065]], 5, 7, C.k, { round: [0.1, 0.2] });
      K.el('mouth', 0, 2.39, 2.52, 0.11, 0.030, 0.15, 0x7c2a2e, { seg: 5 });
    });
    const trunkCol = t => (Math.sin(t * 52) > 0.55 ? mix(C.k, C.d, 0.35) : C.k);
    A.part('prob', K.P([0, 2.68, 2.74]), () => {
      K.rows('skin', [[0, 2.76, 2.60, 0.38, 0.39], [0, 2.68, 2.76, 0.34, 0.35], [0, 2.20, 2.94, 0.26, 0.26], [0, 1.62, 3.04, 0.20, 0.20], [0, 1.30, 3.03, 0.17, 0.17]], 11, 10, null, { round: [0.06, 0], colf: trunkCol });
    });
    A.part('probTip', K.P([0, 1.34, 3.03]), () => {
      K.rows('skin', [[0, 1.38, 3.03, 0.17, 0.17], [0, 1.02, 3.01, 0.145, 0.145], [0, 0.64, 2.93, 0.115, 0.115], [0, 0.45, 2.99, 0.095, 0.095], [0, 0.42, 3.12, 0.078, 0.078]], 9, 9, null, { round: [0, 0.12], colf: trunkCol });
      K.co('skin', [0, 0.46, 3.11], [0, 0.49, 3.20], 0.032, 0.008, C.k, 5);
      for (const s of [-1, 1]) K.el('skin', s * 0.028, 0.415, 3.155, 0.02, 0.018, 0.02, 0x160e0c, { seg: 4 });
    });
    for (const s of [-1, 1]) A.part(s > 0 ? 'earL' : 'earR', K.P([s * 0.68, 3.45, 1.85]), () => K.el(F, s * 0.72, 3.32, 1.8, 0.08, 0.38, 0.3, C.hairy ? mix(C.a, C.d, 0.35) : mix(C.k, C.d, 0.2), { seg: 10, rz: s * 0.12 }));
    A.part('tail', K.P([0, 2.75, -2.02]), () => { K.rows('skin', [[0, 2.78, -1.94, 0.14, 0.14], [0, 2.3, -2.3, 0.08, 0.08], [0, 1.85, -2.42, 0.055, 0.055], [0, 1.55, -2.45, 0.04, 0.04]], 10, 7, C.k, { round: [0.08, 0.1] });
      A.locks('hair', [-1, 0, 1].map(k => ({ at: K.P([k * 0.03, 1.6, -2.45]), dir: [k * 0.2, -1, -0.1], len: 0.4 * S, w: 0.1 * S, col: C.d, curl: 0.1 }))); });
    /* Graviportal Subunguligrade Pillar Limbs: flared flush into the broad cushion pad (zero ankle pinch!) + 5 front / 4 hind arched 'hoof' nail shields */
    const FRONT = [[0.64, 2.42, 1.05, 0.5, 0.55], [0.7, 1.4, 0.98, 0.42, 0.42], [0.7, 0.52, 1.08, 0.37, 0.37], [0.7, 0.08, 1.12, 0.425, 0.445]];
    const HIND = [[0.68, 2.32, -1.45, 0.55, 0.62], [0.74, 1.3, -1.25, 0.43, 0.43], [0.72, 0.52, -1.38, 0.37, 0.37], [0.72, 0.08, -1.34, 0.425, 0.445]];
    for (let i = 0; i < 4; i++) K.leg(i, i < 2 ? FRONT : HIND, (J) => {
      K.rows(F, J, 11, 11, null, { round: [0.12, 0.0], colf: (t) => coat(0, 0.2 + 0.4 * t) });
      const f = J[J.length - 1], front = i < 2, nNails = front ? 5 : 4;
      K.el('skin', f[0], 0.11, f[2], 0.435, 0.11, 0.455, mix(C.k, C.d, 0.30), { seg: 9 });
      K.el('skin', f[0], 0.028, f[2], 0.442, 0.028, 0.462, mix(C.k, C.d, 0.56), { seg: 9 });
      for (let k = 0; k < nNails; k++) {
        const ang = (k - (nNails - 1) * 0.5) * (front ? 0.34 : 0.40);
        const nx = f[0] + Math.sin(ang) * 0.375, nz = f[2] + Math.cos(ang) * 0.395;
        K.el('skin', nx * 0.94 + f[0] * 0.06, 0.112, nz * 0.94 + f[2] * 0.06, 0.088, 0.042, 0.076, mix(C.k, C.d, 0.42), { seg: 4, ry: ang });
        K.el('hoof', nx, 0.062, nz, 0.078, 0.060, 0.068, 0xd8ccb0, { seg: 5, ry: ang, rx: 0.16 });
      }
    });
    K.profile([[-2.45, 1.55, 0.04, 0.04], [-2.3, 2.3, 0.08, 0.08], [-2.05, 2.42, 0.5, 0.48], [-1.5, 2.35, 0.98, 0.85], [-0.4, 2.43, 1.18, 1.12], [0.7, 2.7, 1.14, 1.28], [1.45, 2.75, 0.92, 1.1],
      [1.9, 2.75, 0.7, 0.75], [2.0, 3.25, 0.78, 1.0], [2.3, 3.25, 0.68, 0.88], [2.6, 2.95, 0.5, 0.62], [2.78, 2.62, 0.36, 0.4]]);
    A.anchor('saddle', K.P([0, 4.0, 1.5])); A.anchor('howdah', K.P([0, 3.88, 0.15])); A.anchor('pack', K.P([0, 3.5, -1.1])); A.anchor('bridle', K.P([0, 3.3, 2.5]));
    A.anchor('chest', K.P([0, 2.3, 1.75])); A.anchor('harness', K.P([0, 3.6, 1.35])); A.anchor('trace', K.P([0, 2.4, -2.02]));
    A.anchor('lead', K.P([0, 0.45, 3.1])); A.anchor('headRoot', K.P([0, 3.05, 1.75])); A.anchor('tailRoot', K.P([0, 2.75, -2.02]));
  }
});
