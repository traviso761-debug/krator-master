// node core/region/tests/test-lz-goldclaws.js — BF-13 the Goldclaws on the bullion road in the joint valley run
// (kits/lizardmen/PLAN-GOLDCLAWS.md F4; core/region/55-region-detach.js; LZ_JOIN.valley(Px, {detachments})). Komodo's
// detachment strikes the Strongwall-Gihon gold trains only past half way (below sea level), takes the gold off the map
// (the route's `lost`, never landed in anyone's books), is broken on day 40 (its HQ burned by the bullion escort) and
// reforms 21 to 30 days later; the books balance. Opt-in: test-lz-join.js runs without it, unchanged. 110 days, about six minutes.
const fs = require('fs'), path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
global.window = global;
const ROOT = path.join(__dirname, '..', '..', '..'), rd = p => fs.readFileSync(path.join(ROOT, p), 'utf8');
const load = () => {
  (0, eval)(rd('core/clock/20-core-clock.js'));
  (0, eval)(rd('core/rand/08-core-rand.js'));
  fs.readdirSync(path.join(ROOT, 'core', 'simulation')).filter(f => /^77-sim-.*\.js$/.test(f)).sort().forEach(f => (0, eval)(rd('core/simulation/' + f)));
  ['10-camp-cultures.js', '20-camp-census.js', '54-camp-detachment.js', '55-camp-raid.js'].forEach(f => (0, eval)(rd('core/camp/' + f)));
  (0, eval)(rd('core/region/00-region-core.js')); const H = { TUNE: { sim: {} } }; KREGION.use(H);
  ['50-region-valley.js', '51-region-allot.js', '52-region-raid.js', '55-region-detach.js'].forEach(f => (0, eval)(rd('core/region/' + f)));
  (0, eval)(rd('core/region/data/xan-tune.js')); (0, eval)(rd('settlements/gila/src/88-gl-records.js')); (0, eval)(rd('core/region/data/lz-tune.js'));
  (0, eval)(rd('core/region/data/lz-join.js')); return H;
};
const PX = JSON.parse(rd('openworld/xanadu-oidong-highrift/plan/sites.json'));
const ROAD = 'road.sw-gh', BREAK = 40;
function run(days, o) {
  const H = load(), V = LZ_JOIN.valley(PX, o || {}); const S = H.simValley(V), a = SIM.ledgerSnap(); H.valleyRun(days * 1440, 60); const b = SIM.ledgerSnap();
  const TR = SIM.TRADE.routes[ROAD], lost = {}; Object.keys(TR.lost || {}).forEach(k => Object.keys(TR.lost[k]).forEach(g => { lost[g] = (lost[g] || 0) + TR.lost[k][g]; }));
  return { H, V, S, lost, ledger: SIM.ledger(a, b, { tol: 1 }), rep: H.detachReport ? H.detachReport(S) : {} };
}
const t0 = Date.now(), Y = run(110, { detachments: { strikes: [{ day: BREAK, cause: 'hq', by: 'xan.bullion-escort' }] } });
const G = Y.S.detachments.goldclaws, R = Y.rep.goldclaws, L = Y.S.detachLog;
console.log('110 days with the Goldclaws in ' + ((Date.now() - t0) / 1000).toFixed(1) + ' s: ' + JSON.stringify(R));

// 1. they strike the bullion and only in their country
const amb = L.filter(l => l.kind === 'ambush');
T.ok('F4: ' + amb.length + ' ambushes on the bullion road (' + amb.map(a => a.outcome).join(', ') + '), ' + (R.taken.gold || 0).toFixed(1) + ' kg of gold taken',
  amb.length >= 3 && (R.taken.gold || 0) > 0 && amb.every(a => a.road === ROAD));
const early = amb.filter(a => a.day < 3);
T.ok('F4: no strike before a train is half way down (the first train is three days out)', early.length === 0, JSON.stringify(early));
// 2. what they took is the route's loss, off the map: the books balance
T.ok('F4: the gold taken is the bullion road\'s loss (' + (Y.lost.gold || 0).toFixed(1) + ' kg), off the map', Math.abs((Y.lost.gold || 0) - (R.taken.gold || 0)) < 1e-6,
  (Y.lost.gold || 0) + ' vs ' + (R.taken.gold || 0));
T.ok('F4: the books balance, every settlement of both peoples', Y.ledger.ok, Y.ledger.ok ? 'all goods' : Y.ledger.problems.slice(0, 3).join('; '));
// 3. broken on day 45 by the escort, reformed in 21-30 days on another site, the hoard conserved
const brk = G.breaks[0], ref = G.reforms[0];
T.ok('F4: broken on day ' + BREAK + ' (the HQ burned, the hoard recovered: ' + ((R.recovered.gold || 0).toFixed(1)) + ' kg), reformed on day ' + (ref ? ref.day : '?') + ' at ' + (ref ? ref.site : '?') + ', not on the burned ' + (G.hq.burned[0] || {}).site,
  !!brk && brk.day === BREAK && !!ref && ref.day - BREAK >= 21 && ref.day - BREAK <= 30 && ref.site !== G.hq.burned[0].site && G.leader.incarnation === 2);
T.ok('F4: the detachment keeps its rules (the hoard taken = held + carried + recovered, castes, reform windows)', R.faults.length === 0, R.faults.join('; '));
T.ok('F4: the escort that broke them is remembered', G.memory.killers.indexOf('xan.bullion-escort') >= 0);
T.ok('F4: no ambush while they are reforming', amb.every(a => a.day < BREAK || a.day >= ref.day), JSON.stringify(amb.map(a => a.day)));
// 4. opt-in: the same valley without them loses nothing on the road
const N = run(20, {});
T.neg('F4: without V.detachments the bullion road loses nothing', r => !(r.lost.gold > 0) && !r.S.detachments, Y, N);
console.log('in ' + ((Date.now() - t0) / 1000).toFixed(1) + ' s');
T.done();
