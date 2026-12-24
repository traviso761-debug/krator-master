#!/usr/bin/env node
/* core/modhouse/test-modhouse-p.js: the opt-in helpers from PROPOSALS.md (P1-P6, P9-P11; P3's packer side is
   tools/kit_rooms.py --mod-record), on a toy kit and on Xanadu's record (kits/xanadu/extra/88p XMOD, read, never changed):
     P1  lotPick: the same picks as Xanadu's own town glue (88rc XMODCITY) over 3000 lots, with and without a menu; the fixed
         share; a lot that takes no house; buildingMix; a district's mix dropped (approx) on a menu entry; distinctWeights
     P2  exportHouse: ids unique and stable, rooms under their house, fixtures from the programme, a furnished plan's order
         moves no id, store holds by CARGO.md's rule; editLog and replay; a quest's query
     P5  ix: a toy kit's interior from the helper plans clean (no warning, every room reached, doors on the outline)
     P6  states: ruined, worn, reclaimed, building over Xanadu houses; a ruin's interior still plans and is reached; a state
         survives an edit; the base round-trips
     P4  layout, instances, impostors;  P9 material gaps;  P10 facade helpers;  P11 stacking
     P3  kit_rooms.py --mod-record writes Qiblai's menu entries, and lotPick's picks name them with the page's rooms
   Negatives, each a fault and its fix.
     node core/modhouse/test-modhouse-p.js [N] */
'use strict';
const path = require('path'), cp = require('child_process'), fs = require('fs');
const T = require('../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const KMH = require('./10-core-modhouse.js');
for (const f of ['20-modhouse-donors.js', '30-modhouse-lot.js', '40-modhouse-ids.js', '50-modhouse-ix.js', '60-modhouse-states.js',
  '64-modhouse-layout.js', '66-modhouse-materials.js', '80-modhouse-facade.js', '90-modhouse-stack.js']) require('./' + f);
const X = require(path.join(ROOT, 'kits', 'xanadu', 'extra', '88p-xa-mod-record.js'));
const XC = require(path.join(ROOT, 'kits', 'xanadu', 'extra', '88rc-xa-mod-city.js'));
const N = +process.argv[2] || 3000;
const js = cp.execFileSync('python3', ['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["xanadu"]).encode("utf-8"))',
  path.join(ROOT, 'kits', 'interiors')], { encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
(0, eval)(js + ';global.KratorInteriors=KratorInteriors;');
const IX = global.KratorInteriors;
const planOf = it => {
  const inst = IX.sets.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' }), warn = [], unr = [];
  for (const B of inst.buildings) { const R = B.report || {}; (R.warnings || []).forEach(w => warn.push(w.msg || w)); (R.unreached || []).forEach(u => unr.push(u.id || u)); }
  return { inst, warn, unr };
};
const fits = it => { const p = planOf(it); return !p.warn.length && !p.unr.length; };
X.setFit(fits);

/* ---------------------------------------------------------------- P1 */
const xkit = { key: w => 'xa_mod_' + w, base: 35201 };
let diff = 0, diffM = 0, fixedN = 0, houses = 0;
for (let i = 0; i < N; i++) {
  const lot = { id: 'l' + i, cls: ['poor', 'middle', 'rich'][i % 3] };
  const a = KMH.lotPick(lot, { world: 3, fixed: XC.DISTINCT, kit: xkit }), b = XC.lotPick(lot, { world: 3 });
  if (a.modular !== b.modular || a.key !== b.key || a.v !== b.v || a.seed !== b.seed) diff++;
  const am = KMH.lotPick(lot, { world: 3, fixed: XC.DISTINCT, kit: xkit, menu: 24 }), bm = XC.lotPick(lot, { world: 3, menu: 24 });
  if (am.modular !== bm.modular || am.key !== bm.key || am.v !== bm.v || am.seed !== bm.seed) diffM++;
  houses++; if (!a.modular) fixedN++;
}
T.ok('P1 lotPick picks as Xanadu\'s own town glue does (' + N + ' lots, no menu)', diff === 0, diff);
T.ok('P1 lotPick picks as Xanadu\'s own town glue does (' + N + ' lots, a 24-entry menu)', diffM === 0, diffM);
T.ok('P1 the fixed share is 25% (within 3%)', Math.abs(fixedN / houses - .25) < .03, (fixedN / houses).toFixed(3));
T.ok('P1 a lot that takes no house gets null', KMH.lotPick({ id: 'x', cls: 'market' }, { kit: xkit }) === null);
T.ok('P1 lotSeed is Xanadu\'s', KMH.lotSeed(7, 'abc') === XC.lotSeed(7, 'abc') && KMH.idHash('abc') === KMH.idHash('abc'));
const pol = KMH.mixPolicy({ foundingKit: 'xanadu', buildingMix: { xanadu: 3, qiblai: 1 } });
let qb = 0;
for (let i = 0; i < 2000; i++) { const p = KMH.lotPick({ id: 'm' + i, cls: 'middle' }, { policy: pol, kits: { xanadu: xkit, qiblai: { key: w => 'qb_mod_' + w, base: 33201 } }, fixedShare: 0 }); if (p.kit === 'qiblai') { qb++; if (p.key !== 'qb_mod_middle') qb = -1e9; } }
T.ok('P1 buildingMix picks the lot\'s kit (3:1 within 4%) and its naming', Math.abs(qb / 2000 - .25) < .04, qb);
const mm = KMH.lotPick({ id: 'z', cls: 'poor' }, { kit: xkit, fixedShare: 0, menu: 24, mix: { frame: { terrace: 2 } } });
T.ok('P1 a menu entry drops a district\'s mix and says so (approx): Godot draws the plain house', mm.opts.approx === true && mm.opts.mix == null);
let tall = 0;
for (let i = 0; i < 2000; i++) if (KMH.mixFrame(i, [['box', 1], ['tall', 1]], { frame: { tall: 3 } }) === 'tall') tall++;
T.ok('P1 mixFrame weighs the frame menu by a district\'s factors (3:1 within 4%)', Math.abs(tall / 2000 - .75) < .04 && KMH.mixFrame(1, [['box', 1]], null) === null, tall);

/* the toy kit (as test-modhouse.js's), with an interior from the P5 helper */
const { irng, pickW } = KMH;
const TOY_PARTS = { win: { slot: 'window', tris: 10, roles: ['glass', 'trim'] }, shut: { slot: 'window', tris: 12, roles: ['timber'] }, door: { slot: 'door', tris: 30, roles: ['timber', 'metal'] },
  bal: { slot: 'window', tris: 40, proj: 1.1, bay: true, roles: ['timber'] }, roof: { slot: 'roof', tris: 20, roles: ['roof'] } };
const TOY_PROG = { poor: { one: [[['cottage'], 1]], ground: [[['living', 'store'], 1], [['living'], 1]], upper: [[['bedroom'], 1]] },
  rich: { one: [[['cottage'], 1]], ground: [[['living', 'kitchen'], 1]], upper: [[['bedroom', 'bedroom'], 1], [['bedroom', 'study'], 1]] } };
const toySt = H => { const S = []; for (let i = 0; i < H.frame.storeys; i++) S.push({ y: .3 + i * 3.2, h: 3.2 }); return S; };
function toyIx(H, E) {
  const F = H.frame, W = F.bays * 3, D = 8, B = KMH.ix.body({ w: W, d: D, storeys: toySt(H) });
  const op = KMH.ix.doors(H, B, { openOf: p => p === 'door' ? { to: 'street', w: .95 } : p === 'bal' ? { to: 'balcony' } : null,
    at: s => { const q = s.split('.'); if (q[0] !== 'F') return null; return { at: [-W / 2 + 3 * (+q[2] + .5), D / 2], level: +q[1] }; } });
  B.doors = op.doors; B.program = KMH.ix.program(H, TOY_PROG, { areas: toySt(H).map(() => (W - .8) * (D - .8)) });
  return KMH.ix.item(H, { key: 'toy@' + H.seed + '.' + H.wealth, set: 'toy', culture: 'generic', bodies: [B], balconies: op.balconies });
}
const toySpec = {
  name: 'TOY', idPrefix: 'toy-', parts: TOY_PARTS,
  wealth: { poor: { frame: [['box', 1]] }, rich: { frame: [['box', 1], ['tall', 1]] } },
  cap: { poor: 900, rich: 1500 }, frameTris: { poor: 100, rich: 150 },
  frameOf: (seed, wealth, kind) => { const bays = irng(seed, 'bays', 2, 4), storeys = kind === 'tall' ? 3 : irng(seed, 'storeys', 1, 2); return { lot: { w: bays * 3 + 2, d: 10 }, frame: { kind, bays, storeys, roof: 'flat' } }; },
  styleOf: seed => ({ palette: pickW(seed, 'wash', [['white', 2], ['ochre', 1]]) }),
  fill: (seed, wealth, F) => { const s = { 'roof.0': 'roof' }; for (let st = 0; st < F.storeys; st++) for (let b = 0; b < F.bays; b++)
    s['F.' + st + '.' + b] = st === 0 && b === 0 ? 'door' : pickW(KRAND.child(seed, 'F.' + st + '.' + b), 'part', st > 0 && wealth === 'rich' ? [['win', 2], ['bal', 1]] : [['win', 3], ['shut', 1]]); return s; },
  needOf: H => ({ w: H.frame.bays * 3, d: 8 }),
  interior: toyIx,
  rules: { 'one door': H => Object.values(H.slots).filter(p => p === 'door').length === 1 ? [] : ['doors'] }
};
const E = KMH.create(toySpec);

const fixedDefs = { poor: [{ key: 'twin', kind: 'box', storeys: 1, roof: 'flat', w: 8, d: 10 }, { key: 'dome', kind: 'dome', storeys: 1, w: 9, d: 9 }],
  rich: [{ key: 'tallish', kind: 'tall', storeys: 7, roof: 'flat', w: 30, d: 30 }] };
const DW = KMH.distinctWeights(E, fixedDefs, { n: 300 });
T.ok('P1 distinctWeights: a fixed def the modular houses imitate weighs low, one with no twin high, one of a modular kind plain',
  DW.poor[0][1] === .5 && DW.poor[1][1] === 3 && DW.rich[0][1] === 1, JSON.stringify(DW));

/* ---------------------------------------------------------------- P5 */
let ixBad = [], ixN = 0, nb = 0;
for (let i = 0; i < 300; i++) for (const w of ['poor', 'rich']) {
  const H = E.house({ wealth: w, seed: i }), it = H.interior; ixN++; nb += it.balconies.length;
  const chk = KMH.ix.check(it); if (chk.length) { ixBad.push(w + i + ': ' + chk[0]); continue; }
  const p = planOf(it); if (p.warn.length || p.unr.length) ixBad.push(w + i + ': ' + (p.warn[0] || 'unreached ' + p.unr[0]));
}
T.ok('P5 a toy kit\'s interior from KMODHOUSE.ix checks and plans clean: no warning, every room reached (' + ixN + ' houses, ' + nb + ' balconies)', ixBad.length === 0, ixBad.slice(0, 3).join(' || '));
const it0 = E.house({ wealth: 'rich', seed: 5 }).interior, off = KMH.clone(it0);
off.bodies[0].doors[0].at[1] += 2;
T.neg('P5 ix.check catches a door 2 m off its outline', it => KMH.ix.check(it).length === 0, off, it0);
const crowd = KMH.clone(it0); crowd.bodies[0].program[0] = ['living', 'kitchen'].concat(Array(20).fill('store'));
T.neg('P5 ix.check catches a storey programme its floor cannot hold', it => KMH.ix.check(it).length === 0, crowd, it0);
const shopH = E.house({ wealth: 'rich', seed: 9 }), shopP = KMH.ix.program(shopH, TOY_PROG, { work: 'shop' });
T.ok('P5 ix.program puts a work room at the head of the ground and keeps a home', shopP[0][0] === 'shop' && [].concat(...shopP).some(k => k === 'cottage' || k === 'bedroom' || k === 'living'), JSON.stringify(shopP));
const sp = KMH.ix.roofAccess(E, it0, ['a', 'b'], (it, s) => Object.assign(it, { roofStair: true, spot: s }));
T.ok('P5 ix.roofAccess keeps the first spot the fit hook accepts (no hook: the first)', sp.spot === 'a');

/* ---------------------------------------------------------------- P2 */
const ids = new Set(), xs = [];
let dupe = 0, under = 0, beds = 0, unstable = 0;
for (let i = 0; i < 200; i++) {
  const H = X.house({ wealth: ['poor', 'middle', 'rich'][i % 3], seed: 1000003 * i + 17, id: KMH.houseId('erehwon', 'l' + i) });
  const x = KMH.exportHouse(H, { E: X, IX, meta: { district: i % 2 ? 'east' : 'west', trade: i % 5 ? null : 'weaver' } });
  const y = KMH.exportHouse(X.house({ wealth: H.wealth, seed: H.seed, id: H.id }), { E: X, IX });
  if (JSON.stringify(x.interior) !== JSON.stringify(y.interior)) unstable++;
  for (const r of x.interior.rooms) { if (ids.has(r.id)) dupe++; ids.add(r.id); if (r.id.indexOf(H.id + '/') !== 0) under++; }
  for (const b of ['beds', 'work', 'stores', 'seats']) for (const f of x.interior[b]) { if (ids.has(f.id)) dupe++; ids.add(f.id); }
  for (const r of x.interior.rooms) if (r.kind === 'bedroom' && x.interior.beds.some(f => f.id === r.id + '/bed.0')) beds++;
  xs.push(x);
}
T.ok('P2 every room and fixture id is unique across a town (200 Xanadu houses, ' + ids.size + ' ids)', dupe === 0, dupe);
T.ok('P2 every room id hangs off its house id (<town>/<lot>/<body>.<room>)', under === 0, under);
T.ok('P2 a rebuild of the same record exports the same interior', unstable === 0, unstable);
T.ok('P2 every bedroom has its bed by the programme (<room>/bed.0), furnished or not', beds > 0 && xs.every(x => x.interior.rooms.filter(r => r.kind === 'bedroom').every(r => x.interior.beds.some(f => f.id === r.id + '/bed.0'))), beds);
/* a furnished plan fills the ids: its order moves none */
const Hf = X.house({ wealth: 'middle', seed: 17, id: 'erehwon/f1' }), inst = IX.sets.instantiate(Hf.interior, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' });
const bedR = inst.rooms.find(R => R.kind === 'bedroom');
const PL = [{ id: 'p1', key: 'bed_b', need: 'bed', type: 'bed', x: 1, z: 1 }, { id: 'p2', key: 'chest_a', need: 'chest', type: 'storage', role: 'chest', x: 2, z: 1 },
  { id: 'p3', key: 'bed_a', need: null, type: 'bed', x: 0, z: 2 }, { id: 'p4', key: 'jar', need: null, type: 'vessel', role: 'pots', x: 3, z: 2 }];
const holds = p => p.key === 'chest_a' ? { cap_kg: 100, cap_m3: .2 } : null;
const f1 = KMH.exportHouse(Hf, { E: X, IX, plans: { [bedR.id]: { placements: PL } }, holds });
const f2 = KMH.exportHouse(Hf, { E: X, IX, plans: { [bedR.id]: { placements: PL.slice().reverse() } }, holds });
T.ok('P2 a furnished plan\'s placement order moves no fixture id', JSON.stringify(f1.interior) === JSON.stringify(f2.interior) && f1.interior.beds.some(f => f.key === 'bed_b' && /\/bed\.0$/.test(f.id)) && f1.interior.beds.some(f => f.key === 'bed_a' && /\/bed\.1$/.test(f.id)));
const chest = f1.interior.stores.find(f => f.key === 'chest_a');
T.ok('P2 a store holds min(cap_kg, cap_m3 x density) a container (CARGO.md)', KMH.storeHolds(chest, 300) === 60 && KMH.storeHolds(chest, 1000) === 100);
T.neg('P2 a store container with no holds is an error, never a guess', h => KMH.exportHouse(Hf, { E: X, IX, plans: { [bedR.id]: { placements: PL } }, holds: h }).errors.length === 0,
  p => p.key === 'chest_a' ? { cap_kg: 100, cap_m3: .2 } : null, p => ({ cap_kg: 50, cap_m3: .1 }));
const e1 = KMH.editLog(X, Hf, { slot: 'F.1.0', part: 'win' }), e2 = KMH.editLog(X, e1, { style: 'wash', value: 'white' });
const re = KMH.replay(X, { wealth: 'middle', seed: 17, id: 'erehwon/f1' }, e2.edits);
T.ok('P2 editLog keeps the deltas, and replay redoes the house from its seed and edits', e2.edits.length === 2 && JSON.stringify(re) === JSON.stringify(e2));
const I = KMH.index(xs), qs = KMH.query(I, { town: 'erehwon', district: 'east', wealth: 'rich', has: 'bedroom' });
T.ok('P2 a quest\'s query finds houses by town, district, wealth and room, and queryOne picks one by seed', qs.length > 0 && qs.every(id => I.houses[id].meta.district === 'east' && I.houses[id].wealth === 'rich') &&
  KMH.queryOne(I, { town: 'erehwon', district: 'east', wealth: 'rich', has: 'bedroom' }, 4) === KMH.queryOne(I, { town: 'erehwon', district: 'east', wealth: 'rich', has: 'bedroom' }, 4) && KMH.query(I, { town: 'nowhere' }).length === 0, qs.length);

/* ---------------------------------------------------------------- P6 */
const canon = v => JSON.stringify(v, (k, x) => x && typeof x === 'object' && !Array.isArray(x) ? Object.keys(x).sort().reduce((o, q) => (o[q] = x[q], o), {}) : x);
const S = KMH.states(X, {
  storeyOf: s => { const m = /^[A-Z]\.(\d+)\.\d+$/.exec(s); return m ? +m[1] : null; },
  roofy: s => /^(top|F\.roof|roof)/.test(s),
  worn: { style: {}, shut: (p, s, H) => H.wealth !== 'rich' && (p === 'win' || p === 'tib') ? 'tibShut' : null, drop: ['F.awn.'] },
  reclaim: { panel: ['scrap:panel_a', 'scrap:panel_b'] }
});
let sBad = [], sPlan = [], sRound = 0, sN = 0, holes = 0;
for (let i = 0; i < 300; i++) {
  const H = X.house({ wealth: ['poor', 'middle', 'rich'][i % 3], seed: 7919 * i + 3, id: 'r' + i });
  for (const st of [{ name: 'ruined', level: .5 }, { name: 'ruined', level: 1 }, 'worn', { name: 'reclaimed', level: .4 }, { name: 'building', level: .6 }]) {
    const R = S.apply(H, st); sN++;
    const v = S.validate(R); if (v.length) sBad.push(i + ' ' + (st.name || st) + ': ' + v[0]);
    if (canon(S.base(R)) === canon(H)) sRound++;
    if (R.ruin) { holes += R.ruin.holes.length; if (R.interior && i % 5 === 0) { const p = planOf(R.interior); if (p.unr.length) sPlan.push(i + ': unreached ' + p.unr[0]); } }
  }
}
T.ok('P6 every state of 300 Xanadu houses passes its own rules (' + sN + ' states)', sBad.length === 0, sBad.slice(0, 3).join(' || '));
T.ok('P6 a state is a layer: undoing it gives the record back', sRound === sN, sRound + ' of ' + sN);
T.ok('P6 a ruin\'s interior still plans, every room reached (the rooms open to the sky)', sPlan.length === 0 && holes > 0, sPlan.slice(0, 3).join(' || '));
const H6 = X.house({ wealth: 'rich', seed: 77, id: 'r77' }), R6 = S.apply(H6, { name: 'ruined', level: .5 }), slot6 = Object.keys(R6.slots).find(s => /^F\.0\./.test(s));
const R6e = S.edit(R6, { slot: slot6, part: 'blank' });
T.ok('P6 an edit under a state stays a delta and keeps the state', R6e.state.name === 'ruined' && R6e.slots[slot6] === 'blank' && R6e.ruin.storeys === R6.ruin.storeys);
const B6 = S.apply(H6, { name: 'building', level: 1 });
T.ok('P6 a building at progress 1 shows every slot in footing, frame, infill, roof order', B6.build.done && B6.build.shown.length === Object.keys(H6.slots).length);
const W6 = S.apply(X.house({ wealth: 'poor', seed: 11, id: 'w' }), 'worn');
T.ok('P6 worn shuts the windows it names', !Object.values(W6.slots).some(p => p === 'win' || p === 'tib'));
T.ok('P6 a town\'s history gives a lot its state at a time', KMH.stateAt([{ lot: 'a', t: 1, state: 'worn' }, { lot: 'a', t: 5, state: 'ruined' }, { lot: 'b', t: 2, state: 'building' }], 'a', 3) === 'worn' &&
  KMH.stateAt([], 'a', 3) === null);
const badRuin = KMH.clone(R6); badRuin.interior.bodies[0].levels = H6.interior.bodies[0].levels.slice(); badRuin.interior.bodies[0].roof = 'flat';
T.neg('P6 a ruin whose interior keeps its fallen storeys under a roof is caught', R => S.validate(R).filter(x => /^ruin/.test(x)).length === 0, badRuin, R6);
const badB = KMH.clone(B6); badB.build.order = badB.build.order.slice().reverse();
T.neg('P6 a building shown out of its phase order is caught', R => S.validate(R).filter(x => /^building/.test(x)).length === 0, badB, B6);

/* ---------------------------------------------------------------- P4 */
const toyL = { slotFrame: (s, H) => { const q = s.split('.'), W = H.frame.bays * 3;
  if (q[0] === 'roof') return { o: [0, .3 + H.frame.storeys * 3.2, 0], w: W, h: .3, d: 8 };
  return { o: [-W / 2 + 3 * (+q[2] + .5), .3 + 3.2 * +q[1], 4], ry: 0, w: 1.4, h: 2.2, d: .3, storey: +q[1], face: q[0] }; },
  boxes: H => [{ id: 'block', frame: { o: [0, 0, 0], w: H.frame.bays * 3, h: H.frame.storeys * 3.2, d: 8 } }] };
const items = [], Hs = [];
let lBad = [], nEnt = 0;
for (let i = 0; i < 60; i++) { const H = E.house({ wealth: i % 2 ? 'rich' : 'poor', seed: i }); Hs.push(H); const L = KMH.layout(E, H, toyL); nEnt += L.entries.length;
  const c = KMH.layoutCheck(H, L); if (c.length) lBad.push(i + ': ' + c[0]); items.push({ lay: L, at: [i * 20, 0, 0], ry: (i % 4) * Math.PI / 2 }); }
const G = KMH.instances(items, { E });
T.ok('P4 every slot of 60 toy houses has a frame in its lot', lBad.length === 0, lBad.slice(0, 3).join(' || '));
T.ok('P4 instances: one group a part x material, every placed part in one group', G.reduce((a, g) => a + g.n, 0) === nEnt && new Set(G.map(g => g.part + '|' + g.material)).size === G.length && G.length < nEnt / 5, G.length + ' groups for ' + nEnt);
const XH = []; for (let i = 0; i < N; i++) XH.push(X.house({ wealth: ['poor', 'middle', 'rich'][i % 3], seed: i, id: 'x' + i }));
const IMP = KMH.impostors(XH);
T.ok('P4 impostors: ' + N + ' Xanadu houses as a few dozen far cards', Object.keys(IMP.classes).length < 120 && Object.keys(IMP.of).length === N, Object.keys(IMP.classes).length);
const L0 = KMH.layout(E, Hs[0], toyL), Lout = KMH.clone(L0); Lout.entries[0].frame.o[0] += 40;
T.neg('P4 layoutCheck catches a part outside its lot', L => KMH.layoutCheck(Hs[0], L).length === 0, Lout, L0);

/* ---------------------------------------------------------------- P9 */
const mats = JSON.parse(fs.readFileSync(path.join(ROOT, 'kits', 'xanadu', 'materials.json'), 'utf8'));
const has = lib => fs.existsSync(path.join(ROOT, 'core', 'materials', 'library', lib));
const pals = { white: { glass: 'white', trim: 'wood', timber: 'timber', metal: 'verdigris', roof: 'xTiles' } };
const gaps = KMH.materialGaps(E, { families: mats.families, palettes: pals, has });
T.ok('P9 every role of the toy kit\'s parts maps to a library set through Xanadu\'s materials.json', gaps.length === 0, JSON.stringify(gaps.slice(0, 3)));
T.neg('P9 a palette with no family for a role a part uses is a gap', p => KMH.materialGaps(E, { families: mats.families, palettes: p, has }).length === 0,
  { white: { glass: 'white', trim: 'wood', timber: 'timber', roof: 'xTiles' } }, pals);
T.neg('P9 a family that names no library set is a gap', f => KMH.materialGaps(E, { families: f, palettes: pals, has }).length === 0,
  Object.assign({}, mats.families, { verdigris: { lib: 'metal.no_such_set' } }), mats.families);
const Eund = KMH.create(Object.assign({}, toySpec, { parts: Object.assign({}, TOY_PARTS, { bare: { slot: 'window', tris: 5 } }) }));
T.ok('P9 a part with no roles is listed (undeclared), and promptStub writes an entry to fill in', KMH.materialGaps(Eund, { families: mats.families, palettes: pals, has }).some(g => g.why === 'undeclared' && g.part === 'bare') &&
  /### `/.test(KMH.promptStub({ palette: 'white', role: 'cloth', why: 'no family' })));

/* ---------------------------------------------------------------- P10 */
const Fc = KMH.facade;
T.ok('P10 rhythm: ABA is mirror-symmetric with B in the middle, AABB pairs, feature has one B', Fc.rhythm(1, 5, 'ABA').join('') === 'AABAA' && Fc.rhythm(1, 4, 'ABA').join('') === 'ABBA' &&
  Fc.rhythm(1, 6, 'AABB').join('') === 'AABBAA' && Fc.rhythm(3, 7, 'feature').filter(x => x === 'B').length === 1);
const fam = { plain: { A: [['win', 1]], B: [['shut', 1]] }, grand: { A: [['win', 1]], B: [['bal', 1]] } };
let oneFam = 0;
for (let i = 0; i < 300; i++) { const f = Fc.fill(i, 'F', 1, 5, { families: fam, family: [['plain', 1], ['grand', 1]], rhythm: 'ABA' });
  const ps = new Set(Object.values(f)); if (!(ps.has('shut') && ps.has('bal'))) oneFam++; }
T.ok('P10 fill: one window family a storey', oneFam === 300, oneFam);
T.ok('P10 bands: a plinth, a string course between storeys, a cornice on top', JSON.stringify(Fc.bands([{ y: 0, h: 3 }, { y: 3, h: 3 }]).map(b => b.kind)) === '["plinth","string","cornice"]');
const clr = { id: 'c', slots: { 'F.1.0': 'bal', 'F.1.2': 'bal', 'F.0.0': 'door' } };
T.neg('P10 clearance catches two projecting bays side by side', H => Fc.clearance(H, TOY_PARTS).length === 0, { slots: { 'F.1.0': 'bal', 'F.1.1': 'bal' } }, clr);
T.neg('P10 clearance catches a projection over the street from the ground storey', H => Fc.clearance(H, TOY_PARTS).length === 0, { slots: { 'F.0.1': 'bal' } }, clr);

/* ---------------------------------------------------------------- P11 */
let hs = 0; while (E.house({ wealth: 'rich', seed: hs }).frame.bays < 4 || E.house({ wealth: 'rich', seed: hs }).frame.kind !== 'box') hs++;
const host = E.house({ wealth: 'rich', seed: hs, id: 'host' }), hIt = host.interior;
const D11 = KMH.stack.decks(hIt, { stair: { at: [0, 4] } });
const kid = KMH.stack.place(E, host, D11[0], { wealth: 'poor', seed: 3, margin: 0, tries: 40 });
const stackOf = (k, d, it) => ({ host, hostItem: it || hIt, decks: d, kids: [k] });
T.ok('P11 a child house stands on its host\'s roof deck, its id under the host\'s, reached by the outside stair', kid && kid.H.host.deck === D11[0].id && kid.H.id === 'host/house.roof' &&
  KMH.stack.check(stackOf(kid, D11), { access: { stair: { at: [0, 4] } } }).length === 0, kid && JSON.stringify(KMH.stack.check(stackOf(kid, D11), { access: { stair: { at: [0, 4] } } })));
T.neg('P11 a child with no way up to its deck is unreached', a => KMH.stack.check(stackOf(kid, D11), { access: a }).length === 0, {}, { stair: { at: [0, 4] } });
const weak = D11.map(d => Object.assign({}, d, { load: 50 }));
T.neg('P11 a child heavier than its deck bears is caught', d => KMH.stack.check(stackOf(kid, d), { access: { stair: { at: [0, 4] } } }).length === 0, weak, D11);
T.ok('P11 a ruin (roof open) offers no deck; a deck too small takes no house', KMH.stack.decks(S.apply(X.house({ wealth: 'rich', seed: 5, id: 'q' }), { name: 'ruined', level: .5 }).interior).length === 0 &&
  KMH.stack.place(E, host, { id: 'tiny', box: [0, 0, 2, 2], y: 3, load: 2500, access: [] }, { wealth: 'poor', seed: 1 }) === null);
/* ---------------------------------------------------------------- P3 (the packer side): any kit's seed menu with its rooms */
const os = require('os'), tmp = path.join(os.tmpdir(), 'modhouse-p3-' + process.pid + '.json');
cp.execFileSync('python3', [path.join(ROOT, 'tools', 'kit_rooms.py'), 'qiblai', '--out', tmp, '--mod-record', path.join(ROOT, 'kits', 'qiblai', 'mod-record.json')], { stdio: ['ignore', 'ignore', 'inherit'] });
const RJ = JSON.parse(fs.readFileSync(tmp, 'utf8')); fs.unlinkSync(tmp);
const QMOD = require(path.join(ROOT, 'kits', 'qiblai', 'src', '89q6a-qb-mod-record.js'));
/* the menu's fit: Qiblai's drawer plans its roof stair with the planner, and so does kit_rooms.py (kits/qiblai/mod-record.json) */
if (JSON.parse(fs.readFileSync(path.join(ROOT, 'kits', 'qiblai', 'mod-record.json'), 'utf8')).fit) QMOD.setFit(fits);
let p3 = [], p3n = 0;
for (let i = 0; i < 300; i++) { const p = KMH.lotPick({ id: 'q' + i, cls: ['poor', 'middle', 'rich'][i % 3] }, { world: 2, kit: { key: w => 'qb_mod_' + w, base: 33201 }, menu: 24, fixedShare: 0 });
  const R = RJ.items[p.key + '#' + p.v]; p3n++;
  const H = QMOD.house({ wealth: p.lot.cls, seed: p.seed, id: p.key + '#' + p.v });
  if (!R) p3.push(p.key + '#' + p.v + ': not in the rooms json'); else if (R.rooms.length !== IX.sets.instantiate(H.interior, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' }).rooms.length) p3.push(p.key + '#' + p.v + ': rooms differ'); }
T.ok('P3 every Qiblai lot picked from a 24-entry menu names an entry kit_rooms.py --mod-record wrote, with the rooms of the house the page draws (' + p3n + ' lots)', p3.length === 0, p3.slice(0, 3).join(' || '));
T.done();
