// The cast statues' fragment (43b-et-statue-cast.js): every statue decodes to the meshes it was packed from (to the
// quantum, where they are at hand), stands in the kit's frame (soles at y 0, crown at 1, the face toward +z), keeps a
// head frame whose seat is a head's, and the figure generator draws a statue for each of their poses, crowned on its
// own head, while 'seat', 'lintel' and open eyes stay the generator's.
//   node kits/eternian/heads/test-statues.js        exits 1 on a failure
const fs = require('fs'), path = require('path');
const R = path.resolve(__dirname, '../../..'), S = path.join(__dirname, '..', 'src');
for (const f of [path.join(R, 'core/rand/08-core-rand.js'), path.join(S, '42-et-head.js'), path.join(S, '42b-et-head-cast.js'),
                 path.join(S, '43b-et-statue-cast.js')]) (0, eval)(fs.readFileSync(f, 'utf8'));
let fails = 0;
const ok = (c, m) => { console.log((c ? 'ok   ' : 'FAIL ') + m); if (!c) fails++; };
const kitDir = path.join(__dirname, 'statues', 'kit');
ok(ET_STATUES.length >= 20, ET_STATUES.length + ' statues, poses ' + ET_STATUE_POSES.join(' '));
ET_STATUES.forEach((s, k) => {
  const G = etStatueGeo(k), n = G.pos.length / 9;
  let lo = [1e9, 1e9, 1e9], hi = [-1e9, -1e9, -1e9];
  for (let i = 0; i < G.pos.length; i += 3) for (let c = 0; c < 3; c++) { lo[c] = Math.min(lo[c], G.pos[i + c]); hi[c] = Math.max(hi[c], G.pos[i + c]); }
  const src = path.join(kitDir, s.person + '-' + s.pose + '-deco.json');
  if (fs.existsSync(src)) {                /* the statues are not committed: checked where they were just made */
    const D = JSON.parse(fs.readFileSync(src, 'utf8')), h = D.head, crown = h.O[2] + h.U[2] * h.H;
    const P = D.pos.slice(0, (D.parts.body + D.parts.robe) * 9);
    let err = P.length === G.pos.length ? 0 : Infinity;
    for (let i = 0; i < P.length && err < Infinity; i += 3) {
      const q = [P[i] / crown, P[i + 2] / crown, -P[i + 1] / crown];
      for (let c = 0; c < 3; c++) err = Math.max(err, Math.abs(q[c] - G.pos[i + c]));
    }
    ok(err <= 0.5 / ET_STATUE_Q + 1e-6, s.id + ' matches its source (max error ' + err.toExponential(2) + ')');
  }
  const h = s.head, top = h.O[1] + h.U[1] * h.H;
  ok(n === s.n && Math.abs(lo[1]) < .01 && Math.abs(top - 1) < 1e-3 && hi[1] < 1.25 && h.U[1] > .85 && h.F[2] > .8 &&
     h.H > .1 && h.H < .16 && h.seat.w > .25 && h.seat.zf > h.seat.zb,
     s.id + ': ' + n + ' tris, y ' + lo[1].toFixed(3) + ' to ' + hi[1].toFixed(3) + ', head ' + h.H.toFixed(3) + ' tall, up ' + h.U.map(v => v.toFixed(2)));
});
for (const pose of ET_STATUE_POSES) {
  const hits = new Set();
  for (let s = 0; s < 200; s++) { const k = etStatuePick(s, {pose}); hits.add(k); }
  const pool = ET_STATUES.filter(s => s.pose === pose).length;
  ok(hits.size === pool && ![...hits].some(k => ET_STATUES[k].pose !== pose), pose + ': picks reach all ' + pool);
}
ok(etStatuePick(1, {pose: 'seat'}) === -1, 'no statue sits: seat picks none');
const F = etFigureGeo({pose: 'folded', seed: 5}), B = etStatueGeo(etStatuePick(5, {pose: 'fold'}));
ok(F.pos.length > B.pos.length && Math.max(...F.pos.filter((v, i) => i % 3 === 1)) > 1.02, 'a folded figure is a fold statue, crowned above its head');
ok(etFigureGeo({pose: 'folded', seed: 5, headdress: 'none'}).pos.length === B.pos.length, 'headdress none: the statue alone');
ok(etFigureGeo({pose: 'seat', seed: 5}).pos.length !== B.pos.length && etFigureGeo({pose: 'stand', seed: 5, eyes: 'open'}).eyes === 'open',
   "'seat' and open eyes stay the generator's");
ok(etFigureGeo({pose: 'stand', seed: 5, style: 'faceted'}).pos.length !== etFigureGeo({pose: 'stand', seed: 5}).pos.length, "style 'faceted' keeps the generator's figure");
process.exit(fails ? 1 : 0);
