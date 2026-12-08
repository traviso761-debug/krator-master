// ================================================================= FORBIDDEN CITY — sizing, reach & the audit  [G data]
// The rules of the precinct as plain functions on the plan's records (each has a negative in tests/):
//   FC.sizing(plan)        floor by use, stratum and point; the day's people and who lives in; the open share of each court
//   FC.reach(plan, who)    depth of every node from the city by the doors `who` may use ('all', 'heirs')
//   FC.housed(plan)        which part houses which function
//   FC.audit(plan)         {ok, fails, stats}
// The rules: the hexagram stands on the Sanctum's own axes; every court's hexagon is the one inscribed in its point;
// every star's tiers nest and it stands in its own court, yard, barbican or island, clear of the ranges and of the
// other stars; a court is mostly empty (the Court of Petitions most of all); every function of the State and of the
// Heirs is housed once; each ministry keeps two yards beside its valley; depth is rank; the islands are the Heirs'
// alone; no one enters by the Gate of Last Light; every head's eyes are closed; the strata are all there, the cyan
// only on what the Ancients left, celadon only on the bureaus, gilt on two roofs at most, and the whole averages midway.
(function () {
  'use strict';
  var r3 = SA.r3;

  FC.DENSITY = { office: 16, archive: 70, store: 120, works: 28, household: 20, guard: 16, shrine: 90, ceremony: 400 };   // m2 of floor a head
  FC.LIVE_IN = { household: 1, guard: 1 };
  // The size it should be (Part 2 of the large-buildings method: size it first). Beijing's Forbidden City held about
  // 9,000 to 10,000 people in 72 ha; Fulcrum is a city of 85,000 (PROPOSAL-ETERNIANS.md) and the Heirs themselves
  // (about 950 in the capital's circuit) live up in the Sanctum, not here.
  FC.SIZE = { people: [5000, 15000], floor: [120000, 450000], open: 0.55, openFront: 0.65, kept: 0.15, mean: [0.40, 0.60], gilt: 2 };

  function starFoot(st) { return SA.polyArea(SA.footprint(st)); }

  FC.sizing = function (plan) {
    var Z = { floor: 0, byUse: {}, byEra: {}, byPoint: {}, people: 0, residents: 0, peopleByUse: {}, footprint: 0, courts: {}, area: r3(SA.polyArea(plan.outline)) };
    function put(use, era, point, m2) {
      Z.floor += m2;
      Z.byUse[use] = (Z.byUse[use] || 0) + m2;
      Z.byEra[era] = (Z.byEra[era] || 0) + m2;
      var pk = point == null ? 'islands' : plan.points[point].code;
      Z.byPoint[pk] = (Z.byPoint[pk] || 0) + m2;
    }
    plan.stars.forEach(function (st) {
      if (st.state === 'building') return;
      st.tiers.forEach(function (t) { t.decks.forEach(function (d) { put(d.use, st.era, st.point, d.area); }); });
      Z.footprint += starFoot(st);
    });
    plan.ranges.forEach(function (r) { put(r.use, r.era, r.point, r.len * r.depth * r.storeys); Z.footprint += r.len * r.depth; });
    Object.keys(Z.byUse).forEach(function (u) {
      var n = Z.byUse[u] / FC.DENSITY[u];
      Z.peopleByUse[u] = Math.round(n);
      Z.people += n;
      if (FC.LIVE_IN[u]) Z.residents += n;
      Z.byUse[u] = Math.round(Z.byUse[u]);
    });
    Object.keys(Z.byEra).forEach(function (e) { Z.byEra[e] = Math.round(Z.byEra[e]); });
    Object.keys(Z.byPoint).forEach(function (e) { Z.byPoint[e] = Math.round(Z.byPoint[e]); });
    plan.points.forEach(function (pt) {
      var area = SA.polyArea(pt.court.pts), built = 0;
      plan.stars.forEach(function (st) { if (st.point === pt.k && (st.kind === 'hall' || st.kind === 'house')) built += starFoot(st); });
      plan.ranges.forEach(function (r) { if (r.point === pt.k) built += r.len * r.depth; });
      Z.courts[pt.code] = { area: Math.round(area), built: Math.round(built), open: r3(1 - built / area) };
    });
    Z.floor = Math.round(Z.floor); Z.people = Math.round(Z.people); Z.residents = Math.round(Z.residents); Z.footprint = Math.round(Z.footprint);
    Z.share = {};
    Object.keys(Z.byEra).forEach(function (e) { Z.share[e] = r3(Z.byEra[e] / Z.floor); });
    Z.meanT = r3(FC.strataMean(Z.byEra));
    return Z;
  };

  FC.reach = function (plan, who) {
    var depth = { city: 0 }, q = ['city'];
    function ok(l) { return l.who === 'all' || (who === 'heirs' && l.who === 'heirs'); }
    if (who === 'heirs') { depth = { sanctum: 0 }; q = ['sanctum']; }
    while (q.length) {
      var n = q.shift();
      plan.links.forEach(function (l) {
        if (!ok(l)) return;
        var to = l.a === n ? l.b : (l.b === n && l.dir === 'both' ? l.a : null);
        if (to != null && depth[to] == null) { depth[to] = depth[n] + 1; q.push(to); }
      });
    }
    return depth;
  };

  FC.housed = function (plan) {
    var H = {};
    function put(fn, id) { if (fn) (H[fn] || (H[fn] = [])).push(id); }
    plan.stars.forEach(function (st) { if (st.kind === 'hall' || st.kind === 'house' || st.kind === 'bureau') put(st.fn, st.id); });
    plan.islands.forEach(function (is) { put(is.fn, is.id); });
    plan.gates.forEach(function (g) { put(g.fn, g.id); });
    var seen = {};
    plan.ranges.forEach(function (r) { if (r.fn && !seen[r.fn + r.point]) { seen[r.fn + r.point] = 1; put(r.fn, plan.points[r.point].court.id + '.ranges'); } });
    return H;
  };

  function rectHit(foot, rect, pad) {
    for (var i = 0; i < foot.length; i++) {
      if (SA.inPoly(foot[i][0], foot[i][1], rect)) return true;
      if (SA.starDist(foot[i][0], foot[i][1], rect) < pad) return true;
    }
    for (var j = 0; j < rect.length; j++) if (SA.inPoly(rect[j][0], rect[j][1], foot)) return true;
    return false;
  }

  FC.audit = function (plan) {
    var fails = [], D = FC.DIM, S = plan.sanctum, Z = FC.SIZE, stats = {};
    function fail(m) { fails.push(m); }
    var byId = {};
    plan.stars.forEach(function (s) { byId[s.id] = s; });

    // 1. on the Sanctum's axes
    plan.points.forEach(function (pt, k) {
      if (Math.abs(pt.th - S.gates[k].th) > 1e-9) fail(pt.id + ' is off the axis of ' + S.gates[k].id);
      var v = plan.outline[3 * k], va = Math.atan2(v[1], v[0]), d = Math.abs(((va - S.ministries[k].th) % (2 * Math.PI) + 3 * Math.PI) % (2 * Math.PI) - Math.PI);
      if (d > 1e-6 || Math.abs(Math.hypot(v[0], v[1]) - D.A) > 0.01) fail('valley ' + k + ' is not under ' + S.ministries[k].id);
    });
    if (D.MOAT_IN.a0 < S.apothem + 10) fail('the Mirror Moat cuts the Sanctum podium (apothem ' + S.apothem + ')');
    // 2. each court is the hexagon inscribed in its point
    plan.points.forEach(function (pt, k) {
      var tri = [plan.outline[3 * k], [D.TIP * Math.cos(pt.th), D.TIP * Math.sin(pt.th)], plan.outline[(3 * k + 3) % 18]];
      pt.court.pts.forEach(function (p, i) { if (SA.starDist(p[0], p[1], tri) > 0.02) fail(pt.court.id + ' vertex ' + i + ' is off its point by ' + r3(SA.starDist(p[0], p[1], tri)) + ' m'); });
    });
    // 3. stars: tiers nest, a crown on top; each in its own ground, clear of ranges and of each other, out of the water
    var regionOf = {};
    plan.points.forEach(function (pt) {
      regionOf[pt.k + ':hall'] = regionOf[pt.k + ':house'] = [pt.court.pts, 2];
      regionOf[pt.k + ':lodge'] = [pt.barbican.pts, 3];
      pt.yards.forEach(function (yd) { regionOf[yd.star] = [yd.pts, 4]; });
    });
    plan.islands.forEach(function (is) { regionOf[is.star] = [is.pts, 2]; });
    plan.stars.forEach(function (st) {
      for (var k = 1; k < st.tiers.length; k++) {
        var q = SA.polyInside(SA.outline(st, k, false), SA.outline(st, k - 1, true), 1.5);
        if (!q.ok) fail(st.tiers[k].id + ' overhangs its terrace (margin ' + q.worst + ' m)');
      }
      if (!st.tiers[st.tiers.length - 1].crown) fail(st.id + ' top tier has no crown');
      var reg = regionOf[st.id] || regionOf[st.point + ':' + st.kind], foot = SA.footprint(st);
      if (!reg) fail(st.id + ' has no ground of its own');
      else { var g = SA.polyInside(foot, reg[0], reg[1]); if (!g.ok) fail(st.id + ' leaves its ground (margin ' + g.worst + ' m)'); }
      plan.ranges.forEach(function (r) { if (r.point === st.point && rectHit(foot, r.rect, 1)) fail(st.id + ' runs into ' + r.id); });
      plan.terraces.forEach(function (t) { if (t.point === st.point && st.kind === 'house' && rectHit(foot, t.pts, 1)) fail(st.id + ' stands on ' + t.id); });
      if (FC.wet(st.cx, st.cz)) fail(st.id + ' stands in the water');
      if (!FC.ERA[st.era]) fail(st.id + ' has no stratum');
      if (st.style !== FC.styleOf(st)) fail(st.id + ' is drawn in ' + st.style + ', not its stratum\'s style');
    });
    for (var i = 0; i < plan.stars.length; i++) for (var j = i + 1; j < plan.stars.length; j++) {
      var a = plan.stars[i], b = plan.stars[j];
      if (Math.hypot(a.cx - b.cx, a.cz - b.cz) >= a.tiers[0].R + b.tiers[0].R + 2) continue;
      if (rectHit(SA.footprint(a), SA.footprint(b), 2)) fail(a.id + ' overlaps ' + b.id);
    }
    plan.ranges.forEach(function (r) {
      r.rect.forEach(function (p) { if (FC.wet(p[0], p[1])) fail(r.id + ' stands in the water'); });
      if (!FC.ERA[r.era]) fail(r.id + ' has no stratum');
    });
    plan.terraces.forEach(function (t) { var hall = byId['fc.' + plan.points[t.point].code + '.hall']; if (!SA.polyInside(SA.footprint(hall), t.pts, 2).ok && t.id.slice(-1) === String(plan.terraces.filter(function (x) { return x.point === t.point; }).length - 1)) fail(hall.id + ' overhangs ' + t.id); });
    // 4. emptiness
    var size = FC.sizing(plan);
    plan.points.forEach(function (pt) {
      var c = size.courts[pt.code], need = pt.fn === 'petition' ? Z.openFront : Z.open;
      if (c.open < need) fail(pt.court.id + ' is ' + Math.round(c.open * 100) + '% open, under ' + Math.round(need * 100) + '%');
    });
    // 5. every function housed once
    var H = FC.housed(plan);
    FC.FUNCTIONS.state.concat(FC.FUNCTIONS.heirs).forEach(function (fn) {
      var n = (H[fn] || []).length;
      if (n !== 1) fail('the function "' + fn + '" is housed ' + n + ' times' + (n ? ' (' + H[fn].join(', ') + ')' : ''));
    });
    // 6. each ministry keeps two yards, one in the point on either hand, both touching its valley
    S.ministries.forEach(function (M, j) {
      var v = plan.outline[3 * j], mine = [];
      plan.points.forEach(function (pt) { pt.yards.forEach(function (yd) { if (yd.ministry === j) mine.push([pt.k, yd]); }); });
      if (mine.length !== 2) { fail(M.id + ' keeps ' + mine.length + ' bureau yards, not two'); return; }
      var ks = mine.map(function (m) { return m[0]; }).sort().join(',');
      if (ks !== [j, (j + 5) % 6].sort().join(',')) fail(M.id + ' has a yard in a point not beside its valley (' + ks + ')');
      mine.forEach(function (m) { if (!m[1].pts.some(function (p) { return Math.hypot(p[0] - v[0], p[1] - v[1]) < 0.05; })) fail(m[1].id + ' does not touch the valley of ' + M.id); });
    });
    // 7. depth is rank; the islands are the Heirs' alone; no one enters by the Gate of Last Light
    var dAll = FC.reach(plan, 'all'), dHeirs = FC.reach(plan, 'heirs');
    plan.nodes.forEach(function (n) {
      if (n.rank == null) {
        if (dAll[n.id] != null) fail(n.id + ' can be reached by a subject (depth ' + dAll[n.id] + ')');
        if (dHeirs[n.id] == null) fail(n.id + ' cannot be reached by the Heirs');
      } else if (dAll[n.id] !== n.rank) fail(n.id + ' is at depth ' + dAll[n.id] + ', its rank is ' + n.rank);
    });
    plan.points.forEach(function (pt) {
      if (pt.traffic !== 'out') return;
      plan.links.forEach(function (l) { if (l.way === 'fc.' + pt.code + '.gate' && !(l.dir === 'out' && l.b === 'city')) fail(l.way + ' lets someone in'); });
    });
    plan.bridges.forEach(function (b) {
      if (b.kind === 'inner') {
        var th = plan.points[b.point].th, dx = b.b[0] - b.a[0], dz = b.b[1] - b.a[1], L = Math.hypot(dx, dz);
        if (Math.abs(dx / L - Math.cos(th)) > 1e-3 || Math.abs(dz / L - Math.sin(th)) > 1e-3) fail(b.id + ' is off its axis');
        if (b.to !== S.gates[b.point].id) fail(b.id + ' does not land at its Sanctum gate');
      }
    });
    // 8. the heads
    var veiled = 0, metals = { gold: 1, silver: 1, bronze: 1, gunmetal: 1, stone: 1 };
    plan.heads.forEach(function (h) {
      if (h.eyes !== 'closed') fail(h.id + ' has its eyes open (the carved are the dead)');
      if (!metals[h.metal]) fail(h.id + ' is of no rank\'s metal (' + h.metal + ')');
      if (h.veiled) veiled++;
    });
    if (!veiled) fail('no head is veiled');
    // 8b. the statues: the dead too, in a pose the carvers keep (never striding, never armed), on the platform, clear of
    // every star and range
    (plan.statues || []).forEach(function (t) {
      if (t.eyes !== 'closed') fail(t.id + ' has its eyes open (the carved are the dead)');
      if (!metals[t.metal]) fail(t.id + ' is of no rank\'s metal (' + t.metal + ')');
      if (FC.STATUE_POSES.indexOf(t.pose) < 0) fail(t.id + ' stands in no pose the carvers keep (' + t.pose + ')');
      var at = FC.recordAt(plan, t.at[0], t.at[2]);
      if (at && (at.kind === 'star' || at.kind === 'range')) fail(t.id + ' stands inside ' + (at.star || at.range).id);
    });
    if ((plan.statues || []).length < 24) fail('fewer than four keepers a court (' + (plan.statues || []).length + ')');
    // 9. the strata and the style
    var eras = {}, gilt = 0;
    plan.stars.concat(plan.ranges, plan.gates, plan.walls, plan.turrets, plan.islands, plan.terraces, plan.masts).forEach(function (p) {
      if (!FC.ERA[p.era]) fail(p.id + ' has no stratum'); else eras[p.era] = (eras[p.era] || 0) + 1;
    });
    FC.ERAS.forEach(function (e) { if (!eras[e.id]) fail('nothing stands from the ' + e.name + ' stratum (' + e.id + ')'); });
    plan.stars.forEach(function (st) {
      if (st.style === 'anc' && !FC.ERA[st.era].kept) fail(st.id + ' wears the Ancients\' cyan and is not theirs');
      if (st.style === 'celadon' && st.kind !== 'bureau') fail(st.id + ' is tiled in celadon and is not a bureau');
      if (st.style === 'gilt') gilt++;
    });
    if (gilt > Z.gilt) fail(gilt + ' roofs are gilt (gold is an accent: ' + Z.gilt + ' at most)');
    if ((size.share.e0 || 0) > Z.kept) fail('the kept Ancient floor is ' + Math.round(size.share.e0 * 100) + '% of the whole, over ' + Math.round(Z.kept * 100) + '%');
    if (size.meanT < Z.mean[0] || size.meanT > Z.mean[1]) fail('the strata average t = ' + size.meanT + ', not midway (' + Z.mean.join(' to ') + ')');
    var mid = FC.midway(FC.STYLE.house);
    if (!mid.ok) fail('the house palette is not midway (' + mid.role + ' off by ' + mid.worst + ')');
    // 10. the size it should be
    if (size.people < Z.people[0] || size.people > Z.people[1]) fail('the precinct holds ' + size.people + ' people, outside ' + Z.people.join(' to '));
    if (size.floor < Z.floor[0] || size.floor > Z.floor[1]) fail('the precinct has ' + size.floor + ' m2 of floor, outside ' + Z.floor.join(' to '));

    stats = { stars: plan.stars.length, ranges: plan.ranges.length, gates: plan.gates.length, heads: plan.heads.length, statues: plan.statues.length, veiled: veiled, eras: eras,
      floor: size.floor, people: size.people, residents: size.residents, meanT: size.meanT, areaHa: r3(size.area / 1e4),
      depth: { ring: dAll.ring, sanctum: dAll.sanctum, ancestors: dAll['fc.n.court'] } };
    return { ok: fails.length === 0, fails: fails, stats: stats, size: size };
  };
})();
