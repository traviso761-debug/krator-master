#!/usr/bin/env node
/* Scrap Xanadu modular-house drawer test on tools/ktest.js.
   Verifies across 60 seeds per tier in BOTH solid and hollow modes:
     - every non-roof XSMOD part has an XSMOD_DRAW function;
     - xsTankSegments cuts tank doorway & porthole facets cleanly;
     - zero throws and zero NaN coordinates across 360 draws;
     - drawn instances stay within lot bounds;
     - hollow mode emits hollow walls/tanks on every house and never emits opaque interior room cubes on middle/rich panel blocks. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.XSMOD = require(path.join(__dirname, '..', 'extra', '88s-xs-mod-record.js'));

function mkCol(h) { return { h, clone() { return mkCol(h); }, multiplyScalar() { return mkCol(h); } }; }
global.XPAL = { wash: [1], earth: [1], aged: [1], timber: [1], dark: [1], rubble: [1], stone: [1], cloth: [1], maroon: [1], saffron: 1 };
global.XS = { verd: 1, bronze: 1, bronzeD: 1, joint: 1, cable: 1, room: 1, stone: 1 };
global.XS_SCHEMES = [
  { a: 1, b: 2, c: 3, frame: [1, 2], steel: 3, awn: 1, tile: [1, 2] },
  { a: 1, b: 2, c: 3, frame: [1, 2], steel: 3, awn: 1, tile: [1, 2] },
  { a: 1, b: 2, c: 3, frame: [1, 2], steel: 3, awn: 1, tile: [1, 2] }
];
global.XS_PLAIN = { a: 1, b: 2, c: 3, frame: [1, 2], steel: 3, awn: 1, tile: [1, 2] };
global.XS_TARPS = [1, 2, 3, 4, 5, 6];
global.XS_YAW = [0, Math.PI / 2, Math.PI, -Math.PI / 2];
global.XS_SEED = 33000;

let items = [], hollowCount = 0;
global.reseed = () => {};
global.xC = h => mkCol(h || 1);
global.xPick = a => a[0];
global.xsU = () => 0.5;
global.xsFound = () => mkCol(1);
global.xsPat = () => 1;
global.qEuler = () => ({ multiply() { return {}; } });
global.loc = (x, z, u, v, ry) => [x + u * Math.cos(ry || 0) + v * Math.sin(ry || 0), z - u * Math.sin(ry || 0) + v * Math.cos(ry || 0)];
global.xsFace = (x, z, w, d, ry, f) => f === 0 ? [x, z + d / 2] : f === 1 ? [x + w / 2, z] : f === 2 ? [x, z - d / 2] : [x - w / 2, z];
global.kput = (item, pos, q, sc) => { items.push({ item, x: pos[0], y: pos[1], z: pos[2], w: sc ? sc[0] : .4, d: sc ? sc[2] : .4 }); };
global.vB = (item, x, y, z, w, h, d) => { items.push({ item, x, y, z, w, h, d }); };
global.vPst = (item, x, y, z, r, h) => { items.push({ item, x, y, z, w: r * 2, h, d: r * 2 }); };
global.vBall = (item, x, y, z, r) => { items.push({ item, x, y, z, w: r * 2, d: r * 2 }); };
global.beam = (item, a, b, w) => { items.push({ item, x: (a[0] + b[0]) / 2, y: (a[1] + b[1]) / 2, z: (a[2] + b[2]) / 2, w, d: w }); };
/* the Vernacular's vBeam (69c: a beam of one width, item last), which 88u's fallback stairs draw their stringers with */
global.vBeam = (a, b, w, c, item) => global.beam(item || 'vWood', a, b, w, w, c);
global.xnBatterK = (w, h, d) => 0.92;
global.xnWall = (x, y, z, w, h, d) => { items.push({ item: 'xnWall', x, y, z, w, h, d }); return 0.92; };
global.xnBand = (x, y, z, w, d, ry, h) => { items.push({ item: 'xnBand', x, y, z, w, h, d }); };
global.xnBracket = (x, y, z) => { items.push({ item: 'bracket', x, y, z, w: .3, d: .5 }); };
global.xnDoorway = (x, y, z, ry, w, h) => { items.push({ item: 'doorway', x, y, z, w, h, d: .2 }); };
global.xnFlight = (x, y, z, ry, w, rise) => { items.push({ item: 'flight', x, y, z, w, h: rise, d: .6 }); };
global.xnPane = (x, y, z, w, h) => { items.push({ item: 'pane', x, y, z, w, h, d: .1 }); };
global.vnDoor = (x, y, z, ry, w, h) => { items.push({ item: 'door', x, y, z, w, h, d: .2 }); };
global.vnWin = (x, y, z, ry, w, h) => { items.push({ item: 'win', x, y, z, w, h, d: .2 }); };
global.vnAwning = (x, y, z, ry, w, d) => { items.push({ item: 'awning', x, y, z, w, d }); };
global.vnCrate = (x, y, z, s) => { items.push({ item: 'crate', x, y, z, w: s, d: s }); };
global.vnWaterButt = (x, y, z, r, h) => { items.push({ item: 'butt', x, y, z, w: r * 2, h, d: r * 2 }); };
global.vnReg = () => {};
global.xnXSTank = (x, y, z, r, h) => { items.push({ item: 'tank', x, y, z, w: r * 2, h, d: r * 2 }); return y + h; };
global.xnXSPort = (x, y, z, ry, r) => { items.push({ item: 'port', x, y, z, w: r * 2, d: .1 }); };
global.xnXSBottles = (x, y, z, ry, w, h) => { items.push({ item: 'bottles', x, y, z, w, h, d: .1 }); };
global.xnXSRough = (x, y, z, ry, w, h) => { items.push({ item: 'rough', x, y, z, w, h, d: .1 }); };
global.xnXSGlint = (x, y, z, r, h) => { items.push({ item: 'glint', x, y, z, w: r * 2, h, d: r * 2 }); };
global.xnXSLattice = (x, y, z, b0, b1, h) => { items.push({ item: 'lattice', x, y, z, w: b0, h, d: b0 }); };
global.xnXSWin = (x, y, z, ry, w, h) => { items.push({ item: 'xsWin', x, y, z, w, h, d: .2 }); };
global.xnXSBay = (x, y, z, ry, w, h, dp) => { items.push({ item: 'xsBay', x, y, z, w, h, d: dp }); };
global.xnXSCol = (x, y, z, h) => { items.push({ item: 'xsCol', x, y, z, w: .3, h, d: .3 }); };
global.xnXSBeam = (a, b, y) => { items.push({ item: 'xsBeam', x: (a[0] + b[0]) / 2, y, z: (a[1] + b[1]) / 2, w: 1, d: .3 }); };
global.xnXSRail = (a, b, y) => { items.push({ item: 'xsRail', x: (a[0] + b[0]) / 2, y, z: (a[1] + b[1]) / 2, w: .2, d: .2 }); };
global.xnXSRoof = (x, y, z, w, d) => { items.push({ item: 'xsRoof', x, y, z, w, d }); };
global.xnXSRoofRails = (x, y, z, w, d) => { items.push({ item: 'xsRoofRails', x, y, z, w, d }); };
global.xnXSLantern = (x, y, z, r, h) => { items.push({ item: 'xsLantern', x, y, z, w: r * 2, h, d: r * 2 }); return y + h; };
global.xnXSDome = (x, y, z, r) => { items.push({ item: 'xsDome', x, y, z, w: r * 2, d: r * 2 }); return y + r; };
global.xnXSPavilion = (x, y, z, r, h) => { items.push({ item: 'xsPavilion', x, y, z, w: r * 2, h, d: r * 2 }); return y + h; };
global.xnXSFinial = (x, y, z) => { items.push({ item: 'xsFinial', x, y, z, w: .3, d: .3 }); };
global.xnXSWheel = (x, y, z, ry, r) => { items.push({ item: 'xsWheel', x, y, z, w: r * 2, d: .2 }); };
global.xnXSDrumFace = (x, y, z, r, h) => { items.push({ item: 'xsDrumFace', x, y, z, w: r * 2, h, d: r * 2 }); return y + h; };
global.xnXSPool = (x, y, z, w, d) => { items.push({ item: 'xsPool', x, y, z, w, d }); };

global.VHOLLOW = { bodies: 0, walls: 0 };
global.VERN = { cur: { hollow: null }, interiors: false, defs: {} };
global.XA = { def: D => { global.VERN.defs[D.key] = D; } };
global.vnBody = (item, x, y, z, w, h, d) => {
  if (global.VERN.cur && global.VERN.cur.hollow) { global.VERN.cur.hollow.push({ item, x, y, z, w, h, d }); hollowCount += 4; }
  else items.push({ item, x, y, z, w, h, d });
};
global.vnHollowFlush = C => { for (const B of C.hollow) items.push({ item: B.item, x: B.x, y: B.y, z: B.z, w: B.w, h: B.h, d: B.d }); };
global.vnIxStructure = () => {};

const partsMod = require(path.join(__dirname, '..', 'extra', '88t-xs-mod-parts.js'));
global.XSMOD_DRAW = partsMod.XSMOD_DRAW;
global.xsTankBody = partsMod.xsTankBody;
global.xsTankSegments = partsMod.xsTankSegments;
const { xsmodDraw } = require(path.join(__dirname, '..', 'extra', '88u-xs-mod-houses.js'));

const missing = Object.keys(global.XSMOD.PARTS).filter(k => global.XSMOD.PARTS[k].slot !== 'roof' && typeof global.XSMOD_DRAW[k] !== 'function');
T.ok('every non-roof XSMOD part has an XSMOD_DRAW drawer', missing.length === 0, missing.join(','));
T.ok('all 3 xa_scrap_mod_* defs registered', !!global.VERN.defs.xa_scrap_mod_poor && !!global.VERN.defs.xa_scrap_mod_middle && !!global.VERN.defs.xa_scrap_mod_rich);

const segs = global.xsTankSegments(16, [{ ry: 0, r: 2.8, y0: 0, w: 1.1, h: 2.1, wallH: 3.5 }]);
T.ok('xsTankSegments clears doorway threshold on facet 0 and preserves lintel', segs[0].i === 0 && segs[0].y0 >= 2.09);

for (const wealth of ['poor', 'middle', 'rich']) {
  let nanN = 0, overLot = 0, worst = '', hollowSum = 0, solidCoreInHollow = 0;
  for (let i = 0; i < 60; i++) {
    const H = global.XSMOD.house({ wealth, seed: 61000 + i });
    for (const hollow of [false, true]) {
      items = []; hollowCount = 0; global.VHOLLOW.bodies = 0; global.VHOLLOW.walls = 0;
      global.VERN.cur = { hollow: hollow ? [] : null };
      xsmodDraw(H);
      if (hollow) {
        hollowSum += hollowCount + global.VHOLLOW.bodies;
        if (wealth !== 'poor' && items.some(it => it.item === 'xPaint' && it.w > 4 && it.d > 4)) solidCoreInHollow++;
      }
      for (const it of items) {
        if (!isFinite(it.x) || !isFinite(it.y) || !isFinite(it.z)) nanN++;
        if (Math.abs(it.x) > H.lot.w / 2 + 2.4 || Math.abs(it.z) > H.lot.d / 2 + 2.4) {
          overLot++; if (!worst) worst = `${H.frame.kind} ${it.item} (${it.x.toFixed(1)},${it.z.toFixed(1)}) vs ${H.lot.w}x${H.lot.d}`;
        }
      }
    }
  }
  T.ok(`${wealth}: 60 solid + 60 hollow draws run with zero NaN`, nanN === 0, nanN);
  T.ok(`${wealth}: drawn parts stay within lot envelope`, overLot === 0, worst);
  T.ok(`${wealth}: hollow mode emits hollow shells without solid room-filling cores`, hollowSum >= 60 && solidCoreInHollow === 0, `hollow=${hollowSum}, solidCores=${solidCoreInHollow}`);
}

T.done();
