/* ================================================================= SCRAP VOTH: modular houses, the record (VSMOD)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM.
   Draws only through core/rand (KRAND), order-free per slot.
   Obeys PLAN-SCRAP.md: the Dunmer/Vothic body stays in charge, and Ancient salvage takes over ONLY
   homologous Vothic architectural forms:
     - tankDome ribbed tank-head domes for Velothi domes
     - carapace overlapping olive-verdigris hull-plate shells with blackened girder ribs for Redoran shells
     - lapped verdigris hull panels with bronze seam strips for Hlaalu green-copper hip roofs
     - weathered ash-white Ancient panel courses on UPPER storeys only over stone/basalt masonry base
     - blackened I-girder flying buttresses, bronze-framed slit glass, cable-under-bronze rails,
       and bronze-framed Ancient panel diamonds.
   Supports opt-in detailMix from 'voth' and 'iziz-vernacular' for Hook's Sun Canton. */
const VSMOD = (function () {
  'use strict';
  if (typeof KRAND === 'undefined' && typeof require === 'function') {
    require('../../../../core/rand/08-core-rand.js');
  }
  const KMH = typeof KMODHOUSE !== 'undefined' ? KMODHOUSE : require('../../../../core/modhouse/10-core-modhouse.js');
  const R = typeof KRAND !== 'undefined' ? KRAND : globalThis.KRAND;
  const { u, pickW, rng, irng, r2 } = KMH;

  const ALL = ['poor', 'middle', 'rich'], MR = ['middle', 'rich'], PM = ['poor', 'middle'];

  const PARTS = {
    /* locked homologous_scrap form */
    tank_cylinder_salvage: { slot: 'homologous_scrap', wealth: ['poor', 'rich'], homologous: true, tris: 260, name: 'stood-up banded Ancient fuel tank' },
    carapace_hull_shell:   { slot: 'homologous_scrap', wealth: ['poor', 'rich'], homologous: true, tris: 420, name: 'overlapping verdigris hull-plate Redoran carapace' },
    container_ashlar_bays: { slot: 'homologous_scrap', wealth: ['poor'], homologous: true, tris: 240, name: 'corrugated container cells in ashlar jambs' },
    tank_head_dome:        { slot: 'homologous_scrap', wealth: MR, homologous: true, tris: 480, name: 'girder-ribbed Ancient tank-head Velothi dome' },
    verd_hull_hip:         { slot: 'homologous_scrap', wealth: ['middle'], homologous: true, tris: 360, name: 'lapped verdigris hull-panel hip roof' },
    girder_flying_buttress:{ slot: 'homologous_scrap', wealth: MR, homologous: true, tris: 440, name: 'blackened I-girder flying buttresses & H-piles' },

    /* locked panel_zone (upper panels only over stone/basalt base!) */
    masonry_only_low:      { slot: 'panel_zone', wealth: ['poor'], upperOnly: true, groundPanels: false, tris: 0, name: 'basalt & battered mudbrick dwarf walls' },
    salvage_body_basalt:   { slot: 'panel_zone', wealth: ['poor'], upperOnly: true, groundPanels: false, tris: 80, name: 'salvage tank/container on basalt plinth & ashlar jambs' },
    upper_panels_over_base:{ slot: 'panel_zone', wealth: MR, upperOnly: true, groundPanels: false, tris: 220, name: 'upper-storey Ancient panel courses over stone/basalt base' },

    /* locked rooflines (F.roof) */
    tank_and_terrace_roof: { slot: 'roof', wealth: ['poor'], flat: true, walk: true, tris: 280, name: 'ribbed tank dome + mud lean-to terrace' },
    carapace_shell_roof:   { slot: 'roof', wealth: ['poor', 'rich'], flat: false, walk: false, tris: 460, name: 'overlapping hull-plate carapace & girder ribs' },
    parapet_cable_deck:    { slot: 'roof', wealth: ALL, flat: true, walk: true, tris: 310, name: 'stone parapet & cable-under-bronze deck' },
    velothi_tank_dome_roof:{ slot: 'roof', wealth: MR, flat: false, dome: true, walk: true, tris: 620, name: 'ribbed tank-head dome & bronze-capped pylons' },
    hull_plate_hip_roof:   { slot: 'roof', wealth: ['middle'], flat: false, walk: false, tris: 420, name: 'verdigris hull-panel hip roof with bronze seams' },

    /* locked roof_life */
    shell_none:            { slot: 'roof_life', wealth: ALL, active: false, tris: 0, name: 'curved carapace shell crown' },
    scrap_canopy_terrace:  { slot: 'roof_life', wealth: ALL, active: true, cover: 'canopy', storage: true, tris: 340, name: 'flat-framed cloth canopy, capsule cistern, jars & crates' },
    loft_and_cable_deck:   { slot: 'roof_life', wealth: MR, active: true, loft: true, cover: 'canopy', storage: true, tris: 490, name: 'roof loft room, cable balustrade, cloth canopy & cistern' },

    /* locked diamond_crest */
    bronze_panel_diamond:  { slot: 'diamond_crest', wealth: PM, tris: 90, name: 'bronze-framed Ancient panel diamond' },
    gold_porphyry_diamond: { slot: 'diamond_crest', wealth: ['rich'], richOnly: true, tris: 145, name: 'gilt-framed panel diamond over porphyry portal' },

    /* doors */
    ashlar_girder_door:   { slot: 'door', wealth: PM, tris: 185, name: 'stone-jamb door under blackened girder lintel' },
    panel_shutter_shop:   { slot: 'door', wealth: ['middle'], tris: 310, name: 'propped Ancient panel shop/work counter & door' },
    porphyry_portal_door: { slot: 'door', wealth: ['rich'], richOnly: true, tris: 320, name: 'porphyry-leaf portal under girder lintel & gold diamond' },

    /* windows */
    bronze_slit_win:      { slot: 'window', wealth: ALL, tris: 115, name: 'bronze-framed Ancient slit glass window' },
    shuttered_panel_win:  { slot: 'window', wealth: MR, tris: 145, name: 'panel-shuttered bronze slit window' },
    lit_amber_slit:       { slot: 'window', wealth: MR, tris: 135, name: 'amber-lit Ancient glass slit window' },

    /* features */
    feat_none:            { slot: 'feature', wealth: ALL, tris: 0, name: 'plain coursed elevation' },
    propped_panel_lean:   { slot: 'feature', wealth: ['poor'], tris: 160, name: 'girder-propped Ancient panel hearth awning' },
    cable_girder_balcony: { slot: 'feature', wealth: MR, tris: 340, name: 'girder-bracketed balcony with cable & bronze rail' },
    girder_hoist_beam:    { slot: 'feature', wealth: ['middle'], tris: 220, name: 'canal-front blackened I-girder hoist beam' },
    porphyry_panel_band:  { slot: 'feature', wealth: ['rich'], richOnly: true, tris: 240, name: 'porphyry-tinted upper panel frieze & banners' },

    /* ground awnings */
    awn_none:             { slot: 'awn', wealth: ALL, proj: 0, tris: 0, name: 'no door hood' },
    propped_panel_hood:   { slot: 'awn', wealth: PM, proj: 1.15, tris: 130, name: 'girder-propped Ancient panel awning' },
    verd_plate_visor:     { slot: 'awn', wealth: MR, proj: 1.05, tris: 120, name: 'lapped verdigris hull-plate door hood' },

    /* yard dress */
    capsule_cistern_jars: { slot: 'yard_dress', wealth: PM, tris: 140, name: 'cut capsule cistern on basalt ring & jars' },
    salvage_crates_jars:  { slot: 'yard_dress', wealth: PM, tris: 115, name: 'salvage timber crates & clay jars' },
    forecourt_pylon_lamps:{ slot: 'yard_dress', wealth: ['rich'], richOnly: true, tris: 260, name: 'gated basalt forecourt with bronze-capped lantern pylons' }
  };

  const WEALTH = {
    poor: {
      frame: [['tank_hovel_cluster', 4], ['carapace_shack', 4], ['container_cell_row', 4]],
      stoneTone: [['stone_poor', 5], ['mud_ash', 4], ['basalt_ash', 3]],
      panelTone: [['ash_panel', 6], ['olive_verd', 4]],
      win: [['bronze_slit_win', 6], ['lit_amber_slit', 0]],
      door: [['ashlar_girder_door', 1]],
      awn: [['awn_none', 5], ['propped_panel_hood', 4]],
      yard: [['capsule_cistern_jars', 5], ['salvage_crates_jars', 4]]
    },
    middle: {
      frame: [['tank_dome_velothi', 4], ['hull_roof_hlaalu', 4], ['girder_pile_canal', 4]],
      stoneTone: [['ash_stone', 6], ['basalt_ash', 3]],
      panelTone: [['ash_panel', 6], ['olive_verd', 5]],
      win: [['bronze_slit_win', 5], ['shuttered_panel_win', 4], ['lit_amber_slit', 3]],
      door: [['ashlar_girder_door', 5], ['panel_shutter_shop', 3]],
      awn: [['awn_none', 3], ['propped_panel_hood', 4], ['verd_plate_visor', 4]],
      yard: [['capsule_cistern_jars', 5], ['salvage_crates_jars', 4]]
    },
    rich: {
      frame: [['redoran_carapace_manor', 5], ['girder_buttress_palazzo', 5]],
      stoneTone: [['ash_stone', 5], ['basalt_ash', 4]],
      panelTone: [['ash_panel', 5], ['olive_verd', 5]],
      win: [['lit_amber_slit', 6], ['shuttered_panel_win', 4], ['bronze_slit_win', 2]],
      door: [['porphyry_portal_door', 1]],
      awn: [['awn_none', 5], ['verd_plate_visor', 4]],
      yard: [['forecourt_pylon_lamps', 1]]
    }
  };

  const CAP = { poor: 8500, middle: 16500, rich: 28000 };
  const FRAME_TRIS = { poor: 540, middle: 980, rich: 1700 };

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
      hasFlatTerrace: false,
      roofAccess: 'none',
      roofShapes: [],
      plinth: 0.38
    };
    let lot = { w: 12, d: 12 };

    if (kind === 'tank_hovel_cluster') {
      const twoTanks = u(seed, 'twoTanks', 2) < 0.55;
      const r0 = r2(rng(seed, 'r0', 2.15, 2.45));
      const th0 = r2(rng(seed, 'th0', 3.1, 3.65));
      const domeH0 = r2(rng(seed, 'dh0', 0.95, 1.18));
      const r1 = twoTanks ? r2(rng(seed, 'r1', 1.55, 1.82)) : 0;
      const th1 = twoTanks ? r2(rng(seed, 'th1', 2.55, 3.05)) : 0;
      const leanW = r2(rng(seed, 'lW', 2.8, 3.3));
      const leanD = r2(rng(seed, 'lD', 3.4, 4.0));
      const leanH = r2(rng(seed, 'lH', 2.65, 2.95));
      F.storeys = 1; F.plinth = 0.38;
      F.twoTanks = twoTanks; F.r0 = r0; F.th0 = th0; F.domeH0 = domeH0;
      F.r1 = r1; F.th1 = th1;
      F.leanW = leanW; F.leanD = leanD; F.leanH = leanH;
      F.W = r2(r0 * 2); F.D = r2(r0 * 2); F.H = r2(0.38 + th0);
      F.canopyH = 2.15;
      F.flatRoof = true; F.hasFlatTerrace = true; F.roofAccess = 'ladder';
      F.roofShapes.push({ shape: 'dome', w: r2(r0 * 2), d: r2(r0 * 2) }, { shape: 'flat', w: leanW, d: leanD });
      lot = { w: 12, d: 10 };
    } else if (kind === 'carapace_shack') {
      const W = r2(rng(seed, 'W', 5.0, 5.8));
      const D = r2(rng(seed, 'D', 4.4, 5.2));
      const H = r2(rng(seed, 'H', 2.35, 2.65));
      const shellH = r2(rng(seed, 'sH', 1.65, 1.95));
      const nShells = u(seed, 'nSh', 2) < 0.5 ? 2 : 3;
      const propW = r2(rng(seed, 'pW', 1.55, 1.85));
      F.storeys = 1; F.plinth = 0.35;
      F.W = W; F.D = D; F.H = H;
      F.shellH = shellH; F.nShells = nShells; F.propW = propW;
      F.flatRoof = false; F.hasFlatTerrace = false; F.roofAccess = 'none';
      lot = { w: 10, d: 9 };
    } else if (kind === 'container_cell_row') {
      const cells = u(seed, 'cells', 2) < 0.5 ? 2 : 3;
      const cellW = r2(rng(seed, 'cW', 2.85, 3.25));
      const gap = 0.36;
      const W = r2(cells * cellW + (cells - 1) * gap);
      const D = r2(rng(seed, 'D', 4.2, 4.9));
      const H = r2(rng(seed, 'H', 2.85, 3.15));
      F.storeys = 1; F.plinth = 0.34;
      F.cells = cells; F.cellW = cellW; F.gap = gap;
      F.W = W; F.D = D; F.H = H;
      F.parapetH = 0.58; F.canopyH = 2.15;
      F.flatRoof = true; F.hasFlatTerrace = true; F.roofAccess = 'ladder';
      F.roofShapes.push({ shape: 'flat', w: W, d: D });
      lot = { w: 13, d: 9 };
    } else if (kind === 'tank_dome_velothi') {
      const r0 = r2(rng(seed, 'r0', 3.05, 3.45));
      const r1 = r2(r0 - rng(seed, 'tap', 0.42, 0.56));
      const TH = r2(rng(seed, 'TH', 9.8, 11.4));
      const wingW = r2(rng(seed, 'wW', 3.9, 4.5));
      const wingD = r2(rng(seed, 'wD', 4.6, 5.3));
      const wingH = r2(rng(seed, 'wH', 4.0, 4.5));
      const domeR = r2(r1 * 0.72), domeH = r2(domeR * 0.88), drumH = 0.88, finH = 0.92;
      F.storeys = 3; F.plinth = 0.52;
      F.r0 = r0; F.r1 = r1; F.TH = TH;
      F.W = r2(r0 * 2); F.D = r2(r0 * 2); F.H = TH;
      F.wingW = wingW; F.wingD = wingD; F.wingH = wingH;
      F.drumH = drumH; F.domeR = domeR; F.domeH = domeH; F.finH = finH;
      F.stairW = 1.12; F.canopyH = 2.2; F.buttOut = 1.85;
      F.flatRoof = false; F.hasFlatTerrace = true; F.roofAccess = 'stair';
      F.roofShapes.push({ shape: 'dome', w: r2(domeR * 2), d: r2(domeR * 2) }, { shape: 'flat', w: wingW, d: wingD });
      lot = { w: 15, d: 13 };
    } else if (kind === 'hull_roof_hlaalu') {
      const W = r2(rng(seed, 'W', 8.2, 9.4));
      const D = r2(rng(seed, 'D', 6.4, 7.3)); /* W - D >= 0.9 -> hipRoof */
      const h1 = r2(rng(seed, 'h1', 3.4, 3.7)), h2 = r2(rng(seed, 'h2', 3.05, 3.35));
      const H = r2(0.42 + h1 + h2);
      const eaveW = r2(W + 1.4), eaveD = r2(D + 1.4), roofH = r2(rng(seed, 'rH', 2.15, 2.45));
      const rearD = r2(rng(seed, 'rrD', 2.8, 3.3)), rearH = r2(0.42 + h1);
      F.storeys = 2; F.plinth = 0.42; F.h1 = h1; F.h2 = h2;
      F.W = W; F.D = D; F.H = H;
      F.eaveW = eaveW; F.eaveD = eaveD; F.roofH = roofH;
      F.rearD = rearD; F.rearH = rearH;
      F.balProj = 1.35; F.shopProj = 1.65; F.canopyH = 2.15;
      F.flatRoof = false; F.hasFlatTerrace = true; F.roofAccess = 'ladder';
      F.roofShapes.push({ shape: roofShapeFor(eaveW, eaveD), w: eaveW, d: eaveD }, { shape: 'flat', w: W, d: rearD });
      lot = { w: 13, d: 14 };
    } else if (kind === 'girder_pile_canal') {
      const W = r2(rng(seed, 'W', 7.0, 8.0));
      const D = r2(rng(seed, 'D', 5.8, 6.6));
      const pileH = r2(rng(seed, 'pH', 1.75, 2.1));
      const h1 = 2.95, h2 = 2.75;
      const bodyH = r2(h1 + h2);
      const H = r2(pileH + 0.25 + bodyH);
      F.storeys = 2; F.plinth = 0;
      F.W = W; F.D = D; F.pileH = pileH; F.h1 = h1; F.h2 = h2; F.bodyH = bodyH; F.H = H;
      F.deckSide = 1.15; F.deckFront = 0.85;
      F.parapetH = 0.72; F.pylonH = 1.05; F.capH = 0.5; F.canopyH = 2.2;
      F.hoistProj = 1.35;
      F.flatRoof = true; F.hasFlatTerrace = true; F.roofAccess = 'ladder';
      F.roofShapes.push({ shape: 'flat', w: W, d: D });
      lot = { w: 13, d: 12 };
    } else if (kind === 'redoran_carapace_manor') {
      const W = r2(rng(seed, 'W', 10.6, 11.8));
      const D = r2(rng(seed, 'D', 8.0, 9.0));
      const H = r2(rng(seed, 'H', 4.6, 5.2));
      const shellH = r2(rng(seed, 'sH', 3.2, 3.7));
      const tankR = r2(rng(seed, 'tR', 2.0, 2.25)), tankH = r2(rng(seed, 'tH', 8.2, 9.2));
      const tankDomeH = r2(tankR * 0.88), finH = 1.15;
      const yardD = r2(rng(seed, 'yD', 4.2, 5.0));
      const terrW = 3.2, terrH = r2(H * 0.72);
      F.storeys = 2; F.plinth = 0.5;
      F.W = W; F.D = D; F.H = H; F.shellH = shellH;
      F.tankR = tankR; F.tankH = tankH; F.tankDomeH = tankDomeH; F.finH = finH;
      F.yardD = yardD; F.terrW = terrW; F.terrH = terrH; F.stairW = 1.15;
      F.flatRoof = false; F.hasFlatTerrace = true; F.roofAccess = 'stair';
      F.roofShapes.push({ shape: 'dome', w: r2(tankR * 2), d: r2(tankR * 2) });
      lot = { w: 18, d: 17 };
    } else {
      /* girder_buttress_palazzo */
      const W0 = r2(rng(seed, 'W0', 12.8, 14.2));
      const D0 = r2(rng(seed, 'D0', 10.0, 11.2));
      const H0 = r2(rng(seed, 'H0', 4.1, 4.5));
      const W1 = r2(W0 * 0.68), D1 = r2(D0 * 0.68), H1 = r2(rng(seed, 'H1', 4.2, 4.7));
      const drumR = r2(Math.min(W1, D1) * 0.38), drumH = 1.25;
      const domeR = r2(drumR * 1.04), domeH = r2(domeR * 0.92), finH = 1.4;
      F.storeys = 2; F.plinth = 0.52;
      F.W = W0; F.D = D0; F.H0 = H0; F.W1 = W1; F.D1 = D1; F.H1 = H1;
      F.H = r2(H0 + 0.3 + H1);
      F.drumR = drumR; F.drumH = drumH; F.domeR = domeR; F.domeH = domeH; F.finH = finH;
      F.stairW = 1.25; F.parapetH = 0.68; F.canopyH = 2.2;
      F.flatRoof = false; F.hasFlatTerrace = true; F.roofAccess = 'stair';
      F.roofShapes.push({ shape: 'dome', w: r2(domeR * 2), d: r2(domeR * 2) });
      lot = { w: 18, d: 15 };
    }

    return { lot, frame: F };
  }

  /* ---------------------------------------------------------------- style & slots */
  function styleOf(seed, wealth) {
    const M = WEALTH[wealth];
    return {
      stoneTone: pickW(seed, 'stoneTone', M.stoneTone),
      panelTone: pickW(seed, 'panelTone', M.panelTone),
      clothIdx: irng(seed, 'clothIdx', 0, 3),
      bannerIdx: irng(seed, 'bannerIdx', 0, 4),
      upperPanels: wealth !== 'poor',
      groundPanels: false, /* hard invariant: never bare Ancient panel courses on ground masonry */
      porphyry: wealth === 'rich',
      goldTrim: wealth === 'rich',
      lit: wealth === 'rich' || (wealth === 'middle' && u(seed, 'midLit', 4) < 0.55)
    };
  }

  function fill(seed, wealth, F) {
    const M = WEALTH[wealth];
    const slots = {};

    if (F.kind === 'tank_hovel_cluster') {
      slots.homologous_scrap = 'tank_cylinder_salvage';
      slots.panel_zone = 'salvage_body_basalt';
      slots['F.roof'] = 'tank_and_terrace_roof';
      slots.roof_life = 'scrap_canopy_terrace';
      slots.diamond_crest = 'bronze_panel_diamond';
      slots['F.feature'] = 'feat_none';
    } else if (F.kind === 'carapace_shack') {
      slots.homologous_scrap = 'carapace_hull_shell';
      slots.panel_zone = 'masonry_only_low';
      slots['F.roof'] = 'carapace_shell_roof';
      slots.roof_life = 'shell_none';
      slots.diamond_crest = 'bronze_panel_diamond';
      slots['F.feature'] = 'propped_panel_lean';
    } else if (F.kind === 'container_cell_row') {
      slots.homologous_scrap = 'container_ashlar_bays';
      slots.panel_zone = 'salvage_body_basalt';
      slots['F.roof'] = 'parapet_cable_deck';
      slots.roof_life = 'scrap_canopy_terrace';
      slots.diamond_crest = 'bronze_panel_diamond';
      slots['F.feature'] = 'feat_none';
    } else if (F.kind === 'tank_dome_velothi') {
      slots.homologous_scrap = 'tank_head_dome';
      slots.panel_zone = 'upper_panels_over_base';
      slots['F.roof'] = 'velothi_tank_dome_roof';
      slots.roof_life = 'scrap_canopy_terrace';
      slots.diamond_crest = 'bronze_panel_diamond';
      slots['F.feature'] = 'feat_none';
    } else if (F.kind === 'hull_roof_hlaalu') {
      slots.homologous_scrap = 'verd_hull_hip';
      slots.panel_zone = 'upper_panels_over_base';
      slots['F.roof'] = 'hull_plate_hip_roof';
      slots.roof_life = 'scrap_canopy_terrace';
      slots.diamond_crest = 'bronze_panel_diamond';
      slots['F.feature'] = 'cable_girder_balcony';
    } else if (F.kind === 'girder_pile_canal') {
      slots.homologous_scrap = 'girder_flying_buttress';
      slots.panel_zone = 'upper_panels_over_base';
      slots['F.roof'] = 'parapet_cable_deck';
      slots.roof_life = 'loft_and_cable_deck';
      slots.diamond_crest = 'bronze_panel_diamond';
      slots['F.feature'] = 'girder_hoist_beam';
    } else if (F.kind === 'redoran_carapace_manor') {
      slots.homologous_scrap = 'carapace_hull_shell';
      slots.panel_zone = 'upper_panels_over_base';
      slots['F.roof'] = 'carapace_shell_roof';
      slots.roof_life = 'scrap_canopy_terrace';
      slots.diamond_crest = 'gold_porphyry_diamond';
      slots['F.feature'] = 'porphyry_panel_band';
    } else {
      slots.homologous_scrap = 'girder_flying_buttress';
      slots.panel_zone = 'upper_panels_over_base';
      slots['F.roof'] = 'velothi_tank_dome_roof';
      slots.roof_life = 'scrap_canopy_terrace';
      slots.diamond_crest = 'gold_porphyry_diamond';
      slots['F.feature'] = 'porphyry_panel_band';
    }

    slots['F.door'] = F.kind === 'hull_roof_hlaalu' ? 'panel_shutter_shop'
      : pickW(R.child(seed, 'F.door'), 'part', M.door);
    slots['F.win.0'] = pickW(R.child(seed, 'F.win.0'), 'part', M.win);
    if (F.storeys > 1) slots['F.win.1'] = pickW(R.child(seed, 'F.win.1'), 'part', M.win);
    slots['S.win'] = pickW(R.child(seed, 'S.win'), 'part', M.win);
    slots['F.awn'] = (F.kind === 'hull_roof_hlaalu' || F.kind === 'redoran_carapace_manor')
      ? 'awn_none' : pickW(R.child(seed, 'F.awn'), 'part', M.awn);
    slots['Y.dress'] = pickW(R.child(seed, 'Y.dress'), 'part', M.yard);

    return slots;
  }

  /* ---------------------------------------------------------------- exact analytical bounds (needOf) */
  function needOf(H) {
    const F = H.frame, sgn = F.stairSide;
    let x0 = -F.W / 2, x1 = F.W / 2, z0 = -F.D / 2, z1 = F.D / 2, y1 = F.H;
    const awnP = H.slots['F.awn'] && PARTS[H.slots['F.awn']] ? PARTS[H.slots['F.awn']].proj : 0;
    const graftAwn = H.grafts && H.grafts['G.awning'] ? 1.15 : 0;
    const frontHood = Math.max(awnP, graftAwn);

    if (F.kind === 'tank_hovel_cluster') {
      const rPad = F.r0 + 0.3;
      x0 = -rPad; x1 = rPad;
      const lOut = F.r0 + F.leanW - 0.15 + 0.48; /* includes ladder on outer lean-to flank */
      if (sgn > 0) {
        x0 = -lOut;
        if (F.twoTanks) x1 = F.r0 + F.r1 * 2 - 0.1 + 0.25;
      } else {
        x1 = lOut;
        if (F.twoTanks) x0 = -(F.r0 + F.r1 * 2 - 0.1 + 0.25);
      }
      z0 = -Math.max(rPad, F.leanD / 2 + 0.2);
      z1 = Math.max(rPad + Math.max(0.75, frontHood), F.leanD / 2 + 0.45);
      y1 = Math.max(0.38 + F.th0 + F.domeH0 + 0.75, F.leanH + F.canopyH + 0.2);
    } else if (F.kind === 'carapace_shack') {
      x0 = -F.W / 2 - 0.35; x1 = F.W / 2 + 0.35;
      if (sgn > 0) x0 -= F.propW; else x1 += F.propW;
      z0 = -F.D / 2 - 0.35;
      z1 = F.D / 2 + Math.max(0.8, frontHood);
      y1 = F.H + F.shellH + 0.22;
    } else if (F.kind === 'container_cell_row') {
      x0 = -F.W / 2 - 0.35; x1 = F.W / 2 + 0.35;
      if (sgn > 0) x1 += 0.55; else x0 -= 0.55;
      z0 = -F.D / 2 - 0.3;
      z1 = F.D / 2 + Math.max(0.85, frontHood);
      y1 = F.H + F.canopyH + 0.25;
    } else if (F.kind === 'tank_dome_velothi') {
      const rPad = F.r0 + 0.35;
      x0 = -rPad; x1 = rPad;
      const wSpan = F.r0 + F.wingW - 0.35 + F.stairW + 0.28;
      if (sgn > 0) x1 = wSpan; else x0 = -wSpan;
      z0 = -F.r0 - F.buttOut - 0.45;
      z1 = Math.max(rPad + 0.85, F.wingD / 2 + 0.65, rPad + frontHood);
      y1 = F.TH + 0.35 + F.drumH + F.domeH + F.finH;
    } else if (F.kind === 'hull_roof_hlaalu') {
      x0 = -F.eaveW / 2; x1 = F.eaveW / 2;
      if (sgn > 0) x1 = Math.max(x1, F.W / 2 + 0.55); else x0 = Math.min(x0, -F.W / 2 - 0.55);
      z0 = -F.D / 2 - F.rearD - 0.25;
      z1 = Math.max(F.eaveD / 2, F.D / 2 + Math.max(F.balProj + 0.18, F.shopProj));
      y1 = F.H + F.roofH + 0.25;
    } else if (F.kind === 'girder_pile_canal') {
      x0 = -F.W / 2 - F.deckSide - 0.12;
      x1 = F.W / 2 + F.deckSide + 0.12;
      z0 = -F.D / 2 - 0.65;
      z1 = F.D / 2 + Math.max(F.deckFront + 1.15, F.hoistProj + 0.2, frontHood);
      y1 = F.H + 2.45; /* loft + canopy on pile roof */
    } else if (F.kind === 'redoran_carapace_manor') {
      x0 = -F.W / 2 - 0.55; x1 = F.W / 2 + 0.55;
      const tankEdge = F.W / 2 + 0.85 + F.tankR + 0.35;
      const terrEdge = F.W / 2 + F.terrW + F.stairW + 0.25;
      if (sgn > 0) { x1 = tankEdge; x0 = -terrEdge; }
      else { x0 = -tankEdge; x1 = terrEdge; }
      z0 = Math.min(-F.D / 2 - 0.55, -F.D / 2 + 0.85 - F.tankR - 0.28);
      z1 = F.D / 2 + F.yardD + 0.45;
      y1 = Math.max(F.H + 0.3 + F.shellH + 0.2, 0.8 + F.tankH + 0.3 + F.tankDomeH + F.finH);
    } else {
      /* girder_buttress_palazzo */
      const pad = 0.48;
      x0 = -F.W / 2 - pad; x1 = F.W / 2 + pad;
      if (sgn > 0) x1 = F.W / 2 + F.stairW + 0.3; else x0 = -F.W / 2 - F.stairW - 0.3;
      z0 = -F.D / 2 - pad;
      z1 = F.D / 2 + Math.max(0.95, frontHood);
      y1 = F.H + 0.3 + F.drumH + F.domeH + F.finH;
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

  const extraTris = H => (H.style && H.style.upperPanels ? 260 : 0) + (H.style && H.style.porphyry ? 180 : 0);

  /* ---------------------------------------------------------------- Scrap Voth Rules (PLAN-SCRAP.md) */
  const RULES = {
    'dunmer body + homologous scrap': function (H) {
      const bad = [];
      const hs = PARTS[H.slots.homologous_scrap];
      if (!hs || !hs.homologous) bad.push('missing homologous scrap form: ' + H.slots.homologous_scrap);
      for (const sl of Object.keys(H.slots)) {
        const pid = H.slots[sl], P = PARTS[pid];
        if (!P) { bad.push(sl + ': unknown part ' + pid); continue; }
        if (P.wealth.indexOf(H.wealth) < 0) bad.push(sl + ': ' + pid + ' disallowed for ' + H.wealth);
        if (P.richOnly && H.wealth !== 'rich') bad.push(sl + ': rich-only part ' + pid + ' on ' + H.wealth);
      }
      if (!H.slots['F.door'] || !PARTS[H.slots['F.door']] || PARTS[H.slots['F.door']].slot !== 'door') {
        bad.push('missing entry door');
      }
      return bad;
    },
    'upper panels only over stone/basalt base': function (H) {
      const bad = [], pz = PARTS[H.slots.panel_zone], S = H.style || {};
      if (!pz || !pz.upperOnly || pz.groundPanels) {
        bad.push('panel_zone violates upper-only over stone/basalt base: ' + H.slots.panel_zone);
      }
      if (S.groundPanels) {
        bad.push('ground-storey masonry may never carry bare Ancient panel courses');
      }
      if (H.frame.storeys > 1 && H.wealth !== 'poor' && H.slots.panel_zone !== 'upper_panels_over_base') {
        bad.push('multi-storey middle/rich house must use upper_panels_over_base');
      }
      return bad;
    },
    'flat roofs carry roof_life & navigable walkRec access': function (H) {
      const bad = [], F = H.frame, rl = PARTS[H.slots.roof_life];
      if (F.flatRoof || F.hasFlatTerrace) {
        if (!rl || !rl.active) bad.push('flat terrace missing active roof_life');
        if (F.roofAccess !== 'stair' && F.roofAccess !== 'ladder') {
          bad.push('flat terrace missing navigable walkRec stair/ladder: ' + F.roofAccess);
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
    'porphyry and gold restricted to rich': function (H) {
      const bad = [], S = H.style || {};
      if (H.wealth !== 'rich') {
        if (S.porphyry) bad.push('porphyry restricted to rich, found on ' + H.wealth);
        if (S.goldTrim) bad.push('goldTrim restricted to rich, found on ' + H.wealth);
      }
      return bad;
    },
    'under triangle cap': function (H) {
      return H.tris <= CAP[H.wealth] ? [] : ['tris ' + H.tris + ' > cap ' + CAP[H.wealth]];
    }
  };

  return KMH.create({
    name: 'VSMOD',
    idPrefix: 'vsmod-',
    kitId: 'voth-scrap',
    defaultWealth: 'middle',
    lockedSlots: ['frame', 'F.roof', 'homologous_scrap', 'panel_zone', 'roof_life', 'diamond_crest'],
    graftSlots: {
      'G.awning':         { category: 'awning',         allowDonors: ['voth', 'iziz-vernacular'], forbidTags: ['colonial', 'brutalist'] },
      'G.door_trim':      { category: 'door_trim',      allowDonors: ['voth', 'iziz-vernacular'], forbidTags: ['colonial', 'brutalist'] },
      'G.fixture_light':  { category: 'fixture_light',  allowDonors: ['iziz-vernacular'],         forbidTags: ['colonial', 'brutalist'] },
      'G.parapet_accent': { category: 'parapet_accent', allowDonors: ['voth'],                    forbidTags: ['colonial', 'floral'] },
      'G.yard_dress':     { category: 'yard_dress',     allowDonors: ['voth', 'iziz-vernacular'], forbidTags: ['floral'] }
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
if (typeof module !== 'undefined') module.exports = VSMOD;
