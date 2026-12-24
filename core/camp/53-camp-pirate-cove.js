/* ==================== core/camp 53: the pirate cove, the outlaw HQ's cove form (plain data, [G data]) ==================== */
/* core/camp/PLAN-PIRATE-COVE.md: every pirate captain's hidden cove (core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md section 3,
   PF-01 to PF-08) is the outlaw HQ programme (52-camp-outlaw-hq.js, core/camp/PLAN-OUTLAW-HQ.md) with a smaller band, berths
   for hulls in place of mounts for riders, and the slots laid along a strand from the water up. One module for every pirate
   kit (Travis, 2026-12-14: the two copies written at once were merged into this one): PF-07 the Lake Reavers and PF-08 the
   Bargewreckers (kits/highlands/PLAN-LAKE-REAVERS.md, PLAN-BARGEWRECKERS.md; their rows core/camp/pirates/54) and PF-02 Tei
   Lete (kits/islanders/PLAN-SEA-ROVERS.md; its row core/camp/pirates/55). Opt-in: it adds no KCAMP.CULTURES row and changes
   no other call; it reads KCAMP.outlawHQ only when it is called, so it may load before 52.

     KCAMP.pirateCove(o) -> the outlawHQ record with form 'cove', every slot re-laid on the strand, plus
                            {hulls, berths [{hull, kind, sunk, slot, s0, s1, x, z}], masked, cagesAshore, labels,
                             strand (= spine) {from, axis, perp, width, length, segments, inland}, faults, error?}
       every o.* of KCAMP.outlawHQ (id, world, faction, prefix, census, captives, kit, fills, goods, density, storeDays,
       vaultKg, hazards, containers, lookouts, road, ground ...), and:
       o.stage            'foothold' 25-35 | 'established' 35-50 | 'surge' 50-60 | 'unmasked' 35-50 (a masked cove found
                          out) | 'shattered' 0 | a faction's own stage in o.stages {name: [lo, hi]} (merged over these)
       o.hulls            [{id, kind, len (or L; default by kind, HULL_L), beam?, sunk?, mastUp?}]: what carries the band.
                          The required mounts slot is their berths: one a hull, end to end along the water, a sunk hull
                          keeping its berth
       o.site             {x, z (the waterline at the cove's mouth), axis [x, z] (waterline to the back), width (the
                          strand's width, m; default 30), wind [x, z] (the way it blows TO), screen (m from the waterline a
                          hidden face's slot must be; default 60)}
       o.areas            {kind: m2}: a slot's footprint where the kit knows it (its houses' lots, a piece's box), in place of
                          the contract's guess; the strand is laid from these (a slot's length is its area over the width)
       o.cagesAshore      the captives are kept up the strand among the calm slots (default: afloat, moored off the landing)
       o.fenceAt          'landing': the fence stands beside the landing, off the strand (the lake coves); default: a calm
                          slot on the strand
       o.faces            {kind: {fill, key?, hidden?}}: what a passer-by sees in place of a slot (PF-08's fishing hamlet).
                          o.masked (default: true when faces are given and the stage is not 'unmasked'). A masked face
                          never stands in the front row (TUNE.front m); a face marked hidden lies past site.screen
     The strand, from the water up (s, metres along the axis; s < 0 is water): the tribute afloat outside the gate (and the
     cages, unless ashore, moored further off); the gate at the waterline; the berths along the water; the hazard slots past
     their gap (by the mouth when the wind blows out to sea or there is none, at the back when it blows inland); the calm
     slots (cages ashore, store, fence on the strand, the kit's calm slots); the beds; the boss (never nearer the water than
     TUNE.bossBack) and the vault at the back. Lookouts on the headlands (side 2), placed by KCAMP.lookout when a road and
     ground are given.
     KCAMP.pirateCove.RULES       the cove's own rules, run after KCAMP.outlawHQ.validate: one berth a hull and no berth
                                  without one, every hull sized, a manned cove keeps a boat; the gate at the waterline, the
                                  tribute (and the cages, unless ashore) afloat outside it, the boss and the vault behind the
                                  berths, the vault no nearer the water than the boss; no masked face in the front row, every
                                  hidden face past the screen, an unmasked cove wears no face
     KCAMP.pirateCove.validate(rec, o), .unmask(rec) (a copy, faces off), .STAGES, .HULL_L, .TUNE                           */
(function () {
  'use strict';
  var STAGES = {foothold: [25, 35], established: [35, 50], surge: [50, 60], unmasked: [35, 50], shattered: [0, 0]};
  var HULL_L = {lanong: 25, karakoa: 25, korakora: 22, drua: 30, lakatoi: 14, oruwa: 9, vinta: 7, dhoni: 18, xebec: 32, skiff: 7};
  var T = {width: 30, screen: 60, berthGap: 3, tributeAt: -14, tributeLen: 6, gateLen: 4, minLen: 4, cageOff: 30,
           bossBack: 15, front: 10};
  var num = function (x, d) { return x == null ? d : x; };
  var unit2 = function (v) { var l = Math.hypot(v[0], v[1]) || 1; return [v[0] / l, v[1] / l]; };
  var slotOf = function (rec, k) { for (var i = 0; i < rec.slots.length; i++) if (rec.slots[i].kind === k) return rec.slots[i]; return null; };
  var lenOf = function (h) { return num(h.len, num(h.L, num(HULL_L[h.kind], 15))); };

  var lay = function (o, rec) {
    var S = o.site || {}, ax = unit2(S.axis || [0, 1]), w = num(S.width, T.width), x0 = num(S.x, 0), z0 = num(S.z, 0);
    var side = [-ax[1], ax[0]], wind = S.wind ? unit2(S.wind) : null;
    var inland = !!wind && wind[0] * ax[0] + wind[1] * ax[1] > 0;
    var by = {}; rec.slots.forEach(function (s) { by[s.kind] = s; });
    var spine = [], s = 0;
    var at = function (sl, s0, s1, lat, water, sd) {
      var mid = (s0 + s1) / 2, l = num(lat, 0);
      sl.at = {x: x0 + ax[0] * mid + side[0] * l, z: z0 + ax[1] * mid + side[1] * l, r: (s1 - s0) / 2, s0: s0, s1: s1, lat: l,
               side: sd || 0};
      if (water) sl.at.water = true;
      if (!sd) spine.push({id: sl.id, s0: s0, s1: s1});
    };
    var put = function (sl) {
      var len = Math.max(T.minLen, sl.need.area / w);
      if (sl === by.boss && s < T.bossBack) s = T.bossBack;              /* the boss never sleeps at the waterline */
      at(sl, s, s + len); s += len;
    };
    at(by.tribute, T.tributeAt, T.tributeAt + T.tributeLen, 0, true);
    if (!rec.cagesAshore) { var cl = Math.max(T.minLen, by.cages.need.area / w); at(by.cages, -T.cageOff - cl, -T.cageOff, -w * 0.2, true); }
    at(by.gate, 0, T.gateLen); s = T.gateLen;
    if (rec.fenceAt === 'landing') at(by.fence, 0, 6, w / 2 - 4, false, 1);
    /* the berths: one a hull, end to end along the water's edge, each laid on the water side of the strand */
    var b0 = s, berths = [];
    (rec.hulls || []).forEach(function (h) {
      var L = h.L + T.berthGap, mid = s + L / 2;
      berths.push({hull: h.id, kind: h.kind, sunk: !!h.sunk, slot: by.mounts.id, s0: s, s1: s + L,
                   x: x0 + ax[0] * mid - side[0] * w / 2, z: z0 + ax[1] * mid - side[1] * w / 2});
      s += L;
    });
    if (s === b0) s += T.minLen;                                          /* a cove with no hull keeps a strip of waterline */
    at(by.mounts, b0, s, -w / 2, true);
    var haz = rec.slots.filter(function (x) { return x.hazard; });
    var gap = haz.reduce(function (m, x) { return Math.max(m, x.hazard.gap || 0); }, 0);
    var calm = (rec.cagesAshore ? [by.cages] : []).concat([by.store], rec.fenceAt === 'landing' ? [] : [by.fence],
      rec.slots.filter(function (x) { return !x.required && !x.hazard; }));
    var live = [by.beds, by.boss, by.vault];
    var run = function (list) { list.forEach(put); };
    if (!inland && haz.length) { run(haz); s += gap; run(calm); run(live); }
    else { run(calm); run(live); if (haz.length) { s += gap; run(haz); } }
    at(by.lookouts, 0, s, w / 2, false, 2); by.lookouts.at.r = 0;
    return {from: [x0, z0], axis: ax, perp: side, width: w, length: s, segments: spine, inland: inland, berths: berths};
  };

  var RULES = {
    berths: function (rec) {
      var f = [], m = slotOf(rec, 'mounts'), hulls = rec.hulls || [], B = rec.berths || [], seen = {};
      if (!m) return ['no berths'];
      if (m.need.berths !== hulls.length) f.push('the cove berths ' + m.need.berths + ' hulls, not ' + hulls.length);
      hulls.forEach(function (h) {
        if (seen[h.id]) f.push('hull ' + h.id + ' is listed twice'); seen[h.id] = true;
        if (!(h.L > 0)) f.push('hull ' + h.id + ' has no size');
        if (!B.some(function (b) { return b.hull === h.id; })) f.push('hull ' + h.id + ' has no berth');
      });
      B.forEach(function (b) { if (!hulls.some(function (h) { return h.id === b.hull; })) f.push('berth for ' + b.hull + ' has no hull'); });
      if (rec.census.total > 0 && !hulls.length) f.push('a manned cove has no boat');
      return f;
    },
    strand: function (rec) {
      var f = [], g = slotOf(rec, 'gate'), t = slotOf(rec, 'tribute'), m = slotOf(rec, 'mounts'), c = slotOf(rec, 'cages');
      if (!g || !g.at || !m || !m.at) return f;
      if (g.at.s0 > 1e-6 || g.at.s1 > m.at.s0 + 1e-6) f.push('the gate is not at the waterline');
      if (t && t.at && (t.at.s1 > g.at.s0 + 1e-6 || t.at.s1 > 1e-6)) f.push('the tribute is not afloat outside the gate');
      if (!rec.cagesAshore && c && c.at && c.at.s1 > 1e-6) f.push('the cages are not afloat');
      ['boss', 'vault'].forEach(function (k) {
        var x = slotOf(rec, k);
        if (x && x.at && x.at.s0 < m.at.s1 - 1e-6) f.push('the ' + k + ' is at the waterline, not behind the berths');
      });
      var b = slotOf(rec, 'boss'), v = slotOf(rec, 'vault');
      if (b && b.at && b.at.s0 < T.bossBack - 1e-6) f.push('the boss is at the waterline (' + b.at.s0.toFixed(1) + ' m up)');
      if (b && b.at && v && v.at && v.at.s0 < b.at.s0 - 1e-6) f.push('the vault is nearer the water than the boss');
      return f;
    },
    faces: function (rec, o) {
      var f = [], scr = num(o && o.site && o.site.screen, T.screen);
      rec.slots.forEach(function (x) {
        if (!x.face) return;
        if (x.face.fill === 'piece' && !x.face.key) f.push(x.kind + "'s face has no key");
        if (rec.masked && x.at && x.at.side !== 2 && x.at.s1 > 0 && x.at.s0 < T.front && x.kind !== 'gate' && x.kind !== 'mounts')
          f.push(x.kind + ' wears a face in the front row, ' + x.at.s0.toFixed(1) + ' m up');
        if (x.face.hidden && x.at && x.at.side !== 2 && x.at.s0 < scr - 1e-6)
          f.push(x.kind + ' is hidden behind a face but lies ' + x.at.s0.toFixed(0) + ' m from the water, inside the ' + scr + ' m screen');
      });
      if (rec.stage === 'unmasked' && rec.masked) f.push('an unmasked cove still wears its faces');
      return f;
    }
  };
  /* the HQ's rules see the cove as its own form (no canyon or shell rule runs), with the cove's wind */
  var validate = function (rec, o) {
    var cs = {}; Object.keys(o || {}).forEach(function (k) { cs[k] = o[k]; });
    var sp = rec.strand || rec.spine;
    cs.site = {form: 'cove', x: sp ? sp.from[0] : 0, z: sp ? sp.from[1] : 0, wind: o && o.site && o.site.wind};
    var f = KCAMP.outlawHQ.validate(rec, cs);
    Object.keys(RULES).forEach(function (k) { RULES[k](rec, o).forEach(function (m) { f.push(k + ': ' + m); }); });
    return f;
  };

  KCAMP.pirateCove = function (o) {
    var hulls = (o.hulls || []).map(function (h) {
      var r = {id: h.id, kind: h.kind, L: lenOf(h), len: lenOf(h), sunk: !!h.sunk};
      if (h.beam != null) r.beam = h.beam;
      return r;
    });
    var stages = {}; Object.keys(STAGES).forEach(function (k) { stages[k] = STAGES[k]; });
    Object.keys(o.stages || {}).forEach(function (k) { stages[k] = o.stages[k]; });
    var q = {}; Object.keys(o).forEach(function (k) { q[k] = o[k]; });
    q.stages = stages;
    q.site = {form: 'open', x: num(o.site && o.site.x, 0), z: num(o.site && o.site.z, 0)};
    q.mountsPer = 0;
    q.road = null;                                                     /* lookouts are placed below, once */
    var rec = KCAMP.outlawHQ(q);
    rec.form = 'cove';
    rec.hulls = hulls;
    rec.cagesAshore = !!o.cagesAshore;
    if (o.fenceAt) rec.fenceAt = o.fenceAt;
    rec.labels = {raiders: 'oars', smiths: 'shipwrights', mounts: 'berths'};
    var w = num(o.site && o.site.width, T.width), m = slotOf(rec, 'mounts');
    m.need = {berths: hulls.length, mounts: hulls.length, hulls: hulls.map(function (h) { return h.id; }),
              area: hulls.reduce(function (a, h) { return a + (h.L + T.berthGap) * w / 2; }, 0)};
    /* a kit that knows its pieces' footprints gives them (o.areas {kind: m2}); the contract's areas are first guesses */
    if (o.areas) Object.keys(o.areas).sort().forEach(function (k) { var x = slotOf(rec, k); if (x && o.areas[k] > 0) x.need.area = o.areas[k]; });
    var faces = o.faces || {};
    rec.slots.forEach(function (x) { if (faces[x.kind]) x.face = faces[x.kind]; });
    rec.masked = o.masked != null ? !!o.masked : Object.keys(faces).length > 0 && rec.stage !== 'unmasked';
    rec.slots.forEach(function (x) { delete x.at; });
    var sp = lay(o, rec);
    rec.berths = sp.berths; delete sp.berths;
    rec.strand = rec.spine = sp;
    var L = slotOf(rec, 'lookouts');
    rec.lookouts = [];
    if (o.road && o.ground && typeof KCAMP.lookout === 'function')
      rec.lookouts = KCAMP.lookout({road: o.road, ground: o.ground, cover: o.cover, box: o.box, candidates: o.candidates,
                                    n: L.need.n, world: o.world, id: o.id + ':look'});
    rec.faults = validate(rec, o);
    delete rec.error; if (rec.faults.length) rec.error = rec.faults[0];
    return rec;
  };
  /* a masked cove found out: the same slots, the faces off (the hidden fills are what a raid on it meets); a copy */
  KCAMP.pirateCove.unmask = function (rec) {
    var r = JSON.parse(JSON.stringify(rec));
    r.slots.forEach(function (x) { delete x.face; });
    r.masked = false; r.unmasked = true;
    r.stage = rec.stage === 'shattered' ? 'shattered' : 'unmasked';
    return r;
  };
  KCAMP.pirateCove.validate = validate;
  KCAMP.pirateCove.RULES = RULES;
  KCAMP.pirateCove.STAGES = STAGES;
  KCAMP.pirateCove.HULL_L = HULL_L;
  KCAMP.pirateCove.TUNE = T;
})();
