#!/usr/bin/env node
/* kits/yuni/tests/test-modular-drawlist.js: Yuni's modular houses as draw lists (core/modhouse/70-modhouse-drawlist.js; P7),
   through tools/modhouse/adapters/yuni.js. For N seeds a wealth: the kit's drawer records with nothing it cannot keep, the
   adapter finds every hollow wall box 59o draws (so the shell runs are the kit's walls), the interior is planned, and every
   pair of edits (slots, storey window groups, a style) that the rules allow draws, through apply() (kmod_draw.gd's twin),
   exactly what the kit draws for the edited record: the primitives, the walls' cuts and the rooms. Pairs the rules refuse are
   refused. Each check has a negative.
     node kits/yuni/tests/test-modular-drawlist.js [N] */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const A = require(path.join(__dirname, '..', '..', '..', 'tools', 'modhouse', 'adapters', 'yuni.js'));
A.useInteriors();
const DL = A.DL, E = A.E, N = +process.argv[2] || 6;

const runKey = R => JSON.stringify(R.map(q => [q.c, q.m, q.a, q.b, q.y, q.h, q.ops.map(o => [o.slot, o.u, o.w, o.y0, o.y1])]));
function drawnAs(P, edits, H2) {
  const G = DL.apply(P, edits), D = DL.drawHouse(E, H2, A), d = DL.diff(G.prims, D.prims);
  return { stale: G.stale.length, prims: !d.del.length && !d.add.length, runs: runKey(G.runs) === runKey(D.runs),
    rooms: JSON.stringify(G.ix && G.ix.rooms) === JSON.stringify(D.ix && D.ix.rooms), d };
}
const edit = (H, P, id, part) => { let N2 = H; for (const s of (P.groups[id] || [id])) N2 = E.edit(N2, { slot: s, part }); return N2; };
const ed = (P, id, part) => P.groups[id] ? { group: id, part } : { slot: id, part };

let packs = 0, unsup = 0, nAlts = 0, cases = 0, good = 0, refused = 0, refusedOk = 0, ixPair = 0, bytes = 0, bad = '';
const noRooms = [];
for (const wealth of A.wealths) for (let s = 0; s < N; s++) {
  const H = E.house({ wealth, seed: 7000 + s }), P = DL.pack(E, H, A); packs++; bytes += JSON.stringify(P).length;
  if (Object.keys(P.unsupported).length) unsup++;
  if (!P.ix || !P.ix.rooms.length) noRooms.push(H.id);
  const ids = Object.keys(P.alts); ids.forEach(id => { nAlts += Object.keys(P.alts[id]).length; });
  /* every alternative alone, and a sample of pairs (with a style on every third) */
  for (let i = 0; i < ids.length; i++) for (const pa of Object.keys(P.alts[ids[i]])) {
    cases++; const r = drawnAs(P, [ed(P, ids[i], pa)], edit(H, P, ids[i], pa));
    if (!r.stale && r.prims && r.runs && r.rooms) good++; else if (!bad) bad = H.id + ' ' + ids[i] + '=' + pa + ' ' + JSON.stringify(r).slice(0, 300);
    for (let j = i + 1; j < ids.length; j += 2) { const b = ids[j], sa = P.groups[ids[i]] || [ids[i]], sb = P.groups[b] || [b];
      if (sa.some(x => sb.indexOf(x) >= 0)) continue;
      const pbs = Object.keys(P.alts[b]), pb = pbs[(i + j) % pbs.length];
      let H2 = edit(edit(H, P, ids[i], pa), P, b, pb); const list = [ed(P, ids[i], pa), ed(P, b, pb)];
      const ax = Object.keys(P.styleAlts).filter(k => Object.values(P.styleAlts[k]).some(x => !x.whole));
      if ((i + j) % 3 === 0 && ax.length) { const k = ax[(i + j) % ax.length], v = Object.keys(P.styleAlts[k]).find(x => !P.styleAlts[k][x].whole);
        list.push({ style: k, value: v }); H2 = E.edit(H2, { style: k, value: v }); }
      const nix = list.filter(e => (e.style != null ? P.styleAlts[e.style][e.value] : P.alts[e.group || e.slot][e.part]).ix).length;
      if (E.validate(H2).length) { refused++; if (DL.apply(P, list).stale.length) refusedOk++; continue; }
      if (nix > 1) { ixPair++; continue; }   /* refused by design: apply() plans one interior-moving edit, checked below */
      cases++; const r2 = drawnAs(P, list, H2);
      if (!r2.stale && r2.prims && r2.runs && r2.rooms) good++; else if (!bad) bad = H.id + ' ' + JSON.stringify(list) + ' ' + JSON.stringify(r2).slice(0, 300); } }
}
T.ok('the drawer records with no shape the frame cannot keep (' + packs + ' houses)', unsup === 0, unsup + ' houses');
T.ok('every house has a planned interior with rooms', noRooms.length === 0, noRooms.slice(0, 3).join(' '));
T.ok('every edit and sampled pair the rules allow draws as the kit draws it (' + good + '/' + cases + ', ' + nAlts + ' alternatives)', cases > 300 && good === cases, bad);
T.ok('every pair the rules refuse is refused (' + refusedOk + '/' + refused + ')', refusedOk === refused);
T.ok('a house pack stays small (mean ' + Math.round(bytes / packs / 1024) + ' KB)', bytes / packs < 160 * 1024);
/* the negatives */
{ const H = E.house({ wealth: 'middle', seed: 7001 }), P = DL.pack(E, H, A);
  const id = Object.keys(P.alts).find(k => !P.groups[k] && Object.keys(P.alts[k]).length), pa = Object.keys(P.alts[id])[0];
  T.neg('a pack whose alternative lost its added parts no longer draws as the kit does', p => drawnAs(p, [ed(p, id, pa)], edit(H, p, id, pa)).prims,
    (() => { const q = JSON.parse(JSON.stringify(P)); q.alts[id][pa].add = []; q.alts[id][pa].del = []; return q; })(), P);
  const sh = A.shell(H);
  T.neg('the shell strip fails loudly when a wall box is missing', prims => { try { sh.strip(prims); return true; } catch (e) { return false; } },
    DL.drawHouse(E, H, { draw: A.draw }).prims.filter((p, i) => i !== 1), DL.drawHouse(E, H, { draw: A.draw }).prims);
  const ixId = Object.keys(P.alts).find(k => Object.values(P.alts[k]).some(a => a.ix));
  T.ok('an edit that re-plans the interior carries its rooms (' + (ixId || 'none on this seed') + ')', !ixId || Object.values(P.alts[ixId]).filter(a => a.ix).every(a => a.ix.rooms.length > 0));
  T.ok('a second interior-moving edit is refused', ixPair === 0 || (() => { for (const w of A.wealths) for (let s = 0; s < N; s++) {
    const H3 = E.house({ wealth: w, seed: 7000 + s }), P3 = DL.pack(E, H3, A), xs = [];
    for (const k in P3.alts) for (const p in P3.alts[k]) if (P3.alts[k][p].ix) xs.push(ed(P3, k, p));
    const two = xs.find((e, i) => xs.slice(i + 1).some(f => (f.slot || f.group) !== (e.slot || e.group)));
    if (two) { const f = xs.find(q => (q.slot || q.group) !== (two.slot || two.group)); return DL.apply(P3, [two, f]).stale.length === 1; } } return true; })()); }
T.done();
