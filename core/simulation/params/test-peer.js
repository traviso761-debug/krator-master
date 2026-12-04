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
const wide = JSON.parse(JSON.stringify(all));
T.ok('the smiths (tools a person-hour, 0.005 to 0.333) are one spread flag: the kind has no common rate', PC.compare(wide).flags.some(f => f.key === 'spread:smithy|tools' && !f.excused));

/* 3. a ledger entry accepted on the peer check's own condition excuses nothing; one with a peer field excuses its works */
const rows = [1, 1, 1, 1, 1.4].map((x, i) => ({ s: 't' + i, id: 't' + i + '.fields', kind: 'farmstead', base: 'farmstead', good: 'grain', ph: x }));
const one = [{ region: 'x', goods: {}, settlements: {}, works: rows }];
T.ok('a farm off its peers is reported under fields-by-land (land is its input), not flagged', PC.compare(one).flags.every(f => f.excused === 'fields-by-land'));
const mill = JSON.parse(JSON.stringify(one)); mill[0].works.forEach(w => { w.kind = w.base = 'mill'; w.id = w.s + '.mill'; });
T.neg('a mill off its peers is flagged: no land in its rate', A => PC.compare(A).flags.every(f => f.excused), mill,
  (() => { const c = JSON.parse(JSON.stringify(mill)); c[0].works[4].ph = 1; return c; })());
T.done();
