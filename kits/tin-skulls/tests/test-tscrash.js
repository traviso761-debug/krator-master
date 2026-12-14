#!/usr/bin/env node
/* The Launch's crash and its wreckage field (kits/tin-skulls/src/88u-ts-crash-record.js) on tools/ktest.js.
   The inventory is the measured vehicle; every part lands in exactly one place and the tonnes balance; nose first at a slant
   (the owner, 2026-12-14): the bridge lies in the gouge and the engines end the field; the sections lie in the order of their
   distance from the nose; the terraces fall short; the shed hull panels lie along the path
   and their overhangs have head room; the kit's trail reads the model; the field is the same on every run; and negatives,
   each a fault the audit catches and its fix it passes. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
global.window = global;
load('core/rand/08-core-rand.js');
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
load('kits/tin-skulls/src/88p-ts-mod-record.js'); load('kits/tin-skulls/src/88q-ts-fixed-record.js');
load('kits/tin-skulls/src/88u-ts-crash-record.js');
const C = TSCRASH, F = C.FIELD, get = id => F.pieces.find(q => q.id === id);

/* the vehicle */
const kinds = {}; for (const p of C.PARTS) kinds[p.kind] = (kinds[p.kind] || 0) + 1;
T.ok('the inventory is the vehicle: skirt, plug, 7 bells, 256 bay plates, 16 stringer bands, every storey, 6 terraces, 4 shroud panels, the bridge, the pilot mast',
  kinds.skirt === 1 && kinds.plug === 1 && kinds.bell === 7 && kinds.plate === 256 && kinds.stringer === 16 && kinds.floor === 69 && kinds.terrace === 6 &&
  kinds.shroud === 4 && kinds.bridge === 1 && kinds.mast === 1, JSON.stringify(kinds));
T.ok('the body keeps 87\'s profile (r 116 at the throat, 58 at the top)', Math.abs(C.rB(88) - 116) < 1 && Math.abs(C.rB(600) - 58) < 1);
T.ok('the vehicle weighs between 1 and 3 million tonnes', C.MASS > 1e6 && C.MASS < 3e6, C.MASS + ' t');

/* the audit */
T.ok('every part lands in exactly one place and the tonnes balance (the audit is clean)', C.audit().length === 0, C.audit().join(' | '));
T.ok('the bridge lies in the gouge, in the nose, the gouge longer down the path than across (an oblique strike)',
  get('nose').parts.indexOf('bridge') >= 0 && get('nose').s >= 0 && get('nose').s < F.crater.long && F.crater.long > 1.5 * F.crater.r, JSON.stringify(F.crater));
T.ok('the engines end the field, upended, about 6 km from the gouge', get('engine-block').s === F.length && get('engine-block').parts.filter(p => /^(skirt|plug|bell)/.test(p)).length === 9 &&
  F.length > 5500 && F.length < 6600, F.length);
const order = C.SECTIONS.map(s => get(s.id === 'engine' ? 'engine-block' : s.id).s);
T.ok('the sections lie in the order of their distance from the nose (the further back, the less the strike stopped it)', order.every((s, i) => !i || s > order[i - 1]), order.join(','));
T.ok('the HQ section holds together and keeps most of its skin', get('hq').parts.filter(p => /^plate-/.test(p)).length > .8 * 16 * 5);
const panels = F.pieces.filter(q => q.kind === 'panel');
T.ok('shed hull panels lie all along the path, between the crater and the last body section',
  panels.length > 30 && panels.every(q => q.s > 0 && q.s < get('engine-block').s) && Math.max(...panels.map(q => q.s)) - Math.min(...panels.map(q => q.s)) > 2500, panels.length);
T.ok('some fall as vaults, some lean, some lie flat', ['vault', 'lean', 'flat'].every(r => panels.some(q => q.rest === r)));
T.ok('every overhang has head room (3 m or more) and a strip of shade at least 6 m wide', F.overhangs.length >= 10 &&
  F.overhangs.every(o => o.clear >= 3 && o.shadeW >= 6), F.overhangs.length);
T.ok('the air tore off the terraces and two shroud panels: they fall short of the gouge', F.pieces.filter(q => q.kind === 'terrace').length === 6 &&
  F.pieces.filter(q => q.zone === 'air').length === 8 && F.pieces.filter(q => q.zone === 'air').every(q => q.s < 0) && F.start < -1000, F.start);
T.ok('the kit\'s trail reads the model (the gouge at 0, the engines at the end, the Declaration Post out of sight of the water)',
  TSFIX.TRAIL.source === 'TSCRASH (88u)' && TSFIX.TRAIL.pieces.find(p => p.id === 'crater').s === 0 && TSFIX.TRAIL.pieces[TSFIX.TRAIL.pieces.length - 1].id === 'engines' &&
  TSFIX.check('declare').length === 0 && TSFIX.WRECK['tsw-crater'].craterR === F.crater.r && TSFIX.WRECK['tsw-crater'].craterLong === F.crater.long && TSFIX.WRECK['tsw-crater'].craterD === F.crater.depth, JSON.stringify(TSFIX.TRAIL.pieces.map(p => p.id + '@' + p.s)));

/* determinism */
const sig = JSON.stringify(F.pieces.map(q => [q.id, q.s, q.n, q.rest || '', q.t]));
const C2 = require(path.join(ROOT, 'kits/tin-skulls/src/88u-ts-crash-record.js'));
T.ok('the field is the same on every load', JSON.stringify(C2.FIELD.pieces.map(q => [q.id, q.s, q.n, q.rest || '', q.t])) === sig);

/* negatives: the audit catches a lost part and a part placed twice' worth of mass */
T.neg('a part the field forgot is caught', run => run().length === 0, () => { const h = C.FIELD.home.bridge; delete C.FIELD.home.bridge; const o = C.audit(); C.FIELD.home.bridge = h; return o; }, () => C.audit());
T.neg('a piece carrying tonnes it has no part for is caught', run => run().length === 0, () => { const q = get('hq'); q.t += 500; const o = C.audit(); q.t -= 500; return o; }, () => C.audit());
T.done();
