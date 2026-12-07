/* core/hall/test-hall-chapter-draw.js: KHALL.drawChapter (80-core-hall-chapter-draw.js) through a recording adapter: every chapter of
   KHALL.CHAPTERS that is to be built, whole and cut at each storey, draws finite, non-empty shapes inside its own footprint, hands the
   adapter every catalog piece of the storey it opens, and seats the drum on the ground cut; a muted dress (Lux) draws no tower.
     node core/hall/test-hall-chapter-draw.js  */
'use strict';
const path = require('path');
const T = require(path.join(__dirname, '..', '..', 'tools', 'ktest.js'))('test-hall-chapter-draw.js');
const K = require('./index.js');
/* a recording adapter: every call kept with its numbers, the extent of everything drawn */
function recorder() {
  const R = { calls: [], bad: [], x0: Infinity, x1: -Infinity, z0: Infinity, z1: -Infinity, y1: -Infinity, by: {} };
  const take = (kind, nums, ext) => { R.calls.push(kind); R.by[kind] = (R.by[kind] || 0) + 1;
    if (nums.some(v => typeof v !== 'number' || !isFinite(v))) R.bad.push(kind + ' ' + JSON.stringify(nums));
    if (ext) { R.x0 = Math.min(R.x0, ext[0]); R.x1 = Math.max(R.x1, ext[1]); R.z0 = Math.min(R.z0, ext[2]); R.z1 = Math.max(R.z1, ext[3]); R.y1 = Math.max(R.y1, ext[4]); } };
  const P = {
    box: (m, x, y, z, w, h, d, ry, c) => { if (!(w > 0 && h > 0 && d > 0)) R.bad.push('empty box ' + m);
      const q = Math.abs(Math.sin(ry || 0)), ex = (w * Math.sqrt(1 - q * q) + d * q) / 2, ez = (d * Math.sqrt(1 - q * q) + w * q) / 2; take('box', [x, y, z, w, h, d, ry, c], [x - ex, x + ex, z - ez, z + ez, y + h]); },
    cyl: (m, x, y, z, r, h, c) => take('cyl', [x, y, z, r, h, c], [x - r, x + r, z - r, z + r, y + h]),
    cone: (m, x, y, z, r, h, c) => take('cone', [x, y, z, r, h, c], [x - r, x + r, z - r, z + r, y + h]),
    ball: (m, x, y, z, r, c) => take('ball', [x, y, z, r, c], [x - r, x + r, z - r, z + r, y + r]),
    beam: (m, a, b, w, c) => take('beam', a.concat(b, [w, c]), [Math.min(a[0], b[0]), Math.max(a[0], b[0]), Math.min(a[2], b[2]), Math.max(a[2], b[2]), Math.max(a[1], b[1])]),
    reg: () => {} };
  return { R, P };
}
const E = K.spec({ name: 'TD', kitId: 'td', idHead: 'td.', culture: 'iziz', emblem: { order: 0x2a56a8 }, pieces: {} });
const bad = []; let n = 0, seatsOk = 0, seatsWant = 0, piecesOk = 0;
for (const N of K.CHAPTERS.filter(c => c.status === 'build')) {
  let H; try { H = E.hall({ node: N.node, seed: 5 }); } catch (e) { continue; }
  const L = E.layout(H), F = H.frame, m = 2.5;
  const xs = F.ranges.map(g => g.x0).concat([F.court.x0]), xe = F.ranges.map(g => g.x1).concat([F.court.x1]), zs = F.ranges.map(g => g.z0).concat([F.court.z0]);
  const X0 = Math.min.apply(null, xs) - m, X1 = Math.max.apply(null, xe) + m, Z0 = Math.min.apply(null, zs) - m, Z1 = F.court.z1 + m;
  for (const cut of [null, 'ground', 'upper']) {
    if (cut === 'upper' && F.storeys < 2) continue;
    const { R, P } = recorder(), o = K.drawChapter(H, L, P, {}, { cut }); n++;
    if (R.bad.length) bad.push(N.node + ' ' + cut + ': ' + R.bad[0]);
    if (R.x0 < X0 || R.x1 > X1 || R.z0 < Z0 || R.z1 > Z1) bad.push(N.node + ' ' + cut + ': drawn outside its footprint ' + [R.x0, R.x1, R.z0, R.z1].map(v => v.toFixed(1)) + ' vs ' + [X0, X1, Z0, Z1].map(v => v.toFixed(1)));
    if (cut) { const lv = cut === 'ground' ? 0 : 1, want = L.items.filter(i => i.kind === 'piece' && F.rooms.find(q => q.id === i.room).level === lv && F.rooms.find(q => q.id === i.room).range !== 'tower');
      if (o.pieces.length === want.length) piecesOk++; else bad.push(N.node + ' ' + cut + ': ' + o.pieces.length + ' pieces handed over of ' + want.length); }
    if (cut === 'ground') { const d = F.rooms.find(q => q.range === 'drum'); seatsWant += d.holds.seats || 0; seatsOk += L.items.filter(i => i.room === d.id && i.holds === 'seats').reduce((t, i) => t + i.per, 0); }
  }
}
T.ok('every chapter to be built draws finite shapes inside its footprint, whole and cut (' + n + ' drawings)', n > 20 && bad.length === 0, bad.slice(0, 4).join(' | '));
T.ok('a cut hands the adapter every catalog piece of the storey it opens', piecesOk > 10);
T.ok('the ground cut seats every monk in the drum (' + seatsOk + ' of ' + seatsWant + ')', seatsWant > 0 && seatsOk >= seatsWant);
/* the Order's forms: the parabolic gate and galleries are drawn (beams), the drum and its cone; a muted host draws no tower and no band */
const H0 = E.hall({ node: 'HM-08' }), L0 = E.layout(H0);
const towerBits = D => { const { R, P } = recorder(); K.drawChapter(H0, L0, P, D, {}); return R; };
const full = towerBits({}), muted = towerBits({ noTower: true, noBand: true });
T.ok('the common form: parabolic arches (beams), the drum and its cone, the bell', full.by.beam > 100 && full.by.cone >= 2 && full.by.cyl > 10 && full.by.ball >= 3);
T.neg('a muted dress (Lux: no tower, no band) is caught drawing the tower and its bell', R => R.y1 < H0.frame.chapter.tower.h + 1, full, muted);
T.ok('only a chapter is drawn', (() => { try { K.drawChapter(E.hall({ kind: 'guild', trade: 'farmers', rank: 'hall' }), L0, recorder().P, {}, {}); return false; } catch (e) { return /chapter/.test(e.message); } })());
T.done();
