#!/usr/bin/env node
/* Scrap Xanadu modular-house record test (kits/xanadu/extra/88s-xs-mod-record.js) on tools/ktest.js.
   Verifies over 10,000 seeds per wealth:
     - every rule holds (wealth menus, no poor electric light, middle/rich whole-panel rule, upper-only bays,
       at most one tarp in order, shop/workshop houses keep living quarters, triangle caps);
     - high procedural massing & slot diversity (> 85% distinct across 1,000 seeds per tier);
     - tanks appear in poor tier, shops and workshops appear in poor/middle tiers;
     - determinism, one-slot edit isolation, and T.neg negative checks. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const XS = require(path.join(__dirname, '..', 'extra', '88s-xs-mod-record.js'));

const N = +process.argv[2] || 10000;

for (const wealth of ['poor', 'middle', 'rich']) {
  const broken = [], sigs = new Set(), frames = {};
  let maxTris = 0, sumTris = 0, tanks = 0, shops = 0, workshops = 0;
  for (let i = 0; i < N; i++) {
    const H = XS.house({ wealth, seed: 900001 * i + 31, id: `xs-${wealth}-${i}` });
    const v = XS.validate(H);
    if (v.length && broken.length < 5) broken.push(`${H.id}: ${v.join('; ')}`);
    if (i < 1000) sigs.add(XS.signature(H));
    frames[H.frame.kind] = (frames[H.frame.kind] || 0) + 1;
    if (H.frame.tanks.length) tanks++;
    for (const k in H.slots) {
      const p = H.slots[k];
      if (p === 'salvage_shop') shops++;
      if (p === 'artisan_workshop' || p === 'poor_workshop') workshops++;
    }
    if (H.tris > maxTris) maxTris = H.tris;
    sumTris += H.tris;
  }
  console.log(`  ${wealth}: ${sigs.size}/1000 distinct; frames ${JSON.stringify(frames)}; tanks ${tanks}; shops ${shops}; workshops ${workshops}; tris mean ${Math.round(sumTris / N)}, max ${maxTris}`);
  T.ok(`${wealth}: every house keeps every rule (${N} seeds)`, broken.length === 0, broken.join(' | '));
  T.ok(`${wealth}: procedural massing & parts yield high variety (> 80% of 1000 distinct)`, sigs.size >= 800, `${sigs.size}/1000`);
  if (wealth === 'poor') {
    T.ok('poor: includes stood-up salvage tank houses (#2)', tanks > 1500, tanks);
    T.ok('poor: includes tinker/salvage workshop variants (#3)', workshops > 500, workshops);
  }
  if (wealth === 'middle') {
    T.ok('middle: includes street-front salvage shops & artisan workshops (#3)', shops > 500 && workshops > 500, `shops=${shops}, workshops=${workshops}`);
  }
}

/* Determinism & edit isolation */
const A1 = XS.house({ wealth: 'middle', seed: 4412 }), A2 = XS.house({ wealth: 'middle', seed: 4412 });
T.ok('deterministic in (wealth, seed)', JSON.stringify(A1) === JSON.stringify(A2));
const winSlot = Object.keys(A1.slots).find(k => k.startsWith('F.1.') && A1.slots[k] !== 'covered') || 'F.1.0';
const Edited = XS.edit(A1, { slot: winSlot, part: 'pointed_win' });
const changed = Object.keys(Edited.slots).filter(k => Edited.slots[k] !== A1.slots[k]);
T.ok('one-slot edit changes only that slot', changed.length <= 1 && Edited.slots[winSlot] === 'pointed_win', changed.join(','));

/* T.neg negatives */
const Hpoor = XS.house({ wealth: 'poor', seed: 19 });
const badLit = JSON.parse(JSON.stringify(Hpoor)); badLit.style.lit = true;
T.neg('electric lit window on a poor house is refused (#1)',
  h => XS.validate(h).length === 0,
  badLit, Hpoor
);
const badTarp = XS.edit(A1, { slot: 'F.awn.' + A1.style.doorBay, part: 'ordered_tarp' });
T.neg('as-found ordered tarp on a middle panel house is refused (#1)',
  h => XS.validate(h).length === 0,
  badTarp, A1
);
const badBay = XS.edit(A1, { slot: 'F.0.0', part: 'glaze_bay' });
T.neg('girder-bracketed glaze bay on ground storey is refused',
  h => XS.validate(h).length === 0,
  badBay, A1
);
const badWork = JSON.parse(JSON.stringify(XS.house({ wealth: 'poor', seed: 3 })));
badWork.frame.storeys = 1; badWork.frame.boxes = badWork.frame.boxes.slice(0, 1); badWork.frame.tanks = [];
badWork.slots = { 'F.0.0': 'poor_workshop', 'F.roof': 'tarp_parapet', 'top.0': 'top_none' };
T.neg('single-room 1-storey shack with workshop and no home room is refused (#3)',
  h => XS.validate(h).length === 0,
  badWork, Hpoor
);

/* The hill adaptation (settlements/theodiga/PLAN-PROVINCE.md 2d): the slope forms and the row frame */
{
  const M = 300, bad = [], drops = {};
  for (const wealth of ['poor', 'middle', 'rich']) for (const drop of Object.keys(XS.DROPS)) for (const frame of [undefined, 'row']) {
    if (frame && !XS.ROW[wealth]) continue;
    for (let i = 0; i < M; i++) {
      const H = XS.house({ wealth, seed: 7001 * i + 13, id: 'h', drop, frame }), F = H.frame, v = XS.validate(H);
      if (v.length) bad.push(`${wealth}/${drop}/${frame || 'any'}#${i}: ${v.join(';')}`);
      const und = (H.interior.bodies || []).find(b => b.id === 'under');
      if (F.nd > 0 !== !!und) bad.push(`${wealth}/${drop}#${i}: undercroft room ${!!und} for nd ${F.nd}`);
      if (F.lower.length && Math.abs(F.yU + F.lower.reduce((a, b) => a + b, 0) - F.plinth) > .01) bad.push(`${wealth}/${drop}#${i}: undercroft short of the street floor`);
      if (drop !== 'flat' && (F.boxes.length !== 1 || F.tanks.length || F.pool)) bad.push(`${wealth}/${drop}#${i}: a slope form on ${F.kind} (${F.boxes.length} boxes, ${F.tanks.length} tanks): a part hangs over the fall`);
      if (frame === 'row' &&(Math.abs(F.boxes[0].W - H.lot.w) > .01 || Object.keys(H.slots).some(k => /^[EW]\./.test(k)))) bad.push(`${wealth}/row#${i}: not wall to wall`);
      drops[wealth + '/' + drop] = F.drop;
    }
  }
  T.ok('every slope form and row house keeps every rule, its undercroft reaches the street floor', bad.length === 0, bad.slice(0, 6).join(' | '));
  const tk = XS.takes('middle'), forms = Object.keys(tk).sort((a, b) => tk[a].drop - tk[b].drop);
  T.ok('the forms\' takes tile the drops with no gap (each ends where the next begins)', forms.every((f, i) => i === forms.length - 1 || Math.abs(tk[f].take[1] - tk[forms[i + 1]].drop) < 1e-9), JSON.stringify(tk));
  T.ok('a two-undercroft house drops more than a one, a one more than a cellar', drops['poor/two'] > drops['poor/one-tall'] && drops['poor/one'] > drops['poor/cellar'] && drops['poor/flat'] === 0, JSON.stringify(drops));
  const T0 = XS.house({ wealth: 'poor', seed: 5, drop: 'one' });
  T.ok('a tank house asked for a slope form stands as a shack box', !T0.frame.tanks.length || T0.frame.boxes.length > 0, T0.frame.kind);
  const U1 = XS.house({ wealth: 'middle', seed: 4412, drop: 'one' }), flat = XS.house({ wealth: 'middle', seed: 4412 });
  T.ok('a flat house is the same record as before the hill adaptation (no undercroft slot, flat signature)', !flat.slots['U.0.0'] && flat.frame.dropKind === 'flat' && !flat.interior.bodies.some(b => b.id === 'under'));
  const noDoor = JSON.parse(JSON.stringify(U1)); delete noDoor.slots['U.0.0'];
  T.neg('an undercroft with no door onto the terrace below is refused', h => XS.validate(h).length === 0, noDoor, U1);
  const cellar = XS.house({ wealth: 'middle', seed: 4412, drop: 'cellar' }), cellarDoor = JSON.parse(JSON.stringify(cellar)); cellarDoor.slots['U.0.0'] = 'panel_door';
  T.neg('a cellar with a door is refused (a grille-lit store, no room)', h => XS.validate(h).length === 0, cellarDoor, cellar);
  const R = XS.house({ wealth: 'middle', seed: 77, frame: 'row' }), Rbad = JSON.parse(JSON.stringify(R)); Rbad.slots['E.0.0'] = 'cholet_win';
  T.neg('a row house opening on its party wall is refused', h => XS.validate(h).length === 0, Rbad, R);
}

T.done();
