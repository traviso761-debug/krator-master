// node core/hamlet/ext/test-hamlet-iziz-desert.js: the Iziz desert rows (ext/25) make villages from the Iziz Vernacular's keys
// (the desert tier's houses by site, kits/iziz-vernacular/extra/88u), every one in kits/kits-manifest.json; each site's own foci
// lay villages, and each row's houses are its own site's. Each check has a negative.
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..'), ctx = {console, Math}; ctx.globalThis = ctx; vm.createContext(ctx);
const load = f => vm.runInContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), ctx, {filename: f});
load('core/rand/08-core-rand.js');
fs.readdirSync(path.join(ROOT, 'core', 'hamlet')).filter(f => /^\d\d-hamlet-.*\.js$/.test(f)).sort().forEach(f => load('core/hamlet/' + f));
load('core/space/20-core-space.js'); load('core/city/33-city-strategies.js');
const before = Object.keys(ctx.KHAMLET.CULTURES).sort(), izizBefore = JSON.stringify(ctx.KHAMLET.CULTURES.iziz);
load('core/hamlet/ext/25-hamlet-iziz-desert.js');
const H = ctx.KHAMLET, SITES = ['oasis', 'salt', 'redrock'], ROWS = SITES.map(s => H.CULTURES['iziz_desert_' + s]);
const MAN = JSON.parse(fs.readFileSync(path.join(ROOT, 'kits', 'kits-manifest.json'), 'utf8').replace(/^﻿/, '')).kits['iziz-vernacular'].pieces;
const dims = k => MAN[k] ? {w: MAN[k].w, d: MAN[k].d, h: MAN[k].h} : null;
const keys = r => [r.religious, r.civic, r.general, r.food, r.warehouse].concat(...Object.values(r.houses).filter(Array.isArray).map(a => a.map(h => h[0])))
  .concat(...Object.values(r.works).map(a => a.map(w => w.key)));
const spec = (site, focus, o) => Object.assign({id: 'izd-' + site + '-' + focus, world: 25, culture: 'iziz_desert_' + site, focus, site: {x: 0, z: 0},
  link: {x: 400, z: 0}, resource: {x: -150, z: 80}, dims}, o || {});

// 1. every key is the kit's
{const off = r => keys(r).filter(k => !MAN[k]);
 T.ok('every key of the three rows is an Iziz Vernacular piece in the manifest (' + new Set([].concat(...ROWS.map(keys))).size + ' keys)',
  ROWS.every(r => off(r).length === 0), ROWS.map(off).join(' | '));
 T.neg('a key the kit lacks is caught', r => off(r).length === 0, Object.assign({}, ROWS[0], {civic: 'vern_nonesuch'}), ROWS[0]);}

// 2. a row's houses are its own site's
{const own = (r, s) => Object.values(r.houses).filter(Array.isArray).every(a => a.every(h => h[0].indexOf('vern_dz_' + s + '_') === 0));
 T.ok('each row houses its people in its own site\'s desert houses', SITES.every((s, i) => own(ROWS[i], s)));
 T.neg('a salt house in the oasis row is caught', r => own(r, 'oasis'),
  Object.assign({}, ROWS[0], {houses: Object.assign({}, ROWS[0].houses, {poor: [['vern_dz_salt_poor', 1, 1]]})}), ROWS[0]);}

// 3. each site's foci lay villages
{const V = {oasis: ['farming', 'incense'], salt: ['salt'], redrock: ['ranch', 'farming']}, out = {};
 for (const s of SITES) for (const f of V[s]) out[s + '/' + f] = H.village(spec(s, f));
 const good = v => !v.error && v.records.length > 10 && v.records.every(r => !r.pending);
 T.ok('villages on every site\'s foci (' + Object.keys(out).join(', ') + '), no error, nothing pending',
  Object.values(out).every(good), Object.entries(out).filter(e => !good(e[1])).map(e => e[0] + ': ' + (e[1].error || 'pending')).join('; '));
 T.neg('a village of a row that is not loaded is caught', good, H.village(spec('oasis', 'farming', {culture: 'iziz_desert_nonesuch'})), out['oasis/farming']);
 // 4. the well house stands at the works, and no two footprints overlap
 const wells = v => v.records.filter(r => r.key === 'vern_well_house').length;
 T.ok('every village has its well house at the works', Object.values(out).every(v => wells(v) >= 1), Object.entries(out).map(e => e[0] + ' ' + wells(e[1])).join(', '));
 T.neg('a village with no well house is caught', v => wells(v) >= 1, {records: out['salt/salt'].records.filter(r => r.key !== 'vern_well_house')}, out['salt/salt']);
 const hit = v => { const R = v.records.map(r => H.rect(r.x, r.z, Math.cos(r.ry), -Math.sin(r.ry), r.w, r.d)); let n = 0;
   for (let i = 0; i < R.length; i++) for (let j = i + 1; j < R.length; j++) if (H.overlap(R[i], R[j], 0)) n++; return n; };
 const all = Object.values(out).reduce((t, v) => t + hit(v), 0);
 T.ok('no two buildings overlap in any of the ' + Object.keys(out).length + ' villages', all === 0, all + ' pairs');
 const v0 = out['oasis/incense'], dup = Object.assign({}, v0, {records: v0.records.concat([Object.assign({}, v0.records[3], {id: 'dup'})])});
 T.neg('a building laid on another is caught', v => hit(v) === 0, dup, v0);
 // 5. the same village twice
 T.ok('the same village twice', H.hashOf(H.village(spec('oasis', 'incense'))) === H.hashOf(v0));}

// 6. the rows are added, nothing swapped (the jungle iziz row unchanged)
{const still = ks => ks.every(k => H.CULTURES[k]);
 T.ok('the rows are added: the ' + before.length + ' rows loaded before are all still there, the iziz row unchanged',
  still(before) && JSON.stringify(H.CULTURES.iziz) === izizBefore && ROWS.every(Boolean));
 T.neg('a row that is not loaded is caught', still, before.concat(['nonesuch']), before);}
T.done();
