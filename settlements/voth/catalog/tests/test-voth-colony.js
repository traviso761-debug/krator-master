#!/usr/bin/env node
/* Voth Throne colonies (VCMOD), the record: settlements/voth/catalog/PLAN-COLONY.md step VC0, on tools/ktest.js.
   Every rule holds over 10,000 seeds a wealth (options drawn from the seed) and over every occupant, zone, ground and state
   given explicitly; the guard rate on plantation houses sits in each zone's band (one in three on the wet flank, one in two
   on the contested savanna and cloud belt); horns only on middle and rich houses of blend 0.4 and over; no salvage away from a
   harbour; slave lines always in a stockade under a tower; records are deterministic and order-free; the record file is
   [G data]; and each negative fails on its fault and passes on its fix. */
'use strict';
const fs = require('fs');
const path = require('path');
const T = require('../../../../tools/ktest.js')(__filename);
const ROOT = path.resolve(__dirname, '..', '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const REC = path.join(__dirname, '..', 'mod', 'voth-colony-mod-record.js');
const M = require(REC);

const N = 10000, WEALTHS = ['poor', 'middle', 'rich'];

/* 0. [G data]: no three.js, no DOM in the record */
{
  const src = fs.readFileSync(REC, 'utf8').replace(/\/\*[\s\S]*?\*\//g, '');
  const hits = [/\bTHREE\./, /\bdocument\./, /\bwindow\./, /getImageData/, /Math\.random/].filter(re => re.test(src)).map(String);
  T.ok('the record is [G data] (no THREE, DOM or Math.random)', hits.length === 0, hits.join(','));
}

/* 1. every rule over 10,000 seeds a wealth, options from the seed */
const guard = {}, plant = {};
for (const wealth of WEALTHS) {
  let bad = 0, first = '', maxT = 0;
  const sigs = new Set(), frames = {}, parts = new Set();
  for (let i = 0; i < N; i++) {
    const H = M.house({ wealth, seed: 50000 + i });
    const e = M.validate(H);
    if (e.length) { bad++; if (!first) first = 'seed ' + (50000 + i) + ': ' + e.join('; '); }
    if (i < 1000) sigs.add(M.signature(H));
    frames[H.frame.kind] = (frames[H.frame.kind] || 0) + 1;
    for (const k in H.slots) parts.add(H.slots[k]);
    if (H.frame.kind !== 'lines' && H.tris > maxT) maxT = H.tris;
    if (H.style.plantation) {
      plant[H.style.zone] = (plant[H.style.zone] || 0) + 1;
      if (H.style.guard !== 'none') guard[H.style.zone] = (guard[H.style.zone] || 0) + 1;
    }
  }
  console.log(`  ${wealth}: frames ${JSON.stringify(frames)}; ${sigs.size}/1000 distinct; ${parts.size} parts used; tris max ${maxT} (cap ${M.CAP[wealth]})`);
  T.ok(`${wealth}: every house keeps every rule (${N} seeds)`, bad === 0, first);
  T.ok(`${wealth}: high variety (over 90% of 1000 seeds distinct)`, sigs.size > 900, sigs.size);
  T.ok(`${wealth}: every frame its wealth allows is drawn`, M.FRAMES.filter(f => M.FRAME_WEALTH[f].indexOf(wealth) >= 0).every(f => frames[f] > 0), JSON.stringify(frames));
}

/* 2. the guard rate on plantation houses, by zone: the owner's one in three (one in four on the isles), one in two contested */
const BANDS = { wet: [0.30, 0.36], isle: [0.22, 0.28], savanna: [0.45, 0.55], cloud: [0.45, 0.55] };
const inBand = (zone, g) => g >= BANDS[zone][0] && g <= BANDS[zone][1];
for (const zone of M.ZONES) {
  const g = (guard[zone] || 0) / plant[zone];
  console.log(`  guarded plantations, ${zone}: ${g.toFixed(3)} of ${plant[zone]}`);
  T.ok(`${zone}: guard rate in ${BANDS[zone].join(' to ')}`, inBand(zone, g), g);
}

/* 3. every occupant, zone, ground and state given explicitly, near and away from a harbour */
{
  let bad = 0, first = '', n = 0;
  for (const wealth of WEALTHS) for (const occupant of M.OCCUPANTS) {
    if (M.OCC_WEALTH[occupant].indexOf(wealth) < 0) continue;
    for (const zone of M.ZONES) for (const ground of M.GROUNDS) for (const state of M.STATES) for (const harbour of [true, false])
      for (let i = 0; i < 3; i++) {
        const o = { wealth, seed: 7000 + n, occupant, zone, ground, state, harbour, blend: (n % 11) / 10 };
        if (occupant === 'labourer') o.labour = M.LABOURS[n % 3];
        const H = M.house(o);
        n++;
        const e = M.validate(H);
        if (e.length) { bad++; if (!first) first = [wealth, occupant, zone, ground, state, harbour, H.seed].join('/') + ': ' + e.join('; '); }
        const S = H.style;
        if (S.occupant !== occupant || S.zone !== zone || S.ground !== ground || S.harbour !== harbour) { bad++; first = first || 'options not kept: ' + M.signature(H); }
        const want = S.plantation || state === 'abandoned' ? state : 'working';
        if (S.state !== want) { bad++; first = first || 'state not kept: ' + state + ' -> ' + S.state; }
      }
  }
  T.ok(`every rule over ${n} houses with every occupant, zone, ground and state given`, bad === 0, first);
}

/* 4. horns are a borrowed prestige form: middle and rich, blend 0.4 and over; more Islander, more horns */
{
  let hi = 0, lo = 0, poorHorn = 0;
  for (let i = 0; i < 2000; i++) {
    const a = M.house({ wealth: 'middle', seed: 300 + i, occupant: 'colonist', zone: 'wet', blend: 0.9 });
    const b = M.house({ wealth: 'middle', seed: 300 + i, occupant: 'colonist', zone: 'wet', blend: 0.3 });
    const c = M.house({ wealth: 'poor', seed: 300 + i, blend: 1 });
    for (const k in a.slots) if (M.PARTS[a.slots[k]].horn) hi++;
    for (const k in b.slots) if (M.PARTS[b.slots[k]].horn) lo++;
    for (const k in c.slots) if (M.PARTS[c.slots[k]].horn) poorHorn++;
  }
  T.ok('a blend 0.9 house carries horns, a blend 0.3 house none', hi > 1000 && lo === 0, hi + ' vs ' + lo);
  T.ok('no horns on a poor house even at blend 1', poorHorn === 0, poorHorn);
}

/* 5. the zones move the materials: grass, not palm, on the savanna and in the cloud belt; short spans and closed walls up high */
{
  let palmDry = 0, longCloud = 0, matCloud = 0, coralIsle = 0, isle = 0;
  for (let i = 0; i < 3000; i++) {
    const w = WEALTHS[i % 3];
    const s = M.house({ wealth: w, seed: 11000 + i, zone: i % 2 ? 'savanna' : 'cloud' });
    for (const c of s.frame.cells) {
      if (s.slots[c.id + '.roof'] === 'r_palm') palmDry++;
      if (s.style.zone === 'cloud' && c.span > 3.6) longCloud++;
      if (s.style.zone === 'cloud' && ['uw_mat', 'uw_bamboo', 'uw_shutter'].indexOf(s.slots[c.id + '.upper']) >= 0) matCloud++;
    }
    const h = M.house({ wealth: w, seed: 11000 + i, zone: 'isle' });
    isle++; if (h.style.ground === 'coral') coralIsle++;
  }
  T.ok('no palm thatch on the savanna or in the cloud belt', palmDry === 0, palmDry);
  T.ok('no span over 3.6 m and no mat, bamboo or shutter walls in the cloud belt', longCloud === 0 && matCloud === 0, longCloud + ', ' + matCloud);
  T.ok('the isles build mostly in coral (over half)', coralIsle / isle > 0.5, coralIsle / isle);
}

/* 6. no ship salvage away from a harbour */
{
  let found = 0;
  for (let i = 0; i < 3000; i++) {
    const H = M.house({ wealth: WEALTHS[i % 3], seed: 13000 + i, harbour: false, zone: 'wet' });
    for (const k in H.slots) if (M.PARTS[H.slots[k]].salvage) found++;
  }
  T.ok('no salvage on 3000 houses away from a harbour', found === 0, found);
}

/* 7. the lines: slave lines in a stockade under a tower; the bay count is honoured */
{
  let bad = 0, first = '';
  for (let i = 0; i < 600; i++) {
    const labour = M.LABOURS[i % 3], bays = 4 + (i % 5);
    const H = M.house({ wealth: 'poor', seed: 15000 + i, occupant: 'labourer', labour, bays });
    const ok2 = H.frame.kind === 'lines' && H.frame.cells.length === bays &&
      (labour !== 'slave' || (H.slots['yard.S.0'] === 'y_stockade' && Object.values(H.slots).indexOf('an_watchtower') >= 0));
    if (!ok2) { bad++; if (!first) first = labour + '/' + bays + ': ' + M.signature(H); }
  }
  T.ok('600 lines keep their bays, slave lines their stockade and tower', bad === 0, first);
}

/* 8. deterministic, an edit moves only its slot, and the options reach the signature and the key */
{
  const o = { wealth: 'rich', seed: 4242, occupant: 'planter', zone: 'wet', ground: 'tuff', blend: 0.7, state: 'working', crop: 'ranj' };
  const a = M.house(o), b = M.house(o);
  T.ok('the same options draw the same house', M.signature(a) === M.signature(b));
  const ed = M.edit(a, { slot: 'dress.0', part: 'dr_jars' });
  const moved = Object.keys(a.slots).filter(k => k !== 'dress.0' && a.slots[k] !== ed.slots[k]);
  T.ok('an edit by slot id moves no other slot', moved.length === 0, moved.join(','));
  const c = M.house(Object.assign({}, o, { state: 'converted', crop: 'coffee' }));
  T.ok('the state and crop reach the signature and the key', M.signature(c) !== M.signature(a) && M.keyOf(c) !== M.keyOf(a));
  T.ok('a converted plantation dries coffee, not Ranj', Object.values(c.slots).indexOf('an_dryingFloor') >= 0 && Object.values(c.slots).indexOf('an_resinShed') < 0);
  const d = M.house(Object.assign({}, o, { state: 'abandoned' }));
  T.ok('an abandoned house has fallen roofs and empty doorways', Object.values(d.slots).indexOf('r_fallen') >= 0 && Object.values(d.slots).indexOf('d_gone') >= 0);
}

/* 9. negatives: each check fails on its fault and passes on its fix */
const rule = name => H => M.RULES[name](H).length === 0;
const clone = H => JSON.parse(JSON.stringify(H));
const bahay = (() => { for (let s = 1; ; s++) { const H = M.house({ wealth: 'middle', seed: s, occupant: 'colonist', zone: 'wet', blend: 0.8, state: 'working' }); if (H.frame.kind === 'bahay' && H.style.guard === 'none') return H; } })();
{
  const fault = clone(bahay), fix = clone(bahay);
  fault.frame.cells[0].span = 5.4;
  T.neg('a 5.4 m span is caught', rule('no roofed span over 4.8 m, 3.6 m in the cloud belt'), fault, fix);
}
{
  const fault = clone(bahay), fix = clone(bahay);
  fault.frame.cells[0].pitch = 3;
  T.neg('a flat roof on a bahay is caught', rule('no flat roofs; pitch within the zone band'), fault, fix);
}
{
  const poor = M.house({ wealth: 'poor', seed: 21, occupant: 'colonist', zone: 'wet', state: 'working' });
  const c0 = poor.frame.cells[0].id;
  const fault = clone(poor), fix = clone(poor);
  fault.slots[c0 + '.roof'] = 'r_horned';
  T.neg('a horned roof on a poor house is caught', rule('horns on middle and rich houses of blend 0.4 and over; prestige parts on the rich'), fault, fix);
}
{
  const lines = M.house({ wealth: 'poor', seed: 33, occupant: 'labourer', labour: 'slave', bays: 6 });
  const fault = clone(lines), fix = clone(lines);
  fault.slots['yard.S.0'] = 'y_bamboo';
  T.neg('slave lines without a stockade are caught', rule('slave lines in a stockade with a tower in sight'), fault, fix);
}
{
  const fault = clone(bahay), fix = clone(bahay);
  fault.style.state = 'converted'; fault.style.crop = 'ranj';
  T.neg('a converted plantation still on Ranj is caught', rule('the crop decides the works'), fault, fix);
}
{
  const ab = M.house({ wealth: 'middle', seed: 44, occupant: 'colonist', zone: 'wet', state: 'abandoned' });
  const door = Object.keys(ab.slots).find(k => ab.slots[k] === 'd_gone');
  const fault = clone(ab), fix = clone(ab);
  fault.slots[door] = 'd_plank';
  T.neg('a door left on an abandoned house is caught', rule('the state shows'), fault, fix);
}
{
  const g = M.house({ wealth: 'middle', seed: 55, occupant: 'overseer', zone: 'savanna', state: 'working' });
  const fault = clone(g), fix = clone(g);
  const c = fault.frame.cells.find(x => x.use !== 'tower' && x.lower > 0) || fault.frame.cells[0];
  fault.slots[c.id + '.S.g1'] = 'gw_grille';
  fault.frame.edges[c.id].S.free = Math.max(fault.frame.edges[c.id].S.free, 4);
  T.neg('a low window on a guarded house is caught', rule('no opening under 2 m on a guarded house but the barred door'), fault, fix);
}
T.neg('a guard rate off its band is caught', g => inBand('wet', g), 0.45, 0.33);

/* the four civic plans (VC3): each in every zone and state keeps every rule, under the civic cap */
{
  const bad = [], tris = {};
  for (const cv of M.CIVIC) for (const z of M.ZONES) for (let s = 1; s <= 250; s++) for (const st of [null, 'abandoned']) {
    const H = M.house({ id: 'cv', wealth: 'rich', seed: s * 7919 + 3, civic: cv, zone: z, state: st });
    tris[cv] = Math.max(tris[cv] || 0, H.tris);
    if (H.frame.kind !== cv) bad.push(cv + ' drew a ' + H.frame.kind);
    const v = M.validate(H);
    if (v.length) bad.push(cv + ' ' + z + ' seed ' + s + ': ' + JSON.stringify(v[0]).slice(0, 120));
  }
  console.log('  civic: tris max ' + JSON.stringify(tris) + ' (cap ' + M.CAP_CIVIC + ')');
  T.ok('civic: the chapel, garrison post, resin house and waystation keep every rule (4 zones x 250 seeds x 2 states each)', bad.length === 0, bad.slice(0, 3).join(' | '));
  const ch = M.house({ id: 'ch', wealth: 'rich', seed: 77, civic: 'chapel', zone: 'wet' }), bell = Object.keys(ch.slots).find(k => ch.slots[k] === 'dr_bellFrame');
  const fault = clone(ch), fix = clone(ch);
  delete fault.slots[bell];
  T.neg('a chapel without its bell frame is caught', rule('civic parts on civic buildings only, and each its own'), fault, fix);
  const hb = clone(bahay), hf = clone(bahay);
  hb.slots['dress.5'] = 'dr_sunDisc';
  T.neg('a civic part on a house is caught', rule('civic parts on civic buildings only, and each its own'), hb, hf);
}

T.done();
