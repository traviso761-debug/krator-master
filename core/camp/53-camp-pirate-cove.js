/* ==================== core/camp 53: the pirate cove (plain data, [G data]) ==================== */
/* core/camp/PLAN-PIRATE-COVE.md: a lake or sea pirate faction's home cove as the 'cove' form of the outlaw HQ contract
   (52-camp-outlaw-hq.js, core/camp/PLAN-OUTLAW-HQ.md). PF-07 the Lake Reavers (kits/highlands/PLAN-LAKE-REAVERS.md) and
   PF-08 the Bargewreckers (kits/highlands/PLAN-BARGEWRECKERS.md) are its first users. Opt-in: it adds no KCAMP.CULTURES
   row and changes no other call (the factions' skiff-post rows are core/camp/pirates/54-camp-lake-pirates.js); it reads
   KCAMP.outlawHQ only when it is called, so it may load before 52.

     KCAMP.pirateCove(o) -> the outlaw HQ record with form 'cove', every slot re-laid on the strand, plus
                            {hulls, masked, strand:{from, axis, perp, width, length, segments}}
       o.id, o.world, o.faction, o.prefix, o.kit, o.fills, o.goods, o.density, o.containers, o.hazards, o.census, o.captives
                          as KCAMP.outlawHQ
       o.stage            'foothold' 25-35 | 'established' 35-50 | 'surge' 50-60 | 'unmasked' 35-50 (a masked cove found
                          out: the faces come off) | 'shattered' (0) | a faction's own stage in o.stages {name: [lo, hi]}
       o.site             {x, z (the landing, on the waterline), axis [x, z] (from the water up the strand), width (the
                           strand, m; default 50), wind [x, z] (the way the wind blows TO)}
       o.hulls            [{id, kind, len, beam}]: the boats the cove keeps; the mounts slot is their berths, one a hull
       o.cagesAshore      the captives are kept up the strand (default: afloat, moored off the landing)
       o.faces            {kind: {fill: 'piece', key}}: a slot that wears a face while the cove is masked (a smokehouse
                          over the arms loft); o.masked (default: true when faces are given and the stage is not 'unmasked')
     KCAMP.pirateCove.validate(rec, o), .RULES (the HQ's rules and the cove's), .TUNE, .unmask(rec) (a copy, faces off)

   The strand: s is metres from the waterline up the axis (s < 0 is afloat). Afloat: the tribute post on its skerry and
   (unless ashore) the cages; at the waterline the gate (landing stair, slipway) and the berths; up the strand the calm
   slots (store, the kit's calm slots), then the beds, the boss and the vault at the back, and the hazard slots past the
   gap downwind (behind the beds when the wind blows inland, else between the berths and the store). The fence (where
   goods change hands) stands beside the landing, the lookouts on the flanks (side 2). A slot's at carries s0, s1 and lat
   (metres across the axis), so the HQ's hazard rule measures along the strand. */
(function () {
  'use strict';
  var T = {
    stages: {foothold: [25, 35], established: [35, 50], surge: [50, 60], unmasked: [35, 50], shattered: [0, 0]},
    width: 50, berthPad: 1.6, skerry: 40, cageOff: 80, bossBack: 15, front: 10, faceKey: null
  };
  var num = function (x, d) { return x == null ? d : x; };
  var unit2 = function (v) { var l = Math.hypot(v[0], v[1]) || 1; return [v[0] / l, v[1] / l]; };
  var slot = function (rec, k) { for (var i = 0; i < rec.slots.length; i++) if (rec.slots[i].kind === k) return rec.slots[i]; return null; };

  var lay = function (o, rec) {
    var S = o.site || {}, ax = unit2(S.axis || [0, 1]), pp = [-ax[1], ax[0]], w = num(S.width, T.width);
    var x0 = num(S.x, 0), z0 = num(S.z, 0), wind = S.wind ? unit2(S.wind) : null;
    var inland = !wind || wind[0] * ax[0] + wind[1] * ax[1] >= 0;
    var by = {}; rec.slots.forEach(function (s) { by[s.kind] = s; });
    var at = function (s0, s1, lat, r, side) {
      var m = (s0 + s1) / 2;
      return {x: x0 + ax[0] * m + pp[0] * lat, z: z0 + ax[1] * m + pp[1] * lat, r: r == null ? (s1 - s0) / 2 : r, s0: s0, s1: s1, lat: lat, side: side || 0};
    };
    var segs = [];
    /* afloat */
    by.tribute.at = at(-T.skerry - 4, -T.skerry, w * 0.3, 2);
    if (!o.cagesAshore) { var cl = Math.max(4, by.cages.need.area / 4); by.cages.at = at(-T.cageOff - cl, -T.cageOff, -w * 0.2); }
    /* the waterline: the landing, its fence beside it, the berths along the shore beyond */
    var haz = rec.slots.filter(function (s) { return s.hazard; });
    var gap = haz.reduce(function (m, s) { return Math.max(m, s.hazard.gap || 0); }, 0);
    var s = 0, put = function (sl, len) { sl.at = at(s, s + len, 0); segs.push({id: sl.id, s0: s, s1: s + len}); s += len; };
    put(by.gate, Math.max(4, by.gate.need.area / 4));
    by.fence.at = at(0, 6, w / 2 - 4, 3, 1);
    put(by.mounts, Math.max(4, by.mounts.need.area / w));
    var calm = (o.cagesAshore ? [by.cages] : []).concat([by.store],
      rec.slots.filter(function (x) { return !x.required && !x.hazard; }));
    var live = [by.beds, by.boss, by.vault];
    var order = inland ? calm.concat(live, haz) : haz.concat(calm, live);
    order.forEach(function (sl, i) {
      var prev = i ? order[i - 1] : by.mounts;
      if (sl.hazard ? !prev.hazard : prev.hazard) s += gap;
      if (sl === by.boss && s < T.bossBack) s = T.bossBack;      /* the boss never sleeps at the waterline */
      put(sl, Math.max(4, sl.need.area / w));
    });
    by.lookouts.at = at(0, s, w / 2, 0, 2);
    return {from: [x0, z0], axis: ax, perp: pp, width: w, length: s, segments: segs, inland: inland};
  };

  var COVE_RULES = {
    berths: function (rec, o) {
      var m = slot(rec, 'mounts'), H = rec.hulls || [], f = [], seen = {};
      if (!m) return ['no berths'];
      if (m.need.berths !== H.length) f.push('the cove berths ' + m.need.berths + ' hulls, not ' + H.length);
      H.forEach(function (h) { if (seen[h.id]) f.push('hull ' + h.id + ' is listed twice'); seen[h.id] = true;
        if (!(h.len > 0 && h.beam > 0)) f.push('hull ' + h.id + ' has no size'); });
      if (rec.census.total > 0 && !H.length) f.push('a manned cove has no boat');
      return f;
    },
    strand: function (rec, o) {
      if (rec.form !== 'cove') return [];
      var f = [], g = slot(rec, 'gate'), m = slot(rec, 'mounts'), b = slot(rec, 'boss'), v = slot(rec, 'vault'), t = slot(rec, 'tribute');
      if (!(g.at.s0 <= 1e-6)) f.push('the landing is not on the waterline');
      if (!(m.at.s0 <= g.at.s1 + 1e-6)) f.push('the berths are not at the water');
      if (b.at.s0 < T.bossBack - 1e-6) f.push('the boss is at the waterline (' + b.at.s0.toFixed(1) + ' m up)');
      if (v.at.s0 < b.at.s0 - 1e-6) f.push('the vault is nearer the water than the boss');
      if (!(t.at.s1 <= 0)) f.push('the tribute post is not afloat');
      if (!(o && o.cagesAshore) && !(slot(rec, 'cages').at.s1 <= 0)) f.push('the cages are not afloat');
      return f;
    },
    faces: function (rec) {
      var f = [];
      rec.slots.forEach(function (s) {
        if (!s.face) return;
        if (!s.face.key && s.face.fill === 'piece') f.push(s.kind + "'s face has no key");
        if (rec.masked && s.at && s.at.side !== 2 && s.at.s1 > 0 && s.at.s0 < T.front && s.kind !== 'gate' && s.kind !== 'mounts')
          f.push(s.kind + ' wears a face in the front row, ' + s.at.s0.toFixed(1) + ' m up');
      });
      if (rec.stage === 'unmasked' && rec.masked) f.push('an unmasked cove still wears its faces');
      return f;
    }
  };
  var validate = function (rec, o) {
    var f = KCAMP.outlawHQ.validate(rec, o);
    Object.keys(COVE_RULES).forEach(function (k) { COVE_RULES[k](rec, o).forEach(function (m) { f.push(k + ': ' + m); }); });
    return f;
  };

  KCAMP.pirateCove = function (o) {
    var hulls = (o.hulls || []).map(function (h) { return {id: h.id, kind: h.kind, len: h.len, beam: h.beam}; });
    var stages = {}; Object.keys(T.stages).forEach(function (k) { stages[k] = T.stages[k]; });
    Object.keys(o.stages || {}).forEach(function (k) { stages[k] = o.stages[k]; });
    var q = {}; Object.keys(o).forEach(function (k) { q[k] = o[k]; });
    q.stages = stages; q.site = {form: 'open', x: num((o.site || {}).x, 0), z: num((o.site || {}).z, 0), wind: (o.site || {}).wind};
    q.lookouts = num(o.lookouts, 2);
    var rec = KCAMP.outlawHQ(q);
    rec.form = 'cove';
    rec.hulls = hulls;
    /* the berths: one a hull, sized by the hull with room to haul it up */
    var m = slot(rec, 'mounts');
    m.need = {berths: hulls.length, hulls: hulls.map(function (h) { return h.id; }), mounts: 0,
              area: Math.max(T.berthPad * 20, hulls.reduce(function (a, h) { return a + (h.len + 4) * (h.beam + 2 * T.berthPad); }, 0))};
    var faces = o.faces || {}, anyFace = Object.keys(faces).length > 0;
    rec.slots.forEach(function (s) { if (faces[s.kind]) s.face = faces[s.kind]; });
    rec.masked = o.masked != null ? !!o.masked : anyFace && rec.stage !== 'unmasked';
    rec.slots.forEach(function (s) { delete s.at; });
    rec.strand = lay(o, rec);
    rec.spine = null;
    var cs = {}; Object.keys(o).forEach(function (k) { cs[k] = o[k]; });
    cs.site = {form: 'cove', x: rec.strand.from[0], z: rec.strand.from[1], wind: (o.site || {}).wind};
    rec.faults = validate(rec, cs);
    delete rec.error; if (rec.faults.length) rec.error = rec.faults[0];
    return rec;
  };
  KCAMP.pirateCove.TUNE = T;
  KCAMP.pirateCove.RULES = COVE_RULES;
  KCAMP.pirateCove.validate = function (rec, o) {
    var cs = {}; Object.keys(o || {}).forEach(function (k) { cs[k] = o[k]; });
    cs.site = {form: 'cove', x: rec.strand ? rec.strand.from[0] : 0, z: rec.strand ? rec.strand.from[1] : 0, wind: o && o.site && o.site.wind};
    return validate(rec, cs);
  };
  /* a masked cove found out: the same slots, the faces off (the hidden fills are what a raid on it meets) */
  KCAMP.pirateCove.unmask = function (rec) {
    var r = JSON.parse(JSON.stringify(rec));
    r.masked = false; r.stage = rec.stage === 'shattered' ? 'shattered' : 'unmasked';
    return r;
  };
})();
