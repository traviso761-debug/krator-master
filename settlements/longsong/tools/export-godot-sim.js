#!/usr/bin/env node
// node settlements/longsong/tools/export-godot-sim.js [out.json] [--check]
// Longsong's walk graph and its people's world, as plain data for a Godot sim layer (godot/oidong.gd; the plan is
// openworld/oidong-highrift/PLAN-MONASTERY.md). Nothing is decided here: it is src/40d-ls-sim.js's own declaration
// (LSS.graph, LSS.world) run headless, as tests/test-sim.js runs it, and written out.
//   frame    the page's (metres; the origin the rock's foot on its north face; y 0 the avenue's head, the rock's top y 40)
//   nodes    [id, x, y, z, tag]: 'R:<room id>' a room at its floor, a door, a stair landing 'L:...', a ward cell
//   edges    [a, b, kind, len, w]: indices into nodes; kind floor | door | stair | landing
//   rooms    {room id: node index}
//   places, roles, schedules, people: the records SIM.load takes (core/simulation/SCHEMA.md)
//   beds     every bed the interiors' bake lays ([room, piece, x, y, z, rotY]), for the rule that no one sleeps off a bed
// --check: exits 1 unless the file on disk is this output.
var path = require('path'), fs = require('fs'), vm = require('vm');
var HERE = path.join(__dirname, '..'), ROOT = path.join(HERE, '..', '..');
var OUT = process.argv.slice(2).filter(function (a) { return a[0] !== '-'; })[0] ||
  path.join(ROOT, 'godot', 'data', 'oidong-valley', 'longsong', 'monastery-sim.json');
var BAKE = JSON.parse(fs.readFileSync(path.join(HERE, 'interiors-bake.json'), 'utf8'));
var ctx = { console: console, Math: Math, JSON: JSON, Object: Object, Array: Array, Set: Set, Map: Map, Error: Error, String: String, Number: Number,
  Date: Date, Infinity: Infinity, isFinite: isFinite, Float64Array: Float64Array, Float32Array: Float32Array, Int32Array: Int32Array, Uint8Array: Uint8Array,
  Uint32Array: Uint32Array, Int8Array: Int8Array, Uint16Array: Uint16Array };
ctx.globalThis = ctx; ctx.window = undefined; vm.createContext(ctx);
var run = function (f) { vm.runInContext(fs.readFileSync(f, 'utf8'), ctx, { filename: f }); };
run(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
vm.runInContext('var LS;' + fs.readFileSync(path.join(HERE, 'src', '40-ls-plan.js'), 'utf8') + ';this.LS=LS;', ctx);
['40b-ls-farms.js', '40c-ls-rooms.js'].forEach(function (f) { run(path.join(HERE, 'src', f)); });
vm.runInContext(fs.readFileSync(path.join(HERE, 'src', '40d-ls-sim.js'), 'utf8') + ';this.LSS=LSS;', ctx);
fs.readdirSync(path.join(ROOT, 'core', 'simulation')).filter(function (f) { return /^77-sim-.*\.js$/.test(f) && f !== '77-sim-9-debug.js'; }).sort()
  .forEach(function (f) { run(path.join(ROOT, 'core', 'simulation', f)); });
ctx.LSS.walkOf = function (id) { var B = BAKE.rooms[id]; return B && B.w || null; };
var LSS = ctx.LSS, LS = ctx.LS;
LSS.init({ hour: 3.5, day: 0, t: 0 }, null);
var G = LSS.graph(), idx = {}, r3 = function (v) { return Math.round(v * 1000) / 1000; };
G.nodes.forEach(function (n, i) { idx[n.id] = i; });
// the graph's pieces: every node reached from the Great Gate's inner node
var adj = G.nodes.map(function () { return []; });
G.edges.forEach(function (e) { adj[idx[e.a]].push(idx[e.b]); adj[idx[e.b]].push(idx[e.a]); });
var seen = new Uint8Array(G.nodes.length), q = [idx['gate-in'] != null ? idx['gate-in'] : 0], reached = 0; seen[q[0]] = 1;
while (q.length) { var a = q.pop(); reached++; adj[a].forEach(function (b) { if (!seen[b]) { seen[b] = 1; q.push(b); } }); }
var rooms = {}, roomsCut = [];
G.nodes.forEach(function (n, i) { if (n.id.slice(0, 2) === 'R:') { rooms[n.id.slice(2)] = i; if (!seen[i]) roomsCut.push(n.id.slice(2)); } });
// a berth is one sleeper's place: a bed, a cot, a sleeping mat, a place on a kang (a heated brick bed of three), a bunk's
// tier (a bunk two, a tiered bunk three), each half of a cot pair. The infirmary's sickbeds and hospital beds are the
// sick's, never a resident's: written apart (sickbeds). Each berth names the home it is in (the sim's place a person
// sleeping there calls home), from its building: [room, piece, x, y, z, rotY, home, berth]
var BERTHS = { xanadu_common_bed: [1, 'side'], xanadu_court_bed: [1, 'side'], xanadu_common_dream_cot: [1, 'side'],
  yuni_order_cell_cot: [1, 'side'], xanadu_war_hakim_cot: [1, 'side'], generic_poor_mat: [1, 'side'],
  xanadu_order_dream_hall_cot_pair: [2, 'side'], twohorns_sinter_steam_kang: [3, 'side'],
  xanadu_trade_bunk: [2, 'tier'], xanadu_mine_bunk_tier: [3, 'tier'] };
var SICK = /sickbed|hospital_bed/i;
var homeOf = function (rid) {
  if (/^ward\.(servants|geomancers)\./.test(rid)) return 'lay-houses';
  if (/^(ward\.barracks|ward\.gatehouse|gate)\./.test(rid)) return 'barracks';
  if (/^ward\.hostel\./.test(rid)) return 'hostel';
  if (/^ward\.caravanserai\./.test(rid)) return 'caravanserai';
  if (/^ward\.infirmary\./.test(rid)) return 'infirmary';
  if (/^ward\./.test(rid)) return 'ward';
  return 'cells';
};
var beds = [], sickbeds = [];
Object.keys(BAKE.rooms).sort().forEach(function (rid) {
  (BAKE.rooms[rid].p || []).forEach(function (p) {
    var id = String(p[0]), b = BERTHS[id];
    if (SICK.test(id)) { sickbeds.push([rid, id, r3(p[3]), r3(p[4]), r3(p[5]), r3(p[6])]); return; }
    if (!b) return;
    var ry = p[6], cs = Math.cos(ry), sn = Math.sin(ry);
    for (var k = 0; k < b[0]; k++) {
      var off = b[1] === 'tier' ? [0, 0.85 * k, 0] : [(k - (b[0] - 1) / 2) * 0.7, 0, 0];
      beds.push([rid, id, r3(p[3] + off[0] * cs), r3(p[4] + off[1]), r3(p[5] - off[0] * sn), r3(ry), homeOf(rid), k]);
    }
  });
});
var W = LSS.world(), kinds = {};
G.edges.forEach(function (e) { kinds[e.kind] = (kinds[e.kind] || 0) + 1; });
var count = function (v) { return Array.isArray(v) ? v.length : v && typeof v === 'object' ? Object.keys(v).length : 0; };
var kcharPath = path.join(HERE, 'people-kchar.json');
var kcharPeople = fs.existsSync(kcharPath) ? (JSON.parse(fs.readFileSync(kcharPath, 'utf8')).people || {}) : {};
var places = LSS.placeRecs().map(function (pl) {
  return {
    id: pl.id, name: pl.name, x: r3(pl.x), y: r3(pl.y), z: r3(pl.z),
    door: pl.door ? { x: r3(pl.door.x), y: r3(pl.door.y), z: r3(pl.door.z), node: idx[pl.door.node] } : null,
    activities: pl.activities, indoor: pl.indoor === true, cap: pl.cap,   // (an outdoor place has indoor {} in LSS.placeRecs: true only when true)
    spots: pl.spots ? pl.spots.slice(0, 600).map(function (s) { return [r3(s[0]), r3(s[1]), r3(s[2])]; }) : []
  };
});
// the seats and tables of the places' rooms (2026-12-11): where a place's eaters, readers and those at prayer sit, each piece
// as the interiors' bake laid it ([room, key, variant, x, y, z, ry]) with its catalog size (seat_pieces: key -> [[w, h, d]]
// per variant), for krator/kseats.gd to cut into sitters' places. A seat is a piece that is sat on (a row of cushions, a
// bench, a chair, a stool, a reader's seat, a divan, a throne); a table one that is sat at. Work benches are neither.
var SEAT_KEYS = /meditation_cushion$|_chair$|_stool$|common_bench$|poor_bench$|mirror_bench$|reader_seat$|court_throne$|court_divan$|log_seat$/;
var TABLE_KEYS = /_table$|_desk$|scribe_desk$/;
var placeRooms = {};
places.forEach(function (pl) { var n = pl.door && G.nodes[pl.door.node]; if (n && /^R:/.test(n.id)) placeRooms[n.id.slice(2)] = pl.id; });
var seats = [], seatKeys = {};
Object.keys(placeRooms).sort().forEach(function (rid) {
  var B = BAKE.rooms[rid];
  (B && B.p || []).forEach(function (p) {
    var k = String(p[0]);
    if (!SEAT_KEYS.test(k) && !TABLE_KEYS.test(k)) return;
    seats.push([rid, k, p[1] | 0, r3(p[3]), r3(p[4]), r3(p[5]), r3(p[6])]);
    seatKeys[k] = true;
  });
});
// the store furniture of every room (2026-12-11): the sacks, casks, jars, crates, bins, larders, vats, kegs, chests and
// baskets the interiors' bake laid ([room, key, variant, x, y, z, ry]); a store's stock is held in these (CARGO.md), so
// the Godot economy takes its stores' room from what is drawn
var CONTAINER_KEYS = /_sack$|_barrel$|storage_jar$|_crate$|trade_bin$|_larder$|trade_vat$|_keg$|_chest$|poor_store$|meal_ark$|_basket$/;
var NOT_CONTAINER = /bottle_crate|strongbox|bread_basket|relic|coffer/;
var containers = [];
Object.keys(BAKE.rooms).sort().forEach(function (rid) {
  (BAKE.rooms[rid].p || []).forEach(function (p) {
    var k = String(p[0]);
    if (!CONTAINER_KEYS.test(k) || NOT_CONTAINER.test(k)) return;
    containers.push([rid, k, p[1] | 0, r3(p[3]), r3(p[4]), r3(p[5]), r3(p[6])]);
    seatKeys[k] = true;
  });
});
// each piece's size (w, h, d per variant) from the catalog props' manifest the Godot scene draws them from
var PROTOS = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'vehicles', 'catalog-props.glb.json'), 'utf8')).prototypes;
// THE CONVERTED ROOMS (the owner, 2026-12-11: "add more storage and bunk space / convert lightly used rooms to sleep and
// storage"). (The Red Palace's top-storey "cells" are a scriptorium of desks and card cabinets: left as they are.) The sim's homes held fewer berths than their people (the cells 811 for 900 monks, the lay houses 100 for
// 270: the rest slept in the valley) and the caravanserai's and the market's rooms held too little for their trade.
// Each room here is one the sim sent no one into (or a home with no beds); its new pieces are laid in rows on its floor
// (the case's room box, interiors.json), clear of its own furniture, its doors and the graph's door and room nodes, with
// an aisle every second row; the walk graph's aisle nodes under a new piece are blocked (the people walk round it) and
// the place spots under one are dropped. A sleeping room's pieces are berths of `home` (BERTHS); a store's are its
// containers. The Godot scene draws them from `conversions` (ov_monastery_sim.gd _draw_conversions).
var CASE_ROOMS = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'world-oidong-highrift', 'places', 'sq80bzd7ep-monastery', 'interiors.json'), 'utf8')).rooms;
var CONVERT = [
  // [room, use, home, piece, at most, gap along the row, aisle]
  // (the White Palace's fourth-storey cells furnished with rugs and low tables and no bed, each three cot pairs)
  ['wp.k4.cells-iw.a01', 'sleep', 'cells', 'xanadu_order_dream_hall_cot_pair', 3, 0.5, 1.2],
  ['wp.k4.cells-iw.a02', 'sleep', 'cells', 'xanadu_order_dream_hall_cot_pair', 3, 0.5, 1.2],
  ['wp.k4.cells-iw.a03', 'sleep', 'cells', 'xanadu_order_dream_hall_cot_pair', 3, 0.5, 1.2],
  ['wp.k4.cells-iw.a05', 'sleep', 'cells', 'xanadu_order_dream_hall_cot_pair', 3, 0.5, 1.2],
  ['wp.k4.cells-iw.b07', 'sleep', 'cells', 'xanadu_order_dream_hall_cot_pair', 3, 0.5, 1.2],
  ['wp.k4.cells-iw.b11', 'sleep', 'cells', 'xanadu_order_dream_hall_cot_pair', 3, 0.5, 1.2],
  ['wp.k4.cells-iw.b13', 'sleep', 'cells', 'xanadu_order_dream_hall_cot_pair', 3, 0.5, 1.2],
  ['wp.k4.cells-iw.b16', 'sleep', 'cells', 'xanadu_order_dream_hall_cot_pair', 3, 0.5, 1.2],
  ['wp.k4.cells-ie.a05', 'sleep', 'cells', 'xanadu_order_dream_hall_cot_pair', 3, 0.5, 1.2],
  ['wp.k4.cells-ie.a15', 'sleep', 'cells', 'xanadu_order_dream_hall_cot_pair', 3, 0.5, 1.2],
  ['wp.k4.cells-ie.a17', 'sleep', 'cells', 'xanadu_order_dream_hall_cot_pair', 3, 0.5, 1.2],
  ['wp.k4.cells-ie.b03', 'sleep', 'cells', 'xanadu_order_dream_hall_cot_pair', 3, 0.5, 1.2],
  ['wp.k4.cells-ie.b04', 'sleep', 'cells', 'xanadu_order_dream_hall_cot_pair', 3, 0.5, 1.2],
  ['wp.k4.cells-ie.b06', 'sleep', 'cells', 'xanadu_order_dream_hall_cot_pair', 3, 0.5, 1.2],
  ['wp.k4.cells-ie.b11', 'sleep', 'cells', 'xanadu_order_dream_hall_cot_pair', 3, 0.5, 1.2],
  ['wp.k4.cells-ie.b13', 'sleep', 'cells', 'xanadu_order_dream_hall_cot_pair', 3, 0.5, 1.2],
  ['ward.paper-mill.k1.loft', 'sleep', 'lay-houses', 'xanadu_trade_bunk', 64, 0.5, 1.2],
  ['ward.servants.k0.home-a', 'sleep', 'lay-houses', 'xanadu_trade_bunk', 8, 0.5, 1.2],
  ['ward.servants.k0.home-b', 'sleep', 'lay-houses', 'xanadu_trade_bunk', 8, 0.5, 1.2],
  ['ward.servants.k0.home-c', 'sleep', 'lay-houses', 'xanadu_trade_bunk', 8, 0.5, 1.2],
  ['ward.caravanserai.k1.w.host', 'store', null, 'xanadu_trade_bin', 40, 0.15, 1.0],
  ['ward.caravanserai.k0.s.store', 'store', null, 'xanadu_trade_bin', 40, 0.15, 1.0],
  ['ward.caravanserai.k0.s.merchants', 'store', null, 'xanadu_trade_bin', 24, 0.15, 1.0],
  ['ward.market.k0.stalls', 'store', null, 'generic_sack', 80, 0.1, 1.0]
];
var SOLIDS_PATH = path.join(HERE, 'tools', 'room-solids.json');
var SOLIDS = fs.existsSync(SOLIDS_PATH) ? JSON.parse(fs.readFileSync(SOLIDS_PATH, 'utf8')).rooms : {}, missingSolids = [];
var protoOf = function (k, v) { var e = PROTOS[k + '#' + (v | 0)] || PROTOS[k + '#0']; return e ? [e.w, e.h, e.d] : null; };
var halfExt = function (w, d, ry) { var c = Math.abs(Math.cos(ry)), s = Math.abs(Math.sin(ry)); return [c * w / 2 + s * d / 2, s * w / 2 + c * d / 2]; };
var conversions = [], blocked = {}, gnodes = G.nodes;
var nodeGrid = {};
// how many nodes the gate still reaches with `blocked` (and `extra`) shut: a slot that would cut any off is not laid
var reachN = function (extra) {
  var sn = new Uint8Array(gnodes.length), qn = [idx['gate-in'] != null ? idx['gate-in'] : 0], n = 1; sn[qn[0]] = 1;
  while (qn.length) { var a3 = qn.pop(); adj[a3].forEach(function (b3) { if (!sn[b3] && !blocked[b3] && !extra[b3]) { sn[b3] = 1; n++; qn.push(b3); } }); }
  return n;
};
var reachNow = null;
gnodes.forEach(function (n, i) { var c = Math.floor(n.x / 4) + ',' + Math.floor(n.z / 4); (nodeGrid[c] = nodeGrid[c] || []).push(i); });
var nodesIn = function (x0, z0, x1, z1, y) {
  var out = [];
  for (var cx = Math.floor(x0 / 4); cx <= Math.floor(x1 / 4); cx++) for (var cz = Math.floor(z0 / 4); cz <= Math.floor(z1 / 4); cz++)
    (nodeGrid[cx + ',' + cz] || []).forEach(function (i) { var n = gnodes[i]; if (n.x >= x0 && n.x <= x1 && n.z >= z0 && n.z <= z1 && Math.abs(n.y - y) < 1.6) out.push(i); });
  return out;
};
CONVERT.forEach(function (cv) {
  var rid = cv[0], room = CASE_ROOMS.find(function (r) { return r.id === rid; });
  if (!room || !room.box || room.box.length !== 6) throw new Error('conversion: no room box for ' + rid);
  var b = room.box, y0 = b[1], key = cv[3], sz = protoOf(key, 0);
  if (!sz) throw new Error('conversion: no catalog size for ' + key);
  seatKeys[key] = true;
  var occ = [];
  // (the drawn case's own solids on the floor: its columns, a stair's rail; godot/tools/longsong_room_solids.gd)
  // (a span longer than 2.5 m along its ray is a ray whose way out of a one-sided face was not seen, not a solid: the
  // columns and their bases measure under 2.4 m)
  (SOLIDS[rid] || []).filter(function (sp) { return Math.max(Math.abs(sp[2] - sp[0]), Math.abs(sp[3] - sp[1])) <= 2.5; }).forEach(function (sp) { occ.push([Math.min(sp[0], sp[2]), Math.min(sp[1], sp[3]), Math.max(sp[0], sp[2]), Math.max(sp[1], sp[3])]); });
  if (!SOLIDS[rid]) missingSolids.push(rid);
  (BAKE.rooms[rid] && BAKE.rooms[rid].p || []).forEach(function (p) {
    if (p[4] > y0 + 1.0 || /_rug$|_carpet$/.test(String(p[0]))) return;
    var ps = protoOf(p[0], p[1]) || [0.6, 1, 0.6], he = halfExt(ps[0], ps[2], p[6]);
    occ.push([p[3] - he[0], p[5] - he[1], p[3] + he[0], p[5] + he[1]]);
  });
  var longX = (b[3] - b[0]) >= (b[5] - b[2]), m = 0.35, w = sz[0], d = sz[2], gap = cv[5], aisle = cv[6];
  var L0 = (longX ? b[0] : b[2]) + m, L1 = (longX ? b[3] : b[5]) - m, S0 = (longX ? b[2] : b[0]) + m, S1 = (longX ? b[5] : b[3]) - m;
  var laid = [], s = S0, row = 0;
  while (s + d <= S1 + 1e-6 && laid.length < cv[4]) {
    var sc = s + d / 2;
    for (var l = L0; l + w <= L1 + 1e-6 && laid.length < cv[4]; l += w + gap) {
      var lc = l + w / 2, x = longX ? lc : sc, z = longX ? sc : lc;
      var hx = longX ? w / 2 : d / 2, hz = longX ? d / 2 : w / 2;
      var r = [x - hx, z - hz, x + hx, z + hz];
      var clash = occ.some(function (o) { return r[0] < o[2] + 0.2 && r[2] > o[0] - 0.2 && r[1] < o[3] + 0.2 && r[3] > o[1] - 0.2; });
      if (!clash) clash = (room.doors || []).some(function (dr) {
        var dx = Math.max(r[0] - dr.x, 0, dr.x - r[2]), dz = Math.max(r[1] - dr.z, 0, dr.z - r[3]); return Math.hypot(dx, dz) < 1.8; });
      var under = clash ? [] : nodesIn(r[0] - 0.15, r[1] - 0.15, r[2] + 0.15, r[3] + 0.15, y0);
      if (!clash) clash = under.some(function (i) { return gnodes[i].tag !== 'aisle' && gnodes[i].tag !== 'ward'; });
      if (clash) continue;
      var fresh = {}, nf = 0;
      under.forEach(function (i) { if (!blocked[i]) { fresh[i] = true; nf++; } });
      if (nf) {
        if (reachNow == null) reachNow = reachN({});
        var nowN = reachN(fresh);
        if (nowN !== reachNow - nf) continue;
        reachNow = nowN;
      }
      under.forEach(function (i) { blocked[i] = true; });
      occ.push(r);
      // (a row's pieces face across it, the second row of a pair turned to face the first: ry 0 / PI on an x-long room,
      // PI/2 / -PI/2 on a z-long one, where a piece's local x runs along the row)
      var ry = longX ? (row % 2 ? Math.PI : 0) : (row % 2 ? -Math.PI / 2 : Math.PI / 2);
      laid.push([key, 0, r3(x), r3(y0), r3(z), r3(ry)]);
    }
    s += d + (row % 2 ? aisle : 0.1);
    row++;
  }
  if (!laid.length) throw new Error('conversion: no floor left in ' + rid);
  conversions.push({ room: rid, use: cv[1], home: cv[2], pieces: laid });
  laid.forEach(function (p) {
    if (cv[1] === 'store') { containers.push([rid, p[0], 0, p[2], p[3], p[4], p[5]]); return; }
    var bb = BERTHS[p[0]], cs = Math.cos(p[5]), sn = Math.sin(p[5]);
    for (var k = 0; k < bb[0]; k++) {
      var off = bb[1] === 'tier' ? [0, 0.85 * k, 0] : [(k - (bb[0] - 1) / 2) * 0.7, 0, 0];
      beds.push([rid, p[0], r3(p[2] + off[0] * cs), r3(p[3] + off[1]), r3(p[4] - off[0] * sn), r3(p[5]), cv[2], k]);
    }
  });
});
// the walk graph still reaches every node it reached before but the blocked ones, from the Great Gate
(function () {
  var seen2 = new Uint8Array(gnodes.length), q2 = [idx['gate-in'] != null ? idx['gate-in'] : 0], lost = [];
  seen2[q2[0]] = 1;
  while (q2.length) { var a2 = q2.pop(); adj[a2].forEach(function (b2) { if (!seen2[b2] && !blocked[b2]) { seen2[b2] = 1; q2.push(b2); } }); }
  for (var i2 = 0; i2 < gnodes.length; i2++) if (seen[i2] && !seen2[i2] && !blocked[i2]) lost.push(gnodes[i2].id);
  if (lost.length) throw new Error('conversion: the blocked aisles cut off ' + lost.length + ' nodes: ' + lost.slice(0, 8).join(', '));
})();
if (missingSolids.length) console.warn('conversion: no measured solids for ' + missingSolids.join(', ') + ' (run godot/tools/longsong_room_solids.gd, then export again)');
var blockedNodes = Object.keys(blocked).map(Number).sort(function (a, b) { return a - b; });
var underNew = function (x, y, z) {
  return conversions.some(function (cv) { return cv.pieces.some(function (p) {
    var sz2 = protoOf(p[0], 0), he = halfExt(sz2[0], sz2[2], p[5]);
    return Math.abs(y - p[3]) < 1.6 && Math.abs(x - p[2]) < he[0] + 0.3 && Math.abs(z - p[4]) < he[1] + 0.3; }); });
};
places.forEach(function (pl) { pl.spots = pl.spots.filter(function (sp) { return !underNew(sp[0], sp[1], sp[2]); }); });
var seatPieces = {};
Object.keys(PROTOS).forEach(function (pk) {
  var e = PROTOS[pk], k = e.key;
  if (!seatKeys[k]) return;
  (seatPieces[k] = seatPieces[k] || [])[e.v | 0] = [r3(e.w), r3(e.h), r3(e.d)];
});
var unsized = Object.keys(seatKeys).filter(function (k) { return !seatPieces[k]; });
if (unsized.length) throw new Error('seat or store pieces with no size in the catalog props manifest: ' + unsized.join(', '));
var people = (LS.PEOPLE || []).map(function (Pn) {
  var kc = kcharPeople[Pn.id] || {};
  return {
    id: Pn.id, role: LSS.roleOf(Pn), base_role: Pn.role, home: LSS.HOME[Pn.role] || 'cells',
    cham: !!Pn.cham, people: kc.people || 'historians', tier: kc.tier || Pn.role,
    body: kc.body || 'mpfb_male', seed: kc.seed || 0
  };
});
var doc = {
  format: 'krator-longsong-sim', version: 2, from: 'settlements/longsong/tools/export-godot-sim.js (src/40d-ls-sim.js LSS.graph, LSS.world, LSS.placeRecs, LS.PEOPLE)',
  frame: "the page's: metres; the origin the rock's foot on its north face; y 0 the avenue's head, the rock's top y 40. In the valley scene a point p stands at Basis(UP, ry) * p + (0, y, 0) (ground.json monastery)",
  stats: { nodes: G.nodes.length, edges: G.edges.length, edge_kinds: kinds, reached_from_gate: reached, rooms: Object.keys(rooms).length, rooms_cut_off: roomsCut,
    patched: (LSS.patched || []).length, problems: (LSS.problems || []).length, beds: beds.length, sickbeds: sickbeds.length, places: places.length, people: people.length, seat_pieces: seats.length, containers: containers.length,
    converted_rooms: conversions.length, converted_pieces: conversions.reduce(function (n, c) { return n + c.pieces.length; }, 0), blocked_nodes: blockedNodes.length,
    world: Object.keys(W).reduce(function (o, k) { o[k] = count(W[k]); return o; }, {}) },
  patched: LSS.patched || [], problems: LSS.problems || [],
  nodes: G.nodes.map(function (n) { return [n.id, r3(n.x), r3(n.y), r3(n.z), n.tag == null ? null : n.tag]; }),
  edges: G.edges.map(function (e) { return [idx[e.a], idx[e.b], e.kind, r3(e.len), e.w]; }),
  rooms: rooms, beds: beds, sickbeds: sickbeds, seats: seats, containers: containers, conversions: conversions, blocked_nodes: blockedNodes, piece_sizes: seatPieces, places: places, people: people, festival: LS.FESTIVAL || { week: 7, day: 6, cycle: 1 }, world: W
};
var text = JSON.stringify(doc) + '\n';
console.log(JSON.stringify(doc.stats, null, 1));
if (process.argv.indexOf('--check') >= 0) {
  var same = fs.existsSync(OUT) && fs.readFileSync(OUT, 'utf8') === text;
  console.log(path.relative(ROOT, OUT).split(path.sep).join('/') + ': ' + (same ? 'fresh' : 'STALE')); process.exit(same ? 0 : 1);
}
fs.mkdirSync(path.dirname(OUT), { recursive: true }); fs.writeFileSync(OUT, text);
console.log('wrote ' + path.relative(ROOT, OUT).split(path.sep).join('/') + ' (' + text.length + ' bytes)');
