#!/usr/bin/env node
/* kits/yuni/tests/test-modular.js: Yuni modular houses' records (src/59m-yu-mod-record.js; PLAN-MODULAR-HOUSES.md Y-M0).
     node kits/yuni/tests/test-modular.js [N] */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const Y = require(path.join(__dirname, '..', 'src', '59m-yu-mod-record.js'));
const N = +process.argv[2] || 10000;

const sound = H => Y.validate(H).length === 0;
for (const wealth of ['poor', 'middle', 'rich']) {
  const bad = [], sigs = new Set(), kinds = {}, parts = {};
  let tmax = 0, tsum = 0, first = 0;
  for (let i = 0; i < N; i++) {
    const H = Y.house({ wealth, seed: 1000003 * i + 19, id: wealth + '-' + i });
    const v = Y.validate(H);
    if (v.length && bad.length < 5) bad.push(i + ': ' + v.slice(0, 3).join('; '));
    else if (v.length) bad.push(null);
    sigs.add(Y.signature(H)); if (i === Math.min(N, 1000) - 1) first = sigs.size;
    kinds[H.frame.kind] = (kinds[H.frame.kind] || 0) + 1;
    for (const k in H.slots) parts[H.slots[k]] = (parts[H.slots[k]] || 0) + 1;
    tmax = Math.max(tmax, H.tris); tsum += H.tris;
  }
  T.ok(wealth + ': every house keeps every rule (' + N + ' seeds)', bad.length === 0, bad.filter(Boolean).join(' | '));
  console.log('  ' + wealth + ': ' + sigs.size + ' distinct of ' + N + '; frames ' + JSON.stringify(kinds) + '; tris mean ' + Math.round(tsum / N) + ', max ' + tmax + ' (cap ' + Y.CAP[wealth] + ')');
  const N1 = Math.min(N, 1000);
  T.ok(wealth + ': high variety (distinct > 65% of first ' + N1 + ' seeds)', first > N1 * .65, first + ' of ' + N1);
  const M = Y.WEALTH[wealth], offered = new Set();
  for (const key of ['gwin', 'uwin', 'door', 'feature', 'roof', 'top', 'awn']) for (const e of M[key]) if (e[0] !== 'none') offered.add(e[0]);
  const missing = [...offered].filter(p => !parts[p]);
  T.ok(wealth + ': every offered part is used', missing.length === 0, 'never used: ' + missing.join(', '));
}

const H0 = Y.house({ wealth: 'middle', seed: 4411, id: 'ym-4411' });
T.ok('deterministic in (wealth, seed)', JSON.stringify(H0) === JSON.stringify(Y.house({ wealth: 'middle', seed: 4411, id: 'ym-4411' })));
T.ok('record is plain data (JSON round-trip)', JSON.stringify(JSON.parse(JSON.stringify(H0))) === JSON.stringify(H0));
T.ok('openings() lists every non-blank opening', Y.openings(H0).length >= H0.frame.bays);
const E = Y.edit(H0, { slot: 'F.0.0', part: H0.slots['F.0.0'] === 'deep' ? 'shuttered' : 'deep' });
const diff = Object.keys(Object.assign({}, H0.slots, E.slots)).filter(k => H0.slots[k] !== E.slots[k]);
T.ok('one-slot edit changes only that slot', diff.length === 1 && diff[0] === 'F.0.0');

/* negatives */
const find = (w, pred) => { for (let i = 0; i < 5000; i++) { const h = Y.house({ wealth: w, seed: 7919 * i + 5 }); if (pred(h)) return h; } throw new Error('no house for negative'); };
const sahel = find('middle', h => h.style.form === 'sahel');
T.neg('wavy parapet on a sahel house is refused', sound, Y.edit(sahel, { slot: 'F.roof', part: 'wavy' }), sahel);
const rich = find('rich', h => h.frame.storeys > 1);
const gb = Object.keys(rich.slots).find(k => k.startsWith('F.0.') && Y.PARTS[rich.slots[k]].slot === 'window');
T.neg('loggia forced onto ground storey is refused', sound, Y.edit(rich, { slot: gb, part: 'loggia' }), rich);
const poor = find('poor', h => h.frame.kind === 'block');
T.neg('tile crown on a poor house is refused', sound, Y.edit(poor, { slot: 'F.roof', part: 'tileCrown' }), poor);
const used = find('middle', h => h.style.top.indexOf('jars') >= 0 && h.style.top.indexOf('kiosk') >= 0);
const ki = Object.keys(used.slots).find(k => k.startsWith('top.') && used.slots[k] === 'kiosk');
T.neg('used roof without reach is refused', sound, Y.edit(used, { slot: ki, part: null }), used);
T.done();
