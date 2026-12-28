/* ======================================================================
   Krator Fauna: the Outlands' natives (group 'outlands-natives'; biomes/outlands/PLAN.md section 7, 2026-11-11)

   The eight native HEXAPODS of the Outlands and the Outland Gate, on faWdHex with the `amb` anatomy, as the plan asks: hide,
   vertebrate eyes, padded feet, not insects. They graze, tend, nest in and carry the spores of the colonial fungoid flora.
   The three Earth-like birds the plan names beside them (ostrich, runner bird, golden bird) are krator-fauna-outlands.js's,
   drawn later and better: this file does not draw them.

   It draws on the wild file's builder (faWdHex): a page that takes this group takes 'wild' too. That is a function
   declaration (hoisted in the bundle); this file's tables are its own (the bundle orders the files by name).
   ====================================================================== */
const FA_ON_SRC = { build: 'kits/fauna', file: 'krator-fauna-outlands-natives.js', lines: '-' };
const FA_ON_SCH = {
  graze: ['REST', 'REST', 'REST', 'REST', 'GRAZE', 'GRAZE', 'GRAZE', 'IDLE', 'GRAZE', 'GRAZE', 'REST', 'REST', 'IDLE', 'GRAZE', 'GRAZE', 'GRAZE', 'IDLE', 'GRAZE', 'REST', 'REST', 'REST', 'REST', 'REST', 'REST'],
  hunt: ['HUNT', 'HUNT', 'REST', 'REST', 'REST', 'REST', 'REST', 'REST', 'IDLE', 'REST', 'REST', 'REST', 'REST', 'REST', 'IDLE', 'REST', 'REST', 'IDLE', 'HUNT', 'HUNT', 'HUNT', 'HUNT', 'HUNT', 'HUNT'],
  tend: ['REST', 'REST', 'REST', 'REST', 'IDLE', 'GRAZE', 'GRAZE', 'IDLE', 'IDLE', 'GRAZE', 'REST', 'REST', 'REST', 'IDLE', 'GRAZE', 'GRAZE', 'IDLE', 'IDLE', 'GRAZE', 'REST', 'REST', 'REST', 'REST', 'REST'],
};
/* faWdAnimal's record, in this group and with this file's tables */
function faOnAnimal(d) {
  const T = d.tags || {};
  ANIMAL({
    key: d.key, name: d.name, group: 'outlands-natives',
    tags: { biomes: d.biomes, koppen: d.koppen, aridity: d.aridity, climate: d.climate, riparian: T.riparian || 'non', abyssal: false, domestic: !!d.dom, herdedBy: d.herdedBy || [],
      diet: T.diet || 'herbivore', feeding: T.feeding || 'grazer', activity: T.activity || 'diurnal', temperament: T.temperament || 'skittish', habitat: T.habitat || ['ground'],
      locomotion: T.locomotion || ['walks', 'runs'] },
    size: { length: d.dim[1], height: d.dim[2] },
    source: [Object.assign({}, FA_ON_SRC, { note: 'first drawn here (2026-11-11), for the Outlands and the Outland Gate (biomes/outlands/PLAN.md section 7): ' + d.note })],
    traits: Object.assign({ edible: !!d.meat, milkable: false, tameable: !!d.dom, rideable: false, draught: false, eggs: !!d.eggs }, d.traits || {}),
    yields: Object.assign({}, d.meat ? { meat: { amount: d.meat, note: d.meatNote || 'dressed' } } : {}, d.eggs ? { eggs: { amount: d.eggs, note: d.eggNote || 'a clutch a year' } } : {},
      d.hide ? { hide: { amount: 1, hideM2: d.hide, note: d.hideNote || 'a tough hide' } } : {}, d.extra || {}),
    life: { maturity: d.life[0], lifespan: d.life[1], litter: d.life[2], gestation: d.life[3], note: d.lifeNote || '' },
    variants: d.variants.length, variantNames: d.variants.map(v => v[0]),
    w: d.dim[0], d: d.dim[1], h: d.dim[2],
    data: Object.assign({ mass: d.mass, legs: d.legs == null ? 4 : d.legs, sizeRange: [0.8, 1.2], speed: d.speed || { walk: 1, run: 6 }, gait: d.gait || { type: 'quadruped', freq: 1.4, stride: 0.5 },
      grazePitch: d.grazePitch == null ? 0.7 : d.grazePitch, herd: d.herd, fleeDistance: d.flee == null ? 8 : d.flee, aggression: d.aggr == null ? 0.1 : d.aggr, schedule: FA_ON_SCH[d.sch || 'graze'] }, d.data || {}),
    /* d.scale: the whole animal drawn at that size of its spec (the frame's scale, A.S), so a spec borrowed from a bigger or smaller
       kin draws this animal at its own length */
    build: function (A) { const s0 = A.S; A.S = s0 * (d.scale == null ? 1 : d.scale); try { d.kind(A, Object.assign({}, d.spec, { c: d.variants[A.variant][1] })); } finally { A.S = s0; } }
  });
}
const FA_ON_HX = { legs: 6, gait: { type: 'hexapod', freq: 1.4, stride: 0.4 } };
const FA_ON_N = { biomes: ['outlands'], aridity: ['arid', 'semiarid'], climate: ['temperate', 'cold'] };   /* the natives: the basins' dry and cold ground */

/* ---------------------------------------------------------------- the native hexapods */
faOnAnimal(Object.assign({}, FA_ON_HX, FA_ON_N, { biomes: ['outlands', 'outlandgate'], koppen: ['BSk', 'BWk', 'Cfa'], scale: 0.912, key: 'plain-grazer', name: 'Plains grazer', kind: faWdHex, dim: [1.33, 2.5, 0.86], mass: 240, meat: 100, hide: 2.4, hideNote: 'a supple, short-haired hide: the herders\' tents',
  tags: { diet: 'herbivore', feeding: 'grazer', temperament: 'skittish' }, herdedBy: ['coyote'],
  note: 'the N basin\'s herd beast, the size of a small horse: it crops the steppe colonies\' needle fur and grey cushions and walks the seams between them, carrying their spores; herds of it drift down the gap on the floor\'s grass', herd: 'herds of twenty to sixty', life: [2, 18, 1, 220], speed: { walk: 1.3, run: 12 }, flee: 30, aggr: 0.05, grazePitch: 0.6,
  spec: { stock: 1.15, amb: true, fam: 'sleek', yb: 0.75, th: { w: 0.26, h: 0.24, l: 0.34 }, ab: { w: 0.3, h: 0.27, l: 0.5, z: 0.42, dy: 0.02 }, hd: { w: 0.15, h: 0.14, l: 0.22 }, snout: 0.45, tail: { len: 0.5 }, R: 0.8, Hh: 0.75, lt: 0.055 },
  variants: [['dun', { a: 0xa88a62, b: 0xdcc8a4, m: 0x8a6a48, d: 0x4a3626 }], ['rust', { a: 0x9a5a38, b: 0xd8b08a, m: 0x7a4428, d: 0x3a2014 }], ['grey', { a: 0x8a8478, b: 0xc8c4b8, m: 0x6a645a, d: 0x3a362e }]] }));
faOnAnimal(Object.assign({}, FA_ON_HX, FA_ON_N, { koppen: ['BWk', 'BSk'], scale: 0.68, key: 'nurser', name: 'Nursery-tender', kind: faWdHex, dim: [0.89, 1.3, 0.52], mass: 40, meat: 12, sch: 'tend',
  tags: { diet: 'herbivore', feeding: 'browser', temperament: 'docile', activity: 'crepuscular' },
  note: 'the nursery colony\'s keeper on the Nursery Bench: it lays in the pod towers\' chambers and feeds its young on the brood pads, and in return crops the rival colonies\' forms at the seams and carries the nursery\'s spores; the Outland Bore takes them down the gap', herd: 'a family round a nest', life: [1, 9, 4, 60], speed: { walk: 0.8, run: 6 }, flee: 10, aggr: 0.15, grazePitch: 0.6,
  spec: { stock: 1.05, amb: true, fam: 'shag', yb: 0.45, th: { w: 0.28, h: 0.24, l: 0.32 }, ab: { w: 0.32, h: 0.28, l: 0.48, z: 0.4, dy: 0.02 }, hd: { w: 0.16, h: 0.15, l: 0.18 }, snout: 0.4, R: 0.65, Hh: 0.5, lt: 0.055, shellDome: true },
  variants: [['ochre', { a: 0xb88a48, b: 0xe8d0a0, m: 0x9a6a30, d: 0x5a3a18 }], ['bone', { a: 0xd8ccb4, b: 0xf0e8d8, m: 0xb8a888, d: 0x7a6a50 }]] }));
faOnAnimal(Object.assign({}, FA_ON_HX, FA_ON_N, { koppen: ['Dfb', 'Cfa'], aridity: ['humid', 'subhumid'], scale: 0.722, key: 'fog-drinker', name: 'Fog-drinker', kind: faWdHex, dim: [0.86, 1.9, 0.67], mass: 90, meat: 30,
  tags: { diet: 'herbivore', feeding: 'browser', temperament: 'wary', activity: 'crepuscular', habitat: ['ground', 'canopy'] },
  note: 'a long-limbed browser of the fog belt that drinks at the veil caps\' drip rings at dawn and eats the lantern stalks\' pods, carrying the veil colony\'s spores along the wall', herd: 'a few together at a drip ring', life: [2, 14, 1, 150], speed: { walk: 1.0, run: 9 }, flee: 18, aggr: 0.05, grazePitch: 0.2,
  spec: { stock: 1.4, amb: true, fam: 'sleek', yb: 1.0, th: { w: 0.17, h: 0.15, l: 0.28 }, ab: { w: 0.16, h: 0.14, l: 0.42, z: 0.38, dy: 0.04 }, hd: { w: 0.11, h: 0.1, l: 0.18 }, tail: { len: 0.6 }, R: 0.78, Hh: 1.2, lt: 0.044 },
  variants: [['violet-grey', { a: 0x6a6278, b: 0xc8c0d0, m: 0x4e4a5e, d: 0x2e2a36 }], ['teal-grey', { a: 0x5a7270, b: 0xb8ccc8, m: 0x3e5654, d: 0x223432 }]] }));
faOnAnimal(Object.assign({}, FA_ON_HX, FA_ON_N, { koppen: ['BWk', 'BSk'], scale: 0.623, key: 'rock-grazer', name: 'Rock-grazer', kind: faWdHex, dim: [0.85, 1.6, 0.28], mass: 70, meat: 22,
  tags: { diet: 'herbivore', feeding: 'grazer', temperament: 'docile', habitat: ['rock', 'ground'], locomotion: ['walks', 'climbs'] },
  note: 'a low, broad, scaled grazer of the gem hills that scrapes the copper colonies\' lace crust off the beds with a horny lip; the Peak tribe follow its green-stained trails to the ore', herd: 'a few on a bed', life: [3, 25, 2, 120], speed: { walk: 0.5, run: 4 }, flee: 6, aggr: 0.1, grazePitch: 0.9, gait: { type: 'hexapod', freq: 1.0, stride: 0.3 },
  spec: { stock: 1.2, amb: true, fam: 'scale', yb: 0.4, th: { w: 0.3, h: 0.1, l: 0.4 }, ab: { w: 0.32, h: 0.1, l: 0.5, z: 0.45, dy: 0.0 }, hd: { w: 0.14, h: 0.08, l: 0.14 }, tail: { len: 0.6 }, R: 0.8, Hh: 0.4, lt: 0.035, pat: (x, y, z) => (faNoise(x * 14, y * 14, z * 14) > 0.7 ? 0x3e9a86 : null) },
  variants: [['copper-green', { a: 0x6a7a64, b: 0xb8c4a8, m: 0x4a8a72, d: 0x2a3a2e }], ['red-bed', { a: 0x8a5a44, b: 0xd0a888, m: 0x6a3e2c, d: 0x3a2018 }]] }));
faOnAnimal(Object.assign({}, FA_ON_HX, FA_ON_N, { koppen: ['BSk', 'BWk'], scale: 0.427, key: 'pan-digger', name: 'Pan-digger', kind: faWdHex, dim: [0.8, 1.4, 0.45], mass: 35, meat: 10,
  tags: { diet: 'carnivore', feeding: 'insectivore', temperament: 'wary', habitat: ['ground', 'shallows'], locomotion: ['walks', 'runs', 'burrows'], riparian: 'riparian' },
  note: 'a big-haunched digger of the salt pans that scrapes the brine shrimp-analogues out of the crust and the brine\'s pink film; its heaped spoil is white with salt', herd: 'pairs on a pan', life: [1, 8, 3, 50], speed: { walk: 0.9, run: 8 }, flee: 14, aggr: 0.2, grazePitch: 0.9,
  spec: { stock: 1.3, amb: true, fam: 'skin', yb: 0.6, th: { w: 0.2, h: 0.2, l: 0.35 }, ab: { w: 0.2, h: 0.18, l: 0.5, z: 0.4, dy: 0.03 }, hd: { w: 0.13, h: 0.14, l: 0.2 }, whisk: 1.2, R: 1.0, Hh: 0.65, lt: 0.05, hindBig: true },
  variants: [['salt-white', { a: 0xd8d0c8, b: 0xf4f0ec, m: 0xc8a8a8, d: 0x8a7a76 }], ['pink-grey', { a: 0xb89a9a, b: 0xe8d8d8, m: 0x9a7a7a, d: 0x5a4444 }]] }));
faOnAnimal(Object.assign({}, FA_ON_HX, FA_ON_N, { koppen: ['BSk', 'BWk'], scale: 0.376, key: 'burrower', name: 'Steppe burrower', kind: faWdHex, dim: [0.45, 0.7, 0.26], mass: 3, meat: 1,
  tags: { diet: 'herbivore', feeding: 'grazer', temperament: 'skittish', habitat: ['ground', 'burrow'], locomotion: ['walks', 'runs', 'burrows'] },
  note: 'a small six-legged burrower of the steppe and the cold desert, living in colonies under the grey cushions; the stalkers\' and the golden bird\'s prey', herd: 'warrens of thirty', life: [0.5, 4, 6, 25], speed: { walk: 0.5, run: 7 }, flee: 15, aggr: 0.02, grazePitch: 0.8,
  spec: { stock: 1.05, amb: true, fam: 'shag', yb: 0.45, th: { w: 0.28, h: 0.24, l: 0.32 }, ab: { w: 0.32, h: 0.28, l: 0.48, z: 0.4, dy: 0.02 }, hd: { w: 0.16, h: 0.15, l: 0.18 }, snout: 0.35, R: 0.6, Hh: 0.45, lt: 0.05 },
  variants: [['sand', { a: 0xb8a078, b: 0xe8dcc0, m: 0x9a8058, d: 0x5a4830 }], ['rust', { a: 0x9a6040, b: 0xd8b090, m: 0x7a4428, d: 0x3a2014 }]] }));
faOnAnimal(Object.assign({}, FA_ON_HX, FA_ON_N, { biomes: ['outlands', 'outlandgate'], koppen: ['BSk', 'BWk', 'Dfb', 'Cfa'], scale: 0.779, key: 'outland-stalker', name: 'Outland stalker', kind: faWdHex, dim: [1.02, 2.5, 0.69], mass: 110, meat: 30, hide: 1.4, sch: 'hunt',
  tags: { diet: 'carnivore', feeding: 'predator', temperament: 'aggressive', activity: 'crepuscular' },
  note: 'the basins\' long, low hunter, running down the grazers on the plains at dusk and lying up on the seams by day; it follows the herds down the gap', herd: 'alone, or a mated pair', life: [2, 14, 2, 90], speed: { walk: 1.2, run: 17 }, flee: 4, aggr: 0.8, grazePitch: 0.15, gait: { type: 'hexapod', freq: 2.2, stride: 0.6 },
  spec: { stock: 1.4, amb: true, fam: 'sleek', yb: 0.9, th: { w: 0.19, h: 0.17, l: 0.3 }, ab: { w: 0.17, h: 0.15, l: 0.44, z: 0.38, dy: 0.04 }, hd: { w: 0.14, h: 0.12, l: 0.22 }, tail: { len: 1.0 }, R: 0.85, Hh: 1.0, lt: 0.05,
    pat: (x, y, z) => (Math.sin(z * 22) > 0.55 && y > 0.8 ? 0x2a1e14 : null) },
  variants: [['tawny, barred', { a: 0x9a7448, b: 0xd8bc90, m: 0x7a5432, d: 0x2a1e14 }], ['grey, barred', { a: 0x6e6a62, b: 0xbcb8ae, m: 0x54504a, d: 0x24221e }]] }));
faOnAnimal(Object.assign({}, FA_ON_HX, FA_ON_N, { biomes: ['outlands', 'outlandgate'], koppen: ['BSk', 'BWk', 'Cfa', 'Dfb'], scale: 0.693, key: 'carrion-hexapod', name: 'Carrion hexapod', kind: faWdHex, dim: [1.02, 1.6, 0.58], mass: 45, meat: 0,
  tags: { diet: 'carnivore', feeding: 'scavenger', temperament: 'defensive', activity: 'cathemeral' },
  note: 'a hunched, bare-headed scavenger that finds a kill by the bone bloom\'s smell and strips it beside the vultures; nobody eats it', herd: 'a few on a carcass', life: [1, 10, 3, 60], speed: { walk: 0.9, run: 7 }, flee: 6, aggr: 0.4, grazePitch: 0.8,
  spec: { stock: 1.2, amb: true, fam: 'skin', yb: 0.7, th: { w: 0.2, h: 0.2, l: 0.32 }, ab: { w: 0.22, h: 0.2, l: 0.46, z: 0.4, dy: 0.04 }, hd: { w: 0.11, h: 0.11, l: 0.2 }, tail: { len: 0.4 }, R: 0.85, Hh: 0.8, lt: 0.05 },
  variants: [['bone, bare-headed', { a: 0x8a7a68, b: 0xc8b8a0, m: 0xb86a5a, d: 0x3a3028 }], ['dark', { a: 0x4e4440, b: 0x8a807a, m: 0xa85a4a, d: 0x221c1a }]] }));
