#!/usr/bin/env node
/* kits/iziz-vernacular/tests/test-iz-desert.js: the desert tier's record (extra/88s-iz-desert-record.js, IZDMOD;
   kits/iziz-vernacular/PLAN-DESERT.md step D1). Every wealth over many seeds keeps every rule; every frame, site and
   occupant the menus offer appears; determinism, JSON purity, the options (site, occupant, place, water, abandoned)
   honoured; an edit is a delta by slot id; the interior's bodies match the cells; and each rule catches its fault
   (negatives as pairs: the fault fails, the fix passes). */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const D = require(path.join(__dirname, '..', 'extra', '88s-iz-desert-record.js'));

const N = +process.argv[2] || 6000;
const seedOf = i => (1000003 * i + 29) >>> 0;
const broken = (H, rule) => D.validate(H).filter(v => v.indexOf(rule + ':') === 0);

/* ---- every wealth over N seeds */
for (const wealth of ['poor', 'middle', 'rich']) {
  const bad = [], kinds = {}, sites = {}, occs = {}, parts = {}, sigs = new Set();
  let tmax = 0;
  for (let i = 0; i < N; i++) {
    const H = D.house({ wealth, seed: seedOf(i) });
    const v = D.validate(H);
    if (v.length) bad.push(i + ': ' + v.slice(0, 2).join('; '));
    kinds[H.frame.kind] = (kinds[H.frame.kind] | 0) + 1;
    sites[H.frame.site] = (sites[H.frame.site] | 0) + 1;
    occs[H.frame.occupant] = (occs[H.frame.occupant] | 0) + 1;
    for (const k in H.slots) parts[H.slots[k]] = (parts[H.slots[k]] | 0) + 1;
    sigs.add(D.signature(H));
    tmax = Math.max(tmax, H.tris);
  }
  T.ok(wealth + ': every house keeps every rule (' + N + ' seeds)', bad.length === 0, bad.slice(0, 4).join(' | ') + ' (' + bad.length + ')');
  console.log('  ' + wealth + ': ' + sigs.size + ' distinct; frames ' + JSON.stringify(kinds) + '; tris max ' + tmax + ' (cap ' + D.CAP[wealth] + ')');
  const wantKinds = Object.keys(D.FRAMES).filter(k => D.FRAMES[k].wealth.indexOf(wealth) >= 0);
  T.ok(wealth + ': every frame of the tier appears (' + wantKinds.join(', ') + ')', wantKinds.every(k => kinds[k]), JSON.stringify(kinds));
  T.ok(wealth + ': every site appears', D.SITES.every(s => sites[s]), JSON.stringify(sites));
  const wantOcc = D.WEALTH[wealth].occupant.map(e => e[0]);
  T.ok(wealth + ': every occupant of the tier appears', wantOcc.every(o => occs[o]), JSON.stringify(occs));
  T.ok(wealth + ': at least 300 distinct houses in ' + N, sigs.size >= 300, sigs.size + ' distinct');
  const legal = Object.keys(D.PARTS).filter(p => D.PARTS[p].wealth.indexOf(wealth) >= 0);
  const unused = legal.filter(p => !parts[p]);
  console.log('  ' + wealth + ': parts legal but unused: ' + (unused.join(', ') || 'none'));
}

/* ---- every part is used somewhere */
{
  const used = new Set();
  for (const wealth of ['poor', 'middle', 'rich'])
    for (let i = 0; i < 3000; i++) { const H = D.house({ wealth, seed: seedOf(i) }); for (const k in H.slots) used.add(H.slots[k]); }
  for (let i = 0; i < 2000; i++) { const H = D.house({ wealth: 'middle', seed: seedOf(i), occupant: 'merchant', weighyard: true }); for (const k in H.slots) used.add(H.slots[k]); }
  const never = Object.keys(D.PARTS).filter(p => !used.has(p));
  T.ok('every part in the catalogue is drawn by some house', never.length === 0, 'never: ' + never.join(', '));
}

/* ---- determinism and JSON purity */
const H0 = D.house({ wealth: 'middle', seed: 918273, id: 'det' });
T.ok('the same seed gives the same record', JSON.stringify(H0) === JSON.stringify(D.house({ wealth: 'middle', seed: 918273, id: 'det' })));
T.ok('the record survives a JSON round trip', JSON.stringify(JSON.parse(JSON.stringify(H0))) === JSON.stringify(H0));

/* ---- the options */
{
  let ok1 = true, ok2 = true, ok3 = true, ok4 = true, ok5 = true, n = 0;
  for (let i = 0; i < 1500; i++) {
    const s = seedOf(i);
    const a = D.house({ wealth: 'poor', seed: s, site: 'salt', occupant: 'salt' });
    if (a.frame.site !== 'salt' || a.frame.occupant !== 'salt' || D.validate(a).length) ok1 = false;
    const m = D.house({ wealth: 'poor', seed: s, site: 'salt', place: 'mantis' });
    if (Object.values(m.slots).indexOf('wall_kershef') >= 0 || D.validate(m).length) ok2 = false;
    const w = D.house({ wealth: 'poor', seed: s, site: 'oasis', water: 'well' });
    if (D.validate(w).length) ok3 = false;
    const f = D.house({ wealth: 'poor', seed: s, abandoned: true });
    if (f.style.wear === 'failing') n++;
    if (D.validate(f).length) ok4 = false;
    const t = D.house({ wealth: 'rich', seed: s, site: 'oasis', occupant: 'merchant' });
    if (t.frame.kind === 'tower' && (t.slots['c0.top.0'] !== 'top_badgir4' || t.frame.cells[0].storeys < 3)) ok5 = false;
  }
  T.ok('site and occupant given are kept, and the house is sound', ok1);
  T.ok('a Mantis lot never takes kershef, even on the salt', ok2);
  T.ok('a well in reach is honoured', ok3);
  T.ok('abandoned sites are sound, and most are failing', ok4 && n > 900, n + ' failing of 1500');
  T.ok('a merchant tower has its four-sided wind-catcher and 3 or more storeys', ok5);
}

/* ---- the edges and the interior */
{
  let bad = [];
  for (const wealth of ['poor', 'middle', 'rich']) for (let i = 0; i < 1500; i++) {
    const H = D.house({ wealth, seed: seedOf(i) }), it = H.interior;
    if (!it || it.bodies.length !== H.frame.cells.length) { bad.push(H.id + ': bodies ' + (it && it.bodies.length)); continue; }
    for (const b of it.bodies) {
      if (!b.doors.length) bad.push(H.id + ' ' + b.id + ': no door');
      const xs = b.poly.map(p => p[0]), zs = b.poly.map(p => p[1]);
      for (const d of b.doors) {
        const onX = Math.abs(d.at[0] - Math.min(...xs)) < .01 || Math.abs(d.at[0] - Math.max(...xs)) < .01;
        const onZ = Math.abs(d.at[1] - Math.min(...zs)) < .01 || Math.abs(d.at[1] - Math.max(...zs)) < .01;
        if (!onX && !onZ) bad.push(H.id + ' ' + b.id + ': a door off the outline ' + d.at);
      }
    }
  }
  T.ok('every cell is a body with a door on its outline', bad.length === 0, bad.slice(0, 4).join(' | ') + ' (' + bad.length + ')');
  const keys = new Set();
  for (const occ of ['merchant', 'warden']) keys.add(D.house({ wealth: 'middle', seed: 77, occupant: occ }).interior.key);
  T.ok('the interior key takes the occupant (two occupants on one seed differ)', keys.size === 2);
}

/* ---- an edit is a delta by slot id */
{
  const H = D.house({ wealth: 'middle', seed: 4242, occupant: 'merchant' });
  const k = Object.keys(H.slots).find(x => /\.(S|N|E|W)\.\d+$/.test(x) && D.PARTS[H.slots[x]].slot === 'window');
  const E = D.edit(H, { slot: k, part: 'win_grille' });
  const diff = Object.keys(H.slots).filter(x => H.slots[x] !== E.slots[x]);
  T.ok('an edit changes one slot and no other', diff.length <= 1 && E.slots[k] === 'win_grille', diff.join(','));
  T.ok('the edited house is still sound', D.validate(E).length === 0, D.validate(E).join('; '));
}

/* ---- order-free: a slot's part does not move when another cell's draw does */
{
  const a = D.house({ wealth: 'poor', seed: 5151, occupant: 'gardener', site: 'oasis' });
  const b = D.house({ wealth: 'poor', seed: 5151, occupant: 'gardener', site: 'oasis', water: 'well' });
  const same = Object.keys(a.slots).filter(k => !/^ann\./.test(k)).every(k => a.slots[k] === b.slots[k]);
  T.ok('changing the water changes only the annexes', same);
}

/* ---- negatives: each rule catches its fault */
const find = (pred, wealth, o) => { for (let i = 0; i < 4000; i++) { const H = D.house(Object.assign({ wealth, seed: seedOf(i) }, o || {})); if (pred(H)) return H; } return null; };
const set = (H, k, v) => D.edit(H, { slot: k, part: v });
{
  const salt = find(H => Object.values(H.slots).indexOf('wall_kershef') >= 0, 'poor', { site: 'salt' });
  const c = salt.frame.cells[0].id + '.wall';
  T.neg('kershef at Mantis is caught', H => broken(H, 'kershef only on the salt flats, never at Mantis').length === 0,
    D.edit(set(salt, c, 'wall_kershef'), { style: 'place', value: 'mantis' }), set(salt, c, 'wall_kershef'));

  const vr = find(H => H.frame.kind === 'vaultrow', 'middle');
  const wide = JSON.parse(JSON.stringify(vr)); wide.frame.cells[0].w = 6.5;
  T.neg('a vault over 4.5 m is caught', H => broken(H, 'no roof spans past its limit').length === 0, wide, vr);

  const mid = find(H => true, 'middle');
  const win = Object.keys(mid.slots).find(x => D.PARTS[mid.slots[x]].slot === 'window');
  T.neg('glass on a middle house is caught', H => broken(H, 'copper and glass for the rich, one pane a cell').length === 0, set(mid, win, 'win_glass'), mid);

  const cis = find(H => H.style.water === 'cistern', 'poor');
  const ck = Object.keys(cis.slots).find(k => cis.slots[k] === 'ann_cistern');
  T.neg('a house with no water is caught', H => broken(H, 'water: a cistern, or a well or channel in reach').length === 0, set(cis, ck, null), cis);

  const sh = find(H => H.slots['shade.0'], 'poor', { site: 'redrock' });
  T.neg('a house with no shade is caught', H => broken(H, 'shade on the sun face').length === 0, set(sh, 'shade.0', null), sh);

  const rc = find(H => H.frame.kind === 'court', 'rich');
  T.neg('a wind-catcher over the iwan is caught', H => broken(H, 'a wind-catcher stands over a room').length === 0, set(rc, 'c3.top.0', 'top_badgir4'), rc);

  const wk = find(H => H.frame.cells.some(c => H.slots[c.id + '.roof'] === 'roof_terrace' && !c.shaft), 'poor', { site: 'redrock' });
  const wc = wk.frame.cells.find(c => wk.slots[c.id + '.roof'] === 'roof_terrace');
  T.neg('a walked roof with no ladder is caught', H => broken(H, 'a walked roof has a way up and a parapet').length === 0, set(wk, wc.id + '.top.0', null), wk);

  const sv = find(H => !H.style.salvage, 'poor');
  T.neg('salvage on a house that drew none is caught', H => broken(H, 'salvage: at most one part, only on a salvage house').length === 0, set(sv, 'dress.9', 'dress_patch'), sv);

  const mk = find(H => true, 'rich');
  let bare = mk; for (const k of Object.keys(mk.slots)) if (D.PARTS[mk.slots[k]].mark) bare = set(bare, k, null);
  T.neg('a house with no Izani mark is caught', H => broken(H, 'the Izani mark').length === 0, bare, mk);

  const tp = find(H => H.frame.occupant === 'tapper', 'poor');
  const rs = Object.keys(tp.slots).find(k => tp.slots[k] === 'ann_resinstore');
  T.neg('a tapper with no resin store is caught', H => broken(H, 'the occupant\'s must-haves').length === 0, set(tp, rs, 'ann_oven'), tp);

  const lv = find(H => H.style.wear === 'sound', 'poor');
  T.neg('failing wear on a lived-in house is caught', H => broken(H, 'failing only on abandoned sites').length === 0, D.edit(lv, { style: 'wear', value: 'failing' }), lv);

  const ov = JSON.parse(JSON.stringify(vr)); ov.frame.cells[1].x = ov.frame.cells[0].x + .5;
  T.neg('overlapping cells are caught', H => broken(H, 'cells do not overlap').length === 0, ov, vr);

  const sd = Object.keys(vr.slots).find(k => /^c0\.S\./.test(k) && D.PARTS[vr.slots[k]].slot === 'door');
  T.neg('an entry with no street door is caught', H => broken(H, 'the entry cell opens on the street').length === 0, set(vr, sd, 'win_blank'), vr);

  const pr = find(H => true, 'poor');
  const pw = Object.keys(pr.slots).find(x => D.PARTS[pr.slots[x]].slot === 'window');
  T.neg('a poor house with a lit window is caught', H => broken(H, 'wealth-legal and site-legal parts').length === 0, set(pr, pw, 'win_lit'), pr);
}

/* ---- the fallen roof of a failing house (abandoned sites): one vault or dome down, out of the plan, never on a lived-in house */
{
  let n = 0, bad = [];
  for (let i = 0; i < 1500; i++) {
    const H = D.house({ wealth: 'poor', seed: seedOf(i), abandoned: true }), down = D.collapsed(H);
    if (!down) continue; n++;
    const c = H.frame.cells.find(x => x.id === down), r = H.slots[down + '.roof'];
    if (H.style.wear !== 'failing') bad.push(H.id + ': fallen on a ' + H.style.wear + ' house');
    if (r !== 'roof_vault' && r !== 'roof_dome') bad.push(H.id + ': fallen ' + r);
    if (down === H.frame.cells[0].id || c.iwan || H.frame.cells.some(h => h.via === down)) bad.push(H.id + ': ' + down + ' is a way in');
    if (H.interior.bodies.some(b => b.id === down)) bad.push(H.id + ': ' + down + ' still planned');
    if (H.interior.bodies.length !== H.frame.cells.length - 1) bad.push(H.id + ': ' + H.interior.bodies.length + ' bodies');
  }
  T.ok('a failing house loses one vault or dome, never its way in, and the fallen room is out of the plan', bad.length === 0 && n > 300, n + ' fallen; ' + bad.slice(0, 3).join(' | '));
  const lived = find(H => H.style.wear === 'sound' && H.frame.cells.length > 1, 'poor');
  T.neg('a lived-in house never has a fallen roof', H => D.collapsed(H) === null, D.edit(lived, { style: 'wear', value: 'failing' }), lived);
}

T.done();
