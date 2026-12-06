/* ================================================================= VOTH: modular houses, the record (VMOD)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM.
   Draws only through core/rand (KRAND), order-free per slot.
   Covers Imperial Voth procedural housing across poor, middle and rich tiers:
     poor:   shore_pile_shack, mudbrick_lean_to, tenement_stack
     middle: hlaalu_stepped_block, velothi_tower_house, canal_bridge_house, canton_courtyard
     rich:   mournhold_domed_manor, hlaalu_pagoda_tower, velothi_palazzo
   Hard Voth invariants:
     - Every flat-roofed building carries roof_life (lived-in loft or storage terrace with parapet,
       flat-framed cloth canopy or pergola, jars/crates/cistern, and navigable exterior walkRec stair/ladder).
     - Low-saturation ashen stone/basalt/marble palette; green copper or terracotta hip roofs (hipRoof on
       non-square plans, pyrRoof only on square plans); porphyry-purple and gold restricted strictly to rich.
     - Opt-in detailMix grafts allow 'chichani' and 'voth-scrap' accents while locking Voth's body. */
const VMOD = (function () {
  'use strict';
  if (typeof KRAND === 'undefined' && typeof require === 'function') {
    require('../../../../core/rand/08-core-rand.js');
  }
  const KMH = typeof KMODHOUSE !== 'undefined' ? KMODHOUSE : require('../../../../core/modhouse/10-core-modhouse.js');
  const R = typeof KRAND !== 'undefined' ? KRAND : globalThis.KRAND;
  const { u, pickW, rng, irng, r2 } = KMH;

  const ALL = ['poor', 'middle', 'rich'], MR = ['middle', 'rich'], PM = ['poor', 'middle'];

  const PARTS = {
    /* locked substyle */
    hlaalu_shore:    { slot: 'substyle', wealth: ['poor'], tris: 80, name: 'brackish shore pile vernacular' },
    canton_mud:      { slot: 'substyle', wealth: ['poor'], tris: 80, name: 'battered mudbrick canton vernacular' },
    canton_tenement: { slot: 'substyle', wealth: ['poor'], tris: 100, name: 'stepped canton tenement vernacular' },
    hlaalu_ashlar:   { slot: 'substyle', wealth: MR, tris: 140, name: 'Hlaalu coursed ashlar & timber' },
    velothi_battered:{ slot: 'substyle', wealth: MR, tris: 160, name: 'Velothi battered stone & pylons' },
    mournhold_high:  { slot: 'substyle', wealth: ['rich'], tris: 220, richOnly: true, name: 'Mournhold marble, porphyry & gilt' },

    /* locked roof forms (F.roof) */
    reed_hip:               { slot: 'roof', wealth: ['poor'], flat: false, walk: false, tris: 180, name: 'low reed-and-plank hip roof' },
    mud_parapet_terrace:    { slot: 'roof', wealth: ['poor'], flat: true, walk: true, tris: 220, name: 'mud-coped parapet roof terrace' },
    ashlar_parapet_terrace: { slot: 'roof', wealth: ALL, flat: true, walk: true, tris: 280, name: 'dressed ashlar parapet terrace' },
    velothi_ribbed_dome:    { slot: 'roof', wealth: MR, flat: false, dome: true, walk: false, tris: 520, name: 'ribbed Velothi dome & capped pylons' },
    mournhold_gilt_dome:    { slot: 'roof', wealth: ['rich'], flat: false, dome: true, walk: true, richOnly: true, tris: 780, name: 'quilted gilt/copper dome on windowed drum' },
    copper_pagoda_tiers:    { slot: 'roof', wealth: ['rich'], flat: false, pagoda: true, walk: false, richOnly: true, tris: 860, name: 'flared green-copper multi-eave pagoda roof' },

    /* locked roof_life */
    pitched_none:           { slot: 'roof_life', wealth: ALL, active: false, tris: 0, name: 'pitched or domed crown' },
    canopy_storage_terrace: { slot: 'roof_life', wealth: PM, active: true, cover: 'canopy', storage: true, tris: 320, name: 'flat-framed cloth canopy, cistern, jars & crates' },
    loft_and_canopy:        { slot: 'roof_life', wealth: ALL, active: true, loft: true, cover: 'canopy', storage: true, tris: 480, name: 'inhabited roof loft room under cloth canopy & cistern' },
    pergola_terrace:        { slot: 'roof_life', wealth: MR, active: true, loft: true, cover: 'pergola', storage: true, tris: 460, name: 'roof loft & timber pergola with amphorae & cistern' },
    rooftop_pavilion_court: { slot: 'roof_life', wealth: ['rich'], active: true, loft: true, cover: 'pergola', storage: true, richOnly: true, tris: 680, name: 'rooftop pavilion, shade canopy, cistern & braziers' },

    /* locked diamond_crest */
    timber_lintel_mark:    { slot: 'diamond_crest', wealth: ['poor'], tris: 45, name: 'carved timber Vothic diamond mark' },
    ash_stone_diamond:     { slot: 'diamond_crest', wealth: PM, tris: 85, name: 'ash-white carved stone diamond crest' },
    marble_gate_diamond:   { slot: 'diamond_crest', wealth: MR, tris: 115, name: 'ash-white marble gate diamond crest' },
    porphyry_gold_diamond: { slot: 'diamond_crest', wealth: ['rich'], richOnly: true, tris: 155, name: 'porphyry & gilt Imperial diamond crest' },

    /* doors */
    plank_door:            { slot: 'door', wealth: ['poor'], tris: 120, name: 'batten plank door' },
    ashlar_door:           { slot: 'door', wealth: PM, tris: 180, name: 'dressed ashlar jamb door' },
    pointed_velothi_door:  { slot: 'door', wealth: MR, tris: 240, name: 'stepped pointed-arch Velothi door' },
    canal_arch_portal:     { slot: 'door', wealth: ['middle'], tris: 280, name: 'waterside quay portal & arched boat bay' },
    palazzo_pointed_loggia:{ slot: 'door', wealth: ['rich'], richOnly: true, tris: 540, name: 'pointed-arch loggia portal' },

    /* windows */
    shuttered_win:       { slot: 'window', wealth: PM, tris: 95, name: 'timber-shuttered stone reveal window' },
    barred_win:          { slot: 'window', wealth: PM, tris: 105, name: 'iron-barred canton window' },
    hlaalu_sill_win:     { slot: 'window', wealth: MR, tris: 130, name: 'Hlaalu dressed-sill & shuttered window' },
    velothi_pointed_slit:{ slot: 'window', wealth: MR, tris: 155, name: 'tall pointed-head Velothi slit window' },
    mournhold_lancet:    { slot: 'window', wealth: ['rich'], richOnly: true, tris: 190, name: 'marble & porphyry pointed lancet window' },

    /* facade features */
    feat_none:          { slot: 'feature', wealth: ALL, tris: 0, name: 'plain coursed elevation' },
    laundry_rail:       { slot: 'feature', wealth: ['poor'], tris: 95, name: 'drying line & cantilevered box rail' },
    timber_balcony:     { slot: 'feature', wealth: MR, tris: 340, name: 'cantilevered Hlaalu timber balcony' },
    stone_corbel_oriel: { slot: 'feature', wealth: MR, tris: 380, name: 'corbelled Velothi stone balcony' },
    mosaic_frieze_band: { slot: 'feature', wealth: ['rich'], richOnly: true, tris: 260, name: 'porphyry & jade mosaic frieze band' },

    /* ground awnings */
    awn_none:            { slot: 'awn', wealth: ALL, proj: 0, tris: 0, name: 'no street hood' },
    patched_cloth_hood:  { slot: 'awn', wealth: ['poor'], proj: 1.05, tris: 85, name: 'flat-framed patched sailcloth hood' },
    flat_frame_hood:     { slot: 'awn', wealth: ALL, proj: 1.1, tris: 110, name: 'flat-framed Vothic cloth door hood' },
    timber_bracket_hood: { slot: 'awn', wealth: MR, proj: 1.0, tris: 130, name: 'bracketed timber & copper door hood' },

    /* threshold / yard dress */
    yard_jars_crates:       { slot: 'yard_dress', wealth: PM, tris: 110, name: 'threshold clay amphorae & crates' },
    quay_mooring_tie:       { slot: 'yard_dress', wealth: PM, tris: 135, name: 'striped quay mooring post & skiff tie' },
    velothi_ancestor_shrine:{ slot: 'yard_dress', wealth: MR, tris: 190, name: 'carved Velothi ancestor & Sun niche shrine' },
    courtyard_brazier_urns: { slot: 'yard_dress', wealth: ['rich'], richOnly: true, tris: 220, name: 'lit bronze braziers & marble urns' }
  };

  const WEALTH = {
    poor: {
      frame: [['shore_pile_shack', 4], ['mudbrick_lean_to', 4], ['tenement_stack', 4]],
      stoneTone: [['stone_poor', 5], ['basalt_ash', 2], ['mud_ash', 4]],
      roofTone: [['reed_olive', 4], ['terracotta', 3]],
      win: [['shuttered_win', 5], ['barred_win', 4]],
      door: [['plank_door', 5], ['ashlar_door', 3]],
      awn: [['awn_none', 4], ['patched_cloth_hood', 4], ['flat_frame_hood', 2]],
      yard: [['yard_jars_crates', 5], ['quay_mooring_tie', 3]]
    },
    middle: {
      frame: [['hlaalu_stepped_block', 4], ['velothi_tower_house', 3], ['canal_bridge_house', 3], ['canton_courtyard', 3]],
      stoneTone: [['ash_stone', 6], ['basalt_ash', 2], ['pale_ash', 3]],
      roofTone: [['green_copper', 5], ['terracotta', 3], ['ash_bronze', 3]],
      win: [['hlaalu_sill_win', 5], ['velothi_pointed_slit', 4], ['shuttered_win', 2]],
      door: [['pointed_velothi_door', 5], ['ashlar_door', 4]],
      awn: [['awn_none', 3], ['flat_frame_hood', 4], ['timber_bracket_hood', 4]],
      yard: [['yard_jars_crates', 4], ['velothi_ancestor_shrine', 4], ['quay_mooring_tie', 2]]
    },
    rich: {
      frame: [['mournhold_domed_manor', 4], ['hlaalu_pagoda_tower', 4], ['velothi_palazzo', 4]],
      stoneTone: [['marble_ash', 5], ['ash_stone', 4], ['basalt_marble', 3]],
      roofTone: [['green_copper', 5], ['gilt_bronze', 5]],
      win: [['mournhold_lancet', 6], ['velothi_pointed_slit', 4], ['hlaalu_sill_win', 2]],
      door: [['palazzo_pointed_loggia', 5], ['pointed_velothi_door', 4]],
      awn: [['awn_none', 5], ['timber_bracket_hood', 4], ['flat_frame_hood', 2]],
      yard: [['courtyard_brazier_urns', 6], ['velothi_ancestor_shrine', 4]]
    }
  };

  const CAP = { poor: 8500, middle: 16000, rich: 28000 };
  const FRAME_TRIS = { poor: 520, middle: 950, rich: 1650 };

  function roofShapeFor(w, d) {
    return Math.abs(w - d) > 0.05 ? 'hipRoof' : 'pyrRoof';
  }

  /* ---------------------------------------------------------------- procedural massing (frameOf) */
  function frameOf(seed, wealth, kind0) {
    const M = WEALTH[wealth];
    const kind = kind0 == null ? pickW(seed, 'frame', M.frame) : kind0;
    const stairSide = u(seed, 'stairSide', 1) < 0.5 ? -1 : 1;
    const F = {
      kind,
      stairSide,
      storeys: 1,
      flatRoof: false,
      roofAccess: 'none',
      roofShapes: [],
      plinth: 0.35
    };
    let lot = { w: 12, d: 12 };

    if (kind === 'shore_pile_shack') {
      const W = r2(rng(seed, 'W', 5.4, 6.4));
      const D = r2(rng(seed, 'D', 4.3, 4.9)); /* W - D >= 0.5 -> true hipRoof */
      const H = r2(rng(seed, 'H', 2.85, 3.25));
      const deckY = r2(rng(seed, 'deckY', 1.45, 1.85));
      const deckFront = r2(rng(seed, 'deckF', 1.45, 1.85));
      const deckSide = r2(rng(seed, 'deckS', 0.65, 0.95));
      const roofOver = 0.45;
      const rW = r2(W + roofOver * 2), rD = r2(D + roofOver * 2);
      const roofH = r2(rng(seed, 'roofH', 1.25, 1.55));
      F.storeys = 1; F.plinth = 0;
      F.W = W; F.D = D; F.H = H;
      F.deckY = deckY; F.deckFront = deckFront; F.deckSide = deckSide;
      F.deckW = r2(W + deckSide * 2); F.deckD = r2(D + deckFront + 0.45);
      F.roofOver = roofOver; F.roofH = roofH;
      F.flatRoof = false; F.roofAccess = 'ladder';
      F.roofShapes.push({ shape: roofShapeFor(rW, rD), w: rW, d: rD });
      lot = { w: 10, d: 10 };
    } else if (kind === 'mudbrick_lean_to') {
      const W = r2(rng(seed, 'W', 5.6, 6.6));
      const D = r2(rng(seed, 'D', 4.8, 5.8));
      const H = r2(rng(seed, 'H', 3.15, 3.55));
      const leanW = r2(rng(seed, 'lW', 2.35, 2.85));
      const leanD = r2(D * rng(seed, 'lDf', 0.68, 0.82));
      const leanH = r2(rng(seed, 'lH', 2.25, 2.55));
      const hasLoft = u(seed, 'hasLoft', 2) < 0.55;
      F.storeys = 1; F.plinth = 0.32;
      F.W = W; F.D = D; F.H = H;
      F.leanW = leanW; F.leanD = leanD; F.leanH = leanH;
      F.parapetH = 0.62;
      F.loft = hasLoft ? { w: r2(W * 0.46), d: r2(D * 0.46), h: 2.15 } : null;
      F.canopyH = 2.25;
      F.flatRoof = true; F.roofAccess = 'ladder';
      F.roofShapes.push({ shape: 'flat', w: W, d: D });
      lot = { w: 12, d: 10 };
    } else if (kind === 'tenement_stack') {
      const storeys = u(seed, 'st', 3) < 0.55 ? 3 : 2;
      const W = r2(rng(seed, 'W', 5.4, 6.3));
      const D = r2(rng(seed, 'D', 7.0, 8.2));
      const fh = r2(rng(seed, 'fh', 2.95, 3.2));
      const H = r2(0.42 + storeys * fh);
      F.storeys = storeys; F.plinth = 0.42; F.fh = fh;
      F.W = W; F.D = D; F.H = H;
      F.stepIn = r2(rng(seed, 'stepIn', 0.24, 0.42));
      F.parapetH = 0.75; F.stairW = 1.05;
      F.loft = { w: r2(Math.min(3.4, W * 0.56)), d: r2(Math.min(3.2, D * 0.44)), h: 2.35 };
      F.canopyH = 2.25;
      F.flatRoof = true; F.roofAccess = 'stair';
      F.roofShapes.push({ shape: 'flat', w: W, d: D });
      lot = { w: 11, d: 12 };
    } else if (kind === 'hlaalu_stepped_block') {
      const storeys = u(seed, 'st', 3) < 0.45 ? 3 : 2;
      const W = r2(rng(seed, 'W', 7.2, 8.6));
      const D = r2(rng(seed, 'D', 6.4, 7.6));
      const fh = r2(rng(seed, 'fh', 3.05, 3.3));
      const H = r2(0.45 + storeys * fh);
      const secW = r2(rng(seed, 'sW', 3.4, 4.3));
      const secD = r2(D * rng(seed, 'sDf', 0.68, 0.84));
      const secH = r2(0.45 + (storeys - 1) * fh + rng(seed, 'sHd', -0.2, 0.35));
      F.storeys = storeys; F.plinth = 0.45; F.fh = fh;
      F.W = W; F.D = D; F.H = H;
      F.secW = secW; F.secD = secD; F.secH = secH;
      F.parapetH = 0.82; F.stairW = 1.12; F.balProj = 1.18;
      F.loft = { w: r2(Math.min(4.0, W * 0.5)), d: r2(Math.min(3.4, D * 0.46)), h: 2.45 };
      F.canopyH = 2.35;
      F.flatRoof = true; F.roofAccess = 'stair';
      F.roofShapes.push({ shape: 'flat', w: W, d: D }, { shape: 'flat', w: secW, d: secD });
      lot = { w: 16, d: 13 };
    } else if (kind === 'velothi_tower_house') {
      const r0 = r2(rng(seed, 'r0', 3.05, 3.45));
      const r1 = r2(r0 - rng(seed, 'tap', 0.42, 0.58));
      const TH = r2(rng(seed, 'TH', 9.4, 11.0));
      const wingW = r2(rng(seed, 'wW', 3.8, 4.4));
      const wingD = r2(rng(seed, 'wD', 4.6, 5.4));
      const wingH = r2(rng(seed, 'wH', 3.8, 4.35));
      const domeR = r2(r1 * 0.68), domeH = r2(domeR * 0.92), drumH = 0.85, finH = 0.85;
      F.storeys = 3; F.plinth = 0.5;
      F.r0 = r0; F.r1 = r1; F.TH = TH;
      F.W = r2(r0 * 2); F.D = r2(r0 * 2); F.H = TH;
      F.wingW = wingW; F.wingD = wingD; F.wingH = wingH;
      F.pylonH = 1.45; F.capH = 0.75;
      F.drumH = drumH; F.domeR = domeR; F.domeH = domeH; F.finH = finH;
      F.stairW = 1.1; F.canopyH = 2.25;
      /* tower carries dome; side wing carries lived-in flat terrace + stair */
      F.flatRoof = false; F.hasWingTerrace = true; F.roofAccess = 'stair';
      F.roofShapes.push({ shape: 'dome', w: r2(domeR * 2), d: r2(domeR * 2) }, { shape: 'flat', w: wingW, d: wingD });
      lot = { w: 15, d: 12 };
    } else if (kind === 'canal_bridge_house') {
      const W = r2(rng(seed, 'W', 7.6, 8.8));
      const D = r2(rng(seed, 'D', 6.6, 7.6));
      const quayH = r2(rng(seed, 'qH', 2.35, 2.65));
      const upperSt = u(seed, 'uSt', 3) < 0.4 ? 2 : 1;
      const fh = 3.05;
      const H = r2(quayH + upperSt * fh);
      F.storeys = 1 + upperSt; F.plinth = 0; F.quayH = quayH; F.fh = fh;
      F.W = W; F.D = D; F.H = H;
      F.archW = r2(rng(seed, 'aW', 2.8, 3.3));
      F.quayProj = 1.55; F.balProj = 1.15; F.stairW = 1.05; F.parapetH = 0.8;
      F.loft = { w: r2(W * 0.46), d: r2(D * 0.44), h: 2.4 };
      F.canopyH = 2.3;
      F.flatRoof = true; F.roofAccess = 'stair';
      F.roofShapes.push({ shape: 'flat', w: W, d: D });
      lot = { w: 14, d: 13 };
    } else if (kind === 'canton_courtyard') {
      const uShape = u(seed, 'uShape', 2) < 0.5;
      const W = r2(rng(seed, 'W', 8.8, 10.2));
      const mainD = r2(rng(seed, 'mD', 5.2, 6.0));
      const yardD = r2(rng(seed, 'yD', 4.4, 5.2));
      const D = r2(mainD + yardD);
      const fh = 3.05, H = r2(0.42 + 2 * fh);
      const wingW = r2(rng(seed, 'wW', 3.1, 3.6));
      const wingH = r2(0.42 + fh);
      F.storeys = 2; F.plinth = 0.42; F.fh = fh;
      F.W = W; F.D = D; F.mainD = mainD; F.yardD = yardD; F.H = H;
      F.uShape = uShape; F.wingW = wingW; F.wingH = wingH; F.wallH = 2.35;
      F.parapetH = 0.8; F.stairW = 1.05;
      F.loft = { w: r2(W * 0.42), d: r2(mainD * 0.56), h: 2.35 };
      F.canopyH = 2.3;
      F.flatRoof = true; F.roofAccess = 'stair';
      F.roofShapes.push({ shape: 'flat', w: W, d: mainD });
      lot = { w: 14, d: 14 };
    } else if (kind === 'mournhold_domed_manor') {
      const W = r2(rng(seed, 'W', 11.2, 12.8));
      const D = r2(rng(seed, 'D', 9.6, 11.0));
      const H = r2(rng(seed, 'H', 5.4, 6.2));
      const podW = r2(W * 0.72), podD = r2(D * 0.72), podH = 2.4;
      const drumR = r2(Math.min(podW, podD) * 0.38), drumH = 1.55;
      const domeR = r2(drumR * 1.04), domeH = r2(domeR * 0.96), finH = 1.35;
      F.storeys = 2; F.plinth = 0.55;
      F.W = W; F.D = D; F.H = H;
      F.podW = podW; F.podD = podD; F.podH = podH;
      F.drumR = drumR; F.drumH = drumH; F.domeR = domeR; F.domeH = domeH; F.finH = finH;
      F.parapetH = 0.88; F.stairW = 1.25; F.stoopProj = 1.35;
      F.flatRoof = false; F.hasParapetWalk = true; F.roofAccess = 'stair';
      F.roofShapes.push({ shape: 'dome', w: r2(domeR * 2), d: r2(domeR * 2) });
      lot = { w: 18, d: 16 };
    } else if (kind === 'hlaalu_pagoda_tower') {
      const storeys = 3;
      const W0 = r2(rng(seed, 'W0', 10.2, 11.6));
      const D0 = r2(rng(seed, 'D0', 8.4, 9.6)); /* W0 - D0 >= 0.6 -> hipRoof */
      const tiers = [
        { w: W0, d: D0, h: 3.9, over: 0.95, roofH: 1.65 },
        { w: r2(W0 * 0.74), d: r2(D0 * 0.74), h: 3.4, over: 0.9, roofH: 1.55 },
        { w: r2(W0 * 0.52), d: r2(D0 * 0.52), h: 3.0, over: 0.85, roofH: 2.35 }
      ];
      for (const t of tiers) {
        const ew = r2(t.w + t.over * 2), ed = r2(t.d + t.over * 2);
        t.eaveW = ew; t.eaveD = ed;
        t.shape = roofShapeFor(ew, ed);
        F.roofShapes.push({ shape: t.shape, w: ew, d: ed });
      }
      F.storeys = storeys; F.plinth = 0.55;
      F.W = W0; F.D = D0; F.H = r2(0.55 + tiers[0].h + tiers[1].h + tiers[2].h);
      F.tiers = tiers; F.finH = 1.15; F.stoopProj = 1.25; F.buttOut = 0.55; F.stairW = 1.15;
      F.flatRoof = false; F.roofAccess = 'stair';
      lot = { w: 16, d: 15 };
    } else {
      /* velothi_palazzo */
      const W = r2(rng(seed, 'W', 11.8, 13.4));
      const D = r2(rng(seed, 'D', 9.2, 10.6));
      const fh = r2(rng(seed, 'fh', 3.45, 3.75));
      const H = r2(0.55 + 2 * fh);
      const pylonR = 0.95, pylonH = r2(H + 1.85), capH = 1.35;
      const pavW = r2(rng(seed, 'pW', 4.4, 5.2)), pavD = r2(rng(seed, 'pD', 3.4, 3.9));
      const pavH = 2.55, pavOver = 0.45, pavRoofH = 1.35;
      const prW = r2(pavW + pavOver * 2), prD = r2(pavD + pavOver * 2);
      F.storeys = 2; F.plinth = 0.55; F.fh = fh;
      F.W = W; F.D = D; F.H = H;
      F.pylonR = pylonR; F.pylonH = pylonH; F.capH = capH;
      F.pavW = pavW; F.pavD = pavD; F.pavH = pavH; F.pavOver = pavOver; F.pavRoofH = pavRoofH;
      F.pavShape = roofShapeFor(prW, prD);
      F.parapetH = 0.88; F.stairW = 1.25; F.stoopProj = 1.35; F.canopyH = 2.4;
      F.flatRoof = true; F.roofAccess = 'stair';
      F.roofShapes.push({ shape: 'flat', w: W, d: D }, { shape: F.pavShape, w: prW, d: prD });
      lot = { w: 18, d: 16 };
    }
    return { lot, frame: F };
  }

  /* ---------------------------------------------------------------- style & slots */
  function styleOf(seed, wealth, F) {
    const M = WEALTH[wealth];
    const S = {
      stoneTone: pickW(seed, 'stoneTone', M.stoneTone),
      roofTone: pickW(seed, 'roofTone', M.roofTone),
      clothIdx: irng(seed, 'clothIdx', 0, 3),
      bannerIdx: irng(seed, 'bannerIdx', 0, 5),
      porphyry: wealth === 'rich',
      goldTrim: wealth === 'rich',
      jadeBand: wealth === 'rich' && u(seed, 'jadeBand', 4) < 0.75,
      lit: wealth === 'rich' || (wealth === 'middle' && u(seed, 'midLit', 5) < 0.45)
    };
    return S;
  }

  function fill(seed, wealth, F) {
    const M = WEALTH[wealth];
    const slots = {};
    /* locked architectural identity slots */
    if (F.kind === 'shore_pile_shack') {
      slots.substyle = 'hlaalu_shore';
      slots['F.roof'] = 'reed_hip';
      slots.roof_life = 'pitched_none';
      slots.diamond_crest = 'timber_lintel_mark';
    } else if (F.kind === 'mudbrick_lean_to') {
      slots.substyle = 'canton_mud';
      slots['F.roof'] = 'mud_parapet_terrace';
      slots.roof_life = F.loft ? 'loft_and_canopy' : 'canopy_storage_terrace';
      slots.diamond_crest = u(R.child(seed, 'crest'), 'c', 1) < 0.5 ? 'timber_lintel_mark' : 'ash_stone_diamond';
    } else if (F.kind === 'tenement_stack') {
      slots.substyle = 'canton_tenement';
      slots['F.roof'] = 'ashlar_parapet_terrace';
      slots.roof_life = 'loft_and_canopy';
      slots.diamond_crest = 'ash_stone_diamond';
    } else if (F.kind === 'hlaalu_stepped_block') {
      slots.substyle = 'hlaalu_ashlar';
      slots['F.roof'] = 'ashlar_parapet_terrace';
      slots.roof_life = u(R.child(seed, 'rl'), 'r', 1) < 0.55 ? 'loft_and_canopy' : 'pergola_terrace';
      slots.diamond_crest = 'ash_stone_diamond';
    } else if (F.kind === 'velothi_tower_house') {
      slots.substyle = 'velothi_battered';
      slots['F.roof'] = 'velothi_ribbed_dome';
      slots.roof_life = 'canopy_storage_terrace';
      slots.diamond_crest = 'marble_gate_diamond';
    } else if (F.kind === 'canal_bridge_house') {
      slots.substyle = 'hlaalu_ashlar';
      slots['F.roof'] = 'ashlar_parapet_terrace';
      slots.roof_life = u(R.child(seed, 'rl'), 'r', 1) < 0.5 ? 'loft_and_canopy' : 'pergola_terrace';
      slots.diamond_crest = 'ash_stone_diamond';
    } else if (F.kind === 'canton_courtyard') {
      slots.substyle = 'hlaalu_ashlar';
      slots['F.roof'] = 'ashlar_parapet_terrace';
      slots.roof_life = 'pergola_terrace';
      slots.diamond_crest = 'marble_gate_diamond';
    } else if (F.kind === 'mournhold_domed_manor') {
      slots.substyle = 'mournhold_high';
      slots['F.roof'] = 'mournhold_gilt_dome';
      slots.roof_life = 'pitched_none';
      slots.diamond_crest = 'porphyry_gold_diamond';
    } else if (F.kind === 'hlaalu_pagoda_tower') {
      slots.substyle = 'hlaalu_ashlar';
      slots['F.roof'] = 'copper_pagoda_tiers';
      slots.roof_life = 'pitched_none';
      slots.diamond_crest = 'porphyry_gold_diamond';
    } else {
      slots.substyle = 'mournhold_high';
      slots['F.roof'] = 'ashlar_parapet_terrace';
      slots.roof_life = 'rooftop_pavilion_court';
      slots.diamond_crest = 'porphyry_gold_diamond';
    }

    /* order-free slot draws via KRAND.child */
    slots['F.door'] = F.kind === 'canal_bridge_house' ? 'canal_arch_portal'
      : F.kind === 'velothi_palazzo' ? 'palazzo_pointed_loggia'
      : pickW(R.child(seed, 'F.door'), 'part', M.door);
    slots['F.win.0'] = pickW(R.child(seed, 'F.win.0'), 'part', M.win);
    if (F.storeys > 1) slots['F.win.1'] = pickW(R.child(seed, 'F.win.1'), 'part', M.win);
    slots['S.win'] = pickW(R.child(seed, 'S.win'), 'part', M.win);

    if (wealth === 'poor') {
      slots['F.feature'] = F.kind === 'tenement_stack' ? 'laundry_rail' : 'feat_none';
    } else if (wealth === 'middle') {
      slots['F.feature'] = (F.kind === 'hlaalu_stepped_block' || F.kind === 'canal_bridge_house') ? 'timber_balcony'
        : F.kind === 'velothi_tower_house' ? 'stone_corbel_oriel' : 'feat_none';
    } else {
      slots['F.feature'] = 'mosaic_frieze_band';
    }

    slots['F.awn'] = (F.kind === 'velothi_palazzo' || F.kind === 'hlaalu_pagoda_tower')
      ? 'awn_none' : pickW(R.child(seed, 'F.awn'), 'part', M.awn);
    slots['Y.dress'] = F.kind === 'shore_pile_shack' ? 'quay_mooring_tie'
      : F.kind === 'canton_courtyard' ? 'velothi_ancestor_shrine'
      : pickW(R.child(seed, 'Y.dress'), 'part', M.yard);

    return slots;
  }

  /* ---------------------------------------------------------------- exact analytical bounds (needOf) */
  function needOf(H) {
    const F = H.frame, sgn = F.stairSide;
    let x0 = -F.W / 2, x1 = F.W / 2, z0 = -F.D / 2, z1 = F.D / 2, y1 = F.H;
    const awnP = H.slots['F.awn'] && PARTS[H.slots['F.awn']] ? PARTS[H.slots['F.awn']].proj : 0;
    const graftAwn = H.grafts && H.grafts['G.awning'] ? 1.15 : 0;
    const frontHood = Math.max(awnP, graftAwn);

    if (F.kind === 'shore_pile_shack') {
      const rhw = F.W / 2 + F.roofOver, rhd = F.D / 2 + F.roofOver;
      const dZ0 = -F.D / 2 - 0.45, dZ1 = F.D / 2 + F.deckFront;
      x0 = Math.min(-F.deckW / 2, -rhw) - 0.12;
      x1 = Math.max(F.deckW / 2, rhw) + 0.12;
      z0 = Math.min(dZ0, -rhd);
      z1 = Math.max(dZ1 + 0.36, rhd);
      y1 = F.deckY + F.H + F.roofH + 0.55;
    } else if (F.kind === 'mudbrick_lean_to') {
      const pad = 0.24;
      x0 = -F.W / 2 - pad; x1 = F.W / 2 + pad;
      if (sgn > 0) { x1 = F.W / 2 + 0.42; x0 = -F.W / 2 - F.leanW - 0.12; }
      else { x0 = -F.W / 2 - 0.42; x1 = F.W / 2 + F.leanW + 0.12; }
      z0 = -F.D / 2 - pad;
      z1 = F.D / 2 + Math.max(0.82, frontHood);
      const loftTop = F.loft ? (F.H + F.loft.h + 0.52) : 0;
      y1 = Math.max(F.H + F.canopyH + 0.12, loftTop, F.H + 0.85);
    } else if (F.kind === 'tenement_stack') {
      const pad = 0.32;
      x0 = -F.W / 2 - pad; x1 = F.W / 2 + pad;
      if (sgn > 0) x1 = F.W / 2 + F.stairW + 0.28; else x0 = -F.W / 2 - F.stairW - 0.28;
      z0 = -F.D / 2 - pad;
      z1 = F.D / 2 + Math.max(0.95, frontHood);
      y1 = F.H + F.loft.h + 0.65;
    } else if (F.kind === 'hlaalu_stepped_block') {
      const pad = 0.36;
      x0 = -F.W / 2 - pad; x1 = F.W / 2 + pad;
      if (sgn > 0) { x1 = F.W / 2 + F.stairW + 0.3; x0 = -F.W / 2 - F.secW - 0.25; }
      else { x0 = -F.W / 2 - F.stairW - 0.3; x1 = F.W / 2 + F.secW + 0.25; }
      z0 = -F.D / 2 - pad;
      z1 = F.D / 2 + Math.max(F.balProj + 0.18, frontHood, 0.9);
      y1 = F.H + F.loft.h + 0.75;
    } else if (F.kind === 'velothi_tower_house') {
      const baseHW = F.r0 + 0.28;
      x0 = -baseHW; x1 = baseHW;
      const wSpan = F.r0 + F.wingW - 0.35 + F.stairW + 0.16;
      if (sgn > 0) x1 = wSpan; else x0 = -wSpan;
      z0 = -baseHW - 0.08;
      z1 = Math.max(baseHW + 0.55, F.wingD / 2 + 0.45, baseHW + frontHood);
      y1 = F.TH + 0.35 + F.drumH + F.domeH + F.finH;
    } else if (F.kind === 'canal_bridge_house') {
      const pad = 0.32;
      x0 = -F.W / 2 - pad; x1 = F.W / 2 + pad;
      if (sgn > 0) x1 = F.W / 2 + F.stairW + 0.28; else x0 = -F.W / 2 - F.stairW - 0.28;
      z0 = -F.D / 2 - 0.45;
      z1 = F.D / 2 + Math.max(F.quayProj, F.balProj + 0.15, frontHood);
      y1 = F.H + F.loft.h + 0.7;
    } else if (F.kind === 'canton_courtyard') {
      const pad = 0.35;
      x0 = -F.W / 2 - pad; x1 = F.W / 2 + pad;
      z0 = -F.D / 2 - pad; z1 = F.D / 2 + 0.75;
      y1 = F.H + F.loft.h + 0.7;
    } else if (F.kind === 'mournhold_domed_manor') {
      const pad = 0.45;
      x0 = -F.W / 2 - pad; x1 = F.W / 2 + pad;
      if (sgn > 0) x1 = F.W / 2 + F.stairW + 0.32; else x0 = -F.W / 2 - F.stairW - 0.32;
      z0 = -F.D / 2 - pad;
      z1 = F.D / 2 + Math.max(F.stoopProj, frontHood);
      y1 = F.H + F.podH + F.drumH + F.domeH + F.finH;
    } else if (F.kind === 'hlaalu_pagoda_tower') {
      const t0 = F.tiers[0];
      x0 = -Math.max(t0.eaveW / 2, F.W / 2 + F.buttOut);
      x1 = Math.max(t0.eaveW / 2, F.W / 2 + F.buttOut);
      z0 = -Math.max(t0.eaveD / 2, F.D / 2 + 0.45);
      z1 = Math.max(t0.eaveD / 2, F.D / 2 + F.stoopProj);
      y1 = F.H + F.tiers[2].roofH + F.finH;
    } else {
      /* velothi_palazzo */
      const pad = 0.48;
      x0 = -F.W / 2 - pad; x1 = F.W / 2 + pad;
      if (sgn > 0) x1 = F.W / 2 + F.stairW + 0.32; else x0 = -F.W / 2 - F.stairW - 0.32;
      z0 = -F.D / 2 - pad;
      z1 = F.D / 2 + Math.max(F.stoopProj, F.pylonR * 0.6 + 0.45);
      y1 = Math.max(F.pylonH + F.capH + 0.45, F.H + F.pavH + F.pavRoofH + 0.65);
    }

    if (H.grafts && H.grafts['G.parapet_accent'] === 'chichani:amalaka_sun_finial') {
      y1 = Math.max(y1, F.H + 1.85);
    }

    return {
      w: r2(x1 - x0),
      d: r2(z1 - z0),
      h: r2(y1),
      cx: r2((x0 + x1) / 2),
      cz: r2((z0 + z1) / 2),
      front: r2(z1)
    };
  }

  const extraTris = H => (H.style && H.style.porphyry ? 240 : 0) + (H.frame.hasWingTerrace ? 260 : 0);

  /* ---------------------------------------------------------------- Hard Voth Rules */
  const ASHEN_TONES = ['stone_poor', 'basalt_ash', 'mud_ash', 'ash_stone', 'pale_ash', 'marble_ash', 'basalt_marble'];
  const ROOF_TONES = ['reed_olive', 'terracotta', 'green_copper', 'ash_bronze', 'gilt_bronze'];

  const RULES = {
    'parts & wealth menus valid': function (H) {
      const bad = [];
      for (const sl of Object.keys(H.slots)) {
        const pid = H.slots[sl], P = PARTS[pid];
        if (!P) { bad.push(sl + ': unknown part ' + pid); continue; }
        if (P.wealth.indexOf(H.wealth) < 0) bad.push(sl + ': ' + pid + ' disallowed for ' + H.wealth);
        if (P.richOnly && H.wealth !== 'rich') bad.push(sl + ': rich-only part ' + pid + ' on ' + H.wealth);
      }
      if (!H.slots['F.door'] || !PARTS[H.slots['F.door']] || PARTS[H.slots['F.door']].slot !== 'door') {
        bad.push('missing primary entry door');
      }
      return bad;
    },
    'flat roofs carry roof_life & navigable walkRec access': function (H) {
      const bad = [], F = H.frame;
      const rf = PARTS[H.slots['F.roof']], rl = PARTS[H.slots.roof_life];
      if (F.flatRoof || (rf && rf.flat)) {
        if (!rl || !rl.active) bad.push('flat roof missing active roof_life');
        if (!rl || !rl.cover) bad.push('flat roof missing shade canopy or pergola');
        if (!rl || !rl.storage) bad.push('flat roof missing jars/crates/cistern storage');
        if (!rf || !rf.walk) bad.push('flat roof missing walkable parapet');
        if (F.roofAccess !== 'stair' && F.roofAccess !== 'ladder') {
          bad.push('flat roof missing navigable walkRec stair or ladder: ' + F.roofAccess);
        }
      }
      return bad;
    },
    'hipRoof on non-square plans, pyrRoof only on square plans': function (H) {
      const bad = [], shapes = H.frame && H.frame.roofShapes ? H.frame.roofShapes : [];
      for (const rs of shapes) {
        const nonSq = Math.abs(rs.w - rs.d) > 0.05;
        if (rs.shape === 'pyrRoof' && nonSq) bad.push('pyrRoof used on non-square plan ' + rs.w + 'x' + rs.d);
        if (rs.shape === 'hipRoof' && !nonSq) bad.push('hipRoof used on square plan ' + rs.w + 'x' + rs.d);
      }
      return bad;
    },
    'ashen palette & porphyry/gold restricted to rich': function (H) {
      const bad = [], S = H.style || {};
      if (ASHEN_TONES.indexOf(S.stoneTone) < 0) bad.push('non-ashen stoneTone: ' + S.stoneTone);
      if (ROOF_TONES.indexOf(S.roofTone) < 0) bad.push('disallowed roofTone: ' + S.roofTone);
      if (H.wealth !== 'rich') {
        if (S.porphyry) bad.push('porphyry restricted to rich, found on ' + H.wealth);
        if (S.goldTrim) bad.push('goldTrim restricted to rich, found on ' + H.wealth);
        if (S.roofTone === 'gilt_bronze') bad.push('gilt_bronze dome restricted to rich');
      }
      return bad;
    },
    'locked Voth structural slots present': function (H) {
      const bad = [];
      for (const req of ['F.roof', 'substyle', 'roof_life', 'diamond_crest']) {
        if (!H.slots[req]) bad.push('missing locked slot ' + req);
      }
      return bad;
    },
    'under triangle cap': function (H) {
      return H.tris <= CAP[H.wealth] ? [] : ['tris ' + H.tris + ' > cap ' + CAP[H.wealth]];
    }
  };

  return KMH.create({
    name: 'VMOD',
    idPrefix: 'vmod-',
    kitId: 'voth',
    defaultWealth: 'middle',
    lockedSlots: ['frame', 'F.roof', 'substyle', 'roof_life', 'diamond_crest'],
    graftSlots: {
      'G.door_trim':      { category: 'door_trim',      allowDonors: ['chichani', 'voth-scrap'], forbidTags: ['colonial', 'floral', 'brutalist'] },
      'G.window_grill':   { category: 'window_grill',   allowDonors: ['chichani'],               forbidTags: ['colonial', 'industrial'] },
      'G.parapet_accent': { category: 'parapet_accent', allowDonors: ['chichani'],               forbidTags: ['colonial', 'floral'] },
      'G.yard_dress':     { category: 'yard_dress',     allowDonors: ['chichani', 'voth-scrap'], forbidTags: ['floral'] },
      'G.awning':         { category: 'awning',         allowDonors: ['voth-scrap'],             forbidTags: ['colonial', 'monsoon'] }
    },
    parts: PARTS,
    wealth: WEALTH,
    cap: CAP,
    frameTris: FRAME_TRIS,
    frameOf,
    styleOf,
    fill,
    needOf,
    extraTris,
    rules: RULES
  });
})();
if (typeof module !== 'undefined') module.exports = VMOD;
