#!/usr/bin/env node
/* kits/tungang/tests/test-fg-modular-draw.js: headless draw test for Fellgang modular houses (51m-51p) + KPUEBLO check.
     node kits/tungang/tests/test-fg-modular-draw.js [N] */
'use strict';
const path = require('path'), fs = require('fs');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.FGMOD = require(path.join(__dirname, '..', 'opt', '51m-fg-mod-record.js'));

/* load KSPACE + KPUEBLO for Wildcat pueblo frame check (F-M3) */
(0, eval)(fs.readFileSync(path.join(ROOT, 'core', 'space', '20-core-space.js'), 'utf8') + ';global.KSPACE=KSPACE;');
for (const f of ['10-pueblo-plan.js', '20-pueblo-access.js', '30-pueblo-court.js', '40-pueblo-rooms.js']) {
  (0, eval)(fs.readFileSync(path.join(ROOT, 'core', 'pueblo', f), 'utf8'));
}
if (typeof KPUEBLO !== 'undefined') global.KPUEBLO = KPUEBLO;

/* recording stubs for core/engine + kits/tungang helpers */
let doors = 0, panes = 0, boxes = 0, walls = 0;
global.fgCol = () => 0x888888;
global.fgWall = () => { walls++; };
global.box = () => { boxes++; };
global.fgDoor = () => { doors++; };
global.svPane = () => { panes++; };
global.fgHood = () => { boxes++; };
global.fgSpike = () => { boxes++; };
global.fgOutshot = () => { boxes++; };
global.fgBeehive = () => { boxes++; };
global.fgLean = () => { boxes++; };
global.fgContainer = () => { boxes++; };
global.fgCab = () => { boxes++; };
global.fgPorch = () => { boxes++; };
global.fgSign = () => { boxes++; };
global.fgMark = () => { boxes++; };
global.fgPatch = () => { boxes++; };
global.fgCx = o => ({ v: (o && o.v) | 0, rec: {} });

const defs = {};
global.defBuilding = d => { defs[d.key] = d; };
(0, eval)(fs.readFileSync(path.join(__dirname, '..', 'opt', '51n-fg-mod-parts.js'), 'utf8') + ';global.FGMOD_DRAW=FGMOD_DRAW;');
(0, eval)(fs.readFileSync(path.join(__dirname, '..', 'opt', '51p-fg-mod-houses.js'), 'utf8'));

const N = +process.argv[2] || 60;
for (const [st, key] of [
  ['small', 'fg-mod-small'], ['common', 'fg-mod-common'], ['welloff', 'fg-mod-welloff'],
  ['hero', 'fg-mod-hero'], ['welloff', 'fg-mod-pueblo-ell'], ['hero', 'fg-mod-pueblo-court']
]) {
  const D = defs[key];
  T.ok(key + ' is registered', !!D);
  const errs = [];
  let drawnDoors = 0, drawnWalls = 0, nonPueblo = 0;
  const isPuebloDef = key === 'fg-mod-hero' || key.indexOf('pueblo') >= 0;
  for (let v = 0; v < N; v++) {
    doors = 0; walls = 0; boxes = 0;
    const place = isPuebloDef ? FGMOD.PUEBLO_TOWNS[v % FGMOD.PUEBLO_TOWNS.length] : FGMOD.PLACES[v % FGMOD.PLACES.length];
    if (place !== 'wildcat' && !isPuebloDef) nonPueblo++;
    try { D.build({ v, place, town: isPuebloDef ? place : undefined }); }
    catch (e) { errs.push(v + ': ' + e.message); }
    drawnDoors += doors; drawnWalls += walls;
  }
  T.ok(key + ': draws ' + N + ' seeds without error', errs.length === 0, errs.slice(0, 3).join(' | '));
  if (!isPuebloDef) T.ok(key + ': draws doors and hollow walls', drawnDoors >= nonPueblo && drawnWalls >= nonPueblo * 4, 'doors ' + drawnDoors + ', walls ' + drawnWalls);
}
T.done();
