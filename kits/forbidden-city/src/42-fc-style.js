// ================================================================= FORBIDDEN CITY — strata & the midway style  [G data]
// The owner's ruling (2026-12-08): the style and colouring stand MIDWAY between the Star Arcology (dark Ancient metal,
// gold circuit lines, cyan gems: kits/star-arcology) and the Sanctum (Ancient white, bronze roofs, gold faces:
// kits/ancients/targets/sanctum, its skins targets/podium/8aq2-podium-skins.js); and the place has been lived in for
// over a thousand years, so it holds older and latter-day building. Both are data here: the two source palettes, the
// midway house palette computed from them (never typed by hand), the five strata with their dates, proportions and where
// each stands between the two sources, and the seven styles a part is drawn in. No THREE, no DOM.
//
//   FC.ERAS / FC.ERA[id]        the strata: e0 Ancient (kept), e1 Founding, e2 High Court, e3 Paper State, e4 Latter-day
//   FC.SRC                      the two source palettes (sRGB hex), role by role
//   FC.mix(a, b, t)             an sRGB hex between two, component by component
//   FC.STYLE.house              the midway palette (t = 0.5), role by role
//   FC.eraColor(era, role)      a role's colour in a stratum (the stratum's own t between the sources)
//   FC.STYLES / FC.styleOf(part)  the seven drawn styles and the one a part takes from its era and roof
//   FC.midway(pal)              the rule: every role of a palette within tol of the sources' midpoint -> {ok, worst}
var FC = (typeof FC !== 'undefined' && FC) ? FC : {};
(function () {
  'use strict';

  // Years are counted back from the present (ybp). The Ancients fell "at least 1000 years ago" (LORE.md 3); the court
  // "has spent a thousand years imitating the Ancients" (LORE.md 6.19). The dates inside that span are PROPOSED.
  // t: where the stratum stands between the Star Arcology (0) and the Sanctum (1). The builders began by copying the
  // dark relics at their feet and moved, century by century, toward the white arcology over their heads.
  // form: a star hall's proportions in that stratum (valley/tip ratio, wall per radius, terrace scale, roof rise,
  // crown and spire per radius): squat and shallow-pointed at the Founding, tall pier bundles in the Paper State.
  FC.ERAS = [
    { id: 'e0', name: 'Ancient', from: null, to: 1000, t: 0.0, kept: true,
      what: 'before the Cataclysm: kept, never patched; live cyan strips, the dark hull and gold circuit lines of the Star Arcology',
      form: { ratio: 0.52, wall: 0.075, s: 0.70, rise: 0.18, crown: 0.9, spire: 0.45 } },
    { id: 'e1', name: 'Founding', from: 1000, to: 850, t: 0.3, kept: false,
      what: 'the first Heirs after the Cataclysm: cyclopean dark stone copied from the relics, low and blind, gunmetal fish-scale, seal-script carving',
      form: { ratio: 0.68, wall: 0.07, s: 0.74, rise: 0.08, crown: 0.45, spire: 0.10 } },
    { id: 'e2', name: 'High Court', from: 850, to: 500, t: 0.5, kept: false,
      what: 'the court at its height: the true six-pointed star, ashlar the midway grey, bronze and gilt fish-scale, alabaster in bronze tracery',
      form: { ratio: 0.577, wall: 0.08, s: 0.70, rise: 0.14, crown: 0.55, spire: 0.28 } },
    { id: 'e3', name: 'Paper State', from: 500, to: 150, t: 0.65, kept: false,
      what: 'the bureaucracy builds: stepped pier bundles in pale brick, copper ribs gone green, celadon tile on the bureaus (and only there)',
      form: { ratio: 0.62, wall: 0.11, s: 0.72, rise: 0.11, crown: 0.7, spire: 0.22 } },
    { id: 'e4', name: 'Latter-day', from: 150, to: 0, t: 0.82, kept: false,
      what: 'the dynamo age: board-marked concrete and white render under plain bronze sheet, electric light behind the alabaster, masts and insulators from Lux',
      form: { ratio: 0.72, wall: 0.12, s: 0.78, rise: 0.05, crown: 0.3, spire: 0.08 } }
  ];
  FC.ERA = {};
  FC.ERAS.forEach(function (e, i) { e.i = i; FC.ERA[e.id] = e; });

  // The two sources, role by role (sRGB). star: kits/star-arcology (src/50-sa-kit.js with its materials.json tints, as
  // drawn). sanctum: targets/podium/8aq2-podium-skins.js (snWhite, snBronze, the maze gold, snCyan, snStone, snPave, snLawn).
  FC.SRC = {
    star: { wall: 0x2f3338, roof: 0x9aa0a6, trim: 0xffd890, accent: 0x4fd8e8, stone: 0x4a4a4c, pave: 0xa8a6a0, lawn: 0x5f7a48 },
    sanctum: { wall: 0xe8e3d8, roof: 0x8c6a34, trim: 0xd8b24a, accent: 0x39d6e8, stone: 0xd6cebd, pave: 0xbdb5a4, lawn: 0x5d7a3c }
  };
  FC.ROLES = ['wall', 'roof', 'trim', 'accent', 'stone', 'pave', 'lawn'];

  FC.mix = function (a, b, t) {
    function ch(sh) { var x = (a >> sh) & 255, y = (b >> sh) & 255; return Math.round(x + (y - x) * t) & 255; }
    return (ch(16) << 16) | (ch(8) << 8) | ch(0);
  };
  FC.hex = function (c) { return '#' + ('000000' + c.toString(16)).slice(-6); };

  FC.palette = function (t) {
    var p = {};
    FC.ROLES.forEach(function (r) { p[r] = FC.mix(FC.SRC.star[r], FC.SRC.sanctum[r], t); });
    return p;
  };
  FC.STYLE = { t: 0.5, tol: 6, house: FC.palette(0.5) };
  FC.eraColor = function (era, role) { return FC.mix(FC.SRC.star[role], FC.SRC.sanctum[role], FC.ERA[era].t); };

  // The rule the owner set: a palette is midway when every role is within tol (of 255, per channel) of the midpoint.
  FC.midway = function (pal, tol) {
    var k = tol == null ? FC.STYLE.tol : tol, worst = 0, at = null;
    FC.ROLES.forEach(function (r) {
      var m = FC.mix(FC.SRC.star[r], FC.SRC.sanctum[r], 0.5), c = pal[r];
      [16, 8, 0].forEach(function (sh) {
        var d = Math.abs(((c >> sh) & 255) - ((m >> sh) & 255));
        if (d > worst) { worst = d; at = r; }
      });
    });
    return { ok: worst <= k, worst: worst, role: at };
  };
  // ...and the strata taken together must still average midway (weights: each stratum's share of the built floor)
  FC.strataMean = function (share) {
    var t = 0, w = 0;
    FC.ERAS.forEach(function (e) { var s = share[e.id] == null ? 0 : share[e.id]; t += e.t * s; w += s; });
    return w > 0 ? t / w : null;
  };

  // The seven styles. A style names, for each role the draw code asks for (the Star Arcology's own names: hull, roof,
  // gold, stone, glass, glassLit, gem), the library family it takes and the colour it is brought to. Roof metal is rank
  // (LORE.md 6.19: "the Heirs' roofs are their skin": gilt, bronze, gunmetal); celadon tile is the bureaus' alone; the
  // cyan is the hosts' alone (kits/eternian/PLAN.md: cyan on Ancient hosts only), so only the Ancient style has gems.
  var S = FC.SRC.sanctum, eC = FC.eraColor;
  FC.STYLES = {
    anc: { era: 'e0', name: 'Ancient, kept', hull: ['hull', FC.SRC.star.wall], roof: ['steel', FC.SRC.star.roof], gold: ['gold', FC.SRC.star.trim],
      stone: ['basalt', FC.SRC.star.stone], glass: 'glass', glassLit: 'glassLit', gem: 'gem' },
    found: { era: 'e1', name: 'Founding', hull: ['basalt', eC('e1', 'wall')], roof: ['scale', 0x5a6068], gold: ['bronze', 0x7a6238],
      stone: ['basalt', eC('e1', 'stone')], glass: 'onyx', glassLit: 'onyxLit', gem: 'bossBronze' },
    court: { era: 'e2', name: 'High Court', hull: ['ashlar', eC('e2', 'wall')], roof: ['scale', eC('e2', 'roof')], gold: ['gold', eC('e2', 'trim')],
      stone: ['basalt', eC('e2', 'stone')], glass: 'onyx', glassLit: 'alab', gem: 'bossAlab' },
    gilt: { era: 'e2', name: 'High Court, gilt', hull: ['ashlar', eC('e2', 'wall')], roof: ['scale', 0xd9b352], gold: ['gold', eC('e2', 'trim')],
      stone: ['basalt', eC('e2', 'stone')], glass: 'onyx', glassLit: 'alab', gem: 'bossAlab' },
    paper: { era: 'e3', name: 'Paper State', hull: ['brick', eC('e3', 'wall')], roof: ['scale', eC('e3', 'roof')], gold: ['copper', 0x6f9c88],
      stone: ['ashlar', eC('e3', 'stone')], glass: 'onyx', glassLit: 'alab', gem: 'bossCeladon' },
    celadon: { era: 'e3', name: 'Paper State, a bureau', hull: ['brick', 0xc4b99f], roof: ['celadon', 0x8fb8a0], gold: ['bronze', 0x9c7a3c],
      stone: ['ashlar', eC('e3', 'stone')], glass: 'onyx', glassLit: 'alab', gem: 'bossCeladon' },
    late: { era: 'e4', name: 'Latter-day', hull: ['concrete', eC('e4', 'wall')], roof: ['bronze', S.roof], gold: ['bronze', 0xb89a55],
      stone: ['concrete', eC('e4', 'stone')], glass: 'onyx', glassLit: 'electric', gem: 'lamp' }
  };
  FC.styleOf = function (part) {
    var era = part.era, roof = part.roof;
    if (era === 'e0') return 'anc';
    if (era === 'e1') return 'found';
    if (era === 'e4') return 'late';
    if (era === 'e2') return roof === 'gilt' ? 'gilt' : 'court';
    return roof === 'celadon' ? 'celadon' : 'paper';
  };
})();
