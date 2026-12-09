/* ================================================================= KIMR: modular pueblos, the record (88p, PLAN-MODULAR-HOUSES.md)
   [G data]: plain records and pure functions; no three.js, no DOM, no Math.random.
   Spec on core/modhouse (KMODHOUSE.create) + core/pueblo (KPUEBLO.house, KPUEBLO.furnish):
     1. Standing & scale axis: lesser (knob/hamlet, line/L, 2-3 st), haws (clan house, U/rect/L, 3-4 st),
        greidhaws (Hawrog / great-house wing, U/rect/D, 4-5 st, kaolin-washed hero chambers).
     2. Plinth & mesa-bench mode: supports raised battered chaos-rock plinth with outworks (entry ladders,
        sunken glyptodont-shell Rawnd, stacked mammoth-bone korl pen with tusk gate, dung walls) AND
        plinth-free mode (plinth: false / rock.drawn: false) for mesa benches.
     3. Crests & takings: Aurochs-horn skull crest (aurochsCrest) strictly on greidhaws; lesser & haws roll
        deed-takings (tuskPair, sabreSkull, antlerCrown, rhinoBrow, hornPoles).
     4. Specialized chambers: optional pottery/mealing and Mask House (tapu'at labyrinth hatch) rooms;
        zero-metal Kimr furnishing table (KM_FURN) from krator-master-furniture-kimr.js. */
var KMMOD = (function () {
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

  var STANDINGS = ['lesser', 'haws', 'greidhaws'];
  var ALL = ['lesser', 'haws', 'greidhaws'], HG = ['haws', 'greidhaws'], LH = ['lesser', 'haws'], GR = ['greidhaws'];

  /* Zero-metal Kimr furnishing table (exact krator-master-furniture-kimr.js keys & dimensions) */
  var KM_FURN = {
    store: [
      { key: 'kimr_common_coiled_baskets', w: 1.12, d: 0.64, h: 0.68, at: 'wall', n: [1, 2] },
      { key: 'kimr_poor_olla_stand', w: 1.04, d: 0.64, h: 0.82, at: 'corner', n: [1, 1] },
      { key: 'kimr_common_melyn_tub', w: 1.02, d: 0.76, h: 0.80, at: 'wall', p: 0.55 },
      { key: 'kimr_poor_drying_rack', w: 1.84, d: 0.68, h: 1.88, at: 'back', p: 0.40 },
      { key: 'kimr_common_shell_cistern', w: 1.18, d: 1.06, h: 0.84, at: 'corner', p: 0.30 }
    ],
    home: [
      { key: 'kimr_poor_hide_pallet', w: 1.24, d: 2.04, h: 0.38, at: 'back', n: [1, 1], v: 2 },
      { key: 'kimr_poor_dung_hearth', w: 1.36, d: 0.92, h: 1.48, at: 'corner', n: [1, 1] },
      { key: 'kimr_common_coiled_baskets', w: 1.12, d: 0.64, h: 0.68, at: 'wall', n: [1, 1] },
      { key: 'kimr_poor_olla_stand', w: 1.04, d: 0.64, h: 0.82, at: 'corner', p: 0.65 },
      { key: 'kimr_poor_sooty_cookpot', w: 0.66, d: 0.66, h: 0.58, at: 'corner', p: 0.45 },
      { key: 'kimr_poor_bone_stool', w: 0.50, d: 0.50, h: 0.48, at: 'centre', n: [0, 2], v: 2 },
      { key: 'kimr_common_sloth_fat_lamp', w: 0.42, d: 0.42, h: 1.26, at: 'corner', p: 0.50 }
    ],
    pottery: [
      { key: 'kimr_poor_mealing_metate', w: 1.06, d: 0.78, h: 0.42, at: 'back', n: [1, 1] },
      { key: 'kimr_poor_dung_hearth', w: 1.36, d: 0.92, h: 1.48, at: 'corner', n: [1, 1] },
      { key: 'kimr_poor_olla_stand', w: 1.04, d: 0.64, h: 0.82, at: 'wall', n: [1, 2] },
      { key: 'kimr_common_coiled_baskets', w: 1.12, d: 0.64, h: 0.68, at: 'wall', n: [1, 1] },
      { key: 'kimr_poor_bone_stool', w: 0.50, d: 0.50, h: 0.48, at: 'centre', n: [1, 2], v: 2 }
    ],
    mask: [
      { key: 'kimr_court_mask_house_rack', w: 1.96, d: 0.52, h: 2.16, at: 'back', n: [1, 1] },
      { key: 'kimr_court_tally_hide_frame', w: 1.84, d: 0.16, h: 1.76, at: 'wall', n: [1, 1] },
      { key: 'kimr_court_killhole_niche_shrine', w: 1.38, d: 0.56, h: 1.92, at: 'wall', p: 0.75 },
      { key: 'kimr_common_spear_shield_rack', w: 1.76, d: 0.44, h: 2.32, at: 'wall', p: 0.60 },
      { key: 'kimr_common_sloth_fat_lamp', w: 0.42, d: 0.42, h: 1.26, at: 'corner', n: [1, 1] }
    ],
    hero: [
      { key: 'kimr_court_hawrog_skull_throne', w: 1.68, d: 1.06, h: 2.38, at: 'back', n: [1, 1] },
      { key: 'kimr_poor_hide_pallet', w: 1.24, d: 2.04, h: 0.38, at: 'wall', n: [1, 1], v: 2 },
      { key: 'kimr_court_ivory_greatsword_stand', w: 1.56, d: 0.54, h: 1.38, at: 'wall', n: [1, 1] },
      { key: 'kimr_court_killhole_niche_shrine', w: 1.38, d: 0.56, h: 1.92, at: 'wall', p: 0.65 },
      { key: 'kimr_common_coiled_baskets', w: 1.12, d: 0.64, h: 0.68, at: 'corner', n: [1, 1] },
      { key: 'kimr_common_sloth_fat_lamp', w: 0.42, d: 0.42, h: 1.26, at: 'corner', n: [1, 1] }
    ]
  };

  var KM_KIVA_FURN = {
    great: [
      { key: 'kimr_common_tusker_drum', w: 0.94, d: 0.94, h: 0.96, n: [2, 2] },
      { key: 'kimr_poor_bone_stool', w: 0.50, d: 0.50, h: 0.48, n: [3, 4], v: 2 },
      { key: 'kimr_common_sloth_fat_lamp', w: 0.42, d: 0.42, h: 1.26, n: [2, 2] }
    ],
    small: [
      { key: 'kimr_common_tusker_drum', w: 0.94, d: 0.94, h: 0.96, n: [1, 1] },
      { key: 'kimr_poor_bone_stool', w: 0.50, d: 0.50, h: 0.48, n: [2, 3], v: 2 },
      { key: 'kimr_common_sloth_fat_lamp', w: 0.42, d: 0.42, h: 1.26, n: [1, 1] }
    ]
  };

  var PARTS = {
    /* wall body & wash */
    wallDung:       { slot: 'wall', wealth: LH, tris: 420, name: 'dung-and-straw earth plaster over chaos-rock course' },
    wallAdobe:      { slot: 'wall', wealth: ALL, tris: 460, name: 'hand-rounded warm adobe over chaos-rock course' },
    wallOchreBand:  { slot: 'wall', wealth: HG, tris: 620, name: 'adobe with red-and-yellow ochre stepped-terrace band' },
    wallKaolin:     { slot: 'wall', wealth: GR, tris: 740, heroOnly: true, name: 'kaolin-washed hero chambers with charcoal terrace band' },

    /* vigas */
    vigaLarch:      { slot: 'viga', wealth: ALL, tris: 380, name: 'peeled larch pole vigas with alternating horn caps' },
    vigaMixed:      { slot: 'viga', wealth: HG, tris: 520, name: 'mixed larch pole and mammoth-bone vigas' },
    vigaBone:       { slot: 'viga', wealth: HG, tris: 680, name: 'mammoth long-bone vigas sheathed in horn' },

    /* parapets */
    paraPlain:      { slot: 'parapet', wealth: ALL, tris: 260, name: 'hand-rounded adobe parapet coping' },
    paraTerrace:    { slot: 'parapet', wealth: HG, tris: 520, name: 'stepped Pueblo cloud-terrace merlon parapet' },
    paraRibs:       { slot: 'parapet', wealth: ALL, tris: 860, name: 'upright curving mammoth-rib palisade parapet' },

    /* T-doors */
    tdoorOpen:      { slot: 'tdoor', wealth: LH, tris: 220, name: 'larch-lintel T-doorway' },
    tdoorHide:      { slot: 'tdoor', wealth: ALL, tris: 360, name: 'T-doorway hung with painted tusker-hide clan screen' },
    tdoorIvory:     { slot: 'tdoor', wealth: GR, tris: 580, heroOnly: true, name: 'mammoth-tusk ivory T-door jambs and painted hide screen' },

    /* roof crests & deed-takings (aurochsCrest strictly greidhaws per owner A5) */
    hornPoles:      { slot: 'crest', wealth: LH, tris: 180, name: 'horn-capped tally poles' },
    tuskPair:       { slot: 'crest', wealth: ALL, tris: 380, taking: 'Dwsgr', name: 'Dwsgr crossed mammoth tusks on ochre-banded post' },
    sabreSkull:     { slot: 'crest', wealth: LH, tris: 340, taking: 'Hemr', name: 'Hemr sabre-tooth skull trophy post' },
    antlerCrown:    { slot: 'crest', wealth: LH, tris: 360, taking: 'Helg', name: 'Helg broad elk-antler rack on post' },
    rhinoBrow:      { slot: 'crest', wealth: LH, tris: 310, taking: 'Rainw', name: 'Rainw woolly-rhino horn post' },
    aurochsCrest:   { slot: 'crest', wealth: GR, tris: 560, heroOnly: true, taking: 'Hawrog', name: 'Hawrog Aurochs skull and lyre horns facing the gate' },

    /* plinth outworks */
    outNone:        { slot: 'outwork', wealth: ALL, tris: 0, plinthFree: true, name: 'mesa-bench block mode (no plinth outworks)' },
    outPenDung:     { slot: 'outwork', wealth: LH, tris: 2200, name: 'mammoth-bone korl pen and dung-cake fuel walls' },
    outFull:        { slot: 'outwork', wealth: ALL, tris: 3800, name: 'sunken glyptodont-shell Rawnd, mammoth-bone korl pen & dung walls' },

    /* dress */
    handprints:     { slot: 'dress', wealth: ALL, tris: 420, name: 'red-ochre birth hand-prints beside T-doors' },
    dryingRack:     { slot: 'dress', wealth: ALL, tris: 320, name: 'larch and bone terrace drying racks hung with jerky and hides' },
    shellCistern:   { slot: 'dress', wealth: HG, tris: 380, name: 'inverted glyptodont-carapace terrace cistern' },
    labyrinthSign:  { slot: 'dress', wealth: HG, tris: 340, name: 'seven-ring square tapu\'at labyrinth emblem at Mask chamber hatch' },
    herdFrieze:     { slot: 'dress', wealth: HG, tris: 300, name: 'charcoal and ochre walking-beast herd row on plaza face' }
  };

  var WEALTH = {
    lesser: {
      frame: [['knob_line', 5], ['knob_ell', 5]],
      wall: [['wallDung', 5], ['wallAdobe', 5]],
      viga: [['vigaLarch', 10]],
      parapet: [['paraPlain', 4], ['paraRibs', 6]],
      tdoor: [['tdoorHide', 6], ['tdoorOpen', 4]],
      crest: [['hornPoles', 3], ['tuskPair', 2], ['sabreSkull', 2], ['antlerCrown', 2], ['rhinoBrow', 1]],
      outwork: [['outPenDung', 5], ['outFull', 5]],
      dress: [['handprints', 5], ['dryingRack', 5]]
    },
    haws: {
      frame: [['clan_u', 5], ['clan_court', 3], ['clan_ell', 2]],
      wall: [['wallAdobe', 5], ['wallOchreBand', 4], ['wallDung', 1]],
      viga: [['vigaLarch', 4], ['vigaMixed', 4], ['vigaBone', 2]],
      parapet: [['paraRibs', 5], ['paraTerrace', 3], ['paraPlain', 2]],
      tdoor: [['tdoorHide', 8], ['tdoorOpen', 2]],
      crest: [['tuskPair', 4], ['sabreSkull', 2], ['antlerCrown', 2], ['rhinoBrow', 2]],
      outwork: [['outFull', 8], ['outPenDung', 2]],
      dress: [['handprints', 4], ['dryingRack', 4], ['shellCistern', 3], ['labyrinthSign', 3], ['herdFrieze', 2]]
    },
    greidhaws: {
      frame: [['hawrog_u', 4], ['hawrog_court', 4], ['hawrog_d', 2]],
      wall: [['wallKaolin', 7], ['wallOchreBand', 3]],
      viga: [['vigaBone', 6], ['vigaMixed', 4]],
      parapet: [['paraRibs', 5], ['paraTerrace', 5]],
      tdoor: [['tdoorIvory', 7], ['tdoorHide', 3]],
      crest: [['aurochsCrest', 10]],
      outwork: [['outFull', 10]],
      dress: [['handprints', 4], ['labyrinthSign', 4], ['shellCistern', 3], ['herdFrieze', 3], ['dryingRack', 2]]
    }
  };

  var CAP = { lesser: 75000, haws: 140000, greidhaws: 215000 };
  var FRAME_TRIS = { lesser: 14000, haws: 36000, greidhaws: 62000 };

  function normalizeStanding(w, o) {
    if (o && o.standing && STANDINGS.indexOf(o.standing) >= 0) return o.standing;
    if (STANDINGS.indexOf(w) >= 0) return w;
    if (w === 'poor') return 'lesser';
    if (w === 'rich') return 'greidhaws';
    return 'haws';
  }

  function frameOf(seed, standing, kind, o) {
    o = o || {};
    var plinth = o.plinth == null ? !(o.rock && o.rock.drawn === false) : !!o.plinth;
    var along = r2(rng(seed, 'along', 3.9, 4.4)), deep = r2(rng(seed, 'deep', 4.3, 4.7)), storeyH = r2(rng(seed, 'sh', 2.5, 2.75));
    var world = ((seed ^ 0x51a79d) >>> 0) || 1;
    var id = 'kmmod-' + standing + '-' + (seed >>> 0);
    var sp = { id: id, world: world, along: along, deep: deep, storey: storeyH, people: 2.2, popMax: 800, ladderEvery: 3, kivas: { great: [], small: 0 } };
    var estW = 24, estD = 22, maxSt = 3, estCells = 12;

    if (kind === 'knob_line') {
      var segs = irng(seed, 'segs', 3, 5), rows = 2;
      maxSt = irng(seed, 'st', 2, 3);
      sp.shape = 'line'; sp.segs = segs; sp.rows = rows; sp.maxStoreys = maxSt; sp.ragged = 0.08; sp.yard = 4.5; sp.hero = false;
      estW = segs * along; estD = rows * deep + 4.5; estCells = segs * rows;
    } else if (kind === 'knob_ell') {
      var pw = irng(seed, 'pw', 8, 11), pd = irng(seed, 'pd', 8, 10);
      maxSt = irng(seed, 'st', 2, 3);
      sp.shape = 'L'; sp.pw = pw; sp.pd = pd; sp.rows = 2; sp.sideRows = 2; sp.maxStoreys = maxSt; sp.ragged = 0.08; sp.hero = false;
      estW = pw + 2 * deep; estD = pd + 2 * deep; estCells = 14;
    } else if (kind === 'clan_ell') {
      var pw2 = irng(seed, 'pw', 11, 14), pd2 = irng(seed, 'pd', 10, 13);
      maxSt = irng(seed, 'st', 3, 4);
      sp.shape = 'L'; sp.pw = pw2; sp.pd = pd2; sp.rows = 3; sp.sideRows = 2; sp.maxStoreys = maxSt; sp.ragged = 0.07; sp.hero = false;
      estW = pw2 + 2 * deep; estD = pd2 + 3 * deep; estCells = 24;
    } else if (kind === 'clan_court') {
      var pw3 = irng(seed, 'pw', 11, 14), pd3 = irng(seed, 'pd', 10, 12);
      maxSt = irng(seed, 'st', 3, 4);
      sp.shape = 'rect'; sp.pw = pw3; sp.pd = pd3; sp.rows = 3; sp.sideRows = 2; sp.frontRows = 1; sp.maxStoreys = maxSt; sp.ragged = 0.06; sp.hero = false;
      estW = pw3 + 4 * deep; estD = pd3 + 4 * deep; estCells = 34;
    } else if (kind === 'clan_u') {
      var pw4 = irng(seed, 'pw', 11, 15), pd4 = irng(seed, 'pd', 9, 12);
      maxSt = irng(seed, 'st', 3, 4);
      sp.shape = 'U'; sp.pw = pw4; sp.pd = pd4; sp.rows = 3; sp.sideRows = 2; sp.maxStoreys = maxSt; sp.ragged = 0.06; sp.hero = false;
      estW = pw4 + 4 * deep; estD = pd4 + 3 * deep; estCells = 28;
    } else if (kind === 'hawrog_u') {
      var pw5 = irng(seed, 'pw', 13, 17), pd5 = irng(seed, 'pd', 11, 14);
      maxSt = irng(seed, 'st', 4, 5);
      sp.shape = 'U'; sp.pw = pw5; sp.pd = pd5; sp.rows = 3; sp.sideRows = 2; sp.maxStoreys = maxSt; sp.ragged = 0.05; sp.hero = true;
      estW = pw5 + 4 * deep; estD = pd5 + 3 * deep; estCells = 36;
    } else if (kind === 'hawrog_court') {
      var pw6 = irng(seed, 'pw', 14, 17), pd6 = irng(seed, 'pd', 11, 14);
      maxSt = irng(seed, 'st', 4, 5);
      sp.shape = 'rect'; sp.pw = pw6; sp.pd = pd6; sp.rows = 3; sp.sideRows = 2; sp.frontRows = 1; sp.maxStoreys = maxSt; sp.ragged = 0.05; sp.hero = true;
      if (u(seed, 'plazaKiva', 1) < 0.5) sp.kivas = { great: [], small: 1, smallR: 2.7 };
      estW = pw6 + 4 * deep; estD = pd6 + 4 * deep; estCells = 42;
    } else {
      /* hawrog_d: compact D-shaped Hawrog court */
      var Rd = irng(seed, 'Rd', 19, 22);
      maxSt = 4;
      sp.shape = 'D'; sp.R = Rd; sp.rows = 2; sp.frontRows = 1; sp.frontRise = 0; sp.frontMax = 1; sp.spine = false;
      sp.maxStoreys = maxSt; sp.ragged = 0.04; sp.hero = true;
      sp.kivas = { great: [], small: 1, smallR: 2.7 };
      estW = 2 * Rd; estD = Rd + deep + 2; estCells = 38;
    }

    var rockH = plinth ? r2(standing === 'lesser' ? rng(seed, 'rockH', 6.0, 8.2) : standing === 'greidhaws' ? rng(seed, 'rockH', 8.5, 11.8) : rng(seed, 'rockH', 7.0, 10.0)) : 0;
    var batter = 0.21, foot = r2(rockH * batter);
    var hasPottery = standing !== 'lesser' && u(seed, 'pottery', 2) < 0.72;
    var hasMask = standing === 'greidhaws' ? true : (standing === 'haws' && u(seed, 'mask', 3) < 0.55);

    var lotW = r2(estW + (plinth ? 2 * (2.5 + foot + 2.0) : 2.4));
    var lotD = r2(estD + (plinth ? 2.5 + 6.0 + 2 * foot + 11.5 : 3.2));
    var totH = r2(rockH + maxSt * storeyH + (standing === 'greidhaws' ? 4.2 : 3.2));

    return {
      lot: { w: lotW, d: lotD },
      frame: {
        kind: kind, standing: standing, plinth: plinth, rockH: rockH, batter: batter,
        puebloSpec: sp, shape: sp.shape, maxStoreys: maxSt, storeyH: storeyH,
        along: along, deep: deep, estCells: estCells,
        hasPottery: hasPottery, hasMask: hasMask,
        w: lotW, d: lotD, H: totH
      }
    };
  }

  function styleOf(seed, standing, F, o) {
    o = o || {};
    var M = WEALTH[standing], S = {};
    S.standing = standing;
    S.plinth = F.plinth;
    S.wall = pickW(seed, 'wall', M.wall);
    S.viga = pickW(seed, 'viga', M.viga);
    S.parapet = pickW(seed, 'parapet', M.parapet);
    S.tdoor = pickW(seed, 'tdoor', M.tdoor);
    S.crest = pickW(seed, 'crest', M.crest);
    S.outwork = F.plinth ? pickW(seed, 'outwork', M.outwork) : 'outNone';
    var dpool = F.hasMask ? M.dress : M.dress.filter(function (e) { return e[0] !== 'labyrinthSign'; });
    S.dress = [pickW(seed, 'dress.0', dpool)];
    if (standing !== 'lesser') {
      var dpool2 = dpool.filter(function (e) { return e[0] !== S.dress[0]; });
      if (F.hasMask && S.dress[0] !== 'labyrinthSign') {
        S.dress.push('labyrinthSign');
      } else if (dpool2.length) {
        S.dress.push(pickW(seed, 'dress.1', dpool2));
      }
    }
    return S;
  }

  function fill(seed, standing, F, S) {
    var slots = {
      'W.body': S.wall,
      'W.viga': S.viga,
      'R.parapet': S.parapet,
      'O.tdoor': S.tdoor,
      'C.crest': S.crest,
      'S.outwork': S.outwork
    };
    for (var i = 0; i < S.dress.length; i++) slots['D.' + i] = S.dress[i];
    return slots;
  }

  function needOf(H) { return { w: H.frame.w, d: H.frame.d, h: H.frame.H }; }
  function extraTris(H) {
    var F = H.frame;
    return F.estCells * F.maxStoreys * 620 + (F.plinth ? 9500 : 800);
  }

  function interior(H) {
    var F = H.frame, key = 'km-mod-' + H.wealth + '@' + H.seed;
    return {
      key: key, set: 'kimr-mod', name: 'Modular Kimr ' + F.kind + ' (' + H.wealth + ')',
      culture: 'kimr', wealth: H.wealth === 'greidhaws' ? 0.85 : H.wealth === 'haws' ? 0.52 : 0.25,
      types: ['dwelling-multi'], lot: [H.lot.w, H.lot.d], bodies: [], rooms: [],
      pueblo: { shape: F.shape, maxStoreys: F.maxStoreys, hasMask: F.hasMask, hasPottery: F.hasPottery },
      units: 1, residence: true, skip: 'furnished by KPUEBLO.furnish (KM_FURN)', house: H.id,
      note: 'Hollow KPUEBLO cells furnished from krator-master-furniture-kimr.js (zero metal)'
    };
  }

  /* ---------------------------------------------------------------- full KPUEBLO plan + specialized rooms + site outworks */
  var _planCache = {};

  function kmModEdge(c, side) {
    var e = KPUEBLO.edgeOf(c, side), n = KPUEBLO.outN(e[0], e[1], [c.cx, c.cz]);
    var L = Math.hypot(e[1][0] - e[0][0], e[1][1] - e[0][1]) || 1;
    return { a: e[0], b: e[1], m: [(e[0][0] + e[1][0]) / 2, (e[0][1] + e[1][1]) / 2], n: n, L: L, ry: Math.atan2(n[0], n[1]) };
  }

  function planOf(H, o) {
    o = o || {};
    var F = H.frame, S = H['style'];
    var rockOpt = o.rock || null;
    var ck = H.id + ':' + H.seed + ':' + (F.plinth ? '1' : '0') + ':' + (rockOpt ? JSON.stringify(rockOpt) : '');
    if (_planCache[ck]) return _planCache[ck];

    var P = KPUEBLO.house(F.puebloSpec);
    /* Non-Hawrog houses keep top rooms asclan homes unless greidhaws */
    var homeRooms = [];
    for (var i = 0; i < P.rooms.length; i++) {
      var rm = P.rooms[i];
      if (H.wealth !== 'greidhaws' && rm.use === 'hero') rm.use = 'home';
      if (rm.use === 'home') homeRooms.push(rm);
    }
    var maskRoom = null, potteryRoom = null;
    if (F.hasMask && homeRooms.length >= 2) {
      var mi = Math.floor(u(H.seed, 'pickMask', 1) * homeRooms.length);
      maskRoom = homeRooms[mi];
      maskRoom.use = 'mask';
    }
    if (F.hasPottery && homeRooms.length >= 3) {
      var cand = homeRooms.filter(function (r) { return r.use === 'home'; });
      if (cand.length >= 2) {
        var pi = Math.floor(u(H.seed, 'pickPottery', 2) * cand.length);
        potteryRoom = cand[pi];
        potteryRoom.use = 'pottery';
      }
    }

    KPUEBLO.furnish(P, KM_FURN);
    KPUEBLO.furnishKivas(P, KM_KIVA_FURN);

    /* Site record: rock plinth (or mesa-bench level), entry ladders, hollow Rawnd, mammoth-bone korl pen, dung walls, crests & dress */
    var B = P.bounds, h = P.storey;
    var plinth = rockOpt && rockOpt.drawn === false ? false : F.plinth;
    var rock = Object.assign({
      x0: r2(B.x0 - (plinth ? 2.4 : 0.8)),
      x1: r2(B.x1 + (plinth ? 2.4 : 0.8)),
      z0: r2(B.z0 - (plinth ? 2.4 : 0.8)),
      z1: r2(B.z1 + (plinth ? 5.6 : 1.2)),
      h: plinth ? F.rockH : 0,
      batter: plinth ? F.batter : 0,
      drawn: plinth
    }, rockOpt || {});
    var foot = r2(rock.h * rock.batter);
    var site = {
      rock: rock, entries: [], round: null, roundFurn: [], pen: null, dung: [],
      crest: [], ribs: [], hands: [], racks: [], cisterns: [], tapuat: [], herdRow: null
    };

    if (rock.h > 0.5) {
      var nEnt = H.wealth === 'lesser' && (rock.x1 - rock.x0) < 18 ? 1 : 2;
      if (nEnt === 1) {
        site.entries.push({ id: P.id + ':entry:c', x: 0, z: r2(rock.z1 + foot + 0.6), y0: -rock.h, y1: 0, ry: 0 });
      } else {
        for (var es = -1; es <= 1; es += 2) {
          var ex = r2(es * Math.min(3.2, (rock.x1 - rock.x0) / 4));
          site.entries.push({ id: P.id + ':entry:' + (es < 0 ? 'w' : 'e'), x: ex, z: r2(rock.z1 + foot + 0.6), y0: -rock.h, y1: 0, ry: 0 });
        }
      }
    }

    var outSlot = H.slots['S.outwork'];
    if (outSlot === 'outFull') {
      var rr = r2(H.wealth === 'greidhaws' ? 3.2 : H.wealth === 'haws' ? 2.85 : 2.5);
      var rx = r2(rock.x0 + rr + 1.1), rz = r2(rock.z1 + foot + rr + 3.0), ry0 = -rock.h;
      site.round = { id: P.id + ':round', x: rx, z: rz, r: rr, depth: 1.5, wall: 0.95, y: ry0 };
      /* Furnish inside the sunken hollow Rawnd (zero metal: tusker drum, mural panel on north arc, bone stools, sloth-fat lamp) */
      var rf = rr - 0.95;
      site.roundFurn = [
        { id: P.id + ':round:f0', key: 'kimr_common_tusker_drum', x: r3(rx - rf * 0.42), y: r3(ry0 - 1.45), z: r3(rz - rf * 0.25), ry: 0.6, v: 0 },
        { id: P.id + ':round:f1', key: 'kimr_poor_bone_stool', x: r3(rx + rf * 0.45), y: r3(ry0 - 1.45), z: r3(rz - rf * 0.2), ry: -0.9, v: 0 },
        { id: P.id + ':round:f2', key: 'kimr_poor_bone_stool', x: r3(rx + rf * 0.35), y: r3(ry0 - 1.45), z: r3(rz + rf * 0.38), ry: -2.2, v: 1 },
        { id: P.id + ':round:f3', key: 'kimr_common_sloth_fat_lamp', x: r3(rx - rf * 0.48), y: r3(ry0 - 1.45), z: r3(rz + rf * 0.35), ry: 1.8, v: 0 }
      ];
      if (rr >= 2.8) {
        site.roundFurn.push({ id: P.id + ':round:f4', key: 'kimr_common_mural_panel', x: rx, y: r3(ry0 - 1.45), z: r3(rz - (rr - 0.68)), ry: 0, v: 0 });
      }
    }
    if (outSlot === 'outFull' || outSlot === 'outPenDung') {
      var penW = H.wealth === 'lesser' ? 8.5 : H.wealth === 'greidhaws' ? 12.5 : 10.5;
      var penD = H.wealth === 'lesser' ? 6.5 : 8.0;
      site.pen = {
        id: P.id + ':pen', x0: r2(rock.x1 - penW), x1: rock.x1,
        z0: r2(rock.z1 + foot + 2.0), z1: r2(rock.z1 + foot + 2.0 + penD),
        gate: { x: r2(rock.x1 - penW / 2), w: 2.5 }, y: -rock.h
      };
      for (var ds = -1; ds <= 1; ds += 2) {
        var dL = r2(3.8 + u(H.seed, 'dungL.' + ds, 4) * 2.8);
        var dz = r2((rock.z0 + rock.z1) / 2 + (u(H.seed, 'dungZ.' + ds, 5) - 0.5) * 3.0);
        site.dung.push({
          id: P.id + ':dung:' + (ds < 0 ? 'w' : 'e'),
          x: r2(ds < 0 ? rock.x0 - foot - 0.5 : rock.x1 + foot + 0.5),
          z: dz, L: dL, h: r2(1.05 + u(H.seed, 'dungH.' + ds, 6) * 0.45), ry: Math.PI / 2, y: -rock.h
        });
      }
    }

    /* Crest / deed-taking on tallest central back cell */
    var topCells = P.cells.slice().sort(function (a, b) {
      return (b.storeys - a.storeys) || (Math.abs(a.cx) - Math.abs(b.cx));
    });
    if (topCells.length) {
      var cc = topCells[0], Ec = kmModEdge(cc, 'front');
      site.crest.push({
        id: cc.id + ':crest', kind: H.slots['C.crest'],
        x: r3(Ec.m[0] - Ec.n[0] * 0.85), z: r3(Ec.m[1] - Ec.n[1] * 0.85),
        y: r3(cc.storeys * h), ry: r3(Ec.ry),
        post: H.wealth === 'greidhaws' ? 2.5 : 2.0,
        span: H.wealth === 'greidhaws' ? 2.1 : 1.5
      });
    }

    /* Upright mammoth-rib palisades when parapet === paraRibs */
    if (H.slots['R.parapet'] === 'paraRibs') {
      P.cells.forEach(function (c) {
        ['back', 'left', 'right'].forEach(function (side) {
          if (c.nb[side]) return;
          var E = kmModEdge(c, side);
          if (E.n[0] * E.m[0] + E.n[1] * E.m[1] < 0 || c.storeys < 2) return;
          var nr = Math.max(2, Math.floor(E.L / 1.1));
          site.ribs.push({ id: c.id + ':ribs:' + side, cell: c.id, side: side, x: E.m[0], z: E.m[1], ry: E.ry, L: r3(E.L), y: r3(c.storeys * h + 0.45), n: nr });
        });
      });
    }

    /* Dress: ochre birth hand-prints, drying racks, glyptodont shell cisterns, tapu'at labyrinth hatch sign, herd frieze */
    var hasDress = function (dName) { return H.slots['D.0'] === dName || H.slots['D.1'] === dName; };
    if (hasDress('handprints')) {
      P.rooms.filter(function (r) { return r.face === 'door'; }).forEach(function (r, idx) {
        var kh = Math.floor(u(H.seed, 'hands.' + idx, 7) * 5);
        if (kh > 0) site.hands.push({ id: r.id + ':hands', room: r.id, n: kh, seed: idx + 1 });
      });
    }
    var stepTerraces = P.cells.filter(function (c) {
      return c.nb.back && P.byId[c.nb.back] && P.byId[c.nb.back].storeys > c.storeys;
    }).sort(function (a, b) { return a.storeys - b.storeys || a.seg - b.seg; });
    if (hasDress('dryingRack')) {
      stepTerraces.slice(0, H.wealth === 'lesser' ? 1 : 2).forEach(function (c) {
        site.racks.push({
          id: c.id + ':rack', x: c.cx, z: c.cz, y: r3(c.storeys * h),
          ry: r3(Math.atan2(c.n[0], c.n[1]) + Math.PI / 2), L: r2(Math.min(2.6, F.along * 0.65))
        });
      });
    }
    if (hasDress('shellCistern') && stepTerraces.length) {
      var sc = stepTerraces[stepTerraces.length - 1];
      site.cisterns.push({ id: sc.id + ':cistern', x: sc.cx, z: sc.cz, y: r3(sc.storeys * h + 0.14) });
    }
    if (maskRoom) {
      var mc = P.byId[maskRoom.cell], mh = P.hatchByCell && P.hatchByCell[mc.id];
      if (mh) {
        site.tapuat.push({ id: mc.id + ':tapuat', x: mh.x, z: mh.z, y: r3(mc.storeys * h + 0.15), ry: r3(Math.atan2(mc.n[0], mc.n[1])) });
      }
    }
    if (hasDress('herdFrieze')) {
      var fc = P.cells.find(function (c) { return c.row === 0 && c.storeys >= 1; });
      if (fc) {
        var Ef = kmModEdge(fc, 'front');
        site.herdRow = { id: fc.id + ':herd', x: Ef.m[0], z: Ef.m[1], y: 1.35, ry: Ef.ry, L: r2(Ef.L * 0.86) };
      }
    }

    var x0 = rock.x0 - foot - (site.dung.length ? 1.5 : 0.6);
    var x1 = rock.x1 + foot + (site.dung.length ? 1.5 : 0.6);
    var z0 = rock.z0 - foot - 0.8;
    var z1 = rock.z1 + foot + (site.entries.length ? 1.2 : 0.8);
    if (site.round) { x0 = Math.min(x0, site.round.x - site.round.r - 1.0); z1 = Math.max(z1, site.round.z + site.round.r + 1.0); }
    if (site.pen) { x1 = Math.max(x1, site.pen.x1 + 0.6); z1 = Math.max(z1, site.pen.z1 + 0.6); }
    var topY = P.bounds.h + 0.5 + (site.crest.length ? site.crest[0].post + 1.2 : 0);
    site.box = { w: r2(x1 - x0), d: r2(z1 - z0), h: r2(rock.h + topY) };
    site.off = [r3(-(x0 + x1) / 2), r3(-(z0 + z1) / 2)];
    site.maskRoom = maskRoom ? maskRoom.id : null;
    site.potteryRoom = potteryRoom ? potteryRoom.id : null;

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
        if (k === 'C.crest') return p.slot !== 'crest';
        if (k === 'S.outwork') return p.slot !== 'outwork';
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
    'Aurochs crest & kaolin/ivory strictly on greidhaws': function (H) {
      if (H.wealth === 'greidhaws') return [];
      return Object.keys(H.slots).filter(function (k) {
        var p = PARTS[H.slots[k]];
        return p && p.heroOnly;
      }).map(function (k) { return H.slots[k] + ' on ' + H.wealth; });
    },
    'plinth-free houses carry no ground outworks': function (H) {
      if (!H.frame.plinth && H.slots['S.outwork'] !== 'outNone') return ['outwork ' + H.slots['S.outwork'] + ' without plinth'];
      if (H.frame.plinth && H.slots['S.outwork'] === 'outNone') return ['outNone on plinth house'];
      return [];
    },
    'labyrinth sign requires Mask chamber': function (H) {
      var hasSign = H.slots['D.0'] === 'labyrinthSign' || H.slots['D.1'] === 'labyrinthSign';
      return hasSign && !H.frame.hasMask ? ['labyrinthSign without Mask chamber'] : [];
    },
    'under triangle cap': function (H) {
      return H.tris > CAP[H.wealth] ? ['tris ' + H.tris + ' > ' + CAP[H.wealth]] : [];
    }
  };

  function signature(H) {
    var F = H.frame, ks = Object.keys(H.slots).sort();
    return [H.wealth, F.kind, F.maxStoreys, F.plinth ? 'rock' : 'bench', F.hasMask ? 'M' : '', F.hasPottery ? 'P' : ''].join('/') +
      '|' + ks.map(function (k) { return k + '=' + H.slots[k]; }).join(',');
  }

  var E = KMH.create({
    name: 'KMMOD', idPrefix: 'kmmod-', defaultWealth: 'haws',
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
    KM_FURN: KM_FURN,
    KM_KIVA_FURN: KM_KIVA_FURN,
    planOf: planOf,
    edgeOf: kmModEdge
  });
})();
if (typeof module !== 'undefined') module.exports = KMMOD;
