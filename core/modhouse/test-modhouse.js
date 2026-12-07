#!/usr/bin/env node
/* core/modhouse/test-modhouse.js: the record engine (KMODHOUSE) on a toy kit: a box of bays and storeys, a window or a door
   in each front slot. Checks what every kit on the engine relies on:
     - a house is deterministic in (wealth, seed), and its id defaults to idPrefix + seed;
     - draws are order-free: a slot's part depends on (seed, slot id) only, so changing one menu moves no other slot;
     - a weighted pick follows its weights (and a zero weight is never drawn);
     - edit is a delta: one slot or style changed, need and tris redone, the original left as it was;
     - validate collects every broken rule (a rule that throws is broken); signature tells houses apart;
     - the fit hook: with none every candidate fits, a hook decides, setFit(null) clears it;
     - kits/xanadu's record (extra/88p) is a spec on this engine.
   Negatives, each a fault and its fix: a rule broken by an edit, a missing spec function, an unknown wealth.
     node core/modhouse/test-modhouse.js */
'use strict';
const path = require('path');
const T = require('../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const KMH = require('./10-core-modhouse.js');
const { u, pickW, irng } = KMH;

/* the toy kit */
function toy(menuWin) {
  return KMH.create({
    name: 'TOY', idPrefix: 'toy-',
    parts: { win: { slot: 'window', tris: 10 }, shut: { slot: 'window', tris: 12 }, door: { slot: 'door', tris: 30 } },
    wealth: { poor: { frame: [['box', 1]], win: menuWin || [['win', 3], ['shut', 1]] }, rich: { frame: [['box', 1], ['tall', 1]], win: [['win', 1]] } },
    cap: { poor: 500, rich: 900 }, frameTris: { poor: 100, rich: 150 },
    frameOf: (seed, wealth, kind) => ({ lot: { w: 10, d: 10 }, frame: { kind, bays: irng(seed, 'bays', 2, 5), storeys: kind === 'tall' ? 3 : irng(seed, 'storeys', 1, 2) } }),
    styleOf: (seed, wealth) => ({ wash: pickW(seed, 'wash', [['white', 2], ['ochre', 1]]) }),
    fill: (seed, wealth, F) => { const s = {}; for (let st = 0; st < F.storeys; st++) for (let b = 0; b < F.bays; b++)
      s['F.' + st + '.' + b] = st === 0 && b === 0 ? 'door' : pickW(KRAND.child(seed, 'F.' + st + '.' + b), 'part', toyMenu(wealth)); return s; },
    needOf: H => ({ w: H.frame.bays * 2, d: 6 }),
    extraTris: H => H.style.wash === 'ochre' ? 5 : 0,
    interior: (H, E) => { const c = [1, 2, 3].map(n => ({ key: H.id + '#' + n, n })); return c.find(it => E.fits(it)) || null; },
    rules: { 'one door': H => Object.values(H.slots).filter(p => p === 'door').length === 1 ? [] : ['doors: ' + Object.values(H.slots).filter(p => p === 'door').length],
      'under the cap': H => H.tris <= ({ poor: 500, rich: 900 })[H.wealth] ? [] : ['tris ' + H.tris] }
  });
  function toyMenu(w) { return w === 'poor' ? (menuWin || [['win', 3], ['shut', 1]]) : [['win', 1]]; }
}

const E = toy();
const N = 3000;
/* determinism and ids */
const a = E.house({ wealth: 'poor', seed: 42 }), b = E.house({ wealth: 'poor', seed: 42 });
T.ok('a house is deterministic in (wealth, seed)', JSON.stringify(a) === JSON.stringify(b));
T.ok('an id defaults to idPrefix + seed', a.id === 'toy-42' && E.house({ wealth: 'poor', seed: 42, id: 'x' }).id === 'x');
T.ok('need, tris and interior are on the record', a.need.w === a.frame.bays * 2 && a.tris > 0 && a.interior && a.interior.n === 1);
/* order-free: a different window menu moves only window choices, never the frame or the style */
const E2 = toy([['shut', 1]]);
let same = 0;
for (let i = 0; i < N; i++) { const p = E.house({ wealth: 'poor', seed: i }), q = E2.house({ wealth: 'poor', seed: i });
  if (JSON.stringify(p.frame) === JSON.stringify(q.frame) && JSON.stringify(p.style) === JSON.stringify(q.style) && p.slots['F.0.0'] === q.slots['F.0.0']) same++; }
T.ok('draws are order-free: a changed menu moves no frame, style or other slot (' + N + ' seeds)', same === N, same + ' of ' + N);
/* weights */
let white = 0, zero = 0;
for (let i = 0; i < N; i++) { if (pickW(i, 'w', [['white', 2], ['ochre', 1]]) === 'white') white++; if (pickW(i, 'z', [['a', 1], ['never', 0]]) === 'never') zero++; }
T.ok('a weighted pick follows its weights (2:1 within 5%)', Math.abs(white / N - 2 / 3) < .05, (white / N).toFixed(3));
T.ok('a zero weight is never drawn', zero === 0, zero);
T.ok('a unit draw is in [0, 1)', [0, 1, 2, 99].every(s => { const x = u(s, 'n', 0); return x >= 0 && x < 1; }));
/* edit is a delta */
const ed = E.edit(a, { slot: 'F.0.1', part: 'shut' });
const changed = Object.keys(a.slots).filter(k => a.slots[k] !== ed.slots[k]);
T.ok('edit changes the one slot named, and redoes tris', changed.every(k => k === 'F.0.1') && ed.slots['F.0.1'] === 'shut' && ed.tris === E.trisOf(ed));
T.ok('edit leaves the original as it was', JSON.stringify(a) === JSON.stringify(b));
T.ok('edit by style', E.edit(a, { style: 'wash', value: 'ochre' }).style.wash === 'ochre');
/* validate and signature */
let bad = 0, sigs = new Set();
for (let i = 0; i < N; i++) { const H = E.house({ wealth: i % 2 ? 'rich' : 'poor', seed: i }); bad += E.validate(H).length; sigs.add(E.signature(H)); }
T.ok('every toy house passes its rules', bad === 0, bad);
T.ok('signatures tell houses apart (over 20 kinds)', sigs.size > 20, sigs.size);
T.ok('a rule that throws is broken, not skipped', KMH.create(Object.assign({}, {
  name: 'T2', parts: {}, wealth: { poor: { frame: [['box', 1]] } }, frameOf: () => ({ lot: {}, frame: { kind: 'box', storeys: 1 } }), styleOf: () => ({}), fill: () => ({}), needOf: () => ({}),
  rules: { boom: () => { throw new Error('no'); } } })).validate({ slots: {}, frame: {} }).join() === 'boom: threw no');
/* the fit hook */
const E3 = toy();
E3.setFit(it => it.n === 3);
const f3 = E3.house({ wealth: 'poor', seed: 7 }).interior;
E3.setFit(null);
T.ok('the fit hook decides which candidate the record keeps, and setFit(null) clears it', f3.n === 3 && E3.house({ wealth: 'poor', seed: 7 }).interior.n === 1 && E3.fits({}));
/* kits/xanadu's record is a spec on the engine */
const X = require(path.join(ROOT, 'kits', 'xanadu', 'extra', '88p-xa-mod-record.js'));
T.ok('kits/xanadu XMOD is a KMODHOUSE engine', X.name === 'XMOD' && typeof X.fits === 'function' && X.house({ wealth: 'rich', seed: 5 }).tris === X.trisOf(X.house({ wealth: 'rich', seed: 5 })));
/* batch seed reroll helper (seedFor = KRAND.hash at batchSeed 0, shifted when non-zero) */
const s0 = KMH.seedFor(35201, 1, 2);
KMH.setBatchSeed(987654);
const s1 = KMH.seedFor(35201, 1, 2);
KMH.setBatchSeed(0);
T.ok('seedFor matches KRAND.hash at batchSeed 0 and shifts cleanly on reroll', s0 === KRAND.hash(35201, 1, 2) && s1 !== s0 && KMH.seedFor(35201, 1, 2) === s0 && !!KMH.seeds()[a.id]);

/* two-axis opt-in cross-kit mixing (buildingMix + detailMix) & architectural guardrails */
require('./20-modhouse-donors.js');
const GHost = KMH.create({
  name: 'GHOST', idPrefix: 'gh-', kitId: 'pylon',
  lockedSlots: ['frame', 'F.roof', 'profile'],
  graftSlots: {
    'G.awning': { category: 'awning', allowDonors: ['iziz-vernacular', 'shell'], forbidTags: ['colonial', 'floral', 'thatch'] },
    'G.yard': { category: 'yard_dress', allowDonors: ['iziz-vernacular', 'shell', 'dilihan'], forbidTags: ['floral'] }
  },
  parts: { flatRoof: { slot: 'roof', tris: 100 }, door: { slot: 'door', tris: 30 } },
  wealth: { poor: { frame: [['vault', 1]] }, rich: { frame: [['slab', 1]] } },
  cap: { poor: 900, rich: 1400 }, frameTris: { poor: 120, rich: 200 },
  frameOf: (seed, wealth, kind) => ({ lot: { w: 12, d: 12 }, frame: { kind, storeys: wealth === 'rich' ? 2 : 1 } }),
  styleOf: () => ({ profile: 'stadium' }),
  fill: () => ({ 'F.0.0': 'door', 'F.roof': 'flatRoof' }),
  needOf: () => ({ w: 8, d: 8 })
});
const purePol = KMH.mixPolicy({ foundingKit: 'pylon' });
T.ok('mixPolicy defaults strictly to 100% foundingKit and 0% detailMix', purePol.buildingMix.pylon === 1 && purePol.detailMix.rate === 0);
const hPure = GHost.house({ wealth: 'poor', seed: 19 });
T.ok('without detailMix, H.grafts is empty {}', Object.keys(hPure.grafts).length === 0 && GHost.validate(hPure).length === 0);

const mixPol = KMH.mixPolicy({
  foundingKit: 'pylon',
  buildingMix: { pylon: 75, 'iziz-vernacular': 25 },
  detailMix: { rate: 0.4, donors: { 'iziz-vernacular': 0.6, shell: 0.4, marr: 0.5 } } /* marr ignored by allowDonors */
});
let pylLots = 0, graftHits = 0, orderOk = 0, graftBad = 0;
for (let i = 0; i < 1000; i++) {
  if (KMH.pickBuildingKit(777, i, mixPol) === 'pylon') pylLots++;
  const hm = GHost.house({ wealth: 'poor', seed: i, detailMix: mixPol.detailMix });
  const hp = GHost.house({ wealth: 'poor', seed: i });
  if (JSON.stringify(hm.frame) === JSON.stringify(hp.frame) && JSON.stringify(hm.slots) === JSON.stringify(hp.slots)) orderOk++;
  graftHits += Object.keys(hm.grafts).length;
  graftBad += GHost.validate(hm).length;
}
T.ok('pickBuildingKit follows buildingMix 75/25 within 5%', Math.abs(pylLots / 1000 - 0.75) < 0.05, (pylLots / 1000).toFixed(3));
T.ok('detailMix rolls accents at ~40% per graftSlot without moving frame or native slots',
  orderOk === 1000 && graftBad === 0 && Math.abs(graftHits / 2000 - 0.4) < 0.06, 'hits=' + graftHits + '/2000');

const badLocked = GHost.edit(hPure, { graft: 'F.roof', part: 'iziz-vernacular:orange_awning' });
const badDonor = GHost.edit(hPure, { graft: 'G.awning', part: 'marr:ceramic_urn' });
const goodGraft = GHost.edit(hPure, { graft: 'G.awning', part: 'shell:blast_visor' });
T.neg('grafting a locked architectural slot (F.roof) is caught by validate', H => GHost.validate(H).length === 0, badLocked, goodGraft);
T.neg('grafting a disallowed donor/category is caught by validate', H => GHost.validate(H).length === 0, badDonor, goodGraft);

/* negatives: a fault and its fix */
const two = E.edit(a, { slot: 'F.0.1', part: 'door' });
T.neg('an edit that breaks a rule is caught by validate', H => E.validate(H).length === 0, two, a);
const okSpec = { name: 'T3', parts: {}, wealth: { poor: { frame: [['box', 1]] } }, frameOf: () => ({ lot: {}, frame: { kind: 'box', storeys: 1 } }), styleOf: () => ({}), fill: () => ({}), needOf: () => ({}) };
const noFill = Object.assign({}, okSpec); delete noFill.fill;
T.neg('a spec without fill is refused', s => { try { KMH.create(s); return true; } catch (e) { return false; } }, noFill, okSpec);
T.neg('an unknown wealth is refused', w => { try { E.house({ wealth: w, seed: 1 }); return true; } catch (e) { return false; } }, 'gold', 'poor');
T.done();
