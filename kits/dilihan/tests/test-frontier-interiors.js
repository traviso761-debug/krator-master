#!/usr/bin/env node
/* kits/dilihan/tests/test-frontier-interiors.js: the frontier record's interior items (kits/dilihan/PLAN-FRONTIER.md, step D3)
   through kits/interiors in node (its core, src/ below 50, as kits/interiors/tests/test-vault.js loads it). Over N seeds a
   wealth (default 400) and the civic plans: every item instantiates, every room is reached from its door (no unreached
   rooms, no warnings), and every body has a door. T.neg: a room whose door is taken away is caught. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const E = require(path.join(__dirname, '..', 'extra', '88s-dil-frontier-record.js'));
const IXD = path.join(ROOT, 'kits', 'interiors', 'src');
const ctx = { console, Math, JSON, Float32Array, Uint16Array, Uint32Array, Set, Map, Object, Array };
ctx.window = ctx; ctx.globalThis = ctx; vm.createContext(ctx);
for (const f of fs.readdirSync(IXD).filter(f => /^\d/.test(f) && f.endsWith('.js') && f < '50').sort()) vm.runInContext(fs.readFileSync(path.join(IXD, f), 'utf8'), ctx, { filename: f });
const IX = vm.runInContext('KratorInteriors', ctx);

const N = +process.argv[2] || 400;
function problems(it) {
  const bad = [];
  for (const b of it.bodies) if (!b.doors.length) bad.push(b.id + ' has no door');
  let res;
  try { res = IX.sets.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'fit.' }); } catch (e) { return bad.concat('threw ' + e.message); }
  for (const B of res.buildings) { const r = B.report || {};
    for (const w of r.warnings || []) bad.push('warning ' + (typeof w === 'string' ? w : JSON.stringify(w)).slice(0, 120));
    for (const u of r.unreached || []) bad.push('unreached ' + (typeof u === 'string' ? u : JSON.stringify(u)).slice(0, 80)); }
  return bad;
}
const fails = [], kinds = {};
for (const wealth of ['poor', 'middle', 'rich']) for (let i = 0; i < N; i++) {
  const H = E.house({ wealth, seed: KMODHOUSE.seedFor(39901, ['poor', 'middle', 'rich'].indexOf(wealth), i), site: i % 3 ? null : 'strand' });
  kinds[H.frame.kind] = (kinds[H.frame.kind] || 0) + 1;
  const b = problems(H.interior); if (b.length && fails.length < 12) fails.push(wealth + '#' + i + ' ' + H.frame.kind + ': ' + b.slice(0, 3).join('; '));
}
T.ok('every frontier interior instantiates with every room reached', fails.length === 0, fails.join('\n'));
const civ = (E.CIVIC || []).map(k => E.civic(k, 1));
const cf = civ.map(H => [H.civic, problems(H.interior)]).filter(x => x[1].length);
T.ok('every civic interior instantiates with every room reached', civ.length === 4 && cf.length === 0, civ.length + ' civic; ' + cf.map(x => x[0] + ': ' + x[1].slice(0, 2).join('; ')).join(' | '));
const H0 = E.house({ wealth: 'middle', seed: 11 }), it0 = H0.interior;
const nodoor = JSON.parse(JSON.stringify(it0)); nodoor.bodies[0].doors = [];
T.neg('a room with no door is caught', it => problems(it).length === 0, nodoor, it0);
console.log('frames', JSON.stringify(kinds));
T.done();
