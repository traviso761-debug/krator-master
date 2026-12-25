#!/usr/bin/env node
/* Darling's residents (openworld/kyrene-fall/PLAN-DARLING.md): writes godot/kyrene_fall/darling-people.json, a record for every one of the people the
   plan houses: who they are, where they live, what they do, and their day. Where a person is at any hour follows from the record alone
   (kf_people.gd `where`), so nobody has to be simulated to be found, and the same hour is always the same town.
     node openworld/kyrene-fall/tools/darling-people.js [--check]
   A PERSON: { id: <home>-r<n>, name, sex, age, home: a piece, job, tier: the yuni outfit, pace, day: [[hour, stay, path], ...] }: at `hour` they leave
   their last stay by `path` (a number in `paths`, 1 up; negative: the same path walked back; 0: they are there already) for `stay`.
   A STAY: { k: 'room', p, i }  at the end of route i of piece p's room (darling-rooms.json): asleep, sitting, or using what is there. `side`: which half of a bed
           { k: 'shut', p }     in one of p's rooms that nothing draws (a cluster's other eggs, the loft over a shop)
           { k: 'yard', at: [s, c, y?], f: [fs, fc], clip }  standing out of doors, facing f
           { k: 'beat', to: a path, out, back, a, b, rest }  to and fro along a path: the clips going out and coming back, at each end, and the hours stood there
           { k: 'away' }        out of the gate and gone: the salvage gangs, on the wreck trail till evening
   A PATH: points [s, c] on the ground, or [s, c, y] on the end cap's steps (y metres over the site's base).
   Work is found nearest first; every draw is a hash of the person's own id (core/rand). Paths are walked out on darling.js's metre grid, half a metre clear of
   everything that stands on it, and off what the scene itself found solid (darling-ground.json, dumped by godot/tests/kyrene_people_test.gd). */
'use strict';
const fs = require('fs'), path = require('path');
const D = require('./darling.js'), R = require('./darling-rooms.js'), ROOT = path.join(__dirname, '..', '..', '..');
const OUT = path.join(ROOT, 'godot/kyrene_fall/darling-people.json'), SOLID = path.join(ROOT, 'godot/kyrene_fall/darling-ground.json');
const KRAND = D.load('core/rand/08-core-rand.js').KRAND;
const WALK = 1.43 * 72 / 24 * 60;                                                /* metres a game hour: KGamePace TOWN_WALK_MPS and DAY_REAL_MIN */
const TREAD = 27, RISE = 9.5, BASE = 1.5;                                        /* the end cap's steps: kf_sites.gd _terrace */
const SPILL = 1.4, CLEAR = 0.5, SALVAGE = 0.62;                                               /* the share of the town's spare hands that go out on the wreck */

const r2 = x => Math.round(x * 100) / 100, U = (id, n) => KRAND.unit(KRAND.child(D.SEED + 7, id + '/' + n)), pick = (a, id, n) => a[Math.floor(a.length * U(id, n))];

/* ---- the ground ---- */
function ground(P) {
  const G = D.grid(P, CLEAR), { x0, z0, nx, nz, B } = G, W = new Uint8Array(nx * nz);          /* W: 0 shut, else what a metre costs: dearer along a wall */
  for (const p of P.pieces) if (p.use === 'gate') { const r = Math.ceil(Math.hypot(p.w, p.d) / 2 + 1); for (let i = Math.round(p.s) - r; i <= p.s + r; i++) for (let j = Math.round(p.c) - r; j <= p.c + r; j++) { const s = i - p.s, c = j - p.c;
    if (Math.abs(s * p.fc - c * p.fs) <= p.w / 2 + CLEAR && Math.abs(s * p.fs + c * p.fc) <= p.d / 2 + CLEAR) B[(i - x0) * nz + j - z0] = 0; } }                       /* a gate's way through is the one it is drawn with */
  const drawn = JSON.parse(fs.readFileSync(SOLID, 'utf8')).runs; for (let i = 0; i < drawn.length; i += 2) B.fill(1, drawn[i], drawn[i] + drawn[i + 1]);                /* and what the scene found solid that no record has a size for: a heap's loose sheets, a crane's legs */
  for (const p of P.pieces) if (p.key && !['wall', 'gate'].includes(p.use) && p.step == null) { const d = D.door(p); B[Math.round(d[0] - x0) * nz + Math.round(d[1] - z0)] = 0; }
  for (let i = 1; i < nx - 1; i++) for (let j = 1; j < nz - 1; j++) { const a = i * nz + j; if (B[a]) continue; let n = 0; for (const b of [a - nz, a + nz, a - 1, a + 1, a - nz - 1, a - nz + 1, a + nz - 1, a + nz + 1]) n += B[b]; W[a] = n ? 9 : 5; }
  const at = q => Math.round(q[0] - x0) * nz + Math.round(q[1] - z0), pt = a => [x0 + Math.floor(a / nz), z0 + a % nz];
  const near = (q, S) => { const a = at(q), W = S || G.W; if (W[a]) return a; for (let r = 1; r < 7; r++) { let best = 0, bd = 1e9; for (let i = -r; i <= r; i++) for (let j = -r; j <= r; j++) { const b = a + i * nz + j, e = pt(b), d = Math.hypot(e[0] - q[0], e[1] - q[1]); if (W[b] && d < bd) { bd = d; best = b; } } if (best) return best; } return 0; };
  const see = (p, q) => { const n = Math.ceil(Math.hypot(q[0] - p[0], q[1] - p[1]) * 4); for (let i = 0; i <= n; i++) if (!W[at([p[0] + (q[0] - p[0]) * i / n, p[1] + (q[1] - p[1]) * i / n])]) return false; return true; };
  return Object.assign(G, { W, at, pt, near, see });
}
/* the cheapest ways from one cell to many: a bucket queue, stopped when the last of them is reached */
function ways(G, from, to) {
  const { W, nz } = G, N = W.length, far = new Int32Array(N).fill(1 << 30), by = new Int32Array(N), left = new Set(to), Q = []; far[from] = 0; Q[0] = [from]; left.delete(from);
  const step = [[-1, 2], [1, 2], [-nz, 2], [nz, 2], [-nz - 1, 3], [-nz + 1, 3], [nz - 1, 3], [nz + 1, 3]];
  for (let d = 0; d < Q.length && left.size; d++) { const L = Q[d]; if (!L) continue; for (const a of L) { if (far[a] !== d) continue; left.delete(a);
    for (let k = 0; k < 8; k++) { const o = step[k][0], b = a + o; if (!W[b] || (k > 3 && (!W[a + (o < 0 ? -nz : nz)] || !W[a + (k % 2 ? 1 : -1)]))) continue; const e = d + W[b] * step[k][1]; if (e < far[b]) { far[b] = e; by[b] = a; (Q[e] || (Q[e] = [])).push(b); } } } Q[d] = null; }
  return to.map(t => { if (far[t] === 1 << 30) return null; const c = [t]; while (c[c.length - 1] !== from) c.push(by[c[c.length - 1]]); return c.reverse().map(G.pt); });
}
/* fewer points: a straight piece wherever it strays under 0.7 m from the way found, over open ground */
function straight(G, L) {
  const out = [L[0]]; for (let i = 0; i < L.length - 1;) { let j = Math.min(L.length - 1, i + 60); for (; j > i + 1; j--) { const a = L[i], b = L[j], x = b[0] - a[0], y = b[1] - a[1], m = Math.hypot(x, y) || 1;
    if (L.slice(i + 1, j).every(q => Math.abs((q[0] - a[0]) * y - (q[1] - a[1]) * x) / m < 0.7) && G.see(a, b)) break; } out.push(L[j]); i = j; } return out;
}
const long = L => { let d = 0; for (let i = 1; i < L.length; i++) d += Math.hypot(L[i][0] - L[i - 1][0], L[i][1] - L[i - 1][1]); return d; };

/* ---- up the end cap: from a place on step k down to the ground at the foot of the great stair ---- */
const FOOT = D.capAt(0, -6);
const flight = k => [[...D.capAt(0, (k + 1) * TREAD + 0.2), BASE + (k + 1) * RISE], [...D.capAt(0, (k + 1) * TREAD - 13.1), BASE + k * RISE]];
function down(q) {                                                              /* q: {step, along, up}; the walk, last point first on the ground */
  const y = BASE + q.step * RISE, L = [[...D.capAt(q.along, q.up), y]], n = Math.ceil(Math.abs(q.along) / 15); for (let i = n; i >= 0; i--) L.push([...D.capAt(q.along * i / n, q.step * TREAD + 3.2), y]);          /* the step is a bow */
  for (let k = q.step - 1; k >= 0; k--) L.push(...flight(k)); L.push([...D.capAt(0, 0.4), BASE], [...D.capAt(0, -5.2), 0]); return L;
}
function across(a, b) {                                                         /* from one place on the steps to another */
  const tail = q => 2 * q.step + 2, hi = a.step >= b.step ? a : b, lo = hi === a ? b : a, H = down(hi), L = down(lo);                  /* what each has below its own step */
  const way = H.slice(0, H.length - tail(lo)).concat(L.slice(0, L.length - tail(lo)).reverse()); return hi === a ? way : way.reverse();
}

/* ---- who lives here ---- */
function people(P) {
  const C = require('vm').createContext({}); for (const f of ['core/rand/08-core-rand.js'].concat(fs.readdirSync(path.join(ROOT, 'core/names')).filter(f => /^\d\d-.*\.js$/.test(f)).sort().map(f => 'core/names/' + f)))
    require('vm').runInContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), C); const names = C.KNAMES, folk = [];
  for (const p of P.pieces) for (let n = 0; n < p.live; n++) { const id = p.id + '-r' + n, ranger = p.use === 'ranger post', kid = !ranger && n > 1 && U(id, 'age') < 0.40;
    const age = kid ? 3 + Math.floor(10 * U(id, 'yr')) : 17 + Math.floor((n < 2 ? 34 : 50) * U(id, 'yr')), sex = n < 2 && !ranger ? 'mf'[(n + (U(p.id, 'first') < 0.5 ? 1 : 0)) % 2] : U(id, 'sex') < 0.5 ? 'm' : 'f';
    folk.push({ id, name: names.person('yuni', 'krator', id, { sex }).typed, sex, age, home: p.id, job: kid ? 'child' : null, tier: 'peasant', pace: r2(0.9 + 0.2 * U(id, 'pace')) }); }
  return folk;
}

/* ---- the town at work ---- */
function plan() {
  const P = JSON.parse(fs.readFileSync(D.OUT, 'utf8')), rooms = JSON.parse(fs.readFileSync(R.OUT, 'utf8')), G = ground(P), folk = people(P), byId = {}; P.pieces.forEach(p => { byId[p.id] = p; });
  const of = u => P.pieces.filter(p => p.use === u), key = (u, k) => of(u).filter(p => p.key === k), room = p => rooms.rooms[rooms.of[p.key + '#' + p.v + '|' + p.use]];
  const spots = (p, act) => { const r = room(p); return r ? r.layouts[0].routes.map((q, i) => q.act === act ? i : -1).filter(i => i >= 0) : []; };
  /* where a door's own way meets the street: past the foot of its steps, or out of the gap in its yard wall */
  const street = p => { const r = room(p), d = r && r.door, [x, z] = !d ? [0, p.d / 2 + 1.2] : d.way.length ? d.way[d.way.length - 1] : [d.stair[0], Math.max(d.stair[1] + 0.7, p.d / 2 + 1.2)]; return [p.s + z * p.fs + x * p.fc, p.c + z * p.fc - x * p.fs]; };
  const stepOf = p => p.step == null ? null : { step: p.step, along: (+p.id.split('-')[3] - 35) * 10, up: p.step * TREAD + 13 - p.d / 2 - 1.2 }, doorOf = p => { const t = stepOf(p); return t ? { step: t } : { q: G.pt(G.near(street(p), S)) }; };
  /* only ground the road reaches */
  const S = new Uint8Array(G.W.length), GATE = D.tubeAt(0, -200), Q = [G.near(GATE)]; S[Q[0]] = 1; for (let n = 0; n < Q.length; n++) for (const b of [Q[n] - 1, Q[n] + 1, Q[n] - G.nz, Q[n] + G.nz]) if (G.W[b] && !S[b]) { S[b] = 1; Q.push(b); }
  /* n places to stand between a and b metres of q, 1.5 m apart, off the ways and never in anyone's door */
  const doors = new Set(); for (const p of P.pieces) if (!['wall', 'gate'].includes(p.use) && p.step == null) for (const d of [G.at(D.door(p)), G.at(street(p))]) for (let i = -1; i <= 1; i++) for (let j = -1; j <= 1; j++) doors.add(d + i * G.nz + j);
  const used = new Set(), take = a => { for (let i = -1; i <= 1; i++) for (let j = -1; j <= 1; j++) used.add(a + i * G.nz + j); };
  const stand = (q, n, a, b, seed, sees) => { const L = []; for (let i = -Math.ceil(b); i <= b; i++) for (let j = -Math.ceil(b); j <= b; j++) { const e = [Math.round(q[0]) + i, Math.round(q[1]) + j], d = Math.hypot(e[0] - q[0], e[1] - q[1]), c = G.at(e); if (d >= a && d <= b && S[c] && !used.has(c) && !doors.has(c) && (!sees || G.see(e, q))) L.push([d + (b - a) * 0.8 * U(seed, i + ',' + j), e, c]); }
    L.sort((x, y) => x[0] - y[0]); const out = []; for (const [, e, c] of L) { if (out.length === n) break; if (used.has(c)) continue; take(c); out.push(e); } return out; };
  const face = (at, to) => { const x = to[0] - at[0], y = to[1] - at[1], m = Math.hypot(x, y) || 1; return [r2(x / m), r2(y / m)]; };
  const yard = (at, to, clip) => ({ k: 'yard', at, f: face(at, to), clip });

  const work = [];                                                              /* {job, tier, near: where it is, stay, shift} most wanted first */
  const post = (job, tier, stay, near, more) => work.push(Object.assign({ job, tier, stay, near }, more));
  /* those who live over the shop */
  for (const p of of('tavern').concat(of('shop'), of('tube market'), of('works'), of('waypost'))) { const use = spots(p, 'use'), job = { tavern: 'taverner', shop: 'shopkeeper', 'tube market': 'shopkeeper', works: 'smith', waypost: 'assessor' }[p.use], out = stand(D.door(p), 3, 2.4, 6, p.id);
    for (const i of use.slice(0, p.use === 'tavern' ? 4 : 3)) post(job, p.use === 'waypost' ? 'geomancer' : 'trade', { k: 'room', p: p.id, i }, p, { own: p.id, late: p.use === 'tavern' });
    out.forEach((q, i) => post(p.use === 'waypost' ? 'tax clerk' : p.use === 'works' ? 'smith' : 'porter', p.use === 'waypost' ? 'geomancer' : 'peasant', yard(q, D.door(p), p.use === 'waypost' ? pick(['hold_astrolabe_sight', 'ual_talk', 'talk_open'], p.id, i) : p.use === 'works' ? pick(['saw', 'craft_bench', 'ual_repair'], p.id, i) : pick(['ual_pickup_table', 'sweep', 'caravan_unload_crate', 'talk_open'], p.id, i)), p, { own: p.id })); }
  /* the stalls: a keeper between the counter and the stock */
  P.stalls.forEach(p => { const x = [p.fc, -p.fs], z = 0.05, in_ = [p.s + p.fs * z, p.c + p.fc * z], side = [-1, 1].map(e => [in_[0] + x[0] * e * (p.w / 2 + 1), in_[1] + x[1] * e * (p.w / 2 + 1)]).map(q => G.near(q, S)).filter(a => a)[0]; if (side)
    post('stallholder', 'trade', { k: 'yard', at: in_.map(r2), f: [p.fs, p.fc], clip: pick(['talk_open', 'ual_talk', 'give', 'ual_pickup_table'], p.id, 'c'), by: G.pt(side) }, p); });
  /* the breakers' yard, and what is carried out of it */
  const cut = ['hookfleet_salvage_torch_cut', 'dig', 'saw', 'hookfleet_salvage_torch_cut', 'quarry_wedge_maul', 'ual_repair'];
  P.heaps.forEach(h => stand([h.s, h.c], 5, h.r * SPILL + 0.3, h.r * SPILL + 3, h.id).forEach((q, i) => post('breaker', 'peasant', yard(q, [h.s, h.c], pick(cut, h.id, i)), h)));
  for (const p of of('breaking')) stand(D.door(p), 8, 1, 9, p.id).forEach((q, i) => post('breaker', 'peasant', yard(q, [p.s, p.c], pick(cut, p.id, i)), p));
  for (const p of of('sorting')) stand(D.door(p), 9, 1, 9, p.id).forEach((q, i) => post('sorter', 'peasant', yard(q, [p.s, p.c], pick(['craft_bench', 'collect', 'net_stack', 'ual_pickup_table', 'pick_up'], p.id, i)), p));
  const beat = (a, b, o) => ({ k: 'beat', from: a, end: b, out: o.out, back: o.back || 'walk', a: o.a, b: o.b, rest: o.rest || 0.25 }), carry = ['walk_sack', 'walk_carry', 'pull_handcart', 'walk_shoulder_basket'];
  const sinks = of('store').concat(of('works'), of('waypost'), of('waypost'), of('tube market').slice(0, 12));
  P.heaps.forEach(h => stand([h.s, h.c], 3, h.r * SPILL + 0.5, h.r * SPILL + 5, h.id + 'h').forEach((q, i) => { const to = pick(sinks, h.id, 'to' + i), e = stand(D.door(to), 1, 2, 7, h.id + i)[0]; if (e) post('hauler', 'peasant', beat({ q }, { q: e }, { out: pick(carry, h.id, 'c' + i), a: 'ual_pickup_table', b: 'caravan_unload_crate' }), h); }));
  for (const p of of('store').concat(of('granary'), key('ranger post', 'swamp_storehouse'))) stand(D.door(p), 3, 2, 6, p.id).forEach((q, i) => post('storehand', 'peasant', yard(q, D.door(p), pick(['caravan_unload_crate', 'write', 'net_stack'].filter(c => c !== 'write'), p.id, i)), p));
  for (const p of of('cistern')) stand(D.door(p), 5, 1, 6, p.id).forEach((q, i) => { const h = of('home').filter(x => x.step == null).map(x => [Math.hypot(x.s - p.s, x.c - p.c), x]).sort((x, y) => x[0] - y[0])[Math.floor(8 + 40 * U(p.id, i))][1], e = stand(D.door(h), 1, 1.6, 5, p.id + i)[0]; if (e) post('water carrier', 'peasant', beat({ q }, { q: e }, { out: 'walk_yoke', a: 'well_draw_water', b: 'ual_water', rest: 0.2 }), p); });
  for (const p of of('caravan hall').concat(of('town hall'))) { spots(p, 'use').slice(0, 3).forEach(i => post(p.use === 'town hall' ? 'town clerk' : 'caravan factor', 'trade', { k: 'room', p: p.id, i }, p)); stand(D.door(p), 4, 2.4, 9, p.id).forEach((q, i) => post('caravan hand', 'peasant', yard(q, D.door(p), pick(['caravan_unload_crate', 'camel_load_lift', 'talk_open'], p.id, i)), p)); }
  /* the fields over the homes, wherever the plate runs whole from the stair */
  const cells = new Set(JSON.parse(fs.readFileSync(D.STEPS, 'utf8')).cells.map(q => q.join())), field = [];
  for (let k = 4; k <= 8; k++) for (const e of [-1, 1]) for (let j = 1; j < 14 && cells.has([k, 35 + e * j].join()) && cells.has([k, 35].join()); j++) if (j > 1 && j % 2) field.push({ step: k, along: e * j * 10 + 3 * (U('f' + k + e + j, 'x') - 0.5), up: k * TREAD + 3.2 });
  field.forEach((t, i) => post('field hand', 'peasant', { k: 'yard', on: t, f: [Math.cos(25 * Math.PI / 180), -Math.sin(25 * Math.PI / 180)].map(r2), clip: pick(['ual_harvest', 'ual_plant', 'foot_plough_dig', 'ual_water'], 'field' + i, 'c') }, { s: FOOT[0], c: FOOT[1] }));

  /* the rangers: gates, towers, board and hall by day and by night, and three pairs walking the streets */
  const watch = []; for (const p of of('gate')) stand(D.door(p), 2, 1.5, 6, p.id).forEach((q, i) => watch.push(yard(q, [q[0] + p.fs * 9, q[1] + p.fc * 9], pick(['guard_spear_rest', 'ual_arms_folded'], p.id, i))));
  for (const k of ['ysc_watch_tower', 'ysc_bounty_board', 'ysc_rangers_hall']) for (const p of key('ranger post', k)) stand(D.door(p), 2, 1.5, 5, p.id).forEach((q, i) => watch.push(yard(q, [q[0] + p.fs * 9, q[1] + p.fc * 9], i ? 'ual_arms_folded' : 'guard_spear_rest')));
  for (const p of of('waypost')) stand(D.door(p), 2, 3, 7, p.id + 'w').forEach(q => watch.push(yard(q, [q[0] + p.fs * 9, q[1] + p.fc * 9], 'guard_spear_rest')));
  const main = P.streets[0].line, hall = P.streets[1].line, far = [main[2], main[main.length - 2], hall[1], hall[hall.length - 2]].map(q => stand(q, 2, 1, 5, 'beat' + r2(q[0])));
  for (const [a, b] of [[0, 1], [2, 3], [0, 3]]) for (const i of [0, 1]) if (far[a][i] && far[b][i]) watch.push(beat({ q: far[a][i] }, { q: far[b][i] }, { out: 'walk', a: 'ual_arms_folded', b: 'ual_arms_folded', rest: 0.15 }));
  const rangers = folk.filter(q => byId[q.home].use === 'ranger post'); rangers.forEach((q, i) => { q.tier = ['trooper', 'trooper', 'yuni_outback_scout', 'sentinel', 'yuni_comms_ranger'][i % 5]; q.job = 'ranger'; q.night = i >= watch.length; q.work = watch[q.night ? i - watch.length : i] || null; });

  /* hands to work: a shop's own people first, then the nearest who has none */
  const idle = folk.filter(q => !q.job), spare = new Set(idle), at = q => byId[q.home], give = (w, q) => { q.job = w.job; q.tier = w.tier; q.work = w.stay; q.late = w.late; spare.delete(q); };
  for (const w of work.filter(w => w.own)) { const q = idle.find(q => spare.has(q) && q.home === w.own); if (q) give(w, q); else w.open = true; }
  for (const p of of('home')) { const q = idle.filter(q => spare.has(q) && q.home === p.id).sort((a, b) => b.age - a.age)[0]; if (q && folk.some(k => k.home === p.id && k.job === 'child')) { q.job = 'householder'; spare.delete(q); } }   /* somebody stays with the children */
  const cell = q => at(q).step ? FOOT : [at(q).s, at(q).c];
  for (const w of work.filter(w => !w.own || (w.open && ['tavern', 'waypost', 'works'].includes(byId[w.own].use)))) { let best = null, bd = Infinity; for (const q of spare) { const c = cell(q), d = Math.hypot(c[0] - w.near.s, c[1] - w.near.c) + 40 * U(q.id, 'fit'); if (d < bd) { bd = d; best = q; } } if (best) give(w, best); }
  for (const q of spare) { if (q.age < 58 && U(q.id, 'out') < SALVAGE) { q.job = 'salvor'; q.work = { k: 'away' }; } else q.job = 'householder'; }

  /* ---- the rooms people keep, and the day ---- */
  const lodge = of("breakers' lodge")[0], bunks = lodge ? spots(lodge, 'sleep').map(i => ({ p: lodge.id, i })) : [], taps = []; for (const p of of('tavern').concat(of('caravan hall'), of('town hall'))) for (const i of spots(p, 'sit')) taps.push({ k: 'room', p: p.id, i });
  const want = new Map(), paths = [], pin = s => { if (s.k === 'room' || s.k === 'shut') return doorOf(byId[s.p]); if (s.k === 'yard') return s.on ? { step: s.on } : { q: s.by || s.at }; if (s.k === 'beat') return s.from; return { q: G.pt(G.near(GATE)) }; };
  const name = e => e.step ? 'u' + [e.step.step, e.step.along, e.step.up].map(r2).join() : 'g' + e.q.join(), way = (a, b) => { const m = name(a), n = name(b); if (m === n) return 0; if (want.has(n + '|' + m)) return -want.get(n + '|' + m); if (!want.has(m + '|' + n)) { want.set(m + '|' + n, paths.length + 1); paths.push([a, b]); } return want.get(m + '|' + n); };
  const mark = P.stalls.map(p => ({ p, L: stand([p.s + p.fs * (p.d / 2 + 0.9), p.c + p.fc * (p.d / 2 + 0.9)], 3, 0, 2.2, p.id + 'b') })).filter(m => m.L.length), here = {}; folk.forEach(q => (here[q.home] || (here[q.home] = [])).push(q));
  for (const hid in here) { const p = byId[hid], L = here[hid], bed = spots(p, 'sleep'), sit = spots(p, 'sit'), use = spots(p, 'use'), shut = { k: 'shut', p: hid }, beds = bed.flatMap(i => [{ k: 'room', p: hid, i, side: -1 }, { k: 'room', p: hid, i, side: 1 }]);
    const own = p.step ? [] : stand(D.door(p), Math.min(L.length, 6), 1.8, 5.5, hid + 'y', true), mid = own.length ? own.reduce((a, q) => [a[0] + q[0] / own.length, a[1] + q[1] / own.length], [0, 0]) : null; let nb = 0, ns = 0, nu = 0, ny = 0;
    const barrack = p.use === 'ranger post' ? key('ranger post', 'ysc_barracks') : null;
    L.forEach((q, i) => {
      const u = n => U(q.id, n); let sleep = beds[nb] ? beds[nb++] : shut; if (barrack) { const b = barrack.flatMap(b => spots(b, 'sleep').map(i => ({ k: 'room', p: b.id, i, side: 0 }))), n = rangers.filter(r => r.night === q.night).indexOf(q); sleep = b[n] || shut; }   /* the night watch has the day watch's cots */
      if (sleep === shut && q.job === 'breaker' && bunks.length) sleep = Object.assign({ k: 'room', side: 0 }, bunks.shift());
      const keeps = ['shop', 'tube market', 'tavern', 'works', 'waypost'].includes(p.use), rest = !keeps && sit[ns] != null ? { k: 'room', p: hid, i: sit[ns++] } : shut, chore = !keeps && q.job === 'householder' && use[nu] != null ? { k: 'room', p: hid, i: use[nu++] } : null;
      const out = own[ny] ? yard(own[ny++], mid, q.age < 17 ? pick(['wave', 'ual_talk', 'cheer', 'sit_crosslegged'], q.id, 'p') : pick(['ual_talk', 'talk_open', 'laugh_stand', 'sit_crosslegged'], q.id, 'e')) : rest;
      const busy = own.length && out !== rest ? Object.assign({}, out, { clip: pick(['sweep', 'beat_rug', 'ual_carry', 'mend_net', 'collect'], q.id, 'b') }) : rest, day = [], go = (h, s) => day.push([h, s]);
      if (q.job === 'child') { go(7 + u(1), out); go(12 + 0.6 * u(2), rest); go(13.5 + u(3), out); go(18.6 + 0.8 * u(4), rest); go(20 + 0.8 * u(5), sleep); }
      else if (q.job === 'householder') { go(5.8 + u(1), chore || busy); const m = u('m') < 0.75 ? pick(mark, q.id, 'st') : null, s = m && m.L.pop(); if (s) { go(8 + 5 * u(2), yard(s, [m.p.s, m.p.c], pick(['ual_talk', 'take', 'argue', 'ual_pickup_table'], q.id, 'by'))); go(null, chore || busy); } go(17.6 + u(3), out); go(20 + u(4), rest); go(21 + 0.8 * u(5), sleep); }
      else if (q.night) { go(4.9 + 0.3 * u(1), rest); go(7 + u(2), sleep); go(15 + u(3), rest); if (q.work) go(17.4 + 0.2 * u(4), q.work); }
      else if (q.job === 'taverner') { go(8 + u(1), busy); if (q.work) go(10 + u(2), q.work); go(23 + 0.6 * u(3), sleep); }
      else { const t = taps.length && !['ranger', 'taverner'].includes(q.job) && !q.late && u('tap') < 0.09 ? taps.shift() : null; go((q.job === 'ranger' ? 5.0 : 5.3) + 0.4 * u(1), rest); if (q.work) go((q.job === 'ranger' ? 5.6 : 6.0) + 1.2 * u(2) * (q.job === 'ranger' ? 0.2 : 1), q.work); if (t) go(17 + 0.8 * u(3), t); go(t ? 20.6 + u(4) : q.job === 'ranger' ? 16.8 + 0.2 * u(3) : 17 + 1.2 * u(3), t ? sleep : out); if (!t) { go(20 + u(4), rest); go(21 + 0.8 * u(5), sleep); } }
      q.day = day; }); }

  /* the paths between them all */
  const err = [];
  for (const q of folk) { const d = q.day; for (let i = 0; i < d.length; i++) { const from = d[(i + d.length - 1) % d.length][1]; d[i][2] = way(pin(from), pin(d[i][1])); } }
  for (const s of new Set(folk.flatMap(q => q.day.map(d => d[1])))) if (s.k === 'beat') { s.to = way(s.from, s.end); }
  const legs = new Map(), done = paths.map(([a, b], i) => { if (a.step && b.step) return across(a.step, b.step); const s = a.step ? FOOT : a.q, t = b.step ? FOOT : b.q, k = G.near(s), e = G.near(t); if (!legs.has(k)) legs.set(k, []); legs.get(k).push([i, e]); return null; });
  for (const [k, L] of legs) { const got = ways(G, k, L.map(q => q[1])); L.forEach(([i], n) => { if (!got[n]) { err.push(name(paths[i][0]) + ' to ' + name(paths[i][1])); done[i] = [G.pt(k), G.pt(L[n][1])]; return; } const w = straight(G, got[n]), [a, b] = paths[i]; done[i] = (a.step ? down(a.step) : []).concat(w, b.step ? down(b.step).reverse() : []); }); }
  /* a shopper leaves an hour after getting there; nobody sets out before they have arrived */
  const len = done.map(long); let late = 0;
  for (const q of folk) { const at = i => q.day[(i + q.day.length - 1) % q.day.length][1], T = i => ((len[Math.abs(q.day[i][2]) - 1] || 0) + (at(i).k === 'beat' ? len[Math.abs(at(i).to) - 1] : 0)) / (WALK * q.pace);       /* off a beat: first back along it */
     const set = () => q.day.forEach((d, i) => { if (d[0] == null) d[0] = q.day[i - 1][0] + T(i - 1) + 0.6 + 0.8 * U(q.id, 'shop'); const by = i ? q.day[i - 1][0] + T(i - 1) + 0.25 : 0; if (d[0] < by) { d[0] = by; late++; } d[0] = r2(d[0]); });
     const plain = q.day.map(d => d[0]); set(); if (q.day[q.day.length - 1][0] < 23.9) continue;
     const n = paths.length; q.day.splice(2, 1); q.day.forEach((d, i) => { d[0] = plain[i]; }); q.day[2][2] = way(pin(q.day[1][1]), pin(q.day[2][1])); if (paths.length > n) throw new Error('no way home for ' + q.id); q.day[2][0] = Math.min(plain[2], 23.2 - T(2)); set(); }      /* a long haul leaves no evening for the taps or the stalls: straight home, and in time to sleep */
  const seen = new Map(), stays = [], num = s => { const t = Object.assign({}, s); delete t.from; delete t.end; delete t.by; if (t.on) { t.at = [...D.capAt(t.on.along, t.on.up), BASE + t.on.step * RISE]; delete t.on; } if (t.at) t.at = t.at.map(r2); const j = JSON.stringify(t); if (!seen.has(j)) { seen.set(j, stays.length); stays.push(t); } return seen.get(j); };
  const out = folk.map(q => ({ id: q.id, name: q.name, sex: q.sex, age: q.age, home: q.home, job: q.job, tier: q.job === 'child' ? 'child' : q.tier, pace: q.pace, day: q.day.map(d => [d[0], num(d[1]), d[2]]) }));
  return { doc: { version: 1, note: 'openworld/kyrene-fall/tools/darling-people.js; read by kf_people.gd', walk: r2(WALK), paths: done.map(L => L.map(q => q.map(r2))), stays, people: out }, err, late, G };
}
const write = doc => { const line = L => '[\n' + L.map(x => JSON.stringify(x)).join(',\n') + '\n]'; return '{"version":1,"note":' + JSON.stringify(doc.note) + ',"walk":' + doc.walk + ',"paths":' + line(doc.paths) + ',"stays":' + line(doc.stays) + ',"people":' + line(doc.people) + '}\n'; };
module.exports = { plan, write, OUT, WALK, long };
if (require.main !== module) return;
const { doc, err, late } = plan(), by = {}; doc.people.forEach(q => { by[q.job] = (by[q.job] || 0) + 1; });
const text = write(doc);
if (process.argv.includes('--check')) { const ok = fs.existsSync(OUT) && fs.readFileSync(OUT, 'utf8') === text; console.log(ok ? 'darling-people.json is current' : 'STALE darling-people.json'); process.exit(ok ? 0 : 1); }
fs.writeFileSync(OUT, text);
console.log(doc.people.length + ' people,', JSON.stringify(by)); console.log(doc.paths.length + ' paths, longest ' + Math.round(Math.max(...doc.paths.map(long))) + ' m,', doc.stays.length + ' stays,', Math.round(text.length / 1024) + ' KB; no way for', err.length, err.slice(0, 5), '; put off for the walk', late);
