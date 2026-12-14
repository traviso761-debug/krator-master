#!/usr/bin/env node
/* core/modhouse/test-drawlist.js: the draw list (70-modhouse-drawlist.js; PROPOSALS.md P7) on a toy kit: the recording frame,
   the diff and the re-dressing map, the shell runs and their cut, the bill of goods, a pack's alternatives and clashes, and
   apply() (the twin of godot/krator/modhouse/kmod_draw.gd's edit pass) drawing exactly what the kit draws for every edited
   record. Each check has a negative. Yuni's own pack is checked by kits/yuni/tests/test-modular-drawlist.js.
     node core/modhouse/test-drawlist.js */
'use strict';
const path = require('path');
const T = require('../../tools/ktest.js')(__filename);
require(path.join(__dirname, '..', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const KMH = global.KMODHOUSE = require('./10-core-modhouse.js');
const DL = require('./70-modhouse-drawlist.js');
const { irng, pickW } = KMH;

/* ---------------------------------------------------------------- a toy kit: a row of bays, windows or shutters, one door */
const PARTS = { win: { slot: 'window' }, shut: { slot: 'window' }, blank: { slot: 'window' }, door: { slot: 'door' }, wide: { slot: 'door' },
  flat: { slot: 'roof' }, horns: { slot: 'roof' } };
const E = KMH.create({
  name: 'TOYDL', idPrefix: 'toydl-', parts: PARTS,
  wealth: { poor: { frame: [['box', 1]] } }, cap: { poor: 1e9 }, frameTris: { poor: 1 },
  frameOf: seed => ({ lot: { w: 12, d: 10 }, frame: { kind: 'box', bays: irng(seed, 'bays', 2, 4), storeys: irng(seed, 'st', 1, 2), bayW: 2.5 } }),
  styleOf: seed => ({ wash: pickW(seed, 'wash', [['white', 1], ['ochre', 1]]), crest: 'none' }),
  fill: (seed, w, F) => { const s = { 'F.roof': 'flat' }; for (let st = 0; st < F.storeys; st++) for (let b = 0; b < F.bays; b++)
    s['F.' + st + '.' + b] = st === 0 && b === 0 ? 'door' : pickW(KRAND.child(seed, 'F.' + st + '.' + b), 'p', [['win', 2], ['shut', 1]]); return s; },
  needOf: H => ({ w: H.frame.bays * 2.5, d: 6 }),
  rules: {
    'one door': H => Object.keys(H.slots).filter(k => PARTS[H.slots[k]].slot === 'door').length === 1 ? [] : ['doors'],
    'door below': H => Object.keys(H.slots).filter(k => PARTS[H.slots[k]].slot === 'door' && k.split('.')[1] !== '0'),
    'part in slot': H => Object.keys(H.slots).filter(k => (k === 'F.roof') !== (PARTS[H.slots[k]].slot === 'roof')),
    'no two blanks': H => Object.values(H.slots).filter(p => p === 'blank').length > 1 ? ['blanks'] : []
  }
});
const COL = { white: 0xf2eee2, ochre: 0xc89a62 };
const W = H => H.frame.bays * 2.5, ST = 3;
const opens = H => Object.keys(H.slots).filter(k => k !== 'F.roof' && H.slots[k] !== 'blank').map(k => {
  const st = +k.split('.')[1], b = +k.split('.')[2], d = PARTS[H.slots[k]].slot === 'door';
  return { slot: k, storey: st, u: -W(H) / 2 + 2.5 * (b + .5), w: H.slots[k] === 'wide' ? 1.6 : d ? 1 : .9, y0: d ? 0 : 1, y1: d ? 2.1 : 2 }; });
function toyDraw(F, H) {
  const c = COL[H.style.wash], w = W(H);
  F.box(0, 0, 0, w + .2, .3, 6.2, 0, 0x333333, 'adobe');                              /* plinth */
  for (let s = 0; s < H.frame.storeys; s++) {                                         /* the front wall, cut as a hollow shell */
    let u = -w / 2; const seg = (u0, u1, ya, yb) => { if (u1 - u0 < .06 || yb - ya < .06) return; F.box((u0 + u1) / 2, s * ST + ya, 3, u1 - u0, yb - ya, .3, 0, c, 'plaster'); };
    for (const o of opens(H).filter(o => o.storey === s)) { seg(u, o.u - o.w / 2, 0, ST); seg(o.u - o.w / 2, o.u + o.w / 2, 0, o.y0); seg(o.u - o.w / 2, o.u + o.w / 2, o.y1, ST); u = o.u + o.w / 2; }
    seg(u, w / 2, 0, ST);
  }
  for (const k of Object.keys(H.slots)) { const p = H.slots[k]; if (k === 'F.roof') continue;
    const o = opens(H).find(q => q.slot === k), st = +k.split('.')[1];
    if (p === 'win') { F.window(o.u, st * ST + 1.5, 3.1, 0, 1, .9, 1); F.box(o.u, st * ST + .95, 3.15, 1.1, .1, .2, 0, 0xeeeeee, 'plaster'); }
    if (p === 'shut') { F.window(o.u, st * ST + 1.5, 3.1, 0, 1, .9, 1); for (const sd of [-1, 1]) F.box(o.u + sd * .6, st * ST + 1, 3.12, .26, 1, .06, 0, 0x6a4e34, 'plank'); }
    if (p === 'door' || p === 'wide') F.door(o.u, 3, 0, 1, o.w, 2.1, 0x6a4e34, 0, { style: p === 'wide' ? 'double' : 'plank' }); }
  const top = H.frame.storeys * ST;
  F.box(0, top, 3, w, .9, .28, 0, c, 'plaster');                                          /* parapet, the wall's own colour */
  if (H.slots['F.roof'] === 'horns') for (const x of [-w / 2 + .2, w / 2 - .2]) F.cone(x, top + .9, 3, .2, .8, 0, c, 'plaster');
  if (H.style.crest === 'star') F.ball(0, top + 1.5, 3, .3, 0xd0a030, 'mosaic');
}
/* the adapter: the shell as runs, its boxes stripped */
const toyAdapter = {
  kit: 'toy', draw: toyDraw,
  shell: H => { const runs = []; for (let s = 0; s < H.frame.storeys; s++) runs.push({ face: 'F', storey: s, a: [-W(H) / 2, 3], b: [W(H) / 2, 3], y: s * ST, h: ST, t: .3,
      c: COL[H.style.wash], m: 'plaster', ops: opens(H).filter(o => o.storey === s).map(o => ({ slot: o.slot, u: Math.round((o.u + W(H) / 2) * 1000) / 1000, w: o.w, y0: o.y0, y1: o.y1 })) });
    return { runs, strip: prims => prims.filter(p => !(p.k === 'box' && p.m === 'plaster' && Math.abs(p.p[2] - 3) < 1e-6 && Math.abs(p.s[2] - .3) < 1e-6)) }; },
  styleAxes: () => ({ wash: ['white', 'ochre'], crest: ['none', 'star'] }),
  groups: (E2, H) => [{ id: 'windows.1', slots: Object.keys(H.slots).filter(k => k.startsWith('F.1.')), kind: 'window' }]
};

/* ---------------------------------------------------------------- the frame records */
{ const F = DL.frame({ hollow: true }); F.tag('t'); F.box(1, 0, 2, 3, 4, 5, 0, 0x112233, 'adobe'); F.fr8(0, 0, 0, 1, 1, 1); F.door(0, 3, 0, 1, 1, 2.1, null, 0); F.tube(); const R = F.done();
  T.ok('the recording frame keeps a box in the house frame with its look', R.prims[0].k === 'box' && R.prims[0].p.join() === '1,0,2' && R.prims[0].c === 0x112233 && R.prims[0].m === 'adobe' && R.prims[0].g === 't');
  T.ok('fr8 is a frustum with the 0.84 top', R.prims[1].k === 'frus' && R.prims[1].t[0] === .84);
  T.ok('a door is a primitive and a door record', R.prims[2].k === 'door' && R.doors.length === 1 && R.doors[0].w === 1);
  T.neg('a shape the frame cannot keep is counted, not dropped', r => Object.keys(r.unsupported).length === 0, R, { unsupported: {} });
  let threw = false; try { F.rnd(); } catch (e) { threw = true; }
  T.ok('a recorded drawer cannot draw from F.rnd (order-bound)', threw); }

/* ---------------------------------------------------------------- diff and re-dressing */
{ const a = [{ k: 'box', p: [0, 0, 0], s: [1, 1, 1], r: 0, c: 1, m: 'x' }, { k: 'box', p: [1, 0, 0], s: [1, 1, 1], r: 0, c: 1, m: 'x' }, { k: 'box', p: [1, 0, 0], s: [1, 1, 1], r: 0, c: 1, m: 'x' }];
  const b = [a[0], a[1], { k: 'cone', p: [0, 0, 0], s: [1, 1, 1], r: 0, c: 2, m: 'x' }];
  const d = DL.diff(a, b);
  T.ok('diff is a multiset difference (one of two equal boxes goes)', d.del.length === 1 && d.del[0] === 2 && d.add.length === 1 && d.add[0].k === 'cone');
  T.neg('diff of a list with itself is empty', x => { const q = DL.diff(a, x); return !q.del.length && !q.add.length; }, b, a.slice());
  const re = a.map(p => Object.assign({}, p, { c: 9, m: 'y' }));
  const m = DL.recolour(a, re);
  T.ok('a pure re-dressing is a map and no shape change', m && m.map['1|x'][0] === 9 && m.map['1|x'][1] === 'y' && !m.del.length && !m.add.length);
  const split = a.map((p, i) => Object.assign({}, p, { c: i ? 9 : 1 }));
  T.neg('a look that would go two ways is not a map', x => DL.recolour(a, x) !== null, split, re); }

/* ---------------------------------------------------------------- the bill */
{ const B = DL.bill([{ k: 'box', p: [0, 0, 0], s: [2, 1, 1], r: 0, c: 0, m: 'adobe' }, { k: 'box', p: [0, 0, 0], s: [1, 1, 1], r: 0, c: 0, m: 'timber' }, { k: 'box', p: [0, 0, 0], s: [1, 1, 1], r: 0, c: 0, m: 'dark' }]);
  T.ok('the bill weighs solid volume by its family (2 m3 brick, 1 m3 timber, nothing for a dark card)', B.kg.brick === 3200 && B.kg.timber === 550 && Object.keys(B.kg).length === 2);
  T.neg('a family with no good adds nothing', p => Object.keys(DL.bill([p]).kg).length === 0, { k: 'box', s: [1, 1, 1], m: 'adobe' }, { k: 'box', s: [1, 1, 1], m: 'dark' }); }

/* ---------------------------------------------------------------- walls and slabs */
{ const w = DL.wallBoxes([0, 0], [4, 0], 0, 3, .3, [{ u: 2, w: 1, y0: 0, y1: 2 }], 1, 'x', 'g');
  const area = w.reduce((s, p) => s + p.s[0] * p.s[1], 0);
  T.ok('a wall cut round a door keeps 4 x 3 less the 1 x 2 hole', Math.abs(area - 10) < 1e-6 && w.length === 3);
  const sl = DL.slabBoxes([[0, 0], [4, 0], [4, 4], [0, 4]], [[[1, 1], [2, 1], [2, 2], [1, 2]]], 3, .2, 1, 'timber');
  const sa = sl.reduce((s, p) => s + p.s[0] * p.s[2], 0);
  T.ok('a slab with a stair hole covers 16 - 1 m2', Math.abs(sa - 15) < 1e-6);
  T.neg('a slab without its hole is caught', x => Math.abs(DL.slabBoxes([[0, 0], [4, 0], [4, 4], [0, 4]], x, 3, .2, 1, 't').reduce((s, p) => s + p.s[0] * p.s[2], 0) - 15) < 1e-6,
    [], [[[1, 1], [2, 1], [2, 2], [1, 2]]]); }

/* ---------------------------------------------------------------- packs, and apply() against the kit's own drawing */
const same = (P, edits, N) => { const G = DL.apply(P, edits), D = DL.drawHouse(E, N, toyAdapter), d = DL.diff(G.prims, D.prims);
  const rk = R => JSON.stringify(R.map(q => [q.c, q.m, q.ops.map(o => [o.slot, o.u, o.w])]));
  return !G.stale.length && !d.del.length && !d.add.length && rk(G.runs) === rk(D.runs); };
let cases = 0, good = 0, refusedOk = 0, refused = 0, firstBad = '';
for (let seed = 1; seed <= 60; seed++) {
  const H = E.house({ wealth: 'poor', seed }), P = DL.pack(E, H, toyAdapter), ids = Object.keys(P.alts);
  for (const a of ids) for (const pa of Object.keys(P.alts[a])) for (const b of ids) { if (b <= a) continue; for (const pb of Object.keys(P.alts[b])) {
    const sa = P.groups[a] || [a], sb = P.groups[b] || [b]; if (sa.some(x => sb.indexOf(x) >= 0)) continue;
    let N = H; for (const x of sa) N = E.edit(N, { slot: x, part: pa }); for (const x of sb) N = E.edit(N, { slot: x, part: pb });
    const ed = [P.groups[a] ? { group: a, part: pa } : { slot: a, part: pa }, P.groups[b] ? { group: b, part: pb } : { slot: b, part: pb }];
    if (seed % 2) ed.push({ style: 'wash', value: H.style.wash === 'white' ? 'ochre' : 'white' }), N = E.edit(N, { style: 'wash', value: ed[2].value });
    if (E.validate(N).length) { refused++; if (DL.apply(P, ed).stale.length) refusedOk++; continue; }
    cases++; if (same(P, ed, N)) good++; else if (!firstBad) firstBad = seed + ' ' + JSON.stringify(ed); } } }
T.ok('every sound pair of edits (with a wash change on odd seeds) draws as the kit draws the edited record (' + good + '/' + cases + ')', cases > 200 && good === cases, firstBad);
T.ok('every unsound pair is refused by its clash (' + refusedOk + '/' + refused + ')', refused > 0 && refusedOk === refused);
{ const H = E.house({ wealth: 'poor', seed: 7 }), P = DL.pack(E, H, toyAdapter);
  const slot = Object.keys(P.alts).find(k => k.startsWith('F.') && P.alts[k].win);
  T.neg('apply refuses a part the pack recorded no alternative for', e => DL.apply(P, [e]).stale.length === 0, { slot: 'F.roof', part: 'win' }, { slot: 'F.roof', part: P.slots['F.roof'] === 'flat' ? 'horns' : 'flat' });
  T.ok('a style axis that only re-dresses is a map', P.styleAlts.wash && !Object.values(P.styleAlts.wash)[0].whole && Object.keys(Object.values(P.styleAlts.wash)[0].map).length > 0);
  T.ok('a style axis that adds a shape is a diff', P.styleAlts.crest && P.styleAlts.crest.star.add.length === 1);
  T.ok('a slot owns the primitives its alternatives replace', !slot || (P.own[slot] || []).length > 0);
  const Pd = JSON.parse(JSON.stringify(P)); Pd.alts['F.roof'] = {};
  T.neg('a pack without the roof\'s alternatives cannot change the roof', p => DL.apply(p, [{ slot: 'F.roof', part: P.slots['F.roof'] === 'flat' ? 'horns' : 'flat' }]).stale.length === 0, Pd, P);
  T.ok('a pack is plain JSON (it round-trips)', JSON.stringify(JSON.parse(JSON.stringify(P))) === JSON.stringify(P)); }
T.done();
