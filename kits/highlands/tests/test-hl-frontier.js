#!/usr/bin/env node
/* Highlands frontier modular homesteads (HLFR_MOD), the record: kits/highlands/PLAN-FRONTIER.md step HF0, on tools/ktest.js.
   Every rule holds over 10,000 seeds a wealth (options drawn from the seed) and over every occupant, ground and lean given
   explicitly; about one homestead in four is guarded; the register follows the lot's wetness; no salvage away from the beds;
   records are deterministic and order-free; and each negative fails on its fault and passes on its fix. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.resolve(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const M = require(path.join(ROOT, 'kits', 'highlands', 'extra', '88p-hl-fr-mod-record.js'));

const N = 10000, WEALTHS = ['poor', 'middle', 'rich'];
const rate = (n, d) => n / d;

/* 1. every rule over 10,000 seeds a wealth, options from the seed */
for (const wealth of WEALTHS) {
  let bad = 0, first = '', guarded = 0, maxT = 0;
  const sigs = new Set(), frames = {}, parts = new Set();
  for (let i = 0; i < N; i++) {
    const H = M.house({ wealth, seed: 50000 + i });
    const e = M.validate(H);
    if (e.length) { bad++; if (!first) first = 'seed ' + (50000 + i) + ': ' + e.join('; '); }
    if (H.style.guard !== 'none') guarded++;
    if (i < 1000) sigs.add(M.signature(H));
    frames[H.frame.kind] = (frames[H.frame.kind] || 0) + 1;
    for (const k in H.slots) parts.add(H.slots[k]);
    if (H.tris > maxT) maxT = H.tris;
  }
  const g = rate(guarded, N);
  console.log(`  ${wealth}: frames ${JSON.stringify(frames)}; guarded ${g.toFixed(3)}; ${sigs.size}/1000 distinct; ${parts.size} parts used; tris max ${maxT} (cap ${M.CAP[wealth]})`);
  T.ok(`${wealth}: every house keeps every rule (${N} seeds)`, bad === 0, first);
  T.ok(`${wealth}: about one homestead in four guarded (0.22 to 0.28)`, g >= 0.22 && g <= 0.28, g);
  T.ok(`${wealth}: high variety (over 90% of 1000 seeds distinct)`, sigs.size > 900, sigs.size);
}

/* 2. every occupant, ground and lean given explicitly, near and away from the beds, sound and failing */
{
  let bad = 0, first = '', n = 0;
  const kinds = {};
  for (const wealth of WEALTHS) for (const occupant of M.OCCUPANTS) for (const ground of M.GROUNDS) for (const lean of M.LEANS)
    for (const beds of [true, false]) for (let i = 0; i < 40; i++) {
      const H = M.house({ wealth, seed: 9000 + i * 7 + n, occupant, ground, lean, beds, failing: i % 9 === 0, wet: (i % 10) / 9 });
      n++;
      const e = M.validate(H);
      if (e.length) { bad++; if (!first) first = [wealth, occupant, ground, lean, beds, H.seed].join('/') + ': ' + e.join('; '); }
      kinds[occupant + ':' + H.frame.kind] = 1;
      if (H.style.occupant !== occupant || H.style.ground !== ground || H.style.lean !== lean) { bad++; first = first || 'options not kept'; }
    }
  T.ok(`every rule over ${n} houses with every occupant, ground and lean given`, bad === 0, first);
  T.ok('outlaws live in burdei, koshki or soddy', Object.keys(kinds).filter(k => k.startsWith('outlaw:')).every(k => /burdei|koshki|soddy/.test(k)), Object.keys(kinds).filter(k => k.startsWith('outlaw:')).join(' '));
}

/* 3. the register follows the wetness: the lush south shore leans rustic and logs */
{
  let wetR = 0, dryR = 0, wetLog = 0, dryLog = 0, m = 2000;
  for (let i = 0; i < m; i++) {
    const a = M.house({ wealth: 'middle', seed: 300 + i, occupant: 'farmer', ground: 'upland', wet: 0.95 });
    const b = M.house({ wealth: 'middle', seed: 300 + i, occupant: 'farmer', ground: 'silt', wet: 0.05 });
    if (a.style.register === 'rustic') wetR++;
    if (b.style.register === 'rustic') dryR++;
    for (const c of a.frame.cells) if (a.slots[c.id + '.wall'] === 'w_log') wetLog++;
    for (const c of b.frame.cells) if (b.slots[c.id + '.wall'] === 'w_log') dryLog++;
  }
  T.ok('a wet upland lot leans rustic (over 85%)', wetR / m > 0.85, wetR / m);
  T.ok('a dry silt lot leans steppe (under 10% rustic)', dryR / m < 0.10, dryR / m);
  T.ok('the wet lot has over three times the log walls', wetLog > 3 * dryLog, wetLog + ' vs ' + dryLog);
}

/* 4. no salvage away from the beds */
{
  let found = 0;
  for (let i = 0; i < 3000; i++) {
    const H = M.house({ wealth: WEALTHS[i % 3], seed: 7000 + i, occupant: ['farmer', 'herder', 'fisher'][i % 3], beds: false });
    for (const k in H.slots) if (M.PARTS[H.slots[k]].salvage) found++;
  }
  T.ok('no hulk salvage on 3000 houses away from the beds', found === 0, found);
}

/* 5. deterministic, and an edit moves only its slot */
{
  const a = M.house({ wealth: 'rich', seed: 4242, occupant: 'veteran', ground: 'basalt', lean: 'jimjam', beds: true });
  const b = M.house({ wealth: 'rich', seed: 4242, occupant: 'veteran', ground: 'basalt', lean: 'jimjam', beds: true });
  T.ok('the same options draw the same house', M.signature(a) === M.signature(b));
  const ed = M.edit(a, { slot: 'dress.0', part: 'dr_woodpile' });
  const moved = Object.keys(a.slots).filter(k => k !== 'dress.0' && a.slots[k] !== ed.slots[k]);
  T.ok('an edit by slot id moves no other slot', moved.length === 0, moved.join(','));
  const c = M.house({ wealth: 'middle', seed: 4242, occupant: 'farmer', ground: 'silt', wet: 0.3, lean: 'none', beds: false });
  const d = M.house({ wealth: 'middle', seed: 4242, occupant: 'farmer', ground: 'silt', wet: 0.3, lean: 'iziz', beds: false });
  T.ok('the lean changes only the accents (frame kept)', JSON.stringify(c.frame.cells) === JSON.stringify(d.frame.cells), M.signature(d));
  T.ok('the options reach the signature', M.signature(c) !== M.signature(d));
}

/* 6. negatives: each check fails on its fault and passes on its fix */
const rule = name => H => M.RULES[name](H).length === 0;
const base = M.house({ wealth: 'middle', seed: 1234, occupant: 'farmer', ground: 'silt', wet: 0.2, lean: 'none', beds: false });
const clone = H => JSON.parse(JSON.stringify(H));
{
  const fault = clone(base), fix = clone(base);
  fault.frame.cells[0].span = 5.4; fault.frame.cells[0].d = 5.4;
  T.neg('a 5.4 m pole span is caught', rule('no roofed span over 4.2 m, 4.8 m on a log cell or the tower'), fault, fix);
}
{
  const c0 = base.frame.cells[0].id;
  const fault = clone(base), fix = clone(base);
  fault.slots[c0 + '.wall'] = 'w_turluk'; fault.slots[c0 + '.roof'] = 'r_sod';
  fix.slots[c0 + '.wall'] = 'w_turluk'; fix.slots[c0 + '.roof'] = 'r_reed';
  T.neg('sod on turluk is caught', rule('roofs suit their walls and ground'), fault, fix);
}
{
  const fault = clone(base), fix = clone(base);
  fault.slots['ann.0'] = 'an_plateShed'; fix.slots['ann.0'] = 'an_granary';
  T.neg('a plate shed away from the beds is caught', rule('salvage only near the beds, one plate shed'), fault, fix);
}
{
  const warm = base.frame.cells.find(c => c.use === 'warm').id;
  const fault = clone(base), fix = clone(base);
  delete fault.slots[warm + '.flue'];
  T.neg('a warm room without a flue is caught', rule('one warm room with a stove and a flue'), fault, fix);
}
{
  const band = g => g >= 0.22 && g <= 0.28;
  T.neg('a guard rate off its band is caught', band, 0.40, 0.25);
}

T.done();
