/* ==================== core/camp 55: raids at the record and abstract levels (plain data, [G data]) ==================== */
/* core/camp/PLAN.md section 6.1 (the owner's rules, 2026-10-26), first built for the Lizardmen's raids on the Marches
   (core/simulation/PROPOSAL-LIZARDMEN.md step Z4; the owner, 2026-11-17: "next step, implement raiding"). Pure functions of
   the two sides' numbers and a hash (KRAND.hash): no draws, no three.js, no DOM. A host (core/region/52-region-raid.js on the
   valley host) keeps the records and calls these:
     KCAMP.RAID                      the defaults: the caps, the outcome bands, the losses, the standing's floor and recovery
     KCAMP.raidStrength(r)           warriors x arms x mounts x morale (r: {warriors, arms (1), mounts (1), morale (1)})
     KCAMP.raidDefence(t)            the target's militia (a share of its people), its garrison, its walls and its allies:
                                     (people x militia + garrison x 3) x walls x (1 + allies) (t: {people, militia (0.08),
                                     garrison (0), walls (1: none; 1.6 a palisade; 2.5 a fort), allies (0), aid (0: a grant's
                                     extra garrison)})
     KCAMP.raidOutcome(r, t, h)      {band: 'repulsed'|'skirmish'|'success'|'sack', ratio, roll, raidLoss, targetLoss, take}:
                                     the ratio of strength to defence, times a roll in [0.7, 1.3) from the hash h, picks the band;
                                     'sack' only when the target's standing is under the broken threshold (rule 3)
     KCAMP.raidTake(stock, o)        what a raid carries off: {good: n}, each good at most `take` x cap (rule 2: default 15 % of
                                     the movable stock), never a staple below its floor (o.floor: {good: n} held back: 14 days
                                     of food), only the goods the raiders want (o.want); o.cap false is the negative (no cap)
     KCAMP.raidDead(people, band, o) the target's dead, at most popCap (2 %) of its people (rule 2)
     KCAMP.raidStanding(t)           the target's strength over its baseline (rule 1): its people's and garrison's share left
                                     and its stock's, weighted; KCAMP.raidRecover(t, days) recovers it by `recover` a week
     KCAMP.raidChoose(o)             the best target for a raiding party: hostile, within the column's supply (days of food), not
                                     in its cooldown, by wealth x weakness / distance; null when none (o: {from {x, z}, targets
                                     [{id, x, z, wealth, standing, last}], now (minutes), cooldown (days), kmDay, supplyDays})
     KCAMP.raidDrive(herd, o)        the beasts a raid drives off: {kind: head}, each kind at most `drive` (20 %) x the band's
                                     take share of the target's herd, never the last `keep` (2) head of a kind (the Lizardmen
                                     raid for livestock: LORE.md 6.20; the herd walks, it is never cargo)
     KCAMP.raidCarry(take, o)        what the party can carry home: the take loaded in `order` (the valuables first, grain
                                     last) onto the warriors' backs (`back` kg each: 25) and the driven beasts' packs
                                     (`pack` {kind: kg}: a yak 70, a horse 80; a sheep or goat carries nothing):
                                     one good to a carrier, no more of a good than its carrier's bed takes (o.bedKg {back,
                                     pack: {good: kg}}: the cargo props' own, godot/krator/CARGO.md): {carried {good: n}, left {good: n}, room, used, loads [[carrier,
                                     good, n, count]]}; o.unitKg {good: kg} for a good counted in pieces (arms: 2.5 kg).
                                     Nothing is carried that the backs and packs cannot hold
     KCAMP.raidPace(driven, o)       the column's pace home, km a day: the war band's own (o.kmDay: 25) slowed to the slowest
                                     kind it drives (o.paceDay {beast: km a day}, R.paceDay: sheep and goats 15, yaks 18, a
                                     horse 40; a kind it drives none of does not slow it)
     KCAMP.raidChase(r, o)           the chase a raid draws (the Violet Storm makes no war and rides out only to chase a raid:
                                     LORE.md 6.5): null unless the raid took something from a target the chasers keep
                                     (o.factions) within o.reachKm of their house (o.from {x, z}); else {order, from, riders
                                     (o.riders, at most twice the raiders left), km, leave (minute: the alarm reaches the
                                     house at o.alarmKmH, the riders mount in o.musterH), homeKm, paceDay, catch, meet, atKm}.
                                     The column leaves the raided place o.lingerH after the assault (rounding up the herd,
                                     loading) for its home (r.home {x, z}, r.homeKm along the straight road; without it the
                                     tail chase alone, toward r.back) at its pace (r.paceDay, else raidPace of r.driven); the
                                     riders (o.kmDay a day, o.days at most in the saddle) ride to cut it off: catch is true when
                                     they can reach some point of its road no later than the column does, before it is home
                                     (meet: that minute; atKm: how far along its road). A raid that drives sheep from a place
                                     far from the house and near its own home gets away; one that must cross the riders' ground
                                     does not
   The balance (rules 1-3): caps per raid and a recovering standing keep a raided town above about 0.7; only something else
   (the player, a war, a famine) brings it to the broken threshold 0.4, and only then can it be sacked. */
(function () {
  'use strict';
  var K = (typeof KCAMP !== 'undefined') ? KCAMP : (typeof window !== 'undefined' ? (window.KCAMP = window.KCAMP || {}) : (globalThis.KCAMP = globalThis.KCAMP || {}));
  var D = function (x, d) { return x == null ? d : x; };
  K.RAID = {
    cap: 0.15, popCap: 0.02, floorDays: 14, broken: 0.4, recover: 0.05, cooldown: 60,
    bands: [[0.8, 'repulsed'], [1.4, 'skirmish'], [Infinity, 'success']],   /* the jittered ratio under each bound */
    raidLoss: { repulsed: [0.1, 0.3], skirmish: [0.03, 0.08], success: [0.01, 0.04], sack: [0.0, 0.02] },
    targetLoss: { repulsed: 0.1, skirmish: 0.35, success: 1, sack: 1 },     /* a share of popCap */
    take: { repulsed: 0, skirmish: 0.25, success: 1, sack: 2 },             /* a share of cap; a sack doubles it */
    standingW: { people: 0.6, stock: 0.4 }
  };
  var R = K.RAID;
  var unit = function (h) { return ((h >>> 0) % 100000) / 100000; };
  K.raidStrength = function (r) { return Math.max(0, D(r.warriors, 0)) * D(r.arms, 1) * D(r.mounts, 1) * D(r.morale, 1); };
  K.raidDefence = function (t) {
    return Math.max(1, (D(t.people, 0) * D(t.militia, 0.08) + (D(t.garrison, 0) + D(t.aid, 0)) * 3) * D(t.walls, 1) * (1 + D(t.allies, 0)));
  };
  K.raidOutcome = function (r, t, h, o) {
    o = o || {};
    var T = Object.assign({}, R, o), roll = 0.7 + 0.6 * unit(h), ratio = K.raidStrength(r) / K.raidDefence(t), q = ratio * roll, band = 'success', i;
    for (i = 0; i < T.bands.length; i++) if (q < T.bands[i][0]) { band = T.bands[i][1]; break; }
    if (band === 'success' && D(t.standing, 1) < T.broken && q >= 2) band = 'sack';   /* rule 3: only a broken town is sacked */
    var lr = T.raidLoss[band], h2 = unit(Math.imul(h ^ 0x5bd1e995, 2654435761) >>> 0);
    return { band: band, ratio: +ratio.toFixed(3), roll: +roll.toFixed(3), raidLoss: lr[0] + (lr[1] - lr[0]) * h2, targetLoss: T.targetLoss[band], take: T.take[band] };
  };
  K.raidTake = function (stock, o) {
    o = o || {};
    var cap = o.cap === false ? 1 : D(o.capShare, R.cap) * D(o.take, 1), out = {}, want = o.want || Object.keys(stock);
    want.forEach(function (g) {
      var have = stock[g] || 0, floor = (o.floor || {})[g] || 0, n = Math.floor(Math.min(have * Math.min(1, cap), o.cap === false ? have : Math.max(0, have - floor)));
      if (n > 0) out[g] = n;
    });
    return out;
  };
  K.raidDead = function (people, band, o) {
    o = o || {};
    var share = o.cap === false ? 0.2 : D(o.popCap, R.popCap);
    return Math.floor(D(people, 0) * share * D(R.targetLoss[band], 0));
  };
  K.raidStanding = function (t) {
    var w = R.standingW, bp = t.base && t.base.people, bs = t.base && t.base.stock,
      p = bp ? D(t.people, 0) / bp : 1, s = bs ? Math.min(1.2, D(t.stock, 0) / bs) : 1;
    return Math.max(0, Math.min(1.2, w.people * p + w.stock * s));
  };
  K.raidRecover = function (t, days) {
    var k = D(t.recover, R.recover) * days / 7;
    if (t.base) { t.people = Math.min(t.base.people, D(t.people, 0) + (t.base.people - D(t.people, 0)) * Math.min(1, k)); }
    t.standing = K.raidStanding(t);
    return t.standing;
  };
  R.drive = 0.2; R.keepHead = 2; R.back = 25; R.pack = { yak: 70, horse: 80, mule: 75, donkey: 50, 'bactrian-camel': 150, dromedary: 130, 'water-buffalo': 90 };
  K.raidDrive = function (herd, o) {
    o = o || {};
    var out = {}, share = D(o.drive, R.drive) * Math.min(1, D(o.take, 1)), keep = D(o.keep, R.keepHead);
    Object.keys(herd || {}).sort().forEach(function (k) {
      var have = Math.floor(D(herd[k], 0)), n = Math.min(Math.floor(have * share), Math.max(0, have - keep));
      if (n > 0) out[k] = n;
    });
    return out;
  };
  K.raidCarry = function (take, o) {
    /* the carriers: the driven beasts that bear a pack (the heaviest first), then the warriors' backs; a good is loaded
       carrier by carrier in `order`, one good to a carrier (a sack of grain is not lashed over a chest of goldwork), whole
       pieces for a good counted in pieces. loads: runs of identical carriers [kind ('back' or the beast), good, n a carrier,
       count], what a host draws */
    o = o || {};
    var pack = o.pack || R.pack, uk = o.unitKg || {}, back = D(o.back, R.back), cs = [], carried = {}, left = {}, loads = [], used = 0, room = 0;
    Object.keys(o.driven || {}).filter(function (k) { return D(pack[k], 0) > 0; }).sort(function (a, b) { return pack[b] - pack[a] || (a < b ? -1 : 1); })
      .forEach(function (k) { cs.push([k, pack[k], D(o.driven[k], 0)]); });
    cs.push(['back', back, Math.max(0, D(o.warriors, 0))]);
    cs.forEach(function (c) { room += c[1] * c[2]; });
    var order = (o.order || []).filter(function (g) { return take[g] != null; });
    Object.keys(take).sort().forEach(function (g) { if (order.indexOf(g) < 0) order.push(g); });
    var ci = 0, taken = 0;   /* the carrier kind in use, and how many of it are loaded */
    var put = function (kind, g, n, c) { var L = loads[loads.length - 1]; if (L && L[0] === kind && L[1] === g && L[2] === n) L[3] += c; else loads.push([kind, g, n, c]); };
    order.forEach(function (g) {
      var u = D(uk[g], 1), need = Math.max(0, Math.floor(take[g]));
      while (need > 0 && ci < cs.length) {
        var c = cs[ci], bk = ((o.bedKg || {})[c[0] === 'back' ? 'back' : 'pack'] || {})[g], per = Math.floor(Math.min(c[1], bk == null ? Infinity : bk) / u + 1e-9), free = c[2] - taken;
        if (per <= 0 || free <= 0) { ci++; taken = 0; continue; }
        var full = Math.min(free, Math.floor(need / per));
        if (full > 0) { put(c[0], g, per, full); need -= full * per; taken += full; used += full * per * u; carried[g] = D(carried[g], 0) + full * per; continue; }
        put(c[0], g, need, 1); taken += 1; used += need * u; carried[g] = D(carried[g], 0) + need; need = 0;
      }
      if (take[g] - D(carried[g], 0) > 0) left[g] = take[g] - D(carried[g], 0);
    });
    return { carried: carried, left: left, room: room, used: +used.toFixed(3), loads: loads };
  };
  /* a driven herd's pace, km a day, pushed hard by raiders (a drover's sheep make 10 to 16; cattle and yaks 15 to 25) */
  R.paceDay = { sheep: 15, goat: 15, yak: 18, cattle: 18, 'water-buffalo': 15, pig: 12, horse: 40, mule: 30, donkey: 25, 'bactrian-camel': 30, dromedary: 35 };
  K.raidPace = function (driven, o) {
    o = o || {};
    var pace = D(o.kmDay, 25), P = o.paceDay || R.paceDay;
    Object.keys(driven || {}).forEach(function (k) { if (D(driven[k], 0) > 0 && P[k] != null) pace = Math.min(pace, P[k]); });
    return pace;
  };
  K.raidChase = function (r, o) {
    if (!o || !r || !r.band || r.band === 'repulsed') return null;
    var took = Object.keys(r.take || {}).some(function (g) { return r.take[g] > 0; }) || Object.keys(r.driven || {}).some(function (k) { return r.driven[k] > 0; });
    if (!took || (o.factions || []).indexOf(r.faction) < 0 || !r.at) return null;
    var km = Math.hypot(r.at.x - o.from.x, r.at.z - o.from.z) / 1000; if (km > D(o.reachKm, 60)) return null;
    var left = Math.max(0, D(r.warriors, 0) - D(r.lost, 0)), riders = Math.min(D(o.riders, 60), Math.max(1, 2 * left));
    var arrive = D(r.arrive, 0), leave = arrive + Math.ceil((km / D(o.alarmKmH, 12) + D(o.musterH, 2)) * 60);
    /* the column: it leaves the raided place lingerH after the assault, at its pace, for its home; without a home point it is
       followed down its own track (the tail chase), home at r.back */
    var pace = D(r.paceDay, K.raidPace(r.driven, { kmDay: o.raidKmDay, paceDay: o.paceDay })), go = arrive + D(o.lingerH, 6) * 60;
    var ux = 0, uz = 0, dk = 0;
    if (r.home) { var hx = r.home.x - r.at.x, hz = r.home.z - r.at.z, hl = Math.hypot(hx, hz); dk = D(r.homeKm, hl / 1000); if (hl > 0) { ux = hx / hl; uz = hz / hl; } }
    else dk = Math.max(0, (D(r.back, Infinity) - go) / 1440 * pace);
    if (!isFinite(dk)) dk = D(o.days, 4) * pace;
    var colAt = function (s) { return go + s / pace * 1440; };
    /* the riders reach the point s km along the column's road at leave + its distance / their pace; they cut the column off
       at the first point they reach no later than it does, within o.days in the saddle. The gap (column's minute less the
       riders') is concave in s, so the first point it turns non-negative is found by a scan and a bisection */
    var rk = D(o.kmDay, 80), maxM = D(o.days, 4) * 1440;
    var ridersAt = function (s) {
      var px = r.at.x + ux * s * 1000 - o.from.x, pz = r.at.z + uz * s * 1000 - o.from.z;
      if (!r.home) { px = r.at.x - o.from.x; pz = r.at.z - o.from.z; return leave + (Math.hypot(px, pz) / 1000 + s) / rk * 1440; }   /* down the track behind it */
      return leave + Math.hypot(px, pz) / 1000 / rk * 1440;
    };
    var gap = function (s) { var m = ridersAt(s); return m - leave > maxM ? -Infinity : colAt(s) - m; };
    var N = 200, s0 = null, i;
    for (i = 0; i <= N; i++) { var s = dk * i / N; if (gap(s) >= 0) { s0 = s; break; } }
    if (s0 != null && s0 > 0) { var lo = dk * (i - 1) / N, hi = s0, k; for (k = 0; k < 30; k++) { var mid = (lo + hi) / 2; if (gap(mid) >= 0) hi = mid; else lo = mid; } s0 = hi; }
    var homeM = Math.ceil(colAt(dk)), caught = s0 != null && s0 < dk;
    return { order: D(o.order, 'violet_storm'), from: D(o.house, null), riders: riders, km: +km.toFixed(1), leave: leave, homeKm: +dk.toFixed(1), paceDay: pace,
      home: homeM, catch: caught, meet: caught ? Math.ceil(colAt(s0)) : null, atKm: caught ? +s0.toFixed(1) : null };
  };
  K.raidChoose = function (o) {
    var best = null, now = D(o.now, 0), cd = D(o.cooldown, R.cooldown) * 1440, reach = D(o.kmDay, 25) * D(o.supplyDays, 20) / 2;
    (o.targets || []).forEach(function (t) {
      if (t.stance && t.stance !== 'hostile' && t.stance !== 'wary') return;
      if (t.last != null && now - t.last < cd) return;
      var km = Math.hypot(t.x - o.from.x, t.z - o.from.z) / 1000; if (km > reach) return;
      var score = D(t.wealth, 1) * (1.4 - Math.min(1.2, D(t.standing, 1))) / (10 + km);
      if (!best || score > best.score || (score === best.score && t.id < best.t.id)) best = { t: t, km: km, score: score };
    });
    return best ? { id: best.t.id, km: +best.km.toFixed(1), score: best.score } : null;
  };
})();
