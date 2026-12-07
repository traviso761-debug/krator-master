#!/usr/bin/env node
/* kits/xanadu/tests/test-temple-lights.js: a temple's lights as records (extra/88wd-xt-temple-lights.js, XTEMPLE.lights;
   kits/qiblai/PLAN-GRAND-CHAPELS.md section 10). Over N seeds a tier (default 2000): the lights are plain data and the same for the
   same record; every rule holds (XTEMPLE.lightFaults: inside its room, burning in something the hall holds, the caps, every seat
   within reach of a lamp that always burns, the throne lit, the wall of lamps' count, electric only where wired). The eight grand
   chapels each carry their own light. Negatives, each a fault and its fix.
     node kits/xanadu/tests/test-temple-lights.js [N]  */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const X = require(path.join(__dirname, '..', 'extra', '88wd-xt-temple-lights.js'));
require(path.join(__dirname, '..', 'extra', '88wc-xt-grand.js'));
const XO = require(path.join(__dirname, '..', 'extra', '88v-xt-orders.js'));
const N = +process.argv[2] || 2000;
const seedOf = i => 1000003 * i + 17, ORD = [null].concat(XO.keys);

for (const tier of ['chapel', 'temple', 'great']) {
  const bad = []; let most = 0, shadows = 0;
  for (let i = 0; i < N; i++) {
    const R = X.temple({ seed: seedOf(i), tier, order: ORD[i % 9] || undefined, site: i % 5 === 0 ? 'qiblai' : undefined }), H = X.hall(R), L = X.lights(R, H);
    const f = X.lightFaults(R, L, H);
    if (f.length && bad.length < 6) bad.push(i + ': ' + f.slice(0, 2).join('; '));
    if (i < 40 && JSON.stringify(L) !== JSON.stringify(X.lights(X.temple({ seed: seedOf(i), tier, order: ORD[i % 9] || undefined, site: i % 5 === 0 ? 'qiblai' : undefined })))) bad.push(i + ': not the same twice');
    most = Math.max(most, L.hall.length); shadows = Math.max(shadows, L.sums.shadow);
  }
  T.ok(tier + ': every hall\'s lights keep the rules (' + N + ' seeds; at most ' + most + ' lights, ' + shadows + ' casting shadows)', !bad.length, bad.join(' | '));
}

/* the eight grand chapels */
const G = {}; for (const o of XO.keys) { const R = X.grand(o), H = X.hall(R); G[o] = { R, H, L: X.lights(R, H) }; }
const kinds = (L, k) => L.hall.concat(L.outside).filter(l => l.kind === k);
T.ok('the eight grand chapels keep the rules', XO.keys.every(o => !X.lightFaults(G[o].R, G[o].L, G[o].H).length), XO.keys.map(o => o + ': ' + X.lightFaults(G[o].R, G[o].L, G[o].H).join('; ')).join(' | '));
T.ok('every light has an id of its own across the eight', (() => { const s = new Set(); let n = 0; for (const o of XO.keys) for (const l of G[o].L.hall.concat(G[o].L.outside)) { s.add(l.id); n++; } return s.size === n; })());
T.ok('electric light in the History Monks\' and the Beacon\'s alone', XO.keys.every(o => G[o].L.hall.concat(G[o].L.outside).some(l => l.src === 'electric') === (o === 'saffron' || o === 'gold')));
T.ok('the Flashing Eye: the shaft falls on the Eye by day, and the flash at noon runs the nave', (() => { const s = kinds(G.crimson.L, 'shaft')[0], f = kinds(G.crimson.L, 'flash')[0], v = G.crimson.H.items.find(i => i.layer === 'focus' && i.kind !== 'image');
  return s && f && s.when === 'day' && s.shadow && Math.abs(s.aim[0] - v.x) < .01 && Math.abs(s.aim[2] - v.z) < .01 && f.when === 'noon' && f.aim[2] > G.crimson.H.nave.z1 - 4; })());
T.ok('the Library: a lamp at every reading stand, one a shelf', kinds(G.saffron.L, 'reading').length === G.saffron.H.shelves.length && kinds(G.saffron.L, 'reading').every(l => l.src === 'electric'));
T.ok('the Beacon: 365 flames on the walls, the beacon and its sweep over the city by night', G.gold.L.flames.filter(q => q[3] === .035).length === 365 && kinds(G.gold.L, 'beacon').length === 1
  && kinds(G.gold.L, 'sweep')[0].sweep > 0 && kinds(G.gold.L, 'beacon')[0].when === 'night' && kinds(G.gold.L, 'beacon')[0].y > X.heights(G.gold.R).sanctumTop);
T.ok('Viridian Thought: the light well over the Mother Bush, and the tea hearth', kinds(G.green.L, 'well').length === 1 && kinds(G.green.L, 'hearth').length === 1 && kinds(G.green.L, 'well')[0].when === 'day');
T.ok('the Iridescent Order: seven bands of colour by day, each its own, and the wall\'s glow outside by night', (() => { const g = kinds(G.turquoise.L, 'glass'); return g.length === 7 && new Set(g.map(l => l.colour)).size === 7 && g.every(l => l.when === 'day') && kinds(G.turquoise.L, 'spill').length === 3; })());
T.ok('the Azure Dream: the sleepers\' lamps are azure and low', kinds(G.blue.L, 'column').length > 0 && kinds(G.blue.L, 'column').every(l => l.src === 'azure' && l.power <= .5));
T.ok('every throne has its two lamps', XO.keys.every(o => kinds(G[o].L, 'altar').length === 2));
T.ok('a porch lamp either side of every street door', XO.keys.every(o => kinds(G[o].L, 'porch').length === 2 && kinds(G[o].L, 'porch').every(l => l.when === 'night')));

/* the Order's houses (extra/88we) */
{
  require(path.join(__dirname, '..', 'extra', '88we-xt-order-houses.js'));
  const lib = X.orderHouse('library'), HL = X.hall(lib), LL = X.lights(lib, HL), gj = X.orderHouse('gjar'), HG = X.hall(gj), LG = X.lights(gj, HG);
  T.ok('the Grand Library and the Gjar chapterhouse keep the lights\' rules', !X.lightFaults(lib, LL, HL).length && !X.lightFaults(gj, LG, HG).length, X.lightFaults(lib, LL, HL).concat(X.lightFaults(gj, LG, HG)).join('; '));
  T.ok('the Grand Library: an electric lamp at every shelf, on the gallery too', LL.hall.filter(l => l.kind === 'reading').length === HL.shelves.length && LL.hall.filter(l => l.kind === 'reading').every(l => l.src === 'electric')
    && LL.hall.filter(l => l.kind === 'reading' && l.y > 4).length === HL.shelves.filter(q => q.level).length);
  T.ok('the Gjar chapterhouse: a lamp at each watch desk, the lookout lantern lit by night', LG.hall.filter(l => l.kind === 'reading').length === 8 && LG.outside.some(l => l.kind === 'crown' && l.when === 'night'));
}
/* negatives: the check is "the lights are sound"; each fault breaks one rule, and the fix is the record's own lights */
const fresh = o => { const R = X.grand(o), H = X.hall(R); return { R, H, L: X.lights(R, H) }; };
const sound = q => !X.lightFaults(q.R, q.L, q.H).length;
const faulty = (o, f) => { const q = fresh(o); f(q); return q; };
T.neg('a light outside its room is caught', sound, faulty('crimson', q => { q.L.hall[0].x = q.H.sanctum.x1 + 3; }), fresh('crimson'));
T.neg('a light with nothing to burn in is caught', sound, faulty('crimson', q => { q.L.hall[0].from = 'xanadu_court_no_such_lamp'; }), fresh('crimson'));
T.neg('electric light in an unwired hall is caught', sound, faulty('crimson', q => { q.L.hall.find(l => l.kind === 'column').src = 'electric'; }), fresh('crimson'));
T.neg('seats left in the dark are caught', sound, faulty('crimson', q => { q.L.hall = q.L.hall.filter(l => l.kind !== 'column' && l.kind !== 'tree'); }), fresh('crimson'));
T.neg('a dark throne is caught', sound, faulty('crimson', q => { q.L.hall = q.L.hall.filter(l => l.room !== 'sanctum' || l.when !== 'always' || l.kind === 'bounce'); }), fresh('crimson'));
T.neg('a wall of lamps short of its count is caught', sound, faulty('gold', q => { q.L.flames = q.L.flames.filter((f, k) => f[3] !== .035 || k % 9); }), fresh('gold'));
T.neg('too many shadow casters are caught', sound, faulty('crimson', q => { for (const l of q.L.hall) l.shadow = true; }), fresh('crimson'));
T.done();
