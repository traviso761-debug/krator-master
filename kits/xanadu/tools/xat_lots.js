#!/usr/bin/env node
/* kits/xanadu/tools/xat_lots.js: write kits/xanadu/atitlan-lots.json, Godot's and the lake plan's copy of the Atitlan stone houses'
   lot table, from the record (extra/88ob-xat-record.js XATMOD). tests/test-atitlan.js checks the file against the record.
     node kits/xanadu/tools/xat_lots.js */
'use strict';
const path = require('path'), fs = require('fs'), ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const X = require(path.join(__dirname, '..', 'extra', '88ob-xat-record.js'));
const DROPS = {}; for (const w of ['poor', 'middle', 'rich']) DROPS[w] = X.takes(w);
const J = {
  about: "The Atitlan stone houses' lot table (kits/xanadu/extra/88ob-xat-record.js XATMOD; kits/xanadu/ATITLAN.md): what a lake town's plan reads in place of XL.MOD and XL.MOD_DIMS, and Godot's copy. Written by kits/xanadu/tools/xat_lots.js; tests/test-atitlan.js checks it against the record. MOD_DIMS: w x d the lot (a party wall stands on its side lines, so lots abut along a contour street), h the tallest house over its street floor, nv the seed menu's entries. DROPS: by wealth, the slope forms (the mod-menu option drop): drop, the height of the street floor over the downhill front's ground (0 flat); take [lo, hi), the lot drops across its depth the form takes (the plan takes the form whose take holds the measured drop); undercrofts, the storeys under the street floor. RETAIN: the retaining wall's pieces (xa_atl_wall, options len, hgt, fin), thick its depth. The lot record: {kit 'xanadu-atitlan', key '<def>~<frame>+<drop>' (the mod-menu entry), v, x, z, ry, y}: x, z the lot's centre; ry turns its front (+z) to the downhill or contour street; y the street floor, the uphill street's level at the lot's back. The house stands its drop below y at the front, its door onto the uphill street in its back wall at y.",
  MOD: X.MOD, MOD_DIMS: X.MOD_DIMS, LOTS: X.LOTS, DROPS, RETAIN: X.RETAIN
};
fs.writeFileSync(path.join(__dirname, '..', 'atitlan-lots.json'), JSON.stringify(J, null, 1) + '\n');
console.log('wrote kits/xanadu/atitlan-lots.json');
