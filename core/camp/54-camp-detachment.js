/* ==================== core/camp 54: sponsored detachments, their ambushes and their reform (plain data, [G data]) ==================== */
/* kits/lizardmen/PLAN-GOLDCLAWS.md section 5 (Travis, 2026-12-14: "a guerilla Lizardman detachment that preys on the gold
   trains of Xanadu. this group is sponsored by the Lizardmen and if destroyed, they will attempt to reform it within a
   month's time"). A detachment is not an outlaw band: a state sends it, supplies it, sizes it and, when it is broken, sends
   it again. BF-13 the Goldclaws are the first; the record is generic (a sponsor, a prey, a leader who returns).

   Opt-in: loading this adds no KCAMP.CULTURES row and changes no other call. Every draw is KRAND of a seed named by the
   detachment's id, its incarnation and the day: no draw order.

     KCAMP.detachment(spec) -> rec
       spec {id, world, name, faction, sponsor {polity, seat}, prey {roads [id], goods [good], past (the share of the leg a
             train must have gone before it is in their country: 0.5 = below sea level on the Gihon road)},
             leader {id, caste, flaw}, castes {caste: [lo, hi]} (odd counts drawn; default KCAMP.DETACH.castes), sites
             [{id, x, z}] (the HQ candidates), day (the day it is first sent: 0), tune {...} (KCAMP.DETACH overrides)}
     rec {id, kind: 'detachment', name, faction, sponsor, prey, leader {id, caste, flaw, incarnation}, state 'active' |
          'reforming' | 'withdrawn', stage 'established' | 'surge', census {total, castes, start}, morale, hq {site, burned
          [{site, day}]}, hoard {now, taken, carried, recovered} (kg by good), memory {killers [id]}, breaks [{day, cause, by}],
          reforms [{day, incarnation, site, stage, broke, tries}], reprisals [{day, against}], log [...], lastAmbush,
          lastTake, tries (ambushes since the last take), reformAt, nextCheck, failWeeks, lostUntil}

     KCAMP.detachment.strength(rec) -> the band's fighting strength (men-equivalents x morale); an ambush strikes with
                                                 KCAMP.DETACH.party of it
     KCAMP.detachment.pick(rec, trains, day) -> the train it strikes or null. trains [{id, goods {good: kg}, guard, escort?
                                                 (the unit's id), warned?, changed?}]; FORESIGHT: the most of its prey goods,
                                                 never a train whose plan was changed on the road (the Lie)
     KCAMP.detachment.ambush(rec, train, day) -> {outcome 'repulsed' | 'skirmish' | 'success', ratio, take {good: kg}, lost
                                                 {caste: n}, escortDead}; books the take into the hoard and the losses
     KCAMP.detachment.lose(rec, dead {caste: n}, day, by) -> rec.state (broken when 60 % of the incarnation's start is dead)
     KCAMP.detachment.breakUp(rec, day, cause 'hq' | 'leader' | 'casualties', by) -> {recovered {good: kg}} (the victor
                                                 takes the hoard on 'hq' and 'leader'); schedules the reform
     KCAMP.detachment.tick(rec, day, W) -> the state after the day. W {spare (castes) -> bool (the sponsor can send them),
                                                 preyKg (d0, d1) -> kg of prey goods that moved on its roads,
                                                 punitive (day) -> bool (the sponsor's seat is under a punitive expedition),
                                                 hostStruck (d0, d1) -> bool (the hospice was struck in the window)}
     KCAMP.detachment.validate(rec) -> [fault...]: the hoard conserved, castes summing to the census, every first-try reform
                                                 21-30 days after its break, no reform on a site burned within 180 days
     KCAMP.DETACH: the tune. Numbers marked (guess) are first guesses, from the plan's defaults. */
(function () {
  'use strict';
  var D = KCAMP.DETACH = {
    castes: {interpreter: [1, 1], bulwark: [5, 7], line: [33, 51], drover: [13, 21], maker: [3, 5], tender: [1, 3]},
    fight: {interpreter: 1, bulwark: 2, line: 1, drover: 0.3, maker: 0, tender: 0},   /* a body in the line, by size (guess) */
    arms: 3.4,                    /* each the match of 3.4 men (PLAN-LIZARDMEN.md Z4, "a tad stronger") */
    party: 0.35,                  /* the share of the band that strikes; the rest keep the HQ and haul (guess) */
    surprise: 1.5,                /* an ambush they chose, unwarned (guess); a Flashing Eye warning takes it away */
    surgeK: 1.25, surgeMax: 111,  /* broken twice in escalateWindow: the line and the drovers x surgeK, at most surgeMax */
    reformMin: 21, reformSpan: 10, failWeeks: 4, seasonDays: 91.25,
    brokenShare: 0.6, gapDays: 10, minPrey: 20, preyWindow: 90, quiet: 90, burnDays: 180,
    escalateN: 2, escalateWindow: 120, lostDays: 365,
    loss: {repulsed: [0.1, 0.3], skirmish: [0.02, 0.05], success: [0.01, 0.03]},
    escort: {repulsed: 0.05, skirmish: 0.15, success: 0.6},                      /* the escort's share dead (guess) */
    take: {repulsed: 0, skirmish: 0.5, success: 1}
  };
  var CASTE_ORDER = ['interpreter', 'bulwark', 'line', 'drover', 'maker', 'tender'];
  var num = function (x, d) { return x == null ? d : x; };
  var tuneOf = function (rec) { return rec._tune || D; };
  var u = function (rec, name) {
    var ints = [].slice.call(arguments, 2).map(function (x) { return Math.floor(x) | 0; });
    return KRAND.unit(KRAND.hash.apply(null, [KRAND.child(rec._seed, name)].concat(ints)));
  };
  var add = function (m, g, kg) { m[g] = (m[g] || 0) + kg; };
  var sum = function (m) { var s = 0; Object.keys(m || {}).forEach(function (k) { s += m[k]; }); return s; };
  var oddIn = function (lo, hi, x) { if (lo === hi) return lo; var n = Math.floor((hi - lo) / 2) + 1; return lo + 2 * Math.min(n - 1, Math.floor(x * n)); };

  var drawCensus = function (rec, stage) {
    var T = tuneOf(rec), C = rec._castes, c = {}, inc = rec.leader.incarnation;
    CASTE_ORDER.forEach(function (k, i) { if (C[k]) c[k] = oddIn(C[k][0], C[k][1], u(rec, 'census', inc, i)); });
    if (stage === 'surge') {
      ['line', 'drover'].forEach(function (k) { if (c[k]) { var v = Math.round(c[k] * T.surgeK); c[k] = v % 2 ? v : v + 1; } });
      var over = sum(c) - T.surgeMax;
      if (over > 0) c.line -= over % 2 ? over + 1 : over;                 /* trim the line, keeping it odd */
    }
    var t = sum(c);
    return {total: t, castes: c, start: t};
  };
  var pickSite = function (rec, day) {
    var T = tuneOf(rec), burnt = function (s) { return rec.hq.burned.some(function (b) { return b.site === s.id && day - b.day < T.burnDays; }); };
    var ok = (rec._sites || []).filter(function (s) { return !burnt(s); });
    if (!ok.length) return null;
    return ok[Math.floor(u(rec, 'site', rec.leader.incarnation, day) * ok.length)].id;
  };

  KCAMP.detachment = function (spec) {
    var T = Object.assign({}, D, spec.tune || {});
    var rec = {id: spec.id, kind: 'detachment', name: spec.name || spec.id, faction: spec.faction || null,
      sponsor: spec.sponsor || null, prey: Object.assign({roads: [], goods: [], past: 0}, spec.prey || {}),
      leader: Object.assign({incarnation: 1}, spec.leader || {}), state: 'active', stage: 'established', morale: 1,
      hq: {site: null, burned: []}, hoard: {now: {}, taken: {}, carried: {}, recovered: {}}, memory: {killers: []},
      breaks: [], reforms: [], reprisals: [], log: [], lastAmbush: null, lastTake: num(spec.day, 0), tries: 0,
      reformAt: null, nextCheck: null, failWeeks: 0, lostUntil: null, season: Math.floor(num(spec.day, 0) / T.seasonDays)};
    Object.defineProperty(rec, '_seed', {value: KCAMP.seedOf(spec.world, 'detachment:' + spec.id)});
    Object.defineProperty(rec, '_tune', {value: T});
    Object.defineProperty(rec, '_castes', {value: spec.castes || T.castes});
    Object.defineProperty(rec, '_sites', {value: spec.sites || []});
    rec.census = drawCensus(rec, 'established');
    rec.hq.site = pickSite(rec, num(spec.day, 0));
    return rec;
  };
  var X = KCAMP.detachment;
  X.strength = function (rec) {
    var T = tuneOf(rec), c = rec.census.castes, s = 0;
    Object.keys(c).forEach(function (k) { s += c[k] * num(T.fight[k], 0); });
    return s * T.arms * rec.morale;
  };
  X.pick = function (rec, trains, day) {
    var T = tuneOf(rec);
    if (rec.state !== 'active' || (rec.lastAmbush != null && day - rec.lastAmbush < T.gapDays)) return null;
    var prey = function (t) { var s = 0; rec.prey.goods.forEach(function (g) { s += (t.goods && t.goods[g]) || 0; }); return s; };
    var killers = rec.memory.killers;
    var c = (trains || []).filter(function (t) { return !t.changed && prey(t) > 0; }).sort(function (a, b) {
      return (prey(b) - prey(a)) || ((killers.indexOf(b.escort) >= 0) - (killers.indexOf(a.escort) >= 0)) || (a.id < b.id ? -1 : 1); });
    return c[0] || null;
  };
  X.ambush = function (rec, train, day) {
    var T = tuneOf(rec), guard = Math.max(1, num(train.guard, 0));
    var ratio = X.strength(rec) * T.party * (train.warned ? 1 : T.surprise) / guard, h = u(rec, 'roll', rec.leader.incarnation, day);
    var out = ratio < 0.6 ? 'repulsed' : ratio < 1.2 ? (h < 0.5 ? 'repulsed' : 'skirmish') : ratio < 2 ? (h < 0.3 ? 'skirmish' : 'success') : 'success';
    var take = {};
    rec.prey.goods.forEach(function (g) {
      var have = (train.goods && train.goods[g]) || 0, n = have * T.take[out];
      if (n > 0) { take[g] = n; add(rec.hoard.now, g, n); add(rec.hoard.taken, g, n); }
    });
    var lr = T.loss[out], share = lr[0] + (lr[1] - lr[0]) * u(rec, 'loss', rec.leader.incarnation, day);
    var lost = {}, c = rec.census.castes;
    ['line', 'bulwark'].forEach(function (k) { if (c[k]) { var n = Math.round(c[k] * T.party * share); if (n > 0) lost[k] = n; } });
    var R = {day: day, kind: 'ambush', train: train.id, outcome: out, ratio: ratio, take: take, lost: lost,
             escortDead: Math.round(guard * T.escort[out] * (0.5 + 0.5 * u(rec, 'dead', rec.leader.incarnation, day)))};
    rec.log.push(R); rec.lastAmbush = day; rec.tries++;
    if (sum(take) > 0) { rec.lastTake = day; rec.tries = 0; }
    if (out === 'repulsed') rec.morale = Math.max(0.5, rec.morale - 0.1);
    X.lose(rec, lost, day, train.escort || null);
    return R;
  };
  X.lose = function (rec, dead, day, by) {
    var T = tuneOf(rec), c = rec.census.castes;
    Object.keys(dead || {}).forEach(function (k) { var n = Math.min(c[k] || 0, dead[k]); c[k] = (c[k] || 0) - n; rec.census.total -= n; });
    if (rec.state === 'active' && rec.census.start - rec.census.total >= T.brokenShare * rec.census.start) X.breakUp(rec, day, 'casualties', by);
    return rec.state;
  };
  X.breakUp = function (rec, day, cause, by) {
    var T = tuneOf(rec), rec2 = {};
    if (rec.state !== 'active') return {recovered: rec2};
    if (cause === 'hq' || cause === 'leader') Object.keys(rec.hoard.now).forEach(function (g) {
      if (rec.hoard.now[g] > 0) { rec2[g] = rec.hoard.now[g]; add(rec.hoard.recovered, g, rec.hoard.now[g]); rec.hoard.now[g] = 0; } });
    if (rec.hq.site) rec.hq.burned.push({site: rec.hq.site, day: day});
    if (by && rec.memory.killers.indexOf(by) < 0) rec.memory.killers.push(by);
    rec.breaks.push({day: day, cause: cause, by: by || null});
    rec.state = 'reforming'; rec.census = {total: 0, castes: {}, start: 0}; rec.hq.site = null;
    rec.reformAt = day + T.reformMin + Math.floor(u(rec, 'reform', rec.leader.incarnation, day) * T.reformSpan);
    rec.nextCheck = rec.reformAt; rec.failWeeks = 0;
    rec.log.push({day: day, kind: 'broken', cause: cause, by: by || null, recovered: rec2, reformAt: rec.reformAt});
    return {recovered: rec2};
  };
  var reform = function (rec, day) {
    var T = tuneOf(rec), brk = rec.breaks[rec.breaks.length - 1];
    var recent = rec.breaks.filter(function (b) { return day - b.day <= T.escalateWindow; }).length;
    var stage = recent >= T.escalateN ? 'surge' : 'established';
    rec.leader.incarnation++;
    rec.stage = stage; rec.census = drawCensus(rec, stage); rec.morale = 1;
    rec.hq.site = pickSite(rec, day);
    rec.state = 'active'; rec.lastAmbush = null; rec.lastTake = day; rec.tries = 0;
    rec.reforms.push({day: day, incarnation: rec.leader.incarnation, site: rec.hq.site, stage: stage, broke: brk ? brk.day : null, tries: rec.failWeeks + 1});
    if (stage === 'surge' && brk && brk.by) rec.reprisals.push({day: day, against: brk.by});
    rec.reformAt = null; rec.nextCheck = null; rec.failWeeks = 0;
    rec.log.push({day: day, kind: 'reformed', incarnation: rec.leader.incarnation, site: rec.hq.site, stage: stage});
  };
  var gates = function (rec, day, W) {
    var T = tuneOf(rec), need = rec._castes, why = [];
    if (W.spare && !W.spare(need)) why.push('the sponsor cannot spare them');
    if (W.preyKg && W.preyKg(day - T.preyWindow, day) < T.minPrey) why.push('the prey is not worth it');
    if (W.punitive && W.punitive(day)) why.push('the sponsor is under a punitive expedition');
    if (pickSite(rec, day) == null) why.push('no site that is not burned');
    return why;
  };
  X.tick = function (rec, day, W) {
    var T = tuneOf(rec); W = W || {};
    var season = Math.floor(day / T.seasonDays);
    if (season !== rec.season) {                       /* the Coil carry: the hoard goes to the reliquary each season */
      rec.season = season;
      Object.keys(rec.hoard.now).forEach(function (g) { if (rec.hoard.now[g] > 0) { add(rec.hoard.carried, g, rec.hoard.now[g]);
        rec.log.push({day: day, kind: 'carried', good: g, kg: rec.hoard.now[g]}); rec.hoard.now[g] = 0; } });
    }
    if (rec.state === 'active') {
      if (rec.tries > 0 && day - rec.lastTake >= T.quiet) {   /* 90 days of ambushes that took nothing: recalled */
        rec.state = 'withdrawn'; rec.nextCheck = day + T.seasonDays; rec.census = {total: 0, castes: {}, start: 0}; rec.hq.site = null;
        rec.log.push({day: day, kind: 'recalled'});
      }
      return rec.state;
    }
    if (rec.nextCheck == null || day < rec.nextCheck) return rec.state;
    if (rec.state === 'reforming' && W.hostStruck) {
      var b = rec.breaks[rec.breaks.length - 1];
      if (b && W.hostStruck(b.day, day)) {               /* the host killed in the window: this incarnation is lost a year */
        rec.state = 'withdrawn'; rec.lostUntil = day + T.lostDays; rec.nextCheck = rec.lostUntil;
        rec.log.push({day: day, kind: 'host lost'}); return rec.state;
      }
    }
    if (rec.lostUntil != null && day < rec.lostUntil) { rec.nextCheck = rec.lostUntil; return rec.state; }
    var why = gates(rec, day, W);
    if (!why.length) { reform(rec, day); return rec.state; }
    rec.log.push({day: day, kind: 'held', why: why});
    if (rec.state === 'reforming') {
      rec.failWeeks++;
      if (rec.failWeeks >= T.failWeeks) { rec.state = 'withdrawn'; rec.nextCheck = day + T.seasonDays; }
      else rec.nextCheck = day + 7;
    } else rec.nextCheck = day + T.seasonDays;
    return rec.state;
  };
  X.validate = function (rec) {
    var T = tuneOf(rec), f = [];
    var goods = {}; ['now', 'taken', 'carried', 'recovered'].forEach(function (k) { Object.keys(rec.hoard[k]).forEach(function (g) { goods[g] = 1; }); });
    Object.keys(goods).forEach(function (g) {
      var t = rec.hoard.taken[g] || 0, s = (rec.hoard.now[g] || 0) + (rec.hoard.carried[g] || 0) + (rec.hoard.recovered[g] || 0);
      if (Math.abs(t - s) > 1e-6) f.push(g + ': taken ' + t.toFixed(2) + ' is not held + carried + recovered ' + s.toFixed(2));
    });
    if (sum(rec.census.castes) !== rec.census.total) f.push('the castes sum to ' + sum(rec.census.castes) + ', not ' + rec.census.total);
    rec.reforms.forEach(function (r) {
      if (r.broke == null) return;
      var d = r.day - r.broke;
      if (r.tries === 1 && (d < T.reformMin || d >= T.reformMin + T.reformSpan)) f.push('incarnation ' + r.incarnation + ' reformed ' + d + ' days after its break');
      if (d < T.reformMin) f.push('incarnation ' + r.incarnation + ' reformed before ' + T.reformMin + ' days');
      if (rec.hq.burned.some(function (b) { return b.site === r.site && b.day <= r.day && r.day - b.day < T.burnDays; })) f.push('incarnation ' + r.incarnation + ' reformed on ' + r.site + ', burned within ' + T.burnDays + ' days');
    });
    return f;
  };
  X.CASTES = CASTE_ORDER;
})();
