/* ======================== Interior set: Beast Rider (Mav's Refuge, Girder) ========================
   The interiors of the Beast Rider building set: one item per ASSET key in
   kits/catalog/krator-master-buildings-beast-rider.js (br_bldg_*), plus `<key>#n` items where a
   variant's body or use differs from variant 0. Local frame = the builder's F: origin at the
   footprint centre on the ground, +z the front. Furniture culture: beast-rider.
   sets/README.md says how an item is written.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect;
  const R3 = function (v) { return Math.round(v * 1000) / 1000; };
  /* a regular n-gon whose EDGE MIDPOINTS sit at radius rin, at angles phase + i*TAU/n (math angle:
     x = cos a, z = sin a): the inner face of a ring of n straight wall segments centred on those angles */
  function ngon(rin, n, phase) {
    const out = [], rv = rin / Math.cos(Math.PI / n);
    for (let i = 0; i < n; i++) {
      const a = (phase || 0) + (i + 0.5) / n * Math.PI * 2;
      out.push([R3(rv * Math.cos(a)), R3(rv * Math.sin(a))]);
    }
    return out;
  }
  /* the midpoint of ngon(rin, n, phase)'s edge centred on segment i */
  function ngonMid(rin, n, phase, i) {
    const a = (phase || 0) + i / n * Math.PI * 2;
    return [R3(rin * Math.cos(a)), R3(rin * Math.sin(a))];
  }
  /* a polygon through n points on radius r at angles i*TAU/n (a post ring, read post to post) */
  function ring(r, n) {
    const out = [];
    for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2; out.push([R3(r * Math.cos(a)), R3(r * Math.sin(a))]); }
    return out;
  }

  /* the nature shrine: 9 posts on r 4.0 (radius 0.14), the rail left out between post 8 and post 0 */
  const shrineR = 3.82, shrineGapMid = (function () {
    const a0 = 8 / 9 * Math.PI * 2, a1 = Math.PI * 2, c = shrineR * Math.cos(Math.PI / 9), a = (a0 + a1) / 2;
    return [R3(c * Math.cos(a)), R3(c * Math.sin(a))];
  })();
  /* the council chamber: 16 wall segments on R 12.2 (0.55 thick), doorways at i % 4 === 0 */
  const ccIn = 11.9;
  /* the assembly hall: 12 wall segments on R 13.0 (0.5 thick), doorways at i % 3 === 0 */
  const ahIn = 12.72;
  /* the lower-level room front: the shell is 12 x 3 before the builder's F.shift(0, -dz[v]) */
  const rfShift = [0.38, 0.30, 0.52, 0.36];
  const rfBody = function (v, doors, program) {
    const cz = -rfShift[v];
    return { id: 'room', poly: rect(12, 3, 0, cz), y: 0.16, levels: [{ h: 4.24 }], wall: 0.2, roof: 'flat',
      doors: doors.map(function (d) { return Object.assign({}, d, { at: [d.at[0], R3(cz + 1.5 * d.side)] }); }), program: program };
  };

  IX.sets.add({ set: 'beast-rider', title: 'Beast Rider: Mav\'s Refuge and Girder', culture: 'beast-rider', items: [
    /* ---------- Mav's Refuge */
    { key: 'br_bldg_deck_lot', name: 'Platform building (deck lot)', culture: 'beast-rider', wealth: 0.45,
      types: ['dwelling-single'], lot: [17, 13],
      bodies: [{ id: 'house', poly: rect(14, 10), y: 0.22, levels: [{ h: 4.3 }], wall: 0.22, roof: 'hip', pitch: 0.55,
        doors: [{ at: [0, 5], w: 1.7 }], program: ['living', 'bedroom'] }],
      note: 'one storey of 14 x 10 m plank walls on the 0.22 m deck, front door 1.7 m at the centre; the steep hip roof is ' +
        'not planned as a loft. Variants share the body: v1 (fancy: gilt trim, porch, two-tier joglo roof), v3 (military: ' +
        'clerestory drum) and v4 (silkhouse: webbed windows) are homes like v0; v2 (tavern/inn) is item #2' },
    { key: 'br_bldg_deck_lot#2', name: 'Platform building (deck lot) (variant 3: tavern/inn)', like: 'br_bldg_deck_lot',
      bodies: [{ id: 'inn', poly: rect(14, 10), y: 0.22, levels: [{ h: 4.3 }], wall: 0.22, roof: 'hip', pitch: 0.55,
        doors: [{ at: [0, 5], w: 1.7 }], program: ['tavern', 'kitchen', 'bedroom'] }],
      note: 'variant 2: the same body with a jettied balcony rail (decorative, 2.9 m up on the front), a sign and a stone ' +
        'chimney on the back right: the taproom takes the door, the kitchen and the keeper\'s bedroom behind' },
    { key: 'br_bldg_nature_shrine', name: 'Nature shrine (open pavilion)', culture: 'beast-rider', wealth: 0.45,
      types: ['religious'], lot: [10, 10],
      rooms: [{ id: 'shrine', kind: 'shrine', poly: ring(shrineR, 9), y: 0.46, h: 2.8,
        doors: [{ at: shrineGapMid, w: 1.6, swing: 'none' }],
        fixtures: [{ id: 'offering', kind: 'altar', x: 0, z: 0, ry: 0, w: 1.3, d: 1.3, h: 1.0, reach: false }] }],
      note: 'nine posts on a 4 m ring with a low rail between them; the rail is left out between the 8th and the 1st post ' +
        '(the entry, on the +x / -z side, not the front). The centre stump altar or potted sapling is a fixture; the four ' +
        'offering bowls round the deck are decoration the plan does not keep clear of' },
    { key: 'br_bldg_council_chamber', name: 'Council Chamber', culture: 'beast-rider', wealth: 0.6,
      types: ['civic'], lot: [31, 31],
      rooms: [{ id: 'chamber', kind: 'hall', poly: ngon(ccIn, 16, 0), y: 0.4, h: 9.0,
        doors: [0, 4, 8, 12].map(function (i) { return { at: ngonMid(ccIn, 16, 0, i), w: 2.0 }; }),
        fixtures: (function () {
          const f = [];
          for (let i = 0; i < 11; i++) {
            const a = i / 11 * Math.PI * 2 + 0.15;
            f.push({ id: 'post' + i, kind: 'post', x: R3(8 * Math.cos(a)), z: R3(8 * Math.sin(a)), ry: 0, w: 0.4, d: 0.4, h: 9.0, reach: false });
          }
          return f;
        })() }],
      note: 'one round chamber inside the 16-segment wall (R 12.2, inner face ~11.9), four doorways (front, back, both ' +
        'flanks); the inner colonnade of 11 posts on r 8 are fixtures. The outer colonnade (r 14) is a veranda under the ' +
        'roof\'s lowest tier, outside the walls: not planned' },
    { key: 'br_bldg_rain_canopy', name: 'Rain canopy (market/plaza roof)', culture: 'beast-rider', wealth: 0.45,
      types: ['market', 'infrastructure'], lot: [70, 70],
      skip: 'an open roof: three rings of thatch panels on 8 perimeter posts (r 32) over a plaza, no walls and no floor; ' +
        'the market under it is the plaza\'s stalls, not a room' },
    { key: 'br_bldg_roost_gallery', name: 'Open roost/hangar gallery', culture: 'beast-rider', wealth: 0.45,
      types: ['industry', 'infrastructure'], lot: [26, 18],
      rooms: [{ id: 'roost', kind: 'stable', poly: rect(17.4, 13.4), y: 0, h: 6.2,
        doors: [{ at: [4.5, 6.7], w: 3.6, swing: 'none' }, { at: [-8.7, 0], w: 4.0, swing: 'none' }, { at: [8.7, 0], w: 4.0, swing: 'none' }],
        fixtures: [
          { id: 'ladder', kind: 'ladder', x: -1.55, z: 6.25, ry: 0, w: 1.1, d: 0.5, h: 6.6, reach: false },
          { id: 'nest-a', kind: 'nest', x: 8.4, z: -5.4, ry: 0, w: 2.0, d: 2.0, h: 1.2, reach: false },
          { id: 'nest-b', kind: 'nest', x: -8.2, z: 5.2, ry: 0, w: 1.7, d: 1.7, h: 1.0, reach: false },
          { id: 'butt', kind: 'barrel', x: 6.4, z: -5.8, ry: 0, w: 1.0, d: 1.0, h: 0.8, reach: false }] }],
      note: 'an open hangar: 2 x 5 posts on 18 x 14 m under a deep thatch roof, half-furled curtains on the front and mat ' +
        'blinds on the back, no walls. Planned as one stable floor (the beasts roost on the perch rails 6.5 m up, so the ' +
        'clear height is taken below them); open front (right of the ladder) and open ends. The ladder, the two nest ' +
        'bundles and the water butt are fixtures' },
    { key: 'br_bldg_gateway_tree_facade', name: 'Gateway-tree carved facade', culture: 'beast-rider', wealth: 0.45,
      types: ['infrastructure', 'civic'], lot: [13.8, 13.9],
      skip: 'a facade: the builder draws a SOLID trunk (an 11-sided frustum, r 6 -> 5.1, 12 m) with a carved portal block ' +
        'and a door leaf on its face; nothing is hollow. The variants name a room behind the portal (v0 storehouse, v1 ' +
        'vault, v2 shrine with a glowing interior, v3 dorm with shuttered windows): the kit would have to carve it (a room ' +
        'of r ~4.5 m at y 0.22 behind the 2.5 m portal) before an interior can be planned' },
    { key: 'br_bldg_room_front', name: 'Lower-level room front', culture: 'beast-rider', wealth: 0.45,
      types: ['shop', 'dwelling-single'], lot: [12.5, 4.3],
      bodies: [rfBody(0, [{ at: [0], side: 1, w: 1.4 }], [['shop', 'cottage']])],
      note: 'variant 0 (dwelling front): a 12 x 3 m room cut into the deck level (inner 11.6 x 2.6 m, 4.24 m clear), plank ' +
        'front with a 1.4 m door at the centre, cut across into a shop and a one-room home. The rear door (x 2.2) into the ' +
        'deeper level is left out: what lies behind is not modelled. Variants keep the shell and change the front: ' +
        'items #1 (workshop), #2 (market stall), #3 (silk/web room)' },
    { key: 'br_bldg_room_front#1', name: 'Lower-level room front (variant 2: workshop)', culture: 'beast-rider', wealth: 0.45,
      types: ['shop'], lot: [12.5, 3.9], residence: false,
      bodies: [rfBody(1, [{ at: [-1.7], side: 1, w: 2.8, swing: 'out' }], ['workshop'])],
      note: 'variant 1: wide double doors (3.0 m, x -1.7), a hoist beam and crates: a workshop, nobody lives in it' },
    { key: 'br_bldg_room_front#2', name: 'Lower-level room front (variant 3: market stall)', culture: 'beast-rider', wealth: 0.45,
      types: ['shop'], lot: [12.5, 4.6], residence: false,
      bodies: [rfBody(2, [{ at: [2.2], side: -1, w: 1.1 }], ['shop'])],
      note: 'variant 2: the whole front is a 1.4 m counter under an awning, so the way in is the rear door (x 2.2) from ' +
        'the deeper level; a stall, nobody lives in it' },
    { key: 'br_bldg_room_front#3', name: 'Lower-level room front (variant 4: silk/web room)', culture: 'beast-rider', wealth: 0.45,
      types: ['shop'], lot: [12.5, 4.3], residence: false,
      bodies: [rfBody(3, [{ at: [0], side: 1, w: 1.5 }], ['workshop'])],
      note: 'variant 3: a dark boarded front with webbed windows and a 1.5 m door: a silk workroom (the planner asks for a ' +
        'workstation or loom)' },

    /* ---------- Girder */
    { key: 'br_bldg_girder_tower', name: 'Girder tower shell (open cross-section)', culture: 'beast-rider', wealth: 0.3,
      types: ['infrastructure', 'dwelling-multi'], residence: false, lot: [26, 26],
      skip: 'an open cross-section: four girder columns and ten L-shaped concrete plates with a corner missing (5 m floor ' +
        'to floor), no walls; its households live in tower-slot shells placed on the plates (br_bldg_girder_dwelling, ' +
        'Girder SLOTS), which carry the interiors' },
    { key: 'br_bldg_girder_roost_deck', name: 'Girder roost deck (atop a tower)', culture: 'beast-rider', wealth: 0.45,
      types: ['infrastructure', 'industry'], lot: [30, 30],
      rooms: [{ id: 'keeper', kind: 'store', poly: rect(3.6, 3.6, 9.1, 9.1), y: 0.35, h: 2.0,
        doors: [{ at: [9.2, 10.9], w: 1.0 }] }],
      note: 'a deck frame (4 m wide) round an open void on a tower top: the 8 roost stalls on its edges are open lean-tos ' +
        '1.7 x 1.8 m (stall and pen in one, too small to plan) and are not rooms. The keeper\'s shelter (4.2 m box, 2.2 m ' +
        'high, front door) in the +x +z corner is planned as a feed and tack store; its back corner is trimmed clear of the ' +
        'mooring mast' },
    { key: 'br_bldg_girder_dwelling', name: 'Girder dwelling (tower-slot shell)', culture: 'beast-rider', wealth: 0.3,
      types: ['dwelling-multi'], lot: [10.7, 11.4],
      bodies: [{ id: 'home', poly: rect(9, 9), y: 0.18, levels: [{ h: 3.0 }], wall: 0.18, roof: 'flat',
        doors: [{ at: [0, 4.5], w: 1.4 }], program: ['living', 'bedroom'] }],
      note: 'variant 0 (home): one household in a 9 x 9 m plank box on its slot\'s floor plate, front door 1.4 m; the shed ' +
        'roof falls from 3.6 m at the back to 3.0 m at the front (planned at 3.0). A dwelling-multi tag for the tower, but ' +
        'one shell is one household (units 1). Variants: #1 (v1, store front), #2 (v2, workshop), #3 (v3, common ' +
        'pavilion), #4 (v4, shrine)' },
    { key: 'br_bldg_girder_dwelling#1', name: 'Girder dwelling (tower-slot shell) (variant 2: store front)', culture: 'beast-rider', wealth: 0.3,
      types: ['dwelling-multi'], lot: [10.7, 10.9],
      bodies: [{ id: 'home', poly: rect(9, 9), y: 0.18, levels: [{ h: 3.0 }], wall: 0.18, roof: 'flat',
        doors: [{ at: [0, 4.5], w: 2.0 }], program: [['shop', 'cottage']] }],
      note: 'variant 1: the same box with a 2.0 m door, a hanging sign and crates: a store front with the household behind' },
    { key: 'br_bldg_girder_dwelling#2', name: 'Girder dwelling (tower-slot shell) (variant 3: workshop)', culture: 'beast-rider', wealth: 0.3,
      types: ['industry'], lot: [11, 11.6], residence: false,
      rooms: [{ id: 'work', kind: 'workshop', poly: rect(8.64, 7.35, 0, -0.645), y: 0, h: 3.4,
        doors: [{ at: [3.85, 3.03], w: 0.8, swing: 'none' }] }],
      note: 'variant 2: three walls and an open front with a 1.8 m counter 1.3 m in from the front: the workshop is the ' +
        'room behind the counter. The builder\'s counter (8.0 m) leaves only 0.32 m at each end of the 8.64 m inner width; ' +
        'the plan takes a 0.8 m pass at its right end (the kit should shorten the counter by ~0.5 m). Nobody lives in it ' +
        '(residence off)' },
    { key: 'br_bldg_girder_dwelling#3', name: 'Girder dwelling (tower-slot shell) (variant 4: common pavilion)', culture: 'beast-rider', wealth: 0.3,
      types: ['civic'], lot: [10.6, 10.6], residence: false,
      rooms: [{ id: 'common', kind: 'hall', poly: rect(7.4, 7.4), y: 0.22, h: 3.5,
        doors: [{ at: [0, 3.7], w: 2.4, swing: 'none' }],
        fixtures: [
          { id: 'bench-l', kind: 'bench', x: -3.45, z: 0, ry: 0, w: 0.5, d: 7.4, h: 0.45, reach: false },
          { id: 'bench-r', kind: 'bench', x: 3.45, z: 0, ry: 0, w: 0.5, d: 7.4, h: 0.45, reach: false },
          { id: 'bench-b', kind: 'bench', x: 0, z: -3.45, ry: 0, w: 7.4, d: 0.5, h: 0.45, reach: false },
          { id: 'stool', kind: 'block', x: 0, z: 0, ry: 0, w: 1.0, d: 1.0, h: 0.35, reach: false }] }],
      note: 'variant 3: an open pavilion on an 8.6 m deck, four carved corner posts, rails and built-in benches round three ' +
        'sides (fixtures) under a cloth awning roof; open at the front. A common room, not a home' },
    { key: 'br_bldg_girder_dwelling#4', name: 'Girder dwelling (tower-slot shell) (variant 5: shrine)', culture: 'beast-rider', wealth: 0.3,
      types: ['religious'], lot: [9.8, 9.8], residence: false,
      rooms: [{ id: 'shrine', kind: 'shrine', poly: rect(7.0, 6.8, 0, 0.1), y: 0.58, h: 2.75,
        doors: [{ at: [0, 3.5], w: 2.2, swing: 'none' }],
        fixtures: [{ id: 'altar', kind: 'altar', x: 0, z: -3.2, ry: 0, w: 2.2, d: 0.8, h: 0.9, reach: false }] }],
      note: 'variant 4: a tajug on a stone plinth (floor 0.58 m): 1.5 m screen walls on the back and sides, open front ' +
        'between the corner posts; the built altar against the back screen is a fixture' },
    { key: 'br_bldg_girder_assembly_hall', name: 'Girder Assembly Hall', culture: 'beast-rider', wealth: 0.6,
      types: ['civic'], lot: [30, 30],
      rooms: [{ id: 'hall', kind: 'hall', poly: ngon(ahIn, 12, 0), y: 1.1, h: 7.6,
        doors: [0, 3, 6, 9].map(function (i) { return { at: ngonMid(ahIn, 12, 0, i), w: 2.0 }; }) }],
      note: 'one round hall inside the 12-segment wall (R 13, inner face ~12.7) on the two-step stone plinth (floor 1.1 m), ' +
        'four doorways (front, back, both flanks); the colonnade (r 14.5) is a veranda outside the walls, not planned' },
    { key: 'br_bldg_girder_house', name: 'Girder ground house', culture: 'beast-rider', wealth: 0.45,
      types: ['dwelling-single'], lot: [14, 12],
      rooms: [{ id: 'hut', kind: 'cottage', poly: SH.circle(3.4, 12), y: 0, h: 2.6,
        doors: [{ at: [0, R3(3.4 * Math.cos(Math.PI / 12))], w: 1.2 }] }],
      note: 'variant 0 (roundhut): the main woven-wall hut (r 3.6, 2.8 m wall) is one room; the two satellite huts (r 2.0 ' +
        'and 1.7, walls 1.5 and 1.3 m) are too low to stand in: stores, not planned; the low back opening is left out. ' +
        'Variants: #1 (joglo), #2 (longhouse)' },
    { key: 'br_bldg_girder_house#1', name: 'Girder ground house (variant 2: joglo)', culture: 'beast-rider', wealth: 0.45,
      types: ['dwelling-single'], lot: [14, 12],
      rooms: [{ id: 'pendopo', kind: 'cottage', poly: rect(8.4, 6.7), y: 0.66, h: 3.2,
        doors: [{ at: [3.75, 3.35], w: 0.9, swing: 'none' }],
        fixtures: [{ id: 'platform', kind: 'platform', x: 0, z: 2.6, ry: 0, w: 6.0, d: 1.6, h: 0.4, reach: false }] }],
      note: 'variant 1: an open pendopo on a stone plinth (floor 0.66 m), six posts on 9 x 7.2 m, screen walls on the back ' +
        'and left, a rail on the right and front; the sitting platform along the front is a fixture, so the way in is the ' +
        'gap between it and the right front post' },
    { key: 'br_bldg_girder_house#2', name: 'Girder ground house (variant 3: longhouse)', culture: 'beast-rider', wealth: 0.45,
      types: ['dwelling-single'], lot: [15.5, 13],
      bodies: [{ id: 'longhouse', poly: rect(13, 10.5), y: 0.4, levels: [{ h: 3.4 }], wall: 0.25, roof: 'hip', pitch: 0.5,
        doors: [{ at: [0, 5.25], w: 1.6 }, { at: [3.0, -5.25], w: 1.2 }], program: ['living', 'bedroom', 'store'] }],
      note: 'variant 2: a tarred-wall hall (13 x 10.5 m, 3.4 m walls) on a stone plinth, front door at the centre and a back ' +
        'door at x 3. The builder\'s five cross beams at 1.5 m lie inside its solid wall block (not visible): read as tie ' +
        'beams above head height and not kept clear' },
    { key: 'br_bldg_girder_palisade', name: 'Girder palisade + watch tower', culture: 'beast-rider', wealth: 0.45,
      types: ['infrastructure'], lot: [16, 4.5],
      skip: 'a wall: a stake palisade with a 1.5 m firing step behind it and a 1.8 m square open post tower whose only floors ' +
        'are ladder landings (4.4 m and 9 m) under a hat roof; nothing enclosed' },

    /* ---------- Mounts, Trades, Civic & Tribal Houses (kits/beast-riders/src/50-br-mounts.js .. 54-br-houses.js: 37 br_bldg_* defs) */
    { key: 'br_bldg_raptor_stable', name: 'Raptor stable (running mounts)', culture: 'beast-rider', wealth: 0.48,
      types: ['farm', 'industry'], residence: false, lot: [23, 24],
      bodies: [{ id: 'stable', poly: rect(18.6, 10.4, 0, -5.2), y: 0.2, levels: [{ h: 3.8 }], wall: 0.28, roof: 'hip', pitch: 0.5,
        doors: [{ at: [-4.2, 0], w: 2.4, swing: 'none' }, { at: [4.2, 0], w: 2.4, swing: 'none' }], program: ['stable', 'store'] }],
      note: 'heavy ironwood stall range and tack-room behind the fenced raptor exercise paddock' },
    { key: 'br_bldg_great_byre', name: 'Great byre (threehorn, hardshell, mammoth)', culture: 'beast-rider', wealth: 0.55,
      types: ['farm', 'industry'], residence: false, lot: [30, 24],
      bodies: [{ id: 'byre', poly: rect(24.8, 15.6, 0, -2.0), y: 0.2, levels: [{ h: 5.4 }], wall: 0.34, roof: 'hip', pitch: 0.55,
        doors: [{ at: [0, 5.8], w: 3.6, swing: 'none' }, { at: [-12.4, -2.0], w: 3.2, swing: 'none' }], program: ['stable', 'store'] }],
      note: 'vaulted megafauna timber byre for threehorn, hardshell and war-howdah mammoth mounts' },
    { key: 'br_bldg_rookery_tower', name: 'Rookery tower (flyers)', culture: 'beast-rider', wealth: 0.52,
      types: ['infrastructure', 'farm'], residence: false, lot: [13.5, 13.5],
      bodies: [{ id: 'tack-base', poly: rect(9.6, 9.6), y: 0.35, levels: [{ h: 3.6 }], wall: 0.32, roof: 'flat',
        doors: [{ at: [0, 4.8], w: 1.6 }], program: ['store', 'workshop'] }],
      note: 'ground flyer-tack and harness room beneath the open 26.5 m sky-perch rookery frame' },
    { key: 'br_bldg_bakehouse', name: 'Bake house (bakers)', culture: 'beast-rider', wealth: 0.45,
      types: ['shop', 'industry'], residence: false, lot: [18.5, 13],
      bodies: [{ id: 'bakehouse', poly: rect(14.4, 9.4, -1.2, 0), y: 0.25, levels: [{ h: 3.4 }], wall: 0.28, roof: 'gable', pitch: 0.5,
        doors: [{ at: [-1.2, 4.7], w: 1.8, swing: 'none' }], program: ['kitchen', 'shop'] }],
      note: 'plank bakehouse and flour store beside the stone dome ovens' },
    { key: 'br_bldg_butcher', name: "Butcher's and smokehouse (butchers)", culture: 'beast-rider', wealth: 0.45,
      types: ['shop', 'industry'], residence: false, lot: [21.5, 15.5],
      bodies: [{ id: 'butcher', poly: rect(15.2, 9.6, -2.0, -1.6), y: 0.25, levels: [{ h: 3.4 }], wall: 0.28, roof: 'gable', pitch: 0.5,
        doors: [{ at: [-2.0, 3.2], w: 2.0, swing: 'none' }], program: ['shop', 'kitchen'] }],
      note: 'carving counter and hardwood smokehouse beside the carcass hoist yard' },
    { key: 'br_bldg_mead_hall', name: 'Mead hall and brewhouse (brewers, innkeepers)', culture: 'beast-rider', wealth: 0.58,
      types: ['tavern', 'industry'], residence: false, lot: [21, 17],
      bodies: [{ id: 'mead-hall', poly: rect(17.6, 13.2), y: 0.35, levels: [{ h: 4.2 }], wall: 0.3, roof: 'hip', pitch: 0.55,
        doors: [{ at: [0, 6.6], w: 2.0 }, { at: [5.2, -6.6], w: 1.4 }], program: ['tavern', 'workshop', 'kitchen'] }],
      note: 'combtree-honey mead taproom and fermenting brewhouse lit by glow-fungus cressets (0 electric)' },
    { key: 'br_bldg_tannery', name: 'Tannery (tanners)', culture: 'beast-rider', wealth: 0.38,
      types: ['industry'], residence: false, lot: [26.5, 12.5],
      bodies: [{ id: 'tan-shed', poly: rect(15.6, 8.8, -3.8, 0), y: 0.2, levels: [{ h: 3.3 }], wall: 0.26, roof: 'gable', pitch: 0.45,
        doors: [{ at: [-3.8, 4.4], w: 2.2, swing: 'none' }], program: ['workshop', 'store'] }],
      note: 'scale-and-carapace curing shed beside the bark-liquor soaking pits' },
    { key: 'br_bldg_weaver', name: 'Weaving house and dye works (weavers and dyers)', culture: 'beast-rider', wealth: 0.52,
      types: ['shop', 'industry'], residence: false, lot: [19.5, 12.5],
      bodies: [{ id: 'loom-house', poly: rect(15.8, 9.6), y: 0.3, levels: [{ h: 3.6 }], wall: 0.26, roof: 'hip', pitch: 0.5,
        doors: [{ at: [-2.6, 4.8], w: 1.6 }, { at: [3.4, 4.8], w: 1.6, swing: 'none' }], program: ['workshop', 'shop'] }],
      note: 'spider-silk reeling basin and vertical jungle-loom hall' },
    { key: 'br_bldg_smithy', name: 'Smithy (smiths)', culture: 'beast-rider', wealth: 0.48,
      types: ['industry', 'shop'], residence: false, lot: [26, 12],
      bodies: [{ id: 'smithy', poly: rect(16.4, 9.2, -3.2, 0), y: 0.2, levels: [{ h: 3.6 }], wall: 0.3, roof: 'gable', pitch: 0.45,
        doors: [{ at: [-3.2, 4.6], w: 2.4, swing: 'none' }], program: ['smithy', 'shop'] }],
      note: 'Girder scrap-steel anvil and beast-bellows forge house' },
    { key: 'br_bldg_potter', name: "Potter's workshop and kiln shed (craftsmen)", culture: 'beast-rider', wealth: 0.44,
      types: ['industry', 'shop'], residence: false, lot: [19, 11],
      bodies: [{ id: 'pottery', poly: rect(13.6, 8.4, -2.0, 0), y: 0.22, levels: [{ h: 3.3 }], wall: 0.26, roof: 'gable', pitch: 0.45,
        doors: [{ at: [-2.0, 4.2], w: 1.8, swing: 'none' }], program: ['workshop', 'shop'] }],
      note: 'kick-wheel throwing shed and glaze shelves beside the wood-fired kiln' },
    { key: 'br_bldg_ropewalk', name: 'Rope walk (craftsmen)', culture: 'beast-rider', wealth: 0.42,
      types: ['industry'], residence: false, lot: [34.5, 9],
      bodies: [{ id: 'hackle-house', poly: rect(12.4, 6.8, -9.6, 0), y: 0.22, levels: [{ h: 3.2 }], wall: 0.26, roof: 'gable', pitch: 0.45,
        doors: [{ at: [-3.4, 0], w: 1.8, swing: 'none' }], program: ['workshop', 'store'] }],
      note: 'enclosed liana and spider-hawser hackling house at the head of the open twisting walk' },
    { key: 'br_bldg_healer', name: 'House of healing (healers)', culture: 'beast-rider', wealth: 0.56,
      types: ['civic'], residence: false, lot: [19.5, 13.5],
      bodies: [{ id: 'infirmary', poly: rect(15.2, 10.2, -1.2, 0), y: 0.35, levels: [{ h: 3.6 }], wall: 0.28, roof: 'hip', pitch: 0.5,
        doors: [{ at: [-1.2, 5.1], w: 1.6 }], program: ['qb_hospital', 'workshop'] }],
      note: 'herbalist and rider-chirurgeon lodge with hammock berths and rockbottle-antidote benches' },
    { key: 'br_bldg_shophouse', name: 'Shophouse (shopkeepers)', culture: 'beast-rider', wealth: 0.52,
      types: ['shop', 'dwelling-single'], lot: [16.5, 10],
      bodies: [{ id: 'shophouse', poly: rect(14.0, 8.4), y: 0.3, levels: [{ h: 3.5 }, { h: 3.1 }], wall: 0.28, roof: 'hip', pitch: 0.52,
        stair: { w: 0.88, riser: 0.2, tread: 0.22 },
        doors: [{ at: [-2.4, 4.2], w: 2.0, swing: 'none' }, { at: [3.6, 4.2], w: 1.1 }],
        program: [['shop', 'kitchen'], ['living', 'bedroom']] }],
      note: 'two-storey timber shophouse with open trade counter below and family loft above' },
    { key: 'br_bldg_market_hall', name: 'Market hall (market traders)', culture: 'beast-rider', wealth: 0.55,
      types: ['market'], residence: false, lot: [22.5, 17.5],
      bodies: [{ id: 'market', poly: rect(19.2, 14.4), y: 0.3, levels: [{ h: 4.4 }], wall: 0.26, roof: 'hip', pitch: 0.55,
        doors: [{ at: [0, 7.2], w: 2.8, swing: 'none' }, { at: [0, -7.2], w: 2.8, swing: 'none' }], program: ['shop', 'shop', 'store'] }],
      note: 'covered joglo-roofed tribal barter hall' },
    { key: 'br_bldg_storehouse', name: 'Storehouse (porters and warehousemen)', culture: 'beast-rider', wealth: 0.48,
      types: ['industry', 'infrastructure'], residence: false, lot: [18.5, 13],
      bodies: [{ id: 'storehouse', poly: rect(15.6, 10.2), y: 0.65, levels: [{ h: 3.6 }], wall: 0.3, roof: 'hip', pitch: 0.5, windows: false,
        doors: [{ at: [0, 5.1], w: 2.2 }], program: ['magazine', 'store'] }],
      note: 'pile-raised timber cargo warehouse of resin vats, honey firkins and silk reels' },
    { key: 'br_bldg_granary', name: 'Granary (granary keepers)', culture: 'beast-rider', wealth: 0.45,
      types: ['farm', 'infrastructure'], residence: false, lot: [16, 8.5],
      bodies: [{ id: 'barn', poly: rect(12.8, 6.6), y: 0.9, levels: [{ h: 3.1 }], wall: 0.28, roof: 'gable', pitch: 0.6, windows: false,
        doors: [{ at: [0, 3.3], w: 1.3 }], program: ['store'] }],
      note: 'high-stilted rice and grain barn set on rat-baffle mushroom stones' },
    { key: 'br_bldg_mill', name: 'Mill (millers)', culture: 'beast-rider', wealth: 0.45,
      types: ['industry', 'farm'], residence: false, lot: [16, 16],
      rooms: [{ id: 'mill', kind: 'workshop', poly: SH.circle(5.8, 12), y: 0.2, h: 3.8,
        doors: [{ at: [0, R3(5.8 * Math.cos(Math.PI / 12))], w: 2.2, swing: 'none' }] }],
      note: 'round thatch-roofed beast-turned grist and honey-press mill' },
    { key: 'br_bldg_hauling_yard', name: 'Hauling yard (industrial workers)', culture: 'beast-rider', wealth: 0.42,
      types: ['industry', 'infrastructure'], residence: false, lot: [25.5, 22.5],
      bodies: [{ id: 'gear-shed', poly: rect(14.8, 7.6, 0, -6.2), y: 0.2, levels: [{ h: 3.5 }], wall: 0.28, roof: 'gable', pitch: 0.45,
        doors: [{ at: [0, -2.4], w: 2.4, swing: 'none' }], program: ['workshop', 'store'] }],
      note: 'capstan tackle and yoke shed at the rear of the mammoth/longcrawler timber yard' },
    { key: 'br_bldg_beast_stage', name: 'Carrier-beast stage (station hands)', culture: 'beast-rider', wealth: 0.48,
      types: ['infrastructure'], residence: false, lot: [22, 18],
      bodies: [{ id: 'stage-byre', poly: rect(16.8, 8.8, 0, -3.6), y: 0.25, levels: [{ h: 3.8 }], wall: 0.28, roof: 'hip', pitch: 0.5,
        doors: [{ at: [-3.2, 0.8], w: 2.4, swing: 'none' }, { at: [3.8, 0.8], w: 1.5 }], program: ['stable', 'store'] }],
      note: 'high mounting platform and relay byre for longcrawler and tricorn pack trains' },
    { key: 'br_bldg_beetle_pen', name: 'Beetle house and run (beetle herders)', culture: 'beast-rider', wealth: 0.4,
      types: ['farm'], residence: false, lot: [21.5, 23.5],
      bodies: [{ id: 'beetle-shed', poly: rect(14.6, 8.4, 0, -5.8), y: 0.2, levels: [{ h: 3.2 }], wall: 0.28, roof: 'gable', pitch: 0.45,
        doors: [{ at: [0, -1.6], w: 2.0, swing: 'none' }], program: ['stable', 'store'] }],
      note: 'rotting-log grub shed and staghorn-beetle shelter behind the fenced run' },
    { key: 'br_bldg_fungus_house', name: 'Fungus house (mushroom growers)', culture: 'beast-rider', wealth: 0.42,
      types: ['farm', 'industry'], residence: false, lot: [13, 12.5],
      bodies: [{ id: 'fungus-house', poly: rect(10.8, 10.2), y: 0.15, levels: [{ h: 3.1 }], wall: 0.34, roof: 'hip', pitch: 0.5, windows: false,
        doors: [{ at: [0, 5.1], w: 1.3 }], program: ['workshop', 'store'] }],
      note: 'shuttered dark-timber spore house cultivating edible caps and bioluminescent deep-root cresset fungi' },
    { key: 'br_bldg_mine_head', name: 'Mine head (miners)', culture: 'beast-rider',
      types: ['industry'], residence: false, lot: [18.5, 17.5],
      skip: 'open rock-face mine adit collar and beast-whim hoist frame: no enclosed building shell' },
    { key: 'br_bldg_quarry', name: "Quarry and masons' yard (quarrymen and masons)", culture: 'beast-rider',
      types: ['industry'], residence: false, lot: [20.5, 18.5],
      skip: 'stepped open stone quarry cut and outdoor dressing yard: no enclosed room' },
    { key: 'br_bldg_canoe_shed', name: 'Canoe shed (shipwrights, coast guard)', culture: 'beast-rider', wealth: 0.46,
      types: ['industry', 'infrastructure'], residence: false, lot: [24.5, 12],
      bodies: [{ id: 'boathouse', poly: rect(20.4, 9.4), y: 0.2, levels: [{ h: 4.0 }], wall: 0.26, roof: 'gable', pitch: 0.55,
        doors: [{ at: [10.2, 0], w: 3.2, swing: 'none' }, { at: [0, 4.7], w: 1.6, swing: 'none' }], program: ['workshop', 'store'] }],
      note: 'long prism-resin caulking and war-canoe slip shed' },
    { key: 'br_bldg_river_landing', name: 'River landing (dockers, bargemen, fishers, ferrymen)', culture: 'beast-rider', wealth: 0.44,
      types: ['infrastructure'], residence: false, lot: [23.5, 28],
      bodies: [{ id: 'wharf-shed', poly: rect(14.8, 7.6, 0, -7.8), y: 0.45, levels: [{ h: 3.3 }], wall: 0.26, roof: 'gable', pitch: 0.45,
        doors: [{ at: [0, -4.0], w: 2.2, swing: 'none' }], program: ['shop', 'store'] }],
      note: 'fish-smoking hurdle and freight tally shed at the shoreward end of the timber wharf' },
    { key: 'br_bldg_riders_inn', name: "Riders' inn (innkeepers and grooms)", culture: 'beast-rider', wealth: 0.58,
      types: ['inn', 'tavern'], residence: false, lot: [20.5, 21.5],
      bodies: [
        { id: 'inn-range', poly: rect(17.8, 8.2, 0, -5.2), y: 0.35, levels: [{ h: 3.6 }, { h: 3.1 }], wall: 0.3, roof: 'hip', pitch: 0.52,
          stair: { w: 0.88, riser: 0.2, tread: 0.22 },
          doors: [{ at: [-3.2, -1.1], w: 1.6 }, { at: [3.6, -1.1], w: 1.3 }], program: [['tavern', 'kitchen'], ['dormitory', 'dormitory']] },
        { id: 'mount-wing', poly: rect(6.2, 9.6, -5.8, 4.4), y: 0.2, levels: [{ h: 3.4 }], wall: 0.28, roof: 'gable', pitch: 0.45,
          doors: [{ at: [-2.7, 4.4], w: 2.2, swing: 'none' }], program: ['stable'] }],
      note: 'two-storey riders hostelry and saddle yard for travelling beast-riders' },
    { key: 'br_bldg_barracks', name: 'Barracks of a Wing (soldiers)', culture: 'beast-rider', wealth: 0.54,
      types: ['civic', 'dwelling-multi'], units: 2, lot: [26, 21],
      bodies: [{ id: 'wing-hall', poly: rect(22.0, 10.6, 0, -3.8), y: 0.35, levels: [{ h: 3.6 }, { h: 3.1 }], wall: 0.32, roof: 'hip', pitch: 0.5,
        stair: { w: 0.88, riser: 0.2, tread: 0.22 },
        doors: [{ at: [-4.8, 1.5], w: 1.6 }, { at: [4.8, 1.5], w: 1.6 }],
        program: [['barracks', 'kitchen', 'living'], ['dormitory', 'armoury', 'bedroom']] }],
      note: 'two-storey Wing garrison hall with hammock bunks, sky-lance armoury and mess kitchen behind the drill yard (units = 2)' },
    { key: 'br_bldg_school', name: 'Lore house and riding school (teachers)', culture: 'beast-rider', wealth: 0.58,
      types: ['civic'], residence: false, lot: [21.5, 21.5],
      bodies: [{ id: 'lore-house', poly: rect(17.2, 9.6, 0, -4.4), y: 0.4, levels: [{ h: 3.8 }], wall: 0.3, roof: 'hip', pitch: 0.52,
        doors: [{ at: [0, 0.4], w: 1.8 }], program: ['school', 'library'] }],
      note: 'carved ironwood lore-hall of beast-lineage tallies behind the lunging ring' },
    { key: 'br_bldg_temple', name: 'Temple of the five shrines (priests, shrine keepers)', culture: 'beast-rider', wealth: 0.78,
      types: ['religious', 'funerary'], residence: false, lot: [19, 20],
      bodies: [{ id: 'five-shrines', poly: rect(15.6, 15.8), y: 0.65, levels: [{ h: 4.8 }], wall: 0.36, roof: 'hip', pitch: 0.6,
        doors: [{ at: [0, 7.9], w: 2.2 }, { at: [0, -7.9], w: 1.6 }], program: ['shrine', 'hall', 'shrine'] }],
      note: 'tiered-roof sanctuary enshrining ancestral beast-skull reliquaries and living deep-root offerings' },
    { key: 'br_bldg_toll_house', name: 'Toll house (customs officers)', culture: 'beast-rider', wealth: 0.52,
      types: ['civic'], residence: false, lot: [19, 12.5],
      bodies: [{ id: 'toll-house', poly: rect(12.6, 8.8, -2.4, 0), y: 0.3, levels: [{ h: 3.4 }], wall: 0.3, roof: 'hip', pitch: 0.5,
        doors: [{ at: [-2.4, 4.4], w: 1.5 }], program: ['guard', 'study'] }],
      note: 'customs tally house and guard post beside the counterweighted road boom' },
    { key: 'br_bldg_watch_tower', name: 'Watch tower (town guard)', culture: 'beast-rider',
      types: ['infrastructure'], residence: false, lot: [18, 10.5],
      skip: 'open-braced timber lookout tower on four corner legs over ladder platforms: no enclosed ground room' },
    { key: 'br_bldg_beacon_tower', name: 'Beacon (lighthouse keepers)', culture: 'beast-rider',
      types: ['infrastructure'], residence: false, lot: [15, 12],
      skip: 'open stone-and-ironwood fire-basket beacon frame: outdoor signal structure' },
    { key: 'br_bldg_great_house', name: 'Clan great-house', culture: 'beast-rider', wealth: 0.76,
      types: ['dwelling-multi'], units: 2, lot: [26, 12.5],
      bodies: [{ id: 'great-house', poly: rect(23.2, 10.4), y: 0.85, levels: [{ h: 4.2 }], wall: 0.32, roof: 'hip', pitch: 0.58,
        doors: [{ at: [-5.2, 5.2], w: 1.6 }, { at: [5.2, 5.2], w: 1.6 }],
        program: ['living', 'bedroom', 'living', 'bedroom'] }],
      note: 'four-bay pile-raised hyper-mahogany clan great-house under a sweeping saddle-back/joglo roof (units = 2)' },
    { key: 'br_bldg_chief_compound', name: "Chief's compound", culture: 'beast-rider', wealth: 0.86,
      types: ['dwelling-multi', 'civic'], units: 2, lot: [29.5, 30.5],
      bodies: [
        { id: 'chief-hall', poly: rect(24.0, 10.6, 0, -7.8), y: 0.75, levels: [{ h: 4.5 }, { h: 3.3 }], wall: 0.36, roof: 'hip', pitch: 0.58,
          stair: { w: 0.88, riser: 0.2, tread: 0.22 },
          doors: [{ at: [0, -2.5], w: 2.2 }, { at: [-6.4, -2.5], w: 1.4 }],
          program: [['audience', 'living', 'kitchen'], ['bedroom', 'bedroom', 'shrine']] },
        { id: 'retainer-wing', poly: rect(7.2, 13.6, -8.8, 5.0), y: 0.45, levels: [{ h: 3.5 }], wall: 0.3, roof: 'hip', pitch: 0.5,
          doors: [{ at: [-5.2, 5.0], w: 1.5 }], program: ['cottage', 'stable'] }],
      note: 'tribal paramount compound: Quetzal council-throne hall and chief residence at the back, retainer household and war-mount stalls on the flank (units = 2)' },
    { key: 'br_bldg_longhouse_block', name: 'Longhouse block against rock', culture: 'beast-rider', wealth: 0.48,
      types: ['dwelling-multi'], units: 2, lot: [24, 9.3],
      bodies: [{ id: 'rock-block', poly: rect(22.0, 7.8), y: 0.35, levels: [{ h: 3.3 }, { h: 3.0 }], wall: 0.32, roof: 'flat',
        stair: { w: 0.88, riser: 0.2, tread: 0.22 },
        doors: [{ at: [-5.4, 3.9], w: 1.4 }, { at: [5.4, 3.9], w: 1.4 }],
        program: [['living', 'kitchen', 'living'], ['bedroom', 'bedroom', 'store']] }],
      note: 'multi-storey timber-and-masonry apartment gallery stepped against a cliff face (units = 2)' },
    { key: 'br_bldg_terrace_row', name: 'Terrace row', culture: 'beast-rider', wealth: 0.46,
      types: ['dwelling-multi'], units: 2, lot: [21.5, 11.5],
      bodies: [
        { id: 'west-pair', poly: rect(9.6, 9.4, -5.0, 0), y: 0.35, levels: [{ h: 3.3 }], wall: 0.28, roof: 'hip', pitch: 0.5,
          doors: [{ at: [-5.0, 4.7], w: 1.4 }], program: ['living', 'bedroom'] },
        { id: 'east-pair', poly: rect(9.6, 9.4, 5.0, 0), y: 0.35, levels: [{ h: 3.3 }], wall: 0.28, roof: 'hip', pitch: 0.5,
          doors: [{ at: [5.0, 4.7], w: 1.4 }], program: ['living', 'bedroom'] }],
      note: 'linked row of timber terrace dwellings under a continuous hip roof (units = 2)' },
    { key: 'br_bldg_farmhouse', name: 'Farmhouse', culture: 'beast-rider', wealth: 0.45,
      types: ['farm', 'dwelling-single'], lot: [29, 27],
      bodies: [
        { id: 'farmhouse', poly: rect(13.6, 9.6, -4.8, -5.6), y: 0.45, levels: [{ h: 3.4 }], wall: 0.28, roof: 'hip', pitch: 0.52,
          doors: [{ at: [-4.8, -0.8], w: 1.4 }], program: ['living', 'bedroom'] },
        { id: 'beast-shed', poly: rect(9.2, 8.2, 7.2, -5.6), y: 0.2, levels: [{ h: 3.3 }], wall: 0.26, roof: 'gable', pitch: 0.48,
          doors: [{ at: [7.2, -1.5], w: 2.0, swing: 'none' }], program: ['stable', 'store'] }],
      note: 'rural Beast Rider steading with raised family house, grain crib and draught-beast shed around a fenced yard' }
  ] });
})(KratorInteriors);
