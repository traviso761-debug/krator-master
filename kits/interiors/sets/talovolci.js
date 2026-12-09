/* ======================== Interior set: the Talovolci (kits/talovolci) ========================
   The interiors of the Talovolci Cloud-Giant kit (Highland Cloud Giants of the Western Rim & Godstep:
   kits/talovolci/PLAN.md, LORE.md 6.21): one item per defBuilding key across src/50-52 dwellings,
   54m modular houses, 56 rounded-spiral village, 60 cult, 61 civic, 62 defence, 64 works, 65 trades
   and 66 farms (43 items: 39 furnished Cloud-Giant buildings, 4 solid monuments/ramparts skipped).
   Local frame = the builders': origin at the plot centre on the ground, +z the front (the door side),
   metres. Every body's `poly` is the outer face of its `tvHollowBox` / `tvHollowRound` walls in plot
   coordinates (including `W(cx, 0, cz)`), `y` the plinth top, and `doors` the 3.25-3.95 m Cloud-Giant
   portals on `poly`'s edge.
   Furniture culture: `talovolci` (kits/catalog/krator-master-furniture-talovolci.js, including the 5
   bespoke Gallo-Izani & Highland hero stations), chained to `iziz`, `rustic`, `generic`, `scrap`.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle, R3 = IX.round;
  const POOR = 0.22, MID = 0.52, CIVIC = 0.68, RICH = 0.84;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];
  if (!IX.CULTURE_FAMILY.talovolci) IX.CULTURE_FAMILY.talovolci = ['iziz', 'rustic', 'generic', 'scrap'];
  const cDoor = function (r, cx, cz, w) {
    return { at: [cx || 0, R3((cz || 0) + r * Math.cos(Math.PI / 12))], w: w, swing: 'none' };
  };
  const rDoor = function (w, d, cx, cz, dx, dw, back) {
    return { at: [R3((cx || 0) + (dx || 0)), R3((cz || 0) + (back ? -d / 2 : d / 2))], w: dw, swing: 'none' };
  };
  const L = [];
  const add = function (it) {
    if (!it.culture) it.culture = 'talovolci';
    L.push(it);
    return it;
  };
  const skip = function (key, name, why, types) {
    return add({ key: key, name: name, types: types || ['civic'], skip: why });
  };

  /* ---------------- POOR CLOUD-FOREST & PARAMO DWELLINGS (src/50-tv-dwell-poor.js) */
  add({
    key: 'tv_paramo_roundhouse', name: 'Paramo thatch roundhouse', wealth: POOR, types: SF, lot: [12.6, 13.8],
    bodies: [{
      id: 'round', poly: circle(4.75, 12, 0, -0.5), y: 0.38, levels: [{ h: 3.80 }], wall: 0.46, roof: 'hip',
      doors: [cDoor(4.75, 0, -0.5, 1.86)], program: ['cottage']
    }],
    note: 'Gaulish drystone-and-daub Cloud-Giant roundhouse under conical moss-thatch'
  });
  add({
    key: 'tv_forest_cot', name: 'Cloud-forest woodcutter cot', wealth: POOR, types: SF, lot: [10.8, 12.4],
    bodies: [{
      id: 'cot', poly: rect(8.2, 9.0, 0, -0.45), y: 0.36, levels: [{ h: 3.70 }], wall: 0.42, roof: 'gable',
      doors: [rDoor(8.2, 9.0, 0, -0.45, 0, 1.82)], program: ['cottage']
    }],
    note: 'half-timber and wicker woodcutter cottage with 3.25 m Cloud-Giant portal'
  });
  add({
    key: 'tv_herder_bothy', name: 'Upland turf herder bothy', wealth: POOR, types: SF.concat(['farm']), lot: [13.8, 12.8],
    bodies: [{
      id: 'bothy', poly: circle(4.4, 12, -1.6, -0.35), y: 0.40, levels: [{ h: 3.70 }], wall: 0.46, roof: 'hip',
      doors: [cDoor(4.4, -1.6, -0.35, 1.84)], program: ['cottage']
    }],
    note: 'the basalt-and-turf herder roundhouse; the wicker sheepfold on +x is open'
  });
  add({
    key: 'tv_charcoal_hut', name: 'Cloud-oak colliers hut and clamp', wealth: POOR, types: SF.concat(['industry']), lot: [13.6, 12.6],
    bodies: [{
      id: 'hut', poly: circle(4.25, 12, -1.8, -0.3), y: 0.36, levels: [{ h: 3.65 }], wall: 0.44, roof: 'hip',
      doors: [cDoor(4.25, -1.8, -0.3, 1.82)], program: ['cottage']
    }],
    note: 'the colliers roundhouse; the smoking turf beehive charcoal clamp on +x is solid'
  });

  /* ---------------- CLAN STEADINGS & MAGOS MIDDLE DWELLINGS (src/51-tv-dwell-mid.js) */
  add({
    key: 'tv_clan_roundhouse', name: 'Clan sept great roundhouse', wealth: MID, types: SF, lot: [16.8, 18.2],
    bodies: [{
      id: 'round', poly: circle(6.35, 12, 0, -0.65), y: 0.52, levels: [{ h: 4.20 }], wall: 0.50, roof: 'hip',
      doors: [cDoor(6.35, 0, -0.65, 2.05)], program: ['living', 'bedroom']
    }],
    note: '12.7 m diameter clan sept roundhouse with Ogham porch pillars and tartan banners'
  });
  add({
    key: 'tv_godstep_courtyard', name: 'Godstep basalt courtyard steading', wealth: MID, types: SF, lot: [18.4, 18.8],
    bodies: [{
      id: 'hall', poly: rect(15.2, 7.8, 0, -3.6), y: 0.48, levels: [{ h: 4.05 }], wall: 0.52, roof: 'gable',
      doors: [rDoor(15.2, 7.8, 0, -3.6, 0, 1.95)], program: ['living', 'kitchen', 'bedroom']
    }],
    note: 'the vesicular-basalt and murus-gallicus rear hall behind its spiral-paved walled court'
  });
  add({
    key: 'tv_artisan_shop_house', name: 'Magos street artisan shop-house', wealth: MID, types: ['shop'].concat(SF), lot: [13.6, 15.6],
    bodies: [{
      id: 'shophouse', poly: rect(11.2, 11.8, 0, -0.6), y: 0.48, levels: [{ h: 4.00 }, { h: 3.50 }], wall: 0.46, roof: 'gable',
      doors: [rDoor(11.2, 11.8, 0, -0.6, 0, 1.98)], program: [['shop', 'kitchen'], ['living', 'bedroom']]
    }],
    note: 'two-storey Gallo-Gaulish street shop-house with ground shopfront and upper family quarters'
  });
  add({
    key: 'tv_veteran_rowhouse', name: 'Auxiliary veteran twin rowhouse', wealth: MID, types: MF, units: 2, lot: [17.6, 13.8],
    bodies: [
      {
        id: 'west', poly: rect(7.7, 10.6, -3.85, -0.45), y: 0.50, levels: [{ h: 4.00 }], wall: 0.46, roof: 'gable',
        doors: [rDoor(7.7, 10.6, -3.85, -0.45, 0.05, 1.84)], program: ['cottage']
      },
      {
        id: 'east', poly: rect(7.7, 10.6, 3.85, -0.45), y: 0.50, levels: [{ h: 4.00 }], wall: 0.46, roof: 'gable',
        doors: [rDoor(7.7, 10.6, 3.85, -0.45, -0.05, 1.84)], program: ['cottage']
      }
    ],
    note: 'paired opus-vittatum veteran rowhouse units sharing a central party wall'
  });

  /* ---------------- GALLO-IZANI VILLAS & RIX HALLS (src/52-tv-dwell-rich.js) */
  add({
    key: 'tv_veteran_villa', name: 'Legion-veteran Gallo-Izani villa', wealth: RICH, types: SF, lot: [22.4, 21.6],
    bodies: [{
      id: 'tablinum', poly: rect(19.2, 11.8, 0, -2.8), y: 0.68, levels: [{ h: 4.55 }], wall: 0.52, roof: 'gable',
      doors: [rDoor(19.2, 11.8, 0, -2.8, 0, 2.28)], program: ['tv_veteran_hall', 'kitchen', 'bedroom']
    }],
    note: 'Gallo-Izani peristyle villa hall with bespoke Legion veteran lararium behind its five-bay mosaic portico'
  });
  add({
    key: 'tv_rix_townhouse', name: 'Urban Gallo-Izani rix townhouse', wealth: RICH, types: SF, lot: [18.2, 17.8],
    bodies: [{
      id: 'domus', poly: rect(15.4, 13.2, 0, -0.6), y: 0.64, levels: [{ h: 4.28 }, { h: 3.68 }], wall: 0.50, roof: 'gable',
      doors: [rDoor(15.4, 13.2, 0, -0.6, 0, 2.18)], program: [['tv_veteran_hall', 'kitchen'], ['bedroom', 'study']]
    }],
    note: 'two-storey urban rix domus with pedimented marble portico and upper private chambers'
  });
  add({
    key: 'tv_chieftain_dun_hall', name: 'Highland chieftain murus round-hall', wealth: RICH, types: SF.concat(['civic']), lot: [21.6, 22.8],
    bodies: [{
      id: 'dun_hall', poly: circle(8.15, 12, 0, -0.65), y: 0.72, levels: [{ h: 4.65 }], wall: 0.64, roof: 'hip',
      doors: [cDoor(8.15, 0, -0.65, 2.45)], program: ['tv_veteran_hall', 'kitchen', 'bedroom']
    }],
    note: '16.3 m murus-gallicus chieftain round-hall crowned by gilt La Tene triskele'
  });

  /* ---------------- MODULAR HOUSES & ROUNDED-SPIRAL VILLAGE (src/54m-tv-mod-draw.js, 56-tv-spiral-village.js) */
  add({
    key: 'tv_mod_poor', name: 'Modular Talovolci roundhouse cot (poor)', wealth: POOR, types: SF, lot: [13.6, 14.8],
    bodies: [{
      id: 'round', poly: circle(4.8, 12, 0, -0.55), y: 0.38, levels: [{ h: 3.80 }], wall: 0.46, roof: 'hip',
      doors: [cDoor(4.8, 0, -0.55, 1.88)], program: ['cottage']
    }],
    note: 'default v=0 fallback; live kit records supply exact per-seed `CURREC.ix = H.interior`'
  });
  add({
    key: 'tv_mod_middle', name: 'Modular Talovolci clan steading (middle)', wealth: MID, types: SF, lot: [16.8, 18.2],
    bodies: [{
      id: 'steading', poly: rect(12.6, 11.2, 0, -0.65), y: 0.52, levels: [{ h: 4.10 }], wall: 0.46, roof: 'gable',
      doors: [rDoor(12.6, 11.2, 0, -0.65, 0, 1.88)], program: ['living', 'kitchen', 'bedroom']
    }],
    note: 'default v=0 fallback; live kit records supply exact per-seed `CURREC.ix = H.interior`'
  });
  add({
    key: 'tv_mod_rich', name: 'Modular Gallo-Izani portico house (rich)', wealth: RICH, types: SF, lot: [19.6, 20.4],
    bodies: [{
      id: 'villa', poly: rect(14.4, 12.4, 0, -0.65), y: 0.68, levels: [{ h: 4.40 }], wall: 0.46, roof: 'gable',
      doors: [rDoor(14.4, 12.4, 0, -0.65, 0, 1.88)], program: ['tv_veteran_hall', 'kitchen', 'bedroom']
    }],
    note: 'default v=0 fallback; live kit records supply exact per-seed `CURREC.ix = H.interior`'
  });
  add({
    key: 'tv_spiral_village', name: 'Spirladunon rounded-spiral hamlet vignette', wealth: MID, types: SF.concat(['civic']), lot: [34.0, 34.0],
    bodies: [{
      id: 'spiral_hub', poly: circle(5.25, 12, 0, 0), y: 1.36, levels: [{ h: 4.10 }], wall: 0.52, roof: 'hip',
      doors: [cDoor(5.25, 0, 0, 1.95)], program: ['living', 'bedroom']
    }],
    note: 'the hollow central Nemeton/chief round-hall crowning the clockwise ascending spiral lane; the three outer terrace cots are miniature vignette shells'
  });

  /* ---------------- SACRED ARCHITECTURE & OGHAM MONUMENTS (src/60-tv-cult.js) */
  add({
    key: 'tv_fanum_temple', name: 'Gallo-Izani concentric fanum temple', wealth: CIVIC, types: ['religious'], lot: [19.6, 21.2],
    bodies: [{
      id: 'cella', poly: rect(9.6, 9.6, 0, -0.65), y: 0.88, levels: [{ h: 6.10 }], wall: 0.54, roof: 'hip',
      doors: [rDoor(9.6, 9.6, 0, -0.65, 0, 2.28)], program: ['tv_fanum']
    }],
    note: 'the tall sandstone cella tower holding the Gallo-Izani spiral altar inside its open four-sided pantile ambulatory'
  });
  add({
    key: 'tv_nemeton_grove', name: 'Sacred nemeton oak-ring sanctuary', wealth: CIVIC, types: ['religious'], lot: [18.6, 19.4],
    bodies: [{
      id: 'sanctuary', poly: circle(5.45, 12, 0, -0.4), y: 0.48, levels: [{ h: 4.20 }], wall: 0.50, roof: 'hip',
      doors: [cDoor(5.45, 0, -0.4, 2.15)], program: ['tv_fanum']
    }],
    note: 'circular murus-and-moss-thatch nemeton ringed by eight freestanding Ogham orthostats'
  });
  skip('tv_mirror_omen_shrine', 'Levtonemetos mirror-spiral omen marker', 'freestanding basalt trilithon omen marker (sole mirror -1 spiral)', ['religious']);
  skip('tv_ogham_menhir', 'Ogham stave clan-charter menhir', 'freestanding carved granite Ogham standing stone', ['religious', 'civic']);
  add({
    key: 'tv_barrow_tholos', name: 'Turf-capped chieftain barrow tholos', wealth: CIVIC, types: ['funerary', 'religious'], lot: [16.4, 17.8],
    bodies: [{
      id: 'chamber', poly: circle(5.85, 12, 0, -0.55), y: 0.42, levels: [{ h: 3.95 }], wall: 0.68, roof: 'hip',
      doors: [cDoor(5.85, 0, -0.55, 1.95)], program: ['shrine']
    }],
    note: 'megalithic murus burial chamber under a stepped green highland turf tumulus'
  });

  /* ---------------- CIVIC & GALLO-IZANI URBAN ARCHITECTURE (src/61-tv-civic.js) */
  add({
    key: 'tv_moot_basilica', name: 'Gallo-Izani clan moot basilica', wealth: RICH, types: ['civic'], lot: [24.4, 18.6],
    bodies: [{
      id: 'nave', poly: rect(21.4, 13.2, 0, -0.8), y: 0.74, levels: [{ h: 5.45 }], wall: 0.54, roof: 'gable',
      doors: [rDoor(21.4, 13.2, 0, -0.8, 0, 2.45)], program: ['hall', 'study']
    }],
    note: 'clerestory Gallo-Izani forum basilica and clan-law hall behind its five-bay arched colonnade'
  });
  add({
    key: 'tv_thermae_bath', name: 'Gallo-Izani hypocaust thermae bathhouse', wealth: CIVIC, types: ['civic', 'infrastructure'], lot: [19.6, 18.4],
    bodies: [{
      id: 'caldarium', poly: rect(13.2, 13.8, -2.2, -0.5), y: 0.62, levels: [{ h: 4.65 }], wall: 0.52, roof: 'gable',
      doors: [rDoor(13.2, 13.8, -2.2, -0.5, 0, 2.15)], program: ['tv_thermae']
    }],
    note: 'vaulted hypocaust caldarium with bespoke bronze brazier; the colonnaded natatio plunge pool on +x is open'
  });
  add({
    key: 'tv_bardic_college', name: 'Bardic and Ogham lore hall', wealth: RICH, types: ['civic'], lot: [17.2, 16.4],
    bodies: [{
      id: 'college', poly: circle(6.25, 12, 0, -0.5), y: 0.56, levels: [{ h: 4.30 }], wall: 0.50, roof: 'hip',
      doors: [cDoor(6.25, 0, -0.5, 2.10)], program: ['study']
    }],
    note: 'Scola Vateoi circular Gallo-Izani slate-coned lore hall'
  });
  add({
    key: 'tv_hospitium_inn', name: 'Highland pass hospitium inn and tavern', wealth: MID, types: ['inn', 'tavern'], lot: [19.2, 17.2],
    bodies: [{
      id: 'inn', poly: rect(16.4, 13.0, 0, -0.55), y: 0.50, levels: [{ h: 4.10 }, { h: 3.50 }], wall: 0.48, roof: 'gable',
      doors: [rDoor(16.4, 13.0, 0, -0.55, 0, 2.10)], program: [['tavern', 'kitchen'], ['dormitory', 'bedroom']]
    }],
    note: 'two-storey highland coaching inn with ground taproom and upper traveller dormitories'
  });
  add({
    key: 'tv_healer_apotheca', name: 'Cloud-herb healer apotheca', wealth: MID, types: ['civic'], lot: [14.6, 14.2],
    bodies: [{
      id: 'ward', poly: rect(12.0, 11.0, 0, -0.45), y: 0.48, levels: [{ h: 4.00 }], wall: 0.46, roof: 'gable',
      doors: [rDoor(12.0, 11.0, 0, -0.45, 0, 1.92)], program: ['workshop', 'dormitory']
    }],
    note: 'Gallo-Izani cloud-herb dispensary and surgery ward'
  });
  add({
    key: 'tv_envoy_mansio', name: 'Treaty envoy Gallo-Izani mansio', wealth: RICH, types: ['civic'].concat(SF), lot: [17.8, 16.6],
    bodies: [{
      id: 'mansio', poly: rect(15.0, 12.2, 0, -0.55), y: 0.58, levels: [{ h: 4.30 }], wall: 0.50, roof: 'gable',
      doors: [rDoor(15.0, 12.2, 0, -0.55, 0, 2.10)], program: ['tv_veteran_hall', 'kitchen', 'bedroom']
    }],
    note: 'treaty envoy residence behind its three-bay Gallo-Izani mosaic arcade'
  });
  skip('tv_aqueduct_fountain', 'Gallo-Izani aqueduct spring nymphaeum', 'open three-arch sandstone fountain plaza', ['infrastructure', 'civic']);

  /* ---------------- MURUS GALLICUS DEFENCE & GARRISONS (src/62-tv-defence.js) */
  add({
    key: 'tv_murus_gate', name: 'Dunon murus gallicus twin-bastion gatehouse', wealth: CIVIC, types: ['infrastructure', 'civic'], lot: [21.6, 14.2],
    bodies: [{
      id: 'west_bastion', poly: rect(6.4, 9.4, -6.4, -0.3), y: 0.46, levels: [{ h: 4.25 }], wall: 0.64, roof: 'gable',
      doors: [rDoor(6.4, 9.4, -6.4, -0.3, 0, 1.82)], program: ['guard']
    }],
    note: 'the hollow west guard bastion flanking the 4.6 m Giant gate road; the east counterweight tower is sealed'
  });
  skip('tv_murus_wall', 'Murus gallicus timber-laced rampart wall', 'solid timber-laced stone curtain rampart', ['infrastructure']);
  add({
    key: 'tv_dunon_watchtower', name: 'Highland murus beacon watchtower', wealth: CIVIC, types: ['infrastructure', 'civic'], lot: [11.8, 12.8],
    bodies: [{
      id: 'watch_room', poly: rect(8.4, 8.4, 0, -0.45), y: 0.56, levels: [{ h: 4.15 }], wall: 0.62, roof: 'hip',
      doors: [rDoor(8.4, 8.4, 0, -0.45, 0, 1.82)], program: ['guard']
    }],
    note: 'the murus-gallicus ground watch-chamber beneath the timber beacon lantern'
  });
  add({
    key: 'tv_legion_muster_hall', name: 'Auxiliary comandaros muster barracks', wealth: CIVIC, types: ['civic', 'infrastructure'], lot: [20.6, 15.8],
    bodies: [{
      id: 'barracks', poly: rect(18.0, 11.8, 0, -0.55), y: 0.56, levels: [{ h: 4.30 }], wall: 0.50, roof: 'gable',
      doors: [rDoor(18.0, 11.8, 0, -0.55, 0, 2.15)], program: ['barracks', 'armoury']
    }],
    note: 'Gallo-Izani auxiliary cohort barracks and shield armoury'
  });
  add({
    key: 'tv_lung_stair_guardhouse', name: 'Cliff-lung stair capstan toll-house', wealth: MID, types: ['infrastructure', 'civic'], lot: [16.2, 14.6],
    bodies: [{
      id: 'customs', poly: rect(10.2, 10.4, -2.0, -0.45), y: 0.48, levels: [{ h: 4.00 }], wall: 0.56, roof: 'gable',
      doors: [rDoor(10.2, 10.4, -2.0, -0.45, 0, 1.88)], program: ['mn_weigh_house']
    }],
    note: 'the customs weigh-house beside the open lung-skin rope windlass rig on +x'
  });

  /* ---------------- HIGHLAND EXTRACTIVE & CRAFT WORKS (src/64-tv-works.js) */
  add({
    key: 'tv_bloomery_smithy', name: 'Highland iron bloomery and bronze smithy', wealth: MID, types: ['industry', 'shop'], lot: [16.8, 15.4],
    bodies: [{
      id: 'smithy', poly: rect(11.2, 11.2, -1.8, -0.45), y: 0.46, levels: [{ h: 4.10 }], wall: 0.50, roof: 'gable',
      doors: [rDoor(11.2, 11.2, -1.8, -0.45, 0, 2.00)], program: ['smithy']
    }],
    note: 'the forge and bronze-casting hall; the outdoor conical clay bloomery furnace stands on +x'
  });
  add({
    key: 'tv_ship_timber_mill', name: 'Cloud-oak ship-timber water sawmill', wealth: MID, types: ['industry'], lot: [19.6, 15.8],
    bodies: [{
      id: 'sawmill', poly: rect(13.4, 11.2, -1.8, -0.45), y: 0.52, levels: [{ h: 4.20 }], wall: 0.44, roof: 'gable',
      doors: [rDoor(13.4, 11.2, -1.8, -0.45, 0, 2.10)], program: ['workshop', 'store']
    }],
    note: 'Spirladunon cloud-oak ship-timber hall; the overshot wheel and keel-log yard stand on +x'
  });
  add({
    key: 'tv_lung_ropewalk', name: 'Cliff-lung skin ropewalk hall', wealth: MID, types: ['industry'], lot: [22.4, 11.6],
    bodies: [{
      id: 'ropewalk', poly: rect(19.8, 8.0, 0, -0.35), y: 0.44, levels: [{ h: 3.90 }], wall: 0.44, roof: 'gable',
      doors: [rDoor(19.8, 8.0, 0, -0.35, 0, 1.90)], program: ['workshop', 'store']
    }],
    note: 'long timbered cliff-lung cable twisting hall'
  });
  add({
    key: 'tv_placer_tin_sluice', name: 'Daridel placer-tin sluice and assay house', wealth: POOR, types: ['industry'], lot: [16.4, 13.8],
    bodies: [{
      id: 'assay', poly: rect(9.8, 9.8, -2.2, -0.35), y: 0.42, levels: [{ h: 3.80 }], wall: 0.46, roof: 'gable',
      doors: [rDoor(9.8, 9.8, -2.2, -0.35, 0, 1.85)], program: ['smithy']
    }],
    note: 'the basalt tin-smelting and assay lodge beside the outdoor riffle sluice trough on +x'
  });
  add({
    key: 'tv_godstep_salt_pans', name: 'Godstep brine-pan salt works', wealth: MID, types: ['industry'], lot: [17.8, 14.6],
    bodies: [{
      id: 'boiling', poly: rect(10.0, 10.2, -3.0, -0.4), y: 0.42, levels: [{ h: 3.80 }], wall: 0.48, roof: 'gable',
      doors: [rDoor(10.0, 10.2, -3.0, -0.4, 0, 1.86)], program: ['ds_salt_works']
    }],
    note: 'the brine-boiling house; the two basalt solar evaporation pans on +x are open'
  });
  add({
    key: 'tv_quarry_yard', name: 'Highland stonecutters and Ogham-mason yard', wealth: MID, types: ['industry'], lot: [16.8, 14.2],
    bodies: [{
      id: 'mason_lodge', poly: rect(10.0, 9.8, -2.4, -0.35), y: 0.44, levels: [{ h: 3.80 }], wall: 0.48, roof: 'gable',
      doors: [rDoor(10.0, 9.8, -2.4, -0.35, 0, 1.88)], program: ['workshop']
    }],
    note: 'the Gallo-Izani and Ogham-stele masons lodge beside the outdoor shear-legs crane yard'
  });
  add({
    key: 'tv_mine_adit', name: 'Timbered highland copper and silver minehead', wealth: POOR, types: ['industry'], lot: [15.8, 14.8],
    bodies: [{
      id: 'adit_hall', poly: rect(12.4, 10.6, 0, -0.45), y: 0.44, levels: [{ h: 3.90 }], wall: 0.56, roof: 'gable',
      doors: [rDoor(12.4, 10.6, 0, -0.45, 0, 2.05)], program: ['mn_weigh_house']
    }],
    note: 'murus-gallicus minehead ore-sorting and skip-weighing hall'
  });

  /* ---------------- TOWN TRADES & LAKE-PASS QUAY (src/65-tv-trades.js) */
  add({
    key: 'tv_forum_macellum', name: 'Gallo-Izani magos market hall', wealth: MID, types: ['market', 'shop'], lot: [21.2, 17.6],
    bodies: [{
      id: 'macellum', poly: rect(18.4, 13.2, 0, -0.6), y: 0.58, levels: [{ h: 4.50 }], wall: 0.48, roof: 'gable',
      doors: [rDoor(18.4, 13.2, 0, -0.6, 0, 2.28)], program: ['shop', 'store']
    }],
    note: 'covered Gallo-Izani market hall behind a five-bay mosaic colonnade'
  });
  add({
    key: 'tv_plaid_dyeworks', name: 'Checked plaid loom and woad-madder dyeworks', wealth: MID, types: ['industry', 'shop'], lot: [17.2, 14.8],
    bodies: [{
      id: 'loom_hall', poly: rect(11.2, 10.8, -2.2, -0.45), y: 0.46, levels: [{ h: 4.00 }], wall: 0.44, roof: 'gable',
      doors: [rDoor(11.2, 10.8, -2.2, -0.45, 0, 1.90)], program: ['gu_weaver_shop']
    }],
    note: 'the checked-tartan weaving hall; the weld, woad and madder stone dye-vats stand outdoors on +x'
  });
  add({
    key: 'tv_mead_brewhouse', name: 'Honey-mead and barley-ale brewhouse', wealth: MID, types: ['industry', 'tavern'], lot: [15.4, 16.4],
    bodies: [{
      id: 'brewhouse', poly: circle(5.65, 12, 0, -0.5), y: 0.46, levels: [{ h: 4.05 }], wall: 0.46, roof: 'hip',
      doors: [cDoor(5.65, 0, -0.5, 1.95)], program: ['workshop']
    }],
    note: 'circular thatch mead-vat and copper-still brewhouse'
  });
  add({
    key: 'tv_bakery', name: 'Highland oat-and-barley bakehouse', wealth: MID, types: ['shop', 'industry'], lot: [13.8, 14.2],
    bodies: [{
      id: 'bakehouse', poly: rect(11.0, 10.6, 0, -0.45), y: 0.44, levels: [{ h: 3.90 }], wall: 0.46, roof: 'gable',
      doors: [rDoor(11.0, 10.6, 0, -0.45, 0, 1.88)], program: ['ds_tannur', 'shop']
    }],
    note: 'domed granite-and-clay bread oven bakehouse and street counter'
  });
  add({
    key: 'tv_butcher_smokehouse', name: 'Boar butcher and peat-smoke curing hall', wealth: MID, types: ['shop', 'industry'], lot: [15.8, 13.8],
    bodies: [{
      id: 'butcher', poly: rect(10.2, 10.0, -2.0, -0.4), y: 0.44, levels: [{ h: 3.90 }], wall: 0.46, roof: 'gable',
      doors: [rDoor(10.2, 10.0, -2.0, -0.4, 0, 1.88)], program: ['workshop', 'store']
    }],
    note: 'the boar-carving hall; the conical stone peat-smokehouse stands on +x'
  });
  add({
    key: 'tv_tannery', name: 'Oak-bark hide and shield-leather tannery', wealth: POOR, types: ['industry'], lot: [16.4, 13.8],
    bodies: [{
      id: 'tannery', poly: rect(10.0, 9.8, -2.2, -0.4), y: 0.42, levels: [{ h: 3.80 }], wall: 0.44, roof: 'gable',
      doors: [rDoor(10.0, 9.8, -2.2, -0.4, 0, 1.85)], program: ['workshop']
    }],
    note: 'the currier and shield-leather shed beside the outdoor stone bark-tanning pits'
  });
  add({
    key: 'tv_lake_pass_jetty', name: 'Highland lake-pass curragh quay and fish-shed', wealth: POOR, types: ['infrastructure', 'industry'], lot: [16.8, 16.4],
    bodies: [{
      id: 'boathouse', poly: rect(11.2, 9.4, 0, 1.4), y: 0.48, levels: [{ h: 3.80 }], wall: 0.44, roof: 'gable',
      doors: [rDoor(11.2, 9.4, 0, 1.4, 0, 1.90, false), rDoor(11.2, 9.4, 0, 1.4, 0, 1.86, true)], program: ['workshop', 'store']
    }],
    note: 'curragh boat-shed and trout-curing store opening south to the road and north onto the timber pier'
  });

  /* ---------------- HIGHLAND FARMS, MILLS & HUSBANDRY (src/66-tv-farms.js) */
  add({
    key: 'tv_watermill_granary', name: 'Highland rotary watermill and clan granary', wealth: MID, types: ['industry', 'farm'], lot: [17.8, 14.8],
    bodies: [{
      id: 'mill', poly: rect(11.8, 10.6, -1.8, -0.45), y: 0.54, levels: [{ h: 4.10 }], wall: 0.52, roof: 'gable',
      doors: [rDoor(11.8, 10.6, -1.8, -0.45, 0, 1.94)], program: ['workshop', 'store']
    }],
    note: 'murus-gallicus rotary millhouse and grain store beside the overshot wheel on +x'
  });
  add({
    key: 'tv_comb_press_house', name: 'Cliff-lung combocacos and orchard press-house', wealth: MID, types: ['farm', 'industry'], lot: [15.4, 14.6],
    bodies: [{
      id: 'press_room', poly: rect(12.4, 10.8, 0, -0.45), y: 0.46, levels: [{ h: 4.00 }], wall: 0.46, roof: 'gable',
      doors: [rDoor(12.4, 10.8, 0, -0.45, 0, 1.95)], program: ['tv_comb_press']
    }],
    note: 'houses the bespoke oak screw press for cliff-lung combocacos and highland orchard must'
  });
  add({
    key: 'tv_cattle_ring_byre', name: 'Highland cattle dairy roundhouse and kraal', wealth: MID, types: ['farm'], lot: [18.2, 16.2],
    bodies: [{
      id: 'dairy', poly: circle(5.25, 12, -2.4, -0.45), y: 0.44, levels: [{ h: 3.90 }], wall: 0.48, roof: 'hip',
      doors: [cDoor(5.25, -2.4, -0.45, 1.95)], program: ['workshop', 'store']
    }],
    note: 'the circular wheel-cheese dairy and winter byre; the drystone granite cattle kraal on +x is open'
  });
  add({
    key: 'tv_swine_oak_pen', name: 'Gaulish cloud-oak pannage swineherd stead', wealth: POOR, types: ['farm'], residence: true, lot: [15.8, 13.8],
    bodies: [{
      id: 'cot', poly: circle(4.35, 12, -2.2, -0.35), y: 0.38, levels: [{ h: 3.70 }], wall: 0.44, roof: 'hip',
      doors: [cDoor(4.35, -2.2, -0.35, 1.85)], program: ['cottage']
    }],
    note: 'the swineherds roundhouse cot; the wicker cloud-oak mast pen on +x is open'
  });
  add({
    key: 'tv_fungus_lava_cellar', name: 'Godstep vesicular-basalt fungus cellar', wealth: POOR, types: ['farm'], lot: [13.4, 13.8],
    bodies: [{
      id: 'cellar', poly: rect(10.2, 10.2, 0, -0.4), y: 0.36, levels: [{ h: 3.70 }], wall: 0.58, roof: 'gable',
      doors: [rDoor(10.2, 10.2, 0, -0.4, 0, 1.84)], program: ['store', 'store']
    }],
    note: 'turf-capped vesicular-basalt mushroom and root vault'
  });

  IX.sets.add({ set: 'talovolci', title: 'The Talovolci (Highland Cloud Giants)', culture: 'talovolci', items: L });
})(KratorInteriors);
