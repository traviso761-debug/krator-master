// prefix: sh
/* ======================================================================
   kits/korona 60-sh-silkhead.js ([draw] — KH6 Silkhead Guild Entrepôt)
   5 complete architectural ASSET buildings:
     16. sh_silk_loft            — Two-storey guild spider-silk reeling & baling loft
     17. sh_magnet_assay         — Non-ferrous lodestone & compass assay hall (0 IRON FASTENERS!)
     18. sh_potash_works         — Halite, potash & alkali bronze-pan boiling works
     19. sh_highway_customs_gate — Shell <-> Silkhead Imperial Highway customs & weigh gatehouse
     20. sh_spider_smudge_arbor  — Live Arachneapolita smudge-smoke silk arbor
   Strict architectural & metallurgical invariants:
     - Korona & Silkhead are iron-poor; Silkhead builds in carved ashlar/quartzite,
       cedar/crimson-lacquer, spider-silk cordage & cast non-ferrous bronze/verdigris + jade.
     - sh_magnet_assay enforces STRICTLY 0 ferrous iron/steel/rust fasteners so Ham-Tsek
       lodestone compasses suffer zero magnetic deflection.
     - Grounded min_y === 0.000, walkable portals/archways & rich interior envelopes.
   ====================================================================== */

/* Helper: Silkhead carved stone & bronze-tipped hip roof with crimson-lacquer eave fascia */
function shHipRoof(F, cx, y, cz, w, rise, d, o) {
  o = o || {};
  const over = o.over == null ? 0.55 : o.over;
  const W = w + over * 2, D = d + over * 2;
  /* Crimson-lacquered cedar eave fascia */
  F.box(cx, y - 0.14, cz, W - 0.12, 0.16, D - 0.12, 0, KOR.lacquer[0], KF.lacquer);
  F.hipRoof(cx, y, cz, W, rise, D, 0, o.col == null ? KOR.terracotta[0] : o.col, o.fam || KF.terracotta);
  /* Patinated verdigris bronze ridge crest & finials (100% non-ferrous!) */
  const alongX = W >= D, rLen = Math.max(0.5, Math.abs(W - D));
  F.box(cx, y + rise - 0.06, cz, alongX ? rLen : 0.22, 0.16, alongX ? 0.22 : rLen, 0, KOR.verdigris[0], KF.verdigris);
  for (const sgn of [-1, 1]) {
    const fx = alongX ? cx + sgn * (rLen * 0.5) : cx;
    const fz = alongX ? cz : cz + sgn * (rLen * 0.5);
    F.cone(fx, y + rise + 0.08, fz, 0.16, 0.38, 0, KOR.bronze[0], KF.bronze);
  }
}

/* 16. sh_silk_loft — Silkhead Two-Storey Guild Silk-Reeling & Baling Loft */
ASSET({
  key: 'sh_silk_loft',
  name: 'Silkhead Guild Silk-Reeling & Baling Loft',
  culture: 'korona',
  job: 'weaving',
  family: 'guild',
  types: ['industry', 'shop', 'market'],
  districts: ['silkhead', 'KH6'],
  wealth: [0.5, 1.0],
  w: 13.1, d: 10.3, h: 10.7,
  variants: 2,
  variantNames: ['Two-storey guild silk-reeling loft & bonded godown', 'Grand factor silk loft with corner wind-scoop tower'],
  variantDims: [{ w: 13.1, d: 10.3, h: 9.4 }, { w: 13.1, d: 10.3, h: 10.7 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const x0 = -5.6, x1 = 4.2, z0 = -4.2, z1 = 3.6, h1 = 3.35;
    const py = korPlinth(F, x0, x1 + 2.0, z0, z1, 0.42, {
      pad: 0.4, col: KOR.ashlar[1], fam: KF.corbel, topCol: KOR.flagstone[0], stepW: 2.6, stepX: -0.7
    });

    /* Ground floor: Carved ashlar & porphyry-trimmed bonded Silk-Bale Godown */
    korWalls(F, x0, x1, z0, z1, py, h1, {
      t: 0.42,
      col: KOR.ashlar[0],
      fam: KF.corbel,
      trimCol: KOR.porphyry[0],
      trimFam: KF.tepui,
      leafCol: KOR.lacquer[0],
      leafFam: KF.lacquer,
      openings: [
        { side: 'f', at: 0, w: 1.85, h: 2.45, ham: 'Spī kōr, sōn hām.' },
        { side: 'f', kind: 'win', at: -3.1, y0: 1.15, w: 1.05, h: 0.95 },
        { side: 'f', kind: 'win', at: 3.1, y0: 1.15, w: 1.05, h: 0.95 },
        { side: 'b', kind: 'win', at: -2.2, y0: 1.2, w: 1.05, h: 0.9 },
        { side: 'b', kind: 'win', at: 2.2, y0: 1.2, w: 1.05, h: 0.9 },
        { side: 'l', kind: 'win', at: 0, y0: 1.2, w: 1.1, h: 0.9 }
      ]
    });

    /* Ground godown interior: corded Golden-Cable bales & factor counter */
    for (let i = 0; i < 3; i++) {
      F.box(x0 + 1.25, py + (i % 2) * 0.48, -2.2 + i * 1.45, 1.15, 0.46, 1.15, 0, i % 2 ? KOR.silkGold[0] : KOR.wildSilk[0], KF.cable);
    }
    F.box(x1 - 1.55, py, -2.4, 1.8, 0.88, 0.85, 0, KOR.cedar[0], KF.cedar);

    /* Exterior stone-and-cedar stair on east flank [x1 .. x1 + 1.85] rising to 2nd-floor gallery */
    const y2 = py + h1 + 0.24;
    F.box((x0 + x1) / 2, py + h1, (z0 + z1) / 2 + 0.45, (x1 - x0) + 0.3, 0.24, (z1 - z0) + 1.1, 0, KOR.cedar[0], KF.plank);
    F.box(x1 + 1.0, py + h1, z0 + 1.25, 1.95, 0.24, 2.5, 0, KOR.cedar[0], KF.plank);
    korStairFlight(F, x1 + 1.0, z1 - 0.1, x1 + 1.0, z0 + 2.5, py, y2, 1.35);

    /* Second floor: Open-rafter Hum Spider-Loft airing & reeling gallery with evaporative silk wind-veils */
    const h2 = 2.85, cx = (x0 + x1) / 2;
    korWalls(F, x0 + 0.2, x1 - 0.2, z0 + 0.2, z1 - 0.2, y2, h2, {
      t: 0.26,
      sides: 'bl',
      col: KOR.plaster[0],
      fam: KF.plaster,
      trimCol: KOR.cedar[0],
      trimFam: KF.cedar,
      openings: [
        { side: 'b', kind: 'win', at: -2.0, y0: 0.9, w: 1.25, h: 1.05 },
        { side: 'b', kind: 'win', at: 2.0, y0: 0.9, w: 1.25, h: 1.05 }
      ]
    });
    /* Front & east open cedar colonnade + lacquer balustrade + dyed silk wind-veils */
    const postXs = [x0 + 0.3, x0 + 2.7, x0 + 5.1, x0 + 7.5, x1 - 0.25];
    for (let i = 0; i < postXs.length; i++) {
      F.cyl(postXs[i], y2, z1 + 0.85, 0.13, h2, 0, KOR.cedar[0], KF.cedar);
    }
    F.box(cx, y2 + 0.78, z1 + 0.85, (x1 - x0) - 0.4, 0.09, 0.1, 0, KOR.lacquer[0], KF.lacquer);
    /* Hanging dyed spider-silk bolts airing across the 2nd-floor loggia */
    const veilCols = [KOR.silkGold[0], KOR.silkCrimson[0], KOR.silkTeal[0], KOR.silkAmber[0]];
    for (let i = 0; i < 4; i++) {
      const vx0 = postXs[i] + 0.22, vx1 = postXs[i + 1] - 0.22;
      korSilkCanopy(F, vx0, vx1, z1 + 0.78, z1 + 0.92, y2 + h2 - 0.15, 0.12, veilCols[i], KF.silk);
      F.box((vx0 + vx1) / 2, y2 + 1.35, z1 + 0.85, (vx1 - vx0) * 0.88, 1.25, 0.03, 0, veilCols[i], KF.silk);
    }
    /* Interior 2nd-floor bronze & cedar silk-reeling wheel frame */
    F.box(cx - 1.2, y2, -0.8, 2.2, 1.05, 0.9, 0, KOR.cedar[1], KF.cedar);
    F.cyl(cx - 1.2, y2 + 1.05, -0.8, 0.52, 0.18, Math.PI / 2, KOR.bronze[0], KF.bronze);

    shHipRoof(F, cx, y2 + h2, (z0 + z1) / 2 + 0.35, (x1 - x0) + 0.4, v1 ? 2.15 : 1.95, (z1 - z0) + 1.2);
    if (v1) {
      /* Raised Silkhead roof wind-scoop lantern */
      const yTop = y2 + h2 + 1.65;
      for (const sx of [-1.2, 1.2]) for (const sz of [-0.9, 0.9]) {
        F.cyl(cx + sx, yTop - 0.3, sz, 0.09, 1.15, 0, KOR.cedar[0], KF.cedar);
      }
      shHipRoof(F, cx, yTop + 0.85, 0, 2.8, 0.72, 2.2, { over: 0.35, col: KOR.verdigris[0], fam: KF.verdigris });
    }
    korLantern(F, -0.7 + 1.35, py + 2.55, z1 + 0.45, 0.48, { metalFree: false });
  }
});

/* 17. sh_magnet_assay — Silkhead Non-Ferrous Lodestone & Magnet Assay Hall (0 IRON FASTENERS!) */
ASSET({
  key: 'sh_magnet_assay',
  name: 'Silkhead Non-Ferrous Magnet Assay Hall',
  culture: 'korona',
  job: 'alchemy',
  family: 'guild',
  types: ['civic', 'shop', 'industry'],
  districts: ['silkhead', 'KH6'],
  wealth: [0.6, 1.0],
  w: 10.1, d: 11.1, h: 8.5,
  variants: 2,
  variantNames: ['Non-ferrous carved stone & bronze compass assay hall', 'Grand octagonal-lantern lodestone & sensor assay chamber'],
  variantDims: [{ w: 9.5, d: 10.5, h: 8.2 }, { w: 10.1, d: 11.1, h: 8.5 }],
  build: function (F) {
    /* STRICT METALLURGICAL INVARIANT: ZERO 'metal', 'rust', 'iron', or 'steel' anywhere in this asset!
       All hardware is cast bronze (KF.bronze / KF.verdigris), nephrite jade (KF.jade), cedar tenons & silk cordage. */
    korCentre(F);
    const v1 = F.variant === 1;
    const hw = v1 ? 4.4 : 4.1, wallH = 3.45;
    const py = korPlinth(F, -hw, hw, -hw, hw, 0.48, {
      pad: 0.5, col: KOR.ashlar[0], fam: KF.corbel, topCol: KOR.flagstone[0], stepW: 2.6
    });

    /* Precision-dressed cream ashlar walls with bronze dovetail cramps visible at corners */
    korWalls(F, -hw, hw, -hw, hw, py, wallH, {
      t: 0.42,
      col: KOR.ashlar[0],
      fam: KF.corbel,
      trimCol: KOR.porphyry[0],
      trimFam: KF.tepui,
      leafCol: KOR.cedar[0],
      leafFam: KF.cedar,
      openings: [
        { side: 'f', at: 0, w: 1.72, h: 2.48, ham: 'Kōr sâi, pí hām.' },
        { side: 'f', kind: 'win', at: -2.45, y0: 1.15, w: 1.0, h: 1.15 },
        { side: 'f', kind: 'win', at: 2.45, y0: 1.15, w: 1.0, h: 1.15 },
        { side: 'l', kind: 'win', at: 0, y0: 1.15, w: 1.35, h: 1.15 },
        { side: 'r', kind: 'win', at: 0, y0: 1.15, w: 1.35, h: 1.15 },
        { side: 'b', kind: 'win', at: 0, y0: 1.15, w: 1.35, h: 1.15 }
      ]
    });
    /* Visible non-ferrous cast-bronze corner cramps & cardinal compass benchmarks */
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
      F.box(sx * (hw + 0.03), py + 1.65, sz * (hw + 0.03), 0.16, 0.1, 0.16, 0, KOR.bronze[0], KF.bronze);
      F.box(sx * (hw + 0.03), py + 2.85, sz * (hw + 0.03), 0.16, 0.1, 0.16, 0, KOR.bronze[0], KF.bronze);
    }

    /* Interior: Non-magnetic carved nephrite-jade & ashlar cardinal compass assay pedestal (offset to z = -0.9 so walk-in is clear!) */
    F.cyl(0, py, -0.9, 1.05, 0.82, 0, KOR.ashlar[2], KF.flag);
    F.cyl(0, py + 0.82, -0.9, 1.14, 0.1, 0, KOR.jade[0], KF.jade);
    /* Water-floated bronze azimuth bowl + raw Ham-Tsek lodestone specimen (tgOre rock, 0 iron!) */
    F.cyl(0, py + 0.92, -0.9, 0.46, 0.16, 0, KOR.bronze[0], KF.bronze);
    F.frustum(0, py + 1.08, -0.9, 0.18, 0.12, 0.16, 0.4, KOR.lodestone[0], KF.lodestone, 6);

    /* Side non-ferrous bronze & jade steelyard balance + wooden peg-joined specimen cabinets */
    F.box(-hw + 1.15, py, -0.9, 1.1, 0.85, 2.2, 0, KOR.cedar[0], KF.cedar);
    F.cyl(-hw + 1.15, py + 0.85, -0.9, 0.05, 0.78, 0, KOR.bronze[0], KF.bronze);
    F.beam(-hw + 1.15, py + 1.58, -1.35, -hw + 1.15, py + 1.58, -0.45, 0.05, 0.05, KOR.bronze[1], KF.bronze);
    F.cyl(-hw + 1.15, py + 1.18, -1.35, 0.12, 0.18, 0, KOR.jade[0], KF.jade);
    F.box(hw - 1.15, py, -1.6, 1.05, 1.95, 1.8, 0, KOR.cedar[1], KF.cedar);

    /* Stepped hipped roof + octagonal patinated-bronze & jade skylight compass cupola */
    shHipRoof(F, 0, py + wallH, 0, hw * 2, 1.85, hw * 2, { over: 0.55 });
    const yCup = py + wallH + 1.55;
    F.frustum(0, yCup, 0, 1.65, 1.55, 1.15, 0, KOR.verdigris[0], KF.verdigris, 8);
    F.cone(0, yCup + 1.15, 0, 1.95, v1 ? 1.25 : 0.95, 0, KOR.bronze[0], KF.bronze);
    /* Cardinal N-S-E-W bronze wind-pointer cross + nephrite orb finial */
    F.rod(-0.85, yCup + (v1 ? 2.48 : 2.18), 0, 0.85, yCup + (v1 ? 2.48 : 2.18), 0, 0.03, KOR.bronze[0], KF.bronze);
    F.rod(0, yCup + (v1 ? 2.48 : 2.18), -0.85, 0, yCup + (v1 ? 2.48 : 2.18), 0.85, 0.03, KOR.bronze[0], KF.bronze);
    F.ball(0, yCup + (v1 ? 2.65 : 2.35), 0, 0.16, KOR.jade[0], KF.jade);
  }
});

/* 18. sh_potash_works — Silkhead Halite, Potash & Alkali Boiling Works */
ASSET({
  key: 'sh_potash_works',
  name: 'Silkhead Potash, Halite & Alkali Works',
  culture: 'korona',
  job: 'salt',
  family: 'industrial',
  types: ['industry'],
  districts: ['silkhead', 'KH6'],
  wealth: [0.3, 0.8],
  w: 12.8, d: 10.6, h: 7.0,
  variants: 2,
  variantNames: ['Two-pan bronze potash & halite boiling house', 'Three-pan alkali & silk-degumming salt works'],
  variantDims: [{ w: 11.8, d: 10.6, h: 7.0 }, { w: 12.8, d: 10.6, h: 7.0 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const hw = v1 ? 5.8 : 5.3, hd = 4.4, postH = 3.25;
    const py = korPlinth(F, -hw, hw, -hd, hd, 0.36, {
      pad: 0.38, col: KOR.ashlar[1], fam: KF.corbel, topCol: KOR.flagstone[0], stepW: 2.8
    });

    /* Half-enclosed masonry boiling hall (solid fireproof back & west walls, open front & east leaching yard) */
    korWalls(F, -hw, 1.4, -hd, hd - 0.6, py, postH, {
      t: 0.4,
      sides: 'fbl',
      col: KOR.ashlar[1],
      fam: KF.corbel,
      trimCol: KOR.blackCrust[0],
      trimFam: KF.blackRock,
      leafCol: KOR.cedar[0],
      leafFam: KF.plank,
      openings: [
        { side: 'f', at: -0.6, w: 1.95, h: 2.45, leaf: false, ham: 'Pāi sōn, kōr mí.' },
        { side: 'l', kind: 'win', at: 0, y0: 1.35, w: 1.25, h: 0.9 }
      ]
    });

    /* Masonry furnace bench along back wall holding broad non-rusting cast-BRONZE evaporating pans! */
    const nPan = v1 ? 3 : 2;
    F.box(-2.1, py, -hd + 1.35, 6.2, 0.92, 1.85, 0, KOR.blackCrust[0], KF.corbel);
    for (let i = 0; i < nPan; i++) {
      const px = -4.0 + i * (v1 ? 1.95 : 2.85);
      /* Arched fire-mouth with glowing embers + broad rectangular cast-bronze brine pan */
      korGlowBox(F, px, py + 0.14, -hd + 2.22, 0.62, 0.42, 0.14, 0, KOR.peat[0], KOR.emberWarm, 0.72, KF.wax);
      F.box(px, py + 0.92, -hd + 1.35, 1.65, 0.28, 1.52, 0, KOR.bronze[0], KF.bronze);
      /* Simmering crystalline potash/brine crust inside pan */
      F.box(px, py + 1.2, -hd + 1.35, 1.48, 0.05, 1.36, 0, KOR.potash[0], KF.potash);
    }
    /* Tall stone furnace flue chimney at NW corner */
    F.box(-hw + 0.85, py + postH - 0.2, -hd + 0.85, 1.15, 3.25, 1.15, 0, KOR.ashlar[1], KF.corbel);
    F.box(-hw + 0.85, py + postH + 3.05, -hd + 0.85, 1.35, 0.16, 1.35, 0, KOR.porphyry[0], KF.tepui);

    /* East covered leaching & crystallization bay: V-shaped wood-ash leaching hoppers + white potash crystal mounds */
    for (const sz of [-hd + 0.4, 0, hd - 0.8]) {
      F.cyl(hw - 0.45, py, sz, 0.15, postH, 0, KOR.cedar[0], KF.cedar);
    }
    for (let k = 0; k < 2; k++) {
      const hz = -2.2 + k * 2.4;
      F.frustum(3.35, py + 0.55, hz, 0.55, 0.92, 1.15, 0, KOR.cedar[1], KF.plank, 4);
      F.box(3.35, py, hz, 1.25, 0.55, 1.25, 0, KOR.ashlar[0], KF.flag);
      F.box(3.35, py + 1.7, hz, 1.45, 0.08, 1.45, 0, KOR.peat[2], KF.peat);
    }
    /* White crystallized potash & halite salt mounds ready for sacking */
    F.cone(2.25, py, 2.2, 0.95, 0.68, 0, KOR.potash[0], KF.potash);
    F.cone(3.85, py, 2.35, 0.78, 0.56, 0, KOR.potash[1], KF.potash);

    /* Vented clerestory monitor roof spanning the entire boiling & crystallization hall */
    shHipRoof(F, 0, py + postH, -0.3, hw * 2, 1.75, hd * 2 - 0.6, { over: 0.5 });
    F.box(-1.2, py + postH + 1.35, -0.3, 5.4, 0.65, 2.2, 0, KOR.cedar[0], KF.plank);
    shHipRoof(F, -1.2, py + postH + 2.0, -0.3, 5.6, 0.75, 2.4, { over: 0.35 });
  }
});

/* 19. sh_highway_customs_gate — Silkhead Imperial Highway Customs & Weigh Gatehouse */
ASSET({
  key: 'sh_highway_customs_gate',
  name: 'Silkhead Imperial Highway Customs Gate',
  culture: 'korona',
  job: 'customs',
  family: 'defensive',
  types: ['civic', 'infrastructure', 'market'],
  districts: ['silkhead', 'KH6'],
  wealth: [0.55, 1.0],
  w: 16.1, d: 10.4, h: 10.4,
  variants: 2,
  variantNames: ['Imperial Highway twin-bastion customs & weigh gate', 'Fortified convoy tollhouse with watch-gallery & mast-banners'],
  variantDims: [{ w: 15.3, d: 10.4, h: 10.0 }, { w: 16.1, d: 10.4, h: 10.4 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const archHW = 2.15; // 4.30 m clear central convoy roadway (y = 0 paved cobble right through!)
    const bx1 = v1 ? 7.4 : 7.0, bz = 3.8, hBast = 4.65;

    /* Ground-level Imperial Highway flagstone roadway (min_y === 0.000, step-free 0.08 m cobble crown) */
    F.box(0, 0, 0, archHW * 2 + 0.4, 0.08, bz * 2 + 2.2, 0, KOR.flagstone[0], KF.flag);

    /* West Bastion: Customs Clerk & Safe-Conduct Registry Office (doorway opening into central passage & front) */
    const pyB = 0.28;
    F.box(-(archHW + bx1) / 2, 0, 0, bx1 - archHW + 0.4, pyB, bz * 2 + 0.4, 0, KOR.blackCrust[0], KF.blackRock);
    korWalls(F, -bx1, -archHW, -bz, bz, pyB, hBast - pyB, {
      t: 0.48,
      col: KOR.ashlar[0],
      fam: KF.corbel,
      trimCol: KOR.porphyry[0],
      trimFam: KF.tepui,
      leafCol: KOR.lacquer[0],
      leafFam: KF.lacquer,
      openings: [
        { side: 'r', at: 0, w: 1.42, h: 2.28, ham: 'Kōr lo, sōn pí.' },
        { side: 'f', kind: 'win', at: 0, y0: 1.35, w: 0.95, h: 1.05 },
        { side: 'b', kind: 'win', at: 0, y0: 1.35, w: 0.95, h: 1.05 }
      ]
    });
    /* Clerk ledger table & safe-conduct chest inside West Bastion */
    F.box(-(archHW + bx1) / 2, pyB, -1.6, 1.8, 0.82, 0.9, 0, KOR.cedar[0], KF.cedar);
    F.box(-bx1 + 1.2, pyB, 1.4, 1.1, 0.65, 0.72, 0, KOR.lacquer[0], KF.lacquer);

    /* East Bastion: Bonded Toll Strongroom & Guild-Guard Post + exterior stair to over-gate gallery */
    F.box((archHW + bx1) / 2, 0, 0, bx1 - archHW + 0.4, pyB, bz * 2 + 0.4, 0, KOR.blackCrust[0], KF.blackRock);
    korWalls(F, archHW, bx1, -bz, bz, pyB, hBast - pyB, {
      t: 0.48,
      col: KOR.ashlar[0],
      fam: KF.corbel,
      trimCol: KOR.porphyry[0],
      trimFam: KF.tepui,
      leafCol: KOR.lacquer[0],
      leafFam: KF.lacquer,
      openings: [
        { side: 'l', at: 0, w: 1.42, h: 2.28, ham: 'Hām kōr, té ko.' },
        { side: 'f', kind: 'win', at: 0, y0: 1.35, w: 0.95, h: 1.05 },
        { side: 'b', kind: 'win', at: 0, y0: 1.35, w: 0.95, h: 1.05 }
      ]
    });
    korStairFlight(F, bx1 - 0.85, -bz - 1.5, bx1 - 0.85, -bz + 0.1, 0, hBast, 1.25, { solid: true });

    /* Monumental lintel & upper bridge deck spanning the 4.3 m highway portal (clear height 3.95 m!) */
    F.box(0, 3.95, 0, archHW * 2 + 0.8, 0.7, bz * 2, 0, KOR.porphyry[0], KF.tepui);
    korHamBand(F, 0, 4.08, bz + 0.04, 3.8, 0.34, 0, 'Spī kōr, sōn ko, pí no ko.');
    korHamBand(F, 0, 4.08, -bz - 0.04, 3.8, 0.34, Math.PI, 'Spī kōr, sōn ko, pí no ko.');

    /* Suspended Cast-Bronze Convoy Bale Steelyard Weigh-Beam inside archway */
    F.rod(-1.25, 3.95, 1.2, -1.25, 3.15, 1.2, 0.035, KOR.bronze[0], KF.bronze);
    F.beam(-1.85, 3.15, 1.2, -0.45, 3.15, 1.2, 0.06, 0.06, KOR.bronze[0], KF.bronze);
    F.cyl(-0.55, 2.75, 1.2, 0.14, 0.22, 0, KOR.jade[0], KF.jade);

    /* Swung-open twin crimson-lacquered highway gate leaves tucked flush against archway side walls */
    for (const sgn of [-1, 1]) {
      F.box(sgn * (archHW - 0.12), 0.1, 0, 0.12, 3.65, 2.05, 0, KOR.lacquer[0], KF.lacquer);
      F.box(sgn * (archHW - 0.12), 1.85, 0, 0.15, 0.16, 2.08, 0, KOR.bronze[0], KF.bronze);
    }

    /* Upper Weigh-Master & Watch Gallery spanning the gatehouse */
    const yG = hBast, hG = 2.65;
    F.box(0, yG - 0.18, 0, bx1 * 2, 0.2, bz * 2, 0, KOR.ashlar[1], KF.flag);
    for (let i = 0; i < 6; i++) {
      const px = -bx1 + 0.65 + (i / 5) * (bx1 * 2 - 1.3);
      for (const sz of [-bz + 0.35, bz - 0.35]) {
        F.cyl(px, yG, sz, 0.14, hG, 0, KOR.cedar[0], KF.cedar);
      }
    }
    F.box(0, yG + 0.82, bz - 0.35, bx1 * 2 - 1.1, 0.1, 0.12, 0, KOR.lacquer[0], KF.lacquer);
    F.box(0, yG + 0.82, -bz + 0.35, bx1 * 2 - 1.1, 0.1, 0.12, 0, KOR.lacquer[0], KF.lacquer);
    shHipRoof(F, 0, yG + hG, 0, bx1 * 2, v1 ? 2.35 : 2.05, bz * 2, { over: 0.55 });

    /* Twin Silkhead Guild Mast-Banners flanking south approach */
    if (v1) {
      for (const sx of [-3.1, 3.1]) {
        F.cyl(sx, 0, bz + 0.75, 0.14, 9.8, 0, KOR.lacquer[0], KF.lacquer);
        F.cone(sx, 9.8, 0 + bz + 0.75, 0.18, 0.42, 0, KOR.bronze[0], KF.bronze);
        F.box(sx + (sx < 0 ? 0.55 : -0.55), 6.8, bz + 0.75, 1.0, 2.4, 0.03, 0, KOR.silkGold[0], KF.silk);
      }
    }
  }
});

/* 20. sh_spider_smudge_arbor — Silkhead Live Arachneapolita Smudge-Smoke Silk Arbor */
ASSET({
  key: 'sh_spider_smudge_arbor',
  name: 'Silkhead Live Spider-Silk Smudge Arbor',
  culture: 'korona',
  job: 'weaving',
  family: 'industrial',
  types: ['farm', 'industry'],
  districts: ['silkhead', 'KH6'],
  wealth: [0.35, 0.85],
  w: 12.1, d: 12.8, h: 7.1,
  variants: 2,
  variantNames: ['Four-pier cedar & spider-silk smudge arbor', 'Octagonal-crown communal gossamer & smudge arbor'],
  variantDims: [{ w: 11.3, d: 12.0, h: 6.7 }, { w: 12.1, d: 12.8, h: 7.1 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const hw = v1 ? 5.6 : 5.2, arborH = 4.15;
    const py = korPlinth(F, -hw, hw, -hw, hw, 0.28, {
      pad: 0.35, col: KOR.ashlar[1], fam: KF.corbel, topCol: KOR.flagstone[0], stepW: 2.8
    });

    /* Four corner carved stone piers + living/lashed cedar arbor columns & perimeter water-moat curb
       (water troughs keep terrestrial predators out while humidifying the Arachneapolita silk canopy!) */
    for (const sx of [-hw + 0.45, hw - 0.45]) {
      for (const sz of [-hw + 0.45, hw - 0.45]) {
        F.box(sx, py, sz, 0.78, 1.15, 0.78, 0, KOR.ashlar[0], KF.corbel);
        F.cyl(sx, py + 1.15, sz, 0.18, arborH - 1.15, 0, KOR.cedar[0], KF.cedar);
      }
    }
    /* Intermediate cedar trellis posts leaving wide 3.4 m central walk aisle along Z */
    for (const sx of [-2.1, 2.1]) {
      for (const sz of [-hw + 0.45, 0, hw - 0.45]) {
        F.cyl(sx, py, sz, 0.14, arborH + (sz === 0 ? 1.35 : 0.35), 0, KOR.cedar[0], KF.bark);
      }
    }

    /* Overhead cedar trellis grid + gleaming multi-sheet Arachneapolita spider-silk communal canopies */
    for (const sz of [-hw + 0.45, 0, hw - 0.45]) {
      F.beam(-hw, py + arborH, sz, hw, py + arborH, sz, 0.16, 0.18, KOR.cedar[1], KF.timber);
    }
    for (const sx of [-hw + 0.45, -2.1, 2.1, hw - 0.45]) {
      F.beam(sx, py + arborH, -hw, sx, py + arborH, hw, 0.16, 0.18, KOR.cedar[1], KF.timber);
    }
    /* High central crown ridge for the colony's golden egg-sac & Lake-Sheen Gossamer vault */
    const crownH = py + arborH + (v1 ? 2.15 : 1.75);
    F.beam(-2.3, crownH, -hw + 1.2, 2.3, crownH, -hw + 1.2, 0.14, 0.16, KOR.cedar[0], KF.timber);
    F.beam(-2.3, crownH, hw - 1.2, 2.3, crownH, hw - 1.2, 0.14, 0.16, KOR.cedar[0], KF.timber);
    F.beam(0, crownH + 0.25, -hw + 1.0, 0, crownH + 0.25, hw - 1.0, 0.16, 0.18, KOR.lacquer[0], KF.lacquer);

    /* Three commercial silk grades visible overhead:
       1. Iridescent Lake-Sheen Gossamer sheet canopies (korSilkCanopy)
       2. Cloud-Fleece winter egg-sac bolsters hung in the warm crown
       3. Taut 1.3 GPa Golden-Cable dragline hawsers */
    korSilkCanopy(F, -hw + 0.5, -1.9, -hw + 0.5, hw - 0.5, py + arborH + 0.18, 0.42, KOR.wildSilk[2], KF.silk, { ridgeLift: 0.25 });
    korSilkCanopy(F, 1.9, hw - 0.5, -hw + 0.5, hw - 0.5, py + arborH + 0.18, 0.42, KOR.wildSilk[2], KF.silk, { ridgeLift: 0.25 });
    korSilkCanopy(F, -2.2, 2.2, -hw + 1.1, hw - 1.1, crownH, 0.35, KOR.silkGold[0], KF.silk, { ridgeLift: 0.32 });

    for (const ez of [-2.2, 0, 2.2]) {
      F.ell(-0.85, crownH - 0.45, ez, 0.34, 0.46, 0.34, 0, KOR.wildSilk[0], KF.cable);
      F.ell(0.85, crownH - 0.45, ez, 0.34, 0.46, 0.34, 0, KOR.wildSilk[0], KF.cable);
      korCatenary(F, [-hw + 0.45, py + arborH, ez], [0, crownH + 0.2, ez], 0.18, 0.025, KOR.silkGold[0], KF.cable, 6);
      korCatenary(F, [hw - 0.45, py + arborH, ez], [0, crownH + 0.2, ez], 0.18, 0.025, KOR.silkGold[0], KF.cable, 6);
    }

    /* Ground floor: Four terracotta & perforated-bronze Herbal Smudge Pots calming the sector + reeling stands
       (placed along the side bays so the central [-1.6 .. +1.6] tending walk-through is 100% open!) */
    for (const sx of [-3.4, 3.4]) {
      for (const sz of [-2.4, 2.4]) {
        F.lathe(sx, py, sz, [[0.32, 0], [0.44, 0.32], [0.28, 0.62], [0.34, 0.72]], 0, KOR.terracotta[0], KF.terracotta, { nu: 12 });
        F.cone(sx, py + 0.72, sz, 0.36, 0.24, 0, KOR.bronze[0], KF.bronze);
        korGlowCyl(F, sx, py + 0.66, sz, 0.22, 0.08, KOR.peat[0], KOR.emberWarm, 0.55, KF.wax);
      }
    }
    /* Portable cedar & bronze live-reeling spindle stand */
    F.box(-3.4, py, 0, 1.35, 0.92, 0.75, 0, KOR.cedar[0], KF.cedar);
    F.cyl(-3.4, py + 0.92, 0, 0.38, 0.22, 0, KOR.silkGold[0], KF.cable);
    if (v1) {
      F.box(3.4, py, 0, 1.35, 0.92, 0.75, 0, KOR.cedar[0], KF.cedar);
      F.cyl(3.4, py + 0.92, 0, 0.38, 0.22, 0, KOR.wildSilk[0], KF.silk);
    }
  }
});
