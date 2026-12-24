/* ==================== core/camp 52: the outlaw HQ programme (plain data, [G data]) ==================== */
/* core/camp/PLAN-OUTLAW-HQ.md, the shared contract of the bandit-faction camp kits (BF-04 Reivers, BF-05 Salt-Thirsters,
   BF-06 Glass-Eaters, BF-07 Tin-Skulls, BF-11 Widdershins; core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md section 1): a
   faction's fortified HQ of 60 to 150 as a programme of slots, each sized off the census, filled by a kit's piece or a
   room of a kit's house, and laid on its ground. Opt-in: it adds no KCAMP.CULTURES row and changes no other call; it reads
   KCAMP.lookout (50-camp-outlaw.js) only when it is called with a road.

     KCAMP.outlawHQ(o) -> {id, faction, stage, form, census:{total, roles}, slots:[...], spine, lookouts, faults, error?}
       o.id, o.world      the HQ's stable id and the world seed (every draw is KRAND.hash of KCAMP.seedOf(world, 'hq:' + id))
       o.faction          'BF-06' ...; o.prefix the kit's key prefix ('ge_'), used for default piece keys
       o.stage            'foothold' 60-80 | 'established' 80-120 | 'surge' 120-150 | 'bought-back' (as established: the
                          band is still there, now on contract) | 'shattered' (0: the HQ stands empty, every slot kept so
                          the ruin can be drawn) | a faction's own end state named in o.stages {name: [lo, hi]}
       o.census           a number (the total) or {total?, roles?} to override the draw; roles given are kept, the rest dealt
       o.captives         the ransom count (default 8% of the total, at least 2 while anyone is there)
       o.site             {form: 'open' | 'canyon' | 'shell', x, z (the yard's centre, or the canyon's mouth / the shell's mouth),
                           axis [x, z] (canyon: mouth to head), length (canyon, m), width (canyon floor, m; default 40),
                           wind [x, z] (the way the wind blows TO; default none: gaps are then kept but not "downwind")}
       o.shell            [{id, area (m2), h, openings, at? {x, z}}]: the bays of a found structure (shell form)
       o.kit              [{kind ('ge_retort': prefixed, never a required kind), need? {area, ...}, hazard? {kind, gap},
                            fill?}]: the kit's optional slots
       o.fills            {kind: {fill: 'piece', key} | {fill: 'room', house, room}}: the kit's fills for required slots
                          (a missing one defaults to a piece keyed o.prefix + kind; vault 'ol_cache', cages 'ol_cage')
       o.goods            {good: kg} added to the store (the kit's own goods: naphtha, salt, silk ...); o.density {good: kg/m3}
       o.storeDays        days of water and grain the store holds (default 14)
       o.vaultKg          silver and valuables in the vault (default 1.5 kg a head, guess)
       o.mountsPer        mounts a rider (default 0.5)
       o.lookouts         2 or 3 (default drawn); with o.road and o.ground, KCAMP.lookout places them
       o.hazards          {kind: {kind, gap}} overrides; the forge carries {kind: 'fire', gap: 20} unless a kit says otherwise
                          (forge: false for a bench with no fire)
       o.containers       {slotId: [{good, cap_kg, cap_m3, n}]}: the containers a kit draws; with them the store and vault
                          rule checks each good's need against min(cap_kg, cap_m3 x density) x n (godot/krator/CARGO.md)
       o.absent           {kind: why}: a required slot the faction has no such thing for (only cages, fence, tribute and
                          mounts may be absent: KCAMP.outlawHQ.MAY_BE_ABSENT). Its fill is {fill: 'none', why}, it is not
                          laid, and the rule 'absent' holds it to its need being nothing (no captives, no mounts). BF-13
                          the Goldclaws take no captives, never trade, keep no toll and go on foot (kits/lizardmen/PLAN-GOLDCLAWS.md)
       o.castes           {caste: n}: a non-human census by caste, kept on census.castes beside the roles (which the kit
                          gives in o.census.roles); the rule 'castes' holds them to the total
       o.vault            [[good, kg], ...]: what the vault holds instead of silver (default [['silver', vaultKg x total]])
       o.areas            {kind: m2}: a slot's floor at least this (the kit's piece's own footprint, when it is bigger than
                          the need: BF-13's coil of tents)
       o.water, o.grain   kg a head a day the store keeps (defaults TUNE.water, TUNE.grain; 0 for a band on a stream)
       o.herd             a KCAMP.herd ledger (core/camp/herd/57-camp-herd.js; BF-14 the Ifrilen, kits/eastern-abyssal/
                          PLAN-IFRILEN.md): the mounts slot holds the ledger's penned head (not riders x mountsPer) on its
                          pens' area (each beast's footprint, not TUNE.area.mount), and the store keeps the herd's feed a day
                          (ledger.feed {good: kg}) for storeDays; the rule 'herd' holds the slot to the ledger

     A slot: {id ('<hq>:<kind>'), kind, required, need {beds, captives, mounts, n, area, goods [{good, kg, m3, density}]},
              fill, hazard?, at {x, z, r, s0?, s1?, side?, bay?}}
     KCAMP.outlawHQ.validate(rec, o) -> [fault...]: the plain rules (also run by outlawHQ; the first fault is rec.error)
     KCAMP.outlawHQ.RULES {name: function (rec, o) -> [fault...]}, KCAMP.outlawHQ.REQUIRED, KCAMP.outlawHQ.TUNE,
     KCAMP.outlawHQ.holds(goods, containers, density) -> {ok, over:[{good, kg, cap}]}

   Numbers marked (guess) in TUNE are first guesses, to be measured when a kit draws an HQ. */
(function () {
  'use strict';
  var REQUIRED = ['boss', 'vault', 'store', 'cages', 'fence', 'forge', 'beds', 'mounts', 'lookouts', 'gate', 'tribute'];
  var T = {
    stages: {foothold: [60, 80], established: [80, 120], surge: [120, 150], 'bought-back': [80, 120], shattered: [0, 0],
             reforming: [0, 0]},                                    /* reforming: a broken detachment's HQ, empty till it is sent again */
    captiveShare: 0.08, minCaptives: 2,
    water: 10, grain: 0.6, storeDays: 14,                        /* kg a head a day (guess) */
    vaultKg: 1.5, mountsPer: 0.5, forgeGap: 20,
    density: {water: 1000, grain: 750, salt: 1200, silver: 2600, gold: 19300, sulfur: 1100, fireclay: 1200, naphtha: 700, kerosene: 800},
    area: {boss: 40, vault: 12, fence: 20, forge: 25, gate: 6, tribute: 4, bed: 3.5, captive: 2.5, mount: 6, kit: 30},
    stack: 1.5,                                                  /* m a store is stacked (its floor = m3 / stack x 1.5 aisle) */
    canyonWidth: 40, yardPad: 4
  };
  var DEFAULT_KEY = {vault: 'ol_cache', cages: 'ol_cage'};
  var MAY_BE_ABSENT = ['cages', 'fence', 'tribute', 'mounts'];
  var absentOf = function (o, k) { var a = o && o.absent; return a && a[k] != null && MAY_BE_ABSENT.indexOf(k) >= 0 ? String(a[k]) : null; };
  var isNone = function (s) { return s && s.fill && s.fill.fill === 'none'; };
  var num = function (x, d) { return x == null ? d : x; };
  var round = function (x) { return Math.round(x); };

  var censusOf = function (o, u) {
    var stages = o.stages || {}, band = stages[o.stage] || T.stages[o.stage] || T.stages.established;
    var given = typeof o.census === 'number' ? {total: o.census} : (o.census || {});
    var total = given.total != null ? given.total : band[0] + Math.floor(u(1) * (band[1] - band[0] + 1));
    var R = given.roles || {}, r = {};
    if (total <= 0) { REQUIRED_ROLES.forEach(function (k) { r[k] = 0; }); return {total: 0, roles: r}; }
    r.boss = num(R.boss, 1);
    r.captives = num(R.captives, num(o.captives, Math.max(T.minCaptives, round(total * T.captiveShare))));
    r.lieutenants = num(R.lieutenants, Math.max(1, round(total / 25)));
    r.smiths = num(R.smiths, Math.max(1, round(total / 40)));
    r.cooks = num(R.cooks, Math.max(1, round(total / 30)));
    r.scouts = num(R.scouts, round(total * (0.08 + 0.04 * u(2))));
    r.followers = num(R.followers, round(total * (0.08 + 0.08 * u(3))));
    var used = r.boss + r.captives + r.lieutenants + r.smiths + r.cooks + r.scouts + r.followers;
    r.raiders = num(R.raiders, total - used);
    var sum = 0; REQUIRED_ROLES.forEach(function (k) { sum += r[k]; });
    return {total: total, roles: r, dealt: sum};
  };
  var REQUIRED_ROLES = ['boss', 'lieutenants', 'raiders', 'scouts', 'smiths', 'cooks', 'followers', 'captives'];

  var densityOf = function (o, g) { var d = o.density && o.density[g]; return d != null ? d : T.density[g]; };
  var goodsNeed = function (o, list) {
    return list.map(function (e) { var d = densityOf(o, e[0]); return {good: e[0], kg: e[1], density: d, m3: d ? e[1] / d : null}; });
  };

  var slotsOf = function (o, C, u) {
    var r = C.roles, total = C.total, pre = o.prefix || 'ol_', fills = o.fills || {}, hz = o.hazards || {};
    var riders = r.boss + r.lieutenants + r.raiders + r.scouts, days = num(o.storeDays, T.storeDays);
    var store = [['water', total * num(o.water, T.water) * days], ['grain', total * num(o.grain, T.grain) * days]];
    Object.keys(o.goods || {}).sort().forEach(function (g) { store.push([g, o.goods[g]]); });
    var H = o.herd;
    if (H && H.feed) Object.keys(H.feed).sort().forEach(function (g) { store.push([g, H.feed[g] * days]); });   /* the herd's feed */
    var nLook = o.lookouts != null ? o.lookouts : (u(4) < 0.5 ? 2 : 3);
    var need = {
      boss: {beds: 2}, vault: {goods: goodsNeed(o, o.vault || [['silver', num(o.vaultKg, T.vaultKg) * total]])},
      store: {goods: goodsNeed(o, store)}, cages: {captives: r.captives}, fence: {n: 1}, forge: {smiths: r.smiths},
      beds: {beds: total - r.captives},
      mounts: H ? {mounts: H.penned, pen: H.pen.area, herd: H.classes} : {mounts: round(riders * num(o.mountsPer, T.mountsPer))},
      lookouts: {n: nLook}, gate: {n: 1}, tribute: {n: 1}
    };
    var areaOf = function (k, n) {
      if (k === 'beds') return n.beds * T.area.bed;
      if (k === 'cages') return Math.max(1, n.captives) * T.area.captive;
      if (k === 'mounts') return n.pen != null ? n.pen : Math.max(1, n.mounts) * T.area.mount;
      if (k === 'store') return n.goods.reduce(function (s, g) { return s + (g.m3 || 0); }, 0) / T.stack * 1.5;
      if (k === 'lookouts') return 0;
      return T.area[k] || T.area.kit;
    };
    var out = REQUIRED.map(function (k) {
      var n = need[k], why = absentOf(o, k);
      if (why != null) { n.area = 0; return {id: o.id + ':' + k, kind: k, required: true, need: n, fill: {fill: 'none', why: why}}; }
      n.area = areaOf(k, n);
      if (o.areas && o.areas[k] != null) n.area = Math.max(n.area, o.areas[k]);   /* the kit's piece is bigger than the need */
      var s = {id: o.id + ':' + k, kind: k, required: true, need: n,
               fill: fills[k] || {fill: 'piece', key: DEFAULT_KEY[k] || pre + k}};
      if (k === 'forge') { if (hz.forge !== false) s.hazard = hz.forge || {kind: 'fire', gap: T.forgeGap}; }   /* false: a cold forge (BF-13's bench) */
      else if (hz[k]) s.hazard = hz[k];
      return s;
    });
    (o.kit || []).forEach(function (k) {
      var n = {}; Object.keys(k.need || {}).forEach(function (q) { n[q] = k.need[q]; });
      if (n.area == null) n.area = T.area.kit;
      if (o.areas && o.areas[k.kind] != null) n.area = Math.max(n.area, o.areas[k.kind]);
      var s = {id: o.id + ':' + k.kind, kind: k.kind, required: false, need: n, fill: k.fill || {fill: 'piece', key: k.kind}};
      if (k.hazard || hz[k.kind]) s.hazard = hz[k.kind] || k.hazard;
      out.push(s);
    });
    return out;
  };

  /* ---- the layouts. Every slot gets at {x, z, r}; a canyon slot also s0, s1 (metres along the spine from the mouth) */
  var unit2 = function (v) { var l = Math.hypot(v[0], v[1]) || 1; return [v[0] / l, v[1] / l]; };
  var radius = function (a) { return Math.sqrt(Math.max(a, 1) / Math.PI); };
  var gapOf = function (slots) { return slots.reduce(function (m, s) { return s.hazard ? Math.max(m, s.hazard.gap || 0) : m; }, 0); };
  var bedLike = function (s) { return s.kind === 'beds' || s.kind === 'boss'; };

  var layCanyon = function (o, slots) {
    var S = o.site, ax = unit2(S.axis || [1, 0]), w = num(S.width, T.canyonWidth), x0 = num(S.x, 0), z0 = num(S.z, 0);
    var wind = S.wind ? unit2(S.wind) : null, inward = !wind || wind[0] * ax[0] + wind[1] * ax[1] >= 0;
    var by = {}; slots.forEach(function (s) { if (!isNone(s)) by[s.kind] = s; });
    var haz = slots.filter(function (s) { return s.hazard; }), kitCalm = slots.filter(function (s) { return !s.required && !s.hazard; });
    var calm = ['mounts', 'cages', 'store'].map(function (k) { return by[k]; }).concat(by.forge && !by.forge.hazard ? [by.forge] : [], kitCalm);   /* a cold forge is calm */
    var live = [by.beds, by.boss, by.vault];
    /* mouth to head: gate and tribute first (the fence sits outside, before the gate), boss and vault toward the head; the
       hazard slots past a gap downwind of the beds: at the head when the wind blows in, else between the gate and the beds */
    var order = inward ? [by.gate, by.tribute].concat(calm, live, haz) : [by.gate, by.tribute].concat(haz, calm, live);
    var spine = [], s = 0, gap = gapOf(haz), placed = {};
    var put = function (sl, len) {
      var mid = s + len / 2;
      sl.at = {x: x0 + ax[0] * mid, z: z0 + ax[1] * mid, r: len / 2, s0: s, s1: s + len, side: 0};
      spine.push({id: sl.id, s0: s, s1: s + len}); s += len; placed[sl.id] = true;
    };
    if (by.fence) { by.fence.at = {x: x0 - ax[0] * 10, z: z0 - ax[1] * 10, r: radius(by.fence.need.area), s0: -14, s1: -6, side: 0};
      placed[by.fence.id] = true; }
    order.forEach(function (sl, i) {
      if (!sl || placed[sl.id]) return;
      var prev = order[i - 1];
      if (prev && (sl.hazard ? !prev.hazard : prev.hazard)) s += gap;        /* the fume gap between hazards and the rest */
      put(sl, Math.max(4, sl.need.area / w));
    });
    by.lookouts.at = {x: x0, z: z0, r: 0, s0: 0, s1: s, side: 2};           /* on the rims: KCAMP.lookout places the posts */
    return {spine: {from: [x0, z0], axis: ax, width: w, length: s, segments: spine, inward: inward, overrun: S.length != null && s > S.length}};
  };

  var layOpen = function (o, slots, centre) {
    var S = o.site, c = centre || [num(S.x, 0), num(S.z, 0)], wind = S.wind ? unit2(S.wind) : [0, 1];
    var haz = slots.filter(function (s) { return s.hazard && !s.at && !isNone(s); }), rest = slots.filter(function (s) { return !s.hazard && !s.at && s.kind !== 'lookouts' && !isNone(s); });
    var ring = Math.max(12, Math.sqrt(rest.reduce(function (a, s) { return a + s.need.area; }, 0)) * 0.9);
    /* the calm slots round the upwind half of a yard, the hazard slots downwind beyond the gap */
    var lay = function () {
      rest.forEach(function (sl, i) {
        var t = rest.length > 1 ? i / (rest.length - 1) : 0.5, ang = Math.PI * (0.5 + t), r = radius(sl.need.area);
        var ca = Math.cos(ang), sa = Math.sin(ang);              /* angle measured from the wind: 90 to 270 degrees is upwind */
        var dx = wind[0] * ca - wind[1] * sa, dz = wind[1] * ca + wind[0] * sa;
        sl.at = {x: c[0] + dx * (ring + r), z: c[1] + dz * (ring + r), r: r};
      });
    };
    var clash = function () { for (var i = 0; i < rest.length; i++) for (var j = i + 1; j < rest.length; j++) {
      var a = rest[i].at, b = rest[j].at; if (Math.hypot(a.x - b.x, a.z - b.z) < a.r + b.r) return true; } return false; };
    lay();
    /* a yard whose slots are unequal (a kit's piece far bigger than the rest) widens its ring until no two slots touch; a yard
       that never clashed is laid exactly as before */
    for (var grow = 0; grow < 40 && clash(); grow++) { ring *= 1.1; lay(); }
    var reach = ring;        /* past every calm slot already laid (the yard's ring, or the shell's bays at its mouth) */
    slots.forEach(function (s) { if (s.at && !s.hazard && s.kind !== 'lookouts') reach = Math.max(reach, Math.hypot(s.at.x - c[0], s.at.z - c[1]) + s.at.r); });
    haz.forEach(function (sl, i) {
      var r = radius(sl.need.area), off = (i - (haz.length - 1) / 2) * (r * 2 + T.yardPad), d = reach + (sl.hazard.gap || 0) + r + T.yardPad;
      sl.at = {x: c[0] + wind[0] * d - wind[1] * off, z: c[1] + wind[1] * d + wind[0] * off, r: r};
    });
    slots.forEach(function (sl) { if (sl.kind === 'lookouts' && !sl.at) sl.at = {x: c[0], z: c[1], r: 0, side: 2}; });
    return {spine: null};
  };

  var layShell = function (o, slots) {
    var bays = (o.shell || []).map(function (b) { return {b: b, left: b.area}; });
    /* required slots before kit slots, the biggest first, each into the smallest bay that holds it; a hazard slot goes into
       a bay only when that bay has a position and the gap holds, else outside with the overflow */
    var want = slots.filter(function (s) { return s.kind !== 'lookouts' && s.kind !== 'fence' && s.kind !== 'tribute' && !isNone(s); })
      .sort(function (a, b) { return (b.required - a.required) || (b.need.area - a.need.area) || (a.id < b.id ? -1 : 1); });
    var inBay = [];
    want.forEach(function (sl) {
      var fit = bays.filter(function (x) { return x.left >= sl.need.area; }).sort(function (a, b) { return a.left - b.left || (a.b.id < b.b.id ? -1 : 1); });
      for (var i = 0; i < fit.length; i++) {
        var x = fit[i];
        if (sl.hazard) {
          if (!x.b.at) continue;
          var near = inBay.some(function (q) { return bedLike(q.sl) && q.bay.at && Math.hypot(q.bay.at.x - x.b.at.x, q.bay.at.z - x.b.at.z) < sl.hazard.gap; });
          if (near) continue;
        }
        x.left -= sl.need.area;
        sl.at = {x: x.b.at ? x.b.at.x : num(o.site.x, 0), z: x.b.at ? x.b.at.z : num(o.site.z, 0), r: radius(sl.need.area), bay: x.b.id};
        inBay.push({sl: sl, bay: x.b}); return;
      }
    });
    layOpen(o, slots, [num(o.site.x, 0), num(o.site.z, 0)]);              /* the overflow in a yard round the shell's mouth */
    return {spine: null};
  };

  /* ---- the rules: each returns the faults it finds (strings), [] when it holds */
  var holds = function (goods, containers, o) {
    var over = [];
    (goods || []).forEach(function (g) {
      var cap = 0;
      (containers || []).forEach(function (c) {
        if (c.good !== g.good) return;
        var d = g.density, byVol = c.cap_m3 != null && d ? c.cap_m3 * d : Infinity, byKg = c.cap_kg != null ? c.cap_kg : Infinity;
        cap += Math.min(byKg, byVol) * num(c.n, 1);
      });
      if (g.kg > cap + 1e-9) over.push({good: g.good, kg: g.kg, cap: cap});
    });
    return {ok: !over.length, over: over};
  };
  var distance = function (a, b) {
    if (a.at.s0 != null && b.at.s0 != null && a.at.side !== 2 && b.at.side !== 2)
      return Math.max(a.at.s0 - b.at.s1, b.at.s0 - a.at.s1);
    return Math.hypot(a.at.x - b.at.x, a.at.z - b.at.z) - a.at.r - b.at.r;
  };
  var RULES = {
    filled: function (rec) {
      var f = [], by = {}; rec.slots.forEach(function (s) { by[s.kind] = s; });
      REQUIRED.forEach(function (k) {
        var s = by[k];
        if (!s) f.push('no ' + k + ' slot');
        else if (isNone(s)) { if (!(s.fill.why && MAY_BE_ABSENT.indexOf(k) >= 0)) f.push(k + ' is absent without a reason it may be'); }
        else if (!s.fill || !(s.fill.fill === 'piece' ? s.fill.key : s.fill.fill === 'room' && s.fill.house && s.fill.room)) f.push(k + ' has no fill');
        else if (!s.at) f.push(k + ' is not laid');
      });
      return f;
    },
    kinds: function (rec) {
      var f = [], seen = {};
      rec.slots.forEach(function (s) {
        if (seen[s.kind]) f.push('two ' + s.kind + ' slots'); seen[s.kind] = true;
        if (!s.required && (REQUIRED.indexOf(s.kind) >= 0 || !/^[a-z]+_[a-z0-9_]+$/.test(s.kind))) f.push('kit slot ' + s.kind + ' is not kit-prefixed');
      });
      return f;
    },
    census: function (rec) {
      var c = rec.census, f = [], sum = 0;
      REQUIRED_ROLES.forEach(function (k) { if (!(c.roles[k] >= 0)) f.push('role ' + k + ' is ' + c.roles[k]); sum += c.roles[k] || 0; });
      if (sum !== c.total) f.push('the roles sum to ' + sum + ', not ' + c.total);
      return f;
    },
    beds: function (rec) {
      var c = rec.census, b = slot(rec, 'beds'), g = slot(rec, 'cages'), f = [];
      if (b && b.need.beds !== c.total - c.roles.captives) f.push('beds sleep ' + b.need.beds + ', not ' + (c.total - c.roles.captives));
      if (g && g.need.captives !== c.roles.captives) f.push('cages hold ' + g.need.captives + ', not ' + c.roles.captives);
      return f;
    },
    stores: function (rec, o) {
      var f = [], C = (o && o.containers) || null;
      if (!C) return f;
      rec.slots.forEach(function (s) {
        if (!s.need.goods || !C[s.id]) return;
        s.need.goods.forEach(function (g) { if (!g.density) f.push(s.kind + ': ' + g.good + ' has no density'); });
        holds(s.need.goods, C[s.id]).over.forEach(function (x) { f.push(s.kind + ' holds ' + x.kg.toFixed(0) + ' kg of ' + x.good + ' in containers for ' + x.cap.toFixed(0)); });
      });
      return f;
    },
    hazards: function (rec, o) {
      var f = [], wind = o && o.site && o.site.wind ? unit2(o.site.wind) : null;
      var beds = rec.slots.filter(bedLike);
      rec.slots.forEach(function (h) {
        if (!h.hazard || !h.at) return;
        beds.forEach(function (b) {
          if (!b.at) return;
          var d = distance(h, b);
          if (d < (h.hazard.gap || 0) - 1e-6) f.push(h.kind + ' is ' + d.toFixed(1) + ' m from ' + b.kind + ', under its ' + h.hazard.gap + ' m gap');
          if (wind && (h.at.x - b.at.x) * wind[0] + (h.at.z - b.at.z) * wind[1] <= 0) f.push(h.kind + ' is upwind of ' + b.kind);
        });
      });
      return f;
    },
    canyon: function (rec) {
      if (rec.form !== 'canyon') return [];
      var f = [], s = function (k) { var x = slot(rec, k); return x && x.at ? x.at.s0 : null; };
      var mouth = Math.max(s('gate'), s('tribute')), head = Math.min(s('boss'), s('vault'));
      if (s('tribute') != null && !(s('gate') <= s('tribute'))) f.push('the tribute is before the gate');
      rec.slots.forEach(function (x) {
        if (x.kind === 'gate' || x.kind === 'tribute' || x.kind === 'fence' || x.kind === 'lookouts' || !x.at || isNone(x)) return;
        if (x.at.s0 < mouth) f.push(x.kind + ' is between the mouth and the gate');
      });
      ['mounts', 'cages', 'store', 'beds'].forEach(function (k) { if (s(k) != null && s(k) > head) f.push(k + ' is past the boss and the vault, toward the head'); });
      if (rec.spine && rec.spine.overrun) f.push('the slot is too short: ' + rec.spine.length.toFixed(0) + ' m laid');
      return f;
    },
    absent: function (rec, o) {
      /* an absent slot needs nothing: an HQ that takes captives or keeps mounts must cage and pen them; and only the four
         that may be absent are */
      var f = [];
      Object.keys((o && o.absent) || {}).sort().forEach(function (k) { if (MAY_BE_ABSENT.indexOf(k) < 0) f.push(k + ' may not be absent'); });
      rec.slots.forEach(function (s) {
        if (!isNone(s)) return;
        if (s.need.captives) f.push(s.kind + ' is absent but ' + s.need.captives + ' captives need it');
        if (s.need.mounts) f.push(s.kind + ' is absent but ' + s.need.mounts + ' mounts need it');
      });
      return f;
    },
    herd: function (rec, o) {
      /* with a herd ledger the mounts slot pens the ledger's penned head on its pens' area, and the ledger itself holds */
      var H = o && o.herd; if (!H) return [];
      var s = slot(rec, 'mounts'), f = [];
      if (!s || isNone(s)) return ['a herd of ' + H.penned + ' has no mounts slot'];
      if (s.need.mounts !== H.penned) f.push('the mounts slot pens ' + s.need.mounts + ', the herd ' + H.penned);
      if (s.need.area < H.pen.area) f.push('the pens are ' + Math.round(s.need.area) + ' m2, the herd needs ' + Math.round(H.pen.area));
      (H.faults || []).forEach(function (m) { f.push(m); });
      return f;
    },
    castes: function (rec) {
      var c = rec.census.castes; if (!c) return [];
      var sum = 0, f = [];
      Object.keys(c).forEach(function (k) { if (!(c[k] >= 0)) f.push('caste ' + k + ' is ' + c[k]); sum += c[k] || 0; });
      if (sum !== rec.census.total) f.push('the castes sum to ' + sum + ', not ' + rec.census.total);
      return f;
    },
    shell: function (rec, o) {
      if (rec.form !== 'shell' || !(o && o.shell && o.shell.length)) return [];
      /* no required slot outside while a bay it would fit stands empty enough */
      var left = {}; o.shell.forEach(function (b) { left[b.id] = b.area; });
      rec.slots.forEach(function (s) { if (s.at && s.at.bay) left[s.at.bay] -= s.need.area; });
      var f = [];
      rec.slots.forEach(function (s) {
        if (!s.required || s.hazard || !s.at || s.at.bay || s.kind === 'lookouts' || s.kind === 'fence' || s.kind === 'tribute') return;
        Object.keys(left).forEach(function (b) { if (left[b] >= s.need.area) f.push(s.kind + ' is outside while bay ' + b + ' has room'); });
      });
      return f;
    }
  };
  var slot = function (rec, k) { for (var i = 0; i < rec.slots.length; i++) if (rec.slots[i].kind === k) return rec.slots[i]; return null; };
  var validate = function (rec, o) {
    var f = [];
    Object.keys(RULES).forEach(function (k) { RULES[k](rec, o).forEach(function (m) { f.push(k + ': ' + m); }); });
    return f;
  };

  KCAMP.outlawHQ = function (o) {
    var seed = KCAMP.seedOf(o.world, 'hq:' + o.id);
    var u = function () { return KRAND.unit(KRAND.hash.apply(null, [seed].concat([].slice.call(arguments)))); };
    var form = (o.site && o.site.form) || 'open';
    var C = censusOf(o, u), slots = slotsOf(o, C, u), lay;
    if (form === 'canyon') lay = layCanyon(o, slots);
    else if (form === 'shell') lay = layShell(o, slots);
    else lay = layOpen(o, slots);
    var rec = {id: o.id, faction: o.faction || null, stage: o.stage || 'established', form: form,
               census: o.castes ? {total: C.total, roles: C.roles, castes: o.castes} : {total: C.total, roles: C.roles}, slots: slots, spine: lay.spine, lookouts: []};
    var L = slot(rec, 'lookouts');
    if (L && o.road && o.ground && typeof KCAMP.lookout === 'function') {
      rec.lookouts = KCAMP.lookout({road: o.road, ground: o.ground, cover: o.cover, box: o.box, candidates: o.candidates,
                                    n: L.need.n, world: o.world, id: o.id + ':look'});
    }
    rec.faults = validate(rec, o);
    if (rec.faults.length) rec.error = rec.faults[0];
    return rec;
  };
  KCAMP.outlawHQ.REQUIRED = REQUIRED;
  KCAMP.outlawHQ.ROLES = REQUIRED_ROLES;
  KCAMP.outlawHQ.MAY_BE_ABSENT = MAY_BE_ABSENT;
  KCAMP.outlawHQ.TUNE = T;
  KCAMP.outlawHQ.RULES = RULES;
  KCAMP.outlawHQ.validate = function (rec, o) { return validate(rec, o); };
  KCAMP.outlawHQ.holds = function (goods, containers) { return holds(goods, containers); };
})();
