/* ==================== core/region 55: sponsored detachments striking trains on a road (BF-13) [G data] ==================== */
/* kits/lizardmen/PLAN-GOLDCLAWS.md F4 (Travis, 2026-12-14: "a guerilla Lizardman detachment that preys on the gold trains of
   Xanadu. this group is sponsored by the Lizardmen and if destroyed, they will attempt to reform it within a month's time").
   A sibling of 53-region-ambush.js, OPT-IN the same way: inert unless the valley spec has `detachments`, so every other tune
   runs exactly as before. 53 is for bands on provisioned rounds with a toll ladder; a detachment is a state's force on a
   road that 53 does not watch (the bullion road is not provisioned), with KCAMP.detachment's ladder (core/camp/54), its
   foresight (the richest train in its country, never one whose plan was changed) and its reform.

     V.detachments = [{spec (a KCAMP.detachment spec: id, world, prey {goods}, sites, ...), road (a SIM.trade route id:
       'road.sw-gh'), legs ([stop index...]: the legs it hunts, default [0], the outbound leg), past (the share of the leg a
       carrier must have gone before it is in their country, default spec.prey.past or 0: 0.5 on the Gihon road, below sea
       level), guard (the escort's strength a train, default 60: guess), escort (the escort unit's id: the killers it
       remembers), seat (the sponsor seat's settlement id: a punitive expedition of 52-region-raid.js against it holds the
       reform), spare (castes) -> bool (default true), hostStruck (d0, d1) -> bool (default false), strikes ([{day, cause,
       by}]: breaks scheduled from outside, the player's and the armies' hook, as H.detachBreak)}]

   The take leaves the carrier row by row through SIM.tradeLose (the route's `lost`, off the map: it goes into the hoard and,
   each season, east to the reliquary; nothing lands in the Lizardmen's books, LORE 6.20: they never trade).
     H.detachBreak(id, day, cause, by) -> the KCAMP.detachment.breakUp result (an HQ burned, the leader killed)
     S.detachments = {id: the KCAMP.detachment record}; S.detachLog = [{day, id, road, carrier, outcome, take, lost, escortDead}]
     H.detachReport(S) -> {id: {state, incarnation, taken, carried, recovered, ambushes, breaks, reforms, faults}}
   DETERMINISTIC: every roll is KCAMP.detachment's KRAND of its id, incarnation and day; the hook runs in road and carrier order. */
KREGION.part('55-region-detach', function (H) {
  var sim0 = H.simValley;
  H.simValley = function (V) { var S = sim0.call(H, V); if (V && V.detachments) H.detachInit(V, S); return S; };
  var D = function (x, d) { return x == null ? d : x; };

  H.detachInit = function (V, S) {
    if (typeof KCAMP === 'undefined' || !KCAMP.detachment) throw new Error('core/region 55: V.detachments needs core/camp 54 (KCAMP.detachment)');
    var X = KCAMP.detachment, list = V.detachments.slice();
    S.detachments = {}; S.detachLog = []; S.detachSent = {};
    list.forEach(function (E) { S.detachments[E.spec.id] = X(E.spec); S.detachSent[E.spec.id] = []; });
    H.detachBreak = function (id, day, cause, by) { var rec = S.detachments[id]; if (!rec) return null;
      var r = X.breakUp(rec, day, cause, by); S.detachLog.push({day: day, id: id, kind: 'broken', cause: cause, by: by || null, recovered: r.recovered}); return r; };
    var cargoKg = function (Cr, goods) { var g = {}; (Cr.cargo || []).forEach(function (row) {
      if (goods.indexOf(row.good) >= 0 && row.n > 0) g[row.good] = (g[row.good] || 0) + row.n; }); return g; };
    var punitiveAt = function (seat) { return function (day) {
      var RS = S.raiding; if (!seat || !RS || !RS.expeditions) return false;
      return RS.expeditions.some(function (E) { return E.target === seat && E.called <= day * 1440 && day * 1440 < E.back; }); }; };
    var lastDay = -1;
    SIM.stepHooks.push(function (minute) {
      var day = Math.floor(minute / 1440);
      list.forEach(function (E) {
        var rec = S.detachments[E.spec.id], TR = SIM.TRADE && SIM.TRADE.routes[E.road]; if (!TR) return;
        var legs = E.legs || [0], past = D(E.past, D(rec.prey.past, 0)), sent = S.detachSent[E.spec.id];
        /* what moved on the road: each departure on a hunted leg, once (the reform's "worth it" gate reads it) */
        var trains = [];
        TR.carriers.forEach(function (Cr) {
          if (Cr.phase !== 'sail' || legs.indexOf(Cr.from) < 0 || Cr.eta == null || Cr.departs == null) return;
          var mark = Cr.from + '@' + Cr.eta;
          if (Cr._dtSeen !== mark) { Cr._dtSeen = mark; Cr._dtStruck = null;
            var kg = 0, g = cargoKg(Cr, rec.prey.goods); Object.keys(g).forEach(function (k) { kg += g[k]; });
            sent.push({day: Math.floor(Cr.departs / 1440), kg: kg}); }
          var prog = (minute - Cr.departs) / Math.max(1, Cr.eta - Cr.departs);
          if (prog < past || Cr._dtStruck === mark) return;
          trains.push({id: E.road + '#' + Cr.k + '@' + Cr.eta, goods: cargoKg(Cr, rec.prey.goods), guard: D(E.guard, 60), escort: E.escort || null, Cr: Cr, mark: mark});
        });
        var t = X.pick(rec, trains, day);
        if (t) {
          var out = X.ambush(rec, t, day), Cr = t.Cr; Cr._dtStruck = t.mark;
          /* the take, row by row off the carrier: off the map (the hoard), booked as the route's loss */
          Object.keys(out.take).forEach(function (g) { var want = out.take[g];
            (Cr.cargo || []).forEach(function (row) { if (row.good !== g || row.n <= 0 || want <= 1e-9) return;
              var n = Math.min(row.n, want); row.n -= n; want -= n; if (SIM.tradeLose) SIM.tradeLose(E.road, Cr, row, n); }); });
          S.detachLog.push({day: day, id: rec.id, kind: 'ambush', road: E.road, carrier: Cr.k, outcome: out.outcome, take: out.take, lost: out.lost, escortDead: out.escortDead});
          if (SIM.logEvent) SIM.logEvent('detachment ' + out.outcome, {id: rec.id, road: E.road, carrier: Cr.k});
        }
      });
      if (day === lastDay) return;
      lastDay = day;
      list.forEach(function (E) {
        var rec = S.detachments[E.spec.id], sent = S.detachSent[E.spec.id];
        (E.strikes || []).forEach(function (k) { if (k.day === day) H.detachBreak(rec.id, day, k.cause || 'hq', k.by); });
        var before = rec.state;
        X.tick(rec, day, {
          spare: E.spare || function () { return true; },
          preyKg: function (d0, d1) { var s = 0; sent.forEach(function (x) { if (x.day >= d0 && x.day < d1) s += x.kg; }); return s; },
          punitive: punitiveAt(E.seat),
          hostStruck: E.hostStruck || function () { return false; }
        });
        if (rec.state !== before) S.detachLog.push({day: day, id: rec.id, kind: rec.state === 'active' ? 'reformed' : rec.state, incarnation: rec.leader.incarnation});
      });
    });
  };

  H.detachReport = function (S) {
    var out = {}; Object.keys(S.detachments || {}).forEach(function (id) { var r = S.detachments[id];
      out[id] = {state: r.state, incarnation: r.leader.incarnation, taken: Object.assign({}, r.hoard.taken), carried: Object.assign({}, r.hoard.carried),
        recovered: Object.assign({}, r.hoard.recovered), ambushes: r.log.filter(function (l) { return l.kind === 'ambush'; }).length,
        breaks: r.breaks.length, reforms: r.reforms.length, faults: KCAMP.detachment.validate(r)}; });
    return out;
  };
});
