/* ================================================================= WARDEN CLIFF: modular pueblos, the record (88p, PLAN-MODULAR-HOUSES.md)
   [G data]: plain records and pure functions; no three.js, no DOM, no Math.random.
   Spec on core/modhouse (KMODHOUSE.create) + core/pueblo (KPUEBLO.house, KPUEBLO.furnish):
     1. Standing axis: ledge (2-3 st bench-lip/gallery dwelling), alcove (3 st overhang pueblo, line/L/kiva),
        civic (3-4 st bridgehead compound with kiva forecourt, chaitya portal, or 8-sided glazed-ochre platform).
     2. Two-tier kiln-fuel roof realism: glazed saffron-ochre tile (eaveTileG / octTileG) strictly restricted to civic;
        everyday ledge & alcove dwellings use ochre-slipped cedar shingles.
     3. Supports cliffDrawn: false (o.cliff && o.cliff.drawn === false) for placing against world risers. */
var WDMOD = (function () {
  'use strict';
  var KMH = typeof KMODHOUSE !== 'undefined' ? KMODHOUSE : require('../../../core/modhouse/10-core-modhouse.js');
  if (typeof KRAND === 'undefined' && typeof require === 'function') {
    require('../../../core/rand/08-core-rand.js');
  }
  if (typeof KSPACE === 'undefined' && typeof require === 'function') {
    require('../../../core/space/20-core-space.js');
  }
  if (typeof KPUEBLO === 'undefined' && typeof require === 'function') {
    require('../../../core/pueblo/10-pueblo-plan.js');
    require('../../../core/pueblo/20-pueblo-access.js');
    require('../../../core/pueblo/30-pueblo-court.js');
    require('../../../core/pueblo/40-pueblo-rooms.js');
  }
  var u = KMH.u, pickW = KMH.pickW, rng = KMH.rng, irng = KMH.irng, r2 = KMH.r2, r3 = KMH.r3;

  var STANDINGS = ['ledge', 'alcove', 'civic'];
  var ALL = ['ledge', 'alcove', 'civic'], AC = ['alcove', 'civic'], LA = ['ledge', 'alcove'], CV = ['civic'];

  /* Warden cliff-pueblo room furnishing table (valid kimr + generic catalog pieces) */
  var WD_FURN = {
    store: [
      { key: 'kimr_common_coiled_baskets', w: 1.12, d: 0.64, h: 0.68, at: 'wall', n: [1, 2] },
      { key: 'kimr_poor_olla_stand', w: 1.04, d: 0.64, h: 0.82, at: 'corner', n: [1, 1] },
      { key: 'generic_poor_store', w: 0.90, d: 0.60, h: 0.75, at: 'wall', p: 0.65 },
      { key: 'generic_poor_chest', w: 0.95, d: 0.52, h: 0.58, at: 'wall', p: 0.50 }
    ],
    home: [
      { key: 'generic_poor_bed', w: 1.00, d: 1.95, h: 0.55, at: 'back', n: [1, 1] },
      { key: 'generic_poor_hearth', w: 1.20, d: 0.70, h: 1.40, at: 'corner', n: [1, 1] },
      { key: 'kimr_common_coiled_baskets', w: 1.12, d: 0.64, h: 0.68, at: 'wall', n: [1, 1] },
      { key: 'kimr_poor_olla_stand', w: 1.04, d: 0.64, h: 0.82, at: 'corner', p: 0.65 },
      { key: 'generic_poor_stool', w: 0.42, d: 0.42, h: 0.45, at: 'centre', n: [1, 2] },
      { key: 'generic_poor_lamp', w: 0.36, d: 0.36, h: 1.10, at: 'corner', p: 0.55 }
    ],
    tea: [
      { key: 'generic_poor_table', w: 1.50, d: 0.80, h: 0.76, at: 'centre', n: [1, 1] },
      { key: 'generic_poor_bench', w: 1.30, d: 0.42, h: 0.48, at: 'wall', n: [1, 2] },
      { key: 'kimr_poor_olla_stand', w: 1.04, d: 0.64, h: 0.82, at: 'corner', n: [1, 1] },
      { key: 'generic_poor_lamp', w: 0.36, d: 0.36, h: 1.10, at: 'corner', n: [1, 1] }
    ],
    hero: [
      { key: 'generic_poor_bed', w: 1.00, d: 1.95, h: 0.55, at: 'wall', n: [1, 1] },
      { key: 'generic_poor_table', w: 1.50, d: 0.80, h: 0.76, at: 'back', n: [1, 1] },
      { key: 'generic_poor_bench', w: 1.30, d: 0.42, h: 0.48, at: 'wall', n: [1, 1] },
      { key: 'generic_poor_chest', w: 0.95, d: 0.52, h: 0.58, at: 'wall', n: [1, 1] },
      { key: 'kimr_common_coiled_baskets', w: 1.12, d: 0.64, h: 0.68, at: 'corner', n: [1, 1] },
      { key: 'generic_poor_lamp', w: 0.36, d: 0.36, h: 1.10, at: 'corner', n: [1, 2] }
    ]
  };

  var PARTS = {
    /* cliff masonry & wash */
    wallSand:       { slot: 'wall', wealth: ALL, tris: 420, name: 'warm coursed South Rim sandstone' },
    wallOchreTop:   { slot: 'wall', wealth: AC, tris: 520, name: 'sandstone lower storeys with yellow-ochre plastered upper tier' },
    wallCarved:     { slot: 'wall', wealth: CV, tris: 680, civicOnly: true, name: 'carved chaitya sandstone with ochre plaster & red-lacquer trim' },

    /* vigas & eave brackets */
    vigaCedar:      { slot: 'viga', wealth: ALL, tris: 320, name: 'peeled South Rim cedar pole vigas' },
    vigaLacq:       { slot: 'viga', wealth: AC, tris: 440, name: 'cave-madder red-stained cedar vigas and corbel blocks' },

    /* terrace rails & parapets */
    paraSand:       { slot: 'parapet', wealth: ALL, tris: 260, name: 'low sandstone terrace coping' },
    paraBamboo:     { slot: 'parapet', wealth: ALL, tris: 480, name: 'cedar rail with jade-bamboo lozenge lattice' },
    paraBalus:      { slot: 'parapet', wealth: CV, tris: 620, civicOnly: true, name: 'pale carved-stone balustrade with verdigris post caps' },

    /* T-doors (2.1 m Warden height) */
    tdoorCedar:     { slot: 'tdoor', wealth: ALL, tris: 220, name: 'cedar-lintel 2.1 m T-doorway' },
    tdoorLacq:      { slot: 'tdoor', wealth: AC, tris: 340, name: 'red-lacquered cedar T-doorway with carved jambs' },
    tdoorShoe:      { slot: 'tdoor', wealth: CV, tris: 520, civicOnly: true, name: 'T-doorway crowned by carved sandstone gavaksa horseshoe relief' },

    /* eave / porch / pavilion roof (kiln-fuel rule: glazed tile strictly civic) */
    eaveNone:       { slot: 'eave', wealth: LA, tris: 0, name: 'open cliff terrace under rock overhang' },
    eaveShingle:    { slot: 'eave', wealth: ALL, tris: 480, name: 'ochre-slipped cedar shingle terrace lean-to' },
    eaveTileG:      { slot: 'eave', wealth: CV, tris: 740, civicOnly: true, name: 'saffron-ochre glazed-tile eave with verdigris ridge finials' },

    /* forecourt / cliff feature */
    foreLedge:      { slot: 'fore', wealth: LA, tris: 420, name: 'walled sandstone bench-lip ledge' },
    foreGallery:    { slot: 'fore', wealth: ALL, tris: 2400, name: 'cantilevered cedar stilt-gallery cliff walk' },
    foreKiva:       { slot: 'fore', wealth: AC, tris: 3600, name: 'paved forecourt with Hall-lineage round sandstone/ochre kiva' },
    foreOctagon:    { slot: 'fore', wealth: CV, tris: 5200, civicOnly: true, name: 'cantilevered 8-sided glazed-ochre covered platform overlook' },

    /* rock-cut facade dress */
    dressBaskets:   { slot: 'dress', wealth: ALL, tris: 260, name: 'woven willow hoist baskets and wallhemp rope coils' },
    dressGavaksa:   { slot: 'dress', wealth: AC, tris: 640, name: 'carved blind gavaksa horseshoe arch frieze on cliff flank' },
    dressChaitya:   { slot: 'dress', wealth: CV, tris: 1800, civicOnly: true, name: 'rock-cut horseshoe chaitya shrine portal beside the rooms' },
    dressTeaRack:   { slot: 'dress', wealth: AC, tris: 320, name: 'bamboo Mist-tea & fig drying trays on terrace' }
  };

  var WEALTH = {
    ledge: {
      frame: [['ledge_line', 6], ['ledge_gal', 4]],
      wall: [['wallSand', 10]],
      viga: [['vigaCedar', 10]],
      parapet: [['paraSand', 6], ['paraBamboo', 4]],
      tdoor: [['tdoorCedar', 10]],
      eave: [['eaveShingle', 6], ['eaveNone', 4]],
      fore: [['foreLedge', 6], ['foreGallery', 4]],
      dress: [['dressBaskets', 10]]
    },
    alcove: {
      frame: [['alcove_line', 4], ['alcove_ell', 3], ['alcove_kiva', 3]],
      wall: [['wallOchreTop', 7], ['wallSand', 3]],
      viga: [['vigaCedar', 5], ['vigaLacq', 5]],
      parapet: [['paraSand', 4], ['paraBamboo', 6]],
      tdoor: [['tdoorCedar', 5], ['tdoorLacq', 5]],
      eave: [['eaveShingle', 7], ['eaveNone', 3]],
      fore: [['foreGallery', 4], ['foreKiva', 4], ['foreLedge', 2]],
      dress: [['dressGavaksa', 4], ['dressTeaRack', 3], ['dressBaskets', 3]]
    },
    civic: {
      frame: [['civic_kiva_court', 4], ['civic_chaitya_alcove', 3], ['civic_oct_overlook', 3]],
      wall: [['wallCarved', 6], ['wallOchreTop', 4]],
      viga: [['vigaLacq', 8], ['vigaCedar', 2]],
      parapet: [['paraBalus', 6], ['paraBamboo', 4]],
      tdoor: [['tdoorShoe', 6], ['tdoorLacq', 4]],
      eave: [['eaveTileG', 8], ['eaveShingle', 2]],
      fore: [['foreKiva', 4], ['foreOctagon', 4], ['foreGallery', 2]],
      dress: [['dressChaitya', 4], ['dressGavaksa', 4], ['dressTeaRack', 2]]
    }
  };

  var CAP = { ledge: 65000, alcove: 120000, civic: 175000 };
  var FRAME_TRIS = { ledge: 12000, alcove: 28000, civic: 46000 };

  function normalizeStanding(w, o) {
    if (o && o.standing && STANDINGS.indexOf(o.standing) >= 0) return o.standing;
    if (STANDINGS.indexOf(w) >= 0) return w;
    if (w === 'poor') return 'ledge';
    if (w === 'rich') return 'civic';
    return 'alcove';
  }

  function frameOf(seed, standing, kind, o) {
    o = o || {};
    var cliffDrawn = o.cliffDrawn == null ? !(o.cliff && o.cliff.drawn === false) : !!o.cliffDrawn;
    var along = r2(rng(seed, 'along', 3.7, 4.1)), deep = r2(rng(seed, 'deep', 3.6, 4.0)), storeyH = r2(rng(seed, 'sh', 2.45, 2.65));
    var world = ((seed ^ 0x77d13c) >>> 0) || 1;
    var id = 'wdmod-' + standing + '-' + (seed >>> 0);
    var sp = {
      id: id, world: world, along: along, deep: deep, storey: storeyH,
      people: 2.2, popMax: 500, ladderEvery: 2, kivas: { great: [], small: 0 }
    };
    var maxSt = 3, estW = 20, estD = 16, estCells = 12;

    if (kind === 'ledge_line' || kind === 'ledge_gal') {
      var segs = irng(seed, 'segs', 3, 4);
      maxSt = irng(seed, 'st', 2, 3);
      sp.shape = 'line'; sp.segs = segs; sp.rows = 2; sp.maxStoreys = maxSt; sp.ragged = 0.06; sp.yard = 2.8; sp.hero = false;
      estW = segs * along; estD = 2 * deep + 3.0; estCells = segs * 2;
    } else if (kind === 'alcove_ell') {
      var pw = irng(seed, 'pw', 8, 10), pd = irng(seed, 'pd', 7, 9);
      maxSt = 3;
      sp.shape = 'L'; sp.pw = pw; sp.pd = pd; sp.rows = 2; sp.sideRows = 2; sp.maxStoreys = maxSt; sp.ragged = 0.06; sp.hero = true;
      estW = pw + 2 * deep; estD = pd + 2 * deep; estCells = 14;
    } else if (kind === 'alcove_line' || kind === 'alcove_kiva') {
      var segs2 = irng(seed, 'segs', 4, 6);
      maxSt = 3;
      sp.shape = 'line'; sp.segs = segs2; sp.rows = 3; sp.maxStoreys = maxSt; sp.ragged = 0.07; sp.yard = 3.2; sp.hero = true;
      estW = segs2 * along; estD = 3 * deep + 3.2; estCells = segs2 * 3;
    } else if (kind === 'civic_kiva_court') {
      var pw2 = irng(seed, 'pw', 10, 12), pd2 = irng(seed, 'pd', 8, 10);
      maxSt = irng(seed, 'st', 3, 4);
      sp.shape = 'U'; sp.pw = pw2; sp.pd = pd2; sp.rows = 3; sp.sideRows = 2; sp.maxStoreys = maxSt; sp.ragged = 0.05; sp.hero = true;
      estW = pw2 + 4 * deep; estD = pd2 + 3 * deep; estCells = 26;
    } else {
      /* civic_chaitya_alcove or civic_oct_overlook */
      var segs3 = irng(seed, 'segs', 5, 6);
      maxSt = irng(seed, 'st', 3, 4);
      sp.shape = 'line'; sp.segs = segs3; sp.rows = 3; sp.maxStoreys = maxSt; sp.ragged = 0.05; sp.yard = 3.6; sp.hero = true;
      estW = segs3 * along + (kind === 'civic_chaitya_alcove' ? 7.5 : 0);
      estD = 3 * deep + 3.6; estCells = segs3 * 3;
    }

    var foreExtraD = (standing === 'civic' || kind === 'alcove_kiva') ? 9.5 : 4.2;
    var cliffBack = cliffDrawn ? 4.4 : 0.6;
    var lotW = r2(estW + (cliffDrawn ? 9.6 : 2.8));
    var lotD = r2(estD + foreExtraD + cliffBack);
    var totH = r2(maxSt * storeyH + (cliffDrawn ? 10.2 : 3.2));

    return {
      lot: { w: lotW, d: lotD },
      frame: {
        kind: kind, standing: standing, cliffDrawn: cliffDrawn,
        puebloSpec: sp, shape: sp.shape, maxStoreys: maxSt, storeyH: storeyH,
        along: along, deep: deep, estCells: estCells,
        w: lotW, d: lotD, H: totH
      }
    };
  }

  function styleOf(seed, standing, F, o) {
    o = o || {};
    var M = WEALTH[standing], S = {};
    S.standing = standing;
    S.cliffDrawn = F.cliffDrawn;
    S.wall = pickW(seed, 'wall', M.wall);
    S.viga = pickW(seed, 'viga', M.viga);
    S.parapet = pickW(seed, 'parapet', M.parapet);
    S.tdoor = pickW(seed, 'tdoor', M.tdoor);
    S.eave = pickW(seed, 'eave', M.eave);
    S.fore = F.kind === 'ledge_gal' ? 'foreGallery' :
      F.kind === 'alcove_kiva' || F.kind === 'civic_kiva_court' ? 'foreKiva' :
      F.kind === 'civic_oct_overlook' ? 'foreOctagon' :
      pickW(seed, 'fore', M.fore);
    S.dress = [F.kind === 'civic_chaitya_alcove' ? 'dressChaitya' : pickW(seed, 'dress.0', M.dress)];
    if (standing !== 'ledge') {
      var dpool2 = M.dress.filter(function (e) { return e[0] !== S.dress[0]; });
      if (dpool2.length) S.dress.push(pickW(seed, 'dress.1', dpool2));
    }
    return S;
  }

  function fill(seed, standing, F, S) {
    var slots = {
      'W.body': S.wall,
      'W.viga': S.viga,
      'R.parapet': S.parapet,
      'O.tdoor': S.tdoor,
      'R.eave': S.eave,
      'F.fore': S.fore
    };
    for (var i = 0; i < S.dress.length; i++) slots['D.' + i] = S.dress[i];
    return slots;
  }

  function needOf(H) { return { w: H.frame.w, d: H.frame.d, h: H.frame.H }; }
  function extraTris(H) {
    var F = H.frame;
    return F.estCells * F.maxStoreys * 560 + (F.cliffDrawn ? 4200 : 600);
  }

  function interior(H) {
    var F = H.frame, key = 'wd-mod-' + H.wealth + '@' + H.seed;
    return {
      key: key, set: 'warden-mod', name: 'Modular Warden ' + F.kind + ' (' + H.wealth + ')',
      culture: 'warden', wealth: H.wealth === 'civic' ? 0.85 : H.wealth === 'alcove' ? 0.55 : 0.30,
      types: ['dwelling-multi'], lot: [H.lot.w, H.lot.d], bodies: [], rooms: [],
      pueblo: { shape: F.shape, maxStoreys: F.maxStoreys, fore: H.slots['F.fore'] },
      units: 1, residence: true, skip: 'furnished by KPUEBLO.furnish (WD_FURN)', house: H.id,
      note: 'Hollow South Rim Warden cliff-pueblo rooms furnished via WD_FURN'
    };
  }

  /* ---------------------------------------------------------------- full KPUEBLO plan + alcove/forecourt site record */
  var _planCache = {};

  function wdModEdge(c, side) {
    var e = KPUEBLO.edgeOf(c, side), n = KPUEBLO.outN(e[0], e[1], [c.cx, c.cz]);
    var L = Math.hypot(e[1][0] - e[0][0], e[1][1] - e[0][1]) || 1;
    return {
      a: e[0], b: e[1], m: [(e[0][0] + e[1][0]) / 2, (e[0][1] + e[1][1]) / 2],
      t: [(e[1][0] - e[0][0]) / L, (e[1][1] - e[0][1]) / L],
      n: n, L: L, ry: Math.atan2(n[0], n[1])
    };
  }

  function makeCliffBeds(w, x0, x1, z0, zf, y0, y1) {
    var beds = [], y = y0, j = 0;
    while (y < y1 - 0.05) {
      var h = Math.min(y1 - y, 1.15 + KRAND.unit(KRAND.hash(w | 0, j, 1, 11)) * 1.05);
      beds.push({
        y0: r3(y), y1: r3(y + h),
        set: r3(KRAND.unit(KRAND.hash(w | 0, j, 2, 11)) * 0.42),
        dark: KRAND.unit(KRAND.hash(w | 0, j, 3, 11)) < 0.3
      });
      y += h; j++;
    }
    return { x0: x0, x1: x1, z0: z0, zf: zf, y0: y0, y1: y1, beds: beds };
  }

  function planOf(H, o) {
    o = o || {};
    var F = H.frame;
    var cliffDrawn = o.cliff && o.cliff.drawn === false ? false : F.cliffDrawn;
    var ck = H.id + ':' + H.seed + ':' + (cliffDrawn ? '1' : '0');
    if (_planCache[ck]) return _planCache[ck];

    var P = KPUEBLO.house(F.puebloSpec);
    var homeRooms = [];
    for (var i = 0; i < P.rooms.length; i++) {
      var rm = P.rooms[i];
      if (H.wealth !== 'civic' && rm.use === 'hero') rm.use = 'home';
      if (rm.use === 'home') homeRooms.push(rm);
    }
    if (H.wealth !== 'ledge' && homeRooms.length >= 2) {
      var ti = Math.floor(u(H.seed, 'teaRoom', 1) * homeRooms.length);
      homeRooms[ti].use = 'tea';
    }
    KPUEBLO.furnish(P, WD_FURN);

    var B = P.bounds, foreSlot = H.slots['F.fore'];
    var hasChaitya = H.slots['D.0'] === 'dressChaitya' || H.slots['D.1'] === 'dressChaitya';
    var hasGavaksa = H.slots['D.0'] === 'dressGavaksa' || H.slots['D.1'] === 'dressGavaksa';
    var chaityaSideX = hasChaitya ? r2(B.x1 + 3.4) : null;
    var x0 = r2(B.x0 - 2.8), x1 = r2((chaityaSideX != null ? chaityaSideX + 2.8 : B.x1 + 2.8));
    var back = r2(B.z0 - 0.45);
    var foreD = foreSlot === 'foreKiva' ? 8.8 : foreSlot === 'foreOctagon' ? 9.2 : foreSlot === 'foreGallery' ? 3.8 : 3.2;
    var lip = r2(B.z1 + foreD);
    var yB = r2(B.h + 2.2), yL = r2(B.h + 4.4), thick = 4.0;
    var wSeed = (F.puebloSpec.world + 900) | 0;

    var roof = [];
    for (var j = 0; j < 4; j++) {
      var tf = j / 3, rz1 = back + (B.z1 + 3.6 - back) * (0.58 + 0.14 * j);
      var ry0 = yB + (yL - yB) * tf * 0.6 - j * 0.14;
      roof.push({
        z0: back, z1: r3(rz1), y0: r3(ry0), y1: r3(ry0 + thick / 4 + 0.36),
        set: r3((KRAND.unit(KRAND.hash(wSeed, j, 4, 12)) - 0.5) * 0.45)
      });
    }

    var site = {
      cliffDrawn: cliffDrawn, back: back, lip: lip, x0: x0, x1: x1, yB: yB, yL: yL,
      cliff: cliffDrawn ? makeCliffBeds(wSeed, x0 - 1.8, x1 + 1.8, back - 3.8, back, 0, yL + thick + 2.4) : null,
      roof: roof,
      foreSlot: foreSlot,
      kiva: foreSlot === 'foreKiva' ? { x: 0, z: r2(B.z1 + 4.4), rad: H.wealth === 'civic' ? 3.6 : 3.2, wallH: 2.35 } : null,
      octagon: foreSlot === 'foreOctagon' ? { x: 0, z: r2(B.z1 + 4.6), R: 3.3, plinth: 0.72, colH: 2.75, roof: H.slots['R.eave'] === 'eaveTileG' ? 'tileG' : 'shingle' } : null,
      gallery: foreSlot === 'foreGallery' ? { x0: r2(B.x0), x1: r2(B.x1), z0: r2(B.z1 + 0.4), dw: 2.1, stiltsH: 2.6 } : null,
      chaitya: chaityaSideX != null ? { x: chaityaSideX, z: r2(back + 0.6), r: 1.55, yc: 3.4 } : null,
      gavaksas: []
    };

    if (hasGavaksa && cliffDrawn) {
      for (var gs = -1; gs <= 1; gs += 2) {
        var gx = gs < 0 ? x0 - 0.9 : x1 + 0.9;
        site.gavaksas.push({ x: r3(gx), y: 2.2, z: r3(back + 1.4), s: 0.48 });
        site.gavaksas.push({ x: r3(gx), y: 5.0, z: r3(back + 1.4), s: 0.44 });
      }
    }

    var minZ = cliffDrawn ? back - 3.8 : back - 0.5;
    var maxZ = lip + 0.8;
    var minX = cliffDrawn ? x0 - 1.8 : x0 - 0.4;
    var maxX = cliffDrawn ? x1 + 1.8 : x1 + 0.4;
    var maxH = cliffDrawn ? yL + thick + 2.4 : B.h + 2.6;
    site.box = { w: r2(maxX - minX + 0.8), d: r2(maxZ - minZ + 0.8), h: r2(maxH + 0.4) };
    site.off = [r3(-(minX + maxX) / 2), r3(-(minZ + maxZ) / 2)];

    var res = { plan: P, site: site };
    if (Object.keys(_planCache).length > 96) _planCache = {};
    _planCache[ck] = res;
    return res;
  }

  var RULES = {
    'known part': function (H) {
      return Object.keys(H.slots).filter(function (k) { return !PARTS[H.slots[k]]; }).map(function (k) { return k + ' ' + H.slots[k]; });
    },
    'part in its slot': function (H) {
      return Object.keys(H.slots).filter(function (k) {
        var p = PARTS[H.slots[k]]; if (!p) return false;
        if (k === 'W.body') return p.slot !== 'wall';
        if (k === 'W.viga') return p.slot !== 'viga';
        if (k === 'R.parapet') return p.slot !== 'parapet';
        if (k === 'O.tdoor') return p.slot !== 'tdoor';
        if (k === 'R.eave') return p.slot !== 'eave';
        if (k === 'F.fore') return p.slot !== 'fore';
        if (k.indexOf('D.') === 0) return p.slot !== 'dress';
        return true;
      });
    },
    'standing tier allowed': function (H) {
      return Object.keys(H.slots).filter(function (k) {
        var p = PARTS[H.slots[k]];
        return p && p.wealth.indexOf(H.wealth) < 0;
      });
    },
    'glazed-ochre tile & civic features strictly on civic tier (kiln-fuel realism)': function (H) {
      if (H.wealth === 'civic') return [];
      return Object.keys(H.slots).filter(function (k) {
        var p = PARTS[H.slots[k]];
        return p && p.civicOnly;
      }).map(function (k) { return H.slots[k] + ' on ' + H.wealth; });
    },
    'under triangle cap': function (H) {
      return H.tris > CAP[H.wealth] ? ['tris ' + H.tris + ' > ' + CAP[H.wealth]] : [];
    }
  };

  function signature(H) {
    var F = H.frame, ks = Object.keys(H.slots).sort();
    return [H.wealth, F.kind, F.maxStoreys, F.cliffDrawn ? 'cliff' : 'riser'].join('/') +
      '|' + ks.map(function (k) { return k + '=' + H.slots[k]; }).join(',');
  }

  var E = KMH.create({
    name: 'WDMOD', idPrefix: 'wdmod-', defaultWealth: 'alcove',
    parts: PARTS, wealth: WEALTH, cap: CAP, frameTris: FRAME_TRIS,
    frameOf: frameOf, styleOf: styleOf, fill: fill, needOf: needOf,
    extraTris: extraTris, interior: interior, rules: RULES, signature: signature
  });

  var baseHouse = E.house;
  E.house = function (o) {
    o = o || {};
    var st = normalizeStanding(o.wealth, o);
    return baseHouse(Object.assign({}, o, { wealth: st }));
  };

  return Object.assign(E, {
    STANDINGS: STANDINGS,
    WD_FURN: WD_FURN,
    planOf: planOf,
    edgeOf: wdModEdge
  });
})();
if (typeof module !== 'undefined') module.exports = WDMOD;
