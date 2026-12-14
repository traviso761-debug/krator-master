#!/usr/bin/env node
/* Draws the Launch's wreckage field (TSCRASH, src/88u) as a plan: node kits/tin-skulls/tools/field_plan.js [out.svg]
   (default kits/tin-skulls/FIELD-PLAN.svg). Above, the vehicle standing, cut at its joints, each section in the colour it
   lies in below; below, the field in plan, s along the path from the crater (left) to the bridge (right), n across it. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
global.window = global;
load('core/rand/08-core-rand.js');
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
load('kits/tin-skulls/src/88p-ts-mod-record.js'); load('kits/tin-skulls/src/88q-ts-fixed-record.js'); load('kits/tin-skulls/src/88u-ts-crash-record.js');
const C = TSCRASH, F = C.FIELD, V = C.V;
const SC = .24, NX = 1.6, X0 = 150, W = Math.round(F.length * SC + 250), Y0 = 470, H = 760;   /* 1 px = 4.2 m along; n drawn 1.6x */
const X = s => X0 + s * SC, Y = n => Y0 - n * SC * NX;
const COL = { engine: '#7a5a3a', crumple: '#9a7a52', 'ring-140-200': '#5b8bb0', 'ring-200-260': '#4f7aa8', hq: '#c0392b', 'ring-410-470': '#6a9a5a', 'ring-470-540': '#5a8a4a', 'ring-540-600': '#4a7a3a', shroud: '#8e44ad' };
const o = [];
o.push(`<svg xmlns="http://www.w3.org/2000/svg" width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" font-family="Georgia, serif" font-size="12">`);
o.push(`<rect width="${W}" height="${H}" fill="#efe6d2"/>`);
o.push(`<text x="${X0}" y="28" font-size="20" fill="#2a2418">The Launch's wreckage field: a tail-first failed return, ${C.CRASH.v0} m/s on a ${Math.round(C.CRASH.path * 180 / Math.PI)} degree path</text>`);
o.push(`<text x="${X0}" y="48" fill="#4a4030">${C.PARTS.length} parts, ${(C.MASS / 1e6).toFixed(2)} million tonnes, every one placed once (TSCRASH.audit clean). Engines in the crater at 0 km, the bridge in the shroud at ${(F.length / 1000).toFixed(1)} km. Across the path drawn ${NX}x.</text>`);
/* the standing vehicle, lying along the top as it would fall, tail left */
const vy = 120, vs = .62, vx = y => X0 + (y - V.SKY0) * vs;
o.push(`<text x="${X0}" y="${vy - 52}" fill="#2a2418">The vehicle (87-launch.js), tail left, cut at its joints: each section in the colour it lies in below</text>`);
const prof = []; for (let y = V.BY0; y <= V.BY1; y += 8) prof.push([y, C.rB(y)]);
const secOf = y => C.SECTIONS.find(s => y >= s.y0 && y < s.y1) || C.SECTIONS[C.SECTIONS.length - 1];
for (const S of C.SECTIONS) {
  const ys = []; for (let y = Math.max(S.y0, V.BY0); y <= Math.min(S.y1, V.BY1); y += 4) ys.push(y);
  if (S.id === 'engine') o.push(`<polygon points="${vx(V.SKY0)},${vy - 242 * vs * .18} ${vx(V.SKY1)},${vy - C.rB(V.SKY1) * vs * .18} ${vx(V.SKY1)},${vy + C.rB(V.SKY1) * vs * .18} ${vx(V.SKY0)},${vy + 242 * vs * .18}" fill="${COL.engine}"/>`);
  if (S.id === 'shroud') { const pts = []; for (let y = V.SY0; y <= V.SY1; y += 5) pts.push([vx(y), vy - C.rS(y) * vs * .18]); for (let y = V.SY1; y >= V.SY0; y -= 5) pts.push([vx(y), vy + C.rS(y) * vs * .18]);
    o.push(`<polygon points="${pts.map(p => p.join(',')).join(' ')}" fill="${COL.shroud}"/><line x1="${vx(V.SY1)}" y1="${vy}" x2="${vx(V.STIP)}" y2="${vy}" stroke="${COL.shroud}" stroke-width="2"/>`);
    o.push(`<rect x="${vx(V.bridge.y0)}" y="${vy - 6}" width="${(V.bridge.y1 - V.bridge.y0) * vs}" height="12" fill="#f4d03f"/><text x="${vx(V.bridge.y0)}" y="${vy - 30}" fill="#2a2418">bridge</text>`); continue; }
  if (!ys.length) continue;
  const top = ys.map(y => [vx(y), vy - C.rB(y) * vs * .18]), bot = ys.slice().reverse().map(y => [vx(y), vy + C.rB(y) * vs * .18]);
  o.push(`<polygon points="${top.concat(bot).map(p => p.join(',')).join(' ')}" fill="${COL[S.id] || '#999'}"/>`);
}
for (const j of C.CRASH.joints) o.push(`<line x1="${vx(j)}" y1="${vy - 30}" x2="${vx(j)}" y2="${vy + 30}" stroke="#2a2418" stroke-dasharray="3,2"/><text x="${vx(j) - 10}" y="${vy + 44}" font-size="10">${j}</text>`);
V.TERR.forEach(t => o.push(`<line x1="${vx(t)}" y1="${vy - C.rB(t) * vs * .18 - 4}" x2="${vx(t)}" y2="${vy + C.rB(t) * vs * .18 + 4}" stroke="#e67e22" stroke-width="2"/>`));
o.push(`<text x="${vx(130)}" y="${vy + 60}" font-size="10" fill="#4a4030">skirt, plug, bells</text><text x="${vx(300)}" y="${vy + 60}" font-size="10" fill="#c0392b">the HQ section (y 260-410)</text><text x="${vx(150)}" y="${vy - 30}" font-size="10" fill="#e67e22">terraces</text>`);
/* the field */
o.push(`<line x1="${X(0)}" y1="${Y0}" x2="${X(F.length)}" y2="${Y0}" stroke="#b8a67e" stroke-dasharray="8,6"/>`);
for (let km = 0; km * 1000 <= F.length + 1; km++) o.push(`<line x1="${X(km * 1000)}" y1="${H - 40}" x2="${X(km * 1000)}" y2="${H - 30}" stroke="#2a2418"/><text x="${X(km * 1000) - 10}" y="${H - 16}">${km} km</text>`);
o.push(`<line x1="${X(0)}" y1="${H - 35}" x2="${X(F.length)}" y2="${H - 35}" stroke="#2a2418"/>`);
o.push(`<ellipse cx="${X(0)}" cy="${Y0}" rx="${F.crater.long * SC}" ry="${F.crater.r * SC * NX}" fill="#cdbb92" stroke="#8a7650"/>`);
o.push(`<ellipse cx="${X(-90 * .3)}" cy="${Y(70)}" rx="${46 * SC}" ry="${46 * SC * NX}" fill="#5a8a96"/><text x="${X(-60)}" y="${Y(-F.crater.r) + 22}" fill="#2a2418">the crater, ${F.crater.r} m, and the spring</text>`);
const rect = (q, w, l, col, op, stroke) => { const cx = X(q.s), cy = Y(q.n), a = (q.yaw || 0) * 180 / Math.PI;
  return `<rect x="${cx - l * SC / 2}" y="${cy - w * SC * NX / 2}" width="${l * SC}" height="${w * SC * NX}" fill="${col}" fill-opacity="${op}" ${stroke ? `stroke="${stroke}" stroke-width="1.5"` : ''} transform="rotate(${-a} ${cx} ${cy})"/>`; };
for (const q of F.pieces) {
  if (q.kind === 'engine') o.push(`<circle cx="${X(q.s)}" cy="${Y(q.n)}" r="${242 * SC}" fill="${COL.engine}" fill-opacity=".85"/><text x="${X(q.s) - 30}" y="${Y(q.n) + 4}" fill="#fff">engines</text>`);
  else if (q.kind === 'crumple') o.push(rect(q, 150, 90, COL.crumple, .9));
  else if (q.kind === 'ring') o.push(rect(q, 2 * q.r * (1 - q.bury * .5), q.length, COL[q.id] || '#888', .9));
  else if (q.kind === 'shroud') { o.push(rect(q, 2 * q.r, 200, COL.shroud, .9)); o.push(`<circle cx="${X(q.s) + 60 * SC}" cy="${Y(q.n)}" r="5" fill="#f4d03f"/><text x="${X(q.s) - 120}" y="${Y(q.n) - 40}" fill="#2a2418">the bridge, in the shroud</text>`); }
  else if (q.kind === 'mast') o.push(`<line x1="${X(q.s)}" y1="${Y(q.n)}" x2="${X(q.s) + 38 * SC * Math.cos(q.yaw)}" y2="${Y(q.n) - 38 * SC * NX * Math.sin(q.yaw)}" stroke="${COL.shroud}" stroke-width="2"/>`);
  else if (q.kind === 'terrace') o.push(rect(q, q.pr + 4, 2 * C.rB(152) * q.arc, '#e67e22', .85));
  else if (q.kind === 'shroud-panel') o.push(rect(q, 60, 200, COL.shroud, .45, COL.shroud));
  else if (q.kind === 'panel') { const ov = F.overhangs.some(h => h.piece === q.id);
    o.push(rect(q, q.chord, q.length, ov ? '#27ae60' : q.rest === 'flat' ? '#b0a690' : '#8f8570', ov ? .9 : .8, ov ? '#145a32' : null)); }
}
for (const S of C.SECTIONS.slice(1)) { const q = F.pieces.find(p => p.id === S.id); if (S.id === 'shroud') continue;
  o.push(`<text x="${X(q.s) - 24}" y="${Y(q.n) + (S.id === 'hq' ? -q.r * SC * NX - 10 : q.r * SC * NX + 16)}" font-size="11" fill="${COL[S.id]}">${S.id === 'hq' ? 'THE HQ' : 'y ' + S.y0 + '-' + S.y1}</text>`); }
/* the legend */
const lg = [['#27ae60', `hull panel overhang with head room (${F.overhangs.length}; room for about ${F.overhangs.reduce((a, h) => a + h.homes, 0)} households)`], ['#8f8570', 'hull panel, vault or lean, too low to live under'], ['#b0a690', 'hull panel lying flat'], ['#e67e22', 'a torn terrace'], [COL.shroud, 'shroud and its panels'], [COL.hq, 'the HQ section']];
lg.forEach((l, i) => o.push(`<rect x="${X0 + (i % 3) * 470}" y="${H - 100 + Math.floor(i / 3) * 22}" width="14" height="14" fill="${l[0]}"/><text x="${X0 + 20 + (i % 3) * 470}" y="${H - 88 + Math.floor(i / 3) * 22}">${l[1]}</text>`));
o.push('</svg>');
const out = process.argv[2] || path.join(__dirname, '..', 'FIELD-PLAN.svg');
fs.writeFileSync(out, o.join('\n') + '\n', 'utf8');
console.log('wrote ' + path.relative(ROOT, out) + ' (' + W + 'x' + H + ')');
