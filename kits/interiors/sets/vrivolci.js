/* ======================== Interior set: Free Giants / Vrivolci (kits/vrivolci) ========================
   The interiors of the Free Giants / Vrivolci kit (Tallwalls / Da-Talwal / Talodunon on Greenstep:
   kits/vrivolci/PLAN.md, biomes/greenstep/PLAN.md): Gaulish fern/reed thatch, crossed gable-horns,
   cedar murus cribbing, clockwise spirals and Freedman's Torcs overlaid onto Dalab cyclopean/battered
   drums and Shumari flood-basalt/travertine/ironstone ablaq & ishigaki substrates, shared by 3.2-3.8 m
   four- and two-armed Free Giants and escaped human Vothic & Dalabi freedmen.
   One item per defBuilding key across src/50-52 dwellings, 54m modular houses, 56 terrace rille street,
   60 cult, 61 civic, 62 defence, 64 works, 65 trades and 66 farms (41 items: 39 furnished buildings,
   2 solid monolith/rampart skips).
   Furniture culture: `vrivolci` (kits/catalog/krator-master-furniture-vrivolci.js, including the 6
   bespoke Vrivolci hero stations and dual-scale Giant + freedman furnishings), chained to `talovolci`,
   `dalab`, `shumari`, `generic`, `scrap`.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle, R3 = IX.round;
  const POOR = 0.24, MID = 0.55, CIVIC = 0.70, RICH = 0.86;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];
  if (!IX.CULTURE_FAMILY.vrivolci) IX.CULTURE_FAMILY.vrivolci = ['talovolci', 'dalab', 'shumari', 'generic', 'scrap'];
  const cDoor = function (r, cx, cz, w) {
    return { at: [cx || 0, R3((cz || 0) + r * Math.cos(Math.PI / 12))], w: w, swing: 'none' };
  };
  const rDoor = function (w, d, cx, cz, dx, dw, back) {
    return { at: [R3((cx || 0) + (dx || 0)), R3((cz || 0) + (back ? -d / 2 : d / 2))], w: dw, swing: 'none' };
  };
  const dualDoors = function (w, d, cx, cz, gx, hx, gw) {
    return [
      rDoor(w, d, cx, cz, gx, gw || 2.45, false),
      rDoor(w, d, cx, cz, hx, 1.30, false)
    ];
  };
  const L = [];
  const add = function (it) {
    if (!it.culture) it.culture = 'vrivolci';
    L.push(it);
    return it;
  };
  const skip = function (key, name, why, types) {
    return add({ key: key, name: name, types: types || ['civic'], skip: why });
  };

  /* ---------------- POOR GIANT DRUMS & FREEDMAN RUNAWAY COTS (src/50-vr-dwell-poor.js) */
  add({
    key: 'vr_giant_drum_roundhouse', name: 'Battered-drum Giant fern-thatch roundhouse', wealth: POOR, types: SF, lot: [16.2, 17.8],
    bodies: [{
      id: 'drum', poly: circle(5.85, 12, 0, -0.75), y: 0.62, levels: [{ h: 5.22 }], wall: 0.62, roof: 'hip',
      doors: [cDoor(5.85, 0, -0.75, 2.45)], program: ['cottage']
    }],
    note: 'Dalab-battered cyclopean and ochre rammed-earth drum under a steep Gaulish fern-thatch cone (4.45 m Giant portal)'
  });
  add({
    key: 'vr_runaway_freedman_cot', name: 'Runaway freedman ishigaki and breacan cottage', wealth: POOR, types: SF, lot: [10.6, 11.8],
    bodies: [{
      id: 'cot', poly: rect(8.0, 8.4, 0, -0.45), y: 0.48, levels: [{ h: 3.30 }], wall: 0.48, roof: 'gable',
      doors: [rDoor(8.0, 8.4, 0, -0.45, 0, 1.28)], program: ['cottage']
    }],
    note: 'human-scale (2.20 m portal, 3.30 m ceiling) escaped Vothic/Dalabi freedman cottage on a battered basalt plinth'
  });
  add({
    key: 'vr_charcoal_terrace_hut', name: 'Sprawl-oak colliers Giant hut and basalt clamp', wealth: POOR, types: SF.concat(['industry']), lot: [16.8, 15.2],
    bodies: [{
      id: 'hut', poly: rect(10.2, 10.2, -2.2, -0.5), y: 0.56, levels: [{ h: 5.08 }], wall: 0.56, roof: 'gable',
      doors: [rDoor(10.2, 10.2, -2.2, -0.5, 0, 2.40)], program: ['cottage']
    }],
    note: 'the Giant colliers house; the smoking basalt-and-turf charcoal clamp on +x is solid'
  });
  add({
    key: 'vr_herder_ishigaki_cot', name: 'Mare-terrace herder ishigaki cot and fold', wealth: POOR, types: SF.concat(['farm']), lot: [18.6, 15.8],
    bodies: [{
      id: 'cot', poly: rect(11.2, 10.6, -2.6, -0.55), y: 0.58, levels: [{ h: 5.12 }], wall: 0.56, roof: 'gable',
      doors: dualDoors(11.2, 10.6, -2.6, -0.55, -1.3, 2.5, 2.40), program: ['cottage']
    }],
    note: 'dual-scale Giant and freedman herder house; the walled basalt kraal on +x is open'
  });

  /* ---------------- DUAL-SCALE MIDDLE STEADINGS & SHOP-HOUSES (src/51-vr-dwell-mid.js) */
  add({
    key: 'vr_dual_terrace_house', name: 'Dual-scale ablaq and thatch terrace house', wealth: MID, types: SF, lot: [19.6, 18.6],
    bodies: [{
      id: 'terrace', poly: rect(15.8, 13.2, 0, -0.75), y: 0.74, levels: [{ h: 5.45 }], wall: 0.58, roof: 'gable',
      doors: dualDoors(15.8, 13.2, 0, -0.75, -1.6, 2.6, 2.45), program: ['living', 'kitchen', 'bedroom', 'bedroom']
    }],
    note: 'shared Free Giant and human freedman household entered through paired 4.45 m and 2.20 m portals'
  });
  add({
    key: 'vr_hollow_way_shop_house', name: 'Hollow-Way dual-scale artisan shop-house', wealth: MID, types: ['shop'].concat(SF), lot: [17.8, 17.6],
    bodies: [{
      id: 'shop_house', poly: rect(14.4, 12.4, 0, -0.65), y: 0.68, levels: [{ h: 5.35 }], wall: 0.56, roof: 'gable',
      doors: dualDoors(14.4, 12.4, 0, -0.65, -1.5, 2.4, 2.45), program: ['shop', 'living', 'bedroom']
    }],
    note: 'Da-Holwey ablaq shop-house with breacan street awning and dual-scale entrances'
  });
  add({
    key: 'vr_freedman_court', name: 'Shared Giant and freedman sanctuary court', wealth: MID, types: SF, lot: [21.4, 20.6],
    bodies: [{
      id: 'court_hall', poly: rect(17.6, 9.8, 0, -3.4), y: 0.66, levels: [{ h: 5.32 }], wall: 0.58, roof: 'gable',
      doors: dualDoors(17.6, 9.8, 0, -3.4, -1.8, 2.6, 2.45), program: ['living', 'kitchen', 'bedroom', 'bedroom']
    }],
    note: 'the Dalab-battered rear hall behind its murus-walled warm-brazier sanctuary courtyard'
  });

  /* ---------------- TORC-CAPTAIN & TRILITHON RICH COMPOUNDS (src/52-vr-dwell-rich.js) */
  add({
    key: 'vr_torc_captain_hall', name: 'Torc-captain ablaq and Gaulish gable hall', wealth: RICH, types: SF, lot: [22.8, 20.8],
    bodies: [{
      id: 'hall', poly: rect(19.0, 14.4, 0, -0.85), y: 0.88, levels: [{ h: 5.95 }], wall: 0.62, roof: 'gable',
      doors: dualDoors(19.0, 14.4, 0, -0.85, -1.8, 2.8, 2.58), program: ['vr_council_hall', 'kitchen', 'bedroom', 'bedroom']
    }],
    note: 'monumental Shumari-ablaq and cedar-murus Torc-captain hall with bespoke council seat and defaced-Eye oath stone'
  });
  add({
    key: 'vr_chieftain_trilithon_dun', name: 'Great Dalab-drum and Gaulish thatch chieftain dun', wealth: RICH, types: SF.concat(['civic']), lot: [23.8, 24.8],
    bodies: [{
      id: 'dun', poly: circle(8.65, 12, 0, -0.85), y: 0.92, levels: [{ h: 6.05 }], wall: 0.68, roof: 'hip',
      doors: [cDoor(8.65, 0, -0.85, 2.60)], program: ['vr_council_hall', 'kitchen', 'bedroom']
    }],
    note: '17.3 m Dalab-cyclopean drum crowned by a soaring Gaulish spiral-fern thatch cone and gold Freedmans Torc'
  });

  /* ---------------- MODULAR HOUSES & TALLWALLS TERRACE STREET (src/54m-vr-mod-draw.js, 56-vr-terrace-street.js) */
  add({
    key: 'vr_mod_poor', name: 'Modular Vrivolci drum-and-thatch house (poor)', wealth: POOR, types: SF, lot: [16.2, 17.8],
    bodies: [{
      id: 'drum', poly: circle(5.7, 12, 0, -0.75), y: 0.58, levels: [{ h: 5.17 }], wall: 0.60, roof: 'hip',
      doors: [cDoor(5.7, 0, -0.75, 2.35)], program: ['cottage']
    }],
    note: 'default v=0 fallback; live kit records supply exact per-seed `CURREC.ix = H.interior`'
  });
  add({
    key: 'vr_mod_middle', name: 'Modular Vrivolci dual-scale terrace house (middle)', wealth: MID, types: SF, lot: [20.4, 20.8],
    bodies: [{
      id: 'terrace', poly: rect(15.6, 13.0, 0, -0.80), y: 0.74, levels: [{ h: 5.47 }], wall: 0.58, roof: 'gable',
      doors: dualDoors(15.6, 13.0, 0, -0.80, -1.35, 2.55, 2.35), program: ['living', 'bedroom', 'kitchen']
    }],
    note: 'default v=0 fallback; live kit records supply exact per-seed `CURREC.ix = H.interior`'
  });
  add({
    key: 'vr_mod_rich', name: 'Modular Vrivolci Torc-council compound (rich)', wealth: RICH, types: SF, lot: [23.6, 22.8],
    bodies: [{
      id: 'compound', poly: rect(18.4, 15.0, 0, -0.80), y: 0.92, levels: [{ h: 5.87 }], wall: 0.58, roof: 'gable',
      doors: dualDoors(18.4, 15.0, 0, -0.80, -1.35, 2.55, 2.35), program: ['vr_council_hall', 'bedroom', 'kitchen']
    }],
    note: 'default v=0 fallback; live kit records supply exact per-seed `CURREC.ix = H.interior`'
  });
  add({
    key: 'vr_tallwalls_terrace_street', name: 'Tallwalls flood-basalt terrace and rille street', wealth: MID, types: SF.concat(['infrastructure']), lot: [32.0, 24.8],
    bodies: [{
      id: 'west_hall', poly: rect(11.2, 12.8, -8.8, -0.6), y: 0.78, levels: [{ h: 5.35 }], wall: 0.58, roof: 'gable',
      doors: dualDoors(11.2, 12.8, -8.8, -0.6, -1.2, 2.3, 2.40), program: ['living', 'bedroom']
    }],
    note: 'the hollow dual-scale west rille-artisan house beside the bridged Clodosriba water channel; the east drum across the rille is a scenic vignette shell'
  });

  /* ---------------- SACRED SANCTUARIES & OATH MONUMENTS (src/60-vr-cult.js) */
  add({
    key: 'vr_unchained_hall', name: 'Hall of the Unchained sanctuary and torc-forge', wealth: RICH, types: ['religious', 'civic'], lot: [24.6, 22.4],
    bodies: [{
      id: 'sanctuary', poly: rect(21.0, 15.8, 0, -0.85), y: 0.96, levels: [{ h: 6.25 }], wall: 0.66, roof: 'gable',
      doors: dualDoors(21.0, 15.8, 0, -0.85, -2.0, 3.0, 2.65), program: ['vr_unchained_hall']
    }],
    note: 'Da-Frimenhaus / Vrinemeton sanctuary holding the Freedmans Torc collar-melting hearth, subdermal-marker excision surgery table, and defaced-Eye broken-shackle shrine'
  });
  add({
    key: 'vr_spiral_trilithon_shrine', name: 'Spiral-recarved trilithon drum shrine', wealth: CIVIC, types: ['religious'], lot: [18.8, 19.8],
    bodies: [{
      id: 'shrine', poly: circle(6.45, 12, 0, -0.65), y: 0.72, levels: [{ h: 5.35 }], wall: 0.64, roof: 'hip',
      doors: [cDoor(6.45, 0, -0.65, 2.45)], program: ['shrine']
    }],
    note: 'circular Dalab-cyclopean drum shrine recarved with clockwise spirals under Gaulish thatch'
  });
  skip('vr_defaced_eye_monument', 'Chiselled-Eye and Freedmans Torc oath monolith', 'freestanding salvaged gateway monolith recarved with spiral and Torc', ['religious', 'civic']);
  add({
    key: 'vr_barrow_cairn', name: 'Unchained ancestor basalt and turf barrow', wealth: CIVIC, types: ['funerary', 'religious'], lot: [18.2, 19.4],
    bodies: [{
      id: 'chamber', poly: circle(6.25, 12, 0, -0.65), y: 0.62, levels: [{ h: 5.15 }], wall: 0.64, roof: 'hip',
      doors: [cDoor(6.25, 0, -0.65, 2.45)], program: ['shrine']
    }],
    note: 'ablaq-and-murus ancestor barrow chamber capped by green turf and a gilt Freedmans Torc'
  });

  /* ---------------- COUNCIL OF TORCS & CIVIC SANCTUARIES (src/61-vr-civic.js) */
  add({
    key: 'vr_council_of_torcs', name: 'Council of Torcs dual-scale moot hall', wealth: RICH, types: ['civic'], lot: [25.4, 20.6],
    bodies: [{
      id: 'council_hall', poly: rect(22.0, 14.8, 0, -0.85), y: 0.90, levels: [{ h: 6.15 }], wall: 0.64, roof: 'gable',
      doors: dualDoors(22.0, 14.8, 0, -0.85, -2.0, 3.0, 2.65), program: ['vr_council_hall', 'study']
    }],
    note: 'great dual-scale moot hall where Free Giant and human freedman Torc-speakers sit as equals'
  });
  add({
    key: 'vr_runaway_sanctuary_inn', name: 'Runaway sanctuary inn and breacan tavern', wealth: MID, types: ['inn', 'tavern'], lot: [21.2, 18.6],
    bodies: [{
      id: 'inn', poly: rect(17.8, 13.4, 0, -0.75), y: 0.72, levels: [{ h: 5.45 }], wall: 0.58, roof: 'gable',
      doors: dualDoors(17.8, 13.4, 0, -0.75, -1.8, 2.6, 2.50), program: ['tavern', 'dormitory']
    }],
    note: 'Hollow-Way sanctuary tavern and refuge bunk-hall for newly arrived runaways'
  });
  add({
    key: 'vr_rille_plunge_bath', name: 'Warm rille-fed ablaq bathhouse and infirmary', wealth: CIVIC, types: ['civic', 'infrastructure'], lot: [20.6, 18.4],
    bodies: [{
      id: 'bath_hall', poly: rect(13.8, 13.2, -2.2, -0.65), y: 0.68, levels: [{ h: 5.35 }], wall: 0.58, roof: 'gable',
      doors: dualDoors(13.8, 13.2, -2.2, -0.65, -1.4, 2.4, 2.45), program: ['workshop', 'dormitory']
    }],
    note: 'warm volcanic-rille infirmary and sweat-hall; the steaming basalt plunge basin on +x is open'
  });
  add({
    key: 'vr_caravan_truce_court', name: 'Gate-Step caravan truce court and customs house', wealth: MID, types: ['civic', 'market'], lot: [22.4, 19.4],
    bodies: [{
      id: 'truce_hall', poly: rect(18.8, 13.8, 0, -0.75), y: 0.70, levels: [{ h: 5.40 }], wall: 0.60, roof: 'gable',
      doors: dualDoors(18.8, 13.8, 0, -0.75, -1.8, 2.7, 2.50), program: ['mn_weigh_house', 'study']
    }],
    note: 'Da-Geytstep neutral caravan weigh-hall and truce registry'
  });
  add({
    key: 'vr_lore_stave_school', name: 'Ogham-stave and freedman literacy hall', wealth: MID, types: ['civic'], lot: [18.2, 18.8],
    bodies: [{
      id: 'school', poly: circle(6.35, 12, 0, -0.65), y: 0.66, levels: [{ h: 5.25 }], wall: 0.62, roof: 'hip',
      doors: [cDoor(6.35, 0, -0.65, 2.45)], program: ['study']
    }],
    note: 'dual-script Talovolci Ogham and freedman folk-letter school drum'
  });
  add({
    key: 'vr_envoy_truce_lodge', name: 'Talovolci-kin and truce envoy ablaq lodge', wealth: RICH, types: ['civic'].concat(SF), lot: [19.6, 18.4],
    bodies: [{
      id: 'envoy_hall', poly: rect(16.0, 13.2, 0, -0.75), y: 0.76, levels: [{ h: 5.55 }], wall: 0.58, roof: 'gable',
      doors: dualDoors(16.0, 13.2, 0, -0.75, -1.6, 2.6, 2.50), program: ['vr_council_hall', 'kitchen', 'bedroom']
    }],
    note: 'diplomatic ablaq-and-thatch lodge hosting highland Talovolci kin and Shumari truce envoys'
  });

  /* ---------------- TALLWALLS BASALT-MURUS DEFENCE (src/62-vr-defence.js) */
  add({
    key: 'vr_tallwalls_gate', name: 'Tallwalls twin-drum basalt and murus gatehouse', wealth: CIVIC, types: ['infrastructure', 'civic'], lot: [24.8, 16.4],
    bodies: [{
      id: 'west_bastion', poly: rect(7.8, 10.8, -7.4, -0.45), y: 0.68, levels: [{ h: 5.45 }], wall: 0.66, roof: 'gable',
      doors: dualDoors(7.8, 10.8, -7.4, -0.45, -1.0, 1.9, 2.40), program: ['guard']
    }],
    note: 'the hollow dual-scale west guard bastion flanking the 5.6 m clear Giant carriageway; the east cyclopean drum bastion is solid'
  });
  skip('vr_murus_ishigaki_wall', 'Tallwalls flood-basalt and cedar murus rampart', 'solid four-arm Giant basalt-and-cedar murus curtain wall', ['infrastructure']);
  add({
    key: 'vr_gorge_catapult_bastion', name: 'Gorge watchtower and four-arm torsion bastion', wealth: CIVIC, types: ['infrastructure', 'civic'], lot: [15.8, 16.4],
    bodies: [{
      id: 'bastion', poly: rect(11.4, 11.4, 0, -0.65), y: 0.72, levels: [{ h: 5.30 }], wall: 0.66, roof: 'gable',
      doors: dualDoors(11.4, 11.4, 0, -0.65, -1.2, 2.2, 2.40), program: ['guard']
    }],
    note: 'ground watch-chamber beneath the upper torsion boulder-thrower and warm fire-beacon deck'
  });
  add({
    key: 'vr_four_arm_barracks', name: 'Four-arm champion and freedman muster barracks', wealth: CIVIC, types: ['civic', 'infrastructure'], lot: [22.4, 17.8],
    bodies: [{
      id: 'barracks', poly: rect(19.0, 12.8, 0, -0.7), y: 0.72, levels: [{ h: 5.55 }], wall: 0.60, roof: 'gable',
      doors: dualDoors(19.0, 12.8, 0, -0.7, -1.8, 2.7, 2.50), program: ['barracks', 'armoury']
    }],
    note: 'dual-scale muster hall and armoury for four-armed Giant champions and freedman scouts'
  });
  add({
    key: 'vr_gatestep_toll_fort', name: 'Gate-Step escarpment capstan watch-fort', wealth: MID, types: ['infrastructure', 'civic'], lot: [18.4, 16.2],
    bodies: [{
      id: 'watch_hall', poly: rect(11.8, 11.2, -2.2, -0.6), y: 0.66, levels: [{ h: 5.25 }], wall: 0.60, roof: 'gable',
      doors: dualDoors(11.8, 11.2, -2.2, -0.6, -1.2, 2.3, 2.40), program: ['mn_weigh_house']
    }],
    note: 'the escarpment toll and guard hall beside the outdoor cedar capstan winch deck on +x'
  });

  /* ---------------- RILLE-FORGES & EXTRACTIVE WORKS (src/64-vr-works.js) */
  add({
    key: 'vr_rille_water_forge', name: 'Hollow-Way four-arm waterwheel rille-forge', wealth: MID, types: ['industry', 'shop'], lot: [21.4, 16.8],
    bodies: [{
      id: 'forge_floor', poly: rect(14.2, 11.8, -2.2, -0.6), y: 0.68, levels: [{ h: 5.45 }], wall: 0.60, roof: 'gable',
      doors: dualDoors(14.2, 11.8, -2.2, -0.6, -1.4, 2.5, 2.48), program: ['vr_rille_forge']
    }],
    note: 'houses the bespoke twin-anvil four-arm Giant smithing rig driven by the 4.5 m overshot rille waterwheel on +x'
  });
  add({
    key: 'vr_madder_weld_dyeworks', name: 'Breacan warp-loom and basalt-vat dyeworks', wealth: MID, types: ['industry', 'shop'], lot: [19.6, 16.2],
    bodies: [{
      id: 'loom_hall', poly: rect(12.8, 11.4, -2.4, -0.55), y: 0.62, levels: [{ h: 5.25 }], wall: 0.56, roof: 'gable',
      doors: dualDoors(12.8, 11.4, -2.4, -0.55, -1.3, 2.4, 2.40), program: ['gu_weaver_shop']
    }],
    note: 'the breacan weaving hall; the basalt madder, weld and woad vats stand outdoors on +x'
  });
  add({
    key: 'vr_cork_timber_mill', name: 'Sprawl-oak cork and tier-cedar timber mill', wealth: MID, types: ['industry'], lot: [20.4, 16.2],
    bodies: [{
      id: 'mill_hall', poly: rect(13.6, 11.2, -2.0, -0.55), y: 0.62, levels: [{ h: 5.25 }], wall: 0.56, roof: 'gable',
      doors: dualDoors(13.6, 11.2, -2.0, -0.55, -1.3, 2.4, 2.40), program: ['workshop', 'store']
    }],
    note: 'Greenstep sprawl-oak cork-stripping and cedar carpentry hall'
  });
  add({
    key: 'vr_basalt_quarry_yard', name: 'Columnar flood-basalt and spiral-mason yard', wealth: MID, types: ['industry'], lot: [18.8, 15.6],
    bodies: [{
      id: 'mason_hall', poly: rect(11.8, 10.8, -2.4, -0.5), y: 0.60, levels: [{ h: 5.15 }], wall: 0.58, roof: 'gable',
      doors: dualDoors(11.8, 10.8, -2.4, -0.5, -1.2, 2.3, 2.40), program: ['workshop']
    }],
    note: 'the spiral-recarving and basalt-dressing hall beside the hexagonal column yard on +x'
  });
  add({
    key: 'vr_lava_tube_mine', name: 'Lava-tube iron and copper adit headhouse', wealth: POOR, types: ['industry'], lot: [16.8, 15.8],
    bodies: [{
      id: 'adit_hall', poly: rect(13.2, 11.0, 0, -0.55), y: 0.58, levels: [{ h: 5.15 }], wall: 0.62, roof: 'gable',
      doors: [rDoor(13.2, 11.0, 0, -0.55, 0, 2.45)], program: ['mn_weigh_house']
    }],
    note: 'Dalab-battered basalt adit headhouse over a Greenstep iron and sulfur lava tube'
  });
  add({
    key: 'vr_salt_seep_pans', name: 'Mineral-seep basalt brine pans and boiling hall', wealth: MID, types: ['industry'], lot: [18.8, 15.4],
    bodies: [{
      id: 'boiling_hall', poly: rect(11.2, 10.6, -2.8, -0.5), y: 0.58, levels: [{ h: 5.12 }], wall: 0.56, roof: 'gable',
      doors: dualDoors(11.2, 10.6, -2.8, -0.5, -1.1, 2.2, 2.40), program: ['ds_salt_works']
    }],
    note: 'the warm mineral-seep boiling house beside two travertine-lined basalt salt pans on +x'
  });

  /* ---------------- TOWN TRADES & RILLE-QUAY (src/65-vr-trades.js) */
  add({
    key: 'vr_truce_bazaar_hall', name: 'Tallwalls dual-scale market and breacan bazaar', wealth: MID, types: ['market', 'shop'], lot: [22.4, 18.4],
    bodies: [{
      id: 'bazaar', poly: rect(19.0, 13.2, 0, -0.7), y: 0.72, levels: [{ h: 5.55 }], wall: 0.58, roof: 'gable',
      doors: dualDoors(19.0, 13.2, 0, -0.7, -1.8, 2.7, 2.52), program: ['shop', 'store']
    }],
    note: 'covered dual-scale market hall shaded by a checked breacan street canopy'
  });
  add({
    key: 'vr_brewhouse_still', name: 'Terrace ale and copper-still brewhouse drum', wealth: MID, types: ['industry', 'tavern'], lot: [18.2, 19.2],
    bodies: [{
      id: 'brewhouse', poly: circle(6.35, 12, 0, -0.65), y: 0.66, levels: [{ h: 5.25 }], wall: 0.62, roof: 'hip',
      doors: [cDoor(6.35, 0, -0.65, 2.45)], program: ['workshop']
    }],
    note: 'ablaq-and-murus terrace millet/paddy-ale and copper-still brewhouse drum'
  });
  add({
    key: 'vr_bakery', name: 'Battered-basalt communal terrace bakehouse', wealth: MID, types: ['shop', 'industry'], lot: [16.4, 16.6],
    bodies: [{
      id: 'bakery', poly: rect(12.8, 11.4, 0, -0.55), y: 0.60, levels: [{ h: 5.15 }], wall: 0.56, roof: 'gable',
      doors: dualDoors(12.8, 11.4, 0, -0.55, -1.3, 2.4, 2.40), program: ['ds_tannur', 'shop']
    }],
    note: 'communal dual-scale terrace bakehouse with domed basalt bread ovens'
  });
  add({
    key: 'vr_butcher_smokehouse', name: 'Giant butcher hall and basalt smokehouse', wealth: MID, types: ['shop', 'industry'], lot: [18.4, 15.8],
    bodies: [{
      id: 'butcher', poly: rect(11.8, 10.8, -2.2, -0.5), y: 0.60, levels: [{ h: 5.15 }], wall: 0.56, roof: 'gable',
      doors: dualDoors(11.8, 10.8, -2.2, -0.5, -1.2, 2.3, 2.40), program: ['workshop', 'store']
    }],
    note: 'the butcher hall; the conical basalt-and-slate smokehouse stands on +x'
  });
  add({
    key: 'vr_tannery', name: 'Sprawl-oak bark and chitin-harness tannery', wealth: POOR, types: ['industry'], lot: [18.6, 15.4],
    bodies: [{
      id: 'tannery', poly: rect(11.4, 10.6, -2.4, -0.5), y: 0.58, levels: [{ h: 5.12 }], wall: 0.56, roof: 'gable',
      doors: dualDoors(11.4, 10.6, -2.4, -0.5, -1.2, 2.2, 2.40), program: ['workshop']
    }],
    note: 'sprawl-oak bark and millipede-chitin harness currier hall beside outdoor tanning pits'
  });
  add({
    key: 'vr_rille_barge_quay', name: 'Clodosriba rille-barge quay and eel-fishery shed', wealth: POOR, types: ['infrastructure', 'industry'], lot: [18.2, 18.6],
    bodies: [{
      id: 'quay_shed', poly: rect(12.8, 10.4, 0, 1.6), y: 0.62, levels: [{ h: 5.12 }], wall: 0.56, roof: 'gable',
      doors: [
        rDoor(12.8, 10.4, 0, 1.6, -1.3, 2.40, false),
        rDoor(12.8, 10.4, 0, 1.6, 2.4, 1.30, false),
        rDoor(12.8, 10.4, 0, 1.6, 0, 2.35, true)
      ],
      program: ['workshop', 'store']
    }],
    note: 'rille-barge and eel-weir shed opening south to the terrace road and north onto the cedar pier'
  });

  /* ---------------- GREENSTEP FARMS, GRANARIES & MILLIPEDE BARNS (src/66-vr-farms.js) */
  add({
    key: 'vr_paddy_watermill_granary', name: 'Loamstep paddy watermill and ablaq granary', wealth: MID, types: ['industry', 'farm'], lot: [19.8, 16.2],
    bodies: [{
      id: 'granary', poly: rect(13.2, 11.2, -2.0, -0.55), y: 0.68, levels: [{ h: 5.25 }], wall: 0.58, roof: 'gable',
      doors: dualDoors(13.2, 11.2, -2.0, -0.55, -1.3, 2.4, 2.40), program: ['workshop', 'store']
    }],
    note: 'ablaq-and-murus Loamstep rice/millet millhouse beside its cedar overshot wheel on +x'
  });
  add({
    key: 'vr_tube_millipede_barn', name: 'Lava-tube giant-millipede stable and tack barn', wealth: MID, types: ['farm', 'infrastructure'], lot: [21.2, 16.8],
    bodies: [{
      id: 'barn', poly: rect(17.8, 11.8, 0, -0.6), y: 0.62, levels: [{ h: 5.35 }], wall: 0.60, roof: 'gable',
      doors: dualDoors(17.8, 11.8, 0, -0.6, -1.8, 2.8, 2.58), program: ['vr_millipede_barn']
    }],
    note: 'houses the bespoke giant-millipede chitin saddle and bronze harness tack rack'
  });
  add({
    key: 'vr_terrace_orchard_press', name: 'Mare-terrace orchard and paddy farmstead', wealth: MID, types: ['farm', 'industry'], lot: [17.8, 16.4],
    bodies: [{
      id: 'press_hall', poly: rect(14.2, 11.2, 0, -0.55), y: 0.60, levels: [{ h: 5.15 }], wall: 0.56, roof: 'gable',
      doors: dualDoors(14.2, 11.2, 0, -0.55, -1.4, 2.5, 2.40), program: ['workshop', 'store']
    }],
    note: 'dual-scale mare-terrace oil press and sheaf-threshing hall'
  });
  add({
    key: 'vr_boar_fern_fold', name: 'Greenstep dairy and fern-boar drum byre', wealth: MID, types: ['farm'], lot: [20.4, 17.8],
    bodies: [{
      id: 'byre', poly: circle(5.85, 12, -2.8, -0.55), y: 0.60, levels: [{ h: 5.10 }], wall: 0.62, roof: 'hip',
      doors: [cDoor(5.85, -2.8, -0.55, 2.45)], program: ['workshop', 'store']
    }],
    note: 'the battered-drum dairy and fern-boar byre; the walled basalt kraal on +x is open'
  });
  add({
    key: 'vr_lava_mushroom_vault', name: 'Flood-basalt lava-tube fungus vault', wealth: POOR, types: ['farm'], lot: [15.8, 16.2],
    bodies: [{
      id: 'vault', poly: rect(12.2, 11.0, 0, -0.5), y: 0.56, levels: [{ h: 5.05 }], wall: 0.64, roof: 'gable',
      doors: dualDoors(12.2, 11.0, 0, -0.5, -1.2, 2.3, 2.40), program: ['store', 'store']
    }],
    note: 'turf-capped flood-basalt lava-tube mushroom and root vault'
  });

  /* ---------------- TALLWALLS FREEDMEN COURTS, CITADEL MEGALITHS & UNDERGATE CAVERN (src/55, 62b, 64c) */
  add({
    key: 'vr_nazari_freedman_bayt', name: 'Escaped Nazarite basalt and breacan bayt', wealth: MID, types: SF, lot: [11.8, 12.2],
    bodies: [{
      id: 'bayt', poly: rect(9.2, 8.8, 0, -0.45), y: 0.52, levels: [{ h: 3.50 }], wall: 0.48, roof: 'gable',
      doors: [rDoor(9.2, 8.8, 0, -0.45, -0.6, 1.30)], program: ['cottage', 'bedroom']
    }],
    note: 'human-scale (2.20 m portal) escaped Nazarite courtyard bayt with carved cedar bay and breacan shade cloth'
  });
  add({
    key: 'vr_wingman_aerie_loft', name: 'Wingman freedman fine-smith and scarp aerie loft', wealth: MID, types: SF.concat(['shop']), lot: [10.8, 11.6],
    bodies: [{
      id: 'aerie', poly: rect(8.0, 8.4, 0, -0.45), y: 0.56, levels: [{ h: 3.55 }], wall: 0.48, roof: 'gable',
      doors: [rDoor(8.0, 8.4, 0, -0.45, 0, 1.30)], program: ['shop', 'cottage']
    }],
    note: 'escaped Wingman ground-floor fine-smithy and upper cantilevered cedar flight-perch roost'
  });
  add({
    key: 'vr_unchained_dalabi_cot', name: 'Unchained Dalabi runaway battered-earth and thatch cot', wealth: POOR, types: SF, lot: [11.4, 11.8],
    bodies: [{
      id: 'cot', poly: rect(8.4, 8.4, 0, -0.45), y: 0.48, levels: [{ h: 3.35 }], wall: 0.52, roof: 'gable',
      doors: [rDoor(8.4, 8.4, 0, -0.45, 0, 1.28)], program: ['cottage']
    }],
    note: 'liberated Dalabi peasant cottage with chiselled-Eye clockwise spiral lintel and warm amber hearth'
  });
  add({
    key: 'vr_tungang_mason_cell', name: 'Tungang runaway tunnel-mason basalt and turf lodge', wealth: POOR, types: SF.concat(['industry']), lot: [10.8, 11.2],
    bodies: [{
      id: 'lodge', poly: rect(8.2, 8.0, 0, -0.40), y: 0.50, levels: [{ h: 3.35 }], wall: 0.56, roof: 'gable',
      doors: [rDoor(8.2, 8.0, 0, -0.40, 0, 1.32)], program: ['cottage']
    }],
    note: 'escaped Tungang tunnel-mason cyclopean basalt and turf-sod terrace house'
  });
  add({
    key: 'vr_citadel_trilithon_gate', name: 'Tallwalls megalithic trilithon and murus citadel gate', wealth: CIVIC, types: ['infrastructure', 'civic'], lot: [28.4, 17.8],
    bodies: [{
      id: 'guardhouse', poly: rect(8.4, 11.8, -9.0, -0.45), y: 0.76, levels: [{ h: 6.85 }], wall: 0.72, roof: 'gable',
      doors: dualDoors(8.4, 11.8, -9.0, -0.45, -1.1, 2.0, 2.55), program: ['guardroom', 'armoury']
    }],
    note: 'the west four-arm guardhouse; the 7.2 m monolithic trilithon bridge and east murus drum are solid'
  });
  add({
    key: 'vr_great_clan_roundhall', name: 'Great Vrivolci and freedman feast round-hall', wealth: RICH, types: ['civic'].concat(SF), lot: [28.2, 29.2],
    bodies: [{
      id: 'roundhall', poly: circle(11.2, 16, 0, -0.65), y: 0.88, levels: [{ h: 6.60 }], wall: 0.68, roof: 'hip',
      doors: [cDoor(11.2, 0, -0.65, 2.75)], program: ['vr_council_hall', 'kitchen', 'bedroom']
    }],
    note: '22.4 m cyclopean and ablaq clan feast round-hall with shoulder-height (+2.35 m) freedman mezzanine gallery'
  });
  skip('vr_rille_arch_bridge', 'Clodosriba columnar-basalt and ablaq gorge bridge', 'open gorge-spanning stone arch bridge deck, no enclosed room', ['infrastructure']);
  skip('vr_cataract_stair_flight', 'Great Veil compound Giant-and-freedman cataract stair', 'exterior stepped basalt and travertine stair segment', ['infrastructure']);
  add({
    key: 'vr_cavern_wheel_forge', name: 'Undergate waterfall wheel and four-arm trip-hammer forge', wealth: CIVIC, types: ['industry', 'shop'], lot: [24.6, 17.4],
    bodies: [{
      id: 'wheel_forge', poly: rect(14.8, 12.8, -3.2, -0.45), y: 0.68, levels: [{ h: 6.15 }], wall: 0.66, roof: 'flat',
      doors: dualDoors(14.8, 12.8, -3.2, -0.45, -1.8, 2.6, 2.65), program: ['vr_rille_forge']
    }],
    note: 'stone-hooded Undergate four-arm smithy beside its 12.4 m subterranean waterfall wheel on +x'
  });
  add({
    key: 'vr_guano_saltpeter_works', name: 'Da-Holwey lava-tube guano and saltpeter leaching works', wealth: POOR, types: ['industry', 'shop'], lot: [21.6, 16.4],
    bodies: [{
      id: 'nitre_hall', poly: rect(13.2, 12.0, -3.2, -0.45), y: 0.58, levels: [{ h: 5.45 }], wall: 0.60, roof: 'flat',
      doors: dualDoors(13.2, 12.0, -3.2, -0.45, -1.5, 2.4, 2.48), program: ['workshop', 'store']
    }],
    note: 'lava-tube guano boiling and storage hall; the terraced basalt nitre percolator vats on +x are open'
  });
  add({
    key: 'vr_tube_wall_cell', name: 'Undergate rock-cut basalt trilithon and murus gallery cell', wealth: MID, types: SF.concat(['shop']), lot: [15.4, 11.8],
    bodies: [{
      id: 'wall_cell', poly: rect(13.0, 9.0, 0, -0.35), y: 0.52, levels: [{ h: 5.25 }], wall: 0.64, roof: 'flat',
      doors: dualDoors(13.0, 9.0, 0, -0.35, -1.5, 2.3, 2.45), program: ['cottage', 'bedroom']
    }],
    note: 'rock-cut basalt trilithon and cedar-laced murus cell recessed into the Undergate lava-tube wall'
  });
  add({
    key: 'vr_captured_biogel_sanctuary', name: 'Captured Dalab biogel vat and Genepriest hormone sanctuary', wealth: RICH, types: ['civic', 'industry'], lot: [22.8, 19.8],
    bodies: [{
      id: 'biogel_sanctum', poly: rect(19.6, 13.2, 0, -1.65), y: 0.82, levels: [{ h: 5.95 }], wall: 0.64, roof: 'gable',
      doors: dualDoors(19.6, 13.2, 0, -1.65, -1.8, 2.6, 2.55), program: ['workshop', 'study', 'bedroom']
    }],
    note: 'guarded Vrinemeton sanctuary housing raided Dalab stoneware biogel hormone vats and Tallwalls defector Genepriest'
  });

  IX.sets.add({ set: 'vrivolci', title: 'The Free Giants / Vrivolci (Tallwalls)', culture: 'vrivolci', items: L });
})(KratorInteriors);
