// node settlements/battered-port/bake_bp.js [--check]: Bè-tõ-pò's town for Godot (PLAN-GODOT.md section 1, "the town").
// BP_CITY.buildPlans (src/45-bp-city-steps.js: two core/city instances, the rim D1-D5 and the cove D6-D7) on BP_SITE's closed-form
// ground (src/40-bp-cinder-site.js, the ground the Godot ground bake samples), the Unpainted Exile dress (src/48-bp-exile-dress.js)
// on every lot, written as plain records to godot/data/battered-port/battered-port-laid.json (krator-laid-town v1, as Guari's
// and Esper's): the lots (each its eternian kit piece key, district, people, dress), the ways (streets, lanes and the cliff stair
// between the benches), the fixed hero pieces (Bare-Stone Head citadel, the Seamount-Watch gong tower, the Council of Bare
// Lintels' hall), the extras (the four cliff hoists, the chain boom across the throat, the Da-wò-hò vault, the 640 m bolt-hole),
// the berths in the Kettle with the fleet (src/55-bp-hoists-fleet.js's fleetSpec, kits/ringsea keys), the quay D6, the census
// and the zones. --check makes it again and fails when the written file differs. What people walk on round the Kettle's shore and
// in the vault, and the masonry under it, is bp-shore.js's (extras.shore: godot/battered_port/bp_shore.gd draws it).
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const L = require('./bp-load.js');
const S = L.BP_SITE;
const SHORE = require('./bp-shore.js');
const OUT = path.join(L.ROOT, 'godot', 'data', 'battered-port', 'battered-port-laid.json');
const r2 = v => Math.round(v * 100) / 100, r4 = v => Math.round(v * 1e4) / 1e4;
const gy = (x, z) => r2(S.bareGround(x, z));
const notes = [];

const P = L.plans();
const DIST = {};
for (const d of S.DISTRICTS) DIST[d.id] = d;

/* ---------------------------------------------------------------- the people: each district's census (BP_SITE.DISTRICTS) over its lots */
/* weights: a dwelling-multi 3 per 100 m2 of footprint, a dwelling-single 1.6, barracks 1.2, an inn 0.6; works, stores, fields 0;
   a building site 0. A district without a dwelling (D7, the vault) spreads its people over every lot it has. Largest remainder,
   so each district's sum is its census exactly. */
function weight(l) {
  if (l.underConstruction) return 0;
  const D = L.BP_KIT_DIMS[l.key], t = (D && D.types) || [], a = l.w * l.d / 100;
  if (t.includes('dwelling-multi')) return 3 * a;
  if (t.includes('dwelling-single')) return 1.6 * a;
  if (l.key === 'et_barracks') return 1.2 * a;
  if (l.key === 'et_inn') return 0.6 * a;
  return 0;
}
function share(lots, total, wf) {
  let W = lots.map(wf), sum = W.reduce((a, b) => a + b, 0);
  if (sum <= 0) { W = lots.map(l => l.underConstruction ? 0 : l.w * l.d); sum = W.reduce((a, b) => a + b, 0); }
  const raw = W.map(w => total * w / sum), out = raw.map(Math.floor);
  let left = total - out.reduce((a, b) => a + b, 0);
  const ord = raw.map((v, i) => [v - Math.floor(v), i]).sort((a, b) => b[0] - a[0] || a[1] - b[1]);
  for (let k = 0; k < ord.length && left > 0; k++, left--) out[ord[k][1]]++;
  return out;
}
const people = {}, households = {};
for (const d of S.DISTRICTS) {
  const lots = P.lots.filter(l => l.district === d.id);
  if (!lots.length) { notes.push('district ' + d.id + ' has no lot: its ' + d.pop + ' people are not placed'); continue; }
  const p = share(lots, d.pop, weight), h = share(lots, d.households, l => weight(l));
  lots.forEach((l, i) => { people[l.id] = p[i]; households[l.id] = h[i]; });
}

/* ---------------------------------------------------------------- the dress (no mask lintel on any door) */
const dress = L.BP_EXILE.buildDressTable(P.lots);
const audit = L.BP_EXILE.auditOrthodoxy({dressList: dress.list, statuary: [], citizens: [], cyanStrips: 0});
if (!audit.ok) throw new Error('exile dress audit: ' + audit.faults.slice(0, 5).join('; '));

/* the kit: every key must be an eternian piece (the manifest, and the Godot pack when it is there) */
const GLB = L.glbKeys();
if (!GLB) notes.push('godot/data/kits/eternian.glb.json not found: keys checked against kits/kits-manifest.json only');

const kindOf = k => { const D = L.BP_KIT_DIMS[k]; return D && D.types ? D.types[0] : 'building'; };
const lots = P.lots.map(l => {
  const D = dress.byLotId[l.id];
  return {id: l.id, kind: kindOf(l.key), key: l.key, v: l.v, cls: l.cls, tier: l.tier, district: l.district, civic: l.civic,
    role: l.role !== l.key ? l.role : null, x: r2(l.x), z: r2(l.z), y: r2(l.y), ry: r4(l.ry), w: r2(l.w), d: r2(l.d), h: r2(l.h),
    drop: l.drop, people: people[l.id] ?? 0, households: households[l.id] ?? 0, vault: l.vault || undefined, movedFrom: l.movedFrom || undefined,
    interior: l.interiorId || undefined, rimFacing: l.rimFacing || undefined,
    build: l.underConstruction ? {progress: l.buildProgress} : undefined,
    dress: {mask: 'blanked', lintel: D.doorMaskMode, eyes: D.lintelEyes, plinth: D.plinthMat, mortar: D.mortarMat, roof: D.roofGlaze,
      gallery: D.seaGallery || undefined, noGold: true, noCyan: true}};
});
/* the boom's towers stand clear of the crater wall with their doors to the stairs that come up to them, and the lots whose door is
   not where the laid box puts it say where it is and how high its sill (bp-shore.js) */
const lotOf = id => { const l = lots.find(l => l.id === id); if (!l) throw new Error('bp-shore.js names ' + id + ', which is not laid'); return l; };
for (const T of SHORE.towers) {
  const l = lotOf(T.lot);
  if (l.key !== 'et_wall_tower') throw new Error('bp-shore.js: ' + T.lot + ' is ' + l.key + ', not a boom tower');
  if (l.x !== T.x || l.z !== T.z) l.movedFrom = [l.x, l.z];
  l.x = T.x; l.z = T.z; l.ry = T.ry;
}
for (const [id, D] of Object.entries(SHORE.doors)) Object.assign(lotOf(id), D);
/* the coaster quays' people live in the watch kiosk on the deck (71-et-harbour.js: 11 m to the west, its door to the front); the middle
   of the front, where a house has its door, is water */
for (const l of lots) if (l.key === 'et_quay') {
  const u = -11, v = -1.6, c = Math.cos(l.ry), n = Math.sin(l.ry);
  l.door = [r2(l.x + u * c + v * n), r2(l.z - u * n + v * c)];
}
/* a storehouse whose dock and basin reach 8.5 m further than its laid box, over the whole width of the Hoist 2 Radial Way */
{
  const l = lotOf('rim:141');
  if (l.key !== 'et_warehouse' || l.x !== -51) throw new Error('rim:141 is not the storehouse on the Hoist 2 Radial Way any more');
  l.movedFrom = [l.x, l.z];
  l.x = -43; l.y = gy(l.x, l.z);
}
/* the kit's walled terraces have no way up from field to field, nor two of its canal landings and the higher fish landing one down
   from their decks: a flight of steps for each, in the piece's own frame ([across, out to the front, up from its foot], null: on the
   ground, however far that is; godot/battered_port/bp_shore.gd draws them). A terrace's go over its dry-stone wall */
{
  const stiles = [9.75, 5.25, 0.75, -3.75].map((v, k) => ({w: 1.2, pts: [[9.4, v + 0.22, r2(0.65 + 0.9 * k)], [9.4, r2(v + 2.46), k ? r2(0.9 * k - 0.6) : null]]}));
  for (const l of lots) if (l.key === 'et_terraces') l.steps = stiles;
  for (const [id, key, steps] of [
    ['cove:5', 'et_canal_landing', [{w: 1, pts: [[6.48, -6, 1.23], [6.48, -4.8, 1.23], [6.48, -2.8, 0]]}]],
    ['cove:24', 'et_canal_landing', [{w: 1, pts: [[6.48, -6, 1.23], [6.48, -4.8, 1.23], [6.48, -2.8, 0]]}]],
    ['cove:26', 'et_fish_landing', [{w: 1.4, pts: [[5, -8, 0.4], [5, -9, null]]}]]]) {
    if (lotOf(id).key !== key) throw new Error(id + ' is not the ' + key + ' its steps are for');
    lotOf(id).steps = steps;
  }
}

/* ---------------------------------------------------------------- the ways */
const ways = [];
for (const [tier, plan] of [['rim', P.rimPlan], ['cove', P.covePlan]])
  for (const w of plan.ways) ways.push({id: tier + ':way:' + w.id, cls: w.cls, w: w.w, tag: w.tag || '', tier, pts: w.pts.map(p => [r2(p[0]), r2(p[1])])});
/* the shore's lanes and built walks (bp-shore.js): the towpath to the vault on the beach, the paths (trodden earth on the ground as it
   lies) on to the boom's towers and between the service way and the quay front, the quay round the vault's basin */
for (const {id, tag, pts} of SHORE.lanes) {
  const w = ways.find(w => w.id === id);
  if (w) w.pts = pts;
  else ways.push({id, cls: 'path', w: 3, tag, tier: 'cove', pts});
}
for (const w of SHORE.towers.map(T => T.way).concat(SHORE.ways)) ways.push(w);
{
  const q = ways.find(w => w.id === 'cove:way:0');
  q.pts = q.pts.filter(p => p[0] >= SHORE.QUAY_FRONT_WEST);
  // the service way ran on from the foot of the slope 60 m up the crater wall at either end, over the cuts of Hoists 1 and 4
  const s = ways.find(w => w.id === 'cove:way:1');
  s.pts = s.pts.filter(p => p[0] >= SHORE.SERVICE_WAY[0] && p[0] <= SHORE.SERVICE_WAY[1]);
}
/* the citadel ward's court lane, which core/city laid straight through the Hall of Lost Ships: it ends at the Mid-Rim Street from the
   north, and another goes on from there round the hall's east side, between the huts */
{
  const w = ways.find(w => w.id === 'rim:way:14');
  if (w.tag !== 'lane d1_east' || !w.pts.some(p => p[1] > -432 && p[1] < -404)) throw new Error('rim:way:14 is not the lane through the hall any more: look at rim:lane:hall');
  w.pts = w.pts.filter(p => p[1] <= -451);
  ways.push({id: 'rim:lane:hall', cls: w.cls, w: w.w, tag: 'Lane of Lost Ships', tier: 'rim', pts: [[-153.74, -365], [-153.74, -391], [-152.6, -395.6],
    [-149, -401.6], [-146.5, -408], [-145.2, -414], [-144.6, -419], [-143.2, -421.9], [-140.6, -423.6], [-138, -425.6], [-136.8, -429], [-136.3, -434], [-136.3, -451]]});
}
/* the cliff stair between the rim and the Kettle: the pedestrian graph's stair nodes (src/60-bp-sim.js buildNavGraph), read from
   its text so the two never part */
{
  const src = L.rd('settlements/battered-port/src/60-bp-sim.js'), node = {};
  const re = /addNode\('((?:rim_d2_west|stair_\w+|cove_d6_\w+))',\s*(.+?),\s*'(\w+)'\);/g;
  let m;
  while ((m = re.exec(src))) node[m[1]] = vm.runInThisContext('[' + m[2] + ']');
  const rimW = src.match(/\['rim_d2_west',\s*(-?\d+),\s*(-?\d+)\]/);
  if (rimW) node.rim_d2_west = [+rimW[1], S.bareGround(+rimW[1], +rimW[2]), +rimW[2]];
  const chain = ['rim_d2_west', 'stair_top', 'stair_mid1', 'stair_mid2', 'cove_d6_mid'];
  if (chain.every(k => node[k])) {
    const pts = chain.map(k => node[k]);
    /* the stair's last flight ran from stair_mid2 straight through the hoist-tally shed and the transit shed to the quay
       front: it comes down instead to the Hoist-Foot Service Way (cove:way:1), at the point square under stair_mid2, which
       the cove's ways carry on to the quay */
    {
      const svc = ways.find(w => w.id === 'cove:way:1');
      const a = pts[pts.length - 2];
      if (svc) {
        let best = null;
        for (const q of svc.pts) { const d = Math.hypot(q[0] - a[0], q[1] - a[2]); if (!best || d < best.d) best = {q, d}; }
        const foot = [best.q[0], gy(best.q[0], best.q[1]), best.q[1]];
        pts[pts.length - 1] = foot;
        chain[chain.length - 1] = 'stair_foot';
        notes.push('the cliff stair ends on the Hoist-Foot Service Way at ' + r2(foot[0]) + ',' + r2(foot[2]) + ' (src/60-bp-sim.js has it run on to cove_d6_mid through two sheds)');
      }
    }
    ways.push({id: 'stair:hoist2', cls: 'stair', w: 3.5, tag: 'Hoist 2 Cliff Stair (rim to Kettle quay)', tier: 'cliff', nodes: chain,
      pts: pts.map(p => [r2(p[0]), r2(p[2])]), ys: pts.map(p => r2(p[1])), ground: pts.map(p => gy(p[0], p[2]))});
  } else notes.push('the cliff stair nodes were not found in 60-bp-sim.js');
}
notes.push('the vault passage goes round by the beach and the quay in the vault (bp-shore.js); src/60-bp-sim.js has it run straight over open water from cove_d6_west to vault_d7_silk');
notes.push('the west boom tower stands at x ' + SHORE.towers[0].x + ' (45-bp-city-steps.js has it at -62, a corner in the crater wall); both towers\' doors face their stairs');
notes.push('core/city laid the court lane rim:way:14 straight through the Hall of Lost Ships (rim:5); south of the Mid-Rim Street it goes round it (rim:lane:hall)');

/* the springs' rills run on the ground: under a street they are covered, from its one side to the other. Metres along the rill, and
   where that is (godot/battered_port/bp_town.gd leaves the water out there and draws the two mouths) */
const culverts = [];
{
  const streets = ways.filter(w => !['stair', 'tunnel', 'walk'].includes(w.cls)), BESIDE = 0.6;
  const off = (x, z, w) => w.pts.slice(1).reduce((m, b, i) => {
    const a = w.pts[i], dx = b[0] - a[0], dz = b[1] - a[1], t = Math.max(0, Math.min(1, ((x - a[0]) * dx + (z - a[1]) * dz) / (dx * dx + dz * dz || 1)));
    return Math.min(m, Math.hypot(x - a[0] - dx * t, z - a[1] - dz * t));
  }, Infinity);
  for (const sp of S.SPRINGS) {
    let s = 0, from = null;
    sp.pts.slice(1).forEach((b, i) => {
      const a = sp.pts[i], len = Math.hypot(b[0] - a[0], b[1] - a[1]), n = Math.ceil(len / 0.1);
      for (let k = i ? 1 : 0; k <= n; k++) {
        const x = a[0] + (b[0] - a[0]) * k / n, z = a[1] + (b[1] - a[1]) * k / n, at = {s: r2(s + len * k / n), x: r2(x), z: r2(z)};
        const under = streets.some(w => off(x, z, w) < w.w / 2 + BESIDE);
        if (under && !from) from = at;
        if (from && (!under || (i === sp.pts.length - 2 && k === n))) {
          culverts.push({id: 'bp.culvert.' + culverts.length, rill: 'bp.rill.' + sp.id, s0: from.s, s1: at.s, a: [from.x, from.z], b: [at.x, at.z]});
          from = null;
        }
      }
      s += len;
    });
  }
}

/* ---------------------------------------------------------------- the fixed hero pieces */
const lotBy = (key, role) => lots.find(l => l.key === key && (!role || (l.role || '').indexOf(role) >= 0));
const ministry = lotBy('et_ministry'), beacon = lotBy('et_lighthouse'), cgate = lotBy('et_gate', 'Citadel Gate'), cbar = lotBy('et_barracks', 'Citadel');
const fixed = [
  {id: 'bp.citadel', kind: 'citadel', name: 'Bare-Stone Head (Bè-tõ-hè)', x: S.PLUG.x, z: S.PLUG.z, y: gy(S.PLUG.x, S.PLUG.z), yaw: 0,
    summit: S.PLUG.summitM, rCore: S.PLUG.rCore, rSkirt: S.PLUG.rSkirt, plinth: 'plinth_basalt',
    lots: [ministry, cgate, cbar].filter(Boolean).map(l => l.id), district: 'D1'},
  {id: 'bp.gongtower', kind: 'gong_tower', name: 'Seamount-Watch Beacon and Tsunami Gong-Tower', lot: beacon && beacon.id,
    x: beacon ? beacon.x : -298, z: beacon ? beacon.z : -396, y: beacon ? beacon.y : gy(-298, -396), yaw: beacon ? beacon.ry : 0.45, key: 'et_lighthouse',
    gong: {key: 'bp_tsunami_gong', x: -286, z: -402, y: gy(-286, -402), yaw: 0.45, w: 5.4, d: 3.2, h: 6.8, disc: 1.35}, district: 'D1'},
  {id: 'bp.council', kind: 'council_hall', name: 'Council of Bare Lintels (Bè-dò Hò): the Unmasked Counting-Court', lot: ministry && ministry.id,
    x: ministry ? ministry.x : -225, z: ministry ? ministry.z : -445, y: ministry ? ministry.y : gy(-225, -445), yaw: ministry ? ministry.ry : 0.12,
    key: 'et_ministry', interior: 'counting_court', org: 'council_bare_lintels', district: 'D1'}
];
if (!ministry || !beacon) notes.push('a hero lot is missing: ministry ' + !!ministry + ', lighthouse ' + !!beacon);

/* ---------------------------------------------------------------- the extras */
const hoists = S.HOISTS.map((H, i) => {
  const liftZ = H.zFoot - 12.0;
  return {id: H.id, kind: 'cliff_hoist', key: 'bp_cliff_hoist', name: H.name, x: H.x, yaw: H.yaw,
    bottom: {x: H.x, z: H.zFoot, y: gy(H.x, H.zFoot), cradleY: H.footY}, boardWay: SHORE.hoists[H.id].board, footWay: SHORE.hoists[H.id].foot,
    top: {x: H.x, z: H.zHead, y: gy(H.x, H.zHead), winchY: H.headY}, headWay: SHORE.hoists[H.id].head,
    lift: {z: liftZ, y0: H.footY + 0.6, y1: H.headY - 2.5}, travel: r2(H.headY - H.footY), run: Math.abs(H.zFoot - H.zHead), seconds: 90,
    counterweight: true, chains: 2};
});
const jaws = S.DIKES.filter(d => /_jaw$/.test(d.id));
const towers = lots.filter(l => l.key === 'et_wall_tower').map(l => l.id);
const boom = {id: 'bp.boom', kind: 'chain_boom', key: 'bp_dike_boom', name: '110 m Feeder-Dike Nickel-Steel Chain-Boom',
  a: [-58, 392], b: [58, 392], y: 1.2, span: 116, throat: 110, sag: 0.35, balks: {every: 8, from: -52, to: 52}, towers,
  jaws: jaws.map(d => ({id: d.id, a: [d.ax, d.az], b: [d.bx, d.bz], hw: d.hw, crest: d.crestM}))};
const vault = Object.assign({kind: 'sea_cave', district: 'D7'}, JSON.parse(JSON.stringify(S.SEA_CAVE)), {galleryY: SHORE.QUAY},
  {lots: lots.filter(l => l.district === 'D7').map(l => l.id)});
const bolt = Object.assign({kind: 'sea_tunnel'}, JSON.parse(JSON.stringify(S.BOLT_HOLE)),
  {measured: r2(S.BOLT_HOLE.pts.slice(1).reduce((a, p, i) => a + Math.hypot(p[0] - S.BOLT_HOLE.pts[i][0], p[1] - S.BOLT_HOLE.pts[i][1]), 0))});
if (Math.abs(bolt.measured - bolt.lengthM) > 20) notes.push('the bolt-hole polyline measures ' + bolt.measured + ' m against its stated ' + bolt.lengthM + ' m');
const springs = S.SPRINGS.map(s => ({id: s.id, name: s.name, lps: s.lps, pts: s.pts.map(p => [p[0], p[1], gy(p[0], p[1])]),
  cistern: Object.assign({}, s.cistern, {y: gy(s.cistern.x, s.cistern.z)})}));

/* ---------------------------------------------------------------- the berths and the fleet (kits/ringsea) */
const RS = new Set(fs.readdirSync(path.join(L.ROOT, 'kits', 'ringsea', 'src'))
  .filter(f => f.endsWith('.js')).flatMap(f => [...L.rd('kits/ringsea/src/' + f).matchAll(/RS_VESSEL\(\{key:'(\w+)'/g)].map(m => m[1])));
const RS_ALIAS = {arkTrimaran: 'arkScoutTri', hkWhaler: 'hkWhaleCat'};
const camel = s => s.replace(/_([a-z])/g, (_, c) => c.toUpperCase());
const rsKey = s => { const c = camel(s); return RS.has(c) ? c : RS.has(RS_ALIAS[c]) ? RS_ALIAS[c] : null; };
const berths = L.fleetSpec().map(V => {
  const k = rsKey(V.rsKey);
  if (!k) notes.push('fleet ' + V.id + ': no kits/ringsea vessel for ' + V.rsKey);
  const where = V.onHoist != null ? 'hoist' : V.inCave ? 'vault' : 'kettle';
  const H = V.onHoist != null ? hoists[V.onHoist] : null;
  /* a Kettle berth whose spot is on the quay bench (BP_SITE's ground above -2 m there) is moved toward the lagoon's centre
     in 1 m steps until the bed is 2 m under the sea and both beams clear; the source spot is kept in src */
  let x = V.x, z = V.z, moved = 0;
  if (where === 'kettle') {
    const dx = S.KETTLE.x - V.x, dz = S.KETTLE.z - V.z, n = Math.max(Math.hypot(dx, dz), 1e-9), ox = dz / n * V.B, oz = -dx / n * V.B;
    const wet = (px, pz) => S.bareGround(px, pz) < -2 && S.bareGround(px + ox, pz + oz) < -1 && S.bareGround(px - ox, pz - oz) < -1;
    while (!wet(x, z) && moved < 200) { moved++; x = V.x + dx / n * moved; z = V.z + dz / n * moved; }
    x = r2(x); z = r2(z);
  }
  const b = {id: 'berth:' + V.id, where, x: H ? H.x : x, z: H ? r2(H.lift.z) : z, ry: H ? 0 : V.ry,
    y: H ? r2(H.lift.y0 + 0.85) : 0, bed: where === 'vault' ? S.SEA_CAVE.floorY : gy(x, z), hoist: H ? H.id : undefined,
    src: moved ? [V.x, V.z] : undefined,
    vessel: {id: V.id, kind: V.kind, rsKey: k, rsKeySrc: V.rsKey, name: V.name, L: V.L, B: V.B, H: V.H, foldedMast: !!V.foldedMast}};
  if (moved) notes.push('berth ' + V.id + ': its spot (' + V.x + ',' + V.z + ') in 55-bp-hoists-fleet.js is on the quay bench (bed ' + gy(V.x, V.z) + ' m); moved ' + moved + ' m into the lagoon');
  if (where === 'vault' && S.inVaultOrTunnel(x, z) == null) notes.push('berth ' + V.id + ' is outside the sea-cave vault');
  return b;
});
const quayLots = lots.filter(l => l.district === 'D6' && /quay|dock|landing/.test(l.key));
const quay = {id: 'bp.quay', district: 'D6', name: DIST.D6.name, poly: DIST.D6.poly, y: 3.4, front: 'cove:way:0',
  lots: quayLots.map(l => l.id), edge: [[-265, -98], [265, -98]]};

/* ---------------------------------------------------------------- census and zones */
const census = {buildings: lots.length, people: lots.reduce((a, l) => a + l.people, 0), households: lots.reduce((a, l) => a + l.households, 0),
  plan: {people: L.BP_TUNE.population, households: L.BP_TUNE.households}, byDistrict: {}, byKey: {}, building_sites: lots.filter(l => l.build).length,
  dress: dress.counts};
for (const l of lots) {
  const c = census.byDistrict[l.district] || (census.byDistrict[l.district] = {name: DIST[l.district].name, lots: 0, people: 0, households: 0});
  c.lots++; c.people += l.people; c.households += l.households;
  census.byKey[l.key] = (census.byKey[l.key] ?? 0) + 1;
}
notes.push('people: PLAN.md and BP_TUNE keep 5,000 in 1,020 households; core/region/CROOK-RIA-SCOPE.md counts Battered Isle at 2,800. The PLAN\'s 5,000 is baked; the clash is the region\'s to settle');
notes.push('footprints are BP_KIT_DIMS (src/42-bp-tune.js), which core/city laid; eternian.glb.json\'s prototype boxes differ for some keys (glb in lots_glb_mismatch)');
const mismatch = GLB ? Object.keys(census.byKey).filter(k => GLB.keys[k] && (Math.abs(GLB.keys[k].w - L.BP_KIT_DIMS[k].w) > 1.5 || Math.abs(GLB.keys[k].d - L.BP_KIT_DIMS[k].d) > 1.5))
  .map(k => ({key: k, lot: [L.BP_KIT_DIMS[k].w, L.BP_KIT_DIMS[k].d], glb: [GLB.keys[k].w, GLB.keys[k].d]})) : [];
const centre = [S.KETTLE.x, S.KETTLE.z];
const laid = {format: 'krator-laid-town', version: 1, from: 'settlements/battered-port/src/45-bp-city-steps.js',
  frame: 'metres east (x) and south (z) of the pin px ' + S.PIN_PX.join(',') + '; y metres above sea level (the ground under the record)',
  ground: 'BP_SITE.bareGround (settlements/battered-port/src/40-bp-cinder-site.js; tools/sample_site.js; godot/data/battered-port/ground.json)',
  kit: {pack: 'eternian', glb: 'godot/data/kits/eternian.glb', keys: Object.keys(census.byKey).length}, tsunamiFloor: S.TSUNAMI_FLOOR_M,
  census, centre, kettle: S.KETTLE,
  zone: P.rimPlan.zone.map(p => [r2(p[0]), r2(p[1])]), zones: {rim: P.rimPlan.zone, cove: P.covePlan.zone},
  districts: S.DISTRICTS.map(d => ({id: d.id, key: d.key, name: d.name, tier: d.tier, role: d.role, elevBand: d.elevBand, pop: d.pop, households: d.households, poly: d.poly})),
  notes, lots_glb_mismatch: mismatch,
  lots, dropped: P.rimPlan.lots.concat(P.covePlan.lots).filter(l => l.died != null).length,
  ways, fixed,
  extras: {hoists, boom, vault, bolt_hole: bolt, springs, culverts, quay, shore: SHORE.shore},
  berths};
const js = JSON.stringify(laid, null, 0).replace(/\},\{"id"/g, '},\n{"id"') + '\n';
if (process.argv.includes('--check')) {
  const old = fs.existsSync(OUT) ? fs.readFileSync(OUT, 'utf8') : '';
  console.log((old === js ? 'fresh' : 'STALE') + ': godot/data/battered-port/battered-port-laid.json'); process.exit(old === js ? 0 : 1);
}
fs.mkdirSync(path.dirname(OUT), {recursive: true});
fs.writeFileSync(OUT, js);
console.log('wrote godot/data/battered-port/battered-port-laid.json: ' + lots.length + ' lots ' + JSON.stringify(Object.fromEntries(Object.entries(census.byDistrict).map(([k, v]) => [k, v.lots]))) +
  ', ' + census.people + ' people in ' + census.households + ' households, ' + ways.length + ' ways, ' + fixed.length + ' fixed, ' + hoists.length + ' hoists, ' +
  berths.length + ' berths; ' + (js.length >> 10) + ' KB');
notes.forEach(n => console.log('note: ' + n));
