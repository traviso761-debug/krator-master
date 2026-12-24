/* ======================================================================
   Krator Fauna: mounts (kits/fauna/krator-fauna-mounts.js)
   Animals the peoples ride and drive. First: the fire salamander of the crater drylands, the Scyvoi's mount (moved here
   from kits/scyvoi, 2026-10-06; the Scyvoi kit keeps the tack and fits it with KratorFauna.profile).
   ====================================================================== */
/* the salamander's body: t from the tail tip (0) to the snout (1), at scale 1: [t, z along, y of the centre line,
   half-width, half-height] (a heavy, low beast); the tail is t < FA_SAL_TAIL, the head t > 0.84 */
const FA_SAL = [[0, -2.55, .24, .015, .015], [.12, -2.05, .32, .1, .11], [.28, -1.35, .48, .24, .25], [.4, -.75, .66, .44, .37], [.5, -.3, .76, .56, .43],
  [.62, .3, .8, .6, .45], [.72, .85, .79, .53, .42], [.8, 1.25, .77, .39, .33], [.87, 1.62, .77, .46, .26], [.94, 2.0, .73, .43, .2], [1, 2.28, .69, .21, .11]];
const FA_SAL_TAIL = 0.36;
function faSalKey(t, i) {
  for (let k = 0; k < FA_SAL.length - 1; k++) { const a = FA_SAL[k], b = FA_SAL[k + 1];
    if (t <= b[0]) { const f = (t - a[0]) / (b[0] - a[0]), e = f * f * (3 - 2 * f); return a[i] + (b[i] - a[i]) * (i >= 3 ? e : f); } }
  return FA_SAL[FA_SAL.length - 1][i];
}
/* the markings (sRGB hex): 0 fire-black with ember blotches, 1 dun-red with saffron bands; t along, a round (0 the spine) */
function faSalSkin(v) {
  const base = v ? 0x5a2414 : 0x161414, spot = v ? 0xd8a028 : 0xf07418, spot2 = v ? 0xe8c040 : 0xf4a020, belly = v ? 0xc87a3a : 0xd8843a;
  return function (t, a) {
    const top = Math.cos(a);
    if (top < -0.55) return top < -0.75 ? belly : (faHash(t * 30, a, 1) < 0.5 ? belly : base);
    if (v) return Math.sin(t * 44) > 0.55 && top > -0.3 ? (faHash(Math.floor(t * 20), 1, 2) < 0.5 ? spot : spot2) : base;
    const n = faNoise(t * 22, a * 2.2, 3.7) * 0.74 + 0.26 * faNoise(t * 50, a * 5, 9.1);
    return n > 0.62 && top > -0.4 ? (n > 0.7 ? spot2 : spot) : base;
  };
}
ANIMAL({
  key: 'salamander', name: 'Fire salamander', group: 'mounts',
  tags: { biomes: ['crater-drylands'], koppen: ['BSk', 'BSh'], aridity: ['semiarid', 'arid'], climate: ['temperate', 'tropic'], riparian: 'both',
    abyssal: false, domestic: true, herdedBy: ['scyvoi'], diet: 'carnivore', feeding: 'predator', activity: 'crepuscular', temperament: 'defensive',
    habitat: ['ground', 'marsh', 'shallows'], locomotion: ['walks', 'runs', 'swims'] },
  size: { length: 4.8, height: 1.5 },
  source: [{ build: 'kits/scyvoi', file: 'src/56-sa-beasts.js', note: 'first drawn in the Scyvoi kit (2026-10-05), moved here 2026-10-06; the Scyvoi kit keeps the tack' }],
  traits: { edible: true, milkable: false, tameable: true, rideable: true, draught: true, eggs: true },
  yields: { meat: { amount: 140, note: 'a riding beast dressed; tough, eaten smoked' },
    eggs: { amount: 40, note: 'one clutch a year in a seep after the rains; a delicacy' },
    hide: { amount: 1, hideM2: 3.5, note: 'thick, slick and slow to burn: fire cloaks, shields, bellows; a beast also sheds its skin in strips each spring' } },
  life: { maturity: 4, lifespan: 40, litter: 40, gestation: 60, note: 'eggs, then an aquatic larva for a year in the seeps; it regrows a lost limb in a season (so, the riders say, do they)' },
  variants: 2, variantNames: ['ember: fire-black with ember blotches', 'dun: dun-red with saffron bands'],
  breeds: { riding: { scale: 1, mass: 420, role: 'riding mount' }, war: { scale: 1.08, mass: 540, role: 'war mount' }, draught: { scale: 1.28, mass: 860, role: 'draught' } },
  w: 2.2, d: 5.0, h: 1.6,
  data: { mass: 420, legs: 4, speed: { walk: 1.6, run: 9 }, gait: { type: 'sprawl', stance: 'sprawl', pattern: 'sprawl', runPattern: 'sprawl', freq: 0.9, stride: 0.9 }, grazePitch: 0.32,
    herd: 'kept singly or in a band\'s string; wild ones lie up alone in the seeps', fleeDistance: 0, aggression: 0.35, regrows: true,
    schedule: ['REST', 'REST', 'REST', 'REST', 'HUNT', 'HUNT', 'HUNT', 'IDLE', 'IDLE', 'REST', 'REST', 'REST', 'REST', 'REST', 'REST', 'IDLE', 'IDLE', 'HUNT', 'HUNT', 'HUNT', 'IDLE', 'REST', 'REST', 'REST'] },
  build: function (A) {
    const v = A.variant, S = A.S, rest = A.pose === 'rest', dy = rest ? -0.42 : 0, skin = faSalSkin(v),
      sk = v ? 'salDun' : 'salEmber';   /* the painted skin (FULL colour in the runtime: patterns/scyvoi/salamander-*); the markings stay the vertex colours */
    const span = (t0, t1, curl) => [t => { const tt = t0 + (t1 - t0) * t; return [Math.sin((1 - tt) * 3) * (curl || 0) * Math.pow(1 - tt, 2) * S, (faSalKey(tt, 2) + dy) * S, faSalKey(tt, 1) * S]; },
      t => { const tt = t0 + (t1 - t0) * t; return [faSalKey(tt, 3) * S, faSalKey(tt, 4) * S]; }];
    const at = t => [0, (faSalKey(t, 2) + dy) * S, faSalKey(t, 1) * S];
    /* the trunk */
    { const [c, r] = span(FA_SAL_TAIL - 0.02, 0.86); A.tube(sk, c, r, 26, 16, null, { caps: true, colf: (t, a) => skin(FA_SAL_TAIL - 0.02 + (0.88 - FA_SAL_TAIL) * t, a) }); }
    /* the tail: it sways about its root */
    A.part('tail', at(FA_SAL_TAIL), () => { const [c, r] = span(0, FA_SAL_TAIL + 0.02, 0.25 + 0.3 * (v % 2)); A.tube(sk, c, r, 14, 14, null, { caps: true, colf: (t, a) => skin(t * (FA_SAL_TAIL + 0.02), a) }); });
    /* the head: broad parabolic urodele skull, parotoid temporal glands, carved dorsolateral amphibian orbital sockets, gleaming golden eyes & tucked hinged jaw */
    A.part('head', at(0.84), () => {
      const hy0 = faSalKey(0.95, 2) + dy;
      A.sculptSkull(sk, {
        S: S, nt: 13, ns: 18, nTop: 2.52, lipFrac: 0.24, rictusT: 0.18, round: [0.08, 0.20],
        stations: [
          [1.25, 0.39, faSalKey(0.80, 2) + dy + 0.32, faSalKey(0.80, 2) + dy - 0.31],
          [1.62, 0.47, faSalKey(0.87, 2) + dy + 0.26, faSalKey(0.87, 2) + dy - 0.22],
          [1.88, 0.45, faSalKey(0.92, 2) + dy + 0.22, faSalKey(0.92, 2) + dy - 0.15],
          [2.08, 0.38, faSalKey(0.96, 2) + dy + 0.16, faSalKey(0.96, 2) + dy - 0.11],
          [2.28, 0.21, faSalKey(1.00, 2) + dy + 0.09, faSalKey(1.00, 2) + dy - 0.08]
        ],
        cheek: [0.34, hy0 + 0.06, 1.56, 0.13, 0.11, 0.18, 0.24],
        eye: [0.225, hy0 + 0.115, 1.91, 0.064], gaze: [0.64, 0.36, 0.68], eyeTilt: 0.10,
        brow: 0.48, jugal: 0.22, liner: 0.52,
        nostril: [0.095, faSalKey(0.985, 2) + dy + 0.075, 2.20, 0.032],
        colf: (t, a) => skin(0.83 + 0.17 * t, a)
      });
      A.sculptEyes(sk, {
        S: S, eye: [0.225, hy0 + 0.115, 1.91, 0.064], gaze: [0.64, 0.36, 0.68], eyeTilt: 0.10,
        iris: 0xe8b038, sclera: 0x140d08, pupil: 'horiz',
        lidTop: skin(0.92, 0.25), lidBot: skin(0.92, 0.65)
      });
      const hy = hy0 * S, hz = 1.98 * S;
      A.part('jaw', [0, hy - 0.07 * S, 1.66 * S], () => {
        A.tube(sk, t => [0, hy - (0.082 + 0.008 * t) * S, (1.64 + 0.56 * t) * S], t => [(0.33 - 0.17 * t) * S, (0.072 - 0.034 * t) * S], 6, 12, null, { caps: true, colf: (t) => skin(0.88 + 0.1 * t, Math.PI) });
        A.ellip('mouth', 0, hy - 0.058 * S, 1.93 * S, 0.20 * S, 0.020 * S, 0.23 * S, 0x94322a, { seg: 8 });
      });
      for (const s of [-1, 1]) {
        const ny = (faSalKey(0.985, 2) + dy + 0.072) * S;
        A.ellip('mouth', s * 0.095 * S, ny, 2.21 * S, 0.020 * S, 0.014 * S, 0.020 * S, 0x160906, { seg: 5 });
        const L = [[s * 0.29, -0.05, -0.34], [s * 0.27, -0.056, 0], [s * 0.16, -0.062, 0.25], [0, -0.062, 0.29]].map(q => [q[0] * S, hy + q[1] * S, hz + q[2] * S]);
        for (let i = 0; i < L.length - 1; i++) A.cone('mouth', L[i], L[i + 1], 0.012 * S, 0.012 * S, 0x2a0e08, 5);
      }
    });
    /* the legs: splayed plantigrade urodele limbs; 4 clawless toes in front, 5 clawless toes behind */
    const LEGS = [[0.92, 1, 1, 0], [0.92, 1, -1, 1], [-0.42, 0, 1, 2], [-0.42, 0, -1, 3]];
    for (const [z, front, s, i] of LEGS) {
      const b = [s * 0.38 * S, (0.68 + dy) * S, z * S];
      A.part('leg' + i, b, () => {
        const kn = rest ? [s * 0.82 * S, 0.3 * S, (z + (front ? 0.2 : -0.1)) * S] : [s * 0.76 * S, 0.46 * S, (z + (front ? 0.08 : -0.1)) * S];
        const ft = rest ? [s * 0.98 * S, 0.06 * S, (z + (front ? 0.48 : 0.12)) * S] : [s * 0.74 * S, 0.055 * S, (z + (front ? 0.26 : 0.04)) * S];
        const padZ = ft[2] + 0.055 * S, soleY = Math.max(0.018 * S, ft[1] - 0.028 * S);
        faHjRows(A, sk, [
          [b[0], b[1], b[2], 0.24 * S, 0.26 * S],
          [kn[0], kn[1], kn[2], 0.155 * S, 0.16 * S],
          [0.25 * kn[0] + 0.75 * ft[0], 0.17 * S, 0.25 * kn[2] + 0.75 * ft[2], 0.125 * S, 0.125 * S],
          [ft[0], 0.088 * S, ft[2], 0.066 * S, 0.142 * S],
          [ft[0], 0.048 * S, padZ + 0.085 * S, 0.036 * S, 0.176 * S]
        ], 15, 10, null, { round: [0.10, 0.14], colf: (t, a) => skin(0.6, a) });
        A.ellip('skin', ft[0], 0.016 * S, padZ + 0.02 * S, 0.185 * S, 0.016 * S, 0.205 * S, skin(0.6, Math.PI), { seg: 9 });
        const nToes = front ? 4 : 5;
        for (let k = 0; k < nToes; k++) {
          const a = (k - (nToes - 1) * 0.5) * 0.36 + (front ? 0.04 : 0.12) * s;
          const dx = Math.sin(a), dz = Math.cos(a), tLen = (0.22 + (k === 1 || k === 2 ? 0.045 : 0)) * S;
          const b0 = [ft[0] + dx * 0.06 * S, 0.036 * S, padZ + 0.03 * S + dz * 0.05 * S];
          const knT = [b0[0] + dx * tLen * 0.52, soleY + 0.012 * S, b0[2] + dz * tLen * 0.52];
          const tip = [b0[0] + dx * tLen, 0.018 * S, b0[2] + dz * tLen];
          faHjRows(A, sk, [[b0[0], b0[1], b0[2], 0.044 * S, 0.034 * S], [knT[0], knT[1], knT[2], 0.031 * S, 0.026 * S], [tip[0], tip[1], tip[2], 0.022 * S, 0.018 * S]], 4, 6, skin(0.6, 0), { round: [0.06, 0.10] });
          A.ellip(sk, tip[0], 0.018 * S, tip[2], 0.030 * S, 0.018 * S, 0.032 * S, skin(0.6, Math.PI), { seg: 7 });
        }
      });
    }
    /* for the tack a people fits: the body's profile (t from tail to snout -> centre line and half sizes) and anchors */
    A.profile(t => ({ z: faSalKey(t, 1) * S, y: (faSalKey(t, 2) + dy) * S, hw: faSalKey(t, 3) * S, hh: faSalKey(t, 4) * S }));
    A.anchor('saddle', [0, (faSalKey(0.62, 2) + faSalKey(0.62, 4) + dy) * S, 0.25 * S]);
    A.anchor('bridle', [0, (faSalKey(0.95, 2) + dy) * S, 1.98 * S]);
    A.anchor('chest', [0, (faSalKey(0.78, 2) + dy) * S, 1.18 * S]);
    A.anchor('tailRoot', at(FA_SAL_TAIL)); A.anchor('headRoot', at(0.84));
  }
});
