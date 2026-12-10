/* ============================== 5g. THE HEXAGONAL GRID: WHAT STANDS ON A LOT ============================== */
/* [G data] The laying half of KCITY.hex (38-city-hex.js): which kit piece stands on which lot, by the grammar of its
   comb. Plain records keyed by stable ids, no THREE, no DOM, no draws. Every choice is seeded from a hash of
   (world, the ward's cell, the comb, the lot's slot, a salt), never from how many draws came before: a ward filled
   alone holds what it holds in the whole city.

     KCITY.hex.infill(S, o) -> F     the fill of a plan's lots (format 'krator-hex-fill')
       o  {world (the seed), wards ([ward ids]: default every ward), grammars ({name: G}), grammarOf (function (ward,
           comb, S) -> a grammar's name; default 'comb'), faceOf (function (ward, comb, kind, S) -> [x, z] or null:
           a point a comb's flower or big piece is to face; it takes the turn of those its kind allows (a flower's odd
           twelfths, a big piece's sixths) whose front points nearest it, in place of the seed's)}
          rowGrammarOf (function (ward, strip, S) -> a grammar's name, or null to leave the strip open; default: every
          strip open): a strip's lots (S.rows, a plan made with lots: true) filled one piece a lot, kind 'row', turned
          as the row record is (to the water or the Way that cut its comb)
       G  a grammar: what a comb of 37 lots holds
          {big:     P or null. One piece on the comb's middle nineteen lots (slots 0 to 18), when the comb kept them all
           blocks:  [[P or null, weight]]. Up to three pieces of seven lots each (kind 'block'), on alternate corners of
                    the second ring: a trefoil round the middle lot. Drawn a corner; laid before the quota
           flower:  [[P or null, weight]]. One piece on the middle seven (slots 0 to 6), when the comb kept them all and
                    no big piece took them; it stands turned 30 degrees from the lots, as a comb is
           court:   [[P or null, weight]]. The centre lot otherwise (null: an open court)
           quota:   [{piece: P, n, ring: 'rim' | 'inner' | 'any'}]. Placed first, on lots drawn by the seed: a comb's
                    bakehouse, its shrine
           rim:     [[P or null, weight]]. Every other lot on the comb's edge (it fronts a street); null leaves a yard
           inner:   [[P or null, weight]]. Every other lot inside
           row:     [[P or null, weight]]. A strip's lot that faces a corridor (a quay, a Way's frontage)
           back:    [[P or null, weight]]. A strip's lot that faces none}
       P  a piece: {key, v (a variant, or a list to draw from), use, people, jobs, o (passed to the builder)}
       F  {format, version, plan (S.id), world, sites, yards, combs, strips, count}
          site  {id, ward, comb, lot (the lot it stands on, or its middle lot), lots (every lot it takes), kind ('lot' |
                'flower' | 'block' | 'big' | 'row'), key, v, use, x, z, ry, people, jobs, o}; a row's site has comb
                null and strip its strip's id
          yard  a lot id left open
          comb  {id, ward, grammar, sites, yards, people, jobs}
       A site's ry faces out, as a lot's does: its front looks along [sin ry, cos ry]. A lot's piece turns by sixths so
       its hexagon lies on the lot's; one on the edge faces the street, one inside faces the court.
     KCITY.hex.fillCheck(S, F, o) -> [errors]   the rules, as plain functions on the records: no lot taken twice, every
       site on lots of its own comb, a piece no wider than its ground (a lot: the lot pitch less the lane; a flower:
       FLOWER; a big piece: BIG), a flower and a big piece only on a middle kept whole, a rim piece fronting out
     KCITY.hex.FLOWER (30 m), KCITY.hex.BIG ([30, 54] m): the widest a flower's piece and a big piece may be declared */
(function (root) {
  'use strict';
  var K = root.KCITY, H = K && K.hex;
  if (!H) throw new Error('39-city-hex-infill.js needs 38-city-hex.js (KCITY.hex)');
  var R = root.KRAND;
  if (!R && typeof require === 'function') { try { require('../../rand/08-core-rand.js'); R = root.KRAND || (typeof globalThis !== 'undefined' ? globalThis.KRAND : null); } catch (e) { R = null; } }
  if (!R) throw new Error('39-city-hex-infill.js needs core/rand (KRAND)');
  var PI = Math.PI, dflt = function (x, d) { return x == null ? d : x; };
  var r3 = function (v) { var w = Math.round(v * 1000) / 1000; return w === 0 ? 0 : w; };
  H.FLOWER = 30; H.BIG = [30, 54];
  var SALT = { grammar: 11, flower: 12, court: 13, quota: 14, lot: 15, v: 16, turn: 17, block: 18, row: 19 };

  /* a weighted draw from [[value, weight]] by a unit number */
  function pick(list, u) {
    if (!list || !list.length) return null;
    var t = 0, i; for (i = 0; i < list.length; i++) t += list[i][1];
    var x = u * t; for (i = 0; i < list.length; i++) { x -= list[i][1]; if (x < 0) return list[i][0]; }
    return list[list.length - 1][0];
  }
  /* the sixth a direction lies nearest: a front along [sin ry, cos ry] with ry a multiple of 60 degrees */
  function sixth(dx, dz) { return Math.round(Math.atan2(dx, dz) / (PI / 3)) * (PI / 3); }
  /* the numbers in a record's id ('fu:c.0.3.n1.0' -> [0, 3, -1, 0]): its cell and its index, what its seed is hashed from */
  function idNums(id) {
    var f = String(id).split(':').pop().split('.').slice(1), out = [];
    for (var i = 0; i < f.length; i++) { var t = f[i], v = t.charAt(0) === 'n' ? -(+t.slice(1)) : +t; if (v === v) out.push(v); }
    return out;
  }
  var SECT = {}; H.GATES.concat(H.AXES).forEach(function (q, i) { SECT[q.id] = i; });

  H.infill = function (S, o) {
    o = o || {};
    if (!S || S.format !== 'krator-hex') throw new Error('KCITY.hex.infill: not a krator-hex plan');
    if (!S.lots || !S.lots.length) throw new Error('KCITY.hex.infill: the plan has no lot records (lots: false)');
    var world = dflt(o.world, 1) >>> 0, G = o.grammars || {};
    var want = null, i;
    if (o.wards) { want = {}; for (i = 0; i < o.wards.length; i++) want[o.wards[i]] = 1; }
    var wardBy = {}; for (i = 0; i < S.wards.length; i++) wardBy[S.wards[i].id] = S.wards[i];
    var groupBy = {}, order = [];
    for (i = 0; i < S.combs.length; i++) { groupBy[S.combs[i].id] = { rec: S.combs[i], lots: [] }; order.push(S.combs[i].id); }
    for (i = 0; i < S.lots.length; i++) { var g0 = groupBy[S.lots[i].comb]; if (g0) g0.lots.push(S.lots[i]); }

    var F = { format: 'krator-hex-fill', version: 1, plan: S.id, world: world, sites: [], yards: [], combs: [], strips: [], count: {} };
    var uses = {}, keys = {};
    for (var oi = 0; oi < order.length; oi++) {
      var gr = groupBy[order[oi]], C = gr.rec, W = wardBy[C.ward];
      if (!W || (want && !want[W.id]) || !gr.lots.length) continue;
      var name = o.grammarOf ? o.grammarOf(W, C, S) : 'comb', g = G[name];
      if (!g) throw new Error('KCITY.hex.infill: no grammar ' + name + ' (comb ' + C.id + ')');
      /* the comb's seed: the world, then its ward's part and sector and the numbers of its own id (the cell, the comb) */
      var seed = R.hash.apply(null, [world, W.part === 'close' ? 1 : 2, dflt(SECT[W.sector], 0)].concat(idNums(C.id)));
      var u = function (salt, slot) { return R.unit(R.hash(seed, salt, slot)); };
      var bySlot = {}, lots = gr.lots, taken = {}, cc = C.c, summary = { id: C.id, ward: W.id, grammar: name, sites: 0, yards: 0, people: 0, jobs: 0 };
      for (i = 0; i < lots.length; i++) bySlot[lots[i].slot] = lots[i];
      var has = function (n) { for (var s = 0; s < n; s++) if (!bySlot[s]) return false; return true; };
      var put = function (P, kind, lot, own, ry) {
        var v = P.v == null ? 0 : (P.v instanceof Array ? P.v[Math.floor(u(SALT.v, lot.slot) * P.v.length)] : P.v);
        var x = lot.x, z = lot.z;
        if (kind === 'flower' || kind === 'big') { x = cc[0]; z = cc[1]; }
        var st = { id: lot.id + ':s', ward: W.id, comb: C.id, lot: lot.id, lots: own.map(function (l) { return l.id; }), kind: kind, key: P.key, v: v,
          use: P.use || 'dwelling', x: r3(x), z: r3(z), ry: r3(ry), people: dflt(P.people, 0), jobs: dflt(P.jobs, 0) };
        if (P.o) st.o = P.o;
        for (var j = 0; j < own.length; j++) taken[own[j].slot] = 1;
        F.sites.push(st); summary.sites++; summary.people += st.people; summary.jobs += st.jobs;
        uses[st.use] = (uses[st.use] || 0) + 1; keys[st.key] = (keys[st.key] || 0) + 1;
      };
      var mid = function (n) { var a = []; for (var s = 0; s < n; s++) a.push(bySlot[s]); return a; };
      /* the middle: a big piece on nineteen lots, or a flower on seven, or the court. Its turn is the seed's, or the one
         facing o.faceOf's point */
      var midTurn = function (kind, base) {
        var pt = o.faceOf ? o.faceOf(W, C, kind, S) : null;
        if (!pt) return base + Math.floor(u(SALT.turn, 0) * 6) * PI / 3;
        var k = Math.round((Math.atan2(pt[0] - cc[0], pt[1] - cc[1]) - base) / (PI / 3));
        return base + (((k % 6) + 6) % 6) * PI / 3;
      };
      if (g.big && has(19)) put(g.big, 'big', bySlot[0], mid(19), midTurn('big', 0));
      else {
        var fl = g.flower && has(7) ? pick(g.flower, u(SALT.flower, 0)) : null;
        if (fl) put(fl, 'flower', bySlot[0], mid(7), midTurn('flower', PI / 6));
        else if (bySlot[0]) { var ct = pick(g.court, u(SALT.court, 0)); if (ct) put(ct, 'lot', bySlot[0], [bySlot[0]], Math.floor(u(SALT.turn, 0) * 6) * PI / 3); else taken[0] = 2; }
      }
      /* the blocks: up to three pieces of seven lots each, on alternate corners of the second ring (a trefoil round the
         court; a comb of 37 lots holds no more than three such flowers beside its middle lot). The seed picks which
         three corners; a corner whose seven lots are not all there and free is left to the single lots */
      if (g.blocks && !(g.big && has(19))) {
        var pitch = S.lot, corners = [], bi;
        for (i = 0; i < lots.length; i++) { var cl = lots[i], cd = Math.hypot(cl.x - cc[0], cl.z - cc[1]);
          if (Math.abs(cd - 2 * pitch) < 0.05) corners.push([Math.atan2(cl.z - cc[1], cl.x - cc[0]), cl]); }
        corners.sort(function (a, b) { return a[0] - b[0]; });
        var par = u(SALT.block, 0) < 0.5 ? 0 : 1;
        for (bi = 0; bi < corners.length; bi++) {
          var ang = Math.round((corners[bi][0] + PI) / (PI / 3) - 0.5);
          if ((((ang % 2) + 2) % 2) !== par) continue;
          var bc = corners[bi][1], own = [bc], okb = !taken[bc.slot];
          for (i = 0; i < lots.length; i++) { var nl = lots[i]; if (nl === bc) continue;
            if (Math.hypot(nl.x - bc.x, nl.z - bc.z) < pitch + 0.05) { own.push(nl); if (taken[nl.slot]) okb = false; } }
          if (!okb || own.length !== 7) continue;
          var bp = pick(g.blocks, u(SALT.block, bc.slot));
          if (bp) put(bp, 'block', bc, own, PI / 6 + Math.floor(u(SALT.turn, bc.slot) * 6) * PI / 3);
        }
      }
      /* how a lot's piece turns: on the edge it faces out to the street, inside it faces the court */
      var turn = function (lot) {
        var dx = lot.x - cc[0], dz = lot.z - cc[1];
        if (Math.abs(dx) + Math.abs(dz) < 1e-6) return 0;
        return lot.rim ? sixth(dx, dz) : sixth(-dx, -dz);
      };
      /* the quota first: each takes the free lot of its ring the seed ranks first */
      var q = g.quota || [];
      for (var qi = 0; qi < q.length; qi++) {
        var free = [];
        for (i = 0; i < lots.length; i++) { var L = lots[i]; if (taken[L.slot]) continue;
          if (q[qi].ring === 'rim' ? !L.rim : q[qi].ring === 'inner' ? L.rim : false) continue;
          free.push([R.hash(seed, SALT.quota, qi, L.slot), L]); }
        free.sort(function (a, b) { return a[0] - b[0] || a[1].slot - b[1].slot; });
        for (var n = 0; n < q[qi].n && n < free.length; n++) put(q[qi].piece, 'lot', free[n][1], [free[n][1]], turn(free[n][1]));
      }
      /* then every other lot, by its own draw */
      for (i = 0; i < lots.length; i++) { var lt = lots[i]; if (taken[lt.slot]) { if (taken[lt.slot] === 2) { F.yards.push(lt.id); summary.yards++; } continue; }
        var P = pick(lt.rim ? (g.rim || g.inner) : (g.inner || g.rim), u(SALT.lot, lt.slot));
        if (P) put(P, 'lot', lt, [lt], turn(lt)); else { F.yards.push(lt.id); summary.yards++; } }
      F.combs.push(summary);
    }
    /* the strips: a piece a row lot, by the strip's grammar, turned as its row is */
    if (o.rowGrammarOf && S.rows) {
      var rowsOf = {}; for (i = 0; i < S.rows.length; i++) (rowsOf[S.rows[i].strip] || (rowsOf[S.rows[i].strip] = [])).push(S.rows[i]);
      for (var si = 0; si < S.strips.length; si++) {
        var SP = S.strips[si], SW = wardBy[SP.ward], rl = rowsOf[SP.id];
        if (!SW || (want && !want[SW.id]) || !rl) continue;
        var rname = o.rowGrammarOf(SW, SP, S);
        if (rname == null) continue;
        var rg = G[rname];
        if (!rg) throw new Error('KCITY.hex.infill: no grammar ' + rname + ' (strip ' + SP.id + ')');
        var rseed = R.hash.apply(null, [world, SW.part === 'close' ? 1 : 2, dflt(SECT[SW.sector], 0), SALT.row].concat(idNums(SP.id)));
        var ru = function (salt, slot) { return R.unit(R.hash(rseed, salt, slot)); };
        var rs = { id: SP.id, ward: SW.id, grammar: rname, sites: 0, yards: 0, people: 0, jobs: 0 };
        for (var ri = 0; ri < rl.length; ri++) {
          var row = rl[ri], RP = pick(row.on ? (rg.row || rg.back) : (rg.back || rg.row), ru(SALT.lot, row.slot));
          if (!RP) { F.yards.push(row.id); rs.yards++; continue; }
          var rv = RP.v == null ? 0 : (RP.v instanceof Array ? RP.v[Math.floor(ru(SALT.v, row.slot) * RP.v.length)] : RP.v);
          var rst = { id: row.id + ':s', ward: SW.id, comb: null, strip: SP.id, lot: row.id, lots: [row.id], kind: 'row', key: RP.key, v: rv,
            use: RP.use || 'dwelling', x: row.x, z: row.z, ry: row.ry, people: dflt(RP.people, 0), jobs: dflt(RP.jobs, 0) };
          if (RP.o) rst.o = RP.o;
          F.sites.push(rst); rs.sites++; rs.people += rst.people; rs.jobs += rst.jobs;
          uses[rst.use] = (uses[rst.use] || 0) + 1; keys[rst.key] = (keys[rst.key] || 0) + 1;
        }
        F.strips.push(rs);
      }
    }
    var people = 0, jobs = 0, all = F.combs.concat(F.strips); for (i = 0; i < all.length; i++) { people += all[i].people; jobs += all[i].jobs; }
    F.count = { combs: F.combs.length, strips: F.strips.length, sites: F.sites.length, yards: F.yards.length, people: people, jobs: jobs, uses: uses, keys: keys };
    return F;
  };

  H.fillCheck = function (S, F, o) {
    o = o || {};
    var bad = [], lane = dflt(o.lane, 0), lotBy = {}, combBy = {}, rowBy = {}, used = {}, i, j;
    for (i = 0; i < S.lots.length; i++) lotBy[S.lots[i].id] = S.lots[i];
    for (i = 0; i < (S.rows || []).length; i++) rowBy[S.rows[i].id] = S.rows[i];
    for (i = 0; i < S.combs.length; i++) combBy[S.combs[i].id] = S.combs[i];
    for (i = 0; i < F.sites.length; i++) {
      var st = F.sites[i], C = combBy[st.comb];
      if (st.kind === 'row') {   /* a strip's lot: one piece, on its own row, turned as the row is, no wider than a lot */
        var rw = rowBy[st.lot];
        if (!rw || st.lots.length !== 1 || st.lots[0] !== st.lot) { bad.push(st.id + ': no row ' + st.lot); continue; }
        if (rw.strip !== st.strip) bad.push(st.id + ': row ' + rw.id + ' is another strip\'s');
        if (used[rw.id]) bad.push('row ' + rw.id + ' taken twice (' + used[rw.id] + ', ' + st.id + ')'); used[rw.id] = st.id;
        if (Math.abs(Math.atan2(Math.sin(st.ry - rw.ry), Math.cos(st.ry - rw.ry))) > 1e-3) bad.push(st.id + ': turned ' + r3(st.ry * 180 / PI) + ' degrees, its row ' + r3(rw.ry * 180 / PI));
        var rd = o.dims ? o.dims(st.key) : null;
        if (o.dims && !rd) bad.push(st.id + ': the kit has no ' + st.key);
        else if (rd && Math.max(rd.w, rd.d) > S.lot - lane + 1e-9) bad.push(st.id + ': ' + st.key + ' is ' + Math.max(rd.w, rd.d) + ' m wide on a row lot of ' + S.lot + ' m');
        continue;
      }
      if (!C) { bad.push(st.id + ': no comb ' + st.comb); continue; }
      if (st.lots.length !== (st.kind === 'big' ? 19 : st.kind === 'flower' || st.kind === 'block' ? 7 : 1)) bad.push(st.id + ': a ' + st.kind + ' on ' + st.lots.length + ' lots');
      for (j = 0; j < st.lots.length; j++) { var L = lotBy[st.lots[j]];
        if (!L) { bad.push(st.id + ': no lot ' + st.lots[j]); continue; }
        if (L.comb !== st.comb) bad.push(st.id + ': lot ' + L.id + ' is another comb\'s');
        if (used[L.id]) bad.push('lot ' + L.id + ' taken twice (' + used[L.id] + ', ' + st.id + ')'); used[L.id] = st.id;
        if ((st.kind === 'flower' || st.kind === 'big') && L.slot !== j) bad.push(st.id + ': its middle is not slots 0 to ' + (st.lots.length - 1));
        if (st.kind === 'block' && Math.hypot(L.x - st.x, L.z - st.z) > S.lot + 0.05) bad.push(st.id + ': lot ' + L.id + ' is not its middle lot or a neighbour of it'); }
      var d = o.dims ? o.dims(st.key) : null;
      if (o.dims && !d) { bad.push(st.id + ': the kit has no ' + st.key); continue; }
      if (d) { var w = Math.max(d.w, d.d), n = Math.min(d.w, d.d);
        if (st.kind === 'lot' && w > S.lot - lane + 1e-9) bad.push(st.id + ': ' + st.key + ' is ' + w + ' m wide on a lot of ' + S.lot + ' m' + (lane ? ' less a lane of ' + lane : ''));
        if ((st.kind === 'flower' || st.kind === 'block') && w > H.FLOWER + 1e-9) bad.push(st.id + ': ' + st.key + ' is ' + w + ' m wide on a flower (' + H.FLOWER + ' m)');
        if (st.kind === 'big' && (n > H.BIG[0] + 1e-9 || w > H.BIG[1] + 1e-9)) bad.push(st.id + ': ' + st.key + ' is ' + n + ' by ' + w + ' m on nineteen lots (' + H.BIG.join(' by ') + ' m)'); }
      var k = st.ry / (PI / 6), odd = Math.abs(k - Math.round(k)) > 1e-3 ? -1 : ((Math.round(k) % 2) + 2) % 2;
      if (odd < 0 || (st.kind === 'flower' || st.kind === 'block') !== (odd === 1)) bad.push(st.id + ': turned ' + r3(st.ry * 180 / PI) + ' degrees (a lot\'s piece by sixths, a flower\'s a twelfth off)');
      if (st.kind === 'lot') { var lot = lotBy[st.lot];
        if (lot && lot.rim && C.c) { var dx = lot.x - C.c[0], dz = lot.z - C.c[1], f = Math.sin(st.ry) * dx + Math.cos(st.ry) * dz;
          if (f <= 0) bad.push(st.id + ': on the comb\'s edge and facing in'); } }
    }
    for (i = 0; i < F.yards.length; i++) if (used[F.yards[i]]) bad.push('yard ' + F.yards[i] + ' holds ' + used[F.yards[i]]);
    return bad;
  };
})(typeof window !== 'undefined' ? window : globalThis);
