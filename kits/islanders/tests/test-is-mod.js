#!/usr/bin/env node
/* Islanders modular-house record test (PLAN-MODULAR-HOUSES.md, I0) on tools/ktest.js.
   Over many seeds in each style, wealth and setting: every rule holds (menus, style and frame, no black voids, glass on the
   rich only, no scrap on the rich, water clearance, piles, the tomb before the steps, the way up, the East's rank, bays,
   a sleeping room a household, doors a body passes, the triangle cap); each style builds its own frames; the mixed style
   gives both; Hook builds hull houses; variety; determinism; a one-slot edit; the West's growth by a bay; a pinned digest
   over the default houses; and negatives, each a fault the rules catch and its fix they pass. */
'use strict';
const path = require('path');
const crypto = require('crypto');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const IS = require(path.join(__dirname, '..', 'extra', '88p-is-mod-record.js'));

const N = +process.argv[2] || 1500;
const frames = {};
for (const style of ['west', 'east']) {
  for (const wealth of IS.WEALTHS) {
    for (const setting of IS.SETTINGS) {
      const broken = [], sigs = new Set();
      let glass = 0, scrap = 0;
      for (let i = 0; i < N; i++) {
        const H = IS.house({ wealth, style, setting, seed: 600011 * i + 7, id: `is-${style}-${wealth}-${setting}-${i}` });
        const v = IS.validate(H);
        if (v.length && broken.length < 4) broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
        if (i < 400) sigs.add(IS.signature(H));
        const fk = style + '/' + H.frame.kind; frames[fk] = (frames[fk] || 0) + 1;
        glass += Object.values(H.slots).filter(p => p === 'winPane').length;
        if (H.style.scrap > 0) scrap++;
      }
      T.ok(`${style}/${wealth}/${setting}: every house keeps every rule (${N} seeds)`, broken.length === 0, broken.join(' | '));
      T.ok(`${style}/${wealth}/${setting}: varied (over 250 of 400 distinct)`, sigs.size > 250, `${sigs.size}/400`);
      if (wealth !== 'rich') T.ok(`${style}/${wealth}/${setting}: no glass below the rich`, glass === 0, glass);
      else T.ok(`${style}/rich/${setting}: no scrap on the rich, and some glass`, scrap === 0 && glass > 0, `scrap ${scrap}, panes ${glass}`);
    }
  }
}
console.log('  frames: ' + JSON.stringify(frames));
T.ok('each style builds its own frames', ['west/rumah', 'west/batak', 'west/tongkonan', 'west/gadang', 'east/uma', 'east/twin', 'east/clan', 'east/hipped', 'east/compound'].every(k => frames[k] > 0) &&
  !frames['west/uma'] && !frames['east/rumah'] && !frames['east/hull'], JSON.stringify(frames));
let hulls = 0, mixedE = 0, mixedW = 0;
for (let i = 0; i < 600; i++) {
  if (IS.house({ wealth: 'poor', style: 'west', setting: 'water', hook: true, seed: 3100 + i }).frame.kind === 'hull') hulls++;
  const M = IS.house({ wealth: 'middle', style: 'mixed', seed: 4100 + i });
  if (M.frame.style === 'east') mixedE++; else mixedW++;
}
T.ok('Hook builds boats turned to houses', hulls > 150, hulls);
T.ok('a mixed town has both styles', mixedE > 100 && mixedW > 300, `east ${mixedE}, west ${mixedW}`);
let ab = 0; for (let i = 0; i < 2000; i++) if (IS.house({ wealth: 'poor', style: 'west', seed: 9000 + i }).state === 'abandoned') ab++;
T.ok('the abandoned are rare (under 6 % of the poor)', ab > 0 && ab < 120, ab);
const R3 = IS.house({ wealth: 'rich', style: 'east', rank: 3, frame: 'clan', seed: 77 }), R1 = IS.house({ wealth: 'middle', style: 'east', rank: 1, frame: 'clan', seed: 77 });
T.ok('a higher clan raises a taller tower', R3.frame.roof.towerH > R1.frame.roof.towerH, R3.frame.roof.towerH + ' vs ' + R1.frame.roof.towerH);

/* determinism, a one-slot edit, growth */
const A = IS.house({ wealth: 'middle', style: 'west', frame: 'rumah', seed: 4242 }), B = IS.house({ wealth: 'middle', style: 'west', frame: 'rumah', seed: 4242 });
T.ok('deterministic in (wealth, style, seed)', JSON.stringify(A) === JSON.stringify(B));
const E = IS.edit(A, { slot: 'gable', part: 'gableFull' });
const changed = Object.keys(E.slots).filter(k => E.slots[k] !== A.slots[k]);
T.ok('a one-slot edit changes that slot only', changed.length <= 1 && E.slots.gable === 'gableFull', changed.join(','));
const G = IS.grow(A);
T.ok('a West house grows by a bay as a daughter marries', G.frame.bays === A.frame.bays + 1 && G.frame.bx > A.frame.bx &&
  G.interior.rooms.length >= A.interior.rooms.length && IS.validate(G).length === 0, `${A.frame.bays} -> ${G.frame.bays} bays, ${A.interior.rooms.length} -> ${G.interior.rooms.length} rooms; ${IS.validate(G).join('; ')}`);
const G2 = IS.grow(IS.grow(G));
T.ok('growth keeps the old slots and gives the new rooms doors', G2.slots.roof === A.slots.roof && G2.slots.gable === A.slots.gable &&
  G2.plan.doors.every(d => G2.slots['door.' + d.id]) && IS.validate(G2).length === 0, IS.validate(G2).join('; '));
const U = IS.house({ wealth: 'middle', style: 'east', frame: 'uma', seed: 5 });
T.ok('an East uma does not grow by bays', IS.grow(U) === U);
T.ok('an abandoned house plans no rooms', IS.house({ wealth: 'poor', style: 'west', seed: 5, state: 'abandoned' }).interior.skip != null);
const W = IS.house({ wealth: 'middle', style: 'west', setting: 'water', seed: 11 });
T.ok('a house over the water stands 1.8 m clear', W.frame.fy - W.frame.water >= IS.WATER_CLEAR - 1e-9 && W.slots.yard === 'yardWater', W.frame.fy + ' over ' + W.frame.water);

/* a digest pinned over the default houses: a new option must leave them alone */
const h = crypto.createHash('sha1');
for (let i = 0; i < 2000; i++) {
  const st = i % 2 ? 'east' : 'west', w = IS.WEALTHS[i % 3];
  h.update(IS.signature(IS.house({ wealth: w, style: st, seed: 1000 + i * 37 })) + '\n');
}
const digest = h.digest('hex').slice(0, 16);
console.log('  digest over 2,000 default houses: ' + digest);
T.ok('the default houses match the pinned digest', digest === DIGEST(), digest);
function DIGEST() { return process.env.IS_MOD_DIGEST || '965dc3c139631e6f'; }

/* negatives: the fault fails the rules, the fix passes */
const clean = x => IS.validate(x).length === 0;
T.neg('an open hole for a door is a black void, refused', clean, IS.edit(A, { slot: 'door.d0', part: 'openHole' }), A);
const w0 = Object.keys(A.slots).find(k => k.indexOf('win.') === 0);
T.neg('an uncovered window is a black void, refused', clean, IS.edit(A, { slot: w0, part: 'winOpen' }), A);
T.neg('glass on a middle house is refused', clean, IS.edit(A, { slot: w0, part: 'winPane' }), A);
const Rw = IS.house({ wealth: 'rich', style: 'west', seed: 21 });
T.neg('scrap on a rich roof is refused', clean, IS.edit(Rw, { slot: 'scrap', part: 'scrapPatch' }), Rw);
T.neg('a deck under 1.8 m over the water fails', clean, (() => { const X = JSON.parse(JSON.stringify(W)); X.frame.fy = X.frame.water + 1.2; return X; })(), W);
T.neg('a West roof on an East house fails', clean, IS.edit(U, { slot: 'roof', part: 'saddleHorn' }), U);
T.neg('a gadang grown past nine bays fails', clean, IS.edit(IS.house({ wealth: 'rich', style: 'west', frame: 'gadang', seed: 3 }), { style: 'bays', value: 12 }), IS.house({ wealth: 'rich', style: 'west', frame: 'gadang', seed: 3 }));
T.done();
