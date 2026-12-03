/* ======================== Interior set: Hayrant (kits/hayrant) ========================
   All 47 building definitions in kits/hayrant/src/{50-hy-dwell,54-hy-state,54b-hy-cybertotem,
   58-hy-faith-def,62-hy-works,66-hy-trades-land,70-hy-street}.js:
     - Loess yaodongs, fur-larch chise huts, basalt nuraghe-chise compounds, and Utari
       clan-lord seats.
     - Pepar-Hom Prefectural Seat, Sutar-Tawar Clock Observatory, Circuit E6 Assay Registry,
       Bilingual Logograph & ~utari Sound-Mark School, Sutar-Pira Cyber-Totem Court, and
       Siru-Hom Withdrawn Sanctuary.
     - Mirabilis saltpeter & HV porcelain insulator works, nephrite wire-saw lapidary,
       Sheritu ship-larch flume yard, buckwheat brewery, Pu rat-baffle chandlery, and
       cruck-rib irori hearth tavern.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle, hex = (R, cx, cz) => circle(R, 6, cx, cz);
  const POOR = 0.25, MID = 0.52, RICH = 0.82, CIVIC = 0.68, AP = Math.cos(Math.PI / 6);
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];
  if (!IX.CULTURE_FAMILY.hayrant) IX.CULTURE_FAMILY.hayrant = ['eternian', 'rustic', 'generic'];

  const L = [];
  const add = function (it) { it.culture = it.culture || 'hayrant'; L.push(it); return it; };
  const skip = (key, name, why, types) => add({ key: key, name: name, types: types || ['civic'], skip: why });

  const hyBody = (id, w, d, n, program, o) => {
    o = o || {};
    const cx = o.cx || 0, cz = o.cz || 0, sh = o.sh || 3.2;
    return {
      id: id, poly: rect(w, d, cx, cz), y: o.G == null ? 0.35 : o.G,
      levels: Array.from({ length: n }, () => ({ h: sh })), wall: o.wall || 0.32, roof: o.roof || 'gable',
      doors: [{ at: [cx + (o.doorX || 0), cz + d / 2], w: o.doorW || 1.1 }], program: program
    };
  };
  const hyTholos = (id, R, n, program, o) => {
    o = o || {};
    const cx = o.cx || 0, cz = o.cz || 0, sh = o.sh || 3.3, poly = circle(R, 10, cx, cz);
    let best = poly[0], bd = Infinity;
    for (let i = 0; i < poly.length; i++) {
      const a = poly[i], b = poly[(i + 1) % poly.length], mx = (a[0] + b[0]) / 2, mz = (a[1] + b[1]) / 2;
      const d2 = (mx - cx) * (mx - cx) + (mz - (cz + R)) * (mz - (cz + R));
      if (d2 < bd) { bd = d2; best = [+(mx).toFixed(3), +(mz).toFixed(3)]; }
    }
    return {
      id: id, poly: poly, y: o.G == null ? 0.4 : o.G,
      levels: Array.from({ length: n }, () => ({ h: sh })), wall: 0.38, roof: 'flat',
      doors: [{ at: best, w: 1.05 }], program: program
    };
  };

  /* ---------------- DWELLINGS (50-hy-dwell.js: 10) */
  add({ key: 'hy_loess_yaodong', name: 'Loess-Bank Yaodong Vault', wealth: POOR, types: SF, lot: [11.2, 10.6],
    bodies: [hyBody('vault', 8.4, 7.6, 1, ['hy_yaodong_home'], { G: 0.25, sh: 3.1, wall: 0.45, roof: 'flat' })],
    note: 'earth-sheltered loess vault heated by a brick kang sleeping platform and basalt irori hearth' });
  add({ key: 'hy_larch_chise_poor', name: 'Fur-Larch Cruck-Rib Chise Hut', wealth: POOR, types: SF, lot: [11.4, 11.6],
    bodies: [hyBody('chise', 8.6, 8.4, 1, ['hy_yaodong_home'], { G: 0.25, sh: 3.2, roof: 'hip' })],
    note: 'steamed fur-larch cruck-rib highland chise round a central sunken irori hearth' });
  add({ key: 'hy_scarp_cellar_poor', name: 'Basalt Scarp Winter Cellar', wealth: POOR, types: SF, lot: [11.2, 10.4],
    bodies: [hyBody('cellar', 8.2, 7.4, 1, ['hy_yaodong_home'], { G: 0.2, sh: 2.9, wall: 0.42, roof: 'pent' })] });
  add({ key: 'hy_terrace_row_poor', name: 'Loess and Block Vassal Terrace Row', wealth: POOR, types: MF, units: 3, lot: [16.6, 10.8],
    bodies: [-4.8, 0, 4.8].map((x, i) => hyBody('unit' + i, 4.6, 7.8, 1, ['hy_yaodong_home'], { cx: x, G: 0.3, sh: 3.0, roof: 'flat' })),
    note: 'three contiguous loess-and-basalt vassal terrace homes' });
  add({ key: 'hy_bench_house_mid', name: 'Hybrid Basalt and Lime Bench House', wealth: MID, types: SF, lot: [12.2, 12.4],
    bodies: [hyBody('house', 9.6, 9.2, 2, [['living', 'kitchen'], ['bedroom', 'bedroom']], { G: 0.4, sh: 3.2, roof: 'gable' })] });
  add({ key: 'hy_nuraghe_chise_mid', name: 'Nuraghe Keep and Chise Hearth Compound', wealth: MID, types: SF, lot: [16.2, 13.4],
    bodies: [
      hyBody('chise_hall', 8.4, 8.8, 1, ['living', 'kitchen'], { cx: 3.0, G: 0.35, sh: 3.4, roof: 'hip' }),
      hyBody('nuraghe', 6.4, 6.8, 2, [['store'], ['bedroom']], { cx: -4.4, cz: -0.6, G: 0.45, sh: 3.1, wall: 0.38, roof: 'flat' })
    ],
    note: 'fur-larch chise hearth hall paired with a two-storey battered basalt nuraghe keep' });
  add({ key: 'hy_courtyard_loess_mid', name: 'Walled Forecourt and Loess Vault House', wealth: MID, types: SF, lot: [15.6, 14.6],
    bodies: [
      hyBody('vault', 12.4, 6.4, 1, ['hy_yaodong_home', 'bedroom'], { cz: -2.8, G: 0.35, sh: 3.3, roof: 'flat' }),
      hyBody('west_shed', 3.8, 5.4, 1, ['store'], { cx: -4.6, cz: 3.0, G: 0.3, sh: 2.8, roof: 'pent' })
    ] });
  add({ key: 'hy_corner_turret_mid', name: 'Corner Nuraghe Turret Shop and Flat', wealth: MID, types: MF.concat(['market/shop']), units: 2, lot: [15.2, 13.6],
    bodies: [hyBody('block', 11.4, 9.8, 3, [['shop', 'store'], ['living', 'kitchen', 'bedroom'], ['living', 'kitchen', 'bedroom']], { G: 0.4, sh: 3.2, roof: 'flat' })] });
  add({ key: 'hy_clan_lord_compound', name: 'Utari Clan-Lord Walled Compound', wealth: RICH, types: SF, lot: [25.6, 22.0],
    bodies: [
      hyBody('great_hall', 14.8, 8.2, 2, [['hy_clan_hall', 'kitchen'], ['bedroom', 'bedroom']], { cz: -4.4, G: 0.55, sh: 3.8, roof: 'hip' }),
      hyBody('retainers', 5.4, 8.0, 1, ['dormitory'], { cx: -8.2, cz: 3.2, G: 0.35, sh: 3.1, roof: 'pent' }),
      hyBody('registry', 5.4, 8.0, 1, ['study', 'store'], { cx: 8.2, cz: 3.2, G: 0.35, sh: 3.1, roof: 'pent' })
    ] });
  add({ key: 'hy_merchant_tower_rich', name: 'Mirabilis Organ-Pipe Merchant Tower', wealth: RICH, types: MF, units: 3, lot: [14.2, 13.4],
    bodies: [hyBody('tower', 10.6, 9.8, 4, [['shop', 'store'], ['living', 'kitchen', 'bedroom'], ['living', 'kitchen', 'bedroom'], ['living', 'kitchen', 'bedroom']], { G: 0.5, sh: 3.4, roof: 'flat' })] });

  /* ---------------- STATE, TOTEMS & DEFENCE (54-hy-state.js, 54b, 58-hy-faith-def.js) */
  add({ key: 'hy_prefect_seat', name: 'Pepar-Hom Prefectural Seat', wealth: RICH, types: ['civic'], residence: false, lot: [52.0, 42.0],
    bodies: [
      hyBody('audience', 22.0, 12.0, 2, [['hy_clan_hall', 'study'], ['study', 'shrine']], { cz: -6.0, G: 0.9, sh: 4.6, roof: 'hip' }),
      hyBody('chancery_w', 8.0, 14.0, 1, ['study', 'library'], { cx: -14.0, cz: 4.0, G: 0.6, sh: 3.6 }),
      hyBody('chancery_e', 8.0, 14.0, 1, ['guard', 'store'], { cx: 14.0, cz: 4.0, G: 0.6, sh: 3.6 })
    ] });
  add({ key: 'hy_clock_observatory', name: 'Sutar-Tawar Clock Observatory', wealth: RICH, types: ['civic', 'infrastructure'], residence: false, lot: [18.8, 18.4],
    bodies: [hyBody('observatory', 14.0, 13.2, 2, [['hy_clan_hall', 'study'], ['study']], { G: 0.6, sh: 4.0, roof: 'flat' })] });
  add({ key: 'hy_assay_registry', name: 'Circuit E6 Ore and Saltpeter Assay Registry', wealth: CIVIC, types: ['civic'], residence: false, lot: [17.8, 15.0],
    bodies: [hyBody('assay', 13.6, 10.6, 2, [['workshop', 'study'], ['library', 'store']], { G: 0.45, sh: 3.5 })] });
  add({ key: 'hy_examination_school', name: 'Bilingual Logograph and Sound-Mark School', wealth: CIVIC, types: ['civic'], residence: false, lot: [18.6, 15.4],
    bodies: [hyBody('school', 14.4, 10.8, 2, [['school', 'study'], ['library', 'study']], { G: 0.4, sh: 3.5 })] });
  add({ key: 'hy_tube_relay', name: 'Pneumatic Tube and Porcelain-Insulator Relay', wealth: CIVIC, types: ['infrastructure'], residence: false, lot: [15.4, 13.8],
    bodies: [hyBody('relay', 10.8, 9.4, 2, [['workshop', 'study'], ['store']], { G: 0.45, sh: 3.4 })] });
  skip('hy_talking_head', 'Ancient Talking-Head Stele Pavilion', 'open stele baldachin on stepped basalt podium');
  add({ key: 'hy_kuran_legation', name: 'Hueru-Kuran Sister-Clan Legation', wealth: RICH, types: ['civic'], residence: false, lot: [23.2, 19.8],
    bodies: [hyBody('legation', 16.4, 12.2, 2, [['hy_clan_hall', 'study'], ['dormitory', 'store']], { G: 0.5, sh: 3.8, roof: 'hip' })] });
  add({ key: 'hy_censorate_warden', name: 'Wartan-Hom Censorate Watch and Seal-House', wealth: RICH, types: ['civic', 'military'], residence: false, lot: [16.0, 14.0],
    bodies: [hyBody('warden', 12.0, 9.8, 2, [['study', 'guard'], ['library', 'shrine']], { G: 0.5, sh: 3.6 })] });
  skip('hy_grand_cyber_totem', 'Grand Central-Square Cyber-Totem Plaza', 'open civic plaza monument');
  skip('hy_cyber_totem_obelisk', 'Market-Square Talking-Head Cyber-Totem Monument', 'open market obelisk');
  skip('hy_spring_stepwell', 'Santa Cristina Spring and Seismic Chime Step-Well', 'open sunken basalt spring stepwell', ['religious']);
  add({ key: 'hy_withdrawn_sanctuary', name: 'Siru-Hom Withdrawn True-Heir Sanctuary', wealth: RICH, types: ['religious'], residence: false, lot: [22.6, 19.0],
    bodies: [hyBody('sanctuary', 15.2, 11.4, 1, ['et_withdrawn_cell', 'shrine'], { G: 0.65, sh: 4.6, roof: 'hip' })] });
  add({ key: 'hy_ancestor_barrow', name: 'Tomba dei Giganti Ancestor Exedra Barrow', wealth: MID, types: ['funerary', 'religious'], residence: false, lot: [18.6, 17.4],
    bodies: [hyBody('chamber', 8.8, 10.6, 1, ['shrine'], { cz: -2.0, G: 0.3, sh: 3.2, wall: 0.5, roof: 'flat' })] });
  add({ key: 'hy_head_totem_court', name: 'Sutar-Pira Cyber-Totem Court and Rigging Workshop', wealth: RICH, types: ['religious', 'civic'], residence: false, lot: [18.0, 16.0],
    bodies: [hyBody('rigging_hall', 13.4, 9.6, 1, ['shrine', 'workshop'], { cz: -1.8, G: 0.45, sh: 4.0 })] });
  add({ key: 'hy_nuraghe_fort', name: 'Trilobate Nuraghe Frontier Garrison Fort', wealth: MID, types: ['military', 'civic'], residence: false, lot: [24.2, 21.0],
    bodies: [hyBody('keep', 15.4, 12.6, 2, [['barracks', 'armoury'], ['guard', 'store']], { G: 0.6, sh: 3.6, wall: 0.48, roof: 'flat' })] });
  add({ key: 'hy_pass_gate', name: 'Avalanche-Wedge Pass Gatehouse', wealth: MID, types: ['military', 'infrastructure'], residence: false, lot: [19.0, 14.8],
    bodies: [hyBody('guardhouse', 7.4, 9.2, 1, ['guard', 'study'], { cx: -5.2, G: 0.4, sh: 3.4, roof: 'flat' })] });
  add({ key: 'hy_wall_segment', name: 'Megabreccia Curtain Wall and Guard Casemate', wealth: MID, types: ['military', 'infrastructure'], residence: false, lot: [16.4, 9.8],
    bodies: [hyBody('casemate', 10.4, 5.4, 1, ['guard'], { G: 0.3, sh: 3.1, wall: 0.45, roof: 'flat' })] });
  add({ key: 'hy_beacon_nuraghe', name: 'Pass-Beacon Nuraghe and Gale-Bell Watchtower', wealth: MID, types: ['infrastructure', 'military'], residence: false, lot: [13.8, 13.8],
    bodies: [hyBody('watch', 8.6, 8.6, 2, [['guard'], ['store']], { G: 0.5, sh: 3.2, wall: 0.42, roof: 'flat' })] });
  add({ key: 'hy_veilpass_picket', name: 'Veilpass Punitive Muster and Ransom Parley Post', wealth: MID, types: ['military', 'civic'], residence: false, lot: [16.0, 14.0],
    bodies: [hyBody('picket', 11.6, 8.8, 1, ['guard', 'study'], { G: 0.4, sh: 3.4 })] });

  /* ---------------- WORKS, TRADES & LAND (62-hy-works.js, 66-hy-trades-land.js, 70-hy-street.js) */
  add({ key: 'hy_saltpeter_works', name: 'Mirabilis Saltpeter Leaching and Boiling Works', wealth: MID, types: ['industry'], residence: false, lot: [18.8, 15.4],
    bodies: [hyBody('boiling_house', 13.4, 9.4, 1, ['workshop', 'store'], { G: 0.35, sh: 3.6 })] });
  add({ key: 'hy_ore_adit', name: 'Outer Wall Iron and Tin Mountain Adit', wealth: MID, types: ['industry'], residence: false, lot: [17.8, 15.4],
    bodies: [hyBody('sorting_shed', 10.6, 7.8, 1, ['workshop', 'store'], { cx: 2.2, cz: 1.8, G: 0.3, sh: 3.2 })] });
  add({ key: 'hy_stoneware_kiln', name: 'Mirabilis Celadon and Insulator Climbing Kiln', wealth: MID, types: ['industry'], residence: false, lot: [18.6, 15.0],
    bodies: [hyBody('throwing_shed', 12.6, 8.6, 1, ['workshop', 'store'], { cz: 1.8, G: 0.35, sh: 3.6 })] });
  add({ key: 'hy_nephrite_lapidary', name: 'Nephrite Pendulum Wire-Saw and Lapidary Mill', wealth: MID, types: ['industry'], residence: false, lot: [20.2, 16.2],
    bodies: [hyBody('lapidary', 14.2, 9.8, 1, ['workshop', 'shop'], { G: 0.35, sh: 3.6 })] });
  add({ key: 'hy_larch_flume_yard', name: 'Sheritu Ship-Larch Escarpment Flume Yard', wealth: MID, types: ['industry', 'infrastructure'], residence: false, lot: [22.0, 16.4],
    bodies: [hyBody('sawmill', 14.4, 9.2, 1, ['workshop', 'store'], { G: 0.35, sh: 3.8 })] });
  add({ key: 'hy_iron_smithy', name: 'Outer Wall Iron and Tin Forge-House', wealth: MID, types: ['industry', 'market/shop'], residence: false, lot: [15.8, 13.8],
    bodies: [hyBody('forge', 11.4, 8.8, 1, ['smithy', 'workshop'], { G: 0.3, sh: 3.6 })] });
  add({ key: 'hy_plaid_weaver', name: 'Cave-Madder Highland Plaid Weaving House', wealth: MID, types: ['industry', 'market/shop'], residence: false, lot: [16.0, 14.0],
    bodies: [hyBody('loom_house', 11.8, 9.2, 2, [['workshop', 'shop'], ['store']], { G: 0.35, sh: 3.3 })] });
  add({ key: 'hy_rare_earth_smelter', name: 'Mirabilis Rare-Earth Separator and Cupellation Smelter', wealth: MID, types: ['industry'], residence: false, lot: [16.0, 14.0],
    bodies: [hyBody('smelter', 11.6, 8.8, 1, ['smithy', 'workshop'], { G: 0.35, sh: 3.6 })] });
  add({ key: 'hy_charcoal_tar_kiln', name: 'Fur-Larch Charcoal Clamp and Birch-Tar Retort Kiln', wealth: POOR, types: ['industry'], residence: false, lot: [14.0, 12.0],
    bodies: [hyBody('tar_shed', 8.8, 6.8, 1, ['workshop', 'store'], { G: 0.25, sh: 3.0, roof: 'pent' })] });
  add({ key: 'hy_millet_bakehouse', name: 'Dustmillet and Buckwheat Bakehouse', wealth: MID, types: ['market/shop', 'industry'], residence: false, lot: [14.6, 12.8],
    bodies: [hyBody('bakehouse', 10.8, 8.6, 1, ['shop', 'kitchen'], { G: 0.35, sh: 3.3 })] });
  add({ key: 'hy_smokehouse_butcher', name: 'Larch-Smoke Nuraghe and Highland Butcher', wealth: MID, types: ['market/shop', 'industry'], residence: false, lot: [15.8, 13.2],
    bodies: [hyBody('butcher', 10.8, 8.4, 1, ['shop', 'store'], { G: 0.35, sh: 3.3 })] });
  add({ key: 'hy_buckwheat_brewery', name: 'Loess-Cellar Buckwheat Brewery', wealth: MID, types: ['industry', 'market/shop'], residence: false, lot: [16.2, 13.8],
    bodies: [hyBody('brewhouse', 12.2, 9.2, 1, ['workshop', 'tavern'], { G: 0.3, sh: 3.5 })] });
  add({ key: 'hy_pelt_tannery', name: 'Birch-Tar and Larch-Bark Yak-Pelt Tannery', wealth: POOR, types: ['industry'], residence: false, lot: [16.8, 14.2],
    bodies: [hyBody('currier_shed', 10.8, 7.6, 1, ['workshop', 'store'], { G: 0.25, sh: 3.1, roof: 'pent' })] });
  add({ key: 'hy_granary_nuraghe', name: 'Tholos Granary-Nuraghe and Mountain Gristmill', wealth: MID, types: ['industry', 'farm'], residence: false, lot: [19.2, 15.8],
    bodies: [hyBody('mill', 12.8, 9.4, 2, [['workshop', 'store'], ['store']], { G: 0.45, sh: 3.4 })] });
  add({ key: 'hy_warehouse_vault', name: 'Cyclopean Bonded Pass-Freight Warehouse', wealth: MID, types: ['industry', 'infrastructure'], residence: false, lot: [19.4, 14.6],
    bodies: [hyBody('vault', 15.4, 10.6, 2, [['store', 'study'], ['store']], { G: 0.45, sh: 3.6, wall: 0.42 })] });
  add({ key: 'hy_escarpment_hoist', name: 'Water-Ballast Escarpment Cliff Hoist', wealth: MID, types: ['infrastructure', 'industry'], residence: false, lot: [19.6, 16.2],
    bodies: [hyBody('winding_house', 11.2, 8.4, 1, ['workshop', 'store'], { cz: -2.0, G: 0.4, sh: 3.6 })] });
  add({ key: 'hy_caravanserai_inn', name: 'Pass-Road Yak and Mule Caravanserai Inn', wealth: MID, types: ['inn'], residence: false, lot: [23.4, 19.6],
    bodies: [hyBody('inn_range', 17.6, 8.4, 2, [['tavern', 'kitchen'], ['dormitory', 'bedroom']], { cz: -4.4, G: 0.4, sh: 3.4 })] });
  add({ key: 'hy_hearth_tavern', name: 'Great Cruck-Rib Irori Hearth Tavern', wealth: MID, types: ['tavern'], residence: false, lot: [18.0, 16.0],
    bodies: [hyBody('taproom', 13.8, 11.4, 1, ['tavern', 'hy_clan_hall'], { G: 0.35, sh: 4.2, roof: 'hip' })] });
  add({ key: 'hy_market_hall', name: 'Hexagonal Dust-Sheltered Highland Market Hall', wealth: MID, types: ['market/shop'], residence: false, lot: [20.0, 20.0],
    bodies: [{ id: 'hall', poly: hex(7.6), y: 0.4, levels: [{ h: 4.4 }], wall: 0.32, roof: 'flat', doors: [{ at: [0, +(7.6 * AP).toFixed(3)], w: 2.0 }], program: ['shop', 'store'] }] });
  add({ key: 'hy_healer_bath', name: 'Hot-Stone Spring Bath and Goldroot Apothecary', wealth: MID, types: ['civic', 'market/shop'], residence: false, lot: [17.8, 15.4],
    bodies: [hyBody('apothecary', 12.8, 9.6, 1, ['dormitory', 'workshop'], { G: 0.35, sh: 3.4 })] });
  add({ key: 'hy_terrace_farmstead', name: 'Contoured Loess Terrace and Jujube Farmstead', wealth: POOR, types: SF.concat(['farm']), lot: [20.6, 17.8],
    bodies: [hyBody('farmhouse', 9.2, 7.6, 1, ['hy_yaodong_home'], { cx: -3.2, cz: -2.4, G: 0.3, sh: 3.1 })] });
  add({ key: 'hy_fell_fold', name: 'Megabreccia Yak Byre and Cheese Cellar', wealth: POOR, types: ['farm'], residence: false, lot: [19.4, 16.4],
    bodies: [hyBody('cheese_cellar', 8.4, 6.6, 1, ['store', 'kitchen'], { cz: -3.2, G: 0.25, sh: 3.0 })] });
  add({ key: 'hy_mushroom_drift', name: 'Dark Loess Pale-Fungi and Moon-Cap Drift', wealth: POOR, types: ['farm', 'industry'], residence: false, lot: [14.6, 12.6],
    bodies: [hyBody('drift', 10.4, 8.2, 1, ['store'], { G: 0.15, sh: 2.9, roof: 'flat' })] });
  add({ key: 'hy_trench_fishery', name: 'Sag-Pond Trench-Lake Fishery and Skiff Shed', wealth: POOR, types: ['farm', 'infrastructure'], residence: false, lot: [18.8, 16.2],
    bodies: [hyBody('curing_shed', 10.6, 7.6, 1, ['workshop', 'store'], { cx: -2.4, G: 0.3, sh: 3.2 })] });
  add({ key: 'hy_pu_chandlery', name: 'Stone-Mushroom Pu Cache Yard and Tallow Chandlery', wealth: POOR, types: ['market/shop', 'farm'], residence: false, lot: [14.0, 12.0],
    bodies: [hyBody('chandlery', 9.6, 7.4, 1, ['shop', 'store'], { G: 0.35, sh: 3.2 })] });
  skip('hy_mixed_street', 'Mirabilis Mixed Eternian-Hayrant Vassal Street', 'street assembly composite: individual buildings above');
  skip('hy_statuary_ranks', 'Ancestor Statuary and Head-Totem Ranks', 'open-air avenue of ancestor plinths and Sutar-Pira totems', ['religious']);

  IX.sets.add({ set: 'hayrant', title: 'Hayrant: Western Outer Wall Clans, Mirabilis & Sutar-Pira Syncretism', culture: 'hayrant', items: L });
})(KratorInteriors);
