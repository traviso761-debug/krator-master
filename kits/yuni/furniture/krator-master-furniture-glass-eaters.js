/* ======================================================================
   STAGED, NOT YET IN THE CATALOG (2026-12-14). A new file in kits/catalog reaches about 700 pages (every page that bundles
   all cultures), so this waits for the next all-builds rebuild (TODO.md, "Ride along"): then move it to
   kits/catalog/krator-master-furniture-glass-eaters.js, bring it to the catalog's bar (kits/catalog/CLAUDE.md: turned lathe
   and tube profiles, decals, families in materials.json, no z-fighting under kits/catalog/verify.py --assert), give the
   culture its chain (IX.CULTURE_FAMILY['glass-eaters'] = ['yuni-poor', 'geomancer', 'yuni-common', 'sahelian', 'nomad',
   'generic']) and a set file, and set GEMOD.interior's culture to 'glass-eaters'. Until then the houses furnish from the
   frontier's chains. Each piece already stays inside its w, d, h and names only colours in its palette.

   Glass-Eaters furniture (15 pieces):
     The BF-06 bandits of the Stalker Gate's slots (kits/yuni/PLAN-GLASS-EATERS.md;
     core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md): runaways from the Locus
     retort-works and Yuni's lamp-oil trade under Cracked Davo, who boil naphtha
     and kerosene from stolen crude and chew retort glass to swear in.
   Laws:
     - What they own is what they stole or made at the retorts: plank off
       caravan crates, bar iron, basalt, hide and felt, clay jars, and glass,
       their own smoked glass and the cracked retorts of the works.
     - Glass is everywhere as waste, never as a pane they could sell: cullet,
       cracked bulbs set in render, smoked beads. Only Davo's pieces (court
       tier) carry whole smoked panes.
     - Soot on everything near a flame; sulfur yellow on the works' pieces.
     - No letters, no Yuni dress: their one sign is the cracked retort.
   Tiers: poor (raiders), common (apprentices, lieutenants), court (Davo).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('glass-eaters', { name: 'Glass-Eaters', pack: null,
  influences: 'a bandit retort-works: Locus oil town salvage, Yuni lamp-oil trade, caravan loot',
  materials: 'crate plank, bar iron, basalt, hide, felt, clay jars, smoked glass, cracked retort glass, cullet',
  palette: {
    plankRaw: 0x9a7a56, plankDark: 0x6a5038, plankSoot: 0x4a3c30, crateStencil: 0x7d6446,
    ironBar: 0x3a3633, ironRust: 0x7a4a30, basalt: 0x45423e, basaltLight: 0x5a5650,
    hideTan: 0x9a7650, hideDark: 0x6a5038, feltRaw: 0x8a7a62, feltSoot: 0x5a5248,
    clayJar: 0xa8683c, clayDark: 0x7a4a2a, clayGlaze: 0x5a3a24,
    smokedGlass: 0x6b5a44, retortGreen: 0x5f7a52, retortPale: 0x8aa080, culletAmber: 0x8a7a4a, culletBlue: 0x4e6a5a,
    soot: 0x2e2a26, sulfur: 0xc8b040, sulfurPale: 0xdcc860, copper: 0xa8683c,
    flame: 0xffa838, ember: 0xe26422, naphtha: 0x3a2e1e, rugRed: 0x7a3426, rugOchre: 0xa87a3a
  } });
/* END PALETTE */

/* 1. a raider's pallet: crate planks on basalt blocks, a hide and a felt roll */
FURN({
  key: 'ge_poor_plank_pallet', name: 'Crate-plank pallet on basalt blocks', culture: 'glass-eaters', tier: 'poor',
  type: 'bed', role: 'bed', setting: 'indoor', rooms: ['bedroom', 'cottage', 'dormitory', 'barracks', 'living'],
  anchor: 'wall', clearance: { front: 0.5 }, materials: ['stone', 'timber', 'hide', 'cloth'], w: 0.95, d: 2.0, h: 0.5, variants: 2,
  build: function (F) {
    for (const sx of [-0.36, 0.36]) for (const sz of [-0.85, 0, 0.85]) F.box(sx, 0, sz, 0.2, 0.16, 0.22, 0, F.col('basalt'), 'stone');
    for (let i = 0; i < 5; i++) F.box(0, 0.16, -0.8 + i * 0.4, 0.92, 0.04, 0.36, 0, F.col(i % 2 ? 'plankRaw' : 'crateStencil'), 'timber');
    F.pillow(0, 0.2, 0.08, 0.82, 0.08, 1.7, 0, F.col(F.variant ? 'hideDark' : 'hideTan'), 'hide', { side: 0.3, puff: 0.2 });
    F.bolster(0, 0.33, -0.82, 0.7, 0.08, F.TAU / 4, F.col('feltSoot'), 'cloth');
  }
});

/* 2. two-tier bunk of crate plank and bar iron (the ledge houses' dormitories) */
FURN({
  key: 'ge_poor_iron_bunk', name: 'Two-tier bunk of crate plank and bar iron', culture: 'glass-eaters', tier: 'poor',
  type: 'bed', role: 'bed', setting: 'indoor', rooms: ['dormitory', 'barracks', 'bedroom'],
  anchor: 'wall', clearance: { front: 0.6 }, materials: ['metal', 'timber', 'hide'], w: 0.95, d: 2.3, h: 1.7, variants: 1,
  build: function (F) {
    for (const sx of [-0.44, 0.44]) for (const sz of [-0.95, 0.95]) F.box(sx, 0, sz, 0.05, 1.7, 0.05, 0, F.col('ironBar'), 'metal');
    for (const y of [0.3, 1.15]) {
      F.box(0, y, 0, 0.9, 0.05, 1.95, 0, F.col('plankDark'), 'timber');
      F.pillow(0, y + 0.05, 0.05, 0.8, 0.07, 1.75, 0, F.col('hideTan'), 'hide', { side: 0.3, puff: 0.2 });
    }
    for (let i = 0; i < 4; i++) F.box(0.46, 0.45 + i * 0.22, 0.98, 0.03, 0.03, 0.3, 0, F.col('ironRust'), 'rustSteel');   /* the ladder's rungs */
  }
});

/* 3. Davo's bed: a bar-iron bedstead, its head studded with smoked beads, a red rug over the felt */
FURN({
  key: 'ge_court_davo_bed', name: 'Cracked Davo\'s iron bedstead with smoked-glass studs', culture: 'glass-eaters', tier: 'court',
  type: 'bed', role: 'bed', setting: 'indoor', rooms: ['bedroom', 'cottage', 'living'],
  anchor: 'wall', clearance: { front: 0.7 }, materials: ['metal', 'glass', 'cloth', 'hide'], w: 1.5, d: 2.1, h: 1.25, variants: 1,
  build: function (F) {
    for (const sx of [-0.7, 0.7]) { F.box(sx, 0, -1.0, 0.06, 1.25, 0.06, 0, F.col('ironBar'), 'metal'); F.box(sx, 0, 1.0, 0.06, 0.7, 0.06, 0, F.col('ironBar'), 'metal'); }
    F.box(0, 0.3, 0, 1.44, 0.08, 2.0, 0, F.col('ironBar'), 'metal');
    F.box(0, 0.6, -1.0, 1.4, 0.55, 0.04, 0, F.col('ironRust'), 'rustSteel');
    for (let i = 0; i < 9; i++) for (let j = 0; j < 2; j++) F.ball(-0.6 + i * 0.15, 0.78 + j * 0.24, -0.97, 0.03, F.col(i % 2 ? 'smokedGlass' : 'culletAmber'), 'glass');
    F.pillow(0, 0.38, 0.02, 1.36, 0.12, 1.9, 0, F.col('feltRaw'), 'cloth', { side: 0.35, puff: 0.3 });
    F.pillow(0, 0.5, 0.3, 1.38, 0.03, 1.2, 0, F.col('rugRed'), 'cloth', { side: 0.5, puff: 0.05 });
    F.bolster(0, 0.58, -0.8, 1.1, 0.1, F.TAU / 4, F.col('hideDark'), 'hide');
  }
});

/* 4. a crate turned table, a plank laid over it */
FURN({
  key: 'ge_poor_crate_table', name: 'Loot crate with a plank top', culture: 'glass-eaters', tier: 'poor',
  type: 'table', role: 'table', setting: 'indoor', rooms: ['living', 'cottage', 'hall', 'dormitory', 'kitchen', 'store'],
  anchor: 'floor', clearance: { front: 0.5, back: 0.5, left: 0.4, right: 0.4 }, materials: ['timber', 'metal', 'terracotta'], w: 1.1, d: 0.7, h: 0.9, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 0.8, 0.66, 0.6, 0, F.col('crateStencil'), 'timber');
    for (const y of [0.1, 0.52]) F.box(0, y, 0.305, 0.82, 0.04, 0.01, 0, F.col('ironBar'), 'metal');
    F.box(0, 0.66, 0, 1.1, 0.05, 0.7, 0, F.col('plankSoot'), 'timber');
    F.cyl(-0.3, 0.71, 0.1, 0.07, 0.16, 0, F.col('clayJar'), 'terracotta');
    if (F.variant) F.cone(0.28, 0.71, -0.1, 0.08, 0.18, 0, F.col('retortGreen'), 'glass');
  }
});

/* 5. a stool: a cracked jar turned over, a hide pad on it */
FURN({
  key: 'ge_poor_jar_stool', name: 'Upturned cracked jar stool', culture: 'glass-eaters', tier: 'poor',
  type: 'seating', role: 'seating', setting: 'indoor', rooms: ['living', 'cottage', 'hall', 'dormitory', 'kitchen', 'workshop', 'study'],
  anchor: 'floor', clearance: { front: 0.4 }, materials: ['terracotta', 'hide'], w: 0.42, d: 0.42, h: 0.46, variants: 2,
  build: function (F) {
    F.lathe(0, 0, 0, [[0.2, 0], [0.18, 0.18], [0.12, 0.36], [0.1, 0.42]], 0, F.col(F.variant ? 'clayDark' : 'clayJar'), 'terracotta', { nu: 12 });
    F.cyl(0, 0.42, 0, 0.14, 0.04, 0, F.col('hideTan'), 'hide');
    F.box(0.12, 0.12, 0.15, 0.015, 0.18, 0.01, 0.4, F.col('soot'), 'terracotta');   /* the crack */
  }
});

/* 6. the retort lamp: a cracked retort's bulb of naphtha on an iron tripod, the wick in its neck */
FURN({
  key: 'ge_common_retort_lamp', name: 'Cracked-retort naphtha lamp on an iron tripod', culture: 'glass-eaters', tier: 'common',
  type: 'lamp', role: 'lamp', setting: 'both', rooms: ['living', 'cottage', 'bedroom', 'dormitory', 'hall', 'workshop', 'store', 'study'],
  anchor: 'floor', clearance: { front: 0.3 }, materials: ['metal', 'glass', 'emissive'], w: 0.45, d: 0.45, h: 1.35, variants: 1,
  build: function (F) {
    for (let k = 0; k < 3; k++) { const a = k * F.TAU / 3; F.rod(Math.cos(a) * 0.2, 0, Math.sin(a) * 0.2, 0, 1.0, 0, 0.012, F.col('ironBar'), 'metal'); }
    F.cyl(0, 1.0, 0, 0.09, 0.02, 0, F.col('ironRust'), 'rustSteel');
    F.lathe(0, 1.02, 0, [[0.02, 0], [0.11, 0.06], [0.12, 0.14], [0.06, 0.22], [0.025, 0.28]], 0, F.col('retortGreen'), 'glass', { nu: 12 });
    F.cyl(0, 1.04, 0, 0.09, 0.06, 0, F.col('naphtha'), 'food');
    F.cone(0, 1.3, 0, 0.025, 0.05, 0, F.col('flame'), 'glow');
  }
});

/* 7. an iron-strapped chest (a caravan's, the lock broken off and a new hasp riveted on) */
FURN({
  key: 'ge_common_strap_chest', name: 'Caravan chest strapped in bar iron', culture: 'glass-eaters', tier: 'common',
  type: 'storage', role: 'storage', setting: 'indoor', rooms: ['bedroom', 'cottage', 'living', 'store', 'dormitory'],
  anchor: 'wall', clearance: { front: 0.6 }, materials: ['timber', 'metal'], w: 0.9, d: 0.5, h: 0.55, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 0.9, 0.45, 0.5, 0, F.col(F.variant ? 'plankDark' : 'plankRaw'), 'timber');
    F.box(0, 0.45, 0, 0.92, 0.1, 0.52, 0, F.col('plankSoot'), 'timber');
    for (const sx of [-0.3, 0.3]) { F.box(sx, 0, 0.255, 0.06, 0.55, 0.01, 0, F.col('ironBar'), 'metal'); F.box(sx, 0.545, 0, 0.06, 0.01, 0.52, 0, F.col('ironBar'), 'metal'); }
    F.box(0, 0.32, 0.26, 0.1, 0.14, 0.02, 0, F.col('ironRust'), 'rustSteel');
  }
});

/* 8. jar shelves: planks on basalt corbels, clay jars, a few retort bulbs */
FURN({
  key: 'ge_common_jar_shelf', name: 'Plank shelves of jars and retort bulbs', culture: 'glass-eaters', tier: 'common',
  type: 'shelf', role: 'shelf', setting: 'indoor', rooms: ['store', 'kitchen', 'cottage', 'workshop', 'living'],
  anchor: 'wall', clearance: { front: 0.6 }, materials: ['timber', 'stone', 'terracotta', 'glass'], w: 1.4, d: 0.4, h: 1.85, variants: 2,
  build: function (F) {
    for (const y of [0.0, 0.55, 1.1]) {
      F.box(0, y + 0.42, -0.02, 1.4, 0.05, 0.36, 0, F.col('plankDark'), 'timber');
      for (const sx of [-0.6, 0.6]) F.box(sx, y + 0.27, -0.12, 0.14, 0.15, 0.16, 0, F.col('basalt'), 'stone');
      for (let i = 0; i < 4; i++) {
        const x = -0.5 + i * 0.33;
        if ((i + y * 10 + F.variant) % 3 === 0) F.cone(x, y + 0.47, 0, 0.09, 0.22, 0, F.col(i % 2 ? 'retortGreen' : 'culletBlue'), 'glass');
        else F.cyl(x, y + 0.47, 0, 0.1, 0.24, 0, F.col(i % 2 ? 'clayJar' : 'clayGlaze'), 'terracotta');
      }
    }
  }
});

/* 9. a cullet bin: broken glass sorted by colour for the furnace */
FURN({
  key: 'ge_poor_cullet_bin', name: 'Plank bin of sorted cullet', culture: 'glass-eaters', tier: 'poor',
  type: 'supply', role: 'supply', setting: 'both', rooms: ['store', 'workshop', 'yard'],
  anchor: 'wall', clearance: { front: 0.5 }, materials: ['timber', 'glass'], w: 1.2, d: 0.6, h: 0.7, variants: 1,
  build: function (F) {
    F.box(0, 0, -0.27, 1.2, 0.6, 0.06, 0, F.col('plankRaw'), 'timber'); F.box(0, 0, 0.27, 1.2, 0.5, 0.06, 0, F.col('plankRaw'), 'timber');
    for (const sx of [-0.57, 0, 0.57]) F.box(sx, 0, 0, 0.06, 0.55, 0.48, 0, F.col('plankDark'), 'timber');
    const C = ['retortGreen', 'culletAmber', 'culletBlue', 'smokedGlass'];
    for (let b = 0; b < 2; b++) for (let i = 0; i < 6; i++) F.box(-0.28 + b * 0.57 + (i % 3 - 1) * 0.12, 0.42 + (i > 2 ? 0.04 : 0), (i % 2 ? 0.1 : -0.1), 0.1, 0.06, 0.08, i * 0.7, F.col(C[(b * 2 + i) % 4]), 'glass');
  }
});

/* 10. the hearth: an iron pan of coals on basalt, a pot hook, soot up the wall behind */
FURN({
  key: 'ge_common_pan_hearth', name: 'Iron fire-pan hearth on basalt', culture: 'glass-eaters', tier: 'common',
  type: 'stove', role: 'stove', setting: 'indoor', rooms: ['cottage', 'living', 'kitchen', 'hall', 'dormitory'],
  anchor: 'wall', clearance: { front: 0.9 }, materials: ['stone', 'metal', 'emissive', 'terracotta'], w: 1.0, d: 0.8, h: 1.4, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 1.0, 0.3, 0.8, 0, F.col('basalt'), 'stone');
    F.cyl(0, 0.3, 0.05, 0.32, 0.08, 0, F.col('ironBar'), 'metal');
    F.cyl(0, 0.36, 0.05, 0.27, 0.03, 0, F.col('ember'), 'glow');
    F.rod(-0.4, 0.3, -0.3, -0.4, 1.35, -0.3, 0.015, F.col('ironBar'), 'metal'); F.rod(-0.4, 1.35, -0.3, 0.05, 1.35, 0.05, 0.012, F.col('ironBar'), 'metal');
    F.rod(0.05, 1.35, 0.05, 0.05, 0.75, 0.05, 0.006, F.col('ironRust'), 'rustSteel');
    F.cyl(0.05, 0.6, 0.05, 0.13, 0.15, 0, F.col('clayGlaze'), 'terracotta');
    F.box(0, 0.3, -0.39, 0.9, 1.1, 0.02, 0, F.col('soot'), 'stone');
  }
});

/* 11. the bench still: a small alembic over a lamp, the receiver jar, a sulfur crock (the apprentices' practice) */
FURN({
  key: 'ge_common_bench_still', name: 'Bench alembic over a naphtha lamp', culture: 'glass-eaters', tier: 'common',
  type: 'workstation', role: 'workstation', setting: 'indoor', rooms: ['workshop', 'store', 'study', 'cottage'],
  anchor: 'wall', clearance: { front: 0.8 }, materials: ['timber', 'glass', 'metal', 'terracotta', 'emissive'], w: 1.5, d: 0.6, h: 1.2, variants: 1,
  build: function (F) {
    for (const sx of [-0.68, 0.68]) for (const sz of [-0.24, 0.24]) F.box(sx, 0, sz, 0.08, 0.8, 0.08, 0, F.col('plankDark'), 'timber');
    F.box(0, 0.8, 0, 1.5, 0.06, 0.6, 0, F.col('plankSoot'), 'timber');
    F.cyl(-0.35, 0.86, 0, 0.08, 0.08, 0, F.col('ironBar'), 'metal'); F.cone(-0.35, 0.94, 0, 0.02, 0.05, 0, F.col('flame'), 'glow');
    for (const sx of [-0.47, -0.23]) F.rod(sx, 0.86, 0, sx, 1.02, 0, 0.008, F.col('ironBar'), 'metal');
    F.lathe(-0.35, 1.02, 0, [[0.02, 0], [0.1, 0.05], [0.1, 0.12], [0.04, 0.18]], 0, F.col('retortPale'), 'glass', { nu: 12 });
    F.rod(-0.35, 1.18, 0, 0.25, 0.98, 0, 0.012, F.col('retortPale'), 'glass');
    F.cyl(0.28, 0.86, 0, 0.09, 0.14, 0, F.col('clayJar'), 'terracotta');
    F.cyl(0.55, 0.86, 0.05, 0.08, 0.12, 0, F.col('clayDark'), 'terracotta'); F.cyl(0.55, 0.98, 0.05, 0.07, 0.01, 0, F.col('sulfur'), 'stone');
  }
});

/* 12. the loot rack: bar-iron hooks on a plank, hung with what the last caravan carried */
FURN({
  key: 'ge_common_loot_rack', name: 'Bar-iron loot rack', culture: 'glass-eaters', tier: 'common',
  type: 'rack', role: 'rack', setting: 'indoor', rooms: ['store', 'living', 'hall', 'bedroom'],
  anchor: 'wall', clearance: { front: 0.5 }, materials: ['timber', 'metal', 'cloth', 'hide'], w: 1.4, d: 0.3, h: 1.7, variants: 2,
  build: function (F) {
    F.box(0, 1.3, -0.12, 1.4, 0.12, 0.05, 0, F.col('plankDark'), 'timber');
    for (let i = 0; i < 5; i++) { const x = -0.56 + i * 0.28; F.rod(x, 1.36, -0.1, x, 1.36, 0.08, 0.01, F.col('ironBar'), 'metal');
      if ((i + F.variant) % 2) F.box(x, 0.6, 0.06, 0.24, 0.72, 0.04, 0, F.col(i % 3 ? 'rugOchre' : 'hideTan'), i % 3 ? 'cloth' : 'hide');
      else F.cyl(x, 1.0, 0.07, 0.07, 0.3, 0, F.col('clayGlaze'), 'terracotta'); }
  }
});

/* 13. a felt rug, its border sooted in the cracked-retort mark's black (no letters) */
FURN({
  key: 'ge_common_soot_rug', name: 'Felt rug with a sooted border', culture: 'glass-eaters', tier: 'common',
  type: 'rug', role: 'rug', setting: 'indoor', rooms: ['living', 'cottage', 'bedroom', 'hall'],
  anchor: 'floor', clearance: {}, materials: ['cloth'], w: 2.0, d: 1.4, h: 0.02, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 2.0, 0.01, 1.4, 0, F.col('soot'), 'cloth');
    F.box(0, 0.002, 0, 1.8, 0.012, 1.2, 0, F.col(F.variant ? 'rugRed' : 'feltRaw'), 'cloth');
    F.box(0, 0.004, 0, 0.36, 0.012, 0.36, 0.785, F.col('soot'), 'cloth');
  }
});

/* 14. Davo's chair: a high-backed seat of bar iron and plank, the back set with cracked retort bulbs, a smoked pane at its crest */
FURN({
  key: 'ge_court_retort_chair', name: 'Cracked Davo\'s retort-studded chair', culture: 'glass-eaters', tier: 'court',
  type: 'seating', role: 'chair', setting: 'indoor', rooms: ['hall', 'living', 'study'],
  anchor: 'wall', clearance: { front: 0.8 }, materials: ['metal', 'timber', 'glass', 'hide'], w: 0.9, d: 0.8, h: 1.9, variants: 1,
  build: function (F) {
    for (const sx of [-0.4, 0.4]) { F.box(sx, 0, 0.32, 0.06, 0.48, 0.06, 0, F.col('ironBar'), 'metal'); F.box(sx, 0, -0.34, 0.06, 1.9, 0.06, 0, F.col('ironBar'), 'metal'); }
    F.box(0, 0.45, 0, 0.86, 0.06, 0.72, 0, F.col('plankDark'), 'timber');
    F.pillow(0, 0.51, 0.02, 0.74, 0.08, 0.6, 0, F.col('hideDark'), 'hide', { side: 0.3, puff: 0.2 });
    F.box(0, 0.55, -0.34, 0.8, 1.15, 0.04, 0, F.col('plankSoot'), 'timber');
    for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) F.ball(-0.24 + i * 0.24, 0.8 + j * 0.3, -0.3, 0.055, F.col(j === 1 ? 'retortGreen' : 'culletAmber'), 'glass');
    F.box(0, 1.72, -0.33, 0.5, 0.16, 0.02, 0, F.col('smokedGlass'), 'glass');
  }
});

/* 15. a sulfur crock with its lid and scoop, the yellow on its lip */
FURN({
  key: 'ge_poor_sulfur_crock', name: 'Lidded sulfur crock', culture: 'glass-eaters', tier: 'poor',
  type: 'vessel', role: 'vessel', setting: 'both', rooms: ['store', 'workshop', 'kitchen'],
  anchor: 'wall', clearance: { front: 0.3 }, materials: ['terracotta', 'stone', 'timber'], w: 0.5, d: 0.5, h: 0.62, variants: 1,
  build: function (F) {
    F.lathe(0, 0, 0, [[0.16, 0], [0.23, 0.2], [0.22, 0.42], [0.15, 0.52]], 0, F.col('clayDark'), 'terracotta', { nu: 12 });
    F.cyl(0, 0.52, 0, 0.17, 0.04, 0, F.col('plankRaw'), 'timber');
    F.box(0.12, 0.47, 0.1, 0.06, 0.04, 0.04, 0, F.col('sulfur'), 'stone');
    F.rod(-0.1, 0.56, 0, 0.05, 0.62, 0.05, 0.012, F.col('plankDark'), 'timber');
  }
});
