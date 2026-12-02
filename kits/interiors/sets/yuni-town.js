/* ======================== Interior set: Yuni town keys (the Yuni base kit: kits/yuni 55-59b, settlements/locus 56-59) ========
   Split from Verge's yuni.js when main's yuni.js (Mungo: the six middle-class houses, in detail) met it in a merge
   (2026-10-05): this set holds every non-mid key of kits/yuni (civic, park, trade, poor, rich), plus the Lower Verge
   fallback keys. Lookups search every set.
   Local frame = the builder's F: origin at the footprint centre on the ground, +z the front (the door side), metres.
   Furniture cultures: poor -> yuni-poor, Sahelian / Djenne / Tiebele / Sankore -> sahelian, middle and trade -> yuni-common,
   rich & Gaudi civic -> yuni-court, Order of Historians -> order.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect;
  const R3 = function (v) { return Math.round(v * 1000) / 1000; };
  const PI = Math.PI;
  const STEEP = { w: 0.9, riser: 0.2, tread: 0.22 };

  function onRing(r, n, cx, cz, a) {
    const step = 2 * PI / n, mid = Math.round(a / step) * step, d = r * Math.cos(PI / n) / Math.cos(a - mid);
    return [R3(cx + d * Math.sin(a)), R3(cz + d * Math.cos(a))];
  }

  /* ---- 1. Chapter house of the Historians (59-civic.js) */
  const CH_C = [0, 2];
  function chPol(r, a) { return [R3(CH_C[0] + r * Math.cos(a)), R3(CH_C[1] + r * Math.sin(a))]; }
  function chWing(id, a0, a1) {
    const n = 8, poly = [];
    for (let i = 0; i <= n; i++) poly.push(chPol(21.5, a0 + (a1 - a0) * i / n));
    for (let i = n; i >= 0; i--) poly.push(chPol(16.5, a0 + (a1 - a0) * i / n));
    const da = (a1 - a0) / 4;
    return { id: id, poly: poly, y: 0.06, levels: [{ h: 3.0 }, { h: 2.9 }], wall: 0.45, roof: 'flat',
      doors: [{ at: chPol(16.5, a0 + da * 1.5), w: 2.4, swing: 'none' }, { at: chPol(16.5, a0 + da * 2.5), w: 2.4, swing: 'none' }],
      program: [['library', 'study'], ['dormitory', 'dormitory']] };
  }

  /* ---- 2. Arcaded market hall (56-mid.js) */
  const mhFix = [[-6.5, 0, 0.9, 0.9, 4.9], [0, 0, 0.9, 0.9, 4.9], [6.5, 0, 0.9, 0.9, 4.9],
    [-9.6, -5.7, 0.7, 0.7, 4.9], [9.6, -5.7, 0.7, 0.7, 4.9], [-9.6, 5.7, 0.7, 0.7, 4.9], [9.6, 5.7, 0.7, 0.7, 4.9],
    [-7.5, 2.5, 2.6, 1.1, 1.4], [-2.5, -2.5, 2.6, 1.1, 1.4], [3.5, 2.5, 2.6, 1.1, 1.4], [8, -2.5, 2.6, 1.1, 1.4],
    [-4.5, -3.5, 1.0, 1.0, 1.3], [5.6, 3.2, 0.9, 0.9, 1.2]].map(function (f, i) {
    return { id: 'mh-' + i, kind: i < 7 ? 'post' : 'counter', x: f[0], z: f[1], ry: 0, w: f[2], d: f[3], h: f[4], reach: false };
  });
  function marketHall(fx, bx) {
    return [{ id: 'hall', kind: 'shop', poly: rect(19.8, 12.0, 0, 0), y: 0.3, h: 4.4, fixtures: mhFix,
      doors: [{ at: [fx, 6.0], w: 2.8, swing: 'none' }, { at: [bx, -6.0], w: 2.8, swing: 'none' },
        { at: [-9.9, 0], w: 2.8, swing: 'none' }, { at: [9.9, 0], w: 2.8, swing: 'none' }] }];
  }

  /* ---- 3. Shop-house & Tavern & Caravanserai (56-mid.js) */
  function shopHouse(m, st) {
    return [{ id: 'house', poly: rect(8.2, 6.4, 0, -2.1), y: 0.1, levels: st === 3 ? [{ h: 2.9 }, { h: 2.9 }, { h: 2.9 }] : [{ h: 2.9 }, { h: 2.9 }],
      wall: 0.45, roof: 'flat',
      doors: [{ at: [R3(-m * 1.35), 1.1], w: 3.2, swing: 'none' }, { at: [R3(m * 2.55), 1.1], w: 1.15 }],
      program: st === 3 ? [['shop', 'store'], ['living', 'bedroom'], ['bedroom', 'store']] : [['shop', 'store'], ['living', 'bedroom']] }];
  }
  function tavern(m, st) {
    const bx = R3(-m * 2.5), kx = R3(m * 4.15);
    return {
      bodies: [{ id: 'house', poly: rect(8.4, 6.4, bx, -2.5), y: 0.1, levels: st === 3 ? [{ h: 2.9 }, { h: 2.9 }, { h: 2.9 }] : [{ h: 2.9 }, { h: 2.9 }],
        wall: 0.45, roof: 'flat', doors: [{ at: [bx, 0.7], w: 1.5 }],
        program: st === 3 ? [['tavern', 'store'], ['bedroom', 'bedroom'], ['bedroom', 'bedroom']] : [['tavern', 'store'], ['bedroom', 'bedroom']] }],
      rooms: [{ id: 'kitchen', kind: 'kitchen', poly: rect(3.2, 2.6, kx, -4.0), y: 0, h: 2.6, doors: [{ at: [kx, -2.7], w: 1.0 }] }]
    };
  }
  const caravanRooms = (function () {
    const out = [], LB = 79, D = [];
    for (let k = 0; k < 8; k++) D.push(R3((2 * k - 7) * LB / 15));
    const ends = 38.6, zb = -32.45, db = 3.9;
    function cells(xs, lo, hi) { const b = [lo]; for (let i = 0; i < xs.length - 1; i++) b.push((xs[i] + xs[i + 1]) / 2); b.push(hi); return b; }
    const bg = cells(D, -ends, ends), kindsG = ['store', 'dormitory', 'store', 'kitchen', 'tavern', 'store', 'dormitory', 'store'];
    D.forEach(function (x, k) {
      const x0 = bg[k] + (k ? 0.1 : 0), x1 = bg[k + 1] - (k < 7 ? 0.1 : 0);
      out.push({ id: 'back-' + k, kind: kindsG[k], poly: rect(R3(x1 - x0), db, R3((x0 + x1) / 2), zb), y: 0.06, h: 4.0, doors: [{ at: [x, -30.5], w: 1.1 }] });
    });
    const DU = [D[0], D[2], D[4], D[6]], bu = cells(DU, -ends, ends);
    DU.forEach(function (x, k) {
      const x0 = bu[k] + (k ? 0.1 : 0), x1 = bu[k + 1] - (k < 3 ? 0.1 : 0);
      out.push({ id: 'back-up-' + k, kind: 'dormitory', level: 1, poly: rect(R3(x1 - x0), db, R3((x0 + x1) / 2), zb), y: 4.4, h: 3.5, doors: [{ at: [x, -30.5], w: 1.1 }] });
    });
    const DR = [-25, -15, -5, 5, 15, 25], br = cells(DR, -26.8, 26.8), kindsR = ['dormitory', 'dormitory', 'store', 'dormitory', 'dormitory', 'store'];
    DR.forEach(function (z, k) {
      const z0 = br[k] + (k ? 0.1 : 0), z1 = br[k + 1] - (k < 5 ? 0.1 : 0);
      out.push({ id: 'right-' + k, kind: kindsR[k], poly: rect(db, R3(z1 - z0), 44.45, R3((z0 + z1) / 2)), y: 0.06, h: 4.0, doors: [{ at: [42.5, z], w: 1.1 }] });
    });
    [-1, 1].forEach(function (s) {
      [[13, 11.0, 18.15, 'store'], [23.5, 18.35, 28.65, 'dormitory'], [34, 28.85, 38.6, 'dormitory']].forEach(function (c, k) {
        out.push({ id: (s < 0 ? 'front-w-' : 'front-e-') + k, kind: c[3], poly: rect(R3(c[2] - c[1]), db, R3(s * (c[1] + c[2]) / 2), 32.45), y: 0.06, h: 4.0,
          doors: [{ at: [R3(s * c[0]), 30.5], w: 1.1 }] });
      });
    });
    return out;
  })();

  /* ---- 4. Merchant prince's palace & Oligarch's tower-house (58-rich.js) */
  function merchantPalace(dox) {
    const up = rect(18, 14.3, 0, -0.35);
    return [{ id: 'palace', poly: rect(17.6, 9.5, 0, -2.75), y: 0, wall: 0.5, roof: 'flat', slab: 0.3,
      levels: [{ h: 4.6 }, { h: 3.4, poly: up }, { h: 2.8, poly: up }],
      doors: [{ at: [dox, 2.0], w: 1.5 }],
      program: [['hall', 'store', 'kitchen'], ['living', 'bedroom', 'study'], ['bedroom', 'bedroom', 'store']] }];
  }
  function oligarchTower(GY) {
    const st = Math.floor(GY / 3.5), n = 16, out = [];
    const kinds = ['living', 'kitchen', 'hall', 'bedroom', 'study'];
    for (let s = 0; s < st; s++) {
      const y = R3(s * 3.5 + 0.1), rB = 3.5 + 1.1 * Math.pow(Math.max(0, 1 - (y + 1.5) / GY), 1.6);
      const rIn = R3(rB - 0.45);
      const fix = [{ id: 'spiral-' + s, kind: s ? 'stairwell' : 'stair', x: 0, z: R3(-rIn + 0.85), ry: 0, w: 1.4, d: 1.4, h: 3.1, clearance: { front: 0.65 } }];
      const doors = s === 0 ? [{ at: onRing(rIn, n, 0, 0, 0), w: 1.4 }] : [];
      out.push({ id: 'floor-' + s, kind: kinds[s % kinds.length], level: s, poly: SH.circle(rIn, n, 0, 0), y: y, h: 3.1, doors: doors, fixtures: fix });
    }
    return out;
  }

  /* ---- 5. Flat-roofed mud house L-plan (57-poor.js) */
  const mudL = [[-4.6, 3.9], [-0.6, 3.9], [-0.6, 0.5], [4.6, 0.5], [4.6, -4.1], [-4.0, -4.1], [-4.0, -0.1], [-4.6, -0.1]];

  /* ---- 6. Elliptical Archive polygon (59-civic.js: a = 25.5, b = 14.2 at cz = -4) */
  const archivePoly = (function () {
    const pts = [], n = 28, a = 25.4, b = 14.0, cz = -4.0;
    for (let i = 0; i < n; i++) {
      const th = (i / n) * 2 * PI;
      pts.push([R3(a * Math.sin(th)), R3(cz + b * Math.cos(th))]);
    }
    return pts;
  })();

  /* ---- 7. Library of Yuni fixtures (59b-civic-library.js branching columns) */
  const libCols = (function () {
    const out = [];
    [-1, 1].forEach(function (sg) {
      [-16, -10, -4, 2, 8].forEach(function (cz2, ci) {
        out.push({ id: 'bcol-' + (sg < 0 ? 'w' : 'e') + ci, kind: 'post', x: sg * 12.6, z: cz2, ry: 0, w: 2.1, d: 2.1, h: 5.5, reach: false });
      });
    });
    return out;
  })();

  IX.sets.add({ set: 'yuni-town', title: 'Yuni base kit: all civic, park, trade, poor, and rich buildings', culture: 'yuni-common', items: [
    /* ==================== CIVIC & PARK (59-civic.js, 59a-civic-park.js, 59b-civic-library.js) ==================== */
    { key: 'civic_chapter_house', name: 'Chapter house of the Historians', culture: 'order', wealth: 0.78, types: ['civic', 'religious'], lot: [56, 48],
      rooms: [
        { id: 'chapter-library', kind: 'library', poly: SH.circle(7.0, 20, 0, -15.5), y: 0.1, h: 7.0, doors: [{ at: [0, -8.5], w: 1.7 }] },
        { id: 'shrine', kind: 'shrine', poly: SH.circle(5.5, 16, -19, 2), y: 0.1, h: 5.0, doors: [{ at: [R3(-19 + 5.5 * Math.cos(-0.35)), R3(2 + 5.5 * Math.sin(-0.35))], w: 1.3 }] },
        { id: 'scriptorium', kind: 'study', poly: SH.circle(5.5, 16, 19, 2), y: 0.1, h: 5.0, doors: [{ at: [R3(19 + 5.5 * Math.cos(PI + 0.35)), R3(2 + 5.5 * Math.sin(PI + 0.35))], w: 1.3 }] }],
      bodies: [chWing('west-wing', PI + 0.31, PI + 1.14), chWing('east-wing', 2 * PI - 1.14, 2 * PI - 0.31)],
      note: 'the Order of Historians: the great drum is their library, the west drum a shrine, the east drum a scriptorium; the two curved two-storey gallery wings hold reading rooms below and dormitories above' },

    { key: 'civic_archive', name: 'Archive of the Order', culture: 'order', wealth: 0.82, types: ['civic'], lot: [60, 44],
      bodies: [{ id: 'archive', poly: archivePoly, y: 0.08, levels: [{ h: 5.4 }], wall: 0.5, roof: 'flat',
        doors: [{ at: [0, 10.0], w: 3.0 }], program: ['library', 'study', 'library'] }],
      note: 'the elliptical fin-piered Archive under its wavy plaster roof (a 26, b 14.5 at z -4, portal on +z); the louvred ventilation tower (r 3.4) has no room door' },

    { key: 'civic_hall_records', name: 'Hall of Records', culture: 'sahelian', wealth: 0.78, types: ['civic'], lot: [50, 40],
      bodies: [{ id: 'hall', poly: rect(42.0, 28.0, 0, -3.0), y: 1.4, levels: [{ h: 4.8 }, { h: 4.6 }], wall: 0.55, roof: 'flat',
        doors: [{ at: [-6.1, 11.0], w: 1.9 }, { at: [6.1, 11.0], w: 1.9 }, { at: [21.0, -1.25], w: 1.5 }],
        program: [['hall', 'library', 'study'], ['library', 'study', 'store']] }],
      note: 'the great Djenne-pilastered Hall of Records (42 x 28 on the 1.4 m tiled plinth, twin portals at x +-6.1 and side door on +x); the three front tower-buttresses are solid' },

    { key: 'civic_sankore_spire', name: 'Sankore spire', culture: 'sahelian', wealth: 0.55, types: ['civic', 'religious'], lot: [16, 16],
      bodies: [{ id: 'prayer-hall', poly: rect(12.6, 5.8, 0, -4.2), y: 0.05, levels: [{ h: 3.4 }], wall: 0.45, roof: 'flat',
        doors: [{ at: [0, -1.3], w: 1.3 }], program: ['shrine', 'library'] }],
      note: 'the battered reading and prayer hall (13.6 x 6.4 at z -4.2) behind the pyramidal toron-bristling spire; the walled forecourt is open' },
    { key: 'civic_sankore_spire#1', name: 'Sankore spire (variant 2: whitewashed)', like: 'civic_sankore_spire',
      note: 'variant 0\'s spire and rear hall in crisp whitewash on a black base' },

    { key: 'civic_bathhouse', name: 'Bathhouse of the mosaic domes', culture: 'yuni-court', wealth: 0.72, types: ['civic', 'infrastructure'], lot: [24, 18],
      bodies: [{ id: 'baths', poly: rect(18.4, 10.4, 0, -2.6), y: 0.05, levels: [{ h: 3.2 }], wall: 0.45, roof: 'flat',
        doors: [{ at: [0, 2.6], w: 1.6 }], program: ['antechamber', 'bath', 'bath'] }],
      note: 'the five-domed bathhouse hall (18.4 x 10.4 at z -2.6, entered through the mosaic parabolic porch); the cistern basin and boiler chimney stand outside' },

    { key: 'civic_bell_tower', name: 'Watch-and-bell tower', types: ['civic', 'infrastructure'], lot: [8, 8],
      skip: 'an open four-way arcaded ground base under a 2.4 m belfry shaft and 1 m spiral stair turret: no habitable room' },
    { key: 'park_serpentine_bench', name: 'Serpentine bench terrace', types: ['park'], lot: [30, 14],
      skip: 'an open mosaic park terrace and undulating bench, no walls or roof' },
    { key: 'park_hypostyle', name: 'Hypostyle hall of leaning columns', types: ['park'], lot: [24, 18],
      skip: 'an open-sided columned park shelter under a roof terrace, no enclosing walls' },
    { key: 'park_lizard_stair', name: 'Lizard stair', types: ['park'], lot: [16, 22],
      skip: 'a monumental exterior park stair and mosaic salamander fountain' },

    { key: 'park_gatehouse', name: 'Gingerbread gate lodge', culture: 'yuni-court', wealth: 0.75, types: ['park', 'civic'], lot: [9, 8],
      rooms: [{ id: 'lodge', kind: 'guard', poly: SH.circle(2.85, 14, 0, 0), y: 0.05, h: 3.8,
        doors: [{ at: onRing(2.85, 14, 0, 0, 0), w: 1.1 }] }],
      note: 'variant 0: the Park Guell stone-and-trencadis gate lodge drum (R 3.3, H 4.3) under its mushroom mosaic dome and checkered spire' },
    { key: 'park_gatehouse#1', name: 'Gingerbread gate lodge (variant 2: twin drums and amanita cupola)', culture: 'yuni-court', wealth: 0.75, types: ['park', 'civic'], lot: [9, 8],
      rooms: [
        { id: 'main-drum', kind: 'guard', poly: SH.circle(2.45, 14, -1.2, 0), y: 0.05, h: 3.9,
          doors: [{ at: onRing(2.45, 14, -1.2, 0, 0), w: 1.1 }, { at: [1.1, 0.2], w: 0.85, to: '.side-drum', swing: 'none' }] },
        { id: 'side-drum', kind: 'store', poly: SH.circle(1.65, 12, 2.2, 0.4), y: 0.05, h: 2.9,
          doors: [{ at: [1.1, 0.2], w: 0.85, to: '.main-drum', swing: 'none' }] }],
      note: 'variant 1: the main drum at x -1.2 under the amanita cupola and the smaller overlapping side drum at (2.2, 0.4)' },

    { key: 'park_viaduct', name: 'Leaning stone viaduct', types: ['park', 'infrastructure'], lot: [30, 8],
      skip: 'an open leaning-column stone park viaduct carrying an elevated roadway' },
    { key: 'park_fountain_roundel', name: 'Mosaic fountain roundel', types: ['park', 'fountain'], lot: [10, 10],
      skip: 'an open circular trencadis fountain basin in a plaza' },

    { key: 'civic_library', name: 'Library of Yuni', culture: 'yuni-court', wealth: 0.88, types: ['civic'], lot: [64, 52],
      rooms: [{ id: 'reading-hall', kind: 'library', poly: rect(44.4, 30.8, 0, -2.8), y: 0.55, h: 5.6, fixtures: libCols,
        doors: [{ at: [0, 12.6], w: 3.6, swing: 'none' }, { at: [-16.4, 12.6], w: 2.2 }] }],
      note: 'the Casa Batllo / Sagrada branching-column reading hall (46.8 x 32.4 on the 0.55 m plinth); the ten branching columns are fixtures, and the three-sided bone-column cloister is open' },

    { key: 'civic_school', name: 'School of the Order', culture: 'yuni-common', wealth: 0.55, types: ['civic'], lot: [46, 30],
      bodies: [{ id: 'school', poly: rect(34.0, 11.2, 0, -5.5), y: 0.05, levels: [{ h: 3.3 }], wall: 0.45, roof: 'flat',
        doors: [{ at: [0, 0.1], w: 1.9 }], program: ['school', 'school', 'library'] }],
      note: 'Gaudi\'s conoid-roofed School of the Order: planned on the straight inner envelope between the undulating brick walls (z -11.1..0.1), entered through the mosaic porch at x 0' },
    { key: 'civic_school#1', name: 'School of the Order (variant 2: long wave)', culture: 'yuni-common', wealth: 0.55, types: ['civic'], lot: [46, 30],
      bodies: [{ id: 'school', poly: rect(38.4, 10.6, 0, -5.5), y: 0.05, levels: [{ h: 3.3 }], wall: 0.45, roof: 'flat',
        doors: [{ at: [0, -0.2], w: 1.9 }], program: ['school', 'school', 'library'] }],
      note: 'variant 1: wider 41 m long-wave brick hull, bell turret on the right' },
    { key: 'civic_school#2', name: 'School of the Order (variant 3: tight wave, whitewashed)', culture: 'yuni-common', wealth: 0.6, types: ['civic'], lot: [46, 30],
      bodies: [{ id: 'school', poly: rect(36.8, 11.4, 0, -5.5), y: 0.05, levels: [{ h: 3.3 }], wall: 0.45, roof: 'flat',
        doors: [{ at: [0, 0.2], w: 1.9 }], program: ['school', 'library', 'school'] }],
      note: 'variant 2: whitewashed tight-wave hull with blue mosaic trim' },

    /* ==================== TRADE (56-mid.js) ==================== */
    { key: 'trade_market_hall', name: 'Arcaded market hall', culture: 'yuni-common', wealth: 0.6, types: ['market/shop'], lot: [22, 14],
      rooms: marketHall(0, 0),
      note: 'one open hall inside the arcades (19.8 x 12 on the 0.3 m plinth); the inner piers, corner piers, the four stall counters and two big pots are fixtures' },
    { key: 'trade_market_hall#1', name: 'Arcaded market hall (variant 2: flat roof and three domes)', culture: 'yuni-common', wealth: 0.6, types: ['market/shop'], lot: [22, 14],
      rooms: marketHall(2.475, -2.475), note: 'four arcade bays front and back, ways in at x +-2.475' },

    { key: 'prop_market_stall', name: 'Market stall', culture: 'yuni-common', wealth: 0.45, types: ['market/shop'], lot: [3, 3],
      skip: 'an open counter under an awning on two posts, no walls' },
    { key: 'prop_market_tent', name: "Nomad's goat-hair tent", culture: 'nomad', wealth: 0.35, types: ['market/shop'], lot: [5, 5],
      skip: 'a low open-fronted tent (0.95 m at the eaves) over the trader\'s bales' },
    { key: 'prop_fountain_kiosk', name: 'Domed fountain kiosk', types: ['fountain', 'infrastructure'], lot: [6, 6],
      skip: 'an open four-arch domed public water kiosk over a basin, no enclosed room' },

    { key: 'trade_shop_house', name: 'Shop-house', culture: 'yuni-common', wealth: 0.55, types: ['market/shop', 'single-family dwelling'], lot: [9, 11],
      bodies: shopHouse(1, 2),
      note: 'variant 0: shop and store below, living room and bedroom above' },
    { key: 'trade_shop_house#1', name: 'Shop-house (variant 2)', culture: 'yuni-common', wealth: 0.55, types: ['market/shop', 'single-family dwelling'], lot: [9, 11],
      bodies: shopHouse(-1, 2), note: 'variant 1: mirrored' },
    { key: 'trade_shop_house#2', name: 'Shop-house (variant 3)', like: 'trade_shop_house', note: 'variant 2: plan of variant 0' },
    { key: 'trade_shop_house#3', name: 'Shop-house (variant 4: three storeys)', culture: 'yuni-common', wealth: 0.55, types: ['market/shop', 'single-family dwelling'], lot: [9, 11],
      bodies: shopHouse(-1, 3), note: 'variant 3: mirrored, three storeys' },

    Object.assign({ key: 'trade_tavern', name: 'Tavern with shaded yard', culture: 'yuni-common', wealth: 0.55, types: ['tavern/inn'], lot: [14, 12],
      note: 'variant 0: taproom and store below, guest bedrooms above, kitchen lean-to in yard' }, tavern(1, 2)),
    Object.assign({ key: 'trade_tavern#1', name: 'Tavern with shaded yard (variant 2: three storeys)', culture: 'yuni-common', wealth: 0.55, types: ['tavern/inn'], lot: [14, 12],
      note: 'variant 1: mirrored, three storeys' }, tavern(-1, 3)),

    { key: 'trade_potter_yard', name: "Potter's yard with beehive kiln", culture: 'yuni-common', wealth: 0.42, types: ['industry', 'market/shop'], lot: [14, 12],
      bodies: [{ id: 'potter-house', poly: rect(5.4, 4.8, -3.6, -2.9), y: 0.05, levels: [{ h: 3.0 }], wall: 0.45, roof: 'flat',
        doors: [{ at: [-3.6, -0.5], w: 1.3 }], program: ['workshop'] }],
      note: 'variant 0: the potter\'s rbody workshop (5.6 x 5.0 at (-3.6, -2.9)) inside the walled kiln yard; the beehive kiln and pole-shaded kick-wheel stand in the open yard' },
    { key: 'trade_potter_yard#1', name: "Potter's yard with beehive kiln (variant 2: mirrored, whitewashed)", culture: 'yuni-common', wealth: 0.42, types: ['industry', 'market/shop'], lot: [14, 12],
      bodies: [{ id: 'potter-house', poly: rect(5.4, 4.8, 3.6, -2.9), y: 0.05, levels: [{ h: 3.0 }], wall: 0.45, roof: 'flat',
        doors: [{ at: [3.6, -0.5], w: 1.3 }], program: ['workshop'] }],
      note: 'variant 1: mirrored, house at (+3.6, -2.9) and two kilns in the yard' },

    { key: 'trade_smithy', name: 'Smithy (open forge)', culture: 'yuni-common', wealth: 0.45, types: ['industry'], lot: [12, 12],
      bodies: [{ id: 'back-shop', poly: rect(10.6, 4.0, 0, -3.5), y: 0.05, levels: [{ h: 3.2 }], wall: 0.45, roof: 'flat',
        doors: [{ at: [3.0, -1.5], w: 1.1 }], program: ['smithy', 'store'] }],
      note: 'variant 0: the enclosed rear workshop range (11.0 x 4.2 at z -3.5, door at x +3.0 behind the covered forge porch)' },
    { key: 'trade_smithy#1', name: 'Smithy (variant 2: mirrored, whitewashed)', culture: 'yuni-common', wealth: 0.45, types: ['industry'], lot: [12, 12],
      bodies: [{ id: 'back-shop', poly: rect(10.6, 4.0, 0, -3.5), y: 0.05, levels: [{ h: 3.2 }], wall: 0.45, roof: 'flat',
        doors: [{ at: [-3.0, -1.5], w: 1.1 }], program: ['smithy', 'store'] }],
      note: 'variant 1: mirrored (door at x -3.0)' },

    { key: 'trade_dyer_yard', name: "Dyer's yard with vats", culture: 'yuni-common', wealth: 0.45, types: ['industry', 'market/shop'], lot: [16, 12],
      bodies: [{ id: 'dyer-house', poly: rect(6.0, 4.4, -4.4, -3.2), y: 0.05, levels: [{ h: 3.1 }], wall: 0.45, roof: 'flat',
        doors: [{ at: [-4.4, -1.0], w: 1.3 }], program: ['workshop'] }],
      note: 'variant 0: the dyer\'s mordant and cloth storehouse (6.2 x 4.6 at (-4.4, -3.2)); the dye vats and drying lines fill the open yard' },
    { key: 'trade_dyer_yard#1', name: "Dyer's yard with vats (variant 2: mirrored, blue wash)", culture: 'yuni-common', wealth: 0.45, types: ['industry', 'market/shop'], lot: [16, 12],
      bodies: [{ id: 'dyer-house', poly: rect(6.0, 4.4, 4.4, -3.2), y: 0.05, levels: [{ h: 3.1 }], wall: 0.45, roof: 'flat',
        doors: [{ at: [4.4, -1.0], w: 1.3 }], program: ['workshop'] }],
      note: 'variant 1: mirrored (house at (+4.4, -3.2), eight dye vats)' },

    { key: 'trade_craft_shed', name: "Weaver's and carpenter's shed", culture: 'yuni-common', wealth: 0.42, types: ['industry'], lot: [13, 11],
      rooms: [{ id: 'weaver-shed', kind: 'workshop', poly: rect(11.2, 5.2, 0, -2.2), y: 0.05, h: 3.3,
        doors: [{ at: [-3.8, 0.4], w: 2.4, swing: 'none' }, { at: [3.8, 0.4], w: 2.4, swing: 'none' }],
        fixtures: [
          { id: 'upright-loom', kind: 'loom', x: 0, z: -0.6, ry: 0, w: 2.2, d: 0.4, h: 2.6, reach: false },
          { id: 'bolt-table', kind: 'table', x: -3.8, z: -2.4, ry: 0, w: 1.2, d: 2.0, h: 1.2, reach: false }] }],
      note: 'variant 0 (weaver): three-bay arcaded mono-pitch craft shed (12.2 x 6.1, z -5.2..0.9); the builder\'s upright loom and cloth bench are fixtures' },
    { key: 'trade_craft_shed#1', name: "Weaver's and carpenter's shed (variant 2: carpenter)", culture: 'yuni-common', wealth: 0.42, types: ['industry'], lot: [13, 11],
      rooms: [{ id: 'carpenter-shed', kind: 'workshop', poly: rect(11.2, 5.2, 0, -2.2), y: 0.05, h: 3.3,
        doors: [{ at: [-3.8, 0.4], w: 2.4, swing: 'none' }, { at: [0, 0.4], w: 2.4, swing: 'none' }, { at: [3.8, 0.4], w: 2.4, swing: 'none' }],
        fixtures: [
          { id: 'bench', kind: 'workbench', x: -3.6, z: -1.6, ry: 0, w: 2.6, d: 0.9, h: 0.9, reach: false },
          { id: 'plank-stack', kind: 'stack', x: 3.4, z: -2.2, ry: 0, w: 3.4, d: 0.9, h: 0.6, reach: false }] }],
      note: 'variant 1 (carpenter): the builder\'s joinery bench and plank stack inside the shed are fixtures' },

    { key: 'trade_caravanserai', name: 'Caravanserai of the desert road', culture: 'yuni-common', wealth: 0.65, types: ['tavern/inn', 'market/shop'], lot: [96, 72],
      rooms: caravanRooms,
      note: 'one room behind each gallery door: eight ground rooms and four upper dormitories at the back, six on the right, three each side of the gate' },

    /* ==================== POOR (57-poor.js) ==================== */
    { key: 'poor_musgum', name: 'Musgum shell house', culture: 'yuni-poor', wealth: 0.18, types: ['single-family dwelling'], lot: [12, 11],
      rooms: [{ id: 'shell', kind: 'cottage', poly: SH.circle(3.15, 14, 0, -0.6), y: 0.05, h: 3.2,
        doors: [{ at: onRing(3.15, 14, 0, -0.6, 0), w: 1.0, swing: 'none' }] }],
      note: 'variant 0: one fluted parabolic Musgum adobe dome (R ~3.8 at z -0.6, H ~8.5) with horseshoed portal on +z' },
    { key: 'poor_musgum#1', name: 'Musgum shell house (variant 2: paired shells and curved yard wall)', culture: 'yuni-poor', wealth: 0.18, types: ['single-family dwelling'], lot: [12, 11],
      rooms: [
        { id: 'main-shell', kind: 'bedroom', poly: SH.circle(2.2, 12, -2.85, -1.3), y: 0.05, h: 2.8,
          doors: [{ at: onRing(2.2, 12, -2.85, -1.3, 0), w: 0.95, swing: 'none' }] },
        { id: 'cook-shell', kind: 'kitchen', poly: SH.circle(1.9, 12, 3.0, -0.5), y: 0.05, h: 2.6,
          doors: [{ at: onRing(1.9, 12, 3.0, -0.5, 0), w: 0.9, swing: 'none' }] }],
      note: 'variant 1: two fluted Musgum shells joined by a low curved yard wall — sleeping shell on the left, cooking/grain shell on the right' },
    { key: 'poor_musgum#2', name: 'Musgum shell house (variant 3: wide red-adobe shell with granary)', culture: 'yuni-poor', wealth: 0.2, types: ['single-family dwelling'], lot: [12, 11],
      rooms: [{ id: 'shell', kind: 'cottage', poly: SH.circle(3.55, 14, 0, -0.7), y: 0.05, h: 3.0,
        doors: [{ at: onRing(3.55, 14, 0, -0.7, 0), w: 1.0, swing: 'none' }] }],
      note: 'variant 2: wider red-adobe Musgum dome (R ~4.3 at z -0.7); the stilted granary jar at (-4.9, 3.6) is an exterior prop' },

    { key: 'poor_egg_hut', name: 'Painted egg hut', culture: 'yuni-poor', wealth: 0.22, types: ['single-family dwelling'], lot: [8, 9],
      rooms: [{ id: 'egg', kind: 'cottage', poly: SH.circle(2.35, 12, 0, -0.9), y: 0.05, h: 2.7,
        doors: [{ at: onRing(2.35, 12, 0, -0.9, 0), w: 1.0, swing: 'none' }] }],
      note: 'variant 0: ovoid adobe shell hut (R ~2.8 at z -0.9) under a thatch hood and parabolic porch' },
    { key: 'poor_egg_hut#1', name: 'Painted egg hut (variant 2: white-banded)', like: 'poor_egg_hut',
      note: 'variant 1: same ovoid room with whitewash lower band' },
    { key: 'poor_egg_hut#2', name: 'Painted egg hut (variant 3: polychrome)', like: 'poor_egg_hut',
      note: 'variant 2: same ovoid room with painted polychrome bands' },

    { key: 'poor_cone_cluster', name: 'Thatched cone hut cluster', culture: 'yuni-poor', wealth: 0.16, types: ['single-family dwelling'], lot: [14, 12],
      rooms: [
        { id: 'west-hut', kind: 'bedroom', poly: SH.circle(1.65, 10, -3.7, -1.6), y: 0.5, h: 2.0,
          doors: [{ at: onRing(1.65, 10, -3.7, -1.6, 0.95), w: 0.85, swing: 'none' }] },
        { id: 'east-hut', kind: 'kitchen', poly: SH.circle(1.75, 10, 3.9, -0.9), y: 0.5, h: 2.0,
          doors: [{ at: onRing(1.75, 10, 3.9, -0.9, -1.05), w: 0.85, swing: 'none' }] }],
      note: 'variant 0: Mandara stone-plinth cluster — the two largest huts (R 1.9 and 2.0) hold the sleeping room and kitchen; smaller storage cones are under 3 m across' },
    { key: 'poor_cone_cluster#1', name: 'Thatched cone hut cluster (variant 2: six-hut ring)', culture: 'yuni-poor', wealth: 0.16, types: ['single-family dwelling'], lot: [14, 12],
      rooms: [
        { id: 'front-hut', kind: 'cottage', poly: SH.circle(1.68, 12, -3.5, 1.6), y: 0.5, h: 2.2,
          doors: [{ at: onRing(1.68, 12, -3.5, 1.6, 1.65), w: 0.8, swing: 'none' }] },
        { id: 'back-hut', kind: 'store', poly: SH.circle(1.62, 12, 2.1, -2.9), y: 0.5, h: 2.1,
          doors: [{ at: onRing(1.62, 12, 2.1, -2.9, -0.45), w: 0.8, swing: 'none' }] }],
      note: 'variant 1: the two main huts (R 1.75 and 1.7 under high conical thatch) furnished as living/sleeping hut and grain-store hut' },
    { key: 'poor_cone_cluster#2', name: 'Thatched cone hut cluster (variant 3: three large cones)', culture: 'yuni-poor', wealth: 0.16, types: ['single-family dwelling'], lot: [14, 12],
      rooms: [
        { id: 'west-hut', kind: 'bedroom', poly: SH.circle(1.8, 10, -3.4, -1.3), y: 0.5, h: 2.1,
          doors: [{ at: onRing(1.8, 10, -3.4, -1.3, 0.96), w: 0.85, swing: 'none' }] },
        { id: 'mid-hut', kind: 'kitchen', poly: SH.circle(1.75, 10, 1.3, -2.3), y: 0.5, h: 2.1,
          doors: [{ at: onRing(1.75, 10, 1.3, -2.3, -0.3), w: 0.85, swing: 'none' }] }],
      note: 'variant 2: the two 4 m diameter huts furnished as bedroom and kitchen' },

    { key: 'poor_mud_house', name: 'Flat-roofed mud house', culture: 'yuni-poor', wealth: 0.22, types: ['single-family dwelling'], lot: [11, 9],
      bodies: [{ id: 'house', poly: rect(7.2, 5.0, 0, -0.6), y: 0, levels: [{ h: 2.4 }], wall: 0.45, roof: 'flat', doors: [{ at: [-1.2, 1.9], w: 0.95 }], program: ['cottage'] }],
      note: 'variant 0: one banco room 7.2 x 5.0' },
    { key: 'poor_mud_house#1', name: 'Flat-roofed mud house (variant 2)', culture: 'yuni-poor', wealth: 0.22, types: ['single-family dwelling'], lot: [11, 9],
      bodies: [{ id: 'house', poly: rect(8.8, 5.6, 0, -0.8), y: 0, levels: [{ h: 2.6 }], wall: 0.45, roof: 'flat', doors: [{ at: [0.8, 2.0], w: 0.95 }], program: ['cottage'] }],
      note: 'variant 1: one room 8.8 x 5.6' },
    { key: 'poor_mud_house#2', name: 'Flat-roofed mud house (variant 3: L-shape)', culture: 'yuni-poor', wealth: 0.22, types: ['single-family dwelling'], lot: [11, 9],
      bodies: [{ id: 'house', poly: mudL, y: 0, levels: [{ h: 2.2 }], wall: 0.45, roof: 'flat', doors: [{ at: [1.9, 0.5], w: 0.95 }], program: ['living', 'bedroom'] }],
      note: 'variant 2: L-shaped mud house' },
    { key: 'poor_mud_house#3', name: 'Flat-roofed mud house (variant 4: two rooms and a yard)', culture: 'yuni-poor', wealth: 0.22, types: ['single-family dwelling'], lot: [11, 9],
      bodies: [
        { id: 'room', poly: rect(4.9, 4.0, -2.5, -2.1), y: 0, levels: [{ h: 2.4 }], wall: 0.45, roof: 'flat', doors: [{ at: [-2.2, -0.1], w: 0.95 }], program: ['bedroom'] },
        { id: 'kitchen', poly: rect(4.6, 3.7, 2.2, -2.4), y: 0, levels: [{ h: 2.2 }], wall: 0.45, roof: 'flat', doors: [{ at: [2.0, -0.55], w: 0.95 }], program: ['kitchen'] }],
      note: 'variant 3: two banco rooms opening onto a walled yard' },

    { key: 'poor_compound', name: 'Mud-walled family compound', culture: 'sahelian', wealth: 0.24, types: ['single-family dwelling'], lot: [18, 16],
      rooms: [
        { id: 'north-hut', kind: 'bedroom', poly: SH.circle(2.0, 12, 0, -4.4), y: 0.05, h: 2.2,
          doors: [{ at: onRing(2.0, 12, 0, -4.4, 0), w: 0.85, swing: 'none' }] },
        { id: 'west-hut', kind: 'kitchen', poly: SH.circle(1.75, 10, -4.32, -1.58), y: 0.05, h: 2.1,
          doors: [{ at: onRing(1.75, 10, -4.32, -1.58, 1.22), w: 0.85, swing: 'none' }] }],
      note: 'variant 0: circular mud-walled compound with three round huts around the hearth court (two largest furnished as bedroom and kitchen)' },
    { key: 'poor_compound#1', name: 'Mud-walled family compound (variant 2: rectilinear mud rooms and cone)', culture: 'sahelian', wealth: 0.26, types: ['single-family dwelling'], lot: [18, 16],
      bodies: [
        { id: 'back-room', poly: rect(5.2, 3.2, 0.3, -4.5), y: 0, levels: [{ h: 2.5 }], wall: 0.4, roof: 'flat',
          doors: [{ at: [-0.5, -2.9], w: 0.95 }], program: ['bedroom'] },
        { id: 'west-room', poly: rect(2.9, 4.2, -4.7, 0.4), y: 0, levels: [{ h: 2.3 }], wall: 0.4, roof: 'flat',
          doors: [{ at: [-3.25, 0.9], w: 0.9 }], program: ['kitchen'] }],
      note: 'variant 1: two flat-roofed banco rooms and a storage cone inside the ring wall' },

    { key: 'prop_granary', name: 'Granary on stilts', types: ['farm', 'infrastructure'], lot: [3, 3],
      skip: 'a raised earthen grain jar on forked posts (2 m across), accessed through a hatch: a storage vessel, not a room' },
    { key: 'prop_hangar', name: 'Shade shelter (hangar)', types: ['prop'], lot: [5, 4],
      skip: 'six forked posts carrying loose thatch mats, open on all four sides' },
    { key: 'prop_animal_pen', name: 'Thorn-fenced animal pen', types: ['farm'], lot: [8, 8],
      skip: 'an open thorn-branch livestock ring with a fodder heap and trough' },
    { key: 'prop_well', name: 'Mud-kerbed well', types: ['infrastructure'], lot: [4, 4],
      skip: 'an open mud-kerbed draw-well under a crossbeam' },

    { key: 'poor_shack', name: 'Lean-to shack of salvage', culture: 'yuni-poor', wealth: 0.12, types: ['single-family dwelling'], lot: [5, 4],
      bodies: [{ id: 'shack', poly: rect(4.2, 2.8, 0, 0.05), y: 0.02, levels: [{ h: 2.4 }], wall: 0.14, roof: 'flat', windows: false,
        doors: [{ at: [1.05, 1.45], w: 0.85, swing: 'none' }], program: ['cottage'] }],
      note: 'variant 0: salvage metal roof and matting walls against a banco back wall (4.3 x 2.9 mass, door at x +1.05)' },
    { key: 'poor_shack#1', name: 'Lean-to shack of salvage (variant 2: rusted panels, door left)', culture: 'yuni-poor', wealth: 0.12, types: ['single-family dwelling'], lot: [5, 4],
      bodies: [{ id: 'shack', poly: rect(4.2, 2.8, 0, 0.05), y: 0.02, levels: [{ h: 2.4 }], wall: 0.14, roof: 'flat', windows: false,
        doors: [{ at: [-1.0, 1.45], w: 0.85, swing: 'none' }], program: ['cottage'] }],
      note: 'variant 1: riveted rust-panel lean-to with door at x -1.0' },

    /* ==================== RICH (58-rich.js) ==================== */
    { key: 'rich_family_compound', name: 'Prominent family compound', culture: 'yuni-court', wealth: 0.84, types: ['single-family dwelling'], lot: [30, 26],
      bodies: [
        { id: 'main-house', poly: rect(18.4, 7.8, -2.5, -7.6), y: 0.05, levels: [{ h: 3.1 }, { h: 3.0 }], wall: 0.5, roof: 'flat', stair: STEEP,
          doors: [{ at: [-2.5, -3.7], w: 1.3 }], program: [['hall', 'kitchen', 'store'], ['bedroom', 'bedroom', 'study']] },
        { id: 'west-wing', poly: rect(5.8, 9.8, -10.6, 2.2), y: 0.05, levels: [{ h: 3.3 }], wall: 0.45, roof: 'flat',
          doors: [{ at: [-7.7, -0.8], w: 1.1 }], program: ['living', 'bedroom'] }],
      note: 'variant 0: whitewashed plaster and blue mosaic compound — two-storey main house behind a five-bay court cloister plus the west wing' },
    { key: 'rich_family_compound#1', name: 'Prominent family compound (variant 2: polychrome adobe with twin wings)', culture: 'yuni-court', wealth: 0.84, types: ['single-family dwelling'], lot: [30, 26],
      bodies: [
        { id: 'main-house', poly: rect(15.6, 7.4, 0, -8.0), y: 0.05, levels: [{ h: 3.2 }, { h: 3.1 }], wall: 0.5, roof: 'flat', stair: STEEP,
          doors: [{ at: [0, -4.3], w: 1.3 }], program: [['hall', 'kitchen'], ['bedroom', 'bedroom', 'study']] },
        { id: 'west-wing', poly: rect(5.6, 10.4, -11.0, 1.2), y: 0.05, levels: [{ h: 3.2 }], wall: 0.45, roof: 'flat',
          doors: [{ at: [-8.2, 1.2], w: 1.1 }], program: ['living', 'store'] },
        { id: 'east-wing', poly: rect(5.6, 10.4, 11.0, 1.2), y: 0.05, levels: [{ h: 3.2 }], wall: 0.45, roof: 'flat',
          doors: [{ at: [8.2, 1.2], w: 1.1 }], program: ['bedroom', 'study'] }],
      note: 'variant 1: symmetrical adobe compound with horned east and west court wings' },
    { key: 'rich_family_compound#2', name: 'Prominent family compound (variant 3: Tiebele painted drums)', culture: 'sahelian', wealth: 0.8, types: ['single-family dwelling'], lot: [30, 26],
      rooms: [
        { id: 'great-drum', kind: 'living', poly: SH.circle(4.9, 16, 0, -6.4), y: 0.05, h: 3.1,
          doors: [{ at: onRing(4.9, 16, 0, -6.4, 0), w: 1.3 }],
          fixtures: [{ id: 'stair', kind: 'stair', x: 0, z: -9.8, ry: 0, w: 1.4, d: 1.4, h: 3.1, clearance: { front: 0.7 } }] },
        { id: 'great-drum-up', kind: 'bedroom', level: 1, poly: SH.circle(4.6, 16, 0, -6.4), y: 3.4, h: 2.9,
          fixtures: [{ id: 'stair-well', kind: 'stairwell', x: 0, z: -9.8, ry: 0, w: 1.4, d: 1.4, h: 2.9, clearance: { front: 0.7 } }] },
        { id: 'west-drum', kind: 'kitchen', poly: SH.circle(3.1, 12, -9.0, -2.2), y: 0.05, h: 3.5,
          doors: [{ at: onRing(3.1, 12, -9.0, -2.2, 0.9), w: 1.0 }] },
        { id: 'east-drum', kind: 'bedroom', poly: SH.circle(3.1, 12, 9.0, -2.2), y: 0.05, h: 3.5,
          doors: [{ at: onRing(3.1, 12, 9.0, -2.2, -0.9), w: 1.0 }] }],
      note: 'variant 2: Kassena / Tiebele painted ochre drum compound — two-storey central drum flanked by twin court drums' },
    { key: 'rich_family_compound#3', name: 'Prominent family compound (variant 4: three-storey blue-grey house)', culture: 'yuni-court', wealth: 0.86, types: ['single-family dwelling'], lot: [30, 26],
      bodies: [
        { id: 'main-house', poly: rect(15.0, 9.6, 3.0, -7.0), y: 0.05, levels: [{ h: 3.1 }, { h: 3.1 }, { h: 3.0 }], wall: 0.5, roof: 'flat', stair: STEEP,
          doors: [{ at: [3.0, -2.2], w: 1.3 }], program: [['hall', 'kitchen'], ['living', 'bedroom'], ['bedroom', 'study']] },
        { id: 'annex', poly: rect(9.0, 7.0, -9.5, -7.5), y: 0.05, levels: [{ h: 3.6 }], wall: 0.45, roof: 'flat',
          doors: [{ at: [-5.0, -7.5], w: 1.1 }], program: ['store', 'bedroom'] }],
      note: 'variant 3: three-storey buttressed mansion at x +3 with mosaic string-courses and west annex' },

    { key: 'rich_merchant_palace', name: "Merchant prince's town palace", culture: 'yuni-court', wealth: 0.85, types: ['single-family dwelling', 'market/shop'], lot: [20, 16],
      bodies: merchantPalace(0),
      note: 'variant 0: ground rear block behind giant arcade, piano nobile and attic above' },
    { key: 'rich_merchant_palace#1', name: "Merchant prince's town palace (variant 2)", culture: 'yuni-court', wealth: 0.85, types: ['single-family dwelling', 'market/shop'], lot: [20, 16],
      bodies: merchantPalace(-2.2), note: 'variant 1: four arcade bays, door at x -2.2' },
    { key: 'rich_merchant_palace#2', name: "Merchant prince's town palace (variant 3)", culture: 'yuni-court', wealth: 0.85, types: ['single-family dwelling', 'market/shop'], lot: [20, 16],
      bodies: merchantPalace(-0.75), note: 'variant 2: two arcade bays, door at x -0.75' },

    { key: 'rich_terrace_apartments', name: 'Painted terrace apartments', culture: 'sahelian', wealth: 0.72, types: ['multi-family dwelling'], units: 4, lot: [34, 22],
      bodies: [{ id: 'terraces', poly: rect(30.4, 19.1, 0, -0.85), y: 0.05, wall: 0.5, roof: 'flat', stair: STEEP,
        levels: [
          { h: 3.1 },
          { h: 3.1, poly: rect(26.6, 15.6, 0, -2.6) },
          { h: 3.1, poly: rect(22.8, 12.1, 0, -4.35) },
          { h: 3.1, poly: rect(19.0, 8.6, 0, -6.1) }],
        doors: [{ at: [0, 8.7], w: 1.4 }],
        program: [
          ['living', 'bedroom', 'kitchen', 'bedroom'],
          ['living', 'bedroom', 'bedroom'],
          ['living', 'bedroom'],
          ['cottage']] }],
      note: 'variant 0: four stepped red-earth apartment storeys behind parabolic arcaded terraces (units = 4)' },
    { key: 'rich_terrace_apartments#1', name: 'Painted terrace apartments (variant 2: asymmetric stepped block with stair drum)', culture: 'sahelian', wealth: 0.72, types: ['multi-family dwelling'], units: 4, lot: [34, 22],
      bodies: [{ id: 'terraces', poly: rect(26.0, 19.1, 2.4, -0.85), y: 0.05, wall: 0.5, roof: 'flat', stair: STEEP,
        levels: [
          { h: 3.1 },
          { h: 3.1, poly: rect(21.4, 15.6, 0.1, -2.6) },
          { h: 3.1, poly: rect(16.8, 12.1, -2.2, -4.35) },
          { h: 3.1, poly: rect(12.2, 8.6, -4.5, -6.1) }],
        doors: [{ at: [2.4, 8.7], w: 1.4 }],
        program: [
          ['living', 'bedroom', 'kitchen'],
          ['living', 'bedroom'],
          ['cottage', 'bedroom'],
          ['cottage']] }],
      note: 'variant 1: asymmetric stepped apartments stepping toward -x beside the 16 m painted stair drum' },

    { key: 'rich_emir_palace', name: "The Emir's Palace", culture: 'yuni-court', wealth: 0.95, types: ['single-family dwelling', 'civic'], lot: [70, 56],
      bodies: [
        { id: 'audience-hall', poly: rect(24.8, 16.4, 0, -3.0), y: 0.08, levels: [{ h: 7.8 }], wall: 0.6, roof: 'flat',
          doors: [{ at: [0, 5.2], w: 2.4 }], program: ['audience', 'hall'] },
        { id: 'west-court-range', poly: rect(6.2, 13.6, -21.6, 12.6), y: 0.05, levels: [{ h: 4.8 }], wall: 0.5, roof: 'flat',
          doors: [{ at: [-18.5, 10.5], w: 1.2 }], program: ['guard', 'study'] },
        { id: 'east-court-range', poly: rect(6.2, 13.6, 21.6, 12.6), y: 0.05, levels: [{ h: 4.8 }], wall: 0.5, roof: 'flat',
          doors: [{ at: [18.5, 10.5], w: 1.2 }], program: ['committee', 'store'] },
        { id: 'private-wing', poly: rect(46.0, 5.0, 9.5, -24.5), y: 4.3, levels: [{ h: 3.2 }, { h: 3.0 }], wall: 0.45, roof: 'flat', stair: STEEP,
          doors: [{ at: [11.5, -22.0], w: 1.3 }], program: [['living', 'kitchen', 'bedroom', 'bedroom'], ['bedroom', 'bedroom', 'study', 'store']] }],
      rooms: [
        { id: 'hammam-drum', kind: 'bath', poly: SH.circle(4.0, 14, 26.5, -5.5), y: 0.05, h: 4.6,
          doors: [{ at: onRing(4.0, 14, 26.5, -5.5, -1.0), w: 1.1 }] }],
      note: 'the Emir\'s Palace: mosaic-domed audience hall, east and west first-court ranges, two-storey private residence wing over the rear cloister, and the domed palace bath drum' },

    { key: 'rich_tower_house', name: "Oligarch's tower-house", culture: 'yuni-court', wealth: 0.88, types: ['single-family dwelling'], lot: [14, 14],
      rooms: oligarchTower(17.5),
      note: 'variant 0: five stacked circular storeys inside the 8-fluted whitewashed shaft (GY 17.5 m) joined by an internal spiral stair' },
    { key: 'rich_tower_house#1', name: "Oligarch's tower-house (variant 2: four-lobed painted adobe)", culture: 'sahelian', wealth: 0.86, types: ['single-family dwelling'], lot: [14, 14],
      rooms: oligarchTower(15.6),
      note: 'variant 1: four storeys inside the four-lobed adobe shaft (GY 15.6 m)' },
    { key: 'rich_tower_house#2', name: "Oligarch's tower-house (variant 3: six-fluted blue-grey tower)", culture: 'yuni-court', wealth: 0.9, types: ['single-family dwelling'], lot: [14, 14],
      rooms: oligarchTower(18.6),
      note: 'variant 2: five storeys inside the tall six-fluted blue-grey shaft (GY 18.6 m)' }
  ] });
})(KratorInteriors);
