// node core/delve/test-delve-dress.js — the dressing of the delve sites (22-core-delve-dress.js): every piece of the seven sites
// (sites/30, sites/31) laid inside its cell, clear of the openings, the hazards, the guardians, the portal and the crates, holding
// what the finds say; each check with a negative. The pieces' sizes are the catalog's own (core/catalog, kits/catalog's Ancient
// set, the staged kits/ancients/furniture file), read here as a host reads them.
'use strict';
const fs = require('fs'), path = require('path');
const T = require('../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..'), C = p => path.join(ROOT, 'core', p);
require(C('rand/08-core-rand.js'));
require(C('tags/50-core-tags.js')); require(C('tags/52-core-tags-vocab.js'));
for (const f of ['biome/37-core-traps.js', 'hazard/20-core-hazard.js', 'hazard/21-core-hazard-flow.js', 'hazard/22-core-hazard-bore.js',
  'hazard/25-core-hazard-ancient.js', 'hazard/26-core-hazard-xp.js', 'delve/20-core-delve.js', 'delve/21-core-delve-xp.js',
  'delve/22-core-delve-dress.js', 'delve/sites/30-delve-xanadu.js', 'delve/sites/31-delve-xanadu-xp.js']) (0, eval)(fs.readFileSync(C(f), 'utf8'));
// the catalog's entries (FURN records: plain data; THREE is touched only when a piece is built, which this never does)
globalThis.THREE = new Proxy({}, { get: () => function () { return {}; } }); globalThis.TAU = Math.PI * 2;
(0, eval)(['core/catalog/krator-furniture-core.js', 'kits/catalog/krator-master-furniture.js', 'kits/ancients/furniture/krator-master-furniture-ancient-ruins.js']
  .map(f => fs.readFileSync(path.join(ROOT, f), 'utf8')).join('\n') + '\n;globalThis.__KF = {FURN_BY_KEY, entryDims};');
const KF = globalThis.__KF, D = globalThis.KDELVE;
const dims = (k, v) => { const A = KF.FURN_BY_KEY[k]; if (!A) return null; const m = KF.entryDims(A, v); return { w: m.w, d: m.d, h: m.h, cap: A.holds ? A.holds.n : 0 }; };
const clone = o => JSON.parse(JSON.stringify(o));
const rules = a => a.fails.map(f => f.rule);
const SITES = D.SITES.xanadu().concat(D.SITES.xanaduXP());

T.ok('seven sites have a dressing table', SITES.every(s => D.DRESS[s.id]), SITES.map(s => s.id));
T.ok('every key in the tables is a catalog piece', SITES.every(s => Object.values(D.DRESS[s.id]).every(es => es.every(e => KF.FURN_BY_KEY[e.key]))));
const RES = {};
SITES.forEach(s => {
  const r = RES[s.id] = D.dress(s, { dims }), a = D.dressAudit(s, r);
  T.ok(s.id + ' is dressed and passes the audit', a.ok, a.fails);
});
T.ok('six setpieces, each laid', Object.values(D.SETPIECES).reduce((n, a) => n + a.length, 0) === 6);
T.ok('the dressing is the same twice (KRAND on site, cell, index)', JSON.stringify(D.dress(SITES[0], { dims })) === JSON.stringify(RES['gr-gunprow']));
T.ok('another seed lays the floor pieces elsewhere, the wall pieces and setpieces stay',
  (() => { const b = D.dress(SITES[0], { dims, seed: 7 }), a = RES['gr-gunprow'];
    return b.pieces.some((p, i) => p.place === 'floor' && p.at.join() !== a.pieces[i].at.join()) && b.pieces.every((p, i) => p.place !== 'at' || p.at.join() === a.pieces[i].at.join()); })());

// the cargo rule: the rockets are in their racks, eight a rack, the opal three a tank; the finds they hold are not drawn again
const ts = RES['gr-tether'], nw = RES['gr-nowt'];
T.ok('24 seeding rockets in three racks of eight', ts.held['ts-rockets'] === 24 && ts.pieces.filter(p => p.key === 'anr_rocket_rack').every(p => p.holds.units === 8));
T.ok('twelve opal boules in four tanks of three', nw.held['nw-opal'] === 12 && nw.pieces.filter(p => p.key === 'anr_grow_tank').length === 4);
T.neg('a holder that holds more than its cap fails', r => !rules(D.dressAudit(SITES.find(s => s.id === 'gr-tether'), r)).includes('cap'),
  (() => { const r = clone(ts); r.pieces.find(p => p.key === 'anr_rocket_rack').holds.units = 9; return r; })(), clone(ts));
T.neg('holders that do not add up to the find fail', r => !rules(D.dressAudit(SITES.find(s => s.id === 'gr-tether'), r)).includes('held'),
  (() => { const r = clone(ts); r.pieces.find(p => p.key === 'anr_rocket_rack').holds.units = 7; return r; })(), clone(ts));

// placement: inside, apart, clear of what the host draws
const gp = SITES[0], gpr = RES['gr-gunprow'];
const cmd = gpr.pieces.find(p => p.cell === 'command' && p.place === 'floor');
T.neg('a piece pushed through its wall fails', r => !rules(D.dressAudit(gp, r)).includes('inside'),
  (() => { const r = clone(gpr); r.pieces.find(p => p.id === cmd.id).at[0] += 20; return r; })(), clone(gpr));
T.neg('two pieces on one spot fail', r => !rules(D.dressAudit(gp, r)).includes('overlap'),
  (() => { const r = clone(gpr), ps = r.pieces.filter(p => p.cell === 'command'); ps[1].at = ps[0].at.slice(); ps[1].ry = ps[0].ry; return r; })(), clone(gpr));
const lane = D.keepOut(gp, 'command').find(k => /^opening/.test(k.why));
T.ok('the command room keeps its door\'s lane clear', !!lane, D.keepOut(gp, 'command'));
T.neg('a piece in a doorway\'s lane fails', r => !rules(D.dressAudit(gp, r)).includes('keep'),
  (() => { const r = clone(gpr), p = r.pieces.find(q => q.id === cmd.id); p.at = [(lane.x0 + lane.x1) / 2, 0, (lane.z0 + lane.z1) / 2]; p.size = [.3, 1, .3]; return r; })(), clone(gpr));
const st = SITES.find(s => s.id === 'gr-stack');
T.ok('the fan\'s blades keep a strip across the fan hall', D.keepOut(st, 'fanhall').some(k => k.why === 'ss-blades' && k.x1 - k.x0 >= 5));
const lm = SITES.find(s => s.id === 'gr-longminute');
T.ok('nothing in the Long Minute\'s hall stands within the Dawdler\'s ring', RES['gr-longminute'].pieces.filter(p => p.cell === 'hall')
  .every(p => Math.hypot(p.at[0] + 5, p.at[2]) > 5.6));
T.ok('a body under the clean room\'s door may lie in its lane (pass)', nw.pieces.some(p => p.set === 'nw-thief' && p.pass));
T.neg('a setpiece with nothing laid fails', r => !rules(D.dressAudit(gp, r)).includes('setpiece'),
  (() => { const r = clone(gpr); r.pieces = r.pieces.filter(p => p.set !== 'gp-lane'); return r; })(), clone(gpr));
T.neg('an unknown key is a fail, not a silent gap', tbl => { D.DRESS['gr-probe'] = tbl; const s = clone(gp); s.id = 'gr-probe';
  const ok1 = D.dress(s, { dims }).fails.every(f => f.rule !== 'key'); delete D.DRESS['gr-probe']; return ok1; },
  { command: [{ key: 'anr_no_such_piece', place: 'floor' }] }, { command: [{ key: 'anr_operator_seat', place: 'floor' }] });
T.ok('the dresser asks for the host\'s dims', (() => { try { D.dress(gp, {}); return false; } catch (e) { return /dims/.test(e.message); } })());

// core/tags: each piece a prop record, each setpiece a feature
const KT = globalThis.KTAGS, TG = KT.create({ build: 'test-dress' });
const reg = D.registerDress(TG, gp, gpr, { origin: [100, 0, 50] });
T.ok('every piece and setpiece registered', Object.keys(reg).length === gpr.pieces.length + D.SETPIECES['gr-gunprow'].length);
T.ok('a registered piece stands at origin + its point', (() => { const p = gpr.pieces[0], r = reg[p.id]; return r.at[0] === 100 + p.at[0] && r.at[2] === 50 + p.at[2]; })());
T.done();
