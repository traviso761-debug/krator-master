#!/usr/bin/env node
/* kits/yuni/tests/test-sites.js: the Yuni sites' records (extra/59s-yu-sites-record.js, YSITES; openworld/PLAN-YUNI-SITES.md 4.1
   and 4.2): Ranger HQ and Lasso keep their rules, the records are the same on every run, and each rule catches its fault.
     node kits/yuni/tests/test-sites.js */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
const Y = require(path.join(__dirname, '..', 'extra', '59s-yu-sites-record.js'));

const H = Y.rangerHQ(), L = Y.lasso();
T.ok('Ranger HQ keeps every rule', Y.check(H).length === 0, Y.check(H).join(' | '));
T.ok('Lasso keeps every rule', Y.check(L).length === 0, Y.check(L).join(' | '));
T.ok('the records are the same on every run', JSON.stringify(Y.rangerHQ()) === JSON.stringify(H) && JSON.stringify(Y.lasso()) === JSON.stringify(L));
T.ok('every piece id is unique and stable', new Set(H.pieces.concat(L.pieces).map(p => p.id)).size === H.pieces.length + L.pieces.length);
T.ok('Ranger HQ has its parts: hall, gate, six towers, stores, salvage, bounty board, caravan yard',
  ['hall', 'gate', 'stores', 'salvage', 'bounty-board', 'cistern', 'smithy', 'surgeon', 'barracks'].every(r => H.pieces.some(p => p.role === r)) &&
  H.pieces.filter(p => p.key === 'site_watch_tower').length === 6 && H.yards.some(y => y.group === 'caravan-yard'));
T.ok('Lasso has two compounds of its keepers and one well', ['guild', 'geomancers'].every(g => L.pieces.some(p => p.group === g && p.role === 'gate')) &&
  L.pieces.filter(p => p.kind === 'well').length === 1 && L.well.keepers.join() === 'guild,geomancers');
T.ok('the one Gaudi building is civic (the Rangers\' hall)', H.pieces.filter(p => p.key === 'site_rangers_hall').length === 1);

const clone = S => JSON.parse(JSON.stringify(S));
T.neg('a building on the parade is caught', S => Y.check(S).length === 0,
  (() => { const S = clone(H); S.pieces.push(Object.assign({}, S.pieces.find(p => p.key === 'site_family_row'), { id: 'x', x: 0, z: 0 })); return S; })(), clone(H));
T.neg('two buildings on one footprint are caught', S => Y.check(S).length === 0,
  (() => { const S = clone(H); const a = S.pieces.find(p => p.role === 'smithy'); S.pieces.push(Object.assign({}, a, { id: 'x', x: a.x + 3 })); return S; })(), clone(H));
T.neg('a tall piece in a tower\'s line east is caught', S => !Y.check(S).some(s => /looks east/.test(s)),
  (() => { const S = clone(H); const t = S.pieces.find(p => p.key === 'site_watch_tower' && p.x > 60); S.pieces.push(Object.assign({}, t, { id: 'x', key: 'rich_tower_house', kind: 'building', x: t.x + 25, w: 14, d: 14, h: 29 })); return S; })(), clone(H));
T.neg('a gate that does not face the road is caught', S => !Y.check(S).some(s => /one gate/.test(s)),
  (() => { const S = clone(H); S.pieces.find(p => p.role === 'gate').ry = 0; return S; })(), clone(H));
T.neg('a house crossing the fort wall is caught', S => !Y.check(S).some(s => /crosses/.test(s)),
  (() => { const S = clone(H); S.pieces.find(p => p.role === 'surgeon').z = 50; return S; })(), clone(H));
T.neg('the compounds pushed together are caught', S => !Y.check(S).some(s => /apart/.test(s)),
  (() => { const S = clone(L); S.pieces.filter(p => p.group === 'geomancers').forEach(p => { p.x -= 70; }); return S; })(), clone(L));
T.neg('a well owned by one keeper is caught', S => !Y.check(S).some(s => /one well/.test(s)),
  (() => { const S = clone(L); S.pieces.find(p => p.kind === 'well').group = 'guild'; return S; })(), clone(L));
T.neg('a well beside one compound is caught', S => !Y.check(S).some(s => /between/.test(s)),
  (() => { const S = clone(L); S.pieces.filter(p => p.kind === 'well' || (p.role === 'trough')).forEach(p => { p.x -= 22; }); return S; })(), clone(L));
T.done();
