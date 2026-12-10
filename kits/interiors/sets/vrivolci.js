/* ======================== Interior set: Vrivolci (Free Giants & Freedmen) ========================
   Greenstep dual-scale constitutional commonwealth (Tallwalls, Rilleforge, Tallhouse and Cloudstep),
   where 2.0x four-armed and two-armed Free Giants (~3.56 m tall) live as constitutional equals beside
   1.0x emancipated human freedmen: Tallhouse Dual-Scale Stepmoot Charter Hall, Rilleforge Lava-Tube
   Chain-Breaker Smithy, Tallwalls West-Crater Saltpeter Boiling House, Cloudstep Lotus-Silk & Madder
   Dyeworks, Gatestep Cliff-Guard Barracks, Dual-Scale Equal-Voice Longhouse, and Rille Freedman &
   Giant Homestead — ZERO Dalab Solar-Eye emblems, furnished from krator-master-furniture-vrivolci.js.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle;
  const POOR = 0.30, MID = 0.58, RICH = 0.86, CIVIC = 0.82;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];
  if (!IX.CULTURE_FAMILY.vrivolci) IX.CULTURE_FAMILY.vrivolci = ['talovolci', 'rustic', 'generic', 'scrap'];

  const L = [];
  const add = function (it) { it.culture = 'vrivolci'; L.push(it); return it; };

  const vrvBody = function (id, w, d, n, program, o) {
    o = o || {};
    const cx = o.cx == null ? 0 : o.cx, cz = o.cz == null ? 0 : o.cz;
    const sh = o.sh == null ? 4.4 : o.sh;
    const doorX = o.doorX == null ? 0 : o.doorX, doorW = o.doorW == null ? 2.2 : o.doorW;
    return {
      id: id, poly: rect(w, d, cx, cz), y: o.G == null ? 0.50 : o.G,
      levels: Array.from({ length: n }, function () { return { h: sh }; }),
      wall: o.wall == null ? 0.38 : o.wall, roof: o.roof || 'gable',
      doors: o.doors || [{ at: [cx + doorX, cz + d / 2], w: doorW }],
      program: program
    };
  };

  add({ key: 'vrv-tallhouse-stepmoot-hall', name: 'Tallhouse Dual-Scale Stepmoot Constitutional Hall', wealth: CIVIC,
    types: ['civic'], residence: false, lot: [26.0, 20.0],
    bodies: [vrvBody('stepmoot_hall', 18.8, 13.4, 1, ['hall', 'committee'], { G: 0.65, sh: 4.8, doorW: 2.4 })],
    note: 'constitutional moot hall of Greenstep where paired 2.0x Giant and raised 1.0x human equal-voice benches face the communal feast trestle under broken-chain lotus-silk tapestries' });

  add({ key: 'vrv-rilleforge-chainbreaker-smithy', name: 'Rilleforge Lava-Tube Chain-Breaker Smithy', wealth: MID,
    types: ['industry'], residence: false, lot: [22.0, 17.0],
    bodies: [vrvBody('rille_smithy', 15.4, 11.2, 1, ['smithy', 'armoury'], { G: 0.40, sh: 4.5, doorW: 2.3 })],
    note: 'polygonal basalt rille smithy displaying struck Dalabite shackle trophy racks while reforging chains into four-arm hooked billhooks and anti-walker grapnels' });

  add({ key: 'vrv-tallwalls-saltpeter-works', name: 'Tallwalls West-Crater Saltpeter Refinery & Cask Store', wealth: MID,
    types: ['industry', 'market/shop'], residence: false, lot: [21.0, 16.4],
    bodies: [vrvBody('nitre_works', 14.8, 10.6, 1, ['workshop', 'store'], { G: 0.45, sh: 4.3, doorW: 2.2 })],
    note: 'number-one West-Crater nitre works equipped with copper-lined saltpeter crystal drying tables and tin-hooped cork-oak export casks' });

  add({ key: 'vrv-cloudstep-lotus-dyeworks', name: 'Cloudstep Lotus-Silk, Madder & Weld Weaving Loft', wealth: RICH,
    types: ['industry', 'market/shop'], residence: false, lot: [20.4, 16.0],
    bodies: [vrvBody('silk_loft', 14.2, 10.2, 2, [['workshop', 'store'], ['hall']], { G: 0.50, sh: 4.3, doorW: 2.1 })],
    note: 'high-terrace Cloudstep dyeworks and warp-weighted loom hall producing madder-crimson and weld-gold lotus-silk tapestries' });

  add({ key: 'vrv-gatestep-guard-barracks', name: 'Gatestep Anti-Walker Cliff-Guard Barracks', wealth: MID,
    types: MF, units: 2, lot: [24.0, 18.0],
    bodies: [
      vrvBody('west_ward', 8.4, 11.4, 1, ['cottage'], { cx: -4.4, G: 0.50, sh: 4.4, doorW: 2.1 }),
      vrvBody('east_ward', 8.4, 11.4, 1, ['barracks', 'living', 'bedroom'], { cx: 4.4, G: 0.50, sh: 4.4, doorW: 2.1 })
    ],
    note: 'dual-unit cliff-pass garrison housing four-arm Giant billhookers and freedman slingers with basalt beds, weapon stands, mushroom larders and freedman chests' });

  add({ key: 'vrv-greenstep-equal-longhouse', name: 'Greenstep Dual-Scale Giant & Freedman Longhouse', wealth: RICH,
    types: SF, lot: [23.0, 17.4],
    bodies: [vrvBody('longhouse', 16.2, 11.4, 1, ['living', 'bedroom'], { G: 0.55, sh: 4.6, doorW: 2.2 })],
    note: 'prosperous mixed-stature household with 4.6 m lintels, equal-voice bench, polygonal basalt cauldron hearth, cork-oak cask cradle, basalt slab bed and iron-bound charter chest' });

  add({ key: 'vrv-rille-mushroom-homestead', name: 'Rille Lava-Tube Mushroom & Cork-Oak Homestead', wealth: POOR,
    types: SF, lot: [19.6, 16.0],
    bodies: [
      { id: 'rille_rotunda', poly: circle(6.8, 8), y: 0.40, levels: [{ h: 4.3 }], wall: 0.38, roof: 'cone',
        doors: [{ at: [0, +(6.8 * Math.cos(Math.PI / 8)).toFixed(3)], w: 2.1 }],
        program: ['cottage'] }
    ],
    note: 'octagonal basalt homestead lit by Clodosriba glow-fungus cressets and stocked with lava-tube mushroom larders, basalt slab bed and freedman chest' });

  IX.sets.add({
    set: 'vrivolci',
    title: 'Vrivolci (Free Giants): Dual-Scale Stepmoot Halls, Rilleforge Chain-Breakers & Nitre Works',
    culture: 'vrivolci',
    items: L
  });
})(KratorInteriors);
