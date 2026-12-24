#!/usr/bin/env node
/* KRMOD, PF-02 Tei Lete's cove kit (kits/islanders/PLAN-SEA-ROVERS.md, K1), on tools/ktest.js.
   Over many seeds in each standing and stage every house holds ISMOD's rules and the rovers' (Kautoan, over the water, the
   frame its standing's, scrap low, grafts that resolve in core/modhouse's donor registry, the lantaka the kapitan's only, the
   jack, the root skirt); over many worlds and every stage the cove (KCAMP.pirateCove) holds and its houses sleep the band;
   the stick chart is deterministic and inside its frame; and negatives, each a fault the rules catch and its fix. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
global.window = global;
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
load('core/space/20-core-space.js');
fs.readdirSync(path.join(ROOT, 'core', 'camp')).filter(f => /^\d\d-camp-.*\.js$/.test(f)).sort().forEach(f => load('core/camp/' + f));
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
require(path.join(ROOT, 'core', 'modhouse', '20-modhouse-donors.js'));
global.ISMOD = require(path.join(__dirname, '..', 'extra', '88p-is-mod-record.js'));
const K = require(path.join(__dirname, '..', 'extra', '88s-kr-mod-record.js'));

const N = +process.argv[2] || 600;
const STAGES = ['foothold', 'established', 'surge', 'shattered'];
let bad = null, frames = {}, lantakas = 0;
for (const standing of ['oar', 'hand', 'kapitan']) for (const stage of STAGES) for (let i = 0; i < N; i++) {
  const H = K.house({ standing, stage, seed: 7919 * i + 13, id: `kr-${standing}-${stage}-${i}` });
  const v = K.validate(H);
  if (v.length && !bad) bad = `${H.id} (${H.frame.kind}, ${H.state}): ${v.join('; ')}`;
  frames[standing + '/' + H.frame.kind] = 1;
  if (H.kr.grafts.swivel) lantakas++;
}
T.ok('every rover house holds ISMOD\'s rules and the rovers\' (' + 12 * N + ' houses)', !bad, bad || 'clean');
T.ok('each standing builds its own frames: oars huts and longhuts, hands uma and twin houses, the kapitan a clan house',
  ['oar/hut', 'oar/longhut', 'hand/uma', 'hand/twin', 'kapitan/clan'].every(k => frames[k]) && Object.keys(frames).length === 5, Object.keys(frames).join(', '));
T.ok('only the kapitan\'s house carries the lantaka, and it always does while the band holds', lantakas === 3 * N, lantakas + ' of ' + 3 * N);
const shat = K.house({ standing: 'hand', stage: 'shattered', seed: 3 });
T.ok('a shattered band\'s houses stand abandoned, no jack, no grafts', shat.state === 'abandoned' && !shat.kr.jack && !Object.keys(shat.kr.grafts).length);

let cbad = null, sizes = {};
for (let w = 0; w < 400; w++) for (const stage of STAGES) {
  const C = K.cove({ id: 'cove-' + w, world: w, stage });
  if (C.error && !cbad) cbad = 'world ' + w + ' ' + stage + ': ' + C.error;
  const s = sizes[stage] || (sizes[stage] = [1e9, 0]); s[0] = Math.min(s[0], C.houses.length); s[1] = Math.max(s[1], C.houses.length);
}
T.ok('the cove holds every rule and its houses sleep the census less the captives (400 worlds, 4 stages)', !cbad, cbad || JSON.stringify(sizes));
const c1 = JSON.stringify(K.cove({ id: 'cove-x', world: 5 })); K.cove({ id: 'cove-y', world: 6 });
T.ok('the same id and world give the same cove and houses', JSON.stringify(K.cove({ id: 'cove-x', world: 5 })) === c1);
const C = K.cove({ id: 'cove-z', world: 9, stage: 'established' });
T.ok('the boss and the vault are rooms of the kapitan\'s house, and the berths hold the stage\'s hulls',
  C.cove.slots.find(s => s.kind === 'boss').fill.house === 'cove-z:kapitan' && C.houses[0].interior.rooms.some(r => r.id === C.cove.slots.find(s => s.kind === 'vault').fill.room) &&
  C.cove.berths.length === 3 && C.hulls.every(h => C.cove.berths.some(b => b.hull === h.id)));

const ch = K.chart(42), ch2 = K.chart(42);
T.ok('the stick chart is deterministic, its isles, wrecks and shoals inside its frame, a wreck at least',
  JSON.stringify(ch) === JSON.stringify(ch2) && ch.wrecks.length >= 1 && ch.isles.length >= 3 &&
  ch.isles.concat(ch.wrecks, ch.shoals).every(p => Math.abs(p.x) <= ch.w / 2 && Math.abs(p.z) <= ch.h / 2) && ch.swells.length === ch.isles.length);

// ---- negatives: a fault the rules catch, and its fix
const base = K.house({ standing: 'oar', seed: 11 });
const fault = (f) => { const H = JSON.parse(JSON.stringify(base)); f(H); return H; };
T.neg('a lantaka on an oar\'s house is caught', H => !K.RULES['the swivel gun is the kapitan\'s'](H).length, fault(H => { H.kr.grafts.swivel = 'ringsea-pirates:lantaka_swivel_rail'; }), base);
T.neg('a graft that names no donor part is caught', H => !K.RULES['grafts resolve'](H).length, fault(H => { H.kr.grafts.rack = 'islanders:no_such_part'; }), base);
T.neg('a West house in the cove is caught', H => !K.RULES['east, over the water'](H).length, fault(H => { H.frame.style = 'west'; }), base);
T.neg('a clan house for an oar is caught', H => !K.RULES['frame fits the standing'](H).length, fault(H => { H.frame.kind = 'clan'; }), base);
T.neg('heavy scrap on a kept rover house is caught', H => !K.RULES['scrap kept low'](H).length, fault(H => { H.state = 'kept'; H.style.scrap = .8; }), base);
T.neg('a house with no root skirt is caught', H => !K.RULES['a root skirt'](H).length, fault(H => { H.kr.skirt = null; }), base);
T.neg('a stepped mast over the canopy is caught', h => !K.mastsOk(h, 11).length,
  [{ id: 'h0', kind: 'lanong', mastUp: true }], [{ id: 'h0', kind: 'lanong', mastUp: false }]);
T.done();
