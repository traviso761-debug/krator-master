// ================================================================= FORBIDDEN CITY — the cast heads and statues  [draw]
// The Eternian kit's statuary, read in place (kits/eternian/src/42-et-head.js the generator, 42b-et-head-cast.js the
// twelve MakeHuman heads, 43b-et-statue-cast.js the deco-robed statues; kits/eternian/heads/HEADS.md). With those
// fragments in the page the generator gives a cast head for every closed-eyed whole head and a cast statue for every
// pose the statues have, so this fragment only chooses (which of the twelve, which level, which headdress) and emits
// the triangles, flat-shaded, into the builder's bucket of the head's metal. It replaces the faceted FC.drawHead of
// 53-fc-parts.js; nothing else in the page changes to carry them.
//   a head under 8 m     the 400-triangle level (the wall lines, the yards, the islands: 380 of them)
//   a colossus           the planar level (about 1 300 triangles: the gates' gold faces, the Spirit Way, the Sanctum's)
//   a veiled head        bare under the generator's draped veil
// the generator reads the Eternian engine's TAU from the page; this page has none of its own at the top level
if (typeof globalThis.TAU === 'undefined') globalThis.TAU = Math.PI * 2;
(function () {
  'use strict';
  if (typeof etHeadGeo !== 'function' || typeof ET_CAST_HEADS === 'undefined') return;   // no kit: the faceted bust stands
  var DRESS = ['step', 'fan', 'ring', 'none'], HEAD = {}, FIG = {}, faceted = FC.drawHead;
  FC.CAST = { heads: 0, statues: 0, tris: 0, level: { planar: 0, lo: 0 }, faceted: faceted };

  // a triangle list of the generator's ({pos, uv}: non-indexed, y up, the face toward +z) into bucket `name`, scaled,
  // turned to yaw (local +z down the facing, as FC.xf turns) and moved to `at`; flat normals from the winding
  FC.emitGeo = function (B, name, G, yaw, at, sc) {
    var q = B.b[name] || (B.b[name] = { p: [], n: [], u: [], c: [], i: [] });
    var c = Math.cos(yaw), s = Math.sin(yaw), P = G.pos, U = G.uv, n = Math.floor(P.length / 9), v = q.p.length / 3, T = [0, 0, 0, 0, 0, 0, 0, 0, 0];
    for (var t = 0; t < n; t++) {
      for (var k = 0; k < 3; k++) {
        var o = t * 9 + k * 3, x = P[o] * sc[0], y = P[o + 1] * sc[1], z = P[o + 2] * sc[2];
        T[k * 3] = at[0] + x * c - z * s; T[k * 3 + 1] = at[1] + y; T[k * 3 + 2] = at[2] + x * s + z * c;
      }
      var ux = T[3] - T[0], uy = T[4] - T[1], uz = T[5] - T[2], vx = T[6] - T[0], vy = T[7] - T[1], vz = T[8] - T[2];
      var nx = uy * vz - uz * vy, ny = uz * vx - ux * vz, nz = ux * vy - uy * vx, L = Math.hypot(nx, ny, nz);
      if (!(L > 1e-12)) continue;
      for (k = 0; k < 3; k++) {
        q.p.push(T[k * 3], T[k * 3 + 1], T[k * 3 + 2]); q.n.push(nx / L, ny / L, nz / L);
        q.u.push(U ? U[t * 6 + k * 2] : 0, U ? U[t * 6 + k * 2 + 1] : 0); q.c.push(1, 1, 1);
      }
      q.i.push(v, v + 1, v + 2); v += 3;
    }
    FC.CAST.tris += n;
  };

  function headGeo(v, level, bare) {
    var key = v + '.' + level + (bare ? '.b' : '');
    if (!HEAD[key]) {
      var p = etHeadParams(KRAND.hash(0x5a9c7, v), { headdress: bare ? 'none' : DRESS[v % 4], level: level });
      HEAD[key] = { G: etHeadGeo(p), seat: etHeadSeat(p), cast: p.style === 'cast' };
    }
    return HEAD[key];
  }
  function plinth(B, yaw, at, w, pl) {
    FC.xf(B, yaw, at[0], at[1], at[2], function () {
      B.box('stone', -w, w, 0, pl, -w, w, { bottom: false });
      B.box('trim', -w - 0.01 * pl, w + 0.01 * pl, pl - 0.18, pl - 0.06, -w - 0.01 * pl, w + 0.01 * pl, { bottom: false });
    });
  }

  // a carved head on its plinth, the neck's foot on the plinth's top: which of the twelve by a hash of its id
  FC.drawHead = function (B, hd) {
    var H = hd.h, pl = hd.plinth || 0, yaw = FC.yawTo(hd.face[0], hd.face[1]), level = H >= 8 ? 'planar' : 'lo';
    var v = KRAND.child(0x5a9c7, hd.id == null ? hd.at.join(',') : hd.id) % 12, hg = headGeo(v, level, !!hd.veiled);
    if (pl > 0) plinth(B, yaw, hd.at, 0.36 * H, pl);
    var at = [hd.at[0], hd.at[1] + pl + 0.16 * H, hd.at[2]];
    FC.emitGeo(B, 'head.' + hd.metal, hg.G, yaw, at, [0.92 * H, H, 0.92 * H]);
    if (hd.veiled) FC.emitGeo(B, 'veil', etVeilGeo({ seed: v + 4, dz: hg.seat ? (hg.seat.zf + hg.seat.zb) / 2 : null }), yaw, at, [0.95 * H, H, 0.95 * H]);
    FC.CAST.heads++; FC.CAST.level[level]++;
    return hg.cast;
  };

  // a robed statue on its plinth, its soles on the plinth's top: the cast statue of its pose and sex its seed picks
  FC.drawStatue = function (B, t) {
    var yaw = FC.yawTo(t.face[0], t.face[1]), key = t.pose + '.' + (t.sex || '') + '.' + t.seed;
    if (!FIG[key]) FIG[key] = etFigureGeo({ pose: t.pose, seed: t.seed, sex: t.sex });
    if (t.plinth > 0) plinth(B, yaw, t.at, 0.2 * t.h, t.plinth);
    FC.emitGeo(B, 'head.' + t.metal, FIG[key], yaw, [t.at[0], t.at[1] + (t.plinth || 0), t.at[2]], [t.h, t.h, t.h]);
    FC.CAST.statues++;
  };
})();
