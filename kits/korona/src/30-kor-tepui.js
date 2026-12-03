// prefix: kor
/* ======================================================================
   kits/korona 30-kor-tepui.js ([draw] — KT7 Tepui Quartzite & Liana Rim/Mesa)
   7 complete architectural ASSET buildings:
     1. kor_tepui_house               — Orthoquartzite & braided-liana mesa house
     2. kor_tepui_longhouse           — Multi-bay clan whistle-rim longhouse
     3. kor_reagent_dryer             — Carnivorous pitcher & sundew reagent drying pavilion
     4. kor_silk_span_anchor          — Gorge-rim wild-silk span anchor & capstan hoist house
     5. kor_hum_shrine                — Six-tone Hām resonance sanctuary & whistle court
     6. kor_obsidian_knapping_shelter — Trench-glass pancake-dome obsidian knapping shelter
     7. kor_lacefan_lantern_post      — Lace-fan & bioluminescent pitcher mist way-post
   Strict cultural/geological invariants:
     - 0 tribal iron, copper, bronze, brass, or gold (metalness === 0 on 100% of meshes)
     - 0 alphabet letters; every inscription is 3D 6-tone Hām resonance grooves (korHamBand)
     - Grounded min_y === 0.000, walkable thresholds & open interior envelopes
   ====================================================================== */

/* Helper: Lashed coin-tree & braided-liana pitched roof truss over [x0..x1, z0..z1] (0 metal!) */
function korTepuiRoof(F, x0, x1, z0, z1, yWall, rise, o) {
  o = o || {};
  const cx = (x0 + x1) / 2, cz = (z0 + z1) / 2;
  const over = o.over == null ? 0.55 : o.over;
  const W = (x1 - x0) + over * 2, D = (z1 - z0) + over * 2;
  /* Coin-tree wall-plates lashed at corners with braided liana */
  F.beam(x0 - 0.15, yWall + 0.06, z0 + 0.1, x1 + 0.15, yWall + 0.06, z0 + 0.1, 0.18, 0.18, KOR.coinWood[0], KF.timber);
  F.beam(x0 - 0.15, yWall + 0.06, z1 - 0.1, x1 + 0.15, yWall + 0.06, z1 - 0.1, 0.18, 0.18, KOR.coinWood[0], KF.timber);
  for (const px of [x0 + 0.12, x1 - 0.12]) {
    for (const pz of [z0 + 0.12, z1 - 0.12]) {
      korLianaWrap(F, px, yWall - 0.05, pz, 0.13, 0.16);
    }
  }
  /* Steep rain-shedding reed & pitcher-fibre hip roof */
  F.hipRoof(cx, yWall + 0.12, cz, W, rise, D, 0, o.col == null ? KOR.reedAged[0] : o.col, KF.thatch);
  /* Liana-lashed ridge pole + crossed coin-tree gable horns */
  const alongX = W >= D, rHalf = Math.max(0.4, Math.abs(W - D) * 0.5);
  if (alongX) {
    F.rod(cx - rHalf - 0.35, yWall + 0.12 + rise + 0.06, cz, cx + rHalf + 0.35, yWall + 0.12 + rise + 0.06, cz, 0.09, KOR.coinWood[1], KF.timber);
    for (const s of [-1, 1]) {
      korLianaWrap(F, cx + s * rHalf, yWall + rise + 0.02, cz, 0.11, 0.16);
      F.rod(cx + s * rHalf, yWall + rise - 0.15, cz - 0.32, cx + s * (rHalf + 0.36), yWall + rise + 0.52, cz + 0.24, 0.055, KOR.coinWood[0], KF.timber);
      F.rod(cx + s * rHalf, yWall + rise - 0.15, cz + 0.32, cx + s * (rHalf + 0.36), yWall + rise + 0.52, cz - 0.24, 0.055, KOR.coinWood[0], KF.timber);
    }
  } else {
    F.rod(cx, yWall + 0.12 + rise + 0.06, cz - rHalf - 0.35, cx, yWall + 0.12 + rise + 0.06, cz + rHalf + 0.35, 0.09, KOR.coinWood[1], KF.timber);
  }
  return yWall + 0.12 + rise + 0.55;
}

/* 1. kor_tepui_house — Tepui Quartzite & Liana Mesa House */
ASSET({
  key: 'kor_tepui_house',
  name: 'Tepui Quartzite & Liana Mesa House',
  culture: 'korona',
  role: 'house',
  family: 'housing',
  types: ['dwelling-single'],
  districts: ['tepui', 'KT7'],
  wealth: [0.2, 0.65],
  w: 8.0, d: 7.8, h: 6.1,
  variants: 2,
  variantNames: ['Rim-clan quartzite & liana house', 'Stepped awning mesa weaver house'],
  variantDims: [{ w: 7.4, d: 7.6, h: 5.9 }, { w: 8.0, d: 7.8, h: 6.1 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const hw = v1 ? 3.4 : 3.1, z0 = -3.1, z1 = 2.7, wallH = 2.85;
    const py = korPlinth(F, -hw, hw, z0, z1, 0.36, { pad: 0.42, stepW: 2.0, stepRun: 0.36 });

    /* Coursed pink-buff tepui orthoquartzite walls + black-crusted socle band */
    F.box(0, py, (z0 + z1) / 2, hw * 2 + 0.08, 0.42, (z1 - z0) + 0.08, 0, KOR.blackCrust[1], KF.blackRock);
    korWalls(F, -hw, hw, z0, z1, py, wallH, {
      t: 0.36,
      col: F.pick(KOR.tepui),
      fam: KF.tepui,
      trimCol: KOR.blackCrust[0],
      trimFam: KF.blackRock,
      leafCol: KOR.coinWood[0],
      leafFam: KF.plank,
      openings: [
        { side: 'f', at: 0, w: 1.38, h: 2.22, ham: 'Té sōn, hām ko.' },
        { side: 'l', kind: 'win', at: 0, y0: 1.18, w: 0.88, h: 0.82 },
        { side: 'r', kind: 'win', at: 0, y0: 1.18, w: 0.88, h: 0.82 },
        { side: 'b', kind: 'win', at: 0, y0: 1.32, w: 0.96, h: 0.68 }
      ]
    });

    /* Interior fixtures (leaving central walk path z = 2.7 -> -1.2 completely unobstructed):
       curbed stone hearth on west side, raised quartzite & cane sleeping bench along back-east, woven basket jars */
    F.cyl(-hw + 1.25, py, -0.6, 0.62, 0.18, 0, KOR.blackCrust[0], KF.blackRock);
    korGlowCyl(F, -hw + 1.25, py + 0.18, -0.6, 0.38, 0.08, KOR.tepuiDark[0], KOR.emberWarm, 0.6, KF.wax);
    F.box(hw - 1.15, py, z0 + 1.25, 1.55, 0.42, 1.65, 0, KOR.tepuiPale[0], KF.corbel);
    F.box(hw - 1.15, py + 0.42, z0 + 1.25, 1.48, 0.07, 1.58, 0, KOR.caneMat[0], KF.mat);
    F.cyl(-hw + 1.05, py, z0 + 1.0, 0.32, 0.56, 0, KOR.basket[0], KF.mat);

    /* Front lashed coin-tree & wild-silk rain porch */
    const pz = z1 + (v1 ? 1.15 : 0.85);
    for (const sx of [-1.45, 1.45]) {
      F.box(sx, 0, pz, 0.36, py, 0.36, 0, KOR.blackCrust[0], KF.blackRock);
      F.cyl(sx, py, pz, 0.1, 2.38, 0, KOR.coinWood[0], KF.bark);
      korLianaWrap(F, sx, py + 2.15, pz, 0.11, 0.16);
    }
    F.beam(-1.65, py + 2.42, pz, 1.65, py + 2.42, pz, 0.14, 0.16, KOR.coinWood[1], KF.timber);
    korSilkCanopy(F, -1.6, 1.6, z1 - 0.05, pz + 0.1, py + 2.52, 0.14, KOR.wildSilk[0], KF.silk, { ridgeLift: 0.08 });
    korLantern(F, 1.32, py + 2.36, pz - 0.1, 0.52, { metalFree: true, bio: v1 });

    korTepuiRoof(F, -hw, hw, z0, z1, py + wallH, v1 ? 2.25 : 2.05, { over: 0.55 });
  }
});

/* 2. kor_tepui_longhouse — Tepui Clan Whistle-Rim Longhouse */
ASSET({
  key: 'kor_tepui_longhouse',
  name: 'Tepui Clan Whistle-Rim Longhouse',
  culture: 'korona',
  role: 'house',
  family: 'housing',
  types: ['dwelling-multi', 'civic'],
  districts: ['tepui', 'KT7'],
  wealth: [0.45, 0.9],
  w: 16.6, d: 8.8, h: 7.1,
  variants: 2,
  variantNames: ['Four-bay clan whistle longhouse', 'Five-bay council rim longhouse'],
  variantDims: [{ w: 14.6, d: 8.8, h: 6.9 }, { w: 16.6, d: 8.8, h: 7.1 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const hw = v1 ? 7.6 : 6.6, z0 = -3.6, z1 = 2.8, wallH = 3.15;
    const py = korPlinth(F, -hw, hw, z0, z1, 0.42, { pad: 0.45, steps: false });
    /* Twin front threshold stairs matching the two clan portals */
    for (const dx of [-3.2, 3.2]) {
      F.box(dx, 0, z1 + 0.62, 2.1, py * 0.68, 0.38, 0, KOR.blackCrust[0], KF.blackRock);
      F.box(dx, 0, z1 + 0.98, 2.1, py * 0.34, 0.38, 0, KOR.blackCrust[1], KF.blackRock);
    }

    korWalls(F, -hw, hw, z0, z1, py, wallH, {
      t: 0.38,
      col: KOR.tepui[0],
      fam: KF.tepui,
      trimCol: KOR.blackCrust[0],
      trimFam: KF.blackRock,
      leafCol: KOR.coinWood[1],
      leafFam: KF.plank,
      openings: [
        { side: 'f', at: -3.2, w: 1.48, h: 2.32, ham: 'Sōn ko, pí no ko.' },
        { side: 'f', at: 3.2, w: 1.48, h: 2.32, ham: 'Hām té, lōk sai.' },
        { side: 'f', kind: 'win', at: 0, y0: 1.25, w: 1.35, h: 0.85 },
        { side: 'b', kind: 'win', at: -3.2, y0: 1.3, w: 1.1, h: 0.8 },
        { side: 'b', kind: 'win', at: 3.2, y0: 1.3, w: 1.1, h: 0.8 },
        { side: 'l', kind: 'win', at: 0, y0: 1.3, w: 1.0, h: 0.8 },
        { side: 'r', kind: 'win', at: 0, y0: 1.3, w: 1.0, h: 0.8 }
      ]
    });

    /* Continuous carved 6-tone Hām bedding-recess melody frieze across central facade */
    korHamBand(F, 0, py + 2.35, z1 + 0.04, 4.2, 0.32, 0, 'Sōn ko, pí no ko, pāi-tá té hām.');

    /* Interior lashed coin-tree columns, braided liana tie-beams, twin clan hearths & perimeter benches */
    const colsX = v1 ? [-5.2, -1.8, 1.8, 5.2] : [-4.4, 0, 4.4];
    for (let i = 0; i < colsX.length; i++) {
      const cx = colsX[i];
      for (const cz of [z0 + 1.35, z1 - 1.35]) {
        F.cyl(cx, py, cz, 0.14, wallH, 0, KOR.coinWood[0], KF.bark);
        korLianaWrap(F, cx, py + wallH - 0.28, cz, 0.15, 0.18);
      }
      F.beam(cx, py + wallH - 0.1, z0 + 0.4, cx, py + wallH - 0.1, z1 - 0.4, 0.16, 0.2, KOR.coinWood[1], KF.timber);
    }
    for (const hx of [-1.6, 1.6]) {
      F.cyl(hx, py, -0.4, 0.68, 0.18, 0, KOR.blackCrust[0], KF.blackRock);
      korGlowCyl(F, hx, py + 0.18, -0.4, 0.42, 0.08, KOR.tepuiDark[0], KOR.emberWarm, 0.65, KF.wax);
    }
    F.box(0, py, z0 + 0.9, hw * 1.55, 0.42, 0.85, 0, KOR.tepuiPale[0], KF.corbel);
    F.box(0, py + 0.42, z0 + 0.9, hw * 1.52, 0.06, 0.8, 0, KOR.caneMat[0], KF.mat);

    /* Front colonnade veranda */
    const vz = z1 + 1.35;
    const nP = v1 ? 6 : 5;
    for (let i = 0; i < nP; i++) {
      const px = -hw + 0.5 + (i / (nP - 1)) * (hw * 2 - 1.0);
      F.box(px, 0, vz, 0.38, py, 0.38, 0, KOR.blackCrust[0], KF.blackRock);
      F.cyl(px, py, vz, 0.11, 2.55, 0, KOR.coinWood[0], KF.bark);
      korLianaWrap(F, px, py + 2.3, vz, 0.12, 0.16);
    }
    F.beam(-hw, py + 2.6, vz, hw, py + 2.6, vz, 0.16, 0.18, KOR.coinWood[1], KF.timber);
    F.beam(0, py + 2.95, z1, 0, py + 2.58, vz + 0.25, hw * 2 + 0.4, 0.12, KOR.reedGold[0], KF.thatch);
    korLantern(F, -3.2, py + 2.52, vz - 0.1, 0.52, { metalFree: true, bio: true });
    korLantern(F, 3.2, py + 2.52, vz - 0.1, 0.52, { metalFree: true, bio: true });

    korTepuiRoof(F, -hw, hw, z0, z1, py + wallH, v1 ? 2.85 : 2.65, { over: 0.65 });
    /* Twin ridge smoke-hoods */
    for (const sx of [-2.4, 2.4]) {
      F.box(sx, py + wallH + (v1 ? 2.45 : 2.25), -0.4, 1.15, 0.5, 0.85, 0, KOR.coinWood[1], KF.plank);
      F.pyrRoof(sx, py + wallH + (v1 ? 2.95 : 2.75), -0.4, 1.55, 0.48, 1.25, 0, KOR.reedAged[1], KF.thatch);
    }
  }
});

/* 3. kor_reagent_dryer — Carnivorous Pitcher & Sundew Reagent Drying Pavilion */
ASSET({
  key: 'kor_reagent_dryer',
  name: 'Carnivorous Pitcher & Sundew Reagent Dryer',
  culture: 'korona',
  job: 'alchemy',
  family: 'industrial',
  types: ['industry', 'farm'],
  districts: ['tepui', 'KT7'],
  wealth: [0.3, 0.75],
  w: 10.0, d: 8.2, h: 6.0,
  variants: 2,
  variantNames: ['Three-tier pitcher & sundew drying pavilion', 'Extended enzymatic cake & frost-tank pavilion'],
  variantDims: [{ w: 9.0, d: 8.2, h: 5.8 }, { w: 10.0, d: 8.2, h: 6.0 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const hw = v1 ? 4.3 : 3.8, hd = 3.2, postH = 2.95;
    const py = korPlinth(F, -hw, hw, -hd, hd, 0.32, { pad: 0.35, stepW: 2.2 });

    /* Low wind-curb wall along back with carved Hām botanical tally */
    F.box(0, py, -hd + 0.2, hw * 2 - 0.2, 0.95, 0.34, 0, KOR.tepui[1], KF.tepui);
    korHamBand(F, 0, py + 0.52, -hd + 0.4, 3.6, 0.22, 0, 'Pāi-tá mí, sōn hām.');

    /* Open coin-tree colonnade posts lashed with braided liana */
    const colsX = [-hw + 0.28, 0, hw - 0.28];
    for (let ix = 0; ix < colsX.length; ix++) {
      for (const sz of [-hd + 0.28, hd - 0.28]) {
        if (ix === 1 && sz > 0) continue; // keep front centre entry wide open!
        F.cyl(colsX[ix], py, sz, 0.13, postH, 0, KOR.coinWood[0], KF.bark);
        korLianaWrap(F, colsX[ix], py + postH - 0.24, sz, 0.14, 0.18);
      }
    }
    F.beam(-hw - 0.2, py + postH, -hd + 0.28, hw + 0.2, py + postH, -hd + 0.28, 0.18, 0.2, KOR.coinWood[1], KF.timber);
    F.beam(-hw - 0.2, py + postH, hd - 0.28, hw + 0.2, py + postH, hd - 0.28, 0.18, 0.2, KOR.coinWood[1], KF.timber);

    /* Flanking multi-tier woven cane & wild-silk reagent drying racks (central 2.2 m aisle clear!) */
    for (const sgn of [-1, 1]) {
      const rx = sgn * (hw - 1.35);
      for (const rz of [-1.8, 1.4]) {
        F.cyl(rx - 0.55, py, rz, 0.06, 2.05, 0, KOR.coinWood[0], KF.timber);
        F.cyl(rx + 0.55, py, rz, 0.06, 2.05, 0, KOR.coinWood[0], KF.timber);
      }
      for (const ty of [0.68, 1.28, 1.88]) {
        F.box(rx, py + ty, -0.2, 1.18, 0.06, 3.4, 0, KOR.caneMat[0], KF.mat);
        /* Crimson pitcher hoods & dewy sundew reagent cakes drying on trays */
        for (let k = -1; k <= 1; k++) {
          F.cyl(rx - 0.24, py + ty + 0.06, -0.2 + k * 0.95, 0.18, 0.09, 0, KOR.pitcherCrim[0], KF.orchil);
          F.cyl(rx + 0.24, py + ty + 0.06, -0.2 + k * 0.95, 0.17, 0.08, 0, KOR.pitcherDew[0], KF.lichen);
        }
      }
    }

    /* Overhead catenary wild-silk lines suspending whole harvested pitcher pods */
    for (const lz of [-1.2, 0.8]) {
      const pts = korCatenary(F, [-hw + 0.35, py + postH - 0.18, lz], [hw - 0.35, py + postH - 0.18, lz], 0.22, 0.022, KOR.wildSilk[0], KF.cable, 8);
      for (let k = 2; k <= 6; k += 2) {
        const p = pts[k];
        F.rod(p[0], p[1], p[2], p[0], p[1] - 0.24, p[2], 0.012, KOR.liana[0], KF.rope);
        F.cone(p[0], p[1] - 0.58, p[2], 0.12, 0.36, 0, k === 4 ? KOR.laceWhite[0] : KOR.pitcherCrim[0], KF.orchil);
      }
    }

    /* Quartzite mortar basin at back of central aisle */
    F.cyl(0, py, -hd + 1.15, 0.48, 0.54, 0, KOR.blackCrust[0], KF.blackRock);
    F.cyl(0, py + 0.54, -hd + 1.15, 0.34, 0.06, 0, KOR.pitcherCrim[1], KF.orchil);

    korTepuiRoof(F, -hw, hw, -hd, hd, py + postH, v1 ? 2.1 : 1.9, { over: 0.65 });
  }
});

/* 4. kor_silk_span_anchor — Gorge-Rim Wild-Silk Span Anchor & Hoist House (89x-host-silkhead.js) */
ASSET({
  key: 'kor_silk_span_anchor',
  name: 'Gorge-Rim Wild-Silk Span Anchor & Hoist',
  culture: 'korona',
  job: 'warehousing',
  family: 'infrastructure',
  types: ['infrastructure', 'industry'],
  districts: ['tepui', 'KT7'],
  wealth: [0.4, 0.9],
  w: 10.2, d: 11.2, h: 7.2,
  variants: 2,
  variantNames: ['Twin-bollard wild-silk span anchor & jib hoist', 'Heavy gorge-head counterweight anchor & shelter'],
  variantDims: [{ w: 10.2, d: 11.2, h: 6.8 }, { w: 10.2, d: 11.2, h: 7.2 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    /* Broad black-crusted orthoquartzite anchor apron grounded at y = 0 */
    const py = korPlinth(F, -4.6, 4.6, -4.8, 4.4, 0.44, { pad: 0.4, stepW: 2.6 });

    /* Rear enclosed stone & liana crew shelter / cable-greasing hut (walkable doorway facing +z) */
    korWalls(F, -4.2, 1.2, -4.5, -0.8, py, 2.75, {
      t: 0.36,
      col: KOR.tepui[0],
      fam: KF.tepui,
      trimCol: KOR.blackCrust[0],
      trimFam: KF.blackRock,
      leafCol: KOR.coinWood[0],
      leafFam: KF.plank,
      openings: [
        { side: 'f', at: 0, w: 1.35, h: 2.18, ham: 'Kōr sōn, lōk hām.' },
        { side: 'l', kind: 'win', at: 0, y0: 1.2, w: 0.85, h: 0.75 }
      ]
    });
    korTepuiRoof(F, -4.2, 1.2, -4.5, -0.8, py + 2.75, 1.55, { over: 0.45 });
    /* Coiled spare wild-silk hawsers inside & beside shelter */
    F.cyl(-3.1, py, -3.4, 0.46, 0.42, 0, KOR.wildSilk[0], KF.cable);
    F.cyl(2.8, py, -3.2, 0.52, 0.48, 0, KOR.wildSilk[1], KF.cable);

    /* Twin massive notched orthoquartzite tension-bollard piers anchoring the gorge basket-span cables */
    for (const sx of [-2.4, 2.4]) {
      F.frustum(sx, py, 0.8, 0.95, 0.72, 2.35, 0, KOR.blackCrust[0], KF.blackRock, 4);
      F.box(sx, py + 2.35, 0.8, 1.58, 0.28, 1.58, 0, KOR.tepui[1], KF.tepui);
      korHamBand(F, sx, py + 1.25, 1.62, 1.22, 0.24, 0, 'Pí sōn, té ko.');
      /* Multiple wraps of Golden-Cable wild silk around bollard waist */
      for (let w = 0; w < 4; w++) {
        F.cyl(sx, py + 0.65 + w * 0.11, 0.8, 0.96, 0.08, 0, KOR.wildSilk[0], KF.cable);
      }
      /* Rear stone deadman counterweights + taut wild-silk anchor stays */
      F.box(sx, py, -2.1, 1.15, 1.05, 1.15, 0, KOR.blackCrust[1], KF.blackRock);
      korCatenary(F, [sx, py + 0.92, -1.8], [sx, py + 1.05, 0.8], 0.04, 0.055, KOR.wildSilk[0], KF.cable, 6);
    }

    /* Lashed coin-tree A-frame hoist gantry & cantilevered jib (inspired by 89x-host-silkhead.js lines 108-120!) */
    const yCross = py + 5.05, yTip = py + (v1 ? 6.55 : 6.15), zTip = 4.55;
    for (const sx of [-1.45, 1.45]) {
      F.beam(sx, py + 0.14, 0.2, sx * 0.82, yCross, 2.55, 0.26, 0.26, KOR.coinWood[0], KF.timber);
      F.beam(sx, py + 0.14, 3.35, sx * 0.82, yCross, 2.55, 0.24, 0.24, KOR.coinWood[1], KF.timber);
      korLianaWrap(F, sx * 0.82, yCross - 0.15, 2.55, 0.22, 0.22);
    }
    F.beam(-1.6, yCross, 2.55, 1.6, yCross, 2.55, 0.28, 0.28, KOR.coinWood[0], KF.timber);
    /* Horizontal wooden windlass drum + hand-spokes (0 metal!) */
    F.rod(-1.55, py + 1.25, 1.95, 1.55, py + 1.25, 1.95, 0.28, KOR.coinWood[1], KF.timber);
    F.rod(-0.95, py + 1.25, 1.95, 0.95, py + 1.25, 1.95, 0.34, KOR.wildSilk[0], KF.cable);
    for (const sx of [-1.25, 1.25]) {
      F.rod(sx, py + 0.45, 1.55, sx, py + 2.05, 2.35, 0.055, KOR.coinWood[0], KF.wood);
      F.rod(sx, py + 0.45, 2.35, sx, py + 2.05, 1.55, 0.055, KOR.coinWood[0], KF.wood);
    }
    /* Cantilevered twin jib spars + woven wild-silk cargo basket suspended over the landing pad */
    for (const sx of [-0.32, 0.32]) {
      F.beam(sx * 2.2, yCross - 0.1, 2.45, sx, yTip, zTip, 0.2, 0.2, KOR.coinWood[0], KF.timber);
    }
    korCatenary(F, [0, py + 1.48, 1.95], [0, yTip - 0.08, zTip], 0.05, 0.045, KOR.wildSilk[0], KF.cable, 6);
    F.rod(0, yTip - 0.08, zTip, 0, py + 2.15, zTip, 0.04, KOR.wildSilk[0], KF.cable);
    /* Woven silk & cane hoist basket holding trench obsidian & reagent jars */
    F.box(0, py + 0.95, zTip - 0.05, 1.32, 0.95, 1.18, 0, KOR.basket[0], KF.mat);
    for (const bx of [-0.6, 0.6]) {
      for (const bz of [-0.52, 0.52]) {
        F.rod(bx, py + 1.88, zTip - 0.05 + bz, 0, yTip - 0.95, zTip, 0.025, KOR.wildSilk[0], KF.rope);
      }
    }
    korLantern(F, 0.45, yTip - 0.12, zTip - 0.35, 0.62, { metalFree: true, bio: true });
  }
});

/* 5. kor_hum_shrine — Six-Tone Hām Resonance Sanctuary & Whistle Court */
ASSET({
  key: 'kor_hum_shrine',
  name: 'Six-Tone Hām Resonance Sanctuary',
  culture: 'korona',
  job: 'worship',
  family: 'religious',
  types: ['religious', 'civic'],
  districts: ['tepui', 'KT7'],
  wealth: [0.4, 1.0],
  w: 10.6, d: 11.0, h: 5.8,
  variants: 2,
  variantNames: ['Six-stele Hām resonance court', 'Crowned obsidian-cap acoustic sanctuary'],
  variantDims: [{ w: 10.0, d: 10.4, h: 5.4 }, { w: 10.6, d: 11.0, h: 5.8 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const R = v1 ? 5.2 : 4.9;
    /* Two-step octagonal black-quartzite acoustic pavement grounded at y = 0 */
    F.frustum(0, 0, 0, R, R - 0.18, 0.24, 0, KOR.blackCrust[0], KF.blackRock, 8);
    F.frustum(0, 0.24, 0, R - 0.65, R - 0.78, 0.22, 0, KOR.tepui[0], KF.tepui, 8);
    const py = 0.46;
    /* Front approach step at +z */
    F.box(0, 0, R + 0.18, 2.4, 0.22, 0.42, 0, KOR.blackCrust[1], KF.blackRock);

    /* Central carved water-filled acoustic resonance basin */
    F.cyl(0, py, 0, 1.08, 0.48, 0, KOR.blackCrust[0], KF.blackRock);
    F.cyl(0, py + 0.48, 0, 0.88, 0.06, 0, KOR.obsidian[0], KF.obsidian);
    if (v1) {
      F.lathe(0, py + 0.52, 0, [[0.24, 0], [0.16, 0.45], [0.34, 0.85], [0.08, 1.25]], 0, KOR.obsidian[1], KF.obsidian, { nu: 14 });
    }

    /* Six tuned fluted steles arranged around an open front (+z) horseshoe arc —
       one stele per canonical Hām tone: HL (˥), HR (˧˥), HF (˥˧), LL (˩), LR (˩˧), LF (˧˩)! */
    const sixPhrases = [
      'Hām sōn.',   // HL high level
      'Té pí.',     // HR high rising
      'Sâi kô.',    // HF high falling
      'Lo ko.',     // LL low level
      'Kǒ mǐ.',     // LR low rising
      'Pàì nò.'     // LF low falling
    ];
    for (let i = 0; i < 6; i++) {
      const a = Math.PI * (0.72 + (i / 5) * 1.56); // leaves +z (a = PI/2) open as entrance!
      const sr = R - 1.45;
      const sx = Math.cos(a) * sr, sz = Math.sin(a) * sr;
      const sh = 3.25 + (i === 2 || i === 3 ? (v1 ? 1.45 : 1.05) : (i === 1 || i === 4 ? 0.55 : 0));
      const ry = Math.atan2(sx, sz) + Math.PI; // inward-facing toward centre (0,0)
      /* Stele socle + tapered quartzite monolith + wind-flute resonance slot + obsidian acoustic cap */
      F.box(sx, py, sz, 0.92, 0.36, 0.68, ry, KOR.blackCrust[0], KF.blackRock);
      F.box(sx, py + 0.36, sz, 0.74, sh, 0.44, ry, i % 2 ? KOR.tepui[0] : KOR.tepui[1], KF.tepui);
      /* Vertical acoustic whistle-slot near stele crown */
      F.box(sx, py + 0.36 + sh - 0.72, sz, 0.14, 0.48, 0.48, ry, KOR.obsidian[0], KF.obsidian);
      F.box(sx, py + 0.36 + sh, sz, 0.88, 0.18, 0.58, ry, KOR.obsidian[0], KF.obsidian);
      /* 3D 6-tone Hām resonance groove tablet on inward face */
      const inX = sx - Math.cos(a) * 0.24, inZ = sz - Math.sin(a) * 0.24;
      korHamBand(F, inX, py + 1.25, inZ, 0.64, 0.42, ry, sixPhrases[i]);
    }

    /* Catenary wild-silk acoustic cord linking the stele crowns with hung obsidian chime-blades */
    for (let i = 0; i < 5; i++) {
      const a0 = Math.PI * (0.72 + (i / 5) * 1.56), a1 = Math.PI * (0.72 + ((i + 1) / 5) * 1.56);
      const sr = R - 1.45;
      const h0 = py + 3.55 + (i === 2 || i === 3 ? (v1 ? 1.45 : 1.05) : (i === 1 || i === 4 ? 0.55 : 0));
      const h1 = py + 3.55 + (i + 1 === 2 || i + 1 === 3 ? (v1 ? 1.45 : 1.05) : (i + 1 === 1 || i + 1 === 4 ? 0.55 : 0));
      const pts = korCatenary(F, [Math.cos(a0) * sr, h0, Math.sin(a0) * sr], [Math.cos(a1) * sr, h1, Math.sin(a1) * sr], 0.22, 0.024, KOR.wildSilk[0], KF.cable, 6);
      const mid = pts[3];
      F.box(mid[0], mid[1] - 0.32, mid[2], 0.08, 0.32, 0.03, i * 0.5, KOR.obsidian[0], KF.obsidian);
    }
  }
});

/* 6. kor_obsidian_knapping_shelter — Trench-Glass Obsidian Knapping Shelter */
ASSET({
  key: 'kor_obsidian_knapping_shelter',
  name: 'Trench-Glass Obsidian Knapping Shelter',
  culture: 'korona',
  job: 'knapping',
  family: 'industrial',
  types: ['industry', 'shop'],
  districts: ['tepui', 'KT7'],
  wealth: [0.25, 0.7],
  w: 8.0, d: 7.2, h: 3.7,
  variants: 2,
  variantNames: ['Single-bay obsidian knapping lean-to', 'Twin-bench blade & mirror knapping shelter'],
  variantDims: [{ w: 7.2, d: 7.2, h: 3.7 }, { w: 8.0, d: 7.2, h: 3.7 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const hw = v1 ? 3.5 : 3.1, hd = 2.8;
    const py = korPlinth(F, -hw, hw, -hd, hd, 0.28, { pad: 0.35, stepW: 2.2 });

    /* Rear & half-height side orthoquartzite wind-walls (front +z wide open for bright daylight flaking!) */
    F.box(0, py, -hd + 0.2, hw * 2, 2.85, 0.36, 0, KOR.tepui[0], KF.tepui);
    korHamBand(F, 0, py + 2.1, -hd + 0.4, 3.2, 0.24, 0, 'Sâi té, pāi ko.');
    for (const sgn of [-1, 1]) {
      F.box(sgn * (hw - 0.18), py, 0, 0.36, 1.35, hd * 2 - 0.75, 0, KOR.tepui[1], KF.tepui);
      F.cyl(sgn * (hw - 0.22), py + 1.35, hd - 0.28, 0.12, 1.05, 0, KOR.coinWood[0], KF.bark);
      korLianaWrap(F, sgn * (hw - 0.22), py + 2.2, hd - 0.28, 0.13, 0.15);
    }

    /* Mono-pitch lashed coin-tree & reed-thatch lean-to roof sloping high-back -> front (or high-front daylight awning) */
    F.beam(-hw - 0.3, py + 2.95, -hd - 0.15, hw + 0.3, py + 2.95, -hd - 0.15, 0.18, 0.2, KOR.coinWood[1], KF.timber);
    F.beam(-hw - 0.3, py + 2.42, hd + 0.1, hw + 0.3, py + 2.42, hd + 0.1, 0.18, 0.2, KOR.coinWood[1], KF.timber);
    const nR = 5;
    for (let i = 0; i < nR; i++) {
      const rx = -hw - 0.15 + (i / (nR - 1)) * (hw * 2 + 0.3);
      F.beam(rx, py + 3.05, -hd - 0.35, rx, py + 2.48, hd + 0.45, 0.11, 0.13, KOR.coinWood[0], KF.timber);
    }
    F.beam(0, py + 3.16, -hd - 0.4, 0, py + 2.58, hd + 0.5, hw * 2 + 0.8, 0.18, KOR.reedGold[0], KF.thatch);

    /* Raw vitreous pancake-dome obsidian core boulders, pumice abrading slab, antler/bone flakers & blade racks */
    F.frustum(-hw + 1.15, py, -1.1, 0.62, 0.44, 0.78, 0.35, KOR.obsidian[0], KF.obsidian, 6);
    F.frustum(-hw + 1.95, py, -1.45, 0.44, 0.3, 0.55, 0.8, KOR.obsidian[1], KF.obsidian, 5);
    /* Pumice grinding block & bone hammerstones */
    F.box(0, py, -1.45, 1.35, 0.58, 0.72, 0, KOR.pumice[0], KF.corbel);
    F.rod(-0.28, py + 0.62, -1.42, 0.12, py + 0.62, -1.35, 0.04, KOR.laceWhite[0], KF.bone);
    /* Knapper's sitting block + hide lap-pad */
    F.box(0, py, -0.35, 0.72, 0.42, 0.48, 0, KOR.coinWood[0], KF.wood);
    F.box(0, py + 0.42, -0.35, 0.66, 0.05, 0.44, 0, KOR.tepuiPale[0], KF.hide);

    /* Slatted wooden blade & polished obsidian mirror display rack on east side */
    F.box(hw - 1.25, py, -0.8, 1.25, 0.72, 0.68, 0, KOR.coinWood[1], KF.plank);
    for (let b = 0; b < 5; b++) {
      F.box(hw - 1.7 + b * 0.22, py + 0.72, -0.8, 0.07, 0.38, 0.18, 0.15, KOR.obsidian[0], KF.obsidian);
    }
    if (v1) {
      /* Polished circular tepui obsidian signaling mirror in lashed wooden cradle */
      F.cyl(hw - 1.15, py + 0.72, 0.45, 0.34, 0.08, Math.PI / 2, KOR.obsidian[2], KF.obsidian);
      F.box(hw - 1.15, py, 0.45, 0.78, 0.72, 0.42, 0, KOR.coinWood[0], KF.wood);
    }
  }
});

/* 7. kor_lacefan_lantern_post — Lace-Fan & Bioluminescent Pitcher Way-Post */
ASSET({
  key: 'kor_lacefan_lantern_post',
  name: 'Lace-Fan & Pitcher Mist Way-Post',
  culture: 'korona',
  role: 'beacon',
  family: 'infrastructure',
  types: ['infrastructure', 'religious'],
  districts: ['tepui', 'KT7'],
  wealth: [0.2, 0.8],
  w: 3.5, d: 2.7, h: 6.2,
  variants: 2,
  variantNames: ['Twin-arm lace-fan & pitcher mist post', 'Tall rim-edge whistle cairn & triple lantern post'],
  variantDims: [{ w: 3.1, d: 2.7, h: 5.6 }, { w: 3.5, d: 2.7, h: 6.2 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const mastH = v1 ? 5.65 : 5.05;
    /* Stepped orthoquartzite & black-crust cairn base grounded at y = 0 */
    F.frustum(0, 0, 0, 1.25, 1.05, 0.42, 0, KOR.blackCrust[0], KF.blackRock, 4);
    F.frustum(0, 0.42, 0, 0.92, 0.74, 0.56, 0, KOR.tepui[0], KF.tepui, 4);
    /* 4-face Hām directional distance/hazard contour grooves (0 letters!) */
    for (let i = 0; i < 4; i++) {
      const a = i * Math.PI / 2;
      korHamBand(F, Math.sin(a) * 0.84, 0.52, Math.cos(a) * 0.84, 0.92, 0.22, a, 'Pí ko, té hām.');
    }

    /* Central coin-tree mast lashed with braided liana collars */
    F.cyl(0, 0.98, 0, 0.14, mastH - 0.98, 0, KOR.coinWood[0], KF.bark);
    korLianaWrap(F, 0, 1.15, 0, 0.15, 0.22);
    korLianaWrap(F, 0, mastH - 1.15, 0, 0.14, 0.22);

    /* Spreading lace-fan rain-hood ribs + cross-arm Yard */
    const armY = mastH - 0.95, span = v1 ? 1.38 : 1.18;
    F.beam(-span, armY, 0, span, armY, 0, 0.11, 0.13, KOR.coinWood[1], KF.timber);
    for (const sgn of [-1, 1]) {
      F.beam(0, armY - 0.55, 0, sgn * (span * 0.72), armY - 0.04, 0, 0.08, 0.08, KOR.coinWood[0], KF.timber);
      /* Translucent rainbow lace-fan leaf canopy shielding each bioluminescent pitcher lantern */
      F.cone(sgn * (span - 0.12), armY + 0.06, 0, 0.42, 0.22, 0, KOR.laceWhite[0], KF.mat);
      korLantern(F, sgn * (span - 0.12), armY, 0, 0.62, { metalFree: true, bio: true, r: 0.17, h: 0.46 });
    }
    if (v1) {
      F.beam(0, armY + 0.35, -0.15, 0, armY + 0.35, 1.12, 0.1, 0.11, KOR.coinWood[1], KF.timber);
      korLantern(F, 0, armY + 0.35, 1.02, 0.54, { metalFree: true, bio: true });
    }
    /* Crown obsidian wind-vane / resonance finial */
    F.cone(0, mastH, 0, 0.2, 0.44, 0, KOR.obsidian[0], KF.obsidian);
  }
});
