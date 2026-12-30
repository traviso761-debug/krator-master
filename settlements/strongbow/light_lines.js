// The sun's way into Strongbow by its mirrors (HANDOFF-STRONGBOW-INTERIOR-2026-12-30.md, section 9): which of the lip's heliostats still stand, how far down
// each can see past the plateau's edge, and from where on that edge a mirror would throw the morning's sun on a place below, past what still stands of the arcology.
//   node settlements/strongbow/light_lines.js                    the mirrors, and the usual places
//   node settlements/strongbow/light_lines.js -34 238 132        one place of your own, in the page's metres (x along the face, y over the foot, z out of it)
// Reads the arcology's plan and its ruin (kits/ancients/targets/strongbow/8aw0-strongbow-plan.js). A line is walked in 1,200 steps; what it can end on: the face, the
// Nock, the Spine's drums and terraces that stand. The town's own pieces (the lifts' frames, the rings' roofs) are not in it.
// With rays against everything that is built, in Godot: godot/strongbow/tools/stand_in_cliff.tscn, --beam (SHELL-AS-BUILT.md, section 7).
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..');
const ctx = {Math, console, JSON};
vm.createContext(ctx);
for (const f of ['core/rand/08-core-rand.js', 'kits/ancients/targets/strongbow/8aw0-strongbow-plan.js'])
  vm.runInContext(fs.readFileSync(path.join(ROOT, f), 'utf8') + '\n;this.STRONGBOW=typeof STRONGBOW!=="undefined"?STRONGBOW:this.STRONGBOW;', ctx, {filename: f});
const P = ctx.STRONGBOW.plan(), R = ctx.STRONGBOW.ruin(P), F = P.frame, N = P.nock, HL = ctx.STRONGBOW.DIM.HELIO;
const K = 0.6919;                                       // the page's metres to the open world's (the mount's design_k)
const SUN = 2 * 0.0046251;                              // the sun's width as the sky draws it, radians (godot/shaders/atmos_sky.gdshaderinc, `rs`)
const lost = new Map(R.helio.map(q => [q.id, q])), sound = P.helio.filter(m => !lost.has(m.id));
const mix = (a, b, f) => a.map((v, i) => v + (b[i] - v) * f);

/** the lowest point of the tower (its middle line, x 0, z 80) that a mirror sees over the rim gallery and the plateau's edge */
function lowest(at) {
  for (let y = 960; y > 400; y--) {
    let clear = true;
    for (let s = 1; s < 200 && clear; s++) {
      const [x, h, z] = mix(at, [0, y, 80], s / 200);
      const rim = x > -800 && x < -200 && z > -86 && z < -50 && h < 928;
      const ground = h < 900 && Math.abs(x) > 95 && z < F.faceZ(x, h);
      clear = !(rim || ground);
    }
    if (!clear) return y + 1;
  }
  return 400;
}

const front = x => 40 + (N.zc - 40) * (1 - Math.min(1, Math.abs(x) / N.wx) ** 2);       // the Nock's outer edge
const stands = q => R.spineGone.indexOf(q.id) < 0;
const drums = P.drums.filter(stands), terraces = P.saucers.filter(stands);
/** what a line from a to b ends on, '' when it arrives. `whole`: with the Nock's east wing still up, as the Ancients had it */
function met(a, b, whole) {
  for (let s = 1; s < 1200; s++) {
    const f = s / 1200, [x, y, z] = mix(a, b, f);
    if (y < 900 && Math.abs(x) > 95 && z < F.faceZ(x, y) - 0.5) return 'the face';
    if (y > N.y - 2 && y < N.y + N.th && x > -N.wx && x < (whole ? N.wx : 95) && z < front(x)) return 'the Nock';
    if (f >= 0.985) continue;                           // (the place itself lies on a terrace)
    for (const d of drums) if (y > d.at[1] && y < d.at[1] + d.h && Math.hypot(x - d.at[0], z - d.at[2]) < d.r) return d.id;
    for (const t of terraces) if (Math.abs(y - t.at[1]) < 3 && Math.hypot(x - t.at[0], z - t.at[2]) < t.r) return t.id;
  }
  return '';
}

const edge = x => [x, 906, F.faceZ(x, 900) + 3];        // a mirror three metres out from the edge, six over it
// the morning's sun at the equinox, height and side of the face's outward way (godot/strongbow/tools/stand_in_cliff.gd --sun). The plateau has it from sunrise; the face not before a quarter to one
const MORNING = [[7, 7, -178], [9, 20, -150], [11, 28, -118]];
/** how much of a mirror's width is left when it is turned to throw the sun from a to p: the cosine of half the angle between the two */
function turned(a, p, high, side) {
  const r = Math.PI / 180, s = [Math.cos(high * r) * Math.sin(side * r), Math.sin(high * r), Math.cos(high * r) * Math.cos(side * r)];
  const t = p.map((v, i) => v - a[i]), l = Math.hypot(...t);
  return Math.sqrt((1 + s.reduce((n, v, i) => n + v * t[i] / l, 0)) / 2);
}
function reach(name, p) {
  const from = [], stops = {};
  let wing = 0;
  for (let x = 100; x <= 800; x += 10) {
    const m = met(edge(x), p, false);
    if (m) { stops[m] = (stops[m] || 0) + 1; continue; }
    from.push(x);
    if (met(edge(x), p, true)) wing++;
  }
  if (!from.length) { console.log(`  ${name}: from nowhere on the edge (${JSON.stringify(stops)})`); return; }
  const a = edge(from[0]), flat = Math.hypot(a[0] - p[0], a[2] - p[2]), far = Math.hypot(flat, a[1] - p[1]) * K;
  // one mirror's patch, square to its light, and what of the sun is in it
  const lit = MORNING.map(([hour, high, side]) => {
    const c = turned(a, p, high, side), w = HL.w * K + far * SUN, h = HL.h * K * c + far * SUN;
    return {hour, w, h, share: HL.w * K * HL.h * K * c / (w * h)};
  });
  console.log(`  ${name}: from x ${from[0]} to ${from[from.length - 1]} (${from.length} of 71 places); ${far.toFixed(0)} m of ours from the nearest, coming down at ${(Math.atan2(a[1] - p[1], flat) * 180 / Math.PI).toFixed(0)} degrees;` +
    ` one mirror's patch ${lit[1].w.toFixed(0)} x ${lit[1].h.toFixed(0)} m with ${lit.map(q => (q.share * 100).toFixed(0)).join(', ')} % of the sun at ${lit.map(q => q.hour).join(', ')} o'clock;` +
    ` ${wing} of the places would have been cut off by the Nock's east wing`);
}

const own = process.argv.slice(2).map(Number);
if (own.length === 3 && own.every(Number.isFinite)) reach(own.join(', '), own);
else {
  const low = sound.map(m => lowest(m.at)).sort((a, b) => a - b);
  console.log(`the lip's mirrors: ${P.helio.length} set up; ${sound.length} stand as they were set (${sound.filter(m => m.grp === 'e').length} east of the crown, ${sound.filter(m => m.grp !== 'e').length} on the rim gallery's roof),` +
    ` ${R.helio.filter(q => !q.fallen).length} askew, ${R.helio.filter(q => q.fallen).length} fallen`);
  console.log(`the lowest point of the tower that one of those standing sees past the edge: ${low[0]} m over the foot at best, ${low[low.length >> 1]} in the middle, ${low[low.length - 1]} at worst (the lip is at 900)`);
  console.log('a mirror at the very edge, east of the crown, reaches:');
  const T3 = [-34, 83.87], ring = deg => [T3[0] + 48.4 * Math.cos(deg * Math.PI / 180), 238.3, T3[1] + 48.4 * Math.sin(deg * Math.PI / 180)];
  reach('T3, the outer deck at the front', [-34, 236, 142]);
  reach('T3, the deck\'s east side', [24, 236, 104]);
  for (const deg of [60.66, 72.66, 84.66, 96.66]) reach(`T3's ring, the roof of room ${Math.round((deg - 0.66) / 12)}`, ring(deg));
  reach('T2, the deck at the front', [-34, 176, 134]);
  reach('T1, the deck at the front', [0, 114, 186]);
  reach('the lobby\'s roof, its front', [0, 37, 178]);
  reach('the plaza', [0, 3, 230]);
}
