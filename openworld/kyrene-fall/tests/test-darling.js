#!/usr/bin/env node
/* Darling's plan (openworld/kyrene-fall/tools/darling.js): the committed records are what the planner writes, and the town they describe
   holds two thousand people who can all walk home.   node openworld/kyrene-fall/tests/test-darling.js */
'use strict';
const fs = require('fs'), T = require('../../../tools/ktest.js')(__filename), D = require('../tools/darling.js');
const text = fs.readFileSync(D.OUT, 'utf8'), P = JSON.parse(text), copy = () => JSON.parse(text), cells = JSON.parse(fs.readFileSync(D.STEPS, 'utf8')).cells;
const of = use => P.pieces.filter(p => p.use === use), withPiece = (id, fn) => { const Q = copy(); fn(Q.pieces.find(p => p.id === id), Q); return Q; };
const home = of('home').find(p => p.step == null);

T.ok('the committed plan is what the planner writes', JSON.stringify(D.build().P) + '\n' === text, 'run node openworld/kyrene-fall/tools/darling.js');
T.ok('ids are unique', new Set(P.pieces.map(p => p.id)).size === P.pieces.length);
T.ok('two thousand people', Math.abs(D.people(P) - 2000) <= 12, 'got ' + D.people(P));
T.ok('rangers have beds for sixty', of('ranger post').reduce((a, p) => a + p.live, 0) >= 60);
for (const u of ['waypost', 'town hall', 'caravan hall', 'granary', 'tavern', 'works', 'cistern', 'breaking', 'sorting']) T.ok('the town has its ' + u, of(u).length > 0);
T.neg('no two buildings overlap', Q => D.clashes(Q).length === 0, withPiece(home.id, (p, Q) => { const o = Q.pieces.find(q => q.use === 'waypost'); p.s = o.s; p.c = o.c; }), P);
T.neg('no building stands in a wreck', Q => D.inWreck(Q).length === 0, withPiece(home.id, p => { [p.s, p.c] = D.tubeAt(-100, 33); }), P);
T.neg('homes on the steps stand on whole plate', c => D.offPlate(P, c).length === 0, cells.filter(q => q[0] !== 2), cells);
T.neg('every door is reached on foot from the road', Q => D.unreached(Q).length === 0,
  withPiece('dl-gate-g', (p, Q) => { Q.pieces.filter(q => q.use === 'gate').forEach(q => { q.use = 'wall'; }); }), P);

/* the dressing: what stands in the streets */
const dress = Q => [].concat(Q.stalls, Q.goods, Q.carts, Q.posts), withDress = (k, i, fn) => { const Q = copy(); fn(Q[k][i], Q); return Q; };
const segD = (q, a, b) => { const x = b[0] - a[0], y = b[1] - a[1], t = Math.max(0, Math.min(1, ((q[0] - a[0]) * x + (q[1] - a[1]) * y) / (x * x + y * y))); return Math.hypot(q[0] - a[0] - x * t, q[1] - a[1] - y * t); };
const lineD = (q, L) => Math.min(...L.slice(1).map((b, i) => segD(q, L[i], b)));
T.ok('stalls, goods, carts and lamps are all there', P.stalls.length > 80 && P.goods.length > 300 && P.carts.length > 25 && P.posts.length > 40 && P.sails.length > 4, [P.stalls, P.goods, P.carts, P.posts, P.sails].map(a => a.length).join());
T.ok('dressing ids are unique', new Set(dress(P).map(p => p.id)).size === dress(P).length);
T.neg('no dressing stands in a building or in other dressing', Q => D.clashes({ pieces: Q.pieces.concat(dress(Q)) }).length === 0, withDress('stalls', 0, (p, Q) => { const o = Q.pieces.find(q => q.use === 'waypost'); p.s = o.s; p.c = o.c; }), P);
T.neg('the middle of every street is clear', Q => dress(Q).every(p => p.step != null || Q.streets.every(L => lineD([p.s, p.c], L.line) > 2.2)), withDress('carts', 0, (p, Q) => { [p.s, p.c] = Q.streets[0].line[2]; }), P);
T.neg('the middle of every lane is clear', Q => dress(Q).every(p => p.step != null || Q.lanes.every(L => lineD([p.s, p.c], L) > 1.2)), withDress('goods', 0, (p, Q) => { delete p.step; [p.s, p.c] = Q.lanes[0][1]; }), P);
T.neg('no bed is more than full', Q => Q.stalls.concat(Q.goods).every(p => p.fill > 0 && p.fill <= 1), withDress('goods', 0, p => { p.fill = 1.2; }), P);
T.done();
