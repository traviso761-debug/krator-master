/* ======================================================================
   Krator Fauna: God's Hearth endemic & caldera-specialist hexapods (biomes/godshearth/fauna-godshearth.js)
   Read into the God's Hearth page's KratorFauna closure (biomes/godshearth/build.py) right after krator-fauna-wild.js
   without touching kits/fauna/*, so no upstream or sibling build is invalidated.

   PLAN.md section 4 & biomes/hearths/PLAN.md section 8:
     - fin-mouse      (Thermomys ceravorax)    hand-sized six-limbed Hearth-climber & tallow-forager on 25-58 degC stalks & crowns
     - fin-owl        (Radiopteryx calderae)   six-limbed thermal-plume glider soaring convective updrafts over Hearth groves & hot springs
     - hearth-stalker (Pyropardus caminorum)   low coal-obsidian & copper-seamed six-limbed ambush predator on 20-42 degC coal-moss discs
     - sinter-strider (Geyseropus grallator)   stilt-legged geyserite-stockinged hexapod wader of 28-52 degC rimstone gours & warm lake shoals
   Plus the resident caldera hexapods bundled from krator-fauna-wild.js: frost-trunker, cinder-crawler, cavern-leaper.
   ====================================================================== */
const FA_GH_SRC = { build: 'biomes/godshearth', file: 'fauna-godshearth.js', lines: '-' };
const FA_GH_BIOME = { biomes: ['godshearth', 'hearths'], koppen: ['Cwb', 'ET', 'Dfb', 'H'], aridity: ['subhumid', 'semiarid'], climate: ['cold', 'temperate'] };

function faGhAnimal(d) {
  faWdAnimal(d);
  const e = ANIMAL_BY_KEY[d.key];
  e.group = 'godshearth';
  e.source = [Object.assign({}, FA_GH_SRC, { note: 'endemic God\'s Hearth & Hearths caldera fauna (PLAN.md section 4): ' + d.note })];
  return e;
}

/* Fin-mouse: nimble stalk-climber with warm copper-amber infrared thermal-pit cheek organs & tallow-slicked dorsal ridge */
function faGhFinMouse(A, o) {
  faWdHex(A, o);
  const S = A.S, kS = o.stock == null ? 1 : o.stock, yb = o.yb / kS;
  const hy = yb + (o.neck ? o.neck.rise : 0), hz = o.th.l * kS + (o.neck ? o.neck.len : 0) + o.hd.l * kS * 0.7, hbw = o.hd.w * kS;
  A.part('head', [0, hy * S, (hz - o.hd.l * kS) * S], () => {
    for (const s of [-1, 1]) {
      A.ellip('glow', s * hbw * 0.88 * S, hy * S, (hz + o.hd.l * kS * 0.35) * S, 0.011 * S, 0.009 * S, 0.013 * S, 0xff9a38, { seg: 6 });
    }
  });
}

/* Fin-owl: six-limbed thermal-plume glider (kin of fang-glider) with warm copper-amber radiator vessels along its upper & middle patagia */
function faGhFinOwl(A, o) {
  faWdGlider(A, o);
  const S = A.S, yb = 0.95;
  for (const s of [1, -1]) {
    A.part(s > 0 ? 'wingL' : 'wingR', [s * 0.2 * S, (yb + 0.08) * S, 0.3 * S], () => {
      A.cone('glow', [s * 0.24 * S, (yb + 0.10) * S, 0.27 * S], [s * 0.85 * S, (yb + 0.27) * S, 0.21 * S], 0.014 * S, 0.009 * S, 0xe87424, 5);
      A.cone('glow', [s * 0.85 * S, (yb + 0.27) * S, 0.21 * S], [s * 1.72 * S, (yb + 0.21) * S, -0.18 * S], 0.009 * S, 0.003 * S, 0xff8c34, 5);
      A.cone('glow', [s * 0.85 * S, (yb + 0.27) * S, 0.21 * S], [s * 1.56 * S, (yb + 0.11) * S, -0.50 * S], 0.008 * S, 0.003 * S, 0xd85c1c, 5);
    });
  }
}

/* Hearth-stalker: low coal-obsidian ambusher with segmented dorsal plates and warm copper-amber thermal gill slits between the ribs */
function faGhStalker(A, o) {
  faWdHex(A, o);
  const S = A.S, kS = o.stock == null ? 1 : o.stock, yb = o.yb / kS, thw = o.th.w * kS;
  for (let k = 0; k < 4; k++) {
    const zz = (0.36 - k * 0.24) * S, yy = (yb - k * 0.008) * S, ww = (thw * 0.94 - k * 0.012) * S;
    for (const s of [-1, 1]) {
      A.cone('glow', [s * ww, yy + 0.05 * S, zz + 0.03 * S], [s * ww * 0.98, yy - 0.07 * S, zz - 0.03 * S], 0.015 * S, 0.006 * S, 0xe86a1c, 5);
    }
  }
}

/* Sinter-strider: tall mineral-encrusted geothermal wader with geyserite ankle stockings and carotene-coral head crest */
function faGhStrider(A, o) {
  faWdHex(A, o);
  const S = A.S, c = o.c, kS = o.stock == null ? 1 : o.stock, yb = o.yb / kS;
  const hy = yb + (o.neck ? o.neck.rise : 0), hz = o.th.l * kS + (o.neck ? o.neck.len : 0) + o.hd.l * kS * 0.7, hbh = o.hd.h * kS, hbl = o.hd.l * kS;
  A.part('head', [0, hy * S, (hz - hbl) * S], () => {
    for (let q = 0; q < 3; q++) {
      const bz = hz - q * 0.045, by = hy + hbh * 0.65 - q * 0.012;
      A.cone('horn', [0, by * S, bz * S], [0, (by + 0.16 - q * 0.03) * S, (bz - 0.18 - q * 0.04) * S], 0.018 * S, 0.003 * S, c.m == null ? 0xf07828 : c.m, 5);
    }
  });
}

/* 1. FIN-MOUSE (Thermomys ceravorax) */
faGhAnimal(Object.assign({}, FA_GH_BIOME, {
  legs: 6, key: 'fin-mouse', name: 'Fin-mouse', kind: faGhFinMouse,
  dim: [0.42, 0.68, 0.28], mass: 1.6, meat: 0.5, hide: 0,
  tags: { diet: 'omnivore', feeding: 'frugivore', temperament: 'skittish', activity: 'cathemeral', habitat: ['trunks', 'canopy', 'ground'], locomotion: ['climbs', 'walks', 'runs', 'leaps'] },
  note: 'a nimble, big-eyed six-limbed climber of the Hearth groves, no bigger than a pine-marten: sleek quicksilver-charcoal hide with warm copper infrared pit-organs on its cheeks and four-fingered grasping hands; it scales the fluted heat-pipe stalks of mature and veteran Hearths to gnaw golden tallow wax beads and nests in the warm hollow under the folded radiator fans',
  herd: 'colonies of six to ten in a veteran grove', life: [0.5, 6, 4, 34], speed: { walk: 0.9, run: 5.5 }, flee: 5, aggr: 0.05,
  gait: { type: 'centaur', freq: 2.8, stride: 0.26 }, grazePitch: 0.35, sch: 'graze',
  spec: { stock: 1.12, amb: true, hands: true, fam: 'sleek', yb: 0.22, th: { w: 0.075, h: 0.068, l: 0.13 }, ab: { w: 0.072, h: 0.065, l: 0.17, z: 0.14, dy: 0.01 },
    hd: { w: 0.052, h: 0.046, l: 0.088 }, tail: { len: 0.42 }, R: 0.24, Hh: 0.19, lt: 0.016, eyeC: 0xf4b030,
    pat: (x, y, z) => (y > 0.03 && Math.abs(x) < 0.035 ? 0xd89438 : (y < -0.02 ? 0xc8d0cc : null)) },
  variants: [
    ['quicksilver-copper', { a: 0x485250, b: 0xc8d2ce, m: 0xd87c2c, d: 0x222826 }],
    ['soot-amber', { a: 0x2c2a2c, b: 0x9aa09e, m: 0xe89630, d: 0x141214 }],
    ['tallow-russet', { a: 0x6e4e2e, b: 0xdccaa8, m: 0xe8a838, d: 0x382412 }]
  ]
}));

/* 2. FIN-OWL (Radiopteryx calderae) */
faGhAnimal(Object.assign({}, FA_GH_BIOME, {
  legs: 2, key: 'fin-owl', name: 'Fin-owl', kind: faGhFinOwl,
  dim: [2.6, 1.9, 1.05], mass: 18, meat: 5, hide: 1, sch: 'fly',
  tags: { diet: 'carnivore', feeding: 'predator', temperament: 'wary', activity: 'crepuscular', habitat: ['sky', 'canopy', 'trunks'], locomotion: ['flies', 'glides', 'climbs'] },
  note: 'God\'s Hearth\'s six-limbed thermal-plume glider, high-caldera kin of the lowland fang-glider: wide scalloped dark patagia veined with copper-amber heat-exchanger vessels on its fore and middle limbs and forward-set amber owl-eyes; it wheels effortlessly on the warm convective plumes rising off Hearth groves and hot springs, stooping on fin-mice and cinder-crawlers at dusk and roosting beneath open Organ-Hearth crowns',
  herd: 'kettles of four to eight riding a thermal plume', life: [2, 22, 2, 75], speed: { walk: 0.6, run: 2.5, fly: 12 }, flee: 8, aggr: 0.45,
  gait: { type: 'flyer', freq: 1.1, stride: 0.1 },
  data: { wings: 2, flap: { freq: 1.1, amp: 0.24, glide: 0.80, fold: 0.04, sweep: 1.1, foldScale: 0.45, roll: 0.6, tuck: 0.85, sync: true } },
  spec: { eyeC: 0xf6b828 },
  variants: [
    ['obsidian & copper-veined', { a: 0x2a2e30, b: 0x9aa6a4, m: 0xc86424, d: 0x121416 }],
    ['quicksilver-jade', { a: 0x566864, b: 0xc8d8d2, m: 0xb87434, d: 0x263230 }],
    ['dusk-cinnabar', { a: 0x3c2824, b: 0xa8968c, m: 0xd85224, d: 0x1a100e }]
  ]
}));

/* 3. HEARTH-STALKER (Pyropardus caminorum) */
faGhAnimal(Object.assign({}, FA_GH_BIOME, {
  legs: 6, key: 'hearth-stalker', name: 'Hearth-stalker', kind: faGhStalker,
  dim: [1.65, 2.95, 1.18], mass: 245, meat: 75, hide: 2.5, sch: 'hunt',
  tags: { diet: 'carnivore', feeding: 'predator', temperament: 'aggressive', activity: 'crepuscular', habitat: ['ground', 'rock'], locomotion: ['walks', 'runs', 'leaps'] },
  note: 'the apex ambush predator of the Hearth country: a low-slung, muscular six-limbed hunter clad in matte coal-obsidian dorsal plates vented with glowing copper-orange thermal seams that match the 20-40 degC coal-moss aprons; it lies flat and invisible on a Hearth\'s warm rim while the night air freezes the meadow, waiting for frost-trunkers and cold-country beasts drawn in by the warmth, then strikes with folded raptorial forelimbs',
  herd: 'solitary, or a mated pair holding a warm grove margin', life: [3, 20, 2, 110], speed: { walk: 1.3, run: 15 }, flee: 3, aggr: 0.92,
  gait: { type: 'centaur', freq: 1.15, stride: 0.95 }, grazePitch: 0.18,
  spec: { stock: 1.18, amb: true, fangs: 0.09, fam: 'scale', yb: 0.66, th: { w: 0.28, h: 0.24, l: 0.48 }, ab: { w: 0.26, h: 0.22, l: 0.62, z: 0.54, dy: 0.03 },
    hd: { w: 0.20, h: 0.17, l: 0.36 }, neck: { len: 0.22, rise: 0.18, w: 0.15 }, scythes: { len: 0.86, w: 0.16 }, hindBig: true, tail: { len: 1.15 },
    R: 0.82, Hh: 0.64, lt: 0.075, shellDome: 0.14, eyeC: 0xffa824,
    pat: (x, y, z) => (faNoise(x * 11, y * 11, z * 11) > 0.68 ? 0xc8581c : (y < -0.06 ? 0x262428 : null)) },
  variants: [
    ['coal-moss & copper', { a: 0x18171a, b: 0x343034, m: 0xc85a1c, d: 0x0c0b0e }],
    ['obsidian & ember', { a: 0x221e20, b: 0x423836, m: 0xe06c20, d: 0x100d0e }],
    ['charcoal & sulfur-gold', { a: 0x282826, b: 0x4c4a42, m: 0xd49a24, d: 0x121210 }]
  ]
}));

/* 4. SINTER-STRIDER (Geyseropus grallator) */
faGhAnimal(Object.assign({}, FA_GH_BIOME, {
  legs: 6, key: 'sinter-strider', name: 'Sinter-strider', kind: faGhStrider,
  dim: [1.75, 2.18, 1.90], mass: 42, meat: 14, hide: 0,
  tags: { riparian: 'riparian', diet: 'omnivore', feeding: 'filter feeder', temperament: 'wary', activity: 'diurnal', habitat: ['shallows', 'water', 'ground'], locomotion: ['walks', 'wades'] },
  note: 'a graceful, crane-tall six-limbed geothermal wader of God\'s Hearth\'s Mammoth travertine rimstone pools and warm Pele\'s-Amber lake shoals: its six slender stilt limbs are sheathed in opaline silica sinter stockings impervious to 50 degC mineral water, carrying a pearlescent jade-ivory body and a long S-curved neck whose downward-swept bill skims carotene-orange thermophilic bacterial mats and hot-spring crustaceans',
  herd: 'wading flocks of five to ten across the terrace gours', life: [2, 16, 3, 55], speed: { walk: 1.1, run: 7 }, flee: 9, aggr: 0.12,
  gait: { type: 'hexapod', freq: 1.2, stride: 0.58 }, grazePitch: 0.65, sch: 'graze',
  spec: { stock: 1.25, amb: true, fam: 'sleek', yb: 1.18, th: { w: 0.16, h: 0.15, l: 0.30 }, ab: { w: 0.17, h: 0.15, l: 0.38, z: 0.34, dy: 0.02 },
    neck: { len: 0.42, rise: 0.48, w: 0.075 }, hd: { w: 0.085, h: 0.078, l: 0.22 }, snout: 0.36, tail: { len: 0.52 },
    R: 0.82, Hh: 1.18, lt: 0.036, eyeC: 0xf0a024,
    pat: (x, y, z) => (y < -0.35 ? 0xf2ede0 : (y > 0.08 ? 0x64a49c : null)) },
  variants: [
    ['opaline-jade & carotene', { a: 0xdbe2da, b: 0xf4f0e4, m: 0xf06e24, d: 0x527a74 }],
    ['travertine-cream & turquoise', { a: 0xeae2ce, b: 0xf8f4ea, m: 0x2ca4a8, d: 0x8a7c62 }],
    ['amber-sinter & slate', { a: 0xc8b89a, b: 0xf0eadc, m: 0xe88824, d: 0x4c585c }]
  ]
}));
