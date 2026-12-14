// ================================================================= OPEN WORLD — furniture in the player's houses (KOFURN)
// [G data] The furniture placer (Travis, 2026-12-13): in a built house of the player's (KOHOUSE), a piece of the catalog's
// furniture is either PLACED, a piece that already exists, which a character takes from their own inventory or from a
// store and sets down, or BUILT in place, which takes the piece's raw materials delivered to the spot and the labour of one
// or more characters, each adding in proportion to their number and crafting skill (KOHOUSE.workRate). Records on the same
// operation log as the settlements and houses; rules as plain functions; nothing is drawn here. Godot's twin is
// godot/krator/modhouse/kmod_furniture.gd (the same ops, the same refusals: godot/tests/kmod_furniture_test.gd replays
// godot/data/modhouse/furniture.expect.json, written by openworld/outposts/tests/test-outposts-furniture.js).
//
// The pieces: godot/data/modhouse/furniture.json (tools/modhouse/export_furniture.js from the catalog pack's metadata): key,
// anchor (floor, wall, surface, ceiling), bounds [x0, y0, z0, x1, y1, z1], h, mountY, bill {good: kg}, work_h. A wall piece
// stands with its local -z against the wall, facing +z into the room.
//
//   KOFURN.apply(reg, op, ctx)     -> {ok, why}: a furniture op here; a house op to KOHOUSE.apply (refused when it would
//                                     pull the room out from under furniture), any other to KOUTPOST.apply
//   KOFURN.fold(save, ctx)         -> {reg, errors}
//   KOFURN.newId(reg, house, at, day) -> 'pf-' + base36 of KRAND.hash: stable, never reused
//   KOFURN.list(reg, house) / get(reg, id)
//   KOFURN.owed(reg, id, ctx)      -> {good: kg} still to deliver for a piece built in place
//   KOFURN.progress(reg, id, ctx)  -> {work, need, share}
//   KOFURN.fit(reg, rec, ctx, self) -> null when the piece fits where rec puts it, else why not (the placer's preview)
//   KOFURN.rect(piece, at)         -> its footprint's four corners in house metres
//   ctx.pack(kit, menu)            -> the house's draw-list pack (as KOHOUSE)
//   ctx.piece(key)                 -> a furniture.json piece, or null
//   ctx.has(from, key, by)         -> optional, the host's stores: does that inventory or store hold the piece? Left out on
//                                     a fold (the log records that it was taken)
//
// The ops (day: a whole world day; at: {x, z, ry} in the HOUSE's metres, its draw list's frame; level: the storey):
//   FURN_PLACE   {id, house, piece, level, at, on?, by, from: {kind: inventory|store, id}}  an existing piece, taken from
//                    by's own inventory (from.id = by) or a store, and set down: placed at once
//   FURN_BUILD   {id, house, piece, level, at, on?, by}   a piece to build where it will stand: planned
//   FURN_DELIVER {id, goods: {good: kg}}                  raw materials brought to it (planned -> building)
//   FURN_WORK    {id, crew: [{by, skill}], hours}         the crafters' labour: hours x the sum of workRate(crafting skill),
//                                                         never past what the materials on the spot allow
//   FURN_FINISH  {id}                                     built, once every good is delivered and the work done
//   FURN_MOVE    {id, level?, at, on?, by}                a placed or built piece moved within its house
//   FURN_TAKE    {id, by, to: {kind: inventory|store, id}} a placed or built piece taken up into by's inventory or a store
//   FURN_REMOVE  {id}                                     a piece not yet built given up (its goods stay with the host)
// A surface piece stands on another piece (on: its id), within its top; nothing is taken or moved while something stands
// on it. The fit: inside one room of that storey, under its ceiling, a wall piece's back on the room's wall, over a floor
// slab above the ground storey, clear of the room's doors (0.9 m deep, below 2 m), of the interior's partitions and
// stairs, and of every other piece whose height it shares. A flat piece (a rug, a mat: 6 cm or less) lies under the rest:
// it blocks no door and meets only other flats.
var KOFURN = (function () {
  'use strict';
  var OPS = ['FURN_PLACE', 'FURN_BUILD', 'FURN_DELIVER', 'FURN_WORK', 'FURN_FINISH', 'FURN_MOVE', 'FURN_TAKE', 'FURN_REMOVE'];
  var ID = /^pf-[a-z0-9]+$/;
  var STAGES = ['placed', 'planned', 'building', 'built'];
  var DOOR_DEPTH = 0.9, DOOR_HEAD = 2.0, WALL_GAP = 0.08, FLAT = 0.06, EPS = 1e-3;
  /* a flat floor piece (a rug, a mat: FLAT m or less) lies under the rest: it blocks no door and meets only other flats */
  var flat = function (p) { return p.anchor === 'floor' && p.h <= FLAT; };
  var KH = function () { if (typeof KOHOUSE === 'undefined') throw new Error('KOFURN: openworld/outposts/src/20-outposts-houses.js is not loaded'); return KOHOUSE; };
  var DLx = function () { return KMODHOUSE.drawlist; };
  var copy = function (o) { return o == null ? o : JSON.parse(JSON.stringify(o)); };
  var fin = function (v) { return typeof v === 'number' && isFinite(v); };
  var refuse = function (why) { return { ok: false, why: why }; };
  var fmt = function (v) { return String(Math.round(v * 100) / 100); };
  function table(reg) { if (!reg.furniture) reg.furniture = {}; if (!reg.furnitureGone) reg.furnitureGone = {}; return reg.furniture; }
  function get(reg, id) { var F = table(reg); return Object.prototype.hasOwnProperty.call(F, id) ? F[id] : null; }
  function list(reg, house) { var F = table(reg), out = []; for (var k in F) if (house == null || F[k].house === house) out.push(F[k]);
    return out.sort(function (a, b) { return a.id < b.id ? -1 : a.id > b.id ? 1 : 0; }); }
  var standing = function (rec) { return rec.stage === 'placed' || rec.stage === 'built'; };

  /* ---------------------------------------------------------------- geometry (house metres; Basis(UP, ry) as KOHOUSE) */
  function turn(u, v, ry) { var c = Math.cos(ry || 0), s = Math.sin(ry || 0); return [u * c + v * s, -u * s + v * c]; }
  function rect(piece, at) {
    var b = piece.bounds, out = [], C = [[b[0], b[2]], [b[3], b[2]], [b[3], b[5]], [b[0], b[5]]];
    for (var i = 0; i < 4; i++) { var t = turn(C[i][0], C[i][1], at.ry); out.push([at.x + t[0], at.z + t[1]]); }
    return out;
  }
  function boxRect(p) {   /* an interior prim: p is its foot's centre, s its size, r its turn */
    var hx = p.s[0] / 2, hz = p.s[2] / 2, out = [], C = [[-hx, -hz], [hx, -hz], [hx, hz], [-hx, hz]];
    for (var i = 0; i < 4; i++) { var t = turn(C[i][0], C[i][1], p.r || 0); out.push([p.p[0] + t[0], p.p[2] + t[1]]); }
    return out;
  }
  function segDist(P, A, B) {
    var dx = B[0] - A[0], dz = B[1] - A[1], L = dx * dx + dz * dz, t = L > 0 ? ((P[0] - A[0]) * dx + (P[1] - A[1]) * dz) / L : 0;
    t = Math.max(0, Math.min(1, t)); return Math.hypot(P[0] - A[0] - t * dx, P[1] - A[1] - t * dz);
  }
  function inPoly(P, poly, eps) {
    var inside = false;
    for (var i = 0, j = poly.length - 1; i < poly.length; j = i++) {
      if (segDist(P, poly[j], poly[i]) <= eps) return true;
      var a = poly[i], b = poly[j];
      if ((a[1] > P[1]) !== (b[1] > P[1]) && P[0] < (b[0] - a[0]) * (P[1] - a[1]) / (b[1] - a[1]) + a[0]) inside = !inside;
    }
    return inside;
  }
  function inBox(P, R) { return inPoly(P, R, EPS); }
  /* the piece's height range above the room's floor */
  function span(piece, room, on, onPiece) {
    if (piece.anchor === 'ceiling') return [room.h - piece.h, room.h];
    if (piece.anchor === 'surface') { var y0 = on ? spanOf(onPiece, room)[1] : 0; return [y0, y0 + piece.h]; }
    var m = piece.anchor === 'wall' ? (piece.mountY || 0) : 0; return [m, m + piece.h];
  }
  function spanOf(piece, room) { return span(piece, room, null, null); }

  /* the house as it stands: its rooms and interior prims (the pack's, or the edits' when they moved the interior) */
  function interiorOf(P, edits) {
    var r = edits.length ? DLx().apply(P, edits) : null, ix = (r && r.ix) || P.ix || {};
    return { rooms: ix.rooms || [], prims: ix.prims || [] };
  }
  function interior(H, ctx) { return interiorOf(ctx.pack(H.kit, H.menu), H.edits); }

  /* ---------------------------------------------------------------- the fit */
  function fit(reg, rec, ctx, self) {
    var H = KH().get(reg, rec.house);
    if (!H) return 'no house ' + rec.house;
    if (H.stage !== 'built') return rec.house + ' is ' + H.stage + ': furnish only a built house';
    var piece = ctx.piece(rec.piece);
    if (!piece) return 'no furniture piece ' + rec.piece;
    if (!rec.at || !fin(rec.at.x) || !fin(rec.at.z) || (rec.at.ry != null && !fin(rec.at.ry))) return 'at must be {x, z, ry} in the house\'s metres';
    if (!(fin(rec.level) && rec.level === Math.floor(rec.level) && rec.level >= 0)) return 'level must be a storey (0, 1, ...)';
    var IX = interior(H, ctx), F = rect(piece, rec.at), c = [rec.at.x, rec.at.z];
    var room = null;
    for (var i = 0; i < IX.rooms.length; i++) { var R = IX.rooms[i]; if (R.level !== rec.level) continue;
      var all = true; for (var k = 0; k < 4; k++) all = all && inPoly(F[k], R.poly, 0.02);
      if (all) { room = R; break; } }
    if (!room) return 'the piece is not inside one room of storey ' + rec.level;
    var onRec = null, onPiece = null;
    if (piece.anchor === 'surface') {
      if (!rec.on) return 'a surface piece stands on another piece (on)';
      onRec = get(reg, rec.on);
      if (!onRec || onRec.house !== rec.house || onRec.level !== rec.level) return 'no piece ' + rec.on + ' on this storey to stand on';
      if (!standing(onRec)) return rec.on + ' is not standing yet';
      onPiece = ctx.piece(onRec.piece);
      if (onPiece.anchor === 'surface' || onPiece.anchor === 'ceiling') return rec.on + ' has no top to stand on';
      if (!inPoly(c, rect(onPiece, onRec.at), EPS)) return 'the piece is off the top of ' + rec.on;
    } else if (rec.on != null) return 'only a surface piece stands on another';
    var S = span(piece, room, onRec, onPiece);
    if (S[1] > room.h + EPS) return 'the piece is ' + fmt(S[1]) + ' m high, the room ' + fmt(room.h) + ' m';
    if (piece.anchor === 'wall') {
      var back = turn(0, piece.bounds[2], rec.at.ry), bp = [c[0] + back[0], c[1] + back[1]];
      var fz = turn(0, 1, rec.at.ry), onWall = false;
      for (var e = 0; e < room.poly.length && !onWall; e++) { var A = room.poly[e], B = room.poly[(e + 1) % room.poly.length];
        var L = Math.hypot(B[0] - A[0], B[1] - A[1]); if (L < EPS) continue;
        var par = Math.abs(((B[0] - A[0]) * fz[0] + (B[1] - A[1]) * fz[1]) / L) < 0.05;
        onWall = par && segDist(bp, A, B) <= WALL_GAP; }
      if (!onWall) return 'a wall piece stands with its back on a wall of the room';
    }
    /* above the ground storey a floor or wall piece stands on a slab (not over the stairwell) */
    if (rec.level > 0 && (piece.anchor === 'floor' || piece.anchor === 'wall')) {
      var slabs = IX.prims.filter(function (p) { return p.k === 'box' && Math.abs(p.p[1] + p.s[1] - room.y) < 0.06; }).map(boxRect);
      for (var q = 0; q < 4; q++) { var over = false;
        for (var z = 0; z < slabs.length && !over; z++) over = inPoly(F[q], slabs[z], 0.05);
        if (!over) return 'the piece is over the stairwell, not on the floor'; }
    }
    /* the room's doors: a clear way 0.9 m deep, the door's width, below the head */
    if (S[0] < DOOR_HEAD && !flat(piece)) for (var d = 0; d < room.doors.length; d++) {
      var D = room.doors[d], best = null, bd = 1e9;
      for (var e2 = 0; e2 < room.poly.length; e2++) { var A2 = room.poly[e2], B2 = room.poly[(e2 + 1) % room.poly.length], dd = segDist(D.at, A2, B2);
        if (dd < bd) { bd = dd; best = [A2, B2]; } }
      var tl = Math.hypot(best[1][0] - best[0][0], best[1][1] - best[0][1]) || 1, t = [(best[1][0] - best[0][0]) / tl, (best[1][1] - best[0][1]) / tl];
      var hw = D.w / 2, Q = [[-hw, -DOOR_DEPTH], [hw, -DOOR_DEPTH], [hw, DOOR_DEPTH], [-hw, DOOR_DEPTH]].map(function (u) {
        return [D.at[0] + t[0] * u[0] - t[1] * u[1], D.at[1] + t[1] * u[0] + t[0] * u[1]]; });
      if (KH().overlaps(F, Q, EPS)) return 'the piece blocks the door to ' + D.to;
    }
    /* the interior's partitions and stairs (not the floor slab under the room, nor the one over it) */
    for (var j = 0; j < IX.prims.length; j++) { var p = IX.prims[j]; if (p.k !== 'box') continue;
      var y0 = p.p[1] - room.y, y1 = y0 + p.s[1];
      if (y1 <= S[0] + EPS || y0 >= S[1] - EPS || y1 <= EPS || y0 >= room.h - EPS) continue;
      if (KH().overlaps(F, boxRect(p), EPS)) return 'the piece runs into the house\'s stair or a partition'; }
    /* every other piece whose height it shares */
    var others = list(reg, rec.house);
    for (var o = 0; o < others.length; o++) { var X = others[o]; if (X.id === self || X.level !== rec.level || X.id === rec.on) continue;
      var xp = ctx.piece(X.piece);
      if ((xp.anchor === 'surface') !== (piece.anchor === 'surface') || flat(xp) !== flat(piece)) continue;
      if (xp.anchor === 'surface' && X.on !== rec.on) continue;
      var xs = span(xp, room, X.on ? get(reg, X.on) : null, X.on ? ctx.piece(get(reg, X.on).piece) : null);
      if (xs[1] <= S[0] + EPS || xs[0] >= S[1] - EPS) continue;
      if (KH().overlaps(F, rect(xp, X.at), EPS)) return 'the piece runs into ' + X.id + ' (' + X.piece + ')'; }
    rec.room = room.id;
    return null;
  }

  /* ---------------------------------------------------------------- goods and labour (KOHOUSE's) */
  function owed(reg, id, ctx) {
    var R = get(reg, id); if (!R || R.stage === 'placed') return {};
    var B = ctx.piece(R.piece).bill, out = {};
    for (var g in B) { var d = B[g] - (R.delivered[g] || 0); if (d > 0) out[g] = d; }
    return out;
  }
  function progress(reg, id, ctx) {
    var R = get(reg, id); if (!R || R.stage === 'placed') return null;
    var piece = ctx.piece(R.piece);
    return { work: R.work || 0, need: piece.work_h, share: KH().share(piece.bill, R.delivered) };
  }
  function newId(reg, house, at, day) {
    table(reg);
    for (var n = 0; n < 1000; n++) {
      var id = 'pf-' + KRAND.hash(reg.seedId, KRAND.hash(String(house).length, Math.floor(at.x * 10), Math.floor(at.z * 10)), day == null ? 0 : day, n).toString(36);
      if (!get(reg, id) && !reg.furnitureGone[id]) return id;
    }
    throw new Error('KOFURN.newId: no free id');
  }
  function store(x, name, by) {
    if (!x || (x.kind !== 'inventory' && x.kind !== 'store') || typeof x.id !== 'string' || !x.id) return name + ' is {kind: inventory|store, id}';
    if (x.kind === 'inventory' && x.id !== by) return 'a character carries a piece in their own inventory (' + name + '.id = by)';
    return null;
  }
  var carries = function (reg, id) { var F = table(reg); for (var k in F) if (F[k].on === id) return k; return null; };

  /* ---------------------------------------------------------------- the ops */
  function apply(reg, op, ctx) {
    if (!op || OPS.indexOf(op.op) < 0) {
      /* a house op that would pull the room out from under its furniture is refused */
      if (op && (op.op === 'HOUSE_REMOVE' || op.op === 'HOUSE_EDIT') && list(reg, op.id).length) {
        if (op.op === 'HOUSE_REMOVE') return refuse('HOUSE_REMOVE: take the furniture out of ' + op.id + ' first');
        var H0 = KH().get(reg, op.id);
        if (H0 && op.edit) { var P0 = ctx.pack(H0.kit, H0.menu), E1 = H0.edits.concat([op.edit]);
          if (DLx().apply(P0, E1).stale.length === 0 && JSON.stringify(interiorOf(P0, E1)) !== JSON.stringify(interiorOf(P0, H0.edits)))
            return refuse('HOUSE_EDIT: the edit moves the rooms of ' + op.id + ', which has furniture'); }
      }
      return KH().apply(reg, op, ctx);
    }
    table(reg);
    if (!(typeof op.id === 'string' && ID.test(op.id))) return refuse(op.op + ': ' + op.id + ' is not a furniture id (pf-...)');
    if (op.day != null && !(fin(op.day) && op.day === Math.floor(op.day) && op.day >= 0)) return refuse('op: day must be a whole world day');
    var R = get(reg, op.id), next, why;
    if (op.op === 'FURN_PLACE' || op.op === 'FURN_BUILD') {
      if (R) return refuse(op.op + ': ' + op.id + ' exists');
      if (reg.furnitureGone[op.id]) return refuse(op.op + ': ' + op.id + ' was removed; ids are never reused');
      if (typeof op.by !== 'string' || !op.by) return refuse(op.op + ': a character (by) does it');
      next = { id: op.id, house: op.house, piece: op.piece, level: op.level, at: copy(op.at), by: op.by, day: op.day == null ? null : op.day };
      if (op.on != null) next.on = op.on;
      if (op.op === 'FURN_PLACE') {
        why = store(op.from, 'from', op.by); if (why) return refuse('FURN_PLACE: ' + why);
        if (ctx.has && !ctx.has(op.from, op.piece, op.by)) return refuse('FURN_PLACE: ' + op.from.kind + ' ' + op.from.id + ' holds no ' + op.piece);
        next.from = copy(op.from); next.stage = 'placed';
      } else { next.stage = 'planned'; next.delivered = {}; next.work = 0; }
      why = fit(reg, next, ctx, null); if (why) return refuse(op.op + ': ' + why);
      reg.furniture[op.id] = next;
      reg.log.push(copy(op));
      return { ok: true };
    }
    if (!R) return refuse(op.op + ': no furniture ' + op.id);
    next = copy(R);
    var piece = ctx.piece(R.piece);
    if (op.op === 'FURN_DELIVER') {
      if (R.stage === 'placed' || R.stage === 'built') return refuse('FURN_DELIVER: ' + op.id + ' is ' + R.stage);
      var goods = op.goods, keys = goods && typeof goods === 'object' ? Object.keys(goods).sort() : [];
      if (!keys.length) return refuse('FURN_DELIVER: goods is {good: kg}');
      for (var i = 0; i < keys.length; i++) if (!(fin(goods[keys[i]]) && goods[keys[i]] > 0)) return refuse('FURN_DELIVER: ' + keys[i] + ' must be a positive mass in kg');
      for (var j = 0; j < keys.length; j++) next.delivered[keys[j]] = (next.delivered[keys[j]] || 0) + goods[keys[j]];
      if (next.stage === 'planned') next.stage = 'building';
    } else if (op.op === 'FURN_WORK') {
      if (R.stage === 'placed' || R.stage === 'built') return refuse('FURN_WORK: ' + op.id + ' is ' + R.stage);
      why = KH().crewWork(next, op, piece.bill, 'FURN_WORK', piece.work_h); if (why) return refuse(why);
    } else if (op.op === 'FURN_FINISH') {
      if (R.stage === 'placed' || R.stage === 'built') return refuse('FURN_FINISH: ' + op.id + ' is ' + R.stage);
      var left = owed(reg, op.id, ctx), miss = Object.keys(left).sort();
      if (miss.length) return refuse('FURN_FINISH: still owed ' + miss.map(function (q) { return q + ' ' + Math.ceil(left[q]) + ' kg'; }).join(', '));
      if ((R.work || 0) < piece.work_h - 1e-6) return refuse('FURN_FINISH: work ' + fmt(R.work || 0) + ' of ' + fmt(piece.work_h) + ' h done');
      next.stage = 'built';
    } else if (op.op === 'FURN_MOVE') {
      if (!standing(R)) return refuse('FURN_MOVE: ' + op.id + ' is ' + R.stage + ': move a piece once it stands');
      if (typeof op.by !== 'string' || !op.by) return refuse('FURN_MOVE: a character (by) does it');
      var c1 = carries(reg, op.id); if (c1) return refuse('FURN_MOVE: ' + c1 + ' stands on ' + op.id);
      next.at = copy(op.at); if (op.level != null) next.level = op.level;
      if (op.on != null) next.on = op.on; else delete next.on;
      why = fit(reg, next, ctx, op.id); if (why) return refuse('FURN_MOVE: ' + why);
    } else if (op.op === 'FURN_TAKE') {
      if (!standing(R)) return refuse('FURN_TAKE: ' + op.id + ' is ' + R.stage + ': give up a piece not built with FURN_REMOVE');
      if (typeof op.by !== 'string' || !op.by) return refuse('FURN_TAKE: a character (by) does it');
      why = store(op.to, 'to', op.by); if (why) return refuse('FURN_TAKE: ' + why);
      var c2 = carries(reg, op.id); if (c2) return refuse('FURN_TAKE: ' + c2 + ' stands on ' + op.id);
      delete reg.furniture[op.id]; reg.furnitureGone[op.id] = true; reg.log.push(copy(op));
      return { ok: true };
    } else {
      if (standing(R)) return refuse('FURN_REMOVE: ' + op.id + ' is ' + R.stage + ': take it up with FURN_TAKE');
      delete reg.furniture[op.id]; reg.furnitureGone[op.id] = true; reg.log.push(copy(op));
      return { ok: true };
    }
    reg.furniture[op.id] = next;
    reg.log.push(copy(op));
    return { ok: true };
  }
  function fold(sv, ctx) {
    var reg = KOUTPOST.create({ world: sv.world, player: sv.player, map: sv.map, seed: sv.seedId }), errors = [];
    if (sv.seed != null) { errors.push('save: a player save has no seed'); return { reg: reg, errors: errors }; }
    table(reg);
    var c2 = Object.assign({}, ctx); delete c2.has;
    var O = sv.ops || [];
    for (var j = 0; j < O.length; j++) { var r = apply(reg, O[j], c2); if (!r.ok) { errors.push('op ' + j + ': ' + r.why); break; } }
    return { reg: reg, errors: errors };
  }

  return { OPS: OPS, STAGES: STAGES, apply: apply, fold: fold, newId: newId, get: get, list: list, owed: owed, progress: progress,
    fit: fit, rect: rect, inPoly: inPoly };
})();
if (typeof module !== 'undefined') module.exports = KOFURN;
