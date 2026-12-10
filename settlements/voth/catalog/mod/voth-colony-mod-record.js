/* ================================================================= VOTH COLONIES: modular houses of the Throne, the record (VCMOD)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM. Draws only through
   core/rand (KRAND), order-free: every draw is keyed by (seed, name, salt), the name carrying the cell or slot id.
   The Vothic colonies on the Throne (settlements/voth/catalog/PLAN-COLONY.md; the owner's decisions of 2026-12-10):
   ash-country builders in a rainforest, borrowing from the people they displaced. A Vothic stone ground storey (basalt,
   tuff, laterite or coral) under an Islander timber living storey, a steep saddle roof whose horns end in Vothic diamonds
   (the bahay na bato). No flat roofs: Voth's roof life moves to the veranda and the gallery under the eaves.
   A house is a row (or an L) of CELLS on a 0.6 m module, each one roof span wide (hardwood reaches 4.8 m; 3.6 m in the
   cloud belt, whose trees are dwarfed). A cell has a stone ground storey (lower, m) or stands on posts (post, m).
   Spec:
     VCMOD.house({id, world, wealth, seed, occupant, zone, ground, blend, state, crop, labour, harbour, bays})
       occupant planter | colonist | overseer | trader | fisher | convert | labourer   (labourer: poor only; the lines)
       zone     wet | isle | savanna | cloud      (the SW flank, Temora and the isles, the contested savanna and cloud belt)
       ground   basalt | tuff | laterite | coral  (what the ground storey is built of)
       blend    0..1, how Islander the house reads (horns at 0.4 and over, on middle and rich)
       state    new | working | failing | abandoned | converted   (a plantation's; other houses are working or abandoned)
       crop     ranj | coffee | sugar | none      (the plantation's crop: its works annex)
       labour   slave | indentured | hired        (the lines only)
       harbour  true near a harbour (ship salvage allowed)
       bays     the lines' bay count (4..8)
     VCMOD.validate(H), .edit(H, delta), .signature(H), .keyOf(H), .pitchBand(zone), .guardTarget(zone)
   Slots: '<cell>.lower' | '<cell>.posts', '<cell>.upper', '<cell>.roof', '<cell>.ridge', '<cell>.<edge>.<n>' (living-storey
   openings; S is the street face, +z), '<cell>.<edge>.g<n>' (ground-storey openings), 'access.0', 'ver.0', 'ann.<n>',
   'yard.<edge>.<n>', 'dress.<n>'. Each cell carries its roof pitch (deg) once filled. Interiors come at step VC2.
   Test: node settlements/voth/catalog/tests/test-voth-colony.js. */
const VCMOD = (function () {
 'use strict';
 if (typeof KRAND === 'undefined' && typeof require === 'function') require('../../../../core/rand/08-core-rand.js');
 const KMH = typeof KMODHOUSE !== 'undefined' ? KMODHOUSE : require('../../../../core/modhouse/10-core-modhouse.js');
 const { u, pickW, irng, r2, r3, rect } = KMH;
 const MOD = .6, EPS = 1e-6, LOWER = 2.4;
 const ALL = ['poor', 'middle', 'rich'], PM = ['poor', 'middle'], MR = ['middle', 'rich'], R = ['rich'];

 /* the catalogue: 72 parts. t = wall thickness (m); sill = window sill over its floor (m); pitch = [min, max] deg;
    w, d = an annex's footprint (m); horn = a horned roof form; works = the crop an annex serves; salvage = ship salvage */
 const PARTS = {
  /* ground-storey walls (5) */
  lw_basalt:   { slot: 'lower', wealth: MR, tris: 70, t: .6, name: 'lime-set basalt rubble, battered' },
  lw_tuff:     { slot: 'lower', wealth: MR, tris: 80, t: .45, name: 'tuff ashlar' },
  lw_laterite: { slot: 'lower', wealth: MR, tris: 70, t: .4, name: 'laterite blocks' },
  lw_coral:    { slot: 'lower', wealth: MR, tris: 70, t: .45, name: 'coral rag' },
  lw_render:   { slot: 'lower', wealth: MR, tris: 60, t: .5, render: true, name: 'lime-rendered stone, washed' },
  /* posts (4) */
  p_pile:      { slot: 'posts', wealth: ALL, tris: 90, name: 'hardwood piles' },
  p_column:    { slot: 'posts', wealth: ALL, tris: 120, name: 'split columnar basalt posts' },
  p_stonePier: { slot: 'posts', wealth: MR, tris: 110, name: 'timber posts on stone piers' },
  p_arcade:    { slot: 'posts', wealth: R, tris: 420, name: 'pointed Vothic arcade before the basement' },
  /* living-storey walls (7) */
  uw_tarred:   { slot: 'upper', wealth: ALL, tris: 50, t: .05, name: 'tarred hardwood boards' },
  uw_batten:   { slot: 'upper', wealth: ALL, tris: 70, t: .05, name: 'board and batten' },
  uw_bamboo:   { slot: 'upper', wealth: PM, tris: 60, t: .08, name: 'split bamboo' },
  uw_mat:      { slot: 'upper', wealth: PM, tris: 40, t: .03, name: 'palm or rattan mat panels' },
  uw_carved:   { slot: 'upper', wealth: R, tris: 220, t: .06, carve: true, name: 'carved boards painted in Vothic colours' },
  uw_shutter:  { slot: 'upper', wealth: MR, tris: 160, t: .05, name: 'shutter wall: the whole face opens' },
  uw_stone:    { slot: 'upper', wealth: MR, tris: 80, t: .45, stone: true, name: 'stone to the eaves (cloud belt, towers)' },
  /* doors (6) */
  d_plank:     { slot: 'door', wealth: ALL, tris: 90, name: 'plank door' },
  d_mat:       { slot: 'door', wealth: ['poor'], tris: 30, name: 'mat door' },
  d_diamond:   { slot: 'door', wealth: MR, tris: 160, name: 'diamond-panelled Vothic door' },
  d_arched:    { slot: 'door', wealth: R, tris: 260, name: 'pointed stone arch, panelled leaf' },
  d_barred:    { slot: 'door', wealth: ALL, tris: 130, name: 'barred hardwood door' },
  d_gone:      { slot: 'door', wealth: ALL, tris: 10, gone: true, name: 'an empty doorway (abandoned)' },
  /* living-storey windows (6) and ground-storey windows (2) */
  win_flap:    { slot: 'window', wealth: ALL, tris: 60, sill: .9, name: 'top-hung rain flap' },
  win_slatted: { slot: 'window', wealth: ALL, tris: 90, sill: .8, name: 'louvred shutters' },
  win_blind:   { slot: 'window', wealth: PM, tris: 40, sill: .8, name: 'rattan blind' },
  win_slit:    { slot: 'window', wealth: ALL, tris: 30, sill: 1.6, name: 'loophole slit' },
  win_lancet:  { slot: 'window', wealth: R, tris: 150, sill: .9, glass: true, name: 'pointed glazed lancet' },
  win_blank:   { slot: 'window', wealth: ALL, tris: 0, name: 'blank wall' },
  gw_vent:     { slot: 'window', wealth: ALL, tris: 30, sill: 2.0, ground: true, name: 'high ground-storey vent' },
  gw_grille:   { slot: 'window', wealth: MR, tris: 80, sill: 1.0, ground: true, name: 'iron-grilled ground-storey window' },
  gw_lancet:   { slot: 'window', wealth: R, tris: 150, sill: 1.6, ground: true, glass: true, civic: true, name: 'a chapel\'s tall glazed lancet' },
  /* access to the living storey (4) */
  st_ladder:   { slot: 'access', wealth: ['poor'], tris: 40, name: 'notched-log ladder' },
  st_outside:  { slot: 'access', wealth: ALL, tris: 160, name: 'outside stair to the veranda' },
  st_inner:    { slot: 'access', wealth: MR, tris: 140, name: 'inner stair from the ground storey' },
  st_trap:     { slot: 'access', wealth: MR, tris: 60, name: 'trap hatch and ladder from the ground storey' },
  /* roofs (9), per cell */
  r_palm:      { slot: 'roof', wealth: ALL, tris: 200, pitch: [40, 60], thatch: true, name: 'palm thatch saddle' },
  r_grass:     { slot: 'roof', wealth: ALL, tris: 200, pitch: [35, 55], thatch: true, name: 'grass thatch saddle' },
  r_horned:    { slot: 'roof', wealth: MR, tris: 320, pitch: [45, 60], horn: true, thatch: true, name: 'horned saddle, sagging ridge' },
  r_hornedTile:{ slot: 'roof', wealth: R, tris: 420, pitch: [40, 55], horn: true, name: 'horned saddle in fired tile' },
  r_hipHorned: { slot: 'roof', wealth: R, tris: 480, pitch: [40, 55], horn: true, name: 'tiled hip with horned gablets' },
  r_tile:      { slot: 'roof', wealth: MR, tris: 260, pitch: [35, 50], name: 'fired clay tile saddle' },
  r_copper:    { slot: 'roof', wealth: R, tris: 280, pitch: [35, 55], name: 'green copper saddle (Zey\'danin copper)' },
  r_shed:      { slot: 'roof', wealth: ALL, tris: 90, pitch: [30, 35], shed: true, name: 'lean-to' },
  r_fallen:    { slot: 'roof', wealth: ALL, tris: 150, fallen: true, name: 'a fallen roof (abandoned; core/ruins)' },
  /* ridges and finials (3) */
  rg_diamond:  { slot: 'ridge', wealth: ALL, tris: 60, name: 'the Vothic diamond on a pole' },
  rg_hornDiamond:{ slot: 'ridge', wealth: MR, tris: 140, horn: true, name: 'horn tips ending in diamonds' },
  rg_tiered:   { slot: 'ridge', wealth: R, tris: 200, gilt: true, name: 'a tiered Vothic finial, gilt' },
  /* verandas (3) */
  v_front:     { slot: 'veranda', wealth: ALL, tris: 260, depth: 2.4, name: 'front veranda' },
  v_wrap:      { slot: 'veranda', wealth: R, tris: 620, depth: 2.4, wrap: true, name: 'wrap-round veranda' },
  v_gallery:   { slot: 'veranda', wealth: ALL, tris: 220, depth: 1.2, name: 'upper gallery and drying loft under the eaves' },
  /* annexes (10) */
  an_kitchen:  { slot: 'annex', wealth: ALL, tris: 260, w: 3.6, d: 3.6, name: 'cookhouse, apart against fire' },
  an_resinShed:{ slot: 'annex', wealth: ALL, tris: 280, w: 3.6, d: 4.8, works: 'ranj', name: 'Ranj resin curing shed' },
  an_dryingFloor:{ slot: 'annex', wealth: ALL, tris: 160, w: 6.0, d: 6.0, works: 'coffee', name: 'coffee drying floor and rake shed' },
  an_boilingHouse:{ slot: 'annex', wealth: ALL, tris: 340, w: 4.8, d: 6.0, works: 'sugar', name: 'sugar boiling house' },
  an_granary:  { slot: 'annex', wealth: ALL, tris: 220, w: 2.4, d: 2.4, name: 'granary on posts with rat guards' },
  an_cistern:  { slot: 'annex', wealth: MR, tris: 120, w: 2.4, d: 2.4, name: 'rain cistern' },
  an_boatShed: { slot: 'annex', wealth: ALL, tris: 200, w: 3.0, d: 6.0, name: 'boat shed' },
  an_privy:    { slot: 'annex', wealth: ALL, tris: 60, w: 1.2, d: 1.2, name: 'privy' },
  an_watchtower:{ slot: 'annex', wealth: ALL, tris: 380, w: 3.0, d: 3.0, guard: true, name: 'watch tower (the overseer\'s post)' },
  an_servants: { slot: 'annex', wealth: R, tris: 360, w: 3.6, d: 7.2, name: 'servants\' range' },
  an_stable:   { slot: 'annex', wealth: R, tris: 420, w: 4.8, d: 8.4, civic: true, name: 'the waystation\'s stable range' },
  /* yard (6) */
  y_bamboo:    { slot: 'yard', wealth: ALL, tris: 120, name: 'bamboo fence' },
  y_laterite:  { slot: 'yard', wealth: MR, tris: 140, name: 'laterite yard wall' },
  y_stockade:  { slot: 'yard', wealth: ALL, tris: 260, guard: true, name: 'stockade' },
  y_lahar:     { slot: 'yard', wealth: MR, tris: 160, name: 'lahar wall on the uphill side' },
  y_gate:      { slot: 'yard', wealth: ALL, tris: 120, name: 'gate' },
  y_killZone:  { slot: 'yard', wealth: ALL, tris: 0, name: 'a cleared margin: no planting within 30 m' },
  /* dress (8) */
  dr_sunNiche: { slot: 'dress', wealth: ALL, tris: 90, name: 'the Sun\'s niche by the door' },
  dr_diamondMark:{ slot: 'dress', wealth: ALL, tris: 30, name: 'the diamond painted on the gable' },
  dr_ancestorPost:{ slot: 'dress', wealth: ALL, tris: 140, name: 'a carved ancestor post (a convert\'s household)' },
  dr_resinRack:{ slot: 'dress', wealth: ALL, tris: 90, name: 'resin cakes curing on a rack' },
  dr_jars:     { slot: 'dress', wealth: ALL, tris: 80, name: 'water jars and crates' },
  dr_rainChain:{ slot: 'dress', wealth: MR, tris: 50, name: 'rain chain into a jar' },
  dr_patch:    { slot: 'dress', wealth: ALL, tris: 40, name: 'a patched roof or wall' },
  dr_salvage:  { slot: 'dress', wealth: PM, tris: 60, salvage: true, name: 'ship salvage: a hatch cover, planks off a wreck' },
  dr_bellFrame:{ slot: 'dress', wealth: R, tris: 160, civic: true, name: 'the chapel\'s bell frame' },
  dr_sunDisc:  { slot: 'dress', wealth: R, tris: 120, civic: true, gilt: true, name: 'the Sun\'s disc on the chapel\'s front gable' },
  dr_scales:   { slot: 'dress', wealth: R, tris: 140, civic: true, name: 'the crown\'s resin scales under the eaves' }
 };
 for (const k in PARTS) PARTS[k].lit = false;

 const OCCUPANTS = ['planter', 'colonist', 'overseer', 'trader', 'fisher', 'convert', 'labourer'];
 const PLANTATION = ['planter', 'colonist'];
 const ZONES = ['wet', 'isle', 'savanna', 'cloud'];
 const GROUNDS = ['basalt', 'tuff', 'laterite', 'coral'];
 const STATES = ['new', 'working', 'failing', 'abandoned', 'converted'];
 const CROPS = ['ranj', 'coffee', 'sugar', 'none'];
 const LABOURS = ['slave', 'indentured', 'hired'];
 const FRAMES = ['clearing', 'stilt', 'bahay', 'planter', 'lines', 'blockhouse'];
 const FRAME_WEALTH = { clearing: ['poor'], stilt: PM, bahay: MR, planter: R, lines: ['poor'], blockhouse: MR };
 /* the four civic buildings (a fixed plan each, wealth 'rich', option civic): not drawn by the frame menus, so not in FRAMES */
 const CIVIC = ['chapel', 'garrison', 'resinHouse', 'waystation'];
 const CIVIC_OCC = { chapel: 'colonist', garrison: 'overseer', resinHouse: 'trader', waystation: 'trader' };
 const STONE_FRAMES = ['bahay', 'planter', 'blockhouse'].concat(CIVIC);
 const OCC_WEALTH = { planter: R, colonist: ALL, overseer: MR, trader: ALL, fisher: PM, convert: PM, labourer: ['poor'] };
 const OCC_WEIGHT = {
  poor:   [['colonist', 4], ['fisher', 3], ['convert', 3], ['labourer', 2], ['trader', 1]],
  middle: [['colonist', 5], ['trader', 3], ['overseer', 2], ['fisher', 1], ['convert', 1.5]],
  rich:   [['planter', 6], ['trader', 2], ['overseer', 1.5], ['colonist', 1]]
 };
 const OCC_FRAMES = {
  planter:  [['planter', 5], ['bahay', 3]],
  colonist: [['bahay', 4], ['clearing', 3], ['stilt', 1]],
  overseer: [['blockhouse', 5], ['bahay', 2]],
  trader:   [['bahay', 4], ['stilt', 3]],
  fisher:   [['stilt', 5], ['clearing', 2]],
  convert:  [['stilt', 4], ['bahay', 2], ['clearing', 2]],
  labourer: [['lines', 1]]
 };
 /* the engine draws a kind from these first; frameOf redraws by occupant */
 const WEALTH = {
  poor:   { lot: [27, 19], front: 2.0, frame: [['clearing', 3], ['stilt', 3], ['lines', 1]] },
  middle: { lot: [35, 24], front: 2.4, frame: [['stilt', 2], ['bahay', 5], ['blockhouse', 2]] },
  rich:   { lot: [40, 32], front: 3.0, frame: [['bahay', 3], ['planter', 5], ['blockhouse', 1]] }
 };
 const CAP = { poor: 4000, middle: 9000, rich: 18000 }, CAP_LINES = 6000, CAP_CIVIC = 24000;
 const PITCH = { wet: [45, 55], isle: [45, 55], savanna: [35, 45], cloud: [40, 50] };
 const MAXSPAN = 4.8, MAXSPAN_CLOUD = 3.6;
 /* the guard rate on plantation houses, by zone (the owner: one in three; the contested zones one in two) */
 const GUARD_P = { wet: .33, isle: .25, savanna: .5, cloud: .5 };
 const GUARD_OTHER = { wet: .05, isle: .05, savanna: .15, cloud: .15 };

 const mods = (seed, name, a, b) => r2(MOD * irng(seed, name, a, b));
 const clamp = (x, a, b) => Math.max(a, Math.min(b, x));
 const isIn = (a, x) => a.indexOf(x) >= 0;

 /* the lot's context: every option, drawn from the seed when the caller gives none */
 function ctx(seed, wealth, o) {
  o = o || {};
  const civic = wealth === 'rich' && isIn(CIVIC, o.civic) ? o.civic : null;
  const occupant = civic ? CIVIC_OCC[civic] : isIn(OCCUPANTS, o.occupant) && isIn(OCC_WEALTH[o.occupant], wealth) ? o.occupant : pickW(seed, 'occupant', OCC_WEIGHT[wealth]);
  const zone = isIn(ZONES, o.zone) ? o.zone :
   pickW(seed, 'zone', occupant === 'fisher' ? [['isle', 3], ['wet', 2]] : [['wet', 4], ['isle', 2], ['savanna', 2], ['cloud', 1.5]]);
  const gm = zone === 'wet' ? [['basalt', 3], ['tuff', 3], ['laterite', 3]] : zone === 'isle' ? [['coral', 4], ['basalt', 2]] :
   zone === 'savanna' ? [['laterite', 4], ['basalt', 3]] : [['basalt', 4], ['tuff', 3]];
  const ground = isIn(GROUNDS, o.ground) ? o.ground : pickW(seed, 'ground', gm);
  const bl = { convert: [.75, 1], planter: [.4, .9], colonist: [.2, .8], trader: [.3, .8], overseer: [.1, .5], fisher: [.5, .9], labourer: [.4, .7] }[occupant];
  const blend = o.blend != null && isFinite(+o.blend) ? r2(clamp(+o.blend, 0, 1)) : r2(bl[0] + (bl[1] - bl[0]) * u(seed, 'blend', 1));
  const plantation = !civic && isIn(PLANTATION, occupant);
  let crop = isIn(CROPS, o.crop) ? o.crop : null;
  let state = isIn(STATES, o.state) ? o.state : null;
  if (!state) state = crop === 'coffee' || crop === 'sugar' ? 'converted' :
   plantation ? pickW(seed, 'state', [['new', 1.5], ['working', 4], ['failing', 3], ['abandoned', .8], ['converted', 1.5]]) :
   pickW(seed, 'state', [['working', 8], ['abandoned', .5]]);
  if (!plantation) { crop = 'none'; if (state !== 'abandoned') state = 'working'; }
  else if (state === 'converted') { if (crop !== 'coffee' && crop !== 'sugar') crop = pickW(seed, 'crop', [['coffee', 2], ['sugar', 1]]); }
  else if (crop == null || crop === 'coffee' || crop === 'sugar') crop = occupant === 'planter' ? 'ranj' : pickW(seed, 'crop', [['ranj', 3], ['none', 2]]);
  const labour = occupant === 'labourer' ? (isIn(LABOURS, o.labour) ? o.labour : pickW(seed, 'labour', [['slave', 4], ['indentured', 3], ['hired', 2]])) : null;
  const harbour = o.harbour != null ? !!o.harbour : zone === 'isle' || occupant === 'fisher' ? true :
   u(seed, 'harbour', 1) < (occupant === 'trader' ? .6 : .1);
  const nb = o.bays == null ? NaN : Math.round(+o.bays), bays = isFinite(nb) ? clamp(nb, 4, 8) : null;
  return { occupant, zone, ground, blend, state, crop, labour, harbour: civic ? false : harbour, bays, plantation, civic };
 }

 function pickFrame(seed, wealth, C) {
  let menu = OCC_FRAMES[C.occupant].filter(e => isIn(FRAME_WEALTH[e[0]], wealth));
  if (!menu.length) menu = wealth === 'poor' ? [['clearing', 1]] : [['bahay', 1]];
  return pickW(seed, 'frameKind', menu);
 }

 /* a cell: x,z its min corner, dir the ridge's axis, len along it, span across it; lower the stone ground storey's
    height (0 on posts), post the posts' height (0 over a ground storey), h the living storey to the eaves */
 function cell(id, x, z, dir, len, span, lower, post, h, use, extra) {
  const c = { id, x: r3(x), z: r3(z), dir, len: r2(len), span: r2(span), w: r2(dir === 'x' ? len : span), d: r2(dir === 'x' ? span : len),
   lower: r2(lower), post: r2(post), h: r2(h), storeys: 1, use };
  return extra ? Object.assign(c, extra) : c;
 }
 function rowX(seed, cells, x0, z0, n, span, lower, post, h, uses, lenA, lenB) {
  let x = x0;
  for (let i = 0; i < n; i++) {
   const id = 'c' + cells.length, len = mods(seed, 'len' + id, lenA, lenB);
   cells.push(cell(id, x, z0, 'x', len, span, lower, post, h, uses[i] || uses[uses.length - 1])); x += len;
  }
  return x;
 }

 /* the shared edges: which part of each cell edge another cell covers (axis-aligned touching rectangles) */
 function edges(cells) {
  const E = {};
  for (const c of cells) E[c.id] = { N: { len: c.w, cover: 0 }, S: { len: c.w, cover: 0 }, W: { len: c.d, cover: 0 }, E: { len: c.d, cover: 0 } };
  const ov = (a0, a1, b0, b1) => Math.max(0, Math.min(a1, b1) - Math.max(a0, b0));
  for (const a of cells) for (const b of cells) {
   if (a === b) continue;
   if (Math.abs(a.z + a.d - b.z) < EPS) E[a.id].S.cover += ov(a.x, a.x + a.w, b.x, b.x + b.w);
   if (Math.abs(a.z - (b.z + b.d)) < EPS) E[a.id].N.cover += ov(a.x, a.x + a.w, b.x, b.x + b.w);
   if (Math.abs(a.x + a.w - b.x) < EPS) E[a.id].E.cover += ov(a.z, a.z + a.d, b.z, b.z + b.d);
   if (Math.abs(a.x - (b.x + b.w)) < EPS) E[a.id].W.cover += ov(a.z, a.z + a.d, b.z, b.z + b.d);
  }
  for (const id in E) for (const k in E[id]) { const e = E[id][k]; e.cover = r2(e.cover); e.free = r2(Math.max(0, e.len - e.cover)); }
  return E;
 }

 function guardOf(seed, wealth, kind, C) {
  if (kind === 'blockhouse') return 'blockhouse';
  if (kind === 'garrison') return 'stockade';
  if (C.civic) return 'none';
  if (C.occupant === 'labourer') return C.labour === 'slave' ? 'stockade' : 'none';
  if (C.occupant === 'overseer') return u(seed, 'guardKind', 1) < .5 ? 'stockade' : 'blockhouse';
  const p = C.plantation ? GUARD_P[C.zone] : GUARD_OTHER[C.zone];
  if (u(seed, 'guard', 1) >= p) return 'none';
  return u(seed, 'guardKind', 2) < (wealth === 'poor' ? .8 : .55) ? 'stockade' : 'blockhouse';
 }

 function frameOf(seed, wealth, kind0, o) {
  const C = ctx(seed, wealth, o), M = WEALTH[wealth];
  const kind = C.civic || pickFrame(seed, wealth, C);
  const cloud = C.zone === 'cloud';
  const hh = wealth === 'rich' ? 3.0 : wealth === 'middle' ? 2.7 : 2.4;
  const cells = [];
  let lot = { w: M.lot[0], d: M.lot[1] }, tower = null;
  if (kind === 'clearing') {
   const n = irng(seed, 'n', 1, 2), span = pickW(seed, 'span', [[3.0, 1], [3.6, 1]]);
   rowX(seed, cells, 0, 0, n, span, 0, 1.2, 2.4, ['living', 'sleep'], 5, 7);
  } else if (kind === 'stilt') {
   const n = wealth === 'poor' ? irng(seed, 'n', 2, 3) : irng(seed, 'n', 3, 4);
   const span = cloud ? 3.6 : pickW(seed, 'span', [[3.6, 2], [4.2, 1]]);
   rowX(seed, cells, 0, 0, n, span, 0, 2.0, hh, ['living', 'sleep', 'store', 'sleep'], 5, 8);
  } else if (kind === 'bahay') {
   const n = wealth === 'middle' ? irng(seed, 'n', 2, 3) : irng(seed, 'n', 3, 4);
   const span = cloud ? pickW(seed, 'span', [[3.0, 1], [3.6, 2]]) : pickW(seed, 'span', [[3.6, 1], [4.2, 2], [4.8, 1]]);
   const uses = C.occupant === 'trader' ? ['shop', 'living', 'sleep', 'store'] : ['living', 'sleep', 'store', 'sleep'];
   rowX(seed, cells, 0, 0, n, span, LOWER, 0, hh, uses, 6, 8);
  } else if (kind === 'planter') {
   const n = irng(seed, 'n', 3, 4), span = cloud ? 3.6 : pickW(seed, 'span', [[4.2, 1], [4.8, 2]]);
   const L = rowX(seed, cells, 0, 0, n, span, LOWER, 0, hh, ['hall', 'chamber', 'office', 'chamber'], 7, 9);
   const ws = 3.6, wl = mods(seed, 'wlenW', 6, 8);
   cells.push(cell('c' + cells.length, 0, span, 'z', wl, ws, LOWER, 0, 2.7, 'service'));
   if (u(seed, 'wing2', 1) < .5 && L - 2 * ws >= 3.6) cells.push(cell('c' + cells.length, L - ws, span, 'z', mods(seed, 'wlenE', 6, 8), ws, LOWER, 0, 2.7, 'store'));
  } else if (kind === 'lines') {
   const n = C.bays != null ? C.bays : irng(seed, 'n', 4, 8);
   rowX(seed, cells, 0, 0, n, 3.6, 0, .9, 2.4, ['bay'], 5, 5);
  } else if (kind === 'chapel') {
   /* the Sun chapel: a tall tuff or basalt nave, its ridge running back from the street gable, a sacristy at the back */
   const span = cloud ? 3.6 : 4.8, len = mods(seed, 'nave', 16, 20);
   cells.push(cell('c0', 0, 0, 'z', len, span, 4.2, 0, 0, 'nave', { storeys: 0 }));
   cells.push(cell('c1', span, 0, 'x', 3.6, 3.6, 3.0, 0, 0, 'sacristy', { storeys: 0 }));
  } else if (kind === 'garrison') {
   /* the garrison post: a blockhouse tower, a two-storey barracks range, all in a stockade round a drill yard */
   const ts = cloud ? 3.6 : 4.8, span = cloud ? 3.6 : 4.2;
   tower = { id: 'c0', storeys: 2 };
   cells.push(cell('c0', 0, 0, 'x', ts, ts, LOWER, 0, 2.7, 'tower', { storeys: 2 }));
   rowX(seed, cells, ts, 0, 3, span, LOWER, 0, 2.7, ['barracks', 'barracks', 'store'], 8, 10);
   lot = { w: 46, d: 40 };
  } else if (kind === 'resinHouse') {
   /* the resin house: a stone grading hall and the factor's office over it, the strongroom at the end, stone to the eaves */
   const span = cloud ? 3.6 : 4.8;
   cells.push(cell('c0', 0, 0, 'x', 3.6, 3.6, LOWER, 0, 0, 'strong', { storeys: 0 }));
   rowX(seed, cells, 3.6, 0, 2, span, LOWER, 0, 2.7, ['grading', 'office'], 9, 11);
  } else if (kind === 'waystation') {
   /* the waystation on the cart road: a long stone-and-timber house with a stable range and a cistern */
   const span = cloud ? 3.6 : 4.2;
   rowX(seed, cells, 0, 0, 3, span, LOWER, 0, 2.7, ['taproom', 'kitchen', 'sleep'], 8, 10);
  } else { /* blockhouse: the stone tower, its timber fighting storey jettied over the top, and a low range */
   const ts = cloud ? 3.6 : pickW(seed, 'tspan', [[4.2, 1], [4.8, 1]]);
   tower = { id: 'c0', storeys: 2 };
   cells.push(cell('c0', 0, 0, 'x', ts, ts, LOWER, 0, 2.7, 'tower', { storeys: 2 }));
   const n = wealth === 'middle' ? 1 : irng(seed, 'n', 1, 2), span = cloud ? 3.6 : pickW(seed, 'span', [[3.6, 1], [4.2, 1]]);
   rowX(seed, cells, ts, 0, n, span, LOWER, 0, hh, ['living', 'sleep'], 8, 10);   /* 4.8 to 6 m a cell: room for the inner stair (VC2) */
  }
  /* centre on the lot, the street face (+z) a front margin in from the lot line */
  let x0 = Infinity, x1 = -Infinity, z0 = Infinity, z1 = -Infinity;
  for (const c of cells) { x0 = Math.min(x0, c.x); x1 = Math.max(x1, c.x + c.w); z0 = Math.min(z0, c.z); z1 = Math.max(z1, c.z + c.d); }
  const W = r2(x1 - x0), D = r2(z1 - z0);
  if (kind === 'lines') lot = { w: r2(Math.max(lot.w, W + 14)), d: lot.d };
  const dx = -x0 - W / 2, dz = lot.d / 2 - M.front - z1 - (kind === 'planter' ? 2.4 : 0);
  for (const c of cells) { c.x = r3(c.x + dx); c.z = r3(c.z + dz); }
  const guard = guardOf(seed, wealth, kind, C);
  const ann = [];
  for (let i = 0; i < 5; i++) ann.push({ id: 'ann.' + i, side: ['E', 'W', 'N', 'N', 'N'][i] });
  const frame = { kind, module: MOD, cells, edges: edges(cells), W, D, cx: 0, cz: r3(dz + z1 - D / 2),
   storeys: tower ? 3 : Math.max.apply(null, cells.map(c => (c.lower > 0 ? 1 : 0) + c.storeys)), tower, ann, guard, ctx: C, civic: C.civic };
  return { lot, frame };
 }

 function styleOf(seed, wealth, F) {
  const C = F.ctx;
  const S = { occupant: C.occupant, zone: C.zone, ground: C.ground, blend: C.blend, state: C.state, crop: C.crop, labour: C.labour,
   harbour: C.harbour, plantation: C.plantation, guard: F.guard, lit: false };
  S.wear = C.state === 'abandoned' ? 'mouldering' : C.state === 'failing' ? 'patched' :
   (u(seed, 'wear', 1) < (wealth === 'poor' ? .5 : wealth === 'middle' ? .3 : .1) ? 'patched' : 'sound');
  S.deadStand = C.state === 'failing' && C.crop === 'ranj';
  /* the render wash and the bargeboards' paint: Vothic ochre and ash grey; purple only on the rich */
  S.wash = wealth === 'rich' ? pickW(seed, 'wash', [['ochre', 3], ['purple', 2], ['white', 2]]) : pickW(seed, 'wash', [['white', 3], ['ochre', 2]]);
  S.trim = wealth === 'rich' ? pickW(seed, 'trim', [['purple', 3], ['ochre', 2], ['grey', 1]]) : pickW(seed, 'trim', [['ochre', 3], ['grey', 3]]);
  return S;
 }

 /* the roof of a cell, and its pitch within the zone's band and the part's range */
 /* the main row shares one roof (its material, horns and pitch are drawn once, keyed 'main'): cells that each drew their own
    made a patchwork of tile and thatch along one ridge (the owner's notes on the VC1 shots). A tower and a planter's range
    and store draw their own. */
 const rowKey = (F, c) => c.use === 'tower' || (F.kind === 'planter' && (c.use === 'service' || c.use === 'store')) ? c.id : 'main';
 function roofOf(seed, wealth, F, S, c) {
  const thatch = S.zone === 'savanna' || S.zone === 'cloud' ? 'r_grass' : 'r_palm', rk = rowKey(F, c), wing = rk !== 'main';
  const horns = wealth !== 'poor' && S.blend >= .4;
  /* civic: the chapel in horned tile or Zey'danin copper, the rest in fired tile (the garrison's tower and the waystation may
     take horns) */
  if (F.civic) {
   if (F.kind === 'chapel') return horns && u(seed, 'chRoof', 1) < .6 ? 'r_hornedTile' : 'r_copper';
   if (F.kind === 'waystation' && horns && u(seed, 'wsRoof', 1) < .5) return 'r_hornedTile';
   return 'r_tile';
  }
  if (F.kind === 'clearing' && c.id !== 'c0' && u(seed, 'shed' + c.id, 1) < .3) return 'r_shed';
  if (wealth === 'poor') return thatch;
  if (F.kind === 'planter' && !wing) return horns ? 'r_hipHorned' : (u(seed, 'cu' + rk, 1) < .3 ? 'r_copper' : 'r_tile');
  if (wealth === 'rich') {
   const m = [['r_tile', 2], ['r_copper', 1.2], [thatch, wing ? 2 : .5]];
   if (horns) m.push(['r_hornedTile', 3], ['r_horned', 1]);
   return pickW(seed, 'roof' + rk, m);
  }
  if (horns && u(seed, 'horn' + rk, 1) < .35 + .6 * S.blend) return 'r_horned';
  return u(seed, 'tile' + rk, 1) < .15 ? 'r_tile' : thatch;
 }
 function pitchOf(seed, zone, roof, cid) {
  const p = PARTS[roof];
  if (!p || p.fallen) return null;
  if (p.shed) return p.pitch[0];
  const band = PITCH[zone], a = Math.max(band[0], p.pitch[0]), b = Math.min(band[1], p.pitch[1]);
  return Math.round(a + (b - a) * u(seed, 'pitch' + cid, 1));
 }

 function fill(seed, wealth, F, S) {
  const slots = {}, cells = F.cells, E = F.edges, poor = wealth === 'poor', stone = isIn(STONE_FRAMES, F.kind);
  const guarded = S.guard !== 'none', abandoned = S.state === 'abandoned', cloud = S.zone === 'cloud';
  /* the fallen roofs of an abandoned house: one cell in two, the first by draw */
  const fallen = {};
  if (abandoned) {
   const order = cells.slice().sort((a, b) => u(seed, 'fall' + a.id, 1) - u(seed, 'fall' + b.id, 1));
   order.slice(0, Math.max(1, Math.floor(cells.length / 2))).forEach(c => { fallen[c.id] = true; });
  }
  /* the shell: ground storey or posts, the living storey, the roof */
  const gl = { basalt: 'lw_basalt', tuff: 'lw_tuff', laterite: 'lw_laterite', coral: 'lw_coral' }[S.ground];
  const renderP = wealth === 'rich' ? .45 : .25;
  for (const c of cells) {
   if (c.lower > 0) slots[c.id + '.lower'] = c.use !== 'tower' && u(seed, 'render' + c.id, 1) < renderP ? 'lw_render' : gl;
   else slots[c.id + '.posts'] = F.kind === 'stilt' ? pickW(seed, 'posts' + c.id, [['p_pile', 5], ['p_column', S.ground === 'basalt' ? 2 : 0], ['p_stonePier', poor ? 0 : 2]]) : 'p_pile';
   if (F.kind === 'planter' && c.use !== 'service' && c.use !== 'store' && E[c.id].S.free > 0) slots[c.id + '.posts'] = 'p_arcade';
   let up;
   if (c.storeys === 0) up = null;   /* a chapel's nave, a sacristy, a strongroom: one stone storey to the eaves */
   else if (c.use === 'tower' || F.kind === 'resinHouse') up = 'uw_stone';
   else if (F.kind === 'garrison') up = 'uw_tarred';
   else if (cloud) up = pickW(seed, 'upper' + c.id, [['uw_tarred', 4], ['uw_batten', 3], ['uw_stone', poor ? 0 : 2]]);
   else if (F.kind === 'lines') up = pickW(seed, 'upper' + c.id, S.labour === 'slave' ? [['uw_batten', 1]] : [['uw_bamboo', 3], ['uw_mat', 2], ['uw_batten', 1]]);
   else if (poor) up = pickW(seed, 'upper' + c.id, [['uw_bamboo', 4], ['uw_mat', 3], ['uw_batten', 2]]);
   else if (wealth === 'middle') up = pickW(seed, 'upper' + c.id, [['uw_tarred', 4], ['uw_batten', 3], ['uw_mat', 1], ['uw_shutter', 2]]);
   else up = pickW(seed, 'upper' + c.id, [['uw_tarred', 3], ['uw_carved', c.use === 'hall' ? 4 : 1], ['uw_shutter', 3], ['uw_batten', 1]]);
   if (guarded && (up === 'uw_shutter' || up === 'uw_mat')) up = 'uw_batten';
   if (up) slots[c.id + '.upper'] = up;
   const roof = fallen[c.id] ? 'r_fallen' : roofOf(seed, wealth, F, S, c);
   slots[c.id + '.roof'] = roof;
   c.pitch = pitchOf(seed, S.zone, roof, rowKey(F, c));
  }
  /* ridges: horn tips on horned roofs, a diamond on the main cell, a gilt finial on one rich cell */
  let tiered = false;
  for (const c of cells) {
   const r = PARTS[slots[c.id + '.roof']];
   if (r.fallen || r.shed) continue;
   if (r.horn && u(seed, 'hd' + c.id, 1) < .8) { slots[c.id + '.ridge'] = 'rg_hornDiamond'; continue; }
   if (wealth === 'rich' && !tiered && u(seed, 'tier' + c.id, 1) < .4) { slots[c.id + '.ridge'] = 'rg_tiered'; tiered = true; continue; }
   if (c.id === 'c0' && u(seed, 'dia', 1) < .6) slots[c.id + '.ridge'] = 'rg_diamond';
  }
  /* the entrance: in the ground storey of a stone house, else in the living storey up the access */
  const main = cells.find(c => c.use !== 'tower' && c.use !== 'strong' && E[c.id].S.free >= 1.2) || cells[0];
  {
   let d;
   if (abandoned) d = 'd_gone';
   else if (guarded) d = 'd_barred';
   else if (poor) d = pickW(seed, 'door', [['d_plank', 4], ['d_mat', 3]]);
   else if (wealth === 'middle') d = pickW(seed, 'door', [['d_plank', 3], ['d_diamond', 4]]);
   else d = pickW(seed, 'door', [['d_diamond', 3], ['d_arched', stone ? 4 : 0]]);
   slots[main.id + '.S.' + (stone ? 'g0' : '0')] = d;
  }
  /* the tower's own ground door, barred */
  if (F.kind === 'blockhouse' || F.kind === 'garrison') { const t = cells[0]; if (t !== main && E[t.id].S.free >= 1.2) slots[t.id + '.S.g0'] = abandoned ? 'd_gone' : 'd_barred'; }
  /* the planter's service range and store open on the yard, each by its own plank door (VC2: every body has a way in) */
  if (F.kind === 'planter') for (const c of cells) if ((c.use === 'service' || c.use === 'store') && c !== main && E[c.id].S.free >= 1.2)
   slots[c.id + '.S.g0'] = abandoned ? 'd_gone' : guarded ? 'd_barred' : 'd_plank';
  /* civic: the chapel's sacristy and the resin house's strongroom have their own doors (the strongroom's barred) */
  if (F.kind === 'chapel' && E.c1.S.free >= 1.2) slots['c1.S.g0'] = abandoned ? 'd_gone' : 'd_plank';
  if (F.kind === 'resinHouse' && E.c0.S.free >= 1.2 && main !== cells[0]) slots['c0.S.g0'] = abandoned ? 'd_gone' : 'd_barred';
  /* access to the living storey */
  if (F.kind === 'lines' || F.kind === 'clearing') slots['access.0'] = poor ? 'st_ladder' : 'st_outside';
  else if (F.kind === 'stilt') slots['access.0'] = poor && u(seed, 'acc', 1) < .4 ? 'st_ladder' : 'st_outside';
  else if (guarded) slots['access.0'] = pickW(seed, 'acc', [['st_inner', 3], ['st_trap', 2]]);
  else slots['access.0'] = wealth === 'rich' ? 'st_inner' : pickW(seed, 'acc', [['st_outside', 1], ['st_inner', 1]]);
  /* an outside stair to a stone house's veranda ends at a door into the living storey (VC2: no stair to nowhere) */
  if (stone && slots['access.0'] === 'st_outside' && !slots[main.id + '.S.0']) slots[main.id + '.S.0'] = abandoned ? 'd_gone' : slots[main.id + '.S.g0'];
  /* windows: the living storey on the free edges; the ground storey on its street face */
  const winMenu = c => {
   if (c.use === 'tower') return [['win_slit', 1]];
   if (guarded && (F.kind === 'lines')) return [['win_slit', 2], ['win_blank', 1]];
   if (c.use === 'store' || c.use === 'service') return [['win_flap', 2], ['win_slit', 1], ['win_blank', 2]];
   if (poor) return cloud ? [['win_flap', 4], ['win_slatted', 2]] : [['win_flap', 3], ['win_blind', 3], ['win_slatted', 2]];
   if (wealth === 'middle') return [['win_slatted', 5], ['win_flap', 3], ['win_blind', cloud ? 0 : 1]];
   return [['win_slatted', 4], ['win_lancet', 3], ['win_flap', 1]];
  };
  for (const c of cells) {
   let lancets = 0;
   if (c.storeys === 0) {
    /* one stone storey: the chapel's lancets down both sides of the nave and either side of its door; vents elsewhere */
    for (const ed of ['S', 'E', 'W']) {
     const e = E[c.id][ed], n = Math.min(c.use === 'nave' ? 4 : 1, Math.floor((e.free - .3) / 1.8));
     for (let i = 0; i < n; i++) {
      const sl = c.id + '.' + ed + '.g' + i;
      if (slots[sl]) continue;
      if (c.use === 'nave') slots[sl] = 'gw_lancet';
      else if (ed === 'S' || c.use !== 'strong') slots[sl] = 'gw_vent';
     }
    }
    continue;
   }
   for (const ed of ['S', 'E', 'W', 'N']) {
    const e = E[c.id][ed];
    let n = Math.floor((e.free - .3) / 1.8);
    if (ed !== 'S') n = Math.min(n, 1);
    if (n <= 0) continue;
    if (ed !== 'S' && c.use !== 'tower' && u(seed, 'side' + c.id + ed, 1) < .45) continue;
    for (let i = 0; i < n; i++) {
     const sl = c.id + '.' + ed + '.' + i;
     if (slots[sl]) continue;
     let p = pickW(seed, 'win:' + sl, winMenu(c));
     if (p === 'win_lancet') { if (lancets) p = 'win_slatted'; else lancets++; }
     slots[sl] = p;
    }
   }
   if (c.lower > 0 && c.use !== 'tower') {
    const e = E[c.id].S, n = Math.min(2, Math.floor((e.free - .3) / 1.8));
    for (let i = 0; i < n; i++) {
     const sl = c.id + '.S.g' + i;
     if (slots[sl]) continue;
     slots[sl] = guarded || poor ? 'gw_vent' : pickW(seed, 'gw:' + sl, [['gw_vent', 2], ['gw_grille', 3]]);
    }
   }
  }
  /* the veranda: the roof life of a rainforest house */
  if (F.kind === 'planter') slots['ver.0'] = 'v_wrap';
  else if (F.kind === 'bahay') slots['ver.0'] = wealth === 'rich' ? pickW(seed, 'ver', [['v_wrap', 2], ['v_front', 2], ['v_gallery', 1]]) :
   pickW(seed, 'ver', [['v_front', 3], ['v_gallery', 2]]);
  else if (F.kind === 'stilt') { if (!poor || u(seed, 'ver', 1) < .6) slots['ver.0'] = pickW(seed, 'verK', [['v_front', 2], ['v_gallery', 2]]); }
  else if (F.kind === 'clearing' && u(seed, 'ver', 1) < .3) slots['ver.0'] = 'v_front';
  else if (F.kind === 'waystation') slots['ver.0'] = 'v_front';
  else if (F.kind === 'lines') slots['ver.0'] = 'v_front';   /* the bays' doors open onto one gallery along the front, the ladder at its end */
  /* annexes: what the occupant must have first, then what the wealth adds */
  const must = [];
  const works = { ranj: 'an_resinShed', coffee: 'an_dryingFloor', sugar: 'an_boilingHouse' }[S.crop];
  if (S.guard === 'blockhouse' && F.kind !== 'blockhouse') must.push('an_watchtower');
  if (F.kind === 'lines') { must.push('an_kitchen'); if (S.labour === 'slave' && !isIn(must, 'an_watchtower')) must.push('an_watchtower'); }
  else if (F.kind === 'chapel' || F.kind === 'resinHouse') { /* no hearth: the priest and the factor eat at home */ }
  else if (!poor) must.push('an_kitchen');
  if (F.kind === 'waystation') must.push('an_stable', 'an_cistern');
  if (F.kind === 'garrison') must.push('an_cistern');
  if (F.kind === 'chapel') must.push('an_cistern');
  if (works) must.push(works);
  if (S.occupant === 'planter') must.push('an_servants');
  if (S.occupant === 'colonist' && !F.civic) must.push('an_granary');
  if (S.occupant === 'fisher' || (S.occupant === 'trader' && S.harbour)) must.push('an_boatShed');
  const extra = F.kind === 'lines' ? [['an_privy', 2]] :
   [['an_granary', isIn(must, 'an_granary') ? 0 : 2], ['an_cistern', poor ? 0 : 3], ['an_privy', 2]];
  const nAnn = F.civic ? must.length : Math.min(5, Math.max(must.length, poor ? 1 : wealth === 'middle' ? 2 : 3));
  const used = {};
  let ai = 0;
  for (const a of F.ann) {
   if (ai >= nAnn) break;
   let p = must[ai] || null;
   if (!p) {
    const m = extra.filter(e => !used[e[0]] && e[1] > 0 && isIn(PARTS[e[0]].wealth, wealth));
    if (!m.length || u(seed, 'annSkip' + a.id, 1) < .2) { ai++; continue; }
    p = pickW(seed, 'ann:' + a.id, m);
   }
   slots[a.id] = p; used[p] = true; ai++;
  }
  /* the yard */
  if (S.guard === 'stockade') { slots['yard.S.0'] = 'y_stockade'; slots['yard.N.0'] = 'y_stockade'; slots['yard.S.1'] = 'y_gate'; }
  else if (F.kind === 'lines') { if (S.labour === 'indentured') slots['yard.S.0'] = 'y_bamboo'; }
  else if (!poor && S.ground === 'laterite') { slots['yard.S.0'] = 'y_laterite'; slots['yard.S.1'] = 'y_gate'; }
  else if (!poor || u(seed, 'fence', 1) < .6) { slots['yard.S.0'] = 'y_bamboo'; if (!poor) slots['yard.S.1'] = 'y_gate'; }
  if (guarded && (S.plantation || S.occupant === 'overseer')) slots['yard.N.1'] = 'y_killZone';
  if (!poor && stone && (S.zone === 'wet' || S.zone === 'cloud') && u(seed, 'lahar', 1) < .25) slots['yard.N.2'] = 'y_lahar';
  /* dress */
  const dr = [];
  const vothic = S.occupant !== 'convert' && S.occupant !== 'labourer';
  if (S.occupant === 'convert') dr.push('dr_sunNiche', 'dr_ancestorPost');
  else if (vothic && u(seed, 'niche', 1) < .6) dr.push('dr_sunNiche');
  if (vothic && u(seed, 'mark', 1) < .5) dr.push('dr_diamondMark');
  if (F.kind === 'chapel') dr.unshift('dr_sunDisc', 'dr_bellFrame');
  if (F.kind === 'resinHouse') dr.unshift('dr_scales', 'dr_resinRack');
  if (S.crop === 'ranj' && !abandoned && u(seed, 'rack', 1) < .6) dr.push('dr_resinRack');
  if (!abandoned && u(seed, 'jars', 1) < .4) dr.push('dr_jars');
  if (!poor && !abandoned && cells.some(c => isIn(['r_tile', 'r_copper', 'r_hornedTile', 'r_hipHorned'], slots[c.id + '.roof'])) && u(seed, 'chain', 1) < .5) dr.push('dr_rainChain');
  if (S.wear !== 'sound') dr.push('dr_patch');
  if (S.harbour && wealth !== 'rich' && u(seed, 'salv', 1) < .25) dr.push('dr_salvage');
  dr.slice(0, 6).forEach((p, i) => { slots['dress.' + i] = p; });
  return slots;
 }

 /* the plan the drawer and the lot share (plain numbers): the house centred on its cells, the veranda and roof overhangs,
    the annexes round it (E, W, then a row on the N), the yard's lines; every extent in metres, origin at the cells' centre */
 const EAVE = .6, HORN_END = 1.9;   /* the horn tip: the eave of 1.2 and the curl of .6 past it */
 function roofRise(c, roof) { const p = PARTS[roof]; return p && !p.fallen && c.pitch != null ? r2((c.span / 2 + EAVE) * Math.tan(c.pitch * Math.PI / 180)) : .6; }
 /* how far the way up runs out past the veranda's edge (the drawer lays it the same): a ladder leans out a third of its
    height, an outside stair takes a 0.26 m tread for every 0.2 m of rise */
 function accessRun(H) {
  const acc = H.slots['access.0'], c = H.frame.cells.find(c => c.post > .6 || c.lower > 0);
  if (!c) return 0;
  const hgt = c.lower || c.post;
  if (acc === 'st_ladder') return r2(Math.max(.5, hgt * .35) + .1);
  if (acc === 'st_outside') return r2(Math.max(3, Math.ceil(hgt / .2)) * .26 + .1);
  return 0;
 }
 /* an annex's highest point, as drawn: the cookhouse's chimney, the boiling house's stack, the watch tower's roof */
 const LEAN = { an_boatShed: 1, an_resinShed: 1 };
 const ANN_TOP = { an_kitchen: 4.2, an_boilingHouse: 6.0, an_granary: 4.3, an_watchtower: 8.2, an_servants: 4.4, an_resinShed: 4.3,
  an_boatShed: 4.3, an_dryingFloor: 2.0, an_cistern: 1.6, an_privy: 2.4 };
 function plan(H) {
  const F = H.frame, cells = F.cells, ver = PARTS[H.slots['ver.0']];
  let x0 = Infinity, x1 = -Infinity, z0 = Infinity, z1 = -Infinity;
  for (const c of cells) { x0 = Math.min(x0, c.x); x1 = Math.max(x1, c.x + c.w); z0 = Math.min(z0, c.z); z1 = Math.max(z1, c.z + c.d); }
  const ox = -(x0 + x1) / 2, oz = -(z0 + z1) / 2, hw = (x1 - x0) / 2, hd = (z1 - z0) / 2;
  const vd = ver ? ver.depth + .35 : 0, wrap = !!(ver && ver.wrap);
  /* the house's own box: walls, veranda, eaves and horns */
  let bx0 = -hw - (wrap ? vd : 0), bx1 = hw + (wrap ? vd : 0), bz0 = -hd - (wrap ? vd : 0), bz1 = hd + vd + accessRun(H);
  /* the dress that stands in the yard (a post, a rack, jars) is drawn in a row 0.5 m before the house's front */
  if (Object.keys(H.slots).some(k => /^dress\./.test(k) && /^dr_(ancestorPost|resinRack|jars)$/.test(H.slots[k]))) bz1 += 1.0;
  let top = 0;
  for (const c of cells) {
   const roof = H.slots[c.id + '.roof'], p = PARTS[roof] || {};
   const end = p.horn ? HORN_END : EAVE, cx0 = c.x + ox, cz0 = c.z + oz;
   const ex = c.dir === 'x' ? end : EAVE, ez = c.dir === 'x' ? EAVE : end;
   bx0 = Math.min(bx0, cx0 - ex); bx1 = Math.max(bx1, cx0 + c.w + ex); bz0 = Math.min(bz0, cz0 - ez); bz1 = Math.max(bz1, cz0 + c.d + ez);
   const base = c.lower || c.post, jetty = c.use === 'tower' ? 2.0 : 0;
   /* above the rise: a finial (.7), or a horn's sweep, its tip and its diamond (2.0) */
   const rid = H.slots[c.id + '.ridge'] ? .7 : 0, hornUp = p.horn ? 2.0 : 0, fallen = p.fallen ? c.span * .45 : 0;
   top = Math.max(top, base + c.h * c.storeys + jetty + (p.fallen ? fallen : roofRise(c, roof) + Math.max(rid, hornUp)));
  }
  /* annexes */
  const ann = [];
  let nx = bx0;
  for (const a of F.ann) {
   const id = H.slots[a.id], p = PARTS[id];
   if (!p) continue;
   const g = .8;
   /* an open shed on a gable end is a lean-to against the house's wall, its roof tucked under the eave (no slit of sky
      between two roofs: the owner's note on the VC1 shots); anything else stands apart, 0.8 m past the eaves */
   const lean = LEAN[id] && (a.side === 'E' || a.side === 'W');
   const wallX = hw + (wrap ? vd : 0), hi = r2(cells[0].lower + cells[0].post + cells[0].h * cells[0].storeys - .15);
   if (lean) ann.push({ id: a.id, part: id, side: a.side, lean: true, hi, x: r3((a.side === 'E' ? 1 : -1) * (wallX + p.w / 2)), z: 0, w: p.w, d: p.d });
   else if (a.side === 'E') ann.push({ id: a.id, part: id, side: a.side, x: r3(bx1 + g + p.w / 2), z: 0, w: p.w, d: p.d });
   else if (a.side === 'W') ann.push({ id: a.id, part: id, side: a.side, x: r3(bx0 - g - p.w / 2), z: 0, w: p.w, d: p.d });
   else { ann.push({ id: a.id, part: id, x: r3(nx + p.w / 2), z: r3(bz0 - g - p.d / 2), w: p.w, d: p.d }); nx += p.w + g; }
  }
  for (const a of ann) top = Math.max(top, ANN_TOP[a.part] || 3.6);
  let ax0 = bx0, ax1 = bx1, az0 = bz0, az1 = bz1;
  for (const a of ann) { ax0 = Math.min(ax0, a.x - a.w / 2); ax1 = Math.max(ax1, a.x + a.w / 2); az0 = Math.min(az0, a.z - a.d / 2); az1 = Math.max(az1, a.z + a.d / 2); }
  /* the yard's lines, 1.2 m outside everything */
  const Y = .9, y = { x0: r3(ax0 - Y), x1: r3(ax1 + Y), z0: r3(az0 - Y), z1: r3(az1 + Y + (F.kind === 'garrison' ? 12 : 0)) };   /* the garrison's drill yard: 12 m of beaten ground inside the stockade, before the range */
  const yard = [];
  for (const k of Object.keys(H.slots).filter(k => /^yard\./.test(k)).sort()) {
   const id = H.slots[k], side = k.split('.')[1];
   if (id === 'y_killZone') continue;
   yard.push({ id: k, part: id, side });
  }
  const fenced = yard.length > 0;
  const X0 = fenced ? y.x0 : ax0, X1 = fenced ? y.x1 : ax1, Z0 = fenced ? y.z0 : az0, Z1 = fenced ? y.z1 : az1;
  return { ox: r3(ox), oz: r3(oz), house: { x0: r3(bx0), x1: r3(bx1), z0: r3(bz0), z1: r3(bz1) }, ann, yard, yardBox: y,
   box: { x0: r3(X0), x1: r3(X1), z0: r3(Z0), z1: r3(Z1) }, h: r2(top) };
 }
 function needOf(H) {
  const P = plan(H);
  return { front: WEALTH[H.wealth].front, w: r2(P.box.x1 - P.box.x0), d: r2(P.box.z1 - P.box.z0), h: P.h };
 }
 /* ---------------------------------------------------------------- one measure for drawer and interior (VC2)
    The drawn frame: the asset is centred on plan(H).box, so a cell's corner is (c.x + X, c.z + Z). A cell edge's free runs
    (an edge another cell covers is a shared wall), longest first, as [a, b] along the edge; an opening stands on the longest,
    a door a metre in from its start (or at its middle on a short one), a window at 1.3 + 1.8 n. The drawer and the interior
    both read these, so a planned door is where the drawn one is. */
 function origin(H) {
  const P = plan(H);
  return { X: r3(P.ox - (P.box.x0 + P.box.x1) / 2), Z: r3(P.oz - (P.box.z0 + P.box.z1) / 2) };
 }
 function freeRuns(H, c, ed) {
  const along = ed === 'S' || ed === 'N';
  const a0 = along ? c.x : c.z, a1 = along ? c.x + c.w : c.z + c.d, k = ed === 'S' ? c.z + c.d : ed === 'N' ? c.z : ed === 'E' ? c.x + c.w : c.x;
  let runs = [[a0, a1]];
  for (const o of H.frame.cells) {
   if (o === c) continue;
   const touch = ed === 'S' ? Math.abs(o.z - k) < EPS : ed === 'N' ? Math.abs(o.z + o.d - k) < EPS : ed === 'E' ? Math.abs(o.x - k) < EPS : Math.abs(o.x + o.w - k) < EPS;
   if (!touch) continue;
   const b0 = along ? o.x : o.z, b1 = along ? o.x + o.w : o.z + o.d, next = [];
   for (const r of runs) { if (b1 <= r[0] || b0 >= r[1]) next.push(r); else { if (b0 > r[0]) next.push([r[0], b0]); if (b1 < r[1]) next.push([b1, r[1]]); } }
   runs = next;
  }
  runs.sort((p, q) => (q[1] - q[0]) - (p[1] - p[0]) || p[0] - q[0]);
  return runs;
 }
 const OPENING = /^(c\d+)\.([NSEW])\.(g?)(\d+)$/;
 /* an opening's place: its cell, edge, distance t along the edge from the cell's corner, and the point on the wall's outer face
    in the drawn frame (null where the edge has no free run) */
 function openingAt(H, key, O) {
  const m = OPENING.exec(key);
  if (!m) return null;
  const c = H.frame.cells.find(x => x.id === m[1]), ed = m[2], ground = m[3] === 'g', n = +m[4], run = freeRuns(H, c, ed)[0];
  if (!run) return null;
  const along = ed === 'S' || ed === 'N', start = run[0] - (along ? c.x : c.z), L = run[1] - run[0];
  const door = PARTS[H.slots[key]] && PARTS[H.slots[key]].slot === 'door';
  const t = r3(door ? start + Math.min(L / 2, 1.0) : start + 1.3 + n * 1.8);
  O = O || origin(H);
  const X0 = c.x + O.X, Z0 = c.z + O.Z;
  const at = ed === 'S' ? [X0 + t, Z0 + c.d] : ed === 'N' ? [X0 + t, Z0] : ed === 'E' ? [X0 + c.w, Z0 + t] : [X0, Z0 + t];
  return { cell: c, ed, t, n, ground, door, at: [r3(at[0]), r3(at[1])] };
 }

 /* ---------------------------------------------------------------- the interior (VC2): a kits/interiors set item from the record
    Bodies: the main row (the cells that share a depth and a floor, side by side) is one body, so the planner cuts its rooms and
    runs its stair; a blockhouse's tower and a planter's service range and store are bodies of their own, each with its door.
    A stone house's body stands on the ground: its first level is the stone storey (stores, kitchen, the planter's hall and
    office), the living storey above it, reached by the planner's own stair. A house on piles stands on its deck (y = the posts'
    height): its door is the living storey's, up the ladder or the outside stair. The tower's timber fighting storey and the
    roof spaces are not planned (the notes say so). An upper door off a veranda (an outside stair's end) is listed with to:
    'balcony' for core/walk, as Xanadu's balconies are; the planner does not read it. */
 const IXW = { poor: .2, middle: .5, rich: .8 }, IX_WALL = { stone: .4, timber: .2 }, IX_SLAB = .2;
 /* how many rooms a storey of this inner size takes: the planner cuts across the longer side, never under 2.2 m, and a storey
    with a stair gives up about 2.2 m of it (the flight and its landing's clearance) */
 const roomsFit = (L, stair) => Math.max(1, Math.floor((L - (stair ? 2.2 : 0)) / 2.6));
 function programOf(H, body, cells, inner) {
  const F = H.frame, w = H.wealth, stone = cells[0].lower > 0, n = cells.length, use = cells.map(c => c.use);
  const L = Math.max(inner.w, inner.d), two = stone || cells[0].storeys > 1, fit = list => list.slice(0, roomsFit(L, two));
  if (body === 'tower') return inner.levels === 1 ? [['store']] : [['store']].concat(Array.from({ length: inner.levels - 1 }, (_, i) => [i ? 'barracks' : 'store']));
  if (body === 'wing') return [[cells[0].use === 'service' ? 'kitchen' : 'store']];
  if (F.civic) {
   /* the civic plans: a chapel's nave is one room for the rite, its sacristy a store; the rest by their trade */
   const one = cells[0].storeys === 0;
   if (F.kind === 'chapel') return [[cells[0].use === 'nave' ? 'shrine' : 'store']];
   if (F.kind === 'resinHouse') return one ? [['store']] : [fit(['workshop', 'store']), fit(['study', 'store'])];
   if (F.kind === 'garrison') return [fit(['hall', 'store']), fit(['barracks', 'barracks'])];
   if (F.kind === 'waystation') return [fit(['tavern', 'kitchen', 'store']), fit(['bedroom', 'bedroom', 'bedroom'])];
  }
  if (F.kind === 'lines') return [Array.from({ length: Math.min(roomsFit(L, false), Math.max(1, Math.round(n / 2))) }, () => 'dormitory')];
  let living;
  if (w === 'poor') living = n >= 3 ? ['living', 'bedroom', 'store'] : ['living', 'bedroom'];
  else if (w === 'middle') living = n >= 3 ? ['living', 'bedroom', 'bedroom'] : ['living', 'bedroom'];
  else living = n >= 4 ? ['living', 'bedroom', 'bedroom', 'study'] : n >= 3 ? ['living', 'bedroom', 'bedroom'] : ['living', 'bedroom'];
  living = fit(living);
  if (living.length < 2) living = ['cottage'];   /* one room: a home in one room, bed and hearth together */
  if (!stone) return [living];
  let ground;
  if (F.kind === 'planter') ground = ['hall', 'study', 'store'];
  else if (use.indexOf('shop') >= 0) ground = ['shop', 'store'];
  else ground = n >= 3 ? ['store', 'kitchen', 'store'] : ['store', 'kitchen'];
  return [fit(ground), living];
 }
 /* one step down a storey's list: step 1 drops its last room, step 2 keeps one; a home's storey that ends with one room
    is a cottage */
 function degrade(L, step) {
  if (!step || L.length <= 1) return L.slice();
  const keep = step === 1 ? L.length - 1 : 1, home = L.some(k => k === 'living' || k === 'bedroom' || k === 'cottage');
  const out = L.slice(0, keep);
  return home && out.length === 1 ? ['cottage'] : out;
 }
 /* the walled annexes are rooms of their own (the as-built pass found the cookhouse a solid block): a cookhouse, the
    servants' range and the boiling house, each one room on the ground, its door on its south face (a range behind the
    house opens toward the house: its north face stood 0.9 m from the lot's fence). ANNEX_ROOM: the room's kind and the annex's wall height */
 const ANNEX_ROOM = { an_kitchen: ['kitchen', 2.6], an_servants: ['dormitory', 2.6], an_boilingHouse: ['workshop', 2.6] };
 function annexDoor(H, a, O) {
  const P = plan(H);
  O = O || origin(H);
  const dx = O.X - P.ox, dz = O.Z - P.oz, ed = 'S';
  const cx = a.x + dx, cz = a.z + dz;
  return { ed, at: [r3(cx), r3(cz + (ed === 'S' ? a.d / 2 : -a.d / 2))], cx: r3(cx), cz: r3(cz) };
 }
 function interior(H) {
  const F = H.frame, O = origin(H), cells = F.cells, t = H.wealth;
  const solo = c => c.use === 'tower' || (F.kind === 'planter' && (c.use === 'service' || c.use === 'store'));
  /* the main rows: runs of cells side by side along x that share z, depth and floor */
  const groups = [], seen = new Set();
  for (const c of cells.slice().sort((a, b) => a.z - b.z || a.x - b.x)) {
   if (seen.has(c.id)) continue;
   seen.add(c.id);
   if (solo(c)) { groups.push({ kind: c.use === 'tower' ? 'tower' : 'wing', cells: [c] }); continue; }
   const g = [c];
   for (;;) {
    const last = g[g.length - 1], nx = cells.find(o => !seen.has(o.id) && !solo(o) && Math.abs(o.x - (last.x + last.w)) < EPS &&
     Math.abs(o.z - c.z) < EPS && Math.abs(o.d - c.d) < EPS && o.lower === c.lower && o.post === c.post && o.storeys === c.storeys);
    if (!nx) break;
    seen.add(nx.id); g.push(nx);
   }
   groups.push({ kind: 'house', cells: g });
  }
  const bodies = [], balconies = [];
  let gi = 0;
  for (const G of groups) {
   const cs = G.cells, c0 = cs[0], stone = c0.lower > 0;
   const x0 = Math.min.apply(null, cs.map(c => c.x)) + O.X, x1 = Math.max.apply(null, cs.map(c => c.x + c.w)) + O.X;
   const z0 = c0.z + O.Z, z1 = c0.z + c0.d + O.Z;
   const wallT = stone ? IX_WALL.stone : IX_WALL.timber, inner = { w: r2(x1 - x0 - 2 * wallT), d: r2(z1 - z0 - 2 * wallT) };
   let levels = stone ? [{ h: r2(c0.lower - IX_SLAB) }].concat(Array.from({ length: c0.storeys }, () => ({ h: r2(c0.h - IX_SLAB) }))) :
    Array.from({ length: c0.storeys }, () => ({ h: r2(c0.h - IX_SLAB) }));
   /* a service range is one tall room open to its rafters (a cookhouse lets its smoke out through the thatch); a tower too narrow
      for the planner's ladder (3 m with its landings) plans its ground storey only, the trap ladder above it left to the notes */
   if (G.kind === 'wing') levels = [{ h: r2(c0.lower + c0.h * c0.storeys - IX_SLAB) }];
   if (G.kind === 'tower' && Math.max(inner.w, inner.d) < 3.1) levels = levels.slice(0, 1);
   inner.levels = levels.length;
   const doors = [];
   for (const k of Object.keys(H.slots).sort()) {
    const m = OPENING.exec(k);
    if (!m || cs.every(c => c.id !== m[1])) continue;
    const q = openingAt(H, k, O);
    if (!q || !q.door) continue;
    const lower = stone ? q.ground : true;
    if (lower) doors.push({ at: q.at, w: .95, id: H.id + '.' + k });
    else balconies.push({ slot: k, body: G.kind + gi, level: 1, at: q.at, w: .95, to: 'balcony', y: r3(c0.lower) });
   }
   const id = G.kind === 'house' ? (gi ? 'house' + gi : 'house') : G.kind + '.' + c0.id;
   bodies.push({ id, poly: rect(r2(x1 - x0), r2(z1 - z0), r3((x0 + x1) / 2), r3((z0 + z1) / 2)), y: stone ? 0 : r2(c0.post), levels,
    wall: wallT, slab: IX_SLAB, roof: 'gable', inset: false, doors, program: programOf(H, G.kind, cs, inner),
    windows: G.kind !== 'tower', cells: cs.map(c => c.id) });
   if (G.kind === 'house') gi++;
  }
  for (const a of plan(H).ann) {
   const R = ANNEX_ROOM[a.part];
   if (!R || a.lean) continue;
   const q = annexDoor(H, a, O);
   bodies.push({ id: 'annex.' + a.id.replace(/^ann\./, ''), poly: rect(r2(a.w), r2(a.d), q.cx, q.cz), y: 0, levels: [{ h: r2(R[1] - IX_SLAB) }],
    wall: IX_WALL.timber, slab: IX_SLAB, roof: 'gable', inset: false, doors: [{ at: q.at, w: .95, id: H.id + '.' + a.id }], program: [[R[0]]],
    windows: false, cells: [], annex: a.part });
  }
  const item = { key: E.keyOf(H), set: 'voth-colony', name: 'Throne colony house, ' + H.wealth + ' (' + F.kind + ')', culture: 'voth', wealth: IXW[t],
   types: [F.civic ? { chapel: 'temple', garrison: 'barracks', resinHouse: 'workshop', waystation: 'tavern' }[F.civic] : F.kind === 'lines' ? 'barracks' : 'single-family dwelling'],
   residence: F.kind !== 'lines' && !F.civic, units: 1, lot: [H.lot.w, H.lot.d], bodies, rooms: [],
   house: H.id, balconies };
  /* the programme a body's storeys can hold is the planner's to say: try the full one, then one room fewer a storey, then
     one room a storey (a cottage upstairs), and keep the first the fit hook accepts (VCMOD.setFit: a page or a test with the
     interiors core sets it; with no hook the full programme stands, as Xanadu's record does) */
  const full = bodies.map(b => b.program);
  for (let step = 0; step < 3; step++) {
   bodies.forEach((b, i) => { b.program = full[i].map(L => degrade(L, step)); });
   if (E.fits(item)) break;
  }
  const kinds = bodies.reduce((a, b) => a.concat.apply(a, b.program), []);
  const narrowTower = bodies.some(b => /^tower/.test(b.id) && b.levels.length === 1);
  const lines = F.kind === 'lines';
  item.kinds = kinds;
  item.note = 'made from the record (VCMOD.interior): ' + F.kind + ', ' + cells.length + ' cells; roof spaces' + (F.kind === 'blockhouse' ? ' and the tower\'s fighting storey' : '') + ' not planned' +
   (narrowTower ? '; the tower is too narrow for a planned ladder: its upper storeys are reached by a trap ladder, not planned' : '');
  return item;

 }
 function extraTris(H) {
  let t = 0;
  for (const c of H.frame.cells) t += 90 * c.storeys + (c.lower > 0 ? 80 : 0);
  if (H.frame.tower) t += 260;
  return t;
 }

 const isOpening = sl => /^c\d+\.[NSEW]\.g?\d+$/.test(sl);
 const isGround = sl => /\.g\d+$/.test(sl);
 const cellOf = (H, id) => H.frame.cells.find(c => c.id === id);
 const has = (H, p) => Object.keys(H.slots).some(k => H.slots[k] === p);
 const slotType = sl => /\.lower$/.test(sl) ? 'lower' : /\.posts$/.test(sl) ? 'posts' : /\.upper$/.test(sl) ? 'upper' : /\.roof$/.test(sl) ? 'roof' :
  /\.ridge$/.test(sl) ? 'ridge' : /^access\./.test(sl) ? 'access' : /^ver\./.test(sl) ? 'veranda' : /^ann\./.test(sl) ? 'annex' :
  /^yard\./.test(sl) ? 'yard' : /^dress\./.test(sl) ? 'dress' : isOpening(sl) ? 'opening' : null;
 const capOf = H => H.frame.kind === 'lines' ? CAP_LINES : H.frame.civic ? CAP_CIVIC : CAP[H.wealth];
 const RULES = {
  'within triangle cap': H => H.tris <= capOf(H) ? [] : [H.tris + ' > ' + capOf(H)],
  'fits on lot': H => {
   const b = [];
   if (H.need.w > H.lot.w + .01) b.push('width ' + H.need.w + ' > ' + H.lot.w);
   if (H.need.d + H.need.front > H.lot.d + .01) b.push('depth ' + H.need.d + ' + front ' + H.need.front + ' > ' + H.lot.d);
   return b;
  },
  'wealth-legal parts in the right slots': H => {
   const b = [];
   for (const sl in H.slots) {
    const id = H.slots[sl], p = PARTS[id];
    if (!p) { b.push(sl + ': unknown part ' + id); continue; }
    if (!isIn(p.wealth, H.wealth)) b.push(sl + ': ' + id + ' not for ' + H.wealth);
    const want = slotType(sl);
    if (want === 'opening') {
     if (p.slot !== 'door' && p.slot !== 'window') b.push(sl + ': ' + id + ' is a ' + p.slot + ' part');
     else if (p.slot === 'window' && !!p.ground !== isGround(sl)) b.push(sl + ': ' + id + (p.ground ? ' is a ground-storey window' : ' is a living-storey window'));
    } else if (want !== p.slot) b.push(sl + ': ' + id + ' is a ' + p.slot + ' part');
   }
   return b;
  },
  'cells on the module': H => {
   const b = [];
   for (const c of H.frame.cells) for (const k of ['len', 'span']) {
    const q = c[k] / MOD;
    if (Math.abs(q - Math.round(q)) > 1e-6) b.push(c.id + ' ' + k + ' ' + c[k] + ' off the 0.6 m module');
   }
   return b;
  },
  'no roofed span over 4.8 m, 3.6 m in the cloud belt': H => {
   const b = [], max = H.style.zone === 'cloud' ? MAXSPAN_CLOUD : MAXSPAN;
   for (const c of H.frame.cells) if (c.span > max + EPS) b.push(c.id + ' spans ' + c.span + ' m in ' + H.style.zone);
   return b;
  },
  'no flat roofs; pitch within the zone band': H => {
   const b = [], band = PITCH[H.style.zone];
   for (const c of H.frame.cells) {
    const r = PARTS[H.slots[c.id + '.roof']];
    if (!r) { b.push(c.id + ' has no roof'); continue; }
    if (r.fallen) continue;
    if (c.pitch == null || c.pitch < 30) { b.push(c.id + ': pitch ' + c.pitch + ' (flat)'); continue; }
    if (r.shed) { if (c.pitch < r.pitch[0] || c.pitch > r.pitch[1]) b.push(c.id + ': lean-to at ' + c.pitch); continue; }
    if (c.pitch < band[0] || c.pitch > band[1]) b.push(c.id + ': ' + c.pitch + ' deg outside ' + band.join('-') + ' in ' + H.style.zone);
    if (c.pitch < r.pitch[0] || c.pitch > r.pitch[1]) b.push(c.id + ': ' + H.slots[c.id + '.roof'] + ' at ' + c.pitch + ' deg');
   }
   return b;
  },
  'stone ground storeys on stone houses, posts on the rest': H => {
   const b = [], stone = isIn(STONE_FRAMES, H.frame.kind);
   for (const c of H.frame.cells) {
    const lw = H.slots[c.id + '.lower'], ps = H.slots[c.id + '.posts'];
    if (stone && !lw) b.push(c.id + ': no stone ground storey on a ' + H.frame.kind);
    if (!stone && lw) b.push(c.id + ': a stone ground storey on a ' + H.frame.kind);
    if (!stone && !ps) b.push(c.id + ': no posts on a ' + H.frame.kind);
    if (ps === 'p_arcade' && (H.frame.kind !== 'planter' || !lw)) b.push(c.id + ': an arcade off a planter\'s stone basement');
    if ((c.lower > 0) !== !!lw) b.push(c.id + ': lower ' + c.lower + ' m against ' + lw);
   }
   return b;
  },
  'a cookhouse apart on every house of middle wealth and up, and the lines': H =>
   (H.wealth !== 'poor' || H.frame.kind === 'lines') && H.frame.kind !== 'chapel' && H.frame.kind !== 'resinHouse' && !has(H, 'an_kitchen') ? ['no cookhouse'] : [],
  'civic parts on civic buildings only, and each its own': H => {
   const b = [], k = H.frame.kind;
   for (const sl in H.slots) { const p = PARTS[H.slots[sl]]; if (p && p.civic && !H.frame.civic) b.push(sl + ': ' + H.slots[sl] + ' on a ' + k); }
   if (k === 'chapel' && !(has(H, 'dr_sunDisc') && has(H, 'dr_bellFrame'))) b.push('a chapel without its disc and bell');
   if (k === 'waystation' && !has(H, 'an_stable')) b.push('a waystation without a stable');
   if (k === 'resinHouse' && !has(H, 'dr_scales')) b.push('a resin house without the crown\'s scales');
   if (k === 'garrison' && H.style.guard !== 'stockade') b.push('a garrison outside a stockade');
   return b;
  },
  'horns on middle and rich houses of blend 0.4 and over; prestige parts on the rich': H => {
   const b = [];
   for (const sl in H.slots) {
    const p = PARTS[H.slots[sl]];
    if (!p) continue;
    if (p.horn && (H.wealth === 'poor' || H.style.blend < .4 - EPS)) b.push(sl + ': ' + H.slots[sl] + ' on a ' + H.wealth + ' house of blend ' + H.style.blend);
    if ((p.carve || p.gilt || p.glass || H.slots[sl] === 'd_arched') && H.wealth !== 'rich') b.push(sl + ': ' + H.slots[sl] + ' on ' + H.wealth);
   }
   return b;
  },
  'the crop decides the works': H => {
   const b = [], want = { ranj: 'an_resinShed', coffee: 'an_dryingFloor', sugar: 'an_boilingHouse' }[H.style.crop];
   for (const sl in H.slots) {
    const p = PARTS[H.slots[sl]];
    if (p && p.works && p.works !== H.style.crop) b.push(sl + ': ' + H.slots[sl] + ' on a ' + H.style.crop + ' house');
   }
   if (want && !has(H, want)) b.push(H.style.crop + ' without ' + want);
   if (H.style.state === 'converted' && H.style.crop !== 'coffee' && H.style.crop !== 'sugar') b.push('converted to ' + H.style.crop);
   return b;
  },
  'the state shows': H => {
   const S = H.style, b = [], cells = H.frame.cells;
   const fallen = cells.filter(c => H.slots[c.id + '.roof'] === 'r_fallen').length;
   const gone = Object.keys(H.slots).filter(k => H.slots[k] === 'd_gone');
   if (S.state === 'abandoned') {
    if (S.wear !== 'mouldering') b.push('abandoned but ' + S.wear);
    if (fallen < Math.max(1, Math.floor(cells.length / 2))) b.push(fallen + ' fallen roofs of ' + cells.length);
    for (const sl in H.slots) if (isOpening(sl) && PARTS[H.slots[sl]].slot === 'door' && H.slots[sl] !== 'd_gone') b.push(sl + ': a door left on an abandoned house');
   } else {
    if (fallen) b.push(fallen + ' fallen roofs on a ' + S.state + ' house');
    if (gone.length) b.push(gone.join(',') + ': empty doorways on a ' + S.state + ' house');
   }
   if (S.state === 'failing' && (S.wear !== 'patched' || !has(H, 'dr_patch'))) b.push('failing without the patching');
   return b;
  },
  'guarded where it must be': H => {
   const S = H.style, b = [];
   if (H.frame.kind === 'blockhouse' && S.guard !== 'blockhouse') b.push('a blockhouse guarded as ' + S.guard);
   if (S.occupant === 'overseer' && S.guard === 'none') b.push('an unguarded overseer');
   if (S.guard === 'stockade' && H.slots['yard.S.0'] !== 'y_stockade') b.push('stockade guard without a stockade');
   if (S.guard === 'blockhouse' && H.frame.kind !== 'blockhouse' && !has(H, 'an_watchtower')) b.push('blockhouse guard without a tower');
   if (S.guard !== 'none' && (S.plantation || S.occupant === 'overseer') && H.slots['yard.N.1'] !== 'y_killZone') b.push('no kill zone');
   return b;
  },
  'no opening under 2 m on a guarded house but the barred door': H => {
   const b = [];
   if (H.style.guard === 'none') return b;
   for (const sl in H.slots) {
    if (!isOpening(sl)) continue;
    const p = PARTS[H.slots[sl]], c = cellOf(H, sl.split('.')[0]);
    if (!c || H.slots[sl] === 'win_blank') continue;
    const base = isGround(sl) ? 0 : (c.lower || c.post);
    if (p.slot === 'door') { if (base < 2 && H.slots[sl] !== 'd_barred' && H.slots[sl] !== 'd_gone') b.push(sl + ': ' + H.slots[sl] + ' at ' + base + ' m'); continue; }
    if (base + p.sill < 2 - EPS) b.push(sl + ': ' + H.slots[sl] + ' at ' + r2(base + p.sill) + ' m');
   }
   return b;
  },
  'slave lines in a stockade with a tower in sight': H => {
   if (H.frame.kind !== 'lines' || H.style.labour !== 'slave') return [];
   const b = [];
   if (H.slots['yard.S.0'] !== 'y_stockade') b.push('slave lines without a stockade');
   if (!has(H, 'an_watchtower')) b.push('slave lines without a watch tower');
   return b;
  },
  'ship salvage near a harbour, one at most': H => {
   const n = Object.keys(H.slots).filter(k => PARTS[H.slots[k]] && PARTS[H.slots[k]].salvage).length;
   const b = [];
   if (n && !H.style.harbour) b.push('salvage away from a harbour');
   if (n > 1) b.push(n + ' salvage parts');
   return b;
  },
  'the living storey is reached': H => {
   const a = H.slots['access.0'], k = H.frame.kind, stone = isIn(STONE_FRAMES, k), b = [];
   if (!a) return ['no access'];
   if (!stone && a !== 'st_ladder' && a !== 'st_outside') b.push(a + ' on a ' + k);
   if (stone && H.style.guard !== 'none' && a !== 'st_inner' && a !== 'st_trap') b.push(a + ' on a guarded ' + k);
   return b;
  },
  'roof life on the veranda': H => {
   const v = H.slots['ver.0'], k = H.frame.kind;
   if (k === 'planter' && v !== 'v_wrap') return ['a planter\'s house without its wrap-round veranda'];
   if (H.wealth !== 'poor' && k !== 'blockhouse' && !(H.frame.civic && k !== 'waystation') && !v) return ['a ' + H.wealth + ' ' + k + ' without a veranda or gallery'];
   return [];
  },
  'converts keep both shrines; ancestor posts only theirs': H => {
   const b = [], conv = H.style.occupant === 'convert';
   if (conv && !(has(H, 'dr_sunNiche') && has(H, 'dr_ancestorPost'))) b.push('a convert without both shrines');
   if (!conv && has(H, 'dr_ancestorPost')) b.push('an ancestor post on a ' + H.style.occupant + '\'s house');
   return b;
  },
  'living-storey walls suit the zone': H => {
   const b = [];
   for (const c of H.frame.cells) {
    const w = H.slots[c.id + '.upper'];
    if (!w) { if (c.storeys !== 0) b.push(c.id + ' has no living-storey wall'); continue; }
    if (c.storeys === 0) { b.push(c.id + ': a living-storey wall on a one-storey cell'); continue; }
    if (w === 'uw_stone' && H.style.zone !== 'cloud' && c.use !== 'tower' && H.frame.kind !== 'resinHouse') b.push(c.id + ': stone to the eaves outside the cloud belt');
    if (H.style.zone === 'cloud' && isIn(['uw_mat', 'uw_bamboo', 'uw_shutter'], w)) b.push(c.id + ': ' + w + ' in the cloud belt');
    if (c.use === 'tower' && w !== 'uw_stone') b.push(c.id + ': a timber tower');
   }
   return b;
  },
  'openings on free edges': H => {
   const b = [];
   for (const sl in H.slots) {
    if (!isOpening(sl)) continue;
    const [c, ed, n0] = sl.split('.'), n = +String(n0).replace('g', '');
    const e = H.frame.edges[c] && H.frame.edges[c][ed];
    if (!e) { b.push(sl + ': no edge'); continue; }
    const p = PARTS[H.slots[sl]];
    if (p.slot === 'door' && e.free < 1.2 - EPS) b.push(sl + ': door on ' + e.free + ' m of free edge');
    if (p.slot === 'window' && (n + 1) * 1.8 > e.free + .3 + EPS) b.push(sl + ': window ' + n + ' past ' + e.free + ' m of free edge');
    if (isGround(sl) && !(cellOf(H, c).lower > 0)) b.push(sl + ': a ground-storey opening with no ground storey');
   }
   return b;
  },
  'windows fit under the eaves': H => {
   const b = [];
   for (const sl in H.slots) {
    if (!isOpening(sl)) continue;
    const p = PARTS[H.slots[sl]];
    if (p.slot !== 'window' || p.sill == null) continue;
    const c = cellOf(H, sl.split('.')[0]), top = isGround(sl) ? c.lower : c.h * c.storeys;
    if (p.sill + .3 > top + EPS) b.push(sl + ': sill ' + p.sill + ' under a ' + top + ' m wall');
   }
   return b;
  },
  'purple only on the rich': H => H.wealth !== 'rich' && (H.style.wash === 'purple' || H.style.trim === 'purple') ? ['purple on ' + H.wealth] : [],
  'occupant must-haves': H => {
   const S = H.style, b = [];
   if (S.occupant === 'planter' && !has(H, 'an_servants')) b.push('a planter without a servants\' range');
   if (S.occupant === 'colonist' && !H.frame.civic && !has(H, 'an_granary')) b.push('a colonist without a granary');
   if ((S.occupant === 'fisher' || (S.occupant === 'trader' && S.harbour)) && !has(H, 'an_boatShed')) b.push(S.occupant + ' without a boat shed');
   if (S.occupant === 'labourer' && H.frame.kind !== 'lines') b.push('a labourer outside the lines');
   if (H.frame.kind === 'lines' && S.occupant !== 'labourer') b.push('lines for a ' + S.occupant);
   return b;
  },
  'zero electric light': H => {
   const b = [];
   if (H.style.lit) b.push('style.lit');
   for (const sl in H.slots) { const p = PARTS[H.slots[sl]]; if (p && p.lit) b.push(sl); }
   return b;
  }
 };

 function signature(H) {
  const S = H.style, ks = Object.keys(H.slots).sort();
  return [H.wealth, H.frame.kind, S.occupant, S.zone, S.ground, S.blend, S.state, S.crop, S.labour || '-', S.guard, S.harbour ? 'harbour' : 'inland', S.wash, S.trim].join('/') + '|' +
   H.frame.cells.map(c => c.id + ':' + c.len + 'x' + c.span + '@' + c.pitch).join(',') + '|' + ks.map(k => k + '=' + H.slots[k]).join(',');
 }

 const E = KMH.create({
  name: 'VCMOD', kitId: 'voth-colony', idPrefix: 'vc-', defaultWealth: 'middle',
  parts: PARTS, wealth: WEALTH, cap: CAP, frameTris: { poor: 0, middle: 0, rich: 0 },
  frameOf, styleOf, fill, needOf, extraTris, rules: RULES, signature
 });
 E.OCCUPANTS = OCCUPANTS; E.ZONES = ZONES; E.GROUNDS = GROUNDS; E.STATES = STATES; E.CROPS = CROPS; E.LABOURS = LABOURS;
 E.CIVIC = CIVIC; E.CAP_CIVIC = CAP_CIVIC; E.FRAMES = FRAMES; E.FRAME_WEALTH = FRAME_WEALTH; E.OCC_WEALTH = OCC_WEALTH; E.CAP_LINES = CAP_LINES;
 E.pitchBand = zone => PITCH[zone].slice();
 E.guardTarget = zone => GUARD_P[zone];
 E.WALL_T = {};
 for (const k in PARTS) if (PARTS[k].t != null) E.WALL_T[k] = PARTS[k].t;
 E.edgesOf = edges;
 E.plan = plan;
 E.roofRise = roofRise;
 E.accessRun = accessRun;
 E.origin = origin; E.freeRuns = freeRuns; E.openingAt = openingAt; E.interior = interior; E.annexDoor = annexDoor; E.ANNEX_ROOM = ANNEX_ROOM;
 E.EAVE = EAVE;
 /* a house's stable key: its wealth, seed and every option that made it (door ids, REG notes, the interior's key) */
 E.keyOf = H => 'vc_' + H.wealth + '@' + H.seed + ':' + [H.style.occupant, H.style.zone, H.style.ground, H.style.blend, H.style.state,
  H.style.crop, H.style.labour || '-', H.style.harbour ? 1 : 0, H.frame.kind === 'lines' ? H.frame.cells.length : 0].join(',') + (H.frame.civic ? ':' + H.frame.civic : '');
 return E;
})();
if (typeof module !== 'undefined') module.exports = VCMOD;
