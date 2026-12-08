/* ============================== 5h. THE CANTONS' INTERIORS ============================== */
/* [G data] The owner (2026-10-09): "Give cantons a real walkable interior that is suited to their purpose - for arsenal,
   barracks, smithing, weapon manufacture; market and guild - shops and workshops; granary baking and food storage,
   arena training, gladiator barracks, animal stables; ancestry has catacombs and tombs; harbor warehouses; fortress
   ordinator training rooms and jail; foreign canton diplomatic offices and residences. Add some residences among them
   as well. hold off on palace and temple for now", and: "make sure all cantons have an entrance on the top level and on
   the bottom to enable someone to walk from a ferry to the top surface".

   A tiered canton is hollowed, tier by tier (its levels: 20-site-cantons.js CANT.read). Inside each tier's wall
   (TUNE.interiors.wall thick, at the tier's narrowest, its top) the tier is cut into storeys of at least storeyMin.
   - THE CORE: a stair hall, square, set off the canton's middle toward its main bottom door, rising through every
     storey of every tier to a stair house on the top deck (the top entrance). Its stair is a double flight a storey:
     up one side of the well to a landing, back up the other side to the next floor.
   - THE HALLS: from the core, along both axes, a hall on every storey (longer on the lowest storey of a tier); rooms
     line both sides of each hall, a door from each room onto it.
   - THE WAY IN: from each bottom door (CANT.doors: behind each ferry pier's and mole's flight, on the apron) a tunnel
     through the tier's wall to the end of its hall on the ground storey.
   - THE ROOMS take the canton's purposes (TUNE.interiors.purposes: kind -> share), a few of them residences; each room
     is a kits/interiors ROOM (kind, outline, doors) that the placer furnishes when the canton is first opened
     (VC.intFurnish, from the catalog: Voth's common, court, trade and training sets, then Iziz and generic).
   - THE ANCESTRY is a spiral, not tiers: its catacombs are cut into the core at the apron's level, reached from its
     dock's door: galleries of ossuary niches round a grid, tomb chambers off them.
   Everything is a record: rooms, halls, flights, the walls with their door gaps, the floor slabs (with the wells cut
   out), each an axis-aligned box. KWALK takes the floors, the flights and the walls (VC.intWalk); the host draws them
   on demand (55-vc-host.js VC.drawInterior) and shows them in the cutaway (58-vc-tools.js) or when the walker is in. */
VC.INT = { cantons: {}, keep: {} };
VC.intU = function (n, a, b, salt) { return KRAND.unit(KRAND.hash(7301, n.charCodeAt(0) * 31 + n.length, a | 0, b | 0, salt | 0)); };
/* a weighted pick from {kind: share} by a unit number */
VC.intPick = function (shares, u) { var tot = 0, k; for (k in shares) tot += shares[k]; var acc = 0; for (k in shares) { acc += shares[k] / tot; if (u < acc) return k; } return k; };
/* the canton's own stone over a storey (the as-built review of 2026-12-07, "ceilings drawn under the records": 0.6 to
   0.9 m in 842 rooms): the lowest underside between y0 and y1 of what stays standing over the interior (the square of
   half-width R about the canton's middle) once the canton is hollowed:
   - a tier of the stack: each upper tier starts about 1.1 m under the level it stands on, and a tier is never cut;
   - a slab of the stack inside the shell that reaches the surface (a buried one goes, a wide one is framed: VC.intPlanAll);
   - a large piece standing on the deck above with its foot let into it (the Palace dome's drum, the Temple's towers).
   A storey that would reach it stops INT_UNDER below it (its ceiling slab, 0.3 m thick and lifted 0.05 m with the rest
   of the interior, lies just under the stone): VC.intPlanTiered. `cut`: the canton's cut records, once they are made
   (VC.intBuildCheck, 56-vc-interiors-host.js, reads the same). */
VC.INT_UNDER = 0.37; VC.INT_STONE_MIN = 150;
VC.intStoneOver = function (M, R, y0, y1, cut) {
  var T = TUNE.interiors, low = null, a = R + T.wall;
  var take = function (y, what, k) { if (y > y0 && y < y1 && (!low || y < low.y)) low = { y: y, what: what, k: k }; };
  (M.stack || []).forEach(function (s) {
    if (cut && cut[s.k]) return;
    if (s.sh === 'fr8') { take(s.y0, 'tier', s.k); return; }
    if (s.hb > a + 0.3 || s.y1 < CANT.stackTop(M, M.x + Math.max(0, s.hb - 1), M.z) - 0.3) return;
    take(s.y0, 'slab', s.k);
  });
  if (CANT.grid && CANT.hits) CANT.hits([M.x - R, M.x + R, M.z - R, M.z + R, y0, y1]).forEach(function (q) {
    if (q.M !== M || q.rail || (cut && cut[q.k]) || (q.x1 - q.x0) * (q.z1 - q.z0) < VC.INT_STONE_MIN) return;
    var sy = CANT.surface(M, (q.x0 + q.x1) / 2, (q.z0 + q.z1) / 2);
    if (sy == null || q.y1 < sy + 0.3) return;   /* (it does not stand on the deck: under it, or part of it) */
    take(q.y0, 'piece', q.k);
  });
  return low;
};

/* A tunnel out through a tier's shell stops under the stone it passes under: a piece of the captured canton standing over
   its line (the Palace's four terrace doors on its ground storey run 30 m out under the masses on tier 0's faces, whose
   undersides at 13.56 m stood 0.81 m into the tunnels: the as-built review of 2026-12-08), or a cornice course wider than
   the tier's walls (VC.intPlanAll frames it round the shell, so it still crosses the tunnel) */
VC.intTunnelUnder = function (P, M, tu) {
  var T = TUNE.interiors, low = null, y0 = tu.y + 2.2, y1 = tu.y + tu.h - 0.05;
  var take = function (y) { if (y > y0 && y < y1 && (low == null || y < low)) low = y; };
  if (P.tiers && P.tiers.length) (M.stack || []).forEach(function (s) {
    if (s.sh !== 'box') return;
    var t = P.tiers.filter(function (tr) { return s.y0 >= tr.y0 - 0.6 && s.y0 < tr.y1; })[0] || P.tiers[0];
    if (s.hb <= t.R + T.wall + 0.3) return;                                      /* inside the shell: cut or left by the passes below */
    if (tu.x1 < M.x - s.hb || tu.x0 > M.x + s.hb || tu.z1 < M.z - s.hb || tu.z0 > M.z + s.hb) return;
    take(s.y0);
  });
  if (CANT.grid && CANT.hits) CANT.hits([tu.x0, tu.x1, tu.z0, tu.z1, y0, y1]).forEach(function (q) {
    if (q.M !== M || q.rail || (CANT.cuts[M.n] && CANT.cuts[M.n][q.k]) || (q.x1 - q.x0) * (q.z1 - q.z0) < VC.INT_STONE_MIN) return;
    take(q.y0);
  });
  /* (down to 2.4 m of headroom: the Temple's north entrance comes out under the mass on its face, 3.3 m over the terrace) */
  if (low != null && low - tu.y - VC.INT_UNDER >= 2.4) tu.h = low - tu.y - VC.INT_UNDER;
  return tu;
};

VC.intPlanAll = function () {
  var T = TUNE.interiors; VC.INT = { cantons: {}, keep: {} };
  CANT.list.forEach(function (M) {
    if (T.skip.indexOf(M.n) >= 0 || !T.purposes[M.n]) return;
    var P = M.spiral ? VC.intPlanCatacombs(M) : VC.intPlanTiered(M);
    if (P) VC.INT.cantons[M.n] = P;
  });
  /* the canton plan's walker takes these cantons as hollow, and the stair wells out of their top decks */
  CANT.hollow = {}; CANT.holes = {};
  Object.keys(VC.INT.cantons).forEach(function (cn) {
    var P = VC.INT.cantons[cn]; if (P.catacombs) return;
    CANT.hollow[cn] = true;
    var c = P.core, w = VC.intWell(P);
    CANT.holes[cn] = [[c.x - w[0], c.x + w[0], c.z - w[1], c.z + w[1], P.M.top.y]];
  });
  VC.intEntrances();
  if (VC.bpSummit) VC.bpSummit();   /* the Palace's summit from its sheet (40d-vc-blueprint.js), round the stair house */
  /* what the hollowing lays open (owner, 2026-10-09: "what are these stones clipping inside the arena", "the strange pile
     of stones is still present"): a captured piece inside the interior's reach (its footprint within the first tier's R)
     whose top lies more than 0.3 m under the canton's walking surface there (CANT.surface) was buried in its stone (Voth's
     inner stairs, the arena's sunk shafts and footings, whatever their height); the stone is rooms now, so it goes. What
     stands on a terrace or a deck, and the decks and the field themselves, reach the surface and stay */
  var opened = 0;
  Object.keys(VC.INT.cantons).forEach(function (cn) {
    var P = VC.INT.cantons[cn]; if (P.catacombs || !P.tiers) return;
    var M = P.M, seen = new Set(), R0 = P.tiers[0].R + T.wall * 0.5, lo = (P.dungeon ? P.dungeon.y0 : P.tiers[0].y0) - 1;
    CANT.grid.forEach(function (a) { a.forEach(function (q) {
      if (seen.has(q) || q.M !== M) return; seen.add(q);
      var ext = Math.max(Math.abs(q.x0 - M.x), Math.abs(q.x1 - M.x), Math.abs(q.z0 - M.z), Math.abs(q.z1 - M.z));
      if (ext > R0 || q.y1 < lo) return;
      var sy = CANT.surface(M, (q.x0 + q.x1) / 2, (q.z0 + q.z1) / 2);
      if (sy != null && q.y1 < sy - 0.3) { CANT.cut(q, 'inside the hollowed canton'); opened++; }
    }); });
  });
  /* the stone courses through the storeys (owner, 2026-10-15: "weird red floors on 3 of the palace floors"): a tier's
     cornice courses are solid slabs the whole width of the canton (the Palace's at 49 to 54 m), wider than the tier's
     walls, so the pass above keeps them; they ran through the storeys under the next level, a false floor in the cutaway
     and a false ceiling to a walker. Each is cut and drawn again as a frame round the interior's shell (the cornice the
     outside sees), with, where its top is a level a person walks on (a terrace, the apron, the deck), a thin slab under
     that level over the interior (CANT.prims: drawn with the bridges) */
  var Dc = window.VOTH_CITY_CAPTURE, framed = 0;
  /* a square slab of the stack (s) cut and drawn again as a frame outside the half-width a; returns how to put more of
     it (a box at (px, pz), sx by sz, from py up ph), or null */
  var frame = function (cn, M, s, a, why) {
    var q = M.v.r[s.k]; if (!q) return null;
    var col = Dc.cols[q[9]], fam = Dc.fams[q[1]] || 'stone', cx = q[2] + M.ox, cz = q[4] + M.oz, w = s.hb - a, h = s.y1 - s.y0;
    if (typeof col === 'string') col = parseInt(col.replace('#', ''), 16);
    if (cn === 'Fortress') col = 0x2a2b30;                           /* the Fortress in black (55 VC.greyscale draws its capture so) */
    CANT.cut({ M: M, k: s.k }, why);
    var put = function (px, pz, sx, sz, py, ph) { CANT.prims.push(['box', px, py, pz, sx, ph, sz, 0, col, fam]); };
    put(cx, cz - (a + w / 2), s.hb * 2, w, s.y0, h); put(cx, cz + (a + w / 2), s.hb * 2, w, s.y0, h);
    put(cx - (a + w / 2), cz, w, a * 2, s.y0, h); put(cx + (a + w / 2), cz, w, a * 2, s.y0, h);
    put.cx = cx; put.cz = cz;
    return put;
  };
  Object.keys(VC.INT.cantons).forEach(function (cn) {
    var P = VC.INT.cantons[cn]; if (P.catacombs || !P.tiers || !Dc) return;
    var M = P.M, lo = P.dungeon ? P.dungeon.y0 : P.tiers[0].y0, hi = P.tiers[P.tiers.length - 1].y1;
    (M.stack || []).forEach(function (s) {
      if (s.sh !== 'box' || s.y1 <= lo + 0.05 || s.y0 >= hi - 0.05) return;
      var t = P.tiers.filter(function (tr) { return s.y0 >= tr.y0 - 0.6 && s.y0 < tr.y1; })[0] || P.tiers[0], a = t.R + T.wall;
      if (s.hb <= a + 0.3) {
        /* inside the shell (the pass above does not see the stack): a slab the stack itself buries (its top under the
           stack's top at its edge: the Arena's, under its deck) hung in the top storey as a false ceiling, and goes; one
           that reaches the surface stays, and the storey under it stops short of it (VC.intStoneOver) */
        if (s.y1 < CANT.stackTop(M, M.x + Math.max(0, s.hb - 1), M.z) - 0.3) { CANT.cut({ M: M, k: s.k }, 'inside the hollowed canton'); opened++; }
        return;
      }
      var put = frame(cn, M, s, a, 'a course through the storeys'); if (!put) return;
      if (M.levels.some(function (l) { return Math.abs(l.y - s.y1) < 0.6; })) {
        /* less the holes cut in that level (the stair well, the light wells) */
        var holes = (CANT.holes[cn] || []).filter(function (hh) { return Math.abs(hh[4] - s.y1) < 0.8; });
        CANT.rectMinus([put.cx - a, put.cx + a, put.cz - a, put.cz + a], holes).forEach(function (rq) { put((rq[0] + rq[1]) / 2, (rq[2] + rq[3]) / 2, rq[1] - rq[0], rq[3] - rq[2], s.y1 - 0.2, 0.2); });
      }
      framed++;
    });
  });
  /* the catacombs (the as-built review of 2026-12-07: the Ancestry's stone 2 m over its galleries' floors, 2.6 m under
     their ceilings): the spiral's core is a stack of square steps, and the catacombs are cut into the lowest of them at
     the apron's level. Each step that lies through them is cut and drawn again as a frame outside their reach (its riser
     and its tread stay as they were), provided the first step above them is wide enough to roof them */
  var stepped = 0;
  Object.keys(VC.INT.cantons).forEach(function (cn) {
    var P = VC.INT.cantons[cn]; if (!P.catacombs || !Dc || !P.rooms.length) return;
    var M = P.M, y0 = P.rooms[0].y, y1 = y0 + P.rooms[0].h + VC.INT_UNDER, reach = 0;
    P.rooms.concat(P.halls).forEach(function (r) { reach = Math.max(reach, Math.abs(r.x0 - M.x), Math.abs(r.x1 - M.x), Math.abs(r.z0 - M.z), Math.abs(r.z1 - M.z)); });
    var a = reach + T.wallT / 2 + 0.3, steps = (M.stack || []).filter(function (s) { return s.sh === 'box'; });
    var roof = steps.filter(function (s) { return s.y0 >= y1 - 0.05; }).sort(function (p, q) { return p.y0 - q.y0; })[0];
    P.roof = roof ? { k: roof.k, y: roof.y0, hb: roof.hb, a: a } : null;
    if (!roof || roof.hb < a + 0.3) return;
    steps.forEach(function (s) { if (s.y1 <= y0 + 0.3 || s.y0 >= y1 - 0.05 || s.hb <= a + 0.3) return; if (frame(cn, M, s, a, 'a step through the catacombs')) stepped++; });
  });
  var n = 0, r = 0; for (var k in VC.INT.cantons) { n++; r += VC.INT.cantons[k].rooms.length; }
  var bpTxt = Object.keys(VC.INT.cantons).filter(function (k) { return VC.INT.cantons[k].bpLog; }).map(function (k) { return '; the ' + k + ' from its blueprint: ' + VC.INT.cantons[k].bpLog.summary; }).join('');
  return n + ' canton interiors, ' + r + ' rooms; ' + opened + ' buried pieces taken out; ' + framed + ' stone courses through the storeys framed' + (stepped ? ', ' + stepped + ' steps through the catacombs' : '') + bpTxt;
};

/* ---------------------------------------------------------------- a tiered canton */
VC.intPlanTiered = function (M) {
  var T = TUNE.interiors, L = M.levels, topK = L.indexOf(M.top);
  if (topK < 1) return null;
  var doors = CANT.doors.filter(function (d) { return d.canton === M.n && d.kind === 'bottom'; });
  var axis = doors.length ? doors[0].n : [1, 0], perp = [-axis[1], axis[0]];
  /* the tiers and their storeys */
  var sp = VC.suiteOf ? VC.suiteOf(M) : null;   /* the Palace and the Temple: their bridge tier is a bespoke state floor (40b-vc-suites.js) */
  var sMin = (T.storeyMinBy && T.storeyMinBy[M.n]) || T.storeyMin;
  var tiers = [];
  for (var k = 0; k < topK; k++) {
    var lo = L[k], hi = L[k + 1]; if (!lo.ri) continue;
    var R = lo.ri * 0.86 - T.wall, H = hi.y - lo.y, ns = sp && k === sp.tier ? sp.storeys : Math.max(1, Math.floor(H / sMin)), hs = H / ns, st = [];
    for (var j = 0; j < ns; j++) st.push({ j: j, y: lo.y + j * hs, h: hs - T.slab });
    /* the tier's top storey stops under what the canton's stone leaves hanging in it (VC.intStoneOver: the next tier's
       foot, the foot of what stands on the deck) */
    var tp = st[ns - 1], ov = VC.intStoneOver(M, R, tp.y + 2.2, tp.y + tp.h + 0.35);
    if (ov && ov.y - tp.y - VC.INT_UNDER < tp.h) { tp.h = ov.y - tp.y - VC.INT_UNDER; tp.under = ov; }
    tiers.push({ k: k, y0: lo.y, y1: hi.y, R: R, storeys: st });
  }
  if (!tiers.length) return null;
  var Rmin = tiers.reduce(function (m, t) { return Math.min(m, t.R); }, Infinity);
  /* the core: off the middle toward the main door, inside the narrowest tier and the top deck */
  var off = Math.max(T.coreOff[0], Math.min(T.coreOff[1] * Rmin, Rmin - T.core - 4, M.top.ro - T.core - 6));
  /* a top level that is a ring round a keep (the Fortress): the core rises inside the keep, which opens onto the ring */
  if (M.top.ri) off = Math.min(off, M.top.ri - T.core - 3);
  var cc = [M.x + axis[0] * off, M.z + axis[1] * off];
  /* a canton whose top has a gateway of its own (owner, 2026-10-09: "make the arena interior actually interface with the
     gates and doors topside"; "separate paths from that big gateway to clearly-defined dorms and stables"): the core
     stands under Voth's building (the Arena's barred pit entrance, TUNE.interiors.gateway), its stair rising inside it
     and out through its gate onto the field; the top storey's side arms are the wings it names, each down its own hall */
  var GW = T.gateway && T.gateway[M.n];
  if (GW) { cc = [M.x + GW.core[0], M.z + GW.core[1]]; axis = GW.axis; perp = [-axis[1], axis[0]]; }
  if (sp) { axis = sp.axis.slice(); perp = [-axis[1], axis[0]]; cc = [M.x + axis[0] * sp.core[0] + perp[0] * sp.core[1], M.z + axis[1] * sp.core[0] + perp[1] * sp.core[1]]; }
  var P = { n: M.n, M: M, axis: axis, perp: perp, core: { x: cc[0], z: cc[1], half: T.core }, tiers: tiers, rooms: [], halls: [], tunnels: [], flights: [], boxes: [], floors: [], doorsOut: doors, storeys: [] };
  var allSt = [];
  tiers.forEach(function (t) { t.storeys.forEach(function (s) { allSt.push({ t: t, s: s }); }); });
  /* a dungeon (owner, 2026-10-09: "add clear dungeon level to the interior" of the Fortress): a storey of its own under
     the ground storey, below the apron, in the first tier's walls, reached by the core's stair only; its rooms are
     TUNE.interiors.dungeon's (cells, guard rooms), drawn in darker stone. The doors and tunnels stay on the ground storey */
  var DG = T.dungeon && T.dungeon[M.n];
  if (DG) {
    /* (it lies in the base tier's stone, under the first tier's foot: it stops under that foot too) */
    var dS = { j: -1, y: tiers[0].y0 - DG.h, h: DG.h - T.slab, dungeon: true }, dOv = VC.intStoneOver(M, tiers[0].R, dS.y + 2.2, dS.y + dS.h + 0.35);
    if (dOv && dOv.y - dS.y - VC.INT_UNDER < dS.h) { dS.h = dOv.y - dS.y - VC.INT_UNDER; dS.under = dOv; }
    allSt.unshift({ t: tiers[0], s: dS });
  }
  /* the great hall (owner, 2026-10-15: the Fortress's training hall): at the far end of its arm on the first tier's ground
     storey, a square hall two storeys tall (one, when the tier has one), a railed gallery round it on the storey above */
  var GH = !GW && T.greatHall && T.greatHall[M.n], GHR = null;
  if (GH) {
    var gt = tiers[0], gd = [[axis, 1], [[-axis[0], -axis[1]], 1], [perp, 0], [[-perp[0], -perp[1]], 0]][GH.arm][0], gc0 = (cc[0] - M.x) * gd[0] + (cc[1] - M.z) * gd[1], gEnd = gt.R - 1 - gc0;
    var gA0 = gEnd - GH.size, gLat = GH.size / 2;
    /* it must stand inside the tier, beyond the core, and leave room for a hall between */
    if (gA0 > T.core + T.room.w[0] + 4 && gLat < gt.R - 2) GHR = { arm: GH.arm, d: gd, a0: gA0, a1: gEnd, lat: gLat, kind: GH.kind, tier: gt.k };
  }
  allSt.forEach(function (o, si) {
    var t = o.t, s = o.s, ground = s.j === 0, first = si === 0, S = { i: si, tier: t.k, y: s.y, h: s.h, R: t.R, dungeon: !!s.dungeon };
    P.storeys.push(S);
    var suiteStorey = sp && t.k === sp.tier && !s.dungeon;
    if (suiteStorey) VC.suiteStorey(P, M, sp, S, s, si, allSt);
    /* the owner's blueprint (40d-vc-blueprint.js): its sheet in place of the generic arms (beside the suite's big rooms) */
    var bpC = VC.bpConf && VC.bpConf(M), bpHere = bpC && VC.bpSheet(bpC, t, s);
    if (bpHere) VC.bpStorey(P, M, S, s, si, allSt, bpC);
    /* what the suite keeps clear on this tier (the throne room's dome): halls stop short of it, rooms keep off it */
    var keepOut = (P.suite && P.suite.keep || []).filter(function (k) { return k.tier === t.k; });
    /* the arms: both axes; the axis arms reach the wall on the lowest storey of each tier, the others stop short */
    if (!suiteStorey && !bpHere) [[axis, 1], [[-axis[0], -axis[1]], 1], [perp, 0], [[-perp[0], -perp[1]], 0]].forEach(function (a, ai) {
      var d = a[0], reach = ground || a[1] ? t.R - 1 : Math.min(t.R - 1, T.arm);
      /* the arm's length from the core's middle: the axis arm runs from the core, the opposite one from the far side */
      var c0 = (cc[0] - M.x) * d[0] + (cc[1] - M.z) * d[1], start = T.core - 1.5, end = reach - c0;   /* it starts inside the core: no wall between */
      keepOut.forEach(function (k) {
        var lo = d[0] ? (d[0] > 0 ? k.x0 - cc[0] : cc[0] - k.x1) : (d[1] > 0 ? k.z0 - cc[1] : cc[1] - k.z1);   /* where the keep-out begins along the arm */
        var across = d[0] ? (cc[1] - T.hall / 2 < k.z1 && cc[1] + T.hall / 2 > k.z0) : (cc[0] - T.hall / 2 < k.x1 && cc[0] + T.hall / 2 > k.x0);
        if (across && lo < end) end = Math.min(end, lo - 1.5);
      });
      /* the great hall's storeys on its arm: the hall runs to the great hall's mouth (0.3 m into it, so no wall stands between) */
      var ghHere = GHR && !s.dungeon && t.k === GHR.tier && ai === GHR.arm && s.j === 0, ghUp = GHR && t.k === GHR.tier && ai === GHR.arm && s.j === 1, roomEnd = end;
      if (ghHere || ghUp) { end = GHR.a0 + 0.3; roomEnd = GHR.a0 - 0.6; }
      if (end - start < T.room.w[0] + 2) return;
      var hall = VC.intRect(cc, d, start, end, T.hall / 2, s.y, s.h, 'hall');
      hall.storey = si; hall.arm = ai; hall.d = d; hall.a0 = start; hall.a1 = end; P.halls.push(hall);
      var wing = GW && si === allSt.length - 1 && GW.wings[ai]; if (wing) hall.wing = wing;
      if (ghHere) {
        var next = allSt[si + 1] && allSt[si + 1].t === t ? allSt[si + 1].s : null, tall = next ? next.y - s.y + next.h : s.h;
        var ghH = VC.intRect(cc, d, GHR.a0, GHR.a1, GHR.lat, s.y, tall, 'greathall');
        ghH.storey = si; ghH.arm = ai; ghH.d = d; ghH.a0 = GHR.a0; ghH.a1 = GHR.a1; ghH.tall = !!next; ghH.great = true; P.halls.push(ghH);
        var mouth = [cc[0] + d[0] * GHR.a0, cc[1] + d[1] * GHR.a0];
        var ghR = Object.assign({}, ghH, { kind: GHR.kind, id: M.n + '.great', open: true, great: true, tier: t.k, side: 0, door: { x: mouth[0], z: mouth[1], w: T.hall - 0.4, n: [-d[0], -d[1]] } });
        P.rooms.push(ghR); P.great = ghR;
      }
      if (ghUp && P.great) {
        /* the gallery: four strips round the void behind a railing; the storey's hall opens onto the near strip */
        var g = T.atrium.gallery, A0 = GHR.a0, A1 = GHR.a1, Lt = GHR.lat, strips = [];
        [-1, 1].forEach(function (sd) { strips.push(VC.intSideRect(cc, d, sd, A0, A1, Lt - g, Lt)); });
        strips.push(VC.intSideRect(cc, d, 1, A0, A0 + g, -(Lt - g), Lt - g)); strips.push(VC.intSideRect(cc, d, 1, A1 - g, A1, -(Lt - g), Lt - g));
        strips.forEach(function (q) { P.floors.push({ x0: q.x0, x1: q.x1, z0: q.z0, z1: q.z1, y: s.y, kind: 'gallery', storey: si, noceil: true }); });
        var gal = VC.intRect(cc, d, A0, A1, Lt, s.y, s.h, 'gallery'); gal.storey = si; gal.arm = ai; gal.d = d; gal.nowalls = true; gal.nofloor = true; gal.great = true; P.halls.push(gal);
        gal.ring = strips.map(function (q) { return { x0: q.x0, x1: q.x1, z0: q.z0, z1: q.z1 }; });   /* what of the record is floor: the ring, not the void it stands round */
        VC.intRails(P, cc, d, A0 + g, A1 - g, Lt - g, s.y, si);
      }
      /* rooms along both sides */
      [-1, 1].forEach(function (side) {
        var a0 = T.start, idx = 0;
        while (a0 + T.room.w[0] <= roomEnd) {
          var w = T.room.w[0] + (T.room.w[1] - T.room.w[0]) * VC.intU(M.n, si * 8 + ai * 2 + (side > 0), idx, 1);
          if (a0 + w > roomEnd) w = roomEnd - a0;
          if (w < T.room.w[0] - 0.01) break;
          var dep = T.room.d, lat0 = T.hall / 2, room = VC.intSideRect(cc, d, side, a0, a0 + w, lat0, lat0 + dep, s.y, s.h);
          /* a room must stay inside the tier's wall, and off what the suite keeps clear */
          if (Math.max(Math.abs(room.x0 - M.x), Math.abs(room.x1 - M.x), Math.abs(room.z0 - M.z), Math.abs(room.z1 - M.z)) > t.R || keepOut.some(function (k) { return VC.intOverlap(room, k, 0.2); })) { a0 += w; idx++; continue; }
          room.storey = si; room.tier = t.k; room.arm = ai; room.side = side;
          /* its door: the middle of its wall on the hall */
          var dm = a0 + w / 2, dp = [cc[0] + d[0] * dm + -d[1] * side * lat0, cc[1] + d[1] * dm + d[0] * side * lat0];
          room.door = { x: dp[0], z: dp[1], w: T.doorW, n: [-(-d[1] * side), -(d[0] * side)] };
          room.kind = wing ? wing : s.dungeon ? VC.intPick(DG.purposes, VC.intU(M.n, si * 8 + ai * 2 + (side > 0), idx, 5)) : VC.intRoomKind(M, si, ai, side, idx, allSt.length);
          room.id = M.n + '.s' + si + '.a' + ai + (side > 0 ? 'r' : 'l') + idx;
          P.rooms.push(room);
          a0 += w + T.room.gap; idx++;
        }
      });
    });
    /* the core's stair hall, this storey */
    P.flights = P.flights.concat(VC.intCoreStair(P, S, allSt[si + 1] ? allSt[si + 1].s.y : M.top.y));
  });
  /* the rooms the great hall stands through give way (its own storeys) */
  if (P.great) P.rooms = P.rooms.filter(function (r) { return r === P.great || !VC.intOverlap(r, P.great, 0.2) || (r.storey !== P.great.storey && r.storey !== P.great.storey + 1); });
  VC.intAtria(P, allSt);
  if (sp) VC.suiteFinish(P, M, sp);
  /* the way in: each bottom door's tunnel, on the ground storey of tier 0, through the wall to its arm's hall */
  var g0i = allSt.findIndex(function (o) { return !o.s.dungeon; }), g0 = allSt[g0i];
  P.ground = g0i; if (DG) P.dungeon = { y0: allSt[0].s.y, y1: g0.s.y, R: tiers[0].R };
  doors.forEach(function (D, i) {
    var d = D.n, rFace = CANT.sq(M, D.x, D.z), cIn = (cc[0] - M.x) * d[0] + (cc[1] - M.z) * d[1];
    var along = (D.x - M.x) * -d[1] + (D.z - M.z) * d[0], ccA = (cc[0] - M.x) * -d[1] + (cc[1] - M.z) * d[0];
    var tun = { x0: 0, x1: 0, z0: 0, z1: 0, y: g0.s.y, h: Math.min(g0.s.h, T.tunnelH), kind: 'tunnel', door: D.id, storey: g0i };   /* the ground storey: above a dungeon it is storey 1 (the Fortress's walk was blocked at its hall's end for want of this) */
    /* the tunnel runs straight in from the door; if the door is off the hall's line it meets the wall's inner face
       and an inner passage runs along that face to the hall */
    /* it runs on into the passage (or the hall's end) it meets, so the two overlap and no wall stands between them */
    var a = [M.x + d[0] * (g0.t.R - 1 - T.tunnelW) + -d[1] * along, M.z + d[1] * (g0.t.R - 1 - T.tunnelW) + d[0] * along], b = [D.x + d[0] * 0.6, D.z + d[1] * 0.6];
    Object.assign(tun, VC.intSeg(a, b, T.tunnelW / 2));
    P.tunnels.push(tun);
    if (Math.abs(along - ccA) > T.hall / 2) {
      var e = [M.x + d[0] * (g0.t.R - 0.5 - T.tunnelW / 2) + -d[1] * along, M.z + d[1] * (g0.t.R - 0.5 - T.tunnelW / 2) + d[0] * along];
      var f = [M.x + d[0] * (g0.t.R - 0.5 - T.tunnelW / 2) + -d[1] * ccA, M.z + d[1] * (g0.t.R - 0.5 - T.tunnelW / 2) + d[0] * ccA];
      var pas = Object.assign({ y: g0.s.y, h: tun.h, kind: 'passage', door: D.id, storey: g0i }, VC.intSeg(e, f, T.tunnelW / 2));
      P.tunnels.push(pas);
      /* the rooms the passage would cut through give way */
      P.rooms = P.rooms.filter(function (r) { return r.storey !== g0i || !VC.intOverlap(r, pas, 0.2); });
    }
  });
  /* the blueprint's spine, doors and stairs, once the tunnels stand */
  if (P.bpLog) VC.bpFinish(P, M, allSt);
  /* the top: the core's last flights rise through the top deck into a stair house */
  P.house = VC.intStairHouse(P);
  if (P.house.keep) {
    var wk = VC.intWell(P), hole = [P.core.x - wk[0], P.core.x + wk[0], P.core.z - wk[1], P.core.z + wk[1]];
    CANT.rectMinus([P.house.x - P.house.hw, P.house.x + P.house.hw, P.house.z - P.house.hd, P.house.z + P.house.hd], [hole]).forEach(function (q) { P.floors.push({ x0: q[0], x1: q[1], z0: q[2], z1: q[3], y: P.house.y, kind: 'keep', storey: P.storeys.length - 1, top: true }); });
  }
  else VC.INT.keep[M.n] = [obb([P.house.x, P.house.z], [1, 0], P.house.hw + 3, P.house.hd + 3)];
  VC.intWalls(P);
  return P;
};
/* the atria (owner, 2026-10-15: "add some multi-storey open space inside them in places"): on every tier with two storeys
   or more, the lowest storey's hall on each TUNE.interiors.atrium arm is open to the storey above: that storey's hall
   keeps a railed gallery along both sides of the void and whole floor at its ends, the lower hall loses its ceiling over
   the void. The top tier's atria get a light well: a shaft from the atrium's ceiling to the deck (a slot in the deck,
   parapeted), so daylight falls down the void (rare: TUNE.interiors.atrium.wells) */
VC.intAtria = function (P, allSt) {
  var T = TUNE.interiors, A = T.atrium, cc = [P.core.x, P.core.z], g = A.gallery; if (!A) return;
  P.wells = [];
  P.tiers.forEach(function (t) {
    if (t.storeys.length < 2) return;
    var lo = allSt.findIndex(function (o) { return o.t === t && o.s.j === 0; }), up = allSt.findIndex(function (o) { return o.t === t && o.s.j === 1; });
    if (lo < 0 || up < 0) return;
    var top = t === P.tiers[P.tiers.length - 1] && t.storeys.length === 2 && A.wells;
    A.arms.forEach(function (ai) {
      var H0 = P.halls.filter(function (h) { return h.storey === lo && h.arm === ai && h.kind === 'hall'; })[0], H1 = P.halls.filter(function (h) { return h.storey === up && h.arm === ai && h.kind === 'hall'; })[0];
      if (!H0 || !H1) return;
      var a0 = T.core + 2, a1 = Math.min(H0.a1, H1.a1) - 1.5; if (a1 - a0 < 12) return;
      var d = H0.d, lat = T.hall / 2;
      H0.atrium = { a0: a0, a1: a1 }; H1.gallery = { a0: a0, a1: a1 };
      /* the lower hall keeps its ceiling only beyond the void */
      H0.noceil = true; var S0 = P.storeys[lo], S1 = P.storeys[up];
      (P.extraCeilings = P.extraCeilings || []);
      [[H0.a0, a0], [a1, H0.a1]].forEach(function (seg) { if (seg[1] - seg[0] < 0.2) return; var q = VC.intRect(cc, d, seg[0], seg[1], lat, S0.y, 0, 'x'); P.extraCeilings.push({ x0: q.x0, x1: q.x1, z0: q.z0, z1: q.z1, y: S0.y + S0.h, storey: lo }); });
      /* the upper hall's floor: whole at its ends, two strips along the void; the railing round the void */
      H1.nofloor = true;
      [[H1.a0, a0], [a1, H1.a1]].forEach(function (seg) { if (seg[1] - seg[0] < 0.2) return; var q = VC.intRect(cc, d, seg[0], seg[1], lat, S1.y, 0, 'x'); P.floors.push({ x0: q.x0, x1: q.x1, z0: q.z0, z1: q.z1, y: S1.y, kind: 'hall', storey: up, noceil: true }); });
      [-1, 1].forEach(function (sd) { var q = VC.intSideRect(cc, d, sd, a0, a1, lat - g, lat); P.floors.push({ x0: q.x0, x1: q.x1, z0: q.z0, z1: q.z1, y: S1.y, kind: 'gallery', storey: up, noceil: true }); });
      var qc = VC.intRect(cc, d, H1.a0, H1.a1, lat, S1.y, 0, 'x'), slot = null;
      if (top) { var wa0 = a0 + (a1 - a0) * 0.3, wa1 = a1 - (a1 - a0) * 0.3, qs = VC.intRect(cc, d, wa0, wa1, A.wellW / 2, 0, 0, 'x'); slot = [qs.x0, qs.x1, qs.z0, qs.z1]; }
      CANT.rectMinus([qc.x0, qc.x1, qc.z0, qc.z1], slot ? [slot] : []).forEach(function (r) { P.extraCeilings.push({ x0: r[0], x1: r[1], z0: r[2], z1: r[3], y: S1.y + S1.h, storey: up }); });
      VC.intRails(P, cc, d, a0, a1, lat - g, S1.y, up);
      if (slot) {
        /* the light well: the slot's shaft walls from the ceiling to the deck, a parapet on the deck, the deck's floor cut */
        var q = { x0: slot[0], x1: slot[1], z0: slot[2], z1: slot[3] }, yc = S1.y + S1.h, yd = P.M.top.y;
        P.wells.push({ x0: q.x0, x1: q.x1, z0: q.z0, z1: q.z1, y0: yc, y1: yd, storey: up });
        var tw = T.wallT;
        [[q.x0 - tw, q.x0, q.z0 - tw, q.z1 + tw], [q.x1, q.x1 + tw, q.z0 - tw, q.z1 + tw], [q.x0, q.x1, q.z0 - tw, q.z0], [q.x0, q.x1, q.z1, q.z1 + tw]].forEach(function (b) {
          P.boxes.push({ x0: b[0], x1: b[1], z0: b[2], z1: b[3], y0: yc, y1: yd + 0.9, kind: 'well', storey: up });
        });
        CANT.holes[P.n] = (CANT.holes[P.n] || []).concat([[q.x0, q.x1, q.z0, q.z1, yd]]);
      }
    });
  });
};
/* a railing (a low wall, kind 'rail') round a void's rectangle: along d from a0 to a1 at lateral +-lat, and across its
   ends; the host draws rails as a rail with posts (56-vc-interiors-host.js) */
VC.intRails = function (P, cc, d, a0, a1, lat, y, si) {
  var A = TUNE.interiors.atrium, t = A.railT, h = A.rail;
  [-1, 1].forEach(function (sd) { var q = VC.intSideRect(cc, d, sd, a0, a1, lat - t / 2, lat + t / 2); P.boxes.push({ x0: q.x0, x1: q.x1, z0: q.z0, z1: q.z1, y0: y, y1: y + h, kind: 'rail', storey: si }); });
  [[a0 - t / 2, a0 + t / 2], [a1 - t / 2, a1 + t / 2]].forEach(function (e) { var q = VC.intRect(cc, d, e[0], e[1], lat, 0, 0, 'x'); P.boxes.push({ x0: q.x0, x1: q.x1, z0: q.z0, z1: q.z1, y0: y, y1: y + h, kind: 'rail', storey: si }); });
};
/* a rectangle along direction d (an axis) from a0 to a1 out of the point c, half-width h: an axis-aligned box */
VC.intRect = function (c, d, a0, a1, h, y, hh, kind) {
  var p = [c[0] + d[0] * a0, c[1] + d[1] * a0], q = [c[0] + d[0] * a1, c[1] + d[1] * a1];
  return { x0: Math.min(p[0], q[0]) - Math.abs(d[1]) * h, x1: Math.max(p[0], q[0]) + Math.abs(d[1]) * h, z0: Math.min(p[1], q[1]) - Math.abs(d[0]) * h, z1: Math.max(p[1], q[1]) + Math.abs(d[0]) * h, y: y, h: hh, kind: kind };
};
/* a rectangle beside an arm: along d from a0 to a1, out to `side` from lat0 to lat1 */
VC.intSideRect = function (c, d, side, a0, a1, lat0, lat1, y, hh) {
  var n = [-d[1] * side, d[0] * side], P = [];
  [[a0, lat0], [a1, lat0], [a0, lat1], [a1, lat1]].forEach(function (q) { P.push([c[0] + d[0] * q[0] + n[0] * q[1], c[1] + d[1] * q[0] + n[1] * q[1]]); });
  var xs = P.map(function (p) { return p[0]; }), zs = P.map(function (p) { return p[1]; });
  return { x0: Math.min.apply(null, xs), x1: Math.max.apply(null, xs), z0: Math.min.apply(null, zs), z1: Math.max.apply(null, zs), y: y, h: hh, kind: 'room' };
};
/* an axis-aligned segment a-b, half-width h, as a box */
VC.intSeg = function (a, b, h) { return { x0: Math.min(a[0], b[0]) - (Math.abs(a[0] - b[0]) < 1e-6 ? h : 0), x1: Math.max(a[0], b[0]) + (Math.abs(a[0] - b[0]) < 1e-6 ? h : 0), z0: Math.min(a[1], b[1]) - (Math.abs(a[1] - b[1]) < 1e-6 ? h : 0), z1: Math.max(a[1], b[1]) + (Math.abs(a[1] - b[1]) < 1e-6 ? h : 0) }; };
VC.intOverlap = function (a, b, pad) { return a.x0 < b.x1 + pad && a.x1 > b.x0 - pad && a.z0 < b.z1 + pad && a.z1 > b.z0 - pad; };
/* a room's kind: the canton's purposes (one in TUNE.interiors.residence a residence), by a hash of where it is */
VC.intRoomKind = function (M, si, ai, side, idx, nSt) {
  var T = TUNE.interiors, u = VC.intU(M.n, si * 8 + ai * 2 + (side > 0), idx, 2), H = T.homes[M.n];
  /* homes (owner, 2026-10-09: "add more residences inside the guild, market, and granary cantons to help fill unfilled
     jobs"): a canton in TUNE.interiors.homes takes its own share of residences, and its top storeys are all homes */
  var share = H ? H.share : T.residence;
  if (H && nSt != null && si >= nSt - H.topStoreys) share = 1;
  if (u < share) return VC.intU(M.n, si, idx, 3) < 0.5 ? 'cottage' : 'living';
  return VC.intPick(T.purposes[M.n], VC.intU(M.n, si * 8 + ai * 2 + (side > 0), idx, 4));
};
/* the core's stair, one storey: up the -perp side of the well along the axis to a landing, back up the +perp side
   to the next floor. Returns the flights (records like CANT's) and puts the landing and the floor round the well in
   P.floors. */
VC.intCoreStair = function (P, S, yNext) {
  var T = TUNE.interiors, c = P.core, a = P.axis, p = P.perp, wl = T.well, rise = yNext - S.y, half = rise / 2, out = [];
  var at = function (u, v) { return [c.x + a[0] * u + p[0] * v, c.z + a[1] * u + p[1] * v]; };
  out.push({ canton: P.n, kind: 'core', a: at(-wl[1], -wl[0] / 2), b: at(wl[1], -wl[0] / 2), y0: S.y, y1: S.y + half, w: wl[0] - 0.6, base: S.y, storey: S.i });
  out.push({ canton: P.n, kind: 'core', a: at(wl[1], wl[0] / 2), b: at(-wl[1], wl[0] / 2), y0: S.y + half, y1: yNext, w: wl[0] - 0.6, base: S.y + half - 0.4, storey: S.i });
  /* the landing at the far end of the well, at half height */
  var l0 = at(wl[1], -wl[0]), l1 = at(wl[1] + 2.4, wl[0]);
  P.floors.push({ x0: Math.min(l0[0], l1[0]), x1: Math.max(l0[0], l1[0]), z0: Math.min(l0[1], l1[1]), z1: Math.max(l0[1], l1[1]), y: S.y + half, kind: 'landing', storey: S.i });
  return out;
};
/* the well cut through each floor over the core's stair: [half-width in x, in z]; 0.8 m short of the flights' ends
   along the stair, so each flight starts and lands on floor */
VC.intWell = function (P) { var wl = TUNE.interiors.well, a = wl[1] - 0.8; return Math.abs(P.axis[0]) > 0.5 ? [a, wl[0]] : [wl[0], a]; };
/* the stair house over the core on the top deck: walls on three sides, its door where the last flight arrives */
VC.intStairHouse = function (P) {
  var T = TUNE.interiors, c = P.core, w = T.well, M = P.M, GW = T.gateway && T.gateway[M.n];
  /* the gateway's own building is the house: nothing is built on the deck, its gate is the door */
  if (GW) return { gate: true, x: c.x, z: c.z, y: M.top.y, hw: w[0] + 3.6, hd: w[1] + 3.6, h: 0, door: [M.x + GW.gate[0], M.z + GW.gate[1]], n: GW.axis.slice() };
  if (M.top.ri) {
    /* the keep's floor at the ring's height, its walls round it, a door onto the ring where the stair arrives */
    var r = M.top.ri + 0.3, d = [M.x - P.axis[0] * (r - 0.9), M.z - P.axis[1] * (r - 0.9)];   /* its floor meets the ring */
    return { keep: true, x: M.x, z: M.z, y: M.top.y, hw: r, hd: r, h: Math.min(6, T.houseH), door: d, n: [-P.axis[0], -P.axis[1]] };   /* the door on the side the stair arrives */
  }
  var hw = Math.abs(P.axis[0]) > 0.5 ? w[1] + 3.6 : w[0] + 3.6, hd = Math.abs(P.axis[0]) > 0.5 ? w[0] + 3.6 : w[1] + 3.6;
  var door = [c.x - P.axis[0] * (w[1] + 3.6), c.z - P.axis[1] * (w[1] + 3.6)];
  return { x: c.x, z: c.z, y: P.M.top.y, hw: hw, hd: hd, h: T.houseH, door: door, n: [-P.axis[0], -P.axis[1]] };
};
/* the walls: every room's, hall's, tunnel's and the core's outline as wall boxes, with a gap at each door; the floor
   and ceiling slabs (a storey's floor has the core's well cut out where the stair rises through it) */
VC.intWalls = function (P) {
  var T = TUNE.interiors, t = T.wallT, B = P.boxes, F = P.floors, c = P.core, h = c.half, wl = T.well;
  /* the open spaces of a storey: what a wall line may not cross (a hall, a tunnel, a passage, the core) */
  var open = function (si) {
    var o = P.halls.filter(function (q) { return q.storey === si; }).concat(P.tunnels.filter(function (q) { return (q.storey || 0) === si; }));
    o.push({ x0: c.x - h, x1: c.x + h, z0: c.z - h, z1: c.z + h });
    return o;
  };
  /* one wall line from a to b (axis-aligned) on storey si, minus the doorways on it and minus where an open space
     other than `own` crosses it */
  var line = function (x0, z0, x1, z1, si, y, hh, own, doors, tag) {
    var alongX = Math.abs(z1 - z0) < 1e-6, a0 = alongX ? Math.min(x0, x1) : Math.min(z0, z1), a1 = alongX ? Math.max(x0, x1) : Math.max(z0, z1), L = alongX ? z0 : x0, iv = [[a0, a1]];
    var minus = function (lo, hi) { iv = [].concat.apply([], iv.map(function (s) { return lo >= s[1] || hi <= s[0] ? [s] : [[s[0], lo], [hi, s[1]]].filter(function (q) { return q[1] - q[0] > 0.05; }); })); };
    (doors || []).forEach(function (d) { if ((alongX ? Math.abs(d.z - L) : Math.abs(d.x - L)) > t) return; var m = alongX ? d.x : d.z; minus(m - d.w / 2, m + d.w / 2); });
    open(si).forEach(function (o) { if (o === own) return; var cross = alongX ? (o.z0 < L - 0.05 && o.z1 > L + 0.05) : (o.x0 < L - 0.05 && o.x1 > L + 0.05); if (cross) minus(alongX ? o.x0 : o.z0, alongX ? o.x1 : o.z1); });
    iv.forEach(function (s) {
      /* two open spaces that share a wall line (the suites' big rooms) build it once */
      var key = (alongX ? 'x' : 'z') + L.toFixed(2) + '|' + s[0].toFixed(2) + '|' + s[1].toFixed(2) + '|' + y.toFixed(2);
      if (seenWall[key]) return; seenWall[key] = 1;
      /* the blueprint's rooms and halls share walls of every length: a run already standing at this height is not built
         again over the stretch it covers */
      if (P.bp) {
        var lk = (alongX ? 'x' : 'z') + L.toFixed(2), runs = seenRun[lk] = seenRun[lk] || [], pcs = [[s[0], s[1]]];
        runs.forEach(function (q) { if (q[2] > y + 0.05 || q[3] < y + hh - 0.05) return; pcs = [].concat.apply([], pcs.map(function (p) { return q[0] >= p[1] || q[1] <= p[0] ? [p] : [[p[0], q[0]], [q[1], p[1]]].filter(function (x) { return x[1] - x[0] > 0.05; }); })); });
        pcs.forEach(function (p) { runs.push([p[0], p[1], y, y + hh]); B.push(alongX ? { x0: p[0], x1: p[1], z0: L - t / 2, z1: L + t / 2, y0: y, y1: y + hh, kind: 'wall', storey: si, of: tag } : { x0: L - t / 2, x1: L + t / 2, z0: p[0], z1: p[1], y0: y, y1: y + hh, kind: 'wall', storey: si, of: tag }); });
        return;
      }
      B.push(alongX ? { x0: s[0], x1: s[1], z0: L - t / 2, z1: L + t / 2, y0: y, y1: y + hh, kind: 'wall', storey: si, of: tag } : { x0: L - t / 2, x1: L + t / 2, z0: s[0], z1: s[1], y0: y, y1: y + hh, kind: 'wall', storey: si, of: tag }); });
  };
  var seenWall = {}, seenRun = {};
  var roomDoors = P.rooms.filter(function (r) { return r.door; }).map(function (r) { return Object.assign({ storey: r.storey }, r.door); }).concat(P.suiteDoors || [], P.bpDoors || []);
  /* a room: three walls (its hall side is the hall's); a great hall (open) has its hall record's walls and floor */
  P.rooms.forEach(function (r) {
    if (r.open) return;
    var e = [[r.x0, r.z0, r.x1, r.z0], [r.x0, r.z1, r.x1, r.z1], [r.x0, r.z0, r.x0, r.z1], [r.x1, r.z0, r.x1, r.z1]];
    if (r.bp) {
      /* a blueprint room: all four walls, cut at its doors (to halls, rooms, the suite's rooms), as tall as it stands */
      /* a room standing through storeys (under a void, a gallery) has its walls storey by storey, each cut at that storey's
         doors (the rooms round a gallery open onto it) */
      for (var ks = r.storey; ks <= (r.tallTo != null ? r.tallTo : r.storey); ks++) {
        var Sk = P.storeys[ks], Sn = P.storeys[ks + 1], yk = ks === r.storey ? r.y : Sk.y, hk = r.tallTo == null ? r.h : ks < r.tallTo && Sn ? Sn.y - yk : Sk.y + Sk.h - yk;
        var dsr = roomDoors.filter(function (d) { return d.storey === ks; });
        e.forEach(function (q) { line(q[0], q[1], q[2], q[3], ks, yk, hk, r, dsr, 'room'); });
      }
      F.push({ x0: r.x0, x1: r.x1, z0: r.z0, z1: r.z1, y: r.y, kind: 'room', storey: r.storey, room: r.id, h: r.tallTo != null ? r.h : undefined });
      return;
    }
    e.forEach(function (q) { var alongX = q[1] === q[3], L = alongX ? q[1] : q[0]; if ((alongX ? Math.abs(r.door.z - L) : Math.abs(r.door.x - L)) < 0.05) return; line(q[0], q[1], q[2], q[3], r.storey, r.y, r.h, r, [], 'room'); });
    F.push({ x0: r.x0, x1: r.x1, z0: r.z0, z1: r.z1, y: r.y, kind: 'room', storey: r.storey, room: r.id });
  });
  /* a hall, a tunnel, a passage: all four sides, opened where the doors are and where another open space meets it;
     a great hall's walls stand its two storeys; a gallery record (the storey above a great hall) has neither walls nor
     a whole floor (its strips are laid by the planner), it only keeps the storey's hall open at its end */
  P.halls.concat(P.tunnels).forEach(function (o) {
    var si = o.storey == null ? 0 : o.storey, ds = roomDoors.filter(function (d) { return d.storey === si; });
    if (!o.nowalls) [[o.x0, o.z0, o.x1, o.z0], [o.x0, o.z1, o.x1, o.z1], [o.x0, o.z0, o.x0, o.z1], [o.x1, o.z0, o.x1, o.z1]].forEach(function (q) {
      /* a tunnel's mouth (its end at its door) stays open */
      if (o.kind === 'tunnel' && (P.doorsOut || CANT.doors).concat(P.suite ? P.suite.exits : []).some(function (D) { return D.id === o.door && (q[1] === q[3] ? Math.abs(q[1] - D.z) < 1.5 : Math.abs(q[0] - D.x) < 1.5); })) return;
      line(q[0], q[1], q[2], q[3], si, o.y, o.h, o, ds, o.kind); });
    /* a tunnel or a passage lower than its storey has its ceiling on its own walls' tops (it was laid at the storey's
       height, 1 to 3.8 m over the walls: the as-built review of 2026-12-07, "ceilings over the records") */
    var So = P.storeys[si] || P.storeys[0], low = !o.great && (o.kind === 'tunnel' || o.kind === 'passage') && o.h != null && !!So && o.y + o.h < So.y + So.h - 0.05;
    if (!o.nofloor) F.push({ x0: o.x0, x1: o.x1, z0: o.z0, z1: o.z1, y: o.y, kind: o.kind, storey: si, h: o.great || low ? o.h : undefined, low: low || undefined, noceil: !!o.noceil });
  });
  /* the core: its floor round the well (whole on the ground storey, whose ceiling still has the well cut out: the stair
     rises through it), its four walls opened onto the halls */
  P.extraCeilings = P.extraCeilings || [];
  P.storeys.forEach(function (S) {
    var wx = VC.intWell(P)[0], wz = VC.intWell(P)[1], ring = [[c.x - h, c.x + h, c.z - h, c.z - wz], [c.x - h, c.x + h, c.z + wz, c.z + h], [c.x - h, c.x - wx, c.z - wz, c.z + wz], [c.x + wx, c.x + h, c.z - wz, c.z + wz]];
    if (S.i === 0) { F.push({ x0: c.x - h, x1: c.x + h, z0: c.z - h, z1: c.z + h, y: S.y, kind: 'core', storey: S.i, noceil: true }); ring.forEach(function (q) { P.extraCeilings.push({ x0: q[0], x1: q[1], z0: q[2], z1: q[3], y: S.y + S.h, storey: S.i }); }); }
    else ring.forEach(function (q) { F.push({ x0: q[0], x1: q[1], z0: q[2], z1: q[3], y: S.y, kind: 'core', storey: S.i }); });
    var self = open(S.i).filter(function (o) { return o.x0 === c.x - h && o.z0 === c.z - h; })[0];
    /* (cut at the doors that open onto the core: the blueprint's rooms beside it had their doorways walled up again by
       the core's own wall, 0.3 m inside the door line; the as-built review of 2026-12-07) */
    var dsc = roomDoors.filter(function (d) { return d.storey === S.i; });
    [[c.x - h, c.z - h, c.x + h, c.z - h], [c.x - h, c.z + h, c.x + h, c.z + h], [c.x - h, c.z - h, c.x - h, c.z + h], [c.x + h, c.z - h, c.x + h, c.z + h]].forEach(function (q) { line(q[0], q[1], q[2], q[3], S.i, S.y, S.h, self, dsc, 'core'); });
  });
  /* the ceilings: every floor but the landings and the gallery strips, at its storey's height (a great hall's at its own,
     two storeys up), plus the atria's and the core's (above) */
  P.ceilings = [];
  F.forEach(function (f) {
    if (f.kind === 'landing' || f.kind === 'keep' || f.noceil) return;
    var S = P.storeys[f.storey] || P.storeys[0], y = f.h != null ? f.y + f.h : S.y + S.h;
    if (!f.low) { P.ceilings.push({ x0: f.x0, x1: f.x1, z0: f.z0, z1: f.z1, y: y, storey: f.storey }); return; }
    /* a low tunnel's: not where it runs into a taller hall or the core (their own ceilings roof that) */
    var tall = P.halls.filter(function (q) { return q.storey === f.storey && !q.nofloor && q.y + q.h > y + 0.05; }).map(function (q) { return [q.x0, q.x1, q.z0, q.z1]; });
    tall.push([c.x - h, c.x + h, c.z - h, c.z + h]);
    CANT.rectMinus([f.x0, f.x1, f.z0, f.z1], tall).forEach(function (q) { if (q[1] - q[0] > 0.05 && q[3] - q[2] > 0.05) P.ceilings.push({ x0: q[0], x1: q[1], z0: q[2], z1: q[3], y: y, storey: f.storey }); });
  });
  P.ceilings = P.ceilings.concat(P.extraCeilings);
  /* the shell: each tier's outer wall, inside its stone, round the storeys (the walker's, VC.intWalk), opened at the tunnels */
  P.shell = [];
  P.tiers.forEach(function (tr) {
    var M = P.M, R = tr.R, o = T.wall;
    [[1, 0], [-1, 0], [0, 1], [0, -1]].forEach(function (n) {
      var alongX = n[0] === 0, L0 = (alongX ? M.z : M.x) + (alongX ? n[1] : n[0]) * (R + o / 2), iv = [[-R - o, R + o]];
      P.tunnels.forEach(function (tu) { if ((tu.tier == null ? P.tiers[0].k : tu.tier) !== tr.k) return; var cross = alongX ? (tu.z0 < L0 && tu.z1 > L0) : (tu.x0 < L0 && tu.x1 > L0); if (!cross) return;
        var lo = (alongX ? tu.x0 - M.x : tu.z0 - M.z), hi = (alongX ? tu.x1 - M.x : tu.z1 - M.z); iv = [].concat.apply([], iv.map(function (s) { return lo >= s[1] || hi <= s[0] ? [s] : [[s[0], lo], [hi, s[1]]].filter(function (q) { return q[1] - q[0] > 0.05; }); })); });
      iv.forEach(function (s) { P.shell.push(alongX ? [M.x + s[0], M.x + s[1], L0 - o / 2, L0 + o / 2, tr.y0 + 0.3, tr.y1 - 0.3] : [L0 - o / 2, L0 + o / 2, M.z + s[0], M.z + s[1], tr.y0 + 0.3, tr.y1 - 0.3]); });
    });
  });
};

/* ---------------------------------------------------------------- the Ancestry's catacombs
   Cut into the solid core at the apron's level, from its dock's door: a cross of galleries (the axis one from the
   door) and a grid of side galleries every TUNE.interiors.cata.every m, ossuary niches along every gallery wall, tomb
   chambers off the side galleries. One storey. */
VC.intPlanCatacombs = function (M) {
  var T = TUNE.interiors, C = T.cata, door = CANT.doors.filter(function (d) { return d.canton === M.n; })[0];
  /* the core's narrowest slice within the catacombs' height bounds them */
  var y = M.apron.y, sl = M.stack.filter(function (s) { return s.sh === 'box' && s.y1 > y + 0.5 && s.y0 < y + C.h && s.hb < M.apron.ro - 1; });
  if (!sl.length) return null;
  var R = sl.reduce(function (m, s) { return Math.min(m, s.hb); }, Infinity) - T.wall, axis = door ? door.n : [1, 0], perp = [-axis[1], axis[0]], c = [M.x, M.z];
  var P = { n: M.n, M: M, axis: axis, perp: perp, rooms: [], halls: [], tunnels: [], flights: [], boxes: [], floors: [], storeys: [{ i: 0, y: y, h: C.h, R: R }], catacombs: true };
  var g = C.galleryW / 2, every = C.every;
  /* the galleries: the main one along the axis on the door's line (door to far wall), the cross one through the middle,
     side galleries parallel to the main one */
  var along = door ? CANT.cl((door.x - M.x) * perp[0] + (door.z - M.z) * perp[1], -R + 10, R - 10) : 0, m0 = [c[0] + perp[0] * along, c[1] + perp[1] * along];
  P.halls.push(Object.assign(VC.intRect(m0, axis, -R + 2, R - 1, g, y, C.h, 'gallery'), { storey: 0 }));
  P.halls.push(Object.assign(VC.intRect(c, perp, -R + 2, R - 1, g, y, C.h, 'gallery'), { storey: 0 }));
  for (var s = every; s < 2 * R; s += every) [-1, 1].forEach(function (sg) {
    var off = along + s * sg; if (Math.abs(off) > R - every / 2) return;
    var o = [c[0] + perp[0] * off, c[1] + perp[1] * off];
    P.halls.push(Object.assign(VC.intRect(o, axis, -R + 4, R - 3, g, y, C.h, 'gallery'), { storey: 0 }));
    /* tomb chambers off it, between it and the next */
    for (var a = -R + 8, i = 0; a < R - 14; a += C.tomb[0] + 3, i++) {
      if (VC.intU(M.n, s, i, 7) > C.tombShare) continue;
      var side = sg, room = VC.intSideRect(o, axis, side, a, a + C.tomb[0], g, g + C.tomb[1], y, C.h);
      if (Math.abs((room.x0 + room.x1) / 2 - c[0]) * Math.abs(perp[0]) + Math.abs((room.z0 + room.z1) / 2 - c[1]) * Math.abs(perp[1]) > R - 2) continue;
      var dm = a + C.tomb[0] / 2, dp = [o[0] + axis[0] * dm + -axis[1] * side * g, o[1] + axis[1] * dm + axis[0] * side * g];
      room.door = { x: dp[0], z: dp[1], w: 1.6, n: [axis[1] * side, -axis[0] * side] };
      room.kind = 'tomb'; room.id = M.n + '.t' + s + '.' + sg + '.' + i; room.storey = 0; room.tier = 0;
      P.rooms.push(room);
    }
  });
  /* the galleries themselves are catacomb rooms for the placer: niches along their walls */
  P.halls.forEach(function (h, i) { P.rooms.push(Object.assign({}, h, { kind: 'catacomb', id: M.n + '.g' + i, storey: 0, gallery: true, door: null })); });
  /* the way in: from the door, on into the main gallery (overlapping it) */
  if (door) P.tunnels.push(Object.assign({ y: y, h: C.h, kind: 'tunnel', door: door.id }, VC.intSeg([door.x - axis[0] * (CANT.sq(M, door.x, door.z) - R + 6), door.z - axis[1] * (CANT.sq(M, door.x, door.z) - R + 6)], [door.x + axis[0] * 0.6, door.z + axis[1] * 0.6], C.galleryW / 2)));
  P.core = { x: c[0], z: c[1], half: 0 };
  VC.intWallsCatacombs(P);
  return P;
};
VC.intWallsCatacombs = function (P) {
  var F = P.floors;
  P.halls.concat(P.tunnels).forEach(function (h) { F.push({ x0: h.x0, x1: h.x1, z0: h.z0, z1: h.z1, y: h.y, kind: 'gallery', storey: 0 }); });
  P.rooms.forEach(function (r) { if (!r.gallery) F.push({ x0: r.x0, x1: r.x1, z0: r.z0, z1: r.z1, y: r.y, kind: 'room', storey: 0, room: r.id }); });
  P.ceilings = F.map(function (f) { return { x0: f.x0, x1: f.x1, z0: f.z0, z1: f.z1, y: f.y + TUNE.interiors.cata.h, storey: 0 }; });
  /* the walls: the union of floors' outlines, minus where they meet (a 2D grid of 1 m cells, its boundary as walls) */
  var c = 1, x0 = Infinity, x1 = -Infinity, z0 = Infinity, z1 = -Infinity;
  F.forEach(function (f) { x0 = Math.min(x0, f.x0); x1 = Math.max(x1, f.x1); z0 = Math.min(z0, f.z0); z1 = Math.max(z1, f.z1); });
  var nx = Math.ceil((x1 - x0) / c) + 2, nz = Math.ceil((z1 - z0) / c) + 2, G = new Uint8Array(nx * nz);
  F.forEach(function (f) { for (var i = Math.floor((f.x0 - x0) / c) + 1; i < Math.ceil((f.x1 - x0) / c) + 1; i++) for (var j = Math.floor((f.z0 - z0) / c) + 1; j < Math.ceil((f.z1 - z0) / c) + 1; j++) G[j * nx + i] = 1; });
  var y = P.storeys[0].y, h = TUNE.interiors.cata.h, t = TUNE.interiors.wallT;
  for (var j = 0; j < nz; j++) { var run = -1; for (var i = 0; i <= nx; i++) { var e = i < nx && j > 0 && G[j * nx + i] !== G[(j - 1) * nx + i]; if (e && run < 0) run = i; if (!e && run >= 0) { var zz = z0 + (j - 1) * c; P.boxes.push({ x0: x0 + (run - 1) * c, x1: x0 + (i - 1) * c, z0: zz - t / 2, z1: zz + t / 2, y0: y, y1: y + h, kind: 'wall', storey: 0 }); run = -1; } } }
  /* (the walls along x are done; along z below, then the door's mouth is opened) */
  for (var i2 = 0; i2 < nx; i2++) { var run2 = -1; for (var j2 = 0; j2 <= nz; j2++) { var e2 = j2 < nz && i2 > 0 && G[j2 * nx + i2] !== G[j2 * nx + i2 - 1]; if (e2 && run2 < 0) run2 = j2; if (!e2 && run2 >= 0) { var xx = x0 + (i2 - 1) * c; P.boxes.push({ x0: xx - t / 2, x1: xx + t / 2, z0: z0 + (run2 - 1) * c, z1: z0 + (j2 - 1) * c, y0: y, y1: y + h, kind: 'wall', storey: 0 }); run2 = -1; } } }
  /* the tunnel's mouth at its door stays open */
  CANT.doors.filter(function (D) { return D.canton === P.n; }).forEach(function (D) {
    var g = TUNE.interiors.cata.galleryW / 2 + 0.6, m = [D.x - D.n[1] * g, D.x + D.n[1] * g, D.z - D.n[0] * g, D.z + D.n[0] * g], mx0 = Math.min(m[0], m[1]) - Math.abs(D.n[0]) * 2.5, mx1 = Math.max(m[0], m[1]) + Math.abs(D.n[0]) * 2.5, mz0 = Math.min(m[2], m[3]) - Math.abs(D.n[1]) * 2.5, mz1 = Math.max(m[2], m[3]) + Math.abs(D.n[1]) * 2.5;
    P.boxes = P.boxes.filter(function (b) { return !(b.x0 < mx1 && b.x1 > mx0 && b.z0 < mz1 && b.z1 > mz0); });
  });
};

/* ---------------------------------------------------------------- what a deck layout keeps clear of: the stair house */
VC.intKeep = function (n) { return (VC.INT.keep && VC.INT.keep[n]) || []; };

/* ---------------------------------------------------------------- the walk registry: floors, flights, walls */
VC.intWalk = function (W) {
  W = W || KWALK; var n = 0;
  Object.keys(VC.INT.cantons).forEach(function (cn) {
    var P = VC.INT.cantons[cn], tag = 'interior:' + cn;
    P.floors.forEach(function (f) { W.floor({ rect: [f.x0, f.x1, f.z0, f.z1], y: f.y, name: cn + ' ' + f.kind, tag: tag }); n++; });
    P.flights.forEach(function (f) { W.strip({ a: [f.a[0], f.a[1], f.y0], b: [f.b[0], f.b[1], f.y1], w: f.w, name: cn + ' core stair', tag: tag }); });
    P.boxes.forEach(function (b) { if (b.kind === 'wall' || b.kind === 'rail' || b.kind === 'well') W.block([b.x0, b.x1, b.z0, b.z1, b.y0 + 0.05, b.y1], tag); });
    (P.shell || []).forEach(function (s) { W.block(s, tag + ':shell'); });
    if (P.house && !P.house.gate) {
      /* the stair house's walls on the deck: three sides, the door side open */
      var H = P.house, t = TUNE.interiors.wallT, x0 = H.x - H.hw, x1 = H.x + H.hw, z0 = H.z - H.hd, z1 = H.z + H.hd;
      [[x0, x1, z0 - t / 2, z0 + t / 2, [0, -1]], [x0, x1, z1 - t / 2, z1 + t / 2, [0, 1]], [x0 - t / 2, x0 + t / 2, z0, z1, [-1, 0]], [x1 - t / 2, x1 + t / 2, z0, z1, [1, 0]]].forEach(function (w) {
        if (w[4][0] === H.n[0] && w[4][1] === H.n[1]) return;
        W.block([w[0], w[1], w[2], w[3], H.y + 0.05, H.y + H.h], tag);
      });
    }
    /* what the summit's sheet stands on the deck (40d VC.bpSummit): columns, the beacon, the kiosks, the pool, the railing */
    (P.summit ? P.summit.blocks : []).forEach(function (b) { W.block(b, tag); });
  });
  return n;
};

/* ---------------------------------------------------------------- the entrances, outside: a portal at each bottom
   door (Voth's plinth-door idiom: a porch block stood out from the battered tier face, a dark opening in it, pilasters,
   a lintel) and the stair house on the top deck over the core (walls on three sides, its door where the last flight
   arrives, a flat roof with a parapet and a lantern) */
VC.intEntrances = function () {
  var T = TUNE.interiors, B = VOTH;
  return VC.capture('entrances', 2, function () {
    Object.keys(VC.INT.cantons).forEach(function (cn) {
      var P = VC.INT.cantons[cn], M = P.M, tone = M.tone;
      (P.catacombs ? CANT.doors.filter(function (d) { return d.canton === cn; }) : P.doorsOut).concat(P.suite ? P.suite.exits : []).forEach(function (D) {
        var n = D.n, ry = Math.atan2(n[0], n[1]), w = D.w || T.tunnelW, th = D.h || T.tunnelH, at = function (o, s) { return [D.x + n[0] * o + -n[1] * s, D.z + n[1] * o + n[0] * s]; };
        var grand = D.entrance ? 1.6 : 1, gilt = D.entrance && cn === 'Palace';                                        /* a suite's main entrance: a taller porch, gilt in the Palace's case */
        var pc = at(0.4, 0); B.BOX(pc[0], D.y - 0.2, pc[1], w + 3.4 * grand, th + 2.2 * grand, 2.4, ry, B.shade(tone, 0.04));          /* the porch */
        var oc = at(1.62, 0); B.BOX(oc[0], D.y, oc[1], w - 0.2, th - 0.2, 0.12, ry, B.shade(tone, -0.62));            /* the opening */
        [-1, 1].forEach(function (s) { var pp = at(1.75, s * (w / 2 + 0.6)); B.BOX(pp[0], D.y - 0.2, pp[1], 0.9, th + 1.4 * grand, 0.5, ry, gilt ? 0xd0a53c : B.shade(tone, 0.12), gilt ? 'metal' : undefined); });
        var lc = at(1.8, 0); B.BOX(lc[0], D.y + th + 0.9 * grand, lc[1], w + 2.8, 0.9, 0.7, ry, gilt ? 0xd0a53c : B.shade(tone, 0.16), gilt ? 'metal' : undefined);          /* the lintel */
        var sc = at(2.6, 0); B.BOX(sc[0], D.y - 0.15, sc[1], w + 1.6, 0.3, 1.6, ry, B.shade(tone, -0.08));                  /* the sill */
      });
      var H = P.house; if (!H || H.keep) return;
      if (H.gate) { B.BOX(H.x, H.y - 0.02, H.z, (Math.abs(P.axis[0]) > 0.5 ? T.well[1] : T.well[0]) * 2, 0.06, (Math.abs(P.axis[0]) > 0.5 ? T.well[0] : T.well[1]) * 2, 0, 0x1c1814); return; }   /* inside the gateway: the well's mouth only */
      var t = 0.9, x0 = H.x - H.hw, x1 = H.x + H.hw, z0 = H.z - H.hd, z1 = H.z + H.hd, col = B.shade(tone, 0.06), y = H.y;
      [[x0, x1, z0, [0, -1]], [x0, x1, z1, [0, 1]], [z0, z1, x0, [-1, 0]], [z0, z1, x1, [1, 0]]].forEach(function (s) {
        var n = s[3], alongX = n[0] === 0, mid = (s[0] + s[1]) / 2, len = s[1] - s[0], door = n[0] === H.n[0] && n[1] === H.n[1];
        var put = function (a0, a1, h, yy, c) { var m = (a0 + a1) / 2; if (alongX) B.BOX(m, yy, s[2], a1 - a0, h, t, 0, c); else B.BOX(s[2], yy, m, t, h, a1 - a0, 0, c); };
        if (!door) put(s[0], s[1], H.h, y, col);
        else { put(s[0], mid - 2.4, H.h, y, col); put(mid + 2.4, s[1], H.h, y, col); put(mid - 2.4, mid + 2.4, H.h - 3.8, y + 3.8, B.shade(col, 0.1)); }
      });
      B.BOX(H.x, y + H.h, H.z, H.hw * 2 + 1.6, 0.6, H.hd * 2 + 1.6, 0, B.shade(tone, -0.1));                                /* the roof slab */
      [[0, -1], [0, 1], [-1, 0], [1, 0]].forEach(function (n) { if (n[0]) B.BOX(H.x + n[0] * (H.hw + 0.6), y + H.h + 0.6, H.z, 0.5, 0.9, H.hd * 2 + 1.6, 0, B.shade(tone, 0.1)); else B.BOX(H.x, y + H.h + 0.6, H.z + n[1] * (H.hd + 0.6), H.hw * 2 + 1.6, 0.9, 0.5, 0, B.shade(tone, 0.1)); });
      B.FR3(H.x, y + H.h + 0.6, H.z, 2.4, 3.2, 2.4, 0, B.shade(tone, 0.14));                                               /* the lantern */
      B.BOX(H.x, y - 0.02, H.z, (Math.abs(P.axis[0]) > 0.5 ? T.well[1] : T.well[0]) * 2, 0.06, (Math.abs(P.axis[0]) > 0.5 ? T.well[0] : T.well[1]) * 2, 0, 0x1c1814);   /* the well's mouth */
    });
  });
};
