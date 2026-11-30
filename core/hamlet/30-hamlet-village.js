/* ==================== core/hamlet 30: a village from a spec (plain data, [G data]) ==================== */
/* core/hamlet/PLAN.md section 1. KHAMLET.village(spec) -> {id, census, records, lanes, green, site, error?}. No three.js,
   no DOM: a node test and Godot run it. Placement draws from core/rand (one stream per village and per lane, from a hash
   of the world, the village id and a salt: never from how many draws came before), overlap is found through core/space,
   and the lanes' houses are laid by core/city's frontage cursor (KCITY.prim, read in place: 33-city-strategies.js). The
   host registers the records in core/tags before it draws them; a builder draws a record, it does not decide.

   spec: {id, world (a seed), culture (a KHAMLET.CULTURES name or row), focus (KHAMLET.FOCI), site {x, z} (the village
          point), link {x, z} (the road or landing it joins: the main lane points at it), resource {x, z, workers?}
          (what the works take: a node's point or a field's nearest point; workers its capacity, resFieldWorkers),
          popMax (default and ceiling 500), dims(key) -> {w, d, h} (the kit's boxes; the row's pending boxes answer
          for keys the kit lacks), ground {ok(x, z) -> bool} (dry, not a cliff, not too steep; default everywhere),
          siteReach (m to look for dry flat ground round site when site itself is not: default 600),
          ore (a mine's node kind, kits/resources' RES_ORE.kinds: default any kind a mine works), kres (a loaded node field,
          RES_GEO.load(data): default globalThis.KRES), kresOpts (its nodesIn options: ground, owner, deltas),
          worksOut (keys of works the village counts and staffs but does not lay out: a farming village's farmsteads
          stand on their holdings in the farmland, 14-hamlet-farmland.js; returned as `outWorks` for the host to place),
          vacant (the owner, 2026-11-04 and 2026-11-09: the hamlets grow, up to double their first size by empty lots: a
          share of the households laid as empty house plots after the houses, along the lanes, each marked `vacant`
          with the house its plot allows; as many as fit, `vacant` in the result counting them),
          landing {x, z, ux, uz} (the owner, 2026-11-09: "a little port and cargo stop ... for any hamlets near the coast":
          the shore point the host found and the seaward direction; the culture row's `landing` piece, the Islanders' quay
          with its cargo shed, stands on it facing the sea, a lane runs to it, and `landing` in the result names it)}
   A mine with no resource takes the nearest node in its reach of the site (KHAMLET.resourceFor: KRES.near, a tie the
   higher grade, then the id); out.resource says which. Without a field, or with no node in reach, it is placed as before.

   The parts are kept apart for the other small settlements to come (a nomad camp swaps layout and siting):
     KHAMLET.census(spec, row)      what it needs and how many people staff it
     KHAMLET.program(census, row)   the buildings, in a fixed order (their ids follow it)
     KHAMLET.siteFor(spec, row)     where it stands
     KHAMLET.layout(...)            the green, the lanes, the houses and the works */

KHAMLET.POP_MAX = 500;
KHAMLET.TUNE = {
  green: [46, 34],          /* the green (along the main lane, across it), m */
  laneW: 6, setback: 3,     /* lane width; a house's front from the lane's edge */
  gap: [3, 8],              /* between houses along a lane */
  laneMax: 200,             /* a lane's longest run */
  chunk: 3,                 /* plots a lane side takes in its turn */
  pad: 1.5,                 /* clearance between footprints */
  siteR: 45                 /* the radius of dry flat ground a village point needs */
};

KHAMLET.row = function (c) { return typeof c === 'string' ? KHAMLET.CULTURES[c] : c; };

/* ---------------------------------------------------------------- the work camp (folded from core/hamlet/camp/26, Stage 8 B8: T25)
   TODO.md, "core/hamlet: a work camp" (the owner, 2026-11-11: a mining camp is "mostly miners"); settlements/xanadu/WORKS-PLAN.md
   W1. A spec with neither `camp` nor `share` is laid exactly as before.
     spec.camp    true: the row's camp overrides (row.camp: KHAMLET.xanaduRow carries them on every row, 20) replace its
                  workShare, household, services, houses and religious building: the people nearly all at work, in bunkhouses,
                  no families. An object: those overrides, over the row's own. A row with no `camp` and spec.camp true takes
                  KHAMLET.CAMP (workShare .9, households of 4, no middling houses)
     spec.share   {pop, parts: [weights], i}: one tune record of `pop` people laid as several drawn camps; this camp is part
                  `i`. The parts are dealt by the largest remainder, so the camps' people add up to pop exactly. The camp's
                  people are its part (capped at popMax, which defaults to the part and never passes KHAMLET.POP_MAX);
                  its workers are workShare of them, and the focus takes every worker the services leave (a record's
                  people are the tune's, not what the focus wants). census.share says what was dealt
     KHAMLET.campRow(row, camp)    the row a camp lays with (a fresh row: the given one is not changed)
     KHAMLET.sharePart(share)      the people of part share.i, or null when the share is malformed
     KHAMLET.shareParts(share)     every part's people, in order (they add up to share.pop) */
KHAMLET.CAMP = {workShare: 0.9, household: 4};
KHAMLET.campRow = function (row, camp) {
  if (!camp || !row) return row;
  if (row._camp) return row;
  var C = Object.assign({}, row.camp || KHAMLET.CAMP, typeof camp === 'object' ? camp : {});
  var r = Object.assign({}, row);
  if (C.workShare != null) r.workShare = C.workShare;
  if (C.household != null) r.household = C.household;
  if (C.religious != null) {
    r.religious = C.religious;
    /* the camp's religious building is not also among its works (the shared Xanadu row's wayside shrine: a camp by name) */
    var wk = {};
    for (var f in row.works) wk[f] = row.works[f].filter(function (w) { return w.key !== C.religious; });
    r.works = wk;
  }
  if (C.services) r.services = Object.assign({}, row.services, C.services);
  var H = C.houses || row.houses;
  r.houses = {poor: H.poor, middling: H.middling, head: H.head, middlingShare: C.houses ? H.middlingShare : 0};
  r._camp = true;
  return r;
};
KHAMLET.shareParts = function (S) {
  if (!S || !(S.pop >= 0) || !S.parts || !S.parts.length) return null;
  var tot = 0, i;
  for (i = 0; i < S.parts.length; i++) { if (!(S.parts[i] >= 0)) return null; tot += S.parts[i]; }
  if (!(tot > 0)) return null;
  var exact = S.parts.map(function (w) { return S.pop * w / tot; }), out = exact.map(Math.floor), left = S.pop;
  out.forEach(function (n) { left -= n; });
  /* the largest remainders take the people left over; a tie goes to the earlier part (no draw) */
  var order = exact.map(function (x, k) { return [x - Math.floor(x), k]; }).sort(function (a, b) { return b[0] - a[0] || a[1] - b[1]; });
  for (i = 0; i < left; i++) out[order[i][1]]++;
  return out;
};
KHAMLET.sharePart = function (S) {
  var P = KHAMLET.shareParts(S);
  return P && S.i >= 0 && S.i < P.length ? P[S.i] : null;
};

/* ---------------------------------------------------------------- census: jobs first, people follow */
KHAMLET.census = function (spec, row) {
  if (spec.camp) row = KHAMLET.campRow(row, spec.camp);
  if (spec.share) {
    /* one record dealt over several camps: this camp's people are its part, and the focus takes every worker left */
    var part = KHAMLET.sharePart(spec.share);
    if (part != null) {
      var popS = Math.min(part, Math.min(KHAMLET.POP_MAX, spec.popMax == null ? part : spec.popMax)), SS = row.services, whS = 1;
      var servS = function () { return SS.religious + SS.civic + SS.general + SS.food + SS.warehouse * whS; };
      var workersS = Math.floor(popS * row.workShare);
      var focusS = Math.max(0, workersS - servS());
      whS = 1 + Math.floor(focusS / 80);
      focusS = Math.max(0, workersS - servS());
      var outS = spec.worksOut || [];
      var worksS = (row.works[spec.focus] || []).map(function (w) {
        var n = focusS > 0 ? Math.max(1, Math.ceil(focusS * w.share / w.jobs)) : 0;
        return {key: w.key, n: n, jobs: w.jobs, out: outS.indexOf(w.key) >= 0};
      });
      return {popMax: Math.min(KHAMLET.POP_MAX, spec.popMax == null ? part : spec.popMax), pop: popS, workers: focusS + servS(), focusJobs: focusS,
              serviceJobs: servS(), warehouses: whS, households: Math.ceil(popS / row.household), works: worksS, capped: part > popS,
              camp: !!spec.camp, share: {pop: spec.share.pop, i: spec.share.i, part: part, parts: KHAMLET.shareParts(spec.share)}};
    }
  }
  var popMax = Math.min(KHAMLET.POP_MAX, spec.popMax == null ? KHAMLET.POP_MAX : spec.popMax);
  var S = row.services, warehouses = 1;
  var services = function () { return S.religious + S.civic + S.general + S.food + S.warehouse * warehouses; };
  var maxWorkers = Math.floor(popMax * row.workShare);
  var wanted = spec.resource && spec.resource.workers != null ? spec.resource.workers : row.focusJobs[spec.focus];
  var focusJobs = Math.max(0, Math.min(wanted, maxWorkers - services()));
  warehouses = 1 + Math.floor(focusJobs / 80);
  focusJobs = Math.max(0, Math.min(focusJobs, maxWorkers - services()));
  /* the works buildings: each kind takes its share of the focus jobs, rounded up to whole buildings */
  var outK = spec.worksOut || [];
  var works = (row.works[spec.focus] || []).map(function (w) {
    var n = focusJobs > 0 ? Math.max(1, Math.ceil(focusJobs * w.share / w.jobs)) : 0;
    return {key: w.key, n: n, jobs: w.jobs, out: outK.indexOf(w.key) >= 0};
  });
  var workers = focusJobs + services(), pop = Math.min(popMax, Math.ceil(workers / row.workShare));
  var out = {popMax: popMax, pop: pop, workers: workers, focusJobs: focusJobs, serviceJobs: services(), warehouses: warehouses,
          households: Math.ceil(pop / row.household), works: works, capped: wanted > focusJobs};
  if (spec.camp || spec.share) out.camp = !!spec.camp;
  if (spec.share) out.share = {error: 'a malformed share'};   /* a share that deals nothing: the village a spec without it lays */
  return out;
};

/* rentable traveler beds: every permanent hamlet/village has >= 1 (in its teahouse/food-house or civic hall); work camps
   may or may not have spare bunks depending on size (< 32 none, 32..63 hashed by size, >= 64 at least one) */
KHAMLET.rentBeds = function (vOrC, spec) {
  var C = vOrC && vOrC.census ? vOrC.census : vOrC;
  if (!C || !(C.pop > 0)) return 0;
  var isCamp = !!(C.camp || (spec && spec.camp));
  if (!isCamp) return Math.max(1, Math.round(C.pop / 45));
  if (C.pop < 32) return 0;
  if (C.pop >= 64) return Math.max(1, Math.floor(C.pop / 45));
  var seed = (spec && spec.world != null) ? spec.world : 1;
  return KRAND.unit(KRAND.hash(seed, 83, C.pop)) < 0.55 ? Math.max(1, Math.floor((C.pop - 20) / 24)) : 0;
};

/* ---------------------------------------------------------------- the program: buildings in a fixed order */
KHAMLET.program = function (C, row, st) {
  var P = [{role: 'civic', key: row.civic}, {role: 'religious', key: row.religious}, {role: 'general', key: row.general},
           {role: 'food', key: row.food}];
  for (var i = 0; i < C.warehouses; i++) P.push({role: 'warehouse', key: row.warehouse});
  C.works.forEach(function (w) { if (w.out) return; for (var j = 0; j < w.n; j++) P.push({role: 'works', key: w.key}); });
  /* houses: the headman's, then drawn by weight (middling at middlingShare) until every household has a roof */
  var H = row.houses, left = C.households - H.head[0][1], draw = function (list) {
    var tot = 0, k; for (k = 0; k < list.length; k++) tot += list[k][2];
    var r = st.next() * tot; for (k = 0; k < list.length; k++) { r -= list[k][2]; if (r < 0) return list[k]; } return list[list.length - 1];
  };
  P.push({role: 'house', key: H.head[0][0], households: H.head[0][1], head: true});
  while (left > 0) { var h = draw(st.next() < H.middlingShare ? H.middling : H.poor); P.push({role: 'house', key: h[0], households: h[1]}); left -= h[1]; }
  return P;
};

/* ---------------------------------------------------------------- footprints */
KHAMLET.box = function (spec, row, key) {
  var d = spec.dims ? spec.dims(key) : null;
  if (!d && row.pending && row.pending[key]) d = row.pending[key];
  if (!d) throw new Error('KHAMLET: no box for ' + key);
  return {w: +d.w, d: +d.d, h: d.h == null ? 8 : +d.h};
};
/* an oriented rectangle: centre, unit axis u (its width), half sizes; the front faces +v (ry: (sin ry, cos ry) is +v) */
KHAMLET.rect = function (x, z, ux, uz, w, d) { return {x: x, z: z, ux: ux, uz: uz, hw: w / 2, hd: d / 2}; };
KHAMLET.rectR = function (R) { return Math.hypot(R.hw, R.hd); };
KHAMLET.overlap = function (A, B, pad) {             /* separating axes on the two rectangles' four axes */
  pad = pad || 0;
  var dx = B.x - A.x, dz = B.z - A.z, axes = [[A.ux, A.uz], [-A.uz, A.ux], [B.ux, B.uz], [-B.uz, B.ux]];
  for (var i = 0; i < 4; i++) {
    var ax = axes[i][0], az = axes[i][1];
    var ra = A.hw * Math.abs(A.ux * ax + A.uz * az) + A.hd * Math.abs(-A.uz * ax + A.ux * az);
    var rb = B.hw * Math.abs(B.ux * ax + B.uz * az) + B.hd * Math.abs(-B.uz * ax + B.ux * az);
    if (Math.abs(dx * ax + dz * az) > ra + rb + pad) return false;
  }
  return true;
};
KHAMLET.corners = function (R) {
  var vx = -R.uz, vz = R.ux, out = [];
  [[-1, -1], [1, -1], [1, 1], [-1, 1]].forEach(function (s) { out.push([R.x + R.ux * R.hw * s[0] + vx * R.hd * s[1], R.z + R.uz * R.hw * s[0] + vz * R.hd * s[1]]); });
  return out;
};

/* ---------------------------------------------------------------- siting: dry flat ground round the point */
KHAMLET.groundOk = function (spec, x, z) { return !spec.ground || !spec.ground.ok || spec.ground.ok(x, z); };
KHAMLET.discOk = function (spec, x, z, r) {
  if (!KHAMLET.groundOk(spec, x, z)) return false;
  for (var i = 0; i < 8; i++) { var a = i / 8 * 2 * Math.PI; if (!KHAMLET.groundOk(spec, x + Math.cos(a) * r, z + Math.sin(a) * r)) return false; }
  return true;
};
KHAMLET.siteFor = function (spec) {
  var c = [spec.site.x, spec.site.z], R = KHAMLET.TUNE.siteR;
  if (KHAMLET.discOk(spec, c[0], c[1], R)) return {x: c[0], z: c[1]};
  var hit = KCITY.prim.huntNear(c, {step: 15, reach: spec.siteReach == null ? 600 : spec.siteReach, arc: 15},
    function (q) { return KHAMLET.discOk(spec, q[0], q[1], R) ? q : null; });
  return hit ? {x: hit[0], z: hit[1]} : null;
};

/* ---------------------------------------------------------------- the resource, when the spec names none */
/* a mine's node from kits/resources' field (KRES.near round the site, within the row's mine reach): {x, z, node, kind,
   grade} or null. Only a mine reads nodes; the field kinds (salt pans, pasture, fish) come from the host's fields. */
KHAMLET.resourceFor = function (spec, row) {
  if (spec.resource != null || spec.focus !== 'mine' || !spec.site) return null;
  var R = spec.kres || globalThis.KRES;
  if (!R || typeof R.near !== 'function' || (R.data && !R.data())) return null;
  var O = globalThis.RES_ORE, kinds = spec.ore ? [spec.ore] : O ? Object.keys(O.kinds).filter(function (k) { return O.kinds[k].works === 'mine'; }) : [];
  var reach = row.reach.mine, rank = function (g) { return O && O.grades[g] ? O.grades[g].rank : 0; }, best = null;
  kinds.forEach(function (k) {
    var n = R.near(spec.site.x, spec.site.z, k, reach, spec.kresOpts)[0];
    if (n && (!best || n.dist < best.dist || (n.dist === best.dist && (rank(n.grade) > rank(best.grade) || (rank(n.grade) === rank(best.grade) && n.id < best.id))))) best = n;
  });
  return best ? {x: best.x, z: best.z, node: best.id, kind: best.kind, grade: best.grade} : null;
};

/* ---------------------------------------------------------------- the village */
KHAMLET.village = function (spec) {
  var row = KHAMLET.row(spec.culture);
  if (!row) return {id: spec.id, error: 'no culture ' + spec.culture};
  if (spec.camp) row = KHAMLET.campRow(row, spec.camp);   /* a work camp lays with its camp row (above) */
  /* a focus is one of the common FOCI, or one a row keeps to itself (its works name it: the Order's `monastery`, the
     Xanadu valley's `silk`), so a row's own trade needs no entry every other row must answer */
  if (KHAMLET.FOCI.indexOf(spec.focus) < 0 && !(row.works && row.works[spec.focus])) return {id: spec.id, error: 'no focus ' + spec.focus};
  var found = KHAMLET.resourceFor(spec, row);
  if (found) spec = Object.assign({}, spec, {resource: found});
  var T = KHAMLET.TUNE, K = KRAND, idh = KHAMLET.idHash(spec.id), seed = K.hash(K.child(spec.world >>> 0, 'hamlet'), idh);
  var stream = function (salt, i) { return K.stream(K.hash(seed, salt, i || 0)); };
  var C = KHAMLET.census(spec, row), P = KHAMLET.program(C, row, stream(1));
  var site = KHAMLET.siteFor(spec);
  if (!site) return {id: spec.id, census: C, error: 'no dry flat ground within reach of the site'};

  /* the frame: u toward the link (the main lane), v across */
  var lx = spec.link ? spec.link.x - site.x : 1, lz = spec.link ? spec.link.z - site.z : 0, L0 = Math.hypot(lx, lz) || 1;
  var ux = lx / L0, uz = lz / L0, vx = -uz, vz = ux;
  var at = function (a, b) { return [site.x + ux * a + vx * b, site.z + uz * a + vz * b]; };
  var space = KSPACE.create({cell: 24}), placed = [], records = [], lanes = [];
  var free = function (R, pad, noGround) {
    var hit = space.some(R.x, R.z, KHAMLET.rectR(R) + 40, function (it) { return KHAMLET.overlap(R, it.R, pad); });
    if (hit) return false;
    if (noGround) return true;   /* a quay stands at the water's edge */
    var cs = KHAMLET.corners(R);
    for (var i = 0; i < 4; i++) if (!KHAMLET.groundOk(spec, cs[i][0], cs[i][1])) return false;
    return KHAMLET.groundOk(spec, R.x, R.z);
  };
  var hold = function (R, what) { space.insert({R: R, what: what}, R.x, R.z, KHAMLET.rectR(R)); };
  var put = function (p, i, x, z, fx, fz, noGround) {          /* the front faces (fx, fz) */
    var b = KHAMLET.box(spec, row, p.key), R = KHAMLET.rect(x, z, fz, -fx, b.w, b.d);
    if (!free(R, T.pad, noGround)) return null;
    hold(R, p.role);
    var rec = {id: spec.id + ':' + i, key: p.key, role: p.role, x: x, z: z, ry: Math.atan2(fx, fz), w: b.w, d: b.d, h: b.h,
               pending: !!(row.pending && row.pending[p.key] && !(spec.dims && spec.dims(p.key))), village: spec.id, focus: spec.focus};
    if (p.households) rec.households = p.households;
    if (p.head) rec.head = true;
    records[i] = rec; placed.push(rec); return rec;
  };

  /* the green, held open */
  var G = KHAMLET.rect(site.x, site.z, vx, vz, T.green[1], T.green[0]);   /* width across (v), depth along (u) */
  hold(G, 'green');
  var gu = T.green[0] / 2, gv = T.green[1] / 2;

  /* the lanes: the main one toward the link from the green's +u edge; then -u, then +v and -v; the works lane is the
     one nearest the resource's direction */
  var dirs = [[1, 0], [-1, 0], [0, 1], [0, -1]];
  var laneOf = function (k) {
    var d = dirs[k], o = d[0] ? gu : gv, ax = ux * d[0] + vx * d[1], az = uz * d[0] + vz * d[1];
    var s = at(d[0] * o, d[1] * o);
    return {k: k, x0: s[0], z0: s[1], ax: ax, az: az, len: 0, sides: [0, 0]};
  };
  var LN = dirs.map(function (d, k) { return laneOf(k); });
  /* a lane's run as a rectangle */
  var laneRect = function (l, len) {
    var cx = l.x0 + l.ax * len / 2, cz = l.z0 + l.az * len / 2;
    return KHAMLET.rect(cx, cz, -l.az, l.ax, T.laneW, len);
  };
  var rdx = spec.resource ? spec.resource.x - site.x : -ux, rdz = spec.resource ? spec.resource.z - site.z : -uz;
  /* every lane's corridor is held open from the start: nothing is built across a lane */
  LN.forEach(function (l) { hold(laneRect(l, T.laneMax), 'lane'); });
  var worksLane = LN.slice().sort(function (a, b) { return (b.ax * rdx + b.az * rdz) - (a.ax * rdx + a.az * rdz); })[0];

  /* the green's buildings: civic and religious face each other across it (on its v sides), the stores at its -u end,
     the warehouses along the main lane toward the link */
  var byRole = function (role) { var out = []; P.forEach(function (p, i) { if (p.role === role) out.push([p, i]); }); return out; };
  /* a building on the green's edge at frame point (a, b), set back by half its depth, facing (fu, fv) in the frame;
     slid along (along) 6 m at a time when the spot is taken */
  var edge = function (p, i, a, b, fu, fv, along) {
    var back = KHAMLET.box(spec, row, p.key).d / 2 + 2, gx = ux * fu + vx * fv, gz = uz * fu + vz * fv;
    for (var t = 0; t < 12; t++) {
      var s = at(a - fu * back + along[0] * t * 6, b - fv * back + along[1] * t * 6);
      if (put(p, i, s[0], s[1], gx, gz)) return true;
    }
    return false;
  };
  var fail = [];
  /* the fallback: a building that cannot take its usual place hunts outward from the green (core/city's huntNear) for
     the nearest clear spot, facing the green: cramped ground (a pan's edge, a slope) still gets its store and warehouse */
  var anywhere = function (p, i) {
    return !!KCITY.prim.huntNear([site.x, site.z], {r0: Math.max(gu, gv) + 12, step: 8, reach: 260, arc: 10}, function (q) {
      var fx = site.x - q[0], fz = site.z - q[1], fl = Math.hypot(fx, fz) || 1;
      return put(p, i, q[0], q[1], fx / fl, fz / fl) ? true : null;
    });
  };
  /* civic on the +v side facing -v, religious on the -v side facing +v */
  var civ = byRole('civic')[0], rel = byRole('religious')[0];
  if (!edge(civ[0], civ[1], 0, gv, 0, -1, [-1, 0]) && !anywhere(civ[0], civ[1])) fail.push(civ[0].key);
  if (!edge(rel[0], rel[1], 0, -gv, 0, 1, [-1, 0]) && !anywhere(rel[0], rel[1])) fail.push(rel[0].key);
  /* the stores at the -u end, facing +u, either side of the back lane */
  var gen = byRole('general')[0], food = byRole('food')[0];
  if (!edge(gen[0], gen[1], -gu, gv * .55, 1, 0, [0, 1]) && !anywhere(gen[0], gen[1])) fail.push(gen[0].key);
  if (!edge(food[0], food[1], -gu, -gv * .55, 1, 0, [0, -1]) && !anywhere(food[0], food[1])) fail.push(food[0].key);

  /* frontage along a lane: both sides, each house facing the lane, set back, a drawn gap between */
  var front = function (l, side, list, st, t0, t1, cur) {
    var sx = -l.az * side, sz = l.ax * side;     /* outward from the lane on this side */
    var n = 0;
    var run = KCITY.prim.frontageRun({t0: t0, t1: t1, max: list.length,
      attempt: function (t) {
        var it = list[n]; if (!it) return {stop: true};
        var b = KHAMLET.box(spec, row, it[0].key), off = T.laneW / 2 + T.setback + b.d / 2;
        var x = l.x0 + l.ax * (t + b.w / 2) + sx * off, z = l.z0 + l.az * (t + b.w / 2) + sz * off;
        if (put(it[0], it[1], x, z, -sx, -sz)) { n++; return {adv: b.w + T.gap[0] + st.next() * (T.gap[1] - T.gap[0]), rec: true}; }
        return {adv: 4};
      }});
    if (cur) cur.t = run.t;
    return n;
  };

  /* the warehouses: the main lane's first plots, both sides (they front the road the goods leave by) */
  var main = LN[0], ware = byRole('warehouse'), stM = stream(2, 0);
  var wN = front(main, 1, ware.filter(function (_, j) { return j % 2 === 0; }), stM, 2, 120);
  wN += front(main, -1, ware.filter(function (_, j) { return j % 2 === 1; }), stM, 2, 120);
  ware.forEach(function (w) { if (!records[w[1]] && !anywhere(w[0], w[1])) fail.push('warehouse'); });
  main.used = 60;

  /* the works: at the works lane's far end toward the resource, packed outward until they fit within reach */
  var works = byRole('works'), reach = row.reach[spec.focus], wl = worksLane, stW = stream(3, 0);
  var target = spec.resource ? [spec.resource.x, spec.resource.z] : [wl.x0 + wl.ax * 120, wl.z0 + wl.az * 120];
  var dR = Math.hypot(target[0] - site.x, target[1] - site.z);
  if (dR > reach) { var k = reach / dR; target = [site.x + (target[0] - site.x) * k, site.z + (target[1] - site.z) * k]; }
  works.forEach(function (w) {
    var p = w[0], i = w[1], fx = site.x - target[0], fz = site.z - target[1], fl = Math.hypot(fx, fz) || 1;
    var ok = KCITY.prim.huntNear(target, {step: 10, reach: 220, arc: 12}, function (q) {
      if (Math.hypot(q[0] - site.x, q[1] - site.z) > reach) return null;
      return put(p, i, q[0], q[1], fx / fl, fz / fl) ? true : null;
    });
    if (!ok) fail.push(p.key);
  });

  /* the houses: the headman's on the green's -u end behind the stores if it fits; then frontage along the lanes in
     turn, a few plots a side at a time (T.chunk), so the village grows evenly out from its green: the main lane past
     the warehouses, the cross lanes, the back lane; the works lane last, as it leads out to the works */
  var houses = byRole('house'), hi = 0, head = houses[0];
  if (head) { var hb = KHAMLET.box(spec, row, head[0].key), hs = at(-gu - 40 - hb.d / 2, 0);
    if (put(head[0], head[1], hs[0], hs[1], ux, uz)) hi = 1; }
  var runs = [];
  [0, 2, 3, 1].forEach(function (k) { if (LN[k] !== worksLane) [1, -1].forEach(function (sd) { runs.push({l: LN[k], side: sd, t: k === 0 ? main.used : 2, st: stream(4, k * 2 + (sd > 0 ? 0 : 1))}); }); });
  [1, -1].forEach(function (sd) { runs.push({l: worksLane, side: sd, t: 2, st: stream(5, sd > 0 ? 0 : 1)}); });
  for (var pass = 0; hi < houses.length && pass < 200; pass++) {
    var moved = false;
    for (var ri = 0; ri < runs.length && hi < houses.length; ri++) {
      var R = runs[ri]; if (R.t >= T.laneMax) continue;
      var n = front(R.l, R.side, houses.slice(hi, hi + T.chunk), R.st, R.t, Math.min(T.laneMax, R.t + T.chunk * 30), R);
      hi += n; if (n) moved = true;
      if (!n) R.t = Math.min(T.laneMax, R.t + 30);
    }
    if (!moved && runs.every(function (q) { return q.t >= T.laneMax; })) break;
  }
  if (hi < houses.length) fail.push((houses.length - hi) + ' houses');

  /* THE EMPTY PLOTS (spec.vacant): more house plots drawn from the same lists, laid on along the lanes where the houses
     left off, marked vacant; a plot that finds no room is simply not there */
  var VAC = { wanted: 0, placed: 0 };
  if (spec.vacant > 0 && houses.length) {
    var Hs = row.houses, stV = stream(6, 0), nV = Math.ceil(C.households * spec.vacant), vacs = [];
    var drawV = function (list) { var tot = 0, k; for (k = 0; k < list.length; k++) tot += list[k][2]; var r = stV.next() * tot; for (k = 0; k < list.length; k++) { r -= list[k][2]; if (r < 0) return list[k]; } return list[list.length - 1]; };
    for (var kv = 0; kv < nV; kv++) { var hv = drawV(stV.next() < Hs.middlingShare ? Hs.middling : Hs.poor), pv = { role: 'house', key: hv[0], households: hv[1], vacant: true }; vacs.push([pv, P.length]); P.push(pv); }
    VAC.wanted = nV;
    var vi = 0;
    for (var pass2 = 0; vi < vacs.length && pass2 < 200; pass2++) {
      var moved2 = false;
      for (var ri2 = 0; ri2 < runs.length && vi < vacs.length; ri2++) {
        var R2 = runs[ri2]; if (R2.t >= T.laneMax) continue;
        var n2 = front(R2.l, R2.side, vacs.slice(vi, vi + T.chunk), R2.st, R2.t, Math.min(T.laneMax, R2.t + T.chunk * 30), R2);
        vi += n2; if (n2) moved2 = true;
        if (!n2) R2.t = Math.min(T.laneMax, R2.t + 30);
      }
      if (!moved2 && runs.every(function (q) { return q.t >= T.laneMax; })) break;
    }
    VAC.placed = vi;
    vacs.forEach(function (q) { var rec = records[q[1]]; if (rec) rec.vacant = true; });
  }

  /* THE LANDING (spec.landing, above): the quay on the shore point, its front two metres back from the water's edge and
     the rest over the water, facing the sea; its lane from the end of the village's lane that points most toward the shore */
  var LD = null;
  if (spec.landing && row.landing) {
    var Ld = spec.landing, lu = Math.hypot(Ld.ux, Ld.uz) || 1, sx = Ld.ux / lu, sz = Ld.uz / lu, pL = { role: 'landing', key: row.landing.key }, iL = P.length; P.push(pL);
    /* on the shore point, or slid along the shore (either way, up to 90 m) and a little out when the village stands against it */
    var qb = KHAMLET.box(spec, row, pL.key), rq = null, tries = [[0, 0], [30, 0], [-30, 0], [60, 0], [-60, 0], [90, 0], [-90, 0], [0, 12], [30, 12], [-30, 12], [60, 12], [-60, 12], [90, 12], [-90, 12]];
    for (var qt = 0; qt < tries.length && !rq; qt++) rq = put(pL, iL, Ld.x + sx * (qb.d / 2 - 2 + tries[qt][1]) - sz * tries[qt][0], Ld.z + sz * (qb.d / 2 - 2 + tries[qt][1]) + sx * tries[qt][0], sx, sz, true);
    if (rq) {
      rq.landing = true;
      var dxL = Ld.x - site.x, dzL = Ld.z - site.z, bestL = LN.slice().sort(function (a, b) { return (b.ax * dxL + b.az * dzL) - (a.ax * dxL + a.az * dzL); })[0], far0 = 0;
      placed.forEach(function (r) { if (r.landing) return; var t = (r.x - bestL.x0) * bestL.ax + (r.z - bestL.z0) * bestL.az, s2 = Math.abs((r.x - bestL.x0) * -bestL.az + (r.z - bestL.z0) * bestL.ax);
        if (t > 0 && s2 < T.laneW / 2 + T.setback + Math.max(r.w, r.d) + 2) far0 = Math.max(far0, t + Math.max(r.w, r.d) / 2); });
      var from = [bestL.x0 + bestL.ax * far0, bestL.z0 + bestL.az * far0], back = [rq.x - sx * (qb.d / 2 + 2), rq.z - sz * (qb.d / 2 + 2)];
      lanes.push({ id: spec.id + ':lane:landing', kind: 'lane', w: T.laneW, pts: [[+from[0].toFixed(2), +from[1].toFixed(2)], [+back[0].toFixed(2), +back[1].toFixed(2)]], landing: true });
      LD = { quay: rq.id, x: rq.x, z: rq.z, ry: rq.ry, shore: { x: Ld.x, z: Ld.z }, seaward: [sx, sz], lane: spec.id + ':lane:landing' };
    } else { P.pop(); LD = { error: 'no room for the quay' }; }   /* a village is never refused for its landing */
  }

  /* the lanes as records: each runs from the green to its last building's far edge (the quay is on its own lane) */
  LN.forEach(function (l) {
    var far = 0;
    placed.forEach(function (r) { if (r.landing) return; var t = (r.x - l.x0) * l.ax + (r.z - l.z0) * l.az, s = Math.abs((r.x - l.x0) * -l.az + (r.z - l.z0) * l.ax);
      if (t > 0 && s < T.laneW / 2 + T.setback + Math.max(r.w, r.d) + 2) far = Math.max(far, t + Math.max(r.w, r.d) / 2); });
    if (l === worksLane) placed.forEach(function (r) { if (r.role === 'works') far = Math.max(far, (r.x - l.x0) * l.ax + (r.z - l.z0) * l.az - Math.max(r.w, r.d) / 2); });
    if (l === LN[0] && spec.link) far = Math.max(far, Math.min(T.laneMax, Math.hypot(spec.link.x - l.x0, spec.link.z - l.z0)));
    if (far > 0) lanes.push({id: spec.id + ':lane:' + l.k, kind: 'lane', w: T.laneW, pts: [[l.x0, l.z0], [l.x0 + l.ax * far, l.z0 + l.az * far]],
                             main: l === LN[0], works: l === worksLane});
  });

  var out = {id: spec.id, culture: row.kit, focus: spec.focus, site: site, frame: {u: [ux, uz], v: [vx, vz]},
             green: {x: site.x, z: site.z, w: T.green[1], d: T.green[0], ry: Math.atan2(ux, uz)},
             census: C, records: records.filter(Boolean), lanes: lanes, landing: LD, vacant: VAC,
             outWorks: C.works.filter(function (w) { return w.out && w.n > 0; }).map(function (w) { return {key: w.key, n: w.n, jobs: w.jobs, box: KHAMLET.box(spec, row, w.key)}; })};
  if (found) out.resource = found;
  if (fail.length) out.error = 'could not place: ' + fail.join(', ');
  return out;
};

/* a stable 32-bit number from an id string (FNV-1a), for the village's seed */
KHAMLET.idHash = function (s) {
  var h = 0x811c9dc5; s = String(s);
  for (var i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 0x01000193) >>> 0; }
  return h | 0;
};

/* a placement hash (ids, keys, positions to the cm), for determinism checks and a golden */
KHAMLET.hashOf = function (v) {
  var s = (v.records || []).map(function (r) { return r.id + '|' + r.key + '|' + Math.round(r.x * 100) + '|' + Math.round(r.z * 100) + '|' + Math.round(r.ry * 1000); }).join(';');
  return KHAMLET.idHash(s) >>> 0;
};
