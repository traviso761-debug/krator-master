/* ======================================================================
   Krator Fauna: the Outlands' birds (kits/fauna/krator-fauna-outlands.js)
   The three Earth-like birds of the Outlands and the Tiers that the Coyote Men live with (biomes/outlands/PLAN.md section 7,
   biomes/tiers/PLAN.md section 4; kits/coyote, culture `coyote`), added 2026-11-16:
   - the ostrich, farmed and wild, ridden by scouts and packed by caravans, every part used. Two procedural plumages (the
     cock, the hen) drawn on the desert file's ratite helpers (faDs*: this file needs krator-fauna-desert.js, which sorts
     before it), and a baked Tripo model. Every variant carries the anchors (saddle, pack, bridle ...) the Coyote kit's
     saddles and pack frames fit to; the tack stays with the kit.
   - the runner bird, the trickster god's form on the roads: a ground cuckoo grown large (1.1 m), its own bird with a
     blue-violet crest and tail (the nod to the cartoon is the colour and the run, not the drawing). A baked model only.
   - the golden bird, the phoenix's living form: a great golden raptor of the thermals (span about 2.5 m, Rueppell's
     vulture's altitude). A baked model only, standing with its wings raised; its own flap and glide clips.
   The models were made on Tripo (rig/tripo_gen.py: a reference image, Tripo's four views, the textured model) and cut and
   rigged by the kit's scripts (rig/qmodel.py for the two walkers, rig/fbuild.py and rig/frig.py for the raptor), packed by
   models_pack.py; their sources are in rig/sources/<key>/. A bundle without models (mdl=False) draws the ostrich's
   procedural build and nothing for the other two (an empty frame, as for the dog and the cat).
   ====================================================================== */
const FA_OL_TAGS = { biomes: ['outlands', 'tiers', 'outlandgate', 'greatchasm'], koppen: ['BSk', 'BWk', 'Dfb', 'Cfa'], aridity: ['arid', 'semiarid', 'subhumid'],
  climate: ['temperate', 'cold'], riparian: 'non', abyssal: false };
const FA_OL_SRC = 'biomes/outlands/PLAN.md';

/* ---------------------------------------------------------------- the ostrich */
/* the ostrich of the plains and the herders' pens: 2.5 m to the crown, about 110 kg. The cock black with white wing and tail
   plumes, the bare neck and legs flushed pink; the hen grey-brown with dun plumes. Drawn as the sand strider is (the desert
   file's egg body, skirt, neck and bare legs) at 0.86 of its size, with the ostrich's two toes: the great inner toe with its
   nail, the small outer toe */
const FA_OL_OSTRICH = [
  { body: 0x1b1817, mott: 0x2c2826, plume: 0xefebe2, skin: 0xd8a097, leg: 0xc98a82, bill: 0xc7a090, eye: 0x2a1a0a },
  { body: 0x6c6053, mott: 0x7f725f, plume: 0xb9ad99, skin: 0xa3958a, leg: 0x968880, bill: 0x9a8a78, eye: 0x2a1a0a }];
function faOlOstrich(A, V) {
  const K = 0.86, P = p => [p[0] * K, p[1] * K, p[2] * K];
  const coat = (x, y, z, k) => { const n = faNoise(x * 6 + 1.3, y * 6, z * 6); return faDsShade(n > 0.6 ? V.mott : V.body, k * (0.94 + 0.12 * n)); };
  /* the body: the egg, deepest under the wings, the back level, narrowing to the rump */
  const BZ = [[-0.86, 1.56, 0.05, 0.06], [-0.72, 1.53, 0.2, 0.22], [-0.42, 1.5, 0.3, 0.32], [-0.05, 1.48, 0.33, 0.36], [0.3, 1.52, 0.31, 0.34], [0.55, 1.6, 0.22, 0.24], [0.7, 1.68, 0.07, 0.08]];
  const bc0 = faDsSpline(BZ.map(b => [0, b[1], b[0]])), br0 = faDsRad(BZ.map(b => [b[2], b[3]]));
  const bc = t => P(bc0(t)), br = t => { const r = br0(t); return [r[0] * K, r[1] * K]; };
  faDsTube(A, 'feather', bc, br, 16, 16, null, { caps: true, colf: (t, a) => { const p = bc(t); return coat(Math.sin(a) * 0.4, p[1] + Math.cos(a) * 0.4, p[2], Math.cos(a) < -0.3 ? 0.98 : 0.8); } });
  /* the plumage over the thighs; the small wings at the flanks with their white plumes; the tail's plumes */
  const skirt = [];
  for (let i = 0; i < 40; i++) {
    const z = A.rr(-0.6, 0.45), s = A.rnd() < 0.5 ? -1 : 1, t = (z + 0.86) / 1.56, r = br0(t), p = bc0(t), a = A.rr(1.9, 2.5);
    const at = [s * Math.sin(a) * r[0] * 0.98, p[1] + Math.cos(a) * r[1] * 0.98, z];
    skirt.push({ at: P(at), dir: [s * 0.25, -1, A.rr(-0.25, 0.1)], side: [0, 0, 1], len: A.rr(0.14, 0.26), w: A.rr(0.09, 0.12), col: coat(at[0], at[1], at[2], 0.78), curl: 0.25 });
  }
  for (const s of [-1, 1]) {
    A.ellip('feather', s * 0.27 * K, 1.56 * K, -0.08 * K, 0.075 * K, 0.13 * K, 0.34 * K, null, { seg: 12, rx: -0.18, rz: s * 0.12, colf: (x, y, z) => coat(s * 0.3 + x, 1.56 + y, z, 0.66) });
    for (let k = 0; k < 9; k++) { const z = 0.14 - k * 0.07; skirt.push({ at: P([s * 0.33, 1.46 + 0.02 * k, z]), dir: [s * 0.22, -0.9, -0.5], side: [0, 0, 1], len: A.rr(0.26, 0.34), w: 0.12, col: faDsShade(V.plume, k % 2 ? 1.0 : 0.92), curl: 0.45 }); }
  }
  A.locks('feather', skirt);
  /* the neck: bare and flushed, a ruff of body feathers at its root; a small flat head, big eyes, the broad bill */
  A.part('head', P([0, 1.25, 0.4]), () => {
    const nc0 = faDsSpline([[0, 1.3, 0.15], [0, 1.8, 0.6], [0, 2.2, 0.82], [0, 2.55, 0.99], [0, 2.76, 1.09]]), nc = t => P(nc0(t));
    const nr0 = faDsRad([[0.2, 0.22], [0.13, 0.14], [0.075, 0.08], [0.06, 0.062], [0.06, 0.062]]);
    faDsTube(A, 'skin', nc, t => { const r = nr0(t); return [r[0] * K, r[1] * K]; }, 14, 10, null,
      { caps: true, colf: (t, a) => { const p = nc(t); return t < 0.22 ? coat(0, p[1], p[2], 0.78) : faDsShade(V.skin, 0.95 - 0.1 * Math.max(0, Math.cos(a))); } });
    const ruff = [];
    for (let k = 0; k < 14; k++) { const a = k / 14 * Math.PI * 2, p = nc0(0.22), r = 0.15; ruff.push({ at: P([Math.sin(a) * r, p[1] + Math.cos(a) * r * 0.6, p[2] - Math.cos(a) * 0.04]), dir: [Math.sin(a) * 0.6, -1, -Math.cos(a) * 0.5], len: 0.1, w: 0.06, col: coat(0, p[1], p[2], 0.8), curl: 0.2 }); }
    A.locks('feather', ruff);
    A.sculptSkull('skin', {
      S: K, nt: 11, ns: 14, nTop: 2.55, lipFrac: 0.32, rictusT: 0.48, round: [0.12, 0.14],
      stations: [
        [1.04, 0.072, 2.91, 2.75],
        [1.14, 0.088, 2.94, 2.76],
        [1.22, 0.078, 2.92, 2.78],
        [1.27, 0.058, 2.88, 2.79]
      ],
      eye: [0.068, 2.875, 1.185, 0.034], gaze: [0.80, 0.05, 0.60], eyeTilt: 0.08,
      brow: 0.48, jugal: 0.22, liner: 0.54,
      colf: (t, a) => faDsShade(V.skin, Math.cos(a) > 0.35 ? 0.84 : 0.98)
    });
    A.sculptEyes('skin', {
      S: K, eye: [0.068, 2.875, 1.185, 0.034], gaze: [0.80, 0.05, 0.60], eyeTilt: 0.08,
      iris: 0x4a2c14, sclera: 0x16100c, pupil: 'round',
      lidTop: faDsShade(V.skin, 0.68), lidBot: faDsShade(V.skin, 0.82)
    });
    faDsTube(A, 'horn', t => P([0, 2.842 - 0.035 * t * t, 1.225 + 0.255 * t]), t => [(0.062 - 0.022 * t) * K, (0.024 - 0.01 * t) * K], 6, 10, V.bill, { caps: true, round: [0.3, 0.7] });
    A.part('jaw', P([0, 2.812, 1.22]), () => {
      faDsTube(A, 'horn', t => P([0, 2.810 - 0.026 * t * t, 1.218 + 0.232 * t]), t => [(0.052 - 0.02 * t) * K, (0.013 - 0.006 * t) * K], 5, 8, faDsShade(V.bill, 0.78), { caps: true });
      A.ellip('mouth', 0, 2.818 * K, 1.32 * K, 0.038 * K, 0.008 * K, 0.088 * K, 0x8a484c, { seg: 7 });
    });
    for (const s of [-1, 1]) {
      A.ellip('mouth', s * 0.018 * K, 2.844 * K, 1.35 * K, 0.007 * K, 0.005 * K, 0.018 * K, 0x241a16, { seg: 5 });
    }
  });
  A.part('tail', P([0, 1.56, -0.8]), () => {
    const pl = [];
    for (let k = 0; k < 30; k++) { const a = A.rr(-1, 1), at = [a * 0.12, 1.56 + A.rr(-0.06, 0.12), -0.8 + A.rr(-0.04, 0.06)];
      pl.push({ at: P(at), dir: [a * 0.6, A.rr(-0.7, 0.3), -1], side: k % 2 ? [1, 0, 0] : [0, 0, 1], len: A.rr(0.28, 0.42), w: A.rr(0.1, 0.14), col: faDsShade(V.plume, k % 3 ? 0.95 : 0.82), curl: 0.55 }); }
    A.locks('feather', pl);
  });
  /* the legs (didactyl digitigrade ratite): bare thigh, elevated backward hock, long scaled tarsometatarsus, grounded 'skin' plantar cushion, clawed inner toe III and clawless outer toe IV */
  const bare = faDsShade(V.leg, 1.0), scl = faDsShade(V.leg, 0.85);
  for (const s of [1, -1]) {
    const x = s * 0.19;
    A.part(s > 0 ? 'leg0' : 'leg1', P([x, 1.38, 0.0]), () => {
      faDsLimb(A, 'skin', [P([x, 1.4, 0.0]), P([x * 1.08, 1.12, 0.1])], [[0.14 * K, 0.16 * K], [0.115 * K, 0.125 * K]], () => bare, { nt: 2, ns: 10 });
      faHjRows(A, 'scale', [
        [x * 1.08 * K, 1.12 * K, 0.10 * K, 0.095 * K, 0.115 * K],
        [x * K, 0.62 * K, -0.12 * K, 0.064 * K, 0.070 * K],
        [x * K, 0.10 * K, 0.03 * K, 0.050 * K, 0.052 * K],
        [x * K, 0.058 * K, 0.075 * K, 0.062 * K, 0.044 * K],
        [x * K, 0.044 * K, 0.145 * K, 0.066 * K, 0.036 * K]
      ], 14, 10, bare, { footUp: true, round: [0.08, 0.12] });
      A.ellip('skin', x * K, 0.018 * K, 0.095 * K, 0.058 * K, 0.018 * K, 0.084 * K, faDsShade(V.leg, 0.52), { seg: 8 });
      const ft = P([x, 0.038, 0.08]);
      /* Great medial Digit III: multi-phalanx scutellate toe + thick plantar digital pad + 1-piece curved ungual hoof-claw */
      const t3Mid = [ft[0] - 0.006 * s * K, 0.034 * K, ft[2] + 0.14 * K], t3Tip = [ft[0] - 0.012 * s * K, 0.026 * K, ft[2] + 0.26 * K];
      faDsTube(A, 'scale', faDsSpline([ft, t3Mid, t3Tip]), t => [(0.044 - 0.014 * t) * K, (0.036 - 0.011 * t) * K], 6, 8, scl, { caps: true });
      for (let sc = 0; sc < 3; sc++) {
        const u = 0.22 + sc * 0.28;
        A.ellip('scale', ft[0] - 0.012 * s * K * u, (0.052 - 0.010 * u) * K, ft[2] + 0.24 * K * u, (0.036 - 0.006 * u) * K, 0.012 * K, 0.028 * K, faDsShade(V.leg, 0.72), { seg: 6 });
      }
      A.ellip('skin', ft[0] - 0.008 * s * K, 0.013 * K, ft[2] + 0.15 * K, 0.034 * K, 0.013 * K, 0.115 * K, faDsShade(V.leg, 0.46), { seg: 7 });
      const c3Mid = [t3Tip[0], 0.022 * K, t3Tip[2] + 0.042 * K];
      faHjRows(A, 'horn', [[t3Tip[0], t3Tip[1], t3Tip[2] - 0.01 * K, 0.026 * K, 0.024 * K], [c3Mid[0], c3Mid[1], c3Mid[2], 0.018 * K, 0.017 * K], [t3Tip[0] - 0.004 * s * K, 0.006 * K, t3Tip[2] + 0.082 * K, 0.004 * K, 0.004 * K]], 4, 6, 0x261d17, { round: [0.04, 0.18] });
      /* Smaller lateral Digit IV (clawless ratite balance toe with plantar cushion) */
      faDsTube(A, 'scale', t => [ft[0] + 0.088 * s * K * t, ft[1] * (1 - 0.45 * t), ft[2] + 0.165 * K * t],
        t => [(0.030 - 0.012 * t) * K, (0.025 - 0.009 * t) * K], 5, 7, scl, { caps: true });
      A.ellip('skin', ft[0] + 0.052 * s * K, 0.011 * K, ft[2] + 0.095 * K, 0.021 * K, 0.011 * K, 0.068 * K, faDsShade(V.leg, 0.48), { seg: 6, ry: s * 0.45 });
    });
  }
  /* for the tack (kits/coyote's saddle and pack frame): the profile along the body and the anchors. The scout sits on the
     back behind the wings' roots; the pack frame rides the rump */
  A.profile(t => { const p = bc(t), r = br(t); return { z: p[2], y: p[1], hw: r[0], hh: r[1] }; });
  A.anchor('saddle', P([0, 1.84, 0.05])); A.anchor('pack', P([0, 1.8, -0.42])); A.anchor('bridle', P([0, 2.84, 1.2])); A.anchor('chest', P([0, 1.45, 0.62]));
  A.anchor('lead', P([0, 2.8, 1.32])); A.anchor('headRoot', P([0, 1.62, 0.5])); A.anchor('tailRoot', P([0, 1.6, -0.82]));
}
ANIMAL({
  key: 'ostrich', name: 'Ostrich', group: 'outlands',
  tags: Object.assign({}, FA_OL_TAGS, { domestic: true, herdedBy: ['coyote'], diet: 'omnivore', feeding: 'mixed', activity: 'diurnal', temperament: 'wary',
    habitat: ['ground', 'pen'], locomotion: ['walks', 'runs'] }),
  size: { length: 2.1, height: 2.5 },
  source: [{ build: 'biomes/outlands', file: FA_OL_SRC, lines: 'section 7', note: 'Earth-like, farmed and wild on the N plains and the S steppe; ridden by scouts, packed by caravans, every part used' },
    { build: 'kits/fauna', file: 'models/ostrich.json', lines: '-', note: 'a Tripo model (rig/sources/ostrich), split and rigged by rig/qmodel.py' }],
  traits: { edible: true, milkable: false, tameable: true, rideable: true, draught: true, eggs: true },
  yields: { meat: { amount: 40, note: 'dressed, mostly the thighs: lean red meat, dried for the road' },
    eggs: { amount: 45, note: 'a hen lays forty to sixty a season in a shared scrape; one egg (1.4 kg) feeds a family, the shells are water flasks and beads' },
    hide: { amount: 1, hideM2: 1.4, note: 'the quilled leather: tipi covers sewn with goat hide, bags, sandals' },
    feathers: { amount: 1.2, note: 'the plumes, plucked at the moult: the common export (the runner bird\'s are the dear ones)' } },
  life: { maturity: 3, lifespan: 40, litter: 15, gestation: 42, note: 'eggs; gestation is the incubation (the hen by day, the cock by night)' },
  variants: 3, variantNames: ['cock (black, white plumes)', 'hen (grey-brown)', 'Tripo model (baked maps)'],
  w: 0.78, d: 2.6, h: 2.55,
  variantDims: [{ w: 0.78, d: 2.6, h: 2.55 }, { w: 0.78, d: 2.6, h: 2.55 }, { w: 0.98, d: 2.41, h: 2.56 }],
  models: { 2: 'ostrich' }, modelData: { 2: { budget: 12000 } },
  data: { mass: 110, legs: 2, speed: { walk: 1.2, run: 16 }, gait: { type: 'biped', stance: 'digitigrade', pattern: 'biped', runPattern: 'sprint', freq: 0.95, stride: 1.2 }, grazePitch: 1.5, sizeRange: [0.88, 1.08],
    herd: 'flocks of 10 to 40 on the plains; the herders keep a pen of 20 to 60, the scouts one bird each',
    tack: 'saddle, pack, bridle, chest, lead anchors on every variant; the saddle and pack frame are kits/coyote catalog pieces (light rider, about 60 kg of load)',
    fleeDistance: 25, aggression: 0.3,
    schedule: ['REST', 'REST', 'REST', 'REST', 'REST', 'REST', 'GRAZE', 'GRAZE', 'GRAZE', 'GRAZE', 'IDLE', 'REST', 'REST', 'REST', 'IDLE', 'GRAZE', 'GRAZE', 'GRAZE', 'GRAZE', 'IDLE', 'REST', 'REST', 'REST', 'REST'] },
  build: function (A) { faOlOstrich(A, FA_OL_OSTRICH[A.variant === 1 ? 1 : 0]); }      /* variant 2 without its model draws the cock */
});

/* ---------------------------------------------------------------- the runner bird */
ANIMAL({
  key: 'runnerbird', name: 'Runner bird', group: 'outlands',
  tags: Object.assign({}, FA_OL_TAGS, { domestic: false, herdedBy: [], diet: 'carnivore', feeding: 'predator', activity: 'diurnal', temperament: 'skittish',
    habitat: ['ground', 'rock'], locomotion: ['walks', 'runs', 'leaps'] }),
  size: { length: 1.1, height: 1.1 },
  source: [{ build: 'biomes/outlands', file: FA_OL_SRC, lines: 'section 7, section 12', note: 'the trickster god\'s form, wild on the ancient roads; a boy is a man when he has caught one; its feathers are sacred and the dearest' },
    { build: 'kits/fauna', file: 'models/runnerbird.json', lines: '-', note: 'a Tripo model (rig/sources/runnerbird), split and rigged by rig/qmodel.py' }],
  traits: { edible: false, milkable: false, tameable: false, rideable: false, draught: false, eggs: false },
  yields: { feathers: { amount: 0.05, note: 'the crest and tail feathers of a caught bird, sacred: the dearest feathers of the Outlands' } },
  life: { maturity: 2, lifespan: 8, litter: 4, gestation: 20, note: 'eggs; gestation is the incubation' },
  variants: 1, variantNames: ['Tripo model (baked maps)'],
  w: 0.51, d: 1.1, h: 1.12,
  variantDims: [{ w: 0.51, d: 1.1, h: 1.12 }],
  models: { 0: 'runnerbird' }, modelData: { 0: { budget: 12000 } },
  data: { mass: 6, legs: 2, speed: { walk: 1.0, run: 12 }, gait: { type: 'biped', stance: 'digitigrade', pattern: 'biped', runPattern: 'sprint', freq: 1.6, stride: 0.4 }, grazePitch: 0.6,
    herd: 'alone or a pair, on the roads; the surest place to find one is the road\'s end', fleeDistance: 12, aggression: 0.05,
    schedule: ['REST', 'REST', 'REST', 'REST', 'REST', 'REST', 'HUNT', 'HUNT', 'HUNT', 'IDLE', 'HUNT', 'REST', 'REST', 'REST', 'IDLE', 'HUNT', 'HUNT', 'HUNT', 'IDLE', 'REST', 'REST', 'REST', 'REST', 'REST'] },
  build: function (A) {
    /* procedural fallback for mdl=False bundles: a large cursorial ground-cuckoo with a blue-violet crest and graduated tail */
    const S = A.S, P = p => [p[0] * S, p[1] * S, p[2] * S], buff = 0xa89274, dark = 0x48403a, belly = 0xdfd4c0, vio = 0x3b3278, leg = 0x8e9aa8;
    const bc = faDsSpline([[0, 0.58, -0.22], [0, 0.55, -0.06], [0, 0.56, 0.12], [0, 0.62, 0.24]]), br = faDsRad([[0.04, 0.045], [0.11, 0.12], [0.115, 0.13], [0.06, 0.07]]);
    faDsTube(A, 'feather', t => P(bc(t)), t => { const r = br(t); return [r[0] * S, r[1] * S]; }, 10, 12, null,
      { caps: true, colf: (t, a) => Math.cos(a) < -0.35 ? belly : (Math.sin(t * 26 + a * 3) > 0.35 ? dark : buff) });
    for (const s of [-1, 1]) A.ellip('feather', s * 0.105 * S, 0.57 * S, 0.01 * S, 0.032 * S, 0.075 * S, 0.17 * S, vio, { seg: 8, rx: -0.18, rz: s * 0.1 });
    A.part('head', P([0, 0.62, 0.21]), () => {
      faDsTube(A, 'feather', faDsSpline([P([0, 0.60, 0.19]), P([0, 0.78, 0.26]), P([0, 0.93, 0.31])]), t => [(0.055 - 0.018 * t) * S, (0.06 - 0.02 * t) * S], 6, 10, null,
        { caps: true, colf: (t, a) => Math.cos(a) < -0.3 ? belly : buff });
      A.ellip('feather', 0, 0.96 * S, 0.33 * S, 0.044 * S, 0.045 * S, 0.058 * S, dark, { seg: 10 });
      for (let k = 0; k < 5; k++) A.cone('feather', P([0, 0.99 - 0.006 * k, 0.32 - 0.012 * k]), P([0, 1.07 - 0.014 * k, 0.20 - 0.02 * k]), 0.016 * S, 0.004 * S, vio, 5);
      faDsTube(A, 'horn', t => P([0, 0.955 - 0.022 * t * t, 0.375 + 0.125 * t]), t => [(0.018 - 0.013 * t) * S, (0.016 - 0.011 * t) * S], 5, 7, 0x2c2826, { caps: true });
      A.part('jaw', P([0, 0.942, 0.37]), () => {
        A.cone('horn', P([0, 0.942, 0.37]), P([0, 0.925, 0.485]), 0.013 * S, 0.003 * S, 0x383230, 6);
        A.ellip('mouth', 0, 0.946 * S, 0.415 * S, 0.01 * S, 0.004 * S, 0.036 * S, 0x9a484c, { seg: 5 });
      });
      for (const s of [-1, 1]) {
        A.ellip('skin', s * 0.036 * S, 0.965 * S, 0.345 * S, 0.012 * S, 0.014 * S, 0.022 * S, 0xd86a28, { seg: 6 }); /* post-ocular bare orange-red streak */
        A.ellip('eye', s * 0.041 * S, 0.966 * S, 0.35 * S, 0.01 * S, 0.011 * S, 0.011 * S, 0xe0a828, { seg: 7 });
        A.ellip('eye', s * 0.047 * S, 0.966 * S, 0.352 * S, 0.004 * S, 0.006 * S, 0.006 * S, 0x060504, { seg: 5 });
        A.ellip('mouth', s * 0.008 * S, 0.958 * S, 0.405 * S, 0.003 * S, 0.003 * S, 0.006 * S, 0x121010, { seg: 4 });
      }
    });
    A.part('tail', P([0, 0.58, -0.20]), () => {
      faDsTube(A, 'feather', faDsSpline([P([0, 0.58, -0.20]), P([0, 0.64, -0.38]), P([0, 0.72, -0.54])]),
        t => [(0.045 + 0.025 * Math.sin(Math.PI * t)) * S, (0.016 - 0.008 * t) * S], 6, 8, vio, { caps: true });
    });
    for (const s of [1, -1]) {
      const x = s * 0.075;
      A.part(s > 0 ? 'leg0' : 'leg1', P([x, 0.50, 0.0]), () => {
        faDsLimb(A, 'feather', [P([x, 0.52, 0.0]), P([x, 0.38, 0.04])], [[0.045 * S, 0.055 * S], [0.028 * S, 0.032 * S]], () => buff, { nt: 2, ns: 8 });
        faDsLimb(A, 'scale', [P([x, 0.38, 0.04]), P([x, 0.22, -0.055]), P([x, 0.024, 0.02])], [[0.022 * S, 0.026 * S], [0.014 * S, 0.016 * S], [0.011 * S, 0.013 * S]], () => leg, { nt: 2, ns: 7 });
        A.ellip('skin', x * S, 0.01 * S, 0.024 * S, 0.018 * S, 0.009 * S, 0.022 * S, 0x58606a, { seg: 6 });
        const ft = P([x, 0.018, 0.02]);
        faDsToes(A, ft, [[-0.024 * S, -0.008 * S, 0.075 * S], [0.022 * S, -0.008 * S, 0.08 * S], [-0.018 * S, -0.008 * S, -0.055 * S], [0.018 * S, -0.008 * S, -0.05 * S]], 0.01 * S, leg, 0x222020, 'scale');
      });
    }
    A.anchor('lead', P([0, 0.94, 0.42])); A.anchor('headRoot', P([0, 0.62, 0.21])); A.anchor('tailRoot', P([0, 0.58, -0.20]));
  }
});

/* ---------------------------------------------------------------- the golden bird */
ANIMAL({
  key: 'goldbird', name: 'Golden bird', group: 'outlands',
  tags: Object.assign({}, FA_OL_TAGS, { koppen: ['BSk', 'BWk', 'Dfb', 'ET', 'Cfa'], climate: ['temperate', 'cold'], domestic: false, herdedBy: [], diet: 'carnivore', feeding: 'scavenger', activity: 'diurnal', temperament: 'wary',
    habitat: ['sky', 'rock'], locomotion: ['flies', 'glides', 'walks'] }),
  size: { length: 1.1, height: 1.35, span: 2.45 },
  source: [{ build: 'biomes/outlands', file: FA_OL_SRC, lines: 'section 7', note: 'the phoenix\'s living form, an Earth-like great golden raptor on the thermals over S1 and the rim (the owner, 2026-10-26); wholly sacred' },
    { build: 'kits/fauna', file: 'models/goldbird.json', lines: '-', note: 'a Tripo model (rig/sources/goldbird), cut by rig/fbuild.py and rigged by rig/frig.py' }],
  traits: { edible: false, milkable: false, tameable: false, rideable: false, draught: false, eggs: false },
  yields: {},
  life: { maturity: 6, lifespan: 45, litter: 1, gestation: 55, note: 'one egg on a cliff ledge every other year; gestation is the incubation' },
  poses: ['perch', 'fly'],
  variants: 1, variantNames: ['Tripo model (baked maps)'],
  w: 2.29, d: 1.08, h: 1.35,
  variantDims: [{ w: 2.45, d: 1.25, h: 2.0 }],
  models: { 0: 'goldbird' }, modelData: { 0: { budget: 17000 } },
  data: { mass: 9, legs: 2, wings: 1, speed: { walk: 0.6, run: 2, fly: [12, 18] }, gait: { type: 'flyer', freq: 1.0, stride: 0.3 },
    flap: { freq: 0.9, amp: 0.5, glide: 0.8, fold: 0 }, grazePitch: 0.6,
    herd: 'alone or a mated pair to a thermal; anyone known to have killed one is attacked on sight', fleeDistance: 30, aggression: 0.1,
    schedule: ['ROOST', 'ROOST', 'ROOST', 'ROOST', 'ROOST', 'ROOST', 'ROOST', 'IDLE', 'IDLE', 'FLY', 'FLY', 'FLY', 'FLY', 'FLY', 'FLY', 'FLY', 'FLY', 'IDLE', 'ROOST', 'ROOST', 'ROOST', 'ROOST', 'ROOST', 'ROOST'] },
  build: function (A) { }
});
