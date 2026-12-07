// The cast heads' fragment against the meshes it was packed from: every head and level decodes to the same triangles
// (to the quantum), closed-eyed, in the generator's frame, and the seed picks are spread and held to a sex on request.
//   node kits/eternian/heads/test-cast.js        exits 1 on a failure
const fs = require('fs'), path = require('path');
const R = path.resolve(__dirname, '../../..');
eval(fs.readFileSync(path.join(R, 'core/rand/08-core-rand.js'), 'utf8'));
eval(fs.readFileSync(path.join(__dirname, '..', 'src', '42b-et-head-cast.js'), 'utf8'));
let fails = 0;
const ok = (c, m) => { console.log((c ? 'ok   ' : 'FAIL ') + m); if (!c) fails++; };
ok(ET_CAST_HEADS.length === 12, ET_CAST_HEADS.length + ' heads');
const castDir = path.join(__dirname, 'cast');
for (const h of ET_CAST_HEADS) {
  for (const [lv, file] of [['planar', 'planar'], ['lo', '400']]) {
    const G = etCastHeadGeo(h.id, lv), n = G.pos.length / 9;
    let ys = [Infinity, -Infinity];
    for (let i = 1; i < G.pos.length; i += 3) { ys[0] = Math.min(ys[0], G.pos[i]); ys[1] = Math.max(ys[1], G.pos[i]); }
    let detail = '';
    const src = path.join(castDir, 'mpfb-head-' + h.id + '-' + file + '.json');
    if (fs.existsSync(src)) {          /* the source meshes are not committed: checked where they were just made */
      const P = JSON.parse(fs.readFileSync(src, 'utf8')).pos;
      let err = P.length === G.pos.length ? 0 : Infinity;
      for (let i = 0; i < P.length && err < Infinity; i++) err = Math.max(err, Math.abs(P[i] - G.pos[i]));
      ok(err <= 0.5 / ET_CAST_Q + 1e-9, h.id + ' ' + lv + ' matches its source (max error ' + err.toExponential(2) + ')');
    }
    ok(n === h[lv].n && G.eyes === 'closed' && Math.abs(ys[0] + 0.16) < 0.01 && ys[1] > 0.94 && ys[1] < 1.03 && Math.abs(ys[1] - h[lv].top) < 1e-3,   /* decimation moves the crown a little: each level's top says where */
       h.id + ' ' + lv + ': ' + n + ' triangles, y ' + ys[0].toFixed(3) + ' to ' + ys[1].toFixed(3));
  }
  ok(h.seat.w > 0.2 && h.seat.zf > 0.25 && h.seat.zb < -0.12 && h.seat.brow > 0.3, h.id + ' seat ' + JSON.stringify(h.seat));
}
const hits = new Array(12).fill(0);
for (let s = 0; s < 1200; s++) hits[etCastPick(s)]++;
ok(Math.min(...hits) > 50, 'etCastPick spreads 1200 seeds over all twelve (' + hits.join(' ') + ')');
let held = true;
for (let s = 0; s < 200; s++) held = held && ET_CAST_HEADS[etCastPick(s, {sex: 'w'})].sex === 'w';
ok(held, 'etCastPick holds to sex w');
ok(etCastPick(0) === etCastPick(0) && etCastHeadGeo(99) === null, 'a pick is stable; a missing head is null');
process.exit(fails ? 1 : 0);
