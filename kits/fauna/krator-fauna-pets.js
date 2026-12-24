/* ======================================================================
   Krator Fauna: pets (kits/fauna/krator-fauna-pets.js)
   The dog and the cat: the farm's two small companions (the shepherd's dog of the sheepfold, the cat of the granary and the
   stall). Both carry baked Meshy models (models/dog.json, models/cat.json, packed by models_pack.py from the rigs made by
   rig/qmodel.py: four legs with planted feet, a head and a tail, perch / graze / walk clips) plus procedural digitigrade
   fallbacks for bundles built without models (mdl=False).
   ====================================================================== */
function faPtLerp(a, b) { return function (t) { return [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t]; }; }
ANIMAL({
  key: 'dog', name: 'Dog', group: 'pets',
  tags: { biomes: ['nhighlands', 'nwlowlands', 'hyperjungle'], koppen: ['Cfb', 'Dfb', 'Dfc', 'Af'], aridity: ['semiarid', 'subhumid', 'humid'], climate: ['temperate', 'cold', 'hypertropic'], riparian: 'non', abyssal: false,
    domestic: true, herdedBy: [], diet: 'omnivore', feeding: 'scavenger', activity: 'cathemeral', temperament: 'wary',
    habitat: ['ground', 'pen'], locomotion: ['walks', 'runs', 'leaps'] },
  size: { length: 0.95, height: 0.65 },
  source: [{ build: 'kits/fauna', file: 'models/dog.json', lines: '-', note: 'a Meshy text-to-3D model (a tan and black shepherd type), split and rigged by rig/qmodel.py' }],
  traits: { edible: false, milkable: false, tameable: true, rideable: false, draught: false, eggs: false },
  yields: {},
  life: { maturity: 1.5, lifespan: 13, litter: 6, gestation: 63, note: 'a bitch whelps once a year; the shepherd keeps one pup in a litter' },
  variants: 1, variantNames: ['farm dog, tan and black'],
  w: 0.22, d: 0.85, h: 0.7,
  variantDims: [{ w: 0.22, d: 0.85, h: 0.7 }],
  models: { 0: 'dog' }, modelData: { 0: { budget: 12000 } },
  data: { mass: 22, legs: 4, speed: { walk: 1.1, run: 9 }, gait: { type: 'quadruped', stance: 'digitigrade', pattern: 'walk', runPattern: 'gallop', freq: 1.7, stride: 0.45 }, grazePitch: 0.7,
    herd: 'one or two to a farm; the sheepfold keeps a dog to a shepherd', fleeDistance: 4, aggression: 0.2,
    schedule: ['REST', 'REST', 'REST', 'REST', 'REST', 'REST', 'IDLE', 'IDLE', 'GRAZE', 'IDLE', 'IDLE', 'REST', 'REST', 'IDLE', 'IDLE', 'IDLE', 'IDLE', 'IDLE', 'IDLE', 'REST', 'REST', 'REST', 'REST', 'REST'] },
  build: function (A) {
    const S = A.S, P = p => [p[0] * S, p[1] * S, p[2] * S], tan = 0xb48248, saddle = 0x26201c, cream = 0xdcc8a8, dark = 0x181412;
    A.tube('coat', t => P([0, 0.43 + 0.02 * Math.sin(Math.PI * t), -0.27 + 0.50 * t]),
      t => { const s = Math.sin(Math.PI * (0.08 + 0.84 * t)); return [(0.045 + 0.052 * s) * S, (0.055 + 0.068 * s) * S]; }, 10, 12, null,
      { caps: true, colf: (t, a) => Math.cos(a) < -0.45 ? cream : (Math.cos(a) > 0.2 && t > 0.18 && t < 0.82 ? saddle : tan) });
    A.part('head', P([0, 0.48, 0.20]), () => {
      A.tube('coat', faPtLerp(P([0, 0.45, 0.18]), P([0, 0.56, 0.27])), t => [(0.058 - 0.01 * t) * S, (0.068 - 0.012 * t) * S], 4, 10, null,
        { caps: true, colf: (t, a) => Math.cos(a) < -0.35 ? cream : tan });
      A.ellip('sleek', 0, 0.575 * S, 0.295 * S, 0.052 * S, 0.05 * S, 0.062 * S, tan, { seg: 10 });
      A.tube('sleek', faPtLerp(P([0, 0.56, 0.33]), P([0, 0.545, 0.405])), t => [(0.032 - 0.014 * t) * S, (0.028 - 0.011 * t) * S], 4, 8, saddle, { caps: true });
      A.ellip('skin', 0, 0.548 * S, 0.41 * S, 0.012 * S, 0.01 * S, 0.01 * S, dark, { seg: 6 });
      A.part('jaw', P([0, 0.535, 0.32]), () => {
        A.cone('sleek', P([0, 0.535, 0.32]), P([0, 0.528, 0.398]), 0.024 * S, 0.011 * S, saddle, 7);
        A.ellip('mouth', 0, 0.538 * S, 0.365 * S, 0.012 * S, 0.004 * S, 0.03 * S, 0xa84c52, { seg: 5 });
      });
      for (const s of [-1, 1]) {
        A.ellip('mouth', s * 0.005 * S, 0.549 * S, 0.418 * S, 0.003 * S, 0.004 * S, 0.003 * S, 0x080606, { seg: 4 });
        A.ellip('sleek', s * 0.034 * S, 0.592 * S, 0.328 * S, 0.009 * S, 0.005 * S, 0.011 * S, saddle, { seg: 5 });
        A.ellip('eye', s * 0.036 * S, 0.585 * S, 0.33 * S, 0.008 * S, 0.008 * S, 0.009 * S, 0x583618, { seg: 6 });
        A.ellip('eye', s * 0.041 * S, 0.585 * S, 0.333 * S, 0.0035 * S, 0.0045 * S, 0.0045 * S, 0x060504, { seg: 5 });
        A.part(s > 0 ? 'earL' : 'earR', P([s * 0.034, 0.615, 0.28]), () => {
          A.cone('sleek', P([s * 0.034, 0.61, 0.28]), P([s * 0.052, 0.675, 0.275]), 0.022 * S, 0.004 * S, saddle, 6);
          A.cone('skin', P([s * 0.036, 0.614, 0.286]), P([s * 0.05, 0.664, 0.281]), 0.013 * S, 0.003 * S, 0xb8867c, 5);
        });
      }
    });
    A.part('tail', P([0, 0.45, -0.26]), () => {
      A.tube('coat', t => P([0, 0.45 - 0.13 * t + 0.05 * t * t, -0.26 - 0.15 * t]), t => [(0.024 - 0.011 * t) * S, (0.026 - 0.012 * t) * S], 6, 7, saddle, { caps: true });
    });
    for (const [x, z, front, i] of [[0.058, 0.16, 1, 0], [-0.058, 0.16, 1, 1], [0.06, -0.20, 0, 2], [-0.06, -0.20, 0, 3]]) {
      const J = front ? [P([x, 0.42, z]), P([x, 0.28, z - 0.02]), P([x, 0.11, z - 0.008]), P([x, 0.026, z + 0.014])]
        : [P([x, 0.44, z]), P([x, 0.30, z + 0.04]), P([x, 0.165, z - 0.055]), P([x, 0.026, z - 0.022])];
      const R = front ? [0.034, 0.022, 0.014, 0.013] : [0.044, 0.026, 0.015, 0.013];
      A.part('leg' + i, J[0], () => {
        for (let q = 0; q < 3; q++) {
          A.tube('sleek', faPtLerp(J[q], J[q + 1]), t => { const r = (R[q] + (R[q + 1] - R[q]) * t) * S; return [r * 0.9, r * 1.08]; }, 2, 7, tan, { caps: true });
        }
        const f = J[3];
        A.ellip('sleek', f[0], 0.018 * S, f[2] + 0.008 * S, 0.016 * S, 0.014 * S, 0.02 * S, tan, { seg: 6 });
        A.ellip('skin', f[0], 0.006 * S, f[2] + 0.006 * S, 0.013 * S, 0.006 * S, 0.016 * S, dark, { seg: 5 });
        for (let k = 0; k < 4; k++) {
          const dx = (k - 1.5) * 0.007 * S, tz = f[2] + 0.024 * S - Math.abs(k - 1.5) * 0.003 * S;
          A.ellip('sleek', f[0] + dx, 0.01 * S, tz, 0.0055 * S, 0.007 * S, 0.008 * S, cream, { seg: 4 });
          A.cone('horn', [f[0] + dx, 0.008 * S, tz + 0.005 * S], [f[0] + dx, 0.002 * S, tz + 0.012 * S], 0.0025 * S, 0.0007 * S, dark, 4);
        }
      });
    }
    A.anchor('lead', P([0, 0.50, 0.25])); A.anchor('headRoot', P([0, 0.48, 0.20])); A.anchor('tailRoot', P([0, 0.45, -0.26]));
  }
});
ANIMAL({
  key: 'cat', name: 'Cat', group: 'pets',
  tags: { biomes: ['nhighlands', 'nwlowlands', 'hyperjungle'], koppen: ['Cfb', 'Dfb', 'Af'], aridity: ['semiarid', 'subhumid', 'humid'], climate: ['temperate', 'hypertropic'], riparian: 'non', abyssal: false,
    domestic: true, herdedBy: [], diet: 'carnivore', feeding: 'predator', activity: 'crepuscular', temperament: 'skittish',
    habitat: ['ground', 'pen', 'rock'], locomotion: ['walks', 'runs', 'climbs', 'leaps'] },
  size: { length: 0.5, height: 0.28 },
  source: [{ build: 'kits/fauna', file: 'models/cat.json', lines: '-', note: 'a Meshy text-to-3D model (a grey-brown tabby), split and rigged by rig/qmodel.py' }],
  traits: { edible: false, milkable: false, tameable: true, rideable: false, draught: false, eggs: false },
  yields: {},
  life: { maturity: 1, lifespan: 14, litter: 4, gestation: 65, note: 'the granary cat keeps the rats down; a queen has two or three litters a year' },
  variants: 1, variantNames: ['tabby'],
  w: 0.14, d: 0.5, h: 0.38,
  variantDims: [{ w: 0.14, d: 0.5, h: 0.38 }],
  models: { 0: 'cat' }, modelData: { 0: { budget: 12000 } },
  data: { mass: 4, legs: 4, speed: { walk: 0.8, run: 8 }, gait: { type: 'quadruped', stance: 'digitigrade', pattern: 'stalk', runPattern: 'gallop', freq: 2.0, stride: 0.25 }, grazePitch: 0.7,
    herd: 'alone; a granary keeps two or three', fleeDistance: 5, aggression: 0.15,
    schedule: ['HUNT', 'HUNT', 'REST', 'REST', 'REST', 'REST', 'IDLE', 'REST', 'REST', 'REST', 'REST', 'REST', 'REST', 'REST', 'REST', 'IDLE', 'IDLE', 'HUNT', 'HUNT', 'HUNT', 'IDLE', 'REST', 'HUNT', 'HUNT'] },
  build: function (A) {
    const S = A.S, P = p => [p[0] * S, p[1] * S, p[2] * S], base = 0x7c6e5c, stripe = 0x322a22, cream = 0xdcd2c2, nose = 0xb8726e;
    const tabby = (z, a) => Math.cos(a) < -0.45 ? cream : (Math.sin(z * 52) > 0.45 && Math.cos(a) > -0.25 ? stripe : base);
    A.tube('sleek', t => P([0, 0.21 + 0.015 * Math.sin(Math.PI * t), -0.15 + 0.29 * t]),
      t => { const s = Math.sin(Math.PI * (0.08 + 0.84 * t)); return [(0.028 + 0.032 * s) * S, (0.032 + 0.042 * s) * S]; }, 10, 12, null,
      { caps: true, colf: (t, a) => tabby(-0.15 + 0.29 * t, a) });
    A.part('head', P([0, 0.24, 0.12]), () => {
      A.tube('sleek', faPtLerp(P([0, 0.225, 0.11]), P([0, 0.28, 0.165])), t => [(0.034 - 0.004 * t) * S, (0.038 - 0.005 * t) * S], 3, 9, base, { caps: true });
      A.ellip('sleek', 0, 0.292 * S, 0.185 * S, 0.042 * S, 0.038 * S, 0.044 * S, null, { seg: 10, colf: (x, y, z) => y < -0.015 * S ? cream : (Math.sin(z / S * 80) > 0.5 ? stripe : base) });
      A.ellip('sleek', 0, 0.28 * S, 0.222 * S, 0.024 * S, 0.018 * S, 0.02 * S, cream, { seg: 8 });
      A.ellip('skin', 0, 0.286 * S, 0.239 * S, 0.007 * S, 0.0055 * S, 0.005 * S, nose, { seg: 5 });
      A.part('jaw', P([0, 0.27, 0.195]), () => {
        A.ellip('sleek', 0, 0.268 * S, 0.215 * S, 0.017 * S, 0.009 * S, 0.018 * S, cream, { seg: 6 });
        A.ellip('mouth', 0, 0.273 * S, 0.218 * S, 0.012 * S, 0.003 * S, 0.014 * S, 0xa85258, { seg: 5 });
      });
      for (const s of [-1, 1]) {
        A.ellip('mouth', s * 0.003 * S, 0.286 * S, 0.243 * S, 0.002 * S, 0.0025 * S, 0.002 * S, 0x261616, { seg: 4 });
        A.ellip('sleek', s * 0.023 * S, 0.303 * S, 0.216 * S, 0.008 * S, 0.004 * S, 0.009 * S, stripe, { seg: 5 });
        A.ellip('eye', s * 0.024 * S, 0.298 * S, 0.218 * S, 0.0075 * S, 0.0075 * S, 0.0075 * S, 0x98b438, { seg: 6 });
        A.ellip('eye', s * 0.028 * S, 0.298 * S, 0.223 * S, 0.002 * S, 0.0055 * S, 0.003 * S, 0x060604, { seg: 5 }); /* vertical felid slit pupil */
        A.part(s > 0 ? 'earL' : 'earR', P([s * 0.026, 0.32, 0.175]), () => {
          A.cone('sleek', P([s * 0.024, 0.316, 0.175]), P([s * 0.04, 0.358, 0.175]), 0.017 * S, 0.003 * S, stripe, 6);
          A.cone('skin', P([s * 0.025, 0.319, 0.18]), P([s * 0.038, 0.35, 0.179]), 0.01 * S, 0.002 * S, 0xc89894, 5);
        });
      }
    });
    A.part('tail', P([0, 0.22, -0.14]), () => {
      A.tube('sleek', t => P([0, 0.22 + 0.05 * Math.sin(t * 2.2), -0.14 - 0.11 * t]), t => [(0.014 - 0.004 * t) * S, (0.014 - 0.004 * t) * S], 7, 7, null,
        { caps: true, colf: t => t > 0.85 || Math.sin(t * 28) > 0.35 ? stripe : base });
    });
    for (const [x, z, front, i] of [[0.036, 0.10, 1, 0], [-0.036, 0.10, 1, 1], [0.038, -0.11, 0, 2], [-0.038, -0.11, 0, 3]]) {
      const J = front ? [P([x, 0.20, z]), P([x, 0.13, z - 0.012]), P([x, 0.052, z - 0.004]), P([x, 0.015, z + 0.01])]
        : [P([x, 0.21, z]), P([x, 0.145, z + 0.025]), P([x, 0.082, z - 0.032]), P([x, 0.015, z - 0.012])];
      const R = front ? [0.02, 0.013, 0.0085, 0.008] : [0.026, 0.016, 0.009, 0.008];
      A.part('leg' + i, J[0], () => {
        for (let q = 0; q < 3; q++) {
          A.tube('sleek', faPtLerp(J[q], J[q + 1]), t => { const r = (R[q] + (R[q + 1] - R[q]) * t) * S; return [r * 0.92, r * 1.08]; }, 2, 7, base, { caps: true });
        }
        const f = J[3];
        A.ellip('sleek', f[0], 0.011 * S, f[2] + 0.006 * S, 0.011 * S, 0.009 * S, 0.013 * S, cream, { seg: 5 });
        A.ellip('skin', f[0], 0.004 * S, f[2] + 0.005 * S, 0.0085 * S, 0.004 * S, 0.01 * S, 0x3a2826, { seg: 4 });
        for (let k = 0; k < 4; k++) {
          const dx = (k - 1.5) * 0.0045 * S, tz = f[2] + 0.016 * S - Math.abs(k - 1.5) * 0.002 * S;
          A.cone('horn', [f[0] + dx, 0.006 * S, tz], [f[0] + dx, 0.001 * S, tz + 0.006 * S], 0.0016 * S, 0.0005 * S, 0xe8e0d0, 4);
        }
      });
    }
    A.anchor('lead', P([0, 0.25, 0.16])); A.anchor('headRoot', P([0, 0.24, 0.12])); A.anchor('tailRoot', P([0, 0.22, -0.14]));
  }
});
