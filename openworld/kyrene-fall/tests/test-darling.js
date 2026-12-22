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
T.done();
