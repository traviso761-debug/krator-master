/* ======================== Interior set: Extraplanar & Valley Anomalies ========================
   Ophanim Celestial Sanctums, Noh-Porcelain Chorus Halls, 4D Tesseract Vaults,
   and Ancient's Valley Anomaly Survey Chambers (The House / Babel non-Euclidean
   corridors, Stilled Ground, The Press, Lake That Falls, and LEY-1..5 nodes).
   Every anomaly chamber & Extraplanar sanctum is non-residential (residence: false)
   and strictly observes the 0%-human-alphabet geometric epigraphy law.
   ====================================================================== */
(function (IX) {
  'use strict';
  if (!IX || !IX.sets || IX.sets.byName.extraplanar) return;
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle;
  const ITEM = IX.ITEM_ROLES;
  const RICH = 0.88, SANCTUM = 0.94, DELVE = 0.68;

  if (!IX.CULTURE_FAMILY.extraplanar) IX.CULTURE_FAMILY.extraplanar = ['ancient', 'yusar'];

  const extKind = function (k, spec, alias, w) {
    if (!IX.PROGRAMS[k]) {
      IX.PROGRAMS[k] = spec;
      IX.KIND_ALIAS[k] = alias;
      IX.KIND_WEIGHT[k] = w == null ? 1.8 : w;
    }
  };

  extKind('ext_ophanim_sanctum', {
    require: [
      { need: 'lectern', types: ['shrine'], n: 1 },
      { need: 'altar_table', types: ['table'], n: 1 },
      { need: 'chandelier', types: ['lamp'], anchors: ['ceiling'], n: 1 }
    ],
    optional: [
      { types: ['brazier'], max: 2 },
      { types: ['statue', 'monument'], max: 2 },
      { types: ['chair'], max: 2 },
      { types: ['screen'], max: 1 }
    ],
    extra: 6.5
  }, ['shrine', 'sanctuary', 'hall', 'audience', 'court'], 2.1);

  extKind('ext_noh_chorus_hall', {
    require: [
      { need: 'throne', types: ['chair'], n: 1 },
      { need: 'mask_screen', types: ['screen'], n: 1 },
      { need: 'vesper_bell', types: ['monument'], n: 1 }
    ],
    optional: [
      { types: ['lamp'], anchors: ['ceiling'], max: 1 },
      { types: ['brazier'], max: 2 },
      { types: ['statue'], max: 2 },
      { types: ['table'], max: 1 }
    ],
    extra: 6.5
  }, ['audience', 'sanctuary', 'shrine', 'hall', 'court'], 2.0);

  extKind('ext_tesseract_vault', {
    require: [
      { need: 'reliquary', types: ['altar'], n: 1 },
      { need: 'vitrine', types: ['storage'], roles: ITEM, n: 1 }
    ],
    optional: [
      { types: ['shelf'], max: 2 },
      { types: ['statue', 'monument'], max: 2 },
      { types: ['brazier', 'lamp'], max: 2 }
    ],
    extra: 6
  }, ['sanctuary', 'shrine', 'vault', 'study', 'hall'], 2.0);

  extKind('ext_babel_survey_room', {
    require: [
      { need: 'measure_desk', types: ['desk'], n: 2 },
      { need: 'corridor_wardrobe', types: ['storage'], roles: ITEM, n: 1 }
    ],
    optional: [
      { types: ['chair'], max: 2 },
      { types: ['shelf', 'storage'], max: 2 },
      { types: ['monument'], max: 1 },
      { types: ['brazier'], max: 1 }
    ],
    extra: 6
  }, ['study', 'office', 'lab', 'signals', 'hall', 'antechamber'], 1.8);

  extKind('ext_stilled_observatory', {
    require: [
      { need: 'hourglass', types: ['monument'], n: 1 },
      { need: 'lotus_pedestal', types: ['statue'], n: 2 },
      { need: 'vitrine', types: ['storage'], roles: ITEM, n: 1 }
    ],
    optional: [
      { types: ['desk', 'table'], max: 1 },
      { types: ['chair'], max: 1 },
      { types: ['lamp', 'brazier'], max: 2 }
    ],
    extra: 6
  }, ['study', 'sanctuary', 'shrine', 'lab', 'hall'], 1.8);

  extKind('ext_ley_resonator_lab', {
    require: [
      { need: 'wafer_racks', types: ['shelf'], n: 2 },
      { need: 'measure_desk', types: ['desk'], n: 1 }
    ],
    optional: [
      { types: ['storage'], roles: ITEM, max: 1 },
      { types: ['altar', 'monument'], max: 1 },
      { types: ['brazier'], max: 2 }
    ],
    extra: 5.5
  }, ['lab', 'study', 'workshop', 'store', 'sanctuary', 'hall'], 1.8);

  const AP8 = Math.cos(Math.PI / 8);
  const L = [];
  const add = function (it) {
    it.culture = 'extraplanar';
    it.residence = false;
    L.push(it);
    return it;
  };

  const extBody = function (id, w, d, n, program, o) {
    o = o || {};
    const cx = o.cx == null ? 0 : o.cx;
    const cz = o.cz == null ? 0 : o.cz;
    const sh = o.sh == null ? 4.2 : o.sh;
    const doorX = o.doorX == null ? 0 : o.doorX;
    const doorW = o.doorW == null ? 1.6 : o.doorW;
    return {
      id: id,
      poly: rect(w, d, cx, cz),
      y: o.G == null ? 0.45 : o.G,
      levels: Array.from({ length: n }, function () { return { h: sh }; }),
      wall: o.wall == null ? 0.36 : o.wall,
      roof: 'flat',
      doors: o.doors || [{ at: [cx + doorX, cz + d / 2], w: doorW }],
      program: program
    };
  };

  add({
    key: 'ext-ophanim-chariot-sanctum',
    name: 'Ophanim Celestial-Brass Chariot & Rose-Window Sanctum',
    wealth: SANCTUM, types: ['religious', 'civic'], lot: [22.0, 22.0],
    bodies: [{
      id: 'ophanim_oct', poly: circle(7.4, 8), y: 0.55,
      levels: [{ h: 4.8 }], wall: 0.38, roof: 'flat',
      doors: [{ at: [0, +(7.4 * AP8).toFixed(3)], w: 1.8 }],
      program: ['ext_ophanim_sanctum']
    }],
    note: 'octagonal celestial-brass sanctum beneath an eyed Ophanim wheel chandelier, rose-glass lectern, and obsidian astrolabe altar'
  });

  add({
    key: 'ext-noh-seven-mask-chorus-hall',
    name: 'Noh-Porcelain Chorus Screen & Exo-Rib Throne Hall',
    wealth: SANCTUM, types: ['religious', 'civic'], lot: [22.0, 17.0],
    bodies: [extBody('chorus_hall', 15.6, 11.2, 1, ['ext_noh_chorus_hall', 'ext_ophanim_sanctum'], { G: 0.5, sh: 4.5, doorW: 1.8 })],
    note: 'glazed white Noh-porcelain and kintsugi-gold audience chamber with triptych mask screens, exo-rib throne, and Vesper bell gantry'
  });

  add({
    key: 'ext-tesseract-reliquary-vault',
    name: '4D Obsidian-Chrome Tesseract & Starlight Reliquary Vault',
    wealth: RICH, types: ['religious', 'funerary'], lot: [18.0, 16.0],
    bodies: [extBody('tesseract_vault', 12.8, 10.4, 1, ['ext_tesseract_vault'], { G: 0.5, sh: 4.4, doorW: 1.6 })],
    note: 'containment vault enshrining a 4D Schlegel hypercube reliquary altar and celestial-brass starlight mirror vitrines'
  });

  add({
    key: 'anom-babel-house-survey-post',
    name: 'The House (Babel) Non-Euclidean Spatial-Drift Survey Chamber',
    wealth: DELVE, types: ['civic', 'infrastructure'], lot: [20.0, 15.0],
    bodies: [extBody('babel_survey', 14.4, 9.6, 1, ['ext_babel_survey_room'], { G: 0.35, sh: 4.0, doorW: 1.45 })],
    note: 'dark ashlar and obsidian threshold survey room inside The House, equipped with Navidson drift desks and looping-corridor wardrobes'
  });

  add({
    key: 'anom-babel-shifting-vestibule',
    name: 'The House (Babel) Shifting-Corridor Asymmetric Vestibule',
    wealth: DELVE, types: ['civic', 'infrastructure'], lot: [24.0, 18.0],
    bodies: [
      extBody('babel_west_wing', 9.2, 11.4, 2, [['ext_babel_survey_room'], ['ext_stilled_observatory']], { cx: -4.8, G: 0.35, sh: 3.9, doorW: 1.4 }),
      extBody('babel_east_wing', 8.8, 8.6, 1, ['ext_tesseract_vault'], { cx: 4.8, cz: 1.4, G: 0.35, sh: 4.6, doorW: 1.4 })
    ],
    note: 'multi-height non-Euclidean vestibule inside Babel whose inner rooms exceed outer survey tape baselines'
  });

  add({
    key: 'anom-stilled-ground-observatory',
    name: 'Stilled-Ground Frozen-Stream Chrono-Observatory',
    wealth: RICH, types: ['civic', 'religious'], lot: [17.0, 15.0],
    bodies: [extBody('stilled_obs', 12.2, 9.4, 1, ['ext_stilled_observatory'], { G: 0.45, sh: 4.2, doorW: 1.55 })],
    note: 'temporal-gradient study framing a motionless amber-sand hourglass plinth between fluted alabaster lotus oculus pedestals'
  });

  add({
    key: 'anom-ley-chord-capacitor-lab',
    name: 'Valley LEY-Chord Wafer Capacitor & Harmonic Chamber',
    wealth: RICH, types: ['industry', 'infrastructure'], lot: [18.0, 14.0],
    bodies: [extBody('ley_lab', 13.2, 8.8, 1, ['ext_ley_resonator_lab'], { G: 0.4, sh: 4.0, doorW: 1.6 })],
    note: 'LEY-1..5 Cherenkov crystal wafer rack gallery and harmonic calibration chamber'
  });

  IX.sets.add({
    set: 'extraplanar',
    title: 'Extraplanar & Valley Anomalies: Ophanim Sanctums, Noh Chorus Halls & The House (Babel)',
    culture: 'extraplanar',
    items: L
  });
})(KratorInteriors);
