#!/usr/bin/env node
/* kits/yuni/tests/test-sites.js: the Yuni sites' records (extra/59s-yu-sites-record.js, YSITES; openworld/PLAN-YUNI-SITES.md 4.1
   and 4.2; S2 and S3: 3.2, 3.3 and 5.1; S4 to S6: 3.4, 3.5, 5.2 to 5.4): every site keeps its rules, the records are the same
   on every run, and each rule catches its fault.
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

/* ---- S2 and S3 (Travis, 2026-12-21: "do s2 and s3") ---- */
const U = Y.upsprings(), D = Y.downback(), F = Y.spindleFan();
[U, D, F].forEach(S => T.ok(S.name + ' keeps every rule', Y.check(S).length === 0, Y.check(S).join(' | ')));
T.ok('the S2 and S3 records are the same on every run', JSON.stringify(Y.upsprings()) === JSON.stringify(U) && JSON.stringify(Y.downback()) === JSON.stringify(D) &&
  JSON.stringify(Y.spindleFan()) === JSON.stringify(F));
T.ok('every piece id across the five sites is unique', (() => { const all = Y.all().reduce((a, S) => a.concat(S.pieces.map(p => p.id)), []); return new Set(all).size === all.length; })());
T.ok('Upsprings has its parts: spring head, the Order\'s well-house, two serai ranges, stall rows, the gun post, trades, houses',
  ['spring', 'well-house', 'serai', 'stalls', 'gate-gun', 'harness', 'water-skins', 'chandler', 'casks', 'farrier', 'house', 'house-poor'].every(r => U.pieces.some(p => p.role === r)));
T.ok('Downback stands on three benches joined by two ramps of 5%, a toll gate at each end',
  [0, 8, 16].every(y => D.pieces.some(p => p.kind === 'building' && p.y === y)) && D.pieces.filter(p => p.key === 'site_road_ramp').length === 8 &&
  D.pieces.filter(p => p.role === 'gate').length === 2);
T.ok('Spindle Fan has its waystation, rope store, salt shed, granary, seven homesteads, fields, windbreaks and claims',
  ['waystation', 'rope-store', 'salt-shed', 'granary', 'field', 'windbreak', 'claim'].every(r => F.pieces.some(p => p.role === r)) && F.pieces.filter(p => p.role === 'homestead').length === 7);
T.ok('the ground under Downback: the lower bench at 0, the middle at 8, the upper at 16, half way up the first ramp 4',
  Y.support(D, 0, 25) === 0 && Y.support(D, 0, -20) === 8 && Y.support(D, 0, -62) === 16 && Math.abs(Y.support(D, 0, 4) - 4) < 1e-9);
T.ok('the Gaudi work stays on civic buildings (the well-house, the waystation)', ['site_well_house', 'site_waystation'].every(k =>
  U.pieces.concat(F.pieces).filter(p => p.key === k).length === 1));

T.neg('a Downback house on the wrong bench is caught', S => !Y.check(S).some(s => /stands at/.test(s)),
  (() => { const S = clone(D); S.pieces.find(p => p.role === 'house').y = 8; return S; })(), clone(D));
T.neg('the highway lifted off its ramp is caught', S => !Y.check(S).some(s => /off grade|climbs/.test(s)),
  (() => { const S = clone(D); S.ways[0].pts[4][2] = 12; return S; })(), clone(D));
T.neg('a building on the highway is caught', S => !Y.check(S).some(s => /stands on downback.highway/.test(s)),
  (() => { const S = clone(D); S.pieces.find(p => p.role === 'farrier').x = -84; return S; })(), clone(D));
T.neg('a toll gate missing is caught', S => !Y.check(S).some(s => /toll gate/.test(s)),
  (() => { const S = clone(D); S.pieces = S.pieces.filter(p => !(p.role === 'gate' && p.y === 16)); return S; })(), clone(D));
T.neg('a lane ending on no way is caught', S => !Y.check(S).some(s => /on no way/.test(s)),
  (() => { const S = clone(U); S.ways[2].pts[0] = [-120, 20, 0]; S.ways[2].pts.unshift([-120, 60, 0]); return S; })(), clone(U));
T.neg('the spring 300 m from the muster yard is caught', S => !Y.check(S).some(s => /spring lies/.test(s)),
  (() => { const S = clone(U); S.pieces.find(p => p.kind === 'spring').z = -300; return S; })(), clone(U));
T.neg('a house in the muster yard is caught', S => !Y.check(S).some(s => /muster-yard/.test(s)),
  (() => { const S = clone(U); S.pieces.push(Object.assign({}, S.pieces.find(p => p.role === 'house-poor'), { id: 'x', x: -12, z: 14 })); return S; })(), clone(U));
T.neg('a homestead above the leat is caught', S => !Y.check(S).some(s => /downhill side/.test(s)),
  (() => { const S = clone(F); S.pieces.find(p => p.role === 'homestead').z = -30; return S; })(), clone(F));
T.neg('a claim in among the homesteads is caught', S => !Y.check(S).some(s => /not at the edge/.test(s)),
  (() => { const S = clone(F); const d = S.pieces.find(p => p.role === 'claim'); d.x = -128; d.z = 20; return S; })(), clone(F));

/* ---- S4 to S6 (Travis, 2026-12-21: "do s4-6") ---- */
const Dg = Y.darling(), O = Y.ostrukh(), SR = Y.sistaRiba(), B = Y.bissa(), PH = Y.pitHead();
[Dg, O, SR, B, PH].forEach(S => T.ok(S.name + ' keeps every rule', Y.check(S).length === 0, Y.check(S).join(' | ')));
T.ok('the S4 to S6 records are the same on every run', [['darling', Dg], ['ostrukh', O], ['sistaRiba', SR], ['bissa', B], ['pitHead', PH]].every(q => JSON.stringify(Y[q[0]]()) === JSON.stringify(q[1])));
T.ok('every piece id across the ten sites is unique', (() => { const all = Y.all().reduce((a, S) => a.concat(S.pieces.map(p => p.id)), []); return new Set(all).size === all.length; })());
T.ok('Darling is walled, two gates on the road, its hall, waypost, granary, factor, eight homesteads inside, claims and pens outside',
  Dg.pieces.filter(p => p.role === 'gate').length === 2 && ['hall', 'waypost', 'granary', 'factor', 'cistern'].every(r => Dg.pieces.some(p => p.role === r)) &&
  Dg.pieces.filter(p => p.role === 'homestead').length === 8 && Dg.pieces.some(p => p.role === 'claim') && Dg.pieces.some(p => p.role === 'pen'));
T.ok('Ostrukh steps down to its quay: three terrace levels, the priory on the top one, the quay on the water',
  new Set(O.pieces.filter(p => p.key === 'site_field').map(p => p.y)).size === 3 && O.pieces.find(p => p.role === 'priory').y === 6 && O.pieces.filter(p => p.role === 'quay').length === 3 &&
  Y.support(O, 0, -14) === 2 && Y.support(O, 0, -62) === 6 && Y.support(O, 0, 20) === 0);
T.ok('Sista Riba: courtyard lots on the river road, a Tabisti quarter, the mill, granary and threshing floor, the bridge',
  SR.pieces.filter(p => p.key === 'site_courtyard_house').length === 14 && SR.pieces.filter(p => p.key === 'site_tabisti_house').length === 7 &&
  ['mill', 'granary', 'threshing', 'bridge', 'chapter'].every(r => SR.pieces.some(p => p.role === r)));
T.ok('Bissa: pumpjacks, tanks, the still, the coal drift and tip, workers\' lines, the compound, the drum yard',
  ['pumpjack', 'tank', 'still', 'coal-drift', 'tip', 'workers', 'survey-office', 'drum-store', 'tax-man'].every(r => B.pieces.some(p => p.role === r)) && B.yards.some(y => y.drums));
T.ok('Pit-Head is one site in two parts: the floor camp and the rim', PH.parts && PH.pieces.some(p => p.group === 'floor') && PH.pieces.some(p => p.group === 'rim'));

T.neg('a Darling claim inside the wall is caught', S => !Y.check(S).some(s => /outside the wall/.test(s)),
  (() => { const S = clone(Dg); const d = S.pieces.find(p => p.role === 'claim'); d.x = -20; d.z = -50; return S; })(), clone(Dg));
T.neg('a Darling gate off the road is caught', S => !Y.check(S).some(s => /both on the road/.test(s)),
  (() => { const S = clone(Dg); S.ways[0].pts = [[30, -170, 0], [30, 170, 0]]; return S; })(), clone(Dg));
T.neg('an Ostrukh field on the wrong terrace is caught', S => !Y.check(S).some(s => /not on its terrace|step down/.test(s)),
  (() => { const S = clone(O); S.pieces.find(p => p.key === 'site_field' && p.y === 2).y = 6; return S; })(), clone(O));
T.neg('a quay off the water is caught', S => !Y.check(S).some(s => /meet the water/.test(s)),
  (() => { const S = clone(O); S.pieces.filter(p => p.key === 'site_water').forEach(p => { p.z += 10; }); return S; })(), clone(O));
T.neg('a Sista Riba house turned from the road is caught', S => !Y.check(S).some(s => /front the road/.test(s)),
  (() => { const S = clone(SR); S.pieces.find(p => p.key === 'site_courtyard_house').ry = Math.PI; return S; })(), clone(SR));
T.neg('the granary upstream is caught', S => !Y.check(S).some(s => /downstream/.test(s)),
  (() => { const S = clone(SR); const g = S.pieces.find(p => p.role === 'granary'); g.x = -230; return S; })(), clone(SR));
T.neg('a pumpjack among the workers\' lines is caught', S => !Y.check(S).some(s => /within 30 m/.test(s)),
  (() => { const S = clone(B); const j = S.pieces.find(p => p.role === 'pumpjack'); j.x = 30; j.z = 18; return S; })(), clone(B));
T.neg('a tank away from the bank is caught', S => !Y.check(S).some(s => /on the bank/.test(s)),
  (() => { const S = clone(B); S.pieces.find(p => p.role === 'tank').z = 0; return S; })(), clone(B));
T.neg('a felt claim at the kettles\' fires is caught', S => !Y.check(S).some(s => /fires/.test(s)),
  (() => { const S = clone(PH); const c = S.pieces.find(p => p.role === 'claim'); c.x = -20; c.z = 6; return S; })(), clone(PH));
T.neg('the rim without its gantry head is caught', S => !Y.check(S).some(s => /gantry foot/.test(s)),
  (() => { const S = clone(PH); S.pieces = S.pieces.filter(p => p.key !== 'site_gantry_head'); return S; })(), clone(PH));
T.done();
