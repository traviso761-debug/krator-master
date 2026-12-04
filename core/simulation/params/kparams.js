// ================================================================= CORE — the sim's parameter table: the reader
// [G data] core/simulation/params/README.md. Pure: no DOM, no three.js, no draws. Godot's twin is
// godot/krator/sim/kparams.gd, reading the same params.json (synced by godot/tools/sync_core.py).
//
//   KPARAMS.load(doc)            the parsed params.json (node: KPARAMS.load(require('./params.json')))
//   KPARAMS.get(id)              an entry's value (a copy); throws on an unknown id: a typo is never a silent default
//   KPARAMS.entry(id)            the whole entry (value, unit, domain, owner, status, source, readers, mirrors, note)
//   KPARAMS.ids(prefix?)         the ids, sorted, under a prefix
//   KPARAMS.runMs(o)             the overland run, m/s, for {athletics 0..100, burden 0..1+} (travel.run_ms)
//   KPARAMS.gap(km, o)           a trip between two towns: {ground_m, real_s, game_h, pace, needs, p_encounter} for
//                                o {athletics, burden, step (the clock step, 1 = 1x), walk, perH (encounter chance a game hour)}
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
      out[n] = Math.min(100, Math.max(0, init[n] + (rate[n] + work[n] * labour) * h));
    });
    return out;
  }

  K.gap = function (km, o) {
    o = o || {};
    var C = K.get('travel.compress'), L = K.get('travel.labour'), day = K.get('clock.day_real_min');
    var near = Math.min(km, 2 * C.near_km), far = km - near;
    var ground = near * 1000 / C.near + far * 1000 / C.far;
    var run = K.runMs(o), walking = !!o.walk || run < K.get('travel.run_ms').min;
    var pace = walking ? K.get('travel.walk_ms') : run;
    var step = o.step == null ? 1 : o.step;
    var realS1x = ground / pace;                               /* real seconds at 1x */
    var gameH = realS1x * (1440 / (day * 60)) / 60;            /* game hours: the step does not change them */
    var perH = o.perH == null ? K.get('encounter.road_per_h') : o.perH;
    return { ground_m: ground, pace: pace, walking: walking, real_s: realS1x / step, game_h: gameH,
             needs: marchNeeds(gameH, walking ? L.walk : L.run), p_encounter: 1 - Math.pow(1 - perH, gameH) };
  };

  if (typeof module !== 'undefined' && module.exports) module.exports = K;
  else root.KPARAMS = K;
})(this);
