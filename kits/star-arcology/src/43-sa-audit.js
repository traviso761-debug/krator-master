// ================================================================= STAR ARCOLOGY — the plan's audit  [G data]
// SA.audit(plan) -> {ok, fails, stats}: the rules of the terraced stars as plain functions on the records.
//   - every tier stands on the terrace its lower tier leaves (inside the ring-top outline, a walkable margin kept)
//   - the top tier carries a crown, and a spire above it
//   - the Grand Star stands on the inner terrace; every other star on the fort's terrace, clear of the inner terrace
//   - no two stars overlap, except consecutive links of one chevron spine (the chain is one building)
//   - the reflecting pools and the processional are clear of every star
//   - the Grand Star rises at least 150 m and every star has decks
(function () {
  'use strict';
  var r3 = SA.r3;

  SA.AUDIT = { terracePad: 1.5, plinthPad: 6, fortPad: 8, minGrandH: 150 };

  SA.audit = function (plan) {
    var A = SA.AUDIT, fails = [], P0 = plan.plinths[0], P1 = plan.plinths[1];
    var fortInner = SA.scalePts(P0.pts, (P0.r - plan.fort.t - A.fortPad) / P0.r, 0, 0);
    var terraces = 0;
    plan.stars.forEach(function (st) {
      for (var k = 1; k < st.tiers.length; k++) {
        var below = SA.outline(st, k - 1, true), cur = SA.outline(st, k, false);
        var q = SA.polyInside(cur, below, A.terracePad);
        if (!q.ok) fails.push(st.tiers[k].id + ' overhangs its terrace (margin ' + q.worst + ' m)');
        else terraces++;
      }
      var top = st.tiers[st.tiers.length - 1];
      if (!top.crown) fails.push(st.id + ' top tier has no crown');
      if (!(st.spire.h > 0)) fails.push(st.id + ' has no spire');
      var nd = st.tiers.reduce(function (s, t) { return s + t.decks.length; }, 0);
      if (!nd) fails.push(st.id + ' has no decks');
      var foot = SA.footprint(st);
      if (st.kind === 'grand') {
        var g = SA.polyInside(foot, P1.pts, A.plinthPad);
        if (!g.ok) fails.push(st.id + ' is not on the inner terrace (margin ' + g.worst + ' m)');
        if (st.height < A.minGrandH) fails.push(st.id + ' rises only ' + st.height + ' m');
      } else {
        var f = SA.polyInside(foot, fortInner, 0);
        if (!f.ok) fails.push(st.id + ' crosses the fort parapet (margin ' + f.worst + ' m)');
        var R = st.tiers[0].R;
        if (SA.inPoly(st.cx, st.cz, P1.pts) || SA.starDist(st.cx, st.cz, P1.pts) < R + 4) fails.push(st.id + ' stands on the inner terrace');
      }
    });
    // Overlaps (disc test on the tier-0 tip radius, then the outlines, so stars may nest their points)
    for (var i = 0; i < plan.stars.length; i++) {
      for (var j = i + 1; j < plan.stars.length; j++) {
        var a = plan.stars[i], b = plan.stars[j];
        if (a.chain && a.chain === b.chain && Math.abs(a.link - b.link) === 1) continue;
        if (Math.hypot(a.cx - b.cx, a.cz - b.cz) >= a.tiers[0].R + b.tiers[0].R) continue;
        var fa = SA.footprint(a), fb = SA.footprint(b);
        var hit = fa.some(function (p) { return SA.inPoly(p[0], p[1], fb); }) || fb.some(function (p) { return SA.inPoly(p[0], p[1], fa); });
        if (hit) fails.push(a.id + ' overlaps ' + b.id);
      }
    }
    // Pools and the processional
    plan.pools.forEach(function (pl) {
      plan.stars.forEach(function (st) {
        var R = st.tiers[0].R;
        var dx = Math.max(pl.x0 - st.cx, 0, st.cx - pl.x1), dz = Math.max(pl.z0 - st.cz, 0, st.cz - pl.z1);
        if (Math.hypot(dx, dz) < R + 4) fails.push(pl.id + ' runs into ' + st.id);
      });
      if (!SA.inPoly(0, pl.z1, P0.pts)) fails.push(pl.id + ' leaves the fort');
    });
    var stats = {
      stars: plan.stars.length, terraces: terraces, decks: plan.decks.length, beds: plan.beds.length,
      trees: plan.beds.reduce(function (s, b) { return s + b.trees.length; }, 0),
      grandH: plan.stars[0].height,
      floorHa: r3(plan.decks.reduce(function (s, d) { return s + d.area; }, 0) / 10000)
    };
    return { ok: fails.length === 0, fails: fails, stats: stats };
  };
})();
