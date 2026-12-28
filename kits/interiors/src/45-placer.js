/* ======================== The placer: furnishRoom() ========================
   furnishRoom(room, catalog, opts) -> plan. Pure data; nothing is built (IX.buildRoom does that).

   SPEC "Placement", in its fixed order:
   1. FILTER  setting in {indoor, both}, rooms contains room.kind (or one of IX.KIND_ALIAS[kind]), fits under the ceiling;
              culture tried along the chain own -> CULTURE_FAMILY -> any (opts.fallback:
              'any' default | 'family' | 'none'); every step down the chain is reported.
              A kind whose program says own: true (30-programs.js) runs the chain twice: first over the pieces
              whose rooms list the kind itself, then over those that only list an alias; the optional pieces
              likewise, the alias pass taking only the budget the own pass left. Any other kind: one pool.
   2. REQUIRE the room kind's PROGRAMS[kind].require slots first, then its optional pieces.
              Each piece goes where its anchor and ROLES ask: against a wall (back to the wall,
              clear of its back clearance), free-standing, beside a table, hung, or on a top.
   3. KEEP    no footprint in a door's swing, in a window's sill zone (if taller than the sill),
              in another piece's clearance zone, or overlapping another footprint; every
              clearance zone inside the room; and on the occupancy grid (40-grid.js) every door
              reaches every other door and every usable piece's use zone.
   4. SEED    rng = IX.rng(room.seed ^ opts.seed); room.seed defaults to a hash of the room id,
              so a room furnishes the same on every load.
   Greedy, then bounded backtracking: each piece takes the first slot that passes. When a
   required piece then finds no fit, the room is furnished again with that requirement first
   (opts.passes orders, default 3), and then by LIMITED-DISCREPANCY SEARCH over the required
   pieces placed before the one that failed: a discrepancy tells piece i to refuse the first
   slot(s) greedy gave it (and anything within 0.6 m of them), so it lands somewhere else and
   leaves room. Discrepancy vectors are tried in a fixed order (fewest first, earliest piece
   first), at most opts.backtrack runs (default 48; 0 = greedy only). The poses never change WHICH
   piece a requirement took, so when they fail too, a PIECE search follows (at most opts.backtrack
   runs more): each required item placed before the one that failed, latest first, is told to
   refuse the piece it took, and then the one it took instead (each refusal tried with the same
   pose discrepancies), until the room is whole or that item's pool is spent (a bedroll row that fills a small tent's back wall gives way to a single
   bed, so the second bed fits). Only a room still missing a required piece reaches either
   search, so a room that furnished whole furnishes as before. Deterministic: every run
   reseeds from the room. plan.stats = { ms, runs } says what it cost (not exported: timing).
   A room's fixtures (a stair, a stairwell: 20-rooms.js) are in place before anything else.
   Ported from Yuni's furnishGroup (settlements/yuni/src/64-interiors.js): its anchors (back,
   left/right, corner, run, centre, grid) become wall slots on ANY polygon edge and a centre
   search, its rectangle keep-outs become oriented rectangles, and its door keep-out becomes
   the door's swing zone plus the grid walk check.

   The catalog is an ADAPTER (API.md "Writing an adapter"):
     catalog.list()                               -> [{ key, name, culture, type, setting, rooms[], anchor, clearance{}, variants }]
     catalog.dims(key, variant)                   -> { w, d, h }
     catalog.anchorY(key, variant, { floorY, surfaceY, ceilingY }) -> y
     catalog.build(placement, room)               -> host object (only IX.buildRoom calls it)

     catalog.top(key, variant)                    OPTIONAL: a host's surface height (what stands on it stands there),
                                                  null when it has none (it then hosts nothing); else its h
     catalog.lights(key, variant, { seed, wealth })  OPTIONAL: the lights a piece carries, in its own
                                                  frame [{ lx, ly, lz, color, intensity, distance }]

   plan = { room, kind, culture, seed, placements[], lights[], grid, zones{ doors[][], windows[] }, report, stats }
   placement = { id, key, variant, seed, x, z, ry, y, anchor, type, role, catRole, culture, need, host, lights? }
               (role: the slot it took, back/wall/centre/seat/...; catRole: the catalog's role, chest/store/...)
   plan.lights = every placement's lights in world terms, { placement, x, y, z, color, intensity, distance }:
   a host lights the room from this data (or a budget of it) instead of one real light per lamp.
   ====================================================================== */
(function (IX) {
  'use strict';
  const G = IX.geom, R3 = IX.round;
  const EPS = 0.005;                 /* overlap tolerance, metres */
  const WALL_GAP = 0.03;             /* a wall piece's back stands this far off the wall */
  const MIN_USE = 0.45;              /* a usable piece keeps at least this much free in front */

  /* ---------- the piece model: one candidate = descriptor + variant + pose.
     Clearance sides in the piece's frame (kits/furniture/SPEC.md): front +z, back -z,
     left -x, right +x, left and right as seen standing in front of the piece, facing it. */
  function clearanceZones(P, x, z, ry, forUse) {
    const c = P.clear, hw = P.w / 2, hd = P.d / 2, out = [];
    const f = forUse && P.usable ? Math.max(c.front || 0, MIN_USE) : (c.front || 0);
    if (f > 0) out.push({ side: 'front', r: G.localRect(x, z, ry, -hw, hw, hd, hd + f) });
    if (c.back > 0) out.push({ side: 'back', r: G.localRect(x, z, ry, -hw, hw, -hd - c.back, -hd) });
    if (c.left > 0) out.push({ side: 'left', r: G.localRect(x, z, ry, -hw - c.left, -hw, -hd, hd) });
    if (c.right > 0) out.push({ side: 'right', r: G.localRect(x, z, ry, hw, hw + c.right, -hd, hd) });
    return out;
  }
  IX.clearanceZones = function (P, x, z, ry) { return clearanceZones(P, x, z, ry, true); };
  /* where someone stands to use a piece (the grid must reach one of these cells) */
  function useZones(Q) {
    const hw = Q.P.w / 2, hd = Q.P.d / 2, D = 0.5;
    if (Q.host && Q.pairedHost) {           /* a seat drawn up to a table: get in from its back or ends */
      return [G.localRect(Q.x, Q.z, Q.ry, -hw, hw, -hd - D, -hd), G.localRect(Q.x, Q.z, Q.ry, -hw - D, -hw, -hd, hd),
        G.localRect(Q.x, Q.z, Q.ry, hw, hw + D, -hd, hd)];
    }
    return Q.zones.map(function (zn) { return zn.r; });
  }
  IX.useZones = useZones;

  function describe(catalog, d, v, room) {
    const dm = catalog.dims(d.key, v);
    const type = d.type || 'other';
    /* a host's surface: none when the catalog says so (surface: false: a jar, a vat) or when what is drawn has no flat top; else the
       height of what is drawn (catalog.top), else its declared h */
    const top = d.surface === false ? null : IX.SURFACE_HOSTS.indexOf(type) >= 0 && catalog.top ? catalog.top(d.key, v) : dm.h;
    return { key: d.key, desc: d, variant: v, w: dm.w, d: dm.d, h: dm.h, top: top, type: type, anchor: d.anchor || 'floor',
      culture: d.culture, clear: d.clearance || {},
      usable: IX.NO_ACCESS_TYPES.indexOf(type) < 0 && (d.anchor || 'floor') !== 'ceiling' && d.anchor !== 'surface' };
  }

  function now() { return typeof performance !== 'undefined' && performance.now ? performance.now() : Date.now(); }
  function nofitOf(plan) { return plan.report.missing.filter(function (m) { return m.reason === 'no-fit'; }); }

  /* discrepancy vectors over items [0, m): fewest discrepancies first, then earliest items,
     each entry 1..K skips. Deterministic order; the caller stops at its run budget. */
  function discrepancies(m, K, maxD, limit) {
    const out = [];
    function rec(start, left, vec) {
      if (out.length >= limit) return;
      if (left === 0) { out.push(Object.assign({}, vec)); return; }
      for (let i = start; i < m && out.length < limit; i++) for (let k = 1; k <= Math.min(K, left) && out.length < limit; k++) {
        vec[i] = k; rec(i + 1, left - k, vec); delete vec[i];
      }
    }
    for (let d = 1; d <= maxD && out.length < limit; d++) rec(0, d, {});
    return out;
  }

  /* Greedy placement can box itself in (a bar's clearance eats the depth a table needed). When a
     required piece finds no fit, furnish again from scratch with that requirement moved first
     (up to opts.passes orders), then backtrack by limited discrepancy (header). Keep the first
     plan with nothing missing, else the one missing least. */
  IX.furnishRoom = function (roomIn, catalog, opts) {
    opts = opts || {};
    const t0 = now();
    const room = roomIn.walls ? roomIn : (IX.roomById[roomIn.id] || IX.normRoom(roomIn));
    let order = ((IX.PROGRAMS[room.kind] || IX.DEFAULT_PROGRAM).require).slice(), best = null, runs = 0;
    const passes = opts.passes == null ? 3 : Math.max(1, opts.passes);
    for (let pass = 0; pass < passes; pass++) {
      const plan = furnishOnce(room, catalog, opts, order, null); runs++;
      const nofit = nofitOf(plan);
      plan.report.passes = pass + 1;
      if (!best || nofit.length < best.nofit) best = { plan: plan, nofit: nofit.length, order: order };
      if (!nofit.length) break;
      const need = nofit[0].need;
      order = order.filter(function (r) { return r.need === need; }).concat(order.filter(function (r) { return r.need !== need; }));
    }
    const budget = opts.backtrack == null ? 48 : Math.max(0, opts.backtrack | 0);
    if (best.nofit && budget) {
      const first = nofitOf(best.plan)[0];
      const vecs = discrepancies(first.item, 2, 3, budget);
      for (const vec of vecs) {
        const plan = furnishOnce(room, catalog, opts, best.order, vec); runs++;
        const nf = nofitOf(plan).length;
        if (nf < best.nofit) {
          plan.report.passes = best.plan.report.passes;
          plan.report.backtrack = { skips: vec };
          best = { plan: plan, nofit: nf, order: best.order };
          if (!nf) break;
        }
      }
      /* the piece search (header): refuse what the items before the failing one took, latest item first */
      if (best.nofit) {
        const trace = [];
        const plan0 = furnishOnce(room, catalog, opts, best.order, null, null, trace); runs++;
        const fail0 = nofitOf(plan0)[0];
        let n = 0;
        for (let j = fail0 ? fail0.item - 1 : -1; j >= 0 && best.nofit && n < budget; j--) {
          const refuse = {};
          let k = trace[j];
          while (k && best.nofit && n < budget) {
            (refuse[j] = refuse[j] || []).push(k);
            let next = null;
            /* the piece refused, then the same pose discrepancies again (the piece it takes instead may need moving too) */
            for (const vec of [null].concat(vecs)) {
              if (n >= budget || !best.nofit) break;
              const tr = [];
              const plan = furnishOnce(room, catalog, opts, best.order, vec, refuse, tr); runs++; n++;
              if (!vec) next = tr[j];
              const nf = nofitOf(plan).length;
              if (nf < best.nofit) {
                plan.report.passes = best.plan.report.passes;
                plan.report.backtrack = { skips: vec, refuse: { item: j, keys: refuse[j].slice() } };
                best = { plan: plan, nofit: nf, order: best.order };
              }
            }
            k = next;
          }
        }
      }
      if (!best.plan.report.backtrack) best.plan.report.backtrack = { skips: null, tried: vecs.length };
    }
    best.plan.stats = { ms: Math.round((now() - t0) * 100) / 100, runs: runs };
    return best.plan;
  };

  /* refuse: { item: [keys] } pieces a required item may not take (the piece search); trace: when given, trace[item] = the key
     each required item took */
  function furnishOnce(room, catalog, opts, reqs, skips, refuse, trace) {
    const seed = ((room.seed ^ (opts.seed || 0)) >>> 0);
    const rng = IX.rng(seed);
    const fallback = opts.fallback || 'any';
    const grid = IX.makeGrid(room, { cell: opts.cell, agent: opts.agent, nbr: opts.nbr, cutCorners: opts.cutCorners });
    const doorZones = room.doors.map(function (d) { return IX.doorZones(room, d); });
    const doorPolys = [].concat.apply([], doorZones);
    const winZones = room.windows.map(function (w) { return { sill: w.sill, r: IX.windowZone(room, w) }; });
    const placed = [];
    const report = { culture: room.culture, own: 0, thin: false, fallbacks: [], missing: [], required: [], optional: 0, tries: 0 };
    const prog = IX.PROGRAMS[room.kind] || IX.DEFAULT_PROGRAM;
    /* the room's fixtures (a stair, a stairwell) stand before any furniture does. A reachable one (reach: the default) keeps at
       least MIN_USE free in front, as a usable piece does: a shorter or missing front clearance left its use zone inside its own
       stamped footprint (the grid grows it by the agent), so no cell could reach it and every floor piece failed the walk check */
    (room.fixtures || []).forEach(function (f) {
      const P = { key: f.id, w: f.w, d: f.d, h: Math.min(f.h, room.h), type: 'fixture', anchor: 'floor', clear: f.clearance || {}, usable: !!f.reach, fixture: true };
      const fp = G.rect(f.x, f.z, f.ry, f.w, f.d);
      const Q = { id: f.id, P: P, x: f.x, z: f.z, ry: f.ry, fp: fp, zones: clearanceZones(P, f.x, f.z, f.ry, true), layer: 'floor', host: null, fixture: true };
      Q.top = room.y + P.h;
      placed.push(Q);
      grid.stamp(fp, +1);
    });
    let nFurn = 0;
    const doorStarts = room.doors.map(function (d) { return grid.doorCells(d); });
    /* the ways in: every door, and every fixture's front (a stair's foot, the landing at a well's top). A fixture whose front has
       no walkable cell even in the empty room (it faces a wall, or another fixture: a cushion drawn up to a desk), or none the
       first door reaches, is left out and listed in report.blockedFixtures (not report.missing: no need went unmet): kept, it
       would fail the walk check for every floor piece */
    const fixEntries = [], door0 = doorStarts.length && doorStarts[0].length ? doorStarts[0] : null;
    report.blockedFixtures = [];
    placed.forEach(function (Q) {
      if (!Q.fixture || !Q.P.usable) return;
      const cs = useCells(Q);
      if (!cs.some(grid.walkable)) report.blockedFixtures.push({ id: Q.id, reason: 'no walkable cell in front' });
      else if (door0 && !grid.reaches(door0, [cs])) report.blockedFixtures.push({ id: Q.id, reason: 'cut off from door 0' });
      else fixEntries.push(cs);
    });
    const entries = doorStarts.concat(fixEntries);
    if (!room.doors.length) report.noDoors = true;
    doorStarts.forEach(function (s, i) { if (!s.length) report.missing.push({ need: 'door ' + i, reason: 'door has no walkable cell inside it' }); });

    /* ---- 1. FILTER */
    const all = catalog.list();
    const kinds = IX.roomKinds ? IX.roomKinds(room.kind) : [room.kind];   /* the kind and its aliases (30-programs.js) */
    const base = all.filter(function (d) {
      if (d.setting !== 'indoor' && d.setting !== 'both') return false;
      if (IX.pieceAllowed && !IX.pieceAllowed(d, room)) return false;
      const rs = d.rooms || [];
      for (const k of kinds) if (rs.indexOf(k) >= 0) return true;
      return false;
    });
    const chain = [room.culture].concat(IX.CULTURE_FAMILY[room.culture] || []);
    report.own = base.filter(function (d) { return d.culture === room.culture || d.culture === (IX.OUTLAW_BAND && IX.OUTLAW_BAND[room.culture] ? 'outlaw' : null); }).length;
    report.thin = report.own < 3;
    report.candidates = base.length;
    /* wealth band: a piece that declares one (catalog `wealth: [lo, hi]`, its tier) is tried first
       when the room's wealth falls in it (with a 0.1 margin); the chain's out-of-band pieces come
       after the whole in-band chain, so a poor room gets its culture's poor or generic pieces before
       its court ones, and a court room never lacks a bed for want of a court bed. */
    const BAND = IX.WEALTH_MARGIN == null ? 0.1 : IX.WEALTH_MARGIN;
    function inBand(d) { return !d.wealth || (room.wealth >= d.wealth[0] - BAND && room.wealth <= d.wealth[1] + BAND); }
    function levelsOf(scope, pool) {
      const L = chain.map(function (c) { return { culture: c, list: pool.filter(function (d) { return d.culture === c && inBand(d); }) }; });
      const off = chain.map(function (c) { return { culture: c, offTier: true, list: pool.filter(function (d) { return d.culture === c && !inBand(d); }) }; });
      if (scope === 'none') return [L[0], off[0]];
      if (scope === 'family') return L.concat(off);
      return L.concat(off, [{ culture: '*', list: pool.filter(function (d) { return chain.indexOf(d.culture) < 0; }) }]);
    }
    /* own: true (the program's opt-in): the kind's own pieces, the whole chain, before the alias-only pieces */
    const ownFirst = !!prog.own && kinds.length > 1;
    const ownPool = ownFirst ? base.filter(function (d) { return (d.rooms || []).indexOf(room.kind) >= 0; }) : null;
    const aliasPool = ownFirst ? base.filter(function (d) { return (d.rooms || []).indexOf(room.kind) < 0; }) : null;
    function levels(scope, part) {
      if (!ownFirst) return levelsOf(scope, base);
      if (part === 'own') return levelsOf(scope, ownPool);
      if (part === 'alias') return levelsOf(scope, aliasPool);
      return levelsOf(scope, ownPool).concat(levelsOf(scope, aliasPool));
    }
    function pickVariant(d) {
      const n = d.variants || 1;
      if (n === 1) return 0;
      let v = Math.floor(room.wealth * n + (rng() - 0.5) * 0.8);
      return Math.max(0, Math.min(n - 1, v));
    }

    /* ---- 3. KEEP: the geometric test, then the walk test */
    function layerOf(P) { return P.anchor === 'ceiling' ? 'ceiling' : P.anchor === 'surface' ? 'surface' : 'floor'; }
    function exempt(P, Q, pairedHost) {      /* a seat and the table it is drawn up to ignore each other's clearance */
      return pairedHost && pairedHost === Q;
    }
    /* the lowest the room's vaulted ceiling comes over a footprint: its corners, mid-sides and centre */
    function vaultLow(fp) {
      const C = G.corners(fp);
      let lo = 1e9, cx = 0, cz = 0;
      for (let i = 0; i < C.length; i++) {
        const a = C[i], b = C[(i + 1) % C.length];
        lo = Math.min(lo, IX.ceilAt(room, a[0], a[1]), IX.ceilAt(room, (a[0] + b[0]) / 2, (a[1] + b[1]) / 2));
        cx += a[0] / C.length; cz += a[1] / C.length;
      }
      return Math.min(lo, IX.ceilAt(room, cx, cz));
    }
    function geomOK(P, x, z, ry, hostQ, pairedHost) {
      const fp = G.rect(x, z, ry, P.w, P.d), layer = layerOf(P);
      if (layer === 'surface') {
        if (!hostQ) return null;
        const top = G.grow(hostQ.fp, -0.03);
        for (const c of G.corners(fp)) if (!G.containsPt(top, c[0], c[1])) return null;
        for (const Q of placed) if (Q.layer === 'surface' && Q.host === hostQ.id && G.overlap(fp, Q.fp, EPS)) return null;
        if (hostQ.top + P.h > room.y + room.h - 0.02) return null;
        if (room.vault && hostQ.top + P.h > vaultLow(fp) - 0.02) return null;
        return { fp: fp, zones: [] };
      }
      if (!G.rectInPoly(room.poly, fp, 0.02)) return null;
      if (P.h > room.h - 0.02) return null;
      /* under a vault (20-rooms IX.ceilAt): a standing piece's top clears the ceiling over its whole footprint */
      if (room.vault && layer !== 'ceiling' && room.y + P.h > vaultLow(fp) - 0.02) return null;
      if (layer === 'ceiling') {
        for (const Q of placed) {
          if (Q.layer === 'ceiling' && G.overlap(fp, Q.fp, EPS)) return null;
          if (Q.layer === 'floor' && Q.P.h > room.h - P.h - 0.05 && G.overlap(fp, Q.fp, EPS)) return null;
        }
        return { fp: fp, zones: [] };
      }
      const fpPoly = G.corners(fp);
      for (const dz of doorPolys) if (G.convexOverlap(fpPoly, dz, EPS)) return null;
      for (const wz of winZones) if (P.h > wz.sill - 0.02 && G.overlap(fp, wz.r, EPS)) return null;
      const zones = clearanceZones(P, x, z, ry, true);
      for (const zn of zones) if (!G.rectInPoly(room.poly, zn.r, 0)) return null;
      for (const Q of placed) {
        if (Q.layer === 'ceiling') { if (P.h > room.h - Q.P.h - 0.05 && G.overlap(fp, Q.fp, EPS)) return null; continue; }
        if (Q.layer !== 'floor') continue;
        if (G.overlap(fp, Q.fp, EPS)) return null;
        if (exempt(P, Q, pairedHost)) continue;
        for (const zn of Q.zones) if (G.overlap(fp, zn.r, EPS)) return null;
        for (const zn of zones) if (G.overlap(zn.r, Q.fp, EPS)) return null;
      }
      return { fp: fp, zones: zones };
    }
    function useCells(Q) {
      if (Q._use) return Q._use;
      const out = [];
      for (const zr of useZones(Q)) for (const k of grid.cellsIn(zr)) out.push(k);
      return (Q._use = out);
    }
    function reachAll(extra) {
      if (!entries.length) return true;
      const groups = entries.slice(1);
      const list = placed.concat(extra ? [extra] : []);
      for (const Q of list) if (Q.layer === 'floor' && Q.P.usable && !Q.fixture) groups.push(useCells(Q));
      return grid.reaches(entries[0], groups);
    }
    function tryPose(P, x, z, ry, extra) {
      report.tries++;
      x = R3(x); z = R3(z); ry = R3(normAng(ry), 4);
      const hostQ = extra && extra.host || null, paired = extra && extra.paired ? hostQ : null;
      const g = geomOK(P, x, z, ry, hostQ, paired);
      if (!g) return null;
      const Q = { id: room.id + '.f' + nFurn, P: P, x: x, z: z, ry: ry, fp: g.fp, zones: g.zones, layer: layerOf(P),
        host: hostQ ? hostQ.id : null, pairedHost: !!paired, role: extra && extra.role };
      if (Q.layer === 'floor') {
        grid.stamp(Q.fp, +1);
        if (!reachAll(Q)) { grid.stamp(Q.fp, -1); return null; }
      }
      Q.top = Q.layer === 'surface' ? hostQ.top + P.h : P.top == null ? null : room.y + P.top;   /* a floor piece's: its surface (null: none) */
      placed.push(Q); nFurn++;
      return Q;
    }
    function unplace(Q) {                     /* undo the last tryPose (backtracking) */
      if (placed[placed.length - 1] !== Q) throw new Error('unplace: not the last piece');
      placed.pop(); nFurn--;
      if (Q.layer === 'floor') grid.stamp(Q.fp, -1);
    }
    function normAng(a) { const T = Math.PI * 2; a = a % T; if (a > Math.PI) a -= T; if (a <= -Math.PI) a += T; return a; }

    /* ---- slot generators (Yuni's anchors on arbitrary polygons) */
    function minDoorDist(x, z) {
      let m = 1e9;
      for (const d of room.doors) m = Math.min(m, Math.hypot(x - d.at[0], z - d.at[1]));
      return room.doors.length ? m : 5;
    }
    function wallSlots(P, role) {
      const back = (P.clear.back || 0) + WALL_GAP, out = [];
      for (const W of room.walls) {
        if (W.open) continue;   /* an open side: no wall to stand against (20-rooms.js) */
        const lo = P.w / 2 + 0.03, hi = W.len - P.w / 2 - 0.03;
        if (hi < lo) continue;
        const us = [];
        for (const f of [0.5, 0.3, 0.7, 0.15, 0.85, 0, 1]) us.push(lo + (hi - lo) * f);
        for (let u = lo; u <= hi + 1e-6; u += 0.25) us.push(u);
        for (const u of us) {
          const off = back + P.d / 2;
          const x = W.a[0] + W.t[0] * u + W.n[0] * off, z = W.a[1] + W.t[1] * u + W.n[1] * off;
          const endness = Math.min(u - lo, hi - u);
          let s;
          if (role === 'back') s = minDoorDist(x, z) * 1.2 - Math.abs(u - W.len / 2) * 0.6;
          else if (role === 'corner') s = -endness * 2 + minDoorDist(x, z) * 0.4;
          else s = minDoorDist(x, z) * 0.5 - endness * 0.4;
          out.push({ x: x, z: z, ry: W.ry, s: s + rng() * 0.6 });
        }
      }
      return out.sort(function (a, b) { return b.s - a.s; });
    }
    let mainRy = 0;
    (function () { let L = -1; for (const W of room.walls) if (W.len > L + 1e-6) { L = W.len; mainRy = W.ry; } })();
    function centreSlots(P, role) {
      const out = [], bb = room.bbox, c = room.centroid, step = 0.3;
      const target = role === 'corner' ? null : c, minEdge = Math.min(P.w, P.d) / 2;
      for (let x = bb[0] + 0.15; x < bb[2]; x += step) for (let z = bb[1] + 0.15; z < bb[3]; z += step) {
        if (!G.inside(room.poly, x, z) || G.edgeDist(room.poly, x, z) < minEdge) continue;
        let s;
        if (target) s = -Math.hypot(x - target[0], z - target[1]);
        else {                             /* Yuni's 'corner': as near a room corner as it fits, away from the doors */
          let dc = 1e9;
          for (const v of room.poly) dc = Math.min(dc, Math.hypot(x - v[0], z - v[1]));
          s = -dc * 2 + minDoorDist(x, z) * 0.3;
        }
        s += rng() * 0.25;
        out.push({ x: x, z: z, ry: mainRy, s: s + 0.05 });
        out.push({ x: x, z: z, ry: mainRy + Math.PI / 2, s: s });
      }
      out.sort(function (a, b) { return b.s - a.s; });
      return out.slice(0, 400);
    }
    function seatSlots(P) {
      const out = [];
      for (const H of placed) {
        if (H.layer !== 'floor' || H.fixture || ['table', 'desk'].indexOf(H.P.type) < 0) continue;
        const hw = H.P.w / 2, hd = H.P.d / 2, gap = 0.06;
        const sides = [
          { lx: 0, lz: hd + gap + P.d / 2, rot: Math.PI, span: hw },      /* in front of the table, facing it */
          { lx: 0, lz: -hd - gap - P.d / 2, rot: 0, span: hw },           /* behind it */
          { lx: hw + gap + P.d / 2, lz: 0, rot: -Math.PI / 2, span: hd },  /* its right (+x) end */
          { lx: -hw - gap - P.d / 2, lz: 0, rot: Math.PI / 2, span: hd }   /* its left (-x) end */
        ];
        for (const S of sides) {
          if (S.span * 2 < P.w * 0.7) continue;
          const offs = [0];
          if (S.span - P.w / 2 > 0.2) offs.push(S.span - P.w / 2, -(S.span - P.w / 2));
          for (const o of offs) {
            const lx = S.lx + (S.lz !== 0 ? o : 0), lz = S.lz + (S.lx !== 0 ? o : 0);
            const c = Math.cos(H.ry), s = Math.sin(H.ry);
            out.push({ x: H.x + lx * c + lz * s, z: H.z - lx * s + lz * c, ry: H.ry + S.rot, host: H, paired: true,
              s: (S.lz !== 0 ? 1 : 0.5) - Math.abs(o) * 0.2 + rng() * 0.5 });
          }
        }
      }
      return out.sort(function (a, b) { return b.s - a.s; });
    }
    function surfaceSlots(P) {
      const out = [];
      for (const H of placed) {
        if (H.layer !== 'floor' || H.fixture || IX.SURFACE_HOSTS.indexOf(H.P.type) < 0 || H.top == null) continue;   /* no top to stand a thing on */
        if (H.P.desc && H.P.desc.surface === false) continue;   /* no flat top (a jar, a vat, a basket): nothing is set on it */
        for (const o of [0, -0.3, 0.3]) {
          const c = Math.cos(H.ry), s = Math.sin(H.ry), lx = o * H.P.w;
          out.push({ x: H.x + lx * c, z: H.z - lx * s, ry: H.ry, host: H, s: rng() });
        }
      }
      return out.sort(function (a, b) { return b.s - a.s; });
    }
    function roleOf(P) {
      if (P.anchor === 'ceiling') return 'ceiling';
      if (P.anchor === 'surface') return 'surface';
      const r = IX.ROLES[P.type] || 'centre';
      if (P.anchor === 'wall') return r === 'back' ? 'back' : 'wall';
      return r;
    }
    /* ban = { left: fits still to refuse, poses: [[x, z, ry], ...] refused } (backtracking) */
    function banned(ban, S) {
      if (!ban) return false;
      for (const b of ban.poses) if (Math.hypot(S.x - b[0], S.z - b[1]) < 0.6) return true;
      return false;
    }
    function place(P, ban) {
      const role = roleOf(P);
      const order = {
        back: ['back', 'wall'], wall: ['wall', 'centre'], corner: ['corner', 'centre'], centre: ['centre', 'wall'],
        seat: ['seat', 'wall', 'centre'], ceiling: ['ceiling'], surface: ['surface']
      }[role];
      for (const r of order) {
        if (P.anchor === 'wall' && (r === 'centre' || r === 'seat')) continue;
        let slots;
        if (r === 'back' || r === 'wall') slots = wallSlots(P, r);
        else if (r === 'corner') slots = P.anchor === 'wall' ? wallSlots(P, 'corner') : centreSlots(P, 'corner');
        else if (r === 'seat') slots = seatSlots(P);
        else if (r === 'surface') slots = surfaceSlots(P);
        else slots = centreSlots(P, r);
        for (const S of slots) {
          if (banned(ban, S)) continue;
          const Q = tryPose(P, S.x, S.z, S.ry, { host: S.host, paired: S.paired, role: r });
          if (!Q) continue;
          if (ban && ban.left > 0) { unplace(Q); ban.left--; ban.poses.push([Q.x, Q.z, Q.ry]); continue; }
          return Q;
        }
      }
      return null;
    }

    /* ---- 2. REQUIRE, then optional */
    const used = {};
    function offRole(d) { return d.anchor === 'wall' && (IX.ROLES[d.type] || 'centre') === 'centre' ? 1 : 0; }
    function attempt(list, need, preferKey, ban, refused) {
      const order = rng.shuffle(refused ? list.filter(function (d) { return refused.indexOf(d.key) < 0; }) : list.slice());
      if (preferKey) order.sort(function (a, b) { return (b.key === preferKey) - (a.key === preferKey); });
      else order.sort(function (a, b) { return (used[a.key] || 0) - (used[b.key] || 0); });   /* variety first */
      /* a type that stands free (a table) prefers pieces that can: a wall-anchored console comes last */
      order.sort(function (a, b) { return offRole(a) - offRole(b); });
      for (const d of order) {
        /* the wealth-picked variant first, then the others, smallest footprint first */
        const v0 = pickVariant(d), vs = [v0];
        const others = [];
        for (let v = 0; v < (d.variants || 1); v++) if (v !== v0) others.push(v);
        others.sort(function (a, b) { const A = catalog.dims(d.key, a), B = catalog.dims(d.key, b); return A.w * A.d - B.w * B.d || a - b; });
        for (const v of vs.concat(others)) {
          const Q = place(describe(catalog, d, v, room), ban);
          if (Q) { Q.need = need; used[d.key] = (used[d.key] || 0) + 1; return Q; }
        }
      }
      return null;
    }
    let nItem = 0;
    for (const rq of reqs) {
      const L = levels(fallback).map(function (lv) {
        /* rq.anchors: only pieces with one of these anchors (a food store that is not a surface piece: the residence rule's) */
        return { culture: lv.culture, list: lv.list.filter(function (d) { return rq.types.indexOf(d.type) >= 0 && (!rq.roles || rq.roles.indexOf(d.role) >= 0) && (!rq.anchors || rq.anchors.indexOf(d.anchor || 'floor') >= 0); }) };
      }).filter(function (lv) { return lv.list.length; });
      const rec = { need: rq.need, types: rq.types, n: rq.n || 1, placed: 0 };
      report.required.push(rec);
      if (!L.length) { report.missing.push({ need: rq.need, types: rq.types, reason: 'none-in-catalog', scope: fallback }); nItem += rec.n; continue; }
      let lastKey = null;
      for (let i = 0; i < rec.n; i++) {
        let Q = null;
        const item = nItem++;
        const ban = skips && skips[item] ? { left: skips[item], poses: [] } : null, refused = refuse && refuse[item] || null;
        for (const lv of L) {
          Q = attempt(lv.list, rq.need, lastKey, ban, refused);
          if (Q) {
            if (lv.culture !== room.culture) report.fallbacks.push({ need: rq.need, wanted: room.culture, used: Q.P.culture, key: Q.P.key });
            break;
          }
        }
        if (!Q) { report.missing.push({ need: rq.need, types: rq.types, reason: 'no-fit', index: i, item: item }); nItem += rec.n - i - 1; break; }
        lastKey = Q.P.key; rec.placed++;
        if (trace) trace[item] = Q.P.key;
      }
    }
    if (opts.optional !== false) {
      const budget = Math.max(0, Math.floor(room.area / prog.extra * (0.5 + room.wealth)));
      const counts = prog.optional.map(function () { return 0; });
      let added = 0;
      /* one pass over the pool; own: true makes it two, the kind's own pieces then the alias pieces in what is left
         (in the own pass a piece is taken at most IX.OWN_REPEAT times, 2: not three pyx cabinets in one weighing hall) */
      const OWN_REPEAT = IX.OWN_REPEAT == null ? 2 : IX.OWN_REPEAT;
      for (const part of ownFirst ? ['own', 'alias'] : [null]) {
        const own = levels('family', part);
        const dead = prog.optional.map(function () { return false; });
        let guard = 0;
        while (added < budget && guard++ < 60) {
          let any = false;
          for (let gi = 0; gi < prog.optional.length && added < budget; gi++) {
            const O = prog.optional[gi];
            if (dead[gi] || counts[gi] >= O.max) continue;
            any = true;
            let Q = null;
            for (const lv of own) {
              const list = lv.list.filter(function (d) {
                return (!O.types || O.types.indexOf(d.type) >= 0) && (!O.anchor || (d.anchor || 'floor') === O.anchor) &&
                  (part !== 'own' || (used[d.key] || 0) < OWN_REPEAT);   /* the own pass: a piece at most twice, then the aliases' */
              });
              if (list.length && (Q = attempt(list, null))) break;
            }
            if (Q) {
              counts[gi]++; added++;
              /* a desk is used from a chair: one is tried at once (a seat stands at a placed desk, IX.ROLES) */
              if (Q.P.type === 'desk') for (const lv of own) { const chairs = lv.list.filter(function (d) { return d.type === 'chair'; }); if (chairs.length && attempt(chairs, null)) break; }
            } else dead[gi] = true;
          }
          if (!any) break;
        }
      }
      report.optional = added;
    }

    /* ---- the plan, as data */
    const furn = placed.filter(function (Q) { return !Q.fixture; });
    const lights = [];
    const placements = furn.map(function (Q, i) {
      const P = Q.P;
      const hostQ = Q.host ? placed.filter(function (H) { return H.id === Q.host; })[0] : null;
      /* under a vault a hung piece hangs from the lowest the ceiling comes over it */
      const cY = room.vault && Q.layer === 'ceiling' ? vaultLow(Q.fp) : room.y + room.h;
      const y = catalog.anchorY(P.key, P.variant, { floorY: room.y, surfaceY: hostQ ? hostQ.top : null, ceilingY: cY });
      const p = { id: Q.id, key: P.key, variant: P.variant, seed: 1 + ((seed + i * 7919) % 99991), x: Q.x, z: Q.z, ry: Q.ry, y: R3(y),
        anchor: P.anchor, type: P.type, role: Q.role, catRole: P.desc.role || null, culture: P.culture, need: Q.need || null, host: Q.host,
        w: R3(P.w), d: R3(P.d), h: R3(P.h), clearance: P.clear };
      /* a stretching piece (catalog stretch: a cord of pennants) runs the free length of its wall: the run between the wall's ends
         and its doors that holds it, up to 8 m, about where it was placed (it hangs over the floor pieces, so it is placed as declared
         and only drawn longer: its footprint, w, stays the declared one, so the checks see what the placer placed) */
      if (P.desc.stretch && P.anchor === 'wall') {
        let W = null, bd = 1e9;for (const V of room.walls) { if (V.open || Math.abs(normAng(V.ry - Q.ry)) > 0.05) continue;const dd = G.segDist(Q.x, Q.z, V.a, V.b);if (dd < bd) { bd = dd;W = V; } }
        if (W) {
          const u = (Q.x - W.a[0]) * W.t[0] + (Q.z - W.a[1]) * W.t[1];let lo = 0.15, hi = W.len - 0.15;
          for (const D of room.doors) { if (D.wall !== W.i) continue;const a = D.u - D.w / 2 - 0.2, b = D.u + D.w / 2 + 0.2;if (b <= u) lo = Math.max(lo, b);else if (a >= u) hi = Math.min(hi, a); }
          const sp = Math.min(8, 2 * Math.min(u - lo, hi - u));if (sp > P.w) p.span = R3(sp);
        }
      }
      const L = catalog.lights ? catalog.lights(P.key, P.variant, { seed: p.seed, wealth: room.wealth }) : null;
      if (L && L.length) {
        const c = Math.cos(p.ry), s = Math.sin(p.ry);
        p.lights = L.map(function (l) {
          const o = { placement: p.id, x: R3(p.x + l.lx * c + l.lz * s), y: R3(p.y + l.ly), z: R3(p.z - l.lx * s + l.lz * c),
            color: l.color == null ? 0xffb066 : l.color, intensity: l.intensity == null ? 1 : l.intensity, distance: l.distance == null ? 10 : l.distance };
          lights.push(o);
          return o;
        });
      }
      return p;
    });
    report.placed = placements.length;
    report.lights = lights.length;
    const B = entries.length ? grid.bfs(entries[0]) : null;
    return { room: room.id, kind: room.kind, culture: room.culture, seed: seed, placements: placements, lights: lights, grid: grid, reach: B,
      opts: { seed: opts.seed || 0, fallback: fallback, cell: grid.cell, agent: grid.agent, nbr: grid.nbr, cutCorners: grid.cutCorners,
        optional: opts.optional !== false, passes: opts.passes, backtrack: opts.backtrack },
      zones: { doors: doorZones, windows: winZones.map(function (w) { return w.r; }) }, report: report, _placed: placed };
  }
})(KratorInteriors);
