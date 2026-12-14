// node core/hamlet/ext/test-hamlet-desert-villages.js: the scoped desert villages W1-W8 (ext/29v; lore/PLAN-DASRI-SPLIT.md
// section 4, V1-V2): each lays with its people, past 500 as quarters side by side that do not touch, every key a kit piece
// (the manifest's) or named pending; the Izani-Dasri row's four new foci lay their works. Each check has a negative.
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..'), ctx = {console, Math}; ctx.globalThis = ctx; vm.createContext(ctx);
const load = f => vm.runInContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), ctx, {filename: f});
load('core/rand/08-core-rand.js');
fs.readdirSync(path.join(ROOT, 'core', 'hamlet')).filter(f => /^\d\d-hamlet-.*\.js$/.test(f)).sort().forEach(f => load('core/hamlet/' + f));
load('core/space/20-core-space.js'); load('core/city/33-city-strategies.js');
['24-hamlet-dasri.js', '25-hamlet-iziz-desert.js', '29-hamlet-dasri-free.js'].forEach(f => load('core/hamlet/ext/' + f));
const before = Object.keys(ctx.KHAMLET.CULTURES).sort();
load('core/hamlet/ext/29v-hamlet-desert-villages.js');
const H = ctx.KHAMLET, DSV = H.DSV, row = H.CULTURES.izani_dasri;
const MAN = JSON.parse(fs.readFileSync(path.join(ROOT, 'kits', 'kits-manifest.json'), 'utf8').replace(/^﻿/, '')).kits;
const man = k => { for (const kid of ['dasri', 'iziz-vernacular']) { const p = MAN[kid].pieces[k]; if (p) return {w: p.w, d: p.d, h: p.h}; } return null; };
const dims = k => man(k) || H.DSF.dims(k) || (row.pending[k] ? {w: row.pending[k].w, d: row.pending[k].d, h: row.pending[k].h} : null);
const keys = r => [r.religious, r.civic, r.general, r.food, r.warehouse].concat(...Object.values(r.houses).filter(Array.isArray).map(a => a.map(h => h[0])))
  .concat(...Object.values(r.works).map(a => a.map(w => w.key)));
const IDS = Object.keys(DSV.VILLAGES).filter(k => !DSV.VILLAGES[k].laidBy);

// 1. the Izani-Dasri row: every key the manifest's at its box, or pending and named for what it is
{const off = r => keys(r).filter(k => r.pending[k] ? !r.pending[k].what || man(k) : !man(k) || !r.boxes[k] || man(k).w !== r.boxes[k].w || man(k).d !== r.boxes[k].d);
 T.ok('every Izani-Dasri key is a kit piece at the manifest\'s box or named pending (' + new Set(keys(row)).size + ' keys, ' + Object.keys(row.pending).length + ' pending)',
   off(row).length === 0, off(row).join(', '));
 T.neg('a pending piece with no word for what it is is caught', r => off(r).length === 0,
   Object.assign({}, row, {pending: Object.assign({}, row.pending, {izd_stud: {w: 34, d: 26, h: 5}})}), row);}

// 2. every village lays, its people within 3% of the plan's number, nothing pending with dims
const L = {}; IDS.forEach(k => { L[k] = DSV.lay(k, {world: 31, dims}); });
{const good = (v, k) => !v.error && v.records.length > 10 && v.records.every(r => !r.pending) && Math.abs(v.pop - DSV.VILLAGES[k].pop) <= 0.03 * DSV.VILLAGES[k].pop;
 T.ok('the seven villages lay with their people: ' + IDS.map(k => L[k].name + ' ' + L[k].pop + '/' + DSV.VILLAGES[k].pop).join(', '),
   IDS.every(k => good(L[k], k)), IDS.filter(k => !good(L[k], k)).map(k => k + ': ' + (L[k].error || L[k].pop)).join('; '));
 T.neg('a village laid short of its people is caught', v => good(v, 'W8'), Object.assign({}, L.W8, {pop: 1200}), L.W8);
 T.ok('the big ones are quarters: Riceford 3, Wagonhold 3, Mulberry 5; Horsewell two camps, Starfall and Saltcross one',
   L.W4.quarters.length === 3 && L.W6.quarters.length === 3 && L.W8.quarters.length === 5 && L.W2.quarters.length === 2 && ['W1', 'W3'].every(k => L[k].quarters.length === 1));
 T.ok('Windrock is walled, the others are not', L.W5.walled && IDS.filter(k => k !== 'W5').every(k => !L[k].walled));}

// 3. no two footprints overlap within a village, across its quarters too
{const hit = v => { const R = v.records.map(r => H.rect(r.x, r.z, Math.cos(r.ry), -Math.sin(r.ry), r.w, r.d)); let n = 0;
   for (let i = 0; i < R.length; i++) for (let j = i + 1; j < R.length; j++) if (H.overlap(R[i], R[j], 0)) n++; return n; };
 T.ok('no two footprints overlap (' + IDS.map(k => L[k].id + ' ' + L[k].records.length).join(', ') + ')', IDS.every(k => hit(L[k]) === 0),
   IDS.map(k => k + ' ' + hit(L[k])).join(', '));
 const close = DSV.lay('W8', {world: 31, dims, gap: -400});
 T.neg('quarters laid on each other are caught', v => hit(v) === 0, close, L.W8);}

// 4. the new foci lay their works: Riceford's paddies, Mulberry's grove, sheds and stud, Wagonhold's serai and toll gate
{const n = (v, k) => v.records.filter(r => r.key === k).length;
 const want = {W4: ['izd_paddy'], W8: ['izd_mulberry', 'izd_silk_shed', 'izd_stud', 'izd_paddy'], W6: ['ds_jabal_caravanserai', 'izd_toll']};
 const allWorks = L2 => Object.entries(want).every(e => e[1].every(k => n(L2[e[0]], k) >= 1));
 T.ok('the works: ' + Object.entries(want).map(e => L[e[0]].name + ' ' + e[1].map(k => k + ' ' + n(L[e[0]], k)).join(' ')).join('; '), allWorks(L));
 T.neg('a Mulberry with no stud quarter is caught', allWorks, Object.assign({}, L, {W8: Object.assign({}, L.W8, {records: L.W8.records.filter(r => r.key !== 'izd_stud')})}), L);}

// 5. Hullfall (W9): laid by kits/hullfall, so DSV gives its census: about 700 in two quarters, the forges and cutting grounds
{const W9 = DSV.lay('W9', {world: 31, dims}), H9 = W9.quarters.map(q => q.census);
 const near = v => !!v.laidBy && v.records.length === 0 && Math.abs(v.pop - 700) <= 21;
 T.ok('Hullfall: ' + W9.pop + ' people in ' + W9.quarters.length + ' quarters, laid by ' + W9.laidBy.split(':')[0] + ' (' +
   H9.map(c => c.works.map(w => w.key + ' ' + w.n).join(' ')).join('; ') + ')', near(W9) && H9.every(c => c.works.some(w => w.key === 'hlf-forge' && w.n >= 1)));
 T.neg('a Hullfall short of its people is caught', near, Object.assign({}, W9, {pop: 450}), W9);}

// 6. the same village twice; the rows added, not swapped
T.ok('the same village twice', JSON.stringify(DSV.lay('W6', {world: 31, dims}).records.map(H.hashOf ? r => [r.id, r.x.toFixed(3), r.z.toFixed(3)] : r => r.id))
  === JSON.stringify(L.W6.records.map(r => [r.id, r.x.toFixed(3), r.z.toFixed(3)])));
{const still = ks => ks.every(k => H.CULTURES[k]);
 T.ok('the row is added: the ' + before.length + ' rows loaded before it are all still there', still(before) && !!H.CULTURES.izani_dasri);
 T.neg('a row that is not loaded is caught', still, before.concat(['nonesuch']), before);}
T.done();
