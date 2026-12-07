/* ================================================================= PYLON: modular houses, the record (kits/pylon/PLAN.md)
   [G data]: plain records and pure functions; no three.js, no DOM, no || on numeric defaults.
   Spec on core/modhouse (KMODHOUSE.create) for Pylon — Futuristic Neo-Ancient & Heavy Industrial Salvage:
     - Strictly flat parapets, parabolic barrel vaults, hex pods, or geodesic/hex-lattice caps: ZERO pitched thatch,
       wood-shingle, or clay-tile gables, and ZERO red adobe (strictly #EEEBE5 white render, #8E8B86 board-formed
       ferrocrete, #E3A02E saffron, VPAL.orange niche linings/cornices, #4A5058 gunmetal, and salvage rust).
     - Single locked geometric outline family ('tombstone', 'stadium', or 'pointed_hex') across all nested portals,
       windows, and brise-soleil fins on a building.
     - Mandatory procedural industrial rigging (surface conduit manifolds, overhead pipe bridges, junction standpipes,
       or pressurized capsule tanks) on every poor, folk, and workshop building.
     - Locked architectural slots: ['frame', 'F.roof', 'profile', 'rig'].
     - Opt-in cross-kit detail grafts forbidding ['colonial', 'floral', 'thatch', 'classical']. */
const PYLMOD = (function () {
  'use strict';
  const KMH = typeof KMODHOUSE !== 'undefined' ? KMODHOUSE : require('../../../core/modhouse/10-core-modhouse.js');
  if (typeof require === 'function' && (!KMH.PRESET_POLICIES || !Object.keys(KMH.donors()).length)) {
    require('../../../core/modhouse/20-modhouse-donors.js');
  }
  const { u, pickW, rng, r2, r3, rect } = KMH;

  const ALL = ['poor', 'middle', 'rich'], MR = ['middle', 'rich'], PM = ['poor', 'middle'];
  const FORBID_GRAFT_TAGS = ['colonial', 'floral', 'thatch', 'classical'];
  const ALLOWED_WALL_TONES = { white_render: 1, ferrocrete: 1, salvage_white_rust: 1 };
  const RIG_MANDATORY_FRAMES = {
    capsule_tank_pod: 1, cantilever_pod_stack: 1, ring_portal_house: 1, hex_honeycomb: 1,
    folk_banded_box: 1, crawler_workshop: 1
  };

  /* ---------------------------------------------------------------- parts catalogue */
  const PARTS = {
    /* futuristic roofs — strictly flat, barrel-vaulted, hex-pod, or geodesic/hex-lattice */
    roofFlatParapet:   { slot: 'roof', wealth: ALL, tris: 280, futuristic: true, name: 'flat parapet roof with orange/ferrocrete coping' },
    roofBarrelVault:   { slot: 'roof', wealth: ['middle'], tris: 460, futuristic: true, vault: true, name: 'parabolic barrel-vault shell roof (pynVault)' },
    roofHexPods:       { slot: 'roof', wealth: ['poor'], tris: 520, futuristic: true, hex: true, name: 'stepped hexagonal honeycomb pod crown' },
    roofHexLatticeCap: { slot: 'roof', wealth: ALL, tris: 580, futuristic: true, geodesic: true, name: 'geodesic hex-ribbed cupola cap' },

    /* locked geometric profile families */
    profTombstone:     { slot: 'profile', wealth: ALL, tris: 0, family: 'tombstone', shape: 'tomb', name: 'tombstone arch profile (rectangle + semicircle)' },
    profStadium:       { slot: 'profile', wealth: ALL, tris: 0, family: 'stadium', shape: 'stadium', name: 'stadium pill profile (rounded capsule)' },
    profPointedHex:    { slot: 'profile', wealth: ALL, tris: 0, family: 'pointed_hex', shape: 'hex', name: 'pointed-hexagon gem profile' },

    /* industrial rigging assemblies */
    rigNone:           { slot: 'rig', wealth: MR, tris: 0, industrial: false, name: 'clean neo-Ancient architectural dress' },
    rigConduitManifold:{ slot: 'rig', wealth: ALL, tris: 340, industrial: true, name: 'gunmetal surface conduit manifold & valve cluster' },
    rigPipeBridge:     { slot: 'rig', wealth: PM, tris: 420, industrial: true, name: 'overhead flanged pipe bridge & truss' },
    rigJunctionStand:  { slot: 'rig', wealth: ALL, tris: 310, industrial: true, name: 'flanged standpipe, meter & armoured junction boxes' },
    rigCapsuleTank:    { slot: 'rig', wealth: ALL, tris: 480, industrial: true, name: 'pressurized rooftop/side capsule tank on ring cradle' },

    /* profile-locked portals & doors */
    doorHatch:         { slot: 'door', wealth: ['poor'], tris: 210, w: 1.0, name: 'riveted steel bulkhead hatch / ring doorway' },
    doorTombstone:     { slot: 'door', wealth: ALL, tris: 380, w: 1.5, profile: 'tombstone', name: 'nested tombstone portal doorway' },
    doorStadium:       { slot: 'door', wealth: ALL, tris: 390, w: 1.5, profile: 'stadium', name: 'orange-lined stadium capsule doorway' },
    doorPointedHex:    { slot: 'door', wealth: ALL, tris: 410, w: 1.5, profile: 'pointed_hex', name: 'nested pointed-hexagon portal doorway' },
    doorNested3Tomb:   { slot: 'door', wealth: ['rich'], tris: 680, w: 2.2, profile: 'tombstone', name: '3-rim monumental tombstone Neo-Ancient portal' },
    doorNested3Stadium:{ slot: 'door', wealth: ['rich'], tris: 690, w: 2.2, profile: 'stadium', name: '3-rim monumental stadium pill Neo-Ancient portal' },
    doorNested3Hex:    { slot: 'door', wealth: ['rich'], tris: 720, w: 2.2, profile: 'pointed_hex', name: '3-rim monumental pointed-hex Neo-Ancient portal' },

    /* profile-locked windows & niches */
    winPorthole:       { slot: 'window', wealth: ALL, tris: 180, name: 'gunmetal/orange bezel porthole cluster' },
    winTombstone:      { slot: 'window', wealth: ALL, tris: 270, profile: 'tombstone', name: 'orange-rimmed tombstone window with steel grid' },
    winStadium:        { slot: 'window', wealth: ALL, tris: 280, profile: 'stadium', name: 'orange-lined stadium pill window niche' },
    winPointedHex:     { slot: 'window', wealth: ALL, tris: 290, profile: 'pointed_hex', name: 'pointed-hexagon gem window' },

    /* profile-locked brise-soleil fins */
    finNone:           { slot: 'fin', wealth: PM, tris: 0, name: 'no brise-soleil fins' },
    finTombstone:      { slot: 'fin', wealth: MR, tris: 440, profile: 'tombstone', name: 'vertical tombstone brise-soleil fins' },
    finStadium:        { slot: 'fin', wealth: MR, tris: 460, profile: 'stadium', name: 'vertical stadium-pill brise-soleil fins' },
    finPointedHex:     { slot: 'fin', wealth: MR, tris: 480, profile: 'pointed_hex', name: 'vertical pointed-hex brise-soleil blade fins' }
  };

  /* ---------------------------------------------------------------- menus by wealth */
  const WEALTH = {
    poor: {
      frame: [['capsule_tank_pod', 3], ['cantilever_pod_stack', 3], ['ring_portal_house', 2], ['hex_honeycomb', 2]],
      profile: [['profTombstone', 4], ['profStadium', 3], ['profPointedHex', 3]],
      rig: [['rigConduitManifold', 3], ['rigPipeBridge', 3], ['rigJunctionStand', 2], ['rigCapsuleTank', 2]],
      wallTone: [['salvage_white_rust', 6], ['white_render', 4]]
    },
    middle: {
      frame: [['folk_banded_box', 3], ['graded_vaults', 3], ['stepped_modernist_terrace', 2], ['crawler_workshop', 2]],
      profile: [['profTombstone', 4], ['profStadium', 4], ['profPointedHex', 2]],
      rig: [['rigConduitManifold', 3], ['rigJunctionStand', 3], ['rigCapsuleTank', 2], ['rigPipeBridge', 2]],
      rigOptional: [['rigNone', 5], ['rigJunctionStand', 3], ['rigConduitManifold', 2]],
      wallTone: [['white_render', 6], ['ferrocrete', 4]]
    },
    rich: {
      frame: [['pill_fin_slab', 5], ['neo_ancient_villa', 5]],
      profile: [['profStadium', 4], ['profTombstone', 4], ['profPointedHex', 2]],
      rigOptional: [['rigNone', 7], ['rigConduitManifold', 3]],
      wallTone: [['ferrocrete', 5], ['white_render', 5]]
    }
  };

  const CAP = { poor: 15000, middle: 24000, rich: 36000 };
  const FRAME_TRIS = { poor: 440, middle: 780, rich: 1150 };

  const GRAFT_SLOTS = {
    'G.awning': {
      category: 'awning',
      allowDonors: ['iziz-vernacular', 'shell', 'dilihan'],
      forbidTags: FORBID_GRAFT_TAGS,
      when: function (wealth, F) { return F.kind !== 'capsule_tank_pod' && F.kind !== 'hex_honeycomb'; }
    },
    'G.window_grill': {
      category: 'window_grill',
      allowDonors: ['shell', 'dilihan'],
      forbidTags: FORBID_GRAFT_TAGS,
      when: function (wealth, F) { return F.kind !== 'capsule_tank_pod' && F.kind !== 'hex_honeycomb'; }
    },
    'G.door_trim': {
      category: 'door_trim',
      allowDonors: ['shell', 'iziz-vernacular', 'iziz-ancient'],
      forbidTags: FORBID_GRAFT_TAGS,
      when: function (wealth, F) { return F.kind !== 'capsule_tank_pod' && F.kind !== 'hex_honeycomb'; }
    },
    'G.fixture_light': {
      category: 'fixture_light',
      allowDonors: ['shell', 'iziz-vernacular'],
      forbidTags: FORBID_GRAFT_TAGS,
      when: function (wealth) { return wealth !== 'poor'; }
    },
    'G.yard_dress': {
      category: 'yard_dress',
      allowDonors: ['shell', 'iziz-vernacular', 'dilihan'],
      forbidTags: FORBID_GRAFT_TAGS
    }
  };

  /* ---------------------------------------------------------------- frameOf: 10 Pylon morphologies */
  function frameOf(seed, wealth, kind, o) {
    o = o || {};
    if (o.kind && WEALTH[wealth].frame.some(function (e) { return e[0] === o.kind; })) kind = o.kind;
    let lotW = 14, lotD = 14, W = 10, D = 9, cx = 0, cz = 0;
    let plinth = 0.4, storeys = 2, hs = [3.4, 3.2], bays = 3;
    let hollow = true, extra = {};

    if (kind === 'capsule_tank_pod') {
      lotW = 11.6; lotD = 10.4;
      W = 7.8; D = 7.4; cx = 0; cz = -0.3;
      plinth = 1.45; storeys = 1; hs = [4.5]; bays = 2;
      hollow = false;
      extra = { tankR: r2(rng(seed, 'tR', 2.05, 2.35)), legH: plinth };
    } else if (kind === 'cantilever_pod_stack') {
      lotW = 12.2; lotD = 10.8;
      W = 9.4; D = 7.8; cx = 0; cz = -0.4;
      plinth = 0.25; storeys = 2; hs = [2.95, 2.55]; bays = 2;
      hollow = true;
      extra = { basePod: { cx: -0.9, cz: 0.2, w: 6.2, d: 5.6, h: 2.95 }, slabZ: -3.2 };
    } else if (kind === 'ring_portal_house') {
      lotW = 10.4; lotD = 10.4;
      W = r2(rng(seed, 'W', 6.8, 7.6));
      D = r2(rng(seed, 'D', 6.4, 7.0));
      cx = 0; cz = -0.7;
      plinth = 0.22; storeys = 1; hs = [r2(rng(seed, 'h0', 3.25, 3.5))]; bays = 2;
      hollow = true;
      extra = { ringR: r2(rng(seed, 'rR', 1.68, 1.88)) };
    } else if (kind === 'hex_honeycomb') {
      lotW = 15.6; lotD = 8.8;
      const cols = u(seed, 'hCols', 1) < 0.5 ? 4 : 5;
      const rows = 3;
      const hexR = 1.52;
      W = r2(1.5 * hexR * (cols - 1) + 2 * hexR);
      D = 4.4; cx = 0; cz = -0.3;
      plinth = 0.48; storeys = rows; hs = [2.6, 2.6, 2.6]; bays = cols;
      hollow = false;
      extra = { cols: cols, rows: rows, hexR: hexR };
    } else if (kind === 'folk_banded_box') {
      lotW = 13.6; lotD = 14.4;
      W = r2(rng(seed, 'W', 9.6, 10.6));
      D = r2(rng(seed, 'D', 9.4, 10.2));
      cx = 0; cz = -1.0;
      plinth = 0.46;
      storeys = pickW(seed, 'storeys', [[2, 6], [3, 4]]);
      hs = storeys === 3 ? [3.4, 3.2, 2.75] : [3.45, 3.25];
      bays = 3;
      hollow = true;
      extra = { setback: 2.2 };
    } else if (kind === 'graded_vaults') {
      const nWings = u(seed, 'nVaults', 2) < 0.35 ? 2 : 3;
      lotW = nWings === 3 ? 15.6 : 12.2;
      lotD = 12.6;
      W = nWings === 3 ? 13.4 : 9.6;
      D = 9.0; cx = 0; cz = -0.8;
      plinth = 0.62; storeys = 1; hs = [2.75]; bays = nWings;
      hollow = true;
      const wings = [
        { id: 'middle', cx: nWings === 3 ? 0 : 2.1, cz: -0.8, w: 4.8, d: 9.0, rise: 2.45 },
        { id: 'west', cx: nWings === 3 ? -4.6 : -2.5, cz: -1.1, w: 4.2, d: 7.6, rise: 1.85 }
      ];
      if (nWings === 3) wings.push({ id: 'east', cx: 4.5, cz: -1.3, w: 4.0, d: 6.8, rise: 1.6 });
      extra = { wings: wings };
    } else if (kind === 'stepped_modernist_terrace') {
      lotW = 15.4; lotD = 13.8;
      W = r2(rng(seed, 'W', 11.8, 12.6));
      D = r2(rng(seed, 'D', 10.2, 10.8));
      cx = 0; cz = -0.6;
      plinth = 0.40;
      storeys = pickW(seed, 'storeys', [[2, 4], [3, 6]]);
      hs = storeys === 3 ? [3.35, 3.2, 3.05] : [3.45, 3.25];
      bays = 3;
      hollow = true;
      extra = { stepBack: 2.0 };
    } else if (kind === 'crawler_workshop') {
      lotW = 15.2; lotD = 13.8;
      W = r2(rng(seed, 'W', 11.6, 12.6));
      D = r2(rng(seed, 'D', 9.6, 10.4));
      cx = 0; cz = -0.9;
      plinth = 0.25; storeys = 2;
      hs = [r2(rng(seed, 'h0', 4.25, 4.55)), r2(rng(seed, 'h1', 3.2, 3.4))];
      bays = 3;
      hollow = true;
      extra = { canopyD: 2.2 };
    } else if (kind === 'pill_fin_slab') {
      lotW = 16.4; lotD = 14.0;
      W = r2(rng(seed, 'W', 12.8, 13.8));
      D = r2(rng(seed, 'D', 9.8, 10.6));
      cx = 0; cz = -0.6;
      plinth = 0;
      storeys = pickW(seed, 'storeys', [[3, 6], [4, 4]]);
      hs = storeys === 4 ? [3.65, 3.25, 3.2, 3.1] : [3.75, 3.35, 3.25];
      bays = 4;
      hollow = true;
      extra = { pilotiRecess: 1.5 };
    } else {
      /* neo_ancient_villa */
      lotW = 25.6; lotD = 23.6;
      W = r2(rng(seed, 'W', 15.2, 16.2));
      D = r2(rng(seed, 'D', 8.4, 9.0));
      cx = 0; cz = -5.2;
      plinth = 0.25; storeys = 2;
      hs = [3.95, 3.6];
      bays = 3;
      hollow = true;
      extra = { courtW: 23.6, courtD: 21.6, poolW: 4.8, poolD: 5.8 };
    }

    const F = Object.assign({
      kind: kind, W: W, D: D, cx: cx, cz: cz, plinth: plinth,
      storeys: storeys, hs: hs, bays: bays, bayW: r2(W / bays),
      hollow: hollow
    }, extra);
    return { lot: { w: lotW, d: lotD }, frame: F };
  }

  /* ---------------------------------------------------------------- styleOf */
  function styleOf(seed, wealth, F) {
    const M = WEALTH[wealth], S = {};
    const profPart = pickW(seed, 'profile', M.profile);
    S.profilePart = profPart;
    S.profile = PARTS[profPart].family;
    S.shape = PARTS[profPart].shape;
    S.wallTone = F.kind === 'folk_banded_box' || F.kind === 'ring_portal_house' ? 'white_render'
      : F.kind === 'pill_fin_slab' ? 'ferrocrete'
      : pickW(seed, 'wallTone', M.wallTone);
    S.lit = wealth === 'rich';

    if (F.kind === 'graded_vaults') S.roof = 'roofBarrelVault';
    else if (F.kind === 'hex_honeycomb') S.roof = 'roofHexPods';
    else if (F.kind === 'ring_portal_house') S.roof = pickW(seed, 'roofRing', [['roofFlatParapet', 5], ['roofHexLatticeCap', 5]]);
    else if (F.kind === 'neo_ancient_villa') S.roof = pickW(seed, 'roofVilla', [['roofFlatParapet', 6], ['roofHexLatticeCap', 4]]);
    else S.roof = 'roofFlatParapet';

    if (RIG_MANDATORY_FRAMES[F.kind]) {
      S.rig = pickW(seed, 'rig', M.rig);
    } else {
      S.rig = pickW(seed, 'rigOpt', M.rigOptional);
    }

    if (wealth === 'poor' && (F.kind === 'capsule_tank_pod' || F.kind === 'cantilever_pod_stack' || F.kind === 'hex_honeycomb')) {
      S.door = 'doorHatch';
    } else if (F.kind === 'neo_ancient_villa') {
      S.door = S.profile === 'stadium' ? 'doorNested3Stadium' : S.profile === 'pointed_hex' ? 'doorNested3Hex' : 'doorNested3Tomb';
    } else {
      S.door = S.profile === 'stadium' ? 'doorStadium' : S.profile === 'pointed_hex' ? 'doorPointedHex' : 'doorTombstone';
    }

    S.win = (F.kind === 'capsule_tank_pod' || F.kind === 'hex_honeycomb') ? 'winPorthole'
      : (S.profile === 'stadium' ? 'winStadium' : S.profile === 'pointed_hex' ? 'winPointedHex' : 'winTombstone');

    if (F.kind === 'pill_fin_slab' || F.kind === 'neo_ancient_villa') {
      S.fin = S.profile === 'stadium' ? 'finStadium' : S.profile === 'pointed_hex' ? 'finPointedHex' : 'finTombstone';
    } else {
      S.fin = 'finNone';
    }
    return S;
  }

  /* ---------------------------------------------------------------- fill */
  function fill(seed, wealth, F, S) {
    const slots = {
      'F.roof': S.roof,
      profile: S.profilePart,
      rig: S.rig,
      'F.door': S.door,
      'F.win': S.win,
      'F.fin': S.fin
    };
    for (let b = 0; b < F.bays; b++) {
      slots['F.0.' + b] = b === 0 ? S.door : S.win;
    }
    return slots;
  }

  function needOf(H) {
    const F = H.frame;
    const front = F.kind === 'crawler_workshop' ? 2.2 : F.kind === 'folk_banded_box' ? 1.8 : 0.8;
    return { front: r2(front), right: 0.4, w: r2(F.courtW != null ? F.courtW : F.W), d: r2(F.courtD != null ? F.courtD : F.D) };
  }

  function extraTris(H) {
    const F = H.frame;
    if (F.kind === 'hex_honeycomb') return F.cols * F.rows * 260;
    if (F.kind === 'neo_ancient_villa') return 950;
    if (F.kind === 'pill_fin_slab') return 720;
    return 320;
  }

  /* ---------------------------------------------------------------- interior (seed-qualified hollow rooms) */
  const IXW = { poor: 0.2, middle: 0.5, rich: 0.8 };
  const SLAB = 0.25;

  function interior(H, E) {
    const F = H.frame, key = 'pyl_mod_' + H.wealth + '@' + H.seed;
    if (!F.hollow) {
      return {
        key: key, set: 'pylon-mod', name: 'Modular Pylon ' + F.kind + ' (' + H.wealth + ')',
        culture: 'pylon', wealth: IXW[H.wealth], types: ['single-family dwelling'],
        lot: [H.lot.w, H.lot.d], bodies: [], rooms: [], units: 1,
        skip: F.kind === 'capsule_tank_pod' ? 'elevated cylindrical capsule tank pod' : 'stacked hexagonal honeycomb pod cells',
        house: H.id
      };
    }

    const bodies = [];
    let units = 1;
    let types = ['single-family dwelling'];

    if (F.kind === 'cantilever_pod_stack') {
      const bp = F.basePod;
      bodies.push({
        id: 'pod', poly: rect(bp.w, bp.d, bp.cx, bp.cz), y: F.plinth, wall: 0.22, roof: 'flat',
        levels: [{ h: r2(bp.h - 0.15) }],
        doors: [{ at: [bp.cx, r3(bp.cz + bp.d / 2)], w: 1.0 }],
        program: [['cottage']]
      });
    } else if (F.kind === 'ring_portal_house') {
      bodies.push({
        id: 'ringhouse', poly: rect(F.W, F.D, F.cx, F.cz), y: F.plinth, wall: 0.25, roof: 'flat',
        levels: [{ h: r2(F.hs[0] - 0.15) }],
        doors: [{ at: [-0.7, r3(F.cz + F.D / 2)], w: 1.15 }],
        program: [['cottage']]
      });
    } else if (F.kind === 'folk_banded_box') {
      const sb = F.setback;
      bodies.push({
        id: 'folk', poly: rect(F.W, F.D, F.cx, F.cz), y: F.plinth, wall: 0.30, roof: 'flat',
        levels: [
          { h: r2(F.hs[0] + 0.3 - SLAB) },
          { h: r2(F.hs[1] - 0.15), poly: rect(F.W, r2(F.D - sb), F.cx, r2(F.cz - sb / 2)) }
        ],
        doors: [{ at: [0, r3(F.cz + F.D / 2)], w: 1.2 }],
        program: [['living', 'kitchen'], ['bedroom', 'bedroom']]
      });
      if (F.storeys === 3) {
        const z3 = r2(F.cz - sb / 2 - 0.8), y3 = r2(F.plinth + F.hs[0] + 0.3 + F.hs[1] + 0.32);
        bodies.push({
          id: 'pavilion', poly: rect(5.8, 5.4, F.cx, z3), y: y3, wall: 0.25, roof: 'flat',
          levels: [{ h: r2(F.hs[2] - 0.12) }],
          doors: [{ at: [1.1, r3(z3 + 2.7)], w: 0.95 }],
          program: [['study']]
        });
      }
    } else if (F.kind === 'graded_vaults') {
      const m = F.wings[0], w = F.wings[1], e = F.wings[2] || null;
      const mDoors = [{ at: [m.cx, r3(m.cz + m.d / 2)], w: 1.5 }, { at: [r3(m.cx - m.w / 2), -1.8], w: 0.95 }];
      if (e) mDoors.push({ at: [r3(m.cx + m.w / 2), -1.8], w: 0.95 });
      bodies.push({
        id: 'middle', poly: rect(m.w, m.d, m.cx, m.cz), y: F.plinth, wall: 0.25, roof: 'flat',
        levels: [{ h: 2.6 }], doors: mDoors, program: [['living', 'kitchen']]
      });
      bodies.push({
        id: 'west', poly: rect(w.w, w.d, w.cx, w.cz), y: F.plinth, wall: 0.25, roof: 'flat',
        levels: [{ h: 2.5 }], doors: [{ at: [r3(w.cx + w.w / 2), -1.8], w: 0.95 }], program: [['bedroom']]
      });
      if (e) {
        bodies.push({
          id: 'east', poly: rect(e.w, e.d, e.cx, e.cz), y: F.plinth, wall: 0.25, roof: 'flat',
          levels: [{ h: 2.45 }], doors: [{ at: [r3(e.cx - e.w / 2), -1.8], w: 0.95 }], program: [['bedroom']]
        });
      }
    } else if (F.kind === 'stepped_modernist_terrace') {
      units = 2; types = ['multi-family dwelling'];
      const sb2 = F.stepBack;
      const sw1 = r2(F.W - 1.2), sd1 = r2(F.D - sb2), sx1 = -0.3, sz1 = r2(F.cz - sb2 / 2);
      bodies.push({
        id: 'ground', poly: rect(F.W, F.D, F.cx, F.cz), y: F.plinth, wall: 0.30, roof: 'flat',
        levels: [{ h: r2(F.hs[0] - 0.15) }],
        doors: [{ at: [0, r3(F.cz + F.D / 2)], w: 1.5 }],
        program: [['living', 'kitchen', 'bedroom']]
      });
      const upLvs = [{ h: r2(F.hs[1] - (F.storeys === 3 ? SLAB : 0.15)) }];
      const upProg = F.storeys === 3 ? [['living', 'kitchen'], ['bedroom']] : [['living', 'bedroom']];
      if (F.storeys === 3) {
        upLvs.push({ h: r2(F.hs[2] - 0.15), poly: rect(r2(F.W - 2.6), r2(F.D - 2 * sb2), -0.6, r2(F.cz - sb2)) });
      }
      bodies.push({
        id: 'upper', poly: rect(sw1, sd1, sx1, sz1), y: r2(F.plinth + F.hs[0] + 0.25), wall: 0.30, roof: 'flat',
        levels: upLvs,
        doors: [{ at: [r3(sx1 + sw1 / 3), r3(sz1 + sd1 / 2)], w: 1.4 }],
        program: upProg
      });
    } else if (F.kind === 'crawler_workshop') {
      types = ['industry', 'single-family dwelling'];
      const dx = r3(F.W / 2 - 1.85);
      bodies.push({
        id: 'workshop', poly: rect(F.W, F.D, F.cx, F.cz), y: F.plinth, wall: 0.30, roof: 'flat',
        levels: [{ h: r2(F.hs[0] - SLAB) }, { h: r2(F.hs[1] - 0.15) }],
        doors: [{ at: [dx, r3(F.cz + F.D / 2)], w: 1.15 }],
        program: [['workshop', 'store'], ['living', 'kitchen', 'bedroom']]
      });
    } else if (F.kind === 'pill_fin_slab') {
      units = 1; types = ['single-family dwelling'];
      const pr = F.pilotiRecess, gw = r2(F.W - 0.8), gd = r2(F.D - pr), gcz = r2(F.cz - pr / 2);
      const cantPoly = rect(F.W, F.D, F.cx, F.cz);
      const lvs3 = [
        { h: r2(F.hs[0] - SLAB) },
        { h: r2(F.hs[1] - SLAB), poly: cantPoly },
        { h: r2(F.hs[2] - (F.storeys === 4 ? SLAB : 0.15)), poly: cantPoly }
      ];
      const prog3 = [['antechamber', 'store'], ['living', 'kitchen'], ['bedroom', 'bedroom']];
      if (F.storeys === 4) {
        lvs3.push({ h: r2(F.hs[3] - 0.15), poly: cantPoly });
        prog3.push(['library', 'study']);
      }
      bodies.push({
        id: 'slab', poly: rect(gw, gd, F.cx, gcz), y: 0, wall: 0.30, roof: 'flat',
        levels: lvs3, doors: [{ at: [0, r3(gcz + gd / 2)], w: 1.7 }],
        program: prog3
      });
    } else {
      /* neo_ancient_villa */
      bodies.push({
        id: 'villa', poly: rect(F.W, F.D, F.cx, F.cz), y: F.plinth, wall: 0.30, roof: 'flat',
        levels: [
          { h: r2(F.hs[0] - SLAB) },
          { h: r2(F.hs[1] - 0.15), poly: rect(r2(F.W + 1.6), r2(F.D + 1.0), F.cx, r2(F.cz + 0.5)) }
        ],
        doors: [{ at: [0, r3(F.cz + F.D / 2)], w: 2.2 }],
        program: [['hall', 'kitchen'], ['bedroom', 'bedroom', 'study']]
      });
    }

    const item = {
      key: key, set: 'pylon-mod', name: 'Modular Pylon ' + F.kind + ' (' + H.wealth + ')',
      culture: 'pylon', wealth: IXW[H.wealth], types: types,
      lot: [H.lot.w, H.lot.d], bodies: bodies, rooms: [], units: units,
      residence: true, house: H.id,
      note: 'Pylon modular house (' + F.kind + ', profile ' + H.style.profile + ', rig ' + H.slots.rig + ')'
    };
    if (E && !E.fits(item) && bodies.length) {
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
        if (k === 'F.roof') return p.slot !== 'roof';
        if (k === 'profile') return p.slot !== 'profile';
        if (k === 'rig') return p.slot !== 'rig';
        if (k === 'F.door') return p.slot !== 'door';
        if (k === 'F.win') return p.slot !== 'window';
        if (k === 'F.fin') return p.slot !== 'fin';
        if (/^F\.0\.\d+$/.test(k)) return p.slot !== 'door' && p.slot !== 'window';
        return true;
      });
    },
    'wealth tier allowed': function (H) {
      return Object.keys(H.slots).filter(function (k) {
        const p = PARTS[H.slots[k]];
        return p && p.wealth.indexOf(H.wealth) < 0;
      });
    },
    'futuristic flat/vaulted/hex roofline (no pitched thatch/shingle/tile)': function (H) {
      const rp = PARTS[H.slots['F.roof']];
      if (!rp || !rp.futuristic) return ['invalid non-futuristic roof: ' + H.slots['F.roof']];
      return [];
    },
    'futuristic white/ferrocrete/orange palette (no red adobe)': function (H) {
      const wt = H.style && H.style.wallTone;
      if (!ALLOWED_WALL_TONES[wt]) return ['disallowed wallTone (no red adobe): ' + wt];
      return [];
    },
    'single locked profile family across openings & fins': function (H) {
      const pp = PARTS[H.slots.profile];
      if (!pp || !pp.family) return ['missing locked profile family'];
      const fam = pp.family, bad = [];
      for (const k of Object.keys(H.slots)) {
        const p = PARTS[H.slots[k]];
        if (p && p.profile && p.profile !== fam) {
          bad.push(k + ': ' + H.slots[k] + ' (' + p.profile + ') != locked ' + fam);
        }
      }
      return bad;
    },
    'industrial rigging on poor, folk & workshop frames': function (H) {
      if (!RIG_MANDATORY_FRAMES[H.frame.kind]) return [];
      const rp = PARTS[H.slots.rig];
      if (!rp || !rp.industrial) return [H.frame.kind + ' requires industrial rigging, got ' + H.slots.rig];
      return [];
    },
    'electric light on rich only': function (H) {
      if (H.wealth !== 'rich' && H.style.lit) return [H.wealth + ' house cannot be electrically lit'];
      if (H.wealth === 'rich' && !H.style.lit) return ['rich house must be lit'];
      return [];
    },
    'grafts forbid colonial/floral/thatch/classical': function (H) {
      if (!H.grafts) return [];
      const bad = [];
      for (const sl of Object.keys(H.grafts)) {
        const dp = KMH.donorPart(H.grafts[sl]);
        if (dp && dp.tags && dp.tags.some(function (t) { return FORBID_GRAFT_TAGS.indexOf(t) >= 0; })) {
          bad.push(sl + ': forbidden tag on ' + dp.id);
        }
      }
      return bad;
    },
    'on its lot': function (H) {
      const F = H.frame, n = H.need, bad = [];
      if (n.w > H.lot.w + 1e-6) bad.push('width ' + n.w + ' > lot ' + H.lot.w);
      if (n.d > H.lot.d + 1e-6) bad.push('depth ' + n.d + ' > lot ' + H.lot.d);
      if (F.kind !== 'neo_ancient_villa') {
        const frontSpace = H.lot.d / 2 - (F.cz + F.D / 2);
        if (n.front > frontSpace + 1e-6) bad.push('front needs ' + n.front + ', has ' + r2(frontSpace));
      }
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
    return [H.wealth, F.kind, F.storeys, S.profile, S.wallTone].join('/') + '|' +
      ks.map(function (k) { return k + '=' + H.slots[k]; }).join(',') + gStr;
  }

  const E = KMH.create({
    name: 'PYLMOD', idPrefix: 'pylmod-', kitId: 'pylon', defaultWealth: 'middle',
    lockedSlots: ['frame', 'F.roof', 'profile', 'rig'],
    graftSlots: GRAFT_SLOTS,
    parts: PARTS, wealth: WEALTH, cap: CAP, frameTris: FRAME_TRIS,
    frameOf: frameOf, styleOf: styleOf, fill: fill, needOf: needOf,
    extraTris: extraTris, interior: interior, rules: RULES, signature: signature
  });

  return Object.assign(E, { RIG_MANDATORY_FRAMES: RIG_MANDATORY_FRAMES });
})();
if (typeof module !== 'undefined') module.exports = PYLMOD;
