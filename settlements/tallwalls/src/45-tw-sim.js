/* ================================================================= TALLWALLS LIVE REGIONAL ECONOMY BINDING
   [G data] Binds core/region (KREGION.use + H.simValley) and core/region/data/vrivolci-tune.js (VRIVOLCI_TUNE) live on
   the page for Greater Tallwalls (3,000 people across stallwalls01, tallwalls.vrinemeton, tallwalls.undergate, and
   tallwalls.veilbasin; 7,750 polity total across Greenstep), including Vrinemeton Genepriest biogel_hormone brewing,
   Undergate guano saltpeter & waterfall-wheel blades, and Shumar salt/whiskey trade.
   Zero THREE, zero DOM, zero numeric || defaults. */

var TW_SIM = (function () {
  'use strict';

  var instance = null;

  function activeSeasons(yearDay) {
    if (typeof VRIVOLCI_TUNE === 'undefined' || !VRIVOLCI_TUNE.calendar) return [];
    var wins = VRIVOLCI_TUNE.calendar.windows;
    var yd = ((yearDay % 365) + 365) % 365;
    var out = [];
    var keys = Object.keys(wins);
    for (var i = 0; i < keys.length; i++) {
      var k = keys[i];
      var w = wins[k];
      var on = w[0] <= w[1] ? (yd >= w[0] && yd < w[1]) : (yd >= w[0] || yd < w[1]);
      if (on) out.push(k);
    }
    return out;
  }

  function init(opts) {
    if (instance && !(opts && opts.reset)) return instance;
    if (typeof KREGION === 'undefined' || typeof SIM === 'undefined' || typeof VRIVOLCI_TUNE === 'undefined') {
      return null;
    }
    var o = opts || {};
    var H = { TUNE: { sim: {} } };
    KREGION.use(H);
    KREGION.install(H);
    if (typeof H.simValley !== 'function') return null;
    var spec = VRIVOLCI_TUNE.valley();
    var S = H.simValley(spec);
    var warmDays = o.warmDays == null ? 6 : o.warmDays;
    for (var d = 0; d < warmDays; d++) {
      H.valleyRun(1440, 60);
    }
    instance = {
      host: H,
      spec: spec,
      state: S,
      tick: function (days) {
        var n = days == null ? 1 : days;
        for (var i = 0; i < n; i++) H.valleyRun(1440, 60);
        return snapshot();
      },
      snapshot: snapshot
    };
    return instance;
  }

  function snapshot() {
    var I = init();
    if (!I || !I.host || !I.state) return null;
    var books = I.host.valleyBooks();
    var towns = books ? books.towns : {};
    var day = I.state.clock ? I.state.clock.day : 0;
    var yearDay = ((VRIVOLCI_TUNE.yearDay0 + day) % 365 + 365) % 365;
    function pick(id) {
      var b = towns[id];
      if (!b) return null;
      return {
        id: id,
        people: b.people,
        stock: Object.assign({}, b.stock || {}),
        made: Object.assign({}, b.made || {}),
        used: Object.assign({}, b.used || {}),
        short: Object.assign({}, b.short || {})
      };
    }
    return {
      day: day,
      yearDay: yearDay,
      seasons: activeSeasons(yearDay),
      problems: I.state.problems.length,
      settlementsCount: I.state.order.length,
      census: VRIVOLCI_TUNE.census(),
      city: pick('stallwalls01'),
      vrinemeton: pick('tallwalls.vrinemeton'),
      undergate: pick('tallwalls.undergate'),
      veilbasin: pick('tallwalls.veilbasin'),
      sanctuaryEmbargo: VRIVOLCI_TUNE.sanctuaryEmbargo.slice(),
      hormoneGloss: VRIVOLCI_TUNE.goods.biogel_hormone.gloss
    };
  }

  return {
    init: init,
    snapshot: snapshot,
    activeSeasons: activeSeasons
  };
})();

if (typeof globalThis !== 'undefined') {
  globalThis.TW_SIM = TW_SIM;
}
