// node settlements/battered-port/bake_bp_sim.js [--check]: Bè-tõ-pò's sim tune for Godot (PLAN-GODOT.md section 1, "the sim's tune").
// BP_SIM.init (src/60-bp-sim.js) declares the port on core/simulation; this runs that declaration in node and reads back what
// it made from SIM.R, SIM.ECONS and SIM.TRADE, so nothing is copied by hand: the factions and their relations, the org
// council_bare_lintels, the settlements (the port, 5,000 people in 1,020 households, and its four partners), the activities,
// the roles (schedules by hour, preferences, the posts their actors work at), the actors, the places (each tied to the laid
// lot it stands on in godot/data/battered-port/battered-port-laid.json, which bake_bp.js writes first), the economies' goods,
// stores (with their opening stock) and recipes, the four SIM.trade lines (partners, goods each way, passage minutes,
// carriers, the vessel) and the pedestrian graph. The declaration only: the 3.5 days BP_SIM.init steps are not run (SIM.step
// is held for the call), so the opening stock is the declared one. --check makes it again and fails when the file differs.
'use strict';
const fs = require('fs'), path = require('path');
const L = require('./bp-load.js');
const LAID = path.join(L.ROOT, 'godot', 'data', 'battered-port', 'battered-port-laid.json');
const OUT = path.join(L.ROOT, 'godot', 'data', 'battered-port', 'bp-sim.json');
const r2 = v => Math.round(v * 100) / 100;
const laid = JSON.parse(fs.readFileSync(LAID, 'utf8'));
const {SIM, BP_SIM, BP_SMUGGLER_ROUTES} = L.withSim();

/* the plans BP_SIM reads (lots in buildPlans' order, with civic and the building sites), made from the laid lots */
const plans = {lots: laid.lots.map(l => ({id: l.id, x: l.x, y: l.y, z: l.z, civic: l.civic, underConstruction: !!l.build, key: l.key, district: l.district, movedFrom: l.movedFrom || null}))};
const step0 = SIM.step;
SIM.step = function () {};
let st;
try { st = BP_SIM.init({fresh: true, plans}); } finally { SIM.step = step0; }

const clone = o => JSON.parse(JSON.stringify(o));
const vals = k => (SIM.order[k] || Object.keys(SIM.R[k] || {})).map(id => SIM.R[k][id]);

/* the lot a place stands on: the lot whose footprint holds it, else the nearest within 30 m */
function lotAt(x, z) {
  let best = null, bd = 1e9;
  for (const l of laid.lots) {
    const c = Math.cos(l.ry), s = Math.sin(l.ry), dx = x - l.x, dz = z - l.z;
    const u = dx * c - dz * s, v = dx * s + dz * c;
    if (Math.abs(u) <= l.w / 2 + 0.01 && Math.abs(v) <= l.d / 2 + 0.01) return {lot: l.id, key: l.key, d: 0};
    const d = Math.hypot(dx, dz);
    if (d < bd) { bd = d; best = l; }
  }
  return best && bd <= 30 ? {lot: best.id, key: best.key, d: r2(bd)} : null;
}

const actors = vals('actor');
const posts = {};
for (const a of actors) { const p = posts[a.role] || (posts[a.role] = {}); p[a.work] = (p[a.work] ?? 0) + 1; }
const roles = vals('role').map(r => ({id: r.id, name: r.name, cohort: r.cohort, org: r.org, work: r.work, sched: r.sched,
  spans: null, prefers: clone(r.prefers), posts: Object.entries(posts[r.id] || {}).map(([place, n]) => ({place, actors: n}))}));
/* the schedule as its spans too (the hours it changes), the shape 60-bp-sim.js writes */
for (const r of roles) { const sp = []; r.sched.forEach((a, h) => { if (!h || a !== r.sched[h - 1]) sp.push([h, a]); }); r.spans = sp; }

const ECONS = SIM.ECONS || {};
const econOf = id => { for (const k of SIM.ECON_ORDER) if (ECONS[k].stores[id]) return k; return null; };
const places = vals('place').map(P => {
  const E = econOf(P.id), Ek = E && ECONS[E], R = Ek && Ek.recipes[P.id];
  const own = P.settlement === 'battered_port';
  return {id: P.id, name: P.name, kind: P.kind, settlement: P.settlement, org: P.org || null, x: r2(P.x), y: r2(P.y), z: r2(P.z),
    door: {x: r2(P.door.x), y: r2(P.door.y), z: r2(P.door.z), node: P.door.node}, activities: clone(P.activities),
    on: own ? lotAt(P.x, P.z) : null, people: P.people || undefined, homeStore: P.store && P.kind === 'home' ? clone(P.store) : undefined,
    store: Ek && Ek.stores[P.id] ? {kind: P.storeKind, cap: P.cap === Infinity ? null : P.cap, stock: clone(P.stock || {})} : undefined,
    recipe: R ? clone(R) : undefined};
});
const economies = SIM.ECON_ORDER.map(k => {
  const E = ECONS[k];
  return {settlement: k, goods: clone(E.goods), every: E.every, window: E.window, useShort: !!E.useShort, cart: clone(E.cart), imports: clone(E.imports),
    exports: clone(E.exports), meal: clone(E.meal), warehouses: E.warehouses.map(P => P.id), sites: E.sites.map(P => P.id),
    recipes: Object.keys(E.recipes), carts: E.carts.map(a => a.id)};
});
const RT = {};
for (const r of BP_SMUGGLER_ROUTES) RT[r.id] = r;
const trades = (SIM.TRADE ? SIM.TRADE.order : []).map(id => {
  const T = SIM.TRADE.routes[id], M = RT[id] || {};
  return {id, partner: M.partner, partnerName: M.partnerName, faction: M.faction, vessel: M.vessel, distKm: M.distKm, contraband: !!M.contraband,
    stops: clone(T.stops), cap: T.cap, carriers: T.carriers.length, minutes: T.minutes, mins: T.mins, stagger: T.stagger, keep: T.keep,
    want: T.want, most: T.most, goods: clone(T.goods), expect: clone(T.expect), out: (M.out || []).slice(), inn: (M.inn || []).slice()};
});
const homes = places.filter(p => p.kind === 'home');
const sim = {format: 'krator-sim-tune', version: 1, from: 'settlements/battered-port/src/60-bp-sim.js (BP_SIM.init on core/simulation)',
  laid: 'godot/data/battered-port/battered-port-laid.json', frame: laid.frame, seed: L.BP_SITE.SEED,
  notes: ['population: 5,000 in 1,020 households (PLAN.md, BP_TUNE, BP_SIM.POP_TOTAL); core/region/CROOK-RIA-SCOPE.md counts Battered Isle at 2,800. The PLAN\'s figure is kept here; the clash is open',
    'the declaration only: BP_SIM.init\'s 3.5 simulated days are not stepped (SIM.step held), so stores carry their declared opening stock',
    'actors: ' + actors.length + ' embodied citizens stand for the 5,000 (ACTOR_COUNT in 60-bp-sim.js); homes: ' + homes.length + ' sampled households of 5',
    'places with fixed coordinates in 60-bp-sim.js are tied to the laid lot that holds them (on.d 0) or the nearest lot within 30 m (on.d its distance)'],
  population: {pop: BP_SIM.POP_TOTAL, households: BP_SIM.HOUSEHOLDS_TOTAL, actors: actors.length, laidPeople: laid.census.people},
  factions: vals('faction').map(clone), relations: vals('relation').map(clone), orgs: vals('org').map(clone),
  settlements: vals('settlement').map(clone), activities: vals('activity').map(clone),
  roles, actors: actors.map(a => ({id: a.id, role: a.role, org: a.org, faction: a.faction, home: a.home, work: a.work, cohort: a.cohort, skin: a.skin, cart: !!a.driven})),
  places, goods: BP_SIM.ALL_GOODS.slice(), economies, trades,
  nav: {layer: 'pedestrian', nodes: st.nav.nodes.map(n => ({id: n.id, x: r2(n.x), y: r2(n.y), z: r2(n.z), tag: n.tag})),
    edges: st.nav.edges.map(e => ({id: e.id, a: e.a, b: e.b, kind: e.kind, len: r2(e.len), w: e.w}))}};
const js = JSON.stringify(sim, null, 0).replace(/\},\{"id"/g, '},\n{"id"') + '\n';
if (process.argv.includes('--check')) {
  const old = fs.existsSync(OUT) ? fs.readFileSync(OUT, 'utf8') : '';
  console.log((old === js ? 'fresh' : 'STALE') + ': godot/data/battered-port/bp-sim.json'); process.exit(old === js ? 0 : 1);
}
fs.writeFileSync(OUT, js);
console.log('wrote godot/data/battered-port/bp-sim.json: ' + sim.factions.length + ' factions, ' + sim.relations.length + ' relations, ' + sim.orgs.length + ' org, ' +
  sim.settlements.length + ' settlements, ' + roles.length + ' roles, ' + sim.actors.length + ' actors, ' + places.length + ' places (' +
  places.filter(p => p.settlement === 'battered_port').length + ' in the port, ' + homes.length + ' homes), ' + economies.length + ' economies, ' +
  trades.length + ' trade lines, ' + sim.nav.nodes.length + ' nav nodes; ' + (js.length >> 10) + ' KB');
