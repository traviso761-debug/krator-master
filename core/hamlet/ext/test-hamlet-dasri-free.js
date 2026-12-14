// node core/hamlet/ext/test-hamlet-dasri-free.js: the Free Dasri row (ext/29) lays Starfall, Horsewell and Saltcross from the
// Dust-Devils kit's defs (boxes at DDVFIX.PIECES' footprints) and the Dasri kit's village pieces (the manifest's boxes); the
// three villages are about 450 people each (lore/PLAN-DASRI-SPLIT.md section 4). Each check has a negative.
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..'), ctx = {console, Math}; ctx.globalThis = ctx; vm.createContext(ctx);
const load = f => vm.runInContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), ctx, {filename: f});
load('core/rand/08-core-rand.js');
fs.readdirSync(path.join(ROOT, 'core', 'hamlet')).filter(f => /^\d\d-hamlet-.*\.js$/.test(f)).sort().forEach(f => load('core/hamlet/' + f));
load('core/space/20-core-space.js'); load('core/city/33-city-strategies.js');
const before = Object.keys(ctx.KHAMLET.CULTURES).sort();
load('core/hamlet/ext/29-hamlet-dasri-free.js');
load('kits/dust-devils/src/30-ddv-record.js');
const H = ctx.KHAMLET, row = H.CULTURES.dasri_free, F = vm.runInContext('DDVFIX', ctx);
const MAN = JSON.parse(fs.readFileSync(path.join(ROOT, 'kits', 'kits-manifest.json'), 'utf8').replace(/^﻿/, '')).kits.dasri.pieces;
const keys = r => [r.religious, r.civic, r.general, r.food, r.warehouse].concat(...Object.values(r.houses).filter(Array.isArray).map(a => a.map(h => h[0])))
  .concat(...Object.values(r.works).map(a => a.map(w => w.key)));
const VILLAGES = {starfall: 'saltpeter', horsewell: 'ranch', saltcross: 'salt'};
const spec = (id, o) => Object.assign({id, world: 29, culture: 'dasri_free', focus: VILLAGES[id], site: {x: 0, z: 0}, link: {x: 400, z: 0},
  resource: {x: -150, z: 80}, dims: H.DSF.dims}, o || {});

// 1. every key is a kit piece at its box: a ddv- key at DDVFIX's footprint, a ds_vil key at the manifest's
{const off = r => keys(r).filter(k => { const b = (r.pending || {})[k] || (r.boxes || {})[k];
   if (!b) return true;
   if (/^ddv-/.test(k)) { const p = F.PIECES[k.slice(4)]; return !p || p.w !== b.w || p.d !== b.d || p.h !== b.h; }
   return !MAN[k] || MAN[k].w !== b.w || MAN[k].d !== b.d; });
 T.ok('every key of the row is a kit piece at its box (' + new Set(keys(row)).size + ' keys)', off(row).length === 0, off(row).join(', '));
 T.neg('a key no kit has is caught', r => off(r).length === 0, Object.assign({}, row, {general: 'ddv-nonesuch'}), row);
 const wrong = Object.assign({}, row, {pending: Object.assign({}, row.pending, {'ddv-remuda': {w: 20, d: 20, h: 2}})});
 T.neg('a box that drifted from the kit is caught', r => off(r).length === 0, wrong, row);}

// 2. the three villages, no error, nothing pending with the row's dims
const V = {}; Object.keys(VILLAGES).forEach(id => { V[id] = H.village(spec(id)); });
{const good = v => !v.error && v.records.length > 10 && v.records.every(r => !r.pending);
 T.ok('Starfall (saltpeter), Horsewell (ranch) and Saltcross (salt): no error, nothing pending',
  Object.values(V).every(good), Object.entries(V).filter(e => !good(e[1])).map(e => e[0] + ': ' + (e[1].error || 'pending')).join('; '));
 const manOnly = k => MAN[k] ? {w: MAN[k].w, d: MAN[k].d, h: MAN[k].h} : null;
 T.neg('a host with only the manifest leaves the Dust-Devils keys pending', good, H.village(spec('horsewell', {dims: manOnly})), V.horsewell);}

// 3. about 450 people each (420-480), the head in a black tent, most in wickiups
{const C = id => V[id].census, band = c => c.pop >= 420 && c.pop <= 480;
 const n = (v, k) => v.records.filter(r => r.key === k).length;
 T.ok('the people: ' + Object.keys(V).map(id => id + ' ' + C(id).pop).join(', '), Object.keys(V).every(id => band(C(id))));
 T.neg('a village capped at 200 is out of the band', band, H.village(spec('starfall', {popMax: 200})).census, C('starfall'));
 const camp = v => n(v, 'ddv-wickiup') > n(v, 'ddv-blacktent') && n(v, 'ddv-blacktent') >= 1 && v.records.some(r => r.head && r.key === 'ddv-blacktent');
 T.ok('a camp, not a town: more wickiups than black tents, the head in a black tent (' +
   Object.keys(V).map(id => id + ' ' + n(V[id], 'ddv-wickiup') + '/' + n(V[id], 'ddv-blacktent')).join(', ') + ')', Object.values(V).every(camp));
 const noHead = Object.assign({}, V.saltcross, {records: V.saltcross.records.filter(r => !r.head)});
 T.neg('a village with no head\'s tent is caught', camp, noHead, V.saltcross);
 // the works: Horsewell's corrals, Saltcross's salt sheds, Starfall's leaching shades
 const works = {horsewell: 'ddv-remuda', saltcross: 'ds_vil_salt_shed', starfall: 'ddv-ramada'};
 const has = (v, k) => v.census.works.some(w => w.key === k && w.n >= 1);
 T.ok('each village works its focus: ' + Object.entries(works).map(e => e[0] + ' ' + e[1]).join(', '), Object.entries(works).every(e => has(V[e[0]], e[1])));
 T.neg('a salt village has no corral among its works', v => has(v, 'ddv-remuda'), V.saltcross, V.horsewell);}

// 4. no two footprints overlap
{const hit = v => { const R = v.records.map(r => H.rect(r.x, r.z, Math.cos(r.ry), -Math.sin(r.ry), r.w, r.d)); let n = 0;
   for (let i = 0; i < R.length; i++) for (let j = i + 1; j < R.length; j++) if (H.overlap(R[i], R[j], 0)) n++; return n; };
 T.ok('no two footprints overlap (' + Object.keys(V).map(id => id + ' ' + V[id].records.length).join(', ') + ' buildings)', Object.values(V).every(v => hit(v) === 0));
 const dup = Object.assign({}, V.starfall, {records: V.starfall.records.concat([Object.assign({}, V.starfall.records[3], {id: 'dup'})])});
 T.neg('a building laid on another is caught', v => hit(v) === 0, dup, V.starfall);}

// 5. the same village twice; the row is added, not swapped
T.ok('the same village twice', H.hashOf(H.village(spec('saltcross'))) === H.hashOf(V.saltcross));
{const still = ks => ks.every(k => H.CULTURES[k]);
 T.ok('the row is added: the ' + before.length + ' rows loaded before it are all still there', still(before) && !!H.CULTURES.dasri_free);
 T.neg('a row that is not loaded is caught', still, before.concat(['nonesuch']), before);}
T.done();
