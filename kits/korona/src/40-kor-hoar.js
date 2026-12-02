// prefix: kor
/* ======================================================================
   kits/korona 40-kor-hoar.js ([draw] — K7 Hoar-Table High-Altitude Cold-Turf +3,825 m)
   4 complete architectural ASSET buildings:
     8.  kor_hoar_lodge       — Sunken-berm orthoquartzite & cold-turf mountaineer lodge
     9.  kor_hoar_storehouse  — Double-walled frostoat, cloudberry & silk-pack cold larder
     10. kor_orchil_shed      — Orchil & circle-lichen purple dye fermenting shed
     11. kor_peat_smokehouse  — Black-peat smokehouse & curing kiln
   Strict geological/cultural invariants:
     - 0 fumarolic sulfur on upland tables (biomes/korona/PLAN.md §1)
     - Thick battered stone berm outer skirts + stone-weighted sphagnum/sod cold-turf roofs
     - Grounded min_y === 0.000, walkable wind-baffled thresholds & hollow interiors
   ====================================================================== */

/* Helper: Stepped dry-laid Hoar-Table frost-stone outer berm along sides & back (grounded at y = 0, leaves front doorway clear!) */
function korHoarBerm(F, x0, x1, z0, z1, y0, hBerm) {
  const cx = (x0 + x1) / 2, cz = (z0 + z1 - 0.2) / 2, spanZ = (z1 - 0.2) - z0;
  const hLow = y0 + hBerm * 0.55, hHigh = y0 + hBerm;
  /* Back stepped berm */
  F.box(cx, 0, z0 - 0.22, (x1 - x0) + 0.72, hLow, 0.44, 0, KOR.hoarStone[1], KF.corbel);
  F.box(cx, hLow, z0 - 0.13, (x1 - x0) + 0.44, hHigh - hLow, 0.26, 0, KOR.hoarStone[0], KF.corbel);
  /* Left & right stepped berms */
  for (const sgn of [-1, 1]) {
    const bx = sgn < 0 ? x0 : x1;
    F.box(bx + sgn * 0.22, 0, cz, 0.44, hLow, spanZ, 0, KOR.hoarStone[1], KF.corbel);
    F.box(bx + sgn * 0.13, hLow, cz, 0.26, hHigh - hLow, spanZ - 0.2, 0, KOR.hoarStone[0], KF.corbel);
  }
}

/* 8. kor_hoar_lodge — Hoar-Table Cold-Turf & Quartzite Mountaineer Lodge */
ASSET({
  key: 'kor_hoar_lodge',
  name: 'Hoar-Table Cold-Turf Lodge (+3,825 m)',
  culture: 'korona',
  role: 'house',
  family: 'housing',
  types: ['dwelling-multi', 'inn'],
  districts: ['hoar-table', 'K7'],
  wealth: [0.3, 0.75],
  w: 10.1, d: 10.2, h: 5.7,
  variants: 2,
  variantNames: ['Mountaineer turf-roofed hearth lodge', 'Guided Silk-Trail way-lodge with wind vestibule'],
  variantDims: [{ w: 9.5, d: 9.9, h: 5.5 }, { w: 10.1, d: 10.2, h: 5.7 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const hw = v1 ? 4.4 : 4.1, z0 = -4.3, z1 = 2.6, wallH = 2.55;
    const py = korPlinth(F, -hw, hw, z0, z1, 0.3, {
      pad: 0.55, col: KOR.hoarStone[0], fam: KF.corbel, topCol: KOR.frostSlate[0], stepW: 2.2, steps: false
    });

    /* Main thick frost-stone walls + wind-berm */
    korWalls(F, -hw, hw, z0, z1, py, wallH, {
      t: 0.48,
      col: KOR.hoarStone[0],
      fam: KF.corbel,
      trimCol: KOR.frostSlate[1],
      trimFam: KF.blackRock,
      leafCol: KOR.coinWood[1],
      leafFam: KF.plank,
      openings: [
        { side: 'f', at: 0, w: 1.4, h: 2.15 },
        { side: 'l', kind: 'win', at: -0.4, y0: 1.28, w: 0.68, h: 0.58 },
        { side: 'r', kind: 'win', at: -0.4, y0: 1.28, w: 0.68, h: 0.58 }
      ]
    });
    korHoarBerm(F, -hw, hw, z0, z1, py, 1.35);

    /* Projecting wind-baffled stone & turf entry vestibule on +z (unobstructed straight walk-in) */
    const vz1 = z1 + (v1 ? 2.1 : 1.75);
    F.box(0, 0, (z1 + vz1) / 2, 3.2, py, vz1 - z1 + 0.3, 0, KOR.hoarStone[1], KF.corbel);
    F.box(0, 0, vz1 + 0.32, 2.1, py * 0.55, 0.38, 0, KOR.frostSlate[0], KF.blackRock);
    korWalls(F, -1.45, 1.45, z1 - 0.1, vz1, py, 2.28, {
      t: 0.38,
      sides: 'flr',
      col: KOR.hoarStone[1],
      fam: KF.corbel,
      trimCol: KOR.frostSlate[0],
      trimFam: KF.blackRock,
      openings: [{ side: 'f', at: 0, w: 1.32, h: 2.08, ham: 'Kōr lōk, hām té.' }]
    });
    korTurfRoof(F, 0, py + 2.28, (z1 + vz1) / 2, 3.1, 0.92, vz1 - z1 + 0.3);

    /* Interior sunken peat-burning stone hearth (east of centre walk line) + raised fleece/fur sleeping benches */
    F.box(1.45, py, -0.85, 1.45, 0.28, 1.45, 0, KOR.frostSlate[0], KF.blackRock);
    korGlowBox(F, 1.45, py + 0.28, -0.85, 0.88, 0.12, 0.88, 0, KOR.peat[0], KOR.emberWarm, 0.68, KF.wax);
    for (const sx of [-hw + 1.15, hw - 1.15]) {
      F.box(sx, py, z0 + 1.45, 1.4, 0.45, 1.9, 0, KOR.coinWood[0], KF.plank);
      F.box(sx, py + 0.45, z0 + 1.45, 1.32, 0.09, 1.82, 0, KOR.tepuiPale[0], KF.hide);
    }

    /* Heavy insulated sphagnum & cold-turf main roof + stone smoke-hole chimney collar */
    korTurfRoof(F, 0, py + wallH, (z0 + z1) / 2, hw * 2 + 0.2, v1 ? 2.35 : 2.15, (z1 - z0) + 0.2);
    const rTop = py + wallH + (v1 ? 2.1 : 1.9);
    F.box(1.45, rTop - 0.45, -0.85, 0.92, 0.82, 0.92, 0, KOR.frostSlate[0], KF.blackRock);
    F.box(1.45, rTop + 0.48, -0.85, 1.12, 0.12, 1.12, 0, KOR.hoarStone[0], KF.corbel);
  }
});

/* 9. kor_hoar_storehouse — Hoar-Table Frostoat & Silk-Pack Cold Larder */
ASSET({
  key: 'kor_hoar_storehouse',
  name: 'Hoar-Table Frostoat & Pack Larder',
  culture: 'korona',
  job: 'warehousing',
  family: 'industrial',
  types: ['farm', 'infrastructure'],
  districts: ['hoar-table', 'K7'],
  wealth: [0.25, 0.7],
  w: 7.6, d: 7.9, h: 5.5,
  variants: 2,
  variantNames: ['Raised-slate frostoat & cloudberry storehouse', 'Guided Silk-Trail bonded cold-pack storehouse'],
  variantDims: [{ w: 7.0, d: 7.9, h: 5.3 }, { w: 7.6, d: 7.9, h: 5.5 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const hw = v1 ? 3.3 : 3.0, z0 = -3.3, z1 = 2.8, wallH = 2.55;
    /* Damp-proof raised flagstone plinth with overhanging rodent-baffle slate ledge */
    F.box(0, 0, (z0 + z1) / 2, hw * 2 + 0.5, 0.44, (z1 - z0) + 0.5, 0, KOR.hoarStone[1], KF.corbel);
    F.box(0, 0.44, (z0 + z1) / 2, hw * 2 + 0.82, 0.12, (z1 - z0) + 0.82, 0, KOR.frostSlate[0], KF.blackRock);
    const py = 0.56;
    /* Front threshold steps */
    F.box(0, 0, z1 + 0.62, 2.0, 0.38, 0.38, 0, KOR.frostSlate[0], KF.blackRock);
    F.box(0, 0, z1 + 0.98, 2.0, 0.19, 0.38, 0, KOR.frostSlate[1], KF.blackRock);

    korWalls(F, -hw, hw, z0, z1, py, wallH, {
      t: 0.44,
      col: KOR.hoarStone[0],
      fam: KF.corbel,
      trimCol: KOR.frostSlate[0],
      trimFam: KF.blackRock,
      leafCol: KOR.coinWood[1],
      leafFam: KF.plank,
      openings: [
        { side: 'f', at: 0, w: 1.36, h: 2.16, ham: 'Sōn té, mí ko.' },
        /* High narrow frost-vent slits */
        { side: 'l', kind: 'win', at: -1.1, y0: 1.75, w: 0.52, h: 0.36 },
        { side: 'l', kind: 'win', at: 1.1, y0: 1.75, w: 0.52, h: 0.36 },
        { side: 'r', kind: 'win', at: -1.1, y0: 1.75, w: 0.52, h: 0.36 },
        { side: 'r', kind: 'win', at: 1.1, y0: 1.75, w: 0.52, h: 0.36 }
      ]
    });

    /* Interior frostoat stone grain bins (west) & corded Spider-Lake silk transit bales (east) */
    for (let i = 0; i < 2; i++) {
      F.box(-hw + 1.05, py, -1.5 + i * 1.65, 1.15, 0.88, 1.35, 0, KOR.frostSlate[0], KF.flag);
      F.box(-hw + 1.05, py + 0.88, -1.5 + i * 1.65, 1.02, 0.1, 1.22, 0, KOR.reedGold[0], KF.mat);
    }
    for (let i = 0; i < (v1 ? 3 : 2); i++) {
      F.box(hw - 1.05, py + i * 0.48, -1.2, 1.08, 0.46, 1.55, 0, KOR.wildSilk[0], KF.cable);
      F.box(hw - 1.05, py + i * 0.48 + 0.18, -1.2, 1.12, 0.08, 1.59, 0, KOR.liana[0], KF.rope);
    }

    korTurfRoof(F, 0, py + wallH, (z0 + z1) / 2, hw * 2 + 0.2, v1 ? 2.15 : 1.95, (z1 - z0) + 0.2);
  }
});

/* 10. kor_orchil_shed — Hoar-Table Orchil & Circle-Lichen Dye Works */
ASSET({
  key: 'kor_orchil_shed',
  name: 'Hoar-Table Orchil Lichen Dye Shed',
  culture: 'korona',
  job: 'dyeing',
  family: 'industrial',
  types: ['industry', 'shop'],
  districts: ['hoar-table', 'K7'],
  wealth: [0.25, 0.7],
  w: 10.1, d: 8.6, h: 4.9,
  variants: 2,
  variantNames: ['Two-vat orchil fermenting shed & drying yard', 'Three-vat Painted-Trade orchil & circlelichen works'],
  variantDims: [{ w: 10.1, d: 8.6, h: 4.9 }, { w: 10.1, d: 8.6, h: 4.9 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const py = korPlinth(F, -4.6, 4.6, -3.6, 3.4, 0.3, {
      pad: 0.35, col: KOR.hoarStone[0], fam: KF.corbel, topCol: KOR.frostSlate[0], stepW: 2.4
    });

    /* West enclosed turf-roofed lichen-curing & dye-cake pressing shed */
    korWalls(F, -4.4, 0.4, -3.4, 2.4, py, 2.5, {
      t: 0.4,
      col: KOR.hoarStone[0],
      fam: KF.corbel,
      trimCol: KOR.frostSlate[0],
      trimFam: KF.blackRock,
      leafCol: KOR.coinWood[0],
      leafFam: KF.plank,
      openings: [
        { side: 'f', at: 0, w: 1.32, h: 2.12, ham: 'Pāi hām, ko té.' },
        { side: 'r', at: 0, w: 1.25, h: 2.08, leaf: false },
        { side: 'l', kind: 'win', at: 0, y0: 1.25, w: 0.78, h: 0.62 }
      ]
    });
    korTurfRoof(F, -2.0, py + 2.5, -0.5, 5.0, 1.85, 6.0);

    /* Interior wooden screw-lever dye press & stacked purple orchil bricks */
    F.box(-3.2, py, -1.8, 1.2, 0.78, 1.1, 0, KOR.coinWood[1], KF.timber);
    F.box(-3.2, py + 0.78, -1.8, 0.85, 0.26, 0.85, 0, KOR.orchil[0], KF.orchil);

    /* East sheltered lee-yard: carved quartzite steeping vats filled with rich purple-crimson orchil liquor */
    F.box(2.5, py, -3.3, 4.0, 1.45, 0.34, 0, KOR.hoarStone[1], KF.corbel);
    const nVat = v1 ? 3 : 2;
    for (let i = 0; i < nVat; i++) {
      const vz = -2.1 + i * (v1 ? 1.55 : 2.1);
      F.cyl(2.6, py, vz, 0.66, 0.78, 0, KOR.frostSlate[0], KF.blackRock);
      F.cyl(2.6, py + 0.72, vz, 0.54, 0.08, 0, KOR.orchil[i % 2], KF.orchil);
      /* Stirring paddle resting across vat rim */
      F.rod(2.05, py + 0.82, vz - 0.15, 3.15, py + 0.92, vz + 0.15, 0.035, KOR.coinWood[0], KF.wood);
    }

    /* Slatted drying rack of grey-green scraped circle-lichen & finished purple orchil cakes */
    for (const rx of [1.15, 4.15]) {
      F.cyl(rx, py, 2.55, 0.08, 2.15, 0, KOR.coinWood[0], KF.timber);
      F.cyl(rx, py, -3.1, 0.08, 2.35, 0, KOR.coinWood[0], KF.timber);
    }
    F.beam(2.65, py + 2.42, -3.2, 2.65, py + 2.18, 2.7, 3.3, 0.14, KOR.reedAged[0], KF.thatch);
    F.box(1.35, py + 0.82, 1.65, 1.15, 0.06, 1.85, 0, KOR.caneMat[0], KF.mat);
    F.box(1.35, py + 0.88, 1.25, 0.85, 0.09, 0.72, 0, KOR.lichenGrey[0], KF.lichen);
    F.box(1.35, py + 0.88, 2.05, 0.85, 0.09, 0.72, 0, KOR.orchil[0], KF.orchil);
  }
});

/* 11. kor_peat_smokehouse — Hoar-Table Black-Peat Smokehouse & Curing Kiln */
ASSET({
  key: 'kor_peat_smokehouse',
  name: 'Hoar-Table Black-Peat Smokehouse',
  culture: 'korona',
  job: 'butchery',
  family: 'industrial',
  types: ['industry', 'farm'],
  districts: ['hoar-table', 'K7'],
  wealth: [0.2, 0.65],
  w: 8.6, d: 7.8, h: 6.1,
  variants: 2,
  variantNames: ['Single-flue black-peat smokehouse & turf rick', 'Twin-flue mountaineer peat curing kiln'],
  variantDims: [{ w: 8.6, d: 7.8, h: 5.9 }, { w: 8.6, d: 7.8, h: 6.1 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const py = korPlinth(F, -3.8, 3.8, -3.2, 3.0, 0.3, {
      pad: 0.38, col: KOR.hoarStone[1], fam: KF.corbel, topCol: KOR.frostSlate[0], stepW: 2.0, stepX: -0.9
    });

    /* Stout battered quartzite curing house on west [-3.6 .. +1.8] */
    const wallH = 2.85;
    korWalls(F, -3.6, 1.8, -3.0, 2.8, py, wallH, {
      t: 0.46,
      col: KOR.hoarStone[0],
      fam: KF.corbel,
      trimCol: KOR.frostSlate[1],
      trimFam: KF.blackRock,
      leafCol: KOR.coinWood[1],
      leafFam: KF.plank,
      openings: [
        { side: 'f', at: 0, w: 1.3, h: 2.12, ham: 'Pāi ko, hām lo.' }
      ]
    });
    korHoarBerm(F, -3.6, 1.8, -3.0, 2.8, py, 1.2);

    /* Interior smouldering black-peat fire-pit + overhead smoke-poles with hung cured cuts */
    F.cyl(-0.9, py, -1.2, 0.72, 0.28, 0, KOR.peat[0], KF.peat);
    korGlowCyl(F, -0.9, py + 0.28, -1.2, 0.45, 0.09, KOR.peat[1], KOR.emberWarm, 0.62, KF.wax);
    for (const sz of [-1.8, -0.4]) {
      F.rod(-3.1, py + 2.35, sz, 1.3, py + 2.35, sz, 0.055, KOR.coinWood[0], KF.timber);
      for (let k = -2; k <= 0; k++) {
        F.cyl(k * 0.95, py + 1.78, sz, 0.14, 0.52, 0, KOR.tepuiDark[0], KF.hide);
      }
    }

    /* Steep cold-turf curing roof + louvered stone smoke-chimney(s) */
    korTurfRoof(F, -0.9, py + wallH, -0.1, 5.6, v1 ? 2.2 : 2.0, 6.0);
    const chXs = v1 ? [-1.8, 0.1] : [-0.9];
    for (let i = 0; i < chXs.length; i++) {
      const cx = chXs[i], cy = py + wallH + (v1 ? 1.85 : 1.72);
      F.box(cx, cy - 0.35, -0.1, 0.86, 1.05, 0.86, 0, KOR.frostSlate[0], KF.blackRock);
      F.box(cx, cy + 0.78, -0.1, 1.08, 0.12, 1.08, 0, KOR.hoarStone[0], KF.corbel);
    }

    /* East covered lean-to eave sheltering stacked cut black-peat fuel ricks (ground.peat.black) */
    for (const sz of [-2.6, 2.4]) {
      F.cyl(3.55, py, sz, 0.1, 2.05, 0, KOR.coinWood[0], KF.timber);
    }
    F.beam(1.75, py + 2.68, -0.1, 3.85, py + 2.08, -0.1, 0.2, 5.6, KOR.hoarTurf[1], KF.turf);
    for (let row = 0; row < 3; row++) {
      F.box(2.72, py + row * 0.38, -0.9, 1.25 - row * 0.1, 0.36, 2.2, 0, row % 2 ? KOR.peat[0] : KOR.peat[2], KF.peat);
      F.box(2.72, py + row * 0.36, 1.45, 1.15 - row * 0.1, 0.34, 1.45, 0, KOR.peat[1], KF.peat);
    }
  }
});
