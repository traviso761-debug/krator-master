#!/usr/bin/env node
/* kits/qiblai/tests/test-modular.js: Qiblai modular houses' records (src/89q6a-qb-mod-record.js; PLAN-MODULAR-HOUSES.md Q-M0).
   Over N seeds a wealth (default 10 000) across party-wall ends ('', 'l', 'r', 'lr'): every house keeps every rule, under its
   triangle cap, on its lot; records are plain data (JSON round-trip); one-slot edit changes only that slot; spoke colour (o.sp)
   and shared run heights (o.run) work; distinct count is reported. Negatives (fault and fix): jharokha on middle house, window
   on a party face, roof step off back wall, two window families, banned Xanadu part (cumba), awning over portico.
     node kits/qiblai/tests/test-modular.js [N] */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const Q = require(path.join(__dirname, '..', 'src', '89q6a-qb-mod-record.js'));
const N = +process.argv[2] || 10000;
const ENDS = ['', 'l', 'r', 'lr'];

const sound = H => Q.validate(H).length === 0;
for (const wealth of ['poor', 'middle', 'rich']) {
  const bad = [], sigs = new Set(), kinds = {}, parts = {};
  let tmax = 0, tsum = 0, first = 0;
  for (let i = 0; i < N; i++) {
    const ends = ENDS[i % ENDS.length];
    const sp = i % 5 === 0 ? i % 8 : null;
    const H = Q.house({ wealth, seed: 1000003 * i + 17, id: wealth + '-' + i, ends, sp });
    const v = Q.validate(H);
    if (v.length && bad.length < 5) bad.push(i + ': ' + v.slice(0, 3).join('; '));
    else if (v.length) bad.push(null);
    sigs.add(Q.signature(H)); if (i === Math.min(N, 1000) - 1) first = sigs.size;
    kinds[H.frame.kind] = (kinds[H.frame.kind] || 0) + 1;
    for (const k in H.slots) parts[H.slots[k]] = (parts[H.slots[k]] || 0) + 1;
    tmax = Math.max(tmax, H.tris); tsum += H.tris;
  }
  T.ok(wealth + ': every house keeps every rule (' + N + ' seeds, all ends)', bad.length === 0, bad.filter(Boolean).join(' | ') + (bad.length > 5 ? ' ... ' + bad.length + ' in all' : ''));
  console.log('  ' + wealth + ': ' + sigs.size + ' distinct of ' + N + '; frames ' + JSON.stringify(kinds) + '; tris mean ' + Math.round(tsum / N) + ', max ' + tmax + ' (cap ' + Q.CAP[wealth] + ')');
  console.log('    parts: ' + Object.keys(parts).sort().map(k => k + ' ' + parts[k]).join(', '));
  const N1 = Math.min(N, 1000);
  T.ok(wealth + ': high variety (distinct > 60% of the first ' + N1 + ' seeds)', first > N1 * .6, first + ' of ' + N1);
  const M = Q.WEALTH[wealth], offered = new Set();
  for (const key of ['family', 'door', 'feature', 'roof', 'step', 'top', 'awn']) for (const e of M[key]) if (e[0] !== 'none') offered.add(e[0]);
  const missing = [...offered].filter(p => !parts[p]);
  T.ok(wealth + ': every part its menus offer is used', missing.length === 0, 'never used: ' + missing.join(', '));
}

/* determinism, JSON round-trip, edit delta, spoke colour, shared run heights */
const H0 = Q.house({ wealth: 'middle', seed: 4242, id: 'm-4242', ends: 'l', sp: 3 });
T.ok('the same seed and options give the same house', JSON.stringify(H0) === JSON.stringify(Q.house({ wealth: 'middle', seed: 4242, id: 'm-4242', ends: 'l', sp: 3 })));
T.ok('the record is plain data (survives JSON whole)', JSON.stringify(JSON.parse(JSON.stringify(H0))) === JSON.stringify(H0));
T.ok('spoke colour is carried on style.sp', H0.style.sp === 3 && Q.house({ wealth: 'middle', seed: 4242 }).style.sp === null);
const rA = Q.house({ wealth: 'middle', seed: 101, ends: 'l', run: { plinth: .55, hs: [3.2, 3.0, 2.9] } });
const rB = Q.house({ wealth: 'middle', seed: 202, ends: 'r', run: { plinth: .55, hs: [3.2, 3.0, 2.9] } });
T.ok('party-wall run shares plinth line and storey heights', rA.frame.plinth === rB.frame.plinth && JSON.stringify(rA.frame.hs) === JSON.stringify(rB.frame.hs));

const up = 'F.1.0';
const E = Q.edit(H0, { slot: up, part: H0.slots[up] === 'tib' ? 'tibVal' : 'tib' });
const changed = Object.keys(Object.assign({}, H0.slots, E.slots)).filter(k => H0.slots[k] !== E.slots[k]);
T.ok('an edit by slot id changes that slot alone', changed.length === 1 && changed[0] === up, changed.join(','));
T.ok('the edit leaves the original whole', H0.slots[up] !== E.slots[up] && Q.house({ wealth: 'middle', seed: 4242, id: 'm-4242', ends: 'l', sp: 3 }).slots[up] === H0.slots[up]);

/* negatives: each fault must fail and its fix must pass */
const find = (w, opts, pred) => { for (let i = 0; i < 5000; i++) { const h = Q.house(Object.assign({ wealth: w, seed: 7919 * i + 3 }, opts)); if (pred(h)) return h; } throw new Error('no house for negative'); };
const mid = find('middle', { ends: '' }, h => h.frame.kind === 'row');
T.neg('a jharokha on a middle house is refused', sound, Q.edit(mid, { slot: 'F.1.1', part: 'jharokha' }), mid);
T.neg('a window on a party face is refused', sound, Q.edit(mid, { slot: 'E.1.0', part: 'tib' }), mid);
const twoFam = Q.edit(mid, { slot: 'F.1.0', part: mid.slots['F.1.0'] === 'tib' ? 'tibVal' : 'tib' });
T.neg('two window families on one house are refused', sound, twoFam, mid);
T.neg('a banned Xanadu part (cumba) is refused', sound, Q.edit(mid, { slot: 'F.1.0', part: 'cumba' }), mid);
const badStep = JSON.parse(JSON.stringify(mid)); badStep.interior.steps[0].cz += 1.5;
T.neg('a roof step off the back wall is refused', sound, badStep, mid);
const port = find('rich', { ends: 'lr' }, h => h.slots['F.0.' + h.style.doorBay] === 'portico');
const awnPort = Q.edit(port, { slot: 'F.awn.' + port.style.doorBay, part: 'cloth' });
T.neg('an awning over a portico is refused', sound, awnPort, port);

/* The hill adaptation (settlements/theodiga/PLAN-PROVINCE.md 2d): the slope forms, Qiblai's share of Theodiga's houses */
{
  const M = 200, bad = [], drops = {};
  for (const wealth of ['poor', 'middle', 'rich']) for (const drop of Object.keys(Q.DROPS)) for (let i = 0; i < M; i++) {
    const H = Q.house({ wealth, seed: 7001 * i + 13, id: 'h', drop }), F = H.frame, v = Q.validate(H);
    if (v.length) bad.push(`${wealth}/${drop}#${i}: ${v.join(';')}`);
    const und = (H.interior.bodies || []).find(b => b.id === 'under');
    if (F.nd > 0 !== !!und) bad.push(`${wealth}/${drop}#${i}: undercroft room ${!!und} for nd ${F.nd}`);
    if (und && Math.abs(und.doors[0].at[1] - (F.cz - F.D / 2)) > .01) bad.push(`${wealth}/${drop}#${i}: the undercroft's door is not in the back wall`);
    if (H.interior.bodies[0].id !== 'house') bad.push(`${wealth}/${drop}#${i}: the house is not the first body`);
    if (drop !== 'flat' && F.kind !== 'row') bad.push(`${wealth}/${drop}#${i}: a slope form on a ${F.kind} frame`);
    drops[wealth + '/' + drop] = F.drop;
  }
  T.ok('every slope form keeps every rule, its undercroft reaches the street floor with its door in the back wall', bad.length === 0, bad.slice(0, 6).join(' | '));
  const tk = Q.takes('middle'), forms = Object.keys(tk).sort((a, b) => tk[a].drop - tk[b].drop);
  T.ok('the forms\' takes tile the drops with no gap (each ends where the next begins)', forms.every((f, i) => i === forms.length - 1 || Math.abs(tk[f].take[1] - tk[forms[i + 1]].drop) < 1e-9), JSON.stringify(tk));
  T.ok('a two-undercroft house drops more than a one, a one more than a cellar', drops['poor/two'] > drops['poor/one-tall'] && drops['poor/one'] > drops['poor/cellar'] && drops['poor/flat'] === 0, JSON.stringify(drops));
  const flat = Q.house({ wealth: 'middle', seed: 4412 }), flat0 = Q.house({ wealth: 'middle', seed: 4412, drop: 'flat' });
  T.ok('a flat house is the record it was (no undercroft slot or body, the same signature)', !flat.slots['U.0.0'] && !flat.interior.bodies.some(b => b.id === 'under') && Q.signature(flat) === Q.signature(flat0) && !/flat/.test(Q.signature(flat)));
  const cap = Q.house({ wealth: 'poor', seed: 4412, drop: 'two' });
  T.ok('a slope form\'s cap grows by UNDER_CAP a lower storey', Q.capOf(cap) === 5000 + 2 * Q.UNDER_CAP, Q.capOf(cap));
  const U1 = Q.house({ wealth: 'middle', seed: 4412, drop: 'one' }), noDoor = JSON.parse(JSON.stringify(U1)); delete noDoor.slots['U.0.0'];
  T.neg('an undercroft with no door onto the terrace below is refused', sound, noDoor, U1);
  const cellar = Q.house({ wealth: 'middle', seed: 4412, drop: 'cellar' }), cellarDoor = JSON.parse(JSON.stringify(cellar)); cellarDoor.slots['U.0.0'] = 'underDoor';
  T.neg('a cellar with a door is refused (a grille-lit store, no room)', sound, cellarDoor, cellar);
  const corner = JSON.parse(JSON.stringify(U1)); corner.frame.kind = 'corner';
  T.neg('a slope form on a corner frame is refused (its street side would hang over the fall)', sound, corner, U1);
  const short = JSON.parse(JSON.stringify(U1)); short.frame.yU += .5;
  T.neg('an undercroft short of the street floor is refused', sound, short, U1);
}

T.done();
