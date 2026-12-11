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
    world: Object.keys(W).reduce(function (o, k) { o[k] = count(W[k]); return o; }, {}) },
  patched: LSS.patched || [], problems: LSS.problems || [],
  nodes: G.nodes.map(function (n) { return [n.id, r3(n.x), r3(n.y), r3(n.z), n.tag == null ? null : n.tag]; }),
  edges: G.edges.map(function (e) { return [idx[e.a], idx[e.b], e.kind, r3(e.len), e.w]; }),
  rooms: rooms, beds: beds, sickbeds: sickbeds, seats: seats, containers: containers, piece_sizes: seatPieces, places: places, people: people, festival: LS.FESTIVAL || { week: 7, day: 6, cycle: 1 }, world: W
};
var text = JSON.stringify(doc) + '\n';
console.log(JSON.stringify(doc.stats, null, 1));
if (process.argv.indexOf('--check') >= 0) {
  var same = fs.existsSync(OUT) && fs.readFileSync(OUT, 'utf8') === text;
  console.log(path.relative(ROOT, OUT).split(path.sep).join('/') + ': ' + (same ? 'fresh' : 'STALE')); process.exit(same ? 0 : 1);
}
fs.mkdirSync(path.dirname(OUT), { recursive: true }); fs.writeFileSync(OUT, text);
console.log('wrote ' + path.relative(ROOT, OUT).split(path.sep).join('/') + ' (' + text.length + ' bytes)');
