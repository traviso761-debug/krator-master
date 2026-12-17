/* ======================================================================
   Krator Fauna: the wild (kits/fauna/krator-fauna-wild.js)
   The biome pass of 2026-10-13: every biome gets two grazers, a predator, a flyer and a water creature of its own
   (BIOME-FAUNA-PLAN.md). This first wave is the biomes that had the fewest animals: the north-west lowlands, the
   south-west lowlands (Dalab), Xanadu, the Rift, the eastern badlands and the Throne (with the geyser fields).
   Procedural, from a few shared builders: faWdQuad (a land animal from a spec: body, neck, head, horns or antlers,
   ears, tail, four jointed legs or two, a sprawl stance, a shell), faWdFish, faWdSerpent (an eel, a slug, a snake
   as a chain of segments); birds and flyers reuse faHiBird of krator-fauna-hyperjungle.js, so a bundle that takes
   `wild` must also take `hyperjungle`. Dimensions are the measured boxes of the builds (verify.py --assert).
   ====================================================================== */
const FA_WD_SRC = { build: 'kits/fauna', file: 'krator-fauna-wild.js', lines: '-' };
const FA_WD_SCH = {
  graze: ['REST', 'REST', 'REST', 'REST', 'GRAZE', 'GRAZE', 'GRAZE', 'IDLE', 'GRAZE', 'GRAZE', 'REST', 'REST', 'IDLE', 'GRAZE', 'GRAZE', 'GRAZE', 'IDLE', 'GRAZE', 'REST', 'REST', 'REST', 'REST', 'REST', 'REST'],
  hunt: ['HUNT', 'HUNT', 'REST', 'REST', 'REST', 'REST', 'REST', 'REST', 'IDLE', 'REST', 'REST', 'REST', 'REST', 'REST', 'IDLE', 'REST', 'REST', 'IDLE', 'HUNT', 'HUNT', 'HUNT', 'HUNT', 'HUNT', 'HUNT'],
  fly: ['REST', 'REST', 'REST', 'REST', 'REST', 'REST', 'FLY', 'FLY', 'HUNT', 'FLY', 'FLY', 'REST', 'FLY', 'HUNT', 'FLY', 'FLY', 'HUNT', 'FLY', 'REST', 'REST', 'REST', 'REST', 'REST', 'REST'],
  swim: ['SWIM', 'SWIM', 'REST', 'REST', 'REST', 'SWIM', 'SWIM', 'HUNT', 'SWIM', 'SWIM', 'REST', 'REST', 'SWIM', 'SWIM', 'HUNT', 'SWIM', 'SWIM', 'REST', 'REST', 'REST', 'SWIM', 'SWIM', 'SWIM', 'SWIM']
};
const FA_WD_POSTURE = (function () {
  const M = {};
  const set = (keys, stance, sub, pattern, runPattern) => keys.forEach(k => { M[k] = { stance: stance, sub: sub, pattern: pattern, runPattern: runPattern || pattern }; });
  set(['plateau-kiang', 'brine-flat-onager', 'donkey', 'mule'], 'unguligrade', 'equid', 'walk', 'gallop');
  set(['cushion-llama', 'alpaca', 'bactrian-camel'], 'tylopod', 'camelid', 'pace', 'pace');
  set(['cloud-leopard', 'badland-cougar', 'mountain-lion', 'thin-air-puma'], 'digitigrade', 'felid', 'stalk', 'gallop');
  set(['red-dire-fox', 'grey-highland-wolf', 'abyss-hyena', 'tide-fox', 'rift-stalker'], 'digitigrade', 'canid', 'stalk', 'gallop');
  set(['ridge-raptor'], 'digitigrade', 'theropod', 'biped', 'biped');
  set(['goose', 'lake-diver'], 'digitigrade', 'waterfowl', 'waddle', 'biped');
  set(['turkey'], 'digitigrade', 'fowl', 'biped', 'biped');
  set(['plateau-viscacha', 'rabbit'], 'plantigrade', 'hopper', 'bound', 'bound');
  set(['shore-bear', 'giant-beaver', 'giant-river-otter'], 'plantigrade', 'plantigrade', 'amble', 'bound');
  set(['duckbill-browser', 'tricorn', 'lichen-cropper', 'kipuka-tortoise', 'isle-tortoise'], 'graviportal', 'graviportal', 'amble', 'amble');
  set(['giant-spadefoot', 'altiplano-lake-frog'], 'plantigrade', 'anuran', 'hop', 'hop');
  set(['steam-newt', 'giant-hellbender', 'hot-spring-axolotl'], 'sprawl', 'amphibian', 'sprawl', 'sprawl');
  set(['giant-sea-turtle', 'lake-plesiosaur'], 'sprawl', 'flipper', 'sprawl', 'sprawl');
  set(['long-snout-gharial', 'vent-hunter', 'shore-iguana', 'giant-oasis-terrapin'], 'sprawl', 'reptile', 'sprawl', 'sprawl');
  return M;
})();
function faWdPostureOf(key, spec, gait) {
  if (FA_WD_POSTURE[key]) return FA_WD_POSTURE[key];
  if (spec && spec.flipper) return { stance: 'sprawl', sub: 'flipper', pattern: 'sprawl', runPattern: 'sprawl' };
  if (spec && spec.stance === 'sprawl') return { stance: 'sprawl', sub: 'reptile', pattern: 'sprawl', runPattern: 'sprawl' };
  if (spec && spec.biped) return { stance: 'digitigrade', sub: 'fowl', pattern: 'biped', runPattern: 'biped' };
  if (spec && spec.shell) return { stance: 'graviportal', sub: 'graviportal', pattern: 'amble', runPattern: 'amble' };
  if (spec && spec.foot === 'paw') return { stance: 'digitigrade', sub: 'canid', pattern: 'stalk', runPattern: 'gallop' };
  if (gait && gait.type && gait.type !== 'quadruped') return { stance: gait.stance || gait.type, sub: gait.type, pattern: gait.pattern || gait.type, runPattern: gait.runPattern || gait.type };
  return { stance: 'unguligrade', sub: 'cloven', pattern: 'walk', runPattern: 'gallop' };
}
/* an animal from a definition: the tags and the yields default sensibly; d.spec is the builder's spec, d.kind its builder */
function faWdAnimal(d) {
  const T = d.tags || {}, baseGait = d.gait || { type: 'quadruped', freq: 1.4, stride: 0.5 };
  const P = d.kind === faWdQuad ? faWdPostureOf(d.key, d.spec, baseGait) : null;
  const gait = P ? Object.assign({ stance: P.stance, pattern: P.pattern, runPattern: P.runPattern }, baseGait, { stance: baseGait.stance || P.stance, pattern: baseGait.pattern || P.pattern, runPattern: baseGait.runPattern || P.runPattern }) : baseGait;
  ANIMAL({
    key: d.key, name: d.name, group: 'wild',
    tags: { biomes: d.biomes, koppen: d.koppen, aridity: d.aridity, climate: d.climate, riparian: T.riparian || 'non', abyssal: false, domestic: !!d.dom, herdedBy: d.herdedBy || [],
      diet: T.diet || 'herbivore', feeding: T.feeding || 'grazer', activity: T.activity || 'diurnal', temperament: T.temperament || 'skittish', habitat: T.habitat || ['ground'], locomotion: (function () { const l = (T.locomotion || ['walks', 'runs']).slice(); if (d.gait && (d.gait.type === 'centaur' || d.gait.walk === 'centaur') && l.indexOf('climbs') < 0) l.push('climbs'); return l; })() },
    size: { length: d.dim[1], height: d.dim[2] },
    source: [Object.assign({}, FA_WD_SRC, { note: 'first drawn here (2026-10-13), the biome fauna pass (BIOME-FAUNA-PLAN.md): ' + d.note })],
    traits: Object.assign({ edible: !!d.meat, milkable: false, tameable: !!d.dom, rideable: false, draught: false, eggs: !!d.eggs }, d.traits || {}),
    yields: Object.assign({}, d.meat ? { meat: { amount: d.meat, note: d.meatNote || 'dressed' } } : {}, d.eggs ? { eggs: { amount: d.eggs, note: 'a clutch a year' } } : {}, d.hide ? { hide: { amount: 1, hideM2: d.hide, note: d.hideNote || 'a tough hide' } } : {}, d.extra || {}),
    life: { maturity: d.life[0], lifespan: d.life[1], litter: d.life[2], gestation: d.life[3], note: d.lifeNote || '' },
    variants: d.variants.length, variantNames: d.variants.map(v => v[0]),
    w: d.dim[0], d: d.dim[1], h: d.dim[2],
    data: Object.assign({ mass: d.mass, legs: d.legs == null ? 4 : d.legs, sizeRange: [0.8, 1.2], speed: d.speed || { walk: 1, run: 6 }, gait: gait, grazePitch: d.grazePitch == null ? 0.7 : d.grazePitch,
      herd: d.herd, fleeDistance: d.flee == null ? 8 : d.flee, aggression: d.aggr == null ? 0.1 : d.aggr, schedule: FA_WD_SCH[d.sch || 'graze'] }, d.data || {}),
    build: function (A) { d.kind(A, Object.assign({ key: d.key, posture: P, maxW: d.dim[0] }, d.spec, { c: d.variants[A.variant][1] })); }
  });
}
const faWdM = faHiMix;
/* a land animal. o: L body length, bh/bw body half-height/width, legH leg length, c colours {a b m d h f (hoof)}, pat(z, angle, q) -> colour or null,
   nk {len, rise}, hd {len, hh, hw, sn, drop}, tl {kind: whip|brush|stub|long|flat|none, len, w}, ear {kind: round|long|point|none, s},
   hn {kind: curve|curl|antlers|straight|three|fork|none, s}, lt leg thickness, posture {stance, sub}, biped, shell, hump, fam */
function faWdQuad(A, o) {
  const S = A.S, c = o.c, mix = faWdM, fam = o.fam || 'coat', L = o.L, bh = o.bh, bw = o.bw, yc = o.legH + bh, lt = o.lt == null ? 0.05 : o.lt;
  const P = o.posture || faWdPostureOf(o.key || '', o, null), stance = P.stance, sub = P.sub;
  const sp = o.stance === 'sprawl' || stance === 'sprawl' || sub === 'anuran';
  const isBird = !!o.biped && fam === 'feather', isTheropod = !!o.biped && !isBird;
  const isPred = sub === 'felid' || sub === 'canid' || sub === 'theropod' || sub === 'reptile';
  const R = rows => rows.map(r => r.map(x => x * S));
  const elF = (f, x, y, z, rx, ry, rz, col, op) => A.ellip(f, x * S, y * S, z * S, rx * S, ry * S, rz * S, col, op || { seg: 10 });
  const e = (x, y, z, rx, ry, rz, col, op) => elF(fam, x, y, z, rx, ry, rz, col, op);
  const co = (a, b, r0, r1, col, f, seg) => A.cone(f || fam, [a[0] * S, a[1] * S, a[2] * S], [b[0] * S, b[1] * S, b[2] * S], r0 * S, r1 * S, col, seg || 7);
  const rowsF = (f, r, nt, ns, col, op) => faHjRows(A, f, R(r), nt, ns, col, op || { round: [0.08, 0.12] });
  const colf = (t, a, q) => { const z = q[2] / S, up = Math.cos(a), p = o.pat ? o.pat(z, a, q, t) : null; return p || mix(mix(c.a, c.d, 0.14 * faHjSm(0.3, 1.0, up)), c.b || c.a, faHjSm(0.1, -0.6, up)); };
  const nk = o.nk || { len: 0.25, rise: 0.15 }, hd = o.hd || { len: 0.3, hh: 0.1, hw: 0.08, sn: 0.5, drop: 0.08 };
  const nb = [0, yc + bh * (sp ? 0.16 : 0.38), L * 0.43], hb = [0, yc + bh * 0.5 + nk.rise, L / 2 - 0.05 + nk.len];
  const hump = o.hump || 0;

  /* 1. Sculpted anatomical trunk with brisket keel, ribcage fullness, and croup taper */
  rowsF(fam, [
    [0, yc + 0.01, -L * 0.51, bw * 0.52, bh * 0.56],
    [0, yc + 0.02, -L * 0.44, bw * 0.78, bh * 0.82],
    [0, yc + 0.02 + hump * 0.25, -L * 0.26, bw * 0.96, bh * 0.98],
    [0, yc + 0.03 + hump, L * 0.12, bw, bh * 1.05],
    [0, yc + hump * 0.48, L * 0.36, bw * 0.93, bh * 0.98],
    [0, yc - 0.01, L * 0.50, bw * 0.72, bh * 0.82]
  ], 12, 14, null, { round: [0.08, 0.12], colf: colf });
  if (o.humps) for (const h of o.humps) e(0, yc + bh * 0.86 + h[1] * 0.48, h[0] * L, bw * 0.58, h[1] * 0.96, bw * 0.66, mix(c.a, c.d, 0.16), { seg: 8 });
  if (o.shell) {
    const shFam = fam === 'chitin' ? 'chitin' : 'scale';
    elF(shFam, 0, yc + bh * 0.48, 0, bw * 1.24, bh * 1.04, L * 0.52, null, { seg: 16, colf: (x, y, z) => { const g = Math.sin(x / S * 22) * Math.sin(z / S * 18) > 0.1; return g ? mix(c.d, c.b, 0.2) : c.d; } });
    /* Carapace marginal rim & ventral plastron bridge so legs emerge from shell openings, never floating */
    elF(shFam, 0, yc - bh * 0.32, 0, bw * 1.06, bh * 0.38, L * 0.46, mix(c.b || c.a, c.d, 0.35), { seg: 12 });
  }
  if (o.key === 'giant-hellbender') {
    for (const sx of [-1, 1]) rowsF('skin', [[-L * 0.36, 0.02], [-L * 0.12, 0.03], [L * 0.14, 0.03], [L * 0.34, 0.018]].map(q => [sx * bw * 0.96, yc - bh * 0.15, q[0], q[1] * 1.6, q[1] * 0.7]), 6, 5, mix(c.a, c.d, 0.3), { round: [0.2, 0.2] });
  }

  /* 2. Articulated neck + sculpted cranium inside 'head' (pivots cleanly out of socketed chest root during graze/idle) */
  const nkw = o.nkw == null ? 1 : o.nkw;
  e(0, nb[1], nb[2] - bh * 0.06, bw * 0.62 * Math.min(1, nkw + 0.15), bh * 0.66 * Math.min(1, nkw + 0.15), bh * 0.46, mix(c.a, c.d, 0.1), { seg: 8 });
  const hy = hb[1], hz = hb[2];
  const hasAvianBeak = isBird || (o.bill && isBird);
  const hasDuckBill = !!o.bill && !isBird;
  const hasTurtleBeak = !!o.shell || o.key === 'tricorn';
  const muzW = hd.hw * Math.max(0.32, hd.sn), muzH = hd.hh * Math.max(0.32, hd.sn);
  const jawPiv = [0, hy - hd.hh * 0.34, hz + hd.len * 0.12];

  A.part('head', [0, nb[1] * S, nb[2] * S], () => {
    const lrp = (a, b, t) => a + (b - a) * t;
    rowsF(fam, [
      [0, nb[1] - bh * 0.04, nb[2] - Math.min(0.14, L * 0.14), bw * 0.68 * nkw, bh * 0.76 * nkw],
      [0, (nb[1] + hy) * 0.5, (nb[2] + hz) * 0.5, lrp(bw * 0.48 * nkw, hd.hw * 0.98, 0.45), lrp(bh * 0.56 * nkw, hd.hh * 1.00, 0.45)],
      [0, hy + hd.hh * 0.02, hz + hd.len * 0.02, hd.hw * 0.96, hd.hh * 0.98]
    ], 7, 10, null, { round: [0.08, 0.06], colf: colf });

    const isCanid = sub === 'canid', isFelid = sub === 'felid', isHopper = sub === 'hopper';
    const isUng = stance === 'unguligrade' || stance === 'tylopod';
    const isSaurian = sub === 'theropod' || sub === 'reptile' || sub === 'amphibian' || sub === 'anuran' || sub === 'flipper' || hasDuckBill || hasTurtleBeak;
    const hCol = (t, a, q, info) => {
      if (o.hpat) return o.hpat(t, a);
      const cs = Math.cos(a);
      const crown = faHjSm(0.28, 0.98, cs);
      const cheekBelly = faHjSm(0.14, -0.72, cs);
      let col = mix(c.a, c.d, (isCanid || isFelid ? 0.24 : 0.14) * crown);
      const creamMix = (isCanid || isFelid || isHopper) ? 0.72 : 0.56;
      col = mix(col, c.b || c.a, creamMix * cheekBelly + (t > 0.78 && !isUng ? 0.12 * (1 - crown) : 0));
      if ((isCanid || isFelid) && info && info.inMouth > 0.1 && cs < -0.52) {
        col = mix(col, 0x1e1612, 0.46 * info.inMouth * faHjSm(-0.52, -0.94, cs));
      }
      return col;
    };
    const skullEndZ = hasAvianBeak ? (hz + hd.len * 0.48) : (hz + hd.len * 0.95);
    let headStations, nTop = 2.38, lipFrac = 0.28, rictusT = 0.30;
    if (hasAvianBeak) {
      nTop = 2.06; rictusT = 0.52;
      headStations = [
        [hz - hd.len * 0.18, hd.hw * 0.78, hy + hd.hh * 0.78, hy - hd.hh * 0.72],
        [hz + hd.len * 0.04, hd.hw * 1.02, hy + hd.hh * 1.04, hy - hd.hh * 0.82],
        [hz + hd.len * 0.22, hd.hw * 0.96, hy + hd.hh * 0.94, hy - hd.hh * 0.68],
        [hz + hd.len * 0.36, hd.hw * 0.70, hy + hd.hh * 0.54 - hd.drop * 0.22, hy - hd.hh * 0.44 - hd.drop * 0.24],
        [skullEndZ, hd.hw * 0.50, hy + hd.hh * 0.30 - hd.drop * 0.38, hy - hd.hh * 0.32 - hd.drop * 0.40]
      ];
    } else if (isCanid) {
      /* Coyote / Wolf gold-standard profile (after charactermodels/tools/heads.py): broad zygoma, crisp forehead stop, slender flat-bridged muzzle */
      nTop = 2.40; lipFrac = 0.24; rictusT = 0.30;
      headStations = [
        [hz - hd.len * 0.18, hd.hw * 0.80, hy + hd.hh * 0.80, hy - hd.hh * 0.76],
        [hz + hd.len * 0.05, hd.hw * 1.05, hy + hd.hh * 1.03, hy - hd.hh * 0.84],
        [hz + hd.len * 0.25, hd.hw * 0.95, hy + hd.hh * 0.93, hy - hd.hh * 0.64 - hd.drop * 0.14],
        [hz + hd.len * 0.43, Math.min(hd.hw * 0.74, muzW * 1.16), hy + hd.hh * 0.44 - hd.drop * 0.36, hy - hd.hh * 0.42 - hd.drop * 0.38],
        [hz + hd.len * 0.72, muzW * 0.84, hy + muzH * 0.40 - hd.drop * 0.58, hy - muzH * 0.44 - hd.drop * 0.60],
        [skullEndZ, muzW * 0.66, hy + muzH * 0.26 - hd.drop * 0.72, hy - muzH * 0.40 - hd.drop * 0.74]
      ];
    } else if (isFelid) {
      /* Pantherine / Felid profile: broad rounded cranium, wide zygomatic arches, short crisp stop, plump mystacial whisker-pads */
      nTop = 2.26; lipFrac = 0.25; rictusT = 0.32;
      headStations = [
        [hz - hd.len * 0.18, hd.hw * 0.82, hy + hd.hh * 0.82, hy - hd.hh * 0.76],
        [hz + hd.len * 0.06, hd.hw * 1.06, hy + hd.hh * 1.04, hy - hd.hh * 0.84],
        [hz + hd.len * 0.27, hd.hw * 0.98, hy + hd.hh * 0.93, hy - hd.hh * 0.66 - hd.drop * 0.15],
        [hz + hd.len * 0.46, Math.min(hd.hw * 0.82, muzW * 1.18), hy + hd.hh * 0.50 - hd.drop * 0.35, hy - hd.hh * 0.46 - hd.drop * 0.38],
        [hz + hd.len * 0.75, muzW * 1.02, hy + muzH * 0.42 - hd.drop * 0.56, hy - muzH * 0.50 - hd.drop * 0.60],
        [skullEndZ, muzW * 0.74, hy + muzH * 0.26 - hd.drop * 0.70, hy - muzH * 0.44 - hd.drop * 0.74]
      ];
    } else if (isHopper) {
      /* Leporid / Hopper profile: arched Roman nasal bridge, plump whisker cheeks, high dorsolateral orbits */
      nTop = 2.24; lipFrac = 0.28; rictusT = 0.44;
      headStations = [
        [hz - hd.len * 0.18, hd.hw * 0.78, hy + hd.hh * 0.78, hy - hd.hh * 0.72],
        [hz + hd.len * 0.06, hd.hw * 1.02, hy + hd.hh * 1.04, hy - hd.hh * 0.82],
        [hz + hd.len * 0.34, hd.hw * 0.98, hy + hd.hh * 0.96 - hd.drop * 0.10, hy - hd.hh * 0.70 - hd.drop * 0.20],
        [hz + hd.len * 0.66, Math.min(hd.hw * 0.88, muzW * 1.14), hy + hd.hh * 0.66 - hd.drop * 0.36, hy - hd.hh * 0.50 - hd.drop * 0.48],
        [skullEndZ, muzW * 0.74, hy + muzH * 0.30 - hd.drop * 0.68, hy - muzH * 0.44 - hd.drop * 0.74]
      ];
    } else if (isUng) {
      /* Ungulate / Tylopod profile: flat broad frontal/orbital table, deep masseter jowl ramus, malar facial crest tapering to flared muffle */
      nTop = 2.58; lipFrac = 0.28; rictusT = 0.42;
      headStations = [
        [hz - hd.len * 0.18, hd.hw * 0.84, hy + hd.hh * 0.86, hy - hd.hh * 0.84],
        [hz + hd.len * 0.06, hd.hw * 1.04, hy + hd.hh * 1.04, hy - hd.hh * 0.94],
        [hz + hd.len * 0.28, hd.hw * 1.02, hy + hd.hh * 0.94 - hd.drop * 0.14, hy - hd.hh * 0.78 - hd.drop * 0.20],
        [hz + hd.len * 0.56, Math.min(hd.hw * 0.84, muzW * 1.06), hy + hd.hh * 0.60 - hd.drop * 0.44, hy - hd.hh * 0.52 - hd.drop * 0.48],
        [hz + hd.len * 0.80, muzW * 0.90, hy + muzH * 0.44 - hd.drop * 0.64, hy - muzH * 0.44 - hd.drop * 0.66],
        [skullEndZ, muzW * 0.82, hy + muzH * 0.34 - hd.drop * 0.74, hy - muzH * 0.42 - hd.drop * 0.78]
      ];
    } else if (isSaurian) {
      /* Lizardman / Archosaur / Amphibian gold-standard profile (after charactermodels/tools/reptile.py): flat-topped superellipse skull & canthus rostralis */
      nTop = 2.68; lipFrac = 0.22; rictusT = 0.24;
      headStations = [
        [hz - hd.len * 0.18, hd.hw * 0.84, hy + hd.hh * 0.76, hy - hd.hh * 0.68],
        [hz + hd.len * 0.06, hd.hw * 1.06, hy + hd.hh * 0.98, hy - hd.hh * 0.76],
        [hz + hd.len * 0.28, hd.hw * 0.98, hy + hd.hh * 0.92 - hd.drop * 0.12, hy - hd.hh * 0.62 - hd.drop * 0.18],
        [hz + hd.len * 0.58, Math.min(hd.hw * 0.86, muzW * 1.04), hy + muzH * 0.62 - hd.drop * 0.42, hy - hd.hh * 0.46 - hd.drop * 0.46],
        [hz + hd.len * 0.82, muzW * 0.88, hy + muzH * 0.46 - hd.drop * 0.62, hy - muzH * 0.40 - hd.drop * 0.64],
        [skullEndZ, muzW * 0.70, hy + muzH * 0.32 - hd.drop * 0.72, hy - muzH * 0.36 - hd.drop * 0.74]
      ];
    } else {
      /* Ursid / Mustelid / Beaver plantigrade profile: broad domed cranium & masseter cheeks, distinct stop, square-bridged muzzle */
      nTop = 2.40; lipFrac = 0.26; rictusT = 0.34;
      headStations = [
        [hz - hd.len * 0.18, hd.hw * 0.84, hy + hd.hh * 0.82, hy - hd.hh * 0.78],
        [hz + hd.len * 0.06, hd.hw * 1.06, hy + hd.hh * 1.05, hy - hd.hh * 0.86],
        [hz + hd.len * 0.26, hd.hw * 0.98, hy + hd.hh * 0.94, hy - hd.hh * 0.70 - hd.drop * 0.16],
        [hz + hd.len * 0.46, Math.min(hd.hw * 0.84, muzW * 1.10), hy + hd.hh * 0.54 - hd.drop * 0.34, hy - hd.hh * 0.48 - hd.drop * 0.38],
        [hz + hd.len * 0.74, muzW * 0.94, hy + muzH * 0.46 - hd.drop * 0.56, hy - muzH * 0.46 - hd.drop * 0.58],
        [skullEndZ, muzW * 0.78, hy + muzH * 0.32 - hd.drop * 0.70, hy - muzH * 0.42 - hd.drop * 0.74]
      ];
    }

    const forwardEye = isFelid || isCanid || stance === 'plantigrade' && !isHopper && sub !== 'anuran';
    const highEye = sub === 'anuran' || o.key === 'long-snout-gharial';
    const ex = hd.hw * (isFelid ? 0.58 : (isCanid ? 0.62 : (forwardEye ? 0.66 : (hasAvianBeak ? 0.74 : 0.84))));
    const ey = hy + hd.hh * (highEye ? 0.62 : (isHopper ? 0.34 : (isUng ? 0.32 : 0.28))) - (isUng ? hd.drop * 0.08 : 0);
    const ez = hz + hd.len * (hasAvianBeak ? 0.22 : (isFelid || isCanid ? 0.29 : 0.27));
    const er = Math.max(0.010, Math.min(hd.hh, hd.hw) * (sub === 'anuran' ? 0.34 : (isBird ? 0.27 : (isHopper || isFelid ? 0.24 : 0.22))));
    const eyeGaze = highEye ? [0.70, 0.24, 0.67] : (isFelid ? [0.38, 0.05, 0.92] : (isCanid ? [0.46, 0.06, 0.88] : (forwardEye ? [0.54, 0.06, 0.84] : [0.83, 0.06, 0.55])));
    const eyeTilt = isFelid ? 0.18 : (isCanid ? 0.16 : (isSaurian ? 0.12 : 0.10));
    const hasNosBoss = !hasAvianBeak && !hasDuckBill && !hasTurtleBeak;
    const nosX = muzW * (isUng ? 0.44 : (isSaurian ? 0.36 : 0.28));
    const nosY = hy + muzH * (isSaurian ? 0.18 : 0.06) - hd.drop * 0.68;
    const nosZ = hz + hd.len * (isSaurian ? 0.88 : 0.90);

    A.sculptSkull(fam, {
      S: S, nt: 13, ns: 16, nTop: nTop,
      lipFrac: lipFrac, rictusT: rictusT,
      round: [0.10, hasAvianBeak ? 0.08 : 0.14],
      stations: headStations,
      cheek: [hd.hw * 0.76, hy - hd.hh * 0.18, hz + hd.len * 0.10, hd.hw * 0.34, hd.hh * 0.36, hd.len * 0.22, isFelid || isCanid ? 0.24 : 0.18],
      eye: [ex, ey, ez, er], gaze: eyeGaze, eyeTilt: eyeTilt,
      brow: isSaurian || isUng ? 0.44 : (isCanid || isFelid ? 0.36 : 0.28),
      jugal: isSaurian || isCanid || isFelid ? 0.22 : 0.16,
      liner: isCanid || isFelid ? 0.58 : 0.46,
      nostril: hasNosBoss ? [nosX, nosY, nosZ, Math.max(0.008, muzW * (isUng ? 0.24 : 0.18))] : null,
      colf: hCol
    });

    /* Species-specific bills, sculpted wet rhinarium nose-pads, comma nostrils & philtrum */
    const beakCol = c.h != null ? c.h : (c.m != null ? c.m : (c.f != null ? c.f : 0xd89830));
    if (hasAvianBeak) {
      if (o.bill) {
        rowsF('horn', [
          [0, hy - hd.drop * 0.36, hz + hd.len * 0.38, hd.hw * 0.54, hd.hh * 0.36],
          [0, hy - hd.drop * 0.68, hz + hd.len * 0.78, hd.hw * 0.56, hd.hh * 0.25],
          [0, hy - hd.drop * 0.82, hz + hd.len * 1.01, hd.hw * 0.45, hd.hh * 0.17]
        ], 6, 8, beakCol, { round: [0.05, 0.22] });
      } else {
        rowsF('horn', [
          [0, hy - hd.drop * 0.34, hz + hd.len * 0.38, hd.hw * 0.46, hd.hh * 0.36],
          [0, hy - hd.drop * 0.66, hz + hd.len * 0.80, hd.hw * 0.23, hd.hh * 0.21],
          [0, hy - hd.drop * 0.88, hz + hd.len * 1.03, hd.hw * 0.07, hd.hh * 0.08]
        ], 6, 7, beakCol, { round: [0.05, 0.2] });
      }
      for (const sx of [-1, 1]) elF('skin', sx * hd.hw * 0.15, hy - hd.drop * 0.42, hz + hd.len * 0.56, hd.hw * 0.055, hd.hh * 0.045, hd.len * 0.048, 0x181210, { seg: 4 });
      if (o.key === 'turkey') {
        rowsF('skin', [[0, hy - hd.hh * 0.2, hz + hd.len * 0.36, hd.hw * 0.18, hd.hh * 0.18], [0, hy - hd.hh * 1.35, hz + hd.len * 0.30, hd.hw * 0.22, hd.hh * 0.24], [0, hy - hd.hh * 2.1, hz + hd.len * 0.22, hd.hw * 0.10, hd.hh * 0.12]], 5, 6, 0xc82822, { round: [0.1, 0.25] });
      }
    } else if (hasDuckBill) {
      rowsF('horn', [
        [0, hy - hd.drop * 0.65, hz + hd.len * 0.72, muzW * 0.86, muzH * 0.50],
        [0, hy - hd.drop * 0.88, hz + hd.len * 0.98, muzW * 1.06, muzH * 0.34],
        [0, hy - hd.drop * 0.96, hz + hd.len * 1.11, muzW * 0.86, muzH * 0.22]
      ], 6, 9, mix(c.m || c.d, 0x3a3228, 0.45), { round: [0.06, 0.22] });
    } else if (hasTurtleBeak) {
      rowsF('horn', [
        [0, hy - hd.drop * 0.55, hz + hd.len * 0.72, muzW * 0.74, muzH * 0.56],
        [0, hy - hd.drop * 0.92, hz + hd.len * 0.96, muzW * 0.44, muzH * 0.40],
        [0, hy - hd.drop * 1.20, hz + hd.len * 1.01, muzW * 0.16, muzH * 0.18]
      ], 5, 7, mix(c.h || c.d, 0x3a3228, 0.4), { round: [0.06, 0.2] });
    } else {
      /* Wet rhinarium pad ('skin') on carnivorans, plantigrades, hoppers & bovids + dark comma nostril pits */
      const noseCol = isFelid ? 0x864440 : (isHopper ? 0xb47472 : 0x181210);
      const nrX = Math.min(muzW * (isFelid ? 0.38 : 0.46), 0.062), nrY = Math.min(muzH * 0.32, 0.046);
      if (isFelid || isCanid || stance === 'plantigrade' || o.key === 'lowland-aurochs') {
        const nzPad = hz + hd.len * 0.955, nyPad = hy - hd.drop * 0.71;
        elF('skin', 0, nyPad, nzPad, nrX, nrY, Math.min(hd.len * 0.065, 0.034), noseCol, { seg: 6 });
        /* Vertical philtrum groove below rhinarium */
        elF('skin', 0, nyPad - nrY * 0.92, nzPad - Math.min(hd.len * 0.015, 0.008), nrX * 0.16, nrY * 0.52, Math.min(hd.len * 0.03, 0.015), 0x120c0a, { seg: 4 });
      }
      for (const sx of [-1, 1]) {
        const nx = sx * (isUng ? muzW * 0.46 : (isSaurian ? muzW * 0.36 : nrX * 0.58));
        const ny = isSaurian ? (hy + muzH * 0.18 - hd.drop * 0.68) : (hy - hd.drop * 0.70);
        const nz = hz + hd.len * (isSaurian ? 0.89 : (isUng ? 0.92 : 0.97));
        elF('skin', nx, ny, nz, muzW * (isUng ? 0.11 : 0.075), muzH * (isUng ? 0.10 : 0.065), Math.min(hd.len * 0.04, 0.022), 0x0e0908, { seg: 5, ry: sx * 0.32, rz: -sx * 0.24 });
      }
      if (isSaurian && sub !== 'anuran') {
        /* Recessed oval reptilian tympanum ear drum behind orbit (after Lizardman reptile.py) */
        for (const sx of [-1, 1]) {
          elF('skin', sx * hd.hw * 0.92, hy - hd.hh * 0.04, hz + hd.len * 0.05, hd.hw * 0.05, hd.hh * 0.18, hd.len * 0.045, mix(c.d, 0x18120e, 0.55), { seg: 5, ry: sx * 0.18 });
        }
      }
    }

    /* Recessed upper oral palate ('mouth') & upper dentition on carnivores/crocodilians */
    elF('mouth', 0, hy - hd.drop * 0.66 - hd.hh * 0.22, hz + hd.len * 0.56, muzW * 0.38, hd.hh * 0.04, hd.len * 0.22, 0x581e22, { seg: 5 });
    if (isFelid || isCanid || sub === 'theropod') {
      const fLen = hd.hh * (isFelid ? 0.32 : 0.24);
      for (const sx of [-1, 1]) co([sx * muzW * 0.42, hy - hd.drop * 0.66 - hd.hh * 0.16, hz + hd.len * 0.75], [sx * muzW * 0.40, hy - hd.drop * 0.66 - hd.hh * 0.18 - fLen, hz + hd.len * 0.77], hd.hw * 0.058, 0.002, 0xf2ece0, 'horn', 4);
    } else if (o.key === 'long-snout-gharial' || o.key === 'vent-hunter' || o.key === 'lake-plesiosaur') {
      for (let q = 0; q < 6; q++) for (const sx of [-1, 1]) {
        const tz = hz + hd.len * (0.32 + q * 0.1);
        co([sx * muzW * 0.56, hy - hd.hh * 0.24, tz], [sx * muzW * 0.54, hy - hd.hh * 0.46, tz + 0.01], hd.hw * 0.052, 0.002, 0xf0ead8, 'horn', 4);
      }
    }

    /* Proudly Visible Glossy Anatomical Eyes seated inside the carved almond orbital sockets */
    const irisC = o.eyeC == null ? (isPred ? 0xd8a828 : (isHopper ? 0x422614 : 0x684420)) : o.eyeC;
    const horizPupil = isUng || sub === 'anuran';
    const slitPupil = isFelid || sub === 'reptile' || sub === 'theropod' || o.key === 'red-dire-fox' || o.key === 'tide-fox';
    A.sculptEyes(fam, {
      S: S, eye: [ex, ey, ez, er], gaze: eyeGaze, eyeTilt: eyeTilt,
      iris: irisC,
      sclera: isCanid || isFelid ? 0x1c1510 : 0x16110d,
      pupil: horizPupil ? 'horiz' : (slitPupil ? 'slit' : 'round'),
      lidTop: mix(c.a, c.d, isCanid || isFelid ? 0.56 : 0.44),
      lidBot: isHopper ? mix(c.b || c.a, 0xf0eadc, 0.35) : mix(c.a, c.d, 0.34)
    });

    /* Socketed Horns, Antlers, Frills, and Cranial Crests (flush frontal pedicles, zero air gap) */
    const hn = o.hn || { kind: 'none' };
    for (const s of [-1, 1]) {
      const bx = s * hd.hw * 0.62, by = hy + hd.hh * 0.68, bz = hz + hd.len * 0.1, sz = hn.s == null ? 1 : hn.s;
      if (hn.kind !== 'none' && hn.kind !== 'three') {
        const pedR = Math.min(hd.hw * 0.18, 0.036 * sz);
        e(bx, by - 0.012, bz, pedR, pedR * 0.85, pedR, mix(c.a, c.d, 0.38), { seg: 6 });
      }
      if (hn.kind === 'curve') rowsF('horn', [[bx, by - 0.01, bz, .032 * sz, .032 * sz], [bx + s * .1 * sz, by + .1 * sz, bz - .02, .024 * sz, .024 * sz], [bx + s * .16 * sz, by + .2 * sz, bz + .08 * sz, .014 * sz, .014 * sz], [bx + s * .1 * sz, by + .26 * sz, bz + .2 * sz, .004 * sz, .004 * sz]], 10, 8, c.h, { round: [0, 0.1] });
      else if (hn.kind === 'curl') rowsF('horn', [[bx, by - 0.01, bz, .042 * sz, .042 * sz], [bx + s * .12 * sz, by + .1 * sz, bz - .06, .035 * sz, .035 * sz], [bx + s * .2 * sz, by - .02 * sz, bz - .04 * sz, .026 * sz, .026 * sz], [bx + s * .17 * sz, by - .12 * sz, bz + .08 * sz, .014 * sz, .014 * sz], [bx + s * .08 * sz, by - .08 * sz, bz + .12 * sz, .004 * sz, .004 * sz]], 12, 10, c.h, { round: [0, 0.1] });
      else if (hn.kind === 'straight') co([bx, by - 0.01, bz], [bx + s * .03 * sz, by + .32 * sz, bz - .06 * sz], .024 * sz, .004, c.h, 'horn');
      else if (hn.kind === 'fork') { co([bx, by - 0.01, bz], [bx + s * .04, by + .22 * sz, bz - .04], .02 * sz, .011, c.h, 'horn'); co([bx + s * .04, by + .21 * sz, bz - .04], [bx + s * .02, by + .34 * sz, bz - .12 * sz], .011, .003, c.h, 'horn'); co([bx + s * .04, by + .21 * sz, bz - .04], [bx + s * .06, by + .3 * sz, bz + .06 * sz], .011, .003, c.h, 'horn'); }
      else if (hn.kind === 'antlers') { const pts = [[bx, by - 0.01, bz], [bx + s * .08 * sz, by + .18 * sz, bz - .06], [bx + s * .16 * sz, by + .34 * sz, bz - .04], [bx + s * .2 * sz, by + .5 * sz, bz + .08]];
        for (let k = 0; k < 3; k++) { co(pts[k], pts[k + 1], .017 * sz * (1 - k * .18), .013 * sz * (1 - k * .18), c.h, 'horn'); elF('horn', pts[k + 1][0], pts[k + 1][1], pts[k + 1][2], .014 * sz, .014 * sz, .014 * sz, c.h, { seg: 5 }); }
        for (let k = 1; k <= 3; k++) co(pts[k], [pts[k][0] + s * .02, pts[k][1] + .12 * sz, pts[k][2] + .1 * sz], .011 * sz, .002, c.h, 'horn'); }
      else if (hn.kind === 'three') { if (s > 0) co([0, hy + hd.hh * 0.25, hz + hd.len * 0.74], [0, hy + hd.hh * 0.48 + .16 * sz, hz + hd.len * 0.9], .034 * sz, .005, c.h, 'horn');
        co([bx * 1.1, by - 0.02, bz + hd.len * 0.26], [bx * 1.5, by + .1 * sz, bz + hd.len * 0.9 + .22 * sz], .03 * sz, .004, c.h, 'horn'); }
    }
    if (o.frill) faHjPlate(A, 'horn', (u, w) => { const a = 2 * u - 1; return [a * (hd.hw * 0.95 + 0.3 * w * o.frill) * S, (hy + hd.hh * 0.55 + 0.3 * w * o.frill * (1 - a * a * 0.5)) * S, (hz - 0.02 - 0.05 * w) * S]; }, () => [0.016 * S, 0.016 * S], 12, 5, (u, w) => mix(c.m || c.a, c.h, w));
    if (o.crest) {
      if (isBird) {
        rowsF('feather', [[0, hy + hd.hh * 0.72, hz + hd.len * 0.08, hd.hw * 0.32, hd.hh * 0.26], [0, hy + hd.hh * 0.92 + o.crest * 0.65, hz - hd.len * 0.22, hd.hw * 0.22, hd.hh * 0.20], [0, hy + hd.hh * 0.80 + o.crest * 0.95, hz - hd.len * 0.52, hd.hw * 0.08, hd.hh * 0.08]], 5, 6, c.m || c.d, { round: [0.1, 0.25] });
      } else if (o.key === 'hot-spring-axolotl') {
        for (const sx of [-1, 1]) for (let g = 0; g < 3; g++) co([sx * hd.hw * 0.78, hy + hd.hh * (0.05 + g * 0.22), hz - hd.len * 0.06], [sx * (hd.hw * 1.15 + o.crest * 0.75), hy + hd.hh * (0.25 + g * 0.32) + o.crest * 0.45, hz - hd.len * (0.22 + g * 0.08)], 0.012, 0.003, c.m == null ? 0xe86a7a : c.m, 'membrane', 5);
      } else {
        for (let k = 0; k < 5; k++) { const cz = hz - hd.len * 0.04 + k * (hd.len * 0.12), cy = hy + hd.hh * (0.76 - k * 0.05);
          co([0, cy, cz], [0, cy + o.crest * (1 - k * 0.12), cz - hd.len * 0.08], Math.max(0.010, hd.hw * 0.18), 0.002, c.m || c.d, 'horn', 5); }
      }
    }
  });

  /* 2b. Working Hinged Lower Jaw ('jaw', narrower than upper muzzle & tucked cleanly beneath overhanging upper labial margin) */
  A.part('jaw', [jawPiv[0] * S, jawPiv[1] * S, jawPiv[2] * S], () => {
    const lrp = (a, b, t) => a + (b - a) * t;
    if (hasAvianBeak) {
      const lowBeak = c.h != null ? c.h : (c.m != null ? c.m : (c.f != null ? c.f : 0xd89830));
      rowsF('horn', [
        [0, hy - hd.drop * 0.42 - hd.hh * 0.12, hz + hd.len * 0.36, hd.hw * (o.bill ? 0.44 : 0.34), hd.hh * 0.16],
        [0, hy - hd.drop * 0.84 - hd.hh * 0.08, hz + hd.len * (o.bill ? 0.94 : 0.96), hd.hw * (o.bill ? 0.36 : 0.055), hd.hh * (o.bill ? 0.11 : 0.055)]
      ], 5, 7, mix(lowBeak, 0x2a1c10, 0.18), { round: [0.08, 0.2] });
      elF('mouth', 0, hy - hd.drop * 0.58 - hd.hh * 0.08, hz + hd.len * 0.58, hd.hw * 0.25, hd.hh * 0.045, hd.len * 0.18, 0x7a2a2e, { seg: 5 });
    } else {
      const jFam = hasDuckBill || hasTurtleBeak ? 'horn' : fam;
      const jEnd = hz + hd.len * (hasDuckBill ? 1.03 : 0.86);
      const isUngJ = stance === 'unguligrade' || stance === 'tylopod';
      rowsF(jFam, [
        [0, hy - hd.hh * (isUngJ ? 0.52 : 0.40), hz + hd.len * 0.06, hd.hw * (isUngJ ? 0.72 : 0.66), hd.hh * (isUngJ ? 0.34 : 0.26)],
        [0, hy - hd.drop * 0.56 - hd.hh * 0.28, lrp(hz + hd.len * 0.08, jEnd, 0.52), muzW * 0.62, hd.hh * 0.20],
        [0, hy - hd.drop * 0.78 - hd.hh * 0.22, jEnd, muzW * (hasDuckBill ? 0.72 : 0.44), hd.hh * 0.13]
      ], 6, 9, hasDuckBill || hasTurtleBeak ? mix(c.h || c.m || c.d, 0x3a3228, 0.42) : null, { round: [0.12, 0.22], colf: hasDuckBill || hasTurtleBeak ? null : (t, a) => {
        const rim = Math.cos(a) > 0.45 && t > 0.25 ? 0.28 : 0;
        return mix(mix(c.b || c.a, c.d, 0.14 * t), 0x1e1612, rim);
      } });
      elF('mouth', 0, hy - hd.drop * 0.56 - hd.hh * 0.18, hz + hd.len * 0.52, muzW * 0.32, hd.hh * 0.04, hd.len * 0.22, 0xd0686c, { seg: 6 });
      if (o.key === 'giant-beaver' || sub === 'hopper') {
        elF('horn', 0, hy - hd.drop * 0.70 - hd.hh * 0.14, hz + hd.len * 0.82, muzW * 0.20, hd.hh * 0.10, hd.len * 0.036, 0xd88a28, { seg: 5 });
      }
    }
  });

  /* 3. Cupped Anatomical Pinna Ears ('earL' / 'earR' with darker outer tip shading, concave pink-cream concha hollow & tragus base) */
  if (o.ear && o.ear.kind !== 'none') for (const s of [-1, 1]) {
    const ep = [s * hd.hw * 0.66, hy + hd.hh * 0.72, hz + hd.len * 0.04];
    A.part(s > 0 ? 'earL' : 'earR', [ep[0] * S, ep[1] * S, ep[2] * S], () => {
      const es = o.ear.s == null ? 1 : o.ear.s, k = o.ear.kind;
      const eLen = (k === 'long' ? 0.22 : k === 'point' ? 0.135 : 0.085) * es;
      const eWid = (k === 'long' ? 0.034 : 0.044) * es;
      const eOut = k === 'long' ? 0.16 : 0.40;
      rowsF(fam, [
        [ep[0] - s * hd.hw * 0.08, ep[1] - hd.hh * 0.10, ep[2], eWid * 0.76, eWid * 0.64],
        [ep[0] + s * eLen * eOut * 0.36, ep[1] + eLen * 0.30, ep[2] - 0.006, eWid * 1.04, eWid * 0.48],
        [ep[0] + s * eLen * eOut * 0.74, ep[1] + eLen * 0.68, ep[2] - 0.012, eWid * (k === 'round' ? 0.92 : 0.68), eWid * 0.34],
        [ep[0] + s * eLen * eOut, ep[1] + eLen, ep[2] - 0.015, eWid * (k === 'round' ? 0.56 : 0.18), eWid * 0.18]
      ], 6, 8, null, { round: [0.10, 0.22], colf: (t, a) => {
        const front = Math.sin(a) * s < -0.15 || Math.cos(a) < -0.25;
        const tipDark = (sub === 'canid' || sub === 'felid' || sub === 'hopper') ? 0.42 * Math.max(0, (t - 0.55) / 0.45) : 0.18 * t;
        return front ? mix(c.b || c.a, 0xd8aca0, 0.26) : mix(c.a, c.d, 0.20 + tipDark);
      } });
      elF('skin', ep[0] + s * eLen * eOut * 0.52, ep[1] + eLen * 0.46, ep[2] + 0.009, eWid * 0.52, eLen * 0.32, eWid * 0.16, mix(c.b || c.a, 0xd49c94, 0.34), { seg: 6, rz: -s * (k === 'long' ? 0.14 : 0.34) });
    });
  }

  /* 4. Socketed Tail ('tail', overlapped deep into the caudal rump so turning never opens a gap) */
  const tl = o.tl || { kind: 'stub', len: 0.2, w: 0.04 }, tb = [0, yc + 0.02, -L * 0.46];
  if (tl.kind !== 'none') A.part('tail', [tb[0] * S, tb[1] * S, tb[2] * S], () => {
    const t0z = tb[2] + Math.min(0.06, L * 0.06);
    if (tl.kind === 'flat') {
      rowsF('scale', [[0, tb[1], t0z, tl.w * 0.95, tl.w * 0.72], [0, tb[1] - 0.02, tb[2] - tl.len * 0.38, tl.w * 2.1, 0.024], [0, tb[1] - 0.04, tb[2] - tl.len * 0.85, tl.w * 1.9, 0.020], [0, tb[1] - 0.05, tb[2] - tl.len * 1.04, tl.w * 0.75, 0.014]], 7, 10, c.d, { round: [0.1, 0.22] });
    } else if (tl.kind === 'long') {
      rowsF(fam, [[0, tb[1], t0z, tl.w * 1.05, tl.w * 0.95], [0, tb[1] - 0.04, tb[2] - tl.len * 0.4, tl.w * 0.72, tl.w * 0.64], [0, tb[1] - 0.10, tb[2] - tl.len * 0.76, tl.w * 0.38, tl.w * 0.34], [0, tb[1] - 0.12, tb[2] - tl.len, tl.w * 0.08, tl.w * 0.08]], 10, 10, null, { round: [0.08, 0.2], colf: colf });
    } else if (tl.kind === 'brush') {
      rowsF(fam === 'feather' ? 'feather' : 'shag', [[0, tb[1], t0z, tl.w * 0.55, tl.w * 0.55], [0, tb[1] - 0.05, tb[2] - tl.len * 0.5, tl.w, tl.w * (isBird ? 0.55 : 1.0)], [0, tb[1] - 0.11, tb[2] - tl.len, tl.w * 0.48, tl.w * 0.42]], 8, 10, mix(c.a, c.b || c.a, 0.28), { shag: fam === 'feather' ? null : [0.12, 5], round: [0.08, 0.22] });
    } else if (tl.kind === 'whip') {
      rowsF(fam, [[0, tb[1], t0z, tl.w * 1.1, tl.w * 1.1], [0, tb[1] - 0.03, tb[2] - tl.len * 0.55, tl.w * 0.62, tl.w * 0.62], [0, tb[1] - 0.05, tb[2] - tl.len, tl.w * 0.36, tl.w * 0.36]], 7, 7, c.a, { round: [0.08, 0.1] });
      elF('hair', 0, tb[1] - 0.06, tb[2] - tl.len - 0.03, tl.w * 1.35, tl.w * 1.35, 0.065, c.d, { seg: 7 });
    } else {
      rowsF(fam, [[0, tb[1], t0z, tl.w * 1.08, tl.w * 0.98], [0, tb[1] - 0.02, tb[2] - tl.len * 0.5, tl.w * 0.68, tl.w * 0.64], [0, tb[1] - 0.04, tb[2] - tl.len, tl.w * 0.26, tl.w * 0.26]], 6, 8, c.a, { round: [0.08, 0.22] });
    }
  });

  /* 5. Posture-Specific Limbs & Feet (Digitigrade vs Unguligrade vs Tylopod vs Plantigrade vs Graviportal vs Sprawl) */
  const nl = o.biped ? 2 : 4, fz = L * 0.34, hz2 = -L * 0.31;
  const fc = c.f == null ? 0x1c1814 : c.f;
  const legCol = (t) => mix(c.a, c.d, 0.22 * t);
  const maxHalfX = Math.min(o.maxW ? o.maxW * 0.5 * (o.biped ? 0.94 : 1.02) : bw * 1.24, bw * 1.24);
  for (let i = 0; i < nl; i++) {
    const s = (i & 1) ? -1 : 1, hind = o.biped ? 1 : i >> 1;
    const z = hind ? (o.biped ? -0.05 * L : hz2) : fz;
    const xHip = bw * (sp ? 0.78 : 0.64), xFoot = bw * (sp ? 0.85 : 0.70);
    const yHip = yc - bh * (sp ? 0.18 : 0.20);
    const hRow = (cx, cy, cz, rx, rz) => {
      const r = Math.min(rx, Math.max(lt * 1.15, maxHalfX - bw * 0.28));
      const lim = Math.max(bw * 0.28, maxHalfX - r);
      return [s * Math.min(cx, lim), cy, cz, r, rz];
    };

    if (o.flipper) {
      const fw = o.flipper * (hind ? 0.72 : 1.0), lg = Math.max(o.legH, 0.16);
      const p0 = [s * bw * 0.56, yHip, z];
      const fr = [
        [s * bw * 0.38, yHip + bh * 0.08, z, fw * 0.46, fw * 0.20],
        [s * (bw + lg * 0.48), yHip * 0.52, z + (hind ? -0.03 : 0.03), fw * 0.58, fw * 0.09],
        [s * (bw + lg * 0.94), 0.016, z + (hind ? -0.10 : 0.06), fw * 0.30, fw * 0.045]
      ];
      A.part('leg' + i, [p0[0] * S, p0[1] * S, p0[2] * S], () => rowsF(fam, fr, 9, 10, null, { round: [0.12, 0.22], colf: (t) => mix(c.a, c.d, 0.35 * t) }));
      continue;
    }

    const pivY = (sp || sub === 'anuran') ? yHip : (yc + bh * (hind ? 0.18 : 0.14));
    A.part('leg' + i, [s * xHip * S, pivY * S, z * S], () => {
      if (sub === 'anuran') {
        const lg = Math.max(o.legH, 0.10);
        if (hind) {
          /* Folded Z-spring anuran jumping hindlimb + long webbed 5-toed plantigrade pes */
          const kn = [s * (bw + lg * 0.95), yHip + lg * 0.18, z + lg * 0.34];
          const hk = [s * (bw + lg * 0.76), 0.032, z - lg * 0.38];
          const ft = [s * (bw + lg * 0.88), 0.016, z + lg * 0.18];
          rowsF(fam, [
            [s * bw * 0.38, yHip + bh * 0.08, z, lt * 1.55, lt * 1.48],
            [kn[0], kn[1], kn[2], lt * 1.15, lt * 1.10],
            [hk[0], hk[1], hk[2], lt * 0.82, lt * 0.78],
            [ft[0], ft[1], ft[2], lt * 0.78, 0.016]
          ], 10, 8, null, { round: [0.12, 0.12], colf: legCol });
          elF('skin', ft[0], 0.010, ft[2] + lt * 0.65, lt * 1.15, 0.009, lt * 1.05, mix(c.a, c.d, 0.32), { seg: 8 });
          for (let d = -2; d <= 2; d++) co([ft[0] + d * lt * 0.26, 0.012, ft[2]], [ft[0] + d * lt * 0.52, 0.005, ft[2] + lt * (1.85 - 0.14 * Math.abs(d))], lt * 0.22, lt * 0.09, mix(c.a, c.d, 0.36), 'skin', 5);
          if (o.key === 'giant-spadefoot') elF('horn', ft[0] - s * lt * 0.45, 0.012, hk[2] + lt * 0.35, lt * 0.28, 0.012, lt * 0.36, 0x241a12, { seg: 6 });
        } else {
          const elB = [s * (bw + lg * 0.58), yHip * 0.62, z + 0.03], wr = [s * (bw + lg * 0.48), 0.016, z + 0.06];
          rowsF(fam, [[s * bw * 0.40, yHip + bh * 0.06, z, lt * 1.18, lt * 1.12], [elB[0], elB[1], elB[2], lt * 0.82, lt * 0.82], [wr[0], wr[1], wr[2], lt * 0.68, 0.016]], 8, 8, null, { round: [0.12, 0.14], colf: legCol });
          for (let d = -1.5; d <= 1.5; d += 1) co([wr[0] + d * lt * 0.20, 0.012, wr[2]], [wr[0] + d * lt * 0.38, 0.005, wr[2] + lt * 1.15], lt * 0.18, lt * 0.08, mix(c.a, c.d, 0.35), 'skin', 5);
        }
      } else if (sp) {
        /* Sprawling plantigrade reptile or clawless urodele amphibian: continuous welded shoulder -> elbow -> ankle -> dorsal metapodium */
        const lg = Math.max(o.legH, 0.11), isAmph = sub === 'amphibian';
        const elB = [s * (bw + lg * 0.84), yHip - 0.015, z + (hind ? -0.03 : 0.03)];
        const an = [s * (bw + lg * 0.94), Math.max(0.024, lt * 0.78), z + (hind ? -0.08 : 0.08)];
        rowsF(fam, [
          [s * bw * 0.38, yHip + bh * 0.08, z, lt * 1.52, lt * 1.42],
          [elB[0], elB[1], elB[2], lt * 1.08, lt * 1.04],
          [0.28 * elB[0] + 0.72 * an[0], Math.max(0.032, elB[1] * 0.40, lt * 1.38), 0.28 * elB[2] + 0.72 * an[2], lt * 0.86, lt * 0.88],
          [an[0], an[1], an[2] + lt * 0.10, Math.max(0.014, lt * 0.48), lt * 0.88],
          [an[0], Math.max(0.018, lt * 0.48), an[2] + lt * 0.84, Math.max(0.011, lt * 0.32), lt * 0.92]
        ], 14, 8, null, { round: [0.12, 0.12], colf: legCol });
        elF('skin', an[0], 0.008, an[2] + lt * 0.42, lt * 0.86, 0.008, lt * 0.78, mix(c.a, c.d, 0.42), { seg: 6 });
        const nToes = isAmph && !hind ? 4 : 5, rToe0 = lt * 0.22, rToe1 = lt * (isAmph ? 0.12 : 0.10);
        for (let ti = 0; ti < nToes; ti++) {
          const u = (ti / (nToes - 1)) * 2 - 1;
          const tb0 = [an[0] + u * lt * 0.48, Math.max(0.016, rToe0 * 1.35), an[2] + lt * 0.56];
          const tt = [an[0] + u * lt * 0.98 + s * lt * 0.18, Math.max(0.010, rToe1 * 1.35), an[2] + lt * (1.52 - 0.25 * u * u)];
          co(tb0, tt, rToe0, rToe1, mix(c.a, c.d, 0.34), isAmph ? 'skin' : fam, 5);
          if (!isAmph) co([tt[0], tt[1], tt[2] - lt * 0.08], [tt[0] + u * lt * 0.14, Math.max(0.005, lt * 0.08), tt[2] + lt * 0.52], rToe1, 0.0025, fc, 'horn', 4);
        }
      } else if (isBird || isTheropod) {
        /* Digitigrade Biped: buried pelvic root -> lateral thigh haunch -> elevated backward hock -> tarsometatarsus welded around ankle into dorsal foot base */
        const hockY = o.legH * (isTheropod ? 0.44 : 0.48), ankleY = Math.max(0.024, lt * 0.78);
        const kn = [s * xFoot, o.legH * 0.74, z + 0.14 * o.legH];
        const hk = [s * xFoot, hockY, z - 0.14 * o.legH];
        const an = [s * xFoot, ankleY, z + 0.04 * o.legH];
        const shankCol = o.footC || (isTheropod ? mix(c.a, c.d, 0.25) : fc);
        rowsF(fam, [
          [s * bw * 0.20, yc + bh * 0.22, z - 0.03 * L, Math.min(lt * 1.35, bw * 0.46), lt * 1.85],
          hRow(bw * 0.70, yHip + bh * 0.02, z + 0.02 * o.legH, Math.max(lt * 2.12, bw * 0.42), lt * 2.42),
          [kn[0], kn[1], kn[2], lt * 1.32, lt * 1.42]
        ], 9, 9, null, { up: [0, 0, 1], round: [0.12, 0.12], colf: colf });
        rowsF('scale', [
          [kn[0], kn[1] + lt * 0.32, kn[2] - lt * 0.08, lt * 1.18, lt * 1.24],
          [hk[0], hk[1], hk[2], lt * 0.84, lt * 0.92],
          [an[0], ankleY * 1.18, an[2] - lt * 0.06, lt * 0.68, lt * 0.66],
          [an[0], ankleY * 0.72, an[2] + lt * 0.22, lt * 0.82, ankleY * 0.52],
          [an[0], ankleY * 0.56, an[2] + lt * 0.78, lt * 0.86, ankleY * 0.42]
        ], 12, 8, shankCol, { footUp: true, round: [0.12, 0.12] });
        elF('skin', an[0], 0.011, an[2] + lt * 0.55, lt * 0.78, 0.011, lt * 0.88, 0x1e1713, { seg: 7 });
        if (sub === 'waterfowl') {
          /* Webbed palmate 3-toed waterfowl foot with phalangeal toe rays, terminal nails & hallux */
          elF('skin', an[0], 0.008, an[2] + lt * 2.0, lt * 2.25, 0.007, lt * 2.15, shankCol, { seg: 9 });
          for (let d = -1; d <= 1; d++) {
            const knT = [an[0] + d * lt * 1.0, 0.014, an[2] + lt * 1.9], tt = [an[0] + d * lt * 1.72, 0.009, an[2] + lt * (3.75 - 0.35 * Math.abs(d))];
            co([an[0] + d * lt * 0.32, 0.016, an[2] + lt * 0.45], knT, lt * 0.30, lt * 0.22, shankCol, 'scale', 5);
            co(knT, tt, lt * 0.22, lt * 0.13, shankCol, 'scale', 5);
            co(tt, [tt[0] + d * lt * 0.14, 0.003, tt[2] + lt * 0.42], lt * 0.11, 0.0025, 0x241c14, 'horn', 4);
          }
          co([an[0] - s * lt * 0.25, 0.020, an[2] - lt * 0.05], [an[0] - s * lt * 0.32, 0.008, an[2] - lt * 0.88], lt * 0.18, lt * 0.08, shankCol, 'scale', 4);
        } else if (isTheropod) {
          /* Dromaeosaurid foot: 2 multi-phalanx planted Digits III & IV + inner-medial (-s) recurved Digit-II sickle claw + hallux */
          for (const d of [0.05 * s, 0.85 * s]) {
            const knT = [an[0] + d * lt * 0.45, 0.022, an[2] + lt * 1.35], tt = [an[0] + d * lt * 0.82, 0.015, an[2] + lt * (Math.abs(d) < 0.2 ? 2.55 : 2.25)];
            rowsF('scale', [[an[0] + d * lt * 0.22, 0.028, an[2] + lt * 0.48, lt * 0.38, lt * 0.30], [knT[0], knT[1], knT[2], lt * 0.31, lt * 0.26], [tt[0], tt[1], tt[2], lt * 0.22, lt * 0.19]], 5, 5, shankCol, { round: [0.06, 0.10] });
            elF('skin', (knT[0] + tt[0]) * 0.5, 0.008, (knT[2] + tt[2]) * 0.5, lt * 0.25, 0.008, lt * 0.65, 0x1c1512, { seg: 5 });
            rowsF('horn', [[tt[0], tt[1], tt[2] - lt * 0.10, lt * 0.20, lt * 0.18], [tt[0] + d * lt * 0.08, 0.012, tt[2] + lt * 0.52, lt * 0.13, lt * 0.12], [tt[0] + d * lt * 0.14, 0.004, tt[2] + lt * 1.02, 0.003, 0.003]], 4, 5, fc, { round: [0.04, 0.18] });
          }
          const sc0 = [an[0] - s * lt * 0.58, ankleY + lt * 0.32, an[2] + lt * 0.42], sc1 = [sc0[0], ankleY + lt * 1.48, sc0[2] + lt * 0.82], sc2 = [sc0[0], ankleY + lt * 1.15, sc0[2] + lt * 1.42];
          rowsF('scale', [[an[0] - s * lt * 0.30, ankleY * 0.78, an[2] + lt * 0.18, lt * 0.32, lt * 0.28], [sc0[0], sc0[1], sc0[2], lt * 0.26, lt * 0.24]], 3, 5, shankCol, { round: [0.06, 0.08] });
          rowsF('horn', [[sc0[0], sc0[1], sc0[2] - lt * 0.06, lt * 0.25, lt * 0.24], [sc1[0], sc1[1], sc1[2], lt * 0.18, lt * 0.19], [sc2[0], sc2[1], sc2[2], lt * 0.10, lt * 0.11], [sc2[0], ankleY + lt * 0.35, sc2[2] + lt * 0.32, 0.003, 0.003]], 6, 5, fc, { round: [0.04, 0.18] });
          co([an[0] - s * lt * 0.22, ankleY * 0.72, an[2] - lt * 0.06], [an[0] - s * lt * 0.28, 0.012, an[2] - lt * 1.15], lt * 0.22, 0.004, fc, 'horn', 4);
        } else {
          /* Anisodactyl 4-toed terrestrial bird foot with phalangeal knuckles, plantar pads & curved 'horn' claws */
          for (let d = -1; d <= 1; d++) {
            const knT = [an[0] + d * lt * 0.78, 0.015, an[2] + lt * 1.55], tt = [an[0] + d * lt * 1.38, 0.011, an[2] + lt * (3.0 - 0.32 * Math.abs(d))];
            rowsF('scale', [[an[0] + d * lt * 0.28, 0.022, an[2] + lt * 0.45, lt * 0.29, lt * 0.22], [knT[0], knT[1], knT[2], lt * 0.23, lt * 0.19], [tt[0], tt[1], tt[2], lt * 0.15, lt * 0.13]], 5, 5, shankCol, { round: [0.06, 0.10] });
            rowsF('horn', [[tt[0], tt[1], tt[2] - lt * 0.08, lt * 0.14, lt * 0.12], [tt[0] + d * lt * 0.10, 0.009, tt[2] + lt * 0.34, lt * 0.09, lt * 0.08], [tt[0] + d * lt * 0.20, 0.003, tt[2] + lt * 0.68, 0.0025, 0.0025]], 4, 4, 0x221912, { round: [0.04, 0.18] });
          }
          const hTip = [an[0], 0.008, an[2] - lt * 1.25];
          co([an[0], 0.020, an[2] - lt * 0.06], hTip, lt * 0.24, lt * 0.12, shankCol, 'scale', 4);
          co(hTip, [an[0], 0.003, an[2] - lt * 1.68], lt * 0.11, 0.0025, 0x1e1710, 'horn', 4);
        }
      } else if (stance === 'digitigrade') {
        /* Digitigrade Quadruped (Felid / Canid): continuous welded haunch -> stifle/elbow -> hock/carpus -> curved ankle -> dorsal paw (zero ankle-paw divot!) */
        const isFel = sub === 'felid', fzBase = z + (hind ? 0.01 : 0.06) * o.legH, pz = fzBase + lt * 0.52;
        const pawW = lt * (isFel ? 1.04 : 0.94);
        const pts = hind ? [
          [s * bw * 0.22, yc + bh * 0.18, z - 0.03 * L, Math.min(lt * 1.25, bw * 0.48), lt * 1.75],
          hRow(bw * 0.70, yHip - bh * 0.02, z - 0.01 * L, Math.max(lt * 1.92, bw * 0.42), lt * 2.22),
          [s * xFoot, o.legH * 0.60, z + 0.13 * o.legH, lt * 1.32, lt * 1.44],
          [s * xFoot, o.legH * 0.34, z - 0.13 * o.legH, lt * 0.88, lt * 0.98],
          [s * xFoot, Math.max(0.036, lt * 0.98), fzBase - lt * 0.06, lt * 0.76, lt * 0.70],
          [s * xFoot, Math.max(0.022, lt * 0.62), pz - lt * 0.06, pawW * 0.94, lt * 0.46],
          [s * xFoot, Math.max(0.018, lt * 0.48), pz + lt * 0.58, pawW, lt * 0.36]
        ] : [
          [s * bw * 0.22, yc + bh * 0.14, z - 0.02 * L, Math.min(lt * 1.16, bw * 0.46), lt * 1.55],
          hRow(bw * 0.66, yHip - bh * 0.02, z + 0.02 * L, Math.max(lt * 1.72, bw * 0.38), lt * 2.00),
          [s * xFoot, o.legH * 0.60, z - 0.08 * o.legH, lt * 1.18, lt * 1.26],
          [s * xFoot, o.legH * 0.28, z - 0.01 * o.legH, lt * 0.84, lt * 0.86],
          [s * xFoot, Math.max(0.036, lt * 0.98), fzBase - lt * 0.06, lt * 0.76, lt * 0.70],
          [s * xFoot, Math.max(0.022, lt * 0.62), pz - lt * 0.06, pawW * 0.94, lt * 0.46],
          [s * xFoot, Math.max(0.018, lt * 0.48), pz + lt * 0.58, pawW, lt * 0.36]
        ];
        rowsF(fam, pts, 14, 8, null, { footUp: true, round: [0.12, 0.12], colf: legCol });
        const carp = pts[3], fX = s * xFoot;
        /* Trilobed metacarpal/metatarsal pad + forelimb carpal stopper pad & medial dewclaw */
        elF('skin', fX, 0.013, pz - lt * 0.04, lt * 0.62, 0.013, lt * 0.72, 0x1d1513, { seg: 5 });
        for (const dl of [-1, 1]) elF('skin', fX + dl * lt * 0.42, 0.012, pz - lt * 0.26, lt * 0.36, 0.012, lt * 0.48, 0x1a1311, { seg: 4 });
        if (!hind) {
          elF('skin', carp[0], carp[1] - lt * 0.2, carp[2] - lt * 0.76, lt * 0.24, lt * 0.22, lt * 0.22, 0x1c1412, { seg: 4 });
          const dwx = fX - s * lt * 0.76, dwy = Math.max(0.045, lt * 1.25), dwz = fzBase - lt * 0.1;
          e(dwx + s * lt * 0.16, dwy + lt * 0.08, dwz, lt * 0.25, lt * 0.24, lt * 0.28, mix(c.a, c.b || c.a, 0.32), { seg: 4 });
          co([dwx, dwy, dwz + lt * 0.08], [dwx - s * lt * 0.08, dwy - lt * 0.34, dwz + lt * 0.30], lt * 0.11, 0.0025, fc, 'horn', 4);
        }
        const clawOut = isFel ? 0.52 : 0.72;
        for (let ti = 0; ti < 4; ti++) {
          const u = (ti - 1.5) / 1.5, tx = fX + u * lt * (isFel ? 0.74 : 0.66), tz = pz + lt * (1.02 - 0.22 * u * u);
          e(tx, lt * 0.39, tz, lt * 0.34, lt * 0.37, lt * 0.46, mix(c.a, c.b || c.a, 0.28), { seg: 4 });
          e(tx, lt * (isFel ? 0.46 : 0.40), tz + lt * 0.24, lt * 0.19, lt * (isFel ? 0.22 : 0.17), lt * 0.26, mix(c.a, c.b || c.a, 0.42), { seg: 4, rx: 0.22 });
          elF('skin', tx, 0.011, tz + lt * 0.04, lt * 0.25, 0.011, lt * 0.34, 0x1a1311, { seg: 4 });
          const cMid = [tx + u * lt * 0.05, lt * 0.26, tz + lt * (0.24 + clawOut * 0.48)];
          rowsF('horn', [[tx, lt * 0.34, tz + lt * 0.18, lt * 0.13, lt * 0.13], [cMid[0], cMid[1], cMid[2], lt * 0.085, lt * 0.085], [tx + u * lt * 0.09, 0.005, tz + lt * (0.28 + clawOut), 0.0025, 0.0025]], 4, 4, fc, { round: [0.04, 0.18] });
        }
      } else if (stance === 'plantigrade') {
        /* Plantigrade Quadruped (Bear / Beaver / Otter / Rabbit / Viscacha): ONE single continuous welded haunch -> knee -> calcaneal heel -> instep -> toe-arch loft! */
        const isHopper = sub === 'hopper', isWeb = o.key === 'giant-beaver' || o.key === 'giant-river-otter', isBear = o.key === 'shore-bear';
        const ankY = Math.max(0.028, lt * 0.82);
        const soleLen = lt * (hind && isHopper ? 3.4 : (hind ? 2.4 : 1.9));
        const anZ = hind ? (z - (isHopper ? 0.14 : 0.08) * o.legH) : z;
        const pts = hind ? [
          [s * bw * 0.22, yc + bh * 0.18, z - 0.03 * L, Math.min(lt * 1.25, bw * 0.48), lt * (isHopper ? 1.85 : 1.70)],
          hRow(bw * 0.70, yHip - bh * 0.02, z, Math.max(lt * (isHopper ? 2.10 : 1.88), bw * 0.42), lt * (isHopper ? 2.35 : 2.10)),
          [s * xFoot, o.legH * 0.54, z + 0.14 * o.legH, lt * 1.42, lt * 1.48],
          [s * xFoot, ankY * 1.28, anZ - lt * 0.08, lt * 0.96, lt * 0.88],
          [s * xFoot, ankY * 0.82, anZ + soleLen * 0.14, lt * 0.98, ankY * 0.56],
          [s * xFoot, ankY * 0.66, anZ + soleLen * 0.48, lt * 1.04, ankY * 0.48],
          [s * xFoot, ankY * 0.52, anZ + soleLen * 0.84, lt * 0.96, ankY * 0.38]
        ] : [
          [s * bw * 0.22, yc + bh * 0.14, z - 0.02 * L, Math.min(lt * 1.15, bw * 0.46), lt * 1.50],
          hRow(bw * 0.66, yHip - bh * 0.02, z + 0.01 * L, Math.max(lt * 1.72, bw * 0.38), lt * 1.88),
          [s * xFoot, o.legH * 0.50, z - 0.06 * o.legH, lt * 1.24, lt * 1.26],
          [s * xFoot, ankY * 1.28, anZ - lt * 0.06, lt * 0.90, lt * 0.84],
          [s * xFoot, ankY * 0.82, anZ + soleLen * 0.14, lt * 0.94, ankY * 0.54],
          [s * xFoot, ankY * 0.66, anZ + soleLen * 0.48, lt * 1.02, ankY * 0.48],
          [s * xFoot, ankY * 0.52, anZ + soleLen * 0.84, lt * 0.94, ankY * 0.38]
        ];
        rowsF(fam, pts, 14, 8, null, { footUp: true, round: [0.12, 0.12], colf: (t) => mix(c.a, c.d, 0.24 * t) });
        const an = [s * xFoot, ankY, anZ];
        /* Calcaneal heel pad + broad transverse palmar/plantar cushion (or fur-brushed sole on leporids) */
        const padFam = isHopper ? fam : 'skin', padCol = isHopper ? mix(c.b || c.a, c.d, 0.25) : 0x1c1412;
        elF(padFam, an[0], 0.011, an[2] + soleLen * 0.14, lt * 0.74, 0.011, soleLen * 0.28, padCol, { seg: 5 });
        elF(padFam, an[0], 0.012, an[2] + soleLen * 0.58, lt * (isWeb && hind ? 1.22 : 0.96), 0.012, soleLen * 0.32, padCol, { seg: 6 });
        if (isWeb && hind) elF('skin', an[0], 0.008, an[2] + soleLen * 0.92, lt * 1.32, 0.007, soleLen * 0.32, 0x221a16, { seg: 6 });
        const nDigits = isHopper && hind ? 4 : 5, cLen = lt * (isBear ? 1.08 : (isHopper ? 0.52 : 0.62));
        for (let ti = 0; ti < nDigits; ti++) {
          const u = (ti - (nDigits - 1) * 0.5) / ((nDigits - 1) * 0.5);
          const tx = an[0] + u * lt * (isWeb && hind ? 1.04 : 0.78), tz0 = an[2] + soleLen * 0.72, tz = an[2] + soleLen * (1.04 - 0.14 * u * u);
          rowsF(fam, [[an[0] + u * lt * 0.56, ankY * 0.44, tz0, lt * 0.28, ankY * 0.34], [tx, ankY * 0.34, tz, lt * 0.23, ankY * 0.28]], 3, 5, mix(c.a, c.d, 0.28), { round: [0.06, 0.10] });
          elF(padFam, tx, 0.009, tz, lt * 0.20, 0.009, lt * 0.24, padCol, { seg: 4 });
          const cM = [tx + u * lt * 0.06, ankY * 0.28, tz + cLen * 0.48], cR = lt * (isBear ? 0.17 : 0.135);
          rowsF('horn', [[tx, ankY * 0.32, tz - lt * 0.04, cR, cR], [cM[0], cM[1], cM[2], cR * 0.64, cR * 0.64], [tx + u * lt * 0.11, 0.004, tz + cLen, 0.0025, 0.0025]], 4, 4, fc, { round: [0.04, 0.18] });
        }
      } else if (stance === 'graviportal') {
        /* Graviportal / Subunguligrade Pillar Limb (Ceratopsian / Hadrosaur / Tortoise): continuous flared pillar shaft into sole cushion (zero ankle pinch!) */
        const padH = Math.max(0.028, lt * 0.65), colZ = z + (hind ? 0.02 : 0.01) * o.legH;
        const pts = hind ? [
          [s * bw * 0.22, yc + bh * 0.18, z - 0.03 * L, Math.min(lt * 1.25, bw * 0.48), lt * 1.65],
          hRow(bw * 0.70, yHip - bh * 0.02, z, Math.max(lt * 1.82, bw * 0.40), lt * 2.02),
          [s * xFoot, o.legH * 0.48, colZ, lt * 1.38, lt * 1.42],
          [s * xFoot, padH * 1.65, colZ, lt * 1.28, lt * 1.30],
          [s * xFoot, padH * 0.72, colZ, lt * 1.38, lt * 1.42]
        ] : [
          [s * bw * 0.22, yc + bh * 0.14, z - 0.02 * L, Math.min(lt * 1.18, bw * 0.46), lt * 1.50],
          hRow(bw * 0.68, yHip - bh * 0.02, z + 0.01 * L, Math.max(lt * 1.70, bw * 0.38), lt * 1.86),
          [s * xFoot, o.legH * 0.46, colZ, lt * 1.32, lt * 1.34],
          [s * xFoot, padH * 1.65, colZ, lt * 1.24, lt * 1.26],
          [s * xFoot, padH * 0.72, colZ, lt * 1.36, lt * 1.40]
        ];
        rowsF(fam, pts, 11, 10, null, { up: [0, 0, 1], round: [0.12, 0.0], colf: legCol });
        const f = pts[pts.length - 1], fZ = f[2] + lt * 0.04;
        elF('skin', f[0], padH * 0.48, fZ, lt * 1.44, padH * 0.48, lt * 1.50, mix(c.a, c.d, 0.34), { seg: 10 });
        elF('skin', f[0], padH * 0.16, fZ, lt * 1.47, padH * 0.16, lt * 1.53, mix(c.a, c.d, 0.58), { seg: 10 });
        const nNails = hind ? 3 : 4;
        for (let ni = 0; ni < nNails; ni++) {
          const ang = ((ni / (nNails - 1)) - 0.5) * 1.38;
          const nx = f[0] + Math.sin(ang) * lt * 1.24, nz = fZ + Math.cos(ang) * lt * 1.34;
          elF('skin', nx * 0.92 + f[0] * 0.08, padH * 0.52, nz * 0.92 + fZ * 0.08, lt * 0.36, padH * 0.22, lt * 0.30, mix(c.a, c.d, 0.46), { seg: 5, ry: ang });
          elF('hoof', nx, padH * 0.30, nz, lt * 0.34, padH * 0.30, lt * 0.32, fc, { seg: 6, ry: ang, rx: 0.16 });
        }
      } else if (stance === 'tylopod') {
        /* Tylopod Camelid Limb: continuous welded haunch -> stifle/hock/carpus -> cannon -> fetlock swell -> flared pastern into bilobed slipper pad (zero end-cap pinch!) */
        const fetY = Math.max(0.052, o.legH * 0.11);
        const pts = hind ? [
          [s * bw * 0.22, yc + bh * 0.18, z - 0.03 * L, Math.min(lt * 1.25, bw * 0.48), lt * 1.75],
          hRow(bw * 0.72, yHip - bh * 0.02, z - 0.01 * L, Math.max(lt * 1.94, bw * 0.42), lt * 2.24),
          [s * xFoot, o.legH * 0.62, z + 0.14 * o.legH, lt * 1.30, lt * 1.42],
          [s * xFoot, o.legH * 0.40, z - 0.10 * o.legH, lt * 0.86, lt * 0.98],
          [s * xFoot, fetY, z - 0.01 * o.legH, lt * 0.74, lt * 0.76],
          [s * xFoot, Math.max(0.032, lt * 0.42), z + 0.03 * o.legH + lt * 0.12, lt * 0.86, lt * 0.72]
        ] : [
          [s * bw * 0.22, yc + bh * 0.14, z - 0.02 * L, Math.min(lt * 1.18, bw * 0.46), lt * 1.60],
          hRow(bw * 0.68, yHip - bh * 0.02, z + 0.02 * L, Math.max(lt * 1.78, bw * 0.38), lt * 2.00),
          [s * xFoot, o.legH * 0.64, z - 0.04 * o.legH, lt * 1.18, lt * 1.26],
          [s * xFoot, o.legH * 0.38, z + 0.015 * o.legH, lt * 0.82, lt * 0.86],
          [s * xFoot, fetY, z + 0.015 * o.legH, lt * 0.72, lt * 0.74],
          [s * xFoot, Math.max(0.032, lt * 0.42), z + 0.05 * o.legH + lt * 0.12, lt * 0.84, lt * 0.72]
        ];
        rowsF(fam, pts, 14, 8, null, { up: [0, 0, 1], round: [0.12, 0.02], colf: legCol });
        const f = [s * xFoot, 0.024, (hind ? (z + 0.04 * o.legH) : (z + 0.06 * o.legH))], padC = mix(fc, 0x3a2e24, 0.38), soleC = mix(fc, 0x18120e, 0.65);
        elF('skin', f[0], 0.022, f[2] - lt * 0.08, lt * 0.84, 0.022, lt * 0.68, padC, { seg: 7 });
        for (const d of [-1, 1]) {
          elF('skin', f[0] + d * lt * 0.52, 0.020, f[2] + lt * 0.48, lt * 0.50, 0.020, lt * 0.98, padC, { seg: 8, ry: d * 0.08 });
          elF('skin', f[0] + d * lt * 0.52, 0.007, f[2] + lt * 0.48, lt * 0.44, 0.007, lt * 0.92, soleC, { seg: 7, ry: d * 0.08 });
          elF('skin', f[0] + d * lt * 0.50, 0.024, f[2] + lt * 1.12, lt * 0.30, 0.016, lt * 0.24, mix(c.a, c.d, 0.45), { seg: 5 });
          co([f[0] + d * lt * 0.50, 0.026, f[2] + lt * 1.12], [f[0] + d * lt * 0.46, 0.006, f[2] + lt * 1.58], lt * 0.27, 0.006, fc, 'hoof', 6);
        }
      } else {
        /* Unguligrade Quadruped (Equid / Artiodactyl, e.g. lowland-aurochs, kiang, deer): continuous welded haunch -> hock/carpus -> cannon -> fetlock -> flared pastern flush into coronet! */
        const hHoof = Math.max(0.036, lt * 1.05), fetY = Math.max(hHoof * 1.55, o.legH * 0.14);
        const corW = sub === 'equid' ? lt * 0.67 : lt * 0.74, corZ = sub === 'equid' ? lt * 0.68 : lt * 0.66;
        const pts = hind ? [
          [s * bw * 0.24, yc + bh * 0.18, z - 0.03 * L, Math.min(lt * 1.30, bw * 0.50), lt * 1.85],
          hRow(bw * 0.72, yHip - bh * 0.02, z - 0.01 * L, Math.max(lt * 1.98, bw * 0.42), lt * 2.38),
          [s * xFoot, o.legH * 0.62, z + 0.12 * o.legH, lt * 1.32, lt * 1.48],
          [s * xFoot, o.legH * 0.41, z - 0.11 * o.legH, lt * 0.84, lt * 1.00],
          [s * xFoot, fetY, z - 0.04 * o.legH, lt * 0.72, lt * 0.76],
          [s * xFoot, hHoof * 0.88, z + 0.02 * o.legH + lt * 0.08, corW, corZ]
        ] : [
          [s * bw * 0.24, yc + bh * 0.14, z - 0.02 * L, Math.min(lt * 1.22, bw * 0.48), lt * 1.70],
          hRow(bw * 0.68, yHip - bh * 0.02, z + 0.02 * L, Math.max(lt * 1.80, bw * 0.38), lt * 2.10),
          [s * xFoot, o.legH * 0.64, z - 0.04 * o.legH, lt * 1.20, lt * 1.30],
          [s * xFoot, o.legH * 0.40, z + 0.02 * o.legH, lt * 0.80, lt * 0.84],
          [s * xFoot, fetY, z + 0.005 * o.legH, lt * 0.70, lt * 0.74],
          [s * xFoot, hHoof * 0.88, z + 0.05 * o.legH + lt * 0.08, corW, corZ]
        ];
        rowsF(fam, pts, 14, 9, null, { up: [0, 0, 1], round: [0.12, 0.0], colf: legCol });
        const fet = pts[pts.length - 2], f = [s * xFoot, hHoof * 0.86, hind ? (z + 0.02 * o.legH) : (z + 0.05 * o.legH)], corC = mix(c.a, fc, 0.62), bulbC = mix(fc, 0x14100d, 0.42);
        if (sub === 'equid') {
          co([f[0], hHoof * 0.94, f[2] + lt * 0.08], [f[0], 0.002, f[2] + lt * 0.36], lt * 0.67, lt * 0.86, fc, 'hoof', 10);
          elF('hoof', f[0], hHoof * 0.12, f[2] + lt * 0.36, lt * 0.87, hHoof * 0.10, lt * 0.86, bulbC, { seg: 9 });
          for (const d of [-1, 1]) elF('skin', f[0] + d * lt * 0.26, hHoof * 0.32, f[2] - lt * 0.34, lt * 0.28, hHoof * 0.26, lt * 0.30, bulbC, { seg: 6 });
          elF('skin', f[0], hHoof * 0.90, f[2] + lt * 0.08, lt * 0.675, hHoof * 0.10, lt * 0.685, corC, { seg: 8 });
          elF('skin', fet[0], fet[1] - lt * 0.06, fet[2] - lt * 0.46, lt * 0.20, lt * 0.22, lt * 0.22, bulbC, { seg: 5 });
        } else {
          for (const d of [-1, 1]) {
            co([f[0] + d * lt * 0.34, hHoof * 0.96, f[2] + lt * 0.06], [f[0] + d * lt * 0.42, 0.002, f[2] + lt * 0.40], lt * 0.35, lt * 0.44, fc, 'hoof', 7);
            elF('skin', f[0] + d * lt * 0.36, hHoof * 0.28, f[2] - lt * 0.16, lt * 0.24, hHoof * 0.24, lt * 0.26, bulbC, { seg: 5 });
            elF('skin', f[0] + d * lt * 0.34, hHoof * 0.96, f[2] + lt * 0.06, lt * 0.37, hHoof * 0.18, lt * 0.38, corC, { seg: 6 });
            const dwMid = [fet[0] + d * lt * 0.34, fet[1] - lt * 0.14, fet[2] - lt * 0.44];
            co([fet[0] + d * lt * 0.24, fet[1] + lt * 0.04, fet[2] - lt * 0.18], dwMid, lt * 0.20, lt * 0.16, corC, 'skin', 5);
            co(dwMid, [fet[0] + d * lt * 0.38, Math.max(0.008, fet[1] - lt * 0.54), fet[2] - lt * 0.64], lt * 0.16, 0.004, fc, 'hoof', 5);
          }
        }
      }
    });
  }

  /* 6. Biped Forelimbs: folded 'feather' wings on ground birds, or socketed clawed raptorial forearms on theropods */
  if (isBird) {
    for (const s of [-1, 1]) rowsF('feather', [
      [s * bw * 0.74, yc + bh * 0.24, L * 0.24, bw * 0.22, bh * 0.42],
      [s * bw * 0.94, yc + bh * 0.05, -L * 0.04, bw * 0.18, bh * 0.46],
      [s * bw * 0.72, yc + bh * 0.02, -L * 0.38, bw * 0.08, bh * 0.22]
    ], 7, 7, mix(c.a, c.d, 0.22), { round: [0.12, 0.22] });
  } else if (isTheropod) {
    for (const s of [-1, 1]) {
      const wr = [s * bw * 0.76, yc - bh * 0.58, L * 0.42];
      rowsF(fam, [
        [s * bw * 0.52, yc + bh * 0.16, L * 0.34, lt * 0.95, lt * 1.05],
        [s * bw * 0.82, yc - bh * 0.34, L * 0.24, lt * 0.65, lt * 0.68],
        [wr[0], wr[1], wr[2], lt * 0.46, lt * 0.46]
      ], 6, 7, mix(c.a, c.d, 0.18), { round: [0.1, 0.12] });
      for (let d = -1; d <= 1; d++) co(wr, [wr[0] + d * lt * 0.22, wr[1] - lt * 0.75, wr[2] + lt * 0.85], lt * 0.20, 0.003, fc, 'horn', 4);
    }
  }
  A.anchor('lead', [0, hb[1] * S, (hb[2] + hd.len) * S]); A.anchor('headRoot', [0, nb[1] * S, nb[2] * S]); A.anchor('tailRoot', [0, yc * S, -L * 0.46 * S]);
}
function lerpW(a, b, t) { return a + (b - a) * t; }
/* a fish at the waterline: o L length, hh body half-height, hw half-width, c {a b m d}, fins, a forked or lunate tail; the tail turns */
function faWdFish(A, o) {
  const S = A.S, c = o.c, mix = faWdM, L = o.L, hh = o.hh, hw = o.hw || hh * 0.55, R = rows => rows.map(r => r.map(x => x * S));
  const prof = t => hh * Math.pow(Math.sin(Math.PI * Math.min(0.999, 0.12 + 0.82 * t)), 0.7) * (t > 0.75 ? 1 - (t - 0.75) * 1.5 : 1);
  const rows = []; for (let i = 0; i <= 6; i++) { const t = i / 6; rows.push([0, 0, (-L * 0.5 + L * t), prof(t) * hw / hh, prof(t)]); }
  faHjRows(A, 'sleek', R(rows), 14, 14, null, { round: [0.05, 0.1], colf: (t, a) => { const up = Math.cos(a), p = o.pat ? o.pat(t, a) : null; return p || mix(c.a, c.b, faHjSm(0.2, -0.5, up)); } });
  A.part('head', [0, 0, L * 0.38 * S], () => {
    if (o.snout) A.cone('sleek', [0, 0, L * 0.48 * S], [0, 0, (L * 0.48 + o.snout) * S], hw * 0.45 * S, 0.012 * S, o.snoutC || c.d, 8);       /* a bill, a rostrum, a sturgeon's snout */
    if (o.barbels) for (const s of [-1, 1]) for (let k = 0; k < o.barbels; k++) A.cone('sleek', [s * hw * 0.5 * S, -hh * 0.15 * S, L * 0.47 * S], [s * (hw * 1.3 + 0.1 * k) * S, (-hh * 0.4 - 0.05 * k) * S, (L * 0.52 + 0.08 * k) * S], 0.01 * S, 0.003 * S, c.d, 4);
    if (o.jaw) A.ellip('sleek', 0, -hh * 0.25 * S, L * 0.44 * S, hw * 0.7 * S, hh * 0.25 * S, L * 0.07 * S, mix(c.a, c.d, 0.4), { seg: 10 });
    if (o.scutes) for (let k = 0; k < 8; k++) A.cone('horn', [0, hh * 0.9 * S, (L * 0.3 - k * L * 0.07) * S], [0, (hh * 1.15) * S, (L * 0.27 - k * L * 0.07) * S], 0.02 * S, 0.004 * S, c.m || c.d, 4);
    A.ellip('eye', 0.3 * hw * S * 1.0, hh * 0.35 * S, L * 0.4 * S, 0.02 * L * S, 0.02 * L * S, 0.02 * L * S, 0x0a0806, { seg: 6 }); A.ellip('eye', -0.3 * hw * S, hh * 0.35 * S, L * 0.4 * S, 0.02 * L * S, 0.02 * L * S, 0.02 * L * S, 0x0a0806, { seg: 6 });
    A.ellip('sleek', 0, -hh * 0.2 * S, L * 0.46 * S, hw * 0.5 * S, hh * 0.25 * S, L * 0.05 * S, c.d, { seg: 8 }); });
  if (o.fluke) A.part('tail', [0, 0, -L * 0.36 * S], () => faHjPlate(A, 'sleek', (u, w) => { const a = 2 * u - 1; return [a * hh * (0.4 + 1.8 * w) * S, 0, (-L * 0.36 - L * 0.1 * w - 0.3 * L * 0.12 * Math.abs(a) * w) * S]; }, (u, w) => [0.04 * S, 0.04 * S], 8, 4, (u, w) => mix(c.a, c.d, w)));   /* a whale's flukes lie flat */
  else A.part('tail', [0, 0, -L * 0.36 * S], () => faHjPlate(A, 'membrane', (u, w) => { const a = 2 * u - 1, fork = o.fork == null ? 0.4 : o.fork; return [0, a * hh * (0.3 + 1.5 * w) * S * (o.tailH == null ? 1 : o.tailH), (-L * 0.36 - L * 0.16 * w - fork * L * 0.12 * Math.abs(a) * w) * S]; }, () => [0.004 * S, 0.004 * S], 8, 4, (u, w) => mix(c.m || c.a, c.d, w)));
  for (const s of [-1, 1]) faHjPlate(A, 'membrane', (u, w) => [s * (hw * 0.9 + L * 0.12 * u) * S, (-hh * 0.3 - L * 0.05 * u) * S, (L * 0.2 - L * 0.12 * w - L * 0.1 * u) * S], () => [0.004 * S, 0.004 * S], 6, 3, () => mix(c.m || c.a, c.b, 0.4));
  faHjPlate(A, 'membrane', (u, w) => [0, (hh * 0.85 + o.fin * hh * Math.sin(Math.PI * u) * w) * S, (L * 0.12 - L * 0.28 * u) * S], () => [0.004 * S, 0.004 * S], 8, 3, (u, w) => mix(c.d, c.m || c.a, w));
  A.anchor('lead', [0, 0, L * 0.5 * S]); A.anchor('headRoot', [0, 0, L * 0.38 * S]); A.anchor('tailRoot', [0, 0, -L * 0.36 * S]);
}
/* a chain of segments with a head: an eel, a slug, a snake. o L length, rmax, kind eel|slug, c {a b m d}, stalks (eyes on stalks), fin */
function faWdSerpent(A, o) {
  const S = A.S, c = o.c, mix = faWdM, N = o.N == null ? 12 : o.N, Z0 = -o.L * 0.55, Z1 = o.L * 0.45, L = (Z1 - Z0) / N, rm = o.rmax, y0 = o.y0 == null ? rm : o.y0;
  const r = z => { const t = (z - Z0) / (Z1 - Z0); return Math.max(0.012, rm * Math.pow(Math.sin(Math.PI * Math.min(1, 0.05 + t * 0.95)), o.kind === 'slug' ? 0.4 : 0.5) * (t > 0.88 ? 1 - (t - 0.88) * 1.6 : 1)); };
  for (let k = 0; k < N; k++) {
    const z0 = Z0 + k * L, z1 = z0 + L, zm = (z0 + z1) / 2;
    A.part('seg' + k, [0, y0 * S, zm * S], () => faHjRows(A, o.fam || 'scale', [z0, zm, z1].map(z => [0, y0 * S, z * S, r(z) * S * (o.wide == null ? 1 : o.wide), r(z) * S * (o.kind === 'slug' ? 0.75 : 0.9)]), 4, 14, null,
      { round: [k === 0 ? 0.6 : 0, 0], colf: (t, a, q) => { const z = q[2] / S, p = o.pat ? o.pat(z, a, k) : null; return p || (Math.cos(a) < -0.5 ? c.b : mix(c.a, c.d, 0.15 * faNoise(z * 8, a, 3))); } }));
    if (o.fin && k > 0 && k < N - 1) A.part('seg' + k, [0, y0 * S, zm * S], () => A.cone('membrane', [0, (y0 + r(zm) * 0.8) * S, z0 * S], [0, (y0 + r(zm) * 0.8 + o.fin) * S, zm * S], 0.006 * S, 0.002 * S, c.m || c.d, 4));
  }
  const hz = Z1;
  A.part('head', [0, y0 * S, (hz - 0.04) * S], () => {
    if (o.kind === 'slug') { A.ellip('skin', 0, y0 * S, (hz + 0.04) * S, rm * 0.7 * S * (o.wide == null ? 1 : o.wide), rm * 0.6 * S, 0.1 * S, c.a, { seg: 10 });
      for (const s of [-1, 1]) { A.cone('skin', [s * rm * 0.3 * S, (y0 + rm * 0.4) * S, (hz + 0.05) * S], [s * rm * 0.45 * S, (y0 + rm * 1.3) * S, (hz + 0.12) * S], 0.012 * S, 0.006 * S, c.a, 5); A.ellip('eye', s * rm * 0.45 * S, (y0 + rm * 1.35) * S, (hz + 0.12) * S, 0.02 * S, 0.02 * S, 0.02 * S, o.eyeC == null ? 0xe8e8a0 : o.eyeC, { seg: 6 }); } }
    else { faHjRows(A, 'scale', [[0, y0, hz - 0.04, rm * 0.7, rm * 0.65], [0, y0, hz + 0.05, rm * 0.75, rm * 0.65], [0, y0 - 0.005, hz + 0.16, rm * 0.5, rm * 0.4], [0, y0 - 0.01, hz + 0.24, rm * 0.3, rm * 0.25]].map(q => q.map(x => x * S)), 8, 12, c.a, { round: [0, 0.2] });
      for (const s of [-1, 1]) A.ellip('eye', s * rm * 0.6 * S, (y0 + rm * 0.25) * S, (hz + 0.1) * S, 0.012 * S, 0.014 * S, 0.014 * S, o.eyeC == null ? 0xe8b81a : o.eyeC, { seg: 6 }); }
  });
  A.ellip('skin', 0, 0.004 * S, 0, 0.002 * S, 0.002 * S, 0.002 * S, c.a, { seg: 4 });
  A.anchor('lead', [0, y0 * S, (hz + 0.2) * S]); A.anchor('headRoot', [0, y0 * S, (hz - 0.04) * S]); A.anchor('tailRoot', [0, y0 * S, Z0 * S]);
}

/* the climates of the biomes of this wave */
const FA_WD_NWL = { biomes: ['nwlowlands'], koppen: ['Cfb', 'Cfa'], aridity: ['subhumid', 'humid'], climate: ['temperate'] };
const FA_WD_SWL = { biomes: ['swlowlands'], koppen: ['Af', 'Am'], aridity: ['humid'], climate: ['tropic'] };
const FA_WD_XAN = { biomes: ['xanadu'], koppen: ['ET', 'Dfc', 'BSk'], aridity: ['semiarid', 'arid'], climate: ['cold'] };
const FA_WD_RIFT = { biomes: ['rift'], koppen: ['X'], aridity: ['arid', 'semiarid'], climate: ['temperate'] };
const FA_WD_EBAD = { biomes: ['ebadlands'], koppen: ['BSk', 'BWk'], aridity: ['arid', 'semiarid'], climate: ['temperate', 'cold'] };
const FA_WD_THR = { biomes: ['throne'], koppen: ['Aw', 'BSh', 'Csa', 'H'], aridity: ['subhumid', 'semiarid'], climate: ['tropic', 'temperate'] };
const FA_WD_BIRD = (A, o) => faHiBird(A, Object.assign({}, o, o.c));
const FA_WD_FLAP = { freq: 2.4, amp: 0.4, glide: 0.15, fold: 0.05, sweep: 1.3, foldScale: 0.6, roll: 0.75, tuck: 0.9 };
const FA_WD_NOISE = (a, b, s) => (z, ang, q) => faNoise(q[0] * s, q[1] * s, q[2] * s) > 0.62 ? b : null;

/* ---------------------------------------------------------------- the north-west lowlands */
faWdAnimal(Object.assign({}, FA_WD_NWL, { key: 'lowland-aurochs', name: 'Lowland aurochs', kind: faWdQuad, dim: [0.84, 4.00, 2.32], mass: 900, meat: 450, hide: 5, hideNote: 'thick, dark: coats and tent skins',
  extra: { horn: { amount: 5.5, note: 'great forward-curved horns: drinking horns, bow bellies and lantern panes' } },
  note: 'the wild ox of the north-west lowlands, ancestor of the herds: a tall black bull with forward-curved horns, a pale saddle stripe, and a hump of shoulder', herd: 'herds of twenty, a bull to six cows', life: [4, 25, 1, 280], speed: { walk: 1.2, run: 11 }, aggr: 0.3, flee: 12, temperament: 'defensive', grazePitch: 0.9,
  tags: { temperament: 'defensive' },
  spec: { L: 2.2, bh: 0.42, bw: 0.34, legH: 0.9, hump: 0.12, nk: { len: 0.35, rise: 0.12 }, hd: { len: 0.55, hh: 0.2, hw: 0.17, sn: 0.55, drop: 0.12 }, tl: { kind: 'whip', len: 0.8, w: 0.025 }, ear: { kind: 'round', s: 1.1 }, hn: { kind: 'curve', s: 1.7 }, lt: 0.075, pat: (z, a) => (Math.abs(Math.cos(a)) < 0.2 ? null : (Math.cos(a) > 0.5 && z > -0.5 && z < 0.5 ? 0xb8a888 : null)) },
  variants: [['bull, black with a pale saddle stripe', { a: 0x2a2018, b: 0x4a3a2a, d: 0x1a140e, h: 0xe0d8b8, f: 0x1c1814 }], ['cow, dark brown', { a: 0x4a3222, b: 0x6a5238, d: 0x2a1c12, h: 0xd8d0b0, f: 0x1c1814 }], ['red', { a: 0x8a3a1c, b: 0xb87850, d: 0x4a2010, h: 0xe0d8b8, f: 0x1c1814 }]] }));
faWdAnimal(Object.assign({}, FA_WD_NWL, { key: 'swift-pronghorn', name: 'Swift pronghorn', kind: faWdQuad, dim: [0.32, 1.91, 1.86], mass: 55, meat: 28, hide: 0.8,
  note: 'a slender, forking-horned antelope of the open lowland; it outruns everything on the plain, flashing a white rump patch as it flees', herd: 'bands of a dozen, a buck with his does', life: [2, 11, 1, 250], speed: { walk: 1.5, run: 20 }, flee: 25,
  spec: { L: 1.2, bh: 0.2, bw: 0.15, legH: 0.8, nk: { len: 0.3, rise: 0.3 }, hd: { len: 0.3, hh: 0.09, hw: 0.07, sn: 0.5, drop: 0.06 }, tl: { kind: 'stub', len: 0.1, w: 0.03 }, ear: { kind: 'point', s: 1 }, hn: { kind: 'fork', s: 1 }, lt: 0.03, eyeC: 0x2a1c10,
    pat: (z, a) => (z < -0.35 && Math.cos(a) > -0.2 ? 0xf0ead8 : (Math.cos(a) < -0.3 ? 0xf0ead8 : null)) },
  variants: [['tawny', { a: 0xb08850, b: 0xf0ead8, d: 0x6a4a28, h: 0x2a2018, f: 0x2a2018 }], ['russet', { a: 0x9a5a30, b: 0xf0ead8, d: 0x5a3018, h: 0x2a2018, f: 0x2a2018 }], ['pale', { a: 0xc8a878, b: 0xf6f0e0, d: 0x8a6a40, h: 0x2a2018, f: 0x2a2018 }]] }));
faWdAnimal(Object.assign({}, FA_WD_NWL, { key: 'red-dire-fox', name: 'Red dire-fox', kind: faWdQuad, dim: [0.32, 2.34, 1.21], mass: 40, meat: 14, hide: 0.5, tags: { diet: 'carnivore', feeding: 'predator', temperament: 'wary', activity: 'crepuscular' }, sch: 'hunt',
  note: 'a fox grown to the size of a wolf, the lowlands\' pack hunter of the pronghorn and the calf; it hunts in family parties at dusk and digs great dens', herd: 'a pair and their young', life: [2, 12, 5, 55], speed: { walk: 1.0, run: 13 }, aggr: 0.5, flee: 10, grazePitch: 0.3,
  spec: { L: 1.1, bh: 0.2, bw: 0.14, legH: 0.55, nk: { len: 0.2, rise: 0.1 }, hd: { len: 0.32, hh: 0.09, hw: 0.08, sn: 0.4, drop: 0.04 }, tl: { kind: 'brush', len: 0.7, w: 0.1 }, ear: { kind: 'point', s: 1.4 }, lt: 0.035, foot: 'paw', eyeC: 0xe8c040, pat: (z, a) => (Math.cos(a) < -0.3 ? 0xf0e4d0 : null) },
  variants: [['rust red', { a: 0xb8501e, b: 0xf0e4d0, d: 0x2a1c14, f: 0x2a1c14 }], ['grey', { a: 0x8a8a84, b: 0xe8e4dc, d: 0x2a2a28, f: 0x2a2a28 }], ['dark red', { a: 0x8a3818, b: 0xd8c8b0, d: 0x1a1210, f: 0x1a1210 }]] }));
faWdAnimal(Object.assign({}, FA_WD_NWL, { key: 'marsh-harrier', name: 'Marsh harrier', kind: FA_WD_BIRD, legs: 2, dim: [1.50, 1.00, 0.50], mass: 0.9, meat: 0.3, eggs: 4, sch: 'fly', tags: { diet: 'carnivore', feeding: 'predator', temperament: 'wary', habitat: ['canopy', 'ground', 'marsh'], locomotion: ['flies'], riparian: 'both' },
  note: 'a long-winged hawk that quarters the lowland reedbeds low and slow, taking voles, frogs and nestlings', herd: 'alone, or a pair', life: [2, 14, 4, 32], speed: { walk: 0.4, run: 1, fly: 13 }, gait: { type: 'flyer', freq: 2.2, stride: 0.1 }, data: { wings: 1, flap: FA_WD_FLAP },
  spec: { k: 0.85, bw: 0.9, tailL: 0.42, tailW: 0.05, beakL: 0.08, hook: 0.05, beakW: 0.03, span: 0.75, chord: 1.0 },
  variants: [['female, brown', { body: 0x5a4430, belly: 0xc8a878, head: 0xd8c8a0, wing: 0x4a3a2a, tip: 0x2a2018, tail: 0x6a5a48, beak: 0x2a2a2a, leg: 0xd8c040 }], ['male, grey and brown', { body: 0x6a4a30, belly: 0xe0d8c8, head: 0xb8b8b0, wing: 0x8a8a88, tip: 0x1a1a1a, tail: 0x9a9a98, beak: 0x2a2a2a, leg: 0xd8c040 }]] }));
faWdAnimal(Object.assign({}, FA_WD_NWL, { key: 'giant-beaver', name: 'Giant beaver', kind: faWdQuad, dim: [0.59, 2.09, 0.88], mass: 90, meat: 40, hide: 1.2, hideNote: 'dense fur: hats and collars', tags: { riparian: 'riparian', habitat: ['water', 'shallows', 'marsh'], locomotion: ['swims', 'walks'], feeding: 'browser', temperament: 'defensive' },
  note: 'a beaver as big as a pig, which dams the lowland streams into chains of ponds and fells trees as thick as a man; its flat tail slaps the water as an alarm', herd: 'a lodge of a pair and their young', life: [3, 18, 3, 105], speed: { walk: 0.6, run: 3 }, sch: 'swim', swim: { freq: 0.8, amp: 0.2, axis: 'x' }, data: { swim: { freq: 0.8, amp: 0.2, axis: 'x' } }, grazePitch: 0.4,
  spec: { L: 1.1, bh: 0.3, bw: 0.26, legH: 0.15, nk: { len: 0.12, rise: 0.0 }, hd: { len: 0.32, hh: 0.13, hw: 0.11, sn: 0.7, drop: 0.04 }, tl: { kind: 'flat', len: 0.5, w: 0.13 }, ear: { kind: 'round', s: 0.6 }, lt: 0.06, foot: 'paw', eyeC: 0x1a1008 },
  variants: [['brown', { a: 0x6a4a2a, b: 0x8a6a42, d: 0x2a1c10, f: 0x2a1c10 }], ['dark', { a: 0x3a2a1c, b: 0x5a4430, d: 0x1a120a, f: 0x1a120a }], ['tawny', { a: 0x9a7a4a, b: 0xb89a68, d: 0x4a3a20, f: 0x3a2c18 }]] }));

/* ---------------------------------------------------------------- the south-west lowlands (Dalab) */
faWdAnimal(Object.assign({}, FA_WD_SWL, { key: 'duckbill-browser', name: 'Duckbill browser', kind: faWdQuad, dim: [0.79, 5.59, 2.71], mass: 1800, meat: 700, hide: 8, hideNote: 'pebbled, tough: the Dalab saddlers\' second choice', tags: { feeding: 'browser', habitat: ['ground', 'marsh'], temperament: 'wary' },
  note: 'a big crested, flat-billed saurian of the Dalab marshes and river forest, browsing ferns and leaves; it calls with the crest like a horn', herd: 'herds of thirty on the river flats', life: [6, 40, 20, 80], speed: { walk: 1.4, run: 8 }, flee: 15, gait: { type: 'quadruped', freq: 1.0, stride: 0.6 },
  spec: { fam: 'scale', L: 2.6, bh: 0.5, bw: 0.34, legH: 1.0, nk: { len: 0.55, rise: 0.5 }, hd: { len: 0.55, hh: 0.14, hw: 0.11, sn: 0.8, drop: 0.08 }, bill: true, crest: 0.25, tl: { kind: 'long', len: 1.7, w: 0.22 }, ear: { kind: 'none' }, lt: 0.09, eyeC: 0xe8b81a,
    pat: (z, a) => (Math.sin(z * 14) > 0.7 && Math.cos(a) > 0 ? 0x9a8a38 : null) },
  variants: [['green, banded', { a: 0x5a7a3a, b: 0x9ab070, m: 0xc8a030, d: 0x3a4a22, h: 0xe0d0a0, f: 0x2a2a1a }], ['olive', { a: 0x6a6a38, b: 0xa8a868, m: 0xb86a28, d: 0x3a3a1c, h: 0xe0d0a0, f: 0x2a2a1a }], ['blue-grey', { a: 0x5a6a7a, b: 0xa0aab0, m: 0xd8d0b0, d: 0x2a3440, h: 0xe0d8c0, f: 0x2a2a28 }]] }));
faWdAnimal(Object.assign({}, FA_WD_SWL, { key: 'tricorn', name: 'Tricorn', kind: faWdQuad, dim: [1.61, 4.50, 2.41], mass: 3000, meat: 900, hide: 12, hideNote: 'plates and frill: shields', tags: { temperament: 'aggressive', feeding: 'grazer' },
  note: 'a three-horned, frilled saurian of the Dalab flats, grazing the rank ferns; a bull will charge a cart', herd: 'herds of a dozen with a bull', life: [8, 50, 15, 90], speed: { walk: 1.0, run: 7 }, aggr: 0.6, flee: 6, grazePitch: 0.8,
  spec: { fam: 'scale', L: 2.6, bh: 0.55, bw: 0.45, legH: 0.7, nk: { len: 0.2, rise: 0.04 }, hd: { len: 0.65, hh: 0.2, hw: 0.17, sn: 0.55, drop: 0.12 }, hn: { kind: 'three', s: 1.5 }, frill: 2.0, tl: { kind: 'stub', len: 0.7, w: 0.18 }, ear: { kind: 'none' }, lt: 0.12, eyeC: 0xe87a1a, pat: (z, a) => (Math.cos(a) > 0.6 && z < 0.2 ? 0x8a7a58 : null) },
  variants: [['grey-brown', { a: 0x7a6a50, b: 0xa89878, m: 0xb86a38, d: 0x4a3c28, h: 0xe0d0a8, f: 0x2a2018 }], ['slate', { a: 0x5a626a, b: 0x8a9298, m: 0xc84a2a, d: 0x2a3036, h: 0xe0d8c0, f: 0x2a2a28 }], ['sand', { a: 0xa8905a, b: 0xd0c090, m: 0x8a3a1c, d: 0x6a5430, h: 0xe8e0c0, f: 0x3a2c18 }]] }));
faWdAnimal(Object.assign({}, FA_WD_SWL, { key: 'ridge-raptor', name: 'Ridge raptor', kind: faWdQuad, legs: 2, dim: [0.44, 4.05, 1.95], mass: 160, meat: 60, hide: 1.5, tags: { diet: 'carnivore', feeding: 'predator', temperament: 'aggressive', locomotion: ['walks', 'runs', 'leaps'] }, sch: 'hunt',
  note: 'a two-legged hunter of the Dalab forest edge, running down the duckbills\' young; it hunts in packs and clears a fence', herd: 'a pack of five or six', life: [3, 20, 8, 70], speed: { walk: 1.6, run: 14 }, aggr: 0.8, flee: 3, grazePitch: 0.2, gait: { type: 'biped', freq: 1.8, stride: 0.7 },
  spec: { fam: 'scale', biped: true, L: 1.6, bh: 0.26, bw: 0.17, legH: 0.9, nk: { len: 0.4, rise: 0.4 }, hd: { len: 0.5, hh: 0.13, hw: 0.1, sn: 0.55, drop: 0.04 }, crest: 0.08, tl: { kind: 'long', len: 1.5, w: 0.13 }, ear: { kind: 'none' }, lt: 0.06, foot: 'claw', eyeC: 0xe8c81a, pat: (z, a) => (Math.sin(z * 18) > 0.4 && Math.cos(a) > 0.1 ? 0x2a1a10 : null) },
  variants: [['rust, striped', { a: 0x8a4a2a, b: 0xd8c8a0, m: 0xc86a20, d: 0x2a1a10, f: 0x1c1410 }], ['green, striped', { a: 0x4a6a3a, b: 0xc8d0a0, m: 0xc8a030, d: 0x1a2a14, f: 0x1c1410 }], ['grey', { a: 0x6a6a68, b: 0xc8c8c0, m: 0xa83a2a, d: 0x2a2a28, f: 0x1c1410 }]] }));
faWdAnimal(Object.assign({}, FA_WD_SWL, { key: 'sail-wing', name: 'Sail-wing pterosaur', kind: FA_WD_BIRD, legs: 2, dim: [3.40, 2.20, 1.25], mass: 14, meat: 5, eggs: 2, sch: 'fly', tags: { diet: 'carnivore', feeding: 'predator', habitat: ['sky', 'rock', 'canopy'], locomotion: ['flies', 'glides'], temperament: 'wary' },
  note: 'a leather-winged glider of the Dalab coast and river gorges, fishing from the air; a great crest steers it, and a flock roosts on the cliffs', herd: 'colonies on the sea cliffs', life: [3, 25, 2, 40], speed: { walk: 0.4, run: 1, fly: 14 }, gait: { type: 'flyer', freq: 1.4, stride: 0.1 }, data: { wings: 1, flap: Object.assign({}, FA_WD_FLAP, { freq: 1.4, glide: 0.4 }) },
  spec: { k: 1.65, bw: 0.7, bodyFam: 'skin', wingFam: 'membrane', crest: 0.4, tailL: 0.1, tailW: 0.02, beakL: 0.38, hook: 0.03, beakW: 0.03, span: 0.95, chord: 0.8 },
  variants: [['grey, orange crest', { body: 0x7a7468, belly: 0xc8c0a8, head: 0xc8c0a8, wing: 0x8a6a4a, tip: 0x4a3a28, tail: 0xc86a2a, beak: 0xd8c898, leg: 0x4a4038 }], ['green', { body: 0x5a7a58, belly: 0xc8d0a8, head: 0xa8b888, wing: 0x6a8a58, tip: 0x2a3a28, tail: 0xe8b81a, beak: 0xd8c898, leg: 0x4a4038 }]] }));
faWdAnimal(Object.assign({}, FA_WD_SWL, { key: 'long-snout-gharial', name: 'Long-snout gharial', kind: faWdQuad, dim: [0.78, 6.15, 0.48], mass: 450, meat: 120, hide: 4, hideNote: 'bellies and flanks: the finest scale leather', tags: { riparian: 'riparian', diet: 'carnivore', feeding: 'predator', habitat: ['water', 'shallows', 'marsh'], locomotion: ['swims', 'walks'], temperament: 'wary', activity: 'cathemeral' },
  note: 'a river crocodilian with a long, narrow, tooth-studded snout, taking fish and the careless drinker; it basks on the sandbars', herd: 'basking rafts of a dozen', life: [8, 50, 40, 85], speed: { walk: 0.5, run: 3 }, sch: 'swim', swim: { freq: 0.5, amp: 0.2, axis: 'x' }, data: { swim: { freq: 0.5, amp: 0.2, axis: 'x' } }, aggr: 0.4, flee: 5, gait: { type: 'sprawl', freq: 0.8, stride: 0.4 }, grazePitch: 0.1,
  spec: { fam: 'scale', stance: 'sprawl', L: 2.6, bh: 0.15, bw: 0.2, legH: 0.12, nk: { len: 0.05, rise: 0.0 }, hd: { len: 1.2, hh: 0.07, hw: 0.1, sn: 0.4, drop: 0.0 }, tl: { kind: 'long', len: 2.2, w: 0.17 }, ear: { kind: 'none' }, lt: 0.05, foot: 'claw', eyeC: 0xe8b81a, pat: (z, a) => (Math.sin(z * 16) > 0.6 && Math.cos(a) > 0 ? 0x2a3418 : null) },
  variants: [['olive', { a: 0x4a5a30, b: 0xc8c8a0, d: 0x2a3418, f: 0x2a3418 }], ['grey-green', { a: 0x5a6a58, b: 0xd0d0b8, d: 0x2a3a2c, f: 0x2a3a2c }], ['brown', { a: 0x6a5a38, b: 0xd8cca0, d: 0x3a2e18, f: 0x3a2e18 }]] }));

/* ---------------------------------------------------------------- Xanadu (the East Rift Highlands) */
faWdAnimal(Object.assign({}, FA_WD_XAN, { key: 'plateau-kiang', name: 'Plateau kiang', kind: faWdQuad, dim: [0.47, 3.41, 2.19], mass: 350, meat: 150, hide: 2,
  note: 'a wild ass of the high plateau, chestnut with a dark dorsal stripe and white belly; it gallops in the thin air for hours', herd: 'bands of forty led by a mare', life: [3, 25, 1, 340], speed: { walk: 1.3, run: 18 }, flee: 30, aggr: 0.2,
  spec: { L: 1.7, bh: 0.3, bw: 0.2, legH: 0.85, nk: { len: 0.42, rise: 0.32 }, hd: { len: 0.46, hh: 0.14, hw: 0.1, sn: 0.5, drop: 0.12 }, tl: { kind: 'whip', len: 0.55, w: 0.025 }, ear: { kind: 'long', s: 1.3 }, lt: 0.045, eyeC: 0x2a1c10,
    pat: (z, a) => (Math.cos(a) > 0.92 ? 0x3a2a1c : (Math.cos(a) < -0.25 ? 0xf0ead8 : null)) },
  variants: [['chestnut', { a: 0x9a6a3a, b: 0xf0ead8, d: 0x4a3018, f: 0x2a2018 }], ['sandy', { a: 0xb89860, b: 0xf4eedc, d: 0x6a5230, f: 0x2a2018 }], ['grey-brown', { a: 0x8a7a68, b: 0xeee8d8, d: 0x4a4034, f: 0x2a2018 }]] }));
faWdAnimal(Object.assign({}, FA_WD_XAN, { key: 'cloud-leopard', name: 'Cloud leopard', kind: faWdQuad, dim: [0.38, 2.88, 0.96], mass: 60, meat: 22, hide: 1.2, tags: { diet: 'carnivore', feeding: 'predator', temperament: 'wary', activity: 'crepuscular', habitat: ['ground', 'rock'], locomotion: ['walks', 'runs', 'climbs', 'leaps'] }, sch: 'hunt',
  note: 'a pale, cloud-blotched hunter of the Xanadu crags, taking the kiang\'s foals and the cliff goats; it stalks from above', herd: 'alone', life: [3, 14, 2, 95], speed: { walk: 1.2, run: 15 }, aggr: 0.7, flee: 4, grazePitch: 0.2,
  spec: { L: 1.3, bh: 0.2, bw: 0.15, legH: 0.38, nk: { len: 0.18, rise: 0.08 }, hd: { len: 0.27, hh: 0.1, hw: 0.09, sn: 0.62, drop: 0.04 }, tl: { kind: 'long', len: 1.1, w: 0.06 }, ear: { kind: 'round', s: 1 }, lt: 0.05, foot: 'paw', eyeC: 0xe8d040, pat: FA_WD_NOISE(0, 0x2a2824, 9) },
  variants: [['grey cloud', { a: 0xa8a49a, b: 0xe0dcd0, d: 0x2a2824, f: 0x2a2824 }], ['tawny cloud', { a: 0xb89a68, b: 0xe8dcc0, d: 0x3a2c1c, f: 0x3a2c1c }], ['dark', { a: 0x5a5650, b: 0x9a968a, d: 0x1a1816, f: 0x1a1816 }]] }));
faWdAnimal(Object.assign({}, FA_WD_XAN, { key: 'bone-eater', name: 'Bone-eater', kind: FA_WD_BIRD, legs: 2, dim: [2.50, 1.70, 0.90], mass: 6, meat: 2, eggs: 2, sch: 'fly', tags: { diet: 'carnivore', feeding: 'scavenger', habitat: ['rock', 'sky', 'ground'], locomotion: ['flies', 'glides'], temperament: 'wary' },
  note: 'a vulture-sized bearded raptor of the plateau cliffs, which carries bones aloft and drops them on the rocks to reach the marrow', herd: 'a pair at a cliff eyrie', life: [5, 35, 1, 54], speed: { walk: 0.4, run: 1, fly: 15 }, gait: { type: 'flyer', freq: 1.8, stride: 0.1 }, data: { wings: 1, flap: Object.assign({}, FA_WD_FLAP, { freq: 1.8, glide: 0.4 }) },
  spec: { k: 1.45, bw: 0.9, tailL: 0.5, tailW: 0.04, beakL: 0.1, hook: 0.07, beakW: 0.035, span: 0.8, chord: 0.9 },
  variants: [['grey-brown, buff head', { body: 0xe0b878, belly: 0xe8c898, head: 0xe8dcc0, wing: 0x4a4440, tip: 0x2a2624, tail: 0x5a5450, beak: 0x6a6a68, leg: 0x4a4440 }], ['dark', { body: 0xc8883a, belly: 0xd8a860, head: 0xd8c8a8, wing: 0x3a3430, tip: 0x1a1816, tail: 0x4a4440, beak: 0x6a6a68, leg: 0x4a4440 }]] }));
faWdAnimal(Object.assign({}, FA_WD_XAN, { key: 'ice-lake-char', name: 'Ice-lake char', kind: faWdFish, legs: 0, dim: [0.40, 1.20, 0.25], mass: 12, meat: 8, sch: 'swim', tags: { riparian: 'riparian', habitat: ['water', 'deep water'], locomotion: ['swims'], diet: 'carnivore', feeding: 'predator', temperament: 'skittish' },
  note: 'a big, cold-water char of the Xanadu lakes, red-bellied and spotted, which runs up the glacier streams to spawn', herd: 'shoals', life: [4, 20, 3000, 120], speed: { walk: 0.6, run: 3 }, gait: { type: 'swimmer', freq: 0.8, stride: 0 }, data: { swim: { freq: 0.8, amp: 0.3 } }, grazePitch: 0,
  spec: { L: 1.1, hh: 0.13, fin: 0.5, fork: 0.3, pat: (t, a) => (Math.cos(a) > -0.4 && faNoise(t * 30, a * 3, 2) > 0.7 ? 0xe8d8a8 : null) },
  variants: [['red-bellied', { a: 0x3a4a3a, b: 0xe85a2a, m: 0xc8883a, d: 0x2a3a2a }], ['silver', { a: 0x5a6a68, b: 0xe0e4dc, m: 0xa8b0a8, d: 0x3a4a48 }]] }));

/* ---------------------------------------------------------------- the Rift (alien) */
faWdAnimal(Object.assign({}, FA_WD_RIFT, { key: 'lichen-cropper', name: 'Lichen-cropper', kind: faWdQuad, dim: [1.02, 2.74, 1.41], mass: 400, meat: 120, hide: 3, hideNote: 'plated: stiff, mottled', tags: { feeding: 'grazer', habitat: ['ground', 'rock'], temperament: 'docile' },
  note: 'a squat, domed, plated browser of the Rift floor that shaves the crust\'s lichen mats with a horny beak; the lichen grows back over its own shell', herd: 'slow bands of twenty, grazing in a line', life: [5, 40, 2, 200], speed: { walk: 0.5, run: 2.5 }, flee: 4,
  spec: { fam: 'chitin', shell: true, L: 1.8, bh: 0.34, bw: 0.4, legH: 0.5, nk: { len: 0.2, rise: 0.0 }, hd: { len: 0.4, hh: 0.14, hw: 0.16, sn: 0.5, drop: 0.1 }, tl: { kind: 'stub', len: 0.3, w: 0.1 }, ear: { kind: 'none' }, lt: 0.1, foot: 'claw', eyeC: 0xa8ff88 },
  variants: [['grey-green', { a: 0x6a7a62, b: 0x8a9a7a, d: 0x4a5a48, h: 0xc8c8a8, f: 0x2a2a28 }], ['violet', { a: 0x6a5a7a, b: 0x8a7a9a, d: 0x4a3a58, h: 0xc8b8d0, f: 0x2a2630 }], ['ochre', { a: 0x8a7a48, b: 0xa89a68, d: 0x5a4a28, h: 0xd8c8a0, f: 0x2a2418 }]] }));
faWdAnimal(Object.assign({}, FA_WD_RIFT, { key: 'slime-grazer', name: 'Slime-grazer', kind: faWdSerpent, legs: 0, dim: [1.2, 2.2, 0.8], mass: 200, meat: 0, tags: { feeding: 'detritivore', habitat: ['ground', 'rock', 'marsh'], locomotion: ['walks'], temperament: 'docile' }, gait: { type: 'multipede', freq: 0.5, stride: 0.1 },
  note: 'a vast, translucent slug-like mat-eater of the Rift floor, grazing the luminous slime films; its eyes ride on stalks and it glides on a tide of mucus', herd: 'drifts of a dozen on a wet slope', life: [2, 20, 40, 60], speed: { walk: 0.3, run: 1 }, data: { segs: 8, chain: { amp: 0.06, wave: 1.2 } }, grazePitch: 0.2,
  spec: { kind: 'slug', fam: 'skin', N: 8, L: 2.0, rmax: 0.34, wide: 1.25, eyeC: 0xe8ff88, pat: (z, a, k) => (Math.cos(a) > 0.4 && faNoise(z * 9, a * 2, 5) > 0.55 ? 0xa8ffd0 : null) },
  variants: [['green, glowing', { a: 0x6ad88a, b: 0xb8f0c8, d: 0x3a9a58 }], ['blue', { a: 0x5a9ad8, b: 0xb0d0f0, d: 0x2a5a98 }], ['amber', { a: 0xd8a85a, b: 0xf0d8a8, d: 0x98682a }]] }));
faWdAnimal(Object.assign({}, FA_WD_RIFT, { key: 'rift-stalker', name: 'Rift stalker', kind: faWdQuad, dim: [0.33, 3.74, 2.09], mass: 120, meat: 30, tags: { diet: 'carnivore', feeding: 'predator', temperament: 'aggressive', activity: 'nocturnal', habitat: ['ground', 'rock'] }, sch: 'hunt',
  note: 'a tall, thin-legged, bioluminescent hunter of the Rift, running down the croppers; its long jaw glows to draw moth-things, and it keeps to the dark', herd: 'alone', life: [3, 20, 2, 90], speed: { walk: 1.4, run: 14 }, aggr: 0.8, flee: 3, grazePitch: 0.2, data: { idle: { headYaw: 0.16 } },
  spec: { fam: 'chitin', L: 1.4, bh: 0.2, bw: 0.12, legH: 1.0, nk: { len: 0.5, rise: 0.5 }, hd: { len: 0.55, hh: 0.09, hw: 0.08, sn: 0.3, drop: 0.12 }, tl: { kind: 'whip', len: 1.0, w: 0.03 }, ear: { kind: 'none' }, lt: 0.04, foot: 'claw', eyeC: 0x6aff9a, pat: (z, a, q) => (faNoise(q[0] * 14, q[1] * 14, q[2] * 14) > 0.7 ? 0x6aff9a : null) },
  variants: [['violet, green-lit', { a: 0x2a1a3a, b: 0x4a3a5a, d: 0x120a1a, f: 0x120a1a }], ['black, blue-lit', { a: 0x161820, b: 0x2a2e3a, d: 0x0a0a10, f: 0x0a0a10 }]] }));
faWdAnimal(Object.assign({}, FA_WD_RIFT, { key: 'glow-wing', name: 'Glow-wing', kind: FA_WD_BIRD, legs: 2, dim: [2.00, 1.10, 0.55], mass: 2, sch: 'fly', tags: { diet: 'carnivore', feeding: 'insectivore', activity: 'nocturnal', habitat: ['sky', 'rock'], locomotion: ['flies', 'glides'], temperament: 'skittish' },
  note: 'a bat-like leather-winged flyer of the Rift\'s dark, its wing veins and crest glowing; it feeds on the moth-things that the stalkers draw', herd: 'swarms at the cave mouths', life: [1, 8, 1, 60], speed: { walk: 0.3, run: 0.6, fly: 11 }, gait: { type: 'flyer', freq: 2.8, stride: 0.1 }, data: { wings: 1, flap: Object.assign({}, FA_WD_FLAP, { freq: 2.8 }) },
  spec: { k: 1.0, bw: 0.7, bodyFam: 'skin', wingFam: 'membrane', crest: 0.25, tailL: 0.2, tailW: 0.03, beakL: 0.14, hook: 0, beakW: 0.025, span: 0.9, chord: 0.7 },
  variants: [['violet, green veins', { body: 0x2a1a3a, belly: 0x4a3a5a, head: 0x3a2a4a, wing: 0x3a2a5a, tip: 0x6aff9a, tail: 0x6aff9a, wingBand: 0x6aff9a, beak: 0x1a1020, leg: 0x1a1020 }], ['black, blue veins', { body: 0x161820, belly: 0x2a2e3a, head: 0x1a1c24, wing: 0x1a2a4a, tip: 0x6ab8ff, tail: 0x6ab8ff, wingBand: 0x6ab8ff, beak: 0x0a0a10, leg: 0x0a0a10 }]] }));
faWdAnimal(Object.assign({}, FA_WD_RIFT, { key: 'acid-pool-eel', name: 'Acid-pool eel', kind: faWdSerpent, legs: 0, dim: [0.28, 2.20, 0.33], mass: 20, meat: 0, tags: { riparian: 'riparian', diet: 'carnivore', feeding: 'predator', habitat: ['water', 'shallows'], locomotion: ['swims'], temperament: 'defensive', activity: 'nocturnal' }, sch: 'swim', gait: { type: 'multipede', freq: 0.8, stride: 0.1 },
  note: 'a long, acid-proof eel of the Rift\'s hot, sour pools, striped in warning, which strikes at anything that wades; it glows faintly', herd: 'a tangle in each pool', life: [2, 15, 30, 40], speed: { walk: 0.4, run: 2 }, data: { segs: 10, chain: { amp: 0.1, wave: 1.0 }, swim: { freq: 0.8, amp: 0.2 } }, grazePitch: 0.1,
  spec: { kind: 'eel', N: 10, L: 1.9, rmax: 0.08, y0: 0.06, fin: 0.1, eyeC: 0xffffff, pat: (z, a) => (Math.sin(z * 22) > 0.4 ? 0xc8ff3a : null) },
  variants: [['green, yellow-striped', { a: 0x3a5a2a, b: 0xa8c870, m: 0xc8ff3a, d: 0x1a2a14 }], ['red, black-striped', { a: 0xa83a2a, b: 0xe8a888, m: 0x2a1010, d: 0x5a1a10 }]] }));

/* ---------------------------------------------------------------- the eastern badlands */
faWdAnimal(Object.assign({}, FA_WD_EBAD, { key: 'badland-bighorn', name: 'Badland bighorn', kind: faWdQuad, dim: [0.79, 1.84, 1.47], mass: 110, meat: 55, hide: 1.2, tags: { feeding: 'grazer', habitat: ['rock', 'ground'], locomotion: ['walks', 'runs', 'climbs', 'leaps'], temperament: 'wary' },
  note: 'a thick-set mountain sheep of the badland scarps, the ram\'s great spiral horns clashing at the rut; it crosses a cliff a goat would balk at', herd: 'bands of fifteen, rams apart', life: [3, 14, 1, 175], speed: { walk: 1.2, run: 12 }, flee: 20, aggr: 0.3,
  spec: { L: 1.1, bh: 0.26, bw: 0.19, legH: 0.6, nk: { len: 0.28, rise: 0.16 }, hd: { len: 0.34, hh: 0.12, hw: 0.1, sn: 0.5, drop: 0.08 }, tl: { kind: 'stub', len: 0.1, w: 0.04 }, ear: { kind: 'point', s: 0.7 }, hn: { kind: 'curl', s: 1.4 }, lt: 0.045, eyeC: 0xc8a030, pat: (z, a) => (z < -0.35 && Math.cos(a) > -0.4 ? 0xf0e8d8 : null) },
  variants: [['tan, white rump', { a: 0x9a7a52, b: 0xf0e8d8, d: 0x5a4a2c, h: 0xb8a070, f: 0x2a2018 }], ['grey-brown', { a: 0x7a6a58, b: 0xe8e0d0, d: 0x4a3e30, h: 0xa89870, f: 0x2a2018 }], ['rust', { a: 0x8a5a38, b: 0xe8d8c0, d: 0x4a2c18, h: 0xb89868, f: 0x2a2018 }]] }));
faWdAnimal(Object.assign({}, FA_WD_EBAD, { key: 'badland-cougar', name: 'Badland cougar', kind: faWdQuad, dim: [0.38, 2.80, 1.00], mass: 70, meat: 25, hide: 1.3, tags: { diet: 'carnivore', feeding: 'predator', temperament: 'wary', activity: 'crepuscular', habitat: ['rock', 'ground'], locomotion: ['walks', 'runs', 'climbs', 'leaps'] }, sch: 'hunt',
  note: 'a tawny, lean mountain cat of the badlands, which ambushes the bighorn from the ledges and drags its kills into the rocks', herd: 'alone', life: [3, 13, 3, 92], speed: { walk: 1.2, run: 16 }, aggr: 0.7, flee: 4, grazePitch: 0.2,
  spec: { L: 1.3, bh: 0.2, bw: 0.15, legH: 0.42, nk: { len: 0.2, rise: 0.08 }, hd: { len: 0.27, hh: 0.1, hw: 0.09, sn: 0.62, drop: 0.04 }, tl: { kind: 'long', len: 1.0, w: 0.055 }, ear: { kind: 'round', s: 1 }, lt: 0.05, foot: 'paw', eyeC: 0xc8c840, pat: (z, a) => (Math.cos(a) < -0.4 ? 0xe8dcc0 : null) },
  variants: [['tawny', { a: 0xb89860, b: 0xe8dcc0, d: 0x3a2c1c, f: 0x3a2c1c }], ['grey', { a: 0x8a8678, b: 0xd8d4c4, d: 0x2a2824, f: 0x2a2824 }]] }));
faWdAnimal(Object.assign({}, FA_WD_EBAD, { key: 'carrion-condor', name: 'Carrion condor', kind: FA_WD_BIRD, legs: 2, dim: [3.00, 1.60, 0.90], mass: 12, meat: 3, eggs: 1, sch: 'fly', tags: { diet: 'carnivore', feeding: 'scavenger', habitat: ['sky', 'rock', 'ground'], locomotion: ['flies', 'glides'], temperament: 'wary' },
  note: 'a huge bald-headed scavenger that rides the badland thermals for days, finding the dead by sight and circling', herd: 'kettles of a dozen over a carcass', life: [6, 50, 1, 56], speed: { walk: 0.5, run: 1, fly: 14 }, gait: { type: 'flyer', freq: 1.4, stride: 0.1 }, data: { wings: 1, flap: Object.assign({}, FA_WD_FLAP, { freq: 1.4, glide: 0.5 }) },
  spec: { k: 1.6, bw: 1.0, tailL: 0.3, tailW: 0.05, beakL: 0.1, hook: 0.08, beakW: 0.04, span: 0.85, chord: 1.0 },
  variants: [['black, pale ruff', { body: 0x1e1c1a, belly: 0x2a2826, head: 0xc8886a, wing: 0x2a2826, tip: 0xc8c8c0, tail: 0x1e1c1a, beak: 0xd8d0b8, leg: 0xc8c0b0 }], ['dark brown', { body: 0x3a2e24, belly: 0x4a3c30, head: 0xd89888, wing: 0x4a3c30, tip: 0xe0d8c8, tail: 0x2a2018, beak: 0xd8d0b8, leg: 0xc8c0b0 }]] }));
faWdAnimal(Object.assign({}, FA_WD_EBAD, { key: 'giant-spadefoot', name: 'Giant spadefoot toad', kind: faWdQuad, dim: [0.82, 0.77, 0.54], mass: 8, meat: 3, tags: { riparian: 'both', diet: 'carnivore', feeding: 'insectivore', habitat: ['burrow', 'marsh', 'shallows', 'ground'], locomotion: ['walks', 'leaps', 'burrows'], temperament: 'skittish', activity: 'nocturnal' }, sch: 'swim', gait: { type: 'sprawl', freq: 1.0, stride: 0.3 },
  note: 'a dinner-plate toad that sleeps buried in the badland clay for years and surfaces with the flash-flood, to breed in an afternoon in the temporary pools; its spade feet dig it in again', herd: 'thousands at a storm pool, solitary the rest of the time', life: [3, 25, 3000, 5], speed: { walk: 0.3, run: 1.5 }, grazePitch: 0.1,
  spec: { fam: 'skin', stance: 'sprawl', L: 0.5, bh: 0.18, bw: 0.22, legH: 0.1, nk: { len: 0.02, rise: 0.0 }, hd: { len: 0.2, hh: 0.12, hw: 0.17, sn: 0.9, drop: 0.02 }, tl: { kind: 'none' }, ear: { kind: 'none' }, lt: 0.05, eyeC: 0xe8b81a, pat: (z, a, q) => (faNoise(q[0] * 25, q[1] * 25, q[2] * 25) > 0.66 ? 0x5a4a28 : null) },
  variants: [['clay brown', { a: 0x8a7a4a, b: 0xd8d0a0, d: 0x4a3c20, f: 0x4a3c20 }], ['olive', { a: 0x6a7a42, b: 0xd0d8a8, d: 0x3a4a22, f: 0x3a4a22 }], ['red clay', { a: 0x9a5a3a, b: 0xe0c8a0, d: 0x5a2c1a, f: 0x5a2c1a }]] }));

/* ---------------------------------------------------------------- the Throne and the geyser fields */
faWdAnimal(Object.assign({}, FA_WD_THR, { key: 'kipuka-tortoise', name: 'Kipuka tortoise', kind: faWdQuad, dim: [0.67, 1.58, 0.72], mass: 260, meat: 80, hide: 1, hideNote: 'the shell: bowls and shields', tags: { feeding: 'grazer', habitat: ['ground', 'rock'], temperament: 'docile', locomotion: ['walks'] },
  note: 'a domed tortoise of the Throne\'s kipukas, the islands of old forest in the lava fields, where it grazes the green and sleeps through the ash-falls under its shell', herd: 'a few to a kipuka', life: [20, 150, 20, 130], speed: { walk: 0.25, run: 0.8 }, flee: 2,
  spec: { fam: 'scale', shell: true, L: 1.0, bh: 0.2, bw: 0.26, legH: 0.18, nk: { len: 0.2, rise: 0.02 }, hd: { len: 0.25, hh: 0.09, hw: 0.07, sn: 0.65, drop: 0.0 }, tl: { kind: 'stub', len: 0.12, w: 0.05 }, ear: { kind: 'none' }, lt: 0.07, foot: 'claw', eyeC: 0x2a1c10 },
  variants: [['ash grey', { a: 0x7a7a60, b: 0x9a9a78, d: 0x4a4640, h: 0xc8c0a8, f: 0x2a2820 }], ['black', { a: 0x4a4a40, b: 0x6a6a58, d: 0x24221e, h: 0xb8b0a0, f: 0x1a1816 }], ['pale', { a: 0x9a9a78, b: 0xb8b890, d: 0x8a826a, h: 0xd8d0b8, f: 0x3a3828 }]] }));
faWdAnimal(Object.assign({}, FA_WD_THR, { key: 'ash-goat', name: 'Ash goat', kind: faWdQuad, dim: [0.64, 1.67, 1.55], mass: 60, meat: 28, hide: 0.9, tags: { feeding: 'mixed', habitat: ['rock', 'ground'], locomotion: ['walks', 'runs', 'climbs', 'leaps'], temperament: 'wary' },
  note: 'a wild goat of the Throne\'s ash slopes, grey as the ash it browses, with long scimitar horns; it climbs the cinder cones and crosses the lava', herd: 'bands of twenty on a flank', life: [2, 14, 2, 150], speed: { walk: 1.1, run: 11 }, flee: 15,
  spec: { L: 1.0, bh: 0.22, bw: 0.16, legH: 0.55, nk: { len: 0.25, rise: 0.14 }, hd: { len: 0.3, hh: 0.1, hw: 0.08, sn: 0.55, drop: 0.08 }, tl: { kind: 'stub', len: 0.1, w: 0.04 }, ear: { kind: 'point', s: 0.9 }, hn: { kind: 'curve', s: 1.5 }, lt: 0.04, eyeC: 0xc8a030, pat: (z, a) => (Math.cos(a) < -0.3 ? 0xd8d4cc : null) },
  variants: [['ash grey', { a: 0x8a8680, b: 0xd8d4cc, d: 0x4a4640, h: 0x2a2824, f: 0x1a1816 }], ['dun', { a: 0x9a8a6a, b: 0xe0d8c0, d: 0x5a4c30, h: 0x3a3028, f: 0x2a2018 }], ['black', { a: 0x3a3836, b: 0x6a6866, d: 0x1a1816, h: 0x6a6258, f: 0x0a0a08 }]] }));
faWdAnimal(Object.assign({}, FA_WD_THR, { key: 'vent-hunter', name: 'Vent hunter', kind: faWdQuad, dim: [0.96, 3.80, 0.68], mass: 200, meat: 0, hide: 3, tags: { diet: 'carnivore', feeding: 'predator', temperament: 'aggressive', activity: 'cathemeral', habitat: ['rock', 'ground'], locomotion: ['walks', 'runs'] }, sch: 'hunt',
  note: 'a heavy black lava-lizard of the Throne\'s vent country, its cracks glowing orange from the heat it basks in; it ambushes the goats at the geyser pools', herd: 'alone', life: [6, 35, 10, 90], speed: { walk: 0.8, run: 7 }, aggr: 0.8, flee: 3, gait: { type: 'sprawl', freq: 1.0, stride: 0.5 }, grazePitch: 0.2,
  spec: { fam: 'scale', stance: 'sprawl', L: 1.7, bh: 0.2, bw: 0.22, legH: 0.18, nk: { len: 0.15, rise: 0.04 }, hd: { len: 0.5, hh: 0.12, hw: 0.11, sn: 0.5, drop: 0.03 }, tl: { kind: 'long', len: 1.4, w: 0.17 }, ear: { kind: 'none' }, lt: 0.06, foot: 'claw', eyeC: 0xff8a1a, pat: (z, a, q) => (faNoise(q[0] * 12, q[1] * 12, q[2] * 12) > 0.64 ? 0xff7a2a : null) },
  variants: [['black, orange-cracked', { a: 0x2a2420, b: 0x4a3c34, d: 0x120e0c, f: 0x120e0c }], ['grey, red-cracked', { a: 0x4a4644, b: 0x6a6460, d: 0x1c1a18, f: 0x1c1a18 }]] }));
faWdAnimal(Object.assign({}, FA_WD_THR, { biomes: ['throne', 'ringsea', 'geyser'], key: 'pumice-petrel', name: 'Pumice petrel', kind: FA_WD_BIRD, legs: 2, dim: [1.70, 0.90, 0.50], mass: 1.5, meat: 0.5, eggs: 1, sch: 'fly', tags: { diet: 'carnivore', feeding: 'predator', habitat: ['sky', 'rock', 'water'], locomotion: ['flies', 'glides', 'swims'], temperament: 'skittish', riparian: 'both' },
  note: 'a pale grey seabird that nests in the pumice banks of the Throne\'s coast and fishes the Ring Sea; it skims the ash-clouds without fear', herd: 'colonies of thousands on the pumice cliffs', life: [4, 30, 1, 52], speed: { walk: 0.4, run: 1, fly: 16 }, gait: { type: 'flyer', freq: 2.0, stride: 0.1 }, data: { wings: 1, flap: Object.assign({}, FA_WD_FLAP, { freq: 2.0, glide: 0.4 }) },
  spec: { k: 0.88, bw: 0.85, tailL: 0.22, tailW: 0.04, beakL: 0.1, hook: 0.04, beakW: 0.028, span: 0.9, chord: 0.8 },
  variants: [['pale grey', { body: 0xb8bcc0, belly: 0xf0f0ee, head: 0xe8e8e6, wing: 0x8a9096, tip: 0x2a2e32, tail: 0x8a9096, beak: 0xd8a830, leg: 0xc87a5a }], ['dark phase', { body: 0x5a5e62, belly: 0xa8acb0, head: 0x8a8e92, wing: 0x4a4e52, tip: 0x1a1e22, tail: 0x4a4e52, beak: 0x3a3a38, leg: 0x3a3a38 }]] }));
faWdAnimal(Object.assign({}, FA_WD_THR, { biomes: ['geyser', 'throne'], key: 'steam-kite', name: 'Steam kite', kind: FA_WD_BIRD, legs: 2, dim: [2.00, 1.20, 0.60], mass: 1.2, meat: 0.4, eggs: 2, sch: 'fly', tags: { diet: 'carnivore', feeding: 'predator', habitat: ['sky', 'rock'], locomotion: ['flies', 'glides'], temperament: 'wary' },
  note: 'a long-winged kite that rides the geyser plumes, climbing the warm air and stooping on the stunned insects and fish the vents throw up', herd: 'a pair to a vent', life: [3, 20, 2, 36], speed: { walk: 0.4, run: 1, fly: 14 }, gait: { type: 'flyer', freq: 1.6, stride: 0.1 }, data: { wings: 1, flap: Object.assign({}, FA_WD_FLAP, { freq: 1.6, glide: 0.5 }) },
  spec: { k: 1.1, bw: 0.8, tailL: 0.4, tailW: 0.06, beakL: 0.08, hook: 0.06, beakW: 0.03, span: 0.85, chord: 0.8 },
  variants: [['white and grey', { body: 0xe8e8e4, belly: 0xf8f8f4, head: 0xf0f0ec, wing: 0x9a9a98, tip: 0x1a1a1a, tail: 0xe0e0dc, beak: 0x2a2a2a, leg: 0xd8b840 }], ['rust-washed', { body: 0xd8c8b0, belly: 0xf0e0c8, head: 0xe8dcc8, wing: 0x8a6a4a, tip: 0x2a1c10, tail: 0xb8683a, beak: 0x2a2a2a, leg: 0xd8b840 }]] }));
faWdAnimal(Object.assign({}, FA_WD_THR, { biomes: ['geyser', 'throne'], key: 'steam-newt', name: 'Steam newt', kind: faWdQuad, dim: [0.47, 1.04, 0.26], mass: 4, meat: 0, tags: { riparian: 'riparian', diet: 'carnivore', feeding: 'insectivore', habitat: ['water', 'shallows', 'marsh'], locomotion: ['swims', 'walks'], temperament: 'skittish', activity: 'cathemeral' }, sch: 'swim', gait: { type: 'sprawl', freq: 1.2, stride: 0.2 },
  note: 'a red-orange newt as long as a forearm that lives in the warm margins of the geyser pools, tolerating water too hot for its prey; it bleeds a bitter fluid when handled', herd: 'dozens in a pool', life: [2, 15, 80, 40], speed: { walk: 0.3, run: 1.2 }, data: { swim: { freq: 1.0, amp: 0.25 } }, grazePitch: 0.1,
  spec: { fam: 'skin', stance: 'sprawl', L: 0.4, bh: 0.08, bw: 0.09, legH: 0.06, nk: { len: 0.05, rise: 0.0 }, hd: { len: 0.14, hh: 0.06, hw: 0.07, sn: 0.8, drop: 0.0 }, tl: { kind: 'long', len: 0.45, w: 0.05 }, ear: { kind: 'none' }, lt: 0.02, foot: 'claw', eyeC: 0x1a1008, pat: (z, a, q) => (faNoise(q[0] * 30, q[1] * 30, q[2] * 30) > 0.68 ? 0x2a1010 : null) },
  variants: [['orange', { a: 0xe8502a, b: 0xf0c870, d: 0x8a2a14, f: 0x8a2a14 }], ['yellow', { a: 0xe8c02a, b: 0xf8e8a0, d: 0xa8801a, f: 0xa8801a }], ['crimson', { a: 0xb82a1a, b: 0xe89a68, d: 0x5a1210, f: 0x5a1210 }]] }));

/* ---------------------------------------------------------------- the highlands (wave 2, 2026-10-13) */
const FA_WD_NHI = { biomes: ['nhighlands'], koppen: ['Cfb', 'Dfb', 'Dfc'], aridity: ['subhumid', 'humid'], climate: ['temperate', 'cold'] };
const FA_WD_SHI = { biomes: ['shighlands'], koppen: ['Cfb', 'Csb', 'Dfb'], aridity: ['subhumid', 'semiarid'], climate: ['temperate'] };
const FA_WD_EHI = { biomes: ['ehighlands'], koppen: ['BSk', 'ET'], aridity: ['semiarid', 'arid'], climate: ['cold'] };

/* the northern highlands */
faWdAnimal(Object.assign({}, FA_WD_NHI, { key: 'ridge-ibex', name: 'Ridge ibex', kind: faWdQuad, dim: [0.93, 2.00, 1.87], mass: 90, meat: 40, hide: 1,
  tags: { feeding: 'mixed', habitat: ['rock', 'ground'], locomotion: ['walks', 'runs', 'climbs', 'leaps'], temperament: 'wary' },
  note: 'a sure-footed wild goat of the northern ridges, the buck\'s long, ridged, back-swept horns a yard and more; it winters on the wind-bared slopes', herd: 'bachelor bands of ten, nursery herds of thirty', life: [3, 16, 1, 170], speed: { walk: 1.2, run: 12 }, flee: 20,
  spec: { L: 1.1, bh: 0.24, bw: 0.17, legH: 0.55, nk: { len: 0.25, rise: 0.15 }, hd: { len: 0.3, hh: 0.1, hw: 0.08, sn: 0.55, drop: 0.08 }, tl: { kind: 'stub', len: 0.1, w: 0.04 }, ear: { kind: 'point', s: 0.9 }, hn: { kind: 'curve', s: 2.2 }, lt: 0.04, eyeC: 0xc8a030, pat: (z, a) => (Math.cos(a) < -0.3 ? 0xd8cdb8 : null) },
  variants: [['brown', { a: 0x7a5a3c, b: 0xd8cdb8, d: 0x3a2a1c, h: 0x6a5a40, f: 0x1a1612 }], ['grey', { a: 0x8a8274, b: 0xdcd6c8, d: 0x4a443a, h: 0x6a604c, f: 0x1a1612 }], ['dark', { a: 0x4a3a2c, b: 0xa89880, d: 0x241a12, h: 0x5a4c38, f: 0x1a1612 }]] }));
faWdAnimal(Object.assign({}, FA_WD_NHI, { key: 'upland-elk', name: 'Upland elk', kind: faWdQuad, dim: [1.40, 2.89, 2.99], mass: 380, meat: 180, hide: 3, tags: { feeding: 'browser', habitat: ['ground', 'trunks'], temperament: 'wary' },
  note: 'a big antlered deer of the highland meadows and the forest edge; the bulls bugle in the autumn rut and their antlers are shed each spring', herd: 'herds of thirty, bulls apart until the rut', life: [3, 16, 1, 240], speed: { walk: 1.3, run: 14 }, flee: 25, aggr: 0.3, grazePitch: 0.9,
  spec: { L: 1.7, bh: 0.34, bw: 0.24, legH: 0.95, nk: { len: 0.5, rise: 0.35 }, hd: { len: 0.5, hh: 0.14, hw: 0.1, sn: 0.5, drop: 0.12 }, tl: { kind: 'stub', len: 0.15, w: 0.05 }, ear: { kind: 'round', s: 1.3 }, hn: { kind: 'antlers', s: 1.6 }, lt: 0.05, eyeC: 0x2a1c10, pat: (z, a) => (z < -0.55 && Math.cos(a) > -0.2 ? 0xe0d0b0 : (Math.cos(a) < -0.3 ? 0xc8b898 : null)) },
  variants: [['tawny, dark mane', { a: 0x8a6a42, b: 0xc8b898, d: 0x3a2a1c, h: 0xd8c8a0, f: 0x2a2018 }], ['red-brown', { a: 0x7a4a2c, b: 0xb89a78, d: 0x3a2014, h: 0xd0c098, f: 0x2a2018 }], ['grey', { a: 0x8a8070, b: 0xc8c0a8, d: 0x4a4438, h: 0xd8d0b8, f: 0x2a2018 }]] }));
faWdAnimal(Object.assign({}, FA_WD_NHI, { key: 'grey-highland-wolf', name: 'Grey highland wolf', kind: faWdQuad, dim: [0.50, 2.36, 1.23], mass: 55, meat: 18, hide: 0.8, tags: { diet: 'carnivore', feeding: 'predator', temperament: 'wary', activity: 'crepuscular' }, sch: 'hunt',
  note: 'a thick-coated pack wolf of the northern highlands, running down the ibex and the elk calves in relays; it howls from the ridges at dusk', herd: 'a pack of eight', life: [2, 14, 5, 63], speed: { walk: 1.3, run: 16 }, aggr: 0.6, flee: 6, grazePitch: 0.2,
  spec: { L: 1.15, bh: 0.22, bw: 0.15, legH: 0.55, nk: { len: 0.2, rise: 0.1 }, hd: { len: 0.34, hh: 0.1, hw: 0.08, sn: 0.45, drop: 0.04 }, tl: { kind: 'brush', len: 0.65, w: 0.1 }, ear: { kind: 'point', s: 1.2 }, lt: 0.04, foot: 'paw', eyeC: 0xd8b838, pat: (z, a) => (Math.cos(a) < -0.3 ? 0xe0dcd0 : null) },
  variants: [['grey', { a: 0x7a7a74, b: 0xe0dcd0, d: 0x2a2a28, f: 0x2a2a28 }], ['dark', { a: 0x3a3a38, b: 0x8a867c, d: 0x141412, f: 0x141412 }], ['pale', { a: 0xb8b4a8, b: 0xf0ece0, d: 0x6a665c, f: 0x4a463c }]] }));
faWdAnimal(Object.assign({}, FA_WD_NHI, { key: 'crag-eagle', name: 'Crag eagle', kind: FA_WD_BIRD, legs: 2, dim: [2.4, 1.4, 0.8], mass: 7, meat: 2, eggs: 2, sch: 'fly', tags: { diet: 'carnivore', feeding: 'predator', habitat: ['rock', 'sky'], locomotion: ['flies', 'glides'], temperament: 'wary' },
  note: 'a great, broad-winged mountain eagle with a gold nape, nesting on a ledge and taking marmots, hares and ibex kids from the air', herd: 'a pair on a crag', life: [5, 40, 2, 44], speed: { walk: 0.4, run: 1, fly: 16 }, gait: { type: 'flyer', freq: 1.8, stride: 0.1 }, data: { wings: 1, flap: Object.assign({}, FA_WD_FLAP, { freq: 1.8, glide: 0.4 }) },
  spec: { k: 1.3, bw: 1.0, tailL: 0.34, tailW: 0.05, beakL: 0.1, hook: 0.08, beakW: 0.04, span: 0.85, chord: 1.0 },
  variants: [['dark brown, gold nape', { body: 0x4a3a2c, belly: 0x5a4a3a, head: 0xb88a3a, wing: 0x3a2e24, tip: 0x1a1612, tail: 0x5a4a3a, beak: 0xd8c040, leg: 0xd8c040 }], ['pale', { body: 0x8a7a64, belly: 0xc8b898, head: 0xd8c898, wing: 0x6a5a48, tip: 0x2a2018, tail: 0x8a7a64, beak: 0xd8c040, leg: 0xd8c040 }]] }));
faWdAnimal(Object.assign({}, FA_WD_NHI, { key: 'giant-river-otter', name: 'Giant river otter', kind: faWdQuad, dim: [0.6, 2.4, 0.6], mass: 35, meat: 12, hide: 0.7, hideNote: 'the densest fur known', tags: { riparian: 'riparian', diet: 'carnivore', feeding: 'predator', habitat: ['water', 'shallows'], locomotion: ['swims', 'walks'], temperament: 'wary', activity: 'diurnal' }, sch: 'swim',
  note: 'a long, sleek otter as big as a hound, fishing the highland rivers in family parties; it whistles and rolls in the pools and slides on the snow', herd: 'a family of six', life: [2, 14, 3, 65], speed: { walk: 0.8, run: 3 }, data: { swim: { freq: 1.0, amp: 0.3, axis: 'x' } }, grazePitch: 0.2,
  spec: { L: 1.3, bh: 0.15, bw: 0.12, legH: 0.12, nk: { len: 0.2, rise: 0.0 }, hd: { len: 0.25, hh: 0.09, hw: 0.08, sn: 0.65, drop: 0.03 }, tl: { kind: 'long', len: 0.8, w: 0.09 }, ear: { kind: 'round', s: 0.5 }, lt: 0.035, foot: 'paw', eyeC: 0x1a1008, pat: (z, a) => (z > 0.2 && Math.cos(a) < -0.2 ? 0xe8e0d0 : null) },
  variants: [['dark brown, cream throat', { a: 0x4a3a2c, b: 0x7a6a58, d: 0x1a120c, f: 0x1a120c }], ['chestnut', { a: 0x7a4a2c, b: 0xa88868, d: 0x2a1a10, f: 0x2a1a10 }]] }));

/* the southern highlands */
faWdAnimal(Object.assign({}, FA_WD_SHI, { key: 'argali', name: 'Argali', kind: faWdQuad, dim: [0.88, 2.09, 1.63], mass: 130, meat: 65, hide: 1.4, tags: { feeding: 'grazer', habitat: ['rock', 'ground'], locomotion: ['walks', 'runs', 'climbs'], temperament: 'wary' },
  note: 'the great wild sheep of the southern highlands, the ram\'s spiral horns a metre round; it grazes the high pastures and sleeps on the scree', herd: 'flocks of forty, the old rams apart', life: [4, 14, 1, 160], speed: { walk: 1.1, run: 13 }, flee: 25, aggr: 0.3,
  spec: { L: 1.3, bh: 0.28, bw: 0.2, legH: 0.7, nk: { len: 0.3, rise: 0.15 }, hd: { len: 0.36, hh: 0.12, hw: 0.1, sn: 0.5, drop: 0.08 }, tl: { kind: 'stub', len: 0.1, w: 0.04 }, ear: { kind: 'point', s: 0.7 }, hn: { kind: 'curl', s: 1.6 }, lt: 0.05, eyeC: 0xc8a030, pat: (z, a) => (z < -0.4 && Math.cos(a) > -0.4 ? 0xf0e8d8 : (Math.cos(a) < -0.3 ? 0xf0e8d8 : null)) },
  variants: [['fawn', { a: 0xa88a62, b: 0xf0e8d8, d: 0x5a4a30, h: 0xb8a070, f: 0x2a2018 }], ['grey-brown', { a: 0x8a7a68, b: 0xeae2d2, d: 0x4a3e30, h: 0xa89870, f: 0x2a2018 }], ['dark', { a: 0x5a4a3a, b: 0xd8cca8, d: 0x2a2018, h: 0x8a7a58, f: 0x2a2018 }]] }));
faWdAnimal(Object.assign({}, FA_WD_SHI, { key: 'chamois', name: 'Chamois', kind: faWdQuad, dim: [0.40, 1.41, 1.24], mass: 40, meat: 20, hide: 0.7, tags: { feeding: 'mixed', habitat: ['rock', 'ground'], locomotion: ['walks', 'runs', 'climbs', 'leaps'], temperament: 'skittish' },
  note: 'a small, hook-horned goat-antelope of the high crags, with a dark facial stripe; it bounds across slopes no hunter can follow', herd: 'bands of a dozen', life: [2, 14, 1, 170], speed: { walk: 1.2, run: 16 }, flee: 30,
  spec: { L: 0.9, bh: 0.18, bw: 0.12, legH: 0.5, nk: { len: 0.2, rise: 0.15 }, hd: { len: 0.25, hh: 0.08, hw: 0.065, sn: 0.5, drop: 0.07 }, tl: { kind: 'stub', len: 0.06, w: 0.03 }, ear: { kind: 'point', s: 0.8 }, hn: { kind: 'straight', s: 0.7 }, lt: 0.03, eyeC: 0x2a1c10, hpat: (t, a) => (Math.abs(Math.cos(a)) < 0.45 && t > 0.2 ? 0x2a1c14 : 0xe8d8b8) },
  variants: [['summer tawny', { a: 0xa07a48, b: 0xe8d8b8, d: 0x3a2a1c, h: 0x1a1612, f: 0x1a1612 }], ['winter dark', { a: 0x3a2a20, b: 0xd8c8a8, d: 0x1a1210, h: 0x1a1612, f: 0x1a1612 }]] }));
faWdAnimal(Object.assign({}, FA_WD_SHI, { key: 'mountain-lion', name: 'Mountain lion', kind: faWdQuad, dim: [0.50, 2.91, 1.05], mass: 75, meat: 28, hide: 1.4, tags: { diet: 'carnivore', feeding: 'predator', temperament: 'wary', activity: 'crepuscular', habitat: ['rock', 'ground', 'trunks'], locomotion: ['walks', 'runs', 'climbs', 'leaps'] }, sch: 'hunt',
  note: 'a big, tawny, long-tailed cat of the southern highland forests and crags, ambushing the argali and the elk from a ledge or a bough', herd: 'alone', life: [3, 13, 3, 92], speed: { walk: 1.2, run: 16 }, aggr: 0.7, flee: 4, grazePitch: 0.2,
  spec: { L: 1.4, bh: 0.21, bw: 0.15, legH: 0.45, nk: { len: 0.2, rise: 0.08 }, hd: { len: 0.28, hh: 0.1, hw: 0.09, sn: 0.62, drop: 0.04 }, tl: { kind: 'long', len: 1.0, w: 0.055 }, ear: { kind: 'round', s: 1 }, lt: 0.055, foot: 'paw', eyeC: 0xc8c840, pat: (z, a) => (Math.cos(a) < -0.4 ? 0xe8e0d0 : null) },
  variants: [['tawny', { a: 0xb08a58, b: 0xe8e0d0, d: 0x3a2c1c, f: 0x3a2c1c }], ['grey', { a: 0x8a867a, b: 0xdcd8cc, d: 0x2a2824, f: 0x2a2824 }], ['red', { a: 0xa0603c, b: 0xe0d0b8, d: 0x3a2014, f: 0x3a2014 }]] }));
faWdAnimal(Object.assign({}, FA_WD_SHI, { key: 'mountain-condor', name: 'Mountain condor', kind: FA_WD_BIRD, legs: 2, dim: [3.2, 1.8, 1.0], mass: 12, meat: 3, eggs: 1, sch: 'fly', tags: { diet: 'carnivore', feeding: 'scavenger', habitat: ['rock', 'sky'], locomotion: ['flies', 'glides'], temperament: 'wary' },
  note: 'the highlands\' great black scavenger with a white neck-ruff and a bare head, riding the slope winds without a wingbeat', herd: 'roosts of twenty on a cliff', life: [6, 60, 1, 56], speed: { walk: 0.5, run: 1, fly: 15 }, gait: { type: 'flyer', freq: 1.3, stride: 0.1 }, data: { wings: 1, flap: Object.assign({}, FA_WD_FLAP, { freq: 1.3, glide: 0.55 }) },
  spec: { k: 1.75, bw: 1.0, tailL: 0.3, tailW: 0.05, beakL: 0.1, hook: 0.08, beakW: 0.04, span: 0.85, chord: 1.0 },
  variants: [['black, white ruff', { body: 0x1c1a1c, belly: 0x2a282a, head: 0xb87a5a, wing: 0x2a282a, tip: 0xd8d8d0, tail: 0x1c1a1c, beak: 0xd8d0b8, leg: 0x4a4440 }], ['juvenile, brown', { body: 0x4a3c30, belly: 0x5a4c40, head: 0x8a7a6a, wing: 0x4a3c30, tip: 0x8a7a68, tail: 0x3a2e24, beak: 0xa8a090, leg: 0x4a4440 }]] }));
faWdAnimal(Object.assign({}, FA_WD_SHI, { key: 'giant-hellbender', name: 'Giant hellbender', kind: faWdQuad, dim: [0.9, 1.9, 0.3], mass: 40, meat: 10, tags: { riparian: 'riparian', diet: 'carnivore', feeding: 'predator', habitat: ['water', 'shallows'], locomotion: ['swims', 'walks'], temperament: 'defensive', activity: 'nocturnal' }, sch: 'swim', gait: { type: 'sprawl', freq: 0.7, stride: 0.3 },
  note: 'a vast, flat, wrinkled salamander of the southern highland streams, hiding under slabs by day and taking crayfish and fish at night; it breathes through its skin folds', herd: 'one to a boulder', life: [6, 40, 400, 70], speed: { walk: 0.2, run: 0.8 }, data: { swim: { freq: 0.7, amp: 0.25, axis: 'x' } }, grazePitch: 0.1,
  spec: { fam: 'skin', stance: 'sprawl', L: 0.9, bh: 0.08, bw: 0.19, legH: 0.06, nk: { len: 0.05, rise: 0.0 }, hd: { len: 0.3, hh: 0.06, hw: 0.14, sn: 0.8, drop: 0.0 }, tl: { kind: 'long', len: 0.7, w: 0.11 }, ear: { kind: 'none' }, lt: 0.04, foot: 'claw', eyeC: 0x1a1008, pat: (z, a, q) => (faNoise(q[0] * 20, q[1] * 20, q[2] * 20) > 0.6 ? 0x2a2418 : null) },
  variants: [['brown', { a: 0x6a5a3a, b: 0x9a8a68, d: 0x3a3020, f: 0x3a3020 }], ['olive', { a: 0x5a6a3a, b: 0x8a9a68, d: 0x2a3a1c, f: 0x2a3a1c }], ['grey', { a: 0x6a6a64, b: 0x9a9a90, d: 0x2a2a28, f: 0x2a2a28 }]] }));

/* the eastern highlands (the cushion plateau, about 0.6 atm) */
faWdAnimal(Object.assign({}, FA_WD_EHI, { key: 'cushion-llama', name: 'Cushion llama', kind: faWdQuad, dim: [0.80, 2.29, 2.04], mass: 130, meat: 60, hide: 1.5, tags: { feeding: 'grazer', habitat: ['ground', 'rock'], temperament: 'wary' },
  note: 'a long-necked, woolly camelid of the cushion plateau, grazing the hard cushion-plants; its blood carries extra haemoglobin for the thin air', herd: 'harems of ten, a male with his females', life: [3, 20, 1, 350], speed: { walk: 1.2, run: 12 }, flee: 20, extra: { wool: { amount: 2.5, note: 'fine, warm, long-stapled: the plateau\'s weavers\' staple' } },
  spec: { L: 1.2, bh: 0.28, bw: 0.2, legH: 0.8, nk: { len: 0.5, rise: 0.5 }, hd: { len: 0.32, hh: 0.1, hw: 0.08, sn: 0.5, drop: 0.08 }, tl: { kind: 'brush', len: 0.25, w: 0.06 }, ear: { kind: 'long', s: 0.9 }, lt: 0.04, eyeC: 0x2a1c10, pat: (z, a) => (Math.cos(a) < -0.3 ? 0xe8dcc8 : null) },
  variants: [['fawn', { a: 0xb8946a, b: 0xe8dcc8, d: 0x5a4430, f: 0x3a2c1c }], ['white', { a: 0xe8e0d0, b: 0xf6f0e4, d: 0x9a8a70, f: 0x4a3c2c }], ['brown', { a: 0x6a4a30, b: 0xa88868, d: 0x2a1a10, f: 0x2a1a10 }]] }));
faWdAnimal(Object.assign({}, FA_WD_EHI, { key: 'plateau-viscacha', name: 'Plateau viscacha', kind: faWdQuad, dim: [0.30, 1.01, 0.63], mass: 4, meat: 2, tags: { feeding: 'grazer', habitat: ['rock', 'ground', 'burrow'], locomotion: ['walks', 'runs', 'leaps'], temperament: 'skittish' },
  note: 'a rabbit-like rock-dweller of the cushion plateau, sunning on the boulders in colonies and whistling an alarm; it feeds on the cushion-plants\' tips', herd: 'colonies of fifty', life: [1, 10, 2, 120], speed: { walk: 0.6, run: 7 }, flee: 8,
  spec: { L: 0.45, bh: 0.1, bw: 0.09, legH: 0.18, nk: { len: 0.08, rise: 0.03 }, hd: { len: 0.14, hh: 0.065, hw: 0.055, sn: 0.65, drop: 0.03 }, tl: { kind: 'brush', len: 0.35, w: 0.04 }, ear: { kind: 'long', s: 0.9 }, lt: 0.02, foot: 'paw', eyeC: 0x1a1008 },
  variants: [['grey', { a: 0x8a8678, b: 0xd8d4c4, d: 0x4a463c, f: 0x4a463c }], ['buff', { a: 0xb09a72, b: 0xe8dcc0, d: 0x6a5a3a, f: 0x5a4a30 }]] }));
faWdAnimal(Object.assign({}, FA_WD_EHI, { key: 'thin-air-puma', name: 'Thin-air puma', kind: faWdQuad, dim: [0.50, 2.68, 1.05], mass: 70, meat: 26, hide: 1.3, tags: { diet: 'carnivore', feeding: 'predator', temperament: 'wary', activity: 'crepuscular', habitat: ['rock', 'ground'], locomotion: ['walks', 'runs', 'climbs', 'leaps'] }, sch: 'hunt',
  note: 'a barrel-chested, big-lunged cat of the cushion plateau that runs down the llama at 4,000 metres where lowland hunters tire; it caches kills among the rocks', herd: 'alone', life: [3, 13, 3, 92], speed: { walk: 1.2, run: 17 }, aggr: 0.7, flee: 4, grazePitch: 0.2,
  spec: { L: 1.3, bh: 0.24, bw: 0.17, legH: 0.42, nk: { len: 0.18, rise: 0.06 }, hd: { len: 0.27, hh: 0.11, hw: 0.1, sn: 0.62, drop: 0.04 }, tl: { kind: 'long', len: 0.9, w: 0.06 }, ear: { kind: 'round', s: 1 }, lt: 0.06, foot: 'paw', eyeC: 0xc8c840, pat: (z, a) => (Math.cos(a) < -0.4 ? 0xe0d4bc : null) },
  variants: [['dun', { a: 0xa89068, b: 0xe0d4bc, d: 0x3a2e1c, f: 0x3a2e1c }], ['silver', { a: 0x9a9a92, b: 0xdcdcd2, d: 0x2a2a28, f: 0x2a2a28 }]] }));
faWdAnimal(Object.assign({}, FA_WD_EHI, { key: 'thin-air-kite', name: 'Thin-air kite', kind: FA_WD_BIRD, legs: 2, dim: [2.4, 1.4, 0.8], mass: 3, meat: 1, eggs: 2, sch: 'fly', tags: { diet: 'carnivore', feeding: 'predator', habitat: ['rock', 'sky'], locomotion: ['flies', 'glides'], temperament: 'wary' },
  note: 'a very large-winged, light-bodied kite of the cushion plateau; the thin air needs the wing, and it soars on slow, deep beats over the viscacha colonies', herd: 'a pair', life: [4, 25, 2, 36], speed: { walk: 0.4, run: 1, fly: 13 }, gait: { type: 'flyer', freq: 1.2, stride: 0.1 }, data: { wings: 1, flap: Object.assign({}, FA_WD_FLAP, { freq: 1.2, glide: 0.5 }) },
  spec: { k: 1.3, bw: 0.75, tailL: 0.38, tailW: 0.05, beakL: 0.08, hook: 0.06, beakW: 0.03, span: 0.9, chord: 0.9 },
  variants: [['grey and white', { body: 0xb8b8b4, belly: 0xf0f0ec, head: 0xe8e8e4, wing: 0x8a8a88, tip: 0x1a1a1a, tail: 0xd8d8d4, beak: 0x2a2a2a, leg: 0xd8b840 }], ['brown', { body: 0x8a6a4a, belly: 0xd8c0a0, head: 0xc8b090, wing: 0x6a5238, tip: 0x2a1c10, tail: 0x8a6a4a, beak: 0x2a2a2a, leg: 0xd8b840 }]] }));
faWdAnimal(Object.assign({}, FA_WD_EHI, { key: 'altiplano-lake-frog', name: 'Altiplano lake frog', kind: faWdQuad, dim: [0.62, 0.60, 0.31], mass: 3, meat: 1.5, tags: { riparian: 'riparian', diet: 'carnivore', feeding: 'insectivore', habitat: ['water', 'shallows'], locomotion: ['swims', 'leaps'], temperament: 'skittish', activity: 'nocturnal' }, sch: 'swim', gait: { type: 'sprawl', freq: 1.0, stride: 0.2 },
  note: 'a bulky aquatic frog of the plateau\'s cold lakes, its skin hanging in great folds to take more oxygen from the thin water; it never leaves the water', herd: 'crowds in the lake shallows', life: [2, 15, 1000, 12], speed: { walk: 0.2, run: 1 }, data: { swim: { freq: 0.8, amp: 0.2, axis: 'x' } }, grazePitch: 0.1,
  spec: { fam: 'skin', stance: 'sprawl', L: 0.35, bh: 0.1, bw: 0.14, legH: 0.06, nk: { len: 0.02, rise: 0.0 }, hd: { len: 0.14, hh: 0.08, hw: 0.11, sn: 0.9, drop: 0.01 }, tl: { kind: 'none' }, ear: { kind: 'none' }, lt: 0.035, eyeC: 0xc8c040, pat: (z, a, q) => (faNoise(q[0] * 18, q[1] * 18, q[2] * 18) > 0.6 ? 0x4a5a30 : null) },
  variants: [['olive', { a: 0x6a7a42, b: 0xc8d0a0, d: 0x3a4a22, f: 0x3a4a22 }], ['brown', { a: 0x8a6a42, b: 0xd0c098, d: 0x4a3418, f: 0x4a3418 }]] }));

/* a crab: a wide carapace, eyes on stalks, two great claws held forward (static), four walking legs a side. o W half-width, D half-depth, c {a b m d} */
function faWdCrab(A, o) {
  const S = A.S, c = o.c, mix = faWdM, W = o.W, D = o.D, y0 = o.y0 == null ? 0.2 : o.y0, e = (x, y, z, rx, ry, rz, col, op) => A.ellip('chitin', x * S, y * S, z * S, rx * S, ry * S, rz * S, col, op || { seg: 12 }), co = (a, b, r0, r1, col) => A.cone('chitin', [a[0] * S, a[1] * S, a[2] * S], [b[0] * S, b[1] * S, b[2] * S], r0 * S, r1 * S, col, 6);
  e(0, y0, 0, W, y0 * 0.55, D, null, { seg: 18, colf: (x, y, z) => (y < 0 ? c.b : (o.pat ? o.pat(x, y, z) || mix(c.a, c.m || c.a, 0.3 * faNoise(x * 9, y * 9, z * 9)) : c.a)) });
  A.part('head', [0, y0 * S, D * 0.8 * S], () => { for (const s of [-1, 1]) { co([s * W * 0.25, y0 * 1.2, D * 0.85], [s * W * 0.3, y0 * 1.9, D * 0.95], 0.015, 0.012, c.d); e(s * W * 0.3, y0 * 1.95, D * 0.97, 0.028, 0.028, 0.028, 0x0a0806, { seg: 6 }); } e(0, y0 * 0.8, D * 0.95, W * 0.2, 0.03, 0.04, c.d, { seg: 8 }); });
  for (const s of [-1, 1]) { const sh = [s * W * 0.7, y0 * 1.0, D * 0.7], el = [s * W * 1.1, y0 * 1.1, D * 1.1], wr = [s * W * 0.9, y0 * 0.9, D * 1.6];
    co(sh, el, 0.07, 0.06, c.a); co(el, wr, 0.06, 0.07, c.a); e(wr[0], wr[1], wr[2] + 0.12, 0.09, 0.07, 0.16, c.m || c.a, { seg: 10 }); co([wr[0], wr[1] + 0.02, wr[2] + 0.25], [wr[0] + s * 0.03, wr[1] + 0.02, wr[2] + 0.38], 0.05, 0.005, c.d); }
  for (let i = 0; i < 8; i++) { const s = (i & 1) ? -1 : 1, p = i >> 1, z = [0.45, 0.15, -0.15, -0.45][p] * D, X = q => [s * q[0], q[1], z + q[2]];
    A.part('leg' + i, [s * W * 0.8 * S, y0 * 0.9 * S, z * S], () => { const a = X([W * 0.85, y0 * 0.9, 0]), k = X([W + 0.3, y0 * 1.5, 0.03]), f = X([W + 0.5, 0.01, 0.06]); co(a, k, 0.03, 0.024, c.a); co(k, f, 0.024, 0.01, mix(c.a, c.d, 0.4)); e(k[0], k[1], k[2], 0.03, 0.03, 0.03, c.a, { seg: 6 }); }); }
  A.anchor('lead', [0, y0 * S, D * S]); A.anchor('headRoot', [0, y0 * S, D * 0.8 * S]); A.anchor('tailRoot', [0, y0 * S, -D * S]);
}

/* ---------------------------------------------------------------- the bays, the drylands and the Ring Sea (wave 3, 2026-10-13) */
const FA_WD_NWB = { biomes: ['nwbay'], koppen: ['Cfb', 'Csb'], aridity: ['humid', 'subhumid'], climate: ['temperate'] };
const FA_WD_SWB = { biomes: ['swbay'], koppen: ['Aw', 'Am'], aridity: ['subhumid'], climate: ['tropic'] };
const FA_WD_ABY = { biomes: ['eastabyss'], koppen: ['BWh', 'BSh'], aridity: ['arid', 'semiarid'], climate: ['tropic', 'temperate'] };
const FA_WD_SED = { biomes: ['sedesert'], koppen: ['BWh', 'BWk', 'BSh'], aridity: ['arid', 'semiarid'], climate: ['tropic', 'temperate'] };
const FA_WD_CRA = { biomes: ['crater-drylands'], koppen: ['BSk', 'BSh', 'Aw'], aridity: ['semiarid', 'subhumid'], climate: ['temperate', 'tropic'] };
const FA_WD_RSE = { biomes: ['ringsea'], koppen: ['Af', 'Am', 'Aw'], aridity: ['humid', 'subhumid'], climate: ['tropic', 'hypertropic'] };

/* the north-west bay */
faWdAnimal(Object.assign({}, FA_WD_NWB, { key: 'cliff-sheep', name: 'Cliff sheep', kind: faWdQuad, dim: [0.64, 1.67, 1.28], mass: 70, meat: 35, hide: 1, extra: { wool: { amount: 1.5, note: 'coarse and oily: the bay-folk\'s cloaks' } }, tags: { feeding: 'grazer', habitat: ['rock', 'ground'], locomotion: ['walks', 'runs', 'climbs'], temperament: 'wary' },
  note: 'a stocky shaggy sheep of the north-west bay\'s sea-cliffs, grazing the salt-sprayed turf on ledges no one else reaches', herd: 'flocks of thirty on a headland', life: [2, 12, 1, 150], speed: { walk: 1.0, run: 10 }, flee: 15,
  spec: { L: 1.0, bh: 0.26, bw: 0.2, legH: 0.5, nk: { len: 0.25, rise: 0.12 }, hd: { len: 0.3, hh: 0.11, hw: 0.09, sn: 0.5, drop: 0.07 }, tl: { kind: 'stub', len: 0.1, w: 0.04 }, ear: { kind: 'point', s: 0.8 }, hn: { kind: 'curl', s: 1.1 }, lt: 0.045, eyeC: 0xc8a030 },
  variants: [['cream', { a: 0xd8ccb0, b: 0xece4d0, d: 0x6a5a40, h: 0xb8a878, f: 0x2a2018 }], ['grey', { a: 0x8a867c, b: 0xc8c4b8, d: 0x3a3830, h: 0x9a8a68, f: 0x2a2018 }], ['dark', { a: 0x4a3c30, b: 0x7a6a58, d: 0x1a1410, h: 0x8a7a58, f: 0x1a1410 }]] }));
faWdAnimal(Object.assign({}, FA_WD_NWB, { key: 'marsh-deer', name: 'Marsh deer', kind: faWdQuad, dim: [0.70, 2.28, 2.42], mass: 120, meat: 60, hide: 1.6, tags: { feeding: 'browser', riparian: 'both', habitat: ['marsh', 'shallows', 'ground'], locomotion: ['walks', 'runs', 'swims'], temperament: 'skittish' },
  note: 'a long-legged, big-hooved deer of the north-west bay\'s reed marshes, wading and swimming between the islets; the stags carry broad forked antlers', herd: 'groups of ten on the reedbeds', life: [2, 14, 1, 250], speed: { walk: 1.1, run: 12 }, flee: 20,
  spec: { L: 1.3, bh: 0.28, bw: 0.18, legH: 0.8, nk: { len: 0.4, rise: 0.3 }, hd: { len: 0.4, hh: 0.12, hw: 0.09, sn: 0.5, drop: 0.1 }, tl: { kind: 'stub', len: 0.15, w: 0.05 }, ear: { kind: 'round', s: 1.2 }, hn: { kind: 'antlers', s: 1.2 }, lt: 0.04, eyeC: 0x2a1c10 },
  variants: [['russet', { a: 0x9a5a30, b: 0xd8b890, d: 0x4a2a14, h: 0xd0c098, f: 0x2a2018 }], ['grey-brown', { a: 0x7a6a58, b: 0xc8b8a0, d: 0x3a3028, h: 0xd0c098, f: 0x2a2018 }]] }));
faWdAnimal(Object.assign({}, FA_WD_NWB, { key: 'shore-bear', name: 'Shore bear', kind: faWdQuad, dim: [1.0, 2.6, 1.5], mass: 450, meat: 160, hide: 3.5, tags: { diet: 'omnivore', feeding: 'predator', riparian: 'both', habitat: ['ground', 'shallows', 'rock'], locomotion: ['walks', 'runs', 'swims'], temperament: 'defensive', activity: 'cathemeral' }, sch: 'hunt',
  note: 'a big brown bear of the north-west bay shore, fishing the salmon runs from the shallows, raiding the seal rookeries and digging clams on the flats', herd: 'alone; sows with cubs', life: [5, 28, 2, 220], speed: { walk: 1.2, run: 12 }, aggr: 0.6, flee: 6, grazePitch: 0.5,
  spec: { L: 1.7, bh: 0.4, bw: 0.32, legH: 0.55, hump: 0.12, nk: { len: 0.22, rise: 0.05 }, hd: { len: 0.4, hh: 0.17, hw: 0.14, sn: 0.55, drop: 0.07 }, tl: { kind: 'stub', len: 0.1, w: 0.05 }, ear: { kind: 'round', s: 0.9 }, lt: 0.1, foot: 'claw', eyeC: 0x1a1008 },
  variants: [['brown', { a: 0x5a3a24, b: 0x7a5a3c, d: 0x2a1a10, f: 0x1a1210 }], ['blond', { a: 0x9a7a4a, b: 0xb89a68, d: 0x4a3418, f: 0x2a1c10 }], ['dark', { a: 0x2a2018, b: 0x4a3a2c, d: 0x120c08, f: 0x0a0806 }]] }));

/* the south-west bay's second grazer */
faWdAnimal(Object.assign({}, FA_WD_SWB, { key: 'dune-hartebeest', name: 'Dune hartebeest', kind: faWdQuad, dim: [0.60, 3.16, 1.81], mass: 160, meat: 80, hide: 1.8, tags: { feeding: 'grazer', habitat: ['ground'], temperament: 'wary' },
  note: 'a long-faced, high-shouldered antelope of the south-west bay\'s dune savanna, running in huge herds and sentinelled by a bull on a termite mound', herd: 'herds of two hundred', life: [3, 16, 1, 240], speed: { walk: 1.4, run: 18 }, flee: 25,
  spec: { L: 1.5, bh: 0.28, bw: 0.19, legH: 0.8, hump: 0.08, nk: { len: 0.35, rise: 0.2 }, hd: { len: 0.55, hh: 0.14, hw: 0.09, sn: 0.5, drop: 0.12 }, tl: { kind: 'whip', len: 0.5, w: 0.025 }, ear: { kind: 'point', s: 1.1 }, hn: { kind: 'curl', s: 0.8 }, lt: 0.045, eyeC: 0x2a1c10, pat: (z, a) => (z < -0.4 && Math.cos(a) > -0.3 ? 0xd8b078 : null) },
  variants: [['tan', { a: 0xb8884a, b: 0xe8d8b8, d: 0x6a4a28, h: 0x3a3028, f: 0x2a2018 }], ['red', { a: 0x9a5a30, b: 0xe0c8a0, d: 0x4a2a14, h: 0x3a3028, f: 0x2a2018 }], ['pale', { a: 0xd0b888, b: 0xf0e8d0, d: 0x8a6a40, h: 0x3a3028, f: 0x2a2018 }]] }));

/* the eastern abyss */
faWdAnimal(Object.assign({}, FA_WD_ABY, { key: 'abyssal-saiga', name: 'Abyssal saiga', kind: faWdQuad, dim: [0.40, 1.48, 1.28], mass: 40, meat: 20, hide: 0.7, tags: { feeding: 'grazer', habitat: ['ground'], temperament: 'skittish' },
  note: 'a pale, goofy-nosed antelope of the eastern abyss flats, its great hanging snout filtering the dust and warming the cold air; it migrates in thousands', herd: 'herds of a thousand', life: [1, 10, 2, 140], speed: { walk: 1.3, run: 17 }, flee: 30,
  spec: { L: 0.9, bh: 0.2, bw: 0.14, legH: 0.55, nk: { len: 0.2, rise: 0.12 }, hd: { len: 0.3, hh: 0.11, hw: 0.08, sn: 1.0, drop: 0.1 }, tl: { kind: 'stub', len: 0.07, w: 0.03 }, ear: { kind: 'point', s: 0.7 }, hn: { kind: 'straight', s: 0.6 }, lt: 0.035, eyeC: 0x2a1c10 },
  variants: [['sandy', { a: 0xc8b088, b: 0xf0e8d8, d: 0x7a6040, h: 0x8a7a50, f: 0x2a2018 }], ['pale', { a: 0xd8cca8, b: 0xf6f0e4, d: 0x9a8a68, h: 0x8a7a50, f: 0x2a2018 }]] }));
faWdAnimal(Object.assign({}, FA_WD_ABY, { key: 'brine-flat-onager', name: 'Brine-flat onager', kind: faWdQuad, dim: [0.60, 2.90, 1.89], mass: 260, meat: 110, hide: 1.8, tags: { feeding: 'grazer', habitat: ['ground'], temperament: 'wary' },
  note: 'a fast, salt-tolerant wild ass of the abyss\'s brine flats, digging water holes with its hooves and drinking brackish seeps', herd: 'bands of twenty, a stallion with his mares', life: [3, 25, 1, 330], speed: { walk: 1.4, run: 18 }, flee: 30, aggr: 0.2,
  spec: { L: 1.5, bh: 0.28, bw: 0.19, legH: 0.8, nk: { len: 0.38, rise: 0.28 }, hd: { len: 0.44, hh: 0.13, hw: 0.1, sn: 0.5, drop: 0.11 }, tl: { kind: 'whip', len: 0.5, w: 0.025 }, ear: { kind: 'long', s: 1.1 }, lt: 0.042, eyeC: 0x2a1c10, pat: (z, a) => (Math.cos(a) > 0.92 ? 0x5a4a38 : (Math.cos(a) < -0.25 ? 0xf0ead8 : null)) },
  variants: [['isabelline', { a: 0xc8a878, b: 0xf0ead8, d: 0x6a5238, f: 0x2a2018 }], ['grey', { a: 0xa8a090, b: 0xece6d8, d: 0x5a5448, f: 0x2a2018 }]] }));
faWdAnimal(Object.assign({}, FA_WD_ABY, { key: 'abyss-hyena', name: 'Abyss hyena', kind: faWdQuad, dim: [0.50, 2.17, 1.26], mass: 65, meat: 20, hide: 1, tags: { diet: 'carnivore', feeding: 'predator', temperament: 'aggressive', activity: 'nocturnal' }, sch: 'hunt',
  note: 'a heavy-shouldered, laughing hunter-scavenger of the eastern abyss, crushing bone with its jaws; clans hunt the saiga by relay at night and drive off lions', herd: 'a clan of twelve', life: [2, 20, 3, 110], speed: { walk: 1.3, run: 15 }, aggr: 0.7, flee: 5, grazePitch: 0.3,
  spec: { L: 1.2, bh: 0.26, bw: 0.17, legH: 0.55, hump: 0.12, nk: { len: 0.25, rise: 0.0 }, hd: { len: 0.35, hh: 0.12, hw: 0.11, sn: 0.65, drop: 0.08 }, tl: { kind: 'brush', len: 0.35, w: 0.08 }, ear: { kind: 'round', s: 1.3 }, lt: 0.045, foot: 'paw', eyeC: 0x2a1c10, pat: FA_WD_NOISE(0, 0x2a2018, 8) },
  variants: [['spotted tawny', { a: 0xb09868, b: 0xd8c8a0, d: 0x2a2018, f: 0x2a2018 }], ['grey', { a: 0x8a867a, b: 0xb8b4a4, d: 0x2a2824, f: 0x2a2824 }]] }));
faWdAnimal(Object.assign({}, FA_WD_ABY, { key: 'giant-brine-crab', name: 'Giant brine crab', kind: faWdCrab, legs: 8, dim: [2.2, 1.8, 0.5], mass: 70, meat: 25, hide: 0, extra: { chitin: { amount: 6, note: 'the carapace: shield and bowl' } }, tags: { riparian: 'riparian', diet: 'omnivore', feeding: 'detritivore', habitat: ['shallows', 'water', 'ground'], locomotion: ['walks', 'swims'], temperament: 'defensive', activity: 'nocturnal' }, sch: 'swim', gait: { type: 'octopod', freq: 1.4, stride: 0.2 },
  note: 'a table-sized white-and-rust crab of the abyss\'s salt lakes, grazing the brine algae and the flamingos\' droppings; its claws crack a skull and it burrows into the salt crust', herd: 'a hundred on a shore', life: [4, 30, 4000, 30], speed: { walk: 0.5, run: 3 }, aggr: 0.4, flee: 3, data: { swim: { freq: 0.7, amp: 0.1, axis: 'x' } }, grazePitch: 0.1,
  spec: { W: 0.45, D: 0.4, y0: 0.2 },
  variants: [['rust and white', { a: 0xb8603a, b: 0xe8dcc8, m: 0xd8d0b8, d: 0x6a2a14 }], ['pale salt', { a: 0xd8d0c0, b: 0xf0ece0, m: 0xe8c8a0, d: 0x8a7a68 }], ['dark', { a: 0x5a3a30, b: 0xc8b8a0, m: 0x8a4a30, d: 0x2a1812 }]] }));

/* the eastern high desert */
faWdAnimal(Object.assign({}, FA_WD_SED, { key: 'desert-oryx', name: 'Desert oryx', kind: faWdQuad, dim: [0.60, 2.68, 2.06], mass: 170, meat: 85, hide: 1.8, tags: { feeding: 'grazer', habitat: ['ground'], temperament: 'wary' },
  note: 'a pale, long-horned antelope of the eastern high desert, going weeks without water, which it finds by the rains\' scent; it digs shade pits in the noon heat', herd: 'herds of twenty', life: [3, 20, 1, 260], speed: { walk: 1.2, run: 16 }, flee: 25, aggr: 0.3,
  spec: { L: 1.4, bh: 0.27, bw: 0.19, legH: 0.7, nk: { len: 0.3, rise: 0.2 }, hd: { len: 0.45, hh: 0.12, hw: 0.09, sn: 0.5, drop: 0.1 }, tl: { kind: 'whip', len: 0.45, w: 0.025 }, ear: { kind: 'point', s: 1.0 }, hn: { kind: 'straight', s: 1.9 }, lt: 0.04, eyeC: 0x2a1c10, hpat: (t, a) => (Math.abs(Math.cos(a)) < 0.4 && t > 0.35 ? 0x3a2a1c : 0xf0ead8) },
  variants: [['white', { a: 0xe8e0d0, b: 0xf6f0e4, d: 0x6a4a30, h: 0x2a2018, f: 0x2a2018 }], ['fawn', { a: 0xd0b890, b: 0xf0e8d8, d: 0x6a4a30, h: 0x2a2018, f: 0x2a2018 }]] }));
faWdAnimal(Object.assign({}, FA_WD_SED, { key: 'giant-oasis-terrapin', name: 'Giant oasis terrapin', kind: faWdQuad, dim: [1.0, 1.4, 0.55], mass: 120, meat: 40, hide: 1, hideNote: 'the shell: bowls and drums', tags: { riparian: 'riparian', diet: 'omnivore', feeding: 'mixed', habitat: ['water', 'shallows', 'ground'], locomotion: ['swims', 'walks'], temperament: 'docile', activity: 'diurnal' }, sch: 'swim', gait: { type: 'sprawl', freq: 0.7, stride: 0.2 },
  note: 'a big freshwater turtle of the eastern desert\'s oases and wadis; it basks on the rim of the pool, aestivates in the mud when it dries, and lives a century', herd: 'a dozen to a pool', life: [12, 100, 15, 70], speed: { walk: 0.2, run: 0.6 }, data: { swim: { freq: 0.6, amp: 0.15, axis: 'x' } }, grazePitch: 0.2,
  spec: { fam: 'scale', shell: true, stance: 'sprawl', L: 0.9, bh: 0.16, bw: 0.24, legH: 0.14, nk: { len: 0.2, rise: 0.02 }, hd: { len: 0.22, hh: 0.07, hw: 0.06, sn: 0.65, drop: 0.0 }, tl: { kind: 'stub', len: 0.1, w: 0.04 }, ear: { kind: 'none' }, lt: 0.06, foot: 'claw', eyeC: 0x1a1008 },
  variants: [['olive', { a: 0x6a7a48, b: 0xa8b078, d: 0x4a5a30, f: 0x2a3418 }], ['brown', { a: 0x7a6a48, b: 0xb0a070, d: 0x4a3c24, f: 0x2a2214 }]] }));

/* the crater drylands */
faWdAnimal(Object.assign({}, FA_WD_CRA, { key: 'burn-hawk', name: 'Burn-hawk', kind: FA_WD_BIRD, legs: 2, dim: [1.8, 1.1, 0.6], mass: 1.2, meat: 0.4, eggs: 3, sch: 'fly', tags: { diet: 'carnivore', feeding: 'predator', habitat: ['sky', 'ground', 'rock'], locomotion: ['flies', 'glides'], temperament: 'wary' },
  note: 'a rufous hawk of the crater drylands that follows the grass fires, taking the fleeing lizards and rodents at the flame\'s edge, and carrying embers in its talons to start new ones', herd: 'a pair, or a dozen at a burn', life: [3, 20, 3, 36], speed: { walk: 0.4, run: 1, fly: 15 }, gait: { type: 'flyer', freq: 2.2, stride: 0.1 }, data: { wings: 1, flap: Object.assign({}, FA_WD_FLAP, { freq: 2.2 }) },
  spec: { k: 1.0, bw: 0.85, tailL: 0.4, tailW: 0.06, beakL: 0.08, hook: 0.06, beakW: 0.03, span: 0.8, chord: 0.9 },
  variants: [['rufous', { body: 0xa8582a, belly: 0xe0c098, head: 0xc8884a, wing: 0x7a3a1c, tip: 0x1a100a, tail: 0xc8683a, beak: 0x2a2a2a, leg: 0xd8b040 }], ['dark', { body: 0x4a3028, belly: 0xa88868, head: 0x6a4a38, wing: 0x3a241c, tip: 0x120a08, tail: 0x8a4a2a, beak: 0x2a2a2a, leg: 0xd8b040 }]] }));
faWdAnimal(Object.assign({}, FA_WD_CRA, { key: 'hot-spring-axolotl', name: 'Hot-spring axolotl', kind: faWdQuad, dim: [0.50, 1.11, 0.33], mass: 3, meat: 1, tags: { riparian: 'riparian', diet: 'carnivore', feeding: 'insectivore', habitat: ['water', 'shallows'], locomotion: ['swims', 'walks'], temperament: 'docile', activity: 'cathemeral' }, sch: 'swim', gait: { type: 'sprawl', freq: 0.9, stride: 0.2 },
  note: 'a pale, feathery-gilled salamander that never leaves the warm crater springs, where it keeps its larval form for life; it is tame enough to be kept by the springs\' keepers', herd: 'dozens in a spring', life: [1, 15, 400, 14], speed: { walk: 0.2, run: 0.8 }, data: { swim: { freq: 0.8, amp: 0.25, axis: 'x' } }, grazePitch: 0.1,
  spec: { fam: 'skin', stance: 'sprawl', L: 0.5, bh: 0.07, bw: 0.09, legH: 0.05, nk: { len: 0.04, rise: 0.0 }, hd: { len: 0.16, hh: 0.06, hw: 0.085, sn: 0.8, drop: 0.0 }, tl: { kind: 'long', len: 0.4, w: 0.055 }, crest: 0.1, ear: { kind: 'none' }, lt: 0.02, foot: 'claw', eyeC: 0x1a1008 },
  variants: [['pink', { a: 0xe8b0b8, b: 0xf6d8d8, m: 0xe86a7a, d: 0xb86a78, f: 0xb86a78 }], ['white', { a: 0xf0ece4, b: 0xfaf6f0, m: 0xe89a9a, d: 0xc8b8b0, f: 0xc8b8b0 }], ['dark', { a: 0x4a3a30, b: 0x8a7a68, m: 0xb85a4a, d: 0x2a2018, f: 0x2a2018 }]] }));

/* the Ring Sea */
faWdAnimal(Object.assign({}, FA_WD_RSE, { key: 'isle-tortoise', name: 'Isle tortoise', kind: faWdQuad, dim: [1.40, 2.35, 1.09], mass: 450, meat: 140, hide: 2, hideNote: 'the shell: boats\' fenders, bowls, roofing', tags: { feeding: 'grazer', habitat: ['ground', 'rock'], locomotion: ['walks'], temperament: 'docile' },
  note: 'a vast, high-domed tortoise of the Ring Sea\'s isles, cropping the island scrub; it can go a year without water and lives past two centuries', herd: 'a few to a valley', life: [25, 200, 15, 150], speed: { walk: 0.2, run: 0.6 }, flee: 2,
  spec: { fam: 'scale', shell: true, L: 1.6, bh: 0.3, bw: 0.4, legH: 0.28, nk: { len: 0.3, rise: 0.12 }, hd: { len: 0.3, hh: 0.1, hw: 0.08, sn: 0.65, drop: 0.0 }, tl: { kind: 'stub', len: 0.12, w: 0.06 }, ear: { kind: 'none' }, lt: 0.1, foot: 'claw', eyeC: 0x1a1008 },
  variants: [['olive-brown', { a: 0x8a8460, b: 0xaaa480, d: 0x5a5238, f: 0x3a3624 }], ['black', { a: 0x4a4a42, b: 0x6a6a5c, d: 0x24241e, f: 0x1a1a16 }], ['tan', { a: 0xa89a68, b: 0xc8ba88, d: 0x7a6e44, f: 0x4a4228 }]] }));
faWdAnimal(Object.assign({}, FA_WD_RSE, { key: 'shore-iguana', name: 'Shore iguana', kind: faWdQuad, dim: [0.8, 2.0, 0.55], mass: 25, meat: 8, hide: 0.5, tags: { riparian: 'both', feeding: 'grazer', habitat: ['rock', 'shallows', 'ground'], locomotion: ['walks', 'swims'], temperament: 'docile' }, sch: 'swim', gait: { type: 'sprawl', freq: 1.0, stride: 0.4 },
  note: 'a big spiny-crested sea-grazing iguana of the Ring Sea shore rocks; it dives for seaweed, sneezes salt, and sprawls in black heaps on the sun-warmed lava', herd: 'heaps of a hundred on a headland', life: [4, 25, 3, 75], speed: { walk: 0.5, run: 3 }, data: { swim: { freq: 0.9, amp: 0.2, axis: 'x' } }, grazePitch: 0.3,
  spec: { fam: 'scale', stance: 'sprawl', L: 0.9, bh: 0.11, bw: 0.12, legH: 0.12, nk: { len: 0.1, rise: 0.02 }, hd: { len: 0.2, hh: 0.07, hw: 0.07, sn: 0.65, drop: 0.0 }, crest: 0.07, tl: { kind: 'long', len: 0.85, w: 0.07 }, ear: { kind: 'none' }, lt: 0.035, foot: 'claw', eyeC: 0xe88a1a },
  variants: [['black', { a: 0x2a2826, b: 0x4a4644, m: 0xc8c0b0, d: 0x1a1816, f: 0x1a1816 }], ['red-flecked', { a: 0x3a3228, b: 0x5a4a3a, m: 0xc84a3a, d: 0x1a1410, f: 0x1a1410 }], ['green', { a: 0x4a5a3a, b: 0x7a8a5a, m: 0xe8e0a0, d: 0x2a3420, f: 0x2a3420 }]] }));
faWdAnimal(Object.assign({}, FA_WD_RSE, { key: 'tide-fox', name: 'Tide fox', kind: faWdQuad, dim: [0.40, 1.50, 0.76], mass: 9, meat: 3, hide: 0.3, tags: { diet: 'omnivore', feeding: 'scavenger', riparian: 'both', habitat: ['shallows', 'ground', 'rock'], locomotion: ['walks', 'runs', 'swims'], temperament: 'wary', activity: 'cathemeral' }, sch: 'hunt',
  note: 'a small, rangy shore fox of the Ring Sea isles that works the tide-line for crabs, stranded fish and nesting seabirds, and swims between islets', herd: 'a pair', life: [1, 10, 4, 52], speed: { walk: 1.0, run: 10 }, flee: 8, grazePitch: 0.3,
  spec: { L: 0.7, bh: 0.12, bw: 0.09, legH: 0.3, nk: { len: 0.13, rise: 0.07 }, hd: { len: 0.22, hh: 0.065, hw: 0.055, sn: 0.4, drop: 0.03 }, tl: { kind: 'brush', len: 0.45, w: 0.07 }, ear: { kind: 'point', s: 1.2 }, lt: 0.025, foot: 'paw', eyeC: 0xe8c040, pat: (z, a) => (Math.cos(a) < -0.3 ? 0xf0e8d8 : null) },
  variants: [['sand', { a: 0xc8a870, b: 0xf0e8d8, d: 0x3a2a1c, f: 0x3a2a1c }], ['grey', { a: 0x8a8a84, b: 0xe8e4dc, d: 0x2a2a28, f: 0x2a2a28 }]] }));
faWdAnimal(Object.assign({}, FA_WD_RSE, { key: 'ring-shark', name: 'Ring shark', kind: faWdFish, legs: 0, dim: [1.4, 4.6, 1.2], mass: 600, meat: 200, hide: 3, tags: { riparian: 'riparian', habitat: ['water', 'deep water'], locomotion: ['swims'], diet: 'carnivore', feeding: 'predator', temperament: 'aggressive', activity: 'cathemeral' }, sch: 'swim',
  note: 'the Ring Sea\'s great ringed shark, banded across the back, hunting the sea lions\' rafts and the shoals along the reef-edge and the shipping lanes', herd: 'alone, or a loose party at a whale carcass', life: [12, 50, 8, 330], speed: { walk: 0.8, run: 5 }, gait: { type: 'swimmer', freq: 0.5, stride: 0 }, data: { swim: { freq: 0.5, amp: 0.3 } }, aggr: 0.7, flee: 8, grazePitch: 0,
  spec: { L: 3.6, hh: 0.4, hw: 0.32, fin: 0.7, fork: 0.7, tailH: 1.2, pat: (t, a) => (Math.cos(a) > 0 && Math.sin(t * 40) > 0.5 ? 0x2a3a48 : null) },
  variants: [['slate, ringed', { a: 0x5a6a78, b: 0xe8ecec, m: 0x6a7a88, d: 0x3a4a58 }], ['dark', { a: 0x3a4650, b: 0xd0d8d8, m: 0x4a5660, d: 0x1a2630 }]] }));
faWdAnimal(Object.assign({}, FA_WD_RSE, { key: 'ring-whale', name: 'Ring whale', kind: faWdFish, legs: 0, dim: [5.39, 10.00, 3.00], mass: 30000, meat: 12000, hide: 40, extra: { horn: { amount: 600, note: 'baleen: ribs, springs and the island-folk\'s tools' } }, tags: { riparian: 'riparian', habitat: ['water', 'deep water'], locomotion: ['swims'], diet: 'carnivore', feeding: 'filter feeder', temperament: 'docile', activity: 'diurnal' }, sch: 'swim',
  note: 'a great filter-feeding whale that circles the Ring Sea with the seasons, sieving the krill blooms; the islanders sing it in and the flukes beat the swell', herd: 'pods of five to ten, a calf in each', life: [10, 80, 1, 340], speed: { walk: 1.5, run: 6 }, gait: { type: 'swimmer', freq: 0.18, stride: 0 }, data: { swim: { freq: 0.18, amp: 0.2, axis: 'x' } }, flee: 20, grazePitch: 0,
  spec: { L: 9.0, hh: 1.2, hw: 1.15, fin: 0.1, fluke: true, fork: 0, pat: (t, a) => (Math.cos(a) < -0.2 && Math.sin(t * 60) > 0.2 ? 0xe8e8e0 : null) },
  variants: [['blue-grey', { a: 0x4a5a6a, b: 0xc8d0d4, m: 0x5a6a78, d: 0x2a3a48 }], ['dark', { a: 0x2a3440, b: 0x8a949a, m: 0x3a4650, d: 0x161e28 }]] }));

/* a giant honeybee: a furred, banded body, two pairs of glass wings, six legs (the hyperjungle's apiaries) */
function faWdBee(A, o) {
  const S = A.S, c = o.c, mix = faWdM, k = faHiKit(A, S), yb = 0.2;
  k.el(0, yb, 0.06, .07, .07, .1, mix(c.a, c.d, 0.2), { seg: 12 });
  k.rows([[0, yb - .01, -.04, .03, .03], [0, yb - .03, -.14, .075, .07], [0, yb - .05, -.3, .075, .07], [0, yb - .07, -.45, .015, .015]], 14, 12, null, { round: [0.1, 0.1], colf: (t, a) => (Math.sin(t * 22) > 0.2 ? c.d : c.a) });
  A.part('head', k.Q([0, yb, .14]), () => { k.el(0, yb, .21, .06, .055, .05, c.d, { seg: 10 }); for (const s of [-1, 1]) { k.el(s * .05, yb + .01, .22, .025, .035, .03, 0x1a1008, { seg: 8 }); k.co([s * .02, yb + .05, .25], [s * .06, yb + .16, .38], .004, .0015, c.d, 4); } k.co([0, yb - .03, .25], [0, yb - .06, .32], .01, .004, c.d, 4); });
  const wcol = (u, v) => mix(0xe8e4d0, c.a, 0.12 * (1 - u));
  for (const s of [1, -1]) { A.part(s > 0 ? 'wingL' : 'wingR', k.Q([s * .05, yb + .07, .08]), () => faHiWing(A, s, .05 * S, (yb + .07) * S, .08 * S, .45 * S, .15 * S, .2, wcol, .06)); A.part(s > 0 ? 'wing2L' : 'wing2R', k.Q([s * .05, yb + .06, .0]), () => faHiWing(A, s, .05 * S, (yb + .06) * S, .0, .32 * S, .1 * S, .2, wcol, .05)); }
  const spec = [{ z: .12, kn: [.1, .0, .1], ft: [.14, -.18, .18] }, { z: .06, kn: [.12, .0, .04], ft: [.17, -.18, .06] }, { z: -.0, kn: [.1, .0, -.1], ft: [.13, -.18, -.2] }];
  for (let i = 0; i < 6; i++) { const s = (i & 1) ? -1 : 1, g = spec[i >> 1], root = [s * .04, yb - .06, g.z]; A.part('leg' + i, k.Q(root), () => k.leg([root, [s * g.kn[0], yb - .05, g.z + g.kn[2]], [s * g.ft[0], .0, g.z + g.ft[2]]], [.014, .01, .005], c.d, .02)); }
  A.anchor('lead', k.Q([0, yb, .3])); A.anchor('headRoot', k.Q([0, yb, .14])); A.anchor('tailRoot', k.Q([0, yb, -.4]));
}

/* ---------------------------------------------------------------- the rounding-out of the domestic stock (2026-10-13) */
const FA_WD_DT = { biomes: ['nwlowlands', 'nhighlands', 'nwbay', 'swbay'], koppen: ['Cfb', 'Cfa', 'Dfb'], aridity: ['subhumid', 'humid'], climate: ['temperate', 'cold'] };
const FA_WD_DD = { biomes: ['sedesert', 'eastabyss', 'crater-drylands', 'ebadlands'], koppen: ['BWh', 'BSh', 'BSk', 'BWk'], aridity: ['arid', 'semiarid'], climate: ['tropic', 'temperate'] };
const FA_WD_DH = { biomes: ['xanadu', 'ehighlands', 'shighlands', 'nhighlands'], koppen: ['ET', 'Dfc', 'BSk', 'Cfb'], aridity: ['semiarid', 'subhumid'], climate: ['cold', 'temperate'] };
const FA_WD_DJ = { biomes: ['hyperjungle', 'swlowlands'], koppen: ['Af', 'Am'], aridity: ['humid'], climate: ['hypertropic', 'tropic'] };
faWdAnimal(Object.assign({}, FA_WD_DD, { dom: true, key: 'donkey', name: 'Donkey', kind: faWdQuad, dim: [0.50, 2.52, 1.79], mass: 220, extra: { milk: { amount: 1, note: 'thin and sweet, kept for children and the sick' } }, meat: 90, hide: 1.4, traits: { rideable: true, draught: true, milkable: true }, tags: { feeding: 'grazer', temperament: 'docile' },
  note: 'the pack-animal of the dry country: small, patient, sure-footed, and loud; it carries a hundred kilos all day on scrub', herd: 'one to a household, strings of ten on a caravan', life: [3, 35, 1, 365], speed: { walk: 1.2, run: 10 }, flee: 8, aggr: 0.1,
  spec: { L: 1.2, bh: 0.26, bw: 0.18, legH: 0.7, nk: { len: 0.35, rise: 0.22 }, hd: { len: 0.4, hh: 0.13, hw: 0.1, sn: 0.55, drop: 0.12 }, tl: { kind: 'whip', len: 0.5, w: 0.025 }, ear: { kind: 'long', s: 1.5 }, lt: 0.04, eyeC: 0x2a1c10, pat: (z, a) => (Math.cos(a) < -0.3 ? 0xe0d8cc : (Math.cos(a) > 0.92 ? 0x3a3028 : null)) },
  variants: [['grey', { a: 0x8a867c, b: 0xe0d8cc, d: 0x3a3630, f: 0x2a2620 }], ['brown', { a: 0x6a5238, b: 0xc8b898, d: 0x2a1c10, f: 0x2a2018 }], ['white', { a: 0xe0dcd0, b: 0xf4f0e6, d: 0x8a8070, f: 0x4a4438 }]] }));
faWdAnimal(Object.assign({}, FA_WD_DT, { dom: true, key: 'mule', name: 'Mule', kind: faWdQuad, dim: [0.60, 3.06, 2.04], mass: 400, meat: 160, hide: 2, traits: { rideable: true, draught: true }, tags: { feeding: 'grazer', temperament: 'wary' },
  note: 'the cross of a mare and a jack: stronger than a horse, tougher than a donkey, and sterile; the packers\' and the miller\'s animal', herd: 'a string of six at a mill or a pack-train', life: [4, 40, 1, 340], speed: { walk: 1.4, run: 12 }, flee: 8,
  spec: { L: 1.5, bh: 0.3, bw: 0.2, legH: 0.85, nk: { len: 0.42, rise: 0.3 }, hd: { len: 0.46, hh: 0.14, hw: 0.1, sn: 0.5, drop: 0.12 }, tl: { kind: 'whip', len: 0.6, w: 0.03 }, ear: { kind: 'long', s: 1.3 }, lt: 0.048, eyeC: 0x2a1c10 },
  variants: [['bay', { a: 0x6a4a30, b: 0x8a6a48, d: 0x2a1c10, f: 0x1c1814 }], ['grey', { a: 0x8a8880, b: 0xb0aea4, d: 0x4a4840, f: 0x2a2820 }], ['black', { a: 0x2a2624, b: 0x4a4440, d: 0x121010, f: 0x0e0c0a }]] }));
faWdAnimal(Object.assign({}, FA_WD_DT, { dom: true, key: 'goose', name: 'Goose', kind: faWdQuad, legs: 2, dim: [0.35, 1.07, 0.94], mass: 5, meat: 2.5, eggs: 40, extra: { feathers: { amount: 0.15, note: 'down and quills: bedding and pens' } }, tags: { feeding: 'grazer', riparian: 'both', habitat: ['pen', 'ground', 'shallows'], locomotion: ['walks', 'swims'], temperament: 'defensive' },
  note: 'the farm\'s watch-bird, a long-necked grey or white goose that grazes the commons, hisses at strangers and gives down, eggs and a Christmas dinner', herd: 'a gaggle of twelve', life: [1, 20, 8, 30], speed: { walk: 0.8, run: 3 }, aggr: 0.4, gait: { type: 'biped', freq: 2.0, stride: 0.2 },
  spec: { fam: 'feather', biped: true, L: 0.5, bh: 0.13, bw: 0.1, legH: 0.28, nkw: 0.4, nk: { len: 0.14, rise: 0.38 }, hd: { len: 0.16, hh: 0.04, hw: 0.035, sn: 0.65, drop: 0.015 }, bill: true, tl: { kind: 'stub', len: 0.12, w: 0.05 }, ear: { kind: 'none' }, lt: 0.015, eyeC: 0x1a1008, footC: 0xd88a2a, c: null },
  variants: [['white', { a: 0xf0eee8, b: 0xfaf8f4, m: 0xe88a2a, d: 0xd8d4c8, h: 0xe88a2a, f: 0xe88a2a }], ['grey', { a: 0x8a8a84, b: 0xc8c8c0, m: 0xd88a2a, d: 0x5a5a54, h: 0xd88a2a, f: 0xd88a2a }], ['brown', { a: 0x7a6a56, b: 0xb8a88c, m: 0xc86a1a, d: 0x4a3c2c, h: 0xc86a1a, f: 0xc86a1a }]] }));
faWdAnimal(Object.assign({}, FA_WD_DT, { dom: true, key: 'turkey', name: 'Turkey', kind: faWdQuad, legs: 2, dim: [0.5, 1.0, 0.8], mass: 9, meat: 5, eggs: 60, tags: { diet: 'omnivore', feeding: 'mixed', habitat: ['pen', 'ground'], temperament: 'wary' },
  note: 'a big, bronze, bare-headed fowl of the farmyard, fattened for the feast; the cock fans his tail and gobbles', herd: 'a flock of twenty', life: [1, 10, 12, 28], speed: { walk: 0.8, run: 4 }, gait: { type: 'biped', freq: 2.0, stride: 0.2 },
  spec: { fam: 'feather', biped: true, L: 0.6, bh: 0.2, bw: 0.14, legH: 0.3, nkw: 0.5, nk: { len: 0.1, rise: 0.22 }, hd: { len: 0.1, hh: 0.035, hw: 0.03, sn: 0.7, drop: 0.015 }, tl: { kind: 'brush', len: 0.3, w: 0.18 }, ear: { kind: 'none' }, lt: 0.02, eyeC: 0x1a1008, footC: 0xc88a6a, hpat: () => 0xc83a2a, c: null },
  variants: [['bronze', { a: 0x5a3a20, b: 0x7a5a38, d: 0x2a1c10, f: 0xc88a6a }], ['white', { a: 0xf0eee8, b: 0xfaf8f4, d: 0xd8d4c8, f: 0xe8a888 }], ['black', { a: 0x1c1a1c, b: 0x2e2c30, d: 0x0a0a0c, f: 0xc88a6a }]] }));
faWdAnimal(Object.assign({}, FA_WD_DT, { dom: true, key: 'rabbit', name: 'Rabbit', kind: faWdQuad, dim: [0.20, 0.56, 0.56], mass: 2.5, meat: 1.2, hide: 0.1, traits: {}, tags: { feeding: 'grazer', habitat: ['pen', 'ground', 'burrow'], locomotion: ['walks', 'runs', 'leaps'], temperament: 'skittish' },
  note: 'the hutch rabbit: bred for meat and fur, a doe litters six times a year; every cottage keeps a hutch', herd: 'a hutch of eight', life: [0.5, 8, 7, 31], speed: { walk: 0.4, run: 6 }, flee: 4,
  spec: { L: 0.35, bh: 0.09, bw: 0.07, legH: 0.12, nk: { len: 0.05, rise: 0.03 }, hd: { len: 0.1, hh: 0.05, hw: 0.04, sn: 0.65, drop: 0.02 }, tl: { kind: 'brush', len: 0.06, w: 0.035 }, ear: { kind: 'long', s: 1.0 }, lt: 0.02, foot: 'paw', eyeC: 0x1a1008 },
  variants: [['brown', { a: 0x8a6a46, b: 0xe0d0b0, d: 0x4a3a28, f: 0x4a3a28 }], ['white', { a: 0xf0ece4, b: 0xfaf6ee, d: 0xd8d0c4, f: 0xd8d0c4 }], ['grey', { a: 0x8a8884, b: 0xc8c6c0, d: 0x4a4844, f: 0x4a4844 }]] }));
faWdAnimal(Object.assign({}, FA_WD_DH, { dom: true, key: 'alpaca', name: 'Alpaca', kind: faWdQuad, dim: [0.60, 1.95, 1.72], mass: 70, meat: 30, hide: 0.9, extra: { wool: { amount: 3, note: 'the finest, warmest fleece of the plateau, shorn each spring' } }, traits: { milkable: false }, tags: { feeding: 'grazer', temperament: 'docile' },
  note: 'the plateau herders\' fleece animal, a woolly, long-necked camelid kept in thousands on the cushion highlands; it spits at the rude', herd: 'flocks of a hundred with a herder and a dog', life: [2, 20, 1, 345], speed: { walk: 1.0, run: 9 }, flee: 8,
  spec: { L: 0.95, bh: 0.26, bw: 0.2, legH: 0.6, nk: { len: 0.42, rise: 0.42 }, hd: { len: 0.26, hh: 0.095, hw: 0.075, sn: 0.55, drop: 0.07 }, tl: { kind: 'brush', len: 0.2, w: 0.06 }, ear: { kind: 'point', s: 0.9 }, lt: 0.04, eyeC: 0x2a1c10, fam: 'shag' },
  variants: [['white', { a: 0xf0ece0, b: 0xf8f4ea, d: 0xc8c0a8, f: 0x4a3c2c }], ['fawn', { a: 0xb89468, b: 0xd8bc94, d: 0x6a4a30, f: 0x3a2a1c }], ['brown', { a: 0x5a3c28, b: 0x7a5a40, d: 0x2a1a10, f: 0x2a1a10 }], ['black', { a: 0x2a2624, b: 0x4a4440, d: 0x121010, f: 0x121010 }]] }));
faWdAnimal(Object.assign({}, FA_WD_DH, { dom: true, key: 'reindeer', name: 'Reindeer', kind: faWdQuad, dim: [1.00, 2.08, 2.20], mass: 120, meat: 60, hide: 1.6, extra: { horn: { amount: 3, note: 'antler: combs, handles, toggles' }, milk: { amount: 1.5, note: 'rich and fatty: cheese and the herders\' staple' } }, traits: { milkable: true, draught: true, rideable: true }, tags: { feeding: 'browser', temperament: 'docile', habitat: ['ground'] },
  note: 'the herded deer of the cold highlands: milked, ridden, hauling a sledge, and eaten; both sexes carry antlers, and the herds follow the lichen', herd: 'herds of two hundred under a herder\'s camp', life: [2, 15, 1, 230], speed: { walk: 1.2, run: 14 }, flee: 8,
  spec: { L: 1.25, bh: 0.28, bw: 0.2, legH: 0.6, nk: { len: 0.32, rise: 0.15 }, hd: { len: 0.38, hh: 0.12, hw: 0.09, sn: 0.55, drop: 0.08 }, tl: { kind: 'stub', len: 0.1, w: 0.05 }, ear: { kind: 'round', s: 1.0 }, hn: { kind: 'antlers', s: 1.4 }, lt: 0.05, eyeC: 0x2a1c10, pat: (z, a) => (Math.cos(a) < -0.2 ? 0xe8e0d0 : (z > 0.5 ? 0xe8e0d0 : null)) },
  variants: [['grey-brown, pale neck', { a: 0x7a6a58, b: 0xe8e0d0, d: 0x3a3028, h: 0xd8ccb0, f: 0x2a2018 }], ['dark', { a: 0x4a3c30, b: 0xb8a890, d: 0x1c1610, h: 0xc8bc9c, f: 0x1c1610 }], ['white', { a: 0xe8e4da, b: 0xf6f2e8, d: 0xa8a090, h: 0xd8ccb0, f: 0x4a4438 }]] }));
faWdAnimal(Object.assign({}, FA_WD_DD, { dom: true, key: 'bactrian-camel', name: 'Bactrian camel', kind: faWdQuad, dim: [0.9, 3.0, 2.3], mass: 600, meat: 250, hide: 3, extra: { milk: { amount: 5, note: 'a fatty, salty milk: the caravan\'s drink' }, wool: { amount: 5, note: 'the winter coat, combed each spring: tents and coats' }, hair: { amount: 5, note: 'combed hair' } }, traits: { milkable: true, rideable: true, draught: true }, tags: { feeding: 'browser', temperament: 'wary' },
  note: 'the two-humped caravan beast of the cold deserts: it drinks a bath at a time, carries two hundred kilos for weeks, and spits when crossed', herd: 'a caravan string of twenty', life: [5, 40, 1, 400], speed: { walk: 1.2, run: 10 }, flee: 10, aggr: 0.2,
  spec: { L: 1.8, bh: 0.38, bw: 0.28, legH: 1.0, humps: [[-0.18, 0.22], [0.12, 0.22]], nk: { len: 0.6, rise: 0.5 }, hd: { len: 0.4, hh: 0.14, hw: 0.1, sn: 0.65, drop: 0.12 }, tl: { kind: 'brush', len: 0.5, w: 0.07 }, ear: { kind: 'round', s: 0.7 }, lt: 0.07, foot: 'paw', eyeC: 0x2a1c10, fam: 'shag' },
  variants: [['sandy', { a: 0xb8946a, b: 0xd8b890, d: 0x6a4a30, f: 0x4a3a28 }], ['dark brown', { a: 0x5a4030, b: 0x7a5a42, d: 0x2a1c12, f: 0x2a1c12 }], ['pale', { a: 0xd8c8a8, b: 0xe8dcc0, d: 0x9a8868, f: 0x6a5a40 }]] }));
faWdAnimal(Object.assign({}, FA_WD_DT, { dom: true, key: 'homing-pigeon', name: 'Homing pigeon', kind: FA_WD_BIRD, legs: 2, dim: [0.6, 0.4, 0.25], mass: 0.4, meat: 0.2, eggs: 12, sch: 'fly', tags: { feeding: 'mixed', diet: 'omnivore', habitat: ['pen', 'sky', 'ground'], locomotion: ['flies', 'walks'], temperament: 'skittish' },
  note: 'the message-carrier of the towns and the fleet: a loft-bred pigeon that finds its way home over hundreds of kilometres', herd: 'a loft of forty', life: [0.5, 12, 2, 18], speed: { walk: 0.3, run: 0.8, fly: 18 }, gait: { type: 'flyer', freq: 5, stride: 0.1 }, data: { wings: 1, flap: Object.assign({}, FA_WD_FLAP, { freq: 5, glide: 0.1 }) },
  spec: { k: 0.42, bw: 1.0, tailL: 0.2, tailW: 0.05, beakL: 0.05, hook: 0.02, beakW: 0.02, span: 0.65, chord: 0.8 },
  variants: [['blue-bar', { body: 0x8a92a0, belly: 0xa8aeb8, head: 0x4a5a6a, wing: 0x8a92a0, tip: 0x2a2e36, tail: 0x5a6070, beak: 0x2a2a2a, leg: 0xc86a6a }], ['white', { body: 0xf0f0ee, belly: 0xfaf8f6, head: 0xf0f0ee, wing: 0xe8e8e4, tip: 0xd0d0cc, tail: 0xe8e8e4, beak: 0xd8a888, leg: 0xe8908a }], ['red chequer', { body: 0x8a4a3a, belly: 0xa86a5a, head: 0x6a3a30, wing: 0x7a4034, tip: 0x3a1c18, tail: 0x5a2a22, beak: 0x2a2a2a, leg: 0xc86a6a }]] }));
faWdAnimal(Object.assign({}, FA_WD_DJ, { dom: true, key: 'giant-honeybee', name: 'Giant honeybee', kind: faWdBee, legs: 6, dim: [1.2, 1.0, 0.45], mass: 0.5, extra: { silk: { amount: 0.1, note: 'propolis and wax: candles and seals' }, meat: { amount: 0.3, note: 'honey, a litre a bee a year' } }, sch: 'fly', tags: { feeding: 'frugivore', diet: 'herbivore', habitat: ['canopy', 'pen', 'sky'], locomotion: ['flies', 'walks'], temperament: 'defensive' }, aggr: 0.3,
  note: 'a dog-sized honeybee kept in great clay-and-log apiaries in the hyperjungle and the Dalab lowlands, making a honey dark as molasses and a wax for seals and candles; the hives are tended in smoke', herd: 'a hive of two thousand', life: [0.3, 1, 1000, 21], speed: { walk: 0.1, run: 0.3, fly: 6 }, gait: { type: 'insect', freq: 8, stride: 0.04 }, data: { wings: 2, flap: { freq: 8, amp: 0.45, glide: 0 } },
  spec: {},
  variants: [['golden', { a: 0xe8b81a, d: 0x2a1c10 }], ['dark', { a: 0xb8801a, d: 0x1a1208 }], ['pale', { a: 0xf0d870, d: 0x4a3a20 }]] }));

/* ---------------------------------------------------------------- sea and lake fauna (2026-10-13)
   Four more water builders: a ray (flat wings, whip tail), a squid (mantle, fins, arms, two long feeding tentacles), a jellyfish (a bell and
   trailing tentacles) and an octopus (a mantle and eight arms that walk). The fish builder gained a snout/bill, barbels, a jaw and scutes. */
function faWdRay(A, o) {
  const S = A.S, c = o.c, mix = faWdM, Wd = o.W, C = o.C;
  const wing = (sd) => faHjPlate(A, 'sleek', (u, w) => { const a = 2 * u - 1, ch = C * Math.pow(Math.max(0, 1 - Math.pow(Math.abs(a), 1.7)), 0.7); return [a * Wd * S, (0.04 + 0.12 * (1 - Math.abs(a)) * (1 - w * 0.5)) * S * (sd), (C * 0.3 - w * ch) * S]; },
    (u, w) => [0.012 * S, 0.012 * S], 18, 10, (u, w, side) => (side > 0 ? (faNoise(u * 12, w * 12, 3) > 0.7 && o.spots ? o.spots : mix(c.a, c.d, 0.4 * Math.abs(2 * u - 1))) : c.b));
  A.part('body', [0, 0, 0], () => { wing(1); A.ellip('sleek', 0, 0.05 * S, 0.1 * S, 0.22 * S, 0.1 * S, C * 0.35 * S, c.a, { seg: 12 }); });
  A.part('head', [0, 0.05 * S, C * 0.3 * S], () => { for (const s of [-1, 1]) { A.cone('sleek', [s * 0.1 * S, 0.06 * S, C * 0.32 * S], [s * 0.18 * S, 0.04 * S, (C * 0.32 + 0.38) * S], 0.05 * S, 0.012 * S, c.a, 6); A.ellip('eye', s * 0.2 * S, 0.1 * S, C * 0.22 * S, 0.03 * S, 0.03 * S, 0.03 * S, 0x0a0806, { seg: 6 }); } });
  A.part('tail', [0, 0.04 * S, -C * 0.4 * S], () => A.cone('sleek', [0, 0.04 * S, -C * 0.4 * S], [0, 0.03 * S, (-C * 0.4 - o.T) * S], 0.05 * S, 0.006 * S, c.d, 6));
  A.anchor('lead', [0, 0.05 * S, C * 0.7 * S]); A.anchor('headRoot', [0, 0.05 * S, C * 0.3 * S]); A.anchor('tailRoot', [0, 0.04 * S, -C * 0.4 * S]);
}
function faWdSquid(A, o) {
  const S = A.S, c = o.c, mix = faWdM, L = o.L, R = rows => rows.map(r => r.map(x => x * S));
  faHjRows(A, 'sleek', R([[0, 0, -L * 0.5, .02 * L, .02 * L], [0, 0, -L * 0.3, .09 * L, .09 * L], [0, 0, -L * 0.05, .11 * L, .11 * L], [0, 0, L * 0.12, .09 * L, .09 * L]]), 12, 14, null, { round: [0.1, 0], colf: (t, a) => mix(c.a, c.b, faHjSm(0.2, -0.6, Math.cos(a))) });
  faHjPlate(A, 'membrane', (u, w) => { const a = 2 * u - 1; return [a * (0.09 + 0.22 * w) * L * S, 0, (-L * 0.5 + L * 0.3 * (1 - w) * (1 - Math.abs(a) * 0.3)) * S]; }, () => [0.004 * S, 0.004 * S], 8, 4, (u, w) => mix(c.a, c.m || c.d, w));
  A.part('head', [0, 0, L * 0.12 * S], () => {
    A.ellip('sleek', 0, 0, L * 0.18 * S, .08 * L * S, .08 * L * S, .06 * L * S, c.a, { seg: 10 });
    for (const s of [-1, 1]) A.ellip('eye', s * .075 * L * S, 0.01 * L * S, L * 0.18 * S, .04 * L * S, .04 * L * S, .04 * L * S, 0xe8e0c0, { seg: 8 });
    for (let k = 0; k < 8; k++) { const a = k / 8 * Math.PI * 2, x = Math.cos(a) * .05 * L, y = Math.sin(a) * .05 * L; faHjRows(A, 'sleek', R([[x, y, L * 0.22, .012 * L, .012 * L], [x * 1.4, y * 1.4 - .01 * L, L * 0.38, .01 * L, .01 * L], [x * 1.2, y * 1.2 - .02 * L, L * 0.52, .002 * L, .002 * L]]), 6, 6, mix(c.a, c.m || c.d, 0.4), { round: [0, 0.2] }); }
    for (const s of [-1, 1]) { faHjRows(A, 'sleek', R([[s * .02 * L, .02 * L, L * 0.22, .006 * L, .006 * L], [s * .05 * L, .03 * L, L * 0.55, .005 * L, .005 * L], [s * .03 * L, .02 * L, L * 0.85, .005 * L, .005 * L]]), 8, 5, c.d, {}); A.ellip('sleek', s * .03 * L * S, .02 * L * S, L * 0.88 * S, .02 * L * S, .02 * L * S, .05 * L * S, c.m || c.d, { seg: 8 }); }
  });
  A.part('tail', [0, 0, -L * 0.4 * S], () => A.cone('sleek', [0, 0, -L * 0.45 * S], [0, 0, -L * 0.5 * S], .01 * L * S, .002 * L * S, c.d, 4));
  A.anchor('lead', [0, 0, L * 0.5 * S]); A.anchor('headRoot', [0, 0, L * 0.12 * S]); A.anchor('tailRoot', [0, 0, -L * 0.5 * S]);
}
function faWdJelly(A, o) {
  const S = A.S, c = o.c, mix = faWdM, B = o.B;
  A.part('head', [0, 0, 0], () => { A.ellip('membrane', 0, 0.02 * S, 0, B * S, B * 0.6 * S, B * S, null, { seg: 18, colf: (x, y, z) => (y < -0.02 * S ? c.b : mix(c.a, c.m || c.a, 0.4 * faNoise(x * 6, y * 6, z * 6))) }); A.ellip(o.glow ? 'glow' : 'membrane', 0, -0.02 * S, 0, B * 0.4 * S, B * 0.3 * S, B * 0.4 * S, c.m || c.b, { seg: 10 }); });
  A.part('tail', [0, -0.05 * S, 0], () => { for (let k = 0; k < 14; k++) { const a = k / 14 * Math.PI * 2, r = B * 0.85, x = Math.cos(a) * r, z = Math.sin(a) * r; faHjRows(A, 'membrane', [[x, -0.04, z, .012, .012], [x * 0.9, -B * 1.4, z * 0.9, .008, .008], [x * 0.7, -B * 2.4, z * 0.7, .003, .003]].map(q => q.map(v => v * S)), 6, 5, mix(c.b, c.m || c.a, 0.5), { round: [0, 0.2] }); }
    for (let k = 0; k < 4; k++) { const a = k / 4 * Math.PI * 2 + 0.4, x = Math.cos(a) * B * 0.3, z = Math.sin(a) * B * 0.3; faHjRows(A, 'membrane', [[x, -0.04, z, .04, .01], [x, -B * 1.6, z, .035, .01], [x * 1.2, -B * 3.0, z * 1.2, .01, .004]].map(q => q.map(v => v * S)), 8, 6, mix(c.a, c.m || c.a, 0.3), { round: [0, 0.2] }); } });
  A.anchor('lead', [0, 0, B * S]); A.anchor('headRoot', [0, 0, 0]); A.anchor('tailRoot', [0, -B * S, 0]);
}
function faWdOcto(A, o) {
  const S = A.S, c = o.c, mix = faWdM, M = o.M, y0 = M * 0.6;
  A.ellip('skin', 0, y0 + M * 0.5, -M * 0.2, M * 0.7, M * 0.75, M * 0.9, null, { seg: 14, colf: (x, y, z) => mix(c.a, c.m || c.d, 0.5 * faNoise(x * 7, y * 7, z * 7)) });
  A.part('head', [0, y0 * S, M * 0.5 * S], () => { A.ellip('skin', 0, y0 * S, M * 0.5 * S, M * 0.6 * S, M * 0.5 * S, M * 0.5 * S, c.a, { seg: 12 }); for (const s of [-1, 1]) { A.ellip('eye', s * M * 0.45 * S, (y0 + M * 0.2) * S, M * 0.75 * S, M * 0.18 * S, M * 0.18 * S, M * 0.12 * S, 0xe8c070, { seg: 8 }); A.ellip('eye', s * M * 0.5 * S, (y0 + M * 0.2) * S, M * 0.82 * S, M * 0.06 * S, M * 0.12 * S, M * 0.03 * S, 0x0a0806, { seg: 6 }); } });
  for (let i = 0; i < 8; i++) { const s = (i & 1) ? -1 : 1, p = i >> 1, ang = [-0.5, -0.17, 0.17, 0.5][p] + (s > 0 ? 0 : 0), dz = [0.55, 0.2, -0.2, -0.55][p], base = [s * M * 0.4, y0 * 0.9, dz * M], reach = o.A;
    const pts = [base, [s * (M * 0.5 + reach * 0.35), y0 * 0.5, dz * M * 1.3], [s * (M * 0.6 + reach * 0.7), 0.05, dz * M * 2.0], [s * (M * 0.5 + reach * 0.95), 0.02, dz * M * 2.6 + (dz > 0 ? reach * 0.2 : -reach * 0.2)]];
    A.part('leg' + i, [base[0] * S, base[1] * S, base[2] * S], () => faHjRows(A, 'skin', pts.map((q, k) => [q[0] * S, q[1] * S, q[2] * S, M * 0.16 * (1 - k * 0.22) * S, M * 0.14 * (1 - k * 0.22) * S]), 10, 8, mix(c.a, c.m || c.d, 0.25), { round: [0, 0.25], colf: (t, a) => (Math.cos(a) < -0.4 ? c.b : mix(c.a, c.m || c.d, 0.3 * t)) })); }
  A.anchor('lead', [0, y0 * S, M * 0.9 * S]); A.anchor('headRoot', [0, y0 * S, M * 0.5 * S]); A.anchor('tailRoot', [0, y0 * S, -M * 0.8 * S]);
}
const FA_WD_SEA = { biomes: ['ringsea', 'swbay', 'nwbay'], koppen: ['Af', 'Am', 'Cfb'], aridity: ['humid'], climate: ['tropic', 'temperate'] };
const FA_WD_SEAT = { riparian: 'riparian', habitat: ['water', 'deep water'], locomotion: ['swims'], temperament: 'wary', diet: 'carnivore', feeding: 'predator' };
const FA_WD_SW = { gait: { type: 'swimmer', freq: 0.6, stride: 0 }, legs: 0, sch: 'swim', grazePitch: 0 };
faWdAnimal(Object.assign({}, FA_WD_SEA, FA_WD_SW, { key: 'ring-dolphin', name: 'Ring dolphin', kind: faWdFish, dim: [1.44, 2.80, 0.90], mass: 200, meat: 80, hide: 1.5, tags: Object.assign({}, FA_WD_SEAT, { temperament: 'docile', feeding: 'predator' }),
  note: 'a pale-bellied beaked dolphin of the Ring Sea, riding the bows of ships and herding the shoals on the reef edge; it clicks and whistles in pods of forty', herd: 'pods of forty', life: [8, 40, 1, 360], speed: { walk: 1.5, run: 9 }, data: { swim: { freq: 0.9, amp: 0.2, axis: 'x' } }, flee: 10, aggr: 0.1,
  spec: { L: 2.4, hh: 0.32, hw: 0.28, fin: 0.5, fluke: true, snout: 0.35, snoutC: 0x6a7a88 },
  variants: [['grey', { a: 0x6a7a88, b: 0xe0e6e8, m: 0x8a98a4, d: 0x3a4854 }], ['dark', { a: 0x3a4854, b: 0xc8d0d4, m: 0x5a6874, d: 0x1c2630 }], ['spotted', { a: 0x8a96a0, b: 0xf0f2f2, m: 0xa8b2ba, d: 0x4a5864 }]] }));
faWdAnimal(Object.assign({}, FA_WD_SEA, { key: 'giant-sea-turtle', name: 'Giant sea turtle', kind: faWdQuad, dim: [2.00, 2.40, 0.84], mass: 450, meat: 150, hide: 2, hideNote: 'the shell: roofing and shields', tags: { riparian: 'riparian', diet: 'omnivore', feeding: 'mixed', habitat: ['water', 'shallows', 'ground'], locomotion: ['swims', 'walks'], temperament: 'docile' }, sch: 'swim', gait: { type: 'sprawl', freq: 0.5, stride: 0.2 },
  note: 'a vast green turtle of the Ring Sea, cropping the sea-grass meadows and hauling out on the isles to lay a hundred eggs; it can sleep on the seabed for hours', herd: 'a dozen on a feeding meadow; hundreds nesting', life: [25, 80, 100, 60], speed: { walk: 0.3, run: 1 }, data: { swim: { freq: 0.5, amp: 0.2, axis: 'x' } }, grazePitch: 0.2,
  spec: { fam: 'scale', shell: true, stance: 'sprawl', flipper: 0.28, L: 1.5, bh: 0.2, bw: 0.45, legH: 0.3, nk: { len: 0.2, rise: 0.0 }, hd: { len: 0.3, hh: 0.1, hw: 0.09, sn: 0.65, drop: 0.0 }, tl: { kind: 'stub', len: 0.2, w: 0.06 }, ear: { kind: 'none' }, lt: 0.1, foot: 'claw', eyeC: 0x1a1008 },
  variants: [['olive', { a: 0x7a8a58, b: 0xc8c898, d: 0x4a5a30, f: 0x3a4a22 }], ['brown', { a: 0x7a6a48, b: 0xc8b888, d: 0x4a3c20, f: 0x3a2e18 }], ['dark', { a: 0x4a5048, b: 0x9a9c88, d: 0x262a24, f: 0x1a1e18 }]] }));
faWdAnimal(Object.assign({}, FA_WD_SEA, FA_WD_SW, { key: 'manta-ray', name: 'Manta ray', kind: faWdRay, dim: [4.6, 4.0, 0.5], mass: 1500, meat: 400, hide: 3, tags: Object.assign({}, FA_WD_SEAT, { diet: 'carnivore', feeding: 'filter feeder', temperament: 'docile' }),
  note: 'a great winged ray of the Ring Sea\'s reef channels, sieving plankton and flying through the water with slow wingbeats; it breaches and re-enters in the spring', herd: 'a dozen at a cleaning station', life: [8, 40, 1, 360], speed: { walk: 1.2, run: 5 }, data: { swim: { freq: 0.4, amp: 0.2, axis: 'x' } }, flee: 12, aggr: 0,
  spec: { W: 2.2, C: 1.6, T: 1.6, spots: 0xe8ece8 },
  variants: [['black', { a: 0x2a3036, b: 0xe8ecec, d: 0x161a1e }], ['slate', { a: 0x4a5864, b: 0xe0e4e4, d: 0x2a343e }], ['pied', { a: 0x1c2228, b: 0xf0f0ee, d: 0x10141a }]] }));
faWdAnimal(Object.assign({}, FA_WD_SEA, FA_WD_SW, { key: 'ring-squid', name: 'Giant ring squid', kind: faWdSquid, dim: [4.02, 9.30, 1.40], mass: 400, meat: 150, tags: Object.assign({}, FA_WD_SEAT, { habitat: ['deep water'], temperament: 'wary', activity: 'nocturnal' }),
  note: 'a big-eyed deep squid of the Ring Sea that rises to the surface at night to feed on the shoals, with two long clubbed feeding tentacles; it flashes red and white', herd: 'alone', life: [2, 6, 1000, 60], speed: { walk: 1.2, run: 8 }, data: { swim: { freq: 0.5, amp: 0.2, axis: 'x' } }, aggr: 0.3, flee: 10,
  spec: { L: 6.0 }, variants: [['red', { a: 0xb83a2a, b: 0xe8c8b8, m: 0x6a1a14, d: 0x7a2418 }], ['pale', { a: 0xd8b8a8, b: 0xf0e4d8, m: 0x8a5a48, d: 0xa8786a }]] }));
faWdAnimal(Object.assign({}, FA_WD_SEA, FA_WD_SW, { key: 'glass-jelly', name: 'Glass jellyfish', kind: faWdJelly, dim: [2.4, 2.4, 3.2], mass: 80, tags: Object.assign({}, FA_WD_SEAT, { diet: 'carnivore', feeding: 'filter feeder', temperament: 'docile' }),
  note: 'a metre-wide, near-transparent jellyfish that drifts in great blooms through the Ring Sea; its tentacles sting, and its bell glows green at night', herd: 'blooms of thousands', life: [0.5, 2, 1000, 20], speed: { walk: 0.3, run: 1 }, data: { swim: { freq: 0.3, amp: 0.1, axis: 'x' } }, flee: 4, aggr: 0.1,
  spec: { B: 0.6, glow: true }, variants: [['clear green', { a: 0x98e8c8, b: 0xd8f8e8, m: 0x58c8a0 }], ['blue', { a: 0x88b8f0, b: 0xd0e4f8, m: 0x4888d0 }], ['pink', { a: 0xf0b0c8, b: 0xf8e0ea, m: 0xd870a0 }]] }));
faWdAnimal(Object.assign({}, FA_WD_SEA, { key: 'reef-octopus', name: 'Reef octopus', kind: faWdOcto, legs: 8, dim: [2.8, 2.6, 0.7], mass: 40, meat: 14, tags: { riparian: 'riparian', diet: 'carnivore', feeding: 'predator', habitat: ['shallows', 'water', 'rock'], locomotion: ['swims', 'walks'], temperament: 'skittish', activity: 'nocturnal' }, sch: 'swim', gait: { type: 'octopod', freq: 0.8, stride: 0.2 },
  note: 'a big reef octopus of the Ring Sea, turning colour and squeezing through cracks; it hunts crabs at night and carries stones to wall its den', herd: 'alone', life: [1, 4, 40000, 50], speed: { walk: 0.4, run: 2 }, data: { swim: { freq: 0.5, amp: 0.1, axis: 'x' } }, grazePitch: 0.1,
  spec: { M: 0.4, A: 1.0 }, variants: [['rust', { a: 0xb85a3a, b: 0xe8c8b0, m: 0x7a2a1c, d: 0x6a2a1c }], ['mottled', { a: 0x8a7a58, b: 0xd8ccb0, m: 0x4a3c24, d: 0x4a3c24 }], ['blue ringed', { a: 0xd8c898, b: 0xf0e8cc, m: 0x2a58c8, d: 0x2a58c8 }]] }));
faWdAnimal(Object.assign({}, FA_WD_SEA, FA_WD_SW, { key: 'blue-marlin', name: 'Ring marlin', kind: faWdFish, dim: [1.16, 4.54, 1.00], mass: 300, meat: 140, tags: Object.assign({}, FA_WD_SEAT, { temperament: 'aggressive' }),
  note: 'a great bill-fish of the open Ring Sea, the fastest thing in the water; it spears into the shoals and runs, and the island-folk fish it for sport and meat', herd: 'alone', life: [4, 20, 100000, 365], speed: { walk: 2.0, run: 18 }, data: { swim: { freq: 1.0, amp: 0.25 } }, aggr: 0.5, flee: 10,
  spec: { L: 3.2, hh: 0.3, hw: 0.2, fin: 0.9, fork: 0.9, tailH: 1.3, snout: 0.9, snoutC: 0x2a3440, pat: (t, a) => (Math.cos(a) > 0.2 ? 0x2a4a78 : null) },
  variants: [['blue', { a: 0x2a4a78, b: 0xe0e8ec, m: 0x3a5a88, d: 0x1c2c48 }], ['silver', { a: 0x6a7a8a, b: 0xf0f2f4, m: 0x7a8a9a, d: 0x2a3848 }]] }));
faWdAnimal(Object.assign({}, FA_WD_SEA, FA_WD_SW, { key: 'banner-reef-fish', name: 'Banner reef fish', kind: faWdFish, dim: [0.2, 0.55, 0.3], mass: 1, meat: 0.4, tags: Object.assign({}, FA_WD_SEAT, { diet: 'omnivore', feeding: 'mixed', temperament: 'skittish', habitat: ['water', 'shallows'] }),
  note: 'a yard-long, deep-bodied reef fish with a trailing banner fin, banded in warning colours; it grazes the reef and nips the anemones', herd: 'schools of thirty', life: [1, 8, 5000, 3], speed: { walk: 0.6, run: 3 }, data: { swim: { freq: 1.4, amp: 0.3 } }, flee: 3, aggr: 0,
  spec: { L: 0.5, hh: 0.14, hw: 0.05, fin: 0.9, fork: 0.1, pat: (t, a) => (Math.sin(t * 22) > 0.4 ? 0x1a1a1a : null) },
  variants: [['gold and black', { a: 0xe8c02a, b: 0xf8f0c8, m: 0xe85a1a, d: 0xe8a81a }], ['blue and yellow', { a: 0x2a78c8, b: 0xf0e870, m: 0xf0d820, d: 0x1a4a8a }], ['red', { a: 0xd83a2a, b: 0xf0c8b0, m: 0xe8e0d0, d: 0x8a1c14 }]] }));
faWdAnimal(Object.assign({}, FA_WD_SEA, { key: 'ring-cormorant', name: 'Ring cormorant', kind: FA_WD_BIRD, legs: 2, dim: [1.4, 1.0, 0.5], mass: 2.5, meat: 1, eggs: 3, sch: 'fly', tags: { diet: 'carnivore', feeding: 'predator', riparian: 'both', habitat: ['water', 'rock', 'sky'], locomotion: ['flies', 'swims'], temperament: 'wary' },
  note: 'a black diving cormorant of the Ring Sea coasts and lakes, fishing underwater and drying its wings spread on the rocks; the islanders train it to fish', herd: 'colonies on a sea stack', life: [3, 20, 3, 28], speed: { walk: 0.4, run: 1, fly: 14 }, gait: { type: 'flyer', freq: 3.0, stride: 0.1 }, data: { wings: 1, flap: Object.assign({}, FA_WD_FLAP, { freq: 3.0, glide: 0.1 }) },
  spec: { k: 1.0, bw: 0.8, tailL: 0.3, tailW: 0.04, beakL: 0.14, hook: 0.06, beakW: 0.03, span: 0.7, chord: 0.8 },
  variants: [['black', { body: 0x1c2022, belly: 0x2a3034, head: 0x1c2022, wing: 0x2a3034, tip: 0x0e1012, tail: 0x1c2022, beak: 0xc8c0a0, leg: 0x2a2a2a }], ['white-breasted', { body: 0x2a3034, belly: 0xe8e8e4, head: 0x2a3034, wing: 0x3a4248, tip: 0x161a1c, tail: 0x2a3034, beak: 0xc8c0a0, leg: 0x2a2a2a }]] }));

/* lakes and rivers */
const FA_WD_LAKE = { biomes: ['nhighlands', 'nwlowlands', 'nwbay', 'xanadu'], koppen: ['Cfb', 'Dfb', 'Dfc'], aridity: ['humid', 'subhumid'], climate: ['temperate', 'cold'] };
const FA_WD_LAKT = { riparian: 'riparian', habitat: ['water', 'shallows', 'deep water'], locomotion: ['swims'], temperament: 'wary', diet: 'carnivore', feeding: 'predator' };
faWdAnimal(Object.assign({}, FA_WD_LAKE, FA_WD_SW, { key: 'giant-pike', name: 'Giant pike', kind: faWdFish, dim: [0.5, 1.9, 0.6], mass: 45, meat: 25, tags: FA_WD_LAKT,
  note: 'a long, green, ambush pike of the northern lakes and weedy rivers, as long as a man; it lies in the reeds and takes ducks off the surface', herd: 'alone', life: [3, 25, 100000, 14], speed: { walk: 0.6, run: 6 }, data: { swim: { freq: 1.0, amp: 0.3 } }, aggr: 0.5,
  spec: { L: 1.5, hh: 0.13, hw: 0.1, fin: 0.3, fork: 0.2, jaw: true, pat: (t, a) => (Math.cos(a) > -0.2 && faNoise(t * 20, a * 3, 4) > 0.55 ? 0xc8d890 : null) },
  variants: [['green', { a: 0x4a6a3a, b: 0xe0e8c8, m: 0x6a8a48, d: 0x2a3e22 }], ['olive', { a: 0x6a6a38, b: 0xe8e4c0, m: 0x8a8a4a, d: 0x3a3a20 }]] }));
faWdAnimal(Object.assign({}, FA_WD_LAKE, FA_WD_SW, { key: 'lake-sturgeon', name: 'Lake sturgeon', kind: faWdFish, dim: [0.85, 3.05, 0.60], mass: 150, meat: 70, hide: 1, extra: { eggs: { amount: 500, note: 'roe: the lakeshore\'s great delicacy' } }, tags: Object.assign({}, FA_WD_LAKT, { feeding: 'mixed', diet: 'omnivore', temperament: 'docile', habitat: ['deep water', 'water'] }),
  note: 'an ancient armoured lake sturgeon with a row of bony scutes and a long, shovel snout, rooting the lake bed for mussels; it lives a century', herd: 'alone, or a few at a spawning bar', life: [15, 100, 500000, 20], speed: { walk: 0.5, run: 3 }, data: { swim: { freq: 0.6, amp: 0.25 } }, flee: 6, aggr: 0.1,
  spec: { L: 2.4, hh: 0.17, hw: 0.14, fin: 0.2, fork: 0.5, snout: 0.45, snoutC: 0x6a6a58, scutes: true, barbels: 2 },
  variants: [['grey-brown', { a: 0x5a5a48, b: 0xd8d4c0, m: 0x8a8a70, d: 0x3a3a2c }], ['dark', { a: 0x3a3a30, b: 0xc0bca8, m: 0x6a6a58, d: 0x22221c }]] }));
faWdAnimal(Object.assign({}, FA_WD_SW, { biomes: ['swlowlands', 'hyperjungle', 'eastabyss', 'nwlowlands'], koppen: ['Af', 'Am', 'Aw', 'Cfa'], aridity: ['humid', 'subhumid'], climate: ['tropic', 'hypertropic'], key: 'giant-catfish', name: 'Giant catfish', kind: faWdFish, dim: [1.16, 2.80, 0.70], mass: 120, meat: 70, hide: 1, tags: Object.assign({}, FA_WD_LAKT, { feeding: 'mixed', diet: 'omnivore', temperament: 'defensive', activity: 'nocturnal' }),
  note: 'a vast barbeled catfish of the slow tropical rivers and lakes, grubbing the bottom and swallowing whatever drinks; the river-folk fish it with great hooks', herd: 'alone', life: [4, 40, 100000, 5], speed: { walk: 0.6, run: 3 }, data: { swim: { freq: 0.7, amp: 0.25 } }, flee: 6, aggr: 0.2,
  spec: { L: 2.2, hh: 0.2, hw: 0.28, fin: 0.2, fork: 0.1, barbels: 3, jaw: true },
  variants: [['grey', { a: 0x5a5a56, b: 0xc8c4b8, m: 0x7a7a74, d: 0x2a2a28 }], ['mottled', { a: 0x6a5a40, b: 0xd0c4a0, m: 0x8a7a54, d: 0x3a2e1c }], ['albino', { a: 0xe8dcc8, b: 0xf6f0e4, m: 0xd8c8b0, d: 0xc8b898 }]] }));
faWdAnimal(Object.assign({}, FA_WD_LAKE, { biomes: ['nhighlands', 'xanadu', 'nwbay'], key: 'lake-plesiosaur', name: 'Lake plesiosaur', kind: faWdQuad, dim: [2.0, 5.2, 1.6], mass: 900, meat: 350, hide: 5, tags: Object.assign({}, FA_WD_LAKT, { habitat: ['water', 'deep water', 'shallows'], locomotion: ['swims', 'walks'], temperament: 'wary' }), sch: 'swim', gait: { type: 'sprawl', freq: 0.5, stride: 0.2 },
  note: 'the legend of the deep northern lakes, which turns out to be true: a long-necked, four-flippered fish-eater that surfaces in the still of the dawn; it comes ashore only to lay', herd: 'one to a lake', life: [10, 60, 4, 300], speed: { walk: 0.3, run: 1 }, data: { swim: { freq: 0.5, amp: 0.2, axis: 'x' } }, grazePitch: 0.1, flee: 15,
  spec: { fam: 'scale', stance: 'sprawl', flipper: 0.3, L: 2.2, bh: 0.35, bw: 0.45, legH: 0.3, nk: { len: 1.3, rise: 0.5 }, nkw: 0.3, hd: { len: 0.4, hh: 0.1, hw: 0.08, sn: 0.5, drop: 0.04 }, tl: { kind: 'long', len: 1.2, w: 0.2 }, ear: { kind: 'none' }, lt: 0.1, foot: 'claw', eyeC: 0xe8c040, pat: (z, a) => (Math.cos(a) > 0.5 && Math.sin(z * 10) > 0.6 ? 0x2a3a30 : null) },
  variants: [['dark green', { a: 0x3a5a48, b: 0xa8b898, d: 0x1c3228, f: 0x1c3228 }], ['grey', { a: 0x5a6a68, b: 0xb8c0b8, d: 0x2a3634, f: 0x2a3634 }]] }));
faWdAnimal(Object.assign({}, FA_WD_LAKE, { dom: false, key: 'lake-diver', name: 'Lake diver', kind: faWdQuad, legs: 2, dim: [0.35, 0.80, 0.64], mass: 1.2, meat: 0.5, eggs: 5, tags: { riparian: 'riparian', diet: 'carnivore', feeding: 'predator', habitat: ['water', 'shallows', 'marsh'], locomotion: ['swims', 'walks'], temperament: 'skittish' }, sch: 'swim', gait: { type: 'biped', freq: 2.0, stride: 0.15 },
  note: 'a crested diving bird of the northern lakes, whose young ride on its back; it dives to fish and runs along the water to take off', herd: 'a pair with its brood', life: [2, 15, 3, 28], speed: { walk: 0.5, run: 3 }, data: { swim: { freq: 0.8, amp: 0.1, axis: 'x' } },
  spec: { fam: 'feather', biped: true, L: 0.45, bh: 0.1, bw: 0.09, legH: 0.14, nkw: 0.4, nk: { len: 0.1, rise: 0.22 }, hd: { len: 0.14, hh: 0.035, hw: 0.03, sn: 0.5, drop: 0.01 }, crest: 0.06, tl: { kind: 'stub', len: 0.06, w: 0.04 }, ear: { kind: 'none' }, lt: 0.012, eyeC: 0xc83a2a, footC: 0x4a5a48 },
  variants: [['grey and chestnut', { a: 0x6a6a64, b: 0xf0ece4, m: 0xc8683a, d: 0x2a2a28, h: 0x2a2a28, f: 0x4a5a48 }], ['dark', { a: 0x3a3a38, b: 0xd8d4cc, m: 0xa85a30, d: 0x1c1c1a, h: 0x2a2a28, f: 0x3a4a38 }]] }));

/* ---------------------------------------------------------------- large hexapods of many environments (2026-10-13)
   One hexapod builder, faWdHex: a head, a thorax, an abdomen, six jointed legs (a tripod walk), with options for elytra, a rostrum or mandibles,
   antennae, a jumping hind pair, spade fore-legs, a furred or plated coat, a pattern. Eight animals, each fitted to its country. */
function faWdHex(A, o) {
  const S = A.S, c = o.c, mix = faWdM, fam = o.fam || 'chitin', k = faHiKit(A, S), kS = o.stock == null ? 1 : o.stock, sc = q => { const r = {}; for (const a in q) r[a] = q[a] * kS; return r; };
  /* `stock` k: a sturdier build, the body and limbs thicker by k and the legs shorter by it */
  const yb = o.yb / kS, th = sc(o.th), ab = sc(o.ab), R = o.R / kS, Hh = o.Hh / kS, lt = (o.lt == null ? 0.03 : o.lt) * kS, hb = sc(o.hd);
  const isGlider = !!(o.limbWeb || o.patagia || o.glide);
  const hasChitin = o.chitinArmor != null ? !!o.chitinArmor : (!o.amb || fam === 'chitin' || !!o.elytra || !!o.pincers || !!o.spikes || !!o.scythes);
  const hasPachy = o.pachy != null ? !!o.pachy : (!isGlider && (!!o.pillar || !!o.tusks || !!o.slab || !!o.clubs || !!o.maw || (fam === 'skin' && th.w >= 0.28) || !!o.digger));
  const frillKind = o.frillStyle || (o.frill ? 'ruff' : (!isGlider && !o.digger && (o.browHorns || o.whisk ? 'gill' : (o.primate || o.beak ? 'ruff' : (fam === 'shag' ? 'mane' : (o.wedge ? 'crest' : null))))));
  const limbNs = 6;
  const el = (x, y, z, rx, ry, rz, col, op) => A.ellip(fam, x * S, y * S, z * S, rx * S, ry * S, rz * S, col, op || { seg: 7 });
  const elF = (fm, x, y, z, rx, ry, rz, col, op) => A.ellip(fm, x * S, y * S, z * S, rx * S, ry * S, rz * S, col, op || { seg: 6 });
  const rr = (rows, nt, ns, col, op) => faHjRows(A, fam, rows.map(r => r.map(x => x * S)), nt, ns, col, op);
  const rrF = (fm, rows, nt, ns, col, op) => faHjRows(A, fm, rows.map(r => r.map(x => x * S)), nt, ns, col, op);
  const coF = (fm, a, b, r0, r1, col, seg) => A.cone(fm, [a[0] * S, a[1] * S, a[2] * S], [b[0] * S, b[1] * S, b[2] * S], r0 * S, r1 * S, col, seg == null ? 4 : seg);
  const lerp = (a, b, t) => a + (b - a) * t;
  const L3 = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t];
  const clampGround = (y, pad) => Math.max(pad == null ? 0.004 : pad, y);
  const colf = (x, y, z) => { const p = o.pat ? o.pat(x / S, y / S, z / S) : null; return p || mix(c.a, c.d, 0.25 * faNoise(x / S * 9, y / S * 9, z / S * 9)); };

  /* Helper querying local torso centre Y and half-axes (bw, bh) at longitudinal coordinate z */
  const zFront = th.l * 0.96, zRear = -ab.z - ab.l * 0.96;
  const torsoAt = z => {
    if (z >= 0) {
      const u = Math.min(1, z / Math.max(1e-4, zFront));
      return { y: yb - th.h * 0.05 * u * u, w: th.w * (1 - 0.36 * u * u * u), h: th.h * (1 - 0.28 * u * u * u) };
    }
    if (z >= -ab.z) {
      const u = Math.min(1, -z / Math.max(1e-4, ab.z)), s = u * u * (3 - 2 * u), waist = o.amb ? 0.94 : 0.72;
      const mid = 4 * u * (1 - u);
      return { y: yb - ab.dy * s, w: lerp(th.w, ab.w, s) * (1 - (1 - waist) * mid), h: lerp(th.h, ab.h, s) * (1 - (1 - waist) * mid) };
    }
    const u = Math.min(1, (-z - ab.z) / Math.max(1e-4, ab.l));
    return { y: yb - ab.dy, w: ab.w * (1 - 0.56 * u * u), h: ab.h * (1 - 0.56 * u * u) };
  };

  /* 1. Seamless sculpted torso with anatomical ribcage keel, countershading, and pachydermoid / arthrodial micro-relief */
  const tcol = (t, a, q) => {
    const wx = q[0] / S, wy = q[1] / S, wz = q[2] / S;
    const p = o.pat ? o.pat(wx, wy - yb, wz) : null;
    const cs = Math.cos(a), bel = faHjSm(0.06, -0.58, cs), dors = faHjSm(0.32, 0.98, cs);
    const wrinkle = hasPachy ? 0.14 * Math.max(0, Math.sin(wz * (16 / Math.max(0.25, th.l + ab.l)) + 0.6 * faNoise(wx * 8, wy * 8, wz * 8))) : 0;
    const base = p || mix(c.a, c.d, 0.24 * faNoise(wx * 9, wy * 9, wz * 9) + 0.16 * dors + wrinkle);
    return mix(base, c.b || c.a, p ? 0.16 * bel : 0.78 * bel);
  };
  const waistK = o.amb ? 0.94 : 0.68;
  rr([
    [0, yb - th.h * 0.06, th.l * 0.98, th.w * 0.56, th.h * 0.64],
    [0, yb - th.h * 0.01, th.l * 0.62, th.w * 0.94, th.h * 0.97],
    [0, yb + th.h * 0.02, th.l * 0.18, th.w * 1.02, th.h * 1.02],
    [0, yb, -ab.z * 0.18, (th.w * 0.7 + ab.w * 0.3) * waistK, (th.h * 0.7 + ab.h * 0.3) * waistK],
    [0, yb - ab.dy * 0.55, -ab.z * 0.58, (th.w * 0.35 + ab.w * 0.65) * waistK, (th.h * 0.35 + ab.h * 0.65) * waistK],
    [0, yb - ab.dy, -ab.z, ab.w * 1.01, ab.h * 1.01],
    [0, yb - ab.dy, -ab.z - ab.l * 0.45, ab.w * 0.88, ab.h * 0.88],
    [0, yb - ab.dy * 0.96, -ab.z - ab.l * 0.82, ab.w * 0.58, ab.h * 0.58],
    [0, yb - ab.dy * 0.92, -ab.z - ab.l * 1.0, ab.w * 0.34, ab.h * 0.34]
  ], 10, 11, null, { round: [0.06, 0.08], colf: tcol });

  if (o.glowSpots) for (let q = 0; q < o.glowSpots.n; q++) {
    const t = q / Math.max(1, o.glowSpots.n - 1), zz = th.l * 0.6 - t * (th.l * 0.6 + ab.z + ab.l * 0.6), ts = torsoAt(zz);
    elF('glow', 0, ts.y + ts.h * 0.92, zz, o.glowSpots.r, o.glowSpots.r * 0.65, o.glowSpots.r, o.glowSpots.c, { seg: 5 });
  }
  if (o.elytra) for (const s of [-1, 1]) elF('chitin', s * th.w * 0.48, yb + th.h * 0.46, -ab.z * 0.55, ab.w * 0.62, ab.h * (o.elytra.h == null ? 0.78 : o.elytra.h), ab.l * (o.elytra.l == null ? 1.04 : o.elytra.l), mix(c.a, c.m || c.a, 0.32), { seg: 8, rz: s * 0.08 });
  if (o.shellDome) elF(hasChitin ? 'chitin' : fam, 0, yb + th.h * (o.shellDome === true ? 0.18 : o.shellDome), -ab.z * 0.32, (th.w + ab.w) * 0.55, th.h * 1.06, (th.l + ab.l) * 0.88, null, { seg: 12, colf: colf });

  /* 2. Articulated Chitin Body Armor Plates: closed, bevelled, imbricated 3D dorsal tergites overlapping rearwards */
  if (hasChitin && !o.shellDome) {
    const nPl = isGlider ? 4 : 5, zA = th.l * 0.88, zB = -ab.z - ab.l * 0.78, spanZ = zA - zB, segLen = spanZ / nPl;
    const plateBase = mix(c.a, c.m || c.a, 0.22), plateRim = mix(c.b || c.a, c.a, 0.42), plateDark = mix(c.d, 0x0e0a08, 0.48);
    for (let pi = 0; pi < nPl; pi++) {
      const hasSeam = o.emberSeams != null && pi < nPl - 1;
      const z0p = zA - (pi / nPl) * spanZ, z1p = z0p - segLen * (hasSeam ? 0.92 : 1.14), zMid = lerp(z0p, z1p, 0.52);
      const t0 = torsoAt(z0p), tM = torsoAt(zMid), t1 = torsoAt(z1p);
      /* Each tergite tucks under the plate ahead at z0p and flares upward/outward at its bevelled posterior rim z1p */
      rrF('chitin', [
        [0, t0.y + t0.h * 0.36, z0p, t0.w * 1.03, t0.h * 0.62],
        [0, tM.y + tM.h * 0.45, zMid, tM.w * 1.11, tM.h * 0.68],
        [0, t1.y + t1.h * 0.53, lerp(z0p, z1p, 0.86), t1.w * 1.15, t1.h * 0.66],
        [0, t1.y + t1.h * 0.50, z1p, t1.w * 1.08, t1.h * 0.56]
      ], 3, 9, null, { round: [0.12, 0.14], colf: (t, a) => {
        const dors = faHjSm(-0.15, 0.92, Math.cos(a));
        if (t > 0.80) return mix(plateRim, plateDark, 0.25 * (1 - dors));
        if (t < 0.18) return plateDark;
        return mix(plateDark, plateBase, 0.35 + 0.65 * dors);
      } });
      if (hasSeam) {
        const zSeam = z0p - segLen * 0.96, tS = torsoAt(zSeam);
        elF('glow', 0, tS.y + tS.h * 0.28, zSeam, tS.w * 0.95, tS.h * 0.46, segLen * 0.052, o.emberSeams, { seg: 8 });
      }
    }
  }

  /* 3. Pachydermoid Integument: transverse cervical/brisket dermal folds and embedded dorsal osteoderm bosses */
  if (hasPachy) {
    const foldCol = (t, a) => mix(mix(c.a, c.d, 0.28 + 0.25 * Math.max(0, -Math.cos(a))), c.b || c.a, 0.22 * Math.max(0, Math.cos(a)));
    for (let fi = 0; fi < 3; fi++) {
      const fz = th.l * (0.86 - fi * 0.24), ts = torsoAt(fz), rf = Math.max(0.012, ts.h * 0.125);
      const dropY = clampGround(ts.y - ts.h * (0.94 + 0.06 * (2 - fi)), rf * 1.15);
      rr([
        [-ts.w * 0.82, ts.y + ts.h * 0.24, fz - rf * 0.35, rf * 0.55, rf * 0.55],
        [-ts.w * 0.96, ts.y - ts.h * 0.35, fz, rf * 0.92, rf * 0.88],
        [0, dropY, fz + rf * 0.55, rf * 1.08, rf * 0.95],
        [ts.w * 0.96, ts.y - ts.h * 0.35, fz, rf * 0.92, rf * 0.88],
        [ts.w * 0.82, ts.y + ts.h * 0.24, fz - rf * 0.35, rf * 0.55, rf * 0.55]
      ], 6, 5, null, { round: [0.15, 0.15], colf: foldCol });
    }
    if (!hasChitin && !o.sail && !o.clubs && !o.spikes) {
      const nB = 6;
      for (let bi = 0; bi < nB; bi++) {
        const u = bi / (nB - 1), zz = lerp(th.l * 0.65, -ab.z - ab.l * 0.45, u), ts = torsoAt(zz);
        const rb = ts.w * (0.16 - 0.05 * u);
        el(0, ts.y + ts.h * 0.92, zz, rb * 1.35, rb * 0.68, rb * 1.45, mix(c.a, c.d, 0.38), { seg: 7 });
      }
    }
  }

  /* 4. Seamless muscular neck: always bridges deep from the anterior thorax into the occipital skull socket (zero neck-head notch) */
  const nk = o.neck, hy = yb + (nk ? nk.rise : th.h * 0.16), hz = th.l + (nk ? nk.len : hb.l * 0.06) + hb.l * 0.55;
  const nkW = nk ? nk.w : Math.min(th.w * 0.58, hb.w * 0.88), nkH = nk ? nk.w * 1.08 : Math.min(th.h * 0.58, hb.h * 0.92);
  const headPivZ = hz - hb.l * 0.78;
  const nkRows = nk ? [
    [0, yb + th.h * 0.14, th.l * 0.32, Math.max(nkW * 1.75, th.w * 0.62), Math.max(nkH * 1.8, th.h * 0.66)],
    [0, yb + th.h * 0.28 + nk.rise * 0.22, th.l * 0.78 + nk.len * 0.14, nkW * 1.32, nkH * 1.38],
    [0, yb + nk.rise * 0.58, th.l + nk.len * 0.48, nkW * 1.04, nkH * 1.12],
    [0, hy - hb.h * 0.06, headPivZ - hb.l * 0.08, Math.min(hb.w * 0.86, nkW * 0.94), Math.min(hb.h * 0.88, nkH * 0.96)],
    [0, hy, hz - hb.l * 0.32, Math.min(hb.w * 0.76, nkW * 0.84), Math.min(hb.h * 0.78, nkH * 0.86)]
  ] : [
    [0, yb + th.h * 0.04, th.l * 0.38, th.w * 0.68, th.h * 0.72],
    [0, lerp(yb, hy, 0.55), lerp(th.l * 0.62, headPivZ, 0.6), lerp(th.w * 0.62, hb.w * 0.88, 0.6), lerp(th.h * 0.65, hb.h * 0.9, 0.6)],
    [0, hy, hz - hb.l * 0.28, hb.w * 0.78, hb.h * 0.8]
  ];
  rr(nkRows, nk ? 8 : 5, 10, null, { round: [0.05, 0.12], colf: (t, a) => {
    const bel = faHjSm(0.05, -0.6, Math.cos(a)), ring = hasPachy ? 0.16 * Math.max(0, Math.sin(t * 22)) : 0.12 * Math.sin(t * 16);
    return mix(mix(c.a, c.d, 0.18 + ring), c.b || c.a, 0.62 * bel);
  } });
  /* Cervical fibrous mane/frill spines along long necks when frilled */
  if (nk && frillKind) {
    const fFam = (fam === 'shag' || fam === 'coat') ? 'hair' : 'feather';
    const fLen = Math.min(hb.h * 0.85, nkW * 1.35);
    faHjPlate(A, fFam, (u, w) => {
      const zc = lerp(th.l * 0.62, headPivZ, u), yc = lerp(yb + th.h * 0.36, hy + hb.h * 0.35, u) + nkH * 0.72;
      const jag = 0.82 + 0.18 * Math.abs(Math.cos(u * 9 * Math.PI));
      return [0, (yc + w * fLen * jag * Math.sin(Math.PI * (0.12 + 0.8 * u))) * S, (zc - w * fLen * 0.32) * S];
    }, (u, w) => [nkW * 0.08 * (1 - 0.7 * w) * S, nkW * 0.08 * (1 - 0.7 * w) * S], 8, 3,
    (u, w) => mix(mix(c.a, c.m || c.d, 0.35 + 0.45 * w), c.d, 0.25 * Math.abs(Math.sin(u * 28))));
  }

  /* Dorsal weapons & sails, deeply rooted inside the dorsal torso */
  if (o.scythes) for (const s of [-1, 1]) {
    const L = o.scythes.len, w = o.scythes.w;
    el(s * th.w * 0.72, yb + th.h * 0.62, th.l * 0.3, w * 0.42, w * 0.42, w * 0.68, mix(c.a, c.d, 0.35), { seg: 7 });
    rrF('horn', [[s * th.w * 0.68, yb + th.h * 0.56, th.l * 0.3, 0.04, w * 0.62], [s * (th.w + 0.35 * L), yb + th.h + 0.45 * L, th.l * 0.5, 0.026, w], [s * (th.w + 0.25 * L), yb + th.h + 0.95 * L, th.l * 0.2, 0.02, w * 0.7], [s * (th.w - 0.05 * L), yb + th.h + 1.15 * L, -th.l * 0.5 - 0.2 * L, 0.004, w * 0.1]], 12, 5, mix(c.m || c.d, c.d, 0.4), { round: [0.05, 0.1] });
  }
  if (o.clubs) for (let n = 0; n < o.clubs.n; n++) {
    const f = (n - (o.clubs.n - 1) / 2) * o.clubs.spread, bz = th.l * 0.2 - n * 0.28 * o.clubs.len * 0.5 - 0.1, ts = torsoAt(bz);
    const base = [0, ts.y + ts.h * 0.62, bz], tip = [0, ts.y + ts.h * 0.8 + o.clubs.len * Math.cos(f * 0.5), bz - o.clubs.len * Math.sin(f)];
    el(0, ts.y + ts.h * 0.82, bz, 0.16, 0.14, 0.18, mix(c.a, c.d, 0.35), { seg: 7 });
    coF('horn', base, tip, 0.11, 0.075, mix(c.a, c.d, 0.3), 5);
    elF('horn', tip[0], tip[1], tip[2], 0.22, 0.32, 0.26, mix(c.a, c.d, 0.4), { seg: 7, rx: 0.3 });
  }
  if (o.spikes) for (let n = 0; n < o.spikes.n; n++) {
    const t = n / Math.max(1, o.spikes.n - 1), z = th.l * 0.7 - t * (th.l * 0.7 + ab.z + ab.l * 0.8), big = 1 - 0.45 * Math.abs(t - 0.35), ts = torsoAt(z);
    for (const x of [-0.5, 0, 0.5]) {
      const bx = x * ts.w * 0.78, by = ts.y + ts.h * (0.78 - 0.32 * Math.abs(x));
      coF('horn', [bx * 0.85, by - ts.h * 0.12, z], [bx * 1.12, by + o.spikes.len * big * (x === 0 ? 1 : 0.6), z - o.spikes.len * 0.25 * big], o.spikes.len * 0.14, 0.004, mix(c.d, c.m || c.d, 0.3), 4);
    }
  }
  if (o.sail) faHjPlate(A, 'membrane', (u, w) => {
    const zz = th.l * 0.6 - u * (th.l * 0.6 + ab.z + ab.l * 0.7), ts = torsoAt(zz);
    return [0, (ts.y + ts.h * 0.72 + (ts.h * 0.22 + o.sail.h * Math.sin(Math.PI * Math.min(1, u * 1.05))) * w) * S, zz * S];
  }, () => [0.014 * S, 0.014 * S], 10, 3, (u, w) => mix(c.a, c.m || c.d, 0.4 + 0.5 * w));

  /* Gliding membranes */
  const zPair = [th.l * 0.6, 0, -Math.max(th.l * 0.6, Math.min(ab.z * 0.74, th.l * 0.6 + ab.z * 0.24))];
  if (o.limbWeb) {
    const limb = i => {
      const sd = (i & 1) ? -1 : 1, pr = i >> 1, z0 = zPair[pr], ts = torsoAt(z0), reach = R * [0.9, 1.0, 0.95][pr];
      const root = [sd * ts.w * 0.72, ts.y - ts.h * 0.2, z0], foot = [sd * reach * 0.95, lt * 0.55, z0 + [0.55, 0.1, -0.5][pr] * reach * 0.7];
      const dx = Math.abs(foot[0] - root[0]), dy = root[1] - foot[1], L = Math.hypot(dx, dy);
      return { root: root, tip: [root[0] + sd * L, root[1], foot[2]], ang: Math.atan2(dy, dx) };
    };
    for (let i = 0; i < 6; i++) A.anchor('spread' + i, [limb(i).ang, 0, 0]);
    const sag = o.limbWeb.sag == null ? 0.25 : o.limbWeb.sag;
    const panel = (r0, t0, r1, t1, ci) => A.sheet('membrane', (u, v) => { const ue = u * (1 - sag * Math.sin(Math.PI * v)), p0 = L3(r0, t0, ue), p1 = L3(r1, t1, ue), q = L3(p0, p1, v); return [q[0] * S, q[1] * S, q[2] * S]; }, 8, 10, null,
      { colf: (u, v) => { const vein = Math.abs(Math.sin(v * 9 + ci)) < 0.05 && u > 0.1; return vein ? mix(c.d, c.m || c.a, 0.4) : (u > 0.93 ? mix(c.b || c.a, c.m || c.a, 0.5) : mix(mix(c.m || c.a, c.b || c.a, 0.25 + 0.5 * u), c.d, 0.45 * Math.max(0, Math.sin(u * 13 + v * 6 + ci) * Math.sin(u * 5 - v * 7)))); } });
    for (const sd of [1, -1]) {
      const f = limb(sd > 0 ? 0 : 1), m = limb(sd > 0 ? 2 : 3), h = limb(sd > 0 ? 4 : 5), tr = [0, yb - ab.dy, -ab.z - ab.l * 0.6], tt = [sd * 0.05, yb - ab.dy - 0.02, tr[2] - (o.tail ? o.tail.len * 0.55 : 0.6)];
      A.part(sd > 0 ? 'wingL' : 'wingR', [f.root[0] * S, f.root[1] * S, f.root[2] * S], () => {
        panel(f.root, f.tip, m.root, m.tip, 1); panel(m.root, m.tip, h.root, h.tip, 2); panel(h.root, h.tip, tr, tt, 3);
        if (o.glowTips) for (const q of [f, m, h]) elF('glow', q.tip[0], q.tip[1], q.tip[2], o.glowTips.r, o.glowTips.r, o.glowTips.r, o.glowTips.c, { seg: 6 });
      });
    }
  }
  if (o.patagia) for (const s of [1, -1]) A.part(s > 0 ? 'wingL' : 'wingR', [s * th.w * 0.82 * S, (yb + th.h * 0.18) * S, th.l * 0.3 * S], () => {
    const W = o.patagia.w, nr = o.patagia.ribs == null ? 6 : o.patagia.ribs, zf = th.l * 0.85, zb = -ab.z - ab.l * 0.4, ys = yb + th.h * 0.18;
    const reach = v => W * (0.32 + 0.68 * Math.pow(Math.sin(Math.PI * (0.06 + 0.88 * v)), 0.7)) * (0.86 + 0.14 * Math.abs(Math.cos(v * nr * Math.PI)));
    const P = (u, v) => [s * (th.w * 0.72 + u * (th.w * 0.18 + reach(v))) * S, (ys + u * 0.06 * W - 0.1 * Math.sin(Math.PI * v) * u * W) * S, (zf + (zb - zf) * v) * S];
    A.sheet('membrane', P, 8, 24, null, { colf: (u, v) => { const rib = Math.abs(Math.sin(v * nr * Math.PI)) < 0.03, band = Math.sin(u * 14 + v * 5) > 0.55; return rib ? mix(c.d, c.a, 0.3) : (u > 0.9 ? mix(c.b || c.a, c.m || c.a, 0.5) : mix(mix(c.m || c.a, c.b || c.a, 0.35 + 0.4 * v), c.d, band ? 0.5 : 0.1 * u)); } });
    for (let rk = 0; rk <= nr; rk++) { const v = rk / nr, e = P(1, v), a = [s * th.w * 0.7, ys, zf + (zb - zf) * v]; A.cone('horn', [a[0] * S, a[1] * S, a[2] * S], e, 0.016 * S, 0.003 * S, mix(c.a, c.d, 0.5), 4); }
  });
  if (o.glide) for (const s of [-1, 1]) faHjPlate(A, 'membrane', (u, w) => [s * (th.w * 0.68 + u * (th.w * 0.12 + o.glide.w)) * S, (yb - th.h * 0.1 - u * 0.1 * o.glide.w) * S, (th.l * 0.7 - w * (th.l * 0.7 + ab.z * 0.9) - u * 0.2) * S], () => [0.008 * S, 0.008 * S], 6, 6, (u, w) => mix(c.a, c.m || c.d, 0.3 + 0.5 * u));
  A.anchor('saddle', [0, (yb + th.h * 1.0) * S, -ab.z * 0.25 * S]); A.anchor('grip', [0, (yb + th.h * 1.15) * S, th.l * 0.3 * S]);

  /* 5. Connected Caudal Peduncle & Tail: rooted inside the rear pelvis so yaw/curl never reveals a step or gap */
  const tRootZ = -ab.z - ab.l * 0.58, tRootY = yb - ab.dy * 0.95;
  if (o.tail && o.tail.hang) A.part('tail', [0, tRootY * S, tRootZ * S], () => {
    const T = o.tail.len, r0 = ab.w * 0.62, fl = y => Math.max(r0 * 0.85, y);
    rr([[0, tRootY, tRootZ + ab.l * 0.18, r0, ab.h * 0.62], [0, fl(tRootY - T * 0.14), tRootZ - T * 0.22, r0 * 0.82, r0 * 0.82], [0, fl(tRootY - T * 0.48), tRootZ - T * 0.34, r0 * 0.56, r0 * 0.56], [0, fl(tRootY - T * 0.58), tRootZ - T * 0.08, r0 * 0.4, r0 * 0.4], [0, fl(tRootY - T * 0.38), tRootZ + T * 0.08, r0 * 0.28, r0 * 0.28], [0, fl(tRootY - T * 0.24), tRootZ - T * 0.04, r0 * 0.14, r0 * 0.14]], 13, 8, null, { round: [0.08, 0.22], colf: (t, a) => (Math.sin(t * 36) > 0.45 ? mix(c.a, c.d, 0.72) : mix(c.a, c.m || c.a, 0.2)) });
  });
  else if (o.tail && o.tail.curl) A.part('tail', [0, tRootY * S, tRootZ * S], () => {
    const T = o.tail.len;
    rr([[0, tRootY, tRootZ + ab.l * 0.18, ab.w * 0.66, ab.h * 0.66], [0, tRootY + T * 0.1, tRootZ - T * 0.35, ab.w * 0.5, ab.h * 0.5], [0, tRootY + T * 0.45, tRootZ - T * 0.55, ab.w * 0.32, ab.h * 0.32], [0, tRootY + T * 0.8, tRootZ - T * 0.3, ab.w * 0.18, ab.h * 0.18], [0, tRootY + T * 0.84, tRootZ + T * 0.08, ab.w * 0.07, ab.h * 0.07]], 12, 8, null, { round: [0.08, 0.1], colf: (t, a) => (Math.sin(t * 30) > 0.3 ? mix(c.a, c.d, 0.7) : mix(c.a, c.m || c.a, 0.3)) });
    coF('horn', [0, tRootY + T * 0.84, tRootZ + T * 0.06], [0, tRootY + T * 0.68, tRootZ + T * 0.36], ab.w * 0.11, 0.004, 0x1a1410, 5);
  });
  else if (o.tail) A.part('tail', [0, tRootY * S, tRootZ * S], () => {
    const T = o.tail.len, zEnd = -ab.z - ab.l - T * 0.94;
    rr([
      [0, tRootY, tRootZ + ab.l * 0.2, ab.w * 0.64, ab.h * 0.64],
      [0, tRootY - T * 0.05, lerp(tRootZ, zEnd, 0.34), ab.w * 0.44, ab.h * 0.44],
      [0, clampGround(tRootY - T * 0.14, 0.06), lerp(tRootZ, zEnd, 0.7), ab.w * 0.22, ab.h * 0.22],
      [0, clampGround(tRootY - T * 0.22, 0.05), zEnd, ab.w * 0.045, ab.h * 0.045]
    ], 9, 8, null, { round: [0.08, 0.2], colf: (t, a) => (Math.sin(t * 28) > 0.55 ? mix(c.a, c.d, 0.52) : mix(c.a, c.d, 0.28 * t)) });
  });

  /* 6. Sculpted Bauplan Cranium, Carved Orbital Sockets, Lidded Glossy Eyes, Fibrous Frills, Hinged Jaw & Proboscis */
  const probLen = o.proboscis != null ? o.proboscis : (o.snout ? o.snout : 0);
  const jawPiv = [0, hy - hb.h * 0.26, hz - hb.l * 0.12];
  const muzLen = o.primate ? hb.l * 1.04 : (o.beak ? hb.l * 0.92 : (o.maw ? hb.l * 1.12 : hb.l * 1.16));
  const muzW = o.primate ? hb.w * 0.60 : (o.maw ? hb.w * 0.84 : (hasPachy ? hb.w * 0.66 : hb.w * 0.52));
  const muzH = o.primate ? hb.h * 0.52 : (o.maw ? hb.h * 0.54 : hb.h * 0.50);
  const isPred = !!(o.fangs || o.maw || o.pincers || o.beak || o.scythes);

  A.part('head', [0, hy * S, headPivZ * S], () => {
    const hCol = (t, a) => {
      const cs = Math.cos(a), bel = faHjSm(0.05, -0.68, cs), crown = faHjSm(0.32, 0.98, cs);
      return mix(mix(c.a, c.d, 0.14 + 0.26 * crown + 0.10 * t), c.b || c.a, 0.54 * bel);
    };
    const pEndZ = hz + hb.l * 0.46 + probLen * 0.86;
    const muzEndZ = probLen > 0 ? (hz + Math.min(hb.l * 0.70, hb.l * 0.32 + probLen * 0.48)) : (hz + muzLen);
    const rostSpan = Math.max(hb.l * 0.24, muzEndZ - (hz + hb.l * 0.04));
    const ex = hb.w * (o.primate ? 0.58 : (probLen > 0 ? 0.82 : 0.88));
    const ey = hy + hb.h * 0.24;
    const ez = hz + hb.l * (o.primate ? 0.36 : (probLen > 0 ? 0.06 : 0.16));
    const er = Math.max(0.010, o.primate ? hb.w * 0.18 : (!o.amb ? hb.w * 0.24 : hb.w * 0.17));
    const eyeGaze = o.primate ? [0.44, 0.04, 0.90] : [0.80, 0.06, 0.60];
    const nosSpec = (!o.beak && probLen <= 0) ? [muzW * 0.80, hy - hb.h * (o.primate ? 0.08 : 0.04), hz + muzLen * 0.64, Math.max(0.012, muzW * 0.22)] : null;
    const headStations = probLen > 0 ? [
      [hz - hb.l * 0.90, hb.w * 0.72, hy + hb.h * 0.72, hy - hb.h * 0.78],
      [hz - hb.l * 0.42, hb.w * 0.96, hy + hb.h * 0.98, hy - hb.h * 0.82],
      [hz + hb.l * 0.04, hb.w * 0.98, hy + hb.h * 0.94, hy - hb.h * 0.74],
      [hz + hb.l * 0.04 + rostSpan * 0.45, hb.w * 0.74, hy + hb.h * 0.68, hy - hb.h * 0.62],
      [hz + hb.l * 0.04 + rostSpan * 0.78, hb.w * 0.56, hy + hb.h * 0.47, hy - hb.h * 0.55],
      [muzEndZ, hb.w * 0.45, hy + hb.h * 0.36, hy - hb.h * 0.52]
    ] : [
      [hz - hb.l * 0.90, hb.w * 0.72, hy + hb.h * 0.72, hy - hb.h * 0.78],
      [hz - hb.l * 0.42, hb.w * 0.97, hy + hb.h * 0.98, hy - hb.h * 0.82],
      [hz + hb.l * 0.04, hb.w * 1.02, hy + hb.h * 0.96, hy - hb.h * 0.72],
      [hz + hb.l * 0.42, hb.w * (o.primate ? 0.80 : 0.74), hy + hb.h * (o.primate ? 0.64 : 0.68), hy - hb.h * 0.46],
      [lerp(hz + hb.l * 0.42, muzEndZ, 0.56), muzW, hy + muzH * 0.78, hy - hb.h * 0.32],
      [muzEndZ, muzW * 0.70, hy + muzH * 0.46, hy - hb.h * 0.28]
    ];
    A.sculptSkull(fam, {
      S: S, nt: 14, ns: 16, nTop: o.primate ? 2.15 : 2.45,
      lipFrac: 0.30, rictusT: 0.34,
      round: probLen > 0 ? [0.10, 0.02] : [0.10, 0.14],
      stations: headStations,
      cheek: [hb.w * 0.72, hy - hb.h * 0.18, hz - hb.l * 0.10, hb.w * 0.34, hb.h * 0.34, hb.l * 0.38, 0.20],
      eye: [ex, ey, ez, er], gaze: eyeGaze, eyeTilt: o.primate ? 0.12 : 0.10,
      brow: o.primate ? 0.42 : 0.34, jugal: 0.18, liner: 0.48,
      nostril: nosSpec,
      colf: hCol
    });

    /* Dorsal cephalic chitin crown plate on armored species (stays cleanly above lateral orbital sockets) */
    if (hasChitin && !o.cap && !o.slab) {
      rrF('chitin', [
        [0, hy + hb.h * 0.56, hz - hb.l * 0.72, hb.w * 0.74, hb.h * 0.40],
        [0, hy + hb.h * 0.64, hz - hb.l * 0.16, hb.w * 0.82, hb.h * 0.42],
        [0, hy + hb.h * 0.48, hz + hb.l * 0.28, hb.w * 0.56, hb.h * 0.28],
        [0, hy + hb.h * (probLen > 0 ? 0.30 : 0.24), probLen > 0 ? (muzEndZ - rostSpan * 0.16) : (hz + muzLen * 0.64), hb.w * (probLen > 0 ? 0.40 : 0.38), hb.h * 0.18]
      ], 5, 8, null, { round: [0.14, 0.16], colf: (t, a) => mix(c.a, c.m || c.d, 0.20 + 0.28 * (1 - Math.max(0, Math.cos(a)))) });
    }

    /* Recessed dark comma nostrils seated onto outer sculpted alar bosses */
    if (!o.beak && probLen <= 0) {
      for (const sx of [-1, 1]) {
        const nx = sx * muzW * 0.84, ny = hy - hb.h * (o.primate ? 0.08 : 0.04), nz = hz + muzLen * 0.64;
        elF('skin', nx, ny, nz, muzW * 0.15, hb.h * 0.07, hb.l * 0.085, 0x140d0b, { seg: 5, ry: sx * 0.32 });
      }
    }

    /* Recessed upper oral palate ('mouth') & upper dentition / rhamphotheca beak */
    if (o.beak) {
      rrF('horn', [
        [0, hy + hb.h * 0.16, hz + hb.l * 0.34, hb.w * 0.62, hb.h * 0.44],
        [0, hy - hb.h * 0.04, hz + hb.l * 0.92 + o.beak * 0.36, hb.w * 0.42, hb.h * 0.34],
        [0, hy - hb.h * 0.52, hz + hb.l * 1.02 + o.beak * 0.78, hb.w * 0.14, hb.h * 0.18],
        [0, hy - hb.h * 0.86, hz + hb.l * 0.96 + o.beak * 0.88, hb.w * 0.04, hb.h * 0.05]
      ], 8, 8, mix(c.m || c.d, 0xd8a838, 0.42), { round: [0.06, 0.18] });
      elF('mouth', 0, hy - hb.h * 0.24, hz + hb.l * 0.56, hb.w * 0.36, hb.h * 0.08, hb.l * 0.32, 0x2452b8, { seg: 6 });
      for (let q = 0; q < 5; q++) for (const sx of [-1, 1]) coF('horn', [sx * hb.w * 0.38, hy - hb.h * 0.22, hz + hb.l * (0.44 + q * 0.09)], [sx * hb.w * 0.36, hy - hb.h * 0.42, hz + hb.l * (0.46 + q * 0.09)], hb.w * 0.05, 0.003, 0xece4cc, 4);
    } else {
      const palCol = o.maw ? 0x6e181c : 0x4a1c1e;
      const palZ = probLen > 0 ? (hz + hb.l * 0.22) : (hz + muzLen * 0.36);
      const palRz = probLen > 0 ? (hb.l * 0.16) : (muzLen * 0.28);
      elF('mouth', 0, hy - hb.h * (probLen > 0 ? 0.62 : 0.40), palZ, muzW * (probLen > 0 ? 0.34 : 0.44), hb.h * 0.09, palRz, palCol, { seg: 6 });
      if (o.maw) {
        for (let q = 0; q < 7; q++) {
          const tz = hz - hb.l * 0.05 + q * (muzLen * 0.14), tx = muzW * (0.72 - 0.04 * Math.abs(q - 3));
          for (const sx of [-1, 1]) coF('horn', [sx * tx, hy - hb.h * 0.22, tz], [sx * tx * 0.95, hy - hb.h * 0.30 - o.maw * (q > 4 ? 0.92 : 0.65), tz + 0.015], o.maw * 0.14, 0.003, 0xeee6d0, 4);
        }
      } else if (o.fangs) {
        for (const sx of [-1, 1]) {
          coF('horn', [sx * muzW * 0.54, hy - hb.h * 0.22, hz + muzLen * 0.68], [sx * muzW * 0.52, hy - hb.h * 0.36 - o.fangs, hz + muzLen * 0.72], hb.w * 0.072, 0.003, 0xf2ece0, 5);
          for (let q = 0; q < 3; q++) coF('horn', [sx * muzW * 0.58, hy - hb.h * 0.23, hz + muzLen * (0.30 + q * 0.12)], [sx * muzW * 0.56, hy - hb.h * 0.33 - o.fangs * 0.32, hz + muzLen * (0.31 + q * 0.12)], hb.w * 0.04, 0.002, 0xeae2cc, 4);
        }
      } else {
        elF('horn', 0, hy - hb.h * (probLen > 0 ? 0.64 : 0.38), probLen > 0 ? (hz + hb.l * 0.24) : (hz + muzLen * 0.52), muzW * (probLen > 0 ? 0.34 : 0.40), hb.h * 0.085, probLen > 0 ? (hb.l * 0.14) : (muzLen * 0.22), 0xe2dac6, { seg: 6 });
      }
    }

    /* Proudly Visible Anatomical Eyes seated in the carved orbital sockets */
    const irisCol = o.eyeC == null ? (o.primate ? 0xd48c28 : (isPred ? 0xe6ac28 : 0xc89630)) : o.eyeC;
    const pupStyle = (!o.amb && o.eyeC == null) ? 'round' : (o.primate ? 'round' : (isPred ? 'slit' : ((hasPachy || o.pillar || probLen > 0) ? 'horiz' : 'round')));
    A.sculptEyes(fam, {
      S: S, eye: [ex, ey, ez, er], gaze: eyeGaze, eyeTilt: o.primate ? 0.12 : 0.10,
      iris: (!o.amb && o.eyeC == null) ? 0x2a201a : irisCol,
      sclera: o.primate ? 0x221812 : 0x16110d,
      pupil: pupStyle,
      lidTop: mix(c.a, c.d, 0.46),
      lidBot: mix(c.a, c.d, 0.34)
    });
    if (o.primate) {
      for (const sx of [-1, 1]) {
        rr([
          [sx * hb.w * 0.80, hy + hb.h * 0.04, hz - hb.l * 0.16, hb.w * 0.14, hb.h * 0.18],
          [sx * hb.w * 1.05, hy + hb.h * 0.13, hz - hb.l * 0.20, hb.w * 0.11, hb.h * 0.28],
          [sx * hb.w * 1.12, hy + hb.h * 0.27, hz - hb.l * 0.24, hb.w * 0.06, hb.h * 0.16]
        ], 4, 5, mix(c.a, c.d, 0.34), { round: [0.1, 0.25] });
      }
    }

    /* Fibrous Frills: dermal follicle ridge + layered fibrous filament fans + structural rachis quills */
    if (frillKind) {
      const fFam = (fam === 'shag' || fam === 'coat' || frillKind === 'mane') ? 'hair' : 'feather';
      const fReach = Math.min(hb.w * (frillKind === 'gill' ? 0.92 : 0.75), th.w * 0.82);
      const fLift = hb.h * (frillKind === 'crest' ? 0.78 : 0.55);
      for (const sx of [-1, 1]) {
        /* Dermal follicle root ridge embedded 60% into the occiput/temporal cheek */
        rr([
          [sx * hb.w * 0.38, hy + hb.h * 0.56, hz - hb.l * 0.52, hb.w * 0.16, hb.h * 0.16],
          [sx * hb.w * 0.78, hy + hb.h * 0.16, hz - hb.l * 0.45, hb.w * 0.18, hb.h * 0.18],
          [sx * hb.w * 0.72, hy - hb.h * 0.24, hz - hb.l * 0.36, hb.w * 0.14, hb.h * 0.14]
        ], 3, 4, mix(c.a, c.d, 0.42), { round: [0.15, 0.15] });
        faHjPlate(A, fFam, (u, w) => {
          const rx0 = sx * hb.w * lerp(0.32, 0.72, u), ry0 = hy + hb.h * lerp(0.58, -0.22, u), rz0 = hz - hb.l * lerp(0.5, 0.34, u);
          const serr = 0.8 + 0.2 * Math.abs(Math.cos(u * 7 * Math.PI)), fan = Math.sin(Math.PI * (0.1 + 0.82 * u));
          const ox = sx * fReach * fan * (frillKind === 'crest' ? 0.45 : 0.92);
          const oy = fLift * (1 - 0.85 * u) * serr, oz = -hb.l * 0.72 * serr;
          return [(rx0 + w * ox * serr) * S, (ry0 + w * oy) * S, (rz0 + w * oz) * S];
        }, (u, w) => [hb.w * 0.045 * (1 - 0.72 * w) * S, hb.w * 0.045 * (1 - 0.72 * w) * S], 6, 3,
        (u, w) => {
          const strand = Math.abs(Math.sin(u * 26));
          return mix(mix(c.a, c.m || c.b || c.a, 0.3 + 0.5 * w), c.d, 0.38 * strand);
        });
        for (let qi = 0; qi < 3; qi++) {
          const uq = 0.18 + qi * 0.32;
          const a0 = [sx * hb.w * lerp(0.32, 0.72, uq), hy + hb.h * lerp(0.58, -0.22, uq), hz - hb.l * lerp(0.5, 0.34, uq)];
          const a1 = [a0[0] + sx * fReach * (frillKind === 'crest' ? 0.38 : 0.78), a0[1] + fLift * (1 - 0.85 * uq) * 0.82, a0[2] - hb.l * 0.62];
          coF('horn', a0, a1, hb.w * 0.048, 0.002, mix(c.d, c.m || c.a, 0.35), 4);
        }
      }
    }

    /* Connected Cranial Appendages: follicle bosses, maxillary tusk alveoli, frontal slab pedicle, cranial cap stalk */
    for (const s of [-1, 1]) {
      if (o.whisk) for (let q = 0; q < 3; q++) {
        const wx = s * muzW * (0.48 + 0.12 * q), wy = hy - hb.h * (0.14 + 0.06 * q), wz = hz + muzLen * (0.72 - 0.14 * q);
        el(wx * 0.92, wy, wz, hb.w * 0.09, hb.h * 0.09, hb.l * 0.09, mix(c.a, c.d, 0.45), { seg: 4 });
        rr([[wx * 0.88, wy, wz, 0.012, 0.012], [s * (hb.w * 0.5 + 0.18 * q), wy - 0.12 - 0.08 * q, hz + hb.l + o.whisk * 0.48, 0.006, 0.006], [s * (hb.w * 0.78 + 0.34 * q), clampGround(hy - 0.48 - 0.18 * q, 0.1), hz + hb.l + o.whisk * 0.96, 0.0025, 0.0025]], 5, 4, mix(c.m || c.d, c.b || c.d, 0.4), { round: [0, 0.3] });
      }
      if (o.ant) {
        elF('chitin', s * hb.w * 0.34, hy + hb.h * 0.52, hz + hb.l * 0.52, hb.w * 0.14, hb.h * 0.14, hb.l * 0.14, c.d, { seg: 4 });
        k.co([s * hb.w * 0.32, hy + hb.h * 0.52, hz + hb.l * 0.52], [s * o.ant * 0.25, hy + o.ant * 0.35, hz + o.ant * 0.55], 0.015, 0.006, c.d, 4);
        k.co([s * o.ant * 0.25, hy + o.ant * 0.35, hz + o.ant * 0.55], [s * o.ant * 0.48, hy + o.ant * 0.2, hz + o.ant * 0.96], 0.006, 0.002, c.d, 4);
      }
      if (o.browHorns) {
        el(s * hb.w * 0.5, hy + hb.h * 0.52, hz + hb.l * 0.28, hb.w * 0.24, hb.h * 0.22, hb.l * 0.22, mix(c.a, c.d, 0.45), { seg: 5 });
        coF('horn', [s * hb.w * 0.5, hy + hb.h * 0.48, hz + hb.l * 0.28], [s * hb.w * 0.8, hy + hb.h * 0.6 + o.browHorns, hz + hb.l * 0.5 + o.browHorns * 0.38], hb.w * 0.21, 0.008, mix(c.m || c.d, c.d, 0.3), 5);
      }
      if (o.cheeks) for (let q = 0; q < 3; q++) el(s * hb.w * 0.78, hy - hb.h * 0.18 + q * hb.h * 0.12, hz + hb.l * (0.14 + q * 0.2), hb.w * 0.22, hb.w * 0.17, hb.w * 0.18, mix(c.a, c.m || c.d, 0.48), { seg: 5 });
      if (o.tusks) {
        /* Maxillary tusk alveolus socket growing out of the upper jaw into curved ivory tusk */
        rr([
          [s * muzW * 0.48, hy - hb.h * 0.12, hz + muzLen * 0.42, o.tusks * 0.13, o.tusks * 0.14],
          [s * muzW * 0.78, hy - hb.h * 0.32, hz + muzLen * 0.58, o.tusks * 0.1, o.tusks * 0.1]
        ], 3, 5, mix(c.a, c.d, 0.32), { round: [0.1, 0.1] });
        rrF('horn', [
          [s * muzW * 0.72, hy - hb.h * 0.26, hz + muzLen * 0.54, o.tusks * 0.08, o.tusks * 0.08],
          [s * (muzW * 0.9 + o.tusks * 0.14), clampGround(hy - hb.h * 0.38, 0.08), hz + muzLen * 0.74 + o.tusks * 0.18, o.tusks * 0.06, o.tusks * 0.06],
          [s * (muzW * 0.76 + o.tusks * 0.08), hy + o.tusks * 0.12, hz + muzLen * 0.82 + o.tusks * 0.4, o.tusks * 0.02, o.tusks * 0.02]
        ], 6, 5, 0xe6dec8, { round: [0.04, 0.22] });
      }
    }
    if (o.lure) {
      el(0, hy + hb.h * 0.56, hz + hb.l * 0.18, hb.w * 0.18, hb.h * 0.18, hb.l * 0.18, mix(c.a, c.d, 0.4), { seg: 5 });
      rr([[0, hy + hb.h * 0.52, hz + hb.l * 0.18, 0.016, 0.016], [0, hy + hb.h * 0.7 + o.lure * 0.48, hz + hb.l * 0.88 + o.lure * 0.3, 0.009, 0.009], [0, hy + hb.h * 0.5 + o.lure * 0.3, hz + hb.l * 1.08 + o.lure, 0.006, 0.006]], 5, 4, mix(c.d, c.a, 0.3), { round: [0, 0.2] });
      elF('glow', 0, hy + hb.h * 0.5 + o.lure * 0.3, hz + hb.l * 1.08 + o.lure, 0.036, 0.036, 0.036, o.glowC == null ? 0x6aff9a : o.glowC, { seg: 5 });
    }
    if (o.dewlap) A.sheet('membrane', (u, v) => [(2 * u - 1) * hb.w * 0.92 * (1 - 0.28 * v) * S, clampGround(hy - hb.h * 0.28 - v * o.dewlap * (1 - 0.35 * Math.pow(2 * u - 1, 2)), 0.04) * S, (hz - hb.l * 0.32 + v * 0.08 + 0.03 * Math.pow(2 * u - 1, 2)) * S], 7, 5, null, { colf: (u, v) => mix(mix(c.m || c.a, c.b || c.a, 0.3), c.d, 0.3 * Math.abs(Math.sin(u * 14))) });
    if (o.slab) {
      /* Frontal cranial pedicle fusing the skull roof into the bony antler-slab (zero air gap) */
      rrF('horn', [
        [0, hy + hb.h * 0.38, hz - hb.l * 0.18, hb.w * 0.68, hb.l * 0.42],
        [0, hy + hb.h * 1.02, hz - hb.l * 0.19, o.slab.w * 0.42, o.slab.l * 0.62],
        [0, hy + hb.h * 1.56, hz - hb.l * 0.2, o.slab.w * 0.62, o.slab.l * 0.76]
      ], 4, 7, mix(c.m || c.d, c.a, 0.35), { up: [0, 0, 1], round: [0.05, 0.08] });
      elF('horn', 0, hy + hb.h * 1.56, hz - hb.l * 0.2, o.slab.w, o.slab.t, o.slab.l, mix(c.m || c.d, c.a, 0.4), { seg: 9 });
      for (const s of [-1, 1]) elF('horn', s * o.slab.w * 0.84, hy + hb.h * 1.56 + o.slab.t * 0.72, hz - hb.l * 0.2, o.slab.w * 0.28, o.slab.t * 1.18, o.slab.l * 1.08, mix(c.m || c.d, c.a, 0.55), { seg: 6 });
    }
    if (o.cap) {
      const tilt = o.cap.tilt == null ? 0.3 : o.cap.tilt;
      rr([
        [0, hy + hb.h * 0.32, hz + hb.l * 0.08, hb.w * 0.66, hb.l * 0.48],
        [0, hy + hb.h * 0.92, hz + hb.l * 0.14, o.cap.w * 0.36, o.cap.l * 0.48],
        [0, hy + hb.h * 1.38, hz + hb.l * 0.2, o.cap.w * 0.52, o.cap.l * 0.58]
      ], 4, 7, mix(c.a, c.d, 0.28), { up: [0, 0, 1], round: [0.05, 0.08] });
      elF('skin', 0, hy + hb.h * 1.36, hz + hb.l * 0.2, o.cap.w, o.cap.t * 1.1, o.cap.l, null, { seg: 11, rx: tilt, colf: (x, y, z) => (faNoise(x * 8, y * 8, z * 8) > 0.6 ? mix(c.m || c.d, c.d, 0.5) : mix(c.a, c.b || c.a, 0.2)) });
    }
    if (o.spade) rrF('horn', [
      [0, hy - hb.h * 0.16, hz + muzLen * 0.72, muzW * 0.84, hb.h * 0.22],
      [0, hy - hb.h * 0.26, hz + hb.l + o.spade * 0.42, hb.w * 0.86, hb.h * 0.14],
      [0, hy - hb.h * 0.3, hz + hb.l + o.spade * 0.9, hb.w * 0.64, 0.032]
    ], 4, 7, mix(c.a, c.d, 0.32), { round: [0.06, 0.16] });
    if (o.wedge) rrF(hasChitin ? 'chitin' : 'horn', [[0, hy + hb.h * 0.36, hz - hb.l * 0.25, hb.w * 0.72, hb.h * 0.18], [0, hy + hb.h * 1.45, hz - hb.l * 1.15, hb.w * 1.15, 0.04], [0, hy + hb.h * 2.45, hz - hb.l * 1.72, hb.w * 1.5, 0.04]], 5, 6, mix(c.a, c.d, 0.32), { round: [0.06, 0.12] });
    if (o.horn) rrF('horn', [[0, hy + hb.h * 0.26, hz + hb.l * 0.18, Math.max(0.05, hb.w * 0.26), Math.max(0.05, hb.w * 0.26)], [0, hy + o.horn * 0.58, hz + o.horn * 0.48, 0.032, 0.032], [0, hy + o.horn * 0.96, hz + o.horn * 0.3, 0.008, 0.008]], 5, 6, c.m || c.d, { round: [0.05, 0.2] });
  });

  /* 6b. Articulated Hinged Lower Jaw ('jaw', reparented onto 'head' by runtime, narrower & tucked under upper lip) */
  A.part('jaw', [jawPiv[0] * S, jawPiv[1] * S, jawPiv[2] * S], () => {
    if (o.beak) {
      rrF('horn', [
        [0, hy - hb.h * 0.3, hz - hb.l * 0.18, hb.w * 0.52, hb.h * 0.24],
        [0, hy - hb.h * 0.44, hz + hb.l * 0.62, hb.w * 0.38, hb.h * 0.20],
        [0, hy - hb.h * 0.64, hz + hb.l * 0.9 + o.beak * 0.52, hb.w * 0.1, hb.h * 0.1]
      ], 5, 7, mix(c.m || c.d, 0xb88428, 0.38), { round: [0.1, 0.2] });
      elF('mouth', 0, hy - hb.h * 0.38, hz + hb.l * 0.48, hb.w * 0.34, hb.h * 0.12, hb.l * 0.38, 0x2a62d0, { seg: 5 });
    } else if (o.maw) {
      rr([
        [0, hy - hb.h * 0.38, hz - hb.l * 0.32, hb.w * 0.80, hb.h * 0.34],
        [0, clampGround(hy - hb.h * 0.84, hb.h * 0.45), hz + hb.l * 0.24, hb.w * 0.82, hb.h * 0.36],
        [0, clampGround(hy - hb.h * 1.04, hb.h * 0.35), hz + hb.l * 0.88, hb.w * 0.58, hb.h * 0.24]
      ], 5, 8, mix(c.a, c.d, 0.28), { round: [0.12, 0.2] });
      elF('mouth', 0, clampGround(hy - hb.h * 0.72, hb.h * 0.3), hz + hb.l * 0.36, hb.w * 0.54, hb.h * 0.16, hb.l * 0.56, 0x7a1c20, { seg: 5, rx: 0.22 });
      for (let q = 0; q < 7; q++) {
        const tz = hz - hb.l * 0.02 + q * (hb.l * 0.13), tx = hb.w * (0.56 - 0.035 * Math.abs(q - 3)), ty = clampGround(lerp(hy - hb.h * 0.58, hy - hb.h * 0.96, q / 6), 0.04);
        for (const sx of [-1, 1]) coF('horn', [sx * tx, ty, tz], [sx * tx * 0.94, ty + o.maw * 0.72, tz + 0.02], o.maw * 0.13, 0.003, 0xeee6d0, 4);
      }
    } else {
      const muzEndJ = probLen > 0 ? (hz + Math.min(hb.l * 0.70, hb.l * 0.32 + probLen * 0.48)) : (hz + muzLen);
      const jEnd = probLen > 0 ? lerp(hz - hb.l * 0.06, muzEndJ, 0.76) : (hz + muzLen * 0.84);
      const jY1 = probLen > 0 ? (hy - hb.h * 0.46) : (hy - hb.h * 0.33);
      const jY2 = probLen > 0 ? (hy - hb.h * 0.45) : (hy - hb.h * 0.30);
      rr([
        [0, hy - hb.h * (probLen > 0 ? 0.34 : 0.24), hz - hb.l * 0.28, hb.w * 0.54, hb.h * 0.22],
        [0, clampGround(jY1, hb.h * 0.24), lerp(hz - hb.l * 0.08, jEnd, 0.50), probLen > 0 ? hb.w * 0.38 : muzW * 0.62, hb.h * (probLen > 0 ? 0.16 : 0.19)],
        [0, clampGround(jY2, hb.h * 0.18), jEnd, probLen > 0 ? hb.w * 0.27 : muzW * 0.42, hb.h * (probLen > 0 ? 0.12 : 0.13)]
      ], 4, 7, null, { round: [0.12, 0.20], colf: (t) => mix(c.b || c.a, c.d, 0.20 + 0.16 * t) });
      /* Recessed fleshy tongue & lower oral mucosa seated on dorsal surface of lower jaw */
      elF('mouth', 0, hy - hb.h * (probLen > 0 ? 0.33 : 0.18), probLen > 0 ? lerp(hz, jEnd, 0.48) : (hz + muzLen * 0.36), probLen > 0 ? hb.w * 0.24 : muzW * 0.34, hb.h * 0.075, probLen > 0 ? hb.l * 0.14 : (muzLen * 0.24), 0x7c2e32, { seg: 5 });
      if (o.mand || (hasChitin && !o.amb)) {
        const mLen = o.mand == null ? hb.l * 0.38 : o.mand;
        for (const sx of [-1, 1]) rrF('chitin', [
          [sx * muzW * 0.54, hy - hb.h * 0.27, hz + muzLen * 0.58, hb.w * 0.19, hb.h * 0.15],
          [sx * muzW * 0.74, hy - hb.h * 0.35, hz + muzLen * 0.80 + mLen * 0.42, hb.w * 0.13, hb.h * 0.10],
          [sx * muzW * 0.22, hy - hb.h * 0.37, hz + muzLen * 0.84 + mLen * 0.88, hb.w * 0.035, hb.h * 0.035]
        ], 4, 5, c.m || c.d, { round: [0.08, 0.2] });
      } else if (o.fangs) {
        for (const sx of [-1, 1]) coF('horn', [sx * muzW * 0.42, hy - hb.h * 0.24, hz + muzLen * 0.66], [sx * muzW * 0.42, hy - hb.h * 0.15 + o.fangs * 0.44, hz + muzLen * 0.70], hb.w * 0.048, 0.0025, 0xf0ead8, 4);
      } else {
        elF('horn', 0, hy - hb.h * (probLen > 0 ? 0.34 : 0.19), probLen > 0 ? lerp(hz, jEnd, 0.62) : (hz + muzLen * 0.50), probLen > 0 ? hb.w * 0.22 : muzW * 0.32, hb.h * 0.070, probLen > 0 ? hb.l * 0.12 : (muzLen * 0.20), 0xe2dac6, { seg: 5 });
      }
    }
  });

  /* 6c. Working Articulated Muscular Proboscis / TrunkPalps ('prob' -> 'probTip', monotonically tapered from rostral skull!) */
  if (probLen > 0) {
    const muzEndP = hz + Math.min(hb.l * 0.70, hb.l * 0.32 + probLen * 0.48);
    const rostSpanP = Math.max(hb.l * 0.24, muzEndP - (hz + hb.l * 0.04));
    const p0 = [0, hy - hb.h * 0.08, muzEndP];
    const pEnd = [0, clampGround(hy - hb.h * 0.14 - probLen * 0.44, 0.07), hz + hb.l * 0.46 + probLen * 0.86];
    const pMid = [0, lerp(p0[1], pEnd[1], 0.46), lerp(muzEndP, pEnd[2], 0.48)];
    const pCol = (t, a) => {
      const ring = 0.20 * Math.max(0, Math.sin(t * 24)), bel = faHjSm(0.05, -0.65, Math.cos(a));
      return mix(mix(c.a, c.d, 0.16 + 0.06 * t + ring), c.b || c.a, 0.48 * bel);
    };
    A.part('prob', [p0[0] * S, p0[1] * S, p0[2] * S], () => {
      rr([
        [0, hy - hb.h * 0.05, muzEndP - rostSpanP * 0.26, hb.w * 0.50, hb.h * 0.46],
        [0, p0[1], muzEndP, hb.w * 0.45, hb.h * 0.44],
        [0, lerp(p0[1], pMid[1], 0.48), lerp(muzEndP, pMid[2], 0.48), hb.w * 0.34, hb.h * 0.35],
        [0, pMid[1], pMid[2], hb.w * 0.26, hb.h * 0.27],
        [0, lerp(pMid[1], pEnd[1], 0.08), lerp(pMid[2], pEnd[2], 0.08), hb.w * 0.245, hb.h * 0.255]
      ], 6, 9, null, { round: [0.08, 0.0], colf: pCol });
    });
    A.part('probTip', [pMid[0] * S, pMid[1] * S, pMid[2] * S], () => {
      rr([
        [0, lerp(p0[1], pMid[1], 0.86), lerp(muzEndP, pMid[2], 0.86), hb.w * 0.21, hb.h * 0.22],
        [0, pMid[1], pMid[2], hb.w * 0.258, hb.h * 0.268],
        [0, lerp(pMid[1], pEnd[1], 0.55), lerp(pMid[2], pEnd[2], 0.55), hb.w * 0.20, hb.h * 0.20],
        [0, pEnd[1], pEnd[2], hb.w * 0.16, hb.h * 0.16]
      ], 5, 8, null, { round: [0.02, 0.08], colf: pCol });
      /* Prehensile bilobed muscular nostril tip */
      for (const sx of [-1, 1]) {
        el(sx * hb.w * 0.072, pEnd[1] + hb.h * 0.02, pEnd[2] + hb.w * 0.03, hb.w * 0.085, hb.h * 0.09, hb.w * 0.085, mix(c.a, c.d, 0.35), { seg: 5 });
        elF('skin', sx * hb.w * 0.055, pEnd[1] - hb.h * 0.01, pEnd[2] + hb.w * 0.065, hb.w * 0.04, hb.h * 0.04, hb.w * 0.04, 0x180c0d, { seg: 4 });
      }
    });
  } else if (o.trunks) {
    const tr0 = [0, hy - hb.h * 0.28, hz + hb.l * 0.58];
    A.part('prob', [tr0[0] * S, tr0[1] * S, tr0[2] * S], () => {
      for (const s of [-1, 1]) {
        const yEnd = clampGround(hy - o.trunks * 1.48, 0.08);
        rr([
          [s * hb.w * 0.38, hy - hb.h * 0.22, hz + hb.l * 0.45, o.trunks * 0.26, o.trunks * 0.24],
          [s * hb.w * 0.76, clampGround(hy - o.trunks * 0.88, 0.14), hz + hb.l * 0.84 + o.trunks * 0.36, o.trunks * 0.18, o.trunks * 0.16],
          [s * hb.w * 0.48, yEnd, hz + hb.l * 0.74 + o.trunks * 0.82, o.trunks * 0.08, o.trunks * 0.08]
        ], 6, 6, null, { round: [0.08, 0.18], colf: (t, a) => mix(c.a, c.d, 0.22 + 0.2 * Math.max(0, Math.sin(t * 24))) });
        elF('mouth', s * hb.w * 0.48, yEnd, hz + hb.l * 0.76 + o.trunks * 0.85, o.trunks * 0.055, o.trunks * 0.055, o.trunks * 0.055, 0x381618, { seg: 4 });
      }
    });
  }

  /* 7. Six Fully Socketed & Articulated Limbs: Coxal Girdle -> Humeral/Femoral Socket -> Stylopod -> Bicondylar Knee -> Zeugopod -> Carpal/Tarsal Cuff -> Connected Palm & Digits */
  for (let i = 0; i < 6; i++) {
    const s = (i & 1) ? -1 : 1, p = i >> 1, z0 = zPair[p], ts = torsoAt(z0);
    const reach = R * [0.9, 1.0, 0.95][p], hbg = o.hindBig && p === 2, dg = o.digger && p === 0, mid = o.midShort && p === 1;
    const root = [s * ts.w * 0.72, ts.y - ts.h * 0.2, z0];
    const kh = o.knees ? Hh * o.knees : Hh;
    const knee = hbg ? [s * 0.34 * reach, yb + Hh * 0.86, z0 - 0.34 * reach] : [s * 0.46 * reach, kh, z0 + [0.25, 0.05, -0.25][p] * reach * 0.6];
    const footX = hbg ? s * 0.76 * reach : s * reach * (dg ? 0.72 : 0.95);
    const footZ = hbg ? z0 - 0.68 * reach : z0 + [0.55, 0.1, -0.5][p] * reach * 0.7;
    const m = (hbg ? 1.55 : 1) * (dg ? 2.0 : 1) * (mid ? 0.68 : 1);
    const rHip = o.pillar ? lt * 1.28 : lt * 1.55 * m;
    const rKnee = o.pillar ? lt * 1.06 : lt * 1.04 * m;
    const rAnk = o.pillar ? lt * 0.92 : lt * (hasPachy ? 0.84 : 0.78) * m;
    /* Keep ankle centre strictly >= rAnk * 1.24 above y = 0 so backward-swept hind ankles never dip below ground around the ankle curve! */
    const ankY = Math.max(0.032, rAnk * 1.24, o.pillar ? lt * 0.54 : lt * 0.62);
    const ankle = [footX, ankY, footZ];

    /* 7a. Body-side Coxal / Scapular-Pelvic Girdle Cuff (bridged across x = 0 so it stays 100% welded to the axial thorax) */
    rr([
      [-s * 0.015, ts.y - ts.h * 0.02, z0, rHip * 1.16, rHip * 1.22],
      [s * ts.w * 0.50, lerp(ts.y - ts.h * 0.06, root[1], 0.58), z0, rHip * 1.24, rHip * 1.28],
      [root[0] + s * rHip * 0.12, root[1], z0, rHip * 1.06, rHip * 1.10]
    ], 3, 6, null, { round: [0.12, 0.16], colf: (t, a) => mix(c.a, c.d, 0.14 + 0.22 * t) });

    /* 7b. Articulated Limb Part ('leg0'..'leg5'): ONE continuous welded loft from hip -> knee -> ankle/wrist curve -> dorsal foot/palm/spade/propodus! */
    A.part('leg' + i, [root[0] * S, root[1] * S, root[2] * S], () => {
      if (hasChitin) {
        elF('chitin', lerp(root[0], knee[0], 0.22), root[1] + rHip * 0.16, lerp(z0, knee[2], 0.18), rHip * 1.10, rHip * 0.72, rHip * 1.28, mix(c.a, c.m || c.d, 0.32), { seg: 5, rz: -s * 0.34 });
      } else if (hasPachy) {
        el(lerp(root[0], knee[0], 0.20), root[1] + rHip * 0.18, lerp(z0, knee[2], 0.18), rHip * 1.04, rHip * 0.72, rHip * 1.22, mix(c.a, c.d, 0.3), { seg: 5, rz: -s * 0.28 });
      }
      const thBelly = L3(root, knee, 0.38); thBelly[1] += rHip * 0.18;
      const knIn = L3(root, knee, 0.86);
      const knOut = L3(knee, ankle, 0.16);
      const shBelly = L3(knee, ankle, hbg ? 0.44 : 0.36);
      if (hbg) { shBelly[2] -= 0.08 * reach; shBelly[1] += 0.04 * reach; }
      const ankIn = L3(knee, ankle, 0.84);
      const shaftFam = (o.pincers && p === 0) || (!o.amb && hasChitin) ? 'chitin' : fam;
      const baseShaft = [
        [root[0] - s * rHip * 0.30, root[1] + rHip * 0.10, root[2], rHip * 1.06, rHip * 1.10],
        [thBelly[0], thBelly[1], thBelly[2], rHip * (o.pillar ? 0.98 : 0.96), rHip * (o.pillar ? 0.98 : 1.08)],
        [knIn[0], knIn[1], knIn[2], rKnee * 0.98, rKnee * 1.00],
        [knee[0] + s * rKnee * 0.05, knee[1] + rKnee * 0.04, knee[2], rKnee * 1.12, rKnee * 1.14],
        [knOut[0], knOut[1], knOut[2], rKnee * 0.94, rKnee * 0.96],
        [shBelly[0], shBelly[1], shBelly[2], lerp(rKnee, rAnk, 0.42) * (o.pillar ? 1.02 : 0.98), lerp(rKnee, rAnk, 0.42)],
        [ankIn[0], ankIn[1], ankIn[2], rAnk * 0.98, rAnk * 0.98]
      ];
      const limbCol = (footMix) => (t) => {
        if (o.pillar) return mix(c.a, c.d, 0.22 + 0.26 * (Math.sin(t * 36) > 0.45 ? 1 : 0));
        const u = Math.min(1, t / 0.72);
        const pat = o.pat ? o.pat(lerp(root[0], ankle[0], u), lerp(root[1], ankle[1], u) - yb, lerp(root[2], ankle[2], u)) : null;
        const baseC = pat || mix(c.a, c.d, 0.14 + 0.24 * u + (hasPachy ? 0.12 * Math.max(0, Math.sin(u * 26)) : 0));
        const wf = Math.max(0, Math.min(1, (t - 0.64) / 0.24));
        return wf > 0 ? mix(baseC, mix(c.a, c.d, footMix), wf * wf * (3 - 2 * wf)) : baseC;
      };

      /* Outer Chitin Femoral/Tibial Shin-Greaves (embedded flush into shin) */
      if (hasChitin && o.amb) {
        const gA = L3(knee, ankle, 0.18), gB = L3(knee, ankle, 0.80);
        rrF('chitin', [
          [gA[0] + s * rKnee * 0.12, gA[1], gA[2] + rKnee * 0.10, rKnee * 0.68, rKnee * 0.76],
          [L3(gA, gB, 0.5)[0] + s * rAnk * 0.15, L3(gA, gB, 0.5)[1], L3(gA, gB, 0.5)[2] + rAnk * 0.12, rAnk * 0.74, rAnk * 0.82],
          [gB[0] + s * rAnk * 0.12, gB[1], gB[2] + rAnk * 0.10, rAnk * 0.60, rAnk * 0.66]
        ], 3, 4, mix(c.a, c.m || c.d, 0.34), { round: [0.14, 0.14] });
      }

      /* 7c. Welded Ankle-to-Metapodial Foot / Hand / Pincer / Digging Spade + Callused Pads, Knuckles & Curved Claws */
      const isSynapsidFoot = o.pillar || hasPachy || ((fam === 'skin' || fam === 'scale') && lt >= 0.14);
      if (o.pincers && p === 0) {
        /* Raptorial chela: arm shaft welds continuously around wrist into swollen propodus + opposing serrated pincer blades */
        rrF('chitin', baseShaft.concat([
          [ankle[0], ankle[1], ankle[2], rAnk * 1.02, rAnk * 0.88],
          [ankle[0], Math.max(lt * 1.04, ankle[1] * 0.92), ankle[2] + lt * 1.15, lt * 1.28, lt * 0.90],
          [ankle[0], Math.max(lt * 0.92, ankle[1] * 0.86), ankle[2] + lt * 2.25, lt * 1.05, lt * 0.78]
        ]), 12, limbNs, null, { footUp: true, round: [0.14, 0.12], colf: limbCol(0.36) });
        rrF('chitin', [[ankle[0] + s * lt * 0.28, Math.max(lt * 0.6, ankle[1] * 0.95), ankle[2] + lt * 1.65, lt * 0.58, lt * 0.52], [ankle[0] + s * lt * 0.92, Math.max(lt * 0.48, ankle[1] * 0.88), ankle[2] + lt * 3.9, lt * 0.42, lt * 0.4], [ankle[0] + s * lt * 0.22, clampGround(ankle[1] * 0.55, 0.03), ankle[2] + lt * 5.85, lt * 0.05, lt * 0.05]], 5, 5, 0x1a1410, { round: [0.08, 0.22] });
        rrF('chitin', [[ankle[0] - s * lt * 0.24, Math.max(lt * 0.54, ankle[1] * 0.72), ankle[2] + lt * 1.65, lt * 0.5, lt * 0.46], [ankle[0] - s * lt * 0.84, Math.max(lt * 0.44, ankle[1] * 0.76), ankle[2] + lt * 3.8, lt * 0.34, lt * 0.34], [ankle[0] - s * lt * 0.16, Math.max(lt * 0.16, ankle[1] * 0.82), ankle[2] + lt * 5.65, lt * 0.05, lt * 0.05]], 5, 5, 0x1a1410, { round: [0.08, 0.22] });
      } else if (o.primate || o.hands) {
        /* Grasping 4-fingered + opposable-pollex hand: forearm/tibia curves seamlessly through carpal/tarsal heel into palm (zero cone tip!) */
        const pMidY = Math.max(0.024, lt * 0.46), kZ = ankle[2] + lt * 1.45, padDark = 0x1c1512;
        rrF(shaftFam, baseShaft.concat([
          [ankle[0], ankY * 1.04, ankle[2] - rAnk * 0.02, rAnk * 0.96, rAnk * 0.74],
          [ankle[0], Math.max(pMidY * 1.32, rAnk * 0.68, lerp(ankY, pMidY, 0.54)), ankle[2] + lt * 0.56, lerp(rAnk, lt * 1.08, 0.62), Math.min(pMidY * 0.92, lt * 0.42)],
          [ankle[0], pMidY, kZ + lt * 0.26, lt * 1.12, Math.min(pMidY * 0.80, lt * 0.34)]
        ]), 13, limbNs, null, { footUp: true, round: [0.14, 0.10], colf: limbCol(0.44) });
        elF('skin', ankle[0], Math.max(0.011, pMidY * 0.40), ankle[2] + lt * 0.88, lt * 0.94, Math.max(0.011, lt * 0.16), lt * 0.88, padDark, { seg: 5 });
        /* Inner-medial opposable pollex / grasping thumb + 1-piece curved hook-claw */
        const thX = ankle[0] - s * lt * 0.84, thZ = ankle[2] + lt * 1.62, thY = Math.max(0.018, pMidY * 0.85);
        rr([
          [ankle[0] - s * lt * 0.34, pMidY, ankle[2] + lt * 0.66, lt * 0.30, lt * 0.25],
          [lerp(ankle[0] - s * lt * 0.34, thX, 0.58), thY + lt * 0.10, lerp(ankle[2] + lt * 0.66, thZ, 0.58), lt * 0.22, lt * 0.20],
          [thX, thY, thZ, lt * 0.15, lt * 0.15]
        ], 3, 4, mix(c.a, c.d, 0.50), { round: [0.06, 0.08] });
        rrF('horn', [
          [thX, thY, thZ - lt * 0.10, lt * 0.13, lt * 0.13],
          [thX - s * lt * 0.11, Math.max(0.008, thY * 0.55), thZ + lt * 0.48, lt * 0.08, lt * 0.08],
          [thX - s * lt * 0.03, 0.005, thZ + lt * 0.86, 0.003, 0.003]
        ], 4, 4, 0x1a130e, { round: [0.04, 0.18] });
        for (let d = -1.5; d <= 1.5; d += 1) {
          const kx = ankle[0] + d * lt * 0.50, tx = ankle[0] + d * lt * 0.68, fReach = (Math.abs(d) < 1 ? 4.65 : 4.25) * lt;
          const midKn = [lerp(kx, tx, 0.55), pMidY + lt * 0.30, ankle[2] + fReach * 0.66];
          const tipF = [tx, Math.max(0.018, lt * 0.24), ankle[2] + fReach];
          rr([
            [kx * 0.40 + ankle[0] * 0.60, pMidY, ankle[2] + lt * 0.72, lt * 0.28, lt * 0.24],
            [kx, pMidY + lt * 0.05, kZ, lt * 0.26, lt * 0.25],
            [midKn[0], midKn[1], midKn[2], lt * 0.21, lt * 0.20],
            [tipF[0], tipF[1], tipF[2], lt * 0.15, lt * 0.15]
          ], 4, 4, mix(c.a, c.d, 0.52), { round: [0.06, 0.08] });
          elF('skin', kx, Math.max(0.009, pMidY * 0.35), kZ, lt * 0.21, Math.max(0.009, lt * 0.11), lt * 0.26, padDark, { seg: 4 });
          rrF('horn', [
            [tipF[0], tipF[1], tipF[2] - lt * 0.16, lt * 0.135, lt * 0.135],
            [tx, Math.max(0.014, lt * 0.20), tipF[2] + lt * 0.52, lt * 0.085, lt * 0.085],
            [tx, 0.005, tipF[2] + lt * 1.08, 0.003, 0.003]
          ], 4, 4, 0x1a130e, { round: [0.04, 0.18] });
        }
      } else if (dg) {
        /* Fossorial spade-paw: foreleg welds seamlessly around wrist into broad reinforced metacarpal shovel + 4 curved 'horn' digging claws */
        const pW = lt * 1.15 * m * 0.64, pY = Math.max(0.028, lt * 0.50);
        rrF(shaftFam, baseShaft.concat([
          [ankle[0], ankY * 1.04, ankle[2] - rAnk * 0.02, rAnk * 0.96, rAnk * 0.74],
          [ankle[0], Math.max(pY + lt * 0.14, rAnk * 0.72), ankle[2] + lt * 0.62, lerp(rAnk, pW, 0.62), Math.min(pY * 0.92, lt * 0.42)],
          [ankle[0], pY, ankle[2] + lt * 1.55, pW * 1.08, Math.min(pY * 0.80, lt * 0.34)]
        ]), 12, limbNs, null, { footUp: true, round: [0.14, 0.10], colf: limbCol(0.42) });
        elF('skin', ankle[0], 0.013, ankle[2] + lt * 0.92, pW * 0.92, 0.013, lt * 0.88, 0x1c1512, { seg: 5 });
        for (let di = 0; di < 4; di++) {
          const u = (di - 1.5) / 1.5, cScale = Math.abs(u) < 0.8 ? 1.0 : 0.78;
          const cx0 = ankle[0] + u * pW * 0.68, cx1 = ankle[0] + u * pW * 0.86;
          el(cx0, pY + lt * 0.06, ankle[2] + lt * 1.36, lt * 0.34 * cScale, lt * 0.28 * cScale, lt * 0.32, mix(c.a, c.d, 0.52), { seg: 4 });
          rrF('horn', [
            [cx0, pY, ankle[2] + lt * 1.12, lt * 0.34 * cScale, lt * 0.28 * cScale],
            [lerp(cx0, cx1, 0.55), Math.max(lt * 0.24, pY * 0.80), ankle[2] + lt * (1.15 + 1.55 * cScale), lt * 0.24 * cScale, lt * 0.20 * cScale],
            [cx1, 0.008, ankle[2] + lt * (1.15 + 3.05 * cScale), lt * 0.055, 0.006]
          ], 4, 5, 0x1e1712, { round: [0.08, 0.2] });
        }
      } else if (isSynapsidFoot) {
        /* Pachyderm / Synapsid Heavy Foot (burden-beast, frost-trunker, scytheback, ember-bull, halite-sifter): leg shaft flares seamlessly into broad synapsid cushion + nail-hooves */
        const fW = rAnk * 1.36, fL = rAnk * 1.54, soleH = Math.max(0.024, Math.min(ankY * 0.56, rAnk * 0.54));
        rrF(shaftFam, baseShaft.concat([
          [ankle[0], ankY * 1.06, ankle[2] - rAnk * 0.02, rAnk * 0.98, rAnk * 0.74],
          [ankle[0], Math.max(soleH * 1.36, rAnk * 0.76), ankle[2] + fL * 0.30, lerp(rAnk, fW, 0.60), soleH * 0.88],
          [ankle[0], Math.max(soleH * 0.96, rAnk * 0.52), ankle[2] + fL * 0.88, fW * 0.92, soleH * 0.70]
        ]), 12, limbNs, null, { footUp: true, round: [0.14, 0.12], colf: limbCol(0.38) });
        elF('skin', ankle[0], soleH * 0.24, ankle[2] + fL * 0.34, fW * 1.00, soleH * 0.24, fL * 0.78, mix(c.d, 0x181310, 0.52), { seg: 6 });
        const nToes = (fam === 'skin' && !o.pillar) ? 4 : 3;
        for (let ti = 0; ti < nToes; ti++) {
          const u = (ti - (nToes - 1) * 0.5) / ((nToes - 1) * 0.5);
          const nx = ankle[0] + u * fW * 0.62, nz = ankle[2] + fL * (0.88 - 0.18 * u * u), tw = fW * (nToes === 4 ? 0.24 : 0.29);
          el(nx * 0.84 + ankle[0] * 0.16, soleH * 0.80, nz - fL * 0.28, tw * 1.14, soleH * 0.58, fL * 0.30, mix(c.a, c.d, 0.46), { seg: 4 });
          rrF('hoof', [
            [nx * 0.84 + ankle[0] * 0.16, soleH * 0.80, nz - fL * 0.38, tw * 1.05, soleH * 0.60],
            [nx, soleH * 0.52, nz + fL * 0.04, tw * 0.92, soleH * 0.44],
            [nx + u * fW * 0.05, Math.max(0.008, soleH * 0.18), nz + fL * 0.28, tw * 0.62, Math.max(0.007, soleH * 0.16)]
          ], 3, 5, 0x261e18, { round: [0.1, 0.18] });
        }
      } else {
        /* Cursorial / Chitinous Tarsal Foot (dune-runner, cinder-crawler, dunewalker): tibia welds seamlessly around ankle into tarsus + 3 toes + curved claws */
        const fW = Math.max(rAnk * 1.16, lt * 1.04), soleH = Math.max(0.018, Math.min(ankY * 0.52, lt * 0.44)), kZ = ankle[2] + lt * 1.18;
        rrF(shaftFam, baseShaft.concat([
          [ankle[0], ankY * 1.06, ankle[2] - rAnk * 0.02, rAnk * 0.96, rAnk * 0.74],
          [ankle[0], Math.max(soleH * 1.32, rAnk * 0.72), ankle[2] + lt * 0.45, lerp(rAnk, fW, 0.58), soleH * 0.86],
          [ankle[0], Math.max(soleH * 0.94, rAnk * 0.48), kZ, fW * 0.96, soleH * 0.68]
        ]), 12, limbNs, null, { footUp: true, round: [0.14, 0.10], colf: limbCol(0.38) });
        elF('skin', ankle[0], Math.max(0.008, soleH * 0.28), ankle[2] + lt * 0.60, fW * 0.92, Math.max(0.008, soleH * 0.28), lt * 0.78, 0x1b1512, { seg: 5 });
        for (let d = -1; d <= 1; d++) {
          const tx0 = ankle[0] + d * fW * 0.48, tx1 = ankle[0] + d * fW * 0.68, extra = d === 0 ? lt * 0.32 : 0;
          const knT = [lerp(tx0, tx1, 0.52), soleH * 0.68, kZ + lt * 0.46 + extra * 0.45];
          const tipT = [lerp(tx0, tx1, 0.82), soleH * 0.44, kZ + lt * 0.88 + extra * 0.75];
          rrF(shaftFam, [
            [tx0, soleH * 0.80, kZ - lt * 0.34, lt * 0.29, soleH * 0.62],
            [knT[0], knT[1], knT[2], lt * 0.23, soleH * 0.50],
            [tipT[0], tipT[1], tipT[2], lt * 0.17, soleH * 0.36]
          ], 3, 4, mix(c.a, c.d, 0.46), { round: [0.06, 0.10] });
          rrF(hasChitin ? 'chitin' : 'horn', [
            [tipT[0], tipT[1], tipT[2] - lt * 0.12, lt * 0.16, lt * 0.15],
            [tx1, Math.max(0.010, soleH * 0.30), kZ + lt * 1.18 + extra * 0.9, lt * 0.095, lt * 0.095],
            [tx1 + d * lt * 0.06, 0.005, kZ + lt * 1.48 + extra, 0.003, 0.003]
          ], 4, 4, 0x1a130e, { round: [0.04, 0.18] });
        }
        /* Rooted posterior tarsal / calcaneal spur */
        const spY = Math.max(0.010, o.hook == null ? soleH * 0.32 : o.hook);
        coF(hasChitin ? 'chitin' : 'horn', [ankle[0], ankY * 0.56, ankle[2] - rAnk * 0.08], [ankle[0], spY, ankle[2] - rAnk * 0.58 - (o.hook == null ? lt * 0.32 : o.hook * 0.35)], lt * 0.24, 0.003, 0x1a1410, 4);
      }
    });
  }
  A.anchor('lead', k.Q([0, hy, hz + hb.l])); A.anchor('headRoot', k.Q([0, hy, headPivZ])); A.anchor('tailRoot', k.Q([0, yb - ab.dy, -ab.z - ab.l]));
}
const FA_WD_HX = { legs: 6, gait: { type: 'hexapod', freq: 1.4, stride: 0.4 }, hexs: 1 };
faWdAnimal(Object.assign({}, FA_WD_HX, { biomes: ['sedesert', 'eastabyss', 'ebadlands'], koppen: ['BWh', 'BSh', 'BWk'], aridity: ['arid', 'semiarid'], climate: ['tropic', 'temperate'], key: 'dune-runner', name: 'Dune runner', kind: faWdHex, dim: [2.20, 2.91, 1.30], mass: 90, meat: 30, extra: { chitin: { amount: 4, note: 'a long-legged beetle\'s plates: light, pale, sun-reflecting' } }, tags: { diet: 'omnivore', feeding: 'mixed', temperament: 'skittish', activity: 'diurnal', habitat: ['ground'], locomotion: ['walks', 'runs'] },
  note: 'a long-legged, pale, narrow-bodied runner the size of a pony that crosses the open dunes on stilt limbs at noon, hunting lizards and carrion; the long limbs lift it off the hot sand', herd: 'alone, or a few on a carcass', life: [1, 6, 80, 40], speed: { walk: 1.5, run: 14 }, flee: 12, aggr: 0.3, gait: { type: 'hexapod', freq: 2.4, stride: 0.6 }, grazePitch: 0.1,
  spec: { stock: 1.4, amb: true, chitinArmor: true, frillStyle: 'crest', fam: 'sleek', yb: 1.0, th: { w: 0.17, h: 0.15, l: 0.28 }, ab: { w: 0.15, h: 0.13, l: 0.4, z: 0.38, dy: 0.04 }, hd: { w: 0.12, h: 0.1, l: 0.16 }, tail: { len: 0.9 }, R: 0.78, Hh: 1.1, lt: 0.046, pat: (x, y, z) => (Math.abs(x) < 0.02 && z < 0 ? 0x6a4a28 : null) },
  variants: [['sand', { a: 0xd8c088, b: 0xf0e4c0, m: 0xe8d8a8, d: 0x8a6a38 }], ['pale', { a: 0xe8dcc0, b: 0xf6f0e0, m: 0xf0e8d0, d: 0xa88a58 }], ['rust', { a: 0xb86a38, b: 0xe0b890, m: 0xc88a58, d: 0x6a3418 }]] }));
faWdAnimal(Object.assign({}, FA_WD_HX, { biomes: ['xanadu', 'ehighlands', 'nhighlands'], koppen: ['ET', 'Dfc', 'BSk'], aridity: ['semiarid', 'subhumid'], climate: ['cold'], key: 'frost-trunker', name: 'Frost trunker', kind: faWdHex, dim: [1.6, 2.0, 1.0], mass: 160, meat: 60, hide: 0, extra: { wool: { amount: 3, note: 'the fur-like hairs: felted into the plateau tents' } }, tags: { diet: 'herbivore', feeding: 'browser', temperament: 'docile', activity: 'diurnal', habitat: ['ground', 'rock'], locomotion: ['walks'] },
  note: 'a stocky, furred, long-snouted grazer of the cold plateaus, its pale coat thick as a yak\'s; it gnaws cushion-plants and lichen with its flexible snout and shelters in the snow', herd: 'bands of a dozen', life: [3, 15, 30, 90], speed: { walk: 0.6, run: 3 }, flee: 5, aggr: 0.1, gait: { type: 'hexapod', freq: 1.0, stride: 0.25 }, grazePitch: 0.5,
  spec: { stock: 1.05, amb: true, pachy: true, frillStyle: 'mane', fam: 'shag', yb: 0.6, th: { w: 0.32, h: 0.28, l: 0.36 }, ab: { w: 0.36, h: 0.3, l: 0.5, z: 0.42, dy: 0.02 }, hd: { w: 0.18, h: 0.16, l: 0.2 }, snout: 0.55, R: 0.7, Hh: 0.55, lt: 0.06, shellDome: true },
  variants: [['white', { a: 0xe8e6de, b: 0xf6f4ee, m: 0xc8c4b8, d: 0x9a968a }], ['grey', { a: 0xa8a49a, b: 0xd0ccc0, m: 0x8a867a, d: 0x5a564c }], ['brown', { a: 0x8a6a48, b: 0xc8a880, m: 0x6a4a2c, d: 0x3a2814 }]] }));
faWdAnimal(Object.assign({}, FA_WD_HX, { biomes: ['swlowlands', 'hyperjungle', 'nwlowlands'], koppen: ['Af', 'Am', 'Cfa'], aridity: ['humid'], climate: ['tropic', 'hypertropic', 'temperate'], key: 'marsh-strider', name: 'Marsh strider', kind: faWdHex, dim: [3.06, 3.25, 1.73], mass: 12, tags: { riparian: 'riparian', diet: 'carnivore', feeding: 'predator', temperament: 'wary', activity: 'cathemeral', habitat: ['water', 'marsh', 'shallows'], locomotion: ['walks'] }, sch: 'hunt',
  note: 'a gaunt, long-limbed wader of the Dalab marshes and the hyperjungle\'s backwaters, skating and wading the shallows on six slender limbs; it takes drowning insects and small fish', herd: 'a raft of a dozen on a pool', life: [0.3, 1, 200, 30], speed: { walk: 1.0, run: 6 }, flee: 8, aggr: 0.4, gait: { type: 'centaur', freq: 1.6, stride: 0.6 }, grazePitch: 0.1,
  spec: { stock: 1.55, amb: true, fam: 'skin', yb: 1.15, th: { w: 0.09, h: 0.07, l: 0.3 }, ab: { w: 0.07, h: 0.06, l: 0.4, z: 0.4, dy: 0.0 }, hd: { w: 0.07, h: 0.06, l: 0.12 }, tail: { len: 0.9 }, R: 1.25, Hh: 1.3, lt: 0.03 },
  variants: [['olive', { a: 0x5a6a38, b: 0xc8d090, m: 0x8a9a58, d: 0x2a3418 }], ['brown', { a: 0x6a5238, b: 0xc8b090, m: 0x8a6a44, d: 0x3a2814 }], ['black', { a: 0x1e2224, b: 0x6a7278, m: 0x3a4248, d: 0x0a0c0e }]] }));
faWdAnimal(Object.assign({}, FA_WD_HX, { biomes: ['rift', 'throne'], koppen: ['X', 'H'], aridity: ['arid'], climate: ['temperate'], key: 'cavern-leaper', name: 'Cavern leaper', kind: faWdHex, dim: [2.2, 3.4, 1.9], mass: 70, meat: 25, tags: { diet: 'omnivore', feeding: 'detritivore', temperament: 'skittish', activity: 'nocturnal', habitat: ['rock', 'ground', 'burrow'], locomotion: ['walks', 'leaps'] },
  note: 'a pale, small-eyed leaper of the lava tubes and the Rift\'s caves, with hind limbs like cranes\' and long trailing feelers; it feeds on guano and fungus-mats and springs from the dark', herd: 'a colony of fifty', life: [1, 5, 60, 35], speed: { walk: 1.0, run: 9 }, flee: 10, aggr: 0.2, gait: { type: 'centaur', freq: 1.8, stride: 0.5 }, grazePitch: 0.2,
  spec: { stock: 1.3, amb: true, fam: 'skin', yb: 0.8, th: { w: 0.2, h: 0.2, l: 0.35 }, ab: { w: 0.2, h: 0.18, l: 0.5, z: 0.4, dy: 0.03 }, hd: { w: 0.13, h: 0.14, l: 0.2 }, whisk: 1.2, R: 1.0, Hh: 0.8, lt: 0.05, hindBig: true },
  variants: [['pale', { a: 0xe0d8c0, b: 0xf0ead8, m: 0xd0c8a8, d: 0x9a9070 }], ['tan', { a: 0xb8a078, b: 0xd8c8a0, m: 0xa89068, d: 0x6a583a }], ['violet', { a: 0x9a8ab0, b: 0xc8c0d8, m: 0x8a7aa0, d: 0x4a3a60 }]] }));
faWdAnimal(Object.assign({}, FA_WD_HX, { biomes: ['throne', 'geyser', 'crater-drylands'], koppen: ['H', 'BSh', 'Aw'], aridity: ['semiarid', 'arid'], climate: ['tropic', 'temperate'], key: 'cinder-crawler', name: 'Cinder crawler', kind: faWdHex, dim: [1.60, 2.50, 0.83], mass: 55, meat: 0, extra: { chitin: { amount: 5, note: 'heat-hardened plates: the vent-folk\'s furnace tools' } }, tags: { diet: 'omnivore', feeding: 'scavenger', temperament: 'wary', activity: 'cathemeral', habitat: ['rock', 'ground'], locomotion: ['walks', 'runs'] },
  note: 'a flat, black, armoured crawler as big as a dog that lives on the warm flows and the vent country, its plates cracked with orange where the heat shows through; it scavenges everything the eruptions kill', herd: 'swarms of a hundred round a fresh vent', life: [1, 8, 40, 30], speed: { walk: 1.2, run: 10 }, flee: 8, aggr: 0.2, gait: { type: 'centaur', freq: 2.2, stride: 0.5 }, grazePitch: 0.2,
  spec: { stock: 1.2, amb: true, chitinArmor: true, emberSeams: 0xff6a1e, fam: 'scale', yb: 0.4, th: { w: 0.3, h: 0.1, l: 0.4 }, ab: { w: 0.32, h: 0.1, l: 0.5, z: 0.45, dy: 0.0 }, hd: { w: 0.14, h: 0.08, l: 0.14 }, tail: { len: 0.7 }, R: 0.8, Hh: 0.4, lt: 0.035, pat: (x, y, z) => (faNoise(x * 14, y * 14, z * 14) > 0.7 ? 0xff7a2a : null) },
  variants: [['black, orange-cracked', { a: 0x1e1a18, b: 0x3a322e, m: 0x2a2420, d: 0x0e0c0a }], ['dark red', { a: 0x4a1c14, b: 0x6a3024, m: 0x5a2418, d: 0x1c0a06 }]] }));
faWdAnimal(Object.assign({}, FA_WD_HX, { biomes: ['nwlowlands', 'swbay', 'nhighlands'], koppen: ['Cfb', 'Aw', 'Dfb'], aridity: ['subhumid'], climate: ['temperate', 'tropic'], key: 'plains-hopper', name: 'Plains hopper', kind: faWdHex, dim: [1.59, 2.80, 1.58], mass: 40, meat: 18, tags: { diet: 'herbivore', feeding: 'grazer', temperament: 'skittish', activity: 'diurnal', habitat: ['ground'], locomotion: ['walks', 'leaps'] },
  note: 'a pony-sized, long-legged grazer of the plains, leaping fifteen metres on its jumping hind limbs; the herders burn the stubble to deny it the pasture', herd: 'swarms of a hundred', life: [0.5, 3, 150, 30], speed: { walk: 1.0, run: 9 }, flee: 15, aggr: 0.1, gait: { type: 'centaur', freq: 1.6, stride: 0.5 }, grazePitch: 0.6,
  spec: { stock: 1.25, amb: true, fam: 'coat', yb: 0.85, th: { w: 0.15, h: 0.14, l: 0.3 }, ab: { w: 0.14, h: 0.12, l: 0.55, z: 0.5, dy: 0.02 }, hd: { w: 0.12, h: 0.14, l: 0.2 }, tail: { len: 0.8 }, R: 0.8, Hh: 0.7, lt: 0.028, hindBig: true, elytra: { h: 0.4, l: 1.1 } },
  variants: [['green', { a: 0x6a9a3a, b: 0xc8e090, m: 0x8aba4a, d: 0x2a4a1a }], ['straw', { a: 0xb8a060, b: 0xe8dca8, m: 0xc8b070, d: 0x6a5a28 }], ['brown', { a: 0x7a5a38, b: 0xb8a078, m: 0x8a6a44, d: 0x3a2a14 }]] }));
faWdAnimal(Object.assign({}, FA_WD_HX, { biomes: ['ringsea', 'swbay', 'nwbay'], koppen: ['Af', 'Am', 'Cfb'], aridity: ['humid'], climate: ['tropic', 'temperate'], key: 'tide-crawler', name: 'Tide crawler', kind: faWdHex, dim: [1.4, 2.2, 0.7], mass: 50, meat: 20, tags: { riparian: 'both', diet: 'omnivore', feeding: 'scavenger', temperament: 'wary', activity: 'cathemeral', habitat: ['shallows', 'rock', 'ground'], locomotion: ['walks', 'swims'] }, sch: 'swim',
  note: 'a barnacle-crusted, dome-shelled crawler of the Ring Sea\'s rocky shores, grazing the tide-line wrack and holding its breath under the waves; the shell is a rock pool in miniature', herd: 'a hundred to a rock', life: [2, 12, 50, 40], speed: { walk: 0.6, run: 3 }, flee: 4, aggr: 0.1, gait: { type: 'centaur', freq: 1.4, stride: 0.3 }, grazePitch: 0.3, data: { swim: { freq: 0.8, amp: 0.1, axis: 'x' } },
  spec: { stock: 1.15, amb: true, chitinArmor: true, fam: 'scale', yb: 0.4, th: { w: 0.26, h: 0.18, l: 0.34 }, ab: { w: 0.3, h: 0.2, l: 0.45, z: 0.4, dy: 0.0 }, hd: { w: 0.14, h: 0.1, l: 0.14 }, tail: { len: 0.4 }, R: 0.7, Hh: 0.35, lt: 0.04, shellDome: true, pat: (x, y, z) => (faNoise(x * 18, y * 18, z * 18) > 0.66 ? 0xe8e4d8 : null) },
  variants: [['slate', { a: 0x3a4650, b: 0x6a7884, m: 0x4a5864, d: 0x1a242c }], ['green', { a: 0x3a5a48, b: 0x6a8a78, m: 0x4a6a58, d: 0x1a3024 }], ['brown', { a: 0x5a4a38, b: 0x8a7a68, m: 0x6a5a48, d: 0x2a2014 }]] }));
faWdAnimal(Object.assign({}, FA_WD_HX, { biomes: ['ebadlands', 'sedesert', 'crater-drylands'], koppen: ['BSk', 'BWk', 'BSh'], aridity: ['arid', 'semiarid'], climate: ['temperate'], key: 'badland-digger', name: 'Badland digger', kind: faWdHex, dim: [1.40, 2.29, 0.90], mass: 60, meat: 22, tags: { diet: 'omnivore', feeding: 'detritivore', temperament: 'defensive', activity: 'nocturnal', habitat: ['burrow', 'ground', 'rock'], locomotion: ['walks', 'burrows'] },
  note: 'a furred, spade-handed burrower the size of a badger, tunnelling the badland clay for roots and grubs and surfacing at night; its burrows undermine the scarps', herd: 'alone, a burrow to a digger', life: [1, 6, 100, 30], speed: { walk: 0.6, run: 4 }, flee: 3, aggr: 0.4, gait: { type: 'hexapod', freq: 1.4, stride: 0.3 }, grazePitch: 0.3,
  spec: { stock: 1.1, amb: true, chitinArmor: true, pachy: true, fam: 'coat', yb: 0.5, th: { w: 0.26, h: 0.24, l: 0.5 }, ab: { w: 0.24, h: 0.2, l: 0.5, z: 0.5, dy: 0.02 }, hd: { w: 0.13, h: 0.12, l: 0.16 }, snout: 0.35, R: 0.6, Hh: 0.4, lt: 0.035, digger: true },
  variants: [['clay brown', { a: 0x7a5a38, b: 0xa88858, m: 0x4a3418, d: 0x3a2814 }], ['grey', { a: 0x6a6860, b: 0x9a988c, m: 0x3a3830, d: 0x2a2820 }], ['red clay', { a: 0x8a4a30, b: 0xb88868, m: 0x4a2014, d: 0x3a1a10 }]] }));

/* ---------------------------------------------------------------- hexapods after the reference plates (2026-10-13): five large forms */
faWdAnimal(Object.assign({}, FA_WD_HX, { biomes: ['crater-drylands', 'sedesert', 'ebadlands'], koppen: ['BSk', 'BWk', 'BSh'], aridity: ['arid', 'semiarid'], climate: ['temperate'], key: 'scytheback', name: 'Scytheback', kind: faWdHex, dim: [6.00, 8.00, 6.11], mass: 6000, meat: 1800, hide: 0, extra: { chitin: { amount: 300, note: 'the scythe-blades and shell plates: the badland smiths\' finest stock, curved blades a man could not lift' } }, tags: { diet: 'omnivore', feeding: 'mixed', temperament: 'defensive', activity: 'diurnal', habitat: ['ground', 'rock'], locomotion: ['walks'] },
  note: 'a vast, domed, rock-skinned armoured creature of the badlands and the crater drylands, walking in herds of hundreds on six banded pillar legs, trunk-like mandibles sweeping the ground for lichen and carrion, and two huge curved scythe-blades swept back over the shell, which it uses to rake roots and to fight', herd: 'migrating herds of two hundred, calves under the cows', life: [12, 120, 60, 200], speed: { walk: 0.8, run: 3 }, flee: 20, aggr: 0.4, gait: { type: 'hexapod', freq: 0.5, stride: 1.0 }, grazePitch: 0.5,
  spec: { amb: true, fam: 'scale', yb: 2.2, th: { w: 0.9, h: 0.8, l: 1.0 }, ab: { w: 1.0, h: 0.9, l: 1.3, z: 1.2, dy: 0.1 }, hd: { w: 0.5, h: 0.45, l: 0.55 }, trunks: 0.8, pillar: true, lt: 0.32, R: 1.9, Hh: 1.6, shellDome: 0.45, scythes: { len: 2.8, w: 0.4 }, pat: (x, y, z) => (faNoise(x * 6, y * 6, z * 6) > 0.72 ? 0xa83a6a : (faNoise(x * 3, y * 3, z * 3) > 0.6 ? 0x4a5a3a : null)) },
  variants: [['slate and moss', { a: 0x6a6a58, b: 0x8a8a74, m: 0x4a4a3a, d: 0x3a3a2e }], ['rust', { a: 0x7a5a3a, b: 0xa08a68, m: 0x5a3a24, d: 0x3a2814 }], ['grey, violet-flecked', { a: 0x6a6870, b: 0x8a8890, m: 0x484650, d: 0x2a2830 }]] }));
faWdAnimal(Object.assign({}, FA_WD_HX, { biomes: ['rift', 'ebadlands'], koppen: ['X', 'BSk'], aridity: ['arid'], climate: ['temperate'], key: 'hookstalker', name: 'Hookstalker', kind: faWdHex, dim: [8.0, 8.0, 6.0], mass: 900, meat: 200, tags: { diet: 'carnivore', feeding: 'predator', temperament: 'aggressive', activity: 'crepuscular', habitat: ['ground', 'rock'], locomotion: ['walks', 'runs'] }, sch: 'hunt',
  note: 'a gaunt, long-limbed, primate-like stalker of the open Rift and the badlands: a small furred body slung between six impossibly long angular limbs that end in hooked, four-fingered hands, a round, brow-ridged, forward-eyed head and a long prehensile tail; it strides over a herd and hooks a straggler up', herd: 'alone, or a loose pack at a herd', life: [6, 40, 4, 150], speed: { walk: 1.5, run: 12 }, flee: 10, aggr: 0.8, gait: { type: 'centaur', freq: 0.9, stride: 1.4 }, grazePitch: 0.2,
  spec: { stock: 1.25, amb: true, primate: true, fam: 'coat', yb: 2.9, th: { w: 0.6, h: 0.56, l: 0.8 }, ab: { w: 0.42, h: 0.38, l: 0.65, z: 0.6, dy: 0.1 }, hd: { w: 0.4, h: 0.36, l: 0.44 }, tail: { len: 3.4 }, R: 1.7, Hh: 3.1, lt: 0.17, pat: (x, y, z) => (y < 0 ? 0x8a7a68 : null) },
  variants: [['dark brown', { a: 0x3a2c22, b: 0x6a5a48, m: 0x2a2018, d: 0x1c1410 }], ['ash grey', { a: 0x6a6a68, b: 0x9a9a94, m: 0x4a4a48, d: 0x2e2e2c }], ['rust', { a: 0x7a3e24, b: 0xa8704a, m: 0x4a2414, d: 0x2e160c }]] }));
faWdAnimal(Object.assign({}, FA_WD_HX, { biomes: ['hyperjungle', 'swlowlands'], koppen: ['Af', 'Am'], aridity: ['humid'], climate: ['hypertropic', 'tropic'], key: 'reedneck', name: 'Reedneck', kind: faWdHex, dim: [4.00, 7.95, 7.00], mass: 2500, meat: 900, hide: 0, tags: { diet: 'herbivore', feeding: 'browser', temperament: 'wary', activity: 'diurnal', habitat: ['ground', 'marsh', 'canopy'], locomotion: ['walks'] },
  note: 'a giant, long-necked hexapod browser of the hyperjungle\'s fern-palm glades, reaching its flat, plated head into the crowns and trailing a spray of whisker-tendrils that feel for the leaves; it wades the shallows and stands on four of its six legs to reach up', herd: 'herds of eight along a river', life: [10, 70, 1, 380], speed: { walk: 1.2, run: 6 }, flee: 25, aggr: 0.1, gait: { type: 'centaur', freq: 0.6, stride: 1.2 }, grazePitch: 0.1,
  spec: { stock: 1.15, amb: true, fam: 'skin', yb: 2.3, th: { w: 0.6, h: 0.6, l: 1.0 }, ab: { w: 0.6, h: 0.55, l: 1.1, z: 1.0, dy: 0.1 }, neck: { len: 1.2, rise: 2.8, w: 0.22 }, hd: { w: 0.22, h: 0.17, l: 0.5 }, whisk: 1.2, tail: { len: 1.4 }, R: 1.6, Hh: 1.5, lt: 0.14, midShort: true },
  variants: [['olive', { a: 0x6a6a28, b: 0x9a9a5a, m: 0x4a4a1a, d: 0x2a3a1a }], ['ochre', { a: 0x9a7a30, b: 0xc0a058, m: 0x6a5018, d: 0x3a2c10 }], ['teal', { a: 0x3a6a62, b: 0x6a9a8a, m: 0x244a42, d: 0x12302a }]] }));
faWdAnimal(Object.assign({}, FA_WD_HX, { biomes: ['rift', 'throne'], koppen: ['X', 'H'], aridity: ['arid', 'semiarid'], climate: ['temperate'], key: 'gapemaw', name: 'Gapemaw', kind: faWdHex, dim: [4.5, 7.0, 4.0], mass: 3500, meat: 0, tags: { diet: 'carnivore', feeding: 'predator', temperament: 'aggressive', activity: 'cathemeral', habitat: ['ground', 'rock'], locomotion: ['walks', 'runs'] }, sch: 'hunt',
  note: 'a bulky, pale, red-striped six-limbed predator of the Rift\'s spore-forests, built round a vast hinged maw lined with white teeth; it ambushes among the giant lace-caps and swallows a stalker whole', herd: 'alone', life: [8, 50, 2, 200], speed: { walk: 1.0, run: 9 }, flee: 3, aggr: 0.9, gait: { type: 'centaur', freq: 0.8, stride: 0.9 }, grazePitch: 0.3,
  spec: { amb: true, fam: 'skin', yb: 1.6, th: { w: 0.9, h: 0.8, l: 1.0 }, ab: { w: 0.9, h: 0.75, l: 1.2, z: 1.1, dy: 0.05 }, hd: { w: 0.62, h: 0.5, l: 0.7 }, maw: 0.22, pillar: true, lt: 0.3, R: 1.4, Hh: 1.1, tail: { len: 1.0 }, pat: (x, y, z) => (Math.sin(z * 7 + y * 3) > 0.62 ? 0xb83a46 : null) },
  variants: [['white, red-striped', { a: 0xe0d8d4, b: 0xf0e8e4, m: 0xc8b8b4, d: 0x9a8a88 }], ['grey, blood-striped', { a: 0xa8a4a4, b: 0xc8c4c4, m: 0x8a8484, d: 0x5a5454 }], ['bone and violet', { a: 0xd8d0c4, b: 0xe8e0d4, m: 0xb0a8c0, d: 0x8a809a }]] }));
faWdAnimal(Object.assign({}, FA_WD_HX, { biomes: ['crater-drylands', 'ebadlands', 'xanadu'], koppen: ['BSk', 'BWk', 'ET'], aridity: ['arid', 'semiarid'], climate: ['temperate', 'cold'], key: 'clubback', name: 'Clubback', kind: faWdHex, dim: [4.5, 8.0, 6.0], mass: 4500, meat: 1500, tags: { diet: 'herbivore', feeding: 'browser', temperament: 'docile', activity: 'diurnal', habitat: ['ground', 'rock'], locomotion: ['walks'] },
  note: 'a heavy, brown, smooth-skinned hexapod of the red deserts with a fan of club-ended spines on its back, which it flushes and rattles to display and to shed heat, a spade-shaped snout for rooting the hard desert shrubs, and thick pillar legs', herd: 'small groups of six, a bull with his cows', life: [12, 90, 1, 380], speed: { walk: 0.9, run: 4 }, flee: 15, aggr: 0.2, gait: { type: 'hexapod', freq: 0.6, stride: 1.0 }, grazePitch: 0.6,
  spec: { amb: true, fam: 'scale', yb: 1.9, th: { w: 0.7, h: 0.7, l: 1.0 }, ab: { w: 0.7, h: 0.65, l: 1.3, z: 1.1, dy: 0.1 }, hd: { w: 0.36, h: 0.3, l: 0.5 }, spade: 0.9, clubs: { n: 4, len: 1.9, spread: 0.35 }, pillar: true, lt: 0.26, R: 1.4, Hh: 1.2, tail: { len: 1.7 } },
  variants: [['brown', { a: 0x6a4030, b: 0x8a5a44, m: 0x4a2a1c, d: 0x2e1a10 }], ['red-brown', { a: 0x8a4a30, b: 0xa86a4c, m: 0x5a2a1a, d: 0x3a1a10 }], ['dun', { a: 0x8a7a60, b: 0xaa9a80, m: 0x5a4a34, d: 0x3a2e1c }]] }));

/* ---------------------------------------------------------------- more six-limbed beasts after the second set of plates (2026-10-13)
   The 'centaur' gait (krator-fauna-runtime.js): the front pair are always arms, the hind pair always legs, the middle pair arms at a walk and legs at a run. */
const FA_WD_C = { legs: 6, hexs: 1 };
faWdAnimal(Object.assign({}, FA_WD_C, { biomes: ['nwlowlands', 'nhighlands', 'swlowlands', 'swbay', 'nwbay'], koppen: ['Cfb', 'Cfa', 'Aw', 'Am'], aridity: ['subhumid', 'humid'], climate: ['temperate', 'tropic'], dom: true, key: 'burden-beast', name: 'Burden beast', kind: faWdHex, dim: [2.00, 6.01, 2.20], mass: 1800, meat: 700, hide: 6, hideNote: 'thick, striped: harness, shields, boots', extra: { milk: { amount: 8, note: 'rich and fatty: cheese and butter; a cow gives for a year' } }, traits: { rideable: true, draught: true, milkable: true }, tags: { diet: 'herbivore', feeding: 'grazer', temperament: 'docile', activity: 'diurnal', habitat: ['ground', 'pen'], locomotion: ['walks', 'runs'] },
  note: 'the plains peoples\' great six-limbed draught and riding beast, as massive as a hippo and built like a synapsid: a long, low, barrel body on thick pillar limbs, a broad blunt head with small tusks, a low dorsal ridge, and a striped hide; it ambles with its front pair of limbs held up like arms, and at a run drops its middle pair to the ground and bounds; it is saddled behind the shoulders', herd: 'a household keeps two; a caravan, thirty', life: [5, 40, 1, 330], speed: { walk: 1.2, run: 7 }, flee: 8, aggr: 0.1, gait: { type: 'centaur', freq: 0.9, stride: 0.9 }, grazePitch: 0.6,
  spec: { amb: true, fam: 'skin', yb: 1.15, th: { w: 0.62, h: 0.55, l: 0.9 }, ab: { w: 0.68, h: 0.58, l: 1.3, z: 1.1, dy: 0.02 }, hd: { w: 0.4, h: 0.32, l: 0.62 }, tusks: 0.35, sail: { h: 0.32 }, tail: { len: 1.3 }, R: 0.8, Hh: 0.6, lt: 0.2, pat: (x, y, z) => (Math.sin(z * 9 + y * 5) > 0.35 ? 0x3a3a68 : null) },
  variants: [['blue-striped', { a: 0xe4dcdc, b: 0xf0e8e8, m: 0x4a4a82, d: 0x3a3a68 }], ['dun, rust-striped', { a: 0xd8c8a8, b: 0xe8dcc0, m: 0x8a4a2a, d: 0x7a4a2c }], ['grey, dark-striped', { a: 0xc8c4c0, b: 0xdcd8d4, m: 0x4a4a4c, d: 0x3a3a3c }]] }));
faWdAnimal(Object.assign({}, FA_WD_C, { biomes: ['throne', 'crater-drylands', 'sedesert'], koppen: ['H', 'BSh', 'BSk', 'Aw'], aridity: ['semiarid', 'arid', 'subhumid'], climate: ['tropic', 'temperate'], key: 'ember-bull', name: 'Ember bull', kind: faWdHex, dim: [2.2, 5.0, 2.2], mass: 1500, meat: 600, hide: 5, tags: { diet: 'herbivore', feeding: 'grazer', temperament: 'defensive', activity: 'diurnal', habitat: ['ground', 'rock'], locomotion: ['walks', 'runs'] },
  note: 'a massive, cream-coated six-limbed grazer of the ash plains, spotted with the orange and black of old cinders, a dark armoured head and two great grey tusks; the herd bulls rear on their hind limbs and fight with their arms and tusks', herd: 'herds of thirty, a bull to ten cows', life: [6, 45, 1, 320], speed: { walk: 1.0, run: 8 }, flee: 15, aggr: 0.5, gait: { type: 'centaur', freq: 0.8, stride: 0.9 }, grazePitch: 0.5,
  spec: { amb: true, fam: 'skin', yb: 1.2, th: { w: 0.66, h: 0.6, l: 0.9 }, ab: { w: 0.62, h: 0.55, l: 1.2, z: 1.1, dy: 0.05 }, hd: { w: 0.4, h: 0.34, l: 0.55 }, tusks: 0.55, sail: { h: 0.2 }, tail: { len: 1.0 }, R: 0.85, Hh: 0.6, lt: 0.2, pat: (x, y, z) => (faNoise(x * 4, y * 4, z * 4) > 0.58 ? (faNoise(x * 9, y * 9, z * 9) > 0.5 ? 0xe8601a : 0x2a1a14) : null) },
  variants: [['cream, orange-spotted', { a: 0xe8dcb0, b: 0xf0e8c8, m: 0xe8601a, d: 0x4a2a1c }], ['grey, red-spotted', { a: 0xb8b0a4, b: 0xd0c8bc, m: 0xc8381a, d: 0x3a2a24 }], ['dun', { a: 0xc8b890, b: 0xdccca8, m: 0xa8501a, d: 0x4a3420 }]] }));
faWdAnimal(Object.assign({}, FA_WD_C, { biomes: ['swlowlands', 'hyperjungle'], koppen: ['Af', 'Am'], aridity: ['humid'], climate: ['tropic', 'hypertropic'], key: 'horncrest', name: 'Horncrest', kind: faWdHex, dim: [2.02, 6.00, 2.46], mass: 700, meat: 200, hide: 3, tags: { diet: 'carnivore', feeding: 'predator', temperament: 'aggressive', activity: 'crepuscular', habitat: ['ground', 'marsh'], locomotion: ['walks', 'runs'] }, sch: 'hunt',
  note: 'a horned, mottled orange-and-green saurian hunter of the Dalab forests, its brow horns sweeping up and forward and its cheeks studded with fleshy nodes; it stalks upright on its hind limbs and middle pair, grabbing with the front arms, and drops to a run on all but the arms', herd: 'alone, or a pair', life: [6, 40, 8, 80], speed: { walk: 1.4, run: 12 }, flee: 4, aggr: 0.8, gait: { type: 'centaur', freq: 1.0, stride: 1.1 }, grazePitch: 0.2,
  spec: { stock: 1.15, amb: true, fangs: 0.1, fam: 'scale', yb: 1.2, th: { w: 0.4, h: 0.42, l: 0.8 }, ab: { w: 0.4, h: 0.38, l: 1.0, z: 0.9, dy: 0.06 }, hd: { w: 0.28, h: 0.26, l: 0.5 }, neck: { len: 0.3, rise: 0.5, w: 0.2 }, browHorns: 0.5, cheeks: true, tail: { len: 2.0 }, R: 0.9, Hh: 0.9, lt: 0.12, eyeC: 0xc8d040, pat: (x, y, z) => (faNoise(x * 5, y * 5, z * 5) > 0.55 ? 0xe88a1a : (y < 0 ? 0xd8b8c0 : null)) },
  variants: [['orange and green', { a: 0x6a8a48, b: 0xd8b8c0, m: 0xe88a1a, d: 0x3a5a2a }], ['ochre and grey', { a: 0x8a8a70, b: 0xd8c8b8, m: 0xc89a38, d: 0x4a4a38 }], ['rust and teal', { a: 0x3a7a6a, b: 0xd0c0b0, m: 0xc8502a, d: 0x24483e }]] }));
faWdAnimal(Object.assign({}, FA_WD_C, { biomes: ['ebadlands', 'sedesert'], koppen: ['BSk', 'BWk', 'BWh'], aridity: ['arid', 'semiarid'], climate: ['temperate', 'tropic'], key: 'barbed-ravager', name: 'Barbed ravager', kind: faWdHex, dim: [4.0, 6.5, 3.4], mass: 2200, meat: 0, extra: { chitin: { amount: 80, note: 'spines and carapace plates: the badland smiths\' hardest stock' } }, tags: { diet: 'carnivore', feeding: 'predator', temperament: 'aggressive', activity: 'diurnal', habitat: ['ground', 'rock', 'burrow'], locomotion: ['walks', 'runs', 'burrows'] }, sch: 'hunt',
  note: 'a spiked, banded black-and-gold armoured hunter of the badland dunes, its back a ridge of long thorns, two heavy hooked pincer-arms held forward, and a ringed tail curling up over the back; it lies buried in the sand with only the spines showing', herd: 'alone', life: [8, 50, 6, 150], speed: { walk: 1.0, run: 8 }, flee: 3, aggr: 0.9, gait: { type: 'centaur', freq: 0.9, stride: 1.0 }, grazePitch: 0.3,
  spec: { stock: 1.05, amb: true, fangs: 0.12, fam: 'scale', yb: 1.3, th: { w: 0.7, h: 0.62, l: 0.9 }, ab: { w: 0.66, h: 0.58, l: 1.2, z: 1.0, dy: 0.05 }, hd: { w: 0.36, h: 0.3, l: 0.5 }, spikes: { n: 7, len: 0.85 }, pincers: true, tail: { len: 2.6, curl: true }, R: 1.0, Hh: 0.9, lt: 0.18, eyeC: 0xc8381a, pat: (x, y, z) => (Math.sin(z * 12) > 0.2 ? 0x2a2218 : null) },
  variants: [['black and gold', { a: 0xd8b050, b: 0xe8d090, m: 0x2a2018, d: 0x1c1610 }], ['grey and rust', { a: 0x9a8a78, b: 0xc0b09c, m: 0x3a2a20, d: 0x2a1c14 }]] }));
faWdAnimal(Object.assign({}, FA_WD_C, { biomes: ['swlowlands', 'hyperjungle', 'nwlowlands'], koppen: ['Af', 'Am', 'Cfa'], aridity: ['humid'], climate: ['tropic', 'hypertropic', 'temperate'], key: 'capstilt', name: 'Capstilt', kind: faWdHex, dim: [3.0, 5.0, 3.6], mass: 400, meat: 120, tags: { riparian: 'riparian', diet: 'omnivore', feeding: 'mixed', temperament: 'wary', activity: 'cathemeral', habitat: ['marsh', 'shallows', 'ground'], locomotion: ['walks'] },
  note: 'a spindly, pale, speckled wader of the swamp-forest pools, standing on thin angular limbs with a vast flat oval cap for a head, tilted to shade the water; it spears fish and frogs with the tip of its snout and sieves the mud with its hands', herd: 'a dozen scattered over a pool', life: [3, 25, 3, 180], speed: { walk: 0.7, run: 5 }, flee: 12, aggr: 0.2, gait: { type: 'centaur', freq: 0.8, stride: 0.9 }, grazePitch: 0.5,
  spec: { stock: 1.35, amb: true, fam: 'skin', yb: 2.3, th: { w: 0.3, h: 0.3, l: 0.6 }, ab: { w: 0.26, h: 0.26, l: 0.6, z: 0.5, dy: 0.04 }, hd: { w: 0.16, h: 0.14, l: 0.3 }, neck: { len: 0.4, rise: 0.8, w: 0.1 }, cap: { w: 0.7, l: 0.4, t: 0.09, tilt: 0.45 }, R: 0.9, Hh: 2.0, lt: 0.1, pat: (x, y, z) => (faNoise(x * 10, y * 10, z * 10) > 0.62 ? 0x6a2a2a : null) },
  variants: [['blue-grey', { a: 0xc8c0b8, b: 0xe8e0d8, m: 0x7a8ab8, d: 0x6a4a4a }], ['pale green', { a: 0xc0c8b0, b: 0xe0e8d0, m: 0x6a9a7a, d: 0x4a5a3a }]] }));
faWdAnimal(Object.assign({}, FA_WD_C, { biomes: ['ebadlands', 'sedesert', 'crater-drylands'], koppen: ['BSk', 'BWk', 'BSh'], aridity: ['arid', 'semiarid'], climate: ['temperate'], key: 'slabhorn', name: 'Slabhorn', kind: faWdHex, dim: [4.0, 6.5, 5.5], mass: 3000, meat: 1000, hide: 8, tags: { diet: 'herbivore', feeding: 'browser', temperament: 'docile', activity: 'diurnal', habitat: ['ground', 'rock'], locomotion: ['walks'] },
  note: 'a vast, long-necked, pinkish-grey browser of the mesa country carrying a flat bony slab across its head like a pair of enormous antlers fused edge to edge, white-legged; the slab shades the head and is the rutting weapon, the herds butting slab to slab', herd: 'herds of fifteen on the mesa tops', life: [10, 60, 1, 400], speed: { walk: 1.0, run: 6 }, flee: 25, aggr: 0.2, gait: { type: 'hexapod', freq: 0.5, stride: 1.1 }, grazePitch: 0.2,
  spec: { stock: 1.1, amb: true, fam: 'skin', yb: 2.0, th: { w: 0.7, h: 0.66, l: 1.0 }, ab: { w: 0.7, h: 0.62, l: 1.2, z: 1.0, dy: 0.06 }, hd: { w: 0.26, h: 0.24, l: 0.5 }, neck: { len: 0.5, rise: 2.0, w: 0.28 }, slab: { w: 1.5, l: 0.5, t: 0.13 }, tail: { len: 1.2 }, R: 1.2, Hh: 1.1, lt: 0.22, pat: (x, y, z) => (y < -0.5 ? 0xece4e0 : null) },
  variants: [['pink-grey', { a: 0xb8a8a0, b: 0xd8ccc4, m: 0x9a8a80, d: 0x6a5a54 }], ['dun', { a: 0xc0b098, b: 0xdccdb4, m: 0xa89878, d: 0x6a5a40 }]] }));
faWdAnimal(Object.assign({}, FA_WD_C, { biomes: ['xanadu', 'nhighlands', 'ehighlands'], koppen: ['ET', 'Dfc', 'BSk'], aridity: ['semiarid', 'subhumid'], climate: ['cold'], key: 'gapebill', name: 'Gapebill', kind: faWdHex, dim: [3.0, 5.0, 2.6], mass: 800, meat: 250, tags: { diet: 'carnivore', feeding: 'predator', temperament: 'aggressive', activity: 'cathemeral', habitat: ['ground', 'rock'], locomotion: ['walks', 'runs'] }, sch: 'hunt',
  note: 'a hunched, shaggy, ochre-legged hunter of the cold highlands whose great hooked beak splits to show a blue, tooth-studded mouth; it crouches on a boulder with its heavy front arms folded and drops on the cliff-goats, pulling them in with its long-clawed hands', herd: 'alone', life: [5, 30, 3, 100], speed: { walk: 1.2, run: 10 }, flee: 3, aggr: 0.85, gait: { type: 'centaur', freq: 1.0, stride: 1.0 }, grazePitch: 0.2,
  spec: { stock: 1.1, amb: true, fam: 'shag', yb: 1.5, th: { w: 0.55, h: 0.55, l: 0.8 }, ab: { w: 0.5, h: 0.46, l: 0.9, z: 0.8, dy: 0.08 }, hd: { w: 0.34, h: 0.3, l: 0.5 }, beak: 0.5, tail: { len: 1.0 }, R: 1.0, Hh: 0.9, lt: 0.15, eyeC: 0xe8c030 },
  variants: [['purple and ochre', { a: 0x4a3e60, b: 0x8a6a40, m: 0xb08a48, d: 0x2a2038 }], ['grey and tan', { a: 0x5a5a64, b: 0xb09a70, m: 0xc8a860, d: 0x30303a }]] }));
faWdAnimal(Object.assign({}, FA_WD_C, { biomes: ['sedesert', 'eastabyss', 'ebadlands', 'crater-drylands'], koppen: ['BWh', 'BSh', 'BWk'], aridity: ['arid', 'semiarid'], climate: ['tropic', 'temperate'], dom: true, key: 'dunewalker', name: 'Dunewalker', kind: faWdHex, dim: [2.48, 7.45, 4.40], mass: 700, meat: 250, hide: 3, traits: { rideable: true, draught: true, milkable: true }, extra: { milk: { amount: 3, note: 'thin, salty, kept by the caravaners' } }, tags: { diet: 'herbivore', feeding: 'browser', temperament: 'wary', activity: 'diurnal', habitat: ['ground'], locomotion: ['walks', 'runs'] },
  note: 'the desert riders\' gaunt six-limbed mount: tall, thin-legged and long-necked, with a dragon-like head and trailing whip-feelers, a ringed tail; riders sit behind the neck; it needs no water for a week, and crosses the dunes on stilts', herd: 'a rider\'s string of three; a caravan of fifty', life: [4, 35, 1, 380], speed: { walk: 1.4, run: 10 }, flee: 10, aggr: 0.2, gait: { type: 'hexapod', freq: 0.8, stride: 1.0 }, grazePitch: 0.4,
  spec: { stock: 1.3, amb: true, fam: 'skin', yb: 2.2, th: { w: 0.34, h: 0.34, l: 0.7 }, ab: { w: 0.36, h: 0.34, l: 0.9, z: 0.7, dy: 0.05 }, hd: { w: 0.18, h: 0.16, l: 0.5 }, neck: { len: 0.5, rise: 1.4, w: 0.12 }, whisk: 1.4, tail: { len: 1.8 }, R: 0.85, Hh: 1.9, lt: 0.13, eyeC: 0xc8a838 },
  variants: [['rust', { a: 0xa86a3a, b: 0xc89860, m: 0x6a3a1c, d: 0x4a2814 }], ['black', { a: 0x2a2e28, b: 0x4a5048, m: 0x1a1c18, d: 0x0e100e }], ['sand', { a: 0xc8a870, b: 0xe0c898, m: 0x8a6a38, d: 0x5a4020 }]] }));

/* ---------------------------------------------------------------- arboreal six-limbed critters of the hyperjungle (2026-10-13)
   The centaur gait is the common one up in the boughs: the front limbs are hands, the middle limbs grip a bough or take a stride, the hind limbs carry. */
const FA_WD_HJ = { biomes: ['hyperjungle'], koppen: ['Af'], aridity: ['humid'], climate: ['hypertropic'], legs: 6 };
const FA_WD_ARB = { habitat: ['canopy', 'trunks'], locomotion: ['climbs', 'leaps', 'walks'] };
faWdAnimal(Object.assign({}, FA_WD_HJ, { key: 'canopy-runner', name: 'Canopy runner', kind: faWdHex, dim: [0.8, 2.0, 0.9], mass: 6, meat: 2, tags: Object.assign({}, FA_WD_ARB, { diet: 'omnivore', feeding: 'frugivore', temperament: 'skittish', activity: 'diurnal' }),
  note: 'a small, quick, ring-tailed six-limbed climber of the hyperjungle crowns, running along the boughs on its hind limbs and middle pair and reaching for fruit with its hands; the tail hangs and curls as a counterweight and a fifth grip', herd: 'troops of twenty', life: [1, 14, 2, 120], speed: { walk: 1.2, run: 9 }, flee: 8, aggr: 0.1, gait: { type: 'centaur', freq: 1.4, stride: 0.5 }, grazePitch: 0.3,
  spec: { stock: 1.2, amb: true, primate: true, fam: 'coat', yb: 0.42, th: { w: 0.12, h: 0.12, l: 0.24 }, ab: { w: 0.11, h: 0.1, l: 0.28, z: 0.24, dy: 0.02 }, hd: { w: 0.1, h: 0.09, l: 0.12 }, tail: { len: 0.9, hang: true }, R: 0.32, Hh: 0.32, lt: 0.03, eyeC: 0xc89a30 },
  variants: [['ochre', { a: 0xb8884a, b: 0xe8d8b0, m: 0x4a3418, d: 0x3a2a14 }], ['grey', { a: 0x8a8a84, b: 0xd8d8d0, m: 0x2a2a28, d: 0x1c1c1a }], ['russet', { a: 0x9a4a28, b: 0xd8b890, m: 0x3a1c10, d: 0x2a1408 }]] }));
faWdAnimal(Object.assign({}, FA_WD_HJ, { key: 'moss-sloth', name: 'Moss sloth', kind: faWdHex, dim: [1.81, 2.81, 1.60], mass: 90, meat: 30, tags: Object.assign({}, FA_WD_ARB, { diet: 'herbivore', feeding: 'browser', temperament: 'docile', activity: 'cathemeral', locomotion: ['climbs', 'walks'] }),
  note: 'a vast, slow, long-armed six-limbed leaf-eater of the hyperjungle trunks, its shaggy coat green with algae; it hangs by its front hands and middle pair from a bough and moves a hand at a time, coming down only to the forest floor once a week', herd: 'alone, or a mother and her young', life: [5, 40, 1, 300], speed: { walk: 0.15, run: 0.8 }, flee: 2, aggr: 0.05, gait: { type: 'centaur', freq: 0.25, stride: 0.4 }, grazePitch: 0.5,
  spec: { stock: 1.1, amb: true, hands: true, fam: 'shag', yb: 0.85, th: { w: 0.3, h: 0.3, l: 0.5 }, ab: { w: 0.3, h: 0.28, l: 0.6, z: 0.5, dy: 0.04 }, hd: { w: 0.18, h: 0.16, l: 0.24 }, tail: { len: 0.3 }, R: 0.85, Hh: 0.8, lt: 0.07, eyeC: 0x2a1c10 },
  variants: [['green-furred', { a: 0x6a7a48, b: 0x8a9a62, m: 0x3a4a2a, d: 0x2a3a1c }], ['brown', { a: 0x7a6a50, b: 0x9a8a6c, m: 0x4a3a28, d: 0x2a2014 }]] }));
faWdAnimal(Object.assign({}, FA_WD_HJ, { key: 'bough-panther', name: 'Bough panther', kind: faWdHex, dim: [1.09, 3.80, 1.30], mass: 90, meat: 25, hide: 2, tags: Object.assign({}, FA_WD_ARB, { diet: 'carnivore', feeding: 'predator', temperament: 'aggressive', activity: 'nocturnal' }), sch: 'hunt',
  note: 'a long, low, spotted six-limbed ambusher of the hyperjungle boughs, which waits above the game trails and drops with its hind limbs braced and its middle pair and hands out for the kill; the tail is a rudder', herd: 'alone', life: [3, 18, 2, 100], speed: { walk: 1.4, run: 14 }, flee: 3, aggr: 0.8, gait: { type: 'centaur', freq: 1.2, stride: 1.0 }, grazePitch: 0.2,
  spec: { stock: 1.15, amb: true, fangs: 0.07, hands: true, fam: 'coat', yb: 0.65, th: { w: 0.2, h: 0.2, l: 0.45 }, ab: { w: 0.19, h: 0.17, l: 0.55, z: 0.45, dy: 0.03 }, hd: { w: 0.15, h: 0.13, l: 0.26 }, tail: { len: 1.5 }, R: 0.5, Hh: 0.5, lt: 0.055, eyeC: 0xe8d040, pat: (x, y, z) => (faNoise(x * 9, y * 9, z * 9) > 0.62 ? 0x14140e : null) },
  variants: [['gold, black rosettes', { a: 0xb89a48, b: 0xe0d0a0, m: 0x2a2418, d: 0x1c1810 }], ['smoke grey', { a: 0x7a7a74, b: 0xb8b8b0, m: 0x2a2a28, d: 0x14140e }], ['black', { a: 0x1e1e1c, b: 0x3a3a38, m: 0x0e0e0c, d: 0x080806 }]] }));
faWdAnimal(Object.assign({}, FA_WD_HJ, { key: 'bark-skulker', name: 'Bark skulker', kind: faWdHex, dim: [1.20, 2.80, 0.57], mass: 14, meat: 5, tags: Object.assign({}, FA_WD_ARB, { diet: 'carnivore', feeding: 'insectivore', temperament: 'skittish', activity: 'nocturnal' }),
  note: 'a flat, bark-coloured six-limbed lizard-like climber of the hyperjungle trunks, clinging to the vertical with broad finger-pads, its middle pair gripping the bark and its front hands snatching at insects; it freezes flat against the trunk by day', herd: 'alone, a trunk to a skulker', life: [1, 12, 6, 55], speed: { walk: 0.4, run: 4 }, flee: 3, aggr: 0.1, gait: { type: 'centaur', freq: 1.6, stride: 0.5 }, grazePitch: 0.2,
  spec: { stock: 1.2, amb: true, hands: true, fam: 'scale', yb: 0.28, th: { w: 0.2, h: 0.08, l: 0.3 }, ab: { w: 0.2, h: 0.08, l: 0.4, z: 0.3, dy: 0.01 }, hd: { w: 0.14, h: 0.07, l: 0.22 }, tail: { len: 1.0 }, R: 0.45, Hh: 0.25, lt: 0.035, eyeC: 0xe8a030, pat: (x, y, z) => (faNoise(x * 8, y * 8, z * 8) > 0.6 ? 0x4a4a38 : null) },
  variants: [['bark grey', { a: 0x8a8070, b: 0xb0a890, m: 0x5a5242, d: 0x3a3428 }], ['moss green', { a: 0x6a7a50, b: 0x98a878, m: 0x3a4a2a, d: 0x2a3820 }], ['rust', { a: 0x8a5a38, b: 0xb88a68, m: 0x4a2c18, d: 0x3a2010 }]] }));
faWdAnimal(Object.assign({}, FA_WD_HJ, { key: 'fruit-gibber', name: 'Fruit gibber', kind: faWdHex, dim: [1.31, 2.30, 1.50], mass: 45, meat: 14, tags: Object.assign({}, FA_WD_ARB, { diet: 'herbivore', feeding: 'frugivore', temperament: 'wary', activity: 'diurnal' }),
  note: 'a heavy, noisy, bare-faced six-limbed fruit-eater of the hyperjungle mid-storey, with deft hands and a long prehensile tail; the troop barks across the glades at dawn, and the dominant male sits on the top bough with his middle pair folded', herd: 'troops of fifteen', life: [4, 28, 1, 220], speed: { walk: 1.0, run: 8 }, flee: 10, aggr: 0.3, gait: { type: 'centaur', freq: 1.0, stride: 0.7 }, grazePitch: 0.4,
  spec: { stock: 1.1, amb: true, primate: true, fam: 'coat', yb: 0.75, th: { w: 0.26, h: 0.26, l: 0.4 }, ab: { w: 0.24, h: 0.22, l: 0.45, z: 0.4, dy: 0.03 }, hd: { w: 0.2, h: 0.18, l: 0.22 }, tail: { len: 1.2, hang: true }, cheeks: true, R: 0.6, Hh: 0.65, lt: 0.065, eyeC: 0x5a3a14, pat: (x, y, z) => (y < 0 ? 0xc8b890 : null) },
  variants: [['red-brown', { a: 0x7a3a22, b: 0xc8b890, m: 0x3a1c10, d: 0x2a1408 }], ['black, white-faced', { a: 0x1e1e1e, b: 0xd8d4c8, m: 0x0e0e0e, d: 0x080808 }], ['golden', { a: 0xc89a3a, b: 0xe8d8a8, m: 0x6a4a18, d: 0x4a3010 }]] }));
faWdAnimal(Object.assign({}, FA_WD_HJ, { key: 'veil-glider', name: 'Veil glider', kind: faWdHex, dim: [2.80, 2.75, 0.90], mass: 12, meat: 4, tags: Object.assign({}, FA_WD_ARB, { diet: 'carnivore', feeding: 'insectivore', temperament: 'skittish', activity: 'diurnal', locomotion: ['climbs', 'glides', 'leaps'] }), sch: 'fly',
  note: 'a six-limbed reptilian glider of the hyperjungle trunks, a scaly, lizard-headed climber with a ribbed throat flap and, like a bat, membranes of skin stretched between its limbs: front limb to middle limb, middle to hind, and hind limb to the tail; it clings to the bark head-down and, launching, swings all six limbs out level to open the veil and glide between the hypertrees, landing flat against the next trunk', herd: 'pairs on a trunk', life: [1, 12, 4, 60], speed: { walk: 0.8, run: 5, fly: 9 }, flee: 8, aggr: 0.1, gait: { type: 'flyer', freq: 1.0, stride: 0.5, walk: 'centaur' }, data: { wings: 1, flap: { freq: 0.7, amp: 0.0, glide: 0.85, fold: 0.0, sweep: 0.0, foldScale: 0.25, roll: 0.0, tuck: 0.0 } },
  spec: { amb: true, fam: 'scale', yb: 0.5, th: { w: 0.11, h: 0.1, l: 0.3 }, ab: { w: 0.1, h: 0.09, l: 0.32, z: 0.3, dy: 0.01 }, hd: { w: 0.08, h: 0.07, l: 0.16 }, tail: { len: 1.2 }, limbWeb: { sag: 0.28 }, dewlap: 0.14, R: 0.85, Hh: 0.45, lt: 0.028, hands: true, eyeC: 0xe8a030, pat: (x, y, z) => (faNoise(x * 12, y * 12, z * 12) > 0.64 ? 0x2a3a1a : null) },
  variants: [['green, orange veils', { a: 0x5a7a3a, b: 0xb8c890, m: 0xe08a1a, d: 0x2a3c1a }], ['grey, blue veils', { a: 0x7a7a72, b: 0xc0c0b4, m: 0x4a7ac0, d: 0x34342e }], ['brown, red veils', { a: 0x7a5a38, b: 0xc8b090, m: 0xc03a2a, d: 0x3a2814 }]] }));

/* ---------------------------------------------------------------- the fang glider: a six-limbed reptilian "bat" (2026-10-13)
   Native, as big as a dire wolf: great membranes on the upper limbs (the wings), smaller, less cumbersome ones on the middle limbs, and small
   steering membranes on the hind legs, with a long rudder tail; a fanged, ambushing predator that drops from the boughs. Parts: wingL/R (upper),
   wing2L/R (middle, beating with the upper), leg0/leg1 (hind, each with its steering membrane), head, tail, ears. */
function faWdGlider(A, o) {
  const S = A.S, c = o.c, mix = faWdM, yb = 0.95, R = rows => rows.map(r => r.map(x => x * S)), co = (a, b, r0, r1, col, fam) => A.cone(fam || 'skin', [a[0] * S, a[1] * S, a[2] * S], [b[0] * S, b[1] * S, b[2] * S], r0 * S, r1 * S, col, 6), el = (x, y, z, rx, ry, rz, col, op) => A.ellip('skin', x * S, y * S, z * S, rx * S, ry * S, rz * S, col, op || { seg: 10 });
  const belly = (a, up) => mix(c.a, c.b, faHjSm(0.1, -0.6, up));
  faHjRows(A, 'scale', R([[0, yb - 0.03, -0.72, 0.09, 0.09], [0, yb, -0.38, 0.19, 0.19], [0, yb + 0.02, 0.0, 0.24, 0.25], [0, yb + 0.04, 0.34, 0.2, 0.22], [0, yb + 0.07, 0.56, 0.12, 0.14]]), 16, 18, null, { round: [0.05, 0.12], colf: (t, a, q) => (faNoise(q[0] / S * 8, q[1] / S * 8, q[2] / S * 8) > 0.64 ? mix(c.a, c.d, 0.7) : belly(a, Math.cos(a))) });
  A.part('head', [0, (yb + 0.1) * S, 0.52 * S], () => {
    A.sculptSkull('scale', {
      S: S, nt: 12, ns: 14, nTop: 2.55, lipFrac: 0.24, rictusT: 0.28, round: [0.08, 0.16],
      stations: [
        [0.48, 0.095, yb + 0.20, yb - 0.01],
        [0.66, 0.122, yb + 0.21, yb - 0.01],
        [0.82, 0.102, yb + 0.17, yb + 0.00],
        [0.95, 0.074, yb + 0.12, yb + 0.005],
        [1.04, 0.046, yb + 0.08, yb + 0.01]
      ],
      eye: [0.084, yb + 0.145, 0.74, 0.030], gaze: [0.68, 0.08, 0.73], eyeTilt: 0.14, brow: 0.42, jugal: 0.20, liner: 0.52,
      nostril: [0.020, yb + 0.075, 1.02, 0.014],
      colf: (t, a) => mix(c.a, c.b, 0.52 * faHjSm(0.05, -0.8, Math.cos(a)))
    });
    A.sculptEyes('scale', {
      S: S, eye: [0.084, yb + 0.145, 0.74, 0.030], gaze: [0.68, 0.08, 0.73], eyeTilt: 0.14,
      iris: o.eyeC == null ? 0xe8c030 : o.eyeC, sclera: 0x16100a, pupil: 'slit',
      lidTop: mix(c.a, c.d, 0.48), lidBot: mix(c.a, c.d, 0.34)
    });
    A.ellip('mouth', 0, (yb + 0.018) * S, 0.92 * S, 0.058 * S, 0.012 * S, 0.11 * S, 0x561a1e, { seg: 7 });
    for (const s of [-1, 1]) {
      co([s * 0.044, yb + 0.02, 0.97], [s * 0.048, yb - 0.125, 1.0], 0.015, 0.002, 0xf6f0e0, 'horn');
      co([s * 0.038, yb + 0.0, 1.0], [s * 0.043, yb + 0.115, 1.02], 0.010, 0.002, 0xf6f0e0, 'horn');
      for (let q = 0; q < 4; q++) co([s * 0.048, yb + 0.02, 0.76 + q * 0.05], [s * 0.048, yb - 0.025, 0.77 + q * 0.05], 0.007, 0.001, 0xe8e0c8, 'horn');
      el(s * 0.02, yb + 0.072, 1.035, 0.010, 0.008, 0.009, 0x120c0a, { seg: 5 });
    }
    for (let q = 0; q < 3; q++) co([0, yb + 0.19, 0.58 - q * 0.08], [0, yb + 0.31 - q * 0.04, 0.52 - q * 0.1], 0.02, 0.003, mix(c.m || c.d, c.a, 0.4), 'horn');
  });
  for (const s of [-1, 1]) A.part(s > 0 ? 'earL' : 'earR', [s * 0.08 * S, (yb + 0.2) * S, 0.5 * S], () => faHjPlate(A, 'membrane', (u, w) => [s * (0.08 + 0.2 * u * (1 - 0.5 * w)) * S, (yb + 0.2 + 0.4 * w * (1 - 0.3 * u)) * S, (0.5 - 0.1 * u - 0.05 * w) * S], () => [0.006 * S, 0.006 * S], 6, 6, (u, w) => mix(c.m || c.a, c.a, 0.5 * w)));
  /* a bat's wing is panels of membrane between bones: the propatagium (neck to wrist), a dactylopatagium between each pair of fingers, scalloped, and a plagiopatagium from the last finger
     back to the hip; each panel is a ruled surface between two bone lines, its free edge sagging inward */
  const L3 = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t];
  const sh = (f, ci, nu, nv) => A.sheet('membrane', (u, v) => { const q = f(u, v); return [q[0] * S, q[1] * S, q[2] * S]; }, nu || 10, nv || 10, null,
    { colf: (u, v) => { const near = Math.min(v, 1 - v) < 0.07 || u < 0.06, vein = Math.abs(Math.sin(u * 17 + ci)) * Math.abs(Math.sin(v * 3.1 + ci)) < 0.05, blot = Math.max(0, Math.sin(u * 9 + ci * 3) * Math.sin(v * 6 - ci) - 0.35);
      const base = mix(mix(c.m || c.a, c.b, 0.3 * u), c.d, 0.2 + 0.7 * blot); return near ? mix(c.d, c.m || c.a, 0.3) : (vein ? mix(c.d, base, 0.5) : (u > 0.95 ? mix(c.d, base, 0.4) : base)); } });
  const fan = (W, Fa, Fb, sag, ci) => sh((u, v) => { const ue = u * (1 - sag * Math.sin(Math.PI * v)); return L3(L3(W, Fa, ue), L3(W, Fb, ue), v); }, ci, 10, 10);
  const plag = (S0, W, B, F, sag, ci) => sh((u, v) => { const ve = v * (1 - sag * Math.sin(Math.PI * u)); return L3(L3(S0, W, u), L3(B, F, u), ve); }, ci, 12, 12);
  const prop = (S0, W, N, ci) => sh((u, v) => L3(L3(S0, W, u), L3(N, W, u), v), ci, 8, 6);
  const bone = (a, b, r0, r1) => co(a, b, r0, r1, mix(c.a, c.d, 0.4));
  const bwing = (s, S0, W, tips, B, N, ci) => {
    prop(S0, W, N, ci);
    for (let k = 0; k < tips.length - 1; k++) fan(W, tips[k], tips[k + 1], 0.3, ci + k + 1);
    plag(S0, W, B, tips[tips.length - 1], 0.22, ci + 9);
    bone(S0, W, 0.032, 0.02); for (const F of tips) bone(W, F, 0.016, 0.004);
    co(W, [W[0] + s * 0.02, W[1] + 0.1, W[2] + 0.1], 0.016, 0.003, 0x1a1410);       /* a wrist hook */
  };
  for (const s of [1, -1]) {
    const Bh = [s * 0.17, yb - 0.08, -0.56], N = [s * 0.09, yb + 0.1, 0.52];
    A.part(s > 0 ? 'wingL' : 'wingR', [s * 0.2 * S, (yb + 0.08) * S, 0.3 * S], () => bwing(s, [s * 0.2, yb + 0.08, 0.3], [s * 0.85, yb + 0.28, 0.22], [[s * 1.7, yb + 0.3, 0.12], [s * 1.95, yb + 0.22, -0.2], [s * 1.8, yb + 0.12, -0.55], [s * 1.35, yb + 0.02, -0.9]], Bh, N, 1));
    A.part(s > 0 ? 'wing2L' : 'wing2R', [s * 0.19 * S, (yb - 0.02) * S, -0.05 * S], () => bwing(s, [s * 0.19, yb - 0.03, -0.05], [s * 0.55, yb + 0.03, -0.14], [[s * 1.0, yb, -0.18], [s * 0.95, yb - 0.06, -0.5]], [s * 0.17, yb - 0.1, -0.52], [s * 0.18, yb, 0.1], 5));
  }
  for (let i = 0; i < 2; i++) {
    const s = i ? -1 : 1;
    A.part('leg' + i, [s * 0.15 * S, (yb - 0.12) * S, -0.55 * S], () => {
      el(s * 0.15, yb - 0.12, -0.55, 0.1, 0.11, 0.13, mix(c.a, c.d, 0.15));
      faHjRows(A, 'scale', R([[s * 0.15, yb - 0.12, -0.55, 0.075, 0.075], [s * 0.18, 0.5, -0.46, 0.05, 0.05], [s * 0.19, 0.24, -0.62, 0.035, 0.035], [s * 0.19, 0.045, -0.64, 0.03, 0.03]]), 10, 8, mix(c.a, c.d, 0.2), { round: [0, 0.1] });
      for (let d = -1; d <= 1; d++) co([s * 0.19 + d * 0.02, 0.03, -0.64], [s * 0.19 + d * 0.035, 0.0, -0.72], 0.014, 0.004, 0x1a1410, 'horn');
      sh((u, v) => { const ve = v * (1 - 0.25 * Math.sin(Math.PI * u)); return L3(L3([s * 0.15, yb - 0.12, -0.55], [s * 0.19, 0.3, -0.62], u), L3([0, yb - 0.05, -0.72], [0, yb - 0.1, -1.4], u), ve); }, 7, 8, 8);   /* the small steering membrane, joined to the tail like a bat's uropatagium */
    });
  }
  A.part('tail', [0, (yb - 0.03) * S, -0.7 * S], () => { faHjRows(A, 'scale', R([[0, yb - 0.03, -0.7, 0.08, 0.08], [0, yb - 0.07, -1.2, 0.045, 0.045], [0, yb - 0.1, -1.75, 0.02, 0.02]]), 12, 8, mix(c.a, c.d, 0.3), { round: [0, 0.1] }); faHjPlate(A, 'membrane', (u, w) => [(2 * u - 1) * (0.05 + 0.2 * w) * S, (yb - 0.1) * S, (-1.6 - w * 0.4) * S], () => [0.005 * S, 0.005 * S], 6, 4, (u, w) => mix(c.m || c.a, c.d, 0.5)); });
  A.anchor('lead', [0, (yb + 0.05) * S, 1.05 * S]); A.anchor('headRoot', [0, (yb + 0.1) * S, 0.52 * S]); A.anchor('tailRoot', [0, (yb - 0.03) * S, -0.7 * S]);
}
faWdAnimal(Object.assign({}, { biomes: ['hyperjungle', 'swlowlands'], koppen: ['Af', 'Am'], aridity: ['humid'], climate: ['hypertropic', 'tropic'], key: 'fang-glider', name: 'Fang glider', kind: faWdGlider, legs: 2, dim: [4.2, 3.0, 1.8], mass: 55, meat: 18, hide: 2.5, sch: 'hunt',
  tags: { diet: 'carnivore', feeding: 'predator', temperament: 'aggressive', activity: 'nocturnal', habitat: ['canopy', 'trunks', 'sky'], locomotion: ['flies', 'glides', 'climbs'] },
  note: 'a native six-limbed reptilian glider the size of a dire wolf, an ambush hunter of the hyperjungle canopy: a bat-like body with great leathery membranes on its upper limbs, smaller, less cumbersome ones on its middle limbs that beat with them, and small steering membranes on its hind legs; the skull is narrow and the upper canines long; it hangs from a bough and drops on the sloths, and lands hands first', herd: 'alone; a pair at the nest', life: [4, 30, 2, 120], speed: { walk: 0.6, run: 2.5, fly: 13 }, aggr: 0.8, flee: 3, gait: { type: 'flyer', freq: 1.5, stride: 0.1 }, data: { wings: 2, flap: { freq: 1.5, amp: 0.45, glide: 0.55, fold: 0.05, sweep: 1.2, foldScale: 0.5, roll: 0.8, tuck: 0.9, sync: true } },
  spec: {}, variants: [['ash grey, ochre membranes', { a: 0x6a6a64, b: 0xa8a49a, m: 0xa8783a, d: 0x2e2e2a }], ['moss green', { a: 0x4a6a48, b: 0x9ab088, m: 0x6a8a4a, d: 0x24342a }], ['black, red-veined', { a: 0x24242a, b: 0x58585e, m: 0x7a2a2a, d: 0x0e0e12 }]] }));

/* ---------------------------------------------------------------- gliders of the lowlands (2026-10-13)
   Six-limbed gliders with a bat's web stretched between the limbs (limbWeb): in the glide the six limbs swing out level and the web opens; on the ground they walk. Not all hunters:
   a grazer, a hedgerow forager, a fruit-eater and a fish-skimmer. */
const FA_WD_NWLG = { biomes: ['nwlowlands'], koppen: ['Cfb', 'Cfa'], aridity: ['subhumid', 'humid'], climate: ['temperate'], legs: 6 };
const FA_WD_SWLG = { biomes: ['swlowlands'], koppen: ['Af', 'Am'], aridity: ['humid'], climate: ['tropic'], legs: 6 };
const FA_WD_GLFLAP = { freq: 0.7, amp: 0.0, glide: 0.85, fold: 0.0, sweep: 0.0, foldScale: 0.25, roll: 0.0, tuck: 0.0 };
faWdAnimal(Object.assign({}, FA_WD_NWLG, { key: 'meadow-skimmer', name: 'Meadow skimmer', kind: faWdHex, dim: [2.6, 2.6, 1.0], mass: 45, meat: 20, hide: 1.2, tags: { diet: 'herbivore', feeding: 'grazer', temperament: 'skittish', activity: 'diurnal', habitat: ['ground', 'rock'], locomotion: ['walks', 'runs', 'glides', 'leaps'] }, sch: 'graze',
  note: 'a sheep-sized, furred, six-limbed grazer of the north-west lowland meadows, which clambers up a hummock, a hedge-bank or a hawthorn on its arms, launches, swings its six limbs out level to open the furred web between them and skims fifty metres across the grass when a wolf runs; it grazes clover and meadow herbs by day', herd: 'flocks of thirty, a sentinel on the highest mound', life: [2, 12, 2, 150], speed: { walk: 1.0, run: 9, fly: 8 }, flee: 25, aggr: 0.1, gait: { type: 'flyer', freq: 1.0, stride: 0.6, walk: 'centaur' }, data: { wings: 1, flap: FA_WD_GLFLAP }, grazePitch: 0.7,
  spec: { stock: 1.1, amb: true, fam: 'coat', limbWeb: { sag: 0.28 }, yb: 0.62, th: { w: 0.22, h: 0.2, l: 0.4 }, ab: { w: 0.22, h: 0.19, l: 0.5, z: 0.4, dy: 0.02 }, hd: { w: 0.13, h: 0.12, l: 0.22 }, tail: { len: 0.9 }, R: 0.9, Hh: 0.5, lt: 0.042, eyeC: 0x3a2a14, pat: (x, y, z) => (y < -0.05 ? 0xe8dcc0 : null) },
  variants: [['grey-brown', { a: 0x8a7a64, b: 0xe8dcc0, m: 0xb8a888, d: 0x4a3e2e }], ['russet', { a: 0x9a5a38, b: 0xe8d4b0, m: 0xc89870, d: 0x4a2a18 }], ['dun, dark-edged', { a: 0xb8a078, b: 0xece0c4, m: 0xd0b890, d: 0x3a2e1c }]] }));
faWdAnimal(Object.assign({}, FA_WD_NWLG, { key: 'hedge-glider', name: 'Hedge glider', kind: faWdHex, dim: [0.80, 1.07, 0.35], mass: 0.5, meat: 0.2, tags: { diet: 'omnivore', feeding: 'mixed', temperament: 'skittish', activity: 'nocturnal', habitat: ['canopy', 'ground', 'trunks'], locomotion: ['climbs', 'glides', 'leaps', 'walks'] }, sch: 'fly',
  note: 'a squirrel-sized, big-eyed, six-limbed night glider of the north-west lowland hedgerows and orchards, which spreads its soft furred web between its limbs to sail from tree to tree and feeds on nuts, buds, beetles and eggs; it nests in hollow branches', herd: 'a pair and their young in a hollow', life: [0.5, 6, 3, 40], speed: { walk: 0.8, run: 4, fly: 5 }, flee: 6, aggr: 0.05, gait: { type: 'flyer', freq: 1.0, stride: 0.4, walk: 'centaur' }, data: { wings: 1, flap: FA_WD_GLFLAP }, grazePitch: 0.3,
  spec: { amb: true, hands: true, fam: 'coat', limbWeb: { sag: 0.3 }, yb: 0.2, th: { w: 0.07, h: 0.065, l: 0.13 }, ab: { w: 0.065, h: 0.06, l: 0.16, z: 0.14, dy: 0.01 }, hd: { w: 0.05, h: 0.045, l: 0.08 }, tail: { len: 0.4 }, R: 0.3, Hh: 0.15, lt: 0.013, eyeC: 0x2a1c10, pat: (x, y, z) => (y < -0.02 ? 0xf0e8d8 : null) },
  variants: [['grey', { a: 0x8a8a84, b: 0xf0e8d8, m: 0xa8a49a, d: 0x4a4a46 }], ['tawny', { a: 0xa8784a, b: 0xf0e0c0, m: 0xc09868, d: 0x4a3018 }]] }));
faWdAnimal(Object.assign({}, FA_WD_SWLG, { key: 'cypress-glider', name: 'Cypress glider', kind: faWdHex, dim: [2.40, 3.02, 0.90], mass: 20, meat: 7, tags: { diet: 'herbivore', feeding: 'frugivore', temperament: 'skittish', activity: 'diurnal', habitat: ['canopy', 'trunks', 'marsh'], locomotion: ['climbs', 'glides', 'leaps'] }, sch: 'fly',
  note: 'a bright, six-limbed reptilian fruit-eater of the Dalab river forests, scaly and long-tailed, which clings to the cypress-like trunks and sails between them on a web of skin stretched between its limbs, patterned like a leaf-litter; it feeds on figs and drupes and carries seeds far from the tree', herd: 'troops of eight', life: [2, 18, 4, 70], speed: { walk: 0.8, run: 5, fly: 8 }, flee: 8, aggr: 0.1, gait: { type: 'flyer', freq: 1.0, stride: 0.5, walk: 'centaur' }, data: { wings: 1, flap: FA_WD_GLFLAP }, grazePitch: 0.3,
  spec: { stock: 1.1, amb: true, hands: true, fam: 'scale', limbWeb: { sag: 0.3 }, dewlap: 0.14, yb: 0.55, th: { w: 0.16, h: 0.14, l: 0.32 }, ab: { w: 0.15, h: 0.13, l: 0.4, z: 0.3, dy: 0.02 }, hd: { w: 0.1, h: 0.09, l: 0.2 }, tail: { len: 1.3 }, R: 0.8, Hh: 0.45, lt: 0.035, eyeC: 0xe8a030, pat: (x, y, z) => (faNoise(x * 10, y * 10, z * 10) > 0.62 ? 0x2a3a18 : null) },
  variants: [['emerald, amber veils', { a: 0x4a8a48, b: 0xc0d8a0, m: 0xe0a028, d: 0x24401c }], ['teal, rose veils', { a: 0x3a7a78, b: 0xb8d8c8, m: 0xd87898, d: 0x1c3c3a }], ['olive, crimson veils', { a: 0x7a7a3a, b: 0xd0d0a0, m: 0xc03a2a, d: 0x363618 }]] }));
faWdAnimal(Object.assign({}, FA_WD_SWLG, { key: 'sail-skimmer', name: 'Sail skimmer', kind: faWdHex, dim: [4.00, 5.00, 1.50], mass: 150, meat: 50, hide: 3, tags: { riparian: 'riparian', diet: 'carnivore', feeding: 'predator', temperament: 'wary', activity: 'diurnal', habitat: ['marsh', 'shallows', 'ground'], locomotion: ['walks', 'glides', 'wades'] }, sch: 'fly',
  note: 'a big, six-limbed reptilian fish-eater of the Dalab rivers and marsh, which clambers up the bank trees, launches from a mud-bank, opens a vast web of skin between its limbs and skims low over the water on a long glide, scooping fish in its narrow, toothed snout; it walks the shallows on its hind limbs and middle pair, the front limbs held out of the water', herd: 'a dozen at a fishing bank', life: [5, 35, 3, 110], speed: { walk: 1.0, run: 6, fly: 10 }, flee: 15, aggr: 0.3, gait: { type: 'flyer', freq: 0.9, stride: 0.8, walk: 'centaur' }, data: { wings: 1, flap: FA_WD_GLFLAP, budget: 11000 }, grazePitch: 0.5,
  spec: { stock: 1.1, amb: true, hands: true, fam: 'scale', limbWeb: { sag: 0.25 }, yb: 0.85, th: { w: 0.3, h: 0.26, l: 0.55 }, ab: { w: 0.3, h: 0.25, l: 0.7, z: 0.55, dy: 0.03 }, hd: { w: 0.14, h: 0.12, l: 0.36 }, snout: 0.35, neck: { len: 0.25, rise: 0.3, w: 0.12 }, tail: { len: 1.8 }, R: 1.25, Hh: 0.7, lt: 0.06, eyeC: 0xe8c830, pat: (x, y, z) => (y < 0 ? 0xe8e4d0 : null) },
  variants: [['slate, orange veils', { a: 0x5a6a70, b: 0xe8e4d0, m: 0xe08a2a, d: 0x2a3438 }], ['sand, blue veils', { a: 0xb09a70, b: 0xece4cc, m: 0x4a88c0, d: 0x4a3c24 }]] }));

/* ---------------------------------------------------------------- the eastern abyss glider (2026-10-13) */
faWdAnimal(Object.assign({}, { biomes: ['eastabyss'], koppen: ['BWh', 'BSh'], aridity: ['arid', 'semiarid'], climate: ['tropic', 'temperate'], legs: 6 }, { key: 'rim-glider', name: 'Rim glider', kind: faWdHex, dim: [3.0, 3.0, 1.1], mass: 25, meat: 9, hide: 1, tags: { diet: 'omnivore', feeding: 'scavenger', temperament: 'wary', activity: 'diurnal', habitat: ['rock', 'ground', 'sky'], locomotion: ['climbs', 'glides', 'walks', 'leaps'] }, sch: 'fly',
  note: 'a pale, long-tailed, six-limbed reptilian scavenger-glider of the eastern abyss: it climbs the rim cliffs and the salt pillars on its arms and the middle pair, and launches from the top to ride the heat rising off the salt pans, circling on a web of skin stretched between its limbs with the six limbs held out level; a loose, ribbed throat pouch holds water for the dry crossing; it feeds on carrion, brine-crab shells, flamingo eggs and what the heat kills', herd: 'a dozen on a cliff, circling together at midday', life: [2, 20, 4, 75], speed: { walk: 0.9, run: 6, fly: 9 }, flee: 10, aggr: 0.2, gait: { type: 'flyer', freq: 1.0, stride: 0.6, walk: 'centaur' }, data: { wings: 1, flap: { freq: 0.7, amp: 0.0, glide: 0.9, fold: 0.0, sweep: 0.0, foldScale: 0.25, roll: 0.0, tuck: 0.0 }, budget: 11000 }, grazePitch: 0.3,
  spec: { stock: 1.1, amb: true, hands: true, fam: 'scale', limbWeb: { sag: 0.3 }, dewlap: 0.22, yb: 0.6, th: { w: 0.18, h: 0.15, l: 0.34 }, ab: { w: 0.17, h: 0.14, l: 0.42, z: 0.32, dy: 0.02 }, hd: { w: 0.11, h: 0.1, l: 0.24 }, snout: 0.12, tail: { len: 1.5 }, R: 0.9, Hh: 0.5, lt: 0.036, eyeC: 0xe8c040, pat: (x, y, z) => (y < -0.02 ? 0xf0e8d8 : (Math.sin(z * 14) > 0.6 ? 0x6a4a30 : null)) },
  variants: [['salt white, rose veils', { a: 0xe0d8cc, b: 0xf6f0e4, m: 0xd88a88, d: 0x8a7a68 }], ['ochre, rust veils', { a: 0xc8a468, b: 0xf0e4c4, m: 0xc0602a, d: 0x6a4a28 }], ['brine grey, saffron veils', { a: 0x8a8a84, b: 0xe0dcd0, m: 0xe8b030, d: 0x4a4a46 }]] }));

/* ---------------------------------------------------------------- gliders of the Rift (2026-10-13)
   The Rift's spore-forests of giant lace-caps and fungal stalks are glider country: no wind to speak of, but tall, dark, still air, and a floor not worth walking. All are climbers on
   the centaur gait with a web between the limbs, and bioluminescent (the lamps are the kit's emissive "glow" family). */
const FA_WD_RG = Object.assign({}, FA_WD_RIFT, { legs: 6 });
const FA_WD_RGFLAP = { freq: 0.7, amp: 0.0, glide: 0.9, fold: 0.0, sweep: 0.0, foldScale: 0.25, roll: 0.0, tuck: 0.0 };
faWdAnimal(Object.assign({}, FA_WD_RG, { key: 'lamp-glider', name: 'Lamp glider', kind: faWdHex, dim: [1.2, 1.6, 0.6], mass: 7, meat: 2, tags: { diet: 'omnivore', feeding: 'detritivore', temperament: 'skittish', activity: 'nocturnal', habitat: ['trunks', 'rock', 'ground'], locomotion: ['climbs', 'glides', 'walks', 'leaps'] }, sch: 'fly',
  note: 'a raccoon-sized, masked, furred six-limbed glider of the Rift\'s spore-forests, which climbs the fungal stalks on its hands and middle pair and sails from cap to cap on a web of skin between its limbs, the limb-tips and a row of lamps down the back glowing cyan; it grazes the luminous slime films and the spore-mats and robs the nests of the glow-wings', herd: 'family parties of five, calling in clicks', life: [1, 9, 3, 60], speed: { walk: 0.8, run: 5, fly: 6 }, flee: 6, aggr: 0.1, gait: { type: 'flyer', freq: 1.0, stride: 0.4, walk: 'centaur' }, data: { wings: 1, flap: FA_WD_RGFLAP, budget: 11000 }, grazePitch: 0.3,
  spec: { amb: true, hands: true, fam: 'coat', limbWeb: { sag: 0.3 }, glowTips: { r: 0.022, c: 0x6affea }, glowSpots: { n: 5, r: 0.018, c: 0x6affea }, yb: 0.32, th: { w: 0.1, h: 0.1, l: 0.2 }, ab: { w: 0.1, h: 0.09, l: 0.26, z: 0.22, dy: 0.01 }, hd: { w: 0.07, h: 0.065, l: 0.12 }, tail: { len: 0.6 }, R: 0.5, Hh: 0.22, lt: 0.02, eyeC: 0xe8f04a, pat: (x, y, z) => (z > 0.02 && Math.abs(x) < 0.05 && y > 0.02 ? 0xd8d8e0 : (y < -0.02 ? 0x8a88a0 : null)) },
  variants: [['charcoal, cyan lamps', { a: 0x3a3848, b: 0x7a788c, m: 0x4a6a88, d: 0x1c1a28 }], ['violet, green lamps', { a: 0x5a4a78, b: 0x9a8ab8, m: 0x4a8a78, d: 0x2a2040 }], ['grey, amber lamps', { a: 0x6a6a74, b: 0xa8a8b4, m: 0x8a6a48, d: 0x2e2e38 }]] }));
faWdAnimal(Object.assign({}, FA_WD_RG, { key: 'spore-drifter', name: 'Spore drifter', kind: faWdHex, dim: [3.4, 2.6, 0.9], mass: 4, meat: 1, tags: { diet: 'herbivore', feeding: 'filter feeder', temperament: 'docile', activity: 'cathemeral', habitat: ['trunks', 'rock', 'sky'], locomotion: ['climbs', 'glides', 'walks'] }, sch: 'fly',
  note: 'a feather-light, long-limbed, almost transparent six-limbed drifter of the Rift\'s spore-forests, its enormous web held out between slender limbs so that it hangs rather than falls; it floats up the thermals of the vent country through the spore-clouds, sieving them with a comb of bristles in its mouth, and clings to a cap\'s rim to rest', herd: 'drifts of fifty on a rising current', life: [1, 8, 20, 40], speed: { walk: 0.4, run: 2, fly: 4 }, flee: 3, aggr: 0.0, gait: { type: 'flyer', freq: 0.8, stride: 0.3, walk: 'centaur' }, data: { wings: 1, flap: FA_WD_RGFLAP, budget: 11000 }, grazePitch: 0.3,
  spec: { amb: true, hands: true, fam: 'skin', limbWeb: { sag: 0.18 }, glowTips: { r: 0.03, c: 0xb0ff8a }, yb: 0.45, th: { w: 0.07, h: 0.07, l: 0.2 }, ab: { w: 0.065, h: 0.06, l: 0.3, z: 0.2, dy: 0.01 }, hd: { w: 0.05, h: 0.045, l: 0.14 }, tail: { len: 0.9 }, R: 1.35, Hh: 0.3, lt: 0.016, eyeC: 0x9aff6a },
  variants: [['glass green', { a: 0xb8d8c0, b: 0xe8f4ea, m: 0x8ae8a8, d: 0x5a8a6a }], ['glass blue', { a: 0xb0c8e0, b: 0xe4eef8, m: 0x7ab8f0, d: 0x4a6a8a }], ['glass rose', { a: 0xe0c0d0, b: 0xf6e8f0, m: 0xf08ab8, d: 0x8a5a70 }]] }));
faWdAnimal(Object.assign({}, FA_WD_RG, { key: 'gloam-hanger', name: 'Gloam hanger', kind: faWdHex, dim: [3.40, 3.51, 1.20], mass: 32, meat: 10, hide: 1.5, tags: { diet: 'carnivore', feeding: 'predator', temperament: 'aggressive', activity: 'nocturnal', habitat: ['trunks', 'rock', 'canopy'], locomotion: ['climbs', 'glides', 'walks'] }, sch: 'hunt',
  note: 'a dusk-coloured, six-limbed ambush glider of the Rift, which hangs head-down from the underside of a lace-cap by its middle and hind limbs, dangling a glowing lure on a stalk from its forehead, and drops on whatever comes to the light, folding its web as it falls and opening it to land on the back of the kill; the long fangs lock', herd: 'alone, one to a cap', life: [3, 20, 2, 90], speed: { walk: 0.8, run: 6, fly: 9 }, flee: 3, aggr: 0.8, gait: { type: 'flyer', freq: 1.0, stride: 0.6, walk: 'centaur' }, data: { wings: 1, flap: FA_WD_RGFLAP, budget: 11000 }, grazePitch: 0.2,
  spec: { stock: 1.05, amb: true, hands: true, fam: 'skin', limbWeb: { sag: 0.28 }, fangs: 0.1, lure: 0.28, glowC: 0x6aff9a, glowTips: { r: 0.03, c: 0x6aff9a }, yb: 0.65, th: { w: 0.18, h: 0.16, l: 0.36 }, ab: { w: 0.17, h: 0.15, l: 0.46, z: 0.34, dy: 0.02 }, hd: { w: 0.11, h: 0.1, l: 0.26 }, tail: { len: 1.4 }, R: 1.5, Hh: 0.55, lt: 0.04, eyeC: 0x6aff9a, pat: (x, y, z) => (faNoise(x * 10, y * 10, z * 10) > 0.66 ? 0x4a3a78 : null) },
  variants: [['dusk violet, green lure', { a: 0x3a2c58, b: 0x7a6a98, m: 0x5a3a88, d: 0x1c1430 }], ['slate, cyan lure', { a: 0x3a4a58, b: 0x7a8a98, m: 0x3a6a88, d: 0x1a2430 }]] }));
faWdAnimal(Object.assign({}, FA_WD_RG, { key: 'rift-sailwing', name: 'Rift sailwing', kind: faWdHex, dim: [10.8, 8.0, 4.2], mass: 120, meat: 40, hide: 4, tags: { diet: 'omnivore', feeding: 'scavenger', temperament: 'wary', activity: 'diurnal', habitat: ['rock', 'sky', 'ground'], locomotion: ['climbs', 'glides', 'walks'] }, sch: 'fly',
  note: 'the Rift\'s great glider, as big across as the quetzalcoatlus: a gaunt, small-bodied, six-limbed soarer whose limbs are long, light poles and whose web between them spans ten metres; it rides the updrafts off the vent country and the Rift walls for days, dropping on carrion and the stranded, and climbs the cliffs to launch; its pale web glows along the veins at dusk', herd: 'pairs on the Rift walls', life: [6, 45, 1, 180], speed: { walk: 0.7, run: 4, fly: 14 }, flee: 10, aggr: 0.2, gait: { type: 'flyer', freq: 0.6, stride: 1.0, walk: 'centaur' }, data: { wings: 1, flap: FA_WD_RGFLAP, budget: 12000 }, grazePitch: 0.2,
  spec: { amb: true, hands: true, fam: 'skin', limbWeb: { sag: 0.3 }, glowTips: { r: 0.09, c: 0x8affd0 }, glowSpots: { n: 6, r: 0.06, c: 0x8affd0 }, yb: 2.4, th: { w: 0.5, h: 0.48, l: 1.0 }, ab: { w: 0.45, h: 0.42, l: 1.3, z: 0.9, dy: 0.05 }, hd: { w: 0.28, h: 0.24, l: 0.7 }, snout: 0.5, tail: { len: 2.2 }, R: 5.4, Hh: 2.4, lt: 0.12, eyeC: 0xe8d040, pat: (x, y, z) => (y < -0.05 ? 0xe8e4ec : null) },
  variants: [['bone, teal veils', { a: 0xd8d4dc, b: 0xf0eef4, m: 0x4aa8a0, d: 0x6a6a7a }], ['ash, violet veils', { a: 0x8a8896, b: 0xc8c6d2, m: 0x7a5ab0, d: 0x3a384a }]] }));

/* ---------------------------------------------------------------- the plumelands (2026-10-13)
   The ash plain downwind of the Throne's plume (the Ash Nomads' country; the ash runner has had no biome of its own). `plumelands` is a new biome tag; `throne` is its
   source of ash. */
faWdAnimal(Object.assign({}, FA_WD_THR, FA_WD_HX, { biomes: ['plumelands', 'throne'], key: 'ash-racer', name: 'Ash racer', kind: faWdHex, dim: [0.45, 1.34, 0.47], mass: 5, meat: 2, eggs: 20, tags: { diet: 'omnivore', feeding: 'mixed', temperament: 'skittish', activity: 'diurnal', habitat: ['ground', 'burrow'], locomotion: ['walks', 'runs', 'leaps'] },
  note: 'a raccoon-sized, six-limbed racer of the plumelands, the ash plain under the Throne\'s plume, a small wild cousin of the Ash Nomads\' ash runner: grey as the ash and banded rust across the back, with a long balancing tail and light, quick limbs, it runs down beetles, lizards and fallen seed on the crusted ash at a speed no dog can follow and goes to ground in a burrow in the drift; the nomads\' children keep them as pets', herd: 'loose packs of a dozen, scattering in all directions', life: [0.4, 6, 8, 40], speed: { walk: 1.2, run: 15 }, flee: 12, aggr: 0.1, gait: { type: 'hexapod', freq: 3.0, stride: 0.5 }, grazePitch: 0.6,
  spec: { stock: 1.15, amb: true, fam: 'scale', yb: 0.27, th: { w: 0.07, h: 0.065, l: 0.11 }, ab: { w: 0.065, h: 0.055, l: 0.2, z: 0.17, dy: 0.01 }, hd: { w: 0.05, h: 0.045, l: 0.09 }, tail: { len: 0.5 }, R: 0.2, Hh: 0.26, lt: 0.02, eyeC: 0xe8a030, pat: (x, y, z) => (y > 0 && Math.sin(z * 46) > 0.2 ? 0xa8502a : null) },
  variants: [['ash grey, rust bands', { a: 0x7a7670, b: 0xbab4a6, m: 0xa84a26, d: 0x3e3a34 }], ['pale, ochre bands', { a: 0xa8a090, b: 0xd8d0bc, m: 0xc08a3a, d: 0x5a5244 }], ['charcoal, ember bands', { a: 0x403c3a, b: 0x8a847c, m: 0xd0602a, d: 0x1c1a18 }], ['dun, grey bands', { a: 0x9a8a70, b: 0xd0c4a8, m: 0x6a645c, d: 0x4a4030 }]] }));

/* ---------------------------------------------------------------- high-country & Pleistocene qiviut/ivory sources (nwouterwall, labyrinth) */
const FA_WD_COLD = { koppen: ['ET', 'Dfc', 'BSk'], aridity: ['arid', 'semiarid', 'subhumid'], climate: ['cold'] };
faWdAnimal(Object.assign({}, FA_WD_COLD, { biomes: ['nwouterwall', 'nhighlands'], key: 'musk-ox', name: 'High-country musk ox', kind: faWdQuad, dim: [0.98, 2.78, 1.66], mass: 340, meat: 165, hide: 3.2, hideNote: 'shaggy winter hide: High Country sled robes and tent skirts',
  extra: { wool: { amount: 2.5, note: 'qiviut underwool combed in spring: the High Country\'s finest, warmest spinning fleece' }, horn: { amount: 4.5, note: 'heavy bossed horns: bow bellies, spoons and carvings' }, hair: { amount: 3.5, note: 'long outer guard-skirt hair spun for tent rope' } },
  note: 'the shaggy, boss-horned bovid of the NW Outer Wall tundra and alas margins whose shed spring underwool is the High Country\'s prized qiviut; when wolves close in, the herd forms an outward-facing ring round its calves', herd: 'defensive herds of fifteen to thirty on wind-scoured tundra', life: [3, 20, 1, 255], speed: { walk: 1.0, run: 9 }, aggr: 0.45, flee: 8, grazePitch: 0.85,
  tags: { temperament: 'defensive', feeding: 'grazer', habitat: ['ground', 'rock'] },
  spec: { fam: 'shag', L: 1.65, bh: 0.44, bw: 0.40, legH: 0.56, hump: 0.14, nk: { len: 0.22, rise: -0.02 }, hd: { len: 0.42, hh: 0.18, hw: 0.16, sn: 0.62, drop: 0.10 }, tl: { kind: 'stub', len: 0.14, w: 0.04 }, ear: { kind: 'round', s: 0.8 }, hn: { kind: 'curl', s: 1.15 }, lt: 0.075, pat: (z, a) => (Math.cos(a) > 0.62 && z > -0.35 && z < 0.35 ? 0xc8bca0 : null) },
  variants: [['dark umber, cream saddle', { a: 0x34261c, b: 0x4e3a2a, d: 0x1e1610, h: 0xd8ccb0, f: 0x1a1612 }], ['frost-grizzled brown', { a: 0x4a382a, b: 0x6c5642, d: 0x281e16, h: 0xe0d6bc, f: 0x1a1612 }]] }));
faWdAnimal(Object.assign({}, FA_WD_COLD, { biomes: ['labyrinth', 'nwouterwall'], key: 'woolly-mammoth', name: 'Woolly mammoth', kind: faWdQuad, dim: [1.85, 6.25, 3.85], mass: 6200, meat: 2200, hide: 28, hideNote: 'thick woolly hide: Kimr lodge covers and cold-weather armour',
  extra: { ivory: { amount: 180, note: 'paired spiral mammoth tusks: Kimr zero-metal lodge rafters, harpoons and trade ivory' }, wool: { amount: 4.0, note: 'dense winter underwool combed from moult drifts on the dwarf-birch scrub' }, hair: { amount: 8.0, note: 'long russet-black outer guard hair twisted for heavy cordage and felt' } },
  note: 'the shaggy Pleistocene mammoth of the Labyrinth grabens and High Country alases, smaller and far heavier-coated than the Beast Riders\' lowland jungle mammoth, with a high shoulder hump, domed head and sweeping spiral tusks harvested by the zero-metal Kimr', herd: 'matriarchal family bands of eight to eighteen migrating along thaw-graben corridors', life: [12, 62, 1, 640], speed: { walk: 1.3, run: 7 }, aggr: 0.4, flee: 8, grazePitch: 0.35,
  tags: { temperament: 'defensive', feeding: 'mixed', habitat: ['ground', 'marsh'] },
  spec: { fam: 'shag', L: 3.1, bh: 0.82, bw: 0.68, legH: 1.42, hump: 0.28, nk: { len: 0.32, rise: 0.14 }, hd: { len: 0.82, hh: 0.42, hw: 0.34, sn: 0.55, drop: 0.35 }, tl: { kind: 'brush', len: 0.65, w: 0.08 }, ear: { kind: 'round', s: 0.85 }, hn: { kind: 'curve', s: 3.2 }, lt: 0.18 },
  variants: [['russet-black winter coat', { a: 0x4a2c1a, b: 0x68422a, d: 0x24160e, h: 0xe8dec4, f: 0x221c16 }], ['dark peat-umber', { a: 0x322218, b: 0x4c3628, d: 0x1a120c, h: 0xe2d6ba, f: 0x1e1814 }]] }));
