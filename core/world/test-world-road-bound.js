// node core/world/test-world-road-bound.js: a carriageway stays level at its road's height where another road's bank crosses its
// envelope (41-world-fields.js bound). Erehwon's farm track s57bkv9741/road/2 ran 13.4 m from road/3 and 15.6 m below it on edit
// 5.1e50's scarp; road/3's bank floor (-176.0) stood over the track's level (-184.52), the two envelopes crossed (lo > hi), and the
// land took their mean: the track's ground 4.26 m over its carriageway (xanadu-oidong-highrift, 'highways lie on the land', 2026-12-05).
// Each check is paired with its negative (tools/ktest.js).
'use strict';
const fs = require('fs'), path = require('path');
const T = require('../../tools/ktest.js')(__filename);
const src = fs.readFileSync(path.join(__dirname, '41-world-fields.js'), 'utf8');
const lerp = (a, b, t) => a + (b - a) * t, smooth = (a, b, x) => { let t = (x - a) / (b - a); t = t < 0 ? 0 : t > 1 ? 1 : t; return t * t * (3 - 2 * t); };
/* the shipped bound(), lifted from the fragment whole (it reads lerp and smooth, as above) */
const a = src.indexOf('function bound(h,o){'), b = src.indexOf('\n// the distance (m) from (x,z) to the nearest road', a);
T.ok('41-world-fields.js holds bound()', a >= 0 && b > a);
const bound = new Function('lerp', 'smooth', src.slice(a, b) + '\nreturn bound;')(lerp, smooth);
/* the old rule, the fault: crossed envelopes give the mean, on a carriageway too */
const boundMean = (h, o) => { const c = o.lo > o.hi ? (o.lo + o.hi) / 2 : h < o.lo ? o.lo : h > o.hi ? o.hi : h; return lerp(h, c, o.w); };

/* road/2's station 150: on its carriageway (d 0, hw 3, e -184.52); road/3's bank floor at 13.4 m is -176.00 */
const st150 = { w: 1, d: 0, hw: 3, e: -184.52, lo: -176.0, hi: -184.52, span: false };
const onRoad = f => Math.abs(f(-165.06, st150) - st150.e) <= 0.3;
T.neg('a carriageway is level at its own road where another road\'s bank crosses its envelope', onRoad, boundMean, bound);

/* past the carriageway's edge the crossed envelopes still give the land their mean (between two roads at different heights) */
const off = Object.assign({}, st150, { d: 12 });
T.ok('12 m out (past the edge and the 4.5 m ease) the land is the envelopes\' mean', Math.abs(bound(-165, off) - (-180.26)) < 1e-9, bound(-165, off).toFixed(3));
/* continuous across the ease: no step at the carriageway's edge */
let worst = 0;
for (let d = 0; d < 12; d += 0.05) worst = Math.max(worst, Math.abs(bound(-165, Object.assign({}, st150, { d: d + 0.05 })) - bound(-165, Object.assign({}, st150, { d }))));
T.ok('the land eases from the carriageway to the mean with no step (under 0.2 m per 5 cm)', worst < 0.2, worst.toFixed(3));

/* a bridge's deck is not ground: under it the crossed envelopes keep their mean */
const deck = Object.assign({}, st150, { span: true });
T.ok('under a bridge\'s deck the land is the envelopes\' mean, not the deck', Math.abs(bound(-165, deck) - (-180.26)) < 1e-9);
/* envelopes that do not cross: the land held between them, as before */
const plain = { w: 1, d: 30, hw: 3, e: -100, lo: -110, hi: -90, span: false };
T.ok('uncrossed envelopes hold the land between them, unchanged', bound(-80, plain) === -90 && bound(-120, plain) === -110 && bound(-95, plain) === -95);
T.done();
