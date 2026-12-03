// prefix: kor
/* ======================================================================
   kits/korona 50-kor-toad.js ([draw] — K4/K5 Inner-Lake Toad-Men Stilt & Reed Pile Architecture)
   4 complete architectural ASSET buildings:
     12. kor_toad_pile_hall     — Communal stilt pile-hall, bundled-reed vault & duet croak-deck
     13. kor_toad_stilt_hut     — Lakeside stilt dwelling with woven cane mats & landing stage
     14. kor_guide_canoe_stage  — Guided Silk-Trail canoe slipway & pilot watch-stage
     15. kor_reed_fish_weir     — Wattled V-wing reed funnel fish-weir & net-tender platform
   Strict architectural invariants:
     - Every stilt pile & ramp foot is grounded at min_y === 0.000
     - Broad amphibious boarding ramps & wide arched reed portals (>= 1.65 m)
     - 0 tribal iron/steel; lashed hardwood piles, bundled reed.bundle ribs & woven cane mats
   ====================================================================== */

/* Helper: Sleek Toad-Men Guided Silk-Trail reed-lashed river canoe at (cx, yHull, cz) along Z */
function korGuideCanoe(F, cx, yHull, cz, len, yaw) {
  const hl = (len || 4.8) * 0.5;
  const c = Math.cos(yaw || 0), s = Math.sin(yaw || 0);
  const tr = function (lx, lz) { return [cx + lx * c + lz * s, cz - lx * s + lz * c]; };
  /* Tapered gunwale reed bundles + plank bottom + 3 thwarts */
  const pBow = tr(0, hl), pStern = tr(0, -hl);
  for (const side of [-1, 1]) {
    const pts = [];
    for (let i = 0; i <= 8; i++) {
      const t = i / 8, z = -hl + (hl * 2) * t;
      const beam = Math.sin(Math.PI * t) * 0.44;
      const lift = Math.pow(Math.abs(t - 0.5) * 2, 2.2) * 0.34;
      const w = tr(side * beam, z);
      pts.push([w[0], yHull + 0.18 + lift, w[1]]);
    }
    F.tube(pts, 0.095, KOR.reedGold[0], KF.reed, { seg: 6 });
  }
  F.box(cx, yHull + 0.04, cz, 0.62, 0.1, len * 0.72, yaw || 0, KOR.pileWood[0], KF.plank);
  for (const tz of [-hl * 0.42, 0, hl * 0.42]) {
    const w = tr(0, tz);
    F.box(w[0], yHull + 0.2, w[1], 0.72, 0.05, 0.14, yaw || 0, KOR.coinWood[0], KF.wood);
  }
  /* Bowed prow & stern liana bindings */
  F.cyl(pBow[0], yHull + 0.36, pBow[1], 0.11, 0.18, 0, KOR.liana[0], KF.lash);
  F.cyl(pStern[0], yHull + 0.36, pStern[1], 0.11, 0.18, 0, KOR.liana[0], KF.lash);
}

/* 12. kor_toad_pile_hall — Toad-Men Communal Stilt Pile-Hall & Croak-Deck */
ASSET({
  key: 'kor_toad_pile_hall',
  name: 'Toad-Men Stilt Pile-Hall & Croak-Deck',
  culture: 'korona',
  role: 'hall',
  family: 'civic',
  types: ['civic', 'dwelling-multi'],
  districts: ['toad-lake', 'K4-K5'],
  wealth: [0.4, 0.9],
  w: 10.3, d: 14.9, h: 7.4,
  variants: 2,
  variantNames: ['Five-rib bundled-reed stilt hall & croak-apron', 'Six-rib elder council pile-hall & pilot veranda'],
  variantDims: [{ w: 9.5, d: 14.5, h: 7.1 }, { w: 10.3, d: 14.9, h: 7.4 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const hw = v1 ? 4.8 : 4.4, z0 = -6.2, z1 = 3.2, deckY = 1.65;
    /* Main elevated hardwood pile deck + open front duet croak-veranda [z1 .. z1 + 2.1] */
    korPileDeck(F, -hw, hw, z0, z1 + 2.1, deckY, 4, 5, { r: 0.18 });
    /* Broad amphibious boarding ramp rising from (0, 0, z1 + 4.55) up to front veranda */
    korBoardingRamp(F, 0, z1 + (v1 ? 4.65 : 4.25), z1 + 2.1, deckY, 2.25);

    /* Woven cane-mat side & gable walls from deckY up 1.85 m, crowned by arched bundled-reed vault */
    const wallH = 1.85;
    korWalls(F, -hw + 0.35, hw - 0.35, z0 + 0.35, z1, deckY, wallH, {
      t: 0.22,
      col: KOR.caneMat[0],
      fam: KF.mat,
      trimCol: KOR.reedGold[1],
      trimFam: KF.reed,
      leafCol: KOR.reedAged[0],
      leafFam: KF.mat,
      openings: [
        /* Wide amphibious front & rear portals */
        { side: 'f', at: 0, w: 2.1, h: 1.8, leaf: false, ham: 'Hām ko, lo sōn.' },
        { side: 'b', at: 0, w: 1.65, h: 1.75, leaf: false },
        { side: 'l', kind: 'win', at: -1.8, y0: 0.65, w: 1.25, h: 0.85 },
        { side: 'l', kind: 'win', at: 1.4, y0: 0.65, w: 1.25, h: 0.85 },
        { side: 'r', kind: 'win', at: -1.8, y0: 0.65, w: 1.25, h: 0.85 },
        { side: 'r', kind: 'win', at: 1.4, y0: 0.65, w: 1.25, h: 0.85 }
      ]
    });

    /* Monumental Mudhif-inspired bundled-reed barrel vault (clear interior crown = deckY + 1.85 + 3.25 = 6.75 m!) */
    korReedVault(F, 0, deckY + wallH, (z0 + 0.35 + z1) / 2, (hw - 0.2) * 2, (z1 - z0 + 0.4), v1 ? 3.45 : 3.15, v1 ? 6 : 5);

    /* Interior clay-curbed hearth pan (safe on timber deck!) & woven reed sitting bolsters along walls */
    F.cyl(-1.55, deckY, -1.5, 0.78, 0.2, 0, KOR.lakeClay[0], KF.clay);
    korGlowCyl(F, -1.55, deckY + 0.2, -1.5, 0.44, 0.07, KOR.peat[0], KOR.emberWarm, 0.6, KF.wax);
    for (const sx of [-hw + 1.15, hw - 1.15]) {
      F.box(sx, deckY, -1.5, 0.95, 0.22, 4.8, 0, KOR.reedGold[0], KF.mat);
    }

    /* Front croak-deck acoustic gourds, reed-bundle corner posts & bioluminescent lake lanterns */
    for (const sx of [-hw + 0.3, hw - 0.3]) {
      F.cyl(sx, deckY, z1 + 1.95, 0.16, 2.35, 0, KOR.reedGold[0], KF.reed);
      korLianaWrap(F, sx, deckY + 2.05, z1 + 1.95, 0.17, 0.18);
      korLantern(F, sx * 0.72, deckY + 2.25, z1 + 1.85, 0.48, { metalFree: true, bio: true });
    }
    F.beam(-hw + 0.2, deckY + 2.38, z1 + 1.95, hw - 0.2, deckY + 2.38, z1 + 1.95, 0.16, 0.18, KOR.reedAged[0], KF.reed);
    /* Low reed balustrade flanking the ramp mouth */
    F.box(-2.85, deckY, z1 + 2.0, 2.7, 0.68, 0.14, 0, KOR.reedGold[1], KF.reed);
    F.box(2.85, deckY, z1 + 2.0, 2.7, 0.68, 0.14, 0, KOR.reedGold[1], KF.reed);
  }
});

/* 13. kor_toad_stilt_hut — Toad-Men Lakeside Reed Stilt Dwelling */
ASSET({
  key: 'kor_toad_stilt_hut',
  name: 'Toad-Men Lakeside Reed Stilt Hut',
  culture: 'korona',
  role: 'house',
  family: 'housing',
  types: ['dwelling-single'],
  districts: ['toad-lake', 'K4-K5'],
  wealth: [0.15, 0.55],
  w: 7.8, d: 9.9, h: 6.2,
  variants: 2,
  variantNames: ['Single-family woven-reed stilt hut', 'Angler stilt hut with side net-drying deck'],
  variantDims: [{ w: 7.3, d: 9.9, h: 6.0 }, { w: 7.8, d: 9.9, h: 6.2 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const hw = 3.0, z0 = -3.4, z1 = 2.0, deckY = 1.42;
    korPileDeck(F, -hw, v1 ? hw + 0.85 : hw, z0, z1 + 1.35, deckY, 3, 3, { r: 0.15 });
    korBoardingRamp(F, 0, z1 + 3.45, z1 + 1.35, deckY, 1.65);

    /* Woven cane-mat room walls + ventilated reed windows */
    const wallH = 2.28;
    korWalls(F, -hw + 0.25, hw - 0.25, z0 + 0.25, z1, deckY, wallH, {
      t: 0.18,
      col: KOR.caneMat[0],
      fam: KF.mat,
      trimCol: KOR.pileWood[0],
      trimFam: KF.timber,
      leafCol: KOR.reedGold[0],
      leafFam: KF.mat,
      openings: [
        { side: 'f', at: 0, w: 1.42, h: 2.02 },
        { side: 'l', kind: 'win', at: 0, y0: 0.85, w: 1.05, h: 0.82 },
        { side: 'r', kind: 'win', at: 0, y0: 0.85, w: 1.05, h: 0.82 }
      ]
    });

    /* Interior sleeping mat & fish-trap creel baskets */
    F.box(-1.45, deckY, -1.8, 1.35, 0.14, 1.85, 0, KOR.reedGold[0], KF.mat);
    F.cyl(1.55, deckY, -2.0, 0.34, 0.62, 0, KOR.basket[0], KF.mat);
    F.cyl(1.55, deckY, -1.1, 0.28, 0.48, 0, KOR.lakeClay[0], KF.clay);

    /* Flared reed-thatch hip roof overhanging deck & front landing stage */
    F.hipRoof(0, deckY + wallH, (z0 + z1 + 0.8) / 2, hw * 2 + 1.1, v1 ? 2.15 : 1.98, (z1 - z0) + 2.1, 0, KOR.reedGold[0], KF.thatch);
    F.rod(-1.2, deckY + wallH + (v1 ? 2.18 : 2.0), (z0 + z1 + 0.8) / 2, 1.2, deckY + wallH + (v1 ? 2.18 : 2.0), (z0 + z1 + 0.8) / 2, 0.11, KOR.reedAged[0], KF.reed);
    korLantern(F, 1.15, deckY + wallH - 0.1, z1 + 1.05, 0.46, { metalFree: true, bio: true });

    if (v1) {
      /* East side net-drying rack & woven fish-pot */
      F.cyl(hw + 0.65, deckY, -2.2, 0.06, 1.75, 0, KOR.pileWood[0], KF.timber);
      F.cyl(hw + 0.65, deckY, 1.2, 0.06, 1.75, 0, KOR.pileWood[0], KF.timber);
      korCatenary(F, [hw + 0.65, deckY + 1.65, -2.2], [hw + 0.65, deckY + 1.65, 1.2], 0.28, 0.024, KOR.liana[0], KF.rope, 6);
    }
  }
});

/* 14. kor_guide_canoe_stage — Guided Silk-Trail Canoe Slip & Pilot Stage */
ASSET({
  key: 'kor_guide_canoe_stage',
  name: 'Guided Silk-Trail Canoe Slip & Pilot Stage',
  culture: 'korona',
  job: 'shipwrighting',
  family: 'infrastructure',
  types: ['infrastructure', 'market'],
  districts: ['toad-lake', 'K4-K5'],
  wealth: [0.3, 0.8],
  w: 10.5, d: 10.9, h: 6.6,
  variants: 2,
  variantNames: ['Twin-slip covered canoe shed & pilot stage', 'Silk-convoy barge landing & tall beacon stage'],
  variantDims: [{ w: 10.5, d: 10.9, h: 6.4 }, { w: 10.5, d: 10.9, h: 6.6 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const deckY = 1.38;
    /* West walkable pile wharf [-4.8 .. -0.8, -4.8 .. +3.4] + approach ramp at +z */
    korPileDeck(F, -4.8, -0.8, -4.8, 3.4, deckY, 2, 4, { r: 0.16 });
    korBoardingRamp(F, -2.8, 5.25, 3.4, deckY, 1.85);

    /* Pilot gear cabin on back half of west wharf (walkable doorway facing +z) */
    korWalls(F, -4.55, -1.05, -4.55, -0.45, deckY, 2.25, {
      t: 0.2,
      col: KOR.caneMat[0],
      fam: KF.mat,
      trimCol: KOR.pileWood[0],
      trimFam: KF.timber,
      openings: [
        { side: 'f', at: 0, w: 1.32, h: 1.98, ham: 'Pí hām, sōn ko.' },
        { side: 'r', kind: 'win', at: 0, y0: 0.9, w: 0.95, h: 0.72 }
      ]
    });
    /* Corded silk transit parcels & carved paddles staged on wharf */
    F.box(-3.8, deckY, 1.45, 0.95, 0.48, 1.25, 0, KOR.wildSilk[0], KF.cable);
    F.rod(-1.35, deckY + 0.08, 0.6, -1.35, deckY + 1.85, 0.85, 0.035, KOR.coinWood[0], KF.wood);

    /* East wet canoe-slip bay [-0.4 .. +4.8]: grounded slipway rollers at y = 0 + twin Guide Canoes! */
    for (const px of [4.65]) {
      for (const pz of [-4.6, -1.9, 0.8, 3.4]) {
        F.cyl(px, 0, pz, 0.2, 0.12, 0, KOR.blackCrust[0], KF.blackRock);
        F.cyl(px, 0.12, pz, 0.15, deckY + 2.25, 0, KOR.pileWood[0], KF.bark);
      }
    }
    for (const px of [-0.95]) {
      for (const pz of [-4.6, -0.45, 3.3]) {
        F.cyl(px, deckY, pz, 0.14, 2.35, 0, KOR.pileWood[0], KF.bark);
      }
    }
    /* Timber slipway rollers on lakebed (y = 0) + two sleek Toad-Men guide canoes */
    for (let r = 0; r < 5; r++) {
      const rz = -3.6 + r * 1.75;
      F.box(1.9, 0, rz, 4.6, 0.16, 0.22, 0, KOR.pileWood[1], KF.timber);
    }
    korGuideCanoe(F, 0.85, 0.16, -0.6, 5.4, 0);
    korGuideCanoe(F, 3.05, 0.16, -0.3, 5.1, 0.03);

    /* Unified high bundled-reed & thatch boat-shed roof spanning wharf + twin canoe slips */
    korReedVault(F, 0.0, deckY + 2.35, -0.6, 9.8, 8.6, v1 ? 2.45 : 2.2, 5);

    /* Tall river-channel mist-lantern mast at front corner */
    const mH = v1 ? 6.25 : 5.75;
    F.cyl(-0.95, 0, 3.4, 0.16, mH, 0, KOR.pileWood[0], KF.bark);
    F.beam(-0.95, mH - 0.35, 3.4, 0.35, mH - 0.35, 3.4, 0.1, 0.12, KOR.coinWood[0], KF.timber);
    korLantern(F, 0.28, mH - 0.35, 3.4, 0.58, { metalFree: true, bio: true, r: 0.18, h: 0.48 });
  }
});

/* 15. kor_reed_fish_weir — Inner-Lake Funnel Reed Fish-Weir & Trap Platform */
ASSET({
  key: 'kor_reed_fish_weir',
  name: 'Inner-Lake Funnel Reed Fish-Weir',
  culture: 'korona',
  job: 'fishing',
  family: 'industrial',
  types: ['farm', 'infrastructure'],
  districts: ['toad-lake', 'K4-K5'],
  wealth: [0.1, 0.5],
  w: 12.1, d: 10.2, h: 4.9,
  variants: 2,
  variantNames: ['Single-chamber funnel reed fish-weir', 'Double-heart reed weir & net-tender shade'],
  variantDims: [{ w: 11.1, d: 9.9, h: 4.8 }, { w: 12.1, d: 10.2, h: 4.9 }],
  build: function (F) {
    korCentre(F);
    const v1 = F.variant === 1;
    const deckY = 1.15;

    /* Walkable watcher's pile platform at rear [-2.2 .. +2.2, -4.8 .. -1.6] + catwalk & front ramp */
    korPileDeck(F, -2.2, 2.2, -4.8, -1.6, deckY, 2, 2, { r: 0.14 });
    korPileDeck(F, -0.75, 0.75, -1.6, 2.2, deckY, 2, 2, { r: 0.12 });
    korBoardingRamp(F, 0, 4.35, 2.2, deckY, 1.45);

    /* Four-post reed-thatched watcher's sun-shade over rear platform */
    for (const sx of [-1.95, 1.95]) {
      for (const sz of [-4.55, -1.85]) {
        F.cyl(sx, deckY, sz, 0.09, 2.15, 0, KOR.pileWood[0], KF.bark);
      }
    }
    F.pyrRoof(0, deckY + 2.15, -3.2, 4.8, v1 ? 1.48 : 1.32, 3.8, 0, KOR.reedGold[0], KF.thatch);
    /* Woven conical fish-creel baskets on deck */
    F.cone(-1.35, deckY, -3.8, 0.34, 0.78, 0.2, KOR.basket[0], KF.mat);
    F.cone(1.35, deckY, -3.6, 0.3, 0.68, -0.3, KOR.reedGold[1], KF.mat);

    /* Central cylindrical woven-cane heart-trap chamber(s) grounded at y = 0 around mouth z = -0.8 */
    const traps = v1 ? [[-1.65, -0.4], [1.65, -0.4]] : [[0, -0.5]];
    for (let t = 0; t < traps.length; t++) {
      const tx = traps[t][0], tz = traps[t][1];
      const nStakes = 14, tr = 1.28;
      for (let i = 0; i < nStakes; i++) {
        const a = (i / nStakes) * Math.PI * 2;
        if (Math.sin(a) > 0.72) continue; // funnel throat gap facing +z!
        F.cyl(tx + Math.cos(a) * tr, 0, tz + Math.sin(a) * tr, 0.055, 1.58, 0, KOR.pileWood[0], KF.timber);
      }
      /* Horizontal wattled reed bands weaving the trap basket */
      for (const wy of [0.25, 0.68, 1.12]) {
        F.cyl(tx, wy, tz, tr - 0.02, 0.14, 0, KOR.reedGold[0], KF.reed);
      }
    }

    /* Two sweeping V-wing stake-and-wattled reed funnel fences extending outward toward (+-5.8, +4.8) */
    for (const sgn of [-1, 1]) {
      const xIn = sgn * (v1 ? 1.1 : 0.78), zIn = 0.35;
      const xOut = sgn * (v1 ? 5.9 : 5.4), zOut = v1 ? 4.9 : 4.5;
      const nPosts = 10;
      for (let i = 0; i <= nPosts; i++) {
        const u = i / nPosts;
        const px = xIn + (xOut - xIn) * u, pz = zIn + (zOut - zIn) * u;
        F.cyl(px, 0, pz, 0.06, 1.52 - u * 0.18, 0, KOR.pileWood[1], KF.bark);
      }
      const wLen = Math.hypot(xOut - xIn, zOut - zIn);
      const wry = Math.atan2(-(zOut - zIn), xOut - xIn);
      F.box((xIn + xOut) / 2, 0.08, (zIn + zOut) / 2, wLen, 1.12, 0.12, wry, KOR.reedGold[0], KF.reed);
      F.beam(xIn, 1.32, zIn, xOut, 1.18, zOut, 0.09, 0.09, KOR.reedAged[0], KF.reed);
    }
  }
});
