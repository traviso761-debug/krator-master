/* core/simulation/params/test-params.js: the Sim master's parameter table and tuning ledger (README.md here).
     node core/simulation/params/test-params.js
   Checks: every entry well formed; a `moved` entry's Godot reader takes it from KParams by its id; every mirror (a JS
   tune that keeps an equal copy) still equal; the Godot copy in step with this one; every ledger entry well formed, none
   accepted without a reason or as a bare exception; the travel pacing inside the owner's band (one 55 km gap: real
   minutes, game hours, needs, the encounter odds). Each check has a negative pair. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.resolve(__dirname, '..', '..', '..');
const read = f => fs.readFileSync(path.join(ROOT, f), 'utf8');
const P = JSON.parse(read('core/simulation/params/params.json'));
const L = JSON.parse(read('core/simulation/params/ledger.json'));
const K = require('./kparams.js');
const clone = o => JSON.parse(JSON.stringify(o));

const STATUS = ['moved', 'mirrored', 'proposed'];
const DOMAINS = ['needs', 'harm', 'clock', 'movement', 'encounter', 'economy', 'items', 'hazard', 'morale', 'crime'];
const OWNERS = ['master', 'needs', 'economy', 'combat', 'hazards'];

/* ---- 1. the entries' shape ---- */
function entryProblems(doc) {
  const out = [];
  for (const [id, e] of Object.entries(doc.params)) {
    if (!/^[a-z][a-z0-9_]*(\.[a-z0-9_]+)+$/.test(id)) out.push(id + ': id not dotted lower case');
    if (!('value' in e)) out.push(id + ': no value');
    for (const f of ['unit', 'source']) if (typeof e[f] !== 'string' || !e[f].trim()) out.push(id + ': no ' + f);
    if (!DOMAINS.includes(e.domain)) out.push(id + ': domain ' + e.domain);
    if (!OWNERS.includes(e.owner)) out.push(id + ': owner ' + e.owner);
    if (!STATUS.includes(e.status)) out.push(id + ': status ' + e.status);
    if (!Array.isArray(e.readers) || !e.readers.length) out.push(id + ': no readers');
    if (e.range && typeof e.value === 'object') for (const [k, v] of Object.entries(e.value))
      if (typeof v === 'number' && (v < e.range[0] || v > e.range[1])) out.push(id + '.' + k + ' out of range');
  }
  return out;
}
T.ok('every entry well formed', entryProblems(P).length === 0, entryProblems(P).join('; '));
T.neg('an entry with no unit is caught', d => entryProblems(d).length === 0,
  (() => { const d = clone(P); delete d.params['needs.pain'].unit; return d; })(), clone(P));

/* ---- 2. a moved entry is read by its id in every Godot reader ---- */
function movedProblems(doc, text) {
  const out = [];
  for (const [id, e] of Object.entries(doc.params)) if (e.status === 'moved')
    for (const r of e.readers) if (/\.gd$/.test(r) && text(r).indexOf('KParams.value("' + id + '")') < 0) out.push(id + ' not read by ' + r);
  return out;
}
T.ok('every moved entry is read from the table', movedProblems(P, read).length === 0, movedProblems(P, read).join('; '));
T.neg('a reader keeping its own constant is caught', t => movedProblems(P, t).length === 0,
  f => read(f).replace('KParams.value("needs.rate")', '{"eat": 4.0}'), read);

/* ---- 3. mirrors: the JS tunes that still keep a copy ---- */
function evalExpr(m) {
  const src = read(m.file);
  if (m.grep) { const g = new RegExp(m.grep).exec(src); const o = {}; (m.keys || []).forEach((k, i) => { o[k] = g ? +g[i + 1] : undefined; }); return o; }
  const c = Object.assign({ console: { log() {}, warn() {} } }, clone(m.stub || {}));
  vm.createContext(c); vm.runInContext(src, c, { filename: m.file });
  return vm.runInContext('JSON.parse(JSON.stringify(' + m.expr + '))', c);
}
function mirrorProblems(doc, ev) {
  const out = [];
  for (const [id, e] of Object.entries(doc.params)) for (const m of e.mirrors || []) {
    let got; try { got = ev(m); } catch (err) { out.push(id + ' ' + m.file + ': ' + err.message); continue; }
    const base = m.at ? m.at.split('.').reduce((o, k) => o == null ? o : o[k], e.value) : e.value;   /* `at`: the mirror is a part of the value */
    if (m.keys) { for (const k of m.keys) { const want = base == null ? undefined : base[k];
      if (JSON.stringify(got[k]) !== JSON.stringify(want) && +got[k] !== +want) out.push(id + '.' + k + ': ' + m.file + ' has ' + JSON.stringify(got[k]) + ', table ' + JSON.stringify(want)); } }
    else if (JSON.stringify(got) !== JSON.stringify(base) && +got !== +base) out.push(id + ': ' + m.file + ' has ' + JSON.stringify(got));
  }
  return out;
}
const MIR = mirrorProblems(P, evalExpr);
T.ok('every mirror equals the table', MIR.length === 0, MIR.join('; '));
T.neg('a mirror that drifted is caught', d => mirrorProblems(d, evalExpr).length === 0,
  (() => { const d = clone(P); d.params['needs.rate'].value.drink = 5.5; return d; })(), clone(P));

/* ---- 4. Godot's copy ---- */
const GD = 'godot/krator/sim/params.json';
const synced = f => fs.existsSync(path.join(ROOT, f)) && read(f) === read('core/simulation/params/params.json');
T.ok('Godot reads the same table (sync_core.py)', synced(GD), GD + ' differs: python godot/tools/sync_core.py');
T.neg('a stale Godot copy is caught', f => synced(f), 'core/simulation/params/ledger.json', GD);

/* ---- 5. the ledger ---- */
const KINDS = ['input', 'proxy', 'culture', 'exception'], LSTAT = ['accepted', 'review', 'refused'];
function ledgerProblems(led) {
  const out = [], seen = {};
  for (const e of led.entries) {
    if (seen[e.id]) out.push(e.id + ': twice'); seen[e.id] = 1;
    for (const f of ['id', 'param', 'reason', 'source', 'by', 'date']) if (typeof e[f] !== 'string' || !e[f].trim()) out.push(e.id + ': no ' + f);
    if (!e.scope || !e.scope.kind || !e.scope.ref) out.push(e.id + ': no scope');
    if (!KINDS.includes(e.kind)) out.push(e.id + ': kind ' + e.kind);
    if (!LSTAT.includes(e.status)) out.push(e.id + ': status ' + e.status);
    if (e.status === 'accepted' && (e.kind === 'exception' || /^none written/.test(e.reason))) out.push(e.id + ': accepted without an input behind it');
  }
  return out;
}
T.ok('every ledger entry well formed', ledgerProblems(L).length === 0, ledgerProblems(L).join('; '));
T.neg('an accepted bare multiplier is caught', l => ledgerProblems(l).length === 0,
  (() => { const l = clone(L); const e = l.entries.find(x => x.id === 'drum-site-yield'); e.status = 'accepted'; return l; })(), clone(L));

/* ---- 6. the pacing (the owner's travel rule, 2026-12-03): one 55 km gap between major towns ---- */
function pacingProblems(doc) {
  K.load(doc);
  const out = [], mid = K.gap(55, {}), slow = K.gap(55, { athletics: 0 }), fast = K.gap(55, { athletics: 100 }), x5 = K.gap(55, { step: 5 });
  const min = mid.real_s / 60;
  if (min < 8 || min > 12) out.push('median run ' + min.toFixed(1) + ' real min (band 8-12)');
  if (mid.game_h < 4 || mid.game_h > 6) out.push('median run ' + mid.game_h.toFixed(1) + ' game h (band 4-6)');
  if (fast.real_s / 60 < 6) out.push('a top runner crosses in ' + (fast.real_s / 60).toFixed(1) + ' min');
  for (const [n, v] of Object.entries(slow.needs)) if (v >= 90) out.push('the slowest runner reaches ' + n + ' ' + v.toFixed(0) + ' in one gap');
  if (mid.p_encounter < 0.15 || mid.p_encounter > 0.4) out.push('encounter ' + mid.p_encounter.toFixed(2) + ' a gap (band 0.15-0.40)');
  if (Math.abs(x5.game_h - mid.game_h) > 1e-9 || JSON.stringify(x5.needs) !== JSON.stringify(mid.needs)) out.push('the 5x step changes game time or needs');
  if (Math.abs(x5.real_s * 5 - mid.real_s) > 1e-6) out.push('the 5x step is not 5x');
  return out;
}
const PAC = pacingProblems(P);
T.ok('a 55 km gap is inside the owner\'s band (10 real min, 4-6 game h, sane needs and odds)', PAC.length === 0, PAC.join('; '));
T.neg('1:13 with 3 km aprons is caught (27 real min)', d => pacingProblems(d).length === 0,
  (() => { const d = clone(P); d.params['travel.compress'].value = { far: 13, near: 1, near_km: 3 }; return d; })(), clone(P));
T.neg('the stand-in 0.12 encounters an hour are caught (48% a gap)', d => pacingProblems(d).length === 0,
  (() => { const d = clone(P); d.params['encounter.road_per_h'].value = 0.12; return d; })(), clone(P));
K.load(P);
T.ok('an unknown id throws, never a silent default', (() => { try { K.get('needs.rates'); return false; } catch (e) { return true; } })());
T.done();
