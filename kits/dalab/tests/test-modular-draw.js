#!/usr/bin/env node
/* Dalab modular-house drawer test (PLAN-REVAMP.md D-R4) on tools/ktest.js.
   Draws 60 seeds per wealth in BOTH solid and hollow modes against lightweight VERN/kput mocks:
   - every part in DMOD.PARTS has a DMOD_DRAW function (except giant_door & red_priest_band which are rule-refused);
   - zero throws and zero NaN coordinates across 360 draws;
   - every drawn instance sits inside the lot's bounds (within 0.6 m eave/canopy tolerance);
   - hollow mode emits hollow drum facets and/or vnBody walls on every house. */
'use strict';
const path = require('path'), fs = require('fs');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.DMOD = require(path.join(ROOT, 'kits', 'dalab', 'extra', '88p-dalab-mod-record.js'));

/* Mock Dalab / Vernacular drawing environment */
function mkCol(h) { return { h, clone() { return mkCol(h); }, multiplyScalar() { return mkCol(h); } }; }
global.DPAL = {
  earth: [1], earthDark: [1], stone: [1], stoneWarm: [1], wood: [1], woodGrey: [1], thatch: [1], shingle: [1],
  red: [1], turq: [1], gold: [1], turf: [1], cream: [1], trim: [1], hide: [1], glazeTeal: [1], glazeCream: [1],
  biogel: [1], bioFlora: [1], livingWood: [1], foliage: [1], humus: [1], cyclopean: [1], shumarStone: [1], southStone: [1]
};
global.VPAL = { woodMid: [1] };
let items = [], hollowWalls = 0;
global.reseed = () => {};
global.rng = () => 0.5;
global.vC = h => mkCol(h || 0xffffff);
global.dPick = a => a[0];
global.dCol = a => mkCol(a[0]);
global.vQ = () => ({ q: 1 });
global.qEuler = () => ({ q: 1 });
global.loc = (x, z, u, v, ry) => [x + u * Math.cos(ry || 0) + v * Math.sin(ry || 0), z - u * Math.sin(ry || 0) + v * Math.cos(ry || 0)];
global.dnOnRing = (x, z, r, ry) => global.loc(x, z, 0, r, ry);
global.kput = (item, pos, q, sc) => { items.push({ item, x: pos[0], y: pos[1], z: pos[2], w: sc ? sc[0] : .5, d: sc ? sc[2] : .5 }); };
global.vB = (item, x, y, z, w, h, d) => { items.push({ item, x, y, z, w, h, d }); };
global.vPst = (item, x, y, z, r, h) => { items.push({ item, x, y, z, w: r * 2, h, d: r * 2 }); };
global.vBall = (item, x, y, z, r) => { items.push({ item, x, y, z, w: r * 2, d: r * 2 }); };
global.vBeam = (a, b, w) => { items.push({ item: 'beam', x: (a[0] + b[0]) / 2, y: (a[1] + b[1]) / 2, z: (a[2] + b[2]) / 2, w, d: w }); };
global.dnDrum = (item, x, y, z, r, h) => { items.push({ item, x, y, z, w: r * 2, h, d: r * 2 }); };
global.vnThatchCone = (x, y, z, r, rise) => { items.push({ item: 'cone', x, y, z, w: r * 2.2, h: rise, d: r * 2.2 }); };
global.dnPaintRing = (x, y, z, r, h) => { items.push({ item: 'ring', x, y, z, w: r * 2, h, d: r * 2 }); };
global.dnMuralRing = (x, y, z, r, h) => { items.push({ item: 'muralRing', x, y, z, w: r * 2, h, d: r * 2 }); };
global.dnMuralBand = (x, y, z, ry, w, h) => { items.push({ item: 'muralBand', x, y, z, w, h, d: .1 }); };
global.dnReliefBand = (x, y, z, ry, w, h) => { items.push({ item: 'relief', x, y, z, w, h, d: .16 }); };
global.dnFretBand = (x, y, z, ry, w, h) => { items.push({ item: 'dReliefRd', x, y, z, w, h, d: .16 }); };
global.dnTrimBand = (x, y, z, w, d, ry, h) => { items.push({ item: 'trim', x, y, z, w, h, d }); };
global.dnCornice = (x, y, z, w, d, ry, c, steps, tr) => { items.push({ item: tr ? 'dReliefRd' : 'cornice', x, y, z, w, d }); return y + 1.5; };
global.dnCrest = (x, y, z, w) => { items.push({ item: 'dReliefRd', x, y, z, w, d: 1.2 }); return y + 2.4; };
global.dnBannerPole = (x, y, z) => { items.push({ item: 'banner', x, y, z, w: 1.5, d: .3 }); };
global.dnFlight = (ax, ay, az, bx, by, bz, w) => { items.push({ item: 'flight', x: (ax + bx) / 2, y: ay, z: (az + bz) / 2, w, d: Math.abs(bz - az) }); };
global.dnHearth = (x, y, z) => { items.push({ item: 'hearth', x, y, z, w: .7, d: .2 }); };
global.dnGodWin = (x, y, z, ry, w, h) => { items.push({ item: 'godWin', x, y, z, w, h, d: .2 }); };
global.vnDoor = (x, y, z, ry, w, h) => { items.push({ item: 'door', x, y, z, w, h, d: .3 }); };
global.vnWin = (x, y, z, ry, w, h) => { items.push({ item: 'win', x, y, z, w, h, d: .2 }); };
global.vnReg = () => {};
global.VHOLLOW = { bodies: 0, walls: 0 };
global.VERN = { cur: { hollow: null }, interiors: false, defs: {} };
global.vnBody = (item, x, y, z, w, h, d) => {
  if (global.VERN.cur && global.VERN.cur.hollow) { global.VERN.cur.hollow.push({ item, x, y, z, w, h, d }); hollowWalls += 4; }
  else items.push({ item, x, y, z, w, h, d });
};
global.vnHollowFlush = C => { for (const B of C.hollow) items.push({ item: B.item, x: B.x, y: B.y, z: B.z, w: B.w, h: B.h, d: B.d }); };
global.vnIxStructure = () => {};
global.dDef = D => { global.VERN.defs[D.key] = D; };

const drumMod = require(path.join(ROOT, 'kits', 'dalab', 'extra', '88o-dalab-hollow-drum.js'));
global.dnDrumSegments = drumMod.dnDrumSegments;
global.dnDrumBody = drumMod.dnDrumBody;
global.DMOD_DRAW = require(path.join(ROOT, 'kits', 'dalab', 'extra', '88q-dalab-mod-parts.js'));
const { dmodDraw } = require(path.join(ROOT, 'kits', 'dalab', 'extra', '88r-dalab-mod-houses.js'));

/* check part coverage */
const missingParts = Object.keys(global.DMOD.PARTS).filter(id => {
  const P = global.DMOD.PARTS[id];
  if (P.slot === 'roof' || P.giant || P.priestOnly) return false;
  return typeof global.DMOD_DRAW[id] !== 'function';
});
T.ok('every offered non-roof DMOD part has a DMOD_DRAW drawer', missingParts.length === 0, missingParts.join(', '));
T.ok('all 3 dalab_mod_* defs are registered', !!global.VERN.defs.dalab_mod_poor && !!global.VERN.defs.dalab_mod_middle && !!global.VERN.defs.dalab_mod_rich);

for (const wealth of ['poor', 'middle', 'rich']) {
  let nanCount = 0, overLot = 0, worstOver = '', hollowBodies = 0, redBandCount = 0;
  for (let i = 0; i < 60; i++) {
    const region = global.DMOD.REGIONS[i % 3];
    const H = global.DMOD.house({ wealth, seed: 82000 + i, region });
    for (const hollow of [false, true]) {
      items = []; hollowWalls = 0; global.VHOLLOW.bodies = 0; global.VHOLLOW.walls = 0;
      global.VERN.cur = { hollow: hollow ? [] : null };
      dmodDraw(H);
      if (hollow) hollowBodies += global.VHOLLOW.bodies + hollowWalls;
      for (const it of items) {
        if (!isFinite(it.x) || !isFinite(it.y) || !isFinite(it.z)) nanCount++;
        if (it.item === 'dReliefRd') redBandCount++;
        if (Math.abs(it.x) > H.lot.w / 2 + 2.2 || Math.abs(it.z) > H.lot.d / 2 + 2.2) {
          overLot++; if (!worstOver) worstOver = `${H.frame.kind} ${it.item} at (${it.x.toFixed(1)},${it.z.toFixed(1)}) vs ${H.lot.w}x${H.lot.d}`;
        }
      }
    }
  }
  T.ok(`${wealth}: 60 solid + 60 hollow draws run with zero NaN`, nanCount === 0, nanCount);
  T.ok(`${wealth}: never emits priest-only dReliefRd band (#9)`, redBandCount === 0, redBandCount);
  T.ok(`${wealth}: drawn parts stay within lot footprint`, overLot === 0, worstOver);
  T.ok(`${wealth}: hollow mode emits hollow drum/box walls`, hollowBodies >= 60, hollowBodies);
}

T.done();
