/* kits/interiors/tests/test-set-openings.js: two door bugs of the as-built sessions, caught in node in a second or two instead
   of a furnished page and a GPU verify (HANDOFF-SKILLS-AND-EFFICIENCY-2026-12-12.md E3; the krator-props-and-furniture skill,
   references/pitfalls-and-wiring.md section 6). Every item of every set in sets/*.js is instantiated (planned bodies and
   explicit rooms alike), and each room's door records and fixtures are read:
   1. A WIDE OPENING THAT SWINGS IN: a door record defaults to swing 'in' (src/20-rooms.js), and its clearance is the leaf's
      quarter disc of radius w (src/40-grid.js IX.doorZones), so a 13.6 m arch between a hall's well and its aisles covered the
      room and its seats went 'no-fit'. A door w >= 3 m swinging in is flagged: an arch, an open front, a roll-up or a sliding
      door is swing 'none' (no leaf; a 0.7 m approach band), a pair of leaves opening out is 'out'.
   2. A STAIRWELL THAT SEALS A DOOR: a kind 'stairwell' fixture as wide as the room along a wall that carries a door, standing
      less than 0.9 m off that wall, leaves the door no walkable cell ("door has no walkable cell inside it"; reach "cut off
      from door 0"; e900af828 on talia, marr, pylon). The well must stop 0.9 m short of a door's wall (the landing).
   Each has a negative (a synthetic item it must catch, and its fix it must pass). Wide doors in the tree when the lint landed
   that are real leaves (a warehouse's plate doors, a temple's portal), not plainly an arch, are counted in WIDE_BASELINE
   below for their kit's author: a new one fails; a count that drops is printed so the baseline can shrink.
   The core and the sets are kits/interiors/kit_bundle.py's bundle (read from src/ and sets/: no build needed).
     node kits/interiors/tests/test-set-openings.js            exit 0 = pass
     node kits/interiors/tests/test-set-openings.js --list     also print every wide in-swing door found */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const HERE = path.join(__dirname, '..'), LIST = process.argv.includes('--list');

let js = null;
for (const py of ['python3', 'python']) {
  try {
    js = cp.execFileSync(py, ['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(None).encode("utf-8"))', HERE],
      { encoding: 'utf8', maxBuffer: 256 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) { /* the next name */ }
}
if (!js) { console.log('FAIL no python to seal the interiors bundle (kits/interiors/kit_bundle.py)'); process.exit(1); }
(0, eval)(js + ';global.KratorInteriors=KratorInteriors;');
const IX = global.KratorInteriors, G = IX.geom, S = IX.sets;

const WIDE = 3.0, LANDING = 0.9;
/* 1. the wide doors of an instantiated item that swing in (the default) */
function wideIn(inst) {
  const out = [];
  for (const R of inst.rooms) for (const d of R.doors) if (d.w >= WIDE - 1e-9 && d.swing === 'in') out.push(R.id + ' door ' + d.i + ' w ' + d.w + ' to ' + d.to);
  return out;
}
/* 2. the stairwells of an instantiated item that span their room along a door's wall and stand under 0.9 m off it */
function sealing(inst) {
  const out = [];
  for (const R of inst.rooms) for (const f of R.fixtures) {
    if (f.kind !== 'stairwell') continue;
    const C = G.corners(G.rect(f.x, f.z, f.ry, f.w, f.d));
    for (const d of R.doors) {
      const W = R.walls[d.wall], t = W.t, n = W.n, along = p => p[0] * t[0] + p[1] * t[1];
      const rs = R.poly.map(along), fs = C.map(along);
      const span = Math.max(...rs) - Math.min(...rs), fw = Math.max(...fs) - Math.min(...fs);
      const gap = Math.min(...C.map(p => (p[0] - d.at[0]) * n[0] + (p[1] - d.at[1]) * n[1]));   /* n: the wall's inward normal */
      if (fw >= span - 0.1 && gap < LANDING - 1e-3)
        out.push(R.id + ' ' + f.id + ' spans ' + fw.toFixed(2) + ' of ' + span.toFixed(2) + ' m along door ' + d.i + "'s wall, " + gap.toFixed(2) + ' m off it');
    }
  }
  return out;
}

/* The wide doors swinging in when the lint landed (2026-12-12), set/item -> how many door records (a room-to-room door counts
   on the room it swings into). Each is a door the kit draws with leaves, or one whose kind the notes do not settle, so the kit's
   author decides: swing 'none' (an arch, a roll-up, a slide), 'out' (a pair opening outward), or a narrower leaf. The ones that
   were plainly open (the smithy's posts, the container shops and stalls, the naust's slip, the hull yard's furnace mouth, the
   post-apoc hangar's roll-ups, the abyss shed's slid door, the Xanadu citadel's open arches, the marr and talia governors'
   palace galleries' open edges) were given swing 'none' with this test. */
const WIDE_BASELINE = {
  'abyss/abyss_palace': 1,                  // the great hall's street door, 3.2 m
  'eternian/et_customs_house': 1,           // the weighing hall's gate, 3.0
  'eternian/et_relic_hall': 1,              // the hall's door, 4.0
  'highlands/hl_rep_warehouse_b': 2,        // the plate doors, 3.0 (and its _reclaimed)
  'highlands/hl_rep_warehouse_b_reclaimed': 2,
  'highlands/hl_rep_guild_smith': 1,        // the buttressed hall, 3.2
  'highlands/hl_rep_guild_scav': 1,         // the hull depot's end doors, 3.0
  'highlands/hl_rep_hall_republic': 3,      // the vestibule's great doors (8.2, the builder draws the pair) and the 3.0 lobby and chamber doors
  'highlands/hl_rep_forgehouse': 5,         // the forge hall's four 4.0 doors and the finishing hall's 4.8
  'highlands/hl_rep_generator': 1,          // the engine hall, 3.2
  'highlands/hl_rep_farmhouse': 1,          // the barn doors, 3.6 (and its _reclaimed)
  'highlands/hl_rep_farmhouse_reclaimed': 1,
  'highlands/hl_rep_hull_vault': 1,         // the doors on the +x end, 4.0
  'highlands/hl_rep_press_works': 1,        // the sawtooth shed, 4.0
  'iziz-ancient/iziz_arena_ix': 4,          // the four gates, 3.0 (written swing 'in')
  'iziz/vern_warehouse': 1,                 // the gable door, 3.6
  'jimjam/jj_temple_sun': 1,                // 3.0
  'jimjam/jj_palace': 1,                    // 3.2
  'locus/locus_warehouse': 4,               // the four parabolic doors, 3.2
  'marr/mar_navigators_guild': 1,           // 3.4
  'marr/mar_sea_temple': 1,                 // the portal, 3.6
  'marr/mar_aduana': 1,                     // 3.2
  'qiblai/qb_hall_decree': 1,               // 3.2
  'sw-arcology/swa-drum-warehouse': 2,      // the two dock doors, 3.4
  'talia/tal_temple': 1,                    // the portal, 4.4 (a fill on the frontispiece)
  'xanadu-citadel/xa_cit_palace': 7,        // the gate's street doors (4.4, the builder's pair) and the 3-4.2 m doors off the audience hall, ramps and bath
  'xanadu-citadel/xa_cit_temple': 2,        // the porch, 3.2 and 3.4
  'xanadu-lake/xa_serai': 2,                // the gate hall's street gate and court opening, 3.2
  'yuni-town/civic_archive': 1              // the portal, 3.0
};

/* ---------------------------------------------------------------- every item of every set */
let items = 0, rooms = 0, wells = 0, wideDoors = 0;
const errs = [], wideBy = {}, seal = [];
for (const set of S.list) for (const item of set.items) {
  let inst;
  try { inst = S.instantiate(item, 0, 0, 0, { register: false }); } catch (e) { errs.push(set.set + '/' + item.key + ': ' + e.message); continue; }
  items++; rooms += inst.rooms.length;
  inst.rooms.forEach(R => { wells += R.fixtures.filter(f => f.kind === 'stairwell').length; wideDoors += R.doors.filter(d => d.w >= WIDE - 1e-9).length; });
  const w = wideIn(inst);
  if (w.length) wideBy[set.set + '/' + item.key] = w;
  seal.push(...sealing(inst).map(s => set.set + '/' + item.key + ': ' + s));
}
T.ok('every item of the ' + S.list.length + ' sets instantiates (' + items + ' items, ' + rooms + ' rooms, ' + wideDoors + ' door records 3 m or wider, ' + wells + ' stairwells)',
  errs.length === 0 && S.list.length > 40 && rooms > 5000 && wells > 10, errs.slice(0, 5).join('; '));
if (LIST) for (const k in wideBy) for (const s of wideBy[k]) console.log('      wide in-swing  ' + k + '  ' + s);

/* ---------------------------------------------------------------- the negatives: synthetic items through the same instantiate */
const rect = S.shape.rect;
const neg = S.add({ set: 'zz-lint-openings', title: 'test-set-openings negatives', culture: 'generic', items: [
  { key: 'arch_in', rooms: [{ id: 'hall', kind: 'hall', poly: rect(12, 8), h: 4, doors: [{ at: [0, 4], w: 4.5, to: 'street' }] }] },
  { key: 'arch_none', rooms: [{ id: 'hall', kind: 'hall', poly: rect(12, 8), h: 4, doors: [{ at: [0, 4], w: 4.5, to: 'street', swing: 'none' }] }] },
  { key: 'door_in', rooms: [{ id: 'hall', kind: 'hall', poly: rect(12, 8), h: 4, doors: [{ at: [0, 4], w: 1.2, to: 'street' }] }] },
  /* a 3 x 6 stair room, its door in the front (+z) wall: the well across its whole width, 0.4 m off that wall, then 0.9 m */
  { key: 'well_seals', rooms: [{ id: 'stair', kind: 'hall', poly: rect(3, 6), h: 3, doors: [{ at: [0, 3], w: 0.9, to: 'street' }],
    fixtures: [{ id: 'well', kind: 'stairwell', x: 0, z: -0.2, ry: 0, w: 3, d: 5.6, reach: false }] }] },
  { key: 'well_landing', rooms: [{ id: 'stair', kind: 'hall', poly: rect(3, 6), h: 3, doors: [{ at: [0, 3], w: 0.9, to: 'street' }],
    fixtures: [{ id: 'well', kind: 'stairwell', x: 0, z: -0.45, ry: 0, w: 3, d: 5.1, reach: false }] }] },
  /* half the room's width, hard by the door's wall: a walker passes beside it */
  { key: 'well_beside', rooms: [{ id: 'stair', kind: 'hall', poly: rect(3, 6), h: 3, doors: [{ at: [0.75, 3], w: 0.9, to: 'street' }],
    fixtures: [{ id: 'well', kind: 'stairwell', x: -0.75, z: -0.2, ry: 0, w: 1.5, d: 5.6, reach: false }] }] }
] });
S.list.splice(S.list.indexOf(neg), 1); delete S.byName[neg.set];   /* out of the registry again: the census above never saw it */
const inst = k => S.instantiate(neg.byKey[k], 0, 0, 0, { register: false });
T.neg('a 4.5 m opening left to swing in is caught; swing none passes', I => wideIn(I).length === 0, inst('arch_in'), inst('arch_none'));
T.ok('and a 1.2 m door swinging in is not read', wideIn(inst('door_in')).length === 0);
T.neg('a stairwell across the room 0.4 m off the door\'s wall is caught; 0.9 m of landing passes', I => sealing(I).length === 0, inst('well_seals'), inst('well_landing'));
T.ok('and a well half the room wide beside the door is not read', sealing(inst('well_beside')).length === 0);

/* ---------------------------------------------------------------- the tree */
const over = Object.keys(wideBy).filter(k => wideBy[k].length > (WIDE_BASELINE[k] || 0));
const nWide = Object.values(wideBy).reduce((s, L) => s + L.length, 0);
T.ok('no wide opening swings in beyond the baseline (' + nWide + ' baselined on ' + Object.keys(wideBy).length + ' items)', over.length === 0,
  over.map(k => k + ' ' + wideBy[k].length + ' (baseline ' + (WIDE_BASELINE[k] || 0) + '): ' + wideBy[k].join(', ')).join(' | '));
const shrink = Object.keys(WIDE_BASELINE).filter(k => (wideBy[k] || []).length < WIDE_BASELINE[k]);
if (shrink.length) console.log('note  the wide-opening baseline can shrink: ' + shrink.map(k => k + ' ' + WIDE_BASELINE[k] + ' -> ' + (wideBy[k] || []).length).join(', '));
T.ok('no stairwell seals a door (' + wells + ' stairwells read)', seal.length === 0, seal.slice(0, 6).join(' | '));
T.done();
