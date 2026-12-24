#!/usr/bin/env node
/* The lake pirates' skiff posts (LPCOVE.post, 88u-hl-lp-cove.js, on core/camp's KCAMP.outlawCamp): PLAN-LAKE-REAVERS.md
   and PLAN-BARGEWRECKERS.md, the posts drawn. Over 500 worlds each post of each faction camps its band (8-16) out of sight
   of the lane behind its spit, its pieces clear of each other, its skiff berthed afloat, its cache holding its goods in its
   own containers; the posts are deterministic; each negative (a tent in sight, two pieces on one spot, a short cache, a
   berth ashore) fails on its fault and passes on its fix. On tools/ktest.js. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.resolve(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
global.window = global;
load('core/rand/08-core-rand.js');
load('core/space/20-core-space.js');
fs.readdirSync(path.join(ROOT, 'core', 'camp')).filter(f => /^\d\d-camp-.*\.js$/.test(f)).sort().forEach(f => load('core/camp/' + f));
load('core/camp/pirates/54-camp-lake-pirates.js');
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.NBHULK = require(path.join(ROOT, 'kits', 'north-basin', 'src', '40-nb-hulk-record.js'));
const X = f => require(path.join(ROOT, 'kits', 'highlands', 'extra', f));
global.HLFR_MOD = X('88p-hl-fr-mod-record.js');
global.HLFRPLAN = X('88q-hl-fr-mod-plan.js');
global.LPPLAN = X('88q-hl-lp-plan.js');
global.LPPIECE = X('88s-hl-lp-pieces.js');
global.LRMOD = X('88p-hl-lr-mod-record.js');
global.BWMOD = X('88p-hl-bw-mod-record.js');
const C = X('88u-hl-lp-cove.js');

const clean = Q => C.auditPost(Q).length === 0;
for (const f of ['PF-07', 'PF-08']) for (const i of [0, 1]) {
  let bad = '', n0 = 99, n1 = 0;
  for (let w = 0; w < 500; w++) {
    const Q = C.post(f, i, { world: w }), a = C.auditPost(Q);
    if (a.length && !bad) bad = 'world ' + w + ': ' + a.join('; ');
    if (Q.census) { n0 = Math.min(n0, Q.census.people.length); n1 = Math.max(n1, Q.census.people.length); }
  }
  T.ok(f + ' post ' + i + ': every post over 500 worlds is sound (band ' + n0 + '-' + n1 + ')' + (bad ? ': ' + bad : ''), !bad && n0 >= 8 && n1 <= 16);
}
T.ok('a post is deterministic', JSON.stringify(C.post('PF-08', 1, { world: 7 }).items) === JSON.stringify(C.post('PF-08', 1, { world: 7 }).items));
T.ok('every Reaver post keeps a ward-post on its skerry', [0, 1].every(i => C.post('PF-07', i, { world: 3 }).items.some(it => it.key === 'lr_wardpost')));

const base = () => C.post('PF-07', 0, { world: 4 });
const tent = Q => Q.items.find(it => /post_tent$/.test(it.rec));
T.neg('a tent pitched in sight of the lane is caught', clean,
  (() => { const Q = base(); tent(Q).z = Q.spit.z + Q.spit.d; return Q; })(), base());
T.neg('two pieces on one spot are caught', clean,
  (() => { const Q = base(), t = Q.items.filter(it => /post_tent$/.test(it.rec)); t[1].x = t[0].x; t[1].z = t[0].z; return Q; })(), base());
T.neg('a cache short of its goods is caught', clean,
  (() => { const Q = base(); Q.goods = Q.goods.map(g => Object.assign({}, g, { kg: g.kg * 3 })); return Q; })(), base());
T.neg('a berth drawn ashore is caught', clean,
  (() => { const Q = base(), b = Q.items.find(it => /post_berth$/.test(it.rec)); b.z = -40; b.x = 160; return Q; })(), base());
T.done();
