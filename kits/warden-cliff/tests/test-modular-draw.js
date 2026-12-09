#!/usr/bin/env node
/* Warden cliff-pueblo mock-draw test on tools/ktest.js.
   Draws 24 modular cliff-pueblos across ledge, alcove, civic, and world-riser (cliffDrawn: false) modes:
     - zero NaN coordinates across all geometry primitives;
     - every cell & room drawn hollow (rooms === P.rooms.length), furnished >= P.rooms.length;
     - cliffDrawn vs cliff-free mode draws or omits cliff beds accurately;
     - T.neg negative. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');

let nanCount = 0;
function chkNums(arr) {
  for (const v of arr) {
    if (Array.isArray(v)) chkNums(v);
    else if (typeof v === 'number' && !Number.isFinite(v)) nanCount++;
  }
}

const sandbox = {
  Math, Number, Object, Array, String, JSON, console, parseInt, parseFloat, isFinite,
  TAU: Math.PI * 2, PI: Math.PI, PLACE_DRY: 1, CURREC: null, SVTAGS: null, CUTC: [0, 0, 0, 1],
  CM: { clone: () => ({}), elements: [1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1] },
  THREE: { Vector3: function (x, y, z) { this.x = x || 0; this.y = y || 0; this.z = z || 0; this.applyMatrix4 = function () { return this; }; } },
  hc: c => c, jc: c => c, pick: a => a[0],
  W: (x, y, z, ry, fn) => { chkNums([x, y, z, ry]); fn(); },
  box: (mk, x, y, z, w, h, d, col, rx, ry, rz) => { chkNums([x, y, z, w, h, d, rx || 0, ry || 0, rz || 0]); },
  prism: (mk, pts, y0, y1) => { chkNums([pts, y0, y1]); },
  cyl: (mk, x, y, z, r, h) => { chkNums([x, y, z, r, h]); },
  cone: (mk, x, y, z, r, h) => { chkNums([x, y, z, r, h]); },
  ellip: (mk, x, y, z, rx, ry, rz) => { chkNums([x, y, z, rx, ry, rz]); },
  beam: (mk, a, b, r) => { chkNums([a, b, r]); },
  pole: (mk, a, b, r) => { chkNums([a, b, r]); },
  sector: (mk, x, z, ri, ro, a0, a1, y0, y1) => { chkNums([x, z, ri, ro, a0, a1, y0, y1]); },
  lathe: (mk, x, z, pts) => { chkNums([x, z, pts]); },
  door: (x, y, z, ry, w, h) => { chkNums([x, y, z, ry, w, h]); },
  FURNISH: (key, x, y, z, ry) => { chkNums([x, y, z, ry]); },
  defBuilding: () => {}
};
sandbox.globalThis = sandbox;
vm.createContext(sandbox);

for (const rel of [
  'core/rand/08-core-rand.js',
  'core/space/20-core-space.js',
  'core/pueblo/10-pueblo-plan.js',
  'core/pueblo/20-pueblo-access.js',
  'core/pueblo/30-pueblo-court.js',
  'core/pueblo/40-pueblo-rooms.js',
  'core/modhouse/10-core-modhouse.js',
  'kits/warden-cliff/src/26k-kit.js',
  'kits/kimr/src/45-km-kiva.js',
  'kits/warden-cliff/src/44-wd-plan.js',
  'kits/warden-cliff/src/46-wd-common.js',
  'kits/warden-cliff/src/49-wd-alcove.js',
  'kits/warden-cliff/src/50-wd-kiva.js',
  'kits/warden-cliff/extra/88p-wd-mod-record.js',
  'kits/warden-cliff/extra/88q-wd-mod-parts.js',
  'kits/warden-cliff/extra/88r-wd-mod-houses.js'
]) {
  vm.runInContext(fs.readFileSync(path.join(ROOT, rel), 'utf8'), sandbox, { filename: rel });
}

let bad = [];
for (const standing of ['ledge', 'alcove', 'civic']) {
  for (let i = 0; i < 8; i++) {
    const cliffDrawn = i < 6;
    const H = sandbox.WDMOD.house({ standing, seed: 5503 * i + 17, cliffDrawn, id: `wddraw-${standing}-${i}` });
    const P = sandbox.WDMOD.planOf(H).plan;
    sandbox.CURREC = {};
    const S = sandbox.wdmodDraw(H, cliffDrawn ? {} : { cliff: { drawn: false } });
    if (S.cells !== P.cells.length || S.rooms !== P.rooms.length) bad.push(`${H.id}: rooms ${S.rooms}/${P.rooms.length}`);
    if (S.furnished < P.rooms.length) bad.push(`${H.id}: furnished ${S.furnished}/${P.rooms.length}`);
    if (cliffDrawn && S.beds === 0) bad.push(`${H.id}: cliffDrawn drew 0 beds`);
    if (!cliffDrawn && S.beds > 0) bad.push(`${H.id}: cliff-free drew ${S.beds} beds`);
  }
}

T.ok('24 modular Warden draws complete with zero NaN coordinates', nanCount === 0, nanCount);
T.ok('every hollow cliff room, overhang/riser mode, and furniture batch matches plan', bad.length === 0, bad.join(' | '));
T.neg('NaN primitive coordinate is caught by harness', c => c === 0, 1, nanCount);

T.done();
