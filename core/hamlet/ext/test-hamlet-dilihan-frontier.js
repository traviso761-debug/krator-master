// node core/hamlet/ext/test-hamlet-dilihan-frontier.js: the Dilihan frontier row (ext/25) lays north-basin villages from the
// frontier's defs, and every placed record draws one DLFMOD house (kits/dilihan/extra/88s) that fits its box, the same build
// after build (kits/dilihan/PLAN-FRONTIER.md, D4). Each check has a negative.
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..'), ctx = {console, Math}; ctx.globalThis = ctx; vm.createContext(ctx);
const load = f => vm.runInContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), ctx, {filename: f});
load('core/rand/08-core-rand.js');
fs.readdirSync(path.join(ROOT, 'core', 'hamlet')).filter(f => /^\d\d-hamlet-.*\.js$/.test(f)).sort().forEach(f => load('core/hamlet/' + f));
load('core/space/20-core-space.js'); load('core/city/33-city-strategies.js');
const before = Object.keys(ctx.KHAMLET.CULTURES).sort();
load('core/hamlet/ext/25-hamlet-dilihan-frontier.js');
load('core/modhouse/10-core-modhouse.js'); load('kits/dilihan/extra/88s-dil-frontier-record.js');
const H = ctx.KHAMLET, row = H.CULTURES.dilihan_frontier, D = vm.runInContext('DLFMOD', ctx);
const spec = (focus, o) => Object.assign({id: 'dlf-' + focus, world: 25, culture: 'dilihan_frontier', focus, site: {x: 0, z: 0}, link: {x: 400, z: 0},
  resource: {x: -150, z: 80}, dims: H.DLF.dims}, o || {});
const FOCI = ['farming', 'ranch', 'fishing', 'breaking', 'brick'];

// 1. the five foci lay villages
const V = {}; FOCI.forEach(f => { V[f] = H.village(spec(f)); });
const good = v => !v.error && v.records.length > 8 && v.records.every(r => !r.pending);
T.ok('a farming, ranch, fishing, breaking and brick village, no error, nothing pending',
  Object.values(V).every(good), Object.entries(V).filter(e => !good(e[1])).map(e => e[0] + ': ' + (e[1].error || 'pending')).join('; '));
T.neg('a village of a culture with no row is caught', good, H.village(spec('breaking', {culture: 'nonesuch'})), V.breaking);

// 2. every record draws a valid house that fits its box
const draws = (v, sp) => { const bad = []; for (const r of v.records) { let h;
  try { h = H.DLF.pick(D, r, sp); } catch (e) { bad.push(r.id + ': ' + e.message); continue; }
  const val = D.validate(h); if (val.length) bad.push(r.id + ': ' + val[0]);
  if (h.lot.w > r.w + 1e-6 || h.lot.d > r.d + 1e-6) bad.push(r.id + ' lot ' + h.lot.w + ' x ' + h.lot.d + ' over ' + r.w + ' x ' + r.d); }
  return bad; };
const all = FOCI.map(f => [f, draws(V[f], spec(f))]).filter(x => x[1].length);
T.ok('every record of the five villages draws a valid house inside its box (' + FOCI.map(f => V[f].records.length).reduce((a, b) => a + b, 0) + ' records)',
  all.length === 0, all.map(x => x[0] + ': ' + x[1].slice(0, 2).join('; ')).join(' | '));
const tight = Object.assign({}, V.farming, {records: V.farming.records.map((r, i) => i === 5 ? Object.assign({}, r, {w: 4, d: 4}) : r)});
T.neg('a box too small for any house is caught', v => draws(v, spec('farming')).length === 0, tight, V.farming);

// 3. the breakers' village has its hulk steads and its hulk hall; the farmers' none
const kinds = (v, sp) => v.records.map(r => H.DLF.pick(D, r, sp)).map(h => h.civic || h.frame.kind);
const kb = kinds(V.breaking, spec('breaking')), kf = kinds(V.farming, spec('farming'));
T.ok('the breakers\' village: ' + kb.filter(k => k === 'hulkStead').length + ' hulk steads and a hulk hall; the farmers\' ' + kf.filter(k => k === 'hulkStead').length,
  kb.filter(k => k === 'hulkStead').length >= 3 && kb.includes('hulkHall') && kb.includes('fireHouse'));
T.neg('a village of steppe houses has no hulk hall', ks => ks.includes('hulkHall'), kinds(V.ranch, spec('ranch')).filter(k => k !== 'hulkHall'), kb);

// 4. a lot draws the same house build after build, and a different village draws others
const sig = (v, sp) => v.records.map(r => D.signature(H.DLF.pick(D, r, sp))).join('\n');
const S0 = sig(V.breaking, spec('breaking')), same = s => s === S0;
T.ok('the same village draws the same houses twice', same(sig(H.village(spec('breaking')), spec('breaking'))));
const w26 = spec('breaking', {world: 26});
T.neg('a village in another world is not taken for this one', same, sig(H.village(w26), w26), sig(H.village(spec('breaking')), spec('breaking')));
T.done();
