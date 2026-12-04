#!/usr/bin/env node
// node settlements/longsong/tests/test-gate-clear.js: no wild tree roots in the Great Gate's approach (P.plantable,
// P.GATE_CLEAR in src/40-ls-plan.js). The gate is at page (0, -205); from inside the gatehouse the view runs out over the
// forecourt apron to the bridge. Before 2026-12-04 the clear box ended at z -224, and the Godot case carried a cherry rooted
// at about (8, -229) whose crown hung over the apron, a blossom at (0, -248) and a fir at (-15, -266), all in that view
// (found by projecting the case's tree instances onto the gatehouse shot). Each check has a negative: the old box must fail.
var path = require('path'), fs = require('fs'), vm = require('vm');
var T = require('../../../tools/ktest.js')(__filename);
var HERE = path.join(__dirname, '..'), ROOT = path.join(HERE, '..', '..');
var ctx = { console: console, Math: Math, JSON: JSON, Object: Object, Array: Array, Set: Set, Map: Map, Error: Error, String: String,
  Number: Number, Infinity: Infinity, isFinite: isFinite, Float64Array: Float64Array, Float32Array: Float32Array, Int32Array: Int32Array,
  Uint8Array: Uint8Array, Uint32Array: Uint32Array, Int8Array: Int8Array, Uint16Array: Uint16Array };
ctx.globalThis = ctx; ctx.window = undefined; vm.createContext(ctx);
vm.runInContext(fs.readFileSync(path.join(ROOT, 'core', 'rand', '08-core-rand.js'), 'utf8'), ctx);
vm.runInContext('var LS;' + fs.readFileSync(path.join(HERE, 'src', '40-ls-plan.js'), 'utf8') + ';this.LS=LS;', ctx);
vm.runInContext(fs.readFileSync(path.join(HERE, 'src', '40b-ls-farms.js'), 'utf8'), ctx);
var P = ctx.LS, NEW = P.GATE_CLEAR, OLD = { hx: 19, z0: -224, z1: -195 };
// the roots of the three trees the gatehouse view showed, in page metres
var ROOTS = [[8, -229, 'the cherry'], [0, -248, 'the blossom'], [-15, -266, 'the fir']];

// with the clear box `box`, the approach's points where a wild plant may still root
function rooted(pts, box) {
  var keep = P.GATE_CLEAR; P.GATE_CLEAR = box;
  try { return pts.filter(function (p) { return P.plantable(p[0], p[1]) > 0; }); } finally { P.GATE_CLEAR = keep; }
}
// the approach: 23 m either side of the centre line (a crown of 5 m from there stays off the 19 m apron), gate to z -285
var APPROACH = [];
for (var z = -196; z >= -285; z -= 3) for (var x = -23; x <= 23; x += 2) APPROACH.push([x, z]);

T.ok('P.GATE_CLEAR is declared', NEW && NEW.hx >= 24 && NEW.z0 <= -285 && NEW.z1 >= -196, JSON.stringify(NEW));
T.ok('none of the three trees the view showed may root now', rooted(ROOTS, NEW).length === 0,
  rooted(ROOTS, NEW).map(function (r) { return r[2]; }).join(', ') || 'none');
T.neg('the old box let them root', function (box) { return rooted(ROOTS, box).length === 0; }, OLD, NEW);
T.ok('nothing may root anywhere in the gate approach', rooted(APPROACH, NEW).length === 0,
  rooted(APPROACH, NEW).slice(0, 4).map(function (p) { return '(' + p + ')'; }).join(' '));
T.neg('the old box left the approach plantable', function (box) { return rooted(APPROACH, box).length === 0; }, OLD, NEW);
// the rule is a box, not a blanket: the valley either side of it still plants
var SIDES = [[-60, -260], [60, -260], [-45, -300], [45, -300]];
T.ok('the valley beside the approach still plants', rooted(SIDES, NEW).length >= 2, rooted(SIDES, NEW).length + ' of ' + SIDES.length);
T.done();
