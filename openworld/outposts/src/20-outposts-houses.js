// ================================================================= OPEN WORLD — the player's houses (KOHOUSE; P8)
// [G data] core/modhouse/PROPOSALS.md P8: the player settlement builder on records. A house the player builds in one of
// their settlements is a record in the same operation log as the settlements (KOUTPOST): which kit, which house of the
// kit's menu (a draw-list pack, core/modhouse/70-modhouse-drawlist.js), where, the player's edits as deltas by slot id,
// and what has been delivered. Its rules are plain functions; nothing is drawn here. Godot's twin is
// godot/krator/modhouse/kmod_builder.gd (the same ops, the same refusals: godot/tests/kmod_builder_test.gd replays
// godot/data/modhouse/builder.expect.json, written by openworld/outposts/tests/test-outposts-houses.js).
//
//   KOHOUSE.apply(reg, op, ctx)    -> {ok, why}: a house op here, any other op to KOUTPOST.apply; a refused op changes nothing
//   KOHOUSE.fold(save, ctx)        -> {reg, errors}: the player's save folded, settlements and houses in one log
//   KOHOUSE.newId(reg, outpost, at, day) -> 'ph-' + base36 of KRAND.hash: stable, never reused
//   KOHOUSE.list(reg, outpost) / get(reg, id)
//   KOHOUSE.bill(pack, edits)      -> {good: kg}: the house's goods as built (the base's plus each edit's delta)
//   KOHOUSE.owed(reg, id, ctx)     -> {good: kg} still to deliver; {} when the house can be finished
//   KOHOUSE.footprint(rec)         -> the lot's four corners in world metres
//   ctx.pack(kit, menu)            -> the house's draw-list pack (the page or Godot loads godot/data/modhouse/<kit>.json)
//
// The ops (each with day: a whole world day; at: {x, z, ry} in world metres, the lot's centre and its turn):
//   HOUSE_ADD     {id, outpost, kit, menu, at}    a planned house: in a live settlement, inside its claim, clear of the
//                                                 settlement's other houses
//   HOUSE_EDIT    {id, edit}                      {slot, part} | {group, part} | {style, value}: only what the pack
//                                                 records as allowed and composable (DL.apply's refusals)
//   HOUSE_REROLL  {id, menu}                      another house of the same kit and wealth ("pick a house"), while planned;
//                                                 the edits go with the old house
//   HOUSE_DELIVER {id, goods: {good: kg}}         goods brought to the site (a planned house starts building)
//   HOUSE_FINISH  {id}                            built, only when every good of the bill is delivered (CARGO.md: no
//                                                 house without its goods)
//   HOUSE_REMOVE  {id}                            the id is never reused
var KOHOUSE = (function () {
  'use strict';
  var OPS = ['HOUSE_ADD', 'HOUSE_EDIT', 'HOUSE_REROLL', 'HOUSE_DELIVER', 'HOUSE_FINISH', 'HOUSE_REMOVE'];
  var ID = /^ph-[a-z0-9]+$/;
  var STAGES = ['planned', 'building', 'built'];
  var KO = function () { if (typeof KOUTPOST === 'undefined') throw new Error('KOHOUSE: openworld/outposts/src/10-outposts-registry.js is not loaded'); return KOUTPOST; };
  var DLx = function () {
    var K = typeof KMODHOUSE !== 'undefined' ? KMODHOUSE : null;
    if (!K || !K.drawlist) throw new Error('KOHOUSE: core/modhouse/70-modhouse-drawlist.js is not loaded');
    return K.drawlist;
  };
  var copy = function (o) { return o == null ? o : JSON.parse(JSON.stringify(o)); };
  var fin = function (v) { return typeof v === 'number' && isFinite(v); };
  var refuse = function (why) { return { ok: false, why: why }; };
  function houses(reg) { if (!reg.houses) reg.houses = {}; if (!reg.housesGone) reg.housesGone = {}; return reg.houses; }
  function get(reg, id) { var H = houses(reg); return Object.prototype.hasOwnProperty.call(H, id) ? H[id] : null; }
  function list(reg, outpost) { var H = houses(reg), out = []; for (var k in H) if (outpost == null || H[k].outpost === outpost) out.push(H[k]);
    return out.sort(function (a, b) { return a.id < b.id ? -1 : a.id > b.id ? 1 : 0; }); }

  /* ---------------------------------------------------------------- geometry: the lot as a turned rectangle */
  function footprint(rec) {
    var c = Math.cos(rec.at.ry || 0), s = Math.sin(rec.at.ry || 0), hw = rec.lot.w / 2, hd = rec.lot.d / 2, out = [];
    /* Basis(UP, ry): local (u, v) goes to (u c + v s, -u s + v c), as the frames of the pages and Godot turn */
    [[-hw, -hd], [hw, -hd], [hw, hd], [-hw, hd]].forEach(function (q) { out.push([rec.at.x + q[0] * c + q[1] * s, rec.at.z - q[0] * s + q[1] * c]); });
    return out;
  }
  function axesOf(P) { var out = []; for (var i = 0; i < 2; i++) { var a = P[i], b = P[i + 1], dx = b[0] - a[0], dz = b[1] - a[1], L = Math.hypot(dx, dz); out.push([-dz / L, dx / L]); } return out; }
  /* two convex quads overlap by more than eps metres (the separating axis test; touching lots are allowed) */
  function overlaps(A, B, eps) {
    var ax = axesOf(A).concat(axesOf(B));
    for (var i = 0; i < ax.length; i++) {
      var n = ax[i], a0 = Infinity, a1 = -Infinity, b0 = Infinity, b1 = -Infinity;
      A.forEach(function (p) { var d = p[0] * n[0] + p[1] * n[1]; a0 = Math.min(a0, d); a1 = Math.max(a1, d); });
      B.forEach(function (p) { var d = p[0] * n[0] + p[1] * n[1]; b0 = Math.min(b0, d); b1 = Math.max(b1, d); });
      if (a1 <= b0 + eps || b1 <= a0 + eps) return false;
    }
    return true;
  }

  /* ---------------------------------------------------------------- the bill */
  function bill(P, edits) {
    var out = copy(P.bill.kg), r = DLx().apply(P, edits || []), stale = {}, last = {};
    r.stale.forEach(function (e) { stale[JSON.stringify(e)] = 1; });
    (edits || []).forEach(function (e) { if (stale[JSON.stringify(e)]) return; last[e.style != null ? 'style:' + e.style : (e.group != null ? e.group : e.slot)] = e; });
    Object.keys(last).forEach(function (id) {
      var e = last[id], A = e.style != null ? ((P.styleAlts || {})[e.style] || {})[e.value] : ((P.alts[id] || {})[e.part]);
      if (A && A.bill) for (var g in A.bill) out[g] = (out[g] || 0) + A.bill[g];
    });
    for (var g in out) if (out[g] <= 0) delete out[g];
    return out;
  }
  function owed(reg, id, ctx) {
    var H = get(reg, id); if (!H) return null;
    var P = ctx.pack(H.kit, H.menu), B = bill(P, H.edits), out = {};
    for (var g in B) { var d = B[g] - (H.delivered[g] || 0); if (d > 0) out[g] = d; }
    return out;
  }

  /* ---------------------------------------------------------------- ids */
  function newId(reg, outpost, at, day) {
    houses(reg);
    for (var n = 0; n < 1000; n++) {
      var id = 'ph-' + KRAND.hash(reg.seedId, KRAND.hash(String(outpost).length, Math.floor(at.x), Math.floor(at.z)), day == null ? 0 : day, n).toString(36);
      if (!get(reg, id) && !reg.housesGone[id]) return id;
    }
    throw new Error('KOHOUSE.newId: no free id');
  }

  /* ---------------------------------------------------------------- the ops */
  function placeOk(reg, rec, self) {
    var o = KO().get(reg, rec.outpost);
    if (!o) return 'no player settlement ' + rec.outpost;
    if (!KO().LIVE[o.state]) return rec.outpost + ' is ' + o.state + ': build only in a live settlement';
    var F = footprint(rec);
    for (var i = 0; i < 4; i++) if (Math.hypot(F[i][0] - o.place.x, F[i][1] - o.place.z) > o.place.r + 1e-9) return 'the lot leaves the settlement\'s claim (' + o.place.r + ' m)';
    var others = list(reg, rec.outpost);
    for (var j = 0; j < others.length; j++) { if (others[j].id === self) continue;
      if (overlaps(F, footprint(others[j]), 1e-6)) return 'the lot overlaps ' + others[j].id; }
    return null;
  }
  function apply(reg, op, ctx) {
    if (!op || OPS.indexOf(op.op) < 0) {
      var r0 = KO().apply(reg, op);
      return r0;
    }
    houses(reg);
    if (!(typeof op.id === 'string' && ID.test(op.id))) return refuse(op.op + ': ' + op.id + ' is not a house id (ph-...)');
    if (op.day != null && !(fin(op.day) && op.day === Math.floor(op.day) && op.day >= 0)) return refuse('op: day must be a whole world day');
    var H = get(reg, op.id), P, next;
    if (op.op === 'HOUSE_ADD') {
      if (H) return refuse('HOUSE_ADD: ' + op.id + ' exists');
      if (reg.housesGone[op.id]) return refuse('HOUSE_ADD: ' + op.id + ' was removed; ids are never reused');
      if (!op.at || !fin(op.at.x) || !fin(op.at.z) || (op.at.ry != null && !fin(op.at.ry))) return refuse('HOUSE_ADD: at must be {x, z, ry} in world metres');
      P = ctx.pack(op.kit, op.menu);
      if (!P) return refuse('HOUSE_ADD: no house ' + op.menu + ' in kit ' + op.kit);
      next = { id: op.id, outpost: op.outpost, kit: op.kit, menu: op.menu, wealth: P.wealth, at: { x: op.at.x, z: op.at.z, ry: op.at.ry || 0 },
        lot: { w: P.lot.w, d: P.lot.d }, edits: [], stage: 'planned', delivered: {}, day: op.day == null ? null : op.day };
      var why = placeOk(reg, next, null);
      if (why) return refuse('HOUSE_ADD: ' + why);
      reg.houses[op.id] = next;
    } else {
      if (!H) return refuse(op.op + ': no house ' + op.id);
      P = ctx.pack(H.kit, H.menu);
      if (!P) return refuse(op.op + ': the pack for ' + H.kit + ' ' + H.menu + ' is not loaded');
      next = copy(H);
      if (op.op === 'HOUSE_EDIT') {
        var e = op.edit;
        if (!e || typeof e !== 'object' || (e.slot == null && e.group == null && e.style == null)) return refuse('HOUSE_EDIT: edit is {slot, part}, {group, part} or {style, value}');
        var r = DLx().apply(P, H.edits.concat([e]));
        if (r.stale.length) return refuse('HOUSE_EDIT: ' + JSON.stringify(r.stale[r.stale.length - 1]) + ' is not allowed on this house as it stands');
        next.edits.push(copy(e));
        /* a built house the edit asks more of goes back to building until the rest is delivered */
        if (next.stage === 'built') { var B = bill(P, next.edits); for (var g in B) if (B[g] > (next.delivered[g] || 0) + 1e-9) { next.stage = 'building'; break; } }
      } else if (op.op === 'HOUSE_REROLL') {
        if (H.stage !== 'planned') return refuse('HOUSE_REROLL: ' + op.id + ' is ' + H.stage + ': only a planned house is rerolled');
        var Q = ctx.pack(H.kit, op.menu);
        if (!Q) return refuse('HOUSE_REROLL: no house ' + op.menu + ' in kit ' + H.kit);
        if (Q.wealth !== H.wealth) return refuse('HOUSE_REROLL: ' + op.menu + ' is ' + Q.wealth + ', the house is ' + H.wealth);
        next.menu = op.menu; next.lot = { w: Q.lot.w, d: Q.lot.d }; next.edits = [];
        var why2 = placeOk(reg, next, H.id);
        if (why2) return refuse('HOUSE_REROLL: ' + why2);
      } else if (op.op === 'HOUSE_DELIVER') {
        if (!op.goods || typeof op.goods !== 'object' || !Object.keys(op.goods).length) return refuse('HOUSE_DELIVER: goods is {good: kg}');
        for (var k in op.goods) if (!(fin(op.goods[k]) && op.goods[k] > 0)) return refuse('HOUSE_DELIVER: ' + k + ' must be a positive mass in kg');
        for (var k2 in op.goods) next.delivered[k2] = (next.delivered[k2] || 0) + op.goods[k2];
        if (next.stage === 'planned') next.stage = 'building';
      } else if (op.op === 'HOUSE_FINISH') {
        if (H.stage === 'built') return refuse('HOUSE_FINISH: ' + op.id + ' is built');
        var left = owed(reg, op.id, ctx), miss = Object.keys(left).sort();
        if (miss.length) return refuse('HOUSE_FINISH: still owed ' + miss.map(function (q) { return q + ' ' + Math.ceil(left[q]) + ' kg'; }).join(', '));
        next.stage = 'built';
      } else {
        delete reg.houses[op.id]; reg.housesGone[op.id] = true;
        reg.log.push(copy(op));
        return { ok: true };
      }
      reg.houses[op.id] = next;
    }
    reg.log.push(copy(op));
    return { ok: true };
  }
  function fold(sv, ctx) {
    var reg = KO().create({ world: sv.world, player: sv.player, map: sv.map, seed: sv.seedId }), errors = [];
    if (sv.seed != null) { errors.push('save: a player save has no seed'); return { reg: reg, errors: errors }; }
    houses(reg);
    var O = sv.ops || [];
    for (var j = 0; j < O.length; j++) { var r = apply(reg, O[j], ctx); if (!r.ok) { errors.push('op ' + j + ': ' + r.why); break; } }
    return { reg: reg, errors: errors };
  }

  return { OPS: OPS, STAGES: STAGES, apply: apply, fold: fold, newId: newId, get: get, list: list, bill: bill, owed: owed,
    footprint: footprint, overlaps: overlaps };
})();
if (typeof module !== 'undefined') module.exports = KOHOUSE;
