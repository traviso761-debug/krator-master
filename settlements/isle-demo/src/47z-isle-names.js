/* ==================== 7h10. THE PEOPLE'S NAMES (core/names on the sim, 2026-11-30) ==================== */
/* Every citizen of the isle is named by core/names/40-names-sim.js: drawn on demand from the actor's id, never stored, so the
   names are the same at the watched and the abstract level and move no draw of the sim. Kautoa and Valapo are the Ring Sea
   Islanders of the East (Kautoa, Sikau: the faction `islanders`), Nephtos the Hykkousoi of Tethys (the faction `hykkousoi`); a
   hamlet or a camp takes its town's faction. The towns' homes (kind `home`) are households, so a child's name carries the father
   placed first in the house (Sikau: `o` father's name), the house the towns' declaring ends with (SIM.namesSettle). The scope keeps the isle's p12 apart from another page's.
     ISLE.names.of(a)        -> SIM.nameOf(a): {name, typed, key, gloss, culture, sex, ...}
     ISLE.names.check(o)     {name, ok, detail}: every actor of the towns named, Kautoa's and Valapo's as Islanders, Nephtos's
                             as Hykkousoi; o.wrong names one Kautoan as a Kimr (the negative) */
ISLE.names = {
  expect: { islanders: 'islanders', hykkousoi: 'hykkousoi' },
  setup: function () { if (typeof SIM !== 'undefined' && SIM.names) SIM.names({ scope: 'isle:', families: ['home'] }); },
  of: function (a) { return SIM.nameOf ? SIM.nameOf(a) : null; },
  check: function (o) {
    o = o || {}; var N = ISLE.names, n = 0, bad = [], unnamed = 0, kin = 0, by = {}, sample = [];
    var towns = ISLE.TUNE.sim.towns, fac = {};
    Object.keys(towns).forEach(function (t) { fac[towns[t].id] = towns[t].faction; });
    var A = SIM.all('actor').filter(function (a) { return !a.transient && !a.driven && fac[SIM.settlementOf(a)]; });
    var wrong = o.wrong && A[0]; if (wrong) wrong.nameCulture = 'kimr';
    A.forEach(function (a) {
      var p = N.of(a), want = N.expect[fac[SIM.settlementOf(a)]]; n++;
      if (!p || !p.name || /\?/.test(p.name)) { unnamed++; return; }
      if (want && p.culture !== want) bad.push(a.id + ' ' + p.culture);
      if (/father's name|mother's name/.test(p.gloss)) kin++;
      by[p.culture] = (by[p.culture] || 0) + 1; if (sample.length < 4) sample.push(p.typed);
    });
    if (wrong) delete wrong.nameCulture;
    return { name: 'the towns\' people named by core/names, each in its people\'s tongue', ok: n > 0 && !unnamed && !bad.length && kin > 0,
      detail: n + ' named (' + Object.keys(by).map(function (c) { return c + ' ' + by[c]; }).join(', ') + '; ' + kin + ' carry a parent of their house; e.g. ' +
        sample.join(', ') + ')' + (unnamed ? '; ' + unnamed + ' UNNAMED' : '') + (bad.length ? '; WRONG TONGUE: ' + bad.slice(0, 3).join(', ') : '') };
  }
};
ISLE.names.setup();
/* the households are the homes the towns end their declaring with (the region re-deals homes after it makes the people): settle
   them as each declaring ends, so moving house later changes no one's name */
if (ISLE.simDeclare && typeof SIM !== 'undefined' && SIM.namesSettle) (function (d) {
  ISLE.simDeclare = function () { var r = d.apply(this, arguments); SIM.namesSettle(); return r; };
})(ISLE.simDeclare);
