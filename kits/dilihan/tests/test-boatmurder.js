#!/usr/bin/env node
/* kits/dilihan/tests/test-boatmurder.js: DLFBM, Boatmurder and the wreck camps (kits/dilihan/PLAN-FRONTIER.md section 8, D5).
   Over N towns (default 40) on stand-in piles: every room inside its hull and under its deck, every gangway landing on two
   decks, every hulk reached from the gate, no house on the pile or on another (DLFBM.check); the admiralty on the biggest hulk
   with its assembly, cabin and pass office; both peoples in the town; every settler house a valid DLFMOD record; the same town
   twice. Wreck camps: 12 to 30 people, Hull-Breakers all, a toll house, every house valid. T.neg for each check. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const E = global.DLFMOD = require(path.join(__dirname, '..', 'extra', '88s-dil-frontier-record.js'));
const BM = require(path.join(__dirname, '..', 'extra', '88v-dil-boatmurder.js'));
const N = +process.argv[2] || 40;

const towns = []; for (let s = 1; s <= N; s++) towns.push(BM.town({ seed: s }));
const bad = towns.map(t => [t.id, BM.check(t)]).filter(x => x[1].length);
T.ok('every town: rooms in their hulls, gangways deck to deck, every hulk reached, no house on another (' + N + ' towns)',
  bad.length === 0, bad.slice(0, 3).map(x => x[0] + ': ' + x[1].slice(0, 3).join('; ')).join(' | '));
const t0 = towns[0];
const moved = JSON.parse(JSON.stringify(t0)); moved.rooms[0].x += 200;
T.neg('a room outside its hull is caught', t => BM.check(t).length === 0, moved, t0);
const cut = JSON.parse(JSON.stringify(t0)); cut.gangways = [];
T.neg('a pile with its gangways gone is caught', t => BM.check(t).length === 0, cut, t0);

const admOK = t => { const h = t.pile.find(p => p.id === t.admiralty.hulk), big = t.pile.every(p => p.L * p.B <= h.L * h.B);
  const uses = t.rooms.filter(r => t.admiralty.rooms.includes(r.id)).map(r => r.use).sort().join(',');
  return big && uses === 'admiralCabin,assembly,passOffice'; };
T.ok('the admiralty: the biggest hulk, its assembly, the Admiral\'s cabin and the pass office', towns.every(admOK));
const adm2 = JSON.parse(JSON.stringify(t0)); adm2.admiralty.rooms = adm2.admiralty.rooms.slice(1);
T.neg('an admiralty without its assembly is caught', admOK, adm2, t0);

const mixed = t => t.census.breakerHouseholds > 0 && t.census.breakerHouseholds < t.census.households;
/* Travis: about 2,000 people (2026-12-09) */
T.ok('about 2,000 a town (1,600 to 2,400)', towns.every(t => t.census.pop >= 1600 && t.census.pop <= 2400), towns.map(t => t.census.pop).join(','));
T.ok('both peoples in every town (Breaker households ' + Math.round(100 * towns.reduce((a, t) => a + t.census.breakerShare, 0) / N) + '% on average; '
  + Math.round(towns.reduce((a, t) => a + t.census.pop, 0) / N) + ' people a pile)', towns.every(mixed));
T.neg('a town of one people is caught', c => mixed({ census: c }), { households: 40, breakerHouseholds: 40 }, t0.census);

const houseBad = t => t.houses.map(p => E.validate(E.house(p.opts))).filter(v => v.length);
T.ok('every settler house round the pile a valid frontier house', towns.every(t => houseBad(t).length === 0 && t.houses.length >= 6));
T.ok('the same town twice', JSON.stringify(BM.town({ seed: 7 })) === JSON.stringify(BM.town({ seed: 7 })));

const camps = []; for (let s = 1; s <= N; s++) camps.push(BM.wreckCamp(s));
const campOK = c => c.census.people >= 12 && c.census.people <= 30 && c.houses.every(p => p.house.style.faction === 'BF-01' && !E.validate(p.house).length)
  && c.houses.some(p => Object.values(p.house.slots).includes('tollHouse'));
const cb = camps.filter(c => !campOK(c));
T.ok('every wreck camp: 12 to 30 Hull-Breakers, a toll house, every house valid', cb.length === 0,
  cb.slice(0, 2).map(c => c.id + ' ' + c.census.people + ' ' + c.houses.map(p => E.validate(p.house).slice(0, 1)).join(';')).join(' | '));
const free = JSON.parse(JSON.stringify(camps[0])); free.houses[0].house = E.edit(free.houses[0].house, { style: 'faction', value: 'free' });
T.neg('a camp house that is not the Breakers\' is caught', campOK, free, camps[0]);

/* the plan for the page: every primitive valid, the town within 210 m of its centre (the def is 420 square), every house's
   door leaves kept, and under 160,000 triangles */
global.NBHULK = global.NBHULK || require('../../north-basin/src/40-nb-hulk-record.js');
global.DLFPLAN = global.DLFPLAN || require('../extra/88t-dil-frontier-plan.js');
const NB = global.NBHULK;
const planOK = P => { const b = NB.bounds(P.prims); return P.prims.every(p => !NB.valid(p)) && Math.max(-b.x0, b.x1, -b.z0, b.z1) <= 210 && P.tris < 160000 && P.prims.some(p => p.leaf); };
const plans = towns.slice(0, 4).map(t => BM.planTown(t)), pb = plans.filter(P => !planOK(P));
T.ok('the town plans: valid primitives, inside the def, under 160,000 triangles, doors kept', pb.length === 0, plans.map(P => P.tris).join(','));
const broken = { prims: plans[0].prims.concat([{ k: 'box', m: 'adobe', x: 260, y: 0, z: 0, w: 1, h: 1, d: 1, ry: 0 }]), tris: plans[0].tris };
T.neg('a primitive outside the def is caught', planOK, broken, plans[0]);
/* the boat graveyard round the town (kits/north-basin/src/42-nb-graveyard.js, NBGRAVE; Travis 2026-12-10): the dam basins'
   wrecks on their strandlines and the channel, none on the town's ground or on one another, the old lines more broken */
const GV = require('../../north-basin/src/42-nb-graveyard.js');
const yards = towns.slice(0, 6).map(t => GV.graveyard({ seed: t.seed, clear: { x: t.centre[0], z: t.centre[1], r: t.radius + 64 } }));
T.ok('every graveyard clear of its town and of itself, 30 wrecks or more', yards.every(Y => !GV.check(Y).length && Y.field.length >= 30),
  yards.map(Y => Y.field.length + ':' + GV.check(Y).slice(0, 1)).join(' '));
const whole = (Y, old) => { const L = Y.field.filter(w => /^grave:l/.test(w.id) && (old ? +w.id.split(':')[1].slice(1) <= 1 : +w.id.split(':')[1].slice(1) >= Y.lines.length - 2));
  return L.filter(w => w.state === 'whole').length / Math.max(1, L.length); };
T.ok('the newest strandlines more whole than the oldest', yards.reduce((a, Y) => a + whole(Y, false), 0) > yards.reduce((a, Y) => a + whole(Y, true), 0));
const Y0 = yards[0], onTown = Object.assign({}, Y0, { field: Y0.field.concat([Object.assign({}, Y0.field[0], { id: 'grave:planted', x: Y0.clear.x, z: Y0.clear.z })]) });
T.neg('a wreck on the town\'s ground is caught', Y => GV.check(Y).length === 0, onTown, Y0);
T.done();
