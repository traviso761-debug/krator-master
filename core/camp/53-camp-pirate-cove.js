/* ==================== core/camp 53: the pirate cove, the outlaw HQ's cove form (plain data, [G data]) ==================== */
/* core/camp/PLAN-PIRATE-COVE.md: every pirate captain's hidden cove (core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md section 3,
   PF-01 to PF-08) is the outlaw HQ programme (52-camp-outlaw-hq.js, core/camp/PLAN-OUTLAW-HQ.md) with a smaller band, berths
   for hulls in place of mounts for riders, and the slots laid along a strand from the water up. Written for PF-02 Tei Lete
   (kits/islanders/PLAN-SEA-ROVERS.md); PF-07 and PF-08 (kits/highlands) take the same call. Opt-in: it adds one
   KCAMP.CULTURES row (kautoan_rovers, PF-02's skiff posts) and changes no other call.

     KCAMP.pirateCove(o) -> the outlawHQ record with form 'cove', hulls, berths [{hull, slot, s0, s1, x, z}], labels, faults, error?
       every o.* of KCAMP.outlawHQ (id, world, faction, prefix, stage, census, captives, kit, fills, goods, density, storeDays,
       vaultKg, hazards, containers, road, ground ...), and:
       o.stage            'foothold' 25-35 | 'established' 35-50 | 'surge' 50-60 | 'shattered' 0 (o.stages overrides)
       o.hulls            [{id, kind ('lanong', 'karakoa', ...), L (m; default by kind), sunk?}]: what carries the band. The
                          required mounts slot is sized by them: one berth a hull, a sunk hull keeping its berth
       o.site             {x, z (the waterline at the cove's mouth), axis [x, z] (waterline to the back), width (the strand's
                          width, m; default 30), wind [x, z] (the way it blows TO), screen (m from the waterline a hidden part
                          must be; default 60)}
       o.areas            {kind: m2}: a slot's footprint where the kit knows it (its houses' lots, a piece's box), in place of the
                          contract's guess (beds 3.5 m2 a head ...); the strand is laid from these
       o.faces            {kind: {fill, hidden: true?}}: what a passer-by sees in place of a slot (PF-08's fishing hamlet); a
                          slot whose face is hidden must lie past site.screen. KCAMP.pirateCove.unmask(rec) swaps faces off
     The strand, from the water up (s, metres along the axis; s < 0 is water):
       tribute on the water outside the gate; the gate at the waterline; the berths along the water; the hazard slots past
       their gap (by the mouth when the wind blows out to sea or there is none, at the back when it blows inland); the calm
       slots (cages, store, fence, the kit's calm slots); the beds; the boss and the vault at the back. Lookouts on the
       headlands (side 2), placed by KCAMP.lookout when a road and ground are given.
     KCAMP.pirateCove.RULES       the cove's own rules, run after KCAMP.outlawHQ.validate: one berth a hull and no berth
                                  without one, the gate at the waterline, the tribute outside it, the boss and the vault behind
                                  the berths, every hidden face past the screen
     KCAMP.pirateCove.STAGES, .HULL_L, .TUNE                                                                                   */
(function () {
  'use strict';
  var STAGES = {foothold: [25, 35], established: [35, 50], surge: [50, 60], shattered: [0, 0]};
  var HULL_L = {lanong: 25, karakoa: 25, korakora: 22, drua: 30, lakatoi: 14, oruwa: 9, vinta: 7, dhoni: 18, xebec: 32, skiff: 7};
  var T = {width: 30, screen: 60, berthGap: 3, tributeAt: -14, tributeLen: 6, gateLen: 4, minLen: 4};
  var num = function (x, d) { return x == null ? d : x; };
  var unit2 = function (v) { var l = Math.hypot(v[0], v[1]) || 1; return [v[0] / l, v[1] / l]; };
  var slotOf = function (rec, k) { for (var i = 0; i < rec.slots.length; i++) if (rec.slots[i].kind === k) return rec.slots[i]; return null; };
  var lenOf = function (h) { return num(h.L, num(HULL_L[h.kind], 15)); };

  var lay = function (o, rec) {
    var S = o.site || {}, ax = unit2(S.axis || [0, 1]), w = num(S.width, T.width), x0 = num(S.x, 0), z0 = num(S.z, 0);
    var side = [-ax[1], ax[0]], wind = S.wind ? unit2(S.wind) : null;
    var inland = !!wind && wind[0] * ax[0] + wind[1] * ax[1] > 0;
    var by = {}; rec.slots.forEach(function (s) { by[s.kind] = s; });
    var spine = [], s = 0;
    var at = function (sl, s0, s1, lat, water) {
      var mid = (s0 + s1) / 2, l = num(lat, 0);
      sl.at = {x: x0 + ax[0] * mid + side[0] * l, z: z0 + ax[1] * mid + side[1] * l, r: (s1 - s0) / 2, s0: s0, s1: s1, side: 0};
      if (water) sl.at.water = true;
      spine.push({id: sl.id, s0: s0, s1: s1});
    };
    var put = function (sl) { var len = Math.max(T.minLen, sl.need.area / w); at(sl, s, s + len); s += len; };
    at(by.tribute, T.tributeAt, T.tributeAt + T.tributeLen, 0, true);
    at(by.gate, 0, T.gateLen); s = T.gateLen;
    /* the berths: one a hull, end to end along the water's edge, each laid on the water side of the strand */
    var b0 = s, berths = [];
    (rec.hulls || []).forEach(function (h) {
      var L = lenOf(h) + T.berthGap, mid = s + L / 2;
      berths.push({hull: h.id, kind: h.kind, sunk: !!h.sunk, slot: by.mounts.id, s0: s, s1: s + L,
                   x: x0 + ax[0] * mid - side[0] * w / 2, z: z0 + ax[1] * mid - side[1] * w / 2});
      s += L;
    });
    if (s === b0) s += T.minLen;                                          /* a cove with no hull keeps a strip of waterline */
    at(by.mounts, b0, s, -w / 2, true);
    var haz = rec.slots.filter(function (x) { return x.hazard; });
    var gap = haz.reduce(function (m, x) { return Math.max(m, x.hazard.gap || 0); }, 0);
    var calm = ['cages', 'store', 'fence'].map(function (k) { return by[k]; })
      .concat(rec.slots.filter(function (x) { return !x.required && !x.hazard; }));
    var live = [by.beds, by.boss, by.vault];
    var run = function (list) { list.forEach(put); };
    if (!inland && haz.length) { run(haz); s += gap; run(calm); run(live); }
    else { run(calm); run(live); if (haz.length) { s += gap; run(haz); } }
    by.lookouts.at = {x: x0, z: z0, r: 0, s0: 0, s1: s, side: 2};
    return {from: [x0, z0], axis: ax, width: w, length: s, segments: spine, inland: inland, berths: berths};
  };

  var RULES = {
    berths: function (rec) {
      var f = [], m = slotOf(rec, 'mounts'), hulls = rec.hulls || [], B = rec.berths || [];
      if (m && m.need.mounts !== hulls.length) f.push('the berths are sized for ' + m.need.mounts + ', not ' + hulls.length + ' hulls');
      hulls.forEach(function (h) { if (!B.some(function (b) { return b.hull === h.id; })) f.push('hull ' + h.id + ' has no berth'); });
      B.forEach(function (b) { if (!hulls.some(function (h) { return h.id === b.hull; })) f.push('berth for ' + b.hull + ' has no hull'); });
      return f;
    },
    strand: function (rec) {
      var f = [], g = slotOf(rec, 'gate'), t = slotOf(rec, 'tribute'), m = slotOf(rec, 'mounts');
      if (!g || !g.at || !m || !m.at) return f;
      if (g.at.s0 > 1e-6 || g.at.s1 > m.at.s0 + 1e-6) f.push('the gate is not at the waterline');
      if (t && t.at && t.at.s1 > g.at.s0 + 1e-6) f.push('the tribute is not outside the gate');
      ['boss', 'vault'].forEach(function (k) {
        var x = slotOf(rec, k);
        if (x && x.at && x.at.s0 < m.at.s1 - 1e-6) f.push('the ' + k + ' is at the waterline, not behind the berths');
      });
      return f;
    },
    faces: function (rec, o) {
      var f = [], scr = num(o && o.site && o.site.screen, T.screen);
      rec.slots.forEach(function (x) {
        if (x.face && x.face.hidden && x.at && x.at.side !== 2 && x.at.s0 < scr - 1e-6)
          f.push(x.kind + ' is hidden behind a face but lies ' + x.at.s0.toFixed(0) + ' m from the water, inside the ' + scr + ' m screen');
      });
      return f;
    }
  };
  var validate = function (rec, o) {
    var f = KCAMP.outlawHQ.validate(rec, o);
    Object.keys(RULES).forEach(function (k) { RULES[k](rec, o).forEach(function (m) { f.push(k + ': ' + m); }); });
    return f;
  };

  KCAMP.pirateCove = function (o) {
    var hulls = (o.hulls || []).map(function (h) { return {id: h.id, kind: h.kind, L: lenOf(h), sunk: !!h.sunk}; });
    var q = {}; Object.keys(o).forEach(function (k) { q[k] = o[k]; });
    q.stages = o.stages || STAGES;
    q.site = {form: 'open', x: num(o.site && o.site.x, 0), z: num(o.site && o.site.z, 0)};
    q.mountsPer = 0;
    q.road = null;                                                     /* lookouts are placed below, once */
    var rec = KCAMP.outlawHQ(q);
    rec.form = 'cove';
    rec.hulls = hulls;
    rec.labels = {raiders: 'oars', smiths: 'shipwrights', mounts: 'berths'};
    var m = slotOf(rec, 'mounts');
    m.need = {mounts: hulls.length, hulls: hulls.map(function (h) { return h.id; }),
              area: hulls.reduce(function (a, h) { return a + (h.L + T.berthGap) * num(o.site && o.site.width, T.width) / 2; }, 0)};
    /* a kit that knows its pieces' footprints gives them (o.areas {kind: m2}); the contract's areas are first guesses */
    if (o.areas) Object.keys(o.areas).sort().forEach(function (k) { var x = slotOf(rec, k); if (x && o.areas[k] > 0) x.need.area = o.areas[k]; });
    if (o.faces) Object.keys(o.faces).sort().forEach(function (k) { var x = slotOf(rec, k); if (x) x.face = o.faces[k]; });
    var sp = lay(o, rec);
    rec.berths = sp.berths; delete sp.berths;
    rec.spine = sp;
    var L = slotOf(rec, 'lookouts');
    rec.lookouts = [];
    if (o.road && o.ground && typeof KCAMP.lookout === 'function')
      rec.lookouts = KCAMP.lookout({road: o.road, ground: o.ground, cover: o.cover, box: o.box, candidates: o.candidates,
                                    n: L.need.n, world: o.world, id: o.id + ':look'});
    rec.faults = validate(rec, o);
    if (rec.faults.length) rec.error = rec.faults[0]; else delete rec.error;
    return rec;
  };
  /* what the cove is when its disguise is gone: every slot's own fill, the faces dropped (a copy; rec is not changed) */
  KCAMP.pirateCove.unmask = function (rec) {
    var r = JSON.parse(JSON.stringify(rec));
    r.slots.forEach(function (x) { delete x.face; });
    r.unmasked = true;
    return r;
  };
  KCAMP.pirateCove.validate = validate;
  KCAMP.pirateCove.RULES = RULES;
  KCAMP.pirateCove.STAGES = STAGES;
  KCAMP.pirateCove.HULL_L = HULL_L;
  KCAMP.pirateCove.TUNE = T;

  /* PF-02 Tei Lete's skiff posts (kits/islanders/PLAN-SEA-ROVERS.md section 3): a boat's crew and its relief on a headland,
     pitched by KCAMP.outlawCamp; the huts and the canoe rack are KRMOD's (kits/islanders/extra/88t), boxes until drawn */
  KCAMP.CULTURES.kautoan_rovers = {
    kind: function (k) {
      if (/^kr_post_chief/.test(k)) return 'chief';
      if (/^kr_post_(hut|leanto)$/.test(k)) return 'sleep';
      if (/^kr_post_cache/.test(k)) return 'council';
      if (/^kr_post_rack/.test(k)) return 'pen';
      return null;
    },
    households: {kr_post_chief: 1},
    household: [2, 3], chiefHousehold: [2, 3], sleepers: [2, 3],
    work: {kr_post_cache: {role: 'quartermaster', n: 1}, kr_post_rack: {role: 'boatkeeper', n: 1}},
    elderShare: 0, mountsPer: 0.2, wind: [0.7071, 0.7071], formation: 'ring',
    band: [8, 16], idle: [['oar', 0.7], ['scout', 0.3]],
    program: {tents: [{key: 'kr_post_chief', n: 1}, {key: 'kr_post_hut', n: 2}, {key: 'kr_post_leanto', n: 2}, {key: 'kr_post_cache', n: 1}],
              pens: [{key: 'kr_post_rack', n: 1}]},
    pending: {
      kr_post_chief: {w: 5, d: 4, h: 3.2, what: 'the post captain\'s hut on piles'},
      kr_post_hut: {w: 4, d: 3.5, h: 2.8, what: 'a sleeping hut on piles'},
      kr_post_leanto: {w: 3, d: 2.4, h: 1.8, what: 'a thatched lean-to over mats'},
      kr_post_cache: {w: 2.5, d: 2.5, h: 1.6, what: 'the take, under mats'},
      kr_post_rack: {w: 12, d: 5, h: 1.6, what: 'a canoe rack at the water'}
    }
  };
})();
