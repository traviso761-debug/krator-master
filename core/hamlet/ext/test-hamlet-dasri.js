// node core/hamlet/ext/test-hamlet-dasri.js: the Dasri row (ext/24) makes villages from the Dasri kit's own keys, every one in
// kits/kits-manifest.json at the box the row declares; its own `incense` focus lays a resin village. Each check has a negative.
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..'), ctx = {console, Math}; ctx.globalThis = ctx; vm.createContext(ctx);
const load = f => vm.runInContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), ctx, {filename: f});
load('core/rand/08-core-rand.js');
fs.readdirSync(path.join(ROOT, 'core', 'hamlet')).filter(f => /^\d\d-hamlet-.*\.js$/.test(f)).sort().forEach(f => load('core/hamlet/' + f));
load('core/space/20-core-space.js'); load('core/city/33-city-strategies.js');
const before = Object.keys(ctx.KHAMLET.CULTURES).sort();
load('core/hamlet/ext/24-hamlet-dasri.js');
const H = ctx.KHAMLET, row = H.CULTURES.dasri;
const MAN = JSON.parse(fs.readFileSync(path.join(ROOT, 'kits', 'kits-manifest.json'), 'utf8').replace(/^﻿/, '')).kits.dasri.pieces;
const dims = k => MAN[k] ? {w: MAN[k].w, d: MAN[k].d, h: MAN[k].h} : null;
const keys = r => [r.religious, r.civic, r.general, r.food, r.warehouse].concat(...Object.values(r.houses).filter(Array.isArray).map(a => a.map(h => h[0])))
  .concat(...Object.values(r.works).map(a => a.map(w => w.key)));
const spec = (focus, o) => Object.assign({id: 'dasri-' + focus, world: 23, culture: 'dasri', focus, site: {x: 0, z: 0}, link: {x: 400, z: 0},
  resource: {x: -150, z: 80}, dims}, o || {});

// 1. every key is the kit's, at the manifest's box
{const off = r => keys(r).filter(k => !MAN[k] || !r.boxes[k] || MAN[k].w !== r.boxes[k].w || MAN[k].d !== r.boxes[k].d);
 T.ok('every key of the row is a Dasri kit piece at the manifest\'s box (' + new Set(keys(row)).size + ' keys)', off(row).length === 0, off(row).join(', '));
 T.neg('a key the kit lacks is caught', r => off(r).length === 0, Object.assign({}, row, {civic: 'ds_vil_nonesuch'}), row);}

// 2. the four foci lay villages
{const V = {}; ['farming', 'ranch', 'salt', 'incense'].forEach(f => { V[f] = H.village(spec(f)); });
 const good = v => !v.error && v.records.length > 10 && v.records.every(r => !r.pending);
 T.ok('a farming, a ranch, a salt and an incense village, no error, nothing pending',
  Object.values(V).every(good), Object.entries(V).filter(e => !good(e[1])).map(e => e[0] + ': ' + (e[1].error || 'pending')).join('; '));
 T.neg('a village of a culture with no row is caught', good, H.village(spec('incense', {culture: 'nonesuch'})), V.incense);
 // 3. the incense village: about 330 people, its works the sorting floors, the stores, the carriers and the well
 const C = V.incense.census, wk = Object.fromEntries(C.works.map(w => [w.key, w.n]));
 const band = c => c.pop >= 280 && c.pop <= 380 && c.focusJobs === 130;
 T.ok('the incense village: ' + C.pop + ' people in ' + C.households + ' households, ' + C.focusJobs + ' at the resin (' + JSON.stringify(wk) + ')',
  band(C) && wk.ds_vil_shade_loggia >= 3 && wk.ds_vil_granary >= 1 && wk.ds_vil_compound >= 2 && wk.ds_vil_saqiya_well >= 1);
 T.neg('a village capped at 120 people is not the incense village', band, H.village(spec('incense', {popMax: 120})).census, C);
 // 4. no two footprints overlap
 const hit = v => { const R = v.records.map(r => H.rect(r.x, r.z, Math.cos(r.ry), -Math.sin(r.ry), r.w, r.d)); let n = 0;
   for (let i = 0; i < R.length; i++) for (let j = i + 1; j < R.length; j++) if (H.overlap(R[i], R[j], 0)) n++; return n; };
 T.ok('no two of the incense village\'s ' + V.incense.records.length + ' buildings overlap', hit(V.incense) === 0, hit(V.incense) + ' pairs');
 const dup = Object.assign({}, V.incense, {records: V.incense.records.concat([Object.assign({}, V.incense.records[3], {id: 'dup'})])});
 T.neg('a building laid on another is caught', v => hit(v) === 0, dup, V.incense);
 // 5. the same village twice
 T.ok('the same village twice', H.hashOf(H.village(spec('incense'))) === H.hashOf(V.incense));}

// 6. the row is added, not swapped
{const still = ks => ks.every(k => H.CULTURES[k]);
 T.ok('the row is added: the ' + before.length + ' rows loaded before it are all still there', still(before) && !!H.CULTURES.dasri);
 T.neg('a row that is not loaded is caught', still, before.concat(['nonesuch']), before);}
T.done();
