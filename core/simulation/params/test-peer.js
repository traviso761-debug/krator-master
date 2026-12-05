// node core/simulation/params/test-peer.js -- the peer check (tools/peer_check.js, step 3): its static run passes against
// its ratchet, and a bare factor on one settlement is caught. Each negative is a pair (tools/ktest.js).
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
const PC = require(path.join(ROOT, 'tools', 'peer_check.js'));

/* 1. today's specs: no flag the ratchet does not hold */
const r = cp.spawnSync(process.execPath, [path.join(ROOT, 'tools', 'peer_check.js')], { cwd: ROOT, encoding: 'utf8', maxBuffer: 1 << 26 });
const last = (r.stdout || '').trim().split('\n').pop();
T.ok('the peer check (static) finds no new flag', r.status === 0, last + (r.status ? '\n' + (r.stdout || '').split('\n').filter(l => /^NEW/.test(l)).slice(0, 6).join('\n') + (r.stderr || '').slice(-400) : ''));

/* 2. a bare x1.4 on one works of a group with a common rate (not land) is caught; the same works unfactored is not */
const all = Object.keys(PC.REGIONS).map(id => JSON.parse(cp.spawnSync(process.execPath, [path.join(ROOT, 'tools', 'peer_check.js'), '--region', id],
  { cwd: ROOT, encoding: 'utf8', maxBuffer: 1 << 28 }).stdout));
const G = {};
[].concat(...all.map(F => F.works)).forEach(w => { (G[w.kind + '|' + w.good] = G[w.kind + '|' + w.good] || []).push(w); });
const tight = Object.keys(G).sort().map(k => G[k]).find(L => { if (new Set(L.map(w => w.s)).size < 4 || PC.compare([{ region: 'x', goods: {}, settlements: {}, works: L }]).flags.some(f => f.excused || /^spread:/.test(f.key))) return false;
  const m = PC.median(L.map(w => w.ph)); return L.filter(w => Math.abs(w.ph / m - 1) < 0.01).length >= 3; });
const mid = tight && tight.find(w => Math.abs(w.ph / PC.median(tight.map(x => x.ph)) - 1) < 0.01);
const flagged = (A, w) => PC.compare(A).flags.some(f => f.key === 'work:' + w.id + ':' + w.good && !f.excused);
T.ok('a works group with a common rate is found to factor (' + (mid ? mid.kind + ' making ' + mid.good + ', ' + tight.length + ' works; ' + mid.id : 'none') + ')', !!mid && !flagged(all, mid));
const factored = JSON.parse(JSON.stringify(all));
factored.forEach(F => F.works.forEach(w => { if (mid && w.id === mid.id && w.good === mid.good) w.ph *= 1.4; }));
T.neg('a bare x1.4 on that works output is flagged', A => !flagged(A, mid), factored, all);
/* a kind with no common rate (the smiths were 0.005 to 0.333 a person-hour before economy.craft_rate) is one spread flag */
const spreadOf = xs => [{ region: 'x', goods: {}, settlements: {}, works: xs.map((x, i) => ({ s: 'p' + i, id: 'p' + i + '.loom', kind: 'loom', base: 'loom', good: 'felt', ph: x })) }];
T.neg('a craft with no common rate (0.005 to 0.33, as the smiths were) is one spread flag', A => !PC.compare(A).flags.some(f => f.key === 'spread:loom|felt'),
  spreadOf([0.005, 0.02, 0.1, 0.333]), spreadOf([0.034, 0.034, 0.034, 0.034]));
T.ok('every smithy is on the table now: no spread flag for smithy|tools', !PC.compare(all).flags.some(f => f.key === 'spread:smithy|tools'));

/* the role check: one good is not both food and fuel (the Dome's cooking oil and the Geomancers' crude were one good,
   `oil`, until 2026-12-04). Burned for power or drawn by a well, a food good is flagged; its fuel twin is not */
const fuelOf = g => [{ region: 'x', goods: {}, settlements: {}, works: [], fuel: [{ s: 'q', id: 'q.dynamo', good: g, how: 'burned for power' }, { s: 'f', id: 'f.wells', good: g, how: 'drawn by a pumpjacks' }] }];
T.neg('a food good (cooking oil, 2.6x grain) burned for power and drawn by wells is a role flag', A => !PC.compare(A).flags.some(f => /^role:/.test(f.key)), fuelOf('cookingoil'), fuelOf('petroleum'));
const named = g => [{ region: 'x', goods: { [g]: 'kg' }, settlements: {}, works: [], fuel: [] }];
T.neg('a good named bare `oil` is flagged (say which: cookingoil or petroleum)', A => !PC.compare(A).flags.some(f => f.key === 'name:oil'), named('oil'), named('cookingoil'));
T.ok('today: no good is both food and fuel, and none is named bare oil (the wells and the dynamos on petroleum, the Dome on cookingoil)', all.some(F => F.fuel.some(u => u.good === 'petroleum')) && !PC.compare(all).flags.some(f => /^(role|name):/.test(f.key)),
  [].concat(...all.map(F => F.fuel)).map(u => u.good).filter((g, i, L) => L.indexOf(g) === i).join(', '));

/* 3. a ledger entry accepted on the peer check's own condition excuses nothing; one with a peer field excuses its works */
const rows = [1, 1, 1, 1, 1.4].map((x, i) => ({ s: 't' + i, id: 't' + i + '.fields', kind: 'farmstead', base: 'farmstead', good: 'grain', ph: x }));
const one = [{ region: 'x', goods: {}, settlements: {}, works: rows }];
T.ok('a farm off its peers is reported under fields-by-land (land is its input), not flagged', PC.compare(one).flags.every(f => f.excused === 'fields-by-land'));
const mill = JSON.parse(JSON.stringify(one)); mill[0].works.forEach(w => { w.kind = w.base = 'mill'; w.id = w.s + '.mill'; });
T.neg('a mill off its peers is flagged: no land in its rate', A => PC.compare(A).flags.every(f => f.excused), mill,
  (() => { const c = JSON.parse(JSON.stringify(mill)); c[0].works[4].ph = 1; return c; })());
/* 4. a diet against its need (needs.diet_energy): a heavy row is right for a heavy settlement and flagged on a light one; a
   giant's share is its body, and a settlement of giants without its `bodies` is flagged */
const DE = JSON.parse(require('fs').readFileSync(path.join(ROOT, 'core/simulation/params/params.json'), 'utf8')).params['needs.diet_energy'].value;
const dietOf = (kg, o) => [{ region: 'x', goods: {}, works: [], settlements: { d: Object.assign({ name: 'd', people: 100, eats: { grain: kg } }, o) } }];
const dflag = A => PC.compare(A).flags.some(f => f.key === 'diet:d');
const heavyKg = DE.base * DE.heavy;
T.neg('a heavy row (1.15x) is flagged on a settlement not at heavy work', A => !dflag(A), dietOf(heavyKg * 1.1, { heavy: 0 }), dietOf(heavyKg * 1.1, { heavy: 1 }));
const g30 = DE.base * (1 + (DE.body.giant - 1) * 0.3);
T.neg('a third of giants eats its bodies\' share; flagged without `bodies`', A => !dflag(A), dietOf(g30, {}), dietOf(g30, { bodies: { giant: 30 } }));
T.neg('horse feed in `eats` is flagged (it goes in `feeds`)', A => !dflag(A), dietOf(DE.base + 0.3, {}), dietOf(DE.base, { feeds: { grain: 30 } }));

/* 5. a craft on economy.craft_rate (H.valleyCrafts): its crew follows its output; its actors' output an hour stays the tune's */
const vm = require('vm'), fs = require('fs');
global.window = global;
['core/region/00-region-core.js', 'core/region/50-region-valley.js'].forEach(f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f }));
const H = KREGION.install({ TUNE: { sim: {} } }), tr = H.CRAFT_RATE['smithy|tools'];
const smiths = (crew, rate) => ({ scale: 10, settlements: [{ id: 's', scale: 10, people: 500, works: [{ id: 's.smithy', kind: 'smithy', crew, out: ['tools'], rate }] }] });
const actorsOut = V => { const W = V.settlements[0].works[0]; return Math.max(1, Math.round(W.crew / 10)) * 10 * W.rate; };
const before = smiths(300, tr * 5), was = actorsOut(before), after = H.valleyCrafts(JSON.parse(JSON.stringify(before))), W5 = after.settlements[0].works[0];
T.ok('a smithy at 5x the table rate is restated: its crew x5 (' + W5.crew + '), its output an hour the same', W5.crew === 1500 && Math.abs(actorsOut(after) / was - 1) < 1e-9 && W5.craft.crew === 300);
T.neg('a smithy off the table is not at the table\'s rate until restated', V => Math.abs(V.settlements[0].works[0].rate / tr - 1) < 0.01, smiths(300, tr * 5), H.valleyCrafts(smiths(300, tr * 5)));
T.done();
