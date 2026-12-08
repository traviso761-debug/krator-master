// ================================================================= STAR ARCOLOGY — the plan as records  [G data]
// The Star Arcology: an Ancient arcology of terraced, layered star-plan halls (the owner's references, 2026-12-08: a
// faceted Ancient gate of dark metal with gold trim and cyan gems; chevron chains of gabled stars on a black plain; a
// stepped star of rotated layers in geometric gardens; a star-fort city with radial arms). Plain records keyed by stable
// ids, a pure function of (seed, edits): no THREE, no DOM. The draw fragments (50-55) read these; so do the audit, the
// node test and, transliterated, Godot.
//
//   SA.SPECS(seed)                 the star specs before expansion (one per star, by id): centre, points, tier specs
//   SA.applyEdits(specs, edits)    edits {set: {id: {field: value}}} as deltas by id -> {applied, skipped}
//   SA.expand(spec)                a star record: every tier's outline radii, heights, ring, crown, decks
//   SA.plan({seed, edits})         {seed, stars, plinths, fort, gate, portal, pools, lamps, beds, axes, decks}
//   SA.groundH(x, z) / SA.waterH(x, z)   the site's ground (flat in the fort, a black cinder plain beyond) and pools
//   SA.footprint(star)             its tier-0 outline; SA.recordAt(plan, x, z) the star whose footprint holds (x, z)
//   SA.settlementSlots(plan)       households, population and jobs by deck use, for core/simulation in a host settlement
//   SA.portals(plan)               the connection sockets a host settlement joins its streets to
(function () {
  'use strict';
  var PI = Math.PI, TAU = SA.TAU, r3 = SA.r3;
  var DECK_H = 4.3;

  // Plinths: the outer star fort (12 points, valleys on the four axes) and the inner terrace under the Grand Star
  SA.DIM = {
    DECK_H: DECK_H,
    P0: { id: 'sa.plinth.fort', n: 12, R: 640, r: 545, rot: PI / 2 - PI / 12, y0: 0, y1: 4 },
    P1: { id: 'sa.plinth.terrace', n: 8, R: 250, r: 168, rot: PI / 2, y0: 4, y1: 6 },
    FORT_WALL: { h: 6, t: 4, gateHalf: 30 },
    POOL: { x: 9, level: 4.35, rim: 4.55, segs: [[290, 355], [372, 437], [454, 519]] },
    FLAT_R: 720
  };

  function tierSpec(R, ratio, wall, ring, extra) {
    return Object.assign({ R: R, ratio: ratio, wall: wall, ring: ring || null }, extra || {});
  }

  SA.SPECS = function (seed) {
    var s = seed == null ? 8128 : (seed | 0), D = SA.DIM, specs = [];
    // 1. The Grand Star: eight points, five tiers, the last turned half a point under the crown and spire
    specs.push({
      id: 'sa.grand', name: 'Grand Star', kind: 'grand', cx: 0, cz: 0, n: 8, rot: PI / 2, base: D.P1.y1,
      uses: [['civic', 'market', 'work', 'work', 'civic', 'market'], ['living', 'living', 'living', 'rec', 'living'],
        ['living', 'living', 'work', 'rec'], ['civic', 'rec', 'civic'], ['civic', 'civic']],
      tiers: [
        tierSpec(170, 0.52, 12, { s: 0.72, rise: 30 }),
        tierSpec(112, 0.52, 10, { s: 0.70, rise: 24 }),
        tierSpec(72, 0.52, 9, { s: 0.68, rise: 18 }),
        tierSpec(44, 0.52, 7, { s: 0.66, rise: 14 }),
        tierSpec(13.5, 0.55, 6, null, { turn: PI / 8, crown: 22 })
      ],
      spire: 42
    });
    // 2. Three chevron spines of five stars each on the east, west and north axes (the south is the processional)
    [['e', 0], ['w', PI], ['n', -PI / 2]].forEach(function (ax) {
      var radii = [40, 36, 32, 28, 24], d = D.P1.R + radii[0] + 6;
      radii.forEach(function (R, i) {
        if (i > 0) d += 0.75 * (radii[i - 1] + R);
        specs.push({
          id: 'sa.spine.' + ax[0] + '.' + i, name: 'Spine ' + ax[0].toUpperCase() + ' star ' + (i + 1), kind: 'spine',
          chain: 'sa.spine.' + ax[0], link: i,
          cx: r3(d * Math.cos(ax[1])), cz: r3(d * Math.sin(ax[1])), n: 6, rot: ax[1], base: D.P0.y1,
          uses: [['living', 'living', 'work'], ['living', 'rec']],
          tiers: [tierSpec(R, 0.56, 6, { s: 0.64, rise: r3(R * 0.38) }), tierSpec(r3(R * 0.64 - 4.5), 0.56, 4.5, null, { crown: r3(R * 0.44) })],
          spire: r3(8 + 6 * KRAND.unit(KRAND.hash(s, 11, i, ax[0].charCodeAt(0))))
        });
      });
    });
    // 3. Four satellite stars on the diagonals, three tiers each, among the gardens
    ['se', 'sw', 'nw', 'ne'].forEach(function (k, i) {
      var a = PI / 4 + i * PI / 2;
      specs.push({
        id: 'sa.sat.' + k, name: 'Satellite star ' + k.toUpperCase(), kind: 'satellite',
        cx: r3(360 * Math.cos(a)), cz: r3(360 * Math.sin(a)), n: 6, rot: a, base: D.P0.y1,
        uses: [['rec', 'work', 'civic'], ['work', 'rec'], ['rec']],
        tiers: [
          tierSpec(56, 0.54, 8, { s: 0.66, rise: 18 }),
          tierSpec(32, 0.54, 6, { s: 0.64, rise: 12 }),
          tierSpec(9, 0.56, 4.3, null, { turn: PI / 6, crown: 12 })
        ],
        spire: 20
      });
    });
    // 4. Sixteen garden kiosks on the 470 m ring, half a step off the axes
    for (var k = 0; k < 16; k++) {
      var ka = (k + 0.5) * PI / 8;
      specs.push({
        id: 'sa.kiosk.' + k, name: 'Garden kiosk ' + (k + 1), kind: 'kiosk',
        cx: r3(470 * Math.cos(ka)), cz: r3(470 * Math.sin(ka)), n: 8, rot: ka, base: D.P0.y1,
        uses: [['rec']],
        tiers: [tierSpec(10, 0.5, 4, null, { crown: 8 })],
        spire: 4
      });
    }
    // 5. The two wing stars flanking the outer gate
    [-1, 1].forEach(function (sd) {
      specs.push({
        id: 'sa.gatewing.' + (sd < 0 ? 'w' : 'e'), name: 'Gate wing star ' + (sd < 0 ? 'W' : 'E'), kind: 'wing',
        cx: 44 * sd, cz: 512, n: 8, rot: PI / 2, base: D.P0.y1,
        uses: [['civic', 'work']],
        tiers: [tierSpec(16, 0.52, 8, null, { crown: 14 })],
        spire: 10
      });
    });
    return specs;
  };

  SA.applyEdits = function (specs, edits) {
    var res = { applied: 0, skipped: 0 };
    var set = edits && edits.set ? edits.set : {};
    var byId = {};
    specs.forEach(function (sp) { byId[sp.id] = sp; });
    Object.keys(set).forEach(function (id) {
      var sp = byId[id], d = set[id];
      if (!sp) { res.skipped++; return; }
      ['cx', 'cz', 'rot', 'n', 'spire', 'name'].forEach(function (f) { if (d[f] != null) sp[f] = d[f]; });
      if (d.scale != null) sp.tiers.forEach(function (t) { t.R = r3(t.R * d.scale); });
      res.applied++;
    });
    return res;
  };

  SA.expand = function (sp) {
    var y = sp.base, tiers = [], turn = 0;
    sp.tiers.forEach(function (t, k) {
      turn += t.turn == null ? 0 : t.turn;
      var rot = sp.rot + turn, r = r3(t.R * t.ratio);
      // decks fill the wall and the lower part of the roof above it (attic decks under the folded star roof)
      var roofH = t.ring ? t.ring.rise * 0.55 : (t.crown == null ? 0 : t.crown * 0.35);
      var nWall = Math.max(1, Math.round(t.wall / DECK_H)), dh = t.wall / nWall;
      var nDecks = nWall + Math.floor(roofH / DECK_H);
      var uses = (sp.uses && sp.uses[k]) || ['living'];
      var decks = [];
      var area = SA.polyArea(SA.starPts(sp.n, t.R, r, rot, 0, 0));
      for (var d = 0; d < nDecks; d++) {
        var inRoof = d >= nWall, dy = inRoof ? t.wall + (d - nWall) * DECK_H : d * dh;
        var shrink = inRoof ? Math.pow(1 - (1 - (t.ring ? t.ring.s : 0.4)) * ((d - nWall + 1) * DECK_H) / Math.max(roofH, DECK_H) * 0.5, 2) : 1;
        decks.push({ id: sp.id + '.t' + k + '.d' + d, y: r3(y + dy), h: r3(inRoof ? DECK_H : dh), use: uses[d % uses.length], area: r3(area * shrink), roof: inRoof });
      }
      var T = {
        id: sp.id + '.t' + k, k: k, n: sp.n, R: t.R, r: r, rot: rot, y0: r3(y), y1: r3(y + t.wall), wall: t.wall,
        ring: t.ring ? { s: t.ring.s, rise: t.ring.rise, y: r3(y + t.wall + t.ring.rise) } : null,
        crown: t.crown == null ? null : { rise: t.crown, y: r3(y + t.wall + t.crown) },
        decks: decks
      };
      tiers.push(T);
      y = T.ring ? T.ring.y : (T.crown ? T.crown.y : T.y1);
    });
    var top = tiers[tiers.length - 1];
    return {
      id: sp.id, name: sp.name, kind: sp.kind, chain: sp.chain || null, link: sp.link == null ? null : sp.link,
      cx: sp.cx, cz: sp.cz, n: sp.n, rot: sp.rot, base: sp.base, tiers: tiers,
      spire: { y0: top.crown ? top.crown.y : top.y1, h: sp.spire, y1: r3((top.crown ? top.crown.y : top.y1) + sp.spire) },
      height: r3((top.crown ? top.crown.y : top.y1) + sp.spire)
    };
  };

  SA.outline = function (star, k, ringTop) {
    var t = star.tiers[k];
    var pts = SA.starPts(star.n, t.R, t.r, t.rot, star.cx, star.cz);
    return ringTop && t.ring ? SA.scalePts(pts, t.ring.s, star.cx, star.cz) : pts;
  };
  SA.footprint = function (star) { return SA.outline(star, 0, false); };

  SA.plan = function (opts) {
    var o = opts || {}, seed = o.seed == null ? 8128 : (o.seed | 0), D = SA.DIM;
    var specs = SA.SPECS(seed);
    var editRes = SA.applyEdits(specs, o.edits);
    var stars = specs.map(SA.expand);
    var P = {
      id: 'sa', name: 'Star Arcology', seed: seed, culture: 'ancient', state: 'intact', edits: editRes,
      stars: stars,
      plinths: [D.P0, D.P1].map(function (p) {
        return { id: p.id, n: p.n, R: p.R, r: p.r, rot: p.rot, y0: p.y0, y1: p.y1, pts: SA.starPts(p.n, p.R, p.r, p.rot, 0, 0) };
      }),
      axes: [
        { id: 'sa.axis.s', name: 'Processional axis', a: PI / 2, w: 22 },
        { id: 'sa.axis.e', name: 'East spine avenue', a: 0, w: 18 },
        { id: 'sa.axis.w', name: 'West spine avenue', a: PI, w: 18 },
        { id: 'sa.axis.n', name: 'North spine avenue', a: -PI / 2, w: 18 }
      ]
    };
    // The fort's parapet, its bastion turrets on the twelve tips, and the gate in the south valley
    var F = D.FORT_WALL, P0 = P.plinths[0];
    P.fort = {
      id: 'sa.fort', name: 'Star fort parapet', y0: D.P0.y1, y1: D.P0.y1 + F.h, t: F.t, gateHalf: F.gateHalf,
      turrets: P0.pts.filter(function (p, i) { return i % 2 === 0; }).map(function (p, i) {
        return { id: 'sa.fort.turret.' + i, x: p[0], z: p[1], r: 5.5, h: 16 + 4 * KRAND.unit(KRAND.hash(seed, 21, i)) };
      })
    };
    P.gate = { id: 'sa.gate', name: 'Star Gate', x: 0, z: D.P0.r, w: 56, d: 14, wall: 22, rise: 30, archW: 16, archH: 30, y0: 0 };
    P.portal = { id: 'sa.grand.portal', name: 'Grand Star south portal', x: 0, z: 176, w: 34, d: 12, wall: 16, rise: 22, archW: 11, archH: 20, y0: D.P1.y1 };
    P.stairs = [
      { id: 'sa.stair.gate', name: 'Gate stair', a: [0, D.P0.r + 22, 0], b: [0, D.P0.r + 6, D.P0.y1], w: 24 },
      { id: 'sa.stair.terrace', name: 'Terrace stair', a: [0, D.P1.R + 14, D.P0.y1], b: [0, D.P1.R - 6, D.P1.y1], w: 20 }
    ];
    P.pools = D.POOL.segs.map(function (sg, i) {
      return { id: 'sa.pool.' + i, name: 'Reflecting pool ' + (i + 1), x0: -D.POOL.x, x1: D.POOL.x, z0: sg[0], z1: sg[1], level: D.POOL.level, rim: D.POOL.rim };
    });
    P.lamps = [];
    for (var lz = 280; lz <= 530; lz += 25) {
      [-17, 17].forEach(function (lx) { P.lamps.push({ id: 'sa.lamp.' + (lx < 0 ? 'w' : 'e') + '.' + lz, x: lx, z: lz, y0: D.P0.y1, h: 4.2 }); });
    }
    P.beds = SA.planBeds(P, seed);
    P.decks = [];
    stars.forEach(function (st) { st.tiers.forEach(function (t) { t.decks.forEach(function (d) { P.decks.push(d); }); }); });
    return P;
  };

  // Garden beds: diamond parterres on the fort's terrace, kept clear of every star, avenue, pool and the parapet through
  // core/space (KSPACE). Each bed carries its trees as flora references for a biome kit (no flora in the plan's drawing).
  SA.planBeds = function (P, seed) {
    var S = KSPACE.create({ cell: 32 }), beds = [];
    P.stars.forEach(function (st) { S.insert({ kind: 'star', id: st.id, x: st.cx, z: st.cz, r: st.tiers[0].R + 8 }, st.cx, st.cz, st.tiers[0].R + 8); });
    function onAxis(x, z, pad) {
      return P.axes.some(function (ax) {
        var c = Math.cos(ax.a), s = Math.sin(ax.a), along = x * c + z * s, perp = Math.abs(-x * s + z * c);
        return along > 0 && perp < ax.w * 0.5 + pad + (ax.id === 'sa.axis.s' ? 14 : 0);
      });
    }
    var P0 = P.plinths[0], P1 = P.plinths[1];
    var keys = ['birch', 'rowan', 'spirespruce', 'larch', 'gnarloak', 'brookwillow'];   // no mountainmaple: its cards fail the tight leaf-stem audit here
    var idx = 0;
    for (var ring = 0; ring < 6; ring++) {
      var rad = 285 + ring * 46, cnt = Math.round(TAU * rad / 62);
      for (var j = 0; j < cnt; j++) {
        var h = KRAND.hash(seed, 31, ring, j);
        var a = (j + 0.5 * (ring % 2)) / cnt * TAU + 0.04 * (KRAND.unit(h) - 0.5);
        var x = rad * Math.cos(a), z = rad * Math.sin(a), R = 13 + 5 * KRAND.unit(KRAND.hash(seed, 32, ring, j));
        if (onAxis(x, z, R + 4)) continue;
        if (Math.abs(Math.hypot(x, z) - 440) < R + 8) continue;   // the ring promenade
        if (!SA.inPoly(x, z, P0.pts) || SA.starDist(x, z, P0.pts) < R + 16) continue;
        if (SA.inPoly(x, z, P1.pts) || SA.starDist(x, z, P1.pts) < R + 4) continue;
        if (S.some(x, z, R, function (it) { return Math.hypot(it.x - x, it.z - z) < it.r + R; })) continue;
        var rot = a;
        var bed = { id: 'sa.bed.' + ring + '.' + j, x: r3(x), z: r3(z), R: r3(R), rot: r3(rot), y: r3(P0.y1 + 0.4), trees: [] };
        var nt = 2 + (KRAND.hash(seed, 33, ring, j) % 2);
        for (var ti = 0; ti < nt; ti++) {
          var ta = rot + ti * TAU / nt + 0.6, tr = R * 0.32;
          bed.trees.push({
            id: bed.id + '.tree.' + ti, ref: 'nhighlands.' + keys[(ring + j + ti) % keys.length],
            x: r3(x + tr * Math.cos(ta)), y: bed.y, z: r3(z + tr * Math.sin(ta)),
            scale: r3(0.42 + 0.22 * KRAND.unit(KRAND.hash(seed, 34, idx, ti))), seed: (seed + 4000 + idx * 7 + ti) | 0
          });
        }
        S.insert({ kind: 'bed', id: bed.id, x: x, z: z, r: R + 3 }, x, z, R + 3);
        beds.push(bed);
        idx++;
      }
    }
    return beds;
  };

  function smooth(a, b, x) { var t = Math.max(0, Math.min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t); }
  var CONES = [[-1650, -1900, 190, 640], [2100, -1500, 140, 520], [-2300, 900, 110, 480]];
  SA.groundH = function (x, z) {
    var d = Math.hypot(x, z), D = SA.DIM;
    if (d <= D.FLAT_R) return 0;
    var f = smooth(D.FLAT_R, D.FLAT_R + 700, d);
    var h = f * (6 + 14 * KRAND.gfbm(x * 0.0021, z * 0.0021, 4, 7701) + 34 * smooth(1300, 3200, d));
    CONES.forEach(function (c) {
      var cd = Math.hypot(x - c[0], z - c[1]);
      if (cd < c[3]) h += c[2] * Math.pow(1 - cd / c[3], 1.6);
    });
    return Math.max(-1.5, h);
  };
  SA.waterH = function (x, z) {
    var D = SA.DIM.POOL;
    if (Math.abs(x) > D.x) return -1e6;
    for (var i = 0; i < D.segs.length; i++) if (z >= D.segs[i][0] && z <= D.segs[i][1]) return D.level;
    return -1e6;
  };

  SA.recordAt = function (plan, x, z) {
    var best = null;
    plan.stars.forEach(function (st) {
      for (var k = st.tiers.length - 1; k >= 0; k--) {
        if (SA.inPoly(x, z, SA.outline(st, k, false))) { if (!best || best.k < k) best = { star: st, k: k }; break; }
      }
    });
    return best;
  };

  var M2 = { living: 92, work: 38, market: 26, civic: 60, rec: 80 };
  SA.settlementSlots = function (plan) {
    var area = { living: 0, work: 0, market: 0, civic: 0, rec: 0 };
    plan.decks.forEach(function (d) { area[d.use] = (area[d.use] || 0) + d.area * 0.62; });
    var households = Math.floor(area.living / M2.living);
    return {
      households: households,
      capacityPopulation: Math.round(households * 3.1),
      jobs: {
        work: Math.floor(area.work / M2.work),
        market: Math.floor(area.market / M2.market),
        civic: Math.floor(area.civic / M2.civic),
        rec: Math.floor(area.rec / M2.rec)
      },
      areaM2: Object.keys(area).reduce(function (o, k) { o[k] = Math.round(area[k]); return o; }, {})
    };
  };

  SA.portals = function (plan) {
    var out = [{ id: plan.gate.id, kind: 'gate', x: plan.gate.x, z: plan.gate.z + 22, y: 0, dir: [0, 1], connects: 'road' }];
    plan.axes.forEach(function (ax) {
      if (ax.id === 'sa.axis.s') return;
      var d = SA.DIM.P0.r + 2;
      out.push({ id: ax.id + '.postern', kind: 'postern', x: r3(d * Math.cos(ax.a)), z: r3(d * Math.sin(ax.a)), y: SA.DIM.P0.y1, dir: [r3(Math.cos(ax.a)), r3(Math.sin(ax.a))], connects: 'path' });
    });
    out.push({ id: plan.portal.id, kind: 'door', x: 0, z: plan.portal.z + plan.portal.d * 0.5, y: plan.portal.y0, dir: [0, 1], connects: 'interior' });
    return out;
  };
})();
