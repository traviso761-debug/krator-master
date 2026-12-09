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
const DOMAINS = ['needs', 'harm', 'clock', 'movement', 'encounter', 'economy', 'items', 'hazard', 'morale', 'crime', 'sense', 'growth'];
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
  if (m.grep && m.json) { const g = new RegExp(m.grep).exec(src); return g ? JSON.parse(g[1]) : undefined; }   /* a JSON literal in a file that cannot run alone */
  if (m.grep) { const g = new RegExp(m.grep).exec(src); const o = {}; (m.keys || []).forEach((k, i) => { o[k] = g ? +g[i + 1] : undefined; }); return m.single ? o[m.keys[0]] : o; }
  const c = Object.assign({ console: { log() {}, warn() {} } }, clone(m.stub || {}));
  vm.createContext(c); vm.runInContext(src, c, { filename: m.file });
  return vm.runInContext('JSON.parse(JSON.stringify(' + m.expr + '))', c);
}
function mirrorProblems(doc, ev) {
  const out = [];
  for (const [id, e] of Object.entries(doc.params)) for (const m of e.mirrors || []) {
    let got; try { got = ev(m); } catch (err) { out.push(id + ' ' + m.file + ': ' + err.message); continue; }
    const base = m.at ? m.at.split('.').reduce((o, k) => o == null ? o : o[k], e.value) : e.value;   /* `at`: the mirror is a part of the value */
    if (m.keys && !m.single) { for (const k of m.keys) { const want = base == null ? undefined : base[k];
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
const SYNCED = [['core/simulation/params/danger.json', 'godot/krator/sim/danger.json'], ['core/simulation/params/mods.json', 'godot/krator/sim/mods.json'], ['core/simulation/params/golden-parity.json', 'godot/tests/sim/golden-parity.json']];
const twin = (a, b) => fs.existsSync(path.join(ROOT, b)) && read(a) === read(b);
T.ok('Godot reads the same danger.json and golden-parity.json', SYNCED.every(([a, b]) => twin(a, b)), 'python godot/tools/sync_core.py');

/* ---- 5. the ledger ---- */
const KINDS = ['input', 'proxy', 'culture', 'exception'], LSTAT = ['accepted', 'review', 'refused'];
function ledgerProblems(led) {
  const out = [], seen = {};
  for (const e of led.entries) {
    if (seen[e.id]) out.push(e.id + ': twice'); seen[e.id] = 1;
    for (const f of ['id', 'param', 'reason', 'source', 'by', 'date']) if (typeof e[f] !== 'string' || !e[f].trim()) out.push(e.id + ': no ' + f);
    if (e.status !== 'review' && (e.settled || e.date >= '2026-12-04') && e.kind !== 'input' && !/Settled|Accepted/.test(e.reason)) out.push(e.id + ': ' + e.status + ' with no ruling written');
    if (!e.scope || !e.scope.kind || !e.scope.ref) out.push(e.id + ': no scope');
    if (!KINDS.includes(e.kind)) out.push(e.id + ': kind ' + e.kind);
    if (!OWNERS.includes(e.owner)) out.push(e.id + ': no owner named (' + e.owner + ')');
    if (!LSTAT.includes(e.status)) out.push(e.id + ': status ' + e.status);
    if (e.status === 'accepted' && (e.kind === 'exception' || /^none written/.test(e.reason))) out.push(e.id + ': accepted without an input behind it');
  }
  return out;
}
T.ok('every ledger entry well formed', ledgerProblems(L).length === 0, ledgerProblems(L).join('; '));
T.neg('an accepted bare multiplier is caught', l => ledgerProblems(l).length === 0,
  (() => { const l = clone(L); const e = l.entries.find(x => x.id === 'drum-site-yield'); e.status = 'accepted'; return l; })(), clone(L));
T.neg('a ruling with no reason written is caught', l => ledgerProblems(l).length === 0,
  (() => { const l = clone(L); const e = l.entries.find(x => x.id === 'isle-drink-rate'); e.reason = 'none'; return l; })(), clone(L));

/* ---- 6. the pacing (the owner's travel rule, 2026-12-03 and 04; 1:20 ground and a 60-minute day, 2026-12-09): one 55 km gap between major towns ---- */
const DANGER = JSON.parse(read('core/simulation/params/danger.json'));
const TRUNK = DANGER.regions['xanadu-sphere'].sources.filter(s => s.id === 'bf07.trunk');
function pacingProblems(doc) {
  K.load(doc);
  const out = [], mid = K.gap(55, {}), slow = K.gap(55, { athletics: 0 }), fast = K.gap(55, { athletics: 100 }), x5 = K.gap(55, { step: 5 });
  const min = mid.real_s / 60;
  if (min < 12 || min > 16) out.push('median run ' + min.toFixed(1) + ' real min (band 12-16: 1:20 ground at the one pace)');
  if (mid.game_h < 4 || mid.game_h > 6) out.push('median run ' + mid.game_h.toFixed(1) + ' game h (band 4-6)');
  if (fast.real_s / 60 < 9) out.push('a top runner crosses in ' + (fast.real_s / 60).toFixed(1) + ' min');
  for (const [n, v] of Object.entries(slow.needs)) if (v >= 90) out.push('the slowest runner reaches ' + n + ' ' + v.toFixed(0) + ' in one gap');
  if (Math.abs(x5.game_h - mid.game_h) > 1e-9 || JSON.stringify(x5.needs) !== JSON.stringify(mid.needs)) out.push('the 5x step changes game time or needs');
  if (Math.abs(x5.real_s * 5 - mid.real_s) > 1e-6) out.push('the 5x step is not 5x');
  /* the trudge (the owner, 2026-12-04): overloaded is slow but moving, below the walk, needs drawn faster */
  const tr = K.gap(55, { athletics: 0, burden: 1 }), wk = K.get('travel.walk_ms');
  if (tr.mode !== 'trudge') out.push('a party laden past the floor is not trudging (' + tr.mode + ')');
  if (!(tr.pace < wk && tr.pace >= 0.5)) out.push('the trudge ' + tr.pace + ' m/s is not between 0.5 and the walk ' + wk);
  if (!(K.hoursTo(60, K.get('travel.labour').trudge) < K.hoursTo(60, K.get('travel.labour').run))) out.push('a trudge does not draw needs faster than a run');
  if (K.gap(8, { athletics: 0, burden: 1 }).game_h > 12) out.push('an 8 km gap trudged takes over 12 game h');
  /* a game day running about a town (the owner, 2026-12-04: run by default, no town clock): awake 16 h, asleep 8 */
  const day = K.day({ gait: 'run' }), walkDay = K.day({ gait: 'walk' });
  if (day.draughts > K.get('items.skin_draughts')) out.push('a day running about a town takes ' + day.draughts + ' draughts, more than a waterskin');
  if (day.rations > 3) out.push('a day running about a town takes ' + day.rations + ' rations');
  if (day.sleep_net > 0) out.push('a night does not undo a day of running (sleep ' + day.sleep_net.toFixed(0) + ')');
  if (!(day.first60_h >= 4)) out.push('a running party is thirsty or hungry ' + day.first60_h.toFixed(1) + ' game h after a full meter');
  if (!(day.draughts - walkDay.draughts <= 1)) out.push('running costs ' + (day.draughts - walkDay.draughts) + ' more draughts a day than walking');
  if (K.crossKm(1, 'run') > 2) out.push('a 1 km town is ' + K.crossKm(1, 'run').toFixed(1) + ' game h across at the run');
  return out;
}
const PAC = pacingProblems(P);
T.ok('a 55 km gap is inside the owner\'s band (14 real min, 4-6 game h, sane needs, a trudge that moves)', PAC.length === 0, PAC.join('; '));
T.neg('1:20 on the 48-minute day is caught (7 game h, the slowest runner at 94)', d => pacingProblems(d).length === 0,
  (() => { const d = clone(P); d.params['clock.day_real_min'].value = 48; return d; })(), clone(P));
T.neg('1:30 ground under the 1:20 band is caught (10.6 real min)', d => pacingProblems(d).length === 0,
  (() => { const d = clone(P); d.params['travel.compress'].value.far = 30; return d; })(), clone(P));
T.neg('1:13 with 3 km aprons is caught (27 real min)', d => pacingProblems(d).length === 0,
  (() => { const d = clone(P); d.params['travel.compress'].value = { far: 13, near: 1, near_km: 3 }; return d; })(), clone(P));
T.neg('a run that thirsts a waterskin dry before nightfall is caught', d => pacingProblems(d).length === 0,
  (() => { const d = clone(P); d.params['travel.labour'].value.run = 1.0; d.params['needs.work'].value.drink = 12; return d; })(), clone(P));
T.neg('a trudge faster than the walk is caught', d => pacingProblems(d).length === 0,
  (() => { const d = clone(P); d.params['travel.trudge_ms'].value = 2.0; return d; })(), clone(P));

/* ---- 7. encounters by region danger (the owner, 2026-12-04): the odds follow from the region's threats ---- */
const SRC_FIELDS = ['id', 'kind', 'band', 'label', 'groups', 'size', 'along', 'reach_km', 'area_km2', 'status', 'source'];
function dangerProblems(dz, doc) {
  K.load(doc);
  const out = [], kinds = K.get('encounter.kinds');
  for (const [r, R] of Object.entries(dz.regions)) for (const s of R.sources) {
    for (const f of Object.keys(s)) if (!SRC_FIELDS.includes(f)) out.push(r + ' ' + s.id + ': field ' + f + ' (a region differs by its threats, never by a factor)');
    if (!kinds[s.kind]) out.push(s.id + ': kind ' + s.kind);
    if (!(s.groups > 0) || !Array.isArray(s.size) || s.size.length !== 2) out.push(s.id + ': groups or size');
    if (!(s.area_km2 > 0) && !(Array.isArray(s.along) && s.along.length >= 1 && s.reach_km > 0)) out.push(s.id + ': no ground');
    if (typeof s.source !== 'string' || !s.source.trim()) out.push(s.id + ': no source');
  }
  return out;
}
T.ok('every danger source is inputs only', dangerProblems(DANGER, P).length === 0, dangerProblems(DANGER, P).join('; '));
T.neg('a region multiplier in danger.json is refused', d => dangerProblems(d, P).length === 0,
  (() => { const d = clone(DANGER); d.regions['xanadu-sphere'].sources[0].mult = 1.4; return d; })(), clone(DANGER));
function ruleProblems(doc, srcs) {
  K.load(doc);
  const out = [], p = o => K.gap(55, Object.assign({ sources: srcs }, o)).p_encounter;
  const base = p({}), twice = K.gap(55, { sources: srcs.map(s => Object.assign({}, s, { groups: s.groups * 2 })) }).p_encounter;
  if (K.gap(55, {}).p_encounter !== 0) out.push('a road with no threat has encounters');
  if (!(base > 0.02 && base < 0.6)) out.push('the Tin-Skulls\' trunk gives ' + base.toFixed(3) + ' a gap (sanity 0.02-0.6)');
  if (!(twice > base)) out.push('twice the groups out do not raise the odds');
  if (!(p({ hidden: 0.6 }) < base)) out.push('sneaking does not lower the odds');
  if (!(p({ hour: 18 }) > p({ hour: 8 }))) out.push('bandits at dusk are no likelier than in the morning');
  if (Math.abs(p({ step: 5 }) - base) > 1e-12) out.push('the clock step changes the odds');
  if (!(p({ athletics: 0, burden: 1 }) > base)) out.push('a trudging party (longer on the road) is no likelier to be met');
  return out;
}
const RULE = ruleProblems(P, TRUNK);
T.ok('the encounter rule follows its inputs (none without a threat, more groups more, sneaking less, dusk more, the step none)', RULE.length === 0, RULE.join('; '));
T.neg('a rule blind to the hour is caught', d => ruleProblems(d, TRUNK).length === 0,
  (() => { const d = clone(P); d.params['encounter.kinds'].value.bandits.activity = Array(24).fill(0.6); return d; })(), clone(P));
/* ---- 8. The parity golden (golden-parity.json): cut with the live table, and every row recomputes ---- */
const GOLD = JSON.parse(read('core/simulation/params/golden-parity.json'));
function goldenProblems(doc, g) {
  K.load(doc);
  const out = [], E = g.encounter;
  if (JSON.stringify(E.kinds) !== JSON.stringify(K.get('encounter.kinds')) || JSON.stringify(E.party) !== JSON.stringify(K.get('encounter.party')))
    out.push('golden-parity.json was cut with other encounter parameters: node core/simulation/params/golden-parity.gen.js');
  ['seen', 'arrest', 'jail'].forEach(k => { if (!g.crime || JSON.stringify(g.crime.cfg[k]) !== JSON.stringify(K.get('crime.' + k))) out.push('golden-parity.json crime rows were cut with another crime.' + k + ': node core/simulation/params/golden-parity.gen.js'); });
  const kinds = new Set(E.rows.map(r => r.kind));
  Object.keys(K.get('encounter.kinds')).forEach(k => { if (!kinds.has(k)) out.push('no golden rows for ' + k); });
  E.rows.forEach((r, i) => {
    const got = K.encounterRate(r.src, r.ctx);
    if (Math.abs(got - r.rate) > 1e-12 * Math.max(1, Math.abs(r.rate))) out.push('row ' + i + ' (' + r.kind + ') gives ' + got + ', golden ' + r.rate);
  });
  return out;
}
const GP = goldenProblems(P, GOLD);
T.ok('golden-parity.json matches the live rule (' + GOLD.encounter.rows.length + ' rows, every kind)', GP.length === 0, GP.join('; '));
T.neg('a crime table the golden was not re-cut for is caught', d => goldenProblems(d, GOLD).length === 0,
  (() => { const d = clone(P); d.params['crime.arrest'].value.reach = 300; return d; })(), clone(P));
T.neg('a tuned kind the golden was not re-cut for is caught', d => goldenProblems(d, GOLD).length === 0,
  (() => { const d = clone(P); d.params['encounter.kinds'].value.raids.engage *= 0.9; return d; })(), clone(P));
/* ---- 9. Building destruction's materials make physical sense (destruct.*) ---- */
function destructProblems(doc) {
  const M = doc.params['destruct.material'].value, out = [];
  ['stone', 'paving', 'brick', 'earth', 'metal', 'glazed', 'plaster', 'painted'].forEach(c => { if (M[c].ign_heat > 0 || M[c].fuel_min > 0) out.push(c + ' burns'); });
  for (const [c, m] of Object.entries(M)) {
    if (m.ign_heat > 0 && !(m.fuel_min > 0 && m.burn * m.fuel_min >= 0.5)) out.push(c + ' catches but its fire takes under half of it');
    if (!(m.density > 0 && m.thick > 0)) out.push(c + ' has no mass');
  }
  const asc = (key, order) => order.forEach((c, i) => { if (i && !(M[order[i - 1]][key] < M[c][key])) out.push(key + ': ' + order[i - 1] + ' not under ' + c); });
  asc('break_j', ['cloth', 'glazed', 'thatch', 'roof', 'wood', 'earth', 'brick', 'stone']);
  asc('rupture', ['cloth', 'glazed', 'thatch', 'wood', 'earth', 'brick', 'stone']);
  asc('ign_heat', ['cloth', 'thatch', 'wood', 'roof']);
  asc('density', ['thatch', 'wood', 'brick', 'stone', 'metal']);
  if (!(M.thatch.fuel_min < M.wood.fuel_min)) out.push('thatch outlasts timber');
  return out;
}
const DP = destructProblems(P);
T.ok('building destruction\'s materials make physical sense (stone never burns, thatch catches first, glass breaks first)', DP.length === 0, DP.join('; '));
T.neg('a brick wall softer to a blast than timber is caught', d => destructProblems(d).length === 0,
  (() => { const d = clone(P); d.params['destruct.material'].value.brick.rupture = 20; return d; })(), clone(P));
K.load(P);
T.ok('an unknown id throws, never a silent default', (() => { try { K.get('needs.rates'); return false; } catch (e) { return true; } })());
/* growth's pace against the owner's ruling (2026-12-04, ledger growth-pace): real use takes a skill 10 to 100 in at
   least 90 game days always against one 10 stronger (growth.use.anchor_ahead); training (stations, the dojo) at 0.2-0.4x
   use, stopping at half the max; a dummy never passes 50. Steady use each world second, the rule KCombatStats.skill_gain. */
function growthProblems(doc) {
  const g = k => doc.params[k].value, U = g('growth.use'), TR = g('growth.training'), DJ = g('growth.dojo');
  const DAY = doc.params['clock.day_real_min'].value * 60, out = [];
  const days = (s0, s1, perS, ahead, cap) => {
    let s = s0, t = 0;
    while (s < s1) {
      const m = Math.min(6, Math.max(0.1, 1 + 0.1 * (Math.min(U.max_skill, s + ahead) - s))), tp = cap == null ? 1 : Math.max(0, 1 - (s / cap) ** 2);
      if (tp <= 0) return Infinity;
      s += perS * 10 * m * tp / (1 + 0.04 * s); t += 10;
      if (t > 5000 * DAY) return Infinity;
    }
    return t / DAY;
  };
  const peak = days(U.ref_skill, U.max_skill, U.per_s, U.anchor_ahead);
  if (peak < 89.5) out.push('real use reaches the peak in ' + peak.toFixed(1) + ' game days, under 90');
  const k = TR.per_s / U.per_s, kd = DJ.base / (U.per_s * DJ.exchange_s);
  if (k < 0.2 - 1e-6 || k > 0.4 + 1e-6) out.push('a station at ' + k.toFixed(3) + 'x use, outside 0.2-0.4');
  if (kd < 0.2 - 1e-6 || kd > 0.4 + 1e-6) out.push('the dojo at ' + kd.toFixed(3) + 'x use, outside 0.2-0.4');
  [['training', TR.cap], ['dojo', DJ.cap]].forEach(([n, c]) => { if (!(c <= U.max_skill / 2)) out.push(n + ' caps at ' + c + ', over half the max'); });
  if (days(U.ref_skill, U.max_skill / 2, TR.per_s, 0, TR.cap) !== Infinity) out.push('a dummy reaches half the max');
  return out;
}
const GRO = growthProblems(P);
T.ok('growth keeps the owner pace (90 days to the peak; training 0.2-0.4x, never past 50)', GRO.length === 0, GRO.join('; '));
T.neg('a dummy at the old pace of 06 (0.00347 a second, cap 40 to 60) is caught', d => growthProblems(d).length === 0,
  (() => { const d = clone(P); d.params['growth.training'].value.per_s = 0.003472; d.params['growth.training'].value.cap = 60; return d; })(), P);

/* stat mods against the owner's ruling (2026-12-04, ledger mods-rules): each mod 10% to one stat it names; visible ones
   say how they look; no cap on how many; each mod's fee steeply above the last (at least 1.5x). */
const MODS = JSON.parse(read('core/simulation/params/mods.json'));
function modProblems(cat, doc) {
  const R = doc.params['items.mods'].value, out = [], ids = new Set();
  if (Math.abs(R.stat_bonus - 0.10) > 1e-9) out.push('stat_bonus ' + R.stat_bonus + ', not 10%');
  if (!(R.install_growth >= 1.5)) out.push('install_growth ' + R.install_growth + ': not steep');
  if ('max_mods' in R) out.push('a cap on mods (the owner: unlimited)');
  ['cyber', 'bio'].forEach(k => { if (!R.fitters[k]) out.push('no fitter for ' + k); });
  cat.mods.forEach(m => {
    if (ids.has(m.id)) out.push('two mods ' + m.id); ids.add(m.id);
    if (!cat.stats.includes(m.stat)) out.push(m.id + ' serves no stat (' + m.stat + ')');
    if (!R.fitters[m.kind]) out.push(m.id + ' of kind ' + m.kind + ' no one fits');
    if (typeof m.visible !== 'boolean' || (m.visible && !m.look)) out.push(m.id + ': visible without a look');
  });
  return out;
}
const MP = modProblems(MODS, P);
T.ok('the mods keep the owner rules (10% a stat, fitted only, no cap, fees rising steeply)', MP.length === 0, MP.join('; '));
T.neg('a mod on a stat that does not exist, and a flat fee, are caught', c => modProblems(c.cat, c.doc).length === 0,
  (() => { const c = clone(MODS), d = clone(P); c.mods[0].stat = 'charm'; d.params['items.mods'].value.install_growth = 1.0; return {cat: c, doc: d}; })(), {cat: MODS, doc: P});

T.done();
