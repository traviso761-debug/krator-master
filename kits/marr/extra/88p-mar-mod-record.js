/* ================================================================= MARR: modular houses, the record (kits/marr/PLAN.md)
   [G data]: plain records and pure functions; no three.js, no DOM, no || on numeric defaults.
   Spec on core/modhouse (KMODHOUSE.create) for Porta Marr — Spanish Colonial + New Orleans + Barcelona + Bruges:
     - Continuous street-facing Spanish-Colonial frontage on middle & rich: primary facade flush to streetWallZ
       (frontWallFlush: true), 0.90-1.20 m painted zocalo splash-band, carved volcanic maCantera corner quoins,
       aligned string courses, and clay barrel tile (maHipTile / maGableTile), shaped Baroque maEspadana parapet,
       or Bruges maSteppedGable roofline.
     - Mandatory inhabited courtyards on every courtyard-bearing frame (rookery_tenement, zaguan_patio, baroque_palacio):
       pleasure (Korta de Plejar), vegetable (Korta de Gardon), or working (Yarda de Guorka).
     - Locked architectural slots: ['frame', 'zocalo', 'quoins', 'F.roof', 'gallery', 'patio'].
     - Opt-in cross-kit detail grafts: G.awning, G.door_trim, G.fixture_light, G.parapet_accent (forbidding
       ['brutalist', 'futuristic', 'salvage', 'thatch'] on colonial streets). */
const MARMOD = (function () {
  'use strict';
  const KMH = typeof KMODHOUSE !== 'undefined' ? KMODHOUSE : require('../../../core/modhouse/10-core-modhouse.js');
  if (typeof require === 'function' && (!KMH.PRESET_POLICIES || !Object.keys(KMH.donors()).length)) {
    require('../../../core/modhouse/20-modhouse-donors.js');
  }
  const R = KRAND;
  const { u, pickW, rng, irng, r2, r3, rect } = KMH;

  const ALL = ['poor', 'middle', 'rich'], MR = ['middle', 'rich'], PM = ['poor', 'middle'];
  const COURTYARD_FRAMES = { rookery_tenement: 1, zaguan_patio: 1, baroque_palacio: 1 };
  const COLONIAL_FORBID_TAGS = ['brutalist', 'futuristic', 'salvage', 'thatch'];

  /* ---------------------------------------------------------------- parts catalogue */
  const PARTS = {
    /* zocalo splash-bands (0.9-1.2 m on middle/rich; low plinth band on poor) */
    zocaloNone:      { slot: 'zocalo', wealth: ['poor'], tris: 40, name: 'raised pier stoop base' },
    zocaloOxblood:   { slot: 'zocalo', wealth: ALL, tris: 110, zocalo: true, name: 'oxblood painted zocalo splash-band' },
    zocaloOchre:     { slot: 'zocalo', wealth: MR, tris: 110, zocalo: true, name: 'mustard-ochre painted zocalo splash-band' },
    zocaloBasalt:    { slot: 'zocalo', wealth: MR, tris: 120, zocalo: true, name: 'dark tidal basalt & cantera zocalo splash-band' },
    zocaloAzulejo:   { slot: 'zocalo', wealth: ['rich'], tris: 140, zocalo: true, name: 'polychrome cobalt azulejo dado zocalo' },

    /* corner quoins */
    quoinNone:       { slot: 'quoins', wealth: ['poor'], tris: 0, name: 'plain plastered corners' },
    quoinCantera:    { slot: 'quoins', wealth: MR, tris: 260, cantera: true, name: 'volcanic maCantera ashlar corner quoins' },
    quoinRustic:     { slot: 'quoins', wealth: MR, tris: 320, cantera: true, name: 'deep-chamfered rusticated maCantera quoins' },

    /* roofs & parapets */
    roofClayGable:   { slot: 'roof', wealth: PM, tris: 340, colonial: true, name: 'clay barrel-tile side/twin gable roof' },
    roofClayHip:     { slot: 'roof', wealth: ALL, tris: 380, colonial: true, name: 'clay barrel-tile hipped roof on rafter tails' },
    roofSteppedGable:{ slot: 'roof', wealth: ['middle'], tris: 560, colonial: true, canal: true, name: 'Bruges stepped brick-and-ashlar gable with cargo hoist' },
    roofParapetTile: { slot: 'roof', wealth: MR, tris: 480, colonial: true, parapet: true, name: 'moulded cantera parapet over clay barrel-tile hip' },
    roofEspadana:    { slot: 'roof', wealth: MR, tris: 680, colonial: true, parapet: true, name: 'shaped Baroque maEspadana parapet with ceramic urns' },

    /* galleries, balconies & miradors */
    galNone:         { slot: 'gallery', wealth: ['poor', 'middle'], tris: 0, proj: 0, name: 'flush street facade' },
    galTimberYard:   { slot: 'gallery', wealth: ['poor'], tris: 380, proj: 0, name: 'courtyard timber access gallery' },
    galStoopPorch:   { slot: 'gallery', wealth: ['poor'], tris: 320, proj: 1.65, name: 'brick-pier stoop porch with eave brackets' },
    galBalconies:    { slot: 'gallery', wealth: ['middle', 'rich'], tris: 420, proj: 0.85, name: 'corbelled cantera stone & wrought-iron balconies' },
    galMirador:      { slot: 'gallery', wealth: ['middle'], tris: 640, proj: 1.05, name: 'glazed timber-and-stone maMirador bay window' },
    galIron1:        { slot: 'gallery', wealth: ['middle'], tris: 720, proj: 1.75, name: 'single-tier NOLA wrought-iron lacework gallery' },
    galIron2:        { slot: 'gallery', wealth: ['middle', 'rich'], tris: 1180, proj: 1.95, name: 'two-tier NOLA cast-iron lacework gallery with ferns' },
    galIron3:        { slot: 'gallery', wealth: ['rich'], tris: 1560, proj: 2.05, name: 'three-tier NOLA cast-iron lacework gallery with ferns' },

    /* inhabited courtyards */
    patioNone:       { slot: 'patio', wealth: ALL, tris: 0, name: 'no interior courtyard' },
    patioWorking:    { slot: 'patio', wealth: PM, tris: 920, inhabited: true, kind: 'working', name: 'Yarda de Guorka (wash-trough, bread oven, summer kitchen, laundry)' },
    patioVegetable:  { slot: 'patio', wealth: ['middle'], tris: 880, inhabited: true, kind: 'vegetable', name: 'Korta de Gardon (raised crop beds, pergola, wellhead, potting shed)' },
    patioPleasure:   { slot: 'patio', wealth: MR, tris: 1150, inhabited: true, kind: 'pleasure', name: 'Korta de Plejar (azulejo fountain pool, citrus/palm parterres, benches)' },

    /* doors & portals */
    doorWood:        { slot: 'door', wealth: ['poor'], tris: 160, w: 1.05, name: 'shuttered Creole timber doorway' },
    doorTwinStoop:   { slot: 'door', wealth: ['poor'], tris: 280, w: 1.05, name: 'paired shotgun stoop doorways' },
    doorShopArcade:  { slot: 'door', wealth: ['middle'], tris: 460, w: 2.1, shop: true, name: 'maCantera ground shopfront arcade & doorway' },
    doorZaguan:      { slot: 'door', wealth: ['middle'], tris: 520, w: 2.2, name: 'studded mahogany zaguan carriage portal' },
    doorCanalGate:   { slot: 'door', wealth: ['middle'], tris: 540, w: 1.95, name: 'cantera street portal & barred canal water-gate' },
    doorFrenchFan:   { slot: 'door', wealth: ['rich'], tris: 580, w: 2.3, name: 'arched French double doors with stained fanlight' },
    doorMixtilinear: { slot: 'door', wealth: ['rich'], tris: 780, w: 2.6, name: 'Mixtilinear carved maCantera Baroque portal' },

    /* windows */
    winShutter:      { slot: 'window', wealth: ALL, tris: 190, name: 'louvered colonial casement window' },
    winReja:         { slot: 'window', wealth: MR, tris: 260, name: 'wrought-iron belly-caged maRejaWin window' },
    winFanArch:      { slot: 'window', wealth: MR, tris: 290, name: 'round-headed fanlight casement arch' }
  };

  /* ---------------------------------------------------------------- wealth menus */
  const WEALTH = {
    poor: {
      frame: [['creole_cottage', 4], ['shotgun_double', 3], ['rookery_tenement', 3]],
      wash: [['ochre', 3], ['coral', 3], ['lime', 2], ['saffron', 2]],
      shutter: [['green', 4], ['turquoise', 3], ['wood', 3]],
      zocalo: [['zocaloNone', 6], ['zocaloOxblood', 4]],
      quoins: [['quoinNone', 1]],
      roof: [['roofClayGable', 6], ['roofClayHip', 4]],
      win: [['winShutter', 1]]
    },
    middle: {
      frame: [['arcaded_row', 3], ['zaguan_patio', 3], ['xamfra_corner', 2], ['bruges_canal_house', 2]],
      wash: [['ochre', 3], ['coral', 3], ['lime', 3], ['saffron', 2]],
      shutter: [['green', 4], ['turquoise', 3], ['ultramarine', 2], ['wood', 2]],
      zocalo: [['zocaloOxblood', 4], ['zocaloOchre', 3], ['zocaloBasalt', 3]],
      quoins: [['quoinCantera', 6], ['quoinRustic', 4]],
      roof: [['roofClayHip', 4], ['roofParapetTile', 4], ['roofEspadana', 2]],
      win: [['winReja', 5], ['winFanArch', 3], ['winShutter', 2]],
      patio: [['patioVegetable', 5], ['patioPleasure', 3], ['patioWorking', 2]]
    },
    rich: {
      frame: [['nola_gallery_mansion', 5], ['baroque_palacio', 5]],
      wash: [['lime', 4], ['ochre', 3], ['coral', 2], ['saffron', 2]],
      shutter: [['green', 5], ['ultramarine', 3], ['wood', 2]],
      ironTone: [['charcoal', 5], ['carriageGreen', 5]],
      zocalo: [['zocaloBasalt', 3], ['zocaloOxblood', 3], ['zocaloAzulejo', 4]],
      quoins: [['quoinRustic', 6], ['quoinCantera', 4]],
      roof: [['roofParapetTile', 5], ['roofEspadana', 5]],
      win: [['winFanArch', 6], ['winReja', 4]],
      patio: [['patioPleasure', 1]]
    }
  };

  const CAP = { poor: 14000, middle: 24000, rich: 38000 };
  const FRAME_TRIS = { poor: 480, middle: 820, rich: 1250 };

  const GRAFT_SLOTS = {
    'G.awning': {
      category: 'awning',
      allowDonors: ['iziz-vernacular', 'dilihan'],
      forbidTags: COLONIAL_FORBID_TAGS,
      when: function (wealth, F, S, slots) {
        return slots.gallery !== 'galIron2' && slots.gallery !== 'galIron3' && slots.gallery !== 'galStoopPorch';
      }
    },
    'G.door_trim': {
      category: 'door_trim',
      allowDonors: ['iziz-vernacular', 'talia'],
      forbidTags: COLONIAL_FORBID_TAGS,
      when: function (wealth, F) {
        return wealth !== 'poor' && F.kind !== 'baroque_palacio';
      }
    },
    'G.fixture_light': {
      category: 'fixture_light',
      allowDonors: ['iziz-vernacular'],
      forbidTags: COLONIAL_FORBID_TAGS,
      when: function (wealth) { return wealth !== 'poor'; }
    },
    'G.parapet_accent': {
      category: 'parapet_accent',
      allowDonors: ['talia'],
      forbidTags: COLONIAL_FORBID_TAGS,
      when: function (wealth, F, S, slots) {
        return wealth === 'rich' && (slots['F.roof'] === 'roofParapetTile' || slots['F.roof'] === 'roofEspadana');
      }
    }
  };

  /* ---------------------------------------------------------------- frameOf: 9 authentic Marr building morphologies */
  function frameOf(seed, wealth, kind, o) {
    o = o || {};
    if (o.kind && WEALTH[wealth].frame.some(function (e) { return e[0] === o.kind; })) kind = o.kind;
    let lotW = 14, lotD = 14, W = 12, D = 10, cx = 0, cz = 0;
    let plinth = 0.3, storeys = 2, hs = [3.5, 3.2], bays = 3;
    let frontWallFlush = wealth !== 'poor';
    let streetMargin = 1.6, streetWallZ = 5.4, frontZ = 5.4;
    let zocaloH = wealth === 'poor' ? 0 : r2(rng(seed, 'zocaloH', 0.92, 1.18));
    let hasCourtyard = !!COURTYARD_FRAMES[kind];
    let hasRearGarden = false;
    let wings = [];
    let courtyard = null;

    if (kind === 'creole_cottage') {
      lotW = 12.4; lotD = 13.6;
      W = r2(rng(seed, 'W', 9.8, 10.8));
      D = r2(rng(seed, 'D', 8.8, 9.6));
      plinth = r2(rng(seed, 'plinth', 0.52, 0.68));
      storeys = 1; hs = [r2(rng(seed, 'h0', 3.25, 3.45))];
      bays = 4;
      frontWallFlush = false;
      streetMargin = 2.2;
      streetWallZ = r2(lotD / 2 - streetMargin);
      cz = r2(-0.55);
      frontZ = r2(cz + D / 2);
    } else if (kind === 'shotgun_double') {
      lotW = 11.8; lotD = 16.8;
      W = r2(rng(seed, 'W', 9.2, 10.0));
      D = r2(rng(seed, 'D', 12.4, 13.4));
      plinth = r2(rng(seed, 'plinth', 0.46, 0.62));
      storeys = 1; hs = [r2(rng(seed, 'h0', 3.25, 3.45))];
      bays = 4;
      frontWallFlush = false;
      streetMargin = 2.2;
      streetWallZ = r2(lotD / 2 - streetMargin);
      cz = r2(streetWallZ - D / 2);
      frontZ = r2(cz + D / 2);
    } else if (kind === 'rookery_tenement') {
      lotW = 18.8; lotD = 15.8;
      W = r2(rng(seed, 'W', 16.8, 17.6));
      D = r2(rng(seed, 'D', 13.6, 14.2));
      plinth = 0.26;
      storeys = pickW(seed, 'storeys', [[2, 5], [3, 5]]);
      hs = storeys === 3 ? [3.15, 2.95, 2.75] : [3.2, 3.0];
      bays = 4;
      frontWallFlush = false;
      streetMargin = 0.9;
      streetWallZ = r2(lotD / 2 - streetMargin);
      frontZ = streetWallZ;
      cz = r2(frontZ - D / 2);
      const rearD = 5.4, wingW = 4.8, wingD = r2(D - rearD);
      const rearCz = r2(cz - D / 2 + rearD / 2);
      const wingCz = r2(frontZ - wingD / 2);
      const wingOffX = r2(W / 2 - wingW / 2);
      wings = [
        { id: 'rear', cx: 0, cz: rearCz, w: W, d: rearD },
        { id: 'west', cx: -wingOffX, cz: wingCz, w: wingW, d: wingD },
        { id: 'east', cx: wingOffX, cz: wingCz, w: wingW, d: wingD }
      ];
      courtyard = { cx: 0, cz: r2(wingCz - 0.2), w: r2(W - 2 * wingW - 0.3), d: r2(wingD - 0.8) };
    } else if (kind === 'arcaded_row') {
      lotW = 14.2; lotD = 15.0;
      streetMargin = 2.0;
      streetWallZ = r2(lotD / 2 - streetMargin);
      W = r2(rng(seed, 'W', 11.6, 12.8));
      D = r2(rng(seed, 'D', 10.6, 11.6));
      plinth = 0.30;
      storeys = pickW(seed, 'storeys', [[2, 5], [3, 5]]);
      hs = storeys === 3 ? [3.85, 3.3, 3.1] : [3.9, 3.35];
      bays = 3;
      frontZ = streetWallZ;
      cz = r2(frontZ - D / 2);
    } else if (kind === 'zaguan_patio') {
      lotW = 18.8; lotD = 17.2;
      streetMargin = 1.4;
      streetWallZ = r2(lotD / 2 - streetMargin);
      W = r2(rng(seed, 'W', 16.4, 17.4));
      D = r2(rng(seed, 'D', 14.8, 15.4));
      plinth = 0.28;
      storeys = 2;
      hs = [3.55, 3.3];
      bays = 5;
      frontZ = streetWallZ;
      cz = r2(frontZ - D / 2);
      const frontD = 6.2, sideW = 4.8, sideD = r2(D - frontD);
      const frontCz = r2(frontZ - frontD / 2);
      const sideCz = r2(frontZ - frontD - sideD / 2);
      const sideSign = u(seed, 'wingSide', 4) < 0.5 ? -1 : 1;
      const isU = u(seed, 'patioU', 5) < 0.55;
      wings = [{ id: 'front', cx: 0, cz: frontCz, w: W, d: frontD }];
      if (isU) {
        wings.push({ id: 'west', cx: r2(-(W / 2 - sideW / 2)), cz: sideCz, w: sideW, d: sideD });
        wings.push({ id: 'east', cx: r2(W / 2 - sideW / 2), cz: sideCz, w: sideW, d: sideD });
        courtyard = { cx: 0, cz: r2(sideCz + 0.2), w: r2(W - 2 * sideW - 0.3), d: r2(sideD - 0.7) };
      } else {
        wings.push({ id: 'side', cx: r2(sideSign * (W / 2 - sideW / 2)), cz: sideCz, w: sideW, d: sideD });
        courtyard = { cx: r2(-sideSign * (sideW / 2 - 0.1)), cz: r2(sideCz + 0.2), w: r2(W - sideW - 0.6), d: r2(sideD - 0.7) };
      }
    } else if (kind === 'xamfra_corner') {
      lotW = 16.6; lotD = 16.4;
      streetMargin = 1.5;
      streetWallZ = r2(lotD / 2 - streetMargin);
      W = r2(rng(seed, 'W', 13.4, 14.2));
      D = r2(rng(seed, 'D', 13.0, 13.8));
      plinth = 0.32;
      storeys = pickW(seed, 'storeys', [[2, 4], [3, 6]]);
      hs = storeys === 3 ? [3.75, 3.4, 3.2] : [3.8, 3.45];
      bays = 3;
      cx = -0.5;
      frontZ = streetWallZ;
      cz = r2(frontZ - D / 2);
    } else if (kind === 'bruges_canal_house') {
      lotW = 14.8; lotD = 15.2;
      streetMargin = 1.4;
      streetWallZ = r2(lotD / 2 - streetMargin);
      const twin = u(seed, 'twinGable', 6) < 0.55;
      W = r2(twin ? rng(seed, 'W', 12.6, 13.4) : rng(seed, 'W', 9.4, 10.6));
      D = r2(rng(seed, 'D', 11.6, 12.4));
      plinth = 0.42;
      storeys = pickW(seed, 'storeys', [[2, 6], [3, 4]]);
      hs = storeys === 3 ? [3.55, 3.25, 3.0] : [3.6, 3.35];
      bays = twin ? 4 : 3;
      frontZ = streetWallZ;
      cz = r2(frontZ - D / 2);
      if (twin) {
        const w1 = r2(W * 0.53), w2 = r2(W - w1);
        wings = [
          { id: 'left', cx: r2(-W / 2 + w1 / 2), cz: cz, w: w1, d: D },
          { id: 'right', cx: r2(W / 2 - w2 / 2), cz: cz, w: w2, d: D }
        ];
      }
    } else if (kind === 'nola_gallery_mansion') {
      lotW = 21.6; lotD = 21.6;
      streetMargin = 2.4;
      streetWallZ = r2(lotD / 2 - streetMargin);
      W = r2(rng(seed, 'W', 17.4, 18.8));
      D = r2(rng(seed, 'D', 9.6, 10.4));
      plinth = 0.42;
      storeys = pickW(seed, 'storeys', [[2, 5], [3, 5]]);
      hs = storeys === 3 ? [3.95, 3.6, 3.3] : [4.1, 3.75];
      bays = 5;
      frontZ = streetWallZ;
      cz = r2(frontZ - D / 2);
      hasRearGarden = true;
      const gdD = r2((cz - D / 2) - (-lotD / 2 + 0.6));
      courtyard = { cx: 0, cz: r2(-lotD / 2 + 0.5 + gdD / 2), w: r2(W - 1.2), d: r2(gdD - 0.6) };
    } else {
      /* baroque_palacio */
      lotW = 24.8; lotD = 22.8;
      streetMargin = 1.6;
      streetWallZ = r2(lotD / 2 - streetMargin);
      W = r2(rng(seed, 'W', 21.6, 22.8));
      D = r2(rng(seed, 'D', 19.6, 20.4));
      plinth = 0.46;
      storeys = 2;
      hs = [4.15, 3.85];
      bays = 5;
      frontZ = streetWallZ;
      cz = r2(frontZ - D / 2);
      const frontD = 6.4, backD = 6.0, cloisterW = 4.6, midD = r2(D - frontD - backD);
      const frontCz = r2(frontZ - frontD / 2);
      const backCz = r2(cz - D / 2 + backD / 2);
      const midCz = r2((frontCz - frontD / 2 + backCz + backD / 2) / 2);
      wings = [
        { id: 'front', cx: 0, cz: frontCz, w: W, d: frontD },
        { id: 'back', cx: 0, cz: backCz, w: W, d: backD },
        { id: 'west', cx: r2(-W / 2 + cloisterW / 2), cz: midCz, w: cloisterW, d: midD },
        { id: 'east', cx: r2(W / 2 - cloisterW / 2), cz: midCz, w: cloisterW, d: midD }
      ];
      courtyard = { cx: 0, cz: midCz, w: r2(W - 2 * cloisterW - 0.4), d: r2(midD - 0.4) };
    }

    const bayW = r2(W / bays);
    const F = {
      kind: kind, W: W, D: D, cx: cx, cz: cz, plinth: plinth,
      storeys: storeys, hs: hs, bays: bays, bayW: bayW,
      frontWallFlush: frontWallFlush, streetMargin: streetMargin,
      streetWallZ: streetWallZ, frontZ: frontZ,
      zocaloH: zocaloH, hasStringCourse: storeys >= 2 || wealth !== 'poor',
      hasCourtyard: hasCourtyard, hasRearGarden: hasRearGarden,
      canalWaterGate: kind === 'bruges_canal_house',
      chamferCorner: kind === 'xamfra_corner',
      wings: wings, courtyard: courtyard
    };
    return { lot: { w: lotW, d: lotD }, frame: F };
  }

  /* ---------------------------------------------------------------- styleOf */
  function styleOf(seed, wealth, F) {
    const M = WEALTH[wealth], S = {};
    S.wash = pickW(seed, 'wash', M.wash);
    S.shutter = pickW(seed, 'shutter', M.shutter);
    S.ironTone = M.ironTone ? pickW(seed, 'ironTone', M.ironTone) : 'charcoal';
    S.zocalo = pickW(seed, 'zocalo', M.zocalo);
    S.quoins = pickW(seed, 'quoins', M.quoins);
    S.win = pickW(seed, 'win', M.win);
    S.lit = wealth === 'rich';

    if (F.kind === 'bruges_canal_house') S.roof = 'roofSteppedGable';
    else if (F.kind === 'baroque_palacio') S.roof = 'roofEspadana';
    else if (F.kind === 'creole_cottage' || F.kind === 'shotgun_double') S.roof = 'roofClayGable';
    else if (F.kind === 'rookery_tenement') S.roof = 'roofClayHip';
    else S.roof = pickW(seed, 'roof', M.roof);

    if (F.kind === 'creole_cottage' || F.kind === 'shotgun_double') S.gallery = 'galStoopPorch';
    else if (F.kind === 'rookery_tenement') S.gallery = 'galTimberYard';
    else if (F.kind === 'xamfra_corner') S.gallery = 'galMirador';
    else if (F.kind === 'arcaded_row') S.gallery = pickW(seed, 'galArc', [['galIron1', 5], ['galBalconies', 5]]);
    else if (F.kind === 'zaguan_patio' || F.kind === 'bruges_canal_house') S.gallery = 'galBalconies';
    else if (F.kind === 'nola_gallery_mansion') S.gallery = F.storeys >= 3 ? 'galIron3' : 'galIron2';
    else S.gallery = 'galBalconies';

    if (F.kind === 'rookery_tenement') S.patio = 'patioWorking';
    else if (F.kind === 'zaguan_patio') S.patio = pickW(seed, 'patio', M.patio);
    else if (F.kind === 'baroque_palacio' || F.kind === 'nola_gallery_mansion') S.patio = 'patioPleasure';
    else S.patio = 'patioNone';

    if (F.kind === 'creole_cottage' || F.kind === 'rookery_tenement') S.door = 'doorWood';
    else if (F.kind === 'shotgun_double') S.door = 'doorTwinStoop';
    else if (F.kind === 'arcaded_row') S.door = 'doorShopArcade';
    else if (F.kind === 'zaguan_patio' || F.kind === 'xamfra_corner') S.door = 'doorZaguan';
    else if (F.kind === 'bruges_canal_house') S.door = 'doorCanalGate';
    else if (F.kind === 'nola_gallery_mansion') S.door = 'doorFrenchFan';
    else S.door = 'doorMixtilinear';

    S.doorBay = F.kind === 'xamfra_corner' ? 0 : Math.floor(F.bays / 2);
    return S;
  }

  /* ---------------------------------------------------------------- fill */
  function fill(seed, wealth, F, S) {
    const slots = {
      zocalo: S.zocalo,
      quoins: S.quoins,
      'F.roof': S.roof,
      gallery: S.gallery,
      patio: S.patio
    };
    for (let st = 0; st < F.storeys; st++) {
      for (let b = 0; b < F.bays; b++) {
        slots['F.' + st + '.' + b] = (st === 0 && b === S.doorBay) ? S.door : S.win;
      }
    }
    return slots;
  }

  function needOf(H) {
    const F = H.frame, gPart = PARTS[H.slots.gallery];
    const proj = gPart && gPart.proj != null ? gPart.proj : 0;
    const front = r2(Math.max(proj, F.plinth >= 0.4 ? 0.85 : 0.45));
    const right = F.chamferCorner ? 1.05 : 0.35;
    return { front: front, right: right, w: r2(F.W), d: r2(F.D) };
  }

  function extraTris(H) {
    const F = H.frame;
    return (F.wings ? F.wings.length * 360 : 0) + (F.chamferCorner ? 520 : 0) + (F.canalWaterGate ? 280 : 0);
  }

  /* ---------------------------------------------------------------- interior (seed-qualified hollow rooms) */
  const WALL_T = { poor: 0.25, middle: 0.28, rich: 0.30 };
  const IXW = { poor: 0.2, middle: 0.5, rich: 0.8 };
  const SLAB = 0.25;

  function levelsOf(F) {
    const out = [];
    for (let i = 0; i < F.storeys; i++) {
      out.push({ h: r2(i + 1 < F.storeys ? F.hs[i] - SLAB : F.hs[i] - 0.15) });
    }
    return out;
  }

  function interior(H, E) {
    const F = H.frame, S = H.style, wt = WALL_T[H.wealth];
    const lvs = levelsOf(F);
    const key = 'mar_mod_' + H.wealth + '@' + H.seed;
    const bodies = [];
    let units = 1;
    let types = ['single-family dwelling'];

    if (F.kind === 'creole_cottage') {
      const dx = r3(F.cx - F.W * 0.18);
      bodies.push({
        id: 'cottage', poly: rect(F.W, F.D, F.cx, F.cz), y: F.plinth, wall: wt, roof: 'gable',
        levels: lvs, doors: [{ at: [dx, r3(F.cz + F.D / 2)], w: 1.1 }],
        program: [['living', 'kitchen', 'bedroom']]
      });
    } else if (F.kind === 'shotgun_double') {
      units = 2; types = ['multi-family dwelling'];
      const dOff = r3(F.W * 0.22);
      bodies.push({
        id: 'double', poly: rect(F.W, F.D, F.cx, F.cz), y: F.plinth, wall: wt, roof: 'gable',
        levels: lvs,
        doors: [{ at: [r3(F.cx - dOff), r3(F.cz + F.D / 2)], w: 1.05 }, { at: [r3(F.cx + dOff), r3(F.cz + F.D / 2)], w: 1.05 }],
        program: [['living', 'kitchen', 'bedroom', 'bedroom']]
      });
    } else if (F.kind === 'rookery_tenement') {
      units = 3; types = ['multi-family dwelling'];
      const rw = F.wings[0], ww = F.wings[1], ew = F.wings[2];
      bodies.push({
        id: 'rear', poly: rect(rw.w, rw.d, rw.cx, rw.cz), y: F.plinth, wall: wt, roof: 'hip',
        levels: lvs, doors: [{ at: [0, r3(rw.cz + rw.d / 2)], w: 1.15 }],
        program: F.storeys === 3 ? [['living', 'kitchen', 'bedroom'], ['dormitory', 'bedroom'], ['dormitory', 'bedroom']] : [['living', 'kitchen', 'bedroom'], ['dormitory', 'bedroom']]
      });
      bodies.push({
        id: 'west', poly: rect(ww.w, ww.d, ww.cx, ww.cz), y: F.plinth, wall: wt, roof: 'hip',
        levels: lvs, doors: [{ at: [ww.cx, r3(ww.cz + ww.d / 2)], w: 1.1 }],
        program: F.storeys === 3 ? [['living', 'kitchen'], ['bedroom'], ['dormitory']] : [['living', 'kitchen'], ['bedroom']]
      });
      bodies.push({
        id: 'east', poly: rect(ew.w, ew.d, ew.cx, ew.cz), y: F.plinth, wall: wt, roof: 'hip',
        levels: lvs, doors: [{ at: [ew.cx, r3(ew.cz + ew.d / 2)], w: 1.1 }],
        program: F.storeys === 3 ? [['living', 'kitchen'], ['bedroom'], ['dormitory']] : [['living', 'kitchen'], ['bedroom']]
      });
    } else if (F.kind === 'arcaded_row') {
      types = ['market/shop', 'single-family dwelling'];
      bodies.push({
        id: 'row', poly: rect(F.W, F.D, F.cx, F.cz), y: F.plinth, wall: wt, roof: 'flat',
        levels: lvs, doors: [{ at: [0, r3(F.cz + F.D / 2)], w: 2.1 }],
        program: F.storeys === 3 ? [['shop', 'store', 'kitchen'], ['living', 'study'], ['bedroom', 'bedroom']] : [['shop', 'kitchen', 'store'], ['living', 'bedroom', 'bedroom']]
      });
    } else if (F.kind === 'zaguan_patio') {
      const fw = F.wings[0];
      bodies.push({
        id: 'front', poly: rect(fw.w, fw.d, fw.cx, fw.cz), y: F.plinth, wall: wt, roof: 'hip',
        levels: lvs, doors: [{ at: [0, r3(fw.cz + fw.d / 2)], w: 2.2 }],
        program: [['antechamber', 'living', 'kitchen'], ['bedroom', 'bedroom', 'study']]
      });
    } else if (F.kind === 'xamfra_corner') {
      const dx = r3(F.cx - F.W * 0.2);
      bodies.push({
        id: 'corner', poly: rect(F.W, F.D, F.cx, F.cz), y: F.plinth, wall: wt, roof: 'flat',
        levels: lvs, doors: [{ at: [dx, r3(F.cz + F.D / 2)], w: 2.1 }],
        program: F.storeys === 3 ? [['antechamber', 'living', 'kitchen', 'store'], ['hall', 'study', 'living'], ['bedroom', 'bedroom', 'bedroom']] : [['antechamber', 'living', 'kitchen'], ['bedroom', 'bedroom', 'study']]
      });
    } else if (F.kind === 'bruges_canal_house') {
      if (F.wings && F.wings.length === 2) {
        units = 2; types = ['market/shop', 'multi-family dwelling'];
        const lw = F.wings[0], rw2 = F.wings[1];
        bodies.push({
          id: 'left', poly: rect(lw.w, lw.d, lw.cx, lw.cz), y: F.plinth, wall: wt, roof: 'gable',
          levels: lvs, doors: [{ at: [lw.cx, r3(lw.cz + lw.d / 2)], w: 1.85 }],
          program: F.storeys === 3 ? [['shop', 'kitchen'], ['living', 'study'], ['bedroom', 'bedroom']] : [['shop', 'kitchen'], ['living', 'bedroom']]
        });
        bodies.push({
          id: 'right', poly: rect(rw2.w, rw2.d, rw2.cx, rw2.cz), y: F.plinth, wall: wt, roof: 'gable',
          levels: lvs, doors: [{ at: [rw2.cx, r3(rw2.cz + rw2.d / 2)], w: 1.85 }],
          program: F.storeys === 3 ? [['store', 'kitchen'], ['living', 'bedroom'], ['bedroom']] : [['store', 'kitchen'], ['living', 'bedroom']]
        });
      } else {
        types = ['market/shop', 'single-family dwelling'];
        bodies.push({
          id: 'canal', poly: rect(F.W, F.D, F.cx, F.cz), y: F.plinth, wall: wt, roof: 'gable',
          levels: lvs, doors: [{ at: [r3(F.cx - 1.2), r3(F.cz + F.D / 2)], w: 1.95 }],
          program: F.storeys === 3 ? [['shop', 'store', 'kitchen'], ['living', 'study'], ['bedroom', 'bedroom']] : [['shop', 'kitchen', 'store'], ['living', 'bedroom', 'bedroom']]
        });
      }
    } else if (F.kind === 'nola_gallery_mansion') {
      bodies.push({
        id: 'mansion', poly: rect(F.W, F.D, F.cx, F.cz), y: F.plinth, wall: wt, roof: 'hip',
        levels: lvs, doors: [{ at: [0, r3(F.cz + F.D / 2)], w: 2.3 }],
        program: F.storeys === 3 ? [['hall', 'kitchen'], ['living', 'study'], ['bedroom', 'bedroom']] : [['hall', 'kitchen'], ['bedroom', 'bedroom', 'study']]
      });
    } else {
      /* baroque_palacio */
      const fw2 = F.wings[0], bw2 = F.wings[1];
      bodies.push({
        id: 'front', poly: rect(fw2.w, fw2.d, fw2.cx, fw2.cz), y: F.plinth, wall: wt, roof: 'flat',
        levels: lvs, doors: [{ at: [0, r3(fw2.cz + fw2.d / 2)], w: 2.6 }],
        program: [['antechamber', 'hall'], ['library', 'study']]
      });
      bodies.push({
        id: 'back', poly: rect(bw2.w, bw2.d, bw2.cx, bw2.cz), y: F.plinth, wall: wt, roof: 'flat',
        levels: lvs, doors: [{ at: [0, r3(bw2.cz + bw2.d / 2)], w: 2.1 }],
        program: [['living', 'kitchen'], ['bedroom', 'bedroom']]
      });
    }

    const item = {
      key: key, set: 'marr-mod', name: 'Modular Marr ' + F.kind + ' (' + H.wealth + ')',
      culture: 'iziz', wealth: IXW[H.wealth], types: types,
      lot: [H.lot.w, H.lot.d], bodies: bodies, rooms: [], units: units,
      residence: true, house: H.id,
      note: 'Porta Marr modular house (' + F.kind + ', ' + F.storeys + ' st, patio ' + S.patio + ')'
    };
    if (E && !E.fits(item) && bodies.length) {
      /* fallback simpler partition count if a narrow wing warned or dropped */
      item.units = 1;
      for (let bi = 0; bi < bodies.length; bi++) {
        bodies[bi].program = bodies[bi].levels.map(function (_, li) {
          return li === 0 ? ['living', 'kitchen'] : ['bedroom'];
        });
      }
    }
    return item;
  }

  /* ---------------------------------------------------------------- architectural rules */
  const RULES = {
    'known part': function (H) {
      return Object.keys(H.slots).filter(function (k) { return !PARTS[H.slots[k]]; }).map(function (k) { return k + ' ' + H.slots[k]; });
    },
    'part in its slot': function (H) {
      return Object.keys(H.slots).filter(function (k) {
        const p = PARTS[H.slots[k]]; if (!p) return false;
        if (k === 'zocalo') return p.slot !== 'zocalo';
        if (k === 'quoins') return p.slot !== 'quoins';
        if (k === 'F.roof') return p.slot !== 'roof';
        if (k === 'gallery') return p.slot !== 'gallery';
        if (k === 'patio') return p.slot !== 'patio';
        if (/^F\.\d+\.\d+$/.test(k)) {
          const st = +k.split('.')[1];
          if (p.slot === 'door') return st !== 0;
          return p.slot !== 'window';
        }
        return true;
      });
    },
    'wealth tier allowed': function (H) {
      return Object.keys(H.slots).filter(function (k) {
        const p = PARTS[H.slots[k]];
        return p && p.wealth.indexOf(H.wealth) < 0;
      });
    },
    'continuous colonial street-wall on middle & rich': function (H) {
      if (H.wealth === 'poor') return [];
      const F = H.frame, bad = [];
      if (!F.frontWallFlush) bad.push('frontWallFlush must be true on ' + H.wealth);
      if (Math.abs(F.frontZ - F.streetWallZ) > 0.02) bad.push('frontZ ' + F.frontZ + ' != streetWallZ ' + F.streetWallZ);
      if (!(F.zocaloH >= 0.9 && F.zocaloH <= 1.2)) bad.push('zocaloH ' + F.zocaloH + ' outside 0.9-1.2 m');
      const zp = PARTS[H.slots.zocalo];
      if (!zp || !zp.zocalo) bad.push('missing painted zocalo on ' + H.wealth);
      const qp = PARTS[H.slots.quoins];
      if (!qp || !qp.cantera) bad.push('missing maCantera corner quoins on ' + H.wealth);
      if (!F.hasStringCourse) bad.push('missing aligned string course on ' + H.wealth);
      const rp = PARTS[H.slots['F.roof']];
      if (!rp || !rp.colonial) bad.push('non-colonial roof on ' + H.wealth);
      if (rp && rp.canal && F.kind !== 'bruges_canal_house') bad.push('stepped canal gable on non-canal frame ' + F.kind);
      return bad;
    },
    'courtyard frames populate inhabited courtyards': function (H) {
      const F = H.frame, pp = PARTS[H.slots.patio], bad = [];
      if (COURTYARD_FRAMES[F.kind]) {
        if (!F.hasCourtyard || !F.courtyard) bad.push(F.kind + ' missing courtyard geometry');
        if (!pp || !pp.inhabited) bad.push(F.kind + ' missing inhabited patio (' + H.slots.patio + ')');
        if (F.kind === 'rookery_tenement' && (!pp || pp.kind !== 'working')) bad.push('rookery_tenement must populate working yard');
        if (F.kind === 'baroque_palacio' && (!pp || pp.kind !== 'pleasure')) bad.push('baroque_palacio must populate pleasure court');
      }
      return bad;
    },
    'electric light on rich only': function (H) {
      if (H.wealth === 'poor' && H.style.lit) return ['poor house cannot be electrically lit'];
      if (H.wealth === 'middle' && H.style.lit) return ['middle house cannot be electrically lit'];
      if (H.wealth === 'rich' && !H.style.lit) return ['rich house must be lit'];
      return [];
    },
    'colonial streets forbid brutalist/futuristic/salvage/thatch grafts': function (H) {
      if (H.wealth === 'poor' || !H.grafts) return [];
      const bad = [];
      for (const sl of Object.keys(H.grafts)) {
        const dp = KMH.donorPart(H.grafts[sl]);
        if (dp && dp.tags && dp.tags.some(function (t) { return COLONIAL_FORBID_TAGS.indexOf(t) >= 0; })) {
          bad.push(sl + ': forbidden tag on ' + dp.id);
        }
      }
      return bad;
    },
    'on its lot': function (H) {
      const F = H.frame, n = H.need, bad = [];
      if (F.cx - F.W / 2 < -H.lot.w / 2 - 1e-6 || F.cx + F.W / 2 > H.lot.w / 2 + 1e-6) bad.push('width past lot');
      const frontSpace = H.lot.d / 2 - F.frontZ;
      if (n.front > frontSpace + 1e-6) bad.push('front needs ' + n.front + ', has ' + r2(frontSpace));
      if (F.cz - F.D / 2 < -H.lot.d / 2 - 1e-6) bad.push('back past lot');
      return bad;
    },
    'under triangle cap': function (H) {
      return H.tris > CAP[H.wealth] ? ['tris ' + H.tris + ' > ' + CAP[H.wealth]] : [];
    }
  };

  function signature(H) {
    const F = H.frame, S = H.style, ks = Object.keys(H.slots).sort();
    const gk = H.grafts ? Object.keys(H.grafts).sort() : [];
    const gStr = gk.length ? '~' + gk.map(function (k) { return k + '=' + H.grafts[k]; }).join(',') : '';
    return [H.wealth, F.kind, F.storeys, S.wash, S.shutter].join('/') + '|' +
      ks.map(function (k) { return k + '=' + H.slots[k]; }).join(',') + gStr;
  }

  const E = KMH.create({
    name: 'MARMOD', idPrefix: 'marmod-', kitId: 'marr', defaultWealth: 'middle',
    lockedSlots: ['frame', 'zocalo', 'quoins', 'F.roof', 'gallery', 'patio'],
    graftSlots: GRAFT_SLOTS,
    parts: PARTS, wealth: WEALTH, cap: CAP, frameTris: FRAME_TRIS,
    frameOf: frameOf, styleOf: styleOf, fill: fill, needOf: needOf,
    extraTris: extraTris, interior: interior, rules: RULES, signature: signature
  });

  return Object.assign(E, { COURTYARD_FRAMES: COURTYARD_FRAMES, levelsOf: levelsOf });
})();
if (typeof module !== 'undefined') module.exports = MARMOD;
