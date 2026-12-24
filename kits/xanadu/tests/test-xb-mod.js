#!/usr/bin/env node
/* The Black Ninth's camp houses, the record (kits/xanadu/extra/88ze-xb-mod-record.js, XBMOD; PLAN-BANDITS.md XB0) on tools/ktest.js.
   Over N seeds (default 10,000) a standing and a stage:
     - every rule holds (the standing's menus, no void opening, one front door, tent flaps only on tents, no hold at a
       foothold, the one glass pane on the Abbot's storey, captives on the ground tier, the shattered stage ruined, caps);
     - every frame the standing can take is drawn, and the records vary (> 60% of 1,000 distinct);
     - the same seed gives the same record, and an edit changes only its slot;
     - every house is an interiors item with a room or a body, every opening has a closer;
     - XBMOD.forSlot fills the outlaw HQ's slot kinds (core/camp 52) with a sound house at every stage;
     - T.neg: a void doorway, a hold at a foothold, a cage on the top tier, a second glass pane are each caught. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const XB = require(path.join(__dirname, '..', 'extra', '88ze-xb-mod-record.js'));

const N = +process.argv[2] || 10000;
const FRAMES = {raider: ['windbreak', 'hut', 'caves'], sworn: ['house', 'hut', 'caves'], ninth: ['hold']};

for (const wealth of ['raider', 'sworn', 'ninth']) {
  for (const stage of XB.STAGES) {
    const broken = [], sigs = new Set(), frames = {};
    let noItem = 0, maxTris = 0;
    for (let i = 0; i < N; i++) {
      const H = XB.house({wealth, stage, seed: 700001 * i + 17, id: `xb-${wealth}-${stage}-${i}`});
      const v = XB.validate(H);
      if (v.length && broken.length < 5) broken.push(`${H.id}: ${v.join('; ')}`);
      if (i < 1000) sigs.add(XB.signature(H));
      frames[H.frame.kind] = (frames[H.frame.kind] || 0) + 1;
      const it = H.interior;
      if (!it || !(it.rooms.length + it.bodies.length)) noItem++;
      if (H.tris > maxTris) maxTris = H.tris;
    }
    const want = wealth === 'ninth' && stage === 'foothold' ? ['windbreak'] : FRAMES[wealth];
    const missing = want.filter(f => !frames[f]);
    console.log(`  ${wealth} ${stage}: ${sigs.size}/1000 distinct; frames ${JSON.stringify(frames)}; tris max ${maxTris}`);
    T.ok(`${wealth} at ${stage}: every house keeps every rule (${N} seeds)`, broken.length === 0, broken.join(' | '));
    T.ok(`${wealth} at ${stage}: every frame it can take is drawn`, !missing.length, 'missing ' + missing.join(', '));
    T.ok(`${wealth} at ${stage}: the records vary (> 60% of 1,000 distinct)`, sigs.size >= 600, `${sigs.size}/1000`);
    T.ok(`${wealth} at ${stage}: every house is an interiors item`, noItem === 0, `${noItem} without rooms`);
  }
}

/* the interiors (XB4): every built house's levels share the back and west walls (the planner's stair rule), each level inside the
   storey's head and the doors on the outline; the negative: a level's own centred outline shares no wall with the one above */
{
  const sharesBW = (L) => L.every(l => {const xs = l.poly.map(p => p[0]), zs = l.poly.map(p => p[1]);
    return Math.abs(Math.min(...xs) - Math.min(...L[L.length - 1].poly.map(p => p[0]))) < 1e-6 && Math.abs(Math.min(...zs) - Math.min(...L[L.length - 1].poly.map(p => p[1]))) < 1e-6;});
  const bad = [];
  for (let i = 0; i < 400; i++) for (const wealth of ['sworn', 'ninth']) {
    const H = XB.house({wealth, seed: 900007 * i + 3, id: 'ix' + i});const B = H.interior.bodies[0];if (!B) continue;
    const ST = XB.storeysOf(H.frame);
    if (!sharesBW(B.levels)) bad.push(H.id + ' levels share no back and west wall');
    B.levels.forEach((l, s) => {const xs = l.poly.map(p => p[0]), zs = l.poly.map(p => p[1]);
      if (Math.max(...xs) > ST[s].wt / 2 + 1e-3 || Math.max(...zs) > ST[s].dt / 2 + 1e-3) bad.push(H.id + ' level ' + s + ' outside its head');});
    for (const d of B.doors) if (Math.abs(Math.abs(d.at[1]) - (d.at[1] > 0 ? ST[0].dt / 2 : ST[ST.length - 1].dt / 2)) > 1e-3) bad.push(H.id + ' door off the outline');
  }
  T.ok('every built house\'s levels share the back and west walls, inside their heads, the doors on the outline', !bad.length, bad.slice(0, 3).join(' | '));
  const H = XB.house({wealth: 'ninth', seed: 31, id: 'neg'}), ST = XB.storeysOf(H.frame);
  const centred = ST.map(st => ({poly: [[-st.wt / 2, -st.dt / 2], [st.wt / 2, -st.dt / 2], [st.wt / 2, st.dt / 2], [-st.wt / 2, st.dt / 2]]}));
  T.neg('a centred outline a storey is caught', L => sharesBW(L), centred, H.interior.bodies[0].levels);
}

/* determinism and edits by slot id */
{
  const a = XB.house({wealth: 'sworn', seed: 4242, id: 'a'}), b = XB.house({wealth: 'sworn', seed: 4242, id: 'a'});
  T.ok('the same seed gives the same record', JSON.stringify(a) === JSON.stringify(b));
  const k = Object.keys(a.slots).find(s => a.slots[s] === a.style.win) || Object.keys(a.slots)[0];
  const alt = XB.PARTS[a.slots[k]].slot === 'window' ? (a.slots[k] === 'horn_pane' ? 'tib_shutter' : 'horn_pane') : a.slots[k];
  const e = XB.edit(a, {slot: k, part: alt});
  const moved = Object.keys(a.slots).filter(s => s !== k && a.slots[s] !== e.slots[s]);
  T.ok('an edit changes only its own slot', e.slots[k] === alt && !moved.length, moved.join(','));
  T.ok('the edited house still keeps every rule', XB.validate(e).length === 0, XB.validate(e).join('; '));
}

/* the outlaw HQ's slot kinds (core/camp 52's fills) */
{
  const bad = [];
  for (const stage of XB.STAGES) for (const kind of ['boss', 'vault', 'beds', 'cages', 'store', 'other']) for (let i = 0; i < 200; i++) {
    const H = XB.forSlot(kind, {seed: i * 977 + 3, stage, id: `hq-${kind}-${i}`});
    const v = XB.validate(H);
    if (v.length && bad.length < 4) bad.push(`${kind} ${stage}: ${v.join('; ')}`);
    if (kind === 'cages' && !H.need.captives && bad.length < 4) bad.push(`cages ${stage}: no captives held`);
    if (kind === 'beds' && !H.need.beds && bad.length < 4) bad.push(`beds ${stage}: no beds`);
  }
  T.ok('XBMOD.forSlot fills every HQ slot kind with a sound house at every stage', !bad.length, bad.join(' | '));
}

/* the negatives: each rule catches its fault and passes the fix */
const hold = XB.house({wealth: 'ninth', seed: 99, id: 'n'});
const caves = XB.house({wealth: 'raider', seed: 1, id: 'c', frame: 'caves'});
let cavesUp = caves;
for (let s = 2; cavesUp.frame.tiers < 2; s++) cavesUp = XB.house({wealth: 'raider', seed: s, id: 'c', frame: 'caves'});
const rule = name => H => XB.RULES[name](H).length === 0;
T.neg('a doorway with no closer (a black void) is caught', rule('no-void-openings'),
  XB.edit(hold, {slot: 'F.0.' + hold.style.doorBay, part: 'bare_hole'}), hold);
T.neg('a hold at a foothold is caught', rule('hold-not-at-foothold'), XB.edit(hold, {style: 'stage', value: 'foothold'}), hold);
T.neg('a cage above the ground tier is caught', rule('captives-on-the-ground'), XB.edit(cavesUp, {slot: 'C.1.0', part: 'front_grate'}), cavesUp);
const twoPanes = XB.edit(XB.edit(hold, {slot: 'F.1.0', part: 'glass_pane'}), {slot: 'F.' + (hold.frame.storeys - 1) + '.1', part: 'glass_pane'});
T.neg('a second glass pane is caught', rule('one-glass-pane'), twoPanes, XB.edit(twoPanes, {slot: 'F.1.0', part: 'lacquer_shutter'}));
T.done();
