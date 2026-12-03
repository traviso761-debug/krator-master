/* ======================================================================
   SW Arcology Vassal Masterwork Furniture (8 pieces):
     - Drum / Drïm ('vinvolk', 4 pieces): Militarist/Vothic frontier
       chiefdom built around the 836 m radial-fin Drum tower and "The
       Cauldron" beast-pit arena. Dark rolled boiler steel, L01 radial-fin
       gussets, porphyry crimson, bronze-stamped Vothic diamond & fin-drum
       marks, Horton pressure-sphere salvage, and cave-tank mushroom trays.
     - Torus / Tors ('rinkvolk', 4 pieces): Sunlit agricultural Forest-Ring
       chiefdom ("the Kingdom's larder"). Sunlit white Ancient ceramic-alloy,
       harvest amber-cider gold, terrace moss green, coopered orchard oak,
       stainless seed-preservation arks, and ruby fruitvine clusters.
   HARD CULTURAL LAWS:
     - 0% arthropod chitin/carapace on furniture!
     - Redrawn 33-letter Vothic script & Vinvolk/Rinkvolk emblems (0 English!).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('vinvolk', { name: 'Drum (Vinvolk)', pack: null,
  influences: 'Ruined L01 radial-fin Drum arcology salvage, Vothic garrison porphyry & bronze, Scyvoi-march frontier ironwork',
  materials: 'rolled boiler steel, L01 radial-fin plate, scorched walnut, porphyry crimson cloth, weathered drum-bronze, galvanized grate, amber-cap & ash-shelf cave fungi',
  palette: {
    drumSteel: 0x36383a, drumSteelLight: 0x565b5e, drumFinGrey: 0x7c7a72, drumRivet: 0x222325,
    drumBronze: 0xa8823e, drumGold: 0xd0a53c, drumPorphyry: 0x6e2832, drumCrimson: 0x8c2e3a,
    drumAshCloth: 0xcfc4ae, drumWalnut: 0x523c28, drumSubstrate: 0x42382e,
    fungusAmber: 0xd88c34, fungusCap: 0x9c6438, fungusPale: 0xd8ceb4, lampWarm: 0xffc868
  } });

FURN_CULTURE('rinkvolk', { name: 'Torus (Rinkvolk)', pack: null,
  influences: 'Ruined 1,440 m Forest-Ring terrace arcology, sunlit Ancient ceramic bulkheads, orchard cooperage & botanical seed vaults',
  materials: 'sunlit white Ancient ceramic-composite, brushed stainless alloy, seasoned orchard oak, harvest amber-cider gold, terrace moss, ruby fruitvine, amber glass',
  palette: {
    ringCeramicWhite: 0xeeebe2, ringCeramicWarm: 0xdad5c8, ringStainless: 0xaeb6b8, ringSteelDark: 0x4c5654,
    ringBronze: 0xc49438, ringAmberGold: 0xe4b248, ringOrchardOak: 0x7c5636, ringOakLight: 0xa67c52,
    ringMoss: 0x567448, ringLeafBright: 0x6c9254, ringRubyVine: 0x7a2638, ringBerry: 0x9e2c44,
    ringTerracotta: 0xb66844, ringSoil: 0x4a3a2c, ringGlassAmber: 0xdca03c, ringFlame: 0xffbc4c, ringEmber: 0xe06424
  } });
/* END PALETTE */

function swaFurn_paintVinvolk(g, W, H, bgCol, finCol, porphCol, goldCol) {
  g.fillStyle = bgCol;
  g.fillRect(0, 0, W, H);
  const pad = Math.min(W, H) * 0.09;
  g.strokeStyle = goldCol;
  g.lineWidth = Math.max(1.8, Math.min(W, H) * 0.035);
  g.strokeRect(pad, pad, W - pad * 2, H - pad * 2);
  /* Drum cylinder with 5 radial structural fins + inner Vothic sun-diamond */
  const cx = W * 0.5, cy = H * 0.52, R = Math.min(W, H) * 0.30;
  g.fillStyle = finCol;
  g.fillRect(cx - R * 0.9, cy - R * 0.72, R * 1.8, R * 1.5);
  for (let i = -2; i <= 2; i++) {
    g.fillRect(cx + i * R * 0.38 - R * 0.07, cy - R * 1.05, R * 0.14, R * 1.92);
  }
  g.fillStyle = porphCol;
  g.beginPath();
  g.moveTo(cx, cy - R * 0.52); g.lineTo(cx + R * 0.44, cy + R * 0.04);
  g.lineTo(cx, cy + R * 0.60); g.lineTo(cx - R * 0.44, cy + R * 0.04);
  g.closePath(); g.fill();
  g.fillStyle = goldCol;
  g.beginPath(); g.arc(cx, cy + R * 0.04, R * 0.14, 0, Math.PI * 2); g.fill();
}

function swaFurn_paintRinkvolk(g, W, H, bgCol, ceramicCol, mossCol, rubyCol, goldCol) {
  g.fillStyle = bgCol;
  g.fillRect(0, 0, W, H);
  const pad = Math.min(W, H) * 0.09;
  g.strokeStyle = goldCol;
  g.lineWidth = Math.max(1.8, Math.min(W, H) * 0.035);
  g.strokeRect(pad, pad, W - pad * 2, H - pad * 2);
  /* Elevated Forest Ring torus + hanging ruby fruitvine clusters */
  const cx = W * 0.5, cy = H * 0.42, R = Math.min(W, H) * 0.28;
  g.strokeStyle = ceramicCol;
  g.lineWidth = Math.max(3, R * 0.28);
  g.beginPath(); g.arc(cx, cy, R * 0.76, 0, Math.PI * 2); g.stroke();
  g.strokeStyle = mossCol;
  g.lineWidth = Math.max(1.5, R * 0.10);
  for (const sx of [-0.72, -0.36, 0.36, 0.72]) {
    const vx = cx + sx * R;
    g.beginPath(); g.moveTo(vx, cy + R * 0.24); g.lineTo(vx, cy + R * 0.96); g.stroke();
    g.fillStyle = rubyCol;
    g.beginPath(); g.arc(vx, cy + R * 1.04, R * 0.14, 0, Math.PI * 2); g.fill();
  }
}

/* ======================================================================
   DRUM / VINVOLK (4 Militarist & Vothic-Frontier Salvage Pieces)
   ====================================================================== */

/* 1. swa_drum_mushroom_rack */
FURN({
  key: 'swa_drum_mushroom_rack',
  name: 'Drum radial-fin steel mushroom substrate rack',
  culture: 'vinvolk', tier: 'common', wealth: [0.15, 1], type: 'storage', role: 'larder', job: 'fungiculture', setting: 'indoor',
  rooms: ['store', 'kitchen', 'workshop', 'cottage', 'living'], anchor: 'wall',
  clearance: { front: 0.7 }, materials: ['metal', 'stone', 'food', 'bronze'],
  w: 1.56, d: 0.72, h: 1.78, variants: 2,
  build: function (F) {
    const st = F.col('drumSteel'), lt = F.col('drumSteelLight'), brz = F.col('drumBronze');
    /* Reclaimed L01 vertical steel fin uprights flush to z = -0.36 + 3 substrate beds */
    for (const sx of [-0.70, 0.70]) {
      F.box(sx, 0, -0.28, 0.08, 1.76, 0.16, 0, st, 'metal');
      F.box(sx, 0, 0.24, 0.06, 1.62, 0.08, 0, st, 'metal');
    }
    for (let lv = 0; lv < 3; lv++) {
      const y = 0.24 + lv * 0.56;
      F.box(0, y, -0.02, 1.48, 0.10, 0.64, 0, lt, 'metal');
      F.box(0, y + 0.10, -0.02, 1.38, 0.04, 0.56, 0, F.col('drumSubstrate'), 'stone');
      /* Sculpted clusters of Drum cave amber-caps & pale oyster shelves */
      for (let m = 0; m < 5; m++) {
        const mx = -0.52 + m * 0.26 + ((lv % 2) * 0.05 - 0.025), mz = -0.08 + ((m + lv) % 3 - 1) * 0.11;
        const capH = 0.11 + ((m + lv) % 2) * 0.05;
        F.lathe(mx, y + 0.14, mz, [
          [0.024, 0], [0.020, capH * 0.65], [0.085, capH * 0.72], [0.065, capH], [0.0, capH * 1.08]
        ], 0, F.col((m + lv) % 2 ? 'fungusAmber' : 'fungusPale'), 'food', { nu: 12 });
      }
    }
    const cBg = F.css(st), cFin = F.css(F.col('drumFinGrey')), cPorph = F.css(F.col('drumPorphyry')), cGold = F.css(F.col('drumGold'));
    F.decal(0, 1.48, 0.305, 0.42, 0.24, 0, 'swa_drum_mush_tag_' + F.variant, function (g, W, H) {
      swaFurn_paintVinvolk(g, W, H, cBg, cFin, cPorph, cGold);
    }, 'bronze');
    F.rod(0.74, 0.12, -0.18, 0.74, 1.68, -0.18, 0.018, brz, 'bronze');
  }
});

/* 2. swa_drum_cable_spool_bench */
FURN({
  key: 'swa_drum_cable_spool_bench',
  name: 'Sky-Gate steel cable-spool and porphyry plate bench',
  culture: 'vinvolk', tier: 'common', wealth: [0.15, 1], type: 'bench', role: 'bench', setting: 'both',
  rooms: ['hall', 'tavern', 'barracks', 'guard', 'living', 'cottage', 'yard'], anchor: 'floor',
  clearance: { front: 0.65 }, materials: ['metal', 'timber', 'cloth', 'bronze'],
  w: 1.76, d: 0.68, h: 0.88, variants: 2,
  build: function (F) {
    const st = F.col('drumSteel'), lt = F.col('drumSteelLight'), wd = F.col('drumWalnut'), porph = F.col('drumPorphyry');
    /* Twin salvaged hoist cable-spool drum pedestals with wound steel hawser cores */
    for (const sx of [-0.62, 0.62]) {
      F.lathe(sx, 0, 0.02, [
        [0.25, 0.0], [0.25, 0.045], [0.15, 0.05], [0.15, 0.37], [0.25, 0.375], [0.25, 0.42], [0.0, 0.42]
      ], 0, st, 'metal', { nu: 16 });
      F.cyl(sx, 0.06, 0.02, 0.175, 0.30, 0, lt, 'metal');
    }
    /* Heavy walnut seat plank + riveted radial-fin steel backrest with Vinvolk emblem */
    F.box(0, 0.42, 0.04, 1.72, 0.07, 0.54, 0, wd, 'wood');
    F.pillow(0, 0.48, 0.05, 1.54, 0.06, 0.44, 0, porph, 'cloth', { puff: 0.35 });
    for (const sx of [-0.64, 0, 0.64]) {
      F.beam(sx, 0.42, -0.22, sx, 0.86, -0.28, 0.07, 0.05, st, 'metal');
    }
    F.box(0, 0.62, -0.26, 1.68, 0.22, 0.04, 0, lt, 'metal');
    const cBg = F.css(st), cFin = F.css(F.col('drumFinGrey')), cPorph = F.css(porph), cGold = F.css(F.col('drumGold'));
    F.decal(0, 0.64, -0.235, 0.38, 0.18, 0, 'swa_drum_bench_emb_' + F.variant, function (g, W, H) {
      swaFurn_paintVinvolk(g, W, H, cBg, cFin, cPorph, cGold);
    }, 'bronze');
  }
});

/* 3. swa_drum_horton_bunk */
FURN({
  key: 'swa_drum_horton_bunk',
  name: 'Curved Horton-sphere hull double garrison bunk',
  culture: 'vinvolk', tier: 'common', wealth: [0.15, 1], type: 'bed', role: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'barracks', 'dormitory', 'cottage'], anchor: 'wall',
  clearance: { front: 0.8 }, materials: ['metal', 'cloth', 'timber', 'bronze', 'emissive'],
  w: 1.24, d: 2.16, h: 1.74, variants: 2,
  build: function (F) {
    const st = F.col('drumSteel'), lt = F.col('drumSteelLight'), porph = F.col('drumPorphyry'), ash = F.col('drumAshCloth');
    /* Curved Horton-sphere dished steel back-shell flush to z = -1.08 + pipe posts */
    F.box(0, 0, -1.02, 1.20, 1.70, 0.12, 0, lt, 'metal');
    for (const sz of [-0.98, 0.98]) {
      F.rod(-0.56, 0, sz, -0.56, 1.72, sz, 0.032, st, 'metal');
      F.rod(0.56, 0, sz, 0.56, 1.72, sz, 0.032, st, 'metal');
    }
    /* Under-bunk riveted steel kit footlocker */
    F.box(-0.14, 0, 0, 0.76, 0.28, 1.64, 0, st, 'metal');
    /* Lower & upper steel-framed garrison bunks with porphyry blankets & rolled bolsters */
    for (const by of [0.34, 1.16]) {
      F.box(0, by, 0, 1.16, 0.08, 2.04, 0, st, 'metal');
      F.pillow(0, by + 0.12, 0.02, 1.06, 0.12, 1.92, 0, ash, 'cloth', { puff: 0.4 });
      F.pillow(0, by + 0.18, 0.28, 1.04, 0.06, 1.24, 0, porph, 'cloth', { puff: 0.35 });
      F.bolster(0, by + 0.21, -0.74, 0.82, 0.085, 0, F.col('drumCrimson'), 'cloth');
    }
    /* Access ladder rungs on +x front corner + porthole bulkhead lamp */
    for (let r = 0; r < 4; r++) F.rod(0.56, 0.48 + r * 0.26, 0.62, 0.56, 0.48 + r * 0.26, 0.98, 0.014, F.col('drumBronze'), 'bronze');
    F.cyl(0, 0.86, -0.95, 0.09, 0.04, Math.PI * 0.5, F.col('lampWarm'), 'glow');
  }
});

/* 4. swa_cauldron_weapon_rack */
FURN({
  key: 'swa_cauldron_weapon_rack',
  name: 'The Cauldron arena steel-girder pike and shield rack',
  culture: 'vinvolk', tier: 'common', wealth: [0.15, 1], type: 'rack', role: 'rack', setting: 'both',
  rooms: ['barracks', 'armoury', 'guard', 'hall', 'court'], anchor: 'wall',
  clearance: { front: 0.7 }, materials: ['metal', 'timber', 'bronze'],
  w: 1.68, d: 0.56, h: 1.88, variants: 2,
  build: function (F) {
    const st = F.col('drumSteel'), lt = F.col('drumSteelLight'), wd = F.col('drumWalnut'), brz = F.col('drumBronze');
    /* Heavy riveted I-beam base & back-frame flush to z = -0.28 */
    F.box(0, 0, -0.02, 1.64, 0.12, 0.48, 0, st, 'metal');
    for (const sx of [-0.74, 0.74]) F.box(sx, 0.12, -0.20, 0.10, 1.72, 0.14, 0, st, 'metal');
    F.box(0, 1.06, -0.14, 1.58, 0.10, 0.22, 0, lt, 'metal');
    F.box(0, 1.74, -0.18, 1.66, 0.10, 0.18, 0, brz, 'bronze');
    /* Five Scyvoi-march pikes, beast-gaffs & notched cleaver-halberds (0% chitin!) */
    for (let i = 0; i < 5; i++) {
      const px = -0.56 + i * 0.28;
      F.rod(px, 0.12, 0.04, px, 1.62, -0.04, 0.018, wd, 'wood');
      F.cone(px, 1.62, -0.04, 0.032, 0.24, 0, lt, 'metal');
      if (i % 2 === 0) F.box(px + 0.04, 1.56, -0.04, 0.08, 0.14, 0.016, 0, lt, 'metal');
    }
    /* Riveted boiler-plate arena shield with Vinvolk fin-drum boss */
    F.ell(0, 0.68, 0.16, 0.30, 0.34, 0.05, 0, lt, 'metal');
    F.ball(0, 0.68, 0.21, 0.06, brz, 'bronze');
  }
});

/* ======================================================================
   TORUS / RINKVOLK (4 Distinct Sunlit Agricultural Forest-Ring Pieces)
   ====================================================================== */

/* 5. swa_torus_grafting_table */
FURN({
  key: 'swa_torus_grafting_table',
  name: 'Forest-Ring white-ceramic and orchard-oak scion grafting table',
  culture: 'rinkvolk', tier: 'common', wealth: [0.15, 1], type: 'workstation', role: 'workbench', job: 'farming', setting: 'both',
  rooms: ['workshop', 'study', 'shop', 'store', 'living', 'yard'], anchor: 'floor',
  clearance: { front: 0.85 }, materials: ['ceramic', 'timber', 'terracotta', 'foliage', 'stone', 'bronze'],
  w: 1.84, d: 0.92, h: 1.32, variants: 2,
  build: function (F) {
    const cer = F.col('ringCeramicWhite'), oak = F.col('ringOrchardOak'), moss = F.col('ringMoss'), ruby = F.col('ringRubyVine');
    /* Sunlit white Ancient ceramic-alloy trestle legs + seasoned orchard-oak grafting top */
    for (const sx of [-0.76, 0.76]) for (const sz of [-0.34, 0.34]) {
      F.lathe(sx, 0, sz, [[0.065, 0], [0.048, 0.14], [0.052, 0.68], [0.07, 0.78]], 0, cer, 'ceramic', { nu: 12 });
    }
    F.box(0, 0.22, 0, 1.62, 0.05, 0.68, 0, cer, 'ceramic');
    F.box(0, 0.78, 0, 1.82, 0.08, 0.90, 0, oak, 'wood');
    F.box(0, 0.86, -0.34, 1.78, 0.22, 0.18, 0, cer, 'ceramic');
    /* Terracotta propagation pots with grafted ruby fruitvine scions */
    for (const px of [-0.56, -0.14, 0.32]) {
      F.lathe(px, 0.86, 0.06, [[0.075, 0], [0.105, 0.14], [0.115, 0.17], [0.085, 0.17]], 0, F.col('ringTerracotta'), 'terracotta', { nu: 12 });
      F.cyl(px, 1.00, 0.06, 0.085, 0.02, 0, F.col('ringSoil'), 'stone');
      F.tube([[px, 1.02, 0.06], [px + 0.04, 1.18, 0.04], [px - 0.03, 1.30, 0.08]], 0.016, moss, 'leafy', { seg: 6 });
      F.ball(px + 0.04, 1.24, 0.06, 0.032, ruby, 'leafy');
    }
    /* Brass grafting wax pot & Rinkvolk ring-vine botanical plaque */
    F.lathe(0.68, 0.86, 0.12, [[0.055, 0], [0.065, 0.08], [0.045, 0.11]], 0, F.col('ringAmberGold'), 'bronze', { nu: 10 });
    const cBg = F.css(oak), cCer = F.css(cer), cMoss = F.css(moss), cRuby = F.css(ruby), cGold = F.css(F.col('ringAmberGold'));
    F.decal(0, 0.90, -0.245, 0.44, 0.16, 0, 'swa_torus_graft_emb_' + F.variant, function (g, W, H) {
      swaFurn_paintRinkvolk(g, W, H, cBg, cCer, cMoss, cRuby, cGold);
    }, 'ceramic');
  }
});

/* 6. swa_torus_cider_press */
FURN({
  key: 'swa_torus_cider_press',
  name: 'Rinkvolk fruitvine basket-crush screw cider press',
  culture: 'rinkvolk', tier: 'common', wealth: [0.15, 1], type: 'workstation', role: 'press', job: 'brewing', setting: 'both',
  rooms: ['workshop', 'kitchen', 'tavern', 'store', 'yard'], anchor: 'floor',
  clearance: { front: 0.9 }, materials: ['ceramic', 'timber', 'bronze', 'metal', 'food'],
  w: 1.32, d: 1.28, h: 1.78, variants: 2,
  build: function (F) {
    const cer = F.col('ringCeramicWhite'), oak = F.col('ringOrchardOak'), oakLt = F.col('ringOakLight'), brz = F.col('ringBronze');
    /* Sunlit white ceramic-composite press bed on oak trestle legs + front must catch-tub */
    for (const sx of [-0.52, 0.52]) for (const sz of [-0.38, 0.24]) {
      F.box(sx, 0, sz, 0.12, 0.46, 0.12, 0, oak, 'wood');
    }
    F.lathe(0, 0.46, -0.05, [[0.56, 0], [0.58, 0.10], [0.50, 0.10], [0.48, 0.04], [0.0, 0.04]], 0, cer, 'ceramic', { nu: 18 });
    F.rod(0, 0.50, 0.48, 0, 0.44, 0.56, 0.025, brz, 'bronze');
    F.lathe(0, 0, 0.44, [[0.15, 0], [0.18, 0.26], [0.16, 0.28], [0.0, 0.24]], 0, oakLt, 'wood', { nu: 14 });
    /* Slatted coopered orchard-oak fruit basket + crushed ruby fruitvine pomace */
    F.lathe(0, 0.52, -0.05, [[0.38, 0], [0.38, 0.56], [0.34, 0.56]], 0, oakLt, 'wood', { nu: 16, flute: { n: 12, amp: 0.05 } });
    F.cyl(0, 0.68, -0.05, 0.39, 0.035, 0, F.col('ringStainless'), 'metal');
    F.cyl(0, 0.94, -0.05, 0.39, 0.035, 0, F.col('ringStainless'), 'metal');
    F.cyl(0, 1.04, -0.05, 0.33, 0.05, 0, F.col('ringRubyVine'), 'food');
    /* White-alloy twin cheek posts, headbeam, bronze screw & oak press bar */
    for (const sx of [-0.52, 0.52]) F.box(sx, 0.46, -0.05, 0.11, 1.18, 0.14, 0, cer, 'ceramic');
    F.box(0, 1.56, -0.05, 1.28, 0.16, 0.22, 0, oak, 'wood');
    F.lathe(0, 1.08, -0.05, [[0.055, 0], [0.05, 0.68], [0.07, 0.70]], 0, brz, 'bronze', { nu: 12 });
    F.rod(-0.46, 1.22, -0.05, 0.46, 1.22, 0.22, 0.024, oakLt, 'wood');
  }
});

/* 7. swa_torus_seed_vault_ark */
FURN({
  key: 'swa_torus_seed_vault_ark',
  name: 'Tenders stainless and white-ceramic Forest-Ring seed vault ark',
  culture: 'rinkvolk', tier: 'common', wealth: [0.2, 1], type: 'storage', role: 'chest', job: 'warehousing', setting: 'indoor',
  rooms: ['store', 'study', 'bedroom', 'cottage', 'hall', 'magazine'], anchor: 'wall',
  clearance: { front: 0.75 }, materials: ['ceramic', 'metal', 'timber', 'glass', 'bronze'],
  w: 1.44, d: 0.74, h: 1.56, variants: 2,
  build: function (F) {
    const cer = F.col('ringCeramicWhite'), ss = F.col('ringStainless'), oak = F.col('ringOrchardOak'), amb = F.col('ringGlassAmber');
    /* Orchard-oak sill cradle + double-jacketed white Ancient ceramic seed vault flush to z = -0.37 */
    F.box(0, 0, -0.01, 1.40, 0.14, 0.70, 0, oak, 'wood');
    F.box(0, 0.14, -0.02, 1.36, 1.26, 0.68, 0, cer, 'ceramic');
    F.hipRoof(0, 1.40, -0.02, 1.42, 0.16, 0.72, 0, ss, 'metal');
    /* Stainless cooling-jacket ribs & twin cam-locked vault doors with amber-glass cultivar ports */
    for (const sx of [-0.66, 0, 0.66]) F.box(sx, 0.16, -0.01, 0.05, 1.22, 0.70, 0, ss, 'metal');
    for (const dx of [-0.33, 0.33]) {
      F.box(dx, 0.86, 0.325, 0.42, 0.36, 0.03, 0, amb, 'glass');
      F.rod(dx + (dx < 0 ? 0.22 : -0.22), 0.34, 0.335, dx + (dx < 0 ? 0.22 : -0.22), 0.76, 0.335, 0.014, F.col('ringBronze'), 'bronze');
    }
    const cBg = F.css(F.col('ringMoss')), cCer = F.css(cer), cMoss = F.css(F.col('ringLeafBright')),
      cRuby = F.css(F.col('ringRubyVine')), cGold = F.css(F.col('ringAmberGold'));
    F.decal(0, 0.28, 0.328, 0.52, 0.34, 0, 'swa_torus_ark_emb_' + F.variant, function (g, W, H) {
      swaFurn_paintRinkvolk(g, W, H, cBg, cCer, cMoss, cRuby, cGold);
    }, 'ceramic');
  }
});

/* 8. swa_torus_ring_shrine_hearth */
FURN({
  key: 'swa_torus_ring_shrine_hearth',
  name: 'Forest-Ring white-ceramic shrine hearth and fruitvine halo',
  culture: 'rinkvolk', tier: 'common', wealth: [0.15, 1], type: 'stove', role: 'hearth', job: 'worship', setting: 'indoor',
  rooms: ['cottage', 'living', 'hall', 'shrine', 'kitchen', 'tavern'], anchor: 'wall',
  clearance: { front: 0.95 }, materials: ['ceramic', 'stone', 'metal', 'bronze', 'foliage', 'emissive'],
  w: 1.58, d: 0.98, h: 1.96, variants: 2,
  build: function (F) {
    const cer = F.col('ringCeramicWhite'), warm = F.col('ringCeramicWarm'), ss = F.col('ringStainless'),
      brz = F.col('ringBronze'), moss = F.col('ringMoss'), ruby = F.col('ringRubyVine');
    /* Reclaimed white ceramic bulkhead chimney-breast & hearth plinth flush to z = -0.49 */
    F.box(0, 0, -0.02, 1.54, 0.20, 0.94, 0, warm, 'stone');
    F.box(0, 0.20, -0.38, 1.44, 1.72, 0.22, 0, cer, 'ceramic');
    F.box(0, 0.20, -0.14, 1.38, 0.86, 0.48, 0, cer, 'ceramic');
    F.box(0, 0.22, 0.06, 0.78, 0.52, 0.14, 0, F.col('ringSteelDark'), 'metal');
    F.ell(0, 0.28, 0.04, 0.28, 0.07, 0.16, 0, F.col('ringEmber'), 'glow');
    F.cone(0, 0.33, 0.04, 0.12, 0.18, 0, F.col('ringFlame'), 'glow');
    /* Spiced-cider mulling kettle on hearth apron */
    F.lathe(0.44, 0.20, 0.24, [[0.09, 0], [0.13, 0.12], [0.09, 0.22], [0.0, 0.24]], 0, brz, 'bronze', { nu: 12 });
    /* Tapered stainless smoke hood + sculpted circular Forest-Ring torus halo & fruitvine garlands */
    F.hipRoof(0, 1.06, -0.18, 1.36, 0.38, 0.52, 0, ss, 'metal');
    F.box(0, 1.44, -0.34, 0.54, 0.50, 0.26, 0, ss, 'metal');
    const haloPts = [];
    for (let i = 0; i <= 20; i++) {
      const a = (i / 20) * F.TAU;
      haloPts.push([Math.cos(a) * 0.30, 1.54 + Math.sin(a) * 0.30, -0.16]);
    }
    F.tube(haloPts, 0.034, cer, 'ceramic', { seg: 8 });
    for (const sx of [-0.24, -0.09, 0.09, 0.24]) {
      F.rod(sx, 1.16, -0.14, sx, 1.36, -0.14, 0.012, moss, 'leafy');
      F.ball(sx, 1.14, -0.14, 0.032, ruby, 'leafy');
    }
    F.lamp(0, 0.42, 0.22, 0.55, 4);
  }
});
