#!/usr/bin/env node
/* kits/talia/tests/test-keepwell.js: Keepwell's plan (targets/keepwell/87kw-kw-plan.js; core/region/KEEPWELL-SCOPE.md, K0).
   The 800 and who sleeps where; every part set out by core/hall keeps the plan's rules, holds what it counts and is lit; nothing
   overlaps; all inside the wall; the switchboard is the core's sealed whisper cell under the tower beside the Command. Negatives.
     node kits/talia/tests/test-keepwell.js  */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
const K = require(path.join(ROOT, 'core', 'hall', 'index.js')); global.KHALL = K;
const KW = require(path.join(__dirname, '..', 'targets', 'keepwell', '87kw-kw-plan.js'));
const E = K.spec({ name: 'TKW', kitId: 'keepwell', culture: 'talia', reuse: false, pieces: {}, order: true, emblem: { order: 0x2a56a8, bourse: 0x2a56a8 } });
const P = KW.plan(E);
T.ok('the house holds 800: 664 of the Order and 136 lay (the owner\'s ruling)', P.counts.residents === 800 && P.counts.order === 664 && P.counts.lay === 136, JSON.stringify(P.counts));
T.ok('every rule of the house holds (beds, overlaps, the wall, each part\'s plan, layout and lights)', KW.faults(P, E).length === 0, KW.faults(P, E).join(' | '));
T.ok('the plan is plain data, the same twice', JSON.stringify(KW.plan(E).boxes) === JSON.stringify(P.boxes));
const core = P.parts.core.H.frame, w = core.rooms.find(q => q.id === 'whisper'), t = core.chapter.tower, cm = P.boxes.command;
T.ok('the switchboard: the core\'s whisper cell sealed under its tower, the Command beside the tower on its terrace',
  w && w.sealed && w.range === 'tower' && cm.z1 <= t.z0 + .01 && cm.x0 <= t.x1 && cm.x1 >= t.x0 && P.parts.command.y === P.terrace.y);
T.ok('the Assembly Drum seats 700', core.rooms.find(q => q.range === 'drum').holds.seats === 700);
T.ok('the three registers have their parts: Talei (gate, school, ward), the Order (the core), Oidong (the Command)', ['gate', 'school', 'ward', 'core', 'command'].every(k => P.parts[k]));
T.ok('the gate on the street is on the axis, before the Gate Court, before the core', P.wall.gate.x === 0 && P.boxes.gate.z0 >= P.boxes.core.z1 && P.wall.gate.z === P.precinct.z1);
const bad = fn => { const Q = JSON.parse(JSON.stringify(P)); fn(Q); return Q; }, sound = Q => KW.faults(Q, null).length === 0;
T.neg('a part moved onto another is caught', sound, bad(Q => { Q.boxes.school = Object.assign({}, Q.boxes.core); }), P);
T.neg('a part outside the wall is caught', sound, bad(Q => { Q.boxes.ward.x1 = Q.precinct.x1 + 20; }), P);
T.neg('a resident without a bed is caught', sound, bad(Q => { const r = Q.parts.command.C.rooms.find(q => q.id === 'elders'); r.holds.sleepers -= 1; }), P);
T.done();
