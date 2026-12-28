// What people walk on round the Kettle and inside Da-wò-hò, as plain records (the owner, 2026-12-25: "path on the beach" to the
// boom's two winch towers). bake_bp.js lays them into the town: the ways the sim walks and the plan shows, and extras.shore, the
// masonry godot/battered_port/bp_shore.gd draws under them. What is walked on is drawn: a lane is a strip on the ground
// (bp_town.gd build_streets); a way of class `walk` is built, its floor's height at every point in `ys`.
//   shore lanes   cove:way:2 re-laid along the beach to the vault's mouth (core/city's own line climbed 61 m of crater wall and
//                 dipped under the sea), then on from the vault's south beach to the west jaw; a third one round the east shore;
//                 two from the service way behind the quay's sheds down to the quay front, which nothing joined
//   boom walks    a causeway over each spit's neck, then a stair on two arches out to the winch tower's door, 20.1 m up
//   the vault     the quay round the basin (north beach, wharf, silk vault, barracks, alabaster vault, a postern to the south
//                 beach) in place of the straight passage over open water, and its branch to the alecap cellar's door
//   the quay      gangways from the street onto the three coaster quays, whose decks stand 2 to 3 m over the ground round them;
//                 steps up to the platforms of Hoists 1 and 4, and over the bank before their feet; each hoist's ways on foot to
//                 the streets, from its platform, its foot and its head
// Heights are metres above the sea; the ground under them is BP_SITE's (Godot draws it on 4 m cells: the lines were fitted to that).
'use strict';
const r2 = v => Math.round(v * 100) / 100, r4 = v => Math.round(v * 1e4) / 1e4;

/* ---------------------------------------------------------------- the boom's winch towers */
/* 45-bp-city-steps.js lays them at x -62 and 62 with their doors to the harbour's sides. The west one's corner stood in the crater
   wall there, so Godot seated it on the cliff 70 m up: at x -57 its whole foot is clear of the wall. Both turn their doors
   down the stair that comes up to them. */
const DOOR_Y = 20.1;           // et_wall_tower's sill: 1.6 m over its seat at 18.5
const BASE = 4.97;             // its stone base's half depth: the stair's landing meets it there
const RISERS = 29, TREAD = 0.28, LANDING = 1.3, TOP = 7.6;   // three flights of 29, two landings between, the top landing out to 7.6 m
const TOWERS = [
  {lot: 'cove:12', id: 'boom_west', side: 'West', x: -57, z: 392, foot: [-59.8, 357.6], footY: 5.1, bed: -18,
    causeway: [[-62.4, 346.5, 3.85], [-61.2, 349.4, 4.6], [-60.2, 353.2, 5.1]]},
  {lot: 'cove:13', id: 'boom_east', side: 'East', x: 62, z: 392, foot: [59.8, 357.0], footY: 4.8, bed: -29,
    causeway: [[63.3, 346.0, 4.0], [61.8, 348.7, 4.4], [60.5, 352.5, 4.8]]},
];
/* the stair of a tower: [s, y] along its axis from the tower's middle out to its foot */
function stairProfile(T) {
  const run = RISERS * TREAD, rise = (DOOR_Y - T.footY) / 3;
  let s = TOP, y = DOOR_Y;
  const p = [[BASE, y], [s, y]];
  for (let k = 0; k < 3; k++) {
    s += run; y -= rise; p.push([r2(s), r2(y)]);
    if (k < 2) { s += LANDING; p.push([r2(s), r2(y)]); }
  }
  return p;
}
const towers = TOWERS.map(T => {
  const dx = T.foot[0] - T.x, dz = T.foot[1] - T.z, n = Math.hypot(dx, dz), dir = [dx / n, dz / n], prof = stairProfile(T);
  const at = s => [r2(T.x + dir[0] * s), r2(T.z + dir[1] * s)];
  const line = T.causeway.map(p => ({p: [p[0], p[1]], y: p[2]}));
  for (let k = prof.length - 1; k > 0; k--) line.push({p: at(prof[k][0]), y: prof[k][1]});
  line.push({p: at(BASE + 0.98), y: DOOR_Y});                      // the door point: a stride before the door
  return {lot: T.lot, x: T.x, z: T.z, ry: r4(Math.atan2(dir[0], dir[1])), doorY: DOOR_Y,
    way: {id: 'walk:' + T.id, cls: 'walk', w: 2.4, tag: T.side + ' Boom-Watch Causeway and Tower Stair', tier: 'cove', pts: line.map(q => q.p), ys: line.map(q => r2(q.y))},
    causeway: {id: 'causeway:' + T.id, w: 3.0, base: 0.5, top: 'flag', pts: T.causeway.concat([[...at(prof[prof.length - 1][0] - 0.05), T.footY]])},
    stair: {id: 'stair:' + T.id, lot: T.lot, x: T.x, z: T.z, dir: dir.map(r4), w: 2.4, wall: 0.3, parapet: 1.0, risers: RISERS, prof, bed: T.bed,
      arches: [{s0: 7.9, s1: 15.3, spring: 8.4}, {s0: 17.6, s1: 23.6, spring: 5.0}]}};
});

/* ---------------------------------------------------------------- the lanes on the beach */
const lanes = [
  /* core/city's Dark-Water Sea-Cave Towpath, its own width and class, off the quay front along the strand to the vault's mouth */
  {id: 'cove:way:2', pts: [[-141, -125], [-151.1, -112.2], [-162.7, -100.8], [-172.4, -93.5], [-192.9, -80.1], [-199.2, -75], [-205, -69.3],
    [-212.5, -59.6], [-221.5, -46], [-229.2, -31.4], [-230.2, -26.2]]},
  {id: 'shore:west', tag: 'Boom-Watch Strand Path (west)', pts: [[-247.3, 19.9], [-258.9, 54.5], [-261.6, 66.1], [-262.5, 82.1], [-261.9, 122.2], [-258.7, 141.8], [-250.4, 168.7], [-243, 187.3],
    [-230.7, 212.4], [-218, 232.9], [-204.1, 252.6], [-181.8, 275.7], [-167.2, 289.5], [-150.8, 301.1], [-133.7, 311.7], [-104.9, 326],
    [-74.9, 337.3], [-68.3, 341.3], [-62.4, 346.5]]},
  {id: 'shore:east', tag: 'Boom-Watch Strand Path (east)', pts: [[146, -125], [172.9, -95.1], [194.7, -77.6], [202.9, -69], [210.2, -59.5], [218.9, -46], [228.3, -28.4], [236.9, -10.3],
    [252.5, 35.1], [256.5, 50.4], [257.5, 70.3], [257.4, 130.4], [256.6, 142.2], [254.1, 153.8], [248.1, 172.9], [243.6, 183.9], [233.2, 205.4],
    [223.3, 222.8], [216.9, 232.8], [200.5, 255.4], [190, 267.4], [173, 284.4], [164.1, 292.4], [154.4, 299.5], [124.4, 319.4], [113.9, 325.2],
    [106.6, 328.4], [72.9, 340.4], [63.3, 346]]},
  /* the service way behind the sheds and the quay front: the cliff stair comes down on the one, the shore begins on the other */
  {id: 'cove:lane:hoist2', tag: 'Hoist 2 Foot Lane', pts: [[-44.5, -168], [-44.2, -157], [-43, -147], [-42.5, -135], [-42.5, -125]]},
  {id: 'cove:lane:hoist3', tag: 'Hoist 3 Foot Lane', pts: [[59, -168], [58.3, -157], [56.8, -147], [56.5, -135], [56.5, -125]]},
];

/* the quay front ran on from the foot of Hoist 1 (x -165) up the crater wall to 62 m, where the old towpath began: it ends at the
   hoist; the service way behind it, which did the same at both ends, where the slope steepens */
const QUAY_FRONT_WEST = -172, SERVICE_WAY = [-152, 168];

/* ---------------------------------------------------------------- the quay */
/* A hoist's platform stands out level from the bank its bed climbs, 6 to 9 m over the quay: Hoists 2 and 3 are walked onto at their
   uphill end, where the service way crosses the bed, the other two by a flight of steps from the quay front up the side of the cut
   they stand in, as high as the ground at its uphill edge, and a landing over to the platform's side */
const platformSteps = {
  hoist_1: {id: 'hoist_1:platform_steps', w: 1.8, base: 10.5, top: 'flag', pts: [[-156.2, -129.4, 11.65], [-156.5, -133.7, 13.85], [-158.5, -149.3, 20.03], [-159.4, -152.3, 20.03], [-162, -152.3, 20.03]]},
  hoist_4: {id: 'hoist_4:platform_steps', w: 1.8, base: 14, top: 'flag', pts: [[172.6, -128.2, 15.62], [172.8, -130.6, 16.9], [176.2, -146.5, 22.53], [177.3, -149.4, 22.53], [179, -149.4, 22.53]]},
};
/* on foot between a hoist and the streets: `board` from its platform, where its riders wait, with the heights; `foot` from the ground
   before it, where its crew stand, to the quay front; `head` from its head to the rim's streets, out between the rails' end and the
   winding house, 0.8 m, and round that, which stands on the line between them, or (Hoist 1) out of the cut its rails come up in by its
   east side */
const hoists = {
  hoist_1: {board: [[-163, -152.3, 20.03], ...platformSteps.hoist_1.pts.slice().reverse()],
    foot: [[-162, -138.5], [-159.7, -132.4], [-159.4, -129]], head: [[-162.4, -328.55], [-160.4, -328.2], [-160.2, -321.2], [-156.6, -320.4], [-156, -326], [-156, -340], [-155.5, -350]]},
  hoist_2: {board: [[-50.93, -159, 12.15], [-50.93, -165.8, 12.86]],
    foot: [[-48, -144], [-48, -136], [-46.5, -129]], head: []},
  hoist_3: {board: [[69.07, -159, 12.52], [69.07, -165.8, 13.98]],
    foot: [[70, -144.5], [70, -140], [72, -136], [72, -129]], head: [[68.4, -328.62], [73.4, -328.6], [73.7, -329.8], [73.7, -338]]},
  hoist_4: {board: [[180, -149.4, 22.53], ...platformSteps.hoist_4.pts.slice().reverse()],
    foot: [[181, -137.5], [175.4, -129], [174.8, -128]], head: [[182.4, -324.62], [187.4, -324.6], [187.7, -325.8], [187.9, -334]]},
};
const quayWalks = [
  {id: 'quay:gangway_west', w: 3.2, base: 3, top: 'flag', pts: [[-104, -121.6, 5.74], [-104, -116.43, 6.4]]},
  {id: 'quay:gangway_mid', w: 3.2, base: 3, top: 'flag', pts: [[18, -121.6, 5.75], [18, -116.29, 6.17]]},
  {id: 'quay:gangway_east', w: 3.2, base: 3, top: 'flag', pts: [[134, -121.4, 5.93], [134, -120.6, 5.93], [134, -116.37, 7.36]]},
  /* from the ferry landing's floor up to its jetty, which stands free in the landing's own water */
  {id: 'quay:ferry_jetty', w: 2, base: 3.5, top: 'flag', pts: [[159.62, -93.3, 3.99], [159.34, -90.7, 5.29]]},
  /* over the bank before the feet of the outer hoists, which stand in cuts */
  {id: 'hoist_1:foot_steps', w: 2.4, base: 8.5, top: 'flag', pts: [[-162, -138.5, 10.4], [-159.7, -132.6, 13.75], [-159.6, -131.7, 13.6]]},
  {id: 'hoist_4:foot_steps', w: 2.4, base: 10.5, top: 'flag', pts: [[181, -137.5, 12.65], [175.4, -129, 16.75], [174.9, -128.3, 16.45]]},
  platformSteps.hoist_1, platformSteps.hoist_4,
];

/* ---------------------------------------------------------------- the vault */
/* The quay stands at one level, a hand under the warehouses' floors (5.55) and over the shallow slab of canal water before
   their loading decks; the wharf (et_canal_landing's stone deck) lies lower, with steps between. */
const QUAY = 5.54, WHARF = 3.63, MOLE = 5.40, BED = -7.5;
const V = {cx: -285, cz: -5, rx: 70, rz: 28, bed: -7.5, crown: 18};     // (its shell is drawn 64 facets round and 10 up: bp_town.gd build_vault)
/* the back of a deck at height y, from x0 to x1 along the shell's own facets there and a hand into the rock: any further and it shows
   behind the hood, where that stands free of the hill */
function rock(x0, x1, side, y) {
  const h = (y - V.bed) / (V.crown - V.bed), row = Math.PI / 20, facet = Math.PI / 32, b = Math.floor(Math.asin(h) / row) * row;
  const f = 0.001 + Math.cos(b) + (Math.cos(b + row) - Math.cos(b)) * (h - Math.sin(b)) / (Math.sin(b + row) - Math.sin(b));
  const [a0, a1] = [x0, x1].map(x => Math.acos((x - V.cx) / (V.rx * f))), way = Math.sign(a1 - a0), at = [a0];
  for (let k = Math.round(a0 / facet + way * 0.6); (a1 - k * facet) * way > 0; k += way) at.push(k * facet);
  return [...at, a1].map(a => [r2(V.cx + V.rx * f * Math.cos(a)), r2(V.cz + side * V.rz * f * Math.sin(a))]);
}
const FRONT = -308.4, HOUSE = -311.9, WEST = -334, NORTH = -10.9;   // the barracks' forecourt: its edge, the house's face, its back and north sides
/* the quay's edge along the water, in order (its coping and bollards run on it) */
const edgeN = [[-252.8, -11], [-255.4, -11], [-262, -19.8], [-268.4, -22.2], [-277.6, -22.7], [-280.3, -20.6], [-280.3, -11.2], [-283.1, -8.4], [FRONT, -8.4]];
const edgeS = [[FRONT, 10.2], [-305.6, 12.9], [-296, 13.9], [-285, 14.2], [-276.8, 13.8], [-273.8, 11.6], [-273.8, 9.4], [-270.8, 6.4], [-253.4, 6.4], [-250.6, 7.2], [-248.7, 9.7]];
/* the postern: a passage through the vault's south wall to the beach, from a to b */
const gate = {id: 'vault:postern', a: [-249.6, 11], b: [-248.2, 16.4], y: QUAY, w: 2.4, h: 2.6, jamb: 0.9, top: 9.4, base: 1};
const gd = (() => { const dx = gate.b[0] - gate.a[0], dz = gate.b[1] - gate.a[1], n = Math.hypot(dx, dz); return [dx / n, dz / n]; })();
const gp = (p, o) => [r2(p[0] - gd[1] * o), r2(p[1] + gd[0] * o)];   // o metres to the passage's west side
const decks = [
  {id: 'vault:quay_north', y: QUAY, base: BED, top: 'flag', edge: edgeN,
    pts: [...edgeN, [HOUSE, -8.4], [HOUSE, NORTH], [WEST, NORTH], ...rock(WEST, -250.6, -1, QUAY), [-252.8, -13.8]]},
  {id: 'vault:forecourt', y: QUAY, base: BED, solid: 4.9, top: 'flag', edge: [[FRONT, -8.4], [FRONT, 10.2]],
    pts: [[FRONT, -8.4], [FRONT, 10.2], [HOUSE, 10.2], [HOUSE, -8.4]]},
  {id: 'vault:quay_south', y: QUAY, base: BED, top: 'flag', edge: edgeS,
    pts: [...edgeS, gp(gate.a, -1.2), gp(gate.b, -1.2), gp(gate.b, 1.2), [-250.3, 13.1], ...rock(-250.3, HOUSE, 1, QUAY), [HOUSE, 10.2]]},
  {id: 'vault:mole', y: MOLE, base: BED, solid: 4.9, top: 'basalt', pts: [[HOUSE, NORTH], ...rock(HOUSE, WEST, 1, MOLE), [WEST, NORTH]]},
];
/* the boats' way out: an arch under the forecourt and the barracks to the bolt-hole's mouth in the back wall */
const channel = {id: 'vault:boat_arch', x0: FRONT, x1: WEST, z0: -2.95, z1: -0.7, w: 8, spring: 2.2, crown: 4.8};
const links = [
  {id: 'vault:wharf_link', w: 2.8, base: BED, top: 'flag', pts: [[-230.2, -26.2, 3.6], [-228.2, -20.2, WHARF], [-228.2, -15.6, WHARF], [-231.4, -12.4, WHARF], [-249.2, -12.4, WHARF], [-252.8, -12.4, QUAY]]},
  {id: 'vault:beach_steps', w: 2.6, base: 0.5, top: 'flag', pts: [[...gate.b, QUAY], [-247.3, 19.9, 3.3]]},
];
/* masonry under what hung in the air: the wharf's stone deck and its wet berth (a kerb keeps that water in), steps on and off the
   warehouses' loading decks (0.56 m over the quay) */
const blocks = [
  {id: 'vault:wharf_base', mat: 'basalt', box: [-248, -11, -235.7, 1.3], y0: BED, y1: 2.4, walk: [-248, -11, -242, 1, WHARF]},
  {id: 'vault:berth_kerb_e', mat: 'basalt', box: [-236, -11, -235.7, 1.3], y0: 2.4, y1: 3.05},
  {id: 'vault:berth_kerb_n', mat: 'basalt', box: [-242, -11, -236, -10.7], y0: 2.4, y1: 3.05},
  {id: 'vault:berth_kerb_s', mat: 'basalt', box: [-242, 1, -236, 1.3], y0: 2.4, y1: 3.05},
];
for (const [k, x, z, f] of [['silk', -292, -24, 1], ['alabaster', -262, 22, -1]])
  for (const [s, v0, v1, y] of [['front_1', 11.85, 12.2, 5.92], ['front_2', 12.2, 12.5, 5.73], ['back_1', 7.6, 7.95, 5.92], ['back_2', 7.3, 7.6, 5.73]])
    blocks.push({id: 'vault:' + k + '_' + s, mat: 'tuff', box: [x - 1.5, Math.min(z + f * v0, z + f * v1), x + 1.5, Math.max(z + f * v0, z + f * v1)].map(r2), y0: 5.5, y1: y});
/* the alecap cellar is dug behind the shell's wall: its door is a framed doorway in the rock, on the quay's north side */
const doors = [{id: 'vault:cellar_door', lot: 'cove:18', x: -328, z: -18.95, back: 3.6, y: QUAY, w: 1.5, h: 2.25, jamb: 0.4, top: 0.45}];

const vaultWalk = [[-230.2, -26.2, 3.6], [-228.2, -20.2, WHARF], [-228.2, -15.6, WHARF], [-231.4, -12.4, WHARF], [-249.2, -12.4, WHARF], [-252.8, -12.4, QUAY],
  [-254.9, -12.8, QUAY], [-259.2, -19.9, QUAY], [-262.4, -23.7, QUAY], [-265.3, -25.2, QUAY], [-268.8, -24.7, QUAY], [-278.2, -24.4, QUAY], [-281.8, -21.6, QUAY], [-281.8, -11.8, QUAY], [-283.4, -10.2, QUAY],
  [-302.4, -10.2, QUAY], [-308.3, -10.2, QUAY], [-310.1, -8.4, QUAY], [-310.1, 2, QUAY], [-310.1, 11.1, QUAY], [-306.4, 14.4, QUAY], [-296.2, 15.5, QUAY],
  [-285, 15.8, QUAY], [-276, 15.4, QUAY], [-272.3, 12.4, QUAY], [-272.3, 10, QUAY], [-270.4, 8.2, QUAY], [-253.8, 8.2, QUAY], [-251.2, 8.9, QUAY],
  [...gate.a, QUAY], [...gate.b, QUAY], [-247.3, 19.9, 3.3]];
const cellarWalk = [[-302.4, -10.2, QUAY], [-302.4, -21.6, QUAY], [-310, -22.4, QUAY], [-318, -20.4, QUAY], [-326, -17.8, QUAY], [-328, -18.55, QUAY]];
const walk = (id, tag, w, L) => ({id, cls: 'walk', w, tag, tier: 'cave', pts: L.map(p => [r2(p[0]), r2(p[1])]), ys: L.map(p => r2(p[2]))});
const ways = [
  walk('tunnel:vault', 'Quay to Da-wò-hò vault passage', 2, vaultWalk),
  walk('tunnel:cellar', 'Da-wò-hò Alecap Cellar Quay', 2, cellarWalk),
];

module.exports = {towers, lanes, ways, hoists, QUAY, QUAY_FRONT_WEST, SERVICE_WAY,
  /* lots whose door is not a stride before the middle of their laid box's front: where it is, and its sill */
  doors: {'cove:12': {doorY: DOOR_Y}, 'cove:13': {doorY: DOOR_Y}, 'cove:14': {doorY: 6.1}, 'cove:15': {doorY: 6.1}, 'cove:17': {doorY: QUAY},
    'cove:18': {door: [-328, -18.55], doorY: QUAY}},
  /* extras.shore: what bp_shore.gd builds */
  shore: {decks, channel, gate, doors, blocks, walks: [...links, ...towers.map(t => t.causeway), ...quayWalks], stairs: towers.map(t => t.stair)}};
