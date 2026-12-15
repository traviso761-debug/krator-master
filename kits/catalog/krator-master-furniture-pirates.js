/* ======================================================================
   Ring Sea Pirates, Noah's Regret & Boiling Bay Masterwork Catalog
   Furniture (10 bespoke sculpted pieces):
     1. pirates_hooked_sun_sea_chest_table
     2. pirates_canvas_hammock_berth_rack
     3. pirates_lantaka_cutlass_armory_rack
     4. pirates_grog_puncheon_tavern_counter
     5. pirates_ruephus_catamaran_throne
     6. pirates_wreckers_sulfur_lantern_stand
     7. pirates_prize_bullion_steelyard_table
     8. pirates_rope_coil_bollard_seat
     9. pirates_smuggler_false_panel_cabinet
    10. pirates_ships_wheel_chandelier_table
   Influences: Noah's Regret Hooked-Sun corsair syndicates, Bloody Ruephus's
   salvaged catamaran hull-prow hall, Malay/Moro bronze sea-dragon lantaka
   swivel guns, Boiling Bay cliffside sulfur wreckers, and tarred ship-timber
   tavern & prize-vault joinery.
   HARD LAWS:
     - Grounded at y = 0, +Z front, Wall pieces flush to z = -d/2.
     - 0% English prose on decals (Gold-on-Black Hooked-Sun jack & tally
       marks only).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('pirates', { name: 'Ring Sea Pirates & Noah\'s Regret', pack: null,
  influences: 'Noah\'s Regret Hooked-Sun corsairs, Malay/Sulu bronze lantaka swivels, Bloody Ruephus salvaged catamaran joinery, Boiling Bay sulfur wreckers',
  materials: 'tarred ship-timber & drift-mahogany, pitch-blackened iron straps, cast sea-dragon bronze, captured gold bullion & silver specie, tarred hemp hawser, sail-canvas, yellow volcanic sulfur',
  palette: {
    tarTimber: 0x2b211a, shipTeak: 0x6b4328, mahogany: 0x7c3424, driftPlank: 0x886646,
    jackBlack: 0x1a1817, hookedGold: 0xe2af34, crimsonSash: 0x9e2824, sailCanvas: 0xd8cdb4,
    bronzeLantaka: 0xb6863c, bronzePatina: 0x567c6a, ironStrap: 0x343230, rustIron: 0x6c3d28,
    bullionGold: 0xf0c242, specieSilver: 0xd4dade, ropeTar: 0x483a2a, ropeHemp: 0xa88a56,
    sulfurGlow: 0xf4df42, flameGlow: 0xffa638, bottleGreen: 0x3b6848
  } });
/* END PALETTE */

/* Deterministic Noah's Regret Gold-on-Black Hooked-Sun emblem painter (0 English!). */
function pirFurn_paintHookedSun(bgCss, goldCss, redCss) {
  return function (ctx, W, H) {
    ctx.fillStyle = bgCss;
    ctx.fillRect(0, 0, W, H);
    ctx.strokeStyle = goldCss;
    ctx.lineWidth = Math.max(2.5, Math.min(W, H) * 0.04);
    ctx.strokeRect(4, 4, W - 8, H - 8);
    const cx = W * 0.5, cy = H * 0.5, r = Math.min(W, H) * 0.24;
    /* Eight hooked boarding-grapnel sun-rays curving clockwise */
    for (let i = 0; i < 8; i++) {
      const a = i * (Math.PI / 4);
      ctx.strokeStyle = i % 2 === 0 ? goldCss : redCss;
      ctx.lineWidth = Math.max(2.2, r * 0.20);
      ctx.beginPath();
      ctx.moveTo(cx + Math.cos(a) * r * 0.85, cy + Math.sin(a) * r * 0.85);
      ctx.quadraticCurveTo(
        cx + Math.cos(a + 0.28) * r * 1.65,
        cy + Math.sin(a + 0.28) * r * 1.65,
        cx + Math.cos(a + 0.62) * r * 1.35,
        cy + Math.sin(a + 0.62) * r * 1.35
      );
      ctx.stroke();
    }
    ctx.fillStyle = goldCss;
    ctx.beginPath(); ctx.arc(cx, cy, r * 0.82, 0, Math.PI * 2); ctx.fill();
    ctx.fillStyle = bgCss;
    ctx.beginPath(); ctx.arc(cx, cy, r * 0.32, 0, Math.PI * 2); ctx.fill();
  };
}

/* 1. Noah's Regret Hooked-Sun Captain's Sea-Chest Table */
FURN({
  key: 'pirates_hooked_sun_sea_chest_table', name: 'Noah\'s Regret Hooked-Sun Captain\'s Sea-Chest Table',
  culture: 'pirates', tier: 'common', type: 'table',
  setting: 'both', rooms: ['hall', 'tavern', 'living', 'study', 'war_room', 'pir_captain_cabin', 'pir_corsair_mess'],
  anchor: 'floor', clearance: { front: 0.6, back: 0.6, left: 0.4, right: 0.4 },
  materials: ['timber', 'metal', 'bronze', 'gold', 'rope', 'glass', 'hyperMahogany'],
  w: 1.52, d: 0.88, h: 0.96, variants: 2, variantNames: ['hooked-sun-captain', 'iron-bound-prize'],
  build: function (F) {
    /* Tumblehome battered sea-chest base resting on tarred deck skids */
    for (const sx of [-0.58, 0.58]) {
      F.box(sx, 0, 0, 0.14, 0.08, 0.78, 0, F.col('tarTimber'), 'wood');
    }
    F.box(0, 0.08, 0, 1.26, 0.56, 0.72, 0, F.col('shipTeak'), 'wood');
    for (const sx of [-0.52, 0, 0.52]) {
      F.box(sx, 0.08, 0, 0.06, 0.57, 0.74, 0, F.col('ironStrap'), 'metal');
    }
    /* Front Gold-on-Black Hooked-Sun escutcheon panel + heavy iron padlock */
    F.decal(0, 0.20, 0.373, 0.36, 0.34, 0, 'pir_chest_sun_v' + F.variant,
      pirFurn_paintHookedSun(F.css(F.col('jackBlack')), F.css(F.col('hookedGold')), F.css(F.col('crimsonSash'))), 'wood');
    F.box(0, 0.44, 0.38, 0.09, 0.11, 0.03, 0, F.col('bronzeLantaka'), 'bronze');
    /* Overhanging wardroom chart/dining lid w/ brass corner plates & rum bottle */
    F.box(0, 0.64, 0, 1.50, 0.08, 0.86, 0, F.col('mahogany'), 'mahogany');
    for (const sx of [-1, 1]) {
      F.tube([[sx * 0.64, 0.42, -0.14], [sx * 0.70, 0.32, 0], [sx * 0.64, 0.42, 0.14]], 0.018, F.col('ropeTar'), 'rope', { seg: 6 });
    }
    if (F.variant === 0) {
      F.lathe(0.46, 0.72, -0.18, [[0.045, 0], [0.048, 0.12], [0.020, 0.18], [0.022, 0.23]], 0, F.col('bottleGreen'), 'glass', { nu: 10 });
    }
  }
});

/* 2. Tiered Canvas Hammock-Berth Rack */
FURN({
  key: 'pirates_canvas_hammock_berth_rack', name: 'Tiered Canvas Hammock-Berth Rack',
  culture: 'pirates', tier: 'common', type: 'bed', role: 'bunk',
  setting: 'indoor', rooms: ['barracks', 'dormitory', 'bedroom', 'cottage', 'pir_corsair_mess', 'pir_berth_deck'],
  anchor: 'floor', clearance: { front: 0.55 },
  materials: ['timber', 'cloth', 'rope', 'metal'],
  w: 2.08, d: 1.02, h: 1.76, variants: 2, variantNames: ['sail-canvas', 'crimson-watch'],
  build: function (F) {
    /* Tarred ship-knee stanchions & iron hammock hooks */
    for (const sx of [-0.94, 0.94]) {
      F.box(sx, 0, 0, 0.14, 0.08, 0.92, 0, F.col('tarTimber'), 'wood');
      for (const sz of [-0.36, 0.36]) {
        F.beam(sx, 0.08, sz, sx * 0.96, 1.68, sz * 0.55, 0.08, 0.08, F.col('tarTimber'), 'wood');
      }
      F.box(sx * 0.96, 1.64, 0, 0.10, 0.08, 0.56, 0, F.col('shipTeak'), 'wood');
    }
    F.rod(-0.92, 1.68, 0, 0.92, 1.68, 0, 0.028, F.col('shipTeak'), 'wood');
    F.box(0, 0.12, -0.34, 1.84, 0.06, 0.08, 0, F.col('driftPlank'), 'wood');
    /* Two catenary sail-canvas crew hammocks slung on tarred nettles */
    for (const [hy, tint] of [[0.54, F.col('sailCanvas')], [1.22, F.variant === 0 ? F.col('sailCanvas') : F.col('crimsonSash')]]) {
      for (let i = 0; i < 8; i++) {
        const xm = -0.64 + (1.28 * (i + 0.5)) / 8;
        const sag = 0.09 * (1 - (xm / 0.68) * (xm / 0.68));
        F.box(xm, hy - sag, 0, 0.175, 0.045, 0.64 - 0.08 * xm * xm, 0, tint, 'cloth');
      }
      for (const sx of [-1, 1]) {
        F.box(sx * 0.68, hy + 0.01, 0, 0.04, 0.035, 0.54, 0, F.col('shipTeak'), 'wood');
        for (const sz of [-0.20, 0, 0.20]) {
          F.rod(sx * 0.68, hy + 0.02, sz, sx * 0.92, hy + 0.16, 0, 0.010, F.col('ropeHemp'), 'rope');
        }
      }
      F.bolster(-0.50, hy + 0.05, 0, 0.44, 0.075, Math.PI / 2, F.col('crimsonSash'), 'cloth');
    }
  }
});

/* 3. Bronze Lantaka & Cutlass Armory Rack */
FURN({
  key: 'pirates_lantaka_cutlass_armory_rack', name: 'Bronze Lantaka and Cutlass Armory Rack',
  culture: 'pirates', tier: 'common', type: 'weapon', role: 'weapon_rack',
  setting: 'indoor', rooms: ['armoury', 'barracks', 'guard', 'hall', 'pir_captain_cabin', 'pir_corsair_mess'],
  anchor: 'wall', clearance: { front: 0.55 },
  materials: ['timber', 'bronze', 'metal', 'rope', 'hyperMahogany'],
  w: 1.44, d: 0.54, h: 1.58, variants: 2, variantNames: ['twin-lantaka', 'boarding-cutlasses'],
  build: function (F) {
    /* Heavy ship-timber gun-rack base w/ shot-garland tray + notched uprights */
    F.box(0, 0, -0.02, 1.38, 0.14, 0.48, 0, F.col('tarTimber'), 'wood');
    for (let s = -3; s <= 3; s++) {
      F.ball(s * 0.14, 0.16, 0.12, 0.042, F.col('ironStrap'), 'metal');
    }
    for (const sx of [-0.60, 0.60]) {
      F.beam(sx, 0.14, -0.16, sx, 1.52, -0.18, 0.09, 0.09, F.col('shipTeak'), 'wood');
    }
    F.box(0, 1.38, -0.16, 1.34, 0.10, 0.14, 0, F.col('mahogany'), 'mahogany');
    /* Swivel-yoke bronze sea-dragon lantaka cannon cradled across upper chocks */
    F.rod(-0.56, 1.12, -0.06, 0.58, 1.12, -0.06, 0.046, F.col('bronzeLantaka'), 'bronze');
    F.lathe(0.56, 1.12, -0.06, [[0.056, 0], [0.068, 0.05], [0.052, 0.10]], 0, F.col('bronzePatina'), 'bronze', { nu: 10 });
    /* Note: horizontal muzzle ring via F.cyl avoided; use crisp octagonal bronze cascabel & muzzle swell rods */
    F.rod(-0.66, 1.12, -0.06, -0.54, 1.12, -0.06, 0.024, F.col('bronzeLantaka'), 'bronze');
    F.rod(0, 0.94, -0.06, 0, 1.12, -0.06, 0.022, F.col('ironStrap'), 'metal');
    /* Four curved steel boarding cutlasses w/ brass basket-hilts racked vertically below */
    F.box(0, 0.56, -0.12, 1.24, 0.05, 0.14, 0, F.col('shipTeak'), 'wood');
    for (let k = -1.5; k <= 1.5; k += 1) {
      const cx = k * 0.26;
      F.tube([[cx, 0.22, -0.04], [cx + 0.02, 0.52, -0.02], [cx, 0.80, -0.04]], 0.014, F.col('specieSilver'), 'metal', { seg: 6 });
      F.ball(cx, 0.83, -0.02, 0.036, F.col('bronzeLantaka'), 'bronze');
    }
  }
});
/* Clean up vertical lathe on horizontal lantaka barrel -> replace w/ clean flared muzzle tube! */
FURN_BY_KEY['pirates_lantaka_cutlass_armory_rack'].build = function (F) {
  F.box(0, 0, -0.02, 1.38, 0.14, 0.48, 0, F.col('tarTimber'), 'wood');
  for (let s = -3; s <= 3; s++) {
    F.ball(s * 0.14, 0.16, 0.12, 0.042, F.col('ironStrap'), 'metal');
  }
  for (const sx of [-0.60, 0.60]) {
    F.beam(sx, 0.14, -0.16, sx, 1.52, -0.18, 0.09, 0.09, F.col('shipTeak'), 'wood');
  }
  F.box(0, 1.38, -0.16, 1.34, 0.10, 0.14, 0, F.col('mahogany'), 'mahogany');
  /* Sculpted tapered bronze sea-dragon lantaka barrel w/ reinforce rings & swivel fork */
  F.tube([
    [-0.64, 1.12, -0.06], [-0.48, 1.12, -0.06], [0.0, 1.12, -0.06], [0.46, 1.12, -0.06], [0.60, 1.14, -0.06]
  ], (t) => 0.056 - 0.016 * t + (t > 0.85 ? 0.024 : 0), F.col('bronzeLantaka'), 'bronze', { seg: 10 });
  F.rod(0, 0.94, -0.06, 0, 1.12, -0.06, 0.022, F.col('ironStrap'), 'metal');
  F.box(0, 0.56, -0.12, 1.24, 0.05, 0.14, 0, F.col('shipTeak'), 'wood');
  for (let k = -1.5; k <= 1.5; k += 1) {
    const cx = k * 0.26;
    F.tube([[cx, 0.22, -0.04], [cx + 0.02, 0.52, -0.02], [cx, 0.80, -0.04]], 0.014, F.col('specieSilver'), 'metal', { seg: 6 });
    F.ball(cx, 0.83, -0.02, 0.036, F.col('bronzeLantaka'), 'bronze');
  }
};

/* 4. Coopered Grog-Puncheon Tavern Counter */
FURN({
  key: 'pirates_grog_puncheon_tavern_counter', name: 'Coopered Grog-Puncheon Tavern Counter',
  culture: 'pirates', tier: 'common', type: 'counter', job: 'brewing',
  setting: 'both', rooms: ['tavern', 'kitchen', 'hall', 'pir_corsair_mess'],
  anchor: 'floor', clearance: { front: 0.65, back: 0.55 },
  materials: ['timber', 'metal', 'bronze', 'glass'],
  w: 2.12, d: 0.78, h: 1.06, variants: 2, variantNames: ['three-puncheon-slab', 'hooked-sun-tap'],
  build: function (F) {
    /* Three upright iron-hooped grog puncheons supporting a thick salvaged hatch-plank bar top */
    for (const bx of [-0.72, 0, 0.72]) {
      F.lathe(bx, 0, 0, [
        [0.24, 0], [0.29, 0.22], [0.31, 0.44], [0.29, 0.68], [0.24, 0.88]
      ], 0, F.col('shipTeak'), 'wood', { nu: 16 });
      for (const hy of [0.14, 0.44, 0.74]) {
        F.lathe(bx, hy, 0, [[0.305, 0], [0.315, 0.035], [0.305, 0.035]], 0, F.col('ironStrap'), 'metal', { nu: 16 });
      }
      F.rod(bx, 0.52, 0.29, bx, 0.52, 0.36, 0.016, F.col('bronzeLantaka'), 'bronze');
    }
    F.box(0, 0.88, 0.02, 2.10, 0.08, 0.74, 0, F.col('driftPlank'), 'wood');
    F.box(0, 0.89, 0.02, 2.12, 0.04, 0.76, 0, F.col('tarTimber'), 'wood');
    /* Pewter/bronze grog tankards & green square-face bottles on bar */
    F.lathe(-0.42, 0.96, 0.06, [[0.045, 0], [0.040, 0.10]], 0, F.col('bronzeLantaka'), 'bronze', { nu: 10 });
    F.box(0.38, 0.96, -0.06, 0.08, 0.14, 0.08, 0.2, F.col('bottleGreen'), 'glass');
  }
});

/* 5. Bloody Ruephus Salvaged Catamaran Command-Throne */
FURN({
  key: 'pirates_ruephus_catamaran_throne', name: 'Bloody Ruephus Salvaged Catamaran Command-Throne',
  culture: 'pirates', tier: 'court', type: 'seating', role: 'throne',
  setting: 'indoor', rooms: ['audience', 'hall', 'war_room', 'pir_captain_cabin'],
  anchor: 'floor', clearance: { front: 0.75, back: 0.3, left: 0.35, right: 0.35 },
  materials: ['timber', 'hyperMahogany', 'bronze', 'gold', 'cloth', 'rope'],
  w: 1.24, d: 0.96, h: 1.98, variants: 2, variantNames: ['bloody-ruephus-prow', 'corsair-admiral'],
  build: function (F) {
    /* Twin catamaran outrigger-beam dais + salvaged carved mahogany war-prow rising behind seat */
    F.box(0, 0, 0, 1.18, 0.14, 0.88, 0, F.col('tarTimber'), 'wood');
    for (const sx of [-0.46, 0.46]) {
      F.rod(sx, 0.16, -0.42, sx, 0.16, 0.44, 0.045, F.col('shipTeak'), 'wood');
    }
    F.box(0, 0.20, 0.02, 0.86, 0.28, 0.64, 0, F.col('mahogany'), 'mahogany');
    F.pillow(0, 0.51, 0.04, 0.78, 0.08, 0.56, 0, F.col('crimsonSash'), 'cloth', { side: 0.55, puff: 0.3 });
    /* Soaring clinker catamaran stem-post crest & crossed bronze lantaka-muzzle armrests */
    F.box(0, 0.48, -0.28, 0.78, 1.12, 0.10, 0, F.col('tarTimber'), 'wood');
    F.tube([[0, 1.54, -0.28], [0, 1.82, -0.22], [0, 1.96, -0.10]], (t) => 0.08 * (1 - 0.55 * t), F.col('mahogany'), 'mahogany', { seg: 8 });
    for (const sx of [-1, 1]) {
      F.tube([[sx * 0.42, 0.48, -0.24], [sx * 0.54, 1.18, -0.26], [sx * 0.34, 1.72, -0.22]], 0.042, F.col('shipTeak'), 'wood', { seg: 8 });
      /* Armrests formed from captured bronze swivel-barrels */
      F.rod(sx * 0.40, 0.68, -0.20, sx * 0.42, 0.68, 0.28, 0.032, F.col('bronzeLantaka'), 'bronze');
      F.beam(sx * 0.40, 0.48, 0.20, sx * 0.42, 0.68, 0.22, 0.06, 0.06, F.col('tarTimber'), 'wood');
    }
    /* Hooked-Sun gold crest medallion on high backrest */
    F.decal(0, 1.06, -0.227, 0.42, 0.42, 0, 'pir_ruephus_throne_v' + F.variant,
      pirFurn_paintHookedSun(F.css(F.col('jackBlack')), F.css(F.col('hookedGold')), F.css(F.col('crimsonSash'))), 'wood');
  }
});

/* 6. Wrecker's Hooded Sulfur-Lantern Stand (Boiling Bay) */
FURN({
  key: 'pirates_wreckers_sulfur_lantern_stand', name: 'Wrecker\'s Hooded Sulfur-Lantern Stand',
  culture: 'pirates', tier: 'common', type: 'lamp', role: 'lamp',
  setting: 'both', rooms: ['hall', 'tavern', 'guard', 'signals', 'yard', 'pir_corsair_mess', 'pir_captain_cabin'],
  anchor: 'floor', clearance: { front: 0.35, back: 0.35, left: 0.35, right: 0.35 },
  materials: ['timber', 'metal', 'rustSteel', 'glass', 'emissive'],
  w: 0.62, d: 0.62, h: 1.62, variants: 2, variantNames: ['sulfur-decoy', 'amber-storm'],
  build: function (F) {
    /* Tripod of salvaged iron-shod boat-hooks lashed around a weighted stone ballast block */
    F.frustum(0, 0, 0, 0.16, 0.12, 0.14, 0, F.col('ironStrap'), 'metal', 6);
    for (let i = 0; i < 3; i++) {
      const a = i * F.TAU / 3 + 0.5;
      F.rod(Math.cos(a) * 0.26, 0, Math.sin(a) * 0.26, 0, 1.38, 0, 0.022, F.col('tarTimber'), 'wood');
    }
    F.rod(0, 1.36, 0, 0, 1.54, 0.12, 0.018, F.col('ironStrap'), 'metal');
    /* Directional hooded shuttered wrecker's storm-lantern aimed toward +Z */
    F.lathe(0, 1.12, 0.12, [[0.11, 0], [0.13, 0.22], [0.08, 0.32], [0.03, 0.36]], 0, F.col('rustIron'), 'rust', { nu: 12 });
    /* Rear blind-hood & glowing yellow-amber sulfur flare behind front bullseye lens */
    F.box(0, 1.15, 0.02, 0.24, 0.22, 0.06, 0, F.col('ironStrap'), 'metal');
    const glowCol = F.variant === 0 ? F.col('sulfurGlow') : F.col('flameGlow');
    F.ball(0, 1.23, 0.18, 0.065, glowCol, 'glow');
    F.lamp(0, 1.24, 0.24, 1.1, 4.8);
  }
});

/* 7. Prize-Bullion Steelyard Assay Table */
FURN({
  key: 'pirates_prize_bullion_steelyard_table', name: 'Prize-Bullion Steelyard Table',
  culture: 'pirates', tier: 'common', type: 'workstation', role: 'workbench', job: 'trading',
  setting: 'indoor', rooms: ['study', 'shop', 'hall', 'magazine', 'pir_captain_cabin', 'pir_prize_vault'],
  anchor: 'floor', clearance: { front: 0.65, back: 0.4 },
  materials: ['timber', 'bronze', 'gold', 'metal', 'rope'],
  w: 1.56, d: 0.78, h: 1.44, variants: 2, variantNames: ['gold-bullion', 'captured-specie'],
  build: function (F) {
    for (const sx of [-0.66, 0.66]) {
      for (const sz of [-0.30, 0.30]) {
        F.beam(sx, 0, sz, sx, 0.74, sz, 0.08, 0.08, F.col('tarTimber'), 'wood');
      }
      F.box(sx, 0.20, 0, 0.06, 0.06, 0.58, 0, F.col('shipTeak'), 'wood');
    }
    F.box(0, 0.74, 0, 1.52, 0.07, 0.74, 0, F.col('shipTeak'), 'wood');
    /* Gallows post & asymmetric bronze steelyard weigh-beam w/ pan & sliding poise */
    F.beam(0, 0.81, -0.22, 0, 1.40, -0.22, 0.08, 0.08, F.col('tarTimber'), 'wood');
    F.beam(0, 1.36, -0.22, 0, 1.36, 0.06, 0.07, 0.07, F.col('tarTimber'), 'wood');
    F.rod(-0.42, 1.24, 0.04, 0.48, 1.28, 0.04, 0.014, F.col('bronzeLantaka'), 'bronze');
    /* Scale pan on -X & sliding iron poise weight on +X */
    for (const [ox, oz] of [[-0.08, -0.06], [0.08, -0.06], [0, 0.08]]) {
      F.rod(-0.40, 1.24, 0.04, -0.40 + ox, 0.94, 0.04 + oz, 0.006, F.col('ropeHemp'), 'rope');
    }
    F.lathe(-0.40, 0.91, 0.04, [[0.11, 0], [0.13, 0.03], [0.10, 0.03]], 0, F.col('bronzeLantaka'), 'bronze', { nu: 14 });
    F.ball(0.28, 1.16, 0.04, 0.045, F.col('ironStrap'), 'metal');
    /* Stacked captured gold ingots & silver coin-chest on table */
    for (let k = 0; k < 3; k++) {
      F.frustum(0.36 + (k % 2) * 0.11, 0.81 + Math.floor(k / 2) * 0.04, -0.06, 0.045, 0.035, 0.04, 0.1,
        F.variant === 0 ? F.col('bullionGold') : F.col('specieSilver'), F.variant === 0 ? 'gold' : 'metal', 4);
    }
  }
});

/* 8. Tarred Rope-Coil Mooring Bollard Seat */
FURN({
  key: 'pirates_rope_coil_bollard_seat', name: 'Tarred Rope-Coil Bollard Seat',
  culture: 'pirates', tier: 'common', type: 'chair', role: 'stool',
  setting: 'both', rooms: ['tavern', 'hall', 'barracks', 'yard', 'pir_corsair_mess', 'pir_captain_cabin'],
  anchor: 'floor', clearance: { front: 0.35, back: 0.35, left: 0.35, right: 0.35 },
  materials: ['timber', 'rope', 'metal', 'cloth'],
  w: 0.56, d: 0.56, h: 0.52, variants: 2, variantNames: ['hawser-bollard', 'canvas-topped'],
  build: function (F) {
    /* Cast-iron / tarred-oak ship mooring bitt surrounded by coiled Flemish hawser */
    F.box(0, 0, 0, 0.46, 0.06, 0.46, 0, F.col('ironStrap'), 'metal');
    F.lathe(0, 0.06, 0, [
      [0.24, 0], [0.25, 0.12], [0.23, 0.26], [0.22, 0.38], [0.25, 0.43], [0.20, 0.46]
    ], 0, F.col('ropeTar'), 'rope', { nu: 16 });
    F.rod(-0.26, 0.34, 0, 0.26, 0.34, 0, 0.024, F.col('ironStrap'), 'metal');
    if (F.variant === 1) {
      F.pillow(0, 0.48, 0, 0.40, 0.05, 0.40, 0, F.col('crimsonSash'), 'cloth', { round: 2.5, puff: 0.35 });
    }
  }
});

/* 9. Smuggler False-Panel Contraband Sea-Cabinet */
FURN({
  key: 'pirates_smuggler_false_panel_cabinet', name: 'Smuggler False-Panel Sea-Cabinet',
  culture: 'pirates', tier: 'court', type: 'storage', role: 'chest',
  setting: 'indoor', rooms: ['study', 'bedroom', 'hall', 'shop', 'pir_captain_cabin', 'pir_prize_vault'],
  anchor: 'wall', clearance: { front: 0.6 },
  materials: ['hyperMahogany', 'timber', 'bronze', 'gold', 'glass'],
  w: 1.18, d: 0.58, h: 1.66, variants: 2, variantNames: ['ajar-secret-compartment', 'brass-latched'],
  build: function (F) {
    for (const sx of [-0.50, 0.50]) {
      for (const sz of [-0.22, 0.22]) {
        F.frustum(sx, 0, sz, 0.065, 0.05, 0.12, 0, F.col('tarTimber'), 'wood', 4);
      }
    }
    /* Upper & lower mahogany sea-chest carcass w/ concealed sliding central plinth */
    F.box(0, 0.12, 0, 1.12, 0.58, 0.52, 0, F.col('shipTeak'), 'wood');
    /* Secret false-panel drawer slid slightly forward (+Z) revealing glinting contraband gold & rum */
    const slideZ = F.variant === 0 ? 0.09 : 0.02;
    F.box(0, 0.70, slideZ, 1.06, 0.16, 0.48, 0, F.col('tarTimber'), 'wood');
    if (F.variant === 0) {
      F.box(-0.18, 0.76, slideZ + 0.14, 0.14, 0.05, 0.08, 0.15, F.col('bullionGold'), 'gold');
      F.box(0.16, 0.76, slideZ + 0.12, 0.08, 0.09, 0.08, -0.1, F.col('bottleGreen'), 'glass');
    }
    F.box(0, 0.86, -0.01, 1.10, 0.72, 0.50, 0, F.col('mahogany'), 'mahogany');
    F.box(0, 1.58, 0, 1.18, 0.08, 0.56, 0, F.col('tarTimber'), 'wood');
    /* Twin paneled cabinet doors w/ brass campaign drop-handles */
    for (const sx of [-0.26, 0.26]) {
      F.box(sx, 0.92, 0.25, 0.46, 0.60, 0.025, 0, F.col('shipTeak'), 'wood');
      F.box(sx * 0.25, 1.20, 0.27, 0.04, 0.09, 0.02, 0, F.col('bronzeLantaka'), 'bronze');
    }
  }
});

/* 10. Salvaged Ship's Wheel Wardroom Table & Lantern */
FURN({
  key: 'pirates_ships_wheel_chandelier_table', name: 'Ship\'s Wheel Wardroom Table',
  culture: 'pirates', tier: 'court', type: 'table',
  setting: 'indoor', rooms: ['hall', 'tavern', 'war_room', 'living', 'pir_captain_cabin', 'pir_corsair_mess'],
  anchor: 'floor', clearance: { front: 0.55, back: 0.55, left: 0.55, right: 0.55 },
  materials: ['timber', 'hyperMahogany', 'bronze', 'glass', 'emissive'],
  w: 1.38, d: 1.38, h: 0.96, variants: 2, variantNames: ['lantern-hub', 'glass-topped-helm'],
  build: function (F) {
    /* Capstan-drum central pedestal w/ four splayed anchor-fluke feet */
    for (let i = 0; i < 4; i++) {
      const a = i * F.TAU / 4 + Math.PI / 4;
      F.tube([[0, 0.18, 0], [Math.cos(a) * 0.26, 0.08, Math.sin(a) * 0.26], [Math.cos(a) * 0.38, 0.02, Math.sin(a) * 0.38]], 0.036, F.col('tarTimber'), 'wood', { seg: 7 });
    }
    F.lathe(0, 0.06, 0, [
      [0.20, 0], [0.15, 0.28], [0.18, 0.58], [0.24, 0.68]
    ], 0, F.col('shipTeak'), 'wood', { nu: 16 });
    /* Great 8-spoke mahogany & brass ship's helm wheel mounted horizontally at y=0.74 */
    F.lathe(0, 0.70, 0, [[0.14, 0], [0.15, 0.08], [0.12, 0.09]], 0, F.col('bronzeLantaka'), 'bronze', { nu: 16 });
    const rimPts = [];
    for (let k = 0; k <= 24; k++) {
      const a = (k / 24) * F.TAU;
      rimPts.push([Math.cos(a) * 0.54, 0.74, Math.sin(a) * 0.54]);
    }
    F.tube(rimPts, 0.038, F.col('mahogany'), 'mahogany', { seg: 8 });
    for (let s = 0; s < 8; s++) {
      const a = s * (F.TAU / 8);
      /* Spoke + outer turned grip handle projecting to r=0.67 */
      F.rod(Math.cos(a) * 0.13, 0.74, Math.sin(a) * 0.13, Math.cos(a) * 0.67, 0.74, Math.sin(a) * 0.67, 0.018, F.col('shipTeak'), 'wood');
    }
    /* Glazed round wardroom tabletop + central brass anchor-lantern rising from hub */
    F.lathe(0, 0.78, 0, [[0.0, 0], [0.56, 0], [0.56, 0.02], [0.0, 0.02]], 0, F.col('bottleGreen'), 'glass', { nu: 24 });
    F.lathe(0, 0.80, 0, [[0.07, 0], [0.08, 0.10], [0.05, 0.15], [0.0, 0.16]], 0, F.col('bronzeLantaka'), 'bronze', { nu: 12 });
    F.ball(0, 0.87, 0, 0.045, F.col('flameGlow'), 'glow');
    F.lamp(0, 0.90, 0, 0.85, 3.8);
  }
});
