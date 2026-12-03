/* ======================== Interior set: Voth Empire & Scrap Voth (kits/catalog + kits/sw-arcology/voth-scrap.js) ========================
   All 47 Voth building definitions across:
     - Master Voth Canton, Palace & Vassal Buildings (kits/catalog/krator-master-buildings-voth.js: 28 keys, plus townhouse & guild variants)
     - Scrap Voth / Vassal Salvage Buildings (kits/sw-arcology/voth-scrap.js: 19 keys)
   Furnished 100% from Voth Palace, Court, Common & Shim Blitrit Trade catalog pieces (0% chitin on furniture!).
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle;
  const STEEP = { w: 0.95, riser: 0.18, tread: 0.25 };

  const edge = function (P, x, z) {
    let best = null, bd = Infinity;
    for (let i = 0; i < P.length; i++) {
      const a = P[i], b = P[(i + 1) % P.length], dx = b[0] - a[0], dz = b[1] - a[1], L2 = dx * dx + dz * dz || 1;
      const t = Math.max(0, Math.min(1, ((x - a[0]) * dx + (z - a[1]) * dz) / L2)), q = [a[0] + dx * t, a[1] + dz * t];
      const d = Math.hypot(q[0] - x, q[1] - z);
      if (d < bd) { bd = d; best = q; }
    }
    return [Math.round(best[0] * 1000) / 1000, Math.round(best[1] * 1000) / 1000];
  };

  const velothiDrum0 = circle(6.2, 8, 0, 0), velothiDrum1 = circle(4.8, 8, 0, 0);
  const scrapTankHovel = circle(2.3, 12, 0, 0);
  const scrapTavernBot = circle(2.6, 12, -1.8, -0.4), scrapTavernTop = circle(2.4, 12, -1.8, -0.4);

  IX.sets.add({ set: 'voth', title: 'Voth Empire: Canton Palaces, Ash-Saint Temples, Shim Dyeworks & Scrap Voth', culture: 'voth', items: [
    /* ==================== MASTER VOTH BUILDINGS (krator-master-buildings-voth.js: 28 + variants) ==================== */
    { key: 'voth_bldg_townhouse', name: 'Townhouse (Hlaalu stepped block)', culture: 'voth', wealth: 0.62, types: ['dwelling-single', 'shop'], lot: [17.5, 14],
      bodies: [{ id: 'hlaalu', poly: rect(15.6, 11.6), y: 0.78, levels: [{ h: 3.6 }, { h: 3.3 }], wall: 0.42, roof: 'flat', stair: STEEP,
        doors: [{ at: [0, 5.8], w: 1.6 }], program: [['shop', 'voth_kitchen'], ['living', 'bedroom', 'bedroom']] }],
      note: 'Hlaalu-massing stepped stone townhouse with ground shop/kitchen and upper family chambers' },
    { key: 'voth_bldg_townhouse#1', name: 'Townhouse (variant 2: Velothi octagonal tower)', culture: 'voth', wealth: 0.72, types: ['dwelling-single'], lot: [14.5, 15],
      rooms: [
        { id: 'drum0', kind: 'living', poly: velothiDrum0, y: 1.1, h: 3.8,
          doors: [{ at: edge(velothiDrum0, 0, 6.2), w: 1.6 }] },
        { id: 'drum1', kind: 'bedroom', level: 1, poly: velothiDrum1, y: 9.2, h: 3.5,
          doors: [{ at: edge(velothiDrum1, -4.8, 0), w: 1.1 }] }],
      note: 'tapering Velothi octagonal tower-house with street portal below and exterior flank stair to upper drum' },
    { key: 'voth_bldg_townhouse#2', name: 'Townhouse (variant 3: Domed townhouse)', culture: 'voth', wealth: 0.78, types: ['dwelling-single'], lot: [17.5, 14],
      bodies: [{ id: 'domed', poly: rect(16.0, 12.0), y: 0.5, levels: [{ h: 4.1 }, { h: 3.6 }], wall: 0.44, roof: 'flat', stair: STEEP,
        doors: [{ at: [0, 6.0], w: 1.6 }], program: [['living', 'voth_kitchen'], ['bedroom', 'bedroom', 'study']] }],
      note: 'corniced patrician townhouse crowned by a ribbed bronze-finialled dome' },
    { key: 'voth_bldg_townhouse#3', name: 'Townhouse (variant 4: Patched plaster hovel)', culture: 'voth', wealth: 0.24, types: ['dwelling-single'], lot: [20, 12.5],
      bodies: [{ id: 'hovel', poly: rect(13.6, 9.6, -1.22, -0.32), y: 0.4, levels: [{ h: 3.2 }], wall: 0.36, roof: 'flat',
        doors: [{ at: [-1.22, 4.48], w: 1.3 }], program: ['cottage', 'store'] }],
      note: 'crude patched-plaster Voth commoner house on an uneven rubble plinth' },

    { key: 'voth_bldg_clan_compound', name: 'Clan Compound', culture: 'voth', wealth: 0.88, types: ['dwelling-multi'], units: 3, lot: [78, 68],
      bodies: [
        { id: 'main-keep', poly: rect(26.0, 16.0, 0, -16.0), y: 0.8, levels: [{ h: 4.2 }, { h: 3.6 }], wall: 0.5, roof: 'flat', stair: STEEP,
          doors: [{ at: [0, -8.0], w: 2.0 }], program: [['voth_throne_hall', 'voth_kitchen'], ['bedroom', 'bedroom', 'study']] },
        { id: 'west-wing', poly: rect(12.0, 24.0, -22.0, 2.0), y: 0.6, levels: [{ h: 3.6 }], wall: 0.44, roof: 'flat',
          doors: [{ at: [-16.0, 2.0], w: 1.5 }], program: ['cottage', 'voth_hammam'] },
        { id: 'east-wing', poly: rect(12.0, 24.0, 22.0, 2.0), y: 0.6, levels: [{ h: 3.6 }], wall: 0.44, roof: 'flat',
          doors: [{ at: [16.0, 2.0], w: 1.5 }], program: ['cottage', 'guard'] }],
      note: 'walled Great House clan compound with lordly audience keep, family baths and retainer wings around a paved court (units = 3)' },

    { key: 'voth_bldg_guild_hall', name: 'Guild Hall', culture: 'voth', wealth: 0.68, types: ['civic', 'industry'], residence: false, lot: [29.5, 20.5],
      bodies: [{ id: 'guild', poly: rect(22.0, 18.0, 1.45, -0.69), y: 0.55, levels: [{ h: 4.2 }, { h: 3.6 }], wall: 0.46, roof: 'flat', stair: STEEP,
        doors: [{ at: [1.45, 8.31], w: 1.8 }], program: [['smithy', 'voth_blitrit_dyeworks'], ['voth_judgment_hall', 'library']] }],
      note: 'imperial craft and trade guildhall combining ground forge/dyeworks with upstairs syndic council and charter archive' },

    { key: 'voth_bldg_palace', name: 'Palace', culture: 'voth', wealth: 0.98, types: ['civic', 'dwelling-single'], lot: [60, 62],
      bodies: [
        { id: 'throne-tier', poly: rect(42.0, 38.0, 0, -2.0), y: 1.2, levels: [{ h: 4.8 }, { h: 4.0 }], wall: 0.6, roof: 'flat', inset: true, stair: STEEP,
          doors: [{ at: [0, 17.0], w: 2.6 }, { at: [-12.0, 17.0], w: 1.8 }, { at: [12.0, 17.0], w: 1.8 }],
          program: [['voth_throne_hall', 'voth_judgment_hall', 'voth_hammam', 'voth_oubliette'], ['bedroom', 'voth_kitchen', 'library', 'armoury']] }],
      note: 'stepped pyramid-palace of Voth: Throne of the Sun, Magistrate Judgment Hall, green-tile hammam, oubliette pit and imperial baldachin state apartments' },

    { key: 'voth_bldg_temple', name: 'Temple', culture: 'voth', wealth: 0.96, types: ['religious'], residence: false, lot: [58, 60],
      bodies: [{ id: 'sanctuary', poly: rect(40.0, 38.0, 0, -1.0), y: 1.2, levels: [{ h: 5.0 }, { h: 3.8 }], wall: 0.6, roof: 'flat', inset: true, stair: STEEP,
        doors: [{ at: [0, 18.0], w: 2.6 }], program: [['voth_throne_hall', 'shrine', 'voth_crypt'], ['library', 'study']] }],
      note: 'stepped Sun-pyramid sanctuary housing the porphyry Altar of the Sun, Golden Staff reliquary and subterranean saint crypts' },

    { key: 'voth_bldg_arena', name: 'Arena', culture: 'voth', wealth: 0.8, types: ['civic'], residence: false, lot: [77, 77],
      bodies: [
        { id: 'north-imperial-box', poly: rect(18.0, 9.0, 0, -26.0), y: 0.5, levels: [{ h: 4.0 }], wall: 0.5, roof: 'flat',
          doors: [{ at: [0, -21.5], w: 2.2, swing: 'none' }], program: ['voth_throne_hall'] },
        { id: 'south-gladiator-cells', poly: rect(20.0, 9.0, 0, 26.0), y: 0.3, levels: [{ h: 3.6 }], wall: 0.5, roof: 'flat',
          doors: [{ at: [0, 30.5], w: 2.2 }], program: ['armoury', 'voth_oubliette'] }],
      note: 'amphitheatre podium vaults beneath the raked stone stands: imperial box on the north axis and gladiator armoury/holding cells at the south gate' },

    { key: 'voth_bldg_warehouse', name: 'Warehouse', culture: 'voth', wealth: 0.45, types: ['industry', 'market'], residence: false, lot: [16, 13.5],
      bodies: [{ id: 'store', poly: rect(14.0, 10.0), y: 0.6, levels: [{ h: 3.1 }, { h: 2.8 }], wall: 0.42, roof: 'flat', stair: STEEP,
        doors: [{ at: [0, 5.0], w: 2.0 }], program: [['magazine', 'store'], ['store', 'study']] }],
      note: 'two-storey ashlar canal and canton bonded warehouse' },

    { key: 'voth_bldg_customs_house', name: 'Customs House', culture: 'voth', wealth: 0.78, types: ['civic', 'market', 'infrastructure'], residence: false, lot: [21.5, 20],
      bodies: [{ id: 'customs', poly: rect(20.0, 16.0, 0, -1.37), y: 0.6, levels: [{ h: 3.6 }, { h: 3.6 }], wall: 0.46, roof: 'flat', stair: STEEP,
        doors: [{ at: [0, 6.63], w: 1.8 }], program: [['voth_judgment_hall', 'shop'], ['study', 'magazine']] }],
      note: 'harbour and canton customs court with magistrate assessment dais, three-lock treasury strongboxes and Ring-Sea tariff map table' },

    { key: 'voth_bldg_house_of_healing', name: 'House of Healing', culture: 'voth', wealth: 0.78, types: ['civic'], residence: false, lot: [57, 61],
      bodies: [
        { id: 'infirmary', poly: rect(34.0, 16.0, 0, -14.0), y: 0.6, levels: [{ h: 4.0 }, { h: 3.5 }], wall: 0.48, roof: 'flat', stair: STEEP,
          doors: [{ at: [0, -6.0], w: 2.0 }], program: [['qb_hospital', 'voth_hammam'], ['qb_hospital', 'study']] },
        { id: 'apothecary-wing', poly: rect(12.0, 22.0, -18.0, 4.0), y: 0.5, levels: [{ h: 3.6 }], wall: 0.44, roof: 'flat',
          doors: [{ at: [-12.0, 4.0], w: 1.5 }], program: ['workshop', 'shrine'] }],
      note: 'walled medical sanctuary with cleansing hammam baths, herbal wards and Ash-Saint healing chapel' },

    { key: 'voth_bldg_tavern', name: 'Tavern', culture: 'voth', wealth: 0.52, types: ['tavern', 'inn'], residence: false, lot: [22, 33],
      bodies: [{ id: 'inn', poly: rect(20.0, 30.0), y: 0.55, levels: [{ h: 3.8 }, { h: 3.3 }], wall: 0.46, roof: 'flat', inset: true, stair: STEEP,
        doors: [{ at: [0, 15.0], w: 1.8 }], program: [['tavern', 'voth_kitchen', 'store'], ['dormitory', 'bedroom', 'bedroom']] }],
      note: 'canton cornerclub and travellers\' inn with turnspit hearth, musicians\' drum stand, ice chest and upper guest chambers' },

    { key: 'voth_bldg_monastery_chapel', name: 'Monastery Chapel', culture: 'voth', wealth: 0.72, types: ['religious'], residence: false, lot: [37.5, 28.5],
      bodies: [{ id: 'chapel', poly: rect(34.0, 25.0), y: 0.6, levels: [{ h: 4.6 }, { h: 3.6 }], wall: 0.52, roof: 'gable', pitch: 0.45, stair: STEEP,
        doors: [{ at: [0, 12.5], w: 2.2 }], program: [['shrine', 'voth_crypt'], ['library', 'study']] }],
      note: 'buttressed monastery chapel and funerary ossuary housing carved sarcophagi, ash-urn niches and gilt lecterns' },

    { key: 'voth_bldg_monastery_dorm', name: 'Monastery Dormitory', culture: 'voth', wealth: 0.52, types: ['religious', 'dwelling-multi'], units: 4, lot: [27.5, 27.5],
      bodies: [{ id: 'dorm', poly: rect(26.0, 25.0), y: 0.55, levels: [{ h: 3.8 }, { h: 3.4 }], wall: 0.48, roof: 'gable', pitch: 0.4, stair: STEEP,
        doors: [{ at: [-3.2, 12.5], w: 1.6 }, { at: [3.2, 12.5], w: 1.6 }],
        program: [['voth_kitchen', 'hall', 'cottage'], ['dormitory', 'cottage', 'cottage']] }],
      note: 'cenobitic monastery dormitory and refectory block with shared cauldron kitchen and cells (units = 4)' },

    { key: 'voth_bldg_monastery_hall', name: 'Monastery Assembly Hall', culture: 'voth', wealth: 0.74, types: ['religious', 'civic'], residence: false, lot: [33.5, 46.5],
      bodies: [{ id: 'assembly', poly: rect(30.0, 25.0, 0, 8.2), y: 0.55, levels: [{ h: 4.5 }, { h: 3.6 }], wall: 0.5, roof: 'gable', pitch: 0.45, stair: STEEP,
        doors: [{ at: [0, 20.7], w: 2.2 }], program: [['voth_judgment_hall', 'shrine'], ['library', 'committee']] }],
      note: 'great monastic synod hall with illuminated codex lecterns, Ring-Sea armillary sphere and chapter library' },

    { key: 'voth_bldg_watchhouse', name: 'Watchhouse', culture: 'voth', wealth: 0.52, types: ['civic', 'infrastructure'], residence: false, lot: [15.6, 13.6],
      bodies: [{ id: 'watch', poly: rect(12.0, 10.0), y: 0.6, levels: [{ h: 3.6 }, { h: 3.3 }], wall: 0.44, roof: 'flat', stair: STEEP,
        doors: [{ at: [0, 5.0], w: 1.5 }], program: [['guard', 'voth_oubliette'], ['barracks', 'armoury']] }],
      note: 'Ordinator canton watchhouse with ground guardroom, barred oubliette cell and upper billet' },

    { key: 'voth_bldg_caravanserai', name: 'Caravanserai', culture: 'voth', wealth: 0.54, types: ['inn', 'market', 'infrastructure'], residence: false, lot: [42, 42],
      bodies: [
        { id: 'lodging-north', poly: rect(38.0, 10.0, 0, -14.5), y: 0.5, levels: [{ h: 3.5 }, { h: 3.4 }], wall: 0.44, roof: 'flat', stair: STEEP,
          doors: [{ at: [-6.0, -9.5], w: 1.6 }, { at: [6.0, -9.5], w: 1.6 }],
          program: [['tavern', 'voth_kitchen', 'shop'], ['dormitory', 'dormitory', 'bedroom']] },
        { id: 'stable-west', poly: rect(9.0, 24.0, -15.5, 2.5), y: 0.5, levels: [{ h: 3.8 }], wall: 0.4, roof: 'flat',
          doors: [{ at: [-11.0, 2.5], w: 2.2, swing: 'none' }], program: ['stable', 'store'] },
        { id: 'stable-east', poly: rect(9.0, 24.0, 15.5, 2.5), y: 0.5, levels: [{ h: 3.8 }], wall: 0.4, roof: 'flat',
          doors: [{ at: [11.0, 2.5], w: 2.2, swing: 'none' }], program: ['magazine', 'store'] }],
      note: 'four-range courtyard caravanserai with two-storey north lodging gallery, pack-beetle stables and bonded stores' },

    { key: 'voth_bldg_coastguard_berth', name: 'Coast-Guard Berth', culture: 'voth', wealth: 0.62, types: ['infrastructure', 'civic'], residence: false, lot: [34, 44],
      bodies: [{ id: 'crew-house', poly: rect(11.0, 18.0, -11.0, -12.0), y: 0.6, levels: [{ h: 3.6 }, { h: 3.4 }], wall: 0.44, roof: 'flat', stair: STEEP,
        doors: [{ at: [-11.0, -3.0], w: 1.7 }], program: [['guard', 'armoury'], ['barracks', 'war_room']] }],
      note: 'Ordinator black-green-and-gold coast-guard crew house beside the quay slipway' },

    { key: 'voth_bldg_weaver', name: 'Weaver', culture: 'voth', wealth: 0.48, types: ['shop', 'industry', 'dwelling-single'], lot: [15.2, 13.4],
      bodies: [{ id: 'weaver', poly: rect(12.0, 10.0, 0, -0.5), y: 0.5, levels: [{ h: 3.6 }, { h: 3.1 }], wall: 0.4, roof: 'gable', pitch: 0.4, stair: STEEP,
        doors: [{ at: [0, 4.5], w: 1.5 }], program: [['voth_blitrit_dyeworks', 'shop'], ['living', 'bedroom']] }],
      note: 'Shim-and-Voth weaver and Blitrit purple dyeworks shophouse with family apartment upstairs' },

    { key: 'voth_bldg_tannery', name: 'Tannery', culture: 'voth', wealth: 0.34, types: ['industry'], residence: false, lot: [20, 15.4],
      bodies: [{ id: 'beam-house', poly: rect(12.0, 11.0, -3.0, -1.5), y: 0.4, levels: [{ h: 4.2 }], wall: 0.42, roof: 'gable', pitch: 0.4,
        doors: [{ at: [-3.0, 4.0], w: 2.2 }], program: ['voth_blitrit_dyeworks', 'store'] }],
      note: 'louvre-vented beam house with steeping vats, reed presses and drying racks' },

    { key: 'voth_bldg_brewery', name: 'Brewery', culture: 'voth', wealth: 0.5, types: ['industry', 'tavern'], residence: false, lot: [19.6, 15],
      bodies: [{ id: 'brewhouse', poly: rect(16.0, 12.0, 0, -1.0), y: 0.5, levels: [{ h: 4.0 }, { h: 3.3 }], wall: 0.44, roof: 'flat', stair: STEEP,
        doors: [{ at: [0, 5.0], w: 1.8 }], program: [['voth_kitchen', 'tavern'], ['store', 'study']] }],
      note: 'copper-kettle brewhouse and taproom with boiling coppers, cauldrons and straw-packed ice chests' },

    { key: 'voth_bldg_butcher', name: 'Butcher', culture: 'voth', wealth: 0.45, types: ['shop', 'dwelling-single'], lot: [12.4, 12.8],
      bodies: [{ id: 'butcher', poly: rect(10.0, 9.0, 0, -1.0), y: 0.4, levels: [{ h: 3.6 }, { h: 3.0 }], wall: 0.4, roof: 'gable', pitch: 0.4, stair: STEEP,
        doors: [{ at: [0, 3.5], w: 1.5 }], program: [['voth_kitchen', 'shop'], ['cottage']] }],
      note: 'streetfront butcher shop with geared roasting spit, cauldron and upstairs household quarters' },

    { key: 'voth_bldg_bakery', name: 'Bakery', culture: 'voth', wealth: 0.46, types: ['shop', 'dwelling-single'], lot: [15.4, 12.4],
      bodies: [{ id: 'bakery', poly: rect(11.0, 10.0, -1.5, -0.5), y: 0.4, levels: [{ h: 3.6 }, { h: 3.0 }], wall: 0.4, roof: 'gable', pitch: 0.4, stair: STEEP,
        doors: [{ at: [-1.5, 4.5], w: 1.5 }], program: [['voth_kitchen', 'shop'], ['living', 'bedroom']] }],
      note: 'canton bakehouse with ash-clay beehive bread oven, flour stores and baker\'s apartment above' },

    { key: 'voth_bldg_power_station', name: 'Power Station', culture: 'voth', wealth: 0.56, types: ['industry', 'infrastructure'], residence: false, lot: [46, 34],
      bodies: [{ id: 'turbine-hall', poly: rect(28.0, 18.0, -4.0, -2.0), y: 0.6, levels: [{ h: 4.6 }], wall: 0.5, roof: 'gable', pitch: 0.38,
        doors: [{ at: [-4.0, 7.0], w: 2.4 }], program: ['smithy', 'workshop', 'signals'] }],
      note: 'reclaimed boiler-and-dynamo power hall maintained by imperial artificers' },

    { key: 'voth_bldg_temple_ash', name: 'Temple of the Ash Saints', culture: 'voth', wealth: 0.86, types: ['religious', 'civic'], residence: false, lot: [76, 80],
      bodies: [{ id: 'ash-nave', poly: rect(44.0, 42.0, 0, -2.0), y: 1.6, levels: [{ h: 5.0 }, { h: 3.8 }], wall: 0.6, roof: 'flat', inset: true, stair: STEEP,
        doors: [{ at: [0, 19.0], w: 2.8 }], program: [['shrine', 'voth_crypt', 'voth_throne_hall'], ['library', 'study']] }],
      note: 'great tapered basilica of the Ash Saints enshrining ancestral urn niches, carved sarcophagi and ceremonial Sun altars' },

    { key: 'voth_bldg_temple_tide', name: 'Temple of the Tide Mother', culture: 'voth', wealth: 0.84, types: ['religious', 'civic'], residence: false, lot: [82, 76],
      bodies: [{ id: 'tide-nave', poly: rect(46.0, 38.0, 0, -6.0), y: 1.2, levels: [{ h: 4.8 }], wall: 0.58, roof: 'flat',
        doors: [{ at: [0, 13.0], w: 2.8 }], program: ['shrine', 'voth_hammam', 'voth_throne_hall'] }],
      note: 'aisled coastal sanctuary of the Tide Mother with lustral plunge basins, gilt wall fountains and votive altars' },

    { key: 'voth_bldg_village_chapel', name: 'Village chapel', culture: 'voth', wealth: 0.38, types: ['religious', 'dwelling-single'], lot: [14, 11],
      bodies: [{ id: 'chapel', poly: rect(11.0, 8.0, 0, -0.5), y: 0.4, levels: [{ h: 3.8 }], wall: 0.38, roof: 'flat',
        doors: [{ at: [0, 3.5], w: 1.5 }], program: ['shrine', 'cottage'] }],
      note: 'bell-coted country chapel with small sanctuary and resident priest\'s cell' },

    { key: 'voth_bldg_village_shrine', name: 'Village shrine', culture: 'voth', wealth: 0.45, types: ['religious'], residence: false, lot: [26, 22],
      bodies: [{ id: 'shrine-hall', poly: rect(22.0, 12.0, 0, -4.5), y: 0.5, levels: [{ h: 4.4 }], wall: 0.42, roof: 'flat',
        doors: [{ at: [0, 1.5], w: 2.0 }], program: ['shrine', 'hall'] }],
      note: 'lantern-cupola rural Voth shrine hall opening onto its raised forecourt' },

    { key: 'voth_bldg_shipwright', name: 'Shipwright', culture: 'voth', wealth: 0.48, types: ['industry', 'shop', 'infrastructure'], residence: false, lot: [30, 40],
      bodies: [{ id: 'loft-shed', poly: rect(12.0, 16.0, -8.5, -10.0), y: 0.5, levels: [{ h: 3.8 }], wall: 0.38, roof: 'gable', pitch: 0.4,
        doors: [{ at: [-2.5, -10.0], w: 2.0, swing: 'none' }], program: ['workshop', 'store'] }],
      note: 'shoreline shipwright mould-loft and pitch/cordage shed beside the open timber slipway' },

    { key: 'voth_bldg_citadel', name: 'Ordinators', culture: 'voth', wealth: 0.88, types: ['civic', 'infrastructure', 'military'], residence: false, lot: [51.2, 52.7],
      bodies: [{ id: 'keep', poly: rect(30.0, 26.0, 0, -2.0), y: 1.2, levels: [{ h: 4.4 }, { h: 3.8 }], wall: 0.6, roof: 'flat', inset: true, stair: STEEP,
        doors: [{ at: [0, 11.0], w: 2.4 }], program: [['voth_judgment_hall', 'voth_oubliette', 'armoury'], ['war_room', 'barracks', 'library']] }],
      note: 'Ordinator inquisitorial citadel with tribunal dais, barred oubliette pit-grate and manacle cells, armoury and Ring-Sea war room' },

    /* ==================== SCRAP VOTH / VASSAL BUILDINGS (kits/sw-arcology/voth-scrap.js: 19) ==================== */
    { key: 'voth_scrap_house_poor', name: 'Scrap Poor House', culture: 'voth', wealth: 0.22, types: ['dwelling-single'], lot: [11, 5.7],
      rooms: [{ id: 'tank-hovel', kind: 'cottage', poly: scrapTankHovel, y: 0.4, h: 3.0,
        doors: [{ at: edge(scrapTankHovel, 0, 2.3), w: 1.0 }] }],
      note: 'standing Ancient tank hovel on a basalt ring; the tiny mud lean-to beside it holds yard jars' },
    { key: 'voth_scrap_house', name: 'Scrap House', culture: 'voth', wealth: 0.48, types: ['dwelling-single'], lot: [11.6, 12.2],
      bodies: [{ id: 'tower', poly: rect(6.2, 6.2), y: 0.6, levels: [{ h: 3.4 }], wall: 0.36, roof: 'flat',
        doors: [{ at: [-0.8, 3.1], w: 1.2 }], program: ['living'] },
        { id: 'wing', poly: rect(4.6, 4.6, 4.4, 1.0), y: 0.2, levels: [{ h: 3.2 }], wall: 0.32, roof: 'flat',
          doors: [{ at: [5.0, 3.3], w: 1.1 }], program: ['bedroom'] }],
      note: 'battered Velothi tower under a ribbed Ancient tank-head dome with adjoining bedroom wing' },
    { key: 'voth_scrap_manor', name: 'Scrap Manor', culture: 'voth', wealth: 0.78, types: ['dwelling-single'], lot: [15.7, 16.4],
      bodies: [{ id: 'carapace-hall', poly: rect(10.8, 8.4), y: 0.5, levels: [{ h: 4.2 }], wall: 0.42, roof: 'flat',
        doors: [{ at: [0, 4.2], w: 1.8 }], program: ['voth_throne_hall', 'cottage'] }],
      note: 'Redoran hall roofed in four overlapping verdigris Ancient hull plates with purple hangings and gilt diamond portal' },
    { key: 'voth_scrap_shop', name: 'Scrap Shop', culture: 'voth', wealth: 0.42, types: ['shop'], residence: false, lot: [7.8, 12.1],
      bodies: [{ id: 'trader', poly: rect(6.2, 6.8, 0, -1.0), y: 0.35, levels: [{ h: 3.2 }], wall: 0.34, roof: 'flat',
        doors: [{ at: [0, 2.4], w: 1.4 }], program: ['shop'] }],
      note: 'panel-shuttered Voth trader booth under a propped Ancient hull-plate awning' },
    { key: 'voth_scrap_tavern', name: 'Scrap Cornerclub', culture: 'voth', wealth: 0.48, types: ['tavern'], residence: false, lot: [10.5, 12.3],
      rooms: [
        { id: 'lower-tank', kind: 'hall', poly: scrapTavernBot, y: 0.4, h: 3.2,
          doors: [{ at: edge(scrapTavernBot, -1.8, 2.2), w: 1.2 }] },
        { id: 'upper-tank', kind: 'dormitory', level: 1, poly: scrapTavernTop, y: 4.6, h: 2.9,
          doors: [{ at: edge(scrapTavernTop, 0.6, -0.4), w: 0.95 }] }],
      note: 'cornerclub in two stacked cylindrical tanks (5.2 m wide: planned as a drinking hall rather than a straight counter room) linked by an exterior girder-bracketed cable gallery' },
    { key: 'voth_scrap_warehouse', name: 'Scrap Canal Store', culture: 'voth', wealth: 0.46, types: ['industry'], residence: false, lot: [20.8, 10.6],
      bodies: [{ id: 'canal-store', poly: rect(15.6, 8.4, -1.2, 0), y: 0.5, levels: [{ h: 3.6 }], wall: 0.4, roof: 'flat',
        doors: [{ at: [-1.2, 4.2], w: 2.0 }], program: ['magazine', 'store'] }],
      note: 'panel-coursed canal warehouse flanked by twin salvaged cistern tanks' },
    { key: 'voth_scrap_tomb', name: 'Scrap Family Tomb', culture: 'voth', wealth: 0.62, types: ['religious'], residence: false, lot: [6.0, 9.7],
      bodies: [{ id: 'tank-crypt', poly: rect(4.8, 8.2), y: 0.35, levels: [{ h: 3.2 }], wall: 0.36, roof: 'flat', windows: false,
        doors: [{ at: [0, 4.1], w: 1.2 }], program: ['voth_crypt'] }],
      note: 'Hook tank-farm family necropolis crypt inside a buried fuel-tank segment with purple door and gold diamond' },
    { key: 'voth_scrap_shrine', name: 'Scrap Sun Shrine', culture: 'voth', wealth: 0.65, types: ['religious'], residence: false, lot: [9.2, 10.9],
      bodies: [{ id: 'sun-shrine', poly: rect(7.4, 7.8, 0, -0.8), y: 0.5, levels: [{ h: 3.6 }], wall: 0.38, roof: 'flat',
        doors: [{ at: [0, 3.1], w: 1.4 }], program: ['shrine'] }],
      note: 'stepped panel-coursed Sun shrine crowned by a gilded Ancient parabolic dish' },
    { key: 'voth_scrap_watch', name: 'Scrap Watch and Gate', culture: 'voth', wealth: 0.56, types: ['military'], residence: false, lot: [11.7, 7.0],
      bodies: [{ id: 'watch-post', poly: rect(7.6, 6.0), y: 0.5, levels: [{ h: 3.5 }], wall: 0.42, roof: 'flat',
        doors: [{ at: [0, 3.0], w: 1.3 }], program: ['guard'] }],
      note: 'Ordinator girder-buttressed watchtower base room' },
    { key: 'voth_scrap_market', name: 'Scrap Slave Market', culture: 'voth', wealth: 0.54, types: ['civic', 'market'], residence: false, lot: [27.1, 30.8],
      bodies: [
        { id: 'warden-office', poly: rect(9.6, 5.6, 0, -9.2), y: 0.3, levels: [{ h: 3.1 }], wall: 0.24, roof: 'flat',
          doors: [{ at: [0, -6.4], w: 1.4 }], program: ['voth_oubliette', 'guard'] }],
      note: 'warden registry and manacle holding pen behind the open container-ring auction compound' },
    { key: 'voth_scrap_arena', name: 'Scrap Arena', culture: 'voth', types: ['civic'], lot: [34.5, 35.2],
      skip: 'open-air sand fighting pit ringed by raked stone/container stands and shade sails: outdoor arena' },
    { key: 'voth_scrap_tenement', name: 'Scrap Courtyard Tenement', culture: 'voth', wealth: 0.42, types: ['dwelling-multi'], units: 3, lot: [18, 18],
      bodies: [{ id: 'tenement', poly: rect(15.6, 11.4, 0, -2.0), y: 0.45, levels: [{ h: 3.3 }, { h: 3.1 }], wall: 0.4, roof: 'flat', stair: STEEP,
        doors: [{ at: [-4.2, 3.7], w: 1.35 }, { at: [4.2, 3.7], w: 1.35 }],
        program: [['cottage', 'voth_kitchen'], ['cottage', 'cottage']] }],
      note: 'carapace-roofed Voth vassal courtyard tenement with cable-railed gallery (units = 3)' },
    { key: 'voth_scrap_smithy', name: 'Scrap Voth Smithy', culture: 'voth', wealth: 0.48, types: ['industry'], residence: false, lot: [14, 12],
      bodies: [{ id: 'forge-hall', poly: rect(10.8, 8.6, -1.0, -0.8), y: 0.45, levels: [{ h: 3.6 }], wall: 0.4, roof: 'flat',
        doors: [{ at: [-1.0, 3.5], w: 1.6 }], program: ['smithy', 'workshop'] }],
      note: 'tank-head domed Voth forge hall beside a battered basalt chimney stamped with the gold diamond' },
    { key: 'voth_scrap_bakery', name: 'Scrap Voth Bakery', culture: 'voth', wealth: 0.44, types: ['shop'], residence: false, lot: [14, 12],
      bodies: [{ id: 'bakehouse', poly: rect(10.6, 8.4, -0.8, -0.6), y: 0.4, levels: [{ h: 3.4 }], wall: 0.38, roof: 'flat',
        doors: [{ at: [-0.8, 3.6], w: 1.4 }], program: ['voth_kitchen', 'shop'] }],
      note: 'vassal ration bakehouse with tank-head beehive bread oven and street counter' },
    { key: 'voth_scrap_brewery', name: 'Scrap Voth Brewery & Vat-House', culture: 'voth', wealth: 0.48, types: ['industry'], residence: false, lot: [16, 12],
      bodies: [{ id: 'vat-house', poly: rect(11.4, 8.8, 0, -0.8), y: 0.45, levels: [{ h: 3.6 }], wall: 0.4, roof: 'flat',
        doors: [{ at: [0, 3.6], w: 1.6 }], program: ['voth_kitchen', 'store'] }],
      note: 'carapace-roofed vat-house flanked by twin salvaged Ancient distillation tanks' },
    { key: 'voth_scrap_workshop', name: 'Scrap Voth Craft Hall', culture: 'voth', wealth: 0.5, types: ['industry'], residence: false, lot: [14, 12],
      bodies: [{ id: 'craft-hall', poly: rect(11.2, 8.8, 0, -0.6), y: 0.45, levels: [{ h: 3.6 }], wall: 0.38, roof: 'flat',
        doors: [{ at: [0, 3.8], w: 1.6 }], program: ['voth_blitrit_dyeworks', 'workshop'] }],
      note: 'skylit I-beam and Ancient-panel artisan hall with Blitrit dye vats and reed presses' },
    { key: 'voth_scrap_bathhouse', name: 'Scrap Voth Steam Bathhouse', culture: 'voth', wealth: 0.66, types: ['civic'], residence: false, lot: [20, 18],
      bodies: [{ id: 'bathhouse', poly: rect(14.6, 13.6, -1.4, -0.4), y: 0.55, levels: [{ h: 4.4 }], wall: 0.44, roof: 'flat',
        doors: [{ at: [-2.8, 6.4], w: 1.65 }], program: ['voth_hammam', 'antechamber'] }],
      note: 'twin tank-head domed caldarium and tepidarium fed by an exterior salvaged steel steam boiler' },
    { key: 'voth_scrap_granary', name: 'Scrap Voth Tribute Granary', culture: 'voth', wealth: 0.64, types: ['industry'], residence: false, lot: [22, 18],
      bodies: [{ id: 'granary', poly: rect(18.6, 11.8, 0, -1.4), y: 1.75, levels: [{ h: 4.2 }], wall: 0.46, roof: 'flat', windows: false,
        doors: [{ at: [0, 4.5], w: 1.8 }], program: ['magazine', 'store', 'voth_judgment_hall'] }],
      note: 'girder-buttressed imperial tribute granary under three tank-head domes with Ordinator assessment porch' },
    { key: 'voth_scrap_barracks', name: 'Scrap Voth Garrison Barracks', culture: 'voth', wealth: 0.62, types: ['military'], residence: false, lot: [24, 18],
      bodies: [{ id: 'barracks', poly: rect(21.4, 11.4, 0, -1.6), y: 0.55, levels: [{ h: 3.6 }, { h: 3.4 }], wall: 0.46, roof: 'flat', stair: STEEP,
        doors: [{ at: [-4.8, 4.1], w: 1.45 }, { at: [4.8, 4.1], w: 1.45 }],
        program: [['guard', 'armoury', 'voth_oubliette'], ['barracks', 'barracks']] }],
      note: 'two-storey Chichani and vassal levy billet block with corner Velothi pylons and central watch dome' }
  ] });
})(KratorInteriors);
