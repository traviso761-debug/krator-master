// ================================================================= CORE — the sim's parameter table: the reader
// [G data] core/simulation/params/README.md. Pure: no DOM, no three.js, no draws. Godot's twin is
// godot/krator/sim/kparams.gd, reading the same params.json (synced by godot/tools/sync_core.py).
//
//   KPARAMS.load(doc)            the parsed params.json (node: KPARAMS.load(require('./params.json')))
//   KPARAMS.get(id)              an entry's value (a copy); throws on an unknown id: a typo is never a silent default
//   KPARAMS.entry(id)            the whole entry (value, unit, domain, owner, status, source, readers, mirrors, note)
//   KPARAMS.ids(prefix?)         the ids, sorted, under a prefix
//   KPARAMS.runMs(o)             the overland run, m/s, for {athletics 0..100, burden 0..1+} (travel.run_ms)
//   KPARAMS.gap(km, o)           a trip between two towns: {ground_m, real_s, game_h, pace, mode, needs, p_encounter} for
//                                o {athletics, burden, step (the clock step, 1 = 1x), walk, sources (danger.json's), party, hidden, hour}
//   KPARAMS.encounterRate(src, c)  encounters a game hour with one source (encounter.rule), c {hour, party, hidden, kmh (world km a game hour)}
//   KPARAMS.lengthKm(along)      a stretch's length, km (scale-model px, 2 km a px)
//   KPARAMS.crossKm(km, gait)    game hours to cross km of 1:1 ground; KPARAMS.day({gait, awake}) a game day's needs and provisions
(function (root) {
  'use strict';
  var K = {}, DOC = null;
  function clone(v) { return v == null ? v : JSON.parse(JSON.stringify(v)); }
  function need(id) {
    if (!DOC) throw new Error('KPARAMS: nothing loaded');
    var e = DOC.params[id];
    if (!e) throw new Error('KPARAMS: no parameter ' + id);
    return e;
  }
  K.load = function (doc) { DOC = doc; return K; };
  K.get = function (id) { return clone(need(id).value); };
  K.entry = function (id) { return clone(need(id)); };
  K.ids = function (prefix) {
    var p = prefix == null ? '' : prefix;
    return Object.keys(DOC.params).filter(function (k) { return k.indexOf(p) === 0; }).sort();
  };

  K.runMs = function (o) {
    var R = K.get('travel.run_ms'), a = o && o.athletics != null ? o.athletics : 50, b = o && o.burden != null ? o.burden : 0;
    var v = R.base * (1 + R.athletics_span * (Math.min(100, Math.max(0, a)) - 50) / 50) * (1 - R.load_k * Math.min(1, Math.max(0, b)));
    return Math.min(R.max, v);   /* under min the caller walks: gap() checks */
  };

  /* the needs over `h` game hours on the march, by KCombatNeeds' slope (warmth at comfort: neutral) */
  function marchNeeds(h, labour) {
    var rate = K.get('needs.rate'), work = K.get('needs.work'), init = K.get('needs.init'), list = K.get('needs.list'), out = {};
    list.forEach(function (n) {
      if (n === 'warmth') { out[n] = init[n]; return; }
      out[n] = Math.min(100, Math.max(0, init[n] + (rate[n] + work[n] * Math.min(1, labour)) * h));
    });
    return out;
  }
  /* game hours from INIT until the first need reaches `line` on the march (Infinity if none rises) */
  K.hoursTo = function (line, labour) {
    var rate = K.get('needs.rate'), work = K.get('needs.work'), init = K.get('needs.init'), best = Infinity;
    K.get('needs.list').forEach(function (n) {
      if (n === 'warmth') return;
      var s = rate[n] + work[n] * Math.min(1, labour);
      if (s > 0) best = Math.min(best, (line - init[n]) / s);
    });
    return best;
  };

  /* game hours to cross `km` of 1:1 ground (a town) at a gait */
  K.crossKm = function (km, gait, o) {
    var pace = gait === 'walk' ? K.get('travel.walk_ms') : gait === 'trudge' ? K.get('travel.trudge_ms') : K.runMs(o);
    return km * 1000 / pace * (1440 / (K.get('clock.day_real_min') * 60)) / 60;
  };
  /* a game day about a town: awake `awake` hours moving at a gait (labour travel.labour[gait]), asleep the rest (needs.fill.SLEEP).
     -> {drink, eat (meter points to make up), sleep_net (the day's sleep rise less the night's fall), draughts, rations, first60_h} */
  K.day = function (o) {
    o = o || {};
    var gait = o.gait || K.get('travel.default_gait')['default'], awake = o.awake == null ? 16 : o.awake, night = 24 - awake;
    var rate = K.get('needs.rate'), work = K.get('needs.work'), F = K.get('needs.fill').SLEEP, lab = Math.min(1, K.get('travel.labour')[gait]);
    var up = function (n) { return (rate[n] + work[n] * lab) * awake; }, down = function (n) { return (rate[n] - (F[n] || 0)) * night; };
    var PF = K.get('items.provision_fill'), drink = up('drink') + down('drink'), eat = up('eat') + down('eat');
    return { drink: drink, eat: eat, sleep_net: up('sleep') + down('sleep'), draughts: Math.ceil(drink / PF.skin),
             rations: Math.ceil(eat / PF.ration), first60_h: K.hoursTo(60, lab) };
  };

  K.lengthKm = function (along) {
    var L = 0;
    for (var i = 1; i < along.length; i++) L += Math.hypot(along[i][0] - along[i - 1][0], along[i][1] - along[i - 1][1]) * 2;
    return L;
  };
  K.encounterRate = function (src, c) {
    var kinds = K.get('encounter.kinds'), P = K.get('encounter.party'), k = kinds[src.kind];
    if (!k) throw new Error('KPARAMS: no encounter kind ' + src.kind);
    var area = src.area_km2 != null ? src.area_km2 : 2 * src.reach_km * K.lengthKm(src.along);
    if (!(area > 0)) return 0;
    var n = c.party == null ? P.size_ref : c.party, hidden = c.hidden == null ? 0 : c.hidden;
    var w = k.sight_km * Math.pow(n / P.size_ref, P.size_exp) * (1 - P.sneak_k * Math.min(0.95, Math.max(0, hidden)));
    var v = Math.sqrt(Math.pow(c.kmh == null ? 0 : c.kmh, 2) + k.roam_kmh * k.roam_kmh);
    var size = (src.size[0] + src.size[1]) / 2;
    var odds = Math.min(1, size / (n * k.nerve));
    var hour = ((c.hour == null ? 12 : c.hour) % 24 + 24) % 24;
    return src.groups / area * 2 * w * v * k.activity[Math.floor(hour)] * k.engage * odds;
  };

  K.gap = function (km, o) {
    o = o || {};
    var C = K.get('travel.compress'), L = K.get('travel.labour'), day = K.get('clock.day_real_min');
    var near = Math.min(km, 2 * C.near_km), far = km - near;
    var ground = near * 1000 / C.near + far * 1000 / C.far;
    var run = K.runMs(o), mode = o.walk ? 'walk' : run < K.get('travel.run_ms').min ? 'trudge' : 'run';
    var pace = mode === 'walk' ? K.get('travel.walk_ms') : mode === 'trudge' ? K.get('travel.trudge_ms') : run;
    var step = o.step == null ? 1 : o.step;
    var realS1x = ground / pace;                               /* real seconds at 1x */
    var gameH = realS1x * (1440 / (day * 60)) / 60;            /* game hours: the step does not change them */
    var kmh = km / gameH, lam = 0, h0 = o.hour == null ? 8 : o.hour;   /* the party's world speed; the trip leaves at h0 */
    (o.sources || []).forEach(function (src) {
      for (var t = 0; t < gameH; t += 1) lam += K.encounterRate(src, { hour: h0 + t, party: o.party, hidden: o.hidden, kmh: kmh }) * Math.min(1, gameH - t);
    });
    return { ground_m: ground, pace: pace, mode: mode, walking: mode !== 'run', real_s: realS1x / step, game_h: gameH,
             needs: marchNeeds(gameH, L[mode]), p_encounter: 1 - Math.exp(-lam) };
  };

  if (typeof module !== 'undefined' && module.exports) module.exports = K;
  else root.KPARAMS = K;
})(this);
