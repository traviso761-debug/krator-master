#!/usr/bin/env node
/* The Red-Chalk Reivers' houses (RVMOD), the record: kits/highlands/PLAN-REIVERS.md step R1, on tools/ktest.js.
   Every rule holds over 10,000 seeds a frame (stage and role drawn) and over every stage, role and ground given; records are
   deterministic and order-free; and each negative fails on its fault and passes on its fix (a 6 m undercroft, a road window
   at 1.2 m, a crowned half-peel, a yett with no light, a hall reached from the undercroft). */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.resolve(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const M = require(path.join(ROOT, 'kits', 'highlands', 'extra', '88p-hl-rv-mod-record.js'));

const N = 10000, WEALTHS = ['poor', 'middle', 'rich'];
const rule = (H, name) => (M.RULES[name](H) || []).length === 0;

/* 1. every rule over 10,000 seeds a frame */
for (const wealth of WEALTHS) {
  let bad = 0, first = '', maxT = 0;
  const sigs = new Set(), stages = {};
  for (let i = 0; i < N; i++) {
    const stage = M.STAGES[i % M.STAGES.length];
    const H = M.house({ wealth, seed: 61000 + i, stage });
    const e = M.validate(H);
    if (e.length) { bad++; if (!first) first = 'seed ' + (61000 + i) + ' ' + stage + ': ' + e.join('; '); }
    if (i < 1000) sigs.add(M.signature(H));
    stages[H.style.stage] = (stages[H.style.stage] || 0) + 1;
    if (H.tris > maxT) maxT = H.tris;
    if (H.frame.kind !== M.KIND[wealth]) { bad++; first = first || 'frame ' + H.frame.kind + ' for ' + wealth; }
  }
  console.log(`  ${wealth} (${M.KIND[wealth]}): ${sigs.size}/1000 distinct; tris max ${maxT} (cap ${M.CAP[wealth]})`);
  T.ok(`${wealth}: every ${M.KIND[wealth]} keeps every rule (${N} seeds, every stage)`, bad === 0, first);
  T.ok(`${wealth}: variety (over 30% of 1000 seeds distinct)`, sigs.size > 300, sigs.size);
}

/* 2. every stage, role and ground given */
{
  let bad = 0, first = '', n = 0;
  for (const wealth of WEALTHS) for (const stage of M.STAGES) for (const role of M.ROLES) for (const ground of M.GROUNDS)
    for (let i = 0; i < 30; i++) {
      const H = M.house({ wealth, seed: 9100 + i * 13 + n, stage, role, ground });
      n++;
      const e = M.validate(H);
      if (e.length) { bad++; if (!first) first = [wealth, stage, role, ground, H.seed].join('/') + ': ' + e.join('; '); }
      if (H.style.stage !== stage || H.style.ground !== ground || (wealth === 'middle' && H.style.role !== role)) { bad++; first = first || 'options not kept'; }
    }
  T.ok(`every rule over ${n} houses with every stage, role and ground given`, bad === 0, first);
}

/* 3. what the stages and roles draw */
{
  const yett = M.house({ wealth: 'middle', seed: 5, role: 'ransom' }), loot = M.house({ wealth: 'middle', seed: 5, role: 'loot' });
  const has = (H, p) => Object.keys(H.slots).some(k => H.slots[k] === p);
  T.ok('a ransom bastle has a yett and a lantern behind it', has(yett, 'rv_d_yett') && has(yett, 'rv_x_lantern'));
  T.ok('a loot bastle has a byre door and chalk-striped bales', has(loot, 'rv_d_byre') && has(loot, 'rv_x_bales'));
  const f = M.house({ wealth: 'middle', seed: 9, stage: 'foothold' }), s = M.house({ wealth: 'middle', seed: 9, stage: 'shattered' });
  T.ok('a foothold bastle is under canvas and reached by a ladder', f.slots['c0.roof'] === 'rv_r_canvas' && f.slots['ann.0'] === 'rv_a_ladder');
  T.ok('a shattered house is roofless and has no rooms to furnish', s.slots['c0.roof'] === 'rv_r_none' && s.interior === null);
  let three = 0, two = 0;
  for (let i = 0; i < 400; i++) { const H = M.house({ wealth: 'rich', seed: 400 + i }); if (H.frame.cells[0].storeys === 3) three++; else two++; }
  T.ok('half-peels stand two or three storeys', three > 50 && two > 50, three + ' / ' + two);
  const fp = M.house({ wealth: 'rich', seed: 77, stage: 'foothold' });
  T.ok('a foothold half-peel stands two storeys with no lean-to', fp.frame.cells.length === 1 && fp.frame.cells[0].storeys === 2);
  let noDisc = 0;
  for (let i = 0; i < 200; i++) { const H = M.house({ wealth: 'poor', seed: 1200 + i }); if (has(H, 'rv_x_disc')) noDisc++; }
  T.ok('a shieling (a lie-up\'s hut) carries no clan disc', noDisc === 0, noDisc);
}

/* 4. the interiors item: every room reached, the hall by its own door, the tower by ladders */
{
  let bad = 0, first = '';
  for (const wealth of WEALTHS) for (let i = 0; i < 600; i++) {
    const H = M.house({ wealth, seed: 2300 + i, stage: i % 2 ? 'established' : 'surge' }), I = H.interior;
    const why = (() => {
      if (!I || !I.rooms.length) return 'no rooms';
      for (const R of I.rooms) {
        const ladder = R.fixtures.some(f => f.kind === 'ladder');
        if (!R.doors.length && !ladder) return R.id + ' has no door and no ladder';
      }
      if (H.frame.kind === 'bastle') {
        const hall = I.rooms.find(R => R.id === 'c0s1');
        if (!hall || hall.doors.length !== 1 || hall.doors[0].to !== 'street') return 'the hall is not reached from outside';
        if (I.rooms[0].doors.some(d => d.to !== 'street')) return 'the undercroft opens inward';
      }
      return null;
    })();
    if (why) { bad++; if (!first) first = wealth + ' ' + H.seed + ': ' + why; }
  }
  T.ok('every room has a door or a ladder; a bastle hall only its outside door', bad === 0, first);
}

/* 5. deterministic and order-free */
{
  const a = M.house({ wealth: 'middle', seed: 4242, stage: 'surge', role: 'loot' });
  for (let i = 0; i < 50; i++) M.house({ wealth: WEALTHS[i % 3], seed: i });
  const b = M.house({ wealth: 'middle', seed: 4242, stage: 'surge', role: 'loot' });
  T.ok('the same options give the same house, whatever was drawn before', JSON.stringify(a) === JSON.stringify(b));
}

/* 6. negatives: each rule fails on its fault and passes on its fix */
{
  const base = M.house({ wealth: 'middle', seed: 31, role: 'officer' });
  const wide = H => { const X = JSON.parse(JSON.stringify(H)); X.frame.cells[0].d = 7.8; return X; };
  T.neg('a 6 m undercroft is caught', H => rule(H, 'a bastle undercroft spans at most 5.4 m'), wide(base), base);
  const low = M.edit(base, { slot: 'c0.S.0.1', part: 'rv_win_shutter' });
  T.neg('a road window at 1.0 m is caught', H => rule(H, 'no window under 1.8 m on the road side'), low, base);
  const peel = M.house({ wealth: 'rich', seed: 33 });
  const crowned = JSON.parse(JSON.stringify(peel)); crowned.slots['c0.roof'] = 'rv_r_slab';
  T.neg('a crowned (slab-roofed) half-peel is caught', H => rule(H, 'the half-peel: at most 3 storeys, no crown'), crowned, peel);
  const ransom = M.house({ wealth: 'middle', seed: 35, role: 'ransom' });
  const dark = JSON.parse(JSON.stringify(ransom));
  for (const k in dark.slots) if (dark.slots[k] === 'rv_x_lantern') delete dark.slots[k];
  T.neg('a yett with no light behind it is caught', H => rule(H, 'a yett only on an undercroft, never dark behind'), dark, ransom);
  const twoUp = M.edit(base, { slot: 'c0.N.1.1', part: 'rv_d_plank' });
  T.neg('a second way into the hall is caught', H => rule(H, 'a bastle hall is reached from outside only'), twoUp, base);
  const roofless = JSON.parse(JSON.stringify(base)); roofless.slots['c0.roof'] = 'rv_r_none';
  T.neg('a roofless house that is not shattered is caught', H => rule(H, 'roofless only when shattered, canvas only at a foothold'), roofless, base);
}

T.done();
